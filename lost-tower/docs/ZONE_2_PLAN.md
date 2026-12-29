# Zone 2: The Flooded Crypts, floors 11 to 20

**Decided by the owner on 2026-12-26:**

1. Floors 11 to 20 are made by hand.
2. The Bone Warrior carries its shield on its back, so a backstab fails until the shield is broken.
3. One strange green light is allowed, only for magic.
4. **The same monster is always the same.** A Bone Warrior on floor 19 has the health and damage of one on floor 11. Each floor must still be harder than the one before: with many more of them, or with a new and stronger kind. The numbers of zone 2 monsters start 5% above the old rule and then never grow.
5. One parry opens the Abbot.
6. Every ten floors are about one boss, and every floor is different and a challenge of its own.

**Built:** step 1 (partly) and step 2: floor 11 without water, the Bone Warrior and its Elite, their sounds and tests. Next: the water (step 3).

Numbers were checked against `sim/*.gd` on 2026-12-26. Tune them by playing.

Units: 60 ticks = 1 second. Distances in pixels, speed in pixels per second. The hero runs at 134, his roll goes 90 px and protects him from tick 2 to 19.

## 1. Idea and mood

Under the abbey the monks buried their dead in long halls. Then the water came in, and someone locked the doors. Zone 1 was dust, webs and hungry animals. Zone 2 is **still water, wet stone, a bell, and dead people who keep to their rules**. It is quieter and slower than zone 1, and more frightening, because the floor itself hides things.

- **Colours:** black water `#060809`, wet shadow `#0f1a1c`, wet stone `#24363a`, lit stone `#55686a`, lime crust `#8f9c8e`, old bone `#b8aa84`, and one strange colour, the **drowned light** `#2fb89a`. Fire stays `#e8782a`, but there is less of it: 4 or 5 torches on a floor instead of 7 or 8.
- **The drowned light** is only for magic: the Cantor, raised bones, the Abbot. If you see green light, something is wrong. It is never decoration.
- **Light:** torches stand high, above the water line. Their reflection in the water shows you where the water is. Far places are almost black.
- **Sound:** drops, slow water, chains under water, one far bell. Steps splash.
- **Music:** very low voices of men, no words, one long note. On floors with Cantors every dead Cantor takes one voice away. In the end there is silence.
- **Objects:** coffins that float, a wet line on every wall, prayer books turned to pulp, lime on the pillars, candles burned down to the water line, long torn banners with a bell on them. The tower outside has long banners at this height, so it fits.

| | Floors 1-10 | Floors 11-20 |
|---|---|---|
| Ground | dry, always the same | water that slows you, rises and falls |
| Enemies | animals, peasants, guards | skeletons, drowned monks, eels |
| Main lesson | roll, parry, break shields | choose WHERE and WHEN to fight |
| Backstab | the best answer to guards | often the wrong answer |
| Boss | huge beast, jumps, lays eggs | thin old man, a duel, never jumps, always alone |

## 2. The new lesson: water

Two rules only. **Water has a depth that changes (the tide), and water listens.**

### 2.1 Depth

Water lives in **basins**: `basins: [{x, w, low, high, tide, start}]` in the floor data. Each basin lies between two low walls of 40 px, so the water has a reason to stay there. The start of a floor and the chest room are dry.

Depth = feet of the body minus the surface. A jumping or climbing hero is dry at once.

| Depth | Looks like | What it does |
|---|---|---|
| 0 | dry | nothing |
| 1 to 14 px | shin | splashes and noise, no other effect |
| over 14 px (the most is 30) | waist | the hero and walking monsters move at **0.72**. Run 134 becomes 96, a roll 90 px becomes 65 px. No sprint |

- What does **not** change: jump, attack speed, reach, stamina, parry window, the safe ticks of a roll. Only distance changes. So you answer an attack with the same timing, but in deep water parry and block are better than roll.
- Water never does damage. You cannot drown. The head is always above it (30 px of water, body of 40 px).
- In code: one number `wade` in `body.gd`. `move()` uses `x += vx * wade * dt`. A monster that jumps at you must also use it in `contact_in()`, or its flash comes at the wrong time.
- Heights that work with the floors we have: steps of **24 px** have 6 px of water at high tide, so you walk normally. Steps of **40 px** and all ledges are always dry.

