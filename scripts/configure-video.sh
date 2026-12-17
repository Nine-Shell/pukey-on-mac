#!/bin/zsh
# Write the game's video output settings (Engine.ini) and make the file read-only.
# The game must have been started once from Steam (so its config folder exists) and be closed now.
# A backup of the Saved folder is made first.
# Setting taken from step 6 of https://zenn.dev/kentoo1/articles/0f1d40277a808f (thanks, kentoo1).

set -eu

APP_ID=4150720
WORK_DIR=${PUKEY_WORK_DIR:-$HOME/Games/pukey-on-mac}
BOTTLES_ROOT="$HOME/Library/Containers/com.franke.Whisky/Bottles"
die() { print -u2 -r -- "error: $*"; exit 1; }

pgrep -f 'PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping' >/dev/null && die "quit the game first"

manifest=$(find "$BOTTLES_ROOT" -maxdepth 6 -name "appmanifest_${APP_ID}.acf" -print -quit 2>/dev/null) || true
[[ -n "$manifest" ]] || die "game not found in any Whisky bottle"
bottle=${manifest%%/drive_c/*}

cfg=$(find "$bottle/drive_c/users" -path '*/PUKEY_GODDESS_SHOT_TRICK/Saved/Config/Windows' -type d -print -quit)
[[ -n "$cfg" ]] || die "config folder not found - start the game once from Steam, then quit it"
saved=${cfg%/Config/Windows}

backup="$WORK_DIR/backup/Saved-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
ditto "$saved" "$backup"
print -r -- "backup: $backup"

ini="$cfg/Engine.ini"
[[ -e "$ini" ]] && chmod u+w "$ini"
python3 -I - "$ini" <<'PY'
import sys, os, re
path = sys.argv[1]
want = {"Electra.Win.H264UseOldOutputPath": "1", "Electra.Win.H265UseOldOutputPath": "1"}
text = open(path, encoding="utf-8-sig").read() if os.path.exists(path) else ""
lines = text.splitlines()
out, in_sys, seen_sys, done = [], False, False, set()
for line in lines:
    s = line.strip()
    if s.startswith("["):
        if in_sys:
            out += [f"{k}={v}" for k, v in want.items() if k not in done]; done |= set(want)
        in_sys = (s == "[SystemSettings]"); seen_sys |= in_sys
        out.append(line); continue
    key = s.split("=", 1)[0]
    if in_sys and key in want:
        out.append(f"{key}={want[key]}"); done.add(key); continue
    out.append(line)
if in_sys:
    out += [f"{k}={v}" for k, v in want.items() if k not in done]; done |= set(want)
if not seen_sys:
    out += ([""] if out else []) + ["[SystemSettings]"] + [f"{k}={v}" for k, v in want.items()]
open(path, "w", encoding="utf-8", newline="\r\n").write("\n".join(out) + "\n")
PY
chmod a-w "$ini"
print -r -- "written (read-only): $ini"
cat "$ini"
