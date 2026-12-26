#
# SPDX-FileCopyrightText: 2025-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),a32x)
# Core make owns /vendor/odm -> /odm and root mount directories. Firmware
# is installed directly in /vendor/firmware by the extracted product.
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
