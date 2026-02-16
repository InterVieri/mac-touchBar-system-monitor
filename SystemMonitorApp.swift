import Cocoa
import SwiftUI

@main
struct SystemMonitorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var monitorWindow: NSWindow?
    var contentView: MonitorWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("SystemMonitor: application starting...")

        // 获取主屏幕并计算中心位置
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let windowWidth: CGFloat = 200
            let windowHeight: CGFloat = 500
            let x = screenFrame.midX - windowWidth / 2
            let y = screenFrame.midY - windowHeight / 2

            let window = NSWindow(
                contentRect: NSRect(x: x, y: y, width: windowWidth, height: windowHeight),
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )

            window.level = .floating
            window.isMovableByWindowBackground = true
            window.backgroundColor = .clear
            window.titlebarAppearsTransparent = true
            window.hasShadow = true
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

            let contentView = MonitorWindow()
            self.contentView = contentView
            window.contentView = NSHostingView(rootView: contentView)

            window.makeKeyAndOrderFront(nil)
            window.orderFrontRegardless()

            self.monitorWindow = window
        }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        print("SystemMonitor: app launched successfully!")
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // 当点击 Dock 图标时显示窗口
        if !flag, let window = monitorWindow {
            window.setIsVisible(true)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false  // 不因关闭窗口而退出应用
    }
}
