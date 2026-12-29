-- What stands and hangs in the Bone Kitchens (floors 21 to 30). Used by level.lua.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local skull, candle = kit.skull, kit.candle
local EMBER = S.ramp("#4a120a", "#8a2a10", "#c2491f", "#e8782a", "#f7a83c")
local FAT = S.ramp("#241809", "#442d12", "#6b4a20", "#957036", "#bd9853", "#dcc07f")
local SALT = S.ramp("#3a3a40", "#5d5c62", "#86848a", "#aeaaac", "#d2cdcb", "#efebe4")
local MEAT = S.ramp("#160708", "#2a0d0f", "#451719", "#652723", "#874033", "#a96049", "#c98b6e")
local GORE = S.ramp("#14060a", "#24090c", "#390e11", "#531717")
local SOOT = S.ramp("#040304", "#080607", "#0d0a0a", "#141010", "#1d1716")
local COPPER = S.ramp("#180c08", "#331a10", "#562d1a", "#7e4628", "#a5643b", "#c98a58")
local K = {}
function K.meat(x, y, kind, b) -- hangs with the hook at (x, y)
  C:limb(x, y, x, y+6, 1, 1.4, S.IRON, { bias = b })
  local tex = function(u, v) return (S.fbm(u*3+x, v*6, 5, 2)-.5)*.5 end
  if kind == 1 then -- half of something, with its ribs
    C:loft({ {x-1, y+6, 3}, {x, y+14, 8}, {x+1, y+30, 9.4}, {x, y+44, 6}, {x-2, y+52, 2.4} }, MEAT, { bias = b-.04, tex = tex }); for k = 0, 6 do C:limb(x-5, y+14+k*4, x+6 - k*.4, y+12.4+k*4, .9, .7, S.BONE, { bias = b-.16 }) end
    C:limb(x+1, y+5, x+4, y-1, 1.4, 1, S.BONE, { bias = b-.1 })
  elseif kind == 2 then for k = 0, 4 do C:ball(x + sin(k*1.7)*1.6, y+9+k*7, 3.2, 4, MEAT, { bias = b + (k%2)*.06, tex = tex }) end; for k = 0, 3 do C:ball(x + 7 + sin(k*1.9)*1.4, y+8+k*6.4, 2.8, 3.6, MEAT, { bias = b-.08, tex = tex }) end -- sausages
  else C:limb(x, y+3, x, y+9, 1.8, 2.2, S.BONE, { bias = b-.08 }); C:loft({ {x, y+8, 2.4}, {x+1, y+17, 6.6}, {x, y+30, 8.4}, {x-1, y+39, 4} }, MEAT, { bias = b, tex = tex }); C:loft({ {x-3, y+14, 1.2}, {x-4, y+28, 2.4}, {x-3, y+36, 1.4} }, FAT, { bias = b-.06 }) end
end
function K.bones(x, w, salt)
  for k = 0, floor(w/4.4) do local px = x + rnd(k, x)*w; local h = 11*(1 - ((px-x-w/2)/(w/2))^2) + 2; local y = 303 - rnd(k, x+2)*h
    if rnd(k, x+3) > .76 then skull(px, y-2, .82, nil, -.12) else local a = (rnd(k, x+4)-.5)*2; C:limb(px, y, px + cos(a)*11, min(303, y + sin(a)*6), 1.4, 1.2, S.BONE, { bias = -.18 + rnd(k, x+5)*.14 }); C:ball(px, y, 1.9, 1.8, S.BONE, { bias = -.12 }) end end
