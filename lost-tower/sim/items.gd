extends RefCounted
## Every item of the game: what it is, how strong it is and what it is worth.
## An item is a plain Dictionary, so it can be saved and sent to a server:
## {"type": slot, "id": kind, "plus": 0, "rarity": 0, "mods": {"hp": 8}, "level": 1}. In a grid it also has "x" and "y".
## "luck": true makes jewels work more often on it.

const Rules := preload("res://sim/rules.gd")
const Hero := preload("res://sim/hero.gd")

## The places where you wear things. "weapon2" is the second weapon, Q swaps them.
const SLOTS := ["weapon", "weapon2", "helm", "armor", "gloves", "boots", "cloak", "shield", "ring"]
const RARITY := ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Unique"]

## size: cells in the bag. armor: see armor_cut(). floor: found from this floor on.
## Shields: block is the part of the damage they stop, guard how much stamina a blow costs, parry the ticks to do it.
const KINDS := {
	"helm": {
		"hood": {"name": "Hood", "armor": 2, "weight": 1.0, "price": 6, "floor": 1, "about": "It keeps the rain out."},
		"cap": {"name": "Leather Cap", "armor": 5, "weight": 2.0, "price": 20, "floor": 1, "about": "Light, with an iron rim."},
		"iron": {"name": "Iron Helm", "armor": 9, "weight": 4.0, "price": 40, "floor": 2, "about": "Tall and narrow, with a thin slit."},
		"knight": {"name": "Great Helm", "armor": 14, "weight": 6.0, "price": 120, "floor": 5, "about": "Made for knights who never came back."},
		"crown": {"name": "Bone Crown", "armor": 11, "weight": 3.0, "price": 200, "floor": 8, "about": "A king wore it. Then someone wore the king."},
		"cowl": {"name": "Monk's Cowl", "armor": 11, "weight": 1.5, "price": 180, "floor": 11, "about": "Still wet."},
		"bell": {"name": "Bell Helm", "armor": 18, "weight": 7.0, "price": 270, "floor": 14, "about": "It hums when you nod."},
		"sack": {"name": "Butcher's Sack", "armor": 14, "weight": 1.0, "price": 300, "floor": 21, "about": "Two holes for the eyes. It smells of salt."},
		"cinder": {"name": "Cinder Helm", "armor": 23, "weight": 7.0, "price": 460, "floor": 24, "fire": 10, "about": "Forged to look into an oven."},
		"hat": {"name": "Mourner's Hat", "armor": 4, "weight": 1.0, "price": 45, "floor": 2, "mana": 10, "cls": "mage", "about": "Worn at every funeral. There were many."},
		"veil": {"name": "Black Veil", "armor": 9, "weight": 1.0, "price": 230, "floor": 12, "mana": 20, "cls": "mage", "about": "What she sees through it, she does not tell."},
		"sallet": {"name": "Broken Sallet", "armor": 29, "weight": 5.5, "price": 760, "floor": 31, "bolt": 10, "about": "The dent is on the inside."},
		"miter": {"name": "Chaplain's Hood", "armor": 15, "weight": 1.5, "price": 700, "floor": 31, "mana": 30, "cls": "mage", "about": "He blessed them all before he locked the door."},
		"mask": {"name": "Porcelain Mask", "armor": 33, "weight": 2.0, "price": 1250, "floor": 41, "mana": 15, "about": "It is smiling. It was not smiling before."},
		"beak": {"name": "Plague Mask", "armor": 44, "weight": 2.5, "price": 1900, "floor": 51, "mask": 35, "about": "The herbs in the beak are still fresh. That is the worst thing about it."},
		"wreath": {"name": "Thorn Wreath", "armor": 31, "weight": 0.5, "price": 1850, "floor": 51, "mana": 45, "mask": 10, "cls": "mage", "about": "It blooms when somebody dies nearby."},
		"weld": {"name": "Smith's Mask", "armor": 58, "weight": 6.0, "price": 2600, "floor": 61, "fire": 10, "about": "One small window, and it is black. He did not want to see it."},
		"soothood": {"name": "Crucible Hood", "armor": 41, "weight": 1.0, "price": 2500, "floor": 61, "mana": 60, "fire": 10, "cls": "mage", "about": "The iron spoke to her. She only wrote it down."},
		"fold": {"name": "Blindfold", "armor": 74, "weight": 2.0, "price": 3400, "floor": 71, "quiet": 10, "about": "It is not there to stop you from seeing. It is there to stop you from reading."},
		"reader": {"name": "Reader's Hood", "armor": 53, "weight": 1.0, "price": 3300, "floor": 71, "mana": 80, "quiet": 5, "cls": "mage", "about": "Whoever wore it moved the lips, and made no sound."},
		"cone": {"name": "Penitent's Hood", "armor": 112, "weight": 2.0, "price": 4300, "floor": 81, "holy": 10, "about": "It has two holes. They are not for seeing out. They are for looking in."},
		"halo": {"name": "Halo of Wax", "armor": 80, "weight": 1.0, "price": 4200, "floor": 81, "mana": 105, "holy": 5, "cls": "mage", "about": "Eleven candles. The twelfth is you."},
		"digger": {"name": "Gravedigger's Cowl", "armor": 151, "weight": 2.0, "price": 5400, "floor": 91, "dead": 5, "about": "White hair still hangs in it. It is longer than it was yesterday."},
		"diadem": {"name": "Diadem of the Dead", "armor": 108, "weight": 1.0, "price": 5300, "floor": 91, "mana": 135, "dead": 5, "cls": "mage", "about": "Every King wore it for a while. Nobody took it off himself."},
	},
	"armor": {
		"rags": {"name": "Grave Clothes", "armor": 3, "weight": 2.0, "price": 6, "floor": 1, "about": "Somebody was buried in them."},
		"leather": {"name": "Leather Coat", "armor": 10, "weight": 6.0, "price": 45, "floor": 1, "about": "Studded, and easy to move in."},
		"iron": {"name": "Iron Cuirass", "armor": 18, "weight": 12.0, "price": 90, "floor": 2, "about": "Good iron over old mail."},
		"tower": {"name": "Tower Plate", "armor": 30, "weight": 20.0, "price": 320, "floor": 7, "about": "Black steel of the Tower Guard. Very heavy."},
		"habit": {"name": "Chain Habit", "armor": 23, "weight": 10.0, "price": 260, "floor": 11, "about": "Mail under a robe. They expected something."},
		"drowned": {"name": "Drowned Plate", "armor": 33, "weight": 15.0, "price": 420, "floor": 14, "about": "Lime has closed every hole."},
		"apron": {"name": "Butcher's Apron", "armor": 30, "weight": 8.0, "price": 520, "floor": 21, "fire": 10, "about": "Thick hide. Nobody washed it."},
		"cinder": {"name": "Cinder Plate", "armor": 44, "weight": 17.0, "price": 780, "floor": 24, "fire": 20, "about": "The iron door of an oven, made to walk."},
		"robe": {"name": "Ash Robe", "armor": 9, "weight": 3.0, "price": 60, "floor": 1, "mana": 15, "cls": "mage", "about": "Grey from other people's fires."},
		"vestment": {"name": "Drowned Vestment", "armor": 19, "weight": 5.0, "price": 300, "floor": 12, "mana": 30, "cls": "mage", "about": "Gold thread, and weeds in the hem."},
		"shroud": {"name": "Ember Shroud", "armor": 28, "weight": 5.0, "price": 600, "floor": 23, "mana": 40, "fire": 15, "cls": "mage", "about": "It was burnt with someone in it. It did not mind."},
		"brigand": {"name": "Deserter's Brigandine", "armor": 55, "weight": 14.0, "price": 1250, "floor": 31, "bolt": 15, "about": "Small plates under leather. Two bolts are still in it."},
		"chaplain": {"name": "Chaplain's Coat", "armor": 37, "weight": 6.0, "price": 1050, "floor": 31, "mana": 50, "bolt": 15, "cls": "mage", "about": "Names are written on the lining. All are crossed out."},
		"mirror": {"name": "Mirror Plate", "armor": 70, "weight": 18.0, "price": 2000, "floor": 42, "bolt": 10, "about": "Whoever strikes you sees his own face."},
		"gown": {"name": "Widowed Gown", "armor": 47, "weight": 5.0, "price": 1800, "floor": 42, "mana": 65, "cls": "mage", "about": "She danced here alone, for a very long time."},
		"bark": {"name": "Bark Coat", "armor": 106, "weight": 17.0, "price": 3000, "floor": 52, "mask": 10, "about": "It was cut from the tree while it was still speaking."},
		"sower": {"name": "Sower's Robe", "armor": 72, "weight": 5.0, "price": 2750, "floor": 52, "mana": 85, "mask": 20, "cls": "mage", "about": "Seeds in every pocket. Do not water it."},
		"plate": {"name": "Hollow Plate", "armor": 142, "weight": 19.0, "price": 4000, "floor": 62, "fire": 10, "about": "It was made for somebody bigger. It keeps some of his warmth."},
		"smoke": {"name": "Smoke Robe", "armor": 97, "weight": 4.5, "price": 3700, "floor": 62, "mana": 110, "fire": 20, "cls": "mage", "about": "It is still rising."},
		"vellum": {"name": "Vellum Coat", "armor": 180, "weight": 14.0, "price": 5200, "floor": 72, "quiet": 5, "about": "Many thin skins, one over the other. All of them are written on."},
		"margin": {"name": "Margin Robe", "armor": 124, "weight": 4.0, "price": 4900, "floor": 72, "mana": 145, "cls": "mage", "about": "Everything important stands at the edge."},
		"reliquary": {"name": "Reliquary Plate", "armor": 276, "weight": 18.0, "price": 6700, "floor": 82, "holy": 5, "about": "Behind the small window on the chest lies a finger. It points at whoever is next."},
		"surplice": {"name": "Choir Robe", "armor": 190, "weight": 4.0, "price": 6400, "floor": 82, "mana": 185, "holy": 10, "cls": "mage", "about": "There is a name in the collar, and another one below it, and another one."},
		"barrow": {"name": "Barrow Plate", "armor": 372, "weight": 19.0, "price": 8300, "floor": 92, "dead": 5, "about": "He was buried in it, and dug out again, and buried in it."},
		"winding": {"name": "Winding Sheets", "armor": 256, "weight": 4.0, "price": 8000, "floor": 92, "mana": 235, "dead": 5, "cls": "mage", "about": "They go round and round. You never find the end. Do not look for it."},
	},
	"gloves": {
		"rags": {"name": "Hand Wraps", "armor": 1, "weight": 0.5, "price": 4, "floor": 1, "about": "Better than nothing."},
		"leather": {"name": "Leather Gloves", "armor": 3, "weight": 1.0, "price": 12, "floor": 1, "about": "They smell of smoke."},
		"iron": {"name": "Iron Gauntlets", "armor": 5, "weight": 3.0, "price": 30, "floor": 2, "about": "Each finger has its own plate."},
		"tower": {"name": "Tower Gauntlets", "armor": 9, "weight": 5.0, "price": 130, "floor": 6, "about": "Black steel with gold knuckles."},
		"drowned": {"name": "Drowned Gauntlets", "armor": 11, "weight": 4.5, "price": 200, "floor": 14, "about": "The fingers were closed when they found them."},
		"hide": {"name": "Hide Mitts", "armor": 11, "weight": 1.5, "price": 240, "floor": 21, "fire": 10, "about": "For taking things out of the fire."},
		"cinder": {"name": "Cinder Gauntlets", "armor": 15, "weight": 5.0, "price": 340, "floor": 24, "fire": 10, "about": "They glow when you make a fist."},
		"mailed": {"name": "Archer's Gloves", "armor": 19, "weight": 2.5, "price": 560, "floor": 32, "bolt": 5, "about": "Two fingers are missing. Yours fit."},
		"silver": {"name": "Silver Hands", "armor": 24, "weight": 3.5, "price": 900, "floor": 42, "about": "They do not leave prints on glass."},
		"root": {"name": "Root Hands", "armor": 36, "weight": 2.5, "price": 1400, "floor": 52, "about": "They hold on, even when you let go."},
		"mitts": {"name": "Forge Mitts", "armor": 48, "weight": 4.0, "price": 1950, "floor": 62, "fire": 5, "about": "The left one was holding something when they took it off."},
		"ink": {"name": "Ink Gloves", "armor": 62, "weight": 2.0, "price": 2600, "floor": 72, "about": "They were white. The hands in them still want to write."},
		"pierced": {"name": "Pierced Gloves", "armor": 96, "weight": 3.0, "price": 3400, "floor": 82, "about": "The holes are older than the gloves."},
		"bonehand": {"name": "Hands of Bone", "armor": 130, "weight": 3.0, "price": 4200, "floor": 92, "dead": 5, "about": "They are not gloves. You only wear them like gloves."},
	},
	"boots": {
		"rags": {"name": "Foot Wraps", "armor": 1, "weight": 0.5, "price": 4, "floor": 1, "about": "Quiet, and cold."},
		"leather": {"name": "Leather Boots", "armor": 3, "weight": 1.5, "price": 15, "floor": 1, "about": "Good for digging."},
		"iron": {"name": "Iron Greaves", "armor": 6, "weight": 4.0, "price": 35, "floor": 2, "about": "They cover the whole leg."},
		"tower": {"name": "Tower Greaves", "armor": 10, "weight": 6.0, "price": 140, "floor": 6, "about": "Black steel with gold knees."},
		"eelskin": {"name": "Eelskin Boots", "armor": 9, "weight": 2.5, "price": 190, "floor": 13, "wade": 40, "about": "Water does not hold them."},
		"nailed": {"name": "Nailed Clogs", "armor": 12, "weight": 3.0, "price": 260, "floor": 21, "grip": 60, "about": "Long nails, for floors full of grease."},
		"cinder": {"name": "Cinder Greaves", "armor": 16, "weight": 5.5, "price": 360, "floor": 24, "fire": 10, "about": "They leave black steps."},
		"march": {"name": "Marching Boots", "armor": 20, "weight": 3.5, "price": 580, "floor": 32, "bolt": 5, "about": "They walked home, and home was gone."},
		"silver": {"name": "Silver Shoes", "armor": 25, "weight": 3.5, "price": 930, "floor": 42, "about": "Made for dancing. They remember the steps."},
		"root": {"name": "Root Shoes", "armor": 37, "weight": 3.0, "price": 1450, "floor": 52, "about": "Do not stand still for too long."},
		"soles": {"name": "Iron Soles", "armor": 49, "weight": 4.5, "price": 2000, "floor": 62, "fire": 10, "grip": 30, "about": "For floors that were poured this morning."},
		"felt": {"name": "Felt Soles", "armor": 63, "weight": 2.0, "price": 2700, "floor": 72, "quiet": 20, "about": "A present for visitors. There were no visitors."},
		"pilgrim": {"name": "Pilgrim Boots", "armor": 97, "weight": 2.5, "price": 3500, "floor": 82, "holy": 10, "about": "A thousand miles to get here. Not one to get back."},
		"clay": {"name": "Grave Boots", "armor": 131, "weight": 3.0, "price": 4300, "floor": 92, "about": "The earth on them comes from every grave of the village."},
	},
	"cloak": {
		"red": {"name": "Torn Cloak", "armor": 2, "weight": 1.0, "price": 10, "floor": 1, "about": "It was longer once."},
		"moss": {"name": "Moss Cloak", "armor": 3, "weight": 1.0, "price": 40, "floor": 3, "about": "Made for a long road."},
		"shadow": {"name": "Shadow Cloak", "armor": 5, "weight": 1.0, "price": 110, "floor": 6, "about": "Candles go out near it."},
		"weed": {"name": "Weed Cloak", "armor": 7, "weight": 1.5, "price": 170, "floor": 12, "about": "It grew by itself."},
		"soot": {"name": "Sooty Cloak", "armor": 9, "weight": 1.5, "price": 280, "floor": 22, "fire": 10, "about": "Red once. Nobody remembers when."},
		"banner": {"name": "Torn Banner", "armor": 12, "weight": 1.5, "price": 460, "floor": 33, "bolt": 10, "about": "The company is gone. Its flag is warm."},
		"silk": {"name": "Pale Silk", "armor": 15, "weight": 0.5, "price": 760, "floor": 43, "mana": 10, "about": "It moves a little before you do."},
		"moth": {"name": "Moth Cloak", "armor": 24, "weight": 0.5, "price": 1200, "floor": 53, "mana": 10, "mask": 10, "about": "At night it opens and closes."},
		"scorch": {"name": "Scorched Hide", "armor": 32, "weight": 1.5, "price": 1700, "floor": 63, "fire": 10, "about": "The bull was already dead. Probably."},
		"pages": {"name": "Cloak of Pages", "armor": 42, "weight": 1.0, "price": 2300, "floor": 73, "quiet": 5, "mana": 15, "about": "The end of a story that somebody tore out."},
		"altar": {"name": "Altar Cloth", "armor": 68, "weight": 1.0, "price": 3000, "floor": 83, "holy": 5, "mana": 15, "about": "Red wine is hard to wash out. This was not wine."},
		"pall": {"name": "The Red Pall", "armor": 92, "weight": 1.5, "price": 3800, "floor": 93, "dead": 5, "mana": 20, "about": "It lay on many coffins. Under it, everybody is the same."},
	},
	"shield": {
		"coffin": {"name": "Coffin Lid", "armor": 0, "weight": 4.0, "price": 0, "floor": 1, "block": 0.85, "guard": 1.0, "parry": 11, "about": "You took it from work. Always yours."},
		"buckler": {"name": "Buckler", "armor": 0, "weight": 2.0, "price": 35, "floor": 1, "block": 0.7, "guard": 1.15, "parry": 16, "about": "Small. Stops less, but it is easy to parry with."},
		"kite": {"name": "Kite Shield", "armor": 3, "weight": 6.0, "price": 120, "floor": 4, "block": 0.93, "guard": 0.9, "parry": 10, "about": "The red cross of a drowned guard."},
		"tower": {"name": "Tower Shield", "armor": 6, "weight": 11.0, "price": 260, "floor": 7, "block": 1.0, "guard": 0.75, "parry": 6, "about": "Nothing goes through. Hard to parry with."},
		"round": {"name": "Round Shield", "armor": 5, "weight": 5.0, "price": 210, "floor": 11, "block": 0.88, "guard": 0.9, "parry": 13, "about": "A star with four points. Nobody knows why."},
		"pot": {"name": "Cauldron Lid", "armor": 8, "weight": 7.0, "price": 420, "floor": 22, "block": 0.96, "guard": 0.8, "parry": 12, "fire": 10, "about": "It rings like dinner."},
		"pavise": {"name": "Pavise", "armor": 11, "weight": 10.0, "price": 720, "floor": 32, "block": 1.0, "guard": 0.7, "parry": 8, "bolt": 15, "about": "A door for archers. It has seen many arrows."},
		"glass": {"name": "Looking Glass", "armor": 14, "weight": 5.0, "price": 1150, "floor": 43, "block": 0.98, "guard": 0.72, "parry": 16, "about": "It turns blows, and shows them who struck."},
		"hedge": {"name": "Hedge Shield", "armor": 22, "weight": 6.0, "price": 1800, "floor": 53, "block": 0.99, "guard": 0.66, "parry": 13, "about": "It heals over night, if you leave it outside."},
		"door": {"name": "Furnace Door", "armor": 30, "weight": 8.0, "price": 2500, "floor": 63, "block": 1.0, "guard": 0.62, "parry": 12, "fire": 10, "about": "Something behind it still knocks when it rains."},
		"book": {"name": "Locked Book", "armor": 39, "weight": 7.0, "price": 3300, "floor": 73, "block": 1.0, "guard": 0.58, "parry": 13, "about": "Nobody has the key. Something in it turns the pages."},
		"rose": {"name": "Rose Window", "armor": 64, "weight": 7.5, "price": 4300, "floor": 83, "block": 1.0, "guard": 0.55, "parry": 13, "holy": 10, "about": "Hold it against the light, and the floor turns red."},
		"headstone": {"name": "Headstone", "armor": 87, "weight": 9.0, "price": 5400, "floor": 93, "block": 1.0, "guard": 0.52, "parry": 13, "dead": 10, "about": "The name is scratched out. There is room for another one."},
	},
	"ring": {
		"copper": {"name": "Copper Ring", "armor": 0, "weight": 0.0, "price": 30, "floor": 1, "about": "It turned a finger green."},
		"bone": {"name": "Bone Ring", "armor": 0, "weight": 0.0, "price": 60, "floor": 3, "about": "Carved from its last owner."},
		"blood": {"name": "Blood Ring", "armor": 0, "weight": 0.0, "price": 110, "floor": 6, "about": "It is always warm."},
		"pearl": {"name": "Drowned Pearl", "armor": 0, "weight": 0.0, "price": 180, "floor": 13, "about": "It was in a mouth."},
		"ember": {"name": "Ember Ring", "armor": 0, "weight": 0.0, "price": 300, "floor": 23, "fire": 15, "about": "A coal that never went out."},
		"signet": {"name": "Officer's Signet", "armor": 2, "weight": 0.0, "price": 520, "floor": 33, "about": "With this he signed the order."},
		"glass": {"name": "Ring of Glass", "armor": 3, "weight": 0.0, "price": 820, "floor": 43, "mana": 10, "about": "Look through it, and there is somebody more in the room."},
		"seed": {"name": "Seed Ring", "armor": 4, "weight": 0.0, "price": 1300, "floor": 53, "mask": 10, "about": "Something in it is looking for soil."},
		"slag": {"name": "Slag Ring", "armor": 5, "weight": 0.0, "price": 1850, "floor": 63, "fire": 5, "about": "Everything that was no use to the King."},
		"seal": {"name": "Seal Ring", "armor": 7, "weight": 0.0, "price": 2500, "floor": 73, "mana": 10, "about": "Press it into wax, and it is true."},
		"vow": {"name": "Ring of Vows", "armor": 9, "weight": 0.0, "price": 3300, "floor": 83, "about": "You promised something once. It remembers what."},
		"royal": {"name": "Signet of the King", "armor": 12, "weight": 0.0, "price": 4200, "floor": 93, "dead": 5, "about": "A shovel and a crown. The shovel is older."},
	},
	"jewel": {
		"bless": {"name": "Jewel of Bless", "price": 120, "sell": 30, "about": "Drop it on a weapon or a piece of armor: +1, up to +6. It never fails."},
		"soul": {"name": "Jewel of Soul", "price": 180, "sell": 45, "about": "Drop it on an item from +6 to +8: +1, but only half of the time. A failure takes levels away."},
		"chaos": {"name": "Jewel of Chaos", "price": 300, "sell": 75, "about": "The blacksmith melts it with the others to go beyond +9."},
		"creation": {"name": "Jewel of Creation", "price": 360, "sell": 90, "about": "Drop it on an item with bonuses: all of them are made anew. As many as before, but others."},
		"harmony": {"name": "Jewel of Harmony", "price": 420, "sell": 105, "about": "Drop it on an item with bonuses: each one goes a step up or down. The bonuses stay the same."},
		"charm": {"name": "Gravedigger's Luck", "price": 900, "sell": 220, "about": "A coin that lay on somebody's eye. On the anvil it gives 10 more in 100, for one blow."},
		"nail": {"name": "Coffin Nail", "price": 2600, "sell": 600, "about": "It holds things together that want to fall apart. When the anvil fails, the item stays and loses only one level, never below +9."},
	},
}
const SIZES := {
	"weapon_shovel": Vector2i(1, 3), "weapon_dagger": Vector2i(1, 2), "weapon_axe": Vector2i(2, 3), "weapon_spear": Vector2i(1, 4), "weapon_sword": Vector2i(1, 3), "weapon_greatsword": Vector2i(2, 4),
	"weapon_mace": Vector2i(2, 3), "weapon_halberd": Vector2i(2, 4), "weapon_cleaver": Vector2i(2, 3), "weapon_spit": Vector2i(1, 4),
	"weapon_branch": Vector2i(1, 4), "weapon_candle": Vector2i(1, 4), "weapon_crosier": Vector2i(1, 4), "weapon_marrow": Vector2i(1, 4), "weapon_beacon": Vector2i(1, 4), "weapon_mirror": Vector2i(1, 4),
	"weapon_saber": Vector2i(1, 3), "weapon_hammer": Vector2i(2, 3), "weapon_rapier": Vector2i(1, 3), "weapon_shard": Vector2i(2, 4), "weapon_sickle": Vector2i(2, 2), "weapon_scythe": Vector2i(2, 4), "weapon_thorn": Vector2i(1, 4), "weapon_brand": Vector2i(1, 3), "weapon_maul": Vector2i(2, 4), "weapon_crucible": Vector2i(1, 4), "weapon_quill": Vector2i(1, 4), "weapon_tome": Vector2i(2, 3), "weapon_inkwell": Vector2i(1, 4), "weapon_nail": Vector2i(1, 3), "weapon_cross": Vector2i(2, 4), "weapon_censer": Vector2i(1, 4), "weapon_regent": Vector2i(1, 3), "weapon_gravelamp": Vector2i(1, 4), "weapon_spade": Vector2i(2, 4), "shield_pavise": Vector2i(2, 4),
	"weapon_headsman": Vector2i(2, 3), "weapon_furnace": Vector2i(2, 3), "weapon_splitter": Vector2i(2, 4), "weapon_stake": Vector2i(1, 4), "weapon_lance": Vector2i(1, 4),
	"helm": Vector2i(2, 2), "armor": Vector2i(2, 3), "gloves": Vector2i(2, 2), "boots": Vector2i(2, 2), "cloak": Vector2i(2, 3),
	"shield": Vector2i(2, 3), "shield_buckler": Vector2i(2, 2), "shield_tower": Vector2i(2, 4), "ring": Vector2i(1, 1), "jewel": Vector2i(1, 1),
}
const WEAPON_FLOOR := {"shovel": 1, "dagger": 1, "axe": 1, "spear": 2, "sword": 2, "greatsword": 4, "mace": 12, "halberd": 15, "cleaver": 21, "spit": 23, "branch": 1, "candle": 3, "crosier": 13, "marrow": 22, "saber": 31, "hammer": 33, "beacon": 32, "rapier": 41, "shard": 43, "mirror": 42, "sickle": 51, "scythe": 53, "thorn": 52, "brand": 61, "maul": 63, "crucible": 62, "quill": 71, "tome": 73, "inkwell": 72, "nail": 81, "cross": 83, "censer": 82, "regent": 91, "gravelamp": 92, "spade": 93, "headsman": 35, "stake": 55, "furnace": 65, "lance": 85, "splitter": 95}
const WEAPON_WEIGHT := {"shovel": 4.0, "dagger": 2.0, "axe": 4.0, "spear": 5.0, "sword": 5.0, "greatsword": 10.0, "mace": 7.0, "halberd": 8.0, "cleaver": 6.0, "spit": 6.0, "branch": 3.0, "candle": 3.0, "crosier": 4.0, "marrow": 4.0, "saber": 5.0, "hammer": 11.0, "beacon": 4.5, "rapier": 3.5, "shard": 11.0, "mirror": 4.0, "sickle": 3.5, "scythe": 10.0, "thorn": 4.0, "brand": 4.5, "maul": 12.0, "crucible": 4.5, "quill": 5.0, "tome": 12.5, "inkwell": 4.5, "nail": 4.0, "cross": 13.0, "regent": 6.0, "gravelamp": 4.5, "spade": 14.0, "censer": 4.5, "headsman": 6.5, "stake": 5.5, "furnace": 7.0, "lance": 6.0, "splitter": 8.0}

