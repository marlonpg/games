-- set=hands: the arms that reach out of the water (8 frames). set=bier: the empty coffin that six dead soldiers carry.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, rad = math.sin, math.cos, math.pi, math.rad
local FLESH = S.ramp("#0f1514", "#1d2b28", "#334640", "#50685d", "#758c7b", "#a0b19a", "#d0d9bd")
local HABIT = S.ramp("#08090b", "#101316", "#1a1f23", "#262e32", "#364144", "#4d5b5c")
if app.params.set == "hands" then
  S.sheet(ROOT, "hands", 72, 64, 8, 8, 36, 60, function(C, i)
    C.clip = C.oy
    local up = ({ .22, .5, 1, 1.04, 1, .92, .55, .2 })[i+1]; local grab = ({ 0, 0, .4, 1, 1, .8, .3, 0 })[i+1]
    for k = 0, 4 do local q = S.hash(k, 4, 9); local x = -20 + k*10 + q*3; local l = (26 + q*15)*up; local a = -pi/2 + (k-2)*.14 + sin(i*1.4 + k*2)*.1; local b = (k % 2 == 0) and .02 or -.16
      local ex, ey = x + cos(a)*l*.5, sin(a)*l*.5; local hx, hy = ex + cos(a + (2-k)*.1)*l*.5, ey + sin(a + (2-k)*.1)*l*.5
      C:loft({ {x, 0, 4}, {ex, ey, 2.8}, {ex + (hx-ex)*.2, ey + (hy-ey)*.2, 2.6} }, HABIT, { bias = b, tear = .4, seed = k }); C:limb(ex, ey, hx, hy, 1.7, 1.3, FLESH, { bias = b }); C:ball(hx, hy, 2.3, 2.1, FLESH, { bias = b + .05 })
      for f = -2, 2 do local r = -pi/2 + f*(.42 - grab*.14) + (2-k)*.12; local mx, my = hx + cos(r)*4, hy + sin(r)*4; C:limb(hx, hy, mx, my, .9, .8, FLESH, { bias = b + .08 }); C:limb(mx, my, mx + cos(r + (f < 0 and 1 or -1)*grab*1.5)*3.4, my + sin(r + (f < 0 and 1 or -1)*grab*1.5)*3.4 + grab, .8, .5, FLESH, { bias = b + .14 }) end end
  end, {})
else
  S.sheet(ROOT, "bier", 300, 40, 1, 1, 150, 30, function(C)
    C:limb(-140, 2, 140, 2, 1.6, 1.6, S.WOOD, { bias = -.04, tex = function(t, s) return .1*sin(t*90+s) end })
    C:loft({ {-104, -8, 8}, {-62, -9, 11}, {92, -8, 8.4} }, S.WOOD, { curve = .6, bias = -.02, tex = function(u, v) return (math.abs(u+.34) < .06 and -.26 or 0) + (S.fbm(v*36, u*2, 5, 2)-.5)*.36 end })
    for _, x in ipairs({ -90, -40, 20, 74 }) do C:limb(x, -19, x, 3, 1.3, 1.3, S.IRON, { bias = .04 }); C:ball(x, -1, 2, 2, S.IRON, { bias = .14 }) end
    C:rows(-68, -14, { "...gg...", "..gggg..", "..gggg..", ".gggggg.", "gggggggg", "...gg..." }, { g = { S.GOLD, .5 } })
    for k = 0, 8 do local x = -96 + k*22 + S.hash(k, 2, 4)*8; C:limb(x, -1, x + 1, 5 + S.hash(k, 3, 4)*7, .9, .3, S.ramp("#0b110d", "#152019", "#223326", "#354a34", "#4f6545")) end
  end, {})
end
print(app.params.set)
