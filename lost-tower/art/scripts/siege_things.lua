-- What flies and rolls in the Broken Barracks: siege_things.png. 0-2 a keg (the fuse gets shorter), 3 a bolt, 4-6 the Captain's head
-- (quiet, open mouth, eyes shut), 7 a splinter of a keg. And pike.png: the pike he plants, with a torn flag.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local PALE = S.ramp("#1a1716", "#39312e", "#5f544e", "#8a7b70", "#b3a392", "#d6c8b4", "#efe5d2")
local HAIR = S.ramp("#0d0c0f", "#1c1a1f", "#302c32", "#4a444a", "#6b6365", "#948a86")
local GORE = S.ramp("#1c070a", "#3a0d10", "#611a19", "#8a2c24", "#b04a38")
local EMBER = S.ramp("#7a1f0c", "#c2491f", "#e8782a", "#f7a83c", "#fff0b0")
S.sheet(ROOT, "siege_things", 64, 64, 8, 8, 32, 32, function(C, i)
  if i < 3 then
    C:loft({ {0, -13, 8}, {0, 0, 10.6}, {0, 13, 8.4} }, S.WOOD, { bias = .06, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.36 or (abs(sin(u*8)) < .16 and -.14 or 0) end }); C:loft({ {-7, -13, 2}, {7, -13, 2} }, S.WOOD, { bias = .16 })
    C:rows(-3, -4, { "g....g", ".g..g.", "..gg..", "..gg..", ".g..g.", "g....g" }, { g = { S.BLOOD, .55 } })
    local l = 9 - i*3.4; C:limb(0, -14, 1, -14 - l*.5, .8, .8, S.LINEN, {}); C:limb(1, -14 - l*.5, 3, -14 - l, .8, .7, S.LINEN, {})
  elseif i == 3 then C:limb(-14, 0, 8, 0, 1, .9, S.WOOD, { bias = .16 }); C:blade(0, 0, 0, 7, 15, function(f) local w = f < 9 and 2.6 or 2.6*(1-(f-9)/6); return -w, w end, function(f, k) return k < .5 and -.5 or .5, .1 end, S.STEEL, {}); for q = 0, 2 do for _, s in ipairs({ -1, 1 }) do C:limb(-13 + q*2, 0, -16 + q*2, s*3.4, .7, .5, q == 1 and S.BLOOD or S.LINEN, { bias = .06 }) end end
  elseif i < 7 then local open = i == 5 and 1 or 0 -- a proud old face with a moustache, grey hair, a cut neck
    for k = 0, 8 do local a = pi*.62 + k*.12; C:limb(-3, -4, -8 + cos(a)*(9 + k%3*3), -4 + sin(a)*(6 + k%2*3) - 3, 2.6, .6, HAIR, { bias = -.04 + (k%2)*.08 }) end
    C:ball(-1, 9, 5, 4, GORE, { bias = .02 }); C:ball(0, 7 + open*2, 7, 6, PALE, { bias = -.06 }); C:ball(0, -1, 9.4, 10, PALE, { tex = function(u, v) return (S.fbm(u*3+5, v*3, 6, 2)-.5)*.34 - (v > .1 and u > .2 and u < .7 and .12 or 0) end })
    C:limb(7, -1, 11, 2.6, 1.8, 1.6, PALE, { bias = .12 }); C:ball(-3, -8, 9, 6.4, HAIR, { bias = .04, tex = function(u, v) return sin(u*12 + v*5)*.14 end }); C:limb(1, -5, 8, -4, 1.2, 1, HAIR, { bias = .1 })
    C:ball(5, -1.4, 2.6, 2.2, S.DARK, {}); if i ~= 6 then C:ball(5.4, -1.4, 1.3, 1.3, EMBER, { flat = true, glow = .95 }) else C:limb(3, -1, 7.4, -1, .8, .8, PALE, { bias = .1 }) end
    C:ball(5, 7 + open*2, 3.2, .9 + open*3, S.DARK, {}); C:limb(8, 4, 2, 6.4, 1.6, 1.2, HAIR, { bias = .16 }); C:limb(8, 4, 11, 7, 1.4, .5, HAIR, { bias = .16 }); if open == 1 then for q = 0, 2 do C:dot(3 + q*2, 6.4, S.BONE, { flat = true, glow = .8 }) end end
    C:ball(-3, 1, 2, 3, PALE, { bias = -.04 }); for k = 0, 2 do C:limb(-4 + k*3, 12, -5 + k*3, 15 + k%2*3, 1, .5, GORE, { bias = .1 }) end
  else C:blade(0, 0, 0, -9, 9, function(f) return -2.6, 2.4 - abs(f)*.1 end, function(f, k) return (k-.5), 0 end, S.WOOD, { bias = .06 }) end
end, {})
S.sheet(ROOT, "pike", 64, 128, 4, 4, 24, 122, function(C, i)
  local w = sin(i/4*2*pi)
  C:limb(0, 0, 0, -92, 1.8, 1.6, S.WOOD, { bias = .06, tex = function(t) return .1*sin(t*60) end }); C:limb(0, -92, 0, -106, 2, .4, S.STEEL, {}); for k = 0, 6 do C:ball(-9 + k*3, 0, 3 + (k%2)*1.4, 2.4, S.IRON, { bias = -.1 }) end
  C:loft({ {1, -70, 4}, {13 + w, -64 + w, 7}, {25 + w*2, -58 - w, 6.4} }, S.CAPE, { fold = { 2.4, .5, i*1.57 }, tear = .4, seed = 3, bias = .04 }); C:limb(1, -84, 1, -76, 1.8, .8, GORE, { bias = .1 })
end, {})
