import SwiftUI
import AppKit

public struct WebRemindersTabView: View {
    @ObservedObject private var service = AppleRemindersService.shared
    
    // Custom Date Popover State
    @State private var showCustomDatePicker: Bool = false
    @State private var editingReminder: AppleReminderItem? = nil
    
    public init() {}
    
    private var activeHeaderTitle: String {
        if let listId = service.selectedListId, let list = service.lists.first(where: { $0.id == listId }) {
            return list.title
        }
        return service.selectedFilter.rawValue
    }
    
    private var activeHeaderColor: Color {
        if let listId = service.selectedListId, let list = service.lists.first(where: { $0.id == listId }) {
            return list.color
        }
        return service.selectedFilter.color
    }
    
    public var body: some View {
        ZStack {
            HStack(spacing: 12) {
                // MARK: - Column 1: Apple Reminders Smart Filters & Lists (270 pt x 350 pt)
                VStack(alignment: .leading, spacing: 10) {
                    // Header
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.15, green: 0.82, blue: 1.0).opacity(0.18))
                                .frame(width: 24, height: 24)
                            Image(systemName: "checklist")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(red: 0.15, green: 0.82, blue: 1.0))
                        }
                        
                        Text("REMINDERS")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button {
                            service.fetchRemindersAndLists()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .rotationEffect(.degrees(service.isSyncing ? 360 : 0))
                                .animation(service.isSyncing ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: service.isSyncing)
                                .frame(width: 24, height: 24)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help("Sync with Apple Reminders (iCloud)")
                    }
                    .frame(height: 24)
                    
                    // Smart Filters Grid
                    VStack(spacing: 6) {
                        HStack(spacing: 6) {
                            smartFilterCard(filter: .today)
                            smartFilterCard(filter: .scheduled)
                        }
                        HStack(spacing: 6) {
                            smartFilterCard(filter: .all)
                            smartFilterCard(filter: .flagged)
                        }
                        HStack(spacing: 6) {
                            smartFilterCard(filter: .completed)
                        }
                    }
                    
