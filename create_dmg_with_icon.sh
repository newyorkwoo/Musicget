#!/bin/bash

# Musicget DMG 打包腳本（帶圖標）
# 創建美觀的、帶自定義圖標的 DMG 安裝包

set -e

echo "=========================================="
echo "  創建帶圖標的 Musicget.dmg"
echo "=========================================="
echo ""

# 配置
PROJECT_NAME="Musicget"
DMG_NAME="${PROJECT_NAME}.dmg"
VOLUME_NAME="Musicget"
APP_PATH="build/DerivedData/Build/Products/Release/${PROJECT_NAME}.app"
ICON_FILE="Musicget/Assets.xcassets/AppIcon.icns"

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. 檢查 App 是否存在
echo -e "${YELLOW}1. 檢查構建的 App...${NC}"
if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}✗ App 不存在，請先運行: ./build_distribution.sh${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 找到 App: $APP_PATH${NC}"

# 檢查圖標
if [ ! -f "$ICON_FILE" ]; then
    echo -e "${YELLOW}⚠ 圖標文件不存在: $ICON_FILE${NC}"
    ICON_FILE=""
else
    echo -e "${GREEN}✓ 找到圖標: $ICON_FILE ($(du -h "$ICON_FILE" | cut -f1))${NC}"
fi
echo ""

# 2. 創建臨時目錄
echo -e "${YELLOW}2. 準備 DMG 內容...${NC}"
DMG_DIR="build/dmg_staging"
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"

# 複製 App
cp -R "$APP_PATH" "$DMG_DIR/"
echo -e "${GREEN}✓ 已複製 App${NC}"

# 複製圖標到 App 資源並設置 Info.plist
if [ -n "$ICON_FILE" ] && [ -f "$ICON_FILE" ]; then
    APP_RESOURCES="$DMG_DIR/$PROJECT_NAME.app/Contents/Resources"
    mkdir -p "$APP_RESOURCES"
    cp "$ICON_FILE" "$APP_RESOURCES/AppIcon.icns"
    
    # 設置 Info.plist 中的圖標引用
    INFO_PLIST="$DMG_DIR/$PROJECT_NAME.app/Contents/Info.plist"
    if [ -f "$INFO_PLIST" ]; then
        /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon.icns" "$INFO_PLIST" 2>/dev/null || \
        /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon.icns" "$INFO_PLIST" 2>/dev/null
        echo -e "${GREEN}✓ 已設置 App 圖標和 Info.plist${NC}"
    else
        echo -e "${GREEN}✓ 已設置 App 圖標${NC}"
    fi
    
    # 強制更新圖標緩存
    touch "$DMG_DIR/$PROJECT_NAME.app"
fi

# 創建安裝說明
cat > "$DMG_DIR/安裝說明.txt" << 'EOF'
🎵 Musicget - YouTube 音樂/視頻下載器
=====================================

📦 安裝步驟：

1. 將 Musicget.app 拖到「應用程式」資料夾
2. 首次打開時，右鍵點擊 → 選擇「打開」
3. 在彈出的警告中點擊「打開」

✨ 特色功能：

• 已內建 yt-dlp（無需額外安裝）
• 支持多種音質和畫質選擇
• 批量下載和並發下載
• 內建音視頻播放器
• 下載歷史管理

⚙️ 系統要求：

• macOS 14.0 或更高版本
• 支持 Intel 和 Apple Silicon Mac
• 約 50MB 可用空間

⚠️ 重要提示：

• 此應用未經 Apple 簽名
• 僅供個人學習和研究使用
• 請遵守 YouTube 服務條款
• 請勿下載受版權保護的內容

📧 支援與問題回報：
https://github.com/yourusername/musicget

版本：1.0.0
EOF

echo -e "${GREEN}✓ 已創建安裝說明${NC}"
echo ""

# 3. 創建臨時 DMG
echo -e "${YELLOW}3. 創建臨時 DMG...${NC}"
TEMP_DMG="build/temp.dmg"
rm -f "$TEMP_DMG" "$DMG_NAME"

# 計算大小
SIZE=$(du -sm "$DMG_DIR" | awk '{print $1}')
SIZE=$((SIZE + 50))  # 加 50MB 緩衝

hdiutil create \
    -size ${SIZE}m \
    -fs HFS+ \
    -volname "$VOLUME_NAME" \
    -srcfolder "$DMG_DIR" \
    -format UDRW \
    "$TEMP_DMG" > /dev/null

echo -e "${GREEN}✓ 臨時 DMG 創建完成${NC}"
echo ""

# 4. 掛載並自定義
echo -e "${YELLOW}4. 自定義 DMG 外觀...${NC}"
MOUNT_DIR="/Volumes/$VOLUME_NAME"

# 掛載
hdiutil attach "$TEMP_DMG" -mountpoint "$MOUNT_DIR" -nobrowse > /dev/null

# 設置圖標
if [ -n "$ICON_FILE" ] && [ -f "$ICON_FILE" ]; then
    echo -e "${GREEN}✓ 設置 DMG 自定義圖標...${NC}"
    
    # 複製圖標到 DMG
    cp "$ICON_FILE" "$MOUNT_DIR/.VolumeIcon.icns"
    
    # 設置圖標屬性
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_DIR" 2>/dev/null || true
    
    echo -e "${GREEN}  → 已設置卷宗圖標${NC}"
fi

# 設置窗口外觀
echo -e "${GREEN}✓ 配置 Finder 窗口...${NC}"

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
        set background picture of viewOptions to file ".background:background.png"
        set position of item "$PROJECT_NAME.app" of container window to {150, 200}
        set position of item "安裝說明.txt" of container window to {450, 200}
        update without registering applications
        delay 2
    end tell
end tell
EOF

echo -e "${GREEN}  → 已設置窗口佈局${NC}"

# 同步更改
sync
sleep 3

# 嘗試卸載，如果失敗則強制卸載
echo -e "${YELLOW}正在卸載 DMG...${NC}"
if ! hdiutil detach "$MOUNT_DIR" > /dev/null 2>&1; then
    echo -e "${YELLOW}等待資源釋放...${NC}"
    sleep 3
    hdiutil detach "$MOUNT_DIR" -force > /dev/null 2>&1 || true
fi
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
echo "  ✅ DMG 創建成功！"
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
VERIFY_MOUNT="/Volumes/${VOLUME_NAME}_verify"
hdiutil attach "$DMG_NAME" -mountpoint "$VERIFY_MOUNT" -nobrowse -quiet

if [ -f "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" ]; then
    YTDLP_SIZE=$(du -h "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" | cut -f1)
    echo -e "${GREEN}✓ yt-dlp 已包含 ($YTDLP_SIZE)${NC}"
    
    # 測試版本
    YTDLP_VERSION=$("$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" --version 2>/dev/null || echo "unknown")
    echo -e "${GREEN}  版本: $YTDLP_VERSION${NC}"
else
    echo -e "${RED}✗ yt-dlp 未找到${NC}"
fi

if [ -f "$VERIFY_MOUNT/.VolumeIcon.icns" ]; then
    echo -e "${GREEN}✓ DMG 圖標已設置${NC}"
else
    echo -e "${YELLOW}⚠ DMG 圖標未設置${NC}"
fi

hdiutil detach "$VERIFY_MOUNT" -quiet
echo ""

# 使用說明
echo -e "${GREEN}=========================================="
echo "  📝 使用說明"
echo "==========================================${NC}"
echo ""
echo "測試安裝："
echo "  open $DMG_NAME"
echo ""
echo "分發："
echo "  1. 上傳到 GitHub Releases"
echo "  2. 提供 SHA256 校驗和"
echo "  3. 附上安裝說明"
echo ""
echo -e "${YELLOW}提醒：首次打開需要右鍵 → 打開${NC}"
echo ""

exit 0
