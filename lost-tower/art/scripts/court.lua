-- The dead court of the King (floors 91 to 99): grey stone above the clouds, graves in the floor, thrones of earlier Kings.
-- Every floor remembers one zone, so each has its own stone and its own kind of opening to the night.
-- court.lua(S) gives stone(k): the colours. Called with everything it gives the pieces. Used by level.lua and wing.lua.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local TONES = { { 1, 1.03, .98 }, { .8, 1.08, 1.06 }, { 1.12, 1.0, .88 }, { .9, 1.0, 1.14 }, { 1.0, .96, 1.18 }, { .94, 1.1, .9 }, { .96, .95, .98 }, { .98, .93, 1.12 }, { 1.12, .94, .96 } }
local DEEP = { 1, .92, 1, 1, 1.02, .94, .78, .84, .9 }
local function mix(k, list) local t, d, r = TONES[k], DEEP[k], {}
  for i, v in ipairs(list) do local c = function(j) return string.format("%02x", max(0, min(255, floor(v*t[j]*d + (j == 3 and 3 or 0))))) end; r[i] = "#" .. c(1) .. c(2) .. c(3) end; return S.ramp(table.unpack(r)) end
if not C then return { stone = function(k) return mix(k, { 6, 13, 24, 37, 54, 76, 103, 135, 171 }) end, moss = function(k) return mix(k, { 9, 17, 29, 43, 62, 86, 116 }) end } end

local k9 = (LV.id or 91) - 90
local EARTH = S.ramp("#0a0807", "#14100e", "#211a16", "#322822", "#483a31", "#625145", "#80705f")
local OLD = S.ramp("#0e0b0c", "#1a1416", "#2a2022", "#3e2f30", "#564242", "#705a58", "#8e7873")
local ROBE = S.ramp("#0d0709", "#190d10", "#29151a", "#3d2024", "#543032", "#6d4643", "#8a625a")
local TARN = S.ramp("#100f10", "#201e1d", "#37332d", "#544d3f", "#756b54", "#988c6d", "#bdb18d")
local NIGHT = S.ramp("#06090f", "#0a1019", "#0f1924", "#162532", "#203442", "#2d4653", "#3e5b66", "#56757c")
local STAR = S.ramp("#5d7f88", "#8fb0b2", "#cfe4dc")
local K = {}
local function near(x, d) -- something stands there already
  for _, q in ipairs({ LV.throne_x or -999, LV.chest_x or -999, LV.door_x or -999 }) do if abs(x-q) < d + 26 then return true end end
  for _, t in ipairs(LV.torches or {}) do if abs(x-t[1]) < d - 8 then return true end end
  for _, key in ipairs({ "kings", "names", "frames", "shelves", "hoods", "tables", "robes" }) do for _, v in ipairs(list(key)) do
    local a = type(v) ~= "number" and v[1] or v; local b = type(v) ~= "number" and (key == "shelves" or key == "robes") and v[2] or 0; if x > a - d - 34 and x < a + b + d + 34 then return true end end end
  return false end

-- the night outside. It lies above the clouds, so the clouds are below
local function night(x, y, base, seed)
  local up = (base - y)/170; local c = S.fbm(x/46, y/13, seed, 4); local low = max(0, 1 - up*1.5)
  local v = .16 + low*.30 + (c-.5)*(.16 + low*.75); local s = S.hash(floor(x), floor(y), seed+3)
  if s > .9965 and low < .5 then return STAR, .5 + S.hash(floor(x), 1, 5)*.4 end
  return NIGHT, max(.02, min(.92, v)) end
