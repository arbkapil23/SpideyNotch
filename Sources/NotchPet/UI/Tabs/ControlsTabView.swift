import SwiftUI

public struct ControlsTabView: View {
    @ObservedObject var petState: PetState
    @ObservedObject private var systemControls = SystemControlService.shared
    @ObservedObject private var monitor = SystemMonitor.shared
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // Column 1: Audio & Environment Sliders Deck
            AudioEnvironmentCard(systemControls: systemControls)
                .frame(width: 272, height: 350)
            
            // Column 2: 6 Interactive Quick Toggles
            QuickActionsMatrixCard(petState: petState, systemControls: systemControls)
                .frame(width: 288, height: 350)
            
            // Column 3: Hardware & Telemetry Matrix
            TelemetryGlanceCard(monitor: monitor, systemControls: systemControls, petState: petState)
                .frame(width: 272, height: 350)
        }
        .frame(width: 856, height: 350)
        .onAppear {
            systemControls.fetchCurrentVolume()
        }
    }
}

// MARK: - 1. Audio & Environment Sliders Card
struct AudioEnvironmentCard: View {
    @ObservedObject var systemControls: SystemControlService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.cyan)
                Text("AUDIO & OUTPUT MATRIX")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Text("STEREO")
                    .font(.system(size: 8, weight: .black, design: .monospaced))
                    .foregroundColor(Color.cyan.opacity(0.85))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1.5)
                    .background(Color.cyan.opacity(0.12))
                    .clipShape(Capsule())
            }
            
            // Volume Slider Section
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Image(systemName: systemControls.outputVolume == 0 ? "speaker.slash.fill" : (systemControls.outputVolume < 0.5 ? "speaker.1.fill" : "speaker.3.fill"))
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("MASTER VOLUME")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text("\(Int(systemControls.outputVolume * 100))%")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(Color.cyan)
                }
                
                Slider(
                    value: Binding(
                        get: { systemControls.outputVolume },
                        set: { newVol in systemControls.setVolume(newVol) }
                    ),
                    in: 0.0...1.0
                )
                .accentColor(Color.cyan)
            }
            .padding(8)
            .background(Color.white.opacity(0.04))
            .cornerRadius(10)
            
            // Output Device & Balance Glance
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "headphones")
                        .font(.system(size: 10))
                        .foregroundColor(Color(red: 1.0, green: 0.4, blue: 0.45))
                    Text("OUTPUT DEVICE")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.55))
                    Spacer()
                    Text("BUILT-IN / AIRPLAY")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                // Audio Wave Visualizer Simulation
                HStack(spacing: 2) {
                    ForEach(0..<18, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(
                                LinearGradient(
                                    colors: [Color.red, Color.cyan],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: CGFloat(4 + (i * 7) % 18))
                    }
                }
                .frame(height: 22)
                .opacity(0.75)
            }
            .padding(8)
            .background(Color.white.opacity(0.04))
            .cornerRadius(10)
            
            Spacer()
            
            // Sound Mute Toggle Button
            Button {
                let current = systemControls.outputVolume
                systemControls.setVolume(current > 0 ? 0.0 : 0.5)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: systemControls.outputVolume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text(systemControls.outputVolume == 0 ? "UNMUTE AUDIO" : "MUTE AUDIO")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                }
                .foregroundColor(systemControls.outputVolume == 0 ? .white : Color.cyan)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(systemControls.outputVolume == 0 ? Color.red.opacity(0.40) : Color.cyan.opacity(0.14))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(systemControls.outputVolume == 0 ? Color.red.opacity(0.7) : Color.cyan.opacity(0.4), lineWidth: 0.9)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.black.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.red.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
}

