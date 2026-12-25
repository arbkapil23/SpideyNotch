import AppKit
import SwiftUI

public class StatusItemManager: NSObject, NSMenuDelegate {
    private var statusItem: NSStatusItem?
    private unowned let petState: PetState
    private unowned let notchPanel: NotchPanel
    
    private var toggleItem: NSMenuItem?
    private var spideyToggleItem: NSMenuItem?
    private var settingsItem: NSMenuItem?
    private var quitItem: NSMenuItem?
    
    public init(petState: PetState, notchPanel: NotchPanel) {
        self.petState = petState
        self.notchPanel = notchPanel
        super.init()
        setupMenu()
    }
    
    private func setupMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = createSpideyIcon()
            button.imagePosition = .imageOnly
            button.toolTip = "Notch Spidey"
        }
        
        let menu = NSMenu()
        menu.delegate = self
        
        // 1. Toggle Notch Dashboard (⌥N)
        let toggle = NSMenuItem(title: "Toggle Notch Dashboard", action: #selector(toggleHUD), keyEquivalent: "n")
        toggle.keyEquivalentModifierMask = [.option]
        toggle.target = self
        toggle.image = createTemplateIcon(named: "macwindow.badge.plus")
        menu.addItem(toggle)
        self.toggleItem = toggle
        
        // 2. Show / Hide Spidey Companion (⌥S)
        let spidey = NSMenuItem(title: "Show Spidey Companion", action: #selector(toggleSpidey), keyEquivalent: "s")
        spidey.keyEquivalentModifierMask = [.option]
        spidey.target = self
        spidey.image = createTemplateIcon(named: "eye.fill")
        menu.addItem(spidey)
        self.spideyToggleItem = spidey
        
        menu.addItem(NSMenuItem.separator())
        
        // 3. Quick Hubs
        let shelf = NSMenuItem(title: "Web-Shelf / Stash", action: #selector(openShelf), keyEquivalent: "v")
        shelf.keyEquivalentModifierMask = [.option]
        shelf.target = self
        shelf.image = createTemplateIcon(named: "tray.2.fill")
        menu.addItem(shelf)
        
        let timer = NSMenuItem(title: "Focus Sprint Timer", action: #selector(toggleTimer), keyEquivalent: "t")
        timer.keyEquivalentModifierMask = [.option]
        timer.target = self
        timer.image = createTemplateIcon(named: "timer")
        menu.addItem(timer)
        
        let mirror = NSMenuItem(title: "Notch Mirror Glance", action: #selector(openMirror), keyEquivalent: "m")
        mirror.keyEquivalentModifierMask = [.option]
        mirror.target = self
        mirror.image = createTemplateIcon(named: "camera.fill")
        menu.addItem(mirror)
        
        let calendar = NSMenuItem(title: "Multiverse Calendar & Tasks", action: #selector(openCalendar), keyEquivalent: "c")
        calendar.keyEquivalentModifierMask = [.option]
        calendar.target = self
        calendar.image = createTemplateIcon(named: "calendar")
        menu.addItem(calendar)
        
        let chat = NSMenuItem(title: "Suit AI (Apple Intelligence)", action: #selector(openChat), keyEquivalent: "a")
        chat.keyEquivalentModifierMask = [.option]
        chat.target = self
        chat.image = createTemplateIcon(named: "sparkles")
        menu.addItem(chat)
        
        menu.addItem(NSMenuItem.separator())
        
        // 4. Settings & Preferences (⌥,)
        let settings = NSMenuItem(title: "Settings & Preferences...", action: #selector(openSettings), keyEquivalent: ",")
        settings.keyEquivalentModifierMask = [.option]
        settings.target = self
        settings.image = createTemplateIcon(named: "gearshape.fill")
        menu.addItem(settings)
        self.settingsItem = settings
        
        menu.addItem(NSMenuItem.separator())
        
        // 5. Quit Notch App (⌥Q)
        let quit = NSMenuItem(title: "Quit Notch App", action: #selector(quitApp), keyEquivalent: "q")
        quit.keyEquivalentModifierMask = [.option]
        quit.target = self
        quit.image = createTemplateIcon(named: "power")
        menu.addItem(quit)
        self.quitItem = quit
        
        statusItem?.menu = menu
        updateMenuState()
    }
    
    public func menuWillOpen(_ menu: NSMenu) {
        updateMenuState()
    }
    
    private func updateMenuState() {
        // 1. Toggle Notch Dashboard state & icon
        if petState.isExpanded {
            toggleItem?.title = "Close Notch Dashboard"
            toggleItem?.image = createTemplateIcon(named: "xmark.rectangle.fill")
        } else {
            toggleItem?.title = "Open Notch Dashboard"
            toggleItem?.image = createTemplateIcon(named: "macwindow.badge.plus")
        }
        
        // 2. Spidey Companion state & icon
        if petState.isSpideyVisible {
            spideyToggleItem?.title = "Hide Spidey Companion"
            spideyToggleItem?.image = createTemplateIcon(named: "eye.slash.fill")
            spideyToggleItem?.state = .on
        } else {
            spideyToggleItem?.title = "Show Spidey Companion"
            spideyToggleItem?.image = createTemplateIcon(named: "eye.fill")
            spideyToggleItem?.state = .off
        }
    }
    
    @objc private func toggleHUD() {
        petState.toggleExpandedFromMenuBar()
        updateMenuState()
    }
    
    @objc private func toggleSpidey() {
        petState.toggleSpideyVisibility()
        updateMenuState()
    }
    
    @objc private func openShelf() {
        if !petState.isExpanded { petState.isExpanded = true }
        petState.activeTab = .shelf
    }
    
    @objc private func toggleTimer() {
        petState.toggleTimer()
    }
    
    @objc private func openMirror() {
        if !petState.isExpanded { petState.isExpanded = true }
        petState.activeTab = .mirror
    }
    
    @objc private func openCalendar() {
        if !petState.isExpanded { petState.isExpanded = true }
        petState.activeTab = .calendar
    }
    
    @objc private func openChat() {
        if !petState.isExpanded { petState.isExpanded = true }
        petState.activeTab = .chat
    }
    
    @objc private func openSettings() {
        SettingsWindowManager.shared.showSettings()
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    private func createTemplateIcon(named: String) -> NSImage? {
        guard let img = NSImage(systemSymbolName: named, accessibilityDescription: nil) else { return nil }
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        let configured = img.withSymbolConfiguration(config)
        configured?.isTemplate = true
        return configured
    }
    
    private func createSpideyIcon() -> NSImage {
        let size = NSSize(width: 26, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)
            
            let width: CGFloat = rect.width
            let height: CGFloat = rect.height
            let midX: CGFloat = width / 2.0
            
            // Notch Chassis Dimensions
            let notchH: CGFloat = 12.0
            let notchW: CGFloat = 16.0
            let cornerRadius: CGFloat = 3.2
            
            // Perfect vertical centering: margins above and below are both exactly 3.0 pt
            let topY: CGFloat = (height + notchH) / 2.0 // 15.0
            let notchBottom: CGFloat = (height - notchH) / 2.0 // 3.0
            
            let notchLeft: CGFloat = midX - notchW / 2.0 // 5.0
            let notchRight: CGFloat = midX + notchW / 2.0 // 21.0
            
            // 1. Sleek Notch Chassis Path
            let bezelReach: CGFloat = 11.5
            let notchPath = CGMutablePath()
            notchPath.move(to: CGPoint(x: midX - bezelReach, y: topY))
            notchPath.addLine(to: CGPoint(x: midX + bezelReach, y: topY))
            notchPath.addLine(to: CGPoint(x: notchRight, y: topY))
            notchPath.addLine(to: CGPoint(x: notchRight, y: notchBottom + cornerRadius))
            notchPath.addArc(tangent1End: CGPoint(x: notchRight, y: notchBottom), tangent2End: CGPoint(x: notchRight - cornerRadius, y: notchBottom), radius: cornerRadius)
            notchPath.addLine(to: CGPoint(x: notchLeft + cornerRadius, y: notchBottom))
            notchPath.addArc(tangent1End: CGPoint(x: notchLeft, y: notchBottom), tangent2End: CGPoint(x: notchLeft, y: notchBottom + cornerRadius), radius: cornerRadius)
            notchPath.addLine(to: CGPoint(x: notchLeft, y: topY))
            notchPath.closeSubpath()
            
            // Fill with Spider-Man Crimson Red
            ctx.setFillColor(red: 0.90, green: 0.12, blue: 0.18, alpha: 1.0)
            ctx.addPath(notchPath)
            ctx.fillPath()
            
            // Outer Notch Rim: Sleek Midnight Black
            ctx.setStrokeColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0)
            ctx.setLineWidth(0.9)
            ctx.addPath(notchPath)
            ctx.strokePath()
            
            // 2. Optical Camera Sensor Dot (Centered at midX)
            let cameraDotSize: CGFloat = 1.6
            ctx.setFillColor(red: 0.0, green: 0.88, blue: 1.0, alpha: 0.95)
            ctx.fillEllipse(in: CGRect(x: midX - cameraDotSize / 2.0, y: topY - 2.0, width: cameraDotSize, height: cameraDotSize))
            
            // 3. Clean Tech Web Geometric Lines
            ctx.setStrokeColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.42)
            ctx.setLineWidth(0.6)
            // Center vertical line
            ctx.move(to: CGPoint(x: midX, y: topY - 2.0))
            ctx.addLine(to: CGPoint(x: midX, y: notchBottom))
            // Diagonal radiating lines (perfectly symmetric)
            ctx.move(to: CGPoint(x: midX, y: topY - 2.0))
            ctx.addLine(to: CGPoint(x: notchLeft + 1.2, y: notchBottom + 1.2))
            ctx.move(to: CGPoint(x: midX, y: topY - 2.0))
            ctx.addLine(to: CGPoint(x: notchRight - 1.2, y: notchBottom + 1.2))
            // Web arc
            let arcPath = CGMutablePath()
            arcPath.move(to: CGPoint(x: notchLeft + 1.5, y: notchBottom + 3.4))
            arcPath.addQuadCurve(to: CGPoint(x: notchRight - 1.5, y: notchBottom + 3.4), control: CGPoint(x: midX, y: notchBottom + 1.6))
            ctx.addPath(arcPath)
            ctx.strokePath()
            
            // 4. Luminous Cyan Web Wraps (Symmetric on left and right)
            ctx.setStrokeColor(red: 0.0, green: 0.92, blue: 1.0, alpha: 0.9)
            ctx.setLineWidth(0.7)
            
            let wrapOffset: CGFloat = 2.2
            // Left web loop
            let wrapL = CGMutablePath()
            wrapL.move(to: CGPoint(x: notchLeft - wrapOffset, y: topY))
            wrapL.addQuadCurve(to: CGPoint(x: notchLeft + 1.0, y: notchBottom + 1.8), control: CGPoint(x: notchLeft - 1.8, y: notchBottom + 4.5))
            ctx.addPath(wrapL)
            
            // Right web loop
            let wrapR = CGMutablePath()
            wrapR.move(to: CGPoint(x: notchRight + wrapOffset, y: topY))
            wrapR.addQuadCurve(to: CGPoint(x: notchRight - 1.0, y: notchBottom + 1.8), control: CGPoint(x: notchRight + 1.8, y: notchBottom + 4.5))
            ctx.addPath(wrapR)
            ctx.strokePath()
            
            // 5. Tech Multi-Utility Nodes (Micro status lights, symmetric distance)
            let nodeSize: CGFloat = 1.3
            let nodeDist: CGFloat = 2.5
            ctx.setFillColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: notchLeft - nodeDist - nodeSize / 2.0, y: topY - 2.0, width: nodeSize, height: nodeSize))
            ctx.setFillColor(red: 1.0, green: 0.25, blue: 0.35, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: notchRight + nodeDist - nodeSize / 2.0, y: topY - 2.0, width: nodeSize, height: nodeSize))
            
            // 6. Iconic Spider-Man Lenses (White Ceramic with bold Black frames, vertically and horizontally centered)
            let eyeCenterY: CGFloat = notchBottom + 5.3
            let eyeInnerGap: CGFloat = 0.8
            let eyeWidth: CGFloat = 4.6
            
            // Left Eye
            let leftPath = CGMutablePath()
            leftPath.move(to: CGPoint(x: midX - eyeInnerGap, y: eyeCenterY - 2.3))
            leftPath.addLine(to: CGPoint(x: midX - eyeInnerGap - eyeWidth, y: eyeCenterY + 1.9))
            leftPath.addQuadCurve(to: CGPoint(x: midX - eyeInnerGap, y: eyeCenterY + 1.2), control: CGPoint(x: midX - eyeInnerGap - eyeWidth / 2.0, y: eyeCenterY + 2.7))
            leftPath.closeSubpath()
            
            ctx.setFillColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0)
            ctx.addPath(leftPath)
            ctx.fillPath()
            
            let leftLens = CGMutablePath()
            leftLens.move(to: CGPoint(x: midX - eyeInnerGap - 0.5, y: eyeCenterY - 1.5))
            leftLens.addLine(to: CGPoint(x: midX - eyeInnerGap - eyeWidth + 0.8, y: eyeCenterY + 1.4))
            leftLens.addQuadCurve(to: CGPoint(x: midX - eyeInnerGap - 0.5, y: eyeCenterY + 0.9), control: CGPoint(x: midX - eyeInnerGap - eyeWidth / 2.0, y: eyeCenterY + 2.1))
            leftLens.closeSubpath()
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
            ctx.addPath(leftLens)
            ctx.fillPath()
            
            // Right Eye (Exact mirror of Left Eye)
            let rightPath = CGMutablePath()
            rightPath.move(to: CGPoint(x: midX + eyeInnerGap, y: eyeCenterY - 2.3))
            rightPath.addLine(to: CGPoint(x: midX + eyeInnerGap + eyeWidth, y: eyeCenterY + 1.9))
            rightPath.addQuadCurve(to: CGPoint(x: midX + eyeInnerGap, y: eyeCenterY + 1.2), control: CGPoint(x: midX + eyeInnerGap + eyeWidth / 2.0, y: eyeCenterY + 2.7))
            rightPath.closeSubpath()
            
            ctx.setFillColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0)
            ctx.addPath(rightPath)
            ctx.fillPath()
            
            let rightLens = CGMutablePath()
            rightLens.move(to: CGPoint(x: midX + eyeInnerGap + 0.5, y: eyeCenterY - 1.5))
            rightLens.addLine(to: CGPoint(x: midX + eyeInnerGap + eyeWidth - 0.8, y: eyeCenterY + 1.4))
            rightLens.addQuadCurve(to: CGPoint(x: midX + eyeInnerGap + 0.5, y: eyeCenterY + 0.9), control: CGPoint(x: midX + eyeInnerGap + eyeWidth / 2.0, y: eyeCenterY + 2.1))
            rightLens.closeSubpath()
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
            ctx.addPath(rightLens)
            ctx.fillPath()
            
            return true
        }
        image.isTemplate = false // Render full vibrant colors
        return image
    }
}
