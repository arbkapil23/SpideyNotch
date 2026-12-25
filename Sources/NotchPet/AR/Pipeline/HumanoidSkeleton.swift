import Foundation
import simd

// MARK: - Standardized Humanoid Skeleton
/// Defines the canonical bone hierarchy for 3D suit rendering.
/// Maps directly to Apple Vision framework joint names and to USDZ bone names.
/// This is the single source of truth for the tracking→rendering pipeline.

public enum HumanoidBone: String, CaseIterable, Hashable {
    // Spine chain
    case root               // Pelvis / Hips
    case spine              // Derived: midpoint between root and chest
    case chest              // Derived: midpoint between shoulders
    case neck
    case head
    
    // Left arm
    case leftShoulder
    case leftUpperArm       // = leftShoulder in Vision (they share the joint)
    case leftForearm        // = leftElbow in Vision
    case leftHand           // = leftWrist in Vision
    
    // Right arm
    case rightShoulder
    case rightUpperArm
    case rightForearm
    case rightHand
    
    // Left leg
    case leftUpperLeg       // = leftHip in Vision
    case leftLowerLeg       // = leftKnee in Vision
    case leftFoot           // = leftAnkle in Vision
    
    // Right leg
    case rightUpperLeg
    case rightLowerLeg
    case rightFoot
    
    // Face landmarks (from Vision face detection)
    case leftEye
    case rightEye
    case nose
    case leftEar
    case rightEar
    
    // Left hand fingers (from VNDetectHumanHandPoseRequest)
    case leftThumbCMC, leftThumbMP, leftThumbIP, leftThumbTip
    case leftIndexMCP, leftIndexPIP, leftIndexDIP, leftIndexTip
    case leftMiddleMCP, leftMiddlePIP, leftMiddleDIP, leftMiddleTip
    case leftRingMCP, leftRingPIP, leftRingDIP, leftRingTip
    case leftPinkyMCP, leftPinkyPIP, leftPinkyDIP, leftPinkyTip
    
    // Right hand fingers
    case rightThumbCMC, rightThumbMP, rightThumbIP, rightThumbTip
    case rightIndexMCP, rightIndexPIP, rightIndexDIP, rightIndexTip
    case rightMiddleMCP, rightMiddlePIP, rightMiddleDIP, rightMiddleTip
    case rightRingMCP, rightRingPIP, rightRingDIP, rightRingTip
    case rightPinkyMCP, rightPinkyPIP, rightPinkyDIP, rightPinkyTip
    
    // MARK: - Parent bone in hierarchy
    public var parent: HumanoidBone? {
        switch self {
        case .root: return nil
        case .spine: return .root
        case .chest: return .spine
        case .neck: return .chest
        case .head: return .neck
        
        case .leftShoulder: return .chest
        case .leftUpperArm: return .leftShoulder
        case .leftForearm: return .leftUpperArm
        case .leftHand: return .leftForearm
        
        case .rightShoulder: return .chest
        case .rightUpperArm: return .rightShoulder
        case .rightForearm: return .rightUpperArm
        case .rightHand: return .rightForearm
        
        case .leftUpperLeg: return .root
        case .leftLowerLeg: return .leftUpperLeg
        case .leftFoot: return .leftLowerLeg
        
        case .rightUpperLeg: return .root
        case .rightLowerLeg: return .rightUpperLeg
        case .rightFoot: return .rightLowerLeg
        
        case .leftEye, .rightEye, .nose, .leftEar, .rightEar: return .head
        
        // Left fingers
        case .leftThumbCMC: return .leftHand
        case .leftThumbMP: return .leftThumbCMC
        case .leftThumbIP: return .leftThumbMP
        case .leftThumbTip: return .leftThumbIP
        case .leftIndexMCP: return .leftHand
        case .leftIndexPIP: return .leftIndexMCP
        case .leftIndexDIP: return .leftIndexPIP
        case .leftIndexTip: return .leftIndexDIP
        case .leftMiddleMCP: return .leftHand
        case .leftMiddlePIP: return .leftMiddleMCP
        case .leftMiddleDIP: return .leftMiddlePIP
        case .leftMiddleTip: return .leftMiddleDIP
        case .leftRingMCP: return .leftHand
        case .leftRingPIP: return .leftRingMCP
        case .leftRingDIP: return .leftRingPIP
        case .leftRingTip: return .leftRingDIP
        case .leftPinkyMCP: return .leftHand
        case .leftPinkyPIP: return .leftPinkyMCP
        case .leftPinkyDIP: return .leftPinkyPIP
        case .leftPinkyTip: return .leftPinkyDIP
        
        // Right fingers
        case .rightThumbCMC: return .rightHand
        case .rightThumbMP: return .rightThumbCMC
        case .rightThumbIP: return .rightThumbMP
        case .rightThumbTip: return .rightThumbIP
        case .rightIndexMCP: return .rightHand
        case .rightIndexPIP: return .rightIndexMCP
        case .rightIndexDIP: return .rightIndexPIP
        case .rightIndexTip: return .rightIndexDIP
        case .rightMiddleMCP: return .rightHand
        case .rightMiddlePIP: return .rightMiddleMCP
        case .rightMiddleDIP: return .rightMiddlePIP
        case .rightMiddleTip: return .rightMiddleDIP
        case .rightRingMCP: return .rightHand
        case .rightRingPIP: return .rightRingMCP
        case .rightRingDIP: return .rightRingPIP
        case .rightRingTip: return .rightRingDIP
        case .rightPinkyMCP: return .rightHand
        case .rightPinkyPIP: return .rightPinkyMCP
        case .rightPinkyDIP: return .rightPinkyPIP
        case .rightPinkyTip: return .rightPinkyDIP
        }
    }
    
