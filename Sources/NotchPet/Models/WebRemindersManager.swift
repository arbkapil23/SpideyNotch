import Foundation
import Combine

public enum ReminderPriority: Int, Codable, CaseIterable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3
    
    public var title: String {
        switch self {
        case .none: return "None"
        case .low: return "!"
        case .medium: return "!!"
        case .high: return "!!!"
        }
    }
}

public enum ReminderListCategory: String, Codable, CaseIterable, Identifiable {
    case patrol = "Patrol Missions"
    case bugle = "Daily Bugle"
    case lab = "Stark Tech Lab"
    case personal = "Peter's Life"
    
    public var id: String { rawValue }
    
    public var icon: String {
        switch self {
        case .patrol: return "shield.lefthalf.filled"
        case .bugle: return "newspaper.fill"
        case .lab: return "atom"
        case .personal: return "person.crop.circle.fill"
        }
    }
}

public struct WebReminderItem: Identifiable, Codable, Equatable {
    public let id: UUID
    public var title: String
    public var notes: String
    public var isCompleted: Bool
    public var isFlagged: Bool
    public var dueDate: Date?
    public var priority: ReminderPriority
    public var category: ReminderListCategory
    public let createdAt: Date
    
    public init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        isCompleted: Bool = false,
        isFlagged: Bool = false,
        dueDate: Date? = nil,
        priority: ReminderPriority = .none,
        category: ReminderListCategory = .patrol,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.isCompleted = isCompleted
        self.isFlagged = isFlagged
        self.dueDate = dueDate
        self.priority = priority
        self.category = category
        self.createdAt = createdAt
    }
}

public class WebRemindersManager: ObservableObject {
    public static let shared = WebRemindersManager()
    
    @Published public var reminders: [WebReminderItem] = []
    @Published public var selectedFilter: ReminderSmartFilter = .all
    @Published public var selectedCategory: ReminderListCategory? = nil
    @Published public var searchQuery: String = ""
    
    private let storageKey = "NotchPet_WebReminders_V1"
    
    public enum ReminderSmartFilter: String, CaseIterable, Identifiable {
        case today = "Today"
        case scheduled = "Scheduled"
        case all = "All"
        case flagged = "Flagged"
        case completed = "Completed"
        
        public var id: String { rawValue }
        
        public var icon: String {
            switch self {
            case .today: return "calendar.badge.clock"
            case .scheduled: return "calendar"
            case .all: return "tray.fill"
            case .flagged: return "flag.fill"
            case .completed: return "checkmark.circle.fill"
            }
        }
    }
    
    public init() {
        loadReminders()
        if reminders.isEmpty {
            seedDefaultReminders()
        }
    }
    
