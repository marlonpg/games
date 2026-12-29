-- The people and fires of the Village: --script-param who=smith|merchant|keeper|dog|fire|violet
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, rad = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.rad
local WHO = app.params.who
local APRON = S.ramp("#120b0a", "#271712", "#43271b", "#643a24", "#885232", "#ad6f45", "#d29a68")
local SHIRT = S.ramp("#141119", "#25202c", "#3b3340", "#574a54", "#776569", "#9c8781")
local HAIR = S.ramp("#120c0c", "#271815", "#43281d", "#663e28", "#8a5a38")
local ROBE = S.ramp("#0b080d", "#17101a", "#271a29", "#3a263a", "#52364c", "#704c60", "#96707a")
local function face(C, x, y, k, look) -- a face in three quarters
  C:ball(x, y, 3.7*k, 4.4*k, S.SKIN, { bias = .06 }); C:ball(x+3.4*k*look, y+.6*k, 1.2*k, 1.1*k, S.SKIN, { bias = .14 })
  C:dot(floor(x+1.6*look), floor(y-1), S.DARK, { flat = true, glow = .5 }); C:limb(x+.4*look, y-2.2, x+3*look, y-2, .6, .6, HAIR, { shadow = .3 })
end
local function leg(C, hx, hy, fx, fy, side, ramp)
  local kx, ky = S.joint(hx, hy, fx, fy-3, 12.6, 12.6, side)
  C:limb(hx, hy, kx, ky, 3.6, 2.8, ramp); C:limb(kx, ky, fx, fy-3, 2.8, 2.4, S.BOOT); C:limb(fx, fy-1.6, fx+4*-side, fy-1.4, 2, 1.5, S.BOOT, { bias = .08 })
end
if WHO == "smith" then -- works at the anvil, facing right. 10 frames: up, down, sparks
  S.sheet(ROOT, "smith", 104, 84, 10, 5, 40, 80, function(C, i)
    local a = ({ -30, -70, -112, -128, -130, -84, 6, 14, 4, -10 })[i+1]
    local dip = ({ 0, -1, -2, -2.4, -2.4, 0, 3, 3, 2, 1 })[i+1]
    -- anvil on its block
    C:loft({ {31,-13, 9}, {31,0, 10} }, S.WOOD, { curve = .8, bias = -.04, tex = function(u, v) return sin(u*9)*.08 end })
    C:loft({ {31,-20, 5}, {31,-13, 8} }, S.IRON, { bias = .02 }); C:loft({ {20,-22.5, 2.6}, {31,-22.5, 3.6}, {41,-23, 3.2}, {48,-24, .8} }, S.IRON, { bias = .16 })
    C:limb(27, -26.6, 44, -26.8, 1.1, .8, S.FIRE, { bias = i >= 6 and i <= 7 and .4 or .12 })
    local sx, sy = 3 + dip*1.2, -45 + dip
    leg(C, -4, -26, -11, 0, -1, SHIRT); leg(C, 2, -26, 9, 0, -1, SHIRT)
    -- far arm holds the tongs
    local ex, ey = S.joint(sx+3, sy+2, 21, -27, 10, 11, 1); C:limb(sx+3, sy+2, ex, ey, 3.2, 2.7, S.SKIN, { bias = -.12 }); C:limb(ex, ey, 20, -27, 2.7, 2, S.SKIN, { bias = -.1 }); C:limb(17, -28, 29, -26.6, .8, .8, S.IRON)
    C:loft({ {sx-1, sy-3, 6.6}, {sx-1, sy+5, 9.4}, {-2, -33, 8.2}, {-1, -26, 7.6} }, SHIRT, { bias = .02 })
    C:loft({ {sx+2, sy+1, 5}, {2, -33, 6.8}, {3, -24, 7}, {4, -11, 7.4} }, APRON, { bias = .05, fold = { 2, .35, 1 + dip*.2 }, tear = .12 })
    C:limb(sx-4, sy-3, sx+3, sy+4, 1, 1, APRON, { bias = .12 }); C:limb(-9, -28, 6, -28, 1.2, 1.2, S.BOOT, { bias = .1 })
    local hx, hy = sx+3, sy-10 + dip*.2
    face(C, hx, hy, 1.1, 1); C:ball(hx-1, hy-3, 4.6, 3, HAIR, { bias = .02 }); C:loft({ {hx+1, hy+2, 3.6}, {hx+2, hy+6, 3.6}, {hx+2.6, hy+10, 1.4} }, HAIR, { fold = { 2, .5, 1 }, bias = .1, tear = .2 })
    -- near arm and hammer
    local r = rad(a); local hx2, hy2 = sx-1 + cos(r)*15 + 3, sy+4 + sin(r)*15 + 2
    local kx, ky = S.joint(sx-3, sy+1, hx2, hy2, 9.4, 9.6, 1)
    local d = r + (i >= 5 and .3 or -.5); local tx, ty = hx2 + cos(d)*15, hy2 + sin(d)*15
    C:limb(hx2 - cos(d)*3, hy2 - sin(d)*3, tx, ty, 1.1, 1.1, S.WOOD, { bias = .1 })
    C:limb(tx - sin(d)*-4, ty + cos(d)*-4, tx + sin(d)*-4, ty - cos(d)*-4, 3, 3, S.IRON, { bias = .14 })
    C:limb(sx-3, sy+1, kx, ky, 4, 3.4, S.SKIN, { bias = .06 }); C:limb(kx, ky, hx2, hy2, 3.4, 2.4, S.SKIN, { bias = .08 }); C:limb(kx+(hx2-kx)*.6, ky+(hy2-ky)*.6, hx2, hy2, 2.8, 2.6, APRON, { bias = .06 }); C:ball(sx-3, sy+.4, 4.6, 4, SHIRT, { bias = .08 })
    if i == 6 or i == 7 then for k = 1, 14 do local q = S.hash(k, i, 5)*pi; local l = 4 + S.hash(k, i, 6)*(i == 6 and 9 or 17); C:dot(floor(35 + cos(q)*l*1.3), floor(-27 - sin(q)*l), S.FIRE, { flat = true, glow = .5 + S.hash(k, i, 7)*.5 }) end end
  end)
