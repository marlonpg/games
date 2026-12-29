---
name: lost-tower-check
description: Test Lost Tower and look at the result with your own eyes. Use after every change to the game's code, art, sounds, numbers or levels, and whenever the user asks to test, check, play, take pictures of the game, measure the speed, or says something looks wrong or broken, even if they do not say "test".
---

# Check Lost Tower

The user judges the game by its look and feel. A passed test does not show that a picture is good, so always do both: run the checks AND open the pictures.

## While you work: only what you changed

```
bash tools/play.sh village jewels          # plays these parts at the same time, pictures go to shots/
source tools/env.sh; "$GODOT" --headless --audio-driver Dummy --path . -s tests/run_tests.gd -- items
```

| You changed | Run |
|---|---|
| fighting, monsters | `run_tests.gd` combat, weapons, then `spider`/`rat`/`villager`/`guard`; play foes, moves, boss |
| numbers of floors | `run_tests.gd` floorN, styleNroll, styleNparry, mageN, weakN (gear of 6 floors earlier must NOT be enough) |
| bosses | `run_tests.gd` bosses, floor10, floor20, floor30; play widow, souls, cleaver, boss, abbot, gristle |
| water, tide | play water, deep, eels, tide, choir, abbot, abbot_fight |
| grease, fire, ovens, meat rail | `run_tests.gd` kitchen; play larder, ovens, cooks, gristle, gristle_fight |
| volleys, kegs, soldiers | `run_tests.gd` barracks; play barracks, trenches, soldiers, captain, captain_fight |
| mirrors, glass | `run_tests.gd` mirrors; play gallery, banquet, guests, faceless, faceless_fight |
| plants, dust, vines | `run_tests.gd` gardens; play garden, gardener, again60, halls6 |
| poured iron, hammers, belts, rising iron | `run_tests.gd` forge; play iron62 ... iron70, forge_striker (thrall, clinker, bellows, hollow, rest), halls7a, smith, smith_more, again70 |
| noise, lamps, ink, falling shelves, seals | `run_tests.gd` library; play ink71 ... ink80, book_scribe (inkling, folio, lector, binder, snuffer, rest), halls8a, archivist, archivist_more, again80 |
| the shape of a hall | `run_tests.gd` shapes (no two floors may look the same), then floorN |
| hymn, red windows, chalices, censers, wards, verses, wheels, pipes, ropes, banners | `run_tests.gd` cathedral; play hymn81 ... hymn90, holy_penitent (thurifer, seraph, votary, templar, bishop, rest), halls9a, choir90, choir90_more, again90 |
| ghosts, souls, thrones, the lantern, the Death King | `run_tests.gd` court, throne91 ... throne99 (also mage, roll), haunt91 ... haunt99 (Elites); play halls10a, throne91 ... throne99, souls10, king100, king100_more, again100 |
| ways up and down, second lives | play stairs, wing12 ... wing99, again20 ... again100; `run_tests.gd` floorN (it says "stuck" when nobody gets through) |
| levels, characters, skills, first menu | `run_tests.gd` heroes, skills, mageN; play title, magic |
| items, jewels, coins | `run_tests.gd` items, rules; play items, jewels, loot |
| screens, menus | play menus, items, village, elite, death |
| the Village, the tower | play village, walk, tower |
| level art | play tour, floor |

`bash tools/damage.sh 21 24 21:roll:sword` tells what hurts the test player on a floor and where it dies (about 15 seconds). Use it before you change numbers: the reason is often not the one you expect.

New or changed `.png` and `.ogg` files need an import first: `"$GODOT" --headless --path . --import` (`tools/art.sh` does it for you).

## Look at the pictures

```
python tools/look.py sheet <scratchpad>/a.png 04_smith 121_strike 122_forged
python tools/look.py zoom <scratchpad>/b.png shots/04_smith.png 200 100 440 235
```

Then open the file with Read. Look for: text on top of text or out of its frame, things that float or lead nowhere, flat or too bright places, a hero who looks fat, plain yellow windows.

## At the end: everything

`bash tests/run_all.sh` (about 14 minutes, all parts at the same time; write the result to a file and run it in the background). It must not end with SOMETHING FAILED. The last part measures the frame rate and runs alone, because other work would spoil the number.

## Good to know

- A new feature gets its own check: rules in `tests/run_tests.gd`, things you can see in `tests/screens.gd`.
- In `screens.gd`, a trip to another floor fades to black: wait about 80 ticks before you check where you are.
- Tests use `--audio-driver Dummy`, so the user hears nothing. Keep it.
- The user's own Godot may be open. Never stop programs that you did not start.
