//
//  AppSettings.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation
import SwiftUI
import Combine

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var maxConcurrentDownloads: Int {
        didSet {
            UserDefaults.standard.set(maxConcurrentDownloads, forKey: "maxConcurrentDownloads")
        }
    }
    
    @Published var downloadPath: String {
        didSet {
            UserDefaults.standard.set(downloadPath, forKey: "downloadPath")
            createDownloadDirectoryIfNeeded()
        }
    }
    
    @Published var autoOpenFile: Bool {
        didSet {
            UserDefaults.standard.set(autoOpenFile, forKey: "autoOpenFile")
        }
    }
    
    @Published var notifyOnComplete: Bool {
        didSet {
            UserDefaults.standard.set(notifyOnComplete, forKey: "notifyOnComplete")
        }
    }
    
    @Published var defaultMediaType: String {
        didSet {
            UserDefaults.standard.set(defaultMediaType, forKey: "defaultMediaType")
        }
    }
    
    @Published var defaultAudioQuality: String {
        didSet {
            UserDefaults.standard.set(defaultAudioQuality, forKey: "defaultAudioQuality")
        }
    }
    
    @Published var defaultVideoQuality: String {
        didSet {
            UserDefaults.standard.set(defaultVideoQuality, forKey: "defaultVideoQuality")
        }
    }
    
    private init() {
        // 從 UserDefaults 加載保存的值
        self.maxConcurrentDownloads = UserDefaults.standard.object(forKey: "maxConcurrentDownloads") as? Int ?? 3
        self.downloadPath = UserDefaults.standard.string(forKey: "downloadPath") ?? NSHomeDirectory() + "/Downloads/Musicget"
        self.autoOpenFile = UserDefaults.standard.bool(forKey: "autoOpenFile")
        self.notifyOnComplete = UserDefaults.standard.object(forKey: "notifyOnComplete") as? Bool ?? true
        self.defaultMediaType = UserDefaults.standard.string(forKey: "defaultMediaType") ?? MediaType.video.rawValue
        self.defaultAudioQuality = UserDefaults.standard.string(forKey: "defaultAudioQuality") ?? "320 kbps"
        self.defaultVideoQuality = UserDefaults.standard.string(forKey: "defaultVideoQuality") ?? "1080p"
        
        // 確保下載目錄存在
        createDownloadDirectoryIfNeeded()
    }
    
    func createDownloadDirectoryIfNeeded() {
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: downloadPath) {
            try? fileManager.createDirectory(atPath: downloadPath, withIntermediateDirectories: true)
        }
    }
    
    var downloadURL: URL {
        URL(fileURLWithPath: downloadPath)
    }
}
