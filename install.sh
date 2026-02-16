#!/bin/bash

# 安装脚本 - 将 System Monitor 安装到 /Applications

set -e

APP_NAME="SystemMonitor"
APP_BUNDLE="$APP_NAME.app"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SOURCE_APP="$SCRIPT_DIR/$APP_BUNDLE"
DEST_APP="/Applications/$APP_BUNDLE"

echo "📲 System Monitor 安装程序"
echo "================================"
echo ""

# 检查源应用是否存在
if [ ! -d "$SOURCE_APP" ]; then
    echo "❌ 错误: 找不到 $APP_BUNDLE"
    echo "   请先运行 ./package.sh 来创建应用包"
    exit 1
fi

# 检查是否已安装
if [ -d "$DEST_APP" ]; then
    echo "⚠️  检测到已安装的版本"
    read -p "是否要覆盖现有安装？(y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ 安装已取消"
        exit 0
    fi
    echo "🗑️  删除旧版本..."
    sudo rm -rf "$DEST_APP"
fi

# 复制到应用程序文件夹
echo "📋 复制到 /Applications..."
sudo cp -R "$SOURCE_APP" "$DEST_APP"

# 设置权限
sudo chown -R root:wheel "$DEST_APP"
sudo chmod -R 755 "$DEST_APP"

echo ""
echo "✅ 安装完成！"
echo ""
echo "📱 应用位置: $DEST_APP"
echo ""
echo "🚀 启动应用:"
echo "   方式 1: 在启动台中找到 'System Monitor' 并点击"
echo "   方式 2: 在 Finder 中打开 /Applications 文件夹，双击 System Monitor"
echo "   方式 3: 运行命令: open '$DEST_APP'"
echo ""
echo "🛑 要卸载应用，请运行: ./uninstall.sh"
echo ""
echo "⚠️  首次运行提示:"
echo "   由于应用未签名，首次运行可能需要："
echo "   1. 在系统偏好设置 → 安全性与隐私中点击'仍要打开'"
echo "   2. 或右键点击应用，选择'打开'，然后点击'打开'确认"
echo ""

# 询问是否立即启动
read -p "是否现在启动应用？(y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 启动 System Monitor..."
    open "$DEST_APP"
fi
