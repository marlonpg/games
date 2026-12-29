# Gallop n' Gold

A horse ranch and racing game in pixel art, made with Godot 4.8. Pick a horse without knowing its ability, look after it, train it, ride it, and breed the next one.

![Racing](docs/screens/f_race.png)
![Ranch](docs/screens/hud.png)

## Play

Double-click `play.bat`, or open the folder in Godot 4.8 and press F5. The first start imports the art and takes a little longer.

| Action | Keys | Gamepad |
|---|---|---|
| Pace in a race | A / D or left / right | D-pad |
| Change lane | W / S or up / down | D-pad |
| Burst | Space or Enter | A |
| Pause time, speeds | P, then 1 2 3 | Start |
| Move the camera | WASD or drag, wheel zooms | Left stick |
| Turn a building | R | X |
| Back, menu | Esc | B |

Keys can be changed in Settings.

## Work on it

| Task | Command |
|---|---|
| Tests | `GODOT=path/to/godot sh tools/test.sh` |
| Rebuild tuning data | `python tools/make_data.py` |
| Bake horses | `python tools/art/bake_all.py race` (or `ranch`, `portrait`) |
| Bake buildings, props, people | `python tools/art/env.py [name]` |
| Pack to Aseprite, export, validate | `python tools/art/pipeline.py all` |
| Rebuild sound | `python tools/audio/synth.py` |
| Windows pack | `godot --headless --path . --export-pack "Windows Desktop" builds/windows/GallopNGold.pck` |

The art tools need Python with numpy, numba and Pillow in `tools/.venv`, and Aseprite (set `ASEPRITE_PATH`). A standalone `.exe` also needs Godot's Windows export templates.

- `game/` code: `core` rules and save, `race`, `ranch`, `ui`, `shaders`, `tests`
- `data/` tuning tables, generated
- `assets/art/aseprite/` layered sources, `assets/art/exports/` what the game loads
- `docs/` research, design, art and QA notes. Start with [docs/STATUS.md](docs/STATUS.md)
- `.agents/skills/` repeatable workflows, see [AGENTS.md](AGENTS.md)
