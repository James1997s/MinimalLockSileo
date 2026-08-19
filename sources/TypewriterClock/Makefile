ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TypewriterClock
TypewriterClock_FILES = Tweak.x
TypewriterClock_CFLAGS = -fobjc-arc
TypewriterClock_FRAMEWORKS = UIKit Foundation
TypewriterClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
