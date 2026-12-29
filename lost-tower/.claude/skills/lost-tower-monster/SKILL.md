---
name: lost-tower-monster
description: Add or change a monster, an Elite, a boss or a floor in Lost Tower, with rules, art, sounds and tests. Use whenever the user asks for a new enemy, attack, boss phase or floor, for anything from docs/ZONE_2_PLAN.md to docs/ZONE_10_PLAN.md (floors 11 to 100), later zones, or says that a fight is too easy, too hard or unfair.
---

# A new monster or floor

Read its plan first: `docs/ZONE_2_PLAN.md` for floors 11 to 20, `docs/ZONE_3_PLAN.md` for 21 to 30, `ZONE_4_PLAN.md` for 31 to 40, `ZONE_5_PLAN.md` for 41 to 50, `ZONE_6_PLAN.md` for 51 to 60, `ZONE_7_PLAN.md` for 61 to 70, `ZONE_8_PLAN.md` for 71 to 80, `ZONE_9_PLAN.md` for 81 to 90, `ZONE_10_PLAN.md` for 91 to 100 (write one like it for a new zone first), `docs/GAME_DESIGN.md` for the rules of combat. Then build in this order, so that each step can be tried before the next one.

A boss gets its body from Blender: use the skill `lost-tower-boss` too.

## 1. Rules (no graphics)

- `sim/<name>_sim.gd` extends `enemy_sim.gd`. `cook_sim.gd` is the shared base with a table of attacks, `butcher_sim.gd` the best example to copy, `gristle_sim.gd` the best boss. Only use `world.rng` for chance and count in ticks: a server must get the same result.
- Register it: `KINDS` in `sim/world_sim.gd` (and the list of random Elites), `SPECIES`, `BOSSES` (name, words, robber, unique item), `DROPS`, `DROP_CHANCE` in `sim/rules.gd`.
- **Fair fights.** Every attack has a clear preparation, a hit and a pause in which you can hit back. A white flash means "can be parried", a red one "cannot". The flash follows the real hit: `contact_in()` for white, `danger_in()` for red. When you change a time, change it in one place that both use.
- `max_hp` and `dmg` in the monster file are its final numbers: no floor changes them.
- An Elite is made from the same file: `power` 2 to 5, with something new from 3.

- Things of the floor itself (water, grease, fire, ovens, rails) are not monsters: `sim/heat.gd`, `sim/siege.gd`, `sim/glass.gd`, `sim/garden.gd`, `sim/forge.gd` and `sim/library.gd` are examples, each with its own view (`view/glass_view.gd`). They must be in `fingerprint()`.

## 2. Floor

**No pattern may repeat.** The owner does not want to see the same row of platforms or the same stairs on two floors. Many floors may have platforms, stairs or jumps, but each in its own shape. So the stones of every main hall are written by hand in `sim/halls.gd`, one line for each floor, and `run_tests.gd shapes` compares all floors with each other. Also give every zone new ways of going up, down and across (zone 7: chain lifts and belts, zone 8: rolling ladders, book steps, the whirl, the wave) and do not use a wing in the same shape twice.

`sim/level_data.gd`: who waits there and what stands around. The owner's rule for every floor: the same monster keeps the same health and damage on every floor. A floor is harder than the one before because it has many more monsters, or a new and stronger kind. Ten floors are about one boss: show its signs from the first floor, closer each time (tables in both documents). Every floor has its own place, its own fight and one thing to remember. A new thing comes alone first, then with others. Every zone needs its own terrain: long floors and tall ones, made of wings (`sim/wings.gd`, `sim/terrain.gd`) with a font after each. The test player follows the `route` of a wing. Then run `tools/export_levels.gd` and draw the floor.

## 3. Look and sound

- Art: skill `lost-tower-art`. A sheet has walk 10, windup 8, strike 4, recover 6, hurt 3, dead 7, special 4, idle 6, for `kind=small` and `kind=elite`. `art/scripts/courtiers.lua` draws four monsters of one zone with one set of poses: the fastest way. The things on the wall of a zone are one module for `level.lua` (`mirrors.lua`, `forge.lua`, `library.lua`).
- `view/main.gd`: the sprite table, `BLOOD`, the choice of the drawing for each state, and the hit sound.
- Sound: skill `lost-tower-sound`. It needs at least a voice before the attack, a hit and a death. Look first if the name is taken: a second function with the same name replaces the older sound without a word.

## 4. Prove it

- `tests/run_tests.gd`: add it to the parry list and its red attacks to the red flash list. `tests/bot.gd` must be able to fight it.
- The bot must win almost always against 2x, and have a hard time against 5x. Every floor must be possible with each style (roll, block, parry).
- A hero with the gear of six floors earlier must lose (`weakN`): the player must become stronger to climb. New gear also needs a level and points: a hero with `by_then(floor)` must be able to wear it. Put the new numbers into `kit()`, `gear()` and `staff()` (the mage: part `mageN`) of `tests/run_tests.gd`.
- `tests/bot.gd` is a player of middle skill. If you make it smarter, all floors become easier in the tests, so change it only where it is plainly stupid.
- Add the new parts to `tests/run_all.sh`.
- A monster of zones 1 to 9 also comes back as a green ghost on floors 91 to 99 (`sim/court.gd`, `view/ghost.gdshader`): after a change to it, run `hauntNN` and `throneNN` of its zone (90 + zone) too.
- `tests/screens.gd`: pictures of each attack (parts `holy_...`, `hymn81` are the newest examples). Ask `flat(near)` for an open place, never write a fixed x: a new layout would break it. Then the skill `lost-tower-check`, with the whole suite at the end.
