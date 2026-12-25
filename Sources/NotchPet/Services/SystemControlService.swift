import AppKit
import IOKit.pwr_mgt

public class SystemControlService: ObservableObject {
    public static let shared = SystemControlService()
    
    @Published public var isMicMuted: Bool = false
    @Published public var isCaffeineActive: Bool = false
    @Published public var outputVolume: Double = 0.5
    
    private var assertionID: IOPMAssertionID = 0
    
    public init() {
        fetchCurrentVolume()
    }
    
    public func fetchCurrentVolume() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let script = "output volume of (get volume settings)"
            if let output = self?.runAppleScript(script), let vol = Double(output.trimmingCharacters(in: .whitespacesAndNewlines)) {
                DispatchQueue.main.async {
                    self?.outputVolume = vol / 100.0
                }
            }
        }
    }
    
    public func setVolume(_ val: Double) {
        outputVolume = val
        let pct = Int(val * 100)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            _ = self?.runAppleScript("set volume output volume \(pct)")
        }
    }
    
    public func toggleDarkMode() {
        let script = "tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode"
        _ = runAppleScript(script)
    }
    
    public func toggleMicMute() {
        let script = "set volume input volume (if (input volume of (get volume settings)) > 0 then 0 else 100)"
        _ = runAppleScript(script)
        isMicMuted.toggle()
    }
    
    public func emptyTrash() -> Bool {
        let script = "tell application \"Finder\" to empty trash"
        return runAppleScript(script) != nil
    }
    
    public func lockScreen() {
        let script = "tell application \"System Events\" to keystroke \"q\" using {control down, command down}"
        _ = runAppleScript(script)
    }
    
    public func toggleKeepAwake() {
        if isCaffeineActive {
            IOPMAssertionRelease(assertionID)
            assertionID = 0
            isCaffeineActive = false
        } else {
            let reason = "Notch Buddy Keep Awake" as CFString
            let success = IOPMAssertionCreateWithName(
                kIOPMAssertionTypeNoDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                reason,
                &assertionID
            )
            if success == kIOReturnSuccess {
                isCaffeineActive = true
            }
        }
    }
    
    @discardableResult
    private func runAppleScript(_ source: String) -> String? {
        var error: NSDictionary?
        if let appleScript = NSAppleScript(source: source) {
            let res = appleScript.executeAndReturnError(&error)
            if error == nil {
                return res.stringValue
            }
        }
        return nil
    }
}
