//
//  DependencyCheckView.swift
//  Musicget
//
//  Created on 2025/12/11.
//

import SwiftUI

struct DependencyCheckView: View {
    @Binding var isPresented: Bool
    @State private var ytDlpInstalled = false
    @State private var ffmpegInstalled = false
    @State private var isChecking = true
    
    var body: some View {
        VStack(spacing: 20) {
            // 標題
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.largeTitle)
                    .foregroundColor(.orange)
                
                Text("安裝依賴檢查")
                    .font(.title)
                    .fontWeight(.bold)
            }
            .padding(.top)
            
            Divider()
            
            if isChecking {
                ProgressView("檢查中...")
                    .padding()
            } else {
                // 依賴狀態
                VStack(alignment: .leading, spacing: 15) {
                    DependencyRow(
                        name: "yt-dlp",
                        isInstalled: ytDlpInstalled,
                        description: "YouTube 視頻下載工具（必需）",
                        installCommand: "brew install yt-dlp",
                        downloadURL: "https://github.com/yt-dlp/yt-dlp"
                    )
                    
                    Divider()
                    
                    DependencyRow(
                        name: "FFmpeg",
                        isInstalled: ffmpegInstalled,
                        description: "音視頻處理工具（必需）",
                        installCommand: "brew install ffmpeg",
                        downloadURL: "https://ffmpeg.org/download.html"
                    )
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                
                // 安裝說明
                if !ytDlpInstalled || !ffmpegInstalled {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("安裝步驟：")
                            .font(.headline)
                        
                        Text("方法 1: 使用 Homebrew（推薦）")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.top, 5)
                        
                        Text("1. 安裝 Homebrew（如果尚未安裝）")
                            .font(.caption)
                        
                        Button(action: {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString("/bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"", forType: .string)
                        }) {
                            HStack {
                                Text("/bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"")
                                    .font(.system(.caption, design: .monospaced))
                                    .padding(8)
                                    .background(Color.black.opacity(0.05))
                                    .cornerRadius(5)
                                
                                Image(systemName: "doc.on.doc")
                                    .foregroundColor(.blue)
                            }
                        }
                        .buttonStyle(.plain)
                        .help("點擊複製命令")
                        
                        Text("2. 在終端機中執行以下命令安裝依賴")
                            .font(.caption)
                            .padding(.top, 5)
                        
                        if !ytDlpInstalled {
                            Button(action: {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString("brew install yt-dlp", forType: .string)
                            }) {
                                HStack {
                                    Text("brew install yt-dlp")
                                        .font(.system(.caption, design: .monospaced))
                                        .padding(8)
                                        .background(Color.black.opacity(0.05))
                                        .cornerRadius(5)
                                    
                                    Image(systemName: "doc.on.doc")
                                        .foregroundColor(.blue)
                                }
                            }
                            .buttonStyle(.plain)
                            .help("點擊複製命令")
                        }
                        
                        if !ffmpegInstalled {
                            Button(action: {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString("brew install ffmpeg", forType: .string)
                            }) {
                                HStack {
                                    Text("brew install ffmpeg")
                                        .font(.system(.caption, design: .monospaced))
                                        .padding(8)
                                        .background(Color.black.opacity(0.05))
                                        .cornerRadius(5)
                                    
                                    Image(systemName: "doc.on.doc")
                                        .foregroundColor(.blue)
                                }
                            }
                            .buttonStyle(.plain)
                            .help("點擊複製命令")
                        }
                        
                        Divider()
                            .padding(.vertical, 5)
                        
                        Text("方法 2: 直接下載（不使用 Homebrew）")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        HStack(spacing: 15) {
                            if !ytDlpInstalled {
                                Button(action: {
                                    if let url = URL(string: "https://github.com/yt-dlp/yt-dlp/releases") {
                                        NSWorkspace.shared.open(url)
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.down.circle.fill")
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("下載 yt-dlp")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                            Text("github.com/yt-dlp")
                                                .font(.system(size: 9))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(8)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            
                            if !ffmpegInstalled {
                                Button(action: {
                                    if let url = URL(string: "https://ffmpeg.org/download.html") {
                                        NSWorkspace.shared.open(url)
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.down.circle.fill")
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("下載 FFmpeg")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                            Text("ffmpeg.org")
                                                .font(.system(size: 9))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(8)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.05))
                    .cornerRadius(10)
                }
            }
            
            Spacer()
            
            // 按鈕
            HStack {
                if !isChecking {
                    Button("重新檢查") {
                        checkDependencies()
                    }
                    .keyboardShortcut("r", modifiers: .command)
                }
                
                Spacer()
                
                if ytDlpInstalled && ffmpegInstalled {
                    Button("開始使用") {
                        isPresented = false
                    }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("稍後提醒") {
                        isPresented = false
                    }
                    .keyboardShortcut(.cancelAction)
                }
            }
            .padding()
        }
        .frame(width: 600, height: 500)
        .onAppear {
            checkDependencies()
        }
    }
    
    private func checkDependencies() {
        isChecking = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            // 檢查 yt-dlp
            let ytDlpPaths = [
                "/opt/homebrew/bin/yt-dlp",
                "/usr/local/bin/yt-dlp",
                Bundle.main.resourcePath.map { "\($0)/yt-dlp" } ?? ""
            ]
            let ytDlpExists = ytDlpPaths.contains { FileManager.default.fileExists(atPath: $0) }
            
            // 檢查 ffmpeg
            let ffmpegPaths = [
                "/opt/homebrew/bin/ffmpeg",
                "/usr/local/bin/ffmpeg",
                Bundle.main.resourcePath.map { "\($0)/ffmpeg" } ?? ""
            ]
            let ffmpegExists = ffmpegPaths.contains { FileManager.default.fileExists(atPath: $0) }
            
            DispatchQueue.main.async {
                self.ytDlpInstalled = ytDlpExists
                self.ffmpegInstalled = ffmpegExists
                self.isChecking = false
            }
        }
    }
}

struct DependencyRow: View {
    let name: String
    let isInstalled: Bool
    let description: String
    let installCommand: String
    let downloadURL: String
    
    var body: some View {
        HStack {
            // 狀態圖標
            Image(systemName: isInstalled ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.title2)
                .foregroundColor(isInstalled ? .green : .red)
            
            // 名稱和描述
            VStack(alignment: .leading, spacing: 5) {
                Text(name)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !isInstalled {
                    HStack(spacing: 10) {
                        Button(action: {
                            if let url = URL(string: downloadURL) {
                                NSWorkspace.shared.open(url)
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.down.circle.fill")
                                    .font(.caption)
                                Text("下載安裝")
                            }
                        }
                        .font(.caption)
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        
                        Button(action: {
                            if let url = URL(string: downloadURL) {
                                NSWorkspace.shared.open(url)
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "book.circle")
                                    .font(.caption)
                                Text("查看指南")
                            }
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)
                    }
                }
            }
            
            Spacer()
            
            // 狀態文字
            Text(isInstalled ? "已安裝" : "未安裝")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(isInstalled ? Color.green : Color.red)
                .cornerRadius(12)
        }
    }
}