                    // Section Divider & My Lists Header
                    HStack {
                        Text("MY LISTS")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.55))
                        Spacer()
                        Text("\(service.lists.count)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.40))
                    }
                    .padding(.top, 2)
                    
                    // My Apple Reminders Lists Scrollview
                    if service.lists.isEmpty {
                        VStack(spacing: 6) {
                            Spacer()
                            Image(systemName: "tray")
                                .font(.system(size: 20))
                                .foregroundColor(.white.opacity(0.25))
                            Text(service.authStatus == .authorized ? "No Lists Found" : "Connect to view lists")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(.white.opacity(0.5))
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(spacing: 4) {
                                ForEach(service.lists) { list in
                                    let isSelected = service.selectedListId == list.id
                                    Button {
                                        withAnimation(.spring(response: 0.22)) {
                                            service.selectedListId = list.id
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Circle()
                                                .fill(list.color)
                                                .frame(width: 9, height: 9)
                                            
                                            Text(list.title)
                                                .font(.system(size: 11.5, weight: isSelected ? .bold : .medium, design: .rounded))
                                                .foregroundColor(isSelected ? .white : .white.opacity(0.85))
                                                .lineLimit(1)
                                            
                                            Spacer()
                                            
                                            if list.count > 0 {
                                                Text("\(list.count)")
                                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                                    .foregroundColor(isSelected ? .black : .white.opacity(0.8))
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(isSelected ? Color.white : Color.white.opacity(0.12))
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 6)
                                        .background(isSelected ? Color.white.opacity(0.14) : Color.white.opacity(0.04))
                                        .cornerRadius(7)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 7)
                                                .stroke(isSelected ? list.color.opacity(0.6) : Color.clear, lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    
                    // Bottom Strip: Open App Button & Sync State
                    HStack {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(service.authStatus == .authorized ? Color.green : Color.orange)
                                .frame(width: 6, height: 6)
                            Text(service.authStatus == .authorized ? "iCloud Synced" : "Permission Needed")
                                .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                                .foregroundColor(.white.opacity(0.65))
                        }
                        
                        Spacer()
                        
                        Button {
                            service.openAppleRemindersApp()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.forward.app")
                                    .font(.system(size: 9.5))
                                Text("Open App")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.cyan)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.cyan.opacity(0.12))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(height: 22)
                }
                .padding(12)
                .frame(width: 270, height: 350)
                .background(Color.black.opacity(0.50))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.cyan.opacity(0.5), Color.blue.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.0
                        )
                )
                
                // MARK: - Column 2: Active Feed & Task Manager (574 pt x 350 pt)
                VStack(alignment: .leading, spacing: 8) {
                    // Feed Header
                    HStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(activeHeaderColor)
                                .frame(width: 10, height: 10)
                            Text(activeHeaderTitle.uppercased())
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(activeHeaderColor)
                        }
                        
                        Text("\(service.filteredReminders.count) items")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.55))
                        
                        Spacer()
                        
                        // Toggle Show / Hide Completed
                        Button {
                            withAnimation(.spring(response: 0.2)) {
                                service.showCompleted.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: service.showCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 10))
                                Text(service.showCompleted ? "Hide Completed" : "Show Completed")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(service.showCompleted ? Color.green.opacity(0.9) : .white.opacity(0.5))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .help("Toggle completed reminders in list")
                    }
                    .frame(height: 24)
                    
                    // Quick-Add Input Box
                    VStack(spacing: 5) {
                        HStack(spacing: 8) {
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                                .frame(width: 16, height: 16)
                            
                            TextField("Add a reminder... (Press Return to save)", text: $service.draftTitle)
                                .textFieldStyle(.plain)
                                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                                .onSubmit {
                                    submitNewReminder()
                                }
                            
                            if !service.draftTitle.isEmpty {
                                Button {
                                    submitNewReminder()
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(activeHeaderColor)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.white.opacity(0.07))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.12), lineWidth: 0.8)
                        )
                        
                        // Quick Action Pills (Due date, Flag, Priority, List, Search)
                        HStack(spacing: 6) {
                            // Custom Date & Time Picker Popover Button
                            Button {
                                showCustomDatePicker.toggle()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: service.draftHasDate ? "calendar.badge.clock" : "calendar")
                                        .font(.system(size: 9.5))
                                    Text(draftDueDateLabel)
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                }
                                .foregroundColor(service.draftHasDate ? .cyan : .white.opacity(0.65))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3.5)
                                .background(service.draftHasDate ? Color.cyan.opacity(0.18) : Color.white.opacity(0.05))
                                .cornerRadius(5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(service.draftHasDate ? Color.cyan.opacity(0.55) : Color.clear, lineWidth: 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                            .popover(isPresented: $showCustomDatePicker) {
                                ReminderCustomDatePickerPopover(service: service, isPresented: $showCustomDatePicker)
                            }
                            
                            // Priority Menu
                            Menu {
                                Button("No Priority") { service.draftPriority = 0 }
                                Button("Low (!)") { service.draftPriority = 9 }
                                Button("Medium (!!)") { service.draftPriority = 5 }
                                Button("High (!!!)") { service.draftPriority = 1 }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "exclamationmark.circle")
                                        .font(.system(size: 9.5))
                                    Text(service.draftPriority == 0 ? "Priority" : (service.draftPriority == 1 ? "High (!!!)" : (service.draftPriority == 5 ? "Med (!!)" : "Low (!)")))
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                }
                                .foregroundColor(service.draftPriority == 0 ? .white.opacity(0.65) : .red)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3.5)
                                .background(service.draftPriority == 0 ? Color.white.opacity(0.05) : Color.red.opacity(0.15))
                                .cornerRadius(5)
                            }
                            .menuStyle(.borderlessButton)
                            
                            // Flag Toggle
                            Button {
                                service.draftFlagged.toggle()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: service.draftFlagged ? "flag.fill" : "flag")
                                        .font(.system(size: 9.5))
                                    Text("Flag")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                }
                                .foregroundColor(service.draftFlagged ? .orange : .white.opacity(0.65))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3.5)
                                .background(service.draftFlagged ? Color.orange.opacity(0.18) : Color.white.opacity(0.05))
                                .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                            
                            // Target List Selector Menu
                            Menu {
                                ForEach(service.lists) { list in
                                    Button {
                                        service.draftListId = list.id
                                    } label: {
                                        HStack {
                                            Circle().fill(list.color).frame(width: 8, height: 8)
                                            Text(list.title)
                                        }
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(currentDraftListColor)
                                        .frame(width: 6, height: 6)
                                    Text(currentDraftListTitle)
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .lineLimit(1)
                                }
                                .foregroundColor(.white.opacity(0.85))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3.5)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(5)
                            }
                            .menuStyle(.borderlessButton)
                            
                            Spacer()
                            
                            // Search Bar
                            HStack(spacing: 4) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 9.5))
                                    .foregroundColor(.white.opacity(0.4))
                                TextField("Search...", text: $service.searchQuery)
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 10.5, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(width: 90)
                                if !service.searchQuery.isEmpty {
                                    Button { service.searchQuery = "" } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 9))
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3.5)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(5)
                        }
                    }
                    
                    // Main Content Feed
                    ZStack {
                        if service.authStatus == .notDetermined {
                            // Onboarding Screen
                            VStack(spacing: 12) {
                                Spacer()
                                ZStack {
                                    Circle()
                                        .fill(Color(red: 0.15, green: 0.82, blue: 1.0).opacity(0.18))
                                        .frame(width: 56, height: 56)
                                    Image(systemName: "checklist")
                                        .font(.system(size: 28))
                                        .foregroundColor(Color(red: 0.15, green: 0.82, blue: 1.0))
                                }
                                
                                Text("Connect Apple Reminders")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text("Sync your tasks, iCloud lists, and reminders directly into the notch. NotchPet asks for macOS Reminders permission to keep everything up to date in real time.")
                                    .font(.system(size: 10.5))
                                    .foregroundColor(.white.opacity(0.65))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                                
                                Button {
                                    service.requestAccess()
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 12, weight: .bold))
                                        Text("CONNECT APPLE REMINDERS")
                                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    }
                                    .foregroundColor(.black)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 18)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(red: 0.15, green: 0.82, blue: 1.0), Color(red: 0.20, green: 0.65, blue: 1.0)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .cornerRadius(8)
                                    .shadow(color: Color.cyan.opacity(0.4), radius: 6, y: 2)
                                }
                                .buttonStyle(.plain)
                                .padding(.top, 4)
                                
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if service.authStatus == .denied || service.authStatus == .restricted {
                            // Permission Denied Screen
                            VStack(spacing: 12) {
                                Spacer()
                                ZStack {
                                    Circle()
                                        .fill(Color.orange.opacity(0.18))
                                        .frame(width: 56, height: 56)
                                    Image(systemName: "lock.shield.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.orange)
                                }
                                
                                Text("Reminders Access Required")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text("NotchPet needs permission to access Apple Reminders so you can view, add, and complete your tasks. Please enable Reminders access in macOS System Settings.")
                                    .font(.system(size: 10.5))
                                    .foregroundColor(.white.opacity(0.65))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                                
                                HStack(spacing: 10) {
                                    Button {
                                        service.openSystemSettingsForReminders()
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: "gearshape.fill")
                                                .font(.system(size: 11))
                                            Text("Open System Settings")
                                                .font(.system(size: 11, weight: .bold))
                                        }
                                        .foregroundColor(.black)
                                        .padding(.vertical, 7)
                                        .padding(.horizontal, 16)
                                        .background(Color.yellow)
                                        .cornerRadius(7)
                                    }
                                    .buttonStyle(.plain)
                                    
                                    Button {
                                        service.checkCurrentAuthorizationStatus()
                                        if service.authStatus == .authorized {
                                            service.fetchRemindersAndLists()
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "arrow.clockwise")
                                                .font(.system(size: 10.5))
                                            Text("Check Again")
                                                .font(.system(size: 11, weight: .bold))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.vertical, 7)
                                        .padding(.horizontal, 14)
                                        .background(Color.white.opacity(0.12))
                                        .cornerRadius(7)
                                    }
                                    .buttonStyle(.plain)
                                }
                                
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if service.filteredReminders.isEmpty {
                            // Clean Empty Feed State
                            VStack(spacing: 8) {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(activeHeaderColor.opacity(0.4))
                                
                                Text("No Reminders in \(activeHeaderTitle)")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Text("All clear! Type in the bar above and press Return to add a reminder.")
                                    .font(.system(size: 10.5))
                                    .foregroundColor(.white.opacity(0.45))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 30)
                                
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            // Spacious, Uncluttered Task List
                            ScrollView(.vertical, showsIndicators: false) {
                                LazyVStack(spacing: 6) {
                                    ForEach(service.filteredReminders) { item in
                                        appleReminderRow(item: item)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(12)
                .frame(width: 574, height: 350)
                .background(Color.black.opacity(0.50))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [activeHeaderColor.opacity(0.5), Color.white.opacity(0.10)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.0
                        )
                )
            }
            .frame(width: 856, height: 350)
            
            // Slide-over Reminder Detail Inspector
            if let editing = editingReminder {
                ReminderInspectorView(
                    item: editing,
                    onSave: { updated in
                        service.updateReminder(
                            id: updated.id,
                            title: updated.title,
                            notes: updated.notes,
                            url: updated.url,
                            dueDate: updated.dueDate,
                            hasTime: updated.hasTime,
                            priority: updated.priority,
                            isFlagged: updated.isFlagged,
                            listId: updated.listId,
                            locationTitle: updated.locationTitle
                        )
                        editingReminder = nil
                    },
                    onDelete: { id in
                        service.deleteReminder(id: id)
                        editingReminder = nil
                    },
                    onClose: {
                        editingReminder = nil
                    }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .zIndex(100)
            }
        }
        .onAppear {
            service.checkCurrentAuthorizationStatus()
            if service.authStatus == .authorized {
                service.fetchRemindersAndLists()
            }
        }
    }
    
    private var draftDueDateLabel: String {
        guard service.draftHasDate else { return "Date & Time" }
        let cal = Calendar.current
        let timeStr = service.draftHasTime ? ", " + DateFormatter.localizedString(from: service.draftDueTime, dateStyle: .none, timeStyle: .short) : ""
        if cal.isDateInToday(service.draftDueDate) {
            return "Today\(timeStr)"
        } else if cal.isDateInTomorrow(service.draftDueDate) {
            return "Tomorrow\(timeStr)"
        } else {
            let df = DateFormatter()
            df.dateFormat = "d MMM"
            return df.string(from: service.draftDueDate) + timeStr
        }
    }
    
    private var currentDraftListTitle: String {
        let targetId = service.draftListId ?? service.selectedListId
        if let id = targetId, let l = service.lists.first(where: { $0.id == id }) {
            return l.title
        }
        return service.lists.first?.title ?? "List"
    }
    
    private var currentDraftListColor: Color {
        let targetId = service.draftListId ?? service.selectedListId
        if let id = targetId, let l = service.lists.first(where: { $0.id == id }) {
            return l.color
        }
        return .cyan
    }
    
    private func submitNewReminder() {
        service.submitDraftReminder()
    }
    
    // MARK: - Smart Filter Card Builder
    @ViewBuilder
    private func smartFilterCard(filter: AppleRemindersService.SmartFilter) -> some View {
        let isSelected = service.selectedListId == nil && service.selectedFilter == filter
        let count = service.countForFilter(filter)
        
        Button {
            withAnimation(.spring(response: 0.22)) {
                service.selectedListId = nil
                service.selectedFilter = filter
            }
        } label: {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isSelected ? filter.color : filter.color.opacity(0.20))
                        .frame(width: 22, height: 22)
                    Image(systemName: filter.icon)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isSelected ? .black : filter.color)
                }
                
                Text(filter.rawValue)
                    .font(.system(size: 11, weight: isSelected ? .heavy : .bold, design: .rounded))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.85))
                    .lineLimit(1)
                
                Spacer(minLength: 0)
                
                Text("\(count)")
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundColor(isSelected ? .white : filter.color)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    if isSelected {
                        LinearGradient(
                            colors: [filter.color.opacity(0.35), filter.color.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Color.white.opacity(0.04)
                    }
                }
            )
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? filter.color : Color.white.opacity(0.08), lineWidth: isSelected ? 1.4 : 0.8)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Native Apple Reminders Row Builder
    @ViewBuilder
    private func appleReminderRow(item: AppleReminderItem) -> some View {
        HStack(spacing: 10) {
            // Interactive Completion Checkbox
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    service.toggleCompletion(id: item.id)
                }
            } label: {
                ZStack {
                    Circle()
                        .stroke(item.isCompleted ? Color.green : item.listColor.opacity(0.8), lineWidth: 1.8)
                        .frame(width: 18, height: 18)
                    
                    if item.isCompleted {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 12, height: 12)
                        Image(systemName: "checkmark")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            // Title & Rich Metadata
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if !item.prioritySymbol.isEmpty {
                        Text(item.prioritySymbol)
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(.red)
                    }
                    
                    Text(item.title)
                        .font(.system(size: 12, weight: item.isCompleted ? .regular : .bold, design: .rounded))
                        .foregroundColor(item.isCompleted ? .white.opacity(0.35) : .white)
                        .strikethrough(item.isCompleted, color: .white.opacity(0.35))
                        .lineLimit(1)
                    
                    if item.isFlagged {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 9.5))
                            .foregroundColor(.orange)
                    }
                }
                
                HStack(spacing: 8) {
                    if !item.formattedDueDate.isEmpty {
                        HStack(spacing: 3) {
                            Image(systemName: "calendar")
                                .font(.system(size: 9))
                            Text(item.formattedDueDate)
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(item.isOverdue ? Color.red : (item.isCompleted ? .white.opacity(0.3) : item.listColor))
                    }
                    
                    if !item.locationTitle.isEmpty {
                        HStack(spacing: 3) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 8.5))
                            Text(item.locationTitle)
                                .font(.system(size: 9.5, design: .rounded))
                        }
                        .foregroundColor(.blue.opacity(0.85))
                    }
                    
                    if service.selectedListId == nil && !item.listTitle.isEmpty {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(item.listColor)
                                .frame(width: 5, height: 5)
                            Text(item.listTitle)
                                .font(.system(size: 9.5, design: .rounded))
                                .foregroundColor(.white.opacity(0.60))
                        }
                    }
                    
                    if !item.tags.isEmpty {
                        ForEach(item.tags.prefix(2), id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.cyan.opacity(0.8))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.cyan.opacity(0.12))
                                .cornerRadius(3)
                        }
                    }
                    
                    if !item.notes.isEmpty {
                        Text("• \(item.notes)")
                            .font(.system(size: 9.5))
                            .foregroundColor(.white.opacity(0.45))
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            // Action Buttons (Info inspector, Flag, Trash)
            HStack(spacing: 4) {
                // Info / Edit button
                Button {
                    editingReminder = item
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.6))
                        .frame(width: 22, height: 22)
                        .background(Color.white.opacity(0.06))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Edit Details (Date, Time, Location, Priority)")
                
                Button {
                    service.toggleFlag(id: item.id)
                } label: {
                    Image(systemName: item.isFlagged ? "flag.fill" : "flag")
                        .font(.system(size: 10.5))
                        .foregroundColor(item.isFlagged ? .orange : .white.opacity(0.45))
                        .frame(width: 22, height: 22)
                        .background(Color.white.opacity(0.06))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Toggle Flag")
                
                Button {
                    service.deleteReminder(id: item.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 10.5))
                        .foregroundColor(.red.opacity(0.65))
                        .frame(width: 22, height: 22)
                        .background(Color.red.opacity(0.10))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Delete Reminder from Apple Reminders")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 9)
                .fill(item.isCompleted ? Color.white.opacity(0.02) : Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9)
                .stroke(item.isCompleted ? Color.white.opacity(0.04) : (item.isFlagged ? Color.orange.opacity(0.3) : Color.white.opacity(0.08)), lineWidth: 0.8)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            editingReminder = item
        }
    }
}

