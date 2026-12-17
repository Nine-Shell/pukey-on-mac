#!/bin/zsh
# Build Whisky (community fork frankea/Whisky) from source at a pinned commit.
# The original Whisky is no longer maintained; this fork ships Wine 11.0.
# Step 1 of https://zenn.dev/kentoo1/articles/0f1d40277a808f (thanks, kentoo1).
#
# Needs Xcode (open it once to install components). The app is built unsigned for local use only.
# After the build, open the app; if Whisky offers to move itself to /Applications, accept,
# then QUIT and reopen it from /Applications (it crashes if moved while running).

set -eu

WORK_DIR=${PUKEY_WORK_DIR:-$HOME/Games/pukey-on-mac}
COMMIT=3abfbae945e3400caaa13cf2e78fe5a187a1405b
src="$WORK_DIR/Whisky-src"
out="$WORK_DIR/Whisky-build"

xcodebuild -version
xcrun --sdk macosx --show-sdk-version

if [[ ! -d "$src/.git" ]]; then
  git init -q "$src"
  git -C "$src" fetch --depth=1 https://github.com/frankea/Whisky.git "$COMMIT"
  git -C "$src" switch -q --detach FETCH_HEAD
fi
[[ "$(git -C "$src" rev-parse HEAD)" == "$COMMIT" ]] || { print -u2 "unexpected commit in $src"; exit 1; }

xcodebuild -project "$src/Whisky.xcodeproj" -scheme Whisky \
  -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath "$out" \
  -clonedSourcePackagesDirPath "$out/SourcePackages" \
  -onlyUsePackageVersionsFromResolvedFile \
  CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO \
  SKIP_SWIFTLINT_BUILD_PHASE=YES build

print -r -- "Built: $out/Build/Products/Debug/Whisky.app"
