---
name: isometric-environment-art
description: Add buildings, props, trees, people or course pieces. Use for: building, prop, tree, ranch art.
---

# isometric-environment-art

**Status:** validated. **Tasks:** HOR-060 to 067, 085.

## Needs

- Tools: `tools/art/env.py`
- Input: Size in tiles and what the player must recognise

## Steps

1. Write a function in `env.py` that builds the scene in metres. One tile is 2 m. Centre the footprint on the origin.
2. Register it with both rotations. Rotation 1 swaps width and depth.
3. Put lit windows and lamps on the emission layer.
4. `python env.py <name>`, then `pipeline.py all <name>`.
5. Add a building row in `make_data.py` with `w`, `d`, cost and text.
6. Place it in game and walk a character around all four sides.

## Output

Body, shadow and emission PNGs, manifest entry.

## Quality gates

- Footprint matches the drawn base
- Walkers sort correctly
- Reads at 1x and at night

## When it goes wrong

| Sign | Fix |
|---|---|
| Walkers pop through a wall | Large sprites need a footprint in `RanchWorld.sprite` so they are cut into sorted columns |

## Verification

Used for 13 buildings and about 60 props.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
