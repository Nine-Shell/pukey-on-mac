#!/bin/zsh
# Prepare everything the video fix needs, in $HOME/Games/pukey-on-mac:
#   1. GStreamer 1.26.11 runtime (downloaded from gstreamer.freedesktop.org, checksum verified,
#      unpacked into a folder - nothing is installed system-wide)
#   2. winegstreamer.dll built from Wine 11.0 + patches/pukey-video.patch
#   3. a private copy of Whisky's Wine with that DLL (Whisky's own Wine is left untouched)
#
# Run AFTER Whisky has installed its Wine (first launch of Whisky).
# Needs: Xcode, Homebrew. Takes a while (Wine configure + one DLL build).
# Based on steps 4-5 of https://zenn.dev/kentoo1/articles/0f1d40277a808f (thanks, kentoo1).

set -eu
setopt pipe_fail

REPO_DIR=${0:A:h:h}
WORK_DIR=${PUKEY_WORK_DIR:-$HOME/Games/pukey-on-mac}
STOCK_WINE="$HOME/Library/Application Support/com.franke.Whisky/Libraries/Wine"
GST_VER=1.26.11
GST_PKG=gstreamer-1.0-$GST_VER-universal.pkg
GST_SHA256=bd6f3ad26126a6db726608f15622efaec383d672daa0a309775785d42c326f9c
WINE_COMMIT=db11d0fe6a169c457e23d007e20404643d067aa8

step() { print -r -- "==> $*"; }
die()  { print -u2 -r -- "error: $*"; exit 1; }

mkdir -p "$WORK_DIR"

# --- checks -------------------------------------------------------------------
[[ -x "$STOCK_WINE/bin/wine" ]] || die "Whisky's Wine not found. Open Whisky once and let it install Wine."
ver=$("$STOCK_WINE/bin/wine" --version)
[[ "$ver" == wine-11.0 ]] || die "Whisky's Wine is $ver; this patch is for wine-11.0. Do not continue blindly."
command -v brew >/dev/null || die "Homebrew is required"
xcodebuild -version >/dev/null 2>&1 || die "Xcode is required (open it once to finish setup)"

# --- 1. GStreamer runtime -----------------------------------------------------
gst_root="$WORK_DIR/gstreamer-$GST_VER"
gst_dir="$gst_root/runtime"
if [[ -f "$gst_dir/lib/libgstvideo-1.0.0.dylib" ]]; then
  step "GStreamer runtime already present"
else
  step "Downloading GStreamer $GST_VER"
  mkdir -p "$gst_root"
  curl --fail --location --output "$gst_root/$GST_PKG" \
    "https://gstreamer.freedesktop.org/data/pkg/osx/$GST_VER/$GST_PKG"
  print -r -- "$GST_SHA256  $gst_root/$GST_PKG" | shasum -a 256 --check
  step "Unpacking GStreamer"
  rm -rf "$gst_root/expanded"
  pkgutil --expand-full "$gst_root/$GST_PKG" "$gst_root/expanded"
  mkdir -p "$gst_dir"
  for c in base-system-1.0 base-crypto gstreamer-1.0-core gstreamer-1.0-playback \
           gstreamer-1.0-codecs gstreamer-1.0-codecs-restricted gstreamer-1.0-codecs-gpl \
           gstreamer-1.0-codecs-gpl-restricted gstreamer-1.0-libav; do
    ditto "$gst_root/expanded/$c-$GST_VER-universal.pkg/Payload" "$gst_dir"
  done
fi
for f in lib/libgstvideo-1.0.0.dylib lib/gstreamer-1.0/libgstlibav.dylib libexec/gstreamer-1.0/gst-plugin-scanner; do
  [[ -e "$gst_dir/$f" ]] || die "GStreamer runtime incomplete: $f"
done

# --- 2. patched winegstreamer.dll --------------------------------------------
dll="$WORK_DIR/wine-11.0-build/dlls/winegstreamer/x86_64-windows/winegstreamer.dll"
if [[ -f "$dll" ]]; then
  step "Patched winegstreamer.dll already built"
else
  step "Installing build tools (mingw-w64, bison)"
  brew install --formula mingw-w64 bison
  src="$WORK_DIR/wine-11.0-src"
  if [[ ! -d "$src" ]]; then
    step "Fetching Wine 11.0 source"
    git clone --depth 1 --branch wine-11.0 https://github.com/wine-mirror/wine.git "$src"
  fi
  [[ "$(git -C "$src" rev-parse HEAD)" == "$WINE_COMMIT" ]] || die "unexpected Wine commit in $src"
  if git -C "$src" diff --quiet; then
    step "Applying patch"
    git -C "$src" apply --check "$REPO_DIR/patches/pukey-video.patch"
    git -C "$src" apply "$REPO_DIR/patches/pukey-video.patch"
  fi
  step "Building winegstreamer.dll (this takes a while)"
  mkdir -p "$WORK_DIR/wine-11.0-build"
  bp="$(brew --prefix)"
  ( cd "$WORK_DIR/wine-11.0-build" &&
    PATH="$bp/opt/bison/bin:$bp/bin:$PATH" CC='clang -arch x86_64' CXX='clang++ -arch x86_64' \
      "$src/configure" --host=x86_64-apple-darwin --enable-win64 --enable-winegstreamer \
      --without-x --without-freetype --without-gstreamer --disable-tests &&
    PATH="$bp/opt/bison/bin:$bp/bin:$PATH" make --jobs=4 dlls/winegstreamer/x86_64-windows/winegstreamer.dll )
  [[ -f "$dll" ]] || die "build finished but the DLL is missing"
fi

# --- 3. private Wine copy -----------------------------------------------------
private_wine="$WORK_DIR/private-wine-11.0"
if [[ ! -d "$private_wine" ]]; then
  step "Copying Whisky's Wine to $private_wine"
  ditto "$STOCK_WINE" "$private_wine"
fi
cp "$dll" "$private_wine/lib/wine/x86_64-windows/winegstreamer.dll"
[[ "$("$private_wine/bin/wine" --version)" == wine-11.0 ]] || die "private Wine does not run"

step "Done. Next: scripts/configure-video.sh"
