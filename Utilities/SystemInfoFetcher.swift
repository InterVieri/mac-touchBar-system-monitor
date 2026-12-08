//
//  SystemInfoFetcher.swift
//  System Monitor
//
//  取整机数据：CPU 占用、内存、显卡占用、温度、风扇。全部在进程内直接向系统读取，不启动外部命令。
//  读不到就返回 nil，界面显示“--”，不编造数值。
//

import Foundation
import IOKit
import IOKit.ps

/// 整机 CPU 在各状态上累计的时钟滴答数，两次相减算占用率。
/// 字段保持系统给的 32 位宽度：连续开机一个多月会从头再数，差值必须用会绕回的减法算。
struct CPUTicks {
    var user: UInt32
    var system: UInt32
    var idle: UInt32
    var nice: UInt32
}

/// 内存各状态的页数。
/// 系统给的 free 里已经含了预读的页；真正互不重叠的是：活跃、非活跃、预读、固定、压缩器占用、扣掉预读之后的空闲。
struct MemoryCounts {
    var pageSize: UInt64
    var active: UInt64
    var inactive: UInt64
    var wired: UInt64
    var compressed: UInt64
    var speculative: UInt64
    var free: UInt64
}

/// 独显加速器节点上的两个读数。读不到的那一项是 nil。
struct GPUStatistics {
    var coreClockMHz: Double?          // 核心频率 (MHz)
    var usedVideoMemoryBytes: UInt64?  // 显存占用 (字节)，程序真正占着的部分，不含系统攒着可回收的
}

/// 界面上的一行温度
struct TemperatureReading: Identifiable, Equatable {
    let label: String
    let value: Double?
    var id: String { label }
}

final class SystemInfoFetcher {
    private let smc = SMCReader()

    // MARK: - CPU

