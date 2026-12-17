local sys = require "luci.sys"
local uci = require "luci.model.uci".cursor()

m = Map("cloudflare_tunnel", translate("Cloudflare Tunnel"),
	translate("作者：https://github.com/mengxianbo\n导入现有 Tunnel Token，建立路由器到 Cloudflare 的出站连接。此插件不会修改网络、DNS 或防火墙设置。"))

s = m:section(TypedSection, "tunnel", translate("隧道列表"))
-- Render each tunnel as a vertically stacked form, never as a wide table.
s.template = "cloudflare_tunnel/tsection"
s.addremove = true
s.anonymous = true
s.sortable = true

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
		service_type = "http",
		protocol = "auto",
		enabled = "0"
	})
	uci:save("cloudflare_tunnel")
	uci:commit("cloudflare_tunnel")
	sys.call("/etc/init.d/cloudflare-tunnel enable >/dev/null 2>&1")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "cloudflare_tunnel") .. "?edit=" .. id)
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

service_type = s:option(ListValue, "service_type", translate("服务类型"))
service_type:value("http", "HTTP")
service_type:value("https", "HTTPS")
service_type:value("ssh", "SSH")
service_type:value("tcp", translate("普通 TCP（数据库、其他 TCP 服务）"))
service_type:value("rdp", "RDP（远程桌面）")
service_type:value("smb", "SMB（文件共享）")
service_type.default = "http"
service_type.rmempty = false
service_type.description = translate("用于核对 Cloudflare 后台 Published Application 的 Service 类型；不会自动修改 Cloudflare 后台路由。")

target = s:option(Value, "target", translate("内网目标地址和端口"))
target.rmempty = false
target.placeholder = "例如：192.168.1.100:22"
target.description = translate("只填写内网主机地址:端口。Cloudflare 后台 Service URL 需按服务类型添加对应前缀，例如 SSH 用 ssh://192.168.1.100:22，HTTP 用 http://192.168.1.100:8080。IPv6 地址请使用方括号。")

protocol = s:option(ListValue, "protocol", translate("Tunnel 传输协议"))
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
