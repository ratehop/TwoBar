#!/bin/bash
# 双击安装：复制到 ~/Applications，去掉隔离属性，然后打开
set -e
cd "$(dirname "$0")"

APP_NAME="TwoBar"
SRC="${APP_NAME}.app"
DEST_DIR="$HOME/Applications"
DEST="$DEST_DIR/${APP_NAME}.app"

if [ ! -d "$SRC" ]; then
  echo "❌ 同目录下找不到「${APP_NAME}.app」"
  echo "   请把本脚本和 app 放在同一个文件夹里再运行。"
  read -r -p "按回车退出…" _
  exit 1
fi

echo "==> 安装到 $DEST"
mkdir -p "$DEST_DIR"

# 先停掉正在运行的旧版本，避免它继续占着 7890/9090
if pgrep -f "${APP_NAME}.app/Contents/MacOS/TwoBar" >/dev/null 2>&1; then
  echo "    停止正在运行的旧版本"
  pkill -f "${APP_NAME}.app/Contents/MacOS/TwoBar" || true
  sleep 1
fi

rm -rf "$DEST"
cp -R "$SRC" "$DEST_DIR/"

echo "==> 去掉 Gatekeeper 隔离属性"
xattr -dr com.apple.quarantine "$DEST" 2>/dev/null || true

echo "==> 启动"
open "$DEST"
echo ""
echo "安装完成 ✅  菜单栏会出现 TwoBar 图标。"
