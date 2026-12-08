// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "SystemMonitor",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "SystemMonitor", targets: ["SystemMonitor"]),
        .executable(name: "ClaudeHelpTool", targets: ["ClaudeHelpTool"])
    ],
    targets: [
        .executableTarget(
            name: "SystemMonitor",
            // 触控栏常驻要用的系统私有声明，和 MTMR 用的是同一份头文件
            dependencies: [.target(name: "TouchBarPrivateApi")],
            path: ".",
            sources: [
                "main.swift",
                "SystemMonitorApp.swift",
                "Models/StatsUpdateTimer.swift",
                "Models/SystemStats.swift",
                "Utilities/SMCReader.swift",
                "Utilities/StatusMarquee.swift",
                "Utilities/SystemInfoFetcher.swift"
            ],
            // 那两个私有函数在系统的私有库 DFRFoundation 里，和 MTMR 链的是同一个
            linkerSettings: [
                .unsafeFlags(["-F", "/System/Library/PrivateFrameworks"]),
                .linkedFramework("DFRFoundation")
            ]),
        .target(
            name: "TouchBarPrivateApi",
            path: "CTouchBarPrivate"),
        .executableTarget(
            name: "ClaudeHelpTool",
            path: ".",
            sources: [
                "ClaudeHelpApp.swift",
                "Models/CommandCategory.swift",
                "Models/HelpCommand.swift",
                "Models/Tutorial.swift",
                "Utilities/HelpStyle.swift",
                "Utilities/CommandData.swift",
                "Views/HelpWindow.swift",
                "Views/BasicHelpView.swift",
                "Views/AdvancedHelpView.swift",
                "Views/Components/CommandCardView.swift",
                "Views/Components/CategoryTabView.swift",
                "Views/Components/SearchBarView.swift",
                "Views/Components/TutorialCardView.swift",
                "Views/Components/DetailPopupView.swift"
            ])
    ]
)
