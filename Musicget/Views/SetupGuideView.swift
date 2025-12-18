//
//  SetupGuideView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct SetupGuideView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isInstalling = false
    @State private var installStatus = ""
    @State private var ytDlpExists = false
    
    var body: some View {
        VStack(spacing: 20) {
            // 圖標
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            // 標題
            Text("需要安裝 yt-dlp")
                .font(.title)
                .fontWeight(.bold)
            
            // 說明
            Text("Musicget 需要 yt-dlp 來下載 YouTube 內容。這是一個免費的開源工具。")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            Divider()
                .padding(.vertical)
            
            // 安裝步驟
            VStack(alignment: .leading, spacing: 15) {
                Text("安裝步驟：")
                    .font(.headline)
                
                StepView(
                    number: 1,
                    title: "打開終端機",
                    description: "在 Spotlight (⌘Space) 中搜索「終端機」"
                )
                
                StepView(
                    number: 2,
                    title: "複製並執行以下命令",
                    description: "",
                    command: "brew install yt-dlp"
                )
                
                StepView(
                    number: 3,
                    title: "重新啟動 Musicget",
                    description: "安裝完成後重新打開應用程序"
                )
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            if !installStatus.isEmpty {
                Text(installStatus)
                    .font(.caption)
                    .foregroundColor(ytDlpExists ? .green : .orange)
                    .padding()
            }
            
            Spacer()
            
            // 按鈕組
            HStack(spacing: 15) {
                Button("重新檢查") {
                    checkYtDlp()
                }
                .buttonStyle(.bordered)
                
                Button("複製安裝命令") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString("brew install yt-dlp", forType: .string)
                    installStatus = "✓ 已複製到剪貼板"
                }
                .buttonStyle(.borderedProminent)
                
                if ytDlpExists {
                    Button("完成") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(30)
        .frame(width: 600, height: 650)
        .onAppear {
            checkYtDlp()
        }
    }
    
    private func checkYtDlp() {
        let paths = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/opt/local/bin/yt-dlp"
        ]
        
        ytDlpExists = paths.contains { FileManager.default.fileExists(atPath: $0) }
        
        if ytDlpExists {
            installStatus = "✓ yt-dlp 已安裝！點擊「完成」繼續"
        } else {
            installStatus = "⚠️ 未檢測到 yt-dlp，請按照上述步驟安裝"
        }
    }
}

struct StepView: View {
    let number: Int
    let title: String
    let description: String
    var command: String? = nil
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // 步驟編號
            ZStack {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 30, height: 30)
                Text("\(number)")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            // 內容
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.headline)
                
                if !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let command = command {
                    HStack {
                        Text(command)
                            .font(.system(.body, design: .monospaced))
                            .padding(8)
                            .background(Color.black.opacity(0.8))
                            .foregroundColor(.green)
                            .cornerRadius(5)
                            .textSelection(.enabled)
                        
                        Button(action: {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(command, forType: .string)
                        }) {
                            Image(systemName: "doc.on.doc")
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
    }
}

#Preview {
    SetupGuideView()
}
