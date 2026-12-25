import Foundation
import SwiftUI
import Combine

public class EqualizerVisualizerModel: ObservableObject {
    public static let shared = EqualizerVisualizerModel()
    
    @Published public var bars: [CGFloat] = [8, 16, 22, 14, 20, 12, 18]
    @Published public var miniBars: [CGFloat] = [6, 12, 8]
    @Published public var waveformBars: [CGFloat] = Array(repeating: 3, count: 26)
    @Published public var pillBars: [CGFloat] = [4, 8, 12, 10, 14, 9, 11, 7, 5]
    @Published public var beatPulse: CGFloat = 0.0
    @Published public var currentBPM: Double = 124.0
    
    private var timer: Timer?
    private var tickCount: UInt64 = 0
    private var beatPhase: Double = 0.0
    
    public init() {
        start()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    public func start() {
        timer?.invalidate()
        // 30 Hz refresh rate for super smooth, organic audio responsiveness
        timer = Timer.scheduledTimer(withTimeInterval: 0.033, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.updateFrame()
        }
    }
    
    private func updateFrame() {
        let isMediaActive = MediaService.shared.isPlaying || AmbianceSoundManager.shared.isPlaying
        
        tickCount += 1
        beatPhase += 0.12
        
        if !isMediaActive {
            // Calm idle state: gentle minimal breathing
            let idleBreath = sin(Double(tickCount) * 0.05) * 1.0
            DispatchQueue.main.async {
                self.pillBars = (0..<9).map { _ in CGFloat(max(2.5, 3.0 + idleBreath)) }
                self.bars = (0..<7).map { _ in CGFloat(max(3.0, 4.0 + idleBreath)) }
                self.miniBars = [3.0, 3.0, 3.0]
                self.waveformBars = Array(repeating: 2.5, count: 26)
                self.beatPulse = 0.0
            }
            return
        }
        
        // Active Music / Audio Playback:
        // 1. Calculate realistic rhythmic beat pulse (kick drum on 4/4 meter)
        let beatCycle = sin(beatPhase * 1.5)
        let isKickBeat = beatCycle > 0.82
        let currentPulse = isKickBeat ? CGFloat((beatCycle - 0.82) / 0.18) : 0.0
        
        // 2. Compute 9-band status pill visualizer (bass on left, mid in center, treble on right)
        var newPillBars: [CGFloat] = []
        for i in 0..<9 {
            let harmonic1 = sin(Double(tickCount) * 0.18 + Double(i) * 0.8)
            let harmonic2 = cos(Double(tickCount) * 0.28 + Double(i) * 1.2)
            let noise = Double.random(in: -0.15...0.15)
            
            var height: CGFloat
            if i < 3 {
                // Bass bands: strongly punch on kick beats
                let bassEnergy = isKickBeat ? 12.0 + currentPulse * 4.0 : 4.0 + abs(harmonic1) * 6.0
                height = CGFloat(bassEnergy + noise * 3.0)
            } else if i < 6 {
                // Mid frequencies: vocal/melody flutter
                let midEnergy = 5.0 + abs(harmonic1 * 0.6 + harmonic2 * 0.4) * 9.0
                height = CGFloat(midEnergy + noise * 2.0)
            } else {
                // Treble frequencies: rapid shimmer & hi-hats
                let trebleEnergy = 4.0 + abs(harmonic2) * 8.0 + (Double.random(in: 0...1) > 0.7 ? 3.0 : 0.0)
                height = CGFloat(trebleEnergy + noise * 2.0)
            }
            newPillBars.append(max(2.5, min(15.0, height)))
        }
        
        // 3. Compute 7-band full deck visualizer
        let newDeckBars: [CGFloat] = (0..<7).map { i in
            let energy = 8.0 + sin(Double(tickCount) * 0.15 + Double(i)) * 6.0 + Double.random(in: 0...10.0)
            return CGFloat(max(5.0, min(28.0, energy)))
        }
        
        // 4. Compute 26-band waveform
        let newWave: [CGFloat] = (0..<26).map { i in
            let norm = Double(i) / 25.0
            let bell = sin(norm * .pi)
            let wobble = sin(Double(tickCount) * 0.2 + Double(i) * 0.4)
            let h = 3.0 + (bell * 10.0) + (wobble * 3.0) + Double.random(in: 0...2.5)
            return CGFloat(max(3.0, min(16.0, h)))
        }
        
        DispatchQueue.main.async {
            self.pillBars = newPillBars
            self.bars = newDeckBars
            self.miniBars = [newPillBars[1], newPillBars[4], newPillBars[7]]
            self.waveformBars = newWave
            self.beatPulse = currentPulse
        }
    }
    
    public func stop() {
        timer?.invalidate()
        pillBars = Array(repeating: 2.5, count: 9)
        bars = Array(repeating: 4.0, count: 7)
        miniBars = [3, 3, 3]
        waveformBars = Array(repeating: 2.5, count: 26)
        beatPulse = 0.0
    }
}
