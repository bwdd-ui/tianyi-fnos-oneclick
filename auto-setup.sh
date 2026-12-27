#!/bin/bash
# ============================================================
# auto-setup.sh —— 本地补丁自动定制脚本
# 执行时机：飞牛安装完成前，由补丁版 reinstall.sh 自动 chroot 执行
# 内容：root 密码 / XFCE 桌面 + 浏览器 / 桌面「飞牛 NAS」图标 / SSH
# ============================================================
exec > >(tee -a /root/auto-setup.log) 2>&1

# 1.5) 修复 chroot 环境（2026-12-27 实测：/tmp 缺失 + resolv.conf 符号链接导致 DNS 失败）
mkdir -p /tmp /var/tmp /run
if [ -L /etc/resolv.conf ]; then
  _resolv=$(readlink -f /etc/resolv.conf)
  mkdir -p "$(dirname "$_resolv")"
  printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\nnameserver 114.114.114.114\n' > "$_resolv"
else
  printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\nnameserver 114.114.114.114\n' > /etc/resolv.conf
fi

# 1) 设置 root 密码（通用版默认：qqqun1053909905；请自行改强密码）
ROOT_PASSWORD='qqqun1053909905'
echo "root:${ROOT_PASSWORD}" | chpasswd

# 2) 安装 XFCE 桌面 + 浏览器（Xserver 必须显式装，否则 lightdm 起不来会黑屏）
export DEBIAN_FRONTEND=noninteractive
# 飞牛自带源指向 fnnas.com（云电脑可能被拦）→ 注释掉，补 Debian 官方源
for f in /etc/apt/sources.list /etc/apt/sources.list.d/*; do
  [ -f "$f" ] || continue
  if grep -qiE 'fnnas\.com|fygonas\.com' "$f" 2>/dev/null; then
    sed -i 's/^[[:space:]]*deb /#deb /' "$f"
  fi
done
if ! grep -qE '^[[:space:]]*deb .*bookworm.* main' /etc/apt/sources.list /etc/apt/sources.list.d/*.list 2>/dev/null; then
  echo 'deb http://mirrors.ustc.edu.cn/debian bookworm main' > /etc/apt/sources.list.d/debian-main.list
fi
timeout 300 apt-get -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o Acquire::Retries=1 update -y || echo '部分源更新失败，继续'
timeout 1800 apt-get -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 -o Acquire::Retries=1 install -y --no-install-recommends \
  xserver-xorg xinit xfce4 xfce4-terminal xfdesktop4 lightdm lightdm-gtk-greeter \
  firefox-esr firefox-esr-l10n-zh-cn xdg-utils fonts-noto-cjk dbus-x11 x11-xserver-utils locales \
  || echo '在线 apt 安装失败，尝试离线包...'

# 2b) 在线装不上（网络被拦/超时）→ 下载离线包（GitHub 优先，轻麦直链兜底）→ 本地 apt 源安装
if ! dpkg -s xfce4 >/dev/null 2>&1 || ! dpkg -s firefox-esr >/dev/null 2>&1; then
  echo '检测到 XFCE/浏览器未装成功，启用离线包安装...'
  XFCE_OFFLINE_URLS='https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/xfce-offline-bookworm-amd64.tar.gz https://gh-proxy.com/https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/xfce-offline-bookworm-amd64.tar.gz https://www.qmpan.com/v/6N2BWeFP'
  _dl_ok=0
  for _u in $XFCE_OFFLINE_URLS; do
    echo "下载离线包: $_u"
    if command -v curl >/dev/null 2>&1; then
      curl -L --retry 2 --connect-timeout 20 -o /tmp/xfce-offline.tar.gz "$_u" && _dl_ok=1 && break
    elif command -v wget >/dev/null 2>&1; then
      wget -O /tmp/xfce-offline.tar.gz "$_u" && _dl_ok=1 && break
    fi
  done
  if [ "$_dl_ok" = 1 ] && tar -xzf /tmp/xfce-offline.tar.gz -C /root/; then
    rm -f /etc/apt/sources.list.d/debian-main.list
    echo 'deb [trusted=yes] file:/root/xfce-offline-bookworm-amd64 ./' > /etc/apt/sources.list.d/xfce-offline.list
    timeout 300 apt-get -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -o Acquire::Retries=0 update -y || true
    timeout 1800 apt-get -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 -o Acquire::Retries=0 install -y --no-install-recommends \
      xserver-xorg xinit xfce4 xfce4-terminal xfdesktop4 lightdm lightdm-gtk-greeter \
      firefox-esr xdg-utils fonts-noto-cjk dbus-x11 x11-xserver-utils \
      || echo '离线包安装也失败，可稍后经 frp SSH 手动装（日志见 /root/auto-setup.log）'
  else
    echo '离线包下载/解压失败；可稍后经 frp SSH 手动装 XFCE（日志见 /root/auto-setup.log）'
  fi
fi

# 2c) 中文语言环境（XFCE/系统界面中文；Firefox 中文语言包）
if ! dpkg -s firefox-esr-l10n-zh-cn >/dev/null 2>&1; then
  timeout 300 apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 install -y --no-install-recommends locales firefox-esr-l10n-zh-cn 2>/dev/null || true
fi
if [ -f /etc/locale.gen ]; then
  sed -i 's/^# *zh_CN.UTF-8 UTF-8/zh_CN.UTF-8 UTF-8/' /etc/locale.gen
  locale-gen 2>/dev/null || true
fi
printf 'LANG=zh_CN.UTF-8\nLANGUAGE=zh_CN:zh\nLC_ALL=zh_CN.UTF-8\n' > /etc/default/locale
printf 'LANG=zh_CN.UTF-8\nLANGUAGE=zh_CN:zh\nLC_ALL=zh_CN.UTF-8\n' > /etc/environment

# 3) 默认启动图形界面 + 自动登录 root 进 XFCE（占 tty1，替换 fnOS TUI）
systemctl set-default graphical.target
systemctl enable lightdm 2>/dev/null || true
# chroot 中 systemctl enable 可能失败 → 直接建 display-manager 符号链接
if [ -f /lib/systemd/system/lightdm.service ]; then
  ln -sf /lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
fi
# lightdm 用 tty1；mask 掉 fnOS 的 getty@tty1（trim-tty TUI），否则 tty1 被占
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-autologin.conf <<'AUTOLOGIN'
[LightDM]
minimum-vt=1

[Seat:*]
autologin-user=root
autologin-user-timeout=0
autologin-session=xfce
AUTOLOGIN
ln -sf /dev/null /etc/systemd/system/getty@tty1.service
# 允许 root 自动登录（Debian 默认 PAM 会拦 root）
if [ -f /etc/pam.d/lightdm-autologin ]; then
  sed -i -E 's/^auth[[:space:]]+required[[:space:]]+pam_succeed_if\.so user != root quiet_success/#&/' /etc/pam.d/lightdm-autologin
fi

# 4) 桌面「飞牛 NAS」图标 → 点击打开 http://127.0.0.1:5666
mkdir -p /usr/share/pixmaps /root/Desktop /root/.config
base64 -d > /usr/share/pixmaps/fnos-nas.png <<'ICONB64'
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
ICONB64
cat > /usr/share/applications/fnos-nas.desktop <<'DESKTOP'
[Desktop Entry]
Version=1.0
Type=Application
Name=飞牛 NAS
Name[en]=fnOS NAS
Comment=打开飞牛 Web 管理界面（http://127.0.0.1:5666）
Exec=sh -c "firefox-esr http://127.0.0.1:5666 || xdg-open http://127.0.0.1:5666"
Icon=/usr/share/pixmaps/fnos-nas.png
Terminal=false
Categories=Network;System;
StartupNotify=false
DESKTOP
cp /usr/share/applications/fnos-nas.desktop /root/Desktop/fnos-nas.desktop
chmod +x /root/Desktop/fnos-nas.desktop
# 额外桌面图标（本地 Web 应用 + 原生应用）
add_icon() {
  local file="$1" name="$2" exec="$3" icon="$4" comment="$5"
  cat > "/root/Desktop/$file" <<ICONEOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$name
Comment=$comment
Exec=$exec
Icon=$icon
Terminal=false
Categories=Network;System;
StartupNotify=false
ICONEOF
  chmod +x "/root/Desktop/$file"
}
add_icon "牛管家.desktop" "牛管家" 'sh -c "firefox-esr http://127.0.0.1:38080 || xdg-open http://127.0.0.1:38080"' "web-browser" "打开牛管家 CowButler"
add_icon "Frpc.desktop" "Frpc" 'sh -c "firefox-esr http://127.0.0.1:12366 || xdg-open http://127.0.0.1:12366"' "network-server" "打开 Frpc 管理界面"
add_icon "资源库.desktop" "资源库" 'sh -c "firefox-esr http://127.0.0.1:3211 || xdg-open http://127.0.0.1:3211"' "applications-internet" "打开资源库"
add_icon "终端.desktop" "终端" "xfce4-terminal" "utilities-terminal" "打开终端"
add_icon "文件管理.desktop" "文件管理" "thunar" "system-file-manager" "打开文件管理器"
add_icon "系统设置.desktop" "系统设置" "xfce4-settings-manager" "preferences-system" "打开系统设置"
printf 'XDG_DESKTOP_DIR="$HOME/Desktop"\n' > /root/.config/user-dirs.dirs
# 分辨率：虚拟显示器默认 1024x768 → 登录后自动设 1920x1080（可在「显示」设置里改）
mkdir -p /root/.config/autostart
cat > /root/.config/autostart/resolution.desktop <<'RESDESK'
[Desktop Entry]
Type=Application
Name=Set Resolution 1920x1080
Exec=sh -c "sleep 2; xrandr --output Virtual-1 --mode 1920x1080 2>/dev/null || true"
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
RESDESK
# 面板放到屏幕底部（Windows 任务栏样式；面板 id 为 panel-1）
cat > /usr/local/bin/fnos-panel-bottom.sh <<'PANELSH'
#!/bin/sh
sleep 3
xfconf-query -c xfce4-panel -p /panels/panel-1/position -s 'p=10;x=0;y=0' 2>/dev/null || true
xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -s 1 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -n -t int -s 1 2>/dev/null || true
PANELSH
chmod +x /usr/local/bin/fnos-panel-bottom.sh
cat > /root/.config/autostart/panel-bottom.desktop <<'PANELDESK'
[Desktop Entry]
Type=Application
Name=Set Panel Bottom
Exec=/usr/local/bin/fnos-panel-bottom.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
PANELDESK

# 5) 时区
timedatectl set-timezone Asia/Shanghai || true

# 6) 开启 SSH 服务并允许 root 密码登录（「重装后远程操控教程」的 SSH 通道，默认开启）
sed -i -E 's/^#?[[:space:]]*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i -E 's/^#?[[:space:]]*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
grep -q '^PermitRootLogin yes' /etc/ssh/sshd_config || echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config
grep -q '^PasswordAuthentication yes' /etc/ssh/sshd_config || echo 'PasswordAuthentication yes' >> /etc/ssh/sshd_config
ssh-keygen -A 2>/dev/null || true
systemctl enable ssh 2>/dev/null || true
# chroot 中 systemctl enable 可能失败 → 直接建符号链接
mkdir -p /etc/systemd/system/multi-user.target.wants
if [ -f /lib/systemd/system/ssh.service ]; then
  ln -sf /lib/systemd/system/ssh.service /etc/systemd/system/multi-user.target.wants/ssh.service
fi

echo 'auto-setup 全部完成'
