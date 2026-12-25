import SwiftUI

// MARK: - 1. Dynamic Spider Battery Cell View (Photorealistic 3D Cylinder + Live Dynamic Fill + Spidey Normal & Charging Modes)

// MARK: - 1. Dynamic Spider Battery Cell View (4-State Reference Artwork + Cylindrical 3D X-Axis Roll)

public struct SpiderBatteryCellView: View {
    let percentage: Int
    let isCharging: Bool
    
    @State private var isHovered: Bool = false
    @State private var surgeProgress: CGFloat = 1.0
    @State private var isSurging: Bool = false
    
    public init(percentage: Int, isCharging: Bool) {
        self.percentage = percentage
        self.isCharging = isCharging
    }
    
    private func loadAsset(named name: String) -> NSImage? {
        if let url = Bundle.main.url(forResource: name, withExtension: "png"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        if let resURL = Bundle.main.resourceURL?.appendingPathComponent("\(name).png"),
           let img = NSImage(contentsOf: resURL) {
            return img
        }
        return nil
    }
    
    private func triggerSurge() {
        surgeProgress = 0.0
        isSurging = true
        withAnimation(.easeOut(duration: 0.75)) {
            surgeProgress = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.80) {
            isSurging = false
        }
    }
    
    public var body: some View {
        let w: CGFloat = 44.0
        let h: CGFloat = 23.0
        
        let imageName: String = {
            if isCharging {
                return isHovered ? "spidey_battery_charge_reservoir" : "spidey_battery_charge_pulse"
            } else {
                return isHovered ? "spidey_battery_diagnostic" : "spidey_battery_static"
            }
        }()
        
        HStack(spacing: 6) {
            // Horizontal 3D Spider Battery Cylinder: Cylindrical 3D roll in X-axis ONLY
            ZStack(alignment: .topLeading) {
                if let img = loadAsset(named: imageName) {
                    Image(nsImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: w, height: h)
                } else {
                    RoundedRectangle(cornerRadius: 3.0)
                        .fill(Color(red: 0.85, green: 0.15, blue: 0.20))
                        .frame(width: w, height: h)
                }
                
                // Dynamic Cell Overlays when in Diagnostic or Reservoir mode
                if isHovered && !isCharging {
                    DynamicFuelCellsView(percentage: percentage)
                        .offset(x: 21.6, y: 6.5)
                } else if isHovered && isCharging {
                    DynamicReservoirCellsView(percentage: percentage)
                }
                
                // Plug / Unplug High-Voltage Current Surge Animation (Right-to-Left)
                if isSurging || surgeProgress < 0.99 {
                    BatteryPlugSurgeView(progress: surgeProgress, isCharging: isCharging)
                }
            }
            .frame(width: w, height: h)
            .scaleEffect(isSurging ? 1.05 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isSurging)
            // Cylindrical 3D roll around X-axis only (like rolling a physical cylinder)
            .rotation3DEffect(
                .degrees(isHovered ? 360 : 0),
                axis: (x: 1.0, y: 0.0, z: 0.0),
                perspective: 0.65
            )
            .animation(.spring(response: 0.48, dampingFraction: 0.76), value: isHovered)
            // Fixed steady glow: fixed vibrant cyan when charging, ideal fixed red/amber when not (NO pulsing)
            .shadow(
                color: isCharging
                ? Color.cyan.opacity(0.65)
                : (percentage <= 20 ? Color.orange.opacity(0.50) : Color(red: 0.85, green: 0.15, blue: 0.20).opacity(0.30)),
                radius: isCharging ? 3.5 : 2.0,
                x: 0,
                y: 1
            )
            
            // Battery Percentage: Increased font size (13.5pt) to match battery cylinder; energy icon removed
            Text("\(percentage)%")
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(
                    isCharging
                    ? SpideyColors.electricCyanBright
                    : (percentage <= 20 ? SpideyColors.warningOrange : SpideyColors.crimson)
                )
                .shadow(color: isCharging ? SpideyColors.electricCyan.opacity(0.45) : .clear, radius: 2)
                .lineLimit(1)
                .fixedSize()
        }
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.spring(response: 0.48, dampingFraction: 0.76)) {
                isHovered = hovering
            }
        }
        .onChange(of: isCharging) { _, _ in
            triggerSurge()
        }
        .help(isCharging ? "Spidey Power Core: Turbo Charging (\(percentage)%)" : "Spidey Power Core: Battery (\(percentage)%)")
    }
}

