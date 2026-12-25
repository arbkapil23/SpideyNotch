import Foundation
import Combine
import AppKit

public struct AppleNoteItem: Identifiable, Equatable, Hashable {
    public let id: String
    public var title: String
    public var snippet: String
    public var modificationDate: Date
    
    public init(id: String, title: String, snippet: String = "", modificationDate: Date = Date()) {
        self.id = id
        self.title = title
        self.snippet = snippet
        self.modificationDate = modificationDate
    }
    
    public var formattedDate: String {
        let cal = Calendar.current
        if cal.isDateInToday(modificationDate) {
            let df = DateFormatter()
            df.dateFormat = "h:mm a"
            return df.string(from: modificationDate)
        } else if cal.isDateInYesterday(modificationDate) {
            return "Yesterday"
        } else {
            let df = DateFormatter()
            df.dateFormat = "d MMM"
            return df.string(from: modificationDate)
        }
    }
}

public enum NotesAuthStatus: String, CaseIterable {
    case notDetermined
    case authorized
    case denied
}

public class AppleNotesService: ObservableObject {
    public static let shared = AppleNotesService()
    
    @Published public var authStatus: NotesAuthStatus = .notDetermined
    @Published public var notes: [AppleNoteItem] = []
    @Published public var selectedNoteId: String? = nil
    @Published public var currentNoteText: String = ""
    @Published public var isLoadingList: Bool = false
    @Published public var isLoadingContent: Bool = false
    @Published public var isSaving: Bool = false
    @Published public var lastSaveStatus: String = "Ready"
    @Published public var searchQuery: String = ""
    @Published public var lastSyncDate: Date? = nil
    @Published public var errorMessage: String? = nil
    
    public var isAuthorized: Bool {
        return authStatus == .authorized
    }
    
    // Fast in-memory cache for instant switching
    private var contentCache: [String: String] = [:]
    private var lastSavedText: [String: String] = [:]
    private var saveWorkItem: DispatchWorkItem?
    
