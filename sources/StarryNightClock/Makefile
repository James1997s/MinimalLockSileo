ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = StarryNightClock
StarryNightClock_FILES = Tweak.x
StarryNightClock_CFLAGS = -fobjc-arc
StarryNightClock_FRAMEWORKS = UIKit Foundation
StarryNightClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
