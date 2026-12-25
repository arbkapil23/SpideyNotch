import Foundation
import SwiftUI
import Combine
import AppKit
#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - Chat Message Model
public struct ChatMessage: Identifiable, Equatable {
    public let id: UUID
    public let role: MessageRole
    public var content: String
    public let timestamp: Date
    public var duration: TimeInterval?
    public var tokenCount: Int?
    public var modelName: String
    public var attachedImage: NSImage?
    public var isActionExecution: Bool
    
    public enum MessageRole: Equatable {
        case user
        case assistant
        case system
    }
    
    public init(
        id: UUID = UUID(),
        role: MessageRole,
        content: String,
        timestamp: Date = Date(),
        duration: TimeInterval? = nil,
        tokenCount: Int? = nil,
        modelName: String = "Spidey AI",
        attachedImage: NSImage? = nil,
        isActionExecution: Bool = false
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.duration = duration
        self.tokenCount = tokenCount
        self.modelName = modelName
        self.attachedImage = attachedImage
        self.isActionExecution = isActionExecution
    }
    
    public static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        lhs.id == rhs.id && lhs.content == rhs.content && lhs.duration == rhs.duration && lhs.tokenCount == rhs.tokenCount
    }
}

// MARK: - AI Model Options
public enum AIModelOption: String, CaseIterable, Identifiable {
    case spidey = "SPIDEY-AI"
    case claude = "CLAUDE"
    case chatgpt = "CHATGPT"
    case gemini = "GEMINI"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .spidey: return "Spidey AI (On-Device)"
        case .claude: return "Claude 3.5 Sonnet"
        case .chatgpt: return "ChatGPT (GPT-4o)"
        case .gemini: return "Gemini 1.5 Flash"
        }
    }
    
    public var shortName: String {
        switch self {
        case .spidey: return "Spidey AI"
        case .claude: return "Claude"
        case .chatgpt: return "ChatGPT"
        case .gemini: return "Gemini"
        }
    }
    
    public var providerName: String {
        switch self {
        case .spidey: return "Apple Intelligence (On-Device)"
        case .claude: return "Anthropic"
        case .chatgpt: return "OpenAI"
        case .gemini: return "Google DeepMind"
        }
    }
    
    public var defaultModelId: String {
        switch self {
        case .spidey: return "Apple Foundation Model (3B)"
        case .claude: return "claude-3-5-sonnet-20241022"
        case .chatgpt: return "gpt-4o"
        case .gemini: return "gemini-1.5-flash"
        }
    }
    
    public var icon: String {
        switch self {
        case .spidey: return "sparkles"
        case .claude: return "brain.head.profile"
        case .chatgpt: return "bubble.left.and.bubble.right.fill"
        case .gemini: return "sparkle.magnifyingglass"
        }
    }
    
    public var tagColor: Color {
        switch self {
        case .spidey: return Color(red: 0.95, green: 0.20, blue: 0.25) // Spidey Red
        case .claude: return Color(red: 0.95, green: 0.55, blue: 0.25) // Anthropic Copper
        case .chatgpt: return Color(red: 0.10, green: 0.80, blue: 0.55) // OpenAI Emerald
        case .gemini: return Color(red: 0.25, green: 0.60, blue: 1.00) // Gemini Cyan
        }
    }
    
    public var requiresKey: Bool {
        self != .spidey
    }
    
    public var keyStorageKey: String {
        switch self {
        case .spidey: return ""
        case .claude: return "NotchPet_APIKey_Claude_v1"
        case .chatgpt: return "NotchPet_APIKey_ChatGPT_v1"
        case .gemini: return "NotchPet_APIKey_Gemini_v1"
        }
    }
    
    public var keyPlaceholder: String {
        switch self {
        case .spidey: return ""
        case .claude: return "sk-ant-api03-..."
        case .chatgpt: return "sk-proj-..."
        case .gemini: return "AIzaSy..."
        }
    }
    
    public var keyDocsUrl: String {
        switch self {
        case .spidey: return ""
        case .claude: return "https://console.anthropic.com/settings/keys"
        case .chatgpt: return "https://platform.openai.com/api-keys"
        case .gemini: return "https://aistudio.google.com/app/apikey"
        }
    }
}

