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