    func cpuTicks() -> CPUTicks? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return nil }
        return CPUTicks(user: info.cpu_ticks.0, system: info.cpu_ticks.1, idle: info.cpu_ticks.2, nice: info.cpu_ticks.3)
    }

    /// 两次采样之间的整机占用（%）。算法和活动监视器一样：用户态加系统态的时间占比。
    static func cpuUsage(from old: CPUTicks, to new: CPUTicks) -> Double? {
        let user = new.user &- old.user
        let system = new.system &- old.system
        let idle = new.idle &- old.idle
        let nice = new.nice &- old.nice
        let total = Double(user) + Double(system) + Double(idle) + Double(nice)
        guard total > 0 else { return nil }
        return min(100, (Double(user) + Double(system) + Double(nice)) / total * 100)
    }

    // MARK: - 内存

    func memoryCounts() -> MemoryCounts? {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return nil }

        var pageSize: vm_size_t = 0
        guard host_page_size(mach_host_self(), &pageSize) == KERN_SUCCESS, pageSize > 0 else { return nil }

        return MemoryCounts(pageSize: UInt64(pageSize),
                            active: UInt64(stats.active_count),
                            inactive: UInt64(stats.inactive_count),
                            wired: UInt64(stats.wire_count),
                            compressed: UInt64(stats.compressor_page_count),
                            speculative: UInt64(stats.speculative_count),
                            free: UInt64(stats.free_count))
    }

    static var physicalMemory: UInt64 { ProcessInfo.processInfo.physicalMemory }

    /// 已用内存（字节）：活跃页 + 固定页 + 压缩页，程序真正占着的部分。
    /// top 的“PhysMem used”比这个多算了一块非活跃页，所以两个数对不上是口径不同。
    static func memoryUsed(_ m: MemoryCounts) -> UInt64 {
        (m.active + m.wired + m.compressed) * m.pageSize
    }

    /// 缓存（字节）：非活跃页 + 预读进来的页，系统攒着、随时能让出来的部分。
    static func memoryCached(_ m: MemoryCounts) -> UInt64 {
        (m.inactive + m.speculative) * m.pageSize
    }

    /// 空闲内存（字节）。
    /// 系统给的“空闲页数”里已经把预读的页算进去了（在这台机器上和 vm_stat 对照实测过），
    /// 而预读的页在上面已经算进了缓存，所以这里要减掉，否则三项加起来会超过物理内存。
    /// 两个数都是 32 位、会从头再数，差值用会绕回的减法算。
    static func memoryFree(_ m: MemoryCounts) -> UInt64 {
        (m.free &- m.speculative) * m.pageSize
    }

    // MARK: - 显卡

    /// 独显的核心频率和显存占用。读独显下面加速器节点上的性能统计，是驱动给的原始数。
    /// 占用率不读：这块显卡下几个节点的占用率读数互相不一样，和 powermetrics 的数对不上，所以条上不放它。
    func gpuStatistics() -> GPUStatistics? {
        var iter: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOPCIDevice"), &iter) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iter) }

        var service = IOIteratorNext(iter)
        while service != 0 {
            var found: GPUStatistics?
            if let props = Self.registryProperties(service), Self.isDisplayController(props), !Self.modelName(props).hasPrefix("Intel") {
                found = Self.acceleratorStatistics(under: service, depth: 0)
            }
            IOObjectRelease(service)
            if let found { return found }
            service = IOIteratorNext(iter)
        }
        return nil
    }

    private static func isDisplayController(_ props: [String: Any]) -> Bool {
        guard let code = props["class-code"] as? Data, code.count >= 3 else { return false }
        return code[2] == 0x03
    }

    private static func modelName(_ props: [String: Any]) -> String {
        if let data = props["model"] as? Data, let name = String(data: data, encoding: .utf8) { return name }
        return props["model"] as? String ?? ""
    }

    /// 在显卡设备下面找加速器节点，取它统计里的核心频率和显存占用
    private static func acceleratorStatistics(under entry: io_registry_entry_t, depth: Int) -> GPUStatistics? {
        let className = (IOObjectCopyClass(entry)?.takeRetainedValue() as String?) ?? ""
        if className.contains("Accelerator"),
           let perf = registryProperties(entry)?["PerformanceStatistics"] as? [String: Any] {
            return GPUStatistics(coreClockMHz: (perf["Core Clock(MHz)"] as? NSNumber)?.doubleValue,
                                 usedVideoMemoryBytes: (perf["inUseVidMemoryBytes"] as? NSNumber)?.uint64Value)
        }
        // 显卡下面挂着几十个电源管理的小客户端节点，与此无关，不进去
        if className.hasPrefix("AGPM") { return nil }
        guard depth < 6 else { return nil }

        var children: io_iterator_t = 0
        guard IORegistryEntryGetChildIterator(entry, "IOService", &children) == KERN_SUCCESS else { return nil }
        var found: GPUStatistics?
        var child = IOIteratorNext(children)
        while child != 0 {
            if found == nil { found = acceleratorStatistics(under: child, depth: depth + 1) }
            IOObjectRelease(child)
            child = IOIteratorNext(children)
        }
        IOObjectRelease(children)
        return found
    }

    private static func registryProperties(_ entry: io_registry_entry_t) -> [String: Any]? {
        var props: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(entry, &props, kCFAllocatorDefault, 0) == KERN_SUCCESS else { return nil }
        return props?.takeRetainedValue() as? [String: Any]
    }

    // MARK: - 温度

    /// 界面上显示的温度项。键名是这台机器（MacBookPro16,1）传感器表里逐个实测过的。
    func temperatures() -> [TemperatureReading] {
        let hottestCore = (1...8).compactMap { smc?.temperature("TC\($0)C") }.max()
        let hottestBattery = ["TB0T", "TB1T", "TB2T"].compactMap { smc?.temperature($0) }.max()
        return [
            TemperatureReading(label: "CPU", value: smc?.temperature("TCXC")),       // 处理器封装温度
            TemperatureReading(label: "最热核", value: hottestCore),                 // 8 个核心里最热的
            TemperatureReading(label: "CPU 旁", value: smc?.temperature("TC0P")),    // 处理器旁边的主板
            TemperatureReading(label: "GPU", value: smc?.temperature("TCGC")),       // 显卡核心
            TemperatureReading(label: "热管", value: smc?.temperature("Th2H")),       // 散热管
            TemperatureReading(label: "主板", value: smc?.temperature("Tm0P")),       // 主板上最热的未标识测温点
            TemperatureReading(label: "电池", value: hottestBattery),                // 电池
        ]
    }

    // MARK: - 风扇

    /// 各风扇当前转速（转/分），按编号排列；某个读不到时对应位置是 nil
    func fanSpeeds() -> [Int?] {
        guard let count = smc?.fanCount(), count > 0, count <= 8 else { return [] }
        return (0..<count).map { smc?.fanRPM($0) }
    }

    // MARK: - 电池

    func getBatteryInfo() -> (level: Int, isCharging: Bool)? {
        // 获取电池信息
        let powerSources = IOPSCopyPowerSourcesInfo()?.takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(powerSources)?.takeRetainedValue() as? [CFDictionary]

        for source in sources ?? [] {
            let dict = source as! [String: Any]
            if let type = dict[kIOPSTypeKey as String] as? String,
               type == kIOPSInternalBatteryType as String {
                let level = dict[kIOPSCurrentCapacityKey as String] as? Int ?? 0
                let isCharging = dict[kIOPSIsChargingKey as String] as? Bool ?? false
                return (level, isCharging)
            }
        }

        return nil
    }
}