// MARK: - Native Apple Reminders Inspector Detail Modal
struct ReminderInspectorView: View {
    @ObservedObject private var service = AppleRemindersService.shared
    
    @State private var title: String
    @State private var notes: String
    @State private var url: String
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var hasTime: Bool
    @State private var priority: Int
    @State private var isFlagged: Bool
    @State private var selectedListId: String
    @State private var locationTitle: String
    
    let reminderId: String
    let onSave: (AppleReminderItem) -> Void
    let onDelete: (String) -> Void
    let onClose: () -> Void
    
    init(
        item: AppleReminderItem,
        onSave: @escaping (AppleReminderItem) -> Void,
        onDelete: @escaping (String) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.reminderId = item.id
        self._title = State(initialValue: item.title)
        self._notes = State(initialValue: item.notes)
        self._url = State(initialValue: item.url)
        self._hasDueDate = State(initialValue: item.dueDate != nil)
        self._dueDate = State(initialValue: item.dueDate ?? Date())
        self._hasTime = State(initialValue: item.hasTime)
        self._priority = State(initialValue: item.priority)
        self._isFlagged = State(initialValue: item.isFlagged)
        self._selectedListId = State(initialValue: item.listId)
        self._locationTitle = State(initialValue: item.locationTitle)
        self.onSave = onSave
        self.onDelete = onDelete
        self.onClose = onClose
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .onTapGesture {
                    saveAndClose()
                }
            
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.cyan)
                        Text("REMINDER DETAILS")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Button {
                        onDelete(reminderId)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                                .font(.system(size: 10))
                            Text("Delete")
                                .font(.system(size: 10.5, weight: .bold))
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.12))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        saveAndClose()
                    } label: {
                        Text("Done")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 5)
                            .background(Color.cyan)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
                
                Divider().background(Color.white.opacity(0.15))
                
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 12) {
                        // Title
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TITLE")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                            TextField("Reminder Title", text: $title)
                                .textFieldStyle(.plain)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                        }
                        
                        // Notes & URL
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NOTES & URL")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                            
                            TextField("Add notes, hashtags (#tag)...", text: $notes)
                                .textFieldStyle(.plain)
                                .font(.system(size: 11.5, design: .rounded))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                            
                            TextField("URL (e.g. https://...)", text: $url)
                                .textFieldStyle(.plain)
                                .font(.system(size: 11.5, design: .rounded))
                                .foregroundColor(.cyan)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                        }
                        
                        // List Assignment
                        VStack(alignment: .leading, spacing: 4) {
                            Text("LIST")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                            
                            Menu {
                                ForEach(service.lists) { l in
                                    Button(l.title) {
                                        selectedListId = l.id
                                    }
                                }
                            } label: {
                                HStack {
                                    if let currentList = service.lists.first(where: { $0.id == selectedListId }) {
                                        Circle().fill(currentList.color).frame(width: 8, height: 8)
                                        Text(currentList.title)
                                            .font(.system(size: 11.5, weight: .bold))
                                    } else {
                                        Text("Select List")
                                            .font(.system(size: 11.5))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 9))
                                }
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                            }
                            .menuStyle(.borderlessButton)
                        }
                        
                        // Date & Time
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Toggle(isOn: $hasDueDate) {
                                    Text("On a Day")
                                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                                .toggleStyle(.switch)
                                
                                Spacer()
                                
                                if hasDueDate {
                                    DatePicker("", selection: $dueDate, displayedComponents: [.date])
                                        .labelsHidden()
                                }
                            }
                            
                            if hasDueDate {
                                HStack {
                                    Toggle(isOn: $hasTime) {
                                        Text("At a Time")
                                            .font(.system(size: 11.5, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                    .toggleStyle(.switch)
                                    
                                    Spacer()
                                    
                                    if hasTime {
                                        DatePicker("", selection: $dueDate, displayedComponents: [.hourAndMinute])
                                            .labelsHidden()
                                    }
                                }
                            }
                        }
                        .padding(10)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(8)
                        
                        // Priority & Flag
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PRIORITY")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Picker("", selection: $priority) {
                                    Text("None").tag(0)
                                    Text("Low (!)").tag(9)
                                    Text("Med (!!)").tag(5)
                                    Text("High (!!!)").tag(1)
                                }
                                .pickerStyle(.segmented)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("FLAG")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Toggle(isOn: $isFlagged) {
                                    HStack(spacing: 4) {
                                        Image(systemName: isFlagged ? "flag.fill" : "flag")
                                            .foregroundColor(isFlagged ? .orange : .white)
                                        Text(isFlagged ? "Flagged" : "No Flag")
                                            .font(.system(size: 11, weight: .bold))
                                    }
                                }
                                .toggleStyle(.button)
                            }
                        }
                        
                        // Location Reminder
                        VStack(alignment: .leading, spacing: 4) {
                            Text("LOCATION REMINDER")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                            
                            TextField("Location label (e.g. Home, Office, Supermarket)", text: $locationTitle)
                                .textFieldStyle(.plain)
                                .font(.system(size: 11.5, design: .rounded))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(18)
            .frame(width: 480, height: 330)
            .background(Color(red: 0.12, green: 0.12, blue: 0.14))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.8), radius: 20)
        }
    }
    
    private func saveAndClose() {
        let finalItem = AppleReminderItem(
            id: reminderId,
            title: title,
            notes: notes,
            url: url,
            isCompleted: false,
            isFlagged: isFlagged,
            dueDate: hasDueDate ? dueDate : nil,
            hasTime: hasDueDate && hasTime,
            priority: priority,
            listId: selectedListId,
            locationTitle: locationTitle
        )
        onSave(finalItem)
    }
}

