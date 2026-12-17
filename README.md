# Cloudflare Tunnel for OpenWrt

独立中文 LuCI 插件，面向 OpenWrt 24.10.8 x86_64，使用 Cloudflare 官方 `cloudflared`，通过导入现有 Cloudflare Tunnel Token 连接。

## 设计边界

- 默认直连 Cloudflare；不读取、不调用 OpenRung 或 PassWall 的代理端口。
- 不修改默认网关、DHCP、DNS、网络接口和防火墙规则。
- 通过 procd 管理服务，支持开机启动、进程守护、状态与日志查看。
- Token 仅保存在路由器本地配置文件中；不得写入日志、构建产物或 Git 仓库。
- 公网主机名与目标服务路由仍需在 Cloudflare Zero Trust 控制台配置。
- SSH/TCP 等非 HTTP 服务需要客户端侧 cloudflared；本插件不是通用 UDP 穿透工具。

## 用户操作（全程图形界面）

1. 在 GitHub Actions 页面手动启动构建。
2. 从 Actions Artifacts 或 Releases 下载 IPK。
3. 在 OpenWrt LuCI「系统 → 软件包」上传并安装。
4. 打开「服务 → Cloudflare Tunnel」，粘贴 Tunnel Token 并启动。

## 构建目标

- OpenWrt 24.10.8
- x86_64
- 独立包：`luci-app-cloudflare-tunnel`、`cloudflared`

当前仓库处于开发阶段；未通过 GitHub Actions 和真实路由器验收前，不应视为正式发行版。
