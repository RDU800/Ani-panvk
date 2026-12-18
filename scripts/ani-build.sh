#!/bin/sh
# ani-build.sh <workdir> <build-number> — build Ani-panvk on soulexit's base.
#
#  1. scripts/prepare-tree.sh: Mesa a379b735 + soulexit's patches (+ zenithblue's host tools)
#  2. our own patches from patches-ani/*.patch (plain `git diff` files), applied one by one on
#     top; a patch that does not apply is SKIPPED, not fatal, and listed in ani-patch-report.txt
#  3. scripts/build-android.sh: the cross build of libvulkan_panfrost.so
#  4. an AdrenoTools zip named ani-panvk-build-<n>, and a tar of the source files a review needs
#
# Needs what soulexit's docs/BUILD.md lists: ANDROID_NDK_ROOT, meson, ninja, python3 mako and
# pyyaml, LLVM + clang + libclc + SPIRV-LLVM-Translator, glslang, xxd.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-$ROOT/work}"
BUILD_NO="${2:?usage: ani-build.sh <workdir> <build-number>}"
PATCHES="${ANI_PATCHES_DIR:-$ROOT/patches-ani}"
REPORT="$WORK/ani-patch-report.txt"

mkdir -p "$WORK"
sh "$ROOT/scripts/prepare-tree.sh" "$WORK"

cd "$WORK/mesa"
: > "$REPORT"
applied=0
skipped=0
if [ -d "$PATCHES" ]; then
  for p in "$PATCHES"/*.patch; do
    [ -e "$p" ] || continue
    name="$(basename "$p")"
    if git apply --check --whitespace=nowarn "$p" 2>/dev/null; then
      git apply --whitespace=nowarn "$p"
      git add -A
      git -c user.name=build -c user.email=build@localhost commit -q -m "$name"
      echo "applied  $name" | tee -a "$REPORT"
      applied=$((applied + 1))
    else
      echo "SKIPPED  $name (does not apply to this tree)" | tee -a "$REPORT"
      skipped=$((skipped + 1))
    fi
  done
fi
echo "ani patches: $applied applied, $skipped skipped" | tee -a "$REPORT"
cd "$ROOT"

# Build with our release string in the driver's version line.
sed 's/G76-k990/Ani-panvk/' "$ROOT/scripts/build-android.sh" > "$ROOT/scripts/.build-android-ani.sh"
sh "$ROOT/scripts/.build-android-ani.sh" "$WORK" "$BUILD_NO"
rm -f "$ROOT/scripts/.build-android-ani.sh"

# The zip the apps import. The library keeps its name; the zip name has no spaces.
SO="$WORK/dist/libvulkan_panfrost.so"
NAME="ani-panvk-build-$BUILD_NO"
T="$(mktemp -d)"
cp "$SO" "$T/libvulkan_panfrost.so"
cat > "$T/meta.json" <<JSON
{
  "schemaVersion": 1,
  "name": "$NAME",
  "description": "Ani-panvk: PanVK over the stock mali_kbase driver, built on soulexit's panvk (Mesa a379b735 + zenithblue-oss/panvk-kbase-android) with Mali-G52 performance patches.",
  "author": "RDU800 (based on soulexit's panvk)",
  "packageVersion": "$BUILD_NO",
  "vendor": "Mesa",
  "driverVersion": "Mesa 27.0.0-devel / Ani-panvk $BUILD_NO",
  "minApi": 29,
  "libraryName": "libvulkan_panfrost.so"
}
JSON
[ -f "$ROOT/LICENSE" ] && cp "$ROOT/LICENSE" "$T/LICENSE"
[ -f "$ROOT/NOTICE.md" ] && cp "$ROOT/NOTICE.md" "$T/NOTICE.md"
cp "$REPORT" "$T/ani-patch-report.txt"
ZIP="$WORK/dist/$NAME.zip"
rm -f "$ZIP"
(cd "$T" && zip -q -r "$ZIP" .)
rm -rf "$T"
sha256sum "$ZIP"

# What a reviewer needs to write patches that apply: the driver, its compiler and libraries.
tar czf "$WORK/dist/ani-review-tree.tar.gz" -C "$WORK/mesa" \
  src/panfrost/vulkan src/panfrost/lib src/panfrost/libpan src/panfrost/compiler src/poly 2>/dev/null || true
echo "done: $ZIP"
