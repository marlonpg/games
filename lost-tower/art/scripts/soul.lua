-- A lost soul: a small face in drowned light with a tail that waves (6 drawings). It flies to the right.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, floor = math.sin, math.cos, math.pi, math.floor
local LIGHT = S.ramp("#0f4a40", "#1a7d69", "#2fb89a", "#7fe6c8", "#c4f7e2", "#f2fffa")
S.sheet(ROOT, "soul", 40, 24, 6, 6, 28, 12, function(C, i)
  local a = i/6*2*pi
  for k = -1, 1 do local px, py = -2, k*3
    for j = 1, 6 do local t = j/6; local x, y = -2 - t*(20 - math.abs(k)*5), k*3*(1-t*.4) + sin(a + j*.9 + k)*2.6*t; C:limb(px, py, x, y, 2.6*(1-t)+.5, 2.2*(1-t)+.3, LIGHT, { flat = true, glow = .62 - .42*t, shadow = 0 }); px, py = x, y end end
  C:ball(1, 0, 6.4, 6, LIGHT, { flat = true, glow = .6 }); C:ball(2, -.6, 4.8, 4.6, LIGHT, { flat = true, glow = .85 })
  for _, q in ipairs({ {2,-1.6}, {5,-1.2} }) do C:ball(q[1], q[2], 1.2, 1.5, LIGHT, { flat = true, glow = .06 }) end
  C:ball(4, 3, 1.1, 1.1 + .5*sin(a), LIGHT, { flat = true, glow = .06 })
end, { noline = true })
