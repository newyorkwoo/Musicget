# Musicget 項目配置檢查清單

## 📋 Xcode 項目配置

### 第一步：添加文件到項目

#### 1. 在 Xcode 中添加新文件夾

在 Xcode Project Navigator 中：

- [ ] 右鍵點擊 `Musicget` 文件夾
- [ ] 選擇 `Add Files to "Musicget"...`
- [ ] 選中以下文件夾（按住 ⌘ 多選）：
  - [ ] Models
  - [ ] ViewModels
  - [ ] Views
  - [ ] Services
  - [ ] Utilities
- [ ] 確保勾選：
  - [x] Copy items if needed
  - [x] Create groups (不是 folder references)
  - [x] Add to targets: Musicget
- [ ] 點擊 `Add`

#### 2. 驗證文件結構

在 Project Navigator 中應該看到：

```
Musicget
├── 📁 Models
│   ├── DownloadItem.swift
│   ├── QualityOption.swift
│   ├── VideoInfo.swift
│   └── AppSettings.swift
├── 📁 ViewModels
│   ├── DownloadManager.swift
│   └── PlayerViewModel.swift
├── 📁 Views
│   ├── MainView.swift
│   ├── DownloadTabView.swift
│   ├── DownloadItemRow.swift
│   ├── HistoryTabView.swift
│   ├── PlayerView.swift
│   └── SettingsView.swift
├── 📁 Services
│   ├── YouTubeService.swift
│   └── DownloadService.swift
├── 📁 Utilities
│   ├── Constants.swift
│   └── Extensions.swift
├── 📁 Resources
│   └── (yt-dlp 待添加)
├── Assets.xcassets
├── MusicgetApp.swift
├── ContentView.swift (可以刪除)
└── Persistence.swift (可以刪除)
```

---

## 🛠️ Build Settings 配置

### 1. General 設置

Target: `Musicget`

- [ ] **Display Name**: Musicget
- [ ] **Bundle Identifier**: com.yourname.Musicget
- [ ] **Version**: 1.0.0
- [ ] **Build**: 1
- [ ] **Minimum Deployments**: macOS 14.0

### 2. Signing & Capabilities

- [ ] **Automatically manage signing**: ✓ 
- [ ] **Team**: 選擇你的開發團隊
- [ ] 添加 Capability:
  - [ ] App Sandbox
  - [ ] Hardened Runtime

### 3. Build Phases

#### Copy Bundle Resources

- [ ] 點擊 `+` 號
- [ ] 選擇 `Add Other...`
- [ ] 找到 `Musicget/Resources/yt-dlp`
- [ ] 添加它到列表中

應該包含：
- [x] Assets.xcassets
- [x] Musicget.xcdatamodeld
- [x] yt-dlp

### 4. Info.plist 配置

添加以下權限描述：

```xml
<key>NSDownloadsFolderUsageDescription</key>
<string>需要訪問下載文件夾以保存視頻和音樂</string>

<key>NSUserNotificationUsageDescription</key>
<string>用於在下載完成時通知您</string>

<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

在 Info.plist 中：
- [ ] 右鍵 → Open As → Source Code
- [ ] 複製上述內容到 `<dict>` 標籤內
- [ ] 保存文件

---

## 📦 依賴安裝

### 1. 安裝 yt-dlp

```bash
# 方法 1: 使用 Homebrew（推薦）
brew install yt-dlp

