import SwiftUI

public struct TimerTabView: View {
    @ObservedObject var petState: PetState
    
    // Custom Time Steppers (Apple Timer style)
    @State private var customHours: Int = 0
    @State private var customMinutes: Int = 25
    @State private var customSeconds: Int = 0
    @State private var isShowingCustomPicker: Bool = false
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    private var totalSeconds: Double {
        Double(max(1, petState.selectedTimerSeconds))
    }
    
    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(totalSeconds - Double(petState.timerRemainingSeconds)) / totalSeconds
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // MARK: - Column 1: Pomodoro & Apple-Style Timer Engine (422 pt x 350 pt)
            VStack(spacing: 8) {
                // Header
                HStack(spacing: 6) {
                    Image(systemName: "timer")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(NotchTab.timer.tintColor)
                    Text("SPIDER-FOCUS TIMER ENGINE")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Circle()
                        .fill(petState.isTimerRunning ? Color.green : Color.orange)
                        .frame(width: 6, height: 6)
                        .shadow(color: petState.isTimerRunning ? Color.green.opacity(0.8) : Color.orange.opacity(0.5), radius: 3)
                }
                
                // Circular Progress Gauge & Large Digital Readout
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.07), lineWidth: 6)
                        .frame(width: 98, height: 98)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(min(1.0, max(0.02, progress))))
                        .stroke(
                            LinearGradient(
                                colors: [NotchTab.timer.tintColor, Color.cyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 98, height: 98)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                    
                    VStack(spacing: 1) {
                        Text(formatDuration(petState.timerRemainingSeconds))
                            .font(.system(size: petState.timerRemainingSeconds >= 3600 ? 18 : 22, weight: .heavy, design: .monospaced))
                            .foregroundColor(.white)
                        
                        Text(petState.isTimerRunning ? "FOCUS ACTIVE" : "READY")
                            .font(.system(size: 7.5, weight: .black, design: .monospaced))
                            .foregroundColor(petState.isTimerRunning ? NotchTab.timer.tintColor : .orange)
                    }
                }
                .padding(.vertical, 1)
                
                // Presets & Futuristic Custom Dial Toggle
                HStack(spacing: 4) {
                    ForEach([5, 15, 25, 45, 60], id: \.self) { mins in
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                petState.setTimerMinutes(mins)
                                customHours = mins / 60
                                customMinutes = mins % 60
                                customSeconds = 0
                                isShowingCustomPicker = false
                            }
                        } label: {
                            Text("\(mins)m")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .foregroundColor(petState.selectedTimerMinutes == mins && !isShowingCustomPicker ? .black : .white.opacity(0.85))
                                .padding(.vertical, 4)
                                .padding(.horizontal, 6.5)
                                .background(petState.selectedTimerMinutes == mins && !isShowingCustomPicker ? NotchTab.timer.tintColor : Color.white.opacity(0.07))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer(minLength: 0)
                    
                    // High-Tech Spider-Verse Custom Button
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                            isShowingCustomPicker.toggle()
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "dial.low.fill")
                                .font(.system(size: 8.5, weight: .bold))
                            Text("CUSTOM")
                                .font(.system(size: 8.5, weight: .black, design: .monospaced))
                            Image(systemName: isShowingCustomPicker ? "chevron.up" : "chevron.down")
                                .font(.system(size: 7, weight: .bold))
                        }
                        .foregroundColor(isShowingCustomPicker ? .black : Color.cyan)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(
                            isShowingCustomPicker ?
                            LinearGradient(colors: [Color.cyan, Color(red: 0.0, green: 0.8, blue: 1.0)], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [Color.cyan.opacity(0.18), Color.blue.opacity(0.12)], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isShowingCustomPicker ? Color.white.opacity(0.6) : Color.cyan.opacity(0.45), lineWidth: 0.9)
                        )
                        .shadow(color: isShowingCustomPicker ? Color.cyan.opacity(0.5) : Color.clear, radius: 4)
                    }
                    .buttonStyle(.plain)
                }
                
                // Futuristic Apple-Clock Style Custom Time Setter
                if isShowingCustomPicker {
                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            // Hours Card
                            timeUnitCard(title: "HR", value: $customHours, max: 23)
                            Text(":")
                                .font(.system(size: 14, weight: .black, design: .monospaced))
                                .foregroundColor(Color.cyan.opacity(0.7))
                            // Minutes Card
                            timeUnitCard(title: "MIN", value: $customMinutes, max: 59)
                            Text(":")
                                .font(.system(size: 14, weight: .black, design: .monospaced))
                                .foregroundColor(Color.cyan.opacity(0.7))
                            // Seconds Card
                            timeUnitCard(title: "SEC", value: $customSeconds, max: 59)
                        }
                        
                        // Quick Increment Pills
                        HStack(spacing: 5) {
                            quickIncrementChip("+5m", deltaMins: 5)
                            quickIncrementChip("+15m", deltaMins: 15)
                            quickIncrementChip("+30m", deltaMins: 30)
                            
                            Spacer()
                            
                            Button {
                                customHours = 0
                                customMinutes = 0
                                customSeconds = 0
                                applyCustomTime()
                            } label: {
                                Text("CLEAR")
                                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(.red.opacity(0.85))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(Color.red.opacity(0.12))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(8)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.cyan.opacity(0.35), lineWidth: 0.9)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
                
                Spacer()
                
                // Play / Pause / Reset Controls
                HStack(spacing: 10) {
                    Button {
                        petState.toggleTimer()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: petState.isTimerRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text(petState.isTimerRunning ? "PAUSE FOCUS" : "START SPRINT")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        }
                        .foregroundColor(.black)
                        .padding(.vertical, 7)
                        .frame(maxWidth: .infinity)
                        .background(NotchTab.timer.tintColor)
                        .cornerRadius(8)
                        .shadow(color: NotchTab.timer.tintColor.opacity(0.4), radius: 4)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        petState.resetTimer()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(8)
                            .background(Color.white.opacity(0.10))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [NotchTab.timer.tintColor.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // MARK: - Column 2: Focus Patrol Logs & Every Session History (422 pt x 350 pt)
            VStack(alignment: .leading, spacing: 8) {
                // Header & Streak Indicator
                HStack(spacing: 6) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("FOCUS PATROL SESSIONS")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("STREAK: \(petState.currentStreakDays)D")
                        .font(.system(size: 8, weight: .black, design: .monospaced))
                        .foregroundColor(Color.cyan)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.12))
                        .clipShape(Capsule())
                    
                    if !petState.focusSessions.isEmpty {
                        Button {
                            petState.clearFocusSessions()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 8.5))
                                .foregroundColor(.white.opacity(0.45))
                        }
                        .buttonStyle(.plain)
                        .help("Clear session log")
                    }
                }
                
                // Current Sprint Mission Input Field
                VStack(alignment: .leading, spacing: 3) {
                    Text("ACTIVE SPRINT TARGET")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.45))
                    
                    HStack(spacing: 6) {
                        Image(systemName: "target")
                            .font(.system(size: 9))
                            .foregroundColor(Color.cyan.opacity(0.8))
                        
                        TextField("Enter focus mission (e.g. Web-Fluid Test)", text: $petState.focusGoalText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(7)
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
                }
                
                // Summary Stat Metrics Strip
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 8.5))
                            .foregroundColor(.orange)
                        Text("\(petState.completedSprintsCount) Sprints")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(6)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "hourglass")
                            .font(.system(size: 8.5))
                            .foregroundColor(NotchTab.timer.tintColor)
                        Text(formatDeepWorkTime(petState.totalDeepWorkSeconds))
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(6)
                    
                    Spacer()
                    
                    Text("\(petState.focusSessions.count) Logged")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                // Detailed Every-Session History Log
                Text("HISTORICAL SPRINT LOGS")
                    .font(.system(size: 7.5, weight: .black, design: .monospaced))
                    .foregroundColor(Color.cyan.opacity(0.85))
                    .padding(.top, 2)
                
                ScrollView(.vertical, showsIndicators: true) {
                    if petState.focusSessions.isEmpty {
                        VStack(spacing: 6) {
                            Spacer(minLength: 25)
                            Image(systemName: "bolt.shield")
                                .font(.system(size: 20))
                                .foregroundColor(.white.opacity(0.2))
                            Text("NO LOGGED SESSIONS YET")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.4))
                            Text("Start and complete a focus sprint to record data.")
                                .font(.system(size: 8))
                                .foregroundColor(.white.opacity(0.25))
                            Spacer(minLength: 25)
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        LazyVStack(spacing: 5) {
                            ForEach(petState.focusSessions) { session in
                                HStack(spacing: 8) {
                                    // Status Badge Icon
                                    ZStack {
                                        Circle()
                                            .fill(NotchTab.timer.tintColor.opacity(0.18))
                                            .frame(width: 22, height: 22)
                                        Image(systemName: "checkmark.seal.fill")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(NotchTab.timer.tintColor)
                                    }
                                    
                                    // Mission Title & Time
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(session.goalTitle)
                                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        
                                        Text(formatSessionTimestamp(session.timestamp))
                                            .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                                            .foregroundColor(.white.opacity(0.45))
                                    }
                                    
                                    Spacer(minLength: 4)
                                    
                                    // Duration Pill Badge
                                    Text(formatSessionDuration(session.durationSeconds))
                                        .font(.system(size: 8.5, weight: .heavy, design: .monospaced))
                                        .foregroundColor(Color.cyan)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2.5)
                                        .background(Color.cyan.opacity(0.12))
                                        .cornerRadius(5)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5)
                                                .stroke(Color.cyan.opacity(0.35), lineWidth: 0.8)
                                        )
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 0.8)
                                )
                            }
                        }
                        .padding(.trailing, 2)
                    }
                }
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.timer.tintColor.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
    }
    
    // MARK: - Time Unit Card with Sleek Increment Controls
    private func timeUnitCard(title: String, value: Binding<Int>, max: Int) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 7, weight: .black, design: .monospaced))
                .foregroundColor(.white.opacity(0.45))
            
            HStack(spacing: 4) {
                Button {
                    if value.wrappedValue > 0 {
                        value.wrappedValue -= 1
                        applyCustomTime()
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 16, height: 16)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Text(String(format: "%02d", value.wrappedValue))
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(width: 24)
                
                Button {
                    if value.wrappedValue < max {
                        value.wrappedValue += 1
                        applyCustomTime()
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 16, height: 16)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Color.black.opacity(0.3))
        .cornerRadius(6)
    }
    
    private func quickIncrementChip(_ label: String, deltaMins: Int) -> some View {
        Button {
            let total = customMinutes + deltaMins
            customHours += total / 60
            customMinutes = total % 60
            applyCustomTime()
        } label: {
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(Color.cyan)
                .padding(.horizontal, 6)
                .padding(.vertical, 2.5)
                .background(Color.cyan.opacity(0.12))
                .cornerRadius(4)
        }
        .buttonStyle(.plain)
    }
    
    private func applyCustomTime() {
        petState.setCustomDuration(hours: customHours, minutes: customMinutes, seconds: customSeconds)
    }
    
    private func formatDuration(_ totalSecs: Int) -> String {
        let hrs = totalSecs / 3600
        let mins = (totalSecs % 3600) / 60
        let secs = totalSecs % 60
        if hrs > 0 {
            return String(format: "%d:%02d:%02d", hrs, mins, secs)
        }
        return String(format: "%02d:%02d", mins, secs)
    }
    
    private func formatDeepWorkTime(_ totalSecs: Int) -> String {
        let hrs = totalSecs / 3600
        let mins = (totalSecs % 3600) / 60
        if hrs > 0 {
            return "\(hrs)h \(mins)m"
        }
        return "\(mins)m"
    }
    
    private func formatSessionDuration(_ totalSecs: Int) -> String {
        let mins = totalSecs / 60
        if mins >= 60 {
            let hrs = mins / 60
            let rem = mins % 60
            return rem > 0 ? "\(hrs)h \(rem)m" : "\(hrs) HR"
        }
        return "\(mins) MIN"
    }
    
    private func formatSessionTimestamp(_ date: Date) -> String {
        let calendar = Calendar.current
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"
        let timeStr = timeFormatter.string(from: date)
        
        if calendar.isDateInToday(date) {
            return "Today • \(timeStr)"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday • \(timeStr)"
        } else {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMM d • "
            return dateFormatter.string(from: date) + timeStr
        }
    }
}
