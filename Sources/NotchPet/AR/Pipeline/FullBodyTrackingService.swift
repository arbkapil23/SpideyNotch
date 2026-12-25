import Foundation
import AVFoundation
import Vision
import simd
import Combine

// MARK: - Full-Body Humanoid Tracking Service
/// Replaces the limited 5-joint tracker with a full 61-joint skeleton extractor.
/// Uses:
/// - VNDetectHumanBodyPoseRequest → 19 body joints
/// - VNDetectHumanHandPoseRequest → 21 joints per hand (up to 2)
/// - VNDetectFaceLandmarksRequest → Face rect + head rotation
/// - VNGeneratePersonSegmentationRequest → Occlusion mask
///
/// Outputs a complete `SkeletonPose` per frame at ~30fps with EMA smoothing.

public final class FullBodyTrackingService: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    public static let shared = FullBodyTrackingService()
    
    // MARK: - Published State
    @Published public var currentPose = SkeletonPose()
    @Published public var isTrackingActive: Bool = false
    @Published public var segmentationMask: CVPixelBuffer?
    
    // MARK: - Calibration
    @Published public var bodyProportions = BodyProportions()
    @Published public var isCalibrated: Bool = false
    
    // MARK: - Internal State
    private let trackingQueue = DispatchQueue(label: "notch.fullbody.tracking", qos: .userInteractive)
    private var isProcessing = false
    private var frameCounter: Int = 0
    
    // EMA smoothing buffers (one per joint)
    private var smoothedPositions: [HumanoidBone: SIMD2<Float>] = [:]
    private var smoothedHeadYaw: Float = 0
    private var smoothedHeadPitch: Float = 0
    private var smoothedHeadRoll: Float = 0
    private var smoothedFaceRect: CGRect?
    
    private let smoothingFactor: Float = 0.35
    
    // Rapid-fire web shooting state
    private var webShotCounter: Int = 0
    private var lastWebShotTime: TimeInterval = 0
    private var wasInWebGesture: Bool = false
    
    // Calibration accumulator
    private var calibrationFrames: [BodyProportions] = []
    private let calibrationFrameCount = 30
    
    private override init() {
        super.init()
    }
    
    // MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
    public func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard isTrackingActive else { return }
        
        // Process every other frame for ~30fps tracking on a 60fps camera
        frameCounter += 1
        if frameCounter % 2 != 0 { return }
        guard !isProcessing else { return }
        isProcessing = true
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessing = false
            return
        }
        
        let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds
        
        // Build Vision requests
        let bodyRequest = VNDetectHumanBodyPoseRequest()
        let handRequest = VNDetectHumanHandPoseRequest()
        handRequest.maximumHandCount = 2
        let faceRequest = VNDetectFaceLandmarksRequest()
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        EnvironmentLightEstimator.shared.analyzeFrame(pixelBuffer: pixelBuffer, timestamp: timestamp)
        
        trackingQueue.async { [weak self] in
            guard let self = self else { return }
            defer { self.isProcessing = false }
            
            do {
                try handler.perform([bodyRequest, handRequest, faceRequest])
                
                let pose = self.buildSkeletonPose(
                    bodyReq: bodyRequest,
                    handReq: handRequest,
                    faceReq: faceRequest,
                    timestamp: timestamp
                )
                
                DispatchQueue.main.async {
                    self.currentPose = pose
                    self.segmentationMask = nil
                    
                    // Feed into calibrator
                    if !self.isCalibrated {
                        self.accumulateCalibration(pose: pose)
                    }
                    
                    // Also update the legacy tracking state for backward compatibility
                    self.updateLegacyTrackingState(pose: pose)
                }
            } catch {
                // Silently drop frame on error
            }
        }
    }
    
    // MARK: - Build Full Skeleton Pose from Vision Results
    private func buildSkeletonPose(
        bodyReq: VNDetectHumanBodyPoseRequest,
        handReq: VNDetectHumanHandPoseRequest,
        faceReq: VNDetectFaceLandmarksRequest,
        timestamp: TimeInterval
    ) -> SkeletonPose {
        var pose = SkeletonPose()
        pose.timestamp = timestamp
        
        // 1. Extract all 19 body joints
        if let body = bodyReq.results?.first {
            pose.isVisible = true
            extractBodyJoints(body: body, pose: &pose)
        }
        
        // 2. Extract face rotation
        if let face = faceReq.results?.first {
            pose.isVisible = true
            extractFaceData(face: face, pose: &pose)
        }
        
        // 3. Extract hand joints (up to 2 hands)
        if let hands = handReq.results, !hands.isEmpty {
            extractHandJoints(hands: hands, pose: &pose)
        }
        
        // 4. Derive missing joints (spine, chest) from tracked data
        deriveSyntheticJoints(pose: &pose)
        
        return pose
    }
    
    // MARK: - Body Joint Extraction (19 joints)
    private func extractBodyJoints(body: VNHumanBodyPoseObservation, pose: inout SkeletonPose) {
        let jointMap: [(VNHumanBodyPoseObservation.JointName, HumanoidBone)] = [
            (.nose, .nose),
            (.leftEye, .leftEye),
            (.rightEye, .rightEye),
            (.leftEar, .leftEar),
            (.rightEar, .rightEar),
            (.neck, .neck),
            (.root, .root),
            (.leftShoulder, .leftShoulder),
            (.rightShoulder, .rightShoulder),
            (.leftElbow, .leftForearm),
            (.rightElbow, .rightForearm),
            (.leftWrist, .leftHand),
            (.rightWrist, .rightHand),
            (.leftHip, .leftUpperLeg),
            (.rightHip, .rightUpperLeg),
            (.leftKnee, .leftLowerLeg),
            (.rightKnee, .rightLowerLeg),
            (.leftAnkle, .leftFoot),
            (.rightAnkle, .rightFoot),
        ]
        
        for (visionJoint, bone) in jointMap {
            guard let point = try? body.recognizedPoint(visionJoint),
                  point.confidence > 0.15 else { continue }
            
            // Vision coordinate: origin bottom-left, Y up → convert to top-left origin
            let raw = SIMD2<Float>(Float(point.location.x), Float(1.0 - point.location.y))
            let smoothed = smoothPosition(raw, for: bone)
            
            var transform = JointTransform()
            transform.position2D = smoothed
            transform.confidence = Float(point.confidence)
            transform.isTracked = true
            pose.joints[bone] = transform
        }
    }
    
    // MARK: - Face Data Extraction
    private func extractFaceData(face: VNFaceObservation, pose: inout SkeletonPose) {
        let rawBox = face.boundingBox
        let convertedRect = CGRect(
            x: rawBox.origin.x,
            y: 1.0 - rawBox.origin.y - rawBox.height,
            width: rawBox.width,
            height: rawBox.height
        )
        
        if let prev = smoothedFaceRect {
            let sf = CGFloat(smoothingFactor)
            smoothedFaceRect = CGRect(
                x: prev.origin.x + (convertedRect.origin.x - prev.origin.x) * sf,
                y: prev.origin.y + (convertedRect.origin.y - prev.origin.y) * sf,
                width: prev.width + (convertedRect.width - prev.width) * sf,
                height: prev.height + (convertedRect.height - prev.height) * sf
            )
        } else {
            smoothedFaceRect = convertedRect
        }
        pose.faceRect = smoothedFaceRect
        
        if let roll = face.roll?.floatValue {
            smoothedHeadRoll = smoothedHeadRoll + (roll - smoothedHeadRoll) * smoothingFactor
            pose.headRoll = smoothedHeadRoll
        }
        if let yaw = face.yaw?.floatValue {
            smoothedHeadYaw = smoothedHeadYaw + (yaw - smoothedHeadYaw) * smoothingFactor
            pose.headYaw = smoothedHeadYaw
        }
        if let pitch = face.pitch?.floatValue {
            smoothedHeadPitch = smoothedHeadPitch + (pitch - smoothedHeadPitch) * smoothingFactor
            pose.headPitch = smoothedHeadPitch
        }
        
        // Update head joint position from face rect center
        if let fRect = smoothedFaceRect {
            var headTransform = pose.joints[.head] ?? JointTransform()
            headTransform.position2D = SIMD2<Float>(Float(fRect.midX), Float(fRect.midY))
            headTransform.isTracked = true
            headTransform.confidence = 0.9
            pose.joints[.head] = headTransform
            
            // Extract pupil/eye landmark points if available from face observation
            if let landmarks = face.landmarks {
                if let pupil = landmarks.leftPupil?.normalizedPoints.first {
                    let lx = fRect.origin.x + CGFloat(pupil.x) * fRect.width
                    let ly = fRect.origin.y + (1.0 - CGFloat(pupil.y)) * fRect.height
                    var t = JointTransform()
                    t.position2D = SIMD2<Float>(Float(lx), Float(ly))
                    t.isTracked = true
                    t.confidence = 0.95
                    pose.joints[.leftEye] = t
                } else if let eye = landmarks.leftEye {
                    let pts = eye.normalizedPoints
                    if !pts.isEmpty {
                        let avgX = pts.map { CGFloat($0.x) }.reduce(0, +) / CGFloat(pts.count)
                        let avgY = pts.map { CGFloat($0.y) }.reduce(0, +) / CGFloat(pts.count)
                        let lx = fRect.origin.x + avgX * fRect.width
                        let ly = fRect.origin.y + (1.0 - avgY) * fRect.height
                        var t = JointTransform()
                        t.position2D = SIMD2<Float>(Float(lx), Float(ly))
                        t.isTracked = true
                        t.confidence = 0.9
                        pose.joints[.leftEye] = t
                    }
                }
                
                if let pupil = landmarks.rightPupil?.normalizedPoints.first {
                    let rx = fRect.origin.x + CGFloat(pupil.x) * fRect.width
                    let ry = fRect.origin.y + (1.0 - CGFloat(pupil.y)) * fRect.height
                    var t = JointTransform()
                    t.position2D = SIMD2<Float>(Float(rx), Float(ry))
                    t.isTracked = true
                    t.confidence = 0.95
                    pose.joints[.rightEye] = t
                } else if let eye = landmarks.rightEye {
                    let pts = eye.normalizedPoints
                    if !pts.isEmpty {
                        let avgX = pts.map { CGFloat($0.x) }.reduce(0, +) / CGFloat(pts.count)
                        let avgY = pts.map { CGFloat($0.y) }.reduce(0, +) / CGFloat(pts.count)
                        let rx = fRect.origin.x + avgX * fRect.width
                        let ry = fRect.origin.y + (1.0 - avgY) * fRect.height
                        var t = JointTransform()
                        t.position2D = SIMD2<Float>(Float(rx), Float(ry))
                        t.isTracked = true
                        t.confidence = 0.9
                        pose.joints[.rightEye] = t
                    }
                }
            }
        }
    }
    
    // MARK: - Hand Joint Extraction (21 joints × 2 hands)
    private func extractHandJoints(hands: [VNHumanHandPoseObservation], pose: inout SkeletonPose) {
        // Determine which hand is left vs right by x-position relative to body
        var leftHand: VNHumanHandPoseObservation?
        var rightHand: VNHumanHandPoseObservation?
        
        if hands.count == 1 {
            if let wrist = try? hands[0].recognizedPoint(.wrist), wrist.confidence > 0.3 {
                // Use body wrist positions to determine handedness
                let wristX = Float(wrist.location.x)
                if let bodyLeftHand = pose.joints[.leftHand]?.position2D,
                   let bodyRightHand = pose.joints[.rightHand]?.position2D {
                    let distLeft = abs(wristX - bodyLeftHand.x)
                    let distRight = abs(wristX - bodyRightHand.x)
                    if distLeft < distRight {
                        leftHand = hands[0]
                    } else {
                        rightHand = hands[0]
                    }
                } else {
                    // Default: if wrist is on the left half of frame, it's the left hand (mirrored camera)
                    if wristX < 0.5 {
                        rightHand = hands[0]
                    } else {
                        leftHand = hands[0]
                    }
                }
            }
        } else if hands.count >= 2 {
            if let w0 = try? hands[0].recognizedPoint(.wrist),
               let w1 = try? hands[1].recognizedPoint(.wrist) {
                // The hand with higher x is left (mirrored camera)
                if w0.location.x > w1.location.x {
                    leftHand = hands[0]
                    rightHand = hands[1]
                } else {
                    leftHand = hands[1]
                    rightHand = hands[0]
                }
            }
        }
        
        // Extract finger joints
        if let lh = leftHand {
            extractFingerJoints(hand: lh, isLeft: true, pose: &pose)
            checkWebGesture(hand: lh, pose: &pose)
        }
        if let rh = rightHand {
            extractFingerJoints(hand: rh, isLeft: false, pose: &pose)
            checkWebGesture(hand: rh, pose: &pose)
        }
    }
    
    private func extractFingerJoints(hand: VNHumanHandPoseObservation, isLeft: Bool, pose: inout SkeletonPose) {
        let fingerMap: [(VNHumanHandPoseObservation.JointName, HumanoidBone, HumanoidBone)] = [
            // (Vision joint, left bone, right bone)
            (.thumbCMC, .leftThumbCMC, .rightThumbCMC),
            (.thumbMP, .leftThumbMP, .rightThumbMP),
            (.thumbIP, .leftThumbIP, .rightThumbIP),
            (.thumbTip, .leftThumbTip, .rightThumbTip),
            (.indexMCP, .leftIndexMCP, .rightIndexMCP),
            (.indexPIP, .leftIndexPIP, .rightIndexPIP),
            (.indexDIP, .leftIndexDIP, .rightIndexDIP),
            (.indexTip, .leftIndexTip, .rightIndexTip),
            (.middleMCP, .leftMiddleMCP, .rightMiddleMCP),
            (.middlePIP, .leftMiddlePIP, .rightMiddlePIP),
            (.middleDIP, .leftMiddleDIP, .rightMiddleDIP),
            (.middleTip, .leftMiddleTip, .rightMiddleTip),
            (.ringMCP, .leftRingMCP, .rightRingMCP),
            (.ringPIP, .leftRingPIP, .rightRingPIP),
            (.ringDIP, .leftRingDIP, .rightRingDIP),
            (.ringTip, .leftRingTip, .rightRingTip),
            (.littleMCP, .leftPinkyMCP, .rightPinkyMCP),
            (.littlePIP, .leftPinkyPIP, .rightPinkyPIP),
            (.littleDIP, .leftPinkyDIP, .rightPinkyDIP),
            (.littleTip, .leftPinkyTip, .rightPinkyTip),
        ]
        
        for (visionJoint, leftBone, rightBone) in fingerMap {
            guard let point = try? hand.recognizedPoint(visionJoint),
                  point.confidence > 0.2 else { continue }
            
            let bone = isLeft ? leftBone : rightBone
            let raw = SIMD2<Float>(Float(point.location.x), Float(1.0 - point.location.y))
            let smoothed = smoothPosition(raw, for: bone)
            
            var transform = JointTransform()
            transform.position2D = smoothed
            transform.confidence = Float(point.confidence)
            transform.isTracked = true
            pose.joints[bone] = transform
        }
    }
    
    // MARK: - Web Gesture Detection
    private func checkWebGesture(hand: VNHumanHandPoseObservation, pose: inout SkeletonPose) {
        guard let indexTip = try? hand.recognizedPoint(.indexTip),
              let middleTip = try? hand.recognizedPoint(.middleTip),
              let ringTip = try? hand.recognizedPoint(.ringTip),
              let pinkyTip = try? hand.recognizedPoint(.littleTip),
              let wrist = try? hand.recognizedPoint(.wrist) else { return }
        
        let distIndex = hypot(indexTip.location.x - wrist.location.x, indexTip.location.y - wrist.location.y)
        let distMiddle = hypot(middleTip.location.x - wrist.location.x, middleTip.location.y - wrist.location.y)
        let distRing = hypot(ringTip.location.x - wrist.location.x, ringTip.location.y - wrist.location.y)
        let distPinky = hypot(pinkyTip.location.x - wrist.location.x, pinkyTip.location.y - wrist.location.y)
        
        let handSpan = max(0.02, max(distIndex, distPinky))
        let middleRatio = distMiddle / handSpan
        let ringRatio = distRing / handSpan
        let indexRatio = distIndex / handSpan
        let pinkyRatio = distPinky / handSpan
        
        // Thwip: Index & Pinky extended, Middle & Ring curled (scale invariant)
        if middleRatio < 0.76 && ringRatio < 0.76 && indexRatio > 0.82 && pinkyRatio > 0.72 {
            pose.isWebShootingGesture = true
            let wristPos = SIMD2<Float>(Float(wrist.location.x), Float(1.0 - wrist.location.y))
            pose.shootingHandPosition = SIMD3<Float>(wristPos.x, wristPos.y, 0)
        }
    }
    
    // MARK: - Synthetic Joint Derivation
    private func deriveSyntheticJoints(pose: inout SkeletonPose) {
        // Derive chest from shoulders
        if let ls = pose.joints[.leftShoulder]?.position2D,
           let rs = pose.joints[.rightShoulder]?.position2D {
            var chestTransform = JointTransform()
            chestTransform.position2D = (ls + rs) / 2.0
            chestTransform.isTracked = true
            chestTransform.confidence = 0.8
            pose.joints[.chest] = chestTransform
            
            // Derive upper arms (slightly offset from shoulders)
            var leftUpperArm = JointTransform()
            leftUpperArm.position2D = ls
            leftUpperArm.isTracked = true
            leftUpperArm.confidence = pose.joints[.leftShoulder]?.confidence ?? 0
            pose.joints[.leftUpperArm] = leftUpperArm
            
            var rightUpperArm = JointTransform()
            rightUpperArm.position2D = rs
            rightUpperArm.isTracked = true
            rightUpperArm.confidence = pose.joints[.rightShoulder]?.confidence ?? 0
            pose.joints[.rightUpperArm] = rightUpperArm
        }
        
        // Derive spine from root and chest
        if let rootPos = pose.joints[.root]?.position2D,
           let chestPos = pose.joints[.chest]?.position2D {
            var spineTransform = JointTransform()
            spineTransform.position2D = (rootPos + chestPos) / 2.0
            spineTransform.isTracked = true
            spineTransform.confidence = 0.7
            pose.joints[.spine] = spineTransform
        }
    }
    
    // MARK: - EMA Smoothing
    private func smoothPosition(_ raw: SIMD2<Float>, for bone: HumanoidBone) -> SIMD2<Float> {
        if let prev = smoothedPositions[bone] {
            let smoothed = prev + (raw - prev) * smoothingFactor
            smoothedPositions[bone] = smoothed
            return smoothed
        } else {
            smoothedPositions[bone] = raw
            return raw
        }
    }
    
    // MARK: - Body Proportion Calibration
    private func accumulateCalibration(pose: SkeletonPose) {
        guard pose.isVisible else { return }
        
        let props = BodyProportions.estimate(from: pose)
        guard props.isValid else { return }
        
        calibrationFrames.append(props)
        
        if calibrationFrames.count >= calibrationFrameCount {
            // Average all calibration frames
            bodyProportions = BodyProportions.average(calibrationFrames)
            isCalibrated = true
            calibrationFrames.removeAll()
        }
    }
    
    /// Reset calibration (e.g., when a new user steps in)
    public func resetCalibration() {
        isCalibrated = false
        calibrationFrames.removeAll()
        bodyProportions = BodyProportions()
    }
    
    // MARK: - Legacy Compatibility
    /// Updates the old ARVisionTrackingService.shared for backward compatibility
    /// with existing UI components that still reference it
    private func updateLegacyTrackingState(pose: SkeletonPose) {
        let legacy = ARVisionTrackingService.shared
        var state = ARTrackingState()
        
        state.hasPerson = pose.isVisible
        state.faceRect = pose.faceRect
        state.headRoll = CGFloat(pose.headRoll)
        state.headYaw = CGFloat(pose.headYaw)
        state.headPitch = CGFloat(pose.headPitch)
        
        if let neck = pose.joints[.neck]?.position2D {
            state.neck = CGPoint(x: CGFloat(neck.x), y: CGFloat(neck.y))
        }
        if let ls = pose.joints[.leftShoulder]?.position2D {
            state.leftShoulder = CGPoint(x: CGFloat(ls.x), y: CGFloat(ls.y))
        }
        if let rs = pose.joints[.rightShoulder]?.position2D {
            state.rightShoulder = CGPoint(x: CGFloat(rs.x), y: CGFloat(rs.y))
        }
        if let chest = pose.joints[.chest]?.position2D {
            state.chest = CGPoint(x: CGFloat(chest.x), y: CGFloat(chest.y))
        }
        if let ls = pose.joints[.leftShoulder]?.position2D,
           let rs = pose.joints[.rightShoulder]?.position2D {
            let dx = CGFloat(rs.x - ls.x)
            let dy = CGFloat(rs.y - ls.y)
            state.shoulderAngle = atan2(dy, dx)
            state.shoulderSpan = sqrt(dx * dx + dy * dy)
        }
        if let lw = pose.joints[.leftHand]?.position2D {
            state.leftWrist = CGPoint(x: CGFloat(lw.x), y: CGFloat(lw.y))
        }
        if let rw = pose.joints[.rightHand]?.position2D {
            state.rightWrist = CGPoint(x: CGFloat(rw.x), y: CGFloat(rw.y))
        }
        
        if let le = pose.joints[.leftEye]?.position2D {
            state.leftEye = CGPoint(x: CGFloat(le.x), y: CGFloat(le.y))
        }
        if let re = pose.joints[.rightEye]?.position2D {
            state.rightEye = CGPoint(x: CGFloat(re.x), y: CGFloat(re.y))
        }
        
        state.isWebShootingGesture = pose.isWebShootingGesture
        if let sp = pose.shootingHandPosition {
            state.shootingHandPoint = CGPoint(x: CGFloat(sp.x), y: CGFloat(sp.y))
        }
        
        // Rapid-fire counter management (allows continuous firing every 0.22s or instant on re-trigger)
        let now = ProcessInfo.processInfo.systemUptime
        if pose.isWebShootingGesture {
            if !self.wasInWebGesture || (now - self.lastWebShotTime >= 0.22) {
                self.webShotCounter += 1
                self.lastWebShotTime = now
            }
            self.wasInWebGesture = true
        } else {
            self.wasInWebGesture = false
        }
        state.webShotTriggerCount = self.webShotCounter
        
        legacy.trackingState = state
    }
}

