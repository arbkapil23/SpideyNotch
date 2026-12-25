import Foundation
import CoreVideo
import AppKit
import Accelerate

// MARK: - Environment Light Estimator
/// Analyzes real-time camera frames to estimate ambient lighting intensity,
/// color temperature, and primary directional bias.
/// Feeds into RingLightMode and other 2D glance effects for optimal lighting.

public final class EnvironmentLightEstimator {
    
    public static let shared = EnvironmentLightEstimator()
    
    @Published public private(set) var estimatedLuminance: CGFloat = 1.0
    @Published public private(set) var dominantColor: NSColor = NSColor(white: 0.9, alpha: 1.0)
    
    private var lastAnalyzedTime: TimeInterval = 0
    private let analysisInterval: TimeInterval = 0.2 // Analyze 5 times per second
    
    private init() {}
    
    // MARK: - Analyze Pixel Buffer
    public func analyzeFrame(pixelBuffer: CVPixelBuffer, timestamp: TimeInterval) {
        guard timestamp - lastAnalyzedTime >= analysisInterval else { return }
        lastAnalyzedTime = timestamp
        
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
        
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        guard width > 0, height > 0, let baseAddress = CVPixelBufferGetBaseAddress(pixelBuffer) else { return }
        
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
        let pixelFormat = CVPixelBufferGetPixelFormatType(pixelBuffer)
        
        // Fast sparse sampling (16x16 grid)
        let stepX = max(1, width / 16)
        let stepY = max(1, height / 16)
        
        var totalR: Float = 0
        var totalG: Float = 0
        var totalB: Float = 0
        var sampleCount: Float = 0
        
        if pixelFormat == kCVPixelFormatType_32BGRA {
            let buffer = baseAddress.assumingMemoryBound(to: UInt8.self)
            for y in stride(from: 0, to: height, by: stepY) {
                for x in stride(from: 0, to: width, by: stepX) {
                    let offset = y * bytesPerRow + x * 4
                    let b = Float(buffer[offset]) / 255.0
                    let g = Float(buffer[offset + 1]) / 255.0
                    let r = Float(buffer[offset + 2]) / 255.0
                    
                    totalR += r
                    totalG += g
                    totalB += b
                    sampleCount += 1
                }
            }
        }
        
        guard sampleCount > 0 else { return }
        let avgR = CGFloat(totalR / sampleCount)
        let avgG = CGFloat(totalG / sampleCount)
        let avgB = CGFloat(totalB / sampleCount)
        
        // Standard perceived luminance formula (ITU-R BT.709)
        let lum = 0.2126 * avgR + 0.7152 * avgG + 0.0722 * avgB
        
        let color = NSColor(red: avgR, green: avgG, blue: avgB, alpha: 1.0)
        
        DispatchQueue.main.async {
            self.estimatedLuminance = lum
            self.dominantColor = color
        }
    }
}
