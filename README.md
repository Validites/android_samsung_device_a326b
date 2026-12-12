# Samsung Galaxy A32 5G (SM-A326B / a32x)

LineageOS 22.2 (Android 15) device tree for the Samsung Galaxy A32 5G, based on
the stock A326BXXSECYB5 firmware (system Android 13 / API 33, vendor Android 12
/ API 31, first API level 30) and the MT6853 platform.

**Status:** the tree has been audited and validated offline against the stock
firmware. It has **not** been built with `mka bacon` and has **not** been booted
on a device. See [Remaining blockers](#remaining-blockers) and
[On-device test items](#on-device-test-items).

## Verified stock facts

### Partitions

Parsed from `A32X_EUR_OPEN.pit` (4096-byte PIT blocks, 59 entries):

| Partition | Bytes | PIT blocks |
| --- | ---: | ---: |
| `boot` | 33,554,432 | 8,192 |
| `recovery` | 41,943,040 | 10,240 |
| `dtbo` | 8,388,608 | 2,048 |
| `super` | 7,864,320,000 | 1,920,000 |
| `cache` | 209,715,200 | 51,200 |
| `metadata` | 33,554,432 | 8,192 |
| `vbmeta` | 65,536 | 16 |
| `vbmeta_system` | 65,536 | 16 |
| `vbmeta_vendor` | 65,536 | 16 |
| `userdata` | dynamic | dynamic |

The `main` super group is 7,860,125,696 bytes and contains `system`, `vendor`,
`product` and `odm` (7,288,872,960 bytes of stock logical images, 571,252,736
bytes unused). The 4 MiB difference between the physical `super` partition and
the group limit is the super metadata/alignment area. These values are in
`partition-sizes.mk`.

### Boot image and device trees

`boot.img` is a 32 MiB Android v2 boot image with 2048-byte pages, a gzip
kernel, and the command line:

```
bootopt=64S3,32N2,64N2 loop.max_part=7
```

Header values (also in `boot-offsets.mk`):

- base `0x40000000`
- kernel offset `0x00080000`
- ramdisk offset `0x07c80000`
- tags/DTB offset `0x0bc80000`

The DTB section in stock `boot.img` starts at `0x0130b800` and is 152,298 bytes.
`prebuilt/mt6853.dtb` is byte-identical to that section. `prebuilt/dtbo.img`
is byte-identical to the AP `dtbo.img` trimmed at its declared `total_size` of
581,984 bytes; the 4,208-byte Samsung `cert1` trailer is intentionally removed
so the build can add a new AVB footer. The DTBO table has six entries (revisions
00, 01, 02, 03, 05 and 08) and also matches the `recovery_dtbo` section of stock
`recovery.img`.

The stock `fstab.mt6853` from both the boot ramdisk and the vendor image matches
`fstab.mt6853` in this tree modulo whitespace.

### Kernel and modules

The kernel is built from `kernel/samsung/a32x`
([revx0012/android_kernel_samsung_a32_5g](https://github.com/revx0012/android_kernel_samsung_a32_5g),
branch `ksu1`), Linux 4.14.186 with `a32x_defconfig` and
`CONFIG_MODVERSIONS=y`.

The stock vendor partition provides nine modules
(`bt_drv_connac1x`, `connfem`, `fmradio_drv_mt6631_6635`, `fpsgo`, `gps_drv`,
`met`, `wlan_drv_gen4m`, `wmt_chrdev_wifi`, `wmt_drv`) plus
`modules.alias`/`dep`/`load`/`softdep`. All nine report:

```
vermagic=4.14.186-27095505 SMP preempt mod_unload modversions aarch64
```

The modules are shipped as prebuilts and must stay vermagic-compatible with the
source-built kernel. `LOCALVERSION=` is passed to the kernel build so the build
environment does not append another suffix. Android clang r383902 is required by
this kernel and must be added through the local manifest.

### AVB layout

The stock vbmeta images were parsed directly (AVB integers are big-endian):

- `vbmeta.img` (8,128 bytes, `SHA256_RSA4096`) has chain descriptors for
  `recovery`, `prism` and `optics`; hash descriptors for `boot`, `bootloader`,
  `lk` and `tee1`; hashtree descriptors for `odm`, `product`, `system` and
  `vendor`; and `com.android.build.{boot,system,vendor}.*` properties.
- `vbmeta_system.img` (3,392 bytes, `SHA256_RSA4096`) has the same four
  hashtree descriptors for `odm`, `product`, `system` and `vendor`.
- There is **no** `vbmeta_vendor.img` in the AP, BL, CP or CSC package, although
  the PIT reserves the partition. `vendor` is covered by `vbmeta_system`, so
  `BOARD_AVB_VBMETA_VENDOR` is not used.

This tree signs with the AOSP test RSA-2048 key
(`external/avb/test/data/testkey_rsa2048.pem`) and sets top-level vbmeta flags
to 3 (verification and hashtree disabled). The bootloader must be unlocked. A
production build should replace the test key and re-enable verification.
`BOARD_AVB_VBMETA_SYSTEM` covers `system product vendor odm`, matching the stock
descriptor set.

## Vendor blobs

`proprietary-files.txt` lists 2,666 paths. Every listed path was checked against
the extracted stock vendor filesystem; all exist and are regular files. Paths
that stock ships as symlinks are intentionally omitted, and the important ones
are recreated with `SYMLINK=` arguments.

### Deliberately not copied from stock

- AOSP-built tools and shell utilities (`toybox`, `toolbox`, `sh`, `awk`,
  `dumpsys`, `vndservicemanager`, `boringssl_self_test*`, etc.).
- Generated property/config files: `build.prop`, `ro.prop`, `rw.prop`,
  `fs_config_*`, `passwd`, `group`, `NOTICE.xml.gz`,
  `vendor_dlkm/etc/build.prop`, `odm_dlkm/etc/build.prop`.
- Stock VINTF files (`vendor/etc/vintf/manifest.xml`,
  `vendor/etc/vintf/compatibility_matrix.xml`). The device tree supplies the
  merged manifest and compatibility matrix instead.
- Stock SELinux CIL and contexts (`vendor/etc/selinux/*`). See
  `sepolicy/vendor/README.md`.
- Empty Samsung vendor APEX stubs (`com.samsung.android.*.apex`); each contains
  only `apex_manifest.pb` (the authfw stub also has an empty `etc/ta`
  directory).
- The stock vendor RROs under `vendor/overlay/` and `vendor/app/`
  (`FrameworkResOverlay`, `TetheringOverlay`, `SoftapOverlay`,
  `MtkSettingsResOverlay`, etc.). They were built against API 31 resources and
  their behaviour on Android 15 is unverified, so the LineageOS defaults are
  used instead. Tethering and softap configuration are on-device test items.
- `vendor/etc/dpolicy`, which no shipped vendor binary references, and
  `vendor/etc/fstab.emmc`, which is not the fstab used by this device.
- `recovery-from-boot.p` and `install-recovery.sh`; the build generates its own
  recovery flasher.

One stock configuration file is kept because it affects the stock vendor
blobs: `vendor/etc/cgroups.json` (the optional `schedtune` controller used by
the MTK power/perf path). Stock `vendor/etc/linker.config.pb` is not copied:
the build always generates `vendor/etc/linker.config.pb` from
`PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS`, and the stock file only lists Samsung
camera uniplugin libraries that live outside the vendor partition and are not
shipped here. Copying it would collide with the generated file.

### AOSP vendor libraries added by the tree

Android 15 no longer ships a VNDK, so the prebuilt Android 12 vendor blobs
cannot resolve the platform's private AOSP libraries on their own. `device.mk`
therefore installs `.vendor` variants of the AOSP libraries the stock vendor
ELFs link against (`libutils`, `libui`, `libcodec2`, `libstagefright_foundation`,
the HIDL interface libraries, and so on). The list was derived from the
`DT_NEEDED` entries of all 2,117 stock vendor ELFs.

The scan found three sonames that were neither in the stock vendor nor covered
by an `extract-files.py` fixup; they are part of that list:

- `android.hardware.audio.common@2.0.vendor`
- `android.hardware.media.omx@1.0.vendor`
- `libmedia_omx.vendor`

The sonames that remain unaccounted for after this list are all LLNDK
libraries provided by the platform at runtime (`libc`, `libEGL`, `libmediandk`,
`libandroid_net`, `libbinder_ndk`, `libselinux`, `liblog`, `libsync`, ...).
LLNDK libraries are not installed by this tree; they are loaded from the
platform image through the vendor linker namespace.

`extract-files.py` rewrites every AOSP `*_platform.so` dependency that is not
itself shipped in the stock vendor image to its `.vendor` equivalent (face,
HDCP, light, power, vibrator, keystore2, etc.); the Samsung `*_platform.so`
libraries that stock does ship (biometrics face, `libneuron_platform`,
`arm.graphics`, snap/hyper, …) are kept as-is. It also maps the stock
`libuuid.so` dependency of `tzdaemon`/`tzts_daemon` to `libuuid_vendor`: the
two `libuuid.so` lines in `proprietary-files.txt` carry
`;MODULE_SUFFIX=_vendor`, so the generated prebuilt module is named
`libuuid_vendor` with stem `libuuid` (installed file unchanged). A module
literally named `libuuid` would collide with the AOSP Rust `libuuid` crate,
and Android 15's e2fsprogs module `libext2_uuid` has SONAME
`libext2_uuid.so`, so it cannot satisfy the stock `libuuid.so` DT_NEEDED. The
generated vendor makefiles come from `extract-files.py`; there is no
hand-written `Device.mk` or `extract-files.sh` in this tree.

### Properties

`vendor.prop` and `system.prop` contain 224 and 1 properties respectively, taken
from the stock `vendor/build.prop` and system build prop. The stock vendor
`build.prop` has 547 properties; the omitted ones are build-generated identity
properties (`ro.vendor.build.*`, `ro.product.*`), debug/log-tag properties, and
properties for Samsung services that LineageOS does not ship (Samsung Pay,
duraspeed, `ro.slmk.*`, etc.). `ro.telephony.default_network` only appears in
the stock vendor `build.prop` as a key rejected by `post_process_props.py`, so
it is not restored anywhere; the platform default is used. Device identity is
set in `lineage_a32x.mk` using the stock Android 13 system fingerprint:

```
samsung/a32xxx/a32x:13/TP1A.220624.014/A326BXXSECYB5:user/release-keys
```

### Vendor API level

The device launched with Android 11, so `PRODUCT_SHIPPING_API_LEVEL := 30`
matches stock `ro.product.first_api_level=30`. MT6853 is not vendor-freeze
qualified, so `BOARD_SHIPPING_API_LEVEL` (`ro.board.first_api_level`) is not
set and `PRODUCT_SHIPPING_VENDOR_API_LEVEL` is intentionally left unset. With
that wiring init computes `ro.vendor.api_level=30` from
`ro.product.first_api_level`, which is the value AOSP documents for a chipset
without a vendor freeze. The LineageOS 22.2 release config (`ap4a`) sets
`BOARD_API_LEVEL=202404` and the build emits `ro.board.api_level?=202404`;
that value is only used to clamp the freeze calculation when
`ro.board.first_api_level` exists, so it is inert here.

The stock vendor partition was built at API 31
(`ro.vendor.build.version.sdk=31`, `ro.vndk.version=31`). `ro.vndk.version` is
not copied into `vendor.prop`: VNDK was removed in Android 15, the property is
no longer part of the vendor interface, and no `vendor_overlay` entry exists in
the stock fstab that would consume it. Setting
`PRODUCT_SHIPPING_VENDOR_API_LEVEL := 31` would only raise
`ro.vendor.api_level` cosmetically; both 30 and 31 are below the Android 15
thresholds (`202404`), so the extra claim is not made.

### VINTF

`vintf/manifest.xml` is the stock merged device manifest with the deprecated
`<sepolicy>` element removed. It declares the HIDL and AIDL HALs that the stock
vendor services register.

`vintf/compatibility_matrix.xml` describes the framework HALs the stock vendor
blobs depend on:

- `android.hidl.allocator@1.0` is required: stock vendor ELFs link against
  `android.hidl.allocator@1.0.so`, and Android 15 still ships the framework
  service from `system_ext` (`base_system_ext.mk`), so it must not be added to
  the device `PRODUCT_PACKAGES`.
- `android.hidl.manager`, `android.hidl.memory` and `android.hidl.token` are
  required framework HALs.
- `android.frameworks.sensorservice` and `android.system.wifi.keystore` are
  optional: no shipped vendor blob requires them.
- `android.frameworks.schedulerservice` is not required; no shipped vendor blob
  uses it.
- `vendor-ndk`/`system-sdk` 31 are not declared because VNDK was removed in
  Android 15.

These choices need to be confirmed by `checkvintf` during a real build/boot.

## Building

This tree is not standalone. It must live at `device/samsung/a32x` inside a
LineageOS 22.2 source checkout.

1. Check out the kernel into `kernel/samsung/a32x` at branch `ksu1` and make
   Android clang r383902 available (local manifest or a prebuilt toolchain
   entry).
2. Run the extractor. It supports adb or a disk source (an extracted vendor
   directory or a `vendor.img`):

   ```bash
   cd device/samsung/a32x
   ./extract-files.py /path/to/vendor_dump
   ```

   This creates `vendor/samsung/a32x` with the blobs, `Android.bp`,
   `a32x-vendor.mk` and `BoardConfigVendor.mk`. The extractor uses the
   `extract_utils` package from the LineageOS checkout; it does not run from a
   bare copy of this tree.

3. Build:

   ```bash
   source build/envsetup.sh
   lunch lineage_a32x-ap4a-userdebug
   mka bacon
   ```

The lunch targets are `lineage_a32x-ap4a-{userdebug,user,eng}`.

`temp-firmware/` is a local, ignored directory for the stock AP/BL/CP/CSC
archives; it is not part of the tree.

## Offline validation performed

- Parsed the full PIT and confirmed every partition size used by the tree.
- Decoded the stock boot header and confirmed the prebuilt DTB and trimmed DTBO
  are byte-identical to the corresponding stock sections.
- Compared `fstab.mt6853` with the stock boot-ramdisk and vendor copies.
- Parsed the super metadata group layout and logical partition extents.
- Checked all 2,666 `proprietary-files.txt` paths against the stock vendor
  filesystem.
- Scanned 2,117 vendor ELFs for `DT_NEEDED` and verified the `_platform` fixups
  and added AOSP vendor libraries.
- Scanned vendor init files: 143 `service` entries and one `exec` entry were
  found; the only missing binaries are factory/meta-mode tools that are not part
  of a normal vendor image (`snap_utility_32`, `atcid`, `spm_loader`,
  `permission_check`).
- Inspected all four stock vendor APEXes; they are empty stubs.
- Parsed both stock vbmeta images and recorded the descriptor/chain layout.
- Audited the stock vendor properties and the VINTF manifest/matrix.

## Remaining blockers

1. **The ROM has not been built.** `mka bacon` has never run. Module-name or
   kernel-toolchain errors are still possible.
2. **SELinux is not solved.** There are no device `.te` rules and the stock CIL
   is not shipped. The first enforcing boot will almost certainly produce
   denials for Samsung/MediaTek services. See `sepolicy/vendor/README.md`.
3. **Stock vendor policy is API 31.** Android 15 cannot be told to compile the
   vendor policy for 31 via `BOARD_SEPOLICY_VERS`; compatibility is handled by
   platform mappings. Label coverage has not been validated on a device.
4. **The AVB key is the AOSP test key** and verification is disabled. This is
   fine for an unlocked development device but not for a production build. The
   stock fstab also names `/avb/{q,r,s}-gsi.avbpubkey` for `/system`; those keys
   are not present in the stock ramdisk and are not shipped here. With an
   unlocked bootloader (`verifiedbootstate=orange`) fs_mgr only warns, but a
   locked bootloader would fail to mount `/system` until the keys are shipped
   or the fstab entry is adjusted.
5. **VINTF choices are unverified.** The reduced compatibility matrix and the
   manifest inherited from stock need `checkvintf`/boot confirmation.

## On-device test items

After a successful `mka bacon`:

- Flash `boot`, `dtbo`, `recovery`, `vbmeta`, `vbmeta_system` and the super
  images with Odin/heimdall on an unlocked bootloader; format data if coming
  from stock encryption.
- Confirm first-stage mount of `system`, `vendor`, `product` and `odm` and that
  the dynamic partitions map correctly.
- Check the kernel log for the expected `4.14.186-27095505` release and module
  load ordering.
- Collect `dmesg`/`logcat` SELinux denials and iterate on device policy while
  staying enforcing.
- Test display/touch, Wi-Fi, Bluetooth, GNSS, FM radio, NFC, audio
  (speaker/headset/mic), camera photo/video, RIL (SIM, calls, SMS, data,
  VoLTE), fingerprint, face unlock, vibrator, sensors, USB/ADB/MTP, charging,
  suspend/resume, hardware video decode/encode and Widevine.
- Check hotspot, USB tethering and Wi-Fi softap configuration, since the stock
  vendor RROs that carry the MTK/Google tethering and softap values are not
  shipped.
- Test recovery, `fastbootd`, factory reset and any OTA/update path.
- Pay particular attention to NFC: the stock vendor provides a HIDL 1.2 NFC
  service, while recent Android releases expect the AIDL NFC HAL, so the stock
  service may not be usable without a shim. Camera may also be affected by
  Samsung uniplugin libraries that live outside the vendor partition.
