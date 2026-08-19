ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BigClock
BigClock_FILES = Tweak.x
BigClock_CFLAGS = -fobjc-arc
BigClock_FRAMEWORKS = UIKit Foundation
BigClock_INSTALL_PATH = /usr/lib/TweakInject
BigClock_RESOURCE_DIRS = assets

include $(THEOS_MAKE_PATH)/tweak.mk
