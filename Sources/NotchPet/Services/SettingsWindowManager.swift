import AppKit
import SwiftUI

public class SettingsWindowManager {
    public static let shared = SettingsWindowManager()
    private var windowController: NSWindowController?
    
    public init() {}
    
    public func showSettings() {
        // Bring app into foreground focus
        NSApp.activate(ignoringOtherApps: true)
        
        if let wc = windowController, let win = wc.window {
            win.makeKeyAndOrderFront(nil)
            win.orderFrontRegardless()
            return
        }
        
        let settingsView = SettingsView()
        let hosting = NSHostingView(rootView: settingsView)
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 840, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.minSize = NSSize(width: 760, height: 520)
        window.center()
        window.title = "Spidey-Notch Settings"
        window.titleVisibility = .visible
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        
        let wc = NSWindowController(window: window)
        self.windowController = wc
        wc.showWindow(nil)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }
}
