-- The gravedigger, cut in layers so that every piece of gear can be changed on its own.
-- One run per weapon, because each is held in its own way: --script-param weapon=axe
-- Each piece of gear gets a trimmed picture assets/hero/<weapon>/<piece>.png (colours above, light map below)
-- With --script-param only=armor_robe,helm_hat it draws just these pieces and keeps the others as they are.
-- and its places are in assets/hero/<weapon>.json. view/doll.gd puts them together.
-- weapon=back draws him on a ladder, seen from behind: one set for all weapons, and each weapon as weapon_<name>.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local KIND = app.params.weapon or "shovel"
local ONLY; if app.params.only then ONLY = {}; for n in app.params.only:gmatch("[%a_]+") do ONLY[n] = true end end
local function wanted(item) return not ONLY or ONLY[item] end
local sin, cos, pi, max, min, abs, rad, floor = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.rad, math.floor
local LENGTHS = { shovel = 34, axe = 25, sword = 34, dagger = 19, spear = 47, greatsword = 50, mace = 31, halberd = 50, cleaver = 28, spit = 50,
  branch = 36, candle = 40, crosier = 38, marrow = 40, beacon = 40, mirror = 42, hammer = 34, saber = 34, rapier = 41, shard = 50, sickle = 25, thorn = 42, scythe = 44, brand = 42, maul = 46, crucible = 42, quill = 49, tome = 50, inkwell = 42, nail = 45, cross = 50, censer = 42, regent = 40, spade = 52, gravelamp = 42, headsman = 34, stake = 50, furnace = 36, lance = 51, splitter = 40 }
local LEN = LENGTHS[KIND]
local STAVES = { branch = 1, candle = 1, crosier = 1, marrow = 1, beacon = 1, mirror = 1, thorn = 1, crucible = 1, inkwell = 1, censer = 1, gravelamp = 1 }
local STAFF = STAVES[KIND]
local BIG, LONG = KIND == "greatsword" or KIND == "halberd" or KIND == "shard" or KIND == "hammer" or KIND == "scythe" or KIND == "maul" or KIND == "tome" or KIND == "cross" or KIND == "spade", KIND == "spear" or KIND == "spit" or KIND == "quill" or KIND == "stake" or KIND == "lance" -- how it is held
local POINTED = KIND == "sword" or KIND == "rapier" or KIND == "dagger" or KIND == "nail" or LONG -- heavy attack is a thrust
local G = dofile(ROOT .. "/art/scripts/gear.lua")(S)
local PLATE, MAIL, LEATHER, BLACK, CLOTH, PURPLE, GREEN = G.PLATE, G.MAIL, G.LEATHER, G.BLACK, G.CLOTH, G.PURPLE, G.GREEN
local shield, helm = G.shield, G.helm
local function weapon(C, x, y, deg) G.weapon(C, KIND, x, y, deg) end

-- What each piece is made of. "iron" is the knight of the first drawings.
local ARMOR = {
  rags = { up = CLOTH, thigh = S.COAT, skirt = S.COAT },
  leather = { up = S.COAT, chest = LEATHER, cuisse = LEATHER, thigh = S.COAT, skirt = S.COAT, plate = LEATHER, belt = S.BOOT, stud = true, size = .86 },
  iron = { up = MAIL, chest = PLATE, cuisse = PLATE, thigh = MAIL, skirt = S.COAT, mail = MAIL, plate = PLATE, belt = S.BOOT, size = 1 },
  tower = { up = MAIL, chest = BLACK, cuisse = BLACK, thigh = MAIL, skirt = PURPLE, mail = PURPLE, plate = BLACK, belt = S.GOLD, trim = S.GOLD, size = 1.24 },
  habit = { up = MAIL, chest = MAIL, cuisse = G.ROBE, thigh = MAIL, skirt = G.ROBE, mail = G.ROBE, plate = G.ROBE, belt = S.WOOD, size = .84 },
  drowned = { up = MAIL, chest = G.VERD, cuisse = G.VERD, thigh = MAIL, skirt = G.WEED, mail = MAIL, plate = G.VERD, belt = S.BOOT, size = 1.14 },
  apron = { up = S.COAT, chest = G.HIDE, cuisse = S.COAT, thigh = S.COAT, skirt = G.HIDE, mail = G.HIDE, plate = S.IRON, belt = S.WOOD, size = .94 },
  cinder = { up = MAIL, chest = G.SOOT, cuisse = G.SOOT, thigh = MAIL, skirt = S.CAPE, mail = G.SOOT, plate = G.SOOT, belt = S.IRON, trim = G.EMBER, size = 1.28 },
  brigand = { up = MAIL, chest = G.RUST, cuisse = PLATE, thigh = S.COAT, skirt = G.BANNER, mail = G.RUST, plate = PLATE, belt = S.BOOT, stud = true, size = 1.12 },
  mirror = { up = MAIL, chest = G.SILVER, cuisse = G.SILVER, thigh = MAIL, skirt = PURPLE, mail = MAIL, plate = G.SILVER, belt = S.GOLD, trim = S.GOLD, size = 1.3 },
  bark = { up = G.ROOTS, chest = G.THORN, cuisse = G.THORN, thigh = S.COAT, skirt = G.WING, mail = G.ROOTS, plate = G.THORN, belt = S.BONE, trim = G.ROOTS, size = 1.26 },
  plate = { up = MAIL, chest = G.COLD, cuisse = G.COLD, thigh = MAIL, skirt = G.HIDE, mail = MAIL, plate = G.COLD, belt = S.IRON, trim = G.EMBER, size = 1.34 },
  vellum = { up = G.FELT, chest = G.VELLUM, cuisse = G.VELLUM, thigh = S.COAT, skirt = G.VELLUM, mail = G.PAGE, plate = G.VELLUM, belt = G.HIDE, trim = G.WAX, size = 1.16 },
  barrow = { up = MAIL, chest = G.TOMB, cuisse = G.TOMB, thigh = MAIL, skirt = G.REDPALL, mail = G.REDPALL, plate = G.TOMB, belt = S.WOOD, trim = G.BONES, size = 1.38 },
  reliquary = { up = MAIL, chest = G.RELIC, cuisse = G.RELIC, thigh = MAIL, skirt = G.WINE, mail = G.WINE, plate = G.RELIC, belt = S.BOOT, trim = S.BONE, size = 1.3 },
  -- robes, down to the feet
  winding = { up = G.SHEET, shirt = G.SHEET, thigh = S.COAT, skirt = G.SHEET, long = 1, hem = G.CLAY },
  surplice = { up = S.LINEN, shirt = S.LINEN, thigh = S.COAT, skirt = S.LINEN, long = 1, hem = G.WINE },
  margin = { up = G.INK, shirt = G.INK, thigh = S.COAT, skirt = G.INK, long = 1, hem = G.PAGE },
  smoke = { up = G.SMOKE, shirt = G.SMOKE, thigh = S.COAT, skirt = G.SMOKE, long = 1, hem = G.EMBER },
  sower = { up = G.DUSTY, shirt = G.DUSTY, thigh = S.COAT, skirt = G.DUSTY, long = 1, hem = G.ROSE },
  robe = { up = G.ASH, shirt = G.ASH, thigh = S.COAT, skirt = G.ASH, long = 1 },
  vestment = { up = G.VERD, shirt = G.VERD, thigh = S.COAT, skirt = G.VERD, long = 1, hem = S.GOLD },
  shroud = { up = G.SOOT, shirt = G.SOOT, thigh = S.COAT, skirt = G.SOOT, long = 1, hem = G.EMBER },
  chaplain = { up = G.BANNER, shirt = G.BANNER, thigh = S.COAT, skirt = G.BANNER, long = 1, hem = S.LINEN, plate = PLATE, size = .84 },
  gown = { up = G.SILK, shirt = PURPLE, thigh = S.COAT, skirt = G.SILK, long = 1, hem = G.SILVER },
}
local HANDS = { rags = { arm = S.LINEN, hand = S.SKIN, wrap = true }, leather = { arm = LEATHER, hand = LEATHER }, iron = { arm = PLATE, hand = S.BOOT, elbow = PLATE }, tower = { arm = BLACK, hand = BLACK, elbow = S.GOLD, trim = S.GOLD },
  drowned = { arm = G.VERD, hand = G.VERD, elbow = G.VERD }, hide = { arm = G.HIDE, hand = G.HIDE }, cinder = { arm = G.SOOT, hand = G.SOOT, elbow = G.SOOT, trim = G.EMBER }, mailed = { arm = MAIL, hand = G.RUST, elbow = PLATE }, silver = { arm = G.SILVER, hand = G.SILVER, elbow = G.SILVER, trim = S.GOLD }, root = { arm = G.ROOTS, hand = G.THORN, elbow = G.THORN }, mitts = { arm = G.HIDE, hand = G.HIDE, elbow = G.COLD, trim = G.COLD }, ink = { arm = G.PAGE, hand = G.INK, trim = G.INK }, pierced = { arm = G.WINE, hand = S.LINEN, elbow = G.RELIC, trim = G.RELIC }, bonehand = { arm = G.BONES, hand = G.BONES, elbow = G.BONES, trim = G.CLAY } }