-- opening to the night. kind: 1 round, 2 pointed, 3 flat, 4 tall and thin pair, 5 fallen in
local function opening(cx, y0, y1, hw, kind, seed)
  local function wide(y)
    if y < y0 or y > y1 then return -1 end
    if kind == 3 then return hw end
    local top = kind == 1 and hw or hw*1.6; if y >= y0+top then return hw end
    local t = (y0+top-y)/top; return hw*sqrt(max(0, 1 - (kind == 1 and t*t or t^1.7))) end
  for y = floor(y0), floor(y1) do local w = wide(y); if w > 0 then for x = floor(cx-w), floor(cx+w) do
    if kind ~= 5 or S.fbm(x/9, y/9, seed+8, 3) + (y-y0)/(y1-y0)*.55 > .42 then local r, v = night(x, y, y1, seed); C:dot(x, y, r, { flat = true, glow = v }) end end end end
  local bars = kind == 2 and { 0 } or kind == 4 and { -.36, .36 } or kind == 1 and { -.5, 0, .5 } or {} -- what is left of the lead and the bars
  for _, b in ipairs(bars) do local x = cx + b*hw; local cut = rnd(x, seed) > .55; C:limb(x, y0+hw*(.3 + abs(b)*.6), x, cut and y0 + (y1-y0)*(.45 + rnd(x, 5)*.2) or y1, 1.5, 1.7, kind == 1 and S.IRON or STONE, { bias = -.04 }) end
  if kind == 2 or kind == 4 then for _, s in ipairs({ -1, 1 }) do C:limb(cx, y0+hw*1.7, cx+s*hw*.86, y0+hw*.95, 1.3, 1.3, STONE, { bias = 0 }) end end
  if kind == 3 then C:loft({ {cx-hw-5, y0-3, 4}, {cx+hw+5, y0-3, 4} }, STONE, { bias = .02, curve = .8 }) end
  local px, py; for i = 0, 24 do local t = i/24; local y = y0 + (kind == 3 and 0 or hw*1.7)*t; if kind ~= 3 then for _, s in ipairs({ -1, 1 }) do C:ball(cx + s*(wide(max(y0, y))+3.4), y-1, 3.4, 3.6, STONE, { bias = -.02 + (rnd(floor(i/3), cx+s)-.5)*.18 }) end end end
  if kind ~= 3 then C:loft({ {cx, y0-11, 5}, {cx, y0-4, 6}, {cx, y0+3, 3.6} }, STONE, { bias = .1, curve = .7 }) end
  for y = floor(y0 + (kind == 3 and 0 or hw*1.6)), y1-3, 14 do for _, s in ipairs({ -1, 1 }) do if not (kind == 5 and rnd(y, s) > .7) then C:loft({ {cx+s*(hw+3.4), y, 3.6}, {cx+s*(hw+3.4), min(y1, y+13), 3.6} }, STONE, { bias = -.04 + (rnd(y, cx+s)-.5)*.18, curve = .7 }) end end end
  C:loft({ {cx-hw-9, y1+3, 3.6}, {cx+hw+9, y1+3, 3.6} }, STONE, { bias = .1, curve = .8 })
  if rnd(cx, seed+2) > .4 then K.vine(cx-hw+3, y0+hw, 40 + rnd(cx, 7)*50, 3) end end
local KIND = { 1, 2, 3, 3, 4, 5, 1, 4, 2 }

local function tomb(x, y, s, seed, b) -- a stone with a name nobody reads, or a cross
  local lean = (rnd(seed, 1)-.5)*7*s; b = b or 0
  if rnd(seed, 2) > .62 then C:limb(x, y, x+lean, y-34*s, 2.6*s, 2.2*s, STONE, { bias = b }); C:limb(x+lean*.7-10*s, y-24*s+lean*.2, x+lean*.7+10*s, y-24*s-lean*.2, 2.2*s, 2.2*s, STONE, { bias = b + .04 })
  else C:loft({ {x+lean, y-30*s, 6*s}, {x+lean*.9, y-26*s, 9.4*s}, {x+lean*.5, y-14*s, 10*s}, {x, y, 10.6*s} }, STONE, { bias = b, curve = .55, tex = function(u, v) return (abs(u) < .6 and v > .3 and v < .7 and floor(v*18)%2 == 0 and rnd(floor(u*7), floor(v*18)) > .25) and -.3 or (S.fbm(u*3+seed, v*5, 7, 3)-.5)*.4 end }) end
  for j = -2, 2 do C:ball(x + j*5*s, y, 3.6*s, 2.2*s, EARTH, { bias = -.02 }) end end