end
-- a hearth: brick arch, embers, a black chimney over it. The fire itself burns in the game.
function K.hearth(x, y)
  for yy = 40, 226, 15 do C:loft({ {x-1, yy, 17 + (yy > 190 and (yy-190)*.4 or 0)}, {x, yy+14, 17 + (yy > 180 and (yy-180)*.4 or 0)} }, STONE, { bias = -.12 + (rnd(yy, x)-.5)*.16, curve = .8, tex = function(u, v) return (v > .9 and -.2 or 0) + (S.fbm(u*3+x, (yy+v*14)/5, 80, 3)-.5)*.34 end }) end
  block(x-38, 236, x+38, 244, STONE, .06); block(x-34, 244, x+34, 249, STONE, -.1)
  for _, s in ipairs({ -1, 1 }) do for yy = 250, 292, 13 do C:loft({ {x+s*29, yy, 6}, {x+s*29, yy+12, 6} }, STONE, { bias = -.02 + (rnd(yy, x+s)-.5)*.18, curve = .6 }) end end
  hole(x-22, x+22, 256, 303); for k = 0, 8 do local a = pi + (k+.5)/9*pi; C:ball(x+cos(a)*24, 268+sin(a)*17, 5, 4.6, STONE, { bias = (rnd(k, x)-.5)*.14 }) end
  for k = 0, 16 do local px = x-19 + k*2.4; C:ball(px, 300 - rnd(k, x)*5, 2.8, 2.4, rnd(k, x+1) > .42 and EMBER or SOOT, rnd(k, x+1) > .42 and { flat = true, glow = .3 + rnd(k, 5)*.6 } or {}) end
  for k = 0, 2 do C:limb(x-16+k*4, 299, x+10+k*4, 296-k*2, 2.2, 2, S.WOOD, { bias = -.3 }) end
  C:limb(x-22, 262, x+22, 262, 1.2, 1.2, S.IRON); C:limb(x, 262, x, 270, .8, .8, S.IRON); C:loft({ {x-7, 272, 3}, {x, 278, 3.4}, {x+7, 272, 3} }, S.IRON, { bias = -.1 }) -- a kettle
  if rnd(x, 7) > .3 then for k = 0, 2 do C:limb(x-28 + k*22 + rnd(k, x)*5, 236, x-28 + k*22 + rnd(k, x)*5, 231, 3.4, 4, k == 1 and COPPER or S.IRON, { bias = -.08 }) end; skull(x+30, 231, .7) end
end
-- the mouth of an oven that breathes
function K.oven(x, w)
  local cx = x + w/2; block(x-9, 236, x+w+9, 303, STONE, -.16)
  for k = 0, 10 do local a = pi + (k+.5)/11*pi; C:ball(cx+cos(a)*(w/2+3), 266+sin(a)*22, 5.6, 5, STONE, { bias = (rnd(k, x)-.5)*.16 }) end
  C:begin(); for yy = 246, 303 do for xx = x, x+w do local dx = abs(xx-cx); if yy > 266 or (dx/(w/2))^2 + ((yy-266)/19)^2 < 1 then C:add(xx, yy, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = .8 })
  for k = 0, floor(w/2.6) do C:ball(x + 2 + k*2.6, 301 - rnd(k, x)*4, 2.4, 2, rnd(k, x+2) > .6 and EMBER or SOOT, rnd(k, x+2) > .6 and { flat = true, glow = .2 + rnd(k, 5)*.3 } or {}) end
  for k = 0, 3 do C:limb(x+4 + k*(w-8)/3, 252 + abs(k-1.5)*5, x+4 + k*(w-8)/3, 303, 1.7, 1.7, S.IRON, { bias = -.02 }) end; C:limb(x, 276, x+w, 276, 1.6, 1.6, S.IRON)
  for k = 0, 40 do local px = cx + (rnd(k, x+3)-.5)*w*1.5; local l = rnd(k, x+4)^2*70; C:limb(px, 244, px + (rnd(k, 8)-.5)*4, 244-l, 2.6, .5, SOOT, { bias = -.1, shadow = 0 }) end -- soot over it