## Bonuses. step: a bonus is always 1 to 10 steps of this size. How many a found item can have depends on its floor,
## see tier_top(). text: how it is written. first, last: the words it adds to a name.
const MODS := {
	"dmg": {"step": 7, "text": "+%d%% damage", "first": "Cruel", "last": "of Slaughter", "on": ["weapon", "gloves", "ring"]},
	"crit": {"step": 15, "text": "+%d%% critical damage", "first": "Silent", "last": "of the Backstab", "on": ["weapon", "gloves", "helm", "ring", "cloak"]},
	"force": {"step": 13, "text": "+%d%% poise break", "first": "Crushing", "last": "of Ruin", "on": ["weapon", "gloves"]},
	"hp": {"step": 8, "text": "+%d health", "first": "Stout", "last": "of the Living", "on": ["helm", "armor", "cloak", "ring", "shield"]},
	"stamina": {"step": 8, "text": "+%d stamina", "first": "Tireless", "last": "of the Long Road", "on": ["boots", "armor", "cloak", "ring", "shield"]},
	"armor": {"step": 3, "text": "+%d armor", "first": "Hardened", "last": "of the Wall", "on": ["helm", "armor", "gloves", "boots", "shield"]},
	"regen": {"step": 6, "text": "+%d%% stamina recovery", "first": "Swift", "last": "of the Wind", "on": ["boots", "cloak", "ring", "helm", "shield"]},
	"coins": {"step": 15, "text": "+%d%% coins found", "first": "Greedy", "last": "of Greed", "on": ["helm", "boots", "cloak", "ring"]},
	"life": {"step": 2, "text": "+%d health for each kill", "first": "Hungry", "last": "of the Leech", "on": ["weapon", "ring", "armor"]},
	"mana": {"step": 9, "text": "+%d mana", "first": "Whispering", "last": "of the Dead Moon", "on": ["helm", "armor", "cloak", "ring"]},
	"wade": {"step": 0, "text": "%d%% less held by water", "first": "", "last": "", "on": []}, # only on kinds and uniques
	"fire": {"step": 0, "text": "%d%% less hurt by fire", "first": "", "last": "", "on": []},
	"bolt": {"step": 0, "text": "%d%% less hurt by bolts", "first": "", "last": "", "on": []},
	"mask": {"step": 0, "text": "%d%% less rot from dust", "first": "", "last": "", "on": []},
	"grip": {"step": 0, "text": "%d%% less sliding on grease", "first": "", "last": "", "on": []},
	"quiet": {"step": 0, "text": "%d%% less noise", "first": "", "last": "", "on": []},
	"holy": {"step": 0, "text": "%d%% less hurt by holy light", "first": "", "last": "", "on": []},
	"dead": {"step": 0, "text": "%d%% less hurt by the dead", "first": "", "last": "", "on": []},
}
## The red ones. There is only one kind of each, with fixed numbers.
const UNIQUES := {
	"fang": {"name": "Widow's Fang", "type": "weapon", "id": "dagger", "mods": {"crit": 60, "life": 4, "dmg": 12}, "about": "She never got it back."},
	"eclipse": {"name": "Red Eclipse", "type": "weapon", "id": "greatsword", "mods": {"force": 40, "dmg": 18, "hp": 15}, "about": "The sun died on this blade."},
	"digger": {"name": "The Old Friend", "type": "weapon", "id": "shovel", "mods": {"dmg": 60, "coins": 40, "force": 30}, "about": "It never asked what you needed it for."},
	"crown": {"name": "Crown of the Buried", "type": "helm", "id": "crown", "mods": {"hp": 25, "coins": 50, "armor": 6}, "about": "They still kneel to it, down there."},
	"ratskin": {"name": "Ratskin Boots", "type": "boots", "id": "leather", "mods": {"stamina": 30, "regen": 20, "armor": 4}, "about": "Do not ask how many."},
	"lid": {"name": "Lid of the Last King", "type": "shield", "id": "coffin", "mods": {"armor": 12, "hp": 20, "stamina": 15}, "about": "Someone inside is still knocking."},
	"evensong": {"name": "Evensong", "type": "weapon", "id": "mace", "level": 20, "mods": {"force": 45, "dmg": 22, "stamina": 15}, "about": "It still swings when nobody holds it."},
	"marcher": {"name": "The Wrong Side", "type": "shield", "id": "round", "level": 15, "mods": {"crit": 40, "hp": 20, "stamina": 20}, "about": "He wore it on his back, and died from the front."},
	"lastwalk": {"name": "Sandals of the Last Walk", "type": "boots", "id": "eelskin", "level": 14, "mods": {"wade": 60, "regen": 12, "stamina": 15}, "about": "Forty pairs stood in a row. This one was missing."},
	"motherly": {"name": "Mother's Love", "type": "weapon", "id": "cleaver", "level": 30, "mods": {"dmg": 32, "life": 8, "crit": 30}, "about": "She gave everybody a piece."},
	"glutton": {"name": "The Empty Plate", "type": "shield", "id": "pot", "level": 26, "mods": {"life": 6, "hp": 40, "regen": 14}, "about": "Whoever holds it is always hungry."},
	"salamander": {"name": "Salamander", "type": "cloak", "id": "soot", "level": 24, "mods": {"fire": 40, "hp": 25, "stamina": 20}, "about": "It lay in the oven for a year, and slept well."},
	"lastorder": {"name": "The Last Order", "type": "weapon", "id": "saber", "level": 40, "mods": {"dmg": 40, "crit": 45, "stamina": 25}, "about": "\"Nobody leaves.\" Then he lost his head."},
	"breach": {"name": "Breach", "type": "weapon", "id": "hammer", "level": 35, "mods": {"force": 60, "dmg": 26, "hp": 30}, "about": "The wall remembers it."},
	"colours": {"name": "The Colours", "type": "cloak", "id": "banner", "level": 34, "mods": {"hp": 45, "bolt": 25, "regen": 15}, "about": "As long as it flies, the company stands."},
	"noface": {"name": "Nobody's Face", "type": "helm", "id": "mask", "level": 50, "mods": {"dmg": 25, "hp": 40, "mana": 40}, "about": "Put it on, and nobody remembers you."},
	"twin": {"name": "The Twin", "type": "weapon", "id": "rapier", "level": 45, "mods": {"dmg": 38, "crit": 60, "life": 8}, "about": "There were two. The other one is behind you."},
	"evenstar": {"name": "Cold Star", "type": "weapon", "id": "crosier", "level": 20, "mods": {"dmg": 30, "mana": 40, "force": 30}, "about": "The last light under the water."},
	"wick": {"name": "The Last Wick", "type": "weapon", "id": "marrow", "level": 27, "mods": {"dmg": 34, "mana": 35, "life": 5}, "about": "When it goes out, so does she."},
	"signal": {"name": "Nobody Came", "type": "weapon", "id": "beacon", "level": 36, "mods": {"dmg": 40, "mana": 45, "hp": 30}, "about": "It burned for eleven nights."},
	"stranger": {"name": "The Stranger", "type": "weapon", "id": "mirror", "level": 46, "mods": {"dmg": 45, "crit": 40, "mana": 50}, "about": "The person in it waves first."},
	"harvest": {"name": "The Last Harvest", "type": "weapon", "id": "scythe", "level": 60, "mods": {"dmg": 48, "life": 12, "force": 40}, "about": "He planted them all himself. He wanted to be there when they came up."},
	"perennial": {"name": "Perennial", "type": "shield", "id": "hedge", "level": 54, "mods": {"hp": 55, "life": 9, "regen": 18}, "about": "Cut it down. Come back in spring."},
	"beekeeper": {"name": "The Beekeeper", "type": "helm", "id": "beak", "level": 52, "mods": {"mask": 40, "hp": 40, "stamina": 30}, "about": "There were never any bees."},
	"pollen": {"name": "Pollen", "type": "weapon", "id": "thorn", "level": 56, "mods": {"dmg": 50, "mana": 60, "life": 8}, "about": "Everything it touches wants to be a flower."},
	"kingsorder": {"name": "The King's Order", "type": "weapon", "id": "maul", "level": 70, "mods": {"dmg": 56, "force": 60, "hp": 50}, "about": "\"One armor, for one man, for ever.\" There was no date on it."},
	"unfinished": {"name": "Unfinished", "type": "armor", "id": "plate", "level": 66, "mods": {"hp": 80, "armor": 18, "stamina": 40}, "about": "One rivet is missing. He looked for it until the end."},
	"bellmaker": {"name": "Bellmaker", "type": "weapon", "id": "brand", "level": 64, "mods": {"dmg": 50, "crit": 55, "life": 11}, "about": "He used to make bells. Ask him about it. Do not ask him about it."},
	"lastcoal": {"name": "The Last Coal", "type": "ring", "id": "slag", "level": 65, "mods": {"dmg": 55, "fire": 30, "mana": 50}, "about": "The first King lit his pipe with it."},
	"hush": {"name": "Hush", "type": "weapon", "id": "tome", "level": 80, "mods": {"dmg": 64, "force": 60, "quiet": 40}, "about": "All its pages are empty. It took him a whole life."},
	"erratum": {"name": "Erratum", "type": "weapon", "id": "quill", "level": 74, "mods": {"dmg": 58, "crit": 70, "life": 13}, "about": "\"In the last line, instead of 'he lived', read:\""},
	"overdue": {"name": "Overdue", "type": "shield", "id": "book", "level": 75, "mods": {"hp": 85, "stamina": 40, "armor": 16}, "about": "It should have been back four hundred years ago. They still come and ask."},
	"lastword": {"name": "The Last Word", "type": "weapon", "id": "inkwell", "level": 76, "mods": {"dmg": 60, "mana": 80, "life": 10}, "about": "It is always his."},
	"amen": {"name": "Amen", "type": "weapon", "id": "cross", "level": 90, "mods": {"dmg": 72, "force": 60, "hp": 90}, "about": "After it, nobody says anything."},
	"lastnail": {"name": "The Third Nail", "type": "weapon", "id": "nail", "level": 84, "mods": {"dmg": 66, "crit": 80, "life": 15}, "about": "It was never used. The one it was made for ran away. Keep running."},
	"stained": {"name": "Stained Glass", "type": "shield", "id": "rose", "level": 85, "mods": {"hp": 100, "holy": 25, "armor": 20}, "about": "The face in the middle was a saint. It has turned to you."},
	"vespers": {"name": "Vespers", "type": "weapon", "id": "censer", "level": 86, "mods": {"dmg": 68, "mana": 95, "life": 11}, "about": "In the evening the smoke sings."},
	"lastgrave": {"name": "The Last Grave", "type": "weapon", "id": "spade", "level": 100, "mods": {"dmg": 80, "force": 60, "hp": 105, "life": 20}, "about": "It dug every grave of this tower. One is still open."},
	"abdication": {"name": "Abdication", "type": "weapon", "id": "regent", "level": 94, "mods": {"dmg": 74, "crit": 90, "life": 17}, "about": "Nine Kings fell on it. The tenth was pushed."},
	"nightwatch": {"name": "The Night Watch", "type": "weapon", "id": "gravelamp", "level": 96, "mods": {"dmg": 76, "mana": 110, "life": 13}, "about": "The one who carried it still makes his round. Now you do."},
	"yourname": {"name": "Here Lies", "type": "shield", "id": "headstone", "level": 95, "mods": {"hp": 115, "dead": 20, "armor": 24}, "about": "Somebody wrote your name on it. The date is tomorrow."},
}
const MOD_COUNT := [0, 1, 2, 3, 4, 0]
const PRICE_RARITY := [1.0, 1.7, 2.8, 4.5, 7.5, 11.0]

