ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = GraffitiClock
GraffitiClock_FILES = Tweak.x
GraffitiClock_CFLAGS = -fobjc-arc
GraffitiClock_FRAMEWORKS = UIKit Foundation CoreText
GraffitiClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