-- one of the Kings before him: he was given a throne, and then he had to sit in it
local function king(cx, y, s, seed)
  local b = -.1; block(cx-34*s, y-8*s, cx+34*s, y, STONE, .02); block(cx-28*s, y-16*s, cx+28*s, y-8*s, STONE, .08)
  C:loft({ {cx, y-150*s, 9*s}, {cx, y-138*s, 17*s}, {cx, y-90*s, 20*s}, {cx, y-16*s, 22*s} }, STONE, { bias = b - .08, curve = .4, tex = function(u, v) return abs(abs(u)-.72) < .07 and .2 or (S.fbm(u*3+seed, v*9, 5, 3)-.5)*.3 end })
  for _, d in ipairs({ -1, 1 }) do C:limb(cx+d*19*s, y-144*s, cx+d*20*s, y-164*s, 3*s, 1*s, STONE, { bias = .02 }); C:limb(cx+d*24*s, y-54*s, cx+d*24*s, y-16*s, 3.6*s, 4*s, STONE, { bias = -.02 }); C:limb(cx+d*14*s, y-56*s, cx+d*27*s, y-56*s, 3.6*s, 3.8*s, STONE, { bias = .1 }) end
  C:loft({ {cx, y-106*s, 6*s}, {cx, y-100*s, 14*s}, {cx, y-74*s, 11*s}, {cx, y-56*s, 14*s}, {cx, y-44*s, 17*s}, {cx, y-14*s, 14*s} }, k9 % 3 == 0 and OLD or ROBE, { bias = -.04, fold = { 3, .5, seed }, tear = .2, seed = seed })
  for _, d in ipairs({ -1, 1 }) do C:limb(cx+d*12*s, y-97*s, cx+d*18*s, y-76*s, 3.6*s, 2.4*s, OLD, { bias = 0 }); C:limb(cx+d*18*s, y-76*s, cx+d*22*s, y-60*s, 1.9*s, 1.6*s, S.BONE, { bias = -.1 }); for j = 0, 2 do C:limb(cx+d*(20+j*2.4)*s, y-60*s, cx+d*(20+j*2.6)*s, y-52*s, .9*s, .7*s, S.BONE, { bias = -.08 }) end end
  kit.skull(cx + (rnd(seed, 6)-.5)*5*s, y-114*s, 1.5*s, nil, -.06) -- his crown stayed on
  for j = -2, 2 do C:limb(cx+j*3.6*s, y-122*s, cx+j*4.4*s, y-(131 - abs(j)*1.6)*s, 1.5*s, .5*s, TARN, { bias = .06 }) end; C:limb(cx-8*s, y-122*s, cx+8*s, y-122*s, 1.7*s, 1.7*s, TARN, { bias = 0 })
  if rnd(seed, 8) > .4 then C:limb(cx+22*s, y-88*s, cx+30*s, y-2*s, 1.3*s, 1.5*s, S.WOOD, { bias = -.04 }); C:loft({ {cx+31*s, y-6*s, 6*s}, {cx+31.6*s, y+6*s, 5*s}, {cx+32*s, y+10*s, 1.5*s} }, S.IRON, { bias = -.02 }) end -- they all had a shovel
end
local function tree(x, y, s, seed, b) -- nothing has grown on it since
  local function twig(x0, y0, a, l, r, n) local x1, y1 = x0 + cos(a)*l, y0 + sin(a)*l; C:limb(x0, y0, x1, y1, r, r*.66, OLD, { bias = b or -.16 }); if n > 0 then for j = 1, n > 2 and 2 or 2 + floor(rnd(x1, y1)*1.5) do twig(x1, y1, a + (rnd(j*7+floor(x1), floor(y1))-.5)*1.7, l*(.62 + rnd(j, floor(x1))*.22), r*.64, n-1) end end end
  twig(x, y, -pi/2 + (rnd(seed, 1)-.5)*.3, 58*s, 7*s, 5); for _, d in ipairs({ -1, 1 }) do C:limb(x, y-8, x+d*20*s, y+1, 5*s, 1.6*s, OLD, { bias = -.12 }) end end