    public var filteredReminders: [WebReminderItem] {
        var list = reminders
        
        // 1. Text Search Filter
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(q) ||
                $0.notes.lowercased().contains(q) ||
                $0.category.rawValue.lowercased().contains(q)
            }
        }
        
        // 2. Category Filter (if specified)
        if let cat = selectedCategory {
            list = list.filter { $0.category == cat }
        }
        
        // 3. Smart List Filter
        let calendar = Calendar.current
        let today = Date()
        
        switch selectedFilter {
        case .today:
            list = list.filter { item in
                guard !item.isCompleted, let due = item.dueDate else { return false }
                return calendar.isDate(due, inSameDayAs: today)
            }
        case .scheduled:
            list = list.filter { item in
                guard !item.isCompleted else { return false }
                return item.dueDate != nil
            }
        case .all:
            list = list.filter { !$0.isCompleted }
        case .flagged:
            list = list.filter { !$0.isCompleted && $0.isFlagged }
        case .completed:
            list = list.filter { $0.isCompleted }
        }
        
        // Sort: Flagged & High priority first, then due date
        return list.sorted { (a, b) -> Bool in
            if a.isFlagged != b.isFlagged {
                return a.isFlagged && !b.isFlagged
            }
            if a.priority.rawValue != b.priority.rawValue {
                return a.priority.rawValue > b.priority.rawValue
            }
            if let aDue = a.dueDate, let bDue = b.dueDate {
                return aDue < bDue
            }
            return a.createdAt > b.createdAt
        }
    }
    
    public func countForFilter(_ filter: ReminderSmartFilter) -> Int {
        let calendar = Calendar.current
        let today = Date()
        
        switch filter {
        case .today:
            return reminders.filter { item in
                guard !item.isCompleted, let due = item.dueDate else { return false }
                return calendar.isDate(due, inSameDayAs: today)
            }.count
        case .scheduled:
            return reminders.filter { !$0.isCompleted && $0.dueDate != nil }.count
        case .all:
            return reminders.filter { !$0.isCompleted }.count
        case .flagged:
            return reminders.filter { !$0.isCompleted && $0.isFlagged }.count
        case .completed:
            return reminders.filter { $0.isCompleted }.count
        }
    }
    
    public func addReminder(
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        priority: ReminderPriority = .none,
        category: ReminderListCategory = .patrol,
        isFlagged: Bool = false
    ) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        let item = WebReminderItem(
            title: trimmed,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            isCompleted: false,
            isFlagged: isFlagged,
            dueDate: dueDate,
            priority: priority,
            category: category
        )
        reminders.insert(item, at: 0)
        saveReminders()
    }
    
    public func toggleCompletion(id: UUID) {
        if let idx = reminders.firstIndex(where: { $0.id == id }) {
            reminders[idx].isCompleted.toggle()
            saveReminders()
        }
    }
    
    public func toggleFlag(id: UUID) {
        if let idx = reminders.firstIndex(where: { $0.id == id }) {
            reminders[idx].isFlagged.toggle()
            saveReminders()
        }
    }
    
    public func updateReminder(_ item: WebReminderItem) {
        if let idx = reminders.firstIndex(where: { $0.id == item.id }) {
            reminders[idx] = item
            saveReminders()
        }
    }
    
    public func deleteReminder(id: UUID) {
        reminders.removeAll(where: { $0.id == id })
        saveReminders()
    }
    
    private func saveReminders() {
        if let data = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadReminders() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let items = try? JSONDecoder().decode([WebReminderItem].self, from: data) {
            self.reminders = items
        }
    }
    
    private func seedDefaultReminders() {
        let today = Date()
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today)
        let later = cal.date(byAdding: .day, value: 3, to: today)
        
        reminders = [
            WebReminderItem(
                title: "Calibrate Stark Suit web-fluid viscosity & nozzles",
                notes: "Check pressure chamber 3 and replace seals",
                isCompleted: false,
                isFlagged: true,
                dueDate: today,
                priority: .high,
                category: .lab
            ),
            WebReminderItem(
                title: "Deliver Queens bank robbery photos to J. Jonah Jameson",
                notes: "Front page exclusive for tomorrow's edition",
                isCompleted: false,
                isFlagged: false,
                dueDate: today,
                priority: .medium,
                category: .bugle
            ),
            WebReminderItem(
                title: "Pick up organic groceries & vitamins for Aunt May",
                notes: "Forest Hills market on the swing back",
                isCompleted: false,
                isFlagged: false,
                dueDate: today,
                priority: .low,
                category: .personal
            ),
            WebReminderItem(
                title: "Patrol Manhattan rooftops & scan police scanner frequencies",
                notes: "Keep ear open for Oscorp perimeter anomalies",
                isCompleted: false,
                isFlagged: true,
                dueDate: tomorrow,
                priority: .high,
                category: .patrol
            ),
            WebReminderItem(
                title: "Midtown High quantum physics lab assignment",
                notes: "Double check calculations on dimensional rift wave",
                isCompleted: false,
                isFlagged: false,
                dueDate: later,
                priority: .none,
                category: .personal
            ),
            WebReminderItem(
                title: "Replace damaged left web-shooter lens filter",
                notes: "Nanotech patch applied successfully",
                isCompleted: true,
                isFlagged: false,
                dueDate: today,
                priority: .none,
                category: .lab
            )
        ]
        saveReminders()
    }
}
