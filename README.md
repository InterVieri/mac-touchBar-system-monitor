# mac-touchBar-system-monitor

[![Swift](https://img.shields.io/badge/Swift-5.7%2B-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-macOS%2013%2B-blue.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

[English](README.md) | [简体中文](README_CN.md)

A hardware monitor that lives on the MacBook Pro Touch Bar. Every reading is on the bar at all times and scrolls left on its own. There is nothing to click, and nothing on the desktop.

It reads the hardware directly: CPU and memory through the kernel interfaces, temperatures and fan speeds through the SMC, GPU clock and video memory through IOKit. It never launches helper processes, and it shows `--` for anything it cannot read instead of making a number up.

## Preview

The Touch Bar cannot be captured with the system screenshot tool. The images below are the bar's rendered output, taken from the running app and split into four parts.

CPU load and memory:

![CPU load and memory](screenshots/bar-1.png)

Temperatures: CPU package, hottest core, CPU proximity, GPU core:

![Temperatures](screenshots/bar-2.png)

Temperatures: heat pipe, logic board, battery:

![More temperatures](screenshots/bar-3.png)

Fan speeds, GPU clock and video memory:

![Fans and GPU](screenshots/bar-4.png)

## What is on the bar

| Group | Items |
|---|---|
| CPU | Total load |
| Memory | Used, cached, free |
| Temperatures | CPU package, hottest core, CPU proximity, GPU core, heat pipe, logic board, battery |
| Fans | Speed of fan 1 and fan 2 |
| GPU | Core clock, video memory in use |

Each block has a colored icon, the value, a line chart of the last 30 seconds, and a progress bar along the bottom edge. A value turns yellow or orange-red when it crosses a threshold:

| Item | Yellow | Orange-red |
|---|---|---|
| CPU package temperature | 97 °C and above | 99 °C and above |
| Hottest core temperature | 95 °C and above | 99 °C and above |
| CPU proximity and logic board temperature | 80 °C and above | 90 °C and above |
| GPU core temperature | 85 °C and above | 95 °C and above |
| Heat pipe temperature | 75 °C and above | 85 °C and above |
| Battery temperature | 45 °C and above | 55 °C and above |
| CPU load | 50 % and above | 85 % and above |
| Memory used | 80 % of RAM and above | 92 % of RAM and above |

Other behavior:

- **Scrolling**: the bar moves left at 36 points per second and loops forever. One copy of the content is wider than the Touch Bar, so it always scrolls.
- **Stays put**: the bar is presented as a system-modal Touch Bar and remains there when you switch apps.
- **Menu bar item**: a thermometer icon with a single entry, "Quit System Monitor" (⌘Q).
- **Launch at login**: the app registers itself with the system the first time it runs. Turn it off in System Settings → General → Login Items & Extensions. The app does not turn it back on.
- **Footprint**: about 1 % to 4 % CPU and about 25 MB of memory on the machine listed below.

## Requirements

- A MacBook Pro with a Touch Bar. On a Mac without one, nothing is shown.
- macOS 13 or later.
- Swift 5.7 or later to build. Building and packaging need no administrator access.

Tested on a MacBook Pro 16-inch 2019 (MacBookPro16,1, Core i9-9980HK, Radeon Pro 5500M with 8 GB) with macOS 26.6.2 and Swift 6.3.3.

## Install

### Build and package

```bash
git clone https://github.com/InterVieri/mac-touchBar-system-monitor.git
cd mac-touchBar-system-monitor
./package.sh
```

`package.sh` quits any running SystemMonitor, builds the package and creates `SystemMonitor.app` in the repository directory. At the end it asks whether to run a test. Press Enter to skip.

Run it from inside the repository directory as `./package.sh`. The script quits the running copy by process name, so starting it by its full path also terminates the shell that started it.

### Install

```bash
cp -R SystemMonitor.app /Applications/
open /Applications/SystemMonitor.app
```

`./install.sh` does the same with a confirmation prompt and an administrator password.

The app is not signed. A copy built on the same Mac opens directly. On another Mac, macOS may ask you to allow it in System Settings → Privacy & Security the first time.

## Use

- After launch the bar appears on the Touch Bar. The Dock and the desktop show nothing.
- To quit, click the thermometer icon in the menu bar and choose "Quit System Monitor".
- The Touch Bar turns off by itself after a while without input. That is macOS saving power. It is independent of the display sleep timer, and moving the mouse or touching a key brings the bar back.

## Uninstall

1. Quit the app from the menu bar item.
2. If you also want the login item gone, turn SystemMonitor off in System Settings → General → Login Items & Extensions.
3. Delete `/Applications/SystemMonitor.app`, or run `./uninstall.sh`.

## Adapt it to another Mac

The sensor keys were verified on the model listed above only. Everything that is specific to it is in a few places:

- Temperature and fan keys: `temperatures()` and `fanSpeeds()` in `Utilities/SystemInfoFetcher.swift`.
- Items on the bar, color thresholds, span of the line charts, full-scale speed of the fans and the scroll speed: `entries` and `speed` in `Utilities/StatusMarquee.swift`.
- Video memory size: `videoMemoryTotalBytes` in `Utilities/StatusMarquee.swift`.
- Sampling interval: `refreshInterval` in `Models/StatsUpdateTimer.swift`.

## How it works

- **Staying on the Touch Bar**: the bar is presented with `presentSystemModalTouchBar(_:placement:systemTrayItemIdentifier:)`, together with two functions from the private `DFRFoundation` framework. Their declarations are in `CTouchBarPrivate/include/TouchBarPrivateApi.h`, which comes from MTMR.
- **Scrolling**: the whole strip is one bitmap on a layer that Core Animation shifts in an endless loop. Once per second only the values, progress bars and line charts are redrawn on top of a cached base image.
- **Readings**: CPU load and memory from the kernel's `host_statistics` calls, temperatures and fan speeds through `IOConnectCallStructMethod` to `AppleSMC`, GPU clock and video memory from the accelerator node's `PerformanceStatistics`.

GPU utilization is not shown on purpose. On this GPU the available utilization readings did not match `powermetrics`, so only the clock and the memory figures are displayed.

The Touch Bar functions are private API and may stop working in a future macOS release.

## Known limits

- GPU utilization is not displayed. See above.
- A GPU clock of `0MHz` means the discrete GPU is asleep.
- Launch at login is registered and enabled in the system's login item database. A real restart has not been tested.
- GPU clock and video memory are refreshed every 5 seconds. Everything else is refreshed every second.
- Two of the temperature keys, heat pipe and logic board, are not named by iStats either. Their names come from measurements on this one machine.

## Also in this package

**ClaudeHelpTool** is a second executable in the same package: a small reference app for Claude Code commands. `swift build` builds both programs. `./package-help.sh` packages `ClaudeHelpTool.app`.

## License

MIT. See [LICENSE](LICENSE).

## Acknowledgments

- The Touch Bar presentation calls and the private declarations come from [MTMR](https://github.com/Toxblh/MTMR) (MIT License).
- The SMC request layout follows the approach of [iStats](https://github.com/Chris911/iStats).

## Author

[@InterVieri](https://github.com/InterVieri)
