################################################################################
#
# landscape
#
################################################################################

LANDSCAPE_VERSION = v0.18.2
LANDSCAPE_SITE = https://github.com/ThisSeanZhang/landscape/releases/download/$(LANDSCAPE_VERSION)
LANDSCAPE_SOURCE = landscape-webserver-x86_64
LANDSCAPE_STATIC_SOURCE = static.zip

LANDSCAPE_PKGDIR = $(BR2_EXTERNAL_BUILD_LANDSCAPE_PATH)/package/landscape
LANDSCAPE_TARGET_BIN = /root/landscape-webserver
LANDSCAPE_TARGET_HOME = /root/.landscape-router
LANDSCAPE_TARGET_BANNER_SCRIPT = /usr/libexec/landscape/show-banner.sh

LANDSCAPE_EXTRA_DOWNLOADS = $(LANDSCAPE_STATIC_SOURCE)

LANDSCAPE_DEPENDENCIES = elfutils

define LANDSCAPE_EXTRACT_CMDS
	cp $(LANDSCAPE_DL_DIR)/$(LANDSCAPE_SOURCE) $(@D)/landscape-webserver
endef

define LANDSCAPE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/landscape-webserver $(TARGET_DIR)$(LANDSCAPE_TARGET_BIN)
	$(INSTALL) -D -m 0755 $(LANDSCAPE_PKGDIR)/show-banner.sh \
		$(TARGET_DIR)$(LANDSCAPE_TARGET_BANNER_SCRIPT)

	$(INSTALL) -d -m 0755 $(TARGET_DIR)$(LANDSCAPE_TARGET_HOME)
	$(UNZIP) -o $(LANDSCAPE_DL_DIR)/$(LANDSCAPE_STATIC_SOURCE) -d $(TARGET_DIR)$(LANDSCAPE_TARGET_HOME)
endef

define LANDSCAPE_INSTALL_INIT_SYSTEMD
	$(INSTALL) -D -m 0644 $(LANDSCAPE_PKGDIR)/landscape.service \
		$(TARGET_DIR)/usr/lib/systemd/system/landscape.service
	$(INSTALL) -D -m 0644 $(LANDSCAPE_PKGDIR)/banner.service \
		$(TARGET_DIR)/usr/lib/systemd/system/banner.service

	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -fs ../../../../usr/lib/systemd/system/landscape.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/landscape.service
	ln -fs ../../../../usr/lib/systemd/system/banner.service \
		$(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/banner.service
endef

$(eval $(generic-package))
