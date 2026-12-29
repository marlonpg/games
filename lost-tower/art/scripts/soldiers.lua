-- The soldiers of the Broken Barracks: --script-param who=deserter|arbalest|halberdier|drummer|sapper kind=small|elite
-- One company, five men: the same faded coat, but each has his own back, hat and tool. Rows as in kitchen.lua.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local WHO, ELITE = app.params.who or "deserter", app.params.kind == "elite"
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local SIZE = { deserter = .82, arbalest = .84, halberdier = 1.02, drummer = .82, sapper = .8 }
local K = SIZE[WHO] * (ELITE and 1.46 or 1)
local PALE = S.ramp("#14110f", "#2a231f", "#49403a", "#6e6258", "#96887a", "#bdae9c", "#ddd0bd")
local COAT = S.ramp("#0c0d13", "#171a24", "#262b3a", "#3a4154", "#545d70", "#747e8f", "#9aa3b0")
local RED = S.ramp("#14070a", "#270c10", "#411518", "#5f2120", "#80342b", "#a24e3c", "#c07458")
local MAIL = S.ramp("#0b0c0f", "#17191e", "#272a31", "#3d4148", "#5a5f66", "#7e8388", "#a9aba8")
local PLATE = S.ramp("#0f1014", "#1e2027", "#32353d", "#4d5159", "#6f7378", "#989a98", "#c6c3b8")
local RUST = S.ramp("#150c09", "#2b1710", "#462717", "#663c22", "#875632", "#a87648")
local HIDE = S.ramp("#120c09", "#251911", "#3d2b1c", "#5a412b", "#79593c", "#997652", "#b9966e")
local WOOD = S.ramp("#120d0a", "#251a13", "#3c2b1e", "#58412d", "#775a3f", "#987855", "#b89a74")
local DIRT = S.ramp("#14100d", "#29211a", "#42362a", "#5f4e3c", "#7e6a52", "#9e886b")
local EMBER = S.ramp("#7a1f0c", "#c2491f", "#e8782a", "#f7a83c", "#fff0b0")
--                hip     shoulder  head       feet         main hand+weapon  other hand (along the shaft: ow)
local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,wa, o) local p = { hx=hx,hy=hy,sx=sx,sy=sy,dx=dx,dy=dy,dt=dt,ax=ax,ay=ay,bx=bx,by=by,gx=gx,gy=gy,wa=wa, jaw=0, sway=0, gb=1, kb=1, ow=0, free=0, kx=0, ky=0, wind=0 }; for a, v in pairs(o or {}) do p[a] = v end; return p end
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local FLATP = P(-13,-5, 10,-6, 20,-5,72, 0,-1, -31,-1, 29,-2,4, { jaw=2, free=1, kx=18, ky=-2 })
local SET
if WHO == "deserter" then local L = 21 -- the pike: long, held low in two hands
  SET = { stand = P(-2,-31, 1,-53, 6,-61,8, 8,0, -8,0, -4,-34,-14, { ow=L }),
    wind = P(-8,-28, -8,-49, -3,-58,4, 7,0, -16,0, -19,-36,-3, { ow=L, jaw=1, sway=2 }), hit = P(8,-25, 15,-45, 22,-53,12, 22,0, -14,0, 21,-35,1, { ow=L-2, jaw=3, sway=7 }),
    b1 = P(1,-27, 5,-48, 11,-57,6, 16,0, -13,0, 2,-37,-4, { ow=L, jaw=1, sway=3 }), b2 = P(10,-24, 18,-44, 25,-52,14, 24,0, -14,0, 27,-37,-2, { ow=L-3, jaw=3, sway=7 }),
    sp = P(5,-27, 15,-45, 22,-53,16, 14,0, -14,0, 10,-31,1, { ow=L, jaw=3, sway=9 }) }
elseif WHO == "arbalest" then
  SET = { stand = P(-2,-31, 1,-53, 6,-61,8, 7,0, -8,0, 9,-31,28, { ow=11 }),
    wind = P(-5,-30, -5,-52, -1,-61,0, 7,0, -13,0, -10,-46,-40, { ow=11, jaw=1, sway=2 }), hit = P(6,-27, 13,-47, 19,-55,14, 18,0, -14,0, 26,-42,-60, { ow=10, jaw=3, sway=6 }),
    aim = P(-3,-28, -1,-50, 6,-56,10, 12,0, -12,0, 8,-49,0, { ow=12 }), sp = P(-5,-28, -5,-50, 1,-57,2, 12,0, -13,0, 3,-52,-9, { ow=12, jaw=1, sway=-3 }),
    load = P(0,-17, 9,-36, 17,-43,30, 13,0, -9,0, 20,-14,84, { free=1, kx=20, ky=-24, wind=1 }) }
