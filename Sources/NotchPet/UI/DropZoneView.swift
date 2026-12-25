import SwiftUI
import UniformTypeIdentifiers

public struct DropZoneView<Content: View>: View {
    @ObservedObject var petState: PetState
    let content: () -> Content
    
    public init(petState: PetState, @ViewBuilder content: @escaping () -> Content) {
        self.petState = petState
        self.content = content
    }
    
    public var body: some View {
        content()
            .onDrop(of: [.fileURL, .plainText, .item], isTargeted: $petState.isTargetedForDrop) { providers in
                return handleDrop(providers: providers)
            }
            .onChange(of: petState.isTargetedForDrop) { _, isTargeted in
                if isTargeted {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        petState.isExpanded = true
                    }
                }
            }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        FileDropHelper.extractPaths(from: providers) { collectedPaths in
            guard !collectedPaths.isEmpty else { return }
            self.petState.addShelvedFiles(collectedPaths)
            self.petState.activeTab = .shelf
            if collectedPaths.count == 1, let first = collectedPaths.first {
                let name = URL(fileURLWithPath: first).lastPathComponent
                self.petState.showToast("Stashed \(name) on Shelf!")
            } else {
                self.petState.showToast("Stashed \(collectedPaths.count) files on Shelf!")
            }
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                self.petState.isExpanded = true
            }
        }
        return true
    }
}
