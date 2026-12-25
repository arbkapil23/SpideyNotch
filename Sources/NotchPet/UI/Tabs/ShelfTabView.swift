import SwiftUI
import AppKit
import UniformTypeIdentifiers

public struct ShelfTabView: View {
    @ObservedObject var petState: PetState
    @ObservedObject private var tempDownloads = TemporaryDownloadsService.shared
    @State private var isTargetedInTab: Bool = false
    @State private var selectedFilePath: String? = nil
    @AppStorage("NotchPet_TransferTarget") private var storedTransferTarget: String = TransferDestination.shelf.rawValue
    @State private var targetedTile: String? = nil
    @State private var isZipping: Bool = false
    @State private var shelfSubTab: ShelfSubTab = .vault
    
    public enum ShelfSubTab: String, CaseIterable {
        case vault = "Vault Shelf"
        case downloadsAutoBin = "Downloads Auto-Bin"
    }
    
    // Persistent custom destination folder
    @AppStorage("NotchPet_CustomDirectoryPath") private var customDirectoryPath: String = ""
    
    private var transferTarget: TransferDestination {
        get {
            TransferDestination(rawValue: storedTransferTarget) ?? .shelf
        }
        nonmutating set {
            storedTransferTarget = newValue.rawValue
        }
    }
    
    public enum TransferDestination: String, CaseIterable, Identifiable {
        case shelf = "Web-Shelf"
        case downloads = "Downloads"
        case desktop = "Desktop"
        case documents = "Documents"
        case custom = "Custom"
        
        public var id: String { rawValue }
        
        public var icon: String {
            switch self {
            case .shelf: return "tray.2.fill"
            case .downloads: return "arrow.down.circle.fill"
            case .desktop: return "macwindow"
            case .documents: return "folder.fill"
            case .custom: return "folder.badge.gearshape"
            }
        }
        
        public func routingDisplayName(customName: String) -> String {
            switch self {
            case .shelf: return "Shelf"
            case .downloads: return "Downloads"
            case .desktop: return "Desktop"
            case .documents: return "Documents"
            case .custom: return customName
            }
        }
    }
    
    public init(petState: PetState) {
        self.petState = petState
    }
    
