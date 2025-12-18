#!/bin/bash

# Musicget 打包腳本 - 包含 yt-dlp
# 自動將 yt-dlp 打包到應用中

set -e

echo "=========================================="
echo "  Musicget 打包腳本（含 yt-dlp）"
echo "=========================================="
echo ""

# 配置
PROJECT_NAME="Musicget"
SCHEME="Musicget"
CONFIGURATION="Release"
BUILD_DIR="build"
DMG_NAME="${PROJECT_NAME}.dmg"

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. 清理舊構建
echo -e "${YELLOW}1. 清理舊構建...${NC}"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
echo -e "${GREEN}✓ 清理完成${NC}"
echo ""

# 2. 確保 yt-dlp 存在於 Resources
echo -e "${YELLOW}2. 檢查 yt-dlp...${NC}"
YTDLP_SOURCE="${PROJECT_NAME}/Resources/yt-dlp"

if [ ! -f "$YTDLP_SOURCE" ]; then
    echo -e "${YELLOW}⚠ Resources 中沒有 yt-dlp，嘗試從系統複製...${NC}"
    
    if command -v yt-dlp &> /dev/null; then
        mkdir -p "${PROJECT_NAME}/Resources"
        cp "$(which yt-dlp)" "$YTDLP_SOURCE"
        chmod +x "$YTDLP_SOURCE"
        echo -e "${GREEN}✓ 已複製 yt-dlp 到 Resources${NC}"
    else
        echo -e "${RED}✗ 找不到 yt-dlp，請先安裝: brew install yt-dlp${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ 找到 yt-dlp: $YTDLP_SOURCE${NC}"
    echo "   大小: $(du -h "$YTDLP_SOURCE" | cut -f1)"
    echo "   類型: $(file "$YTDLP_SOURCE" | cut -d: -f2)"
fi
echo ""

# 3. 構建應用
echo -e "${YELLOW}3. 構建 Release 版本...${NC}"
xcodebuild clean build \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_REQUIRED=NO

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 構建成功${NC}"
else
    echo -e "${RED}✗ 構建失敗${NC}"
    exit 1
fi
echo ""

# 4. 找到構建的 App
APP_PATH="$BUILD_DIR/DerivedData/Build/Products/$CONFIGURATION/${PROJECT_NAME}.app"

if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}✗ 找不到 App: $APP_PATH${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 找到 App: $APP_PATH${NC}"
echo ""

# 5. 驗證 yt-dlp 是否在 App Bundle 中
echo -e "${YELLOW}4. 驗證 yt-dlp 打包...${NC}"
BUNDLED_YTDLP="$APP_PATH/Contents/Resources/yt-dlp"

if [ -f "$BUNDLED_YTDLP" ]; then
    echo -e "${GREEN}✓ yt-dlp 已打包到 App 中${NC}"
    echo "   位置: $BUNDLED_YTDLP"
    echo "   大小: $(du -h "$BUNDLED_YTDLP" | cut -f1)"
    
    # 確保可執行
    chmod +x "$BUNDLED_YTDLP"
    echo -e "${GREEN}✓ 已設置可執行權限${NC}"
else
    echo -e "${RED}✗ yt-dlp 未打包到 App 中${NC}"
    echo -e "${YELLOW}   嘗試手動複製...${NC}"
    
    mkdir -p "$APP_PATH/Contents/Resources"
    cp "$YTDLP_SOURCE" "$BUNDLED_YTDLP"
    chmod +x "$BUNDLED_YTDLP"
    
    if [ -f "$BUNDLED_YTDLP" ]; then
        echo -e "${GREEN}✓ 手動複製成功${NC}"
    else
        echo -e "${RED}✗ 複製失敗${NC}"
        exit 1
    fi
fi
echo ""

# 6. 準備分發目錄
echo -e "${YELLOW}5. 準備分發目錄...${NC}"
DIST_DIR="$BUILD_DIR/Distribution"
mkdir -p "$DIST_DIR"

# 複製 App
cp -R "$APP_PATH" "$DIST_DIR/"
echo -e "${GREEN}✓ 已複製 App 到分發目錄${NC}"

# 創建 README
cat > "$DIST_DIR/安裝說明.txt" << 'EOF'
Musicget - YouTube 音樂/視頻下載器
=====================================

📦 安裝步驟：
1. 將 Musicget.app 拖到「應用程式」資料夾
2. 首次打開時，右鍵點擊 → 選擇「打開」
3. 在彈出的警告中點擊「打開」

⚠️ 重要說明：
- 本應用已內建 yt-dlp，無需額外安裝
- 需要網路連接才能下載
- 首次使用可能需要允許網路訪問權限

💡 使用方法：
1. 貼上 YouTube 連結
2. 選擇音質或畫質
3. 點擊「開始下載」
4. 等待下載完成

📋 系統需求：
- macOS 14.0 或更新版本
- 約 50MB 可用空間

⚖️ 免責聲明：
本軟體僅供個人學習和研究使用
請遵守 YouTube 服務條款和當地法律
請勿下載受版權保護的內容

📧 支援：
如有問題，請訪問 GitHub Issues
https://github.com/yourusername/musicget/issues

版本：1.0.0
EOF

echo -e "${GREEN}✓ 已創建安裝說明${NC}"
echo ""

# 7. 創建 DMG
echo -e "${YELLOW}6. 創建 DMG 安裝包...${NC}"

# 刪除舊的 DMG
rm -f "$DMG_NAME"

# 創建 DMG
hdiutil create \
    -volname "$PROJECT_NAME" \
    -srcfolder "$DIST_DIR" \
    -ov \
    -format UDZO \
    "$DMG_NAME"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ DMG 創建成功${NC}"
else
    echo -e "${RED}✗ DMG 創建失敗${NC}"
    exit 1
fi
echo ""

# 8. 顯示結果
echo -e "${GREEN}=========================================="
echo "  ✅ 打包完成！"
echo "==========================================${NC}"
echo ""
echo "📦 生成的文件："
echo "   DMG: $(pwd)/$DMG_NAME"
echo "   大小: $(du -h "$DMG_NAME" | cut -f1)"
echo ""

# 驗證 DMG 中的 yt-dlp
echo -e "${YELLOW}7. 驗證 DMG 內容...${NC}"
MOUNT_POINT="/Volumes/$PROJECT_NAME"

# 掛載 DMG（靜默模式）
hdiutil attach "$DMG_NAME" -mountpoint "$MOUNT_POINT" -quiet

if [ -f "$MOUNT_POINT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" ]; then
    echo -e "${GREEN}✓ DMG 中包含 yt-dlp${NC}"
    echo "   大小: $(du -h "$MOUNT_POINT/$PROJECT_NAME.app/Contents/Resources/yt-dlp" | cut -f1)"
else
    echo -e "${RED}✗ DMG 中缺少 yt-dlp${NC}"
fi

# 卸載 DMG
hdiutil detach "$MOUNT_POINT" -quiet

echo ""
echo "📝 後續步驟："
echo "   1. 測試 DMG 安裝"
echo "   2. 驗證 yt-dlp 功能"
echo "   3. 準備發布"
echo ""
echo -e "${YELLOW}⚠️ 提醒：${NC}"
echo "   • App 未經簽名，用戶需要手動允許"
echo "   • 建議進行代碼簽名以提升信任度"
echo "   • 此應用不能上架 Mac App Store"
echo ""

exit 0
