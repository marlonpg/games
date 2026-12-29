-- What stands and hangs in the Broken Barracks (floors 31 to 40). Used by level.lua.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local skull, candle = kit.skull, kit.candle
local SNOW = S.ramp("#2a303e", "#4a5366", "#727d92", "#9ca7b8", "#c6cfda", "#eaf0f4")
local COAT = S.ramp("#0c0d13", "#171a24", "#262b3a", "#3a4154", "#545d70", "#747e8f")
local EARTH = S.ramp("#0c0908", "#1a1411", "#2b221c", "#403329", "#594839", "#75604c")
local GORE = S.ramp("#14060a", "#24090c", "#390e11", "#531717")
local PAINT = S.ramp("#1a1512", "#33291f", "#554331", "#7b6247", "#a08462", "#c4a981")
local NIGHT = S.ramp("#0a0d16", "#131a28", "#1f2a3d", "#2f3e56", "#455775", "#627694")
local K = {}
local function keg(x, y, r, b) r = r or 1
  C:loft({ {x, y-25*r, 7.4*r}, {x, y-13*r, 9.8*r}, {x, y-1, 7.8*r} }, S.WOOD, { bias = b or 0, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.34 or (abs(sin(u*8)) < .16 and -.14 or 0) end }); C:loft({ {x-7*r, y-25*r, 1.8*r}, {x+7*r, y-25*r, 1.8*r} }, S.WOOD, { bias = .1 + (b or 0) })
  C:rows(floor(x)-2, floor(y-16*r), { "g...g", ".g.g.", "..g..", ".g.g.", "g...g" }, { g = { S.BLOOD, .3 } })
