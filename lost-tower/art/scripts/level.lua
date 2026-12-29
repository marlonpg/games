-- Paints a whole floor from its real layout: --script-param level=floor1 part=wall|ground, level=floor1 ... floor10
-- The great tower is in tower.lua, the village in village.lua.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local NAME, PART = app.params.level, app.params.part
local fh = io.open(ROOT .. "/art/levels.json"); local LV = json.decode(fh:read("a"))[NAME]; fh:close()
local W, H = floor(LV.width), 360
local X0, Y0 = 0, 0
local IN = NAME ~= "village"
local DECOR = LV.decor or {}
local FLOOR = IN and tonumber(NAME:match("%d+")) or 0
local GARDEN = FLOOR > 50 and FLOOR < 61 -- the Plague Gardens: grey stone, black earth, thorns. See gardens.lua
local FORGE = FLOOR > 60 and FLOOR < 71 -- the Ember Forge: black brick, iron plates, soot. See forge.lua
local COURT = FLOOR > 90 -- the dead court of the King: grey, cold. See court.lua
local DEAD = COURT and dofile(ROOT .. "/art/scripts/court.lua")(S)
local CATHEDRAL = FLOOR > 80 and FLOOR < 91 -- the Blood Cathedral: dark red stone, red glass, wax. See cathedral.lua
local LIBRARY = FLOOR > 70 and FLOOR < 81 -- the Black Library: black wood, books, ink. See library.lua
local function all(k) return DECOR[k] or {} end
local OWN = { beds = 1, glass = 1, pipes = 1, racks = 1, banners = 1 } -- the gardens have their own
local function list(k) if (LIBRARY or CATHEDRAL or COURT) and k ~= "windows" then return {} end; return (GARDEN or FORGE) and OWN[k] and {} or all(k) end
local WAR = FLOOR > 30 and FLOOR < 41 -- the Broken Barracks: cold cut stone, snow, broken wood. See barracks.lua
local GLASS = FLOOR > 40 and FLOOR < 51 -- the Hall of Mirrors: dark marble, tarnished silver. See mirrors.lua
local KITCHEN = FLOOR > 20 and FLOOR < 31 -- the Bone Kitchens: brown stone, soot and fat. See larder.lua
local CRYPT = FLOOR > 10 and FLOOR < 21 -- the Flooded Crypts: wet green stone, lime and weeds
local STONE = COURT and DEAD.stone(FLOOR-90) or CATHEDRAL and S.ramp("#070405", "#100a0c", "#1c1114", "#2b1b1e", "#3d282b", "#53393b", "#6e5050", "#8d6c69", "#b0918a") or LIBRARY and S.ramp("#060508", "#0d0b11", "#16131c", "#221d29", "#312a38", "#443b4a", "#5d5361", "#7b707c", "#a0959e") or FORGE and S.ramp("#080607", "#120d0d", "#1e1616", "#2c2120", "#3d2f2c", "#523f3a", "#6c554d", "#8a7065", "#ab9284") or GARDEN and S.ramp("#08070a", "#110f12", "#1c191c", "#2a2628", "#3a3535", "#4f4946", "#69615a", "#877f72", "#aaa291") or WAR and S.ramp("#07080d", "#0f1119", "#191c27", "#262a37", "#363b4a", "#4a5060", "#636a79", "#818894", "#a5abb3") or GLASS and S.ramp("#07060b", "#0f0d15", "#191622", "#262231", "#373143", "#4d4559", "#696072", "#8a8190", "#b3aab4") or KITCHEN and S.ramp("#080605", "#110c0a", "#1c1410", "#2a1f18", "#3a2b22", "#4d3b2f", "#655041", "#826a56", "#a48a72") or CRYPT and S.ramp("#060809", "#0b1213", "#121d1f", "#1c2b2e", "#28393c", "#384c4e", "#4d6262", "#6b807c", "#93a49c") or S.ramp("#0a090f", "#13121a", "#1e1c28", "#2b2836", "#3b3746", "#4e4958", "#665f6c", "#827a82", "#a0969a")
local MOSS = COURT and DEAD.moss(FLOOR-90) or CATHEDRAL and S.ramp("#0c0808", "#181010", "#281b19", "#3b2a26", "#523d36", "#6e564b", "#8f7566") or LIBRARY and S.ramp("#0b090a", "#161214", "#241e20", "#362e2e", "#4c4240", "#665a55", "#867971") or FORGE and S.ramp("#0a0908", "#151210", "#231d19", "#352c26", "#4b3f36", "#655649", "#85735f") or GARDEN and S.ramp("#100c08", "#1d170c", "#2f2611", "#463a18", "#645425", "#877339", "#ab9655") or KITCHEN and S.ramp("#120c06", "#20160b", "#342410", "#4c3718", "#6b5026", "#8f7040", "#b3945f") or CRYPT and S.ramp("#080d0b", "#101a15", "#1a2a20", "#28402f", "#3d5a41", "#5d7a58", "#8a9f7c") or S.ramp("#0f110c", "#1b2015", "#2d3119", "#474520", "#695f2b", "#8e7d3a", "#b59d50")
local LIME = S.ramp("#1c2420", "#313c36", "#4c5850", "#6d786c", "#8f9c8e", "#b4bdab", "#d8dccb")
local WET = DECOR.dry and 999 or 274 -- how high the water comes. It leaves its line on every wall
local C = S.canvas(W, H, -X0, -Y0)
local rnd = function(i, s) return S.hash(i, s or 0, 91) end

local kit = dofile(ROOT .. "/art/scripts/kit.lua")(S, C, MOSS, H)
local courses, leaf, vine, growth, skull, candle = kit.courses, kit.leaf, kit.vine, kit.growth, kit.skull, kit.candle
local LARDER
local GAPS = {} -- the wings of this floor have their own pictures: see wing.lua
for _, q in ipairs(LV.wings or {}) do for x = floor(q.x+.5), floor(q.x+q.w+.5)-1 do GAPS[x] = true end end
local function paint(mask, stone, ramp, bias, curve, from, to)
  local here, right = {}, {} -- the stone of this column and the next, so nothing is worked out twice
  local function at(col, x, y)
    local v = col[y]; if not v then v = { stone(x, y) }; col[y] = v end
    return v
  end
  for x = max(X0, floor(from or X0)), min(X0+W-1, floor(to or X0+W)) do
    for y = Y0, Y0+H-1 do
      local m = not (GAPS[x]) and mask(x, y)
      if m then
        local v = at(here, x, y); local h, tone, d, rough = v[1], v[2], v[3], v[4]
        local nx, ny = (h - at(right, x+1, y)[1])*.42, (h - at(here, x, y+1)[1])*.42
        if curve then nx = nx + curve(x, y) end
        local l = sqrt(nx*nx + ny*ny + 1)
        local k = (y-Y0)*W + x-X0
        C.R[k], C.X[k], C.Y[k], C.Z[k], C.E[k] = ramp, nx/l, ny/l, 1/l, nil
        C.B[k] = bias + (type(m) == "number" and m or 0) + (tone-.5)*.2 + (rough and (rough-.5)*.18 or 0) - (d < .9 and .2 or 0)
      end
    end
    here, right = right, {}
  end
end

local function arch(cx, hw, top, base) -- distance from an arched opening, negative inside
  return function(x, y)
    local dx = abs(x+.5-cx)
    if y < top + hw then return sqrt(dx*dx + (y+.5-top-hw)^2) - hw, math.atan(y-top-hw, x-cx) end
    return max(dx - hw, y - base), nil
  end
