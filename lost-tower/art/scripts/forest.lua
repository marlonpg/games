-- The dark forest on the right side of the tower, one layer per run:
-- --script-param part=far|mid (shapes in the mist)|near0|near1 (the trees behind the hero, x 2420 to 3400 of the level)|front (black, close to the eye)
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local PART = app.params.part
local BOX = { far = {0, 0, 880, 340}, mid = {0, 0, 1040, 350}, near0 = {2420, 0, 490, 312}, near1 = {2910, 0, 490, 312}, front = {0, 0, 960, 420} }
local X0, Y0, W, H = table.unpack(BOX[PART])
local C = S.canvas(W, H, -X0, -Y0)
local rnd = function(a, b) return S.hash(a, b or 0, 211) end
local BARK = ({
  far = S.ramp("#222a36", "#27303d", "#2c3644", "#323d4c"), mid = S.ramp("#121720", "#171d27", "#1d2430", "#242d3a", "#2c3644"),
  front = S.ramp("#040507", "#06080b", "#090c10", "#0e1218"),
})[PART] or S.ramp("#0a0a0e", "#121217", "#1c1b21", "#29262c", "#393439", "#4d4648", "#665d5b", "#837873")
local LEAF = ({ far = BARK, mid = BARK, front = BARK })[PART] or S.ramp("#07090b", "#0c1012", "#131919", "#1c2421", "#28312a", "#384234", "#4d573f")
local MOSS = ({ far = BARK, mid = BARK, front = BARK })[PART] or S.ramp("#0d0f0e", "#171b16", "#242a1f", "#363d29", "#4d5434", "#6a6e41")
local NEAR = PART:match("^near")

local function limb(x, y, a, l, r, seed, deep) -- a crooked branch that splits
  local px, py, n = x, y, 5
  for i = 1, n do
    a = a + (rnd(seed*7+i, 3)-.5)*1.05
    local nx, ny = px + cos(a)*l/n, py + sin(a)*l/n
    C:limb(px, py, nx, ny, max(.5, r*(1-.17*(i-1))), max(.4, r*(1-.17*i)), BARK, { bias = -.03, tex = NEAR and function(t, s) return .1*sin(s*9 + t*3 + i) end or nil }); px, py = nx, ny
    if deep > 0 and i > 1 and rnd(seed+i, 9) > .25 then limb(px, py, a + (rnd(seed+i, 4) > .5 and 1 or -1)*(.5 + rnd(seed+i, 5)*.8), l*.56, r*(1-.17*i)*.7, seed*3+i, deep-1) end
    if NEAR and i > 2 and rnd(seed+i, 12) > .7 then local len = 6 + rnd(seed+i, 13)*22; for k = 0, len do C:dot(px + sin(k*.3+seed)*1.2, py+k, MOSS, { flat = true, glow = .25 + .3*rnd(floor(k), seed) }) end end -- hanging moss
  end
