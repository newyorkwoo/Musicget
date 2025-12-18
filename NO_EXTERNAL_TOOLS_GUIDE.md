# 改為不依賴外部工具的實現方案

## ⚠️ 重要聲明

即使改為不依賴外部命令行工具，**此應用仍然無法上架 App Store**。

原因：
1. YouTube 下載功能違反 App Store 審核指南（無論如何實現）
2. 違反 YouTube 服務條款
3. 涉及版權問題

---

## 方案概述

### 當前架構
```
Musicget.app
    ↓ 調用
yt-dlp (外部命令)
    ↓ 調用
ffmpeg (外部命令)
    ↓
下載並處理視頻
```

### 目標架構
```
Musicget.app
    ↓ 使用
內建 YouTube 解析庫
    ↓ 使用
內建視頻處理庫
    ↓
下載並處理視頻
```

---

## 方案 1：使用 Swift Package（推薦）

### 優點
- ✅ 純 Swift 實現
- ✅ 類型安全
- ✅ 更好的錯誤處理
- ✅ 更容易調試

### 缺點
- ❌ 功能可能不如 yt-dlp 完整
- ❌ 需要大量重寫代碼
- ❌ 維護成本高

### 實現步驟

#### 1. 添加 Swift Package Dependencies

**可用的庫：**

1. **XCDYouTubeKit**（YouTube 視頻提取）
   ```
   https://github.com/0xced/XCDYouTubeKit
   ```

2. **SwiftFFmpeg**（視頻處理）
   ```
   https://github.com/sunlubo/SwiftFFmpeg
   ```

3. **Alamofire**（網絡請求）
   ```
   https://github.com/Alamofire/Alamofire
   ```

#### 2. 項目配置

在 Xcode 中：
1. File → Add Package Dependencies
2. 添加上述 GitHub URLs
3. 選擇版本
4. 添加到項目

#### 3. 重寫 YouTubeService

```swift
import XCDYouTubeKit
import Alamofire

class YouTubeService {
    func fetchVideoInfo(url: String, completion: @escaping (Result<VideoInfo, Error>) -> Void) {
        guard let videoID = extractVideoID(from: url) else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        XCDYouTubeClient.default().getVideoWithIdentifier(videoID) { video, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let video = video else {
                completion(.failure(NSError(domain: "No video", code: -1)))
                return
            }
            
            let info = VideoInfo(
                title: video.title,
                uploader: video.author,
                duration: Int(video.duration),
                thumbnail: video.thumbnailURL?.absoluteString
            )
            
            completion(.success(info))
        }
    }
    
    private func extractVideoID(from url: String) -> String? {
        // 從 URL 提取視頻 ID
        let patterns = [
            "(?<=v=)[^&#]+",
            "(?<=be/)[^&#]+",
            "(?<=embed/)[^&#]+"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)),
               let range = Range(match.range, in: url) {
                return String(url[range])
            }
        }
        return nil
    }
}
```

#### 4. 重寫 DownloadService

```swift
import XCDYouTubeKit
import Alamofire

class DownloadService {
    func downloadVideo(
        videoID: String,
        quality: QualityOption,
        outputPath: String,
        progressHandler: @escaping (Double) -> Void,
        completionHandler: @escaping (Result<URL, Error>) -> Void
    ) {
        XCDYouTubeClient.default().getVideoWithIdentifier(videoID) { video, error in
            if let error = error {
                completionHandler(.failure(error))
                return
            }
            
            guard let video = video,
                  let streamURL = self.selectStream(from: video, quality: quality) else {
                completionHandler(.failure(NSError(domain: "No stream", code: -1)))
                return
            }
            
            let destination: DownloadRequest.Destination = { _, _ in
                let url = URL(fileURLWithPath: outputPath)
                return (url, [.removePreviousFile, .createIntermediateDirectories])
            }
            
            AF.download(streamURL, to: destination)
                .downloadProgress { progress in
                    progressHandler(progress.fractionCompleted)
                }
                .response { response in
                    if let error = response.error {
                        completionHandler(.failure(error))
                    } else if let url = response.fileURL {
                        completionHandler(.success(url))
                    }
                }
        }
    }
    
    private func selectStream(from video: XCDYouTubeVideo, quality: QualityOption) -> URL? {
        // 根據品質選擇最佳流
        let streams = video.streamURLs
        
        // 嘗試找到匹配品質的流
        if quality.type == .video {
            // 視頻流
            let heights = [2160, 1440, 1080, 720, 480, 360]
            for height in heights {
                if let url = streams[XCDYouTubeVideoQuality(rawValue: height)] {
                    return url
                }
            }
        } else {
            // 音頻流
            if let url = streams[XCDYouTubeVideoQuality.medium] {
                return url
            }
        }
        
        return streams.values.first
    }
}
```

---

## 方案 2：嵌入 yt-dlp 和 ffmpeg 二進制文件

### 優點
- ✅ 保持當前功能完整
- ✅ 代碼改動最小
- ✅ 已驗證的穩定性

