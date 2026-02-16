import Foundation
import Combine

class StatsUpdateTimer: ObservableObject {
    @Published var systemStats: SystemStats = SystemStats(
        cpuUsage: 0,
        memoryUsed: 0,
        memoryTotal: 0,
        gpuUsage: 0,
        diskUsed: 0,
        diskTotal: 0,
        networkUpload: 0,
        networkDownload: 0,
        temperature: nil
    )

    private var timer: Timer?
    private let fetcher = SystemInfoFetcher()
    private var lastNetworkHistory: NetworkHistory?
    private var lastUpdateTime: Date?

    var refreshInterval: TimeInterval = 2.0

    init() {
        startTimer()
    }

    func startTimer() {
        timer?.invalidate()
        updateStats()
        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            self?.updateStats()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateStats() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            var stats = SystemStats(
                cpuUsage: self.fetcher.getCPUUsage(),
                memoryUsed: self.fetcher.getMemoryInfo().used,
                memoryTotal: self.fetcher.getMemoryInfo().total,
                gpuUsage: self.fetcher.getGPUUsage(),
                diskUsed: self.fetcher.getDiskInfo().used,
                diskTotal: self.fetcher.getDiskInfo().total,
                networkUpload: 0,
                networkDownload: 0,
                temperature: self.fetcher.getTemperature()
            )

            // Calculate network speed
            let currentTime = Date()
            if let lastTime = self.lastUpdateTime,
               let lastHistory = self.lastNetworkHistory {
                let timeDiff = currentTime.timeIntervalSince(lastTime)

                if timeDiff > 0 {
                    // Use simple packet count from netstat
                    if let (currentUpload, currentDownload) = self.fetcher.getSimpleNetworkStats() {
                        let uploadDiff = currentUpload - lastHistory.uploadBytes
                        let downloadDiff = currentDownload - lastHistory.downloadBytes

                        // Convert to KB/s
                        stats.networkUpload = Double(uploadDiff) / timeDiff / 1024.0
                        stats.networkDownload = Double(downloadDiff) / timeDiff / 1024.0

                        self.lastNetworkHistory = NetworkHistory(upload: currentUpload, download: currentDownload)
                    }
                }
            } else {
                // First time - just store current values
                if let (currentUpload, currentDownload) = self.fetcher.getSimpleNetworkStats() {
                    self.lastNetworkHistory = NetworkHistory(upload: currentUpload, download: currentDownload)
                }
            }
            self.lastUpdateTime = currentTime

            DispatchQueue.main.async {
                self.systemStats = stats
            }
        }
    }

    deinit {
        stopTimer()
    }
}