## Where an item comes from decides how good it can be. Rarity by weight.
const QUALITY := {
	"plain": {0: 1},
	"kill": {0: 55, 1: 30, 2: 12, 3: 3},
	"chest": {0: 20, 1: 40, 2: 27, 3: 10, 4: 3},
	"elite": {1: 22, 2: 42, 3: 25, 4: 9, 5: 2},
	"great": {3: 62, 4: 32, 5: 6},
	"boss": {2: 28, 3: 45, 4: 27},
	"market": {1: 36, 2: 38, 3: 19, 4: 6, 5: 1},
	"mystery": {0: 42, 1: 28, 2: 17, 3: 8, 4: 4, 5: 1},
}
const SLOT_WEIGHT := {"weapon": 27, "helm": 12, "armor": 12, "gloves": 11, "boots": 11, "cloak": 8, "shield": 10, "ring": 9}

const SHOVEL := {"type": "weapon", "id": "shovel", "plus": 0}
const BRANCH := {"type": "weapon", "id": "branch", "plus": 0}
const LID := {"type": "shield", "id": "coffin", "plus": 0}
const CAPACITY := 56.0  # and more for who is strong
const HEAVY := 0.7    # above this part of the capacity you roll and recover slowly
const NAKED_ARMOR := {"helm": 2, "armor": 3, "gloves": 1, "boots": 1} # the rags under everything