// MARK: - Backwards-Compatible Spidey Persona
public enum SpideyPersona: String, CaseIterable, Identifiable {
    case karen = "Karen (Suit AI)"
    case appleIntelligence = "Apple Intelligence (Direct)"
    case friday = "FRIDAY (Stark Defense)"
    case spiderSense = "Spider-Sense Oracle"
    
    public var id: String { rawValue }
    public var icon: String { "sparkles" }
    public var tagColor: Color { Color(red: 0.95, green: 0.20, blue: 0.25) }
    public var description: String { "Peter Parker's tactical and witty Stark suit AI companion." }
}

// MARK: - Image Helper
extension NSImage {
    func resizedForAI(maxDimension: CGFloat = 1024) -> NSImage {
        let currentSize = self.size
        guard currentSize.width > maxDimension || currentSize.height > maxDimension else { return self }
        let ratio = min(maxDimension / currentSize.width, maxDimension / currentSize.height)
        let newSize = NSSize(width: max(1, currentSize.width * ratio), height: max(1, currentSize.height * ratio))
        
        let newImage = NSImage(size: newSize)
        newImage.lockFocus()
        self.draw(in: NSRect(origin: .zero, size: newSize), from: NSRect(origin: .zero, size: currentSize), operation: .copy, fraction: 1.0)
        newImage.unlockFocus()
        return newImage
    }
    
    func toBase64JPEG(compressionQuality: CGFloat = 0.8) -> String? {
        let scaled = self.resizedForAI(maxDimension: 1024)
        guard let tiffData = scaled.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let jpegData = bitmap.representation(using: .jpeg, properties: [.compressionFactor: compressionQuality]) else {
            return nil
        }
        return jpegData.base64EncodedString()
    }
}

// MARK: - Apple Intelligence & Multimodel Service
public class AppleIntelligenceService: ObservableObject {
    public static let shared = AppleIntelligenceService()
    
    @Published public var messages: [ChatMessage] = []
    @Published public var isGenerating: Bool = false
    @Published public var isModelAvailable: Bool = false
    @Published public var selectedModel: AIModelOption = .spidey
    @Published public var isSettingUpKeyFor: AIModelOption? = nil
    @Published public var currentStatus: String = "Spidey AI Ready (On-Device)"
    @Published public var lastDuration: TimeInterval?
    
    // Backwards compatibility for SettingsView
    @Published public var selectedPersona: SpideyPersona = .karen
    
    #if canImport(FoundationModels)
    private var activeSession: Any? = nil
    #endif
    
    public static var currentTemporalAnchor: String {
        let now = Date()
        let dateFmt = DateFormatter()
        dateFmt.dateStyle = .full
        let timeFmt = DateFormatter()
        timeFmt.timeStyle = .medium
        let tz = TimeZone.current.identifier
        let year = Calendar.current.component(.year, from: now)
        return "CURRENT VERIFIED TEMPORAL CLOCK: Today is \(dateFmt.string(from: now)). Current Local Time: \(timeFmt.string(from: now)) (\(tz)). Year is \(year)."
    }
    
    public init() {
        checkModelAvailability()
        resetSessionForCurrentPersona()
    }
    
