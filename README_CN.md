# System Monitor

[![Swift](https://img.shields.io/badge/Swift-5.7-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-macOS-blue.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

一个轻量级的 macOS 系统监控应用，采用游戏 HUD 风格界面。实时监控 CPU、内存、GPU、磁盘和网络使用情况，拥有时尚的悬浮窗口。

## 预览

<p align="center">
  <img src="Assets/screenshot.png" alt="System Monitor 截图" width="300">
</p>

## 功能特性

- **实时 CPU 监控** - 追踪 CPU 使用率百分比
- **内存使用** - 显示已用/总内存及可视化指示器
- **GPU 状态** - 通过 IOKit 监控 GPU 使用率
- **磁盘使用** - 存储空间监控，带进度条显示
- **网络速度** - 实时上传/下载带宽追踪
- **悬浮窗口** - 始终置顶，可拖动
- **HUD 风格界面** - 霓虹配色方案，发光效果
- **自动刷新** - 可配置的更新间隔（默认 2.5 秒）
- **低资源占用** - 使用原生 macOS API 构建

## 颜色方案

| 组件 | 颜色 | 十六进制 |
|------|------|----------|
| CPU | 青色 | `#00FFFF` |
| 内存 | 绿色 | `#00FF00` |
| GPU | 橙色 | `#FF8800` |
| 磁盘 | 紫色 | `#FF00FF` |
| 网络 | 黄色 | `#FFFF00` |

## 系统要求

- macOS 12.0 (Monterey) 或更高版本
- Xcode 14.0+（用于编译）
- Swift 5.7+

## 安装

### 方式 1：下载预编译版本

1. 从 [Releases](../../releases) 页面下载最新的 `.app` 安装包
2. 将 `SystemMonitor.app` 移动到 `/Applications`
3. 右键选择"打开"（仅首次运行需要，因为应用未签名）

### 方式 2：从源码构建

```bash
# 克隆仓库
git clone https://github.com/InterVieri/SystemMonitor.git
cd SystemMonitor

# 使用 Swift Package Manager 构建
swift build

# 运行应用
swift run
```

### 方式 3：构建并打包

```bash
# 构建并创建 .app 安装包
./build.sh
./package.sh

# 安装到 /Applications（可选）
./install.sh
```

### 方式 4：Xcode 项目

1. 打开 Xcode
2. 创建新的 macOS App 项目
3. 将所有 `.swift` 文件添加到项目
4. 构建并运行（⌘R）

## 使用方法

### 启动应用

```bash
# 从应用程序启动
open /Applications/SystemMonitor.app

# 或从命令行启动
open SystemMonitor.app
```

### 窗口控制

- **拖动**：点击窗口任意位置并拖动来移动
- **关闭**：使用 ⌘Q 或悬停时出现的关闭按钮
- **始终置顶**：窗口自动浮动在其他窗口上方

### 卸载

```bash
# 运行卸载脚本
./uninstall.sh

# 或手动删除
sudo rm -rf /Applications/SystemMonitor.app
```

## 项目结构

```
SystemMonitor/
├── SystemMonitorApp.swift          # 应用入口与委托
├── Models/
│   ├── SystemStats.swift           # 系统统计数据模型
│   └── StatsUpdateTimer.swift      # 更新定时器管理
├── Views/
│   ├── MonitorWindow.swift         # 主悬浮窗口视图
│   └── Components/
│       ├── CPUMonitorView.swift    # CPU 监控组件
│       ├── MemoryMonitorView.swift # 内存监控组件
│       ├── GPUMonitorView.swift    # GPU 监控组件
│       ├── DiskMonitorView.swift   # 磁盘监控组件
│       ├── NetworkMonitorView.swift # 网络监控组件
│       └── TemperatureMonitorView.swift # 温度监控
├── Utilities/
│   ├── SystemInfoFetcher.swift     # 核心系统信息获取
│   └── HUDStyle.swift              # HUD 样式与颜色定义
├── Resources/
│   ├── Info.plist                  # 应用配置
│   └── Assets.xcassets/            # 应用资源
├── Package.swift                   # SPM 包定义
├── build.sh                        # 构建脚本
├── package.sh                      # 打包脚本
├── install.sh                      # 安装脚本
└── uninstall.sh                    # 卸载脚本
```

## 自定义

### 修改刷新间隔

编辑 `Models/StatsUpdateTimer.swift`：

```swift
var refreshInterval: TimeInterval = 2.5  // 改为所需的秒数
```

### 修改颜色

编辑 `Utilities/HUDStyle.swift`：

```swift
static let cpuColor = Color(red: 0.0, green: 1.0, blue: 1.0)
```

### 调整窗口大小

编辑 `SystemMonitorApp.swift`：

```swift
let windowWidth: CGFloat = 200
let windowHeight: CGFloat = 500
```

## 技术细节

### 使用的系统 API

- `host_processor_info()` - 通过 Mach 内核获取 CPU 统计
- `host_statistics()` - 内存统计
- `IOKit` - GPU 和硬件信息
- `URL.resourceValues` - 磁盘使用情况
- `ProcessExecution` - 通过 `netstat` 命令获取网络统计

### 窗口属性

- **样式**：无边框，透明背景
- **层级**：`.floating`（始终置顶）
- **行为**：加入所有空间，全屏辅助
- **交互**：可通过窗口背景拖动

## 故障排除

### 启动后看不到应用
- 检查是否已有实例在运行：`ps aux | grep SystemMonitor`
- 窗口具有透明背景 - 仔细查看
- 尝试点击 Dock 图标将其置于前台

### 网络速度显示为 0
- 网络统计基于采样差值计算
- 等待 2-3 个刷新周期（约 7-10 秒）数据才会出现

### GPU 使用率始终显示 0
- macOS 的 GPU 监控 API 有限
- 应用使用 IOKit 注册表进行估算
- 这是平台的已知限制

### 首次运行无法打开
由于应用未签名，您可能需要：
1. 前往"系统偏好设置" → "安全性与隐私"
2. 点击"仍要打开"按钮
3. 或右键点击应用，选择"打开"

## 开发路线

- [ ] 电池百分比监控
- [ ] 风扇速度追踪
- [ ] 多显示器支持
- [ ] 用户偏好设置窗口
- [ ] 多种颜色主题
- [ ] 迷你模式（紧凑视图）
- [ ] 点击穿透模式
- [ ] 保存窗口位置
- [ ] 代码签名用于分发

## 贡献

欢迎贡献！请随时提交 Pull Request。

1. Fork 本仓库
2. 创建您的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 致谢

- 使用 [Swift](https://swift.org) 和 [SwiftUI](https://developer.apple.com/xcode/swiftui/) 构建
- 灵感来自游戏 HUD 界面和系统监控工具
- 使用原生 macOS API 获得最佳性能

## 作者

由 [@InterVieri](https://github.com/InterVieri) 创建

---

**注意**：这是一个个人项目，仅供教育目的。使用风险自负。
