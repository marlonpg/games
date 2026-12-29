#!/bin/sh
# Runs the headless suite in 4 parallel shards. GODOT=path/to/godot sh tools/test.sh
G="${GODOT:-godot}"; cd "$(dirname "$0")/.."; T=$(mktemp -d); r=0
for i in 0 1 2 3; do timeout 90 "$G" --headless --path . -s game/tests/run_tests.gd -- $i/4 > $T/$i 2>&1 & eval p$i=$!; done
for i in 0 1 2 3; do eval wait \$p$i || r=1; grep -vE "^$|^Godot Engine" $T/$i; done
[ $r = 0 ] && echo "ALL PASSED" || echo "FAILURES"; exit $r
