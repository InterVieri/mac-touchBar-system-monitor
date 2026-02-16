#!/bin/bash

# Quick compile and run script for System Monitor

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Check if already running
if pgrep -x "SystemMonitor" > /dev/null; then
    echo "⚠️  SystemMonitor is already running. Killing existing process..."
    pkill -x SystemMonitor
    sleep 1
fi

echo "🔨 Building System Monitor (using Swift Package Manager)..."

# Build using SPM
swift build

echo "✅ Build successful!"
echo "🚀 Starting System Monitor..."

# Run the app
.build/debug/SystemMonitor
