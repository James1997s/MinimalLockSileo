TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SteamboatWaveClock
SteamboatWaveClock_FILES = Tweak.x
SteamboatWaveClock_CFLAGS = -fobjc-arc
SteamboatWaveClock_FRAMEWORKS = UIKit Foundation QuartzCore
SteamboatWaveClock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
