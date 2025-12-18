#!/bin/bash

echo "🚀 開始構建 Musicget Release 版本..."

# 清理之前的構建
echo "📦 清理舊構建..."
xcodebuild clean -project Musicget.xcodeproj -scheme Musicget -configuration Release

# 構建 Release 版本
echo "🔨 構建 Release..."
xcodebuild -project Musicget.xcodeproj \
    -scheme Musicget \
    -configuration Release \
    -derivedDataPath ./DerivedData \
    build

if [ $? -eq 0 ]; then
    echo "✅ 構建成功！"
    
    # 顯示 App 位置
    APP_PATH="./DerivedData/Build/Products/Release/Musicget.app"
    
    if [ -d "$APP_PATH" ]; then
        echo ""
        echo "📍 App 位置: $APP_PATH"
        echo "📊 App 大小: $(du -sh "$APP_PATH" | cut -f1)"
        
        # 創建 DMG
        echo ""
        echo "💿 創建 DMG 安裝包..."
        
        # 創建臨時目錄
        mkdir -p ./Release
        
        # 複製 App
        cp -R "$APP_PATH" ./Release/
        
        # 創建 DMG
        hdiutil create -volname "Musicget" \
            -srcfolder ./Release \
            -ov -format UDZO \
            Musicget.dmg
        
        if [ $? -eq 0 ]; then
            echo "✅ DMG 創建成功！"
            echo "📦 安裝包: $(pwd)/Musicget.dmg"
            echo "📊 DMG 大小: $(du -sh Musicget.dmg | cut -f1)"
        fi
        
        # 清理臨時目錄
        rm -rf ./Release
        
        echo ""
        echo "🎉 構建完成！"
        echo ""
        echo "📝 安裝說明："
        echo "1. 雙擊打開 Musicget.dmg"
        echo "2. 將 Musicget.app 拖到應用程序文件夾"
        echo "3. 首次運行可能需要右鍵 -> 打開"
        
    else
        echo "❌ 找不到構建的 App"
    fi
else
    echo "❌ 構建失敗"
    exit 1
fi
