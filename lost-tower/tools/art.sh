#!/usr/bin/env bash
# Draws sprites with the Lua scripts, all jobs at the same time, then lets Godot import them.
#   bash tools/art.sh icons:set=bag icons:set=ground props:set=anvil level:level=floor3:part=wall hud
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
export LIMIT; ROOT=$(cygpath -m "$PWD" 2> /dev/null || pwd); export ROOT T0=$SECONDS
printf '%s\n' "$@" | xargs -P 12 -I{} bash -c '
	IFS=: read -r script a b c <<< "{}"; [ -e "art/scripts/$script.lua" ] || { echo "THERE IS NO art/scripts/$script.lua"; exit 0; }; args=(--script-param "root=$ROOT")
	for p in "$a" "$b" "$c"; do [ -n "$p" ] && args+=(--script-param "$p"); done
	timeout ${LIMIT:-175} "$ASEPRITE" -b "${args[@]}" --script "$ROOT/art/scripts/$script.lua" 2>&1 | sed "s|^|{}  |"'
# the pieces of the hero are joined by view/doll.gd, so Godot must keep them as plain images
for f in assets/hero/*/*.png; do
	if [ ! -e "$f.import" ] || grep -q 'importer="texture"' "$f.import"; then printf '[remap]\n\nimporter="image"\ntype="Image"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n' "$f" > "$f.import"; fi
done
LOG=$(timeout 100 "$GODOT" --headless --path . --import 2>&1) || echo "THE IMPORT FAILED"
grep -i error <<< "$LOG"
echo "drawn and imported in $((SECONDS - T0)) s"
