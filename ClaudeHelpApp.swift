import Cocoa
import SwiftUI

@main
struct ClaudeHelpApp: App {
    @NSApplicationDelegateAdaptor(ClaudeHelpAppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class ClaudeHelpAppDelegate: NSObject, NSApplicationDelegate {
    var helpWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let windowWidth = HelpStyle.windowWidth
            let windowHeight = HelpStyle.windowHeight
            let x = screenFrame.maxX - windowWidth - 20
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
            window.isReleasedWhenClosed = false

            let contentView = HelpWindow()
            window.contentView = NSHostingView(rootView: contentView)

            window.makeKeyAndOrderFront(nil)
            window.orderFrontRegardless()

            self.helpWindow = window
        }

        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag, let window = helpWindow {
            window.setIsVisible(true)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
