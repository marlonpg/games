-- The risen villagers: --script-param kind=small|elite. The Elite carries its own gravestone.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.62 or 1
local sin, cos, pi, max, min, floor, rad = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad
local FLESH = S.ramp("#14150f", "#25281d", "#3b3f2d", "#565a41", "#747757", "#969672", "#b9b692")
local RAG = ELITE and S.ramp("#120a0b", "#24120f", "#3d1f19", "#573026", "#734637", "#92634d", "#b28769") or S.ramp("#100e0f", "#1e1a1a", "#322a27", "#4a3f37", "#64574a", "#827360", "#a3937b")
local GRAVE = S.ramp("#121119", "#23212c", "#363340", "#4c4854", "#66606a", "#847c82", "#a59b9b")
local EYE = S.ramp("#5a7a2c", "#a8c94a", "#f0ffb0")

local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,a, ex) return { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, ax=ax, ay=ay, bx=bx, by=by, gx=gx, gy=gy, a=a, jaw = ex or 0 } end
local function figure(D, p)
  local C = S.scaled(D, K)
  local a = rad(p.a)
  local function leg(hx, hy, fx, fy, b)
    local kx, ky = S.joint(hx, hy, fx, fy-2, 11.4, 11, -1)
    C:limb(hx, hy, kx, ky, 2.7, 1.8, RAG, { bias = b }); C:limb(kx, ky, fx, fy-2, 1.7, 1.2, FLESH, { bias = b, tex = function(t, s) return s > .2 and -.1 or .04 end })
    C:ball(kx, ky, 1.9, 1.9, FLESH, { bias = b + .06 }); C:limb(fx-1, fy-1.2, fx+4, fy-.9, 1.5, .9, FLESH, { bias = b - .04 })
  end
  local function arm(sx, sy, hx, hy, b)
    local ex, ey = S.joint(sx, sy, hx, hy, 9.4, 9.6, 1)
    C:limb(sx, sy, ex, ey, 2.2, 1.6, RAG, { bias = b }); C:limb(ex, ey, hx, hy, 1.5, 1.1, FLESH, { bias = b }); C:ball(hx, hy, 1.9, 1.7, FLESH, { bias = b + .1 })
  end
  local g2x, g2y = p.gx - cos(a)*11, p.gy - sin(a)*11
  arm(p.sx-1.5, p.sy+1.5, g2x, g2y, -.18)
  leg(p.hx-1.2, p.hy, p.bx, p.by, -.18)
  if ELITE then -- the stone, tied to its back
    local ux, uy = p.sx-p.hx, p.sy-p.hy; local l = math.sqrt(ux*ux+uy*uy); ux, uy = ux/l, uy/l
    local bx, by = p.hx - 7.5*math.abs(uy) - ux*2, p.hy - 7.5*math.abs(ux)*.3
    C:loft({ {bx+ux*21, by+uy*21, 4}, {bx+ux*17, by+uy*17, 6.4}, {bx-ux*4, by-uy*4, 6.8} }, GRAVE, { curve = .45, bias = .04, tex = function(u, v) return ((math.abs(u) < .16 and v > .2 and v < .7) or (math.abs(u) < .55 and math.abs(v-.36) < .06)) and -.28 or (S.fbm(u*3, v*7, 21, 2)-.5)*.3 end })
  end
  leg(p.hx+1.2, p.hy, p.ax, p.ay, 0)
  -- torn shirt over a hollow chest
  C:loft({ {p.sx, p.sy-1.6, 3.6}, {p.sx*.65+p.hx*.35-.6, p.sy*.65+p.hy*.35, 5}, {p.hx, p.hy-1, 4.3}, {p.hx-.6, p.hy+5, 5}, {p.hx-1.2, p.hy+12, 4.8} }, RAG, { fold = { 2.8, .5, p.sx*.2 }, tear = .4, seed = 4, tex = function(u, v) return (S.fbm(u*3, v*9, 12, 2)-.5)*.3 end })
  for i = 0, 2 do local k = .22 + i*.13; local x, y = p.sx + (p.hx-p.sx)*k + 1.6, p.sy + (p.hy-p.sy)*k; C:limb(x-1.6, y, x+2, y+.5, .5, .35, S.BONE, { bias = -.16, shadow = .5 }) end
  C:limb(p.hx-4.2, p.hy-.4, p.hx+4.2, p.hy-.2, .8, .8, S.LINEN, { bias = -.16 })
  -- head: thin hair, sunken eye, hanging jaw
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  C:limb(p.sx, p.sy-1, p.dx-1, p.dy+3, 1.8, 1.7, FLESH, { bias = -.14 })
  local jx, jy = H(1.6, 4.4 + p.jaw*1.8); local kx, ky = H(-1, 2.6); C:limb(kx, ky, jx, jy, 1.7, 1.3, FLESH, { bias = -.08 })
  C:ball(p.dx, p.dy, 4.2, 4.5, FLESH, { rot = r, bias = .05, tex = function(u, v) return (S.hash(floor(u*4), floor(v*4), 7)-.5)*.16 end })
  local ex, ey = H(2, -.2); C:ball(ex, ey, 1.5, 1.4, S.DARK, { shadow = .4 }); local mx, my = H(3.1, 2.9); C:ball(mx, my, 1, .6 + p.jaw*.9, S.DARK, { shadow = 0 })
  for i = 0, 4 do local x0, y0 = H(-3.4+i*1.1, -3.4 - (i == 2 and .8 or 0)); local x1, y1 = H(-5.4+i*.8, 1 + (i*7)%4); C:limb(x0, y0, x1, y1, .6, .3, S.HOOD, { bias = -.05, shadow = .4 }) end
  if not p.dead then D:dot(floor(ex*K), floor(ey*K), EYE, { flat = true, glow = 1 }); if K > 1 then D:dot(floor(ex*K)+1, floor(ey*K), EYE, { flat = true, glow = .6 }) end end
  if p.sm0 then S.smear(D, p.gx*K, p.gy*K, 30*K, p.sm0, p.sm1, .8) end
  -- pitchfork
  local function W(f, s) return p.gx + cos(a)*f - sin(a)*s, p.gy + sin(a)*f + cos(a)*s end
  local x0, y0 = W(-20, 0); local x1, y1 = W(20, 0); C:limb(x0, y0, x1, y1, 1, 1, S.WOOD, { tex = function(t) return .07*sin(t*29) end })
  x0, y0 = W(20, -4.4); x1, y1 = W(20, 4.4); C:limb(x0, y0, x1, y1, .9, .9, S.IRON)
  for _, s in ipairs({ -4.4, 0, 4.4 }) do x0, y0 = W(20, s); x1, y1 = W(32, s*1.05); C:limb(x0, y0, x1, y1, .85, .3, S.IRON, { bias = .14 }) end
  arm(p.sx+1, p.sy+2, p.gx, p.gy, .02)
