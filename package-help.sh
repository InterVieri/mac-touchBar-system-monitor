#!/bin/bash

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

APP_NAME="ClaudeHelpTool"
APP_BUNDLE="$APP_NAME.app"

echo "📦 打包 $APP_NAME..."

pkill -f "$APP_NAME" 2>/dev/null || true
sleep 1

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"

cat > "$APP_BUNDLE/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>ClaudeHelpTool</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.ClaudeHelpTool</string>
    <key>CFBundleName</key>
    <string>Claude Code Help</string>
    <key>CFBundleDisplayName</key>
    <string>Claude Code Help</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
</dict>
</plist>
EOF

echo "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

echo "🔨 编译..."
SOURCES=(
    ClaudeHelpApp.swift
    Models/CommandCategory.swift
    Models/HelpCommand.swift
    Models/Tutorial.swift
    Utilities/HelpStyle.swift
    Utilities/CommandData.swift
    Views/HelpWindow.swift
    Views/BasicHelpView.swift
    Views/AdvancedHelpView.swift
    Views/Components/CommandCardView.swift
    Views/Components/CategoryTabView.swift
    Views/Components/SearchBarView.swift
    Views/Components/TutorialCardView.swift
    Views/Components/DetailPopupView.swift
)

SDK_PATH=$(xcrun --show-sdk-path)
BINARY_PATH="$APP_BUNDLE/Contents/MacOS/$APP_NAME"

echo "  → 编译 x86_64 (Intel)..."
mkdir -p .build/x86_64
swiftc \
    -target x86_64-apple-macosx13.0 \
    -sdk "$SDK_PATH" \
    -o ".build/x86_64/$APP_NAME" \
    "${SOURCES[@]}"

echo "  → 编译 arm64 (Apple Silicon)..."
mkdir -p .build/arm64
swiftc \
    -target arm64-apple-macosx13.0 \
    -sdk "$SDK_PATH" \
    -o ".build/arm64/$APP_NAME" \
    "${SOURCES[@]}"

echo "  → 合并 Universal Binary..."
lipo -create \
    ".build/x86_64/$APP_NAME" \
    ".build/arm64/$APP_NAME" \
    -output "$BINARY_PATH"

chmod +x "$BINARY_PATH"
rm -rf .build/x86_64 .build/arm64

echo "🔐 自签名..."
codesign --force --deep --sign - "$APP_BUNDLE" 2>/dev/null

echo "🧹 移除隔离属性..."
xattr -cr "$APP_BUNDLE" 2>/dev/null || true

BUNDLE_SIZE=$(du -sh "$APP_BUNDLE" | cut -f1)

echo ""
echo "✅ 打包完成! 大小: $BUNDLE_SIZE"
echo "🚀 运行: open $APP_BUNDLE"
echo "📲 安装: cp -R $APP_BUNDLE /Applications/"
echo ""

read -p "是否立即运行？(y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "$APP_BUNDLE"
    sleep 2
    if pgrep -x "$APP_NAME" > /dev/null; then
        echo "✅ 运行成功!"
    else
        echo "⚠️  进程未检测到，请检查控制台日志"
    fi
fi
