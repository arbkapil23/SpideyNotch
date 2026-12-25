import SwiftUI

public struct SettingsView: View {
    @ObservedObject var settings = AppSettings.shared
    @State private var selectedTab: SettingsTab = .general
    @State private var searchQuery: String = ""
    @State private var draggedTab: NotchTab? = nil
    @State private var draggedApp: QuickLaunchApp? = nil
    
    // Spidey Fashion State
    @State private var selectedWardrobeSuit: SpideySuitType = .ironSpider
    @State private var spiderSenseGlow: Bool = true
    @State private var cyberWebOverlay: Bool = true
    
    public init() {}
    
    public enum SettingsTab: String, CaseIterable, Identifiable {
        case general = "General"
        case ai = "Suit AI & AFM"
        case tabs = "HUD Tabs"
        case quickApps = "Spider Apps"
        case appearance = "Spidey Fashion"
        case timer = "Focus Timer"
        case shortcuts = "Shortcuts"
        case about = "About"
        
        public var id: String { rawValue }
        
        public var icon: String {
            switch self {
            case .general: return "gearshape.fill"
            case .ai: return "sparkles"
            case .tabs: return "square.grid.2x2.fill"
            case .quickApps: return "app.badge.fill"
            case .appearance: return "tshirt.fill"
            case .timer: return "timer"
            case .shortcuts: return "keyboard.fill"
            case .about: return "info.circle.fill"
            }
        }
        
        public var iconColor: Color {
            switch self {
            case .general: return Color.gray
            case .ai: return Color(red: 0.85, green: 0.35, blue: 1.0)
            case .tabs: return Color.blue
            case .quickApps: return Color.red
            case .appearance: return Color.purple
            case .timer: return Color.orange
            case .shortcuts: return Color.green
            case .about: return Color.cyan
            }
        }
        
        public var subtitle: String {
            switch self {
            case .general: return "Notch behaviors, launch triggers & startup"
            case .ai: return "Apple Intelligence on-device foundation model & Karen persona"
            case .tabs: return "Order, visibility & header styling of multiverse tabs"
            case .quickApps: return "Quick launch dock apps, custom tools & reordering"
            case .appearance: return "Spider-Man suits, nanotech wardrobe & visual effects"
            case .timer: return "Productivity sprints, Apple chimes & telemetry"
            case .shortcuts: return "System-wide Carbon hotkeys & keyboard controls"
            case .about: return "Spidey-Notch architecture & Stark Tech license"
            }
        }
    }
    
