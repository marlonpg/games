# Status

Version 0.1.0, 2026-12-25. The vertical slice and the listed MVP features are playable from the title screen.

## What works

Hidden-stat horse choice and reveal, care, training, plans, staff, retirement, 7 breeds plus foals with inherited coats and markings, 5 gaits with left and right leads for canter and gallop, 5 courses and 6 race tiers, ride or watch or skip, live course map, betting, market, vet check, auction, breeding with coat odds, pedigree, building and moving and upgrading, 4 seasons, day and night, rain and snow, finance and loans, silks editor, calendar, notices, save with backup recovery, remappable keys, text size and reduced motion.

## How it was checked

- 656 automated checks pass, covering rules, saves, economy, art and sound references, and every window in an empty and a busy game.
- One scripted career was driven through the real buttons and keys: new ranch, ride, result, 12 days, save and load.
- Frame time at 1080p on the development PC: 1.6 ms ranch, 3.5 ms race with 9 runners (median).
- 34 sprite sheets and 157 sprites pass the canvas, palette and naming validation.

## Not done, or different from the backlog

| Item | State |
|---|---|
| HOR-140 specialist animation review | Checklist ready, no specialist has reviewed |
| HOR-142 playtests with people | Not run. Pacing and difficulty are tuned with bots only |
| HOR-144 Windows `.exe` | Preset ready. Needs the Godot 4.8 Windows export templates. A `.pck` build runs |
| HOR-005, 006 equipment and care research | Design limits written, no specialist source review |
| HOR-060 ground tiles | Ground is one shader (meadow, paths, pond, crops, seasons) instead of a tileset |
| HOR-052, 053 blinkers, boots, bandages, helmets as wearables | Icons exist. Only saddle, cloth, bridle and silks can be changed |
| HOR-066 trailer, market location | Trailer sprite exists. The market is a window, not a place |
| HOR-091 water | Troughs are scenery. Water is not a separate need |
| HOR-038 start, stop and turn animations | Gaits switch at matching phases. No dedicated transition clips |
| Gamepad | Mapped and focusable, not tested on a physical pad |
| Audio | Checked for loading and looping, not mixed by ear |

## Known issues

- Godot prints leaked-resource lines when the game closes. No effect in play.
- If the game is closed during a race, the race is offered again on the next load.
