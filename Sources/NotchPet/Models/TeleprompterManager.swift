import SwiftUI
import Combine

public enum PrompterColorTheme: String, CaseIterable, Identifiable {
    case white = "White"
    case emerald = "Emerald"
    case gold = "Gold"
    case cyan = "Cyan"
    
    public var id: String { rawValue }
    
    public var textColor: Color {
        switch self {
        case .white: return .white
        case .emerald: return Color(red: 0.15, green: 0.95, blue: 0.70)
        case .gold: return Color(red: 1.0, green: 0.85, blue: 0.25)
        case .cyan: return Color(red: 0.20, green: 0.88, blue: 1.0)
        }
    }
}

public class TeleprompterManager: ObservableObject {
    public static let shared = TeleprompterManager()
    
    @Published public var isPlaying: Bool = false
    @Published public var speedMultiplier: Double = 1.0 // 0.5x to 3.0x linear multiplier
    public var scrollSpeed: Double { speedMultiplier * 36.0 } // Pixels per second
    @Published public var fontSize: Double = 22.0
    @Published public var isMirrored: Bool = false
    @Published public var showEyeLineGuide: Bool = true
    @Published public var textAlignment: TextAlignment = .center
    @Published public var colorTheme: PrompterColorTheme = .white
    @Published public var isEditMode: Bool = false
    
    @Published public var scriptText: String = "" {
        didSet {
            saveScript()
        }
    }
    
    @Published public var scrollOffset: CGFloat = 0
    @Published public var contentHeight: CGFloat = 1200
    
    private let scriptKey = "NotchPet_Prompter_Script_V2"
    private let speedMultiplierKey = "NotchPet_Prompter_SpeedMultiplier_V2"
    private let fontKey = "NotchPet_Prompter_Font_V2"
    private let themeKey = "NotchPet_Prompter_Theme_V2"
    private let clearedKey = "NotchPet_Prompter_UserCleared_V2"
    
    public init() {
        loadSettings()
    }
    
    public func togglePlayPause() {
        if isEditMode {
            isEditMode = false
        }
        isPlaying.toggle()
    }
    
    public func rewindToStart() {
        isPlaying = false
        withAnimation(.easeOut(duration: 0.25)) {
            scrollOffset = 0
        }
    }
    
    public func jumpToPercent(_ percent: Double, maxLimit: CGFloat? = nil) {
        let limit = maxLimit ?? max(0, contentHeight)
        let target = limit * CGFloat(max(0.0, min(1.0, percent)))
        scrollOffset = max(0, min(limit, target))
    }
    
    public func jog(by deltaY: CGFloat, maxLimit: CGFloat? = nil) {
        let limit = maxLimit ?? max(0, contentHeight)
        scrollOffset = max(0, min(limit, scrollOffset + deltaY))
    }
    
    public func clearScript() {
        scriptText = ""
        UserDefaults.standard.set(true, forKey: clearedKey)
        scrollOffset = 0
        isPlaying = false
    }
    
    public func resetToSample() {
        UserDefaults.standard.set(false, forKey: clearedKey)
        scriptText = defaultSampleScript
        scrollOffset = 0
    }
    
    public func saveSettings() {
        UserDefaults.standard.set(speedMultiplier, forKey: speedMultiplierKey)
        UserDefaults.standard.set(fontSize, forKey: fontKey)
        UserDefaults.standard.set(colorTheme.rawValue, forKey: themeKey)
        saveScript()
    }
    
    private func saveScript() {
        UserDefaults.standard.set(scriptText, forKey: scriptKey)
    }
    
    private func loadSettings() {
        let storedMultiplier = UserDefaults.standard.double(forKey: speedMultiplierKey)
        if storedMultiplier >= 0.5 && storedMultiplier <= 4.0 {
            self.speedMultiplier = storedMultiplier
        }
        
        let storedFont = UserDefaults.standard.double(forKey: fontKey)
        if storedFont >= 14 { self.fontSize = storedFont }
        
        if let storedTheme = UserDefaults.standard.string(forKey: themeKey),
           let theme = PrompterColorTheme(rawValue: storedTheme) {
            self.colorTheme = theme
        }
        
        let wasCleared = UserDefaults.standard.bool(forKey: clearedKey)
        if let storedScript = UserDefaults.standard.string(forKey: scriptKey) {
            if storedScript.isEmpty && wasCleared {
                self.scriptText = ""
            } else if !storedScript.isEmpty {
                self.scriptText = storedScript
            } else {
                self.scriptText = defaultSampleScript
            }
        } else {
            self.scriptText = defaultSampleScript
        }
    }
    
    public var defaultSampleScript: String {
        """
        Welcome to the Notch Camera Teleprompter.
        
        Look directly at this glowing line. Notice how looking right here locks your gaze straight into your MacBook FaceTime camera lens.
        
        Whether you are recording a YouTube video, delivering a keynote presentation, pitching to investors, or leading a meeting, your audience will feel that you are maintaining 100% direct eye contact with them.
        
        Teleprompter Controls:
        1. Press Spacebar or tap the canvas at any time to Play / Pause.
        2. Use your trackpad or mouse wheel to smoothly scrub up and down.
        3. Click 'Edit' in the top-left toolbar to paste your presentation script or notes.
        4. Adjust your scroll speed using the slider or quick presets (0.5x, 1x, 2x, etc.).
        5. Change your font size and color themes for maximum comfort.
        
        With great power comes great responsibility. Have a fantastic presentation!
        """
    }
}
