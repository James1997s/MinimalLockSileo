TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = iOS26BigClock
iOS26BigClock_FILES = Tweak.x
iOS26BigClock_CFLAGS = -fobjc-arc
iOS26BigClock_FRAMEWORKS = UIKit Foundation QuartzCore
iOS26BigClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
