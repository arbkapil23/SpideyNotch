import SwiftUI
import AppKit

@main
struct NotchPetApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            SettingsView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var petState = PetState()
    var systemMonitor = SystemMonitor()
    var mouseTracker: MouseTracker?
    var notchPanel: NotchPanel?
    var statusItemManager: StatusItemManager?
    
    func applicationWillFinishLaunching(_ notification: Notification) {
        // Disable window restoration so macOS never auto-restores settings window on launch
        UserDefaults.standard.set(false, forKey: "NSQuitAlwaysKeepsWindows")
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Prevent app from appearing in Dock (runs as lightweight accessory in status bar / notch)
        NSApp.setActivationPolicy(.accessory)
        
        // Root SwiftUI View
        let rootView = MainNotchView(petState: petState, monitor: systemMonitor)
        
        // Create NSPanel anchored under camera notch
        let panel = NotchPanel(contentView: AnyView(rootView), petState: petState)
        self.notchPanel = panel
        petState.notchPanel = panel
        panel.orderFrontRegardless()
        
        // Initialize mouse tracking with panel
        mouseTracker = MouseTracker(petState: petState, notchPanel: panel)
        mouseTracker?.startTracking()
        
        // Create Status Menu Item
        statusItemManager = StatusItemManager(petState: petState, notchPanel: panel)
        
        // Register Global Carbon HotKeys (Option+N, Option+S, Option+,, Option+T, Option+V)
        GlobalShortcutService.shared.registerShortcuts(petState: petState)
        
        // Immediately dismiss any window automatically created by SwiftUI at startup (e.g. Settings window)
        DispatchQueue.main.async {
            for window in NSApp.windows where !(window is NotchPanel) {
                window.orderOut(nil)
                window.close()
            }
        }
        
        print("🚀 NotchPet started successfully!")
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        return false
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
