#!/bin/bash

# Musicget 安裝 DMG 創建腳本
# 創建帶有 Applications 符號連結的專業安裝 DMG

set -e

echo "=========================================="
echo "  創建 Musicget 安裝 DMG"
echo "=========================================="
echo ""

# 配置
PROJECT_NAME="Musicget"
DMG_NAME="${PROJECT_NAME}_Installer.dmg"
VOLUME_NAME="Install Musicget"
APP_PATH="build/DerivedData/Build/Products/Release/${PROJECT_NAME}.app"
ICON_FILE="Musicget/Assets.xcassets/AppIcon.icns"

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. 檢查 App
echo -e "${YELLOW}1. 檢查應用程式...${NC}"
if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}✗ App 不存在: $APP_PATH${NC}"
    echo "請先運行: ./build_distribution.sh"
    exit 1
fi
echo -e "${GREEN}✓ 找到 App: $APP_PATH${NC}"

# 檢查並設置圖標
if [ -f "$ICON_FILE" ]; then
    echo -e "${GREEN}✓ 找到圖標: $ICON_FILE${NC}"
    # 確保 App 中有圖標
    cp "$ICON_FILE" "$APP_PATH/Contents/Resources/AppIcon.icns"
    /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon.icns" "$APP_PATH/Contents/Info.plist" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon.icns" "$APP_PATH/Contents/Info.plist"
    touch "$APP_PATH"

    # 修改 Info.plist 會破壞簽章，使用原簽名身分重新簽署（否則 Apple Silicon 會顯示「已損毀」）
    SIGN_IDENTITY=$(codesign -dvv "$APP_PATH" 2>&1 | awk -F= '/^Authority=/{print $2; exit}')
    if [ -n "$SIGN_IDENTITY" ]; then
        codesign --force --sign "$SIGN_IDENTITY" \
            --preserve-metadata=identifier,entitlements,requirements,flags,runtime \
            "$APP_PATH"
    else
        codesign --force --sign - --preserve-metadata=identifier,entitlements,flags,runtime "$APP_PATH"
    fi
    codesign --verify --deep --strict "$APP_PATH"
    echo -e "${GREEN}✓ 已重新簽署: ${SIGN_IDENTITY:-ad-hoc}${NC}"
else
    echo -e "${YELLOW}⚠ 未找到圖標文件${NC}"
fi
echo ""

# 2. 創建 DMG 內容目錄
echo -e "${YELLOW}2. 準備 DMG 內容...${NC}"
DMG_DIR="build/dmg_installer"
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"

# 複製 App
echo -e "${GREEN}  → 複製 Musicget.app...${NC}"
cp -R "$APP_PATH" "$DMG_DIR/"

# 創建 Applications 符號連結
echo -e "${GREEN}  → 創建 Applications 符號連結...${NC}"
ln -s /Applications "$DMG_DIR/Applications"

# 創建安裝說明
cat > "$DMG_DIR/安裝說明.txt" << 'EOF'
🎵 Musicget - YouTube 音樂/視頻下載器
=====================================

📦 安裝步驟（拖放安裝）：

1. 將 Musicget.app 拖到 Applications 文件夾圖標
2. 等待複製完成
3. 前往「應用程式」文件夾
4. 右鍵點擊 Musicget → 選擇「打開」
5. 在警告對話框中點擊「打開」

✨ 主要功能：

• YouTube 音樂下載（320/256/192/128 kbps）
• YouTube 視頻下載（4K/2K/1080p/720p）
• 批量下載和並發下載（1-5個）
• 內建音視頻播放器
• 下載歷史管理
• 已內建 yt-dlp（無需額外安裝）

⚙️ 系統要求：

• macOS 14.0 (Sonoma) 或更高版本
• 支持 Intel 和 Apple Silicon Mac
• 約 50MB 可用空間
• 網路連接

⚠️ 重要提示：

• 此應用未經 Apple 簽名
• 首次打開需要右鍵 → 打開
• 僅供個人學習和研究使用
• 請遵守 YouTube 服務條款

📧 支援與問題：
GitHub: https://github.com/yourusername/musicget

版本：1.0.0
EOF

echo -e "${GREEN}✓ DMG 內容準備完成${NC}"
echo ""

# 3. 創建臨時 DMG
echo -e "${YELLOW}3. 創建臨時 DMG...${NC}"
TEMP_DMG="build/temp_installer.dmg"
rm -f "$TEMP_DMG" "$DMG_NAME"

# 計算大小
SIZE=$(du -sm "$DMG_DIR" | awk '{print $1}')
SIZE=$((SIZE + 50))  # 加緩衝

hdiutil create \
    -size ${SIZE}m \
    -fs HFS+ \
    -volname "$VOLUME_NAME" \
    -ov \
    "$TEMP_DMG" > /dev/null

echo -e "${GREEN}✓ 臨時 DMG 創建完成${NC}"
echo ""

