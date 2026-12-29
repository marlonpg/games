-- The Drowned Monk: --script-param kind=small|elite
-- A tall thin corpse in a torn black habit, wet hair and weeds over the face, arms one hand too long.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local FLESH = S.ramp("#0f1514", "#1d2b28", "#334640", "#50685d", "#758c7b", "#a0b19a", "#d0d9bd")
local HABIT = S.ramp("#08090b", "#101316", "#1a1f23", "#262e32", "#364144", "#4d5b5c", "#73827e")
local WEED = S.ramp("#0a100c", "#142019", "#213427", "#345138", "#4f7048", "#7b9560")
local GOLD = S.ramp("#241808", "#46300f", "#6f4f1c", "#9c7632", "#c9a352", "#ecd28a")
local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy, kx,ky, o) local p = { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, ax=ax, ay=ay, bx=bx, by=by, gx=gx, gy=gy, kx=kx, ky=ky, ga=80, ka=90, jaw=0, gb=1, kb=1, sway=0 }; for k, v in pairs(o or {}) do p[k] = v end; return p end
local function figure(D, p)
  local C = S.scaled(D, K)
  local function skin(x0, y0, x1, y1, r0, r1, b) C:limb(x0, y0, x1, y1, r0, r1, FLESH, { bias = b, tex = function(t, s) return (S.fbm(t*5+x0*.2, s*2, 7, 2)-.5)*.3 end }) end
  local function leg(hx, hy, fx, fy, b)
    local kx, ky = S.joint(hx, hy, fx, fy-2.6, 13, 12.6, -1); skin(hx, hy, kx, ky, 2.3, 1.7, b); skin(kx, ky, fx, fy-2.6, 1.7, 1.1, b); C:limb(fx-1.4, fy-1.2, fx+5, fy-1, 1.5, .9, FLESH, { bias = b + .04 })
  end
  local function arm(sx, sy, hx, hy, a, b, bend)
    local ex, ey = S.joint(sx, sy, hx, hy, 14, 14.4, bend)
    C:loft({ {sx, sy, 2.8}, {(sx+ex)/2, (sy+ey)/2, 3.1}, {ex, ey, 3.6}, {ex+(hx-ex)*.25, ey+(hy-ey)*.25+1.5, 2.6} }, HABIT, { bias = b + .02, tear = .5, seed = 3, fold = { 2, .4, 1 } })
    skin(ex, ey, hx, hy, 1.6, 1.15, b + .04); C:ball(hx, hy, 2, 1.8, FLESH, { bias = b + .08 })
    for i = -1, 2 do local r = rad(a + i*15); local l = ELITE and 6.8 or 6; local mx, my = hx + cos(r)*l*.55, hy + sin(r)*l*.55; C:limb(hx, hy, mx, my, .8, .7, FLESH, { bias = b + .1 }); C:limb(mx, my, mx + cos(r+.4)*l*.55, my + sin(r+.4)*l*.55, .7, .4, FLESH, { bias = b + .16 }) end
  end
  if p.lying then -- under water: only a long dark shape and two eyes
    local s = p.lying
    C:loft({ {-24, -4, 2.4}, {-12, -5.4, 5}, {4, -6.4, 6.2}, {13, -6.4, 4} }, HABIT, { fold = { 3, .6, s*2 }, bias = .04 })
    skin(2, -4, 22 + s*2, -2.4, 1.6, 1.1, -.04); C:ball(18, -7.6, 4.2, 3.8, FLESH, { bias = .04 })
    for i = 0, 4 do C:limb(17 - i, -10.6 + i*.7, 9 - i*2.2, -12.6 + i*1.4 + sin(s*3 + i)*1.4, .8, .4, WEED, { bias = .06 }) end
    for _, x in ipairs({ 19, 21 }) do D:dot(floor(x*K), floor(-8*K), S.ramp("#b9d8c4", "#e6fff0"), { flat = true, glow = 1 }) end
    return
  end
  arm(p.sx-1.8, p.sy+1, p.kx, p.ky, p.ka, -.2, p.kb)
  leg(p.hx-1.6, p.hy, p.bx, p.by, -.2)
  leg(p.hx+1.4, p.hy, p.ax, p.ay, -.02)
  local sw = p.sway
  C:loft({ {p.hx+.4, p.hy-4, 5}, {p.hx-sw*.3, p.hy+5, 5.8}, {p.hx-1-sw*.8, p.hy+16, 6.4} }, HABIT, { fold = { 3, .8, p.hx*.4 + sw }, tear = .55, seed = 8, bias = .02 }) -- the skirt of the habit
  C:loft({ {p.sx, p.sy-1, 4.4}, {p.sx*.7+p.hx*.3, p.sy*.7+p.hy*.3, 6}, {p.sx*.3+p.hx*.7, p.sy*.3+p.hy*.7, 4.6}, {p.hx, p.hy, 4.8} }, HABIT, { fold = { 2.4, .5, 2 }, bias = .02, curve = .9, tex = function(u, v) return (sin(v*24) > .5 and u > -.1 and v < .6) and .12 or 0 end }) -- it sticks to the ribs
  C:limb(p.sx+3, p.sy+1, p.sx*.4+p.hx*.6+3.4, p.sy*.4+p.hy*.6, .8, .7, GOLD, { bias = -.1 }); C:limb(p.hx-4.4, p.hy-3, p.hx+4.6, p.hy-2.6, 1, 1, S.WOOD, { bias = .04 }); C:limb(p.hx+3, p.hy-2.6, p.hx+3.4-sw*.4, p.hy+5, .7, .6, S.WOOD, { bias = .08 })
  -- head: skin over a skull, the hood has slipped down, hair and weeds hang in front
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local nx, ny = H(-2, 2.8); skin(p.sx+.4, p.sy-1, nx, ny, 1.9, 1.7, -.06)
  local x, y = H(-3.4, 3.8); C:ball(x, y, 4, 3.4, HABIT, { rot = r, bias = .08 })
  x, y = H(1.6, 3.2 + p.jaw); C:ball(x, y, 2.8, 1.9, FLESH, { rot = r, bias = -.06 }); if p.jaw > 1 then x, y = H(2.8, 2); C:ball(x, y, 1.6, 1.3, S.DARK) end
  x, y = H(-.2, -1); C:ball(x, y, 4.5, 4.4, FLESH, { rot = r, bias = .05, tex = function(u, v) return (S.fbm(u*3+5, v*3, 6, 2)-.5)*.3 end })
  x, y = H(2.4, -.6); C:ball(x, y, 1.5, 1.5, S.DARK)
  if not p.dead then x, y = H(2.5, -.6); D:dot(floor(x*K), floor(y*K), S.ramp("#b9d8c4", "#e6fff0"), { flat = true, glow = 1 }) end
  for i = 0, 6 do local x0, y0 = H(-3.6 + i*1.15, -3.8 + abs(i-3)*.4); local l = 7 + S.hash(i, 3, 5)*7; local bend = sin(i*2.1 + sw*.4)*1.2 - sw*.35
    C:limb(x0, y0, x0 + bend*.5 + (i > 4 and .8 or -.6), y0 + l*.5, .95, .8, i % 3 == 1 and WEED or HABIT, { bias = .08 }); C:limb(x0 + bend*.5 + (i > 4 and .8 or -.6), y0 + l*.5, x0 + bend, y0 + l, .8, .3, i % 3 == 1 and WEED or HABIT, { bias = .04 }) end
  if p.sm0 then S.smear(D, p.sx*K, p.sy*K, p.sr*K, p.sm0, p.sm1, p.sm, S.ramp("#40605a", "#7aa296", "#c4ddc8")) end
  arm(p.sx+1.4, p.sy+1.4, p.gx, p.gy, p.ga, .02, p.gb)
  for i = 0, 3 do local dx = p.gx + (i-1.5)*2.4; local dy = p.gy + 4 + S.hash(i, floor(p.gx), 3)*8; if dy < -1 then C:dot(dx, dy, S.ramp("#5c8080", "#a9cdc6"), { flat = true, glow = .7 }) end end -- it drips
