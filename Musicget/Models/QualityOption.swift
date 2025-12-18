//
//  QualityOption.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation

struct QualityOption: Identifiable, Hashable, Codable {
    let id: UUID
    let label: String
    let formatCode: String
    let type: MediaType
    
    init(label: String, formatCode: String, type: MediaType) {
        self.id = UUID()
        self.label = label
        self.formatCode = formatCode
        self.type = type
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(label)
        hasher.combine(formatCode)
        hasher.combine(type)
    }
    
    static func == (lhs: QualityOption, rhs: QualityOption) -> Bool {
        return lhs.label == rhs.label && 
               lhs.formatCode == rhs.formatCode && 
               lhs.type == rhs.type
    }
}

extension QualityOption {
    static let audioQualities = [
        QualityOption(label: "320 kbps", formatCode: "0", type: .audio),
        QualityOption(label: "256 kbps", formatCode: "256", type: .audio),
        QualityOption(label: "192 kbps", formatCode: "192", type: .audio),
        QualityOption(label: "128 kbps", formatCode: "128", type: .audio)
    ]
    
    static let videoQualities = [
        QualityOption(label: "2160p (4K)", formatCode: "2160", type: .video),
        QualityOption(label: "1440p (2K)", formatCode: "1440", type: .video),
        QualityOption(label: "1080p Premium", formatCode: "1080p", type: .video),
        QualityOption(label: "1080p", formatCode: "1080", type: .video),
        QualityOption(label: "720p (iPad/iPhone 推薦)", formatCode: "720-ios", type: .video),
        QualityOption(label: "720p", formatCode: "720", type: .video),
        QualityOption(label: "480p", formatCode: "480", type: .video),
        QualityOption(label: "360p", formatCode: "360", type: .video)
    ]
}
