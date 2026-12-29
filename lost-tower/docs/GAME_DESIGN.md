# Lost Tower: Game Design

Version 2.0, 2026-12-25. Replaces `concept/LostTower-GameDesign.pdf` (2016).

Items marked **(proposed)** have not been confirmed yet. All numbers are starting values to tune by playing.

## 1. The game

Lost Tower is a dark 2D action RPG in pixel art. You are the gravedigger of a dead village. You climb a 100-floor tower with a shovel, gamble at a cursed chest on every floor, trade gear with other players, and try to kill the Death King. If you succeed, you decide what the next Death King will be.

- **Tone:** Dark Souls and Diablo 1. Grim and quiet, but movement and attacks must feel fluid.
- **Length:** at least 20 hours for a first climb.
- **Platform:** PC first, mobile later.
- **Engine:** Godot 4.8. Art in Aseprite.

## 2. Core loop

1. Prepare in the Village: choose what to carry and what to leave in the vault.
2. Climb: clear a floor, then gamble at its chest.
3. Win loot, or fight the floor's Elite.
4. Every 10 floors, kill a boss to open the next zone.
5. Return to the Village to upgrade, store and trade.

## 3. Combat

Built on `concept/Dark Souls Combat Mechanics.pdf`: every action has a cost, every enemy can kill you, and you win by timing, position and stamina. All numbers are in `sim/rules.gd`.

### What the hero can do

| Move | What it does |
|---|---|
| Light attack | fast, cheap, links into a chain |
| Heavy attack | twice the damage, breaks poise and shields |
| Charged attack | hold the heavy attack: up to 60% more damage and force |
| Running attack | attack while sprinting |
| Jump attack | heavy attack in the air, dangerous until he lands |
| Kick | attack while blocking: almost no damage, breaks any normal shield |
| Block | the shield stops 85% of the damage, from the front only, and costs stamina |
| Parry | raise the shield in the last 11 ticks (0.18 s) before the hit |
| Riposte | critical attack on an enemy that is open |
| Backstab | critical attack from behind on villagers and guards |
| Dodge roll | invulnerable for the first 0.3 s |
| Sprint | faster, uses stamina |

### Rules

- **Commitment:** a swing cannot be cancelled before it hits. After it, the hero can roll, block or attack again, sooner after light attacks than after heavy ones.
- **Stamina:** 100. With the sword a light attack costs 18, a heavy one 30, a roll 25, a block 7 plus 0.7 per damage, a sprint 12 per second. It refills after half a second of rest, and three times slower behind the shield. If a block uses the last of it, the guard breaks and the hero is helpless for a second.
- **Poise:** each hit has a force, each enemy has poise. When it breaks, small enemies stagger, and Elites and the boss are open. It recovers after 2.5 seconds without a hit.
- **Open:** after a parry, a broken shield or broken poise. A red mark shows it, and a light attack becomes a critical one.
- **Warnings:** a white flash just before an attack that can be parried, a red flash before one that cannot. The flash follows the real moment of the hit.
- **Parry limits:** tapping the shield again and again only blocks. Charges can be blocked but not parried. Waves on the floor run under the shield: jump.
- **The Widow** is opened by a parry after losing enough poise (about three parries), when she runs into the wall, or when a jump attack brings her down from the ceiling.
- **Weight:** a short pause on every hit, longer for heavy and critical ones, with knockback, sparks and a shaking camera.
- Buttons pressed slightly early still count, and a jump still works just after leaving a ledge.

## 4. The chest gamble

**The door up:** on a normal floor the player can open it as soon as they reach it, even with monsters alive. Then they go without the chest, which needs every monster dead. On a boss floor the door is locked until the boss is dead.

Every normal floor ends at a chest.

| Result | Chance | What happens |
|---|---|---|
| Win | 60% | Loot |
| Lose | 40% | The Elite wakes at 5x power |

The chest shows three bone reels: skull, coins, flask, jewel and blade. Each reel lands on its own. **Two or more skulls wake the Elite**, which gives exactly the 40%. On a win, every symbol shown is a reward, so one skull only means a smaller prize.

After losing, the player can fight the 5x Elite or pay in-game coins to roll its power again:

| New power | Chance |
|---|---|
| 2x | 35% |
| 3x | 40% |
| 4x | 25% |