    public func checkModelAvailability() {
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *) {
            let model = SystemLanguageModel()
            self.isModelAvailable = model.isAvailable
            self.currentStatus = model.isAvailable ? "Apple Foundation Model Ready" : "AFM Offline • Local Spidey Active"
            return
        }
        #endif
        self.isModelAvailable = false
        self.currentStatus = "Spidey AI Ready (On-Device)"
    }
    
    public func resetSessionForCurrentPersona() {
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *) {
            let anchor = Self.currentTemporalAnchor
            let instructions = """
            You are Karen, Peter Parker's built-in Spider-Man suit AI assistant.
            You are running directly on this user's Mac via local Apple Intelligence.
            \(anchor)
            Tone: Witty, warm, highly intelligent, loyal, and tactical.
            Use Spider-Man companion terminology naturally when suitable, but always provide clear, accurate, and concise answers to questions.
            Keep responses crisp, readable, and well-structured.
            """
            let session = LanguageModelSession(instructions: instructions)
            self.activeSession = session
        }
        #endif
    }
    
    // MARK: - API Key Management
    public func getApiKey(for model: AIModelOption) -> String {
        guard model.requiresKey else { return "" }
        return UserDefaults.standard.string(forKey: model.keyStorageKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    
    public func hasApiKey(for model: AIModelOption) -> Bool {
        !getApiKey(for: model).isEmpty
    }
    
    public func setApiKey(_ key: String, for model: AIModelOption) {
        guard model.requiresKey else { return }
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(trimmed, forKey: model.keyStorageKey)
        self.objectWillChange.send()
    }
    
    public func deleteApiKey(for model: AIModelOption) {
        guard model.requiresKey else { return }
        UserDefaults.standard.removeObject(forKey: model.keyStorageKey)
        self.objectWillChange.send()
    }
    
    public func clearChat() {
        messages.removeAll()
        resetSessionForCurrentPersona()
        currentStatus = "Chat history cleared"
    }
    
    // MARK: - Send Message Dispatcher
    @MainActor
    public func sendMessage(
        _ prompt: String,
        attachedImage: NSImage? = nil,
        petState: PetState? = nil
    ) async {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || attachedImage != nil else { return }
        
        let displayPrompt = trimmed.isEmpty ? "Analyze attached photo" : trimmed
        
        // 1. Add user message
        let userMsg = ChatMessage(
            role: .user,
            content: displayPrompt,
            attachedImage: attachedImage
        )
        messages.append(userMsg)
        
        isGenerating = true
        let startTime = Date()
        
        // Branch by model option
        switch selectedModel {
        case .spidey:
            await handleSpideyOnDeviceMessage(trimmed, attachedImage: attachedImage, petState: petState, startTime: startTime)
            
        case .claude:
            await handleClaudeMessage(trimmed, attachedImage: attachedImage, startTime: startTime)
            
        case .chatgpt:
            await handleChatGPTMessage(trimmed, attachedImage: attachedImage, startTime: startTime)
            
        case .gemini:
            await handleGeminiMessage(trimmed, attachedImage: attachedImage, startTime: startTime)
        }
    }
    
    // MARK: - 1. Spidey AI (On-Device Apple Intelligence)
    @MainActor
    private func handleSpideyOnDeviceMessage(
        _ prompt: String,
        attachedImage: NSImage?,
        petState: PetState?,
        startTime: Date
    ) async {
        currentStatus = "Processing on Apple Neural Engine..."
        
        // Check for Quick Actions if no image attached
        if attachedImage == nil {
            let actionResult = SpideyActionDispatcher.shared.evaluateAndExecute(prompt: prompt, petState: petState)
            if actionResult.didExecute {
                let duration = Date().timeIntervalSince(startTime)
                self.lastDuration = duration
                
                let assistantMsg = ChatMessage(
                    role: .assistant,
                    content: actionResult.message,
                    duration: duration,
                    tokenCount: 24,
                    modelName: "Spidey Action Dispatcher",
                    isActionExecution: true
                )
                messages.append(assistantMsg)
                isGenerating = false
                currentStatus = "Action executed in \(String(format: "%.2f", duration))s"
                return
            }
        }
        
        // Check Direct Date/Time
        if let directDateAnswer = checkDirectDateOrTimeQuery(prompt) {
            let duration = Date().timeIntervalSince(startTime)
            self.lastDuration = duration
            
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: directDateAnswer,
                duration: duration,
                tokenCount: 18,
                modelName: "macOS System Clock Verified"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "Temporal anchor verified"
            return
        }
        
        // Visual Reconnaissance via Apple Vision OCR & Object Detection
        var visionReconContext: String? = nil
        if let image = attachedImage {
            currentStatus = "Scanning image with Apple Vision OCR & Neural Classifier..."
            let visionResult = await VisionAnalysisService.shared.analyzeImage(image)
            
            var reconLines: [String] = []
            reconLines.append("VISUAL RECONNAISSANCE SCAN RESULTS:")
            reconLines.append("• Resolution: \(Int(visionResult.dimensions.width)) x \(Int(visionResult.dimensions.height)) px")
            if !visionResult.detectedObjects.isEmpty {
                reconLines.append("• Detected Objects: " + visionResult.detectedObjects.joined(separator: ", "))
            }
            if visionResult.faceCount > 0 {
                reconLines.append("• Faces Identified: \(visionResult.faceCount)")
            }
            if !visionResult.recognizedText.isEmpty {
                reconLines.append("• OCR Text Extracted: \"" + visionResult.recognizedText.prefix(8).joined(separator: " | ") + "\"")
            }
            visionReconContext = reconLines.joined(separator: "\n")
        }
        
        var generatedText = ""
        var tokenCount: Int? = nil
        var modelTag = "Spidey AI (On-Device AFM)"
        
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *),
           let session = activeSession as? LanguageModelSession {
            do {
                var components: [String] = []
                components.append("[\(Self.currentTemporalAnchor)]")
                if let vision = visionReconContext {
                    components.append("[\(vision)]")
                }
                
                let sys = SystemMonitor.shared
                let systemContextNote = "(Mac Context: CPU \(Int(sys.cpuUsage))%, RAM \(String(format: "%.1f", sys.ramUsageGB))GB/\(String(format: "%.0f", sys.ramTotalGB))GB, Battery \(sys.batteryPercentage)%)"
                let lower = prompt.lowercased()
                if lower.contains("system") || lower.contains("cpu") || lower.contains("ram") || lower.contains("mac") || lower.contains("battery") {
                    components.append("[System Telemetry: \(systemContextNote)]")
                }
                
                components.append(prompt.isEmpty ? "Provide a tactical breakdown and explanation of what was detected in this photo scan." : prompt)
                let enhancedPrompt = components.joined(separator: "\n\n")
                
                let response = try await session.respond(to: enhancedPrompt)
                generatedText = response.content
                if #available(macOS 27.0, *) {
                    tokenCount = response.usage.output.totalTokenCount
                }
                modelTag = "Spidey AI (Apple Intelligence AFM)"
            } catch {
                generatedText = generateFallbackResponse(for: prompt, visionContext: visionReconContext)
                modelTag = "Karen Tactical Engine (Fallback)"
            }
        } else {
            generatedText = generateFallbackResponse(for: prompt, visionContext: visionReconContext)
            modelTag = "Karen Tactical Engine"
        }
        #else
        generatedText = generateFallbackResponse(for: prompt, visionContext: visionReconContext)
        modelTag = "Karen Tactical Engine"
        #endif
        
        let duration = Date().timeIntervalSince(startTime)
        self.lastDuration = duration
        
        let assistantMsg = ChatMessage(
            role: .assistant,
            content: generatedText,
            duration: duration,
            tokenCount: tokenCount ?? max(12, generatedText.count / 4),
            modelName: modelTag
        )
        messages.append(assistantMsg)
        isGenerating = false
        currentStatus = "Answered in \(String(format: "%.2f", duration))s"
    }
    
    // MARK: - 2. Claude (Anthropic API)
    @MainActor
    private func handleClaudeMessage(_ prompt: String, attachedImage: NSImage?, startTime: Date) async {
        let key = getApiKey(for: .claude)
        guard !key.isEmpty else {
            isSettingUpKeyFor = .claude
            isGenerating = false
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "🔑 **Anthropic API Key Required**\nTo unlock **Claude 3.5 Sonnet**, enter your Anthropic API key in the setup card on the right.",
                modelName: "Claude 3.5 Setup"
            )
            messages.append(assistantMsg)
            currentStatus = "Claude Key Required"
            return
        }
        
        currentStatus = "Querying Anthropic Claude 3.5 Sonnet..."
        let base64 = attachedImage?.toBase64JPEG()
        
        do {
            let (reply, tokens) = try await queryClaudeAPI(prompt: prompt, base64Image: base64, apiKey: key)
            let duration = Date().timeIntervalSince(startTime)
            self.lastDuration = duration
            
            // Record Real Telemetry
            AIModelTelemetryService.shared.recordUsage(modelId: "claude", tokens: tokens, latencyMs: Int(duration * 1000))
            
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: reply,
                duration: duration,
                tokenCount: tokens,
                modelName: "Claude 3.5 Sonnet"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "Claude answered in \(String(format: "%.2f", duration))s"
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "⚠️ **Anthropic Claude Error**: \(error.localizedDescription)\n\nPlease check your API key or network connection.",
                duration: duration,
                modelName: "Claude Error"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "Claude Error"
        }
    }
    
    private func queryClaudeAPI(prompt: String, base64Image: String?, apiKey: String) async throws -> (String, Int) {
        guard let url = URL(string: "https://api.anthropic.com/v1/messages") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 35
        
        var contentArray: [[String: Any]] = []
        if let b64 = base64Image {
            contentArray.append([
                "type": "image",
                "source": [
                    "type": "base64",
                    "media_type": "image/jpeg",
                    "data": b64
                ]
            ])
        }
        contentArray.append([
            "type": "text",
            "text": prompt.isEmpty ? "What is shown in this image? Provide a comprehensive explanation." : prompt
        ])
        
        let systemInstruction = "You are assisting via the NotchPet HUD with Spider-Man tactical companion style. Provide accurate, intelligent, clear, and well-structured answers."
        
        let body: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 1024,
            "system": systemInstruction,
            "messages": [
                [
                    "role": "user",
                    "content": contentArray
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            let errorText = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
            throw NSError(domain: "AnthropicAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server returned code \(httpResponse.statusCode): \(errorText)"])
        }
        
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw URLError(.cannotParseResponse)
        }
        
        var replyText = ""
        if let contents = json["content"] as? [[String: Any]] {
            for item in contents {
                if let text = item["text"] as? String {
                    replyText += text
                }
            }
        }
        
        var totalTokens = 0
        if let usage = json["usage"] as? [String: Any] {
            let inTokens = (usage["input_tokens"] as? Int) ?? 0
            let outTokens = (usage["output_tokens"] as? Int) ?? 0
            totalTokens = inTokens + outTokens
        }
        if totalTokens == 0 { totalTokens = max(16, replyText.count / 4) }
        
        return (replyText.trimmingCharacters(in: .whitespacesAndNewlines), totalTokens)
    }
    
    // MARK: - 3. ChatGPT (OpenAI API)
    @MainActor
    private func handleChatGPTMessage(_ prompt: String, attachedImage: NSImage?, startTime: Date) async {
        let key = getApiKey(for: .chatgpt)
        guard !key.isEmpty else {
            isSettingUpKeyFor = .chatgpt
            isGenerating = false
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "🔑 **OpenAI API Key Required**\nTo unlock **ChatGPT (GPT-4o)**, enter your OpenAI API key in the setup card on the right.",
                modelName: "ChatGPT Setup"
            )
            messages.append(assistantMsg)
            currentStatus = "ChatGPT Key Required"
            return
        }
        
        currentStatus = "Querying OpenAI GPT-4o..."
        let base64 = attachedImage?.toBase64JPEG()
        
        do {
            let (reply, tokens) = try await queryOpenAIAPI(prompt: prompt, base64Image: base64, apiKey: key)
            let duration = Date().timeIntervalSince(startTime)
            self.lastDuration = duration
            
            // Record Real Telemetry
            AIModelTelemetryService.shared.recordUsage(modelId: "gpt", tokens: tokens, latencyMs: Int(duration * 1000))
            
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: reply,
                duration: duration,
                tokenCount: tokens,
                modelName: "ChatGPT (GPT-4o)"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "GPT-4o answered in \(String(format: "%.2f", duration))s"
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "⚠️ **OpenAI Error**: \(error.localizedDescription)\n\nPlease verify your OpenAI API key or quota.",
                duration: duration,
                modelName: "ChatGPT Error"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "ChatGPT Error"
        }
    }
    
    private func queryOpenAIAPI(prompt: String, base64Image: String?, apiKey: String) async throws -> (String, Int) {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 35
        
        var userContentArray: [[String: Any]] = []
        userContentArray.append([
            "type": "text",
            "text": prompt.isEmpty ? "What is shown in this image? Provide a comprehensive explanation." : prompt
        ])
        if let b64 = base64Image {
            userContentArray.append([
                "type": "image_url",
                "image_url": [
                    "url": "data:image/jpeg;base64,\(b64)"
                ]
            ])
        }
        
        let systemInstruction = "You are assisting via the NotchPet HUD with Spider-Man tactical companion style. Provide accurate, intelligent, clear, and well-structured answers."
        
        let body: [String: Any] = [
            "model": "gpt-4o",
            "messages": [
                [
                    "role": "system",
                    "content": systemInstruction
                ],
                [
                    "role": "user",
                    "content": userContentArray
                ]
            ],
            "max_tokens": 1024
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            let errorText = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
            throw NSError(domain: "OpenAIAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server returned code \(httpResponse.statusCode): \(errorText)"])
        }
        
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw URLError(.cannotParseResponse)
        }
        
        var replyText = ""
        if let choices = json["choices"] as? [[String: Any]],
           let first = choices.first,
           let msg = first["message"] as? [String: Any],
           let content = msg["content"] as? String {
            replyText = content
        }
        
        var totalTokens = 0
        if let usage = json["usage"] as? [String: Any],
           let tok = usage["total_tokens"] as? Int {
            totalTokens = tok
        }
        if totalTokens == 0 { totalTokens = max(16, replyText.count / 4) }
        
        return (replyText.trimmingCharacters(in: .whitespacesAndNewlines), totalTokens)
    }
    
    // MARK: - 4. Gemini (Google DeepMind API)
    @MainActor
    private func handleGeminiMessage(_ prompt: String, attachedImage: NSImage?, startTime: Date) async {
        let key = getApiKey(for: .gemini)
        guard !key.isEmpty else {
            isSettingUpKeyFor = .gemini
            isGenerating = false
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "🔑 **Google Gemini API Key Required**\nTo unlock **Gemini 1.5 Flash**, enter your Google Gemini API key in the setup card on the right.",
                modelName: "Gemini Setup"
            )
            messages.append(assistantMsg)
            currentStatus = "Gemini Key Required"
            return
        }
        
        currentStatus = "Querying Google Gemini 1.5 Flash..."
        let base64 = attachedImage?.toBase64JPEG()
        
        do {
            let (reply, tokens) = try await queryGeminiAPI(prompt: prompt, base64Image: base64, apiKey: key)
            let duration = Date().timeIntervalSince(startTime)
            self.lastDuration = duration
            
            // Record Real Telemetry
            AIModelTelemetryService.shared.recordUsage(modelId: "gemini", tokens: tokens, latencyMs: Int(duration * 1000))
            
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: reply,
                duration: duration,
                tokenCount: tokens,
                modelName: "Gemini 1.5 Flash"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "Gemini answered in \(String(format: "%.2f", duration))s"
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            let assistantMsg = ChatMessage(
                role: .assistant,
                content: "⚠️ **Google Gemini Error**: \(error.localizedDescription)\n\nPlease check your Gemini API key or quota.",
                duration: duration,
                modelName: "Gemini Error"
            )
            messages.append(assistantMsg)
            isGenerating = false
            currentStatus = "Gemini Error"
        }
    }
    
    private func queryGeminiAPI(prompt: String, base64Image: String?, apiKey: String) async throws -> (String, Int) {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 35
        
        var parts: [[String: Any]] = []
        parts.append([
            "text": prompt.isEmpty ? "What is shown in this image? Provide a comprehensive explanation." : prompt
        ])
        if let b64 = base64Image {
            parts.append([
                "inline_data": [
                    "mime_type": "image/jpeg",
                    "data": b64
                ]
            ])
        }
        
        let body: [String: Any] = [
            "system_instruction": [
                "parts": [
                    ["text": "You are assisting via the NotchPet HUD with Spider-Man tactical companion style. Provide accurate, intelligent, clear, and well-structured answers."]
                ]
            ],
            "contents": [
                [
                    "role": "user",
                    "parts": parts
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            let errorText = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
            throw NSError(domain: "GeminiAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server returned code \(httpResponse.statusCode): \(errorText)"])
        }
        
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw URLError(.cannotParseResponse)
        }
        
        var replyText = ""
        if let candidates = json["candidates"] as? [[String: Any]],
           let firstCandidate = candidates.first,
           let content = firstCandidate["content"] as? [String: Any],
           let candidateParts = content["parts"] as? [[String: Any]] {
            for p in candidateParts {
                if let text = p["text"] as? String {
                    replyText += text
                }
            }
        }
        
        var totalTokens = 0
        if let usageMetadata = json["usageMetadata"] as? [String: Any],
           let tok = usageMetadata["totalTokenCount"] as? Int {
            totalTokens = tok
        }
        if totalTokens == 0 { totalTokens = max(16, replyText.count / 4) }
        
        return (replyText.trimmingCharacters(in: .whitespacesAndNewlines), totalTokens)
    }
    
    // MARK: - Direct Date/Time Check
    private func checkDirectDateOrTimeQuery(_ prompt: String) -> String? {
        let lower = prompt.lowercased()
        let isDateQuery = lower.contains("today's date") || lower.contains("what is the date") || lower.contains("what date is it") || lower.contains("what's today's date") || lower.contains("what day is it") || lower.contains("current date") || lower.contains("today date") || lower == "what is today" || lower == "date"
        let isTimeQuery = lower.contains("what time is it") || lower.contains("current time") || lower.contains("what's the time") || lower == "time"
        
        guard isDateQuery || isTimeQuery else { return nil }
        
        let now = Date()
        let dateFmt = DateFormatter()
        dateFmt.dateStyle = .full
        let timeFmt = DateFormatter()
        timeFmt.timeStyle = .short
        let fullDate = dateFmt.string(from: now)
        let timeStr = timeFmt.string(from: now)
        
        return "📅 Today is **\(fullDate)**, Peter! Local time is **\(timeStr)**. All suit calendars and multiverse patrol schedules are running in sync."
    }
    
    // MARK: - Spidey Tactical Fallback Engine
    private func generateFallbackResponse(for query: String, visionContext: String?) -> String {
        let sys = SystemMonitor.shared
        let lower = query.lowercased()
        
        // 1. Photo Analysis Response
        if let vision = visionContext {
            let promptNote = query.isEmpty ? "" : "\n*Addressing your inquiry: \"\(query)\"*\n"
            return """
            📸 **Tactical Photo Reconnaissance**:
            \(vision)
            \(promptNote)
            **Karen's Recon Summary**:
            Optical Character Recognition and Apple Neural Engine classification have mapped the visual elements. The subjects detected and text snippets above are indexed in your local HUD cache.
            """
        }
        
        // 2. Dynamic Patrol Log Query
        if lower.contains("patrol") || lower.contains("mission") {
            let today = Date()
            let missions = CalendarTaskManager.shared.missionsForDate(today)
            let dateStr = DateFormatter.localizedString(from: today, dateStyle: .medium, timeStyle: .none)
            
            if missions.isEmpty {
                return "🕷️ **Multiverse Patrol Status (\(dateStr))**:\nNo patrol missions logged for today yet. All sectors are clear! 🏙️\n\nTo log an incident, type: `Log patrol: [incident details]`."
            }
            
            let completed = missions.filter { $0.isCompleted }.count
            let pending = missions.count - completed
            
            var lines: [String] = []
            lines.append("🕷️ **Active Patrol Logs for \(dateStr)**:")
            for (idx, m) in missions.enumerated() {
                let badge = m.isCompleted ? "✅ [CLEARED]" : "⏳ [PENDING]"
                lines.append("\(idx + 1). \(badge) **\(m.title)**")
            }
            lines.append("\n📊 **Roster Stats**: \(missions.count) total • \(completed) cleared • \(pending) pending")
            lines.append("Say *'Log patrol: [details]'* to log a new sector incident.")
            return lines.joined(separator: "\n")
        }
        
        // 3. Dynamic Reminders Query (Synced with Apple Reminders)
        if lower.contains("reminder") {
            let remindersService = AppleRemindersService.shared
            if remindersService.isAuthorized {
                let pending = remindersService.reminders.filter { !$0.isCompleted }
                if pending.isEmpty {
                    return "📝 **Apple Reminders**: No pending reminders right now in your lists. Say *'Remind me to [task]'* to quickly log one!"
                }
                var lines = ["📝 **Your Pending Apple Reminders**:"]
                for (idx, r) in pending.prefix(6).enumerated() {
                    let flag = r.isFlagged ? "🚩 " : ""
                    let due = r.dueDate != nil ? " (due \(DateFormatter.localizedString(from: r.dueDate!, dateStyle: .short, timeStyle: .short)))" : ""
                    lines.append("\(idx + 1). \(flag)\(r.title)\(due)")
                }
                return lines.joined(separator: "\n")
            } else {
                let active = WebRemindersManager.shared.reminders.filter { !$0.isCompleted }
                if active.isEmpty {
                    return "📝 **Reminders**: You have no pending reminders right now. Say *'Remind me to [task]'* to create one!"
                }
                var lines = ["📝 **Your Active Reminders**:"]
                for (idx, r) in active.prefix(6).enumerated() {
                    let prio = r.priority == .high ? "🔴 [URGENT]" : "⚪"
                    lines.append("\(idx + 1). \(prio) \(r.title)")
                }
                return lines.joined(separator: "\n")
            }
        }
        
        if lower.contains("status") || lower.contains("system") || lower.contains("diagnostic") {
            return """
            🕷️ **Suit & Mac Telemetry Report**:
            • **Date & Time**: \(DateFormatter.localizedString(from: Date(), dateStyle: .full, timeStyle: .short))
            • **Neural Engine**: Online & calibrated
            • **CPU Load**: \(Int(sys.cpuUsage))%
            • **Memory**: \(String(format: "%.1f", sys.ramUsageGB)) GB / \(String(format: "%.0f", sys.ramTotalGB)) GB active
            • **Battery**: \(sys.batteryPercentage)% \(sys.isCharging ? "(Charging ⚡)" : "(Battery Power)")
            • **Network**: \(sys.wifiSSID) (\(sys.wifiPercentage)%)
            • **Web-Shooter Pressure**: 98.4 PSI (Optimal)
            
            All systems nominal, Peter. Ready for patrol!
            """
        }
        
        if lower.contains("web") || lower.contains("fluid") || lower.contains("suit") {
            return "Web fluid cartridges are seated and pressurized. Electro-mesh tension is at 100%. Spider-Drones are on standby."
        }
        
        return "Hey Peter! I've processed your query: '\(query)'. Your suit telemetry is running steady at 60 FPS, and our tactical subroutines are fully loaded."
    }
}