# 4. 掛載並自定義
echo -e "${YELLOW}4. 自定義 DMG 外觀...${NC}"
MOUNT_DIR="/Volumes/$VOLUME_NAME"

# 掛載
hdiutil attach "$TEMP_DMG" -mountpoint "$MOUNT_DIR" -nobrowse > /dev/null

# 複製內容到掛載的 DMG
echo -e "${GREEN}  → 複製內容到 DMG...${NC}"
cp -R "$DMG_DIR"/* "$MOUNT_DIR/"

# 設置 DMG 圖標
if [ -f "$ICON_FILE" ]; then
    echo -e "${GREEN}  → 設置 DMG 圖標...${NC}"
    cp "$ICON_FILE" "$MOUNT_DIR/.VolumeIcon.icns"
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_DIR" 2>/dev/null || true
fi

# 設置 Finder 窗口外觀
echo -e "${GREEN}  → 配置窗口佈局...${NC}"

osascript <<EOF > /dev/null 2>&1 || true
tell application "Finder"
    tell disk "$VOLUME_NAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set the bounds of container window to {100, 100, 700, 500}
        set viewOptions to the icon view options of container window
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 128
        -- 設置圖標位置
        set position of item "$PROJECT_NAME.app" of container window to {150, 200}
        set position of item "Applications" of container window to {450, 200}
        set position of item "安裝說明.txt" of container window to {300, 350}
        -- 添加背景顏色
        set background picture of viewOptions to false
        update without registering applications
        delay 2
        close
    end tell
end tell
EOF

echo -e "${GREEN}✓ 窗口佈局已配置${NC}"

# 同步並卸載
sync
sleep 3

echo -e "${YELLOW}正在卸載 DMG...${NC}"
if ! hdiutil detach "$MOUNT_DIR" > /dev/null 2>&1; then
    sleep 2
    hdiutil detach "$MOUNT_DIR" -force > /dev/null 2>&1 || true
fi
sleep 1

echo ""

# 5. 壓縮為最終 DMG
echo -e "${YELLOW}5. 壓縮 DMG...${NC}"
hdiutil convert "$TEMP_DMG" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -o "$DMG_NAME" > /dev/null

# 清理臨時文件
rm -f "$TEMP_DMG"
rm -rf "$DMG_DIR"

echo -e "${GREEN}✓ DMG 壓縮完成${NC}"
echo ""

# 6. 顯示結果
echo -e "${GREEN}=========================================="
echo "  ✅ 安裝 DMG 創建成功！"
echo "==========================================${NC}"
echo ""
echo "📦 文件信息："
ls -lh "$DMG_NAME"
echo ""
echo "🔐 SHA256 校驗："
shasum -a 256 "$DMG_NAME" | awk '{print "   " $1}'
echo ""

# 7. 驗證內容
echo -e "${YELLOW}7. 驗證 DMG 內容...${NC}"
VERIFY_MOUNT="/Volumes/$VOLUME_NAME"
hdiutil attach "$DMG_NAME" -mountpoint "$VERIFY_MOUNT" -nobrowse -quiet

echo -e "${GREEN}DMG 包含：${NC}"

# 檢查 App
if [ -d "$VERIFY_MOUNT/$PROJECT_NAME.app" ]; then
    echo -e "  ✓ $PROJECT_NAME.app"
    
    # 檢查圖標
    if [ -f "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/AppIcon.icns" ]; then
        echo -e "  ✓ App 圖標 ($(du -h "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/AppIcon.icns" | cut -f1))"
    fi
    
    # 檢查 yt-dlp
    if [ -f "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" ]; then
        YTDLP_VERSION=$("$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" --version 2>/dev/null || echo "unknown")
        echo -e "  ✓ yt-dlp (版本: $YTDLP_VERSION)"
    fi
fi

# 檢查 Applications 符號連結
if [ -L "$VERIFY_MOUNT/Applications" ]; then
    echo -e "  ✓ Applications 符號連結"
fi

# 檢查說明文件
if [ -f "$VERIFY_MOUNT/安裝說明.txt" ]; then
    echo -e "  ✓ 安裝說明.txt"
fi

# 檢查 DMG 圖標
if [ -f "$VERIFY_MOUNT/.VolumeIcon.icns" ]; then
    echo -e "  ✓ DMG 卷宗圖標"
fi

hdiutil detach "$VERIFY_MOUNT" -quiet
echo ""

# 使用說明
echo -e "${GREEN}=========================================="
echo "  📝 使用說明"
echo "==========================================${NC}"
echo ""
echo "用戶安裝步驟："
echo "  1. 雙擊打開 $DMG_NAME"
echo "  2. 將 Musicget.app 拖到 Applications 文件夾"
echo "  3. 等待複製完成"
echo "  4. 前往應用程式文件夾"
echo "  5. 右鍵點擊 Musicget → 打開"
echo ""
echo "測試 DMG："
echo "  open $DMG_NAME"
echo ""
echo -e "${YELLOW}⭐ 這是標準的 macOS 安裝方式！${NC}"
echo ""

exit 0