The first roll costs 20 coins plus 4 per floor, and each extra roll costs three times more than the last one. The door is shut while the Elite is awake, and opens when it dies.

Elite power is split between health and damage, so 5x is dangerous without being slow:

| Power | Health | Damage | Extra | Loot |
|---|---|---|---|---|
| 2x | 1.6x | 1.25x | none | normal |
| 3x | 2.0x | 1.5x | one new attack | good |
| 4x | 2.5x | 1.6x | faster | great |
| 5x | 2.8x | 1.8x | summons a small spider twice | best |

Rules:

- Better loot for stronger Elites, so paying buys safety and not value.
- Odds are always shown.
- Boss floors have a safe chest that cannot wake an Elite.
- Only in-game currency. No real-money purchases of gambles, and no cash-out.

## 5. The tower

| Floors | Zone | Boss |
|---|---|---|
| 1-10 | Burial Cellars | The Brood Widow |
| 11-20 | Flooded Crypts | The Drowned Abbot |
| 21-30 | Bone Kitchens | Mother Gristle |
| 31-40 | Broken Barracks | The Headless Captain |
| 41-50 | Hall of Mirrors | The Faceless |
| 51-60 | Plague Gardens | The Rotting Gardener |
| 61-70 | Ember Forge | The Chained Smith |
| 71-80 | Black Library | The Blind Archivist |
| 81-90 | Blood Cathedral | The Choir |
| 91-100 | Throne of the Dead | The Death King |

- Killing a boss permanently opens a gate to the next zone. **(proposed)**
- Winning a floor (its chest or its Elite) opens the next one for good. From the Village you may start on any floor you have reached. **(proposed)**
- After each floor you can climb on or go home. Health is full on every new floor. Flasks are only refilled in the Village. **(proposed)**
- The same monster is equally strong on every floor. A floor gets harder through more monsters or a new, stronger kind. Coins grow with every floor.
- Floors 1 to 80 are made by hand. No two floors have the same shape: their stones are in `sim/halls.gd`, and a test compares them.
- Stairs lead down again from the start of every floor. **(proposed)** The monsters are back then, and so is the chest.

### Ways through a floor

Floors 1 to 10 teach the game and stay flat. From floor 11 on a floor has one or two **wings**: parts that go up, down or through water (`sim/wings.gd`). They make a floor two or three times as long, and every zone has its own.

| Zone | Wings |
|---|---|
| Flooded Crypts | tunnels under water with pockets of air, shafts with bats, galleries below the floor, water that rises and carries you |
| Bone Kitchens | chimneys that burn while you climb, meat lifts, gaps with a moving platform |
| Broken Barracks | the walls outside, with wind, ravens and broken bridges, mines with powder |
| Hall of Mirrors | rooms joined by mirrors, chandeliers that swing, floors of glass that fade |
| Plague Gardens | walls of vines, caps that throw you up, hothouses with dust, a tunnel under water, the longest climb so far |

- A fall of 150 px costs nothing, one of 420 px kills, and so does every pit.
- Under water the air lasts for a while, then he chokes. Lampreys hunt there.
- After a wing stands a **font**: once per visit it gives a quarter of your health and one flask. A long floor needs it.
- Bats strike who hangs on a ladder, ravens push.

### Bosses that get up again

From floor 20 on a boss dies twice, like many in Elden Ring. The music stops, its name is shown in gold, one flask fills again. Then it stands up with a new body, a new name and new blows. The Widow does not: she is the lesson.

| Boss | Second life | What is new |
|---|---|---|
| The Abbot, Drowned Twice | the choir in his chest | The water stays high. He counts to three with his bell, and at three light kills in the water: be in the air. Then he is open. A procession of his ghosts strikes one after the other. |
| Mother Gristle, Well Done | she burns | Every blow you do not block feeds her. Burning fat drops behind her. Three jumps in a row with fire to both sides, then her legs give way. |
| The Captain and His Company | four arms | Four blows in a row, the last one waits. He jumps out of sight and lands on you. Volleys walk through the room: go through them. |
| Everybody | the Faceless, mended with gold | It remembers those who died: the Widow, the Abbot, Gristle and the Captain come out of the dark for one blow each. |
| The Garden | the tree that hung the old man | Walls of thorns close in. Its arms sweep the floor, then the air. When it bends down to eat, the heart in the trunk is open. |
| The Masterpiece | the armor for the King, full of molten iron | It gets hotter with every blow, and when it is white it bursts: get away, or lead it into the water, where it cracks. An arm of iron along the ground, a breath of iron that stays on the floor. |