elseif WHO == "merchant" then -- behind the counter: only the upper half is drawn. 8 frames
  S.sheet(ROOT, "merchant", 60, 44, 8, 8, 30, 56, function(C, i)
    local b = sin(i/8*2*pi); C.clip = C.oy
    C:loft({ {0, -34+b*.6, 9}, {0, -26+b*.5, 13}, {0, -10, 14.4}, {0, 0, 15} }, ROBE, { fold = { 3, .6, b*.2 } })
    for _, s in ipairs({ -1, 1 }) do local hx, hy = 10*s, -7 + (s > 0 and b or -b)*.7; C:limb(12*s, -28+b*.4, 15*s, -15, 5, 4.4, ROBE, { bias = .05 }); C:limb(15*s, -14, hx, hy, 4.4, 3.2, ROBE, { bias = .1 }); C:limb(hx, hy, hx-3*s, hy+1.4, 1.8, 1.3, S.BONE, { bias = -.06 }) end
    C:loft({ {0, -36+b*.6, 7}, {0, -31+b*.6, 12}, {0, -24+b*.5, 13.6} }, ROBE, { bias = .1, fold = { 2.4, .5, 1 }, tear = .2 })
    C:loft({ {-1, -52+b*.8, 2.4}, {-.6, -47+b*.8, 6.8}, {0, -40+b*.7, 8}, {0, -34+b*.6, 9} }, ROBE, { bias = .12, curve = .95 })
    C:ball(.6, -41+b*.7, 5, 6, S.DARK, { shadow = 0 })
    if i ~= 5 then for _, x in ipairs({ -2, 2 }) do C:rows(floor(x), floor(-42+b*.7), { "ab" }, { a = { S.FIRE, 1 }, b = { S.FIRE, .6 } }) end end
    C:ball(0, -30+b*.6, 2, 2, S.GOLD, { bias = .1 })
  end)
elseif WHO == "keeper" then -- keeps the tavern, wipes a cup. 8 frames
  S.sheet(ROOT, "keeper", 48, 72, 8, 8, 24, 68, function(C, i)
    local b = sin(i/8*2*pi); local w = cos(i/4*2*pi)
    leg(C, -3, -25, -6, 0, -1, SHIRT); leg(C, 3, -25, 5, 0, -1, SHIRT)
    C:loft({ {0, -45+b*.5, 5.6}, {0, -38+b*.4, 8.2}, {0, -29, 7.8}, {0, -23, 7.6} }, S.LINEN, { bias = -.1 })
    C:loft({ {1, -34, 6.4}, {1, -24, 7.4}, {1.4, -10, 7.8} }, S.BLOOD, { bias = -.06, fold = { 2, .4, 1 }, tear = .08 })
    C:limb(0, -46+b*.5, .4, -49+b*.6, 2.4, 2.2, S.SKIN, { bias = -.1 }); face(C, 1, -51+b*.6, 1.05, 1); C:ball(-.6, -54.6+b*.6, 4.6, 3, HAIR); C:ball(-3.2, -51+b*.6, 2.2, 3.6, HAIR)
    for _, s in ipairs({ -1, 1 }) do local hx, hy = 5 + s*2.2, -33 + (s > 0 and w or 0); local ex, ey = S.joint(s*6, -42+b*.5, hx, hy, 8, 8, -s); C:limb(s*6, -42+b*.5, ex, ey, 2.8, 2.4, S.LINEN); C:limb(ex, ey, hx, hy, 2.2, 1.7, S.SKIN, { bias = .06 }) end
    C:limb(6, -36, 6, -32, 2.2, 2, S.GOLD, { bias = .02 })
  end)
