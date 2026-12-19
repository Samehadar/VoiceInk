#!/bin/bash
# Local build of the patched app: arm64, Release, LOCAL_BUILD, ad-hoc signed.
# Can be run from any directory. Always builds from scratch, like `make local`.
set -eu

cd "$(dirname "$0")/.."

if [ ! -d "$HOME/VoiceInk-Dependencies/whisper.cpp/build-apple/whisper.xcframework" ]; then
    echo "whisper.xcframework is missing: run 'make whisper' first" >&2
    exit 1
fi

rm -rf "$PWD/.local-build"

xcodebuild -project VoiceInk.xcodeproj -scheme VoiceInk -configuration Release \
    -derivedDataPath "$PWD/.local-build" \
    -xcconfig LocalBuild.xcconfig \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=YES \
    DEVELOPMENT_TEAM="" \
    CODE_SIGN_ENTITLEMENTS="$PWD/VoiceInk/VoiceInk.local.entitlements" \
    SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) LOCAL_BUILD' \
    -destination 'platform=macOS,arch=arm64' \
    -onlyUsePackageVersionsFromResolvedFile \
    -skipMacroValidation \
    build

APP="$PWD/.local-build/Build/Products/Release/VoiceInk.app"
codesign --verify --deep --strict "$APP"
echo "Built: $APP"
echo "Commit: $(git rev-parse --short HEAD)"
