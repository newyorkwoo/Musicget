//
//  DownloadTabView.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI

struct DownloadTabView: View {
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    @State private var urlInput = ""
    @State private var bulkInput = ""
    @State private var showBulkInput = false
    @State private var selectedMediaType: MediaType = .video
    @State private var selectedQuality: QualityOption = QualityOption.videoQualities[2] // 1080p
    @State private var availableQualities: [QualityOption] = QualityOption.videoQualities
    @State private var isDetectingQuality = false
    @State private var detectedVideoInfo: VideoInfo?
    
    var body: some View {
        VStack(spacing: 0) {
            // URL 輸入區
            URLInputSection(
                urlInput: $urlInput,
                bulkInput: $bulkInput,
                showBulkInput: $showBulkInput,
                selectedMediaType: $selectedMediaType,
                selectedQuality: $selectedQuality,
                availableQualities: $availableQualities,
                isDetectingQuality: $isDetectingQuality,
                detectedVideoInfo: $detectedVideoInfo,
                onDownload: handleDownload,
                onURLChanged: handleURLChanged
            )
            
            Divider()
            
            // 下載隊列
            DownloadQueueSection(
                downloadManager: downloadManager,
                playerViewModel: playerViewModel,
                showPlayer: $showPlayer
            )
        }
    }
    
    private func handleDownload() {
        if showBulkInput {
            // 批量下載
            let urls = bulkInput
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            
            downloadManager.addBatchDownloads(urls: urls, quality: selectedQuality, mediaType: selectedMediaType)
            bulkInput = ""
        } else {
            // 單個下載
            let trimmedURL = urlInput.trimmingCharacters(in: .whitespaces)
            guard !trimmedURL.isEmpty else { return }
            
            downloadManager.addDownload(url: trimmedURL, quality: selectedQuality, mediaType: selectedMediaType)
            urlInput = ""
            detectedVideoInfo = nil
            availableQualities = selectedMediaType == .audio ? QualityOption.audioQualities : QualityOption.videoQualities
        }
    }
    
    private func handleURLChanged() {
        let trimmedURL = urlInput.trimmingCharacters(in: .whitespaces)
        
        // 重置狀態
        detectedVideoInfo = nil
        
        guard !trimmedURL.isEmpty else {
            availableQualities = selectedMediaType == .audio ? QualityOption.audioQualities : QualityOption.videoQualities
            return
        }
        
        // 驗證 URL 格式
        guard YouTubeService.shared.validateURL(trimmedURL) else {
            return
        }
        
        // 開始檢測品質
        isDetectingQuality = true
        
        YouTubeService.shared.fetchVideoInfo(url: trimmedURL) { [self] result in
            DispatchQueue.main.async {
                isDetectingQuality = false
                
                switch result {
                case .success(let videoInfo):
                    detectedVideoInfo = videoInfo
                    
                    // 更新可用品質列表
                    if selectedMediaType == .audio {
                        availableQualities = videoInfo.getAvailableAudioQualities()
                    } else {
                        availableQualities = videoInfo.getAvailableVideoQualities()
                    }
                    
                    // 如果當前選擇的品質不在可用列表中，選擇第一個
                    if !availableQualities.contains(where: { $0.formatCode == selectedQuality.formatCode }) {
                        if let firstQuality = availableQualities.first {
                            selectedQuality = firstQuality
                        }
                    }
                    
                case .failure(let error):
                    print("檢測品質失敗: \(error.localizedDescription)")
                    // 失敗時使用默認品質列表
                    availableQualities = selectedMediaType == .audio ? QualityOption.audioQualities : QualityOption.videoQualities
                }
            }
        }
    }
}

struct URLInputSection: View {
    @Binding var urlInput: String
    @Binding var bulkInput: String
    @Binding var showBulkInput: Bool
    @Binding var selectedMediaType: MediaType
    @Binding var selectedQuality: QualityOption
    @Binding var availableQualities: [QualityOption]
    @Binding var isDetectingQuality: Bool
    @Binding var detectedVideoInfo: VideoInfo?
    let onDownload: () -> Void
    let onURLChanged: () -> Void
    
    @State private var debounceTask: Task<Void, Never>?
    
