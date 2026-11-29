#!/bin/bash
# Run once after `repo sync` on a fresh tree.
# Repo sync on loaded servers can leave prebuilt projects with an empty index
# and every file staged as deleted. That silently removes soong module
# registrations (e.g. soong/clangprebuilts.go) and breaks Soong bootstrap.
set -e
TREE="${1:-$HOME/neoteric}"
cd "$TREE"

for p in \
  prebuilts/clang/host/linux-x86 \
  prebuilts/clang/kernel/linux-x86/clang-r416183b \
  prebuilts/jdk/jdk21 \
  prebuilts/gradle-plugin \
  prebuilts/kernel-build-tools
do
  [ -e "$p/.git" ] || continue
  tracked=$(git -C "$p" ls-files 2>/dev/null | wc -l)
  deleted=$(git -C "$p" status --porcelain 2>/dev/null | grep -c '^D ' || true)
  if [ "$tracked" -lt 100 ] || [ "$deleted" -gt 100 ]; then
    echo "REPAIR $p (tracked=$tracked staged_deletions=$deleted)"
    git -C "$p" reset --hard HEAD >/dev/null 2>&1
  else
    echo "OK     $p (tracked=$tracked staged_deletions=$deleted)"
  fi
done

test -f prebuilts/clang/host/linux-x86/soong/clangprebuilts.go || {
  echo "FATAL: soong/clangprebuilts.go missing after repair" >&2
  exit 1
}
echo "clang LLVM module registration present - Soong bootstrap can proceed"
