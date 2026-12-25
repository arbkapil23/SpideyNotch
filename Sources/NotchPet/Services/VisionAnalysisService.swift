import Foundation
import AppKit
import Vision

public struct VisionAnalysisResult: Equatable {
    public let detectedObjects: [String]
    public let recognizedText: [String]
    public let faceCount: Int
    public let dimensions: CGSize
    public let summary: String
    
    public init(
        detectedObjects: [String] = [],
        recognizedText: [String] = [],
        faceCount: Int = 0,
        dimensions: CGSize = .zero,
        summary: String = ""
    ) {
        self.detectedObjects = detectedObjects
        self.recognizedText = recognizedText
        self.faceCount = faceCount
        self.dimensions = dimensions
        self.summary = summary
    }
}

public class VisionAnalysisService {
    public static let shared = VisionAnalysisService()
    
    private init() {}
    
    public func analyzeImage(at url: URL) async -> VisionAnalysisResult {
        guard let image = NSImage(contentsOf: url) else {
            return VisionAnalysisResult(summary: "Unable to load image file at \(url.lastPathComponent)")
        }
        return await analyzeImage(image)
    }
    
    public func analyzeImage(_ image: NSImage) async -> VisionAnalysisResult {
        guard let cgImage = extractCGImage(from: image) else {
            return VisionAnalysisResult(summary: "Unable to extract image bitmap for analysis.")
        }
        
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        let dimensions = CGSize(width: width, height: height)
        
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                var detectedObjects: [String] = []
                var recognizedText: [String] = []
                var faceCount = 0
                
                let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
                
                // 1. Text Recognition (OCR) - High accuracy
                let textRequest = VNRecognizeTextRequest { request, error in
                    guard error == nil, let observations = request.results as? [VNRecognizedTextObservation] else { return }
                    recognizedText = observations.compactMap { $0.topCandidates(1).first?.string }
                }
                textRequest.recognitionLevel = .accurate
                textRequest.usesLanguageCorrection = true
                
                // 2. Scene & Object Classification
                let classifyRequest = VNClassifyImageRequest { request, error in
                    guard error == nil, let observations = request.results as? [VNClassificationObservation] else { return }
                    detectedObjects = observations
                        .filter { $0.confidence >= 0.08 }
                        .prefix(8)
                        .map { obs in
                            let cleanName = obs.identifier
                                .replacingOccurrences(of: "_", with: " ")
                                .capitalized
                            return "\(cleanName) (\(Int(obs.confidence * 100))%)"
                        }
                }
                
                // 3. Face Detection
                let faceRequest = VNDetectFaceRectanglesRequest { request, error in
                    guard error == nil, let observations = request.results as? [VNFaceObservation] else { return }
                    faceCount = observations.count
                }
                
                do {
                    try handler.perform([textRequest, classifyRequest, faceRequest])
                } catch {
                    print("Vision analysis error: \(error)")
                }
                
                // Formulate tactical summary
                var summaryParts: [String] = []
                summaryParts.append("Resolution: \(Int(width)) × \(Int(height)) pixels")
                if !detectedObjects.isEmpty {
                    summaryParts.append("Detected Scene & Objects: " + detectedObjects.joined(separator: ", "))
                }
                if faceCount > 0 {
                    summaryParts.append("Detected \(faceCount) human face\(faceCount == 1 ? "" : "s")")
                }
                if !recognizedText.isEmpty {
                    let preview = recognizedText.prefix(8).joined(separator: " \n ")
                    summaryParts.append("Extracted Text Content:\n\(preview)")
                }
                
                let summary = summaryParts.joined(separator: "\n\n")
                
                let result = VisionAnalysisResult(
                    detectedObjects: detectedObjects,
                    recognizedText: recognizedText,
                    faceCount: faceCount,
                    dimensions: dimensions,
                    summary: summary
                )
                
                continuation.resume(returning: result)
            }
        }
    }
    
    private func extractCGImage(from image: NSImage) -> CGImage? {
        if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            return cg
        }
        var rect = CGRect(origin: .zero, size: image.size)
        if let cg = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) {
            return cg
        }
        if let tiff = image.tiffRepresentation,
           let rep = NSBitmapImageRep(data: tiff),
           let cg = rep.cgImage {
            return cg
        }
        
        let w = max(1, Int(image.size.width))
        let h = max(1, Int(image.size.height))
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        
        let graphicsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphicsCtx
        image.draw(in: CGRect(x: 0, y: 0, width: w, height: h))
        NSGraphicsContext.restoreGraphicsState()
        return ctx.makeImage()
    }
}
