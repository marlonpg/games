-- The tower guards: --script-param kind=small|elite
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, rad, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs
local PLATE = ELITE and S.ramp("#0e0c10", "#1c191f", "#2f2a31", "#494148", "#6a5f64", "#94868a", "#c9b9b2") or S.ramp("#0f1014", "#1c1e24", "#2e3138", "#484c52", "#686b6e", "#8f908d", "#bdbab0")
local CLOTH = ELITE and S.ramp("#1f0709", "#3b0d10", "#5e1719", "#842722", "#a8402f", "#c96546") or S.ramp("#100d16", "#1e1828", "#302740", "#463a58", "#605272", "#80708e")
local TRIM = ELITE and S.GOLD or S.IRON

local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,a, qx,qy,qa) return { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, ax=ax, ay=ay, bx=bx, by=by, gx=gx, gy=gy, a=a, qx=qx, qy=qy, qa=qa } end
local function shield(C, x, y, deg)
  local a = rad(deg + 90)
  C:blade(x, y, a, -15, 19, function(f) local w = f < -11 and 7.4*math.sqrt(max(0, 1-((-11-f)/4)^2))^.6 or (f < 3 and 7.6 or 7.6*(1-((f-3)/16)^1.7)); return -w, w end,
    function(f, k, s) local e = (k-.5)*2
      local mark = (abs(s) < 1.1 and f > -9 and f < 11) or (abs(f+2) < 1.2 and abs(s) < 5)
      return e*.6, (abs(e) > .78 and .2 or -.06) + (mark and .26 or 0) + (S.hash(floor(f), floor(s), 3)-.5)*.1 end, ELITE and CLOTH or PLATE)
  local bx, by = x + cos(a)*-2, y + sin(a)*-2; C:ball(bx, by, 2.1, 2.1, TRIM, { bias = .1 })
