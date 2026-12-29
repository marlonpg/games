-- What hangs, stands and grows in the Blood Cathedral (floors 81 to 90). Used by level.lua and wing.lua.
-- Censers, cups, pipes that move, ropes and banners you can use are Blender pictures: view/cathedral_view.gd puts them there.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local BLACK = S.ramp("#060405", "#0e090b", "#191113", "#271a1c", "#392726", "#503833", "#6b4d44", "#8a675b")
local GILT = S.ramp("#120b06", "#23160b", "#3c2712", "#5a3b1a", "#7d5626", "#a5783a", "#cfa662")
local WAX = S.ramp("#1d1710", "#3a2f22", "#5e4e39", "#877455", "#b09b76", "#d5c39c", "#f0e4c4")
local RED = S.ramp("#120406", "#260709", "#430c0f", "#671315", "#8f1d1b", "#b83227", "#e05a3c", "#ff9a68")
local WINE = S.ramp("#0c0406", "#19070b", "#2b0c11", "#421318", "#5c1c20", "#7a2a2b", "#9a4240")
local PANE = { RED, RED, RED, S.ramp("#0d0508", "#1d0a12", "#33121f", "#4e1c2c", "#6e2a3a", "#94424c"), S.ramp("#150a04", "#2e1608", "#54290d", "#824414", "#b56a22", "#e29a43"), S.ramp("#07060c", "#100d1a", "#1c172a", "#2c243c", "#3f3450", "#5a4a68") }
local FLESH = S.ramp("#120d0e", "#241b1b", "#3b2e2c", "#564541", "#74605a", "#958078", "#b8a69c")
local K = {}

-- a head that sings. s: how big, m: how far the mouth is open
local function head(x, y, s, m, ramp, b)
  b = b or -.1; C:ball(x, y, 5*s, 6.4*s, ramp, { bias = b }); C:ball(x, y+5*s, 3.4*s, 3*s, ramp, { bias = b - .06 })
  for _, d in ipairs({ -1, 1 }) do C:ball(x+d*2*s, y-.6*s, 1.4*s, 1.1*s, S.DARK, { flat = true }); C:limb(x+d*2*s, y+.8*s, x+d*2.3*s, y+5*s, .5, .4, RED, { flat = true, glow = .34 }) end
  C:ball(x, y+4.4*s, 1.7*s, (1 + 2.6*m)*s, S.DARK, { flat = true }) end
-- red glass in lead, pointed at the top. who: 0 only pieces, 1 a saint, 2 a face that looks
local function glass(cx, y0, y1, hw, seed, who, g)
  g = g or .3; local top = hw*1.5
  local function wide(y) if y < y0 then return -1 end; if y >= y0+top then return hw end; local t = (y0+top-y)/top; return hw*sqrt(max(0, 1 - t^1.7)) end
  for y = floor(y0), floor(y1) do local w = wide(y); for x = floor(cx-w), floor(cx+w) do
    local wx, wy = x + 5*(S.fbm(x/13, y/13, seed, 2)-.5), y + 5*(S.fbm(x/13, y/13, seed+1, 2)-.5)
    local sy = floor(wy/11); local sx = floor((wx + (sy%2)*4.5)/9); local e = min(wx + (sy%2)*4.5 - sx*9, wy - sy*11)
    local r, t = S.hash(sx, sy, seed), S.hash(sx, sy, seed+5); local ramp, v = PANE[1 + floor(r*5.99)], g*(.55 + t*.7)
    local u, q = (x-cx)/hw, (y-y0)/(y1-y0)
    if who == 1 then local hx, hy = u*hw, y - (y0 + top*.95); local d = sqrt(hx*hx + hy*hy)
      if d < hw*.3 then ramp, v = WAX, g*1.05; e = d > hw*.27 and 0 or 5 elseif d < hw*.5 then ramp, v = PANE[5], g*1.5; e = d > hw*.46 and 0 or 5 elseif hy > 0 and abs(hx) < hw*(.34 + .4*(q-.3)) then ramp, v = PANE[4], g*(.8 + .5*(floor(abs(hx)/5)%2)); e = abs(hx)%6 < .8 and 0 or 5 end
    elseif who == 2 then local hx, hy = u*hw, y - (y0 + (y1-y0)*.45); local a, b = hx/(hw*.62), hy/(hw*.95); local d = a*a + b*b
      if d < 1 then ramp, v = FLESH, g*(1.1 + .3*(1-d)); e = d > .9 and 0 or 5; if hy > -6 and hy < 1 and abs(abs(hx) - hw*.26) < 3 or (hx/(hw*.2))^2 + ((hy-hw*.5)/(hw*.3))^2 < 1 then v = 0; ramp = S.DARK end end end
    local edge = w - abs(x+.5-cx) < 1.2 or y > y1-2
    C:dot(x, y, (e < 1 or edge) and S.DARK or ramp, { flat = true, glow = (e < 1 or edge) and .2 or min(.86, v + (S.fbm(x/3, y/3, seed+2, 2)-.5)*.16) }) end end
  local px, py; for i = 0, 26 do local t = i/26; local y = y0 - 3 + (top+3)*t; for _, s in ipairs({ -1, 1 }) do C:ball(cx + s*(wide(max(y0, y))+3), y, 3, 3.4, STONE, { bias = -.02 + (rnd(floor(i/3), cx+s)-.5)*.16 }) end end
  for y = y0+top, y1-3, 14 do for _, s in ipairs({ -1, 1 }) do C:loft({ {cx+s*(hw+3), y, 3.6}, {cx+s*(hw+3), min(y1, y+13), 3.6} }, STONE, { bias = -.04 + (rnd(y, cx+s)-.5)*.16, curve = .7 }) end end
  C:loft({ {cx-hw-9, y1+3, 3.6}, {cx+hw+9, y1+3, 3.6} }, STONE, { bias = .08, curve = .8 }); C:limb(cx, y0-4, cx, y0-9, 2.4, .8, STONE, { bias = .04 }) end