end

local STAND = P(0,-22, 3,-37, 8,-43,14, 5,0, -6,0, 11,-25,-52)
local W1 = P(-3,-21, -3,-36, 1,-44,-4, 7,0, -9,0, -1,-27,-12, 1)
local W2 = P(-5,-20, -7,-34, -3,-42,-10, 7,0, -10,0, -7,-26,-4, 1)
local S1 = P(7,-18, 13,-31, 19,-36,16, 16,0, -8,0, 24,-24,4, 1)
local R1 = P(5,-18, 11,-30, 17,-34,28, 14,0, -8,0, 18,-17,26)
local HU = P(-3,-21, -8,-35, -9,-42,-26, 6,0, -9,0, 4,-27,-70, 1)
local D1 = P(-4,-13, -5,-27, -4,-34,-20, 9,0, -10,0, 7,-20,-88, 1)
local D2 = P(-6,-4, -20,-6, -27,-6,-82, 9,-1, 5,0, -9,-5,2, 1)
local UP1 = P(-2,-22, -3,-38, 0,-45,-14, 8,0, -9,0, 0,-48,-112, 1)
local UP2 = P(-4,-22, -7,-37, -5,-45,-24, 8,0, -9,0, -6,-51,-140, 1)
local DOWN = P(8,-15, 15,-26, 21,-29,30, 16,0, -9,0, 25,-10,34, 1)
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end

local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then
    local k = i/10; local ph = k*2*pi
    local function foot(o) local q = (k+o)%1; if q < .6 then return 8 - 15*q/.6, 0 end; local v = (q-.6)/.4; return -7 + 15*S.ease(v), -3.4*sin(pi*v) end
    p = copy(STAND); p.ax, p.ay = foot(0); p.bx, p.by = foot(.5)
    p.hy = p.hy + sin(ph*2)*.8; p.sx = p.sx + 2 + sin(ph)*1.3; p.sy = p.sy + 1 + sin(ph*2)*1; p.dx = p.dx + 2 + sin(ph)*1.8; p.dy = p.dy + 1.5 + sin(ph*2+.6)*1.2; p.dt = 18 + sin(ph)*9; p.gx = p.gx + sin(ph)*1.4; p.a = -46 + sin(ph)*5; p.jaw = .5
  elseif i < 18 then p = S.keys({ {0,STAND}, {4,W1,"out"}, {7,W2,"out"} }, i-10)
  elseif i < 22 then p = i == 18 and S.keys({ {0,W2}, {1,S1} }, .7) or S.keys({ {0,S1}, {3,R1} }, (i-19)*.6)
    if i == 19 or i == 18 then p.sm0, p.sm1 = -9, 9 end
  elseif i < 28 then p = S.keys({ {0,R1}, {5,STAND} }, i-22)
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28)
  elseif i < 38 then p = S.keys({ {0,HU}, {2.5,D1,"out"}, {5,D2,"in"}, {6,D2} }, i-31); p.dead = i > 34
  elseif i < 42 then p = copy(D2); local s = (i-38)*pi/2; p.dy = p.dy - 1 - sin(s); p.gy = p.gy - 1 - sin(s)*1.5; p.ay = -1 - max(0, sin(s))*2; p.dt = p.dt + sin(s)*8 -- it twitches: hit it now
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.8; p.dy = p.dy + s*1.1; p.dt = p.dt + s*4; p.gy = p.gy + s*.7
  elseif i < 56 then -- out of the ground
    local k = S.ease((i-48)/7)
    p = S.keys({ {0,UP1}, {1,STAND} }, k); local oy = C.oy; C.oy = oy + floor((1-k)*50*K); figure(C, p); C.oy = oy
    for j = 1, 9 do local s = S.hash(j, 1, 9); C:ball(((j-5)*4.2)*K, -1.4 - sin(k*pi)*s*5*K, (2.4+s*2)*K, (1.8+s)*K, S.COAT, { bias = -.16 }) end
    return
  else p = S.keys({ {0,STAND}, {3,UP1,"out"}, {5,UP2,"out"}, {6,DOWN,"in"}, {7,DOWN} }, i-56); if i == 62 then p.sm0, p.sm1 = -130, 26 end end
  figure(C, p)
end
local w, h = ELITE and 208 or 128, ELITE and 150 or 94
S.sheet(ROOT, ELITE and "villager_elite" or "villager", w, h, 64, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"down",38,41}, {"idle",42,47}, {"rise",48,55}, {"slam",56,63} } })
