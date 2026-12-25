import Foundation
import AVFoundation
import Vision
import SwiftUI
import Combine

public struct ARTrackingState {
    public var hasPerson: Bool = false
    public var faceRect: CGRect? = nil // Normalized (0...1), origin at top-left
    public var headRoll: CGFloat = 0.0 // Radians (tilt)
    public var headYaw: CGFloat = 0.0  // Radians (turn left/right)
    public var headPitch: CGFloat = 0.0 // Radians (nod up/down)
    
    // Upper body joints (normalized 0...1, origin at top-left)
    public var neck: CGPoint? = nil
    public var leftShoulder: CGPoint? = nil
    public var rightShoulder: CGPoint? = nil
    public var chest: CGPoint? = nil
    public var shoulderAngle: CGFloat = 0.0 // Radians tilt of shoulders
    public var shoulderSpan: CGFloat = 0.0  // Distance between shoulders
    
    // Eye positions (normalized 0...1, origin at top-left)
    public var leftEye: CGPoint? = nil
    public var rightEye: CGPoint? = nil
    
    // Hand joints (normalized 0...1, origin at top-left)
    public var leftWrist: CGPoint? = nil
    public var rightWrist: CGPoint? = nil
    public var isWebShootingGesture: Bool = false
    public var shootingHandPoint: CGPoint? = nil
    public var webShotTriggerCount: Int = 0
    
    public init() {}
}

