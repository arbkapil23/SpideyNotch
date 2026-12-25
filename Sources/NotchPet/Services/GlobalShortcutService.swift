import AppKit
import Carbon

public class GlobalShortcutService {
    public static let shared = GlobalShortcutService()
    
    private var hotKeyRefs: [EventHotKeyRef?] = []
    private var eventHandler: EventHandlerRef?
    public weak var petState: PetState?
    
    public enum Action: UInt32 {
        case toggleHUD = 1
        case toggleSpidey = 2
        case openSettings = 3
        case toggleTimer = 4
        case openShelf = 5
        case openMirror = 6
        case openCalendar = 7
        case openChat = 8
        case openPrompter = 9
    }
    
    public init() {}
    
    public func registerShortcuts(petState: PetState) {
        self.petState = petState
        unregisterShortcuts()
        
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        
        let handlerBlock: EventHandlerUPP = { _, inEvent, _ -> OSStatus in
            guard let event = inEvent else { return noErr }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            if status == noErr {
                DispatchQueue.main.async {
                    GlobalShortcutService.shared.handleHotKey(id: hotKeyID.id)
                }
            }
            return noErr
        }
        
        // Critical: Install on GetEventDispatcherTarget() for true macOS system-wide hotkey dispatch
        InstallEventHandler(GetEventDispatcherTarget(), handlerBlock, 1, &eventType, nil, &eventHandler)
        
        // 1. Option + Space (Toggle Notch Dashboard)
        registerHotKey(keyCode: UInt32(kVK_Space), modifiers: UInt32(optionKey), action: .toggleHUD)
        
        // 2. Option + N (Toggle Notch Dashboard alternative)
        registerHotKey(keyCode: UInt32(kVK_ANSI_N), modifiers: UInt32(optionKey), action: .toggleHUD)
        
        // 3. Option + S (Toggle Spidey Companion)
        registerHotKey(keyCode: UInt32(kVK_ANSI_S), modifiers: UInt32(optionKey), action: .toggleSpidey)
        
        // 4. Option + , (Open Spidey-Notch Settings)
        registerHotKey(keyCode: UInt32(kVK_ANSI_Comma), modifiers: UInt32(optionKey), action: .openSettings)
        
        // 5. Option + T (Toggle Focus Timer)
        registerHotKey(keyCode: UInt32(kVK_ANSI_T), modifiers: UInt32(optionKey), action: .toggleTimer)
        
        // 6. Option + V (Open File Shelf / Stash)
        registerHotKey(keyCode: UInt32(kVK_ANSI_V), modifiers: UInt32(optionKey), action: .openShelf)
        
        // 7. Option + M (Open Notch Mirror Glance)
        registerHotKey(keyCode: UInt32(kVK_ANSI_M), modifiers: UInt32(optionKey), action: .openMirror)
        
        // 8. Option + C (Open Multiverse Calendar & Radar)
        registerHotKey(keyCode: UInt32(kVK_ANSI_C), modifiers: UInt32(optionKey), action: .openCalendar)
        
        // 9. Option + A (Open Suit AI / Apple Intelligence Chat)
        registerHotKey(keyCode: UInt32(kVK_ANSI_A), modifiers: UInt32(optionKey), action: .openChat)
        
        // 10. Option + P (Open Camera Teleprompter)
        registerHotKey(keyCode: UInt32(kVK_ANSI_P), modifiers: UInt32(optionKey), action: .openPrompter)
    }
    
    private func registerHotKey(keyCode: UInt32, modifiers: UInt32, action: Action) {
        let signature = OSType(0x53504944) // 'SPID'
        let hotKeyID = EventHotKeyID(signature: signature, id: action.rawValue)
        var hotKeyRef: EventHotKeyRef?
        // Critical: Register on GetEventDispatcherTarget() to listen across all foreground apps
        let err = RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetEventDispatcherTarget(), 0, &hotKeyRef)
        if err == noErr {
            hotKeyRefs.append(hotKeyRef)
        }
    }
    
    public func handleHotKey(id: UInt32) {
        guard let action = Action(rawValue: id) else { return }
        switch action {
        case .toggleHUD:
            petState?.toggleExpandedFromMenuBar()
        case .toggleSpidey:
            petState?.toggleSpideyVisibility()
        case .openSettings:
            SettingsWindowManager.shared.showSettings()
        case .toggleTimer:
            petState?.toggleTimer()
        case .openShelf:
            if petState?.isExpanded == false {
                petState?.isExpanded = true
            }
            petState?.activeTab = .shelf
        case .openMirror:
            if petState?.isExpanded == false {
                petState?.isExpanded = true
            }
            petState?.activeTab = .mirror
        case .openCalendar:
            if petState?.isExpanded == false {
                petState?.isExpanded = true
            }
            petState?.activeTab = .calendar
        case .openChat:
            if petState?.isExpanded == false {
                petState?.isExpanded = true
            }
            petState?.activeTab = .chat
        case .openPrompter:
            if petState?.isExpanded == false {
                petState?.isExpanded = true
            }
            petState?.activeTab = .prompter
        }
    }
    
    public func unregisterShortcuts() {
        for ref in hotKeyRefs {
            if let r = ref {
                UnregisterEventHotKey(r)
            }
        }
        hotKeyRefs.removeAll()
        if let h = eventHandler {
            RemoveEventHandler(h)
            eventHandler = nil
        }
    }
}