### 缺點
- ❌ 仍然依賴外部工具（只是內置了）
- ❌ App 體積大（100+ MB）
- ❌ 跨平台問題（需要不同架構的二進制）
- ❌ 更新困難

### 實現步驟

#### 1. 準備二進制文件

```bash
# 下載 yt-dlp
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o yt-dlp
chmod +x yt-dlp

# 下載 ffmpeg（靜態編譯版本）
# 從 https://evermeet.cx/ffmpeg/ 下載 static build
curl -L https://evermeet.cx/ffmpeg/getrelease/ffmpeg/zip -o ffmpeg.zip
unzip ffmpeg.zip
chmod +x ffmpeg
```

#### 2. 添加到項目

1. 在 Xcode 中創建 `Resources` 文件夾
2. 將 `yt-dlp` 和 `ffmpeg` 拖入
3. 在 "Target Membership" 中確保勾選
4. 在 "Copy Bundle Resources" 中添加

#### 3. 更新代碼使用內置版本

```swift
class DownloadService {
    private var ytDlpPath: String {
        if let path = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
            return path
        }
        // 回退到系統安裝
        return "/opt/homebrew/bin/yt-dlp"
    }
    
    private var ffmpegPath: String {
        if let path = Bundle.main.path(forResource: "ffmpeg", ofType: nil) {
            return path
        }
        return "/opt/homebrew/bin/ffmpeg"
    }
}
```

#### 4. 處理代碼簽名

```bash
# 簽名內置的二進制文件
codesign --force --sign "Developer ID" \
  Musicget.app/Contents/Resources/yt-dlp

codesign --force --sign "Developer ID" \
  Musicget.app/Contents/Resources/ffmpeg
```

---

## 方案 3：使用 Python 庫（不推薦）

### 概述
將 Python 和 yt-dlp 打包進應用

### 缺點
- ❌ App 體積非常大（200+ MB）
- ❌ 複雜的打包流程
- ❌ Python 運行時依賴
- ❌ 難以調試

### 不推薦原因
對於 macOS 應用來說過於複雜

---

## 方案 4：完全自己實現（不推薦）

### 概述
從零開始實現 YouTube 視頻提取和處理

### 需要實現
1. YouTube API 逆向工程
2. 視頻解密算法
3. 格式解析
4. 流下載
5. 音視頻處理
6. 格式轉換

### 工作量
- 數千小時開發時間
- 需要持續維護（YouTube 經常更改）
- 不推薦

---

## 推薦方案對比

| 方案 | 開發難度 | 維護成本 | App大小 | 功能完整性 | 推薦度 |
|------|----------|----------|---------|------------|--------|
| Swift Package | 中 | 中 | 小(~10MB) | 中 | ⭐⭐⭐⭐ |
| 內置二進制 | 低 | 低 | 大(~100MB) | 高 | ⭐⭐⭐ |
| Python打包 | 高 | 高 | 很大(~200MB) | 高 | ⭐ |
| 自己實現 | 極高 | 極高 | 小 | 未知 | ❌ |

---

## 具體實施建議

### 推薦：方案 1（Swift Package）

#### 優勢
1. **App Store 兼容性更好**（雖然仍不能上架，但技術上更規範）
2. **代碼質量更高**（類型安全、錯誤處理）
3. **調試更容易**（純 Swift 代碼）
4. **App 體積更小**（~10 MB）

#### 實施計劃

**階段 1：基礎重構（1-2周）**
- 添加 Swift Package Dependencies
- 重寫 YouTubeService
- 重寫 DownloadService

**階段 2：功能實現（2-3周）**
- 視頻信息獲取
- 品質選擇
- 下載管理
- 進度追蹤

**階段 3：測試和優化（1周）**
- 功能測試
- 性能優化
- 錯誤處理

**總計：4-6周**

---

## 重要提醒

### ⚠️ 無論選擇哪個方案

1. **仍然無法上架 App Store**
   - YouTube 下載功能本身違規
   - 技術實現方式不影響這一點

2. **仍需法律保護**
   - 保留所有免責聲明
   - 用戶協議
   - 版權警告

3. **分發方式不變**
   - GitHub Releases
   - 個人網站
   - Homebrew Cask

### ✅ 但會獲得的好處

1. **技術上更規範**
   - 不依賴系統工具
   - 更好的錯誤處理
   - 更容易調試

2. **用戶體驗更好**
   - 無需安裝依賴
   - 一鍵安裝使用
   - 更流暢

3. **維護更簡單**
   - 所有代碼在控制之中
   - 更新更方便

---

## 下一步

如果您決定改為不依賴外部工具，我建議：

1. **先做概念驗證**
   - 測試 XCDYouTubeKit 是否滿足需求
   - 驗證可行性

2. **逐步遷移**
   - 先保留當前實現
   - 並行開發新實現
   - 測試通過後替換

3. **充分測試**
   - 各種視頻格式
   - 不同品質
   - 錯誤情況

請告訴我您想採用哪個方案，我可以幫您開始實施！
