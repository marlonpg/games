extends RefCounted
## Every number that decides how the game plays. Shared by the client and, later, the server.

const TICKS := 60
const DT := 1.0 / 60.0
const GROUND := 304.0

const SPECIES := {"spider": "Spider", "rat": "Rat", "villager": "Villager", "guard": "Guard", "warrior": "Bone Warrior", "wretch": "Bone Wretch", "drowned": "Drowned Monk", "eel": "Grave Eel", "cantor": "Bone Cantor", "scullion": "Scullion", "butcher": "Butcher", "tallow": "Tallow Man", "hound": "Gristle Hound", "stoker": "Stoker", "deserter": "Deserter", "arbalest": "Crossbowman", "halberdier": "Halberdier", "drummer": "Old Drummer", "sapper": "Sapper", "captain": "Headless Captain", "bat": "Bat", "raven": "Raven", "lamprey": "Lamprey", "shardling": "Shardling", "porcelain": "Porcelain Dancer", "silver": "Silver Knight", "chamberlain": "Chamberlain", "reflection": "Reflection", "faceless": "Faceless", "graft": "Graft", "pruner": "Pruner", "moth": "Carrion Moth", "sower": "Sower", "strawman": "Strawman", "briar": "Briar Knight", "gardener": "Rotting Gardener", "clinker": "Clinker", "striker": "Striker", "ashwing": "Ashwing", "thrall": "Thrall", "bellows": "Bellows", "hollow": "Hollow Plate", "chained": "Chained Smith", "gristle": "Mother Gristle", "widow": "Widow", "abbot": "Abbot", "inkling": "Inkling", "scribe": "Scribe", "folio": "Folio", "lector": "Lector", "binder": "Binder", "snuffer": "Snuffer", "archivist": "Blind Archivist", "penitent": "Penitent", "thurifer": "Thurifer", "seraph": "Seraph", "votary": "Votary", "templar": "Templar", "bishop": "Bishop of Blood", "choir": "The Choir", "king": "The Death King"}

## One boss for every ten floors. robber: who carries your things if you die there.
const BOSSES := {
	"widow": {"wakes": "Mother of the cellars", "dead": "The Widow is dead", "after": "The Reliquary is safe today", "chest": "The Widow kept it fed. No skulls today.", "robber": "spider", "unique": "fang"},
	"abbot": {"wakes": "He locked the doors himself", "again": "The whole choir is in his chest", "dead": "The Abbot is silent", "after": "The water goes down", "chest": "It was under water for years. No skulls today.", "robber": "drowned", "unique": "evensong"},
	"gristle": {"wakes": "You are late for dinner", "again": "Now she is the dinner, and the fire", "dead": "Mother Gristle is dead", "after": "The ovens go cold", "chest": "She kept the best pieces here. No skulls today.", "robber": "scullion", "unique": "motherly"},
	"captain": {"wakes": "Nobody leaves", "again": "Every man lent him an arm", "dead": "The Captain is relieved", "after": "They may go home now", "chest": "The pay of the company. Nobody came for it. No skulls today.", "robber": "deserter", "unique": "lastorder"},
	"faceless": {"wakes": "It has been practising", "again": "It remembers all who died here", "dead": "Nobody is dead", "after": "And the mirrors are only glass", "chest": "In the lid you see your own face. No skulls today.", "robber": "porcelain", "unique": "noface"},
	"gardener": {"wakes": "He is still planting", "again": "It was never the man", "dead": "The Gardener is earth", "after": "Nothing grows here tonight", "chest": "He buried it, and it did not grow. No skulls today.", "robber": "graft", "unique": "harvest"},
	"chained": {"wakes": "The armor is not finished", "again": "Now it fits", "dead": "The forge is cold", "after": "He may put the hammer down", "chest": "He was paid, every year. He never opened it. No skulls today.", "robber": "clinker", "unique": "kingsorder"},
	"archivist": {"wakes": "Quiet, please", "again": "Now he sees", "dead": "The book is closed", "after": "You may speak", "chest": "Your name is the last one in it. No skulls today.", "robber": "inkling", "unique": "hush"},
	"choir": {"wakes": "All rise", "again": "She sang before there was a tower", "dead": "The Choir is silent", "after": "Listen. Nothing", "chest": "The offering. It was meant for somebody else. No skulls today.", "robber": "penitent", "unique": "amen"},
	"king": {"wakes": "You are late. There is work", "again": "He was a king before he was a gravedigger", "dead": "The King is dead", "after": "Somebody has to dig", "chest": "It is the box you brought your lunch in. No skulls today.", "robber": "penitent", "unique": "lastgrave"},
}

