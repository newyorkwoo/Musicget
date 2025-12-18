#!/bin/bash

# Musicget 完整打包腳本
# 生成可分發的、簽名的 DMG 安裝包

set -e  # 遇到錯誤立即退出

echo "=========================================="
echo "  Musicget 完整打包腳本"
echo "=========================================="
echo ""

# 顏色定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置
PROJECT_NAME="Musicget"
SCHEME="Musicget"
CONFIGURATION="Release"
BUILD_DIR="build"
ARCHIVE_PATH="$BUILD_DIR/${PROJECT_NAME}.xcarchive"
EXPORT_PATH="$BUILD_DIR/Export"
DMG_NAME="${PROJECT_NAME}.dmg"

# 清理舊的構建
echo -e "${YELLOW}1. 清理舊的構建文件...${NC}"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
echo -e "${GREEN}✓ 清理完成${NC}"
echo ""

# 檢查依賴
echo -e "${YELLOW}2. 檢查依賴工具...${NC}"

# 檢查並準備 yt-dlp
YTDLP_SOURCE="${PROJECT_NAME}/Resources/yt-dlp"
if [ ! -f "$YTDLP_SOURCE" ]; then
    echo -e "${YELLOW}⚠ Resources 中沒有 yt-dlp，嘗試從系統複製...${NC}"
    if command -v yt-dlp &> /dev/null; then
        mkdir -p "${PROJECT_NAME}/Resources"
        cp "$(which yt-dlp)" "$YTDLP_SOURCE"
        chmod +x "$YTDLP_SOURCE"
        echo -e "${GREEN}✓ 已複製 yt-dlp 到 Resources${NC}"
    else
        echo -e "${RED}✗ yt-dlp 未安裝，請運行: brew install yt-dlp${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ yt-dlp 已存在: $YTDLP_SOURCE ($(du -h "$YTDLP_SOURCE" | cut -f1))${NC}"
fi

# 檢查 ffmpeg
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}✗ ffmpeg 未安裝${NC}"
    echo "請運行: brew install ffmpeg"
    exit 1
fi
echo -e "${GREEN}✓ ffmpeg 已安裝: $(which ffmpeg)${NC}"
echo ""

# 構建應用
echo -e "${YELLOW}3. 構建 Release 版本...${NC}"
xcodebuild clean build \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 構建成功${NC}"
else
    echo -e "${RED}✗ 構建失敗${NC}"
    exit 1
fi
echo ""

# 查找 .app 文件
APP_PATH="$BUILD_DIR/DerivedData/Build/Products/$CONFIGURATION/${PROJECT_NAME}.app"

