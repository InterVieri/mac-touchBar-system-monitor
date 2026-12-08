import AppKit
import QuartzCore

/// 触控栏上那一排监控数字。全部摆在一行里，自己往左滚：内容前后重复几份首尾相接，滚完一份归零，不用人动手。
/// 整排画成一张图交给图形层，滚动是图形层自己做的一个无限循环的位移动画：
/// 数字两秒才变一次，其间程序不用每帧去挪它，自己几乎不占处理器。
/// 每一块里从左到右是：彩色图标、灰字标签、数值（状态不对就变色）、最近五分钟的走势线，底边还有一条进度条。
final class StatusMarquee {
    // 排版
    private static let barHeight: CGFloat = 30
    private static let spacing: CGFloat = 8                  // 块与块之间的间距
    private static let speed: CGFloat = 36                   // 每秒滚过的点数
    private static let cornerRadius: CGFloat = 6
    private static let sideInset: CGFloat = 8                // 块内左右留白
    private static let iconSlot = NSSize(width: 16, height: 16)
    private static let sparklineSize = NSSize(width: 56, height: 18)
    private static let gapAfterIcon: CGFloat = 5
    private static let gapAfterLabel: CGFloat = 6
    private static let gapAfterValue: CGFloat = 8
    private static let trackHeight: CGFloat = 2              // 底边进度条的高度
    private static let historyLimit = 30                     // 走势只画最近 30 秒，一秒一个点。窗口拉长了波动会被压扁，反而看不清

    // 颜色
    private static let background = NSColor(white: 0.24, alpha: 1)
    private static let trackColor = NSColor(white: 0.13, alpha: 1)
    private static let lineTrackColor = NSColor.white.withAlphaComponent(0.07)
    private static let warningColor = NSColor(srgbRed: 1, green: 0.84, blue: 0.04, alpha: 1)     // 黄
    private static let criticalColor = NSColor(srgbRed: 1, green: 0.27, blue: 0.23, alpha: 1)    // 橙红
    private static let blue = NSColor(srgbRed: 0.04, green: 0.52, blue: 1, alpha: 1)
    private static let purple = NSColor(srgbRed: 0.75, green: 0.35, blue: 0.95, alpha: 1)
    private static let orange = NSColor(srgbRed: 1, green: 0.62, blue: 0.04, alpha: 1)
    private static let teal = NSColor(srgbRed: 0.39, green: 0.82, blue: 1, alpha: 1)
    private static let green = NSColor(srgbRed: 0.19, green: 0.82, blue: 0.35, alpha: 1)

    private static let gib = 1_073_741_824.0
    private static let memoryTotalBytes = Double(ProcessInfo.processInfo.physicalMemory)
    /// 这块显卡（Radeon Pro 5500M）是 8G 版：驱动给的已用、可回收、空闲三项加起来约 8G
    private static let videoMemoryTotalBytes = 8 * StatusMarquee.gib

