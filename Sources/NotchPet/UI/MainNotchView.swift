import SwiftUI
import Combine

public struct MainNotchView: View {
    @ObservedObject var petState: PetState
    @ObservedObject var monitor: SystemMonitor
    @ObservedObject var mediaService: MediaService
    @ObservedObject var ambiance: AmbianceSoundManager
    @ObservedObject var settings = AppSettings.shared
    @ObservedObject var remindersService = AppleRemindersService.shared
    
    let metrics = MacNotchMetrics.current
    
    public init(
        petState: PetState,
        monitor: SystemMonitor,
        mediaService: MediaService = .shared,
        ambiance: AmbianceSoundManager = .shared
    ) {
        self.petState = petState
        self.monitor = monitor
        self.mediaService = mediaService
        self.ambiance = ambiance
    }
    
    private var isMusicRunning: Bool {
        mediaService.isPlaying || ambiance.isPlaying
    }
    
    private var showRightPill: Bool {
        petState.isTimerRunning || (isMusicRunning && settings.audioVisualizerEnabled)
    }
    
    public var body: some View {
        let currentWidth: CGFloat = petState.isExpanded ? 926 : metrics.width
        let currentHeight: CGFloat = petState.isExpanded ? 468 : metrics.height
        let currentTopRadius: CGFloat = petState.isExpanded ? 18 : 6
        let currentBottomRadius: CGFloat = petState.isExpanded ? 26 : 14
        let notchGap: CGFloat = 8
        let avatarSize: CGFloat = min(26, max(22, metrics.height - 7))
        let wingWidth: CGFloat = 72
        
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                DropZoneView(petState: petState) {
                    ZStack(alignment: .top) {
                        // MARK: - Central Morphing Notch Shape (Expands symmetrically from Center)
                        ZStack(alignment: .top) {
                            if petState.isExpanded {
                                SpideyVerseNotchBackgroundView()
                                    .clipShape(
                                        NotchShape(
                                            topCornerRadius: currentTopRadius,
                                            bottomCornerRadius: currentBottomRadius
                                        )
                                    )
                            } else {
                                NotchShape(
                                    topCornerRadius: currentTopRadius,
                                    bottomCornerRadius: currentBottomRadius
                                )
                                .fill(Color.black)
                            }
                            
                            // Top camera notch edge seam (always pure black matching camera bezel)
                            Rectangle()
                                .fill(Color.black)
                                .frame(height: 1)
                                .padding(.horizontal, currentTopRadius)
                            
                            // Glowing Spider-Verse Border
                            Group {
                                if petState.isExpanded {
                                    NotchShape(
                                        topCornerRadius: currentTopRadius,
                                        bottomCornerRadius: currentBottomRadius
                                    )
                                    .stroke(
                                        LinearGradient(
                                            stops: [
                                                .init(color: settings.currentTheme.primaryColor.opacity(0.85), location: 0.0),
                                                .init(color: settings.currentTheme.primaryColor.opacity(0.60), location: 0.45),
                                                .init(color: settings.currentTheme.secondaryColor.opacity(0.70), location: 1.0)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.3
                                    )
                                    .shadow(color: settings.currentTheme.primaryColor.opacity(0.35), radius: 6, x: 0, y: 2)
                                } else if petState.isTargetedForDrop {
                                    NotchShape(
                                        topCornerRadius: currentTopRadius,
                                        bottomCornerRadius: currentBottomRadius
                                    )
                                    .stroke(Color.cyan, lineWidth: 1.5)
                                } else if petState.isHovered && settings.openTrigger == .click {
                                    NotchShape(
                                        topCornerRadius: currentTopRadius,
                                        bottomCornerRadius: currentBottomRadius
                                    )
                                    .stroke(settings.currentTheme.primaryColor.opacity(0.85), lineWidth: 1.2)
                                    .shadow(color: settings.currentTheme.primaryColor.opacity(0.6), radius: 4)
                                }
                            }
                            
                            // Expanded HUD Content (smoothly fades and scales from center)
                            if petState.isExpanded {
                                NotchHUDView(petState: petState, monitor: monitor)
                                    .padding(.top, 4)
                                    .padding(.horizontal, 35)
                                    .padding(.bottom, 6)
                                    .transition(
                                        .opacity.combined(with: .scale(scale: 0.97, anchor: .top))
                                    )
                            }
                        }
                        .frame(width: currentWidth, height: currentHeight, alignment: .top)
                        .clipped() // Clipped only applies to the central notch shape and its HUD
                        
                        // MARK: - Left & Right Wings (BoringNotch Architecture: Symmetrical, Equidistant, Unclipped)
                        if !petState.isExpanded {
                            HStack(spacing: 0) {
                                // Left Wing: Floating Spidey Tracking Cursor (Toggled via Menu Bar)
                                if petState.isSpideyVisible {
                                    HStack(spacing: 0) {
                                        Spacer(minLength: 0)
                                        SpideyAvatarView(
                                            gaze: petState.cursorGaze,
                                            size: avatarSize,
                                            showGlow: true,
                                            glowColor: Color(red: 1.0, green: 0.15, blue: 0.25)
                                        )
                                    }
                                    .frame(width: wingWidth, height: metrics.height)
                                    .padding(.trailing, notchGap)
                                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                                } else {
                                    Color.clear
                                        .frame(width: wingWidth, height: metrics.height)
                                        .padding(.trailing, notchGap)
                                }
                                
                                // Center Spacer: Matches physical notch width exactly so wings sit outside notch
                                Color.clear
                                    .frame(width: metrics.width, height: metrics.height)
                                
                                // Right Wing: Timer (Priority) or Compact Music Animation
                                HStack(spacing: 0) {
                                    if showRightPill {
                                        RightStatusPillView(
                                            petState: petState,
                                            mediaService: mediaService,
                                            ambiance: ambiance
                                        )
                                    }
                                    Spacer(minLength: 0)
                                }
                                .frame(width: wingWidth, height: metrics.height)
                                .padding(.leading, notchGap)
                            }
                            .frame(width: metrics.width + (wingWidth + notchGap) * 2, height: metrics.height, alignment: .center)
                            .transition(.opacity)
                        }
                    }
                    .onTapGesture {
                        if !petState.isExpanded {
                            petState.toggleExpanded()
                        }
                    }
                }
                
                Spacer(minLength: 0)
            }
            
            // MARK: - Floating Reminder Notification Banner (Directly Beneath Notch)
            if !petState.isExpanded, let alert = remindersService.activeReminderAlert {
                NotchReminderNotificationBanner(
                    item: alert,
                    onComplete: {
                        remindersService.completeActiveAlert()
                        petState.showToast("Completed: \(alert.title)")
                    },
                    onDismiss: {
                        remindersService.dismissActiveAlert()
                    }
                )
                .padding(.top, metrics.height + 4)
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.90)),
                    removal: .move(edge: .top).combined(with: .opacity)
                ))
                .zIndex(200)
            }
        }
        .frame(maxWidth: NotchPanel.defaultWidth, maxHeight: NotchPanel.defaultHeight, alignment: .top)
        .ignoresSafeArea(.all)
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: petState.isExpanded)
        .animation(.spring(response: 0.28, dampingFraction: 0.80), value: showRightPill)
    }
}

