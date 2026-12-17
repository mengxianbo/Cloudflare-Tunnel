module("luci.controller.cloudflare_tunnel", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/cloudflare_tunnel") then
		return
	end
	entry({"admin", "services", "cloudflare_tunnel"}, cbi("cloudflare_tunnel"), _("Cloudflare Tunnel"), 60).dependent = true
	entry({"admin", "services", "cloudflare_tunnel", "status"}, call("action_status")).leaf = true
	entry({"admin", "services", "cloudflare_tunnel", "log"}, call("action_log")).leaf = true
end

function action_status()
	local running = luci.sys.call("pgrep -f '[c]loudflared tunnel' >/dev/null 2>&1") == 0
	local enabled = luci.sys.exec("uci -q get cloudflare_tunnel.main.enabled 2>/dev/null"):gsub("%s+$", "")
	luci.http.prepare_content("application/json")
	luci.http.write_json({ running = running, enabled = enabled == "1" })
end

function action_log()
	luci.http.prepare_content("text/plain; charset=utf-8")
	luci.http.write(luci.sys.exec("logread -e cloudflared -e cloudflare-tunnel 2>/dev/null | tail -n 120"))
end
