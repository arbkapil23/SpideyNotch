import SwiftUI

public struct SpideyVerseNotchBackgroundView: View {
    public init() {}
    
    public var body: some View {
        ZStack {
            // Layer 1: Multi-Stop Spider-Verse Deep Crimson & Obsidian Gradient Fill
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.28, green: 0.04, blue: 0.07), location: 0.0),   // Rich Crimson Burgundy at top
                    .init(color: Color(red: 0.18, green: 0.03, blue: 0.05), location: 0.24),  // Dark Wine
                    .init(color: Color(red: 0.09, green: 0.02, blue: 0.04), location: 0.58),  // Deep Obsidian Red
                    .init(color: Color(red: 0.03, green: 0.03, blue: 0.05), location: 1.0)    // Pure Carbon Obsidian at bottom
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Layer 2: Ambient Radial Glows (Spider-Man Suit Highlights)
            RadialGradient(
                colors: [
                    Color(red: 0.95, green: 0.15, blue: 0.22).opacity(0.32),
                    Color(red: 0.70, green: 0.08, blue: 0.12).opacity(0.12),
                    Color.clear
                ],
                center: UnitPoint(x: 0.88, y: 0.08), // Top-Right Web Hub Glow (behind battery/menu)
                startRadius: 0,
                endRadius: 340
            )
            
            RadialGradient(
                colors: [
                    Color(red: 0.90, green: 0.12, blue: 0.20).opacity(0.24),
                    Color(red: 0.60, green: 0.05, blue: 0.10).opacity(0.08),
                    Color.clear
                ],
                center: UnitPoint(x: 0.12, y: 0.10), // Top-Left Avatar Hub Glow
                startRadius: 0,
                endRadius: 260
            )
            
            RadialGradient(
                colors: [
                    Color(red: 0.85, green: 0.10, blue: 0.18).opacity(0.18),
                    Color.clear
                ],
                center: UnitPoint(x: 0.92, y: 0.90), // Bottom-Right Subtle Glow
                startRadius: 0,
                endRadius: 240
            )
            
            // Layer 3: High-Tech Suit Hexagonal / Carbon Weave Micro-Texture
            SuitCarbonWeaveCanvas()
                .opacity(0.05)
            
            // Layer 4: Authentic Spider-Man Webbing (Catenary Concave Arcs & Radial Spokes)
            SpiderWebFiligreeCanvas()
            
            // Layer 5: Nanotech Circuit Accent Filaments (Subtle Cyan & Red Spidey-Sense Traces)
            CyberCircuitFilamentsCanvas()
            
            // Layer 6: Top Camera Notch Vignette (Seamless physical notch transition)
            VStack {
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.85),
                        Color.black.opacity(0.35),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 38)
                Spacer()
            }
        }
    }
}

// MARK: - Authentic Spider-Man Web Canvas (Concave Catenary Scallops & Radial Spokes)

