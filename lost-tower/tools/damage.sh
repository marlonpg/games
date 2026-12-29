#!/usr/bin/env bash
# What hurts the test hero on a floor, and where it dies:  bash tools/damage.sh 21 22 23
cd "$(dirname "$0")/.." || exit 1; . tools/env.sh
for i in "$@"; do timeout 100 "$GODOT" --headless --audio-driver Dummy --path . -s tests/damage.gd -- $i 2>&1 | grep "^floor\|ERROR\|at:" | head -6 & done; wait