// MARK: - Right Status Pill (Timer has Priority; Music only when running; exact same size)

struct RightStatusPillView: View {
    @ObservedObject var petState: PetState
    @ObservedObject var mediaService: MediaService
    @ObservedObject var ambiance: AmbianceSoundManager
    @ObservedObject var visualizer = EqualizerVisualizerModel.shared
    
    private var isMusicRunning: Bool {
        mediaService.isPlaying || ambiance.isPlaying
    }
    
    private var theme: CyberTheme {
        AppSettings.shared.currentTheme
    }
    
    var body: some View {
        HStack(spacing: 4) {
            if petState.isTimerRunning {
                // Priority 1: Focus Timer Countdown
                Image(systemName: "timer")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundColor(theme.primaryColor)
                Text(formatSeconds(petState.timerRemainingSeconds))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            } else if isMusicRunning {
                // Priority 2: Dynamic Beat-Synced Music Animation
                HStack(alignment: .center, spacing: 2) {
                    ForEach(0..<9, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        theme.primaryColor,
                                        theme.secondaryColor
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 2.0, height: visualizer.pillBars[i])
                    }
                }
                .frame(width: 36, height: 16)
                .animation(.easeOut(duration: 0.06), value: visualizer.pillBars)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 22)
        .background(Color.black.opacity(0.85))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            theme.primaryColor.opacity(0.80 + Double(visualizer.beatPulse) * 0.20),
                            theme.secondaryColor.opacity(0.40 + Double(visualizer.beatPulse) * 0.30)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9 + CGFloat(visualizer.beatPulse) * 0.4
                )
                .shadow(color: theme.primaryColor.opacity(0.4 + Double(visualizer.beatPulse) * 0.4), radius: 3 + visualizer.beatPulse * 2)
        )
    }
    
    private func formatSeconds(_ secs: Int) -> String {
        let m = secs / 60
        let s = secs % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Notch Reminder Pop-Up Notification Banner (Directly Beneath Notch)

struct NotchReminderNotificationBanner: View {
    let item: AppleReminderItem
    let onComplete: () -> Void
    let onDismiss: () -> Void
    
    private var theme: CyberTheme {
        AppSettings.shared.currentTheme
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Alarm / Bell animated badge
            ZStack {
                Circle()
                    .fill(item.listColor.opacity(0.20))
                    .frame(width: 26, height: 26)
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(item.listColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(item.title)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if item.priority > 0 {
                        Text(String(repeating: "!", count: item.priority == 1 ? 3 : (item.priority == 5 ? 2 : 1)))
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.red)
                    }
                }
                
                HStack(spacing: 6) {
                    Text(item.listTitle.uppercased())
                        .font(.system(size: 8, weight: .heavy, design: .monospaced))
                        .foregroundColor(item.listColor)
                    
                    if let due = item.dueDate {
                        Text(item.hasTime ? due.formatted(date: .omitted, time: .shortened) : "Today")
                            .font(.system(size: 8, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.65))
                    }
                }
            }
            
            Spacer(minLength: 4)
            
            // Action Buttons
            HStack(spacing: 5) {
                // Complete Button
                Button {
                    onComplete()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .bold))
                        Text("Done")
                            .font(.system(size: 9, weight: .heavy))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3.5)
                    .background(Color.green)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                
                // Dismiss Button
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white.opacity(0.65))
                        .frame(width: 18, height: 18)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(width: 290)
        .background(
            Color.black.opacity(0.92)
                .background(.ultraThinMaterial)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [item.listColor.opacity(0.8), theme.primaryColor.opacity(0.6), Color.cyan.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
        .shadow(color: item.listColor.opacity(0.35), radius: 8, y: 3)
    }
}

