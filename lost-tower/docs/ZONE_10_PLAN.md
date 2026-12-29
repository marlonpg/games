# Zone 10, floors 91 to 100: Throne of the Dead

Boss: **The Death King**, who was a gravedigger. New lesson: **everything you learned**. Nothing you buried stays buried.

Decided by the owner (29 December 2026): each floor brings back all monsters of one older zone as green ghosts (like the Army of the Dead in The Lord of the Rings). Before the door stands the throne of that zone's boss. Use the throne to summon the boss as a ghost. The King looks like `concept/gravedigger-king.png` and is HUGE, much bigger than all the others.

## 1. Idea and mood

Above the clouds lies the court of the dead. Whoever died in the tower serves here. In every hall stands an empty throne, and one of the nine sits down again when you touch it. The King digs. He has always dug: he buried the village, the nine, and every King before him, and he carries their stones on his back. He is the first gravedigger. You are the last one.

- **Colours:** cold grey-blue stone, ash and snow, black iron. The only light is the green of the dead, and old candles. On floor 100 the moon is red.
- **Sound:** wind, a small bell, a shovel in the earth, closer from floor to floor.
- **His signs:** a fresh grave (91), a lantern that somebody forgot (92), his footprint (93), a grave as long as a hall (94), a shovel mark in the wall (95), empty graves with names of the nine (96), a rope for the stones (97), the book of all graves (98), a grave with your name (99), himself (100).

## 2. The new rules

| Rule | What it does | How you use it |
|---|---|---|
| **Ghosts** | Same moves as in life, new strength. Where a ghost falls, a green light stays for some seconds. Then it stands up again, once, with half of its life | walk over the light: you lay it to rest. It also gives a little health back |
| **The throne** | It keeps the door. Use it, and the hall becomes the room of that boss, with everything in it that you know | the old trick of each boss works again |
| **The King's lantern** | It travels over a gap on a wire. The stones of the road are only there in its light | walk with the lantern, not before it |

## 3. The floors

| Floor | Name | Ghosts of | On the throne |
|---|---|---|---|
| 91 | The First Dead | Burial Cellars | The Brood Widow |
| 92 | The Drowned Court | Flooded Crypts | The Drowned Abbot |
| 93 | The Cold Feast | Bone Kitchens | Mother Gristle |
| 94 | The Army That Stayed | Broken Barracks | The Headless Captain |
| 95 | The Empty Frames | Hall of Mirrors | The Faceless |
| 96 | The Frozen Garden | Plague Gardens | The Rotting Gardener |
| 97 | The Cold Forge | Ember Forge | The Chained Smith |
| 98 | The Book of Graves | Black Library | The Blind Archivist |
| 99 | The Last Procession | Blood Cathedral | The Choir |
| 100 | The First Grave (the roof of the tower) | - | The Death King |

The boss ghosts stand up a second time too, like in life. The chest of a hall opens when all its ghosts are laid to rest. The throne can be used at any time.

## 4. The King

**The place:** the roof of the tower, high above a sea of clouds. Broken battlements, black spires, four bowls of fire, an empty throne. In the first life a blood moon hangs over it.

**First life, The Old Gravedigger:** a wide broken hat, white hair, hands of bone, a lantern, the stones of the dead on his back, and a shovel longer than he is. He does not chase you. He works, and you are in the way.

1. **The shovel** sweeps along the floor (jump), comes back (block), and falls (red).
2. **He digs.** The blade opens a grave in the floor. Who falls in is held and buried: hit the buttons. **Trap for him:** stand behind an open grave when the shovel falls. It sticks in the grave, he bends down, and his head is open.
3. **Second third:** he takes a stone from his back and strikes it. The ghost of that boss does one blow.
4. **Last third:** the bell rings. Stones fall from the sky, and earth comes like a wave (jump).
5. **Second life: The Death King** (the owner asked for a huge black knight like the Nazgul, after the picture `concept/death-king-knight.png`). He was a king before he was a gravedigger. Black cracked plate, a crown on the helmet and no face in it, a torn red cape, a greatsword full of embers. The moon turns black and the sky burns.
   - One: a high cut (come close or roll). Two: along the floor (jump). Three: straight down.
   - Stay under him and he **stomps** (jump, or do not stay there).
   - The sword cuts through the roof and **fire runs** to you (jump).
   - He **sinks into a black shade**, follows you, and bursts out (run).
   - He lifts the sword and **pillars of fire** fall where the light was (get out of the light).
   - Below half of his health the **sword catches fire**: after the third blow the fire runs on along the floor.
   - The trap still works: the big blow over an open rift, and his sword is stuck.

## Built (29 December 2026)

- Rules: `sim/court.gd` (halls, strength of the ghosts), `sim/king_sim.gd`, souls and `carry` in `sim/world_sim.gd`, the lantern and its road in `sim/terrain.gd`, `throne` in `service/local_service.gd`.
- View: `view/court_view.gd` (thrones, the way to the old rooms and back, souls, the King, the end), `view/ghost.gdshader` (the green).
- Art: `art/scripts/court.lua`, `court_things.lua`, `graveyard.lua` (two skies, clouds), `kingfire.lua` (his fire and his shade); `art/blender/king.py` and `king_again.py` on the skeleton of `giant.py`; the roof `floor100_wall.py`, `floor100_ground.py` with `masonry.py`; the last picture `last_shovel.py`.
- Sound: the last block of `art/sounds/effects.py`; music `court`, `court_fight`, `king`, `air_court`.
- A ghost counts (experience, coins, items, chest) when it is laid to rest, or when it falls for the second time.
- The old room is a World of its own. The hall waits behind it. Death there puts the grave in front of the throne. What the boss drops and he does not pick up lies at the throne.
