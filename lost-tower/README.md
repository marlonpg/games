# Lost Tower

Dark 2D action RPG in Godot 4.8. The design is in [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md).

## Play

Open the folder in Godot 4.8 and press F5.

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | A D or arrows | stick or d-pad |
| Jump (hold for higher), S + jump drops through planks | Space | A |
| Light attack (press again to continue the chain) | J or left click | X |
| Heavy attack (hold to charge, in the air: jump attack) | I or right click | RT |
| Block (just before a hit: parry) | L or F | LT |
| Kick | block + light attack | LT + X |
| Critical attack, when a red mark shows | light attack | X |
| Roll | K or Ctrl | B |
| Sprint | hold Shift, or keep roll pressed | keep B pressed |
| Climb, swim, dive, look up and down | W and S or arrows | up and down |
| Rise in the water, let go of a ladder | Space | A |
| Use, stairs up and down, drink from a font | E | Y |
| Drink | R | LB |
| Swap the two weapons | Q | RB |
| Look up at the tower (Village) | W or up arrow | up |
| Inventory | Tab or B | Back |
| Level, points and skills | C | |
| Skills | 1 2 3 4 | right stick |
| In item screens: drop, use a jewel, sort, next page | X, F, C, Q | X, Y, right stick, RB |
| Split a pile of jewels | Shift + click | |
| Pause, sound and screen settings | Esc | Start |
| How to fight | H or F1 | in the pause menu |

## Folders

- `sim/`: combat rules without graphics. Same seed and inputs give the same result. `items.gd` has every item, bonus and price.
- `service/`: gambles, loot, coins, items, shops and graves. Runs locally now, on a server later.
- `view/`: drawing, input and menus.
- `art/scripts/`: Lua scripts that draw the sprites in Aseprite. `art/src/` has the `.aseprite` files.
- `assets/hero/`: the hero in layers, one folder per weapon and one picture per piece of gear. `view/doll.gd` puts them together.
- `art/sounds/`: Python scripts that make every sound and all music. `assets/sounds/` and `assets/music/` have the results.
- `.claude/skills/`: how Claude draws, tests, makes sounds, adds monsters and makes test characters in this project.
- `tools/hero.sh`: makes a character for testing in your save, with the best gear (`bash tools/hero.sh new name=Reaper`). Close the game first.
- `tools/make_fonts.py`: makes the pixel fonts in `assets/fonts/`.
- `tools/export_levels.gd`: writes `art/levels.json`. Run it after changing a level layout, then run `level.lua` again (and `tower.lua` if the gate moved).
- `tests/`: each part can run on its own, and all of them can run at the same time.

```
godot --headless --path . -s tests/run_tests.gd -- rules     (or items, combat, weapons, floor1 ... floor70, style51roll, mage51, weak53, gardens, forge, spider5. All of them are in tests/run_all.sh)
godot --path . -s tests/screens.gd -- village                (or walk, items, jewels, menus, loot, floor, elite, death, tower, tour, foes, bones, boss, moves, stairs, wing51, garden, gardener, forge_striker, iron63, smith, again70, light; pictures go to shots/)
```

Everything at once, some minutes:

```
bash tests/run_all.sh                          (set GODOT=/path/to/godot_console.exe if it is not found)
bash tools/play.sh village jewels              (only these played parts)
```

Draw a sprite again (the options are at the top of each script):

```
bash tools/art.sh hero:weapon=sword icons:set=bag
```

Make a sound or a piece of music again:

```
bash tools/sounds.sh effects coin gate
bash tools/sounds.sh music village
```

New gear for the hero: add its shape to `gear.lua` or `hero.lua`, its picture to `icons.lua`, its numbers to `sim/items.gd`, then run `hero.lua` once for each weapon and `icons.lua` for `set=bag` and `set=ground`.