-- a thick pillar made of thin ones
local function column(x, y0, y1, w, b)
  for _, q in ipairs({ {-w*.72, .34}, {w*.72, .34}, {0, .62}, {-w*.36, .42}, {w*.36, .42} }) do local y = y0; while y < y1 do local h = min(y1-y, 26 + floor(rnd(y, x)*14)); C:loft({ {x+q[1], y, w*q[2]}, {x+q[1], y+h-1, w*q[2]} }, STONE, { bias = b + (rnd(y, x+q[1])-.5)*.12, curve = .95, tex = function(u, v) return (S.fbm(u*2 + x, (y+v*h)/6, 80, 3)-.5)*.3 - (v > .95 and .2 or 0) end }); y = y + h end end
  C:loft({ {x, y1-13, w*1.0}, {x, y1-7, w*1.2}, {x, y1, w*1.4} }, STONE, { bias = b + .06, curve = .8 }); C:loft({ {x, y1-15, w*1.06}, {x, y1-12, w*1.06} }, STONE, { bias = b + .12 }) end
local function rib(x0, x1, y0, h, b) -- a pointed bow from pillar to pillar
  local m, hw = (x0+x1)/2, (x1-x0)/2; for _, s in ipairs({ -1, 1 }) do for k = 0, 15 do local p, q = k/16, (k+1)/16; local f = function(t) return m + s*hw*(1 - t), y0 + h*(1 - sqrt(max(0, 1 - (1-t)^2.2))) end; local ax, ay = f(p); local bx, by = f(q); C:limb(ax, ay, bx, by, 3.4, 3.4, STONE, { bias = b + ((k%2)-.5)*.1 }) end end end
local function hung(x, y, s, ramp, seed, b) -- an empty robe on a hook. It still has shoulders
  C:limb(x, y-7, x, y-2, 1, 1, S.IRON, { bias = .1 }); C:limb(x, y-2, x+3, y-1, .9, .6, S.IRON, { bias = .1 }); C:limb(x-9*s, y+4, x+9*s, y+4, 1, 1, S.WOOD, { bias = -.1 })
  C:loft({ {x, y, 2.6*s}, {x, y+5, 9*s}, {x-1, y+20, 9.6*s}, {x+(rnd(seed, 2)-.5)*5, y+48*s, 10.4*s}, {x+(rnd(seed, 3)-.5)*7, y+76*s, 12*s} }, ramp, { bias = b, fold = { 2.6, .5, seed }, tear = .3, seed = seed, curve = .7 }); for _, d in ipairs({ -1, 1 }) do C:loft({ {x+d*8*s, y+5, 3*s}, {x+d*11.4*s, y+26*s, 4*s}, {x+d*12*s, y+44*s, 5*s} }, ramp, { bias = b - .08, fold = { 1.6, .4, seed }, tear = .2, seed = seed+3 }) end end
