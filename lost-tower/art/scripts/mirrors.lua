-- What stands and hangs in the Hall of Mirrors (floors 41 to 50). Used by level.lua.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local skull, candle = kit.skull, kit.candle
local VELVET = S.ramp("#0d0509", "#1b0911", "#2f101b", "#491a27", "#642736", "#823a47", "#a0555c")
local PLUM = S.ramp("#0b080f", "#17101e", "#281b33", "#3d2a4b", "#554064", "#715b7e", "#93809b")
local GILT = S.ramp("#120c08", "#22170e", "#392717", "#563d21", "#785a30", "#9d7c49", "#c5a873")
local WOOD = S.ramp("#0b0708", "#160e0e", "#251817", "#392621", "#51382e", "#6d4f3f", "#8c6b56")
local CHINA = S.ramp("#23222b", "#3e3d49", "#605e6a", "#84818a", "#a8a4a7", "#c9c4c1", "#e6e0d8")
local GLASS = S.ramp("#111a24", "#1d2c3a", "#31475a", "#4d6a7d", "#7797a6", "#abc6cd", "#eaf6f6")
local PAINT = S.ramp("#120e10", "#221a1a", "#3a2c28", "#57423a", "#786050", "#9c836c")
local DUST = S.ramp("#1c1920", "#2f2b34", "#48434c", "#645e65", "#857d80")
local K = {}
local function mask(x, y, r, i, b) -- porcelain faces. No two are alike, and none has eyes
  C:ball(x, y, 6.4*r, 8.2*r, CHINA, { bias = (b or 0), tex = function(u, v) return S.fbm(u*2 + i, v*3, 4, 3) > .66 and -.24 or 0 end })
  local sad = i % 3
  for _, s in ipairs({ -1, 1 }) do C:ball(x + s*2.6*r, y - 1.4*r, 1.7*r, 1.1*r, S.DARK, { rot = s*(sad == 0 and .4 or -.3) }) end
  if sad == 0 then C:limb(x-2.4*r, y+4.6*r, x, y+3.8*r, .7, .7, S.DARK); C:limb(x, y+3.8*r, x+2.4*r, y+4.6*r, .7, .7, S.DARK) elseif sad == 1 then C:limb(x-2.6*r, y+3.4*r, x, y+4.8*r, .8, .8, S.DARK); C:limb(x, y+4.8*r, x+2.6*r, y+3.4*r, .8, .8, S.DARK) else C:ball(x, y+4.2*r, 1.6*r, 2*r, S.DARK) end
  if i % 4 == 1 then C:limb(x+1, y-8*r, x+3, y-1, .5, .4, S.DARK); C:limb(x+3, y-1, x+1.6, y+6*r, .4, .4, S.DARK) end
  if i % 4 == 3 then C:limb(x-2.6*r, y+.4, x-3*r, y+5*r, .6, .5, S.BLOOD, { bias = -.1 }) end
end
local function chair(x, s, fallen)
  if fallen then C:limb(x-14, 301, x+6, 299, 1.6, 1.6, GILT); C:limb(x+6, 299, x+10, 280, 1.4, 1.4, GILT); C:limb(x+6, 302, x+20, 301, 1.4, 1.4, GILT); C:loft({ {x+5, 300, 5}, {x+9, 284, 5} }, VELVET, { bias = -.02 }); return end
  C:limb(x-s*8, 303, x-s*8, 250, 1.7, 1.5, GILT, { bias = -.04 }); C:limb(x-s*5, 303, x-s*6, 284, 1.4, 1.4, GILT, { bias = -.16 }); C:limb(x+s*8, 303, x+s*7, 284, 1.6, 1.6, GILT)
  C:loft({ {x-s*7, 256, 3}, {x-s*7, 266, 4}, {x-s*6, 279, 3.4} }, VELVET, { bias = -.06 }); C:ball(x-s*8, 249, 3, 3, GILT, { bias = .08 }); C:loft({ {x-s*9, 283, 3.4}, {x+s*9, 283, 3.4} }, VELVET, { bias = .06, tex = function(u, v) return sin(v*30)*.08 end })
