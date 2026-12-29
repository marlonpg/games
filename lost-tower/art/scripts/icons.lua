-- Pictures of every item: --script-param set=bag   for the inventory (20 px per cell), items.png + items.json
--                         --script-param set=ground for items that lie on the floor, loot.png
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local G = dofile(ROOT .. "/art/scripts/gear.lua")(S)
local sin, cos, pi, max, min, abs, rad, floor = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.rad, math.floor
local GROUND = app.params.set == "ground"
-- name, cells across, cells down
local LIST = { {"weapon_shovel",1,3}, {"weapon_dagger",1,2}, {"weapon_axe",2,3}, {"weapon_spear",1,4}, {"weapon_sword",1,3}, {"weapon_greatsword",2,4},
  {"helm_hood",2,2}, {"helm_cap",2,2}, {"helm_iron",2,2}, {"helm_knight",2,2}, {"helm_crown",2,2},
  {"armor_rags",2,3}, {"armor_leather",2,3}, {"armor_iron",2,3}, {"armor_tower",2,3},
  {"gloves_rags",2,2}, {"gloves_leather",2,2}, {"gloves_iron",2,2}, {"gloves_tower",2,2},
  {"boots_rags",2,2}, {"boots_leather",2,2}, {"boots_iron",2,2}, {"boots_tower",2,2},
  {"cloak_red",2,3}, {"cloak_moss",2,3}, {"cloak_shadow",2,3},
  {"shield_coffin",2,3}, {"shield_buckler",2,2}, {"shield_kite",2,3}, {"shield_tower",2,4},
  {"ring_copper",1,1}, {"ring_bone",1,1}, {"ring_blood",1,1}, {"jewel_bless",1,1}, {"jewel_soul",1,1}, {"jewel_chaos",1,1},
  {"weapon_mace",2,3}, {"weapon_halberd",2,4}, {"weapon_cleaver",2,3}, {"weapon_spit",1,4}, {"helm_cowl",2,2}, {"helm_bell",2,2}, {"helm_sack",2,2}, {"helm_cinder",2,2},
  {"armor_habit",2,3}, {"armor_drowned",2,3}, {"armor_apron",2,3}, {"armor_cinder",2,3}, {"gloves_drowned",2,2}, {"gloves_hide",2,2}, {"gloves_cinder",2,2},
  {"boots_eelskin",2,2}, {"boots_nailed",2,2}, {"boots_cinder",2,2}, {"cloak_weed",2,3}, {"cloak_soot",2,3}, {"shield_round",2,3}, {"shield_pot",2,3}, {"ring_pearl",1,1}, {"ring_ember",1,1},
  {"weapon_branch",1,4}, {"weapon_candle",1,4}, {"weapon_crosier",1,4}, {"weapon_marrow",1,4}, {"weapon_beacon",1,4}, {"weapon_mirror",1,4}, {"weapon_hammer",2,3}, {"weapon_saber",1,3}, {"weapon_rapier",1,3}, {"weapon_shard",2,4},
  {"helm_hat",2,2}, {"helm_veil",2,2}, {"helm_sallet",2,2}, {"helm_miter",2,2}, {"helm_mask",2,2}, {"armor_robe",2,3}, {"armor_vestment",2,3}, {"armor_shroud",2,3}, {"armor_brigand",2,3}, {"armor_chaplain",2,3}, {"armor_mirror",2,3}, {"armor_gown",2,3},
  {"gloves_mailed",2,2}, {"gloves_silver",2,2}, {"boots_march",2,2}, {"boots_silver",2,2}, {"cloak_banner",2,3}, {"cloak_silk",2,3}, {"shield_pavise",2,4}, {"shield_glass",2,3}, {"ring_signet",1,1}, {"ring_glass",1,1}, {"jewel_creation",1,1}, {"jewel_harmony",1,1},
  {"weapon_thorn",1,4}, {"weapon_sickle",2,2}, {"weapon_scythe",2,4}, {"helm_beak",2,2}, {"helm_wreath",2,2}, {"armor_bark",2,3}, {"armor_sower",2,3}, {"gloves_root",2,2}, {"boots_root",2,2}, {"cloak_moth",2,3}, {"shield_hedge",2,3}, {"ring_seed",1,1},
  {"weapon_brand",1,3}, {"weapon_maul",2,4}, {"weapon_crucible",1,4}, {"helm_weld",2,2}, {"helm_soothood",2,2}, {"armor_plate",2,3}, {"armor_smoke",2,3}, {"gloves_mitts",2,2}, {"boots_soles",2,2}, {"cloak_scorch",2,3}, {"shield_door",2,3}, {"ring_slag",1,1},
  {"weapon_quill",1,4}, {"weapon_tome",2,4}, {"weapon_inkwell",1,4}, {"helm_fold",2,2}, {"helm_reader",2,2}, {"armor_vellum",2,3}, {"armor_margin",2,3}, {"gloves_ink",2,2}, {"boots_felt",2,2}, {"cloak_pages",2,3}, {"shield_book",2,3}, {"ring_seal",1,1},
  {"weapon_nail",1,3}, {"weapon_cross",2,4}, {"weapon_censer",1,4}, {"helm_cone",2,2}, {"helm_halo",2,2}, {"armor_reliquary",2,3}, {"armor_surplice",2,3}, {"gloves_pierced",2,2}, {"boots_pilgrim",2,2}, {"cloak_altar",2,3}, {"shield_rose",2,3}, {"ring_vow",1,1},
  {"weapon_regent",1,3}, {"weapon_spade",2,4}, {"weapon_gravelamp",1,4}, {"helm_digger",2,2}, {"helm_diadem",2,2}, {"armor_barrow",2,3}, {"armor_winding",2,3}, {"gloves_bonehand",2,2}, {"boots_clay",2,2}, {"cloak_pall",2,3}, {"shield_headstone",2,3}, {"ring_royal",1,1},
  {"weapon_headsman",2,3}, {"weapon_stake",1,4}, {"weapon_furnace",2,3}, {"weapon_lance",1,4}, {"weapon_splitter",2,4}, {"jewel_charm",1,1}, {"jewel_nail",1,1} }
