//
//  DownloadItemRow.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct DownloadItemRow: View {
    @ObservedObject var item: DownloadItem
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 標題和類型圖標
            HStack(spacing: 10) {
                Image(systemName: item.mediaType == .audio ? "music.note" : "film")
                    .font(.title3)
                    .foregroundColor(item.mediaType == .audio ? .blue : .purple)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.headline)
                        .lineLimit(1)
                    
                    if let author = item.author {
                        Text(author)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if let duration = item.duration {
                    Text(duration)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(4)
                }
            }
            
            // 狀態和進度
            statusView
            
            // 操作按鈕
            actionButtons
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(10)
    }
    
    @ViewBuilder
    private var statusView: some View {
        switch item.status {
        case .waiting:
            HStack {
                ProgressView()
                    .scaleEffect(0.8)
                Text("等待中...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
        case .fetchingInfo:
            HStack {
                ProgressView()
                    .scaleEffect(0.8)
                Text("正在獲取視頻信息...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
        case .downloading(let progress, let speed, let eta):
            VStack(alignment: .leading, spacing: 5) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                
                HStack {
                    Text("\(Int(progress * 100))%")
                        .font(.caption)
                        .fontWeight(.medium)
                    Text("•")
                        .foregroundColor(.secondary)
                    Text(speed)
                        .font(.caption)
                    Text("•")
                        .foregroundColor(.secondary)
                    Text("剩餘 \(eta)")
                        .font(.caption)
                    Spacer()
                }
                .foregroundColor(.secondary)
            }
            
        case .paused(let progress):
            VStack(alignment: .leading, spacing: 5) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(.orange)
                
                HStack {
                    Image(systemName: "pause.circle.fill")
                        .foregroundColor(.orange)
                    Text("已暫停 - \(Int(progress * 100))%")
                        .font(.caption)
                }
            }
            
        case .completed:
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("下載完成")
                    .font(.caption)
                    .foregroundColor(.green)
                
                if let fileSize = item.fileSize {
                    Text("•")
                        .foregroundColor(.secondary)
                    Text(fileSize)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
        case .failed(let error):
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                VStack(alignment: .leading, spacing: 4) {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .textSelection(.enabled)
                        .lineLimit(nil)
                    Text("點擊文本可複製錯誤信息")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
        case .cancelled:
            HStack {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
                Text("已取消")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 8) {
            switch item.status {
            case .downloading:
                Button(action: { downloadManager.pauseDownload(item) }) {
                    Label("暫停", systemImage: "pause.circle")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
                Button(action: { downloadManager.cancelDownload(item) }) {
                    Label("取消", systemImage: "xmark.circle")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
            case .paused:
                Button(action: { downloadManager.resumeDownload(item) }) {
                    Label("繼續", systemImage: "play.circle")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
                Button(action: { downloadManager.cancelDownload(item) }) {
                    Label("取消", systemImage: "xmark.circle")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
            case .completed:
                Button(action: {
                    playerViewModel.playItem(item)
                    showPlayer = true
                }) {
                    Label("播放", systemImage: "play.circle")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                
                Button(action: { downloadManager.openFile(item) }) {
                    Label("打開", systemImage: "doc")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
                Button(action: { downloadManager.revealInFinder(item) }) {
                    Label("顯示", systemImage: "folder")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
            case .failed:
                Button(action: { downloadManager.retryDownload(item) }) {
                    Label("重試", systemImage: "arrow.clockwise")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                
                Button(action: { 
                    if case .failed(let error) = item.status {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(error, forType: .string)
                    }
                }) {
                    Label("複製錯誤", systemImage: "doc.on.doc")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
                Button(action: { downloadManager.removeDownload(item) }) {
                    Label("移除", systemImage: "trash")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                
            default:
                Button(action: { downloadManager.cancelDownload(item) }) {
                    Label("取消", systemImage: "xmark.circle")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }
            
            Spacer()
        }
    }
}