end
local function chandelier(x, y) -- most of the candles are long out
  C:limb(x, 44, x, y-14, .8, .8, S.IRON, { tex = function(t) return floor(t*24)%2 == 0 and .2 or -.1 end }); C:ball(x, y-12, 3.4, 4, GILT, { bias = .04 }); C:limb(x, y-10, x, y+10, 2.2, 2.8, GILT); C:ball(x, y+13, 5, 4.6, GILT, { bias = .06 })
  for q = -3, 3 do if q ~= 0 then local ex, ey = x + q*11, y + 2 + abs(q)*1.6; C:limb(x + (q > 0 and 2 or -2), y+9, x + q*7, y+13 - abs(q), 1.2, 1.1, GILT); C:limb(x + q*7, y+13 - abs(q), ex, ey+3, 1.1, 1, GILT); C:ball(ex, ey+3, 3, 1.3, GILT, { bias = .1 })
    if (q + floor(x)) % 3 == 0 then candle(ex, ey+2, 5) else C:limb(ex, ey+2, ex, ey - 2, 1.3, 1.2, S.LINEN, { bias = -.16 }) end
    for k = 0, 2 + abs(q)%2 do C:ball(ex + (k%2)*.6, ey + 7 + k*3.4, 1.1, 1.7, GLASS, { bias = -.02 + rnd(k, floor(ex))*.2 }) end end end
  for q = 0, 6 do local t = (q+.5)/7; local xx = x-33 + 66*t; C:ball(xx, y + 18 + sin(t*pi)*9, 1, 1.6, GLASS, { bias = rnd(q, floor(x))*.16 }) end
  C:limb(x+20, y+16, x+27, y+46, .3, .3, DUST, { bias = -.1 }); C:limb(x-8, y+22, x-5, y+38, .3, .3, DUST, { bias = -.1 })
end
local function statue(x, how) -- the guests who waited too long. Under the marble somebody holds up his arms
  block(x-17, 283, x+17, 303, STONE, .02); block(x-20, 279, x+20, 285, STONE, .12)
  C:loft({ {x, 278, 12}, {x+1, 262, 9}, {x, 244, 7}, {x-1, 230, 8.4}, {x, 219, 6} }, CHINA, { bias = -.2, fold = { 3.4, .5, x*.1 }, tex = function(u, v) return S.fbm(u*2, v*5, 8, 3) > .62 and -.2 or 0 end })
  if how == 1 then C:limb(x-7, 223, x-16, 206, 3, 2.4, CHINA, { bias = -.2 }); C:limb(x-16, 206, x-8, 192, 2.4, 1.8, CHINA, { bias = -.16 }); C:limb(x+6, 223, x+15, 240, 3, 2.2, CHINA, { bias = -.16 }); C:ball(x+1, 210, 5.4, 6.6, CHINA, { bias = -.12 })
  else C:limb(x-6, 223, x-10, 240, 3, 2.2, CHINA, { bias = -.22 }); C:limb(x+6, 223, x+11, 210, 3, 2.2, CHINA, { bias = -.16 }); C:limb(x+11, 210, x+4, 204, 2.2, 1.8, CHINA, { bias = -.12 }); C:ball(x, 209, 5.4, 6.4, CHINA, { bias = -.16 }); C:ball(x-1, 208, 5.6, 6, CHINA, { bias = -.1, tex = function(u, v) return u > .3 and -.3 or 0 end }) end
  if how == 0 then C:limb(x-9, 214, x+8, 218, .5, .5, S.DARK) end
