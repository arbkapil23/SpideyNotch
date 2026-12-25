import Foundation
import AppKit
import Combine

public struct MediaTrack: Equatable {
    public let title: String
    public let artist: String
    public let album: String
    public let player: String // "Spotify", "Apple Music", "YouTube", "Chrome", "Safari", "Browser Video"
    public let isPlaying: Bool
    public let position: Double
    public let duration: Double
    public let artworkData: Data?
    public let sourceIcon: String
    public let isVideo: Bool
    
    public init(
        title: String,
        artist: String,
        album: String,
        player: String,
        isPlaying: Bool,
        position: Double = 0,
        duration: Double = 0,
        artworkData: Data? = nil,
        sourceIcon: String = "music.note",
        isVideo: Bool = false
    ) {
        self.title = title
        self.artist = artist
        self.album = album
        self.player = player
        self.isPlaying = isPlaying
        self.position = position
        self.duration = duration
        self.artworkData = artworkData
        self.sourceIcon = sourceIcon
        self.isVideo = isVideo
    }
}

public class MediaService: ObservableObject {
    public static let shared = MediaService()
    
    @Published public var currentTrack: MediaTrack? = nil
    @Published public var isPlaying: Bool = false
    @Published public var hasActiveMedia: Bool = false
    @Published public var volume: Double = 0.5
    
    private var pollTimer: Timer?
    private let scriptQueue = DispatchQueue(label: "notch.media.script.queue", qos: .utility)
    private var isQueryingFallback = false
    private var lastFallbackCheckTime: Date = .distantPast
    
    // Dynamic MediaRemote Function Pointers
    private typealias MRGetInfoFn = @convention(c) (DispatchQueue, @escaping ([String: Any]) -> Void) -> Void
    private typealias MRSendCmdFn = @convention(c) (Int32, AnyObject?) -> Bool
    private typealias MRRegisterFn = @convention(c) (DispatchQueue) -> Void
    
    private var mrGetNowPlayingInfo: MRGetInfoFn?
    private var mrSendCommand: MRSendCmdFn?
    private var mrRegisterNotifications: MRRegisterFn?
    private var isMediaRemoteLoaded = false
    
    public init() {
        loadMediaRemoteFramework()
        setupDistributedObservers()
        startPolling()
    }
    