## What everybody has in his hands when he has nothing else.
static func bare(cls := "knight") -> Dictionary:
	return BRANCH if cls == "mage" else SHOVEL

## What a new hero wears.
static func start_gear(cls := "knight") -> Dictionary:
	if cls == "mage":
		return {"helm": make("helm", "hat"), "armor": make("armor", "robe"), "gloves": make("gloves", "leather"), "boots": make("boots", "leather"), "cloak": make("cloak", "red")}
	return {"helm": make("helm", "iron"), "armor": make("armor", "iron"), "gloves": make("gloves", "iron"), "boots": make("boots", "iron"), "cloak": make("cloak", "red")}

static func make(type: String, id: String, plus := 0) -> Dictionary:
	return {"type": type, "id": id, "plus": plus, "rarity": 0, "mods": {}, "level": 1}

static func unique(key: String) -> Dictionary:
	var u: Dictionary = UNIQUES[key]
	return {"type": u.type, "id": u.id, "plus": 0, "rarity": 5, "mods": u.mods.duplicate(), "level": u.get("level", 10), "unique": key}

static func jewel(id := "bless", n := 1) -> Dictionary:
	return {"type": "jewel", "id": id, "n": n}

## How many lie on this pile. Only jewels lie on piles.
static func count(item: Dictionary) -> int:
	return int(item.get("n", 1))

