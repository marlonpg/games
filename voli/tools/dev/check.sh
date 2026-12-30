#!/bin/sh
# Parses every script in parallel and prints only real errors.
cd "$(dirname "$0")/../.." || exit 1
if [ -z "$GODOT" ]; then for f in "$(cygpath "$LOCALAPPDATA")"/Microsoft/WinGet/Packages/GodotEngine*/Godot*console.exe; do GODOT=$f; done; fi
"$GODOT" --headless --path . --import > /dev/null 2>&1
for f in scripts/*.gd tools/dev/*.gd; do ( timeout 30 "$GODOT" --headless --path . --check-only -s "$f" 2>&1 | grep -A1 "Parse Error" | grep -v "^--" | grep -vE "Could not (resolve|parse) (global )?class" ) & done; wait
