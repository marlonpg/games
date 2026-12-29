-- What Mother Gristle throws, shakes down and breathes: cook_things.png (cleaver, ham, two pieces of a ham) and breath.png (6 drawings).
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, floor = math.sin, math.cos, math.pi, math.max, math.min, math.floor
local GORE = S.ramp("#14060a", "#2a0a0d", "#451012", "#65201c", "#87392c", "#ab5a40")
local MEAT = S.ramp("#1c0a0a", "#3a1513", "#5e241d", "#86392c", "#ad5c44", "#cf8a66")
local FAT = S.ramp("#4a3524", "#765739", "#a27f55", "#c8a677", "#e6cda0", "#f7ebcb")
local FIRE = S.ramp("#7a1f0c", "#b8381a", "#e8782a", "#f7a83c", "#fdd467", "#fff6cc")
S.sheet(ROOT, "cook_things", 72, 72, 4, 4, 36, 36, function(C, i)
  if i == 0 then
    C:limb(-31, 0, -14, 0, 2.2, 2.2, S.WOOD, {}); C:ball(-31, 0, 2.8, 2.8, S.IRON, {})
    C:blade(-14, 0, 0, 0, 46, function(f) return -8 + max(0, f-42)*.5, 15 + sin(f/46*pi)*3 - max(0, 5-f)*2 end, function(f, k, s) local e = S.fbm(f*.3, s*.5, 4, 2); return k*.9-.4, (k > .88 and .34 or -.04) + (e > .6 and -.2 or 0) end, S.STEEL, { bias = .04 })
    C:blade(-14, 0, 0, 5, 40, function(f) return -2 + sin(f*1.3)*4, 14 end, function() return .3, 0 end, GORE, {}); C:ball(25, -3, 2.4, 2.4, S.DARK, { flat = true })
  elseif i == 1 then -- a ham on a piece of rope
    C:limb(0, -34, 0, -22, 1, 1, S.WOOD, {}); C:limb(0, -24, 0, -12, 2.6, 3, S.BONE, {})
    C:loft({ {0, -14, 4.4}, {1, -4, 9}, {1, 7, 12}, {0, 17, 9.4}, {0, 22, 3} }, MEAT, { bias = .02, tex = function(u, v) return (S.fbm(u*3, v*7, 4, 3)-.5)*.6 end }); C:loft({ {-4, -9, 2.4}, {-7, 4, 3.4}, {-6, 14, 2.6} }, FAT, { bias = -.08 })
    for k = 0, 2 do local y = -5 + k*9; C:limb(-9 - (k==1 and 2 or 0), y, 11 + (k==1 and 1 or 0), y+2, .9, .9, S.WOOD, { bias = .1 }) end
  else local q = i == 2 and 1 or -1
    C:ball(q*4, 24, 11, 7, MEAT, { tex = function(u, v) return (S.fbm(u*3+i, v*4, 4, 3)-.5)*.6 end }); C:ball(q*7, 22, 5, 3.6, FAT, { bias = -.04 }); C:limb(q*-8, 25, q*-16, 18, 2.4, 2, S.BONE, {}); C:ball(q*-17, 17, 3, 2.8, S.BONE, {}) end
end, {})
-- out of her mouth, down to the floor and along it. (0,0) is the mouth
S.sheet(ROOT, "breath", 176, 112, 6, 6, 8, 16, function(C, i)
  local a = i/6*2*pi
  local function way(t) if t < .34 then local q = t/.34; return q*34, q*q*66 end; local q = (t-.34)/.66; return 34 + q*124, 66 + 10*q end
  for layer = 1, 3 do for k = 0, 30 do
    local t = k/30; local x, y = way(t); local h = S.hash(k, (i + layer*2) % 6, 5); local r = (3 + 13*min(1, t*1.7)) * (1 - max(0, t-.8)*2.6) * ({ 1, .72, .42 })[layer]
    y = y + sin(a + k*.8 + layer)*3 - (h > .5 and t > .3 and h*13/layer or 0); C:ball(x + (h-.5)*7, min(y, 82 - r*.5), max(1, r*(.8+.4*h)), max(1, r*(.8+.5*h)), FIRE, { flat = true, glow = ({ .3, .58, .95 })[layer] - t*.12 }) end end
  for k = 0, 16 do local h, q = S.hash(k, i, 3), S.hash(k, i, 8); local x = 26 + h*136; local y = 60 - q*44*(.4+.6*sin(h*pi)); C:limb(x, y, x + 3, y - 4*q, 1.2, .5, FIRE, { flat = true, glow = .5 + .4*q }) end
end, { noline = true })