    public var filteredNotes: [AppleNoteItem] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty {
            return notes
        }
        return notes.filter { note in
            note.title.lowercased().contains(q) ||
            note.snippet.lowercased().contains(q) ||
            (contentCache[note.id]?.lowercased().contains(q) ?? false)
        }
    }
    
    public init() {
        if UserDefaults.standard.bool(forKey: "hasConnectedAppleNotes") {
            // User has previously approved/connected, refresh notes
            authStatus = .authorized
            refreshNotesList()
        } else {
            authStatus = .notDetermined
        }
    }
    
    public func requestAccess(completion: ((Bool) -> Void)? = nil) {
        isLoadingList = true
        errorMessage = nil
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let probeScript = """
            tell application "Notes"
                return (count of notes) as string
            end tell
            """
            
            let output = self.runAppleScript(probeScript)
            
            DispatchQueue.main.async {
                self.isLoadingList = false
                if self.isPermissionDenied {
                    self.authStatus = .denied
                    completion?(false)
                } else if !output.isEmpty || output == "0" {
                    self.authStatus = .authorized
                    UserDefaults.standard.set(true, forKey: "hasConnectedAppleNotes")
                    self.refreshNotesList()
                    completion?(true)
                } else {
                    if self.isPermissionDenied {
                        self.authStatus = .denied
                    } else {
                        self.authStatus = .notDetermined
                    }
                    completion?(false)
                }
            }
        }
    }
    
    // MARK: - 1. Fetch Notes List
    public func refreshNotesList(selectFirstIfNone: Bool = true) {
        guard !isLoadingList else { return }
        isLoadingList = true
        errorMessage = nil
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let script = """
            tell application "Notes"
                set res to {}
                repeat with n in notes
                    set nId to id of n
                    set nName to name of n
                    set nDate to (modification date of n) as «class isot» as string
                    set end of res to nId & "<!sep!>" & nName & "<!sep!>" & nDate
                end repeat
                set AppleScript's text item delimiters to "<!entry!>"
                return res as string
            end tell
            """
            
            let output = self.runAppleScript(script)
            
            let isoFormatter = ISO8601DateFormatter()
            var parsedNotes: [AppleNoteItem] = []
            
            if !output.isEmpty {
                let entries = output.components(separatedBy: "<!entry!>")
                for entry in entries {
                    let parts = entry.components(separatedBy: "<!sep!>")
                    if parts.count >= 3 {
                        let id = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                        let title = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                        let dateString = parts[2].trimmingCharacters(in: .whitespacesAndNewlines)
                        let date = isoFormatter.date(from: dateString) ?? Date()
                        
                        if !id.isEmpty {
                            parsedNotes.append(AppleNoteItem(
                                id: id,
                                title: title.isEmpty ? "Untitled Note" : title,
                                snippet: "",
                                modificationDate: date
                            ))
                        }
                    }
                }
            }
            
            DispatchQueue.main.async {
                self.isLoadingList = false
                self.notes = parsedNotes
                self.lastSyncDate = Date()
                self.lastSaveStatus = "Synced with Apple Notes"
                
                // If currently selected note is no longer in list or nil, select first
                if selectFirstIfNone {
                    if let currentId = self.selectedNoteId {
                        if !parsedNotes.contains(where: { $0.id == currentId }) {
                            if let first = parsedNotes.first {
                                self.selectNote(id: first.id)
                            } else {
                                self.selectedNoteId = nil
                                self.currentNoteText = ""
                            }
                        }
                    } else if let first = parsedNotes.first {
                        self.selectNote(id: first.id)
                    }
                }
            }
        }
    }
    
    // MARK: - 2. Select & Load Note Content
    public func selectNote(id: String) {
        // Flush any pending save for previous note first
        flushPendingSave()
        
        selectedNoteId = id
        
        // Instant visual feedback from cache
        if let cached = contentCache[id] {
            currentNoteText = cached
        } else {
            currentNoteText = ""
        }
        
        isLoadingContent = true
        errorMessage = nil
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let script = """
            on run argv
                set noteId to item 1 of argv
                tell application "Notes"
                    try
                        return plaintext of note id noteId
                    on error
                        return ""
                    end try
                end tell
            end run
            """
            
            let text = self.runAppleScript(script, arguments: [id])
            
            DispatchQueue.main.async {
                guard self.selectedNoteId == id else { return }
                self.isLoadingContent = false
                self.currentNoteText = text
                self.contentCache[id] = text
                self.lastSavedText[id] = text
                
                // Extract snippet for list
                let lines = text.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                if lines.count > 1 {
                    if let idx = self.notes.firstIndex(where: { $0.id == id }) {
                        self.notes[idx].snippet = lines[1].trimmingCharacters(in: .whitespaces)
                    }
                }
            }
        }
    }
    
    // MARK: - 3. Live Text Change & Auto-Save
    public func onTextChanged(_ newText: String) {
        guard let id = selectedNoteId else { return }
        currentNoteText = newText
        contentCache[id] = newText
        
        // Update title and snippet live in sidebar list for responsive feel
        let lines = newText.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if let firstLine = lines.first {
            if let idx = notes.firstIndex(where: { $0.id == id }) {
                notes[idx].title = firstLine
                notes[idx].modificationDate = Date()
                if lines.count > 1 {
                    notes[idx].snippet = lines[1]
                }
            }
        }
        
        lastSaveStatus = "Unsaved changes..."
        scheduleAutoSave(noteId: id, text: newText)
    }
    
    private func scheduleAutoSave(noteId: String, text: String) {
        saveWorkItem?.cancel()
        
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            self.performSave(noteId: noteId, text: text)
        }
        
        saveWorkItem = work
        // Debounce 0.75 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75, execute: work)
    }
    
    public func flushPendingSave() {
        if let work = saveWorkItem {
            work.cancel()
            saveWorkItem = nil
            if let id = selectedNoteId {
                performSave(noteId: id, text: currentNoteText)
            }
        }
    }
    
    private func performSave(noteId: String, text: String) {
        // Skip if unchanged
        if lastSavedText[noteId] == text {
            DispatchQueue.main.async {
                self.lastSaveStatus = "Saved to Apple Notes (iCloud)"
            }
            return
        }
        
        DispatchQueue.main.async {
            self.isSaving = true
            self.lastSaveStatus = "Saving to iCloud..."
        }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Format plain text to HTML for Apple Notes body
            let htmlBody = self.plainTextToHTML(text)
            
            let script = """
            on run argv
                set noteId to item 1 of argv
                set newBody to item 2 of argv
                tell application "Notes"
                    try
                        set theNote to note id noteId
                        set body of theNote to newBody
                        return "OK"
                    on error errMsg
                        return "ERR:" & errMsg
                    end try
                end tell
            end run
            """
            
            let res = self.runAppleScript(script, arguments: [noteId, htmlBody])
            
            DispatchQueue.main.async {
                self.isSaving = false
                if res.hasPrefix("ERR:") {
                    self.errorMessage = res
                    self.lastSaveStatus = "Sync Error"
                } else {
                    self.lastSavedText[noteId] = text
                    self.lastSyncDate = Date()
                    let df = DateFormatter()
                    df.dateFormat = "h:mm a"
                    self.lastSaveStatus = "Saved to Apple Notes • \(df.string(from: Date()))"
                }
            }
        }
    }
    
    // MARK: - 4. Create New Note
    public func createNewNote(initialTitle: String = "New Note", initialBody: String = "") {
        guard !isLoadingList else { return }
        flushPendingSave()
        
        isSaving = true
        lastSaveStatus = "Creating note in Apple Notes..."
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let fullText = initialBody.isEmpty ? initialTitle : "\(initialTitle)\n\(initialBody)"
            let htmlBody = self.plainTextToHTML(fullText)
            
            let script = """
            on run argv
                set newBody to item 1 of argv
                tell application "Notes"
                    try
                        set newN to make new note with properties {body: newBody}
                        set nId to id of newN
                        set nName to name of newN
                        set nDate to (modification date of newN) as «class isot» as string
                        return nId & "<!sep!>" & nName & "<!sep!>" & nDate
                    on error errMsg
                        return "ERR:" & errMsg
                    end try
                end tell
            end run
            """
            
            let res = self.runAppleScript(script, arguments: [htmlBody])
            
            DispatchQueue.main.async {
                self.isSaving = false
                if res.hasPrefix("ERR:") {
                    self.errorMessage = res
                    self.lastSaveStatus = "Failed to create note"
                    return
                }
                
                let parts = res.components(separatedBy: "<!sep!>")
                if parts.count >= 3 {
                    let id = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                    let title = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                    let isoFormatter = ISO8601DateFormatter()
                    let date = isoFormatter.date(from: parts[2].trimmingCharacters(in: .whitespacesAndNewlines)) ?? Date()
                    
                    let newItem = AppleNoteItem(id: id, title: title.isEmpty ? initialTitle : title, snippet: initialBody, modificationDate: date)
                    self.notes.insert(newItem, at: 0)
                    self.contentCache[id] = fullText
                    self.lastSavedText[id] = fullText
                    self.selectedNoteId = id
                    self.currentNoteText = fullText
                    self.lastSaveStatus = "New note created & synced"
                } else {
                    self.refreshNotesList(selectFirstIfNone: true)
                }
            }
        }
    }
    
    // MARK: - 5. Delete Note
    public func deleteNote(id: String) {
        guard !id.isEmpty else { return }
        
        saveWorkItem?.cancel()
        saveWorkItem = nil
        
        let noteToDelete = id
        
        // Remove locally immediately for instant feedback
        if let idx = notes.firstIndex(where: { $0.id == noteToDelete }) {
            notes.remove(at: idx)
        }
        contentCache.removeValue(forKey: noteToDelete)
        lastSavedText.removeValue(forKey: noteToDelete)
        
        if selectedNoteId == noteToDelete {
            if let next = notes.first {
                selectNote(id: next.id)
            } else {
                selectedNoteId = nil
                currentNoteText = ""
            }
        }
        
        lastSaveStatus = "Deleting note..."
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let script = """
            on run argv
                set noteId to item 1 of argv
                tell application "Notes"
                    try
                        delete note id noteId
                        return "OK"
                    on error errMsg
                        return "ERR:" & errMsg
                    end try
                end tell
            end run
            """
            
            let res = self.runAppleScript(script, arguments: [noteToDelete])
            
            DispatchQueue.main.async {
                if !res.hasPrefix("ERR:") {
                    self.lastSaveStatus = "Note deleted from Apple Notes"
                }
            }
        }
    }
    
    // MARK: - 6. Open in Native Apple Notes App
    public func openInAppleNotes(id: String) {
        guard !id.isEmpty else { return }
        flushPendingSave()
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let script = """
            on run argv
                set noteId to item 1 of argv
                tell application "Notes"
                    activate
                    try
                        show note id noteId
                    end try
                end tell
            end run
            """
            _ = self.runAppleScript(script, arguments: [id])
        }
    }
    
    // MARK: - Helper: Rich Text Markdown to Apple Notes HTML
    private func plainTextToHTML(_ text: String) -> String {
        let lines = text.components(separatedBy: "\n")
        var htmlLines: [String] = []
        
        for line in lines {
            var formatted = line
                .replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")
            
            // Bold & Italic markdown parsing
            let boldPattern = #"\*\*(.+?)\*\*"#
            formatted = formatted.replacingOccurrences(of: boldPattern, with: "<b>$1</b>", options: .regularExpression)
            let italicPattern = #"\*(.+?)\*"#
            formatted = formatted.replacingOccurrences(of: italicPattern, with: "<i>$1</i>", options: .regularExpression)
            
            // Checklists
            if formatted.hasPrefix("[ ] ") || formatted.hasPrefix("☐ ") {
                let content = formatted.dropFirst(4)
                htmlLines.append("<div><input type=\"checkbox\"> \(content)</div>")
            } else if formatted.hasPrefix("[x] ") || formatted.hasPrefix("[X] ") || formatted.hasPrefix("☑ ") {
                let content = formatted.dropFirst(4)
                htmlLines.append("<div><input type=\"checkbox\" checked=\"checked\"> \(content)</div>")
            } else if formatted.hasPrefix("# ") {
                let content = formatted.dropFirst(2)
                htmlLines.append("<h1>\(content)</h1>")
            } else if formatted.hasPrefix("## ") {
                let content = formatted.dropFirst(3)
                htmlLines.append("<h2>\(content)</h2>")
            } else if formatted.hasPrefix("### ") {
                let content = formatted.dropFirst(4)
                htmlLines.append("<h3>\(content)</h3>")
            } else if formatted.hasPrefix("- ") || formatted.hasPrefix("• ") {
                let content = formatted.dropFirst(2)
                htmlLines.append("<div>• \(content)</div>")
            } else if formatted.trimmingCharacters(in: .whitespaces).isEmpty {
                htmlLines.append("<div><br></div>")
            } else {
                htmlLines.append("<div>\(formatted)</div>")
            }
        }
        
        return htmlLines.joined(separator: "")
    }
    
    // Toggle a checklist item at a specific line index
    public func toggleChecklistAtLine(lineIndex: Int) {
        guard selectedNoteId != nil else { return }
        var lines = currentNoteText.components(separatedBy: "\n")
        guard lineIndex >= 0 && lineIndex < lines.count else { return }
        
        let targetLine = lines[lineIndex]
        if targetLine.hasPrefix("[ ] ") {
            lines[lineIndex] = "[x] " + targetLine.dropFirst(4)
        } else if targetLine.hasPrefix("[x] ") || targetLine.hasPrefix("[X] ") {
            lines[lineIndex] = "[ ] " + targetLine.dropFirst(4)
        } else if targetLine.hasPrefix("☐ ") {
            lines[lineIndex] = "☑ " + targetLine.dropFirst(2)
        } else if targetLine.hasPrefix("☑ ") {
            lines[lineIndex] = "☐ " + targetLine.dropFirst(2)
        }
        
        let updated = lines.joined(separator: "\n")
        onTextChanged(updated)
    }
    
    @Published public var isPermissionDenied: Bool = false
    
    public func openAutomationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
            NSWorkspace.shared.open(url)
        }
    }
    
    // MARK: - Helper: Run AppleScript via Process
    private func runAppleScript(_ script: String, arguments: [String] = []) -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        
        var args = ["-e", script]
        args.append(contentsOf: arguments)
        process.arguments = args
        
        let pipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = pipe
        process.standardError = errPipe
        
        do {
            try process.run()
            process.waitUntilExit()
            
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            if let errStr = String(data: errData, encoding: .utf8), !errStr.isEmpty {
                if errStr.contains("-1743") || errStr.contains("Not authorized") {
                    DispatchQueue.main.async {
                        self.isPermissionDenied = true
                        self.authStatus = .denied
                        self.lastSaveStatus = "Notes access blocked in System Settings"
                    }
                }
            }
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                let trimmed = output.trimmingCharacters(in: .newlines)
                if !trimmed.isEmpty {
                    DispatchQueue.main.async {
                        self.isPermissionDenied = false
                        self.authStatus = .authorized
                    }
                }
                return trimmed
            }
        } catch {
            return ""
        }
        return ""
    }
}
