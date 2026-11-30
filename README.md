# Peridot local manifest (Neoteric-OS, POCO F6 / Redmi Turbo 3)

This repo is cloned into `.repo/local_manifests`. It is the **single source of
truth** for every fix on top of Neoteric `cnb`. Every project in `peridot.xml`
is pinned to an exact commit, so a fork branch head moving can never silently
change what a fresh tree builds. All fixes live in `ettasrinith` forks.

## Layout
- `peridot.xml` — pinned projects, grouped into commented sections.
- `BOOTSTRAP.md` — exact init/sync/repair/build commands for a new server.
- `post-sync-repair.sh` — repairs prebuilt projects that a loaded server can
  leave with an empty index (missing `soong/clangprebuilts.go`), which breaks
  Soong bootstrap. Run after every fresh sync.

## Fresh tree / build
```bash
mkdir -p ~/neoteric && cd ~/neoteric
repo init -u https://github.com/Neoteric-OS/android_manifest -b cnb --depth=1
git clone https://github.com/ettasrinith/neoteric_local_manifest -b cnb .repo/local_manifests
repo sync -c -j16 --force-sync --no-clone-bundle --no-tags
bash .repo/local_manifests/post-sync-repair.sh
source build/envsetup.sh && lunch peridot-user && m otapackage -j16
```

---

## Audio — HYBRID stack (do NOT "simplify" this)

`hardware/qcom-caf/sm8650/audio` is pinned to fork commit `077b404b`
(`ettasrinith/android_hardware_qcom_audio`). Only branch `cnb-8650` exists in
that fork; all other branches were deliberately deleted.

### Built from CAF source (nested projects pinned in this manifest)
| Module | Source path | Notes |
|---|---|---|
| `libagmclient` (+ `libagmclient_headers`) | `agm/ipc/HwBinders/agm_ipc_client` | AGM client wrapper used by the Xiaomi primary HAL |
| `libsndcardparser` | `agm/snd_parser` | Sound-card XML parser |
| `libagm_pcm_plugin` | `agm/plugins/tinyalsa` | PCM plugin |
| `libagm_mixer_plugin` | `agm/plugins/tinyalsa` | Mixer plugin |
| `libagm_compress_plugin` | `agm/plugins/tinyalsa` | Compress/offload plugin |
| `libagm_headers`, `libarosal_headers` | header-only shims | `libarosal_headers` is a shim because the separate CAF `libarosal` repo is not in the manifest |

Source projects:
- `hardware/qcom-caf/sm8650/audio/agm` → `ettasrinith/android_vendor_qcom_opensource_agm` @ `6e8ce117`
- `hardware/qcom-caf/sm8650/audio/primary-hal` → `ettasrinith/android_vendor_qcom_opensource_arpal-lx` @ `cbb02c22`

### Kept as Xiaomi prebuilt blobs from the device vendor tree
From `vendor/xiaomi/peridot/proprietary/vendor/lib64` (do not build these from source):
- `hw/audio.primary.pineapple.so` — **the primary HAL stays Xiaomi prebuilt**
- Core AGM/PAL: `libagm.so`, `libagmmixer.so`, `libpalclient.so`, `libar-pal.so`
- HIDL + impl: `vendor.qti.hardware.AGMIPC@1.0.so`, `vendor.qti.hardware.AGMIPC@1.0-impl.so`, `vendor.qti.hardware.pal@1.0.so`, `vendor.qti.hardware.pal@1.0-impl.so`
- BT audio impls, `libqc2audio_*` codec2 stack, `libkaraokepal.so`, `libbtaudio_*`, etc.

### Why it has to be this way
- Full source AGM stack (the first attempt, `71c28cf1`) crashed audio.
- All-prebuilt stack lacked the source `libagmclient`/parser/plugins the Xiaomi
  primary HAL expects (null deref).
- The hybrid = Xiaomi primary HAL + Xiaomi core AGM/PAL blobs + **source** AGM
  client, snd parser and the three tinyalsa plugins. This is the only
  combination with no audio crashes in logs.

History of the audio fix: `71c28cf1` (whole AGM tree) → `46fd188c`
(client + parser only) → `077b404b` (+ plugins). Current final = `077b404b`.

Note: the nested `agm/` and `primary-hal/` directories show up as `??` inside
the parent audio repo. That is expected — they are separate repo projects.
**Never commit them into the parent audio fork.**

---

## Display — Xiaomi prebuilt HALs win

`hardware/qcom-caf/sm8650/display` is pinned to fork commit `265eeae2`
"display: Prefer Xiaomi prebuilt HAL over colliding source modules".

The fork **renames colliding source modules with a `_src_disabled` suffix** so
they cannot override the Xiaomi blobs:
`vendor.qti.hardware.display.composer-service`, `libgpu_tonemapper`,
`libgrallocutils`, `libgralloccore`, `libgralloc.qti`, `libdisplaydebug`,
`libdrmutils`, `libhistogram`, `libqdMetaData`, `libqdutils`, `libfilefinder`,
`libsdedrm`, `libsdmcore`, `libsdmdal`, `libsdmutils`, `libdisplayconfig.qti`.

Still built from source (non-colliding): `vendor.qti.hardware.display.demura-service`,
`vendor.qti.hardware.display.allocator-service`, the display AIDL VNDK vendor
libs (`composer3`, `config` V1–V11, `demura`, `postproc`) and config helpers.