end
function K.behind()
  -- dark panels with a gilded edge along the whole wall
  for x0 = 40, W-60, 96 do local free = true
    for _, n in ipairs({ "windows", "breach", "banners" }) do for _, q in ipairs(list(n)) do local v = type(q) == "number" and q or q[1]; if v > x0-60 and v < x0+140 then free = false end end end
    if free then for _, y in ipairs({ 222, 296 }) do line(x0+8, y, x0+88, y, .34, GILT) end; line(x0+8, 222, x0+8, 296, .34, GILT); line(x0+88, 222, x0+88, 296, .34, GILT)
      C:begin(); for y = 224, 294 do for x = x0+10, x0+86 do C:add(x, y, 0, 0, 1, -.1 + (S.fbm(x/16, y/5, x0, 3)-.5)*.22) end end; C:finish(WOOD, { bias = -.12, shadow = 0 }) end end
  for i, q in ipairs(list("portraits")) do local x, y = q[1], q[2] -- everybody here is painted from behind, or without a face
    local w, h = 17 + (i%3)*4, 24 + (i%2)*6; block(x-w-4, y-h-4, x+w+4, y+h+4, GILT, -.16); block(x-w, y-h, x+w, y+h, PAINT, -.26)
    C:loft({ {x, y-2, 5}, {x, y+7, 11}, {x+1, y+h-1, w-3} }, i%2 == 0 and VELVET or PLUM, { bias = -.06, curve = .8 }); C:ball(x, y-9, 6, 7.4, CHINA, { bias = -.24 }); if i%2 == 0 then C:ball(x, y-11, 7, 7, WOOD, { bias = .06 }) else C:ball(x-1, y-14, 6.6, 4, WOOD, { bias = .06 }) end
    for s = -1, 1, 2 do C:ball(x+s*(w+3), y-h-3, 3.4, 3.4, GILT, { bias = .06 }); C:ball(x+s*(w+3), y+h+3, 3.4, 3.4, GILT, { bias = -.02 }) end; C:limb(x, y-h-6, x, y-h-18, .4, .4, S.IRON)
    if i%4 == 3 then for k = 0, 2 do line(x-6+k*5, y-16, x-1+k*5, y+8, .5, S.LINEN) end end
  end
  for i, q in ipairs(list("masks")) do local x, y = q[1], q[2]; for r = 0, 2 do for k = 0, 2 + r%2 do local mx, my = x - 24 + k*20 - (r%2)*8 + rnd(k, r+i)*4, y + r*25 + rnd(r, k)*5; if rnd(k*3+r, i+5) > .14 then C:limb(mx, my-9, mx, my-15, .4, .4, S.IRON); mask(mx, my, .92 + rnd(k, r)*.24, floor(rnd(k+r*5, i)*60), -.16) else C:ball(mx, my-9, 1.2, 1.2, S.IRON) end end end end
  for i, x in ipairs(list("coats")) do -- the coats of the guests. They never came to fetch them
    C:limb(x-40, 212, x+40, 212, 1.6, 1.6, GILT, { bias = -.04 }); for _, s in ipairs({ -40, 40 }) do C:limb(x+s, 303, x+s, 208, 2, 1.8, WOOD, { bias = .1 }); C:ball(x+s, 206, 2.8, 2.8, GILT) end
    for k = 0, 5 do local cx = x-33 + k*13; local l = 54 + rnd(k, x)*18; local r = ({ VELVET, PLUM, S.COAT, S.HOOD, DUST })[1 + floor(rnd(k, x+1)*4.99)]; C:limb(cx, 209, cx, 214, .5, .5, S.IRON); C:loft({ {cx, 214, 3}, {cx, 220, 8}, {cx+rnd(k, 5)*2, 214+l*.6, 7.6}, {cx, 214+l, 9} }, r, { bias = -.12, fold = { 2.6, .5, k+i }, tear = .1 + rnd(k, 3)*.16, seed = k }); if k%3 == 1 then C:ball(cx+1, 217, 7, 3.4, DUST, { bias = .1, tex = function(u, v) return sin(u*20 + v*9)*.2 end }) end end
    C:loft({ {x-50, 296, 3}, {x-44, 303, 5} }, S.BOOT, {}); C:limb(x+48, 303, x+46, 262, 1.1, 1, WOOD, { bias = .2 }); C:ball(x+46, 260, 2.2, 2, GILT)
  end
  for i, q in ipairs(list("tables")) do local x, w = q[1], q[2] -- a long table, laid for many
    for px = x + 12, x + w - 10, 22 do local s = floor(px/22) % 2 == 0 and 1 or -1; if rnd(floor(px), 3) > .2 then chair(px, s) end end
  end
