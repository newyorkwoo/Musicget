# Musicget 打包 yt-dlp 指南

## 📦 概述

本指南說明如何將 yt-dlp 打包到 Musicget 應用中，實現獨立分發。

## ✅ 已完成的配置

### 1. yt-dlp 已在 Resources 目錄中

```
Musicget/Resources/yt-dlp
├── 大小: 約 35MB
├── 類型: Universal Binary (x86_64 + ARM64)
└── 權限: 可執行 (chmod +x)
```

### 2. 代碼已配置優先讀取 Bundle

在 `YouTubeService.swift` 中，yt-dlp 路徑查找順序：

```swift
private var ytDlpPath: String {
    // 1. 優先使用系統安裝
    let systemPaths = [
        "/opt/homebrew/bin/yt-dlp",  // Apple Silicon
        "/usr/local/bin/yt-dlp",     // Intel Mac
        "/opt/local/bin/yt-dlp"      // MacPorts
    ]
    
    // 2. 其次使用 Bundle 中的版本
    if let path = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
        return path
    }
    
    // 3. 默認路徑
    return "/opt/homebrew/bin/yt-dlp"
}
```

### 3. 打包腳本已更新

提供了兩個打包腳本：

#### 方案 A: `build_distribution.sh`（推薦）
- 完整的打包流程
- 自動檢查和複製 yt-dlp
- 創建 DMG 安裝包
- 包含圖標設置

#### 方案 B: `package_with_ytdlp.sh`（簡化版）
- 專注於 yt-dlp 打包
- 更簡單的流程
- 適合快速測試

## 🚀 使用方法

### 方法 1: 使用完整打包腳本

```bash
cd /Users/steven/Documents/myproject/MACused/Musicget
./build_distribution.sh
```

這將：
1. ✅ 檢查 Resources/yt-dlp 是否存在
2. ✅ 構建 Release 版本
3. ✅ 驗證 yt-dlp 已打包到 App 中
4. ✅ 創建分發目錄
5. ✅ 生成 DMG 安裝包
6. ✅ 驗證 DMG 內容

### 方法 2: 使用簡化腳本

```bash
cd /Users/steven/Documents/myproject/MACused/Musicget
./package_with_ytdlp.sh
```

### 方法 3: 手動 Xcode 打包

1. 在 Xcode 中打開項目
2. 確保 `Musicget/Resources/yt-dlp` 已添加到項目
3. 檢查 Target Membership 已勾選
4. Build Phases → Copy Bundle Resources 中包含 yt-dlp
5. Product → Archive
6. Distribute App

## 📋 驗證清單

### 打包前檢查

- [ ] `Musicget/Resources/yt-dlp` 文件存在
- [ ] yt-dlp 文件有可執行權限 (`chmod +x`)
- [ ] yt-dlp 是 Universal Binary (支持 Intel 和 Apple Silicon)
- [ ] Xcode 項目中已添加 yt-dlp
- [ ] Build Phases 中 Copy Bundle Resources 包含 yt-dlp

### 打包後驗證

```bash
# 1. 檢查 App Bundle 中的 yt-dlp
ls -lh build/DerivedData/Build/Products/Release/Musicget.app/Contents/Resources/yt-dlp

# 2. 驗證文件類型
file build/DerivedData/Build/Products/Release/Musicget.app/Contents/Resources/yt-dlp

# 3. 測試 yt-dlp 可執行
build/DerivedData/Build/Products/Release/Musicget.app/Contents/Resources/yt-dlp --version

# 4. 掛載 DMG 並檢查
hdiutil attach Musicget.dmg
ls -lh /Volumes/Musicget/Musicget.app/Contents/Resources/yt-dlp
hdiutil detach /Volumes/Musicget
```

## 🔧 Xcode 配置

### 確保 yt-dlp 被打包

1. **添加到項目**
   - 右鍵 Resources 文件夾
   - Add Files to "Musicget"
   - 選擇 yt-dlp
   - ✅ Copy items if needed
   - ✅ Create folder references
   - ✅ Add to targets: Musicget

2. **檢查 Target Membership**
   - 選中 yt-dlp 文件
   - 右側 File Inspector
   - Target Membership: ✅ Musicget

3. **驗證 Build Phases**
   - 選擇 Musicget Target
   - Build Phases 標籤
   - Copy Bundle Resources
   - 確認列表中有 yt-dlp

## ⚠️ 常見問題

### 問題 1: App 中找不到 yt-dlp

**原因**: yt-dlp 未被添加到 Copy Bundle Resources

**解決**:
```bash
# 檢查 Build Phases
# Xcode → Target → Build Phases → Copy Bundle Resources
# 手動添加 yt-dlp
```

### 問題 2: yt-dlp 沒有執行權限

**原因**: 文件權限丟失

**解決**:
```bash
chmod +x Musicget/Resources/yt-dlp
# 重新構建
```

### 問題 3: App 太大

**原因**: yt-dlp 約 35MB

**解決**:
- 這是正常的，yt-dlp 本身就很大
- 可以考慮在線下載方案（不推薦，用戶體驗差）
- DMG 壓縮可以減小分發文件大小

### 問題 4: 不同架構的 Mac

**原因**: 需要 Universal Binary

**解決**:
```bash
# 下載 Universal Binary 版本
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o yt-dlp
chmod +x yt-dlp

# 驗證
file yt-dlp
# 應該顯示: Mach-O universal binary with 2 architectures
```

## 📊 文件大小參考

| 組件 | 大小 | 說明 |
|------|------|------|
| yt-dlp | ~35MB | Universal Binary |
| Musicget.app (不含 yt-dlp) | ~2MB | 應用本身 |
| Musicget.app (含 yt-dlp) | ~37MB | 完整應用 |
| Musicget.dmg | ~25MB | 壓縮後的 DMG |

## 🎯 推薦方案

### 生產環境

使用 **Bundle 內嵌方案**（當前實現）:

**優點**:
- ✅ 獨立分發，無需用戶安裝依賴
- ✅ 版本固定，避免兼容性問題
- ✅ 用戶體驗好

**缺點**:
- ❌ App 體積較大 (~37MB)
- ❌ 更新 yt-dlp 需要重新發布 App

### 開發環境

使用 **系統安裝方案**:

```bash
brew install yt-dlp
```

**優點**:
- ✅ App 體積小
- ✅ 易於更新
- ✅ 開發調試方便

**缺點**:
- ❌ 需要用戶手動安裝
- ❌ 版本可能不一致

## 📝 代碼簽名（可選）

如果需要分發給其他用戶，建議進行代碼簽名：

```bash
# 對 yt-dlp 簽名
codesign --force --sign "Developer ID Application: Your Name" \
    Musicget.app/Contents/Resources/yt-dlp

# 對整個 App 簽名
codesign --deep --force --sign "Developer ID Application: Your Name" \
    Musicget.app

# 驗證簽名
codesign --verify --verbose Musicget.app
```

## 🎉 完成

現在您的 Musicget 應用已經包含 yt-dlp，可以獨立分發了！

### 測試步驟

1. 雙擊打開 `Musicget.dmg`
2. 拖動 Musicget.app 到應用程序文件夾
3. 右鍵點擊 Musicget.app → 打開
4. 測試下載功能

### 分發

- 上傳 DMG 到 GitHub Releases
- 提供下載鏈接
- 附上安裝說明

---

**版本**: 1.0  
**更新日期**: 2025-12-14  
**狀態**: ✅ 已完成並測試