// MARK: - Plug / Unplug Bidirectional High-Voltage Current Surge Animation
struct BatteryPlugSurgeView: View, Animatable {
    var progress: CGFloat
    let isCharging: Bool
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    var body: some View {
        let w: CGFloat = 44.0
        let h: CGFloat = 23.0
        let centerY: CGFloat = h * 0.5 // 11.5 pt
        let pi2 = CGFloat.pi * 2.0
        
        let (headX, tailX, length): (CGFloat, CGFloat, CGFloat) = {
            if isCharging {
                // PLUG IN: Current surges from Right to Left (Positive Terminal -> Battery Core)
                let startX: CGFloat = 42.0
                let endX: CGFloat = -2.0
                let hX = startX - (startX - endX) * min(1.0, progress * 1.20)
                let tX = min(startX, hX + 18.0)
                let len = max(1.0, tX - hX)
                return (hX, tX, len)
            } else {
                // UNPLUG: Current recedes from Left to Right (Battery Core -> Positive Terminal Dissipation)
                let startX: CGFloat = 2.0
                let endX: CGFloat = 46.0
                let hX = startX + (endX - startX) * min(1.0, progress * 1.20)
                let tX = max(startX, hX - 18.0)
                let len = max(1.0, hX - tX)
                return (hX, tX, len)
            }
        }()
        
        let opacity: Double = {
            if progress < 0.12 {
                return Double(progress / 0.12)
            } else if progress > 0.80 {
                return Double(max(0.0, (1.0 - progress) / 0.20))
            } else {
                return 1.0
            }
        }()
        
        let primaryColor = isCharging ? Color.cyan : Color(red: 0.40, green: 0.88, blue: 1.0)
        let secondaryColor = isCharging ? Color(red: 0.35, green: 0.95, blue: 1.0) : Color.orange.opacity(0.85)
        
        ZStack {
            if opacity > 0.02 {
                // 1. Moving Electric Glow Flare Head
                Circle()
                    .fill(Color.white)
                    .frame(width: 3.6, height: 3.6)
                    .shadow(color: primaryColor, radius: 3.5)
                    .position(x: max(1.0, min(43.0, headX)), y: centerY)
                
                // 2. High-Voltage Main Lightning Streamer
                Path { p in
                    p.move(to: CGPoint(x: tailX, y: centerY))
                    let steps = 9
                    for s in 1...steps {
                        let prog = CGFloat(s) / CGFloat(steps)
                        let x = isCharging ? (tailX - length * prog) : (tailX + length * prog)
                        let angle = (prog * 5.0 + progress * 8.0) * pi2
                        let wave = sin(angle) * 1.6 * (1.0 - abs(prog - 0.5) * 0.8)
                        p.addLine(to: CGPoint(x: x, y: centerY + wave))
                    }
                }
                .stroke(Color.white, lineWidth: 0.85)
                .shadow(color: primaryColor, radius: 2.0)
                
                // 3. Random Flayer Branch 1 (Upper Branching Lightning)
                Path { p in
                    let branchStart = isCharging ? (tailX - length * 0.3) : (tailX + length * 0.3)
                    p.move(to: CGPoint(x: branchStart, y: centerY))
                    let steps = 6
                    for s in 1...steps {
                        let prog = CGFloat(s) / CGFloat(steps)
                        let x = isCharging ? (branchStart - (length * 0.7) * prog) : (branchStart + (length * 0.7) * prog)
                        let upward: CGFloat = -prog * 4.2
                        let angle = (prog * 6.0 - progress * 10.0 + 0.5) * pi2
                        let wave = sin(angle) * 1.2
                        p.addLine(to: CGPoint(x: x, y: centerY + upward + wave))
                    }
                }
                .stroke(secondaryColor, lineWidth: 0.6)
                .shadow(color: primaryColor.opacity(0.85), radius: 1.5)
                
                // 4. Random Flayer Branch 2 (Lower Branching Lightning)
                Path { p in
                    let branchStart = isCharging ? (tailX - length * 0.25) : (tailX + length * 0.25)
                    p.move(to: CGPoint(x: branchStart, y: centerY))
                    let steps = 6
                    for s in 1...steps {
                        let prog = CGFloat(s) / CGFloat(steps)
                        let x = isCharging ? (branchStart - (length * 0.75) * prog) : (branchStart + (length * 0.75) * prog)
                        let downward: CGFloat = prog * 4.0
                        let angle = (prog * 5.5 + progress * 9.0 + 0.8) * pi2
                        let wave = cos(angle) * 1.1
                        p.addLine(to: CGPoint(x: x, y: centerY + downward + wave))
                    }
                }
                .stroke(secondaryColor, lineWidth: 0.55)
                .shadow(color: primaryColor.opacity(0.85), radius: 1.5)
                
                // 5. Random Crackle Sparks around the head
                ForEach(0..<4, id: \.self) { sparkIdx in
                    let sparkAngle = Double(sparkIdx) * (.pi / 2.0) + Double(progress * 12.0)
                    let sparkDist: CGFloat = 3.5 + CGFloat(sparkIdx) * 1.0
                    let sparkX = headX + cos(sparkAngle) * sparkDist
                    let sparkY = centerY + sin(sparkAngle) * sparkDist
                    Circle()
                        .fill(Color(red: 0.7, green: 0.95, blue: 1.0))
                        .frame(width: 1.2, height: 1.2)
                        .position(x: max(1.0, min(43.0, sparkX)), y: sparkY)
                }
            }
        }
        .frame(width: w, height: h)
        .opacity(opacity)
    }
}