local FEET = { rags = { shin = S.LINEN, foot = S.COAT, wrap = true }, leather = { shin = LEATHER, foot = LEATHER }, iron = { shin = PLATE, foot = PLATE, knee = PLATE }, tower = { shin = BLACK, foot = BLACK, knee = S.GOLD, trim = S.GOLD },
  eelskin = { shin = G.ROBE, foot = G.ROBE }, nailed = { shin = S.LINEN, foot = S.WOOD, wrap = true }, cinder = { shin = G.SOOT, foot = G.SOOT, knee = G.SOOT, trim = G.EMBER }, march = { shin = G.RUST, foot = S.BOOT, knee = PLATE }, silver = { shin = G.SILVER, foot = G.SILVER, knee = G.SILVER, trim = S.GOLD }, root = { shin = G.ROOTS, foot = G.THORN, knee = G.THORN }, soles = { shin = G.COLD, foot = G.COLD, knee = G.COLD, trim = G.EMBER }, felt = { shin = G.FELT, foot = G.FELT, trim = G.WAX }, pilgrim = { shin = S.LINEN, foot = LEATHER, wrap = true }, clay = { shin = G.CLAY, foot = G.CLAY, knee = G.TOMB, trim = G.CLAY } }
local HELMS = { "hood", "cap", "iron", "knight", "crown", "cowl", "bell", "sack", "cinder", "hat", "veil", "sallet", "miter", "mask", "beak", "wreath", "weld", "soothood", "fold", "reader", "cone", "halo", "digger", "diadem" }
local CLOAKS = { red = S.CAPE, shadow = PURPLE, moss = GREEN, weed = G.WEED, soot = G.SOOT, banner = G.BANNER, silk = G.SILK, moth = G.WING, scorch = G.HIDE, pages = G.PAGE, altar = G.ALTAR, pall = G.REDPALL }
local SHIELDS = { "coffin", "buckler", "kite", "tower", "round", "pot", "pavise", "glass", "hedge", "door", "book", "rose", "headstone" }

-- The layers, from back to front.
local Z = { "cloak_back", "shield_back", "sleeve_far", "glove_far", "weapon_back", "thigh_far", "boot_far", "thigh", "boot", "torso", "cowl", "helm", "weapon", "sleeve", "glove", "shield", "pauldron" }
local ZI = {}; for i, n in ipairs(Z) do ZI[n] = i end
local W0, H0, OX, OY, CLIP = 190, 122, 84, 112, false
local now -- pieces of the frame being drawn: now[item][layer] = canvas
local function on(item, z) -- the canvas of one layer of one piece
  now[item] = now[item] or {}
  local C = now[item][ZI[z]]
  if not C then C = S.canvas(W0, H0, OX, OY); C.clip = CLIP and OY or nil; now[item][ZI[z]] = C end
  return C
end
local function each(set, slot, fn) for name, q in pairs(set) do if wanted(slot .. "_" .. name) then fn(slot .. "_" .. name, q) end end end

local function leg(hx, hy, fx, fy, fa, far)
  local b = far and -.17 or 0
  local ax, ay = fx - sin(rad(fa))*3.4, fy - 3.4 - max(0, sin(rad(fa)))*4.6 -- ankle, raised with the heel
  local kx, ky = S.joint(hx, hy, ax, ay, 12.4, 12.2, -1)
  each(ARMOR, "armor", function(item, q) local C = on(item, far and "thigh_far" or "thigh")
    C:limb(hx, hy, kx, ky, 2.7, 1.9, q.thigh, { bias = b + .04 })
    if q.cuisse then C:limb(hx+(kx-hx)*.25+.4, hy+(ky-hy)*.25, hx+(kx-hx)*.8+.4, hy+(ky-hy)*.8, 2, 1.7, q.cuisse, { bias = b - .04 }) end end)
  local c, s = cos(rad(fa)), sin(rad(fa))
  each(FEET, "boots", function(item, q) local C = on(item, far and "boot_far" or "boot")
    C:limb(kx, ky+.5, ax, ay, 1.9, q.wrap and 1.5 or 1.3, q.shin, { bias = b - (q.wrap and .1 or 0), tex = function(t, u) return q.wrap and ((t*5) % 1 < .3 and -.2 or 0) or (abs(u) < .2 and .12 or (t > .85 and -.15 or 0)) end })
    if q.knee then C:ball(kx+.5, ky, 2.1, 2.1, q.knee, { bias = b + .1 }) elseif not q.wrap then C:limb(kx-1.8, ky+1.4, kx+2, ky+1.4, .9, .9, q.shin, { bias = b + .16 }) end
    C:limb(ax, ay, ax-.2, ay+1.8, 1.5, 1.6, q.foot, { bias = b - .05 })
    C:limb(ax-.4, ay+2.2, ax + c*4.8, ay+2.4 + s*4.4, 1.6, 1, q.foot, { bias = b - .02 })
    if q.trim then C:limb(ax-1.4, ay, ax+1.6, ay, .7, .7, q.trim, { bias = b }) end end)
end

local function sleeve(sx, sy, ex, ey, far, b)
  each(ARMOR, "armor", function(item, q) on(item, far and "sleeve_far" or "sleeve"):limb(sx, sy, ex, ey, 1.9, q.chest and 1.6 or 2, q.up, { bias = b + .05 }) end)
end
local function glove(ex, ey, hx, hy, far, b)
  each(HANDS, "gloves", function(item, q) local C = on(item, far and "glove_far" or "glove")
    C:limb(ex, ey, hx, hy, 1.9, 1.4, q.arm, { bias = b - (q.wrap and .12 or 0), tex = function(t) return q.wrap and ((t*5) % 1 < .3 and -.22 or 0) or (t > .8 and -.12 or (t < .15 and .1 or 0)) end })
    if q.elbow then C:ball(ex, ey, 1.8, 1.8, q.elbow, { bias = b + .06 }) end
    if q.trim then local mx, my = ex+(hx-ex)*.75, ey+(hy-ey)*.75; C:ball(mx, my, 1.7, 1.7, q.trim, { bias = b - .02 }) end
    C:ball(hx, hy, 1.9, 1.8, q.hand, { bias = b + .14 }) end)
end
local function arm(sx, sy, hx, hy, far, bend)
  local b = far and -.17 or 0
  local ex, ey = S.joint(sx, sy, hx, hy, 9.2, 9, bend or 1)
  sleeve(sx, sy, ex, ey, far, b); glove(ex, ey, hx, hy, far, b)
end

local function shields(z, x, y, deg, wide, bias, arc)
  for _, k in ipairs(SHIELDS) do if wanted("shield_" .. k) then local C = on("shield_" .. k, z); shield(C, k, x, y, deg, wide, bias); if arc then S.smear(C, arc[1], arc[2], 33, 12, -52, arc[3]) end end end
end

