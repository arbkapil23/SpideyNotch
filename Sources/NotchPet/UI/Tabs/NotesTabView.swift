import SwiftUI
import AppKit

public struct NotesTabView: View {
    @ObservedObject var petState: PetState
    @ObservedObject private var notesService = AppleNotesService.shared
    
    @State private var notesMode: NotesMode = .appleNotes
    @State private var showDeleteConfirmation: Bool = false
    @State private var isRichPreviewMode: Bool = true
    
    enum NotesMode: String, CaseIterable {
        case appleNotes = "Apple Notes (iCloud)"
        case scratchpad = "Venom Scratchpad"
    }
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    private var wordCount: Int {
        if notesMode == .appleNotes {
            return notesService.currentNoteText.split { $0.isWhitespace || $0.isNewline }.count
        } else {
            return petState.notesText.split { $0.isWhitespace || $0.isNewline }.count
        }
    }
    
    private var charCount: Int {
        if notesMode == .appleNotes {
            return notesService.currentNoteText.count
        } else {
            return petState.notesText.count
        }
    }
    
    public var body: some View {
        Group {
            if notesMode == .appleNotes {
                appleNotesContentView
            } else {
                venomScratchpadContentView
            }
        }
        .frame(width: 856, height: 350, alignment: .top)
        .onAppear {
            if notesService.authStatus == .authorized && notesService.notes.isEmpty {
                notesService.refreshNotesList()
            }
        }
    }
    
    // MARK: - Apple Notes Root View (Gated by Permission)
    private var appleNotesContentView: some View {
        Group {
            if notesService.authStatus == .notDetermined {
                appleNotesConnectView
            } else if notesService.authStatus == .denied {
                appleNotesDeniedView
            } else {
                appleNotesMainBrowserView
            }
        }
    }
    
    // MARK: - 1. Connect Onboarding View
    private var appleNotesConnectView: some View {
        VStack(spacing: 0) {
            // Top Bar
            HStack {
                modeSwitcherPill
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            
            Spacer()
            
            // Onboarding Card
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.85, blue: 0.30).opacity(0.18))
                        .frame(width: 54, height: 54)
                    Image(systemName: "note.text")
                        .font(.system(size: 26))
                        .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                }
                
                Text("Connect Apple Notes")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Access your iCloud notes directly from the Dynamic Notch. Search across your notebooks, read full contents, and auto-sync edits in real time.")
                    .font(.system(size: 9.5))
                    .foregroundColor(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .frame(maxWidth: 440)
                
                Button {
                    notesService.requestAccess()
                } label: {
                    HStack(spacing: 6) {
                        if notesService.isLoadingList {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Image(systemName: "checkmark.shield.fill")
                                .font(.system(size: 11, weight: .bold))
                        }
                        Text("CONNECT APPLE NOTES")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(.black)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 18)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.88, blue: 0.35), Color(red: 0.95, green: 0.72, blue: 0.12)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(8)
                    .shadow(color: Color.yellow.opacity(0.35), radius: 6, y: 2)
                }
                .buttonStyle(.plain)
                .disabled(notesService.isLoadingList)
                .padding(.top, 4)
                
