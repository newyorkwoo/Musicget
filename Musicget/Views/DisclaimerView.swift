//
//  DisclaimerView.swift
//  Musicget
//
//  Created on 2025/12/11.
//

import SwiftUI

struct DisclaimerView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasAcceptedDisclaimer") private var hasAcceptedDisclaimer = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 標題
            VStack(spacing: 15) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("重要法律聲明")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("使用前請仔細閱讀")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            
            Divider()
            
            // 內容
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 僅供學習使用
                    DisclaimerSection(
                        icon: "book.fill",
                        iconColor: .blue,
                        title: "僅供學習使用",
                        items: [
                            "本軟件僅供個人學習、研究和教育用途",
                            "不得用於任何商業目的",
                            "不得用於大規模分發"
                        ]
                    )
                    
                    // 尊重版權
                    DisclaimerSection(
                        icon: "c.circle.fill",
                        iconColor: .purple,
                        title: "尊重版權",
                        items: [
                            "下載受版權保護的內容可能違法",
                            "用戶需遵守當地版權法律",
                            "建議僅下載公共領域或授權內容"
                        ]
                    )
                    
                    // YouTube 服務條款
                    DisclaimerSection(
                        icon: "play.circle.fill",
                        iconColor: .red,
                        title: "YouTube 服務條款",
                        items: [
                            "YouTube 禁止未經授權下載內容",
                            "使用本軟件可能違反 YouTube 服務條款",
                            "用戶需自行承擔相關風險"
                        ]
                    )
                    
                    // 責任限制
                    DisclaimerSection(
                        icon: "shield.fill",
                        iconColor: .orange,
                        title: "責任限制",
                        items: [
                            "開發者不對用戶行為承擔任何責任",
                            "用戶需自行承擔使用風險",
                            "因侵權產生的法律責任由用戶承擔"
                        ]
                    )
                    
                    // 合法使用
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("合法使用示例")
                                .font(.headline)
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            LegalUseItem(text: "下載自己創作的內容", isLegal: true)
                            LegalUseItem(text: "下載公共領域內容", isLegal: true)
                            LegalUseItem(text: "教育和研究目的", isLegal: true)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(10)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                            Text("禁止行為")
                                .font(.headline)
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            LegalUseItem(text: "下載受版權保護的內容", isLegal: false)
                            LegalUseItem(text: "用於商業目的", isLegal: false)
                            LegalUseItem(text: "批量下載並分發", isLegal: false)
                        }
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
                    
                    // 完整聲明
                    VStack(alignment: .leading, spacing: 10) {
                        Text("完整法律聲明")
                            .font(.headline)
                        
                        Text("詳細的免責聲明和使用條款請參閱 DISCLAIMER.md 文件")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Button("查看完整聲明") {
                            if let url = Bundle.main.url(forResource: "DISCLAIMER", withExtension: "md") {
                                NSWorkspace.shared.open(url)
                            }
                        }
                        .buttonStyle(.link)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                }
                .padding()
            }
            
            Divider()
            
            // 底部按鈕
            VStack(spacing: 15) {
                Text("使用本軟件即表示您同意以上所有條款")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 15) {
                    Button("不同意") {
                        NSApplication.shared.terminate(nil)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    
                    Button("我已閱讀並同意") {
                        hasAcceptedDisclaimer = true
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
        }
        .frame(width: 700, height: 800)
    }
}

struct DisclaimerSection: View {
    let icon: String
    let iconColor: Color
    let title: String
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.headline)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(item)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}

struct LegalUseItem: View {
    let text: String
    let isLegal: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isLegal ? "checkmark" : "xmark")
                .foregroundColor(isLegal ? .green : .red)
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    DisclaimerView()
}
