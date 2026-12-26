# SM-A326B policy sources

`BoardConfig.mk` imports LineageOS `device/mediatek/sepolicy_vndr/SEPolicy.mk`
first. The platform handles standard HALs and `/efs`; MTK supplies WMT, NVRAM,
modem, power, camera, graphics and connectivity types. The device policy covers
Samsung-specific entry points, TEEgris, biometrics, NFC, input and radio setup.
`../public` exports the TEE client attribute; `../private` protects it against
app ptrace. No domain is declared permissive.

Compare against `vendor/etc/selinux/vendor_{file,property,hwservice,service}_contexts`
and `vendor_sepolicy.cil` from A326BXXSECYB5. For example, stock grants the
fingerprint HAL access to `fp_sensor_device`, `tz_user_device` and `sec_efs_file`;
the device rules use MTK `fingerprint_device`, the local TEE device type and a
narrower `/efs/biometrics` subtree. The stock input HAL uses `tspio_device`.
Check actual paths and labels with `ls -Z`, inspect AVCs and correct labels
before adding access. Verify `init` domain transitions with `ps -AZ`.

Do not ship stock API 31 CIL, ODM precompiled policy or hashes. Android generates
policy and compatibility mappings. A monolithic offline check is insufficient
for split-policy, Treble, recovery and runtime validation; run `m sepolicy_tests treble_sepolicy_tests` and boot enforcing.