    var body: some View {
        VStack(spacing: 15) {
            // 標題
            HStack {
                Text("輸入 YouTube URL")
                    .font(.headline)
                Spacer()
                Button(showBulkInput ? "單個輸入" : "批量輸入") {
                    showBulkInput.toggle()
                }
                .buttonStyle(.borderless)
            }
            
            // 輸入框
            if showBulkInput {
                TextEditor(text: $bulkInput)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 100)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(5)
            } else {
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "link")
                            .foregroundColor(.gray)
                        TextField("https://youtube.com/watch?v=...", text: $urlInput)
                            .textFieldStyle(.plain)
                            .onChange(of: urlInput) { oldValue, newValue in
                                // 取消之前的檢測任務
                                debounceTask?.cancel()
                                
                                // 創建新的延遲檢測任務
                                debounceTask = Task {
                                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 秒
                                    if !Task.isCancelled {
                                        onURLChanged()
                                    }
                                }
                            }
                        
                        if isDetectingQuality {
                            ProgressView()
                                .scaleEffect(0.7)
                        }
                        
                        if !urlInput.isEmpty {
                            Button(action: { 
                                urlInput = ""
                                detectedVideoInfo = nil
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(5)
                    
                    // 顯示檢測到的視頻信息
                    if let videoInfo = detectedVideoInfo {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(videoInfo.title)
                                    .font(.caption)
                                    .lineLimit(1)
                                if let uploader = videoInfo.uploader {
                                    Text(uploader)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                        }
                        .padding(8)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(5)
                    }
                }
            }
            
            // 選項
            HStack(spacing: 20) {
                // 媒體類型
                Picker("類型", selection: $selectedMediaType) {
                    Text("僅音頻").tag(MediaType.audio)
                    Text("視頻+音頻").tag(MediaType.video)
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
                .onChange(of: selectedMediaType) { oldValue, newValue in
                    // 切換類型時更新品質列表
                    if let videoInfo = detectedVideoInfo {
                        if newValue == .audio {
                            availableQualities = videoInfo.getAvailableAudioQualities()
                            selectedQuality = availableQualities.first ?? QualityOption.audioQualities[0]
                        } else {
                            availableQualities = videoInfo.getAvailableVideoQualities()
                            selectedQuality = availableQualities.first ?? QualityOption.videoQualities[2]
                        }
                    } else {
                        // 沒有檢測信息時使用默認品質
                        if newValue == .audio {
                            availableQualities = QualityOption.audioQualities
                            selectedQuality = QualityOption.audioQualities[0]
                        } else {
                            availableQualities = QualityOption.videoQualities
                            selectedQuality = QualityOption.videoQualities[2]
                        }
                    }
                }
                
                // 品質選擇
                if selectedMediaType == .audio {
                    Picker("音質", selection: $selectedQuality) {
                        ForEach(availableQualities) { quality in
                            Text(quality.label).tag(quality)
                        }
                    }
                    .frame(width: 150)
                    .disabled(isDetectingQuality)
                } else {
                    Picker("畫質", selection: $selectedQuality) {
                        ForEach(availableQualities) { quality in
                            Text(quality.label).tag(quality)
                        }
                    }
                    .frame(width: 150)
                    .disabled(isDetectingQuality)
                }
                
                Spacer()
            }
            
            // 下載按鈕
            Button(action: onDownload) {
                HStack {
                    Image(systemName: "arrow.down.circle.fill")
                    Text("開始下載")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .disabled(showBulkInput ? bulkInput.isEmpty : urlInput.isEmpty)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
    }
}

struct DownloadQueueSection: View {
    @ObservedObject var downloadManager: DownloadManager
    @ObservedObject var playerViewModel: PlayerViewModel
    @Binding var showPlayer: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("下載隊列")
                    .font(.headline)
                Text("(\(downloadManager.downloadQueue.count))")
                    .foregroundColor(.secondary)
                Spacer()
                if !downloadManager.downloadQueue.isEmpty {
                    Button("全部清除") {
                        downloadManager.downloadQueue.removeAll()
                    }
                    .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            if downloadManager.downloadQueue.isEmpty {
                VStack(spacing: 15) {
                    Image(systemName: "tray")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("暫無下載任務")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("在上方輸入 YouTube URL 開始下載")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(downloadManager.downloadQueue) { item in
                            DownloadItemRow(
                                item: item,
                                downloadManager: downloadManager,
                                playerViewModel: playerViewModel,
                                showPlayer: $showPlayer
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
        }
    }
}
