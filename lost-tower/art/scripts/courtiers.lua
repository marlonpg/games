-- The guests of the Hall of Mirrors: --script-param who=porcelain|silver|chamberlain|shardling kind=small|elite
-- A dancer of porcelain, a knight polished like a mirror, an old man with candles, and splinters that walk. Rows as in soldiers.lua.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local WHO, ELITE = app.params.who or "porcelain", app.params.kind == "elite"
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local SIZE = { porcelain = .86, silver = .92, chamberlain = .9, shardling = 1 }
local K = SIZE[WHO] * (ELITE and (WHO == "shardling" and 1.8 or 1.48) or 1)
local CHINA = S.ramp("#2a2a35", "#4b4b59", "#73727f", "#9b99a2", "#c2bfc2", "#e2dedb", "#f8f4ec")
local PLUM = S.ramp("#100a12", "#1f1322", "#331d33", "#4b2a45", "#673c58", "#87556c", "#ab7a85")
local GAUZE = S.ramp("#1a161f", "#2f2935", "#4a414e", "#6a5f69", "#8d8087", "#b0a3a3", "#d0c5be")
local MIRROR = S.ramp("#0c1018", "#1b2431", "#35445a", "#5a6f88", "#8ea4b8", "#c6d5de", "#ffffff")
local GLASS = S.ramp("#111a24", "#213343", "#3a566a", "#5f8296", "#92b3c0", "#c8dfe2", "#ffffff")
local BLACK = S.ramp("#08080c", "#111118", "#1d1d27", "#2c2b38", "#403e4c", "#5a5763", "#7a7680")
local WINE = S.ramp("#14060b", "#280c14", "#421420", "#5f202b", "#803137", "#a14b48", "#c0705f")
local PALE = S.ramp("#1a1615", "#352d2a", "#5a4d46", "#84746a", "#ae9c8e", "#d2c2b0", "#eee2d0")
local WIG = S.ramp("#2b282b", "#4b464a", "#726c6e", "#9b9492", "#c2bab4", "#e2dbd2", "#f8f3ea")
local EMBER = S.ramp("#7a1f0c", "#c2491f", "#e8782a", "#f7a83c", "#fff0b0")
local BLUE = S.ramp("#3f7fa6", "#79bfe0", "#d6f4ff")

---------------------------------------------------------------- the ones with two legs
local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,wa, o) local p = { hx=hx,hy=hy,sx=sx,sy=sy,dx=dx,dy=dy,dt=dt,ax=ax,ay=ay,bx=bx,by=by,gx=gx,gy=gy,wa=wa, jaw=0, sway=0, gb=1, kb=1, kx=0, ky=0, ka=0 }; for a, v in pairs(o or {}) do p[a] = v end; return p end
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local FLATP = P(-13,-5, 10,-6, 20,-5,72, 0,-1, -31,-1, 29,-2,4, { kx=18, ky=-2, ka=0 })
local SET
if WHO == "porcelain" then -- on the tips of her feet, the other hand high like a dancer
  SET = { stand = P(-1,-33, 0,-54, 2,-64,-4, 5,0, -6,0, 17,-43,-12, { kx=-17, ky=-62, kb=-1 }),
    wind = P(-6,-31, -8,-52, -5,-62,-8, 9,0, -14,0, -6,-50,-4, { kx=12, ky=-66, kb=-1, sway=3 }), hit = P(9,-27, 15,-47, 21,-55,8, 27,0, -15,0, 40,-49,0, { kx=-14, ky=-52, kb=-1, sway=8 }),
    b1 = P(1,-30, 3,-51, 8,-60,0, 14,0, -13,0, 12,-47,-10, { kx=-16, ky=-60, kb=-1, sway=3 }), b2 = P(10,-26, 17,-45, 24,-53,10, 28,0, -14,0, 42,-41,6, { kx=-13, ky=-54, kb=-1, sway=8 }),
    up = P(-4,-35, -4,-57, -1,-67,-12, 4,0, -8,-6, 2,-72,24, { kx=16, ky=-60, gb=-1, sway=2 }), down = P(11,-25, 19,-43, 26,-50,14, 29,0, -16,0, 44,-34,10, { kx=-12, ky=-56, kb=-1, sway=9 }),
    aim = P(-9,-24, -9,-44, -4,-53,-4, 8,0, -20,0, -13,-40,0, { kx=16, ky=-50, sway=4 }), sp = P(8,-23, 18,-38, 27,-44,20, 30,0, -26,0, 43,-37,0, { kx=-16, ky=-42, kb=-1, sway=12 }) }
