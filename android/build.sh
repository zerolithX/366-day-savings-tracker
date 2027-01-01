#!/bin/bash
# 366-Day Savings Tracker - manual APK build, no Gradle:
# javac + d8 + aapt2 + zipalign + apksigner.
#
# Requirements: a JDK and Android SDK build-tools 34 + platform android-34.
# Point JAVA_HOME and ANDROID_SDK_ROOT (or ANDROID_HOME) at them, or put a
# toolchain in ./toolchain with jdk/ and sdk/ inside.
#
# Signing: set KEYSTORE, KEYSTORE_PASSWORD, KEY_ALIAS and KEY_PASSWORD to sign
# with your own key. Without them a local debug keystore is generated
# (debug.keystore, password "android") - fine for testing, but a debug-signed
# build will not install over the official release APK.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$ROOT/.." && pwd)"

if [ -z "${JAVA_HOME:-}" ] && [ -d "$ROOT/toolchain/jdk" ]; then
  export JAVA_HOME="$ROOT/toolchain/jdk"
fi
export PATH="${JAVA_HOME:+$JAVA_HOME/bin:}$PATH"
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$ROOT/toolchain/sdk}}"
BT="$SDK/build-tools/34.0.0"
ANDROID_JAR="$SDK/platforms/android-34/android.jar"
OUT="${OUT:-$ROOT/366-Day-Savings.apk}"
BUILD="$ROOT/build"
mkdir -p "$BUILD/classes" "$BUILD/dex" "$BUILD/res" "$ROOT/app/assets" "$(dirname "$OUT")"

# Always ship the current www/index.html.
cp "$REPO/www/index.html" "$ROOT/app/assets/index.html"

# 1. Compile resources and link APK shell (manifest + assets)
"$BT/aapt2" compile --dir "$ROOT/app/res" -o "$BUILD/res/res.zip"
"$BT/aapt2" link -o "$BUILD/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$ROOT/app/AndroidManifest.xml" \
  -A "$ROOT/app/assets" \
  "$BUILD/res/res.zip"

# 2. Compile Java and dex it
javac -source 8 -target 8 -bootclasspath "$ANDROID_JAR" \
  -d "$BUILD/classes" \
  "$ROOT/app/src/com/zerolithx/savings366/MainActivity.java"
"$BT/d8" --min-api 24 --lib "$ANDROID_JAR" --output "$BUILD/dex" \
  $(find "$BUILD/classes" -name '*.class')

# 3. Add classes.dex, align, sign
cp "$BUILD/unsigned.apk" "$BUILD/with-dex.apk"
(cd "$BUILD/dex" && zip -q "$BUILD/with-dex.apk" classes.dex)
"$BT/zipalign" -f -p 4 "$BUILD/with-dex.apk" "$BUILD/aligned.apk"

KS="${KEYSTORE:-$ROOT/debug.keystore}"
KS_PASS="${KEYSTORE_PASSWORD:-android}"
KEY_ALIAS="${KEY_ALIAS:-androiddebugkey}"
KEY_PASS="${KEY_PASSWORD:-$KS_PASS}"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -v -keystore "$KS" -storepass "$KS_PASS" -keypass "$KEY_PASS" \
    -alias "$KEY_ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug, O=Android, C=US"
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KEY_PASS" \
  --ks-key-alias "$KEY_ALIAS" --out "$OUT" "$BUILD/aligned.apk"

echo "=== apksigner verify ==="
"$BT/apksigner" verify --verbose "$OUT"
"$BT/aapt2" dump badging "$OUT" | head -6
ls -lh "$OUT"
echo BUILD_OK "$OUT"