static func same_pile(a: Dictionary, b: Dictionary) -> bool:
	return a.type == "jewel" and b.type == "jewel" and a.id == b.id and not is_same(a, b)

## One of the two talismans for the anvil.
static func talisman(rng: RandomNumberGenerator) -> Dictionary:
	return jewel(pick(rng, Rules.TALISMAN))

static func random_jewel(rng: RandomNumberGenerator) -> Dictionary:
	return jewel(pick(rng, Rules.JEWEL))

## Items from older saved games. The Blood Jewel is a Jewel of Bless now.
static func renew(item: Dictionary) -> Dictionary:
	if item.get("type", "") == "jewel" and not KINDS.jewel.has(item.id):
		item.id = "bless"
	if item.get("type", "") != "jewel" and not item.has("unique"): # bonuses had any size before they went in steps
		for m: String in item.get("mods", {}):
			if MODS[m].step > 0:
				item.mods[m] = clampi(ceili(float(item.mods[m]) / MODS[m].step), 1, STEPS) * MODS[m].step
	return item

# --- bonuses ----------------------------------------------------------------------

const STEPS := 10

## The most steps that a bonus of an item from this floor can have.
static func tier_top(level: int) -> int:
	return mini(STEPS, 2 + ceili((level - 1) / 12.5))

