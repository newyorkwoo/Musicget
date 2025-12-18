#!/bin/bash

echo "🔧 優化 Musicget 專案..."

# 1. 設置版本號
echo "📝 設置版本信息..."
/usr/libexec/PlistBuddy -c "Set :MARKETING_VERSION 1.0.0" Musicget.xcodeproj/project.pbxproj 2>/dev/null || echo "使用 Xcode 設置"

# 2. 優化資源
echo "🎨 檢查資源文件..."
find Musicget -name "*.png" -o -name "*.jpg" | while read file; do
    echo "  - $file"
done

# 3. 移除調試代碼
echo "🧹 檢查調試 print 語句..."
grep -r "print(" Musicget --include="*.swift" | wc -l | xargs echo "找到 print 語句數量:"

# 4. 檢查依賴
echo "📦 檢查系統依賴..."
echo "  - yt-dlp: $(which yt-dlp || echo '需要安裝')"
echo "  - ffmpeg: $(which ffmpeg || echo '需要安裝')"

# 5. 檢查 Entitlements
echo "🔐 檢查權限設置..."
if [ -f "Musicget/Musicget.entitlements" ]; then
    echo "  ✓ Entitlements 文件存在"
    plutil -p Musicget/Musicget.entitlements
else
    echo "  ⚠️  Entitlements 文件不存在"
fi

echo ""
echo "✅ 優化檢查完成！"
echo ""
echo "📋 建議："
echo "1. 移除不必要的 print 語句（Release 版本）"
echo "2. 添加 App 圖標"
echo "3. 設置正確的版本號"
echo "4. 測試 Release 構建"
echo "5. 創建 DMG 安裝包"
