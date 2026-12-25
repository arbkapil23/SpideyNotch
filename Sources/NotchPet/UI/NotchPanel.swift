import AppKit
import SwiftUI

public struct MacNotchMetrics {
    public let width: CGFloat
    public let height: CGFloat
    public let hasNotch: Bool
    
    public static var current: MacNotchMetrics {
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else {
            return MacNotchMetrics(width: 185, height: 33.5, hasNotch: true)
        }
        
        var notchWidth: CGFloat = 185
        var notchHeight: CGFloat = 33.5
        var hasNotch = false
        
        if let tl = screen.auxiliaryTopLeftArea?.width,
           let tr = screen.auxiliaryTopRightArea?.width {
            notchWidth = screen.frame.width - tl - tr
        }
        
        if screen.safeAreaInsets.top > 0 {
            notchHeight = screen.safeAreaInsets.top
            hasNotch = true
        }
        
        return MacNotchMetrics(
            width: max(160, notchWidth),
            height: max(28, notchHeight),
            hasNotch: hasNotch
        )
    }
}

public class NotchHitTestContainerView: NSView {
    public weak var petState: PetState?
    
    public init(frame: NSRect, petState: PetState?) {
        self.petState = petState
        super.init(frame: frame)
        self.registerForDraggedTypes([
            .fileURL,
            NSPasteboard.PasteboardType("public.file-url"),
            NSPasteboard.PasteboardType("NSFilenamesPboardType"),
            .string
        ])
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    public override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        let metrics = MacNotchMetrics.current
        let isExpanded = petState?.isExpanded ?? false
        let notchCenterX = bounds.width / 2.0
        
        let activeRect: NSRect
        if isExpanded {
            let activeWidth: CGFloat = 930
            let activeHeight: CGFloat = 478
            let activeX = notchCenterX - (activeWidth / 2.0)
            let activeY = bounds.height - activeHeight
            activeRect = NSRect(x: activeX, y: activeY, width: activeWidth, height: activeHeight)
        } else {
            let minX = notchCenterX - (metrics.width / 2.0) - 24
            let maxX = notchCenterX + (metrics.width / 2.0) + 24
            let activeWidth = maxX - minX
            let activeHeight = metrics.height + 16
            let activeX = minX
            let activeY = bounds.height - activeHeight
            activeRect = NSRect(x: activeX, y: activeY, width: activeWidth, height: activeHeight)
        }
        
        let localPoint = self.convert(sender.draggingLocation, from: nil)
        if activeRect.contains(localPoint) {
            DispatchQueue.main.async {
                self.petState?.isTargetedForDrop = true
                if self.petState?.isExpanded == false {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        self.petState?.isExpanded = true
                        self.petState?.activeTab = .shelf
                    }
                }
            }
            return .copy
        }
        return []
    }
    
    public override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        return .copy
    }
    
    public override func draggingExited(_ sender: NSDraggingInfo?) {
        DispatchQueue.main.async {
            self.petState?.isTargetedForDrop = false
        }
    }
    
    public override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        DispatchQueue.main.async {
            self.petState?.isTargetedForDrop = false
        }
        
        var collectedPaths: [String] = []
        let pb = sender.draggingPasteboard
        
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] {
            for u in urls where u.isFileURL {
                collectedPaths.append(u.path)
            }
        }
        
        if collectedPaths.isEmpty, let filenames = pb.propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String] {
            collectedPaths.append(contentsOf: filenames)
        }
        
        guard !collectedPaths.isEmpty else { return false }
        
        DispatchQueue.main.async {
            self.petState?.addShelvedFiles(collectedPaths)
            self.petState?.activeTab = .shelf
            if collectedPaths.count == 1, let first = collectedPaths.first {
                let name = URL(fileURLWithPath: first).lastPathComponent
                self.petState?.showToast("Stashed \(name) on Shelf!")
            } else {
                self.petState?.showToast("Stashed \(collectedPaths.count) files on Shelf!")
            }
        }
        return true
    }
    
    public override func hitTest(_ point: NSPoint) -> NSView? {
        let metrics = MacNotchMetrics.current
        let isExpanded = petState?.isExpanded ?? false
        let notchCenterX = bounds.width / 2.0
        
        let activeRect: NSRect
        if isExpanded {
            let activeWidth: CGFloat = 930
            let activeHeight: CGFloat = 478
            let activeX = notchCenterX - (activeWidth / 2.0)
            let activeY = bounds.height - activeHeight
            activeRect = NSRect(x: activeX, y: activeY, width: activeWidth, height: activeHeight)
        } else {
            let localPoint = (self.superview != nil) ? self.convert(point, from: self.superview) : point
            
            // Check if reminder notification alert banner is showing beneath notch
            if AppleRemindersService.shared.activeReminderAlert != nil {
                let alertWidth: CGFloat = 380
                let alertHeight: CGFloat = metrics.height + 54
                let alertRect = NSRect(
                    x: notchCenterX - (alertWidth / 2.0),
                    y: bounds.height - alertHeight,
                    width: alertWidth,
                    height: alertHeight
                )
                if alertRect.contains(localPoint) {
                    return super.hitTest(point)
                }
            }
            
            let isRightPillVisible = petState?.isTimerRunning == true || MediaService.shared.isPlaying || AmbianceSoundManager.shared.isPlaying
            let leftReach: CGFloat = petState?.isSpideyVisible == true ? 36.0 : 10.0 // Covers Spidey on left, with slight tolerance
            let rightReach: CGFloat = isRightPillVisible ? 68.0 : 10.0 // Covers Timer/Music on right, with slight tolerance
            
            let minX = notchCenterX - (metrics.width / 2.0) - leftReach
            let maxX = notchCenterX + (metrics.width / 2.0) + rightReach
            let activeWidth = maxX - minX
            let activeHeight = metrics.height + 12
            let activeX = minX
            let activeY = bounds.height - activeHeight
            activeRect = NSRect(x: activeX, y: activeY, width: activeWidth, height: activeHeight)
        }
        
        let localPoint = (self.superview != nil) ? self.convert(point, from: self.superview) : point
        
        if activeRect.contains(localPoint) {
            return super.hitTest(point)
        }
        
        // Outside the active notch rect: return nil so clicks and hovers pass straight through to background apps
        return nil
    }
}

