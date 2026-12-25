import SwiftUI
import AppKit

public struct CalendarTabView: View {
    @StateObject private var locationService = LocationService.shared
    @StateObject private var taskManager = CalendarTaskManager.shared
    
    @State private var currentMonthDate = Date()
    @State private var selectedDate = Date()
    @State private var radarRotation: Double = 0.0
    @State private var pulseDanger: Bool = false
    @State private var newMissionText: String = ""
    
    private let calendar = Calendar.current
    private let today = Date()
    
    public init() {}
    
    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonthDate).uppercased()
    }
    
    public var body: some View {
        VStack(spacing: 6) {
            // MARK: - Top Section: Radar (Left) + Integrated Calendar & Patrol Logs (Right)
            HStack(spacing: 12) {
                // Column 1: Spidey-sense Radar (270 pt x 280 pt)
                SpideySenseRadarCard(
                    locationService: locationService,
                    radarRotation: $radarRotation,
                    pulseDanger: $pulseDanger
                )
                .frame(width: 270, height: 280)
                
                // Column 2: Multiverse Calendar with integrated Patrol Logs (566 pt x 280 pt)
                MultiverseCalendarAndPatrolCard(
                    monthTitle: monthYearTitle,
                    today: today,
                    selectedDate: $selectedDate,
                    currentMonthDate: $currentMonthDate,
                    taskManager: taskManager,
                    newMissionText: $newMissionText,
                    onPreviousMonth: {
                        if let prev = calendar.date(byAdding: .month, value: -1, to: currentMonthDate) {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                currentMonthDate = prev
                            }
                        }
                    },
                    onNextMonth: {
                        if let next = calendar.date(byAdding: .month, value: 1, to: currentMonthDate) {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                currentMonthDate = next
                            }
                        }
                    },
                    onJumpToToday: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            currentMonthDate = today
                            selectedDate = today
                        }
                    }
                )
                .frame(width: 566, height: 280)
            }
            .frame(width: 848)
            
            // MARK: - Bottom Section: Spider Quick Launch Apps Single Line Bar (848 pt x 54 pt)
            SpideyAppsSingleLineBar()
                .frame(width: 848, height: 54)
        }
        .padding(.top, 4)
        .padding(.bottom, 2)
        .frame(width: 856, height: 350)
        .onAppear {
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                radarRotation = 360.0
            }
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) {
                pulseDanger = true
            }
        }
    }
}

// MARK: - 1. Spidey-Sense Radar Card (280 pt x 286 pt)

