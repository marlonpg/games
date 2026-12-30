#!/bin/sh
# Four independent matches at once. sims.sh <rallies>
cd "$(dirname "$0")/../.." || exit 1
T=$(mktemp -d); for s in 1 2 3 4; do python tools/dev/run.py 55 --headless -s tools/dev/sim.gd -- "${1:-25}" $s > "$T/$s" 2>&1 & done; wait; cat "$T"/?
