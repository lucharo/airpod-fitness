#!/bin/bash
# Build Heads Up! for a real iPhone without signing it: proves the app compiles, makes nothing you can install.
#   scripts/build-unsigned.sh [runs]    runs = clean builds to time (default 1)
# Needs Xcode 26 and XcodeGen. Prints one "build N: S s" line per run.
set -euo pipefail
cd "$(dirname "$0")/../apps/air-posture"

xcodebuild -version
echo "iPhone SDK $(xcrun --sdk iphoneos --show-sdk-version), macOS $(sw_vers -productVersion), $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) cores, $(($(sysctl -n hw.memsize) / 1073741824)) GB"
xcodegen generate --quiet

out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
for n in $(seq "${1:-1}"); do
  start=$(date +%s)
  xcodebuild build -project AirPosture.xcodeproj -scheme AirPosture -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath "$out/$n" -quiet \
    CODE_SIGNING_ALLOWED=NO
  echo "build $n: $(($(date +%s) - start)) s (load $(sysctl -n vm.loadavg | awk '{print $2}'))"
  app="$out/$n/Build/Products/Release-iphoneos/AirPosture.app"
  echo "  $(lipo -archs "$app/AirPosture"), $(du -sh "$app" | cut -f1 | tr -d ' '), $(codesign -dv "$app" 2>&1 | grep -o 'not signed at all' || echo SIGNED)"
done
