#!/bin/bash

# Build script for System Monitor

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo "🔨 Building System Monitor..."

# Try Swift Package Manager first
if command -v swift &> /dev/null; then
    echo "📦 Using Swift Package Manager..."
    swift build
    echo "✅ Build successful!"
    echo ""
    echo "🚀 To run the app:"
    echo "   swift run"
    echo "   OR"
    echo "   .build/debug/SystemMonitor"
    exit 0
fi

# If swift command not found, prompt for Xcode
echo "⚠️  Swift command not found!"
echo "Please open the project in Xcode to build."
echo ""
echo "📝 To create an Xcode project:"
echo "   1. Open Xcode"
echo "   2. Create a new macOS App project"
echo "   3. Add all .swift files to the target"
echo "   4. Build and Run (⌘R)"