end
local function figure(D, p)
  local C = S.scaled(D, K)
  local a = rad(p.a)
  local function leg(hx, hy, fx, fy, b)
    local kx, ky = S.joint(hx, hy, fx, fy-3, 12.6, 12.2, -1)
    C:limb(hx, hy, kx, ky, 3.4, 2.4, PLATE, { bias = b - .05 }); C:limb(kx, ky, fx, fy-3, 2.5, 1.8, PLATE, { bias = b, tex = function(t, s) return abs(s) < .2 and .12 or 0 end })
    C:ball(kx+.4, ky, 2.7, 2.7, PLATE, { bias = b + .1 }); C:limb(fx-1.2, fy-1.6, fx+5, fy-1.2, 2, 1.2, PLATE, { bias = b - .03 })
  end
  local function arm(sx, sy, hx, hy, b, bend)
    local ex, ey = S.joint(sx, sy, hx, hy, 9.8, 9.6, bend or 1)
    C:limb(sx, sy, ex, ey, 2.5, 2.1, PLATE, { bias = b - .03 }); C:limb(ex, ey, hx, hy, 2.4, 1.8, PLATE, { bias = b }); C:ball(ex, ey, 2.4, 2.4, PLATE, { bias = b + .08 }); C:ball(hx, hy, 2.2, 2.1, S.BOOT, { bias = b + .12 })
  end
  local function sword()
    local function W(f, s) return p.gx + cos(a)*f - sin(a)*s, p.gy + sin(a)*f + cos(a)*s end
    local x0, y0 = W(-5, 0); local x1, y1 = W(4, 0); C:limb(x0, y0, x1, y1, 1.3, 1.3, S.COAT)
    C:blade(p.gx, p.gy, a, 4, 38, function(f) local k = (f-4)/34; local w = k < .8 and 2.5-.3*k or 2.2*(1-(k-.8)/.2); return -w, w end,
      function(f, k) return k < .5 and -.6 or .6, (abs(k-.5) < .16 and -.18 or .02) + (S.hash(floor(f/2), 1, 5) > .82 and -.12 or 0) end, ELITE and S.ramp("#2a1210", "#5a2417", "#8f4524", "#c4753a", "#e9ab5c", "#ffe09a") or S.STEEL)
    x0, y0 = W(4, -5.6); x1, y1 = W(4, 5.6); C:limb(x0, y0, x1, y1, 1.2, 1.2, TRIM, { bias = .1 })
  end
  arm(p.sx-2, p.sy+1.5, p.qx, p.qy, -.16)
  if p.back then shield(C, p.qx, p.qy, p.qa) end
  leg(p.hx-1.6, p.hy, p.bx, p.by, -.17)
  -- half cape
  C:loft({ {p.sx-3, p.sy, 3.4}, {p.sx-6, p.sy+14, 5.4}, {p.sx-8-(p.sway or 0), p.sy+31, 6.4} }, CLOTH, { fold = { 3, .7, p.sx*.3 }, tear = .3, seed = 6, bias = -.16, curve = .6 })
  leg(p.hx+1.4, p.hy, p.ax, p.ay, 0)
  C:loft({ {p.sx, p.sy-2, 5}, {p.sx*.7+p.hx*.3+.6, p.sy*.7+p.hy*.3, 7}, {p.hx+.2, p.hy-3, 5}, {p.hx, p.hy, 5.2} }, PLATE, { bias = -.02, tex = function(u, v) return (abs(u-.3) < .1 and .1 or 0) + (abs(v-.62) < .04 and -.2 or 0) end })
  C:loft({ {p.hx+.6, p.hy-3, 4.6}, {p.hx+.8, p.hy+5, 5.2}, {p.hx+.6, p.hy+15, 5.2} }, CLOTH, { fold = { 2.4, .5, p.hx*.4 }, tear = .28, seed = 2, bias = .02 })
  C:limb(p.hx-4.6, p.hy-2, p.hx+4.8, p.hy-2, 1.2, 1.2, S.BOOT, { bias = .1 })
  -- great helm with a burning slit
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local x0, y0 = H(-.6, 3.4); C:limb(p.sx, p.sy-1, x0, y0, 2.8, 2.8, PLATE, { bias = -.16 })
  local t0x, t0y = H(-.2, -5.6); local t1x, t1y = H(0, 0); local t2x, t2y = H(.4, 5.2)
  C:loft({ {t0x, t0y, 3.4}, {t1x, t1y, 4.8}, {t2x, t2y, 4.2} }, PLATE, { curve = .92, bias = .06, tex = function(u, v) return (abs(u-.45) < .1 and .16 or 0) + ((abs(v-.48) < .06) and -.2 or 0) end })
  for i = 0, 3 do local ex, ey = H(.6+i*1.1, -.4); C:dot(ex, ey, S.DARK, { flat = true, glow = .3 }) end
  if not p.dead then for i = 1, 2 do local ex, ey = H(.8+i*1.1, -.4); D:dot(floor(ex*K), floor(ey*K), S.FIRE, { flat = true, glow = i == 2 and 1 or .55 }) end end
  if ELITE then
    for _, s in ipairs({ -1, 1 }) do local hx, hy = H(s*3, -4); local mx, my = H(s*7.4, -7); local nx, ny = H(s*7, -13); C:limb(hx, hy, mx, my, 1.6, 1.3, S.BONE); C:limb(mx, my, nx, ny, 1.3, .3, S.BONE) end
  else local hx, hy = H(-1, -6); local mx, my = H(-6, -7.6); C:limb(hx, hy, mx, my, 1.2, 1.4, CLOTH, { bias = .12 }); local nx, ny = H(-10, -1); C:limb(mx, my, nx, ny, 1.4, .5, CLOTH, { bias = .05 }) end
  if p.sm0 then S.smear(D, p.gx*K, p.gy*K, 40*K, p.sm0, p.sm1, p.sm, ELITE and S.FIRE or nil) end
  if p.front then sword(); arm(p.sx+1.4, p.sy+2, p.gx, p.gy, 0) else arm(p.sx+1.4, p.sy+2, p.gx, p.gy, 0); sword() end
  C:ball(p.sx+1, p.sy+1, 4.2, 3.6, PLATE, { bias = .05, tex = function(u, v) return (v > .3 and v < .5) and -.18 or 0 end })
  if not p.back then shield(C, p.qx, p.qy, p.qa) end
