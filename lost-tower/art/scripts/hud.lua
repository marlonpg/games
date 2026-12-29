-- The interface: frames that stretch (hud_*.png), single pieces (hud.png) and small item pictures (hud_icons.png).
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local G = dofile(ROOT .. "/art/scripts/gear.lua")(S)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local IRON = S.ramp("#0b090d", "#1b171d", "#312a30", "#4d4344", "#6f625b", "#968671", "#c4b291", "#ebdcb6") -- old iron with a warm edge
local GOLD = S.ramp("#1d0f09", "#3a2110", "#65411b", "#96682a", "#c4923d", "#e6c069", "#faeab0")
local GEM = S.ramp("#1c0508", "#420b11", "#7a171a", "#b8302a", "#e8624a", "#ffb08a")
local INK = S.ramp("#0c0a0f", "#100e14", "#151219", "#1b1720")

-- How deep a pixel lies inside a box with cut corners, and which way that edge looks.
local function depth(x, y, w, h, cut)
  local best, nx, ny = 1e9, 0, 0
  local function side(d, a, b) if d < best then best, nx, ny = d, a, b end end
  side(x, -1, 0); side(w-1-x, 1, 0); side(y, 0, -1); side(h-1-y, 0, 1)
  local q = .707
  side(floor((x+y-cut)*q+.5), -q, -q); side(floor((w-1-x+y-cut)*q+.5), q, -q); side(floor((x+h-1-y-cut)*q+.5), -q, q); side(floor((w-1-x+h-1-y-cut)*q+.5), q, q)
  return best, nx, ny
