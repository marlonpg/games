---
name: lost-tower-art
description: Draw or change any picture of Lost Tower (hero, gear, weapons, monsters, items, icons, Village, tower, floors, interface) with the Aseprite Lua scripts. Use whenever the user asks for new art, an animation, a new look, darker or brighter places, more detail, or sends a reference picture, and whenever a new item, monster or floor needs a drawing.
---

# Draw for Lost Tower

Every picture is made by a Lua script in `art/scripts/`, so it can be changed and drawn again. Do not paint over a `.png` by hand: the next run would lose it.

## Steps

1. Look at the reference in `concept/` first (`style_reference.png`, or the one for this subject).
2. Change the script. Its options are in its first lines. `solid.lua` draws round forms with light, and makes the light map (`_n.png`). `gear.lua` has the shapes of gear and jewels, `kit.lua` small helpers.
3. Draw and import. Many jobs run at the same time:
   ```
   bash tools/art.sh icons:set=bag icons:set=ground hero:weapon=sword level:level=floor3:part=wall
   ```
4. See it **in the game**, not only as a file, because the light and `view/mood.gdshader` change it a lot: use the `lost-tower-check` skill.

| Subject | Jobs |
|---|---|
| hero and gear on the body | `hero:weapon=X`, once for each weapon in `Rules.WEAPONS` (for old weapons add `:only=helm_x,armor_y` with the new pieces: 20 seconds instead of 100; for a whole new weapon put `LIMIT=560` before the command), **and `hero:weapon=back`**: on a ladder he is seen from behind (one set for all weapons). A new helm also needs a shape in `G.nape` (`gear.lua`). Look with `tools/play.sh ladder` |
| items | `icons:set=bag`, `icons:set=ground` |
| monsters | `guard:kind=small`, `guard:kind=elite` (also rat, spiders, villager, warrior, wretch, ...). `kitchen:who=butcher:kind=small` for the cooks, `hound:kind=small` |
| bosses | made in Blender: skill `lost-tower-boss` |
| what bosses throw and leave | `web`, `soul`, `cook_things`, `widow:kind=egg`, `widow:kind=wave` |
| plants, fungi, hedges, beds | Blender: `art/blender/garden_things.py` through `tools/boss.sh garden_things`. Dust: `dust` |
| wings (parts of a floor that go up, down, outside) | `wing:level=floorN:part=wall:index=1` and `part=ground`, for each wing, `terrain` for ladders, slabs, fonts and stairs |
| fire and grease | `heat:set=things`, `heat:set=flames`, `heat:set=grease` |
| floors | `level:level=floorN:part=wall` and `part=ground`. After a layout change first run `tools/export_levels.gd`. The things on the walls of a zone are one module: `larder.lua`, `mirrors.lua`, `gardens.lua`, `forge.lua`, `library.lua` |
| Village | `village:part=smith` and the other parts, `people:who=smith`, `tower:part=0` ... `13`, `forest:part=near0`, `outdoor:layer=sky` |
| interface | `hud` (a new weapon or shield needs a small icon: the list is in `hud.lua` AND `view/frames.gd`, in the same order), `props:set=symbols`, `props:set=anvil` |

## What the user wants (learned from their answers)

- **Never flat.** 6 to 9 tones for each material, light from one side, shadows that fall on the things behind.
- **Lean, like Dark Souls.** Small helm, long legs, thin arms. "FAT" was the first complaint.
- **Dark and cold, few lights.** Grey-blue mist, almost black stone. Far from a fire it is almost black, but the hero and the monsters can always be seen. Not purple, not bright.
- **A wall can only take a few lights at once,** and switched-off ones count too. Make every light with `main._light()`: it switches off what is dark or off the screen. A fire always has something that holds it (a torch, a hearth, the iron fire bowl).
- **Everything makes sense.** Stairs lead somewhere, things stand on the ground, walls carry roofs. No boards with names.
- **Gear is never part of the body.** Each item is its own layer, so any item fits any hero.
- **The tower is huge.** Never show it whole, never draw its top (storm clouds hide it), no plain yellow slit windows, no lit windows at its foot.
- **Blender where it looks better.** The user loves the bosses made that way: use it for beasts, monsters and big plants too.
- **Fluid.** Enough drawings between the poses: get ready, strike, come back.

## What blocks the way must be clear at once

The owner could not see which bookcases of floor 74 were solid: the same bookcases were painted on the wall behind them. So a solid thing never has the same shape and colour as the wall behind it. Give it a paler frame, a heavy top edge and a shadow on the wall (`K.stands` in `library.lua`, `Q.kind == "stacks"` in `wing.lua`), and keep the wall behind it plain. Check from below, in the dark, away from the torches: `tools/play.sh stacks74 stacks78`.