// MARK: - Dynamic Fuel Cells View (Discharge Passive Diagnostic)
struct DynamicFuelCellsView: View {
    let percentage: Int
    
    var body: some View {
        HStack(spacing: 1.5) {
            ForEach(0..<4, id: \.self) { i in
                let cellBase = CGFloat(i) * 25.0
                let cellPct = max(0.0, min(1.0, (CGFloat(percentage) - cellBase) / 25.0))
                
                ZStack(alignment: .bottom) {
                    // Empty bar with light-white background for discharge percentage
                    Capsule()
                        .fill(Color.white.opacity(0.28))
                        .overlay(Capsule().stroke(Color.white.opacity(0.45), lineWidth: 0.5))
                    
                    // Red bar for charged percentage
                    if cellPct > 0.05 {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.40, blue: 0.45),
                                        Color(red: 0.90, green: 0.12, blue: 0.18)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 9.5 * cellPct)
                            .shadow(color: Color.red.opacity(0.8), radius: 1.2)
                    }
                }
                .frame(width: 2.8, height: 9.5)
            }
        }
    }
}

// MARK: - Dynamic Reservoir Cells View (Turbo Charge Reservoir Saturation + Living Incoming Current Flayers)
struct DynamicReservoirCellsView: View {
    let percentage: Int
    