local function standard(x, y, s, seed) C:limb(x, y, x+(rnd(seed, 1)-.5)*16, y-150*s, 1.8, 1.4, S.WOOD, { bias = -.1 }); local tx = x+(rnd(seed, 1)-.5)*16; C:limb(tx-17, y-142*s, tx+17, y-142*s, 1.4, 1.4, S.WOOD, { bias = -.04 })
  C:loft({ {tx, y-141*s, 15}, {tx-1, y-110*s, 14.6}, {tx+2, y-70*s, 13} }, ROBE, { fold = { 2.8, .5, seed }, tear = .6, seed = seed, bias = -.06, curve = .5 }); C:limb(tx, y-150*s, tx, y-160*s, 2.4, .5, S.IRON, { bias = .1 }) end
local function roots(x, y, n, len, seed) for j = 0, n-1 do local px, py, a = x + (j-(n-1)/2)*15 + rnd(j, seed)*8, y, pi/2 + (rnd(j, seed+1)-.5)*.6; local r = 4.4 - rnd(j, seed+2)*2; for i = 1, 11 do local l = len/11*(.6 + rnd(j, seed+4)*.7); a = a + (rnd(i*3+j, seed+3)-.5)*.9; a = a + (pi/2-a)*.3; local qx, qy = px + cos(a)*l, py + sin(a)*l; C:limb(px, py, qx, qy, r, r*.88, EARTH, { bias = -.06 }); if rnd(i, j+seed) > .72 then C:limb(qx, qy, qx + (rnd(i, j)-.5)*26, qy + 13, r*.5, .5, EARTH, { bias = -.1 }) end; px, py, r = qx, qy, r*.88 end end end
local function chain(x, y0, y1, r) for y = y0, y1, r*2.4 do local o = floor(y/(r*2.4))%2 == 0; C:ball(x, y, o and r or r*.55, r*1.5, S.IRON, { bias = -.08 }); if o and r > 3 then C:ball(x, y, r*.45, r*.8, S.DARK, { flat = true }) end end end
local function shelf(x, w, y0, y1, seed) block(x, y0, x+w, y1, OLD, -.2); for y = y0+26, y1, 27 do block(x, y-3, x+w, y, OLD, .06); local a = x+4; while a < x+w-6 do local bw = 3 + floor(rnd(a, y)*4); if rnd(a, y+1) > .24 then local h = 13 + rnd(a, y+2)*8; block(a, y-3-h, a+bw-1, y-4, rnd(a, 3) > .7 and ROBE or (rnd(a, 3) > .4 and OLD or EARTH), -.08 + rnd(a, 4)*.16) end; a = a + bw + 1 end end; for _, q in ipairs({ x-2, x+w }) do block(q, y0-4, q+3, y1, OLD, .04) end end
local function frame(x, y, hw, h, kind, seed) -- where a mirror hung. In some there is still a hand
  for yy = floor(y-h/2), floor(y+h/2) do for xx = floor(x-hw), floor(x+hw) do local c = S.fbm(xx/7, yy/9, seed, 3); C:dot(xx, yy, S.DARK, { flat = true }); if c > .66 then C:dot(xx, yy, NIGHT, { flat = true, glow = .24 + (c-.66)*1.6 }) end end end
  if kind == 1 then for j = -2, 2 do C:limb(x+j*4, y+14, x+j*4.6, y-2-abs(j)*-2, 1.5, 1, S.BONE, { bias = -.2 }) end; C:ball(x, y+17, 10, 7, S.BONE, { bias = -.24 }) elseif kind == 2 then for j = 0, 7 do C:limb(x-4, y-6, x-4 + cos(j*.8)*hw, y-6 + sin(j*.8)*h*.42, .7, .4, TARN, { bias = .1 }) end end
  for _, d in ipairs({ -1, 1 }) do C:limb(x+d*(hw+3), y-h/2-3, x+d*(hw+3), y+h/2+3, 3.4, 3.4, TARN, { bias = -.08 }); C:limb(x-hw-3, y+d*(h/2+3), x+hw+3, y+d*(h/2+3), 3.4, 3.4, TARN, { bias = -.04 }); for _, e in ipairs({ -1, 1 }) do C:ball(x+d*(hw+3), y+e*(h/2+3), 5, 5, TARN, { bias = .06 }) end end end
