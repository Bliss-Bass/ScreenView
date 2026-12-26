#!/bin/bash
# Build the unsigned ScreenView APK for the Apps & Features catalog.
# ScreenView needs privileged capture/inject permissions, so sign.sh uses the
# product platform key. This script does not run Soong.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$ROOT/packaging/out}"
UNSIGNED="$OUT_DIR/com.example.screenoverlay-unsigned.apk"
AOSP="${AOSP:-/bbd041/ax86-lite-los-24.0/aosp-workspace}"

if [ -z "${JAVA_HOME:-}" ]; then
    JAVA_HOME="/home/electrikjesus/.jdks/temurin-17"
fi
export JAVA_HOME
export ANDROID_HOME="${ANDROID_HOME:-/bbd041/Projects/artcraft-android/android-sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
export PATH="$JAVA_HOME/bin:$PATH"

mkdir -p "$OUT_DIR"
if [ ! -f "$ROOT/local.properties" ]; then
    printf 'sdk.dir=%s\n' "$ANDROID_HOME" > "$ROOT/local.properties"
fi

echo "[screenview] assembling unsigned release"
(
    cd "$ROOT"
    ./gradlew :app:assembleRelease
)

BUILT=""
for candidate in \
    "$ROOT/app/build/outputs/apk/release/app-release-unsigned.apk" \
    "$ROOT/app/build/outputs/apk/release/app-release.apk"
do
    if [ -f "$candidate" ]; then
        BUILT="$candidate"
        break
    fi
done
if [ -z "$BUILT" ]; then
    echo "[screenview] ERROR: Gradle did not produce a release APK" >&2
    exit 1
fi

cp -f "$BUILT" "$UNSIGNED"
zip -q -d "$UNSIGNED" 'META-INF/*' >/dev/null 2>&1 || true
cp -f "$ROOT/packaging/catalog.json" "$OUT_DIR/com.example.screenoverlay.json"
echo "[screenview] unsigned APK: $UNSIGNED"
