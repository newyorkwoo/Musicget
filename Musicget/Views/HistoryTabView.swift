//
//  HistoryTabView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct HistoryTabView: View {
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    @State private var searchText = ""
    @State private var filterType: MediaType? = nil
    @State private var showClearAllConfirmation = false
    
    var filteredDownloads: [DownloadItem] {
        var items = downloadManager.completedDownloads
        
        // 搜索過濾
        if !searchText.isEmpty {
            items = items.filter { item in
                item.title.localizedCaseInsensitiveContains(searchText) ||
                (item.author?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // 類型過濾
        if let type = filterType {
            items = items.filter { $0.mediaType == type }
        }
        
        return items
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索和過濾欄
            HStack(spacing: 15) {
                // 搜索框
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("搜索標題或作者...", text: $searchText)
                        .textFieldStyle(.plain)
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                        .buttonStyle(.borderless)
                    }
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                
                // 過濾按鈕
                Menu {
                    Button("全部") { filterType = nil }
                    Button("僅音頻") { filterType = .audio }
                    Button("視頻") { filterType = .video }
                } label: {
                    HStack {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                        Text(filterType == nil ? "全部" : (filterType == .audio ? "音頻" : "視頻"))
                    }
                }
                .frame(width: 100)
                
                // 清除按鈕
                if !downloadManager.completedDownloads.isEmpty {
                    Button("清除歷史") {
                        showClearAllConfirmation = true
                    }
                    .buttonStyle(.borderless)
                }
            }
            .padding()
            .confirmationDialog(
                "確定要清除所有歷史記錄嗎？",
                isPresented: $showClearAllConfirmation,
                titleVisibility: .visible
            ) {
                Button("僅清除記錄", role: .none) {
                    downloadManager.clearCompleted()
                }
                Button("刪除所有文件和記錄", role: .destructive) {
                    clearAllWithFiles()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("你可以選擇只清除記錄（保留文件）或刪除所有文件和記錄。")
            }
            
            Divider()
            
            // 歷史列表
            if filteredDownloads.isEmpty {
                VStack(spacing: 15) {
                    Image(systemName: searchText.isEmpty ? "clock" : "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text(searchText.isEmpty ? "暫無下載歷史" : "未找到匹配項")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    if searchText.isEmpty {
                        Text("完成的下載會顯示在這裡")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredDownloads) { item in
                            CompletedItemRow(
                                item: item,
                                downloadManager: downloadManager,
                                playerViewModel: playerViewModel,
                                showPlayer: $showPlayer
                            )
                        }
                    }
                    .padding()
                }
            }
        }
    }
    
    private func clearAllWithFiles() {
        let items = downloadManager.completedDownloads
        for item in items {
            downloadManager.removeDownload(item)
        }
    }
}

struct CompletedItemRow: View {
    @ObservedObject var item: DownloadItem
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        HStack(spacing: 15) {
            // 類型圖標
            Image(systemName: item.mediaType == .audio ? "music.note.circle.fill" : "film.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(item.mediaType == .audio ? .blue : .purple)
            
            // 信息
            VStack(alignment: .leading, spacing: 5) {
                Text(item.title)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    if let author = item.author {
                        Text(author)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let duration = item.duration {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(duration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    Text(formatDate(item.addedDate))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // 顯示品質和文件大小
                HStack(spacing: 6) {
                    // 品質信息
                    Image(systemName: item.mediaType == .audio ? "waveform" : "video.fill")
                        .font(.caption2)
                        .foregroundColor(item.mediaType == .audio ? .blue : .purple)
                    
                    Text(item.mediaType == .audio ? "音質：" : "畫質：")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(item.quality.label)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(item.mediaType == .audio ? .blue : .purple)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            (item.mediaType == .audio ? Color.blue : Color.purple).opacity(0.1)
                        )
                        .cornerRadius(4)
                    
                    // 文件大小
                    if let fileSize = item.fileSize {
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Text(fileSize)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // 操作按鈕
            HStack(spacing: 8) {
                Button(action: {
                    playerViewModel.playItem(item)
                    showPlayer = true
                }) {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .buttonStyle(.borderless)
                
                Button(action: { downloadManager.openFile(item) }) {
                    Image(systemName: "doc.circle")
                        .font(.title2)
                        .foregroundColor(.green)
                }
                .buttonStyle(.borderless)
                
                Button(action: { downloadManager.revealInFinder(item) }) {
                    Image(systemName: "folder.circle")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                .buttonStyle(.borderless)
                
                Menu {
                    Button(role: .destructive, action: {
                        showDeleteConfirmation = true
                    }) {
                        Label("刪除文件和記錄", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
        .confirmationDialog(
            "確定要刪除這個文件嗎？",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("刪除", role: .destructive) {
                downloadManager.removeDownload(item)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("文件 \"\(item.title)\" 將被永久刪除，此操作無法撤銷。")
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let now = Date()
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day, .hour, .minute], from: date, to: now)
        
        if let days = components.day, days > 0 {
            if days == 1 {
                return "昨天"
            } else if days < 7 {
                return "\(days) 天前"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd"
                return formatter.string(from: date)
            }
        } else if let hours = components.hour, hours > 0 {
            return "\(hours) 小時前"
        } else if let minutes = components.minute, minutes > 0 {
            return "\(minutes) 分鐘前"
        } else {
            return "剛剛"
        }
    }
}
