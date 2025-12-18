# Musicget - YouTube 音樂/視頻下載器

## 📋 專案規劃文檔

### 🎯 核心功能

#### 1. URL 輸入與解析
- 單個 URL 輸入框
- 批量 URL 輸入（多行文本框或文件導入）
- YouTube URL 驗證和自動識別
- 支持播放列表 URL 解析

#### 2. 品質選擇系統
**音頻格式：**
- 320kbps (MP3/AAC)
- 256kbps (AAC)
- 192kbps (MP3)
- 128kbps (MP3)

**視頻格式：**
- 2160p (4K)
- 1440p (2K)
- 1080p (Full HD)
- 720p (HD)
- 480p
- 360p

#### 3. 下載管理
- 並行下載支持（可配置同時下載數量）
- 暫停/繼續下載
- 取消下載
- 下載隊列管理
- 自動重試機制

#### 4. 進度監控
- 實時下載速度顯示
- 進度百分比
- 剩餘時間估算
- 文件大小信息

#### 5. 內建播放器
- 音頻播放控制
- 視頻播放控制
- 播放列表功能

---

## 🏗️ 技術架構

### 技術棧選擇

#### 後端下載引擎
**方案選擇：使用 `yt-dlp` (推薦)**
- `yt-dlp` 是最強大且持續維護的 YouTube 下載工具
- 支持最新的 YouTube API 變更
- 提供豐富的格式選擇
- 通過 Process 調用集成到 Swift 應用中

```swift
// 整合方式：將 yt-dlp 打包到 app bundle
// 通過 Process API 調用
```

#### 原生 API 使用
- **AVFoundation**: 音視頻播放
- **URLSession**: 輔助下載（如需要自定義下載）
- **Combine**: 響應式數據流處理
- **SwiftUI**: 現代化 UI 框架
- **CoreData**: 下載歷史和設置存儲

---

## 📐 應用架構設計

### MVVM 架構

```
Musicget/
├── App/
│   └── MusicgetApp.swift
│
├── Models/
│   ├── DownloadItem.swift          # 下載項目模型
│   ├── VideoInfo.swift             # 視頻信息模型
│   ├── QualityOption.swift         # 品質選項模型
│   └── DownloadStatus.swift        # 下載狀態枚舉
│
├── ViewModels/
│   ├── MainViewModel.swift         # 主視圖邏輯
│   ├── DownloadManager.swift       # 下載管理器
│   └── PlayerViewModel.swift       # 播放器邏輯
│
├── Views/
│   ├── MainView.swift              # 主界面
│   ├── URLInputView.swift          # URL 輸入區
│   ├── QualitySelectionView.swift  # 品質選擇
│   ├── DownloadListView.swift      # 下載列表
│   ├── DownloadItemRow.swift       # 單個下載項
│   ├── PlayerView.swift            # 播放器界面
│   └── SettingsView.swift          # 設置界面
│
├── Services/
│   ├── YouTubeService.swift        # YouTube API 封裝
│   ├── DownloadService.swift       # 下載服務
│   └── FileManager+Extension.swift # 文件管理
│
├── Utilities/
│   ├── Constants.swift             # 常量定義
│   ├── Extensions.swift            # 擴展方法
│   └── Helpers.swift               # 工具函數
│
└── Resources/
    ├── Assets.xcassets
    ├── yt-dlp (binary)             # 下載引擎
    └── Localizable.strings         # 多語言支持
```

---

## 🎨 UI 設計規劃

### 主界面佈局

