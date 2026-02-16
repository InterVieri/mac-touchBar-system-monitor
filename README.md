# System Monitor

[![Swift](https://img.shields.io/badge/Swift-5.7-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-macOS-blue.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A lightweight macOS system monitoring application with a game HUD-style interface. Monitor your system's CPU, memory, GPU, disk, and network usage in real-time with a sleek floating window.

## Preview

<p align="center">
  <img src="Assets/screenshot.png" alt="System Monitor Screenshot" width="300">
</p>

## Features

- **Real-time CPU Monitoring** - Track CPU utilization percentage
- **Memory Usage** - Display used/total RAM with visual indicators
- **GPU Status** - Monitor GPU usage via IOKit
- **Disk Usage** - Storage space monitoring with progress bars
- **Network Speed** - Real-time upload/download bandwidth tracking
- **Floating Window** - Always-on-top, draggable window
- **HUD Style UI** - Neon color scheme with glow effects
- **Auto-refresh** - Configurable update intervals (default: 2.5s)
- **Minimal Resource Footprint** - Built with native macOS APIs

## Color Scheme

| Component | Color | Hex |
|-----------|-------|-----|
| CPU | Cyan | `#00FFFF` |
| Memory | Green | `#00FF00` |
| GPU | Orange | `#FF8800` |
| Disk | Purple | `#FF00FF` |
| Network | Yellow | `#FFFF00` |

## Requirements

- macOS 12.0 (Monterey) or later
- Xcode 14.0+ (for building)
- Swift 5.7+

## Installation

### Option 1: Download Pre-built Release

1. Download the latest `.app` bundle from the [Releases](../../releases) page
2. Move `SystemMonitor.app` to `/Applications`
3. Right-click and select "Open" (first run only, due to unsigned app)

### Option 2: Build from Source

```bash
# Clone the repository
git clone https://github.com/InterVieri/SystemMonitor.git
cd SystemMonitor

# Build using Swift Package Manager
swift build

# Run the application
swift run
```

### Option 3: Build and Package

```bash
# Build and create .app bundle
./build.sh
./package.sh

# Install to /Applications (optional)
./install.sh
```

### Option 4: Xcode Project

1. Open Xcode
2. Create a new macOS App project
3. Add all `.swift` files to the target
4. Build and run (⌘R)

## Usage

### Starting the App

```bash
# From Applications
open /Applications/SystemMonitor.app

# Or from command line
open SystemMonitor.app
```

### Window Controls

- **Drag**: Click and drag anywhere on the window to move it
- **Close**: Use ⌘Q or the close button that appears on hover
- **Always on Top**: The window floats above other windows automatically

### Uninstall

```bash
# Run the uninstall script
./uninstall.sh

# Or manually remove
sudo rm -rf /Applications/SystemMonitor.app
```

## Project Structure

```
SystemMonitor/
├── SystemMonitorApp.swift          # App entry point & delegate
├── Models/
│   ├── SystemStats.swift           # System stats data model
│   └── StatsUpdateTimer.swift      # Update timer management
├── Views/
│   ├── MonitorWindow.swift         # Main floating window view
│   └── Components/
│       ├── CPUMonitorView.swift    # CPU monitor component
│       ├── MemoryMonitorView.swift # Memory monitor component
│       ├── GPUMonitorView.swift    # GPU monitor component
│       ├── DiskMonitorView.swift   # Disk monitor component
│       ├── NetworkMonitorView.swift # Network monitor component
│       └── TemperatureMonitorView.swift # Temperature monitoring
├── Utilities/
│   ├── SystemInfoFetcher.swift     # Core system info fetching
│   └── HUDStyle.swift              # HUD style & color definitions
├── Resources/
│   ├── Info.plist                  # App configuration
│   └── Assets.xcassets/            # App resources
├── Package.swift                   # SPM package definition
├── build.sh                        # Build script
├── package.sh                      # Packaging script
├── install.sh                      # Installation script
└── uninstall.sh                    # Uninstallation script
```

## Customization

### Change Refresh Interval

Edit `Models/StatsUpdateTimer.swift`:

```swift
var refreshInterval: TimeInterval = 2.5  // Change to desired seconds
```

### Modify Colors

Edit `Utilities/HUDStyle.swift`:

```swift
static let cpuColor = Color(red: 0.0, green: 1.0, blue: 1.0)
```

### Adjust Window Size

Edit `SystemMonitorApp.swift`:

```swift
let windowWidth: CGFloat = 200
let windowHeight: CGFloat = 500
```

## Technical Details

### System APIs Used

- `host_processor_info()` - CPU statistics via Mach kernel
- `host_statistics()` - Memory statistics
- `IOKit` - GPU and hardware information
- `URL.resourceValues` - Disk usage
- `ProcessExecution` - Network stats via `netstat` command

### Window Properties

- **Style**: Borderless, transparent background
- **Level**: `.floating` (always on top)
- **Behavior**: Joins all spaces, full-screen auxiliary
- **Interaction**: Movable by window background

## Troubleshooting

### App doesn't appear after launch
- Check if an instance is already running: `ps aux | grep SystemMonitor`
- The window has a transparent background - look carefully
- Try clicking the Dock icon to bring it to front

### Network stats showing 0
- Network statistics calculate deltas between samples
- Wait 2-3 refresh cycles (~7-10 seconds) for data to appear

### GPU usage always shows 0
- macOS has limited GPU monitoring APIs
- The app uses IOKit registry as an approximation
- This is a known limitation of the platform

### First run won't open
Since the app is unsigned, you may need to:
1. Go to "System Preferences" → "Security & Privacy"
2. Click "Open Anyway" button
3. Or right-click the app and select "Open"

## Roadmap

- [ ] Battery percentage monitoring
- [ ] Fan speed tracking
- [ ] Multi-monitor support
- [ ] User preferences window
- [ ] Multiple color themes
- [ ] Mini mode (compact view)
- [ ] Click-through mode
- [ ] Save window position
- [ ] Code signing for distribution

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with [Swift](https://swift.org) and [SwiftUI](https://developer.apple.com/xcode/swiftui/)
- Inspired by game HUD interfaces and system monitoring tools
- Uses native macOS APIs for optimal performance

## Author

Created by [@InterVieri](https://github.com/InterVieri)

---

**Note**: This is a personal project for educational purposes. Use at your own risk.