elseif WHO == "dog" then -- sleeps by the fire. 8 frames
  local FUR = S.ramp("#120d0f", "#231819", "#3a2826", "#573d35", "#7a5946", "#a07d5e")
  S.sheet(ROOT, "dog", 44, 24, 8, 8, 22, 21, function(C, i)
    local b = sin(i/8*2*pi)
    C:loft({ {-13,-4, 2}, {-15,-7, 1.6}, {-11,-9, 1} }, FUR); C:ball(-5, -6-b*.3, 9.6, 6+b*.5, FUR, { bias = .02, tex = function(u, v) return (S.fbm(u*4, v*5, 7, 2)-.5)*.4 end }); C:ball(-9, -4.4, 5, 4.4, FUR, { bias = .05 })
    C:limb(2, -2, 12, -1.6, 1.8, 1.4, FUR, { bias = .08 }); C:ball(7, -6, 4.4, 3.8, FUR, { bias = .1 }); C:limb(9, -4.8, 14, -3.4, 2.4, 1.6, FUR, { bias = .12 }); C:ball(15, -4, 1, .9, S.DARK); C:limb(4.4, -8.6, 2.8, -4, 1.8, 1.4, FUR, { bias = -.08 }); C:dot(9, -7, S.DARK)
  end)
else -- a fire for the braziers and the dark merchant: 8 frames
  local V = WHO == "violet"
  local R = V and S.ramp("#3a1a5c", "#6b2f9c", "#a45bd6", "#d79bf4", "#fbe6ff") or S.ramp("#8a2412", "#d9531a", "#f7932a", "#fdcf5c", "#fff4c0")
  local w, h = V and 24 or 40, V and 32 or 48
  S.sheet(ROOT, V and "violet" or "brazier", w, h, 8, 8, w/2, h-2, function(C, i)
    local k = V and .5 or 1
    for pass = 1, 3 do C:begin()
      for y = 0, floor(42*k) do for x = -w/2, w/2-1 do
        local v = y/(42*k)/({ .94, .74, .5 })[pass]; local ph = i/8
        local n = S.noise(x/(5*k) + 9, y/(8*k) - ph*4 + 40, 7)*.5 + S.noise(x/(5*k) + 9, y/(8*k) - (ph-1)*4 + 40, 7)*.0
        local a = sin(i/8*2*pi + y/(7*k))*2.4*k*v
        local wide = (15*k)*max(0, 1-v)^.8*(.42 + n*1.25)*(v < .1 and .75 + v*2.5 or 1)*(1.14 - pass*.25)
        if abs(x + .5 - a) < wide then C:add(x, -y - 5*k, 0, 0, 1, 0) end end end
      C:finish(R, { flat = true, glow = ({ .5, .75, 1 })[pass] }) end
    for q = 1, 5 do local t = (S.hash(q, 1, 3) + i/8) % 1; C:dot(floor((S.hash(q, 2, 3)-.5)*18*k + sin(t*6+q)*2), floor(-14*k - t*30*k), R, { flat = true, glow = .9 - t*.5 }) end
    local iron = S.ramp("#0d0b10", "#1c1820", "#322a33", "#54424a", "#8a6353", "#d08a52") -- the bowl that holds it
    C:loft({ {0, -7*k, 12*k}, {0, -3.4*k, 10*k}, {0, .6, 4.6*k} }, iron, { bias = -.04, curve = .9 }); C:limb(-12*k, -7*k, 12*k, -7*k, 1.2, 1.2, iron, { bias = .22 })
    if not V then for q = -1, 1 do C:limb(q*7 - 4, -9 - q%2*2, q*7 + 3, -7.6, 1.6, 1.3, S.ramp("#2a1210", "#5a2413", "#b3501c"), { bias = .1 }) end end
  end, { noline = true })
end
print(WHO)
