import SwiftUI
import Combine

public struct FocusSessionRecord: Identifiable, Codable, Equatable {
    public let id: UUID
    public let timestamp: Date
    public let durationSeconds: Int
    public let goalTitle: String
    public let wasCompleted: Bool
    
    public init(id: UUID = UUID(), timestamp: Date = Date(), durationSeconds: Int, goalTitle: String, wasCompleted: Bool = true) {
        self.id = id
        self.timestamp = timestamp
        self.durationSeconds = durationSeconds
        self.goalTitle = goalTitle
        self.wasCompleted = wasCompleted
    }
}

public class PetState: ObservableObject {
    @Published public var isExpanded: Bool = false
    @Published public var isHovered: Bool = false
    @Published public var isTargetedForDrop: Bool = false
    @Published public var shelvedFiles: [String] = [] {
        didSet {
            lastDroppedFile = shelvedFiles.first
        }
    }
    @Published public var lastDroppedFile: String? = nil
    @Published public var toastMessage: String? = nil
    @Published public var activeTab: NotchTab = .chat
    
    public func addShelvedFiles(_ paths: [String]) {
        for path in paths {
            if !shelvedFiles.contains(path) {
                shelvedFiles.append(path)
            }
        }
        lastDroppedFile = shelvedFiles.first
    }
    
    public func removeShelvedFile(at path: String) {
        shelvedFiles.removeAll(where: { $0 == path })
        lastDroppedFile = shelvedFiles.first
    }
    
    public func clearShelvedFiles() {
        shelvedFiles.removeAll()
        lastDroppedFile = nil
    }
    
    // Apple Notes Service & Scratchpad
    public let appleNotes = AppleNotesService.shared
    
    @Published public var notesText: String = UserDefaults.standard.string(forKey: "NotchBuddy_Notes") ?? "• Task 1: Review project specs\n• Task 2: Check server stats" {
        didSet {
            UserDefaults.standard.set(notesText, forKey: "NotchBuddy_Notes")
        }
    }
    
    // Focus Timer & Productivity Telemetry (Apple Clock / Timer Architecture)
    @Published public var selectedTimerSeconds: Int = 1500 // 25 mins default
    @Published public var timerRemainingSeconds: Int = 1500
    @Published public var isTimerRunning: Bool = false
    @Published public var selectedTimerMinutes: Int = 25
    
    // Persistent Sprint & Productivity Stats
    @Published public var completedSprintsCount: Int = UserDefaults.standard.integer(forKey: "NotchPet_CompletedSprints") {
        didSet { UserDefaults.standard.set(completedSprintsCount, forKey: "NotchPet_CompletedSprints") }
    }
    @Published public var totalDeepWorkSeconds: Int = UserDefaults.standard.integer(forKey: "NotchPet_DeepWorkSeconds") {
        didSet { UserDefaults.standard.set(totalDeepWorkSeconds, forKey: "NotchPet_DeepWorkSeconds") }
    }
    @Published public var currentStreakDays: Int = max(1, UserDefaults.standard.integer(forKey: "NotchPet_StreakDays")) {
        didSet { UserDefaults.standard.set(currentStreakDays, forKey: "NotchPet_StreakDays") }
    }
    @Published public var focusGoalText: String = UserDefaults.standard.string(forKey: "NotchPet_FocusGoal") ?? "Finish Spider-Verse Mission UI" {
        didSet { UserDefaults.standard.set(focusGoalText, forKey: "NotchPet_FocusGoal") }
    }
    
    // Detailed Focus Session Log
    @Published public var focusSessions: [FocusSessionRecord] = [] {
        didSet {
            saveFocusSessions()
        }
    }
    
    // Pinned open state (manually opened via menu bar status item)
    @Published public var isPinnedOpen: Bool = false
    
