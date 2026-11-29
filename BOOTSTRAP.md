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

## Mandatory post-sync repair
A loaded server can leave several prebuilt projects with an empty index and all
files staged as deleted. This removes `soong/clangprebuilts.go` (the real CLO
LLVM module registration) and breaks Soong bootstrap with `unrecognized module
type "llvm_prebuilt_library_static"`, libc++ self-dependencies and
`libclang_rt -> libc` cycles. The same corruption was seen in five prebuilt
repos. Run the bundled repair script:
```bash
bash ~/.repo/local_manifests/post-sync-repair.sh ~/neoteric
```
It checks and `git reset --hard HEAD`s any broken prebuilt project, then asserts
`prebuilts/clang/host/linux-x86/soong/clangprebuilts.go` exists.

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
