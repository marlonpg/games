#!/usr/bin/env bash
# Plays parts of the game by itself, at the same time, and puts pictures in shots/.  bash tools/play.sh village jewels
# Parts: village walk door ladder arms rungs items jewels menus loot floor elite death tower tour foes bones boss moves stairs garden gardener halls6 forge_striker forge_rest halls7a iron62..70 smith smith_more book_scribe book_rest halls8a ink71..80 stacks74 stacks78 archivist archivist_more holy_bishop holy_rest halls9a hymn81..90 choir90 choir90_more again20..90 wing12..89 (light measures speed: run it alone)
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
for p in "$@"; do timeout 100 "$GODOT" --audio-driver Dummy --path . -s tests/screens.gd -- "$p" 2>&1 | grep -v "^Godot\|^OpenGL\|^$\|resources still in use at exit\|core/io/resource.cpp" | sed "s|^|$p: |" & done; wait
