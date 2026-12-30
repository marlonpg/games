# Voli (browser version)

A volleyball simulator in plain JavaScript with three.js for drawing. No game engine.

Double-click `../play-web.bat`, or run `npm install`, `npm run build`, `npm run preview`. For development use `npm run dev`.

| Key | Pad | |
|---|---|---|
| WASD or arrows | Stick | Move, aim, choose who to set |
| Space or J | A or RT | Pass, set, smash, block, serve |
| K | X | Tip, setter dump, float serve |
| L | Y | High ball over the block |
| C | View | Camera |
| P or Esc | Start | Pause |

You control the player with the green ring. Hold the button and the player runs to the ball. Let go as the ring closes for a perfect touch.
Add `?fps` to the address to show the frame rate.

## Files

- `src/match.js`: rules, rotation, tactics, touches and the human player's control
- `src/athlete.js`, `loco.js`, `motion.js`, `rig.js`: movement (motion matching for footwork, recorded clips for volleyball moves, inverse kinematics for hands and feet)
- `src/ball.js`: flight with drag, spin and float
- `src/arena.js`, `crowd.js`, `looks.js`, `world.js`: the picture
- `tools/loco.py`, `tools/people.py`: build the motion and people files from their sources

## Checks

Start `npm run dev`, then:

- `node tools/play.mjs sim 25 medium good`: a scripted person plays with key presses. Policies: `cpu`, `none`, `sloppy`, `good`. Add `!` to skip animation and play about ten times faster.
- `node tools/play.mjs film out.jpg spike 18 0.09 1.2`: film strip of a move
- `node tools/play.mjs fps 1`: frame rate and broken-frame scan
- `node tools/input.mjs http://localhost:5200/ out`: keyboard and gamepad test

## Not included

Libero, substitutions, time-outs, and net or foot faults by players.

## Credits

- Footwork: [100STYLE](https://zenodo.org/records/8127870) by Ian Mason and others, CC BY 4.0, retargeted
- Runs: CMU Graphics Lab Motion Capture Database
- Volleyball moves: tracked from match video by Shev123 on Wikimedia Commons, CC0
- People: MakeHuman / MPFB, CC0
- Drawing: three.js, N8AO
