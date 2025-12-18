#!/bin/bash

# Musicget yt-dlp 打包狀態檢查腳本

echo "=========================================="
echo "  Musicget yt-dlp 打包狀態檢查"
echo "=========================================="
echo ""

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PASS=0
FAIL=0

# 1. 檢查 yt-dlp 源文件
echo "1. 檢查 Resources 中的 yt-dlp..."
YTDLP_SOURCE="Musicget/Resources/yt-dlp"

if [ -f "$YTDLP_SOURCE" ]; then
    echo -e "   ${GREEN}✓ yt-dlp 存在${NC}"
    echo "     位置: $YTDLP_SOURCE"
    echo "     大小: $(du -h "$YTDLP_SOURCE" | cut -f1)"
    
    # 檢查類型
    FILE_TYPE=$(file "$YTDLP_SOURCE")
    if [[ $FILE_TYPE == *"universal binary"* ]]; then
        echo -e "     ${GREEN}✓ Universal Binary (支持 Intel + Apple Silicon)${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "     ${YELLOW}⚠ 不是 Universal Binary${NC}"
        echo "       類型: $FILE_TYPE"
        FAIL=$((FAIL + 1))
    fi
    
    # 檢查可執行權限
    if [ -x "$YTDLP_SOURCE" ]; then
        echo -e "     ${GREEN}✓ 有可執行權限${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "     ${RED}✗ 沒有可執行權限${NC}"
        echo "       修復: chmod +x $YTDLP_SOURCE"
        FAIL=$((FAIL + 1))
    fi
    
    # 測試執行
    if "$YTDLP_SOURCE" --version &> /dev/null; then
        VERSION=$("$YTDLP_SOURCE" --version)
        echo -e "     ${GREEN}✓ 可以執行 (版本: $VERSION)${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "     ${RED}✗ 無法執行${NC}"
        FAIL=$((FAIL + 1))
    fi
else
    echo -e "   ${RED}✗ yt-dlp 不存在${NC}"
    echo "     預期位置: $YTDLP_SOURCE"
    echo "     修復方法:"
    echo "       1. brew install yt-dlp"
    echo "       2. cp \$(which yt-dlp) $YTDLP_SOURCE"
    echo "       3. chmod +x $YTDLP_SOURCE"
    FAIL=$((FAIL + 3))
fi
echo ""

# 2. 檢查 Xcode 項目配置
echo "2. 檢查 Xcode 項目..."
if [ -f "Musicget.xcodeproj/project.pbxproj" ]; then
    echo -e "   ${GREEN}✓ 項目文件存在${NC}"
    
    # 檢查 yt-dlp 是否在項目中
    if grep -q "yt-dlp" "Musicget.xcodeproj/project.pbxproj"; then
        echo -e "   ${GREEN}✓ yt-dlp 已添加到項目${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "   ${YELLOW}⚠ yt-dlp 可能未添加到項目${NC}"
        echo "     請在 Xcode 中檢查"
        FAIL=$((FAIL + 1))
    fi
else
    echo -e "   ${RED}✗ 找不到項目文件${NC}"
    FAIL=$((FAIL + 1))
fi
echo ""

# 3. 檢查代碼引用
echo "3. 檢查代碼中的 yt-dlp 引用..."
if [ -f "Musicget/Services/YouTubeService.swift" ]; then
    echo -e "   ${GREEN}✓ YouTubeService.swift 存在${NC}"
    
    # 檢查是否有 Bundle 路徑查找
    if grep -q "Bundle.main.path.*yt-dlp" "Musicget/Services/YouTubeService.swift"; then
        echo -e "   ${GREEN}✓ 代碼已配置 Bundle 路徑查找${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "   ${YELLOW}⚠ 代碼可能未配置 Bundle 路徑${NC}"
        FAIL=$((FAIL + 1))
    fi
else
    echo -e "   ${RED}✗ YouTubeService.swift 不存在${NC}"
    FAIL=$((FAIL + 1))
fi
echo ""

# 4. 檢查打包腳本
echo "4. 檢查打包腳本..."
SCRIPTS=("build_distribution.sh" "package_with_ytdlp.sh")
for script in "${SCRIPTS[@]}"; do
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            echo -e "   ${GREEN}✓ $script (可執行)${NC}"
            PASS=$((PASS + 1))
        else
            echo -e "   ${YELLOW}⚠ $script (不可執行)${NC}"
            echo "     修復: chmod +x $script"
            FAIL=$((FAIL + 1))
        fi
    else
        echo -e "   ${RED}✗ $script (不存在)${NC}"
        FAIL=$((FAIL + 1))
    fi
