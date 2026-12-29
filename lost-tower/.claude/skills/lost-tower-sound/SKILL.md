---
name: lost-tower-sound
description: Make, change or connect sound effects and music for Lost Tower with its own Python synthesizer. Use whenever the user talks about sounds, noise, music, volume, something that is too loud, too quiet, annoying or missing, and whenever a new monster, item, screen or attack is added, because each of them needs sounds.
---

# Sound for Lost Tower

All sounds are made by our own scripts (NumPy, SciPy). No app, no AI service, no samples, so there is no licence to care about.

- `art/sounds/synth.py`: basic tools. `effects.py`: one function for each effect. `music.py`: instruments and pieces.
- `view/sound.gd`: plays them. `Sound.play("coin")` for menus, `Sound.at("slam", x, y)` for a place in the world. Files `name_0`, `name_1` are versions of one sound, and the game picks one.
- `view/main.gd`: `_hear()` chooses the music, `TUNES` has one line for each zone (tune, tune before the boss, boss, air). Events of the simulation are connected to sounds where they are drawn.

## Steps

1. Write or change the function in `effects.py` or `music.py`, and set how loud it is in the level table there.
2. Make only what you changed, then import:
   ```
   bash tools/sounds.sh effects coin gate        # or: music village
   source tools/env.sh; "$GODOT" --headless --path . --import
   ```
3. **You cannot hear. Measure, and say so to the user.**
   ```
   bash tools/sounds.sh look <scratchpad>/s.png sounds coin gate      # or: ... s.png music
   bash tools/sounds.sh tune
   ```
   Open the picture with Read and check:
   - it starts at once (under 0.03 s for hits and menus)
   - the middle frequency is not under about 60 Hz, because small speakers cannot play that
   - its loudness is like its neighbours: menu sounds quiet, bosses loud
   - music has no jump at the loop point (under 0.1), and the drums do not hide the melody
4. Run `bash tools/play.sh` with a part that uses it. The last line says whether every sound that was asked for exists.
5. Ask the user how it sounds. Their ears decide.

## Mood

Dark, lonely, few notes. Real things: iron, stone, wood, wet flesh, wind. No happy jingles and no computer beeps. A sound that plays often must be short, soft and have 3 or more versions.