end
function K.behind()
  for _, o in ipairs(LV.ovens or {}) do K.oven(o[1], o[2]) end
  for _, x in ipairs(list("hoods")) do C:loft({ {x, 40, 11}, {x, 150, 11}, {x, 176, 14}, {x, 204, 36}, {x, 211, 38} }, COPPER, { bias = -.16, curve = .9, tex = function(u, v) return (S.fbm(u*3+x, v*14, 6, 3)-.5)*.5 - (v*9 % 1 < .06 and .18 or 0) end }); C:limb(x-38, 212, x+38, 212, 2.4, 2.4, COPPER, { bias = .04 }) end
  for i, q in ipairs(list("salt")) do local x, w, h = q[1], q[2], q[3] -- hills of salt against the wall. Somebody is in there
    C:begin(); for xx = x, x+w do local t = (xx-x)/w; local top = 304 - h*(sin(t*pi)^.7)*(.8 + .4*S.fbm(xx/22, i, 5, 3)); for y = floor(top), 303 do C:add(xx, y, (t-.5)*1.1, -.5, .7, (S.fbm(xx/7, y/6, 9, 3)-.5)*.42 - (y-top)*.004) end end; C:finish(SALT, { bias = -.16 })
    for k = 0, floor(w/26) do local px = x + 16 + k*24; local t = (px-x)/w; local y = 304 - h*(sin(t*pi)^.7)*.6; if rnd(k, x) > .4 then skull(px, y, .8, nil, -.06) else C:limb(px, y+4, px+6, y-7, 1.4, 1.2, S.BONE, { bias = -.06 }); for f = -1, 1 do C:limb(px+6, y-7, px+6+f*3, y-12, .8, .6, S.BONE, {}) end end end end
  for i, x in ipairs(list("racks_wax")) do local y = x[2]; x = x[1] -- candles hung up to dry
    for r = 0, 1 do local yy = y + r*46; C:limb(x-34, yy, x+34, yy, 1.8, 1.8, S.WOOD); for k = 0, 9 do local px = x-31 + k*7; local l = 15 + rnd(k, x+r)*9; C:limb(px, yy, px, yy+5, .5, .5, S.LINEN); C:limb(px, yy+5, px, yy+5+l, 1.3, 1.9, FAT, { bias = .04 }) end end; for _, s in ipairs({ -1, 1 }) do C:limb(x+s*32, 34, x+s*32, y+46, .8, .8, S.LINEN, { bias = -.1 }) end end
  for _, q in ipairs(list("drips")) do local x, l = q[1], q[2]; for k = 0, 8 do local px = x-20+k*5; local h = l*(.4+rnd(k, x)*.8); C:limb(px, 34, px+rnd(k,3)*2, 34+h, 2.6, 1, FAT, { bias = -.18 }); C:ball(px+rnd(k,3)*2, 34+h, 1.6, 2.4, FAT, { bias = -.04 }) end end
  for i, q in ipairs(list("names")) do local x, y = q[1], q[2] -- a board with a name over every hook. The last one is free
    block(x-44, y-9, x+44, y+13, S.WOOD, -.16); for k = 0, 3 do C:limb(x-33+k*22, y+13, x-33+k*22, y+21, 1.2, 1, S.IRON, { bias = .1 }); C:limb(x-33+k*22, y+21, x-29+k*22, y+18, 1, .5, S.IRON, { bias = .1 }); if k < 3 then for j = 0, 3 do local px = x-41+k*22+j*4; line(px, y-4+rnd(j, x+k)*2, px+2, y+3, .34, S.LINEN); line(px+2, y-3, px+rnd(k, j)*3, y+2, .3, S.LINEN) end; line(x-41+k*22, y+6, x-27+k*22, y-3+rnd(k, x)*4, .6, S.BLOOD) end end end