    public var body: some View {
        HStack(spacing: 0) {
            // MARK: - Left Sidebar (Apple System Settings Style, 240 pt)
            VStack(spacing: 0) {
                // Spider-Man ID Profile Card (Top of Sidebar)
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        // Glowing Spidey Mask Avatar
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.red, Color.purple, Color.cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 44, height: 44)
                                .shadow(color: Color.red.opacity(0.4), radius: 6)
                            
                            Image(systemName: "figure.walk.motion")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Peter Parker")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Spider-Man • Earth-616")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundColor(.white.opacity(0.65))
                            
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 5, height: 5)
                                Text("HUD ONLINE")
                                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(.green)
                            }
                        }
                        Spacer()
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.red.opacity(0.5), Color.cyan.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.8
                            )
                    )
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 10)
                
                // Search Field
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.4))
                    
                    TextField("Search Settings", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11.5))
                        .foregroundColor(.white)
                    
                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.06))
                .cornerRadius(7)
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
                
                // Sidebar Navigation List
                ScrollView {
                    VStack(spacing: 3) {
                        let filtered = filteredTabs
                        ForEach(filtered) { tab in
                            let isSel = selectedTab == tab
                            Button {
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    selectedTab = tab
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    // Apple Squircle Icon
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(tab.iconColor)
                                            .frame(width: 24, height: 24)
                                        Image(systemName: tab.icon)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    
                                    Text(tab.rawValue)
                                        .font(.system(size: 12, weight: isSel ? .heavy : .medium, design: .rounded))
                                        .foregroundColor(isSel ? .white : .white.opacity(0.85))
                                    
                                    Spacer()
                                    
                                    if isSel {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .background(isSel ? Color.white.opacity(0.12) : Color.clear)
                                .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                }
                
                Spacer(minLength: 0)
                
                // Bottom Sidebar Footer
                Divider().background(Color.white.opacity(0.08))
                
                HStack {
                    Button("Reset All Defaults") {
                        settings.resetToDefaults()
                    }
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.55))
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    Text("v1.0.0 (Earth-616)")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.cyan.opacity(0.7))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
            .frame(width: 240)
            .background(Color(red: 0.10, green: 0.10, blue: 0.13))
            
            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 1)
            
            // MARK: - Right Content Pane (Apple Inset Grouped Style)
            VStack(spacing: 0) {
                // Header of Content Pane
                HStack(alignment: .center, spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(selectedTab.iconColor.opacity(0.2))
                            .frame(width: 32, height: 32)
                        Image(systemName: selectedTab.icon)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(selectedTab.iconColor)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedTab.rawValue.uppercased())
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text(selectedTab.subtitle)
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.55))
                    }
                    
                    Spacer()
                    
                    // Spider-Verse Themed Pill
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 8, weight: .bold))
                        Text("SPIDER-VERSE HUD")
                            .font(.system(size: 8, weight: .heavy, design: .monospaced))
                    }
                    .foregroundColor(Color.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.12))
                    .cornerRadius(5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(Color.red.opacity(0.35), lineWidth: 0.8)
                    )
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(Color(red: 0.08, green: 0.08, blue: 0.10))
                
                Divider().background(Color.white.opacity(0.08))
                
                // Scrollable Setting Sections
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        switch selectedTab {
                        case .general:
                            generalSettingsView
                        case .ai:
                            aiSettingsView
                        case .tabs:
                            hudTabsSettingsView
                        case .quickApps:
                            quickAppsSettingsView
                        case .appearance:
                            appearanceSettingsView
                        case .timer:
                            timerSettingsView
                        case .shortcuts:
                            shortcutsSettingsView
                        case .about:
                            aboutSettingsView
                        }
                    }
                    .padding(22)
                }
            }
            .background(Color(red: 0.07, green: 0.07, blue: 0.09))
        }
    }
    
    private var filteredTabs: [SettingsTab] {
        if searchQuery.trimmingCharacters(in: .whitespaces).isEmpty {
            return SettingsTab.allCases
        }
        return SettingsTab.allCases.filter {
            $0.rawValue.localizedCaseInsensitiveContains(searchQuery) ||
            $0.subtitle.localizedCaseInsensitiveContains(searchQuery)
        }
    }
    
    // MARK: - 1. General Tab
    @ViewBuilder
    private var generalSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "EXPANSION TRIGGER", icon: "hand.tap.fill")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Open Extended Version of Notch via:")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 12) {
                        ForEach(NotchOpenTrigger.allCases) { trigger in
                            let isSelected = settings.openTrigger == trigger
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    settings.openTrigger = trigger
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: trigger == .hover ? "cursorarrow.motionlines" : "hand.point.up.left.and.pencil")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(isSelected ? .white : Color.white.opacity(0.6))
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(trigger.title)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(isSelected ? .white : Color.white.opacity(0.85))
                                        Text(trigger == .hover ? "Expands on hover" : "Expands on click")
                                            .font(.system(size: 10))
                                            .foregroundColor(isSelected ? Color.white.opacity(0.85) : Color.white.opacity(0.5))
                                    }
                                    Spacer(minLength: 0)
                                    if isSelected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(isSelected ? Color.red.opacity(0.85) : Color.white.opacity(0.04))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(isSelected ? Color.red : Color.white.opacity(0.10), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Text(settings.openTrigger.subtitle)
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.60))
                }
                
                Divider().background(Color.white.opacity(0.08))
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Hover Collapse Grace Period")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(String(format: "%.2f s", settings.hoverGraceDuration))
                            .font(.system(size: 11, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color.cyan)
                    }
                    
                    Slider(value: $settings.hoverGraceDuration, in: 0.15...0.75, step: 0.05)
                        .tint(Color.red)
                    
                    Text("Time allowed outside the notch before it smoothly returns to the compact state.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.55))
                }
            }
            
            settingsSectionHeader(title: "SYSTEM STARTUP", icon: "macbook")
            
            SettingsCard {
                Toggle(isOn: $settings.launchAtLogin) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Launch NotchPet at Login")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Automatically activate your Spidey notch whenever you log into macOS.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.red)
            }
        }
    }
    
    // MARK: - 1.5. Suit AI & Apple Intelligence Tab
    @ViewBuilder
    private var aiSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "APPLE INTELLIGENCE FOUNDATION MODEL", icon: "sparkles")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.85, green: 0.35, blue: 1.0), Color.cyan, Color.pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 36, height: 36)
                            Image(systemName: "sparkles")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("On-Device Apple Foundation Model (AFM)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("3B Parameter Native LLM • Apple Neural Engine (ANE)")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundColor(Color.cyan)
                        }
                        
                        Spacer()
                        
                        Text(AppleIntelligenceService.shared.isModelAvailable ? "ONLINE" : "READY")
                            .font(.system(size: 9, weight: .heavy, design: .monospaced))
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.green.opacity(0.4), lineWidth: 0.8)
                            )
                    }
                    
                    Divider().background(Color.white.opacity(0.08))
                    
                    Text("NotchPet connects directly to Apple's native on-device FoundationModels framework running locally on Apple Silicon. Zero cloud latency, zero external servers, and complete privacy.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.65))
                        .lineSpacing(2)
                }
            }
            
            settingsSectionHeader(title: "DEFAULT SUIT AI PERSONA", icon: "brain.head.profile")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Select Personality & System Instructions")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    
                    ForEach(SpideyPersona.allCases) { persona in
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                AppleIntelligenceService.shared.selectedPersona = persona
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: persona.icon)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(persona.tagColor)
                                    .frame(width: 22)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(persona.rawValue)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                    Text(persona.description)
                                        .font(.system(size: 9.5))
                                        .foregroundColor(.white.opacity(0.55))
                                }
                                
                                Spacer()
                                
                                if AppleIntelligenceService.shared.selectedPersona == persona {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(persona.tagColor)
                                        .font(.system(size: 14))
                                }
                            }
                            .padding(10)
                            .background(
                                AppleIntelligenceService.shared.selectedPersona == persona
                                ? persona.tagColor.opacity(0.15)
                                : Color.white.opacity(0.03)
                            )
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        AppleIntelligenceService.shared.selectedPersona == persona
                                        ? persona.tagColor.opacity(0.5)
                                        : Color.white.opacity(0.06),
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            settingsSectionHeader(title: "CONVERSATION MANAGEMENT", icon: "arrow.counterclockwise")
            
            SettingsCard {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reset AI Transcript")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Clears in-memory turns and resets context window for the AFM session.")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.55))
                    }
                    
                    Spacer()
                    
                    Button {
                        AppleIntelligenceService.shared.clearChat()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "trash.fill")
                                .font(.system(size: 10))
                            Text("Clear History")
                                .font(.system(size: 10.5, weight: .bold))
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.12))
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.red.opacity(0.4), lineWidth: 0.8)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 2. HUD Tabs Tab
    @ViewBuilder
    private var hudTabsSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "TAB DISPLAY STYLE", icon: "character.textbox")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tab Header Appearance")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    
                    Picker("", selection: $settings.tabDisplayStyle) {
                        Text("Icon & Name (Full Title)").tag(TabDisplayStyle.iconAndName)
                        Text("Icon Only (Compact & Sleek)").tag(TabDisplayStyle.iconOnly)
                    }
                    .pickerStyle(.segmented)
                    
                    Text(settings.tabDisplayStyle == .iconAndName ? 
                        "Displays both the SF Symbol icon and full tab name." :
                        "Displays compact icons only with full name on hover. All tabs fit across the HUD without scrolling.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.60))
                }
            }
            
            settingsSectionHeader(title: "ARRANGE & SHOW / HIDE TABS", icon: "arrow.up.arrow.down.square.fill")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Notch HUD Tab Order")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button("Reset Order") {
                            settings.resetTabsToDefaults()
                        }
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(Color.cyan)
                    }
                    
                    Text("Drag tabs to reorder. Toggle the eye button to show or hide a tab.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.60))
                        .padding(.bottom, 4)
                    
                    VStack(spacing: 5) {
                        let tabs = settings.orderedTabs
                        ForEach(Array(tabs.enumerated()), id: \.element) { index, tab in
                            TabSettingsRowView(
                                index: index,
                                tab: tab,
                                totalCount: tabs.count,
                                isVisible: settings.isTabVisible(tab),
                                isBeingDragged: draggedTab == tab,
                                settings: settings,
                                draggedTab: $draggedTab
                            )
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - 3. Spider Apps Tab
    @ViewBuilder
    private var quickAppsSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "QUICK LAUNCH DOCK APPS", icon: "app.badge.fill")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Active Quick Launch Apps")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button("Reset Apps") {
                            settings.resetQuickAppsToDefaults()
                        }
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(Color.cyan)
                    }
                    
                    Text("Drag apps to reorder their position in the bottom dock bar.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.60))
                        .padding(.bottom, 4)
                    
                    VStack(spacing: 5) {
                        let apps = settings.quickLaunchApps
                        ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                            QuickAppSettingsRowView(
                                index: index,
                                app: app,
                                totalCount: apps.count,
                                isBeingDragged: draggedApp?.id == app.id,
                                settings: settings,
                                draggedApp: $draggedApp
                            )
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - 4. Spidey Fashion & Visuals Tab
    @ViewBuilder
    private var appearanceSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "SPIDER-MAN WARDROBE & SUIT FASHION", icon: "shield.fill")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Select Active Spider-Man Suit:")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    
                    let suits = SpideySuitType.allCases
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(suits) { suit in
                            let isSel = selectedWardrobeSuit == suit
                            Button {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    selectedWardrobeSuit = suit
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(suit.primaryColor.opacity(0.3))
                                            .frame(width: 28, height: 28)
                                        Image(systemName: suit.iconName)
                                            .font(.system(size: 12))
                                            .foregroundColor(suit.accentColor)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(suit.displayName)
                                            .font(.system(size: 11, weight: isSel ? .heavy : .bold, design: .rounded))
                                            .foregroundColor(isSel ? .white : .white.opacity(0.85))
                                        Text(suit.shortBadge)
                                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                            .foregroundColor(suit.accentColor)
                                    }
                                    
                                    Spacer()
                                    
                                    if isSel {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(suit.accentColor)
                                    }
                                }
                                .padding(8)
                                .background(isSel ? suit.primaryColor.opacity(0.25) : Color.white.opacity(0.04))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(isSel ? suit.accentColor : Color.white.opacity(0.08), lineWidth: isSel ? 1.2 : 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                Divider().background(Color.white.opacity(0.08))
                
                Toggle(isOn: $spiderSenseGlow) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Spider-Sense Ambient Edge Glow")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Radiates subtle neon Spider-Sense pulses along the notch wings when events or timers occur.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.red)
                
                Divider().background(Color.white.opacity(0.08))
                
                Toggle(isOn: $cyberWebOverlay) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Subtle Multiverse Cyber-Web Mesh")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Renders an ultra-subtle Stark nanotech webbing pattern on the notch background surface.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.cyan)
            }
            
            settingsSectionHeader(title: "SPIDEY COMPANION & GAZE", icon: "eye.fill")
            
            SettingsCard {
                Toggle(isOn: $settings.eyeTrackingEnabled) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Real-Time Cursor Eye Tracking")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Spidey's expressive eyes smoothly follow your cursor at 60 FPS.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.red)
                
                Divider().background(Color.white.opacity(0.08))
                
                Toggle(isOn: $settings.audioVisualizerEnabled) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Cyber Audio Visualizer Equalizer")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Animated soundwave bars pulse in the right wing whenever music or system media plays.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.cyan)
            }
            
            settingsSectionHeader(title: "CYBER COLOR PALETTE", icon: "paintpalette.fill")
            
            SettingsCard {
                VStack(spacing: 8) {
                    ForEach(CyberTheme.allCases) { theme in
                        let isSelected = settings.accentTheme == theme.rawValue
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                settings.accentTheme = theme.rawValue
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [theme.primaryColor, theme.secondaryColor],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 16, height: 16)
                                    .shadow(color: theme.primaryColor.opacity(0.6), radius: 3)
                                
                                Text(theme.rawValue)
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(isSelected ? .white : .white.opacity(0.75))
                                
                                Spacer()
                                
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(theme.primaryColor)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(isSelected ? theme.primaryColor.opacity(0.8) : Color.white.opacity(0.06), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - 5. Focus Timer Tab
    @ViewBuilder
    private var timerSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "SPRINT DURATION", icon: "clock.arrow.circlepath")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Default Sprint Duration")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(settings.defaultTimerMinutes) minutes")
                            .font(.system(size: 12, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color.cyan)
                    }
                    
                    HStack(spacing: 8) {
                        ForEach([15, 25, 45, 60], id: \.self) { mins in
                            let isSel = settings.defaultTimerMinutes == mins
                            Button {
                                settings.defaultTimerMinutes = mins
                            } label: {
                                Text("\(mins)m")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(isSel ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(isSel ? Color.cyan : Color.white.opacity(0.06))
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            
            settingsSectionHeader(title: "AUDIO CHIMES", icon: "bell.badge.fill")
            
            SettingsCard {
                Toggle(isOn: $settings.timerChimeEnabled) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Play Apple Sound Chime on Completion")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("Plays an energetic chime sound when your focus sprint ends.")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.60))
                    }
                }
                .toggleStyle(.switch)
                .tint(Color.green)
            }
        }
    }
    
    // MARK: - 6. Global Shortcuts Tab
    @ViewBuilder
    private var shortcutsSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            settingsSectionHeader(title: "GLOBAL SYSTEM HOTKEYS", icon: "keyboard.fill")
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.horizontal.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.green)
                        Text("System-Wide Carbon Event Hotkeys")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Text("These conflict-free shortcuts work anywhere across macOS, regardless of which app is currently focused.")
                        .font(.system(size: 10.5))
                        .foregroundColor(.white.opacity(0.65))
                        .lineSpacing(2)
                    
                    VStack(spacing: 8) {
                        shortcutRow(title: "Toggle Notch Dashboard HUD", keys: ["⌥", "Space"], note: "Also accepts ⌥ N")
                        shortcutRow(title: "Toggle Spidey Avatar Companion", keys: ["⌥", "S"], note: "Show / hide spider pet")
                        shortcutRow(title: "Open Spidey Settings Panel", keys: ["⌥", ","], note: "Instant preferences")
                        shortcutRow(title: "Toggle Focus Sprint Timer", keys: ["⌥", "T"], note: "Start / pause timer")
                        shortcutRow(title: "Open Web-Shelf / File Stash", keys: ["⌥", "V"], note: "Direct to shelf tab")
                        shortcutRow(title: "Open Notch Mirror Glance", keys: ["⌥", "M"], note: "Instant camera mirror")
                        shortcutRow(title: "Open Multiverse Calendar & Radar", keys: ["⌥", "C"], note: "Calendar & tasks")
                        shortcutRow(title: "Open Suit AI (Apple Intelligence)", keys: ["⌥", "A"], note: "Instant on-device LLM chat")
                    }
                }
            }
            
            settingsSectionHeader(title: "EXPANDED HUD NAVIGATION", icon: "arrow.left.arrow.right")
            
            SettingsCard {
                VStack(spacing: 8) {
                    shortcutRow(title: "Dismiss Extended Notch", keys: ["Esc"], note: "Collapses to compact notch")
                    shortcutRow(title: "Cycle Next / Previous Tab", keys: ["←", "→"], note: "Navigate visible tabs")
                    shortcutRow(title: "Direct Tab Jump", keys: ["1", "–", "9"], note: "Jump to tab at index")
                }
            }
        }
    }
    
    private func shortcutRow(title: String, keys: [String], note: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.white)
                Text(note)
                    .font(.system(size: 9.5))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                ForEach(keys, id: \.self) { key in
                    Text(key)
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Color.white.opacity(0.20), lineWidth: 0.8)
                        )
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.03))
        .cornerRadius(7)
    }
    
    // MARK: - 7. About Tab
    @ViewBuilder
    private var aboutSettingsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard {
                HStack(spacing: 16) {
                    if let logoImg = NSImage(contentsOfFile: Bundle.main.bundlePath + "/Contents/Resources/AppLogo.png") ?? NSImage(named: "AppLogo") {
                        Image(nsImage: logoImg)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 48, height: 48)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(LinearGradient(colors: [Color.cyan.opacity(0.8), Color.red.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2)
                            )
                            .shadow(color: Color.cyan.opacity(0.4), radius: 6, x: 0, y: 2)
                    } else {
                        Image(systemName: "app.badge.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color.red)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SPIDEY-NOTCH PRO")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("Dynamic Island & Cyber HUD for macOS")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.65))
                        Text("Version 1.0.0 (Build 2026.1) • Apple Silicon Native")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(Color.cyan)
                    }
                }
                .padding(.vertical, 4)
            }
            
            SettingsCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Credits & Multiverse Tech")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    Text("Engineered for MacBook Pro & Air displays with hardware camera notch. Built using Swift, SwiftUI, and AppKit with zero-latency hardware cursor tracking and Carbon Event HotKeys.")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.65))
                        .lineSpacing(2.5)
                }
            }
            
            HStack {
                Spacer()
                Button(role: .destructive) {
                    NSApplication.shared.terminate(nil)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "power")
                        Text("Quit NotchPet")
                    }
                    .foregroundColor(.red)
                }
                .buttonStyle(.bordered)
            }
        }
    }
    
    private func settingsSectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color.red)
            Text(title)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundColor(.white.opacity(0.55))
        }
    }
}

