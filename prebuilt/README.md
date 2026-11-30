The device tree DTBs here were recovered from the supplied A326BXXSECYB5 firmware:

- `mt6853.dtb` is the complete single-entry Mediatek DT table from the stock `boot.img` DTB section (152298 bytes).
- `dtbo.img` is the six-entry Samsung A32x EUR Open overlay table from the AP package (revisions 00, 01, 02, 03, 05, and 08). The table ends at its declared `total_size`; the vendor certificate trailer was removed so the Android build can add a new AVB footer.

These prebuilts match the supplied stock firmware and the referenced 4.14.186 kernel source. Rebuild them together with any changed kernel device-tree sources.