elseif WHO == "silver" then -- the shield before him, the sword on his shoulder
  SET = { stand = P(-2,-33, 0,-55, 4,-65,4, 8,0, -9,0, -9,-44,-128, { kx=14, ky=-38, gb=-1 }),
    wind = P(-6,-31, -7,-53, -3,-63,0, 8,0, -15,0, -19,-54,-150, { kx=12, ky=-42, gb=-1, sway=3 }), hit = P(7,-27, 14,-48, 21,-57,12, 21,0, -14,0, 34,-34,22, { kx=6, ky=-37, sway=7 }),
    b1 = P(4,-28, 8,-49, 14,-58,10, 17,0, -14,0, -1,-32,160, { kx=16, ky=-46, sway=3 }), b2 = P(6,-28, 13,-49, 19,-58,8, 21,0, -14,0, 35,-54,-28, { kx=3, ky=-36, gb=-1, sway=7 }),
    up = P(-4,-34, -3,-57, 0,-67,-12, 7,0, -13,0, -6,-80,-118, { kx=12, ky=-38, gb=-1, sway=1 }), down = P(9,-23, 19,-41, 26,-47,26, 22,0, -15,0, 36,-18,36, { kx=2, ky=-30, sway=9 }),
    aim = P(-7,-29, -4,-50, 1,-59,6, 8,0, -14,0, -17,-40,-150, { kx=6, ky=-44, gb=-1 }), sp = P(10,-27, 17,-48, 21,-58,8, 23,0, -14,0, -4,-38,-170, { kx=36, ky=-44, gb=-1, sway=7 }) }
else -- chamberlain: he leans on the tall candlestick
  SET = { stand = P(-3,-32, 1,-54, 8,-62,16, 6,0, -8,0, 16,-36,-88, { kx=-8, ky=-31, ka=0 }),
    wind = P(-6,-31, -6,-53, -1,-62,4, 7,0, -14,0, -8,-58,-128, { kx=10, ky=-46, gb=-1, sway=3 }), hit = P(6,-27, 13,-46, 20,-54,16, 19,0, -13,0, 32,-36,14, { kx=-6, ky=-40, sway=7 }),
    b1 = P(2,-28, 6,-48, 13,-56,14, 14,0, -13,0, 0,-30,160, { kx=14, ky=-44, sway=3 }), b2 = P(6,-27, 13,-46, 20,-54,14, 19,0, -13,0, 33,-48,-20, { kx=-6, ky=-40, sway=7 }),
    up = P(-3,-33, -2,-56, 3,-66,-10, 7,0, -10,0, 9,-52,-84, { kx=19, ky=-66, kb=-1, sway=2 }), down = P(1,-31, 6,-52, 14,-59,18, 12,0, -11,0, 24,-46,-58, { kx=30, ky=-52, kb=-1, sway=6 }),
    aim = P(-3,-31, -1,-52, 6,-58,28, 6,0, -9,0, 14,-34,-88, { kx=10, ky=-44 }), sp = P(1,-31, 7,-51, 15,-58,20, 12,0, -11,0, 14,-38,-86, { kx=34, ky=-54, kb=-1, sway=4 }) }
end
local STAND, WIND, HIT, B1, B2, UP, DOWN, AIM, SP = SET.stand, SET.wind, SET.hit, SET.b1, SET.b2, SET.up, SET.down, SET.aim, SET.sp
local HU = copy(STAND); for k, v in pairs({ hx=-7, hy=-28, sx=-9, sy=-49, dx=-8, dy=-58, dt=-26, sway=-4, gy=STAND.gy+4, gx=STAND.gx-4 }) do HU[k] = v end
local D1 = copy(STAND); for k, v in pairs({ hx=-4, hy=-17, sx=5, sy=-35, dx=13, dy=-41, dt=38, ax=8, bx=-14, gx=17, gy=-11, wa=20, kx=2, ky=-12, ka=0 }) do D1[k] = v end

local function flame(C, x, y, t, big)
  local r = (big or 1)
  C:ball(x, y - 2.4*r, 1.5*r, 2.6*r, EMBER, { flat = true, glow = .72, lit = true }); C:ball(x + t*.5, y - 3*r, .8*r, 1.7*r, EMBER, { flat = true, glow = 1, lit = true })
end

