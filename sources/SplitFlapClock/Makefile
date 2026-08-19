ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SplitFlapClock
SplitFlapClock_FILES = Tweak.x
SplitFlapClock_CFLAGS = -fobjc-arc
SplitFlapClock_FRAMEWORKS = UIKit Foundation
SplitFlapClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
