#!/bin/sh
# ani-build.sh <workdir> <build-number>
# Builds Ani-panvk on the soulexit base. The soulexit fork (RDU800/panvk-kirin990) is a PATCH SERIES:
# its scripts/prepare-tree.sh makes the Mesa tree (in <workdir>/mesa), so build/src has no meson.build.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-$ROOT/work}"
BUILD_NO="${2:?usage: ani-build.sh <workdir> <build-number>}"
PATCHES="${ANI_PATCHES_DIR:-$ROOT/patches-ani}"

# Where soulexit's scripts are: the fork checked out by the workflow, else this repo.
SRC="${ANI_SOURCE_DIR:-$ROOT/build/src}"
if [ ! -f "$SRC/scripts/prepare-tree.sh" ]; then
  SRC="$ROOT"
fi
if [ ! -f "$SRC/scripts/prepare-tree.sh" ] || [ ! -f "$SRC/scripts/build-android.sh" ]; then
  echo "ERROR: scripts/prepare-tree.sh or scripts/build-android.sh not found in $ROOT/build/src or $ROOT" >&2
  ls -la "$ROOT/build/src" "$ROOT/build/src/scripts" 2>&1 | head -40 >&2 || true
  exit 1
fi
echo "soulexit scripts from: $SRC"

mkdir -p "$WORK"
REPORT="$WORK/ani-patch-report.txt"
: > "$REPORT"

# 1. Mesa a379b735 + panvk-kbase-android + soulexit's patches.
sh "$SRC/scripts/prepare-tree.sh" "$WORK"

if [ ! -f "$WORK/mesa/meson.build" ]; then
  echo "ERROR: prepare-tree.sh did not make $WORK/mesa/meson.build" >&2
  ls -la "$WORK" >&2 || true
  exit 1
fi

# 2. Our patches, one by one; one that does not apply is skipped and listed.
cd "$WORK/mesa"
applied=0
skipped=0
if [ -d "$PATCHES" ]; then
  for p in "$PATCHES"/*.patch; do
    [ -e "$p" ] || continue
    name="$(basename "$p")"
    # ANI_ONLY=<file name> builds with just that one patch.
    if [ -n "${ANI_ONLY:-}" ] && [ "$name" != "$ANI_ONLY" ]; then
      continue
    fi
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

# 3. Build, with our release string. The copy stays next to the original so its paths still work.
sed 's/G76-k990/Ani-panvk/' "$SRC/scripts/build-android.sh" > "$SRC/scripts/.build-android-ani.sh"
sh "$SRC/scripts/.build-android-ani.sh" "$WORK" "$BUILD_NO"
rm -f "$SRC/scripts/.build-android-ani.sh"

# 4. The zip the apps import.
SO="$WORK/dist/libvulkan_panfrost.so"
if [ ! -f "$SO" ]; then
  echo "ERROR: $SO was not made" >&2
  find "$WORK" -name 'libvulkan_panfrost.so' >&2 || true
  exit 1
fi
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
[ -f "$ROOT/LICENSE" ] && cp "$ROOT/LICENSE" "$T/LICENSE" || true
[ -f "$ROOT/NOTICE.md" ] && cp "$ROOT/NOTICE.md" "$T/NOTICE.md" || true
cp "$REPORT" "$T/ani-patch-report.txt"
ZIP="$WORK/dist/$NAME.zip"
rm -f "$ZIP"
(cd "$T" && zip -q -r "$ZIP" .)
rm -rf "$T"
sha256sum "$ZIP"

# 5. Review bundle: what is needed to write patches that apply to the real tree.
tar czf "$WORK/dist/ani-review-tree.tar.gz" -C "$WORK/mesa" \
  src/panfrost/vulkan src/panfrost/lib src/panfrost/libpan src/panfrost/compiler src/poly 2>/dev/null || true

# 6. The workflow's release steps read dist/ in the workspace.
if [ -n "${GITHUB_WORKSPACE:-}" ]; then
  mkdir -p "$GITHUB_WORKSPACE/dist"
  cp "$ZIP" "$GITHUB_WORKSPACE/dist/"
fi
echo "done: $ZIP"
