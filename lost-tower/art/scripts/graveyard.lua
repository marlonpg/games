-- Floor 100, what one sees from the roof of the tower: the sky, and the clouds far below. The roof itself comes from Blender (art/blender/floor100_wall.py).
--   graveyard:part=sky | burning | clouds
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local PART, G = app.params.part, 304
local rnd = function(i, s) return S.hash(floor(i), floor(s or 0), 77) end
local rgba = app.pixelColor.rgba
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }
local function step(x, y, v) return floor(v + (BAYER[(y%4)*4 + x%4] + .5)/16*.8 + .1) end
local function hex(...) local r = {}; for i, h in ipairs({ ... }) do r[i] = rgba(tonumber(h:sub(1,2),16), tonumber(h:sub(3,4),16), tonumber(h:sub(5,6),16), 255) end; return r end
local function save(img, name, nor)
  img:saveAs(ROOT .. "/assets/sprites/" .. name .. ".png"); if nor then nor:saveAs(ROOT .. "/assets/sprites/" .. name .. "_n.png") end
  local s = Sprite(img.width, img.height); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. name .. ".aseprite"); print(name) end


local function lerp(a, b, k) return a + (b-a)*k end
if PART == "sky" or PART == "burning" then
  -- burning: what it becomes when he puts on his crown again. The moon goes black, and the storm turns round it
  local BURN = PART == "burning"
  local W, H = 960, 360; local img = Image(W, H, ColorMode.RGB)
  local SKY = BURN and hex("0a070d", "110b12", "1a0f17", "26131a", "34181d", "451d1f", "582421", "6e2d23") or hex("080a13", "0c0f1b", "121625", "191d2f", "222539", "2d2e45", "3a3850", "494359")
  local CL = BURN and hex("120c12", "1f1218", "331a1e", "532220", "812f20", "b84a22", "e6782c", "ffb64c") or hex("12131f", "1a1a28", "272431", "38303c", "533d45", "7a4c48", "a5614a", "cf8353")
  local MOON = hex("5a1f22", "7c2b25", "a03c29", "c2502f", "db6a38", "ee8646", "f8a35c")
  local mx, my, mr = 470, 104, 62
  for y = 0, H-1 do for x = 0, W-1 do
    local dx, dy = x-mx, y-my; local d = sqrt(dx*dx + dy*dy); local glow = max(0, 1 - (d-mr)/(BURN and 330 or 230)); local c
    local v = 1 + y/H*5.2 + (S.fbm(x/90, y/40, 3, 3)-.5)*2 + (BURN and glow^2*2.4 or 0); c = SKY[max(1, min(8, step(x, y, v)))]
    if not BURN and S.hash(x, y, 9) > .9982 and y < 230 then local q = 120 + floor(S.hash(x, y, 4)*110); c = rgba(q, q, min(255, q+22), 255) end
    if BURN then
      local a = math.atan(dy*1.75, dx); local e = sqrt(dx*dx + dy*dy*3.06); local sw = a + 210/(e+46)*1.9 -- arms of the storm
      local arm = .5 + .5*sin(sw*3 + S.fbm(x/70, y/40, 6, 3)*5); local n = S.fbm(cos(sw)*2.6 + 9, sin(sw)*2.6 + 9 + e/260, 5, 4)*.5 + S.fbm(cos(sw)*9 + 30, sin(sw)*9 + 30 + e/120, 25, 3)*.36 + S.fbm(x/40, y/15, 15, 3)*.14
      local t = (n - .47 + arm*.2 - max(0, (e-430)/1900))*7; if e > mr*1.12 and t > 0 then t = min(1, t); local lit = glow^1.5*7.4*(1 - t*.5)*(.2 + 1.15*arm) + (S.fbm(x/15, y/8, 8, 3)-.5)*3; c = CL[max(1, min(8, step(x, y, 1.1 + lit)))] end
      if d < mr then c = rgba(6, 3, 6, 255); if d > mr-3 then local w = S.fbm(a*5+20, 1, 4, 2); if w > .42 then c = CL[6] end end
      elseif d < mr + 34 then local ray = S.fbm(a*7+30, d/26, 12, 3); local k = 8.8 - (d-mr)*(.16 + .34*(1-ray)) - (ray < .36 and 1.6 or 0); if k > 3.2 then c = CL[max(1, min(8, step(x, y, k)))] end end
    else
      if d < mr then local f = S.fbm(x/17, y/15, 21, 4); local m = 5.6 - (dx/mr*.9 + dy/mr*1.1) - max(0, .52-f)*9 + max(0, f-.62)*4 - max(0, d/mr-.86)*5; c = MOON[max(1, min(7, step(x, y, m)))] end
      local n = S.fbm(x/110 + y/160, y/21, 5, 5); local band = .53 + abs(y-150)/900 - (y > 60 and y < 250 and .03 or 0)
      if n > band then local t = min(1, (n-band)*9); local lit = glow^2*6*(1 - t*.55) + (S.fbm(x/14, y/9, 8, 3)-.5)*2.4; if not (d < mr and t < .22) then c = CL[max(1, min(8, step(x, y, 1.4 + lit)))] end end
    end
    img:drawPixel(x, y, c) end end
  save(img, PART == "sky" and "floor100_sky" or "floor100_burning")
elseif PART == "clouds" then -- a sea of them, and the few things in the world that are as high as this
  local W, H = 1300, 360; local img = Image(W, H, ColorMode.RGB); local ROCK = hex("0e101b", "141725", "1b1f30", "242a3d", "30374b"); local SEA = hex("10131f", "171b2a", "20253a", "2c324a", "3b415a", "4e526b", "68677d", "86808f")
  for i = 0, 8 do local x0, top, w = 40 + i*150 + rnd(i, 1)*80, 158 + rnd(i, 2)*56, 60 + rnd(i, 3)*90 -- mountains, so far below
    for x = floor(x0-w), floor(x0+w) do if x >= 0 and x < W then local u = abs(x-x0)/w; local y0 = top + u^1.15*110 + (S.fbm(x/11, i, 3, 4)-.5)*34; for y = floor(y0), H-1 do local f = S.fbm(x/8 + y/22, y/15, 7+i, 4); img:drawPixel(x, y, ROCK[max(1, min(5, step(x, y, 2.1 + (x < x0 and .9 or -.6) + (f-.5)*3.4)))]) end end end end
  for l = 0, 4 do local y0 = 236 + l*22 -- one bank before the other
    for x = 0, W-1 do local puff = 0; for o = 0, 2 do local s = (54 - l*3)/(o*1.4+1); local q = (x + rnd(l, o)*200)/s; local c = floor(q); for d_ = -1, 1 do local h = rnd((c+d_) % 400, l*7+o); local u = (q - c - d_ - .5)/.86; if abs(u) < 1 then puff = max(puff, sqrt(1-u*u)*(9 + h*20)/(o*.6+1)) end end end
      local edge = y0 - puff + (S.fbm(x/4, l, 5, 2)-.5)*3
      for y = max(0, floor(edge)), H-1 do local k = (y-edge); local v = 6.6 - l*.5 - k*(.20 - l*.01) + (S.fbm(x/13, y/7, 40+l, 3)-.5)*3.2; img:drawPixel(x, y, SEA[max(1, min(8, step(x, y, max(v, 2.4 - l*.2))))]) end end end
  save(img, "floor100_clouds")
end