elseif WHO == "halberdier" then local L = 23
  SET = { stand = P(-2,-33, 1,-56, 6,-65,6, 8,0, -9,0, 14,-32,-76, { ow=-15 }),
    wind = P(-6,-31, -6,-54, -1,-63,0, 8,0, -15,0, -12,-58,-136, { ow=-17, jaw=1, sway=3 }), hit = P(7,-28, 15,-49, 22,-57,14, 21,0, -14,0, 32,-34,14, { ow=-19, jaw=3, sway=7 }),
    b1 = P(3,-25, 7,-46, 13,-55,12, 15,0, -14,0, -12,-26,166, { ow=-15, jaw=1, sway=2 }), b2 = P(5,-25, 13,-44, 20,-52,14, 20,0, -14,0, 32,-18,4, { ow=-19, jaw=3, sway=8 }),
    up = P(-4,-33, -2,-58, 1,-67,-14, 7,0, -13,0, 2,-82,-118, { ow=-15, jaw=2, sway=1 }), down = P(9,-24, 20,-41, 27,-46,28, 22,0, -15,0, 38,-22,30, { ow=-19, jaw=3, sway=8 }),
    aim = P(-5,-32, -4,-55, 1,-64,-6, 8,-10, -8,0, 6,-40,-80, { ow=-15, jaw=1 }), sp = P(1,-32, -5,-54, 1,-63,-8, 32,-22, -9,0, 5,-38,-88, { ow=-14, jaw=2, sway=4 }) }
elseif WHO == "drummer" then
  SET = { stand = P(-2,-30, 3,-50, 11,-56,20, 7,0, -8,0, 15,-34,-38, { free=1, kx=10, ky=-32 }),
    wind = P(-5,-29, -3,-50, 4,-57,4, 7,0, -13,0, -8,-62,-110, { free=1, kx=12, ky=-34, jaw=1, gb=-1 }), hit = P(5,-26, 13,-44, 21,-50,20, 18,0, -13,0, 33,-40,16, { free=1, kx=4, ky=-34, jaw=3, sway=5 }),
    b1 = P(1,-27, 8,-46, 16,-52,16, 13,0, -12,0, 6,-60,-80, { free=1, kx=14, ky=-34, jaw=1, gb=-1 }), b2 = P(6,-25, 15,-43, 23,-49,22, 19,0, -13,0, 35,-28,36, { free=1, kx=4, ky=-36, jaw=3, sway=6 }),
    up = P(-2,-30, 1,-52, 7,-60,0, 9,0, -9,0, 15,-66,-60, { free=1, kx=14, ky=-37, jaw=2, gb=-1 }), down = P(-1,-29, 4,-50, 13,-55,22, 9,0, -9,0, 17,-36,24, { free=1, kx=10, ky=-64, jaw=1, kb=-1 }) }
else -- sapper
  SET = { stand = P(-2,-30, 3,-50, 10,-57,14, 7,0, -8,0, 13,-28,62, { free=1, kx=-4, ky=-28 }),
    wind = P(-5,-30, -3,-51, 2,-60,-6, 7,0, -13,0, -7,-68,-128, { ow=-12, jaw=1, gb=-1, sway=2 }), hit = P(7,-23, 17,-39, 24,-44,26, 20,0, -14,0, 34,-20,34, { ow=-13, jaw=3, sway=7 }),
    aim = P(-5,-29, -6,-50, 0,-59,-8, 7,0, -13,0, 8,-28,72, { free=1, kx=-15, ky=-66, kb=-1, jaw=1, keg=1 }), sp = P(5,-27, 11,-47, 18,-54,14, 17,0, -13,0, -2,-30,110, { free=1, kx=36, ky=-54, jaw=3, sway=5 }),
    up = P(-3,-31, -2,-53, 1,-63,-22, 8,0, -10,0, 14,-34,40, { free=1, kx=13, ky=-44, jaw=5 }) }