```
┌─────────────────────────────────────────────────────────┐
│  🎵 Musicget                    [設置] [關於]            │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  【輸入 YouTube URL】                                     │
│  ┌───────────────────────────────────────────────────┐   │
│  │ https://youtube.com/watch?v=...                   │   │
│  └───────────────────────────────────────────────────┘   │
│  [批量導入]                                               │
│                                                           │
│  【品質選擇】                                             │
│  ○ 僅音頻  ● 視頻+音頻                                    │
│  音質: [320kbps ▼]    畫質: [1080p ▼]                    │
│                                                           │
│  [📥 開始下載]  [📋 查看隊列]                             │
│                                                           │
├─────────────────────────────────────────────────────────┤
│  【下載隊列】                    [全部暫停] [全部清除]     │
│  ┌───────────────────────────────────────────────────┐   │
│  │ 🎵 Song Title - Artist                            │   │
│  │ ████████████░░░░░░░░ 65% | 2.3MB/s | 00:15 剩餘   │   │
│  │ [⏸️ 暫停] [❌ 取消] [📂 打開]                        │   │
│  ├───────────────────────────────────────────────────┤   │
│  │ 🎬 Video Title                                    │   │
│  │ ████████████████████ 100% | 完成                  │   │
│  │ [▶️ 播放] [📂 打開位置]                             │   │
│  └───────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

---

## 💻 核心代碼結構

### 1. DownloadItem Model

```swift
import Foundation
import Combine

enum DownloadStatus {
    case waiting
    case downloading(progress: Double, speed: String)
    case paused
    case completed
    case failed(error: String)
    case cancelled
}

enum MediaType {
    case audio
    case video
}

struct QualityOption: Identifiable, Hashable {
    let id = UUID()
    let label: String
    let formatCode: String
    let type: MediaType
}

class DownloadItem: Identifiable, ObservableObject {
    let id = UUID()
    let url: String
    @Published var title: String
    @Published var thumbnail: String?
    @Published var status: DownloadStatus
    @Published var outputPath: URL?
    
    let quality: QualityOption
    let mediaType: MediaType
    var processID: Int32?
    
    init(url: String, quality: QualityOption, mediaType: MediaType) {
        self.url = url
        self.title = "正在獲取信息..."
        self.quality = quality
        self.mediaType = mediaType
        self.status = .waiting
    }
}
```

### 2. DownloadManager (核心下載邏輯)

```swift
import Foundation
import Combine

class DownloadManager: ObservableObject {
    @Published var downloadQueue: [DownloadItem] = []
    @Published var maxConcurrentDownloads = 3
    
    private var activeDownloads: Set<UUID> = []
    private var cancellables = Set<AnyCancellable>()
    
    // yt-dlp 路徑
    private let ytDlpPath: String
    
