export THEOS_PACKAGE_SCHEME = rootless

TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e
libFLEX_ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KakaoTweaks

KakaoTweaks_FILES = $(shell find src -type f \( -iname \*.x -o -iname \*.xm -o -iname \*.m \))
KakaoTweaks_FRAMEWORKS = UIKit
KakaoTweaks_CFLAGS = -fobjc-arc

SUBPROJECTS += modules/FLEXing/libflex
include $(THEOS_MAKE_PATH)/aggregate.mk

include $(THEOS_MAKE_PATH)/tweak.mk