local function robe(x, y, s, seed) C:limb(x, y-5, x, y, 1, 1, S.IRON); C:loft({ {x, y, 3*s}, {x, y+6, 9*s}, {x-1, y+24*s, 9*s}, {x+2, y+80*s, 13*s} }, ROBE, { fold = { 2.8, .5, seed }, tear = .4, seed = seed, bias = -.08 }); C:ball(x, y+4*s, 4*s, 5*s, S.DARK, { flat = true }) end
local function names(x, y0, y1, hw) block(x-hw-5, y0-5, x+hw+5, y1+5, STONE, .08); block(x-hw, y0, x+hw, y1, STONE, -.14); for y = y0+5, y1-5, 5 do local a = x-hw+4; while a < x+hw-6 do local l = 3 + floor(rnd(a, y)*8); C:limb(a, y, min(a+l, x+hw-4), y, .7, .7, S.DARK, { flat = true }); a = a + l + 3 end end end
local function column(x, y0, y1, w, b) local y = y0; while y < y1 do local h = min(y1-y, 18 + floor(rnd(y, x)*12)); C:loft({ {x, y, w}, {x, y+h-1, w} }, STONE, { bias = b + (rnd(y, x+1)-.5)*.14, curve = .92, tex = function(u, v) return (S.fbm(u*3+x, (y+v*h)/6, 80, 3)-.5)*.34 - (v > .93 and .16 or 0) - (abs(abs(u)-.45) < .06 and .14 or 0) end }); y = y + h end
  C:loft({ {x, y1-12, w*1.1}, {x, y1-6, w*1.3}, {x, y1, w*1.45} }, STONE, { bias = b + .08, curve = .8 }); C:loft({ {x, y0, w*1.5}, {x, y0+7, w*1.2} }, STONE, { bias = b + .06, curve = .8 }) end

function K.behind()
  local gap = ({ 220, 250, 270, 290, 230, 260, 280, 240, 236 })[k9]; local n = 0
  for x = 120 + k9*13, W-90, gap do n = n + 1; local hw = ({ 30, 25, 40, 46, 30, 44, 30, 22, 27 })[k9] -- the wall is open: this high up nobody needs a window
    if not near(x, hw) then opening(x, ({ 74, 58, 92, 84, 60, 70, 96, 64, 52 })[k9] + rnd(n, 11)*14, ({ 214, 228, 206, 196, 236, 220, 216, 226, 232 })[k9], hw, KIND[k9], n*7 + k9*31) end
    local cx = x + gap/2; if not near(cx, 8) then column(cx, 34, 303, ({ 10, 11, 14, 13, 8, 10, 13, 9, 10 })[k9], -.12)
      if k9 == 2 then for j = 0, 4 do C:limb(cx-11+j*5, 226, cx-11+j*5+rnd(j, cx)*3, 232 + rnd(j, cx+1)*22, 1.4, .6, S.LINEN, { bias = -.3 }) end end
      if k9 == 7 then for y = 60, 250, 46 do C:loft({ {cx-15, y, 3.4}, {cx+15, y, 3.4} }, S.IRON, { bias = -.06 }); for _, d in ipairs({ -10, 0, 10 }) do C:ball(cx+d, y, 1.6, 1.6, S.IRON, { bias = .16 }) end end end end end
  for i, q in ipairs(list("hugechain")) do for j = 0, 3 do local x0 = q[1] + (q[2] or 1400)*j/3; for t = 0, 22 do local u = t/22; C:ball(x0 + u*300, 60 + sin(u*pi)*58, t%2 == 0 and 8 or 4.4, 5.4, S.IRON, { bias = -.16 }) end end end
  for i, q in ipairs(list("shelves")) do shelf(floor(q[1]), floor(q[2]), 128, 303, i) end
  for i, q in ipairs(list("frames")) do frame(q[1], 152, 24, 104, q[2] or 0, i*5) end
  for i, x in ipairs(list("names")) do names(x, 92, 236, 32) end
  for i, q in ipairs(list("robes")) do for j = 0, floor((q[2] or 90)/26) do robe(q[1] + j*26, 150 + (j%2)*4, 1, i*9 + j) end end
  for i, x in ipairs(list("hoods")) do C:loft({ {x, 34, 15}, {x, 120, 17}, {x, 156, 52}, {x, 168, 56} }, STONE, { bias = -.1, curve = .6 }); C:loft({ {x-58, 171, 4}, {x+58, 171, 4} }, S.IRON, { bias = 0 }); for _, d in ipairs({ -34, -8, 22, 40 }) do chain(x+d, 176, 190 + rnd(d, x)*30, 1.8) end end
  for i, q in ipairs(list("chains")) do chain(q[1], 34, 34 + q[2], 3.6); chain(q[1]+16, 34, 20 + q[2]*.6, 2.2) end
  for i, x in ipairs(list("trees")) do tree(x, 304, 1.05, i*3 + k9, -.12) end
  for i, x in ipairs(list("kings")) do king(x, 303, 1.02, i*13 + k9) end
  for i, x in ipairs(list("roots")) do roots(x, 34, 6, 170, i*11) end end

