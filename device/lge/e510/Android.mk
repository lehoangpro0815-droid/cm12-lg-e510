LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),e510)
  include $(call all-makefiles-under,$(LOCAL_PATH))
endif