### 2.2 The tide

| Part | Ticks | Depth |
|---|---|---|
| Low | 900 (15 s) | 8 px |
| Rising | 220, 1 px every 10 ticks | 8 to 30 px |
| High | 600 (10 s) | 30 px |
| Falling | 220 | 30 to 8 px |

- One round is 1940 ticks, about 32 seconds. The water is deep (over 14 px) for 920 of them.
- **The warning:** a bell rings once 180 ticks before the water rises, and twice 180 ticks before it falls. The water becomes deep only 60 ticks after it starts, so you have 240 ticks (4 s). A dry place is never more than 160 px away, that is about 72 ticks of running.
- **The wet line on the wall** is always the highest water. The player can trust it.
- **You can hit the bell** where it hangs in the room (floors 14, 19 and 20). A jump attack reaches it with every weapon. The tide then turns at once. After that the bell is silent for 900 ticks.
- **Deterministic:** the tide has its own counter in `world_sim.gd`. It counts only ticks that really run (not the pause after a hit). The level is a whole number of tenths of a pixel, so the server gets the same result. Add it to `fingerprint()`.

### 2.3 Water listens

Monsters under water sleep, and wake up from noise. Noise exists only when you stand in water:

| You do | It is heard at |
|---|---|
| stand, or walk behind the raised shield (58 px/s) | 40 px |
| run, attack | 120 px |
| roll, land from a jump, sprint in shallow water | 180 px |

So there is a real choice: walk slowly behind the shield and strike first, or run and fight three at once.

### 2.4 Fair and readable

1. A sleeper gives bubbles every 90 ticks, always. You can find each one before it finds you.
2. Nothing hits from below without at least 40 ticks of ripples on the exact spot.
3. Flashes, health bars and the hero are drawn over the water. Monsters below are dark shapes with two pale eyes.
4. When only sleepers are left on the floor, they wake up and come. Nobody has to search in the dark.
5. Items on the ground shine through the water.

## 3. The ten floors

Every new thing comes alone first. Every floor has more monsters than the one before, so the floors also get longer: from 1840 px to about 2800 px.

| Floor | Theme and layout | Monsters | Elite | You will remember |
|---|---|---|---|---|
| 11 The Drowned Stair | A stair that goes down into a flooded nave. Shin water, one deep basin of 260 px | **7**: 7 Bone Warriors, the first one alone with his back to you | Bone Warrior | You try the old backstab. It hits a shield. He turns around |
| 12 The Ossuary | Dry, walls made of skulls, narrow, two levels | **13**: 9 Bone Wretches (5 inside the wall), 4 Warriors | Bone Wretch | Three pairs of eyes in the wall of skulls are not skulls |
| 13 The Black Cistern | Three deep basins of still water, stepping stones, only 4 torches | **14**: 6 Drowned Monks, 5 Wretches, 3 Warriors | Drowned Monk | Mirror water. A line of ripples follows you |
| 14 The Bell Well | The first tide. A great bell in the middle, on old beams | **15**: 9 Warriors, 6 Drowned Monks | Bone Warrior | You hit the bell, and the whole room changes |
| 15 The Eel Locks | Canals with sluice gates. Tide. Walkways above | **17**: 6 Grave Eels, 7 Wretches, 4 Warriors | Grave Eel | At low tide the eels lie on the stone and fight for air |
| 16 The Silent Choir | Three choir balconies, a Cantor on two of them. Shin water | **18**: 2 Cantors, 9 Warriors, 7 Wretches, and all that they raise | Bone Cantor | The singing stops, voice by voice |
| 17 The Long Dormitory | Twelve stone beds under water, 30 px deep, no tide | **19**: 11 Drowned Monks, 2 Cantors, 6 Wretches | Drowned Monk | Which beds have bubbles? |
| 18 The Lost Garrison | The Tower Guard came to help and never left. Tide | **20**: 7 Tower Guards, 9 Warriors, 3 Eels, 1 Cantor | Tower Guard | Ten dead guards still stand in line. Four are not dead |
| 19 The Procession | One long nave, bell, tide with a low part of only 600 ticks | **24**: 12 Warriors, 2 Cantors, 4 Drowned Monks, 2 Eels, 4 Wretches | any of the five | Six skeletons carry an empty coffin, all with their backs to you |
| 20 The Sunken Chapel | Boss floor, 1120 px, one single basin | The Drowned Abbot | none, safe chest | The chest is under water until he dies |

