# 天翼云电脑 · 飞牛 fnOS 一键重装教程（通用分享版）

> **Windows Server 2022** x64 云电脑 / 实体机（基于 Windows 10，Build 20348，非 Windows 11）→ 飞牛 fnOS，全程脚本自动装。
> ⚠️ **重装会全盘擦除硬盘**（Windows 和所有文件都没了）——先备份，能接受再做。
>
> GitHub 仓库：https://github.com/bwdd-ui/tianyi-fnos-oneclick

## 📦 下载

| 文件 | 直链 | 大小 |
|---|---|---|
| 教程 / 脚本压缩包（GitHub Release） | https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/fnos-reinstall-guide.zip | ~0.85 MB |
| frp 客户端 `frp_0.72.0_linux_amd64.tar.gz`（GitHub Release） | https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/frp_0.72.0_linux_amd64.tar.gz | 14,564,595 B |
| fnOS 镜像 `fnos_Mainland-PE_x86_1.2.1202_3296.iso`（**优先飞牛官网**；备用轻麦云盘） | https://www.qmpan.com/v/Yg7j5hQV | 3,780,542,464 B |
| 离线 XFCE 包（339 个 deb，在线 apt 失败时自动兜底） | GitHub（优先）https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/xfce-offline-bookworm-amd64.tar.gz ／ 轻麦（兜底）https://www.qmpan.com/v/6N2BWeFP | ~281 MB |

**备用直链：**
- frp 客户端兜底（123 云盘）：https://1676320.cdn.123clouddisk.com/1676320/%E8%87%AA%E7%94%A8%E7%A9%BA%E9%97%B4/%E7%9B%B4%E9%93%BE%E7%A9%BA%E9%97%B4/DSH%20GO%E5%AF%B9%E8%AF%9D%E8%B5%84%E6%96%99%E5%A4%87%E4%BB%BD/%E8%BD%BB%E9%BA%A6%E4%BA%91%E7%9B%98%E4%B8%8A%E4%BC%A0-%E9%80%9A%E7%94%A8%E5%88%86%E4%BA%AB%E7%89%88-20261226/frp_0.72.0_linux_amd64.tar.gz
- 教程压缩包兜底（轻麦云盘）：https://www.qmpan.com/v/CnxUSffs

> GitHub 直连不了：在链接前加 `https://gh-proxy.com/` 再试。
> 轻麦短链偶发 403：`activityLimitReached` → 等几分钟重试。
> 开装前可自测：`curl.exe -s -o NUL -w "%{http_code} %{size_download}" -r 0-1048575 -L "<直链>"` 要 `206 1048576`。

## ✨ 这套包能做什么