local function torso(x, y, s, seed, b) -- somebody who stood against the wall too long
  C:loft({ {x, y+8*s, 5*s}, {x, y+14*s, 11*s}, {x+(rnd(seed, 4)-.5)*4, y+34*s, 9*s}, {x, y+60*s, 12*s} }, WINE, { bias = b - .06, fold = { 2.4, .5, seed }, tear = .4, seed = seed }); C:loft({ {x, y+7*s, 7*s}, {x, y+11*s, 9*s} }, S.LINEN, { bias = -.3, fold = { 1.4, .5, seed } }); head(x, y, s, .4 + rnd(seed, 5)*.7, FLESH, b)
  for _, d in ipairs({ -1, 1 }) do local a = rnd(seed, d+7) > .5 and -1 or 1; C:limb(x+d*9*s, y+15*s, x+d*20*s, y+(16 + a*9)*s, 2.6*s, 2*s, FLESH, { bias = b }); C:limb(x+d*20*s, y+(16+a*9)*s, x+d*24*s, y+(16+a*20)*s, 1.8*s, 1.2*s, STONE, { bias = .04 }) end
  for k = 0, 6 do C:ball(x + (rnd(k, seed)-.5)*28*s, y + (24 + rnd(k, seed+1)*40)*s, 5, 4, STONE, { bias = -.02 }) end end
local function pipe(x, y0, y1, r, b, tone) -- one of the organ
  C:loft({ {x, y0, r}, {x, y1-r*3.4, r}, {x, y1, r*.34} }, tone and S.IRON or GILT, { bias = b, curve = .95, tex = function(u, v) return (S.fbm(u*2+x, v*(y1-y0)/7, 33, 3)-.5)*.34 end }); C:ball(x, y0, r, r*.34, S.DARK, { flat = true }); C:loft({ {x, y0+1.4, r+.5}, {x, y0+3.4, r+.5} }, GILT, { bias = b + .16 })
  local m = y1 - r*5.4; C:loft({ {x, m-r*1.3, r*.2}, {x, m-r*.4, r*.62}, {x, m, r*.66} }, S.DARK, { flat = true }); C:limb(x-r*.7, m+1, x+r*.7, m+1, .8, .8, GILT, { bias = b + .2 }) end
local function organ(x, w, y1, seed, big)
  local n = max(2, floor(w/(big and 96 or 80) + .3)); local s = w/n; block(x-4, y1-54, x+w+4, y1, BLACK, -.12); block(x-8, y1-60, x+w+8, y1-54, BLACK, .1); block(x-6, y1-5, x+w+6, y1, BLACK, .02)
  for j = 0, n-1 do local cx = x + (j+.5)*s; local kk = floor(s/2/8); for d = kk, -kk, -1 do local k = abs(d); local top = 44 + (j%2 == 0 and k*13 or (kk-k)*13) + (big and (abs(j-(n-1)/2)*16) or 14); pipe(cx + d*7.6, max(38, top), y1-60, 3.3, -.16 - k*.008, (d+j)%5 == 0) end
    C:loft({ {cx-s/2, y1-60, 3}, {cx-s/2, 60, 2.6} }, BLACK, { bias = .02 }); for q = 0, 2 do block(cx-s*.34+q*s*.24, y1-46, cx-s*.34+q*s*.24+s*.18, y1-14, BLACK, -.2); if rnd(j, q+seed) > .56 then head(cx-s*.34+q*s*.24+s*.09, y1-32, .8, .9, BLACK, .16) end end end
  C:loft({ {x+w, y1-60, 3}, {x+w, 60, 2.6} }, BLACK, { bias = .02 })
  if big then for i, q in ipairs({ .5, .28, .72, .14, .86 }) do head(x + w*q, 86 + i%2*26 + floor(i/2)*22, i == 1 and 2.6 or 1.7, 1, FLESH, -.2) end end end
local function candles(x, y, n, sp) for k = 0, n-1 do kit.candle(x + (k-(n-1)/2)*sp, y, 5 + floor(rnd(k, x)*9)) end end
local function blood(x, y0, y1, w, b) C:limb(x, y0, x+(rnd(x, 3)-.5)*4, y1, w, w*.4, RED, { bias = b or -.18 }); C:ball(x+(rnd(x, 3)-.5)*4, y1, w*.8, w*1.2, RED, { bias = (b or -.18) + .1 }) end