- **Floor 18 is a small exam:** a guard has his shield in front, a warrior behind. What is right for one is wrong for the other.
- **Chest rooms on floors 13, 15 and 17** are dry basins with a sluice. When the Elite wakes, water bursts in: 30 px in 60 ticks. It leaves when the Elite dies. Floor 19 does the same if its random Elite is an eel or a monk.

**The signs of the Abbot.** The owner's rule: ten floors, one boss. Each floor shows one more piece of what he did, and it comes closer.

| Floor | What you see of him |
|---|---|
| 11 | A door locked from outside, with the marks of hands on it. Sandals in a row. Banners with his bell |
| 12 | Every skull in the wall has the bell cut into its forehead |
| 13 | Under the still water stands a second locked door, and hands hold its bars |
| 14 | The great bell itself: he rang it that evening |
| 15 | The sluices are open, and the wheel was broken on purpose |
| 16 | His empty seat above the choir, with a book open at the last verse |
| 17 | His name is on every bed: he blessed them before he locked them in |
| 18 | The order to the guard, nailed to the wall: "Let nobody out" |
| 19 | The empty coffin they carry is made for a very tall man |
| 20 | The key around his neck |

## 4. The monsters

First, one rule for all three skeleton kinds. **Bones break:** hits of a blunt weapon (shovel, Bell Mace) do x1.3. `thrust`, `stab` and `poke` go between the ribs and do x0.8. The old shovel is useful again.

| Monster | Code | Body w x h | Health | Damage | Speed | Poise (`tough`) | Backstab |
|---|---|---|---|---|---|---|---|
| Rat (to compare) | `rat` | 24x14 | 20 | 8 | 112 | 6 | no |
| Risen Villager (to compare) | `villager` | 18x44 | 44, stands up once | 16 | 36 | 18 | yes |
| Tower Guard (to compare) | `guard` | 18x48 | 48 | 17 | 44 | 18 | yes |
| **Bone Warrior** | `warrior` | 18x48 | 46 | 18 | 40 | 18 | only without its shield |
| **Bone Wretch** | `wretch` | 16x42 | 24 | 11 | 96 | 6 | yes |
| **Drowned Monk** | `drowned` | 18x46 | 50 | 19 | 30, in deep water 72 | 22, on dry land 12 | yes |
| **Grave Eel** | `eel` | 40x14 | 40 | 16 | 150, only in water | 14 | no |
| **Bone Cantor** | `cantor` | 18x54 | 38 | 13 | 26 | 12 | yes |

These are the numbers of `_body()`. In the game a zone 2 monster always has health x1.5 and damage x1.35, on every floor.

How to read the attack tables. Windup: ticks from the start to the hit. Active: ticks in which it can hit. Recovery: ticks in which you can hit back. Damage: times the monster's damage. **White** = can be parried. **Red** = cannot (`"heavy"` can be blocked, `"wave"` runs under the shield: jump).

All sheets keep the order we have: walk 10, windup 8, strike 4, recover 6, hurt 3, dead 7, drop or special 4, idle 6 (drawings 0 to 47). Only the extra drawings are listed below. Elites get a second sheet, about 1.5 times bigger.

### 4.1 Bone Warrior (the skeleton of the two GIFs)

**Look.** Lean skeleton with brown skin still on the bones, bent forward, bald skull, a torn cloth on the hip. Long straight sword held low in front. A round shield with a four-pointed star hangs on its **rear side**. About 52 px, the shield 24 px.

