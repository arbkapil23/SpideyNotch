import AppKit
import Combine
import Foundation

public struct ClipboardItem: Identifiable, Equatable {
    public let id: UUID
    public var content: String
    public let timestamp: Date
    public var isPinned: Bool
    
    public init(id: UUID = UUID(), content: String, timestamp: Date = Date(), isPinned: Bool = false) {
        self.id = id
        self.content = content
        self.timestamp = timestamp
        self.isPinned = isPinned
    }
    
    public var relativeTime: String {
        let seconds = -timestamp.timeIntervalSinceNow
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let mins = Int(seconds / 60)
            return "\(mins)m ago"
        } else if seconds < 86400 {
            let hours = Int(seconds / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(seconds / 86400)
            return "\(days)d ago"
        }
    }
}

public class ClipboardMonitor: ObservableObject {
    public static let shared = ClipboardMonitor()
    
    @Published public var items: [ClipboardItem] = []
    @Published public var searchQuery: String = ""
    
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    
    public init() {
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    public func startMonitoring() {
        lastChangeCount = NSPasteboard.general.changeCount
        // Check initial pasteboard item
        checkClipboard()
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }
    
    public func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        if pasteboard.changeCount != lastChangeCount {
            lastChangeCount = pasteboard.changeCount
            if let copiedString = pasteboard.string(forType: .string),
               !copiedString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    // Avoid duplicate consecutive entries if content matches the latest item
                    if let first = self.items.first, first.content == copiedString {
                        return
                    }
                    // Insert at top
                    let newItem = ClipboardItem(content: copiedString)
                    self.items.insert(newItem, at: 0)
                    
                    // Prune unpinned items if over 35 items
                    if self.items.count > 35 {
                        if let lastUnpinnedIndex = self.items.lastIndex(where: { !$0.isPinned }) {
                            self.items.remove(at: lastUnpinnedIndex)
                        }
                    }
                }
            }
        }
    }
    
    public func copyToClipboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }
    
    public func updateItemContent(id: UUID, newContent: String) {
        if let idx = items.firstIndex(where: { $0.id == id }) {
            items[idx].content = newContent
            copyToClipboard(newContent)
        }
    }
    
    public func pasteToActiveApp(_ text: String, petState: PetState? = nil) {
        copyToClipboard(text)
        
        // 1. Immediately dismiss/collapse the Notch HUD so the underlying target application becomes active
        petState?.closeExpanded()
        NSApp.deactivate()
        
        // 2. Allow macOS window manager 0.20s to transfer input focus back to the target document
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            // AppleScript system events keystroke Cmd+V
            let script = """
            tell application "System Events"
                keystroke "v" using command down
            end tell
            """
            var err: NSDictionary?
            if let appleScript = NSAppleScript(source: script) {
                appleScript.executeAndReturnError(&err)
            }
            
            // Backup CGEvent post
            let src = CGEventSource(stateID: .hidSystemState)
            let vDown = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: true)
            vDown?.flags = .maskCommand
            let vUp = CGEvent(keyboardEventSource: src, virtualKey: 0x09, keyDown: false)
            vUp?.flags = .maskCommand
            vDown?.post(tap: .cghidEventTap)
            vUp?.post(tap: .cghidEventTap)
        }
    }
    
    public func togglePin(_ item: ClipboardItem) {
        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx].isPinned.toggle()
        }
    }
    
    public func deleteItem(_ item: ClipboardItem) {
        items.removeAll(where: { $0.id == item.id })
    }
    
    public func clearHistory() {
        items.removeAll(where: { !$0.isPinned })
    }
    
    public var filteredItems: [ClipboardItem] {
        let base: [ClipboardItem]
        if searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            base = items
        } else {
            let q = searchQuery.lowercased()
            base = items.filter { $0.content.lowercased().contains(q) }
        }
        
        // Sort: Pinned items first, then by timestamp desc
        return base.sorted { (a, b) -> Bool in
            if a.isPinned != b.isPinned {
                return a.isPinned && !b.isPinned
            }
            return a.timestamp > b.timestamp
        }
    }
}
