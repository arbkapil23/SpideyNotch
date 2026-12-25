import SwiftUI
import Combine
import ServiceManagement

public enum NotchOpenTrigger: String, CaseIterable, Identifiable {
    case hover = "Hover"
    case click = "Click"
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .hover: return "Hover (Default)"
        case .click: return "Click"
        }
    }
    
    public var subtitle: String {
        switch self {
        case .hover: return "Moving the cursor over the notch smoothly expands the HUD automatically."
        case .click: return "Clicking directly on the notch expands the HUD."
        }
    }
}

public enum TabDisplayStyle: String, CaseIterable, Identifiable {
    case iconAndName = "Icon & Name"
    case iconOnly = "Icon Only"
    
    public var id: String { rawValue }
}

public enum CyberTheme: String, CaseIterable, Identifiable {
    case classic = "Classic Spider-Red"
    case miles = "Miles Neon Cyan"
    case ghost = "Ghost-Spider Magenta"
    case venom = "Venom Obsidian Black"
    
    public var id: String { rawValue }
    
    public var primaryColor: Color {
        switch self {
        case .classic: return Color(red: 0.95, green: 0.15, blue: 0.22)
        case .miles: return Color(red: 0.0, green: 0.88, blue: 1.0)
        case .ghost: return Color(red: 0.98, green: 0.25, blue: 0.65)
        case .venom: return Color(red: 0.85, green: 0.85, blue: 0.90)
        }
    }
    
    public var secondaryColor: Color {
        switch self {
        case .classic: return Color.cyan
        case .miles: return Color(red: 0.95, green: 0.15, blue: 0.22)
        case .ghost: return Color(red: 0.25, green: 0.85, blue: 0.95)
        case .venom: return Color(red: 0.40, green: 0.40, blue: 0.50)
        }
    }
}

public struct QuickLaunchApp: Identifiable, Codable, Equatable {
    public var id: String
    public var name: String
    public var bundleIdentifier: String
    public var iconSystemName: String
    public var customPath: String?
    
    public init(id: String = UUID().uuidString, name: String, bundleIdentifier: String, iconSystemName: String, customPath: String? = nil) {
        self.id = id
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.iconSystemName = iconSystemName
        self.customPath = customPath
    }
}

public class AppSettings: ObservableObject {
    public static let shared = AppSettings()
    
    public static let defaultQuickApps: [QuickLaunchApp] = [
        QuickLaunchApp(name: "Safari", bundleIdentifier: "com.apple.Safari", iconSystemName: "safari.fill"),
        QuickLaunchApp(name: "Finder", bundleIdentifier: "com.apple.finder", iconSystemName: "folder.fill"),
        QuickLaunchApp(name: "Notes", bundleIdentifier: "com.apple.Notes", iconSystemName: "note.text"),
        QuickLaunchApp(name: "Terminal", bundleIdentifier: "com.apple.Terminal", iconSystemName: "terminal.fill"),
        QuickLaunchApp(name: "Reminders", bundleIdentifier: "com.apple.reminders", iconSystemName: "list.bullet"),
        QuickLaunchApp(name: "Calendar", bundleIdentifier: "com.apple.iCal", iconSystemName: "calendar"),
        QuickLaunchApp(name: "Music", bundleIdentifier: "com.apple.Music", iconSystemName: "music.note"),
        QuickLaunchApp(name: "Settings", bundleIdentifier: "com.apple.systempreferences", iconSystemName: "gearshape.fill")
    ]
    
    // MARK: - 1. General Settings
    @Published public var openTrigger: NotchOpenTrigger {
        didSet {
            UserDefaults.standard.set(openTrigger.rawValue, forKey: "notch_openTrigger")
        }
    }
    
    @Published public var hoverGraceDuration: Double {
        didSet {
            UserDefaults.standard.set(hoverGraceDuration, forKey: "notch_hoverGraceDuration")
        }
    }
    