// MARK: - 2. Quick Actions Matrix Card (2x3 Grid)
struct QuickActionsMatrixCard: View {
    @ObservedObject var petState: PetState
    @ObservedObject var systemControls: SystemControlService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "bolt.horizontal.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.red)
                Text("QUICK ACTION MATRIX")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Text("SPIDEY HUD")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.red.opacity(0.85))
            }
            
            // 2x3 Grid of 6 Toggles
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                // 1. Mic Mute
                QuickActionPill(
                    title: systemControls.isMicMuted ? "Mic Muted" : "Mic Active",
                    subtitle: systemControls.isMicMuted ? "Silenced" : "Live",
                    icon: systemControls.isMicMuted ? "mic.slash.fill" : "mic.fill",
                    isActive: systemControls.isMicMuted,
                    activeColor: .red
                ) {
                    systemControls.toggleMicMute()
                    petState.showToast(systemControls.isMicMuted ? "Microphone Silenced" : "Microphone Active")
                }
                
                // 2. Caffeine / Keep Awake
                QuickActionPill(
                    title: systemControls.isCaffeineActive ? "Awake" : "Sleep Mode",
                    subtitle: systemControls.isCaffeineActive ? "Active" : "Normal",
                    icon: "cup.and.saucer.fill",
                    isActive: systemControls.isCaffeineActive,
                    activeColor: Color.orange
                ) {
                    systemControls.toggleKeepAwake()
                    petState.showToast(systemControls.isCaffeineActive ? "Caffeine Awakeness On" : "Caffeine Disabled")
                }
                
                // 3. Dark Mode / Appearance
                QuickActionPill(
                    title: "Theme Mode",
                    subtitle: "Toggle Look",
                    icon: "moon.stars.fill",
                    isActive: false,
                    activeColor: Color.purple
                ) {
                    systemControls.toggleDarkMode()
                    petState.showToast("Toggled macOS Theme")
                }
                
                // 4. Lock Screen
                QuickActionPill(
                    title: "Lock Screen",
                    subtitle: "Secure Mac",
                    icon: "lock.shield.fill",
                    isActive: false,
                    activeColor: Color.cyan
                ) {
                    systemControls.lockScreen()
                }
                
                // 5. Empty Trash
                QuickActionPill(
                    title: "Empty Trash",
                    subtitle: "Purge Files",
                    icon: "trash.fill",
                    isActive: false,
                    activeColor: Color(red: 1.0, green: 0.35, blue: 0.4)
                ) {
                    if systemControls.emptyTrash() {
                        petState.showToast("Trash Emptied")
                    } else {
                        petState.showToast("Trash already empty")
                    }
                }
                
                // 6. Screenshot Glance
                QuickActionPill(
                    title: "Capture Screen",
                    subtitle: "Snapshot HUD",
                    icon: "camera.viewfinder",
                    isActive: false,
                    activeColor: Color.teal
                ) {
                    NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Screenshot.app"))
                    petState.showToast("Opening Screenshot utility")
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.black.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.red.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
}

struct QuickActionPill: View {
    let title: String
    let subtitle: String
    let icon: String
    let isActive: Bool
    let activeColor: Color
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(isActive ? activeColor : Color.white.opacity(0.08))
                            .frame(width: 24, height: 24)
                        Image(systemName: icon)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(isActive ? .black : (isHovered ? .white : activeColor))
                    }
                    Spacer()
                    if isActive {
                        Circle()
                            .fill(activeColor)
                            .frame(width: 5, height: 5)
                            .shadow(color: activeColor, radius: 2)
                    }
                }
                
                Text(title)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(subtitle)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(isActive ? activeColor : .white.opacity(0.5))
                    .lineLimit(1)
            }
            .padding(8)
            .background(
                isActive
                ? activeColor.opacity(0.18)
                : (isHovered ? Color.white.opacity(0.08) : Color.white.opacity(0.04))
            )
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isActive ? activeColor.opacity(0.6) : (isHovered ? Color.white.opacity(0.2) : Color.white.opacity(0.07)),
                        lineWidth: 0.9
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { h in
            withAnimation(.easeInOut(duration: 0.12)) { isHovered = h }
        }
    }
}

