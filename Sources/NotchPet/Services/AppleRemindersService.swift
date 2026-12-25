import Foundation
import Combine
import EventKit
import SwiftUI
import AppKit

public enum RemindersAuthStatus: String, CaseIterable {
    case notDetermined
    case restricted
    case denied
    case authorized
}

public struct AppleReminderList: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let color: Color
    public var count: Int
    
    public init(id: String, title: String, color: Color, count: Int = 0) {
        self.id = id
        self.title = title
        self.color = color
        self.count = count
    }
}

public struct AppleReminderItem: Identifiable, Equatable {
    public let id: String
    public var title: String
    public var notes: String
    public var url: String
    public var isCompleted: Bool
    public var isFlagged: Bool
    public var dueDate: Date?
    public var hasTime: Bool
    public var priority: Int // 0: None, 1: High, 5: Medium, 9: Low
    public var listTitle: String
    public var listColor: Color
    public var listId: String
    public var locationTitle: String
    public var tags: [String]
    public var creationDate: Date
    
    public init(
        id: String,
        title: String,
        notes: String = "",
        url: String = "",
        isCompleted: Bool = false,
        isFlagged: Bool = false,
        dueDate: Date? = nil,
        hasTime: Bool = false,
        priority: Int = 0,
        listTitle: String = "Reminders",
        listColor: Color = .cyan,
        listId: String = "",
        locationTitle: String = "",
        tags: [String] = [],
        creationDate: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.url = url
        self.isCompleted = isCompleted
        self.isFlagged = isFlagged
        self.dueDate = dueDate
        self.hasTime = hasTime
        self.priority = priority
        self.listTitle = listTitle
        self.listColor = listColor
        self.listId = listId
        self.locationTitle = locationTitle
        self.tags = tags
        self.creationDate = creationDate
    }
    
    public var isOverdue: Bool {
        guard !isCompleted, let due = dueDate else { return false }
        return due < Date()
    }
    
    public var prioritySymbol: String {
        switch priority {
        case 1...4: return "!!!"
        case 5: return "!!"
        case 9: return "!"
        default: return ""
        }
    }
    
    public var formattedDueDate: String {
        guard let due = dueDate else { return "" }
        let cal = Calendar.current
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = hasTime ? "h:mm a" : ""
        let timeStr = hasTime ? ", " + timeFormatter.string(from: due) : ""
        
        if cal.isDateInToday(due) {
            return "Today\(timeStr)"
        } else if cal.isDateInTomorrow(due) {
            return "Tomorrow\(timeStr)"
        } else if cal.isDateInYesterday(due) {
            return "Yesterday\(timeStr)"
        } else {
            let df = DateFormatter()
            df.dateFormat = "MMM d"
            return df.string(from: due) + timeStr
        }
    }
}

public class AppleRemindersService: ObservableObject {
    public static let shared = AppleRemindersService()
    
    private let eventStore = EKEventStore()
    
    @Published public var authStatus: RemindersAuthStatus = .notDetermined
    @Published public var reminders: [AppleReminderItem] = []
    @Published public var lists: [AppleReminderList] = []
    @Published public var selectedFilter: SmartFilter = .today
    @Published public var selectedListId: String? = nil
    @Published public var searchQuery: String = ""
    @Published public var showCompleted: Bool = true
    @Published public var isSyncing: Bool = false
    @Published public var lastSyncTime: Date? = nil
    @Published public var lastErrorMessage: String? = nil
    
    // MARK: - Draft State (Preserved across Notch collapses & tab switching)
    @Published public var draftTitle: String = ""
    @Published public var draftDueDate: Date = Date()
    @Published public var draftDueTime: Date = Date()
    @Published public var draftHasDate: Bool = false
    @Published public var draftHasTime: Bool = false
    @Published public var draftPriority: Int = 0
    @Published public var draftFlagged: Bool = false
    @Published public var draftListId: String? = nil
    
    // MARK: - Due Reminder HUD Alert (Direct Notch Pop-up)
    @Published public var activeReminderAlert: AppleReminderItem? = nil
    private var dismissedAlertIds: Set<String> = []
    private var reminderCheckTimer: Timer? = nil
    
    public var isAuthorized: Bool {
        return authStatus == .authorized
    }
    
    public enum SmartFilter: String, CaseIterable, Identifiable {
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
        
