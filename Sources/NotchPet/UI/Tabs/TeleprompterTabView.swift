import SwiftUI
import AppKit

// MARK: - Native Prompter Canvas Frame Tracker
final class PrompterCanvasTrackerView: NSView {
    static weak var activeCanvas: PrompterCanvasTrackerView?
    
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            PrompterCanvasTrackerView.activeCanvas = self
        } else if PrompterCanvasTrackerView.activeCanvas === self {
            PrompterCanvasTrackerView.activeCanvas = nil
        }
    }
}

struct PrompterCanvasTracker: NSViewRepresentable {
    func makeNSView(context: Context) -> PrompterCanvasTrackerView {
        let view = PrompterCanvasTrackerView()
        PrompterCanvasTrackerView.activeCanvas = view
        return view
    }
    
    func updateNSView(_ nsView: PrompterCanvasTrackerView, context: Context) {
        PrompterCanvasTrackerView.activeCanvas = nsView
    }
}

public struct TeleprompterTabView: View {
    @ObservedObject public var petState: PetState
    @ObservedObject public var prompter = TeleprompterManager.shared
    
    @State private var lastTickDate: Date? = nil
    @State private var isDraggingScript: Bool = false
    @State private var dragInitialOffset: CGFloat = 0
    @State private var isDraggingScrubber: Bool = false
    @State private var scrollMonitor: Any? = nil
    