struct SpideySenseRadarCard: View {
    @ObservedObject var locationService: LocationService
    @Binding var radarRotation: Double
    @Binding var pulseDanger: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            // Card Header
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.red)
                    Text("SPIDEY-SENSE RADAR")
                        .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Text(locationService.coordinatesText)
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.cyan.opacity(0.90))
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            
            Spacer(minLength: 0)
            
            // Circular Holographic Radar Screen
            ZStack {
                Circle()
                    .fill(Color(red: 0.02, green: 0.05, blue: 0.10).opacity(0.95))
                    .frame(width: 140, height: 140)
                    .overlay(Circle().stroke(Color.cyan.opacity(0.35), lineWidth: 1.0))
                
                BlueprintStreetGridView()
                    .frame(width: 140, height: 140)
                    .clipShape(Circle())
                    .opacity(0.55)
                
                Circle()
                    .stroke(Color.cyan.opacity(0.18), lineWidth: 0.8)
                    .frame(width: 95, height: 95)
                Circle()
                    .stroke(Color.cyan.opacity(0.22), lineWidth: 0.8)
                    .frame(width: 50, height: 50)
                
                // Axis Crosshairs
                Rectangle()
                    .fill(Color.cyan.opacity(0.25))
                    .frame(width: 140, height: 0.7)
                Rectangle()
                    .fill(Color.cyan.opacity(0.25))
                    .frame(width: 0.7, height: 140)
                
                // Rotating Scanner Beam
                Circle()
                    .fill(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                Color.clear,
                                Color.clear,
                                Color.cyan.opacity(0.04),
                                Color.cyan.opacity(0.50)
                            ]),
                            center: .center
                        )
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(radarRotation))
                
                // Discovered Connected Devices on Radar
                ForEach(0..<locationService.devices.count, id: \.self) { idx in
                    let dev = locationService.devices[idx]
                    let isSelected = locationService.selectedDeviceIndex == idx
                    let bx = CGFloat(dev.radarX) * 0.90
                    let by = CGFloat(dev.radarY) * 0.90
                    
                    ZStack {
                        if isSelected {
                            Circle()
                                .stroke(Color.green, lineWidth: 1.2)
                                .frame(width: 12, height: 12)
                        }
                        Circle()
                            .fill(dev.isConnected ? Color.green : Color.cyan)
                            .frame(width: isSelected ? 5.5 : 4.5, height: isSelected ? 5.5 : 4.5)
                    }
                    .offset(x: bx, y: by)
                }
                
                // Anomaly Hazard Blips
                RadarHazardBlip(x: -30, y: -22, isPulsing: pulseDanger)
                RadarHazardBlip(x: 34, y: -16, isPulsing: pulseDanger)
                RadarHazardBlip(x: -12, y: 30, isPulsing: pulseDanger)
                
                // Center Hub Pointer (MacBook Pro Beacon)
                Image(systemName: "location.north.fill")
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(Color(red: 0.0, green: 0.88, blue: 1.0))
                    .shadow(color: Color.cyan, radius: 4)
                
                // Compass N Marker
                VStack {
                    Text("N")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(Color.cyan.opacity(0.85))
                        .padding(.top, 3)
                    Spacer()
                }
                .frame(width: 140, height: 140)
            }
            .frame(width: 140, height: 140)
            
            Spacer(minLength: 0)
            
            // Bottom Location & Devices Deck
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 4.5, height: 4.5)
                    Text("LOCATION:")
                        .font(.system(size: 8.5, weight: .heavy))
                        .foregroundColor(Color.red)
                    Text(locationService.userLocation)
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundColor(.white.opacity(0.95))
                        .lineLimit(1)
                    Spacer()
                }
                
                // Discovered Real Apple Devices (Clickable)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(locationService.devices.indices, id: \.self) { idx in
                            let dev = locationService.devices[idx]
                            let isSel = locationService.selectedDeviceIndex == idx
                            Button {
                                withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                                    locationService.selectedDeviceIndex = idx
                                }
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: dev.icon)
                                        .font(.system(size: 8.5))
                                    Text(dev.name)
                                        .font(.system(size: 8.5, weight: .bold))
                                    Circle()
                                        .fill(dev.isConnected ? Color.green : Color.orange)
                                        .frame(width: 4, height: 4)
                                }
                                .foregroundColor(isSel ? .white : .white.opacity(0.85))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    isSel
                                    ? LinearGradient(colors: [Color.cyan.opacity(0.35), Color.blue.opacity(0.20)], startPoint: .top, endPoint: .bottom)
                                    : LinearGradient(colors: [Color.white.opacity(0.06), Color.white.opacity(0.03)], startPoint: .top, endPoint: .bottom)
                                )
                                .cornerRadius(5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(isSel ? Color.cyan.opacity(0.7) : Color.white.opacity(0.08), lineWidth: 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 1)
                    .padding(.vertical, 1)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .background(Color(red: 0.04, green: 0.04, blue: 0.07).opacity(0.88))
        .background(.ultraThinMaterial.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.25), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
}

// MARK: - 2. Multiverse Calendar & Patrol Logs Card (582 pt x 286 pt)

struct MultiverseCalendarAndPatrolCard: View {
    let monthTitle: String
    let today: Date
    @Binding var selectedDate: Date
    @Binding var currentMonthDate: Date
    @ObservedObject var taskManager: CalendarTaskManager
    @Binding var newMissionText: String
    
    let onPreviousMonth: () -> Void
    let onNextMonth: () -> Void
    let onJumpToToday: () -> Void
    
    private let calendar = Calendar.current
    private let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    
    private var formattedSelectedDate: String {
        let df = DateFormatter()
        df.dateFormat = "EEE, d MMM"
        return df.string(from: selectedDate).uppercased()
    }
    
    private var dateMissions: [SpideyMissionItem] {
        taskManager.missionsForDate(selectedDate)
    }
    