local function figure(D, p, i)
  local C = S.scaled(D, K)
  local sw = p.sway
  local silver, doll = WHO == "silver", WHO == "porcelain"
  local limbc = silver and MIRROR or (doll and CHINA or BLACK)
  local a = rad(p.wa); local ca, sa = cos(a), sin(a)
  local function W(f, s) return p.gx + ca*f - sa*(s or 0), p.gy + sa*f + ca*(s or 0) end
  local mx, my = p.sx*.42 + p.hx*.58, p.sy*.42 + p.hy*.58
  local r = rad(p.dt); local function H(x, y) return p.dx + x*cos(r) - y*sin(r), p.dy + x*sin(r) + y*cos(r) end
  local function leg(x, y, fx, fy, b)
    local kx, ky = S.joint(x, y, fx, fy-2.8, silver and 16.2 or 16.4, silver and 15.8 or 15.8, y > -9 and 1 or -1)
    if doll then
      C:limb(x, y, kx, ky, 3.1, 2.1, CHINA, { bias = b - .08 }); C:limb(kx, ky, fx, fy-3, 2.2, 1.3, CHINA, { bias = b - .02 }); C:ball(kx, ky, 2.1, 2.1, S.GOLD, { bias = b - .14 }); C:limb(fx-.5, fy-3, fx+3.4, fy-.6, 1.6, .9, PLUM, { bias = b + .1 })
    else
      C:limb(x, y, kx, ky, silver and 4.2 or 3, silver and 3 or 2.2, limbc, { bias = b - .06 }); C:limb(kx, ky, fx, fy-2.8, silver and 3 or 2, silver and 2.2 or 1.5, silver and MIRROR or WIG, { bias = b - (silver and 0 or .16), tex = function(t, s) return silver and (abs(s) < .18 and .16 or 0) or 0 end })
      if silver then C:ball(kx+.6, ky, 3.2, 3.2, MIRROR, { bias = b + .08 }) end
      C:limb(fx-1.6, fy-1.6, fx+(silver and 6.6 or 5.2), fy-1.1, 2.1, silver and .9 or 1.2, silver and MIRROR or BLACK, { bias = b + .04 }); if not silver then C:dot(fx+3, fy-3, S.GOLD, { flat = true, glow = .7 }) end
    end
  end
  local function arm(x, y, qx, qy, b, bend)
    local ex, ey = S.joint(x, y, qx, qy, 13.8, 13.6, bend)
    if doll then C:limb(x, y, ex, ey, 2.3, 1.7, CHINA, { bias = b - .02 }); C:limb(ex, ey, qx, qy, 1.8, 1.3, CHINA, { bias = b + .02 }); C:ball(ex, ey, 1.8, 1.8, S.GOLD, { bias = b - .1 }); C:ball(qx, qy, 1.7, 1.6, CHINA, { bias = b + .06 })
    elseif silver then C:limb(x, y, ex, ey, 3.5, 2.7, MIRROR, { bias = b - .04 }); C:limb(ex, ey, qx, qy, 2.8, 2.1, MIRROR, { bias = b + .02, tex = function(t, s) return abs(s) < .2 and .14 or 0 end }); C:ball(ex, ey, 2.8, 2.8, MIRROR, { bias = b + .08 }); C:ball(qx, qy, 2.5, 2.3, MIRROR, { bias = b + .06 })
    else C:limb(x, y, ex, ey, 3, 2.4, BLACK, { bias = b + .06 }); C:limb(ex, ey, qx, qy, 2.5, 2.7, BLACK, { bias = b + .1 }); C:limb(qx - (qx-ex)*.12, qy - (qy-ey)*.12, qx, qy, 3, 2.4, WIG, { bias = b }); C:ball(qx, qy, 1.9, 1.7, PALE, { bias = b + .1 }) end
  end
  local function weapon()
    if doll then
      C:limb(p.gx, p.gy, p.gx + ca*33, p.gy + sa*33, .9, .45, MIRROR, { bias = .24 }); local x, y = W(-4); C:limb(p.gx, p.gy, x, y, 1, 1.1, PLUM); C:ball(x, y, 1.3, 1.3, S.GOLD); x, y = W(2.4); C:ball(x, y, 1.3, 3.1, S.GOLD, { rot = a, bias = .06 })
    elseif silver then
      C:blade(p.gx, p.gy, a, 3, 36, function(f) local w = f < 29 and 2.4 or 2.4*(1-(f-29)/7); return -w, w end, function(f, k) return k < .5 and -.6 or .6, abs(k-.5) < .14 and -.12 or .1 end, MIRROR, { bias = .1 }); local x0, y0 = W(3, -6); local x1, y1 = W(3, 6); C:limb(x0, y0, x1, y1, 1.3, 1.3, S.GOLD, { bias = .04 }); x0, y0 = W(-6); C:limb(p.gx, p.gy, x0, y0, 1.2, 1.2, BLACK); C:ball(x0, y0, 1.9, 1.9, S.GOLD)
    else -- the candlestick: three arms, three flames
      local x0, y0 = W(-34); local x1, y1 = W(27); C:limb(x0, y0, x1, y1, 1.3, 1.1, S.GOLD, { bias = -.06, tex = function(t) return (floor(t*16) % 4 == 0) and .2 or -.02 end }); C:ball(x0, y0, 2.2, 1.8, S.GOLD, { bias = -.06 }); local n = ELITE and 2 or 1
      for q = -n, n do local bx, by = W(20 - abs(q)*2, 0); local cx, cy = W(24, q*7); local ex, ey = W(31 - abs(q)*2, q*7); if q ~= 0 then C:limb(bx, by, cx, cy, 1, .9, S.GOLD, { bias = 0 }) end; C:limb(cx, cy, ex, ey, 1.4, 1.2, S.LINEN, { bias = .06 }); if not p.out then flame(C, ex, ey, sin(i*2.1 + q*1.7), ELITE and 1.1 or 1) end end
    end
  end
  -- behind the body
  if not silver and not doll and not p.dead then C:loft({ {p.sx-3, p.sy+1, 3}, {p.hx-6-sw*.3, p.hy, 4.4}, {p.hx-8-sw, p.hy*.42, 4.6}, {p.hx-9-sw*1.2, p.hy*.22, 1.4} }, BLACK, { fold = { 1.6, .4, 1 }, bias = -.06 }) end
  if silver then C:loft({ {p.sx-3, p.sy+1, 3.4}, {p.sx-8-sw*.4, my, 5.2}, {p.sx-9-sw, p.hy*.36, 6.6} }, WINE, { fold = { 2.8, .6, p.sx*.3 }, tear = .24, seed = 6, bias = -.1, curve = .6 }) end
  if not silver then arm(p.sx-2, p.sy+1.6, p.kx, p.ky, -.18, p.kb) end
  if WHO == "chamberlain" and p.spark then C:ball(p.kx+2, p.ky-3, 2.2 + p.spark*2.6, 2.6 + p.spark*3, EMBER, { flat = true, glow = .7, lit = true }); C:ball(p.kx+2, p.ky-3, 1.2 + p.spark*1.4, 1.4 + p.spark*1.8, EMBER, { flat = true, glow = 1, lit = true }) end
  if silver then arm(p.sx-2, p.sy+1.6, p.gx, p.gy, -.16, p.gb); weapon() end
  leg(p.hx-1.8, p.hy, p.bx, p.by, -.2)
  leg(p.hx+1.6, p.hy, p.ax, p.ay, 0)
  if doll then
    -- a long skirt of old gauze, torn below, dark plum over it
    local dead = p.dead
    local x2, y2 = p.hx - sw*.5, dead and p.hy or p.hy*.62
    for q = 0, 2 do C:loft({ {p.hx, p.hy-3, 5 + q}, {x2 - q*1.2, y2 + q*2, 11.4 - q*1.4}, {p.hx - sw*1.1 - (dead and 12 or 0), dead and -4 or p.hy*(.26 + q*.1), 15.6 - q*2.4} }, q == 2 and PLUM or GAUZE, { fold = { 4 - q*.6, .6, q*1.3 + sw*.2 }, tear = .22 + q*.06, seed = 3 + q, bias = -.1 + q*.05 }) end
    C:loft({ {p.sx, p.sy-1, 4.4}, {p.sx*.75+p.hx*.25+.6, p.sy*.75+p.hy*.25, 5.6}, {mx, my+1, 3.5}, {p.hx, p.hy-1, 5} }, PLUM, { bias = .04, tex = function(u, v) return abs(u-.35) < .07 and (floor(v*12)%2 == 0 and .3 or .1) or 0 end })
    C:limb(p.hx-4.4, p.hy-4, p.hx+4.6, p.hy-3.6, 1.1, 1.1, S.GOLD, { bias = -.1 })
    for q = 0, 5 do local t = -1 + q*.4; C:ball(p.sx + t*4.4, p.sy - 1.8 + abs(t)*.8, 1.9, 1.7, GAUZE, { bias = .06 + (q%2)*.08 }) end
  elseif silver then
    C:loft({ {p.sx, p.sy-2, 5}, {p.sx*.72+p.hx*.28+.6, p.sy*.72+p.hy*.28, 8.4}, {mx+.4, my, 6}, {p.hx, p.hy+1, 6} }, MIRROR, { tex = function(u, v) local m = S.fbm(u*2.4+3, v*5, 7, 2); return (v > .56 and v < .62 and -.3 or 0) + (m > .6 and .2 or (m < .34 and -.26 or 0)) end })
    for q = -1, 1 do C:loft({ {p.hx + q*3.6, p.hy-1, 3.4}, {p.hx + q*4.6 - sw*.2, p.hy + 8, 4} }, MIRROR, { bias = -.06 + q*.05, tex = function(u, v) return v > .82 and -.2 or 0 end }) end
    C:limb(p.hx-5.6, p.hy-1, p.hx+6, p.hy-.6, 1.2, 1.2, S.GOLD, { bias = -.04 })
  else
    C:loft({ {p.sx, p.sy-1, 4.6}, {p.sx*.7+p.hx*.3, p.sy*.7+p.hy*.3, 6}, {mx, my, 4.8}, {p.hx, p.hy+1, 4.8} }, ELITE and WINE or BLACK, { bias = .08, tex = function(u, v) return u > .5 and u < .64 and floor(v*13)%3 == 0 and .5 or 0 end })
    C:loft({ {p.sx+2.4, p.sy+1, 2}, {p.sx+3.6, p.sy+7, 2.8}, {mx+2.4, my-2, 1.2} }, WIG, { fold = { 2.4, .5, 1 }, bias = .04 })
    C:loft({ {p.hx-1, p.hy-4, 5}, {p.hx-2.4-sw*.4, p.hy*.66, 5}, {p.hx-4-sw, p.hy*.44, 3} }, ELITE and WINE or BLACK, { fold = { 2, .4, 0 }, bias = .03 })
    local x0, y0 = p.sx - 2, p.sy + 4; C:limb(x0, y0, p.hx + 5, p.hy - 6, .6, .6, S.GOLD, { bias = .1 })
  end
  -- head
  local nx, ny = H(-1.4, 4.4)
  C:limb(p.sx+.4, p.sy-1, nx, ny, doll and 1.7 or 2.4, doll and 1.6 or 2.2, silver and MIRROR or (doll and CHINA or PALE), { bias = -.12 })
  local x, y
  if doll then
    x, y = H(-3.4, -4.6); C:ball(x, y, 4.8, 5, PLUM, { rot = r, tex = function(u, v) return sin(u*9 + v*6)*.12 end }); x, y = H(-5, -9.6); C:ball(x, y, 3.6, 3.4, PLUM, { bias = .04, tex = function(u, v) return sin(u*9 - v*7)*.12 end })
    x, y = H(.8, .2); C:ball(x, y, 4.7, 5.8, CHINA, { rot = r, bias = .12 }); x, y = H(4.9, .8); C:ball(x, y, .9, 1.1, CHINA, { bias = .16 }) -- a mask, with nothing behind the eyes
    x, y = H(3, -.8); C:ball(x, y, 1.5, 1, S.DARK, { rot = r + .2 }); x, y = H(3.2, 3); C:limb(x-.8, y, x+.9, y-.2, .65, .5, WINE, { bias = .2 }); x, y = H(1.4, 1.6); C:dot(x, y, WINE, { flat = true, glow = .85 })
    for q = 0, 3 do local cx, cy = H(1.4 - q*.9, -4.6 + q*1.7 + (q%2)*.6); C:dot(cx, cy, S.DARK, { flat = true, glow = 1 }) end
    if ELITE then for q = -2, 2 do local ax, ay = H(-4 + q*1.5, -11); local bx, by = H(-5 + q*4.4, -18 + abs(q)*1.4); C:limb(ax, ay, bx, by, .9, .4, S.GOLD, { bias = .1 }) end end
  elseif silver then
    x, y = H(0, 0); C:ball(x, y, 6.2, 7, MIRROR, { rot = r, tex = function(u, v) return (abs(u-.1) < .09 and .2 or 0) + (v > .5 and -.12 or 0) end }); x, y = H(3.6, 1.4); C:limb(x-2, y-2, x+3.4, y+.4, 3.8, 1.5, MIRROR, { bias = .06 }) -- a beak without a slit: only a line
    local ax, ay = H(1.4, -1.4); local bx, by = H(7, -.6); C:limb(ax, ay, bx, by, .7, .6, S.DARK, {}); if not p.dead then ax, ay = H(4.8, -1); C:dot(ax, ay, BLUE, { flat = true, glow = 1 }) end
    for q = 0, (ELITE and 5 or 3) do local cx, cy = H(-1 - q*1.2, -6.4 + q*.3); C:limb(cx, cy, cx - 4 - q*1.6 - sw*.4, cy - 4 + q*3.2, 1.5, .5, WINE, { bias = .06 + (q%2)*.08 }) end
  else
    x, y = H(-1.8, .6); C:ball(x, y, 6, 6.2, WIG, { rot = r, tex = function(u, v) return sin(v*10)*.14 end }); for q = 0, 2 do x, y = H(-5 + q*.4, 4 + q*2.6); C:ball(x, y, 2.6, 1.9, WIG, { bias = -.06 + q*.02 }) end
    x, y = H(1.8, 1); C:ball(x, y, 4.4, 5.8, PALE, { rot = r, bias = .06, tex = function(u, v) return (S.fbm(u*3+5, v*4, 6, 2)-.5)*.4 - (v > .1 and u < .4 and u > -.1 and .16 or 0) end }); x, y = H(6, 1); C:limb(x-1.4, y-1.4, x+1, y+.8, 1.3, 1, PALE, { bias = .12 })
    x, y = H(3.6, -.6); C:ball(x, y, 1.4, 1.2, S.DARK); if not p.dead then C:dot(x+.4, y, EMBER, { flat = true, glow = .9 }) end; x, y = H(3.8, 4 + p.jaw*.3); C:ball(x, y, 1.5, .5 + p.jaw*.5, S.DARK)
    x, y = H(-1.4, -4.4); C:ball(x, y, 5.6, 3.2, WIG, { rot = r, bias = .1, tex = function(u, v) return sin(u*11)*.12 end }); x, y = H(-6.4, 8.6); C:ball(x, y, 1.6, 1.4, BLACK, { bias = .1 })
  end
  if p.sm0 then S.smear(D, p.sx*K, p.sy*K, (silver and 56 or 58)*K, p.sm0, p.sm1, p.sm) end
  if silver then -- the shield: a mirror with a silver rim
    local ex, ey = p.kx, p.ky
    arm(p.sx+1.6, p.sy+2, ex, ey, .02, p.kb)
    local ta = pi/2 + rad(p.ka) + (p.dead and 1.4 or 0)
    C:blade(ex + 2, ey, ta, -17, 21, function(f) local w = f < -13 and 6 + (f+17)*.9 or (f > 7 and 9.6*sqrt(max(0, 1-((f-7)/14.4)^2)) or 9.6); return -w*.78, w*.72 end, function(f, k, s)
      local e = (k-.5)*2; local edge = abs(e) > .8 or f < -15.4 or f > 18.6
      local m = S.fbm(s*.16 + 2, f*.13, 5, 2); return edge and e*.6 or e*.3, edge and -.02 or ((s*.8 + f*.7 + 40) % 17 < 3.4 and .34 or (m > .56 and .12 or -.2)) end, MIRROR, { bias = .06 })
    C:ball(ex + 1.6, ey + 1, 1.9, 1.9, S.GOLD, { bias = .1 })
    C:ball(p.sx+.4, p.sy+1.2, 5.6, 4.8, MIRROR, { bias = .08, tex = function(u, v) return (v > .2 and v < .38) and -.24 or 0 end })
  else weapon(); arm(p.sx+1.6, p.sy+2, p.gx, p.gy, .04, p.gb)
    if doll then C:ball(p.sx+.8, p.sy+1.4, 3.2, 2.9, GAUZE, { bias = .12, tex = function(u) return sin(u*9)*.14 end }) else C:ball(p.sx+.6, p.sy+1.6, 3.8, 3.4, ELITE and WINE or BLACK, { bias = .12 }); C:limb(p.sx-2.6, p.sy+.6, p.sx+3.4, p.sy, .8, .8, S.GOLD, { bias = 0 }) end
  end
