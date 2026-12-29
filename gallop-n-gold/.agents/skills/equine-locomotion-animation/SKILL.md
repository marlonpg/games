---
name: equine-locomotion-animation
description: Make or revise a gait that is correct and reads well. Use for: gait, gallop, canter, trot, walk, footfall.
---

# equine-locomotion-animation

**Status:** validated by the developer, specialist review pending. **Tasks:** HOR-030 to 041, 131.

## Needs

- Tools: `tools/art/horse.py`, [timing sheet](../../../docs/research/locomotion.md), [review list](../../../docs/qa/animation-review.md)
- Input: Footfall order, stance share, stride length

## Steps

1. Set `GAITS`: frames, stride, duty, touchdown per limb.
2. Shape the swing with `SWING_H` and `SWING_F` keys (u, x, height, hoof angle). Study pose order from references; never trace.
3. Render 12 poses in a strip and compare with the reference pose by pose: gathered, reach, hind support, fore support, push-off.
4. Check at game scale and in motion before baking all breeds.
5. Bake one breed, review, then the rest.
6. Hoof sounds use `RaceHorse.CONTACT`. Keep it equal to the touchdown phases.

## Output

Updated rig, contact sheet, filled review list.

## Quality gates

- All critical rows pass
- Phase follows distance
- Rider back stays level

## When it goes wrong

| Sign | Fix |
|---|---|
| Legs look stiff | Fetlock and hoof need their own angle keys, and the pelvis must rotate |
| Looks like floating | Suspension is too long or the legs are not gathered |

## Verification

Gallop rebuilt once after owner review, then reused for canter and trot.

## History

- 2026-12-25: first version, written from the work on 0.1.0.
