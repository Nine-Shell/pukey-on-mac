#!/bin/zsh
# Launch PUKEY GODDESS SHOT TRICK with the video-playback setup
# (patched Wine copy + standalone GStreamer runtime).
#
# Credit: the environment and launch options used here follow the launch script in
#   "MacのWhiskyで『PUKEY GODDESS SHOT TRICK』を遊ぶ" by kentoo1 (Zenn, 2026-12-09)
#   https://zenn.dev/kentoo1/articles/0f1d40277a808f
# This file is an independent rewrite (path auto-detection, checks, English messages).
# Many thanks to the original author.
#
# Usage:
#   zsh launch-pukey.sh                      # auto-detect everything
#   zsh launch-pukey.sh BOTTLE GAME_WIN64 PRIVATE_WINE GST_RUNTIME
#
# Windows Steam must already be running and logged in, in the same bottle.

set -eu

APP_ID=4150720
GAME_EXE=PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping.exe
WORK_DIR=${PUKEY_WORK_DIR:-$HOME/Games/pukey-on-mac}
BOTTLES_ROOT="$HOME/Library/Containers/com.franke.Whisky/Bottles"

die() { print -u2 -r -- "error: $*"; exit 1; }

find_bottle() {
  local manifest
  manifest=$(find "$BOTTLES_ROOT" -maxdepth 6 -name "appmanifest_${APP_ID}.acf" -print -quit 2>/dev/null) || true
  [[ -n "$manifest" ]] || return 1
  print -r -- "${manifest%%/drive_c/*}"
}

if (( $# == 4 )); then
  bottle=$1 game_dir=$2 private_wine=$3 gst_dir=$4
elif (( $# == 0 )); then
  bottle=$(find_bottle) || die "no Whisky bottle with the game installed (appmanifest_${APP_ID}.acf) was found"
  game_dir="$bottle/drive_c/Program Files (x86)/Steam/steamapps/common/PUKEY_GODDESS_SHOT_TRICK/PUKEY_GODDESS_SHOT_TRICK/Binaries/Win64"
  private_wine="$WORK_DIR/private-wine-11.0"
  gst_dir="$WORK_DIR/gstreamer-1.26.11/runtime"
else
  die "give either no arguments or exactly four (bottle, game Win64 folder, private Wine, GStreamer runtime)"
fi

wine="$private_wine/bin/wine"
[[ -d "$bottle/drive_c" ]]                          || die "not a bottle: $bottle"
[[ -f "$game_dir/$GAME_EXE" ]]                      || die "game executable not found in: $game_dir"
[[ -x "$wine" ]]                                    || die "patched Wine not found: $wine"
[[ -f "$gst_dir/lib/libgstvideo-1.0.0.dylib" ]]     || die "GStreamer runtime not found: $gst_dir"

mkdir -p "$WORK_DIR/cache" "$WORK_DIR/logs"
log="$WORK_DIR/logs/pukey-product-launch.log"

export WINEPREFIX="$bottle"
# GStreamer from the standalone runtime, with its own plugin registry
export DYLD_LIBRARY_PATH="$gst_dir/lib${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
export GST_PLUGIN_SYSTEM_PATH_1_0="$gst_dir/lib/gstreamer-1.0"
export GST_PLUGIN_PATH_1_0=
export GST_PLUGIN_SCANNER_1_0="$gst_dir/libexec/gstreamer-1.0/gst-plugin-scanner"
export GST_REGISTRY_1_0="$WORK_DIR/cache/registry-x86_64.bin"
# Turns on the patched decoder path (see patches/pukey-video.patch)
export PUKEY_SOFTWARE_VIDEO=1
export WINEMSYNC=1
# Set PUKEY_WINEDEBUG (e.g. "+loaddll,warn+mfplat") for a detailed log
export WINEDEBUG=${PUKEY_WINEDEBUG:--all}
export SteamAppId=$APP_ID SteamGameId=$APP_ID
# DXVK for d3d11/d3d10core, Wine's builtin d3d12
export WINEDLLOVERRIDES='d3d12=b;dxgi,d3d11,d3d10core=n,b'

print -r -- "log: $log"
cd "$game_dir"
exec "$wine" "./$GAME_EXE" PUKEY_GODDESS_SHOT_TRICK -d3d11 -windowed -ResX=1280 -ResY=720 >"$log" 2>&1
