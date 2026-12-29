-- The fire of the Death King: flame (runs along the floor), pillar (falls out of the burning sky), rift (what his sword leaves open in the roof),
-- shade (what he becomes when he sinks into the dark).   kingfire
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local rgba = app.pixelColor.rgba
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }
local function hex(...) local r = {}; for i, h in ipairs({ ... }) do r[i] = rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end; return r end
local FIRE = hex("3a0a0a", "6e180c", "a9300e", "e05a14", "fb9428", "ffc95a", "fff3b4")
local DARK = hex("030204", "08060a", "0f0b12", "18121b", "241a26", "3a2030")
local STONE = hex("0a090f", "14131c", "201f2b", "2f2c3b", "413c4d", "575060")
local function pick(r, x, y, v) return r[max(1, min(#r, floor(v + (BAYER[(y%4)*4 + x%4] + .5)/16*.8 + .1)))] end
local function sheet(name, w, h, n, f) local img = Image(w*n, h, ColorMode.RGB)
  for i = 0, n-1 do for y = 0, h-1 do for x = 0, w-1 do local c = f(x, y, i, i/n); if c then img:drawPixel(i*w + x, y, c) end end end end
  img:saveAs(ROOT .. "/assets/sprites/" .. name .. ".png"); local s = Sprite(img.width, img.height); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. name .. ".aseprite"); print(name) end
local function loop(x, y, t, s, o) -- noise that rises and comes back to its start
  return S.fbm(x, y + t*o, s, 4)*(1-t) + S.fbm(x, y + (t-1)*o, s, 4)*t end
-- a wave of fire, it leans back while it runs to the right
sheet("king_flame", 112, 88, 6, function(x, y, i, t)
  local u = (112-26-x)/70; local up = (87-y)/84; if up < 0 then return end
  local lean = x + up*26; u = (90-lean)/66; if u < -.25 or u > .999 then return end
  local high = (u < 0 and 1 + u*4 or (1-u)^.8)*(.72 + .55*S.fbm(lean/13, t*6, 3, 3)); local n = loop(lean/11, y/17, t, 5, 4.4)
  local v = (high - up)*4.6 + (n-.5)*5.2; if v < .55 or n < up*.36 then return end; return pick(FIRE, x, y, v*1.55 + .4) end)
-- a pillar from the floor to the sky
sheet("king_pillar", 104, 300, 6, function(x, y, i, t)
  local d = abs(x-52 + (S.fbm(y/34, t*5, 9, 3)-.5)*15*(1-(y/300)^3)); local foot = max(0, (y-248)/52); local wide = 25 + foot^2*24 + sin(y/19 - t*2*pi)*3; local n = loop(x/12, y/26, t, 11, 5.2)
  local v = (1 - d/wide)*5.2 + (n-.5)*5; if v < .6 then return end; return pick(FIRE, x, y, v*1.35 + .5) end)
-- the roof is split: broken slabs, and fire deep in it
sheet("king_rift", 112, 72, 6, function(x, y, i, t)
  local e = 27 + (S.fbm(floor(y/5)*3, x > 56 and 1 or 2, 21, 2)-.5)*13; local d = abs(x-56); local yy = y - 34 -- 34 = the floor
  if yy >= 0 then local w = e*(1 - (yy/38)^1.6); if d < w then local n = loop(x/9, y/9, t, 31, 3); local v = 1 + yy/38*4.4 + (n-.5)*4 - (1-d/w < .16 and 1.6 or 0); return pick(FIRE, x, y, max(1, v)) elseif d < w + 5 then return pick(STONE, x, y, 3.4 + (S.fbm(x/3, y/3, 8, 2)-.5)*4 - yy*.06) end; return end
  if d > e-3 and d < e+13 then local h = 9*(1 - abs(d-e-5)/9)*(.4 + S.fbm(floor(x/6), 3, 4, 2)*1.4); if -yy < h then return pick(STONE, x, y, 4.6 + (x < 56 and .8 or -.6) + (S.fbm(x/3, y/3, 9, 2)-.5)*3) end end -- slabs that stand up
  if d < e then local n = loop(x/8, y/13, t, 41, 3.6); local v = (1 + yy/26*(.8 + .5*d/e))*3.4 + (n-.5)*6; if v > 1.4 and n > .42 then return pick(FIRE, x, y, v*1.1) end end end)
-- a pool of darkness with arms
sheet("king_shade", 200, 72, 6, function(x, y, i, t)
  local d = (x-100)/92; local up = 60-y; local n = loop(x/13, y/12, t, 51, 3.6); local a = 1 - d*d; if a <= 0 then return end
  if up < 0 then if -up < 9*sqrt(a) then return pick(DARK, x, y, 1.6 + (n-.5)*3) end; return end
  local h = a^1.2*(20 + 46*S.fbm(x/9, t*4, 53, 3)); local v = (1 - up/h)*3.6 + (n-.5)*5; if v < .5 or n < .36 + up/h*.16 then return end; return pick(DARK, x, y, 5.2 - v) end)