    /// Children bones in hierarchy
    public var children: [HumanoidBone] {
        HumanoidBone.allCases.filter { $0.parent == self }
    }
    
    /// Whether this bone drives primary body structure (not face/fingers)
    public var isPrimaryBodyBone: Bool {
        switch self {
        case .root, .spine, .chest, .neck, .head,
             .leftShoulder, .leftUpperArm, .leftForearm, .leftHand,
             .rightShoulder, .rightUpperArm, .rightForearm, .rightHand,
             .leftUpperLeg, .leftLowerLeg, .leftFoot,
             .rightUpperLeg, .rightLowerLeg, .rightFoot:
            return true
        default:
            return false
        }
    }
    
    /// Whether this is a finger bone
    public var isFingerBone: Bool {
        rawValue.contains("Thumb") || rawValue.contains("Index") ||
        rawValue.contains("Middle") || rawValue.contains("Ring") ||
        rawValue.contains("Pinky")
    }
    
    /// USDZ/USD bone name (matches Apple's ModelIO convention)
    public var usdzBoneName: String {
        switch self {
        case .root: return "hips_joint"
        case .spine: return "spine_1_joint"
        case .chest: return "spine_2_joint"
        case .neck: return "neck_1_joint"
        case .head: return "head_joint"
        case .leftShoulder: return "left_shoulder_1_joint"
        case .leftUpperArm: return "left_arm_joint"
        case .leftForearm: return "left_forearm_joint"
        case .leftHand: return "left_hand_joint"
        case .rightShoulder: return "right_shoulder_1_joint"
        case .rightUpperArm: return "right_arm_joint"
        case .rightForearm: return "right_forearm_joint"
        case .rightHand: return "right_hand_joint"
        case .leftUpperLeg: return "left_upLeg_joint"
        case .leftLowerLeg: return "left_leg_joint"
        case .leftFoot: return "left_foot_joint"
        case .rightUpperLeg: return "right_upLeg_joint"
        case .rightLowerLeg: return "right_leg_joint"
        case .rightFoot: return "right_foot_joint"
        case .nose: return "head_joint" // Mapped to head
        case .leftEye: return "left_eye_joint"
        case .rightEye: return "right_eye_joint"
        case .leftEar: return "left_ear_joint"
        case .rightEar: return "right_ear_joint"
        default: return rawValue // Finger bones use raw value
        }
    }
    