end
local function smear(p, a, b, k) p.sm0, p.sm1, p.sm = a, b, k; return p end

local function walk(k, base, reach, lift)
  local function foot(o) local q = (k+o)%1; if q < .5 then return reach - 2*reach*q/.5 - 1, 0 end; local v = (q-.5)/.5; return -reach + 2*reach*S.ease(v) - 1, -lift*sin(pi*v) end
  local q = copy(base); q.ax, q.ay = foot(0); q.bx, q.by = foot(.5); local b = sin(k*4*pi); q.hy = q.hy + 1.4 + b*1.1; q.sy = q.sy + 1.3 + b; q.dy = q.dy + 1.3 + b*.9; q.gy = q.gy + 1 + b*.8; q.ky = q.ky + b*.8; q.sway = 3 + sin(k*2*pi)*3; return q
end
local function person(C, i)
  local p
  local thrusts = WHO == "porcelain"
  if i < 10 then p = walk(i/10, STAND, thrusts and 9 or 11, thrusts and 7 or 4)
  elseif i < 18 then p = S.keys({ {0,STAND}, {6,WIND,"out"}, {7,WIND} }, i-10); p.gb = i > 12 and WIND.gb or STAND.gb; p.kb = i > 12 and WIND.kb or STAND.kb
  elseif i < 22 then p = S.keys({ {0,WIND}, {1,HIT}, {3,HIT} }, i-18 + (i == 18 and .6 or .1)); p.gb = 1
    if not thrusts then if i == 18 then p.gx, p.gy, p.wa = 14, -70, -66; p.gb = -1; smear(p, -146, -58, .8) elseif i == 19 then smear(p, -106, 20, .8) elseif i == 20 then smear(p, -26, 22, .45) end end
  elseif i < 28 then p = S.keys({ {0,HIT}, {1.4,HIT}, {5,STAND} }, i-22); p.gb = i > 25 and STAND.gb or 1; p.kb = i > 25 and STAND.kb or HIT.kb
  elseif i < 31 then p = copy(HU); local s = i - 29; p.sy = p.sy + s; p.dy = p.dy + s*1.4; p.dt = p.dt + s*5
  elseif i < 38 then p = S.keys({ {0,HU}, {2.6,D1,"out"}, {5.2,FLATP,"in"}, {6,FLATP} }, i-31); p.dead = i > 34; p.out = i > 34
  elseif i < 42 then p = S.keys({ {0,AIM}, {1,SP}, {3,SP} }, i-38 + (i == 38 and .5 or 0)); p.kb = SP.kb; if WHO == "chamberlain" then p.spark = i == 38 and .8 or .3 end
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.8; p.dy = p.dy + s*1.2; p.gy = p.gy + s*.8; p.ky = p.ky + s*.8; p.sway = s
  elseif i < 56 then p = S.keys({ {0,STAND}, {5,UP,"out"}, {7,UP} }, i-48); p.gb = i > 49 and UP.gb or STAND.gb; p.kb = i > 49 and UP.kb or STAND.kb; if WHO == "chamberlain" and i > 50 then p.spark = min(1, (i-50)/4) end
  elseif i < 60 then p = copy(DOWN); if i == 56 and WHO == "silver" then p.gx, p.gy, p.wa = 32, -58, -34; smear(p, -126, -20, .85) elseif i == 57 and WHO == "silver" then smear(p, -64, 34, .7) end; if WHO == "chamberlain" then p.spark = i == 56 and .9 or .3 end
  elseif i < 64 then p = S.keys({ {0,STAND}, {3,AIM,"out"} }, i-60 + .4); p.gb = i > 61 and AIM.gb or STAND.gb; p.kb = i > 61 and AIM.kb or STAND.kb
  elseif i < 66 then p = S.keys({ {0,HIT}, {1,B1} }, i-64 + .4); p.gb = i == 65 and B1.gb or 1; p.kb = B1.kb
  elseif i < 68 then p = copy(B2); if not thrusts then if i == 66 then p.gx = p.gx - 12; smear(p, 130, 10, .8) else smear(p, 60, -20, .6) end end
  elseif i < 70 then p = copy(DOWN); p.sy = p.sy + (i-68)*1.2; p.dy = p.dy + (i-68)*1.6; p.sway = 4
  else p = S.keys({ {0,DOWN}, {2.4,STAND} }, i-69); p.gb = STAND.gb; p.kb = STAND.kb end
  figure(C, p, i)