**The idea.** In both GIFs the shield covers its back. So this is the opposite of the Tower Guard: the **front is open, the back is closed**. A blow from behind hits the shield (36 force, like the guard). A heavy attack or a kick from behind breaks it. The shield is then gone for good, and backstabs work.

| Attack | Windup | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|
| Long cut (the attack GIF: small step, crouch, sword over the head, deep cut) | 36 | 7 | 62 | 44 | 1.0 | white | parry, or step back and hit its front |
| Back cut, after 40% of the long cuts | 18 | 6 | 56 | 44 | 0.8 | white | wait one moment before you hit back |
| Marching thrust, from 62 to 95 px | 30 | 8 | 74 | 48 | 0.9 | white | parry, or roll through |
| Shield blow, when you are behind it for 20 ticks | 24 | 5 | 36, behind | 30 | 0.6, pushes | red | do not stay behind it. Roll away or block |

- **Behaviour:** marches slowly without stopping, in rows of 2 or 3, all in step (the march GIF). Only one of a row attacks at a time. Goes back to its place when you leave.
- **Weakness:** slow to recover, open in front, blunt weapons.
- **Together:** with a Tower Guard you must change your side all the time. Behind it, a Cantor raises it again.
- **Drops:** 20%. Often a sword, sometimes the Round Shield.
- **Extra drawings:** shield blow 5, back cut 4, step before the cut 2, building itself up 8. The walk has 10 drawings, 3.8 px each: the rhythm of the GIF.
- **Elite:** 76 px, reach 92, shield 60. 3x: **throws the shield** (windup 40, red, flies 260 px and returns, 130 ticks, damage 0.7, block or jump). While it flies, its back is open: this is the backstab the player waited for. 4x: speed 82, windup 26. 5x: two Wretches climb out, twice.

### 4.2 Bone Wretch (the bare skeleton of `style_reference.png`)

**Look.** The same thin body without sword and shield, deeply bent, arms that reach the knees, long fingers, one foot dragging. It moves in fast short bursts, with the head very still. About 46 px standing, 24 px when it crawls out.

| Attack | Windup | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|
| Two claws | 22, second after 14 | 5 + 5 | 34 | 34 | 0.7 each | white, white | parry one of them, or a quick hit first |
| Throws itself | 26 | about 25, until it lands | 95 | 50, lies on its face | 1.0 | white | roll below it, then a heavy attack |

- **Behaviour:** waits in walls, coffins or below water, comes out in 40 ticks with falling bones. Packs of 2 or 3. Never runs away (rats do).
- **Weakness:** any sword blow staggers it. After its jump it lies 50 ticks.
- **Together:** it pushes you, so you roll into the long cut of a Warrior. It is the cheapest body for a Cantor.
- **Drops:** 8%, few coins like the rat (2 to 5). Sometimes a dagger.
- **Extra drawings:** climbing out 8, second claw 4, jump and landing 6. Same rig as the Warrior in one Lua file (`kind=warrior|wretch`).
- **Elite:** 66 px, health 46, long nails of iron. 3x: **frenzy** (windup 34, then 5 white claws, one every 12 ticks, moving at 120). One parry stops it, else it falls over for 70 ticks. 4x: speed 120. 5x: two Wretches, twice.

### 4.3 Drowned Monk

**Look.** A tall thin corpse, grey-green skin tight on the ribs, never swollen. A torn black habit stuck to the body, wet hair and weeds over the face, arms one hand too long. Water runs off it all the time. About 52 px.

| Attack | Windup | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|
| Up from below | 45, ripples on the spot | 6 | 44, both sides | 40 | 1.0 | red | leave the ripples, or block |
| Long arm | 40 | 8 | 70 | 50 | 1.0 | white | parry, or roll through and backstab |
| Falls on you, under 40 px | 34 | 8 | 44 | 70, face down | 1.2 | red | roll, then use the long pause |

