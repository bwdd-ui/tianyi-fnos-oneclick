#!/bin/bash
# ============================================
# 飞牛 fnOS 本地桌面（XFCE）一键安装脚本
# 用法：完成 web 初始化并在后台开启 SSH 后，
#       通过 frp SSH 通道连接，以 root 运行本脚本
#       bash install-xfce.sh
# 完成后 reboot，本地屏幕（云电脑客户端键鼠操控）
# 即进入 XFCE 桌面。web 后台与 frp 均不受影响。
# ============================================
set -e
export DEBIAN_FRONTEND=noninteractive

echo "[1/4] 更新软件源..."
apt-get update -y

echo "[2/4] 安装 XFCE + 登录管理器 + 中文字体..."
apt-get install -y xfce4 xfce4-terminal lightdm lightdm-gtk-greeter \
  fonts-noto-cjk dbus-x11 x11-xserver-utils

echo "[3/4] 设置默认启动图形界面..."
systemctl set-default graphical.target

echo "[4/4] 完成。执行 reboot 重启后，本地屏幕即进入 XFCE 桌面。"
echo "分辨率不合适时：桌面右键 → 显示设置 调整（如 1920x1080）。"