static func tier(item: Dictionary, m: String) -> int:
	return roundi(float(item.mods[m]) / MODS[m].step) if MODS[m].step > 0 else 0

## New bonuses for an item: its kind says which ones, its floor and its rarity how good they are.
static func roll_mods(rng: RandomNumberGenerator, item: Dictionary) -> void:
	item.mods = {}
	var names := MODS.keys().filter(func(m): return item.type in MODS[m].on)
	var top := tier_top(int(item.get("level", 1)))
	for i in mini(MOD_COUNT[int(item.rarity)], names.size()):
		var m: String = names.pop_at(rng.randi_range(0, names.size() - 1))
		item.mods[m] = MODS[m].step * rng.randi_range(maxi(1, top - 4), top - (1 if item.rarity < 3 else 0))

## A Jewel of Harmony. Returns how many steps each bonus moved. A unique piece keeps its own numbers, but they can
## be a little better or worse than they were made: 80 to 120 in 100.
static func harmonize(rng: RandomNumberGenerator, item: Dictionary) -> Dictionary:
	var moved := {}
	for m: String in item.mods:
		if item.has("unique"):
			var made: float = UNIQUES[item.unique].mods[m]
			var now := roundi(made * rng.randi_range(8, 12) / 10.0)
			moved[m] = signi(now - int(item.mods[m]))
			item.mods[m] = now
		else:
			var was := tier(item, m)
			var to := clampi(was + int(pick(rng, Rules.HARMONY)), 1, maxi(was, tier_top(int(item.get("level", 1)))))
			moved[m] = to - was
			item.mods[m] = to * MODS[m].step
	return moved

