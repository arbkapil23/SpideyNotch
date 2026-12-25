import Foundation
import Combine
import AppKit
import SwiftUI

public struct TemporaryDownloadItem: Identifiable, Codable, Equatable {
    public let id: UUID
    public let filePath: String
    public let fileName: String
    public let fileSizeString: String
    public let addedAt: Date
    public var expiresAt: Date
    public var isPinned: Bool // If pinned/kept, it will NOT be auto-trashed
    
    public init(
        id: UUID = UUID(),
        filePath: String,
        fileName: String? = nil,
        fileSizeString: String? = nil,
        addedAt: Date = Date(),
        durationHours: Double = 24.0,
        isPinned: Bool = false
    ) {
        self.id = id
        self.filePath = filePath
        let url = URL(fileURLWithPath: filePath)
        self.fileName = fileName ?? url.lastPathComponent
        
        if let sizeStr = fileSizeString {
            self.fileSizeString = sizeStr
        } else {
            let attrs = try? FileManager.default.attributesOfItem(atPath: filePath)
            let bytes = (attrs?[.size] as? Int64) ?? 0
            self.fileSizeString = ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
        }
        
        self.addedAt = addedAt
        self.expiresAt = addedAt.addingTimeInterval(durationHours * 3600.0)
        self.isPinned = isPinned
    }
    
    public var remainingSeconds: TimeInterval {
        max(0, expiresAt.timeIntervalSince(Date()))
    }
    
    public var isExpired: Bool {
        remainingSeconds <= 0
    }
    
    public var formattedRemainingTime: String {
        if isPinned {
            return "KEPT (SAFE)"
        }
        let secs = Int(remainingSeconds)
        if secs <= 0 {
            return "EXPIRING..."
        }
        let hours = secs / 3600
        let minutes = (secs % 3600) / 60
        let seconds = secs % 60
        
        if hours > 24 {
            let days = hours / 24
            return "\(days)d \(hours % 24)h left"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m left"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s left"
        } else {
            return "\(seconds)s left"
        }
    }
    
    public var progressRatio: Double {
        if isPinned { return 1.0 }
        let total = expiresAt.timeIntervalSince(addedAt)
        guard total > 0 else { return 0.0 }
        let remaining = remainingSeconds
        return max(0.0, min(1.0, remaining / total))
    }
}

public class TemporaryDownloadsService: ObservableObject {
    public static let shared = TemporaryDownloadsService()
    
    @Published public var items: [TemporaryDownloadItem] = []
    @Published public var defaultRetentionHours: Double = 24.0
    
    private let storageKey = "NotchPet_TemporaryDownloads_v1"
    private var checkTimer: Timer?
    
    public init() {
        loadItems()
        startCleanerTimer()
        scanDownloadsFolderForNewFiles()
    }
    
    deinit {
        checkTimer?.invalidate()
    }
    
    // MARK: - Retention Presets
    public enum RetentionPreset: Double, CaseIterable, Identifiable {
        case min15 = 0.25
        case hour1 = 1.0
        case hour6 = 6.0
        case hour24 = 24.0
        case days3 = 72.0
        case days7 = 168.0
        
        public var id: Double { rawValue }
        
        public var title: String {
            switch self {
            case .min15: return "15 Minutes (Testing)"
            case .hour1: return "1 Hour"
            case .hour6: return "6 Hours"
            case .hour24: return "24 Hours (1 Day)"
            case .days3: return "3 Days"
            case .days7: return "7 Days"
            }
        }
    }
    
    // MARK: - File Management
    public func addFile(path: String, durationHours: Double? = nil) {
        let duration = durationHours ?? defaultRetentionHours
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        
        // Avoid duplicate paths
        if let idx = items.firstIndex(where: { $0.filePath == path }) {
            // Refresh timer
            items[idx].expiresAt = Date().addingTimeInterval(duration * 3600.0)
            items[idx].isPinned = false
            saveItems()
            return
        }
        
        let newItem = TemporaryDownloadItem(filePath: path, durationHours: duration)
        items.insert(newItem, at: 0)
        saveItems()
    }
    
    public func togglePin(id: UUID) {
        if let idx = items.firstIndex(where: { $0.id == id }) {
            items[idx].isPinned.toggle()
            saveItems()
        }
    }
    
    public func trashItemNow(id: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        let item = items[idx]
        let url = URL(fileURLWithPath: item.filePath)
        
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.trashItem(at: url, resultingItemURL: nil)
        }
        
        items.remove(at: idx)
        saveItems()
    }
    
    public func revealInFinder(filePath: String) {
        let url = URL(fileURLWithPath: filePath)
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
    
    public func openFile(filePath: String) {
        let url = URL(fileURLWithPath: filePath)
        NSWorkspace.shared.open(url)
    }
    
    // MARK: - Auto-Cleaner Timer
    private func startCleanerTimer() {
        checkTimer?.invalidate()
        checkTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.checkAndTrashExpiredFiles()
        }
    }
    
    public func checkAndTrashExpiredFiles() {
        let now = Date()
        var itemsToRemove: [UUID] = []
        
        for item in items {
            // Clean up missing files
            if !FileManager.default.fileExists(atPath: item.filePath) {
                itemsToRemove.append(item.id)
                continue
            }
            
            // If expired and not kept/pinned, move to macOS Bin / Trash
            if !item.isPinned && item.expiresAt <= now {
                let url = URL(fileURLWithPath: item.filePath)
                do {
                    try FileManager.default.trashItem(at: url, resultingItemURL: nil)
                    itemsToRemove.append(item.id)
                    DispatchQueue.main.async {
                        PetState.shared?.showToast("Moved \(item.fileName) to Bin (Timer Expired)")
                    }
                } catch {
                    itemsToRemove.append(item.id)
                }
            }
        }
        
        if !itemsToRemove.isEmpty {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.items.removeAll(where: { itemsToRemove.contains($0.id) })
                self.saveItems()
            }
        }
    }
    
    // Automatically track recent files in ~/Downloads
    public func scanDownloadsFolderForNewFiles() {
        guard let downloadsURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first else { return }
        
        let keys: [URLResourceKey] = [.creationDateKey, .contentModificationDateKey, .isRegularFileKey]
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: downloadsURL,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        ) else { return }
        
        let now = Date()
        for fileURL in contents {
            guard let resourceValues = try? fileURL.resourceValues(forKeys: Set(keys)),
                  resourceValues.isRegularFile == true,
                  let modDate = resourceValues.contentModificationDate ?? resourceValues.creationDate else {
                continue
            }
            
            // If file was created or modified within the last 12 hours and not already in items
            if now.timeIntervalSince(modDate) < 12 * 3600 {
                if !items.contains(where: { $0.filePath == fileURL.path }) {
                    let item = TemporaryDownloadItem(
                        filePath: fileURL.path,
                        addedAt: modDate,
                        durationHours: defaultRetentionHours
                    )
                    items.append(item)
                }
            }
        }
        saveItems()
    }
    
    // MARK: - Persistence
    private func saveItems() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([TemporaryDownloadItem].self, from: data) {
            // Filter to existing files
            self.items = decoded.filter { FileManager.default.fileExists(atPath: $0.filePath) }
        }
    }
}
