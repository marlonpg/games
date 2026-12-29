-- The Village, one piece per run: --script-param part=smith|tavern|market|vault|lamp|tree|back|ground0 ... ground6
-- Coordinates are those of the level (ground at y = 304). Sizes and colours follow the pictures in concept/.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local PART = app.params.part
-- x, y, width, height of each picture in the level. view/village.gd has the same numbers, and moves each house from here to its place in the street.
local BOX = { smith = {96,96,280,216}, tavern = {408,72,368,240}, market = {824,160,300,152}, vault = {758,200,84,112}, lamp = {364,176,60,136}, tree = {0,0,420,420}, back = {0,120,2580,300},
}
for i = 0, 6 do BOX["ground" .. i] = {490*i,296,490,124} end
local X0, Y0, W, H = table.unpack(BOX[PART])
local C = S.canvas(W, H, -X0, -Y0)

local WOOD  = S.ramp("#0d0b0d", "#1b1418", "#2a1c21", "#3f2523", "#5a3027", "#7a4029", "#9d5532", "#c87a42", "#efa75c")
local BOARD = S.ramp("#0b090c", "#151015", "#21171b", "#302022", "#432a27", "#5c372b", "#7d4b33", "#a86c43")
local SLATE = S.ramp("#0c0b10", "#17151f", "#24212f", "#343049", "#48435f", "#5f5a7d", "#7d7799", "#a89cb4")
local STONE = S.ramp("#0d0c12", "#181722", "#262333", "#353049", "#4a4059", "#655571", "#86708a", "#b18a86", "#e0b087")
local RUST  = S.ramp("#100b0e", "#2b1216", "#4c1a1d", "#722126", "#97292d", "#b53a33", "#d25f3d", "#f0a15c")
local TAN   = S.ramp("#1d1114", "#3b2222", "#61382e", "#8b5641", "#b07a58", "#cfa078", "#e8c79c", "#f8e6c0")
local CREAM = S.ramp("#7a5a3c", "#cfae7c", "#f8dea6", "#fff3d2")
local BRASS = S.ramp("#1b110c", "#3a2416", "#61401f", "#8f6230", "#bd8a47", "#e3b669", "#f9e09c")
local GLASS = S.ramp("#2c1009", "#5c220b", "#8f3e0f", "#bd6018", "#de882c", "#f0b04f", "#fad892")
local COAL  = S.ramp("#3d120e", "#7a240f", "#c23f0e", "#f0691a", "#fca238", "#fed266", "#fff2b4")
local MOSS  = S.ramp("#0f0e10", "#1c1b18", "#2f2a1f", "#4b3e28", "#6f5a30", "#96793a", "#c9a552")
local BLACK = S.DARK
local rnd = function(a, b) return S.hash(a, b or 0, 137) end
local lamps = {}

-- --- building kit -----------------------------------------------------------
local function boards(x0, y0, x1, y1, ramp, bias, pw, inside, seed) -- upright boards, each its own tone
  C:begin()
  for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    if not inside or inside(x, y) then
      local i = floor((x-x0)/pw); local f = (x-x0) - i*pw
      local cut = floor(S.hash(i, seed or 1, 5)*40)
      local part = floor((y + cut)/46); local joint = (y + cut) % 46 < 1
      local tone = (S.hash(i, part, 8 + (seed or 1))-.5)*.26
      local grain = (S.hash(x, floor(y/5), 9) > .8 and -.06 or 0) + (S.hash(floor(f), floor((y+i*7)/11), i) > .86 and -.07 or 0)
      C:add(x, y, f < 1 and -.5 or (f > pw-2 and .4 or 0), 0, .85, tone + grain + ((f < 1 or joint) and -.26 or 0))
    end
  end end
  C:finish(ramp, { bias = bias, shadow = 0 })
end
local function beam(x0, y0, x1, y1, w, ramp, bias) -- squared timber, lit along one edge
  local a = math.atan(y1-y0, x1-x0); local l = sqrt((x1-x0)^2 + (y1-y0)^2)
  C:blade(x0, y0, a, 0, l, function() return -w/2, w/2 end, function(f, k, s)
    local e = (k-.5)*2
    return e*.75, (abs(e) > .72 and (e < 0 and .16 or -.2) or 0) + (S.hash(floor(f/6), floor(s), floor(x0)) > .78 and -.12 or 0) + (S.hash(floor(f/13), 3, floor(y0))-.5)*.14 end, ramp or WOOD, { bias = (bias or 0) })
end
local function roof(A, B, D, E, bias, th, tw, seed) -- slates between the ridge A-B and the eave D-E
  local lu, lv = max(abs(B[1]-A[1]), abs(E[1]-D[1])) + 1, sqrt((D[1]-A[1])^2 + (D[2]-A[2])^2)
  local lv2 = sqrt((E[1]-B[1])^2 + (E[2]-B[2])^2); lv = max(lv, lv2)
  C:begin()
  local nv, nu = floor(lv*1.6), floor(lu*1.6)
  for j = 0, nv do local v = j/nv
    for i = 0, nu do local u = i/nu
      local row = floor(v*lv/th); local fr = v*lv/th - row
      local pos = u*lu/tw + (row%2)*.5 + (S.hash(row, seed, 4)-.5)*.3; local tile = floor(pos); local fu = pos - tile
      local q = S.hash(tile, row, seed)
      if not (row == floor(lv/th) and q > .7 and fr > .2) then
        local x = (A[1] + (B[1]-A[1])*u)*(1-v) + (D[1] + (E[1]-D[1])*u)*v
        local y = (A[2] + (B[2]-A[2])*u)*(1-v) + (D[2] + (E[2]-D[2])*u)*v + (q-.5)*1.4
        local b = (q-.5)*.3 + (fr < .22 and .14 or 0) + (fr > .8 and -.34 or 0) + (fu < .1 and -.22 or 0) + (q > .95 and -.22 or 0)
        C:add(x, y, (q-.5)*.3, -.5, .8, b)
      end
    end end
  C:finish(SLATE, { bias = bias })
end
local function rake(x0, y0, x1, y1) -- edge of a gable: slates on top, a heavy beam under them
  local n = floor(abs(x1-x0)/6); 
  beam(x0, y0+3.6, x1, y1+3.6, 5.4, WOOD, .06)
  for i = 0, n do local k = i/n; C:limb(x0+(x1-x0)*k - 2.6, y0+(y1-y0)*k - .6, x0+(x1-x0)*k + 2.8, y0+(y1-y0)*k - .4 + (rnd(i, floor(x0))-.5)*1.2, 2.1, 2, SLATE, { bias = .08 + (rnd(i, floor(x1))-.5)*.24 }) end
end
local function bricks(x0, y0, x1, y1, ramp, bias, bh, bw, inside, round)
  C:begin()
  for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    if not inside or inside(x, y) then
      local row = floor((y-y0)/bh); local fy = (y-y0) - row*bh
      local sh = (row%2)*bw*.5 + floor(S.hash(row, floor(x0), 3)*3); local col = floor((x-x0+sh)/bw); local fx = (x-x0+sh) - col*bw
      local q = S.hash(col, row, floor(x0)+7)
      local u = ((x-x0)/(x1-x0+1)-.5)*2
      local n = round and u*.7 or 0
      C:add(x, y, n + (fx < 1 and -.4 or (fx > bw-2 and .3 or 0)), fy < 1 and -.5 or (fy > bh-2 and .35 or 0), .8, (q-.5)*.3 + ((fx < 1 or fy < 1) and -.26 or 0) + (S.hash(floor(x/2), floor(y/2), 5)-.5)*.1)
    end
  end end
  C:finish(ramp or STONE, { bias = bias or 0 })
end
local function slab(x0, y0, x1, y1, ramp, bias) -- flat block with a lit top edge
  C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    C:add(x, y, x == floor(x0) and -.6 or (x == floor(x1) and .6 or 0), y == floor(y0) and -.9 or (y == floor(y1) and .8 or 0), .7, (y == floor(y0) and .16 or 0) + (S.hash(floor(x/7), floor(y/3), 6)-.5)*.12) end end
  C:finish(ramp, { bias = bias or 0 })