function K.front()
  for i, x in ipairs(list("graves")) do for j = -2, 2 do if rnd(j, x) > .18 then tomb(x + j*31 + rnd(j, x+1)*9, 304, .82 + rnd(j, x+2)*.42, floor(x) + j*5, -.02) end end end
  for i, x in ipairs(list("standards")) do standard(x, 303, 1, i*7) ; if i%2 == 0 then standard(x+34, 303, .86, i*7+3) end end
  for i, x in ipairs(list("tables")) do block(x-52, 268, x+52, 274, OLD, .1); for _, d in ipairs({ -44, 44 }) do C:limb(x+d, 274, x+d*1.04, 303, 3.4, 3, OLD, { bias = -.08 }) end; for j = -2, 2 do local px = x + j*19; if rnd(j, x) > .5 then kit.skull(px, 262, .8, nil, -.06) else C:loft({ {px, 259, 4}, {px, 263, 3}, {px, 267, 4} }, TARN, { bias = -.06 }) end end end
  for i, q in ipairs(list("bones")) do for j = 0, floor((q[2] or 60)/9) do local px = q[1] + j*9; if rnd(j, q[1]) > .6 then kit.skull(px, 299 - rnd(j, 3)*8, .85, nil, -.08) else C:limb(px-5, 302 - rnd(j, 4)*6, px+7, 300 - rnd(j, 5)*8, 1.3, 1.1, S.BONE, { bias = -.14 }) end end end
  for i, x in ipairs(list("candelabra")) do C:limb(x, 214, x, 298, 1.6, 2, S.IRON, { bias = -.06 }); for _, d in ipairs({ -12, 0, 12 }) do C:limb(x, 292, x+d, 303, 1.6, 1.4, S.IRON, { bias = -.1 }); C:limb(x, 226, x+d, 214, 1.3, 1.2, S.IRON, { bias = -.02 }); C:limb(x+d, 213, x+d, 205 - abs(d)*.2, 2, 1.7, S.LINEN, { bias = -.24 }) end end end

function K.soil() -- slabs with graves between them, and earth where somebody dug
  for x = 0, W-1, 34 do C:begin(); for xx = x, min(W-1, x+33) do for y = 304, 311 do C:add(xx, y, xx == x and -.5 or (xx == x+33 and .5 or 0), y == 304 and -.8 or 0, .8, (rnd(x, 3)-.5)*.16 + (y == 304 and .16 or -.02) + (S.fbm(xx/4, y/3, 14, 2)-.5)*.2) end end; C:finish(STONE, { shadow = .4 }) end
  for i = 0, floor(W/300) do local a = 90 + i*300 + rnd(i, 140)*130; if not near(a+22, 20) then for j = 0, 10 do C:ball(a + j*4.6, 304.4 - sin(j/10*pi)*(3 + rnd(i, 7)*4), 4.4, 3.2, EARTH, { bias = -.02 }) end; if rnd(i, 9) > .5 then tomb(a - 9, 304, .56, i*3, -.06) end end end end
