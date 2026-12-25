import SwiftUI
import AppKit
import UniformTypeIdentifiers

public struct SpideyChatTabView: View {
    @ObservedObject var petState: PetState
    @StateObject private var aiService = AppleIntelligenceService.shared
    @StateObject private var aiTelemetry = AIModelTelemetryService.shared
    @State private var inputText: String = ""
    @State private var attachedImage: NSImage? = nil
    @State private var attachedImageName: String? = nil
    @State private var isDropTargeted: Bool = false
    @FocusState private var isInputFocused: Bool
    
    // API Key input field state
    @State private var keyInputText: String = ""
    @State private var isKeyFieldSecure: Bool = true
    
    // Quick prompt chips
    private let promptChips: [(title: String, prompt: String, icon: String)] = [
        ("Live Patrol Logs", "Show today's active patrol missions and logs", "shield.lefthalf.filled"),
        ("Recon Photo", "action:select_photo", "camera.viewfinder"),
        ("Suit Diagnostics", "What is my current Mac hardware and CPU load?", "cpu"),
        ("New Reminder", "action:prefill_reminder", "checklist")
    ]
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // Column 1: Main Conversation Interface (568 pt x 350 pt)
            VStack(spacing: 8) {
                chatHeader
                
                chatScrollView
                
                // Attached photo preview badge (if present)
                if let image = attachedImage {
                    attachedImageBanner(image: image)
                }
                
                inputBar
            }
            .padding(10)
            .frame(width: 568, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isDropTargeted
                        ? LinearGradient(colors: [Color.cyan, Color(red: 0.95, green: 0.20, blue: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(
                            colors: [
                                aiService.selectedModel.tagColor.opacity(0.45),
                                Color.white.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isDropTargeted ? 1.8 : 1.0
                    )
            )
            .onDrop(of: [.fileURL, .image], isTargeted: $isDropTargeted) { providers in
                handleDrop(providers: providers)
            }
            
            // Column 2: Model Matrix Hub & API Key Setup (276 pt x 350 pt)
            VStack(spacing: 8) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 8) {
                        modelMatrixSelectorCard
                        
                        if let setupModel = aiService.isSettingUpKeyFor {
                            apiKeySetupCard(for: setupModel)
                        } else {
                            currentModelInfoCard
                            suitQuickActionsCard
                        }
                    }
                }
            }
            .padding(10)
            .frame(width: 276, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                aiService.selectedModel.tagColor.opacity(0.40),
                                Color.white.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350, alignment: .top)
    }
    
    // MARK: - Column 1: Chat Header
    private var chatHeader: some View {
        HStack(spacing: 8) {
            // Model Glowing Orb
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [aiService.selectedModel.tagColor.opacity(0.8), Color.clear],
                            center: .center,
                            startRadius: 2,
                            endRadius: 14
                        )
                    )
                    .frame(width: 24, height: 24)
                
                Circle()
                    .fill(Color(white: 0.10))
                    .frame(width: 20, height: 20)
                