    var body: some View {
        TimelineView(.animation) { timeline in
            let date = timeline.date.timeIntervalSinceReferenceDate
            let phase = CGFloat(date.truncatingRemainder(dividingBy: 1.2) / 1.2)
            let pi2 = CGFloat.pi * 2.0
            
            // Exact capsule centers from original reference artwork (in 44x23 pt coordinate space):
            let centers: [CGFloat] = [6.92, 11.35, 15.77, 20.20, 24.63, 29.06, 33.48, 36.39]
            let capW: CGFloat = 3.6
            let capH: CGFloat = 11.6
            let capY: CGFloat = 4.8
            let centerY: CGFloat = capY + capH * 0.5 // 10.6 pt
            
            let floatPct = CGFloat(percentage)
            let chargedCapCount = max(0.5, min(8.0, floatPct / 12.5))
            let targetIndex = min(7, max(0, Int(chargedCapCount) - 1))
            let targetX = centers[targetIndex]
            let sourceX: CGFloat = 37.5
            let length = max(1.0, sourceX - (targetX + capW * 0.4))
            
            ZStack(alignment: .topLeading) {
                // 1. Dynamic Capsule Overlays (precisely aligned with the 8 capsules of the original artwork)
                ForEach(0..<8, id: \.self) { i in
                    let center = centers[i]
                    let shouldBeLit = CGFloat(i) < chargedCapCount
                    
                    if !shouldBeLit {
                        // Clean uncharged dark glass capsule cover
                        ZStack {
                            Capsule()
                                .fill(Color(red: 0.08, green: 0.08, blue: 0.10))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(white: 0.35).opacity(0.70),
                                            Color(white: 0.18).opacity(0.88),
                                            Color(white: 0.08).opacity(0.96)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            Capsule()
                                .stroke(Color.white.opacity(0.22), lineWidth: 0.35)
                        }
                        .frame(width: capW, height: capH)
                        .position(x: center, y: centerY)
                    } else if i >= 5 {
                        // Dynamically illuminate additional capsules beyond index 5
                        ZStack {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.white,
                                            Color(red: 0.40, green: 0.95, blue: 1.0),
                                            Color.cyan,
                                            Color(red: 0.0, green: 0.60, blue: 0.95)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .shadow(color: Color.cyan.opacity(0.95), radius: 1.5)
                            Capsule()
                                .stroke(Color.white.opacity(0.70), lineWidth: 0.35)
                        }
                        .frame(width: capW, height: capH)
                        .position(x: center, y: centerY)
                    }
                }
                
                // 2. Living Incoming Current with Random Flayers (matching reference artwork fan shape & sparks)
                if percentage < 98 {
                    let attachX = targetX + capW * 0.4
                    
                    ZStack {
                        // A. Broad outer plasma discharge cone
                        Path { p in
                            p.move(to: CGPoint(x: sourceX, y: centerY))
                            p.addLine(to: CGPoint(x: attachX + 0.5, y: centerY - 4.5))
                            p.addLine(to: CGPoint(x: attachX, y: centerY + 4.5))
                            p.closeSubpath()
                        }
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.cyan.opacity(0.10),
                                    Color(red: 0.1, green: 0.8, blue: 1.0).opacity(0.25),
                                    Color.cyan.opacity(0.02)
                                ],
                                startPoint: .trailing,
                                endPoint: .leading
                            )
                        )
                        .blur(radius: 1.2)
                        
                        // B. Central high-voltage electrical trunk line
                        Path { p in
                            p.move(to: CGPoint(x: sourceX, y: centerY))
                            let steps = 9
                            for s in 1...steps {
                                let prog = CGFloat(s) / CGFloat(steps)
                                let x = sourceX - length * prog
                                let spread: CGFloat = prog * 1.4
                                let angle: CGFloat = (prog * 4.0 + phase) * pi2
                                let wave = sin(angle) * spread
                                p.addLine(to: CGPoint(x: x, y: centerY + wave))
                            }
                        }
                        .stroke(Color.white, lineWidth: 0.8)
                        .shadow(color: Color.cyan, radius: 1.8)
                        
                        // C. Top Random Flayer (Upper branching flare)
                        Path { p in
                            let startOffset = length * 0.15
                            let x0 = sourceX - startOffset
                            p.move(to: CGPoint(x: x0, y: centerY))
                            let steps = 7
                            for s in 1...steps {
                                let prog = CGFloat(s) / CGFloat(steps)
                                let x = x0 - (length * 0.85) * prog
                                let upwardFan: CGFloat = -prog * 3.8
                                let angle: CGFloat = (prog * 5.0 - phase * 2.2 + 0.4) * pi2
                                let flicker: CGFloat = sin(angle) * 0.9
                                p.addLine(to: CGPoint(x: x, y: centerY + upwardFan + flicker))
                            }
                        }
                        .stroke(Color(red: 0.45, green: 0.95, blue: 1.0).opacity(0.90), lineWidth: 0.6)
                        .shadow(color: Color.cyan.opacity(0.85), radius: 1.2)
                        
                        // D. Bottom Random Flayer (Lower branching flare)
                        Path { p in
                            let startOffset = length * 0.20
                            let x0 = sourceX - startOffset
                            p.move(to: CGPoint(x: x0, y: centerY))
                            let steps = 7
                            for s in 1...steps {
                                let prog = CGFloat(s) / CGFloat(steps)
                                let x = x0 - (length * 0.80) * prog
                                let downwardFan: CGFloat = prog * 3.6
                                let angle: CGFloat = (prog * 4.5 + phase * 2.0 + 0.8) * pi2
                                let flicker: CGFloat = cos(angle) * 0.9
                                p.addLine(to: CGPoint(x: x, y: centerY + downwardFan + flicker))
                            }
                        }
                        .stroke(Color(red: 0.40, green: 0.90, blue: 1.0).opacity(0.85), lineWidth: 0.55)
                        .shadow(color: Color.cyan.opacity(0.85), radius: 1.2)
                        
                        // E. Mid-Upper Branching Tendril Flayer
                        Path { p in
                            let startOffset = length * 0.35
                            let x0 = sourceX - startOffset
                            p.move(to: CGPoint(x: x0, y: centerY - 0.5))
                            let steps = 6
                            for s in 1...steps {
                                let prog = CGFloat(s) / CGFloat(steps)
                                let x = x0 - (length * 0.65) * prog
                                let fan: CGFloat = -prog * 2.0
                                let angle: CGFloat = (prog * 6.0 + phase * 3.0) * pi2
                                let flicker: CGFloat = sin(angle) * 0.7
                                p.addLine(to: CGPoint(x: x, y: centerY + fan + flicker))
                            }
                        }
                        .stroke(Color.white.opacity(0.85), lineWidth: 0.45)
                        
                        // F. Mid-Lower Branching Tendril Flayer
                        Path { p in
                            let startOffset = length * 0.30
                            let x0 = sourceX - startOffset
                            p.move(to: CGPoint(x: x0, y: centerY + 0.5))
                            let steps = 6
                            for s in 1...steps {
                                let prog = CGFloat(s) / CGFloat(steps)
                                let x = x0 - (length * 0.70) * prog
                                let fan: CGFloat = prog * 1.8
                                let angle: CGFloat = (prog * 5.5 - phase * 2.8) * pi2
                                let flicker: CGFloat = cos(angle) * 0.7
                                p.addLine(to: CGPoint(x: x, y: centerY + fan + flicker))
                            }
                        }
                        .stroke(Color(red: 0.6, green: 0.95, blue: 1.0).opacity(0.80), lineWidth: 0.45)
                        
                        // G. Impact contact flare on target capsule
                        Circle()
                            .fill(Color.white)
                            .frame(width: 2.4, height: 2.4)
                            .shadow(color: Color.cyan, radius: 2.5)
                            .position(x: attachX, y: centerY)
                    }
                } else {
                    // Full reservoir state: High-voltage surge across all 8 cells
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, Color.white.opacity(0.8), Color.cyan, .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 32.0, height: 1.5)
                        .position(x: 21.6, y: capY + 1.0)
                        .blur(radius: 0.5)
                        .opacity(0.7 + 0.3 * sin(phase * pi2))
                }
            }
            .frame(width: 44.0, height: 23.0)
        }
    }
}

