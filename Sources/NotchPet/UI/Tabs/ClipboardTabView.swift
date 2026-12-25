import SwiftUI
import AppKit

public struct ClipboardTabView: View {
    @ObservedObject var clipboardMonitor: ClipboardMonitor
    @ObservedObject var petState: PetState
    @State private var selectedItemId: UUID? = nil
    @State private var editedContent: String = ""
    
    public init(clipboardMonitor: ClipboardMonitor, petState: PetState) {
        self.clipboardMonitor = clipboardMonitor
        self.petState = petState
    }
    
    private var activeItem: ClipboardItem? {
        if let id = selectedItemId, let item = clipboardMonitor.items.first(where: { $0.id == id }) {
            return item
        }
        return clipboardMonitor.filteredItems.first
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // Column 1: Win+V History Feed with Search
            VStack(alignment: .leading, spacing: 8) {
                // Header
                HStack(spacing: 6) {
                    Image(systemName: "doc.on.clipboard.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(NotchTab.clipboard.tintColor)
                    Text("CLIPBOARD HISTORY (WIN+V)")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    
                    if !clipboardMonitor.items.isEmpty {
                        Button {
                            clipboardMonitor.clearHistory()
                            selectedItemId = nil
                            petState.showToast("Unpinned history cleared")
                        } label: {
                            Text("CLEAR")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.red.opacity(0.85))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.12))
                                .cornerRadius(4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Search Bar
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.4))
                    
                    TextField("Search clipboard snippets...", text: $clipboardMonitor.searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.white)
                    
                    if !clipboardMonitor.searchQuery.isEmpty {
                        Button {
                            clipboardMonitor.searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 8))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.04))
                .cornerRadius(7)
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
                
                // Items List
                if clipboardMonitor.filteredItems.isEmpty {
                    VStack(spacing: 8) {
                        Spacer()
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.2))
                        Text(clipboardMonitor.searchQuery.isEmpty ? "No Recent Copies" : "No Matching Snippets")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                        Text("Copy text anywhere on your Mac to automatically capture it here.")
                            .font(.system(size: 9))
                            .foregroundColor(.white.opacity(0.4))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                        Spacer()
                    }
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 5) {
                            ForEach(clipboardMonitor.filteredItems) { item in
                                let isSelected = (activeItem?.id == item.id)
                                ClipboardItemRow(
                                    item: item,
                                    isSelected: isSelected,
                                    tintColor: NotchTab.clipboard.tintColor,
                                    onSelect: {
                                        selectedItemId = item.id
                                        editedContent = item.content
                                        clipboardMonitor.copyToClipboard(item.content)
                                        petState.showToast("Copied to clipboard!")
                                    },
                                    onTogglePin: {
                                        selectedItemId = item.id
                                        clipboardMonitor.togglePin(item)
                                    },
                                    onDelete: {
                                        clipboardMonitor.deleteItem(item)
                                        if selectedItemId == item.id {
                                            selectedItemId = nil
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [NotchTab.clipboard.tintColor.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // Column 2: Snippet Inspector & Quick Actions
            VStack(alignment: .leading, spacing: 8) {
                // Header
                HStack(spacing: 6) {
                    Image(systemName: "text.magnifyingglass")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("SNIPPET INSPECTOR & EDITOR")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    
                    if let item = activeItem {
                        HStack(spacing: 6) {
                            Text("\(editedContent.count) chars")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                            
                            if item.isPinned {
                                Image(systemName: "pin.fill")
                                    .font(.system(size: 8))
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                
                // Editable Snippet Area
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $editedContent)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.white.opacity(0.95))
                        .scrollContentBackground(.hidden)
                        .padding(6)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
                    
                    if editedContent.isEmpty {
                        Text("Select a snippet or type custom text...")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.white.opacity(0.3))
                            .padding(10)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxHeight: .infinity)
                
                // Action Controls Row
                if let item = activeItem {
                    HStack(spacing: 6) {
                        Button {
                            clipboardMonitor.pasteToActiveApp(editedContent, petState: petState)
                            petState.showToast("Pasting snippet into active app...")
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.down.doc.fill")
                                    .font(.system(size: 9.5, weight: .bold))
                                Text("PASTE TO ACTIVE APP")
                                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                            }
                            .foregroundColor(.black)
                            .padding(.vertical, 7)
                            .frame(maxWidth: .infinity)
                            .background(Color.cyan)
                            .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            clipboardMonitor.updateItemContent(id: item.id, newContent: editedContent)
                            petState.showToast("Snippet edits saved!")
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 9))
                                Text("SAVE")
                                    .font(.system(size: 9, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 7)
                            .padding(.horizontal, 9)
                            .background(Color.green.opacity(0.3))
                            .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            clipboardMonitor.copyToClipboard(editedContent)
                            petState.showToast("Copied to clipboard!")
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.on.doc.fill")
                                    .font(.system(size: 9))
                                Text("COPY")
                                    .font(.system(size: 9, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 7)
                            .padding(.horizontal, 9)
                            .background(NotchTab.clipboard.tintColor.opacity(0.4))
                            .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            selectedItemId = item.id
                            clipboardMonitor.togglePin(item)
                        } label: {
                            Image(systemName: item.isPinned ? "pin.slash.fill" : "pin.fill")
                                .font(.system(size: 10))
                                .foregroundColor(item.isPinned ? .orange : .white.opacity(0.6))
                                .padding(.vertical, 7)
                                .padding(.horizontal, 8)
                                .background(Color.white.opacity(0.06))
                                .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.clipboard.tintColor.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
        .onAppear {
            editedContent = activeItem?.content ?? ""
        }
        .onChange(of: activeItem?.id) { _, _ in
            editedContent = activeItem?.content ?? ""
        }
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isSelected: Bool
    let tintColor: Color
    let onSelect: () -> Void
    let onTogglePin: () -> Void
    let onDelete: () -> Void
    
    @State private var isHovered = false
    
    var previewText: String {
        let singleLine = item.content.replacingOccurrences(of: "\n", with: " ")
        if singleLine.count <= 38 {
            return singleLine
        }
        return String(singleLine.prefix(38)) + "…"
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Button(action: onSelect) {
                HStack(spacing: 7) {
                    if item.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.orange)
                    }
                    
                    Text(previewText)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.85))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Text(item.relativeTime)
                        .font(.system(size: 7.5, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isHovered || isSelected {
                Button(action: onTogglePin) {
                    Image(systemName: item.isPinned ? "pin.slash.fill" : "pin.fill")
                        .font(.system(size: 8))
                        .foregroundColor(item.isPinned ? .orange : .white.opacity(0.6))
                }
                .buttonStyle(.plain)
                .help(item.isPinned ? "Unpin snippet" : "Pin snippet to top")
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 8))
                        .foregroundColor(.red.opacity(0.7))
                }
                .buttonStyle(.plain)
                .help("Delete snippet")
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(isSelected ? tintColor.opacity(0.22) : (isHovered ? Color.white.opacity(0.06) : Color.white.opacity(0.03)))
        .cornerRadius(7)
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(isSelected ? tintColor.opacity(0.6) : (item.isPinned ? Color.orange.opacity(0.3) : Color.white.opacity(0.05)), lineWidth: 0.8)
        )
        .onHover { h in
            isHovered = h
        }
    }
}