- **Behaviour:** sleeps under water and hears you (2.3). In water of 14 px or more it goes down again after 40% of its attacks, swims to your other side, and stays under for at least 90 ticks.
- **Special answer:** a **jump attack on the dark shape** brings it up, open.
- **Weakness:** dry land. There it is slow (30) and its poise is only 12. Lead it onto the stones, or wait for low tide.
- **Together:** with Warriors: they hold the stones, it holds the water. Never more than two awake below water at the same time.
- **Drops:** 22%. Often the Billhook.
- **Extra drawings:** under water 4, coming up 7, going down 6, falling 6.
- **Elite:** 76 px, health 56, chest room with water. 3x: **undertow** (windup 46, red: the water pulls you to it at 60 px/s for 50 ticks, then it falls on you; stand on a stone or jump away). 4x: stays under only 50 ticks. 5x: two small ones, twice.

### 4.4 Grave Eel

**Look.** A black eel, 84 px long and only 10 px thick, ribs showing, blind white eyes, teeth like nails. A monk's prayer beads are wound around its neck. You see a moving V on the water long before you see the animal.

| Attack | Windup | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|
| Leaping bite, from 70 to 110 px | 34, the V stops, then the flash | about 28 in the air | 120 | 44 | 1.0 | white | **parry throws it on the stones**, or roll below it |
| Tail along the ground, under 50 px | 28 | 6 | 52, both sides | 36 | 0.7 | red, `"wave"` | jump |

- **Behaviour:** swims fast circles, never leaves its basin, always turns before an attack.
- **Weakness:** below 12 px of water it is **stranded**: state `open` until the water returns, and a light attack is a critical one. This is the reward for listening to the bell.
- **Together:** it makes the water dangerous, so Wretches on the walkways become dangerous too.
- **Drops:** 10%. Extra drawings: swimming 8 (instead of walk), leap 5, tail 5, stranded 6.
- **Elite:** 130 px long, health 44. The chest room floods, with a tide of its own: high 600, low 240. The rhythm of the fight is to survive the high water and strike in the low one. 3x: three leaps in a row. 4x: low is only 180. 5x: one small eel, twice.

### 4.5 Bone Cantor

**Look.** The tallest and thinnest skeleton: a long wet habit, high pointed hood, the jaw hanging open as it sings. It holds an iron hand bell with both hands. Drowned light burns in the bell, never in its eyes. About 60 px with the hood.

| Attack | Windup | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|
| **Raise the bones** | 90, green light goes to the bones | - | 260 | 40 | none | none, but you hear it | stagger it: 12 force is enough |
| Cold light | 40 | shot, 110 px/s | 320 | 40 | 0.9 | white | roll, block, or parry the light away |
| Bell blow, under 40 px | 26 | 5 | 38 | 50 | 0.8 | white | parry |

- **Raise the bones:** a killed Warrior or Wretch leaves bones. The Cantor may raise each one once, every 480 ticks. The raised one is a `minion`: half health, no loot, green eyes. It does not count for the chest.
- **Behaviour:** stays 150 to 240 px away, on balconies when there are some.
- **Weakness:** weak alone. The lesson is: kill the singer first.
- **Drops:** 26%. Often the Bell Mace. Extra drawings: singing 6, bell blow 4, walking back 8.
- **Elite:** 84 px, health 44. Starts with one Wretch beside it. 3x: **low note** (windup 44, red, one wave to each side, jump). 4x: raises every 300 ticks. 5x: two Wretches, twice.

## 5. The boss: The Drowned Abbot (floor 20)

**Story.** When the water came, the monks asked him to open the doors. He locked them, rang the evening bell, and told them to sing until the water stopped. He is still waiting for the last verse. (The game never tells this. It shows a locked door with scratches on the inside, a key around his neck, and 40 pairs of sandals in a row.)

**Look.** An old man, far too thin and tall, 118 px with his tall hood. Wet black robe with old gold on the edge, lime on the shoulders, a beard of weeds. A big **censer on a long chain** with drowned light inside. Body `w 30, h 100`.

**Why he is not the Widow.** She is huge, fast, jumps, spits and has children. He is human, walks slowly, is always alone and always visible. She is a fight about space. He is a **duel about rhythm**. He carries the only strong light, so his weapon is also your lamp.

**Arena.** 1120 px, one basin. Two altar stones of 24 px height at x 230 to 330 and x 700 to 800. A great bell hangs in the middle at x 515, y 214 to 250. Eight candles near the water line. The hero starts at the left; the chest and the door are at the right, under water.

**Numbers.** Health 624 (936 in the game; the Widow has 682), damage 26 (35 in the game), speed 34 (52 in deep water: it carries him, he is not slowed), poise 120, no backstab.

| Attack | Phase | Windup in phase 1 / 2 / 3 | Active | Reach | Recovery | Damage | Flash | Right answer |
|---|---|---|---|---|---|---|---|---|
| Censer swing | 1+ | 40 / 36 / 32 | 8 | 104 | 46 | 1.0 | white | parry, or roll through |
| Swing back, after 40 / 55 / 70% of them | 1+ | 24 | 8 | 104 | 46 | 0.9 | white | parry again, do not hit too early |
| Falling chain | 1+ | 48 / 44 / 40 | 4, then a wave forward | 118 | **64, the censer is stuck** | 1.25, wave 0.6 | red | roll past it, hit him 3 times |
| Push with the staff, under 46 px | 1+ | 26 | 5 | 48 | 40 | 0.5, pushes 150 | red | step back or block |
| The brothers' hands | 2+ | 44, small bell | 10 each | 5 places, 60 px apart, away from him | 50 | 0.8 | red, `"wave"` | stand on a stone, or jump |
| Circle of light | 2+ | 44 | 8 + 8, 28 ticks apart | 126, both sides | 60 | 0.8 each | white, white | parry one, or stay outside |
| The last verse, once, below 15% health | 3 | 80, he sings | 3 waves to each side, 45 ticks apart | the whole floor | **120, he coughs, open** | 0.7 each | red, `"wave"` | jump three times, then the critical |

**Phase 1, Evening prayer (100 to 66%).** Water 8 px. He kneels with his back to you and stands up when you are 230 px away. Four attacks, clear and slow. The player learns the light: when the light goes back, the blow comes.

