#!/bin/bash

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

APP_NAME="SystemMonitor"
APP_BUNDLE="$APP_NAME.app"

echo "📦 打包 $APP_NAME..."

# Kill running instance
pkill -f "$APP_NAME" 2>/dev/null || true
sleep 1

# Build
echo "🔨 构建..."
swift build > /dev/null 2>&1

# Create bundle
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"

# Info.plist
cat > "$APP_BUNDLE/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>SystemMonitor</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.SystemMonitor</string>
    <key>CFBundleName</key>
    <string>System Monitor</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <!-- 后台应用：不进程序坞、不抢前台。这个程序只住在触控栏上 -->
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

# Copy binary
cp .build/debug/$APP_NAME "$APP_BUNDLE/Contents/MacOS/"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

BUNDLE_SIZE=$(du -sh "$APP_BUNDLE" | cut -f1)

echo "✅ 完成! 大小: $BUNDLE_SIZE"
echo "🚀 运行: open $APP_BUNDLE"
echo "📲 安装: cp -R $APP_BUNDLE /Applications/"

# Test run
echo ""
read -p"运行测试？(y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "$APP_BUNDLE"
    sleep 2
    if pgrep -x "$APP_NAME" > /dev/null; then
        echo "✅ 运行成功!"
    fi
fi
