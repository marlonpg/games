#!/usr/bin/env bash
# Makes the sounds and the music of the game. bash tools/sounds.sh [effects|music|all] [names...]
#   bash tools/sounds.sh effects coin gate     only these two
#   bash tools/sounds.sh music village         only this piece
#   bash tools/sounds.sh look out.png sounds   measures them and draws what they look like (or: look out.png music)
#   bash tools/sounds.sh tune                  is every instrument on the right note?
# The result is in assets/sounds and assets/music. Godot must import them after that.
cd "$(dirname "$0")/.." || exit 1
LIB=tools/pylib # the library that writes .ogg files, only for these scripts
PY=${PYTHON:-python}
if ! PYTHONPATH=$LIB $PY -c "import soundfile" 2> /dev/null; then $PY -m pip install --quiet --target $LIB --no-deps soundfile cffi pycparser && touch $LIB/.gdignore; fi
export PYTHONPATH=$LIB OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
WHAT=${1:-all}; shift
if [ "$WHAT" = tune ]; then exec $PY art/sounds/tune.py; fi
if [ "$WHAT" = look ]; then exec $PY art/sounds/look.py "$@"; fi
if [ "$WHAT" != music ]; then
	if [ $# -gt 0 ]; then $PY art/sounds/effects.py "$@"; else for i in 1 2 3 4 5 6 7 8; do $PY art/sounds/effects.py $i/8 & done; wait; fi
fi
if [ "$WHAT" != effects ]; then
	for m in ${@:-$($PY art/sounds/music.py list)}; do $PY art/sounds/music.py $m & done; wait
fi
