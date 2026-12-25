include $(TOPDIR)/rules.mk

PKG_NAME:=early-sysupgrade
PKG_VERSION:=1.1.0
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define Package/early-sysupgrade
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Stage sysupgrade images for preinit flashing
  PKGARCH:=all
endef

define Package/early-sysupgrade/description
  Intercepts CLI and LuCI sysupgrade calls to stage the image in /overlay
  and flashes it during preinit before init.d services start.
endef

define Build/Compile
endef

define Package/early-sysupgrade/install
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./files/99-early-sysupgrade $(1)/etc/uci-defaults/99-early-sysupgrade
	$(INSTALL_DIR) $(1)/lib/preinit
	$(INSTALL_BIN) ./files/85_early_sysupgrade $(1)/lib/preinit/85_early_sysupgrade
	$(INSTALL_DIR) $(1)/usr/libexec
	$(INSTALL_BIN) ./files/early-sysupgrade-wrapper $(1)/usr/libexec/early-sysupgrade-wrapper
endef

$(eval $(call BuildPackage,early-sysupgrade))