static func pick(rng: RandomNumberGenerator, weights: Dictionary):
	var total := 0
	for k in weights:
		total += weights[k]
	var roll := rng.randi_range(1, total)
	for k in weights:
		roll -= weights[k]
		if roll <= 0:
			return k
	return weights.keys()[-1]

## A random item for a floor. type and id can be fixed.
static func roll(rng: RandomNumberGenerator, level: int, quality: String, type := "", id := "", cls := "knight") -> Dictionary:
	var rarity: int = pick(rng, QUALITY[quality])
	if rarity == 5 and type == "":
		var known := UNIQUES.keys().filter(func(k): return UNIQUES[k].get("level", 1) <= level + 3)
		return unique(known[rng.randi_range(0, known.size() - 1)])
	rarity = mini(rarity, 4)
	if type == "":
		type = pick(rng, SLOT_WEIGHT)
	if id == "":
		var table := {}
		var from: Dictionary = WEAPON_FLOOR if type == "weapon" else KINDS[type]
		for k: String in from:
			var first: int = WEAPON_FLOOR[k] if type == "weapon" else from[k].floor
			if first <= level + 1 and not k in ["shovel", "coffin", "branch"]:
				table[k] = 8 + 4 * first # better kinds are found a little more often once they appear
				if from == WEAPON_FLOOR and Rules.WEAPONS[k].get("magic", false) != (cls == "mage") or type != "weapon" and from[k].get("cls", cls) != cls:
					table[k] = ceili(table[k] * 0.3) # what only the other calling can use is rare
		id = pick(rng, table)
	if type == "ring":
		rarity = maxi(rarity, 1) # a ring without a bonus would do nothing
	var item := make(type, id)
	if type != "ring" and quality != "plain" and rng.randi_range(1, 100) <= Rules.LUCKY_ITEM:
		item.luck = true
	item.level = level
	item.rarity = rarity
	roll_mods(rng, item)
	return item

# --- one item -----------------------------------------------------------------

static func info(item: Dictionary) -> Dictionary:
	return Rules.WEAPONS[item.id] if item.type == "weapon" else KINDS[item.type][item.id]

static func rarity(item: Dictionary) -> int:
	return int(item.get("rarity", 0)) if item.type != "jewel" else 2

static func icon(item: Dictionary) -> String:
	return "%s_%s" % [item.type, item.id]

static func size(item: Dictionary) -> Vector2i:
	return SIZES.get(icon(item), SIZES.get(item.type, Vector2i.ONE))

static func title(item: Dictionary) -> String:
	if item.type == "jewel":
		return KINDS.jewel[item.id].name
	var name: String = info(item).name
	if item.has("unique"):
		name = UNIQUES[item.unique].name
	else:
		var mods: Array = item.get("mods", {}).keys()
		if mods.size() > 0:
			name = MODS[mods[0]].first + " " + name
		if mods.size() > 1:
			name += " " + MODS[mods[1]].last
	var plus := int(item.get("plus", 0))
	return name + (" +%d" % plus if plus > 0 else "")

static func about(item: Dictionary) -> String:
	return UNIQUES[item.unique].about if item.has("unique") else info(item).about

static func weight(item: Dictionary) -> float:
	if item.type == "jewel":
		return 0.0
	return WEAPON_WEIGHT[item.id] if item.type == "weapon" else info(item).weight

## Armor of one piece, with its jewels. Its bonus is not in here.
static func armor(item: Dictionary) -> float:
	if item.type in ["weapon", "ring", "jewel"]:
		return 0.0
	return float(info(item).armor) + (ceilf(info(item).armor * 0.1) + (1.0 if item.type == "shield" else 0.0)) * Rules.strength(int(item.get("plus", 0)))

static func price(item: Dictionary) -> int:
	if item.type == "jewel":
		return KINDS.jewel[item.id].price * count(item)
	var base := maxf(8.0, info(item).price)
	return roundi(base * PRICE_RARITY[rarity(item)] * (1.0 + 0.35 * int(item.get("plus", 0))) * (1.0 + 0.05 * (int(item.get("level", 1)) - 1)) * (1.25 if item.get("luck", false) else 1.0))

# --- who can use it ---------------------------------------------------------------

## What a hero needs to wear it: {"level", "str", "agi", "ene", "cls"}, only what matters. It grows with the floor where
## the item is found first, and with its weight. An item keeps its needs when jewels make it stronger.
static func needs(item: Dictionary) -> Dictionary:
	var n := {}
	if item.type == "jewel":
		return n
	var at: int = WEAPON_FLOOR[item.id] if item.type == "weapon" else info(item).floor
	var level := maxi(0, (mini(at, 100) - 2) * 3)
	if item.type == "ring":
		if level > 1: n.level = level
		return n
	var magic: bool = item.type == "weapon" and info(item).get("magic", false)
	var heavy: float = weight(item) / {"weapon": 10.0, "helm": 7.0, "armor": 20.0, "gloves": 5.0, "boots": 6.0, "shield": 11.0, "cloak": 9.0}[item.type]
	var need := {"str": 10.0 + heavy * (14.0 + 6.5 * at) if at > 1 or heavy > 0.3 else 0.0}
	if magic or item.type != "weapon" and info(item).get("cls", "") == "mage":
		need = {"ene": 10.0 + (7.0 if magic else 4.0) * at}
		n.cls = "mage"
	elif item.id in ["dagger", "spear", "spit", "buckler"]:
		need.agi = 8.0 + 3.0 * at
	for k: String in need:
		var v := int(need[k] / 5.0) * 5
		if v > 10:
			n[k] = v
	if level > 1: n.level = level
	return n

## Why this hero cannot use the item. "" when he can.
static func unfit(item: Dictionary, hero: Dictionary) -> String:
	var n := needs(item)
	if n.has("cls") and n.cls != hero.cls:
		return "Only a %s can use it." % Hero.CALLINGS[n.cls].name
	if hero.level < n.get("level", 0):
		return "You must be level %d." % n.level
	for k: String in Hero.STATS:
		if hero[k] < n.get(k, 0):
			return "You need %d %s. You have %d." % [n[k], Hero.STAT[k].name, hero[k]]
	return ""

# --- jewels ---------------------------------------------------------------------

