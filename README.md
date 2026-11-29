# Peridot local manifest (Neoteric-OS, POCO F6 / Redmi Turbo 3)

This repo is cloned into `.repo/local_manifests`. It is the single source of
truth for every fix on top of Neoteric `cnb`.

## Layout
- `peridot.xml` — projects grouped into commented sections. Every project is
  pinned to an exact commit, so a fork's branch head moving can never change
  what a fresh tree builds.
- `post-sync-repair.sh` — repairs prebuilt projects that a loaded server can
  leave with an empty index (missing `soong/clangprebuilts.go` etc.).
- `BOOTSTRAP.md` — exact init/sync/repair/build commands for a new server.

## Fresh tree
```bash
mkdir -p ~/neoteric && cd ~/neoteric
repo init -u https://github.com/Neoteric-OS/android_manifest -b cnb --depth=1
git clone https://github.com/ettasrinith/neoteric_local_manifest -b cnb .repo/local_manifests
repo sync -c -j16 --force-sync --no-clone-bundle --no-tags
bash .repo/local_manifests/post-sync-repair.sh
source build/envsetup.sh && lunch peridot-user && m otapackage -j16
```

## Signing keys
Keys are NOT here. Restore from the private `ettasrinith/peridot-signing-keys`
repo into `certs/` before a `release-keys` build. AVB stays on AOSP testkey.

Never flash from this workflow; the user flashes manually.