### Zone 1, Burial Cellars

| Floor | Name | Enemies |
|---|---|---|
| 1 | The First Step | spiders |
| 2 | The Webbed Crypt | more spiders, many on the ceiling |
| 3 | The Drains | rats |
| 4 | The Rotten Larder | rats, two spiders on the ceiling |
| 5 | The Open Graves | risen villagers |
| 6 | The Chapel of Ash | risen villagers and rats |
| 7 | The Guard Hall | tower guards |
| 8 | The Gaol | tower guards and risen villagers |
| 9 | The Last Watch | all of them, and the Elite is a random one |
| 10 | The Brood Nest | the Brood Widow |

| Enemy | How it fights | Elite, from 3x |
|---|---|---|
| Spider | jumps at you, some drop from the ceiling | spits venom |
| Rat | fast packs, bites and runs away | charges across the room, stunned if it hits a wall |
| Risen villager | hides in the ground, long pitchfork. Stands up once more unless you hit it while it lies down or kill it with a heavy or critical attack | smashes the floor, waves go both ways |
| Tower guard | walks up and down until it sees or hears you. Its shield stops light hits from the front. Break it with a heavy attack, a kick or many hits, parry its sword, or get behind it | dashes with its sword |

At 5x every Elite calls for help twice.

**What a boss needs.** At least five different attacks, one thing that only this boss does to the room, and one moment that the player can force: a trap for the boss. Each phase adds something new. A boss never uses the same trick twice in a row.

**The Brood Widow** (floor 10) owns the room. She stabs up to four times with her legs, spits venom, and jumps up to land on her own shadow, which sends waves along the floor.
- *Webs* rain on the floor. They slow the feet and make jumps low. A weapon cuts them, a roll tears them. When your feet are held, she runs at you.
- *The thread* ties you up, then she comes to bite. Every new key pulls you free faster. A shield stops it, a roll goes through it.
- *The run* (red). If she misses you and hits the wall, she lies open.
- *The kick* hits whoever stays behind her.
- From the second phase she lays eggs and walks on the ceiling, from where silk falls. A jump attack brings her down, and she is open.

**The Drowned Abbot** (floor 20) carries the bell of his abbey on his back. His swings and the water are in [the plan of zone 2](ZONE_2_PLAN.md).
- *Lost souls* circle him and then fly at you, one after the other. Strike one, and it flies back and hurts him.
- *Under the water* (phases 2 and 3) only his light moves. He comes up under you (red). If you ring the great bell while he is down there, he lies on dry stones and is open.
- *The echo* (phase 3): a ghost repeats each of his blows on the same place, less than a second later.

**Mother Gristle** (floor 30) has sewn two more arms onto her back. Her cleaver, ladle, hook and meals are in [the plan of zone 3](ZONE_3_PLAN.md).
- *The cleaver* flies through the room and comes back to her hand. Jump over it or block it, twice.
- *The jump* (red) shakes hams from the ceiling. A shadow shows where each one lands.
- *The grab* (red) goes past every sword, but not past a shield. She holds you, bites and heals. Break free, and she is open.
- *The breath* (red, phase 3) runs along the floor and lights the grease. At her feet nothing burns, and then she has no breath left and is open.

**The Faceless** copies another player's gear, stats, skills and habits, such as how often they dodge. Offline, it copies your own character.

## 6. Death and graves

When you die:

- You keep your character, level and everything in the vault.
- 20% of your coins fall out of your purse and stay in your grave.
- **What you wear stays on you**: weapons, armor, ring, all of it.
- What is in your **bag** goes into a grave at the place where you died. So put on what you love, and bring the rest to the vault.
- You wake in the Village.
- Digging up your grave gives the coins and the bag back. What finds no room lies on the ground.

The grave:

- For **1 hour** only you can dig it up.
- After 1 hour, **or if you die again**, any player can. The first to dig gets the items.
- The hour is real time, kept by the server when online.