end
function K.front()
  for _, r in ipairs(LV.rails or {}) do -- the rail that carries the meat
    for x = r[1], r[2], 86 do C:limb(x, 34, x, 122, 1.6, 1.6, S.IRON, { bias = -.06 }) end
    C:loft({ {r[1]-12, 124, 3.4}, {(r[1]+r[2])/2, 124, 3.4}, {r[2]+12, 124, 3.4} }, S.IRON, { bias = .02, tex = function(u, v) return (S.fbm(v*90, u*2, 7, 2)-.5)*.4 end }); for _, x in ipairs({ r[1]-12, r[2]+12 }) do for k = 0, 11 do local a = k/12*2*pi; C:ball(x+cos(a)*13, 124+sin(a)*13, 2.6, 2.6, S.IRON, { bias = .02 }) end; for k = 0, 2 do local a = k/3*pi+.3; C:limb(x-cos(a)*13, 124-sin(a)*13, x+cos(a)*13, 124+sin(a)*13, 1.4, 1.4, S.IRON) end; C:ball(x, 124, 4, 4, S.IRON, { bias = .14 }) end
  end
  for i, q in ipairs(list("hams")) do local x, y = q[1], q[2]; for yy = 34, y, 4 do C:ball(x, yy, (yy//4)%2 == 0 and 1.6 or .9, 2.5, S.IRON, { bias = -.1 }) end; K.meat(x, y, q[3] or i%3, -.04) end
  for i, q in ipairs(list("hooks")) do local x, y = q[1], q[2]; for yy = 34, y, 4 do C:ball(x, yy, (yy//4)%2 == 0 and 1.6 or .9, 2.5, S.IRON, { bias = -.02 }) end; for k = 0, 6 do local a0, a1 = -.5*pi + k/7*1.4*pi, -.5*pi + (k+1)/7*1.4*pi; C:limb(x+cos(a0)*5, y+7+sin(a0)*5, x+cos(a1)*5, y+7+sin(a1)*5, 1.4, k == 6 and .4 or 1.4, S.STEEL, { bias = -.06 }) end; if rnd(i, 9) > .5 then C:limb(x+3, y+11, x+3, y+18, 1, .5, GORE, { bias = .1 }) end end
  for _, q in ipairs(list("bones")) do K.bones(q[1], q[2]) end
  for i, x in ipairs(list("vats")) do C:loft({ {x, 246, 27}, {x, 252, 28}, {x, 284, 26}, {x, 298, 19} }, COPPER, { bias = -.08, curve = .95, tex = function(u, v) return (S.fbm(u*4+x, v*7, 6, 3)-.5)*.4 + (abs(v-.16) < .04 and .16 or 0) end }); C:loft({ {x-25, 247, 2.6}, {x+25, 247, 2.6} }, FAT, { bias = .12 }); for k = 0, 4 do local px = x-22+k*10+rnd(k, x)*4; C:limb(px, 248, px, 256+rnd(k, x+1)*22, 2.4, 1, FAT, { bias = .02 }) end
    for _, s in ipairs({ -1, 1 }) do C:limb(x+s*17, 294, x+s*21, 303, 2, 2, S.IRON) end; for k = 0, 8 do C:ball(x-14+k*3.4, 302, 2, 1.7, EMBER, { flat = true, glow = .2 + rnd(k, x)*.5 }) end end
  for i, x in ipairs(list("apron")) do C:limb(x, 176, x, 180, 1.6, 1.2, S.IRON, { bias = .2 }); C:loft({ {x, 180, 7}, {x+1, 200, 17}, {x, 240, 24}, {x+1, 290, 27} }, S.COAT, { bias = -.1, fold = { 3, .5, 1 }, tear = .2, seed = 4, tex = function(u, v) return S.fbm(u*3, v*7, 9, 3) > .6 and -.24 or 0 end }); C:limb(x-7, 183, x-26, 214, 1, .8, S.COAT); C:limb(x+7, 183, x+27, 210, 1, .8, S.COAT); for k = 0, 5 do C:limb(x-10+k*4, 226+rnd(k,4)*20, x-10+k*4, 252+rnd(k,5)*30, 1.8, .6, GORE, { bias = .1 }) end end -- it is too big for anybody you know
  for i, x in ipairs(list("spoon")) do C:limb(x-40, 296, x+44, 176, 3, 2.4, S.IRON, { bias = -.02, tex = function(t) return (S.fbm(t*30, 2, 4, 2)-.5)*.3 end }); C:ball(x-47, 296, 17, 9, S.IRON, { rot = -.5, tex = function(u, v) return u*u+v*v > .7 and .2 or -.16 end }); C:ball(x+46, 173, 4.6, 4.6, S.IRON, { bias = .1 }) end
  for _, q in ipairs(list("coal")) do for k = 0, floor(q[2]/2.2) do local px = q[1] + rnd(k, q[1])*q[2]; local h = 18*(1-((px-q[1]-q[2]/2)/(q[2]/2))^2); C:ball(px, 303 - rnd(k, q[1]+1)*h, 3.4, 3, SOOT, { bias = .16 }) end end
  for i, x in ipairs(list("sacks")) do for k = 0, 1 do C:loft({ {x+k*17, 276+k*5, 3}, {x+k*17-1, 283+k*4, 8.6}, {x+k*17, 303, 10} }, S.LINEN, { bias = -.2, fold = { 2, .35, i+k } }); C:limb(x+k*17-3, 277+k*5, x+k*17+3, 277+k*5, 1.2, 1.2, S.WOOD) end end
  for i, x in ipairs(list("bowls")) do C:limb(x-6, 301, x+6, 301, 2.6, 2.6, S.IRON, { bias = .04 }); C:limb(x-4, 299, x+4, 299, .8, .8, GORE, { bias = .2 }) end
  for i, x in ipairs(list("chairs")) do local y = 303; C:limb(x-8, y-54, x-8, y, 1.8, 2, S.WOOD, { bias = -.1 }); C:limb(x+8, y-54, x+8, y, 1.8, 2, S.WOOD, { bias = -.1 }); for k = 0, 2 do block(x-8, y-52+k*9, x+8, y-48+k*9, S.WOOD, -.12) end; block(x-10, y-24, x+10, y-20, S.WOOD, -.02); C:ball(x-8, y-56, 2.4, 2.8, S.WOOD, {}); C:ball(x+8, y-56, 2.4, 2.8, S.WOOD, {}); if rnd(i, 14) > .55 then skull(x, y-29, .9, nil, -.1); C:loft({ {x, y-24, 5}, {x, y-14, 6} }, S.HOOD, { bias = -.1 }) end end
  for i, x in ipairs(list("chandeliers")) do for yy = 34, 84, 4 do C:ball(x, yy, (yy//4)%2 == 0 and 1.7 or 1, 2.6, S.IRON, { bias = -.05 }) end; for k = -3, 3 do C:limb(x, 90, x+k*13, 100-abs(k)*1.4, 1.4, 1.2, S.BONE, { bias = -.16 }); candle(x+k*13, 98-abs(k)*1.4, 6) end; skull(x, 92, 1.1); C:loft({ {x-40, 99, 1.6}, {x, 104, 1.8}, {x+40, 99, 1.6} }, S.BONE, { bias = -.1 }) end
  for i, x in ipairs(list("bigpot")) do -- the cauldron. It has never been empty
    for _, s in ipairs({ -1, 1 }) do C:limb(x+s*40, 34, x+s*40, 236, 1.8, 1.8, S.IRON, { bias = -.06, tex = function(t) return sin(t*150)*.2 end }) end
    C:loft({ {x, 232, 46}, {x, 240, 48}, {x, 268, 47}, {x, 288, 36}, {x, 296, 20} }, S.IRON, { bias = -.04, curve = .95, tex = function(u, v) return (S.fbm(u*4, v*7, 6, 3)-.5)*.4 + (v < .1 and .2 or 0) end }); C:loft({ {x-43, 232, 3}, {x, 231, 3.6}, {x+43, 232, 3} }, FAT, { bias = .06 })
    for k = 0, 5 do local px = x-36+k*14; C:limb(px, 234, px, 246+rnd(k, 3)*26, 3, 1.2, FAT, { bias = .02 }) end; C:limb(x+20, 230, x+27, 214, 1.6, 1.4, S.BONE, { bias = -.04 }); for f = -1, 1 do C:limb(x+27, 214, x+27+f*3.4, 207, 1, .7, S.BONE, {}) end; skull(x-16, 229, .9)
    for k = 0, 26 do C:ball(x-38+k*3, 302 - rnd(k, 6)*5, 3, 2.6, rnd(k, 7) > .4 and EMBER or SOOT, rnd(k, 7) > .4 and { flat = true, glow = .3 + rnd(k, 8)*.6 } or {}) end end
end
-- a table where other floors have a step: x, y, width, height of the solid
function K.table(x, y, w, h)
  hole(x+4, x+w-5, y+7, 303)
  for px = x+8, x+w-8, max(30, (w-16)/max(1, floor((w-16)/90))) do C:loft({ {px, y+6, 4}, {px, y+h*.6, 3}, {px, 303, 4.4} }, S.WOOD, { bias = -.1 }) end
  C:limb(x+8, 303-h*.3, x+w-8, 303-h*.3, 1.6, 1.6, S.WOOD, { bias = -.2 })
  C:begin(); for yy = y, y+7 do for xx = x, x+w-1 do local cut = S.fbm(xx/5, 3, x, 2); C:add(xx, yy, 0, yy < y+2 and -.8 or .3, .7, (S.fbm(xx/22, yy/2.2, 27, 2)-.5)*.4 + (yy == y and cut > .62 and -.3 or 0) - (xx % 47 < 1 and .3 or 0)) end end; C:finish(S.WOOD, { bias = .06 })
  for k = 0, floor(w/26) do local px = x + rnd(k, x)*(w-8) + 4; local l = 4 + rnd(k, x+1)*13; if rnd(k, x+2) > .45 then C:limb(px, y+2, px, y+3+l, 1.7, .7, GORE, { bias = .16 }) end end
end
function K.plates() for _, q in ipairs(list("plates")) do for k = 0, q[2]-1 do local x = q[1] + k*24; local y = 303
  for _, r in ipairs(LV.solids) do if x > r[1] and x < r[1]+r[3] and r[2] > 200 and r[2] < y then y = r[2]-1 end end
  C:limb(x-5, y-1, x+5, y-1, 1.4, 1.4, S.IRON, { bias = .16 }); if rnd(k, q[1]) > .5 then skull(x, y-6, .7) else C:limb(x-3, y-3, x+4, y-4, 1.6, 1.3, MEAT, { bias = .06 }) end; if rnd(k, q[1]+1) > .5 then candle(x+12, y, 6) end end end end
-- instead of moss: fat that ran over the edge. Instead of vines: strings of dried things
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/19, seed, 60, 3); if n > 1.06 - dens then
    C:dot(x, y, FAT, { bias = .02 }); if S.hash(x, 5, seed) > .86 then local l = 2 + S.hash(x, 6, seed)^2*15; C:limb(x, y, x, y+l, 1.3, .7, FAT, { bias = -.06, shadow = .4 }); C:ball(x, y+l, 1.1, 1.6, FAT, { bias = .08 }) end end end
end
function K.vine(x, y, len, seed)
  if S.hash(seed, 3, 6) > .5 then C:limb(x, y, x, y+len, .5, .5, S.WOOD, { bias = -.1 }); for i = 6, len, 5 do local s = (i//5)%2 == 0 and 1 or -1; if S.hash(i, seed, 8) > .3 then C:ball(x + s*2, y+i, 2, 2.5, S.hash(seed, 1, 2) > .5 and S.LINEN or S.CAPE, { bias = -.2 }) end end
  else for i = 0, len, 4 do C:ball(x, y+i, (i//4)%2 == 0 and 1.4 or .8, 2.2, S.IRON, { bias = -.1 }) end end
end
return K
end
