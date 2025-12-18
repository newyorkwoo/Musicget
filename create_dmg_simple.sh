#!/bin/bash

# 簡化版 DMG 創建腳本（帶圖標）
# 避免資源鎖定問題

set -e

echo "=========================================="
echo "  創建 Musicget.dmg（含圖標）"
echo "=========================================="
echo ""

# 配置
PROJECT_NAME="Musicget"
DMG_NAME="${PROJECT_NAME}.dmg"
APP_PATH="build/DerivedData/Build/Products/Release/${PROJECT_NAME}.app"
ICON_FILE="Musicget/Assets.xcassets/AppIcon.icns"

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. 檢查 App
echo -e "${YELLOW}1. 檢查 App...${NC}"
if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}✗ App 不存在${NC}"
    exit 1
fi
echo -e "${GREEN}✓ App 存在${NC}"

# 2. 確保圖標設置正確
echo -e "${YELLOW}2. 設置 App 圖標...${NC}"
if [ -f "$ICON_FILE" ]; then
    # 複製圖標到 App Resources
    cp "$ICON_FILE" "$APP_PATH/Contents/Resources/AppIcon.icns"
    
    # 設置 Info.plist
    INFO_PLIST="$APP_PATH/Contents/Info.plist"
    /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon.icns" "$INFO_PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon.icns" "$INFO_PLIST" 2>/dev/null
    
    # 強制刷新圖標緩存
    touch "$APP_PATH"
    touch "$APP_PATH/Contents/Info.plist"
    
    echo -e "${GREEN}✓ 圖標已設置到 App${NC}"
else
    echo -e "${YELLOW}⚠ 找不到圖標文件${NC}"
fi
echo ""

# 3. 創建臨時目錄
echo -e "${YELLOW}3. 準備 DMG 內容...${NC}"
DMG_DIR="build/dmg_final"
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"

# 複製 App
cp -R "$APP_PATH" "$DMG_DIR/"
echo -e "${GREEN}✓ 已複製 App${NC}"

# 創建安裝說明
cat > "$DMG_DIR/安裝說明.txt" << 'EOF'
🎵 Musicget - YouTube 音樂/視頻下載器
=====================================

📦 安裝步驟：
1. 將 Musicget.app 拖到「應用程式」資料夾
2. 右鍵點擊 → 選擇「打開」（首次需要）
3. 在警告中點擊「打開」

✨ 特色：
• 已內建 yt-dlp（無需額外安裝）
• 支持多種音質和畫質
• 批量下載和並發下載
• 內建播放器

⚙️ 系統要求：
• macOS 14.0+
• Intel 和 Apple Silicon Mac

版本：1.0.0
EOF

echo -e "${GREEN}✓ 已創建安裝說明${NC}"
echo ""

# 4. 創建 DMG（一步完成）
echo -e "${YELLOW}4. 創建 DMG...${NC}"
rm -f "$DMG_NAME"

# 直接創建壓縮的 DMG
hdiutil create \
    -volname "$PROJECT_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$DMG_NAME" > /dev/null

echo -e "${GREEN}✓ DMG 創建完成${NC}"
echo ""

# 5. 設置 DMG 圖標
echo -e "${YELLOW}5. 設置 DMG 圖標...${NC}"
if [ -f "$ICON_FILE" ]; then
    # 掛載 DMG 以設置圖標
    MOUNT_DIR="/Volumes/$PROJECT_NAME"
    
    # 先轉換為可讀寫格式
    TEMP_DMG="build/temp_rw.dmg"
    hdiutil convert "$DMG_NAME" -format UDRW -o "$TEMP_DMG" > /dev/null
    rm -f "$DMG_NAME"
    
    # 掛載
    hdiutil attach "$TEMP_DMG" -mountpoint "$MOUNT_DIR" -nobrowse -quiet
    
    # 設置圖標
    cp "$ICON_FILE" "$MOUNT_DIR/.VolumeIcon.icns"
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_DIR" 2>/dev/null || true
    
    # 等待並卸載
    sync
    sleep 2
    hdiutil detach "$MOUNT_DIR" -quiet -force
    sleep 1
    
    # 轉換回壓縮格式
    hdiutil convert "$TEMP_DMG" -format UDZO -o "$DMG_NAME" > /dev/null
    rm -f "$TEMP_DMG"
    
    echo -e "${GREEN}✓ DMG 圖標已設置${NC}"
else
    echo -e "${YELLOW}⚠ 跳過 DMG 圖標設置${NC}"
fi
echo ""

# 6. 清理
rm -rf "$DMG_DIR"

# 7. 顯示結果
echo -e "${GREEN}=========================================="
echo "  ✅ 完成！"
echo "==========================================${NC}"
echo ""
echo "📦 文件："
ls -lh "$DMG_NAME"
echo ""
echo "🔐 SHA256："
shasum -a 256 "$DMG_NAME" | awk '{print "   " $1}'
echo ""

# 8. 驗證
echo -e "${YELLOW}8. 驗證內容...${NC}"
VERIFY_MOUNT="/Volumes/${PROJECT_NAME}_verify"
hdiutil attach "$DMG_NAME" -mountpoint "$VERIFY_MOUNT" -nobrowse -quiet

# 檢查 App 圖標
APP_ICON="$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/AppIcon.icns"
if [ -f "$APP_ICON" ]; then
    echo -e "${GREEN}✓ App 圖標存在 ($(du -h "$APP_ICON" | cut -f1))${NC}"
    
    # 檢查 Info.plist
    ICON_REF=$(/usr/libexec/PlistBuddy -c "Print CFBundleIconFile" "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Info.plist" 2>/dev/null || echo "")
    if [ -n "$ICON_REF" ]; then
        echo -e "${GREEN}✓ Info.plist 已配置: $ICON_REF${NC}"
    else
        echo -e "${YELLOW}⚠ Info.plist 未配置圖標${NC}"
    fi
else
    echo -e "${RED}✗ App 圖標不存在${NC}"
fi

# 檢查 yt-dlp
if [ -f "$VERIFY_MOUNT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" ]; then
    echo -e "${GREEN}✓ yt-dlp 已包含${NC}"
fi

# 檢查 DMG 圖標
if [ -f "$VERIFY_MOUNT/.VolumeIcon.icns" ]; then
    echo -e "${GREEN}✓ DMG 卷宗圖標已設置${NC}"
fi

hdiutil detach "$VERIFY_MOUNT" -quiet
echo ""

echo -e "${GREEN}全部完成！可以測試 DMG 了。${NC}"
echo "測試命令: open $DMG_NAME"
echo ""

exit 0
