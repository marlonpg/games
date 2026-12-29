# Zone 6, floors 51 to 60: The Plague Gardens

Boss: **The Rotting Gardener**. New lesson: **the air**. Here the floor grows, and some of it wants to be stepped on.

## 1. Idea and mood

The lords of the tower wanted fruit in winter, so somebody built gardens between the walls. The gardener was told to keep everything alive. He did. When the plague came he planted the dead, because they were good soil, and what came up he watered too.

- **Colours:** wet black earth, bone-white roots, rust, bruised violet, dirty sulfur dust. Moonlight falls through broken glass. Nothing glows green: that is for magic.
- **His signs come closer:** tools left in the earth (51), rows of labels with names (52), a scarecrow in a gardener's coat (54), the watering can (56), beds in the size of men (57), fresh graves with flowers (59), himself (60).

## 2. The new rules

| Rule | What it does | How you use it |
|---|---|---|
| **Rot** | Yellow dust fills a second bar. When it is full you are rotten: you lose health for eight seconds and get your breath back slowly | leave the cloud, wait, or drink: a flask washes it off. A font too |
| **Puffballs** | They swell when somebody runs past or strikes them, then they burst | walk slowly behind the shield, or let them burst from afar |
| **Dust burns** | Any fire in a cloud makes it explode, and that hurts everybody in it | lure them into the dust, then light it |
| **Caps** | Big fungi that throw you high into the air. A fall on a cap does not hurt | steer in the air |
| **Vines** | You climb on them in every direction. Brown ones tear when you hang there too long | keep moving |

## 3. The monsters

All of them are modelled in Blender.

| Monster | From floor | Attacks | Right answer |
|---|---|---|---|
| **Graft**: a skull that walks on roots | 51 | bites, springs. It lies in the earth like an onion until you are near. Many | keep the shield up, hit what sticks out of the ground |
| **Pruner**: a tall man with long shears | 51 | two snips, then the wide cut (red) that takes a third of your life | roll through the wide cut |
| **Carrion Moth** | 52 | lets dust fall on you, swoops | strike it when it comes down |
| **Sower**: a swollen man with a sack | 53 | throws seeds that become puffballs, swings the sack (red). Bursts into dust when he dies | kill him last, or from afar, or with fire |
| **Strawman**: he hangs on his pole | 54 | cuts to both sides, falls on you with both blades. Light blows do not stop him. He burns well. Some are only straw | look for the one that breathes |
| **Briar Knight**: thorns that wear an armor | 56 | a lash that pulls you, sword cuts, thorns out of the earth (red) | stay close to him |

## 4. The ten floors

| Floor | Name | Its own idea | Ways |
|---|---|---|---|
| 51 | The Dead Orchard | Grafts between bare trees, the first vines | a wall of vines |
| 52 | The Seed Rows | moths over the beds | a gap crossed on caps |
| 53 | The Mushroom Cellar | sowers in the dark, dust everywhere | down below the roots, up on caps |
| 54 | The Scarecrow Field | which one breathes? The longest flat floor of the zone | a burrow |
| 55 | The Glasshouse | high and hot: two ways through, on the beams or through the dust | the hothouse |
| 56 | The Rose Walk | Briar Knights behind hedges of thorns | outside, on the wall, with wind |
| 57 | The Burial Beds | everybody sleeps in the earth | vines, then a deep gap |
| 58 | The Rain Cistern | the water of the garden: dive | a tunnel under water, water that rises |
| 59 | The Gardener's Way | all of it, the longest climb of the tower so far | vines and caps, 900 px high |
| 60 | The First Bed | the Rotting Gardener | - |

## 5. The boss: The Rotting Gardener

So old that his roses grow through him. He still prunes.

| Phase | What is new |
|---|---|
| 1 (100 to 66%) | A scythe: low sweep (jump), cut, the long pull. The can: a rain of dust in front of him. He **sows** a bed, and it blooms after a while: a thorn hedge, puffballs or Grafts. Strike the sprout first |
| 2 (66 to 33%) | **Roots** run through the earth and come up where you stand, in a row. He **plants himself** to heal from his flowers |
| 3 (below 33%) | His back blooms: heads fall from the branches and burst. He throws the scythe |

**Trap for him:** when he plants himself, a red flower opens at each end of the garden. Cut one, and he is torn open.

**Second life: The Garden.** The old man hangs in the branches like fruit. The tree gets up. Two walls of thorns close in, and the room gets smaller. Its arms sweep the floor, then the air. When it bends down to eat, the heart in the trunk is open.

## 6. Items

Reaping Scythe, Grafting Knife and Briar Staff (mage). Plague Mask, Bark Coat, Root Hands, Root Shoes, Moth Cloak, Hedge Shield, Seed Ring. For the mage: Sower's Robe. All of them keep dust away. Uniques: The Last Harvest (30% from the Gardener), Perennial, Pollen.

## 7. Built (28 December 2026)

- Measured with a test player who blocks, with the gear and the level of the floor (wins of 12, the boss of 24):

| Floor | 51 | 52 | 53 | 54 | 55 | 56 | 57 | 58 | 59 | 60 |
|---|---|---|---|---|---|---|---|---|---|---|
| Knight who blocks | 12 | 12 | 11 | 8 | 9 | 10 | 12 | 11 | 4 | 16 |
| Mage | 12 | - | 10 | - | - | 6 | 11 | - | 6 | 11 |

- The hardest floor is 59, on purpose the last one before the boss. Who only rolls wins nearly always against the Gardener.
- The first version was too easy with old gear. The monsters got about 15% more health and damage, and the new weapons and armor got better. With the gear of six floors earlier now 0 to 7 of 16 on most floors, on 51 and 55 about 10 of 16.
- Plants, caps, hedges and beds come from Blender (`art/blender/garden_things.py`), the dust from `art/scripts/dust.lua`.
- Music: a cradle song in six (`gardens`), the same bed with something that digs (`gardens_fight`), the same fast and then sung by the garden (`gardener`), and the air of the gardens (`air_gardens`).