local BODY = { rags = { G.CLOTH, S.COAT }, leather = { G.LEATHER, S.COAT }, iron = { G.PLATE, G.MAIL }, tower = { G.BLACK, G.PURPLE, S.GOLD },
  habit = { G.MAIL, G.ROBE, S.WOOD }, drowned = { G.VERD, G.WEED }, apron = { G.HIDE, S.COAT, S.WOOD }, cinder = { G.SOOT, S.CAPE, G.EMBER }, hide = { G.HIDE, S.COAT }, eelskin = { G.ROBE, S.COAT }, nailed = { S.WOOD, S.COAT, S.IRON },
  robe = { G.ASH, G.ASH }, vestment = { G.VERD, G.VERD, S.GOLD }, shroud = { G.SOOT, G.SOOT, G.EMBER }, brigand = { G.RUST, G.MAIL }, chaplain = { G.BANNER, G.BANNER, S.LINEN }, mirror = { G.SILVER, G.PURPLE, S.GOLD }, gown = { G.PURPLE, G.SILK, G.SILVER },
  mailed = { G.MAIL, G.RUST }, silver = { G.SILVER, G.SILVER, S.GOLD }, march = { G.RUST, S.COAT }, bark = { G.THORN, G.WING, G.ROOTS }, sower = { G.DUSTY, G.DUSTY, G.ROSE }, root = { G.ROOTS, G.THORN }, plate = { G.COLD, G.HIDE, G.EMBER }, smoke = { G.SMOKE, G.SMOKE, G.EMBER }, mitts = { G.HIDE, G.HIDE, G.COLD }, soles = { G.COLD, G.COLD, G.EMBER },
  vellum = { G.VELLUM, G.PAGE, G.WAX }, margin = { G.INK, G.INK, G.PAGE }, ink = { G.PAGE, G.PAGE, G.INK }, felt = { G.FELT, G.FELT, G.WAX },
  reliquary = { G.RELIC, G.WINE, S.BONE }, surplice = { S.LINEN, S.LINEN, G.WINE }, pierced = { S.LINEN, S.LINEN, G.WINE }, pilgrim = { G.LEATHER, S.LINEN },
  barrow = { G.TOMB, G.REDPALL, G.BONES }, winding = { G.SHEET, G.SHEET, G.CLAY }, bonehand = { G.BONES, G.BONES }, clay = { G.CLAY, G.CLAY, G.TOMB } }
