"""Writes data/*.json: every tunable number lives there, never in gameplay code."""
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
def w(n, o): json.dump(o, open(os.path.join(D, n + '.json'), 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
# allele frequencies per breed; 'bias' is fictional balancing on a 0-100 scale, never a hard lock
G = lambda E=.6, A=.7, Cr=0, D=0, Gr=.05, TO=0, LP=0: dict(E=E, A=A, Cr=Cr, D=D, G=Gr, TO=TO, LP=LP)
w('breeds', {
 'thoroughbred': dict(name='Thoroughbred', origin='England', hands='15.2-17', blurb='Long, lean and leggy. The classic flat racer, at its best over a mile and beyond.', bias=dict(speed=6, accel=0, stamina=5, recovery=2, agility=-2, temper=-5), genes=G(.55, .75, 0, 0, .04), price=1.15, weight=10),
 'quarter': dict(name='Quarter Horse', origin='United States', hands='14-16', blurb='Compact, deep and hugely powerful behind. Explosive out of the gate.', bias=dict(speed=3, accel=10, stamina=-9, recovery=1, agility=5, temper=5), genes=G(.35, .6, .16, .14, .05), price=1.0, weight=9),
 'arabian': dict(name='Arabian', origin='Arabian Peninsula', hands='14.1-15.1', blurb='Dished face, arched neck, tail held high. Famous for going all day.', bias=dict(speed=-4, accel=-3, stamina=12, recovery=8, agility=4, temper=-2), genes=G(.5, .65, 0, 0, .3), price=1.1, weight=7),
 'appaloosa': dict(name='Appaloosa', origin='United States', hands='14.2-16', blurb='Spotted coat, sparse mane and a steady head. Holds its nerve in traffic.', bias=dict(speed=0, accel=3, stamina=2, recovery=4, agility=3, temper=7), genes=G(.5, .6, .06, .06, .02, 0, .62), price=.95, weight=6),
 'paint': dict(name='American Paint', origin='United States', hands='14.2-16', blurb='Stock-horse muscle under a bold patched coat. Quick feet and a big heart.', bias=dict(speed=1, accel=6, stamina=-3, recovery=2, agility=6, temper=3), genes=G(.4, .6, .14, .1, .03, .62), price=.95, weight=6),
 'warmblood': dict(name='Warmblood', origin='Europe', hands='16-17.2', blurb='Tall, balanced and trainable. A sport horse with a ground-eating stride.', bias=dict(speed=1, accel=-4, stamina=7, recovery=4, agility=2, temper=6), genes=G(.55, .7, .03, 0, .1), price=1.05, weight=5),
 'mustang': dict(name='Mustang', origin='United States', hands='13.2-15', blurb='Small, tough and clever, with a wild mane. Recovers faster than anyone.', bias=dict(speed=-3, accel=2, stamina=6, recovery=11, agility=6, temper=-7), genes=G(.55, .65, .1, .22, .06, .08, .05), price=.75, weight=5),
})
# six-step ramps, dark to light; hue shifts to purple in shadow and gold in light
C = lambda b, p=None, m=None: dict(body=b.split(), points=(p or b).split(), mane=(m or p or b).split())
BK = '0c0a12 15121c 211c28 322a36 4a3f48 6a5c60'
w('coats', {
 'bay': dict(name='Bay', rarity=1, **C('2a0f12 4c1c18 74301d 9c4a24 c06c30 e09a4c', BK)),
 'dark_bay': dict(name='Dark Bay', rarity=1, **C('180a10 2e1418 48201c 663022 88482c b0703f', BK)),
 'chestnut': dict(name='Chestnut', rarity=1, **C('341014 5e2018 8c3818 b85620 dc7c30 f4aa58', None, '4a1a18 742c1c a04820 c86a2c e8944c fcc07c')),
 'liver': dict(name='Liver Chestnut', rarity=1.1, **C('1e0c12 3a181a 582820 783c28 9c5838 c48458')),
 'black': dict(name='Black', rarity=1.25, **C('08080e 12111a 1e1c28 302d3c 4a4858 74748c')),
 'gray': dict(name='Gray', rarity=1.15, **C('3a3a50 5c5e76 82869c a8adbe ccd1da ecf0f2', '2a2838 403e50 5e5c70 7e7e92 a4a6b4 ccd0d8', '44445a 6a6c84 9296aa babfcc dce0e6 f8fafa')),
 'white_gray': dict(name='Snow Gray', rarity=1.3, **C('5a5a78 8a8ca6 b4b8ca d6dae2 eef0f0 fffefa', '4a4a62 74768c 9c9fb2 c4c8d2 e2e4e8 f8f8f6')),
 'palomino': dict(name='Palomino', rarity=1.5, **C('5a2c18 8c5020 bc7c2c dfa840 f4cc68 fee8a4', None, '8c7864 b8a48c dccbb0 f2e6d0 fdf8ea ffffff')),
 'buckskin': dict(name='Buckskin', rarity=1.45, **C('4a2818 7a4c28 a87840 cda05c e6c480 f8e4b0', BK)),
 'cremello': dict(name='Cremello', rarity=1.8, **C('8c6858 b8947c dcbc9c f0d8bc fbecd8 fffaf0', None, 'a89484 ccb8a4 e8dac8 f8efe2 fffaf2 ffffff')),
 'dun': dict(name='Dun', rarity=1.4, stripe=1, **C('42281e 6c4830 987048 bc9460 d8b880 f0dcac', BK)),
 'red_dun': dict(name='Red Dun', rarity=1.4, stripe=1, **C('4c2018 7c3c28 ac6440 d08c5c e8b484 f8dab4', '4a1814 702a1c 984428 bc6438 dc8c58 f4bc8c')),
 'grullo': dict(name='Grullo', rarity=1.6, stripe=1, **C('28242e 443e48 645c64 867c80 aaa09c d0c8bc', BK)),
})
w('names', dict(
 first='Golden Silver Midnight Copper Desert Thunder Whiskey Prairie Lucky Crimson Dusty Northern Velvet Wild River Morning Iron Sugar Honey Autumn Winter Summer Royal Quiet Dancing Blazing Painted Starlit Rolling Lonesome Amber Cedar Juniper Canyon Cobalt Marble Secret Restless Gentle Stormy Bourbon Sierra Dakota Maple Scarlet Gilded Hollow Rambling Little Big Bold'.split(),
 second='Comet Whisper Rose Spirit Arrow Dancer Ember Legend Breeze Fox Penny Rebel Ridge Song Bandit Echo Sparrow Flint Duchess Marshal Promise Ransom Sage Falcon Melody Drifter Moon Horizon Biscuit Wager Clover Lantern Ballad Harvest Tempest Mirage Willow Outlaw Star Fable Gambit Storm Magpie Valentine Rocket Wildfire Trinket Bellamy Hickory Saga'.split(),
 foal='Pip Dot Bean Sprout Button Peanut Clover Pepper Scout Ziggy Nutmeg Ginger Tiko Waffles Olive Juno Moss Fern Rusty Biscuit'.split(),
 people='Hattie Wells,Amos Reed,June Calloway,Silas Boone,Marta Quinn,Theo Vance,Ruby Tran,Walt Harlow,Ines Prado,Cody Marsh,Nell Okafor,Gus Lindqvist,Dahlia Stone,Ray Whitlock,Opal Jensen,Mateo Cruz,Birdie Lang,Hank Dufresne'.split(',')))
w('stables', [dict(name=n, owner=o, silk=s, a=a, b=b, cap=c, style=y) for n, o, s, a, b, c, y in (
 ('Blackwater Racing', 'Vivian Blackwater', 'chevrons', '2a2436', 'd83c44', 'd83c44', 'front'), ('Sunny Creek', 'Earl Tibbs', 'spots', 'f4c840', '3c60bc', 'f4c840', 'stalker'), ('Hollow Pine', 'Greta Holm', 'hoops', '2f8a4c', 'f6f4ea', '2f8a4c', 'closer'),
 ('Redstone Ranch', 'Buck Ferris', 'halves', 'c83436', 'f6f4ea', 'c83436', 'front'), ('Lavender Hill', 'Odette Lam', 'star', '7850ac', 'fce878', 'f488a0', 'closer'), ('Copper Kettle', 'Sam Osei', 'checks', 'e47c2c', '2a2436', 'e47c2c', 'stalker'),
 ('Silverline Stud', 'Ivor Kane', 'stripes', 'a8b8c0', '28446a', '28446a', 'front'), ('Marigold Farm', 'Pilar Soto', 'sash', 'f488a0', 'f6f4ea', 'dc5c80', 'stalker'), ('Northwind', 'Astrid Bell', 'quarters', '5cb0dc', 'f6f4ea', '5cb0dc', 'closer'), ('Old Mill', 'Jonah Pike', 'plain', '7c4028', 'ecc868', 'ecc868', 'stalker'))])
w('silks', ['plain', 'hoops', 'stripes', 'sash', 'star', 'checks', 'halves', 'chevrons', 'spots', 'quarters'])
w('colors', 'd83c44 e47c2c f4c840 8cc850 2f8a4c 2fa8a0 5cb0dc 3c60bc 28305c 7850ac dc5c80 f8b4c4 f6f4ea a8b8c0 5c6078 2a2436 7c4028 ecc868'.split())
w('tiers', [
 dict(id='village', name='Village Dash', rep=0, fee=0, purse=320, rating=[20, 31], field=[5, 6], rep_gain=3, color='8cc850', blurb='Free to enter. A friendly run on the common.'),
 dict(id='local', name='Local Stakes', rep=0, fee=80, purse=900, rating=[29, 42], field=[6, 7], rep_gain=8, color='5cb0dc', blurb='County fairgrounds, honest prize money.'),
 dict(id='regional', name='Regional Cup', rep=60, fee=250, purse=2600, rating=[42, 55], field=[7, 8], rep_gain=18, color='f4c840', blurb='The best stables in three counties.'),
 dict(id='national', name='National Classic', rep=220, fee=700, purse=7500, rating=[56, 69], field=[8, 8], rep_gain=40, color='e47c2c', blurb='Packed stands and serious horses.'),
 dict(id='elite', name='Elite Invitational', rep=560, fee=1800, purse=20000, rating=[70, 82], field=[8, 8], rep_gain=80, color='7850ac', blurb='Only proven names get a gate.'),
 dict(id='gold', name='The Gold Cup', rep=900, fee=4000, purse=60000, rating=[80, 90], field=[8, 8], rep_gain=200, color='f4c840', blurb='The championship. Run once a season.', championship=True)])
w('courses', [dict(id='willow', name='Willow Creek', surface='turf', stand=0, sky='day'), dict(id='dustbowl', name='Red Mesa Downs', surface='dirt', stand=1, sky='dusk'), dict(id='highland', name='Highland Park', surface='turf', stand=1, sky='day'), dict(id='harbor', name='Harbor Lights', surface='dirt', stand=1, sky='night'), dict(id='meadow', name='Golden Meadow', surface='turf', stand=1, sky='sunset')])
w('race', dict(lanes=8, lane_width=1.15, distances=[600, 800, 1000, 1200, 1600, 2000], loop=1200, straight=330, purse_split=[.60, .22, .11, .05, .02],
 speed_base=15.4, speed_per=.034, accel_base=2.3, accel_per=.034, pace_speed=[.785, .885, .955], pace_drain=[.45, 1.0, 1.95], endurance_base=30, endurance_per=1.42, recovery_base=.004, recovery_per=.00009,
 tired_speed=.75, burst_speed=.085, burst_time=3.2, burst_cost=.12, burst_cool_base=13, burst_cool_per=.06, perfect_bonus=.45, draft_near=1.2, draft_far=7.5, draft_save=.28, draft_speed=.012, body_len=2.6, lane_rate_base=.85, lane_rate_per=.011,
 ai_noise=.02, spook=.0022, condition_floor=.86))
w('economy', dict(start_money=5000, day_seconds=110, week_days=7, year_days=28, race_hour=14, horse_upkeep=14, loan_max=4000, loan_interest=.05, starter_choices=4, stable_upkeep=20, inspect_fee=60, vet_cost=180, farrier_cost=70, hoof_days=21, sell_factor=.82, market_size=6, warn_days=5, bet_max_share=.25, bet_margin=.14, breed_cost=600, stud_fee=900, gestation_days=8, breed_cooldown=14, foal_days=14, adult_days=56, retire_age=12, train_gain=.085, move_fee=25))
w('items', [dict(id=i, name=n, cat=c, price=p, icon=ic, desc=d, **k) for i, n, c, p, ic, d, k in (
 ('hay', 'Meadow Hay', 'feed', 8, 'hay', 'Everyday forage. A good plain meal.', dict(stack=True, food=48, mood=1)),
 ('oats', 'Rolled Oats', 'feed', 16, 'oats', 'A richer meal that keeps energy up.', dict(stack=True, food=62, energy=5)),
 ('apple', 'Crisp Apple', 'treat', 6, 'apple', 'A small treat. Lifts the mood.', dict(stack=True, food=4, mood=10)),
 ('carrot', 'Carrots', 'treat', 5, 'carrot', 'Crunchy, orange, adored.', dict(stack=True, food=5, mood=8)),
 ('groom', 'Grooming Supplies', 'care', 7, 'brush', 'Used up once per grooming session.', dict(stack=True)),
 ('saddle_race', 'Racing Saddle', 'tack', 180, 'saddle', 'Feather-light flat racing saddle.', dict(slot='saddle', free=True)),
 ('cloth_white', 'White Number Cloth', 'tack', 40, 'cloth', 'Classic plain cloth.', dict(slot='cloth', color='f6f4ea', free=True)),
 ('cloth_navy', 'Navy Number Cloth', 'tack', 60, 'cloth', 'Deep navy with a crisp edge.', dict(slot='cloth', color='28305c')),
 ('cloth_crimson', 'Crimson Number Cloth', 'tack', 60, 'cloth', 'Hard to miss at the post.', dict(slot='cloth', color='c83436')),
 ('cloth_gold', 'Gold Number Cloth', 'tack', 240, 'cloth', 'For horses who intend to win.', dict(slot='cloth', color='f4c840')),
 ('cloth_emerald', 'Emerald Number Cloth', 'tack', 60, 'cloth', 'Rich racing green.', dict(slot='cloth', color='2f8a4c')),
 ('bridle_brown', 'Leather Bridle', 'tack', 60, 'bridle', 'Oiled brown leather.', dict(slot='bridle', color='6c3c24', free=True)),
 ('bridle_black', 'Black Bridle', 'tack', 90, 'bridle', 'Polished black leather.', dict(slot='bridle', color='2a2436')),
 ('bridle_red', 'Scarlet Bridle', 'tack', 120, 'bridle', 'Show-day scarlet.', dict(slot='bridle', color='c83436')))])
w('buildings', {k: v for k, v in dict(
 farmhouse=dict(name='Farmhouse', cat='home', cost=0, w=4, d=4, fixed=True, icon='ranch', desc='Home. Sleep here to skip to morning.'),
 stable1=dict(name='Small Stable', cat='stable', cost=1800, w=4, d=3, capacity=3, upgrade='stable2', icon='ranch', desc='Three stalls for three horses.'),
 stable2=dict(name='Stable', cat='stable', cost=2600, w=6, d=3, capacity=5, upgrade='stable3', from_upgrade=True, icon='ranch', desc='Five roomy stalls.'),
 stable3=dict(name='Grand Stable', cat='stable', cost=4800, w=8, d=3, capacity=8, from_upgrade=True, icon='ranch', desc='Eight stalls under one long roof.'),
 paddock=dict(name='Paddock', cat='horse', cost=700, w=7, d=6, icon='hay', turnout=4, desc='Turnout for up to four horses. Lifts mood and recovery every day.'),
 pen=dict(name='Training Pen', cat='horse', cost=1500, w=6, d=6, train=.35, icon='race', desc='Training is 35% more effective.'),
 feed=dict(name='Feed Store', cat='work', cost=650, w=2, d=2, discount=.2, icon='oats', desc='Buy feed and care supplies 20% cheaper.'),
 tack=dict(name='Tack Room', cat='work', cost=600, w=2, d=2, icon='saddle', desc='Unlocks custom tack and cleaner kit.'),
 vet=dict(name='Vet Clinic', cat='work', cost=2400, w=3, d=2, heal=2, icon='medkit', desc='Horses regain health twice as fast.'),
 breeding=dict(name='Breeding Barn', cat='work', cost=3200, w=4, d=3, icon='breeding', desc='Required to breed your own foals.'),
 staff=dict(name='Bunkhouse', cat='work', cost=1100, w=3, d=2, staff=3, icon='staff', desc='Room for three more staff.'),
 windmill=dict(name='Windmill', cat='decor', cost=900, w=2, d=2, mood=2, icon='ranch', desc='Pumps water, turns prettily.'),
 water_tower=dict(name='Water Tower', cat='decor', cost=750, w=2, d=2, mood=1, water=True, icon='water', desc='Keeps every trough topped up.'),
 **{k: dict(name=n, cat='decor', cost=c, w=1, d=1, mood=m, icon='star', desc=d) for k, n, c, m, d in (('lamp', 'Yard Lamp', 60, .3, 'Warm light after dark.'), ('bench', 'Bench', 45, .2, 'For watching horses.'), ('well', 'Stone Well', 180, .5, 'Older than the farmhouse.'), ('oak0', 'Oak Tree', 70, .4, 'Shade for years.'), ('maple0', 'Autumn Maple', 90, .5, 'Always in its colours.'), ('pine0', 'Pine', 60, .3, 'Smells like the hills.'), ('bush1', 'Rose Bush', 35, .2, 'Pink blooms.'), ('flowers0', 'Poppies', 15, .1, 'A splash of red.'), ('flowers2', 'Lavender', 15, .1, 'Calming purple.'), ('hay_round', 'Round Bale', 40, .1, 'Rustic charm.'), ('barrel', 'Barrel', 25, .1, 'Probably empty.'), ('jump', 'Practice Jump', 120, .3, 'Purely for show.'))}).items()})
w('staff', dict(hand=dict(name='Stable Hand', wage=[90, 150], capacity=[3, 6], icon='staff', does='Feeds, waters and grooms up to {cap} horses each day.'), trainer=dict(name='Trainer', wage=[160, 280], capacity=[2, 4], icon='race', does='Runs the daily plan for up to {cap} horses, and trains better.'), vet=dict(name='Veterinarian', wage=[220, 340], capacity=[4, 8], icon='medkit', does='Watches health and speeds recovery.', rep=60), farrier=dict(name='Farrier', wage=[120, 190], capacity=[4, 8], icon='horseshoe', does='Keeps every hoof on schedule.', rep=20), manager=dict(name='Ranch Manager', wage=[260, 380], capacity=[1, 1], icon='finance', does='Restocks feed and supplies before they run out.', rep=120)))
print('data written')