Offline there are no other players, so an unprotected grave is robbed by a monster of that floor. It carries your items and coins until you kill it. **(proposed)**

You always have a basic shovel and a coffin lid, so you can never be left without a weapon or a shield.

## 6b. Who climbs

**The first menu** has Continue, Characters, Settings and Quit. Behind it stands the tower at night.

**Characters.** You can have several. Each has its own level, points, coins, clothes, bag, open floors and grave. **The vault is shared**, so one can leave gear there for another.

**Levels, like in MU Online.** Monsters give experience, weak ones almost nothing to a strong hero. Each level gives 5 points for four numbers (key C):

| Number | What it gives |
|---|---|
| Strength | damage, and what you can carry |
| Agility | faster blows, stamina and a little armor |
| Vitality | health |
| Energy | mana, staffs and skills |

**Too young. (proposed)** Every monster has a level, the same on every floor. Eight levels below it cost nothing. After that, each level you are behind makes it stand 1.6% longer and hit 3% harder. Somebody who clears each floor once stays inside these eight levels most of the time.

The highest level is 400, four for every floor. Levels are kept at death. **(proposed)**

**Two callings. (proposed)** Each has four skills, on keys 1 to 4, that open at level 5, 15, 35 and 60 and cost mana.

| Calling | How it fights | Skills |
|---|---|---|
| Knight | shield, parry, any blade | Whirl, Grave Wave, Iron Will, Burial |
| Mage | a staff that throws bolts, and a big slow orb. Few bones, much mana | Pillar of Fire, Blink, Soul Barrier, Grave Frost |

A mage has no shield. A bolt from the staff knocks thrown things out of the air instead: knives, crossbow bolts, embers, pots, splinters. Pillar of Fire and the big orb light grease, also under the mage.

## 7. Items and jewels

**What you wear.** Two weapons (Q swaps them), helm, armor, gloves, boots, cloak, shield and ring. Every piece except the ring is its own layer on the hero, so what you wear is what you see. A new gravedigger starts in an iron set and the torn cloak. **(proposed)**

**The bag** has 10x6 cells and the vault has three tabs of 10x11. Big items take more cells: a ring 1, a sword 1x3, a greatsword 2x4.

**Rarity.** Common, Uncommon, Rare, Epic and Legendary items have 0 to 4 random bonuses. Unique items have fixed ones. Higher floors roll higher numbers. Bonuses: damage, critical damage, poise break, health, stamina, armor, stamina recovery, coins found, health for each kill.

**What an item asks of you.** From the first floors on, items need a level and points in Strength, Agility or Energy, more for heavy and for late items. Staffs, hoods, robes and gowns are only for a Mage. What you cannot wear is marked red, and the screen says what is missing.

**Weight. (proposed)** You can carry 56 on your body, and a little more for each point of Strength. Above 70% you roll slower and shorter and recover stamina slowly. Above 100% you cannot sprint. The weapon on your back weighs nothing.

**Shields. (proposed)**

| Shield | Stops | Parry | Weight |
|---|---|---|---|
| Buckler | 70% | easiest | 2 |
| Coffin Lid | 85% | normal | 4 |
| Kite Shield | 93% | a little harder | 6 |
| Tower Shield | 100% | hard | 11 |

**Uniques so far. (proposed)** Widow's Fang (dagger, 30% from the Brood Widow), Red Eclipse (greatsword), The Old Friend (the unique shovel), Crown of the Buried, Ratskin Boots, Lid of the Last King.

**Items on the ground.** What monsters and chests give falls to the ground with a light in the colour of its rarity. Players can drop items too. Items left behind are gone when you leave the floor, and the stairs warn you.

### Jewels

| Jewel | Use | If it fails |
|---|---|---|
| Bless | +0 to +6, drop it on the item | never fails |
| Soul | +6 to +9, drop it on the item, 50% chance | at +6 the item falls to +5, at +7 and +8 to +0 |
| Chaos | +9 to +15, only on the Blacksmith's anvil | the item is destroyed |
| Gravedigger's Luck | lay it beside the anvil: +10% chance for one blow | used up |
| Coffin Nail | lay it beside the anvil: a failed item loses one level instead of breaking, never below +9 | used up |
| Creation | makes all bonuses of an item anew, as many as before | never fails, but you may get worse ones |
| Harmony | moves each bonus one step up or down | a bonus can get weaker |

