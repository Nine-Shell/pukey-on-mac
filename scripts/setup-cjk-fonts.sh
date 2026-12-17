#!/bin/zsh
# Optional: fix "tofu" (□□□) Japanese text in Windows Steam inside a Whisky bottle.
# Copies macOS's Hiragino Kaku Gothic W3 into the bottle (it stays on this Mac) and maps the
# fonts Windows apps ask for to it:
#   - HKCU\Software\Wine\Fonts\Replacements   (used by DirectWrite - Steam's UI needs this one)
#   - HKLM\...\FontSubstitutes / FontLink\SystemLink   (GDI)
# Usage: zsh setup-cjk-fonts.sh "Bottle Name"     (quit Steam in that bottle first)

set -eu

name=${1:-}
[[ -n "$name" ]] || { print -u2 'usage: setup-cjk-fonts.sh "Bottle Name"'; exit 1; }
BOTTLES_ROOT="$HOME/Library/Containers/com.franke.Whisky/Bottles"
WINE="$HOME/Library/Application Support/com.franke.Whisky/Libraries/Wine/bin/wine"
FONT="/System/Library/Fonts/ヒラギノ角ゴシック W3.ttc"

bottle=""
for m in "$BOTTLES_ROOT"/*/Metadata.plist; do
  [[ "$(plutil -extract info.name raw "$m" 2>/dev/null)" == "$name" ]] && bottle=${m:h}
done
[[ -n "$bottle" ]] || { print -u2 "bottle not found: $name"; exit 1; }
[[ -f "$FONT" ]] || { print -u2 "font not found: $FONT"; exit 1; }

backup="$HOME/Games/backup/$(date +%Y%m%d-%H%M%S)-${bottle:t}"
mkdir -p "$backup"; cp "$bottle"/*.reg "$backup/"
print -r -- "registry backup: $backup"

cp "$FONT" "$bottle/drive_c/windows/Fonts/hiragino-w3.ttc"

export WINEPREFIX="$bottle" WINEDEBUG=-all
reg() { "$WINE" reg add "$@" /f >/dev/null; }
F='Hiragino Kaku Gothic ProN'
reg 'HKLM\Software\Microsoft\Windows NT\CurrentVersion\Fonts' /v "$F (TrueType)" /t REG_SZ /d hiragino-w3.ttc
for n in "MS Gothic" "MS PGothic" "MS UI Gothic" "Meiryo" "Meiryo UI" "Yu Gothic" "Yu Gothic UI"; do
  reg 'HKLM\Software\Microsoft\Windows NT\CurrentVersion\FontSubstitutes' /v "$n" /t REG_SZ /d "$F"
done
for n in "Segoe UI" "Tahoma" "Arial" "Microsoft Sans Serif" "Lucida Sans Unicode" "Motiva Sans"; do
  reg 'HKLM\Software\Microsoft\Windows NT\CurrentVersion\FontLink\SystemLink' /v "$n" /t REG_MULTI_SZ /d "hiragino-w3.ttc,$F"
done
for n in "Noto Sans CJK JP" "Noto Sans CJK SC" "Noto Sans CJK TC" "Meiryo" "Meiryo UI" "Yu Gothic" "Yu Gothic UI" "MS Gothic" "MS PGothic" "MS UI Gothic"; do
  reg 'HKCU\Software\Wine\Fonts\Replacements' /v "$n" /t REG_MULTI_SZ /d "$F\\0Hiragino Sans\\0$F W3\\0Hiragino Sans W3"
done
"$WINE" reg query 'HKCU\Software\Wine\Fonts\Replacements' /v "Noto Sans CJK JP"
print -r -- "Done. Start Steam again to see the change."