# 方法 2: 運行項目安裝腳本
cd /Users/steven/Documents/myproject/MACused/Musicget
./setup.sh
```

驗證安裝：
```bash
yt-dlp --version
# 應該顯示版本號，例如: 2024.12.06
```

### 2. 下載 yt-dlp 到項目

```bash
cd /Users/steven/Documents/myproject/MACused/Musicget
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o Musicget/Resources/yt-dlp
chmod +x Musicget/Resources/yt-dlp
```

驗證：
- [ ] `Musicget/Resources/yt-dlp` 文件存在
- [ ] 文件有執行權限（綠色）

---

## 🔍 編譯前檢查

### 清理舊文件（可選）

如果不再需要原始的模板文件：

- [ ] 刪除 `ContentView.swift`
- [ ] 刪除 `Persistence.swift`
- [ ] 刪除 `Musicget.xcdatamodeld`（如果不使用 CoreData）

**注意**: 刪除前確保新代碼不依賴這些文件

### Target Membership 檢查

選擇任意新創建的 Swift 文件，在右側檢查器中：

- [ ] Target Membership 中 `Musicget` 已勾選
- [ ] 所有 Swift 文件都有正確的 Target Membership

---

## 🚀 首次編譯

### 1. Clean Build Folder

```
Product → Clean Build Folder (⌘⇧K)
```

### 2. 編譯項目

```
Product → Build (⌘B)
```

**預期結果**: 
- ✅ Build Succeeded
- ⚠️ 如有警告，查看並解決

### 3. 運行項目

```
Product → Run (⌘R)
```

**預期結果**:
- ✅ 應用程序啟動
- ✅ 顯示主界面
- ✅ 可以輸入 URL

---

## 🧪 功能測試

### 基本功能測試

- [ ] **URL 輸入**
  - [ ] 輸入測試 URL: `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
  - [ ] URL 驗證正常

- [ ] **品質選擇**
  - [ ] 切換音頻/視頻模式
  - [ ] 選擇不同品質選項

- [ ] **下載功能**
  - [ ] 點擊「開始下載」
  - [ ] 查看進度更新
  - [ ] 檢查下載隊列

- [ ] **設置頁面**
  - [ ] 打開設置
  - [ ] 修改下載路徑
  - [ ] 調整並發數量

---

## ⚠️ 常見問題排查

### 編譯錯誤

#### "Cannot find type 'DownloadItem' in scope"

**原因**: 文件未添加到項目或 Target Membership 不正確

**解決**:
1. 檢查文件是否在 Project Navigator 中可見
2. 選擇文件，在右側面板檢查 Target Membership
3. 確保 `Musicget` 已勾選

#### "Use of unresolved identifier 'XXX'"

**原因**: 缺少 import 或文件未編譯

**解決**:
1. 清理項目：⌘⇧K
2. 重新編譯：⌘B
3. 檢查所有必要的 import 語句

### 運行時錯誤

#### "yt-dlp not found in bundle"

**原因**: yt-dlp 未添加到 Bundle Resources

**解決**:
1. 檢查 Build Phases → Copy Bundle Resources
2. 確保 yt-dlp 在列表中
3. 重新編譯項目

#### 下載失敗

**原因**: yt-dlp 未安裝或無執行權限

**解決**:
```bash
# 安裝 yt-dlp
brew install yt-dlp

# 給文件執行權限
chmod +x Musicget/Resources/yt-dlp
```

---

## ✅ 最終檢查清單

### 項目配置
- [ ] 所有文件已添加到 Xcode
- [ ] Target Membership 正確
- [ ] yt-dlp 已添加到 Bundle Resources
- [ ] Info.plist 權限已配置

### 編譯與運行
- [ ] Clean Build 成功
- [ ] Build 無錯誤
- [ ] Run 成功啟動
- [ ] 界面正常顯示

### 功能測試
- [ ] URL 輸入正常
- [ ] 下載功能正常
- [ ] 設置頁面正常
- [ ] 播放器正常

### 文檔
- [ ] README.md 已閱讀
- [ ] QUICKSTART.md 已閱讀
- [ ] PROJECT_PLAN.md 已了解

---

## 🎉 完成！

如果所有檢查項都已完成，恭喜你！Musicget 已經可以正常使用了。

**享受你的新應用吧！** 🎵🎬

---

**最後更新**: 2025-12-10
**版本**: 1.0.0