    private var gridDays: [CalendarGridDay] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonthDate),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        var days: [CalendarGridDay] = []
        var currentDate = firstWeek.start
        
        while currentDate < monthInterval.start {
            let dayNum = calendar.component(.day, from: currentDate)
            days.append(CalendarGridDay(
                id: "prev-\(dayNum)-\(currentDate.timeIntervalSince1970)",
                date: currentDate,
                isCurrentMonth: false,
                dayNumber: dayNum
            ))
            guard let next = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = next
        }
        
        var mDate = monthInterval.start
        while mDate < monthInterval.end {
            let dayNum = calendar.component(.day, from: mDate)
            days.append(CalendarGridDay(
                id: "curr-\(dayNum)-\(mDate.timeIntervalSince1970)",
                date: mDate,
                isCurrentMonth: true,
                dayNumber: dayNum
            ))
            guard let next = calendar.date(byAdding: .day, value: 1, to: mDate) else { break }
            mDate = next
        }
        
        let remainder = days.count % 7
        if remainder != 0 {
            let trailingCount = 7 - remainder
            let lastDay = monthInterval.end
            for offset in 0..<trailingCount {
                if let nextDate = calendar.date(byAdding: .day, value: offset, to: lastDay) {
                    let dayNum = calendar.component(.day, from: nextDate)
                    days.append(CalendarGridDay(
                        id: "next-\(dayNum)-\(nextDate.timeIntervalSince1970)",
                        date: nextDate,
                        isCurrentMonth: false,
                        dayNumber: dayNum
                    ))
                }
            }
        }
        
        return days
    }
    
    var body: some View {
        HStack(spacing: 6) {
            // SUB-COLUMN 1: Calendar Grid (268 pt)
            VStack(spacing: 6) {
                // Header Row
                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color.cyan)
                        Text("CALENDAR")
                            .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.cyan)
                    }
                    
                    Spacer()
                    
                    Button(action: onJumpToToday) {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 4, height: 4)
                            Text("TODAY")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(Color.red.opacity(0.20))
                        .cornerRadius(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.red.opacity(0.45), lineWidth: 0.8)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
                .padding(.top, 4)
                
                // Month Navigation Row
                HStack {
                    Button(action: onPreviousMonth) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color.cyan)
                            .frame(width: 20, height: 18)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    Text(monthTitle)
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: onNextMonth) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color.cyan)
                            .frame(width: 20, height: 18)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 4)
                
                // Weekday Header
                HStack(spacing: 0) {
                    ForEach(weekdays.indices, id: \.self) { i in
                        Text(weekdays[i])
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(i == 0 || i == 6 ? Color.red.opacity(0.85) : Color.white.opacity(0.50))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 2)
                
                // Month Days Grid (Fixed Height)
                let cols = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
                LazyVGrid(columns: cols, spacing: 2) {
                    ForEach(gridDays) { day in
                        let isSelected = calendar.isDate(day.date, inSameDayAs: selectedDate)
                        let isToday = calendar.isDate(day.date, inSameDayAs: today)
                        let status = taskManager.missionStatus(for: day.date)
                        let hasMissions = status.hasCompleted || status.hasPending
                        
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedDate = day.date
                            }
                        } label: {
                            ZStack {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.cyan.opacity(0.40), Color.blue.opacity(0.30)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                .stroke(Color.cyan, lineWidth: 1.0)
                                        )
                                } else if isToday {
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(Color.red.opacity(0.20))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                .stroke(Color.red.opacity(0.70), lineWidth: 0.8)
                                        )
                                }
                                
                                Text("\(day.dayNumber)")
                                    .font(.system(size: 9.5, weight: isSelected || isToday ? .heavy : .medium))
                                    .foregroundColor(
                                        isSelected ? .white :
                                        (day.isCurrentMonth ? (isToday ? Color.red : .white.opacity(0.90)) : .white.opacity(0.25))
                                    )
                                
                                // Two-Color Mission Dots: Green for completed, Orange/Amber for pending
                                if hasMissions {
                                    VStack {
                                        Spacer()
                                        HStack(spacing: 2) {
                                            if status.hasCompleted {
                                                Circle()
                                                    .fill(Color.green)
                                                    .frame(width: 3.2, height: 3.2)
                                                    .shadow(color: Color.green.opacity(0.85), radius: 2)
                                            }
                                            if status.hasPending {
                                                Circle()
                                                    .fill(Color(red: 1.0, green: 0.65, blue: 0.15))
                                                    .frame(width: 3.2, height: 3.2)
                                                    .shadow(color: Color.orange.opacity(0.85), radius: 2)
                                            }
                                        }
                                        .padding(.bottom, 2)
                                    }
                                }
                            }
                            .frame(height: 24)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Spider-Man Patrol Readiness & Day Telemetry Box (Fills empty space beneath dates)
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 4) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(Color.cyan)
                        Text("PATROL READINESS")
                            .font(.system(size: 8, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.cyan)
                        Spacer()
                        let dayMissions = dateMissions
                        let doneCount = dayMissions.filter { $0.isCompleted }.count
                        let totalCount = dayMissions.count
                        Text(totalCount > 0 ? "\(doneCount)/\(totalCount) OBJECTIVES" : "SECTOR SECURE")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(totalCount > 0 ? (doneCount == totalCount ? .green : .cyan) : .white.opacity(0.55))
                    }
                    
                    let dayMissions = dateMissions
                    let doneCount = dayMissions.filter { $0.isCompleted }.count
                    let totalCount = dayMissions.count
                    let progress = totalCount > 0 ? CGFloat(doneCount) / CGFloat(totalCount) : 1.0
                    
                    // Progress Bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.white.opacity(0.08))
                            RoundedRectangle(cornerRadius: 3)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.cyan, Color.green],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(0, min(geo.size.width, geo.size.width * progress)))
                        }
                    }
                    .frame(height: 5)
                    
                    HStack(spacing: 5) {
                        // Quick badge 1: Done
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 8.5))
                                .foregroundColor(.green)
                            Text("\(doneCount) Cleared")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .fixedSize()
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2.5)
                        .background(Color.green.opacity(0.14))
                        .cornerRadius(5)
                        
                        // Quick badge 2: Pending
                        let pendingCount = totalCount - doneCount
                        HStack(spacing: 3) {
                            Image(systemName: "clock.badge.exclamationmark.fill")
                                .font(.system(size: 8.5))
                                .foregroundColor(Color(red: 1.0, green: 0.65, blue: 0.15))
                            Text("\(pendingCount) Pending")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .fixedSize()
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2.5)
                        .background(Color.orange.opacity(0.14))
                        .cornerRadius(5)
                        
                        Spacer(minLength: 2)
                        
                        // Launch Apple Calendar button
                        Button {
                            if let url = URL(string: "calshow://") {
                                NSWorkspace.shared.open(url)
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "arrow.up.forward.app")
                                    .font(.system(size: 8.5))
                                Text("CALENDAR")
                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            }
                            .fixedSize()
                            .foregroundColor(Color.cyan)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2.5)
                            .background(Color.cyan.opacity(0.14))
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(6)
                .background(Color.black.opacity(0.35))
                .cornerRadius(7)
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
                )
                .padding(.horizontal, 4)
                .padding(.top, 4)
            }
            .frame(width: 268)
            .padding(.vertical, 4)
            
            // Subtle Vertical Divider
            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 1)
                .padding(.vertical, 8)
            
            // SUB-COLUMN 2: Date Patrol Logs (264 pt)
            VStack(alignment: .leading, spacing: 6) {
                // Header
                HStack(spacing: 5) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.red)
                    Text("PATROL LOGS")
                        .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(formattedSelectedDate)
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.cyan)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.12))
                        .cornerRadius(4)
                }
                .padding(.top, 4)
                
                // Mission Items List
                ScrollView(.vertical, showsIndicators: false) {
                    if dateMissions.isEmpty {
                        VStack(spacing: 4) {
                            Spacer().frame(height: 30)
                            Image(systemName: "note.text.badge.plus")
                                .font(.system(size: 18))
                                .foregroundColor(.white.opacity(0.25))
                            Text("No logs for \(formattedSelectedDate)")
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundColor(.white.opacity(0.50))
                            Text("Type below to log patrol task")
                                .font(.system(size: 8.5))
                                .foregroundColor(.white.opacity(0.30))
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(spacing: 4) {
                            ForEach(dateMissions) { mission in
                                HStack(spacing: 6) {
                                    // Checkbox Toggle
                                    Button {
                                        taskManager.toggleMission(id: mission.id)
                                    } label: {
                                        Image(systemName: mission.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(mission.isCompleted ? Color.green : Color.white.opacity(0.40))
                                    }
                                    .buttonStyle(.plain)
                                    
                                    // Mission Title
                                    Text(mission.title)
                                        .font(.system(size: 9.5, weight: .medium))
                                        .foregroundColor(mission.isCompleted ? .white.opacity(0.40) : .white)
                                        .strikethrough(mission.isCompleted, color: Color.white.opacity(0.40))
                                        .lineLimit(1)
                                    
                                    Spacer()
                                    
                                    // Delete Mission Button
                                    Button {
                                        taskManager.deleteMission(id: mission.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.system(size: 9))
                                            .foregroundColor(Color.red.opacity(0.60))
                                    }
                                    .buttonStyle(.plain)
                                    .help("Delete task")
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3.5)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(5)
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity)
                
                // Add Mission Input Bar
                HStack(spacing: 5) {
                    Image(systemName: "plus")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundColor(Color.cyan)
                        .padding(.leading, 5)
                    
                    TextField("Add patrol memo...", text: $newMissionText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(.white)
                        .onSubmit {
                            submitMission()
                        }
                    
                    Button {
                        submitMission()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(newMissionText.trimmingCharacters(in: .whitespaces).isEmpty ? Color.white.opacity(0.20) : Color.cyan)
                    }
                    .buttonStyle(.plain)
                    .disabled(newMissionText.trimmingCharacters(in: .whitespaces).isEmpty)
                    .padding(.trailing, 4)
                }
                .frame(height: 22)
                .background(Color.white.opacity(0.06))
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(newMissionText.isEmpty ? Color.white.opacity(0.10) : Color.cyan.opacity(0.60), lineWidth: 0.8)
                )
                .padding(.bottom, 4)
            }
            .frame(width: 264)
            .padding(.vertical, 4)
        }
        .padding(8)
        .background(Color(red: 0.04, green: 0.04, blue: 0.07).opacity(0.88))
        .background(.ultraThinMaterial.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.25), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
    
    private func submitMission() {
        let trimmed = newMissionText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        taskManager.addMission(title: trimmed, for: selectedDate)
        newMissionText = ""
    }
}

// MARK: - 3. Spidey Apps Single-Line Bar (874 pt x 56 pt)

struct SpideyAppsSingleLineBar: View {
    @ObservedObject var settings = AppSettings.shared
    
    var body: some View {
        HStack(spacing: 8) {
            // Left Category Badge
            HStack(spacing: 5) {
                Image(systemName: "app.badge.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color.red)
                Text("SPIDEY APPS")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.red.opacity(0.15))
            .cornerRadius(7)
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(Color.red.opacity(0.40), lineWidth: 0.8)
            )
            
            // Single Line Horizontal Scroll of Apps
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(settings.quickLaunchApps) { app in
                        Button {
                            launchApp(app)
                        } label: {
                            HStack(spacing: 6) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(Color.red.opacity(0.20))
                                        .frame(width: 22, height: 22)
                                    Image(systemName: app.iconSystemName)
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(Color.red)
                                }
                                
                                Text(app.name)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white.opacity(0.95))
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4.5)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(7)
                            .overlay(
                                RoundedRectangle(cornerRadius: 7)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
                            )
                        }
                        .buttonStyle(.plain)
                        .help("Launch \(app.name)")
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 2)
            }
            
            Spacer(minLength: 0)
            
            // Trailing Configure Button (Opens Settings directly to Spider Apps tab)
            Button {
                SettingsWindowManager.shared.showSettings()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 9))
                    Text("EDIT")
                        .font(.system(size: 8.5, weight: .bold))
                }
                .foregroundColor(Color.cyan)
                .padding(.horizontal, 8)
                .padding(.vertical, 4.5)
                .background(Color.cyan.opacity(0.12))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.cyan.opacity(0.35), lineWidth: 0.8)
                )
            }
            .buttonStyle(.plain)
            .help("Add or arrange apps in Settings")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(red: 0.04, green: 0.04, blue: 0.07).opacity(0.88))
        .background(.ultraThinMaterial.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.red.opacity(0.40), Color.cyan.opacity(0.30)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 0.9
                )
        )
    }
    
    private func launchApp(_ app: QuickLaunchApp) {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        if let customPath = app.customPath, !customPath.isEmpty {
            proc.arguments = [customPath]
        } else {
            proc.arguments = ["-b", app.bundleIdentifier]
        }
        try? proc.run()
    }
}

