//
//  StatsUpdateTimer.swift
//  System Monitor
//
//  定时取数。取数在一条串行队列上做：一轮没取完，下一轮不会同时开始。
//

import Combine
import Foundation

class StatsUpdateTimer: ObservableObject {
    @Published var systemStats = SystemStats()

    private var timer: Timer?
    private let fetcher = SystemInfoFetcher()
    private let queue = DispatchQueue(label: "SystemMonitor.stats", qos: .utility)
    private var lastTicks: CPUTicks?   // 上一次的 CPU 计数，只在 queue 上读写
    private var tick: Int = 0          // 取过多少次数，只在 queue 上读写
    private var lastGPU: (coreClockMHz: Double?, usedVideoMemoryBytes: UInt64?)?   // 上一次读到的显卡两个数，只在 queue 上读写
    private static let gpuEveryTicks = 5    // 显卡的两个数变化慢，五秒读一次。每读一次都要把显卡设备重新找一遍，是取数里第二费时间的

    var refreshInterval: TimeInterval = 1.0    // 一秒取一次：走势图画的是最近 30 秒，两秒一个点太粗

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
        queue.async { [weak self] in
            guard let self = self else { return }

            var stats = SystemStats()

            if let now = self.fetcher.cpuTicks() {
                if let last = self.lastTicks {
                    stats.cpuUsage = SystemInfoFetcher.cpuUsage(from: last, to: now)
                }
                self.lastTicks = now
            }
            if let memory = self.fetcher.memoryCounts() {
                stats.memoryUsed = SystemInfoFetcher.memoryUsed(memory)
                stats.memoryCached = SystemInfoFetcher.memoryCached(memory)
                stats.memoryFree = SystemInfoFetcher.memoryFree(memory)
                stats.memoryTotal = SystemInfoFetcher.physicalMemory
            }
            self.tick += 1
            if self.tick % StatsUpdateTimer.gpuEveryTicks == 1 {
                self.lastGPU = self.fetcher.gpuStatistics().map { ($0.coreClockMHz, $0.usedVideoMemoryBytes) }
            }
            if let gpu = self.lastGPU {
                stats.gpuCoreClockMHz = gpu.coreClockMHz
                stats.gpuMemoryUsed = gpu.usedVideoMemoryBytes
            }
            stats.temperatures = self.fetcher.temperatures()
            stats.fanSpeeds = self.fetcher.fanSpeeds()

            DispatchQueue.main.async {
                self.systemStats = stats
            }
        }
    }

    deinit {
        stopTimer()
    }
}
