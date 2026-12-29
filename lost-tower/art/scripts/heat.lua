-- Moving things of the Bone Kitchens. set=things: meat on the rail (3 kinds), knife, hook, pot, fat, ember. set=flames: fire in 8 drawings. set=grease: a shiny strip.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local FAT = S.ramp("#3a2610", "#6d4c20", "#a37a37", "#d3ac5c", "#f2d894")
local SET = app.params.set
if SET == "things" then
  S.sheet(ROOT, "heat_things", 64, 72, 8, 8, 32, 6, function(C, i)
    if i < 3 then
      local kit = dofile(ROOT .. "/art/scripts/kit.lua")(S, C, S.WOOD, 72)
      local K = dofile(ROOT .. "/art/scripts/larder.lua")(S, C, S.WOOD, 64, {}, function() return {} end, function(a, b) return S.hash(floor(a), floor(b or 0), 91) end, kit)
      K.meat(0, 0, ({ 1, 0, 1 })[i+1], .06); if i == 2 then C:limb(-4, 40, -7, 58, 2, 1.2, S.BONE, { bias = -.04 }); C:limb(-7, 58, -3, 60, 1.6, 1, S.BONE, {}) end -- this one still has a foot
    elseif i == 3 then C:limb(-11, 30, -4, 30, 1.7, 1.5, S.WOOD); C:blade(0, 30, 0, -4, 13, function(f) return -2.2, 2.2 - max(0, f-6)*.6 end, function(f, k) return k-.5, k > .7 and .3 or .06 end, S.STEEL)
    elseif i == 4 then C:limb(-6, 30, 6, 30, 1.7, 1.6, S.IRON, { bias = .14 }); local px, py = 6, 30; for k = 1, 9 do local a = -pi/2 + k/9*1.35*pi; local x, y = 6 + cos(a)*7, 37 + sin(a)*7; C:limb(px, py, x, y, 1.9, k > 7 and .6 or 1.8, S.STEEL, { bias = .08 }); px, py = x, y end
    elseif i == 5 then C:loft({ {0, 22, 8}, {0, 30, 9.4}, {0, 39, 6} }, S.IRON, { bias = .06 }); C:loft({ {-7, 22, 2}, {7, 22, 2} }, FAT, { bias = .1 }); C:limb(8, 25, 13, 23, 1.2, 1, S.IRON)
    elseif i == 6 then C:ball(0, 30, 5.4, 4.2, FAT, { bias = .06 }); C:ball(-6, 31, 3, 2.4, FAT, {}); C:ball(-10, 31, 1.6, 1.3, FAT, {})
    else C:ball(0, 30, 3.4, 3, S.FIRE, { flat = true, glow = .8 }); C:ball(.6, 30, 1.6, 1.4, S.FIRE, { flat = true, glow = 1 }) end
  end)
elseif SET == "flames" then
  local w, h, n = 32, 56, 8
  local R = S.ramp("#5a150a", "#9c2a10", "#d1521c", "#ee8a2c", "#fbbd4c", "#ffe58c", "#fff8d8")
  local img = Image(w*n, h, ColorMode.RGB)
  for f = 0, n-1 do for y = 0, h-1 do for x = 0, w-1 do
    local up = (h-1-y)/h; local t = f/n
    -- two waves of noise that rise; the second one closes the loop
    local function v(o) local q = (t+o) % 1; return S.fbm(x/6.5 + o*40, y/11 + q*5.2, 5, 3), 1 - abs(q*2-1) end
    local a, ka = v(0); local b, kb = v(.5); local e = (a*ka + b*kb)/(ka+kb+.001)
    local edge = min(1, x/7)*min(1, (w-1-x)/7)
    local heat = e*1.75 - up*1.32 - .28 + (up < .12 and .2 or 0) - (1-edge)*.42
    if heat > 0 then img:drawPixel(f*w+x, y, R[max(1, min(#R, floor(heat*8.6)+1))]) end
  end end end
  img:saveAs(ROOT .. "/assets/sprites/flames.png")
else
  local w, h = 256, 12; local C = S.canvas(w, h)
  for x = 0, w-1 do local d = 3 + S.fbm((x%256)/9, 2, 3, 3)*5 + (S.hash(floor(x/7), 3, 4) > .72 and 2.4 or 0)
    for y = 0, min(h-1, floor(d)) do C:begin(); C:add(x, y, (S.noise(x/6, y/2, 8)-.5)*.8, y < 1 and -.95 or -.1, .5, y < 1 and .3 or (S.noise(x/11, 1, 9) > .62 and y < 3 and .34 or -.12)); C:finish(FAT, { shadow = 0 }) end end
  local img, nor = Image(w, h, ColorMode.RGB), Image(w, h, ColorMode.RGB); C:render(img, nor, 0, 0, { noline = true })
  img:saveAs(ROOT .. "/assets/sprites/grease.png"); nor:saveAs(ROOT .. "/assets/sprites/grease_n.png")
end
print(SET)
