import Foundation

public class SoundManager {
    public static let shared = SoundManager()
    
    private init() {}
    
    public enum PetSound {
        case pop, crunch, chirp, purr, alert
    }
    
    public func play(_ sound: PetSound) {
        // Completely silent - audio disabled as requested
    }
}
