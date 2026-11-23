//
//  DownloadManager.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation
import Combine
import SwiftUI
import UserNotifications

class DownloadManager: ObservableObject {
    static let shared = DownloadManager()
    
    @Published var downloadQueue: [DownloadItem] = []
    @Published var completedDownloads: [DownloadItem] = [] {
        didSet {
            saveCompletedDownloads()
        }
    }
    
    private var activeDownloads: Set<UUID> = []
    private var activeProcesses: [UUID: Process] = [:]
    private var cancellables = Set<AnyCancellable>()
    private let settings = AppSettings.shared
    
    private let youtubeService = YouTubeService.shared
    private let downloadService = DownloadService.shared
    
    private let completedDownloadsKey = "completedDownloads"
    
    private init() {
        loadCompletedDownloads()
    }
    
    func addDownload(url: String, quality: QualityOption, mediaType: MediaType) {
        guard youtubeService.validateURL(url) else {
            // 顯示錯誤：無效的 URL
            return
        }
        
        let item = DownloadItem(url: url, quality: quality, mediaType: mediaType)
        downloadQueue.append(item)
        
        // 獲取視頻信息
        fetchVideoInfo(for: item)
        
        // 嘗試開始下載
        processQueue()
    }
    
    func addBatchDownloads(urls: [String], quality: QualityOption, mediaType: MediaType) {
        for url in urls {
            if youtubeService.validateURL(url) {
                addDownload(url: url, quality: quality, mediaType: mediaType)
            }
        }
    }
    
    private func fetchVideoInfo(for item: DownloadItem) {
        print("🔍 開始獲取視頻信息 for item: \(item.url)")
        item.status = .fetchingInfo
        
        youtubeService.fetchVideoInfo(url: item.url) { [weak self, weak item] result in
            print("📥 收到 fetchVideoInfo 回調")
            guard let self = self, let item = item else {
                print("⚠️ self 或 item 已釋放")
                return
            }
            
            switch result {
            case .success(let info):
                print("✅ 成功獲取視頻信息: \(info.title)")
                DispatchQueue.main.async {
                    item.title = info.title
                    item.author = info.uploader
                    item.duration = info.durationFormatted
                    item.thumbnail = info.thumbnail
                    item.status = .waiting
                    self.processQueue()
                }
                
            case .failure(let error):
                print("❌ 獲取視頻信息失敗: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    item.status = .failed(error: error.localizedDescription)
                }
            }
        }
    }
    
    private func processQueue() {
        // 檢查是否可以開始新下載
        guard activeDownloads.count < settings.maxConcurrentDownloads else { return }
        
        // 找到等待中的下載
        if let item = downloadQueue.first(where: {
            if case .waiting = $0.status { return true }
            return false
        }) {
            startDownload(item)
        }
    }
    
    private func startDownload(_ item: DownloadItem) {
        activeDownloads.insert(item.id)
        
        let outputDir = settings.downloadURL.path
        let sanitizedTitle = sanitizeFilename(item.title)
        
        // 根據媒體類型和品質生成唯一的文件名
        let qualityLabel = item.quality.label.replacingOccurrences(of: " ", with: "_")
        let mediaTypeSuffix = item.mediaType == .audio ? "audio" : "video"
        let uniqueFileName = "\(sanitizedTitle)_[\(mediaTypeSuffix)_\(qualityLabel)]"
        
        // yt-dlp 會自動添加擴展名，使用 %(ext)s 佔位符
        let outputPath = "\(outputDir)/\(uniqueFileName).%(ext)s"
        
        let process = downloadService.startDownload(
            item: item,
            outputPath: outputPath,
            progressHandler: { [weak item] progress, speed, eta in
                item?.status = .downloading(progress: progress, speed: speed, eta: eta)
            },
            completionHandler: { [weak self, weak item] result in
                guard let self = self, let item = item else { return }
                
                self.activeDownloads.remove(item.id)
                self.activeProcesses.removeValue(forKey: item.id)
                item.processID = nil

                // 使用者已取消：不要用「失敗」覆蓋「已取消」狀態
                if case .cancelled = item.status {
                    self.processQueue()
                    return
                }

                switch result {
                case .success(let fileURL):
                    // 檢查文件大小
                    if let fileSize = self.getFileSize(url: fileURL), fileSize == 0 {
                        // 文件大小為 0，自動刪除
                        print("⚠️ 文件大小為 0，自動刪除: \(fileURL.lastPathComponent)")
                        try? FileManager.default.removeItem(at: fileURL)
                        item.status = .failed(error: "下載失敗：文件大小為 0（已自動刪除）")
                        
                        // 處理下一個
                        self.processQueue()
                        return
                    }
                    
                    item.status = .completed(path: fileURL)
                    item.outputPath = fileURL
                    
                    // 計算文件大小
                    item.fileSize = self.formatFileSize(url: fileURL)
                    
                    // 移到完成列表
                    if let index = self.downloadQueue.firstIndex(where: { $0.id == item.id }) {
                        self.downloadQueue.remove(at: index)
                        self.completedDownloads.insert(item, at: 0)
                    }
                    
                    // 發送通知
                    if self.settings.notifyOnComplete {
                        self.sendNotification(for: item)
                    }
                    
                    // 自動打開文件
                    if self.settings.autoOpenFile {
                        NSWorkspace.shared.open(fileURL)
                    }
                    
                case .failure(let error):
                    item.status = .failed(error: error.localizedDescription)
                }
                
                // 處理下一個
                self.processQueue()
            }
        )
        
        // 只有成功啟動的進程才記錄 PID（未啟動時 processIdentifier 為 0，kill(0) 會打到整個進程組）
        if process.isRunning, process.processIdentifier > 0 {
            activeProcesses[item.id] = process
            item.processID = process.processIdentifier
        }
    }
    