function K.behind()
  if #list("greatorgan") > 0 then for _, q in ipairs(list("greatorgan")) do organ(q[1], q[2], 303, 5, true) end end
  for i, q in ipairs(list("organ")) do organ(q[1], q[2], 303, i, false) end
  for i, q in ipairs(list("openroof")) do local x, w = q[1], q[2] -- the roof fell in. That is the sky
    for y = 32, 150 do local e = (y-32)/118; local a, b = x + e*e*w*.42 + 9*S.fbm(y/7, 1, 9, 2), x + w - e*e*w*.4 - 9*S.fbm(y/7, 2, 9, 2); for xx = floor(a), floor(b) do local n = S.fbm(xx/40, y/14, 12, 3); C:dot(xx, y, S.HOOD, { flat = true, glow = .06 + max(0, n-.45)*.6 }); if S.hash(xx, y, 13) > .9975 then C:dot(xx, y, S.BONE, { flat = true, glow = .8 }) end end end
    for k = 0, 3 do local a = x + w*(.1 + k*.26); C:limb(a, 30, a + 26 - k*14, 96 + rnd(k, x)*34, 3.6, 2.2, BLACK, { bias = -.02 }) end end
  for i, x in ipairs(list("greatrose")) do local cx, cy, R = x, 138, 82 -- the great one. It turns, very slowly, when nobody looks
    for y = cy-R, cy+R do for xx = cx-R, cx+R do local dx, dy = xx+.5-cx, y+.5-cy; local d = sqrt(dx*dx + dy*dy); if d < R then local a = math.atan(dy, dx); local r1 = d/R; local n = r1 < .3 and 8 or (r1 < .66 and 12 or 24); local u = (a/(2*pi)*n + (r1 > .66 and .5 or 0)) % 1; local id = floor(a/(2*pi)*n + (r1 > .66 and .5 or 0)); local e = min(u, 1-u)*2*pi*d/n; local ringe = min(abs(r1-.3), abs(r1-.66), abs(r1-.985), abs(r1-.13))*R
        local lens = r1 > .3 and r1 < .66 and abs(u-.5)*2 > sqrt(max(0, 1 - (abs(r1-.48)/.18)^2)); local lead = e < 1.3 or ringe < 1.5; local t = S.hash(id, floor(r1*3), 7); local ramp = lens and PANE[6] or (r1 < .13 and PANE[5] or PANE[1 + floor(t*5)])
        C:dot(xx, y, lead and S.DARK or ramp, { flat = true, glow = lead and .2 or .2 + .26*t + (S.fbm(xx/4, y/4, 8, 2)-.5)*.14 }) end end end
    for k = 0, 35 do local a, b = k/36*2*pi + .02, (k+1)/36*2*pi - .02; C:loft({ {cx+cos(a)*(R+5), cy+sin(a)*(R+5), 5.6}, {cx+cos(b)*(R+5), cy+sin(b)*(R+5), 5.6} }, STONE, { bias = -.02 + (rnd(k, x)-.5)*.18, curve = .7 }) end; for k = 0, 11 do local a = k/12*2*pi; C:limb(cx+cos(a)*R*.14, cy+sin(a)*R*.14, cx+cos(a)*R*.98, cy+sin(a)*R*.98, 1.3, 1.6, STONE, { bias = -.06 }) end; head(cx, cy-2, 1.7, 1, FLESH, -.06) end
  local near = function(x) for _, k in ipairs({ "greatrose", "glassfaces" }) do for _, v in ipairs(list(k)) do if abs(v-x) < (k == "greatrose" and 104 or 30) then return true end end end; for _, v in ipairs(list("columns")) do if abs(v-x) < 27 then return true end end; for _, k in ipairs({ "organ", "greatorgan", "openroof", "cupboards" }) do for _, v in ipairs(list(k)) do if x > v[1]-16 and x < v[1]+v[2]+16 then return true end end end end
  for i, q in ipairs(LV.roses or {}) do if q[3] == 304 then local x, w = q[1] + q[2]/2, q[2]; local n = max(1, floor(w/54 + .3)); local s = w/n -- where the light comes from
    for k = 0, n-1 do local cx = floor(q[1] + (k+.5)*s); if not near(cx) then glass(cx, 52 + abs(k-(n-1)/2)*10, 176, min(20, s/2-8), 40 + i*7 + k, (i+k)%3 == 0 and 1 or 0) end end end end
  for i, x in ipairs(list("glassfaces")) do glass(x, 50, 196, 25, 90+i, 2, .32) end
  for i, x in ipairs(list("columns")) do column(x, 30, 303, 15, -.1); C:loft({ {x, 64, 17}, {x, 72, 22}, {x, 78, 24} }, STONE, { bias = -.02, curve = .7 }); for _, d in ipairs({ -13, 0, 13 }) do head(x+d, 71, .8, rnd(x, d+20), STONE, -.02) end
    for _, s in ipairs({ -1, 1 }) do for k = 0, 9 do local t0, t1 = k/10, (k+1)/10; C:limb(x+s*(12+t0*46), 66-32*sin(t0*pi/2), x+s*(12+t1*46), 66-32*sin(t1*pi/2), 3.4, 3, STONE, { bias = -.14 }) end end end
  for i, q in ipairs(list("smoke")) do local x, w = q[1], q[2]; for k = 0, floor(w*3.2) do local a, r = rnd(k, x)*w, rnd(k, x+1); C:dot(floor(x+a), floor(36 + r*r*120), S.DARK, { flat = true, glow = .5 }) end end
  for i, q in ipairs(list("robes")) do local x, w = q[1], q[2]; local n = floor(w/26); C:limb(x-4, 158, x+w+4, 158, 2.4, 2.4, BLACK, { bias = .06 }); for k = 0, n-1 do if rnd(k, x) > .14 then hung(x + (k+.5)*w/n, 164, .96 + rnd(k, 8)*.12, rnd(k, x+2) > .6 and S.LINEN or WINE, k*7 + x, rnd(k, x+2) > .6 and -.34 or -.02) end end end
  for i, x in ipairs(list("saints")) do -- they broke off the faces first
    hole(x-19, x+19, 118, 226); for k = 0, 10 do local a, b = pi + k/11*pi + .02, pi + (k+1)/11*pi - .02; C:loft({ {x+cos(a)*22, 122+sin(a)*22, 4}, {x+cos(b)*22, 122+sin(b)*22, 4} }, STONE, { bias = (rnd(k, x)-.5)*.16 }) end
    C:loft({ {x, 138, 6}, {x, 150, 11}, {x-1, 186, 10}, {x+1, 226, 13} }, STONE, { bias = .02, fold = { 2.6, .5, x } }); if i%2 == 0 then C:ball(x, 131, 6, 7.4, STONE, { bias = .02 }); C:ball(x+1, 131, 3.4, 5, S.DARK, { flat = true }) else C:ball(x, 137, 4, 2, STONE, { bias = -.2 }); blood(x-2, 138, 190, 1.6); blood(x+3, 139, 170, 1.2) end
    C:limb(x-8, 156, x+2, 166, 3, 2.4, STONE, { bias = .06 }); C:limb(x+8, 156, x+1, 168, 3, 2.4, STONE, { bias = .06 }); block(x-24, 227, x+24, 233, STONE, .1); candles(x, 226, 3, 9) end
  for i, x in ipairs(list("mouths")) do for k = 0, 8 do local px, py = x-46+(k%3)*42 + (rnd(k, x)-.5)*16, 96 + floor(k/3)*48 + (rnd(k, x+1)-.5)*18; local s = 1 + rnd(k, 3)*.9; C:ball(px, py, 11*s, 9*s, STONE, { bias = .02 }); C:ball(px, py, 7.4*s, 5.6*s, WINE, { bias = -.06 }); C:ball(px, py+.6, 5.6*s, 4*s, S.DARK, { flat = true }); for j = -2, 2 do C:ball(px+j*2.4*s, py-3.4*s+abs(j)*.6, 1.1*s, 1.7*s, S.BONE, { bias = -.2 }); C:ball(px+j*2.2*s, py+4.2*s-abs(j)*.6, 1*s, 1.4*s, S.BONE, { bias = -.26 }) end; blood(px+2, py+5*s, py+14*s+rnd(k, 6)*18, 1.2) end end
  for i, q in ipairs(list("stalls")) do local x, w = q[1], q[2]; local n = max(2, floor(w/40)); local s = w/n -- where they sat. Some of them still do
    block(x-3, 172, x+w+3, 303, BLACK, -.2); for k = 0, n-1 do local cx = x + (k+.5)*s; hole(cx-13, cx+13, 196, 262); for j = 0, 8 do local a, b = pi + j/9*pi, pi + (j+1)/9*pi; C:limb(cx+cos(a)*15, 200+sin(a)*16, cx+cos(b)*15, 200+sin(b)*16, 2, 2, BLACK, { bias = .12 }) end; C:limb(cx, 178, cx, 170, 2.6, .8, BLACK, { bias = .14 })
      if rnd(k, x+3) > .55 then torso(cx, 208, .84, k*11 + x, -.12) end; block(cx-14, 264, cx+14, 270, BLACK, .1); block(cx-15, 276, cx+15, 300, BLACK, -.1); C:ball(cx, 288, 4, 5, BLACK, { bias = .06 }) end
    for k = 0, n do local cx = x + k*s; C:limb(cx, 176, cx, 303, 3, 3.4, BLACK, { bias = .04 }); C:ball(cx, 174, 3.6, 4, BLACK, { bias = .14 }) end; C:limb(x-4, 191, x+w+4, 191, 1.6, 1.6, GILT, { bias = -.16 }) end
  for i, x in ipairs(list("grown")) do for k = 0, 4 do torso(x-52+k*26, 118 + (k%2)*48 + rnd(k, x)*12, .92 + rnd(k, 4)*.22, k*13 + x, -.14) end; for k = 0, 5 do local a, y = x-60+rnd(k, x)*120, 120; for j = 0, 12 do local b = a + sin(j*.9 + k*2)*5; C:limb(a, y, b, y+9, 1.8, 1.6, FLESH, { bias = -.24 }); a, y = b, y+9 end end end
  for i, q in ipairs(list("oaths")) do local x = q[1] -- signed with a tooth, because nobody forgets that
    block(x-33, 92, x+33, 214, STONE, .06); block(x-28, 97, x+28, 209, STONE, -.12); for k = 0, 11 do local xx = x-24; while xx < x+22 do local l = 2 + floor(rnd(xx, k)*6); if rnd(xx, k+30) > .2 then C:limb(xx, 104+k*6.4, min(x+24, xx+l), 104+k*6.4, .7, .7, S.DARK, { flat = true }) end; xx = xx + l + 3 end end
    for k = 0, 6 do for j = 0, q[2]-1 do C:loft({ {x-21+k*7, 187+j*9, 1.7}, {x-21+k*7+(rnd(k, j)-.5)*2, 193+j*9, .5} }, S.BONE, { bias = -.02 }) end end; blood(x-9, 190, 236, 1.3); blood(x+12, 190, 224, 1.1) end
  for i, x in ipairs(list("shields")) do for _, d in ipairs({ -1, 1 }) do C:limb(x-d*22, 118, x+d*22, 172, 1.6, 2, S.STEEL, { bias = -.24 }); C:limb(x+d*19, 162, x+d*13, 171, 1.4, 1.4, GILT, { bias = -.1 }) end
    C:loft({ {x, 124, 15}, {x, 142, 15}, {x, 156, 11}, {x, 170, 1} }, S.LINEN, { bias = -.3, curve = .7, tex = function(u, v) return (abs(u) < .16 or abs(v-.32) < .06) and -.4 or 0 end }); C:limb(x, 126, x, 164, 2, 1.4, RED, { bias = -.16 }); C:limb(x-13, 139, x+13, 139, 2, 2, RED, { bias = -.16 }) end
  for i, q in ipairs(list("cupboards")) do local x, w = q[1], q[2]; block(x, 104, x+w, 303, BLACK, -.14); block(x-5, 98, x+w+5, 104, BLACK, .1); C:loft({ {x+w/2, 84, 4}, {x+w/2, 92, 15}, {x+w/2, 98, w/2-4} }, BLACK, { bias = -.06 }); local n = max(2, floor(w/46)); for k = 0, n-1 do local a, b = x + 4 + k*(w-6)/n, x + (k+1)*(w-6)/n
      if (k+i)%2 == 0 then hole(a, b, 112, 226); for y = 148, 224, 38 do block(a, y, b, y+2, BLACK, .12); for j = 0, 2 do local cx = a+7+j*(b-a-10)/2.4; if cx < b-3 then C:loft({ {cx, y-14, 4.4}, {cx, y-9, 3.6}, {cx, y-6, 1}, {cx, y-1, 3.6} }, GILT, { bias = -.04 }) end end end else block(a, 112, b, 226, BLACK, -.04); C:loft({ {(a+b)/2, 124, (b-a)*.3}, {(a+b)/2, 214, (b-a)*.3} }, BLACK, { bias = -.16, curve = .3 }); C:ball(b-4, 172, 1.8, 1.8, GILT, { bias = .1 }) end; block(a, 234, b, 296, BLACK, -.05); C:ball((a+b)/2, 264, 1.8, 1.8, GILT, { bias = .06 }) end end
  for i, x in ipairs(list("basins")) do blood(x-3, 34, 262, 2.6, -.1); blood(x+3, 34, 262, 2, -.14); C:loft({ {x, 262, 27}, {x, 274, 22}, {x, 282, 9} }, STONE, { bias = .02, curve = .9 }); C:loft({ {x-29, 260, 3}, {x+29, 260, 3} }, STONE, { bias = .14 }); C:loft({ {x-24, 258, 1.4}, {x+24, 258, 1.4} }, RED, { bias = .08 }); C:loft({ {x, 282, 7}, {x, 296, 7}, {x, 303, 15} }, STONE, { bias = 0 }); blood(x+18, 262, 296, 2, -.1) end
  for i, q in ipairs(list("throats")) do local x, n = q[1], q[2]; for k = 0, n-1 do local px, py = x + (k-(n-1)/2)*42, 128 + (k%2)*46; C:limb(px+6, 30, px+6, py-14, 6, 6.6, GILT, { bias = -.26 }); C:limb(px+6, py-14, px, py, 7, 9, GILT, { bias = -.2 }); C:ball(px, py+3, 16, 14, GILT, { bias = -.1 }); C:ball(px, py+4, 12, 10.4, WINE, { bias = -.14 }); C:ball(px, py+5, 9, 7.4, S.DARK, { flat = true }); for j = -2, 2 do C:ball(px+j*4, py-4+abs(j), 1.4, 2.4, S.BONE, { bias = -.16 }) end; blood(px+3, py+12, py+30+rnd(k, x)*50, 1.8) end end
  for i, x in ipairs(list("altar")) do glass(x-46, 46, 184, 17, 131, 1, .36); glass(x, 38, 190, 21, 132, 2, .4); glass(x+46, 46, 184, 17, 133, 1, .36); block(x-74, 292, x+74, 303, STONE, .02); block(x-62, 282, x+62, 291, STONE, .08); block(x-48, 240, x+48, 281, STONE, -.02); C:loft({ {x-52, 238, 3}, {x+52, 238, 3} }, STONE, { bias = .14 }); C:loft({ {x, 236, 34}, {x, 250, 35}, {x, 268, 36} }, S.LINEN, { bias = -.26, curve = .3, fold = { 7, .3, 3 }, tear = .2, seed = 5 }); blood(x-14, 238, 279, 3, -.06); blood(x+9, 238, 266, 2, -.06); candles(x-34, 236, 3, 7); candles(x+34, 236, 3, 7); C:loft({ {x, 216, 5}, {x, 224, 3}, {x, 229, 1}, {x, 235, 4.4} }, GILT, { bias = .06 }) end
  for i, q in ipairs(list("pews")) do local x, w = q[1], q[2]; for k = 0, max(0, floor(w/52)-1) do local a = x + k*52; C:limb(a+6, 262, a+44, 262, 2, 2, BLACK, { bias = 0 }); block(a+8, 264, a+42, 282, BLACK, -.18); block(a+4, 284, a+46, 288, BLACK, -.02); for _, d in ipairs({ 4, 44 }) do C:loft({ {a+d, 258, 2.6}, {a+d, 303, 3.4} }, BLACK, { bias = .02 }); C:ball(a+d, 256, 3.4, 3.4, BLACK, { bias = .08 }) end end end
