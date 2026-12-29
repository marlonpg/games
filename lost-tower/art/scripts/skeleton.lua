-- The dead of the Flooded Crypts: --script-param kind=small|elite shield=yes|no   (no: after its shield is broken)
-- kind=shield draws the shield that the Elite throws. Drawn after the two skeleton GIFs in concept/.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE, BARE = app.params.kind == "elite", app.params.shield == "no"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local SKIN = ELITE and S.ramp("#120d0c", "#251b17", "#40302a", "#64503f", "#8c755b", "#b8a07e", "#e2d2ae") or S.ramp("#140d0b", "#2a1b16", "#472f26", "#6d4c3b", "#977058", "#c0977a", "#e8c9a6")
local SKULL = S.ramp("#1d1613", "#3a2c25", "#64503f", "#957b60", "#c0a583", "#dec7a2", "#f4e6c6")
local RAG = S.ramp("#0a090b", "#141114", "#211c1e", "#322a2a", "#493d38", "#65564b")
local HIDE = S.ramp("#120c0b", "#241815", "#3a2822", "#553c32", "#735445", "#977160")
local RIM = ELITE and S.ramp("#1c1710", "#3a2f1c", "#64522c", "#93793f", "#c2a45a", "#ead18a") or S.ramp("#1c1512", "#3b2b24", "#644a3c", "#946f59", "#c0967a", "#e6c3a2")
local BLADE = ELITE and S.ramp("#13201f", "#22383a", "#3d5a5b", "#66837f", "#9bb3a6", "#d3dfca", "#f6fae8") or S.ramp("#231d1f", "#443a3a", "#73635c", "#a48f80", "#cdb8a2", "#ead9c2", "#fdf3e0")

-- the round shield, seen at an angle: k is how wide it looks (1 = from the front)
local function shield(C, x, y, r, k, rot, inside)
  local c, s = cos(rot), sin(rot)
  C:begin()
  for yy = floor(y-r-2), floor(y+r+2) do for xx = floor(x-r-2), floor(x+r+2) do
    local px, py = xx+.5-x, yy+.5-y; local u, v = (px*c + py*s)/(r*k), (-px*s + py*c)/r; local d = sqrt(u*u + v*v)
    if d <= 1 and d > .8 then C:add(xx, yy, (u*c - v*s)*.7, (u*s + v*c)*.7, .5, (S.hash(floor(v*7), floor(u*5), 3)-.5)*.16) end end end
  C:finish(RIM, {})
  C:begin()
  for yy = floor(y-r-2), floor(y+r+2) do for xx = floor(x-r-2), floor(x+r+2) do
    local px, py = xx+.5-x, yy+.5-y; local u, v = (px*c + py*s)/(r*k), (-px*s + py*c)/r; local d = sqrt(u*u + v*v)
    if d <= .81 then
      local star = not inside and (abs(u)*abs(v) < .008 + .02*max(0, .3-d) and d < .56)
      C:add(xx, yy, inside and -u*.5 or u*.45, inside and -v*.5 or v*.45, .8, (star and .42 or 0) + (inside and -.24 or -.02) + (S.fbm(u*4+3, v*4, 9, 3)-.5)*.34) end end end
  C:finish(HIDE, { shadow = .4 })
  if not inside then C:ball(x, y, 1.9*max(.6, k), 1.9, RIM, { bias = .12 }) end
end

if app.params.kind == "shield" then
  S.sheet(ROOT, "warrior_shield", 48, 48, 8, 8, 24, 24, function(C, i) local a = i/8*pi*2; shield(C, 0, 0, 17, max(.24, abs(cos(a))), .3 + i*.5, i > 2 and i < 6) end, {})
  return
end