## The jewel that takes this item one level up: bless, soul, forge (the blacksmith), or "" for none.
static func next_step(item: Dictionary) -> String:
	if item.is_empty() or item.type in ["jewel", "ring"]:
		return ""
	var plus := int(item.get("plus", 0))
	return "bless" if plus < Rules.BLESS_MAX else ("soul" if plus < Rules.SOUL_MAX else ("forge" if plus < Rules.PLUS_MAX else ""))

## Why a jewel does not work on an item. "" when it does.
static func jewel_block(id: String, item: Dictionary) -> String:
	var need := next_step(item)
	if item.is_empty() or item.type == "jewel":
		return "Drop it on a weapon or a piece of armor."
	if Rules.TALISMAN.has(id):
		return "It is for the blacksmith's anvil. He takes it from your bag."
	if id in ["creation", "harmony"]:
		if item.get("mods", {}).is_empty():
			return "It has no bonuses. Only blue and better items have them."
		return "Nothing can make a unique item into something else." if id == "creation" and item.has("unique") else ""
	if item.type == "ring":
		return "Jewels do nothing to a ring."
	if need == "":
		return "It cannot get any stronger."
	if id == "chaos":
		return "Only the blacksmith can use a Jewel of Chaos." if need == "forge" else "The blacksmith needs it, for items of +9 or more."
	if need == "forge":
		return "Only the blacksmith can go beyond +9."
	if need != id:
		return "Up to +6 it needs a Jewel of Bless." if need == "bless" else "From +6 on it needs a Jewel of Soul."
	return ""

## In 100, for the next level.
static func chance(item: Dictionary, charm := false) -> int:
	var luck: int = (Rules.LUCK if item.get("luck", false) else 0) + (Rules.CHARM if charm else 0)
	match next_step(item):
		"bless": return 100
		"soul": return Rules.SOUL_CHANCE + luck
		"forge": return mini(100, Rules.FORGE[int(item.plus) + 1].chance + luck)
	return 0

## The level after a failed Jewel of Soul.
static func after_fail(item: Dictionary) -> int:
	var plus := int(item.get("plus", 0))
	return plus - 1 if plus <= Rules.BLESS_MAX else 0

## How an item shines: 0 not at all, 1 from +7, 2 from +10, 3 from +13.
static func shine(item: Dictionary) -> int:
	var plus := int(item.get("plus", 0))
	return 0 if plus < 7 else (1 if plus < 10 else (2 if plus < 13 else 3))

static func fits_slot(item: Dictionary, slot: String) -> bool:
	return item.type == slot or (item.type == "weapon" and slot == "weapon2")

# --- everything you wear --------------------------------------------------------

## All numbers the fight needs. gear: slot -> item. hero: see hero.gd, without him it is a knight of level 1.
static func stats(gear: Dictionary, hero := {}) -> Dictionary:
	var s := {"cls": "knight", "level": 1, "mana": 0.0, "magic": 0.0, "speed": 0.0, "carry": CAPACITY, "hp": 100.0, "stamina": 100.0, "armor": 0.0, "dmg": 0.0, "crit": 0.0, "force": 0.0, "regen": 0.0, "coins": 0.0, "life": 0.0, "weight": 0.0, "wade": 0.0, "fire": 0.0, "grip": 0.0, "bolt": 0.0, "mask": 0.0, "quiet": 0.0, "holy": 0.0, "dead": 0.0}
	for slot: String in SLOTS:
		if slot == "weapon2":
			continue # it is on your back and does nothing
		var item: Dictionary = gear.get(slot, {})
		if item.is_empty():
			s.armor += NAKED_ARMOR.get(slot, 0)
			if slot == "weapon": s.weight += weight(bare(hero.get("cls", "knight")))
			if slot == "shield": s.weight += weight(LID)
			continue
		s.armor += armor(item)
		s.weight += weight(item)
		for m: String in ["wade", "fire", "grip", "mana", "bolt", "mask", "quiet", "holy", "dead"]:
			s[m] += float(info(item).get(m, 0))
		for m: String in item.get("mods", {}):
			s[m] += float(item.mods[m])
	var shield: Dictionary = info(gear.get("shield", LID))
	s.block = shield.block
	s.guard = shield.guard
	s.parry = shield.parry
	if hero.is_empty():
		s.mana += Hero.CALLINGS.knight.mana
	else:
		Hero.add_to(s, hero, Rules.WEAPONS[gear.get("weapon", bare(hero.cls)).id].get("magic", false))
	s.load = s.weight / s.carry
	return s

## Part of the damage that goes through. The gear you start with has 40 armor and gives 1.0.
static func armor_cut(points: float) -> float:
	return 1.4 * 100.0 / (100.0 + points)

## Which picture each part of the hero uses, see art/scripts/hero.lua.
static func look(gear: Dictionary, cls := "knight") -> Dictionary:
	var l := {"helm": "hood", "armor": "rags", "gloves": "rags", "boots": "rags", "cloak": "", "shield": "coffin", "weapon": bare(cls).id}
	for slot: String in l:
		if gear.has(slot):
			l[slot] = gear[slot].id
	if cls == "mage" and not gear.has("shield"): # she takes the lid only when she needs it
		l.lid_away = true
	l.shine = {}
	for slot: String in l:
		if not slot in ["shine", "lid_away"] and gear.has(slot) and shine(gear[slot]) > 0:
			l.shine[slot] = shine(gear[slot])
	return l

# --- grids -----------------------------------------------------------------------

## Moves as many jewels as there is room for from one pile to another.
static func pile_up(to: Dictionary, from: Dictionary) -> void:
	var n := mini(count(from), Rules.STACK - count(to))
	to.n = count(to) + n
	from.n = count(from) - n

## All small piles of a grid become few big ones.
static func gather(list: Array) -> void:
	for i: Dictionary in list.duplicate():
		if i.type == "jewel" and count(i) > 0:
			for j: Dictionary in list:
				if same_pile(i, j) and count(j) > 0 and count(i) < Rules.STACK and list.find(j) > list.find(i):
					pile_up(i, j)
	list.assign(list.filter(func(i): return count(i) > 0))

static func fits(list: Array, grid: Vector2i, item: Dictionary, x: int, y: int) -> bool:
	var s := size(item)
	if x < 0 or y < 0 or x + s.x > grid.x or y + s.y > grid.y:
		return false
	var here := Rect2i(x, y, s.x, s.y)
	for other: Dictionary in list:
		if not is_same(other, item) and here.intersects(Rect2i(Vector2i(int(other.x), int(other.y)), size(other))):
			return false
	return true

## The first free place, or (-1, -1).
static func spot(list: Array, grid: Vector2i, item: Dictionary) -> Vector2i:
	for y in grid.y:
		for x in grid.x:
			if fits(list, grid, item, x, y):
				return Vector2i(x, y)
	return Vector2i(-1, -1)

## Jewels go on the piles that are there first.
static func put(list: Array, grid: Vector2i, item: Dictionary) -> bool:
	var at := spot(list, grid, item)
	if item.type == "jewel":
		item.n = count(item)
		var piles := list.filter(func(i): return same_pile(i, item) and count(i) < Rules.STACK)
		var room: int = piles.reduce(func(sum, i): return sum + Rules.STACK - count(i), 0)
		if at.x < 0 and room < count(item):
			return false
		for i: Dictionary in piles:
			pile_up(i, item)
		if item.n == 0:
			return true
	if at.x < 0:
		return false
	item.x = at.x
	item.y = at.y
	list.append(item)
	return true
