//
//  Constants.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation

struct Constants {
    struct App {
        static let name = "Musicget"
        static let version = "1.0.0"
        static let bundleIdentifier = "com.musicget.app"
    }
    
    struct Download {
        static let defaultMaxConcurrent = 3
        static let minConcurrent = 1
        static let maxConcurrent = 5
        static let defaultOutputPath = NSHomeDirectory() + "/Downloads/Musicget"
    }
    
    struct YouTube {
        static let urlPatterns = [
            "youtube\\.com/watch\\?v=",
            "youtu\\.be/",
            "youtube\\.com/playlist\\?list=",
            "youtube\\.com/shorts/"
        ]
    }
    
    struct UI {
        static let minWindowWidth: CGFloat = 700
        static let minWindowHeight: CGFloat = 600
        static let playerWindowWidth: CGFloat = 500
        static let playerWindowHeight: CGFloat = 700
        static let settingsWindowWidth: CGFloat = 600
        static let settingsWindowHeight: CGFloat = 700
    }
}

/// 定位 yt-dlp 執行檔
enum YtDlpLocator {
    /// 優先使用 App 內附的 yt-dlp（隨 App 發佈、版本可控），系統安裝的版本僅作為備用
    static var path: String {
        let fm = FileManager.default

        if let bundled = Bundle.main.path(forResource: "yt-dlp", ofType: nil),
            fm.isExecutableFile(atPath: bundled)
        {
            return bundled
        }

        let systemPaths = [
            "/opt/homebrew/bin/yt-dlp",  // Apple Silicon Mac
            "/usr/local/bin/yt-dlp",  // Intel Mac
            "/opt/local/bin/yt-dlp",  // MacPorts
        ]
        if let found = systemPaths.first(where: { fm.isExecutableFile(atPath: $0) }) {
            return found
        }

        // 默認路徑（可能不存在，呼叫端會檢查並提示安裝）
        return "/opt/homebrew/bin/yt-dlp"
    }
}
