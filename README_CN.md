# mac-touchBar-system-monitor

[![Swift](https://img.shields.io/badge/Swift-5.7%2B-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-macOS%2013%2B-blue.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

[English](README.md) | [简体中文](README_CN.md)

一个常驻在 MacBook Pro 触控栏上的硬件监控条。所有读数一直摆在触控栏上，自己往左滚。不用点击，桌面上也不出现任何东西。

它直接读硬件：CPU 和内存走内核接口，温度和风扇转速走 SMC（主板上的系统管理控制器），显卡核心频率和显存走 IOKit。它不启动任何外部进程；读不到的就显示 `--`，不编数。

## 预览

系统的截图工具截不了触控栏。下面四张图是程序运行时渲染出来的那条画面，从运行中的程序里取出，按项切成四段。

CPU 占用和内存：

![CPU 占用和内存](screenshots/bar-1.png)

温度：封装、最热核、CPU 旁、显卡核心：

![温度](screenshots/bar-2.png)

温度：热管、主板、电池：

![更多温度](screenshots/bar-3.png)

风扇转速、显卡核心频率、显存：

![风扇和显卡](screenshots/bar-4.png)

## 触控栏上有什么

| 分组 | 项目 |
|---|---|
| CPU | 整机占用 |
| 内存 | 已用、缓存、空闲 |
| 温度 | CPU 封装、最热的核心、CPU 旁、显卡核心、热管、主板、电池 |
| 风扇 | 风扇 1、风扇 2 的转速 |
| 显卡 | 核心频率、显存占用 |

每一块里有一个彩色图标、数值、最近 30 秒的走势线，底边还有一条进度条。数值过了档位会变黄或变橙红：

| 项目 | 黄 | 橙红 |
|---|---|---|
| CPU 封装温度 | 97 °C 及以上 | 99 °C 及以上 |
| 最热核温度 | 95 °C 及以上 | 99 °C 及以上 |
| CPU 旁、主板温度 | 80 °C 及以上 | 90 °C 及以上 |
| 显卡核心温度 | 85 °C 及以上 | 95 °C 及以上 |
| 热管温度 | 75 °C 及以上 | 85 °C 及以上 |
| 电池温度 | 45 °C 及以上 | 55 °C 及以上 |
| CPU 占用 | 50 % 及以上 | 85 % 及以上 |
| 已用内存 | 占物理内存 80 % 及以上 | 92 % 及以上 |

其他行为：

- **滚动**：每秒往左走 36 点，无限循环。一份内容比触控栏宽，所以一直在滚。
- **常驻**：以「系统模态」的方式顶在触控栏上，切换应用也还在。
- **菜单栏图标**：一个温度计图标，点开只有一项「退出 System Monitor」，快捷键 ⌘Q。
- **开机启动**：第一次运行时程序自己向系统登记。想关掉，去系统设置 → 通用 → 登录项与扩展。程序不会每次启动再把它打开。
- **占用**：在下面那台机器上，处理器占用约 1 % 到 4 %，内存约 25 MB。

## 系统要求

- 带触控栏的 MacBook Pro。没有触控栏的机器上不会显示任何东西。
- macOS 13 或更新。
- 编译需要 Swift 5.7 或更新。编译和打包不需要管理员权限。

实测环境：MacBook Pro 16 英寸 2019 款（MacBookPro16,1，Core i9-9980HK，Radeon Pro 5500M 8 GB），macOS 26.6.2，Swift 6.3.3。

## 安装

### 编译并打包

```bash
git clone https://github.com/InterVieri/mac-touchBar-system-monitor.git
cd mac-touchBar-system-monitor
./package.sh
```

`package.sh` 会先结束正在运行的 SystemMonitor，然后编译，在仓库目录里生成 `SystemMonitor.app`。最后它会问要不要试运行，直接回车跳过。

要在仓库目录里用 `./package.sh` 运行它。这个脚本是按进程名结束正在运行的那份的，用完整路径去启动它，会把它所在的那个终端一起结束掉。

### 装进应用程序

```bash
cp -R SystemMonitor.app /Applications/
open /Applications/SystemMonitor.app
```

`./install.sh` 做的是同样的事，会先让你确认，并且需要管理员密码。

这个程序没有签名。在同一台 Mac 上编译出来的可以直接打开。拷到别的 Mac 上，第一次打开时系统可能要你去「系统设置 → 隐私与安全性」里允许。

## 使用

- 启动后触控栏上出现这条。程序坞和桌面上不出现任何东西。
- 退出：点菜单栏上的温度计图标，选「退出 System Monitor」。
- 触控栏在一段时间没有人操作后会自己熄灭。这是 macOS 的省电行为，和主屏的关闭时间各算各的。动一下鼠标或按一下键，这条就回来。

## 卸载

1. 从菜单栏图标退出程序。
2. 想连开机启动一并清掉的话，去系统设置 → 通用 → 登录项与扩展，把 SystemMonitor 关掉。
3. 删除 `/Applications/SystemMonitor.app`，或者运行 `./uninstall.sh`。

## 换到别的 Mac 上用

传感器的键名只在上文那一个机型上实测过。和机型有关的东西集中在下面几处：

- 温度和风扇的键名：`Utilities/SystemInfoFetcher.swift` 里的 `temperatures()` 和 `fanSpeeds()`。
- 触控栏上显示哪些项、变色的档位、走势线的跨度、风扇的满格转速、滚动速度：`Utilities/StatusMarquee.swift` 里的 `entries` 和 `speed`。
- 显存总量：`Utilities/StatusMarquee.swift` 里的 `videoMemoryTotalBytes`。
- 取数间隔：`Models/StatsUpdateTimer.swift` 里的 `refreshInterval`。

## 它是怎么做的

- **常驻**：用 `presentSystemModalTouchBar(_:placement:systemTrayItemIdentifier:)` 把这条顶上触控栏，配合系统私有库 `DFRFoundation` 里的两个函数。它们的声明在 `CTouchBarPrivate/include/TouchBarPrivateApi.h`，这份声明取自 MTMR。
- **滚动**：整条内容是一张位图，放在一个图层上，由 Core Animation 做无限循环的位移动画。每秒只把会变的数值、进度条和走势线，在一张缓存好的底图上重画一遍。
- **读数**：CPU 占用和内存来自内核的 `host_statistics` 系列接口；温度和风扇通过 `IOConnectCallStructMethod` 直接问 `AppleSMC`；显卡核心频率和显存来自显卡加速器节点的 `PerformanceStatistics`。

显卡占用率是有意不放的。在这块显卡上，能读到的几个占用率数值和 `powermetrics` 的数对不上，所以只显示核心频率和显存。

让这条常驻在触控栏上用的是系统私有接口，以后的 macOS 版本里有可能失效。

## 已知限制

- 不显示显卡占用率，原因见上。
- 显卡显示 `0MHz`，表示独立显卡在休眠。
- 开机启动已经登记，系统的登录项数据库里是启用状态。但没有做过真实重启的验证。
- 显卡核心频率和显存每 5 秒读一次，其余每秒读一次。
- 热管和主板这两个温度键，iStats 也没有给它们命名。这两个名字是在这一台机器上实测后定的。

## 这个包里的另一个程序

**ClaudeHelpTool** 是同一个包里的第二个可执行程序，一个查 Claude Code 命令用的小工具。`swift build` 会把两个程序一起编译。`./package-help.sh` 用来打包 `ClaudeHelpTool.app`。

## 许可证

MIT，见 [LICENSE](LICENSE)。

## 致谢

- 让这条常驻在触控栏上的调用和私有声明，来自 [MTMR](https://github.com/Toxblh/MTMR)（MIT License）。
- 读 SMC 的请求布局参考了 [iStats](https://github.com/Chris911/iStats) 的做法。

## 作者

[@InterVieri](https://github.com/InterVieri)