local LONG = { robe = 1, vestment = 1, shroud = 1, chaplain = 1, gown = 1, sower = 1, smoke = 1, margin = 1, winding = 1 }

-- Everything is drawn around (0, 0), with 20 units per cell.
local function draw(C, name, w, h)
  local slot, kind = name:match("(%a+)_(%a+)")
  local hw, hh = w*10, h*10
  if slot == "weapon" then
    local k, x, y, a = table.unpack(({ shovel = { 1.18, 0, 10, -90 }, dagger = { 1.45, 0, 7.4, -90 }, axe = { 1.62, -2.5, 6.4, -84 }, spear = { 1.02, 0, 12, -90 }, sword = { 1.34, 0, 13.4, -90 }, greatsword = { 1.13, 0, 18.4, -90 }, mace = { 1.56, 0, 17, -78 }, halberd = { 1.02, -2, 14, -86 }, cleaver = { 1.66, -4, 17, -84 }, spit = { .98, 0, 13, -90 },
      branch = { 1.05, 0, 7, -90 }, candle = { 1.05, 0, 8, -90 }, crosier = { 1.02, -2, 6, -88 }, marrow = { 1.02, 0, 9, -90 }, beacon = { 1.04, 0, 8, -90 }, mirror = { 1.0, 0, 10, -90 }, hammer = { 1.3, -1, 10, -84 }, saber = { 1.34, 2, 13.4, -86 }, rapier = { 1.12, 0, 15.6, -90 }, shard = { 1.13, 1, 18.4, -88 }, thorn = { 1.02, 0, 8, -90 }, sickle = { 1.18, -6, 11, -92 }, scythe = { 1.0, -11, 14, -88 }, brand = { 1.1, 0, 17, -90 }, maul = { 1.06, -2, 13, -88 }, crucible = { 1.02, 0, 8, -90 }, quill = { 1.02, 0, 12, -90 }, tome = { 1.1, 0, 18, -90 }, inkwell = { .98, 0, 11, -90 }, nail = { 1.06, 0, 17, -90 }, cross = { 1.04, 0, 18, -90 }, censer = { .98, 0, 11, -90 }, regent = { 1.12, 0, 14.4, -90 }, spade = { 1.0, 0, 15, -90 }, gravelamp = { .98, 2, 11, -90 }, headsman = { 1.24, -3, 11, -86 }, stake = { 1.0, 0, 12, -90 }, furnace = { 1.16, -3, 12, -86 }, lance = { .98, 0, 12.6, -90 }, splitter = { 1.2, 0, 14, -90 } })[kind])
    if GROUND then x, y, a = 0, 0, 0 end
    G.weapon(S.scaled(C, k), kind, x, y, a)
  elseif slot == "helm" then local k = (kind == "knight" or kind == "crown") and 2.45 or 2.75; local tall = ({ cowl = 1.6, bell = 1.5, sack = 1, cinder = 1.4, hat = 2, veil = -1.6, sallet = .6, miter = 1.8, mask = -.6, beak = .2, wreath = 1.4, weld = .4, soothood = 1.7, fold = .4, reader = 1.4, cone = 4, halo = 3, digger = 1.4, diadem = 2 })[kind]; if tall then k = 2.2; G.helm(S.scaled(C, k), kind, .4, tall, 0, true); return end; G.helm(S.scaled(C, k), kind, kind == "knight" and 1.4 or 0, kind == "crown" and 1.4 or (kind == "knight" and .9 or -.2), 0, true)
  elseif slot == "shield" then local k = ({ coffin = 1.92, buckler = 2.05, kite = 1.82, tower = 2.04, round = 1.6, pot = 1.5, pavise = 1.95, glass = 1.55, hedge = 1.6, door = 1.78, book = 1.86, rose = 1.8, headstone = 1.84 })[kind]; G.shield(S.scaled(C, k), kind, 0, -1, 0, 1, .02)
  elseif slot == "armor" then
    local r, r2, trim = table.unpack(BODY[kind])
    if kind == "rags" or kind == "leather" or LONG[kind] then for _, s in ipairs({ -1, 1 }) do C:limb(s*10, -20, s*15.4, 0, 5, 3.6, r2, { bias = -.04 }); C:limb(s*13.4, 1.4, s*17, .6, .9, .9, S.WOOD) end end
    C:loft({ {0, 6, 10.4}, {0, 16, 12.6}, {0, LONG[kind] and 28.6 or 26, LONG[kind] and 15 or 12} }, r2, { fold = { 4, .6, 1 }, tear = LONG[kind] and .1 or .3, seed = 4, bias = -.06 })
    C:loft({ {0, -23, 9}, {0, -17, 13.6}, {0, -6, 12.4}, {0, 6, 9.6}, {0, 13, 11} }, r, { bias = .03, curve = .95, fold = kind == "rags" and { 3, .35, 1 } or nil, tex = function(u, v)
      local b = 0
      if kind == "leather" then b = ((floor(u*5+20) % 2 == 0 and floor(v*13) % 3 == 0) and .16 or 0) + (abs(u) < .05 and -.24 or 0)
      elseif kind == "brigand" then b = ((floor(u*4+20) % 2 == 0 and floor(v*13) % 3 == 0) and .3 or 0) + (abs(u) < .05 and -.24 or 0)
      elseif LONG[kind] then b = (abs(u - .2 + v*.4) < .05 and -.24 or 0) + sin(u*9)*.06
      elseif kind ~= "rags" then b = (abs(u) < .07 and v < .7 and .2 or 0) + (abs(v - .42 - .1*(1-u*u)) < .02 and abs(u) > .1 and -.26 or 0) + ((abs(v-.72) < .02 or abs(v-.86) < .02) and -.26 or 0) end
      return b + (S.fbm(u*4+9, v*9, 6, 2)-.5)*.14 end })
    C:loft({ {0, -25, 5}, {0, -22, 6} }, S.DARK, { shadow = .5 }); C:limb(-6, -23.4, 6, -23.4, 1.6, 1.6, trim or r, { bias = .14 })
    if kind ~= "rags" then C:limb(-10, 5, 10, 5, 1.6, 1.6, trim or S.BOOT, { bias = .06 }); C:ball(0, 5, 2.6, 2.6, S.GOLD, { bias = .02 }) else C:limb(-9, 6, 10, 4, 1.1, 1.1, S.WOOD, { bias = .1 }) end
    if kind == "iron" or kind == "tower" or kind == "drowned" or kind == "cinder" or kind == "brigand" or kind == "mirror" or kind == "bark" or kind == "plate" or kind == "vellum" or kind == "reliquary" or kind == "barrow" then for _, s in ipairs({ -1, 1 }) do for q = 2, 0, -1 do C:ball(s*(13 + q*1.1), -17 + q*4.4, 5.6 - q*.5, 4.6, r, { bias = .06 - q*.03 }); if trim then C:limb(s*(9 + q), -14.4 + q*4.4, s*(18 + q*.4), -13.6 + q*4.4, .8, .8, trim) end end end end
    if kind == "tower" then C:limb(0, -14, 0, -2, 1.2, 1.2, trim); for _, x in ipairs({ -4, 4 }) do C:limb(x, -12, x, -6, 1, 1, trim) end; C:limb(-5, -6, 5, -6, 1, 1, trim) end
  elseif slot == "gloves" then
    local r, r2, trim = table.unpack(BODY[kind]); if kind == "rags" then r = S.LINEN end
    for _, s in ipairs({ -1, 1 }) do local x = s*8.6
      C:loft({ {x+s*2, -16, 6.4}, {x+s*1, -8, 5}, {x, -1, 4.2} }, r, { bias = -.02, tex = function(u, v) return (kind == "rags" and (v*6) % 1 < .24 or kind ~= "rags" and abs(v-.12) < .06) and (kind == "rags" and -.2 or .16) or 0 end })
      C:ball(x, 3, 5, 5.4, kind == "rags" and S.SKIN or r, { bias = .06 }); for f = -1, 1 do C:limb(x + f*3, 5, x + f*3.2, 13 - abs(f), 1.8, 1.4, kind == "rags" and S.SKIN or r, { bias = .04 - f*s*.03 }); if kind == "iron" or kind == "tower" then C:ball(x + f*3, 5.6, 1.7, 1.5, trim or r, { bias = .18 }) end end
      C:limb(x - s*4, 1, x - s*7, 7, 1.9, 1.4, kind == "rags" and S.SKIN or r, { bias = .02 }); if trim then C:limb(x-4+s*2, -15.4, x+4+s*2.6, -15.4, 1, 1, trim) end end
  elseif slot == "boots" then
    local r, r2, trim = table.unpack(BODY[kind]); if kind == "rags" then r = S.LINEN end
    for _, q in ipairs({ {-3, -1.4}, {7, 0} }) do local x, y, b = q[1] - 4, q[2], q[1] < 0 and -.1 or 0
      C:loft({ {x, y-16, 5.4}, {x, y-6, 4.4}, {x-.4, y+6, 4} }, r, { bias = b, tex = function(u, v) return kind == "rags" and ((v*6) % 1 < .25 and -.2 or 0) or (abs(u-.1) < .12 and .12 or 0) end })
      C:limb(x, y+10, x+8, y+11.6, 4.6, 3, kind == "rags" and S.COAT or r, { bias = b }); C:limb(x-4, y+14.4, x+11, y+14.4, 1, 1, S.BOOT, { bias = b - .04 })
      if kind == "iron" or kind == "tower" then C:ball(x+.6, y-14, 4.4, 4, trim or r, { bias = b + .12 }); C:limb(x-2, y+5, x+3.4, y+5, 1.2, 1.2, trim or r, { bias = b + .16 }) elseif kind == "leather" then C:limb(x-5, y-14, x+5, y-14, 2, 2, S.LINEN, { bias = b - .1 }); C:limb(x-3, y+3, x+4, y+2, .9, .9, S.WOOD, { bias = .1 }) end end
  elseif slot == "cloak" then local r = ({ red = S.CAPE, moss = G.GREEN, shadow = G.PURPLE, weed = G.WEED, soot = G.SOOT, banner = G.BANNER, silk = G.SILK, moth = G.WING, scorch = G.HIDE, pages = G.PAGE, altar = G.ALTAR, pall = G.REDPALL })[kind]
    C:loft({ {0, -22, 7}, {0, -12, 12}, {0, 6, 15}, {0, 27, 17} }, r, { fold = { 4.4, .75, .6 }, tear = kind == "red" and .3 or .1, seed = 3, curve = .7 })
    C:loft({ {0, -25, 6}, {0, -20, 9.4}, {0, -14, 11.4} }, r, { fold = { 3, .5, 1 }, tear = .2, seed = 5, bias = .1 }); if kind == "moth" then for _, e in ipairs({ -1, 1 }) do C:ball(e*7, 5, 3.6, 4.4, G.THORN); C:ball(e*7, 4.6, 1.7, 2.2, G.DUSTY, { bias = .3 }); C:ball(e*8.6, 19, 2, 2.6, G.THORN) end end; C:ball(0, -17, 2.6, 2.6, S.GOLD, { bias = .06 }); C:limb(-6, -18.6, 6, -18.6, .8, .8, S.GOLD, { bias = -.1 })
  elseif slot == "ring" then local r = ({ copper = S.WOOD, bone = S.BONE, blood = S.GOLD, pearl = G.VERD, ember = G.SOOT, signet = S.GOLD, glass = G.SILVER, seed = G.THORN, slag = G.SOOT, seal = S.GOLD, vow = G.RELIC, royal = S.GOLD })[kind]
    for i = 0, 23 do local a, b = i/24*2*pi, (i+1)/24*2*pi; C:limb(cos(a)*5, 2.4+sin(a)*5, cos(b)*5, 2.4+sin(b)*5, 1.5, 1.5, r, { bias = .06, shadow = .3 }) end
    C:ball(0, -4.4, 3, 3, ({ copper = G.GREEN, bone = S.STEEL, blood = S.BLOOD, pearl = S.LINEN, ember = G.EMBER, signet = G.BANNER, glass = G.SILVER, seed = G.DUSTY, slag = G.EMBER, seal = G.WAX, vow = G.REDGLASS, royal = G.GHOST })[kind], { bias = .24 }); C:dot(-1, -6, S.LINEN, { flat = true, glow = 1 })
  else G.jewel(C, kind) end
