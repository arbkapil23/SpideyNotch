import SwiftUI

public struct NotchHUDView: View {
    @ObservedObject var petState: PetState
    @ObservedObject var monitor: SystemMonitor
    @ObservedObject private var clipboardMonitor = ClipboardMonitor.shared
    
    public init(petState: PetState, monitor: SystemMonitor) {
        self.petState = petState
        self.monitor = monitor
    }
    
    public var body: some View {
        VStack(spacing: 8) {
            // Header & Tab Switcher Bar
            NotchHeaderBar(petState: petState)
                .zIndex(10)
            
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.0), Color.white.opacity(0.12), Color.white.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
            
            // Active Tab Content View with Floating Toast Notification Overlay
            ZStack(alignment: .bottom) {
                ZStack(alignment: .top) {
                    switch petState.activeTab {
                    case .calendar:
                        CalendarTabView()
                    case .media:
                        MediaDeckTabView()
                    case .controls:
                        ControlsTabView(petState: petState)
                    case .timer:
                        TimerTabView(petState: petState)
                    case .notes:
                        NotesTabView(petState: petState)
                    case .shelf:
                        ShelfTabView(petState: petState)
                    case .clipboard:
                        ClipboardTabView(clipboardMonitor: clipboardMonitor, petState: petState)
                    case .mirror:
                        MirrorTabView()
                    case .reminders:
                        WebRemindersTabView()
                    case .weather:
                        WeatherTabView()
                    case .chat:
                        SpideyChatTabView(petState: petState)
                    case .prompter:
                        TeleprompterTabView(petState: petState)
                    }
                }
                .frame(width: 856, height: 350, alignment: .top)
                .contentShape(Rectangle())
                .clipped()
                .transition(.opacity)
                
                // Floating Toast Notification Overlay (Does NOT shift layout or alter height!)
                if let toast = petState.toastMessage {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                        Text(toast)
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6.5)
                    .background(
                        Capsule()
                            .fill(Color(white: 0.08).opacity(0.92))
                    )
                    .overlay(
                        Capsule()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.green.opacity(0.85), Color.cyan.opacity(0.65)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
                    .shadow(color: Color.green.opacity(0.4), radius: 8, x: 0, y: 2)
                    .padding(.bottom, 10)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.88).combined(with: .opacity).combined(with: .move(edge: .bottom)),
                        removal: .opacity.combined(with: .scale(scale: 0.95))
                    ))
                }
            }
            .frame(width: 856, height: 350)
            .contentShape(Rectangle())
        }
        .padding(.horizontal, 0)
        .padding(.top, 2)
        .padding(.bottom, 4)
        .frame(width: 856)
    }
}

// MARK: - Modern Telemetry Stats Tab View

struct StatsTabView: View {
    @ObservedObject var monitor: SystemMonitor
    
    var body: some View {
        VStack(spacing: 8) {
            // CPU Metric Card
            GlassTelemetryCard(
                icon: "cpu",
                title: "PROCESSOR (CPU)",
                valueText: String(format: "%.1f%%", monitor.cpuUsage),
                subText: monitor.cpuUsage > 75 ? "Heavy Load" : (monitor.cpuUsage > 40 ? "Active" : "Optimal"),
                progress: monitor.cpuUsage / 100.0,
                accentColor: monitor.cpuUsage > 75 ? .red : (monitor.cpuUsage > 45 ? .orange : Color(red: 0.0, green: 0.88, blue: 1.0))
            )
            
            // RAM Metric Card
            GlassTelemetryCard(
                icon: "memorychip",
                title: "UNIFIED MEMORY",
                valueText: String(format: "%.1f GB", monitor.ramUsageGB),
                subText: String(format: "%.0f%% of %.0f GB Total", monitor.ramPercentage, monitor.ramTotalGB),
                progress: monitor.ramPercentage / 100.0,
                accentColor: monitor.ramPercentage > 85 ? .red : Color(red: 0.65, green: 0.45, blue: 0.95)
            )
            
            // Battery & Power Card
            GlassTelemetryCard(
                icon: monitor.isCharging ? "bolt.fill" : "battery.100",
                title: "BATTERY & POWER",
                valueText: "\(monitor.batteryPercentage)%",
                subText: monitor.isCharging ? "MagSafe Connected" : "On Battery Power",
                progress: Double(monitor.batteryPercentage) / 100.0,
                accentColor: monitor.batteryPercentage < 20 ? .red : Color(red: 0.10, green: 0.85, blue: 0.45)
            )
        }
    }
}

struct GlassTelemetryCard: View {
    let icon: String
    let title: String
    let valueText: String
    let subText: String
    let progress: Double
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 5) {
            HStack(alignment: .center, spacing: 8) {
                // Icon with subtle glow badge
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(accentColor.opacity(0.18))
                        .frame(width: 24, height: 24)
                    
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(accentColor)
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.5))
                    Text(subText)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                }
                
                Spacer()
                
                Text(valueText)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            
            // Modern Neon Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 5)
                    
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [accentColor.opacity(0.7), accentColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(5, geo.size.width * CGFloat(min(1.0, max(0.0, progress)))), height: 5)
                        .shadow(color: accentColor.opacity(0.5), radius: 3, x: 0, y: 0)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.04))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.06), lineWidth: 0.8)
        )
    }
}
