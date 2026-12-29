---
name: sprite-export-and-validation
description: Export sheets, write the manifest and block broken art. Use for: export, sprite sheet, manifest, validate.
---

# sprite-export-and-validation

**Status:** validated. **Tasks:** Every sprite delivery.

## Needs

- Tools: `tools/art/pipeline.py`
- Input: Packed `.aseprite` files

## Steps

1. `python tools/art/pipeline.py all <filter>` for a batch, no filter before a release.
2. Read every reported line. Do not raise a tolerance to pass.
3. Run Godot with `--headless --import`, then `sh tools/test.sh`.

## Output

PNGs in `assets/art/exports`, `assets/art/manifests/sprites.json`.

## Quality gates

- Prints VALID
- No frame touches the canvas edge
- Clip frame counts match

## When it goes wrong

| Sign | Fix |
|---|---|
| "touches the canvas edge" | Enlarge the canvas and move the origin together in `bake_all.py`, then rebake that view |
| Old art shows in game | Import was not run |

## Verification

Caught clipped heads on north-facing ranch horses before release.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
