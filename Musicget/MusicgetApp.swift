//
//  MusicgetApp.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import SwiftUI
import UserNotifications

@main
struct MusicgetApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            MainView()
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("關於 Musicget") {
                    NSApplication.shared.orderFrontStandardAboutPanel(
                        options: [
                            NSApplication.AboutPanelOptionKey.applicationName: "Musicget",
                            NSApplication.AboutPanelOptionKey.applicationVersion: "1.0.0",
                            NSApplication.AboutPanelOptionKey(rawValue: "Copyright"): "© 2025"
                        ]
                    )
                }
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 清除 yt-dlp 的隔離屬性
        removeQuarantineAttribute()
        
        // 請求通知權限（macOS 可能不支持，所以忽略錯誤）
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted {
                print("✅ 通知權限已授予")
            } else {
                // macOS 上通知可能不需要權限，或者用戶拒絕了
                print("ℹ️ 通知權限未授予或不需要")
            }
        }
        
        // 設置應用程序樣式
        if #available(macOS 11.0, *) {
            NSApplication.shared.appearance = NSAppearance(named: .aqua)
        }
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    private func removeQuarantineAttribute() {
        // Bundle 內的 yt-dlp 在構建時已設置好權限，無需再處理
        // 系統安裝的 yt-dlp 也不需要修改權限
    }
}