    private var customDirectoryURL: URL? {
        guard !customDirectoryPath.isEmpty else { return nil }
        let url = URL(fileURLWithPath: customDirectoryPath)
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
            return url
        }
        return nil
    }
    
    private var customDirectoryName: String {
        if let url = customDirectoryURL {
            return url.lastPathComponent
        }
        return ""
    }
    
    // Smart custom directory name: expands up to 12 chars when big, natural size when short
    private var routingCustomName: String {
        guard customDirectoryURL != nil else { return "+ Custom" }
        let name = customDirectoryName
        if name.count > 12 {
            return String(name.prefix(11)) + "…"
        }
        return name
    }
    
    private var currentTargetURL: URL? {
        switch transferTarget {
        case .shelf:
            return nil
        case .downloads:
            return FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
        case .desktop:
            return FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
        case .documents:
            return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        case .custom:
            return customDirectoryURL
        }
    }
    
    private var currentTargetTitle: String {
        switch transferTarget {
        case .shelf: return "Web-Shelf"
        case .downloads: return "Downloads"
        case .desktop: return "Desktop"
        case .documents: return "Documents"
        case .custom: return customDirectoryURL != nil ? customDirectoryName : "Custom Folder"
        }
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // MARK: - Column 1: Multi-File Web Shelf Inspector (422 x 350)
            VStack(alignment: .leading, spacing: 8) {
                // Header Row with Sub-tab Switcher
                HStack(spacing: 6) {
                    HStack(spacing: 3) {
                        Button {
                            withAnimation(.spring(response: 0.25)) {
                                shelfSubTab = .vault
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "tray.2.fill")
                                    .font(.system(size: 8.5, weight: .bold))
                                Text("VAULT")
                                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                if !petState.shelvedFiles.isEmpty {
                                    Text("\(petState.shelvedFiles.count)")
                                        .font(.system(size: 7.5, weight: .black, design: .monospaced))
                                        .foregroundColor(shelfSubTab == .vault ? .black : .white)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(shelfSubTab == .vault ? Color.white : Color.white.opacity(0.18))
                                        .clipShape(Capsule())
                                }
                            }
                            .foregroundColor(shelfSubTab == .vault ? .black : .white.opacity(0.7))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(shelfSubTab == .vault ? NotchTab.shelf.tintColor : Color.white.opacity(0.06))
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            withAnimation(.spring(response: 0.25)) {
                                shelfSubTab = .downloadsAutoBin
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "timer")
                                    .font(.system(size: 8.5, weight: .bold))
                                Text("DOWNLOADS AUTO-BIN")
                                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                if !tempDownloads.items.isEmpty {
                                    Text("\(tempDownloads.items.count)")
                                        .font(.system(size: 7.5, weight: .black, design: .monospaced))
                                        .foregroundColor(shelfSubTab == .downloadsAutoBin ? .black : .white)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(shelfSubTab == .downloadsAutoBin ? Color.white : Color.white.opacity(0.18))
                                        .clipShape(Capsule())
                                }
                            }
                            .foregroundColor(shelfSubTab == .downloadsAutoBin ? .black : .white.opacity(0.7))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(shelfSubTab == .downloadsAutoBin ? Color.orange : Color.white.opacity(0.06))
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer()
                    
                    if shelfSubTab == .vault {
                        if petState.shelvedFiles.isEmpty {
                            Text("VAULT READY")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.cyan.opacity(0.85))
                        } else {
                            Button {
                                petState.clearShelvedFiles()
                                petState.showToast("Cleared all shelved items")
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: "trash")
                                        .font(.system(size: 8.5))
                                    Text("CLEAR ALL")
                                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(.orange)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2.5)
                                .background(Color.orange.opacity(0.14))
                                .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        Button {
                            tempDownloads.scanDownloadsFolderForNewFiles()
                            petState.showToast("Scanned Downloads folder")
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 8))
                                Text("SCAN")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(.cyan)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .background(Color.cyan.opacity(0.12))
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(height: 20)
                
                if shelfSubTab == .vault {
                    if petState.shelvedFiles.isEmpty {
                    // Symmetrical Empty State: Two balanced cards matching Column 2
                    VStack(spacing: 8) {
                        // Top Box: Vault Placeholder Card (Height: 160)
                        VStack(spacing: 8) {
                            Spacer(minLength: 0)
                            
                            ZStack {
                                Circle()
                                    .fill(NotchTab.shelf.tintColor.opacity(0.12))
                                    .frame(width: 48, height: 48)
                                Image(systemName: "tray.2.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(NotchTab.shelf.tintColor)
                            }
                            
                            Text("Web-Shelf Vault is Empty")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Drop files onto the notch, into the right Drop Zone, or browse below to stash items temporarily.")
                                .font(.system(size: 8))
                                .foregroundColor(.white.opacity(0.55))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                            
                            Button {
                                selectFilesViaPanel()
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 9, weight: .bold))
                                    Text("BROWSE & STASH FILES...")
                                        .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                }
                                .foregroundColor(.black)
                                .padding(.vertical, 5)
                                .padding(.horizontal, 12)
                                .background(NotchTab.shelf.tintColor)
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 160)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
                        )
                        
                        // Bottom Box: Shelf Powers & Workflows
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 5) {
                                Image(systemName: "bolt.shield.fill")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(NotchTab.shelf.tintColor)
                                Text("SHELF WORKFLOW POWERS")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            VStack(spacing: 5) {
                                shelfWorkflowRow(
                                    icon: "arrow.up.and.down.and.arrow.left.and.right",
                                    color: .cyan,
                                    title: "Drag Anywhere",
                                    desc: "Drag any shelved item directly to Mail, Slack, or Finder"
                                )
                                shelfWorkflowRow(
                                    icon: "archivebox.fill",
                                    color: .purple,
                                    title: "Instant ZIP All",
                                    desc: "1-Click bundles all shelved files to Downloads & reveals"
                                )
                                shelfWorkflowRow(
                                    icon: "paperplane.fill",
                                    color: .blue,
                                    title: "Directory Routing",
                                    desc: "Drop onto any directory tile on the right to copy & remove"
                                )
                            }
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.06), lineWidth: 0.8)
                        )
                    }
                } else {
                    // Multi-File Scrollable List with Dynamic Vertical Fill
                    ScrollView(.vertical, showsIndicators: true) {
                        LazyVStack(spacing: 6) {
                            ForEach(petState.shelvedFiles, id: \.self) { filePath in
                                let url = URL(fileURLWithPath: filePath)
                                let isSelected = selectedFilePath == filePath
                                
                                HStack(spacing: 8) {
                                    // File Type Icon
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(NotchTab.shelf.tintColor.opacity(0.18))
                                            .frame(width: 32, height: 32)
                                        Image(systemName: fileIconName(for: url.pathExtension))
                                            .font(.system(size: 14))
                                            .foregroundColor(NotchTab.shelf.tintColor)
                                    }
                                    
                                    // File Info
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(url.lastPathComponent)
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        
                                        HStack(spacing: 6) {
                                            Text(url.pathExtension.isEmpty ? "FILE" : url.pathExtension.uppercased())
                                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                                .foregroundColor(NotchTab.shelf.tintColor)
                                            
                                            Text(fileSizeString(at: filePath))
                                                .font(.system(size: 9.5, design: .monospaced))
                                                .foregroundColor(.white.opacity(0.6))
                                            
                                            Text("• Drag out")
                                                .font(.system(size: 9, design: .monospaced))
                                                .foregroundColor(.cyan.opacity(0.85))
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    // Quick Row Actions
                                    HStack(spacing: 4) {
                                        Button {
                                            NSWorkspace.shared.activateFileViewerSelecting([url])
                                        } label: {
                                            Image(systemName: "magnifyingglass")
                                                .font(.system(size: 8, weight: .bold))
                                                .foregroundColor(.white.opacity(0.8))
                                                .frame(width: 22, height: 22)
                                                .background(Color.white.opacity(0.08))
                                                .cornerRadius(4)
                                        }
                                        .buttonStyle(.plain)
                                        .help("Show in Finder")
                                        
                                        Button {
                                            petState.removeShelvedFile(at: filePath)
                                            petState.showToast("Removed \(url.lastPathComponent)")
                                        } label: {
                                            Image(systemName: "xmark")
                                                .font(.system(size: 8, weight: .bold))
                                                .foregroundColor(.red.opacity(0.85))
                                                .frame(width: 22, height: 22)
                                                .background(Color.red.opacity(0.12))
                                                .cornerRadius(4)
                                        }
                                        .buttonStyle(.plain)
                                        .help("Remove from shelf")
                                    }
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
                                .background(isSelected ? Color.white.opacity(0.08) : Color.white.opacity(0.04))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(isSelected ? NotchTab.shelf.tintColor.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 0.8)
                                )
                                .onTapGesture {
                                    selectedFilePath = filePath
                                }
                                .onDrag {
                                    let provider = NSItemProvider()
                                    provider.suggestedName = url.lastPathComponent
                                    provider.registerFileRepresentation(forTypeIdentifier: UTType.item.identifier, fileOptions: [], visibility: .all) { completion in
                                        completion(url, true, nil)
                                        return nil
                                    }
                                    provider.registerObject(url as NSURL, visibility: .all)
                                    return provider
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // Bulk Action Bar for Shelved Files
                    HStack(spacing: 6) {
                        Button {
                            let urls = petState.shelvedFiles.map { URL(fileURLWithPath: $0) }
                            if let service = NSSharingService(named: .sendViaAirDrop), !urls.isEmpty {
                                if service.canPerform(withItems: urls) {
                                    service.perform(withItems: urls)
                                } else {
                                    NSSharingServicePicker(items: urls).show(relativeTo: .zero, of: NSView(), preferredEdge: .minY)
                                }
                            }
                            petState.showToast("AirDropping \(urls.count) files...")
                        } label: {
                            Label("AirDrop All", systemImage: "paperplane.fill")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(Color(red: 0.0, green: 0.55, blue: 1.0))
                                .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            compressAllToZip(paths: petState.shelvedFiles)
                        } label: {
                            HStack(spacing: 4) {
                                if isZipping {
                                    ProgressView()
                                        .scaleEffect(0.6)
                                        .frame(width: 10, height: 10)
                                } else {
                                    Image(systemName: "archivebox.fill")
                                        .font(.system(size: 8.5))
                                }
                                Text("ZIP All")
                                    .font(.system(size: 8.5, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 6)
                            .frame(maxWidth: .infinity)
                            .background(Color.purple.opacity(0.55))
                            .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                        .disabled(isZipping)
                        
                        Button {
                            let urls = petState.shelvedFiles.map { URL(fileURLWithPath: $0) }
                            NSWorkspace.shared.activateFileViewerSelecting(urls)
                        } label: {
                            Label("Finder", systemImage: "folder.fill")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.12))
                                .cornerRadius(7)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(height: 28)
                    
                    // Footer Status Strip
                    HStack {
                        Text("\(petState.shelvedFiles.count) items shelved")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                        Text("Drag row to export • Select to inspect")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.cyan.opacity(0.85))
                    }
                    .frame(height: 14)
                }
            } else {
                downloadsAutoBinView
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
                            colors: [NotchTab.shelf.tintColor.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // MARK: - Column 2: Multi-File Drop Target & Transfer Stations (422 x 350)
            VStack(alignment: .leading, spacing: 8) {
                // 1. Header Row
                HStack(spacing: 6) {
                    Image(systemName: "arrow.down.doc.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("DROP ZONE & TRANSFERS")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Text(isTargetedInTab ? "RELEASE TO ROUTE" : "MULTI-DROP READY")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(isTargetedInTab ? .cyan : .green)
                }
                .frame(height: 18)
                
                // 2. High-Visibility Single-Line Routing Bar
                HStack(spacing: 3.5) {
                    Text("ROUTE:")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.45))
                        .padding(.trailing, 1)
                    
                    ForEach(TransferDestination.allCases) { dest in
                        let isSelected = transferTarget == dest
                        let title = dest.routingDisplayName(customName: routingCustomName)
                        
                        Button {
                            if dest == .custom && customDirectoryURL == nil {
                                selectCustomDirectory()
                            } else {
                                withAnimation(.spring(response: 0.25)) {
                                    transferTarget = dest
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: dest == .custom && customDirectoryURL == nil ? "folder.badge.plus" : dest.icon)
                                    .font(.system(size: 8, weight: .bold))
                                Text(title)
                                    .font(.system(size: 8.5, weight: .bold, design: .rounded))
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                    .frame(maxWidth: dest == .custom ? 86 : nil)
                            }
                            .foregroundColor(isSelected ? .black : .white.opacity(0.85))
                            .padding(.horizontal, 5.5)
                            .padding(.vertical, 3.5)
                            .background(isSelected ? Color.cyan : Color.white.opacity(0.08))
                            .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(height: 22)
                .fixedSize(horizontal: true, vertical: false)
                
                // 3. Generous Active Visual Multi-File Drop Target (Increased size for easy dropping)
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isTargetedInTab ? Color.cyan : Color.cyan.opacity(0.4), style: StrokeStyle(lineWidth: isTargetedInTab ? 2.0 : 1.2, dash: [5, 4]))
                        .background(isTargetedInTab ? Color.cyan.opacity(0.14) : Color.cyan.opacity(0.04))
                    
                    VStack(spacing: 5) {
                        Image(systemName: isTargetedInTab ? "tray.and.arrow.down.fill" : "arrow.down.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(isTargetedInTab ? .white : Color.cyan)
                            .scaleEffect(isTargetedInTab ? 1.15 : 1.0)
                            .animation(.spring(response: 0.25), value: isTargetedInTab)
                        
                        Text(dropZoneHeadline)
                            .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Text(dropZoneSubtitle)
                            .font(.system(size: 9.5, design: .monospaced))
                            .foregroundColor(.white.opacity(0.65))
                            .multilineTextAlignment(.center)
                            .lineLimit(1)
                    }
                    .padding(8)
                }
                .frame(height: petState.shelvedFiles.isEmpty ? 104 : 88)
                .animation(.spring(response: 0.25), value: petState.shelvedFiles.isEmpty)
                .onDrop(of: [.fileURL, .plainText, .item], isTargeted: $isTargetedInTab) { providers in
                    return handleDropZoneDrop(providers: providers, target: transferTarget)
                }
                
                Spacer(minLength: 0)
                
                // 4. Quick Directory Destinations & Direct Drop Tiles (Shifted low, snug without bottom dead space)
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("DIRECT DIRECTORY DROP TARGETS")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.55))
                        Spacer()
                        Text("Drop on tile to copy & remove")
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundColor(.cyan.opacity(0.85))
                    }
                    
                    // Grid of Direct Drop Targets
                    HStack(spacing: 5) {
                        directoryDropTile(
                            title: "Downloads",
                            icon: "arrow.down.circle",
                            destination: FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first,
                            tileKey: "downloads"
                        )
                        directoryDropTile(
                            title: "Desktop",
                            icon: "macwindow",
                            destination: FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first,
                            tileKey: "desktop"
                        )
                    }
                    
                    HStack(spacing: 5) {
                        directoryDropTile(
                            title: "Documents",
                            icon: "folder",
                            destination: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first,
                            tileKey: "documents"
                        )
                        directoryDropTile(
                            title: "Applications",
                            icon: "app.badge",
                            destination: FileManager.default.urls(for: .applicationDirectory, in: .localDomainMask).first,
                            tileKey: "applications"
                        )
                    }
                    
                    // Row 3: Custom Directory Drop Tile / Picker
                    directoryDropTile(
                        title: customDirectoryURL != nil ? customDirectoryName : "Set Custom Directory...",
                        icon: customDirectoryURL != nil ? "folder.badge.gearshape.fill" : "folder.badge.plus",
                        destination: customDirectoryURL,
                        tileKey: "custom",
                        canChange: true
                    )
                    
                    // Row 4: Transfer Action Bar
                    if !petState.shelvedFiles.isEmpty {
                        Button {
                            if let targetDir = currentTargetURL {
                                let filesToSend = petState.shelvedFiles
                                let copied = FileDropHelper.copyFiles(paths: filesToSend, to: targetDir)
                                petState.clearShelvedFiles()
                                petState.showToast("Sent \(copied.count) file(s) to \(currentTargetTitle) & cleared shelf!")
                                NSWorkspace.shared.activateFileViewerSelecting(copied.map { URL(fileURLWithPath: $0) })
                            } else {
                                petState.showToast("Select a destination folder in ROUTING above first")
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.right.doc.on.clipboard")
                                    .font(.system(size: 8, weight: .bold))
                                Text("Send Shelved -> \(currentTargetTitle)")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .lineLimit(1)
                            }
                            .foregroundColor(currentTargetURL != nil ? .cyan : .white.opacity(0.4))
                            .padding(.vertical, 4.5)
                            .frame(maxWidth: .infinity)
                            .background(currentTargetURL != nil ? Color.cyan.opacity(0.14) : Color.white.opacity(0.04))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .disabled(currentTargetURL == nil)
                    }
                }
                .padding(8)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.06), lineWidth: 0.8)
                )
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.shelf.tintColor.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
    }
    
    // MARK: - Direct Directory Drop Tile Builder
    @ViewBuilder
    private func directoryDropTile(
        title: String,
        icon: String,
        destination: URL?,
        tileKey: String,
        canChange: Bool = false
    ) -> some View {
        let isTargeted = targetedTile == tileKey
        let isCustomConfigured = canChange && destination != nil
        
        Button {
            if let destination = destination {
                NSWorkspace.shared.open(destination)
            } else if canChange {
                selectCustomDirectory()
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: isTargeted ? "arrow.down.to.line" : icon)
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundColor(isTargeted ? .cyan : (canChange ? Color.cyan.opacity(0.9) : .white.opacity(0.85)))
                
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 8.2, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(isTargeted ? "RELEASE TO COPY & REMOVE" : (destination != nil ? "Click to open • Drop to copy" : "Click to choose custom directory"))
                        .font(.system(size: 6.5, design: .monospaced))
                        .foregroundColor(isTargeted ? .cyan : .white.opacity(0.45))
                }
                
                Spacer()
                
                if isCustomConfigured {
                    Button {
                        selectCustomDirectory()
                    } label: {
                        HStack(spacing: 2) {
                            Image(systemName: "pencil")
                                .font(.system(size: 6.5, weight: .bold))
                            Text("CHANGE")
                                .font(.system(size: 6.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.white.opacity(0.75))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                    .help("Change custom destination folder")
                }
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity)
            .background(isTargeted ? Color.cyan.opacity(0.20) : (canChange ? Color.cyan.opacity(0.06) : Color.white.opacity(0.05)))
            .cornerRadius(7)
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .stroke(isTargeted ? Color.cyan : (canChange ? Color.cyan.opacity(0.25) : Color.white.opacity(0.08)), lineWidth: isTargeted ? 1.5 : 0.8)
            )
        }
        .buttonStyle(.plain)
        .onDrop(of: [.fileURL, .plainText, .item], isTargeted: Binding(
            get: { self.targetedTile == tileKey },
            set: { targeted in
                self.targetedTile = targeted ? tileKey : (self.targetedTile == tileKey ? nil : self.targetedTile)
            }
        )) { providers in
            guard let destination = destination else {
                selectCustomDirectory()
                return false
            }
            return handleTileDrop(providers: providers, destination: destination, title: title)
        }
    }
    
    // MARK: - Shelf Workflow Helper Row
    @ViewBuilder
    private func shelfWorkflowRow(icon: String, color: Color, title: String, desc: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(color)
                .frame(width: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(desc)
                    .font(.system(size: 9.5, design: .monospaced))
                    .foregroundColor(.white.opacity(0.60))
            }
            Spacer()
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.025))
        .cornerRadius(6)
    }
    
    // MARK: - Drop Zone Copy / Stash Handler
    private func handleDropZoneDrop(providers: [NSItemProvider], target: TransferDestination) -> Bool {
        FileDropHelper.extractPaths(from: providers) { collectedPaths in
            guard !collectedPaths.isEmpty else { return }
            
            if target == .shelf {
                self.petState.addShelvedFiles(collectedPaths)
                if collectedPaths.count == 1, let first = collectedPaths.first {
                    let name = URL(fileURLWithPath: first).lastPathComponent
                    self.petState.showToast("Stashed \(name) on Shelf!")
                } else {
                    self.petState.showToast("Stashed \(collectedPaths.count) files on Shelf!")
                }
            } else if let targetDir = self.currentTargetURL {
                let copied = FileDropHelper.copyFiles(paths: collectedPaths, to: targetDir)
                guard !copied.isEmpty else { return }
                
                // Remove files from shelf if they were stashed on the shelf
                for path in collectedPaths {
                    self.petState.removeShelvedFile(at: path)
                }
                
                let targetName = self.currentTargetTitle
                if copied.count == 1, let first = copied.first {
                    let name = URL(fileURLWithPath: first).lastPathComponent
                    self.petState.showToast("Copied \(name) to \(targetName) & removed from shelf!")
                } else {
                    self.petState.showToast("Copied \(copied.count) files to \(targetName) & removed from shelf!")
                }
                NSWorkspace.shared.activateFileViewerSelecting(copied.map { URL(fileURLWithPath: $0) })
            } else if target == .custom && self.customDirectoryURL == nil {
                self.selectCustomDirectory()
            }
        }
        return true
    }
    
    // MARK: - Tile Drop Handler (Copies to destination & removes from shelf)
    private func handleTileDrop(providers: [NSItemProvider], destination: URL, title: String) -> Bool {
        FileDropHelper.extractPaths(from: providers) { collectedPaths in
            guard !collectedPaths.isEmpty else { return }
            let copied = FileDropHelper.copyFiles(paths: collectedPaths, to: destination)
            guard !copied.isEmpty else { return }
            
            // Remove files from shelf if they were in the shelf
            for path in collectedPaths {
                self.petState.removeShelvedFile(at: path)
            }
            
            if copied.count == 1, let first = copied.first {
                let name = URL(fileURLWithPath: first).lastPathComponent
                self.petState.showToast("Copied \(name) to \(title) & removed from shelf!")
            } else {
                self.petState.showToast("Copied \(copied.count) files to \(title) & removed from shelf!")
            }
            NSWorkspace.shared.activateFileViewerSelecting(copied.map { URL(fileURLWithPath: $0) })
        }
        return true
    }
    
    private var dropZoneHeadline: String {
        if isTargetedInTab {
            return "RELEASE TO TRANSFER TO \(currentTargetTitle.uppercased())"
        }
        switch transferTarget {
        case .shelf:
            return "DROP FILES TO STASH ON SHELF"
        case .downloads:
            return "DROP FILES TO COPY TO DOWNLOADS"
        case .desktop:
            return "DROP FILES TO COPY TO DESKTOP"
        case .documents:
            return "DROP FILES TO COPY TO DOCUMENTS"
        case .custom:
            if customDirectoryURL != nil {
                return "DROP FILES TO COPY TO \(customDirectoryName.uppercased())"
            } else {
                return "CLICK TO SET CUSTOM DIRECTORY"
            }
        }
    }
    
    private var dropZoneSubtitle: String {
        switch transferTarget {
        case .shelf:
            return "Accepts all files • Stash & hold in shelf • Drag out anywhere"
        case .downloads:
            return "Copies dropped files to ~/Downloads & removes from shelf"
        case .desktop:
            return "Copies dropped files to ~/Desktop & removes from shelf"
        case .documents:
            return "Copies dropped files to ~/Documents & removes from shelf"
        case .custom:
            if let url = customDirectoryURL {
                return "Copies dropped files to \(url.lastPathComponent) & removes from shelf"
            } else {
                return "Click to choose custom destination directory on your Mac"
            }
        }
    }
    
    // MARK: - Choose Custom Directory via Finder Modal
    private func selectCustomDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.prompt = "Set Destination"
        panel.title = "Select Custom Target Directory"
        
        if panel.runModal() == .OK, let selectedURL = panel.url {
            customDirectoryPath = selectedURL.path
            transferTarget = .custom
            petState.showToast("Custom directory set to \(selectedURL.lastPathComponent)")
        }
    }
    
    // MARK: - Multiple File Selection via Finder Modal
    private func selectFilesViaPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.prompt = "Stash on Shelf"
        
        if panel.runModal() == .OK {
            let paths = panel.urls.map { $0.path }
            guard !paths.isEmpty else { return }
            petState.addShelvedFiles(paths)
            if paths.count == 1 {
                petState.showToast("Stashed \(panel.urls[0].lastPathComponent)!")
            } else {
                petState.showToast("Stashed \(paths.count) files on Shelf!")
            }
        }
    }
    
    // MARK: - Robust Batch Zip Compression
    private func compressAllToZip(paths: [String]) {
        guard !paths.isEmpty else { return }
        
        isZipping = true
        petState.showToast("Packaging \(paths.count) files into ZIP...")
        
        DispatchQueue.global(qos: .userInitiated).async {
            let fm = FileManager.default
            let downloadsDir = fm.urls(for: .downloadsDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Downloads")
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
            let timeStr = dateFormatter.string(from: Date())
            let destinationURL = downloadsDir.appendingPathComponent("SpideyShelf_\(timeStr).zip")
            
            // Create a dedicated staging folder in temporary directory
            let stagingURL = fm.temporaryDirectory.appendingPathComponent("SpideyArchiveStaging_\(UUID().uuidString)")
            try? fm.createDirectory(at: stagingURL, withIntermediateDirectories: true)
            
            // Copy files/folders to staging with collision protection
            for path in paths {
                let sourceURL = URL(fileURLWithPath: path)
                guard fm.fileExists(atPath: path) else { continue }
                
                var targetURL = stagingURL.appendingPathComponent(sourceURL.lastPathComponent)
                var counter = 1
                let base = sourceURL.deletingPathExtension().lastPathComponent
                let ext = sourceURL.pathExtension
                
                while fm.fileExists(atPath: targetURL.path) {
                    let name = ext.isEmpty ? "\(base)_\(counter)" : "\(base)_\(counter).\(ext)"
                    targetURL = stagingURL.appendingPathComponent(name)
                    counter += 1
                }
                
                try? fm.copyItem(at: sourceURL, to: targetURL)
            }
            
            // Compress using /usr/bin/ditto
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
            proc.arguments = ["-c", "-k", "--sequesterRsrc", stagingURL.path, destinationURL.path]
            try? proc.run()
            proc.waitUntilExit()
            
            // Clean up staging directory
            try? fm.removeItem(at: stagingURL)
            
            // Verify archive was created and has non-zero size
            let archiveCreated = fm.fileExists(atPath: destinationURL.path) &&
                ((try? fm.attributesOfItem(atPath: destinationURL.path)[.size] as? Int64) ?? 0) > 0
            
            DispatchQueue.main.async {
                self.isZipping = false
                if archiveCreated {
                    self.petState.addShelvedFiles([destinationURL.path])
                    NSWorkspace.shared.activateFileViewerSelecting([destinationURL])
                    self.petState.showToast("Created & revealed \(destinationURL.lastPathComponent) in Downloads!")
                } else {
                    self.petState.showToast("Failed to create ZIP archive")
                }
            }
        }
    }
    
    private func fileIconName(for ext: String) -> String {
        switch ext.lowercased() {
        case "png", "jpg", "jpeg", "gif", "heic", "webp": return "photo.fill"
        case "mp4", "mov", "avi", "mkv": return "film.fill"
        case "mp3", "m4a", "wav", "flac": return "music.note"
        case "zip", "tar", "gz", "rar", "7z": return "archivebox.fill"
        case "pdf": return "doc.richtext.fill"
        case "swift", "py", "js", "ts", "html", "css", "json": return "chevron.left.forwardslash.chevron.right"
        default: return "doc.fill"
        }
    }
    
    private func fileSizeString(at path: String) -> String {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: path),
              let size = attrs[.size] as? Int64 else {
            return ""
        }
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    // MARK: - Downloads Auto-Bin View (Temporary Web-Shelf with Timer)
    @ViewBuilder
    private var downloadsAutoBinView: some View {
        VStack(spacing: 8) {
            // Retention Duration Bar & Status
            HStack(spacing: 6) {
                HStack(spacing: 3) {
                    Image(systemName: "timer")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundColor(.orange)
                    Text("KEEP FOR:")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                // Duration preset selector
                ForEach([
                    ("15m", 0.25),
                    ("1h", 1.0),
                    ("6h", 6.0),
                    ("24h", 24.0),
                    ("3d", 72.0),
                    ("7d", 168.0)
                ], id: \.0) { label, hours in
                    let isSelected = tempDownloads.defaultRetentionHours == hours
                    Button {
                        tempDownloads.defaultRetentionHours = hours
                        petState.showToast("Default retention: \(label)")
                    } label: {
                        Text(label)
                            .font(.system(size: 8, weight: .heavy, design: .monospaced))
                            .foregroundColor(isSelected ? .black : .white.opacity(0.8))
                            .padding(.horizontal, 4.5)
                            .padding(.vertical, 2.5)
                            .background(isSelected ? Color.orange : Color.white.opacity(0.08))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                // Auto-Trash Status indicator
                HStack(spacing: 3) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 5, height: 5)
                    Text("AUTO-TRASH")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.04))
            .cornerRadius(7)
            
            if tempDownloads.items.isEmpty {
                // Empty state
                VStack(spacing: 8) {
                    Spacer(minLength: 0)
                    
                    ZStack {
                        Circle()
                            .fill(Color.orange.opacity(0.12))
                            .frame(width: 46, height: 46)
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.orange)
                    }
                    
                    Text("Downloads Auto-Bin Shelf")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Files in Downloads are held for your set duration. When time expires, NotchPet moves them to macOS Bin/Trash so your disk stays clean.")
                        .font(.system(size: 8.5))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                    
                    HStack(spacing: 8) {
                        Button {
                            tempDownloads.scanDownloadsFolderForNewFiles()
                            petState.showToast("Scanned recent Downloads")
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 9, weight: .bold))
                                Text("SCAN DOWNLOADS")
                                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                            }
                            .foregroundColor(.black)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.orange)
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            selectFilesForTemporaryShelf()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                    .font(.system(size: 9, weight: .bold))
                                Text("ADD FILE...")
                                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white.opacity(0.03))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.06), lineWidth: 0.8)
                )
            } else {
                // Scrollable List of Temporary Download Items
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 5) {
                        ForEach(tempDownloads.items) { item in
                            let url = URL(fileURLWithPath: item.filePath)
                            let isSelected = selectedFilePath == item.filePath
                            
                            HStack(spacing: 8) {
                                // File Type Icon
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(item.isPinned ? Color.green.opacity(0.2) : Color.orange.opacity(0.15))
                                        .frame(width: 28, height: 28)
                                    Image(systemName: fileIconName(for: url.pathExtension))
                                        .font(.system(size: 13))
                                        .foregroundColor(item.isPinned ? .green : .orange)
                                }
                                
                                // File Info + Timer Bar
                                VStack(alignment: .leading, spacing: 2.5) {
                                    HStack(spacing: 4) {
                                        Text(item.fileName)
                                            .font(.system(size: 9.5, weight: .bold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        
                                        Spacer()
                                        
                                        // Timer Countdown Badge
                                        HStack(spacing: 3) {
                                            if !item.isPinned {
                                                Image(systemName: "timer")
                                                    .font(.system(size: 7))
                                            }
                                            Text(item.formattedRemainingTime)
                                                .font(.system(size: 7.5, weight: .heavy, design: .monospaced))
                                        }
                                        .foregroundColor(item.isPinned ? .green : (item.remainingSeconds < 3600 ? .red : .orange))
                                        .padding(.horizontal, 4.5)
                                        .padding(.vertical, 1.5)
                                        .background(
                                            (item.isPinned ? Color.green : (item.remainingSeconds < 3600 ? Color.red : Color.orange))
                                                .opacity(0.18)
                                        )
                                        .cornerRadius(4)
                                    }
                                    
                                    // Progress bar & File size
                                    HStack(spacing: 6) {
                                        Text(item.fileSizeString)
                                            .font(.system(size: 8, design: .monospaced))
                                            .foregroundColor(.white.opacity(0.5))
                                        
                                        // Lifetime Progress Bar
                                        GeometryReader { geo in
                                            ZStack(alignment: .leading) {
                                                Capsule()
                                                    .fill(Color.white.opacity(0.10))
                                                    .frame(height: 2.5)
                                                Capsule()
                                                    .fill(
                                                        item.isPinned ?
                                                        LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing) :
                                                        LinearGradient(colors: [item.remainingSeconds < 3600 ? .red : .orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                                    )
                                                    .frame(width: max(2, geo.size.width * CGFloat(item.progressRatio)), height: 2.5)
                                            }
                                        }
                                        .frame(height: 2.5)
                                    }
                                }
                                
                                // Action buttons
                                HStack(spacing: 4) {
                                    // Pin / Keep Toggle
                                    Button {
                                        tempDownloads.togglePin(id: item.id)
                                        petState.showToast(item.isPinned ? "Unpinned: will auto-trash" : "Pinned: protected from Bin")
                                    } label: {
                                        Image(systemName: item.isPinned ? "pin.fill" : "pin")
                                            .font(.system(size: 8.5))
                                            .foregroundColor(item.isPinned ? .green : .white.opacity(0.6))
                                            .frame(width: 20, height: 20)
                                            .background(item.isPinned ? Color.green.opacity(0.2) : Color.white.opacity(0.06))
                                            .cornerRadius(4)
                                    }
                                    .buttonStyle(.plain)
                                    .help(item.isPinned ? "Unpin (Enable Auto-Trash)" : "Pin / Keep Safe (Never Auto-Trash)")
                                    
                                    // Reveal in Finder
                                    Button {
                                        tempDownloads.revealInFinder(filePath: item.filePath)
                                    } label: {
                                        Image(systemName: "folder")
                                            .font(.system(size: 8.5))
                                            .foregroundColor(.white.opacity(0.7))
                                            .frame(width: 20, height: 20)
                                            .background(Color.white.opacity(0.06))
                                            .cornerRadius(4)
                                    }
                                    .buttonStyle(.plain)
                                    .help("Reveal in Finder")
                                    
                                    // Bin Now
                                    Button {
                                        tempDownloads.trashItemNow(id: item.id)
                                        petState.showToast("Moved to Bin: \(item.fileName)")
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.system(size: 8.5))
                                            .foregroundColor(.red.opacity(0.85))
                                            .frame(width: 20, height: 20)
                                            .background(Color.red.opacity(0.12))
                                            .cornerRadius(4)
                                    }
                                    .buttonStyle(.plain)
                                    .help("Move to Bin Now")
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(isSelected ? Color.white.opacity(0.08) : Color.white.opacity(0.04))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isSelected ? Color.orange.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 0.8)
                            )
                            .onTapGesture {
                                selectedFilePath = item.filePath
                            }
                            .onDrag {
                                let provider = NSItemProvider()
                                provider.suggestedName = item.fileName
                                provider.registerFileRepresentation(forTypeIdentifier: UTType.item.identifier, fileOptions: [], visibility: .all) { completion in
                                    completion(url, true, nil)
                                    return nil
                                }
                                provider.registerObject(url as NSURL, visibility: .all)
                                return provider
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Footer Status Strip for Auto-Bin
                HStack {
                    Text("\(tempDownloads.items.count) files • \(tempDownloads.items.filter { $0.isPinned }.count) protected")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Button {
                        tempDownloads.checkAndTrashExpiredFiles()
                        petState.showToast("Cleaned expired files to Bin")
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "trash.slash")
                                .font(.system(size: 8))
                            Text("TRASH EXPIRED NOW")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.orange)
                    }
                    .buttonStyle(.plain)
                }
                .frame(height: 14)
            }
        }
    }
    
    private func selectFilesForTemporaryShelf() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.prompt = "Track in Downloads Auto-Bin"
        if panel.runModal() == .OK {
            for url in panel.urls {
                tempDownloads.addFile(path: url.path)
            }
            petState.showToast("Added \(panel.urls.count) file(s) to Auto-Bin")
        }
    }
}
