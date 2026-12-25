import AVFoundation
import Combine

public enum AmbianceSound: String, CaseIterable, Identifiable {
    case off = "Off"
    case rain = "Rain"
    case ocean = "Ocean"
    case forest = "Forest"
    case cafe = "Cafe"
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .off: return "Off"
        case .rain: return "Rain 🌧️"
        case .ocean: return "Ocean Waves 🌊"
        case .forest: return "Wind & Leaves 🍃"
        case .cafe: return "Coffee Shop ☕"
        }
    }
    
    public var icon: String {
        switch self {
        case .off: return "speaker.slash"
        case .rain: return "cloud.rain.fill"
        case .ocean: return "water.waves"
        case .forest: return "leaf.fill"
        case .cafe: return "cup.and.saucer.fill"
        }
    }
}

public class AmbianceSoundManager: ObservableObject {
    public static let shared = AmbianceSoundManager()
    
    @Published public var activeSound: AmbianceSound = .off
    @Published public var volume: Float = 0.5 {
        didSet {
            playerNode.volume = volume
        }
    }
    
    public var isPlaying: Bool {
        activeSound != .off
    }
    
    private var audioEngine = AVAudioEngine()
    private var playerNode = AVAudioPlayerNode()
    
    public init() {
        setupAudioEngine()
    }
    
    deinit {
        audioEngine.stop()
    }
    
    private func setupAudioEngine() {
        let mainMixer = audioEngine.mainMixerNode
        audioEngine.attach(playerNode)
        
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        audioEngine.connect(playerNode, to: mainMixer, format: format)
        
        do {
            try audioEngine.start()
        } catch {}
    }
    
    public func toggle(sound: AmbianceSound) {
        if activeSound == sound {
            setSound(.off)
        } else {
            setSound(sound)
        }
    }
    
    public func setSound(_ sound: AmbianceSound) {
        activeSound = sound
        if sound == .off {
            playerNode.stop()
            return
        }
        
        playPinkNoiseBuffer()
    }
    
    private func playPinkNoiseBuffer() {
        playerNode.stop()
        
        let sampleRate: Float = 44100.0
        let duration: Float = 3.0
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 2),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        
        buffer.frameLength = frameCount
        
        let channels = buffer.floatChannelData!
        var b0: Float = 0, b1: Float = 0, b2: Float = 0, b3: Float = 0, b4: Float = 0, b5: Float = 0, b6: Float = 0
        
        for i in 0..<Int(frameCount) {
            let white = Float.random(in: -1.0...1.0)
            b0 = 0.99886 * b0 + white * 0.0555179
            b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520
            b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522
            b5 = -0.7616 * b5 - white * 0.0168980
            let pink = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.05
            b6 = white * 0.115926
            
            channels[0][i] = pink
            channels[1][i] = pink
        }
        
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        playerNode.volume = volume
        playerNode.play()
    }
}
