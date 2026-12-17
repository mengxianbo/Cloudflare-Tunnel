include $(TOPDIR)/rules.mk

LUCI_TITLE:=Cloudflare Tunnel
LUCI_DESCRIPTION:=Chinese LuCI management interface for Cloudflare Tunnel
LUCI_DEPENDS:=+cloudflared +luci-base
LUCI_PKGARCH:=all
PKG_VERSION:=0.1.0
PKG_RELEASE:=1

define Package/luci-app-cloudflare-tunnel/install
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./root/etc/config/cloudflare_tunnel $(1)/etc/config/cloudflare_tunnel
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./root/etc/init.d/cloudflare-tunnel $(1)/etc/init.d/cloudflare-tunnel
endef

include $(TOPDIR)/feeds/luci/luci.mk
