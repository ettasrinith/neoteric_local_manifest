# Peridot / Neoteric bootstrap (server-death proof)

All fixes live in `ettasrinith` forks pinned by exact commit in `peridot.xml`.
No fix exists only on disk.

## Fresh tree
```bash
mkdir -p ~/neoteric && cd ~/neoteric
repo init -u https://github.com/Neoteric-OS/android_manifest -b cnb --depth=1
git clone https://github.com/ettasrinith/neoteric_local_manifest.git .repo/local_manifests
repo sync -c -j16 --force-sync --no-clone-bundle --no-tags
```

## Mandatory post-sync integrity check
A partial sync can leave `prebuilts/clang/host/linux-x86` with only one tracked
file, deleting `soong/clangprebuilts.go`. That breaks Soong bootstrap with
`unrecognized module type "llvm_prebuilt_library_static"` / self-dependency
cycles. Repair it (this is the original Nov-20 fix):
```bash
cd ~/neoteric
if [ ! -f prebuilts/clang/host/linux-x86/soong/clangprebuilts.go ]; then
  git -C prebuilts/clang/host/linux-x86 reset --hard HEAD
fi
test "$(git -C prebuilts/clang/host/linux-x86 ls-files | wc -l)" -gt 1000
```

## Build
```bash
cd ~/neoteric
source build/envsetup.sh
lunch peridot-user
m otapackage -j16
```

## Signing keys (NOT in git)
`certs/releasekey{,.pk8,.x509.pem}` plus platform/shared/media keys must be
restored from the owner's offline backup before a signed OTA can be produced.
Do not regenerate them — that changes the `release-keys` identity.

## Safety
- Never flash from this workflow; the user flashes manually.
- Verify built props, `release-keys`, `androidboot.selinux=enforcing` before handoff.