function K.growth(x0, x1, y, seed, dens) -- dust and dry grass, and hands of bone that hold the edge
  for x = x0, x1 do local n = S.fbm(x/21, seed, 60, 3); if n > 1 - dens then local h = S.hash(x, 5, seed); if h > .72 then C:limb(x, y, x + (S.hash(x, 6, seed)-.5)*5, y - 2 - h*4, .7, .4, EARTH, { bias = .1 }) elseif h < .25 then C:ball(x, y, 1.8, 1.2, EARTH, { bias = -.06 }) end end end
  if x1 - x0 > 40 and S.hash(floor(x0), 7, seed) > .74 then local x = x0 + 12 + S.hash(floor(x0), 8, seed)*(x1-x0-24); for j = 0, 3 do C:limb(x+j*2.4, y-1.4, x+j*2.6, y+4.6, .9, .7, S.BONE, { bias = -.12 }) end end end
function K.vine(x, y, len, seed) local h = S.hash(floor(x), floor(y), 71); if len < 10 or h > .62 then return end -- rags and thin chains
  if h < .3 then for yy = y, y+len, 4 do C:ball(x, yy, (floor(yy)//4)%2 == 0 and 1.6 or .9, 2.4, S.IRON, { bias = -.16 }) end else C:loft({ {x, y, 2.6}, {x+(h-.4)*8, y+len*.8, 1.7} }, ROBE, { fold = { 1.6, .5, floor(x) }, tear = .5, seed = floor(x), bias = -.14 }) end end

-- the walls of a wing: columns, bows, and in each a different dead thing
function K.lined(x0, y0, x1, y1, seed)
  local wide = ({ 112, 104, 128, 136, 100, 118, 124, 96, 100 })[k9]; local n = max(1, floor((x1-x0)/wide + .3)); local s = (x1-x0)/n; local y, row = y1, 0
  while y - 84 > y0 do local h = min(176, y - y0); if y - h - y0 < 80 then h = y - y0 end; if h > 216 then h = floor(h/2) end; local top = y - h; row = row + 1
    for j = 0, n-1 do local m = x0 + (j+.5)*s; local t = (S.hash(row, seed, 83) + j*.38 + (S.hash(j, seed+row, 84)-.5)*.12) % 1; local hw = min(26, s/2-14); local base = y - 16
      if hw > 8 and h > 76 then
        if t < .42 then opening(m, top+26, base, min(hw, (h-60)*.4), KIND[k9], seed*5 + j + row*9)
        elseif t < .58 and h > 120 then king(m, y, min(.95, (h-14)/168), seed + j*7 + row)
        elseif t < .7 then ({ function() roots(m, top, 4, h*.7, seed+j) end, function() chain(m-9, top, top+h*.6, 3.4); chain(m+10, top, top+h*.4, 2.4) end, function() for q = -1, 1 do chain(m+q*15, top, top + h*(.3 + .1*abs(q)), 2) end end, function() standard(m, y-1, min(1, h/170), seed+j) end, function() frame(m, top+h*.5, min(20, hw), min(92, h*.55), floor(t*50)%3, seed+j) end, function() tree(m, y, min(1, h/170), seed+j, -.14) end, function() chain(m, top, y-20, 6) end, function() shelf(floor(m-hw), floor(hw*2), floor(top+30), floor(y-1), seed+j) end, function() for q = -1, 1 do robe(m+q*20, top+36, min(.9, h/170), seed+q+j) end end })[k9]()
        elseif t < .84 then hole(m-hw, m+hw, base-38, base); for q = -1, 1 do kit.skull(m + q*hw*.6, base-6, .85, nil, -.1) end; hole(m-hw, m+hw, base-84, base-48); C:limb(m-hw+4, base-51, m+hw-6, base-52, 2, 1.6, S.BONE, { bias = -.16 }); kit.skull(m-hw+6, base-55, .8, nil, -.12); for _, q in ipairs({ base+1, base-46 }) do C:loft({ {m-hw-4, q, 2.6}, {m+hw+4, q, 2.6} }, STONE, { bias = .06 }) end
        else names(floor(m), floor(top+h*.24), floor(top+h*.72), min(24, hw)) end end end
    for j = 0, n do local x = x0 + j*s; if x > x0+6 and x < x1-6 then column(x, top, y, ({ 8, 8, 10, 10, 7, 8, 10, 7, 8 })[k9], -.14) end end
    C:loft({ {x0, top, 3.8}, {x1, top, 3.8} }, STONE, { bias = .02, curve = .7 }); y = top end end
return K
end