    init() {
        // 從 bundle 中獲取 yt-dlp
        if let path = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
            self.ytDlpPath = path
            // 設置執行權限
            try? FileManager.default.setAttributes(
                [.posixPermissions: 0o755],
                ofItemAtPath: path
            )
        } else {
            fatalError("yt-dlp not found in bundle")
        }
    }
    
    func addDownload(url: String, quality: QualityOption, mediaType: MediaType) {
        let item = DownloadItem(url: url, quality: quality, mediaType: mediaType)
        downloadQueue.append(item)
        
        // 獲取視頻信息
        fetchVideoInfo(for: item)
        
        // 嘗試開始下載
        processQueue()
    }
    
    private func fetchVideoInfo(for item: DownloadItem) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ytDlpPath)
        process.arguments = [
            "--dump-json",
            "--no-playlist",
            item.url
        ]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        
        do {
            try process.run()
            process.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                DispatchQueue.main.async {
                    item.title = json["title"] as? String ?? "未知標題"
                    item.thumbnail = json["thumbnail"] as? String
                }
            }
        } catch {
            print("獲取視頻信息失敗: \(error)")
        }
    }
    
    private func processQueue() {
        // 檢查是否可以開始新下載
        guard activeDownloads.count < maxConcurrentDownloads else { return }
        
        // 找到等待中的下載
        if let item = downloadQueue.first(where: { 
            if case .waiting = $0.status { return true }
            return false
        }) {
            startDownload(item)
        }
    }
    
    func startDownload(_ item: DownloadItem) {
        activeDownloads.insert(item.id)
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ytDlpPath)
        
        // 構建下載參數
        var arguments = [
            "--newline",
            "--no-playlist",
            "-o", "~/Downloads/Musicget/%(title)s.%(ext)s"
        ]
        
        // 根據類型添加格式參數
        if item.mediaType == .audio {
            arguments += [
                "-x",
                "--audio-format", "mp3",
                "--audio-quality", item.quality.formatCode
            ]
        } else {
            arguments += [
                "-f", "bestvideo[height<=\(item.quality.formatCode)]+bestaudio/best"
            ]
        }
        
        arguments.append(item.url)
        process.arguments = arguments
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        
        // 監聽輸出
        pipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if let output = String(data: data, encoding: .utf8) {
                self.parseProgress(output, for: item)
            }
        }
        
        process.terminationHandler = { process in
            DispatchQueue.main.async {
                self.activeDownloads.remove(item.id)
                
                if process.terminationStatus == 0 {
                    item.status = .completed
                } else {
                    item.status = .failed(error: "下載失敗")
                }
                
                // 處理下一個
                self.processQueue()
            }
        }
        
        do {
            try process.run()
            item.processID = process.processIdentifier
            item.status = .downloading(progress: 0, speed: "0 KB/s")
        } catch {
            item.status = .failed(error: error.localizedDescription)
            activeDownloads.remove(item.id)
            processQueue()
        }
    }
    
    private func parseProgress(_ output: String, for item: DownloadItem) {
        // 解析 yt-dlp 輸出
        // [download]  45.5% of 10.50MiB at 1.20MiB/s ETA 00:04
        
        let lines = output.components(separatedBy: "\n")
        for line in lines {
            if line.contains("[download]") && line.contains("%") {
                // 提取進度百分比
                if let percentRange = line.range(of: #"\d+\.\d+%"#, options: .regularExpression) {
                    let percentStr = String(line[percentRange]).replacingOccurrences(of: "%", with: "")
                    if let percent = Double(percentStr) {
                        // 提取速度
                        var speed = "計算中..."
                        if let speedRange = line.range(of: #"\d+\.\d+\w+/s"#, options: .regularExpression) {
                            speed = String(line[speedRange])
                        }
                        
                        DispatchQueue.main.async {
                            item.status = .downloading(progress: percent / 100.0, speed: speed)
                        }
                    }
                }
            }
        }
    }
    
    func pauseDownload(_ item: DownloadItem) {
        if let pid = item.processID {
            kill(pid, SIGSTOP)
            item.status = .paused
        }
    }
    
    func resumeDownload(_ item: DownloadItem) {
        if let pid = item.processID {
            kill(pid, SIGCONT)
            item.status = .downloading(progress: 0, speed: "恢復中...")
        }
    }
    
    func cancelDownload(_ item: DownloadItem) {
        if let pid = item.processID {
            kill(pid, SIGTERM)
        }
        item.status = .cancelled
        activeDownloads.remove(item.id)
        processQueue()
    }
}
```

### 3. MainView (SwiftUI 界面)

```swift
import SwiftUI

struct MainView: View {
    @StateObject private var downloadManager = DownloadManager()
    @State private var urlInput = ""
    @State private var selectedMediaType: MediaType = .video
    @State private var selectedQuality: QualityOption = .init(
        label: "1080p",
        formatCode: "1080",
        type: .video
    )
    
    let audioQualities = [
        QualityOption(label: "320 kbps", formatCode: "320", type: .audio),
        QualityOption(label: "256 kbps", formatCode: "256", type: .audio),
        QualityOption(label: "192 kbps", formatCode: "192", type: .audio),
        QualityOption(label: "128 kbps", formatCode: "128", type: .audio)
    ]
    
