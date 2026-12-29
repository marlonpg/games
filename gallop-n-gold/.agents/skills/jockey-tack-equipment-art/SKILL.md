---
name: jockey-tack-equipment-art
description: Add tack, silks or rider parts that fit every breed. Use for: saddle, bridle, silks, jockey.
---

# jockey-tack-equipment-art

**Status:** validated. **Tasks:** HOR-050 to 057.

## Needs

- Tools: `horse.py` (`tack`, `rider`), `bake_horse.py`, `game/core/art.gd`
- Input: What it is, where it sits, which material slot

## Steps

1. Model the part on the rig bones so it follows the horse.
2. Give it a material id. Colours come from the ramp row, not the bake.
3. Bake to the `tack` or `rider` layer.
4. Add the item in `make_data.py` with a `slot` and `color`.
5. For a silk pattern extend `horse.gdshader` and `UI.Silk` together.
6. Check on the widest and the narrowest breed.

## Output

Layer in all race sheets, item row, icon.

## Quality gates

- No gap or clipping in 16 gallop frames
- No stat effect
- Pattern matches between jockey and swatch

## When it goes wrong

| Sign | Fix |
|---|---|
| Part vanishes on wide horses | Scale its offset by the barrel |

## Verification

Used for the saddle, cloth, bridle and 10 silk patterns.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
