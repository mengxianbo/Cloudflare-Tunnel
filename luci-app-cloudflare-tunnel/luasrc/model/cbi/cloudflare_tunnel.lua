local sys = require "luci.sys"
local uci = require "luci.model.uci".cursor()

m = Map("cloudflare_tunnel", translate("Cloudflare Tunnel"),
	translate("项目地址：https://github.com/mengxianbo/Cloudflare-Tunnel\n导入现有 Tunnel Token，建立路由器到 Cloudflare 的出站连接。此插件不会修改网络、DNS 或防火墙设置。\n多隧道管理。每条隧道使用独立 Token 和独立进程；公网域名及 Published Application Route 需在 Cloudflare 后台绑定到对应 Tunnel。"))

s = m:section(TypedSection, "tunnel", translate("隧道列表"))
s.addremove = true
s.anonymous = true
s.sortable = true
s.template = "cbi/tblsection"

s.remove = function(self, section)
	sys.call("/etc/init.d/cloudflare-tunnel stop_tunnel " .. section .. " >/dev/null 2>&1")
	self.map.uci:delete("cloudflare_tunnel", section)
end

s.add = function(self, section)
	local id = "t" .. string.gsub(tostring(os.time()) .. tostring(math.random(1000,9999)), "[^%w]", "")
	uci:section("cloudflare_tunnel", "tunnel", id, {
		name = "新建隧道",
		token = "",
		target = "",
		protocol = "auto",
		enabled = "0"
	})
	uci:save("cloudflare_tunnel")
	uci:commit("cloudflare_tunnel")
	sys.call("/etc/init.d/cloudflare-tunnel enable >/dev/null 2>&1")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "cloudflare_tunnel"))
end

name = s:option(Value, "name", translate("服务名称"))
name.rmempty = false
name.placeholder = "例如：NAS、网站、远程桌面"

token = s:option(Value, "token", translate("Tunnel Token"))
token.password = true
token.rmempty = true
token.write = function(self, section, value)
	-- Password inputs are intentionally blank when editing an existing tunnel.
	-- Only replace the stored secret when the user enters a new value.
	if value and value ~= "" then
		self.map.uci:set("cloudflare_tunnel", section, "token", value)
	end
end
token.description = translate("填写此条 Tunnel 专属 Token。Token 保存在路由器配置中，请勿分享。")

target = s:option(Value, "target", translate("内网目标地址"))
target.rmempty = false
target.placeholder = "例如：http://192.168.1.100:8080"
target.description = translate("仅作配置记录和核对；实际 Service URL 必须在 Cloudflare 后台对应 Tunnel 的 Published Application Route 中设置。路由器本机服务可使用 localhost，其他设备填写其 LAN IP。")

protocol = s:option(ListValue, "protocol", translate("连接协议"))
protocol:value("auto", translate("自动"))
protocol:value("quic", "QUIC")
protocol:value("http2", "HTTP/2")
protocol.default = "auto"

enabled = s:option(Flag, "enabled", translate("开机自启动"))
enabled.rmempty = false
enabled.default = "0"

local status = s:option(DummyValue, "_status", translate("运行状态"))
status.cfgvalue = function(self, section)
	local svc = "cloudflare-tunnel-" .. section
	local cmd = "ubus call service list " .. string.format("%q", '{"name":"' .. svc .. '"}') .. " 2>/dev/null | jsonfilter -e " .. string.format("%q", "@['" .. svc .. "'].instances.main.running") .. " 2>/dev/null"
	local running = sys.exec(cmd):gsub("%s+", "")
	return running == "true" and translate("运行中") or translate("未运行")
end

local start = s:option(Button, "_start", translate("启动"))
start.inputstyle = "apply"
start.write = function(self, section)
	sys.call("/etc/init.d/cloudflare-tunnel enable >/dev/null 2>&1")
	sys.call("/etc/init.d/cloudflare-tunnel start_tunnel " .. section .. " >/dev/null 2>&1")
end

local stop = s:option(Button, "_stop", translate("停止"))
stop.inputstyle = "reset"
stop.write = function(self, section)
	sys.call("/etc/init.d/cloudflare-tunnel stop_tunnel " .. section .. " >/dev/null 2>&1")
end

local restart = s:option(Button, "_restart", translate("重启"))
restart.inputstyle = "reload"
restart.write = function(self, section)
	sys.call("/etc/init.d/cloudflare-tunnel restart_tunnel " .. section .. " >/dev/null 2>&1")
end

m.apply_on_parse = true
return m
