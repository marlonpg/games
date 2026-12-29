-- Silk: webs on the floor (webs.png: 3 to grow, 2 to stay), flying balls and the silk around the hero (silk.png)
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, floor, max, min, abs = math.sin, math.cos, math.pi, math.floor, math.max, math.min, math.abs
local SILK = S.ramp("#3a3640", "#5d5760", "#878082", "#b0a8a3", "#d6cec2", "#f1ebde")
-- a thread that hangs through between two points
local function thread(C, x0, y0, x1, y1, sag, r, b)
  local n = 7; local px, py = x0, y0
  for i = 1, n do local t = i/n; local x, y = x0+(x1-x0)*t, y0+(y1-y0)*t + sag*4*t*(1-t); C:limb(px, py, x, y, r, r, SILK, { bias = b, shadow = 0 }); px, py = x, y end
end
S.sheet(ROOT, "webs", 104, 40, 5, 5, 52, 30, function(C, i)
  local g = ({ .4, .75, 1, 1, 1 })[i+1]; local RX, RY, N = 47*g, 10.5*g, 13; local still = i == 4 and .6 or 0
  local function at(k, t) local a = k/N*2*pi + .2 + .12*sin(k*2.7); local q = t*(.86 + .22*S.hash(k % N, 1, 4)); return cos(a)*RX*q, sin(a)*RY*q - 1.5 - 5*g*(1-t)^2 end
  for k = 0, N-1 do local x, y = at(k, 1); C:limb(0, -1.5 - 5*g, x, y, .55, .5, SILK, { bias = .02 + .12*S.hash(k, 3, 3), shadow = 0 }) end
  for r = 1, 4 do for k = 0, N-1 do if S.hash(k, r, 8) > .1 then
    local x0, y0 = at(k, r/4.3); local x1, y1 = at(k+1, r/4.3); local mx, my = (x0+x1)/2*.93, (y0+y1)/2*.93 - .2 + still*.4*sin(k)
    C:limb(x0, y0, mx, my, .5, .45, SILK, { bias = -.1 + .05*r, shadow = 0 }); C:limb(mx, my, x1, y1, .45, .5, SILK, { bias = -.1 + .05*r, shadow = 0 }) end end end
  for k = 0, 4 do local h, q = S.hash(k, 1, 7), S.hash(k, 2, 9); local x, y = at(k*2.6, .95); C:limb(x, y, x + (q-.5)*8, y - 7 - 9*q*g, .5, .3, SILK, { bias = -.02, shadow = 0 }) end -- loose threads in the air
  for k = 0, 5 do local x, y = at(k*2.2 + .5, .3 + .6*S.hash(k, 5, 9)); C:ball(x, y, 1.1, .9, SILK, { bias = .18 - still*.2*(k%2) }) end
end, { noline = true, dither = .1 })
S.sheet(ROOT, "silk", 56, 60, 8, 8, 28, 54, function(C, i)
  if i < 4 then -- a ball of silk with threads behind it (it flies to the right)
    local a = i/4*pi*2
    for k = -2, 2 do thread(C, -4, -24 + k*1.6, -18 - 4*S.hash(k+3, i, 2), -24 + k*3.4 + sin(a+k)*2, 1, .5, .05) end
    C:ball(0, -24, 7, 6.4, SILK, { rot = a, tex = function(u, v) return (sin((u+v*.4)*11) > .5 and -.2 or .08) end })
  else -- around him: he pulls (4,5,6), it tears (7)
    local s = ({ 0, 1.4, -1.4, 0 })[i-3]; local torn = i == 7
    for k = 0, 10 do local y = -4 - k*3.9; local h = S.hash(k, 8, 3); local r = 9.5 - abs(k-5)*.35 + (k > 8 and -1.5 or 0); local tilt = (h-.5)*7
      if not torn or k % 3 ~= 1 then local x = s*sin(k*.6)
        local px, py; for j = 0, 10 do local t = j/10*2-1; local qx, qy = x + t*r, y + tilt*t + 2.2*(1-t*t); if px and not (torn and abs(t) < .35) then C:limb(px, py, qx, qy, 1.05, 1.05, SILK, { bias = -.12 + .3*h - max(0, t)*.22, shadow = .8 }) end; px, py = qx, qy end end end
    for k = 0, 5 do local h = S.hash(k, 2, 6); local x = (k-2.5)*3.4 + s; thread(C, x, -44 + h*6, -x*.7, -5 - h*5, 0, .5, .16) end
    for k = -1, 1, 2 do thread(C, k*8, -30, k*(20+s), 1, 3, .5, 0); thread(C, k*8, -14, k*(15-s), 1, 1, .5, 0) end
  end
end, { dither = .15 })
