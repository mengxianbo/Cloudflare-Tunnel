include $(TOPDIR)/rules.mk

PKG_NAME:=cloudflared
PKG_VERSION:=2026.12.1
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=Cloudflare

include $(INCLUDE_DIR)/package.mk

define Package/cloudflared
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Cloudflare Tunnel daemon
  URL:=https://github.com/cloudflare/cloudflared
endef

define Package/cloudflared/description
 Official Cloudflare Tunnel daemon binary for supported OpenWrt architectures.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	cp $(CURDIR)/files/usr/bin/cloudflared $(PKG_BUILD_DIR)/cloudflared
endef

define Build/Compile
endef

define Package/cloudflared/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/cloudflared $(1)/usr/bin/cloudflared
endef

$(eval $(call BuildPackage,cloudflared))
