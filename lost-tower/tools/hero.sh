#!/usr/bin/env bash
# Test characters in the save of the game. The game must be closed (the Godot editor may stay open).
#   bash tools/hero.sh list
#   bash tools/hero.sh new name=Reaper [cls=knight|mage floor=60 level=240 plus=15 weapon=scythe weapon2=sickle coins=200000 jewels=30]
#   bash tools/hero.sh refill name=Reaper [same options]     new level, gear and bag for one that exists. What it had goes to the vault (drop=1 throws it away)
# TRY=1 works on a copy only. LOOK=1 also puts pictures in shots/hero_*.png. SAVE=file uses another save.
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
SAVE=${SAVE:-$(cygpath -m "$APPDATA")/Godot/app_userdata/Lost Tower/save.json}
work=$(cygpath -m "$(mktemp -d)"); trap 'rm -rf "$work"' EXIT
playing() { powershell -NoProfile -Command "if (Get-Process | Where-Object { \$_.MainWindowTitle -match '^Lost Tower( \(DEBUG\))?\$' }) { exit 1 }" || { echo "FAILED: the game is open and would write over this. Close it first."; exit 1; }; }
[ -e "$SAVE" ] && cp "$SAVE" "$work/save.json" && cp "$SAVE" "$work/before.json"
"$GODOT" --headless --audio-driver Dummy --path . -s tools/make_hero.gd -- "$work/save.json" "${@:-list}" 2>&1 | grep -v "^Godot\|^$" | tee "$work/log"
[ "${PIPESTATUS[0]}" = 0 ] && ! grep -q "FAILED\|SCRIPT ERROR" "$work/log" || exit 1
case "$1" in new | refill) ;; *) exit 0 ;; esac
if [ -n "$LOOK" ]; then
	mkdir -p shots; cp "$work/save.json" "$work/look.json"
	timeout 100 "$GODOT" --audio-driver Dummy --path . -s tools/look_hero.gd -- "$work/look.json" 2>&1 | grep "ERROR: [^0-9]\|shots/"
fi
[ -n "$TRY" ] && { echo "Only tried. The save is as it was."; exit 0; }
playing
if [ -e "$SAVE" ]; then
	cmp -s "$SAVE" "$work/before.json" || { echo "FAILED: the save changed in the meantime. Run it again."; exit 1; }
	keep="${SAVE%.json}_before_$(date +%Y%m%d_%H%M%S).json"; cp "$SAVE" "$keep" || exit 1
	echo "Copy of the old save: $keep"
fi
cp "$work/save.json" "$SAVE.new" && mv "$SAVE.new" "$SAVE" && echo "Saved."
