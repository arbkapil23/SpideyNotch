import SwiftUI

public struct SpideyAvatarView: View {
    public var gaze: CGPoint
    public var size: CGFloat
    public var showGlow: Bool
    public var glowColor: Color
    
    public init(
        gaze: CGPoint,
        size: CGFloat = 28,
        showGlow: Bool = true,
        glowColor: Color = Color(red: 1.0, green: 0.15, blue: 0.2)
    ) {
        self.gaze = gaze
        self.size = size
        self.showGlow = showGlow
        self.glowColor = glowColor
    }
    
    public var body: some View {
        ZStack {
            // Optional Neon Glow Aura
            if showGlow {
                Circle()
                    .fill(glowColor.opacity(0.35))
                    .frame(width: size + 6, height: size + 6)
                    .blur(radius: 4)
            }
            
            // MARK: - Red Mask Base with Rim Lighting
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 1.0, green: 0.18, blue: 0.24),
                            Color(red: 0.85, green: 0.08, blue: 0.14),
                            Color(red: 0.52, green: 0.02, blue: 0.06)
                        ],
                        center: .center,
                        startRadius: 2,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
            
            // MARK: - Web Lines Pattern
            SpideyWebPattern(size: size)
                .stroke(Color.black.opacity(0.55), lineWidth: 0.8)
                .frame(width: size, height: size)
            
            // MARK: - Outer Black Border
            Circle()
                .stroke(Color.black, lineWidth: 1.3)
                .frame(width: size, height: size)
            
            // MARK: - Expressive Spider-Man Eyes with Real-Time Gaze
            HStack(spacing: size * 0.08) {
                // Left Eye
                SpideyEyeView(
                    isLeft: true,
                    gaze: gaze,
                    width: size * 0.38,
                    height: size * 0.44
                )
                
                // Right Eye
                SpideyEyeView(
                    isLeft: false,
                    gaze: gaze,
                    width: size * 0.38,
                    height: size * 0.44
                )
            }
            .offset(y: -size * 0.02)
        }
        .frame(width: size, height: size)
        .shadow(color: showGlow ? glowColor.opacity(0.7) : .clear, radius: 5, x: 0, y: 0)
    }
}

// MARK: - Spidey Web Vector Pattern

struct SpideyWebPattern: Shape {
    let size: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = rect.width / 2
        
        // Radial Web Lines (from center to edges)
        let angles: [CGFloat] = [
            0, .pi / 4, .pi / 2, 3 * .pi / 4,
            .pi, 5 * .pi / 4, 3 * .pi / 2, 7 * .pi / 4
        ]
        
        for angle in angles {
            let endX = center.x + cos(angle) * radius
            let endY = center.y + sin(angle) * radius
            path.move(to: center)
            path.addLine(to: CGPoint(x: endX, y: endY))
        }
        
        // Concentric Web Arcs
        let rings: [CGFloat] = [0.45, 0.75]
        for fraction in rings {
            let r = radius * fraction
            path.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        }
        
        return path
    }
}

// MARK: - Individual Spider-Man Angled Eye Lens

struct SpideyEyeView: View {
    let isLeft: Bool
    let gaze: CGPoint
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        // Controlled gaze shift bounded inside the eye lens
        let maxShiftX: CGFloat = width * 0.14
        let maxShiftY: CGFloat = height * 0.12
        let shiftX = gaze.x * maxShiftX
        let shiftY = gaze.y * maxShiftY
        
        let whiteWidth = width * 0.82
        let whiteHeight = height * 0.82
        let pupilSize = width * 0.30
        let glintSize = width * 0.10
        
        ZStack {
            // Bold Outer Black Eye Rim
            SpideyEyeShape(isLeft: isLeft)
                .fill(Color.black)
                .frame(width: width, height: height)
            
            // White Eye Lens — with pupil and glint strictly clipped inside
            ZStack {
                SpideyEyeShape(isLeft: isLeft)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(white: 0.93)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                // Inner Dynamic Iris / Pupil Tracker that follows cursor
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.black.opacity(0.92),
                                Color(red: 0.08, green: 0.18, blue: 0.32).opacity(0.80)
                            ],
                            center: .center,
                            startRadius: 1,
                            endRadius: pupilSize * 0.55
                        )
                    )
                    .frame(width: pupilSize, height: pupilSize)
                    .offset(x: shiftX, y: shiftY)
                
                // Pupil Specular Reflection Glint
                Circle()
                    .fill(Color.white)
                    .frame(width: glintSize, height: glintSize)
                    .offset(x: shiftX - pupilSize * 0.18, y: shiftY - pupilSize * 0.18)
            }
            .frame(width: whiteWidth, height: whiteHeight)
            .clipShape(SpideyEyeShape(isLeft: isLeft))
        }
        .frame(width: width, height: height)
        .animation(.interactiveSpring(response: 0.16, dampingFraction: 0.85, blendDuration: 0.05), value: gaze)
    }
}

// MARK: - Iconic Spider-Man Angled Triangular Eye Shape (100% Symmetrical Mirror)

struct SpideyEyeShape: Shape {
    let isLeft: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        // Mathematically exact horizontal reflection for right eye: (1.0 - fraction)
        let innerX = isLeft ? (w * 0.86) : (w * 0.14)
        let innerY = h * 0.88
        
        let outerX = isLeft ? (w * 0.08) : (w * 0.92)
        let outerY = h * 0.12
        
        let bottomCtrlX = isLeft ? (w * 0.22) : (w * 0.78)
        let bottomCtrlY = h * 0.72
        
        let topCtrlX = isLeft ? (w * 0.52) : (w * 0.48)
        let topCtrlY = h * 0.02
        
        path.move(to: CGPoint(x: innerX, y: innerY))
        path.addQuadCurve(
            to: CGPoint(x: outerX, y: outerY),
            control: CGPoint(x: bottomCtrlX, y: bottomCtrlY)
        )
        path.addQuadCurve(
            to: CGPoint(x: innerX, y: innerY),
            control: CGPoint(x: topCtrlX, y: topCtrlY)
        )
        path.closeSubpath()
        return path
    }
}
