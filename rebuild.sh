#!/usr/bin/env bash
# Run from a full Git clone. All writes go to a new directory or normal tool caches.
set -euo pipefail
cd "$(dirname "$0")"
base=73974c3db541576660e69e860a103886c61af5ab
expected_tree=80da8746c28780f5563a332021ebf1dff2cfe413
case "${1:-check}" in
  check) [[ $# -le 1 ]] || exit 2 ;;
  build) [[ $# -eq 2 && -n "$2" ]] || { echo "Pass a new output directory" >&2; exit 2; } ;;
  *) echo "Usage: bash rebuild.sh [check | build NEW_DIRECTORY]" >&2; exit 2 ;;
esac
actual=$(git rev-parse --verify "$base^{tree}")
[[ "$actual" == "$expected_tree" ]] || { echo "Source tree mismatch" >&2; exit 1; }
git fsck --full --no-dangling "$base"
for file in 'tools/prepare-vendor.cjs' \
            'tools/vendor-manifest.json' \
            'android/ai-gateway.properties' \
            'package.json' \
            'dist/index.html'
do
  [[ "$(git cat-file -t "$base:$file")" == blob && "$(git cat-file -s "$base:$file")" -gt 0 ]] || {
    echo "Required file missing or empty: $file" >&2
    exit 1
  }
done
echo "Verified pinned Git source for Nth-Nota at $base"
[[ "${1:-check}" == build ]] || exit 0
out=$2
[[ "$out" == /* ]] || out="$PWD/$out"
mkdir -- "$out"
git archive --format=tar "$base" | tar -xf - -C "$out"
cd "$out"
npm install --ignore-scripts --no-audit --no-fund
npm run prepare:vendor
npm test
gradle -p android testDebugUnitTest assembleDebug --no-daemon
test -s 'android/app/build/outputs/apk/debug/app-debug.apk'
echo "Debug APK: $PWD/android/app/build/outputs/apk/debug/app-debug.apk"
if command -v apksigner >/dev/null; then
  apksigner verify --print-certs 'android/app/build/outputs/apk/debug/app-debug.apk'
else
  echo 'Use the Android SDK apksigner to verify the debug certificate before testing.'
fi
