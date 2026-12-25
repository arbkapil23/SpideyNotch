import Foundation
import AppKit
import UniformTypeIdentifiers

public enum FileDropHelper {
    public static func extractPaths(from providers: [NSItemProvider], completion: @escaping ([String]) -> Void) {
        let group = DispatchGroup()
        var collectedPaths: [String] = []
        let lock = NSLock()
        
        for provider in providers {
            group.enter()
            
            // 1. Try URL object loading first (standard Apple way)
            if provider.canLoadObject(ofClass: URL.self) {
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    if let url = url, url.isFileURL {
                        lock.lock()
                        if !collectedPaths.contains(url.path) {
                            collectedPaths.append(url.path)
                        }
                        lock.unlock()
                        group.leave()
                        return
                    }
                    
                    // Fallback to loadItem if loadObject returned non-file URL
                    loadItemFallback(provider: provider) { path in
                        if let path = path {
                            lock.lock()
                            if !collectedPaths.contains(path) {
                                collectedPaths.append(path)
                            }
                            lock.unlock()
                        }
                        group.leave()
                    }
                }
            } else {
                loadItemFallback(provider: provider) { path in
                    if let path = path {
                        lock.lock()
                        if !collectedPaths.contains(path) {
                            collectedPaths.append(path)
                        }
                        lock.unlock()
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(collectedPaths)
        }
    }
    
    private static func loadItemFallback(provider: NSItemProvider, completion: @escaping (String?) -> Void) {
        let types = [
            UTType.fileURL.identifier,
            "public.file-url",
            UTType.url.identifier,
            UTType.item.identifier,
            UTType.data.identifier
        ]
        
        func tryNext(index: Int) {
            guard index < types.count else {
                completion(nil)
                return
            }
            let typeId = types[index]
            if provider.hasItemConformingToTypeIdentifier(typeId) {
                provider.loadItem(forTypeIdentifier: typeId, options: nil) { item, _ in
                    if let path = parsePath(from: item) {
                        completion(path)
                    } else {
                        tryNext(index: index + 1)
                    }
                }
            } else {
                tryNext(index: index + 1)
            }
        }
        
        tryNext(index: 0)
    }
    
    public static func parsePath(from item: NSSecureCoding?) -> String? {
        if let directURL = item as? URL {
            return directURL.path
        } else if let nsURL = item as? NSURL {
            return (nsURL as URL).path
        } else if let data = item as? Data {
            var isStale = false
            if let resolved = try? URL(resolvingBookmarkData: data, options: .withoutUI, relativeTo: nil, bookmarkDataIsStale: &isStale), resolved.isFileURL {
                return resolved.path
            }
            if let u = URL(dataRepresentation: data, relativeTo: nil), u.isFileURL {
                return u.path
            }
            if let str = String(data: data, encoding: .utf8) {
                let trimmed = str.trimmingCharacters(in: .whitespacesAndNewlines)
                if let u = URL(string: trimmed), u.isFileURL {
                    return u.path
                } else if FileManager.default.fileExists(atPath: trimmed) {
                    return trimmed
                }
            }
            if let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) {
                if let paths = plist as? [String], let first = paths.first, FileManager.default.fileExists(atPath: first) {
                    return first
                } else if let path = plist as? String, FileManager.default.fileExists(atPath: path) {
                    return path
                }
            }
        } else if let str = item as? String {
            let trimmed = str.trimmingCharacters(in: .whitespacesAndNewlines)
            if let u = URL(string: trimmed), u.isFileURL {
                return u.path
            } else if FileManager.default.fileExists(atPath: trimmed) {
                return trimmed
            }
        }
        return nil
    }
    
    public static func copyFiles(paths: [String], to destinationDirectory: URL) -> [String] {
        var copiedPaths: [String] = []
        let fm = FileManager.default
        
        if !fm.fileExists(atPath: destinationDirectory.path) {
            try? fm.createDirectory(at: destinationDirectory, withIntermediateDirectories: true)
        }
        
        for path in paths {
            let srcURL = URL(fileURLWithPath: path)
            guard fm.fileExists(atPath: path) else { continue }
            
            var targetURL = destinationDirectory.appendingPathComponent(srcURL.lastPathComponent)
            var counter = 1
            let nameWithoutExt = srcURL.deletingPathExtension().lastPathComponent
            let ext = srcURL.pathExtension
            
            while fm.fileExists(atPath: targetURL.path) {
                let newName = ext.isEmpty ? "\(nameWithoutExt) (\(counter))" : "\(nameWithoutExt) (\(counter)).\(ext)"
                targetURL = destinationDirectory.appendingPathComponent(newName)
                counter += 1
            }
            
            do {
                try fm.copyItem(at: srcURL, to: targetURL)
                copiedPaths.append(targetURL.path)
            } catch {
                print("Failed to copy \(path) to \(targetURL.path): \(error)")
            }
        }
        return copiedPaths
    }
}