end
function K.front()
  for i, x in ipairs(list("statues")) do statue(x[1], x[2]) end
  for i, q in ipairs(list("tables")) do local x, w = q[1], q[2]
    C:loft({ {x, 268, 3}, {x+w, 268, 3} }, S.LINEN, { bias = -.24, ref = 1 })
    C:begin(); for xx = x-3, x+w+3 do local hang = 12 + S.fbm(xx/9, i, 4, 2)*13; for y = 268, 268 + floor(hang) do local f = sin(xx*.42 + sin(xx*.09)*3); C:add(xx, y, f*.5, .1, .8, f*.12 + (S.fbm(xx/6, y/5, 7, 2) > .64 and -.2 or 0)) end end; C:finish(S.LINEN, { bias = -.3 })
    for px = x+6, x+w-4, w-10 do C:limb(px, 284, px, 303, 2.8, 2, WOOD, { bias = .08 }) end
    for px = x+12, x+w-8, 17 do local r = floor(rnd(px, 4)*5); if r == 0 then C:limb(px, 266, px, 258, .8, .8, GLASS); C:loft({ {px, 259, 1.4}, {px, 253, 3} }, GLASS, { bias = .06 }) elseif r == 1 then candle(px, 266, 9) elseif r == 2 then C:ball(px, 266, 6, 1.6, CHINA, { bias = -.06 }); skull(px, 261, .74, nil, -.1) elseif r == 3 then C:ball(px, 266, 6.4, 1.6, CHINA, { bias = -.06 }); for k = 0, 3 do C:ball(px-3+k*2, 263 - (k%2)*2, 2, 2, S.GOLD, { bias = -.26 }) end else C:ball(px, 266, 6, 1.5, CHINA, { bias = -.02 }); C:limb(px+8, 267, px+10, 258, .6, .5, S.STEEL) end end
  end
  for i, x in ipairs(list("chairs")) do chair(x, i%2 == 0 and 1 or -1, i%3 == 2); if i%2 == 1 then chair(x+30, 1, false) end end
  for i, x in ipairs(list("harp")) do -- somebody still tunes it
    C:limb(x+20, 303, x+16, 206, 3, 2.4, GILT); C:loft({ {x+16, 206, 3}, {x+4, 212, 2.6}, {x-8, 206, 2.6}, {x-18, 220, 3} }, GILT, { bias = .04 }); C:loft({ {x-19, 221, 2.6}, {x-10, 262, 4.4}, {x+14, 299, 6} }, WOOD, { bias = .1 }); for k = 0, 8 do local t = k/9; C:limb(x-15+30*t, 211 - sin(t*pi)*-3, x-15+28*t, 236 + 56*t, .35, .35, S.LINEN, { bias = k%4 == 2 and -.4 or .02 }) end; C:limb(x-4, 303, x+24, 303, 3, 3, GILT); C:ball(x+16, 202, 4, 4, GILT, { bias = .1 })
  end
  for i, q in ipairs(list("roses")) do local x, w = q[1], q[2] -- a garden of glass
    for k = 0, floor(w/9) do local px = x + 4 + rnd(k, x)*(w-8); local h = 12 + rnd(k, x+1)*34; local lean = (rnd(k, x+2)-.5)*14; C:limb(px, 303, px+lean, 303-h, .9, .6, GLASS, { bias = -.16 }); for j = 1, 3 do local t = j/4; C:blade(px+lean*t, 303-h*t, (j%2 == 0 and -.4 or pi+.4), 0, 6, function(f) return -1.5*sin(f/6*pi), 1.5*sin(f/6*pi) end, function(f, k2) return k2-.5, 0 end, GLASS, { bias = -.1 }) end
      if k%3 ~= 1 then for j = 0, 4 do local a = j/5*2*pi; C:ball(px+lean+cos(a)*2.4, 303-h+sin(a)*2.2, 2.3, 2, k%2 == 0 and VELVET or GLASS, { bias = .1 + (j%2)*.12 }) end; C:ball(px+lean, 303-h, 1.4, 1.4, k%2 == 0 and VELVET or GLASS, { bias = .3 }) end end
  end
  for i, x in ipairs(list("candles")) do -- a tall stand with candles, dripping since years
    C:limb(x, 301, x, 250, 1.5, 1.3, GILT, { tex = function(t) return floor(t*18)%4 == 0 and .2 or 0 end }); for s = -1, 1 do C:limb(x, 298, x+s*9, 303, 1.6, 1.4, GILT); if s ~= 0 then C:limb(x, 262, x+s*9, 256, 1.1, 1, GILT); C:ball(x+s*9, 254, 3.4, 1.3, GILT, { bias = .1 }); candle(x+s*9, 253, 6 + rnd(s+1, x)*4) end end; C:ball(x, 249, 3.6, 1.4, GILT, { bias = .1 }); candle(x, 248, 10)
    for k = 0, 4 do C:limb(x-8+k*4, 256, x-8+k*4, 260 + rnd(k, x)*9, .8, .4, S.LINEN, { bias = -.1 }) end; C:ball(x+2, 303, 11, 2, S.LINEN, { bias = -.22 })
  end
  for i, q in ipairs(list("drapes")) do local x, y = q[1], q[2] -- velvet, tied back, eaten by moths
    for _, s in ipairs({ -1, 1 }) do C:loft({ {x+s*6, y, 15}, {x+s*18, y+50, 15}, {x+s*31, y+104, 6.5}, {x+s*31, y+150, 11}, {x+s*32, 296 - rnd(i, s+3)*18, 13} }, i%2 == 0 and PLUM or VELVET, { bias = -.06, fold = { 3.6, .62, s+i }, tear = .1, seed = i+s, tex = function(u, v) return S.fbm(u*3+i, v*14, 9, 3) > .68 and -.4 or 0 end }); C:limb(x+s*25, y+106, x+s*37, y+103, 1.5, 1.5, S.GOLD, { bias = -.2 }); C:limb(x+s*31, y+106, x+s*30, y+120, 1.2, 1.6, S.GOLD, { bias = -.24 }) end
    C:limb(x-44, y-1, x+44, y-1, 2.2, 2.2, GILT); for s = -1, 1, 2 do C:ball(x+s*46, y-1, 3.6, 3.6, GILT, { bias = .08 }) end; for k = 0, 2 do C:loft({ {x-28+k*28, y, 14}, {x-28+k*28, y+17, 11}, {x-28+k*28, y+25, 3} }, i%2 == 0 and PLUM or VELVET, { bias = .04, fold = { 2, .4, k }, curve = .7 }) end
  end
  for i, q in ipairs(list("chandeliers")) do chandelier(q[1], q[2]) end
end
-- dust and pieces of glass instead of moss, spider threads instead of vines
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/19, seed, 60, 3); if n > 1.0 - dens then C:ball(x, y + .8, 2.2, .9 + (n - 1 + dens)*4, DUST, { bias = -.2, shadow = .3 }) end; if S.hash(x, 5, seed) > .975 then C:blade(x, y + 1, -pi/2 + (S.hash(x, 7, seed)-.5)*2, 0, 3 + S.hash(x, 6, seed)*4, function(f) return -1.2 + f*.16, 1.2 - f*.16 end, function(f, k) return k-.5, .1 end, GLASS, { shadow = .3 }) end end
end
function K.vine(x, y, len, seed)
  for k = 0, 2 do local l = len*(.3 + S.hash(seed, k, 9)*.5); local px, py = x + k*4 - 4, y; for j = 1, 5 do local nx, ny = px + (S.hash(seed, k*7+j, 4)-.5)*3, y + l*j/5; C:limb(px, py, nx, ny, .35, .3, DUST, { bias = -.06, shadow = .2 }); px, py = nx, ny end; if S.hash(seed, k, 11) > .5 then C:ball(px, py + 1, 1.2, 1.8, GLASS, { bias = .02, shadow = .2 }) end end
end
return K
end
