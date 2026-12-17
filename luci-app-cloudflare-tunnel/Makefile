include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-cloudflare-tunnel
PKG_VERSION:=0.2.0
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=Cloudflare Tunnel LuCI

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-cloudflare-tunnel
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=Cloudflare Tunnel
  DEPENDS:=+cloudflared +luci-base
endef

define Package/luci-app-cloudflare-tunnel/description
 Chinese multi-tunnel LuCI management interface for Cloudflare Tunnel.
endef

define Build/Compile
endef

define Package/luci-app-cloudflare-tunnel/install
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/controller
	$(INSTALL_DATA) ./luasrc/controller/cloudflare_tunnel.lua $(1)/usr/lib/lua/luci/controller/cloudflare_tunnel.lua
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/model/cbi
	$(INSTALL_DATA) ./luasrc/model/cbi/cloudflare_tunnel.lua $(1)/usr/lib/lua/luci/model/cbi/cloudflare_tunnel.lua
	$(INSTALL_DIR) $(1)/usr/lib/lua/luci/view/cloudflare_tunnel
	$(INSTALL_DATA) ./luasrc/view/cloudflare_tunnel/tsection.htm $(1)/usr/lib/lua/luci/view/cloudflare_tunnel/tsection.htm
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./root/etc/config/cloudflare_tunnel $(1)/etc/config/cloudflare_tunnel
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./root/etc/init.d/cloudflare-tunnel $(1)/etc/init.d/cloudflare-tunnel
endef

$(eval $(call BuildPackage,luci-app-cloudflare-tunnel))
