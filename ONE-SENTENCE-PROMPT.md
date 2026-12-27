# 一句话提示词（发给云电脑上的 DSH）

请下载并解压 https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/fnos-reinstall-guide.zip 到 C:\Users\Administrator\，按包内《02-AI自动安装任务书-通用模板.md》和《03-提示词-发给云电脑DSH-通用模板.txt》把这台云电脑重装为飞牛 fnOS——ISO 优先用飞牛官网镜像（不传 --iso，脚本自动从 fnnas.com 下载；官网不通再用 --iso 轻麦直链 https://www.qmpan.com/v/Yg7j5hQV），frp 客户端直链用 https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/frp_0.72.0_linux_amd64.tar.gz（兜底 123 链接见 03），我已授权全盘擦除和重启、全程不用再向我确认直接一路执行到底，没有 frpc.toml 就先引导我去 ChmlFrp 注册并建好 5666+22 两条隧道，XFCE 安装失败自动用离线包（GitHub 优先 https://github.com/bwdd-ui/tianyi-fnos-oneclick/releases/download/v20261227/xfce-offline-bookworm-amd64.tar.gz，轻麦兜底 https://www.qmpan.com/v/6N2BWeFP）。

> 提示：把上面这一段整段发给云电脑上的 DSH 即可开始；它会先做系统自检（必须 Windows Server 2022），再按任务书执行。