// MARK: - 2. Dynamic Spider-Man Settings Button (Normal: Red/Silver Tech Gear | Charging: Glowing Cyan Spidey Face + 360° Spin Transition)

public struct BlueSpideySettingsButton: View {
    let isCharging: Bool
    @State private var isHovered = false
    
    public init(isCharging: Bool = false) {
        self.isCharging = isCharging
    }
    
    public var body: some View {
        Button {
            SettingsWindowManager.shared.showSettings()
        } label: {
            ZStack {
                if isCharging {
                    // CHARGING STATE: Glowing Neon Blue Spider-Man Face with Radiating Web
                    ZStack {
                        RadiatingWebRingBackground(color: Color.cyan.opacity(0.35))
                            .frame(width: 28, height: 28)
                            .opacity(isHovered ? 0.85 : 0.50)
                        
                        Circle()
                            .fill(isHovered ? Color.cyan.opacity(0.22) : Color.cyan.opacity(0.08))
                            .frame(width: 26, height: 26)
                        
                        NeonSpideyFaceView()
                            .frame(width: 17, height: 20)
                            .shadow(color: Color.cyan.opacity(isHovered ? 0.95 : 0.70), radius: isHovered ? 5 : 3)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                } else {
                    // NORMAL STATE: Futuristic Spidey Tech Gear / Settings Icon in Crimson & Silver
                    ZStack {
                        RadiatingWebRingBackground(color: Color.red.opacity(0.30))
                            .frame(width: 28, height: 28)
                            .opacity(isHovered ? 0.75 : 0.40)
                        
                        Circle()
                            .fill(
                                isHovered
                                ? Color(red: 0.50, green: 0.10, blue: 0.15).opacity(0.60)
                                : Color(red: 0.25, green: 0.05, blue: 0.08).opacity(0.40)
                            )
                            .frame(width: 26, height: 26)
                        
                        Circle()
                            .stroke(
                                isHovered
                                ? Color(red: 0.95, green: 0.35, blue: 0.40).opacity(0.65)
                                : Color(red: 0.80, green: 0.20, blue: 0.25).opacity(0.30),
                                lineWidth: 1.0
                            )
                            .frame(width: 26, height: 26)
                        
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(
                                isHovered
                                ? Color.white
                                : Color(red: 0.95, green: 0.45, blue: 0.48)
                            )
                            .shadow(color: Color.red.opacity(isHovered ? 0.75 : 0.35), radius: 2.5)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }
            }
            .frame(width: 28, height: 28)
            // 360-degree rotation transition when switching between Normal and Charging states!
            .rotationEffect(.degrees(isCharging ? 360 : 0))
            .animation(.spring(response: 0.55, dampingFraction: 0.72), value: isCharging)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.spring(response: 0.22, dampingFraction: 0.75)) {
                isHovered = hovering
            }
        }
        .help("NotchPet Preferences")
    }
}

// MARK: - Neon Blue Spider-Man Face Vector
struct NeonSpideyFaceView: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w / 2.0
            let cy = h / 2.0
            
