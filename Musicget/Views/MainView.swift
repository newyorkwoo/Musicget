//
//  MainView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct MainView: View {
    @StateObject private var downloadManager = DownloadManager.shared
    @StateObject private var playerViewModel = PlayerViewModel()
    @State private var selectedTab = 0
    @State private var showSettings = false
    @State private var showPlayer = false
    @State private var showSetupGuide = false
    @State private var showDisclaimer = false
    @State private var showDependencyCheck = false
    @AppStorage("hasAcceptedDisclaimer") private var hasAcceptedDisclaimer = false
    @AppStorage("hasCheckedDependencies") private var hasCheckedDependencies = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 簡約頂部導航欄
            MinimalTopBar(showSettings: $showSettings)
            
            Divider()
                .opacity(0.3)
            
            // 主內容區
            TabView(selection: $selectedTab) {
                // 下載標籤頁
                DownloadTabView(
                    downloadManager: downloadManager,
                    playerViewModel: playerViewModel,
                    showPlayer: $showPlayer
                )
                .tabItem {
                    Label("下載", systemImage: "arrow.down.circle")
                }
                .tag(0)
                
                // 歷史記錄標籤頁
                HistoryTabView(
                    downloadManager: downloadManager,
                    playerViewModel: playerViewModel,
                    showPlayer: $showPlayer
                )
                .tabItem {
                    Label("歷史", systemImage: "clock")
                }
                .tag(1)
            }
            
            // 簡約播放器控制欄
            if playerViewModel.currentItem != nil {
                Divider()
                    .opacity(0.3)
                MinimalMiniPlayer(playerViewModel: playerViewModel, showPlayer: $showPlayer)
            }
        }
        .frame(minWidth: 700, minHeight: 600)
        .background(Color(nsColor: .controlBackgroundColor))
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showPlayer) {
            PlayerView(playerViewModel: playerViewModel)
        }
        .sheet(isPresented: $showSetupGuide) {
            SetupGuideView()
        }
        .sheet(isPresented: $showDisclaimer) {
            DisclaimerView()
        }
        .sheet(isPresented: $showDependencyCheck) {
            DependencyCheckView(isPresented: $showDependencyCheck)
        }
        .onAppear {
            checkFirstLaunch()
            checkDependencies()
        }
    }
    
    private func checkFirstLaunch() {
        if !hasAcceptedDisclaimer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showDisclaimer = true
            }
        }
    }
    
    private func checkDependencies() {
        // 在接受免責聲明後檢查依賴
        if hasAcceptedDisclaimer && !hasCheckedDependencies {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showDependencyCheck = true
                hasCheckedDependencies = true
            }
        }
    }
    
    private func checkYtDlpInstallation() {
        let paths = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/opt/local/bin/yt-dlp"
        ]
        
        let isInstalled = paths.contains { FileManager.default.fileExists(atPath: $0) }
        
        if !isInstalled {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showSetupGuide = true
            }
        }
    }
}

// 簡約頂部欄
struct MinimalTopBar: View {
    @Binding var showSettings: Bool
    
    var body: some View {
        HStack {
            // Logo
            HStack(spacing: 6) {
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(.primary.opacity(0.7))
                Text("Musicget")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary.opacity(0.9))
            }
            
            Spacer()
            
            // 設置按鈕
            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(.primary.opacity(0.6))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .help("設置")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

// 簡約迷你播放器
struct MinimalMiniPlayer: View {
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // 封面圖（縮小）
            if let item = playerViewModel.currentItem,
               let thumbnailURL = item.thumbnail,
               let url = URL(string: thumbnailURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                } placeholder: {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 40, height: 40)
                }
            }
            
            // 歌曲信息
            VStack(alignment: .leading, spacing: 2) {
                if let item = playerViewModel.currentItem {
                    Text(item.title)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    
                    if let author = item.author {
                        Text(author)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            // 控制按鈕（極簡）
            HStack(spacing: 20) {
                Button(action: { playerViewModel.skipBackward() }) {
                    Image(systemName: "gobackward.10")
                        .font(.system(size: 14, weight: .light))
                }
                .buttonStyle(.plain)
                
                Button(action: { playerViewModel.togglePlayPause() }) {
                    Image(systemName: playerViewModel.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 16))
                }
                .buttonStyle(.plain)
                
                Button(action: { playerViewModel.skipForward() }) {
                    Image(systemName: "goforward.10")
                        .font(.system(size: 14, weight: .light))
                }
                .buttonStyle(.plain)
                
                Button(action: { showPlayer = true }) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 14, weight: .light))
                }
                .buttonStyle(.plain)
            }
            .foregroundColor(.primary.opacity(0.7))
            
            // 時間顯示
            Text("\(playerViewModel.formatTime(playerViewModel.currentTime)) / \(playerViewModel.formatTime(playerViewModel.duration))")
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }
}

#Preview {
    MainView()
}
