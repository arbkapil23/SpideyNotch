import Foundation
import Combine

public struct SpideyMissionItem: Identifiable, Codable, Equatable {
    public let id: UUID
    public var title: String
    public var isCompleted: Bool
    public let dateKey: String // "YYYY-MM-DD"
    
    public init(id: UUID = UUID(), title: String, isCompleted: Bool = false, dateKey: String) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.dateKey = dateKey
    }
}

public class CalendarTaskManager: ObservableObject {
    public static let shared = CalendarTaskManager()
    
    @Published public var missions: [SpideyMissionItem] = []
    
    private let storageKey = "SpideyNotch_Missions_V1"
    
    public init() {
        loadMissions()
        if missions.isEmpty {
            seedDefaultMissions()
        }
    }
    
    public func keyForDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    public func missionsForDate(_ date: Date) -> [SpideyMissionItem] {
        let key = keyForDate(date)
        return missions.filter { $0.dateKey == key }
    }
    
    public func hasMissionsOnDate(_ date: Date) -> Bool {
        let key = keyForDate(date)
        return missions.contains { $0.dateKey == key }
    }
    
    public func missionStatus(for date: Date) -> (hasCompleted: Bool, hasPending: Bool) {
        let key = keyForDate(date)
        var hasCompleted = false
        var hasPending = false
        for m in missions where m.dateKey == key {
            if m.isCompleted {
                hasCompleted = true
            } else {
                hasPending = true
            }
        }
        return (hasCompleted, hasPending)
    }
    
    public func hasMissionsForDate(_ date: Date) -> Bool {
        return hasMissionsOnDate(date)
    }
    
    public func addMission(title: String, for date: Date) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let key = keyForDate(date)
        let item = SpideyMissionItem(title: trimmed, dateKey: key)
        missions.append(item)
        saveMissions()
    }
    
    public func toggleMission(id: UUID) {
        if let idx = missions.firstIndex(where: { $0.id == id }) {
            missions[idx].isCompleted.toggle()
            saveMissions()
        }
    }
    
    public func deleteMission(id: UUID) {
        missions.removeAll { $0.id == id }
        saveMissions()
    }
    
    private func saveMissions() {
        if let data = try? JSONEncoder().encode(missions) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadMissions() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let items = try? JSONDecoder().decode([SpideyMissionItem].self, from: data) {
            self.missions = items
        }
    }
    
    private func seedDefaultMissions() {
        let today = Date()
        let todayKey = keyForDate(today)
        
        let cal = Calendar.current
        let day5 = cal.date(byAdding: .day, value: -2, to: today) ?? today
        let day8 = cal.date(byAdding: .day, value: 3, to: today) ?? today
        let day12 = cal.date(byAdding: .day, value: 6, to: today) ?? today
        let day16 = cal.date(byAdding: .day, value: 10, to: today) ?? today
        
        missions = [
            SpideyMissionItem(title: "Patrol neighborhood & calibrate suit sensors", isCompleted: true, dateKey: todayKey),
            SpideyMissionItem(title: "Verify Spidey-sense radar beacon sync", isCompleted: false, dateKey: todayKey),
            SpideyMissionItem(title: "Lab check with Dr. Connors", isCompleted: true, dateKey: keyForDate(day5)),
            SpideyMissionItem(title: "Daily Bugle photo assignment", isCompleted: false, dateKey: keyForDate(day8)),
            SpideyMissionItem(title: "Stark suit web shooter firmware update", isCompleted: false, dateKey: keyForDate(day12)),
            SpideyMissionItem(title: "Oscorp perimeter reconnaissance", isCompleted: false, dateKey: keyForDate(day16))
        ]
        saveMissions()
    }
}