end
local behind, front
local function tree(x, y, a, len, r, seed)
  local x1, y1 = x + cos(a)*len, y + sin(a)*len
  C:limb(x, y, x1, y1, r, r*.72, S.ramp("#0c0a0e", "#151118", "#211a22", "#30262d", "#43353a", "#594748"), { bias = -.05, tex = function(t, s) return .12*sin(t*17 + s*3) end })
  if r > .7 then
    local n = S.hash(seed, 1, 2) > .4 and 3 or 2
    for i = 1, n do tree(x1, y1, a + (S.hash(seed, i, 3)-.5)*1.7, len*(.62 + .25*S.hash(seed, i, 4)), r*.62, seed*3 + i) end
  end
end

-- What makes each floor its own place. behind() is drawn before the pillars, front() after them.
local SLIME = S.ramp("#0b100d", "#141f13", "#22331c", "#374b28", "#536a38", "#7c8e54")
local WEB = S.ramp("#3a3844", "#57545f", "#7d7a82", "#a9a6a8", "#d2cfca")
local function hole(x0, x1, y0, y1) C:begin(); for y = y0, y1 do for x = x0, x1 do C:add(x, y, 0, 0, 1, 0) end end; C:finish(S.DARK, { shadow = .8 }) end
local function line(x0, y0, x1, y1, g, ramp) -- one thin thread
  local n = max(1, floor(max(abs(x1-x0), abs(y1-y0))))
  for i = 0, n do C:dot(x0 + (x1-x0)*i/n, y0 + (y1-y0)*i/n, ramp or WEB, { flat = true, glow = g*(.7 + .3*S.hash(i, floor(x0), 4)) }) end
end
local function block(x0, y0, x1, y1, ramp, bias) -- a flat board or slab
  C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    local top, bot = y == floor(y0), y == floor(y1)
    C:add(x, y, 0, top and -.8 or (bot and .7 or 0), .7, (S.fbm(x/14, y/2.2, 27, 2)-.5)*.34) end end
  C:finish(ramp, { bias = bias or 0 })
end
local function web(x, y, r, right) -- fills a corner
  local s = right and -1 or 1
  local ends = {}
  for i = 0, 6 do local a = i/6*pi/2; local l = r*(.75 + .3*rnd(i, x+3)); ends[i] = { x + s*cos(a)*l, y + sin(a)*l }; line(x, y, ends[i][1], ends[i][2], .52) end
  for j = 1, 6 do local k = j/6.4; for i = 0, 5 do if rnd(i*7+j, x) > .16 then
    local ax, ay, bx, by = x+(ends[i][1]-x)*k, y+(ends[i][2]-y)*k, x+(ends[i+1][1]-x)*k, y+(ends[i+1][2]-y)*k
    local mx, my = (ax+bx)/2 + (x-(ax+bx)/2)*.1, (ay+by)/2 + (y-(ay+by)/2)*.1
    line(ax, ay, mx, my, .4); line(mx, my, bx, by, .4) end end end
end
local function cocoon(x, y) -- someone who did not climb far
  line(x, 32, x, y, .55)
  C:loft({ {x, y, 2.5}, {x+1, y+9, 6.5}, {x, y+24, 8}, {x-1, y+38, 5.5}, {x, y+46, 1.6} }, S.LINEN, { bias = -.12, tex = function(u, v) return (abs(sin(v*21 + u*2.4)) < .3 and -.16 or .04) end })
  if rnd(x, 6) > .4 then skull(x+1, y+11, .75) else C:limb(x+4, y+26, x+9, y+35, 1.2, .9, S.BONE) end
end
local function eggs(x, y) local up = y < 200 and -1 or 1
  for i = 1, 6 do local q = rnd(i, x); C:ball(x + (i-3.5)*7 + q*4, y - up*(4 + (i%2)*5), 5 + q*2.4, 6 + q*2.6, S.LINEN, { bias = -.16, tex = function(u, v) return .12*sin(u*8+v*5) end }); C:ball(x + (i-3.5)*7 + q*4 + 1, y - up*(4 + (i%2)*5) + 1, 2, 2.6, S.BLOOD, { flat = true, glow = .3 }) end
