import Cocoa
import Combine
import os
import ServiceManagement
import TouchBarPrivateApi

private let log = Logger(subsystem: "com.local.SystemMonitor", category: "touchbar")

extension NSTouchBarItem.Identifier {
    /// 整条滚动的监控数字
    static let marquee = NSTouchBarItem.Identifier("com.local.SystemMonitor.marquee")
    /// 右边控制条里那个小按钮。系统靠它的编号把常驻条和控制条对上，条被别的程序顶掉时点它重新顶上
    static let controlStrip = NSTouchBarItem.Identifier("com.local.SystemMonitor.controlStrip")
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSTouchBarDelegate {
    private let touchBar = NSTouchBar()
    private let marquee = StatusMarquee()
    private lazy var marqueeItem: NSCustomTouchBarItem = {
        // 系统来取条上的项目，说明这条已经被接进触控栏
        log.notice("系统来取条上的项目了")
        let item = NSCustomTouchBarItem(identifier: .marquee)
        item.view = self.marquee.view
        return item
    }()
    private let controlStripItem = NSCustomTouchBarItem(identifier: .controlStrip)
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)   // 菜单栏上那个温度计图标
    private let statsTimer = StatsUpdateTimer()
    private var statsSubscription: AnyCancellable?
    private var hasLoggedStats = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBarItem()
        registerLaunchAtLogin()
        setupControlStripPresence()
        touchBar.delegate = self
        touchBar.defaultItemIdentifiers = [.marquee]
        presentTouchBar()
        logState("顶条之后")

        statsSubscription = statsTimer.$systemStats
            .receive(on: DispatchQueue.main)
            .sink { [marquee] stats in
                marquee.update(with: stats)
                self.logFirstStats(stats)
            }

        // 启动两秒后再看一次：条有没有被系统接住、条上的视图有没有进到触控栏窗口里
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.logState("启动两秒后")
        }

        // 切到别的程序时，有的程序会把这条顶掉。和 MTMR 一样，每次切换程序都重新顶上
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(presentTouchBar),
                                                           name: NSWorkspace.didActivateApplicationNotification, object: nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        // 退出前把常驻条和控制条按钮收掉，别在触控栏上留残影
        NSTouchBar.dismissSystemModalTouchBar(touchBar)
        NSTouchBarItem.removeSystemTrayItem(controlStripItem)
        DFRElementSetControlStripPresenceForIdentifier(.controlStrip, false)
    }

    /// 常驻这条条。以“系统模态”的方式顶上去，切换到别的程序也一直在
    @objc private func presentTouchBar() {
        NSTouchBar.presentSystemModalTouchBar(touchBar, placement: 1, systemTrayItemIdentifier: .controlStrip)
    }

    private func logState(_ moment: String) {
        let windows = NSApp.windows
            .map { "\(Int($0.frame.width))x\(Int($0.frame.height))" + ($0.isVisible ? "显示中" : "没显示") }
            .joined(separator: " ")
        let inWindow = marquee.view.window != nil
        let visibleWidth = Int(marquee.view.bounds.width)
        log.notice("\(moment, privacy: .public)：条上视图在窗口里=\(inWindow ? "是" : "否", privacy: .public) 可视宽度=\(visibleWidth) 本程序名下的窗口=[\(windows, privacy: .public)]")
    }

    /// 第一次读到传感器时记一条，和外面的读数对得上对不上有据可查
    private func logFirstStats(_ stats: SystemStats) {
        guard !hasLoggedStats, !stats.temperatures.isEmpty else { return }
        hasLoggedStats = true
        let temperatures = stats.temperatures
            .map { "\($0.label)=\($0.value.map { String(format: "%.1f", $0) } ?? "--")" }
            .joined(separator: " ")
        let fans = stats.fanSpeeds.map { $0.map(String.init) ?? "--" }.joined(separator: "/")
        log.notice("第一次取数：风扇=\(fans, privacy: .public) 温度=\(temperatures, privacy: .public) 已用=\(Int((stats.memoryUsed ?? 0) / 1_048_576))MB")
    }

    /// 菜单栏上的图标，点开只有一个“退出”
    private func setupMenuBarItem() {
        if let image = Self.symbol("thermometer.medium") {
            // 交给系统按菜单栏的深浅配色，图标自己不带颜色
            image.isTemplate = true
            statusItem.button?.image = image
        }
        let menu = NSMenu()
        menu.addItem(withTitle: "退出 System Monitor", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
    }

    /// 开机启动：向系统登记一次。登记过就不再动——
    /// 用户要是在系统设置的“登录项”里把它关了，程序不该每次启动又给打开
    private func registerLaunchAtLogin() {
        let key = "launchAtLoginRequested"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        do {
            try SMAppService.mainApp.register()
        } catch {
            // 没登记上就不记这一笔，下次启动再试
            log.error("登记开机启动失败：\(error.localizedDescription, privacy: .public)")
            return
        }
        UserDefaults.standard.set(true, forKey: key)
        log.notice("已登记开机启动，系统给的状态=\(SMAppService.mainApp.status.rawValue)（0 找不到，1 没登记，2 已启用，3 等用户批准）")
    }

    private func setupControlStripPresence() {
        // 本程序成为前台时，常驻条左上角不冒出关闭小盒
        DFRSystemModalShowsCloseBoxWhenFrontMost(false)

        // 按钮上显示系统图标；系统给不出这个图标时，按钮就显示“温度”两个字，照样能点
        let button = NSButton(title: "温度", target: self, action: #selector(presentTouchBar))
        if let image = Self.symbol("thermometer.medium") {
            button.image = image
            button.imagePosition = .imageOnly
        }
        button.imageScaling = .scaleProportionallyDown
        controlStripItem.view = button
        NSTouchBarItem.addSystemTrayItem(controlStripItem)
        DFRElementSetControlStripPresenceForIdentifier(.controlStrip, true)
    }

    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        identifier == .marquee ? marqueeItem : nil
    }

    private static func symbol(_ name: String) -> NSImage? {
        NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 16, weight: .medium))
    }
}
