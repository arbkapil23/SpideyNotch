import SwiftUI
import AppKit

public struct MediaDeckTabView: View {
    @ObservedObject private var mediaService = MediaService.shared
    @ObservedObject private var ambiance = AmbianceSoundManager.shared
    @ObservedObject private var visualizer = EqualizerVisualizerModel.shared
    @ObservedObject private var systemControls = SystemControlService.shared
    
    @State private var discRotation: Double = 0.0
    
    public init() {}
    
    public var body: some View {
        HStack(spacing: 12) {
            // Column 1: Universal Now Playing Deck & Video/Audio Stream Engine
            NowPlayingDeckCard(
                mediaService: mediaService,
                ambiance: ambiance,
                systemControls: systemControls,
                discRotation: $discRotation
            )
            .frame(width: 422, height: 350)
            
            // Column 2: 16-Band Equalizer & Integrated Suit Audio Soundscapes
            EqualizerAmbientDeckCard(
                mediaService: mediaService,
                ambiance: ambiance,
                visualizer: visualizer
            )
            .frame(width: 422, height: 350)
        }
        .frame(width: 856, height: 350)
        .onAppear {
            if mediaService.isPlaying {
                withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                    discRotation = 360.0
                }
            }
        }
        .onChange(of: mediaService.isPlaying) { _, playing in
            if playing {
                withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                    discRotation = 360.0
                }
            } else {
                discRotation = 0.0
            }
        }
    }
}

// MARK: - 1. Universal Now Playing Deck Card
struct NowPlayingDeckCard: View {
    @ObservedObject var mediaService: MediaService
    @ObservedObject var ambiance: AmbianceSoundManager
    @ObservedObject var systemControls: SystemControlService
    @Binding var discRotation: Double
    