end
function behind()
  if LARDER then LARDER.behind() end
  for i, x in ipairs(list("sunken")) do -- a great door that is always half under water. Hands came through the gap
    for y = 176, 303 do for xx = x-40, x+40 do end end
    C:begin(); local a = arch(x, 40, 176, 303); for y = 176, 303 do for xx = x-40, x+40 do if a(xx, y) < 0 then C:add(xx, y, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = .8 })
    for k = 0, 10 do local a0, a1 = pi + k/11*pi, pi + (k+1)/11*pi - .04; C:limb(x+cos(a0)*45, 216+sin(a0)*45, x+cos(a1)*45, 216+sin(a1)*45, 5.4, 5.4, STONE, { bias = .02 + (rnd(k, x)-.5)*.16 }) end
    for y = 218, 296, 15 do for _, s in ipairs({ -1, 1 }) do C:limb(x+s*45, y, x+s*45, y+12, 5.4, 5.4, STONE, { bias = (rnd(y, x+s)-.5)*.16 }) end end
    for _, s in ipairs({ -1, 1 }) do for k = 0, 3 do local x0 = x + s*(4 + k*9); local top = 216 - sqrt(max(0, 38^2 - (x0-x+s*4)^2)); C:loft({ {x0+s*4, top+2, 4.6}, {x0+s*4, 303, 4.6} }, S.WOOD, { curve = .5, bias = -.16 + (rnd(k, x+s)-.5)*.1 }) end
      for _, y in ipairs({ 214, 256, 292 }) do block(min(x+s*5, x+s*38), y, max(x+s*5, x+s*38), y+4, S.IRON, -.02) end end
    for k = 0, 5 do local y = 206 + k*15; local s = k % 2 == 0 and 1 or -1; C:limb(x - s*2, y, x + s*7, y-2, 1.4, 1.2, S.BONE, { bias = -.06 }); for f = -1, 2 do C:limb(x + s*7, y-2, x + s*(12 + (f%2)), y - 4 + f*2.4, .8, .5, S.BONE, { bias = .02 }) end end
  end
  for i, x in ipairs(list("altar")) do -- the high altar, and the bell of gold over it
    block(x-62, 296, x+62, 304, STONE, .04); block(x-50, 262, x+50, 296, STONE, -.1); block(x-56, 256, x+56, 263, STONE, .08)
    C:loft({ {x-30, 262, 3}, {x, 264, 3}, {x+30, 262, 3} }, S.CAPE, { bias = -.1 }); for k = 0, 11 do local xx = x-44 + k*8; C:loft({ {xx, 262, 4.4}, {xx+1, 276 + rnd(k, 8)*10, 4} }, S.CAPE, { bias = -.16 + (k%2)*.06, tear = .4, seed = k }) end
    for _, s in ipairs({ -1, 1 }) do candle(x+s*40, 255, 12); candle(x+s*30, 255, 7) end
    C:rows(x-12, 196, { "...........gg...........", "..........gggg..........", "..........gggg..........", ".........gggggg.........", "........gggggggg........", ".......gggggggggg.......", ".......gggggggggg.......", ".......gggggggggg.......", "......gggggggggggg......", "......gggggggggggg......", "......gggggggggggg......", ".....gggggggggggggg.....", ".....gggggggggggggg.....", "....gggggggggggggggg....", "...gggggggggggggggggg...", "..gggggggggggggggggggg..", "gggggggggggggggggggggggg", "........................", "...........gg...........", "...........gg..........." }, { g = { S.GOLD, .2 } })
  end
  for i, x in ipairs(list("throne")) do -- the seat of the first singer. Nobody dares to sit here
    block(x-26, 296, x+26, 304, STONE, .04); block(x-20, 262, x+20, 296, S.WOOD, -.12); block(x-24, 258, x+24, 263, S.WOOD, .04)
    C:loft({ {x-17, 168, 4}, {x-17, 262, 4} }, S.WOOD, { bias = -.06 }); C:loft({ {x+17, 168, 4}, {x+17, 262, 4} }, S.WOOD, { bias = -.06 }); for k = -1, 1 do C:loft({ {x+k*9, 176, 4.4}, {x+k*9, 260, 4.4} }, S.WOOD, { bias = -.16, curve = .4 }) end
    for _, s in ipairs({ -1, 1 }) do C:ball(x+s*17, 164, 4, 5, S.WOOD, { bias = .02 }); C:limb(x+s*22, 240, x+s*22, 262, 2.4, 2.4, S.WOOD); C:ball(x+s*22, 238, 3.6, 3, S.WOOD, { bias = .06 }) end
    C:rows(x-6, 188, { ".....gg.....", "....gggg....", "...gggggg...", "...gggggg...", "..gggggggg..", "..gggggggg..", ".gggggggggg.", "gggggggggggg", "............", ".....gg....." }, { g = { S.GOLD, .4 } })
    C:loft({ {x-2, 256, 9}, {x+2, 266, 11}, {x+6, 284, 8} }, S.CAPE, { bias = -.16, fold = { 2.2, .5, 3 }, tear = .4, seed = 2 })
  end
  for i, q in ipairs(list("skulls")) do -- a wall made of the dead: x, y, width, height, and 1 = the bell is laid in it
    local x0, y0, x1, y1 = q[1], q[2], q[1]+q[3], q[2]+q[4]
    hole(x0, x1, y0, y1)
    local row = 0
    for y = y1-8, y0+9, -13 do
      if row % 4 == 3 then for x = x0+4, x1-4, 6 do local v = rnd(x, y); C:ball(x + v*2, y + 1 + (rnd(y, x)-.5)*2, 3.1, 2.9, S.BONE, { bias = -.34 + v*.12 }); C:dot(floor(x + v*2), floor(y+1), S.DARK, { flat = true, glow = .3 }) end -- ends of long bones
      else for x = x0+9 + (row % 2)*8, x1-8, 15.5 do local v = rnd(x, y+9)
        local cx, cy = (x0+x1)/2, y0 + q[4]*.46; local dx, dy = abs(x-cx)/52, (y-cy)/54
        local bell = q[5] == 1 and ((dy > -1 and dy < .62 and dx < .28 + .5*max(0, dy+.8)^1.6*.62) or (dy >= .62 and dy < .84 and dx < 1) or (dy >= .84 and dy < 1.1 and dx < .2))
        if v > .06 then skull(x + (v-.5)*2, y + (rnd(y, x+3)-.5)*2, 1.16, bell and S.LINEN or S.BONE, bell and .14 or -.36 + rnd(x+1, y)*.12) end end end
      row = row + 1
    end
    for x = x0-4, x1+4, 22 do C:loft({ {x, y0-3, 5}, {min(x1+6, x+20), y0-3, 5} }, STONE, { bias = .02 + (rnd(x, 77)-.5)*.14, curve = .7 }) end
    for _, xx in ipairs({ x0-4, x1+4 }) do for y = y0+4, y1-10, 16 do C:loft({ {xx, y, 5}, {xx, y+14, 5} }, STONE, { bias = (rnd(y, xx)-.5)*.16, curve = .7 }) end end
  end
  for i, x in ipairs(list("glass")) do -- stained glass, still lit by the dusk
    local cols = { S.ramp("#3a0f14", "#7c2320", "#c2542f"), S.ramp("#141a38", "#2a3c6e", "#4e6fa8"), S.ramp("#3a2a10", "#8a6220", "#d9a441"), S.ramp("#182a1c", "#2f5236", "#5a8a58") }
    for y = 58, 226 do for xx = x-24, x+24 do local d = arch(x, 24, 58, 226)(xx, y)
      if d < 0 then
        local px, py = floor((xx-x+24)/8), floor(y/11 + ((xx-x+24)//8 % 2)*.5)
        local broken = S.fbm(xx/13, y/13, i*7, 2) > .64
        local idol = false
        for _, ix in ipairs(list("idols")) do if ix == x then idol = true end end
        local dx, dy = xx-x, y-132
        local bell = false; for _, ix in ipairs(list("bells")) do if ix == x then bell = true end end
        local by = y - 138; local bw = by < -30 and 0 or (by < -24 and 3.4 or (by < 22 and 6 + 7*max(0, (by+24)/46)^2.4 + 2*min(1, (by+24)/10) or (by < 27 and 18.5 or (by < 35 and 3.6 or 0))))
        if bell and abs(dx) < bw then C:dot(xx, y, S.ramp("#3a2a10", "#7a5a22", "#c89a42", "#f0d088"), { flat = true, glow = .3 + (dx < -bw*.3 and .34 or .1) + (S.noise(xx/3, y/3, 4)-.5)*.3 }) -- the bell they all drowned for
        elseif idol and abs(dy) < 15 and abs(dx) < 1.6 + abs(dy)*.52 then C:dot(xx, y, S.ramp("#5c0d10", "#8c1614", "#b8241b", "#d8402a"), { flat = true, glow = .45 + .4*S.noise(xx/3, y/3, 4) }) -- the red mark of the Widow
        elseif idol and ((dx/12)^2 + (dy/21)^2 < 1 or (dx/6)^2 + ((dy-26)/8)^2 < 1 or (function() -- her body, her head and eight legs
          for k = 0, 3 do local a = abs(dx) - 9; if a > 0 then
            local knee = 9; local y0 = -8 + k*8; local rise = (k < 2) and -(16 - k*5) or (9 + (k-2)*9)
            local ly = a < knee and y0 + rise*a/knee or y0 + rise + (a-knee)*(k < 2 and -1.6 or 1.9)
            if abs(dy - ly) < 2.1 then return true end end end end)()) then C:dot(xx, y, S.DARK, { flat = true, glow = .25 })
        elseif (xx-x+24) % 8 == 0 or floor(y + ((xx-x+24)//8 % 2)*5.5) % 11 == 0 or d > -2 then C:dot(xx, y, S.DARK, { flat = true, glow = .5 })
        elseif not broken then C:dot(xx, y, cols[1 + floor(S.hash(px, py, i)*3.99)], { flat = true, glow = .35 + .5*S.hash(px, py, i+9) + (S.noise(xx/5, y/5, 3)-.5)*.3 }) end
      end end end
    for k = 0, 10 do local a0, a1 = pi + k/11*pi, pi + (k+1)/11*pi - .04; C:limb(x+cos(a0)*28, 82+sin(a0)*28, x+cos(a1)*28, 82+sin(a1)*28, 4, 4, STONE, { bias = (rnd(k, x)-.5)*.16 }) end
    for y = 84, 216, 14 do for _, s in ipairs({ -1, 1 }) do C:limb(x+s*28, y, x+s*28, y+12, 4, 4, STONE, { bias = (rnd(y, x+s)-.5)*.16 }) end end
    C:loft({ {x-34, 229, 4.4}, {x+34, 229, 4.4} }, STONE, { bias = .08 })
  end
  for _, q in ipairs(list("cells")) do -- barred cells
    local x0, x1 = q[1]-38, q[1]+38
    hole(x0, x1, 206, 303); C:loft({ {x0-6, 203, 5}, {x1+6, 203, 5} }, STONE, { bias = .06 })
    if q[2] == 1 then skull(q[1]-14, 294, 1); C:limb(q[1]-6, 299, q[1]+12, 301, 1.3, 1, S.BONE, { bias = -.2 }); C:limb(q[1]-2, 296, q[1]+4, 301, 1, .8, S.BONE, { bias = -.2 })
    else C:loft({ {q[1]+14, 262, 4}, {q[1]+14, 280, 7}, {q[1]+12, 302, 9} }, S.HOOD, { bias = -.3, fold = { 2, .4, 1 } }); C:ball(q[1]+13, 257, 4.4, 5, S.BONE, { bias = -.34 }) end
    for x = x0+4, x1-2, 9 do if rnd(x, 12) > .1 then C:limb(x, 206, x + (rnd(x, 13) > .86 and 4 or 0), 303, 1.5, 1.5, S.IRON, { bias = .06 }) end end
    C:limb(x0, 232, x1, 232, 1.5, 1.5, S.IRON); C:limb(x0, 276, x1, 276, 1.5, 1.5, S.IRON); C:ball(q[1]+4, 254, 4.4, 5, S.IRON, { bias = .12 }); hole(q[1]+3, q[1]+4, 253, 256)
  end
  for _, q in ipairs(list("grates")) do hole(q[1]-20, q[1]+20, q[2], q[2]+30); for x = q[1]-16, q[1]+16, 8 do C:limb(x, q[2], x, q[2]+30, 1.4, 1.4, S.IRON) end; C:limb(q[1]-23, q[2]-1, q[1]+23, q[2]-1, 2.4, 2.4, STONE, { bias = .08 }); C:limb(q[1]-23, q[2]+32, q[1]+23, q[2]+32, 2.6, 2.6, STONE, { bias = .1 }) end
  for i, q in ipairs(list("drains")) do local x, y = q[1], q[2] -- pipe mouths that never dry
    for k = 0, 9 do local a = k/10*2*pi; C:ball(x+cos(a)*15, y+sin(a)*15, 5, 4.6, STONE, { bias = .02 }) end
    C:begin(); for yy = y-12, y+12 do for xx = x-12, x+12 do if (xx-x)^2 + (yy-y)^2 < 140 then C:add(xx, yy, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = .8 })
    C:loft({ {x, y+8, 5}, {x+1, y+20, 5.6}, {x-1, y+60, 6.6}, {x, 304, 9} }, SLIME, { fold = { 3, .5, i }, bias = -.06, curve = .6, tex = function(u, v) return .12*sin(v*46 + u*3) end })
  end
  for _, q in ipairs(list("pipes")) do local x, y = q[1], q[2]
    C:limb(x, y, x+150, y+3, 6, 6, S.IRON, { bias = -.06, tex = function(t) return (S.fbm(t*22, x, 14, 2)-.5)*.4 - (t*4 % 1 < .04 and .2 or 0) end }); C:limb(x+150, y+3, x+152, y+56, 6, 6, S.IRON, { bias = -.06 })
    for _, d in ipairs({ 0, 50, 104, 148 }) do C:limb(x+d, y-7, x+d, y+9, 2.4, 2.4, S.IRON, { bias = .08 }) end
    vine(x+30, y+5, 26, x); C:limb(x+152, y+58, x+152, y+64, 5, 1, SLIME)
  end
  for i, q in ipairs(list("shelves")) do local x, y = q[1], q[2] -- a full larder, long ago
    for k = 0, 1 do local yy = y + k*26; block(x, yy, x+74, yy+3, S.WOOD, -.1); C:limb(x+8, yy+4, x+8, yy+10, 1.6, .8, S.WOOD); C:limb(x+66, yy+4, x+66, yy+10, 1.6, .8, S.WOOD)
      for j = 0, 5 do local v = rnd(i*9+j, k+50); local px = x + 7 + j*12
        if v > .7 then C:ball(px, yy-5, 4.4, 5, S.COAT, { bias = .04 }); C:limb(px-2, yy-10, px+2, yy-10, 1.2, 1.2, S.LINEN)
        elseif v > .42 then C:limb(px, yy-6, px, yy-3, 3, 3.4, S.IRON, { bias = -.05 }); C:limb(px, yy-9, px, yy-10, 1.4, 1.4, S.WOOD)
        elseif v > .28 then skull(px, yy-5, .7) end end end
  end
  for _, q in ipairs(KITCHEN and {} or list("hams")) do local x, y = q[1], q[2]; line(x, 32, x, y, .5, S.IRON); C:limb(x, y, x, y+4, 1, 1.4, S.BONE); C:loft({ {x, y+4, 2}, {x+1, y+12, 6}, {x, y+24, 7.6}, {x-1, y+32, 3} }, S.REDSHELL, { bias = -.04, tex = function(u, v) return (S.fbm(u*3, v*5, x, 2)-.5)*.5 + (v > .82 and .2 or 0) end }) end
  for i, x in ipairs(list("racks")) do -- spears and halberds
    block(x-26, 250, x+26, 253, S.WOOD, -.08); block(x-26, 286, x+26, 289, S.WOOD, -.08); C:limb(x-24, 246, x-24, 303, 2, 2, S.WOOD); C:limb(x+24, 246, x+24, 303, 2, 2, S.WOOD)
    for j = -2, 2 do if rnd(i, j+20) > .2 then local px = x + j*9; C:limb(px, 212 + rnd(i, j+5)*10, px, 301, 1.1, 1.1, S.WOOD, { bias = .04 }); local ty = 212 + rnd(i, j+5)*10
      C:limb(px, ty, px, ty-13, 2.2, .3, S.STEEL); if j % 2 == 0 then C:blade(px, ty+4, 0, 0, 8, function(f) return -1.5-f*.5, 1.5+f*.5 end, function(f, k) return (k-.5), .06 end, S.STEEL) end end end
  end
  for i, q in ipairs(list("shields")) do local x, y = q[1], q[2]
    C:blade(x, y, pi/2, -13, 17, function(f) local w = f < 0 and 11 or 11*(1-(f/17)^1.8); return -w, w end, function(f, k, s) local e = (k-.5)*2; return e*.6, (abs(e) > .8 and .18 or 0) + ((abs(s) < 1.4 or abs(f+3) < 1.4) and .24 or 0) + (S.fbm(s/4, f/4, i, 2)-.5)*.3 end, i % 2 == 0 and S.CAPE or S.IRON) end
end
function front()
  if LARDER then LARDER.front() end
  for i, q in ipairs(list("beams")) do local x, dn = q, 0; if type(q) ~= "number" then x, dn = q[1], q[2] end -- the beam of the great bell. It hangs in view/main.gd
    for _, s in ipairs({ -1, 1 }) do C:loft({ {x+s*88, 34, 6}, {x+s*88, 124+dn, 6} }, S.WOOD, { bias = -.08, curve = .6 }); C:limb(x+s*82, 112+dn, x+s*52, 78+dn, 3.4, 3.4, S.WOOD, { bias = -.1 }) end
    C:begin(); for y = 100+dn, 115+dn do for xx = x-100, x+100 do C:add(xx, y, 0, (y-107-dn)/9, .7, (S.fbm(xx/22, y/2.4, 27, 2)-.5)*.4) end end; C:finish(S.WOOD, { bias = -.04 })
    for _, d in ipairs({ -88, -20, 20, 88 }) do block(x+d-3, 98+dn, x+d+3, 117+dn, S.IRON, .06) end
    for _, s in ipairs({ -1, 1 }) do for y = 34, 98+dn, 4 do C:ball(x+s*34, y, (y//4)%2 == 0 and 1.8 or 1, 2.6, S.IRON, { bias = -.05 }) end end
  end
  for i, x in ipairs(list("sluice")) do -- a gate of iron with its wheel. It does not listen to anybody any more
    for _, s in ipairs({ -1, 1 }) do C:loft({ {x+s*21, 150, 4}, {x+s*21, 303, 4.4} }, S.IRON, { bias = -.02, tex = function(u, v) return (S.fbm(v*30, u*3, x, 2)-.5)*.4 end }) end
    block(x-26, 146, x+26, 152, S.IRON, .06); block(x-17, 214, x+17, 303, S.IRON, -.16)
    for _, y in ipairs({ 222, 246, 270, 294 }) do block(x-17, y, x+17, y+3, S.IRON, .04); for k = -2, 2 do C:ball(x+k*7, y+1, 1.3, 1.3, S.IRON, { bias = .2 }) end end
    C:limb(x, 176, x, 214, 2, 2, S.IRON, { tex = function(t) return .2*sin(t*60) end })
    for k = 0, 15 do local a0, a1 = k/16*2*pi, (k+1)/16*2*pi; C:limb(x+cos(a0)*13, 172+sin(a0)*13, x+cos(a1)*13, 172+sin(a1)*13, 1.9, 1.9, S.IRON, { bias = .1 }) end
    for k = 0, 2 do local r = .4 + k/3*pi; C:limb(x-cos(r)*13, 172-sin(r)*13, x+cos(r)*13, 172+sin(r)*13, 1.2, 1.2, S.IRON, { bias = .04 }) end; C:ball(x, 172, 3.4, 3.4, S.IRON, { bias = .16 })
    for k = 0, 3 do local xx = x-14 + rnd(k, x)*28; C:limb(xx, 226 + rnd(k, 5)*40, xx, 303, 1, 1.6, SLIME, { bias = -.06 }) end
  end
  for i, x in ipairs(list("beds")) do -- narrow beds. Somebody lay down in some of them again
    C:limb(x-30, 262, x-30, 303, 2, 2.2, S.WOOD, { bias = -.04 }); C:limb(x+30, 274, x+30, 303, 2, 2.2, S.WOOD, { bias = -.04 }); block(x-31, 264, x-29, 268, S.WOOD, .1); block(x-30, 287, x+30, 291, S.WOOD, -.02)
    C:loft({ {x-27, 283, 3.4}, {x, 284, 3}, {x+27, 283, 3} }, S.LINEN, { bias = -.24, tex = function(u, v) return (S.fbm(v*9, u*2, i, 2)-.5)*.5 end })
    if rnd(i, 71) > .5 then C:loft({ {x-14, 277, 4}, {x+4, 277, 6}, {x+24, 279, 4} }, S.COAT, { bias = -.1, fold = { 3, .5, i } }); skull(x-22, 276, .9) else C:limb(x-20, 281, x-20, 306, 3.4, 2, S.LINEN, { bias = -.3 }) end
    if i % 3 == 1 then candle(x+38, 303, 6) end
  end
  for i, x in ipairs(list("order")) do -- "Go up. Bring the bell down."
    block(x-11, 206, x+11, 234, S.LINEN, .02); for k = 0, 5 do line(x-8, 211 + k*3.6, x+8 - rnd(k, 5)*8, 211 + k*3.6, .3, S.COAT) end; C:ball(x, 207, 1.6, 1.6, S.IRON, { bias = .3 }); C:ball(x+6, 231, 2.6, 2.6, S.BLOOD, { bias = .1 }); C:limb(x-11, 234, x-7, 238, 1.6, .5, S.LINEN, { bias = -.2 })
  end
  for _, q in ipairs(list("signs")) do C:rows(q[1]-5, q[2], { "ggggggggggg", ".ggggggggg.", "..ggggggg..", "....ggg....", ".....g.....", "....ggg....", "..ggggggg..", ".ggggggggg.", "ggggggggggg" }, { g = { S.DARK, .5 } }) end -- somebody painted her mark on the banners
  for i, x in ipairs(list("locked")) do -- a door that was locked from outside
    hole(x-25, x+25, 214, 303); for k = 0, 8 do local r = pi + (k+.5)/9*pi; C:ball(x+cos(r)*27, 222+sin(r)*16, 5, 4.6, STONE, { bias = .05 }) end
    for y = 226, 296, 14 do for _, s in ipairs({ -1, 1 }) do C:limb(x+s*28, y, x+s*28, y+11, 4.4, 4.4, STONE, { bias = (rnd(y, x+s)-.5)*.16 }) end end
    for k = 0, 5 do block(x-23 + k*8, 215 + abs(k-2.5)*1.6, x-17 + k*8, 303, S.WOOD, -.1 + (rnd(k, x)-.5)*.12) end
    for _, y in ipairs({ 236, 284 }) do block(x-24, y, x+24, y+4, S.IRON, -.04) end
    block(x-31, 256, x+31, 263, S.IRON, .1); C:ball(x+2, 268, 5, 5.6, S.IRON, { bias = .16 }); hole(x+1, x+2, 267, 271) -- the bar and the lock
    for k = 0, 11 do local sx, sy = x-19 + rnd(k, 41)*34, 241 + rnd(k, 42)*8; for j = 0, 2 do line(sx + j*2.4, sy, sx + j*2.4 - 2 + rnd(k, 43)*3, sy + 8 + rnd(k, 44)*7, .5, S.BONE) end; if k > 4 then break end end -- they tried with their hands
  end
  for _, q in ipairs(list("sandals")) do for k = 0, q[2]-1 do for s = 0, 1 do C:limb(q[1] + k*14 + s*5, 302.6, q[1] + k*14 + s*5 + 3, 302.6, 1.5, 1.2, S.COAT, { bias = .16 }); C:dot(q[1] + k*14 + s*5 + 2, 300, S.COAT, { flat = true, glow = .5 }) end end end
  for i, q in ipairs(list("coffins")) do local x = q[1]
    if q[2] == 1 then -- standing, open
      C:blade(x, 262, pi/2, -44, 41, function(f) local w = f < -22 and 10 + (f+44)*.36 or 18 - (f+22)*.11; return -w, w end, function(f, k) return (k-.5)*.5, (abs(k-.5) > .43 and .14 or -.02) + (S.fbm(k*8, f/20, i, 2)-.5)*.3 end, S.WOOD, { bias = -.08 })
      C:blade(x, 262, pi/2, -38, 37, function(f) local w = f < -20 and 7 + (f+38)*.36 or 13.6 - (f+20)*.11; return -w, w end, function() return 0, 0 end, S.DARK)
      if i % 2 == 1 then skull(x-1, 238, 1.1); for r = 0, 3 do C:limb(x-5, 252+r*5, x+5, 252+r*5, 1, 1, S.BONE, { bias = -.2 }) end; C:limb(x, 248, x, 274, 1.1, 1.1, S.BONE, { bias = -.2 }) end
    else C:loft({ {x-32, 293, 9}, {x-14, 292, 11}, {x+34, 294, 8} }, S.WOOD, { curve = .55, bias = -.04, tex = function(u, v) return (abs(u+.3) < .05 and -.2 or 0) + (S.fbm(v*14, u*2, i, 2)-.5)*.3 end }); C:limb(x-14, 285, x-14, 298, .9, .9, S.IRON); C:limb(x-20, 290, x-6, 290, .9, .9, S.IRON) end
  end
  for i, x in ipairs(list("graves")) do local h = 26 + rnd(i, 80)*12; local l = (rnd(i, 81)-.5)*9
    C:loft({ {x+l, 304-h, 6}, {x+l*.9, 304-h+5, 9}, {x, 305, 9.4} }, STONE, { curve = .5, bias = .02, tex = function(u, v) return ((abs(u) < .13 and v > .2 and v < .72) or (abs(u) < .5 and abs(v-.38) < .05)) and -.26 or (S.fbm(u*3+i, v*6, 33, 2)-.5)*.3 end })
    for j = 0, 6 do C:ball(x + 14 + j*6, 303 - (j%2), 5, 2.6 + rnd(i, j)*1.6, S.COAT, { bias = -.12 }) end end
  for i, x in ipairs(list("barrels")) do for j = 0, (rnd(i, 3) > .5 and 1 or 0) do local px = x + j*27
    C:loft({ {px, 268, 10}, {px, 285, 13}, {px, 303, 10.6} }, S.WOOD, { bias = -.04, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.34 or (abs(sin(u*8)) < .16 and -.14 or 0) end }); C:loft({ {px-9, 268, 2.4}, {px+9, 268, 2.4} }, S.WOOD, { bias = .06 }) end
    if rnd(i, 4) > .4 then C:loft({ {x-20, 284, 4}, {x-21, 293, 9}, {x-20, 303, 10} }, S.LINEN, { bias = -.2, fold = { 2, .3, i } }) end end
  for i, x in ipairs(list("pews")) do block(x-34, 286, x+34, 289, S.WOOD, -.02); block(x-34, 262, x+34, 270, S.WOOD, -.1); for _, d in ipairs({ -32, 0, 32 }) do C:limb(x+d, 262, x+d, 303, 2.2, 2.4, S.WOOD, { bias = -.06 }) end end
  for i, x in ipairs(list("candles")) do C:limb(x, 262, x, 300, 1.4, 1.4, S.IRON); C:limb(x-8, 302, x+8, 302, 1.6, 1.6, S.IRON); C:limb(x-10, 262, x+10, 262, 1.2, 1.2, S.IRON); candle(x-9, 260, 7); candle(x, 260, 11); candle(x+9, 260, 5) end
  for _, q in ipairs(list("cages")) do local x, y = q[1], q[2]
    for yy = 34, y, 4 do C:ball(x, yy, (yy//4)%2 == 0 and 1.7 or 1, 2.6, S.IRON, { bias = -.05 }) end
    hole(x-10, x+10, y+6, y+46); skull(x-2, y+34, 1); C:limb(x-6, y+43, x+7, y+42, 1.2, 1, S.BONE, { bias = -.15 })
    for k = -2, 2 do C:limb(x+k*5, y+6, x+k*5.6, y+48, 1.1, 1.1, S.IRON, { bias = .05 }) end; C:limb(x-13, y+49, x+13, y+49, 2, 2, S.IRON); C:limb(x, y, x, y+7, 2, 11, S.IRON) end
  for _, q in ipairs(list("webs")) do web(q[1] + (q[4] == 1 and q[3] or 0), q[2], q[3], q[4] == 1) end
  for _, q in ipairs(list("cocoons")) do cocoon(q[1], q[2]) end
  for _, q in ipairs(list("eggs")) do eggs(q[1], q[2]) end
end

if KITCHEN or WAR or GLASS or GARDEN or FORGE or LIBRARY or CATHEDRAL or COURT then
  LARDER = dofile(ROOT .. (COURT and "/art/scripts/court.lua" or CATHEDRAL and "/art/scripts/cathedral.lua" or WAR and "/art/scripts/barracks.lua" or GLASS and "/art/scripts/mirrors.lua" or GARDEN and "/art/scripts/gardens.lua" or FORGE and "/art/scripts/forge.lua" or LIBRARY and "/art/scripts/library.lua" or "/art/scripts/larder.lua"))(S, C, STONE, W, LV, (GARDEN or FORGE or LIBRARY or CATHEDRAL or COURT) and all or list, rnd, kit, block, hole, line)
  growth, vine = LARDER.growth, LARDER.vine
end
-- old kitchen tiles from the floor up to a line, many are gone
local TILED = DECOR.tiles
local function tiled(stone) if not TILED then return stone end
  return function(x, y)
    if y < TILED or y > 304 then return stone(x, y) end
    local cx, cy = floor(x/13), floor((y-TILED)/13); if S.fbm(cx/5, cy/4, 61, 2) > .57 or S.hash(cx, cy, 62) > .93 then return stone(x, y) end
    local d = min(x - cx*13, cx*13+13-x, y-TILED-cy*13, cy*13+13-(y-TILED)); local e = min(1, d/1.6)
    return e*1.6 + (S.fbm(x/7, y/7, 63, 2)-.5)*.6, .74 + S.hash(cx, cy, 64)*.5, d < 1 and 0 or 9, .5 + S.fbm(x/9, y/12, 65, 3)*.5
  end end
if PART == "ground" then
  local stone = courses(200, 11, 17, 15, 34, W)
  local ledge = courses(230, 9, 12, 13, 26, W)
  local function ground(x, y)
    if y >= 304 then return .1 - min(.62, (y-304)*.0135) + (y < 307 and .26 or 0) end
    if IN and y < 32 + (S.fbm(x/19, 3, 7, 3)-.4)*18 then return -.42 + y*.004 end
  end
  paint(ground, stone, STONE, 0)
  local own = {}
  for _, r in ipairs(LV.solids) do if not GAPS[floor(r[1]+.5)] and r[2] < 304 and (r[2] > 32 or r[2] == 20) and r[3] < 900 then own[#own+1] = r end end
  for n, r in ipairs(own) do
    local x0, x1, y0, y1 = r[1], r[1]+r[3], r[2], r[2]+r[4]
    if r[3] <= 16 then -- a step of a stair: a worn edge on top, a dark joint to the higher one
      local function top(x) for _, q in ipairs(own) do if q[3] <= 16 and abs(q[1] - x) < 1 then return q[2] end end end
      local left, right = top(x0-r[3]) or 304, top(x1) or 304
      paint(function(x, y)
        if x < x0 or x >= x1 or y < y0 or y >= 304 then return end
        local b = .06 - (y-y0)*.0062
        if y < y0+2 then b = b + .3 elseif y < y0+4 then b = b - .16 end
        if left < y0 and x < x0+2 and y < y0+4 or right < y0 and x >= x1-2 and y < y0+4 then b = b - .3 end
        if y > y0+6 and (y-y0)%8 < 1 then b = b - .1 end
        return b
      end, ledge, STONE, 0, function(x, y) return y < y0+8 and ((x < x0+2 and left > y0) and -.7 or (x >= x1-2 and right > y0) and .7) or 0 end, x0-1, x1+1)
      if S.hash(n, 3, 8) > .55 then growth(floor(x0), floor(x1), y0, 30 + x0, .42) end
    elseif y0 < 32 then -- stone that hangs from the ceiling: a wall that broke off here
      paint(function(x, y)
        if x < x0 or x >= x1 or y < 24 then return end
        local e = min(x-x0, x1-1-x); local low = y1 - 9*S.fbm(x/7, x0, 34, 3)*(e < 8 and 1.6 or 1) + 2
        if y >= low then return end
        return -.38 + min(.34, (y-24)*.0022) - (y > low-6 and .2 or 0)
      end, ledge, STONE, 0, function(x) return (x < x0+5 and -.6 or 0) + (x >= x1-5 and .6 or 0) end, x0-1, x1+1)
      for k = 0, floor(r[3]/26) do vine(x0 + 6 + rnd(k, n+60)*(r[3]-12), y1-5, 8 + floor(rnd(k, n+61)^2*34), k+n) end
    elseif y1 < 300 then -- a bridge on piers. The piers stand further back
      local s = r[3] / max(1, floor(r[3]/118 + .5))
      for x = x0+s/2, x1-4, s do
        paint(function(px, y)
          if y < y1-2 or y >= 304 then return end
          local d, w = abs(px+.5-x), 11 + max(0, 16-(y-y1))^1.5*.42 + (y > 296 and 4 or 0)
          if d < w then return -.3 - (y-y1)*.0012 - (d > w-3 and .06 or 0) end
        end, ledge, STONE, 0, function(px) return (px-x)*.06 end, x-40, x+40)
      end
      paint(function(x, y)
        if x < x0 or x >= x1 or y < y0 then return end
        local e = min(x-x0, x1-1-x)
        if y >= y1 + (e < 10 and -5 or 0) - 4*S.fbm(x/8, x0, 36, 2) + 2 then return end
        return .12 + (y < y0+3 and .24 or 0) - (y-y0)*.02
      end, ledge, STONE, 0, function(x) return (x < x0+4 and -.6 or 0) + (x >= x1-4 and .6 or 0) end, x0-1, x1+1)
      growth(floor(x0), floor(x1), y0, 30 + x0, .5)
      for k = 0, floor(r[3]/90) do vine(x0 + 10 + rnd(k, n+70)*(r[3]-20), y1-2, 10 + floor(rnd(k, n+71)*26), k+n) end
    else
      local isTable = KITCHEN and r[4] <= 40 and r[4] >= 24 and r[3] >= 70 and n%3 ~= 0
      for _, x in ipairs(list("tables")) do if x == x0 then isTable = true end end
      if LIBRARY then LARDER.stands(floor(x0), floor(y0), floor(x1), 304, n*13, r[4] < 34 and 24 or 20); growth(floor(x0)+2, floor(x1)-2, y0, 30 + x0, .4)
      elseif isTable then LARDER.table(floor(x0), floor(y0), floor(r[3]), floor(r[4])) else
        local up, down = false, false -- another block leans on this side: no edge there
        for _, q in ipairs(own) do if q ~= r and q[2]+q[4] > 300 then
          if abs(q[1]+q[3]-x0) < 1 and q[2] <= y0 then up = true elseif abs(q[1]-x1) < 1 and q[2] <= y0 then down = true end end end
        paint(function(x, y) if x >= x0 and x < x1 and y >= y0 and y < 304 then return .1 + (y < y0+3 and .24 or 0) - (y-y0)*.007 end end, ledge, STONE, 0,
          function(x) return (x < x0+4 and not up and -.6 or 0) + (x > x1-5 and not down and .6 or 0) end, x0-1, x1+1)
        growth(floor(x0), floor(x1), y0, 30 + x0, .5) end
    end
  end
  for i, r in ipairs(LV.planks) do if not GAPS[floor(r[1]+.5)] then -- broken stone ledges with corbels
    local x0, x1, y0 = r[1], r[1]+r[3], r[2]
    paint(function(x, y)
      if x < x0-2 or x >= x1+2 or y < y0 then return end
      local e = min(x-x0+2, x1+2-x)
      local th = 9 + 12*S.fbm(x/9, i*7, 70, 3)*min(1, e/14) + (e < 26 and max(0, 15-abs(e-13)) or 0)
      if y < y0 + th then return .14 + (y < y0+3 and .25 or 0) - (y-y0)*.019 end
    end, ledge, STONE, 0, function(x) return (x < x0+3 and -.6 or 0) + (x > x1-4 and .6 or 0) end, x0-3, x1+3)
    growth(floor(x0), floor(x1), y0, 40+i, .56)
    vine(x0+8+rnd(i,1)*20, y0+8, 22 + floor(rnd(i,2)*26), i); vine(x1-10-rnd(i,3)*18, y0+8, 14 + floor(rnd(i,4)*26), i+5)
  end end
  if GARDEN or FORGE or LIBRARY or CATHEDRAL or COURT then LARDER.soil() end
  growth(0, W-1, 304, 77, IN and .47 or .62)
  if DECOR.slime then for i, q in ipairs(list("drains")) do -- green water spreads and runs over the edge
    C:loft({ {q[1]-26-rnd(i,101)*22, 305, 1.6}, {q[1]+26+rnd(i,102)*26, 305, 1.6} }, SLIME, { bias = .04, curve = .5 })
    for j = -2, 2 do local x, l = q[1] + j*10 + rnd(i, j+110)*7, 5 + rnd(i, j+120)^2*34; C:limb(x, 305, x + rnd(i, j+130)*2, 305+l, 1.5, 1, SLIME, { bias = .02 }); C:ball(x + 1, 305+l, 1.6, 2.2, SLIME, { bias = .1 }) end end end
  if IN then for i = 1, 34 do local x = rnd(i, 20)*W; vine(x, 30 + rnd(i,22)*6, 10 + floor(rnd(i, 21)^2*66), i) end end
  if KITCHEN then LARDER.plates() end
  for i = 1, floor(W/70) do -- rubble and bones
    local x = rnd(i, 30)*W
    if S.hash(i, 1, 33) > (NAME == "floor10" and .3 or .62) and IN then skull(x, 300, .8); C:limb(x+7, 302.6, x+15, 303, .9, .9, S.BONE, { bias = -.12 })
    else for j = 1, 3 do C:ball(x + j*5 - 8, 303 - (j%2), 2.5 + rnd(i*j,31)*2.4, 2 + rnd(i*j,32)*1.4, STONE, { bias = .06 }) end end
  end

elseif IN then
  local N = tonumber(NAME:match("%d+"))
  local stone = courses(299 + N, 13, 21, 20, 46, W)
  local wins = {}
  for _, x in ipairs(list("windows")) do wins[#wins+1] = { arch(x, 31, 74, 226), x } end
  for _, x in ipairs(list("glass")) do wins[#wins+1] = { arch(x, 24, 58, 226), x, true } end
  if GARDEN then for _, q in ipairs(all("glass")) do wins[#wins+1] = { LARDER.panes(q), q[1], true } end end
  local BR = DECOR.breach
  local function breach(x, y) -- a collapsed piece of wall
    if not BR then return 99 end
    local a, b = (x-BR[1])/82, (y-BR[2])/68
    return (sqrt(a*a + b*b) - 1 + (S.fbm(x/15, y/11, 90, 3)-.5)*.75 + (floor(y/9)%2)*.05) * 60
  end
  paint(function(x, y)
    if y >= 306 then return end
    local b, near = -.1 - abs(y-170)*.0009, 99
    for _, w in ipairs(wins) do local d, a = w[1](x, y); if d < 0 then return end; if d < near then near = d end end
    local d = breach(x, y); if d < 0 then return end
    if d < 7 then b = b + .14*(1-d/7) end
    if CRYPT then -- dark and wet below, a pale line where the water stops
      local line = WET + (S.fbm(x/26, 4, 17, 3)-.5)*5
      if y > line then b = b - .1 elseif y > line - 4 then b = b + .24 + (S.hash(x, y, 8)-.5)*.1 end
    end
    if KITCHEN then b = b - max(0, (110-y)*.0016) - S.fbm(x/60, y/40, 71, 3)*.16 + (TILED and y >= TILED and .04 or 0) end -- soot
    return b - max(0, (y-240)*.0022) - (y < 60 and (60-y)*.006 or 0)
  end, tiled(stone), STONE, 0)
  for _, w in ipairs(wins) do if not w[3] then -- trim, sill and tracery
    local cx = w[2]
    for i = 0, 12 do
      local a0, a1 = pi + i/13*pi + .02, pi + (i+1)/13*pi - .02
      C:loft({ {cx+cos(a0)*36, 105+sin(a0)*36, 5}, {cx+cos((a0+a1)/2)*36.6, 105+sin((a0+a1)/2)*36.6, 5.2}, {cx+cos(a1)*36, 105+sin(a1)*36, 5} }, STONE, { bias = -.02 + (rnd(i, cx)-.5)*.16, curve = .7 })
    end
    for y = 106, 214, 15 do for _, s in ipairs({ -1, 1 }) do C:loft({ {cx+s*36, y, 5}, {cx+s*36, y+14, 5} }, STONE, { bias = -.04 + (rnd(y, cx+s)-.5)*.18, curve = .7 }) end end
    C:loft({ {cx-44, 229, 5}, {cx+44, 229, 5} }, STONE, { bias = .06, curve = .8 })
    if rnd(cx, 5) > .3 then
      C:limb(cx, 116, cx, 224, 2.2, 2.4, STONE, { bias = -.02 }); C:ball(cx, 116, 3.6, 3, STONE)
      C:limb(cx, 114, cx-17, 96, 1.7, 1.7, STONE); C:limb(cx, 114, cx+17, 96, 1.7, 1.7, STONE)
    end
    growth(cx-40, cx+40, 225, cx, .5); vine(cx-36, 98, 60 + floor(rnd(cx,8)*60), cx); if rnd(cx, 9) > .5 then vine(cx+34, 90, 50, cx+3) end
  end end
  if BR then local x, y = BR[1], BR[2]; growth(x-72, x+68, y+64, 5, .4); vine(x-58, y-46, 70, 2); vine(x+62, y-30, 84, 4) end
  behind()
  -- pillars carry the torches
  for i, t in ipairs(LV.torches) do
    local x = t[1]
    local y = 40
    if KITCHEN then LARDER.hearth(x, t[2]); y = 999 end
    while y < 300 do
      local h = 15 + floor(rnd(floor(y), x)*7)
      C:loft({ {x, y, 14.5}, {x, min(300, y+h-1), 14.5} }, STONE, { bias = -.02 + (rnd(floor(y), x+1)-.5)*.16, curve = .93, tex = function(u, v)
        return (S.fbm(u*3 + x, (y+v*h)/5, 80, 3)-.5)*.34 - (v > .93 and .16 or 0) end })
      y = y + h
    end
    if not KITCHEN then for _, q in ipairs({ {54,20,6}, {62,17,4}, {290,18,5}, {299,21,6} }) do C:loft({ {x, q[1]-q[3], q[2]}, {x, q[1]+q[3], q[2]} }, STONE, { bias = .05, curve = .9, tex = function(u, v) return .16*(1-v) - .1 end }) end end
    if CRYPT then -- lime that ran down and set
      if WET < 300 then C:loft({ {x-14, WET, 1.6}, {x+14, WET, 1.6} }, LIME, { bias = -.06 }) end
      for j = 0, 5 do local px, l = x-12 + j*5 + rnd(i, j)*3, 8 + rnd(i, j+7)^2*46; C:limb(px, 66, px + rnd(j, i)*2-1, 66+l, 1.7, .6, LIME, { bias = -.16 }) end
    end
    if not KITCHEN and rnd(i, 60) > .4 then vine(x-12 + rnd(i,61)*22, 62, 50 + floor(rnd(i,62)*120), i+9) end
  end
  -- niches with the dead
  for _, x in ipairs(list("niches")) do
    local a = arch(x, 13, 252, 284)
    C:begin(); for yy = 246, 286 do for xx = x-20, x+20 do if a(xx, yy) < 0 then C:add(xx, yy, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = 0 })
    for i = 0, 6 do local r = pi + (i+.5)/7*pi; C:ball(x+cos(r)*15.5, 265+sin(r)*15.5, 3.6, 3.4, STONE, { bias = .02 }) end
    C:loft({ {x-18, 286, 3}, {x+18, 286, 3} }, STONE, { bias = .1 })
    skull(x-3, 276, .9); if rnd(x, 40) > .5 then candle(x+7, 283, 7) else skull(x+6, 278, .7) end
  end
  -- torn banner with the tower mark, over the Reliquary
  local function cloth(x, y, w, l, seed)
    C:limb(x-w-3, y, x+w+3, y, 1.4, 1.4, S.WOOD)
    C:loft({ {x, y+1, w}, {x-.6, y+l*.5, w*.97}, {x+1.2, y+l, w*.9} }, S.CAPE, { fold = { 2.6, .5, seed }, tear = .34, seed = seed, bias = -.12, curve = .4 })
  end
  local CX = floor(LV.chest_x)
  cloth(CX, 118, 19, 92, 2)
  C:rows(CX-9, 134, { "..g.g.g.g.g..", "..ggggggggg..", "...ggggggg...", "...gg.g.gg...", "...ggggggg...", "...gg.g.gg...", "...ggggggg...", "...ggg.ggg...", "...gg...gg...", "..ggg...ggg..", ".gggg...gggg.", "", "..g.......g..", "....g.g.g...." }, { g = { S.GOLD, .62 } })
  for _, q in ipairs(list("banners")) do cloth(q[1], q[2], q[3], q[4], q[5])
    if CRYPT then C:rows(q[1]-6, q[2]+26, { ".....gg.....", "....gggg....", "...gggggg...", "...gggggg...", "..gggggggg..", "..gggggggg..", ".gggggggggg.", "gggggggggggg", "............", ".....gg....." }, { g = { S.LINEN, .5 } }) end end -- the bell of the drowned monks
  for _, q in ipairs(list("chains")) do -- chains
    for y = 34, q[2], 4 do C:ball(q[1], y, (y//4)%2 == 0 and 1.8 or 1, 2.6, S.IRON, { bias = -.05 }) end
    C:limb(q[1], q[2], q[1]+3, q[2]+4, 1.2, 1, S.IRON); C:limb(q[1]+3, q[2]+4, q[1]+5, q[2], 1, .6, S.IRON)
  end
  front()
end

local img, nor = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
for k in pairs(C.R) do if GAPS[k % W + X0] then C.R[k] = nil end end
C:render(img, nor, 0, 0, { noline = true })
local out = NAME .. "_" .. PART
img:saveAs(ROOT .. "/assets/sprites/" .. out .. ".png"); nor:saveAs(ROOT .. "/assets/sprites/" .. out .. "_n.png")
local s = Sprite(W, H); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. out .. ".aseprite")
print(out)