// MARK: - Settings Glass Card
struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(14)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(0.09), lineWidth: 1)
        )
    }
}

// MARK: - Drag & Drop Delegates for Reordering
struct TabReorderDropDelegate: DropDelegate {
    let currentTab: NotchTab
    @Binding var draggedTab: NotchTab?
    let settings: AppSettings

    func dropEntered(info: DropInfo) {
        guard let dragged = draggedTab, dragged != currentTab else { return }
        let tabs = settings.orderedTabs
        if let fromIndex = tabs.firstIndex(of: dragged),
           let toIndex = tabs.firstIndex(of: currentTab) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                settings.moveTab(fromIndex: fromIndex, toIndex: toIndex)
            }
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedTab = nil
        return true
    }
}

struct AppReorderDropDelegate: DropDelegate {
    let currentApp: QuickLaunchApp
    @Binding var draggedApp: QuickLaunchApp?
    let settings: AppSettings

    func dropEntered(info: DropInfo) {
        guard let dragged = draggedApp, dragged.id != currentApp.id else { return }
        let apps = settings.quickLaunchApps
        if let fromIndex = apps.firstIndex(where: { $0.id == dragged.id }),
           let toIndex = apps.firstIndex(where: { $0.id == currentApp.id }) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                settings.moveQuickApp(fromIndex: fromIndex, toIndex: toIndex)
            }
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedApp = nil
        return true
    }
}

