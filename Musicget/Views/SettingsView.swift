//
//  SettingsView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // 標題欄
            HStack {
                Text("設置")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button("完成") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            // 設置內容
            ScrollView {
                VStack(spacing: 25) {
                    // 下載設置
                    SettingsSection(title: "下載設置") {
                        VStack(spacing: 15) {
                            // 下載路徑
                            VStack(alignment: .leading, spacing: 8) {
                                Text("下載位置")
                                    .font(.headline)
                                
                                HStack {
                                    Text(settings.downloadPath)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    Button("選擇...") {
                                        selectDownloadFolder()
                                    }
                                    .buttonStyle(.bordered)
                                    
                                    Button("打開") {
                                        NSWorkspace.shared.open(settings.downloadURL)
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding(10)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            Divider()
                            
                            // 並發下載數
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("同時下載數量")
                                        .font(.headline)
                                    Spacer()
                                    Text("\(settings.maxConcurrentDownloads)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                }
                                
                                Slider(
                                    value: Binding(
                                        get: { Double(settings.maxConcurrentDownloads) },
                                        set: { settings.maxConcurrentDownloads = Int($0) }
                                    ),
                                    in: 1...5,
                                    step: 1
                                )
                                
                                Text("建議設置 2-3 個以平衡速度和系統資源")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // 通知設置
                    SettingsSection(title: "通知設置") {
                        VStack(spacing: 15) {
                            Toggle("下載完成後通知", isOn: $settings.notifyOnComplete)
                            
                            Toggle("自動打開下載的文件", isOn: $settings.autoOpenFile)
                        }
                    }
                    
                    // 默認設置
                    SettingsSection(title: "默認設置") {
                        VStack(spacing: 15) {
                            // 默認媒體類型
                            VStack(alignment: .leading, spacing: 8) {
                                Text("默認類型")
                                    .font(.headline)
                                
                                Picker("", selection: $settings.defaultMediaType) {
                                    Text("僅音頻").tag(MediaType.audio.rawValue)
                                    Text("視頻+音頻").tag(MediaType.video.rawValue)
                                }
                                .pickerStyle(.segmented)
                            }
                            
                            Divider()
                            
                            // 默認音質
                            VStack(alignment: .leading, spacing: 8) {
                                Text("默認音頻品質")
                                    .font(.headline)
                                
                                Picker("", selection: $settings.defaultAudioQuality) {
                                    ForEach(QualityOption.audioQualities, id: \.label) { quality in
                                        Text(quality.label).tag(quality.label)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                            
                            Divider()
                            
                            // 默認畫質
                            VStack(alignment: .leading, spacing: 8) {
                                Text("默認視頻畫質")
                                    .font(.headline)
                                
                                Picker("", selection: $settings.defaultVideoQuality) {
                                    ForEach(QualityOption.videoQualities, id: \.label) { quality in
                                        Text(quality.label).tag(quality.label)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                        }
                    }
                    
                    // 關於
                    SettingsSection(title: "關於") {
                        VStack(spacing: 15) {
                            HStack {
                                Text("版本")
                                    .font(.headline)
                                Spacer()
                                Text("1.0.0")
                                    .foregroundColor(.secondary)
                            }
                            
                            Divider()
                            
                            // yt-dlp 路徑信息
                            VStack(alignment: .leading, spacing: 8) {
                                Text("yt-dlp 配置")
                                    .font(.headline)
                                
                                HStack {
                                    Text("路徑:")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(getYtDlpPath())
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                        .textSelection(.enabled)
                                    Spacer()
                                }
                                
                                HStack {
                                    Text("狀態:")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    if FileManager.default.fileExists(atPath: getYtDlpPath()) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                            Text("已安裝")
                                                .font(.caption)
                                                .foregroundColor(.green)
                                        }
                                    } else {
                                        HStack(spacing: 4) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                            Text("未找到")
                                                .font(.caption)
                                                .foregroundColor(.red)
                                        }
                                    }
                                    Spacer()
                                }
                            }
                            .padding(10)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            
                            Divider()
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Musicget - YouTube 音樂/視頻下載器")
                                    .font(.headline)
                                
                                Text("⚠️ 本應用程序僅供個人學習和研究使用。用戶需遵守 YouTube 服務條款和當地法律法規。")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            
                            Divider()
                            
                            HStack(spacing: 15) {
                                Button("查看免責聲明") {
                                    if let url = Bundle.main.url(forResource: "DISCLAIMER", withExtension: "md") {
                                        NSWorkspace.shared.open(url)
                                    }
                                }
                                .buttonStyle(.link)
                                
                                Button("查看 LICENSE") {
                                    if let url = Bundle.main.url(forResource: "LICENSE", withExtension: nil) {
                                        NSWorkspace.shared.open(url)
                                    }
                                }
                                .buttonStyle(.link)
                                
                                Button("查看 yt-dlp 文檔") {
                                    if let url = URL(string: "https://github.com/yt-dlp/yt-dlp") {
                                        NSWorkspace.shared.open(url)
                                    }
                                }
                                .buttonStyle(.link)
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .frame(width: 600, height: 700)
    }
    
    private func selectDownloadFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "選擇"
        panel.message = "請選擇下載文件夾"
        
        // 使用 begin 方法而不是 runModal，避免阻塞主線程
        panel.begin { response in
            if response == .OK, let url = panel.url {
                self.settings.downloadPath = url.path
            }
        }
    }
    
    private func getYtDlpPath() -> String {
        let systemPaths = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/opt/local/bin/yt-dlp"
        ]
        
        for path in systemPaths {
            if FileManager.default.fileExists(atPath: path) {
                return path
            }
        }
        
        if let path = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
            return path
        }
        
        return "未找到"
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
            
            VStack(spacing: 15) {
                content
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
        }
    }
}

#Preview {
    SettingsView()
}
