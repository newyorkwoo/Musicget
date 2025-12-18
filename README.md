# Musicget - YouTube 音樂/視頻下載器

<div align="center">
  <img src="https://img.shields.io/badge/Platform-macOS-blue.svg" alt="Platform"/>
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift"/>
  <img src="https://img.shields.io/badge/SwiftUI-✓-green.svg" alt="SwiftUI"/>
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License"/>
</div>

## 📖 簡介

Musicget 是一款功能強大的 macOS 應用程序，專為從 YouTube 下載音樂和視頻而設計。採用現代化的 SwiftUI 界面，集成 yt-dlp 下載引擎，提供流暢的用戶體驗。

### ✨ 主要功能

- 🎵 **音頻下載** - 支持 320/256/192/128 kbps 多種音質
- 🎬 **視頻下載** - 支持 4K/2K/1080p/720p 等多種畫質
- 📋 **批量下載** - 一次性下載多個 URL
- ⚡️ **並發下載** - 可配置同時下載數量（1-5 個）
- 📊 **實時進度** - 顯示下載速度、進度和剩餘時間
- ▶️ **內建播放器** - 直接播放下載的音頻和視頻
- 🔔 **完成通知** - 下載完成後系統通知
- 📝 **下載歷史** - 管理和搜索已下載的內容

## 🖥️ 系統要求

- macOS 14.0 (Sonoma) 或更高版本
- Xcode 15.0 或更高版本（開發用）
- yt-dlp（自動集成）

## 🚀 快速開始

### 1. 克隆項目

```bash
git clone https://github.com/yourusername/musicget.git
cd musicget
```

### 2. 安裝 yt-dlp

```bash
# 使用 Homebrew 安裝（開發環境）
brew install yt-dlp

# 或者手動下載
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o yt-dlp
chmod +x yt-dlp
```

### 3. 打開項目

```bash
open Musicget.xcodeproj
```

### 4. 編譯運行

在 Xcode 中選擇目標設備並點擊運行按鈕 (⌘R)

## 📐 項目結構

```
Musicget/
├── Models/                    # 數據模型
│   ├── DownloadItem.swift
│   ├── QualityOption.swift
│   ├── VideoInfo.swift
│   └── AppSettings.swift
│
├── ViewModels/                # 視圖模型
│   ├── DownloadManager.swift
│   └── PlayerViewModel.swift
│
├── Views/                     # 視圖
│   ├── MainView.swift
│   ├── DownloadTabView.swift
│   ├── DownloadItemRow.swift
│   ├── HistoryTabView.swift
│   ├── PlayerView.swift
│   └── SettingsView.swift
│
├── Services/                  # 服務層
│   ├── YouTubeService.swift
│   └── DownloadService.swift
│
├── Utilities/                 # 工具類
│   ├── Constants.swift
│   └── Extensions.swift
│
└── Resources/                 # 資源文件
    ├── Assets.xcassets
    └── yt-dlp (待添加)
```

## 🎯 使用說明

### 下載單個視頻/音樂

1. 在頂部輸入框中粘貼 YouTube URL
2. 選擇媒體類型（音頻或視頻）
3. 選擇所需的品質
4. 點擊「開始下載」按鈕

### 批量下載

1. 點擊「批量輸入」按鈕
2. 每行輸入一個 YouTube URL
3. 選擇媒體類型和品質
4. 點擊「開始下載」按鈕

### 播放下載的內容

1. 切換到「歷史」標籤頁
2. 點擊任意項目旁的播放按鈕
3. 使用內建播放器控制播放

### 自定義設置

1. 點擊頂部的「設置」按鈕
2. 配置下載位置、並發數量等選項
3. 設置默認的媒體類型和品質

## 🔧 配置

### 下載設置

- **下載位置**: 默認為 `~/Downloads/Musicget`
- **同時下載數**: 建議 2-3 個
- **自動打開文件**: 下載完成後自動打開
- **通知**: 下載完成時發送系統通知

### 默認設置

- **默認類型**: 音頻或視頻
- **默認音質**: 320 kbps
- **默認畫質**: 1080p

## 📦 打包發布

### 準備 yt-dlp

```bash
# 下載 yt-dlp 二進制文件
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o yt-dlp
chmod +x yt-dlp

# 將其添加到項目的 Resources 目錄
cp yt-dlp Musicget/Resources/

# 在 Xcode 中添加到 Copy Bundle Resources
```

### 代碼簽名

```bash
# 對 yt-dlp 進行簽名
codesign --force --sign "Developer ID Application: Your Name" yt-dlp
```

### 創建 App Bundle

1. 在 Xcode 中選擇 Product → Archive
2. 點擊 Distribute App
3. 選擇發布方式（Mac App Store 或 Developer ID）
4. 按照提示完成簽名和導出

## ⚠️ 免責聲明

**重要提示：本應用程序僅供個人學習和研究使用。**

- 用戶需遵守 YouTube 服務條款和當地法律法規
- 下載受版權保護的內容可能違反法律
- 開發者不對用戶的使用行為承擔責任
- 請尊重內容創作者的權益

## 🛠️ 技術棧

- **語言**: Swift 5.9
- **框架**: SwiftUI, AVFoundation, Combine
- **下載引擎**: yt-dlp
- **架構**: MVVM
- **最低版本**: macOS 14.0

## 🐛 故障排除

### yt-dlp 未找到

```bash
# 確保 yt-dlp 已安裝
which yt-dlp

# 如果未安裝
brew install yt-dlp
```

### 下載失敗

- 檢查網絡連接
- 確認 YouTube URL 有效
- 更新 yt-dlp 到最新版本：`brew upgrade yt-dlp`
- 查看錯誤信息並重試

### 播放器無法播放

- 確認文件已完整下載
- 檢查文件格式是否支持
- 嘗試使用系統播放器打開

## 🤝 貢獻

歡迎提交 Issue 和 Pull Request！

1. Fork 本項目
2. 創建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 開啟 Pull Request

## 📄 許可證

本項目採用 MIT 許可證 - 查看 [LICENSE](LICENSE) 文件了解詳情

## 🙏 致謝

- [yt-dlp](https://github.com/yt-dlp/yt-dlp) - 強大的視頻下載工具
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - 現代化的 UI 框架
- [AVFoundation](https://developer.apple.com/av-foundation/) - 音視頻處理框架

## 📞 聯繫方式

- 作者: SHU-FANG WU
- 項目主頁: [GitHub](https://github.com/yourusername/musicget)
- 問題反饋: [Issues](https://github.com/yourusername/musicget/issues)

---

⭐️ 如果這個項目對你有幫助，請給個星標！
