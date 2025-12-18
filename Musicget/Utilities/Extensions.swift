//
//  Extensions.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation
import SwiftUI
import AppKit

// MARK: - String Extensions
extension String {
    func sanitizeForFilename() -> String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return self.components(separatedBy: invalidCharacters).joined(separator: "_")
    }
    
    func isValidYouTubeURL() -> Bool {
        for pattern in Constants.YouTube.urlPatterns {
            if self.range(of: pattern, options: .regularExpression) != nil {
                return true
            }
        }
        return false
    }
}

// MARK: - FileManager Extensions
extension FileManager {
    func fileSizeString(at url: URL) -> String? {
        guard let attributes = try? attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? Int64 else {
            return nil
        }
        
        return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    func createDirectoryIfNeeded(at url: URL) throws {
        if !fileExists(atPath: url.path) {
            try createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
}

// MARK: - Date Extensions
extension Date {
    func timeAgoDisplay() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - Double Extensions
extension Double {
    func formatAsPercentage() -> String {
        return String(format: "%.1f%%", self * 100)
    }
    
    func formatAsTime() -> String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Color Extensions
extension Color {
    static let customBackground = Color(nsColor: .controlBackgroundColor)
    static let customSecondary = Color(nsColor: .secondaryLabelColor)
}

// MARK: - View Extensions
extension View {
    // 簡化的圓角擴展，使用 SwiftUI 原生方法
    func cornerRadius(_ radius: CGFloat, corners: RectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

// 自定義 RectCorner 選項集
struct RectCorner: OptionSet, Sendable {
    let rawValue: Int
    
    static let topLeft = RectCorner(rawValue: 1 << 0)
    static let topRight = RectCorner(rawValue: 1 << 1)
    static let bottomLeft = RectCorner(rawValue: 1 << 2)
    static let bottomRight = RectCorner(rawValue: 1 << 3)
    
    static let allCorners: RectCorner = [.topLeft, .topRight, .bottomLeft, .bottomRight]
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: RectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let topLeft = rect.origin
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
        
        // 起始點
        if corners.contains(.topLeft) {
            path.move(to: CGPoint(x: topLeft.x + radius, y: topLeft.y))
        } else {
            path.move(to: topLeft)
        }
        
        // 上邊到右上角
        if corners.contains(.topRight) {
            path.addLine(to: CGPoint(x: topRight.x - radius, y: topRight.y))
            path.addQuadCurve(
                to: CGPoint(x: topRight.x, y: topRight.y + radius),
                control: topRight
            )
        } else {
            path.addLine(to: topRight)
        }
        
        // 右邊到右下角
        if corners.contains(.bottomRight) {
            path.addLine(to: CGPoint(x: bottomRight.x, y: bottomRight.y - radius))
            path.addQuadCurve(
                to: CGPoint(x: bottomRight.x - radius, y: bottomRight.y),
                control: bottomRight
            )
        } else {
            path.addLine(to: bottomRight)
        }
        
        // 下邊到左下角
        if corners.contains(.bottomLeft) {
            path.addLine(to: CGPoint(x: bottomLeft.x + radius, y: bottomLeft.y))
            path.addQuadCurve(
                to: CGPoint(x: bottomLeft.x, y: bottomLeft.y - radius),
                control: bottomLeft
            )
        } else {
            path.addLine(to: bottomLeft)
        }
        
        // 左邊到左上角
        if corners.contains(.topLeft) {
            path.addLine(to: CGPoint(x: topLeft.x, y: topLeft.y + radius))
            path.addQuadCurve(
                to: CGPoint(x: topLeft.x + radius, y: topLeft.y),
                control: topLeft
            )
        } else {
            path.addLine(to: topLeft)
        }
        
        path.closeSubpath()
        return path
    }
}