        public var color: Color {
            switch self {
            case .today: return Color(red: 0.15, green: 0.82, blue: 1.0)
            case .scheduled: return Color(red: 1.0, green: 0.35, blue: 0.35)
            case .all: return Color(red: 0.65, green: 0.50, blue: 1.0)
            case .flagged: return Color(red: 1.0, green: 0.65, blue: 0.10)
            case .completed: return Color(red: 0.20, green: 0.88, blue: 0.50)
            }
        }
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    public init() {
        checkCurrentAuthorizationStatus()
        
        // Listen for iCloud & background changes to Apple Reminders
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(eventStoreDidChange),
            name: .EKEventStoreChanged,
            object: eventStore
        )
        
        if authStatus == .authorized {
            fetchRemindersAndLists()
        }
        
        startReminderDueMonitor()
    }
    
    deinit {
        reminderCheckTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func eventStoreDidChange() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.authStatus == .authorized else { return }
            self.fetchRemindersAndLists()
        }
    }
    
    // MARK: - 1. Check & Request Permissions
    public func checkCurrentAuthorizationStatus() {
        let status = EKEventStore.authorizationStatus(for: .reminder)
        switch status {
        case .authorized:
            authStatus = .authorized
        case .denied:
            authStatus = .denied
        case .restricted:
            authStatus = .restricted
        case .notDetermined:
            authStatus = .notDetermined
        default:
            if #available(macOS 14.0, *) {
                if status == .fullAccess {
                    authStatus = .authorized
                    return
                } else if status == .writeOnly {
                    authStatus = .denied
                    return
                }
            }
            authStatus = .notDetermined
        }
    }
    
    public func requestAccess(completion: ((Bool) -> Void)? = nil) {
        if #available(macOS 14.0, *) {
            eventStore.requestFullAccessToReminders { [weak self] granted, error in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    if granted {
                        self.authStatus = .authorized
                        self.fetchRemindersAndLists()
                    } else {
                        self.authStatus = .denied
                        self.lastErrorMessage = error?.localizedDescription
                    }
                    completion?(granted)
                }
            }
        } else {
            eventStore.requestAccess(to: .reminder) { [weak self] granted, error in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    if granted {
                        self.authStatus = .authorized
                        self.fetchRemindersAndLists()
                    } else {
                        self.authStatus = .denied
                        self.lastErrorMessage = error?.localizedDescription
                    }
                    completion?(granted)
                }
            }
        }
    }
    
    public func openSystemSettingsForReminders() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Reminders") {
            NSWorkspace.shared.open(url)
        }
    }
    
    public func openAppleRemindersApp() {
        if let appUrl = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.reminders") {
            NSWorkspace.shared.openApplication(at: appUrl, configuration: NSWorkspace.OpenConfiguration())
        }
    }
    
    // MARK: - 2. Fetch Reminders and Lists
    public func fetchRemindersAndLists() {
        guard authStatus == .authorized else { return }
        isSyncing = true
        lastErrorMessage = nil
        
        let calendars = eventStore.calendars(for: .reminder)
        let predicate = eventStore.predicateForReminders(in: calendars)
        
        eventStore.fetchReminders(matching: predicate) { [weak self] rawReminders in
            guard let self = self else { return }
            
            var items: [AppleReminderItem] = []
            var listCounts: [String: Int] = [:]
            
            if let rawList = rawReminders {
                for r in rawList {
                    let id = r.calendarItemIdentifier
                    let title = r.title ?? ""
                    let notes = r.notes ?? ""
                    let urlStr = r.url?.absoluteString ?? ""
                    let isCompleted = r.isCompleted
                    
                    var dueDate: Date? = nil
                    var hasTime = false
                    if let components = r.dueDateComponents {
                        dueDate = Calendar.current.date(from: components)
                        hasTime = components.hour != nil
                    }
                    
                    let priority = r.priority
                    let listTitle = r.calendar?.title ?? "Reminders"
                    let listId = r.calendar?.calendarIdentifier ?? ""
                    
                    var listColor = Color.cyan
                    if let cg = r.calendar?.cgColor {
                        listColor = Color(nsColor: NSColor(cgColor: cg) ?? NSColor.cyan)
                    }
                    
                    var locTitle = ""
                    if let alarm = r.alarms?.first, let loc = alarm.structuredLocation {
                        locTitle = loc.title ?? ""
                    }
                    
                    // Parse hashtag chips from title and notes
                    let fullText = title + " " + notes
                    let words = fullText.components(separatedBy: .whitespacesAndNewlines)
                    let tags = words.filter { $0.hasPrefix("#") && $0.count > 1 }.map { String($0) }
                    
                    let isFlagged = priority == 1 || priority == 2 || priority == 3 || title.contains("🚩")
                    
                    if !isCompleted {
                        listCounts[listId, default: 0] += 1
                    }
                    
                    items.append(AppleReminderItem(
                        id: id,
                        title: title,
                        notes: notes,
                        url: urlStr,
                        isCompleted: isCompleted,
                        isFlagged: isFlagged,
                        dueDate: dueDate,
                        hasTime: hasTime,
                        priority: priority,
                        listTitle: listTitle,
                        listColor: listColor,
                        listId: listId,
                        locationTitle: locTitle,
                        tags: tags,
                        creationDate: r.creationDate ?? Date()
                    ))
                }
            }
            
            // Map Apple Lists
            var mappedLists: [AppleReminderList] = []
            for cal in calendars {
                var c = Color.cyan
                if let cg = cal.cgColor {
                    c = Color(nsColor: NSColor(cgColor: cg) ?? NSColor.cyan)
                }
                mappedLists.append(AppleReminderList(
                    id: cal.calendarIdentifier,
                    title: cal.title,
                    color: c,
                    count: listCounts[cal.calendarIdentifier, default: 0]
                ))
            }
            
            DispatchQueue.main.async {
                self.reminders = items
                self.lists = mappedLists
                self.isSyncing = false
                self.lastSyncTime = Date()
            }
        }
    }
    
    // MARK: - 3. Filtered Tasks Feed
    public var filteredReminders: [AppleReminderItem] {
        var list = reminders
        
        // Search Filter
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(q) ||
                $0.notes.lowercased().contains(q) ||
                $0.listTitle.lowercased().contains(q) ||
                $0.tags.contains(where: { $0.lowercased().contains(q) }) ||
                $0.locationTitle.lowercased().contains(q)
            }
        }
        
        // List Filter
        if let selList = selectedListId {
            list = list.filter { $0.listId == selList }
            if !showCompleted {
                list = list.filter { !$0.isCompleted }
            }
            return list.sorted { (a, b) -> Bool in
                if a.isCompleted != b.isCompleted {
                    return !a.isCompleted && b.isCompleted
                }
                if let aDue = a.dueDate, let bDue = b.dueDate {
                    return aDue < bDue
                }
                return a.creationDate > b.creationDate
            }
        }
        
        // Smart Filter
        let cal = Calendar.current
        let today = Date()
        
        switch selectedFilter {
        case .today:
            list = list.filter { item in
                if !showCompleted && item.isCompleted { return false }
                guard let due = item.dueDate else { return false }
                return cal.isDateInToday(due) || due < today
            }
        case .scheduled:
            list = list.filter { item in
                if !showCompleted && item.isCompleted { return false }
                return item.dueDate != nil
            }
        case .all:
            if !showCompleted {
                list = list.filter { !$0.isCompleted }
            }
        case .flagged:
            list = list.filter { item in
                if !showCompleted && item.isCompleted { return false }
                return item.isFlagged
            }
        case .completed:
            list = list.filter { $0.isCompleted }
        }
        
        return list.sorted { (a, b) -> Bool in
            if a.isCompleted != b.isCompleted {
                return !a.isCompleted && b.isCompleted
            }
            if a.isFlagged != b.isFlagged {
                return a.isFlagged && !b.isFlagged
            }
            if let aDue = a.dueDate, let bDue = b.dueDate {
                return aDue < bDue
            }
            if a.dueDate != nil && b.dueDate == nil {
                return true
            }
            if a.dueDate == nil && b.dueDate != nil {
                return false
            }
            return a.creationDate > b.creationDate
        }
    }
    
    public func countForFilter(_ filter: SmartFilter) -> Int {
        let cal = Calendar.current
        let today = Date()
        
        switch filter {
        case .today:
            return reminders.filter { item in
                guard !item.isCompleted, let due = item.dueDate else { return false }
                return cal.isDateInToday(due) || due < today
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
    
    // MARK: - 4. Add Reminder
    public func addReminder(
        title: String,
        notes: String = "",
        url: String = "",
        dueDate: Date? = nil,
        hasTime: Bool = false,
        isFlagged: Bool = false,
        priority: Int = 0,
        listId: String? = nil,
        locationTitle: String = ""
    ) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard authStatus == .authorized else { return }
        
        let newReminder = EKReminder(eventStore: eventStore)
        newReminder.title = trimmed
        newReminder.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let validUrl = URL(string: url) {
            newReminder.url = validUrl
        }
        
        // Target calendar
        if let listId = listId, let targetCal = eventStore.calendars(for: .reminder).first(where: { $0.calendarIdentifier == listId }) {
            newReminder.calendar = targetCal
        } else if let selectedList = selectedListId, let targetCal = eventStore.calendars(for: .reminder).first(where: { $0.calendarIdentifier == selectedList }) {
            newReminder.calendar = targetCal
        } else {
            newReminder.calendar = eventStore.defaultCalendarForNewReminders() ?? eventStore.calendars(for: .reminder).first
        }
        
        if let dueDate = dueDate {
            if hasTime {
                newReminder.dueDateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate)
            } else {
                newReminder.dueDateComponents = Calendar.current.dateComponents([.year, .month, .day], from: dueDate)
            }
            newReminder.addAlarm(EKAlarm(absoluteDate: dueDate))
        }
        
        if !locationTitle.isEmpty {
            let structuredLoc = EKStructuredLocation(title: locationTitle)
            let locAlarm = EKAlarm()
            locAlarm.structuredLocation = structuredLoc
            locAlarm.proximity = .enter
            newReminder.addAlarm(locAlarm)
        }
        
        if isFlagged {
            newReminder.priority = 1
        } else {
            newReminder.priority = priority
        }
        
        do {
            try eventStore.save(newReminder, commit: true)
            fetchRemindersAndLists()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }
    
    // MARK: - 5. Update Full Reminder Properties
    public func updateReminder(
        id: String,
        title: String,
        notes: String,
        url: String = "",
        dueDate: Date? = nil,
        hasTime: Bool = false,
        priority: Int = 0,
        isFlagged: Bool = false,
        listId: String? = nil,
        locationTitle: String = ""
    ) {
        guard authStatus == .authorized else { return }
        
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        if let ekReminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder {
            ekReminder.title = trimmedTitle
            ekReminder.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let validUrl = URL(string: url) {
                ekReminder.url = validUrl
            } else {
                ekReminder.url = nil
            }
            
            if let dueDate = dueDate {
                if hasTime {
                    ekReminder.dueDateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate)
                } else {
                    ekReminder.dueDateComponents = Calendar.current.dateComponents([.year, .month, .day], from: dueDate)
                }
                
                // Clear old alarms and set new alarm
                ekReminder.alarms?.forEach { ekReminder.removeAlarm($0) }
                ekReminder.addAlarm(EKAlarm(absoluteDate: dueDate))
            } else {
                ekReminder.dueDateComponents = nil
                ekReminder.alarms?.forEach { ekReminder.removeAlarm($0) }
            }
            
            if !locationTitle.isEmpty {
                let structuredLoc = EKStructuredLocation(title: locationTitle)
                let locAlarm = EKAlarm()
                locAlarm.structuredLocation = structuredLoc
                locAlarm.proximity = .enter
                ekReminder.addAlarm(locAlarm)
            }
            
            if isFlagged {
                ekReminder.priority = 1
            } else {
                ekReminder.priority = priority
            }
            
            if let listId = listId, let newCal = eventStore.calendars(for: .reminder).first(where: { $0.calendarIdentifier == listId }) {
                ekReminder.calendar = newCal
            }
            
            do {
                try eventStore.save(ekReminder, commit: true)
                fetchRemindersAndLists()
            } catch {
                lastErrorMessage = error.localizedDescription
            }
        }
    }
    
    // MARK: - 6. Toggle Completion (Guaranteed Main-Queue Thread Safety)
    public func toggleCompletion(id: String) {
        guard authStatus == .authorized else { return }
        guard let idx = reminders.firstIndex(where: { $0.id == id }) else { return }
        
        let targetState = !reminders[idx].isCompleted
        reminders[idx].isCompleted = targetState
        
        let listId = reminders[idx].listId
        if let lIdx = lists.firstIndex(where: { $0.id == listId }) {
            lists[lIdx].count += targetState ? -1 : 1
            if lists[lIdx].count < 0 { lists[lIdx].count = 0 }
        }
        
        if let ekReminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder {
            ekReminder.isCompleted = targetState
            ekReminder.completionDate = targetState ? Date() : nil
            do {
                try eventStore.save(ekReminder, commit: true)
            } catch {
                lastErrorMessage = error.localizedDescription
                // Revert on failure
                if let rIdx = reminders.firstIndex(where: { $0.id == id }) {
                    reminders[rIdx].isCompleted = !targetState
                }
            }
        }
    }
    
    // MARK: - 7. Toggle Flag
    public func toggleFlag(id: String) {
        guard authStatus == .authorized else { return }
        guard let idx = reminders.firstIndex(where: { $0.id == id }) else { return }
        
        let targetFlag = !reminders[idx].isFlagged
        reminders[idx].isFlagged = targetFlag
        let newPriority = targetFlag ? 1 : 0
        reminders[idx].priority = newPriority
        
        if let ekReminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder {
            ekReminder.priority = newPriority
            do {
                try eventStore.save(ekReminder, commit: true)
            } catch {
                lastErrorMessage = error.localizedDescription
            }
        }
    }
    
    // MARK: - 8. Delete Reminder
    public func deleteReminder(id: String) {
        guard authStatus == .authorized else { return }
        
        reminders.removeAll(where: { $0.id == id })
        
        if let ekReminder = eventStore.calendarItem(withIdentifier: id) as? EKReminder {
            do {
                try eventStore.remove(ekReminder, commit: true)
                fetchRemindersAndLists()
            } catch {
                lastErrorMessage = error.localizedDescription
            }
        }
    }
    
    // MARK: - 9. Due Reminders Monitor & HUD Alert
    public func startReminderDueMonitor() {
        reminderCheckTimer?.invalidate()
        reminderCheckTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkDueReminders()
        }
    }
    
    public func checkDueReminders() {
        guard authStatus == .authorized else { return }
        guard activeReminderAlert == nil else { return }
        
        let now = Date()
        for rem in reminders where !rem.isCompleted && rem.dueDate != nil {
            guard let due = rem.dueDate else { continue }
            if !dismissedAlertIds.contains(rem.id) {
                let diff = due.timeIntervalSince(now)
                // Due within 60 seconds from now, or past due within the last 45 minutes
                if diff <= 60 && diff >= -2700 {
                    DispatchQueue.main.async { [weak self] in
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            self?.activeReminderAlert = rem
                        }
                    }
                    break
                }
            }
        }
    }
    
    public func completeActiveAlert() {
        guard let alert = activeReminderAlert else { return }
        toggleCompletion(id: alert.id)
        withAnimation(.easeOut(duration: 0.2)) {
            activeReminderAlert = nil
        }
    }
    
    public func dismissActiveAlert() {
        guard let alert = activeReminderAlert else { return }
        dismissedAlertIds.insert(alert.id)
        withAnimation(.easeOut(duration: 0.2)) {
            activeReminderAlert = nil
        }
    }
    
    // MARK: - 10. Submit Draft Reminder
    public func submitDraftReminder() {
        let trimmed = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        var finalDueDate: Date? = nil
        if draftHasDate {
            let cal = Calendar.current
            var dateComponents = cal.dateComponents([.year, .month, .day], from: draftDueDate)
            if draftHasTime {
                let timeComponents = cal.dateComponents([.hour, .minute], from: draftDueTime)
                dateComponents.hour = timeComponents.hour
                dateComponents.minute = timeComponents.minute
            } else {
                dateComponents.hour = 9
                dateComponents.minute = 0
            }
            finalDueDate = cal.date(from: dateComponents)
        }
        
        addReminder(
            title: trimmed,
            notes: "",
            url: "",
            dueDate: finalDueDate,
            hasTime: draftHasTime,
            isFlagged: draftFlagged,
            priority: draftPriority,
            listId: draftListId ?? selectedListId
        )
        
        // Reset draft
        draftTitle = ""
        draftHasDate = false
        draftHasTime = false
        draftPriority = 0
        draftFlagged = false
    }
}