local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,a, qx,qy,qk,qr) return { hx=hx, hy=hy, sx=sx, sy=sy, dx=dx, dy=dy, dt=dt, ax=ax, ay=ay, bx=bx, by=by, gx=gx, gy=gy, a=a, qx=qx, qy=qy, qk=qk, qr=qr } end
local function figure(D, p)
  local C = S.scaled(D, K)
  local a = rad(p.a)
  local function bone(x0, y0, x1, y1, r0, r1, b) C:limb(x0, y0, x1, y1, r0, r1, SKIN, { bias = b, tex = function(t, s) return (abs(t-.5) < .3 and -.05 or .05) + (S.hash(floor(t*9), floor(x0), 7)-.5)*.12 end }) end
  local function leg(hx, hy, fx, fy, b)
    local kx, ky = S.joint(hx, hy, fx, fy-3, 12.8, 12.6, -1)
    bone(hx, hy, kx, ky, 2.3, 1.6, b - .02); bone(kx, ky, fx, fy-3, 1.7, 1.1, b); C:ball(kx+.3, ky, 2.2, 2.2, SKIN, { bias = b + .08 })
    C:limb(kx+.3, ky+4, fx, fy-3, 2, 1.7, RAG, { bias = b + .02, tex = function(t) return t*3 % 1 < .3 and .14 or 0 end }) -- old wrappings
    C:limb(fx-1.6, fy-1.5, fx+5, fy-1.1, 1.9, 1.1, RAG, { bias = b + .06 })
  end
  local function arm(sx, sy, hx, hy, b, bend)
    local ex, ey = S.joint(sx, sy, hx, hy, 10.6, 10.2, bend or 1)
    bone(sx, sy, ex, ey, 1.9, 1.3, b); bone(ex, ey, hx, hy, 1.5, 1.1, b + .02); C:ball(ex, ey, 1.8, 1.8, SKIN, { bias = b + .08 }); C:ball(hx, hy, 1.9, 1.8, SKIN, { bias = b + .1 })
  end
  local function sword()
    local function W(f, s) return p.gx + cos(a)*f - sin(a)*s, p.gy + sin(a)*f + cos(a)*s end
    local x0, y0 = W(-6, 0); local x1, y1 = W(4, 0); C:limb(x0, y0, x1, y1, 1.1, 1.1, S.COAT); C:ball(x0, y0, 1.7, 1.7, RIM)
    C:blade(p.gx, p.gy, a, 4, 41, function(f) local k = (f-4)/37; local w = k < .78 and 2.1-.4*k or 1.8*(1-(k-.78)/.22); local n = S.hash(floor(f*.8), 2, 5) > .84 and .7 or 0; return -w + n, w end,
      function(f, k) return k < .5 and -.6 or .6, (abs(k-.5) < .16 and -.16 or .04) + (S.hash(floor(f/2), 1, 5) > .8 and -.16 or 0) end, BLADE)
    x0, y0 = W(4, -4.6); x1, y1 = W(4, 4.6); C:limb(x0, y0, x1, y1, 1.1, 1.1, RIM, { bias = .06 })
  end
  local mx, my = p.sx*.5 + p.hx*.5, p.sy*.5 + p.hy*.5
  local lean = math.atan(p.hy - p.sy, p.hx - p.sx) -- the direction of the spine
  local function T(f, s) return p.sx + cos(lean)*f - sin(lean)*s, p.sy + sin(lean)*f + cos(lean)*s end
  local long = sqrt((p.hx-p.sx)^2 + (p.hy-p.sy)^2)
  -- the arm behind, which only hangs
  local hang = p.arm or 0
  arm(p.sx-2, p.sy+1, p.sx-4 - hang, p.sy+19 - hang*.6, -.2, -1)
  leg(p.hx-1.4, p.hy, p.bx, p.by, -.16)
  -- chest: a cage of ribs around the dark
  local x0, y0 = T(1, 0); local x1, y1 = T(long*.6, .5); local x2, y2 = T(long, 0)
  C:loft({ {x0, y0, 4.6}, {(x0+x1)/2, (y0+y1)/2, 5.8}, {x1, y1, 3.6} }, SKIN, { bias = -.06, curve = .9, tex = function(u, v) return (sin(v*pi*2*3.4 + abs(u)*1.6) > .15 and -.3 or .1) + (abs(u+.55) < .1 and .08 or 0) end })
  bone(x1, y1, x2, y2, 2.5, 2.7, -.04) -- the spine and an empty belly
  leg(p.hx+1.2, p.hy, p.ax, p.ay, .02)
  -- hips and a torn cloth
  C:ball(p.hx, p.hy-.5, 4.4, 3, SKIN, { bias = -.02 })
  local sw = p.sway or 0
  C:loft({ {p.hx, p.hy-2.4, 4.8}, {p.hx-.4-sw*.3, p.hy+4, 5}, {p.hx-1-sw, p.hy+13, 4.6} }, RAG, { fold = { 2.6, .6, p.hx*.5+sw }, tear = .5, seed = 4, bias = .05 })
  C:limb(p.hx-4.6, p.hy-2.6, p.hx+4.6, p.hy-2.2, 1, 1, S.COAT, { bias = .06 })
  if not BARE then
    if p.qk > .16 then C:limb(p.sx+2.6, p.sy, p.qx, p.qy, .8, .8, S.COAT, { bias = .02 }) end -- the strap
    shield(D, p.qx*K, p.qy*K, 13.6*K, p.qk, p.qr, p.inside)
  end
  -- neck and skull
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local nx, ny = H(-1.6, 3); bone(p.sx+.6, p.sy-.4, nx, ny, 1.7, 1.5, -.1)
  local jx, jy = H(1.8, 3.6 + (p.jaw or 0)); C:ball(jx, jy, 2.7, 1.7, SKULL, { rot = r, bias = -.1 })
  local cx, cy = H(-.3, -.8); C:ball(cx, cy, 4.7, 4.5, SKULL, { rot = r, bias = .03, tex = function(u, v) return (v > .35 and -.1 or 0) + (S.fbm(u*3+7, v*3, 5, 2)-.5)*.2 end })
  local ux, uy = H(2.4, 1.4); C:ball(ux, uy, 2.4, 2, SKULL, { rot = r })
  local ex, ey = H(2.2, -.4); C:ball(ex, ey, 1.35, 1.45, S.DARK, { flat = true }); ex, ey = H(4.1, -.2); C:ball(ex, ey, .75, 1.2, S.DARK, { flat = true }); ex, ey = H(3.9, 1.7); C:dot(floor(ex), floor(ey), S.DARK, { flat = true, glow = .2 })
  for i = 0, 2 do ex, ey = H(1.4+i*1.1, 2.9); C:dot(floor(ex), floor(ey), S.DARK, { flat = true, glow = .3 }) end
  if not p.dead then ex, ey = H(2.6, -.3); D:dot(floor(ex*K), floor(ey*K), SKULL, { flat = true, glow = ELITE and 1 or .7 }) end
  if ELITE then for i = -1, 2 do ex, ey = H(-1.4+i*1.7, -4.4 - (i == 1 and .4 or 0)); local tx, ty = H(-1.8+i*2, -8.4 - (i % 2)*1.6); C:limb(ex, ey, tx, ty, 1.1, .4, RIM, { bias = .06 }) end end -- a crown without a kingdom
  if p.sm0 then S.smear(D, p.gx*K, p.gy*K, 43*K, p.sm0, p.sm1, p.sm) end
  if p.front then sword(); arm(p.sx+1.4, p.sy+1.6, p.gx, p.gy, .04, p.bend) else arm(p.sx+1.4, p.sy+1.6, p.gx, p.gy, .04, p.bend); sword() end
  C:ball(p.sx+1, p.sy+.8, 2.7, 2.3, SKIN, { bias = .1 })
