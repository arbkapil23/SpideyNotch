import Foundation
import AppKit

public struct SpideyActionResult {
    public let didExecute: Bool
    public let actionType: ActionType
    public let message: String
    
    public enum ActionType {
        case none
        case reminder
        case patrolLog
        case timer
        case launchApp
        case systemControl
        case webSearch
    }
}

public class SpideyActionDispatcher {
    public static let shared = SpideyActionDispatcher()
    
    private init() {}
    
    public func evaluateAndExecute(prompt: String, petState: PetState?) -> SpideyActionResult {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        
        // 1. Reminders
        // 1. Reminders
        if lower == "remind me" || lower == "set reminder" || lower == "add reminder" || lower == "create reminder" || lower == "new reminder" {
            return SpideyActionResult(
                didExecute: true,
                actionType: .reminder,
                message: "📝 **Suit Reminders**: What would you like to be reminded about? You can tell me:\n• **Task**: e.g., *Check web-shooters*, *Inspect Stark tech*\n• **When**: e.g., *Tomorrow*, *Tonight*, *At 5 PM*\n• **Priority**: *Urgent* or *Normal*"
            )
        }
        
        if lower.hasPrefix("remind me to ") || lower.hasPrefix("add reminder ") || lower.hasPrefix("set reminder ") || lower.hasPrefix("create reminder ") {
            return handleReminder(raw: trimmed)
        }
        
        // 2. Patrol Log / Calendar Mission Queries & Logging
        let isPatrolQuery = lower == "patrol log" || lower == "patrol logs" || lower == "show patrol log" || lower == "show patrol logs" || lower == "what is my patrol log" || lower == "what are my patrol logs" || lower == "patrol status" || lower.contains("patrol mission") || lower == "missions today" || lower == "today's patrol"
        if isPatrolQuery {
            return handlePatrolQuery()
        }
        
        if lower.hasPrefix("log patrol") || lower.hasPrefix("add patrol log") || lower.hasPrefix("log incident") || lower.hasPrefix("add mission") || lower.hasPrefix("patrol log:") {
            return handlePatrolLog(raw: trimmed, petState: petState)
        }
        
        // 3. Focus Timer
        if lower.contains("start timer") || lower.contains("set timer") || lower.contains("focus sprint") || lower.contains("pause timer") || lower.contains("stop timer") {
            return handleTimer(raw: lower, petState: petState)
        }
        
        // 4. Open / Launch Applications Outside Notch
        if lower.hasPrefix("open ") || lower.hasPrefix("launch ") {
            return handleAppLaunch(raw: trimmed)
        }
        
        // 5. System Controls (Volume, Mute, Screenshot)
        if lower.contains("volume up") || lower.contains("volume down") || lower == "mute" || lower == "unmute" || lower.contains("screenshot") || lower.contains("capture screen") {
            return handleSystemControl(raw: lower)
        }
        
        // 6. Web Search Outside Notch
        if lower.hasPrefix("search google for ") || lower.hasPrefix("search web for ") || lower.hasPrefix("google ") {
            return handleWebSearch(raw: trimmed)
        }
        
        return SpideyActionResult(didExecute: false, actionType: .none, message: "")
    }
    
    // MARK: - Handlers
    
    private func handleReminder(raw: String) -> SpideyActionResult {
        var clean = raw
        let prefixes = ["remind me to ", "Remind me to ", "add reminder ", "Add reminder ", "set reminder ", "Set reminder ", "create reminder ", "Create reminder "]
        for p in prefixes {
            if clean.hasPrefix(p) {
                clean = String(clean.dropFirst(p.count))
                break
            }
        }
        
        clean = clean.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else {
            return SpideyActionResult(didExecute: false, actionType: .reminder, message: "Please specify a task to remind.")
        }
        
        // Parse simple relative time if present
        var dueDate: Date? = nil
        var priority: ReminderPriority = .none
        var category: ReminderListCategory = .patrol
        
        let lowerClean = clean.lowercased()
        if lowerClean.contains("tomorrow") {
            dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())
        } else if lowerClean.contains("tonight") {
            var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            comps.hour = 20
            dueDate = Calendar.current.date(from: comps)
        } else if lowerClean.contains("today") {
            dueDate = Date()
        }
        
        if lowerClean.contains("urgent") || lowerClean.contains("important") || lowerClean.contains("asap") {
            priority = .high
        }
        if lowerClean.contains("bugle") || lowerClean.contains("photo") {
            category = .bugle
        } else if lowerClean.contains("lab") || lowerClean.contains("code") || lowerClean.contains("tech") {
            category = .lab
        }
        
        if AppleRemindersService.shared.isAuthorized {
            AppleRemindersService.shared.addReminder(
                title: clean,
                notes: "Created via Spidey Notch on \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))",
                dueDate: dueDate,
                isFlagged: priority == .high
            )
        }
        
