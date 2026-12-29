-- The eggs of the Brood Widow and the shock wave: --script-param kind=egg|wave. She herself comes from art/blender/widow.py
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local KIND = app.params.kind
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local VEIL = S.ramp("#1a1820", "#2f2b36", "#4a4450", "#6a626a", "#8f8586", "#b5aaa2", "#ddd2c2")
local SAC = S.ramp("#2b2220", "#4c3d36", "#735f50", "#9c856d", "#c2ac8c", "#e2d0ae")

if KIND == "egg" then
  S.sheet(ROOT, "egg", 56, 52, 8, 8, 28, 48, function(C, i)
    C.clip = C.oy
    if i < 6 then local s = sin(i/6*2*pi)
      for _, q in ipairs({ {-13,-3}, {13,-2}, {-8,-26}, {9,-25} }) do C:limb(q[1]*.3, -14, q[1], q[2], .7, .3, VEIL, { bias = -.1 }) end
      C:ball(-6, -7, 7, 6.6, SAC, { bias = -.12 }); C:ball(7, -6, 6, 5.8, SAC, { bias = -.1 })
      C:ball(0, -14 - s*.4, 10 + s*.7, 12.5 - s*.5, SAC, { tex = function(u, v) return .12*sin(u*8 + v*6) + (S.hash(floor(u*9), floor(v*9), 2)-.5)*.12 end })
      C:ball(1.5, -13, 4.2 + s*.6, 5.4, S.BLOOD, { flat = true, glow = .34 + s*.08 }); C:ball(2.4, -14, 1.8, 2.2, S.BLOOD, { flat = true, glow = .6 + s*.2 })
    else
      for k = 0, 8 do local a = pi + k/8*pi; local r = i == 6 and 15 or 11; C:limb(cos(a)*6, -3, cos(a)*r, -2 + sin(a)*(i == 6 and 13 or 6), 2.4, .5, SAC, { bias = -.1 }) end
      C:ball(0, -2, 9, 2.4, S.BLOOD, { bias = -.14 })
    end end, { tags = { {"pulse",0,5}, {"burst",6,7} } })
else
  S.sheet(ROOT, "wave", 48, 40, 6, 6, 24, 36, function(C, i)
    C.clip = C.oy
    local k = i/6
    for j = 0, 6 do local s, q = S.hash(j, i, 3), S.hash(j, 1, 4); local x = -14 + j*4.6; local h = (6 + 15*(j/6)^1.4)*(.75 + .4*sin(k*2*pi + j))
      C:limb(x, 0, x + 4 + s*2, -h, 3.2, .5, S.ramp("#1b1720", "#2f2934", "#4b434d", "#6d6269", "#958788", "#c2b2a6"), { bias = .05 }) end
    for j = 0, 5 do C:ball(-12 + j*5, -1.6, 3.4, 2.4, S.COAT, { bias = -.05 }) end
  end, {})
end