// MARK: - Body Proportions
/// Estimated body proportions from tracked landmarks.
/// Used to calibrate the 3D suit to different users.
public struct BodyProportions {
    public var shoulderWidth: Float = 0      // Normalized
    public var torsoLength: Float = 0        // Shoulder-to-hip
    public var upperArmLength: Float = 0     // Shoulder-to-elbow
    public var forearmLength: Float = 0      // Elbow-to-wrist
    public var upperLegLength: Float = 0     // Hip-to-knee
    public var lowerLegLength: Float = 0     // Knee-to-ankle
    public var headSize: Float = 0           // Face rect width
    public var heightEstimate: Float = 0     // Head-to-foot
    
    public var isValid: Bool {
        shoulderWidth > 0.01 && torsoLength > 0.01
    }
    
    /// Estimate proportions from a single pose
    public static func estimate(from pose: SkeletonPose) -> BodyProportions {
        var props = BodyProportions()
        
        if let ls = pose.joints[.leftShoulder]?.position2D,
           let rs = pose.joints[.rightShoulder]?.position2D {
            props.shoulderWidth = simd_distance(ls, rs)
        }
        
        if let neck = pose.joints[.neck]?.position2D,
           let root = pose.joints[.root]?.position2D {
            props.torsoLength = simd_distance(neck, root)
        }
        
        if let ls = pose.joints[.leftShoulder]?.position2D,
           let le = pose.joints[.leftForearm]?.position2D {
            props.upperArmLength = simd_distance(ls, le)
        }
        
        if let le = pose.joints[.leftForearm]?.position2D,
           let lw = pose.joints[.leftHand]?.position2D {
            props.forearmLength = simd_distance(le, lw)
        }
        
        if let lh = pose.joints[.leftUpperLeg]?.position2D,
           let lk = pose.joints[.leftLowerLeg]?.position2D {
            props.upperLegLength = simd_distance(lh, lk)
        }
        
        if let lk = pose.joints[.leftLowerLeg]?.position2D,
           let la = pose.joints[.leftFoot]?.position2D {
            props.lowerLegLength = simd_distance(lk, la)
        }
        
        if let fRect = pose.faceRect {
            props.headSize = Float(fRect.width)
        }
        
        if let head = pose.joints[.head]?.position2D,
           let foot = pose.joints[.leftFoot]?.position2D ?? pose.joints[.rightFoot]?.position2D {
            props.heightEstimate = abs(foot.y - head.y)
        }
        
        return props
    }
    
    /// Average multiple proportion measurements for stability
    public static func average(_ frames: [BodyProportions]) -> BodyProportions {
        guard !frames.isEmpty else { return BodyProportions() }
        let n = Float(frames.count)
        var avg = BodyProportions()
        for f in frames {
            avg.shoulderWidth += f.shoulderWidth / n
            avg.torsoLength += f.torsoLength / n
            avg.upperArmLength += f.upperArmLength / n
            avg.forearmLength += f.forearmLength / n
            avg.upperLegLength += f.upperLegLength / n
            avg.lowerLegLength += f.lowerLegLength / n
            avg.headSize += f.headSize / n
            avg.heightEstimate += f.heightEstimate / n
        }
        return avg
    }
}
