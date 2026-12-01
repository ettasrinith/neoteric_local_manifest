# Neoteric-OS Local Manifest — Xiaomi POCO F6 / Redmi Turbo 3 (`peridot`)

## Layout
- `peridot.xml` — Device, vendor, kernel, and HAL repositories.
- `overrides.xml` — ROM and QCOM common overrides (`frameworks/native`, `packages/apps/Settings`, `device/qcom/common`).

## Sync & Build

```bash
mkdir -p ~/neoteric && cd ~/neoteric
repo init -u https://github.com/Neoteric-OS/android_manifest -b cnb --git-lfs
git clone https://github.com/ettasrinith/neoteric_local_manifest -b cnb .repo/local_manifests
repo sync -c --no-tags -j4
source build/envsetup.sh
lunch peridot-user
m otapackage
```

## Notes
- **Audio (`sm8650/audio`):** Hybrid stack — `libagmclient`, `libsndcardparser`, and tinyalsa plugins build from CAF source while `audio.primary.pineapple.so` and core AGM/PAL libraries remain Xiaomi prebuilts.
- **Display (`sm8650/display`):** Colliding source modules are suffixed with `_src_disabled` so Xiaomi prebuilt composer/display blobs are selected.
- **Thermal (`vendor/qcom/opensource/thermal-hal`):** Uses `LineageOS/android_hardware_qcom_thermal` (`lineage-24.0`), which includes native `cliffs` / SoC ID `614` (`cliffs7`) sensor maps.
- **Power (`vendor/qcom/opensource/power`):** Uses `ettasrinith/android_vendor_qcom-opensource_power` (`cnb`) with AOSPA Laminar ADPF and `cliffs` `0x10A5` GPU hint.