                Text("macOS will ask for Automation permission to allow NotchPet to communicate with the Notes app.")
                    .font(.system(size: 7.5))
                    .foregroundColor(.white.opacity(0.40))
                    .multilineTextAlignment(.center)
            }
            .padding(22)
            .background(Color.black.opacity(0.40))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - 2. Permission Denied View
    private var appleNotesDeniedView: some View {
        VStack(spacing: 0) {
            HStack {
                modeSwitcherPill
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            
            Spacer()
            
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.18))
                        .frame(width: 54, height: 54)
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.orange)
                }
                
                Text("Apple Notes Access Blocked")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                
                Text("macOS requires Automation permission for NotchPet to control Apple Notes.\nTo enable sync, open System Settings > Privacy & Security > Automation and check the box next to Notes under NotchPet.")
                    .font(.system(size: 9.5))
                    .foregroundColor(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .frame(maxWidth: 440)
                
                HStack(spacing: 10) {
                    Button {
                        notesService.openAutomationSettings()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text("OPEN SYSTEM SETTINGS")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        }
                        .foregroundColor(.black)
                        .padding(.vertical, 7)
                        .padding(.horizontal, 14)
                        .background(Color.orange)
                        .cornerRadius(7)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        notesService.requestAccess()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 9, weight: .bold))
                            Text("Retry Connection")
                                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 7)
                        .padding(.horizontal, 12)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(7)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(22)
            .background(Color.black.opacity(0.40))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.orange.opacity(0.35), lineWidth: 1)
            )
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var modeSwitcherPill: some View {
        HStack(spacing: 3) {
            ForEach(NotesMode.allCases, id: \.self) { mode in
                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        notesMode = mode
                    }
                } label: {
                    HStack(spacing: 3.5) {
                        Image(systemName: mode == .appleNotes ? "note.text" : "square.and.pencil")
                            .font(.system(size: 8.5, weight: .bold))
                        Text(mode == .appleNotes ? "iCloud" : "Scratchpad")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                        if mode == .appleNotes && !notesService.notes.isEmpty {
                            Text("\(notesService.notes.count)")
                                .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                                .padding(.horizontal, 3.5)
                                .padding(.vertical, 1)
                                .background(notesMode == .appleNotes ? Color.black.opacity(0.20) : Color.white.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                    .foregroundColor(notesMode == mode ? .black : .white.opacity(0.85))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3.5)
                    .background(
                        ZStack {
                            if notesMode == mode {
                                Capsule()
                                    .fill(
                                        mode == .appleNotes
                                        ? LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.30), Color(red: 0.95, green: 0.70, blue: 0.10)], startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [Color.cyan, Color.blue], startPoint: .top, endPoint: .bottom)
                                    )
                            } else {
                                Capsule()
                                    .fill(Color.white.opacity(0.06))
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(Color.black.opacity(0.4))
        .clipShape(Capsule())
    }
    
    // MARK: - Apple Notes Two-Column View
    private var appleNotesMainBrowserView: some View {
        HStack(spacing: 12) {
            // Left Column: Note List (286 pt x 350 pt)
            VStack(alignment: .leading, spacing: 8) {
                // Header with Mode Switcher & Save Status
                HStack(spacing: 4) {
                    modeSwitcherPill
                    Spacer()
                    HStack(spacing: 3.5) {
                        if notesService.isSaving {
                            ProgressView()
                                .scaleEffect(0.45)
                                .frame(width: 8, height: 8)
                            Text("SYNCING")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.orange)
                        } else {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 4.5, height: 4.5)
                            Text("SYNCED")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.green.opacity(0.85))
                        }
                    }
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2.5)
                    .background(Color.black.opacity(0.40))
                    .cornerRadius(5)
                }
                
                // Search & Quick Actions
                HStack(spacing: 6) {
                    // Search Bar
                    HStack(spacing: 5) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.50))
                        TextField("Search notes...", text: $notesService.searchQuery)
                            .textFieldStyle(.plain)
                            .font(.system(size: 11.5, design: .rounded))
                            .foregroundColor(.white)
                        if !notesService.searchQuery.isEmpty {
                            Button {
                                notesService.searchQuery = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.white.opacity(0.55))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.07))
                    .cornerRadius(7)
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
                    )
                    
                    // Create New Note (+)
                    Button {
                        notesService.createNewNote(initialTitle: "New Note", initialBody: "")
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 26, height: 26)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.88, blue: 0.35), Color(red: 0.95, green: 0.72, blue: 0.12)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: Color.yellow.opacity(0.35), radius: 3)
                    }
                    .buttonStyle(.plain)
                    .help("Create new Apple Note")
                    
                    // Refresh List
                    Button {
                        notesService.refreshNotesList()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white.opacity(0.80))
                            .frame(width: 26, height: 26)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("Sync with Apple Notes")
                }
                
                // Notes List
                if notesService.isPermissionDenied {
                    VStack(spacing: 8) {
                        Spacer()
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.orange)
                        Text("Apple Notes Access Needed")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(.white)
                        Text("Please allow NotchPet to control Apple Notes in System Settings > Privacy & Security > Automation.")
                            .font(.system(size: 8))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                        Button {
                            notesService.openAutomationSettings()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 8))
                                Text("Open System Settings")
                                    .font(.system(size: 8.5, weight: .bold))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4.5)
                            .background(Color.yellow)
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if notesService.isLoadingList && notesService.notes.isEmpty {
                    VStack(spacing: 8) {
                        Spacer()
                        ProgressView()
                            .scaleEffect(0.7)
                            .progressViewStyle(CircularProgressViewStyle(tint: Color.yellow))
                        Text("Connecting to Apple Notes...")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if notesService.filteredNotes.isEmpty {
                    VStack(spacing: 6) {
                        Spacer()
                        Image(systemName: "note.text.badge.plus")
                            .font(.system(size: 20))
                            .foregroundColor(.white.opacity(0.3))
                        Text(notesService.searchQuery.isEmpty ? "No Apple Notes" : "No matching notes")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white.opacity(0.5))
                        Button {
                            notesService.createNewNote(initialTitle: "Quick Note", initialBody: "")
                        } label: {
                            Text("+ Create Note")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(Color.yellow)
                                .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 4) {
                            ForEach(notesService.filteredNotes) { item in
                                let isSelected = notesService.selectedNoteId == item.id
                                AppleNoteRowView(item: item, isSelected: isSelected) {
                                    withAnimation(.easeOut(duration: 0.15)) {
                                        notesService.selectNote(id: item.id)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                
                // Footer: Total & iCloud status
                HStack(spacing: 4) {
                    Image(systemName: "icloud.fill")
                        .font(.system(size: 8.5))
                        .foregroundColor(.cyan)
                    Text("iCloud Notes")
                        .font(.system(size: 8, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text("\(notesService.notes.count) NOTES")
                        .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                        .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.20))
                }
                .padding(.horizontal, 4)
                .padding(.top, 2)
            }
            .padding(10)
            .frame(width: 286, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.82, blue: 0.20).opacity(0.50), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // Right Column: Full Editor & Toolbar (500 pt)
            VStack(alignment: .leading, spacing: 8) {
                // Header Bar
                HStack(spacing: 8) {
                    // Note Title or Status
                    if let selectedId = notesService.selectedNoteId,
                       let item = notesService.notes.first(where: { $0.id == selectedId }) {
                        Image(systemName: "pencil.line")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.20))
                        Text(item.title)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    } else {
                        Text("SELECT A NOTE")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    
                    Spacer()
                    
                    // Word & Char Pills
                    HStack(spacing: 8) {
                        Text("\(wordCount) W")
                            .font(.system(size: 10, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.20))
                        Text("\(charCount) C")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3.5)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(6)
                    
                    // Action Buttons
                    if let selectedId = notesService.selectedNoteId {
                        // Toggle Rich View / Edit View
                        Button {
                            withAnimation(.spring(response: 0.2)) {
                                isRichPreviewMode.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: isRichPreviewMode ? "pencil" : "doc.richtext")
                                    .font(.system(size: 10.5))
                                Text(isRichPreviewMode ? "EDIT" : "RICH VIEW")
                                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                            }
                            .foregroundColor(isRichPreviewMode ? .black : Color(red: 1.0, green: 0.85, blue: 0.30))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(isRichPreviewMode ? Color(red: 1.0, green: 0.85, blue: 0.30) : Color.white.opacity(0.10))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .help("Toggle between text editing and formatted rich preview with interactive checkboxes")
                        
                        // Open in Native Notes.app
                        Button {
                            notesService.openInAppleNotes(id: selectedId)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.forward.app")
                                    .font(.system(size: 10))
                                Text("OPEN IN NOTES")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 0.8)
                            )
                        }
                        .buttonStyle(.plain)
                        .help("Open note in macOS Notes app")
                        
                        // Copy Note Text
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(notesService.currentNoteText, forType: .string)
                            petState.showToast("Copied note to clipboard!")
                        } label: {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.85))
                                .frame(width: 24, height: 24)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .help("Copy content")
                        
                        // Delete Note
                        Button {
                            notesService.deleteNote(id: selectedId)
                            petState.showToast("Deleted from Apple Notes")
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 11))
                                .foregroundColor(Color.red.opacity(0.85))
                                .frame(width: 24, height: 24)
                                .background(Color.red.opacity(0.12))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .help("Delete note from Apple Notes")
                    }
                }
                
                // Editor Box
                ZStack(alignment: .topLeading) {
                    if notesService.selectedNoteId == nil {
                        VStack(spacing: 10) {
                            Spacer()
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 32))
                                .foregroundColor(.white.opacity(0.25))
                            Text("Select an Apple Note from the left or create a new one.")
                                .font(.system(size: 12.5, design: .rounded))
                                .foregroundColor(.white.opacity(0.5))
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if notesService.isLoadingContent && notesService.currentNoteText.isEmpty {
                        VStack(spacing: 10) {
                            Spacer()
                            ProgressView()
                                .scaleEffect(0.9)
                                .progressViewStyle(CircularProgressViewStyle(tint: Color.yellow))
                            Text("Loading note content...")
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundColor(.white.opacity(0.6))
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if isRichPreviewMode {
                        // Rich Formatted View with Checkboxes
                        RichNotePreviewView(
                            text: notesService.currentNoteText,
                            onToggleChecklist: { lineIdx in
                                notesService.toggleChecklistAtLine(lineIndex: lineIdx)
                            }
                        )
                    } else {
                        TextEditor(text: Binding(
                            get: { notesService.currentNoteText },
                            set: { notesService.onTextChanged($0) }
                        ))
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.03))
                .cornerRadius(9)
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                )
                
                // Apple Notes Formatting Toolbar
                HStack(spacing: 6) {
                    Text("FORMAT:")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.55))
                    
                    QuickInsertChip(label: "☑ Checklist", snippet: "") { _ in
                        insertSmartFormatting(.checklist)
                    }
                    QuickInsertChip(label: "• Bullet", snippet: "") { _ in
                        insertSmartFormatting(.bullet)
                    }
                    QuickInsertChip(label: "H Title", snippet: "") { _ in
                        insertSmartFormatting(.heading)
                    }
                    QuickInsertChip(label: "1. Numbered", snippet: "") { _ in
                        insertSmartFormatting(.numbered)
                    }
                    QuickInsertChip(label: "— Dash", snippet: "") { _ in
                        insertSmartFormatting(.dash)
                    }
                    QuickInsertChip(label: "⚡ Code", snippet: "") { _ in
                        insertSmartFormatting(.code)
                    }
                    QuickInsertChip(label: "🕒 Time", snippet: "") { _ in
                        insertSmartFormatting(.timestamp)
                    }
                    
                    Spacer()
                }
            }
            .padding(10)
            .frame(width: 558, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.82, blue: 0.20).opacity(0.50), Color.red.opacity(0.20)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
    }
    
    // MARK: - Venom Scratchpad Mode View
    private var venomScratchpadContentView: some View {
        HStack(spacing: 12) {
            // Left: Templates & Buffer Stats (286 pt x 350 pt)
            VStack(alignment: .leading, spacing: 8) {
                // Header with Mode Switcher
                HStack(spacing: 4) {
                    modeSwitcherPill
                    Spacer()
                    Circle()
                        .fill(Color.cyan)
                        .frame(width: 5, height: 5)
                }
                
                // Templates
                VStack(alignment: .leading, spacing: 4) {
                    Text("TEMPLATES")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.5))
                    
                    QuickTemplateButton(title: "🕷️ Patrol Mission Log", snippet: "MISSION:\n• Target: \n• Status: Active\n") { snip in
                        petState.notesText += (petState.notesText.isEmpty ? "" : "\n\n") + snip
                        petState.showToast("Inserted Mission Template")
                    }
                    QuickTemplateButton(title: "⚡ Spidey Code Snippet", snippet: "// Spidey Code\nfunc webShoot() -> Bool {\n    return true\n}\n") { snip in
                        petState.notesText += (petState.notesText.isEmpty ? "" : "\n\n") + snip
                        petState.showToast("Inserted Code Template")
                    }
                    QuickTemplateButton(title: "📝 Action Items", snippet: "ACTION ITEMS:\n[ ] \n[ ] \n") { snip in
                        petState.notesText += (petState.notesText.isEmpty ? "" : "\n\n") + snip
                        petState.showToast("Inserted Action Items")
                    }
                }
                .padding(6)
                .background(Color.white.opacity(0.04))
                .cornerRadius(8)
                
                Spacer()
                
                // Actions
                VStack(spacing: 5) {
                    Button {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(petState.notesText, forType: .string)
                        petState.showToast("Copied scratchpad!")
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "doc.on.doc.fill")
                                .font(.system(size: 8.5))
                            Text("COPY SCRATCHPAD")
                                .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 5)
                        .frame(maxWidth: .infinity)
                        .background(Color.cyan.opacity(0.35))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        petState.notesText = ""
                        petState.showToast("Scratchpad cleared")
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                                .font(.system(size: 8.5))
                            Text("CLEAR SCRATCHPAD")
                                .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(Color.red.opacity(0.85))
                        .padding(.vertical, 4.5)
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.12))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(10)
            .frame(width: 286, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.cyan.opacity(0.40), lineWidth: 1.0)
            )
            
            // Right: TextEditor (558 pt x 350 pt)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("LOCAL SCRATCHPAD")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Text("PERSISTED TO LOCAL STORAGE")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.cyan)
                }
                
                ZStack(alignment: .topLeading) {
                    if petState.notesText.isEmpty {
                        Text("Enter notes, thoughts, multi-line checklists, or code snippets here...")
                            .font(.system(size: 11.5, design: .monospaced))
                            .foregroundColor(.white.opacity(0.3))
                            .padding(8)
                    }
                    
                    TextEditor(text: $petState.notesText)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.white)
                        .lineSpacing(3)
                        .scrollContentBackground(.hidden)
                        .padding(6)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.03))
                .cornerRadius(9)
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
                )
            }
            .padding(10)
            .frame(width: 558, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.cyan.opacity(0.40), lineWidth: 1.0)
            )
        }
        .frame(width: 856, height: 350)
    }
    
    // MARK: - Apple Notes Checklist Parser & Interactive Toggle
    struct NoteChecklistItem: Identifiable {
        let id: Int
        let lineIndex: Int
        let isDone: Bool
        let text: String
    }
    
    enum FormattingType {
        case checklist
        case bullet
        case dash
        case numbered
        case heading
        case code
        case timestamp
    }
    
    private var detectedChecklistItems: [NoteChecklistItem] {
        let text = notesMode == .appleNotes ? notesService.currentNoteText : petState.notesText
        let lines = text.components(separatedBy: "\n")
        var items: [NoteChecklistItem] = []
        for (idx, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("[ ] ") {
                let content = String(trimmed.dropFirst(4))
                items.append(NoteChecklistItem(id: idx, lineIndex: idx, isDone: false, text: content))
            } else if trimmed.hasPrefix("[x] ") || trimmed.hasPrefix("[X] ") || trimmed.hasPrefix("[✓] ") {
                let content = String(trimmed.dropFirst(4))
                items.append(NoteChecklistItem(id: idx, lineIndex: idx, isDone: true, text: content))
            }
        }
        return items
    }
    
    private func toggleChecklistItem(at lineIndex: Int) {
        let text = notesMode == .appleNotes ? notesService.currentNoteText : petState.notesText
        var lines = text.components(separatedBy: "\n")
        guard lineIndex >= 0 && lineIndex < lines.count else { return }
        let line = lines[lineIndex]
        if let range = line.range(of: "[ ] ") {
            lines[lineIndex] = line.replacingCharacters(in: range, with: "[x] ")
        } else if let range = line.range(of: "[x] ") {
            lines[lineIndex] = line.replacingCharacters(in: range, with: "[ ] ")
        } else if let range = line.range(of: "[X] ") {
            lines[lineIndex] = line.replacingCharacters(in: range, with: "[ ] ")
        } else if let range = line.range(of: "[✓] ") {
            lines[lineIndex] = line.replacingCharacters(in: range, with: "[ ] ")
        }
        let updated = lines.joined(separator: "\n")
        if notesMode == .appleNotes {
            notesService.onTextChanged(updated)
        } else {
            petState.notesText = updated
        }
    }
    
    private func insertSmartFormatting(_ type: FormattingType) {
        let current = (notesMode == .appleNotes ? notesService.currentNoteText : petState.notesText)
        let needsNewline = !current.isEmpty && !current.hasSuffix("\n")
        let prefix = needsNewline ? "\n" : ""
        let snippet: String
        switch type {
        case .checklist:
            snippet = prefix + "[ ] "
        case .bullet:
            snippet = prefix + "• "
        case .dash:
            snippet = prefix + "- "
        case .numbered:
            let lines = current.components(separatedBy: "\n")
            var nextNum = 1
            for l in lines.reversed() {
                let t = l.trimmingCharacters(in: .whitespaces)
                if let dotIdx = t.firstIndex(of: ".") {
                    let numStr = String(t[..<dotIdx])
                    if let n = Int(numStr) {
                        nextNum = n + 1
                        break
                    }
                }
            }
            snippet = prefix + "\(nextNum). "
        case .heading:
            snippet = prefix + "# "
        case .code:
            snippet = prefix + "```\n\n```"
        case .timestamp:
            let df = DateFormatter()
            df.dateFormat = "d MMM, h:mm a"
            snippet = prefix + "[\(df.string(from: Date()))] "
        }
        
        insertSnippet(snippet)
    }
    
    private func insertSnippet(_ snippet: String) {
        if notesMode == .appleNotes {
            notesService.currentNoteText += snippet
            notesService.onTextChanged(notesService.currentNoteText)
        } else {
            petState.notesText += snippet
        }
    }
    
    private func formattedCurrentTime() -> String {
        let df = DateFormatter()
        df.dateFormat = "d MMM, h:mm a"
        return "[\(df.string(from: Date()))] "
    }
}