struct SpiderWebFiligreeCanvas: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            
            // Web 1: Primary Top-Right Web Hub (Prominently featured in all reference designs)
            let hub1 = CGPoint(x: w * 0.92, y: h * 0.05)
            drawWebCluster(
                context: context,
                hub: hub1,
                startAngleDeg: 100.0,
                endAngleDeg: 255.0,
                spokeCount: 14,
                radii: [32, 68, 112, 168, 235, 315, 410, 520, 650, 780],
                catenaryFactor: 0.88,
                spokeColor: Color(red: 0.95, green: 0.18, blue: 0.24).opacity(0.28),
                strandColor: Color(red: 0.92, green: 0.15, blue: 0.22).opacity(0.24)
            )
            
            // Web 2: Top-Left Web Hub (Behind Spidey Avatar emblem)
            let hub2 = CGPoint(x: w * 0.08, y: h * 0.08)
            drawWebCluster(
                context: context,
                hub: hub2,
                startAngleDeg: -35.0,
                endAngleDeg: 115.0,
                spokeCount: 11,
                radii: [28, 62, 105, 158, 222, 298, 390, 500],
                catenaryFactor: 0.87,
                spokeColor: Color(red: 0.95, green: 0.18, blue: 0.24).opacity(0.24),
                strandColor: Color(red: 0.92, green: 0.15, blue: 0.22).opacity(0.20)
            )
            
            // Web 3: Bottom-Right Hub (Lower deck webbing)
            let hub3 = CGPoint(x: w * 0.96, y: h * 0.94)
            drawWebCluster(
                context: context,
                hub: hub3,
                startAngleDeg: 175.0,
                endAngleDeg: 275.0,
                spokeCount: 9,
                radii: [32, 72, 122, 185, 260, 360],
                catenaryFactor: 0.89,
                spokeColor: Color(red: 0.95, green: 0.18, blue: 0.24).opacity(0.18),
                strandColor: Color(red: 0.92, green: 0.15, blue: 0.22).opacity(0.16)
            )
            
            // Web 4: Upper-Center subtle interconnecting web strands (under notch bridge)
            drawConnectingStrands(context: context, size: size)
        }
    }
    
    private func drawWebCluster(
        context: GraphicsContext,
        hub: CGPoint,
        startAngleDeg: Double,
        endAngleDeg: Double,
        spokeCount: Int,
        radii: [CGFloat],
        catenaryFactor: CGFloat,
        spokeColor: Color,
        strandColor: Color
    ) {
        guard spokeCount > 1 else { return }
        let angleStep = (endAngleDeg - startAngleDeg) / Double(spokeCount - 1)
        var angles: [Double] = []
        for i in 0..<spokeCount {
            angles.append(startAngleDeg + Double(i) * angleStep)
        }
        
        let maxRadius = radii.last ?? 500
        
        // Draw Radial Spokes
        var spokesPath = Path()
        for angle in angles {
            let rad = angle * (.pi / 180.0)
            let endPt = CGPoint(
                x: hub.x + cos(rad) * maxRadius,
                y: hub.y + sin(rad) * maxRadius
            )
            spokesPath.move(to: hub)
            spokesPath.addLine(to: endPt)
        }
        context.stroke(spokesPath, with: .color(spokeColor), lineWidth: 0.9)
        
        // Draw Catenary / Scalloped Web Strands (curving inwards toward hub)
        var strandsPath = Path()
        for r in radii {
            for i in 0..<(angles.count - 1) {
                let a1 = angles[i] * (.pi / 180.0)
                let a2 = angles[i + 1] * (.pi / 180.0)
                let p1 = CGPoint(x: hub.x + cos(a1) * r, y: hub.y + sin(a1) * r)
                let p2 = CGPoint(x: hub.x + cos(a2) * r, y: hub.y + sin(a2) * r)
                
                let midAngle = (a1 + a2) / 2.0
                let controlPt = CGPoint(
                    x: hub.x + cos(midAngle) * (r * catenaryFactor),
                    y: hub.y + sin(midAngle) * (r * catenaryFactor)
                )
                
                strandsPath.move(to: p1)
                strandsPath.addQuadCurve(to: p2, control: controlPt)
            }
        }
        context.stroke(strandsPath, with: .color(strandColor), lineWidth: 0.85)
    }
    
    private func drawConnectingStrands(context: GraphicsContext, size: CGSize) {
        var path = Path()
        // Subtle cross-linking threads across the upper middle bridge
        path.move(to: CGPoint(x: size.width * 0.35, y: 15))
        path.addQuadCurve(to: CGPoint(x: size.width * 0.65, y: 15), control: CGPoint(x: size.width * 0.50, y: 30))
        
        path.move(to: CGPoint(x: size.width * 0.28, y: 38))
        path.addQuadCurve(to: CGPoint(x: size.width * 0.72, y: 38), control: CGPoint(x: size.width * 0.50, y: 56))
        
        context.stroke(path, with: .color(Color(red: 0.95, green: 0.18, blue: 0.24).opacity(0.18)), lineWidth: 0.8)
    }
}

// MARK: - Nanotech Circuit Filaments (Subtle Stark Tech / Bio-Electric Traces)

struct CyberCircuitFilamentsCanvas: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            
            var cyanPath = Path()
            // Suit nanotech bio-electric traces
            cyanPath.move(to: CGPoint(x: w * 0.05, y: h * 0.38))
            cyanPath.addLine(to: CGPoint(x: w * 0.13, y: h * 0.34))
            cyanPath.addLine(to: CGPoint(x: w * 0.20, y: h * 0.34))
            
            cyanPath.move(to: CGPoint(x: w * 0.78, y: h * 0.64))
            cyanPath.addLine(to: CGPoint(x: w * 0.86, y: h * 0.64))
            cyanPath.addLine(to: CGPoint(x: w * 0.95, y: h * 0.70))
            
            context.stroke(cyanPath, with: .color(Color.cyan.opacity(0.18)), lineWidth: 0.9)
        }
    }
}

// MARK: - Suit Carbon Weave Micro-Texture

struct SuitCarbonWeaveCanvas: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let step: CGFloat = 14
            let w = size.width
            let h = size.height
            
            var x: CGFloat = -h
            while x < w + h {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x + h, y: h))
                x += step
            }
            
            x = 0
            while x < w + h {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x - h, y: h))
                x += step
            }
            
            context.stroke(path, with: .color(Color.white), lineWidth: 0.35)
        }
    }
}
