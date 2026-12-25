import AppKit
import Combine

public class MouseTracker {
    private unowned let petState: PetState
    private unowned let notchPanel: NotchPanel
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var trackingTimer: Timer?
    
    public init(petState: PetState, notchPanel: NotchPanel) {
        self.petState = petState
        self.notchPanel = notchPanel
    }
    
    public func startTracking() {
        // By default, ignore mouse events so all apps below the notch are 100% clickable
        notchPanel.ignoresMouseEvents = true
        
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged, .leftMouseDown, .rightMouseDown, .keyDown]) { [weak self] event in
            guard let self = self else { return }
            
            // Handle global shortcuts
            if event.type == .keyDown {
                if self.handleKeyDown(event) {
                    return
                }
            }
            
            // Clicking outside expanded HUD collapses it if NOT pinned open via menu bar
            if event.type == .leftMouseDown || event.type == .rightMouseDown {
                if self.petState.isExpanded && !self.petState.isPinnedOpen {
                    guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
                    let mouseLoc = NSEvent.mouseLocation
                    let expandedWidth: CGFloat = 920
                    let expandedHeight: CGFloat = 480
                    let expandedRect = CGRect(
                        x: screen.frame.midX - (expandedWidth / 2.0) - 10,
                        y: screen.frame.maxY - expandedHeight - 10 - NotchPanel.verticalShiftOffset,
                        width: expandedWidth + 20,
                        height: expandedHeight + 15
                    )
                    if !expandedRect.contains(mouseLoc) {
                        self.petState.closeExpanded()
                    }
                }
            }
            
            self.checkCursorPosition()
        }
        
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged, .keyDown]) { [weak self] event in
            guard let self = self else { return event }
            
            if event.type == .keyDown {
                if self.handleKeyDown(event) {
                    return nil
                }
            }
            
            self.checkCursorPosition()
            return event
        }
        
        // Continuous 60fps timer ensures gaze never freezes when cursor enters the notch or moves rapidly
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.checkCursorPosition()
        }
        RunLoop.main.add(timer, forMode: .common)
        trackingTimer = timer
    }
    
    public func stopTracking() {
        trackingTimer?.invalidate()
        trackingTimer = nil
        
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }
    
    public func checkCursorPosition() {
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
        let mouseLoc = NSEvent.mouseLocation
        let screenFrame = screen.frame
        let metrics = MacNotchMetrics.current
        
        // Precise hover trigger rect matching the physical notch and visible wings with slight buffer:
        let isRightPillVisible = petState.isTimerRunning || MediaService.shared.isPlaying || AmbianceSoundManager.shared.isPlaying
        let leftReach: CGFloat = petState.isSpideyVisible ? 36.0 : 10.0 // Covers Spidey on the left if visible
        let rightReach: CGFloat = isRightPillVisible ? 68.0 : 10.0 // Covers Timer/Music if running
        
        let minX = screenFrame.midX - (metrics.width / 2.0) - leftReach
        let maxX = screenFrame.midX + (metrics.width / 2.0) + rightReach
        let notchTotalWidth = maxX - minX
        let notchHeight = metrics.height + 12
        let notchRect = CGRect(
            x: minX,
            y: screenFrame.maxY - notchHeight - NotchPanel.verticalShiftOffset,
            width: notchTotalWidth,
            height: notchHeight
        )
        
        // Expanded HUD rect with comfortable margin covering the full 904x460 layout
        let expandedWidth: CGFloat = 920
        let expandedHeight: CGFloat = 480
        let expandedRect = CGRect(
            x: screenFrame.midX - (expandedWidth / 2.0) - 10,
            y: screenFrame.maxY - expandedHeight - 10 - NotchPanel.verticalShiftOffset,
            width: expandedWidth + 20,
            height: expandedHeight + 15
        )
        
        // Real-Time Gaze Calculation for Spidey eyes
        let spideyX: CGFloat
        let spideyY: CGFloat
        if petState.isExpanded {
            spideyX = screenFrame.midX - (expandedWidth / 2.0) + 32
            spideyY = screenFrame.maxY - 25 - NotchPanel.verticalShiftOffset
        } else {
            spideyX = screenFrame.midX - (metrics.width / 2.0) - 20
            spideyY = screenFrame.maxY - (metrics.height / 2.0) - NotchPanel.verticalShiftOffset
        }
        let deltaX = mouseLoc.x - spideyX
        let deltaY = mouseLoc.y - spideyY
        let dist = hypot(deltaX, deltaY)
        
        var targetGaze = CGPoint.zero
        if dist > 0.001 {
            let clamped = min(dist, 600.0) / 600.0
            let nx = (deltaX / dist) * clamped
            let ny = -(deltaY / dist) * clamped // Invert Y because Cocoa screen origin is bottom-left
            targetGaze = CGPoint(x: nx, y: ny)
        }
        
        let updateBlock = { [weak self] in
            guard let self = self else { return }
            
            if AppSettings.shared.eyeTrackingEnabled {
                self.petState.cursorGaze = targetGaze
            } else {
                self.petState.cursorGaze = .zero
            }
            
            let isInside = self.petState.isExpanded ? expandedRect.contains(mouseLoc) : notchRect.contains(mouseLoc)
            self.petState.setHovered(isInside)
        }
        
        if Thread.isMainThread {
            updateBlock()
        } else {
            DispatchQueue.main.async(execute: updateBlock)
        }
    }
    
    private func handleKeyDown(_ event: NSEvent) -> Bool {
        // ESC key: Dismiss expanded HUD (only if not editing or cancelling modal)
        if event.keyCode == 53 {
            if petState.isExpanded {
                petState.closeExpanded()
                return true
            }
        }
        
        // CRITICAL: If the user is currently focused/typing in any text field, text view, or field editor,
        // NEVER intercept number keys, character keys, or arrow keys!
        if let responder = event.window?.firstResponder {
            if responder is NSTextView || responder is NSText || responder is NSTextField {
                return false
            }
        }
        
        let hasOption = event.modifierFlags.contains(.option)
        let hasCmd = event.modifierFlags.contains(.command)
        let hasControl = event.modifierFlags.contains(.control)
        
        // Option-only combinations (Option+N, Option+S, Option+,, Option+T, Option+V)
        if hasOption && !hasCmd && !hasControl {
            switch event.keyCode {
            case 45: // N
                petState.toggleExpandedFromMenuBar()
                return true
            case 1:  // S
                petState.toggleSpideyVisibility()
                return true
            case 43: // ,
                SettingsWindowManager.shared.showSettings()
                return true
            case 17: // T
                petState.toggleTimer()
                return true
            case 9:  // V
                if !petState.isExpanded { petState.isExpanded = true }
                petState.activeTab = .shelf
                return true
            default:
                break
            }
        }
        
        // Tab switching via Cmd + 1..9 (Standard macOS tab navigation)
        if petState.isExpanded && hasCmd && !hasOption && !hasControl {
            let tabs = AppSettings.shared.visibleTabs
            let numberKeyCodes: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25]
            if let numIndex = numberKeyCodes.firstIndex(of: event.keyCode), numIndex < tabs.count {
                petState.activeTab = tabs[numIndex]
                return true
            }
        }
        
        // When expanded and NOT editing text, support Left/Right arrow navigation across visible tabs
        if petState.isExpanded && !hasCmd && !hasOption && !hasControl {
            // Spacebar: Toggle Teleprompter Play/Pause when on prompter tab
            if petState.activeTab == .prompter && event.keyCode == 49 {
                TeleprompterManager.shared.togglePlayPause()
                return true
            }
            
            // Up/Down arrows: Jog Teleprompter scroll when on prompter tab
            if petState.activeTab == .prompter {
                if event.keyCode == 126 { // Up Arrow
                    TeleprompterManager.shared.jog(by: -50)
                    return true
                } else if event.keyCode == 125 { // Down Arrow
                    TeleprompterManager.shared.jog(by: 50)
                    return true
                }
            }
            
            let tabs = AppSettings.shared.visibleTabs
            guard !tabs.isEmpty, let currentIndex = tabs.firstIndex(of: petState.activeTab) else { return false }
            
            if event.keyCode == 123 { // Left Arrow
                let prevIndex = (currentIndex - 1 + tabs.count) % tabs.count
                petState.activeTab = tabs[prevIndex]
                return true
            } else if event.keyCode == 124 { // Right Arrow
                let nextIndex = (currentIndex + 1) % tabs.count
                petState.activeTab = tabs[nextIndex]
                return true
            }
        }
        
        return false
    }
}
