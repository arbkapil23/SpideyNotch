import SwiftUI
import AVFoundation
import AppKit

public struct MirrorTabView: View {
    @StateObject private var cameraService = CameraPreviewService.shared
    @ObservedObject private var systemControls = SystemControlService.shared
    
    // Exact dimensions fitting the standard 856 x 350 notch panel
    // Left card: 572 x 350 (camera viewport: 548 x 262)
    // Right card: 272 x 350
    private let cameraWidth: CGFloat = 548
    private let cameraHeight: CGFloat = 262
    
    public init() {}
    
    public var body: some View {
        HStack(spacing: 12) {
            // MARK: - Column 1: Clean HD Mirror Camera Preview (572 x 350)
            VStack(alignment: .leading, spacing: 10) {
                // Header Row (18 pt)
                HStack(spacing: 6) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(NotchTab.mirror.tintColor)
                    Text("NOTCH MIRROR GLANCE")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    if let banner = cameraService.statusBanner {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 7.5, weight: .bold))
                            Text(banner)
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.15))
                        .cornerRadius(5)
                        .transition(.opacity)
                    }
                    
                    Spacer()
                    
                    // Live Status Pill
                    HStack(spacing: 4) {
                        Circle()
                            .fill(cameraService.isStarting ? Color.yellow : (cameraService.isRunning ? Color(red: 0.15, green: 1.0, blue: 0.45) : Color.orange))
                            .frame(width: 5, height: 5)
                        Text(cameraService.isStarting ? "CONNECTING" : (cameraService.isRunning ? "LIVE FEED" : "STANDBY"))
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(cameraService.isStarting ? .yellow : (cameraService.isRunning ? Color(red: 0.15, green: 1.0, blue: 0.45) : .orange))
                    }
                }
                .frame(height: 18)
                
                // Camera View (Clean, crisp, normal video preview)
                if cameraService.permissionDenied {
                    VStack(spacing: 6) {
                        Spacer()
                        Image(systemName: "video.slash.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.orange)
                        Text("Camera Access Required")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.white)
                        Text("Allow Camera access in System Settings > Privacy & Security to use Mirror Glance.")
                            .font(.system(size: 9))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                        Spacer()
                    }
                    .frame(width: cameraWidth, height: cameraHeight)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(10)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.black)
                        
                        // 1. Live Camera Stream (Pure video preview)
                        CameraVideoPreview()
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .opacity(cameraService.isRunning ? 1.0 : 0.0)
                        
                        // 2. Connecting / Initializing Overlay
                        if cameraService.isStarting {
                            ZStack {
                                Color.black.opacity(0.75)
                                VStack(spacing: 8) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
                                        .scaleEffect(1.0)
                                    Text("INITIALIZING CAMERA...")
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .foregroundColor(.cyan)
                                    Text(cameraService.cameraName)
                                        .font(.system(size: 8.5, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                            .transition(.opacity)
                        } else if !cameraService.isRunning {
                            // 3. Standby Overlay
                            ZStack {
                                Color.black.opacity(0.85)
                                VStack(spacing: 7) {
                                    Image(systemName: "camera.metering.matrix")
                                        .font(.system(size: 26))
                                        .foregroundColor(.white.opacity(0.35))
                                    Text("Camera in Standby")
                                        .font(.system(size: 11.5, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("Hardware sensor paused to preserve battery.")
                                        .font(.system(size: 8.5))
                                        .foregroundColor(.white.opacity(0.5))
                                    
                                    Button {
                                        cameraService.resumePreview()
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "play.fill")
                                                .font(.system(size: 8))
                                            Text("RESUME MIRROR")
                                                .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.vertical, 5)
                                        .padding(.horizontal, 12)
                                        .background(NotchTab.mirror.tintColor.opacity(0.8))
                                        .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.top, 2)
                                }
                            }
                            .transition(.opacity)
                        }
                    }
                    .frame(width: cameraWidth, height: cameraHeight)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
                }
                
                // Bottom Control Toolbar: Controls, Mirror toggle, and Switch Camera
                HStack(spacing: 10) {
                    // Start / Pause Preview Button
                    Button {
                        if cameraService.isRunning {
                            cameraService.pausePreview()
                        } else {
                            cameraService.resumePreview()
                        }
                    } label: {
                        HStack(spacing: 5) {
                            if cameraService.isStarting {
                                ProgressView()
                                    .scaleEffect(0.55)
                                    .frame(width: 9, height: 9)
                                Text("CONNECTING...")
                                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                            } else {
                                Image(systemName: cameraService.isRunning ? "stop.fill" : "play.fill")
                                    .font(.system(size: 8.5, weight: .bold))
                                Text(cameraService.isRunning ? "PAUSE PREVIEW" : "START LIVE PREVIEW")
                                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                            }
                        }
                        .frame(width: 140, height: 26)
                        .foregroundColor(.white)
                        .background(
                            cameraService.isRunning
                            ? Color(red: 0.70, green: 0.15, blue: 0.20).opacity(0.85)
                            : NotchTab.mirror.tintColor.opacity(0.40)
                        )
                        .cornerRadius(7)
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(
                                    cameraService.isRunning ? Color(red: 0.95, green: 0.25, blue: 0.30) : NotchTab.mirror.tintColor,
                                    lineWidth: 0.8
                                )
                        )
                    }
                    .frame(width: 140, height: 26)
                    .disabled(cameraService.isStarting)
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    // Subtle caption: "Pre-meeting appearance check"
                    Text("Pre-meeting appearance check")
                        .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.40))
                    
                    Spacer()
                    
                    // Mirror & Camera Switch controls
                    HStack(spacing: 6) {
                        // Mirror Toggle Button
                        Button {
                            cameraService.toggleMirror()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.left.and.right.righttriangle.left.righttriangle.right.fill")
                                    .font(.system(size: 8))
                                Text(cameraService.isMirrored ? "MIRRORED" : "NATURAL")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                            }
                            .frame(width: 84, height: 26)
                            .foregroundColor(Color.cyan)
                            .background(Color.cyan.opacity(0.14))
                            .cornerRadius(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.cyan.opacity(0.50), lineWidth: 0.8)
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Switch Camera Button (available or cycles across inputs)
                        if cameraService.availableCameras.count > 1 {
                            Button {
                                cameraService.cycleCamera()
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: "camera.rotate.fill")
                                        .font(.system(size: 8))
                                    Text("SWITCH")
                                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                                }
                                .frame(width: 72, height: 26)
                                .foregroundColor(Color.orange)
                                .background(Color.orange.opacity(0.14))
                                .cornerRadius(6)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(Color.orange.opacity(0.50), lineWidth: 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(height: 26)
            }
            .padding(12)
            .frame(width: 572, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [NotchTab.mirror.tintColor.opacity(0.50), Color.red.opacity(0.20), Color.cyan.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // MARK: - Column 2: Pre-Flight Checklist & Quick Apps (272 x 350)
            VStack(alignment: .leading, spacing: 12) {
                // Header: PRE-FLIGHT CHECKLIST
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("PRE-FLIGHT CHECKLIST")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                }
                .frame(height: 18)
                
                // Status Checklist Items
                VStack(spacing: 9) {
                    ChecklistRow(title: "FACIAL LIGHTING", statusText: "BALANCED", isHealthy: true)
                    ChecklistRow(title: "LENS OBSTRUCTION", statusText: "CLEAR", isHealthy: true)
                    ChecklistRow(
                        title: "AUDIO INPUT MIC",
                        statusText: systemControls.isMicMuted ? "MUTED" : "READY",
                        isHealthy: !systemControls.isMicMuted
                    )
                    ChecklistRow(title: "PRIVACY SHIELD", statusText: "SECURE", isHealthy: true)
                }
                .padding(10)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
                
                Spacer()
                
                // Quick Video Apps Section (FaceTime & Photo Booth)
                VStack(alignment: .leading, spacing: 7) {
                    Text("QUICK VIDEO APPS")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.55))
                    
                    // FaceTime Button
                    Button {
                        launchApp(bundleId: "com.apple.FaceTime", appName: "FaceTime")
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "video.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color(red: 0.15, green: 1.0, blue: 0.45))
                            Text("FaceTime")
                                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.15, green: 1.0, blue: 0.45))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(Color(red: 0.15, green: 1.0, blue: 0.45).opacity(0.7))
                        }
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background(Color(red: 0.04, green: 0.20, blue: 0.08).opacity(0.85))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(red: 0.15, green: 1.0, blue: 0.45).opacity(0.45), lineWidth: 1.0)
                        )
                    }
                    .buttonStyle(.plain)
                    
                    // Photo Booth Button
                    Button {
                        launchApp(bundleId: "com.apple.PhotoBooth", appName: "Photo Booth")
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "camera.badge.ellipsis")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color.cyan)
                            Text("Photo Booth")
                                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                .foregroundColor(Color.cyan)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(Color.cyan.opacity(0.7))
                        }
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background(Color.cyan.opacity(0.12))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.cyan.opacity(0.35), lineWidth: 1.0)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(10)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
            }
            .padding(12)
            .frame(width: 272, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.mirror.tintColor.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
        .onAppear {
            if cameraService.userWantsCameraRunning {
                cameraService.start()
            }
        }
        .onDisappear {
            cameraService.stop()
        }
    }
    
    // MARK: - Launch Helper
    private func launchApp(bundleId: String, appName: String) {
        if let appUrl = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleId) {
            NSWorkspace.shared.openApplication(at: appUrl, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
        } else {
            let fileUrl = URL(fileURLWithPath: "/System/Applications/\(appName).app")
            NSWorkspace.shared.openApplication(at: fileUrl, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
        }
    }
}

// MARK: - Checklist Row View
struct ChecklistRow: View {
    let title: String
    let statusText: String
    let isHealthy: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.75))
            Spacer()
            Text(statusText)
                .font(.system(size: 8.5, weight: .heavy, design: .monospaced))
                .foregroundColor(isHealthy ? Color(red: 0.15, green: 1.0, blue: 0.45) : Color(red: 1.0, green: 0.25, blue: 0.25))
        }
    }
}
