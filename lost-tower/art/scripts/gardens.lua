-- What grows, stands and rots in the Plague Gardens (floors 51 to 60). Used by level.lua.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local skull = kit.skull
local EARTH = S.ramp("#070506", "#0f0a0b", "#1a1212", "#281c1a", "#382823", "#4c382f", "#65503f")
local BARK = S.ramp("#0a0809", "#141012", "#211a1c", "#31272a", "#453839", "#5e4e4b", "#7d6b62")
local ROOT_ = S.ramp("#1a1514", "#2e2622", "#483d35", "#665847", "#87775f", "#aa9b7e", "#cfc3a6")
local THORN = S.ramp("#0c0a0a", "#181313", "#281f1d", "#3a2e29", "#54443a", "#766450", "#9c8a6c")
local DEAD = S.ramp("#14100a", "#241c0f", "#3a2d16", "#574420", "#7a612f", "#a08347", "#c4a968") -- dry leaves and straw
local ROSE = S.ramp("#1c0709", "#350c0f", "#551418", "#7a1f20", "#a02f2b", "#c04a3c")
local VIOLET = S.ramp("#140e18", "#241a2b", "#392b42", "#53405d", "#705a78", "#907a94", "#b5a2b4")
local PALE = S.ramp("#26211f", "#3f3832", "#5d5449", "#7f7462", "#a2967f", "#c5baa0")
local RUST = S.ramp("#120b08", "#22140e", "#382116", "#533220", "#74482c", "#97653f")
local PANE = S.ramp("#0e151c", "#182430", "#263846", "#3a5160", "#58717c", "#83989c")
local CLAY = S.ramp("#160b08", "#2a1510", "#45241a", "#653828", "#87503a", "#a86e52")
local K = {}

local function rose(x, y, r, b) for j = 0, 4 do local a = j/5*2*pi + x; C:ball(x+cos(a)*r*.55, y+sin(a)*r*.5, r*.62, r*.55, ROSE, { bias = (b or 0) + (j%2)*.12 }) end; C:ball(x, y, r*.4, r*.4, ROSE, { bias = (b or 0) - .3 }) end
local function briar(pts, r, seed, b, roses) -- a branch of thorns along points
  for i = 1, #pts-1 do local p, q = pts[i], pts[i+1]; C:limb(p[1], p[2], q[1], q[2], r*(1 - .5*(i-1)/#pts), r*(1 - .5*i/#pts), THORN, { bias = b, tex = function(t, s) return .1*sin(t*15 + s*3) end })
    for k = 0, 2 do local t = (k+.5)/3; local a = S.hash(seed, i*5+k, 7)*2*pi; local x, y = p[1]+(q[1]-p[1])*t, p[2]+(q[2]-p[2])*t; C:limb(x, y, x+cos(a)*(r+2.6), y+sin(a)*(r+2.6), .6, .2, ROOT_, { bias = b-.02 }) end
    if S.hash(seed, i, 8) > .55 then local x, y = q[1] + (S.hash(seed, i, 9)-.5)*9, q[2] + (S.hash(seed, i, 10)-.5)*7; C:ball(x, y, 2.6, 1.4, DEAD, { bias = b-.14, rot = S.hash(seed, i, 11)*3 }) end
    if roses and S.hash(seed, i, 12) > 1 - roses then rose(q[1], q[2], 3.2, b+.04) end end
end
local function creeper(x0, y0, x1, y1, r, seed, b, roses) local p = {}; for i = 0, 7 do local t = i/7; p[i+1] = { x0+(x1-x0)*t + (S.hash(seed, i, 3)-.5)*14*(i > 0 and i < 7 and 1 or 0), y0+(y1-y0)*t + sin(t*5 + seed)*6 } end; briar(p, r, seed, b, roses) end
local function tree(x, y, a, len, r, seed, d) -- pruned hard, again and again. Never a leaf that is not dead
  local x1, y1 = x + cos(a)*len, y + sin(a)*len; local mx, my = (x+x1)/2 + (S.hash(seed, 7, 1)-.5)*len*.3, (y+y1)/2
  C:limb(x, y, mx, my, r, r*.86, BARK, { bias = -.04, tex = function(t, s) return .16*sin(t*13 + s*4) end }); C:limb(mx, my, x1, y1, r*.86, r*.7, BARK, { bias = -.04, tex = function(t, s) return .16*sin(t*13 + s*4) end })
  if S.hash(seed, 4, 9) > .62 and r > 1.4 then C:ball(x1, y1, r*1.25, r*1.15, BARK, { bias = .06 }); C:ball(x1, y1, r*.6, r*.5, ROOT_, { bias = -.1 }) end -- where he cut
  if d > 0 then for i = 1, 2 + (S.hash(seed, 1, 2) > .5 and 1 or 0) do tree(x1, y1, a + (i-2+(S.hash(seed, i, 3)-.5)*.7)*.72, len*(.62 + .22*S.hash(seed, i, 4)), r*.62, seed*3+i, d-1) end
  else for k = 0, 1 do if S.hash(seed, k, 5) > .55 then C:ball(x1 + k*3-1, y1 + 2, 2.4, 1.5, DEAD, { bias = -.08, rot = k+a }) end end end