        WebRemindersManager.shared.addReminder(
            title: clean,
            notes: "Created via Suit AI on \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))",
            dueDate: dueDate,
            priority: priority,
            category: category,
            isFlagged: priority == .high
        )
        
        let dateDesc = dueDate != nil ? " scheduled for \(DateFormatter.localizedString(from: dueDate!, dateStyle: .short, timeStyle: .none))" : ""
        let syncedDesc = AppleRemindersService.shared.isAuthorized ? " (synced to Apple Reminders)" : ""
        let msg = "✅ **Reminder Created**: \"\(clean)\"\(dateDesc)\(syncedDesc)."
        return SpideyActionResult(didExecute: true, actionType: .reminder, message: msg)
    }
    
    private func handlePatrolQuery() -> SpideyActionResult {
        let today = Date()
        let missions = CalendarTaskManager.shared.missionsForDate(today)
        let dateStr = DateFormatter.localizedString(from: today, dateStyle: .medium, timeStyle: .none)
        
        if missions.isEmpty {
            return SpideyActionResult(
                didExecute: true,
                actionType: .patrolLog,
                message: "🕷️ **Multiverse Patrol Status (\(dateStr))**:\nNo active patrol missions logged for today yet. All city sectors are currently clear! 🏙️\n\nTo log an incident or mission, type: `Log patrol: [incident details]`."
            )
        }
        
        let completed = missions.filter { $0.isCompleted }.count
        let pending = missions.count - completed
        
        var lines: [String] = []
        lines.append("🕷️ **Live Multiverse Patrol Logs (\(dateStr))**:")
        for (idx, m) in missions.enumerated() {
            let badge = m.isCompleted ? "✅ [CLEARED]" : "⏳ [PENDING]"
            lines.append("\(idx + 1). \(badge) **\(m.title)**")
        }
        lines.append("")
        lines.append("📊 **Status**: \(missions.count) total missions • \(completed) cleared • \(pending) pending")
        lines.append("To log a new incident, say: `Log patrol: [details]`.")
        
        return SpideyActionResult(didExecute: true, actionType: .patrolLog, message: lines.joined(separator: "\n"))
    }
    
    private func handlePatrolLog(raw: String, petState: PetState?) -> SpideyActionResult {
        var clean = raw
        let prefixes = [
            "log patrol: ", "Log patrol: ", "log patrol ", "Log patrol ",
            "add patrol log: ", "Add patrol log: ", "add patrol log ", "Add patrol log ",
            "log incident: ", "Log incident: ", "log incident ", "Log incident ",
            "add mission: ", "Add mission: ", "add mission ", "Add mission ",
            "patrol log: ", "Patrol log: ", "patrol log ", "Patrol log "
        ]
        for p in prefixes {
            if clean.hasPrefix(p) {
                clean = String(clean.dropFirst(p.count))
                break
            }
        }
        
        clean = clean.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else {
            return SpideyActionResult(
                didExecute: true,
                actionType: .patrolLog,
                message: "🕷️ **Patrol Logging**: What incident or patrol mission would you like to log for today, Peter? Specify the sector or activity (e.g., *'Log patrol: Queens perimeter clean'*)."
            )
        }
        
        let today = Date()
        CalendarTaskManager.shared.addMission(title: clean, for: today)
        petState?.showToast("Patrol Log Recorded")
        
        let dateStr = DateFormatter.localizedString(from: today, dateStyle: .medium, timeStyle: .none)
        let totalCount = CalendarTaskManager.shared.missionsForDate(today).count
        let msg = "🕷️ **Multiverse Patrol Logged**: \"\(clean)\" has been recorded in your Multiverse Calendar for \(dateStr).\n*(Today's active mission roster: \(totalCount) total)*"
        return SpideyActionResult(didExecute: true, actionType: .patrolLog, message: msg)
    }
    
    private func handleTimer(raw: String, petState: PetState?) -> SpideyActionResult {
        if raw.contains("pause") || raw.contains("stop") {
            if petState?.isTimerRunning == true {
                petState?.toggleTimer()
                return SpideyActionResult(didExecute: true, actionType: .timer, message: "⏸️ Focus Sprint Timer has been paused.")
            }
            return SpideyActionResult(didExecute: true, actionType: .timer, message: "Timer is not currently running.")
        }
        
        // Extract minutes if present, e.g. "25 mins", "15 minutes", "45"
        var minutes = 25
        let words = raw.components(separatedBy: CharacterSet.whitespacesAndNewlines)
        for (_, w) in words.enumerated() {
            if let num = Int(w.filter({ $0.isNumber })), num > 0 && num <= 180 {
                minutes = num
                break
            }
        }
        
        petState?.selectedTimerMinutes = minutes
        petState?.startTimer()
        petState?.showToast("Timer: \(minutes)m started")
        return SpideyActionResult(didExecute: true, actionType: .timer, message: "⏱️ **Focus Sprint Started**: \(minutes)-minute timer initiated. Karen will monitor your focus telemetry.")
    }
    
    private func handleAppLaunch(raw: String) -> SpideyActionResult {
        var appName = raw
        let prefixes = ["open ", "Open ", "launch ", "Launch "]
        for p in prefixes {
            if appName.hasPrefix(p) {
                appName = String(appName.dropFirst(p.count))
                break
            }
        }
        appName = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Known app bundles / mappings
        let commonApps: [String: String] = [
            "safari": "com.apple.Safari",
            "terminal": "com.apple.Terminal",
            "finder": "com.apple.finder",
            "notes": "com.apple.Notes",
            "music": "com.apple.Music",
            "mail": "com.apple.mail",
            "calendar": "com.apple.iCal",
            "messages": "com.apple.MobileSMS",
            "settings": "com.apple.systempreferences",
            "system settings": "com.apple.systempreferences",
            "preview": "com.apple.Preview",
            "calculator": "com.apple.calculator",
            "maps": "com.apple.Maps",
            "xcode": "com.apple.dt.Xcode"
        ]
        
        let lowerName = appName.lowercased()
        if let bundleID = commonApps[lowerName] {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                return SpideyActionResult(didExecute: true, actionType: .launchApp, message: "🚀 **App Launched**: Opening \(appName.capitalized) on macOS.")
            }
        }
        
        // Fallback to searching by app name
        if let appURL = NSWorkspace.shared.urlForApplication(toOpen: URL(fileURLWithPath: "/Applications/\(appName).app")) ??
           NSWorkspace.shared.urlForApplication(toOpen: URL(fileURLWithPath: "/System/Applications/\(appName).app")) {
            NSWorkspace.shared.openApplication(at: appURL, configuration: NSWorkspace.OpenConfiguration())
            return SpideyActionResult(didExecute: true, actionType: .launchApp, message: "🚀 **App Launched**: Opening \(appName.capitalized).")
        }
        
        // Try shell open
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        proc.arguments = ["-a", appName]
        try? proc.run()
        
        return SpideyActionResult(didExecute: true, actionType: .launchApp, message: "🚀 Dispatched launch signal for **\(appName.capitalized)**.")
    }
    
    private func handleSystemControl(raw: String) -> SpideyActionResult {
        if raw.contains("volume up") {
            let script = "set volume output volume (output volume of (get volume settings) + 10)"
            runAppleScript(script)
            return SpideyActionResult(didExecute: true, actionType: .systemControl, message: "🔊 System volume increased (+10%).")
        }
        if raw.contains("volume down") {
            let script = "set volume output volume (output volume of (get volume settings) - 10)"
            runAppleScript(script)
            return SpideyActionResult(didExecute: true, actionType: .systemControl, message: "🔉 System volume decreased (-10%).")
        }
        if raw == "mute" {
            let script = "set volume output muted true"
            runAppleScript(script)
            return SpideyActionResult(didExecute: true, actionType: .systemControl, message: "🔇 System audio muted.")
        }
        if raw == "unmute" {
            let script = "set volume output muted false"
            runAppleScript(script)
            return SpideyActionResult(didExecute: true, actionType: .systemControl, message: "🔊 System audio unmuted.")
        }
        if raw.contains("screenshot") || raw.contains("capture screen") {
            let home = FileManager.default.homeDirectoryForCurrentUser
            let dest = home.appendingPathComponent("Desktop/ScreenShot_\(Int(Date().timeIntervalSince1970)).png")
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            proc.arguments = ["-x", dest.path]
            try? proc.run()
            return SpideyActionResult(didExecute: true, actionType: .systemControl, message: "📸 **Screen Captured**: Saved to your Desktop at `\(dest.lastPathComponent)`.")
        }
        return SpideyActionResult(didExecute: false, actionType: .none, message: "")
    }
    
    private func handleWebSearch(raw: String) -> SpideyActionResult {
        var query = raw
        let prefixes = ["search google for ", "Search google for ", "search web for ", "Search web for ", "google ", "Google "]
        for p in prefixes {
            if query.hasPrefix(p) {
                query = String(query.dropFirst(p.count))
                break
            }
        }
        query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: "https://www.google.com/search?q=\(encoded)") {
            NSWorkspace.shared.open(url)
            return SpideyActionResult(didExecute: true, actionType: .webSearch, message: "🌐 Searching Google for **\"\(query)\"** in your default browser.")
        }
        return SpideyActionResult(didExecute: false, actionType: .none, message: "")
    }
    
    private func runAppleScript(_ source: String) {
        if let script = NSAppleScript(source: source) {
            var errorInfo: NSDictionary?
            script.executeAndReturnError(&errorInfo)
        }
    }
}