// MARK: - 3. Hardware & Telemetry Matrix Card
struct TelemetryGlanceCard: View {
    @ObservedObject var monitor: SystemMonitor
    @ObservedObject var systemControls: SystemControlService
    @ObservedObject var petState: PetState
    @ObservedObject private var aiTelemetry = AIModelTelemetryService.shared
    @ObservedObject private var aiService = AppleIntelligenceService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "gauge.with.needle.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.cyan)
                Text("SYSTEM & AI TELEMETRY")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("LIVE ANE")
                    .font(.system(size: 8, weight: .black, design: .monospaced))
                    .foregroundColor(Color.green)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1.5)
                    .background(Color.green.opacity(0.12))
                    .clipShape(Capsule())
            }
            
            // Block 1: System Telemetry (Upper Block)
            SystemHardwareBlock(monitor: monitor)
            
            // Block 2: AI Models Usage & Telemetry (Lower Block - Occupying the empty lower section)
            AIModelsTelemetryBlock(
                aiTelemetry: aiTelemetry,
                aiService: aiService,
                petState: petState
            )
            
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Color.black.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.red.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
}

// MARK: - System Hardware Telemetry Block
struct SystemHardwareBlock: View {
    @ObservedObject var monitor: SystemMonitor
    
    var cpuPercentageString: String {
        "\(Int(monitor.cpuUsage))%"
    }
    
    var memoryPercentageString: String {
        "\(Int(monitor.ramPercentage))%"
    }
    
    var batteryPercentageString: String {
        "\(monitor.batteryPercentage)%"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("HARDWARE TELEMETRY")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.cyan.opacity(0.85))
                Spacer()
            }
            
            VStack(spacing: 5) {
                TelemetryMetricBar(
                    label: "CPU LOAD",
                    value: cpuPercentageString,
                    ratio: CGFloat(monitor.cpuUsage / 100.0),
                    color: monitor.cpuUsage > 80 ? .red : .cyan
                )
                
                TelemetryMetricBar(
                    label: "RAM LOAD",
                    value: memoryPercentageString,
                    ratio: CGFloat(monitor.ramPercentage / 100.0),
                    color: monitor.ramPercentage > 85 ? .orange : Color(red: 0.7, green: 0.4, blue: 1.0)
                )
                
                TelemetryMetricBar(
                    label: "BATTERY",
                    value: batteryPercentageString,
                    ratio: CGFloat(monitor.batteryPercentage) / 100.0,
                    color: monitor.isCharging ? .cyan : (monitor.batteryPercentage <= 20 ? .red : .green)
                )
            }
            .padding(6)
            .background(Color.white.opacity(0.04))
            .cornerRadius(8)
            
            // Network & Power Status Row
            HStack(spacing: 6) {
                HStack(spacing: 3) {
                    Image(systemName: "wifi")
                        .font(.system(size: 8))
                        .foregroundColor(.green)
                    Text("ONLINE")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 2.5)
                .background(Color.green.opacity(0.10))
                .cornerRadius(4)
                
                Spacer()
                
                HStack(spacing: 3) {
                    Image(systemName: monitor.isCharging ? "bolt.fill" : "bolt.slash.fill")
                        .font(.system(size: 8))
                        .foregroundColor(monitor.isCharging ? .cyan : .orange)
                    Text(monitor.isCharging ? "CHARGING" : "BATTERY")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(monitor.isCharging ? .cyan : .orange)
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 2.5)
                .background((monitor.isCharging ? Color.cyan : Color.orange).opacity(0.10))
                .cornerRadius(4)
            }
        }
    }
}

