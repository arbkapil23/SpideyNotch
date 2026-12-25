import SwiftUI

public struct ShortcutsTabView: View {
    @ObservedObject var petState: PetState
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("QUICK LAUNCHER SHORTCUTS")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.white.opacity(0.4))
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                LauncherButton(title: "Finder", icon: "folder.fill", color: .blue) {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.finder") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                }
                
                LauncherButton(title: "Terminal", icon: "terminal.fill", color: .black) {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Terminal") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                }
                
                LauncherButton(title: "Xcode", icon: "hammer.fill", color: .cyan) {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.dt.Xcode") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                }
                
                LauncherButton(title: "Safari", icon: "safari.fill", color: .blue) {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Safari") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                }
                
                LauncherButton(title: "GitHub", icon: "swift", color: .purple) {
                    if let url = URL(string: "https://github.com") { NSWorkspace.shared.open(url) }
                }
                
                LauncherButton(title: "ChatGPT", icon: "sparkles", color: .green) {
                    if let url = URL(string: "https://chatgpt.com") { NSWorkspace.shared.open(url) }
                }
            }
        }
        .frame(width: 856, height: 350)
    }
}

struct LauncherButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color == .black ? .white : color)
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.08))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}
