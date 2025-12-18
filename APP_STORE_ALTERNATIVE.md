# Musicget 分發指南

## ⚠️ 重要聲明

**本應用無法上架 Apple App Store**，原因如下：

1. **違反 App Store 審核指南**
   - 從 YouTube 下載內容違反服務條款
   - 可能涉及版權問題
   - Apple 不允許此類應用

2. **技術限制**
   - 依賴外部工具（yt-dlp, ffmpeg）
   - 需要關閉沙箱（App Sandbox）
   - 執行系統命令

## ✅ 推薦的分發方式

### 方式 1：個人使用 / 開發者簽名分發

適用於：個人使用、小範圍分享

#### 優點
- ✅ 完全合法（個人使用）
- ✅ 保留所有功能
- ✅ 可以正常更新

#### 步驟
1. 使用 Apple Developer ID 簽名
2. 公證（Notarize）應用
3. 通過網站或 GitHub 分發 DMG

### 方式 2：開源項目

適用於：開發者社區、學習目的

#### 優點
- ✅ 促進技術交流
- ✅ 社區可以貢獻改進
- ✅ 透明度高

#### 步驟
1. 在 GitHub 發布源代碼
2. 提供編譯指南
3. 用戶自行編譯使用

### 方式 3：Homebrew Cask

適用於：技術用戶、命令行用戶

#### 優點
- ✅ 方便安裝和更新
- ✅ 受技術社區歡迎
- ✅ 自動化依賴管理

#### 步驟
```bash
brew install --cask musicget
```

## 📦 當前打包方案

我們已為您準備了完整的打包方案：

### 1. 生成簽名的 DMG
```bash
./build_release.sh
```

輸出：
- `Musicget.dmg` - 安裝包
- 包含所有依賴
- 開發者簽名

### 2. 文件結構
```
Musicget.app/
├── Contents/
│   ├── MacOS/
│   │   └── Musicget         # 主程序
│   ├── Resources/
│   │   ├── yt-dlp           # YouTube 下載工具
│   │   └── ffmpeg           # 視頻處理工具
│   └── Info.plist
```

## 🔒 代碼簽名和公證

### 準備工作

1. **Apple Developer 帳號**
   - 個人或組織帳號（$99/年）
   - Developer ID 證書

2. **安裝證書**
   ```bash
   # 在 Xcode 中
   Preferences → Accounts → 添加 Apple ID
   Manage Certificates → 創建 Developer ID Application
   ```

### 簽名流程

```bash
# 1. 簽名應用
codesign --deep --force --verify --verbose \
  --sign "Developer ID Application: Your Name" \
  Musicget.app

# 2. 創建 DMG
hdiutil create -volname "Musicget" -srcfolder Musicget.app \
  -ov -format UDZO Musicget.dmg

# 3. 簽名 DMG
codesign --sign "Developer ID Application: Your Name" \
  Musicget.dmg

# 4. 公證（需要 App-specific password）
xcrun notarytool submit Musicget.dmg \
  --apple-id "your@email.com" \
  --password "app-specific-password" \
  --team-id "TEAM_ID" \
  --wait

# 5. 裝訂公證票據
xcrun stapler staple Musicget.dmg
```

## 📝 法律聲明範本

在分發時，請包含以下聲明：

```
免責聲明：

1. 本軟件僅供個人學習和研究使用
2. 用戶需遵守 YouTube 服務條款
3. 用戶需遵守當地版權法律
4. 下載受版權保護的內容可能違法
5. 開發者不對用戶行為負責
6. 建議僅下載公共領域或授權內容
```

## 🌐 分發渠道

### 推薦渠道

1. **GitHub Releases**
   - 創建 Release
   - 上傳 DMG
   - 提供更新日誌

2. **個人網站**
   - 提供下載連結
   - 說明文檔
   - 使用指南

3. **技術論壇**
   - Reddit
   - Hacker News
   - macOS 社區

### 不推薦

❌ App Store（會被拒絕）
❌ 商業銷售（法律風險）
❌ 未簽名分發（安全警告）

## 📊 使用統計

如果需要追蹤使用情況：

### 可用方案
- ✅ Sparkle Framework（自動更新）
- ✅ 匿名使用統計（需用戶同意）
- ✅ GitHub Stars/Downloads

### 隱私考慮
- 不收集個人信息
- 不追蹤下載內容
- 遵守 GDPR

## 🔄 自動更新

使用 Sparkle Framework：

```swift
import Sparkle

// 在 App Delegate 中
let updaterController = SPUStandardUpdaterController(
    startingUpdater: true,
    updaterDelegate: nil,
    userDriverDelegate: nil
)
```

## 📋 檢查清單

發布前檢查：

- [ ] 代碼簽名完成
- [ ] 公證完成
- [ ] 測試安裝
- [ ] 文檔齊全
- [ ] 法律聲明明確
- [ ] 聯繫方式清楚
- [ ] 更新機制正常
- [ ] 依賴工具可用

## 🎯 目標用戶

適合：
- ✅ 開發者
- ✅ 技術愛好者
- ✅ 研究人員
- ✅ 教育用途

不適合：
- ❌ 一般消費者
- ❌ 商業用途
- ❌ 批量下載

## 📞 支持

提供支持渠道：
- GitHub Issues
- Email 聯繫
- 文檔/FAQ
- 社區討論

---

**記住：這是一個教育/研究工具，請負責任地使用。**