end
local function toadstool(x, y, h, w, b, lean, ramp) lean = lean or 0; ramp = ramp or VIOLET
  C:loft({ {x, y, w*.24+1}, {x+lean*.5, y-h*.5, w*.16+.8}, {x+lean, y-h, w*.2+.8} }, PALE, { bias = b-.1, curve = .9 })
  C:loft({ {x+lean, y-h-w*.62, w*.16}, {x+lean, y-h-w*.5, w*.62}, {x+lean, y-h-w*.18, w*.96}, {x+lean, y-h+1, w*.9} }, ramp, { bias = b, curve = .9, tex = function(u, v) return S.fbm(u*3 + x, v*3, 5, 2) > .62 and .3 or 0 end })
  if w > 6 then C:loft({ {x+lean, y-h+1, w*.86}, {x+lean, y-h+w*.2+1, w*.3} }, PALE, { bias = b-.3, tex = function(u) return .16*sin(u*26) end }) end end
local function straw(x, y, h, seed) local l = (S.hash(seed, 1, 21)-.5)*12; C:limb(x, y, x+l*.4, y-h*.6, .7, .6, DEAD, { bias = -.1 + S.hash(seed, 2, 21)*.2 }); C:limb(x+l*.4, y-h*.6, x+l, y-h, .6, .4, DEAD, { bias = -.04 }); if S.hash(seed, 3, 21) > .4 then C:ball(x+l, y-h, 1.3, 3.2, DEAD, { bias = .06, rot = l*.06 }) end end
local function hand(x, y, a, b) C:limb(x, y, x+cos(a)*9, y+sin(a)*9, 1.7, 1.4, S.BONE, { bias = b }); for f = -1, 2 do local q = a + f*.32; C:limb(x+cos(a)*9, y+sin(a)*9, x+cos(a)*9+cos(q)*5, y+sin(a)*9+sin(q)*5, .8, .5, S.BONE, { bias = b+.08 }) end end
local function can(x, s) -- the watering can. He forgets it everywhere
  C:loft({ {x, 286, 7}, {x, 295, 8.4}, {x, 303, 8} }, S.IRON, { bias = .02, tex = function(u, v) return (S.fbm(u*3, v*5, x, 2)-.5)*.4 end }); C:loft({ {x-7, 286, 2}, {x+7, 286, 2} }, S.IRON, { bias = .14 })
  C:limb(x+s*7, 298, x+s*19, 285, 1.8, 1.4, S.IRON, { bias = .04 }); C:ball(x+s*20, 284, 3.6, 2.6, S.IRON, { bias = .1, rot = s*.8 })
  for k = 0, 6 do local a, b = pi*1.05 + k/7*pi, pi*1.05 + (k+1)/7*pi; C:limb(x-s*2+cos(a)*8, 286+sin(a)*11, x-s*2+cos(b)*8, 286+sin(b)*11, 1, 1, S.IRON, { bias = .06 }) end end