- 用 [bin456789/reinstall](https://github.com/bin456789/reinstall) 把 Windows 直接 DD 重装成 **飞牛 fnOS**
- 打了本地补丁的 `reinstall.sh`：**自动改 root 密码、装 XFCE 本地桌面（在线 apt 优先，失败自动下载离线包安装）、桌面「飞牛 NAS」图标、开 SSH**
- 可选 **frp 内网穿透**：`--frpc-config` 自动把 frpc 装进系统并开机自启
- 镜像优先飞牛官网（自动签名）；官网被 TLS 重置时用 `--iso` 轻麦直链兜底

## 🚀 快速开始（人）

0. **第一步 · 系统自检**：`(Get-CimInstance Win32_OperatingSystem) | Select-Object Caption,BuildNumber` —— Caption 含 **Server 2022** / BuildNumber **20348** 才通过；否则先去 天翼云电脑客户端 → 系统重装 → 系统还原 → 选 **Windows Server 2022** 原厂镜像（Windows 10 版本，见《飞牛系统安装注意事项.jpg》）重置后再继续。
1. 下载上面的**教程/脚本压缩包** → 解压到 `C:\Users\Administrator\`
   （解出的子文件夹里的文件全部复制到 `C:\Users\Administrator\` 根目录）
2. 默认账号：**root / admin，密码 `qqqun1053909905`**（`auto-setup.sh` 里已设好），系统分区填 **16**
3. 管理员 PowerShell 执行（整行，双引号要英文）：
   **优先（飞牛官网镜像，不传 `--iso`）**：
   `C:\cygwin\bin\bash.exe C:\Users\Administrator\reinstall.sh fnos --frpc-config "C:/Users/Administrator/frpc.toml"`
   **官网访问失败时备用（轻麦 `--iso`）**：
   `C:\cygwin\bin\bash.exe C:\Users\Administrator\reinstall.sh fnos --iso "https://www.qmpan.com/v/Yg7j5hQV" --frpc-config "C:/Users/Administrator/frpc.toml"`
   - 官网自测：`curl.exe -s -o NUL -w "%{http_code}" https://fnnas.com/`，200/301/302 用优先那条
   - 没装过 Cygwin：先跑一次 `.\reinstall.bat fnos` 让它装好（中途下载失败属正常；若它继续安装，按 Ctrl+C 中断）
   - 不用 frp：去掉 `--frpc-config "..."` 那段
4. 交互提示：Username 回车 → Password 填 `qqqun1053909905` → Size 填 `16`
5. 看到 `You can run this command to reboot: shutdown /r /t 0` → 执行它（**脚本不会自动重启**）
6. 等 20~40 分钟 → 浏览器 `http://<云电脑IP>:5666` → 初始化向导：管理员账号填 **admin**（不能填 root），密码 `qqqun1053909905`（初始化由你手动完成）
7. 本地屏幕：auto-setup 已自动装好 **XFCE 桌面**（+ Firefox + root 自动登录），桌面有「**飞牛 NAS**」图标，点它打开 http://127.0.0.1:5666；如果 XFCE 没装上，本地是飞牛原生黑底 TUI（正常），Web 界面改用 frp 5666 访问

frp 配置（可选）：看压缩包里的 `05-ChmlFrp免费frp获取教程.md` —— ChmlFrp 免费注册 → 添加 2 条 TCP 隧道（5666 必须 + 22 必须）→ 拿到 `frpc.toml`。

## ⚡ 一句话用法（套娃）

把下面这句发给云电脑上的 DSH 即可：

> 请读取 https://github.com/bwdd-ui/tianyi-fnos-oneclick/blob/main/ONE-SENTENCE-PROMPT.md 并按里面的提示词执行，把这台云电脑重装为飞牛 fnOS。

（`ONE-SENTENCE-PROMPT.md` 里就是完整那句提示词：含 ZIP/ISO/frp/离线包链接、授权、ChmlFrp 引导与系统自检要求。）

## 🤖 用 AI（DeepSeek Harness 等）一键装

把压缩包里的 **`03-提示词-发给云电脑DSH-通用模板.txt`** 整段复制发给云电脑上的 DSH；它会读同目录的 `02-AI自动安装任务书-通用模板.md` 并自动执行（已完成脱敏，占位符已填）。

## 📁 压缩包内文件

| 文件 | 说明 |
|---|---|
| 00-先读我：你需要准备什么.md | 准备清单（必看） |
| 01-通用安装教程.md | 人手把手教程 |
| 02-AI自动安装任务书-通用模板.md | 给 AI 的执行任务书 |
| 03-提示词-发给云电脑DSH-通用模板.txt | 发给 DSH 的提示词（三直链版） |
| 04-补丁说明-通用版.txt | reinstall.sh 本地补丁原理/回退 |
| 05-ChmlFrp免费frp获取教程.md | 免费 frp 申请教程 |
| auto-setup.sh | 安装时自动定制（root 密码 / XFCE 中文桌面 + 浏览器 + 桌面图标（默认飞牛 NAS、终端、文件管理、系统设置；牛管家/Frpc/TgtoDrive/资源库仅在已有该应用时创建）/ root 自动登录 / SSH / 底部面板智能隐藏） |
| frpc-url.txt | frp 客户端直链（已填） |
| frpc配置模板.toml | 自己 frp 服务器的配置模板 |
| reinstall.sh / reinstall-原版无补丁.sh | 补丁版（用这个）/ 官方原版备份 |
| reinstall.bat | Windows 入口（只用来装 Cygwin） |
| install-xfce.sh | 手动装 XFCE（可选） |
| 重装后远程操控教程-通用版.md | frp 远程访问/操作教程 |
| 1.jpg 2.jpg 3.jpg | GRUB 重置 root 密码截图 |

## ❓ FAQ

- **fnnas.com 访问不了 / curl 35** → 用备用 `--iso` 轻麦直链
- **`'t' is not recognized`** → URL 被 `reinstall.bat` 的 `&` 截断，改用 `bash.exe … reinstall.sh` 那条命令
- **装完密码不对** → DD 阶段密码不会生效；web 向导里设 admin / `qqqun1053909905`，或 TUI 菜单 Reset Super Admin
- **本地屏幕黑底 TUI** → auto-setup 装 XFCE 失败时才会这样（看 /root/auto-setup.log，可经 SSH 跑 install-xfce.sh 补装）；浏览器走 frp 5666 仍可用
- **SSH 连不上** → 飞牛默认关 SSH：系统设置 → SSH，用户管理 → 启用 SSH
- **frp 直链 malwareDetected** → 上游安全扫描误报；删掉 `C:\Users\Administrator\frpc-url.txt` 让脚本走官方镜像下载 frpc（或换源）
- **XFCE 里浏览器/播放器没声音** → 已自动装 PulseAudio 并解除静音；若仍无声，检查：天翼云电脑客户端是否开启「声音」、B 站播放器/标签页是否静音、是否需重启 Firefox 让音频走 PulseAudio

## 🙏 致谢

- [bin456789/reinstall](https://github.com/bin456789/reinstall)（一键重装脚本）
- 飞牛官网 https://fnnas.com

> 默认密码 `qqqun1053909905` 是公开分享用的，**装完请立刻改强密码**。
