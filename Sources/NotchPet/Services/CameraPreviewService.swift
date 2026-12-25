import Foundation
import AppKit
import AVFoundation
import SwiftUI
import Combine

public class CameraPreviewService: ObservableObject {
    public static let shared = CameraPreviewService()
    
    @Published public var isRunning: Bool = false
    @Published public var isStarting: Bool = false
    @Published public var permissionDenied: Bool = false
    @Published public var hasCamera: Bool = true
    @Published public var cameraName: String = "FaceTime HD Camera"
    @Published public var isMirrored: Bool = true
    @Published public var availableCameras: [AVCaptureDevice] = []
    @Published public var statusBanner: String? = nil
    
    private static let userWantsRunningKey = "NotchPet.Camera.userWantsRunning"
    @Published public var userWantsCameraRunning: Bool {
        didSet {
            UserDefaults.standard.set(userWantsCameraRunning, forKey: Self.userWantsRunningKey)
        }
    }
    
    public let session = AVCaptureSession()
    public let previewLayer = AVCaptureVideoPreviewLayer()
    private let sessionQueue = DispatchQueue(label: "notch.camera.session.queue", qos: .userInitiated)
    
    private var isConfigured: Bool = false
    private var currentDeviceInput: AVCaptureDeviceInput?
    
    public init() {
        self.userWantsCameraRunning = UserDefaults.standard.object(forKey: Self.userWantsRunningKey) as? Bool ?? true
        
        previewLayer.session = session
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        
        setupNotificationObservers()
        refreshCameras()
    }
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: .AVCaptureSessionDidStartRunning,
            object: session,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            self.isRunning = self.session.isRunning
            self.isStarting = false
            self.updateMirroring()
        }
        
        NotificationCenter.default.addObserver(
            forName: .AVCaptureSessionDidStopRunning,
            object: session,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            self.isRunning = self.session.isRunning
            self.isStarting = false
        }
        
        NotificationCenter.default.addObserver(
            forName: .AVCaptureSessionRuntimeError,
            object: session,
            queue: .main
        ) { [weak self] notification in
            guard let self = self else { return }
            self.isStarting = false
            self.isRunning = self.session.isRunning
            if let error = notification.userInfo?[AVCaptureSessionErrorKey] as? AVError {
                print("⚠️ Camera runtime error: \(error.localizedDescription) (code: \(error.code.rawValue))")
                if self.currentDeviceInput?.device.isConnected == false || error.code == .deviceNotConnected {
                    self.fallbackToMainCamera(reason: "Runtime error / device disconnected: \(error.localizedDescription)")
                }
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .AVCaptureSessionWasInterrupted,
            object: session,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            print("⚠️ Camera session interrupted")
            if self.currentDeviceInput?.device.isConnected == false {
                self.fallbackToMainCamera(reason: "Active camera was interrupted/disconnected")
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: AVCaptureDevice.wasDisconnectedNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self else { return }
            self.refreshCameras()
            
            let disconnectedDevice = notification.object as? AVCaptureDevice
            let disconnectedID = disconnectedDevice?.uniqueID
            let activeID = self.currentDeviceInput?.device.uniqueID
            
            print("🔌 Device disconnected: \(disconnectedDevice?.localizedName ?? "Unknown"). Active was: \(self.currentDeviceInput?.device.localizedName ?? "None")")
            
            if (disconnectedID != nil && disconnectedID == activeID) || self.currentDeviceInput?.device.isConnected == false {
                self.fallbackToMainCamera(reason: "Device '\(disconnectedDevice?.localizedName ?? "External")' disconnected")
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: AVCaptureDevice.wasConnectedNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self else { return }
            self.refreshCameras()
            if let connectedDevice = notification.object as? AVCaptureDevice {
                print("🔌 Device connected: \(connectedDevice.localizedName)")
            }
        }
    }
    
    public func refreshCameras() {
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .external],
            mediaType: .video,
            position: .unspecified
        )
        self.availableCameras = discovery.devices
        self.hasCamera = !discovery.devices.isEmpty
        
        if let current = currentDeviceInput?.device, discovery.devices.contains(current) {
            cameraName = current.localizedName
        } else if let builtin = discovery.devices.first(where: { $0.deviceType == .builtInWideAngleCamera }) {
            cameraName = builtin.localizedName
        } else if let first = discovery.devices.first {
            cameraName = first.localizedName
        } else {
            cameraName = "No Camera Detected"
        }
    }
    
    public func fallbackToMainCamera(reason: String = "External camera disconnected") {
        refreshCameras()
        
        // Find main camera: prioritize built-in webcam
        guard let mainCamera = availableCameras.first(where: { $0.deviceType == .builtInWideAngleCamera })
                ?? availableCameras.first else {
            DispatchQueue.main.async {
                self.cameraName = "No Camera Detected"
                self.hasCamera = false
                self.isRunning = false
                self.isStarting = false
                self.statusBanner = "No camera detected"
            }
            return
        }
        
        print("🔄 \(reason). Auto-switching to main camera: \(mainCamera.localizedName)")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.statusBanner = "Switched to \(mainCamera.localizedName)"
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [weak self] in
                if self?.statusBanner?.contains(mainCamera.localizedName) == true {
                    self?.statusBanner = nil
                }
            }
        }
        
        switchCamera(to: mainCamera)
    }
    
    public func toggleMirror() {
        isMirrored.toggle()
        updateMirroring()
    }
    
    public func updateMirroring() {
        if Thread.isMainThread {
            applyMirroring()
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.applyMirroring()
            }
        }
    }
    
    private func applyMirroring() {
        if let conn = previewLayer.connection, conn.isVideoMirroringSupported {
            conn.automaticallyAdjustsVideoMirroring = false
            conn.isVideoMirrored = isMirrored
        }
    }
    
    public func cycleCamera() {
        refreshCameras()
        guard availableCameras.count > 1 else { return }
        
        let currentIndex: Int
        if let current = currentDeviceInput?.device,
           let idx = availableCameras.firstIndex(of: current) {
            currentIndex = idx
        } else {
            currentIndex = 0
        }
        
        let nextIndex = (currentIndex + 1) % availableCameras.count
        switchCamera(to: availableCameras[nextIndex])
    }
    
    public func pausePreview() {
        userWantsCameraRunning = false
        stop()
    }
    
    public func resumePreview() {
        userWantsCameraRunning = true
        start()
    }
    
    public func switchCamera(to device: AVCaptureDevice) {
        userWantsCameraRunning = true
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            self.session.beginConfiguration()
            
            if let current = self.currentDeviceInput {
                self.session.removeInput(current)
            }
            
            if let newInput = try? AVCaptureDeviceInput(device: device),
               self.session.canAddInput(newInput) {
                self.session.addInput(newInput)
                self.currentDeviceInput = newInput
                DispatchQueue.main.async {
                    self.cameraName = device.localizedName
                }
            }
            
            self.session.commitConfiguration()
            
            if !self.session.isRunning {
                self.session.startRunning()
            }
            
            DispatchQueue.main.async {
                self.isRunning = self.session.isRunning
                self.isStarting = false
                self.updateMirroring()
            }
        }
    }
    
    public func start() {
        refreshCameras()
        
        // If current camera was disconnected, immediately switch to main camera
        if let current = currentDeviceInput?.device, !current.isConnected {
            fallbackToMainCamera(reason: "Active camera disconnected")
            return
        }
        
        guard hasCamera else {
            DispatchQueue.main.async {
                self.permissionDenied = true
                self.isRunning = false
                self.isStarting = false
            }
            return
        }
        
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            executeStart()
        case .notDetermined:
            DispatchQueue.main.async {
                self.isStarting = true
            }
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.executeStart()
                    } else {
                        self?.permissionDenied = true
                        self?.isStarting = false
                    }
                }
            }
        case .denied, .restricted:
            DispatchQueue.main.async {
                self.permissionDenied = true
                self.isStarting = false
            }
        @unknown default:
            break
        }
    }
    
    private func executeStart() {
        DispatchQueue.main.async {
            if self.session.isRunning {
                self.isRunning = true
                self.isStarting = false
                self.updateMirroring()
                return
            }
            self.isStarting = true
        }
        
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            
            self.configureSessionIfNeeded()
            
            if !self.session.isRunning {
                self.session.startRunning()
            }
            
            DispatchQueue.main.async {
                self.isRunning = self.session.isRunning
                self.isStarting = false
                self.permissionDenied = false
                self.updateMirroring()
            }
        }
    }
    
    private func configureSessionIfNeeded() {
        guard !isConfigured else {
            if let input = currentDeviceInput {
                if !input.device.isConnected {
                    print("⚠️ Current camera is disconnected during session configure! Falling back.")
                    fallbackToMainCamera(reason: "Active camera was disconnected")
                    return
                }
                if !session.inputs.contains(input) {
                    session.beginConfiguration()
                    if session.canAddInput(input) {
                        session.addInput(input)
                    }
                    session.commitConfiguration()
                }
            } else {
                fallbackToMainCamera(reason: "No active camera input")
            }
            return
        }
        
        session.beginConfiguration()
        session.sessionPreset = .high
        
        // Remove any old outputs if present to ensure clean hardware preview
        for output in session.outputs {
            session.removeOutput(output)
        }
        
        // Prioritize built-in camera
        let targetDevice = availableCameras.first(where: { $0.deviceType == .builtInWideAngleCamera })
            ?? availableCameras.first
            ?? AVCaptureDevice.default(for: .video)
        
        if let device = targetDevice,
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
            self.currentDeviceInput = input
            DispatchQueue.main.async {
                self.cameraName = device.localizedName
            }
        }
        
        session.commitConfiguration()
        isConfigured = true
    }
    
    public func stop() {
        DispatchQueue.main.async {
            self.isStarting = false
        }
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
            DispatchQueue.main.async {
                self.isRunning = self.session.isRunning
                self.isStarting = false
            }
        }
    }
}

public struct CameraVideoPreview: NSViewRepresentable {
    public init() {}
    
    public func makeNSView(context: Context) -> CameraPreviewNSView {
        let view = CameraPreviewNSView()
        return view
    }
    
    public func updateNSView(_ nsView: CameraPreviewNSView, context: Context) {
        nsView.updateFrame()
    }
}

public class CameraPreviewNSView: NSView {
    public override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layerContentsRedrawPolicy = .onSetNeedsDisplay
        setupLayer()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        layerContentsRedrawPolicy = .onSetNeedsDisplay
        setupLayer()
    }
    
    public func setupLayer() {
        let preview = CameraPreviewService.shared.previewLayer
        preview.videoGravity = .resizeAspectFill
        preview.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        
        if preview.superlayer != layer {
            preview.removeFromSuperlayer()
            layer?.addSublayer(preview)
        }
        
        updateFrame()
        CameraPreviewService.shared.updateMirroring()
    }
    
    public func updateFrame() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        CameraPreviewService.shared.previewLayer.frame = bounds
        CATransaction.commit()
    }
    
    public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        updateFrame()
    }
    
    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            setupLayer()
        }
    }
    
    public override func layout() {
        super.layout()
        updateFrame()
    }
}
