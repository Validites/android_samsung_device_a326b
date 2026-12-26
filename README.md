# Samsung Galaxy A32 5G (SM-A326B / a32x)

LineageOS 22.2 (Android 15) device tree for the Samsung Galaxy A32 5G, based on
the stock A326BXXSECYB5 firmware (system Android 13 / API 33, vendor Android 12
/ API 31, first API level 30) and the MT6853 platform.

**Status: bring-up, not release-ready.** Extraction, offline ABI, init, policy,
VINTF and image-layout checks passed within the scope below. No `mka bacon`,
flash or hardware boot has been performed. See [Release blockers](#release-blockers).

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

Boot and dedicated recovery header values (`BoardConfig.mk`, `boot-offsets.mk`):

- board field `SRPTF26A014` (distinct from the Android product board `a32x`)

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

`rootdir/fstab.mt6853` is adapted from the boot and vendor fstabs. It keeps the
four first-stage ext4 logical mounts, ext4 metadata/cache and late F2FS data
mount with v2 inline FBE, metadata key directory, quota, checkpoint and fsverity.
It removes empty flags, Samsung-only prism/optics and unused raw firmware entries,
and the stock GSI key list. The custom AVB chain supplies the system key.
The modem `efs` partition mounts at `/mnt/vendor/efs`; **`sec_efs` is a different
partition** mounted at `/efs` by stock init. Both are in the new fstab. Neither
EFS, NVRAM-related mounts nor protect partitions are marked formattable.
Samsung SPU and factory upgrade hooks are not used. Android creates `/vendor`,
`/odm` and `/vendor/odm -> /odm` from the partition config. Firmware lives in
`/vendor/firmware` as on stock; no extra firmware symlink was found.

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
environment does not append another suffix. Stock IKCONFIG has an empty
`CONFIG_LOCALVERSION`, while the public defconfig bakes in `-27095505`. Both
have 4 KiB pages, `MODVERSIONS`, MT6853, 720 × 1600 LCM and four `=m` entries
(Westwood, HTCP, bridge netfilter, QCOM_SEC_DETECT). The public branch enables
KernelSU; `KERNEL_CONFIG_OVERRIDE` requests `CONFIG_KSU=n` to match stock.

`kernel-modules/Makefile` stages the nine extracted modules via Lineage's
external-module hook before its single depmod pass. `modules.load` follows
stock. The actual connectivity triggers insert connfem and WMT before dependent
drivers; FPSGO is inserted at boot. Verify symbol CRCs against the built
`Module.symvers`; vermagic alone is insufficient. The prebuilt DTBO is supplied
directly to core make. Do not enable `TARGET_NEEDS_DTBOIMAGE`: the Lineage kernel
task would treat that input as a generated output.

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

The custom build uses SHA256_RSA4096 with `A32X_AVB_KEY` (default: public AOSP
**test key**). It requests verification, chains recovery at stock rollback
location 5 and chains `vbmeta_system` at custom location 2 for the four logical
images. Stock duplicates the hashtrees at top level rather than chaining this
way. DTBO is covered by the top-level image. No Samsung keys or prism/optics
chains are reproduced. An unlocked bootloader and boot-chain testing are required.

## Product and hardware integration

- First API 30, FCM/kernel level 5, vendor patch 2025-02-01. Stock Bionic uses
  Cortex-A55 for both ABIs. The build supplies identity, Bionic and zygote
  properties. `system.prop`, `vendor.prop`, `product.prop`, `odm.prop` hold
  selected stock properties, including density 300. Stock system identity:
  `samsung/a32xxx/a32x:13/TP1A.220624.014/A326BXXSECYB5:user/release-keys`.
- `rootdir/` includes platform, modem, connectivity, USB, power, recovery and
  ueventd rules. `rootdir/services/` is scanned by init; hardware imports go
  in `etc/init/hw/`. USB uses Samsung VID/PIDs and `musb-hdrc`, with configfs
  mode 2 to isolate FunctionFS MTP/PTP from AOSP's mode 1 gadget rules.
  TEE readiness is event-driven rather than blocking init indefinitely.
- `configs/` contains audio routing/effects, codecs and camera profiles,
  thermal tables and `.tp` policy, GNSS, Wi-Fi, NFC, public libraries, seccomp,
  permissions and VINTF. The unused secondary Samsung audio policy referenced
  an absent `playback_record_audio_policy_configuration.xml`; that include was
  removed. GNSS debug-file logging and verbose supplicant logging are disabled.
- The FCM 5 manifest merges active stock HAL fragments and resolves overrides.
  Includes audio/effects 7.0, MTK and Samsung C2 1.2, OMX 1.0, Mali graphics
  with composer 2.3, camera provider 2.6, sensors 2.0, GNSS, Bluetooth 1.1,
  Wi-Fi 1.5, supplicant 1.4, hostapd 1.3, dual-slot radio 1.5, keymaster 4.0,
  gatekeeper, fingerprint 2.1, face, SLSI NFC 1.2, health 2.1, thermal, power,
  lights, vibrator and USB. AOSP supplies CAS (including fragment), OMX service,
  standard audio effects and fallback gralloc. The vendor product provides the
  stock HAL executables, implementations, radio/VoLTE libraries and firmware.
  Factory/meta, Samsung account/payment and diagnostic services are not started.
- `overlay/` and `overlay-lineage/` target framework, SystemUI, Settings,
  Telephony and LineageSDK. Stock `framework-res.apk`, product generated RRO,
  MTK FrameworkResOverlay and floating features supplied the cutout, portrait
  status bar (4.060974 mm), landscape bar (24 dp), brightness 1/128/255,
  fingerprint `0:2:15` and power-key placement. The product lux curve has 11
  thresholds; its last Samsung HBM step (306) is capped at 255. The decoded
  stock power profile reports 4860 mAh rated / 5000 mAh typical and 6+2 cores.
  UI toggles use Lineage resources rather than installing Samsung RRO APKs.
- `sepolicy/` extends Lineage MTK policy with Samsung service, device, property,
  TEE and EFS labels and domains. See [policy notes](sepolicy/vendor/README.md).

## Extraction and ABI

`proprietary-files.txt` contains 2,373 stock vendor inputs including 78 firmware
files and nine modules. Stock ODM has only generated props, passwd/group,
filesystem metadata, NOTICE, precompiled policy and hashes. No unique ODM HALs
or hardware files exist in this build. Stock contexts/CIL, generated files,
empty vendor APEX stubs, stock RROs and recovery flasher are excluded. The
extractor recreates all 17 vendor library symlinks. `MODULE_SUFFIX` isolates
prebuilt module names while preserving installed filenames.

`PRODUCT_EXTRA_VNDK_VERSIONS += 31` selects `com.android.vndk.v31` and
`ro.vndk.version=31` selects the runtime namespace. Do not set obsolete
`BOARD_VNDK_VERSION`. The extractor generates 77 non-installable Soong link
inputs in `vendor/samsung/a32x/vndk31` using relative links to both ABIs in
`prebuilts/vndk/v31/arm64`. The snapshot inputs themselves skip recursive ELF
checks; extracted HALs retain their checks. `configs/vndk31.txt` records the
actual direct dependencies. Stock `-ndk_platform` names stay intact.

Fixups correct SONAMEs, rename Samsung effects libraries to avoid AOSP output
collisions, and add missing logging, libc++, libcutils and ARM helper dependencies.
`shims/syna.S` supplies four legacy 32-bit imports for the Synaptics sensor test
library. Its `__srget` adapter uses `fgetc_unlocked`; test behavior on hardware.

## Building

Use a LineageOS 22.2 checkout, with this repository at `device/samsung/a32x`.
Sync `tools/extract-utils`, `prebuilts/vndk/v31`, `device/lineage/sepolicy`,
`device/mediatek/sepolicy_vndr`, the kernel above and clang r383902 at
`prebuilts/clang/host/linux-x86/clang-r383902`. Check availability of the
legacy ARM GCC/binutils paths required by the 4.14 build. Run from the ROM root:

```bash
(cd device/samsung/a32x && ./extract-files.py /path/to/dump)
source build/envsetup.sh
lunch lineage_a32x-ap4a-userdebug
mka bacon
```

The dump root contains `vendor/`, not just its contents. Extraction writes
`vendor/samsung/a32x` outside this tree. Run `./setup-makefiles.py`
in the device directory to regenerate rules from already fixed-up files.
Other choices: `lineage_a32x-ap4a-eng`, `lineage_a32x-ap4a-user`.

## Offline checks and references

All five AP, BL, CP, CSC and HOME_CSC archives passed embedded MD5 verification.
PIT, sparse super metadata, AP boot/recovery/DTBO, vbmeta, kernel IKCONFIG,
module vermagic, vendor files, stock properties and resource tables were inspected.
Repacking with the original kernel/ramdisks, board field `SRPTF26A014`, OS 12
and patch 2025-02 reproduced both image prefixes through the padded DTB byte for
byte. AVB footers and Samsung signatures are outside that comparison. Android's
build supplies the target OS/patch metadata, not the stock test values.

- Both Python entry points ran using Lineage 22.2 extract-utils in a scratch tree.
  All 1,266 generated main Soong modules were unique and selected. GNU make
  parsing with Android helper stubs covered all variants and 664 unique copy
  destinations, with no missing sources. The external module hook staged nine
  byte-identical `.ko` files with a simulated matching kernel release. Standalone
  depmod recovered WMT dependencies; it lacked built-in kernel metadata.
- Cross-compiled the ARM shim with Android clang. Scanned 1,877 ELFs including
  the shim: all direct `DT_NEEDED` and strong symbol names resolved against the
  same-ABI inventory and v31 snapshot. GNU readelf warned about local dynsym
  ordering in some blobs. This is not a symbol-version, namespace or `dlopen` test.
- Verified 58 init services (57 distinct executables), imports, module paths,
  ueventd syntax, fstab and executable-label coverage. Parsed 93 XML documents,
  compiled five resource sets with `aapt2`, and assembled all three VINTF XMLs.
  `checkvintf` passed with Lineage 22.2 FCMs 5–8, 202404 and 202504 and **stock**
  framework provider manifests, without kernel or APEX checks.
- Combined platform, Lineage, MTK and device policy passed offline m4/checkpolicy
  for user and userdebug, and `checkfc` for local file/property/service/hwservice
  contexts. User policy contained zero permissive domains. Userdebug inherited
  `su`, `backuptool` and `osi`; none were added by this tree.

Reproduce static checks with `python3 tools/validate.py`. The extended check
uses extracted stock `system/` (including `system_ext/`), `vendor/`, `odm/`,
raw `boot.img`/`recovery.img`, compiled policy, Android host tools and a built
32-bit shim. All switches are optional in the combinations shown by the script:

```bash
python3 tools/validate.py --dump "$DUMP" --images "$IMAGES" --host "$HOST_BIN" \
  --sources "$ANDROID_BUILD_TOP" --policy "$POLICY" \
  --matrices "$ANDROID_BUILD_TOP/hardware/interfaces/compatibility_matrices" \
  --vndk "$ANDROID_BUILD_TOP/prebuilts/vndk/v31/arm64" \
  --extracted "$ANDROID_BUILD_TOP/vendor/samsung/a32x/proprietary" \
  --shim "$ANDROID_PRODUCT_OUT/vendor/lib/liba32x_syna.so"
```

Structural references: local `mt6853-common` scratch draft in the audit sandbox
(init, extraction, policy and validation patterns), LineageOS 22.2
[MTK policy](https://github.com/LineageOS/android_device_mediatek_sepolicy_vndr/tree/lineage-22.2)
(`f749545`), Lineage common policy (`0bced8c`), build/make (`ab5acb1`),
[Lineage kernel tasks](https://github.com/LineageOS/android_vendor_lineage/blob/lineage-22.2/build/tasks/kernel.mk),
AOSP configfs init and Lineage framework resources. Some host tools and the
v31 snapshot came from a separate local Android checkout. No common tree is
required at build time.

## Release blockers

1. Run `mka bacon` and the full Soong/Kati graph. Confirm all prebuilt names,
   APEX installation/linkerconfig, framework resource linking, partition budgets,
   split SELinux/Treble tests and generated-image `checkvintf` with kernel config.
   Confirm no duplicate effect/codec or HAL installs. Check the stock kernel
   against Android 15 BPF, FBE, binder and kernel compatibility requirements.
2. Verify the built kernel release, KSU disabled, module CRCs, boot/recovery size,
   AVB descriptors, rollback locations and recovery/fastbootd on an unlocked test
   device. Replace development keys for release. Verify the bootloader supplies
   `ro.hardware=mt6853` and by-name block links; verify first-stage mounts,
   both EFS paths, encrypted data, cold boot, factory reset and non-A/B OTA.
3. Boot enforcing and inspect AVCs, init transitions, HAL registration, TEEgris
   readiness, keymaster, gatekeeper and fingerprint storage. Exercise display,
   touch, power key, brightness (including possible Samsung camera-light dependency),
   charging, suspend, thermals, sensors, audio routes, Wi-Fi/SoftAP, Bluetooth,
   GNSS, FM, USB and tethering. Check NFC HIDL support, SLSI SKU detection and
   secure-element features (`eSE` permission versus stock support property false).
4. **IMS is unresolved.** Samsung's stock `imsservice.apk` uses `android.uid.system`
   and Samsung framework libraries. Vendor radio and VoLTE components alone do
   not supply an Android 15 ImsService. Stock product VoLTE/VT/WFC framework
   toggles remain false. Validate both SIM slots, emergency calling, voice, SMS,
   data and carrier provisioning before claiming telephony support.
5. Exercise camera streams, media encode/decode, Widevine and biometrics. Samsung
   camera uniplug-ins outside vendor, face framework integration and proprietary
   service dependencies need runtime evidence. No on-device results are implied.
