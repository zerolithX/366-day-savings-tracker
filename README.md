# 366-Day Savings Tracker · ৩৬৬ দিনের সঞ্চয় ট্র্যাকার

Save a little more every day: **Day 1 = ৳1, Day 2 = ৳2, … Day 366 = ৳366.**
Finish the year with **৳67,161** saved.

**[⬇ Download the Android APK](https://github.com/zerolithX/366-day-savings-tracker/releases/latest)**
· **[🌐 Website](https://zerolithx.github.io/366-day-savings-tracker/)**
· 33 KB · Android 7.0+ · zero permissions · fully offline

<p align="center">
  <img src="docs/screenshots/home.png" width="220" alt="Dashboard with progress ring">
  <img src="docs/screenshots/bangla.png" width="220" alt="Bangla mode with Bengali numerals">
  <img src="docs/screenshots/monthly.png" width="220" alt="Monthly breakdown">
  <img src="docs/screenshots/grid.png" width="220" alt="366-day grid with filters">
</p>

## Features

- **Bilingual** — EN + বাং, English only, or বাংলা only, with Bengali numerals (০-৯) in Bangla mode
- **Progress dashboard** — animated ring, total saved, remaining balance, days completed, milestone tracker
- **One-tap saving** — *Mark next saved* and *Quick mark today*, or tap any of the 366 day cards
- **Filters & search** — by status (all / pending / completed), by month (leap-year calendar), or search a day/amount in English or Bengali digits
- **Monthly breakdown** — saved vs target for every month, January–December
- **Offline first** — progress and language auto-save on the device (`localStorage`); no account, no internet, no tracking
- **Backup** — export/import your progress as JSON; reset is guarded by a confirmation dialog with undo
- **Native feel** — dark `#0a0a0c` UI, safe-area insets, 44px+ touch targets, Android back button closes dialogs/filters before exiting

## How it works

The whole app is one self-contained file — [`www/index.html`](www/index.html)
(HTML + CSS + JS, zero CDNs, zero web fonts, zero dependencies). It runs
as-is in any browser, drops straight into a [Capacitor](https://capacitorjs.com/)
`www/` folder, and is wrapped by the tiny native Android shell in
[`android/`](android/) for the APK.

In the APK, the native shell adds what a plain WebView can't do:
Export JSON saves to **Downloads** and opens the share sheet, Import JSON
opens the system file picker, and the hardware back button asks the page
before exiting. The app declares **no permissions at all** — not even internet.

## Build the APK

Requirements: a JDK plus Android SDK build-tools 34 and platform android-34.

```bash
cd android
export JAVA_HOME=/path/to/jdk
export ANDROID_SDK_ROOT=/path/to/android-sdk
./build.sh
```

That produces `android/366-Day-Savings.apk` (javac + d8 + aapt2 + zipalign +
apksigner, no Gradle). Without signing variables it generates a local debug
keystore; set `KEYSTORE`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD`
to sign with your own key. Note: a self-built APK signed with a different key
won't install over the official release — uninstall first (export a backup
before you do).

## Run on the web

Open `www/index.html` in any browser, or serve the folder:

```bash
cd www && python3 -m http.server 8000
```

## Project layout

```
www/index.html     The complete app (single file, offline)
android/           Native Android wrapper + build.sh
docs/              GitHub Pages website + screenshots
```

## License

[MIT](LICENSE)