end
local function arrow(x, y, a, l, b) local x1, y1 = x + cos(a)*l, y + sin(a)*l; C:limb(x, y, x1, y1, .8, .7, S.WOOD, { bias = (b or 0) + .1 }); for i = 0, 2 do C:limb(x1 - cos(a)*i*1.4, y1 - sin(a)*i*1.4, x1 - cos(a)*i*1.4 - sin(a)*2 + cos(a)*2, y1 - sin(a)*i*1.4 + cos(a)*2 + sin(a)*2, .6, .4, i == 1 and S.BLOOD or S.LINEN, { bias = b }) end end
-- outside: night, snow clouds, a piece of the wall far away
local function outside(inside, x0, x1, y0, y1)
  for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do if inside(x, y) then
    local n = S.fbm(x/46, y/22, 12, 4); local far = y > 214 + S.fbm(x/14, 2, 9, 3)*30 - ((x//19)%3 == 0 and 8 or 0)
    C:dot(x, y, NIGHT, { flat = true, glow = far and .06 or .12 + n*.62 + (y1-y)*.0006 }) end end end
  for i = 0, floor((x1-x0)*(y1-y0)/210) do local x, y = x0 + rnd(i, x0)*(x1-x0), y0 + rnd(i, x0+1)*(y1-y0); if inside(x, y) then C:dot(x, y, SNOW, { flat = true, glow = .4 + rnd(i, 3)*.5 }) end end
end
local function gap(x, y, rx, ry) -- a hole that a stone from outside made
  local function inside(px, py) local a, b = (px-x)/rx, (py-y)/ry; return sqrt(a*a + b*b) + (S.fbm(px/13, py/10, 90+x%7, 3)-.5)*.7 + (floor(py/9)%2)*.05 < 1 end
  outside(inside, x-rx*1.4, x+rx*1.4, max(40, y-ry*1.4), min(303, y+ry*1.4))
  for k = 0, 34 do local a = k/35*2*pi; for r = 1.45, .6, -.02 do local px, py = x+cos(a)*rx*r, y+sin(a)*ry*r; if inside(px, py) and py > 44 and py < 300 then C:ball(px + cos(a)*4, py + sin(a)*4, 6 + rnd(k, x)*3, 5 + rnd(k, x+1)*2, STONE, { bias = -.08 + rnd(k, 7)*.16 }); if sin(a) > .35 then C:ball(px + cos(a)*2, py + sin(a)*2 - 4, 6, 2.4, SNOW, { bias = -.14 }) end; break end end end
  for k = 0, 11 do local px = x - rx + rnd(k, x+4)*rx*2.2; C:ball(px, 302 - rnd(k, x+5)*5, 4 + rnd(k, 3)*6, 3 + rnd(k, 4)*4, STONE, { bias = .04 }) end
  for k = 0, 8 do local px = x - rx*.8 + rnd(k, x+6)*rx*1.6; C:ball(px, 303, 9 + rnd(k, 5)*8, 3.4, SNOW, { bias = -.2 }) end
end
function K.behind()
  for _, x in ipairs(list("gate")) do -- the great gate. One wing hangs, the other lies outside
    local function inside(px, py) local dx = abs(px-x); return py > 130 and (py > 176 and dx < 46 or dx*dx + (py-176)^2 < 46*46) end
    outside(inside, x-46, x+46, 130, 303)
    for k = 0, 12 do local a = pi + (k+.5)/13*pi; C:ball(x+cos(a)*52, 176+sin(a)*52, 7, 6.4, STONE, { bias = (rnd(k, x)-.5)*.16 }) end; for _, s in ipairs({ -1, 1 }) do for y = 180, 292, 15 do C:limb(x+s*52, y, x+s*52, y+12, 6.4, 6.4, STONE, { bias = (rnd(y, x+s)-.5)*.16 }) end end
    for k = 0, 4 do local px = x-44 + k*8; local top = 176 - sqrt(max(0, 45^2 - (px+4-x)^2)); local bot = k > 2 and 250 + rnd(k, 8)*40 or 303; C:loft({ {px+4+k*1.4, top+3, 4.4}, {px+4+k*3, bot, 4.4} }, S.WOOD, { bias = -.12 + rnd(k, x)*.1, curve = .5, tear = k > 2 and .08 or 0, seed = k }) end
    for _, y in ipairs({ 196, 262 }) do C:limb(x-44, y, x-10, y+7, 2.6, 2.4, S.IRON, { bias = .04 }) end
    for k = 0, 9 do C:ball(x-40 + rnd(k, 31)*90, 303, 10 + rnd(k, 32)*8, 3.6, SNOW, { bias = -.16 }) end
    for k = 0, 5 do arrow(x-34 + k*6, 200 + rnd(k, 33)*70, -2.6 + rnd(k, 34)*.4, 15, -.06) end
  end
  for _, q in ipairs(list("holes")) do gap(q[1], q[2], q[3], q[3]*.8) end
  for _, x in ipairs(list("portrait")) do -- he had himself painted. Somebody has cut out the face
    block(x-30, 94, x+30, 186, S.GOLD, -.34); block(x-25, 99, x+25, 181, PAINT, -.3)
    C:loft({ {x, 134, 6}, {x, 146, 17}, {x+1, 166, 19}, {x, 181, 20} }, COAT, { bias = -.02, tex = function(u, v) return abs(u) < .1 and .2 or 0 end }); for k = 0, 3 do C:ball(x+2, 146+k*8, 1.3, 1.3, S.GOLD, {}) end; C:limb(x-17, 146, x-22, 174, 4, 3, COAT); C:limb(x+17, 146, x+20, 172, 4, 3, COAT); C:ball(x-15, 142, 6, 3, S.GOLD, { bias = -.1 }); C:ball(x+15, 142, 6, 3, S.GOLD, { bias = -.1 })
    C:begin(); for yy = 108, 135 do for xx = x-12, x+12 do if ((xx-x)/10)^2 + ((yy-121)/13)^2 + (S.fbm(xx/4, yy/4, 3, 2)-.5)*.7 < 1 then C:add(xx, yy, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = .8 }); C:limb(x+6, 130, x+10, 141, 1.6, .5, PAINT, { bias = .16 })
  end
  for i, q in ipairs(list("earth")) do local x, w = q[1], q[2] -- the wall is open here, they dug behind it
    C:begin(); for xx = x, x+w do local t = (xx-x)/w; local top = 150 + 60*(1 - sin(t*pi)^.6) + S.fbm(xx/11, i, 5, 3)*30; for y = floor(top), 303 do local d = y-top; C:add(xx, y, (t-.5)*.6, d < 5 and .6 or -.1, .7, (S.fbm(xx/8, y/7, 9, 3)-.5)*.6 - .1) end end; C:finish(EARTH, { bias = -.12 })
    for k = 0, floor(w/9) do local px = x+8 + rnd(k, x)*(w-16); C:ball(px, 214 + rnd(k, x+1)*80, 2 + rnd(k, 2)*4, 2 + rnd(k, 3)*3, STONE, { bias = .02 }) end; for k = 0, 2 do local px = x+20 + rnd(k, x+7)*(w-40); C:limb(px, 212 + k*20, px+9, 226 + k*20, 1.2, .6, S.WOOD, { bias = -.1 }) end
    if rnd(i, 71) > .4 then skull(x + w*.6, 270, .9, nil, -.1) end
  end
  for _, q in ipairs(list("tally")) do local x, y = q[1], q[2] -- days, scratched in the wall
    for r = 0, 3 do for g = 0, 4 do local px, py = x-38 + g*16, y + r*13; for k = 0, 3 do line(px + k*3, py + rnd(k, g)*2, px + k*3 + rnd(k, r) - .5, py + 8, .5, S.LINEN) end; if not (r == 3 and g > 2) then line(px-2, py+7, px+11, py+1, .5, S.LINEN) end; if r == 3 and g == 3 then break end end end
  end
  for _, q in ipairs(list("shafts")) do local x, w = q[1], q[2] -- slits high in the wall, where the bolts come from
    for px = x+24, x+w-20, 58 do local free = true; for _, k in ipairs(list("windows")) do local v = type(k) == "number" and k or k[1]; if abs(v-px) < 58 then free = false end end; for _, k in ipairs(list("breach")) do local v = type(k) == "number" and k or k[1]; if abs(v-px) < 112 then free = false end end; if free then hole(px-3, px+3, 50, 78); C:limb(px-8, 48, px+8, 48, 3, 3, STONE, { bias = .08 }); for _, s in ipairs({ -1, 1 }) do C:limb(px+s*7, 52, px+s*7, 78, 2.8, 2.8, STONE, { bias = .02 }) end; C:limb(px-9, 82, px+9, 82, 2.6, 2.6, STONE, { bias = .1 }) end end
    for k = 0, floor(w/19) do local px = x + 6 + rnd(k, x+9)*(w-12); arrow(px, 304, -pi/2 + (rnd(k, x+10)-.5)*.7, 11 + rnd(k, x+11)*7) end
    for k = 0, floor(w/60) do local px, py = x + rnd(k, x+12)*w, 130 + rnd(k, x+13)*120; arrow(px, py, -pi/2 - .5 + rnd(k, 4), 13, -.12) end
  end
  for i, x in ipairs(list("targets")) do -- straw men for the archers. One is not of straw
    C:limb(x, 236, x, 303, 2, 2.2, S.WOOD, { bias = -.04 }); C:limb(x-17, 251, x+17, 249, 1.7, 1.7, S.WOOD, {})
    if i % 3 == 2 then C:loft({ {x, 248, 6}, {x, 258, 8}, {x+1, 274, 6}, {x, 292, 8} }, COAT, { bias = -.02, fold = { 2.4, .5, i }, tear = .3, seed = i }); skull(x+1, 240, 1)
    else C:loft({ {x, 246, 6}, {x, 256, 10}, {x, 276, 9}, {x, 284, 6} }, S.LINEN, { bias = -.22, tex = function(u, v) return (S.fbm(u*9, v*3, i, 2)-.5)*.6 - (abs(v-.6) < .05 and .3 or 0) end }); C:ball(x, 238, 6, 6.4, S.LINEN, { bias = -.2, tex = function(u, v) return (S.fbm(u*7, v*3, i, 2)-.5)*.5 end }) end
    C:ball(x, 262, 5, 5, S.BLOOD, { bias = -.1 }); C:ball(x, 262, 3, 3, S.LINEN, { bias = -.1 }); C:ball(x, 262, 1.2, 1.2, S.BLOOD, {})
    for k = 0, 3 do arrow(x-3 + rnd(k, x)*8, 246 + rnd(k, x+1)*32, -.5 + rnd(k, x+2)*.8 + (k%2)*pi, 13) end
  end
  for i, q in ipairs(list("curtains")) do local x, y = q[1], q[2]; C:limb(x-34, y, x+34, y, 1.3, 1.3, S.IRON); for k = 0, 2 do C:loft({ {x-24+k*22, y+2, 11}, {x-24+k*22, y+70, 11.6}, {x-23+k*22, y+128+rnd(k, x)*30, 10} }, S.LINEN, { bias = -.3, fold = { 3, .55, i+k }, tear = .16, seed = k+i, tex = function(u, v) return S.fbm(u*2+k, v*6, i, 3) > .62 and v > .4 and -.3 or 0 end }) end end
end
function K.front()
  for i, x in ipairs(list("props")) do -- timber that holds the mine
    for _, s in ipairs({ -1, 1 }) do C:loft({ {x+s*30, 62, 5}, {x+s*32, 303, 5.6} }, S.WOOD, { bias = -.06, curve = .6, tex = function(u, v) return (S.fbm(u*2, v*22, i, 2)-.5)*.4 end }) end; C:loft({ {x-44, 58, 6}, {x, 60 + rnd(i, 3)*5, 6}, {x+44, 58, 6} }, S.WOOD, { bias = -.02, curve = .6 }); C:limb(x-28, 98, x-8, 66, 2.6, 2.6, S.WOOD, { bias = -.1 }); C:limb(x+28, 98, x+8, 66, 2.6, 2.6, S.WOOD, { bias = -.1 })
  end
  for i, q in ipairs(list("orders")) do local x, y = q[1], q[2] -- "Nobody leaves." On every floor, and with more nails each time
    block(x-13, y, x+13, y+34, S.LINEN, -.06); for k = 0, 1 do line(x-9, y+7 + k*4, x+9 - rnd(k, 5)*4, y+7 + k*4, .3, S.COAT) end; for k = 0, 2 do line(x-8, y+17+k*.7, x+8, y+16.6+k*.7, .2, S.BLOOD) end; C:ball(x+7, y+28, 2.8, 2.8, S.BLOOD, { bias = .1 }); for k = 0, 3 do C:ball(x-11 + (k%2)*22, y+2 + (k//2)*30, 1.4, 1.4, S.IRON, { bias = .3 }) end
    if i % 2 == 0 then C:limb(x+1, y+13, x+13, y+5, 1.5, 1.2, S.WOOD, { bias = .1 }); C:limb(x+1, y+13, x-2, y+15, 1.6, .5, S.STEEL) end
  end
  for i, q in ipairs(list("kegs")) do local x, n = q[1], q[2]; for k = 0, n-1 do local up = k > 1 and k % 2 == 0; if k == 2 then keg(x+11, 278, 1, -.04) else keg(x + (k > 2 and k-1 or k)*22, 303, 1.02, -.04) end end; for k = 0, 9 do C:dot(x + rnd(k, x)*n*20, 303, S.DARK, { flat = true, glow = .4 }) end end
  for i, q in ipairs(list("drums")) do local x = q[1]
    C:loft({ {x-1, 272, 17}, {x, 286, 18}, {x+1, 303, 17} }, S.CAPE, { bias = -.06, curve = .95, tex = function(u, v) return (v < .13 or v > .87) and .24 or (abs((u*3 + v*3) % 2 - 1) < .14 and .3 or 0) end }); C:ball(x-1, 271, 16.6, 3.6, S.LINEN, { bias = -.1 }); if q[2] == 1 then C:blade(x+2, 271, .5, -7, 7, function(f) return -abs(1.6*cos(f)), abs(1.4*cos(f)) end, function() return 0, 0 end, S.DARK) else C:limb(x-10, 268, x+9, 266, 1.1, 1, S.WOOD, { bias = .1 }) end
  end
  for i, q in ipairs(list("picks")) do local x = q[1]; C:limb(x-9, 303, x+4, 254, 1.6, 1.6, S.WOOD, { bias = .04 }); C:limb(x-9, 256, x+4, 253, 1.8, 2.2, S.IRON); C:limb(x+4, 253, x+17, 260, 2.2, .8, S.IRON); C:loft({ {x+22, 290, 6}, {x+22, 303, 5} }, S.WOOD, { bias = -.1 }) end
  for i, x in ipairs(list("buckets")) do C:loft({ {x, 290, 7}, {x, 303, 5.4} }, S.WOOD, { bias = -.06, tex = function(u, v) return abs(v-.3) < .1 and -.3 or 0 end }); C:limb(x-6, 290, x+6, 290, 1.4, 1.4, GORE, { bias = .2 }); C:loft({ {x+13, 299, 2}, {x+20, 302, 4} }, S.LINEN, { bias = -.24 }); C:ball(x+18, 302, 2.6, 1.2, GORE, { bias = .1 }) end
  for i, q in ipairs(list("ladders")) do local x = q[1]; for _, s in ipairs({ -6, 6 }) do C:limb(x+s, 303, x+s+26, 96, 1.7, 1.5, S.WOOD, { bias = -.02 }) end; for k = 1, 12 do local t = k/13; if rnd(k, x) > .16 then C:limb(x-6+26*t, 303-207*t, x+6+26*t, 303-207*t, 1.2, 1.2, S.WOOD, { bias = .06 }) end end end
  for _, q in ipairs(list("bones")) do for k = 0, floor(q[2]/7) do local px, y = q[1] + rnd(k, q[1])*q[2], 302 - rnd(k, q[1]+2)*3; if rnd(k, q[1]+3) > .74 then skull(px, y-2, .82, nil, -.12) elseif rnd(k, q[1]+3) > .5 then arrow(px, y, -.3 - rnd(k, 6)*.5, 12) else C:limb(px, y, px+9, y-1, 1.3, 1.1, S.BONE, { bias = -.14 }) end end end
end
-- snow that blew in, instead of moss. Icicles and torn rope instead of vines
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/21, seed, 60, 3); if n > 1.03 - dens then local k = min(1, (n - 1.03 + dens)*5); C:ball(x, y + .6, 2.4, 1 + k*2.2, SNOW, { bias = -.24 + S.hash(x, 2, seed)*.1, shadow = .4 }); if S.hash(x, 5, seed) > .93 then local l = 3 + S.hash(x, 6, seed)^2*12; C:limb(x, y+1, x, y+1+l, 1.1, .3, SNOW, { bias = -.16, shadow = .3 }) end end end
end
function K.vine(x, y, len, seed)
  if S.hash(seed, 3, 6) > .55 then for k = 0, 3 do local l = len*(.2 + S.hash(seed, k, 9)*.36); C:limb(x + k*3 - 4, y-2, x + k*3 - 4, y + l, 1.4, .3, SNOW, { bias = -.26, shadow = .3 }) end
  elseif S.hash(seed, 3, 6) > .25 then C:limb(x, y, x + 2, y+len, .7, .6, S.WOOD, { bias = -.12 }) else for i = 0, len, 4 do C:ball(x, y+i, (i//4)%2 == 0 and 1.4 or .8, 2.2, S.IRON, { bias = -.1 }) end end
end
return K
end
