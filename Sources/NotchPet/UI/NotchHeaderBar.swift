import SwiftUI

public struct NotchHeaderBar: View {
    @ObservedObject var petState: PetState
    @ObservedObject var monitor = SystemMonitor.shared
    @ObservedObject var settings = AppSettings.shared
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    public var body: some View {
        VStack(spacing: 8) {
            // Top Status & Header Row
            HStack(spacing: 8) {
                // Spidey Avatar Emblem with cyan neon halo ring
                ZStack {
                    Circle()
                        .stroke(Color.cyan.opacity(0.7), lineWidth: 1.5)
                        .frame(width: 30, height: 30)
                        .shadow(color: Color.cyan.opacity(0.8), radius: 4)
                    
                    SpideyAvatarView(gaze: petState.cursorGaze, size: 27, showGlow: false)
                }
                
                // Brand Typography & Metallic "PRO" Pill
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("SPIDEY-NOTCH")
                            .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("PRO")
                            .font(.system(size: 8.5, weight: .black, design: .rounded))
                            .foregroundColor(.black)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(
                                LinearGradient(
                                    colors: [Color(white: 0.98), Color(white: 0.72)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Capsule())
                    }
                    
                    Text("ACTIVE | WEB: 2026")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.red.opacity(0.85))
                }
                
                Spacer()
                
                // Trailing HUD Controls: Equal Margins & Centered Alignment
                HStack(alignment: .center, spacing: 10) {
                    // Spider Battery: 3D Red Cylinder with Spider Logo + Percentage
                    SpiderBatteryCellView(percentage: monitor.batteryPercentage, isCharging: monitor.isCharging)
                    
                    // Live Timer Badge (if timer active)
                    if petState.isTimerRunning {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 5, height: 5)
                            Text(formatSeconds(petState.timerRemainingSeconds))
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.green)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.green.opacity(0.15))
                        .cornerRadius(6)
                    }
                    
                    // Settings Button: Dual State (Normal: Red Tech Gear | Charging: Glowing Cyan Spidey Face)
                    BlueSpideySettingsButton(isCharging: monitor.isCharging)
                    
                    // Close HUD Button: Dual State (Normal: Deep Red Glass | Charging: Electric Cyan Glass + Spin)
                    SpideyCloseButton(petState: petState, isCharging: monitor.isCharging)
                }
            }
            .padding(.top, 4)
            .padding(.horizontal, 4)
            
            // Scrollable Tab Switcher Bar with Auto-Scroll & Cyber Navigation Chevrons
            ScrollViewReader { proxy in
                HStack(spacing: 4) {
                    // Left Chevron (Scroll to previous tab)
                    Button {
                        scrollTab(direction: -1, proxy: proxy)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white.opacity(0.60))
                            .frame(width: 18, height: 26)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(5)
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.08), lineWidth: 0.6))
                    }
                    .buttonStyle(.plain)
                    .help("Previous Tab (←)")
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: settings.tabDisplayStyle == .iconOnly ? 8 : 7) {
                            ForEach(settings.visibleTabs) { tab in
                                let isSelected = petState.activeTab == tab
                                Button {
                                    withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                                        petState.activeTab = tab
                                    }
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: tab.iconName)
                                            .font(.system(size: settings.tabDisplayStyle == .iconOnly ? 11.5 : 10.5, weight: .bold))
                                        
                                        if settings.tabDisplayStyle == .iconAndName {
                                            Text(tab.rawValue)
                                                .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                                        }
                                    }
                                    .foregroundColor(isSelected ? Color.cyan : Color.white.opacity(0.85))
                                    .padding(.horizontal, settings.tabDisplayStyle == .iconOnly ? 9 : 11)
                                    .padding(.vertical, 5.5)
                                    .background(
                                        ZStack {
                                            if isSelected {
                                                Capsule()
                                                    .fill(Color.cyan.opacity(0.12))
                                            } else {
                                                Capsule()
                                                    .fill(Color.black.opacity(0.45))
                                            }
                                        }
                                    )
                                    .overlay(
                                        Capsule()
                                            .stroke(
                                                isSelected ? Color.cyan : Color.red.opacity(0.40),
                                                lineWidth: isSelected ? 1.4 : 0.9
                                            )
                                            .shadow(color: isSelected ? Color.cyan.opacity(0.7) : .clear, radius: 4)
                                    )
                                }
                                .buttonStyle(.plain)
                                .id(tab)
                                .help(tab.rawValue)
                            }
                        }
                        .padding(.horizontal, 2)
                        .padding(.vertical, 2)
                    }
                    .contentShape(Rectangle())
                    
                    // Right Chevron (Scroll to next tab)
                    Button {
                        scrollTab(direction: 1, proxy: proxy)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white.opacity(0.60))
                            .frame(width: 18, height: 26)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(5)
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.08), lineWidth: 0.6))
                    }
                    .buttonStyle(.plain)
                    .help("Next Tab (→)")
                }
                .onAppear {
                    proxy.scrollTo(petState.activeTab, anchor: .center)
                }
                .onChange(of: petState.activeTab) { _, newTab in
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        proxy.scrollTo(newTab, anchor: .center)
                    }
                }
            }
            .onReceive(settings.$hiddenTabs) { _ in
                if !settings.visibleTabs.contains(petState.activeTab) {
                    if let first = settings.visibleTabs.first {
                        petState.activeTab = first
                    }
                }
            }
        }
    }
    
    private func scrollTab(direction: Int, proxy: ScrollViewProxy) {
        let tabs = settings.visibleTabs
        guard !tabs.isEmpty, let currentIndex = tabs.firstIndex(of: petState.activeTab) else { return }
        let nextIndex = (currentIndex + direction + tabs.count) % tabs.count
        let targetTab = tabs[nextIndex]
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            petState.activeTab = targetTab
            proxy.scrollTo(targetTab, anchor: .center)
        }
    }
    
    private func formatSeconds(_ totalSeconds: Int) -> String {
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

