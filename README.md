# Samsung Galaxy A32 5G (SM-A326B)

Initial LineageOS device-tree scaffold for the Samsung Galaxy A32 5G (a32x / SM-A326B), based on stock firmware A326BXXSECYB5. The stock system image is Android 13 / SDK 33; the vendor image is Android 12 / SDK 31. Both identify MT6853, and the device first API level is 30.

Stock evidence collected so far:
- `boot.img` is 32 MiB and contains the command line `bootopt=64S3,32N2,64N2 loop.max_part=7` with 2048-byte pages. The Android v2 header confirms gzip kernel data, base `0x40000000`, kernel offset `0x80000`, ramdisk offset `0x07c80000`, tags/DTB offset `0x0bc80000`, and a 152298-byte DTB; these values are recorded in `boot-offsets.mk`. The stock base DTB and six-entry EUR Open DTBO table (revisions 00, 01, 02, 03, 05, and 08) are included under `prebuilt/`; the DTBO table is trimmed before the stock AVB footer so the build can create its own footer. The PIT confirms an 8 MiB DTBO partition.
- The extracted vendor VINTF manifest is included in `vintf/manifest.xml`.
- `vendor-full-list.txt` confirms `vendor/etc/fstab.mt6853`, `vendor/etc/init/init.a32x.rc`, and the stock vendor service inventory. The stock `fstab.mt6853` appears in both the boot ramdisk and vendor image; `Device.mk` now installs it to both locations and selects it for recovery.
- `A32X_EUR_OPEN.pit` confirms 4 KiB PIT blocks and exact `boot` (8192 blocks), `recovery` (10240 blocks), and `super` (1920000 blocks) partition sizes. `partition-sizes.mk` contains the corresponding byte sizes.
- The physical `super` size is verified from the PIT. The block-device fstab has been extracted from the logical vendor partition. Super metadata confirms the `main` group contains `system`, `vendor`, `product`, and `odm`, with a 7,860,125,696-byte maximum. The physical super partition is 7,864,320,000 bytes, leaving 4 MiB for metadata/alignment; these are group limits, not per-image target sizes. `lpunpack` confirms stock logical extents of 4,979,355,648 bytes for system, 907,517,952 for vendor, 1,397,649,408 for product, and 4,349,952 for odm (7,288,872,960 bytes total), leaving 571,252,736 bytes unused in the group.

The tree has not been built or boot-tested. The public kernel source is [revx0012/android_kernel_samsung_a32_5g](https://github.com/revx0012/android_kernel_samsung_a32_5g), branch `ksu1`; source validation found Linux 4.14.186, `a32x_defconfig`, `CONFIG_MODVERSIONS=y`, and A32x EUR Open device-tree sources. The stock kernel reports release `4.14.186-27095505`; vendor modules use matching vermagic, so `LOCALVERSION=` clears any build-environment suffix while preserving the defconfig suffix. Thirteen stock module files and their module metadata are now in `proprietary-files.txt`. All nine `.ko` files report vermagic `4.14.186-27095505 SMP preempt mod_unload modversions aarch64`; the stock `modules.load` ordering is retained. Check the source out at `kernel/samsung/a32x` and use Android clang r383902.

The stock vendor targets SELinux policy version 31.0. `BOARD_SEPOLICY_VERS` matches it. The proprietary list preserves stock vendor CIL, the API 31 public-policy mapping, and vendor context files; device-specific additions remain empty until enforcing-mode AVC logs justify rules. Policy compatibility, label loading, and the rebuilt image still need validation in a full ROM build and on-device. The system fingerprint, vendor properties, Cortex-A55 Bionic variants, and 300 dpi LCD density match stock properties.












## Extracting proprietary files

`extract-files.sh` is a LineageOS helper and must run with this tree installed at `device/samsung/a32x` inside a configured LineageOS source checkout. It uses `extract_utils.sh` from that checkout to create `vendor/samsung/a32x` and generate its makefiles.

The script accepts `adb` (default) or a directory containing an extracted vendor filesystem. For the supplied `vendor.img` on Windows, unpack it first:

```powershell
7z x 'D:\A32 5G work\vendor.img' -o'D:\A32 5G work\vendor-dump'
```

Then, from the Android source root, run:

```bash
device/samsung/a32x/extract-files.sh 'D:/A32 5G work/vendor-dump'
```

Running the script from a standalone copy of this device tree will not work because the Android source tree and `extract_utils.sh` are not present.