local function man_of_straw(x) -- only straw. The real one breathes
  C:limb(x, 303, x, 214, 2.2, 1.8, S.WOOD, { bias = -.04 }); C:limb(x-23, 247, x+23, 245, 1.7, 1.6, S.WOOD, { bias = .02 })
  C:loft({ {x, 243, 8}, {x, 256, 9.6}, {x+1, 272, 8}, {x-1, 288, 10} }, S.COAT, { bias = -.06, fold = { 3, .5, x }, tear = .4, seed = x })
  for _, s in ipairs({ -1, 1 }) do C:loft({ {x+s*6, 246, 4}, {x+s*15, 248, 4}, {x+s*21, 252, 5} }, S.COAT, { bias = -.1, fold = { 2, .4, s }, tear = .4, seed = s+x }); for k = 0, 4 do C:limb(x+s*20, 247+k, x+s*(26+rnd(k, x)*4), 245+k*3, .6, .4, DEAD, { bias = .05 }) end end
  for k = 0, 7 do C:limb(x-6+k*1.7, 284, x-9+k*2.6, 294+rnd(k, x)*5, .6, .4, DEAD, { bias = .02 }) end
  C:ball(x+1, 234, 6.4, 7.4, S.LINEN, { bias = -.24, tex = function(u, v) return .1*sin(u*9)*sin(v*9) end }); C:ball(x-1.5, 233, 1.3, 1.5, S.DARK); C:ball(x+4, 233, 1.3, 1.5, S.DARK); C:limb(x-2, 238, x+5, 239, .5, .5, S.DARK)
  C:loft({ {x+1, 220, 3}, {x+1, 228, 6} }, BARK, { bias = .04 }); C:loft({ {x-12, 229, 1.4}, {x+13, 228, 1.4} }, BARK, { bias = .12 }) end