    func pauseDownload(_ item: DownloadItem) {
        guard let pid = item.processID else { return }
        
        if case .downloading(let progress, _, _) = item.status {
            downloadService.pauseDownload(processID: pid)
            item.status = .paused(progress: progress)
        }
    }
    
    func resumeDownload(_ item: DownloadItem) {
        guard let pid = item.processID else { return }
        
        if case .paused = item.status {
            downloadService.resumeDownload(processID: pid)
            item.status = .downloading(progress: 0, speed: "恢復中...", eta: "計算中...")
        }
    }
    
    func cancelDownload(_ item: DownloadItem) {
        if let pid = item.processID {
            downloadService.cancelDownload(processID: pid)
        }
        
        item.status = .cancelled
        activeDownloads.remove(item.id)
        activeProcesses.removeValue(forKey: item.id)
        
        processQueue()
    }
    
    func retryDownload(_ item: DownloadItem) {
        item.status = .waiting
        processQueue()
    }
    
    func removeDownload(_ item: DownloadItem) {
        // 如果正在下載，先取消
        if activeDownloads.contains(item.id) {
            cancelDownload(item)
        }
        
        // 刪除實際文件
        if case .completed(let fileURL) = item.status {
            do {
                try FileManager.default.removeItem(at: fileURL)
                print("✅ 已刪除文件: \(fileURL.lastPathComponent)")
            } catch {
                print("❌ 刪除文件失敗: \(error.localizedDescription)")
                // 即使刪除文件失敗，仍然移除記錄
            }
        } else if let outputPath = item.outputPath {
            // 如果有 outputPath，也嘗試刪除
            do {
                try FileManager.default.removeItem(at: outputPath)
                print("✅ 已刪除文件: \(outputPath.lastPathComponent)")
            } catch {
                print("❌ 刪除文件失敗: \(error.localizedDescription)")
            }
        }
        
        // 從隊列中移除
        downloadQueue.removeAll { $0.id == item.id }
        completedDownloads.removeAll { $0.id == item.id }
    }
    
    func clearCompleted() {
        completedDownloads.removeAll()
    }
    
    func openFile(_ item: DownloadItem) {
        guard case .completed(let path) = item.status else { return }
        NSWorkspace.shared.open(path)
    }
    
    func revealInFinder(_ item: DownloadItem) {
        guard case .completed(let path) = item.status else { return }
        NSWorkspace.shared.selectFile(path.path, inFileViewerRootedAtPath: "")
    }
    
    private func sanitizeFilename(_ filename: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return filename.components(separatedBy: invalidCharacters).joined(separator: "_")
    }
    
    private func formatFileSize(url: URL) -> String {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64 {
                return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
            }
        } catch {
            print("❌ 獲取文件大小失敗: \(error.localizedDescription)")
        }
        return "未知"
    }
    
    private func getFileSize(url: URL) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64
        } catch {
            print("❌ 獲取文件大小失敗: \(error.localizedDescription)")
            return nil
        }
    }
    
    private func sendNotification(for item: DownloadItem) {
        let content = UNMutableNotificationContent()
        content.title = "下載完成"
        content.body = item.title
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: item.id.uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("發送通知失敗: \(error)")
            }
        }
    }
    
    // MARK: - 持久化
    
    private func saveCompletedDownloads() {
        do {
            let encoder = JSONEncoder()
            let snapshots = completedDownloads.map { $0.toSnapshot() }
            let data = try encoder.encode(snapshots)
            UserDefaults.standard.set(data, forKey: completedDownloadsKey)
            print("✅ 已保存 \(completedDownloads.count) 個下載記錄")
        } catch {
            print("❌ 保存下載記錄失敗: \(error)")
        }
    }
    
    private func loadCompletedDownloads() {
        guard let data = UserDefaults.standard.data(forKey: completedDownloadsKey) else {
            print("📝 無先前的下載記錄")
            return
        }
        
        do {
            let decoder = JSONDecoder()
            let snapshots = try decoder.decode([DownloadItem.Snapshot].self, from: data)
            completedDownloads = snapshots.map { DownloadItem.fromSnapshot($0) }
            print("✅ 已載入 \(completedDownloads.count) 個下載記錄")
        } catch {
            print("❌ 載入下載記錄失敗: \(error)")
        }
    }
}