    @Published public var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: "notch_launchAtLogin")
            updateLaunchAtLogin(launchAtLogin)
        }
    }
    
    // MARK: - 2. HUD Tabs Arrangement & Visibility
    @Published public var tabOrder: [String] {
        didSet {
            UserDefaults.standard.set(tabOrder, forKey: "notch_tabOrder")
        }
    }
    
    @Published public var hiddenTabs: [String] {
        didSet {
            UserDefaults.standard.set(hiddenTabs, forKey: "notch_hiddenTabs")
        }
    }
    
    @Published public var tabDisplayStyle: TabDisplayStyle {
        didSet {
            UserDefaults.standard.set(tabDisplayStyle.rawValue, forKey: "notch_tabDisplayStyle")
        }
    }
    
    // MARK: - 3. Quick Launch Apps
    @Published public var quickLaunchApps: [QuickLaunchApp] {
        didSet {
            if let data = try? JSONEncoder().encode(quickLaunchApps) {
                UserDefaults.standard.set(data, forKey: "notch_quickLaunchApps")
            }
        }
    }
    
    // MARK: - 4. Spidey & Visuals
    @Published public var eyeTrackingEnabled: Bool {
        didSet {
            UserDefaults.standard.set(eyeTrackingEnabled, forKey: "notch_eyeTrackingEnabled")
        }
    }
    
    @Published public var accentTheme: String {
        didSet {
            UserDefaults.standard.set(accentTheme, forKey: "notch_accentTheme")
        }
    }
    
    @Published public var audioVisualizerEnabled: Bool {
        didSet {
            UserDefaults.standard.set(audioVisualizerEnabled, forKey: "notch_audioVisualizerEnabled")
        }
    }
    
    // MARK: - 5. Timer & Ambiance
    @Published public var defaultTimerMinutes: Int {
        didSet {
            UserDefaults.standard.set(defaultTimerMinutes, forKey: "notch_defaultTimerMinutes")
        }
    }
    
    @Published public var timerChimeEnabled: Bool {
        didSet {
            UserDefaults.standard.set(timerChimeEnabled, forKey: "notch_timerChimeEnabled")
        }
    }
    
    public init() {
        let rawTrigger = UserDefaults.standard.string(forKey: "notch_openTrigger") ?? NotchOpenTrigger.hover.rawValue
        self.openTrigger = NotchOpenTrigger(rawValue: rawTrigger) ?? .hover
        
        let storedGrace = UserDefaults.standard.double(forKey: "notch_hoverGraceDuration")
        self.hoverGraceDuration = storedGrace > 0 ? storedGrace : 0.28
        
        self.launchAtLogin = UserDefaults.standard.bool(forKey: "notch_launchAtLogin")
        
        let storedOrderVersion = UserDefaults.standard.integer(forKey: "notch_tabOrder_version")
        if storedOrderVersion < 4 {
            let newOrder = NotchTab.allCases.map { $0.rawValue }
            UserDefaults.standard.set(newOrder, forKey: "notch_tabOrder")
            UserDefaults.standard.set(4, forKey: "notch_tabOrder_version")
            self.tabOrder = newOrder
        } else {
            let storedOrder = UserDefaults.standard.stringArray(forKey: "notch_tabOrder") ?? []
            self.tabOrder = storedOrder.isEmpty ? NotchTab.allCases.map { $0.rawValue } : storedOrder
        }
        
        self.hiddenTabs = UserDefaults.standard.stringArray(forKey: "notch_hiddenTabs") ?? []
        
        let rawStyle = UserDefaults.standard.string(forKey: "notch_tabDisplayStyle") ?? TabDisplayStyle.iconAndName.rawValue
        self.tabDisplayStyle = TabDisplayStyle(rawValue: rawStyle) ?? .iconAndName
        
        let storedAppsVersion = UserDefaults.standard.integer(forKey: "notch_quickApps_version")
        if storedAppsVersion < 3 {
            self.quickLaunchApps = AppSettings.defaultQuickApps
            if let data = try? JSONEncoder().encode(AppSettings.defaultQuickApps) {
                UserDefaults.standard.set(data, forKey: "notch_quickLaunchApps")
            }
            UserDefaults.standard.set(3, forKey: "notch_quickApps_version")
        } else if let quickData = UserDefaults.standard.data(forKey: "notch_quickLaunchApps"),
           let decoded = try? JSONDecoder().decode([QuickLaunchApp].self, from: quickData),
           !decoded.isEmpty {
            self.quickLaunchApps = decoded
        } else {
            self.quickLaunchApps = AppSettings.defaultQuickApps
        }
        
        self.eyeTrackingEnabled = UserDefaults.standard.object(forKey: "notch_eyeTrackingEnabled") as? Bool ?? true
        self.accentTheme = UserDefaults.standard.string(forKey: "notch_accentTheme") ?? "Classic Spider-Red"
        self.audioVisualizerEnabled = UserDefaults.standard.object(forKey: "notch_audioVisualizerEnabled") as? Bool ?? true
        
        let storedTimer = UserDefaults.standard.integer(forKey: "notch_defaultTimerMinutes")
        self.defaultTimerMinutes = storedTimer > 0 ? storedTimer : 25
        
        self.timerChimeEnabled = UserDefaults.standard.object(forKey: "notch_timerChimeEnabled") as? Bool ?? true
    }
    
    public var currentTheme: CyberTheme {
        CyberTheme(rawValue: accentTheme) ?? .classic
    }
    
    public var orderedTabs: [NotchTab] {
        var list: [NotchTab] = []
        for raw in tabOrder {
            if let tab = NotchTab(rawValue: raw) {
                list.append(tab)
            }
        }
        for tab in NotchTab.allCases {
            if !list.contains(tab) {
                list.append(tab)
            }
        }
        return list
    }
    
    public var visibleTabs: [NotchTab] {
        let all = orderedTabs
        let filtered = all.filter { !hiddenTabs.contains($0.rawValue) }
        return filtered.isEmpty ? [all.first ?? .calendar] : filtered
    }
    
    public func isTabVisible(_ tab: NotchTab) -> Bool {
        !hiddenTabs.contains(tab.rawValue)
    }
    
    public func toggleTabVisibility(_ tab: NotchTab) {
        if isTabVisible(tab) {
            if visibleTabs.count > 1 {
                hiddenTabs.append(tab.rawValue)
            }
        } else {
            hiddenTabs.removeAll(where: { $0 == tab.rawValue })
        }
    }
    
    public func moveTab(fromIndex: Int, toIndex: Int) {
        var current = orderedTabs.map { $0.rawValue }
        guard fromIndex >= 0 && fromIndex < current.count &&
              toIndex >= 0 && toIndex < current.count else { return }
        let moved = current.remove(at: fromIndex)
        current.insert(moved, at: toIndex)
        tabOrder = current
    }
    
    public func moveTabUp(_ tab: NotchTab) {
        let all = orderedTabs
        if let idx = all.firstIndex(of: tab), idx > 0 {
            moveTab(fromIndex: idx, toIndex: idx - 1)
        }
    }
    
    public func moveTabDown(_ tab: NotchTab) {
        let all = orderedTabs
        if let idx = all.firstIndex(of: tab), idx < all.count - 1 {
            moveTab(fromIndex: idx, toIndex: idx + 1)
        }
    }
    
    public func resetTabsToDefaults() {
        tabOrder = NotchTab.allCases.map { $0.rawValue }
        hiddenTabs = []
        tabDisplayStyle = .iconAndName
    }
    
    // MARK: - Quick Launch Apps Helpers
    public func addQuickApp(_ app: QuickLaunchApp) {
        if !quickLaunchApps.contains(where: { $0.bundleIdentifier == app.bundleIdentifier && $0.name == app.name }) {
            quickLaunchApps.append(app)
        }
    }
    
    public func removeQuickApp(id: String) {
        quickLaunchApps.removeAll(where: { $0.id == id })
    }
    
    public func moveQuickAppUp(id: String) {
        if let idx = quickLaunchApps.firstIndex(where: { $0.id == id }), idx > 0 {
            quickLaunchApps.swapAt(idx, idx - 1)
        }
    }
    
    public func moveQuickApp(fromIndex: Int, toIndex: Int) {
        guard fromIndex >= 0 && fromIndex < quickLaunchApps.count &&
              toIndex >= 0 && toIndex < quickLaunchApps.count else { return }
        let moved = quickLaunchApps.remove(at: fromIndex)
        quickLaunchApps.insert(moved, at: toIndex)
    }
    
    public func moveQuickAppDown(id: String) {
        if let idx = quickLaunchApps.firstIndex(where: { $0.id == id }), idx < quickLaunchApps.count - 1 {
            quickLaunchApps.swapAt(idx, idx + 1)
        }
    }
    
    public func resetQuickAppsToDefaults() {
        quickLaunchApps = AppSettings.defaultQuickApps
    }
    
    public func resetToDefaults() {
        openTrigger = .hover
        hoverGraceDuration = 0.28
        launchAtLogin = false
        resetTabsToDefaults()
        resetQuickAppsToDefaults()
        eyeTrackingEnabled = true
        accentTheme = "Classic Spider-Red"
        audioVisualizerEnabled = true
        defaultTimerMinutes = 25
        timerChimeEnabled = true
    }
    
    private func updateLaunchAtLogin(_ enable: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enable {
                    if SMAppService.mainApp.status != .enabled {
                        try SMAppService.mainApp.register()
                    }
                } else {
                    if SMAppService.mainApp.status == .enabled {
                        try SMAppService.mainApp.unregister()
                    }
                }
            } catch {
                print("SMAppService error: \(error)")
            }
        }
    }
}
