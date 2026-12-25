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
  Intercepts sysupgrade calls to stage the image and options in /overlay,
  reboots the system, and flashes the image during preinit before init.d starts.
endef

define Build/Compile
endef

define Package/early-sysupgrade/install
	$(INSTALL_DIR) $(1)/lib/preinit
	$(INSTALL_BIN) ./files/85_early_sysupgrade $(1)/lib/preinit/85_early_sysupgrade
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) ./files/sysupgrade $(1)/usr/sbin/sysupgrade
endef

$(eval $(call BuildPackage,early-sysupgrade))
