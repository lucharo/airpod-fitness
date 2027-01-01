#!/bin/bash
# Build Heads Up! for a real iPhone without signing it: proves the app compiles, makes nothing you can install.
# Needs Xcode 26 and XcodeGen.
set -euo pipefail
cd "$(dirname "$0")/../apps/air-posture"

out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
xcodebuild -version
xcodegen generate --quiet
time xcodebuild build -project AirPosture.xcodeproj -scheme AirPosture -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$out" -quiet CODE_SIGNING_ALLOWED=NO
