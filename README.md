# Cloudflare Tunnel for OpenWrt

独立中文 LuCI 多隧道管理插件。基于 Cloudflare 官方 `cloudflared`，使用用户在 Cloudflare Zero Trust 中创建的 **Tunnel Token** 接入；默认直连 Cloudflare，不依赖 其他代理插件。

<details>
<summary>目录</summary>

- [正式版下载](#正式版下载)
- [支持平台与架构](#支持平台与架构)
- [安装方式一：OpenWrt 命令行](#安装方式一openwrt-命令行)
- [安装方式二：LuCI 图形界面](#安装方式二luci-图形界面)
- [首次配置](#首次配置)
- [Cloudflare 后台配置（必须完成）](#cloudflare-后台配置必须完成)
- [隧道类型与客户端访问](#隧道类型与客户端访问)
- [管理与运行说明](#管理与运行说明)
- [升级与卸载](#升级与卸载)
- [故障排查](#故障排查)

</details>

## 正式版下载

当前默认正式版本：**v0.3.0**（LuCI `0.3.0-r1`，cloudflared `2026.12.2-r1`）。后续安装和升级文档均以此版本为默认版本。

[打开 GitHub 最新正式版 Release 下载页](https://github.com/mengxianbo/Cloudflare-Tunnel/releases/latest) · [v0.3.0 固定版本下载页](https://github.com/mengxianbo/Cloudflare-Tunnel/releases/tag/v0.3.0)

每种架构需要下载两个 IPK：一个是 `cloudflared` 运行程序包，另一个是 `luci-app-cloudflare-tunnel` 管理界面包。**两个包必须来自同一版本、同一架构，不能混用。** GitHub Release 附件不是带 `Packages.gz` 索引的标准 opkg feed，因此这里使用固定 Release 下载地址安装，不要把 Release 页面地址添加为 `src/gz` 软件源。

## 支持平台与架构

本次正式版使用 OpenWrt **24.10.8 SDK** 构建，发布以下目标：

| 发布资产后缀 | 目标架构 | 适用设备 |
| --- | --- | --- |
| `x86_64` | x86_64 | Intel / AMD 64 位软路由、PC、虚拟机 |
| `aarch64_generic` | ARM64 / AArch64 | 符合 generic ARM64 ABI 的设备 |
| `arm_cortex-a7_neon-vfpv4` | ARMHF | ARMv7 Cortex-A7 且具备 NEON、VFPv4 的设备 |

以下平台**不在 v0.3.0 支持范围内**：32 位 x86、MIPS、MIPS LE，以及不符合上述 ARMHF 指令集条件的 ARM 设备。不能仅凭“ARM”或“64 位”字样判断兼容性，请核对设备实际架构和 OpenWrt 软件包架构。

建议先在路由器执行以下命令确认系统信息：

```sh
ubus call system board
uname -m
opkg print-architecture
```

常见判断：`uname -m` 显示 `x86_64` 通常选择 x86_64 包；显示 `aarch64` 通常选择 ARM64 包。ARMHF 请进一步确认 CPU 指令集和 `opkg print-architecture` 输出与发布目标匹配。**不要把 ARMHF 包安装到 ARM64 或其他 ARM32 设备上试运气。**

## 安装方式一：OpenWrt 命令行

以 root 身份登录 OpenWrt。下面示例分别列出三种架构，**只执行与你的设备匹配的一组命令**。

### 1. 更新软件包索引

```sh
opkg update
```

设备需要能够访问 OpenWrt 软件源和 GitHub Release 下载地址。若软件源不可用，请先修复软件源或网络连接。

### 2. 下载并安装 x86_64 版本

```sh
set -e
cd /tmp
wget -O cloudflared_2026.12.2-r1_x86_64.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/cloudflared_2026.12.2-r1_x86_64.ipk
wget -O luci-app-cloudflare-tunnel_0.3.0-r1_x86_64.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/luci-app-cloudflare-tunnel_0.3.0-r1_x86_64.ipk
echo 'fe8b1793b66e32148aa0376ab3aa48dc6c8f43cf40ba8715d8a97e1fa8487a5b  cloudflared_2026.12.2-r1_x86_64.ipk' | sha256sum -c
echo 'da0a55b1c5a418d1a315287f60238bc36bfe10d16f20f844fc63d8982bb33679  luci-app-cloudflare-tunnel_0.3.0-r1_x86_64.ipk' | sha256sum -c
opkg install ./cloudflared_2026.12.2-r1_x86_64.ipk
opkg install ./luci-app-cloudflare-tunnel_0.3.0-r1_x86_64.ipk
```

### 3. 下载并安装 ARM64 版本

```sh
set -e
cd /tmp
wget -O cloudflared_2026.12.2-r1_aarch64_generic.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/cloudflared_2026.12.2-r1_aarch64_generic.ipk
wget -O luci-app-cloudflare-tunnel_0.3.0-r1_aarch64_generic.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/luci-app-cloudflare-tunnel_0.3.0-r1_aarch64_generic.ipk
echo '08da142b32420dc68326a3ee5718762407559110b4868ae46f12fce01da0a5f7  cloudflared_2026.12.2-r1_aarch64_generic.ipk' | sha256sum -c
echo 'cff574e01efb8670c1558bca17d974237068517a3d0e3a4bffc077011d3f7447  luci-app-cloudflare-tunnel_0.3.0-r1_aarch64_generic.ipk' | sha256sum -c
opkg install ./cloudflared_2026.12.2-r1_aarch64_generic.ipk
opkg install ./luci-app-cloudflare-tunnel_0.3.0-r1_aarch64_generic.ipk
```

### 4. 下载并安装 ARMHF 版本

仅适用于符合 ARMv7 Cortex-A7、NEON、VFPv4 条件且软件包架构匹配的设备。

```sh
set -e
cd /tmp
wget -O cloudflared_2026.12.2-r1_arm_cortex-a7_neon-vfpv4.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/cloudflared_2026.12.2-r1_arm_cortex-a7_neon-vfpv4.ipk
wget -O luci-app-cloudflare-tunnel_0.3.0-r1_arm_cortex-a7_neon-vfpv4.ipk https://github.com/mengxianbo/Cloudflare-Tunnel/releases/download/v0.3.0/luci-app-cloudflare-tunnel_0.3.0-r1_arm_cortex-a7_neon-vfpv4.ipk
echo '0af84c0d97b75c3b3ed32353870686d989db1e973ada5a38ee41a920dcc83f03  cloudflared_2026.12.2-r1_arm_cortex-a7_neon-vfpv4.ipk' | sha256sum -c
echo 'a2ef93955ba7523e7a5cafa22379b7cf7bfd1317470346f75d65818c3ce0b6e7  luci-app-cloudflare-tunnel_0.3.0-r1_arm_cortex-a7_neon-vfpv4.ipk' | sha256sum -c
opkg install ./cloudflared_2026.12.2-r1_arm_cortex-a7_neon-vfpv4.ipk
opkg install ./luci-app-cloudflare-tunnel_0.3.0-r1_arm_cortex-a7_neon-vfpv4.ipk
```

### 5. 安装完成后检查

```sh
opkg list-installed | grep -E '^(cloudflared|luci-app-cloudflare-tunnel) '
```

安装成功后，刷新 LuCI 页面。菜单入口为 **服务 → Cloudflare Tunnel**。如果菜单没有立即出现，请重新登录 LuCI 或清理浏览器缓存后再查看。

> 如果 `opkg install` 提示缺少依赖，请确认已执行 `opkg update`、软件源与当前固件版本匹配，并检查错误中指出的具体依赖。不要通过强制忽略依赖的方式安装。

## 安装方式二：LuCI 图形界面

1. 在电脑或手机浏览器打开 [v0.3.0 Release 下载页](https://github.com/mengxianbo/Cloudflare-Tunnel/releases/tag/v0.3.0)。
2. 根据路由器架构，下载对应的两个 IPK：`cloudflared` 和 `luci-app-cloudflare-tunnel`。
3. 登录 OpenWrt 管理页面，进入 **系统 → 软件包**。
4. 在“上传软件包”区域选择并上传 `cloudflared` IPK，按页面提示安装。
5. 再上传并安装同一架构的 `luci-app-cloudflare-tunnel` IPK。
6. 安装完成后刷新页面，进入 **服务 → Cloudflare Tunnel**。

如果软件包页面提示依赖缺失，先更新软件包列表并确认固件软件源可用，再重新安装。

## 首次配置

### 第一步：在 Cloudflare 创建 Tunnel 并获取 Token

1. 登录 [Cloudflare Zero Trust 控制台](https://one.dash.cloudflare.com/)。
2. 进入 Networks / Connectors / Cloudflare Tunnels（控制台菜单名称可能随版本调整）。
3. 创建一个 Cloudflare Tunnel，选择适合的连接器类型。
4. 进入该 Tunnel 的安装或配置页面，复制 Tunnel Token。
5. 回到 OpenWrt 的 **服务 → Cloudflare Tunnel**，添加一条隧道记录。

Token 输入框中只粘贴 Token 本身，不要粘贴整条 `cloudflared tunnel run --token ...` 命令，也不要填写 Cloudflare API Token。

### 第二步：填写 LuCI 隧道信息

每条隧道按实际情况填写：

- **名称**：自定义名称，方便识别不同服务。
- **Tunnel Token**：粘贴该 Tunnel 对应的 Token。
- **服务类型**：选择 HTTP、HTTPS、SSH、普通 TCP、RDP 或 SMB。
- **目标地址**：填写 OpenWrt 本机或 LAN 内目标设备的地址。
- **目标端口**：填写目标服务实际监听的端口。
- **传输协议**：选择自动、QUIC 或 HTTP/2；一般先使用自动。
- **开机自启动**：按需要启用。

特别注意：`127.0.0.1` / `localhost` 指 **运行 cloudflared 的 OpenWrt 路由器本机**，不是你的电脑，也不是 LAN 内其他服务器。若服务运行在 NAS、电脑或另一台服务器上，应填写该设备的 LAN IP，例如 `192.168.1.100`。

### 第三步：保存并启动

1. 保存隧道配置。
2. 确认 Cloudflare 后台已经为该 Tunnel 配置 Published Application Route（见下一节）。
3. 在对应隧道卡片中启动隧道。
4. 查看卡片状态；需要停止、重启、编辑或删除时，只操作对应的隧道卡片。

## Cloudflare 后台配置（必须完成）

**仅在 OpenWrt 中填写 Token 和目标地址，不会自动在 Cloudflare 后台创建公网域名路由。** 每条 Tunnel 都需要在 Cloudflare Zero Trust 控制台单独配置：

1. 打开与 Token 对应的 Tunnel。
2. 进入 Public Hostnames / Published application routes（具体名称以控制台当前界面为准）。
3. 添加一条 Published Application。
4. 设置公网 Hostname，例如 `nas.example.com`。
5. 将 Service URL 设置为实际内网服务地址，并确保协议、地址、端口正确。
6. 保存后再启动或检查对应 Tunnel。

Service URL 示例：

| 服务类型 | Cloudflare 后台 Service URL 示例 |
| --- | --- |
| HTTP | `http://192.168.1.100:8080` |
| HTTPS | `https://192.168.1.100:443` |
| SSH | `ssh://192.168.1.100:22` |
| 普通 TCP | `tcp://192.168.1.100:3306` |
| RDP | `rdp://192.168.1.100:3389` |
| SMB | `smb://192.168.1.100:445` |

以上是 Service URL 格式示例，请替换成你的真实服务地址和端口。若服务就在 OpenWrt 本机，可以使用 `localhost`；若服务位于 LAN 其他设备，必须使用该设备的 LAN IP。

参考 Cloudflare 官方文档：[Set up a Cloudflare Tunnel](https://developers.cloudflare.com/tunnel/get-started/) 及 [Routing to a Tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/routing-to-tunnel/)。

## 隧道类型与客户端访问

| 类型 | 典型用途 | 客户端注意事项 |
| --- | --- | --- |
| HTTP / HTTPS | 网站、Web 管理界面 | 浏览器访问配置的公网 Hostname |
| SSH | Linux / 路由器远程管理 | 访问端需要运行 cloudflared 本地转发，再连接本地端口 |
| 普通 TCP | 数据库及其他 TCP 应用 | 访问端需要运行 cloudflared 本地转发，再让应用连接本地端口 |
| RDP | Windows 远程桌面 | 访问端需要 cloudflared / Cloudflare 支持的客户端访问方案 |
| SMB | 文件共享 | 访问端需要适配的 Cloudflare 客户端访问方案；不能把公网 Hostname 当作普通 SMB 服务器地址直接使用 |

**非 HTTP 服务的重要说明：** SSH、普通 TCP、RDP、SMB 等不能仅靠路由器端 Tunnel 就让任意浏览器或原生客户端直接访问。通常需要在访问端安装并运行 Cloudflare `cloudflared`，通过 `cloudflared access` 建立本地转发，再让对应客户端连接本机转发端口；也可以根据场景评估 Cloudflare WARP / 私有网络路由方案。具体访问方式取决于 Cloudflare 对应协议和客户端支持情况。此插件不提供通用 UDP 穿透能力。

## 管理与运行说明

- 支持添加多条独立 Tunnel；每条隧道分别保存 Token、目标服务、协议和开机启动设置。
- 每条隧道可以独立启动、停止、重启、编辑和删除；对一条隧道的操作不应影响其他隧道。
- 启用开机自启动的隧道会在路由器启动后按配置启动。
- 默认直连 Cloudflare，不通过 OpenRung 或 PassWall 代理。
- LuCI 页面不提供日志或 Metrics 面板；运行日志由系统日志记录，可在 **系统 → 系统日志** 查看。

## 升级与卸载

### 升级

1. 先备份重要配置，并记录当前 Tunnel Token（不要把 Token 发给他人）。
2. 从新版本 Release 下载与你设备架构匹配的两个 IPK。
3. 按“安装方式一”或“安装方式二”安装新版本。
4. 确认两个包都升级完成后，刷新 LuCI 并检查隧道配置和运行状态。

跨版本升级是否保留配置取决于包升级过程和配置文件处理情况；重要配置请务必提前备份。不要混装不同架构或不同版本的两个包。

### 卸载

以 root 身份执行：

```sh
opkg remove luci-app-cloudflare-tunnel
opkg remove cloudflared
```

也可以在 LuCI **系统 → 软件包** 中分别卸载这两个包。卸载前请先停止隧道并备份需要保留的配置。卸载后检查软件包列表，确认两个包均已移除。

## 故障排查

- **找不到 LuCI 菜单**：确认两个 IPK 都已安装成功，重新登录 LuCI 或刷新浏览器缓存。
- **提示架构不匹配**：重新核对 `opkg print-architecture`，下载正确架构的两个 IPK；不要强制安装。
- **提示依赖缺失**：执行 `opkg update`，检查当前固件的软件源和依赖包是否可用。
- **Tunnel 无法连接**：检查路由器 DNS、系统时间、互联网连通性，以及是否能访问 Cloudflare；检查 Token 是否属于该 Tunnel、是否完整且未被撤销。
- **Tunnel 显示已连接但域名打不开**：检查 Cloudflare 后台是否已创建正确的 Published Application Route、Hostname 和 Service URL；确认目标设备 IP、端口和服务本身可从路由器访问。
- **本机服务正常但 LAN 服务失败**：确认目标地址填写的是 LAN 设备真实 IP，而不是误填 `127.0.0.1`；检查目标设备服务监听地址和 LAN 访问策略。
- **SSH / TCP / RDP / SMB 无法直接打开**：这是非 HTTP 服务的客户端访问方式限制，请按上文在访问端配置 cloudflared 或 WARP 访问方案。

## 版本与构建说明

- LuCI 插件版本：`0.3.0`
- cloudflared 版本：`2026.12.2`
- 构建目标：OpenWrt 24.10.8 SDK
- 发布架构：x86_64、aarch64_generic、arm_cortex-a7_neon-vfpv4（ARMHF）
- 正式版： [v0.3.0 Release](https://github.com/mengxianbo/Cloudflare-Tunnel/releases/tag/v0.3.0)
- v0.3.0：升级官方 cloudflared 至 2026.12.2；构建时校验官方 SHA-256 和二进制版本；保留原有多隧道 UCI 配置与 LuCI 管理界面。

GitHub Actions 编译和发布成功，代表对应目标的软件包已成功构建并上传；不等于所有品牌、型号和固件分支都已完成实体设备兼容性测试。请先确认架构和依赖，再在目标设备上安装验证。