end

if GROUND then
  -- on the floor: half the size, weapons lie down
  S.sheet(ROOT, "loot", 60, 40, #LIST, 8, 30, 36, function(C, i)
    local q = LIST[i+1]; local slot, kind = q[1]:match("(%a+)_(%a+)"); local k = ({ weapon = .72, helm = .6, armor = .6, gloves = .6, boots = .62, cloak = .6, shield = .6, ring = .8, jewel = .9 })[slot]
    if (kind == "tower" or kind == "pavise") and slot == "shield" then k = .46 end
    local K = S.scaled(C, k); local D = {}
    local bottom = ({ weapon = 5, helm = 16, armor = 24, gloves = 13, boots = 15.4, cloak = 24, shield = 29, ring = 8, jewel = 8 })[slot]
    if kind == "buckler" then bottom = 17 elseif (kind == "tower" or kind == "pavise") and slot == "shield" then bottom = 37 end
    local dy, dx = -bottom - 1, slot == "weapon" and ({ shovel = -14, dagger = -10, axe = -11, spear = -12, sword = -18, greatsword = -20, mace = -14, halberd = -12, cleaver = -12, spit = -12, branch = -8, candle = -8, crosier = -7, marrow = -9, beacon = -8, mirror = -10, hammer = -12, saber = -14, rapier = -17, shard = -20, thorn = -8, sickle = -9, scythe = -10, brand = -14, maul = -12, crucible = -8, quill = -12, tome = -17, inkwell = -9, nail = -16, cross = -17, censer = -9, regent = -14, spade = -16, gravelamp = -9, headsman = -12, stake = -12, furnace = -13, lance = -12, splitter = -14 })[kind] or 0
    if slot == "weapon" then dy = -({ axe = 19, greatsword = 11, sword = 9, shovel = 7, dagger = 7, spear = 7, mace = 10, halberd = 12, cleaver = 11, spit = 8, branch = 12, candle = 9, crosier = 17, marrow = 9, beacon = 9, mirror = 10, hammer = 13, saber = 8, rapier = 8, shard = 9, thorn = 10, sickle = 14, scythe = 32, brand = 9, maul = 16, crucible = 11, quill = 9, tome = 13, inkwell = 11, nail = 8, cross = 15, censer = 11, regent = 12, spade = 12, gravelamp = 13, headsman = 13, stake = 8, furnace = 14, lance = 8, splitter = 17 })[kind] end
    for _, f in ipairs({ "limb", "ball", "loft", "blade", "dot" }) do D[f] = function(_, ...) local a = { ... }
      if f == "limb" then a[1], a[2], a[3], a[4] = a[1]+dx, a[2]+dy, a[3]+dx, a[4]+dy elseif f == "loft" then local t = {}; for n, p in ipairs(a[1]) do t[n] = { p[1]+dx, p[2]+dy, p[3] } end; a[1] = t else a[1], a[2] = a[1]+dx, a[2]+dy end
      return K[f](K, table.unpack(a)) end end
    draw(D, q[1], q[2], q[3])
  end)
else
  S.sheet(ROOT, "items", 40, 80, #LIST, 12, 0, 0, function(C, i)
    local q = LIST[i+1]; C.ox, C.oy = q[2]*10, q[3]*10
    draw(C, q[1], q[2], q[3])
  end)
  local rows = {}; for i, q in ipairs(LIST) do rows[i] = string.format('"%s":[%d,%d,%d]', q[1], i-1, q[2], q[3]) end
  local fh = io.open(ROOT .. "/assets/sprites/items.json", "w"); fh:write("{" .. table.concat(rows, ",\n") .. "}"); fh:close()
end
print("items", app.params.set)
