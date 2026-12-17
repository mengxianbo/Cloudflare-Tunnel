local sys = require "luci.sys"

m = Map("cloudflare_tunnel", translate("Cloudflare Tunnel"),
	translate("导入现有 Tunnel Token，建立路由器到 Cloudflare 的出站连接。此插件不会修改网络、DNS 或防火墙设置。"))

s = m:section(NamedSection, "main", "cloudflare_tunnel", translate("连接配置"))
s.addremove = false

enabled = s:option(Flag, "enabled", translate("启用并允许开机启动"))
enabled.rmempty = false

token = s:option(Value, "token", translate("Tunnel Token"))
token.password = true
token.rmempty = true
token.description = translate("从 Cloudflare Zero Trust → Networks → Tunnels → 对应 Tunnel 复制 Token。Token 属于敏感凭据，请勿分享。")

protocol = s:option(ListValue, "protocol", translate("连接协议"))
protocol:value("auto", "自动")
protocol:value("quic", "QUIC")
protocol:value("http2", "HTTP/2")

loglevel = s:option(ListValue, "loglevel", translate("日志级别"))
loglevel:value("info", "Info")
loglevel:value("warn", "Warn")
loglevel:value("error", "Error")
loglevel:value("debug", "Debug")

metrics = s:option(Value, "metrics", translate("本机监控监听地址"))
metrics.default = "127.0.0.1:20241"
metrics.description = translate("仅监听本机回环地址，不对局域网或公网开放。")

local ctl = s:option(Button, "_start", translate("启动"))
ctl.inputstyle = "apply"
ctl.write = function()
	sys.call("/etc/init.d/cloudflare-tunnel enable >/dev/null 2>&1")
	sys.call("/etc/init.d/cloudflare-tunnel restart >/dev/null 2>&1")
end

local stop = s:option(Button, "_stop", translate("停止"))
stop.inputstyle = "reset"
stop.write = function()
	sys.call("/etc/init.d/cloudflare-tunnel stop >/dev/null 2>&1")
	sys.call("/etc/init.d/cloudflare-tunnel disable >/dev/null 2>&1")
end

local status = s:option(DummyValue, "_status", translate("当前状态"))
status.rawhtml = true
status.cfgvalue = function()
	local running = sys.call("pgrep -f '[c]loudflared tunnel' >/dev/null 2>&1") == 0
	return running and translate("运行中") or translate("未运行")
end

-- Render logs as a normal CBI value. Do not depend on the optional
-- cbi/simple template, which is not shipped by every LuCI installation.
local log = s:option(DummyValue, "_log", translate("运行日志"))
log.description = translate("显示最近的 cloudflared 服务日志；Token 不会主动写入日志。")
log.cfgvalue = function()
	return sys.exec("logread -e cloudflared -e cloudflare-tunnel 2>/dev/null | tail -n 80")
end

return m