done
echo ""

# 5. 檢查已構建的 App
echo "5. 檢查已構建的 App..."
APP_PATHS=(
    "build/DerivedData/Build/Products/Release/Musicget.app"
    "DerivedData/Build/Products/Release/Musicget.app"
)

APP_FOUND=false
for app_path in "${APP_PATHS[@]}"; do
    if [ -d "$app_path" ]; then
        APP_FOUND=true
        echo -e "   ${GREEN}✓ 找到 App: $app_path${NC}"
        
        BUNDLED_YTDLP="$app_path/Contents/Resources/yt-dlp"
        if [ -f "$BUNDLED_YTDLP" ]; then
            echo -e "   ${GREEN}✓ App 中包含 yt-dlp${NC}"
            echo "     大小: $(du -h "$BUNDLED_YTDLP" | cut -f1)"
            
            if [ -x "$BUNDLED_YTDLP" ]; then
                echo -e "     ${GREEN}✓ 有可執行權限${NC}"
                PASS=$((PASS + 2))
            else
                echo -e "     ${RED}✗ 沒有可執行權限${NC}"
                FAIL=$((FAIL + 1))
            fi
        else
            echo -e "   ${RED}✗ App 中缺少 yt-dlp${NC}"
            FAIL=$((FAIL + 1))
        fi
        break
    fi
done

if [ "$APP_FOUND" = false ]; then
    echo -e "   ${YELLOW}⚠ 尚未構建 App（這是正常的）${NC}"
    echo "     運行打包腳本後會生成"
fi
echo ""

# 6. 檢查 DMG
echo "6. 檢查 DMG 安裝包..."
if [ -f "Musicget.dmg" ]; then
    echo -e "   ${GREEN}✓ DMG 存在${NC}"
    echo "     大小: $(du -h Musicget.dmg | cut -f1)"
    
    # 嘗試掛載並檢查
    MOUNT_POINT="/Volumes/Musicget"
    if hdiutil attach "Musicget.dmg" -mountpoint "$MOUNT_POINT" -quiet 2>/dev/null; then
        if [ -f "$MOUNT_POINT/Musicget.app/Contents/Resources/yt-dlp" ]; then
            echo -e "   ${GREEN}✓ DMG 中包含 yt-dlp${NC}"
            echo "     大小: $(du -h "$MOUNT_POINT/Musicget.app/Contents/Resources/yt-dlp" | cut -f1)"
            PASS=$((PASS + 1))
        else
            echo -e "   ${RED}✗ DMG 中缺少 yt-dlp${NC}"
            FAIL=$((FAIL + 1))
        fi
        hdiutil detach "$MOUNT_POINT" -quiet 2>/dev/null
    else
        echo -e "   ${YELLOW}⚠ 無法掛載 DMG 進行檢查${NC}"
    fi
else
    echo -e "   ${YELLOW}⚠ DMG 尚未生成（這是正常的）${NC}"
    echo "     運行打包腳本後會生成"
fi
echo ""

# 總結
echo "=========================================="
echo "  檢查結果"
echo "=========================================="
echo ""

TOTAL=$((PASS + FAIL))
if [ $TOTAL -gt 0 ]; then
    SUCCESS_RATE=$((PASS * 100 / TOTAL))
    echo "通過: $PASS/$TOTAL ($SUCCESS_RATE%)"
    
    if [ $FAIL -eq 0 ]; then
        echo -e "${GREEN}✅ 所有檢查都通過！可以開始打包。${NC}"
        echo ""
        echo "下一步："
        echo "  ./build_distribution.sh"
        exit 0
    elif [ $SUCCESS_RATE -ge 80 ]; then
        echo -e "${YELLOW}⚠️ 大部分檢查通過，但有些需要注意的問題。${NC}"
        exit 1
    else
        echo -e "${RED}❌ 發現多個問題，請先修復再打包。${NC}"
        exit 1
    fi
else
    echo -e "${YELLOW}⚠️ 無法進行完整檢查${NC}"
    exit 1
fi
