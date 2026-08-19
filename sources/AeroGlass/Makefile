THEOS_PACKAGE_SCHEME = rootless
THEOS_PACKAGE_INSTALL_PREFIX = /var/jb
TARGET = iphone:clang:15.6:15.0
ARCHS = arm64

TWEAK_NAME = AeroGlass
AeroGlass_FILES = Tweak.x
AeroGlass_CFLAGS = -fobjc-arc
AeroGlass_FRAMEWORKS = UIKit Foundation
AeroGlass_INSTALL_PATH = /usr/lib/TweakInject

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk

BUNDLE_NAME = AeroGlassPrefs
AeroGlassPrefs_FILES = AeroGlassPrefs.m
AeroGlassPrefs_INSTALL_PATH = /Library/PreferenceBundles
AeroGlassPrefs_FRAMEWORKS = UIKit
AeroGlassPrefs_PRIVATE_FRAMEWORKS = Preferences
AeroGlassPrefs_CFLAGS = -fobjc-arc
AeroGlassPrefs_BUNDLE_RESOURCES = AeroGlassPrefs.plist

include $(THEOS_MAKE_PATH)/bundle.mk
