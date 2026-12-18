#!/bin/sh
# ani-build.sh <workdir> <build-number> — build Ani-panvk on soulexit's base.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-$ROOT/work}"
BUILD_NO="${2:?usage: ani-build.sh <workdir> <build-number>}"
PATCHES="${ANI_PATCHES_DIR:-$ROOT/patches-ani}"
REPORT="$WORK/ani-patch-report.txt"
OUT_DIST="$WORK/dist"

mkdir -p "$WORK" "$OUT_DIST"
: > "$REPORT"

# 1. Source tree setup: use prepare-tree.sh if present, otherwise reuse build/src.
if [ -f "$ROOT/scripts/prepare-tree.sh" ]; then
  sh "$ROOT/scripts/prepare-tree.sh" "$WORK"
elif [ -d "$ROOT/build/src" ]; then
  if [ ! -e "$WORK/mesa" ]; then
    ln -s "$ROOT/build/src" "$WORK/mesa"
  fi
  echo "info: using pre-checked-out $ROOT/build/src as $WORK/mesa" | tee -a "$REPORT"
else
  echo "error: missing scripts/prepare-tree.sh and no $ROOT/build/src found" | tee -a "$REPORT" >&2
  exit 1
fi

MESA_DIR="$WORK/mesa"

# 2. Apply any extra patches from patches-ani/ (non-fatal; skipped ones are logged).
applied=0
skipped=0
if [ -d "$PATCHES" ] && [ -d "$MESA_DIR/.git" ]; then
  (
    cd "$MESA_DIR"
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
        git reset --hard HEAD >/dev/null 2>&1 || true
        git clean -fd >/dev/null 2>&1 || true
        echo "SKIPPED  $name (does not apply to this tree)" | tee -a "$REPORT"
        skipped=$((skipped + 1))
      fi
    done
  )
fi
echo "ani patches: $applied applied, $skipped skipped" | tee -a "$REPORT"

# 3. Build libvulkan_panfrost.so (via build-android.sh if present, else meson + ninja).
NDK="${ANDROID_NDK_ROOT:-${ANDROID_NDK_HOME:-}}"
if [ -z "$NDK" ] || [ ! -d "$NDK" ]; then
  echo "error: ANDROID_NDK_ROOT / ANDROID_NDK_HOME is not set" >&2
  exit 1
fi

SO="$OUT_DIST/libvulkan_panfrost.so"

if [ -f "$ROOT/scripts/build-android.sh" ]; then
  TMP_BUILD="$WORK/.build-android-ani.sh"
  sed 's/G76-k990/Ani-panvk/' "$ROOT/scripts/build-android.sh" > "$TMP_BUILD"
  ANDROID_NDK_ROOT="$NDK" sh "$TMP_BUILD" "$WORK" "$BUILD_NO"
  rm -f "$TMP_BUILD"
else
  HOST_TAG="linux-x86_64"
  TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/$HOST_TAG"
  API=29
  BUILD_DIR="$WORK/build-android"
  CROSS_FILE="$WORK/android-aarch64.ini"

  cat > "$CROSS_FILE" <<INI
[binaries]
c = '$TOOLCHAIN/bin/aarch64-linux-android${API}-clang'
cpp = '$TOOLCHAIN/bin/aarch64-linux-android${API}-clang++'
ar = '$TOOLCHAIN/bin/llvm-ar'
strip = '$TOOLCHAIN/bin/llvm-strip'
pkgconfig = 'pkg-config'

[host_machine]
system = 'android'
cpu_family = 'aarch64'
cpu = 'armv8-a'
endian = 'little'
INI

  rm -rf "$BUILD_DIR"
  meson setup "$BUILD_DIR" "$MESA_DIR" \
    --cross-file "$CROSS_FILE" \
    -Dbuildtype=release \
    -Dplatforms=android \
    -Dplatform-sdk-version="$API" \
    -Dandroid-stub=true \
    -Dgallium-drivers=panfrost \
    -Dvulkan-drivers=panfrost \
    -Dpanfrost-vk=enabled \
    -Dglx=disabled \
    -Degl=disabled \
    -Dgbm=disabled \
    -Dllvm=disabled

  ninja -C "$BUILD_DIR" -j"$(nproc)"
  FOUND_SO="$(find "$BUILD_DIR" -name 'libvulkan_panfrost.so' | head -n 1 || true)"
  if [ -z "$FOUND_SO" ] || [ ! -f "$FOUND_SO" ]; then
    echo "error: libvulkan_panfrost.so was not produced by meson/ninja" >&2
    exit 1
  fi
  cp "$FOUND_SO" "$SO"
fi

# 4. Package AdrenoTools-compatible zip.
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

ZIP="$OUT_DIST/$NAME.zip"
rm -f "$ZIP"
(cd "$T" && zip -q -r "$ZIP" .)
rm -rf "$T"
sha256sum "$ZIP"

# 5. Review bundle for patch authors.
tar czf "$OUT_DIST/ani-review-tree.tar.gz" -C "$MESA_DIR" \
  src/panfrost/vulkan src/panfrost/lib src/panfrost/libpan src/panfrost/compiler src/poly 2>/dev/null || true

# 6. Mirror zip into workspace dist/ for GitHub Actions artifact/release steps.
if [ -n "${GITHUB_WORKSPACE:-}" ]; then
  mkdir -p "$GITHUB_WORKSPACE/dist"
  cp "$ZIP" "$GITHUB_WORKSPACE/dist/"
fi

echo "done: $ZIP"