end

---------------------------------------------------------------- the splinters: a spine of glass on four sharp legs
local function shards(D, i)
  local C = S.scaled(D, K)
  local fall, crouch, spread, lean, step, bite, air = 0, 0, 0, 0, nil, 0, 0
  if i < 10 then step = i/10
  elseif i < 18 then local k = (i-10)/7; crouch = 4*k; lean = -5*k; bite = k
  elseif i < 22 then lean = 11; crouch = 2; bite = i == 18 and .4 or -.4
  elseif i < 28 then local k = 1-(i-22)/5; lean = 11*k; crouch = 2*k
  elseif i < 31 then lean = -7; crouch = 3; spread = 3
  elseif i < 38 then fall = (i-30)/7
  elseif i < 42 then air = 1; lean = 7; bite = .7
  elseif i < 48 then crouch = sin((i-42)/6*2*pi)
  elseif i < 56 then crouch = 4 + sin((i-48)/8*2*pi); spread = 2
  elseif i < 60 then lean = 9; crouch = 4
  elseif i < 64 then crouch = 3 + (i-60)*2; lean = -3; bite = .5
  elseif i < 68 then lean = i < 66 and 3 or 12; crouch = 3; bite = i < 66 and .8 or -.4
  else crouch = 6 - (i-68); lean = 3 end
  local function shard(x, y, a, l, w, b, seed)
    if fall > 0 then -- it comes apart
      local h = S.hash(seed, 3, 1); x = x + (h-.5)*46*fall; y = y + (-3 - y)*min(1, fall*fall*1.6) - sin(min(1, fall*1.2)*pi)*(6 + h*8); a = a + (h-.5)*7*fall; if fall > .7 then a = (h-.5)*.7 end; l = l*(1-.25*fall)
    end
    C:blade(x, y, a, -l*.25, l, function(f) local k = (f + l*.25)/(l*1.25); local t = k < .3 and k/.3 or (1-k)/.7; return -w*t*(.7 + S.hash(seed,1,2)*.6), w*t end, function(f, k) return k < .45 and -.7 or .55, (k < .45 and .2 or -.12) + (abs(k-.45) < .09 and .4 or 0) end, GLASS, { bias = b })
  end
  local cx, cy = lean*.6, -15 + crouch - air*3
  for q = 0, 3 do -- legs
    local far = q % 2 == 1; local side = q < 2 and 1 or -1
    local fx, fy = side*(9 + spread) + (far and -3 or 2), 0
    if step then local t = (step + q*.25 + (far and .5 or 0)) % 1; if t < .5 then fx = fx + 6 - 24*t*.5 else fx = fx - 6 + 12*(t-.5)*2; fy = -5*sin((t-.5)*2*pi) end end
    if air == 1 then fx, fy = side*12 - 8, -4 - (side > 0 and 4 or 0) end
    local kx, ky = cx*.6 + side*(8 + spread), cy - 3
    shard(cx*.6 + side*3, cy + 1, math.atan(ky-cy-1, kx - cx*.6 - side*3), 9, 2, far and -.24 or -.02, q*3+1); shard(kx, ky, math.atan(fy-ky, fx-kx), sqrt((fx-kx)^2 + (fy-ky)^2), 2, far and -.22 or 0, q*3+2)
  end
  for q = 0, 5 do shard(cx - 7 + q*2.4, cy - 1 - (q%2)*1.5, -pi/2 - .55 + q*.17 + lean*.012, 13 + 5*S.hash(q, 5, 2) + (q == 3 and 4 or 0), 3, -.12 + q*.04, 20+q) end
  shard(cx - 6, cy + 1, .05, 17, 5.4, 0, 31); shard(cx + 2, cy + 3, 2.9, 13, 4, .06, 32)
  local hx, hy = cx + 10 + lean*.5, cy - 4 + lean*.12 -- head: two long pieces that open like a beak
  shard(hx - 3, hy - 1, -.28 - bite*.34, 14, 3.2, .08, 41); shard(hx - 3, hy + 2, .28 + bite*.5, 12, 2.8, -.06, 42); shard(hx - 2, hy - 2, -2.1, 11, 2.4, .1, 43)
  if fall == 0 then C:ball(hx, hy, 1.4, 1.2, BLUE, { flat = true, glow = 1, lit = true }) end
  if i >= 18 and i < 21 or i == 66 then S.smear(D, (cx+2)*K, (cy-2)*K, 30*K, -50, 34, .7) end
end

local function draw(C, i) C.clip = C.oy; if WHO == "shardling" then shards(C, i) else person(C, i) end end
local wide = ({ porcelain = 196, silver = 180, chamberlain = 176, shardling = 92 })[WHO]
local high = ({ porcelain = 104, silver = 128, chamberlain = 108, shardling = 52 })[WHO]
local w, h = math.ceil(wide*K/4)*4, math.ceil(high*K/4)*4
local ox, oy = floor(({ porcelain = 66, silver = 74, chamberlain = 70, shardling = 42 })[WHO]*K), h - 6
S.sheet(ROOT, WHO .. (ELITE and "_elite" or ""), w, h, 72, 8, ox, oy, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"special",38,41}, {"idle",42,47}, {"raise",48,55}, {"chop",56,59}, {"ready",60,63}, {"back windup",64,65}, {"back",66,67}, {"stuck",68,71} } })
print(WHO, w, h, ox, oy)
