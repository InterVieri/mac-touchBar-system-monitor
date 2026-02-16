// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "SystemMonitor",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "SystemMonitor", targets: ["SystemMonitor"])
    ],
    targets: [
        .executableTarget(
            name: "SystemMonitor",
            dependencies: [],
            path: ".",
            sources: [
                "SystemMonitorApp.swift",
                "Models",
                "Views",
                "Utilities"
            ]
        )
    ]
)