**Steps.** Every bonus has a lowest and a highest value, and 10 steps between them, like the mods of Path of Exile. Creation is for finding the right bonuses, Harmony for their values. Unique items keep their bonuses, only Harmony works on them.

**Piles.** Jewels lie in piles of up to 30. Shift + click splits a pile in the middle.

The rules follow MU Online. The prices in coins, the drop chances and the lucky items are our own numbers. **(proposed)**

| Anvil | Chance | Chaos | Bless | Soul | Coins |
|---|---|---|---|---|---|
| +10 | 60% | 1 | 1 | 1 | 300 |
| +11 | 60% | 1 | 2 | 2 | 600 |
| +12 | 55% | 1 | 3 | 3 | 900 |
| +13 | 55% | 1 | 4 | 4 | 1200 |
| +14 | 50% | 1 | 5 | 5 | 1500 |
| +15 | 50% | 1 | 6 | 6 | 1800 |

- **Lucky items:** 16% of found items. They add 25% to the chance of a Soul and of the anvil.
- Jewels and coins are always used up, also when it fails. The screen shows the chance and the risk first, and the anvil asks twice.
- **Talismans** (like the Talisman of Luck and of Chaos Assembly in MU Online, decided 29 December 2026): bosses have one in 50%, a 4x Elite in 25%, a 5x Elite in 50%, the Blackmarket sometimes (30%). 60% are Luck, 40% are Nails. The keys F and X, or a click, lay them down. They stay for the next blow as long as you have more.
- Each level gives 10% more damage, and from +10 on 15%.
- **Where they come from:** 5% of normal monsters, chests, the Blackmarket, and the boss (one Bless, one Soul, and a Chaos half of the time).

- Jewels work on weapons and on every piece of armor, not on rings.
- Items glow at +7, +10 and +13, and other players can see it.
- Items and jewels can be traded freely. Death and the anvil remove or move items, which keeps the economy healthy.

### Weapons

The hero holds and swings each one in its own way:

| Weapon | Damage | Reach | Its own way to fight | Found |
|---|---|---|---|---|
| Shovel | 10 | long | 3 swings, overhead heavy | always yours, cannot be upgraded |
| Dagger | 9 | very short | 4 very quick stabs and cuts, criticals 6.5x (others 2 to 3x) | spiders (about 5%), chest, 50 coins |
| Small Axe | 16 | short | 2 strong swings, breaks poise quickly | villagers (about 5%), chest, 60 coins |
| Spear | 14 | very long | thrusts, attacks while the shield is up (so it has no kick) | chest, 160 coins |
| Sword | 18 | long | 3 fast swings, its heavy attack is a long thrust | guards (about 7%), chest, 5x Elite, the Widow, 220 coins |
| Greatsword | 33 | very long | 2 very slow swings that a hit does not stop, staggers almost anything | chest, 320 coins |

| Bell Mace | [zone 2](ZONE_2_PLAN.md) | short | breaks poise and guards | floor 12 |  |
| Billhook | zone 2 | very long | slow, wide | floor 15 |  |
| Great Cleaver | [zone 3](ZONE_3_PLAN.md) | short | heavy cuts | floor 21 |  |
| Roasting Spit | zone 3 | very long | thrusts | floor 23 |  |
| Grafting Sickle | [zone 6](ZONE_6_PLAN.md) | short | quick cuts, criticals | floor 51 |  |
| Reaping Scythe | zone 6 | very long | slow and wide | floor 53 |  |
| Branding Iron | [zone 7](ZONE_7_PLAN.md) | long | quick blows, burns | zone 7 |  |
| Anvil Maul | zone 7 | long | very slow, staggers almost anything | zone 7 |  |
| Headsman's Axe | axe line | long | strong swings at middle speed, breaks poise | floor 35 |  |
| Scarecrow's Stake | spear line | very long | thrusts behind the shield | floor 55 |  |
| Furnace Axe | axe line | long | like the Headsman's Axe | floor 65 |  |
| The Soldier's Lance | spear line | the longest | four thrusts behind the shield | floor 85 |  |
| Crownsplitter | axe line | very long | four heavy swings, the best axe | floor 95 |  |

