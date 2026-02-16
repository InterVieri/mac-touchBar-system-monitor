//
//  SystemStats.swift
//  System Monitor
//
//  Data model for system statistics
//

import Foundation

struct SystemStats {
    var cpuUsage: Double            // CPU 使用率百分比 (0-100)
    var memoryUsed: UInt64          // 已用内存 (bytes)
    var memoryTotal: UInt64         // 总内存 (bytes)
    var gpuUsage: Double            // GPU 使用率百分比 (0-100)
    var diskUsed: UInt64            // 已用磁盘空间 (bytes)
    var diskTotal: UInt64           // 总磁盘空间 (bytes)
    var networkUpload: Double       // 上传速度 (KB/s)
    var networkDownload: Double     // 下载速度 (KB/s)
    var temperature: Double?        // CPU 温度（摄氏度）

    // 内存使用率
    var memoryUsagePercentage: Double {
        guard memoryTotal > 0 else { return 0 }
        return Double(memoryUsed) / Double(memoryTotal) * 100.0
    }

    // 磁盘使用率
    var diskUsagePercentage: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskUsed) / Double(diskTotal) * 100.0
    }

    // 格式化内存显示
    var memoryUsedString: String {
        ByteCountFormatter.string(fromByteCount: Int64(memoryUsed), countStyle: .binary)
    }

    var memoryTotalString: String {
        ByteCountFormatter.string(fromByteCount: Int64(memoryTotal), countStyle: .binary)
    }

    // 格式化磁盘显示
    var diskUsedString: String {
        ByteCountFormatter.string(fromByteCount: Int64(diskUsed), countStyle: .decimal)
    }

    var diskTotalString: String {
        ByteCountFormatter.string(fromByteCount: Int64(diskTotal), countStyle: .decimal)
    }

    // 格式化网络速度显示
    var networkUploadString: String {
        formatSpeed(networkUpload)
    }

    var networkDownloadString: String {
        formatSpeed(networkDownload)
    }

    private func formatSpeed(_ kbps: Double) -> String {
        if kbps < 1024 {
            return String(format: "%.1f KB/s", kbps)
        } else {
            return String(format: "%.2f MB/s", kbps / 1024.0)
        }
    }
}

// 用于存储网络历史数据的结构
struct NetworkHistory {
    var uploadBytes: UInt64
    var downloadBytes: UInt64
    var timestamp: Date

    init(upload: UInt64, download: UInt64) {
        self.uploadBytes = upload
        self.downloadBytes = download
        self.timestamp = Date()
    }
}
