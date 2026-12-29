---
name: horse-breed-sprite-production
description: Add or change a breed, coat or marking. Use for: new breed, coat, marking, foal.
---

# horse-breed-sprite-production

**Status:** validated. **Tasks:** HOR-022 to 026 and later breeds.

## Needs

- Tools: `tools/art/horse.py`, `bake_all.py`, `tools/make_data.py`
- Input: Sourced build notes for the breed

## Steps

1. Add a row to `BREEDS` in `horse.py`: scale, length, barrel, hind, chest, neck, arch, head, dish, leg, bone, mane, tail, tail set.
2. Preview beside two other breeds: `python preview.py out.png thoroughbred,<new> gallop_l 12 2`.
3. The silhouette alone must tell them apart. Adjust proportions, not colour.
4. Add stats, gene odds and text in `make_data.py`, then run it.
5. Bake `race`, `ranch` and `portrait` for the breed, then export and validate.
6. For a coat, add body, points and mane ramps in `make_data.py`. No bake is needed.

## Output

Three sheets per breed, one data row.

## Quality gates

- Recognisable as a black silhouette
- Tack fits the barrel
- Every gait and direction present (tested)

## When it goes wrong

| Sign | Fix |
|---|---|
| Saddle cloth hidden | Widen `cw`, it follows the barrel |
| Coat reads flat | Shadow step needs a cooler hue, not just a darker one |

## Verification

Used for 7 breeds and the foal.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
