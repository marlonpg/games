# Voli

A 3D six-a-side indoor volleyball simulator for Godot 4.8. The players' main actions are motion-captured from video of professional matches.

Start it with `play.bat`, or open the folder in Godot 4.8 and press F5.

## Controls

| Input | Action |
| --- | --- |
| Mouse | Aim serves and attacks |
| Space or left click | Hold and release for serve power, then press as the gold ring closes to time a serve, pass, set, spike or block |
| 1 2 3 4 | Set to left, middle, right or back row |
| Shift | Tip instead of spike |
| A / D | Shift the block |
| F | Jump serve or float serve |
| C | Camera: behind, broadcast, courtside, net |
| Esc | Pause |

Players run to the ball by themselves. You choose where it goes and how well it is struck.

## Where the movement comes from

`tools/mocap/track.py` tracks a player in match video, `solve.py` fits a skeleton to the track, and the result is `assets/motion/clips.json`: jump serve, spike, jump set, block, pass, net ready stance, run and dive. In the game each clip is shifted in place and time so that the hands meet the ball. Walking, idle, celebrations and the toss are made in code.

Each action comes from one filmed example. The jump server in the footage is left-handed, so that clip is mirrored. In places where the tracker lost a limb, joints were placed by eye (`tools/mocap/clips.json` lists them).

## Not included

Libero, substitutions, time-outs, net-touch and foot faults, and online or two-player modes.

## Development

- `tools/dev/check.sh` checks every script
- `tools/dev/sims.sh 20` plays four CPU matches in parallel and prints statistics
- `tools/dev/bot.gd` plays through real key and mouse events
- `tools/dev/film.gd`, `shots.gd`, `closeup.gd` save pictures; `fps.gd` measures frame time
- `tools/character/build_player.py` rebuilds the athletes (Blender 5.3 with MPFB 2)
- `tools/make_audio.py` rebuilds the sounds

## Credits

- Match video by Shev123, Wikimedia Commons, CC0: "Paris Volley - Chaumont, 18 February 2014" (clips 39 and 41) and "Paris Volley - CVM Tomis Constanta, Semi-final CEV Cup 2013-2014, 25 February 2014" (clip 13). The video is not included here.
- Athlete bodies, hair and clothes: MakeHuman and MPFB assets, CC0.
- Tracking: YOLOX and RTMW3D through rtmlib.
- Teams, sponsors and sounds are invented for this game.