// MARK: - Supporting Subviews

struct RadarHazardBlip: View {
    let x: CGFloat
    let y: CGFloat
    let isPulsing: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.red.opacity(0.8), lineWidth: 1.0)
                .frame(width: isPulsing ? 12 : 6, height: isPulsing ? 12 : 6)
                .opacity(isPulsing ? 0.3 : 0.8)
            Circle()
                .fill(Color.red)
                .frame(width: 3.5, height: 3.5)
        }
        .offset(x: x, y: y)
    }
}

struct BlueprintStreetGridView: View {
    var body: some View {
        ZStack {
            Path { path in
                for i in stride(from: 0, through: 140, by: 16) {
                    path.move(to: CGPoint(x: CGFloat(i), y: 0))
                    path.addLine(to: CGPoint(x: CGFloat(i), y: 140))
                    path.move(to: CGPoint(x: 0, y: CGFloat(i)))
                    path.addLine(to: CGPoint(x: 140, y: CGFloat(i)))
                }
            }
            .stroke(Color.cyan.opacity(0.14), lineWidth: 0.5)
        }
        .frame(width: 140, height: 140)
    }
}

struct CalendarGridDay: Identifiable {
    let id: String
    let date: Date
    let isCurrentMonth: Bool
    let dayNumber: Int
}
