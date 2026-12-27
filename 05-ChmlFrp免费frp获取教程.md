# 05 · 用 ChmlFrp 免费获取 frp 配置（frpc.toml）

> 没有公网服务器也能做 frp 内网穿透。ChmlFrp 免费版：0 元永久、8Mbps 限速、4 条隧道、不限流量
> （国内节点需实名认证；每日签到还能拿积分/会员）。不想用 frp 可以完全跳过本章。
> 官网 https://www.chmlfrp.net/  管理面板 https://panel.chmlfrp.net/

## 第一步：注册 + 实名
1. 打开管理面板 https://panel.chmlfrp.net/ → 注册账号（用户名/密码/邮箱）
2. 登录后按提示完成实名认证（国内节点要求；未实名会提示"您尚未实名"）

## 第二步：选节点、建隧道（建 2 条：5666 + 22）
1. 左侧「节点列表」→ 挑一个延迟低的节点，记下：**服务器地址**（serverAddr）、**服务器端口**（通常 7000）
2. 「隧道管理 → 隧道列表 → 添加隧道」，建两条 TCP 隧道：
   | 隧道用途 | 隧道名称(自定) | 本地IP | 内网端口 | 外网端口(remotePort) |
   |---|---|---|---|---|
   | 飞牛 Web 管理（必须） | fnos-web | 127.0.0.1 | 5666 | 随便定一个（如 25666，不能和别人冲突） |
   | SSH 远程管理（必须） | fnos-ssh | 127.0.0.1 | 22 | 再定一个（如 25222） |
   （协议类型选 TCP；本地IP 就是 127.0.0.1；**两条都建**：5666 用于 Web 界面，22 用于 SSH 远程管理/应急；免费版 4 条隧道额度足够）

## 第三步：拿到 frpc.toml
在隧道列表里点「获取配置代码 / 配置文件」，格式选 **TOML**（不是 ini）。
拿到后把内容存成 `C:\Users\Administrator\frpc.toml`（UTF-8，无 BOM）。
它长这样（字段名对应）：

    serverAddr = "节点域名或IP"
    serverPort = 7000
    user = "你的user"
    auth.method = "token"
    auth.token = "你的token"

    [[proxies]]
    name = "fnos-web"
    type = "tcp"
    localIP = "127.0.0.1"
    localPort = 5666
    remotePort = 25666

    # SSH 远程管理隧道（必须建）
    [[proxies]]
    name = "fnos-ssh"
    type = "tcp"
    localIP = "127.0.0.1"
    localPort = 22
    remotePort = 25222

    [proxies.transport]
    useEncryption = false
    useCompression = false

（面板给的东西可能还带 dnsServer 等，原样保留即可。只需保证 localPort 5666/22 对应。）

## 第四步：把值填进本教程的占位符
- `02-AI自动安装任务书-通用模板.md`：
  - `{{FRP_SERVER}}` ← 上面的 serverAddr
  - `{{FRP_WEB_PORT}}` ← 飞牛 Web 那条隧道的 remotePort（如 25666）
  - `{{FRP_SSH_PORT}}` ← SSH 那条隧道的 remotePort（如 25222）
  - `{{FRP_WEB_ADDRESS}}` ← 写成 `serverAddr:web remotePort`（如 xxx.chmlfrp.net:25666）
- 把改好的配置存为 `frpc.toml` 放 `C:\Users\Administrator\`

## 第五步：frp 客户端
- 本包已带官方 `frp_0.72.0_linux_amd64.tar.gz`（官方 frpc，ChmlFrp 的配置字段就是标准 TOML，可直接用）
- 把它传到能生成直链的网盘 → 直链填到 `frpc-url.txt`（一行 URL）
- 若面板/教程要求 ChmlFrp 专用客户端，就按面板提示下载，不影响配置文件字段

## 注意
- 免费版限速 8Mbps（约 1MB/s）：只用于管理界面访问够用了；装完系统后不需要再下 3.78GB。
- 外网端口别跟别人撞车：面板会校验/分配；按面板给的填回 remotePort。
- 隧道是明文 TCP（tls.enable=false 是 ChmlFrp 默认），密码务必别用弱口令。
