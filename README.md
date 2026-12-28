# Samsung Galaxy A32 5G (SM-A326B)

Unofficial LineageOS 22.2 (Android 15) device tree for the Samsung Galaxy A32 5G, based on the MediaTek MT6853 platform.

**Status: Bring-up in progress.**

The device tree has passed offline checks for extraction, kernel modules, SELinux, VINTF and partition configuration. A complete ROM build and hardware testing have not yet been performed.

## Device information

| Property | Value |
|---|---|
| Device | Samsung Galaxy A32 5G |
| Model | SM-A326B |
| Codename | `a32x` |
| Platform | MediaTek MT6853 |
| CPU | 6× Cortex-A55 + 2× Cortex-A76 |
| Architecture | arm64 |
| Kernel | Linux 4.14.186 |
| Android target | 15 |
| LineageOS | 22.2 |
| Vendor Android | 12 |
| First API level | 30 |
| VNDK | 31 |
| Display | 720 × 1600 |

Reference firmware: `A326BXXSECYB5` (BTU/OXM).

## Partition layout

Partition sizes were taken from the stock `A32X_EUR_OPEN.pit`.

| Partition | Size |
|---|---:|
| boot | 32 MiB |
| recovery | 40 MiB |
| dtbo | 8 MiB |
| super | 7.32 GiB |
| cache | 200 MiB |
| metadata | 32 MiB |
| userdata | Dynamic |

The `super` partition contains `system`, `vendor`, `product` and `odm`.

Partition sizes are defined in `partition-sizes.mk`.

## Kernel

Kernel source: [revx0012/android_kernel_samsung_a32_5g](https://github.com/revx0012/android_kernel_samsung_a32_5g)

- Branch: `ksu1`
- Version: 4.14.186
- Defconfig: `a32x_defconfig`
- `CONFIG_MODVERSIONS=y`
- KernelSU disabled to match stock.

Nine stock kernel modules are included as prebuilts. These must remain compatible with the compiled kernel, particularly their symbol CRCs and vermagic.

The supplied DTB and DTBO images are based on the stock firmware.

## Device tree contents

The tree includes:

- Stock-derived partition and boot configuration.
- Fstab and encryption settings.
- Init and ueventd configuration.
- Audio and media configuration.
- Camera profiles.
- Thermal policies.
- Wi-Fi, Bluetooth and GNSS configuration.
- NFC and fingerprint configuration.
- VINTF manifests.
- Framework and LineageOS overlays.
- Device-specific SELinux policies.
- Proprietary file extraction scripts.

The stock EFS and `sec_efs` partitions are handled separately. Both mount points are preserved.

Samsung-specific factory, account and diagnostic services are not started.

## Proprietary files

The proprietary file list contains 2,373 stock vendor files, including 78 firmware files and nine kernel modules.

The stock firmware dump should contain the `vendor/` directory at its root.

From the Android source tree, run:

```bash
cd device/samsung/a32x

./extract-files.py /path/to/dump
./setup-makefiles.py
```

Extracted files are generated under:

`vendor/samsung/a32x`

The tree uses VNDK 31 and includes compatibility fixups for Samsung libraries, audio effects and other vendor dependencies.

## Building

You'll need a LineageOS 22.2 source tree with the following dependencies:

- `tools/extract-utils`
- `prebuilts/vndk/v31`
- `device/lineage/sepolicy`
- `device/mediatek/sepolicy_vndr`
- The A32 5G kernel source.
- Clang r383902.
- Required legacy ARM GCC/binutils tools.

Once everything is synced and proprietary files have been extracted:

```bash
source build/envsetup.sh

lunch lineage_a32x-ap4a-userdebug

mka bacon
```

Other available build targets:

```bash
lineage_a32x-ap4a-eng
lineage_a32x-ap4a-user
```

## AVB and bootloader

The device uses SHA256_RSA4096 for Android Verified Boot.

The custom configuration uses `A32X_AVB_KEY`, which defaults to the public AOSP test key. Replace this with your own signing keys before creating a release build.

An unlocked bootloader is required.

The stock firmware does not contain a `vbmeta_vendor.img`, despite the PIT reserving a partition for it. The vendor partition is covered by `vbmeta_system`.

## Validation

The following checks have been completed offline:

- Stock firmware and PIT analysis.
- Boot, recovery and DTBO image inspection.
- Proprietary file extraction.
- 1,266 generated Soong modules checked.
- 1,877 ELF files scanned.
- Kernel module staging.
- Init services and ueventd configuration.
- Fstab and mount configuration.
- VINTF manifest checks.
- SELinux policy compilation.
- Android resource compilation.

The validation script can be run from the device tree:

```bash
python3 tools/validate.py
```

For additional checks, the script accepts stock firmware, image, policy, VNDK and host tool paths. See the script for available arguments.

These results only cover offline validation. They do not guarantee that the ROM will build or boot successfully.

## Known issues and remaining work

The following still need to be tested or completed:

- **Full ROM build:** Soong, Kati and image generation have not been tested together.
- **Boot:** Recovery, fastbootd and normal system boot need testing.
- **SELinux:** Confirm the device runs correctly with enforcing mode enabled.
- **Kernel:** Verify module CRCs and compatibility with Android 15.
- **Display:** Test brightness, touchscreen and panel behaviour.
- **Power:** Verify charging, battery reporting, suspend and thermal throttling.
- **Connectivity:** Test Wi-Fi, Bluetooth, GNSS, FM and USB.
- **Audio:** Verify mixer routes, speakers, microphones and calls.
- **Camera:** Camera provider and proprietary plugins need runtime testing.
- **Biometrics:** Fingerprint and face authentication need testing.
- **NFC:** Verify HAL and secure-element support.

### IMS and telephony

IMS is currently unresolved.

The stock Samsung `imsservice.apk` depends on Samsung framework components and cannot be assumed to work on AOSP.

A compatible IMS service and carrier configuration will be needed before enabling VoLTE or VoWiFi.

Both SIM slots, mobile data, SMS, voice calls and emergency calling must be tested.

## Current status

This device tree is a work in progress. Firmware analysis, extraction and several offline validation steps have been completed, but there is currently no confirmed successful ROM build or hardware boot.

**Do not consider this a daily-driver or release-ready build until the remaining checks have been completed.**
