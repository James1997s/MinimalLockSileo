TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DotMatrixClock
DotMatrixClock_FILES = Tweak.x
DotMatrixClock_CFLAGS = -fobjc-arc
DotMatrixClock_FRAMEWORKS = UIKit Foundation QuartzCore
DotMatrixClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
