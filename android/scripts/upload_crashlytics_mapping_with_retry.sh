#!/usr/bin/env bash
#
# Upload a release bundle's R8 mapping to Firebase Crashlytics, retrying on
# failure. Without it, Kotlin and Java frames in crash reports read as "qe2.r"
# instead of the real class and method.
#
# Crashlytics finds a build's mapping by an ID compiled into the app, so both
# the ID and the mapping are read out of the bundle being shipped. Running
# Gradle's own upload task afterwards isn't safe: it can produce a new ID that
# the shipped bundle doesn't have.
#
# USAGE (from the repo root, after `flutter build appbundle --release`)
#   android/scripts/upload_crashlytics_mapping_with_retry.sh [path/to/app.aab]

set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUNDLE="${1:-$REPO_ROOT/build/app/outputs/bundle/release/app-release.aab}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-4}"
INITIAL_DELAY_SECONDS="${INITIAL_DELAY_SECONDS:-10}"
PACKAGE=com.developer110.shiacompanion
MAPPING_ENTRY=BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map

fail() {
  echo "error: $*" >&2
  exit 1
}

[[ -f "$BUNDLE" ]] || fail "no bundle at $BUNDLE."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The Crashlytics Gradle plugin's own uploader, which the build has already
# downloaded into Gradle's cache.
version=$(sed -n 's/.*"com.google.firebase.crashlytics" version "\([^"]*\)".*/\1/p' \
  "$REPO_ROOT/android/settings.gradle")
jar=$(find "${GRADLE_USER_HOME:-$HOME/.gradle}/caches/modules-2" \
  -name "firebase-crashlytics-buildtools-$version.jar" -print -quit)
[[ -n "$jar" ]] || fail "firebase-crashlytics-buildtools $version isn't in Gradle's cache; build the app first."

read -r app_id mapping_id < <(python3 -I - "$BUNDLE" "$PACKAGE" \
  "$REPO_ROOT/android/app/google-services.json" <<'PY'
import json, re, sys, zipfile

bundle, package, services = sys.argv[1:]
app_id = next(
    c["client_info"]["mobilesdk_app_id"]
    for c in json.load(open(services))["client"]
    if c["client_info"]["android_client_info"]["package_name"] == package
)
resources = zipfile.ZipFile(bundle).read("base/resources.pb")
found = re.search(
    rb"com\.google\.firebase\.crashlytics\.mapping_file_id.{0,64}?([0-9a-f]{32})",
    resources,
    re.S,
)
print(app_id, found.group(1).decode() if found else "none")
PY
)
[[ "$mapping_id" != none ]] || fail "the bundle has no Crashlytics mapping ID."
[[ "$mapping_id" != 00000000000000000000000000000000 ]] ||
  fail "the bundle's mapping ID is blank, so Crashlytics can't match a mapping to it. Check mappingFileUploadEnabled in android/app/build.gradle."

unzip -p "$BUNDLE" "$MAPPING_ENTRY" > "$work/mapping.txt" ||
  fail "the bundle has no R8 mapping."

delay="$INITIAL_DELAY_SECONDS"
attempt=1
while true; do
  echo "==> Uploading mapping $mapping_id to Crashlytics (attempt $attempt/$MAX_ATTEMPTS)..."
  # The uploader keeps its scratch files in the current directory.
  if (cd "$work" && java -jar "$jar" -googleAppId "$app_id" \
    -mappingFileId "$mapping_id" -uploadMappingFile "$work/mapping.txt"); then
    echo "==> Crashlytics mapping uploaded."
    exit 0
  fi
  [[ "$attempt" -lt "$MAX_ATTEMPTS" ]] ||
    fail "mapping upload failed after $MAX_ATTEMPTS attempts. Run this script again with the same bundle."
  echo "==> Upload failed, retrying in ${delay}s..."
  sleep "$delay"
  delay=$((delay * 2))
  attempt=$((attempt + 1))
done