                Image(systemName: aiService.selectedModel.icon)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(aiService.selectedModel.tagColor)
            }
            
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(aiService.selectedModel.shortName.uppercased())
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Text("•")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text(aiService.selectedModel == .spidey ? "ON-DEVICE AFM" : aiService.selectedModel.providerName.uppercased())
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(aiService.selectedModel.tagColor)
                }
                
                Text(aiService.currentStatus)
                    .font(.system(size: 8.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.45))
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Photo Attach Shortcut Button
            Button {
                selectImageFromFilePicker()
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 10, weight: .bold))
                    Text(attachedImage != nil ? "1 Photo" : "Attach")
                        .font(.system(size: 8.5, weight: .bold))
                }
                .foregroundColor(attachedImage != nil ? Color.cyan : Color.white.opacity(0.65))
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(attachedImage != nil ? Color.cyan.opacity(0.20) : Color.white.opacity(0.06))
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(attachedImage != nil ? Color.cyan.opacity(0.60) : Color.white.opacity(0.08), lineWidth: 0.8)
                )
            }
            .buttonStyle(.plain)
            .help("Attach Photo for Multimodal Vision Analysis")
            
            // Clear History Button
            Button {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    aiService.clearChat()
                    attachedImage = nil
                    attachedImageName = nil
                    petState.showToast("Chat cleared")
                }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white.opacity(0.40))
                    .padding(5)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Clear chat history")
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
    }
    
    // MARK: - Column 1: Chat Scroll View
    private var chatScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 10) {
                    if aiService.messages.isEmpty {
                        emptyStateHero
                    } else {
                        ForEach(aiService.messages) { msg in
                            messageBubble(msg)
                                .id(msg.id)
                        }
                    }
                    
                    if aiService.isGenerating {
                        generatingIndicator
                            .id("generating_indicator")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            .onChange(of: aiService.messages.count) { _, _ in
                if let last = aiService.messages.last {
                    withAnimation {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
            .onChange(of: aiService.isGenerating) { _, generating in
                if generating {
                    withAnimation {
                        proxy.scrollTo("generating_indicator", anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - Empty State Hero
    private var emptyStateHero: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 8)
            
            // Glowing Spidey Orb Emblem
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                aiService.selectedModel.tagColor.opacity(0.35),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 42
                        )
                    )
                    .frame(width: 76, height: 76)
                
                Image(systemName: aiService.selectedModel.icon)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(aiService.selectedModel.tagColor)
            }
            
            VStack(spacing: 3) {
                Text(aiService.selectedModel.displayName)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                
                if aiService.selectedModel == .spidey {
                    Text("Friendly Neighborhood Suit AI powered by Apple Intelligence on-device. Drop photos or ask questions.")
                        .font(.system(size: 9.5))
                        .foregroundColor(.white.opacity(0.50))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                } else if aiService.hasApiKey(for: aiService.selectedModel) {
                    Text("Connected to \(aiService.selectedModel.providerName). Multimodal vision & reasoning active.")
                        .font(.system(size: 9.5))
                        .foregroundColor(.white.opacity(0.50))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                } else {
                    Text("API key required to activate \(aiService.selectedModel.shortName). Enter your key in the setup card.")
                        .font(.system(size: 9.5))
                        .foregroundColor(Color.orange.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
            }
            
            // Suggestion Chips
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    suggestionChip(promptChips[0])
                    suggestionChip(promptChips[1])
                }
                HStack(spacing: 6) {
                    suggestionChip(promptChips[2])
                    suggestionChip(promptChips[3])
                }
            }
            .padding(.top, 4)
            
            Spacer(minLength: 8)
        }
    }
    
    private func suggestionChip(_ item: (title: String, prompt: String, icon: String)) -> some View {
        Button {
            triggerPrompt(item.prompt)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: item.icon)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(aiService.selectedModel.tagColor)
                
                Text(item.title)
                    .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.04))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Message Bubble
    private func messageBubble(_ msg: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 8) {
            if msg.role == .assistant {
                // Assistant Avatar
                ZStack {
                    Circle()
                        .fill(aiService.selectedModel.tagColor.opacity(0.20))
                        .frame(width: 22, height: 22)
                    Image(systemName: msg.isActionExecution ? "bolt.fill" : aiService.selectedModel.icon)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(msg.isActionExecution ? .green : aiService.selectedModel.tagColor)
                }
                .padding(.top, 2)
            } else {
                Spacer(minLength: 40)
            }
            
            VStack(alignment: msg.role == .user ? .trailing : .leading, spacing: 3) {
                // Attached Image Thumbnail
                if let image = msg.attachedImage {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: 160, maxHeight: 110)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.cyan.opacity(0.5), lineWidth: 1)
                        )
                        .padding(.bottom, 2)
                }
                
                // Action Execution Badge
                if msg.isActionExecution {
                    HStack(spacing: 4) {
                        Image(systemName: "bolt.badge.checkmark.fill")
                            .font(.system(size: 8))
                        Text("ACTION EXECUTED")
                            .font(.system(size: 7.5, weight: .black, design: .monospaced))
                    }
                    .foregroundColor(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(Color.green.opacity(0.18))
                    .cornerRadius(4)
                    .padding(.bottom, 2)
                }
                
                // Bubble Body
                Text(msg.content)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(
                        msg.role == .user
                        ? LinearGradient(
                            colors: [Color.cyan.opacity(0.35), Color.blue.opacity(0.30)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : (msg.isActionExecution
                            ? LinearGradient(colors: [Color.green.opacity(0.15), Color(white: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [Color(white: 0.12), Color(white: 0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                msg.role == .user
                                ? Color.cyan.opacity(0.40)
                                : (msg.isActionExecution ? Color.green.opacity(0.40) : aiService.selectedModel.tagColor.opacity(0.30)),
                                lineWidth: 0.8
                            )
                    )
                    .textSelection(.enabled)
                
                // Footer (Model, Timestamp, Tokens, Copy)
                HStack(spacing: 6) {
                    Text(msg.modelName)
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(msg.role == .user ? .cyan.opacity(0.7) : aiService.selectedModel.tagColor.opacity(0.8))
                    
                    if let duration = msg.duration {
                        Text("• \(String(format: "%.1f", duration))s")
                            .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.35))
                    }
                    
                    if let tokens = msg.tokenCount {
                        Text("• \(tokens) tok")
                            .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.35))
                    }
                    
                    if msg.role == .assistant {
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(msg.content, forType: .string)
                            petState.showToast("Copied to clipboard")
                        } label: {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 8))
                                .foregroundColor(.white.opacity(0.40))
                        }
                        .buttonStyle(.plain)
                        .help("Copy message")
                    }
                }
                .padding(.horizontal, 2)
            }
            
            if msg.role == .user {
                // User Avatar
                ZStack {
                    Circle()
                        .fill(Color.cyan.opacity(0.25))
                        .frame(width: 22, height: 22)
                    Image(systemName: "person.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.cyan)
                }
                .padding(.top, 2)
            } else {
                Spacer(minLength: 40)
            }
        }
    }
    
    // MARK: - Generating Indicator
    private var generatingIndicator: some View {
        HStack(spacing: 8) {
            ProgressView()
                .scaleEffect(0.6)
                .frame(width: 16, height: 16)
            
            Text("\(aiService.selectedModel.shortName.uppercased()) IS PROCESSING...")
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(aiService.selectedModel.tagColor)
            
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
    }
    
    // MARK: - Attached Image Banner
    private func attachedImageBanner(image: NSImage) -> some View {
        HStack(spacing: 8) {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 28, height: 28)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.cyan, lineWidth: 1))
            
            VStack(alignment: .leading, spacing: 1) {
                Text(attachedImageName ?? "Attached Image")
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("\(Int(image.size.width)) × \(Int(image.size.height)) px • Ready for vision scan")
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundColor(Color.cyan)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button {
                withAnimation {
                    attachedImage = nil
                    attachedImageName = nil
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.45))
            }
            .buttonStyle(.plain)
            .help("Remove attached photo")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.cyan.opacity(0.12))
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.cyan.opacity(0.3), lineWidth: 0.8))
        .padding(.horizontal, 10)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
    
    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 6) {
            // Photo attach button
            Button {
                selectImageFromFilePicker()
            } label: {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(attachedImage != nil ? Color.cyan : Color.white.opacity(0.45))
                    .padding(.leading, 8)
            }
            .buttonStyle(.plain)
            .help("Attach Photo for Multimodal Vision Analysis")
            
            TextField(inputPlaceholder, text: $inputText)
                .textFieldStyle(.plain)
                .font(.system(size: 11, design: .rounded))
                .foregroundColor(.white)
                .focused($isInputFocused)
                .onSubmit {
                    submitCurrentText()
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 7)
            
            Button {
                submitCurrentText()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(
                        (inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && attachedImage == nil)
                        ? LinearGradient(colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)], startPoint: .top, endPoint: .bottom)
                        : LinearGradient(colors: [aiService.selectedModel.tagColor, Color.cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            }
            .buttonStyle(.plain)
            .disabled((inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && attachedImage == nil) || aiService.isGenerating)
            .padding(.trailing, 6)
        }
        .background(Color(white: 0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isInputFocused
                    ? aiService.selectedModel.tagColor.opacity(0.60)
                    : Color.white.opacity(0.10),
                    lineWidth: 1
                )
        )
        .padding(.horizontal, 10)
        .padding(.bottom, 9)
    }
    
    private var inputPlaceholder: String {
        if attachedImage != nil {
            return "Ask \(aiService.selectedModel.shortName) about this photo (or press Send)..."
        }
        switch aiService.selectedModel {
        case .spidey:
            return "Ask Spidey AI or Karen anything..."
        case .claude:
            return "Ask Claude 3.5 Sonnet anything..."
        case .chatgpt:
            return "Ask ChatGPT (GPT-4o) anything..."
        case .gemini:
            return "Ask Gemini 1.5 Flash anything..."
        }
    }
    
    // MARK: - Column 2: Model Matrix Selector Card
    private var modelMatrixSelectorCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("AI MODEL MATRIX")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.40))
                Spacer()
                Text("SPIDEY HUD")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.red.opacity(0.85))
            }
            
            VStack(spacing: 4) {
                ForEach(AIModelOption.allCases) { model in
                    let isSelected = aiService.selectedModel == model
                    let hasKey = !model.requiresKey || aiService.hasApiKey(for: model)
                    
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            aiService.selectedModel = model
                            if model.requiresKey && !hasKey {
                                aiService.isSettingUpKeyFor = model
                                keyInputText = aiService.getApiKey(for: model)
                            } else {
                                aiService.isSettingUpKeyFor = nil
                                petState.showToast("Switched to \(model.shortName)")
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: model.icon)
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(model.tagColor)
                                .frame(width: 14)
                            
                            VStack(alignment: .leading, spacing: 0.5) {
                                Text(model.shortName)
                                    .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                    .foregroundColor(isSelected ? .white : .white.opacity(0.75))
                                    .lineLimit(1)
                                
                                Text(model.providerName)
                                    .font(.system(size: 7.5))
                                    .foregroundColor(.white.opacity(0.35))
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            // Status Pill
                            if !model.requiresKey {
                                Text("READY")
                                    .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                                    .foregroundColor(Color(red: 0.15, green: 1.0, blue: 0.45))
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1.5)
                                    .background(Color(red: 0.15, green: 1.0, blue: 0.45).opacity(0.12))
                                    .cornerRadius(3)
                            } else if hasKey {
                                HStack(spacing: 3) {
                                    Text("ACTIVE")
                                        .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                                        .foregroundColor(model.tagColor)
                                    
                                    Button {
                                        withAnimation {
                                            aiService.isSettingUpKeyFor = model
                                            keyInputText = aiService.getApiKey(for: model)
                                        }
                                    } label: {
                                        Image(systemName: "pencil")
                                            .font(.system(size: 7))
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1.5)
                                .background(model.tagColor.opacity(0.14))
                                .cornerRadius(3)
                            } else {
                                Text("KEY 🔑")
                                    .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                                    .foregroundColor(.orange)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1.5)
                                    .background(Color.orange.opacity(0.14))
                                    .cornerRadius(3)
                            }
                            
                            if isSelected {
                                Circle()
                                    .fill(model.tagColor)
                                    .frame(width: 5, height: 5)
                            }
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4.5)
                        .background(
                            isSelected
                            ? model.tagColor.opacity(0.15)
                            : Color.white.opacity(0.03)
                        )
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(
                                    isSelected
                                    ? model.tagColor.opacity(0.50)
                                    : Color.white.opacity(0.05),
                                    lineWidth: 0.8
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(10)
        .background(Color.black.opacity(0.40))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
        )
    }
    
    // MARK: - Column 2: API Key Setup Card
    private func apiKeySetupCard(for model: AIModelOption) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Image(systemName: "key.fill")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(model.tagColor)
                
                Text("\(model.shortName.uppercased()) API KEY")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button {
                    withAnimation {
                        aiService.isSettingUpKeyFor = nil
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white.opacity(0.5))
                }
                .buttonStyle(.plain)
            }
            
            Text("Enter your \(model.providerName) key to activate:")
                .font(.system(size: 8))
                .foregroundColor(.white.opacity(0.55))
            
            // Key Input Field
            HStack(spacing: 4) {
                if isKeyFieldSecure {
                    SecureField(model.keyPlaceholder, text: $keyInputText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.white)
                } else {
                    TextField(model.keyPlaceholder, text: $keyInputText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.white)
                }
                
                Button {
                    isKeyFieldSecure.toggle()
                } label: {
                    Image(systemName: isKeyFieldSecure ? "eye" : "eye.slash")
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.4))
                }
                .buttonStyle(.plain)
                
                Button {
                    if let clip = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines), !clip.isEmpty {
                        keyInputText = clip
                        petState.showToast("Pasted key from clipboard")
                    }
                } label: {
                    Text("PASTE")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.cyan)
                }
                .buttonStyle(.plain)
            }
            .padding(6)
            .background(Color.white.opacity(0.06))
            .cornerRadius(6)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
            
            // Action Buttons Row
            HStack(spacing: 6) {
                Button {
                    let trimmed = keyInputText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    aiService.setApiKey(trimmed, for: model)
                    petState.showToast("\(model.shortName) key saved!")
                    withAnimation {
                        aiService.isSettingUpKeyFor = nil
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 8))
                        Text("SAVE & CONNECT")
                            .font(.system(size: 8, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity)
                    .background(model.tagColor)
                    .cornerRadius(5)
                }
                .buttonStyle(.plain)
                
                if aiService.hasApiKey(for: model) {
                    Button {
                        aiService.deleteApiKey(for: model)
                        keyInputText = ""
                        petState.showToast("Deleted \(model.shortName) key")
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.red)
                            .padding(5)
                            .background(Color.red.opacity(0.12))
                            .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    .help("Delete saved API key")
                }
            }
            
            // Console Link
            if let url = URL(string: model.keyDocsUrl) {
                Button {
                    NSWorkspace.shared.open(url)
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 7.5))
                        Text("Get key at \(model.providerName) Console")
                            .font(.system(size: 7.5, weight: .medium))
                    }
                    .foregroundColor(Color.cyan.opacity(0.8))
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
        }
        .padding(9)
        .background(Color.black.opacity(0.55))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(model.tagColor.opacity(0.4), lineWidth: 1)
        )
    }
    
    // MARK: - Column 2: Current Model Info Card
    private var currentModelInfoCard: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("CURRENT ENGINE")
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.40))
                Spacer()
                Text(aiService.selectedModel.defaultModelId)
                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                    .foregroundColor(aiService.selectedModel.tagColor)
            }
            
            VStack(spacing: 4) {
                telemetryRow(label: "Provider", value: aiService.selectedModel.providerName, color: .white.opacity(0.8))
                telemetryRow(label: "Vision Input", value: "Multimodal Active", color: .cyan)
                
                if aiService.selectedModel.requiresKey {
                    let hasKey = aiService.hasApiKey(for: aiService.selectedModel)
                    telemetryRow(label: "API Status", value: hasKey ? "Connected" : "Key Needed", color: hasKey ? .green : .orange)
                } else {
                    telemetryRow(label: "Privacy", value: "100% On-Device", color: .green)
                }
            }
        }
        .padding(9)
        .background(Color.black.opacity(0.40))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
        )
    }
    
    private func telemetryRow(label: String, value: String, color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(.white.opacity(0.45))
            Spacer()
            Text(value)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }
    
    // MARK: - Column 2: Suit Quick Actions Card
    private var suitQuickActionsCard: some View {
        VStack(spacing: 5) {
            HStack(spacing: 5) {
                Button {
                    triggerPrompt("Summarize text currently in my clipboard")
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "doc.on.clipboard.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.orange)
                        Text("Clipboard")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
                
                Button {
                    triggerPrompt("Log patrol: Sector clear and all suit subroutines active.")
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 8))
                            .foregroundColor(.cyan)
                        Text("Log Patrol")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Helper Actions
    private func triggerPrompt(_ prompt: String) {
        if prompt == "action:select_photo" {
            selectImageFromFilePicker()
            return
        }
        if prompt == "action:prefill_reminder" {
            inputText = "Remind me to "
            isInputFocused = true
            return
        }
        
        inputText = prompt
        submitCurrentText()
    }
    
    private func submitCurrentText() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || attachedImage != nil else { return }
        
        let img = attachedImage
        let promptToSend = text
        
        inputText = ""
        attachedImage = nil
        attachedImageName = nil
        
        Task {
            await aiService.sendMessage(promptToSend, attachedImage: img, petState: petState)
        }
    }
    
    private func selectImageFromFilePicker() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.image, .jpeg, .png, .tiff, .heic]
        panel.title = "Select Image for Multimodal AI Analysis"
        panel.prompt = "Analyze Image"
        
        if panel.runModal() == .OK, let url = panel.url {
            loadImageFromURL(url)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                    if let data = item as? Data,
                       let url = URL(dataRepresentation: data, relativeTo: nil) {
                        DispatchQueue.main.async {
                            self.loadImageFromURL(url)
                        }
                    }
                }
                return true
            }
            
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
                    if let data = data, let img = NSImage(data: data) {
                        DispatchQueue.main.async {
                            self.attachedImage = img
                            self.attachedImageName = "Dropped Image"
                            self.petState.showToast("Loaded image for AI analysis")
                        }
                    }
                }
                return true
            }
        }
        return false
    }
    
    private func loadImageFromURL(_ url: URL) {
        if let img = NSImage(contentsOf: url) {
            self.attachedImage = img
            self.attachedImageName = url.lastPathComponent
            self.petState.showToast("Loaded \(url.lastPathComponent) for AI analysis")
        }
    }
}
