module("luci.controller.cloudflare_tunnel", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/cloudflare_tunnel") then
		return
	end
	entry({"admin", "services", "cloudflare_tunnel"}, cbi("cloudflare_tunnel"), _("Cloudflare Tunnel"), 60).dependent = true
end