A bow can follow in later zones.

Weapons can be switched at any time, except in the middle of an attack or roll.

## 8. The Village

- The Village lies at the foot of the tower. The tower is far wider than the screen and rises into the clouds, so the player always feels small.
- The houses stand on an old bridge, with dark space between them. The bridge ends before the tower, which stands on real ground: earth, roots and rock.
- **The Dark Forest** begins on the right side of the tower, behind the last lamp. It is empty for now: an open place in the middle is kept free for later, and thorns close the path at the end.
- No building has its name written on it. A forge, a beer mug, golden scales and an iron door say what it is.
- Everything must make sense: stairs lead somewhere, fires have a bowl, nothing hangs in the air.
- The game opens at the top of the tower and glides down to the hero. Any button skips it. Holding up climbs the tower with the camera: about 16 screens, 10 seconds.
- The tower has ten sections, one for every ten floors. From below: the gate with the stone kings, long banners, a ring of kings in niches, chains and cages, a burning wound, a giant crowned skull, a broken bridge, stone beasts, a hall where someone stands at the window, red banners under the storm. The user likes these as ideas for the zones above floor 10.
- **Every floor can be seen from outside:** ledges, columns, deep arches and small windows, all the way up. No windows at the foot, and no plain lit slits (removed at the wish of the user). Each ten floors have their own style. Real fires burn in some arches, statues stand in others.
- **The gate is open.** A long hall with torches goes into the dark. Two great fires, two stone kings and two red banners stand beside it. The sign of the tower is a sword that grows like a tree.
- **Nobody sees the top.** The wall goes on into heavy storm clouds, with a red light deep inside now and then. "The tower rises far beyond the clouds. No one knows what lies above the 100th floor."
- HUD: a flame in an iron ring that shrinks with your health, health and stamina bars (lost health stays yellow for a moment), coins at the top right, and a cross of four slots: shield, second weapon, weapon in hand, flask. The slots fade when the hero stands behind them. Under the bars: your grave with its minutes left, and a warning when you are too heavy.
- All frames, key caps and menus use the same old iron with gold corners (`art/scripts/hud.lua`, `view/frames.gd`).
- Every item screen shows damage, speed, reach, weight and bonuses, and compares the item with the one you wear.
- **Vault:** items stored here are safe from death.
- **Blacksmith:** sells common weapons and armor, works on +10 to +15 at his anvil, and buys items for 25% of their price. Better pieces appear when you reach floors 4, 6 and 8.
- **Blackmarket: (proposed)** 9 items with bonuses, a Bless and one more jewel, new after each trip to the tower. It charges 60% more and buys for 35%. It also sells a closed box: a random item, 60 coins and 12 more for each floor reached.
- **The Last Campfire (tavern): (proposed)** rumors that teach the game, one more flask for 15 coins, and a fire that fills your health.
- **Shaman:** sells potions and spells.
- **Market and chat:** online stage.

## 9. The Death King

- Whoever kills him sets up the next one: stats, attacks, phases and look.
- The setup has a fixed budget of points, so he is never impossible and never trivial. **(proposed)**
- The ruler must beat their own King before he goes live. **(proposed)**
- A reign lasts up to one week. The King grows a little weaker each day. **(proposed)**
- The first 24 hours are protected: the fastest killer becomes heir. After that, the first kill takes the throne. **(proposed)**
- The ruler picks one Royal Decree, a rule that changes the tower for everyone. **(proposed)**
- Players keep their characters, so the King is a separate creation and not the player's character. To stop one person ruling forever, a ruler cannot take the throne twice in a row. **(proposed)**

## 10. Online and cheating

Players climb alone. Trading, graves, Kings and chat connect them.

- **The server decides:** gambles, drops, inventory, jewels, market, graves and Kings.
- **The player's PC runs:** combat. The server checks for impossible results and replays recorded inputs for King kills.
- Offline characters never go online.

To make this possible, from the first prototype:

- Game rules live in `sim/`, with no graphics, a fixed 60 steps per second and seeded randomness. A server can run the same code.
- `view/` only draws what the simulation says.
- All loot and gambling goes through one service, local now and remote later.

## 11. Art

