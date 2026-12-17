# Cloudflare Tunnel for OpenWrt

独立中文 LuCI 多隧道管理插件，目标平台为 OpenWrt 24.10.8 x86_64，使用 Cloudflare 官方 `cloudflared`，导入用户已创建的 Tunnel Token。

## 多隧道管理

- 支持手动添加任意数量的隧道条目。
- 每条隧道独立保存服务名称、Tunnel Token、内网目标地址记录、连接协议和开机自启动开关。
- 每条隧道独立启动、停止、重启、编辑和删除；每条隧道由独立 procd 服务管理，操作一条隧道不会重启其他隧道。
- Token 写入 root-only 的运行时文件后通过 `--token-file` 交给 cloudflared，不放入进程命令行；Token 仍保存在路由器 UCI 配置中。
- 不在 LuCI 页面显示日志或 Metrics 配置；运行日志写入系统日志，可通过 OpenWrt 系统日志查看。

## Cloudflare 后台配置（必须完成）

LuCI 的“内网目标地址”仅作为本地记录和核对用途，不会自动创建 Cloudflare 路由。每条 Tunnel 必须在 Cloudflare Zero Trust 控制台中分别完成：

1. 选择与该 Token 对应的 Tunnel。
2. 在 Routes 中添加 Published application。
3. 配置公网 Hostname。
4. 将 Service URL 设置为该隧道实际要访问的内网服务地址。

本机服务可使用 `http://localhost:8080` 等地址；其他 LAN 设备应填写其实际 LAN IP，例如 `http://192.168.1.100:8080`。公网域名和 Published Application Route 必须与对应 Tunnel 匹配。参考 [Cloudflare 官方文档](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/routing-to-tunnel/)。

SSH/TCP 等非 HTTP 服务通常需要客户端侧安装并运行 cloudflared；本插件不是通用 UDP 穿透工具。

## 隔离边界

- 默认直连 Cloudflare，不读取、不调用 OpenRung 或 PassWall 的代理端口。
- 不修改默认网关、DHCP、DNS、网络接口和防火墙规则。
- 不修改 OpenRung 或 PassWall 的生产逻辑。

## 用户操作（全程图形界面）

1. 在 GitHub Actions 页面获取构建产物。
2. 在 OpenWrt LuCI「系统 → 软件包」上传并安装 IPK。
3. 打开「服务 → Cloudflare Tunnel」。
4. 点击添加，分别填写名称、对应 Tunnel Token、内网目标地址和协议。
5. 在 Cloudflare 后台完成该 Tunnel 的 Published Application Route 配置，再启动对应条目。

## 构建目标

- OpenWrt 24.10.8
- x86_64
- 独立包：`luci-app-cloudflare-tunnel`、`cloudflared`

当前为开发构建；GitHub Actions 编译成功不等于真实路由器运行验收完成。