    private func loadMediaRemoteFramework() {
        guard let bundle = Bundle(path: "/System/Library/PrivateFrameworks/MediaRemote.framework"), bundle.load() else {
            return
        }
        
        let bundleId = "com.apple.MediaRemote" as CFString
        if let bundleRef = CFBundleGetBundleWithIdentifier(bundleId) {
            if let getPtr = CFBundleGetFunctionPointerForName(bundleRef, "MRMediaRemoteGetNowPlayingInfo" as CFString) {
                self.mrGetNowPlayingInfo = unsafeBitCast(getPtr, to: MRGetInfoFn.self)
            }
            if let cmdPtr = CFBundleGetFunctionPointerForName(bundleRef, "MRMediaRemoteSendCommand" as CFString) {
                self.mrSendCommand = unsafeBitCast(cmdPtr, to: MRSendCmdFn.self)
            }
            if let regPtr = CFBundleGetFunctionPointerForName(bundleRef, "MRMediaRemoteRegisterForNowPlayingNotifications" as CFString) {
                self.mrRegisterNotifications = unsafeBitCast(regPtr, to: MRRegisterFn.self)
            }
            isMediaRemoteLoaded = (mrGetNowPlayingInfo != nil)
            
            // Register for system-wide now playing notifications
            mrRegisterNotifications?(DispatchQueue.main)
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name("kMRMediaRemoteNowPlayingInfoDidChangeNotification"),
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.checkMedia()
            }
        }
    }
    
    private func setupDistributedObservers() {
        // Instant Spotify status change listener
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.spotify.client.PlaybackStateChanged"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkMedia()
        }
        
        // Instant Apple Music status change listener
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.apple.Music.playerInfo"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkMedia()
        }
    }
    
    public func startPolling() {
        checkMedia()
        pollTimer?.invalidate()
        // Fast 1.0s polling ensures smooth tracking and immediate YouTube/browser media detection
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkMedia()
        }
    }
    
    public func checkMedia() {
        // Priority 1: Check System-Wide MediaRemote (Captures YouTube, Chrome, Safari, Podcasts, Spotify, Apple Music)
        if let mrGetInfo = mrGetNowPlayingInfo {
            mrGetInfo(DispatchQueue.global(qos: .utility)) { [weak self] info in
                guard let self = self else { return }
                
                let title = (info["kMRMediaRemoteNowPlayingInfoTitle"] as? String) ??
                            (info["Title"] as? String) ?? ""
                let artist = (info["kMRMediaRemoteNowPlayingInfoArtist"] as? String) ??
                             (info["Artist"] as? String) ?? ""
                let album = (info["kMRMediaRemoteNowPlayingInfoAlbum"] as? String) ??
                            (info["Album"] as? String) ?? ""
                let rate = (info["kMRMediaRemoteNowPlayingInfoPlaybackRate"] as? Double) ?? 0.0
                let isPlaying = rate > 0.05
                let pos = (info["kMRMediaRemoteNowPlayingInfoElapsedTime"] as? Double) ?? 0.0
                let dur = (info["kMRMediaRemoteNowPlayingInfoDuration"] as? Double) ?? 0.0
                let artworkData = info["kMRMediaRemoteNowPlayingInfoArtworkData"] as? Data
                
                if !title.isEmpty {
                    // Detect Source & Icon
                    let player: String
                    let sourceIcon: String
                    let isVideo: Bool
                    
                    let lowerTitle = title.lowercased()
                    let lowerAlbum = album.lowercased()
                    let lowerArtist = artist.lowercased()
                    
                    if lowerAlbum.contains("youtube") || lowerTitle.contains("youtube") || lowerArtist.contains("youtube") {
                        player = "YouTube"
                        sourceIcon = "play.rectangle.fill"
                        isVideo = true
                    } else if lowerTitle.contains(".mp4") || lowerTitle.contains(".mkv") || lowerTitle.contains(".mov") {
                        player = "Video Output"
                        sourceIcon = "film.fill"
                        isVideo = true
                    } else if self.isAppRunning("com.spotify.client") {
                        player = "Spotify"
                        sourceIcon = "music.note"
                        isVideo = false
                    } else if self.isAppRunning("com.apple.Music") {
                        player = "Apple Music"
                        sourceIcon = "applelogo"
                        isVideo = false
                    } else if self.isAppRunning("com.google.Chrome") || self.isAppRunning("com.apple.Safari") || self.isAppRunning("company.thebrowser.Browser") {
                        player = "Web Media"
                        sourceIcon = "globe"
                        isVideo = true
                    } else {
                        player = "System Audio"
                        sourceIcon = "speaker.wave.3.fill"
                        isVideo = false
                    }
                    
                    let track = MediaTrack(
                        title: title,
                        artist: artist.isEmpty ? "Media Player" : artist,
                        album: album.isEmpty ? player : album,
                        player: player,
                        isPlaying: isPlaying,
                        position: pos,
                        duration: dur,
                        artworkData: artworkData,
                        sourceIcon: sourceIcon,
                        isVideo: isVideo
                    )
                    
                    DispatchQueue.main.async {
                        self.currentTrack = track
                        self.isPlaying = isPlaying
                        self.hasActiveMedia = true
                    }
                    return
                }
                
                // Fallback to direct script queries if MediaRemote returned blank
                self.fallbackQueryActivePlayer()
            }
        } else {
            fallbackQueryActivePlayer()
        }
    }
    
    private func fallbackQueryActivePlayer() {
        scriptQueue.async { [weak self] in
            guard let self = self else { return }
            
            // In-flight guard: If a previous script query is already running, immediately drop this request
            guard !self.isQueryingFallback else { return }
            
            // Throttle cooldown: Only query fallback scripts at most once every 3.0 seconds
            let now = Date()
            guard now.timeIntervalSince(self.lastFallbackCheckTime) >= 3.0 else { return }
            
            self.isQueryingFallback = true
            self.lastFallbackCheckTime = now
            
            defer {
                self.isQueryingFallback = false
            }
            
            // 1. Spotify
            if self.isAppRunning("com.spotify.client"), let track = self.querySpotify() {
                DispatchQueue.main.async {
                    self.currentTrack = track
                    self.isPlaying = track.isPlaying
                    self.hasActiveMedia = true
                }
                return
            }
            
            // 2. Apple Music
            if self.isAppRunning("com.apple.Music"), let track = self.queryAppleMusic() {
                DispatchQueue.main.async {
                    self.currentTrack = track
                    self.isPlaying = track.isPlaying
                    self.hasActiveMedia = true
                }
                return
            }
            
            // 3. Web Browser Active YouTube Tab
            if let track = self.queryBrowserYouTube() {
                DispatchQueue.main.async {
                    self.currentTrack = track
                    self.isPlaying = track.isPlaying
                    self.hasActiveMedia = true
                }
                return
            }
            
            DispatchQueue.main.async {
                self.currentTrack = nil
                self.isPlaying = false
                self.hasActiveMedia = false
            }
        }
    }
    
    private func isAppRunning(_ bundleId: String) -> Bool {
        return !NSRunningApplication.runningApplications(withBundleIdentifier: bundleId).isEmpty
    }
    
    private func querySpotify() -> MediaTrack? {
        let script = """
        tell application "Spotify"
            try
                if player state is playing or player state is paused then
                    set tName to name of current track
                    set aName to artist of current track
                    set albName to album of current track
                    set pState to (player state is playing)
                    set pos to player position
                    set dur to (duration of current track) / 1000
                    set artUrl to artwork url of current track
                    return tName & "|||" & aName & "|||" & albName & "|||" & (pState as string) & "|||" & (pos as string) & "|||" & (dur as string) & "|||" & artUrl
                end if
            end try
        end tell
        """
        guard let output = runAppleScript(script), !output.isEmpty else { return nil }
        let parts = output.components(separatedBy: "|||")
        guard parts.count >= 4 else { return nil }
        let isPlaying = parts[3].trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "true"
        let pos = parts.count >= 5 ? Double(parts[4].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 : 0
        let dur = parts.count >= 6 ? Double(parts[5].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 : 0
        let artUrlStr = parts.count >= 7 ? parts[6].trimmingCharacters(in: .whitespacesAndNewlines) : ""
        
        var artData: Data? = nil
        if let url = URL(string: artUrlStr), !artUrlStr.isEmpty {
            artData = try? Data(contentsOf: url)
        }
        
        return MediaTrack(
            title: parts[0],
            artist: parts[1],
            album: parts[2],
            player: "Spotify",
            isPlaying: isPlaying,
            position: pos,
            duration: dur,
            artworkData: artData,
            sourceIcon: "music.note",
            isVideo: false
        )
    }
    
    private func queryAppleMusic() -> MediaTrack? {
        let script = """
        tell application "Music"
            try
                if player state is playing or player state is paused then
                    set tName to name of current track
                    set aName to artist of current track
                    set albName to album of current track
                    set pState to (player state is playing)
                    set pos to player position
                    set dur to duration of current track
                    return tName & "|||" & aName & "|||" & albName & "|||" & (pState as string) & "|||" & (pos as string) & "|||" & (dur as string)
                end if
            end try
        end tell
        """
        guard let output = runAppleScript(script), !output.isEmpty else { return nil }
        let parts = output.components(separatedBy: "|||")
        guard parts.count >= 4 else { return nil }
        let isPlaying = parts[3].trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "true"
        let pos = parts.count >= 5 ? Double(parts[4].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 : 0
        let dur = parts.count >= 6 ? Double(parts[5].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 : 0
        
        return MediaTrack(
            title: parts[0],
            artist: parts[1],
            album: parts[2],
            player: "Apple Music",
            isPlaying: isPlaying,
            position: pos,
            duration: dur,
            artworkData: nil,
            sourceIcon: "applelogo",
            isVideo: false
        )
    }
    
    private func queryBrowserYouTube() -> MediaTrack? {
        // Check Google Chrome for active YouTube video in front window
        if isAppRunning("com.google.Chrome") {
            let script = """
            tell application "Google Chrome"
                try
                    if (count of windows) > 0 then
                        set t to active tab of front window
                        set tUrl to URL of t
                        if (tUrl contains "youtube.com/watch") or (tUrl contains "music.youtube.com") then
                            return title of t
                        end if
                    end if
                end try
            end tell
            """
            if let title = runAppleScript(script), !title.isEmpty {
                let cleanTitle = title.replacingOccurrences(of: " - YouTube", with: "")
                return MediaTrack(
                    title: cleanTitle,
                    artist: "YouTube Video",
                    album: "Chrome Stream",
                    player: "YouTube",
                    isPlaying: true,
                    position: 0,
                    duration: 0,
                    artworkData: nil,
                    sourceIcon: "play.rectangle.fill",
                    isVideo: true
                )
            }
        }
        
        // Check Safari for active YouTube video in front window
        if isAppRunning("com.apple.Safari") {
            let script = """
            tell application "Safari"
                try
                    if (count of windows) > 0 then
                        set t to current tab of front window
                        set tUrl to URL of t
                        if (tUrl contains "youtube.com/watch") or (tUrl contains "music.youtube.com") then
                            return name of t
                        end if
                    end if
                end try
            end tell
            """
            if let title = runAppleScript(script), !title.isEmpty {
                let cleanTitle = title.replacingOccurrences(of: " - YouTube", with: "")
                return MediaTrack(
                    title: cleanTitle,
                    artist: "YouTube Video",
                    album: "Safari Stream",
                    player: "YouTube",
                    isPlaying: true,
                    position: 0,
                    duration: 0,
                    artworkData: nil,
                    sourceIcon: "play.rectangle.fill",
                    isVideo: true
                )
            }
        }
        
        return nil
    }
    
    private func runAppleScript(_ source: String) -> String? {
        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: source) {
            let output = scriptObject.executeAndReturnError(&error)
            if error == nil {
                return output.stringValue
            }
        }
        return nil
    }
    
    public func togglePlayPause() {
        if let sendCmd = mrSendCommand {
            _ = sendCmd(0, nil) // kMRTogglePlayPause
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
            return
        }
        
        if let track = currentTrack {
            if track.player == "Spotify" {
                _ = runAppleScript("tell application \"Spotify\" to playpause")
            } else if track.player == "Apple Music" {
                _ = runAppleScript("tell application \"Music\" to playpause")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
        }
    }
    
    public func nextTrack() {
        if let sendCmd = mrSendCommand {
            _ = sendCmd(4, nil) // kMRNextTrack
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
            return
        }
        
        if let track = currentTrack {
            if track.player == "Spotify" {
                _ = runAppleScript("tell application \"Spotify\" to next track")
            } else if track.player == "Apple Music" {
                _ = runAppleScript("tell application \"Music\" to next track")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
        }
    }
    
    public func previousTrack() {
        if let sendCmd = mrSendCommand {
            _ = sendCmd(5, nil) // kMRPreviousTrack
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
            return
        }
        
        if let track = currentTrack {
            if track.player == "Spotify" {
                _ = runAppleScript("tell application \"Spotify\" to previous track")
            } else if track.player == "Apple Music" {
                _ = runAppleScript("tell application \"Music\" to previous track")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.checkMedia()
            }
        }
    }
    
    public func setVolume(_ val: Double) {
        volume = val
        let volPct = Int(val * 100)
        _ = runAppleScript("set volume output volume \(volPct)")
    }
}