// MARK: - AI Models Telemetry Block
struct AIModelsTelemetryBlock: View {
    @ObservedObject var aiTelemetry: AIModelTelemetryService
    @ObservedObject var aiService: AppleIntelligenceService
    @ObservedObject var petState: PetState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Header with Link to Spidey-AI
            HStack {
                HStack(spacing: 3) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.20))
                    Text("AI MODELS USAGE")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.20))
                }
                
                Spacer()
                
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        petState.activeTab = .chat
                    }
                } label: {
                    HStack(spacing: 2) {
                        Text("KEYS")
                            .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                        Image(systemName: "arrow.up.forward.app")
                            .font(.system(size: 7, weight: .bold))
                    }
                    .foregroundColor(Color.cyan)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.cyan.opacity(0.12))
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
                .help("Configure API Keys in Spidey-AI")
            }
            .padding(.top, 2)
            
            // 3 Real Usage Model Cards
            VStack(spacing: 4) {
                // 1. Claude
                AIModelUsageRow(
                    modelOption: .claude,
                    metric: aiTelemetry.claudeMetric,
                    hasKey: aiService.hasApiKey(for: .claude),
                    themeColor: Color(red: 0.95, green: 0.55, blue: 0.20),
                    petState: petState
                )
                
                // 2. ChatGPT
                AIModelUsageRow(
                    modelOption: .chatgpt,
                    metric: aiTelemetry.gptMetric,
                    hasKey: aiService.hasApiKey(for: .chatgpt),
                    themeColor: Color(red: 0.10, green: 0.78, blue: 0.55),
                    petState: petState
                )
                
                // 3. Gemini
                AIModelUsageRow(
                    modelOption: .gemini,
                    metric: aiTelemetry.geminiMetric,
                    hasKey: aiService.hasApiKey(for: .gemini),
                    themeColor: Color(red: 0.25, green: 0.60, blue: 1.0),
                    petState: petState
                )
            }
        }
    }
}

// MARK: - Individual AI Model Usage Row
struct AIModelUsageRow: View {
    let modelOption: AIModelOption
    let metric: AIModelUsageMetric
    let hasKey: Bool
    let themeColor: Color
    @ObservedObject var petState: PetState
    @State private var isHovered = false
    
    var body: some View {
        Button {
            if !hasKey {
                // Directly switch to Spidey-AI tab and select this model so user can enter key!
                AppleIntelligenceService.shared.selectedModel = modelOption
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    petState.activeTab = .chat
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: modelOption.icon)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(themeColor)
                    
                    Text(modelOption.shortName)
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("(\(metric.provider))")
                        .font(.system(size: 7))
                        .foregroundColor(.white.opacity(0.4))
                    
                    Spacer()
                    
                    if !hasKey {
                        Text("NO KEY 🔑")
                            .font(.system(size: 7, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color.orange)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(3)
                    } else if metric.totalRequests > 0 && metric.averageLatencyMs > 0 {
                        Text("\(metric.averageLatencyMs)ms")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundColor(themeColor)
                            .padding(.horizontal, 3.5)
                            .padding(.vertical, 1)
                            .background(themeColor.opacity(0.14))
                            .cornerRadius(3)
                    } else {
                        Text("ACTIVE")
                            .font(.system(size: 7, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color.green)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(3)
                    }
                }
                
                HStack {
                    if !hasKey {
                        Text("API Key required • Tap to configure")
                            .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                            .foregroundColor(Color.orange.opacity(0.85))
                    } else {
                        Text("\(metric.totalTokens.formatted()) tok • \(metric.totalRequests) req")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundColor(metric.totalRequests > 0 ? .white.opacity(0.9) : .white.opacity(0.5))
                        
                        Spacer()
                        
                        Text(metric.currentModel)
                            .font(.system(size: 7, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.4))
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4.5)
            .background(isHovered ? Color.white.opacity(0.07) : Color.white.opacity(0.035))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(hasKey ? themeColor.opacity(0.22) : Color.orange.opacity(0.25), lineWidth: 0.6)
            )
        }
        .buttonStyle(.plain)
        .onHover { h in isHovered = h }
    }
}

// MARK: - Telemetry Metric Bar
struct TelemetryMetricBar: View {
    let label: String
    let value: String
    let ratio: CGFloat
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            HStack {
                Text(label)
                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Text(value)
                    .font(.system(size: 8.5, weight: .heavy, design: .monospaced))
                    .foregroundColor(color)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(color)
                        .frame(width: max(3, geo.size.width * min(1.0, max(0.0, ratio))))
                }
            }
            .frame(height: 3.5)
        }
    }
}