end
--              hip        shoulder  head        front  back   sword           shield
local STAND = P(0,-25,     1,-43,    3,-52,2,    7,0, -7,0,    -7,-31,-118,    12,-30,2)
local HIT   = P(-2,-24,    -2,-42,   0,-51,-4,   7,0, -9,0,    -10,-32,-126,   8,-32,-8)
local W1    = P(-3,-24,    -5,-42,   -3,-51,-6,  8,0, -9,0,    -6,-49,-140,    10,-28,8)
local W2    = P(-5,-23,    -9,-40,   -7,-49,-10, 9,0, -10,0,   -13,-50,-172,   8,-26,14)
local S1    = P(8,-21,     13,-37,   18,-45,10,  18,0, -9,0,   30,-30,2,       -2,-28,24)
local S2    = P(9,-19,     15,-34,   20,-42,16,  18,0, -10,0,  26,-16,40,      -3,-26,30)
local HU    = P(-4,-23,    -9,-39,   -11,-47,-24, 7,0, -10,0,  2,-26,70,       0,-24,40)
local BR    = P(-1,-20,    -7,-35,   -6,-43,20,  9,0, -10,0,   8,-16,64,       -12,-18,60)
local D1    = P(1,-13,     4,-29,    8,-36,30,   10,0, -10,0,  16,-12,40,      -4,-10,70)
local D2    = P(-2,-5,     14,-6,    23,-6,84,   -16,-1, -20,0, 28,-3,4,       4,-3,88)
local AIM   = P(-6,-21,    -6,-37,   -2,-45,2,   8,0, -13,0,   -12,-33,-6,     8,-30,4)
local DASH  = P(9,-19,     17,-32,   23,-39,14,  20,0, -14,0,  32,-29,0,       2,-27,20)
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then
    local k = i/10; local ph = k*2*pi
    local function foot(o) local q = (k+o)%1; if q < .58 then return 10 - 18*q/.58, 0 end; local v = (q-.58)/.42; return -8 + 18*S.ease(v), -4.5*sin(pi*v) end
    p = copy(STAND); p.ax, p.ay = foot(0); p.bx, p.by = foot(.5); local b = sin(ph*2)
    p.hy = p.hy + b*.8; p.sy = p.sy + b*.9; p.dy = p.dy + b; p.qy = p.qy + b*.8; p.gy = p.gy + b; p.sx = p.sx + 1; p.dx = p.dx + 1; p.sway = 2 + sin(ph)
  elseif i < 18 then p = S.keys({ {0,STAND}, {4,W1,"out"}, {7,W2,"out"} }, i-10)
  elseif i < 22 then p = S.keys({ {0,W2}, {1,S1}, {3,S2,"out"} }, i-18 + (i == 18 and .55 or 0)); p.front = true; p.back = true
    if i == 18 then p.sm0, p.sm1, p.sm = -150, -30, .9 elseif i == 19 then p.sm0, p.sm1, p.sm = -80, 20, .9 elseif i == 20 then p.sm0, p.sm1, p.sm = -10, 38, .5 end
  elseif i < 28 then p = S.keys({ {0,S2}, {2,S2}, {5,STAND} }, i-22); p.front = i < 26; p.back = i < 26
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28); p.back = i < 30
  elseif i < 38 then p = S.keys({ {0,HU}, {3,D1,"out"}, {5.4,D2,"in"}, {6,D2} }, i-31); p.dead = i > 35; p.back = true; p.front = true
  elseif i < 40 then p = S.keys({ {0,HIT}, {2,STAND} }, i-38)
  elseif i < 42 then p = copy(BR); local s = (i-40)*2-1; p.dx = p.dx + s; p.sy = p.sy + s*.6; p.back = true
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.7; p.dy = p.dy + s*.9; p.gy = p.gy + s*.8; p.qy = p.qy + s*.6; p.sway = s
  elseif i < 52 then p = S.keys({ {0,STAND}, {3,AIM,"out"} }, i-48)
  else p = copy(DASH); local s = i-52; p.front = true; p.back = true; p.ax = 20 - s*5; p.bx = -14 + s*5; p.sway = 10 + (s%2)*2; p.sm0, p.sm1, p.sm = -7, 7, .8 end
  figure(C, p)
end
local w, h = ELITE and 240 or 168, ELITE and 142 or 96
S.sheet(ROOT, ELITE and "guard_elite" or "guard", w, h, 56, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"block",38,39}, {"broken",40,41}, {"idle",42,47}, {"aim",48,51}, {"dash",52,55} } })