end
local STAND, WIND, HIT = SET.stand, SET.wind, SET.hit
local B1, B2, UP, DOWN, AIM, SP = SET.b1 or WIND, SET.b2 or HIT, SET.up or WIND, SET.down or HIT, SET.aim or WIND, SET.sp or HIT
local HU = copy(STAND); for k, v in pairs({ hx=-7, hy=-28, sx=-9, sy=-49, dx=-8, dy=-57, dt=-28, jaw=3, sway=-4, gy=STAND.gy+4, gx=STAND.gx-4 }) do HU[k] = v end
local D1 = copy(STAND); for k, v in pairs({ hx=-4, hy=-17, sx=5, sy=-35, dx=13, dy=-40, dt=38, ax=8, bx=-14, gx=17, gy=-11, wa=20, jaw=3, free=1, kx=2, ky=-12 }) do D1[k] = v end

local function figure(D, p)
  local C = S.scaled(D, K)
  local heavy = WHO == "halberdier"
  local cloth = WHO == "sapper" and DIRT or COAT
  local legc = heavy and PLATE or (WHO == "sapper" and HIDE or COAT)
  local sw = p.sway
  local function leg(x, y, fx, fy, b)
    local kx, ky = S.joint(x, y, fx, fy-2.8, heavy and 16.4 or 15.6, heavy and 15.6 or 14.8, y > -9 and 1 or -1)
    C:limb(x, y, kx, ky, 4, 2.9, legc, { bias = b - .04 }); C:limb(kx, ky, fx, fy-2.8, 2.8, 2, heavy and PLATE or HIDE, { bias = b, tex = function(t, s) return heavy and (abs(s) < .2 and .14 or 0) or (sin(t*26) > .5 and -.16 or 0) end })
    if heavy or WHO == "arbalest" then C:ball(kx+.5, ky, 3, 3, heavy and PLATE or RUST, { bias = b + .1 }) end
    C:limb(fx-1.6, fy-1.7, fx+5.6, fy-1.3, 2.2, 1.4, heavy and PLATE or S.BOOT, { bias = b + .04 })
  end
  local function arm(x, y, qx, qy, b, bend)
    local ex, ey = S.joint(x, y, qx, qy, 13.8, 13.6, bend)
    C:limb(x, y, ex, ey, 3.3, 2.5, heavy and MAIL or cloth, { bias = b - .02 }); C:limb(ex, ey, qx, qy, 2.4, 1.8, heavy and PLATE or (WHO == "sapper" and PALE or cloth), { bias = b + .02 })
    if heavy then C:ball(ex, ey, 2.7, 2.7, PLATE, { bias = b + .1 }) end
    C:ball(qx, qy, 2.3, 2.1, heavy and PLATE or PALE, { bias = b + .1 })
  end
  local a = rad(p.wa); local ca, sa = cos(a), sin(a)
  local function W(f, s) return p.gx + ca*f - sa*(s or 0), p.gy + sa*f + ca*(s or 0) end
  local function shaft(f0, f1, r) local x0, y0 = W(f0); local x1, y1 = W(f1); C:limb(x0, y0, x1, y1, r, r, WOOD, { bias = .06, tex = function(t) return .1*sin(t*50) end }) end
  local function weapon()
    if WHO == "deserter" then shaft(-26, 62, 1.25); C:blade(p.gx, p.gy, a, 61, 77, function(f) local k = (f-61)/16; local w = k < .25 and 1 + k*8 or 3*(1-(k-.25)/.75); return -w, w end, function(f, k) return k < .5 and -.6 or .6, abs(k-.5) < .16 and .16 or .04 end, S.STEEL, { bias = .1 })
      for i = 0, 1 do local x, y = W(58 - i*2, 0); C:loft({ {x, y, 1.6}, {x - 2 - sw*.5, y+6, 2.4}, {x - 3 - sw, y+13, 1.4} }, RED, { fold = { 2, .5, i }, tear = .4, seed = i }) end
    elseif WHO == "halberdier" then shaft(-38, 42, 1.5)
      C:blade(p.gx, p.gy, a, 28, 45, function(f) local k = (f-28)/17; local w = 5 + 8*sin(k*pi)^.7 + (k < .2 and -2 or 0); return 1.4, w end, function(f, k, s) local e = S.fbm(f*.4, s*.5, 4, 2); return k*.9-.4, (k > .84 and .32 or -.04) + (e > .62 and -.2 or 0) end, S.IRON, { bias = .12 })
      C:blade(p.gx, p.gy, a, 33, 39, function(f) local w = 7.4 - abs(f-36)*1.6; return -w, -1 end, function() return -.5, .1 end, S.IRON, { bias = .1 })
      C:blade(p.gx, p.gy, a, 42, 60, function(f) local w = 2.2*(1-(f-42)/18); return -w, w end, function(f, k) return k < .5 and -.6 or .6, .06 end, S.STEEL, { bias = .1 })
    elseif WHO == "drummer" then local x1, y1 = W(16); C:limb(p.gx, p.gy, x1, y1, 1.1, 1, WOOD, { bias = .14 }); C:ball(x1, y1, 1.9, 1.7, S.BONE, { bias = .04 })
      if ELITE then x1, y1 = W(19); C:ball(x1, y1, 3.4, 3.2, S.BONE, { bias = .02 }) end
    elseif WHO == "sapper" then shaft(-12, 24, 1.4); C:blade(p.gx, p.gy, a, 22, 25, function(f) return -13, 13 end, function(f, k, s) return (f-23.5)*.4, abs(s) > 10 and .22 or 0 end, S.IRON, { bias = .1 })
      for _, q in ipairs({ -1, 1 }) do local x0, y0 = W(23, q*12); local x1, y1 = W(19, q*19); C:limb(x0, y0, x1, y1, 1.8, .5, S.STEEL, { bias = .1 }) end
    elseif WHO == "arbalest" and p.wind == 0 then -- the crossbow
      local x0, y0 = W(-9, 1); local x1, y1 = W(21, 0); C:limb(x0, y0, x1, y1, 2.4, 1.6, WOOD, { bias = .06 }); x0, y0 = W(-10, 3); x1, y1 = W(-3, 1); C:limb(x0, y0, x1, y1, 2.4, 2, WOOD, { bias = -.02 })
      for _, q in ipairs({ -1, 1 }) do local ax, ay = W(18, 0); local bx, by = W(15.5, q*6.6); local cx, cy = W(11, q*11); C:limb(ax, ay, bx, by, 1.6, 1.3, S.STEEL, { bias = .04 }); C:limb(bx, by, cx, cy, 1.3, .8, S.STEEL, { bias = .04 }); local ex, ey = W(p.shot and 14 or 3, 0); C:limb(cx, cy, ex, ey, .45, .45, S.LINEN, {}) end
      if not p.shot then x0, y0 = W(3, -1); x1, y1 = W(25, -1); C:limb(x0, y0, x1, y1, .7, .7, S.STEEL, { bias = .2 }) end
    end
  end
  local ox, oy = W(p.ow); if p.free == 1 then ox, oy = p.kx, p.ky end
  -- what he carries on his back
  local bx, by = p.sx*.62 + p.hx*.38, p.sy*.62 + p.hy*.38
  local tilt = (p.sx - p.hx) * .5
  if WHO == "arbalest" and not p.dead then
    C:blade(bx - 11, by + 4, pi/2 + rad(tilt*1.6), -27, 25, function(f) local w = f < -20 and 8 + (f+27)*.7 or (f > 20 and 13 - (f-20)*.5 or 13); return -w*.62, w*.52 end, function(f, k, s) local e = (k-.42)*2; return -.3 + e*.7, (abs(e) > .86 and .2 or 0) + (abs(s+1) < 1.2 and .2 or 0) + (S.fbm(s/3, f/9, 3, 2)-.5)*.4 + ((abs(f+26) < 1 or abs(f-24) < 1) and .24 or 0) end, ELITE and RED or COAT, { bias = -.02 })
    for _, f in ipairs({ -14, 2, 13 }) do C:limb(bx-19, by+4+f, bx-6, by+4+f, .9, .9, S.IRON, { bias = .1 }) end
  end
  if WHO == "sapper" and not p.nokeg then
    local x, y = bx - 11, by + 2; C:loft({ {x-1, y-10, 6}, {x-.6, y, 8}, {x, y+10, 6.4} }, WOOD, { bias = -.02, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.3 or (abs(sin(u*8)) < .2 and -.14 or 0) end })
    C:limb(x-1, y-11, x-3, y-17, .7, .6, S.LINEN); if p.lit then C:dot(x-3, y-18, EMBER, { flat = true, glow = 1 }); C:ball(x-3, y-18, 1.6, 1.6, EMBER, { flat = true, glow = .8 }) end
  end
  arm(p.sx-2, p.sy+1.6, ox, oy, -.18, p.kb)
  if WHO == "drummer" then local x1, y1 = ox + 13*cos(rad(p.ka or -34)), oy + 13*sin(rad(p.ka or -34)); C:limb(ox, oy, x1, y1, 1, .9, WOOD, { bias = .06 }); C:ball(x1, y1, 1.7, 1.6, S.BONE, { bias = -.04 }) end
  if p.keg then local x, y = ox + 2, oy - 9; C:loft({ {x-9, y, 6}, {x, y, 7.6}, {x+9, y, 6} }, WOOD, { tex = function(u, v) return (abs(v-.2) < .06 or abs(v-.8) < .06) and -.3 or 0 end }); C:limb(x+9, y-3, x+13, y-7, .7, .6, S.LINEN); C:ball(x+13.6, y-8, 1.7, 1.7, EMBER, { flat = true, glow = 1 }) end
  leg(p.hx-1.8, p.hy, p.bx, p.by, -.2)
  if not p.dead or WHO ~= "sapper" then -- a cape or a blanket roll
    if heavy or WHO == "deserter" then C:loft({ {p.sx-3, p.sy, 3.6}, {p.sx-7-sw*.3, p.sy*.62+p.hy*.38, 5.4}, {p.sx-8-sw, p.sy+31, 6.2} }, heavy and RED or COAT, { fold = { 2.8, .6, p.sx*.3 }, tear = .4, seed = 6, bias = -.14, curve = .6 }) end
  end
  leg(p.hx+1.6, p.hy, p.ax, p.ay, 0)
  -- body: a quilted coat, and over it what is left of the colours
  local mx, my = p.sx*.42 + p.hx*.58, p.sy*.42 + p.hy*.58
  C:loft({ {p.sx, p.sy-2, 5}, {p.sx*.72+p.hx*.28+.4, p.sy*.72+p.hy*.28, heavy and 8 or 7}, {mx, my, heavy and 6.2 or 5.4}, {p.hx, p.hy+1, 5.6} }, heavy and PLATE or cloth, { tex = function(u, v) if heavy then return (abs(v-.3) < .03 or abs(v-.55) < .03) and -.24 or (S.fbm(u*3, v*7, 3, 2) > .62 and -.2 or 0) end; return abs(sin(u*6 + 1)) < .18 and -.16 or (S.fbm(u*3, v*7, 5, 2)-.5)*.26 end })
  C:loft({ {p.hx+.4, p.hy-3, 5.4}, {p.hx+.6-sw*.3, p.hy*.66, 6.6}, {p.hx-sw*.7, p.hy*.36, 6.8} }, WHO == "sapper" and HIDE or COAT, { fold = { 3, .5, sw*.3 }, tear = .3, seed = 2, bias = -.03 })
  if WHO ~= "sapper" then C:loft({ {p.sx+2.4, p.sy+5, 3}, {mx+2.2, my, 3.4}, {p.hx+2.6-sw*.5, p.hy*.5, 4} }, RED, { fold = { 1.8, .4, 1 }, tear = .4, seed = 4, bias = .02 }) end
  C:limb(p.hx-5, p.hy-2, p.hx+5.8, p.hy-1.6, 1.4, 1.4, HIDE, { bias = .08 }); C:ball(p.hx+4.6, p.hy-1.8, 1.5, 1.6, S.GOLD, { bias = -.1 })
  if WHO == "arbalest" then C:loft({ {p.hx-4, p.hy-2, 2.6}, {p.hx-7, p.hy+9, 3} }, HIDE, { bias = -.02 }); for i = 0, 2 do C:limb(p.hx-5+i*1.6, p.hy-3, p.hx-4+i*1.8, p.hy-8, .6, .6, S.LINEN, { bias = .1 }) end end
  if WHO == "drummer" and not p.dead then -- the drum hangs before his belly
    local x, y = p.hx + 11, p.hy - 1 + (p.hit and 1 or 0)
    C:limb(p.sx-1, p.sy, x-7, y-6, 1.2, 1.1, HIDE, { bias = .1 })
    C:loft({ {x-.6, y-7, 9}, {x, y, 9.4}, {x+.6, y+9, 9} }, RED, { curve = .95, tex = function(u, v) return (v < .14 or v > .86) and .26 or (abs((u*3 + v*3) % 2 - 1) < .16 and .3 or 0) end })
    C:ball(x-.6, y-7.4, 8.8, 2.2, S.LINEN, { bias = p.hit and .16 or .04 })
  end
  -- head
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local nx, ny = H(-1.6, 4.4); C:limb(p.sx+.4, p.sy-1, nx, ny, 2.6, 2.3, heavy and MAIL or PALE, { bias = -.1 })
  local x, y = H(1.8, 4 + p.jaw*.6); C:ball(x, y, 3.6, 2.2, PALE, { rot = r, bias = -.06 }); x, y = H(3, 2.8 + p.jaw*.3); C:ball(x, y, 2, .4 + p.jaw*.42, S.DARK, { rot = r })
  x, y = H(.2, -.4); C:ball(x, y, 5.2, 5.6, PALE, { rot = r, bias = .14, tex = function(u, v) return (S.fbm(u*3+5, v*3, 6, 2)-.5)*.3 - (v > .1 and u > .1 and u < .6 and .14 or 0) end })
  x, y = H(5, 1); C:ball(x, y, 1.3, 1.6, PALE, { bias = .1 })
  x, y = H(3, -.8); C:ball(x, y, 1.25, 1.1, S.DARK); if not p.dead then C:dot(x, y, S.STEEL, { flat = true, glow = .8 }) end
  local function hat(list, ramp, o) local t = {}; for i, q in ipairs(list) do local a, b = H(q[1], q[2]); t[i] = { a, b, q[3] } end; C:loft(t, ramp, o) end
  if WHO == "deserter" or WHO == "arbalest" then -- a kettle hat, dented
    hat({ {-.6,-9.6,2}, {-.4,-7.4,5}, {0,-3.6,5.8} }, PLATE, { curve = .95, tex = function(u, v) return S.fbm(u*3, v*4, 9, 2) > .6 and -.22 or 0 end }); local a, b = H(-8.6, -2.6); local c, d = H(9, -3.4); C:limb(a, b, c, d, 1.2, 1.2, PLATE, { bias = .16 })
    if WHO == "arbalest" then x, y = H(-4, 2); C:ball(x, y, 2.4, 4.4, MAIL, { rot = r }) end
    if ELITE then for i = 0, 2 do a, b = H(-1 - i*2, -9); c, d = H(-7 - i*4, -17 + i*3 + sw*.2); C:limb(a, b, c, d, 1.5, .5, RED, { bias = .1 }) end end
  elseif heavy then -- an open sallet over mail
    hat({ {0,8,6}, {-.8,3,5.6}, {-2.4,-2,4} }, MAIL, { tex = function(u, v) return (floor(u*7)+floor(v*9)) % 2 == 0 and .08 or -.1 end, bias = -.02 }); x, y = H(3, 0); C:ball(x, y, 3.4, 4, PALE, { rot = r, bias = -.04 }); x, y = H(3.6, 3 + p.jaw*.4); C:ball(x, y, 1.8, .7 + p.jaw*.4, S.DARK); x, y = H(4, -.8); C:ball(x, y, 1.6, 1.3, S.DARK); if not p.dead then C:dot(x, y, S.STEEL, { flat = true, glow = .8 }) end
    hat({ {-.4,-8.4,2.4}, {-.6,-5.4,5.6}, {-.4,-2.2,6.4} }, PLATE, { curve = .95 }); local a, b = H(-5, -2.4); local c, d = H(-11, 2.6); C:limb(a, b, c, d, 2.4, .7, PLATE, { bias = .06 }); a, b = H(1, -2.6); c, d = H(7.4, -2.8); C:limb(a, b, c, d, 1.4, 1, PLATE, { bias = .16 })
    if ELITE then for i = -1, 1, 2 do a, b = H(i*3, -6); c, d = H(i*9, -11); local e, f = H(i*8, -18); C:limb(a, b, c, d, 1.7, 1.3, S.BONE); C:limb(c, d, e, f, 1.3, .3, S.BONE) end end
  elseif WHO == "drummer" then -- long white hair under a flat cap, a white beard
    for i = 0, 5 do local a, b = H(-3 - i*.5, -3 + i*1.2); C:limb(a, b, a - 3 - i*.4 - sw*.3, b + 8 + i, 1.3, .4, S.LINEN, { bias = -.06 + i*.02 }) end
    for i = 0, 4 do local a, b = H(1 + i*.9, 4 + p.jaw*.6); C:limb(a, b, a - 1 + i*.3 - sw*.2, b + 9 - i, 1.3, .4, S.LINEN, { bias = .02 }) end
    hat({ {-3,-9,3}, {-1,-7,7}, {.4,-4.6,6} }, RED, { curve = .9, tex = function(u) return abs(sin(u*5)) < .2 and -.14 or 0 end }); local a, b = H(-2, -9); C:limb(a, b, a-8-sw*.3, b-5, .9, 1.6, S.LINEN, { bias = .06 })
    if ELITE then a, b = H(2, -9); C:limb(a, b, a+3, b-10, .9, 1.8, S.LINEN, { bias = .06 }) end
  else -- a leather hood with a candle on it, black teeth
    hat({ {1,9,6}, {-1.6,4,6}, {-1.6,-3,5.6}, {-3,-8.4,2.6} }, HIDE, { fold = { 2, .3, 2 }, bias = -.04, tex = function(u, v) return u > .55 and v < .7 and -.2 or 0 end }); x, y = H(3.4, 0); C:ball(x, y, 3.2, 4.4, PALE, { rot = r, bias = -.06, tex = function(u, v) return S.fbm(u*3, v*3, 2, 2) > .55 and -.26 or 0 end })
    x, y = H(3.8, 3.2 + p.jaw*.3); C:ball(x, y, 2, .8 + p.jaw*.4, S.DARK); for i = 0, 1 do x, y = H(3 + i*1.6, 2.6); C:dot(x, y, S.BONE, { flat = true, glow = .6 }) end
    x, y = H(4.4, -1); C:ball(x, y, 1.7, 1.6, S.DARK); if not p.dead then C:dot(x, y, EMBER, { flat = true, glow = .9 }) end
    if not p.dead then local a, b = H(1, -7); local c, d = H(2, -12); C:limb(a, b, c, d, 1.5, 1.4, S.LINEN, { bias = .04 }); C:ball(c + .4, d - 2.4, 1.3, 2.1, EMBER, { flat = true, glow = .95 }) end
  end
  if p.sm0 then S.smear(D, p.sx*K, p.sy*K, (WHO == "halberdier" and 84 or 54)*K, p.sm0, p.sm1, p.sm) end
  if p.wind > 0 then -- the bow stands on its nose, he turns the winch
    local x, y = 24, 0; C:limb(x, y-4, x-3, y-34, 1.8, 2.4, WOOD, { bias = .06 }); for _, q in ipairs({ -1, 1 }) do C:limb(x, y-7, x+q*7, y-9, 1.6, 1.2, S.STEEL); C:limb(x+q*7, y-9, x+q*11, y-14, 1.2, .8, S.STEEL); C:limb(x+q*11, y-14, x-2, y-22, .45, .45, S.LINEN) end
    local q = (p.turn or 0); C:limb(x-3, y-30, x-3+cos(q)*7, y-30+sin(q)*7, 1.2, 1, S.IRON, { bias = .1 }); arm(p.sx+1.6, p.sy+2, x-3+cos(q)*7, y-30+sin(q)*7, .04, p.gb)
  else weapon(); arm(p.sx+1.6, p.sy+2, p.gx, p.gy, .04, p.gb) end
  if heavy then C:ball(p.sx+.6, p.sy+1.4, 5.4, 4.6, PLATE, { bias = .1, tex = function(u, v) return (v > .25 and v < .42) and -.2 or 0 end }) elseif WHO ~= "sapper" then C:ball(p.sx+.6, p.sy+1.6, 4.2, 3.6, ELITE and PLATE or cloth, { bias = .06 }) end
