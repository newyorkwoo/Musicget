#!/bin/bash

# Musicget 開發環境安裝腳本
# 此腳本用於設置開發環境並安裝必要的依賴

set -e

echo "🎵 Musicget 開發環境安裝"
echo "=========================="
echo ""

# 檢查 Homebrew
if ! command -v brew &> /dev/null; then
    echo "❌ 未檢測到 Homebrew"
    echo "請先安裝 Homebrew: https://brew.sh"
    exit 1
fi

echo "✅ 已檢測到 Homebrew"

# 檢查 Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 未檢測到 Xcode"
    echo "請從 App Store 安裝 Xcode"
    exit 1
fi

echo "✅ 已檢測到 Xcode"

# 安裝 yt-dlp
echo ""
echo "📦 安裝 yt-dlp..."
if command -v yt-dlp &> /dev/null; then
    echo "✅ yt-dlp 已安裝"
    echo "   版本: $(yt-dlp --version)"
    
    read -p "是否更新到最新版本? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew upgrade yt-dlp
    fi
else
    brew install yt-dlp
    echo "✅ yt-dlp 安裝完成"
fi

# 下載 yt-dlp 到項目資源目錄
echo ""
echo "📥 下載 yt-dlp 二進制文件到項目..."
RESOURCES_DIR="Musicget/Resources"

if [ ! -d "$RESOURCES_DIR" ]; then
    mkdir -p "$RESOURCES_DIR"
fi

curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o "$RESOURCES_DIR/yt-dlp"
chmod +x "$RESOURCES_DIR/yt-dlp"
echo "✅ yt-dlp 二進制文件已下載"

# 創建下載目錄
echo ""
echo "📁 創建默認下載目錄..."
DOWNLOAD_DIR="$HOME/Downloads/Musicget"
if [ ! -d "$DOWNLOAD_DIR" ]; then
    mkdir -p "$DOWNLOAD_DIR"
    echo "✅ 已創建: $DOWNLOAD_DIR"
else
    echo "✅ 目錄已存在: $DOWNLOAD_DIR"
fi

# 驗證項目結構
echo ""
echo "🔍 驗證項目結構..."
REQUIRED_DIRS=(
    "Musicget/Models"
    "Musicget/ViewModels"
    "Musicget/Views"
    "Musicget/Services"
    "Musicget/Utilities"
    "Musicget/Resources"
)

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "✅ $dir"
    else
        echo "⚠️  $dir 不存在，正在創建..."
        mkdir -p "$dir"
    fi
done

# 檢查 Swift 文件
echo ""
echo "📝 檢查關鍵文件..."
KEY_FILES=(
    "Musicget/MusicgetApp.swift"
    "Musicget/Models/DownloadItem.swift"
    "Musicget/ViewModels/DownloadManager.swift"
    "Musicget/Views/MainView.swift"
    "Musicget/Services/YouTubeService.swift"
)

for file in "${KEY_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file 缺失"
    fi
done

# 完成
echo ""
echo "=========================="
echo "🎉 安裝完成！"
echo ""
echo "下一步："
echo "1. 在 Xcode 中打開 Musicget.xcodeproj"
echo "2. 在 Build Phases → Copy Bundle Resources 中添加 yt-dlp"
echo "3. 編譯並運行項目 (⌘R)"
echo ""
echo "提示："
echo "- 默認下載位置: $DOWNLOAD_DIR"
echo "- yt-dlp 版本: $(yt-dlp --version)"
echo ""
echo "如有問題，請查看 README.md 或提交 Issue"
echo "=========================="
