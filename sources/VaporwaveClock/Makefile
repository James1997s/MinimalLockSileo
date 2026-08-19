ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VaporwaveClock
VaporwaveClock_FILES = Tweak.x
VaporwaveClock_CFLAGS = -fobjc-arc
VaporwaveClock_FRAMEWORKS = UIKit Foundation
VaporwaveClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