end
local function tree(x, r, lean, seed, foot) -- trunk with roots; it leaves the picture at the top
  foot = foot or 304
  local pts = {}
  for k = 0, 9 do local t = k/9; local y = foot - t*(foot+16)
    local flare = 1 + 1.25*math.exp(-t*13) + .1*sin(t*9+seed)
    pts[#pts+1] = { x + lean*t*t + 7*sin(t*4.2+seed)*t, y, r*flare*(1-.32*t) } end
  local tex = function(u, v) return .17*sin(u*10 + sin(v*13+seed)*1.7) + (S.fbm(u*4+seed, v*34, 5, 2)-.5)*.34 end
  for i = 1, 5 do -- branches grow from inside the trunk, so they are drawn first
    local t = .3 + rnd(seed+i, 22)*.62; local k = 1 + floor(t*9); local p = pts[min(10, k)]; local s = rnd(seed+i, 23) > .5 and 1 or -1
    limb(p[1], p[2] + 4, s > 0 and -.35 - rnd(seed+i, 24)*.6 or pi + .35 + rnd(seed+i, 24)*.6, r*(4.2 + rnd(seed+i, 25)*3.4), r*.42, seed*11+i, NEAR and 2 or 1) end
  C:loft(pts, BARK, { bias = NEAR and -.05 or 0, curve = .95, tex = tex })
  for i = 1, NEAR and 7 or 4 do local s = i%2 == 0 and 1 or -1; local l = r*(1.3 + rnd(seed+i, 20)*1.5); local y = foot - 3 - rnd(seed+i, 21)*10 -- roots
    C:limb(x + s*r*.9, y-6, x + s*(r+l*.5), foot-3, r*.34, r*.24, BARK, { bias = -.02 }); C:limb(x + s*(r+l*.5), foot-3, x + s*(r+l), foot+1, r*.24, 1, BARK, { bias = -.02 }) end
  if NEAR then
    if rnd(seed, 30) > .55 then local hy = foot - 70 - rnd(seed, 31)*60 -- an old hole in the bark
      for k = 0, 11 do local q = k/11; local w = r*.24*sin(q*pi)^.7; C:limb(x + 2 + sin(q*3+seed)*2 - w, hy + k*1.7, x + 2 + sin(q*3+seed)*2 + w, hy + k*1.7, .9, .9, S.DARK, { shadow = .5 }) end end
    for i = 1, 60 do local y = foot - rnd(seed+i, 32)^2*70; local u = rnd(seed+i, 33)*2-1; C:begin(); for k = 0, 2 do C:add(x + u*r*.95 + k, y + (k == 1 and 1 or 0), u*.6, -.4, .7, 0) end; C:finish(MOSS, { shadow = .3, bias = -.06 }) end
  end
end
local function tuft(x, y, n, rx, ry, seed, b)
  for i = 1, n do local a, q = rnd(i, seed)*2*pi, sqrt(rnd(i, seed+1)); local px, py = x + cos(a)*q*rx, y + sin(a)*q*ry
    C:begin(); for _, o in ipairs(rnd(i, seed+2) > .5 and { {0,0},{1,0},{2,0},{1,1},{0,1} } or { {0,0},{1,0},{1,1},{2,1},{0,-1} }) do C:add(px+o[1], py+o[2], rnd(i, seed+3)-.5, -.4, .7, (b or 0) + (rnd(i, seed+4)-.5)*.3 - (py-y)/ry*.12) end; C:finish(LEAF, { shadow = .4 }) end
end
local function canopy(x0, x1, depth, seed, dens) -- the dark roof of leaves
  C:begin(); for x = x0, x1 do local d = depth*(.35 + 1.1*S.fbm(x/38, seed, 212, 4)) + (S.hash(x//2, seed, 213)-.5)*7
    for y = 0, floor(d) do C:add(x, y, 0, 0, 1, -.42 + (S.hash(x//2, y//2, 214)-.5)*.16 + y/depth*.1) end end; C:finish(LEAF, { shadow = 0 })
  for i = 0, floor((x1-x0)/12) do local x = x0 + i*12 + rnd(i, seed)*9; tuft(x, depth*(.35 + 1.1*S.fbm(x/38, seed, 212, 4)) - 4, dens, 13, 7, seed*50+i, -.06) end
end
local function bush(x, r, seed) C:ball(x, 302, r*1.1, r*.55, LEAF, { bias = -.3 }); tuft(x, 300 - r*.3, floor(r*3.4), r*1.2, r*.55, seed, -.02) end
local function fern(x, y, l, seed) for i = -3, 3 do local a = -pi/2 + i*.34 + (rnd(i, seed)-.5)*.2; local px, py = x, y
  for k = 1, 6 do local nx, ny = px + cos(a)*l/6, py + sin(a)*l/6; C:limb(px, py, nx, ny, .7, .6, LEAF, { bias = .06, shadow = .3 }); if k > 1 then C:limb(nx, ny, nx - 2, ny + 2.4, .6, .4, LEAF, { bias = .02, shadow = 0 }); C:limb(nx, ny, nx + 2, ny + 2.4, .6, .4, LEAF, { bias = .1, shadow = 0 }) end; a = a + i*.09; px, py = nx, ny end end end

if PART == "far" then
  canopy(0, 879, 185, 3, 0)
  for i = 0, 26 do tree(10 + i*33 + rnd(i, 1)*18, 4 + rnd(i, 2)*5, (rnd(i, 3)-.5)*40, i+1, 330) end
elseif PART == "mid" then
  canopy(0, 1039, 62, 5, 10)
  for i = 0, 16 do tree(16 + i*62 + rnd(i, 4)*26, 7 + rnd(i, 5)*7, (rnd(i, 6)-.5)*50, i+40, 332) end
  for i = 0, 30 do local x = i*35 + rnd(i, 7)*20; tuft(x, 326, 26, 26, 14, i+300, 0) end
elseif PART == "front" then
  for _, q in ipairs({ {150, 24, 30, 3}, {640, 30, -40, 8} }) do tree(q[1], q[2], q[3], q[4], 430) end
  for i = 0, 13 do limb(i*74 + rnd(i, 8)*30, -6, pi/2 + (rnd(i, 9)-.5)*1.5, 50 + rnd(i, 10)*60, 4 + rnd(i, 11)*3, i+70, 2) end
else
  canopy(2440, 3400, 44, 9, 26)
  -- trunks. The open place around x 2880 is kept free for things to come.
  local at = { {2462, 11, -14, 1}, {2536, 17, 20, 2}, {2604, 10, -20, 3}, {2672, 21, -16, 4}, {2752, 12, 26, 5}, {2806, 16, -34, 6}, {2978, 19, 30, 7}, {3046, 11, -18, 8}, {3112, 23, 14, 9}, {3186, 13, -26, 10}, {3252, 18, 16, 11}, {3330, 25, -12, 12}, {3392, 20, 10, 13} }
  for i, q in ipairs(at) do if i%2 == 1 then tree(q[1], q[2], q[3], q[4]) end end
  for i, x in ipairs({ 2490, 2572, 2640, 2716, 2782, 3016, 3080, 3152, 3222, 3290 }) do bush(x, 13 + rnd(i, 14)*13, i+90) end
  for i, q in ipairs(at) do if i%2 == 0 then tree(q[1], q[2], q[3], q[4]) end end
  for i = 0, 40 do local x = 2446 + i*23 + rnd(i, 15)*12; if (x < 2830 or x > 2950) or i%3 == 0 then fern(x, 304, 9 + rnd(i, 16)*10, i) end end
  -- a fallen trunk, forgotten graves, pale mushrooms
  C:loft({ {2872, 296, 7}, {2900, 297, 8}, {2946, 299, 6} }, BARK, { bias = -.02, tex = function(u, v) return .14*sin(v*20) + (S.fbm(u*4, v*20, 6, 2)-.5)*.3 end }); C:ball(2871, 296, 4, 6.4, S.ramp("#1a1412", "#2d211c", "#443329", "#614a39"), { bias = .05 })
  local ST = S.ramp("#0f1014", "#1a1c22", "#282b33", "#393d46", "#4e535c", "#686d75", "#868a90")
  for _, q in ipairs({ {2700, 9, 20, .1}, {3142, 8, 17, -.14}, {3164, 9, 23, .05} }) do local x, w, h, a = q[1], q[2], q[3], q[4]
    C:begin(); for y = -h, 0 do for xx = -w, w do local r = w; if y > -h + r or xx*xx + (y+h-r)^2 < r*r then C:add(x + xx - y*a, 304 + y, xx/w*.5, -.2, .8, (S.fbm((x+xx)/5, y/4, 215, 3)-.5)*.4 + (abs(xx) < 1 and y < -h*.35 and y > -h*.85 and -.4 or 0) + (abs(y + h*.68) < 1 and abs(xx) < w*.45 and -.4 or 0)) end end end; C:finish(ST, { bias = -.06 }) end
  local GLOW = S.ramp("#12302f", "#1f5450", "#38837a", "#6dbbab", "#b9ecdc")
  for i, q in ipairs({ {2520, 0}, {2662, 1}, {2822, 2}, {2958, 3}, {3096, 4}, {3238, 5} }) do for k = 0, 4 do local x, h = q[1] + k*4.6 + rnd(i*9+k, 17)*3, 3 + rnd(i*9+k, 18)*5
    x = floor(x); for y = floor(304-h), 303 do C:dot(x, y, GLOW, { flat = true, glow = .3, lit = true }) end
    local w = k%2 == 0 and 2 or 1; for y = 0, w do for xx = -y-(w-1), y+(w-1) do C:dot(x+xx, floor(304-h)-w+y, GLOW, { flat = true, glow = y == 0 and .75 or (xx > 0 and .4 or .58), lit = true }) end end end end
  -- thorns close the path, for now
  local TH = S.ramp("#08070a", "#120f12", "#1f191b", "#302625", "#473732", "#655046")
  for i = 0, 34 do local x, y = 3318 + rnd(i, 40)*84, 304; local a = -pi/2 + (rnd(i, 41)-.5)*1.4; local px, py = x, y
    for k = 1, 16 do a = a + (rnd(i, 42) > .5 and 1 or -1)*(.1 + rnd(i*20+k, 43)*.34); local nx, ny = max(3312, px + cos(a)*7), min(303, py + sin(a)*7); C:limb(px, py, nx, ny, 2.4 - k*.1, 2.3 - k*.1, TH, { bias = .02 })
      if k%2 == 0 then C:limb(nx, ny, nx + cos(a+1.5)*5, ny + sin(a+1.5)*5, 1, .3, TH, { bias = .16 }) end; px, py = nx, ny end end
end

local img, nor, lit = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
C:render(img, nor, 0, 0, { noline = not NEAR, dither = NEAR and .2 or .5, lit = lit })
if PART == "far" or PART == "mid" then -- the feet of the trees are lost in the mist
  local pc = app.pixelColor
  for y = 215, H-1 do local a = floor(max(0, 1 - (y-215)/115)*14 + .5)/14; for x = 0, W-1 do local c = img:getPixel(x, y)
    if pc.rgbaA(c) > 0 then img:drawPixel(x, y, pc.rgba(pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c), floor(a*255))) end end end end
local out = "forest_" .. PART
img:saveAs(ROOT .. "/assets/sprites/" .. out .. ".png")
if NEAR then nor:saveAs(ROOT .. "/assets/sprites/" .. out .. "_n.png"); lit:saveAs(ROOT .. "/assets/sprites/" .. out .. "_lit.png") end
local s = Sprite(W, H); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. out .. ".aseprite")
print(out)
