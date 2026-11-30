# SELinux policy status

The stock vendor image targets SELinux policy version 31.0 (`SEPF_SM-A326B_12_0001`); `BoardConfig.mk` pins `BOARD_SEPOLICY_VERS := 31.0`. `proprietary-files.txt` preserves the stock versioned vendor CIL, platform-public mapping, and matching vendor contexts so the Android 13 system can consume the vendor policy built for API 31.

No device-specific allow rules are added here because the tree has no enforcing-boot AVC logs to justify them. Keep the ROM enforcing and add device policy only when denials identify a real missing permission or label. Preserve the stock CIL and context maps when refreshing blobs; replacing them with an empty policy would remove Samsung's hardware service domains and file labels.

Policy compatibility and file-label loading still need validation in the intended LineageOS build and on-device boot.
