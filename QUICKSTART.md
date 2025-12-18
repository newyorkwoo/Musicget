# Musicget 快速啟動指南

## 🚀 5 分鐘快速開始

### 第一步：安裝依賴

```bash
# 運行安裝腳本
./setup.sh
```

### 第二步：配置 Xcode 項目

1. 打開 `Musicget.xcodeproj`
2. 選擇 `Musicget` target
3. 在 `Build Phases` 中：
   - 找到 `Copy Bundle Resources`
   - 點擊 `+` 號
   - 選擇 `Musicget/Resources/yt-dlp`
   - 點擊 `Add`

### 第三步：添加文件到項目

在 Xcode 的 Project Navigator 中，需要添加以下新文件：

**Models 文件夾:**
- DownloadItem.swift ✓
- QualityOption.swift ✓
- VideoInfo.swift ✓
- AppSettings.swift ✓

**ViewModels 文件夾:**
- DownloadManager.swift ✓
- PlayerViewModel.swift ✓

**Views 文件夾:**
- MainView.swift ✓
- DownloadTabView.swift ✓
- DownloadItemRow.swift ✓
- HistoryTabView.swift ✓
- PlayerView.swift ✓
- SettingsView.swift ✓

**Services 文件夾:**
- YouTubeService.swift ✓
- DownloadService.swift ✓

**Utilities 文件夾:**
- Constants.swift ✓
- Extensions.swift ✓

### 第四步：添加文件到 Xcode

1. 在 Xcode 中，右鍵點擊 `Musicget` 文件夾
2. 選擇 `Add Files to "Musicget"...`
3. 選擇以下文件夾：
   - Models
   - ViewModels
   - Views
   - Services
   - Utilities
4. 確保勾選 "Copy items if needed" 和 "Create groups"
5. 點擊 "Add"

### 第五步：運行項目

按 `⌘R` 或點擊運行按鈕

---

## 📋 項目文件清單

```
✓ MusicgetApp.swift (已更新)
✓ Models/
  ✓ DownloadItem.swift
  ✓ QualityOption.swift
  ✓ VideoInfo.swift
  ✓ AppSettings.swift
✓ ViewModels/
  ✓ DownloadManager.swift
  ✓ PlayerViewModel.swift
✓ Views/
  ✓ MainView.swift
  ✓ DownloadTabView.swift
  ✓ DownloadItemRow.swift
  ✓ HistoryTabView.swift
  ✓ PlayerView.swift
  ✓ SettingsView.swift
✓ Services/
  ✓ YouTubeService.swift
  ✓ DownloadService.swift
✓ Utilities/
  ✓ Constants.swift
  ✓ Extensions.swift
✓ Resources/
  ⏳ yt-dlp (需通過 setup.sh 安裝)
```

---

## 🐛 常見問題

### 1. 編譯錯誤："Cannot find type 'XXX' in scope"

**解決方法：**
- 確認所有文件都已添加到 Xcode 項目中
- 檢查 Target Membership（在文件檢查器中）

### 2. yt-dlp 未找到

**解決方法：**
```bash
# 安裝 yt-dlp
brew install yt-dlp

# 或運行安裝腳本
./setup.sh
```

### 3. 下載失敗

**解決方法：**
- 檢查網絡連接
- 更新 yt-dlp：`brew upgrade yt-dlp`
- 確認 YouTube URL 有效

### 4. 權限問題

**解決方法：**
在 `Info.plist` 中添加：
```xml
<key>NSDownloadsFolderUsageDescription</key>
<string>需要訪問下載文件夾以保存視頻和音樂</string>
```

---

## 📱 功能測試

啟動應用後，可以測試以下功能：

1. **URL 輸入測試**
   - 輸入: `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
   - 選擇音質：320 kbps
   - 點擊開始下載

2. **批量下載測試**
   - 點擊「批量輸入」
   - 輸入多個 URL（每行一個）
   - 開始下載

3. **播放器測試**
   - 等待下載完成
   - 切換到「歷史」標籤
   - 點擊播放按鈕

4. **設置測試**
   - 點擊頂部「設置」
   - 修改下載位置
   - 調整並發下載數

---

## 🔄 開發工作流

### 日常開發

```bash
# 1. 更新 yt-dlp
brew upgrade yt-dlp

# 2. 拉取最新代碼
git pull

# 3. 在 Xcode 中打開項目
open Musicget.xcodeproj

# 4. 編譯運行
⌘R
```

### 發布前檢查

- [ ] 所有功能正常運行
- [ ] 無編譯警告
- [ ] UI 測試通過
- [ ] yt-dlp 已簽名
- [ ] Info.plist 配置正確
- [ ] README 更新

---

## 📞 需要幫助？

- 查看 [README.md](README.md)
- 查看 [PROJECT_PLAN.md](PROJECT_PLAN.md)
- 提交 Issue

---

🎉 **祝開發順利！**
