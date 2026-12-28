#!/usr/bin/env bash
# Manual APK pipeline (no Gradle): aapt2 -> javac -> d8 -> zipalign -> apksigner
set -euo pipefail
cd "$(dirname "$0")"
export JAVA_HOME="$PWD/tooling/jdk-17.0.21.1+2"
export PATH="$JAVA_HOME/bin:$PATH"
BT="$PWD/tooling/sdk/build-tools/34.0.0"
ANDROID_JAR="$PWD/tooling/sdk/platforms/android-34/android.jar"
OUT_DIR="$HOME/workspace/your_files/speedtest-apk"
mkdir -p build/classes build/dex "$OUT_DIR"
rm -rf build/classes/* build/dex/* build/res.zip build/unsigned.apk build/aligned.apk

"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -o build/unsigned.apk -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml -A assets build/res.zip

javac -encoding UTF-8 -source 8 -target 8 -cp "$ANDROID_JAR" \
  -d build/classes src/com/speedtestpro/app/MainActivity.java

"$BT/d8" --lib "$ANDROID_JAR" --min-api 24 --output build/dex \
  build/classes/com/speedtestpro/app/*.class

(cd build/dex && zip -q ../unsigned.apk classes.dex)
"$BT/zipalign" -f 4 build/unsigned.apk build/aligned.apk

if [ ! -f release.keystore ]; then
  if [ ! -f keystore.pass ]; then
    head -c 24 /dev/urandom | base64 > keystore.pass
    chmod 600 keystore.pass
  fi
  keytool -genkeypair -keystore release.keystore -alias speedtestpro \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$(cat keystore.pass)" -keypass "$(cat keystore.pass)" \
    -dname "CN=SpeedTest Pro, O=SpeedTestPro, C=IQ"
fi

"$BT/apksigner" sign --ks release.keystore --ks-key-alias speedtestpro \
  --ks-pass "file:$PWD/keystore.pass" \
  --out "$OUT_DIR/SpeedTest-Pro.apk" build/aligned.apk

echo "Built: $OUT_DIR/SpeedTest-Pro.apk"