Xiaomi prebuilt display blobs retained from `vendor/xiaomi/peridot`:
composer HAL + `libpdmapper.so`, `libdisplayconfig.qti.so`,
`libgpu_tonemapper.so`, `libdisplaydebug.so`, displayfeature/wifidisplay/color
HALs and the panel-specific `DPU*.xml` / `displayconfig.xml` files.

Why: the Xiaomi blobs are tuned for this panel; the source composer broke
display. Do **not** remove the `_src_disabled` suffixes.

---

## Other pinned fixes (what each pin is for)
- `device/xiaomi/peridot` @ `9a6f5a5` — doze sensor type strings
  `org.lineageos.sensor.*`, blur props, audio/display config copies, and
  AOSPA-style sepolicy letting the power HAL write the KGSL devfreq floor
  used by Laminar (`vendor_sysfs_devfreq`).
- `device/xiaomi/peridot-prebuilt` @ `dba7361e` — device prebuilt blobs.
- `vendor/xiaomi/peridot` @ `3eaa264a` — **current Xiaomi vendor tree**; keep it.
  TheMuppets blobs are checked only, never used.
- `hardware/xiaomi` @ `614a98d9` — doze sensors: double-tap, single-tap and
  UDFPS are compiled in via the `SENSORS_XIAOMI` soong config flags declared in
  `BoardConfig.mk`, matching the AOSPA/ShadeDark pattern. The subhal module is
  named `sensors.xiaomi` so it installs as `sensors.xiaomi.so`, matching
  `hals.conf` and `device.mk`. Runtime props still act as the off switch
  (default `true`).
- `vendor/qcom/opensource/power` @ `1a890637` — AOSPA-style Laminar ADPF
  controller (dynamic uclamp + GPU floor with lease) ported from
  `aospa-shadedark`; `Power.cpp` always advertises mode 6 and calls both the
  perf hint `0x10A5` and `LaminarController::setExpensiveRendering()`. The
  matching KGSL devfreq sepolicy lives in the `device/xiaomi/peridot` pin.
- `vendor/qcom/opensource/thermal-hal` @ `2766c367` — add SoC id `614` →
  `pineapple_common` mapping. Fixes the fake "test sensor" SEVERE at 30 °C that
  suppressed perf. The upstream dummy sensor is left untouched, matching CLO.
- `frameworks/native` @ `b3a3c601` and `packages/apps/Settings` @ `460ed059` —
  ADPF rendering-hint / blur plumbing.
- `build/soong` @ `39fd3319` — build fixes.
- `device/qcom/common` @ `26c482d1` — CAF linkfile guards + perf configs.
  Expensive rendering hint `0x10A5` is declared for **both** `pineapple` and
  `cliffs` with `Timeout="0"` (held for the whole blur) and a GPU 680 MHz +
  CPU-floor boost (BIG 1824 / LITTLE 1478 / PRIME 1651 MHz).
- Kernel stays **full source** at `kernel/xiaomi/sm8635` @ `c7dc302d`, with
  `sm8635-modules` / `sm8635-devicetrees` from LineageOS. No prebuilt kernel and
  no prebuilt `.ko` used as the kernel.

## Verification cheatsheet (after flashing)
```
dumpsys window | grep mBlurEnabled                  -> true
logcat -d | grep "setMode: 6"                       -> to: 1 / to: 0
dumpsys thermalservice                              -> real sensors, status 0, no "test sensor"
dumpsys sensorservice | grep -i "Double Tap"        -> org.lineageos.sensor.double_tap
settings get secure double_tap_to_wake              -> 1
```
Some vendor props (`vendor.perf.expensive_rendering`,
`ro.vendor.sensors.xiaomi.*`) are unreadable from `adb shell` because of
SELinux. An empty `getprop` is **not** proof the prop is absent.

---

## Signing / safety
- Release keys live **only** locally in `~/neoteric/certs`. The private keys
  repo returns 403, so they cannot be restored from GitHub right now. Do not
  regenerate them — that changes the `release-keys` identity.
- AVB stays on AOSP testkey for flashing compatibility. SELinux stays
  **enforcing**; never use a temporary permissive build.
- Never flash from this workflow — the user flashes manually.

## Local-only (intentionally NOT in git)
- Font: `vendor/themes/fonts/prebuilt/Aclonica.ttf` was replaced in-place with
  `MiSansLatin-Normal.ttf`. Same filename, so no XML/overlay/fork is needed and
  the picker label stays "Aclonica". Per the owner's decision this is **not**
  committed, forked or pinned — a `repo sync` will revert it. Re-copy the file
  from `~/Downloads/fonts/MiSansLatin-Normal.ttf` if it disappears.
- Device-side Chrome download workaround (not part of the ROM):
  `dumpsys deviceidle whitelist +com.android.chrome`,
  `settings put global wifi_sleep_policy 1`,
  `settings put global mobile_data_always_on 1`.
- Rotate the GitHub token after heavy API use.

**Release safety:** the two DEBUG boot-logging commits (01f7fb2, 9f284c1)
were removed from the tree. No permissive SELinux, no root adbd, no
`/metadata` log streaming in the shipping build.