            let cyanGlow = Color(red: 0.15, green: 0.75, blue: 1.0)
            
            // 1. Head Contour Path (Smooth mask shape)
            var headPath = Path()
            headPath.move(to: CGPoint(x: cx, y: 1))
            headPath.addQuadCurve(to: CGPoint(x: w - 1.5, y: cy - 1), control: CGPoint(x: w - 1, y: 3))
            headPath.addQuadCurve(to: CGPoint(x: cx, y: h - 1), control: CGPoint(x: w - 2.5, y: h - 3))
            headPath.addQuadCurve(to: CGPoint(x: 1.5, y: cy - 1), control: CGPoint(x: 2.5, y: h - 3))
            headPath.addQuadCurve(to: CGPoint(x: cx, y: 1), control: CGPoint(x: 1, y: 3))
            headPath.closeSubpath()
            
            context.stroke(headPath, with: .color(cyanGlow), lineWidth: 1.4)
            
            // 2. Web Grid Radial Lines
            let webHub = CGPoint(x: cx, y: cy - 1.5)
            let spokeAngles: [CGFloat] = [
                -.pi / 2, -.pi / 3, -.pi / 6, 0, .pi / 6, .pi / 3, .pi / 2,
                2 * .pi / 3, 5 * .pi / 6, .pi, -5 * .pi / 6, -2 * .pi / 3
            ]
            for a in spokeAngles {
                var line = Path()
                line.move(to: webHub)
                line.addLine(to: CGPoint(x: webHub.x + cos(a) * 11, y: webHub.y + sin(a) * 11))
                context.stroke(line, with: .color(cyanGlow.opacity(0.65)), lineWidth: 0.75)
            }
            
            // Concentric Web Loops
            for r: CGFloat in [4.0, 7.5] {
                var loop = Path()
                loop.addEllipse(in: CGRect(x: webHub.x - r, y: webHub.y - r * 1.1, width: r * 2, height: r * 2.2))
                context.stroke(loop, with: .color(cyanGlow.opacity(0.55)), lineWidth: 0.7)
            }
            
            // 3. Glowing Angled Spider Eyes
            for side in [-1.0, 1.0] {
                var eye = Path()
                let eyeCenterX = cx + side * 4.2
                let eyeTopY = cy - 4.2
                
                eye.move(to: CGPoint(x: eyeCenterX + side * 3.6, y: eyeTopY))
                eye.addQuadCurve(
                    to: CGPoint(x: eyeCenterX - side * 2.5, y: eyeTopY + 5.5),
                    control: CGPoint(x: eyeCenterX + side * 1.0, y: eyeTopY + 5.8)
                )
                eye.addQuadCurve(
                    to: CGPoint(x: eyeCenterX + side * 3.6, y: eyeTopY),
                    control: CGPoint(x: eyeCenterX - side * 0.2, y: eyeTopY - 0.5)
                )
                eye.closeSubpath()
                
                // Solid bright cyan eye fill
                context.fill(eye, with: .color(Color(red: 0.40, green: 0.90, blue: 1.0)))
                // Dark outer rim for maximum contrast
                context.stroke(eye, with: .color(Color(red: 0.05, green: 0.25, blue: 0.45)), lineWidth: 0.9)
            }
        }
    }
}

