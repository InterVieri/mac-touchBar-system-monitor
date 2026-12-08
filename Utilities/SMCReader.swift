//
//  SMCReader.swift
//  System Monitor
//
//  直接读主板传感器（SMC）里的温度和风扇转速，不再启动 istats 子进程。
//

import Foundation
import IOKit

final class SMCReader {
    // 与内核交换数据的一块 80 字节缓冲区。布局照这台机器上能工作的 istats 扩展（smc.h）；
    // 这里按字节偏移读写而不用 Swift 结构体，避免两边对齐规则不同。
    private static let structSize = 80
    private static let selector: UInt32 = 2       // 传感器功能的编号
    private static let cmdReadKeyInfo: UInt8 = 9  // 查某个键的数据长度和类型
    private static let cmdReadBytes: UInt8 = 5    // 读数据
    private static let offDataSize = 28           // 数据长度，32 位，低位在前
    private static let offDataType = 32           // 类型码，4 个字符
    private static let offResult = 40             // 内核的处理结果，0x84 表示没有这个键
    private static let offCommand = 42            // 命令码
    private static let offBytes = 48              // 数据，最多 32 字节

    private var conn: io_connect_t = 0

    init?() {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("AppleSMC"), &iterator) == KERN_SUCCESS else {
            return nil
        }
        let service = IOIteratorNext(iterator)
        IOObjectRelease(iterator)
        guard service != 0 else { return nil }

        let kr = IOServiceOpen(service, mach_task_self_, 0, &conn)
        IOObjectRelease(service)
        guard kr == KERN_SUCCESS else {
            conn = 0
            return nil
        }
    }

    deinit {
        if conn != 0 { IOServiceClose(conn) }
    }

    /// 每个键的数据长度和类型。硬件是固定的，一个键问过一次就记住，之后只读数据，不再问第二遍
    private var keyInfo: [String: (size: Int, type: String)] = [:]

    /// 读一个键的原始数据。键必须是 4 个字符；没有这个键或读失败都返回 nil。
    private func readBytes(_ key: String) -> (type: String, bytes: [UInt8])? {
        let chars = Array(key.utf8)
        guard chars.count == 4 else { return nil }

        if let known = keyInfo[key] {
            return readData(chars, size: known.size, type: known.type)
        }
        guard let info = call(chars, command: SMCReader.cmdReadKeyInfo, dataSize: 0) else { return nil }
        let o = SMCReader.offDataSize
        let size = Int(info[o]) | Int(info[o + 1]) << 8 | Int(info[o + 2]) << 16 | Int(info[o + 3]) << 24
        // 类型码按 32 位整数存放，这台机器低位在前，所以内存里 4 个字符是倒着排的
        let t = SMCReader.offDataType
        guard size > 0, size <= 32,
              let type = String(bytes: [info[t + 3], info[t + 2], info[t + 1], info[t]], encoding: .ascii) else { return nil }
        keyInfo[key] = (size, type)
        return readData(chars, size: size, type: type)
    }

    private func readData(_ key: [UInt8], size: Int, type: String) -> (type: String, bytes: [UInt8])? {
        guard let data = call(key, command: SMCReader.cmdReadBytes, dataSize: UInt32(size)) else { return nil }
        return (type, Array(data[SMCReader.offBytes..<(SMCReader.offBytes + size)]))
    }

    private func call(_ key: [UInt8], command: UInt8, dataSize: UInt32) -> [UInt8]? {
        var buf = [UInt8](repeating: 0, count: SMCReader.structSize)
        // 键名按 32 位整数存入，这台机器低位在前，内存里 4 个字符同样是倒序的
        for i in 0..<4 {
            buf[3 - i] = key[i]
            buf[SMCReader.offDataSize + i] = UInt8((dataSize >> (8 * UInt32(i))) & 0xff)
        }
        buf[SMCReader.offCommand] = command

        var out = [UInt8](repeating: 0, count: SMCReader.structSize)
        var outSize = SMCReader.structSize
        let kr = IOConnectCallStructMethod(conn, SMCReader.selector, &buf, buf.count, &out, &outSize)
        guard kr == KERN_SUCCESS, out[SMCReader.offResult] == 0 else { return nil }
        return out
    }

    /// 温度（°C）。这台机器上的温度键都是 sp78 类型：16 位有符号整数，高位在前，除以 256。
    func temperature(_ key: String) -> Double? {
        guard let r = readBytes(key), r.type == "sp78", r.bytes.count >= 2 else { return nil }
        return Double(Int16(bitPattern: UInt16(r.bytes[0]) << 8 | UInt16(r.bytes[1]))) / 256.0
    }

    /// 风扇当前转速（转/分）。风扇键是 4 字节浮点，这台机器上低位在前。
    func fanRPM(_ index: Int) -> Int? {
        let key = String(format: "F%dAc", index)
        guard let r = readBytes(key), r.type == "flt ", r.bytes.count >= 4 else { return nil }
        let bits = UInt32(r.bytes[0]) | UInt32(r.bytes[1]) << 8 | UInt32(r.bytes[2]) << 16 | UInt32(r.bytes[3]) << 24
        return Int(Float(bitPattern: bits).rounded())
    }

    /// 风扇个数
    func fanCount() -> Int? {
        guard let r = readBytes("FNum"), r.type == "ui8 ", let b = r.bytes.first else { return nil }
        return Int(b)
    }
}
