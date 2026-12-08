//
//  SystemStats.swift
//  System Monitor
//
//  Data model for system statistics
//

import Foundation

struct SystemStats {
    var cpuUsage: Double?              // 整机 CPU 占用 (0-100)；第一次差分之前为 nil
    var memoryUsed: UInt64?            // 已用内存 (字节)
    var memoryCached: UInt64?          // 缓存 (字节)
    var memoryFree: UInt64?            // 空闲内存 (字节)
    var memoryTotal: UInt64            // 物理内存 (字节)
    var gpuCoreClockMHz: Double?       // 独显核心频率 (MHz)
    var gpuMemoryUsed: UInt64?         // 独显显存占用 (字节)
    var temperatures: [TemperatureReading]
    var fanSpeeds: [Int?]              // 各风扇转速 (RPM)，按编号排列

    init(cpuUsage: Double? = nil,
         memoryUsed: UInt64? = nil,
         memoryCached: UInt64? = nil,
         memoryFree: UInt64? = nil,
         memoryTotal: UInt64 = SystemInfoFetcher.physicalMemory,
         gpuCoreClockMHz: Double? = nil,
         gpuMemoryUsed: UInt64? = nil,
         temperatures: [TemperatureReading] = [],
         fanSpeeds: [Int?] = []) {
        self.cpuUsage = cpuUsage
        self.memoryUsed = memoryUsed
        self.memoryCached = memoryCached
        self.memoryFree = memoryFree
        self.memoryTotal = memoryTotal
        self.gpuCoreClockMHz = gpuCoreClockMHz
        self.gpuMemoryUsed = gpuMemoryUsed
        self.temperatures = temperatures
        self.fanSpeeds = fanSpeeds
    }
}
