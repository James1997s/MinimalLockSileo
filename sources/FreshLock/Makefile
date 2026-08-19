ARCHS = arm64
TARGET = iphone:clang:15.6:15.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FreshLock
FreshLock_FILES = Tweak.x
FreshLock_CFLAGS = -fobjc-arc
FreshLock_FRAMEWORKS = UIKit
FreshLock_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS_MAKE_PATH)/tweak.mk

BUNDLE_NAME = FreshLockPrefs
FreshLockPrefs_FILES = FreshLockPrefs.m
FreshLockPrefs_INSTALL_PATH = /Library/PreferenceBundles
FreshLockPrefs_FRAMEWORKS = UIKit
FreshLockPrefs_PRIVATE_FRAMEWORKS = Preferences
FreshLockPrefs_CFLAGS = -fobjc-arc
FreshLockPrefs_BUNDLE_RESOURCES = FreshLockPrefs.plist

include $(THEOS_MAKE_PATH)/bundle.mk