## force: how much poise a hit takes. crit: damage of a backstab or riposte, times the weapon damage.
const WEAPONS := {
	"shovel": {"name": "Shovel", "dmg": 10, "reach": 46, "windup": 11, "active": 5, "recover": 18, "cost": 18, "force": 10.0, "crit": 3.0, "price": 0, "blunt": true,
		"light": ["slash", "rise", "smash"], "heavy": "heavy", "run": "sweep", "about": "Slow and honest. Always yours."},
	"dagger": {"name": "Dagger", "dmg": 9, "reach": 30, "windup": 6, "active": 4, "recover": 12, "cost": 11, "force": 5.0, "crit": 6.5, "price": 50,
		"light": ["stab", "thrust", "slash", "rise"], "heavy": "lunge", "run": "dash", "about": "Very fast and short. Terrible backstabs."},
	"axe": {"name": "Small Axe", "dmg": 16, "reach": 38, "windup": 13, "active": 5, "recover": 20, "cost": 22, "force": 16.0, "crit": 2.6, "price": 60,
		"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "Short and strong. Staggers quickly."},
	"spear": {"name": "Spear", "dmg": 14, "reach": 58, "windup": 11, "active": 4, "recover": 18, "cost": 17, "force": 9.0, "crit": 3.0, "price": 160, "poke": true,
		"light": ["thrust", "stab", "thrust"], "heavy": "lunge", "run": "dash", "about": "Long reach. Attacks from behind the shield."},
	"sword": {"name": "Sword", "dmg": 18, "reach": 46, "windup": 8, "active": 5, "recover": 15, "cost": 18, "force": 10.0, "crit": 3.0, "price": 220,
		"light": ["slash", "rise", "smash"], "heavy": "lunge", "run": "sweep", "about": "Fast and balanced. Its heavy attack is a long thrust."},
	"greatsword": {"name": "Greatsword", "dmg": 33, "reach": 62, "windup": 19, "active": 6, "recover": 28, "cost": 32, "force": 26.0, "crit": 2.2, "price": 320, "armor": true,
		"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "Very slow. Light hits do not stop its swing."},
	"mace": {"name": "Bell Mace", "dmg": 24, "reach": 46, "windup": 14, "active": 5, "recover": 20, "cost": 20, "force": 20.0, "crit": 2.4, "price": 380, "blunt": true,
		"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "Short and heavy. Bones do not like it."},
	"halberd": {"name": "Billhook", "dmg": 25, "reach": 66, "windup": 16, "active": 5, "recover": 24, "cost": 26, "force": 16.0, "crit": 2.4, "price": 420,
		"light": ["thrust", "slash", "sweep"], "heavy": "heavy", "run": "dash", "about": "The monks pulled bodies out of the water with it."},
	"cleaver": {"name": "Great Cleaver", "dmg": 29, "reach": 42, "windup": 12, "active": 5, "recover": 19, "cost": 22, "force": 17.0, "crit": 2.8, "price": 680,
		"light": ["rise", "slash", "smash"], "heavy": "heavy", "run": "dash", "about": "It has cut worse things than bread."},
	"spit": {"name": "Roasting Spit", "dmg": 25, "reach": 64, "windup": 11, "active": 4, "recover": 17, "cost": 19, "force": 11.0, "crit": 3.0, "price": 720, "poke": true,
		"light": ["stab", "stab", "sweep"], "heavy": "lunge", "run": "dash", "about": "Still warm. Attacks from behind the shield."},
	# staffs: magic is their damage (energy), and their blows fly. bolt: how it looks
	"branch": {"name": "Gallows Branch", "dmg": 12, "reach": 44, "windup": 13, "active": 4, "recover": 22, "cost": 11, "force": 6.0, "crit": 2.6, "price": 0, "magic": true, "fast": 290.0, "bolt": 0,
		"light": ["bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "Something still hangs on it. Always yours."},
	"candle": {"name": "Candle Staff", "dmg": 14, "reach": 46, "windup": 12, "active": 4, "recover": 20, "cost": 12, "force": 7.0, "crit": 2.6, "price": 210, "magic": true, "fast": 310.0, "bolt": 0,
		"light": ["bolt", "bolt"], "heavy": "orb", "run": "dash", "about": "Nobody lit it, and nobody can blow it out."},
	"crosier": {"name": "Drowned Crosier", "dmg": 19, "reach": 48, "windup": 13, "active": 4, "recover": 19, "cost": 12, "force": 9.0, "crit": 2.6, "price": 400, "magic": true, "fast": 300.0, "bolt": 1,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "The lost hear it, and come."},
	"marrow": {"name": "Marrow Staff", "dmg": 30, "reach": 48, "windup": 12, "active": 4, "recover": 19, "cost": 13, "force": 11.0, "crit": 2.6, "price": 720, "magic": true, "fast": 330.0, "bolt": 2,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "dash", "about": "One long bone. Nobody knows whose."},
	"beacon": {"name": "Beacon Staff", "dmg": 44, "reach": 50, "windup": 12, "active": 4, "recover": 18, "cost": 13, "force": 13.0, "crit": 2.6, "price": 1100, "magic": true, "fast": 340.0, "bolt": 3,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "It called for help. Something came."},
	"mirror": {"name": "Mirror Staff", "dmg": 45, "reach": 50, "windup": 11, "active": 4, "recover": 18, "cost": 14, "force": 15.0, "crit": 2.6, "price": 1700, "magic": true, "fast": 370.0, "bolt": 4,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "dash", "about": "You see yourself in it, a moment too late."},
	"thorn": {"name": "Briar Staff", "dmg": 69, "reach": 52, "windup": 11, "active": 4, "recover": 17, "cost": 14, "force": 17.0, "crit": 2.6, "price": 2500, "magic": true, "fast": 380.0, "bolt": 5,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "It has roots in your hand now."},
	# the gardens
	"sickle": {"name": "Grafting Sickle", "dmg": 63, "reach": 44, "windup": 7, "active": 4, "recover": 12, "cost": 16, "force": 10.0, "crit": 4.2, "price": 2400,
		"light": ["slash", "rise", "slash", "sweep"], "heavy": "heavy", "run": "sweep", "about": "It joined many things that should not grow together."},
	"scythe": {"name": "Reaping Scythe", "dmg": 98, "reach": 72, "windup": 18, "active": 6, "recover": 26, "cost": 33, "force": 30.0, "crit": 2.5, "price": 2600, "armor": true,
		"light": ["sweep", "slash"], "heavy": "heavy", "run": "sweep", "about": "Made for wheat. Nobody planted wheat."},
	# the forge
	"brand": {"name": "Branding Iron", "dmg": 84, "reach": 47, "windup": 7, "active": 4, "recover": 13, "cost": 17, "force": 11.0, "crit": 3.6, "price": 3200,
		"light": ["slash", "thrust", "rise", "sweep"], "heavy": "lunge", "run": "dash", "about": "Everybody in the forge wears its mark. You will know it when you see it."},
	"maul": {"name": "Anvil Maul", "dmg": 130, "reach": 54, "windup": 20, "active": 6, "recover": 27, "cost": 35, "force": 40.0, "crit": 2.2, "price": 3500, "armor": true, "blunt": true,
		"light": ["smash", "sweep"], "heavy": "heavy", "run": "sweep", "about": "An anvil on a stick. Nobody asked the anvil."},
	"crucible": {"name": "Crucible Staff", "dmg": 88, "reach": 52, "windup": 14, "active": 4, "recover": 14, "cost": 15, "force": 19.0, "crit": 2.6, "price": 3300, "magic": true, "fast": 390.0, "bolt": 6,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "What is in it was a crown yesterday."},
	# the library
	"quill": {"name": "Quill Lance", "dmg": 104, "reach": 68, "windup": 9, "active": 4, "recover": 15, "cost": 19, "force": 13.0, "crit": 3.8, "price": 3900, "poke": true,
		"light": ["thrust", "stab", "thrust"], "heavy": "lunge", "run": "dash", "about": "What it writes stays written. It attacks from behind the shield."},
	"tome": {"name": "Chained Book", "dmg": 164, "reach": 58, "windup": 20, "active": 6, "recover": 26, "cost": 36, "force": 44.0, "crit": 2.2, "price": 4200, "armor": true, "blunt": true,
		"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "Knowledge is heavy. This is the first volume."},
	"inkwell": {"name": "Inkwell Staff", "dmg": 111, "reach": 52, "windup": 15, "active": 4, "recover": 12, "cost": 15, "force": 20.0, "crit": 2.6, "price": 4000, "magic": true, "fast": 400.0, "bolt": 7,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "Do not look into it. It looks back."},
	# the cathedral
	"nail": {"name": "Martyr's Nail", "dmg": 162, "reach": 68, "windup": 7, "active": 4, "recover": 12, "cost": 18, "force": 12.0, "crit": 4.6, "price": 4700,
		"light": ["stab", "thrust", "slash", "stab"], "heavy": "lunge", "run": "dash", "about": "There were three of them. Two are still where they were."},
	"cross": {"name": "Processional Cross", "dmg": 204, "reach": 62, "windup": 20, "active": 6, "recover": 27, "cost": 37, "force": 50.0, "crit": 2.2, "price": 5000, "armor": true, "blunt": true,
		"light": ["sweep", "smash"], "heavy": "heavy", "run": "sweep", "about": "It went in front of everybody. Now it goes in front of you."},
	"censer": {"name": "Censer Staff", "dmg": 164, "reach": 52, "windup": 10, "active": 4, "recover": 15, "cost": 15, "force": 21.0, "crit": 2.6, "price": 4800, "magic": true, "fast": 410.0, "bolt": 8,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "sweep", "about": "The smoke goes where you look."},
	# the court of the dead
	"regent": {"name": "Sword of the Kings", "dmg": 222, "reach": 56, "windup": 8, "active": 5, "recover": 13, "cost": 19, "force": 15.0, "crit": 3.9, "price": 5800,
		"light": ["slash", "rise", "thrust", "sweep"], "heavy": "heavy", "run": "sweep", "about": "The crown goes from head to head. This went with it, the other way."},
	"spade": {"name": "The First Shovel", "dmg": 288, "reach": 64, "windup": 21, "active": 6, "recover": 27, "cost": 38, "force": 56.0, "crit": 2.2, "price": 6200, "armor": true, "blunt": true,
		"light": ["smash", "sweep"], "heavy": "heavy", "run": "sweep", "about": "It is your shovel. It was his before, and somebody's before him."},
	"gravelamp": {"name": "Grave Lantern", "dmg": 264, "reach": 52, "windup": 9, "active": 4, "recover": 16, "cost": 15, "force": 23.0, "crit": 2.6, "price": 5900, "magic": true, "fast": 420.0, "bolt": 9,
		"light": ["bolt", "bolt", "bolt"], "heavy": "orb", "run": "dash", "about": "The light is green, and everything it falls on remembers."},
	# axes and spears for the way up: an axe breaks a stance, a spear strikes from behind the shield
	"headsman": {"name": "Headsman's Axe", "dmg": 45, "reach": 47, "windup": 12, "active": 5, "recover": 19, "cost": 23, "force": 23.0, "crit": 2.8, "price": 1200,
		"light": ["slash", "smash", "sweep"], "heavy": "heavy", "run": "sweep", "about": "He was a careful man. It never needed a second blow."},
	"stake": {"name": "Scarecrow's Stake", "dmg": 70, "reach": 68, "windup": 10, "active": 4, "recover": 16, "cost": 18, "force": 13.0, "crit": 3.2, "price": 2500, "poke": true,
		"light": ["thrust", "stab", "sweep"], "heavy": "lunge", "run": "dash", "about": "Something hung on it for a whole summer, and then it climbed down."},
	"furnace": {"name": "Furnace Axe", "dmg": 118, "reach": 50, "windup": 12, "active": 5, "recover": 19, "cost": 25, "force": 28.0, "crit": 2.8, "price": 3400,
		"light": ["slash", "rise", "smash"], "heavy": "heavy", "run": "sweep", "about": "They forgot to let it cool down. That was forty years ago."},
	"lance": {"name": "The Soldier's Lance", "dmg": 176, "reach": 73, "windup": 9, "active": 4, "recover": 15, "cost": 20, "force": 17.0, "crit": 3.8, "price": 4900, "poke": true,
		"light": ["thrust", "stab", "thrust", "sweep"], "heavy": "lunge", "run": "dash", "about": "He only wanted to see if the man was really dead."},
	"splitter": {"name": "Crownsplitter", "dmg": 272, "reach": 55, "windup": 12, "active": 5, "recover": 19, "cost": 27, "force": 34.0, "crit": 2.8, "price": 6000,
		"light": ["smash", "slash", "rise", "smash"], "heavy": "heavy", "run": "sweep", "about": "Three Kings asked who was at the door."},
	# the barracks and the hall of mirrors
	"saber": {"name": "Officer's Saber", "dmg": 34, "reach": 46, "windup": 8, "active": 5, "recover": 14, "cost": 19, "force": 12.0, "crit": 3.1, "price": 1050,
		"light": ["slash", "rise", "sweep"], "heavy": "heavy", "run": "sweep", "about": "Quick, and polished every morning."},
	"hammer": {"name": "Gate Hammer", "dmg": 50, "reach": 48, "windup": 19, "active": 6, "recover": 27, "cost": 33, "force": 34.0, "crit": 2.2, "price": 1150, "armor": true, "blunt": true,
		"light": ["smash", "slash"], "heavy": "heavy", "run": "sweep", "about": "It opened the gate from the inside."},
	"rapier": {"name": "Silver Rapier", "dmg": 38, "reach": 56, "windup": 7, "active": 4, "recover": 13, "cost": 17, "force": 9.0, "crit": 4.4, "price": 1650, "poke": true,
		"light": ["stab", "thrust", "stab"], "heavy": "lunge", "run": "dash", "about": "For duels with somebody who knows every move."},
	"shard": {"name": "Great Shard", "dmg": 66, "reach": 62, "windup": 17, "active": 6, "recover": 25, "cost": 32, "force": 30.0, "crit": 2.4, "price": 1750, "armor": true,
		"light": ["slash", "smash"], "heavy": "heavy", "run": "sweep", "about": "One splinter of the great mirror. It still shows the room."},
}

## What each move does with the numbers of the weapon. anim is the row of drawings.
## next and free: parts of the recovery after which you can attack again, or roll and block.
const MOVE := {"anim": 0, "windup": 1.0, "recover": 1.0, "dmg": 1.0, "force": 1.0, "cost": 1.0, "reach": 0, "lunge": 150.0,
	"top": 54.0, "tall": 52.0, "next": 0.35, "free": 0.3, "heavy": false, "charge": false, "spell": ""}
const MOVES := {
	"slash": {},
	"rise": {"anim": 1, "windup": 0.8, "lunge": 165.0},
	"smash": {"anim": 2, "windup": 1.45, "dmg": 1.6, "force": 1.7, "cost": 1.15, "lunge": 215.0},
	"thrust": {"anim": 3, "windup": 0.95, "recover": 0.95, "reach": 8, "lunge": 175.0, "top": 46.0, "tall": 34.0},
	"stab": {"anim": 4, "windup": 0.8, "recover": 0.85, "dmg": 0.9, "reach": 4, "lunge": 120.0, "top": 46.0, "tall": 40.0},
	"heavy": {"anim": 5, "windup": 1.9, "recover": 1.5, "dmg": 2.0, "force": 2.6, "cost": 1.75, "reach": 4, "lunge": 200.0, "top": 62.0, "tall": 60.0,
		"next": 0.6, "free": 0.5, "heavy": true, "charge": true},
	"lunge": {"anim": 5, "windup": 1.9, "recover": 1.5, "dmg": 1.8, "force": 2.2, "cost": 1.65, "reach": 12, "lunge": 330.0, "top": 46.0, "tall": 34.0,
		"next": 0.6, "free": 0.5, "heavy": true, "charge": true},
	"sweep": {"anim": 6, "windup": 0.9, "recover": 1.15, "dmg": 1.35, "force": 1.7, "cost": 1.2, "lunge": 290.0, "next": 0.5, "free": 0.4},
	"dash": {"anim": 6, "windup": 0.9, "recover": 1.15, "dmg": 1.35, "force": 1.7, "cost": 1.2, "reach": 8, "lunge": 330.0, "top": 46.0, "tall": 34.0, "next": 0.5, "free": 0.4},
	"jump": {"anim": 7, "windup": 0.9, "recover": 1.3, "dmg": 1.7, "force": 2.4, "cost": 1.4, "lunge": 0.0, "top": 46.0, "tall": 54.0, "next": 0.6, "free": 0.5, "heavy": true},
	"bolt": {"anim": 4, "lunge": 0.0, "next": 0.5, "free": 0.35, "spell": "bolt"},
	"orb": {"anim": 5, "windup": 1.9, "recover": 1.4, "dmg": 1.9, "force": 2.6, "cost": 1.6, "lunge": 0.0, "next": 0.6, "free": 0.5, "heavy": true, "charge": true, "spell": "orb"},
	"poke": {"anim": 8, "windup": 1.0, "recover": 1.1, "dmg": 0.75, "force": 0.8, "reach": 4, "lunge": 60.0, "top": 46.0, "tall": 34.0, "next": 0.6},
}
## The same for every weapon. It hurts nobody, but no shield survives it.
const KICK := {"name": "kick", "anim": 9, "windup": 9, "active": 4, "recover": 18, "dmg": 0.25, "force": 9.0, "cost": 12.0, "reach": 34, "lunge": 90.0,
	"top": 40.0, "tall": 34.0, "next": 0.5, "free": 0.5, "heavy": false, "charge": false, "armor": false, "spell": ""}
const CANCEL_MOVE := 0.6
const CHARGE_TICKS := 38
const CHARGE_DMG := 0.6   # added to a heavy attack that is fully charged
const CHARGE_FORCE := 0.6

const REGEN := 0.85       # stamina per tick
const REGEN_GUARD := 0.28
const SPRINT_COST := 12.0 # per second
const BLOCK_COST := 7.0
const BLOCK_COST_DMG := 0.7
const PARRY_WAIT := 40    # raising the shield again sooner is only a block
const BACKSTAB := 0.8     # of a riposte

const MANA := 0.022       # per tick, and a little more for who has much of it
const MANA_PART := 0.00022
const MANA_KILL := 4.0
const FLASK_MANA := 30.0

const FLASKS := 3
const FLASK_MAX := 5
const FLASK_HEAL := 45.0
const ROLL_COST := 25.0

## Elite power. Health times damage is close to the power number.
const ELITE := {
	1: {"hp": 1.0, "dmg": 1.0},
	2: {"hp": 1.6, "dmg": 1.25},
	3: {"hp": 2.0, "dmg": 1.5},
	4: {"hp": 2.5, "dmg": 1.6},
	5: {"hp": 2.8, "dmg": 1.8},
}

## Each reel lands on its own. Two or more skulls wake the Elite: 3p^2 - 2p^3 = 40% at p = 0.433.
const REEL := {"skull": 433, "coins": 290, "flask": 107, "jewel": 100, "gear": 70}
const ELITE_ROLL := {2: 35, 3: 40, 4: 25}
const ELITE_ROLL_COST := 20
const ELITE_LOOT := {2: 2, 3: 3, 4: 4, 5: 6}

const DEATH_COIN_LOSS := 0.2
const GRAVE_SECONDS := 3600

## Jewels, like in MU Online. Bless never fails up to +6. Soul goes from +6 to +9: when the first of these
## three steps fails the item loses one level, later it goes back to +0. After +9 only the blacksmith can help,
## and there a failure destroys the item. A lucky item has 25 more in 100 at every step.
const BLESS_MAX := 6
const SOUL_MAX := 9
const PLUS_MAX := 15
const SOUL_CHANCE := 50
const LUCK := 25
const LUCKY_ITEM := 16 # in 100: how many items are found lucky
## What the blacksmith needs for each level, and the chance.
const FORGE := {
	10: {"chance": 60, "chaos": 1, "bless": 1, "soul": 1, "coins": 300},
	11: {"chance": 60, "chaos": 1, "bless": 2, "soul": 2, "coins": 600},
	12: {"chance": 55, "chaos": 1, "bless": 3, "soul": 3, "coins": 900},
	13: {"chance": 55, "chaos": 1, "bless": 4, "soul": 4, "coins": 1200},
	14: {"chance": 50, "chaos": 1, "bless": 5, "soul": 5, "coins": 1500},
	15: {"chance": 50, "chaos": 1, "bless": 6, "soul": 6, "coins": 1800},
}
## Which jewel you find, by weight, and how often a monster has one (in 100).
const JEWEL := {"bless": 50, "soul": 27, "chaos": 10, "creation": 7, "harmony": 6}
const FORGE_JEWELS := ["chaos", "bless", "soul"]
## Talismans for the anvil, like the two of MU Online. Each works for one blow, and is used up by it. charm: more luck.
## nail: a failure costs one level, and not the item. Below +9 it never falls.
const CHARM := 10
const TALISMAN := {"charm": 60, "nail": 40} # which one you find, by weight
const TALISMAN_CHANCE := {"boss": 50, 4: 25, 5: 50, "market": 30}
const STACK := 30 # so many jewels of one kind lie in one cell
## A Jewel of Harmony moves every bonus of an item by itself: steps and weights.
const HARMONY := {-1: 42, 1: 46, 2: 12}
const JEWEL_CHANCE := 5

## What normal enemies carry most often, and how often they drop anything (in 100).
const DROPS := {"spider": "dagger", "villager": "axe", "guard": "sword", "warrior": "sword", "wretch": "dagger", "scullion": "dagger", "butcher": "cleaver", "stoker": "spit", "deserter": "saber", "halberdier": "headsman", "sapper": "hammer", "porcelain": "rapier", "silver": "shard", "pruner": "sickle", "strawman": "stake", "briar": "scythe", "striker": "maul", "thrall": "brand", "hollow": "furnace", "scribe": "quill", "binder": "tome", "snuffer": "inkwell", "penitent": "nail", "thurifer": "censer", "votary": "lance", "templar": "cross", "bishop": "censer", "king": "spade"}
const DROPS_LAST := ["regent", "spade", "gravelamp", "splitter"] # what the ghosts of the last floors have in their hands
const DROP_CHANCE := {"spider": 16, "rat": 7, "villager": 18, "guard": 24, "warrior": 20, "wretch": 8, "drowned": 22, "eel": 10, "cantor": 26, "scullion": 8, "butcher": 26, "tallow": 20, "hound": 8, "stoker": 20, "deserter": 9, "arbalest": 20, "halberdier": 26, "drummer": 24, "sapper": 20, "shardling": 8, "porcelain": 18, "silver": 28, "chamberlain": 26, "reflection": 10, "bat": 5, "raven": 8, "lamprey": 12, "graft": 8, "pruner": 20, "moth": 8, "sower": 20, "strawman": 26, "briar": 28, "clinker": 8, "striker": 20, "ashwing": 8, "thrall": 20, "bellows": 22, "hollow": 30, "inkling": 7, "scribe": 20, "folio": 8, "lector": 22, "binder": 28, "snuffer": 30, "penitent": 8, "thurifer": 20, "seraph": 8, "votary": 20, "templar": 28, "bishop": 28}

## The level at which a hero is ready for a monster: four levels for each floor. It decides what a kill teaches, and how
## much stronger the monster is than its first drawing on paper: heroes grow, so do their enemies.
const MONSTER_LEVEL := {"spider": 1, "egg": 1, "rat": 9, "villager": 17, "guard": 25, "widow": 37, "warrior": 41, "wretch": 45, "drowned": 49, "eel": 57, "bat": 57, "lamprey": 53, "raven": 125, "cantor": 61, "abbot": 77,
	"scullion": 81, "butcher": 85, "tallow": 93, "hound": 97, "stoker": 101, "gristle": 117,
	"deserter": 121, "arbalest": 125, "halberdier": 129, "drummer": 137, "sapper": 141, "captain": 157,
	"porcelain": 161, "shardling": 161, "reflection": 165, "silver": 173, "chamberlain": 181, "faceless": 197,
	"graft": 201, "pruner": 201, "moth": 205, "sower": 209, "strawman": 213, "briar": 221, "gardener": 237,
	"clinker": 241, "striker": 241, "ashwing": 245, "thrall": 249, "bellows": 253, "hollow": 261, "chained": 277,
	"inkling": 281, "scribe": 281, "folio": 285, "lector": 289, "binder": 293, "snuffer": 301, "archivist": 317,
	"penitent": 321, "thurifer": 321, "seraph": 325, "votary": 329, "templar": 333, "bishop": 341, "choir": 357, "king": 397}
const WILD := ["bat", "raven", "lamprey", "moth", "ashwing", "folio", "seraph"] # animals: nobody has to look for the last one to open the chest
const SWARM := ["bat", "rat", "wretch", "eel", "scullion", "hound", "deserter", "shardling", "graft", "clinker", "inkling", "penitent"] # there are always many of them
## A hero who climbs too early feels it: for each level that a monster is above him it stands longer and hits harder.
## The monster is the same on every floor. It is the hero who is too young.
const ABOVE_FREE := 8      # so many levels do not count
const ABOVE_HP := 0.022
const ABOVE_DMG := 0.042
const GROW_HP := 0.006
const SHOOTERS := ["scullion", "cantor", "stoker", "tallow", "arbalest", "sapper", "chamberlain", "sower", "briar", "thrall", "bellows", "lector", "scribe", "binder", "votary", "bishop"] # they do not shoot at somebody who hangs over a pit
const LIGHT_SHOTS := ["venom", "knife", "ember", "tallow", "pot", "bolt", "flare", "splinter", "light", "seed", "page", "word", "note", "clod"] # a bolt from a staff stops these
const GROW_DMG := 0.006

## The dead of the last floors are all as old as the tower.
static func ghost_level(id: int) -> int:
	return 1 + 4 * (id - 1)

static func floor_coins(id: int) -> float:
	return 1.0 + 0.15 * maxi(0, id - 1)

## Bones break under a blunt weapon, and a point goes between the ribs.
static func on_bones(weapon: String, move_name: String) -> float:
	if WEAPONS[weapon].get("blunt", false):
		return 1.3
	return 0.8 if move_name in ["thrust", "stab", "poke"] else 1.0

## The final numbers of a move with a weapon.
static func move(weapon: String, name: String) -> Dictionary:
	if name == "kick":
		return KICK
	var w: Dictionary = WEAPONS[weapon]
	var m := MOVE.merged(MOVES[name], true)
	m.name = name
	m.windup = roundi(w.windup * m.windup)
	m.active = w.active
	m.recover = roundi(w.recover * m.recover)
	m.force *= w.force
	m.cost *= w.cost
	m.reach += w.reach
	m.armor = w.get("armor", false) or (m.charge and w.force > 12.0)
	return m

## Damage of a weapon with its jewels. Bonuses are in Items.stats().
static func damage_of(item: Dictionary) -> float:
	return roundf(WEAPONS[item.id].dmg * (1.0 + 0.1 * strength(int(item.get("plus", 0)))))

## How much the level of an item is worth. Each level after +9 counts one and a half times.
static func strength(plus: int) -> float:
	return plus + 0.5 * maxi(0, plus - SOUL_MAX)
