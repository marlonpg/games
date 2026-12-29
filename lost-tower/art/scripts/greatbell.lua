-- The great bell of the drowned monks, in nine positions. It hangs from the beam that level.lua paints ("beams").
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs = math.sin, math.cos, math.pi, math.max, math.min, math.abs
local BRONZE = S.ramp("#0c1110", "#1a2521", "#2f3f36", "#4c5a46", "#757856", "#a39d6c", "#d6cc97")
local LIME = S.ramp("#4c5850", "#6d786c", "#8f9c8e", "#b4bdab", "#d8dccb")
local function draw(C, i)
  local a = pi/2 - (i-4)/4*.3 -- it hangs down and swings
  local c = a + (i-4)/4*.22
  local function P(f, s) return cos(a)*f - sin(a)*s, sin(a)*f + cos(a)*s end
  local x0, y0 = P(4, -9); local x1, y1 = P(64, -9); C:limb(x0, y0, x1, y1, 1.6, 1.6, S.IRON); x0, y0 = P(4, 9); x1, y1 = P(64, 9); C:limb(x0, y0, x1, y1, 1.6, 1.6, S.IRON)
  x0, y0 = P(62, -13); x1, y1 = P(62, 13); C:limb(x0, y0, x1, y1, 3.4, 3.4, S.WOOD, { bias = .04 })
  local kx, ky = cos(c)*108, sin(c)*108; x0, y0 = P(80, 0); C:limb(x0, y0, kx, ky, 1.4, 1.6, S.IRON); C:ball(kx, ky + 3, 4.6, 5, S.IRON, { bias = .06 }) -- the clapper
  C:blade(0, 0, a, 66, 110, function(f) local k = (f-66)/44; local w = k < .12 and 8 + sin(k/.12*pi/2)*5 or (k < .78 and 13 + (k-.12)^2*7 or 16 + (k-.78)*34); return -w, w end,
    function(f, k, s) local e = (k-.5)*2; local v = (f-66)/44
      return e*.95, ((v > .9) and .14 or 0) + ((abs(v-.2) < .02 or abs(v-.3) < .02 or abs(v-.8) < .022) and -.26 or 0) + ((abs(v-.55) < .1 and abs(sin(s*.5)) < .3) and -.16 or 0) + (S.fbm(s/4+9, f/5, 5, 3)-.5)*.42 end, BRONZE)
  for k = 0, 4 do local s = -10 + k*5.2; local l = 6 + S.hash(k, 2, 7)*20; local ax, ay = P(74 + S.hash(k, 1, 3)*12, s); local bx, by = P(74 + S.hash(k, 1, 3)*12 + l, s*1.1); C:limb(ax, ay, bx, by, .9, .4, LIME, { bias = -.1 }) end
end
S.sheet(ROOT, "greatbell", 140, 126, 9, 9, 70, 6, draw, {})
print("greatbell")
