//
//  VideoInfo.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation

struct FormatInfo: Codable, Sendable {
    let formatId: String
    let ext: String?
    let height: Int?
    let width: Int?
    let abr: Double?
    let vcodec: String?
    let acodec: String?
    let filesize: Int?
    let vbr: Double?
    let tbr: Double?
    
    enum CodingKeys: String, CodingKey {
        case formatId = "format_id"
        case ext
        case height
        case width
        case abr
        case vcodec
        case acodec
        case filesize
        case vbr
        case tbr
    }
}

struct VideoInfo: Codable, Sendable {
    let title: String
    let uploader: String?
    let duration: Int?
    let thumbnail: String?
    let description: String?
    let viewCount: Int?
    let likeCount: Int?
    let formats: [FormatInfo]?
    
    enum CodingKeys: String, CodingKey {
        case title
        case uploader
        case duration
        case thumbnail
        case description
        case viewCount = "view_count"
        case likeCount = "like_count"
        case formats
    }
    
    var durationFormatted: String? {
        guard let duration = duration else { return nil }
        let minutes = duration / 60
        let seconds = duration % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    // 獲取可用的視頻品質
    func getAvailableVideoQualities() -> [QualityOption] {
        guard let formats = formats else { return QualityOption.videoQualities }
        
        var availableQualities: [QualityOption] = []
        let standardQualities = [2160, 1440, 1080, 720, 480, 360]
        
        // 檢查是否有 Premium 1080p (高比特率的 1080p，通常是 vp9 編碼)
        let has1080pPremium = formats.contains { format in
            if let height = format.height,
               let vcodec = format.vcodec,
               vcodec != "none",
               height >= 1030 && height <= 1130 {
                // Premium 格式通常有更高的比特率
                if let tbr = format.tbr {
                    return tbr > 3000 // Premium 1080p 通常 > 3Mbps
                } else if let vbr = format.vbr {
                    return vbr > 2500
                }
                // 或者檢查是否為 vp9 編碼
                return vcodec.contains("vp9") || vcodec.contains("vp09")
            }
            return false
        }
        
        for quality in standardQualities {
            // 檢查是否有該品質的視頻格式
            if formats.contains(where: { format in
                if let height = format.height,
                   let vcodec = format.vcodec,
                   vcodec != "none" {
                    return height >= quality - 50 && height <= quality + 50
                }
                return false
            }) {
                let label: String
                switch quality {
                case 2160: label = "2160p (4K)"
                case 1440: label = "1440p (2K)"
                case 1080:
                    // 如果有 Premium 版本，先添加 Premium
                    if has1080pPremium {
                        availableQualities.append(QualityOption(label: "1080p Premium", formatCode: "1080p", type: .video))
                    }
                    label = "1080p"
                case 720:
                    // 720p 時添加 iOS 優化版本
                    availableQualities.append(QualityOption(label: "720p (iPad/iPhone 推薦)", formatCode: "720-ios", type: .video))
                    label = "720p"
                default: label = "\(quality)p"
                }
                availableQualities.append(QualityOption(label: label, formatCode: "\(quality)", type: .video))
            }
        }
        
        return availableQualities.isEmpty ? QualityOption.videoQualities : availableQualities
    }
    
    // 獲取可用的音頻品質
    func getAvailableAudioQualities() -> [QualityOption] {
        guard let formats = formats else { return QualityOption.audioQualities }
        
        var availableQualities: [QualityOption] = []
        var maxBitrate: Double = 0
        
        // 找出最高音頻比特率
        for format in formats {
            if let acodec = format.acodec, acodec != "none",
               let abr = format.abr {
                maxBitrate = max(maxBitrate, abr)
            }
        }
        
        // 根據最高比特率決定可用品質
        if maxBitrate >= 256 {
            availableQualities.append(QualityOption(label: "320 kbps", formatCode: "0", type: .audio))
            availableQualities.append(QualityOption(label: "256 kbps", formatCode: "256", type: .audio))
        }
        if maxBitrate >= 192 {
            availableQualities.append(QualityOption(label: "192 kbps", formatCode: "192", type: .audio))
        }
        if maxBitrate >= 128 {
            availableQualities.append(QualityOption(label: "128 kbps", formatCode: "128", type: .audio))
        }
        
        return availableQualities.isEmpty ? QualityOption.audioQualities : availableQualities
    }
}