    let videoQualities = [
        QualityOption(label: "2160p (4K)", formatCode: "2160", type: .video),
        QualityOption(label: "1440p (2K)", formatCode: "1440", type: .video),
        QualityOption(label: "1080p", formatCode: "1080", type: .video),
        QualityOption(label: "720p", formatCode: "720", type: .video),
        QualityOption(label: "480p", formatCode: "480", type: .video)
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            // 標題欄
            HStack {
                Text("🎵 Musicget")
                    .font(.largeTitle)
                    .bold()
                Spacer()
                Button("設置") { }
                Button("關於") { }
            }
            .padding()
            
            // URL 輸入區
            URLInputView(urlInput: $urlInput)
            
            // 媒體類型選擇
            Picker("類型", selection: $selectedMediaType) {
                Text("僅音頻").tag(MediaType.audio)
                Text("視頻+音頻").tag(MediaType.video)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            // 品質選擇
            HStack {
                if selectedMediaType == .audio {
                    Picker("音質", selection: $selectedQuality) {
                        ForEach(audioQualities) { quality in
                            Text(quality.label).tag(quality)
                        }
                    }
                } else {
                    Picker("畫質", selection: $selectedQuality) {
                        ForEach(videoQualities) { quality in
                            Text(quality.label).tag(quality)
                        }
                    }
                }
            }
            .padding(.horizontal)
            
            // 開始下載按鈕
            Button(action: startDownload) {
                Label("開始下載", systemImage: "arrow.down.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            .disabled(urlInput.isEmpty)
            
            Divider()
            
            // 下載列表
            DownloadListView(downloadManager: downloadManager)
        }
        .frame(minWidth: 600, minHeight: 500)
    }
    
    private func startDownload() {
        guard !urlInput.isEmpty else { return }
        
        downloadManager.addDownload(
            url: urlInput,
            quality: selectedQuality,
            mediaType: selectedMediaType
        )
        
        urlInput = ""
    }
}
```

### 4. DownloadListView

```swift
import SwiftUI

struct DownloadListView: View {
    @ObservedObject var downloadManager: DownloadManager
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("下載隊列")
                    .font(.headline)
                Spacer()
                Button("全部清除") {
                    downloadManager.downloadQueue.removeAll()
                }
            }
            .padding(.horizontal)
            
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(downloadManager.downloadQueue) { item in
                        DownloadItemRow(item: item, downloadManager: downloadManager)
                    }
                }
                .padding()
            }
        }
    }
}

struct DownloadItemRow: View {
    @ObservedObject var item: DownloadItem
    @ObservedObject var downloadManager: DownloadManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: item.mediaType == .audio ? "music.note" : "film")
                Text(item.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
            }
            
            // 進度條
            switch item.status {
            case .downloading(let progress, let speed):
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: progress)
                    HStack {
                        Text("\(Int(progress * 100))%")
                        Text(speed)
                        Spacer()
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                
                HStack {
                    Button(action: { downloadManager.pauseDownload(item) }) {
                        Label("暫停", systemImage: "pause.circle")
                    }
                    Button(action: { downloadManager.cancelDownload(item) }) {
                        Label("取消", systemImage: "xmark.circle")
                    }
                }
                
            case .completed:
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("下載完成")
                    Spacer()
                    Button("播放") { }
                    Button("打開位置") { }
                }
                
            case .failed(let error):
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(error)
                    Spacer()
                    Button("重試") { }
                }
                
            case .paused:
                HStack {
                    Text("已暫停")
                    Spacer()
                    Button("繼續") { downloadManager.resumeDownload(item) }
                    Button("取消") { downloadManager.cancelDownload(item) }
                }
                
            case .waiting:
                HStack {
                    ProgressView()
                    Text("等待中...")
                }
                
            case .cancelled:
                Text("已取消")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}