// MARK: - Radiating Concentric Web Ring Background
struct RadiatingWebRingBackground: View {
    var color: Color = Color.cyan.opacity(0.28)
    
    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2.0
            let cy = size.height / 2.0
            
            // Concentric Web Circles
            for r in [6.0, 10.5, 14.5] {
                var circle = Path()
                circle.addArc(center: CGPoint(x: cx, y: cy), radius: CGFloat(r), startAngle: .zero, endAngle: .degrees(360), clockwise: true)
                context.stroke(circle, with: .color(color), lineWidth: 0.6)
            }
            
            // Radial Web Spokes
            for i in 0..<8 {
                let angle = CGFloat(i) * (.pi / 4.0)
                var spoke = Path()
                spoke.move(to: CGPoint(x: cx, y: cy))
                spoke.addLine(to: CGPoint(x: cx + cos(angle) * 15.0, y: cy + sin(angle) * 15.0))
                context.stroke(spoke, with: .color(color), lineWidth: 0.55)
            }
        }
    }
}

// MARK: - Spidey Theme Palette

public enum SpideyColors {
    public static let electricCyan = Color(red: 0.20, green: 0.85, blue: 1.0)
    public static let electricCyanBright = Color(red: 0.40, green: 0.92, blue: 1.0)
    public static let crimson = Color(red: 0.92, green: 0.35, blue: 0.38)
    public static let warningOrange = Color(red: 1.0, green: 0.40, blue: 0.22)
}

// MARK: - 3. Spidey Close Button (Dual-State: Red Glass Normal | Electric Cyan Charging + 360° Spin Transition)

public struct SpideyCloseButton: View {
    @ObservedObject var petState: PetState
    let isCharging: Bool
    @State private var isHovered = false
    
    public init(petState: PetState, isCharging: Bool = false) {
        self.petState = petState
        self.isCharging = isCharging
    }
    
    public var body: some View {
        Button {
            petState.closeExpanded()
        } label: {
            ZStack {
                if isCharging {
                    // CHARGING STATE: Translucent Deep Electric Cyan Glass Circle
                    ZStack {
                        Circle()
                            .fill(
                                isHovered
                                ? Color(red: 0.08, green: 0.38, blue: 0.52).opacity(0.85)
                                : Color(red: 0.05, green: 0.22, blue: 0.35).opacity(0.55)
                            )
                            .frame(width: 26, height: 26)
                        
                        Circle()
                            .stroke(
                                isHovered
                                ? SpideyColors.electricCyanBright.opacity(0.90)
                                : SpideyColors.electricCyan.opacity(0.45),
                                lineWidth: 1.0
                            )
                            .frame(width: 26, height: 26)
                            .shadow(color: Color.cyan.opacity(isHovered ? 0.85 : 0.40), radius: isHovered ? 4 : 2)
                        
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(
                                isHovered
                                ? Color.white
                                : SpideyColors.electricCyanBright
                            )
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                } else {
                    // NORMAL STATE: Translucent Deep Red Glass Circle
                    ZStack {
                        Circle()
                            .fill(
                                isHovered
                                ? Color(red: 0.58, green: 0.10, blue: 0.15).opacity(0.85)
                                : Color(red: 0.42, green: 0.08, blue: 0.12).opacity(0.55)
                            )
                            .frame(width: 26, height: 26)
                        
                        Circle()
                            .stroke(
                                isHovered
                                ? Color(red: 0.95, green: 0.35, blue: 0.40).opacity(0.70)
                                : Color(red: 0.85, green: 0.20, blue: 0.25).opacity(0.30),
                                lineWidth: 1.0
                            )
                            .frame(width: 26, height: 26)
                        
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(
                                isHovered
                                ? Color.white
                                : Color(red: 0.95, green: 0.45, blue: 0.48)
                            )
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
                }
            }
            .frame(width: 28, height: 28)
            // 360-degree spin transition when charging state changes, matching the settings icon!
            .rotationEffect(.degrees(isCharging ? 360 : 0))
            .animation(.spring(response: 0.55, dampingFraction: 0.72), value: isCharging)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.14)) {
                isHovered = hovering
            }
        }
        .help("Close Notch Dashboard")
    }
}