-- the frames of the glasshouse. Its holes are cut in level.lua: K.panes says where
function K.panes(q) local x, w = q[1], q[2]; return function(px, py) local mid = abs((px-x) % 126 - 63); local top = 62 + mid*.5; if px < x or px >= x+w then return 99 end; return max(top - py, py - 238, x+5-px, px-x-w+5) end end
function K.behind()
  -- what hangs from the roof and climbs the walls between the windows
  local taken = {}; for _, n in ipairs({ "windows", "breach", "glass", "trees", "fungi", "spouts" }) do for _, q in ipairs(list(n)) do local a = type(q) == "number" and { q-50, q+50 } or n == "glass" and { q[1]-20, q[1]+q[2]+20 } or { q[1]-60, q[1]+60 }; if n == "breach" then a = { q-90, q+90 } end; taken[#taken+1] = a end end
  for _, t in ipairs(LV.torches or {}) do taken[#taken+1] = { t[1]-30, t[1]+30 } end
  local function free(x, r) for _, a in ipairs(taken) do if x+r > a[1] and x-r < a[2] then return false end end; return x > 40 and x < W-90 end
  for k = 0, floor(W/92) do local x = 50 + k*92 + rnd(k, 141)*34
    if free(x, 16) then local v = rnd(k, 142)
      if v < .5 then local y = 86 + rnd(k, 143)*52; for s = -1, 1, 2 do line(x+s*14, y, x, y-22, .3, S.IRON) end; for yy = 34, y-22, 4 do C:ball(x, yy, (floor(yy)//4)%2 == 0 and 1.6 or .9, 2.4, S.IRON, { bias = -.12 }) end -- a bowl on a chain. What grew in it wants down
        C:loft({ {x-12, y-1, 2}, {x, y-4, 5}, {x+12, y-1, 2} }, EARTH, { bias = .12 }); C:loft({ {x, y, 15}, {x, y+9, 11}, {x, y+14, 4} }, RUST, { bias = -.08, tex = function(u, w2) return .14*sin(u*13) end })
        for j = 0, 4 do local a = x-13 + j*6.5; local l = 22 + rnd(j, k+144)*62; local p = {}; for m = 0, 5 do p[m+1] = { a + sin(m*1.1 + j)*3.4 + (j-2)*m*.5, y+1 + l*m/5 } end; briar(p, 1.2, k*7+j, -.12, .24) end
      elseif v < .86 then local a = x + (rnd(k, 145)-.5)*60; for j = 0, 2 do creeper(x-14+j*14, 303, a + (j-1)*26, 70 + rnd(j, k+146)*110, 2 - j*.3, k*5+j, -.16, .14) end end end end
  for i, q in ipairs(list("glass")) do local x, w = q[1], q[2]; local d = K.panes(q)
    for px = floor(x), floor(x+w) do for py = 60, 240 do if d(px, py) < 0 then -- old panes, blind with lime. Many are gone
      local cx, cy = floor((px-x)/21), floor((py-62)/29); local v = S.hash(cx, cy, 60+i); local jag = S.fbm(px/5, py/5, 8, 2)
      if v > .5 or (v > .2 and jag > .58 + (v < .35 and .06 or 0)) then C:dot(px, py, PANE, { flat = true, glow = .16 + .34*S.fbm(px/26, py/15, 4, 3) + ((px+py)%40 < 5 and .08 or 0) + (py > 200 and -.1 or 0) }) end end end end
    for k = 0, floor(w/21) do local px = x + k*21; local top = 62 + abs((px-x) % 126 - 63)*.5; local big = k % 6 == 0; C:limb(px, big and 40 or top, px, 240, big and 3.4 or 1.1, big and 3.4 or 1.1, RUST, { bias = big and .02 or -.04 }) end
    for y = 91, 236, 29 do C:limb(x, y, x+w, y, 1, 1, RUST, { bias = -.06 }) end
    for k = 0, floor(w/63) do local a = x + k*63; if a + 63 <= x+w+1 then local up = k%2 == 0; C:limb(a, up and 93.5 or 62, a+63, up and 62 or 93.5, 2.6, 2.6, RUST, { bias = .04 }) end end
    C:loft({ {x-4, 242, 4}, {x+w+4, 242, 4} }, STONE, { bias = .08 }); for k = 0, floor(w/60) do creeper(x + 10 + k*60, 240, x + 24 + k*60 + rnd(k, i)*30, 100 + rnd(k, i+4)*90, 1.6, k+i*9, -.02, .2) end
  end
  for i, q in ipairs(list("pipes")) do local x, w = q[1], q[2] -- they brought warm water, once
    for _, y in ipairs({ 268, 281 }) do C:limb(x, y, x+w, y, 4, 4, RUST, { bias = -.08, tex = function(t) return (S.fbm(t*w/7, y, 14, 2)-.5)*.5 end }) end; for k = 0, floor(w/64) do local p = x + 8 + k*64; for _, y in ipairs({ 268, 281 }) do C:limb(p, y-5, p, y+5, 2, 2, RUST, { bias = .08 }) end; C:limb(p+3, 288, p+3, 303, 1.8, 2.2, S.IRON, { bias = -.06 }) end end
  for i, x in ipairs(list("spouts")) do -- a mouth of stone. The rain of the whole roof
    C:ball(x, 118, 13, 14, STONE, { bias = .06 }); C:ball(x-5, 113, 2.8, 2.4, S.DARK); C:ball(x+5, 113, 2.8, 2.4, S.DARK); C:ball(x, 124, 5, 6, S.DARK); for s = -1, 1, 2 do C:limb(x+s*8, 108, x+s*15, 98, 3, 1, STONE, { bias = .08 }); C:limb(x+s*2, 108, x+s*9, 106, 1.6, 1.4, STONE, { bias = .14 }) end
    C:begin(); for y = 126, 303 do local h = 2.4 + (y-126)*.018; for px = floor(x-h), floor(x+h) do if S.fbm(px*1.1, y/16 + i*3, 12, 2) > .36 then C:add(px, y, (px-x)/h*.5, 0, .8, (S.fbm(px, y/11, 3, 2)-.5)*.7) end end end; C:finish(PANE, { flat = false, bias = .06 }); C:loft({ {x-9, 303, 1.6}, {x+9, 303, 1.6} }, PANE, { bias = .1 }) end
  for i, q in ipairs(list("roots")) do local x, w = q[1], q[2] -- they came through the wall
    for k = 0, floor(w/16) do local a = x + k*16 + rnd(k, x)*8; local h = 40 + rnd(k, x+1)*120; local px, py, r = a, 303, 3.6 + rnd(k, x+2)*3; for j = 1, 6 do local nx, ny = px + (rnd(k*7+j, x)-.5)*22, 303 - h*j/6; C:limb(px, py, nx, ny, r, r*.78, ROOT_, { bias = -.24, tex = function(t, s) return .14*sin(t*11 + s*4 + j) end }); if j%2 == 0 then C:limb(nx, ny, nx + (rnd(j, k+x)-.5)*34, ny - 12 - rnd(j, k)*14, r*.5, .4, ROOT_, { bias = -.26 }) end; px, py, r = nx, ny, r*.78 end end end
  for i, x in ipairs(list("trees")) do tree(x, 304, -pi/2 + (rnd(i, x)-.5)*.3, 66 + rnd(i, 4)*20, 9.6, floor(x)+i, 5)
    for s = -1, 1, 2 do C:limb(x, 298, x+s*15, 304, 4, 2, BARK, { bias = -.02 }) end; C:ball(x+1, 280, 3.4, 4.6, S.DARK); C:ball(x-1, 268, 1.4, 2, S.DARK); C:ball(x+4, 268, 1.4, 2, S.DARK) -- a face, if you look too long
    if rnd(i, 9) > .5 then local fx = x + 22; line(fx, 206, fx, 224, .5, DEAD); skull(fx, 229, .8, nil, -.1) end end
  for i, q in ipairs(list("trellis")) do local x, w = q[1], q[2]
    for k = 0, floor(w/14) do C:limb(x + k*14, 303, x + k*14, 176, 1, 1, S.WOOD, { bias = -.12 }) end; for y = 182, 296, 16 do C:limb(x-3, y, x+w+3, y + (rnd(y, x)-.5)*3, .9, .9, S.WOOD, { bias = -.08 }) end
    for k = 0, floor(w/18) do creeper(x + k*18 + 4, 303, x + k*18 + (rnd(k, x)-.5)*50, 172 + rnd(k, x+1)*60, 1.8, k+floor(x), .02, .5) end end
  for i, q in ipairs(list("fungi")) do local x, k = q[1], q[2]; if k == 2 then for j = 0, 6 do local y, s = 130 + j*22 + rnd(j, x)*8, j%2 == 0 and -1 or 1; local w = 11 + rnd(j, x+1)*10; C:loft({ {x+s*6, y-5, w*.5}, {x+s*6, y-1, w}, {x+s*6, y+2, w*.7} }, j%3 == 0 and PALE or VIOLET, { bias = -.06, curve = .9 }); C:loft({ {x+s*6, y+2, w*.7}, {x+s*6, y+6, w*.2} }, PALE, { bias = -.32 }) end end end
end
function K.front()
  for i, q in ipairs(list("beds")) do local x, w = q[1], q[2] -- rows of earth between boards
    C:loft({ {x, 298, 7}, {x+w*.5, 296, 8.6}, {x+w, 298, 7} }, EARTH, { bias = .12, tex = function(u, v) return (S.fbm(v*w/5, u*3, 8, 3)-.5)*.8 end }); block(x-3, 295, x+w+3, 304, S.WOOD, -.08); for k = 0, floor(w/48) do C:limb(x-1+k*48, 291, x-1+k*48, 304, 2, 2, S.WOOD, { bias = .04 }) end
    for k = 0, floor(w/11)-1 do local px = x + 7 + k*11; local v = rnd(k, x); if v > .72 then hand(px, 294, -pi/2 + (rnd(k, 3)-.5)*.7, -.1) elseif v > .2 then local h = 5 + v*11; C:limb(px, 293, px+(v-.4)*5, 293-h, .8, .6, DEAD, { bias = .02 }); C:ball(px+(v-.4)*5-2, 293-h, 2.6, 1.3, DEAD, { bias = .1, rot = .5 }); C:ball(px+(v-.4)*5+2, 292-h, 2.6, 1.3, DEAD, { bias = .02, rot = -.5 }) end end end
  for i, x in ipairs(list("labels")) do local h = 17 + rnd(i, 3)*7; local t = (rnd(i, 4)-.5)*5; C:limb(x, 304, x+t, 304-h, 1.2, 1.1, S.WOOD, { bias = .02 }); block(x+t-8, 304-h-7, x+t+8, 304-h+3, S.WOOD, .14); for k = 0, 2 do line(x+t-6, 304-h-5 + k*3, x+t+5-rnd(k, x)*5, 304-h-5 + k*3, .1, S.DARK) end end -- names, not of plants
  for i, x in ipairs(list("barrows")) do
    C:loft({ {x, 278, 21}, {x+1, 292, 14} }, S.WOOD, { bias = -.02, tex = function(u, v) return abs(sin(v*8)) < .2 and -.2 or 0 end }); C:loft({ {x-15, 277, 3}, {x, 272, 6}, {x+17, 277, 3} }, EARTH, { bias = .14, tex = function(u, v) return (S.fbm(v*8, u*3, i, 2)-.5)*.7 end }); hand(x-4, 273, -pi/2 - .5, 0); C:limb(x+14, 279, x+40, 270, 1.6, 1.4, S.WOOD, { bias = .06 }); C:limb(x+12, 288, x+16, 303, 1.7, 1.6, S.WOOD)
    for k = 0, 11 do local a, b = k/12*2*pi, (k+1)/12*2*pi; C:limb(x-19+cos(a)*9, 294+sin(a)*9, x-19+cos(b)*9, 294+sin(b)*9, 1.4, 1.4, S.IRON, { bias = .08 }) end; for k = 0, 2 do local a = k/3*pi + .3; C:limb(x-19-cos(a)*8, 294-sin(a)*8, x-19+cos(a)*8, 294+sin(a)*8, .8, .8, S.WOOD, { bias = .06 }) end end
  for i, x in ipairs(list("baskets")) do C:loft({ {x, 288, 12}, {x, 303, 9} }, DEAD, { bias = -.16, tex = function(u, v) return ((floor(u*7) + floor(v*5))%2 == 0 and .14 or -.1) end }); for k = 0, 2 do skull(x-7+k*7, 285 - (k%2)*3, .74, nil, -.06) end; for k = 0, 7 do local a, b = pi + k/8*pi, pi + (k+1)/8*pi; C:limb(x+cos(a)*12, 288+sin(a)*17, x+cos(b)*12, 288+sin(b)*17, 1, 1, DEAD, { bias = -.06 }) end end
  for i, x in ipairs(list("cans")) do can(x, i%2 == 0 and -1 or 1) end
  for i, q in ipairs(list("fungi")) do local x, k = q[1], q[2]
    if k == 1 then toadstool(x, 304, 62 + rnd(i, 2)*30, 27, -.04, 5); toadstool(x+27, 304, 34, 15, 0, -3); toadstool(x-22, 304, 20, 10, .02, -4)
    elseif k == 0 then for j = 0, 6 do toadstool(x-24+j*8 + rnd(j, x)*4, 304, 6 + rnd(j, x+1)*17, 4 + rnd(j, x+2)*5, .02 - (j%2)*.1, (rnd(j, x+3)-.5)*6, j%3 == 1 and PALE or VIOLET) end end end
  for i, x in ipairs(list("logs")) do C:loft({ {x-34, 295, 8}, {x+30, 296, 7.4} }, BARK, { bias = .02, tex = function(u, v) return .2*sin(u*9 + v*3) end }); C:ball(x+31, 296, 4, 7.4, ROOT_, { bias = -.16, tex = function(u, v) return .2*sin(sqrt(u*u+v*v)*14) end }); for j = 0, 5 do toadstool(x-28+j*10, 289 - (j%2), 4 + rnd(j, i)*7, 4 + rnd(j, i+3)*3, .04, 0, j%2 == 0 and VIOLET or PALE) end end
  for i, x in ipairs(list("poles")) do man_of_straw(x) end
  for i, q in ipairs(list("straw")) do local x, w = q[1], q[2]; for k = 0, floor(w/2.6) do straw(x + k*2.6 + rnd(k, x)*2, 304, 24 + S.fbm(k/9, i, 5, 2)*52*sin(min(1, (k+4)/16)*pi/2), k + floor(x)) end end
  for i, x in ipairs(list("pots")) do if i%3 == 2 then C:loft({ {x-12, 299, 5}, {x+6, 298, 7} }, CLAY, { bias = 0 }); C:ball(x+13, 301, 8, 3, EARTH, { bias = .1 }) else local h = 15 + (i%2)*6; C:loft({ {x, 304-h, 9}, {x, 303, 6} }, CLAY, { bias = 0, tex = function(u, v) return (S.fbm(u*3+i, v*4, 2, 2)-.5)*.3 end }); C:loft({ {x-9, 304-h, 2.2}, {x+9, 304-h, 2.2} }, CLAY, { bias = .14 }); for k = 0, 2 do briar({ {x-3+k*3, 303-h}, {x-7+k*7 + rnd(k, x)*4, 291-h}, {x-12+k*11, 281-h - rnd(k, i)*14} }, 1.1, k+floor(x), .02, .5) end end end
  for i, q in ipairs(list("statues")) do local x, how = q[1], q[2] -- the lords who wanted fruit in winter
    block(x-17, 283, x+17, 303, STONE, .02); block(x-20, 279, x+20, 285, STONE, .12); C:loft({ {x, 278, 11}, {x+1, 262, 8.6}, {x, 244, 7}, {x-1, 230, 8.4}, {x, 220, 6} }, STONE, { bias = .12, fold = { 3, .5, x*.1 } }); C:limb(x-7, 224, x-13, 238, 3, 2.4, STONE, { bias = .1 }); C:limb(x-13, 238, x-4, 242, 2.4, 2, STONE, { bias = .14 }); C:limb(x+7, 224, x+11, 240, 3, 2.4, STONE, { bias = .1 }); C:ball(x-2, 240, 5, 4, STONE, { bias = .18 })
    if how == 0 then C:ball(x, 211, 5.4, 6.6, STONE, { bias = .14 }) else C:limb(x-4, 217, x+4, 215, 2, 2, STONE, { bias = -.1 }); rose(x, 212, 4.4, 0) end
    creeper(x-16, 303, x+10, 212, 1.9, floor(x), 0, .5); creeper(x+16, 303, x-8, 236, 1.6, floor(x)+3, .02, .4) end
  for i, x in ipairs(list("benches")) do block(x-30, 283, x+30, 287, STONE, .14); for s = -1, 1, 2 do block(x+s*22-4, 288, x+s*22+4, 303, STONE, 0) end; creeper(x-30, 303, x-6, 281, 1.3, i, 0, .4) end
  for i, x in ipairs(list("mounds")) do -- fresh. Somebody brings flowers
    C:loft({ {x-24, 302, 2.4}, {x-10, 298, 6}, {x+8, 298, 6.4}, {x+25, 302, 2.4} }, EARTH, { bias = .16, curve = .6, tex = function(u, v) return (S.fbm(v*11, u*3, i, 3)-.5)*.8 end }); C:limb(x-20, 303, x-21, 274, 1.5, 1.4, S.WOOD, { bias = .04 }); C:limb(x-28, 282, x-13, 280, 1.4, 1.3, S.WOOD, { bias = .06 })
    for k = 0, 2 do C:limb(x-2+k*5, 294, x+k*6, 285 - (k%2)*3, .6, .5, THORN); rose(x+k*6, 284 - (k%2)*3, 2.6, .06) end; if i%3 == 0 then hand(x+14, 298, -pi/2+.3, 0) end end
  for i, q in ipairs(list("petals")) do for k = 0, floor(q[2]/3) do C:ball(q[1]+rnd(k, i)*q[2], 302.6 + rnd(k, i+1), 1.7, .9, ROSE, { bias = rnd(k, 7)*.24 - .04, shadow = .3 }) end end
end
-- black earth over the stones. Roots hang out of its edge
function K.soil()
  C:begin(); for x = 0, W-1 do local h = 2.5 + S.fbm(x/13, 5, 40, 3)*7; for y = 304, 304 + floor(h) do local n = S.fbm(x/3.4, y/3, 41, 3); C:add(x, y, (n-.5)*.9, y < 306 and -.7 or .2, .7, (n-.5)*.7 + (y < 306 and .2 or -.06)) end end; C:finish(EARTH, { bias = .08 })
  for i = 1, floor(W/26) do local x = rnd(i, 131)*W; local l = 5 + rnd(i, 132)^2*26; local px, py = x, 307; for j = 1, 4 do local nx, ny = px + (rnd(i, 133+j)-.5)*7, 307 + l*j/4; C:limb(px, py, nx, ny, 1.3 - j*.2, 1.1 - j*.2, ROOT_, { bias = -.16 }); px, py = nx, ny end end
end
-- dry grass, small fungi and thorns instead of moss
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/17, seed, 60, 3)
    if n > 1 - dens then local k = (n-1+dens)/dens; for i = 1, 1 + floor(k*2) do local h = 2 + S.hash(x, i, seed)*8*k; C:limb(x, y+1, x + (S.hash(x, i, seed+1)-.5)*6, y-h, .6, .3, DEAD, { bias = -.16 + .24*S.hash(x, i, seed+2), shadow = .3 }) end end
    local q = S.hash(x, 7, seed); if q > .985 then toadstool(x, y+1, 3 + S.hash(x, 8, seed)*5, 2.6 + S.hash(x, 9, seed)*2, 0, 0, q > .992 and VIOLET or PALE) elseif q < .012 then local p = {}; for j = 0, 4 do p[j+1] = { x + j*5*(q < .006 and 1 or -1), y - sin(j/4*pi)*(5 + S.hash(x, 5, seed)*7) } end; briar(p, 1.1, x, 0, .2) end end
end
function K.vine(x, y, len, seed) local p, n = {}, max(2, floor(len/9)); for i = 0, n do p[i+1] = { x + (i > 0 and sin(i*1.3 + seed)*3.4 or 0), y + len*i/n } end; briar(p, 1.2, seed, -.12, .1) end
return K
end
