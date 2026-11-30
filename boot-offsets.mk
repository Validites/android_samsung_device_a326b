# Stock A326BXXSECYB5 boot.img header v2 values.
# Decoded from kernel_addr=0x40080000, ramdisk_addr=0x47c80000,
# tags_addr=dtb_addr=0x4bc80000, with base 0x40000000.
BOARD_MKBOOTIMG_ARGS += --base 0x40000000
BOARD_MKBOOTIMG_ARGS += --kernel_offset 0x00080000
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset 0x07c80000
BOARD_MKBOOTIMG_ARGS += --tags_offset 0x0bc80000
BOARD_MKBOOTIMG_ARGS += --dtb_offset 0x0bc80000
# Stock header also reports 2048-byte pages, v2, and a 152298-byte DTB.
