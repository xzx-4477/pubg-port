ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = kingPort
kingPort_FILES = Tweak.xm
kingPort_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