end

function K.front()
  for i, x in ipairs(list("candelabra")) do C:limb(x, 214, x, 298, 1.6, 2, S.IRON, { bias = -.06 }); for _, d in ipairs({ -10, 0, 10 }) do C:limb(x, 292, x+d, 303, 1.6, 1.4, S.IRON, { bias = -.04 }) end; for k = -3, 3 do C:limb(x, 226, x+k*7, 214+abs(k)*2, 1, 1, S.IRON, { bias = 0 }); C:loft({ {x+k*7-3, 213+abs(k)*2, 1.2}, {x+k*7+3, 213+abs(k)*2, 1.2} }, GILT, { bias = 0 }); kit.candle(x+k*7, 212+abs(k)*2, 5 + floor(rnd(k+4, x)*8)) end end
  for i, x in ipairs(list("coals")) do for _, d in ipairs({ -9, 9 }) do C:limb(x+d*.6, 286, x+d, 303, 1.4, 1.4, S.IRON, { bias = -.04 }) end; C:loft({ {x, 280, 14}, {x, 285, 12}, {x, 290, 5} }, S.IRON, { bias = -.04 }); for k = 0, 24 do local a = (rnd(k, x)-.5)*24; C:ball(x+a, 279-rnd(k, x+1)*3, 1.8, 1.4, k%3 == 0 and S.FIRE or BLACK, k%3 == 0 and { flat = true, glow = .1 + .4*rnd(k, 5) } or { bias = .1 }) end end
  for i, x in ipairs(list("drips")) do for k = 0, 5 do local px, l = x-22+k*9+rnd(k, x)*4, 40+rnd(k, x+1)^2*140; blood(px, 34, 34+l, 2, -.08) end; C:loft({ {x-26, 303, 1.4}, {x+26, 303, 1.4} }, RED, { bias = -.06 }) end
  for i, q in ipairs(list("shards")) do local x, w = q[1], q[2]; for k = 0, floor(w/7) do local px, a = x + rnd(k, x)*w, (rnd(k, x+1)-.5)*2.6; C:limb(px, 302, px+sin(a)*6, 302-abs(cos(a))*5, 1.9, .3, PANE[1+k%5], { flat = true, glow = .4 + .3*rnd(k, 3) }) end end
