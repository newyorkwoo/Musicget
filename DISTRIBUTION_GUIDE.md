# Musicget 發布完整指南

## 📋 目錄

1. [為什麼不能上架 App Store](#為什麼不能上架-app-store)
2. [推薦的分發方式](#推薦的分發方式)
3. [完整打包流程](#完整打包流程)
4. [代碼簽名和公證](#代碼簽名和公證)
5. [發布渠道](#發布渠道)
6. [法律和合規](#法律和合規)

---

## 為什麼不能上架 App Store

### ❌ App Store 審核會被拒絕

**原因：**

1. **違反服務條款**
   - YouTube 明確禁止下載視頻（除非有下載按鈕）
   - App Store 不允許繞過內容提供商的限制

2. **技術限制**
   - 依賴外部工具（yt-dlp, ffmpeg）
   - 需要關閉 App Sandbox
   - 執行系統命令

3. **版權問題**
   - 可能涉及版權侵權
   - Apple 對此類應用零容忍

### 📜 相關政策

**App Store Review Guidelines:**
- 5.2.3: Apps that transmit viruses, files, computer code, or programs that may harm or disrupt the normal operation of the operating system and/or hardware features, including Push Notifications and Game Center, will be rejected.

**YouTube Terms of Service:**
- You shall not download any Content unless you see a "download" or similar link displayed by YouTube on the Service for that Content.

---

## 推薦的分發方式

### ✅ 方式 1: GitHub Releases（推薦）

**優點：**
- 免費託管
- 版本控制
- 下載統計
- 社區支持

**步驟：**
```bash
# 1. 創建 Git 倉庫
git init
git add .
git commit -m "Initial commit"

# 2. 推送到 GitHub
git remote add origin https://github.com/yourusername/musicget.git
git push -u origin main

# 3. 創建 Release
# 在 GitHub 網站上：
# - 點擊 "Releases"
# - "Create a new release"
# - 上傳 Musicget.dmg
# - 添加 Release Notes
```

### ✅ 方式 2: 個人網站

**優點：**
- 完全控制
- 自定義域名
- 可添加統計

**所需：**
- 網站託管
- 文件存儲
- SSL 證書

### ✅ 方式 3: Homebrew Cask

**優點：**
- 開發者友好
- 自動更新
- 依賴管理

**Cask 配置示例：**
```ruby
cask "musicget" do
  version "1.0.0"
  sha256 "YOUR_SHA256_HERE"

  url "https://github.com/yourusername/musicget/releases/download/v#{version}/Musicget.dmg"
  name "Musicget"
  desc "YouTube Music/Video Downloader"
  homepage "https://github.com/yourusername/musicget"

  app "Musicget.app"

  zap trash: [
    "~/Library/Preferences/com.yourname.Musicget.plist",
    "~/Library/Application Support/Musicget",
  ]
end
```

---

## 完整打包流程

### 步驟 1: 準備環境

```bash
# 安裝依賴
brew install yt-dlp ffmpeg

# 檢查 Xcode
xcode-select --install
```

### 步驟 2: 執行打包腳本

```bash
# 運行完整打包腳本
./build_distribution.sh
```

**輸出：**
- ✅ `Musicget.dmg` - 安裝包
- ✅ 包含所有依賴
- ✅ 包含 README

### 步驟 3: 驗證打包

```bash
# 掛載 DMG 測試
open Musicget.dmg

# 複製到應用程序文件夾測試
cp -R /Volumes/Musicget/Musicget.app /Applications/

# 運行測試
open /Applications/Musicget.app
```

---

## 代碼簽名和公證

### 為什麼需要？

- ✅ 避免"未經驗證的開發者"警告
- ✅ 用戶信任
- ✅ 防止篡改

### 準備工作

1. **Apple Developer 帳號**
   - 費用：$99/年
   - 註冊：https://developer.apple.com

2. **獲取證書**
   ```bash
   # 在 Xcode 中
   Preferences → Accounts → 添加 Apple ID
   Manage Certificates → + → Developer ID Application
   ```

3. **創建 App-Specific Password**
   - 訪問：https://appleid.apple.com
   - 登入 → Security → App-Specific Passwords
   - 生成新密碼

### 簽名流程

```bash
# 1. 查看可用證書
security find-identity -v -p codesigning

# 2. 簽名應用
codesign --deep --force --verify --verbose \
  --options runtime \
  --sign "Developer ID Application: Your Name (TEAM_ID)" \
  --timestamp \
  Musicget.app

# 3. 驗證簽名
codesign --verify --deep --strict --verbose=2 Musicget.app
spctl -a -t exec -vv Musicget.app

# 4. 創建簽名的 DMG
hdiutil create -volname "Musicget" \
  -srcfolder Musicget.app \
  -ov -format UDZO Musicget.dmg

codesign --sign "Developer ID Application: Your Name (TEAM_ID)" \
  Musicget.dmg

# 5. 公證
xcrun notarytool submit Musicget.dmg \
  --apple-id "your@email.com" \
  --password "xxxx-xxxx-xxxx-xxxx" \
  --team-id "TEAM_ID" \
  --wait

# 6. 檢查公證狀態
xcrun notarytool info SUBMISSION_ID \
  --apple-id "your@email.com" \
  --password "xxxx-xxxx-xxxx-xxxx"

# 7. 裝訂公證票據
xcrun stapler staple Musicget.dmg

# 8. 驗證
xcrun stapler validate Musicget.dmg
spctl -a -t open --context context:primary-signature -v Musicget.dmg
```

### 自動化簽名腳本

創建 `sign_and_notarize.sh`：

```bash
#!/bin/bash

DEVELOPER_ID="Developer ID Application: Your Name (TEAM_ID)"
APPLE_ID="your@email.com"
APP_PASSWORD="xxxx-xxxx-xxxx-xxxx"
TEAM_ID="TEAM_ID"

# 簽名應用
codesign --deep --force --verify --verbose \
  --options runtime \
  --sign "$DEVELOPER_ID" \
  --timestamp \
  Musicget.app

# 創建 DMG
hdiutil create -volname "Musicget" \
  -srcfolder Musicget.app \
  -ov -format UDZO Musicget.dmg

# 簽名 DMG
codesign --sign "$DEVELOPER_ID" Musicget.dmg

# 公證
xcrun notarytool submit Musicget.dmg \
  --apple-id "$APPLE_ID" \
  --password "$APP_PASSWORD" \
  --team-id "$TEAM_ID" \
  --wait

# 裝訂
xcrun stapler staple Musicget.dmg

echo "完成！"
```

---

## 發布渠道

### GitHub Releases

**創建 Release：**

1. 進入 GitHub 倉庫
2. 點擊 "Releases" → "Draft a new release"
3. 填寫信息：
   - Tag: v1.0.0
   - Title: Musicget 1.0.0
   - Description: Release notes
4. 上傳 `Musicget.dmg`
5. 點擊 "Publish release"

**Release Notes 範本：**

```markdown
## Musicget 1.0.0

### 功能特點

- ✅ 從 YouTube 下載音頻/視頻
- ✅ 多種品質選項
- ✅ 批量下載
- ✅ 下載歷史管理
- ✅ 內建播放器

### 系統要求

- macOS 12.0+
- 網路連接

### 安裝

1. 下載 `Musicget.dmg`
2. 打開並拖拽到應用程序文件夾
3. 首次運行右鍵選擇"打開"

### 注意事項

⚠️ 僅供個人學習和研究使用
⚠️ 請遵守 YouTube 服務條款
⚠️ 下載受版權保護內容可能違法

### 下載

[📥 下載 Musicget.dmg](https://github.com/yourusername/musicget/releases/download/v1.0.0/Musicget.dmg)

SHA256: `your_sha256_here`
```

### 個人網站

**HTML 範本：**

```html
<!DOCTYPE html>
<html>
<head>
    <title>Musicget - YouTube Downloader for macOS</title>
    <meta charset="utf-8">
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
        }
        .download-btn {
            background: #007AFF;
            color: white;
            padding: 15px 30px;
            border-radius: 8px;
            text-decoration: none;
            display: inline-block;
            margin: 20px 0;
        }
        .warning {
            background: #fff3cd;
            border: 1px solid #ffc107;
            padding: 15px;
            border-radius: 5px;
        }
    </style>
</head>
<body>
    <h1>Musicget</h1>
    <p>YouTube 音樂/視頻下載器 for macOS</p>
    
    <a href="Musicget.dmg" class="download-btn">📥 下載 v1.0.0</a>
    
    <h2>功能</h2>
    <ul>
        <li>下載 YouTube 音頻/視頻</li>
        <li>多種品質選項</li>
        <li>批量下載</li>
        <li>內建播放器</li>
    </ul>
    
    <h2>系統要求</h2>
    <ul>
        <li>macOS 12.0 或更高版本</li>
        <li>網路連接</li>
    </ul>
    
    <div class="warning">
        <strong>⚠️ 重要聲明</strong>
        <p>本軟件僅供個人學習和研究使用。請遵守 YouTube 服務條款和當地法律法規。</p>
    </div>
    
    <h2>聯繫</h2>
    <p>Email: your@email.com</p>
    <p>GitHub: <a href="https://github.com/yourusername/musicget">github.com/yourusername/musicget</a></p>
</body>
</html>
```

---

## 法律和合規

### 免責聲明（必須包含）

```
免責聲明

1. 用途限制
   本軟件僅供個人學習、研究和合法用途使用。

2. 版權尊重
   用戶有責任確保其下載行為符合相關版權法律。
   下載受版權保護的內容可能違法。

3. 服務條款
   用戶必須遵守 YouTube 服務條款。
   YouTube 禁止未經授權下載內容。

4. 責任限制
   開發者不對用戶使用本軟件造成的任何後果負責。
   包括但不限於法律責任、數據丟失等。

5. 合法使用建議
   - 僅下載公共領域內容
   - 僅下載您擁有版權的內容
   - 僅下載明確允許下載的內容
   - 用於教育和研究目的

6. 地區限制
   某些地區可能對下載工具有特殊法律規定。
   用戶有責任了解並遵守當地法律。

使用本軟件即表示您同意以上條款。
```

### LICENSE 文件

使用 MIT License：

```
MIT License

Copyright (c) 2025 Your Name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 📝 檢查清單

發布前確認：

### 代碼和構建
- [ ] 代碼已提交到 Git
- [ ] 版本號已更新
- [ ] Release build 無錯誤
- [ ] 所有功能測試通過

### 打包和簽名
- [ ] DMG 創建成功
- [ ] 代碼簽名完成（如適用）
- [ ] 公證完成（如適用）
- [ ] 在乾淨系統上測試安裝

### 文檔
- [ ] README.md 完整
- [ ] LICENSE 文件存在
- [ ] 免責聲明清楚
- [ ] 安裝說明詳細
- [ ] Release Notes 完成

### 法律
- [ ] 免責聲明已包含
- [ ] 用途說明清楚
- [ ] 版權聲明正確
- [ ] 聯繫方式提供

### 分發
- [ ] GitHub Release 創建
- [ ] 下載連結測試
- [ ] SHA256 校驗和提供
- [ ] 社區通知（如適用）

---

## 🎯 總結

### ✅ 可以做的

1. **開源項目** - GitHub 上分享源代碼
2. **個人分發** - 通過網站、GitHub Releases
3. **教育用途** - 用於學習和研究
4. **技術社區** - Homebrew, 技術論壇

### ❌ 不能做的

1. **App Store** - 會被拒絕
2. **商業銷售** - 法律風險
3. **大規模分發** - 可能的法律問題
4. **虛假宣傳** - 不要誤導用戶

### 🔒 保護自己

1. 明確免責聲明
2. 僅供研究/教育用途
3. 不鼓勵侵權行為
4. 提供清楚的使用條款

---

**記住：負責任地分發，尊重版權，遵守法律。**
