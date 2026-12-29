-- The yellow dust of the gardens, 12 pictures that run in a circle. view/garden_view.gd lays them over each other.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.sqrt
local DUST = S.ramp("#3a2a12", "#5c451e", "#80632c", "#a3823e", "#c4a558", "#e0c880", "#f4e6b0")
local BAYER = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }
S.sheet(ROOT, "dust", 160, 104, 12, 6, 80, 92, function(C, i)
  local a = i/12*2*pi; local levels = {}
  for y = -90, 10 do for x = -78, 78 do
    local d = sqrt((x/74)^2 + ((y+20)/(y < -20 and 62 or 30))^2)
    if d < 1.06 then
      local wx, wy = x + cos(a)*5 + sin(y*.07 + a)*4, y + sin(a)*4
      local n = S.fbm(wx/21 + cos(a)*.5, wy/14 + sin(a)*.5, 17, 4); local fine = S.fbm(wx/6 + sin(a), wy/5 + cos(a), 18, 2)
      local v = (1 - d)*1.05 + (n - .5)*2.1 + (fine - .5)*.5
      local q = (BAYER[y%4+1][x%4+1] + .5)/16 -- the edge gets thinner, not harder
      if v > .06 + q*.4 then local g = floor(max(0, min(6, 1 + n*5.4 + (-y)/62*1.4 + (fine-.5)*2.4))); levels[g] = levels[g] or {}; table.insert(levels[g], { x, y }) end
    end end end
  for g, l in pairs(levels) do C:begin(); for _, p in ipairs(l) do C:add(p[1], p[2], 0, 0, 1, 0) end; C:finish(DUST, { flat = true, glow = g/6, shadow = 0 }) end
end, { noline = true })
print("dust")