    /// Reference rest-pose position in local space (T-pose, Y-up, meters)
    /// Used when Vision tracking data is unavailable for a joint
    public var restPosePosition: SIMD3<Float> {
        switch self {
        case .root: return SIMD3(0, 0.95, 0)
        case .spine: return SIMD3(0, 0.20, 0)
        case .chest: return SIMD3(0, 0.20, 0)
        case .neck: return SIMD3(0, 0.12, 0)
        case .head: return SIMD3(0, 0.10, 0)
        case .leftShoulder: return SIMD3(-0.08, 0, 0)
        case .leftUpperArm: return SIMD3(-0.12, 0, 0)
        case .leftForearm: return SIMD3(-0.28, 0, 0)
        case .leftHand: return SIMD3(-0.24, 0, 0)
        case .rightShoulder: return SIMD3(0.08, 0, 0)
        case .rightUpperArm: return SIMD3(0.12, 0, 0)
        case .rightForearm: return SIMD3(0.28, 0, 0)
        case .rightHand: return SIMD3(0.24, 0, 0)
        case .leftUpperLeg: return SIMD3(-0.10, -0.05, 0)
        case .leftLowerLeg: return SIMD3(0, -0.42, 0)
        case .leftFoot: return SIMD3(0, -0.42, 0.05)
        case .rightUpperLeg: return SIMD3(0.10, -0.05, 0)
        case .rightLowerLeg: return SIMD3(0, -0.42, 0)
        case .rightFoot: return SIMD3(0, -0.42, 0.05)
        default: return SIMD3(0, 0, 0)
        }
    }
}

// MARK: - Joint Transform
/// Represents a single bone's transform in the skeleton hierarchy.
public struct JointTransform {
    /// Position in normalized screen space (0-1), converted from Vision coordinates
    public var position2D: SIMD2<Float>?
    
    /// Estimated 3D position in camera-space meters
    public var position3D: SIMD3<Float>
    
    /// Local rotation relative to parent bone (quaternion)
    public var localRotation: simd_quatf
    
    /// World (model-space) rotation
    public var worldRotation: simd_quatf
    
    /// Scale factor (for proportion calibration)
    public var scale: SIMD3<Float>
    
    /// Detection confidence (0-1), from Vision framework
    public var confidence: Float
    
    /// Whether this joint was detected in the current frame
    public var isTracked: Bool
    
    public init() {
        self.position2D = nil
        self.position3D = SIMD3(0, 0, 0)
        self.localRotation = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
        self.worldRotation = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
        self.scale = SIMD3(1, 1, 1)
        self.confidence = 0.0
        self.isTracked = false
    }
}

// MARK: - Full Skeleton Pose
/// Complete skeleton pose for a single frame — all 61 joints.
public struct SkeletonPose {
    /// Joint transforms indexed by bone
    public var joints: [HumanoidBone: JointTransform]
    
    /// Timestamp of this pose capture
    public var timestamp: TimeInterval
    
    /// Whether the skeleton is currently visible/detected
    public var isVisible: Bool
    
    /// Head rotation from face detection (more accurate than body pose)
    public var headYaw: Float
    public var headPitch: Float
    public var headRoll: Float
    
    /// Face bounding box (normalized, top-left origin)
    public var faceRect: CGRect?
    
    /// Web shooting gesture state
    public var isWebShootingGesture: Bool
    public var shootingHandPosition: SIMD3<Float>?
    
    public init() {
        self.joints = [:]
        self.timestamp = 0
        self.isVisible = false
        self.headYaw = 0
        self.headPitch = 0
        self.headRoll = 0
        self.faceRect = nil
        self.isWebShootingGesture = false
        self.shootingHandPosition = nil
        
        // Initialize all joints with default transforms
        for bone in HumanoidBone.allCases {
            joints[bone] = JointTransform()
        }
    }
    
    /// Returns position of a joint, or nil if not tracked
    public func position(of bone: HumanoidBone) -> SIMD2<Float>? {
        return joints[bone]?.position2D
    }
    
    /// Returns whether a specific joint is tracked with sufficient confidence
    public func isTracked(_ bone: HumanoidBone, minConfidence: Float = 0.25) -> Bool {
        guard let joint = joints[bone] else { return false }
        return joint.isTracked && joint.confidence >= minConfidence
    }
}

// MARK: - Humanoid Skeleton Namespace
public struct HumanoidSkeleton {
    public typealias BoneName = HumanoidBone
    public static var allBones: [HumanoidBone] { HumanoidBone.allCases }
}

// MARK: - Skeleton Retargeting Result
public struct SkeletonRetargetingResult {
    public var boneTransforms: [HumanoidBone: simd_float4x4]
    public var rootPosition: SIMD3<Float>
    public var overallScale: Float
    public var confidence: Float
    
    public init(
        boneTransforms: [HumanoidBone: simd_float4x4] = [:],
        rootPosition: SIMD3<Float> = SIMD3(0, 0, 0),
        overallScale: Float = 1.0,
        confidence: Float = 1.0
    ) {
        self.boneTransforms = boneTransforms
        self.rootPosition = rootPosition
        self.overallScale = overallScale
        self.confidence = confidence
    }
}
