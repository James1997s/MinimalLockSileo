TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PenguinWalkClock
PenguinWalkClock_FILES = Tweak.x
PenguinWalkClock_CFLAGS = -fobjc-arc
PenguinWalkClock_FRAMEWORKS = UIKit Foundation QuartzCore
PenguinWalkClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