// MARK: - Rich Note Interactive Preview View
struct RichNotePreviewView: View {
    let text: String
    let onToggleChecklist: (Int) -> Void
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            LazyVStack(alignment: .leading, spacing: 6) {
                let lines = text.components(separatedBy: "\n")
                ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                    let trimmed = line.trimmingCharacters(in: .whitespaces)
                    
                    if trimmed.hasPrefix("# ") {
                        Text(trimmed.dropFirst(2))
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                            .padding(.top, 4)
                    } else if trimmed.hasPrefix("## ") {
                        Text(trimmed.dropFirst(3))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.top, 2)
                    } else if trimmed.hasPrefix("### ") {
                        Text(trimmed.dropFirst(4))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    } else if trimmed.hasPrefix("[ ] ") || trimmed.hasPrefix("☐ ") {
                        let content = trimmed.hasPrefix("[ ] ") ? trimmed.dropFirst(4) : trimmed.dropFirst(2)
                        Button {
                            onToggleChecklist(index)
                        } label: {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "circle")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                                Text(content)
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .buttonStyle(.plain)
                    } else if trimmed.hasPrefix("[x] ") || trimmed.hasPrefix("[X] ") || trimmed.hasPrefix("☑ ") {
                        let content = (trimmed.hasPrefix("[x] ") || trimmed.hasPrefix("[X] ")) ? trimmed.dropFirst(4) : trimmed.dropFirst(2)
                        Button {
                            onToggleChecklist(index)
                        } label: {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                                Text(content)
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundColor(.white.opacity(0.40))
                                    .strikethrough(true, color: .white.opacity(0.40))
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .buttonStyle(.plain)
                    } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("• ") {
                        let content = trimmed.dropFirst(2)
                        HStack(alignment: .top, spacing: 6) {
                            Text("•")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                            Text(content)
                                .font(.system(size: 13, design: .rounded))
                                .foregroundColor(.white)
                        }
                    } else if trimmed.isEmpty {
                        Spacer().frame(height: 6)
                    } else {
                        Text(line)
                            .font(.system(size: 13, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(3.5)
                    }
                }
            }
            .padding(10)
        }
    }
}

