#!/bin/bash

# 卸载脚本 - 从系统中移除 System Monitor

set -e

APP_NAME="SystemMonitor"
APP_BUNDLE="$APP_NAME.app"
DEST_APP="/Applications/$APP_BUNDLE"

echo "🗑️  System Monitor 卸载程序"
echo "================================"
echo ""

# 检查是否已安装
if [ ! -d "$DEST_APP" ]; then
    echo "ℹ️  System Monitor 未安装在 /Applications 文件夹中"
    echo "   如果您安装在其他位置，请手动删除"
    exit 0
fi

# 确认卸载
echo "⚠️  即将从 /Applications 文件夹中删除 System Monitor"
read -p "确认要继续吗？(y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ 卸载已取消"
    exit 0
fi

# 检查应用是否正在运行
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "⚠️  检测到 System Monitor 正在运行"
    read -p "是否要关闭应用并继续卸载？(y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🛑 关闭 System Monitor..."
        killall "$APP_NAME" 2>/dev/null || true
        sleep 1
    else
        echo "❌ 卸载已取消（请先手动关闭应用）"
        exit 0
    fi
fi

# 删除应用
echo "🗑️  删除应用..."
sudo rm -rf "$DEST_APP"

echo ""
echo "✅ 卸载完成！"
echo "   System Monitor 已从系统中移除"
echo ""
echo "💡 提示: 首选项缓存位于："
echo "   ~/Library/Preferences/com.local.SystemMonitor.plist"
echo "   如果需要，可以手动删除"
