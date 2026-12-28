# قياس سرعة الإنترنت — SpeedTest Pro (Android)

تطبيق أندرويد لقياس سرعة الإنترنت فعلياً (تنزيل / رفع / بينغ / اهتزاز)
مع خاصية تغيير السيرفرات، واجهة عربية RTL مع إمكانية التبديل للإنجليزية،
سجل نتائج محفوظ، مفضلة، اختيار تلقائي لأفضل سيرفر، وإضافة سيرفرات
مخصصة متوافقة مع LibreSpeed.

An Android internet speed test app with real measurements against public
LibreSpeed servers, server switching (search, filter, favorites, auto-best,
custom servers), saved history, and Arabic RTL / English UI.

- Package: `com.speedtestpro.app`
- Version: 1.0 (versionCode 1)
- minSdk 24 (Android 7+), targetSdk 34
- Native Java WebView shell + bundled web app in `assets/index.html`
- No Gradle: manual pipeline `aapt2 → javac → d8 → zipalign → apksigner`

## Build

Requirements: JDK 17 and Android SDK build-tools 34.0.0 + platform android-34
placed under `tooling/` (see paths at the top of `build.sh`), plus `zip`.

```bash
./build.sh
```

Output APK is written to `~/workspace/your_files/speedtest-apk/SpeedTest-Pro.apk`
(adjust `OUT_DIR` in `build.sh` for your machine).

## Signing — important

`release.keystore` and `keystore.pass` are intentionally **not** in this
repository (see `.gitignore`). If they are absent, `build.sh` generates a new
keystore. Note: Android only accepts an update over an installed app when it
is signed with the same key, so keep your release keystore backed up privately
and never commit it.

## Servers

Built-in servers are public LibreSpeed endpoints (Frankfurt, London,
Amsterdam, Prague, Belgrade, Greece, and several US cities). Auto mode picks
the lowest-ping reachable server. Custom LibreSpeed-compatible servers can be
added from the Servers screen.