// MARK: - Row View for Apple Notes List
struct AppleNoteRowView: View {
    let item: AppleNoteItem
    let isSelected: Bool
    let onSelect: () -> Void
    
    @State private var isHovered: Bool = false
    
    private var cleanedSnippet: String {
        var s = item.snippet
        s = s.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        s = s.replacingOccurrences(of: "### ", with: "")
        s = s.replacingOccurrences(of: "## ", with: "")
        s = s.replacingOccurrences(of: "# ", with: "")
        s = s.replacingOccurrences(of: "[ ] ", with: "☐ ")
        s = s.replacingOccurrences(of: "[x] ", with: "☑ ")
        s = s.replacingOccurrences(of: "[X] ", with: "☑ ")
        s = s.replacingOccurrences(of: "- ", with: "• ")
        s = s.replacingOccurrences(of: "\n", with: " ")
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var body: some View {
        Button {
            onSelect()
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .center, spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 12, weight: isSelected ? .bold : .semibold, design: .rounded))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.92))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Text(item.formattedDate)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(isSelected ? Color(red: 1.0, green: 0.85, blue: 0.30) : .white.opacity(0.45))
                }
                
                if !cleanedSnippet.isEmpty && cleanedSnippet != item.title {
                    HStack(spacing: 4) {
                        if cleanedSnippet.contains("☐") || cleanedSnippet.contains("☑") {
                            Image(systemName: "checklist")
                                .font(.system(size: 8.5))
                                .foregroundColor(Color(red: 1.0, green: 0.85, blue: 0.30))
                        }
                        Text(cleanedSnippet)
                            .font(.system(size: 10.5, design: .rounded))
                            .foregroundColor(.white.opacity(0.60))
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 1.0, green: 0.82, blue: 0.20).opacity(0.20))
                    } else if isHovered {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.06))
                    } else {
                        Color.clear
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isSelected ? Color(red: 1.0, green: 0.82, blue: 0.20).opacity(0.7) : (isHovered ? Color.white.opacity(0.15) : Color.clear),
                        lineWidth: isSelected ? 1.0 : 0.6
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { h in
            isHovered = h
        }
    }
}

// MARK: - Quick Insert Chip
struct QuickInsertChip: View {
    let label: String
    let snippet: String
    let onInsert: (String) -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button {
            onInsert(snippet)
        } label: {
            Text(label)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .foregroundColor(isHovered ? .white : .white.opacity(0.85))
                .padding(.horizontal, 7)
                .padding(.vertical, 3.5)
                .background(isHovered ? Color.white.opacity(0.14) : Color.white.opacity(0.06))
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(isHovered ? Color.white.opacity(0.30) : Color.white.opacity(0.10), lineWidth: 0.6)
                )
        }
        .buttonStyle(.plain)
        .onHover { h in isHovered = h }
    }
}

struct QuickTemplateButton: View {
    let title: String
    let snippet: String
    let onInsert: (String) -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button {
            onInsert(snippet)
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(isHovered ? .white : .white.opacity(0.85))
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Color.cyan.opacity(isHovered ? 1.0 : 0.7))
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 8)
            .background(isHovered ? Color.white.opacity(0.10) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
        .onHover { h in
            withAnimation(.easeInOut(duration: 0.1)) { isHovered = h }
        }
    }
}