end
-- prof: what each pixel is, from outside to inside: {ramp, light, tilt}
local function frame(C, x0, y0, w, h, cut, prof, fill)
  local groups = {}
  for y = 0, h-1 do for x = 0, w-1 do
    local d, nx, ny = depth(x, y, w, h, cut)
    if d >= 0 then
      local p = prof[d+1] or fill
      if p then local g = groups[p] or {}; groups[p] = g; g[#g+1] = { x0+x, y0+y, nx*(p[3] or 0), ny*(p[3] or 0), p[2] } end
    end
  end end
  for p, g in pairs(groups) do C:begin(); for _, q in ipairs(g) do C:add(q[1], q[2], q[3], q[4], .55, q[5]) end; C:finish(p[1], { flat = true }) end
end
local EDGE, LIP, METAL, DROP, LINE, PLAIN = { IRON, -.6 }, { IRON, .1, .9 }, { IRON, -.1, .35 }, { IRON, -.25, -.8 }, { GOLD, -.12, .5 }, { INK, -.2 }

local function save(name, w, h, draw)
  local C = S.canvas(w, h, 0, 0); draw(C)
  local img, nor = Image(w, h, ColorMode.RGB), Image(w, h, ColorMode.RGB)
  C:render(img, nor, 0, 0, { noline = true }); img:saveAs(ROOT .. "/assets/sprites/hud_" .. name .. ".png")
  local s = Sprite(w, h); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/hud_" .. name .. ".aseprite"); s:close()
end
local function curl(C, x, y, sx, sy) -- a gold thorn that follows the corner
  local px, py = 0, 0
  for k = 0, 16 do local t = k/16; local a = t*4.4; local r = 4.6*(1-t*.72); local qx, qy = 13 + cos(a - 1.2)*r, 4.4 + sin(a - 1.2)*r*.8
    if k > 0 then C:limb(x+sx*px, y+sy*py, x+sx*qx, y+sy*qy, .7, .6, GOLD, { flat = true, bias = .1 }) end; px, py = qx, qy end
  C:limb(x+sx*4, y+sy*4, x+sx*13, y+sy*1.5, 1.2, .5, GOLD, { flat = true, bias = .08 }); C:limb(x+sx*4, y+sy*4, x+sx*1.5, y+sy*13, 1.2, .5, GOLD, { flat = true, bias = .08 })
  C:limb(x+sx*17, y+sy*1.5, x+sx*25, y+sy*.6, .9, .3, GOLD, { flat = true }); C:limb(x+sx*1.5, y+sy*13, x+sx*.6, y+sy*22, .8, .3, GOLD, { flat = true })
end
save("panel", 80, 80, function(C) -- menus: a heavy iron frame with a thin gold line inside
  frame(C, 0, 0, 80, 80, 9, { EDGE, LIP, METAL, METAL, DROP, EDGE, PLAIN, LINE }, { INK, 0 })
  for _, q in ipairs({ {1,1}, {-1,1}, {1,-1}, {-1,-1} }) do local x, y = q[1] > 0 and 0 or 79, q[2] > 0 and 0 or 79
    curl(C, x + q[1]*8, y + q[2]*8, q[1], q[2])
    C:ball(x + q[1]*7 + .5, y + q[2]*7 + .5, 4.6, 4.6, IRON, { bias = .02 }); C:ball(x + q[1]*7 + .5, y + q[2]*7 + .5, 2.2, 2.2, GEM, { bias = .1 })
  end
end)
save("small", 32, 32, function(C) frame(C, 0, 0, 32, 32, 5, { EDGE, LIP, DROP, EDGE }, { INK, -.05 })
  for _, q in ipairs({ {4.5,4.5}, {27.5,4.5}, {4.5,27.5}, {27.5,27.5} }) do C:ball(q[1], q[2], 1.7, 1.7, GOLD, { bias = .1 }) end end)
local function pane(fill) return function(C) frame(C, 0, 0, 40, 40, 5, { EDGE, LIP, DROP, EDGE }, fill)
  for _, q in ipairs({ {4.5,4.5}, {35.5,4.5}, {4.5,35.5}, {35.5,35.5} }) do C:ball(q[1], q[2], 3.4, 3.4, IRON, { bias = .05 }); C:ball(q[1], q[2], 1.6, 1.6, GOLD, { bias = .16 }) end end end
save("pane", 40, 40, pane({ INK, -.05 })); save("pane_open", 40, 40, pane(nil))
save("key", 16, 16, function(C) frame(C, 0, 0, 16, 16, 2, { EDGE, LIP, DROP }, { INK, .5 }); C:begin(); for x = 3, 12 do C:add(x, 14, 0, 0, 1, -.5); C:add(x, 13, 0, .4, .6, -.2) end; C:finish(IRON, { flat = true }) end)
local function bar(h) return function(C) -- open in the middle, a blade at the end
  local m = (h-1)/2
  C:begin(); for y = 0, h-1 do for x = 0, 39 do
    local d = min(y, h-1-y); local ny = y < m and -1 or 1
    local e = 39 - x - abs(y-m)*1.5 -- the tip
    if x < 4 then C:add(x, y, x == 1 and -.7 or 0, d == 1 and ny*.8 or 0, .6, (x == 0 or d == 0 or x == 3) and -.6 or .05)
    elseif x < 28 then if d < 3 then C:add(x, y, 0, d == 1 and ny*.9 or -ny*.5, .5, d == 0 and -.6 or (d == 1 and .04 or -.4)) end
    elseif e >= 0 then C:add(x, y, .3, ny*(d < 2 and .8 or .35), .6, (d == 0 or e < 1.5 or x == 28) and -.6 or .04) end
  end end; C:finish(IRON, { flat = true })
  C:limb(30.5, m+.5, 34.5, m+.5, max(1, h*.12), .6, GOLD, { flat = true, bias = .06 })
end end
save("bar", 40, 14, bar(14)); save("thin", 40, 11, bar(11))
save("line", 96, 9, function(C) -- under titles: a line that fades out, a gem in the middle
  for s = -1, 1, 2 do for x = 3, 47 do local k = 1 - x/48 -- it breaks into dots at the ends
      if k > .45 or (x % 2 == 0 and k > .2) or x % 4 == 0 then C:dot(48+s*x - (s < 0 and 1 or 0), 4, GOLD, { flat = true, glow = .3 + k*.5 }) end end
    C:ball(48+s*12, 4.5, 2, 2, GOLD, { bias = .1 }) end
  C:limb(44, 4.5, 48, 4.5, .5, 4, GOLD, { bias = 0 }); C:limb(48, 4.5, 52, 4.5, 4, .5, GOLD, { bias = 0 }); C:ball(48, 4.5, 2, 2, GEM, { bias = .15 })
end)

-- 0 ring for the flame, 1 slot, 2 slot of the weapon in hand, 3 coins, 4 grave, 5 heavy, 6 skull of the boss bar, 7 pointer
S.sheet(ROOT, "hud", 64, 64, 8, 8, 0, 0, function(C, i)
  if i == 0 then
    local c = 32
    C:ball(c, c, 23, 23, S.ramp("#050306", "#0a0609", "#13090b", "#1f0d0c"), { flat = true, bias = -.1 })
    for _, a in ipairs({ 0, 90, 180, 270 }) do local r = math.rad(a); C:limb(c+cos(r)*23, c+sin(r)*23, c+cos(r)*31, c+sin(r)*31, 4, .5, IRON, { bias = .02 }) end
    for a = 0, 239 do local r = a/240*2*pi; C:ball(c+cos(r)*23, c+sin(r)*23, 3.6, 3.6, IRON, { flat = true, bias = a % 15 == 0 and -.3 or 0 }) end
    for a = 0, 179 do local r = a/180*2*pi; C:ball(c+cos(r)*20, c+sin(r)*20, .8, .8, GOLD, { flat = true, bias = -.05 }) end
    for a = 0, 3 do local r = (a+.5)/4*2*pi; C:ball(c+cos(r)*23.4, c+sin(r)*23.4, 4, 4, IRON, { bias = .08 }); C:ball(c+cos(r)*23.4, c+sin(r)*23.4, 1.8, 1.8, GOLD, { bias = .12 }) end
    for _, a in ipairs({ 90, 270 }) do local r = math.rad(a); C:ball(c+cos(r)*23.6, c+sin(r)*23.6, 3, 3, GEM, { bias = .08 }) end
  elseif i <= 2 then
    local L = i == 2 and { GOLD, .16, .9 } or LIP; local D = i == 2 and { GOLD, -.2, -.6 } or DROP
    frame(C, 0, 0, 40, 44, 5, { EDGE, L, D, EDGE })
    for _, q in ipairs({ {4,4}, {36,4}, {4,40}, {36,40} }) do C:ball(q[1], q[2], 2.6, 2.6, i == 2 and GOLD or IRON, { bias = .1 }) end
    if i == 2 then for _, y in ipairs({ 1.6, 42.4 }) do C:ball(20, y, 2.4, 1.8, GEM, { bias = .12 }) end end
  elseif i == 3 then
    for _, q in ipairs({ {8,16}, {8,13.4}, {17,16.4}, {8,10.8} }) do C:ball(q[1], q[2]+1.4, 5, 2.5, S.GOLD, { bias = -.4 }); C:ball(q[1], q[2], 5, 2.5, S.GOLD, { bias = .06 }) end
    C:ball(15, 9, 5.6, 5.8, S.GOLD, { bias = -.2 }); C:ball(14.6, 8.7, 4.8, 5, S.GOLD, { bias = .1 }); C:rows(12, 6, { "k.k.k", "kkkkk", ".kkk.", ".k.k.", ".kkk." }, { k = { S.GOLD, .2 } })
  elseif i == 4 then
    C:loft({ {10, 3.6, 3}, {10, 6, 5.4}, {10, 16, 5.4} }, S.STEEL, { bias = -.16, curve = .6 }); C:limb(10, 6, 10, 12, .8, .8, S.DARK, { shadow = 0 }); C:limb(7.4, 8, 12.6, 8, .8, .8, S.DARK, { shadow = 0 }); C:limb(3, 17, 17, 17, 1.8, 1.6, S.COAT, { bias = .1 })
  elseif i == 5 then
    C:limb(10, 4, 10, 7, 2.6, 2.6, S.IRON, { bias = .1 }); C:ball(10, 5, 1.2, 1.2, S.DARK, { shadow = 0 }); C:loft({ {10, 7, 4}, {10, 16.6, 7.4} }, S.IRON, { bias = .06, curve = .6 })
  elseif i == 6 then
    for s = -1, 1, 2 do for k = 0, 2 do C:limb(16+s*8, 12+k*2, 16+s*(17-k*3), 5+k*8, 2.4, .5, IRON, { bias = .02 }) end end
    C:limb(12, 24, 20, 24, 5, 5, S.BONE, { bias = -.16 }); C:ball(16, 14.5, 10.4, 10, S.BONE, { bias = -.02, tex = function(u, v) return abs(u-.35-.16*sin(v*9)) < .05 and v < .1 and -.35 or 0 end })
    for s = -1, 1, 2 do C:ball(16+s*4.6, 16.4, 3.2, 3.2, S.DARK); C:dot(floor(16+s*4.6), 16, GEM, { flat = true, glow = .85 }); C:dot(floor(16+s*4.6), 17, GEM, { flat = true, glow = .6 }) end
    C:rows(15, 20, { "kk", "kk" }, { k = { S.DARK, .9 } }); for x = 11, 21, 3 do C:rows(x, 24, { "k", "k", "k", "k" }, { k = { S.DARK, .9 } }) end
    for k = -2, 2 do C:limb(16+k*4, 6+abs(k)*.8, 16+k*4.8, 0+abs(k)*1.2, 1.6, .4, GOLD, { bias = .08 }) end; C:loft({ {7, 8, 1.7}, {16, 6, 1.7}, {25, 8, 1.7} }, GOLD, { bias = .04 })
  else C:limb(1, 6, 6, 6, .5, 3.4, GOLD); C:limb(6, 6, 11, 6, 3.4, .5, GOLD); C:ball(6, 6, 1.6, 1.6, GEM, { bias = .15 }) end
end, { noline = false })

local LIST = { "sword", "axe", "shovel", "dagger", "spear", "greatsword", "buckler", "kite", "coffin", "tower", "flask", "empty", "mace", "halberd", "cleaver", "spit", "round", "pot", "branch", "candle", "crosier", "marrow", "beacon", "mirror", "hammer", "saber", "rapier", "shard", "pavise", "glass", "thorn", "sickle", "scythe", "hedge", "brand", "maul", "crucible", "door", "quill", "tome", "inkwell", "book", "nail", "cross", "censer", "rose", "regent", "spade", "gravelamp", "headstone", "headsman", "stake", "furnace", "lance", "splitter" }
S.sheet(ROOT, "hud_icons", 34, 36, #LIST, #LIST, 17, 18, function(C, i)
  local n = LIST[i+1]
  local w = ({ shovel = { .92, 10 }, dagger = { 1.35, 7.4 }, axe = { 1, 8.2 }, spear = { .6, 12 }, sword = { 1.02, 13.4 }, greatsword = { .7, 18.4 }, mace = { .98, 14.4 }, halberd = { .66, 15 }, cleaver = { 1.2, 13 }, spit = { .58, 14.6 }, branch = { .58, 9 }, candle = { .58, 9.6 }, crosier = { .6, 8 }, marrow = { .56, 10 }, beacon = { .56, 9.6 }, mirror = { .54, 11 }, hammer = { .9, 12 }, saber = { 1.02, 13.4 }, rapier = { .8, 16 }, shard = { .7, 18.4 }, thorn = { .56, 9.4 }, sickle = { 1.24, 9 }, scythe = { .62, 13 }, brand = { .84, 15 }, maul = { .56, 14 }, crucible = { .56, 9.6 }, quill = { .56, 13 }, tome = { .62, 18 }, inkwell = { .56, 9.6 }, nail = { .76, 14 }, cross = { .64, 17 }, censer = { .54, 10.4 }, regent = { .84, 15 }, spade = { .6, 17 }, gravelamp = { .56, 11 }, headsman = { .82, 12 }, stake = { .56, 13 }, furnace = { .8, 13 }, lance = { .54, 13 }, splitter = { .72, 14 } })[n]
  if w then G.weapon(S.scaled(C, w[1]), n, -w[2]*.7, w[2]*.7, -45)
  elseif n == "flask" or n == "empty" then
    C:limb(0, -11, 0, -5, 2.8, 3.2, S.STEEL, { bias = -.1 }); C:limb(0, -14.4, 0, -12, 2.8, 2.6, S.WOOD); C:ball(0, 5, 10.4, 10, S.STEEL, { bias = n == "empty" and -.32 or -.18 })
    if n == "flask" then C:ball(0, 6.2, 8.8, 7.8, S.BLOOD, { bias = .1 }); C:loft({ {-7, 1.4, 1}, {7, 1.4, 1} }, S.BLOOD, { bias = .34, flat = true }); C:ball(3, 8, 1.2, 1.2, S.BLOOD, { bias = .4, flat = true }) end
    C:ball(-4.4, 1, 1.5, 3, S.STEEL, { bias = .4, flat = true }); C:loft({ {-4.4,-5.4, 1.5}, {4.4,-5.4, 1.5} }, S.WOOD, { bias = .06 })
  else local k = ({ buckler = 1.62, kite = 1.02, coffin = 1.12, tower = .98, round = .96, pot = .9, pavise = .92, glass = .94, hedge = .92, door = 1, book = 1.04, rose = .98, headstone = 1 })[n]; G.shield(S.scaled(C, k), n, 0, n == "tower" and -1 or -.6, 0, 1, .02) end
end)
print("hud")
