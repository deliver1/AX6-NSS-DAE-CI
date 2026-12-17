include $(TOPDIR)/rules.mk

PKG_NAME:=v2ray-geodata
PKG_VERSION:=$(shell date "+%Y.%m.%d")
PKG_RELEASE:=1

PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)
PKG_MAINTAINER:=AX6-NSS-DAE-CI

include $(INCLUDE_DIR)/package.mk

define Package/v2ray-geodata/default
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=IP Addresses and Names
  URL:=https://github.com/Loyalsoldier/v2ray-rules-dat
  PKGARCH:=all
endef

define Package/v2ray-geoip
  $(call Package/v2ray-geodata/default)
  TITLE:=GeoIP List for V2Ray / dae
  LICENSE:=CC-BY-SA-4.0
endef

define Package/v2ray-geosite
  $(call Package/v2ray-geodata/default)
  TITLE:=Geosite List for V2Ray / dae
  LICENSE:=GPL-3.0
endef

define Package/v2ray-geodata-updater
  $(call Package/v2ray-geodata/default)
  TITLE:=Geodata Updater for V2Ray / dae / honk
  LICENSE:=GPL-3.0
endef

GEOIP_URL:=https://github.com/Loyalsoldier/geoip/releases/latest/download/geoip.dat
GEOSITE_URL:=https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat

define Build/Compile
	( \
		set -e ; \
		cd "$(PKG_BUILD_DIR)" ; \
		curl -fsSL --retry 3 "$(GEOIP_URL)" -o geoip.dat ; \
		curl -fsSL --retry 3 "$(GEOIP_URL).sha256sum" -o geoip.dat.sha256sum ; \
		sha256sum -c geoip.dat.sha256sum ; \
		curl -fsSL --retry 3 "$(GEOSITE_URL)" -o geosite.dat ; \
		curl -fsSL --retry 3 "$(GEOSITE_URL).sha256sum" -o geosite.dat.sha256sum ; \
		sha256sum -c geosite.dat.sha256sum ; \
	)
endef

define Package/v2ray-geoip/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/geoip.dat $(1)/usr/share/v2ray/geoip.dat
endef

define Package/v2ray-geosite/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/geosite.dat $(1)/usr/share/v2ray/geosite.dat
endef

define Package/v2ray-geodata-updater/install
	$(INSTALL_DIR) $(1)/bin
	$(INSTALL_BIN) ./v2ray-geodata-updater $(1)/bin/
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./init.sh $(1)/etc/uci-defaults/95-v2ray-geodata-updater
endef

$(eval $(call BuildPackage,v2ray-geoip))
$(eval $(call BuildPackage,v2ray-geosite))
$(eval $(call BuildPackage,v2ray-geodata-updater))
