TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TamagotchiClock
TamagotchiClock_FILES = Tweak.x
TamagotchiClock_CFLAGS = -fobjc-arc
TamagotchiClock_FRAMEWORKS = UIKit Foundation QuartzCore
TamagotchiClock_INSTALL_PATH = /usr/lib/TweakInject

after-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/usr/lib/TweakInject/TamagotchiClockAssets$(ECHO_END)
	$(ECHO_NOTHING)cp assets/pet_sprite.png $(THEOS_STAGING_DIR)/usr/lib/TweakInject/TamagotchiClockAssets/pet_sprite.png$(ECHO_END)

include $(THEOS_MAKE_PATH)/tweak.mk
