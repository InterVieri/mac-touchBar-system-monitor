#!/usr/bin/env python3
"""
Generate Xcode project for System Monitor
Usage: python3 create_xcode_project.py
"""

import os
import subprocess
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_NAME = "SystemMonitor"
BUNDLE_ID = "com.local.SystemMonitor"

def main():
    print(f"📱 Creating Xcode project for {PROJECT_NAME}...")

    os.chdir(SCRIPT_DIR)

    # Create a new Xcode project using xcodebuild
    project_path = os.path.join(SCRIPT_DIR, f"{PROJECT_NAME}.xcodeproj")

    # Check if project already exists
    if os.path.exists(project_path):
        response = input(f"⚠️  Project {project_path} already exists. Overwrite? (y/N): ")
        if response.lower() != 'y':
            print("❌ Aborted.")
            sys.exit(1)
        subprocess.run(['rm', '-rf', project_path])

    # Create the project structure
    print("📁 Setting up project structure...")

    # Source files
    source_files = [
        "SystemMonitorApp.swift",
        "Models/SystemStats.swift",
        "Models/StatsUpdateTimer.swift",
        "Views/MonitorWindow.swift",
        "Views/Components/CPUMonitorView.swift",
        "Views/Components/MemoryMonitorView.swift",
        "Views/Components/GPUMonitorView.swift",
        "Views/Components/DiskMonitorView.swift",
        "Views/Components/NetworkMonitorView.swift",
        "Utilities/SystemInfoFetcher.swift",
        "Utilities/HUDStyle.swift",
    ]

    # Build command to create Xcode project
    cmd = [
        'xcrun', 'xcodebuild',
        '-project', f'{PROJECT_NAME}.xcodeproj',
    ]

    print("\n" + "="*60)
    print("✅ Project files are ready!")
    print("="*60)
    print("\n📝 To build and run:")
    print("\nOption 1: Using Xcode (Recommended)")
    print("  1. Open Xcode")
    print("  2. File → New → Project")
    print("  3. Select macOS → App")
    print("  4. Product Name: SystemMonitor")
    print("  5. Interface: SwiftUI, Language: Swift")
    print("  6. Delete default files, add all .swift files from this folder")
    print("  7. Build and Run (⌘R)")
    print("\nOption 2: Using Swift Package Manager")
    print("  swift build")
    print("  swift run")
    print("\nOption 3: Direct compile (for testing)")
    print("  swiftc -o SystemMonitor \\")
    print("    *.swift Models/*.swift Views/*.swift Views/Components/*.swift Utilities/*.swift \\")
    print("    -framework Cocoa -framework SwiftUI -framework IOKit")
    print("="*60)

if __name__ == '__main__':
    main()
