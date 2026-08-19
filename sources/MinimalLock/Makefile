TARGET = iphone:clang:15.6:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MinimalLockFork

MinimalLockFork_FILES = Tweak.x
MinimalLockFork_CFLAGS = -fobjc-arc
MinimalLockFork_FRAMEWORKS = UIKit
MinimalLockFork_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk
