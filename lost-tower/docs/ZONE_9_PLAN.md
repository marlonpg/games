# Zone 9, floors 81 to 90: The Blood Cathedral

Boss: **The Choir**. New lesson: **rhythm**. Everything here follows a song. Who listens knows when the light burns, when the rope rises and when the blow comes.

## 1. Idea and mood

The last King wanted to be prayed to. He built a church inside the tower and filled it with people who sing. They were not allowed to stop, so in the end they grew together. What they drink is not wine.

- **Colours:** dark red stone, black iron, old bone, a little dull gold. Light comes only through high windows of red glass, and from censers.
- **Sound:** a low hum of many voices, bells far away, chains. The hum gets louder from floor to floor.
- **Its signs come closer:** one voice somewhere above (81), empty choir robes on hooks (82), a stall with grown-in singers (83), an oath on the wall signed with teeth (84), faces in the glass of the window (85), a basin that is filled from above (86), pipes of an organ that go through the roof (87), throats of bronze in the crypt (88), a mass without an end (89), itself (90).

## 2. The new rules

| Rule | What it does | How you use it |
|---|---|---|
| **The Hymn** | Red windows throw light on the floor. Every 11 seconds three notes warn, then the great chord: whoever stands in the light burns | stand in the shadow. Monsters burn too: pull them into the light |
| **Chalices** | W drinks. A little health, and for 18 seconds your blows are 30% harder. But you are hurt more, too | before a hard fight, not in one |
| **Swinging censers** | Iron on long chains. They hit whoever is in the way | strike one: it swings far and hits monsters |
| **Wards** | While a Votary sings, the others near her are hardly hurt (a red ring over their heads) | kill the singer first |

New ways: **bell ropes** (they rise and sink while you climb), **organ pipes** (they come up and go down, like a stair that breathes), **the wheel** (a turning rose window with ledges), **banners** (red cloth that tears and lets you down), and **the spires** (outside, over narrow stone arcs from peak to peak).

## 3. The monsters

All of them are modelled in Blender.

| Monster | From floor | Attacks | Right answer |
|---|---|---|---|
| **Penitent**: thin, a pointed hood, a chain for his own back | 81 | whips, many of them. Below half health he goes mad and is quick | finish him in one go |
| **Thurifer**: swings a burning censer | 81 | wide slow circles, then one from above (red) | he cannot hit what stands close to him |
| **Seraph**: a face between burning wings | 82 | hovers over you, a red line, then a beam straight down. Dives | leave the line |
| **Votary**: a nun who sings | 83 | wards the others. Screams when you are near | first of all |
| **Templar**: a knight with a sword as tall as you | 84 | long blows. The oath: he stands still with the sword in front of him. Strike him then, and he answers (red) | wait until the oath is over |
| **Bishop of Blood**: staff and cup | 86 | lances of blood along the floor (red), drinks to heal himself | jump, and hit him while he drinks |

## 4. The ten floors

| Floor | Name | Its own idea | Ways |
|---|---|---|---|
| 81 | The Long Nave | the first windows, the first chord | bell ropes up, a stair down |
| 82 | The Hall of Censers | iron that swings through the whole hall | a gap over organ pipes |
| 83 | The Stalls | who sings, protects | down on a banner, a gallery, out on ropes |
| 84 | The Hall of Oaths | do not strike who swears | the pipe stair up, banners down |
| 85 | The Rose | the great window turns | two wheels up, a ladder down |
| 86 | The Sacristy | chalices, and who fills them | a gallery of blood, and a gap over the wheel |
| 87 | The Spires | outside, over the roofs of the church | the spires, seven peaks |
| 88 | Under the Altar | what runs down from the altar | a dive through blood, then the wheel up and banners down |
| 89 | The Last Mass | all of it | 960 px of bell ropes, then spires |
| 90 | The Choir | The Choir | - |

## 5. The boss: The Choir

Thirty singers who grew together, and the pipes of the organ grew into their backs. One body, three voices.

| Phase | What is new |
|---|---|
| 1, the bass (100 to 66%) | Many arms sweep. It pounds the floor (red). Hands run along the floor (jump) |
| 2, the tenor (66 to 33%) | **The canon:** a pale second Choir does every blow again, a moment later, at the same place. It calls the chord of the windows |
| 3, the soprano (below 33%) | It screams: three rings run over the floor (jump each one). **Verses:** the floor lights up in stripes. First these burn, a moment later the others |

**Trap for it:** the great censer hangs in the middle of the room. Strike it when the Choir stands in its way: it is knocked open.

**Second life: The First Voice.** The mass falls apart and the one who sang first stands up. Tall, thin and quick. Her blows come exactly on the beat, so you can learn them like a song.
- She holds one long note. The whole room burns, only close to her it is still. Run to her, not away, and she is open after it.
- A light of her comes from the other side at the same time.

## 6. Items

Martyr's Nail (quick, point), Processional Cross (slow, blunt), Censer Staff (mage). Penitent's Hood, Reliquary Plate, Pierced Gloves, Pilgrim Boots, Altar Cloth, Rose Window (shield), Ring of Vows. For the mage: Halo of Wax and Choir Robe. New stat: less hurt by holy light. Uniques: Amen (from the Choir), The Last Nail, Stained Glass, Vespers.

## 7. Built (29 December 2026)

- Measured with a test player, with the gear and the level of the floor (wins of 12, the boss of 24):

| Floor | 81 | 82 | 83 | 84 | 85 | 86 | 87 | 88 | 89 | 90 |
|---|---|---|---|---|---|---|---|---|---|---|
| Knight who blocks | 12 | 9 | 8 | 7 | 10 | 6 | 9 | 6 | 7 | 24 |
| Knight who rolls | 12 | - | - | 11 | - | - | 10 | - | 11 | 23 |
| Mage | 12 | - | 11 | - | 11 | - | 5 | - | 4 | 21 |

- This zone is harder than the Library, above all for a mage on floors 87 to 89. If the owner says it is too hard, take monsters away on 86, 88 and 89 first.
- With the gear of six floors earlier: 1 to 5 of 16 (81, 83, 85, 87, 88, 89). With the right gear: 7 to 16.
- The Choir has 7400 health and hits for 300. More than that, and half of the mages die.
- Once or twice in 12 tries the test player hung on a ladder of floor 87 while a Seraph attacked it. That is the test player, not the floor.
- Rules: `sim/cathedral.gd`. Pictures: `view/cathedral_view.gd`, `art/blender/cathedral_things.py`, `art/scripts/cathedral.lua`. The tower outside has a red rose window at this height.
- New ways: bell ropes, breathing organ pipes, rose wheels, banners that tear.
- Music: `cathedral`, `cathedral_fight`, `choir`, `air_cathedral`.
