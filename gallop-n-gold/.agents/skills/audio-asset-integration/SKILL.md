---
name: audio-asset-integration
description: Add music, effects or ambience. Use for: sound, music, ambience, hooves.
---

# audio-asset-integration

**Status:** draft. **Tasks:** HOR-130 to 132.

## Needs

- Tools: `tools/audio/synth.py`, `game/core/audio.gd`
- Input: Where it plays and whether it loops

## Steps

1. Write it in `synth.py` with a fixed seed. If you use a recording, record its licence first.
2. Run the script. It also updates `provenance.json`.
3. Play it with `Audio.sfx`, `play_music` or `ambience`. Loops are set in code.
4. Hoof sounds fire on `RaceHorse.hoof`, never on a timer.
5. Listen beside three other sounds at default volume.

## Output

WAV, provenance row, call site.

## Quality gates

- The name test passes
- No click at the loop point
- Volume follows the right slider

## When it goes wrong

| Sign | Fix |
|---|---|
| Loop clicks | Cross-fade the tail into the head |

## Verification

Used for 8 music pieces, 33 effects and 6 ambiences. Mix not yet judged by ear.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
