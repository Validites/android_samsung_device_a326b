# SELinux policy status

The stock vendor image is Android 12 / API 31 (`SEPF_SM-A326B_12_0001`). The
tree targets LineageOS 22.2 / Android 15, whose platform policy is newer than
the vendor policy that shipped on the device.

## What is in this tree

- `sepolicy/vendor/file_contexts` is intentionally almost empty. It only
  reserves the directory for device-specific labels.
- There are no device `.te` files yet. No allow rules are added without an
  enforcing-boot AVC or a stock policy source that justifies them.

## What is deliberately not copied from stock

The stock vendor partition contains `vendor/etc/selinux/vendor_sepolicy.cil`,
`vendor_file_contexts`, `vendor_property_contexts`, `vendor_service_contexts`,
`plat_pub_versioned.cil`, `plat_sepolicy_vers.txt` and related files. They are
not listed in `proprietary-files.txt` and must not be copied:

- The Android build regenerates `/vendor/etc/selinux/*` from the platform
  policy, the device policy directories, and the product policy. Shipping the
  stock files would either be overwritten or conflict with the generated ones.
- The stock CIL is compiled for API 31 and refers to platform types,
  attributes and macros from that release. It is not a drop-in replacement for
  the Android 15 vendor policy.

## What still has to be done

`BOARD_SEPOLICY_VERS` cannot be pinned to `31.0` on Android 15: the build
assigns it from `BOARD_API_LEVEL` (format `YYYYMM`) after `BoardConfig.mk` is
parsed and then marks it read-only, so a value set in the device tree is
overwritten. Compatibility with the older vendor is handled by the platform
compatibility mappings, not by this variable.

A bootable, enforcing ROM still needs:

1. A first enforcing boot (or a permissive debug boot) to collect `avc: denied`
   messages for the Samsung/MediaTek services that are actually started.
2. Device `.te` rules derived from those denials, plus `file_contexts` entries
   for the vendor executables, libraries and device nodes that do not match the
   platform defaults.
3. A decision on whether to relabel the stock vendor files with the generated
   context files at build time, or to keep the stock labels and extend the
   policy to match them.

Until then, the ROM can be built, but SELinux enforcing operation is the main
unvalidated area. Do not switch the whole device to permissive as a permanent
fix; if a temporary permissive boot is needed to collect logs, document it and
remove it before shipping.