end
local function smear(p, a, b, k) p.sm0, p.sm1, p.sm = a, b, k; return p end
local thrusts = WHO == "deserter"
local function draw(C, i)
  C.clip = C.oy
  local p
  local function walk(k, base, reach, lift)
    local function foot(o) local q = (k+o)%1; if q < .5 then return reach - 2*reach*q/.5 - 1, 0 end; local v = (q-.5)/.5; return -reach + 2*reach*S.ease(v) - 1, -lift*sin(pi*v) end
    local q = copy(base); q.ax, q.ay = foot(0); q.bx, q.by = foot(.5); local b = sin(k*4*pi); q.hy = q.hy + 1.4 + b*1.1; q.sy = q.sy + 1.3 + b; q.dy = q.dy + 1.3 + b*.9; q.gy = q.gy + 1 + b*.8; q.ky = q.ky + b*.8; q.sway = 3 + sin(k*2*pi)*3; return q
  end
  if i < 10 then p = walk(i/10, STAND, WHO == "halberdier" and 12 or 13, 5); if WHO == "sapper" or WHO == "drummer" then p.sx = p.sx + 2; p.dx = p.dx + 2 end
  elseif i < 18 then p = S.keys({ {0,STAND}, {6,WIND,"out"}, {7,WIND} }, i-10); p.gb = i > 12 and WIND.gb or 1
  elseif i < 22 then p = S.keys({ {0,WIND}, {1,HIT}, {3,HIT} }, i-18 + (i == 18 and .6 or .1)); p.gb = 1
    if not thrusts then if i == 18 then p.gx, p.gy, p.wa = 12, -72, -70; p.gb = -1; smear(p, -150, -60, .8) elseif i == 19 then smear(p, -110, 16, .8) elseif i == 20 then smear(p, -30, 18, .45) end end
  elseif i < 28 then p = S.keys({ {0,HIT}, {1.4,HIT}, {5,STAND} }, i-22)
  elseif i < 31 then p = copy(HU); local s = i - 29; p.sy = p.sy + s; p.dy = p.dy + s*1.4; p.dt = p.dt + s*5
  elseif i < 38 then p = S.keys({ {0,HU}, {2.6,D1,"out"}, {5.2,FLATP,"in"}, {6,FLATP} }, i-31); p.dead = i > 34; p.free = i > 31 and 1 or p.free
  elseif i < 42 then
    if thrusts then p = walk((i-38)/4, SP, 17, 8); p.sway = 9
    else p = S.keys({ {0,AIM}, {1,SP}, {3,SP} }, i-38 + (i == 38 and .5 or 0)); p.shot = true; if WHO == "arbalest" and i > 39 then p = S.keys({ {0,SP}, {2,STAND} }, i-39); p.shot = true end end
    p.nokeg = false
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.8; p.dy = p.dy + s*1.2; p.gy = p.gy + s*.8; p.ky = p.ky + s*.8; p.sway = s
  elseif i < 56 then
    if WHO == "arbalest" then p = copy(SET.load); p.turn = (i-48)/8*2*pi; p.dy = p.dy + sin(p.turn); p.kx = 22
    elseif WHO == "drummer" then local k = i-48; p = k < 4 and S.keys({ {0,DOWN}, {2.4,UP,"out"}, {3,UP} }, k) or S.keys({ {0,UP}, {1,DOWN,"in"}, {3,DOWN} }, k-4+.4); p.hit = k == 5 or k == 0; p.ka = k > 3 and -70 or -20; p.gb = k > 1 and k < 5 and -1 or 1
    elseif WHO == "sapper" then p = copy(UP); local s = sin((i-48)/2*pi); p.dy = p.dy + s*1.4; p.sy = p.sy + s; p.dt = -20 + s*6; p.lit = true
    else p = S.keys({ {0,STAND}, {5,UP,"out"}, {7,UP} }, i-48); p.gb = i > 49 and -1 or 1; p.kb = i > 49 and -1 or 1 end
  elseif i < 60 then
    if WHO == "sapper" then p = walk((i-56)/4, STAND, 17, 8); p.lit = true; p.sx = p.sx + 6; p.dx = p.dx + 8; p.jaw = 4; p.gx, p.gy, p.kx, p.ky = 22, -46, 18, -40
    else p = copy(DOWN); if i == 56 and WHO == "halberdier" then p.gx, p.gy, p.wa = 34, -56, -30; smear(p, -120, -14, .85) elseif i == 57 and WHO == "halberdier" then smear(p, -60, 28, .7) end end
  elseif i < 64 then p = S.keys({ {0,STAND}, {3,AIM,"out"} }, i-60 + .4); p.keg = i > 60 and AIM.keg or nil
    if WHO == "sapper" then p.kb = i > 61 and -1 or 1 end
  elseif i < 66 then p = S.keys({ {0,HIT}, {1,B1} }, i-64 + .4); p.gb = i == 65 and B1.gb or 1
  elseif i < 68 then p = copy(B2); if not thrusts then if i == 66 then p.gx = p.gx - 12; smear(p, WHO == "halberdier" and 120 or -90, 30, .8) else smear(p, 60, 10, .6) end end
  elseif i < 70 then p = copy(DOWN); p.sy = p.sy + (i-68)*1.2; p.dy = p.dy + (i-68)*1.6; p.sway = 4
  else p = S.keys({ {0,DOWN}, {2.4,STAND} }, i-69) end
  figure(C, p)
end
local wide = WHO == "deserter" and 220 or (WHO == "halberdier" and 224 or 168)
local w, h = math.ceil(wide*K/4)*4, math.ceil((WHO == "halberdier" and 150 or 112)*K/4)*4
local ox, oy = floor((WHO == "halberdier" and 100 or 70)*K), h - 6
S.sheet(ROOT, WHO .. (ELITE and "_elite" or ""), w, h, 72, 8, ox, oy, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"special",38,41}, {"idle",42,47}, {"raise",48,55}, {"chop",56,59}, {"ready",60,63}, {"back windup",64,65}, {"back",66,67}, {"stuck",68,71} } })
print(WHO, w, h, ox, oy)
