#!/usr/bin/env bash
set -euo pipefail

KEYSTORE_PATH="${KEYSTORE_PATH:-arstudio-release.jks}"
KEY_ALIAS="${KEY_ALIAS:-arstudiokey}"
STORE_PASS="${STORE_PASS:-arstudio123}"
KEY_PASS="${KEY_PASS:-arstudio123}"

if [ ! -f "$KEYSTORE_PATH" ]; then
  keytool -genkeypair -v     -keystore "$KEYSTORE_PATH"     -alias "$KEY_ALIAS"     -keyalg RSA -keysize 2048 -validity 10000     -storepass "$STORE_PASS" -keypass "$KEY_PASS"     -dname "CN=ARStudio,O=ARStudio,C=US"
fi

chmod +x ./gradlew || true
./gradlew assembleRelease

UNSIGNED_APK="app/build/outputs/apk/release/app-release-unsigned.apk"
ALIGNED_APK="app/build/outputs/apk/release/app-aligned.apk"
SIGNED_APK="app/build/outputs/apk/release/ARStudio-signed.apk"

if [ ! -f "$UNSIGNED_APK" ] && [ -f "app/build/outputs/apk/release/app-release.apk" ]; then
  cp "app/build/outputs/apk/release/app-release.apk" "$SIGNED_APK"
else
  zipalign -v -p 4 "$UNSIGNED_APK" "$ALIGNED_APK"
  apksigner sign     --ks "$KEYSTORE_PATH"     --ks-key-alias "$KEY_ALIAS"     --ks-pass "pass:$STORE_PASS"     --key-pass "pass:$KEY_PASS"     --out "$SIGNED_APK"     "$ALIGNED_APK"
fi

apksigner verify --verbose "$SIGNED_APK"
sha256sum "$SIGNED_APK"
echo "Built signed APK: $SIGNED_APK"
