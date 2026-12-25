#!/usr/bin/env bash
# What `./gradlew :app:connectedDebugAndroidTest` does, for the Android 7
# emulator in .github/workflows/android-widgets.yml. Gradle streams the APK
# into the package manager, which stalls there; this copies it over first.
# Run from android/, with both debug APKs built.
set -euo pipefail

apks=../build/app/outputs/apk
reports=../build/app/reports/androidTests/connected
package=com.developer110.shiacompanion.debug
mkdir -p "$reports"
trap 'adb logcat -d > "$reports/logcat.txt"' ERR

timeout 180 adb install --no-streaming -r -g -t "$apks/debug/app-debug.apk"
timeout 60 adb install --no-streaming -r -g -t \
  "$apks/androidTest/debug/app-debug-androidTest.apk"
timeout 600 adb shell am instrument -w \
  "$package.test/androidx.test.runner.AndroidJUnitRunner" |
  tee "$reports/instrument.txt"
# `am instrument` exits with 0 even when a test fails.
grep -q '^OK (' "$reports/instrument.txt"
