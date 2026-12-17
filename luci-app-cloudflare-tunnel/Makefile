include $(TOPDIR)/rules.mk

LUCI_TITLE:=Cloudflare Tunnel
LUCI_DESCRIPTION:=Chinese LuCI management interface for Cloudflare Tunnel
LUCI_DEPENDS:=+cloudflared +luci-base +rpcd +uhttpd
LUCI_PKGARCH:=all
PKG_VERSION:=0.1.0
PKG_RELEASE:=1

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt build system