local function cape(p)
  local sx, sy, w = p.sx, p.sy, p.wave
  local pts = {}
  for i = 0, 6 do
    local v = i / 6
    local sway = sin(w - v*4.2) * (.9 + p.trail*.1) * v * 2.1
    pts[#pts+1] = { sx - 1 - 4.4*v^.6 - p.trail*1.2*v^1.2, sy - 1 + (41 - p.lift*1.15)*v^1.05 - p.lift*.3*v*v + sway, 2.6 + 4.9*v^.75 }
  end
  each(CLOAKS, "cloak", function(item, ramp) on(item, "cloak_back"):loft(pts, ramp, { fold = { 3.4, .8, w*.5 }, tear = item == "cloak_red" and .42 or .2, seed = 2, curve = .6, bias = -.07 }) end)
end

local function hood(x, y, tilt) for _, k in ipairs(HELMS) do if wanted("helm_" .. k) then helm(on("helm_" .. k, "helm"), k, x, y, tilt) end end end

local function torso(p)
  local sx, sy, hx, hy = p.sx, p.sy, p.hx, p.hy
  local k = p.trail * .14
  each(ARMOR, "armor", function(item, q) local C = on(item, "torso")
    -- torn cloth and mail under the belt
    if q.long then
      C:loft({ {hx-.6, hy-2, 3.7}, {hx-.9-k*.6, hy+7, 5.4}, {hx-1.4-k*1.8, hy+16, 6.6}, {hx-2-k*3, min(hy+23.5, -1.6), 7.2} }, q.skirt, { fold = { 3.4, .75, p.wave*.5 }, tear = .22, seed = 6, bias = -.02, curve = .7, tex = q.hem and function(u, v) return (v > .9 and v < .96) and .3 or 0 end or nil })
      C:loft({ {hx+1.4, hy-2, 1.5}, {hx+2-k*.4, hy+8, 1.9}, {hx+1.8-k*1.5, min(hy+18, -5), 2.1} }, q.hem or CLOTH, { fold = { 2, .4, p.wave*.4 }, tear = .3, seed = 8, bias = -.12 })
    else C:loft({ {hx-1.2, hy-2, 3.4}, {hx-2-k*.6, hy+5, 3.9}, {hx-3-k*1.7, hy+13, 3.7} }, q.skirt, { fold = { 2.6, .6, p.wave*.4 }, tear = .5, seed = 5, bias = -.12 }) end
    if q.mail then C:loft({ {hx+1, hy-2, 3.2}, {hx+1.2-k*.3, hy+3, 3.6}, {hx+1.2-k, hy+7, 3.3} }, q.mail, { fold = { 2, .4, 1+p.wave*.4 }, tear = .3, seed = 9, bias = .04, tex = function(u, v) return q.trim and (abs(u) > .7 and .2 or 0) or ((floor(v*9) + floor(u*5)) % 2 == 0 and .07 or -.05) end })
    elseif not q.long then C:loft({ {hx+1, hy-2, 3.1}, {hx+1.2-k*.3, hy+3, 3.4}, {hx+1.2-k, hy+6, 3.1} }, q.chest or CLOTH, { fold = { 2, .4, 1+p.wave*.4 }, tear = .5, seed = 9, bias = -.02 }) end
    local shape = { {sx, sy-1.5, 3.9}, {sx*.72+hx*.28+.7, sy*.72+hy*.28, 5}, {sx*.3+hx*.7+.2, sy*.3+hy*.7, 3.7}, {hx, hy-.5, 3.7} }
    if not q.chest then -- a patched shirt
      C:loft(shape, q.shirt or CLOTH, { bias = .0, fold = { 2.2, .3, 1 }, tex = function(u, v) return (S.fbm(u*3, v*7, 5, 2)-.5)*.3 + (abs(u-.25-.4*v) < .07 and v < .3 and -.25 or 0) end })
      C:limb(hx-3.6, hy-1, hx+3.6, hy-1, 1, 1, S.WOOD, { bias = .04 }); C:limb(hx+2, hy-.6, hx+2.6, hy+4, .7, .6, S.WOOD, { bias = .04 })
    else -- cuirass: deep chest, narrow waist
      C:loft(shape, q.chest, { bias = -.03, tex = function(u, v)
        if q.stud then return ((floor(u*4+9) % 2 == 0 and floor(v*10) % 2 == 0) and .14 or 0) + (abs(v-.62) < .04 and -.2 or 0) end
        return (abs(u-.3) < .1 and v < .6 and .13 or 0) + ((abs(v-.6) < .035 or abs(v-.78) < .035) and -.2 or 0) end })
      if q.trim then C:limb(sx-2.6, sy-.4, sx+4, sy+.6, .8, .8, q.trim, { bias = .02 }); C:limb(sx+3.2, sy+1.4, sx*.4+hx*.6+3.4, sy*.4+hy*.6, .6, .5, q.trim, { bias = -.04 })
      else C:limb(sx-3, sy+1, hx+3, hy-3, .8, .8, S.BOOT, { bias = .12 }) end
      C:limb(hx-3.4, hy-.8, hx+3.6, hy-.8, 1.1, 1.1, q.belt, { bias = q.trim and -.1 or .08 }); C:ball(hx+2.4, hy-.8, 1.2, 1.3, S.GOLD, { bias = -.08 })
    end
    -- a small gravedigger's lantern on the hip
    local lx, ly = hx - 3.8 + sin(p.wave)*1.1 - p.trail*.12, hy + 4
    C:limb(hx-3.2, hy-.4, lx, ly-2, .5, .5, S.IRON); C:limb(lx, ly-1, lx, ly+1.6, 1.3, 1.3, S.IRON)
    C:rows(floor(lx), floor(ly-.4), { "W", "Y" }, { Y = { S.FIRE, .6 }, W = { S.FIRE, 1 } })
  end)
end
local function pauldron(x, y)
  each(ARMOR, "armor", function(item, q) if q.plate then local C = on(item, "pauldron"); local z = q.size
    C:ball(x, y, 3*z, 2.7*z, q.plate, { bias = .04, tex = function(u, v) return (v > .4 and v < .62) and -.18 or 0 end })
    if q.trim then C:limb(x-2.8*z, y+1.6, x+2.8*z, y+1.8, .7, .7, q.trim, { bias = .06 }); C:limb(x-1, y-2.4*z, x+1.4, y-3.8*z, 1, .4, q.plate, { bias = .2 }) end end end)
end

local function smear(C, p)
  local a0, a1, n = p.sm0, p.sm1, 60
  local R = LEN + 3
  C:begin()
  for i = 0, n * 2 do
    local k = i / (n * 2)
    local a = rad(a0 + (a1-a0)*k)
    local band = R * (.06 + .42 * k^1.3)
    for j = 0, math.ceil(band * 2) do
      local r = R - j/2
      local e = j / (band * 2)
      if e + S.hash(floor(r), floor(k*18), 3)*.18*(1-k) < k*1.15 + .1 then C:add(p.gx + cos(a)*r, p.gy + sin(a)*r, 0, 0, 1, 0) end
    end
  end
  C:finish(S.ramp("#8b97a3", "#b9c4c8", "#eef4ee"), { flat = true, glow = p.sm or .9 })
end
local function streak(C, p) -- the trail of a thrust
  local a = rad(p.a); local c, s = cos(a), sin(a)
  C:begin()
  for f = -10, (LEN+5)*2 do
    local d = f/2; local k = (d+5)/(LEN+10); local w = 2.6*p.st*k*(1-max(0, k-.86)/.14)
    for q = -6, 6 do local v = q/2
      if abs(v) <= w and abs(v) > w*.45 - 1 and S.hash(floor(d/3), q, 7) < k*1.3 then C:add(p.gx + c*d - s*v, p.gy + s*d + c*v, 0, 0, 1, 0) end
    end
  end
  C:finish(S.ramp("#8b97a3", "#b9c4c8", "#eef4ee"), { flat = true, glow = p.st > .7 and .95 or .5 })
end

local F = { "hx","hy","sx","sy","dx","dy","dt","ax","ay","aa","bx","by","ba","gx","gy","a","trail","lift" }
local function pose(t) local p = {}; for i, k in ipairs(F) do p[k] = t[i] or 0 end; return p end
--                 hip       shoulder  head+tilt    front foot  back foot   grip+angle     cape
local STAND = pose{ 0,-20,    1,-36,    3,-44,0,     6,0,0,      -7,0,0,     11,-25,32,     0,0 }
-- how each weapon is carried
if BIG then STAND.gx, STAND.gy, STAND.a = 7, -27, -128 elseif LONG then STAND.gx, STAND.gy, STAND.a = 9, -25, -38 elseif STAFF then STAND.gx, STAND.gy, STAND.a = 11, -24, -74 elseif KIND == "dagger" then STAND.gx, STAND.gy, STAND.a = 11, -27, 14 end
local function carry(p, k) -- the same grip while moving
  if BIG then p.gx, p.gy, p.a = p.sx + 5 + (p.gx-12)*.2, p.sy + 9, -126 + (p.a-14)*.3
  elseif STAFF then p.gx, p.a = p.gx - 2, -48 + (p.a-14)*.5
  elseif LONG then p.gx, p.a = p.gx - 4, -10 + (p.a-14)*.4 end
  return p
end
local function mix(a, b, k) local p = {}; for _, f in ipairs(F) do p[f] = a[f] + (b[f]-a[f])*k end; return p end
local function ease(k) return k*k*(3-2*k) end
local function keys(list, t) -- list of {time, pose, easing}
  for i = 1, #list-1 do
    local a, b = list[i], list[i+1]
    if t <= b[1] then
      local k = (t-a[1]) / (b[1]-a[1])
      if b[3] == "in" then k = k*k elseif b[3] == "out" then k = 1-(1-k)*(1-k) else k = ease(k) end
      return mix(a[2], b[2], k)
    end
  end
  return mix(list[#list][2], list[#list][2], 0)
end

-- Poses were drawn on a short body. This moves each height to where it sits on a tall one.
local function tall(y)
  if y >= -20 then return y*1.35 elseif y >= -36 then return -27 + (y+20)*1.06 end
  return -44 + (y+36)*.82
end
local function figure(p)
  p.wave = p.wave or 0
  p.hy, p.sy, p.dy = tall(p.hy), tall(p.sy), tall(p.dy) + .3
  p.gy, p.ay, p.by = tall(p.gy), p.ay*1.3, p.by*1.3
  p.gx, p.ax, p.bx, p.dx = p.gx*1.06, p.ax*1.06, p.bx*1.1, p.dx - .8
  if p.stow then p.stow = { p.stow[1], tall(p.stow[2]), p.stow[3] } end
  if p.free then p.free = { p.free[1], tall(p.free[2]) } end
  if p.guard then p.guard = { p.guard[1], tall(p.guard[2]), p.guard[3], p.guard[4] } end
  local a = rad(p.a)
  cape(p)
  if not p.guard and not p.noback then -- the shield hangs on his back
    local k = .42; local dx, dy = p.hx - p.sx, p.hy - p.sy; local l = math.sqrt(dx*dx + dy*dy)
    shields("shield_back", p.sx + dx*k - dy/l*5.6, p.sy + dy*k + dx/l*5.6, math.deg(math.atan(dy, dx)) - 90 + 6, .55, -.04)
  end
  local h2 = p.guard and { p.guard[1]-1.5, p.guard[2]+1 } or p.free and { p.free[1], p.free[2] } or { p.gx - cos(a)*8, p.gy - sin(a)*8 }
  arm(p.sx-1.4, p.sy+1, h2[1], h2[2], true)
  if p.stow then weapon(on("weapon", "weapon_back"), p.stow[1], p.stow[2], p.stow[3]) end
  leg(p.hx-1, p.hy, p.bx, p.by, p.ba, true)
  leg(p.hx+.9, p.hy, p.ax, p.ay, p.aa, false)
  torso(p)
  each(CLOAKS, "cloak", function(item, ramp) -- cowl of the cloak around the neck
    on(item, "cowl"):loft({ {p.sx-.8, p.sy-3.6, 2.6}, {p.sx-1, p.sy-.8, 4.8}, {p.sx-1.8, p.sy+3.4, 5.2} }, ramp, { fold = { 2.2, .5, p.wave*.3 }, tear = .34, seed = 1, bias = .04 }) end)
  hood(p.dx, p.dy, p.dt)
  local C = on("weapon", "weapon")
  if p.sm0 then smear(C, p) end
  if p.st then streak(C, p) end
  if not p.stow then weapon(C, p.gx, p.gy, p.a) end
  if p.flask then
    C:limb(p.gx+2, p.gy-5, p.gx+2.6, p.gy-7.5, 1, 1, S.LINEN)
    C:ball(p.gx+1.6, p.gy-2, 3, 3.2, S.BLOOD, { bias = .15 })
  end
  arm(p.sx+1, p.sy+1.6, p.gx, p.gy, false)
  if p.guard then shields("shield", p.guard[1], p.guard[2], p.guard[3], p.guard[4] or .8, .04, p.arc and { p.sx+3, p.sy+8, p.arc }) end
  pauldron(p.sx+.9, p.sy+1)
end

local function ball(k) -- the middle of a roll, turned around its center
  local r = k * 2 * pi
  local cx, cy = 0, -13
  local function P(x, y) return cx + x*cos(r) - y*sin(r), cy + x*sin(r) + y*cos(r) end
  CLIP = true
  local function L(C, x0,y0,x1,y1,a,b,ramp,o) local p,q = P(x0,y0); local s,t = P(x1,y1); C:limb(p,q,s,t,a,b,ramp,o) end
  local wx, wy = P(-3, 2); weapon(on("weapon", "weapon_back"), wx, wy, math.deg(r) - 62)
  local pts = {}
  for i = 0, 5 do local a = -2.6 - i*.52; local x, y = P(cos(a)*(9.5+i*1.1), sin(a)*(9.5+i*1.1)); pts[#pts+1] = { x, y, 3.4 + i*.4 } end
  local bx, by = P(-3, -1); local mx, my = P(-4, -5)
  each(CLOAKS, "cloak", function(item, ramp)
    on(item, "cloak_back"):loft(pts, ramp, { fold = { 2.5, .6, k*6 }, tear = .3, seed = 3 })
    on(item, "cowl"):ball(mx, my, 6.4, 3.8, ramp, { rot = r - .4, tex = function(u) return .12*sin(u*9) end }) end)
  each(ARMOR, "armor", function(item, q)
    L(on(item, "thigh"), -5, 3, 4, 7, 2.8, 2, q.thigh); L(on(item, "sleeve"), -1, -4, 4, 2, 1.8, 1.5, q.up)
    on(item, "torso"):ball(bx, by, 6.4, 5.4, q.chest or CLOTH, { rot = r + .5, tex = function(u) return (abs(u) < .08 or abs(u-.45) < .08) and -.2 or 0 end })
    if q.trim then L(on(item, "torso"), -7, 1, 2, 2, .8, .8, q.trim) end end)
  each(FEET, "boots", function(item, q) L(on(item, "boot"), 4, 7, 8, -1, 1.9, 1.4, q.shin); L(on(item, "boot"), 8, -1, 11, 2, 1.6, 1.1, q.foot) end)
  each(HANDS, "gloves", function(item, q) L(on(item, "glove"), 4, 2, 8, 4, 1.8, 1.3, q.arm) end)
  local hx, hy = P(4, -6); hood(hx, hy, math.deg(r) + 40)
end

local function run(k)
  local ph = k * 2 * pi
  local function foot(o)
    local q = (k + o) % 1
    if q < .5 then local v = q / .5; return 13 - 27*v, 0, v < .15 and -16*(1-v/.15) or (v > .75 and 34*(v-.75)/.25 or 0) end
    local v = (q-.5) / .5
    return -14 + 27*ease(v), -10.5*sin(pi*v^.8), 58*(1-v)^1.3 - 16*v*v
  end
  local ax, ay, aa = foot(0); local bx, by, ba = foot(.5)
  local bob = cos(ph*2 + .5) * 1.5
  local p = pose{ 0, -19.5+bob, 5, -34.6+bob*1.1, 9, -42+bob*1.2, 6, ax,ay,aa, bx,by,ba, 12+sin(ph)*2.4, -23+bob-cos(ph*2)*.8, 14+sin(ph)*7, 11+sin(ph*2)*1.4, 15+sin(ph*2+1)*2 }
  p.wave = ph * 1
  return p
end
local function sprint(k)
  local p = run(k); local ph = k * 2 * pi
  p.hy = p.hy - .4; p.hx = p.hx + 1; p.sx = p.sx + 5; p.sy = p.sy + 2; p.dx = p.dx + 8; p.dy = p.dy + 3.4; p.dt = 13
  p.ax, p.bx = p.ax*1.18, p.bx*1.18; p.ay, p.by = p.ay*1.25, p.by*1.25
  p.gx, p.gy, p.a = -5 + sin(ph)*3, -25 + cos(ph*2), 158 + sin(ph)*6 -- the weapon trails behind
  if BIG then p.gx, p.gy, p.a = p.sx + 5, p.sy + 9, -138 elseif LONG or STAFF then p.gx, p.gy, p.a = 8 + sin(ph)*3, -24, -4 end
  p.free = not BIG and not LONG and not STAFF and { 12 - sin(ph)*6, -28 + cos(ph*2) } or nil
  p.trail, p.lift = 17, 20 + sin(ph*2)*2
  return p
end

-- Swings. Angles go clockwise on screen: -90 is up, 0 is forward, 90 is down.
local W1, W2 = pose{ -3,-19, -4,-34, -1,-42,-6, 8,0,0, -8,0,0, -3,-41,-128, 0,0 }, pose{ -4,-18.4, -6,-33, -3,-41,-8, 8,0,0, -9,0,0, -7,-41,-158, 1,0 }
local S1, S2 = pose{ 3,-17.5, 6,-32, 9,-39.5,8, 14,0,0, -9,0,20, 17,-36,-52, 9,9 }, pose{ 5,-16.4, 10,-29, 14,-36,14, 16,0,0, -10,0,30, 21,-22,34, 12,8 }
local E1 = pose{ 5,-16.2, 10,-28, 14,-35,16, 16,0,0, -10,0,32, 17,-15,62, 5,2 }
local U1, U2 = pose{ 3,-16.5, 4,-31, 7,-38.5,8, 15,0,0, -9,0,16, 4,-17,112, 1,0 }, pose{ 2,-16, 2,-30.5, 5,-38,8, 15,0,0, -9,0,14, -1,-18,136, 0,0 }
local S3, S4 = pose{ 6,-18, 9,-34, 12,-42,-2, 16,0,0, -8,0,26, 21,-24,22, 9,4 }, pose{ 7,-19.5, 9,-36, 11,-44.5,-10, 16,0,0, -7,0,34, 20,-39,-46, 12,10 }
local E2 = pose{ 6,-19.6, 7,-36, 9,-44.4,-10, 16,0,0, -7,0,32, 13,-45,-84, 5,3 }
local H1, H2 = pose{ 0,-21, -3,-37, 0,-45,-10, 8,0,0, -9,0,24, -2,-50,-118, 0,2 }, pose{ -2,-20, -7,-35, -4,-43.5,-14, 8,-2,-14, -9,0,8, -7,-49,-172, -1,3 }
local S5, S6 = pose{ 6,-18, 10,-32, 14,-39,10, 18,0,0, -9,0,34, 21,-37,-46, 13,16 }, pose{ 9,-13.5, 16,-24, 21,-30,22, 20,0,0, -10,0,46, 26,-14,38, 15,10 }
local E3 = pose{ 9,-13, 16,-23, 21,-28.6,26, 20,0,0, -10,0,48, 26,-12,43, 3,-2 }

local function swing(kind, i)
  local p
  if kind == 1 then p = keys({ {0,STAND}, {2.2,W1,"out"}, {4,W2,"out"}, {5,S1,"in"}, {6,S2}, {8,E1,"out"}, {11,mix(E1,STAND,.75)} }, i)
    if i == 5 then p.sm0, p.sm1 = -165, -48 elseif i == 6 then p.sm0, p.sm1 = -80, 36 elseif i == 7 then p.sm0, p.sm1, p.sm = 5, 52, .5 end
  elseif kind == 2 then p = keys({ {0,E1}, {2.2,U1,"out"}, {4,U2,"out"}, {5,S3,"in"}, {6,S4}, {8,E2,"out"}, {11,mix(E2,STAND,.8)} }, i)
    if i == 5 then p.sm0, p.sm1 = 128, 20 elseif i == 6 then p.sm0, p.sm1 = 55, -50 elseif i == 7 then p.sm0, p.sm1, p.sm = -20, -72, .5 end
  else p = keys({ {0,mix(E2,STAND,.3)}, {2.2,H1,"out"}, {4,H2,"out"}, {5,S5,"in"}, {6,S6}, {8,E3,"out"}, {11,mix(E3,STAND,.7)} }, i)
    if i == 5 then p.sm0, p.sm1 = -178, -42 elseif i == 6 then p.sm0, p.sm1 = -85, 40 elseif i == 7 then p.sm0, p.sm1, p.sm = 0, 46, .5 end
  end
  p.wave = 1 + i * .75
  return p
end

-- Thrusts
local T1, T2 = pose{ -5,-18, -8,-33, -5,-41,-4, 9,0,0, -9,0,0, -9,-29,-3, 0,0 }, pose{ 9,-16, 14,-30.5, 19,-37.5,9, 19,0,0, -11,0,38, 31,-29.5,0, 13,9 }
local Q1, Q2 = pose{ -3,-18.6, -6,-34, -3,-42,-6, 8,0,0, -9,0,0, -8,-37,16, 0,0 }, pose{ 7,-16.6, 11,-31.5, 15,-39,9, 17,0,0, -10,0,30, 27,-26,8, 11,7 }
local TT, TE = pose{ -7,-16.4, -12,-30, -8,-38,-8, 11,0,0, -11,0,0, -15,-27,-3, -1,0 }, pose{ 13,-13.5, 20,-26, 26,-32.5,14, 24,0,0, -15,0,56, 37,-26,0, 17,12 }
local function thrust(i, a, b, deep)
  local p = keys({ {0,STAND}, {2.4,a,"out"}, {4,mix(a,b,-.06)}, {5,mix(a,b,.72),"in"}, {6,b,"out"}, {8,mix(b,STAND,.06)}, {11,mix(b,STAND,.8)} }, i)
  if STAFF and not deep then elseif i == 5 then p.st = 1 elseif i == 6 then p.st = .8 elseif i == 7 then p.st = .4 end
  p.wave = 1 + i*.7; return p
end
-- Heavy attacks. Frame 4 is held while charging.
local C1, C2 = pose{ -3,-19, -8,-34, -5,-42,-14, 9,0,0, -10,0,6, -8,-47,-168, 0,2 }, pose{ -5,-17.4, -11,-31.5, -8,-39.5,-18, 10,0,0, -11,0,10, -13,-44,-192, -2,2 }
local HX = pose{ 11,-12, 19,-22, 25,-27.5,26, 23,0,0, -12,0,52, 29,-12,42, 16,12 }
local HE = pose{ 11,-11.4, 19,-20.6, 25,-25.6,30, 23,0,0, -12,0,54, 29,-9,46, 3,-2 }
-- A staff: the light spell is thrown with a flick of the head, the heavy one is held high and let go.
local M1, M2 = pose{ -3,-19.4, -5,-35, -2,-43,-6, 8,0,0, -9,0,0, 3,-30,-104, 0,0 }, pose{ 5,-17.6, 8,-33, 12,-40.6,6, 15,0,0, -10,0,24, 21,-29,-24, 9,7 }
local N1, N2 = pose{ -3,-20.4, -5,-37, -4,-45,-18, 9,0,0, -10,0,10, 5,-46,-92, -3,8 }, pose{ 8,-15.4, 13,-29.6, 18,-37,12, 20,0,0, -12,0,44, 25,-27,-12, 16,13 }
local function spell(i, a, b)
  local p = keys({ {0,STAND}, {2.4,a,"out"}, {4,a}, {5,mix(a,b,.75),"in"}, {6,b,"out"}, {8,mix(b,STAND,.1)}, {11,mix(b,STAND,.8)} }, i)
  if b == N2 and i > 0 and i < 8 then p.free = i < 5 and { 12, -44 } or nil end
  p.wave = 1 + i*.9; return p
end
local function heavy(i)
  if STAFF then return spell(i, N1, N2) end
  if POINTED then local p = thrust(i, TT, TE); if i == 5 then p.st = 1.6 elseif i == 6 then p.st = 1.4 end; return p end
  local p = keys({ {0,STAND}, {2,C1,"out"}, {4,C2,"out"}, {5,S5,"in"}, {6,HX}, {8,HE,"out"}, {11,mix(HE,STAND,.6)} }, i)
  if i == 5 then p.sm0, p.sm1 = -200, -44 elseif i == 6 then p.sm0, p.sm1 = -90, 44 elseif i == 7 then p.sm0, p.sm1, p.sm = -10, 48, .5 end
  p.wave = 1 + i*.7; return p
end
-- Running attack: a rising cut from behind, or a dashing thrust
local R1, R2 = pose{ 2,-18, 7,-32, 12,-40,8, 13,-3,-10, -13,-3,44, -7,-22,152, 14,14 }, pose{ 9,-15.6, 14,-30, 18,-38,6, 22,0,0, -14,0,46, 25,-29,-8, 15,12 }
local RE = pose{ 9,-16.4, 11,-32, 14,-40.4,-4, 22,0,0, -12,0,36, 20,-42,-62, 7,4 }
local function rushing(i)
  if POINTED then local p = thrust(i, mix(T1, R1, .4), TE); if i < 5 then p.bx, p.by, p.ba = -12, -3*(4-i)*.5, 40; p.a = -3 end; return p end
  local p = keys({ {0,sprint(0)}, {2,R1,"out"}, {4,mix(R1,R2,-.08)}, {5,mix(R1,R2,.6),"in"}, {6,R2}, {8,RE,"out"}, {11,mix(RE,STAND,.75)} }, i)
  if i == 5 then p.sm0, p.sm1 = 160, 58 elseif i == 6 then p.sm0, p.sm1 = 100, -10 elseif i == 7 then p.sm0, p.sm1, p.sm = 30, -50, .5 end
  p.free = nil; p.wave = 1 + i*.7; return p
end
-- Jump attack: 0-3 raise it in the air, 4-5 come down, 6-7 land, 8-11 stand up
local J1, J2 = pose{ 0,-22, -3,-38, 0,-46,-10, 8,-9,8, -7,-6,44, -4,-51,-150, 2,8 }, pose{ 3,-22, 7,-36, 12,-43,14, 10,-7,0, -10,-9,50, 21,-31,38, 4,26 }
local function plunge(i)
  if i < 4 then local p = keys({ {0,APEX0}, {3,J1,"out"} }, i); p.wave = i; return p end
  if i < 6 then local p = mix(J2, J2, 0); p.wave = i*2; if i == 4 then p.sm0, p.sm1 = -150, 36 else p.sm0, p.sm1, p.sm = -60, 40, .5 end; return p end
  local p = keys({ {6,HX}, {7,HE}, {8,HE}, {11,mix(HE,STAND,.7)} }, i); if i == 6 then p.sm0, p.sm1, p.sm = -40, 46, .6 end; p.lift = i == 6 and 20 or p.lift; p.wave = i; return p
end
-- Shield
local GUARD = pose{ -1,-17.6, 0,-32.6, 3,-40.4,5, 9,0,0, -8,0,0, -3,-23,-24, 2,0 }
if BIG then GUARD.a, GUARD.gy = -150, -26 elseif LONG then GUARD.a, GUARD.gx, GUARD.gy = -4, 1, -27 end
local function guard(k) local p = mix(STAND, GUARD, k); p.guard = { -4 + 17*k, -30 + 1*k, 8*k - 4, .5 + .32*k }; return p end
local function legs(p, k) -- small careful steps
  local ph = k*2*pi
  local function foot(o) local q = (k+o)%1; if q < .6 then return 9 - 15*q/.6, 0 end; local v = (q-.6)/.4; return -6 + 15*ease(v), -3.4*sin(pi*v) end
  p.ax, p.ay = foot(0); p.bx, p.by = foot(.5); p.bx = p.bx - 2; local b = sin(ph*2)*.6; p.hy = p.hy + b; p.sy = p.sy + b; p.dy = p.dy + b; return p
end
local function poke(i)
  local p = thrust(i, GUARD, mix(GUARD, T2, .55)); p.gx = i > 3 and i < 9 and 17 or p.gx; p.gy = -31; p.a = -2; p.guard = { 13, -28, 4, .82 }; return p
end
local K1, K2 = pose{ -2,-20.4, -5,-35.6, -3,-44,-8, 7,-15,-10, -4,0,0, -9,-25,38, 0,0 }, pose{ 2,-19.4, -5,-33, -4,-41,-14, 26,-17,-62, -5,0,4, -11,-24,30, 6,4 }
local function kick(i)
  local p = keys({ {0,GUARD}, {2,K1,"out"}, {3,K2,"in"}, {4,K2}, {7,mix(K1,STAND,.7)} }, i); p.guard = { i < 3 and 8 or 3, -32, -14, .7 }; p.wave = i; return p
end
-- Backstab and riposte: in, twist, out
local X1 = pose{ 12,-14.4, 18,-27.6, 24,-34.6,14, 22,0,0, -12,0,48, 33,-25,2, 14,10 }
local function crit(i)
  local X2, X3 = mix(X1, X1, 0), pose{ -2,-19, -5,-34, -2,-42,-8, 13,0,0, -9,0,0, -4,-28,24, 0,2 }
  X2.a, X2.gy, X2.sy, X2.dy = -5, -28, -28.6, -35.6
  local p = keys({ {0,STAND}, {2.5,TT,"out"}, {4,X1,"in"}, {5,X1}, {6,X2}, {8,X2}, {9.4,X3,"out"}, {11,mix(X3,STAND,.8)} }, i)
  if i == 4 then p.st = 1.6 elseif i == 5 then p.st = .7 elseif i == 9 then p.sm0, p.sm1, p.sm = -14, 24, .6 end
  p.wave = i*.8; return p
end
local BROKE = pose{ -4,-15.6, -8,-29.6, -6,-37,18, 9,0,0, -10,0,16, 4,-15,70, 0,0 }

local HURT = pose{ -2,-19, -7,-33, -8,-41,-22, 8,0,0, -8,0,10, 5,-24,66, -7,4 }
local D1, D2 = pose{ -3,-11, 0,-26, 3,-33,18, 7,0,0, -14,0,50, 10,-14,52, -2,0 }, pose{ -4,-9, 6,-19, 11,-23,40, 8,0,0, -18,0,66, 18,-6,18, 0,4 }
local D3 = pose{ -9,-5, 6,-7, 14,-7,78, -26,-1,70, -29,0,76, 21,-3,3, 2,24 }
local JUMP, APEX = nil, nil
JUMP, APEX = pose{ 0,-21, 3,-38, 6,-46,-4, 7,-10,12, -7,-2,52, 13,-31,8, 3,-6 }, pose{ 0,-20, 2,-36.5, 5,-44,0, 8,-9,4, -7,-7,40, 13,-32,-4, 6,8 }
APEX0 = APEX
local FALL, LAND = pose{ 0,-20, 1,-36, 4,-43.5,8, 7,-3,-8, -8,-8,34, 14,-35,-22, 7,24 }, pose{ 1,-13.5, 4,-27, 8,-33.5,14, 9,0,0, -9,0,26, 14,-16,28, 3,12 }

-- On a ladder, seen from behind. A hand and the other foot hold on (they go down as fast as he goes up), the others reach for the next rung.
local function back(i)
  CLIP = true
  local blow = i >= 236 and i - 236 or nil
  local k = blow and .25 or (i - 220)/8
  local function hold(o) local q = (k + o) % 1; if q < .5 then return -8 + 32*q, 0 end; local v = (q-.5)*2; return 8 - 16*ease(v), sin(v*pi) end -- height, and how far it is off the rung
  local h1, o1 = hold(0); local h2, o2 = hold(.5) -- his left hand, his right hand
  local sway = sin(k*2*pi)*.9; local w = k*2*pi
  local hx, hy, sx, sy = -sway*.8, -27, sway*.5, -43.4
  local function limbs(side, foot, off)
    local x0, y0, fx, fy = hx + side*2.3, hy + 1, side*4.2, -9 + foot*.92 - off*1.5
    local kx, ky = x0 + side*(1 + max(0, 21 - (fy-y0))*.3), y0 + (fy-y0)*.5 - 1.4
    each(ARMOR, "armor", function(item, q) local C = on(item, "thigh"); C:limb(x0, y0, kx, ky, 3, 2.2, q.thigh, { bias = .02 }); if q.cuisse then C:limb(x0+(kx-x0)*.3, y0+(ky-y0)*.3, x0+(kx-x0)*.85, y0+(ky-y0)*.85, 2.2, 1.9, q.cuisse, { bias = -.06 }) end end)
    each(FEET, "boots", function(item, q) local C = on(item, "boot")
      C:limb(kx, ky+.5, fx, fy-2.6, 2.2, 1.6, q.shin, { bias = -.04 - (q.wrap and .08 or 0), tex = function(t, u) return q.wrap and ((t*5) % 1 < .3 and -.2 or 0) or (abs(u) < .14 and -.14 or 0) end })
      if q.trim then C:limb(fx-1.8, fy-3, fx+1.8, fy-3, .7, .7, q.trim) end
      C:ball(fx, fy-1.6, 2.1, 2.2, q.foot, { bias = .02 }); C:limb(fx-1.6, fy, fx+1.6, fy, .8, .8, q.foot, { bias = -.2 }) end)
  end
  limbs(-1, h2, o2); limbs(1, h1, o1)
  local function reach(side, x1, y1, near)
    local x0, y0 = sx + side*5, sy + 1.2; local dx, dy = x1-x0, y1-y0; local d = max(.1, math.sqrt(dx*dx + dy*dy))
    local out = math.sqrt(max(0, 9.1^2 - (d/2)^2)) * .62; local nx, ny = -dy/d, dx/d; if nx*side < 0 then nx, ny = -nx, -ny end
    local ex, ey = (x0+x1)/2 + nx*out, (y0+y1)/2 + ny*out
    sleeve(x0, y0, ex, ey, not near, .02); glove(ex, ey, x1, y1, not near, .02)
  end
  reach(-1, -6.6 - o1, blow and -56 or -53 + h1)
  local gx, gy, a
  if blow then gx, gy, a = ({ 6, 17, 20, 12 })[blow+1], ({ -55, -49, -35, -32 })[blow+1], ({ -118, -40, 42, 70 })[blow+1]; reach(1, gx, gy, true) else reach(1, 6.6 + o2, -53 + h2) end
  each(ARMOR, "armor", function(item, q) local C = on(item, "torso")
    if q.long then C:loft({ {hx, hy-2, 4.6}, {hx-sway*.4, hy+7, 6}, {hx-sway, hy+15, 6.8}, {hx-sway*1.6, hy+21.5, 7.4} }, q.skirt, { fold = { 4, .7, w*.3 }, tear = .22, seed = 6, bias = -.02, curve = .7, tex = q.hem and function(u, v) return (v > .9 and v < .96) and .3 or 0 end or nil })
    else C:loft({ {hx, hy-2, 4.4}, {hx-sway*.4, hy+5, 5.3}, {hx-sway, hy+12, 5.2} }, q.skirt, { fold = { 3.4, .6, w*.3 }, tear = .5, seed = 5, bias = -.1 }) end
    if q.mail then C:loft({ {hx, hy-2, 4.4}, {hx, hy+3, 5}, {hx-sway*.4, hy+6, 4.8} }, q.mail, { fold = { 3, .4, 1 }, tear = .3, seed = 9, bias = .04, tex = function(u, v) return q.trim and (abs(u) > .8 and .2 or 0) or ((floor(v*9) + floor(u*6+20)) % 2 == 0 and .07 or -.05) end }) end
    local shape = { {sx, sy-1.8, 4.6}, {sx, sy+1.6, 6.3}, {sx*.7+hx*.3, sy*.6+hy*.4, 5.8}, {sx*.3+hx*.7, sy*.25+hy*.75, 4.5}, {hx, hy-.5, 4.6} }
    C:loft(shape, q.chest or q.shirt or CLOTH, { bias = -.02, fold = not q.chest and { 3, .3, 1 } or nil, tex = function(u, v)
      if not q.chest then return (S.fbm(u*3+7, v*7, 5, 2)-.5)*.3 - (abs(u) < .06 and .1 or 0) end
      if q.stud then return ((floor(u*5+20) % 2 == 0 and floor(v*10) % 2 == 0) and .14 or 0) - (abs(v-.62) < .04 and .2 or 0) end
      return (abs(u) < .07 and -.24 or 0) + ((abs(u) > .14 and abs(u) < .3 and v < .55) and .13 or 0) - ((abs(v-.6) < .035 or abs(v-.78) < .035) and .2 or 0) end })
    if q.chest and not q.trim then C:limb(sx-4.4, sy+.4, hx+4, hy-3, .8, .8, S.BOOT, { bias = .12 }) elseif q.trim then C:limb(sx-4.4, sy-1, sx+4.4, sy-1, .8, .8, q.trim, { bias = .02 }) end
    C:limb(hx-4.4, hy-.8, hx+4.4, hy-.8, 1.1, 1.1, q.belt or S.WOOD, { bias = q.trim and -.1 or .06 })
    local lx, ly = hx - 5.4 + sin(w)*.8, hy + 4; C:limb(hx-4.4, hy-.4, lx, ly-2, .5, .5, S.IRON); C:limb(lx, ly-1, lx, ly+1.6, 1.3, 1.3, S.IRON); C:rows(floor(lx), floor(ly-.4), { "W", "Y" }, { Y = { S.FIRE, .6 }, W = { S.FIRE, 1 } })
    if q.plate then for _, d in ipairs({ -1, 1 }) do local P, z, x, y = on(item, "pauldron"), q.size, sx + d*5.6, sy + .9
      P:ball(x, y, 2.6*z, 2.5*z, q.plate, { bias = .04, tex = function(u, v) return (v > .4 and v < .62) and -.18 or 0 end }); if q.trim then P:limb(x-2.4*z, y+1.6, x+2.4*z, y+1.6, .7, .7, q.trim, { bias = .06 }) end end end
  end)
  each(CLOAKS, "cloak", function(item, ramp)
    local pts = {}; for j = 0, 6 do local v = j/6; pts[#pts+1] = { sx*(1-v) - sway*2.2*v^1.4 + sin(w - v*4)*1.1*v, sy - 1 + 37*v, 5 + 4.2*v^.7 } end
    on(item, "cloak_back"):loft(pts, ramp, { fold = { 4.4, .8, w*.25 }, tear = item == "cloak_red" and .42 or .2, seed = 2, curve = .6, bias = -.03 })
    on(item, "cowl"):loft({ {sx, sy-3.4, 3.4}, {sx, sy-.8, 6}, {sx, sy+3.8, 7} }, ramp, { fold = { 3, .5, 1 }, tear = .3, seed = 1, bias = .06 }) end)
  for _, n in ipairs(HELMS) do if wanted("helm_" .. n) then G.nape(on("helm_" .. n, "helm"), n, sx + sway*.3, -50.6 + abs(sway)*.3) end end
  for _, n in ipairs(SHIELDS) do if wanted("shield_" .. n) then shield(on("shield_" .. n, "shield_back"), n, sx*.6, -33.6, -4 + sway*1.5, .92, -.05) end end
  for n, len in pairs(LENGTHS) do if wanted("weapon_" .. n) then
    if blow then local p = { gx = gx, gy = gy, a = a }; LEN = len; if blow == 1 then p.sm0, p.sm1 = -140, -34 elseif blow == 2 then p.sm0, p.sm1 = -60, 44 end
      local C = on("weapon_" .. n, "weapon"); if p.sm0 then smear(C, p) end; G.weapon(C, n, gx, gy, a)
    else local up = STAVES[n] or ({ spear = 1, spit = 1, quill = 1, stake = 1, lance = 1, splitter = 1, furnace = 1, headsman = 1, halberd = 1, hammer = 1, scythe = 1, maul = 1, tome = 1, cross = 1 })[n] -- the head over his shoulder, or the hilt
      local x, y, d = 8, -47, 116; if up then x, y, d = -4, -25, -60 elseif len > 45 then x, y, d = 9, -50, 114 elseif len < 28 then x, y, d = 5, -36, 118 end
      G.weapon(on("weapon_" .. n, "weapon_back"), n, x + sx, y, d + sway*1.5) end end end
end
-- Under water: the arms reach out, then pull him forward. The coat floats behind him.
local function swimming(k)
  local r = k < .4 and ease(k/.4) or 1 - ease((k-.4)/.6) -- 0: stretched, 1: arms at the hips
  local kick = sin(k*2*pi)
  local p = pose{ -5,-15+kick*.5, 8,-23, 15,-28,34, -23,-9-5*kick,64, -22,-12+5*kick,70, 25-20*r,-27+15*sin(pi*r)+6*r,0, 16,20+kick*4 }
  p.free = { 27-20*r, -29+14*sin(pi*r)+6*r }; p.stow = { -2, -25, BIG and 152 or 160 }; p.wave = k*2*pi; return p
end

local function draw(i)
  local p
  CLIP = true
  if i < 8 then
    local b = sin(i/8*2*pi)
    p = mix(STAND, STAND, 0); p.sy = p.sy + b*.8; p.dy = p.dy + b*1.0; p.gy = p.gy + b*.9; p.hy = p.hy + b*.25; p.a = p.a + b*1.5; p.wave = i/8*2*pi; p.trail = 6 + b*1.4; p.lift = 3 + b
  elseif i < 20 then p = carry(run((i-8)/12))
  elseif i < 23 then p = mix(JUMP, APEX, (i-20)/2); p.wave = i
  elseif i < 26 then p = mix(APEX, FALL, (i-22)/3); p.wave = i*1.6
  elseif i < 29 then p = mix(LAND, STAND, ease((i-26)/3)); p.wave = i
  elseif i < 39 then
    local k = i - 29
    if k == 0 then p = mix(LAND, pose{ 6,-14, 15,-23, 20,-27,34, 6,0,20, -14,0,52, 18,-13,30, 12,12 }, .8)
    elseif k == 9 then p = mix(LAND, STAND, .35); p.trail = 9 else ball((k-.4)/8) return end
    p.wave = k
  elseif i < 75 then p = swing((i-39)//12 + 1, (i-39)%12)
  elseif i < 78 then p = mix(HURT, STAND, (i-75)*.28); p.wave = i
  elseif i < 88 then p = keys({ {0,HURT}, {3,D1,"out"}, {5.5,D2}, {8,D3,"in"}, {9,D3} }, i-78); p.wave = i*.8
    
  elseif i >= 96 then
    i = i - 96
    if i < 12 then p = sprint(i/12)
    elseif i < 24 then p = thrust(i-12, T1, T2)
    elseif i < 36 then p = STAFF and spell(i-24, M1, M2) or thrust(i-24, Q1, Q2)
    elseif i < 48 then p = heavy(i-36)
    elseif i < 60 then p = rushing(i-48)
    elseif i < 72 then p = plunge(i-60)
    elseif i < 84 then p = poke(i-72)
    elseif i < 92 then p = kick(i-84)
    elseif i < 104 then p = crit(i-92)
    elseif i < 106 then p = guard((i-103)*.5); p.wave = i -- raise
    elseif i < 114 then p = legs(guard(1), (i-106)/8); p.wave = (i-106)/8*2*pi -- walk
    elseif i < 116 then p = guard(1); local k = i == 114 and 1 or .5 -- a blow lands on it
      p.sx = p.sx - 3*k; p.dx = p.dx - 4*k; p.hx = p.hx - 2*k; p.dt = -6*k; p.guard[1] = p.guard[1] - 6*k; p.guard[3] = -12*k; p.trail = -2; p.wave = i
    elseif i < 121 then local k = min(1, (i-115)/2.4); p = mix(GUARD, T1, .3); p.sx = p.sx + 4; p.dx = p.dx + 4 -- parry: the shield swings the blow away
      p.guard = { 15 + 6*sin(k*pi*.5), -30 - 14*k, -10 - 58*k, .8 }; p.arc = ({ .95, .95, .5 })[i-115]; p.wave = i*.8
    elseif i < 124 then p = mix(BROKE, STAND, (i-121)*.12); p.guard = { -9 + (i-121), -16 + (i-121)*-1.5, 62, .7 }; p.dx = p.dx + sin(i*2); p.wave = i -- guard broken
    elseif i < 132 then return -- the ladder: weapon=back
    elseif i < 140 then p = swimming((i-132)/8)
    elseif i < 144 then return
    else p = mix(STAND, GUARD, .4); p.wave = i end
  else
    local k = (i-88)/7
    local up = sin(pi*min(1, max(0, k*1.25-.05)))
    p = mix(STAND, STAND, 0); p.gx = 9 + up*1; p.gy = -26 - 15*up; p.dt = -16*up; p.dx = p.dx - up*1.5; p.stow = { -7, -24, 112 }; p.free = { -7, -23 }; p.flask = true; p.wave = i
  end
  figure(p)
end

-- Draw every frame, cut each layer to its pixels, and pack the layers of a piece into one picture.
local COUNT = 240
local SHADOW = { {1,0,.13}, {0,1,.2}, {1,1,.13}, {-1,0,.1}, {0,-1,.06}, {0,2,.1} } -- falls on whatever lies under the edge
local pieces, order = {}, {}
for i = 0, COUNT-1 do
  now = {}
  if KIND ~= "back" then draw(i) elseif i >= 220 and i < 228 or i >= 236 then back(i) end
  for item, layers in pairs(now) do
    if not pieces[item] then pieces[item] = {}; order[#order+1] = item end
    for z, C in pairs(layers) do
      local x0, y0, x1, y1 = W0, H0, -1, -1
      for k in pairs(C.R) do local x, y = k % W0, k // W0; x0, y0, x1, y1 = min(x0, x), min(y0, y), max(x1, x), max(y1, y) end
      if x1 >= 0 then
        x0, y0, x1, y1 = max(0, x0-1), max(0, y0-1), min(W0-1, x1+1), min(H0-1, y1+2)
        local a, b = Image(W0, H0, ColorMode.RGB), Image(W0, H0, ColorMode.RGB)
        C:render(a, b, 0, 0, { noline = true })
        for k in pairs(C.R) do if C.E[k] then local c = a:getPixel(k % W0, k // W0); local pc = app.pixelColor; a:drawPixel(k % W0, k // W0, pc.rgba(pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c), 250)) end end
        local dim = {}
        for k in pairs(C.R) do if not C.E[k] then local x, y = k % W0, k // W0
          for _, d in ipairs(SHADOW) do local u, v = x+d[1], y+d[2]; if u >= 0 and v >= 0 and u < W0 and v < H0 and not C.R[v*W0+u] then dim[v*W0+u] = max(dim[v*W0+u] or 0, d[3]) end end end end
        for k, v in pairs(dim) do a:drawPixel(k % W0, k // W0, app.pixelColor.rgba(6, 4, 10, floor(v*430))) end
        local w, h = x1-x0+1, y1-y0+1; local r = Rectangle(x0, y0, w, h)
        pieces[item][#pieces[item]+1] = { z = z, f = i, x = x0, y = y0, w = w, h = h, a = Image(a, r), b = Image(b, r) }
      end
    end
  end
end
if ONLY and not ONLY.weapon then pieces.weapon = nil; for i, n in ipairs(order) do if n == "weapon" then table.remove(order, i) break end end end
table.sort(order)
local file = {}
if ONLY then for l in io.lines(ROOT .. "/assets/hero/" .. KIND .. ".json") do local n = l:match('"([%a_]+)":{"half"'); if n and not pieces[n] then file[#file+1] = (l:gsub("^{", ""):gsub("}}$", "}"):gsub(",$", "")) end end end
for _, item in ipairs(order) do
  local list = pieces[item]; table.sort(list, function(p, q) if p.h ~= q.h then return p.h > q.h end; if p.z ~= q.z then return p.z < q.z end; return p.f < q.f end)
  local wide, x, y, row = 1024, 0, 0, 0
  for _, q in ipairs(list) do if x + q.w > wide then x, y, row = 0, y + row, 0 end; q.px, q.py = x, y; x = x + q.w; row = max(row, q.h) end
  local h = y + row
  local img = Image(wide, h*2, ColorMode.RGB)
  local layers = {}
  for _, q in ipairs(list) do
    img:drawImage(q.a, Point(q.px, q.py)); img:drawImage(q.b, Point(q.px, q.py + h))
    local n = Z[q.z]; layers[n] = layers[n] or {}; layers[n][#layers[n]+1] = string.format("%d,%d,%d,%d,%d,%d,%d", q.f, q.px, q.py, q.w, q.h, q.x, q.y)
  end
  img:saveAs(ROOT .. "/assets/hero/" .. KIND .. "/" .. item .. ".png")
  local rows = {}; for n, l in pairs(layers) do table.sort(l, function(p, q) return tonumber(p:match("^%d+")) < tonumber(q:match("^%d+")) end); rows[#rows+1] = '"' .. n .. '":[' .. table.concat(l, ",") .. "]" end
  table.sort(rows); file[#file+1] = '"' .. item .. '":{"half":' .. h .. "," .. table.concat(rows, ",") .. "}"
end
local fh = io.open(ROOT .. "/assets/hero/" .. KIND .. ".json", "w"); fh:write("{" .. table.concat(file, ",\n") .. "}"); fh:close()
print(KIND, #order)
