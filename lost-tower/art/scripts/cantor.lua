-- The Bone Cantor: --script-param kind=small|elite
-- The tallest and thinnest of the dead: a wet habit, a high pointed hood, the jaw open. Drowned light burns in its hand bell.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, rad, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs
local BONE = S.ramp("#17120f", "#30271f", "#52453a", "#7d6c58", "#a99578", "#d0bd9b", "#f1e6c6")
local ROBE = S.ramp("#07090b", "#0f1417", "#192125", "#263136", "#374549", "#506163", "#788a86")
local TRIM = ELITE and S.GOLD or S.ramp("#20180d", "#3d2f18", "#62502a", "#8b7440", "#b59b5e", "#dcc68c")
local BELL = S.ramp("#121512", "#252a22", "#434838", "#696c50", "#97956e", "#c7c197")
local LIGHT = S.ramp("#0f4a40", "#1a7d69", "#2fb89a", "#7fe6c8", "#dcfff2")
local function P(hx,hy, sx,sy, dx,dy,dt, gx,gy,ga, o) local p = { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, gx=gx, gy=gy, ga=ga, jaw=1.4, lit=.5, sway=0, step=0 }; for k, v in pairs(o or {}) do p[k] = v end; return p end
local function figure(D, p)
  local C = S.scaled(D, K)
  local function bone(x0, y0, x1, y1, r0, r1, b) C:limb(x0, y0, x1, y1, r0, r1, BONE, { bias = b }) end
  local function sleeve(sx, sy, hx, hy, b, bend) local ex, ey = S.joint(sx, sy, hx, hy, 12.4, 12.4, bend)
    C:loft({ {sx, sy, 2.6}, {ex, ey, 3}, {ex+(hx-ex)*.55, ey+(hy-ey)*.55+2.4, 4.6}, {ex+(hx-ex)*.66-1, ey+(hy-ey)*.66+8, 3} }, ROBE, { bias = b, fold = { 2, .5, 1 }, tear = .4, seed = 4 }); bone(ex+(hx-ex)*.5, ey+(hy-ey)*.5, hx, hy, 1.2, 1, b + .1); C:ball(hx, hy, 1.8, 1.6, BONE, { bias = b + .14 }) end
  local g = rad(p.ga); local function B(f, s) return p.gx + cos(g)*f - sin(g)*s, p.gy + sin(g)*f + cos(g)*s end
  sleeve(p.sx-1.6, p.sy+1, p.gx - (p.apart or 1), p.gy + 1, -.2, p.bend or 1)
  if not p.fallen then for _, q in ipairs({ -1, 1 }) do local fx = p.hx + q*3 + q*p.step; bone(p.hx+q, p.hy+14, fx, -2, 1.4, 1, -.14); C:limb(fx-1, -1.2, fx+4.4, -1, 1.2, .8, BONE, { bias = -.06 }) end end
  local sw = p.sway
  C:loft({ {p.hx+.2, p.hy-3, 4.6}, {p.hx-sw*.2, p.hy+7, 5.8}, {p.hx-sw*.6-.6, p.hy+17, 7}, {p.hx-sw-1, p.hy+25, 7.8} }, ROBE, { fold = { 3.2, .9, p.hx*.3 + sw*.6 }, tear = .5, seed = 6, bias = .02 })
  C:loft({ {p.sx, p.sy-1, 3.8}, {p.sx*.65+p.hx*.35, p.sy*.65+p.hy*.35, 5}, {p.hx, p.hy, 4.4} }, ROBE, { fold = { 2.4, .5, 2 }, bias = .02, curve = .9 })
  C:limb(p.sx+2.4, p.sy, p.hx+3, p.hy, .9, .9, TRIM, { bias = -.04 }); C:limb(p.hx+3, p.hy, p.hx+4-sw*.7, p.hy+20, .9, .7, TRIM, { bias = -.08 }); C:limb(p.hx-4.6, p.hy-1, p.hx+4.6, p.hy-.6, .9, .9, S.WOOD, { bias = .06 })
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local x, y = H(-1.6, 3); bone(p.sx, p.sy, x, y, 1.5, 1.4, -.1)
  -- the high hood, then the skull in it
  local a0, b0 = H(-2, 5); local a1, b1 = H(-1.6, -1); local a2, b2 = H(-3, -8); local a3, b3 = H(-6.4, -15.4)
  C:loft({ {a0, b0, 5}, {a1, b1, 6}, {a2, b2, 3.6}, {a3, b3, .8} }, ROBE, { bias = .06, fold = { 2.4, .4, 1 } })
  x, y = H(1.8, .4); C:ball(x, y, 3.5, 5.2, S.DARK, { rot = r }); x, y = H(1.6, -.4); C:ball(x, y, 3.2, 3.4, BONE, { rot = r, bias = 0 })
  x, y = H(2.2, 3.4 + p.jaw); C:ball(x, y, 2.2, 1.3, BONE, { rot = r, bias = -.08 }); x, y = H(3.2, -.6); C:ball(x, y, 1.1, 1.2, S.DARK); x, y = H(1.2, -.5); C:ball(x, y, 1, 1.2, S.DARK); x, y = H(2.6, 1.4); C:dot(floor(x), floor(y), S.DARK, { flat = true, glow = .2 })
  local t0x, t0y = H(.6, -5); local t1x, t1y = H(4.6, -2.4); local t2x, t2y = H(4.4, 4); C:limb(t0x, t0y, t1x, t1y, .8, .8, TRIM, { bias = -.02 }); C:limb(t1x, t1y, t2x, t2y, .8, .7, TRIM, { bias = -.06 })
  -- the hand bell: its mouth looks down along ga
  local x0, y0 = B(0, 0); local x1, y1 = B(3, 0); C:limb(x0, y0, x1, y1, 1, 1, S.IRON)
  C:blade(p.gx, p.gy, g, 3, 12, function(f) local k = (f-3)/9; local w = 2 + 3.2*k^1.5 + (k > .86 and .8 or 0); return -w, w end, function(f, k) return (k-.5)*1.8, (f > 10.6 and .16 or 0) + (abs(f-6) < .5 and -.2 or 0) end, BELL)
  local l = p.lit; local cx, cy = B(12.6, 0); C:ball(cx, cy, 2.6 + l*1.4, 1.4 + l*1.2, LIGHT, { flat = true, glow = .45 + l*.55 }); if l > .6 then for q = 0, 5 do local e, d = q/6*2*pi + l*3, 5 + l*3; C:dot(cx + cos(e)*d, cy + sin(e)*d, LIGHT, { flat = true, glow = .6 }) end end
  if p.sm0 then S.smear(D, p.sx*K, p.sy*K, 34*K, p.sm0, p.sm1, p.sm, S.ramp("#1a7d69", "#5fd0b2", "#dcfff2")) end
  sleeve(p.sx+1.2, p.sy+1.4, p.gx, p.gy, .04, p.bend or 1)
