---
name: lost-tower-boss
description: Make or change a boss of Lost Tower - its 3D model in Blender, its moves, the pixel art that Aseprite makes from it, and its attacks and mechanics. Use whenever the user asks for a new boss (all ten are built), a new attack or phase, says a boss is too simple, too easy or boring, wants another look or smoother movement for a big monster, or mentions Blender, 3D models or the Blender MCP.
---

# A boss: Blender, then Aseprite, then the game

The user's words: "the bosses are too simple". They want bosses with their own mechanics, and sprites that come from Blender models. Bosses 10 to 100 are the examples to copy.

## 1. Idea first

Write down before you build:
- one picture in one sentence ("a bishop who carries his bell on his back"). It must fit the ten floors before it.
- at least five attacks, each with another right answer (roll, block, parry, jump, come close, run).
- one thing this boss does to the room (webs, water, falling hams).
- one trap for the boss, which the player can force (she runs into the wall, he lies on dry stones). This is what players remember.
- what each phase adds.
- from floor 20 on: the **second life**. The user asked for it, like in Elden Ring. The boss dies, it gets silent, then it stands up with a new body, a new name and new blows (`fallen` and `rises` in `sim/enemy_sim.gd`, phase 4; the new body is `art/blender/NAME_again.py`, with help from `again.py`). It must be another fight, not the same one with more health.

## 2. Model and moves

`art/blender/kit.py` has the tools, `art/blender/abbot.py` (a person with a weapon) `captain.py` (many poses, cape, spinning blow) and `widow.py` (many legs) are the examples. A second look of the same boss is a file of a few lines that sets a switch and runs the first one (`captain_bare.py`). Everything is in game pixels: x is the front, z is up, (0,0,0) is the floor between the feet.

1. `ANIMS`: each move and how many drawings. `Figure(name, cell, foot, ANIMS)`.
2. `pose_of(...)`: from a few numbers (hip, shoulder, head, hands) to the place of every bone. The same function builds the model and moves it.
3. Materials: `mat(name, ramp)`. A ramp is a list of 6 or 7 colours in `art/scripts/from3d.lua`.
4. Shapes: `tube`, `ball`, `spikes`, `mesh`, each bound to a bone, or to a list of bones for cloth.
5. `move(anim, i, n)`: the pose of each drawing.

```
bash tools/boss.sh abbot look idle:0 strike:1 dead:12   # a few drawings, 3 times bigger, about 15 s: art/blender/out/abbot_look.png
bash tools/boss.sh abbot                                # everything, 1 to 2 minutes: run it in the background
bash tools/boss.sh abbot blend                          # art/blender/abbot.blend, to open in Blender
bash tools/boss.sh abbot pixels                         # only the pixel art again, after a change of colours
bash tools/boss.sh abbot json                           # only view/boss_anims.gd again
```

Look at 9 drawings of different moves before you render all of them. What went wrong before: things below the floor (the cell cuts them off), a ring of a tube whose two radii (side, up) are swapped, cloth that stretches into spikes because a bone does not turn with the body, a face too dark to read, thin parts seen from their edge (turn them to the camera).

`tools/blender_mcp/` connects Claude to the user's open Blender (server `blender` in `.mcp.json`). Use it when the user works on a model too: ask for `status` first, and never change a file they have open without asking.

**The level of detail the user wants ("like a Triple A"): `art/blender/king_again.py`.** A big person starts from `giant.py` (skeleton, cape, mantle, skirt, fire). Use from the kit: `F.shell` (armor plates with a rim, not tubes), `F.sheet` (cloth made new for each drawing, it never stretches), `F.hot` with `F.warm` (cracks that glow more in some drawings), and in `mat`: `etch` and `crack` (lines), `edge` (lit edges of plates), `inner` (the dark inside of cloth), `shine`. Places are Blender models too: `masonry.py` lays stones, `floor100_wall.py` is the example.

- A boss must fit the light and colours of its place: look at it in the game before you call it done. The first Death King was thrown away because it did not.
- Do not hang torn cloth on an older model to save it: start again from the skeleton.
- Two hands on a shaft: a closed fist, never the open claw.
- A big second body is loaded before the fight (`main.sheet(...)`), or the game stops for a moment when it gets up.

## 3. Rules

`sim/<name>_sim.gd`, see the skill `lost-tower-monster`. Things that stay in the room get their own file (`sim/webs.gd`) and must be in `fingerprint()`. Flying things are kinds of `shots` in `sim/world_sim.gd`. "Held" is one state of the hero (`tie_up`, `caught` in `sim/player_sim.gd`).

## 4. Into the game

`view/boss_view.gd` chooses the drawing for each state, draws what flies and what lies on the floor, and plays the sounds of new events. `lamp()` gives the place of a light or a mouth in each drawing, if the model sets `F.lamp`.

## 5. Prove it

- `tests/run_tests.gd`, part `bosses`: each attack hits who does nothing, and does not hit who gives the right answer. The trap works. The same buttons give the same fight.
- `tests/screens.gd`: a picture of each move, then look at them.
- Balance with `floorN`, `styleNroll`, `styleNparry`, `weakN`: the test player should win about 12 to 20 of 24, and lose with the gear of six floors earlier. New mechanics often make a boss EASIER, because it spends time on tricks: measure again.
