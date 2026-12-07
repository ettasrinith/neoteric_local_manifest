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
- **Thermal (`vendor/qcom/opensource/thermal-hal`):** Uses `ettasrinith/android_hardware_qcom_thermal` (`cnb`), mapping SoC ID `614` (`peridot` / `cliffs7`) and `632` to `cliffs_common` (8 CPU, 4 GPU, 4 NPU zones) without `cliffs_specific` (`sys-therm-4` is absent in peridot DTS).
- **Power (`vendor/qcom/opensource/power`):** Uses `ettasrinith/android_vendor_qcom-opensource_power` (`cnb`) with Binder ADPF / Laminar controller owning transient CPU `uclamp.min` and GPU floor leases.
