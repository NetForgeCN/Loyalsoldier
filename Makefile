#
# Copyright (C) 2015-2016 OpenWrt.org
#
# This is free software, licensed under the GNU General Public License v3.
#
# Data comes from a pinned release of NetForgeCN/v2ray-rules-dat (GEO_TAG and
# SHA-256 digests in pins.mk, maintained by scripts/pin-geodata.py). The build
# never resolves "latest", so a given commit always produces identical data.
#

include $(TOPDIR)/rules.mk
include $(CURDIR)/pins.mk

PKG_NAME:=v2ray-geodata
PKG_VERSION:=$(GEO_TAG)
PKG_RELEASE:=1

PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)

PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=sbwml <admin@cooluc.com>

GEO_BASE:=https://github.com/NetForgeCN/v2ray-rules-dat/releases/download/$(GEO_TAG)/

define Download/geoip
  URL:=$(GEO_BASE)
  URL_FILE:=geoip.dat
  FILE:=geoip.dat.$(GEO_TAG)
  HASH:=$(GEOIP_SHA256)
endef

define Download/geosite
  URL:=$(GEO_BASE)
  URL_FILE:=geosite.dat
  FILE:=geosite.dat.$(GEO_TAG)
  HASH:=$(GEOSITE_SHA256)
endef

include $(INCLUDE_DIR)/package.mk

define Package/v2ray-geodata/default
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=IP Addresses and Names
  URL:=https://www.v2fly.org
  PKGARCH:=all
endef

define Package/v2ray-geoip
  $(call Package/v2ray-geodata/default)
  TITLE:=GeoIP List for V2Ray
  LICENSE:=CC-BY-SA-4.0
endef

define Package/v2ray-geosite
  $(call Package/v2ray-geodata/default)
  TITLE:=Geosite List for V2Ray
  LICENSE:=GPL-3.0
endef

define Build/Prepare
	$(call Download,geoip)
	$(call Download,geosite)
endef

define Build/Compile
endef

define Package/v2ray-geoip/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(DL_DIR)/geoip.dat.$(GEO_TAG) $(1)/usr/share/v2ray/geoip.dat
endef

define Package/v2ray-geosite/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(DL_DIR)/geosite.dat.$(GEO_TAG) $(1)/usr/share/v2ray/geosite.dat
endef

$(eval $(call BuildPackage,v2ray-geoip))
$(eval $(call BuildPackage,v2ray-geosite))