**Phase 2, The locked door (66 to 33%).** He rings the great bell (84 ticks, he cannot be hurt, like the Widow's scream). The water rises to 30 px in 220 ticks. Four candles drown. The hands of the brothers come out of the water: 45 ticks of bubbles first, and only where it is deeper than 14 px. The two stones are safe from hands, but the censer reaches them.

**Phase 3, The last verse (below 33%).** The other candles go out. Only his censer gives light, and it burns stronger. The water now rises and falls by itself: high 360, low 300, only 110 ticks between them.

**The water is also your weapon.** Hit the great bell with a jump attack (phases 2 and 3): the water falls for 400 ticks, then the bell is silent for 900. With less than 14 px of water his robe is heavy: speed 20, and 16 more ticks of recovery after each attack. He tries to stand between you and the bell.

**When you can hit him.** After every attack (46 to 64 ticks). When his poise breaks (120 force, about 10 sword hits): open for 110 ticks. **One parry opens him at once** for 80 ticks, the Widow needs three. But he learns: for 240 ticks after a riposte he uses only red attacks.

**Flashes.** The flash sits on the censer, not on his body, and always comes 13 to 0 ticks before the real hit. White and red as everywhere. The green light only shows where the censer is. It is never the warning.

**His end.** He falls on his knees and the censer goes out: 40 ticks of darkness. Then the water runs away, the candles light up one after another, and the chest stands there.

**Banners.** When he wakes: **"The Drowned Abbot"**, below it "He locked the doors himself". When he dies: **"The Abbot is silent"**, below it "The water goes down".

**Loot.** As the Widow (two boss items, Bless, Soul, 50% Chaos) and 30% for his unique weapon **Evensong**.

**Extra drawings:** kneeling 4, standing up 8, ringing 6, falling chain 6, censer stuck 3, push 5, circle 10, calling hands 5, singing 6, coughing 4, death 12. About 95 in total, on a canvas of 300x204. One own sheet for the hands (8).

## 6. New items

Fields as in `sim/rules.gd` and `sim/items.gd`.

```gdscript
# Rules.WEAPONS. "blunt" is new: x1.3 on bones. The shovel gets it too.
"mace": {"name": "Bell Mace", "dmg": 22, "reach": 40, "windup": 14, "active": 5, "recover": 21, "cost": 24, "force": 20.0, "crit": 2.4, "price": 380, "blunt": true,
	"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "Short and heavy. Bones do not like it."},
"halberd": {"name": "Billhook", "dmg": 24, "reach": 66, "windup": 16, "active": 5, "recover": 24, "cost": 26, "force": 16.0, "crit": 2.4, "price": 420,
	"light": ["thrust", "slash", "sweep"], "heavy": "heavy", "run": "dash", "about": "The monks pulled bodies out of the water with it."},
# Items.WEAPON_FLOOR: mace 12, halberd 15.  WEAPON_WEIGHT: mace 7.0, halberd 8.0.  SIZES: both Vector2i(2, 4), like the greatsword.

# Items.KINDS. "wade" is new: how much of the slowing in deep water is gone, in 100.
"helm":   "cowl": {"name": "Monk's Cowl", "armor": 8, "weight": 1.5, "price": 180, "floor": 11, "about": "Still wet."}
"armor":  "habit": {"name": "Chain Habit", "armor": 20, "weight": 10.0, "price": 260, "floor": 11, "about": "Mail under a robe. They expected something."}
          "drowned": {"name": "Drowned Plate", "armor": 26, "weight": 15.0, "price": 380, "floor": 14, "about": "Lime has closed every hole."}
"boots":  "eelskin": {"name": "Eelskin Boots", "armor": 7, "weight": 2.5, "price": 190, "floor": 13, "wade": 40, "about": "Water does not hold them."}
"shield": "round": {"name": "Round Shield", "armor": 2, "weight": 5.0, "price": 210, "floor": 11, "block": 0.88, "guard": 0.95, "parry": 13, "about": "A star with four points. Nobody knows why."}

# Items.UNIQUES
"evensong": {"name": "Evensong", "type": "weapon", "id": "mace", "mods": {"force": 45, "dmg": 15, "stamina": 15}, "about": "It still swings when nobody holds it."}
"marcher": {"name": "The Wrong Side", "type": "shield", "id": "round", "mods": {"crit": 40, "hp": 20, "stamina": 20}, "about": "He wore it on his back, and died from the front."}
"lastwalk": {"name": "Sandals of the Last Walk", "type": "boots", "id": "eelskin", "mods": {"wade": 60, "regen": 12, "stamina": 15}, "about": "Forty pairs stood in a row. This one was missing."}
```

- **The Bell Mace** does 0.83 damage per tick in its light chain, the sword 0.99. Against bones the mace has 1.09. So it is the better tool here and not the better weapon everywhere.
- **The Billhook** has the longest reach (now greatsword 62, spear 58) but is weak when they are close.
- **The Round Shield** parries for 13 ticks: between the coffin lid (11) and the buckler (16).
- With the sandals (40 + 60 = 100) deep water is like dry land.
- The drawings of a new weapon are the biggest art job here: a full hero sheet for each. The Mace comes first.

## 7. How a floor gets harder

**The same monster is always the same.** Since 2026-12-26 this is true for the whole tower: each monster file holds its final health and damage, and no floor changes them. The base numbers in this plan are from before that: multiply health by 1.50 and damage by 1.35 to get the numbers in the code. Tower Guards who come back are the guards of floor 7.

| Bone Warrior on every floor | Sword +5 | Sword +6 | Sword +8 |
|---|---|---|---|
| 69 health: hits to kill it | 3 | 3 | 2 |
| 24 damage: hits until you die (gear of floor 11 / 15 / 20) | 5 | 7 | 9 |

So better gear really makes you stronger against an old enemy, and that feels good. The floor answers in three ways:

1. **More of them.** From 7 monsters on floor 11 to 24 on floor 19. A Bone Warrior alone is a lesson, twelve in a row are a wall.
2. **New and stronger kinds** (floors 12, 13, 15 and 16), and pairs that need opposite answers (floor 18).
3. **The place:** water, tide, sleepers, less light.

To keep many monsters fair: in a row only one Bone Warrior attacks at a time (built), never more than two Drowned Monks are awake below water, and each group stands far enough from the next one that a careful player fights 2 to 4 at once. After every floor is built, the bot plays it with the gear a player has there. **It must win less often, or lose more health, than on the floor before.**

## 8. The order to build it

Each step can be played before the next one starts.

1. **Make room in the code.** One attack table for each monster (windup, active, reach, recovery, damage, kind), read by the simulation, the flash and the bot. Zone name, boss texts and boss drop come from data. Zone 1 must play exactly as before (all tests pass).
2. **Floor 11, dry, with the Bone Warrior** and his Elite. The new stone and colours. The gate of floor 10 opens.
3. **Still water on floor 11:** depth, slow walking, splashes, reflection. Play it for a while before you go on.
4. **Bone Wretch and floor 12**, with the rule "bones break".
5. **Drowned Monk, noise and floor 13.** Chest room with a sluice.
6. **The tide, the bell and floor 14.** Test that a replay gives the same water.
7. **Grave Eel and floor 15.**
8. **Bone Cantor, raising the bones, and floor 16.**
9. **Items:** the Mace, the Round Shield and the armor. Then the Billhook. The new damage growth.
10. **Floors 17, 18 and 19** from the pieces we have by then.
11. **The Abbot, phase 1** with final art. If the duel is not good with four attacks, more attacks will not help.
12. **Phases 2 and 3**, the hands, the bell, his end, Evensong.
13. **Sound, music, balance.** The bot plays all ten floors in the styles roll, block and parry.

## 9. Questions for the owner (all answered, see the top)

1. **Are floors 11 to 20 made by hand, or from pieces with a seed?** The design says pieces after floor 10. Recommendation: by hand, but built from rooms of 300 to 400 px. These rooms are then the first pieces for zone 3.
2. **Does the Bone Warrior carry the shield on its back side, so that backstabs fail?** Your GIFs show it like this, and it makes him different from the Tower Guard. Recommendation: yes.
3. **Is one strange light colour allowed, the drowned light `#2fb89a`?** The rule today is "only small fires". Recommendation: yes, but only for Cantors, raised bones and the Abbot.
4. **May monsters hit harder from floor 11 on (5% more for each floor)?** Without it the zone gets easier as you climb. Recommendation: yes.
5. **Does one parry open the Abbot, when the Widow needs three?** Recommendation: yes, because he is a man and this is a duel. His 240 ticks of only red attacks stop players from repeating it.

## 10. Built (26 December 2026)

All ten floors, the five monsters, the Abbot, his music and his sounds are in the game. What changed on the way:

- The Drowned Monk's blow from below can be seen by a red line on the water. The Eel swims into the shallow side and lies open when the tide falls.
- The Abbot walks a little faster (42, in deep water 68) and waits for the end of a roll, because a hero who only rolled was never hit.
- Fires on his floor go out with the phases: every second one in phase 2, all of them in phase 3. They burn again when he is dead.
- On floor 19 six dead soldiers carry an empty coffin. It falls when the first of them sees you.
- New weapons: Bell Mace and Billhook. New music: `crypt`, `crypt_fight`, `abbot`, `air_crypt`.
- Measured with a bot that uses shield and sword +9 and wears the armor of the floor (wins of 24): 11: 17, 12: 20, 13: 15, 14: 13, 15: 18, 16: 14, 17: 18, 18: 20, 19: 12, 20: 16. With the gear of six floors earlier it wins 0 to 2 of 16.

**28 December 2026, after the wings.** The floors are longer now (see "Ways through a floor" in [the design](GAME_DESIGN.md)) and the boss gets up again. Wins of 12 (boss: of 24) with the gear of the floor: 11: 7, 12: 12, 13: 12, 14: 12, 15: 12, 16: 9, 17: 12, 18: 12, 19: 11, 20: 16.
