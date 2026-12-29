-- The bare dead of the Flooded Crypts: --script-param kind=small|elite
-- After the skeleton in concept/style_reference.png: bent low, arms down to the knees, long fingers, a skull that never moves.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local BONE = ELITE and S.ramp("#14100f", "#2b231f", "#4b3e35", "#75634f", "#a1896a", "#c9b38c", "#efe2bd") or S.ramp("#17120f", "#30271f", "#52453a", "#7d6c58", "#a99578", "#d0bd9b", "#f1e6c6")
local SKULL = S.ramp("#1d1713", "#3b3027", "#665644", "#978368", "#c5b08c", "#e2d2ac", "#f8eed0")
local RAG = S.ramp("#0a090b", "#141114", "#211c1e", "#322a2a", "#493d38", "#65564b")
local NAIL = ELITE and S.STEEL or BONE

local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy, kx,ky, o) local p = { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, ax=ax, ay=ay, bx=bx, by=by, gx=gx, gy=gy, kx=kx, ky=ky, ga=60, ka=70, jaw=0, gb=1, kb=1 }; for k, v in pairs(o or {}) do p[k] = v end; return p end
local function figure(D, p)
  local C = S.scaled(D, K)
  local function bone(x0, y0, x1, y1, r0, r1, b) C:limb(x0, y0, x1, y1, r0, r1, BONE, { bias = b, tex = function(t, s) return (abs(t-.5) < .32 and -.06 or .08) + (S.hash(floor(t*8), floor(x0), 7)-.5)*.14 end }) end
  local function leg(hx, hy, fx, fy, b, drag)
    local kx, ky = S.joint(hx, hy, fx, fy-2.6, 12.6, 12.6, hy > -8 and 1 or -1)
    bone(hx, hy, kx, ky, 1.8, 1.3, b - .02); bone(kx, ky, fx, fy-2.6, 1.4, .95, b); C:ball(kx+.2, ky, 2, 1.9, BONE, { bias = b + .08 })
    if drag then C:limb(fx, fy-2.4, fx-5, fy-1, 1.4, .8, BONE, { bias = b }) else C:limb(fx-1.4, fy-1.2, fx+4.8, fy-1, 1.4, .8, BONE, { bias = b + .05 }) end
  end
  local function arm(sx, sy, hx, hy, a, b, bend)
    local ex, ey = S.joint(sx, sy, hx, hy, 14, 13.4, bend)
    bone(sx, sy, ex, ey, 1.6, 1.15, b); bone(ex, ey, hx, hy, 1.35, 1, b + .02); C:ball(ex, ey, 1.7, 1.7, BONE, { bias = b + .08 }); C:ball(hx, hy, 1.9, 1.7, BONE, { bias = b + .06 })
    for i = -1, 2 do local r = rad(a + i*17); local l = ELITE and 7.6 or 5.6 -- the fingers
      local mx, my = hx + cos(r)*l*.55, hy + sin(r)*l*.55; local r2 = r + .35; C:limb(hx, hy, mx, my, .75, .65, BONE, { bias = b + .08 }); C:limb(mx, my, mx + cos(r2)*l*.6, my + sin(r2)*l*.6, .65, .3, NAIL, { bias = b + .16 }) end
  end
  local lean = math.atan(p.hy - p.sy, p.hx - p.sx); local long = sqrt((p.hx-p.sx)^2 + (p.hy-p.sy)^2)
  local function T(f, s) return p.sx + cos(lean)*f - sin(lean)*s, p.sy + sin(lean)*f + cos(lean)*s end
  local stage = p.out or 9 -- how much has come out of the wall
  if stage >= 1 then arm(p.sx-1.6, p.sy+.8, p.kx, p.ky, p.ka, -.2, p.kb) end
  if stage >= 3 then leg(p.hx-1.2, p.hy, p.bx, p.by, -.18, p.drag) end
  if stage >= 2 then
    local x0, y0 = T(-.5, 0); local x1, y1 = T(long*.32, -1.6); local x2, y2 = T(long*.66, -.6); local x3, y3 = T(long, 0)
    C:loft({ {x0, y0, 3.8}, {x1, y1, 5.4}, {x2, y2, 3} }, BONE, { bias = -.08, curve = .95, tex = function(u, v) return (sin(v*pi*2*3.6 + abs(u)*1.8) > .1 and -.36 or .12) + (abs(u+.6) < .12 and .1 or 0) end })
    if stage >= 3 then bone(x2, y2, x3, y3, 1.9, 2.1, -.06); for i = 0, 4 do local bx, by = T(long*(.1 + i*.2), -5.2 + i*.7); C:ball(bx, by, 1.1, 1.1, BONE, { bias = .1 }) end end -- the spine stands out
  end
  if stage >= 3 then
    leg(p.hx+1, p.hy, p.ax, p.ay, .02)
    C:ball(p.hx, p.hy-.3, 3.8, 2.6, BONE, { bias = -.02 })
    C:loft({ {p.hx+.6, p.hy-1.4, 3.4}, {p.hx+.4-(p.sway or 0)*.4, p.hy+4, 3}, {p.hx-(p.sway or 0), p.hy+9, 2.2} }, RAG, { fold = { 2.2, .6, p.hx }, tear = .7, seed = 6, bias = .06 })
  end
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  if stage >= 2 then local nx, ny = H(-2, 2.6); bone(p.sx+.4, p.sy-.6, nx, ny, 1.4, 1.2, -.1) end
  local jx, jy = H(2, 3.5 + p.jaw); C:ball(jx, jy, 2.7, 1.5, SKULL, { rot = r, bias = -.12 })
  local cx, cy = H(-.4, -.8); C:ball(cx, cy, 4.9, 4.4, SKULL, { rot = r, bias = .04, tex = function(u, v) return (v > .35 and -.1 or 0) + (S.fbm(u*3+3, v*3, 6, 2)-.5)*.2 + (abs(u + v*.4 - .1) < .06 and v < -.1 and -.22 or 0) end })
  local ux, uy = H(2.6, 1.3); C:ball(ux, uy, 2.4, 1.9, SKULL, { rot = r })
  local ex, ey = H(2, -.5); C:ball(ex, ey, 1.5, 1.6, S.DARK, { flat = true }); ex, ey = H(4.2, -.3); C:ball(ex, ey, .8, 1.3, S.DARK, { flat = true }); ex, ey = H(4, 1.6); C:dot(floor(ex), floor(ey), S.DARK, { flat = true, glow = .2 })
  for i = 0, 2 do ex, ey = H(1.4+i*1.1, 2.8); C:dot(floor(ex), floor(ey), S.DARK, { flat = true, glow = .3 }) end
  if not p.dead then ex, ey = H(2.4, -.4); D:dot(floor(ex*K), floor(ey*K), SKULL, { flat = true, glow = p.eyes or (ELITE and 1 or .8) }); if p.eyes then ex, ey = H(4.4, -.3); D:dot(floor(ex*K), floor(ey*K), SKULL, { flat = true, glow = p.eyes*.8 }) end end
  if p.sm0 then S.smear(D, p.sx*K, p.sy*K, (p.sr or 30)*K, p.sm0, p.sm1, p.sm, S.ramp("#6f6a60", "#a59d8c", "#ddd6c2")) end
  if stage >= 1 then arm(p.sx+1.2, p.sy+1.2, p.gx, p.gy, p.ga, .04, p.gb) end
  if stage >= 2 then C:ball(p.sx+.8, p.sy+.4, 2.2, 1.9, BONE, { bias = .12 }) end
