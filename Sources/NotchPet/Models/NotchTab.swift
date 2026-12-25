import SwiftUI

public enum NotchTab: String, CaseIterable, Identifiable {
    case chat = "SPIDEY-AI"
    case prompter = "TELEPROMPTER"
    case shelf = "WEB-SHELF"
    case reminders = "WEB-REMINDERS"
    case notes = "APPLE-NOTES"
    case clipboard = "CLIPBOARD"
    case calendar = "MULTIVERSE-CALENDAR"
    case timer = "FOCUS-TIMER"
    case media = "SPIDER-BEATS"
    case controls = "WEB-CONTROLS"
    case mirror = "MASK-GLANCE"
    case weather = "DAILY-BUGLE"
    
    public var id: String { rawValue }
    
    public init?(rawValue: String) {
        switch rawValue {
        case "MULTIVERSE-CALENDAR": self = .calendar
        case "SPIDEY-AI", "SUIT-AI", "APPLE-INTELLIGENCE", "CHAT": self = .chat
        case "WEB-CONTROLS": self = .controls
        case "APPLE-NOTES", "VENOM-NOTES": self = .notes
        case "SPIDER-BEATS": self = .media
        case "FOCUS-TIMER": self = .timer
        case "SUIT-AUDIO", "WEB-REMINDERS": self = .reminders
        case "WEB-SHELF": self = .shelf
        case "CLIPBOARD": self = .clipboard
        case "DAILY-BUGLE": self = .weather
        case "MASK-GLANCE": self = .mirror
        case "TELEPROMPTER", "PROMPTER": self = .prompter
        default: return nil
        }
    }
    
    public var iconName: String {
        switch self {
        case .chat: return "sparkles"
        case .controls: return "slider.horizontal.3"
        case .calendar: return "calendar"
        case .notes: return "note.text"
        case .media: return "music.note"
        case .timer: return "timer"
        case .reminders: return "checklist"
        case .shelf: return "tray.and.arrow.down.fill"
        case .clipboard: return "doc.on.clipboard.fill"
        case .weather: return "newspaper.fill"
        case .mirror: return "camera.fill"
        case .prompter: return "text.viewfinder"
        }
    }
    
    public var tintColor: Color {
        switch self {
        case .chat: return Color(red: 0.75, green: 0.35, blue: 1.0) // Apple Intelligence Iridescent Violet
        case .controls: return Color(red: 0.95, green: 0.20, blue: 0.25)
        case .calendar: return Color(red: 0.0, green: 0.85, blue: 1.0)
        case .notes: return Color(red: 1.0, green: 0.80, blue: 0.18) // Apple Notes Vibrant Gold
        case .media: return Color(red: 1.0, green: 0.25, blue: 0.50)
        case .timer: return Color(red: 0.10, green: 0.85, blue: 0.50)
        case .reminders: return Color(red: 0.15, green: 0.85, blue: 1.0) // Spidey Electric Cyan
        case .shelf: return Color(red: 0.95, green: 0.45, blue: 0.20)
        case .clipboard: return Color(red: 0.45, green: 0.40, blue: 1.0)
        case .weather: return Color(red: 1.0, green: 0.65, blue: 0.20)
        case .mirror: return Color(red: 0.20, green: 0.90, blue: 0.75)
        case .prompter: return Color(red: 0.15, green: 0.95, blue: 0.70) // Luminous Prompter Emerald
        }
    }
    
    public var title: String {
        switch self {
        case .calendar: return "Multiverse Calendar"
        case .chat: return "Suit AI (Apple Intelligence)"
        case .controls: return "Web Controls"
        case .notes: return "Apple Notes"
        case .media: return "Spider Beats"
        case .timer: return "Focus Timer"
        case .reminders: return "Web Reminders"
        case .shelf: return "Web Shelf"
        case .clipboard: return "Clipboard History"
        case .weather: return "Daily Bugle Weather"
        case .mirror: return "Mask Glance"
        case .prompter: return "Teleprompter"
        }
    }
}