end
-- cut stone, black and dark red, and a runner that was kneeled through
function K.soil()
  for x = 0, W-1, 26 do C:begin(); for xx = x, min(W-1, x+25) do for y = 304, 311 do C:add(xx, y, xx == x and -.5 or (xx == x+25 and .5 or 0), y == 304 and -.8 or (y == 311 and .7 or 0), .7, (S.fbm(xx/9, y/2.4, 43, 3)-.5)*.5 + (y == 304 and .16 or 0) + (rnd(x, 5)-.5)*.12) end end; C:finish((x//26)%2 == 0 and STONE or WINE, { bias = (x//26)%2 == 0 and .06 or .02 }) end
  for i = 0, floor(W/520) do local a = 120 + i*520 + rnd(i, 140)*160; local b = a + 130 + rnd(i, 141)*120; if b < W then C:begin(); for x = floor(a), floor(b) do for y = 303, 305 do local e = min(x-a, b-x); if e > 6*S.fbm(x/2, y, 44, 2) + (y-303) then C:add(x, y, 0, y == 303 and -.8 or 0, .7, (S.fbm(x/5, y/2, 45, 2)-.5)*.6) end end end; C:finish(RED, { bias = -.2 }) end end
end
-- wax that ran down, and stumps of candles, instead of moss
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/21, seed, 60, 3); if n > 1 - dens then local k = (n-1+dens)/dens; if S.hash(x, 3, seed) < .1 + k*.34 then C:ball(x, y - k*.8, 2 + S.hash(x, 2, seed)*1.6, .9 + k*.5, k > .5 and WAX or STONE, { bias = k > .5 and -.3 or .12, shadow = .3 }) end
      if k > .55 and S.hash(x, 5, seed) > .9 then local h = 2 + S.hash(x, 6, seed)*5; C:limb(x, y, x, y-h, 1.6, 1.3, WAX, { bias = -.2 }); C:dot(x, floor(y-h-2), S.DARK, { flat = true }); if S.hash(x, 8, seed) > .4 then C:limb(x+1, y+1, x+1, y+4+h, 1.1, .6, WAX, { bias = -.26 }) end end end end end
function K.vine(x, y, len, seed) local h = S.hash(floor(seed), 2, 71); if h > .6 or len < 10 then return end -- chains, strips of red cloth, blood
  if h < .22 then for yy = y, y+len, 4 do C:ball(x, yy, (floor(yy)//4)%2 == 0 and 1.6 or .9, 2.4, S.IRON, { bias = -.16 }) end; if h < .08 then C:loft({ {x, y+len, 1}, {x, y+len+4, 4}, {x, y+len+9, 2} }, GILT, { bias = -.12 }) end elseif h < .42 then blood(x, y, y+len, 1.5, -.16) else C:loft({ {x, y, 3}, {x+1, y+len*.6, 3.6}, {x+(h-.5)*20, y+len, 1.6} }, WINE, { bias = .04, fold = { 1.6, .5, seed }, tear = .4, seed = seed }) end end
-- the walls of a wing: thin pillars, pointed bows, and in each one something else
function K.lined(x0, y0, x1, y1, seed)
  local n = max(1, floor((x1-x0)/104 + .3)); local s = (x1-x0)/n; local y = y1; local row = 0
  while y - 84 > y0 do local h = min(170, y - y0); if y - h - y0 < 80 then h = y - y0 end; if h > 210 then h = floor(h/2) end; local top = y - h; row = row + 1
    for k = 0, n-1 do local a, b = x0 + k*s, x0 + (k+1)*s; local m = (a+b)/2; local t = (S.hash(row, seed, 83) + k*.38 + (S.hash(k, seed+row, 84)-.5)*.1) % 1; local hw = min(20, s/2-16); local base = y - max(16, h*.2)
      if hw > 7 and h > 76 then
        if t < .3 then glass(floor(m), top+18, base, hw, seed*5 + k + row*9, t < .1 and 1 or (t < .14 and 2 or 0), .2)
        elseif t < .44 then hole(m-hw, m+hw, top+42, base); torso(m, top+52, min(1, (base-top-52)/64), seed + k*7 + row, -.16); C:loft({ {m-hw-4, base+2, 3}, {m+hw+4, base+2, 3} }, STONE, { bias = .06 })
        elseif t < .58 then hole(m-hw, m+hw, base-34, base); for j = -1, 1 do kit.skull(m + j*hw*.62, base-5, .8, nil, -.1) end; kit.candle(m+hw*.3, base-9, 5); C:loft({ {m-hw-4, base+2, 3}, {m+hw+4, base+2, 3} }, STONE, { bias = .06 }); hung(m, top+34, .6, WINE, seed+k, -.06)
        elseif t < .72 then for j = -1, 1 do hung(m + j*hw*.9, top+40+abs(j)*6, min(.9, h/170), j == 0 and S.LINEN or WINE, seed+k*5+j, j == 0 and -.36 or -.04) end
        elseif t < .86 then local r = min(14, hw); C:ball(m, top+h*.42, r+5, r+5, STONE, { bias = -.02 }); head(m, top+h*.42, r/7, 1, STONE, 0); blood(m, top+h*.42+r, base, 2) end end
      rib(a, b, top+6, min(46, h*.34), -.1) end
    for k = 0, n do local x = x0 + k*s; if x > x0+4 and x < x1-4 then column(x, top, y, 8, -.13) end end
    C:loft({ {x0, top, 3.6}, {x1, top, 3.6} }, STONE, { bias = -.02, curve = .7 }); y = top end end
return K
end