end
--              hip       shoulder  head       bell
local STAND = P(-1,-28,   2,-43,    6,-48,8,   13,-31,80)
local SING1 = P(-2,-28,   0,-43,    3,-49,-22, 11,-40,70, { jaw = 3, lit = .8, sway = 2 })
local SING2 = P(-1,-29,   1,-44,    3,-50,-34, 9,-63,-90, { jaw = 4, lit = 1, sway = 4, bend = -1 })
local LIT1  = P(-3,-27,   -1,-42,   3,-47,2,   4,-34,40, { jaw = 1.6, lit = .9, sway = 3 })
local LIT2  = P(2,-27,    7,-41,    13,-46,14, 27,-38,0, { jaw = 3.6, lit = 1, sway = 6, step = 3 })
local BL1   = P(-4,-27,   -2,-42,   3,-47,-6,  -8,-56,-120, { jaw = 2, lit = .5, sway = 2, step = 2, bend = -1 })
local BL2   = P(4,-25,    12,-37,   19,-41,18, 32,-22,40, { jaw = 3.4, lit = .5, sway = 7, step = 5 })
local HU    = P(-4,-27,   -5,-42,   -3,-48,-26, 6,-26,120, { jaw = 3.6, lit = .3, sway = -4 })
local D1    = P(0,-14,    5,-27,    11,-30,34, 17,-14,70, { jaw = 3, lit = .2, sway = 4 })
local FLAT  = P(-6,-7,    10,-7,    18,-6,70,  28,-4,10, { jaw = 3, lit = 0, sway = 14 })
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then local s = sin(i/10*2*pi); p = copy(STAND); p.step = s*6; p.hy = p.hy + abs(s)*.8; p.sy = p.sy + abs(s); p.dy = p.dy + abs(s); p.sway = 3 + s*2; p.gy = p.gy + s; p.ga = p.ga + s*8
  elseif i < 18 then p = S.keys({ {0,STAND}, {7,BL1,"out"} }, i-10); p.bend = i > 13 and -1 or 1
  elseif i < 22 then p = S.keys({ {0,BL1}, {1,BL2}, {3,BL2} }, i-18 + (i == 18 and .5 or 0)); p.bend = i == 18 and -1 or 1; if i == 18 then p.sm0, p.sm1, p.sm = -130, -40, .7 elseif i == 19 then p.sm0, p.sm1, p.sm = -80, 30, .7 end
  elseif i < 28 then p = S.keys({ {0,BL2}, {2,BL2}, {5,STAND} }, i-22)
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28)
  elseif i < 38 then p = S.keys({ {0,HU}, {3,D1,"out"}, {5.4,FLAT,"in"}, {6,FLAT} }, i-31); p.fallen = i > 33
  elseif i < 42 then p = S.keys({ {0,STAND}, {2,LIT1}, {3,LIT1} }, i-38)
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.7; p.dy = p.dy + s; p.jaw = 1.6 + s*.8; p.gy = p.gy + s*.8; p.sway = s; p.lit = .5 + s*.15
  elseif i < 52 then p = S.keys({ {0,STAND}, {2,SING1}, {3,SING2} }, i-48); p.bend = i == 51 and -1 or 1
  elseif i < 56 then local s = sin((i-52)/4*2*pi); p = copy(SING2); p.ga = -90 + s*24; p.gx = p.gx + s*2; p.dt = p.dt + s*3; p.lit = .9 + s*.1; p.jaw = 3.6 + s
  else p = S.keys({ {0,LIT2}, {1,LIT2}, {3,STAND} }, i-56) end
  figure(C, p)
end
local w, h = ELITE and 192 or 128, ELITE and 136 or 92
S.sheet(ROOT, "cantor" .. (ELITE and "_elite" or ""), w, h, 64, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"glow",38,41}, {"idle",42,47}, {"song",48,55}, {"light",56,59} } })
print(app.params.kind)
