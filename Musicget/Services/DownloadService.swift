//
//  DownloadService.swift
//  Musicget
//
//  Created by SHU-FANG WU on 2025/12/10.
//

import Foundation

class DownloadService {
    static let shared = DownloadService()

    private var lastProgress: [Int32: Double] = [:]
    private let progressLock = NSLock()

    private var ytDlpPath: String { YtDlpLocator.path }

    private init() {}

    func startDownload(
        item: DownloadItem,
        outputPath: String,
        progressHandler: @escaping (Double, String, String) -> Void,
        completionHandler: @escaping (Result<URL, Error>) -> Void
    ) -> Process {
        // 驗證 yt-dlp 路徑
        let fm = FileManager.default
        if !fm.fileExists(atPath: ytDlpPath) {
            completionHandler(
                .failure(
                    NSError(
                        domain: "DownloadService", code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey:
                                "找不到 yt-dlp。請確認已安裝：brew install yt-dlp\n路徑：\(ytDlpPath)"
                        ])))
            return Process()
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: ytDlpPath)

        var arguments = [
            "--newline",
            "--no-playlist",
            "--no-warnings",
            "--progress",
            "--quiet",
            "-o", outputPath,
        ]

        // 根據媒體類型設置參數
        if item.mediaType == .audio {
            arguments += [
                "-x",
                "--audio-format", "mp3",
                "--audio-quality", item.quality.formatCode,
                "--embed-thumbnail",
                "--add-metadata",
            ]
        } else {
            let formatCode = item.quality.formatCode

            // 根據品質選擇合適的格式
            if formatCode == "1080p" {
                // Premium 1080p - 優先選擇高比特率的 vp9 或 avc1 編碼
                arguments += [
                    "-f",
                    "bestvideo[height<=1080][vcodec^=vp9]+bestaudio/bestvideo[height<=1080][vcodec^=avc1]+bestaudio/bestvideo[height<=1080]+bestaudio/best[height<=1080]",
                    "--merge-output-format", "mp4",
                    "--embed-thumbnail",
                    "--add-metadata",
                ]
            } else if formatCode == "720-ios" {
                // iPad/iPhone 優化格式 - 使用 H.264 編碼確保兼容性
                arguments += [
                    "-f",
                    "bestvideo[height<=720][vcodec^=avc1][ext=mp4]+bestaudio[ext=m4a]/bestvideo[height<=720][vcodec^=avc1]+bestaudio/bestvideo[height<=720]+bestaudio/best[height<=720]",
                    "--merge-output-format", "mp4",
                    // 移除 embed-thumbnail 和 add-metadata 以避免後處理錯誤
                    // iOS 格式優先確保編碼兼容性
                    "--recode-video", "mp4",
                ]
            } else {
                // 標準品質
                let height = formatCode
                arguments += [
                    "-f", "bestvideo[height<=\(height)]+bestaudio/best[height<=\(height)]",
                    "--merge-output-format", "mp4",
                    "--embed-thumbnail",
                    "--add-metadata",
                ]
            }
        }

        arguments.append(item.url)
        process.arguments = arguments

        // 設置環境變量以避免權限問題
        var environment = ProcessInfo.processInfo.environment
        environment["PYTHONHOME"] = ""
        environment["PYTHONPATH"] = ""
        environment["TMPDIR"] = NSTemporaryDirectory()

        // 添加 Homebrew 路徑到 PATH，讓 yt-dlp 能找到 ffmpeg
        let homebrewPaths = "/opt/homebrew/bin:/usr/local/bin"
        if let existingPath = environment["PATH"] {
            environment["PATH"] = "\(homebrewPaths):\(existingPath)"
        } else {
            environment["PATH"] = homebrewPaths
        }

        process.environment = environment

        let pipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = pipe
        process.standardError = errorPipe

        // 收集所有錯誤信息（readabilityHandler 與 terminationHandler 在不同執行緒，需加鎖）
        var allErrors = ""
        let errorsLock = NSLock()