// MARK: - Dedicated Row Views to Prevent Compiler Type-Checking Delays
struct TabSettingsRowView: View {
    let index: Int
    let tab: NotchTab
    let totalCount: Int
    let isVisible: Bool
    let isBeingDragged: Bool
    @ObservedObject var settings: AppSettings
    @Binding var draggedTab: NotchTab?

    private var moveButtons: some View {
        HStack(spacing: 4) {
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    settings.moveTabUp(tab)
                }
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(index == 0 ? 0.2 : 0.7))
                    .frame(width: 18, height: 18)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(index == 0)
            
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    settings.moveTabDown(tab)
                }
            } label: {
                Image(systemName: "arrow.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(index == totalCount - 1 ? 0.2 : 0.7))
                    .frame(width: 18, height: 18)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(index == totalCount - 1)
        }
    }

    private var dragAffordance: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.35))
                .frame(width: 14)
            
            Text("\(index + 1)")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.40))
                .frame(width: 16)
        }
    }

    private var visibilityButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                settings.toggleTabVisibility(tab)
            }
        } label: {
            Image(systemName: isVisible ? "eye.fill" : "eye.slash.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(isVisible ? Color.cyan : Color.white.opacity(0.3))
                .frame(width: 22, height: 22)
                .background(isVisible ? Color.cyan.opacity(0.15) : Color.white.opacity(0.04))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        HStack(spacing: 8) {
            dragAffordance
            visibilityButton
            
            Image(systemName: tab.iconName)
                .font(.system(size: 12))
                .foregroundColor(isVisible ? tab.tintColor : .white.opacity(0.35))
                .frame(width: 20)
            
            Text(tab.title)
                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                .foregroundColor(isVisible ? .white : .white.opacity(0.40))
            
            Spacer()
            
            moveButtons
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            isBeingDragged
            ? Color.cyan.opacity(0.20)
            : (isVisible ? Color.white.opacity(0.04) : Color.black.opacity(0.30))
        )
        .cornerRadius(7)
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(isBeingDragged ? Color.cyan : Color.white.opacity(0.06), lineWidth: isBeingDragged ? 1.5 : 0.8)
        )
        .onDrag {
            self.draggedTab = tab
            return NSItemProvider(object: tab.rawValue as NSString)
        }
        .onDrop(of: [.text], delegate: TabReorderDropDelegate(currentTab: tab, draggedTab: $draggedTab, settings: settings))
    }
}