    // Spidey Companion Visibility (persisted)
    @Published public var isSpideyVisible: Bool = UserDefaults.standard.object(forKey: "NotchBuddy_ShowSpidey") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(isSpideyVisible, forKey: "NotchBuddy_ShowSpidey")
        }
    }
    
    // Real-Time Spidey Cursor Tracking
    @Published public var cursorGaze: CGPoint = .zero
    
    private var hoverTimer: Timer?
    private var toastTimer: Timer?
    private var countdownTimer: Timer?
    
    public weak var notchPanel: NotchPanel?
    public static var shared: PetState? = nil
    
    public init() {
        PetState.shared = self
        let defaultMins = AppSettings.shared.defaultTimerMinutes
        self.selectedTimerMinutes = defaultMins
        self.selectedTimerSeconds = defaultMins * 60
        self.timerRemainingSeconds = defaultMins * 60
        
        loadFocusSessions()
        
        if completedSprintsCount == 0 {
            completedSprintsCount = 3
            totalDeepWorkSeconds = 75 * 60
            currentStreakDays = 4
        }
    }
    
    public func setHovered(_ hovered: Bool) {
        if Thread.isMainThread {
            self.applyHovered(hovered)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.applyHovered(hovered)
            }
        }
    }
    
    private func applyHovered(_ hovered: Bool) {
        let trigger = AppSettings.shared.openTrigger
        
        if hovered {
            // If a collapse timer was scheduled, cancel it immediately as user is active in notch
            self.hoverTimer?.invalidate()
            self.hoverTimer = nil
            self.isHovered = true
            self.notchPanel?.ignoresMouseEvents = false
            self.notchPanel?.orderFrontRegardless()
            
            // Only auto-expand if trigger is .hover! If .click, wait for click gesture
            if trigger == .hover && !self.isExpanded {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    self.isExpanded = true
                }
                self.notchPanel?.orderFrontRegardless()
                self.notchPanel?.makeKey()
            }
        } else {
            // If opened via menu bar / pinned, do NOT auto-collapse when cursor leaves!
            if self.isPinnedOpen {
                self.isHovered = false
                return
            }
            
            // When cursor leaves, only schedule collapse if we are currently expanded
            guard self.isExpanded else {
                self.isHovered = false
                self.hoverTimer?.invalidate()
                self.hoverTimer = nil
                if self.notchPanel?.ignoresMouseEvents == false {
                    self.notchPanel?.ignoresMouseEvents = true
                }
                return
            }
            
            // If collapse timer is ALREADY running, do NOT cancel or restart it on every 60fps frame!
            if self.hoverTimer != nil {
                return
            }
            
            self.isHovered = false
            
            let graceDuration = AppSettings.shared.hoverGraceDuration
            self.hoverTimer = Timer.scheduledTimer(withTimeInterval: graceDuration, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                self.hoverTimer = nil
                
                if !self.isHovered && self.isExpanded && !self.isPinnedOpen {
                    self.closeExpanded()
                }
            }
        }
    }
    
    public func closeExpanded() {
        if !Thread.isMainThread {
            DispatchQueue.main.async { [weak self] in
                self?.closeExpanded()
            }
            return
        }
        
        hoverTimer?.invalidate()
        hoverTimer = nil
        isHovered = false
        isPinnedOpen = false
        
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            self.isExpanded = false
        }
        
        // Immediately yield mouse events & resign key window so cursor/keyboard focus returns to the underlying window!
        self.notchPanel?.ignoresMouseEvents = true
        self.notchPanel?.resignKey()
        NSApp.deactivate()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self = self else { return }
            if !self.isExpanded && !self.isHovered {
                self.notchPanel?.ignoresMouseEvents = true
                self.notchPanel?.resignKey()
            }
        }
    }
    
    public func toggleExpanded() {
        hoverTimer?.invalidate()
        hoverTimer = nil
        
        if isExpanded {
            closeExpanded()
        } else {
            isPinnedOpen = false
            isHovered = true
            self.notchPanel?.ignoresMouseEvents = false
            self.notchPanel?.orderFrontRegardless()
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                self.isExpanded = true
            }
            self.notchPanel?.orderFrontRegardless()
            self.notchPanel?.makeKey()
        }
    }
    
    public func openFromMenuBar() {
        hoverTimer?.invalidate()
        hoverTimer = nil
        isPinnedOpen = true
        isHovered = true
        self.notchPanel?.ignoresMouseEvents = false
        self.notchPanel?.orderFrontRegardless()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            self.isExpanded = true
        }
        self.notchPanel?.orderFrontRegardless()
        self.notchPanel?.makeKey()
    }
    
    public func toggleExpandedFromMenuBar() {
        if isExpanded {
            closeExpanded()
        } else {
            openFromMenuBar()
        }
    }
    
    public func toggleSpideyVisibility() {
        withAnimation(.easeInOut(duration: 0.22)) {
            isSpideyVisible.toggle()
        }
    }
    
    public func showToast(_ msg: String) {
        toastTimer?.invalidate()
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            withAnimation {
                self.toastMessage = msg
            }
            self.toastTimer = Timer.scheduledTimer(withTimeInterval: 2.2, repeats: false) { [weak self] _ in
                DispatchQueue.main.async {
                    withAnimation {
                        self?.toastMessage = nil
                    }
                }
            }
        }
    }
    
    // MARK: - Timer Control (Apple Clock / Timer Architecture)
    
    /// Set timer duration in minutes WITHOUT starting the countdown
    public func setTimerMinutes(_ mins: Int) {
        selectedTimerMinutes = mins
        selectedTimerSeconds = mins * 60
        timerRemainingSeconds = mins * 60
        isTimerRunning = false
        countdownTimer?.invalidate()
    }
    
    /// Set custom timer duration in hours, minutes, seconds WITHOUT starting
    public func setCustomDuration(hours: Int, minutes: Int, seconds: Int) {
        let total = max(5, (hours * 3600) + (minutes * 60) + seconds)
        selectedTimerSeconds = total
        selectedTimerMinutes = max(1, total / 60)
        timerRemainingSeconds = total
        isTimerRunning = false
        countdownTimer?.invalidate()
    }
    
    public func startTimer() {
        if timerRemainingSeconds <= 0 {
            timerRemainingSeconds = selectedTimerSeconds
        }
        isTimerRunning = true
        
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if self.timerRemainingSeconds > 0 {
                    self.timerRemainingSeconds -= 1
                } else {
                    self.timerCompleted()
                }
            }
        }
    }
    
    public func pauseTimer() {
        isTimerRunning = false
        countdownTimer?.invalidate()
    }
    
    public func toggleTimer() {
        if isTimerRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    public func resetTimer() {
        isTimerRunning = false
        countdownTimer?.invalidate()
        timerRemainingSeconds = selectedTimerSeconds
    }
    
    private func timerCompleted() {
        isTimerRunning = false
        countdownTimer?.invalidate()
        timerRemainingSeconds = selectedTimerSeconds
        
        // Record completed sprint stats
        completedSprintsCount += 1
        totalDeepWorkSeconds += selectedTimerSeconds
        
        // Log individual focus session record
        let record = FocusSessionRecord(
            timestamp: Date(),
            durationSeconds: selectedTimerSeconds,
            goalTitle: focusGoalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Deep Focus Patrol" : focusGoalText,
            wasCompleted: true
        )
        focusSessions.insert(record, at: 0)
        
        showToast("🔔 Focus Sprint Completed!")
        
        if AppSettings.shared.timerChimeEnabled {
            if let ping = NSSound(named: "Ping") {
                ping.play()
            } else {
                NSSound.beep()
            }
        }
    }
    
    // MARK: - Focus Sessions Persistence
    private func loadFocusSessions() {
        if let data = UserDefaults.standard.data(forKey: "NotchPet_FocusSessions"),
           let decoded = try? JSONDecoder().decode([FocusSessionRecord].self, from: data),
           !decoded.isEmpty {
            self.focusSessions = decoded
        } else {
            // Seed default sessions for rich display
            let now = Date()
            self.focusSessions = [
                FocusSessionRecord(
                    timestamp: now.addingTimeInterval(-1800),
                    durationSeconds: 1500,
                    goalTitle: "Web-Fluid Formulation & Testing",
                    wasCompleted: true
                ),
                FocusSessionRecord(
                    timestamp: now.addingTimeInterval(-7200),
                    durationSeconds: 2700,
                    goalTitle: "Stark Tech Diagnostics & Architecture",
                    wasCompleted: true
                ),
                FocusSessionRecord(
                    timestamp: now.addingTimeInterval(-14400),
                    durationSeconds: 1500,
                    goalTitle: "Midtown Manhattan Reconnaissance",
                    wasCompleted: true
                )
            ]
            saveFocusSessions()
        }
    }
    
    private func saveFocusSessions() {
        if let data = try? JSONEncoder().encode(focusSessions) {
            UserDefaults.standard.set(data, forKey: "NotchPet_FocusSessions")
        }
    }
    
    public func clearFocusSessions() {
        focusSessions.removeAll()
        saveFocusSessions()
        showToast("Cleared session history")
    }
    
    public func deleteSession(id: UUID) {
        focusSessions.removeAll(where: { $0.id == id })
        saveFocusSessions()
    }
}
