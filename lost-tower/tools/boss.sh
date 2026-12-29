#!/usr/bin/env bash
# A boss from its 3D model to the game: Blender renders each pose, Aseprite makes the pixel art, Godot imports it.
#   bash tools/boss.sh widow                      everything (also writes view/boss_anims.gd)
#   bash tools/boss.sh widow look roar:5 idle:0   only these drawings, 3 times bigger: art/blender/out/widow_look.png
#   bash tools/boss.sh widow json                 only view/boss_anims.gd again
#   bash tools/boss.sh widow pixels               only Aseprite and Godot again, from the pictures Blender made last time
#   bash tools/boss.sh widow blend                writes art/blender/widow.blend, with the skeleton and all moves on the timeline
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
ROOT=$(cygpath -m "$PWD" 2> /dev/null || pwd); BLENDER=${BLENDER_EXE:-"/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"}; N=$1; shift; T0=$SECONDS; O=art/blender/out; mkdir -p $O
B() { timeout 900 "$BLENDER" -b --factory-startup --python-exit-code 1 --python "$ROOT/art/blender/$N.py" -- "$@" > $O/$N.${1//\//_}.log 2>&1 || { echo "BLENDER FAILED: $*"; grep -v "^Saved\|^Time\|^$" $O/$N.${1//\//_}.log | tail -15; return 1; }; }
if [ "$1" = blend ]; then B blend; echo "art/blender/$N.blend"; exit; fi
if [ "$1" = look ]; then rm -f $O/${N}_1*.png; B "$@" || exit 1; "$ASEPRITE" -b --script-param "root=$ROOT" --script-param name=$N --script-param look=1 --script "$ROOT/art/scripts/from3d.lua"; echo "$O/${N}_look.png in $((SECONDS - T0)) s"; exit; fi
if [ "$1" = json ]; then B json || exit 1; else
if [ "$1" != pixels ]; then rm -f $O/${N}_[0-9]*.png
W=6; P=(); for i in $(seq 0 $((W - 1))); do B $i/$W & P+=($!); done; for p in "${P[@]}"; do wait $p || BAD=1; done; [ -n "$BAD" ] && exit 1
echo "rendered in $((SECONDS - T0)) s"; fi
"$ASEPRITE" -b --script-param "root=$ROOT" --script-param name=$N --script "$ROOT/art/scripts/from3d.lua" || exit 1
fi
python - <<'P'
import glob, json, os
# where every move starts in its sheet, for the game
old = {}
p = "view/boss_anims.gd"
if os.path.exists(p):
    for l in open(p, encoding="utf8"):
        if l.startswith('\t"'): old[l.split('"')[1]] = l
for f in glob.glob("art/blender/out/*.json"):
    d = json.load(open(f)); n = os.path.basename(f)[:-5]
    if d["look"]: continue
    old[n] = '\t"%s": {"cols": %d, "rows": %d, "foot": Vector2(%d, %d), %s},\n' % (n, d["cols"], -(-d["count"] // d["cols"]), *d["foot"], ", ".join(['"%s": [%d, %d]' % tuple(a) for a in d["anims"]] + (['"lights": %s' % json.dumps(d["lights"], separators=(",", ":"))] if d.get("lights") else [])))
open(p, "w", encoding="utf8", newline="\n").write("## Written by tools/boss.sh: for each boss made in Blender, its sheet and where each move starts: [first drawing, how many].\nconst OF := {\n" + "".join(old[k] for k in sorted(old)) + "}\n")
P
[ "$1" = json ] && exit
LOG=$(timeout 100 "$GODOT" --headless --path . --import 2>&1) || echo "THE IMPORT FAILED"; grep -i error <<< "$LOG"
echo "$N is in the game after $((SECONDS - T0)) s"