// MARK: - Custom Date & Time Picker Popover (Inline at Creation)
struct ReminderCustomDatePickerPopover: View {
    @ObservedObject var service: AppleRemindersService
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("SET DATE & TIME")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white)
                }
                Spacer()
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.45))
                }
                .buttonStyle(.plain)
            }
            
            // Quick Presets
            HStack(spacing: 5) {
                presetButton(title: "Today", action: {
                    service.draftHasDate = true
                    service.draftDueDate = Date()
                    service.draftHasTime = true
                    service.draftDueTime = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date()) ?? Date()
                })
                
                presetButton(title: "Tomorrow", action: {
                    let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
                    service.draftHasDate = true
                    service.draftDueDate = tomorrow
                    service.draftHasTime = true
                    service.draftDueTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? Date()
                })
                
                presetButton(title: "Next Week", action: {
                    let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
                    service.draftHasDate = true
                    service.draftDueDate = nextWeek
                    service.draftHasTime = true
                    service.draftDueTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: nextWeek) ?? Date()
                })
                
                Spacer()
                
                Button {
                    service.draftHasDate = false
                    service.draftHasTime = false
                } label: {
                    Text("Clear")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(.red.opacity(0.85))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.red.opacity(0.12))
                        .cornerRadius(5)
                }
                .buttonStyle(.plain)
            }
            
            Divider().background(Color.white.opacity(0.12))
            
            // On a Day Switch
            Toggle(isOn: $service.draftHasDate) {
                HStack(spacing: 5) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                        .foregroundColor(.cyan)
                    Text("On a Day")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            .toggleStyle(SwitchToggleStyle(tint: Color.cyan))
            
            if service.draftHasDate {
                DatePicker(
                    "",
                    selection: $service.draftDueDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .colorScheme(.dark)
                .padding(4)
                .background(Color.white.opacity(0.04))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.cyan.opacity(0.25), lineWidth: 0.8)
                )
            }
            
            // At a Time Switch
            Toggle(isOn: $service.draftHasTime) {
                HStack(spacing: 5) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.orange)
                    Text("At a Specific Time")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            .toggleStyle(SwitchToggleStyle(tint: Color.orange))
            
            if service.draftHasTime {
                HStack {
                    Text("Time:")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                    DatePicker(
                        "",
                        selection: $service.draftDueTime,
                        displayedComponents: [.hourAndMinute]
                    )
                    .labelsHidden()
                    .datePickerStyle(.stepperField)
                    .colorScheme(.dark)
                }
                .padding(6)
                .background(Color.white.opacity(0.04))
                .cornerRadius(7)
            }
            
            // Done Button
            Button {
                isPresented = false
            } label: {
                Text("Done")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.cyan)
                    .cornerRadius(6)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(12)
        .frame(width: 270)
        .background(Color(red: 0.10, green: 0.10, blue: 0.13))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func presetButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color.white.opacity(0.08))
                .cornerRadius(5)
        }
        .buttonStyle(.plain)
    }
}