end
--              hip        shoulder  head       front  back    hands
local STAND = P(-3,-26,    4,-41,    11,-46,10,  5,0, -8,0,    11,-15,  1,-14)
local ARM1  = P(-6,-25,    0,-40,    7,-46,0,    6,0, -13,0,   -12,-52, 6,-20, { ga = -110, gb = -1, jaw = 1 })
local ARM2  = P(4,-23,     14,-36,   22,-40,16,  17,0, -12,0,  42,-29,  2,-22, { ga = 10, jaw = 3, sway = 5 })
local TOP1  = P(-5,-26,    1,-43,    7,-49,-10,  5,0, -12,0,   13,-62,  6,-62, { ga = -80, ka = -90, gb = -1, kb = -1, jaw = 2 })
local TOP2  = P(4,-9,      18,-11,   27,-10,40,  4,0, -16,0,   38,-4,   34,-3, { ga = 20, ka = 20, jaw = 3 })
local FLAT  = P(-8,-4,     10,-6,    20,-5,30,   -2,0, -26,-1, 32,-2,   24,-2, { ga = 0, ka = 5, jaw = 2 })
local HU    = P(-5,-25,    -4,-40,   0,-46,-26,  7,0, -11,0,   7,-26,  -14,-24, { ga = 40, ka = 140, jaw = 2.6 })
local D1    = P(0,-11,     7,-23,    14,-26,40,  9,0, -12,0,   19,-7,   8,-5, { ga = 40, jaw = 2 })
local UP1   = P(-1,10,     3,-6,     9,-10,-20,  4,30, -6,30,  17,-26,  -8,-24, { ga = -60, ka = -110, gb = -1, kb = -1, jaw = 2.6 })
local UP2   = P(-1,-24,    3,-42,    8,-49,-20,  5,0, -8,0,    30,-46,  -22,-48, { ga = -30, ka = -150, gb = -1, kb = -1, jaw = 3.4 })
local PULL  = P(-4,-24,    2,-39,    10,-43,6,   7,0, -12,0,   30,-34,  26,-28, { ga = -30, ka = -10, gb = 1, kb = 1, jaw = 2 })
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then -- wades: slow, heavy, the arms swing behind the body
    local k = i/10; local function foot(o) local q = (k+o)%1; if q < .6 then return 9 - 18*q/.6, 0 end; local v = (q-.6)/.4; return -9 + 18*S.ease(v), -5*sin(pi*v) end
    p = copy(STAND); p.ax, p.ay = foot(0); p.bx, p.by = foot(.5); local b = sin(k*4*pi); p.hy = p.hy + b*.8; p.sy = p.sy + b*1.2; p.dy = p.dy + b*1.4; p.dt = p.dt + sin(k*2*pi)*5; p.gx = p.gx - sin(k*2*pi)*5; p.kx = p.kx + sin(k*2*pi)*5; p.sway = 2 + sin(k*2*pi)*2
  elseif i < 18 then p = S.keys({ {0,STAND}, {7,ARM1,"out"} }, i-10); p.gb = i > 12 and -1 or 1
  elseif i < 22 then p = S.keys({ {0,ARM1}, {1,ARM2}, {3,ARM2} }, i-18 + (i == 18 and .5 or 0)); p.gb = i == 18 and -1 or 1; p.sr = 44
    if i == 18 then p.sm0, p.sm1, p.sm = -130, -40, .7 elseif i == 19 then p.sm0, p.sm1, p.sm = -80, 14, .7 elseif i == 20 then p.sm0, p.sm1, p.sm = -20, 16, .35 end
  elseif i < 28 then p = S.keys({ {0,ARM2}, {2,ARM2}, {5,STAND} }, i-22)
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28)
  elseif i < 38 then p = S.keys({ {0,HU}, {3,D1,"out"}, {5.4,FLAT,"in"}, {6,FLAT} }, i-31); p.dead = i > 34
  elseif i < 42 then p = S.keys({ {0,STAND}, {3,PULL,"out"} }, i-38); p.sway = sin(i*2)*2
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.9; p.dy = p.dy + s*1.2; p.dt = p.dt + s*4; p.gy = p.gy + s; p.sway = s*1.5
  elseif i < 52 then p = copy(STAND); p.lying = sin((i-48)/4*2*pi)
  elseif i < 56 then p = S.keys({ {0,UP1}, {2,UP2,"out"}, {3,UP2} }, i-52)
  elseif i < 60 then p = S.keys({ {0,STAND}, {3,TOP1,"out"} }, i-56); p.gb, p.kb = i > 57 and -1 or 1, i > 57 and -1 or 1
  else p = S.keys({ {0,TOP2}, {1,FLAT}, {2,FLAT}, {3,D1} }, i-60) end
  figure(C, p)
end
local w, h = ELITE and 240 or 160, ELITE and 124 or 84
S.sheet(ROOT, "drowned" .. (ELITE and "_elite" or ""), w, h, 64, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"arm",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"pull",38,41}, {"idle",42,47}, {"under",48,51}, {"up",52,55}, {"topple",56,59}, {"fallen",60,63} } })
print(app.params.kind)