end
--              hip        shoulder  head        front  back   sword          shield: place, width, turn
local STAND = P(-1,-25,    3,-40,    10,-48,4,   6,0, -8,0,    15,-21,-13,    -8,-28,.62,-.32)
local LIFT  = P(-3,-22,    1,-36,    8,-44,8,    6,0, -11,0,   15,-19,-13,    -10,-25,.66,-.32)
local UP1   = P(-2,-24,    0,-41,    6,-49,-8,   9,0, -10,0,   8,-44,-60,     -9,-29,.62,-.3)
local UP2   = P(-3,-25,    -3,-42,   2,-51,-14,  11,0, -11,0,  -8,-59,-152,   -11,-31,.6,-.28)
local CUT1  = P(7,-20,     13,-34,   21,-40,10,  19,0, -12,0,  30,-28,10,     0,-35,.5,-.7)
local CUT2  = P(8,-17,     15,-29,   23,-34,16,  19,0, -13,0,  28,-13,22,     2,-33,.46,-.95)
local HU    = P(-4,-23,    -4,-38,   0,-46,-26,  7,0, -10,0,   8,-22,40,      -12,-27,.62,-.2)
local BR    = P(-2,-19,    3,-32,    11,-37,30,  9,0, -11,0,   14,-10,30,     -6,-25,.6,-.5)
local D1    = P(1,-12,     7,-24,    15,-27,40,  10,0, -11,0,  20,-8,20,      -4,-19,.6,-.7)
local D2    = P(-4,-3,     10,-4,    21,-3,80,   -14,-1, -18,0, 26,-2,3,      -8,-4,.3,1.4)
local TH1   = P(-6,-20,    -3,-34,   4,-41,4,    8,0, -14,0,   -8,-27,-5,     -12,-24,.62,-.32)
local TH2   = P(9,-18,     18,-29,   26,-35,14,  22,0, -14,0,  38,-27,0,      2,-29,.5,-.8)
local BA1   = P(2,-21,     7,-35,    14,-42,14,  9,0, -8,0,    18,-15,20,     -3,-29,.74,-.32)
local BA2   = P(-6,-22,    -4,-37,   3,-44,-12,  7,0, -15,0,   12,-20,0,      -20,-27,.9,-.1)
local TW1   = P(-5,-22,    -5,-38,   1,-46,-6,   9,0, -13,0,   16,-22,20,     -18,-42,.8,.4)
local TW2   = P(7,-20,     13,-34,   21,-41,12,  18,0, -12,0,  20,-14,40,     26,-32,.8,.2)
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then -- the march: the knee comes high and the foot is put down slowly
    local k = i/10; local ph = k*2*pi
    local function foot(o) local q = (k+o)%1; if q < .55 then return 11 - 21*q/.55, 0 end; local v = (q-.55)/.45; return -10 + 21*S.ease(v), -7.5*sin(pi*v)^.8 end
    p = copy(STAND); p.ax, p.ay = foot(0); p.bx, p.by = foot(.5); local b = sin(ph*2)
    p.hy = p.hy + b*.9; p.sy = p.sy + b; p.dy = p.dy + b*1.1; p.qy = p.qy + b*1.2; p.gy = p.gy + b*1.1; p.qr = p.qr + sin(ph)*.05; p.sway = 1.5 + sin(ph)*1.6; p.arm = sin(ph)*4
  elseif i < 18 then p = S.keys({ {0,STAND}, {3,LIFT}, {5,UP1}, {7,UP2,"out"} }, i-10); p.bend = i > 13 and -1 or 1; p.jaw = i > 14 and 1.2 or 0
  elseif i < 22 then p = S.keys({ {0,UP2}, {1,CUT1}, {3,CUT2,"out"} }, i-18 + (i == 18 and .5 or 0)); p.front = true; p.jaw = 1.6; p.inside = i > 18; p.arm = 8
    if i == 18 then p.sm0, p.sm1, p.sm = -150, -40, .9 elseif i == 19 then p.sm0, p.sm1, p.sm = -90, 14, .9 elseif i == 20 then p.sm0, p.sm1, p.sm = -20, 24, .5 end
  elseif i < 28 then p = S.keys({ {0,CUT2}, {2,CUT2}, {5,STAND} }, i-22); p.front = i < 26; p.inside = i < 25
  elseif i < 31 then p = S.keys({ {0,HU}, {4,STAND} }, i-28); p.jaw = 1.5; p.arm = -6
  elseif i < 38 then p = S.keys({ {0,HU}, {3,D1,"out"}, {5.4,D2,"in"}, {6,D2} }, i-31); p.dead = i > 34; p.front = true; p.jaw = 1.5
  elseif i < 40 then p = copy(STAND); local s = 39-i; p.sx = p.sx + 2 + s*2; p.dx = p.dx + 3 + s*2; p.dt = 14; p.qx = p.qx + 2 + s*2; p.hx = p.hx + s -- a blow on the shield behind
  elseif i < 42 then p = copy(BR); local s = (i-40)*2-1; p.dx = p.dx + s; p.sy = p.sy + s*.6; p.jaw = 1.4; p.arm = 3
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.7; p.dy = p.dy + s*.9; p.gy = p.gy + s*.8; p.qy = p.qy + s*.6; p.sway = s; p.dt = p.dt + s*2
  elseif i < 52 then p = S.keys({ {0,STAND}, {3,TH1,"out"} }, i-48)
  elseif i < 54 then p = copy(TH2); p.front = true; p.jaw = 1.5; p.inside = true; p.sway = 6; p.arm = 9; if i == 53 then p.gx = p.gx - 2; p.hx = p.hx - 1 end; p.sm0, p.sm1, p.sm = -6, 6, .8
  elseif i < 57 then p = S.keys({ {0,STAND}, {2,BA1,"out"} }, i-54)
  elseif i < 59 then p = copy(BA2); p.arm = 10; if i == 58 then p.qx = p.qx + 3 end
  elseif i < 63 then p = S.keys({ {0,STAND}, {3,TW1,"out"} }, i-59); p.jaw = 1
  else p = copy(TW2); p.jaw = 1.5; p.front = true end
  figure(C, p)
end
local w, h = ELITE and 248 or 172, ELITE and 146 or 100
S.sheet(ROOT, "warrior" .. (ELITE and "_elite" or "") .. (BARE and "_bare" or ""), w, h, 64, 8, w//2, h - 8, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"block",38,39}, {"broken",40,41}, {"idle",42,47}, {"ready",48,51}, {"thrust",52,53}, {"turn",54,56}, {"bash",57,58}, {"throw",59,63} } })
print(app.params.kind, app.params.shield)
