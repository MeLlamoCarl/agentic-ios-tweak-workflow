# Preferences.framework is missing from the newest SDKs: keep this subproject on 16.5.
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = __PROJ__Prefs
__PROJ__Prefs_FILES = __PFX__RootListController.m
__PROJ__Prefs_CFLAGS = -fobjc-arc
__PROJ__Prefs_FRAMEWORKS = UIKit
__PROJ__Prefs_PRIVATE_FRAMEWORKS = Preferences FrontBoardServices SpringBoardServices
__PROJ__Prefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