    private let speedPresets: [(label: String, multiplier: Double)] = [
        ("0.5x", 0.5),
        ("1.0x", 1.0),
        ("1.5x", 1.5),
        ("2.0x", 2.0),
        ("2.5x", 2.5),
        ("3.0x", 3.0)
    ]
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // MARK: - Left Controls Sidebar (272 pt x 350 pt)
            VStack(spacing: 8) {
                prompterHeader
                
                playbackControlCard
                
                speedControlCard
                
                typographyCard
                
                scriptStatsCard
                
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(width: 272, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.45), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // MARK: - Right Prompter Canvas / Editor (572 pt x 350 pt)
            ZStack(alignment: .top) {
                PrompterCanvasTracker()
                    .allowsHitTesting(false)
                
                if prompter.isEditMode {
                    scriptEditorCanvas
                } else {
                    prompterInteractiveCanvas
                }
            }
            .frame(width: 572, height: 350, alignment: .top)
            .background(Color.black.opacity(0.55))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle()) // Strictly bounds hit-testing to the 572x350 canvas
            .clipped()
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        prompter.isPlaying
                        ? LinearGradient(colors: [Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.75), Color.cyan.opacity(0.40)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.35), Color.white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: prompter.isPlaying ? 1.5 : 1.0
                    )
            )
        }
        .frame(width: 856, height: 350, alignment: .top)
        .onAppear {
            if scrollMonitor == nil {
                scrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { event in
                    guard petState.activeTab == .prompter && !prompter.isEditMode else { return event }
                    
                    // Verify mouse event is strictly inside the active prompter canvas frame:
                    guard let canvasView = PrompterCanvasTrackerView.activeCanvas,
                          let win = canvasView.window,
                          event.window == win else {
                        return event
                    }
                    
                    let canvasRectInWin = canvasView.convert(canvasView.bounds, to: nil)
                    guard canvasRectInWin.contains(event.locationInWindow) else {
                        // Mouse is over the tabs, sidebar, or notch bar!
                        // Allow the tabs to scroll freely and DO NOT touch the teleprompter text!
                        return event
                    }
                    
                    // Mouse is inside the teleprompter canvas: jog teleprompter text smoothly!
                    let dy = event.scrollingDeltaY
                    if abs(dy) > 0.05 {
                        let topBuffer: CGFloat = 70.0
                        let centerOffset: CGFloat = 326.0 / 2.0
                        let maxScroll = max(0, topBuffer + prompter.contentHeight - centerOffset)
                        prompter.jog(by: -dy * 1.6, maxLimit: maxScroll)
                    }
                    return nil // Cleanly consume scroll event so parent views do not scroll
                }
            }
        }
        .onDisappear {
            if let mon = scrollMonitor {
                NSEvent.removeMonitor(mon)
                scrollMonitor = nil
            }
            PrompterCanvasTrackerView.activeCanvas = nil
        }
    }
    
    // MARK: - Header Bar
    
    private var prompterHeader: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.20))
                    .frame(width: 26, height: 26)
                Image(systemName: "text.viewfinder")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.15, green: 0.95, blue: 0.70))
            }
            
            VStack(alignment: .leading, spacing: 1) {
                Text("CAMERA TELEPROMPTER")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                Text(prompter.isPlaying ? "LIVE SCROLLING • 60 FPS" : (prompter.isEditMode ? "EDITING SCRIPT" : "STANDBY • READY"))
                    .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(prompter.isPlaying ? Color(red: 0.15, green: 0.95, blue: 0.70) : Color.white.opacity(0.40))
            }
            
            Spacer()
            
            // Toggle Edit / Prompt Mode
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    if prompter.isPlaying { prompter.isPlaying = false }
                    prompter.isEditMode.toggle()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: prompter.isEditMode ? "play.circle.fill" : "pencil.circle.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text(prompter.isEditMode ? "Run" : "Edit")
                        .font(.system(size: 9.5, weight: .bold))
                }
                .foregroundColor(prompter.isEditMode ? Color.yellow : Color.cyan)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(prompter.isEditMode ? Color.yellow.opacity(0.15) : Color.cyan.opacity(0.12))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(prompter.isEditMode ? Color.yellow.opacity(0.4) : Color.cyan.opacity(0.3), lineWidth: 0.8)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 4)
    }
    
    // MARK: - Playback Card
    
    private var playbackControlCard: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                // Play / Pause Button
                Button {
                    prompter.togglePlayPause()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: prompter.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text(prompter.isPlaying ? "PAUSE [SPACE]" : "START SCROLL")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                    }
                    .foregroundColor(prompter.isPlaying ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        prompter.isPlaying
                        ? Color(red: 0.15, green: 0.95, blue: 0.70)
                        : Color.white.opacity(0.12)
                    )
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                prompter.isPlaying
                                ? Color(red: 0.15, green: 0.95, blue: 0.70)
                                : Color.white.opacity(0.20),
                                lineWidth: 1
                            )
                    )
                }
                .buttonStyle(.plain)
                
                // Rewind Button
                Button {
                    prompter.rewindToStart()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.85))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.15), lineWidth: 0.8))
                }
                .buttonStyle(.plain)
                .help("Rewind Script to Start")
            }
            
            // Jog Nudge Controls (Step Up / Step Down)
            HStack(spacing: 6) {
                Button {
                    prompter.jog(by: -60)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 9, weight: .bold))
                        Text("Jump Back")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(0.70))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
                
                Button {
                    prompter.jog(by: 60)
                } label: {
                    HStack(spacing: 3) {
                        Text("Jump Forward")
                            .font(.system(size: 9, weight: .bold))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(0.70))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Color.white.opacity(0.04))
        .cornerRadius(10)
    }
    
    // MARK: - Speed Control Card
    
    // MARK: - Speed Control Card
    
    private var speedControlCard: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("SCROLL SPEED")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.60))
                
                Spacer()
                
                Text(String(format: "%.1fx (%.0f px/s)", prompter.speedMultiplier, prompter.scrollSpeed))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.15, green: 0.95, blue: 0.70))
            }
            
            // Clean, native, undistorted macOS slider
            Slider(value: $prompter.speedMultiplier, in: 0.5...3.0, step: 0.1)
                .accentColor(Color(red: 0.15, green: 0.95, blue: 0.70))
                .padding(.horizontal, 10)
                .onChange(of: prompter.speedMultiplier) { _, _ in
                    prompter.saveSettings()
                }
            
            // Speed preset buttons mathematically aligned directly below slider track
            HStack(spacing: 0) {
                ForEach(speedPresets, id: \.label) { preset in
                    let isSelected = abs(prompter.speedMultiplier - preset.multiplier) < 0.12
                    Button {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                            prompter.speedMultiplier = preset.multiplier
                            prompter.saveSettings()
                        }
                    } label: {
                        Text(preset.label)
                            .font(.system(size: 8, weight: isSelected ? .black : .bold, design: .monospaced))
                            .foregroundColor(isSelected ? .black : .white.opacity(0.70))
                            .frame(width: 32, height: 18)
                            .background(
                                isSelected
                                ? Color(red: 0.15, green: 0.95, blue: 0.70)
                                : Color.white.opacity(0.06)
                            )
                            .cornerRadius(4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(isSelected ? Color(red: 0.15, green: 0.95, blue: 0.70) : Color.white.opacity(0.08), lineWidth: 0.8)
                            )
                    }
                    .buttonStyle(.plain)
                    
                    if preset.label != speedPresets.last?.label {
                        Spacer(minLength: 0)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .background(Color.white.opacity(0.04))
        .cornerRadius(10)
    }
    
    // MARK: - Typography & Rig Card
    
    private var typographyCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("TYPOGRAPHY & RIG")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.60))
                
                Spacer()
                
                Text("\(Int(prompter.fontSize)) pt")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.cyan)
            }
            
            Slider(value: $prompter.fontSize, in: 14...36, step: 1)
                .accentColor(Color.cyan)
                .onChange(of: prompter.fontSize) {
                    prompter.saveSettings()
                }
            
            // Color theme picker & cyber toggles
            HStack(spacing: 5) {
                ForEach(PrompterColorTheme.allCases) { theme in
                    let isSel = prompter.colorTheme == theme
                    Button {
                        prompter.colorTheme = theme
                        prompter.saveSettings()
                    } label: {
                        Circle()
                            .fill(theme.textColor)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: isSel ? 2 : 0)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(theme.rawValue)
                }
                
                Spacer()
                
                // Cyber Eye Line Guide HUD Pill
                Button {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                        prompter.showEyeLineGuide.toggle()
                    }
                } label: {
                    HStack(spacing: 3.5) {
                        ZStack {
                            Circle()
                                .stroke(prompter.showEyeLineGuide ? Color(red: 0.15, green: 0.95, blue: 0.70) : Color.white.opacity(0.35), lineWidth: 1)
                                .frame(width: 9, height: 9)
                            if prompter.showEyeLineGuide {
                                Circle()
                                    .fill(Color(red: 0.15, green: 0.95, blue: 0.70))
                                    .frame(width: 4.5, height: 4.5)
                                    .shadow(color: Color(red: 0.15, green: 0.95, blue: 0.70), radius: 2)
                            }
                        }
                        Text("EYE")
                            .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                            .foregroundColor(prompter.showEyeLineGuide ? Color(red: 0.15, green: 0.95, blue: 0.70) : .white.opacity(0.55))
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3.5)
                    .background(prompter.showEyeLineGuide ? Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.18) : Color.white.opacity(0.05))
                    .cornerRadius(5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(prompter.showEyeLineGuide ? Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.6) : Color.white.opacity(0.08), lineWidth: 0.8)
                    )
                }
                .buttonStyle(.plain)
                .help("Toggle Camera Eye Line Horizon Guide")
                
                // Cyber Mirror Rig HUD Pill
                Button {
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                        prompter.isMirrored.toggle()
                    }
                } label: {
                    HStack(spacing: 3.5) {
                        Image(systemName: "arrow.left.and.right.righttriangle.left.righttriangle.right.fill")
                            .font(.system(size: 7.5))
                            .foregroundColor(prompter.isMirrored ? .cyan : .white.opacity(0.55))
                        Text("MIRROR")
                            .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                            .foregroundColor(prompter.isMirrored ? .cyan : .white.opacity(0.55))
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3.5)
                    .background(prompter.isMirrored ? Color.cyan.opacity(0.18) : Color.white.opacity(0.05))
                    .cornerRadius(5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(prompter.isMirrored ? Color.cyan.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 0.8)
                    )
                }
                .buttonStyle(.plain)
                .help("Mirror Script for Beamsplitter Glass Rig")
            }
        }
        .padding(8)
        .background(Color.white.opacity(0.04))
        .cornerRadius(10)
    }
    
    // MARK: - Script Stats Card
    
    private var scriptStatsCard: some View {
        let words = prompter.scriptText.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.count
        let estMinutes = Double(words) / 130.0
        let estMinInt = Int(estMinutes)
        let estSecInt = Int((estMinutes - Double(estMinInt)) * 60)
        
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text("WORD COUNT")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.40))
                Text("\(words) words")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.90))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 1) {
                Text("EST. READ TIME")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.40))
                Text(String(format: "%02d:%02d", estMinInt, estSecInt))
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.orange)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.03))
        .cornerRadius(8)
    }
    
    // MARK: - Interactive Prompter Canvas (Timeline-driven 60 FPS)
    
    private var prompterInteractiveCanvas: some View {
        GeometryReader { geo in
            let viewportHeight = geo.size.height
            let topBuffer: CGFloat = 70.0
            let centerOffset: CGFloat = viewportHeight / 2.0
            // Stop scroll precisely after the last line reaches the center of the canvas:
            let maxScroll = max(0, topBuffer + prompter.contentHeight - centerOffset)
            
            TimelineView(.animation(paused: !prompter.isPlaying)) { timeline in
                let currentTick = timeline.date
                
                ZStack(alignment: .top) {
                    // Main Clickable Background to Toggle Play/Pause
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            prompter.togglePlayPause()
                        }
                    
                    // Scrolling Text Content with Drag Gesture
                    VStack(alignment: .leading, spacing: 0) {
                        Spacer()
                            .frame(height: topBuffer) // Top eye-line alignment buffer
                        
                        let rawScript = prompter.scriptText.isEmpty ? prompter.defaultSampleScript : prompter.scriptText
                        let normalized = rawScript
                            .replacingOccurrences(of: "\r\n", with: "\n")
                            .replacingOccurrences(of: "\r", with: "\n")
                        let paragraphs = normalized.components(separatedBy: "\n")
                        
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, para in
                                if para.trimmingCharacters(in: .whitespaces).isEmpty {
                                    Spacer().frame(height: max(6, prompter.fontSize * 0.45))
                                } else {
                                    Text(para)
                                        .font(.system(size: prompter.fontSize, weight: .semibold, design: .rounded))
                                        .foregroundColor(prompter.colorTheme.textColor)
                                        .lineSpacing(prompter.fontSize * 0.35)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .scaleEffect(x: prompter.isMirrored ? -1 : 1, y: 1)
                                }
                            }
                        }
                        .background(
                            GeometryReader { textGeo in
                                Color.clear
                                    .preference(key: PrompterContentHeightKey.self, value: textGeo.size.height)
                            }
                        )
                        
                        // Buffer below last line allows it to reach precisely the vertical center with no excess void
                        Spacer()
                            .frame(height: max(30, centerOffset))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .offset(y: -prompter.scrollOffset)
                    .gesture(
                        DragGesture(minimumDistance: 8)
                            .onChanged { value in
                                if !isDraggingScript {
                                    isDraggingScript = true
                                    dragInitialOffset = prompter.scrollOffset
                                }
                                let targetOffset = dragInitialOffset - value.translation.height
                                prompter.scrollOffset = max(0, min(maxScroll, targetOffset))
                            }
                            .onEnded { _ in
                                isDraggingScript = false
                            }
                    )
                    
                    // Top & Bottom Subtle Focus Gradients
                    VStack {
                        LinearGradient(
                            colors: [Color.black.opacity(0.85), Color.black.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 40)
                        
                        Spacer()
                        
                        LinearGradient(
                            colors: [Color.black.opacity(0.0), Color.black.opacity(0.85)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 40)
                    }
                    .allowsHitTesting(false)
                    
                    // Camera Eyeline Horizon Guide (Directly at the Top Near Camera)
                    if prompter.showEyeLineGuide {
                        VStack(spacing: 0) {
                            HStack {
                                Circle()
                                    .fill(Color(red: 0.15, green: 0.95, blue: 0.70))
                                    .frame(width: 6, height: 6)
                                Text("CAMERA EYELINE • LOOK HERE")
                                    .font(.system(size: 8.5, weight: .black, design: .monospaced))
                                    .foregroundColor(Color(red: 0.15, green: 0.95, blue: 0.70))
                                Spacer()
                                Image(systemName: "video.fill")
                                    .font(.system(size: 8.5))
                                    .foregroundColor(Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.80))
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                            
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.0),
                                            Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.50),
                                            Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.0)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 1.5)
                                .padding(.top, 2)
                        }
                        .frame(height: 28)
                        .background(Color.black.opacity(0.55))
                        .allowsHitTesting(false)
                    }
                    
                    // Vertical Interactive Scrubber Track (Right Edge)
                    HStack {
                        Spacer()
                        scrubberTrack(viewportHeight: viewportHeight, maxScroll: maxScroll)
                            .padding(.trailing, 6)
                    }
                    
                    // Floating Play / Pause Indicator (when paused)
                    if !prompter.isPlaying {
                        VStack {
                            Spacer()
                            HStack(spacing: 6) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Tap canvas or press Space to scroll")
                                    .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(.white.opacity(0.70))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.85))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 0.8))
                            .padding(.bottom, 12)
                        }
                        .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .clipped()
                .onAppear {
                    lastTickDate = currentTick
                }
                .onChange(of: currentTick) {
                    if prompter.isPlaying {
                        if let last = lastTickDate {
                            let dt = min(0.08, currentTick.timeIntervalSince(last))
                            prompter.scrollOffset = min(maxScroll, prompter.scrollOffset + CGFloat(prompter.scrollSpeed * dt))
                            if prompter.scrollOffset >= maxScroll {
                                prompter.isPlaying = false
                            }
                        }
                        lastTickDate = currentTick
                    } else {
                        lastTickDate = nil
                    }
                }
            }
            .onPreferenceChange(PrompterContentHeightKey.self) { textHeight in
                prompter.contentHeight = textHeight
            }
        }
    }
    
    // MARK: - Scrubber Track
    
    private func scrubberTrack(viewportHeight: CGFloat, maxScroll: CGFloat) -> some View {
        let trackHeight: CGFloat = viewportHeight - 80
        let progress = maxScroll > 0 ? Double(prompter.scrollOffset / maxScroll) : 0.0
        let thumbY = CGFloat(progress) * (trackHeight - 24)
        
        return ZStack(alignment: .top) {
            // Track rail
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.08))
                .frame(width: 4, height: trackHeight)
            
            // Glowing Thumb
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 0.15, green: 0.95, blue: 0.70))
                .frame(width: 6, height: 24)
                .offset(y: thumbY)
                .shadow(color: Color(red: 0.15, green: 0.95, blue: 0.70).opacity(0.4), radius: 4)
        }
        .frame(width: 14, height: trackHeight)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { val in
                    let pct = Double(val.location.y / trackHeight)
                    prompter.jumpToPercent(pct, maxLimit: maxScroll)
                }
        )
        .padding(.vertical, 40)
    }
    
    // MARK: - Script Editor Canvas (Edit Mode)
    
    private var scriptEditorCanvas: some View {
        VStack(spacing: 8) {
            // Editor Toolbar
            HStack(spacing: 8) {
                Text("PASTE OR TYPE YOUR SCRIPT BELOW")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.50))
                
                Spacer()
                
                // Paste from Clipboard
                Button {
                    pasteFromClipboard()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "doc.on.clipboard.fill")
                            .font(.system(size: 10))
                        Text("Paste")
                            .font(.system(size: 9.5, weight: .bold))
                    }
                    .foregroundColor(.cyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background(Color.cyan.opacity(0.12))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
                
                // Sample Script
                Button {
                    prompter.resetToSample()
                    petState.showToast("Loaded Sample Presentation")
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 9.5))
                        Text("Sample")
                            .font(.system(size: 9.5, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(0.70))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
                
                // Clear Script
                Button {
                    prompter.clearScript()
                    petState.showToast("Script Cleared")
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "trash")
                            .font(.system(size: 9.5))
                        Text("Clear")
                            .font(.system(size: 9.5, weight: .bold))
                    }
                    .foregroundColor(.red.opacity(0.85))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3.5)
                    .background(Color.red.opacity(0.12))
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            
            // Multiline Transparent Editor
            TextEditor(text: $prompter.scriptText)
                .font(.system(size: 13.5, design: .monospaced))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color.black.opacity(0.40))
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.10), lineWidth: 0.8))
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
    }
    
    // MARK: - Actions
    
    private func pasteFromClipboard() {
        if let str = NSPasteboard.general.string(forType: .string), !str.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let clean = str.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            prompter.scriptText = clean
            prompter.scrollOffset = 0
            let lines = clean.components(separatedBy: "\n").count
            petState.showToast("Script pasted: \(lines) lines (\(clean.count) chars)")
        } else {
            petState.showToast("Clipboard is empty")
        }
    }
}

// MARK: - Preference Keys

private struct PrompterContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

