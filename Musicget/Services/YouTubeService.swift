//
//  YouTubeService.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation

class YouTubeService {
    static let shared = YouTubeService()
    
    private var ytDlpPath: String {
        // 優先使用系統安裝的 yt-dlp（避免權限問題）
        let systemPaths = [
            "/opt/homebrew/bin/yt-dlp",  // Apple Silicon Mac
            "/usr/local/bin/yt-dlp",     // Intel Mac
            "/opt/local/bin/yt-dlp"      // MacPorts
        ]
        
        for path in systemPaths {
            if FileManager.default.fileExists(atPath: path) {
                print("✓ 找到 yt-dlp: \(path)")
                return path
            }
        }
        
        // 最後才嘗試使用 bundle 中的版本
        if let path = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
            print("✓ 使用 Bundle yt-dlp: \(path)")
            return path
        }
        
        // 默認路徑
        print("⚠️ 使用默認路徑（可能不存在）: /opt/homebrew/bin/yt-dlp")
        return "/opt/homebrew/bin/yt-dlp"
    }
    
    private init() {
        setupExecutablePermissions()
    }
    
    private func setupExecutablePermissions() {
        // Bundle 內的 yt-dlp 在構建時已設置好權限
        // 系統安裝的 yt-dlp 也不需要修改權限
    }
    
    func fetchVideoInfo(url: String, completion: @escaping (Result<VideoInfo, Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            print("📹 開始獲取視頻信息: \(url)")
            
            // 驗證 yt-dlp 路徑
            let fm = FileManager.default
            if !fm.fileExists(atPath: self.ytDlpPath) {
                print("❌ yt-dlp 不存在: \(self.ytDlpPath)")
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "YouTubeService", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "找不到 yt-dlp。請確認已安裝：brew install yt-dlp\n路徑：\(self.ytDlpPath)"])))
                }
                return
            }
            
            print("✓ 使用 yt-dlp: \(self.ytDlpPath)")
            
            let process = Process()
            process.executableURL = URL(fileURLWithPath: self.ytDlpPath)
            process.arguments = [
                "--dump-json",
                "--no-playlist",
                "--no-warnings",
                "--quiet",
                url
            ]
            
            print("🔧 執行命令: \(self.ytDlpPath) \(process.arguments?.joined(separator: " ") ?? "")")
            
            let pipe = Pipe()
            let errorPipe = Pipe()
            process.standardOutput = pipe
            process.standardError = errorPipe
            
            // 設置環境變量以避免權限問題
            var environment = ProcessInfo.processInfo.environment
            environment["PYTHONHOME"] = ""
            environment["PYTHONPATH"] = ""
            process.environment = environment
            
            // 用於收集輸出
            var outputData = Data()
            var errorData = Data()
            
            // 非阻塞讀取標準輸出
            pipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                if !data.isEmpty {
                    outputData.append(data)
                    print("📦 收到數據片段: \(data.count) bytes")
                }
            }
            
            // 非阻塞讀取錯誤輸出
            errorPipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                if !data.isEmpty {
                    errorData.append(data)
                }
            }
            
            // 添加超時處理
            var timedOut = false
            let timeoutSeconds = 30.0
            
            do {
                try process.run()
                print("⏳ 等待 yt-dlp 響應...")
                
                // 在背景等待，設置超時
                let timeoutTimer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
                timeoutTimer.schedule(deadline: .now() + timeoutSeconds)
                timeoutTimer.setEventHandler {
                    if process.isRunning {
                        print("⏰ 超時！強制終止 yt-dlp")
                        process.terminate()
                        timedOut = true
                    }
                }
                timeoutTimer.resume()
                
                process.waitUntilExit()
                timeoutTimer.cancel()
                
                // 停止讀取
                pipe.fileHandleForReading.readabilityHandler = nil
                errorPipe.fileHandleForReading.readabilityHandler = nil
                
                // 讀取剩餘數據
                let remainingOutput = pipe.fileHandleForReading.readDataToEndOfFile()
                if !remainingOutput.isEmpty {
                    outputData.append(remainingOutput)
                    print("📦 收到剩餘數據: \(remainingOutput.count) bytes")
                }
                
                let remainingError = errorPipe.fileHandleForReading.readDataToEndOfFile()
                if !remainingError.isEmpty {
                    errorData.append(remainingError)
                }
                
                if timedOut {
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "YouTubeService", code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "請求超時（\(Int(timeoutSeconds))秒）\n請檢查網路連接或稍後再試"])))
                    }
                    return
                }
                
                print("✓ yt-dlp 執行完成，狀態碼: \(process.terminationStatus)")
                print("📦 總數據大小: \(outputData.count) bytes")
                
                if process.terminationStatus == 0 {
                    // Debug: 輸出前 500 個字符
                    if let jsonStr = String(data: outputData, encoding: .utf8) {
                        print("📄 JSON 開頭: \(String(jsonStr.prefix(500)))")
                    }
                    
                    // 捕獲數據到局部變量
                    let dataToProcess = outputData
                    
                    // 在後台線程解碼以避免 MainActor 警告
                    DispatchQueue.global().async {
                        let decoder = JSONDecoder()
                        do {
                            let videoInfo = try decoder.decode(VideoInfo.self, from: dataToProcess)
                            print("✅ 成功解析視頻信息: \(videoInfo.title)")
                            DispatchQueue.main.async {
                                completion(.success(videoInfo))
                            }
                        } catch {
                            print("❌ 無法解析 JSON 為 VideoInfo: \(error)")
                            // 嘗試解析部分信息來幫助調試
                            if let json = try? JSONSerialization.jsonObject(with: dataToProcess) as? [String: Any] {
                                print("🔍 JSON 包含的鍵: \(json.keys.sorted())")
                            }
                            DispatchQueue.main.async {
                                completion(.failure(NSError(domain: "YouTubeService", code: -1, 
                                    userInfo: [NSLocalizedDescriptionKey: "無法解析視頻信息：\(error.localizedDescription)"])))
                            }
                        }
                    }
                } else {
                    let errorMsg = String(data: errorData, encoding: .utf8) ?? "未知錯誤"
                    print("❌ yt-dlp 錯誤: \(errorMsg)")
                    
                    // 過濾掉 PYI 警告
                    let cleanError = errorMsg.components(separatedBy: .newlines)
                        .filter { !$0.contains("PYI-") }
                        .joined(separator: "\n")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "YouTubeService", code: Int(process.terminationStatus),
                            userInfo: [NSLocalizedDescriptionKey: cleanError.isEmpty ? "下載失敗" : cleanError])))
                    }
                }
            } catch {
                print("❌ 執行異常: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
    
    func validateURL(_ url: String) -> Bool {
        let patterns = [
            "youtube\\.com/watch\\?v=",
            "youtu\\.be/",
            "youtube\\.com/playlist\\?list=",
            "youtube\\.com/shorts/"
        ]
        
        return patterns.contains { pattern in
            url.range(of: pattern, options: .regularExpression) != nil
        }
    }
    
    func extractVideoID(from url: String) -> String? {
        let patterns = [
            "v=([a-zA-Z0-9_-]{11})",
            "youtu\\.be/([a-zA-Z0-9_-]{11})",
            "shorts/([a-zA-Z0-9_-]{11})"
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: url, range: NSRange(url.startIndex..., in: url)),
               let range = Range(match.range(at: 1), in: url) {
                return String(url[range])
            }
        }
        return nil
    }
}
