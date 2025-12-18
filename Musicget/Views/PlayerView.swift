//
//  PlayerView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI
import AVKit

struct PlayerView: View {
    @ObservedObject var playerViewModel: PlayerViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // 頂部控制欄
            HStack {
                Text(playerViewModel.currentItem?.title ?? "播放器")
                    .font(.headline)
                    .lineLimit(1)
                
                Spacer()
                
                Button(action: { 
                    playerViewModel.stop()
                    dismiss() 
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
                .keyboardShortcut(.cancelAction)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            Divider()
            
            // 主內容區
            GeometryReader { geometry in
                VStack(spacing: 20) {
                    Spacer()
                    
                    // 專輯封面或視頻播放器
                    if let item = playerViewModel.currentItem {
                        if item.mediaType == .audio {
                            // 音頻封面
                            VStack(spacing: 20) {
                                if let thumbnailURL = item.thumbnail, let url = URL(string: thumbnailURL) {
                                    AsyncImage(url: url) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 300, height: 300)
                                            .cornerRadius(20)
                                            .shadow(radius: 10)
                                    } placeholder: {
                                        ProgressView()
                                            .frame(width: 300, height: 300)
                                            .background(Color.gray.opacity(0.2))
                                            .cornerRadius(20)
                                    }
                                } else {
                                    Image(systemName: "music.note")
                                        .font(.system(size: 80))
                                        .foregroundColor(.gray)
                                        .frame(width: 300, height: 300)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(20)
                                }
                                
                                // 歌曲信息
                                VStack(spacing: 8) {
                                    Text(item.title)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                    
                                    if let author = item.author {
                                        Text(author)
                                            .font(.headline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        } else {
                            // 視頻播放器
                            if case .completed(_) = item.status,
                               let player = playerViewModel.player {
                                VideoPlayerView(player: player)
                                    .frame(maxWidth: geometry.size.width - 40)
                                    .frame(height: 400)
                                    .cornerRadius(15)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // 播放控制
                    PlayerControlsView(playerViewModel: playerViewModel)
                        .padding()
                }
            }
        }
        .frame(width: 600, height: 700)
    }
}

struct PlayerControlsView: View {
    @ObservedObject var playerViewModel: PlayerViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // 進度條
            VStack(spacing: 8) {
                Slider(
                    value: Binding(
                        get: { playerViewModel.currentTime },
                        set: { playerViewModel.seek(to: $0) }
                    ),
                    in: 0...max(playerViewModel.duration, 1)
                )
                
                HStack {
                    Text(playerViewModel.formatTime(playerViewModel.currentTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(playerViewModel.formatTime(playerViewModel.duration))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // 控制按鈕
            HStack(spacing: 30) {
                // 後退 10 秒
                Button(action: { playerViewModel.skipBackward() }) {
                    Image(systemName: "gobackward.10")
                        .font(.title)
                }
                .buttonStyle(.borderless)
                
                // 播放/暫停
                Button(action: { playerViewModel.togglePlayPause() }) {
                    Image(systemName: playerViewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                }
                .buttonStyle(.borderless)
                
                // 前進 10 秒
                Button(action: { playerViewModel.skipForward() }) {
                    Image(systemName: "goforward.10")
                        .font(.title)
                }
                .buttonStyle(.borderless)
            }
            
            // 音量控制
            HStack(spacing: 10) {
                Image(systemName: "speaker.fill")
                    .foregroundColor(.secondary)
                
                Slider(
                    value: Binding(
                        get: { playerViewModel.volume },
                        set: { playerViewModel.setVolume($0) }
                    ),
                    in: 0...1
                )
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(15)
    }
}

struct MiniPlayerView: View {
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            // 封面
            if let item = playerViewModel.currentItem,
               let thumbnailURL = item.thumbnail,
               let url = URL(string: thumbnailURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 50, height: 50)
                        .cornerRadius(5)
                } placeholder: {
                    Image(systemName: "music.note")
                        .frame(width: 50, height: 50)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(5)
                }
            }
            
            // 信息
            VStack(alignment: .leading, spacing: 3) {
                if let item = playerViewModel.currentItem {
                    Text(item.title)
                        .font(.caption)
                        .fontWeight(.medium)
                        .lineLimit(1)
                    
                    if let author = item.author {
                        Text(author)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            // 控制按鈕
            HStack(spacing: 20) {
                Button(action: { playerViewModel.skipBackward() }) {
                    Image(systemName: "gobackward.10")
                }
                .buttonStyle(.borderless)
                
                Button(action: { playerViewModel.togglePlayPause() }) {
                    Image(systemName: playerViewModel.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title3)
                }
                .buttonStyle(.borderless)
                
                Button(action: { playerViewModel.skipForward() }) {
                    Image(systemName: "goforward.10")
                }
                .buttonStyle(.borderless)
                
                Button(action: { showPlayer = true }) {
                    Image(systemName: "chevron.up")
                }
                .buttonStyle(.borderless)
            }
            
            // 進度
            Text("\(playerViewModel.formatTime(playerViewModel.currentTime)) / \(playerViewModel.formatTime(playerViewModel.duration))")
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(width: 80)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
    }
}

#Preview {
    PlayerView(playerViewModel: PlayerViewModel())
}

// 自定義視頻播放器視圖
struct VideoPlayerView: NSViewRepresentable {
    let player: AVPlayer
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspect
        view.wantsLayer = true
        view.layer = playerLayer
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let layer = nsView.layer as? AVPlayerLayer {
            layer.player = player
        }
    }
    
    static func dismantleNSView(_ nsView: NSView, coordinator: ()) {
        if let layer = nsView.layer as? AVPlayerLayer {
            layer.player = nil
        }
    }
}