    private static let labelAttributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 11),
        .foregroundColor: NSColor.white.withAlphaComponent(0.65),
    ]
    private static let valueAttributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.monospacedDigitSystemFont(ofSize: 15, weight: .semibold),
    ]

    /// 读不到时显示的记号
    private static let unavailable = "--"

    /// 数值的状态，决定它和它的进度条、走势线用什么颜色
    private enum State {
        case normal, warning, critical

        /// 平时用这项自己的颜色，不对劲时换成黄色或橙红
        func color(tint: NSColor) -> NSColor {
            switch self {
            case .normal: return tint
            case .warning: return StatusMarquee.warningColor
            case .critical: return StatusMarquee.criticalColor
            }
        }
    }

    /// 条上的一项
    private struct Entry {
        let label: String
        let symbol: String                 // 图标的名字
        let tint: NSColor                  // 这项的颜色，用在图标和进度条上
        let range: ClosedRange<Double>     // 从低到高，进度条的长短按它算
        let lineSpan: Double               // 走势纵轴至少覆盖的跨度，按这项平时能跳多大来定：再窄也不放大，免得 79 和 80 来回跳看起来像坐过山车
        let read: (SystemStats) -> Double?
        let format: (Double) -> String
        var warningAbove: Double?          // 到这个值变黄
        var criticalAbove: Double?         // 到这个值变橙红

        // 各部分的宽度建好就存着，重画时不重量：每一秒都要重画一次，重量字是重画里最费时间的
        let labelWidth: CGFloat
        let valueWidth: CGFloat
        let width: CGFloat
        let labelX: CGFloat              // 标签、数值、走势线各自在块内的横坐标
        let valueX: CGFloat
        let lineX: CGFloat

        init(label: String, symbol: String, tint: NSColor, range: ClosedRange<Double>, widest: String, lineSpan: Double,
             read: @escaping (SystemStats) -> Double?, format: @escaping (Double) -> String,
             warningAbove: Double? = nil, criticalAbove: Double? = nil) {
            self.label = label
            self.symbol = symbol
            self.tint = tint
            self.range = range
            self.lineSpan = lineSpan
            self.read = read
            self.format = format
            self.warningAbove = warningAbove
            self.criticalAbove = criticalAbove
            let labelWidth = StatusMarquee.textWidth(label, StatusMarquee.labelAttributes)
            let valueWidth = StatusMarquee.textWidth(widest, StatusMarquee.valueAttributes) + 8
            self.labelWidth = labelWidth
            self.valueWidth = valueWidth
            labelX = StatusMarquee.sideInset + StatusMarquee.iconSlot.width + StatusMarquee.gapAfterIcon
            valueX = labelX + labelWidth + StatusMarquee.gapAfterLabel
            lineX = valueX + valueWidth + StatusMarquee.gapAfterValue
            width = lineX + StatusMarquee.sparklineSize.width + StatusMarquee.sideInset
        }

        func state(of value: Double) -> State {
            if let above = criticalAbove, value >= above { return .critical }
            if let above = warningAbove, value >= above { return .warning }
            return .normal
        }

        /// 数值在从低到高的范围里占多大比例，限制在 0 到 1 之间
        func fraction(of value: Double) -> Double {
            ((value - range.lowerBound) / (range.upperBound - range.lowerBound)).clamped(to: 0...1)
        }
    }

    /// 条上的项，按摆放顺序。
    /// 变色的档位按这台机器每一项平时的区间各定各的：这台机器核心平时就在 80 到 95 度，档位定低了平时就一片黄，起不到提示作用。
    /// 封装 97 黄、99 橙红；最热核 95、99；CPU 旁 80、90；显卡核心 85、95；热管 75、85；主板 80、90；电池 45、55。
    /// 占用过半黄、八成五橙红；内存用到八成黄、九成二橙红。
    private static let entries: [Entry] = [
        Entry(label: "占用", symbol: "cpu", tint: StatusMarquee.blue, range: 0...100, widest: "100%", lineSpan: 10,
              read: { $0.cpuUsage }, format: { String(format: "%.0f%%", $0) },
              warningAbove: 50, criticalAbove: 85),
        Entry(label: "已用", symbol: "memorychip", tint: StatusMarquee.purple, range: 0...StatusMarquee.memoryTotalBytes, widest: "00.0G", lineSpan: StatusMarquee.gib / 2,
              read: { $0.memoryUsed.map { Double($0) } }, format: StatusMarquee.gigabytes(1),
              warningAbove: StatusMarquee.memoryTotalBytes * 0.8, criticalAbove: StatusMarquee.memoryTotalBytes * 0.92),
        Entry(label: "缓存", symbol: "memorychip", tint: StatusMarquee.purple, range: 0...StatusMarquee.memoryTotalBytes, widest: "00.0G", lineSpan: StatusMarquee.gib / 2,
              read: { $0.memoryCached.map { Double($0) } }, format: StatusMarquee.gigabytes(1)),
        Entry(label: "空闲", symbol: "memorychip", tint: StatusMarquee.purple, range: 0...StatusMarquee.memoryTotalBytes, widest: "00.0G", lineSpan: StatusMarquee.gib / 2,
              read: { $0.memoryFree.map { Double($0) } }, format: StatusMarquee.gigabytes(1)),
        Entry(label: "CPU", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("CPU"), format: StatusMarquee.degrees, warningAbove: 97, criticalAbove: 99),
        Entry(label: "最热核", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("最热核"), format: StatusMarquee.degrees, warningAbove: 95, criticalAbove: 99),
        Entry(label: "CPU 旁", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("CPU 旁"), format: StatusMarquee.degrees, warningAbove: 80, criticalAbove: 90),
        Entry(label: "GPU", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("GPU"), format: StatusMarquee.degrees, warningAbove: 85, criticalAbove: 95),
        Entry(label: "热管", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("热管"), format: StatusMarquee.degrees, warningAbove: 75, criticalAbove: 85),
        Entry(label: "主板", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 40...100, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("主板"), format: StatusMarquee.degrees, warningAbove: 80, criticalAbove: 90),
        Entry(label: "电池", symbol: "thermometer.medium", tint: StatusMarquee.orange, range: 20...60, widest: "000°", lineSpan: 3,
              read: StatusMarquee.temperature("电池"), format: StatusMarquee.degrees, warningAbove: 45, criticalAbove: 55),
        Entry(label: "风扇 1", symbol: "fan", tint: StatusMarquee.teal, range: 0...6200, widest: "0000", lineSpan: 100,
              read: StatusMarquee.fan(0), format: { String(format: "%.0f", $0) }),
        Entry(label: "风扇 2", symbol: "fan", tint: StatusMarquee.teal, range: 0...6200, widest: "0000", lineSpan: 100,
              read: StatusMarquee.fan(1), format: { String(format: "%.0f", $0) }),
        Entry(label: "显卡", symbol: "display", tint: StatusMarquee.green, range: 0...1600, widest: "0000MHz", lineSpan: 50,
              read: { $0.gpuCoreClockMHz }, format: { String(format: "%.0fMHz", $0) }),
        Entry(label: "显存", symbol: "memorychip", tint: StatusMarquee.green, range: 0...StatusMarquee.videoMemoryTotalBytes, widest: "0.00G", lineSpan: StatusMarquee.gib / 10,
              read: { $0.gpuMemoryUsed.map { Double($0) } }, format: StatusMarquee.gigabytes(2)),
    ]

    /// 每一项的图标，染成这项的颜色。按两倍像素密度画好存着，用的时候直接贴
    private static let icons: [CGImage?] = StatusMarquee.entries.map { StatusMarquee.tintedIcon($0.symbol, $0.tint) }

    /// 放进触控栏项目里的视图。它只负责占地方、把滚出去的部分裁掉
    let view: NSView
    private let contentLayer = CALayer()
    private let unitWidth: CGFloat          // 一份内容的宽度，含末尾那份间距
    private var copies = 2                  // 图里首尾相接的内容份数，按可视宽度配
    private var latest = SystemStats()
    private var history: [[Double]]         // 每项的走势，最旧在前；读不到的那一轮不记
    private var scale: CGFloat = 2          // 图的像素密度，进了触控栏窗口后按窗口实际值重画
    private var animatedWidth: CGFloat = 0  // 现有滚动动画是按多宽的图做的
    private var baseImage: CGImage?          // 一份内容的底：圆角底、进度条的槽、图标、标签、走势的槽。这些不会变，画一次存着
    private var imageContext: CGContext?     // 画整条内容的那张位图。大小没变就接着用，不每秒重新申请

    init() {
        let host = MarqueeView()
        // 这一层自己管：先给出层，再声明要层，系统就不会替它排布里面的内容
        host.wantsLayer = true
        host.layer = CALayer()
        host.layer?.masksToBounds = true
        host.layer?.backgroundColor = NSColor.black.cgColor
        view = host

        history = StatusMarquee.entries.map { _ in [] }
        unitWidth = StatusMarquee.entries.reduce(0) { $0 + $1.width + StatusMarquee.spacing }

        host.layer?.addSublayer(contentLayer)
        host.onResize = { [weak self] in self?.resize() }
    }

    func update(with stats: SystemStats) {
        latest = stats
        for (index, entry) in StatusMarquee.entries.enumerated() {
            if let value = entry.read(stats) {
                history[index].append(value)
                if history[index].count > StatusMarquee.historyLimit { history[index].removeFirst() }
            }
        }
        redraw()
    }

    // MARK: - 取值和格式

    private static func temperature(_ label: String) -> (SystemStats) -> Double? {
        { stats in stats.temperatures.first { $0.label == label }?.value }
    }

    private static func fan(_ index: Int) -> (SystemStats) -> Double? {
        { stats in index < stats.fanSpeeds.count ? stats.fanSpeeds[index].map { Double($0) } : nil }
    }

    private static let degrees: (Double) -> String = { String(format: "%.0f°", $0) }

    private static func gigabytes(_ digits: Int) -> (Double) -> String {
        { String(format: "%.\(digits)fG", $0 / StatusMarquee.gib) }
    }

    private static func textWidth(_ text: String, _ attributes: [NSAttributedString.Key: Any]) -> CGFloat {
        (text as NSString).size(withAttributes: attributes).width.rounded(.up)
    }

    // MARK: - 重画

    /// 视图的大小或像素密度变了：按窗口实际的像素密度重画
    private func resize() {
        guard let window = view.window, window.backingScaleFactor > 0 else { return }
        if scale != window.backingScaleFactor {
            scale = window.backingScaleFactor
            baseImage = nil         // 像素密度变了，底图和位图都得重来
            imageContext = nil
            animatedWidth = 0
        }
        redraw()
    }

    private func redraw() {
        let visible = view.bounds.width
        guard visible > 0 else { return }      // 还没被系统放进触控栏；放进去之后视图一变大小就会再画

        // 滚到一份的末尾时，右边还得接得上，所以份数按可视宽度配够。份数只增不减
        let needed = max(2, Int(ceil((visible + StatusMarquee.spacing) / unitWidth)) + 1)
        if needed > copies {
            copies = needed
            animatedWidth = 0      // 图要变宽，滚动动画跟着重做
        }
        if baseImage == nil { baseImage = makeBaseImage() }
        replaceImage()
    }

    /// 把此刻的内容画成图，换到图形层上；图的宽度变了才重做滚动动画
    private func replaceImage() {
        // 最后一份只要够盖住可视宽度，不用画满整份
        let width = unitWidth * CGFloat(copies - 1) + view.bounds.width
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if let image = makeImage(width: width) {
            contentLayer.contents = image
        }
        contentLayer.frame = CGRect(x: 0, y: 0, width: width, height: StatusMarquee.barHeight)
        CATransaction.commit()

        guard width != animatedWidth else { return }
        animatedWidth = width
        contentLayer.removeAnimation(forKey: StatusMarquee.animationKey)
        // 位移动画：图从原位往左挪正好一份的宽度，挪完跳回原位。两份内容一样，跳的那一下看不出来
        let animation = CABasicAnimation(keyPath: "position.x")
        animation.fromValue = width / 2
        animation.toValue = width / 2 - unitWidth
        animation.duration = Double(unitWidth / StatusMarquee.speed)
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        contentLayer.add(animation, forKey: StatusMarquee.animationKey)
    }

    private static let animationKey = "scroll"

    private static let centeredParagraph: NSParagraphStyle = {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        return style
    }()
    private static let labelLineHeight = ("字" as NSString).size(withAttributes: labelAttributes).height
    private static let valueLineHeight = ("0" as NSString).size(withAttributes: valueAttributes).height

    /// 画一份内容的底。只在启动和像素密度变化时画
    private func makeBaseImage() -> CGImage? {
        let width = unitWidth - StatusMarquee.spacing
        let scale = self.scale
        guard let context = CGContext(data: nil, width: Int((width * scale).rounded()), height: Int(StatusMarquee.barHeight * scale),
                                      bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.scaleBy(x: scale, y: scale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        var x: CGFloat = 0
        for (index, entry) in StatusMarquee.entries.enumerated() {
            StatusMarquee.drawBase(entry, icon: StatusMarquee.icons[index], atX: x)
            x += entry.width + StatusMarquee.spacing
        }
        NSGraphicsContext.restoreGraphicsState()
        return context.makeImage()
    }

    /// 一份内容里不会变的部分：圆角底、进度条的槽、图标、标签、走势的槽
    private static func drawBase(_ entry: Entry, icon: CGImage?, atX x: CGFloat) {
        let height = barHeight
        // 填底之前设色。画字会顺手把当前填充色改掉，所以凡是要填色的地方都自己设一遍
        background.setFill()
        NSBezierPath(roundedRect: NSRect(x: x, y: 0, width: entry.width, height: height),
                     xRadius: cornerRadius, yRadius: cornerRadius).fill()
        trackColor.setFill()
        NSBezierPath(roundedRect: trackRect(entry, atX: x), xRadius: 1, yRadius: 1).fill()
        lineTrackColor.setFill()
        NSBezierPath(roundedRect: lineRect(entry, atX: x), xRadius: 2, yRadius: 2).fill()

        if let icon {
            let iconWidth = CGFloat(icon.width) / 2, iconHeight = CGFloat(icon.height) / 2   // 图标是按两倍像素密度画的，这里换回成点
            NSGraphicsContext.current?.cgContext.draw(icon, in: NSRect(x: x + sideInset + (iconSlot.width - iconWidth) / 2,
                                                                       y: (height - iconHeight) / 2, width: iconWidth, height: iconHeight))
        }
        (entry.label as NSString).draw(at: NSPoint(x: x + entry.labelX, y: (height - labelLineHeight) / 2), withAttributes: labelAttributes)
    }

    private static func trackRect(_ entry: Entry, atX x: CGFloat) -> NSRect {
        NSRect(x: x + sideInset, y: 0, width: entry.width - sideInset * 2, height: trackHeight)
    }

    private static func lineRect(_ entry: Entry, atX x: CGFloat) -> NSRect {
        NSRect(x: x + entry.lineX, y: (barHeight - sparklineSize.height) / 2, width: sparklineSize.width, height: sparklineSize.height)
    }

    /// 整条内容的图：贴上底，再画会变的三样（数值、进度条的填色、走势线）；后面几份把第一份原样贴过去
    private func makeImage(width: CGFloat) -> CGImage? {
        guard let context = bitmapContext(width: width) else { return nil }
        context.scaleBy(x: scale, y: scale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        defer {
            NSGraphicsContext.restoreGraphicsState()
            context.scaleBy(x: 1 / scale, y: 1 / scale)      // 这张位图下一秒还要用，缩放撤回去
        }

        if let base = baseImage {
            context.draw(base, in: CGRect(x: 0, y: 0, width: unitWidth - StatusMarquee.spacing, height: StatusMarquee.barHeight))
        }
        let values = StatusMarquee.entries.map { $0.read(latest) }
        var x: CGFloat = 0
        for (index, entry) in StatusMarquee.entries.enumerated() {
            StatusMarquee.drawLive(entry, value: values[index], line: history[index], atX: x)
            x += entry.width + StatusMarquee.spacing
        }

        if copies > 1, let first = context.makeImage() {
            let fullCopy = unitWidth - StatusMarquee.spacing
            for copy in 1..<copies {
                let origin = CGFloat(copy) * unitWidth
                let piece = min(fullCopy, width - origin)        // 最后一份只需要这么宽
                guard piece > 0,
                      let cropped = first.cropping(to: CGRect(x: 0, y: 0, width: Int((piece * scale).rounded()), height: first.height)) else { break }
                context.draw(cropped, in: CGRect(x: origin, y: 0, width: piece, height: StatusMarquee.barHeight))
            }
        }
        return context.makeImage()
    }

    /// 画整条内容用的那张位图。大小没变就接着用，用之前清空
    private func bitmapContext(width: CGFloat) -> CGContext? {
        let pixelWidth = Int((width * scale).rounded())
        let pixelHeight = Int(StatusMarquee.barHeight * scale)
        if let context = imageContext, context.width == pixelWidth, context.height == pixelHeight {
            context.clear(CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight))
            return context
        }
        guard pixelWidth > 0,
              let context = CGContext(data: nil, width: pixelWidth, height: pixelHeight, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        imageContext = context
        return context
    }

    /// 一份内容里会变的部分：数值、进度条的填色、走势线
    private static func drawLive(_ entry: Entry, value: Double?, line: [Double], atX x: CGFloat) {
        let height = barHeight
        let state = value.map(entry.state) ?? .normal
        let accent = state.color(tint: entry.tint)     // 进度条和走势线
        let valueColor = state.color(tint: .white)     // 数值

        if let value {
            let track = trackRect(entry, atX: x)
            let filled = NSRect(x: track.minX, y: track.minY, width: max(trackHeight, track.width * CGFloat(entry.fraction(of: value))), height: track.height)
            accent.setFill()
            NSBezierPath(roundedRect: filled, xRadius: 1, yRadius: 1).fill()
        }

        let text = value.map(entry.format) ?? unavailable
        var attributes = valueAttributes
        attributes[.foregroundColor] = valueColor
        attributes[.paragraphStyle] = centeredParagraph
        // 数值在定宽的区域里居中：让排版自己居中，不先量一遍宽度
        (text as NSString).draw(in: NSRect(x: x + entry.valueX, y: (height - valueLineHeight) / 2, width: entry.valueWidth, height: valueLineHeight),
                                withAttributes: attributes)

        // 走势：最新的一个点在最右边。纵轴按这 30 秒里的最高最低自动放大，不按总量画：
        // 按总量画的话，内存这种大量程里的小跳动连一个像素都不到，就成了直线
        guard line.count >= 2 else { return }
        var low = line.min() ?? 0
        var high = line.max() ?? 0
        if high - low < entry.lineSpan {
            let middle = (low + high) / 2
            low = middle - entry.lineSpan / 2
            high = middle + entry.lineSpan / 2
        }
        let rect = lineRect(entry, atX: x)
        let innerHeight = rect.height - 3
        let step = rect.width / CGFloat(historyLimit - 1)   // 每个点占的宽度固定，线往左推
        let path = NSBezierPath()
        path.lineWidth = 1.5
        for (i, v) in line.enumerated() {
            let point = NSPoint(x: rect.maxX - CGFloat(line.count - 1 - i) * step,
                                y: rect.minY + 1.5 + CGFloat(((v - low) / (high - low)).clamped(to: 0...1)) * innerHeight)
            if i == 0 { path.move(to: point) } else { path.line(to: point) }
        }
        // 线下面铺一层淡色，起伏更醒目
        let filled = path.copy() as! NSBezierPath
        filled.line(to: NSPoint(x: rect.maxX, y: rect.minY))
        filled.line(to: NSPoint(x: rect.maxX - CGFloat(line.count - 1) * step, y: rect.minY))
        filled.close()
        accent.withAlphaComponent(0.22).setFill()
        filled.fill()

        accent.setStroke()
        path.stroke()
    }

    /// 把系统的图标画出来，整体染成指定的颜色
    private static func tintedIcon(_ name: String, _ color: NSColor) -> CGImage? {
        let scale: CGFloat = 2
        let configuration = NSImage.SymbolConfiguration(pointSize: 13, weight: .medium)
        guard let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil)?.withSymbolConfiguration(configuration),
              let context = CGContext(data: nil, width: Int(iconSlot.width * scale), height: Int(iconSlot.height * scale),
                                      bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }

        context.scaleBy(x: scale, y: scale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        let size = symbol.size
        symbol.draw(in: NSRect(x: (iconSlot.width - size.width) / 2, y: (iconSlot.height - size.height) / 2, width: size.width, height: size.height))
        NSGraphicsContext.restoreGraphicsState()

        // 只保留刚画出来的形状，颜色一律换成要的颜色
        context.setBlendMode(.sourceIn)
        context.setFillColor(color.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: iconSlot.width, height: iconSlot.height))
        return context.makeImage()
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(range.upperBound, Swift.max(range.lowerBound, self))
    }
}

/// 放条的视图：大小变了通知一声，好重配份数。大小没变就不出声
private final class MarqueeView: NSView {
    var onResize: (() -> Void)?
    private var lastSize = NSSize.zero

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        guard newSize != lastSize else { return }
        lastSize = newSize
        onResize?()
    }
}
