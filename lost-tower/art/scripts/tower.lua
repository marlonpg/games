-- The great tower, in 14 strips from top to bottom: --script-param part=0 ... 13
-- The wall is a relief: surface() says how far each point comes out of the wall. Light, shadows and the glow of
-- the fires are worked out from that, so columns, cornices and arches have real depth.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt, exp = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt, math.exp
local PART = tonumber(app.params.part)
local fh = io.open(ROOT .. "/art/levels.json"); local cx = floor(json.decode(fh:read("a")).village.door_x); fh:close()
local W, H = 900, 428
local X0, Y0 = cx - 450, -5680 + 428*PART -- where this strip sits in the level. view/main.gd has the same numbers
local G = 304 -- the ground
local STONE = S.ramp("#0b0a10", "#16151f", "#22212e", "#312e3e", "#433e4f", "#595162", "#746876", "#948487", "#bba69b")
local MOSS = S.ramp("#0f0e10", "#1c1b18", "#2f2a1f", "#4b3e28", "#6f5a30", "#96793a", "#c9a552")
local LIT = S.ramp("#3a130c", "#6b2414", "#b34a1c", "#e58a33", "#f8c361", "#ffeaa8")
local CROWN = S.ramp("#4a0d12", "#a3231d", "#e8502c", "#ffb066")
local WARM = S.ramp("#150c0d", "#2b1613", "#4a2519", "#73391f", "#a35628", "#d07f3a", "#f0ac5c", "#ffd894") -- stone beside a fire
local ROOM = S.ramp("#0c070a", "#170c0d", "#28120f", "#421b11", "#672a14", "#944017", "#c4611f")
local HALL = S.ramp("#08060a", "#120c10", "#1e1317", "#321c1c", "#4e2a20", "#7a4022", "#ad6227", "#dd923b", "#ffca6e", "#fff0b8")
local PALE = S.ramp("#3a1c1c", "#6e4a40", "#a5836c", "#cdb494", "#e8d8b8")
local C = S.canvas(W, H, -X0, -Y0)
local kit = dofile(ROOT .. "/art/scripts/kit.lua")(S, C, MOSS, H)
local vine, growth, skull, candle = kit.vine, kit.growth, kit.skull, kit.candle
local rnd = function(i, s) return S.hash(i, s or 0, 91) end
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }
local function dith(x, y) return BAYER[(y%4)*4 + x%4]/16 - .5 end
local pc = app.pixelColor
local function haze(ramp, k) -- stone far above takes the colour of the dusk
  local r, hz = {}, S.ramp("#23222e", "#2f2d3b", "#3c3949", "#4b4656", "#5d5664", "#716872", "#887c82", "#a39491", "#c0ada1", "#d2c0b0")
  for i, c in ipairs(ramp) do local h = hz[min(#hz, i)]
    local function m(f) return floor(f(c)*(1-k) + f(h)*k + .5) end
    r[i] = pc.rgba(m(pc.rgbaR), m(pc.rgbaG), m(pc.rgbaB), 255) end
  return r
end

-- Ten sections, one for every ten floors: bottom, top, radius below and above, scale, haze, stones, and their style.
-- pairs: how often a high and a low floor repeat. bay: width of one arch. fire, stat, glass: how many arches have what.
local T = {
  { 306,   -240, 400, 372, 1,   0,   { 9, 13, 14, 28 }, bay = 62, arch = "round", col = "round", fire = .42, stat = 0, glass = 0, low = "carved", top = "crenel" },
  { -215,  -800, 334, 316, .92, .04, { 8, 12, 13, 25 }, pairs = 4, bay = 66, arch = "round", col = "round", fire = .2, stat = .1, glass = .12, low = "twins", top = "rail" },
  { -775, -1370, 304, 288, .88, .07, { 8, 11, 12, 24 }, pairs = 4, bay = 60, arch = "round", col = "flat", fire = .16, stat = .1, glass = .1, low = "panel", top = "crenel" },
  { -1345, -1950, 278, 264, .82, .1, { 7, 10, 11, 22 }, pairs = 5, bay = 52, arch = "point", col = "flat", fire = .13, stat = .05, glass = 0, low = "carved", top = "spikes" },
  { -1925, -2530, 256, 242, .78, .13, { 7, 10, 11, 21 }, pairs = 5, bay = 50, arch = "round", col = "round", fire = .3, stat = 0, glass = 0, low = "oculus", top = "crenel" },
  { -2505, -3110, 236, 224, .74, .16, { 6, 9, 10, 20 }, pairs = 5, bay = 46, arch = "point", col = "round", fire = .1, stat = .22, glass = 0, low = "twins", top = "spikes" },
  { -3085, -3680, 218, 206, .7,  .19, { 6, 9, 10, 19 }, pairs = 5, bay = 44, arch = "twin", col = "flat", fire = .16, stat = 0, glass = .1, low = "panel", top = "rail" },
  { -3655, -4240, 202, 192, .66, .22, { 6, 9, 9, 18 }, pairs = 5, bay = 42, arch = "round", col = "flat", fire = .13, stat = .12, glass = 0, low = "carved", top = "crenel" },
  { -4215, -4790, 188, 178, .64, .25, { 6, 8, 9, 17 }, pairs = 5, bay = 40, arch = "point", col = "round", fire = .14, stat = .1, glass = .3, low = "oculus", top = "rail" },
  { -4765, -5900, 174, 164, .62, .28, { 6, 8, 9, 17 }, pairs = 9, bay = 38, arch = "point", col = "round", fire = .14, stat = .12, glass = .2, low = "twins", top = "spikes" },
}
local HMIN = {}
for i, t in ipairs(T) do
  t.i, t.y0, t.y1, t.r0, t.r1, t.sc = i, t[1], t[2], t[3], t[4], t[5]
  t.ramp = haze(STONE, t[6]); t.lv = {}
  local at = 0
  local function add(kind, h) t.lv[#t.lv+1] = { kind = kind, a = at, b = at + h, h = h, n = #t.lv+1 }; at = at + h end
  local all = t.y0 - t.y1 - floor(16*t.sc)
  if i == 1 then for _, q in ipairs({ {"gate",230}, {"ledge",17}, {"tall",98}, {"ledge",11}, {"low",36}, {"ledge",13}, {"tall",84}, {"ledge",11} }) do add(q[1], q[2]) end; add("low", all - at)
  else local p = all/t.pairs
    for k = 1, t.pairs do local e = floor(p*k); add("tall", floor(p*.6)); add("ledge", floor(8*t.sc + 1.5)); add("low", floor(p*.23)); if k < t.pairs then add("ledge", e - at) else add("low2", e - at) end end
  end
  add("crown", 60)
end
local function level(t, v) for _, l in ipairs(t.lv) do if v < l.b then return l end end return t.lv[#t.lv] end
local function R(t, y) return t.r1 + (t.r0-t.r1)*max(0, min(1, (y-t.y1)/(t.y0-t.y1))) + (t.i == 1 and y > 262 and ((y-262)/42)^2*10 or 0) end
local function rise(t, y) return R(t, y)*.11*max(0, min(1, (G-y)/520)) end -- rings above the eye curve upward
local function put(t, a, h) -- where a point of the wall is on the screen
  local y = h; for _ = 1, 3 do y = h - rise(t, y)*cos(a) end
  return cx + sin(a)*R(t, y), y
end
local function snap(t, h, kind) -- the floor of the nearest storey of that kind
  local best, l0 = 1e9, nil
  for _, l in ipairs(t.lv) do if l.kind == kind and abs(t.y0 - l.a - h) < best then best, l0 = abs(t.y0 - l.a - h), l end end
  return t.y0 - l0.a, l0
end

-- How far a ledge comes out, from its bottom to its top
local function ledge(k, sc) -- k: 0 to 1
  return sc*(k < .3 and 3 or (k < .5 and 7 or (k < .68 and 10 or (k < .9 and 14 or 12))))
end
local function ring(t, v)
  local l = level(t, v)
  if l.kind == "ledge" then return ledge((v-l.a)/l.h, t.sc*(t.i == 1 and l.n == 2 and 1.25 or 1)) end
  if l.kind == "crown" then return t.sc*(v < l.a + 16*t.sc and 12 or 0) end
  if t.i == 1 and v < 12 then return v < 5 and 6 or 3 end
  return 0
end
local function opening(q, s, hw, spring, kind) -- distance from the edge of an arched opening, negative inside
  q = abs(q)
  if kind == "twin" then q = abs(q - hw*.5); hw = hw*.42 end
  if s < spring then return q - hw end
  if kind == "point" then local r = hw*1.7; return sqrt((q + r - hw)^2 + (s-spring)^2) - r end
  return sqrt(q*q + (s-spring)^2) - hw
end
local function rows(kind, hw) return kind == "point" and hw*1.55 or (kind == "twin" and hw*.45 or hw) end -- height of the arch above its spring

-- What is inside an arch. Every bay of every floor has its own.
local function inside(t, l, bay)
  if t.i == 1 and l.n == 3 and bay == 0 then return "rose" end
  if t.i == 3 and l.n == 5 then return "king" end
  if t.i == 7 and bay == 0 and l == select(2, snap(t, -3385, "tall")) then return "door" end
  local v = S.hash(bay, l.n, 300 + t.i)
  if v < t.fire then return "fire" elseif v < t.fire + t.stat then return "statue" elseif v < t.fire + t.stat + t.glass then return "glass" end
  return v > .82 and "blind" or "dark"
end

local fires = {}
local lamps = {} -- light that falls on the stone: x, y, how far in front, radius, strength
-- Depth, tone, what it is made of, glow. u goes around the wall, v goes up.
local function wall(t, u, v, h)
  local l = level(t, v); local s, sc, i = v - l.a, t.sc, t.i
  local W2 = t.bay/2
  if i == 5 then -- something tore this side open
    local dx, dy = (u - 62)/88, (h + 2270)/112; local e = dx*dx + dy*dy + (S.fbm(u/17, h/15, 216, 4)-.5)*1.3
    if e < .8 then return -30, 0, "hole" elseif e < 1.02 then return -14*(1.02-e)/.22, -.2 end
  elseif i == 9 and abs(u) < 158 and h > -4576 and h < -4372 then -- the hall with the high windows
    local k = max(-2, min(2, floor(u/62 + .5))); local q, y = u - k*62, -4392 - h
    local top = 166 - (min(1, abs(q)/17))^1.6*40; local e = max(abs(q) - 17, y - top, -y)
    if e < 0 then
      if abs(abs(q)-8.5) < 1.1 or abs(q) < .8 or (y % 21) < 1.5 then return -6, -.1 end
      if k == 0 then local f = y < 52 and abs(q-1) < (y < 34 and 10 - y*.16 or 5 - (y-34)*.1) or (y >= 50 and y < 58 and abs(q-1) < 5 and floor(q) % 3 == 0); if f then return -14, 0, "black" end end
      return -14, 0, "fire", (k == 0 and .8 or .56) + .16*(S.noise(u/9, y/16, 230)-.5) - y*.0008
    end
    if e < 7 then return 5 + 2*sin(e/7*pi), .06 end
    if abs(abs(q)-31) < 5 then return 9, .04 end
    return y < -4 and 10 or 1, 0
  end
  if l.kind == "ledge" then
    local k = s/l.h; local big = t.i == 1 and l.n == 2 and 1.25 or 1
    local worn = S.fbm(u/21, l.n*7.3, 240 + i, 3) > .62 and 5*S.noise(u/4, v/3, 241) or 0
    local d = ledge(k, sc*big) - worn*(k > .4 and 1 or 0)
    if k < .42 then d = (u/(8*sc*big)) % 1 < .55 and 9*sc*big or 1 end
    return d, k > .8 and .1 or 0
  end
  -- the big piers that go up through every floor
  local bayn = floor(u/t.bay + .5); local q = u - bayn*t.bay; local e = W2 - abs(q)
  local edge = floor(abs(u)/t.bay); local pier = edge % 2 == 1
  if l.kind == "crown" then
    local z = s/sc
    if z < 5 then return (u/(9*sc)) % 1 < .5 and 10*sc or 1, -.05 end
    if t.top == "crenel" then if z < 22 or ((u/(17*sc)) % 1 < .6 and z < 34) then return 12*sc - ((z > 19 and z < 22) and -2 or 0), .04 end
    elseif t.top == "rail" then if z < 9 or (z > 20 and z < 24) then return 13*sc, .08 elseif z <= 20 then if (u/(8*sc)) % 1 < .5 then return 10*sc, 0 end; return nil end
    else if z < 14 then return 12*sc, .04 end; local f = (u/(22*sc)) % 1 - .5; if z < 14 + 24*(1-abs(f)*5) then return 9*sc, .06 end end
    return nil
  end
  local deep = pier and e < W2*.42 and (function() local c = W2*.42 - e; return min(12, c*5)*sc + 2 end)() or 0
  if i == 1 and v < 247 then deep = 0 end
  if l.kind == "tall" then
    local what = inside(t, l, bayn)
    local cr = max(3.5, W2*.2)
    local hw = W2 - cr - 4*sc
    local base = 11*sc
    if what == "rose" then
      local d = sqrt(u*u + (s-l.h*.5)^2)
      if d < 45 then return d < 34 and -10 or (d < 40 and 8 + 3*sin((d-34)/6*pi) or 3), 0 end
    end
    if what == "king" then base = 4; hw = W2 - 9 end
    local spring = l.h - 8*sc - rows(t.arch, hw)
    local a = opening(q, s, hw, spring, t.arch)
    if e < cr and what ~= "rose" then -- column with a base and a capital
      local z = t.col == "round" and 2 + sqrt(max(0, 1-(e/cr)^2))*cr*1.25 or (e < cr*.5 and 6 or 8)*sc
      if s < 7*sc or s > l.h - 8*sc then z = z + 4*sc elseif s < 10*sc or s > l.h - 10*sc then z = z + 2*sc end
      return max(z, deep), .05 + (abs(s - l.h*.45) < 1.2 and .12 or 0)
    end
    if deep > 0 then return deep, .03 end
    if e < cr + 3*sc and (s < 7*sc or s > l.h - 8*sc) then return 6*sc, .04 end
    if s < base and what ~= "door" then -- a low wall closes the opening
      if s > base - 3*sc then return 7*sc, .1 end
      return ((u/(5*sc)) % 1 < .55 and what ~= "king") and 4*sc or 1, 0
    end
    if a < 0 then
      if a > -2.4*sc then return -2, .03 elseif a > -4.4*sc then return -6, -.02 end
      local f = s - base
      if what == "fire" or what == "door" then
        if what == "door" and (floor(q) % 7 == 0 or floor(s) % 9 == 0) then return -8, -.3 end
        local brick = (f % 6 < 1 or (q + floor(f/6)%2*4 + 40) % 9 < 1) and -.05 or 0 -- the back wall of the room
        return -14, 0, "room", max(.02, .66 - (f/(l.h*.62))^.8*.6 - abs(q)/hw*.12 + brick)
      elseif what == "glass" then
        if abs(q) < .8 or floor(s) % 9 == 0 or (abs(q) % 6) < .9 then return -8, -.2 end
        return -12, 0, "fire", .2 + .24*S.hash(floor(q/6), floor(s/9), l.n)
      elseif what == "blind" then
        return -7, -.1
      end
      return -20, -.55 - .1*f/l.h, (what == "king" or what == "statue") and "black" or (a < -9*sc and "black" or nil)
    end
    if a < 6*sc and s > spring - 4 then -- the stones of the arch
      local ang = math.atan(s - spring, q); return 4*sc + 1.6*sin(a/(6*sc)*pi) - ((ang*hw/(6*sc)) % 1 < .16 and 2 or 0), .06
    end
    return 0, 0
  end
  if l.kind == "gate" then return nil, 0, "gate" end
  -- a low floor
  if deep > 0 then return deep, .02 end
  if s < 2 then return 4, .06 end
  local p = t.bay/(t.low == "oculus" and 1 or (t.low == "panel" and 1 or 2)); local n = floor(u/p + .5); local f = u - n*p
  if t.low == "twins" then local m = abs(f); local a = opening(m - 5*sc, s, 3.4*sc, l.h*.62, "round"); if a < 0 then local on = S.hash(n, l.n, 310+i) > .72; return -9, -.55, on and "fire" or (a < -1 and "black" or nil), .7 - (s/l.h)*.3 elseif a < 2.4*sc then return 4, .06 end
  elseif t.low == "carved" then local a = opening(f, s, p*.3, l.h*.5, "round"); if a < 0 then return -5, -.1 elseif a < 2.4*sc then return 4, .06 end
  elseif t.low == "oculus" then local d = sqrt(f*f + (s-l.h*.52)^2); local r = l.h*.34; if d < r then if abs(f) < 1 or abs(s-l.h*.52) < 1 then return -3, 0 end; local on = S.hash(n, l.n, 312+i) > .6; return -9, -.6, on and "fire" or "black", .66 elseif d < r + 3*sc then return 5, .08 end
  else local m = max(abs(f) - W2*.62, abs(s-l.h*.5) - l.h*.32); if m < 0 then if abs(abs(f)/(W2*.62) - abs(s-l.h*.5)/(l.h*.32)) < .22 then return 3, .05 end; return -4, -.08 elseif m < 2 then return 4, .06 end end
  return 0, -.02
end

-- The first storey: the gate, the kings in their niches, banners, and blind arches further out.
local HW, TOPV = 47, 170 -- half the width and the height of the gate
local function gate(u, v)
  local w = abs(u); local a = opening(u, v, HW, TOPV - HW, "round")
  if a < 0 then return -26, 0, "hall" end
  if v > 224 and w < 108 then return 22, .06 end
  if w < 106 then
    if w > 74 and w < 102 then -- the great columns
      local e = abs(w - 88)
      if v < 16 or v > 212 then return 30 - (e > 12 and 2 or 0), .06 elseif v < 20 or v > 207 or (v > 118 and v < 127) then return 27, .1 end
      if e < 11 then return 10 + sqrt(1-(e/11)^2)*15 - (floor(v) % 17 == 0 and 2 or 0), .02 end
      return 8, -.05
    end
    if v < TOPV - HW and w < 66 then if v > 116 then return 21, .1 elseif v < 9 then return 20, .05 end; return 16 - (w > 63 and 3 or 0) - (w < HW + 3 and 4 or 0), .03 end
    if v >= TOPV - HW then
      local r = sqrt(u*u + (v-TOPV+HW)^2) - HW; local ang = math.atan(v-TOPV+HW, u)
      if w < 8 and r < 24 then return 24 - (w > 6 and 2 or 0), .1 end
      if r < 4 then return 9, 0 elseif r < 16 then return 18 - ((ang*(HW+10)/9) % 1 < .14 and 3 or 0), .05 + (S.hash(floor(ang*(HW+10)/9), 1, 233)-.5)*.16 elseif r < 20 then return 21, .1 end
    end
    local c = sqrt(u*u + (v-203)^2) -- the ring over the gate
    if c > 8 and c < 13 then return 17 + 3*sin((c-8)/5*pi), .1 elseif c <= 8 then return 2, -.4 end
    for _, s in ipairs({ -1, 1 }) do local d = abs(sqrt((u-s*20)^2 + (v-209)^2) - 7); if d < 1.7 and v < 211 then return 15, .08 end end
    return 8, 0
  end
  if w < 132 then return 0, 0 end
  if w < 190 then -- niche
    local q = w - 161
    if v < 60 then if v > 52 or v < 9 then return abs(q) < 27 and 17 or 3, .08 end; return abs(q) < 23 and (abs(q) < 16 and v > 14 and v < 46 and 10 or 13) or 0, 0 end
    local b = opening(q, v, 21, 160, "round")
    if b < 0 then return b > -3 and -4 or -18, b > -3 and 0 or -.42 elseif b < 6 and v > 156 then return 7 - ((math.atan(v-160, q)*24/7) % 1 < .16 and 2 or 0), .07 elseif b < 5 then return 5, .04 end
    return 0, 0
  end
  if w < 212 then local e = 11 - abs(w-201); if v < 12 then return 20, .05 elseif v > 214 or (v > 120 and v < 128) then return 19, .08 end; return min(15, 4 + e*4) - (v > 128 and 3 or 0), .02 end
  local k = floor((w-212)/60); local q = w - 242 - k*60; local e = 30 - abs(q)
  if e < 8 then if v < 12 or v > 214 then return 15, .05 end; return 11 - (e > 6 and 4 or 0) - (v > 128 and 3 or 0), .02 end
  local b = opening(q, v, 17, 178, "round")
  if v < 14 then return 8, .05 end
  if b < 0 then
    if b > -3 then return -3, 0 end
    return -10, -.12
  elseif b < 5 and v > 174 then return 6, .07 end
  return 0, 0
end

-- 1. Work out the relief of this strip, with a border so shadows from outside fall into it.
local M = 26
local BW, BH = W + 2*M, H + 2*M
local bx, by = X0 - M, Y0 - M
local D, B, K, E, TI, NX = {}, {}, {}, {}, {}, {} -- depth, tone, material, glow, tier, turn of the wall
local JX, JY = {}, {}
for i = #T, 1, -1 do local t = T[i]
  if t.y1 - 80 < by + BH and t.y0 + 50 > by then
    local q = t[7]; local stone = kit.courses(500 + i, q[1], q[2], q[3], q[4], 1700, t.y1 - 130, t.y0 + 60)
    local ya, yb = max(by, floor(t.y1 - 80)), min(by + BH - 1, t.y0 + 40)
    for y = ya, yb do local r, up = R(t, y), rise(t, y)
      for x = max(bx, floor(cx - r - 22)), min(bx + BW - 1, floor(cx + r + 22)) do
        local dx = x + .5 - cx
        local a = math.asin(max(-1, min(1, dx/(r+8)))); local v = t.y0 - (y + up*cos(a))
        if v > -1 and (i > 1 or y <= G + 6) then
          v = max(0, v)
          local rr = r + ring(t, v)
          if abs(dx) <= rr then
            a = math.asin(max(-1, min(1, dx/rr))); v = max(0, t.y0 - (y + up*cos(a)))
            local u = a*t.r0
            local d, b, m, g = wall(t, u, v, t.y0 - v)
            if m == "gate" then d, b, m, g = gate(u, v) end
            if d then
              local k = (y-by)*BW + x-bx
              local jh, tone, jd, rough = 0, .5, 9, .5
              if not m or m == "hole" then jh, tone, jd, rough = stone(850 + u, t.y0 - v) end
              D[k], K[k], E[k], TI[k] = d + jh*.55, m or false, g, i
              B[k] = b + (tone-.5)*.24 + ((rough or .5)-.5)*.2 - (jd < .9 and .12 or 0)
              NX[k] = sin(a)*(1 + .25*abs(sin(a))^3)
            end
          end
        end
      end
    end
  end
end
-- 2. Light: each point turns to or away from the cold light, and what stands out throws a shadow.
local floor0 = { 0, -26, -44, -60, -76, -92, -108, -124, -140, -156, -172 } -- upper sections stand further back
local function Z(k) local d = D[k]; return d and d + floor0[TI[k]] end
for y = Y0, Y0+H-1 do for x = X0, X0+W-1 do
  local k = (y-by)*BW + x-bx
  if D[k] then
    local kk = (y-Y0)*W + x-X0; local t = T[TI[k]]; local m = K[k]
    if m == "fire" or m == "room" or m == "hall" then C.R[kk], C.X[kk], C.Y[kk], C.Z[kk], C.B[kk], C.E[kk], C.L[kk] = m == "room" and ROOM or LIT, 0, 0, 1, 0, max(.02, min(.99, (E[k] or 0) + dith(x, y)*.08)), true
      if t.i == 10 and m == "fire" and y < -5240 then C.R[kk] = CROWN end
    elseif m == "black" then C.R[kk], C.X[kk], C.Y[kk], C.Z[kk], C.B[kk], C.E[kk], C.L[kk] = S.DARK, 0, 0, 1, -.1, nil, nil
    else
      local z = Z(k)
      local function at(q) return Z(q) or z - 8 end
      local gx, gy = (at(k+1) - at(k-1))*.34, (at(k+BW) - at(k-BW))*.34
      gx, gy = max(-1.7, min(1.7, gx)), max(-1.7, min(1.7, gy))
      local nx, ny = NX[k]*1.05 - gx, -gy + .04; local l = sqrt(nx*nx + ny*ny + 1)
      local b = B[k] + .02
      local sh = 0
      for s = 2, 24, 2 do local q = Z(k - floor(s*.62 + .5) - floor(s*.78 + .5)*BW); if q and q > z + s*.62 + 1.5 then sh = min(1, (q - z - s*.62)/5); break end end
      local ao = 0
      for _, o in ipairs({ -5, 5, -5*BW, 5*BW, -3*BW-3, -3*BW+3 }) do local q = Z(k+o); if q and q > z + 3 then ao = ao + min(1, (q-z-3)/9) end end
      b = b - sh*.24 - ao*.05
      C.R[kk], C.X[kk], C.Y[kk], C.Z[kk], C.B[kk], C.E[kk], C.L[kk] = t.ramp, nx/l, ny/l, 1/l, b, nil, nil
      if m == "hole" then C.R[kk] = nil end
    end
  end
end end
local function depth(x, y) return D[(floor(y)-by)*BW + floor(x)-bx] end

-- 3. The things that stand in front of the wall
local OLD = S.ramp("#121019", "#23202f", "#363346", "#4d485c", "#696270", "#8a8083", "#ada096", "#cfc0ae")
local function emblem(x, y, k) -- a sword that grows like a tree
  local function line(a, b, c, d) C:limb(x+a*k, y+b*k, x+c*k, y+d*k, .8*k, .6*k, PALE, { flat = true, bias = .3 }) end
  line(0, -15, 0, 20); line(-3, 20, 3, 20)
  for i = 0, 3 do local w = ({ 4, 7, 8, 5 })[i+1]; local yy = -11 + i*5; for _, s in ipairs({ -1, 1 }) do line(0, yy+4, s*w, yy); line(s*w*.6, yy+1.6, s*w*.7, yy-3) end end
end
local function flag(x, y, w, l, seed, k)
  C:limb(x-w-4, y, x+w+4, y, 1.8, 1.8, S.WOOD, { bias = .06 }); for _, s in ipairs({ -1, 1 }) do C:ball(x+s*(w+4), y, 2.4, 2.4, S.GOLD) end
  C:loft({ {x, y+1, w}, {x-1, y+l*.5, w*.97}, {x+1.4, y+l, w*.9} }, S.CAPE, { fold = { 2.6, .5, seed }, tear = .28, seed = seed, bias = .22, curve = .4 })
  if w > 8 then emblem(x, y + l*.36, k or w/14) end
end
local function king(x, y, k, w, headless, ramp) -- a stone king with a sword, k high as a whole, w turned away
  local o = function(u, v) return (S.fbm(u*3 + x, v*16, 67, 3)-.5)*.3 end
  local function P(a, b) return x + a*k*w, y + b*k end
  local function loft(l, e) local q = {}; for i, p in ipairs(l) do local a, b = P(p[1], p[2]); q[i] = { a, b, p[3]*k*w } end; e = e or {}; e.curve = e.curve or .9; C:loft(q, ramp, e) end
  local function limb(a, b, c, d, r, s, e) local x0, y0 = P(a, b); local x1, y1 = P(c, d); C:limb(x0, y0, x1, y1, r*k, s*k, ramp, e) end
  loft({ {0,-90,8}, {0,-82,15}, {0,-62,13}, {0,-30,14}, {0,0,17} }, { fold = { 3.4, .5, x % 7 }, bias = .06, tex = o })
  for _, s in ipairs({ -1, 1 }) do limb(s*12, -83, s*12.4, -66, 4.8, 3.8, { bias = .06 }); limb(s*12.4, -65, s*2, -54, 3.8, 2.4, { bias = .1 }) end
  limb(0, -56, 0, -3, 2.4, 1.6, { bias = .2 }); limb(-8, -47, 8, -47, 1.6, 1.6, { bias = .16 }); limb(0, -59, 0, -55, 2.4, 2.4, { bias = .14 })
  if headless then loft({ {0,-93,5}, {1,-86,10} }, { bias = -.02, tear = .1, seed = 3 }); return end
  loft({ {0,-113,4}, {0,-107,8}, {0,-97,9}, {0,-86,12} }, { bias = .06, tex = o })
  local a, b = P(0, -99); C:ball(a+.5, b, 6*k*w, 7.4*k, S.DARK, { shadow = 0 })
  if k > .6 then C:ball(a+.5, b - 1*k, 4.8*k*w, 5*k, ramp, { bias = .06 }); for _, s in ipairs({ -1, 1 }) do C:ball(a + .5 + s*2*k*w, b, 1.3*k, 1.5*k, S.DARK, { shadow = 0 }) end; C:limb(a, b+4.6*k, a+1, b+4.6*k, 2*k, 2*k, ramp, { bias = -.05 }) end
  for q = -2, 2 do limb(q*3.6, -108 + abs(q)*1.4, q*4.4, -119 + abs(q)*2, 1.6, .4, { bias = .14 }) end
end
local function chain(x, y, x2, y2, sag, k) local n = floor(sqrt((x2-x)^2 + (y2-y)^2)/(4.4*k)); for q = 0, n do local f = q/n; C:ball(x + (x2-x)*f, y + (y2-y)*f + sin(f*pi)*sag, q%2 == 0 and 2.6*k or 1.5*k, q%2 == 0 and 1.7*k or 2.6*k, S.IRON, { bias = .05 }) end end
local function cage(x, yy, l) for q = 0, l, 4 do C:ball(x, yy+q, (q//4)%2 == 0 and 1.7 or 1, 2.6, S.IRON, { bias = -.02 }) end; yy = yy + l
  C:begin(); for q = 4, 32 do for xx = x-7, x+7 do C:add(xx, yy+q, 0, 0, 1, 0) end end; C:finish(S.DARK, { shadow = .6 }); skull(x-1, yy+24, .7)
  for k = -2, 2 do C:limb(x+k*3.6, yy+4, x+k*4, yy+34, .9, .9, S.IRON) end; C:loft({ {x-9, yy+34, 2}, {x+9, yy+34, 2} }, S.IRON); C:limb(x, yy-2, x, yy+5, 2, 8, S.IRON, { bias = -.05 }) end
local function spire(x, y, r, h, ramp) -- a pinnacle with leaves of stone on its edges
  C:limb(x, y-h, x, y, .4, r, ramp, { bias = -.02, tex = function(f, s) return .07*sin(f*h*.9) end })
  for k = 1, 4 do local f = k/5; for _, s in ipairs({ -1, 1 }) do C:ball(x + s*r*f, y - h*(1-f), 1.5, 1.3, ramp, { bias = .1 }) end end
  C:loft({ {x-r-1.5, y, max(1, r*.25)}, {x+r+1.5, y, max(1, r*.25)} }, ramp, { bias = .1 }); C:ball(x, y-h, 1.6, 2, ramp, { bias = .1 })
end
for i = #T, 1, -1 do local t = T[i]
  local ramp, sc, y1 = t.ramp, t.sc, t.y1
  if y1 - 260*sc < Y0 + H and t.y0 + 40 > Y0 then
    local KING = haze(OLD, t[6])
    local low = T[i-1]
    local function hidden(x, y) -- behind the edge of the section below
      if not low then return false end
      local _, top = put(low, math.asin(max(-1, min(1, (x-cx)/R(low, low.y1)))), low.y1 - 24*low.sc); return y > top
    end
    -- figures in the arches, and a light in every fire
    for _, l in ipairs(t.lv) do if l.kind == "tall" then for bay = -12, 12 do local a = bay*t.bay/t.r0
      if abs(a) < 1.35 then local what, w = inside(t, l, bay), cos(a); local hy = t.y0 - l.a
        if what == "king" or what == "statue" then local x, y = put(t, a, hy - (what == "king" and 5 or 11*sc)); if not hidden(x, y) then king(x, y, (l.h*(what == "king" and .8 or .66))/119, max(.35, w), S.hash(bay, i, 77) > .8, KING) end
          if what == "king" then lamps[#lamps+1] = { x, y - 8, 16, 34, .42 } end
        elseif what == "fire" or what == "glass" or what == "door" then
          if what ~= "glass" then local x, y = put(t, a, hy - 10*sc); if y >= Y0 and y < Y0 + H then fires[#fires+1] = { floor(x+.5), floor(y+.5) } end end -- the game draws these flames, so they move
          local x, y = put(t, a, hy - l.h*.4); if not hidden(x, y) then lamps[#lamps+1] = { x, y, 9, (what == "glass" and 34 or 62)*(.6 + .4*sc), (what == "glass" and .5 or .8)*(.5 + .5*w) } end end
      end end
    end end
    -- pinnacles over the big piers
    for _, j in ipairs({ 1.5, 3.5, 5.5 }) do for _, s in ipairs({ -1, 1 }) do local a = s*j*t.bay/t.r0
      if abs(a) < 1.4 then local x, y = put(t, a, y1 - 6*sc); local r = (9*sc)*(.45 + .55*cos(a)) + 1
        C:loft({ {x, y - 34*sc, r*.95}, {x, y+4, r} }, ramp, { bias = .03, curve = .85 }); spire(x, y - 32*sc, r*1.1, 52*sc, ramp) end end end
    -- bridges of stone leaning on the next section
    local up = T[i+1]
    if up then for _, s in ipairs({ -1, 1 }) do for n = 0, 1 do
      local xa, ya, xb, yb = cx + s*(t.r1 - (6 + n*34)*sc), y1 - 14*sc, cx + s*(up.r0 - 2), y1 - (150 - n*46)*sc
      local pts = {}; for k = 0, 6 do local f = k/6; pts[#pts+1] = { xa + (xb-xa)*f, ya + (yb-ya)*sin(f*pi/2), 5*sc } end
      C:loft(pts, ramp, { bias = -.02 - n*.12, curve = .7 })
      if n == 0 then C:loft({ {xa, ya+16*sc, 9*sc}, {xa, ya-34*sc, 8*sc} }, ramp, { bias = .03, curve = .85 }); spire(xa, ya-34*sc, 10*sc, 54*sc, ramp) end
    end end end

    if i == 2 then for k, a in ipairs({ -1.0, -.4, .4, 1.0 }) do local x, y = put(t, a, y1 + 200 + rnd(k, 743)*12); flag(x, y, 17*cos(a) + 2, 150 + rnd(k, 740)*50, k) end
    elseif i == 4 then -- chained, as if it could leave
      for k = 0, 2 do local y = y1 + 200 + k*110; local x, yy = put(t, -1.35, y); local x2, y2 = put(t, 1.35, y + 60 - k*50); chain(x, yy, x2, y2, 46, 2.3) end
      for k, a in ipairs({ -.95, -.4, .22, .7, 1.1 }) do local x, y = put(t, a, y1 + 26); cage(floor(x), y, 60 + floor(rnd(k, 741)*170)) end
    elseif i == 5 then for k, a in ipairs({ -1.05, -.62 }) do local x, y = put(t, a, y1 + 160); flag(x, y, 14*cos(a) + 2, 130, k+3) end
      local FIRE = S.ramp("#0d0b0e", "#1c0f0f", "#3a1712", "#6d2715", "#a8431a", "#d9702a")
      C:begin(); for y = -2410, -2130 do for x = cx-50, cx+176 do if K[(floor(y)-by)*BW + floor(x)-bx] == "hole" then local k = (floor((x-X0)) + floor(y-Y0)*W)
        if floor(y-Y0) >= 0 and floor(y-Y0) < H and not C.R[k] then C:add(x, y, 0, 0, 1, 0) end end end end
      C:finish(FIRE, { flat = true, glow = .16, shadow = 0 })
      for n = 0, 4 do local y = -2388 + n*54; for x = cx-46, cx+172 do local k = floor(x-X0) + floor(y-Y0)*W
        if floor(y-Y0) > 0 and floor(y-Y0) < H-8 and C.R[k] == FIRE and S.fbm(x/19, n, 217, 3) > .36 then for t = 0, 4 do if C.R[k + t*W] == FIRE then C:dot(x, y+t, FIRE, { flat = true, glow = t == 0 and .62 or .3 }) end end
          for t = 1, 26 do local kk = k - t*W; if floor(y-Y0)-t > 0 and C.R[kk] == FIRE and S.noise(x/7, t/9 + n*7, 218) > .34 + t/44 then C:dot(x, y-t, FIRE, { flat = true, glow = max(.2, .98 - t/30), lit = true }) end end end end end
      lamps[#lamps+1] = { cx+62, -2250, 20, 170, .8 }; lamps[#lamps+1] = { cx+50, -2200, 20, 90, .5 }
    elseif i == 6 then -- the face
      local GEMS = haze(S.ramp("#2a0b0e", "#56161a", "#8a2a26", "#b94d3a", "#df8060"), .15); local x, y = cx, -2800; local B = haze(S.ramp("#121019", "#201d29", "#33303f", "#4a4654", "#666069", "#878085", "#aba29f", "#cfc5b8"), t[6]*.6)
      local function dist(px, py, ax, ay, bx, by) local dx, dy = bx-ax, by-ay; local t = max(0, min(1, ((px-ax)*dx + (py-ay)*dy)/(dx*dx + dy*dy))); return sqrt((px-ax-t*dx)^2 + (py-ay-t*dy)^2) end
      local wide = { {-104,8}, {-96,44}, {-80,68}, {-52,88}, {-20,95}, {8,91}, {30,86}, {48,79}, {62,62}, {84,54}, {112,47}, {126,34}, {132,10} }
      local function half(v) for k = 1, #wide-1 do local a, b = wide[k], wide[k+1]; if v <= b[1] then local t = (v-a[1])/(b[1]-a[1]); return a[2] + (b[2]-a[2])*t end end return 0 end
      local function bump(d, r) return math.exp(-(d/r)^2) end
      local function socket(u, v) local a = .3; local p, q = (u-41)*cos(a) + (v-14)*sin(a), -(u-41)*sin(a) + (v-14)*cos(a); return sqrt((p/30)^2 + (q/21)^2) end
      local function z(u, v) -- how far the stone comes out of the wall
        local w = max(1, half(v)); local k = u/w; local a = abs(u)
        local o = sqrt(max(0, 1-k*k))*w*.75*(v < -20 and sqrt(max(.05, 1-((v+20)/92)^2)) or 1)
        o = o + 15*bump(dist(a, v, 13, 2, 84, -30), 9) + 13*bump(dist(a, v, 46, 52, 88, 28), 9) - 17*bump(dist(a, v, 54, 92, 66, 70), 11) + 7*bump(dist(a, v, 0, -6, 0, 24), 7)
        o = o - 26*max(0, 1 - socket(a, v)) - 16*bump(dist(a, v, 0, -34, 0, -16), 9)*.4
        if v > 70 and v < 116 and a < 50 then local g = u + (v > 92 and 5.5 or 0); local t = (g % 11)/11 - .5; o = o + 6*sqrt(max(0, 1 - 4*t*t))*min(1, (v < 92 and v-70 or 116-v)/5) - 14*bump(v - 93 - a*a*.003, 2.4) end
        return o + (S.fbm(u/11, v/11, 219, 4)-.5)*9 - 9*bump(S.noise(u/26 + 3, v/20, 224)*30 - 15, .9)*(v < 30 and 1 or .3)
      end
      C:begin()
      for v = -104, 131 do local w = half(v) for u = floor(-w), floor(w) do if S.hash((u+200)//7, (v+200)//6, 225) > .1 or abs(u) < w-7 then
        local c = z(u, v); local nx, ny = c - z(u+1.5, v), c - z(u, v+1.5); local l = sqrt(nx*nx + ny*ny + 2.2)
        local d = socket(abs(u), v); local nose = v > 32 and v < 60 and abs(u) < (v-28)*.42 and not (v > 52 and abs(u) < (v-50)*.4)
        C:add(x+u, y+v, nx/l, ny/l, 1.48/l, nose and -.7 or (d < 1 and -.75*min(1, (1-d)*4) or 0) - .16*max(0, abs(u)/w-.8)*5)
      end end end
      C:finish(B, { bias = .02, shadow = 2 })
      for _, s in ipairs({ -1, 1 }) do for yy = -9, 9 do for xx = -11, 11 do local d = sqrt((xx/11)^2 + (yy/9)^2); if d < 1 and S.noise(xx/3, yy/3, 220) > d*.7 then C:dot(floor(x+s*41+xx), floor(y+17+yy), CROWN, { flat = true, glow = max(.2, 1-d*.8), lit = true }) end end end end
      for k = -3, 3 do C:limb(x+k*27, y-78 + abs(k)*7, x+k*34, y-150 + abs(k)*16, 11, 1.4, B, { bias = .1 }) end; C:loft({ {x-93, y-44, 9}, {x-60, y-62, 9}, {x, y-74, 9}, {x+60, y-62, 9}, {x+93, y-44, 9} }, B, { bias = .08, curve = .6, tex = function(u, v) return (v*22 % 1 < .12 and -.3 or 0) + (S.fbm(v*30, u*4, 226, 3)-.5)*.4 end }); for k = -2, 2 do C:ball(x+k*30, y-72 + k*k*5, 5, 5, GEMS, { bias = .05 }) end
      for _, s in ipairs({ -1, 1 }) do local fx, fy = put(t, s*1.08, y1 + 190); flag(fx, fy, 10, 150, 9+s) end
      lamps[#lamps+1] = { x-41, y+16, 46, 40, .7 }; lamps[#lamps+1] = { x+41, y+16, 46, 40, .7 }
    elseif i == 7 then -- a bridge to a place that is gone
      local base = snap(t, -3385, "tall")
      for _, s in ipairs({ -1, 1 }) do local x, y = put(t, s*1.25, base); local e = s < 0 and 150 or 96
        C:begin(); for xx = 0, e + 14 do local d = 15 + 26*(1 - min(1, xx/80))^2; for yy = 0, d do if xx < e + (S.hash(yy//3, 5, 221)-.5)*24 then C:add(x + s*xx, y+yy, 0, yy < 2 and -.8 or .1, .7, (S.hash(xx//9 + (yy//6%2)*3, yy//6, 222)-.5)*.3 + (yy%6 == 0 and -.2 or 0)) end end end; C:finish(ramp, { bias = -.02 })
        for xx = 10, e-12, 22 do C:limb(x+s*xx, y-12, x+s*xx, y, 2.4, 2.4, ramp, { bias = .08 }) end; C:limb(x, y-12, x+s*(e-14), y-12, 1.8, 1.8, ramp, { bias = .1 }) end
    elseif i == 8 then local base = snap(t, -3930, "tall")
      for k, a in ipairs({ -1.15, -3*t.bay/t.r0*.98, 0, 3*t.bay/t.r0*.98, 1.15 }) do if k ~= 3 then -- beasts of stone look down
        local x, y = put(t, a, base - 4); local s = a < 0 and -1 or 1; local function L(a1, b1, a2, b2, r1, r2, o) C:limb(x+s*a1, y+b1, x+s*a2, y+b2, r1, r2, KING, { bias = o }) end
        L(6, 10, 40, 2, 9, 10, .02); L(8, 6, -12, -48, 8, 1, -.06); for k = 0, 3 do L(-12, -46, 6 + k*9, -34 + k*11, 1.6, 2.6, -.02) end; C:begin(); for v = -40, 6 do for u = -8, 30 do if v > -44 + (u+10)*1.05 and v < 4 - u*.1 and v < 10 + (u-26)*1.2 + 30 then C:add(x+s*u, y+v, s*.3, -.2, .8, (S.fbm(u/5, v/9, 227, 2)-.5)*.2 - .08) end end end; C:finish(KING, {})
        L(34, 4, 34, 24, 5, 3.4, .02); L(26, 6, 24, 24, 5, 3.4, -.05); C:loft({ {x+s*18, y+27, 4}, {x+s*42, y+27, 4} }, ramp, { bias = .14 }); L(42, -2, 52, -9, 9, 8, .05); L(54, -9, 68, -5, 7, 3.4, .06); L(54, -3, 65, 2, 3.4, 2, -.05)
        L(50, -16, 40, -30, 3.4, .7, .1); L(55, -16, 50, -32, 3, .6, .12); C:ball(x+s*57, y-11, 2.4, 2.2, S.DARK, { shadow = 0 }); C:dot(floor(x+s*57), floor(y-11), CROWN, { flat = true, glow = .9, lit = true }); C:dot(floor(x+s*58), floor(y-11), CROWN, { flat = true, glow = .7, lit = true }) chain(x+s*20, y+8, x+s*20, y+70, 0, 1) end end
    elseif i == 9 then -- the rose window of the Blood Cathedral. It is the only red thing up here
      local R = floor(t.r1*.3); local x, y = put(t, -.06, floor((t.y0 + t.y1)/2)); x, y = floor(x), floor(y); local GLASS = S.ramp("#12060a", "#260a10", "#451018", "#701a20", "#a33026", "#cf5a38")
      for yy = -R, R do for xx = -R, R do local d = sqrt(xx*xx + yy*yy); if d < R then local a = math.atan(yy, xx)/(2*pi); local r1 = d/R; local n = r1 < .34 and 6 or 12; local u = (a*n) % 1
        local lead = min(u, 1-u)*2*pi*d/n < .9 or math.abs(r1-.34)*R < .9 or math.abs(r1-.72)*R < .8; local h = S.hash(floor(a*n), floor(r1*3), 7)
        C:dot(x+xx, y+yy, lead and S.DARK or GLASS, { flat = true, glow = lead and .15 or .25 + .5*h, lit = not lead }) end end end
      for k = 0, 23 do local a, b = k/24*2*pi + .03, (k+1)/24*2*pi - .03; C:loft({ {x+cos(a)*(R+3), y+sin(a)*(R+3), 3.4}, {x+cos(b)*(R+3), y+sin(b)*(R+3), 3.4} }, ramp, { bias = .06 + (rnd(k, 744)-.5)*.14, curve = .7 }) end
      lamps[#lamps+1] = { x, y, 16, 90, .5 }
    elseif i == 10 then for k, a in ipairs({ -1.0, -.44, .44, 1.0 }) do local x, y = put(t, a, -5215); flag(x, y, 13*cos(a) + 2, 210 + rnd(k, 742)*70, k+12) end end
    for n = 1, (i < 6 and 16 or 8) do local a = (rnd(n, 700+i)-.5)*2.5; local l = t.lv[2 + 2*floor(rnd(n, 720+i)*(#t.lv/2 - 1))]; if l and l.kind == "ledge" then local x, y = put(t, a, t.y0 - l.b + 3); if not (i == 1 and abs(x-cx) < 150) then vine(x, y, floor((18 + rnd(n, 710+i)*60)*sc), n+i*20) end end end
  end
end

if Y0 + H > 0 then -- the foot of the tower, seen from the village
  local t = T[1]
  -- round window with the skull of the first King
  local _, ry = put(t, 0, t.y0 - t.lv[3].a - t.lv[3].h*.5)
  C:begin(); for y = floor(ry-35), floor(ry+35) do for x = cx-36, cx+36 do local r = sqrt((x+.5-cx)^2 + (y+.5-ry)^2); if r < 33 then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(LIT, { flat = true, glow = .5, lit = true })
  for y = floor(ry-33), floor(ry+33) do for x = cx-33, cx+33 do local r = sqrt((x+.5-cx)^2 + (y+.5-ry)^2); if r < 29 and S.fbm(x/6, y/6, 48, 2) > .47 then C:dot(x, y, LIT, { flat = true, lit = true, glow = r < 21 and .8 or .62 }) end end end
  for k = 0, 11 do local a = k/12*2*pi
    C:limb(cx+cos(a)*13, ry+sin(a)*13, cx+cos(a)*32, ry+sin(a)*32, 1.3, 1.5, STONE, { bias = -.05 })
    local a2 = a + pi/12; C:limb(cx+cos(a)*25, ry+sin(a)*25, cx+cos(a2)*29, ry+sin(a2)*29, 1, 1, STONE); C:limb(cx+cos(a2)*29, ry+sin(a2)*29, cx+cos(a+pi/6)*25, ry+sin(a+pi/6)*25, 1, 1, STONE)
  end
  C:ball(cx, ry, 14, 14, STONE, { bias = -.1 }); skull(cx-1, ry-1, 1.9)
  for k = -2, 2 do C:limb(cx-1+k*3.6, ry-8, cx-1+k*4.2, ry-14-(k%2 == 0 and 3 or 0), 1.4, .5, S.GOLD, { bias = -.05 }) end
  lamps[#lamps+1] = { cx, ry, 14, 70, .7 }
  -- the way in: arch behind arch, with torches, down to a fire at the end
  local vx, vy, sp = cx, 274, TOPV - HW
  local function up(py) return t.y0 - py - rise(t, py) end
  local function sect(px, py) return opening(px - cx, up(py), HW, sp, "round") end
  local torch = { {.66, 1}, {.42, 1}, {.27, 1}, {.18, 1} }
  for y = max(Y0, G - TOPV - 24), G-1 do for x = cx-HW-3, cx+HW+3 do local k0 = (y-by)*BW + x-bx
    if K[k0] == "hall" then
      local lo, hi = .02, 1.08
      for _ = 1, 11 do local k = (lo+hi)/2; if sect(vx + (x+.5-vx)/k, vy + (y+.5-vy)/k) > 0 or vy + (y+.5-vy)/k > G then lo = k else hi = k end end
      local k = max(.1, hi); local far = math.log(1/k); local g
      local onfloor = y > vy and vy + (y+.5-vy)/k > G - 1.5
      if k <= .105 then local d = abs(x-vx); g = .9 - .25*S.noise(x/3, y/4, 5) - max(0, (vy + 2 - y))*.02
      else
        local rib = (far*3.1) % 1
        g = .09 + .07*far
        if onfloor then g = g + .1 + (rib < .2 and .1 or 0) + .26*exp(-((x-vx)/(26*k+3))^2)*min(1, far*.62) + (S.hash(floor((x-vx)/k/9), floor(far*9), 235)-.5)*.05
        else g = g + (rib < .3 and .1 or 0) + (rib < .05 and .08 or 0) + (S.hash(floor(far*14), floor(math.atan(y-vy, x-vx)*14/pi*2), 236)-.5)*.05 end
        for _, q in ipairs(torch) do for _, s in ipairs({ -1, 1 }) do local tx, ty = vx + s*(HW-4)*q[1], vy + (206-vy)*q[1]; local d = ((x-tx)^2 + (y-ty)^2)/(24*q[1] + 3)^2; g = g + .34*exp(-d)*(k < q[1]*1.5 and 1 or .5) end end
        g = g + .3*exp(-(((x-vx)/11)^2 + ((y-vy+4)/22)^2))
      end
      local kk = (y-Y0)*W + x-X0; C.R[kk], C.E[kk], C.L[kk] = HALL, max(.01, min(.99, g + dith(x, y)*.07)), true
    end end end
  for _, q in ipairs(torch) do for _, s in ipairs({ -1, 1 }) do local tx, ty, f = vx + s*(HW-4)*q[1], vy + (206-vy)*q[1], q[1]
    C:begin(); for yy = 0, floor(5*f+1) do for xx = -floor(3*f+.5), floor(3*f+.5) do C:add(tx+xx, ty+yy, 0, 0, 1, 0) end end; C:finish(HALL, { flat = true, glow = .05, lit = true })
    for yy = 0, floor(13*f) do local w = 3.4*f*(1 - yy/(13*f+1)); for xx = -floor(w+.5), floor(w+.5) do C:dot(floor(tx+xx + (yy > 6*f and sin(yy)*.6 or 0)), floor(ty-yy), HALL, { flat = true, glow = .99 - yy/(13*f+1)*.3, lit = true }) end end end end
  for n = 0, 3 do local w = HW - 1 + n*3; local y = 292 + n*3 -- steps
    C:begin(); for x = cx-w, cx+w do for yy = 0, 2 do C:add(x, y+yy, 0, yy == 0 and -.9 or .2, .5, yy == 0 and .1 or -.1) end end; C:finish(STONE, { bias = .02 }) end
  lamps[#lamps+1] = { cx, 236, 22, 104, .62 }; lamps[#lamps+1] = { cx, 288, 26, 70, .7 }
  -- the kings of the gate. One has lost its head
  for _, s in ipairs({ -1, 1 }) do local x, y = put(t, s*161/t.r0, t.y0 - 60); king(x, y, .8, 1, s > 0, OLD); lamps[#lamps+1] = { x, y - 60, 40, 44, .1 } end
  skull(cx+196, 294, 1.5, OLD); for k = 0, 4 do C:limb(cx+207+k*4, 303, cx+205+k*5, 293 + abs(k-2)*2, 1.9, .6, OLD, { bias = .12 }) end; C:limb(cx+206, 303, cx+226, 303, 2, 2, OLD, { bias = .08 })
  for _, s in ipairs({ -1, 1 }) do local x, y = put(t, s*119/t.r0, t.y0 - 212); flag(x, y, 15, 132, s+4, 1.25) end
  -- stands for the two fires
  for _, s in ipairs({ -1, 1 }) do local x = cx + s*98
    local function slab(w, a, b, z) C:begin(); for y = a, b do for xx = -w, w do C:add(x+xx, y, xx/w*.5, y == a and -.9 or .1, .7, (S.hash((xx+40)//9 + (y//7%2)*5, y//7, 237)-.5)*.2 + (y%7 == 0 and -.14 or 0)) end end; C:finish(STONE, { bias = z }) end
    slab(17, 292, 303, .02); slab(13, 280, 291, .04); slab(16, 275, 279, .12)
    lamps[#lamps+1] = { x, 256, 44, 118, .95 } end
  -- broken walls with candles
  for _, q in ipairs({ {-372, 76, 40, 1}, {296, 84, 34, 2}, {-300, 34, 16, 3} }) do local x0, w, h = cx+q[1], q[2], q[3]
    C:begin(); for x = 0, w do local top = h*(.35 + .65*S.noise(x/13, q[4], 238))*(q[1] < 0 and (1 - x/w*.7) or (.3 + x/w*.7)); top = floor(top/6)*6 + 5
      for yy = 0, top do local r = yy//6; local b = (x + (r%2)*5)//11; local e = min((x + (r%2)*5) % 11, yy % 6); C:add(x0+x, 303-yy, e == 0 and -.4 or .1, yy > top-1.5 and -.9 or (yy%6 == 5 and -.4 or .05), .75, (S.hash(b, r, 239+q[4])-.5)*.26 - (e == 0 and .2 or 0)) end end; C:finish(STONE, { bias = .02 })
    for k = 0, q[4] == 3 and 0 or 1 do local x = floor(x0 + w*(.3 + .34*k)) -- a few candles
      local top = h*(.35 + .65*S.noise((x-x0)/13, q[4], 238))*(q[1] < 0 and (1 - (x-x0)/w*.7) or (.3 + (x-x0)/w*.7)); local y = 303 - (floor(top/6)*6 + 5)
      candle(x, y, 5 + 3*k); lamps[#lamps+1] = { x, y-10-3*k, 16, 48, .95 }
      for f = 0, 4 do for o = f > 2 and 0 or -1, f > 2 and 0 or 1 do if f > 0 or o == 0 then C:dot(x+o, y-6-3*k-f, S.FIRE, { flat = true, lit = true, glow = .98 - f*.17 - abs(o)*.2 }) end end end end
    growth(x0, x0+w, 304, 650+q[4], .5)
  end
  growth(cx-190, cx-128, 246, 610, .4); growth(cx+128, cx+190, 246, 611, .4)
  for n, q in ipairs({ {-86,80,44}, {-94,80,66}, {90,81,52}, {-214,60,90}, {-206,60,46}, {214,62,74}, {330,66,60}, {-330,68,50} }) do vine(cx+q[1], q[2], q[3], n+3) end
end

-- 4. Shade it, then lay the warm light of the fires over the stone.
local img, nor, lit = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
C:render(img, nor, 0, 0, { noline = true, lit = lit })
local L = {}
for _, q in ipairs(lamps) do local x0, y0, z0, r, p = table.unpack(q)
  for y = max(Y0, floor(y0-r)), min(Y0+H-1, floor(y0+r)) do for x = max(X0, floor(x0-r)), min(X0+W-1, floor(x0+r)) do
    local kk = (y-Y0)*W + x-X0
    if C.R[kk] and not C.E[kk] then
      local dx, dy, dz = x0-x, y0-y, z0 - (depth(x, y) or 6); local d = sqrt(dx*dx + dy*dy)
      if d < r then local l = sqrt(d*d + dz*dz) + .01
        local f = (C.X[kk]*dx + C.Y[kk]*dy + C.Z[kk]*max(4, dz))/l
        if f > 0 then L[kk] = (L[kk] or 0) + p*(1-d/r)^1.4*(.2 + 1.05*f) end end end
  end end end
for kk, v in pairs(L) do local x, y = kk % W, kk // W
  if v > .05 then
    local tone = .16 + v*.62 + C.B[kk]*.8 + dith(x, y)*.07
    local a = floor(min(1, v*1.35)*6 + dith(x, y)*.9 + .5)/6
    if a > 0 then local c = WARM[max(1, min(#WARM, floor(tone*#WARM) + 1))]; lit:drawPixel(x, y, pc.rgba(pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c), floor(min(1, a)*225))) end
  end
end
local out = ROOT .. "/assets/sprites/village_tower" .. PART
img:saveAs(out .. ".png"); nor:saveAs(out .. "_n.png"); lit:saveAs(out .. "_lit.png")
local s = Sprite(W, H); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/village_tower" .. PART .. ".aseprite")
local seen = {} -- only fires that nothing stands in front of
for _, q in ipairs(fires) do local n = 0
  for _, o in ipairs({ {-4,-6}, {0,-6}, {4,-6}, {0,-14}, {-3,-12}, {3,-12} }) do local x, y = q[1]+o[1]-X0, q[2]+o[2]-Y0; if y < 0 or C.R[y*W + x] == ROOM then n = n + 1 end end
  if n >= 5 then seen[#seen+1] = ("[%d,%d]"):format(q[1], q[2]) end end
local f = io.open(out .. "_fires.json", "w"); f:write("[" .. table.concat(seen, ",") .. "]"); f:close()
print("tower " .. PART)