        // 讀取輸出
        pipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            guard !data.isEmpty, let output = String(data: data, encoding: .utf8) else { return }
            self.parseProgress(
                output: output, processID: process.processIdentifier,
                handler: progressHandler)
        }

        errorPipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            guard !data.isEmpty, let output = String(data: data, encoding: .utf8) else { return }
            errorsLock.lock()
            allErrors += output
            errorsLock.unlock()
            // 過濾掉不重要的警告
            if !output.contains("PYI-") && !output.contains("WARNING") {
                print("🔴 yt-dlp: \(output)")
            }
            self.parseProgress(
                output: output, processID: process.processIdentifier,
                handler: progressHandler)
        }

        process.terminationHandler = { proc in
            pipe.fileHandleForReading.readabilityHandler = nil
            errorPipe.fileHandleForReading.readabilityHandler = nil

            // 清除該進程的進度記錄
            self.progressLock.lock()
            self.lastProgress.removeValue(forKey: proc.processIdentifier)
            self.progressLock.unlock()

            // 讀取剩餘錯誤輸出
            let remainingError = errorPipe.fileHandleForReading.readDataToEndOfFile()
            errorsLock.lock()
            if !remainingError.isEmpty, let errorMsg = String(data: remainingError, encoding: .utf8)
            {
                allErrors += errorMsg
                print("🔴 yt-dlp 剩餘錯誤: \(errorMsg)")
            }
            let allErrors = allErrors
            errorsLock.unlock()

            DispatchQueue.main.async {
                if proc.terminationStatus == 0 {
                    print("✅ yt-dlp 下載成功，查找文件: \(outputPath)")
                    // 查找下載的文件
                    if let downloadedFile = self.findDownloadedFile(outputPath: outputPath) {
                        print("✅ 找到下載文件: \(downloadedFile.path)")
                        completionHandler(.success(downloadedFile))
                    } else {
                        print("❌ 找不到下載的文件: \(outputPath)")
                        completionHandler(
                            .failure(
                                NSError(
                                    domain: "DownloadService", code: -1,
                                    userInfo: [NSLocalizedDescriptionKey: "找不到下載的文件"])))
                    }
                } else {
                    print("❌ yt-dlp 下載失敗，錯誤碼: \(proc.terminationStatus)")
                    print("❌ 錯誤信息: \(allErrors)")

                    let errorMessage =
                        allErrors.isEmpty ? "下載失敗，錯誤碼：\(proc.terminationStatus)" : allErrors
                    completionHandler(
                        .failure(
                            NSError(
                                domain: "DownloadService",
                                code: Int(proc.terminationStatus),
                                userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                }
            }
        }

        do {
            print("🚀 開始下載: \(item.url)")
            print("📁 輸出路徑: \(outputPath)")
            print("🔧 命令: \(ytDlpPath) \(arguments.joined(separator: " "))")
            try process.run()
            item.processID = process.processIdentifier
            print("✓ yt-dlp 進程已啟動，PID: \(process.processIdentifier)")
        } catch {
            print("❌ 無法啟動 yt-dlp: \(error)")
            completionHandler(.failure(error))
        }

        return process
    }

    private func parseProgress(
        output: String, processID: Int32, handler: @escaping (Double, String, String) -> Void
    ) {
        let lines = output.components(separatedBy: "\n")

        for line in lines {
            if line.contains("[download]") && line.contains("%") {
                // [download]  45.5% of 10.50MiB at 1.20MiB/s ETA 00:04
                var progress: Double = 0
                var speed = "計算中..."
                var eta = "未知"

                // 提取百分比
                if let percentRange = line.range(of: #"\d+\.?\d*%"#, options: .regularExpression) {
                    let percentStr = String(line[percentRange]).replacingOccurrences(
                        of: "%", with: "")
                    progress = Double(percentStr) ?? 0
                }

                // 確保進度只能前進，不能後退
                let currentProgress = progress / 100.0
                progressLock.lock()
                let savedProgress = lastProgress[processID] ?? 0
                let shouldUpdate = currentProgress >= savedProgress
                if shouldUpdate { lastProgress[processID] = currentProgress }
                progressLock.unlock()

                // 只有當新進度大於等於舊進度時才更新
                if shouldUpdate {

                    // 提取速度
                    if let speedRange = line.range(
                        of: #"at\s+(\S+/s)"#, options: .regularExpression)
                    {
                        let speedMatch = String(line[speedRange])
                        if let atIndex = speedMatch.range(of: "at ")?.upperBound {
                            speed = String(speedMatch[atIndex...])
                        }
                    }

                    // 提取 ETA
                    if let etaRange = line.range(of: #"ETA\s+(\S+)"#, options: .regularExpression) {
                        let etaMatch = String(line[etaRange])
                        if let etaIndex = etaMatch.range(of: "ETA ")?.upperBound {
                            eta = String(etaMatch[etaIndex...])
                        }
                    }

                    DispatchQueue.main.async {
                        handler(currentProgress, speed, eta)
                    }
                }
            }
        }
    }

    private func findDownloadedFile(outputPath: String) -> URL? {
        let fileManager = FileManager.default
        let directory = (outputPath as NSString).deletingLastPathComponent
        let filename = (outputPath as NSString).lastPathComponent

        // 移除擴展名模板
        let baseFilename = filename.replacingOccurrences(of: "%(title)s.%(ext)s", with: "")

        do {
            let contents = try fileManager.contentsOfDirectory(atPath: directory)
            // 查找最近修改的文件
            let recentFiles =
                contents
                .filter {
                    $0.contains(baseFilename) || $0.hasSuffix(".mp3") || $0.hasSuffix(".mp4")
                }
                .compactMap { filename -> (String, Date)? in
                    let filePath = (directory as NSString).appendingPathComponent(filename)
                    if let attrs = try? fileManager.attributesOfItem(atPath: filePath),
                        let date = attrs[.modificationDate] as? Date
                    {
                        return (filePath, date)
                    }
                    return nil
                }
                .sorted { $0.1 > $1.1 }

            if let mostRecent = recentFiles.first {
                return URL(fileURLWithPath: mostRecent.0)
            }
        } catch {
            print("查找文件時出錯: \(error)")
        }

        return nil
    }

    func pauseDownload(processID: Int32) {
        guard processID > 0 else { return }
        kill(processID, SIGSTOP)
    }

    func resumeDownload(processID: Int32) {
        guard processID > 0 else { return }
        kill(processID, SIGCONT)
    }

    func cancelDownload(processID: Int32) {
        progressLock.lock()
        lastProgress.removeValue(forKey: processID)
        progressLock.unlock()
        guard processID > 0 else { return }
        kill(processID, SIGTERM)
        // 若進程處於暫停（SIGSTOP）狀態，需喚醒它才能處理 SIGTERM
        kill(processID, SIGCONT)
    }
}