public class NotchPanel: NSPanel {
    public static let defaultWidth: CGFloat = 940
    public static let defaultHeight: CGFloat = 500
    
    /// Vertical shift offset (set to 0.0 to sit flush with the hardware notch at the top edge of the display)
    public static var verticalShiftOffset: CGFloat = 0.0
    
    public weak var petState: PetState?
    
    public init(contentView: AnyView, petState: PetState? = nil) {
        self.petState = petState
        
        let contentRect = NSRect(
            x: 0,
            y: 0,
            width: NotchPanel.defaultWidth,
            height: NotchPanel.defaultHeight
        )
        
        let styleMask: NSWindow.StyleMask = [
            .borderless,
            .nonactivatingPanel
        ]
        
        super.init(
            contentRect: contentRect,
            styleMask: styleMask,
            backing: .buffered,
            defer: false
        )
        
        self.isFloatingPanel = true
        self.isOpaque = false
        self.titleVisibility = .hidden
        self.titlebarAppearsTransparent = true
        self.backgroundColor = .clear
        self.ignoresMouseEvents = false
        self.registerForDraggedTypes([
            .fileURL,
            NSPasteboard.PasteboardType("public.file-url"),
            NSPasteboard.PasteboardType("NSFilenamesPboardType"),
            .string
        ])
        self.acceptsMouseMovedEvents = true
        self.hidesOnDeactivate = false
        self.level = NSWindow.Level(Int(CGWindowLevelForKey(.mainMenuWindow)) + 3)
        self.collectionBehavior = [
            .fullScreenAuxiliary,
            .stationary,
            .canJoinAllSpaces,
            .ignoresCycle
        ]
        self.isReleasedWhenClosed = false
        
        let container = NotchHitTestContainerView(frame: contentRect, petState: petState)
        let hostingView = NSHostingView(rootView: contentView)
        hostingView.frame = contentRect
        hostingView.autoresizingMask = [.width, .height]
        container.addSubview(hostingView)
        
        self.contentView = container
        
        positionUnderNotch()
        
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.positionUnderNotch()
        }
    }
    
    public override var canBecomeKey: Bool {
        petState?.isExpanded ?? false
    }
    
    public override var canBecomeMain: Bool {
        false
    }
    
    public func positionUnderNotch() {
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
        
        let screenFrame = screen.frame
        let windowWidth = NotchPanel.defaultWidth
        let windowHeight = NotchPanel.defaultHeight
        
        let xPos = screenFrame.origin.x + (screenFrame.width / 2.0) - (windowWidth / 2.0)
        let yPos = screenFrame.origin.y + screenFrame.height - windowHeight - NotchPanel.verticalShiftOffset
        
        self.setFrame(
            NSRect(x: xPos, y: yPos, width: windowWidth, height: windowHeight),
            display: true
        )
    }
}