end
--              hip        shoulder  head       front  back    hands
local STAND = P(-5,-22,    7,-31,    15,-34,8,  4,0, -10,0,   15,-9,  5,-7)
local LOW   = P(-8,-18,    4,-25,    13,-27,2,  4,0, -14,0,   17,-30, 2,-40, { ga = -40, ka = -80, gb = -1, kb = -1, jaw = 1.6 })
local UP    = P(-7,-21,    3,-31,    11,-35,-8, 5,0, -13,0,   7,-52, -2,-14, { ga = -70, ka = 90, gb = -1, jaw = 2.4 })
local HIT   = P(3,-19,     15,-27,   24,-29,12, 14,0, -11,0,  33,-14, 8,-34, { ga = 40, ka = -60, kb = -1, jaw = 2.4, sway = 4 })
local UP2   = P(2,-20,     13,-30,   21,-34,-4, 14,0, -10,0,  22,-10, 14,-52, { ga = 70, ka = -70, kb = -1, jaw = 2.4 })
local HIT2  = P(6,-17,     18,-25,   27,-26,14, 18,0, -10,0,  14,-10, 37,-12, { ga = 80, ka = 30, jaw = 2.4, sway = 5 })
local HU    = P(-7,-22,    -2,-35,   2,-41,-34, 6,0, -12,0,   10,-22, -12,-20, { ga = 10, ka = 150, jaw = 2.6 })
local D1    = P(-2,-10,    8,-19,    17,-20,36, 8,0, -13,0,   20,-4, 6,-3, { ga = 30, jaw = 2 })
local FLAT  = P(-10,-4,    7,-5,     17,-4.5,16, 1,0, -26,-1, 26,-2,  20,-1.6, { ga = 0, ka = 5, jaw = 1 })
local COIL  = P(-9,-12,    2,-19,    11,-20,-6, 1,0, -12,0,   14,-3,  0,-3, { ga = 40, ka = 60, jaw = 1.6 })
local AIR   = P(-13,-26,   3,-30,    12,-33,-4, -26,-16, -31,-22, 27,-38, 24,-27, { ga = -20, ka = 10, gb = -1, kb = -1, jaw = 3 })
local KNEEL = P(-7,-13,    5,-18,    14,-19,18, 3,0, -14,0,   17,-2, 5,-2, { ga = 30, jaw = 1 })
local W0    = P(-4,-20,    -2,-26,   1,-25,6,   3,0, -10,0,   6,-16, -6,-15, { out = 0, eyes = 1 })
local W1    = P(-6,-20,    2,-26,    9,-28,-4,  3,0, -10,0,   18,-16, 13,-38, { out = 1, ga = 40, ka = -50, kb = -1, jaw = 2 })
local W2    = P(-6,-19,    6,-24,    15,-25,8,  3,0, -11,0,   20,-7, 12,-8, { out = 2, ga = 50, jaw = 2.4 })
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then -- a scurry: long low steps, one foot drags, the skull stays where it is
    local k = i/10
    local function foot(o, lift, reach) local q = (k+o)%1; if q < .5 then return reach - 2*reach*q/.5 - 2, 0 end; local v = (q-.5)/.5; return -reach + 2*reach*S.ease(v) - 2, -lift*sin(pi*v) end
    p = copy(STAND); p.ax, p.ay = foot(0, 8, 14); p.bx, p.by = foot(.5, 2.4, 11); local b = sin(k*4*pi)
    p.hy = p.hy + b*1.4 + 2; p.sy = p.sy + b*.8 + 2; p.sx = p.sx + 2; p.dx = p.dx + 2; p.dy = p.dy + 2; p.gx = p.gx + sin(k*2*pi)*7; p.gy = p.gy + 1 + cos(k*2*pi)*2; p.kx = p.kx - sin(k*2*pi)*8; p.ky = p.ky - cos(k*2*pi)*2; p.sway = 3 + sin(k*2*pi)*2
  elseif i < 18 then p = S.keys({ {0,STAND}, {3,LOW}, {7,UP,"out"} }, i-10); p.gb = i > 12 and -1 or 1; p.kb = (i > 11 and i < 15) and -1 or 1
  elseif i < 22 then p = S.keys({ {0,UP}, {1,HIT}, {3,HIT,"out"} }, i-18 + (i == 18 and .5 or 0)); p.gb = i == 18 and -1 or 1; p.kb = -1
    if i == 18 then p.sm0, p.sm1, p.sm = -110, -10, .8 elseif i == 19 then p.sm0, p.sm1, p.sm = -60, 36, .8 elseif i == 20 then p.sm0, p.sm1, p.sm = 0, 40, .4 end
  elseif i < 28 then p = S.keys({ {0,HIT2}, {1,HIT2}, {5,STAND} }, i-22)
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28); p.gb = -1
  elseif i < 38 then p = S.keys({ {0,HU}, {3,D1,"out"}, {5.4,FLAT,"in"}, {6,FLAT} }, i-31); p.dead = i > 34; p.drag = i > 33
  elseif i < 42 then p = S.keys({ {0,COIL}, {1,AIR}, {3,AIR} }, i-38 + (i == 38 and .4 or 0)); p.gb, p.kb = -1, -1; p.drag = true; if i == 41 then p.sy = p.sy + 5; p.dy = p.dy + 7; p.gy = p.gy + 14; p.ky = p.ky + 12 end
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.9; p.hy = p.hy + s*.4; p.gx = p.gx + s*1.2; p.kx = p.kx - s; p.sway = s
  elseif i < 56 then -- out of the wall
    if i == 48 then p = copy(W0) elseif i == 49 then p = copy(W0); p.dx = 4; p.out = 1; p.gx, p.gy = 12, -18; p.kx, p.ky = 6, -36; p.kb = -1; p.ka = -60
    elseif i < 52 then p = S.keys({ {0,W1}, {2,W2} }, i-50); p.out = i == 50 and 1 or 2; p.kb = i == 50 and -1 or 1
    else p = S.keys({ {0,W2}, {3,STAND} }, i-52); p.out = i == 52 and 2 or 9 end
  elseif i < 58 then p = S.keys({ {0,HIT}, {1,UP2} }, i-56); p.kb = -1
  elseif i < 60 then p = copy(HIT2); if i == 58 then p.sm0, p.sm1, p.sm = -90, 24, .8 else p.sm0, p.sm1, p.sm = -30, 34, .5 end
  else p = S.keys({ {0,FLAT}, {1,FLAT}, {3,KNEEL} }, i-60); p.drag = i < 62 end
  figure(C, p)
end
local w, h = ELITE and 216 or 144, ELITE and 116 or 80
S.sheet(ROOT, "wretch" .. (ELITE and "_elite" or ""), w, h, 64, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"leap",38,41}, {"idle",42,47}, {"rise",48,55}, {"again",56,59}, {"prone",60,63} } })
print(app.params.kind)
