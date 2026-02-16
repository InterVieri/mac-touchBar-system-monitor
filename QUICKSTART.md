# Quick Start Guide - System Monitor

## Prerequisites

- macOS 12.0 or later
- Xcode 14+ (includes Swift compiler)

## Option 1: Quick Build with SwiftC (Fastest)

Open Terminal and run:

```bash
cd ~/SystemMonitor

# Compile directly
swiftc -o SystemMonitor \
    SystemMonitorApp.swift \
    Models/*.swift \
    Views/*.swift \
    Views/Components/*.swift \
    Utilities/*.swift \
    -framework Cocoa -framework SwiftUI -framework IOKit

# Run the app
./SystemMonitor
```

## Option 2: Swift Package Manager

```bash
cd ~/SystemMonitor
swift build
swift run
```

## Option 3: Create Xcode Project (For Development)

1. Open Xcode
2. File → New → Project
3. Select **macOS** → **App**
4. Fill in:
   - Product Name: `SystemMonitor`
   - Team: None (for local development)
   - Organization Identifier: `com.local`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: None
5. Save to: `~/SystemMonitor/SystemMonitorXcode`
6. In Xcode Navigator:
   - Delete `SystemMonitorApp.swift` and `ContentView.swift` (default files)
   - Right-click project → Add Files to "SystemMonitor"
   - Select all `.swift` files from `~/SystemMonitor`
   - Make sure "Copy items if needed" is **unchecked**
   - Make sure all files are added to the target
7. Add `Resources/Info.plist` to the project
8. Select the project in Navigator → Target → Info tab
   - Set "LSUIElement" to "YES" (to hide from Dock)
9. Build and Run (⌘R)

## Stopping the App

Since the window has no close button by default:
- Press `⌘Q` to quit
- Right-click the close button that appears on hover
- Or force quit: Activity Monitor → System Monitor → Quit Process

## Building from Command Line

```bash
# Using the build script
cd ~/SystemMonitor
./build.sh
```

## Troubleshooting

**Q: App doesn't appear after building**
- Check that no other instances are running: `ps aux | grep SystemMonitor`
- The app window is semi-transparent - look carefully

**Q: Getting compilation errors**
- Make sure you're using macOS 12+
- Update Xcode to the latest version
- Run `xcode-select --install` to ensure command line tools are installed

**Q: Window can't be moved**
- Click and drag on any part of the window background
- The window should move with your mouse

**Q: Network stats showing 0**
- Wait 2-3 refresh cycles for network delta calculation
- Make sure you have active network activity

## Tips

- **Change refresh rate**: Edit `StatsUpdateTimer.swift` → `refreshInterval`
- **Adjust colors**: Edit `HUDStyle.swift` color definitions
- **Resize window**: Edit `MonitorWindow.swift` → `.frame(width:height:)`
- **Always on top**: The window uses `.floating` level by default