    private var trackProgress: Double {
        guard let track = mediaService.currentTrack, track.duration > 0 else { return 0.35 }
        return min(1.0, max(0.0, track.position / track.duration))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "music.note.list")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(NotchTab.media.tintColor)
                Text("SPIDER-BEATS & UNIVERSAL MEDIA")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                if let track = mediaService.currentTrack {
                    HStack(spacing: 4) {
                        Image(systemName: track.sourceIcon)
                            .font(.system(size: 8.5, weight: .bold))
                        Text(track.player.uppercased())
                            .font(.system(size: 8, weight: .black, design: .monospaced))
                    }
                    .foregroundColor(badgeColor(for: track.player))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(badgeColor(for: track.player).opacity(0.15))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(badgeColor(for: track.player).opacity(0.4), lineWidth: 0.8))
                }
            }
            
            // Track Info with Album / Video Thumbnail
            HStack(spacing: 12) {
                // High-Res Artwork / Video Thumbnail / Vinyl Disc Tile
                ZStack {
                    if let track = mediaService.currentTrack, let data = track.artworkData, let img = NSImage(data: data) {
                        Image(nsImage: img)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 66, height: 66)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.5), radius: 6, x: 0, y: 3)
                    } else {
                        // Vinyl Disc Tile
                        Circle()
                            .fill(Color(red: 0.10, green: 0.10, blue: 0.12))
                            .frame(width: 64, height: 64)
                            .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
                        
                        Circle().stroke(Color.white.opacity(0.06), lineWidth: 1).frame(width: 48, height: 48)
                        Circle().stroke(Color.white.opacity(0.06), lineWidth: 1).frame(width: 34, height: 34)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.98, green: 0.22, blue: 0.45), Color(red: 0.55, green: 0.15, blue: 0.85)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 22, height: 22)
                            .shadow(color: NotchTab.media.tintColor.opacity(0.5), radius: 6)
                        
                        Image(systemName: mediaService.currentTrack?.isVideo == true ? "play.rectangle.fill" : (mediaService.isPlaying ? "waveform" : "music.note"))
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(-discRotation))
                    }
                }
                .rotationEffect(.degrees(mediaService.currentTrack?.artworkData != nil ? 0 : discRotation))
                
                // Track & Media Details
                VStack(alignment: .leading, spacing: 3) {
                    if let track = mediaService.currentTrack {
                        Text(track.title)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        HStack(spacing: 4) {
                            if track.isVideo {
                                Image(systemName: "video.fill")
                                    .font(.system(size: 8))
                                    .foregroundColor(Color.red)
                            }
                            Text(track.artist.isEmpty ? "Unknown Artist" : track.artist)
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundColor(NotchTab.media.tintColor)
                                .lineLimit(1)
                        }
                        
                        Text(track.album.isEmpty ? track.player : track.album)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                            .lineLimit(1)
                    } else {
                        Text(ambiance.isPlaying ? ambiance.activeSound.rawValue : "No Active Media Output")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(ambiance.isPlaying ? "Playing Suit Soundscape" : "Supports YouTube, Browser, Spotify & Apple Music")
                            .font(.system(size: 9.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                Spacer()
            }
            .padding(10)
            .background(Color.white.opacity(0.04))
            .cornerRadius(12)
            
            // Progress Bar & Duration Telemetry
            VStack(spacing: 3) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [NotchTab.media.tintColor, Color.cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(4, geo.size.width * CGFloat(trackProgress)))
                    }
                }
                .frame(height: 4)
                
                HStack {
                    if let track = mediaService.currentTrack, track.duration > 0 {
                        Text(formatSeconds(Int(track.position)))
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                        Text(formatSeconds(Int(track.duration)))
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.5))
                    } else {
                        Text("LIVE AUDIO STREAM")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.4))
                        Spacer()
                        Text(mediaService.isPlaying ? "PLAYING" : "IDLE")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundColor(mediaService.isPlaying ? Color.green : Color.white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 4)
            
            // Universal Playback Controls Row
            HStack(spacing: 14) {
                Spacer()
                
                Button {
                    mediaService.previousTrack()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(8)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Button {
                    mediaService.togglePlayPause()
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.25, blue: 0.45), Color(red: 0.65, green: 0.15, blue: 0.85)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 38, height: 38)
                            .shadow(color: Color.pink.opacity(0.5), radius: 6, x: 0, y: 2)
                        
                        Image(systemName: mediaService.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                
                Button {
                    mediaService.nextTrack()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(8)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            
            Spacer()
            
            // Output Volume Slider Inset
            HStack(spacing: 6) {
                Image(systemName: "speaker.wave.1.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.5))
                
                Slider(
                    value: Binding(
                        get: { systemControls.outputVolume },
                        set: { newVol in systemControls.setVolume(newVol) }
                    ),
                    in: 0.0...1.0
                )
                .accentColor(NotchTab.media.tintColor)
                
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 9))
                    .foregroundColor(NotchTab.media.tintColor)
            }
            .padding(8)
            .background(Color.white.opacity(0.04))
            .cornerRadius(10)
        }
        .padding(12)
        .background(Color.black.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [NotchTab.media.tintColor.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
    
    private func badgeColor(for player: String) -> Color {
        switch player {
        case "Spotify": return Color.green
        case "Apple Music": return Color.pink
        case "YouTube": return Color.red
        default: return Color.cyan
        }
    }
    
    private func formatSeconds(_ secs: Int) -> String {
        let m = secs / 60
        let s = secs % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - 2. Equalizer & Integrated Suit Audio Soundscapes Card
struct EqualizerAmbientDeckCard: View {
    @ObservedObject var mediaService: MediaService
    @ObservedObject var ambiance: AmbianceSoundManager
    @ObservedObject var visualizer: EqualizerVisualizerModel
    
    @State private var selectedAcousticMode: String = "Stark Suit"
    @State private var sleepTimerMinutes: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.cyan)
                Text("EQUALIZER & SUIT AUDIO SOUNDSCAPES")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Text("16-BAND")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.cyan)
            }
            
            // 16-Band Dynamic Animated Visualizer
            HStack(alignment: .bottom, spacing: 3.5) {
                ForEach(0..<16, id: \.self) { i in
                    let h: CGFloat = (mediaService.isPlaying || ambiance.isPlaying)
                        ? visualizer.bars[i % visualizer.bars.count]
                        : CGFloat(4 + (i % 3) * 2)
                    
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(
                            LinearGradient(
                                colors: [Color.cyan, Color.pink, Color.purple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: max(3.5, h))
                        .animation(.easeOut(duration: 0.10), value: h)
                }
            }
            .frame(height: 34)
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white.opacity(0.04))
            .cornerRadius(10)
            
            // Soundscapes Grid (Suit Audio integration)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("SUIT AMBIANCE SOUNDSCAPES")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    if ambiance.activeSound != .off {
                        Text(ambiance.activeSound.rawValue.uppercased())
                            .font(.system(size: 7.5, weight: .black, design: .monospaced))
                            .foregroundColor(Color.cyan)
                    }
                }
                
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 5), GridItem(.flexible(), spacing: 5), GridItem(.flexible(), spacing: 5)], spacing: 5) {
                    ForEach(AmbianceSound.allCases) { sound in
                        let isActive = ambiance.activeSound == sound && ambiance.isPlaying
                        Button {
                            ambiance.setSound(sound)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: sound.icon)
                                    .font(.system(size: 8.5))
                                Text(sound.rawValue)
                                    .font(.system(size: 8.5, weight: .semibold, design: .rounded))
                                    .lineLimit(1)
                            }
                            .foregroundColor(isActive ? .black : .white.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(isActive ? Color.cyan : Color.white.opacity(0.05))
                            .cornerRadius(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(isActive ? Color.cyan : Color.white.opacity(0.08), lineWidth: 0.8)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            // Spatial Environment Modes & Sleep Timer
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("SPATIAL ACOUSTIC")
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.45))
                    
                    HStack(spacing: 4) {
                        ForEach(["Stark Suit", "Queens Roof", "Sub-Lab"], id: \.self) { mode in
                            Button {
                                selectedAcousticMode = mode
                            } label: {
                                Text(mode)
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(selectedAcousticMode == mode ? .black : .white.opacity(0.8))
                                    .padding(.vertical, 3.5)
                                    .padding(.horizontal, 5)
                                    .background(selectedAcousticMode == mode ? Color.cyan : Color.white.opacity(0.06))
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(6)
                .background(Color.white.opacity(0.04))
                .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Image(systemName: "moon.zzz.fill")
                            .font(.system(size: 7.5))
                            .foregroundColor(Color.purple)
                        Text("SLEEP FADE")
                            .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    
                    HStack(spacing: 4) {
                        ForEach([15, 30, 60], id: \.self) { mins in
                            Button {
                                sleepTimerMinutes = (sleepTimerMinutes == mins) ? 0 : mins
                            } label: {
                                Text("\(mins)m")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(sleepTimerMinutes == mins ? .white : .white.opacity(0.7))
                                    .padding(.vertical, 3.5)
                                    .padding(.horizontal, 5)
                                    .background(sleepTimerMinutes == mins ? Color.purple.opacity(0.5) : Color.white.opacity(0.06))
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(6)
                .background(Color.white.opacity(0.04))
                .cornerRadius(8)
            }
            
            Spacer()
            
            // Quick Launch External Apps (Spotify, Apple Music, YouTube)
            HStack(spacing: 8) {
                Button {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.spotify.client") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right.square.fill")
                            .font(.system(size: 8.5))
                        Text("Spotify")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundColor(.green)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity)
                    .background(Color.green.opacity(0.12))
                    .cornerRadius(7)
                }
                .buttonStyle(.plain)
                
                Button {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Music") {
                        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right.square.fill")
                            .font(.system(size: 8.5))
                        Text("Apple Music")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundColor(.pink)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity)
                    .background(Color.pink.opacity(0.12))
                    .cornerRadius(7)
                }
                .buttonStyle(.plain)
                
                Button {
                    if let url = URL(string: "https://www.youtube.com") {
                        NSWorkspace.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 8.5))
                        Text("YouTube")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundColor(.red)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity)
                    .background(Color.red.opacity(0.12))
                    .cornerRadius(7)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.media.tintColor.opacity(0.40)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
        )
    }
}
