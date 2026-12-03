TARGET := iphone:clang:latest:13.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = pointeruid
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = PointerHide
PointerHide_FILES = Tweak.x
PointerHide_CFLAGS = -fobjc-arc
include $(THEOS_MAKE_PATH)/tweak.mk
