#!/bin/bash
# ============================================================
# auto-setup.sh —— 本地补丁自动定制脚本（模板）
# 执行时机：飞牛安装完成前，由补丁版 reinstall.sh 自动 chroot 执行
# 可按需修改/增删下面的定制内容
# ============================================================

# 1) 设置 root 密码（通用版默认：qqqun1053909905；请自行改强密码）
ROOT_PASSWORD='qqqun1053909905'
echo "root:${ROOT_PASSWORD}" | chpasswd

# 2) 安装本地桌面 XFCE（不需要本地桌面可删除 2) 整段）
export DEBIAN_FRONTEND=noninteractive
# 飞牛自带源指向 fnnas.com（云电脑可能被拦），补一个 Debian 官方源保证软件可装
echo 'deb http://deb.debian.org/debian bookworm main' > /etc/apt/sources.list.d/debian-main.list
timeout 240 apt-get -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o Acquire::Retries=1 update -y || echo '部分源更新失败，继续'
timeout 900 apt-get -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o Acquire::Retries=1 install -y --no-install-recommends xfce4 xfce4-terminal lightdm lightdm-gtk-greeter \
  fonts-noto-cjk dbus-x11 x11-xserver-utils || echo 'XFCE 安装失败，可稍后经 frp SSH 手动装'

# 3) 默认启动图形界面（重启后本地屏幕直接进桌面）
systemctl set-default graphical.target

# 4) 时区（可选）
timedatectl set-timezone Asia/Shanghai || true

# 5) 开启 SSH 服务并允许 root 密码登录（「重装后远程操控教程」的 SSH 通道，默认开启）
sed -i -E 's/^#?[[:space:]]*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i -E 's/^#?[[:space:]]*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
grep -q '^PermitRootLogin yes' /etc/ssh/sshd_config || echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config
grep -q '^PasswordAuthentication yes' /etc/ssh/sshd_config || echo 'PasswordAuthentication yes' >> /etc/ssh/sshd_config
ssh-keygen -A 2>/dev/null || true
systemctl enable ssh 2>/dev/null || true

echo 'auto-setup 全部完成'