if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}✗ 找不到應用程序: $APP_PATH${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 找到應用: $APP_PATH${NC}"

# 驗證 yt-dlp 是否在 App Bundle 中
BUNDLED_YTDLP="$APP_PATH/Contents/Resources/yt-dlp"
if [ -f "$BUNDLED_YTDLP" ]; then
    echo -e "${GREEN}✓ yt-dlp 已打包到 App 中 ($(du -h "$BUNDLED_YTDLP" | cut -f1))${NC}"
    chmod +x "$BUNDLED_YTDLP"
else
    echo -e "${YELLOW}⚠ yt-dlp 未在 App 中，手動複製...${NC}"
    mkdir -p "$APP_PATH/Contents/Resources"
    cp "$YTDLP_SOURCE" "$BUNDLED_YTDLP"
    chmod +x "$BUNDLED_YTDLP"
    echo -e "${GREEN}✓ 已手動添加 yt-dlp${NC}"
fi
echo ""

# 創建分發目錄
echo -e "${YELLOW}4. 準備分發文件...${NC}"
DIST_DIR="$BUILD_DIR/Distribution"
mkdir -p "$DIST_DIR"

# 複製應用
cp -R "$APP_PATH" "$DIST_DIR/"
echo -e "${GREEN}✓ 已複製應用到分發目錄${NC}"

# 複製依賴工具到 Resources
RESOURCES_DIR="$DIST_DIR/${PROJECT_NAME}.app/Contents/Resources"
mkdir -p "$RESOURCES_DIR"

echo -e "${YELLOW}5. 打包依賴工具...${NC}"

# 確保 yt-dlp 在分發目錄中
if [ ! -f "$RESOURCES_DIR/yt-dlp" ]; then
    if [ -f "$YTDLP_SOURCE" ]; then
        cp "$YTDLP_SOURCE" "$RESOURCES_DIR/yt-dlp"
        chmod +x "$RESOURCES_DIR/yt-dlp"
        echo -e "${GREEN}✓ 已打包 yt-dlp 到分發目錄${NC}"
    else
        echo -e "${RED}✗ 找不到 yt-dlp 源文件${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ yt-dlp 已在分發目錄中${NC}"
fi

# 複製 ffmpeg
FFMPEG_PATH=$(which ffmpeg)
if [ -f "$FFMPEG_PATH" ]; then
    cp "$FFMPEG_PATH" "$RESOURCES_DIR/ffmpeg"
    chmod +x "$RESOURCES_DIR/ffmpeg"
    echo -e "${GREEN}✓ 已打包 ffmpeg${NC}"
else
    echo -e "${YELLOW}⚠ ffmpeg 將依賴系統安裝${NC}"
fi

# 複製 ffprobe
FFPROBE_PATH=$(which ffprobe)
if [ -f "$FFPROBE_PATH" ]; then
    cp "$FFPROBE_PATH" "$RESOURCES_DIR/ffprobe"
    chmod +x "$RESOURCES_DIR/ffprobe"
    echo -e "${GREEN}✓ 已打包 ffprobe${NC}"
fi
echo ""

# 創建 README
echo -e "${YELLOW}6. 創建安裝說明...${NC}"
cat > "$DIST_DIR/README.txt" << 'EOF'
Musicget - YouTube 音樂/視頻下載器
=====================================

安裝步驟：
1. 將 Musicget.app 拖到應用程序文件夾
2. 首次運行時，右鍵點擊選擇"打開"
3. 確認打開未經驗證的應用

系統要求：
- macOS 12.0 或更高版本
- 網路連接

依賴工具（自動包含）：
- yt-dlp
- ffmpeg

使用說明：
- 輸入 YouTube URL
- 選擇音質或畫質
- 點擊下載

免責聲明：
本軟件僅供個人學習和研究使用。
用戶需遵守 YouTube 服務條款和當地法律法規。
下載受版權保護的內容可能違法。

支持：
GitHub: https://github.com/yourusername/musicget
Email: your@email.com

版本：1.0.0
EOF

echo -e "${GREEN}✓ 已創建 README.txt${NC}"
echo ""

# 創建 DMG
echo -e "${YELLOW}7. 創建 DMG 安裝包...${NC}"

# 創建臨時 DMG
TEMP_DMG="$BUILD_DIR/temp.dmg"
FINAL_DMG="$DMG_NAME"

# 刪除舊的 DMG
rm -f "$TEMP_DMG" "$FINAL_DMG"

# 計算需要的大小（應用大小 + 100MB 緩衝）
APP_SIZE=$(du -sm "$DIST_DIR" | cut -f1)
DMG_SIZE=$((APP_SIZE + 100))

# 創建 DMG
hdiutil create \
    -size ${DMG_SIZE}m \
    -fs HFS+ \
    -volname "$PROJECT_NAME" \
    -srcfolder "$DIST_DIR" \
    -format UDRW \
    "$TEMP_DMG"

# 掛載 DMG
MOUNT_DIR="/Volumes/$PROJECT_NAME"
hdiutil attach "$TEMP_DMG" -mountpoint "$MOUNT_DIR"

# 從應用中提取並設置 DMG 圖標
ICON_SOURCE="$PROJECT_DIR/Musicget/Assets.xcassets/AppIcon.icns"
APP_ICON_PATH="$DIST_DIR/$PROJECT_NAME.app/Contents/Resources/AppIcon.icns"

# 確保應用中有圖標
if [ -f "$ICON_SOURCE" ]; then
    mkdir -p "$DIST_DIR/$PROJECT_NAME.app/Contents/Resources"
    cp "$ICON_SOURCE" "$APP_ICON_PATH"
    echo -e "${GREEN}✓ 已複製圖標到應用${NC}"
fi

# 設置 DMG 圖標
if [ -f "$APP_ICON_PATH" ]; then
    # 複製圖標到 DMG
    cp "$APP_ICON_PATH" "$MOUNT_DIR/.VolumeIcon.icns"
    
    # 設置 DMG 使用自定義圖標
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_DIR" 2>/dev/null || true
    
    echo -e "${GREEN}✓ 已設置 DMG 圖標${NC}"
elif [ -f "$ICON_SOURCE" ]; then
    # 直接使用源圖標
    cp "$ICON_SOURCE" "$MOUNT_DIR/.VolumeIcon.icns"
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" 2>/dev/null || true
    SetFile -a C "$MOUNT_DIR" 2>/dev/null || true
    echo -e "${GREEN}✓ 已設置 DMG 圖標（使用源文件）${NC}"
else
    echo -e "${YELLOW}⚠ 未找到應用圖標，跳過 DMG 圖標設置${NC}"
fi

# 設置圖標位置（可選）
echo '
   tell application "Finder"
     tell disk "'$PROJECT_NAME'"
           open
           set current view of container window to icon view
           set toolbar visible of container window to false
           set statusbar visible of container window to false
           set the bounds of container window to {100, 100, 600, 400}
           set viewOptions to the icon view options of container window
           set arrangement of viewOptions to not arranged
           set icon size of viewOptions to 72
           update without registering applications
           delay 1
     end tell
   end tell
' | osascript || true

# 卸載
hdiutil detach "$MOUNT_DIR"

# 轉換為壓縮格式
hdiutil convert "$TEMP_DMG" \
    -format UDZO \
    -o "$FINAL_DMG"

# 清理臨時文件
rm "$TEMP_DMG"

echo -e "${GREEN}✓ DMG 創建成功: $FINAL_DMG${NC}"
echo ""

# 顯示文件信息
echo -e "${YELLOW}8. 打包完成！${NC}"
echo ""
echo "生成的文件："
echo "  📦 $FINAL_DMG"
ls -lh "$FINAL_DMG"
echo ""

# 計算校驗和
echo "文件校驗："
echo "  SHA256: $(shasum -a 256 "$FINAL_DMG" | cut -d' ' -f1)"
echo ""

# 使用說明
echo -e "${GREEN}=========================================="
echo "  打包完成！"
echo "==========================================${NC}"
echo ""
echo "分發方式："
echo "  1. 上傳到 GitHub Releases"
echo "  2. 通過網站分發"
echo "  3. 發送給測試用戶"
echo ""
echo -e "${YELLOW}注意：${NC}"
echo "  ⚠ 此應用不能上架 App Store"
echo "  ⚠ 用戶需要手動允許運行"
echo "  ⚠ 建議進行代碼簽名和公證"
echo ""
echo "代碼簽名（需要 Developer ID）："
echo "  codesign --deep --force --verify --verbose \\"
echo "    --sign \"Developer ID Application: Your Name\" \\"
echo "    Musicget.app"
echo ""
echo "公證（需要 Apple ID）："
echo "  xcrun notarytool submit $FINAL_DMG \\"
echo "    --apple-id \"your@email.com\" \\"
echo "    --password \"app-specific-password\" \\"
echo "    --team-id \"TEAM_ID\" \\"
echo "    --wait"
echo ""

exit 0
