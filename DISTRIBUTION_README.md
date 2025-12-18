# 🎵 Musicget - YouTube 下載器 for macOS

> ⚠️ **重要聲明：本應用無法上架 Apple App Store**
> 
> 原因：違反 App Store 審核指南（YouTube 下載功能）、技術限制（依賴外部工具）

---

## 📦 打包完成

您的應用已成功打包！

### 生成的文件

- ✅ **Musicget.dmg** (36 MB) - 可分發的安裝包
- ✅ 包含所有依賴（yt-dlp, ffmpeg）
- ✅ 無需額外安裝

### 文件信息

```
文件名：Musicget.dmg
大小：36 MB
SHA256：baf6359f36ce79b7fb255be32cdbf15312ebfe8d2574efac49990eafc3bea810
```

---

## 🚀 分發方式

### 推薦：GitHub Releases

1. **創建 GitHub 倉庫**
   ```bash
   git init
   git add .
   git commit -m "v1.0.0 Release"
   git remote add origin https://github.com/yourusername/musicget.git
   git push -u origin main
   ```

2. **創建 Release**
   - 訪問：https://github.com/yourusername/musicget/releases/new
   - Tag: `v1.0.0`
   - 上傳 `Musicget.dmg`
   - 發布

3. **分享連結**
   ```
   https://github.com/yourusername/musicget/releases/latest
   ```

### 其他方式

- 個人網站
- Homebrew Cask
- 直接分發 DMG

詳見：[DISTRIBUTION_GUIDE.md](DISTRIBUTION_GUIDE.md)

---

## 📚 文檔

### 核心文檔

| 文檔 | 說明 |
|------|------|
| [PACKAGING_SUMMARY.md](PACKAGING_SUMMARY.md) | ⭐ 打包完成總結 |
| [DISTRIBUTION_GUIDE.md](DISTRIBUTION_GUIDE.md) | 完整發布指南 |
| [APP_STORE_ALTERNATIVE.md](APP_STORE_ALTERNATIVE.md) | App Store 替代方案 |
| [README.md](README.md) | 項目說明 |
| [QUICKSTART.md](QUICKSTART.md) | 快速開始 |

### 構建腳本

| 腳本 | 用途 |
|------|------|
| `build_distribution.sh` | 完整打包腳本 |
| `build_release.sh` | Release 構建 |
| `setup.sh` | 環境設置 |

---

## 🔒 代碼簽名（可選）

### 為什麼需要？

- ✅ 避免安全警告
- ✅ 增加用戶信任
- ✅ 防止篡改

### 如何簽名？

需要：
- Apple Developer 帳號（$99/年）
- Developer ID 證書

步驟：
```bash
# 1. 簽名應用
codesign --deep --force --sign "Developer ID" Musicget.app

# 2. 公證
xcrun notarytool submit Musicget.dmg ...

# 3. 裝訂
xcrun stapler staple Musicget.dmg
```

詳見：[DISTRIBUTION_GUIDE.md](DISTRIBUTION_GUIDE.md#代碼簽名和公證)

---

## ⚖️ 法律聲明

### 免責聲明

```
本軟件僅供個人學習和研究使用。

1. 用戶需遵守 YouTube 服務條款
2. 用戶需遵守當地版權法律
3. 下載受版權保護的內容可能違法
4. 開發者不對用戶行為負責
5. 建議僅下載公共領域或授權內容
```

### 合法使用

✅ 可以：
- 個人學習和研究
- 下載公共領域內容
- 下載自己的內容
- 教育目的

❌ 不可以：
- 商業用途
- 侵犯版權
- 大規模分發侵權內容
- 繞過 DRM

---

## 🎯 快速開始

### 安裝

1. 下載 `Musicget.dmg`
2. 打開 DMG
3. 拖拽到應用程序文件夾
4. 首次運行右鍵選擇"打開"

### 使用

1. 輸入 YouTube URL
2. 選擇音質或畫質
3. 點擊下載
4. 在歷史中管理下載

---

## 🛠️ 技術棧

- **語言**：Swift 5.0+
- **框架**：SwiftUI
- **依賴**：
  - yt-dlp (YouTube 下載)
  - ffmpeg (視頻處理)
- **最低系統**：macOS 12.0+

---

## 📊 功能特點

### 核心功能

- ✅ YouTube 視頻/音頻下載
- ✅ 多種品質選項（Premium 1080p, 720p, 320kbps等）
- ✅ 批量下載
- ✅ 下載歷史管理
- ✅ 內建播放器
- ✅ 自動品質檢測
- ✅ 進度追蹤

### 用戶體驗

- ✅ 現代化 UI
- ✅ 深色模式支持
- ✅ 拖放支持
- ✅ 通知提醒
- ✅ 自動更新（Sparkle）

---

## 🗂️ 項目結構

```
Musicget/
├── Musicget.dmg                    # 🎯 分發文件
├── PACKAGING_SUMMARY.md            # 打包總結
├── DISTRIBUTION_GUIDE.md           # 發布指南
├── APP_STORE_ALTERNATIVE.md        # App Store 說明
├── build_distribution.sh           # 打包腳本
├── Musicget/                       # 源代碼
│   ├── Views/                      # UI 視圖
│   ├── ViewModels/                 # 視圖模型
│   ├── Models/                     # 數據模型
│   ├── Services/                   # 服務層
│   └── Utilities/                  # 工具類
└── README.md                       # 本文件
```

---

## 📞 支持

### 問題回報

- GitHub Issues
- Email: your@email.com

### 文檔

- [完整文檔](DISTRIBUTION_GUIDE.md)
- [常見問題](FAQ.md)（待創建）
- [更新日誌](CHANGELOG.md)（待創建）

---

## 📝 TODO

### 下一版本

- [ ] 自動更新機制（Sparkle）
- [ ] 播放列表支持
- [ ] 字幕下載
- [ ] 更多平台支持
- [ ] 多語言界面

### 優化

- [ ] 性能優化
- [ ] UI/UX 改進
- [ ] 錯誤處理增強
- [ ] 單元測試

---

## 🌟 致謝

- [yt-dlp](https://github.com/yt-dlp/yt-dlp) - YouTube 下載核心
- [FFmpeg](https://ffmpeg.org/) - 視頻處理
- Apple - SwiftUI 框架
- 開源社區

---

## 📄 授權

MIT License

Copyright (c) 2025 Your Name

詳見 [LICENSE](LICENSE) 文件

---

## ⚠️ 最後提醒

1. **不能上架 App Store** - 請使用替代分發方式
2. **負責任使用** - 尊重版權和服務條款
3. **僅供學習** - 不建議商業使用
4. **代碼簽名** - 建議進行以增加信任

---

**開始分發您的應用吧！** 🚀

閱讀 [PACKAGING_SUMMARY.md](PACKAGING_SUMMARY.md) 了解下一步。