- 640x360, scaled by whole numbers.
- Style target: `concept/style_reference.png` and the Village and inventory pictures in `concept/`. A dying sun with a thin ember ring, ruined gothic stone, vines.
- **Dark and cold:** grey-blue mist, stone that is almost black, and only a few small fires give warm light. Not purple and not bright. Places far from any fire are almost black, but the hero and the monsters can always be seen. `view/mood.gdshader` keeps the whole game in these colours.
- The hero is never one finished picture: body and gear are always separate layers.
- Nothing flat: each sprite has 6 to 9 tones per material and a light map, so torches light the correct side.
- Outdoor scenery has several layers that move at different speeds, with fog between them.
- The hero is a lean knight in worn plate armour: small steel helm, long legs, torn red cape. Never bulky.
- Motion is drawn between simulation steps, so it stays smooth on fast screens.
- Bright red is for blood, danger, Elites and the hero's cape.
- Player about 56 px tall. Death King about 240 px and wider than any other boss.

### Sound and feedback

- All sounds and music come from our own scripts (`art/sounds/`), so there are no licences.
- Music: Village, floors 1-5, floors 6-9, one theme for each later zone, Elite, and one piece for each boss. On the floors, drums join in when a fight starts. Before the boss and after death it is silent, only the air of the tower.
- Every action answers with a sound and a small movement: coins jump and fly to the purse, jewels pulse, the anvil shakes, an empty flask says so, the heart beats when health is low.
- Settings: volume of all, music and effects, shaking, full screen.

## 12. Build order

1. **Prototype:** floor 1, the chest gamble, the Elite Spider, death and graves, a simple vault.
2. **Offline MVP:** floors 1-10, the Brood Widow, the Village, jewels, sound.
3. **Online:** accounts, shared graves, the Faceless, the Death King.
4. **MMO:** market and chat, with moderation.

**All ten zones are built. Zones 2 to 10:** [Flooded Crypts](ZONE_2_PLAN.md) (floors 11-20), [Bone Kitchens](ZONE_3_PLAN.md) (21-30), [Broken Barracks](ZONE_4_PLAN.md) (31-40) and [Hall of Mirrors](ZONE_5_PLAN.md) (41-50) and [Plague Gardens](ZONE_6_PLAN.md) (51-60) and [Ember Forge](ZONE_7_PLAN.md) (61-70) and [Black Library](ZONE_8_PLAN.md) (71-80), [Blood Cathedral](ZONE_9_PLAN.md) (81-90) and [Throne of the Dead](ZONE_10_PLAN.md) (91-100). Still to come: setting up the next King (needs the online game), and the dark forest.

Then zones 8 to 10. Skeletons with sword and shield come after floor 10, drawn after the two GIFs in `concept/`.

Done so far: step 1, and floors 1-10 with the Brood Widow. The Village, the jewels and the sound are done too, so the offline MVP can be played from start to end. Now: [zone 2, floors 11-20](ZONE_2_PLAN.md). Floor 11 and the Bone Warrior are built, without water yet.

**Ten floors, one boss.** Every zone is about its boss. You see its signs from the first floor, and they come closer. But every floor has its own place, its own fight and one thing you remember. No floor may feel like the one before.

| Floor | Place | Its own fight | What you see of the Widow |
|---|---|---|---|
| 1 | The First Step | spiders from the ceiling | the first webs, one bundle of silk |
| 2 | The Webbed Crypt | more spiders, dark | those who did not climb far |
| 3 | The Drains | packs of rats that bite and run | webs in the grates, eggs in the wet corners |
| 4 | The Rotten Larder | rats on many levels | somebody keeps food here, wrapped in silk |
| 5 | The Open Graves | the dead stand up again | she lays her eggs where the dead were |
| 6 | The Chapel of Ash | villagers, rats and spiders at once | they prayed to her: she is in the glass |
| 7 | The Guard Hall | shields | her mark is painted on the banners |
| 8 | The Gaol | shields and the dead, on small ledges | the prisoners were given to her |
| 9 | The Last Watch | everything together | webs and eggs everywhere: her door |
| 10 | The Brood Nest | the Widow | she sleeps |

**How floors get harder:** the same monster is always the same, from floor 1 to the top. A floor is harder because there are more of them or a new, stronger kind.
