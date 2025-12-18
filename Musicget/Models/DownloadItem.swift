//
//  DownloadItem.swift  
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation
import Combine

enum DownloadStatus: Equatable, Codable {
    case waiting
    case fetchingInfo
    case downloading(progress: Double, speed: String, eta: String)
    case paused(progress: Double)
    case completed(path: URL)
    case failed(error: String)
    case cancelled
    
    static func == (lhs: DownloadStatus, rhs: DownloadStatus) -> Bool {
        switch (lhs, rhs) {
        case (.waiting, .waiting),
             (.fetchingInfo, .fetchingInfo),
             (.cancelled, .cancelled):
            return true
        case (.downloading(let lp, let ls, let le), .downloading(let rp, let rs, let re)):
            return lp == rp && ls == rs && le == re
        case (.paused(let lp), .paused(let rp)):
            return lp == rp
        case (.completed(let lpath), .completed(let rpath)):
            return lpath == rpath
        case (.failed(let lerr), .failed(let rerr)):
            return lerr == rerr
        default:
            return false
        }
    }
}

enum MediaType: String, Codable {
    case audio
    case video
}

class DownloadItem: Identifiable, ObservableObject {
    let id: UUID
    let url: String
    @Published var title: String
    @Published var author: String?
    @Published var duration: String?
    @Published var thumbnail: String?
    @Published var status: DownloadStatus
    @Published var outputPath: URL?
    @Published var fileSize: String?
    
    let quality: QualityOption
    let mediaType: MediaType
    var processID: Int32?
    var addedDate: Date
    
    init(url: String, quality: QualityOption, mediaType: MediaType, id: UUID? = nil) {
        self.id = id ?? UUID()
        self.url = url
        self.title = "正在獲取信息..."
        self.quality = quality
        self.mediaType = mediaType
        self.status = .waiting
        self.addedDate = Date()
    }
    
    // 用於持久化的簡化版本
    struct Snapshot: Codable {
        let id: UUID
        let url: String
        let title: String
        let author: String?
        let duration: String?
        let thumbnail: String?
        let status: DownloadStatus
        let outputPath: URL?
        let fileSize: String?
        let quality: QualityOption
        let mediaType: MediaType
        let addedDate: Date
    }
    
    func toSnapshot() -> Snapshot {
        return Snapshot(
            id: id,
            url: url,
            title: title,
            author: author,
            duration: duration,
            thumbnail: thumbnail,
            status: status,
            outputPath: outputPath,
            fileSize: fileSize,
            quality: quality,
            mediaType: mediaType,
            addedDate: addedDate
        )
    }
    
    static func fromSnapshot(_ snapshot: Snapshot) -> DownloadItem {
        let item = DownloadItem(
            url: snapshot.url,
            quality: snapshot.quality,
            mediaType: snapshot.mediaType,
            id: snapshot.id  // 使用保存的 ID
        )
        
        // 恢復所有屬性
        item.title = snapshot.title
        item.author = snapshot.author
        item.duration = snapshot.duration
        item.thumbnail = snapshot.thumbnail
        item.status = snapshot.status
        item.outputPath = snapshot.outputPath
        item.fileSize = snapshot.fileSize
        item.addedDate = snapshot.addedDate
        
        print("📦 恢復項目: \(item.title)")
        print("   ID: \(item.id)")
        if case .completed(let url) = item.status {
            print("   文件: \(url.lastPathComponent)")
        }
        
        return item
    }
}