end
local function fill(inside, x0, y0, x1, y1, ramp, tone, lit) -- flat colour; tone(x, y) from 0 to 1
  local last = {}
  for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do if not inside or inside(x, y) then
    local g = max(.01, min(1, tone(x, y))); g = max(1, math.ceil(g*#ramp - .001))
    last[g] = last[g] or {}; local l = last[g]; l[#l+1] = x; l[#l+1] = y
  end end end
  for g, l in pairs(last) do C:begin(); for i = 1, #l, 2 do C:add(l[i], l[i+1], 0, 0, 1, 0) end; C:finish(ramp, { flat = true, glow = (g-.5)/#ramp, lit = lit }) end
end
local NIGHT = S.ramp("#0a0c11", "#10141b", "#181d26", "#232a35", "#333c49")
local function window(x, y, w, h, cols, rows, dim) -- panes in a timber frame. dim: how bright, 0 when nobody is home
  if dim == 0 then fill(nil, x, y, x+w-1, y+h-1, NIGHT, function(px, py) return .3 + (((px-x) + (py-y)) % 11 < 3 and .3 or 0) - .2*(py-y)/h end) else
  fill(nil, x, y, x+w-1, y+h-1, GLASS, function(px, py) local u, v = (px-x)/w, (py-y)/h
    return (dim or .72) + .22*(1 - abs(u-.5)*2) - .2*v + (S.hash(floor((px-x)/(w/cols)), floor((py-y)/(h/rows)), floor(x))-.5)*.26 end, true) end
  for i = 1, cols-1 do beam(x + w*i/cols, y, x + w*i/cols, y+h, 1.2, WOOD, -.1) end
  for i = 1, rows-1 do beam(x, y + h*i/rows, x+w, y + h*i/rows, 1.2, WOOD, -.1) end
  beam(x-1.5, y-1, x-1.5, y+h+1, 3, WOOD, .02); beam(x+w+.5, y-1, x+w+.5, y+h+1, 3, WOOD, .02)
  beam(x-3, y-1.6, x+w+2, y-1.6, 3, WOOD, .08); beam(x-4, y+h+1, x+w+3, y+h+1, 3.2, WOOD, .14)
  if dim ~= 0 then lamps[#lamps+1] = { x+w/2, y+h/2, max(w, h)*1.7, .3 } end
end
local function banner(x, y, w, l, ramp, seed, rows, mark) -- hanging cloth that ends in a torn point
  C:limb(x-w-4, y, x+w+4, y, 1.6, 1.6, WOOD, { bias = .12 }); C:ball(x-w-4.5, y, 2, 2, BRASS, { bias = .1 }); C:ball(x+w+5, y, 2, 2, BRASS, { bias = .1 })
  C:begin()
  for yy = y+1, y+l+12 do for xx = floor(x-w), floor(x+w) do
    local u = (xx-x)/w; local lim = y + l + 10*(1-abs(u))^.8 - S.hash(floor((xx+seed)/3), seed, 4)*7
    if yy < lim then local f = sin(u*5.4 + seed + (yy-y)*.02)*.5; C:add(xx, yy, f, -.05, .8, (abs(u) > .82 and .12 or 0) + (abs(u) > .74 and abs(u) < .82 and -.16 or 0) - (yy-y)/l*.1) end end end
  C:finish(ramp, { bias = .04 })
  if rows then C:rows(floor(x - #rows[1]/2 + .5), y + floor(l*.3), rows, { g = mark or { S.GOLD, .72 }, k = { BLACK, .4 }, r = { RUST, .5 }, o = { COAL, .6 }, y = { COAL, .85 }, b = { WOOD, .75 } }) end
end
local function lantern(x, y, k, drop) -- k: size
  k = k or 1
  for yy = y - (drop or 8), y-6*k, 3 do C:ball(x, yy, .9, 1.7, S.IRON, { bias = .05 }) end
  C:limb(x, y-7*k, x, y-4*k, .8, 3.6*k, BRASS, { bias = -.06 })
  fill(nil, x-2.6*k, y-4*k, x+2.4*k, y+4*k, GLASS, function(px, py) return 1 - abs(px-x)/(3.4*k)*.42 - abs(py-y)/(5*k)*.3 end, true)
  for _, s in ipairs({ -3.2, 0, 3.2 }) do if s ~= 0 or k > 1.2 then C:limb(x+s*k, y-4*k, x+s*k, y+4*k, .6, .6, BRASS, { bias = -.14, shadow = 0 }) end end
  C:limb(x-3.4*k, y+4.6*k, x+3.4*k, y+4.6*k, 1.1, 1.1, BRASS, { bias = -.04 })
  lamps[#lamps+1] = { x, y, 62*k, .5 }
end
local function barrel(x, y, w, h, tone)
  C:loft({ {x, y-h, w*.8}, {x, y-h*.5, w}, {x, y, w*.82} }, WOOD, { bias = tone or -.06, tex = function(u, v) return ((abs(v-.17) < .05 or abs(v-.83) < .05) and -.3 or 0) + (abs(sin(u*7+x)) < .2 and -.16 or 0) + (S.hash(floor(u*4+9), 2, floor(x))-.5)*.12 end })
  for _, v in ipairs({ .16, .84 }) do C:limb(x-w*.86, y-h*(1-v), x+w*.86, y-h*(1-v), 1.1, 1.1, S.IRON, { bias = -.04 }) end
  C:loft({ {x-w*.72, y-h, 1.8}, {x+w*.72, y-h, 1.8} }, BOARD, { bias = .12 })
end
local function crate(x0, y0, x1, y1, tone)
  boards(x0, y0, x1, y1, BOARD, (tone or 0) + .04, 5, nil, floor(x0))
  beam(x0, y0+1.4, x1+1, y0+1.4, 3, WOOD, .06); beam(x0, y1-1, x1+1, y1-1, 3, WOOD, -.02); beam(x0+1.4, y0, x0+1.4, y1+1, 3, WOOD, .04); beam(x1-.6, y0, x1-.6, y1+1, 3, WOOD, -.04)
end
local function kite(x, y, k, ramp, bias) -- a shield standing on the ground
  C:blade(x, y, pi/2, -13*k, 15*k, function(f) f = f/k; local w = f < -8 and 7.2 + (f+13)*.36 or (f < 0 and 9 or 9*(1-(f/15.4)^2)); return -w*k, w*k end,
    function(f, u, s) local e = (u-.5)*2; f = f/k; return e*.6, (abs(e) > .8 and .2 or -.02) + ((abs(s) < 1.2 or (abs(f+3) < 1.2 and abs(s) < 5.4*k)) and .26 or 0) end, ramp, { bias = bias or 0 })
end
local function pole(x, y0, y1, w) beam(x, y0, x, y1, w or 5, WOOD, .02) end
local function leafs(x, y, n, rx, ry, seed, ramp, lo)
  for i = 1, n do local px, py = x + (rnd(i, seed)-.5)*2*rx, y + (rnd(i, seed+1)-.5)*2*ry
    local v = (lo or .0) + rnd(i, seed+2)*.36 - (py-y)/max(1, ry)*.08
    C:begin(); for _, o in ipairs(rnd(i, seed+3) > .5 and { {0,0},{1,0},{0,1},{1,1},{2,1} } or { {0,0},{1,0},{1,1},{0,-1} }) do C:add(px+o[1], py+o[2], (rnd(i, seed+4)-.5), -.5, .7, v) end; C:finish(ramp or MOSS, { shadow = .7 }) end
end
local function ivy(x, y, len, seed, ramp)
  local px = x
  for i = 0, len do local sx = x + sin(i*.2+seed)*2.4 + sin(i*.07+seed*2)*3; C:limb(px, y+i-1, sx, y+i, .6, .6, MOSS, { bias = -.2 }); px = sx
    if S.hash(i, seed, 5) > .4 then leafs(sx, y+i, 1, 3, 1, seed*7+i, ramp or MOSS, .05) end end
end
local function grass(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/15, seed, 60, 3)
    if n > 1-dens then local k = (n-1+dens)/dens
      for i = 1, 1+floor(k*3) do local h = 2 + rnd(x*3+i, seed)*7*k; C:limb(x, y, x + (rnd(x+i, seed+1)-.5)*5, y-h, .7, .35, MOSS, { bias = .02 + .3*rnd(x+i, seed+2), shadow = .3 }) end end end
end
local function dark(inside, x0, y0, x1, y1) C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do if not inside or inside(x, y) then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(BLACK, { shadow = 0 }) end
local function arched(cx, hw, top, base) return function(x, y) local dx = abs(x+.5-cx); if y > base then return false end; if y < top+hw then return dx*dx + (y+.5-top-hw)^2 < hw*hw end; return dx < hw end end
local function voussoirs(cx, cy, r, w, n, a0, a1, ramp, bias) -- wedge stones around an arch
  for i = 0, n-1 do local a, b = a0 + (a1-a0)*(i+.06)/n, a0 + (a1-a0)*(i+.94)/n
    C:begin(); local q = rnd(i, floor(cx+r))
    for t = 0, 26 do for s = 0, floor(w*1.8) do local an, rr = a+(b-a)*t/26, r + s/1.8; local e = (s/(w*1.8)-.5)*2; local f = (t/26-.5)*2
      C:add(cx+cos(an)*rr, cy+sin(an)*rr, cos(an)*e*.5 + (abs(f) > .85 and f*.4 or 0), sin(an)*e*.5, .8, (q-.5)*.24 + (abs(e) > .85 and -.1 or 0) + (S.hash(floor(rr), floor(an*30), 2)-.5)*.1) end end
    C:finish(ramp or STONE, { bias = bias or 0 }) end
end
local function plinth(x, y) -- stone foot of a fire bowl
  slab(x-10, 299, x+9, 303, STONE, .04); C:loft({ {x, y, 6.5}, {x, (y+300)/2, 5}, {x, 300, 8} }, STONE, { bias = .04, curve = .9 }); slab(x-8, y-2, x+7, y, STONE, .12)
end
local CASTLE = { "g.g.g.g", "ggggggg", ".ggggg.", ".gg.gg.", ".ggggg.", ".gg.gg.", ".ggggg.", ".ggggg.", ".gg.gg.", ".g...g.", "gg...gg", "ggggggg" }
local FLAME = { "...y....", "...yy...", "..yyo...", ".oyyyo..", ".oyyyoo.", "ooyyyyo.", "oyyyyyo.", ".oyyyo..", "b.ooo..b", ".bb..bb.", "...bb...", ".bb..bb.", "b......b" }

if PART == "smith" then
  local function X(a) return 115 + (a-60)/2.6 end
  local function Y(b) return 304 - (690-b)/2.6 end
  -- chimneys behind the roof
  bricks(X(325), Y(196), X(400), Y(300), STONE, -.02, 5, 9, nil, true); slab(X(318), Y(178), X(407), Y(198), STONE, .06); slab(X(330), Y(170), X(395), Y(180), STONE, .0)
  -- the barn on the left
  boards(X(100), Y(385), X(240), Y(682), BOARD, -.1, 7, nil, 3)
  beam(X(100), Y(440), X(225), Y(440), 4, WOOD, -.06); beam(X(100), Y(560), X(225), Y(560), 4, WOOD, -.06); pole(X(106), Y(390), Y(684), 5)
  boards(X(120), Y(470), X(180), Y(684), BOARD, .06, 6, nil, 9); beam(X(122), Y(500), X(178), Y(500), 3, S.IRON, -.04); beam(X(122), Y(640), X(178), Y(640), 3, S.IRON, -.04)
  -- inside: back wall, forge, tools
  boards(X(222), Y(395), X(600), Y(684), BOARD, -.18, 9, nil, 5)
  local gable = function(x, y) local ax, ay = X(432), Y(238); local t = x < ax and (ax-x)/(ax-X(190)) or (x-ax)/(X(655)-ax); return y > ay + t*((x < ax and Y(392) or Y(430))-ay) end
  bricks(X(262), Y(462), X(432), Y(604), S.ramp("#120c0e", "#221518", "#382020", "#542b26", "#74392b", "#9c5133", "#cb7a45", "#f3b36c"), -.06, 6, 11)
  local mouth = arched(X(347), 20.5, Y(498), Y(584))
  fill(mouth, X(290), Y(490), X(405), Y(586), COAL, function(x, y)
    local d = sqrt(((x-X(347))/21)^2 + ((y-Y(572))/30)^2)
    return .96 - d*.55 + (S.hash(floor(x/3), floor(y/3), 21)-.5)*.3 - max(0, (Y(530)-y)/40) end, true)
  voussoirs(X(347), Y(498)+20.5, 20.5, 6, 9, pi, 2*pi, S.ramp("#1b1114", "#3a201f", "#613229", "#8b4a30", "#bb6c3c", "#e79a55"), .06)
  for i = 0, 8 do C:ball(X(302)+i*5, Y(582)-rnd(i,3)*3, 3.2, 2.5, S.ramp("#160c0d", "#2a1413", "#58200f", "#a63a10"), { bias = .1*rnd(i,4) }) end
  slab(X(242), Y(586), X(440), Y(604), STONE, .14); bricks(X(250), Y(606), X(432), Y(684), STONE, -.08, 7, 13)
  for i, a in ipairs({ 468, 488, 508, 530, 552 }) do local x, y = X(a), Y(516); C:limb(x, y, x, y+13+rnd(i,1)*5, .9, .9, WOOD, { bias = .08 })
    if i % 2 == 0 then C:limb(x-3, y+15, x+3, y+15, 1.8, 1.8, S.IRON, { bias = .06 }) else C:limb(x-2, y+14, x-2, y+20, .8, .8, S.IRON); C:limb(x+2, y+14, x+2, y+20, .8, .8, S.IRON) end end
  beam(X(456), Y(514), X(562), Y(514), 3, WOOD, .04)
  -- gable, posts and braces
  boards(X(190), Y(238), X(655), Y(396), BOARD, .0, 8, function(x, y) return gable(x, y) and x > X(196) and x < X(650) end, 7)
  beam(X(432), Y(250), X(432), Y(392), 5, WOOD, .02)
  pole(X(230), Y(388), Y(688), 8.4); pole(X(592), Y(400), Y(688), 8.4); slab(X(212), Y(664), X(248), Y(690), STONE, .04); slab(X(574), Y(664), X(612), Y(690), STONE, .04)
  beam(X(180), Y(390), X(606), Y(390), 7.4, WOOD, .06)
  beam(X(238), Y(462), X(294), Y(402), 4.4, WOOD, .02); beam(X(584), Y(470), X(528), Y(404), 4.4, WOOD, .02); beam(X(612), Y(462), X(642), Y(426), 3.6, WOOD, 0)
  -- the great roof
  roof({X(148), Y(262)}, {X(430), Y(232)}, {X(62), Y(388)}, {X(190), Y(392)}, .0, 6.4, 11, 3)
  C:limb(X(146), Y(258), X(432), Y(228), 2.4, 2.4, SLATE, { bias = .12, tex = function(t) return (t*26 % 1 < .16) and -.3 or 0 end })
  rake(X(432), Y(230), X(188), Y(390)); rake(X(432), Y(230), X(660), Y(432)); C:ball(X(432), Y(230), 4, 4, WOOD, { bias = .1 })
  bricks(X(494), Y(224), X(554), Y(330), STONE, -.02, 5, 9, function(x, y) return y < Y(232) + (x-X(432))*.885 - 2 end, true); slab(X(488), Y(206), X(560), Y(224), STONE, .08)
  -- banner and board
  banner(floor(X(437)), floor(Y(296)), 16, 34, TAN, 5, { ".kkkkkkkkkkkkk", "kkkkkkkkkkkkk.", ".kkkkkkkkkkk..", "...kkkkkkk....", ".....kkkk.....", ".....kkkk.....", "....kkkkkk....", "...kkkkkkkk..." })
  for i, a in ipairs({ 452, 482, 512, 542 }) do local x = floor(X(a)); C:limb(x, Y(398), x, Y(412), .7, .7, S.IRON) -- horseshoes, tongs and a chain on the beam
    if i % 2 == 1 then for k = 0, 9 do local t = pi*(.75 + 1.5*k/9); C:ball(x + cos(t)*3.4, Y(412) + 4 + sin(t)*4, 1.3, 1.3, S.STEEL, { bias = -.24 }) end
    elseif i == 2 then for _, q in ipairs({ -1, 1 }) do C:limb(x+q*2, Y(412), x-q*1.4, Y(412)+9, .9, .9, S.IRON, { bias = .12 }); C:limb(x-q*1.4, Y(412)+9, x+q*.4, Y(412)+13, 1, .8, S.IRON, { bias = .12 }) end
    else for k = 0, 5 do C:ball(x, Y(412)+k*2.8, k%2 == 0 and 1.6 or .9, 1.8, S.IRON, { bias = .14 }) end end end
  lantern(floor(X(270)), floor(Y(490)), 1.4, 28); lantern(floor(X(628)), floor(Y(506)), 1.4, 26)
  -- yard
  local function spear(x0, x1, y1) C:limb(x0, 270, x1, y1, 1.1, 1.1, WOOD, { bias = .1 }); local a = math.atan(y1-270, x1-x0); C:limb(x1, y1+1, x1+cos(a)*2, y1+sin(a)*2, 1.7, 1.7, BRASS); C:blade(x1, y1, a, 1, 14, function(f) local w = f < 5 and f*.72 or 3.6*(14-f)/9; return -w, w end, function(f, k) return (k-.5)*1.4, abs(k-.5) < .12 and .2 or 0 end, S.STEEL, { bias = -.14 }) end
  spear(151, 144, 228); spear(158, 157, 222)
  C:limb(165, 270, 171, 226, 1.3, 1.3, WOOD, { bias = .1 }); C:blade(170.4, 231, .12, -1, 9, function(f) local w = f < 2 and 2.4 or 2.4 + (f-2)*.62; return -w, w end, function(f, k) return (k-.5), f > 6.5 and .24 or 0 end, S.STEEL, { bias = -.34 })
  barrel(X(172), 304, 14, 35, -.02)
  kite(X(273), Y(642), 1, S.STEEL, -.16); kite(X(322), Y(642), 1, RUST, -.12)
  crate(floor(X(546)), floor(Y(638)), floor(X(618)), 303, .02); barrel(X(640), 304, 12, 34, -.08)
  leafs(X(122), Y(395), 34, 22, 5, 40, MOSS, .1); ivy(X(108), Y(400), 52, 3); ivy(X(124), Y(400), 30, 5); leafs(X(110), Y(420), 14, 7, 9, 44, MOSS, .06)
  for r = 0, 2 do for i = 0, 2 - r do local x, y = 105 + i*8.6 + r*4.3, 299.5 - r*7.2 -- firewood for the forge
    C:ball(x, y, 4.3, 4.3, BOARD, { bias = -.1 }); C:begin(); for yy = -4, 4 do for xx = -4, 4 do local d = sqrt((xx+.5)^2+(yy+.5)^2); if d < 3.4 then C:add(x+xx, y+yy, 0, 0, 1, (floor(d*1.1)%2 == 0 and .06 or -.12)) end end end; C:finish(TAN, { bias = -.2, shadow = 0 }) end end
  grass(floor(X(60)), floor(X(260)), 304, 4, .6); grass(floor(X(560)), floor(X(700)), 304, 9, .55)
  lamps[#lamps+1] = { X(347), Y(560), 96, .72 }; lamps[#lamps+1] = { X(490), Y(600), 60, .4 }

elseif PART == "tavern" then
  local function X(a) return 460 + (a-60)/2.6 end
  local function Y(b) return 304 - (735-b)/2.6 end
  -- chimneys
  bricks(X(266), Y(206), X(344), Y(320), STONE, 0, 5, 9, nil, true); slab(X(258), Y(192), X(352), Y(208), STONE, .08); for _, a in ipairs({ 284, 326 }) do C:loft({ {X(a), Y(170), 3.4}, {X(a), Y(192), 4.4} }, RUST, { bias = -.06, curve = .9 }) end
  bricks(X(484), Y(228), X(532), Y(330), STONE, -.02, 5, 8, nil, true); slab(X(478), Y(212), X(540), Y(228), STONE, .08)
  -- upper floor
  boards(X(76), Y(396), X(730), Y(532), BOARD, -.02, 7, nil, 12)
  boards(X(70), Y(300), X(196), Y(400), BOARD, -.02, 7, function(x, y) local a, b = X(122), Y(290); return y > b + abs(x-a)*1.62 end, 13)
  local big = function(x, y) return y > Y(238) + abs(x-X(468))*1.22 end
  boards(X(330), Y(238), X(600), Y(440), BOARD, .02, 7, big, 14)
  -- roofs, from the back to the front
  roof({X(122), Y(284)}, {X(300), Y(300)}, {X(206), Y(392)}, {X(350), Y(396)}, .0, 6, 10, 5)
  roof({X(545), Y(318)}, {X(640), Y(312)}, {X(588), Y(404)}, {X(742), Y(430)}, .02, 6, 10, 9)
  roof({X(286), Y(268)}, {X(466), Y(234)}, {X(238), Y(372)}, {X(338), Y(388)}, .04, 6, 10, 7)
  -- dormers
  local function dormer(a, b) -- a small window with its own roof, standing on the slates. a: middle, b: height of its peak
    boards(X(a-23), Y(b+20), X(a+23), Y(b+62), BOARD, .02, 5, function(x, y) return y > Y(b) + abs(x-X(a))*1.05 end, 3); window(floor(X(a)-4), floor(Y(b+30)), 8, 9, 2, 2, 0); rake(X(a), Y(b), X(a-32), Y(b+34)); rake(X(a), Y(b), X(a+32), Y(b+34)) end
  dormer(222, 306)
  dormer(618, 330)
  C:limb(X(284), Y(266), X(468), Y(231), 2.2, 2.2, SLATE, { bias = .12, tex = function(t) return (t*18 % 1 < .16) and -.3 or 0 end })
  rake(X(468), Y(234), X(320), Y(366)); rake(X(468), Y(234), X(590), Y(396)); rake(X(122), Y(284), X(58), Y(414)); rake(X(122), Y(284), X(206), Y(392))
  -- timber frame and windows of the upper floor
  for _, a in ipairs({ 82, 150, 216, 330 }) do pole(X(a), Y(414), Y(532), 4.6) end; pole(X(724), Y(436), Y(532), 4.6)
  beam(X(76), Y(414), X(346), Y(414), 4, WOOD, .04); beam(X(338), Y(398), X(598), Y(398), 3.4, WOOD, .02); beam(X(468), Y(246), X(468), Y(300), 3.6, WOOD, .02)
  pole(X(434), Y(400), Y(530), 3.6); pole(X(518), Y(400), Y(530), 3.6); pole(X(600), Y(400), Y(530), 4.6)
  window(floor(X(94)), floor(Y(456)), 11, 19, 2, 3, 0); window(floor(X(160)), floor(Y(432)), 11, 25, 2, 3, 0); window(floor(X(244)), floor(Y(424)), 16, 18, 2, 2, .84); window(floor(X(442)), floor(Y(304)), 13, 15, 2, 2, .6); window(floor(X(376)), floor(Y(436)), 14, 19, 2, 2, 0); window(floor(X(452)), floor(Y(420)), 18, 42, 2, 4, .55); window(floor(X(548)), floor(Y(436)), 14, 19, 2, 2, 0); window(floor(X(642)), floor(Y(444)), 12, 17, 2, 2, .5)
  -- ground floor
  boards(X(82), Y(532), X(420), Y(735), BOARD, -.04, 8, nil, 21); boards(X(608), Y(550), X(756), Y(735), BOARD, -.06, 8, nil, 22)
  local room = function(x, y) return x > X(416) and x < X(612) end
  fill(room, X(414), Y(552), X(614), 303, S.ramp("#3a1a12", "#5f2612", "#8a3812", "#b85214", "#db7019", "#f28d24", "#fcae3e", "#fdd16a"), function(x, y)
    local u, v = (x-X(512))/38, (y-Y(612))/36; return .7 - .3*sqrt(u*u+v*v) + ((floor(x/7)%2 == 0) and -.03 or .03) - (y > Y(690) and .22 or 0) + ((x-1)%14 == 0 and -.12 or 0) end, true)
  beam(X(414), Y(690), X(612), Y(690), 2.6, S.ramp("#2a120c", "#4a1e0f", "#7a3210", "#a84d14"), .1)
  for _, q in ipairs({ {428,622,1}, {487,622,1.15}, {546,640,.9}, {590,632,.95}, {462,646,.7}, {524,650,.7} }) do local x, y, k = X(q[1]), Y(q[2]), q[3] -- guests, seen against the light
    local sh = S.ramp("#160b0c", "#24100d", "#3b170d", "#6b2a0f")
    C:ball(x, y+3*k, 4.2*k, 4.8*k, sh, { bias = -.16 }); C:loft({ {x, y+7*k, 5*k}, {x, y+13*k, 8.4*k}, {x, y+27*k, 8*k} }, sh, { bias = -.2, curve = .9 }) end
  for _, a in ipairs({ 446, 470, 512, 534, 570 }) do C:limb(X(a), Y(680), X(a), Y(688), 1.4, 1.4, S.ramp("#35160c", "#7a3511", "#c9701d", "#f7b14a"), { bias = .1 }) end
  window(floor(X(456)), floor(Y(574)), 24, 9, 3, 1, .8)
  window(floor(X(314)), floor(Y(584)), 14, 17, 2, 2, .7)
  beam(X(404), Y(698), X(620), Y(698), 5, WOOD, .02); boards(X(404), Y(704), X(620), 303, BOARD, -.08, 6, function(x) return x < X(420) or x > X(600) or x % 9 < 6 end, 2)
  -- balcony
  slab(X(120), Y(528), X(782), Y(542), WOOD, .06); slab(X(124), Y(542), X(778), Y(558), BOARD, .0)
  for _, r in ipairs({ {124, 236}, {236, 402}, {402, 622}, {622, 776} }) do for a = r[1], r[2], 16 do beam(X(a), Y(482), X(a), Y(528), 2.4, WOOD, .0) end; beam(X(r[1]-6), Y(480), X(r[2]+6), Y(480), 4, WOOD, .12); beam(X(r[1]), Y(508), X(r[2]), Y(508), 2, WOOD, 0); pole(X(r[1]), Y(470), Y(530), 4.4); pole(X(r[2]), Y(470), Y(530), 4.4) end
  pole(X(90), Y(530), Y(735), 6.4); slab(X(90)-5, 297, X(90)+5, 303, STONE, .04)
  for _, a in ipairs({ 168, 402, 622, 742 }) do pole(X(a), Y(556), Y(735), 7.4); slab(X(a)-6, 297, X(a)+5, 303, STONE, .04) end
  for _, q in ipairs({ {402,1}, {622,-1}, {402,-1}, {622,1}, {168,1}, {742,-1} }) do beam(X(q[1])+q[2]*2, Y(612), X(q[1])+q[2]*20, Y(562), 4, WOOD, .04) end
  -- wooden stairs from the street up to the balcony
  local N, sx, sy, run, rise = 12, 417, 304, 5.6, 80/12
  beam(sx+3, sy-6, sx+N*run+1, sy-81, 4, BOARD, -.12) -- the side beam at the back
  for _, a in ipairs({ 448, 468 }) do pole(a, sy - (a-sx)/run*rise + 4, 304, 4); slab(a-4, 300, a+3, 303, STONE, .02) end; beam(449, 300, 467, 262, 2.6, WOOD, -.08)
  for i = 0, N-1 do local x, y = sx + i*run, sy - (i+1)*rise
    dark(nil, x+1.4, y+2, x+run+1, y+rise-1); slab(x-1, y, x+run+3, y+2, WOOD, .16) end
  beam(sx, sy-1, sx+N*run+1, sy-77, 4.6, WOOD, .02)
  for i = 0, 4 do local k = i/4; local x = sx + 3 + k*(N*run-4); local y = sy - 2 - k*77; beam(x, y-24, x, y, i == 0 and 4.4 or 2.6, WOOD, .02) end; C:ball(sx+3, sy-28, 3, 3, WOOD, { bias = .14 })
  beam(sx+2, sy-25, sx+N*run+2, sy-100, 3.4, WOOD, .14)
  C:limb(X(742), Y(566), X(742)+27, Y(566), 1.2, 1.2, S.IRON, { bias = .08 }); C:limb(X(742)+3, Y(566)+11, X(742)+16, Y(566)+1, .9, .9, S.IRON, { bias = .06 }) -- the sign: a mug of beer
  do local x, y = floor(X(742)) + 19, floor(Y(566)) + 14
    for _, q in ipairs({ -6, 6 }) do C:limb(x+q, y-13, x+q, y-8, .7, .7, S.IRON) end
    C:loft({ {x, y-9, 9}, {x, y+4, 9}, {x, y+9, 5} }, BOARD, { bias = .1, curve = .3 }); C:limb(x-9, y-9, x+9, y-9, 1.2, 1.2, WOOD, { bias = .14 })
    C:rows(x-5, y-7, { ".www.....", "wwwwww...", "yoyoy.oo.", "yoyoyo..o", "yoyoyo..o", "yoyoyo.o.", "yoyoyoo..", "yoyoyo...", "ooooo...." }, { w = { CREAM, .95 }, y = { S.GOLD, .85 }, o = { S.GOLD, .5 } }) end
  banner(floor(X(274)), floor(Y(478)), 12, 38, RUST, 3, FLAME)
  lantern(floor(X(191)), floor(Y(590)), 1.3, 13); lantern(floor(X(654)), floor(Y(596)), 1.3, 14)
  -- in front: tables, barrels
  barrel(X(236), 304, 11, 31, -.02); barrel(X(214), 304, 8, 20, .04); barrel(X(728), 304, 11, 31, -.06)
  slab(X(296), Y(678), X(394), Y(688), WOOD, .16); for _, a in ipairs({ 306, 382 }) do pole(X(a), Y(688), Y(735), 4) end; C:limb(X(352), Y(676), X(352), Y(662), 2.4, 2.6, TAN, { bias = .12 }); C:limb(X(326), Y(677), X(334), Y(677), 2, 1.4, BRASS)
  slab(X(552), Y(690), X(640), Y(699), WOOD, .14); for _, a in ipairs({ 562, 630 }) do pole(X(a), Y(699), Y(735), 4) end
  slab(X(404), Y(664), X(446), Y(669), WOOD, .08); pole(X(442), Y(640), Y(735), 3.4); pole(X(408), Y(668), Y(735), 3.4)
  plinth(700, 290); grass(470, 520, 304, 12, .62); grass(730, 766, 304, 13, .6)
  lamps[#lamps+1] = { X(512), Y(640), 88, .5 }; lamps[#lamps+1] = { X(645), Y(700), 70, .5 }; lamps[#lamps+1] = { X(503), Y(430), 40, .22 }

elseif PART == "market" then
  local function X(a) return 836 + (a-960)/2.6 end
  local function Y(b) return 304 - (680-b)/2.6 end
  local CLOTH = S.ramp("#0f0a10", "#22121b", "#3a1a26", "#561f2d", "#742c37", "#963c42", "#b95a50", "#e09a6e")
  -- a dark room under the cloth
  boards(X(1060), Y(440), X(1440), 303, S.ramp("#08070a", "#0f0b10", "#181015", "#24171a", "#38211f", "#583024"), -.12, 8, nil, 3)
  for i = 0, 2 do beam(X(1080), Y(520+i*24), X(1130), Y(520+i*24), 2, WOOD, -.04); for j = 0, 4 do C:limb(X(1086)+j*4.4, Y(516+i*24), X(1086)+j*4.4, Y(508+i*24), 1.5, .9, ({ S.BLOOD, SLATE, MOSS, BRASS, S.STEEL })[1+(i*2+j)%5], { bias = .0 }) end end
  beam(X(1340), Y(552), X(1408), Y(552), 2, WOOD, -.04); for j = 0, 4 do C:ball(X(1346)+j*5.6, Y(544), 2, 2.8, ({ BRASS, S.BLOOD, SLATE, MOSS, S.BONE })[1+j], { bias = .02 }) end
  for _, a in ipairs({ 1172, 1222, 1330 }) do C:limb(X(a), Y(500), X(a), Y(520), .5, .5, BRASS); C:ball(X(a), Y(526), 2.4, 3, a == 1222 and S.BONE or MOSS, { bias = .1 }) end
  -- side awning, shelves and stock
  boards(X(1500), Y(440), X(1628), 303, BOARD, -.16, 7, function(x, y) return y > Y(446) + (x-X(1516))*.55 end, 6)
  crate(floor(X(1456)), floor(Y(566)), floor(X(1520)), floor(Y(612)), -.12); crate(floor(X(1546)), floor(Y(592)), floor(X(1602)), floor(Y(638)), -.12); crate(floor(X(1542)), floor(Y(640)), floor(X(1612)), 303, -.08)
  -- poles and ropes
  for _, q in ipairs({ {1042,392,5.4}, {1116,440,4.6}, {1412,440,4.6}, {1526,384,5.4}, {1624,496,4.4} }) do pole(X(q[1]), Y(q[2]), 304, q[3]) end
  C:begin() -- a cloth roof over the stock, tied from the tall post to the low one
  for x = floor(X(1512)), floor(X(1644)) do local k = (x-X(1512))/(X(1644)-X(1512)); local t = Y(424) + k*28 + sin(k*pi)*3; local b = t + 11 + 3*abs(sin(k*3*pi))
    for y = floor(t), floor(b) do local v = (y-t)/(b-t); C:add(x, y, sin(x*.3)*.35, -.5 + v*.4, .8, (y > b-3 and .16 or 0) + (v < .15 and .12 or 0) - v*.12) end end
  C:finish(CLOTH, { bias = .02 })
  -- the great tent
  local function crest(x) local a = X(1134); local b = X(1276)
    local l, r = X(1012), X(1492)
    if x < a then local k = (a-x)/(a-l); return Y(374) + 26*k^.75 elseif x < b then local k = (x-a)/(b-a); return Y(374)*(1-k) + Y(344)*k + sin(k*pi)*9 else local k = (x-b)/(r-b); return Y(344) + 35*k^.7 end end
  C:begin()
  for x = floor(X(1012)), floor(X(1492)) do local top = crest(x); local seg = (x-X(1012))/16.6; local drop = 7.5*abs(sin(seg*pi))
    local bottom = Y(446) + drop + 5*sin((x-X(1012))/(X(1492)-X(1012))*pi)
    for y = floor(top), floor(bottom) do local v = (y-top)/(bottom-top)
      local rib = sin(x*.16 + v*1.2)*.4 + (abs(x-X(1134)) < 1.2 and .3 or 0) + (abs(x-X(1276)) < 1.2 and .3 or 0)
      local hem = y > bottom-4 and .16 or (y > bottom-6 and -.22 or 0)
      C:add(x, y, rib, -.5 + v*.3, .8, hem + (v < .12 and .1 or 0) - v*.1 + (S.hash(floor(x/5), floor(y/6), 3)-.5)*.08) end end
  C:finish(CLOTH, { bias = .08 })
  for _, q in ipairs({ {1134,374}, {1276,344} }) do C:limb(X(q[1]), Y(q[2])+2, X(q[1]), Y(q[2])-6, 1.4, 1.2, WOOD, { bias = .1 }); C:ball(X(q[1]), Y(q[2])-8, 2.4, 3, BRASS, { bias = .1 }) end
  -- counter
  boards(X(1160), Y(622), X(1398), 303, BOARD, -.04, 7, nil, 8); slab(X(1144), Y(602), X(1410), Y(616), WOOD, .16); for _, a in ipairs({ 1166, 1390 }) do pole(X(a), Y(616), 304, 5) end
  C:begin(); for x = floor(X(1243)), floor(X(1334)) do for y = floor(Y(603)), floor(Y(668)) do local u = (x-X(1288))/17.5; if y < Y(664) - S.hash(floor(x/3), 1, 3)*5 then C:add(x, y, sin(u*7)*.5, -.1, .8, (abs(u) > .84 and .16 or 0) + (y < Y(610) and .16 or 0)) end end end; C:finish(CLOTH, { bias = .1 })
  for _, q in ipairs({ {1176,5,S.BLOOD}, {1192,4,SLATE}, {1346,6,S.BLOOD}, {1362,8,S.STEEL}, {1382,4,BRASS} }) do local x = X(q[1]); C:limb(x, Y(600), x, Y(600)-q[2], 2, 1.6, q[3], { bias = .12 }); C:limb(x, Y(600)-q[2]-1, x, Y(600)-q[2]-3, .8, .8, TAN) end
  C:limb(X(1200), Y(602), X(1216), Y(602), 2.6, 2.6, S.IRON, { bias = .05 })
  -- banners
  C:rows(floor(X(1276))-7, floor(Y(396)), { ".......g.......", "..ggggggggggg..", "..g....g....g..", ".g.g...g...g.g.", ".g.g...g...g.g.", "ggggg..g..ggggg", ".ggg...g...ggg.", "......ggg......" }, { g = { BRASS, .92 } })
  banner(floor(X(1059)), floor(Y(462)), 13, 38, CLOTH, 4, { "....g....", "..ggggg..", ".gg.g.gg.", "gg.ggg.gg", ".gg.g.gg.", "..ggggg..", "....g....", "....g....", "....g...." }, { BRASS, .8 })
  banner(floor(X(1482)), floor(Y(452)), 11, 20, CLOTH, 7, { "..ggg..", ".g.g.g.", "g.ggg.g", ".g.g.g.", "..ggg.." }, { BRASS, .8 })
  lantern(floor(X(1146)), floor(Y(540)), 1.3, 32); lantern(floor(X(1390)), floor(Y(540)), 1.3, 32)
  crate(floor(X(1048)), floor(Y(626)), floor(X(1104)), 303, .02); crate(floor(X(1056)), floor(Y(590)), floor(X(1098)), floor(Y(626)), .0); crate(floor(X(1130)), floor(Y(642)), floor(X(1172)), 303, .06)
  plinth(850, 290)
  C:loft({ {X(1388), Y(632), 3}, {X(1388), Y(644), 6}, {X(1388), Y(664), 8.6}, {X(1388), 303, 7} }, TAN, { bias = -.16, curve = .95 }); C:limb(X(1380), Y(638), X(1396), Y(638), 1.4, 1.4, S.COAT)
  -- a chest you may not touch
  C:loft({ {X(1448), Y(622), 7}, {X(1492), Y(620), 8}, {X(1536), Y(622), 7} }, WOOD, { bias = .06, tex = function(u) return abs(u) > .3 and abs(u) < .4 and -.2 or 0 end }); boards(X(1448), Y(636), X(1536), 303, BOARD, .1, 6, nil, 4)
  for _, a in ipairs({ 1450, 1492, 1533 }) do C:limb(X(a), Y(612), X(a), 303, 1.5, 1.5, BRASS, { bias = -.04 }) end; C:limb(X(1448), Y(638), X(1536), Y(638), 1.2, 1.2, BRASS); C:ball(X(1492), Y(646), 3, 3.4, BRASS, { bias = .14 }); C:ball(X(1492), Y(647), 1, 1.2, BLACK, { shadow = 0 })
  grass(826, 870, 304, 21, .6); grass(1080, 1120, 304, 22, .6)
  lamps[#lamps+1] = { X(1208), Y(580), 34, .3 }; lamps[#lamps+1] = { 850, 284, 60, .5 }

elseif PART == "vault" then -- a small stone strong room with an iron door
  local cx = 800
  bricks(cx-27, 236, cx+27, 300, STONE, -.04, 8, 14)
  bricks(cx-34, 210, cx+34, 234, STONE, .0, 7, 13, function(x, y) return y > 212 + abs(x+.5-cx)*.62 end)
  for _, s in ipairs({ -1, 1 }) do bricks(cx+s*27-5, 238, cx+s*27+5, 297, STONE, .06, 10, 11); C:limb(cx, 210, cx+s*37, 233, 2.4, 2.4, STONE, { bias = .12 }) end
  slab(cx-37, 233, cx+36, 238, STONE, .12); slab(cx-36, 296, cx+35, 303, STONE, .06); C:ball(cx, 208, 3.4, 3.4, STONE, { bias = .1 })
  C:ball(cx, 224, 4.6, 4.6, BRASS, { bias = .02 }); C:rows(cx-1, 221, { "kkk", "kkk", ".k.", ".k.", "kkk" }, { k = { BLACK, .4 } })
  local door = arched(cx, 16, 243, 296)
  voussoirs(cx, 259, 17, 5, 7, pi, 2*pi, STONE, .14); dark(arched(cx, 18, 241, 296), cx-19, 240, cx+19, 296); boards(cx-16, 243, cx+15, 296, S.IRON, .06, 8, door, 3)
  for _, y in ipairs({ 256, 288 }) do C:limb(cx-15, y, cx+14, y, 1.7, 1.7, S.STEEL, { bias = -.2 }); for k = -2, 2 do C:dot(cx+k*6, y, S.STEEL, { flat = true, glow = .8 }) end end
  for i = 0, 7 do local a = i/8*2*pi; C:limb(cx, 272, cx+cos(a)*7.4, 272+sin(a)*7.4, 1, 1, BRASS, { bias = .02 }) end
  C:ball(cx, 272, 5, 5, BRASS, { bias = .1 }); C:ball(cx, 272, 2, 2, BLACK, { shadow = 0 })
  lantern(cx-27, 270, 1, 10); lantern(cx+27, 270, 1, 10); grass(764, 772, 304, 51, .7); grass(829, 838, 304, 52, .7)

elseif PART == "lamp" then
  local x = 382
  pole(x, 186, 304, 5); slab(x-6, 298, x+5, 303, STONE, .06); beam(x-9, 193, x+34, 193, 4.4, WOOD, .1); beam(x+2, 212, x+18, 195, 3, WOOD, .04); C:ball(x, 184, 3, 3, WOOD, { bias = .12 })
  lantern(x+28, 214, 1.7, 20); grass(368, 404, 304, 41, .8); ivy(x-3, 230, 50, 6)

elseif PART == "tree" then -- the red tree, close to the eye
  local BARK = S.ramp("#08070a", "#0f0b0f", "#191115", "#28191b", "#3f2523", "#61352a", "#8d4c33")
  local RED = S.ramp("#120a0d", "#241014", "#3a161a", "#541d1f", "#6f2723", "#8c3529", "#ab4a31", "#c96a41")
  local tips = {}
  local function limb(x, y, a, l, r, seed, deep)
    local n = 5; local px, py = x, y
    for i = 1, n do a = a + (rnd(seed*7+i, 3)-.5)*.5; local nx, ny = px + cos(a)*l/n, py + sin(a)*l/n; local r1 = r*(1-.1*i)
      C:limb(px, py, nx, ny, r*(1-.1*(i-1)), r1, BARK, { bias = -.02, tex = function(t, s) return .1*sin(s*9 + t*3 + i) + (S.hash(floor(t*9), floor(s*4), seed+i)-.5)*.16 end }); px, py = nx, ny
      if deep > 0 and i > 1 and rnd(seed+i, 9) > .3 then limb(px, py, a + (rnd(seed+i, 4) > .5 and .8 or -.8)*(0.6+rnd(seed+i,5)*.6), l*.52, r1*.55, seed*3+i, deep-1) end end
    tips[#tips+1] = { px, py }
  end
  C:loft({ {-26, 430, 92}, {-16, 370, 60}, {-9, 312, 41}, {-4, 240, 25}, {6, 180, 19}, {4, 120, 21}, {-6, 70, 26} }, BARK, { bias = -.02, curve = .95, tex = function(u, v) return .16*sin(u*11 + sin(v*9)*1.6) + (S.fbm(u*4, v*30, 5, 2)-.5)*.2 end })
  limb(10, 104, -.5, 170, 13, 5, 3); limb(14, 84, -.16, 260, 11, 11, 3); limb(6, 70, -.9, 110, 10, 23, 2); limb(12, 140, -.2, 90, 6, 31, 2)
  for i, t in ipairs(tips) do for j = 1, 3 do leafs(t[1] + (rnd(i,j)-.5)*16, t[2] + (rnd(i,j+5)-.5)*12, 22, 14, 8, i*31+j*7, RED, -.06 + rnd(i, j+9)*.24) end end
  for i = 1, 26 do local x = rnd(i, 71)*300; leafs(x, rnd(i, 72)^2*26, 26, 20, 8, i*17, RED, -.1 + rnd(i, 73)*.2) end
  for i = 1, 5 do ivy(40 + rnd(i, 91)*150, 70 + rnd(i, 92)*26, 14 + floor(rnd(i, 93)*26), i, BARK) end

elseif PART == "back" then -- hill, fence and dead houses behind the street, further away
  local HILL = S.ramp("#0b0d12", "#11141b", "#171b23", "#1f242d", "#282e38", "#343b46", "#464d57")
  local function top(x) return 240 - 16*math.exp(-((x-470)/190)^2) - 8*math.exp(-((x-1010)/150)^2) + 6*math.exp(-((x-760)/90)^2) - 16*S.fbm(x/60, 2, 8, 3) end
  for _, q in ipairs({ {366, 44, 20, 1}, {1010, 40, 18, -1} }) do local x, w, h, s = q[1], q[2], q[3], q[4]; local y = top(x + w/2) -- far huts, drawn before the hill so that they stand in it
    slab(x + (s > 0 and w-13 or 6), y-h-15, x + (s > 0 and w-7 or 12), y-h, HILL, .0); boards(x, y-h, x+w, y+14, HILL, -.06, 6, nil, x)
    C:begin(); for yy = floor(y-h-13), floor(y-h+2) do local k = (yy-(y-h-13))/15; for xx = floor(x + 7*(1-k) - 4), floor(x + w - 7*(1-k) + 4) do C:add(xx, yy, 0, -.5, .8, ((yy-floor(y)) % 4 == 0 and -.16 or 0) + (S.hash(floor(xx/5), floor(yy/4), x)-.5)*.14) end end; C:finish(HILL, { bias = .02 })
    fill(nil, x+9, y-h+7, x+13, y-h+12, GLASS, function() return .5 end, true); fill(nil, x+w-15, y-h+7, x+w-11, y-h+12, GLASS, function() return .42 end, true) end
  local MIST = S.ramp("#18202b", "#202a37", "#2a3543", "#354252", "#425062", "#506073")
  C:begin(); for x = 0, 2579 do local t = top(x); for y = floor(t), 330 do local v = (y-t)/70
    C:add(x, y, (top(x+2)-top(x-2))*.2, -.5, .8, (y < t+2 and .16 or 0) + (S.hash(floor(x/6), floor(y/4), 3)-.5)*.12 + (S.fbm(x/22, y/9, 4, 3)-.5)*.3) end end; C:finish(HILL, { bias = -.16 })
  for i = 0, 96 do local x = 330 + i*17; if S.hash(i, 2, 4) > .14 and not (x > 352 and x < 420) and not (x > 996 and x < 1060) then local y = top(x); C:limb(x, y+3, x + (S.hash(i,3,4)-.5)*4, y-16, 1.6, 1.3, HILL, { bias = -.22 }); if S.hash(i, 5, 4) > .2 then local y2 = top(x+17); C:limb(x-1, y-11, x+18, y2-11, 1.1, 1.1, HILL, { bias = -.2 }); C:limb(x-1, y-5, x+18, y2-5, 1, 1, HILL, { bias = -.22 }) end end end
  for x = 0, 2579 do local d = 252 + 10*sin(x/70) + 20*(S.fbm(x/50, 1, 9, 3)-.5); for y = floor(d), 419 do local v = (y-d)/54 + (S.hash(x, y, 1)-.5)*.0 + ((x+y)%2 == 0 and .06 or -.06); local k = (y*1640); if v > .12 then C:dot(x, y, MIST, { flat = true, glow = max(.05, min(.99, v*.8, 1.02 - (y - 318 + (S.fbm(x/40, y/16, 21, 3)-.5)*60)/88 + ((x+y)%2 == 0 and .04 or -.04))) }) end end end

else -- the bridge the village stands on, and the hill of rock and earth that carries the tower
  local WARM = S.ramp("#141119", "#251b22", "#3d2a30", "#5d3f3a", "#8b5a3e", "#b9733f", "#dc974e", "#f8bd74")
  local arches = {}; for i = 0, 10 do arches[#arches+1] = 66 + i*131 end
  local function open(x, y) for _, a in ipairs(arches) do local dx, r = abs(x+.5-a), 46; if dx < r and y > 336 + r - sqrt(r*r - dx*dx) then return true end end; return false end
  bricks(X0 - X0%36, 312, X0+W+36, 420, STONE, -.14, 11, 18, function(x, y) return x < 1482 and not open(x, y) and x >= X0 and x < X0+W end)
  for _, a in ipairs(arches) do if a > X0-70 and a < X0+W+70 then -- thickness of the vault, then its wedge stones
    C:begin(); for x = floor(a-46), floor(a+46) do for y = 336, 420 do if open(x, y) and not open(x-9, y-7) then C:add(x, y, -.4, .5, .5, (S.hash(floor(x/6), floor(y/9), 3)-.5)*.2) end end end; C:finish(STONE, { bias = -.34 })
    voussoirs(a, 382, 46, 9, 13, pi, 2*pi, STONE, -.04)
    bricks(a+53, 366, a+78, 420, STONE, -.04, 11, 13, nil, true); slab(a+50, 358, a+81, 366, STONE, .04)
    for i = 1, 9 do C:ball(a + 65 + (rnd(i, a)-.5)*40, 420 - rnd(i, a+1)*16, 5, 4, STONE, { bias = -.24 }) end
  end end
  local function edge(y) return 1462 - (y-312)*.12 + 9*(S.fbm(y/14, 3, 91, 3)-.5) end -- where the bridge meets the hill
  if X0 + W > 1432 then
    local ROCK = S.ramp("#0b0a10", "#15131d", "#211e2b", "#302b3c", "#433b4f", "#5a4e60", "#786672", "#a08680")
    local SOIL = S.ramp("#0e090a", "#1b1213", "#2b1c1a", "#3d2821", "#533729", "#6e4a33", "#8f6442")
    local function soil(x) return 372 + 44*(S.fbm(x/46, 2, 92, 3)-.5) - 46*math.exp(-((x-1458)/34)^2) end -- earth lies on the rock
    C:begin() -- rock: broken blocks, each with its own face
    for y = 312, 420 do for x = max(X0, floor(edge(y))), X0+W-1 do
      local gx, gy = x/27, (y + 5*sin(x/40))/17; local cx, cy = floor(gx), floor(gy); local d1, d2, id, dx, dy = 9, 9, 0, 0, 0
      for j = -1, 1 do for i = -1, 1 do local a, b = cx+i, cy+j; local px, py = a + .15 + .7*S.hash(a, b, 93), b + .15 + .7*S.hash(a, b, 94); local ex, ey = gx-px, gy-py; local d = sqrt(ex*ex + ey*ey)
        if d < d1 then d2 = d1; d1, id, dx, dy = d, a*31+b, ex, ey elseif d < d2 then d2 = d end end end
      local crack = d2 - d1
      C:add(x, y, dx*.8 + (S.hash(id, 1, 95)-.5)*.7, dy*1.1 - .25 + (S.hash(id, 2, 95)-.5)*.5, .8, (crack < .07 and -.4 or (crack < .15 and dy < 0 and .12 or 0)) + (S.fbm(x/9, y/6, 96, 3)-.5)*.3 - max(0, (y-350)/70)*.34) end end
    C:finish(ROCK, { bias = -.02 })
    C:begin() -- earth
    for x = max(X0, 1448), X0+W-1 do for y = 306, floor(soil(x)) do if x > edge(y) + 2 then
      local v = (y-306)/(soil(x)-306); C:add(x, y, (S.fbm(x/7, y/5, 97, 2)-.5)*.8, -.2, .8, (S.fbm(x/16, y/5 + S.fbm(x/40, 1, 90, 2)*3, 98, 3)-.5)*.62 + (S.hash(x//2, y//2, 99) > .95 and .2 or 0) + (y < 318 and .1 or 0) - v*.26) end end end
    C:finish(SOIL, { bias = -.02 })
    for i = 0, 330 do local x = 1474 + (i*61.7 + rnd(i, 101)*9) % 1930; if x > X0-20 and x < X0+W+20 then -- stones, roots and old bones in the earth
      local y, k = 322 + rnd(i, 102)*(soil(x)-326), rnd(i, 103)
      if k > .36 then local w = 2 + rnd(i, 104)^2*8; C:ball(x, y, w, w*(.5 + rnd(i, 105)*.25), ROCK, { bias = .06 - (y-320)/300 })
      elseif k > .31 then C:limb(x, y, x+8, y+1.5, .9, .9, S.BONE, { bias = -.2 }); C:ball(x, y, 1.5, 1.5, S.BONE, { bias = -.2 }); C:ball(x+8, y+1.6, 1.5, 1.5, S.BONE, { bias = -.24 })
      elseif k > .28 then C:ball(x, y, 4, 3.8, S.BONE, { bias = -.2 }); C:limb(x, y+3.4, x+2, y+3.6, 1.8, 1.6, S.BONE, { bias = -.24 }); C:ball(x-1, y+.6, 1.1, 1.2, BLACK); C:ball(x+2, y+.6, 1, 1.2, BLACK)
      else local px, py, a = x, 312, pi/2 + (rnd(i, 106)-.5); for q = 1, 13 do a = a + (rnd(i*20+q, 107)-.5)*.9; a = max(.5, min(2.6, a)); local nx, ny = px + cos(a)*4, py + sin(a)*4; C:limb(px, py, nx, ny, 1.9 - q*.14, 1.8 - q*.14, S.ramp("#120c0c", "#251816", "#3c2620", "#5a3a2b", "#7d5338"), { bias = .06 }); px, py = nx, ny end end end end
  end
  -- cobbles, warm from all the fires
  local lit = { {250,1}, {510,.7}, {784,1}, {850,1}, {1050,.6}, {1180,1}, {1290,.7}, {1520,.6}, {1938,1}, {2005,1}, {2072,1} }
  C:begin()
  for y = 303, 312 do for x = X0, X0+W-1 do if x < 1466 + S.hash(floor(y/3), 1, 111)*8 or abs(x-2005) < 98 + S.hash(floor(y/3), 2, 111)*12 then local row = y < 306 and 0 or (y < 310 and 1 or 2); local w = 13 - row; local col = floor((x + row*6 + floor(S.hash(row, 1, 2)*4))/w); local f = (x + row*6 + floor(S.hash(row, 1, 2)*4)) % w
    local heat = 0; for _, q in ipairs(lit) do heat = max(heat, q[2]*max(0, 1-abs(x-q[1])/115)) end
    C:add(x, y, f < 1 and -.4 or (f > w-2 and .3 or 0), y == 303 and -.7 or 0, .8, (S.hash(col, row, 5)-.5)*.2 + ((f < 1 or y == 306 or y == 310) and -.22 or 0) + (y < 306 and .2 or -.02) + heat*(y < 306 and .13 or .05)) end end end
  C:finish(WARM, { bias = -.1 })
  local function path(x) return x > 1462 and abs(x-2005) > 94 end
  if X0 + W > 1462 then
    C:begin()
    for x = max(X0, 1462), X0+W-1 do if path(x) then for y = 303 + (S.hash(floor(x/5), 3, 111) > .7 and 1 or 0), 312 do
      local heat = max(0, 1-abs(x-1938)/170, 1-abs(x-2072)/170)
      C:add(x, y, (S.noise(x/5, y/3, 112)-.5)*.6, y < 305 and -.7 or 0, .8, (S.fbm(x/9, y/3, 113, 3)-.5)*.4 + (y < 305 and .2 or -.04 - (y-305)*.02) + heat*.1) end end end
    C:finish(S.ramp("#171013", "#291b1b", "#402a24", "#5c3d2e", "#7e543a", "#a87047", "#d69556"), { bias = -.06 })
    for i = 0, 135 do local x = 1468 + i*14.7 + rnd(i, 114)*8; if path(x) and x < X0+W+6 and x > X0-6 then C:ball(x, 306 + rnd(i, 115)*4, 1.5 + rnd(i, 116)*2, 1.2 + rnd(i, 117), STONE, { bias = .02 }) end end
    for x = max(X0, 1464), X0+W-1 do if path(x) and S.fbm(x/19, 5, 118, 3) > .42 then -- turf that hangs over the edge
      local l = 2 + rnd(x, 119)*5; C:limb(x, 311, x + (rnd(x, 120)-.5)*3, 311 + l, .8, .4, MOSS, { bias = -.04 + rnd(x, 121)*.22, shadow = .5 }) end end
  end
  if X0 < 1460 then C:loft({ {X0-4, 313, 2}, {min(1460, X0+W+4), 313, 2} }, STONE, { bias = -.04 }) end
  grass(X0, min(X0+W-1, 1462), 304, 77, .42); grass(max(X0, 1468), min(X0+W-1, 1906), 304, 78, .6); grass(max(X0, 2106), X0+W-1, 304, 79, .6)
  local DEAD = S.ramp("#120d0d", "#231716", "#38211c", "#532f24", "#6f412d")
  for i = 0, 420 do local x = 2420 + (i*37.3 + rnd(i, 122)*11) % 990; if x > X0-4 and x < X0+W+4 and rnd(i, 123) < (x-2380)/200 then -- fallen leaves in the forest
    local y = 303 + rnd(i, 124)^2*8; C:begin(); C:add(x, y, 0, -.6, .7, rnd(i, 125)*.3); C:add(x+1, y, 0, -.4, .7, rnd(i, 125)*.3); if rnd(i, 126) > .5 then C:add(x+1, y+1, .3, 0, .7, 0) end; C:finish(DEAD, { shadow = .5 }) end end
  for x = X0 - X0%41, X0+W, 41 do local q = rnd(x, 5); local far_side = x > 1402; if not far_side and q > .46 then local px = x + q*24; leafs(px, 312 + q*3, 26, 15, 5, x+3, MOSS, .02 + rnd(x, 8)*.12); for j = 0, 3 do if rnd(x+j, 6) > .44 then ivy(px-14+j*9, 313, 14 + floor(rnd(x+j, 7)*46), x+j) end end end end
end

for _, q in ipairs(lamps) do q[3], q[4] = q[3]*.9, q[4]*.62 end
if #lamps > 0 then C:bake(lamps) end
for _, q in ipairs(lamps) do print(string.format("%s %d %d %d %.2f", PART, floor(q[1]), floor(q[2]), floor(q[3]), q[4])) end
local img, nor, lit = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
local far = PART == "back" or PART:match("^ground")
C:render(img, nor, 0, 0, { noline = far and true or nil, dither = .16, lit = lit })
local out = "village_" .. PART
img:saveAs(ROOT .. "/assets/sprites/" .. out .. ".png"); nor:saveAs(ROOT .. "/assets/sprites/" .. out .. "_n.png"); lit:saveAs(ROOT .. "/assets/sprites/" .. out .. "_lit.png")
local s = Sprite(W, H); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. out .. ".aseprite")
print(out)