public class ARVisionTrackingService: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    public static let shared = ARVisionTrackingService()
    
    @Published public var trackingState = ARTrackingState()
    @Published public var isTrackingActive: Bool = false
    
    private let trackingQueue = DispatchQueue(label: "notch.ar.vision.queue", qos: .userInteractive)
    private var isProcessing = false
    private var frameCounter = 0
    
    // EMA smoothing state
    private var smoothedFaceRect: CGRect?
    private var smoothedNeck: CGPoint?
    private var smoothedLeftShoulder: CGPoint?
    private var smoothedRightShoulder: CGPoint?
    private var smoothedChest: CGPoint?
    private var smoothedLeftWrist: CGPoint?
    private var smoothedRightWrist: CGPoint?
    private var smoothedHeadRoll: CGFloat = 0.0
    private var smoothedHeadYaw: CGFloat = 0.0
    private var smoothedHeadPitch: CGFloat = 0.0
    
    private let smoothingFactor: CGFloat = 0.35 // Higher = more responsive, lower = smoother
    
    public override init() {
        super.init()
    }
    
    public func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        if FullBodyTrackingService.shared.isTrackingActive {
            FullBodyTrackingService.shared.captureOutput(output, didOutput: sampleBuffer, from: connection)
            return // Unified pipeline handled by FullBodyTrackingService to avoid duplicate processing & race conditions
        }
        
        guard isTrackingActive else { return }
        
        // Skip every other frame to keep CPU consumption < 5% while maintaining ~30fps tracking
        frameCounter += 1
        if frameCounter % 2 != 0 { return }
        
        guard !isProcessing else { return }
        isProcessing = true
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            isProcessing = false
            return
        }
        
        let orientation: CGImagePropertyOrientation = .up
        
        let faceRequest = VNDetectFaceLandmarksRequest()
        let bodyRequest = VNDetectHumanBodyPoseRequest()
        let handRequest = VNDetectHumanHandPoseRequest()
        handRequest.maximumHandCount = 2
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: orientation, options: [:])
        
        trackingQueue.async { [weak self] in
            guard let self = self else { return }
            defer { self.isProcessing = false }
            
            do {
                try handler.perform([faceRequest, bodyRequest, handRequest])
                self.processVisionResults(faceReq: faceRequest, bodyReq: bodyRequest, handReq: handRequest)
            } catch {
                // Silently ignore drop frames
            }
        }
    }
    
    private func processVisionResults(faceReq: VNDetectFaceLandmarksRequest,
                                      bodyReq: VNDetectHumanBodyPoseRequest,
                                      handReq: VNDetectHumanHandPoseRequest) {
        var newState = ARTrackingState()
        
        // 1. Process Face & Head Roll
        if let face = faceReq.results?.first {
            newState.hasPerson = true
            let rawBox = face.boundingBox
            // Convert Vision coordinate (origin bottom-left) to SwiftUI (origin top-left)
            let convertedRect = CGRect(
                x: rawBox.origin.x,
                y: 1.0 - rawBox.origin.y - rawBox.height,
                width: rawBox.width,
                height: rawBox.height
            )
            
            if let prev = smoothedFaceRect {
                smoothedFaceRect = CGRect(
                    x: prev.origin.x + (convertedRect.origin.x - prev.origin.x) * smoothingFactor,
                    y: prev.origin.y + (convertedRect.origin.y - prev.origin.y) * smoothingFactor,
                    width: prev.width + (convertedRect.width - prev.width) * smoothingFactor,
                    height: prev.height + (convertedRect.height - prev.height) * smoothingFactor
                )
            } else {
                smoothedFaceRect = convertedRect
            }
            newState.faceRect = smoothedFaceRect
            
            if let roll = face.roll?.doubleValue {
                smoothedHeadRoll = smoothedHeadRoll + CGFloat(roll - Double(smoothedHeadRoll)) * smoothingFactor
                newState.headRoll = smoothedHeadRoll
            }
            if let yaw = face.yaw?.doubleValue {
                smoothedHeadYaw = smoothedHeadYaw + CGFloat(yaw - Double(smoothedHeadYaw)) * smoothingFactor
                newState.headYaw = smoothedHeadYaw
            }
            if let pitch = face.pitch?.doubleValue {
                smoothedHeadPitch = smoothedHeadPitch + CGFloat(pitch - Double(smoothedHeadPitch)) * smoothingFactor
                newState.headPitch = smoothedHeadPitch
            }
        } else {
            smoothedFaceRect = nil
        }
        
        // 2. Process Body Pose (Shoulders, Neck, Chest)
        if let body = bodyReq.results?.first {
            newState.hasPerson = true
            
            if let neckPoint = try? body.recognizedPoint(.neck), neckPoint.confidence > 0.25 {
                let pt = CGPoint(x: neckPoint.location.x, y: 1.0 - neckPoint.location.y)
                smoothedNeck = smooth(current: pt, prev: smoothedNeck)
                newState.neck = smoothedNeck
            }
            
            if let lsPoint = try? body.recognizedPoint(.leftShoulder), lsPoint.confidence > 0.25 {
                let pt = CGPoint(x: lsPoint.location.x, y: 1.0 - lsPoint.location.y)
                smoothedLeftShoulder = smooth(current: pt, prev: smoothedLeftShoulder)
                newState.leftShoulder = smoothedLeftShoulder
            }
            
            if let rsPoint = try? body.recognizedPoint(.rightShoulder), rsPoint.confidence > 0.25 {
                let pt = CGPoint(x: rsPoint.location.x, y: 1.0 - rsPoint.location.y)
                smoothedRightShoulder = smooth(current: pt, prev: smoothedRightShoulder)
                newState.rightShoulder = smoothedRightShoulder
            }
            
            // Derive Shoulder Angle and Span
            if let ls = newState.leftShoulder, let rs = newState.rightShoulder {
                let dx = rs.x - ls.x
                let dy = rs.y - ls.y
                newState.shoulderAngle = atan2(dy, dx)
                newState.shoulderSpan = sqrt(dx * dx + dy * dy)
                
                let midShoulders = CGPoint(x: (ls.x + rs.x) / 2.0, y: (ls.y + rs.y) / 2.0)
                let chestY = midShoulders.y + abs(ls.x - rs.x) * 0.28
                let chestPt = CGPoint(x: midShoulders.x, y: chestY)
                smoothedChest = smooth(current: chestPt, prev: smoothedChest)
                newState.chest = smoothedChest
            }
            
            // Left/Right Wrists from Body
            if let lw = try? body.recognizedPoint(.leftWrist), lw.confidence > 0.25 {
                let pt = CGPoint(x: lw.location.x, y: 1.0 - lw.location.y)
                smoothedLeftWrist = smooth(current: pt, prev: smoothedLeftWrist)
                newState.leftWrist = smoothedLeftWrist
            }
            if let rw = try? body.recognizedPoint(.rightWrist), rw.confidence > 0.25 {
                let pt = CGPoint(x: rw.location.x, y: 1.0 - rw.location.y)
                smoothedRightWrist = smooth(current: pt, prev: smoothedRightWrist)
                newState.rightWrist = smoothedRightWrist
            }
        }
        
        // 3. Process Hands & Web-Shooting Gestures
        if let hands = handReq.results, !hands.isEmpty {
            for hand in hands {
                if let wrist = try? hand.recognizedPoint(.wrist), wrist.confidence > 0.3 {
                    let pt = CGPoint(x: wrist.location.x, y: 1.0 - wrist.location.y)
                    if newState.rightWrist == nil || pt.x > (newState.leftWrist?.x ?? 0) {
                        newState.rightWrist = pt
                    } else {
                        newState.leftWrist = pt
                    }
                    
                    // Gesture recognition: "Thwip" web shooting
                    // Check thumb, index, pinky vs middle, ring
                    if let indexTip = try? hand.recognizedPoint(.indexTip),
                       let middleTip = try? hand.recognizedPoint(.middleTip),
                       let ringTip = try? hand.recognizedPoint(.ringTip),
                       let pinkyTip = try? hand.recognizedPoint(.littleTip),
                       let wristPt = try? hand.recognizedPoint(.wrist) {
                        let distIndex = hypot(indexTip.location.x - wristPt.location.x, indexTip.location.y - wristPt.location.y)
                        let distMiddle = hypot(middleTip.location.x - wristPt.location.x, middleTip.location.y - wristPt.location.y)
                        let distRing = hypot(ringTip.location.x - wristPt.location.x, ringTip.location.y - wristPt.location.y)
                        let distPinky = hypot(pinkyTip.location.x - wristPt.location.x, pinkyTip.location.y - wristPt.location.y)
                        
                        // Thwip gesture: Index & Pinky extended, Middle & Ring curled toward palm
                        if distIndex > distMiddle * 1.25 && distPinky > distRing * 1.20 {
                            newState.isWebShootingGesture = true
                            newState.shootingHandPoint = pt
                        }
                    }
                }
            }
        }
        
        DispatchQueue.main.async { [weak self] in
            self?.trackingState = newState
        }
    }
    
    private func smooth(current: CGPoint, prev: CGPoint?) -> CGPoint {
        guard let p = prev else { return current }
        return CGPoint(
            x: p.x + (current.x - p.x) * smoothingFactor,
            y: p.y + (current.y - p.y) * smoothingFactor
        )
    }
}