struct QuickAppSettingsRowView: View {
    let index: Int
    let app: QuickLaunchApp
    let totalCount: Int
    let isBeingDragged: Bool
    @ObservedObject var settings: AppSettings
    @Binding var draggedApp: QuickLaunchApp?

    private var moveButtons: some View {
        HStack(spacing: 4) {
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    settings.moveQuickAppUp(id: app.id)
                }
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(index == 0 ? 0.2 : 0.7))
                    .frame(width: 18, height: 18)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(index == 0)
            
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    settings.moveQuickAppDown(id: app.id)
                }
            } label: {
                Image(systemName: "arrow.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(index == totalCount - 1 ? 0.2 : 0.7))
                    .frame(width: 18, height: 18)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(index == totalCount - 1)
        }
    }

    private var dragAffordance: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.35))
                .frame(width: 14)
            
            Text("\(index + 1)")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.40))
                .frame(width: 16)
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            dragAffordance
            
            Image(systemName: app.iconSystemName)
                .font(.system(size: 12))
                .foregroundColor(.cyan)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(app.name)
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(app.bundleIdentifier)
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundColor(.white.opacity(0.40))
                    .lineLimit(1)
            }
            
            Spacer()
            
            moveButtons
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            isBeingDragged
            ? Color.red.opacity(0.25)
            : Color.white.opacity(0.04)
        )
        .cornerRadius(7)
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(isBeingDragged ? Color.red : Color.white.opacity(0.06), lineWidth: isBeingDragged ? 1.5 : 0.8)
        )
        .onDrag {
            self.draggedApp = app
            return NSItemProvider(object: app.id as NSString)
        }
        .onDrop(of: [.text], delegate: AppReorderDropDelegate(currentApp: app, draggedApp: $draggedApp, settings: settings))
    }
}

