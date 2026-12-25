import Foundation
import Combine
import SwiftUI

public struct AIModelUsageMetric: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let provider: String
    public let currentModel: String
    public var totalTokens: Int
    public var totalRequests: Int
    public var averageLatencyMs: Int
    public var lastUsedDate: Date?
    
    public init(
        id: String,
        name: String,
        provider: String,
        currentModel: String,
        totalTokens: Int = 0,
        totalRequests: Int = 0,
        averageLatencyMs: Int = 0,
        lastUsedDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.provider = provider
        self.currentModel = currentModel
        self.totalTokens = totalTokens
        self.totalRequests = totalRequests
        self.averageLatencyMs = averageLatencyMs
        self.lastUsedDate = lastUsedDate
    }
}

public class AIModelTelemetryService: ObservableObject {
    public static let shared = AIModelTelemetryService()
    
    @Published public var claudeMetric: AIModelUsageMetric
    @Published public var gptMetric: AIModelUsageMetric
    @Published public var geminiMetric: AIModelUsageMetric
    
    private let storageKey = "NotchPet_AIModelTelemetryData_v2"
    
    public init() {
        // Zero fake data by default: actual counts begin when user queries models with their API keys
        self.claudeMetric = AIModelUsageMetric(
            id: "claude",
            name: "Claude",
            provider: "Anthropic",
            currentModel: "Claude 3.5 Sonnet",
            totalTokens: 0,
            totalRequests: 0,
            averageLatencyMs: 0
        )
        
        self.gptMetric = AIModelUsageMetric(
            id: "gpt",
            name: "ChatGPT",
            provider: "OpenAI",
            currentModel: "GPT-4o",
            totalTokens: 0,
            totalRequests: 0,
            averageLatencyMs: 0
        )
        
        self.geminiMetric = AIModelUsageMetric(
            id: "gemini",
            name: "Gemini",
            provider: "Google DeepMind",
            currentModel: "Gemini 1.5 Flash",
            totalTokens: 0,
            totalRequests: 0,
            averageLatencyMs: 0
        )
        
        loadSavedMetrics()
    }
    
    public func recordUsage(modelId: String, tokens: Int, latencyMs: Int) {
        let now = Date()
        switch modelId.lowercased() {
        case "claude":
            claudeMetric.totalTokens += max(0, tokens)
            claudeMetric.totalRequests += 1
            if claudeMetric.averageLatencyMs == 0 {
                claudeMetric.averageLatencyMs = latencyMs
            } else {
                claudeMetric.averageLatencyMs = (claudeMetric.averageLatencyMs + latencyMs) / 2
            }
            claudeMetric.lastUsedDate = now
        case "gpt", "chatgpt":
            gptMetric.totalTokens += max(0, tokens)
            gptMetric.totalRequests += 1
            if gptMetric.averageLatencyMs == 0 {
                gptMetric.averageLatencyMs = latencyMs
            } else {
                gptMetric.averageLatencyMs = (gptMetric.averageLatencyMs + latencyMs) / 2
            }
            gptMetric.lastUsedDate = now
        case "gemini":
            geminiMetric.totalTokens += max(0, tokens)
            geminiMetric.totalRequests += 1
            if geminiMetric.averageLatencyMs == 0 {
                geminiMetric.averageLatencyMs = latencyMs
            } else {
                geminiMetric.averageLatencyMs = (geminiMetric.averageLatencyMs + latencyMs) / 2
            }
            geminiMetric.lastUsedDate = now
        default:
            break
        }
        
        saveMetrics()
    }
    
    public func resetMetrics() {
        claudeMetric = AIModelUsageMetric(id: "claude", name: "Claude", provider: "Anthropic", currentModel: "Claude 3.5 Sonnet")
        gptMetric = AIModelUsageMetric(id: "gpt", name: "ChatGPT", provider: "OpenAI", currentModel: "GPT-4o")
        geminiMetric = AIModelUsageMetric(id: "gemini", name: "Gemini", provider: "Google DeepMind", currentModel: "Gemini 1.5 Flash")
        saveMetrics()
    }
    
    private func saveMetrics() {
        let metrics = [claudeMetric, gptMetric, geminiMetric]
        if let data = try? JSONEncoder().encode(metrics) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadSavedMetrics() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let metrics = try? JSONDecoder().decode([AIModelUsageMetric].self, from: data) {
            for m in metrics {
                if m.id == "claude" { self.claudeMetric = m }
                if m.id == "gpt" { self.gptMetric = m }
                if m.id == "gemini" { self.geminiMetric = m }
            }
        }
    }
}