```

---

## 📦 部署與打包

### yt-dlp 集成方案

1. **下載 yt-dlp**
```bash
# 下載最新版本
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o yt-dlp
chmod +x yt-dlp
```

2. **添加到 Xcode 項目**
- 將 `yt-dlp` 拖入項目
- 在 Build Phases → Copy Bundle Resources 中添加
- 確保設置執行權限

3. **代碼簽名注意事項**
```bash
# 對 yt-dlp 進行簽名
codesign --force --sign "Developer ID Application: Your Name" yt-dlp
```

---

## 🚀 開發階段規劃

### Phase 1: 基礎功能 (Week 1-2)
- [ ] 搭建 UI 框架
- [ ] 集成 yt-dlp
- [ ] 實現單個視頻下載
- [ ] 基本進度顯示

### Phase 2: 核心功能 (Week 3-4)
- [ ] 批量下載支持
- [ ] 品質選擇系統
- [ ] 暫停/繼續功能
- [ ] 下載隊列管理

### Phase 3: 增強功能 (Week 5-6)
- [ ] 內建播放器
- [ ] 下載歷史記錄
- [ ] 設置界面
- [ ] 錯誤處理優化

### Phase 4: 優化與發布 (Week 7-8)
- [ ] 性能優化
- [ ] UI/UX 優化
- [ ] 測試與 Bug 修復
- [ ] App Store 準備

---

## ⚠️ 法律與合規注意事項

### 免責聲明
```
本應用程序僅供個人學習和研究使用。
用戶需遵守 YouTube 服務條款和當地法律法規。
下載受版權保護的內容可能違反法律。
開發者不對用戶的使用行為承擔責任。
```

### 建議措施
1. 在應用啟動時顯示使用條款
2. 限制商業用途
3. 不提供版權內容的直接鏈接
4. 添加用戶使用協議

---

## 📊 性能優化建議

1. **並發下載優化**
   - 使用 DispatchQueue 管理下載任務
   - 限制同時下載數量（建議 2-3 個）

2. **內存管理**
   - 及時釋放已完成的下載對象
   - 使用 weak/unowned 避免循環引用

3. **磁盤空間檢查**
   - 下載前檢查可用空間
   - 提供空間不足警告

4. **網絡優化**
   - 支持斷點續傳（yt-dlp 內建支持）
   - 自動重試機制

---

## 🔮 未來擴展功能

1. **播放列表支持**
2. **頻道訂閱自動下載**
3. **字幕下載**
4. **格式轉換**
5. **雲端同步**
6. **瀏覽器擴展集成**
7. **快捷鍵支持**
8. **深色模式**

---

## 📞 用戶反饋機制

### 實現方案
```swift
// 反饋表單
struct FeedbackView: View {
    @State private var feedbackText = ""
    @State private var email = ""
    
    var body: some View {
        Form {
            TextField("Email (可選)", text: $email)
            TextEditor(text: $feedbackText)
                .frame(height: 150)
            Button("提交反饋") {
                submitFeedback()
            }
        }
    }
    
    func submitFeedback() {
        // 發送到後端 API 或郵件服務
    }
}
```

### 數據收集（需用戶同意）
- 崩潰報告
- 使用統計（匿名）
- 功能使用頻率

---

## 🛠️ 開發工具與依賴

### 必需工具
- Xcode 15+
- Swift 5.9+
- macOS 14+ (開發環境)

### 第三方依賴（可選）
```swift
// Package.swift
dependencies: [
    // JSON 解析（可選，原生 JSONSerialization 也可）
    .package(url: "https://github.com/apple/swift-algorithms", from: "1.0.0"),
]
```

### 推薦開發插件
- SwiftLint (代碼規範)
- SwiftFormat (代碼格式化)

---

## ✅ 測試策略

### 單元測試
```swift
class DownloadManagerTests: XCTestCase {
    func testURLValidation() { }
    func testQualitySelection() { }
    func testDownloadQueue() { }
}
```

### UI 測試
```swift
class MusicgetUITests: XCTestCase {
    func testDownloadWorkflow() {
        let app = XCUIApplication()
        app.launch()
        
        // 測試輸入 URL
        let urlField = app.textFields["URL Input"]
        urlField.tap()
        urlField.typeText("https://youtube.com/watch?v=test")
        
        // 測試開始下載
        app.buttons["開始下載"].tap()
    }
}
```

---

## 📝 配置文件示例

### Info.plist 必需權限
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
<key>NSDownloadsFolderUsageDescription</key>
<string>需要訪問下載文件夾以保存視頻和音樂</string>
```

---

這是一個完整的技術規劃文檔，接下來可以開始具體實現。建議從 Phase 1 開始，逐步完成各個功能模塊。
