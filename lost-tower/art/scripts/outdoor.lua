-- Scenery behind everything, one layer per run: --script-param layer=sky|far|mid|fog|clouds|storm
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local rgba = app.pixelColor.rgba
local layer = app.params.layer
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }
local function dith(x, y) return BAYER[(y%4)*4 + x%4]/16 - .5 end
local function pick(r, v) return r[max(1, min(#r, floor(v*#r) + 1))] end
local function save(img, name)
  img:saveAs(ROOT .. "/assets/sprites/" .. name .. ".png")
  local s = Sprite(img.width, img.height); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. name .. ".aseprite")
end

if layer == "sky" then -- dusk under a black sun
  local W, H, UP = 790, 460, 100 -- 100 more rows above, for when the camera looks up
  local img = Image(W, H, ColorMode.RGB)
  local clear = S.ramp("#151a24", "#1d232f", "#27303d", "#323c4b", "#3e4959", "#4c5868", "#5b6777", "#6a7685", "#7a8592")
  local cloud = S.ramp("#0f1219", "#161a22", "#1f242d", "#2a303a", "#383f4a", "#4a515c", "#5f656f", "#777c84")
  local ember = S.ramp("#1c1519", "#35191c", "#57211f", "#833024", "#b2482e", "#d9693f")
  local ring = S.ramp("#45181a", "#8c2a1f", "#cf4626", "#f47a3a", "#ffc37a")
  local mx, my, mr = 424, 92, 42
  for y = -UP, H-UP-1 do for x = 0, W-1 do
    local g = max(0, min(1, (y+20)/300))^1.15
    local dm = sqrt((x+.5-mx)^2 + (y+.5-my)^2)
    local halo = max(0, 1 - (dm-mr)/170)^2.4
    local c
    if dm < mr - 1.5 then c = pick(S.ramp("#07060c", "#0c0a13", "#120e1b"), .3 + (S.fbm(x/12, y/12, 40, 2)-.5)*.8)
    else
      c = pick(clear, g*.86 + halo*.12 + dith(x,y)*.04)
      local n = S.fbm(x/86 + S.noise(x/60, y/26, 9)*.6, y/24, 14, 5)
      local cover = n - .46 + .12*sin(y/30 + 1) - (y > 240 and (y-240)/240 or 0)
      if cover > 0 then
        local up = S.fbm(x/86 + S.noise(x/60, (y-5)/26, 9)*.6, (y-5)/24, 14, 5)
        local lit = (n - up) * 4.6 -- the light comes from the ring and from the horizon
        local v = .12 + g*.5 + halo*.5 + lit*.6 - min(.24, cover*1.4)
        c = pick(cloud, floor((v - halo*.4)*16)/16 + dith(x,y)*.05)
        if halo > .4 + dith(x,y)*.14 then c = pick(ember, (halo-.4)*.95 + .06 + lit*.7 + dith(x,y)*.06) end -- clouds that burn near the ring
      end
      if dm < mr + 6 then -- the burning ring, thicker on the lower right
        local a = math.atan(y-my, x-mx); local th = 1.5 + 1.2*max(0, cos(a - .7)) + (S.noise(a*5+20, 3, 4)-.5)*1.4
        local e = (dm - mr + 1.5)/th
        if e < 1 then c = pick(ring, .98 - e*.34) elseif e < 1.9 then c = pick(ring, .5 - (e-1)*.3) elseif e < 2.8 and (x+y)%2 == 0 then c = ring[1] end
      end
    end
    img:drawPixel(x, y+UP, c)
  end end
  save(img, "bg_sky")

elseif layer == "far" or layer == "mid" then -- mountains and dead aqueducts, each layer drowned in mist at its foot
  local FAR = layer == "far"
  local W, H = FAR and 1210 or 1820, 360
  local C = S.canvas(W, H, 0, 0)
  local r = FAR and S.ramp("#1f2530", "#262c38", "#2d3441", "#363e4b", "#414956", "#4f5763", "#626a74") or S.ramp("#0f1218", "#151921", "#1b2029", "#232934", "#2d3440", "#3a424e", "#4e5661")
  local h = {}
  local function put(x, y) x, y = floor(x), floor(y); if x >= 0 and x < W and y >= 0 and y < H then h[y*W+x] = true end end
  local function col(x, y) for yy = max(0, floor(y)), H-1 do put(x, yy) end end
  local function castle(x, w, y, spire) for xx = x, x+w-1 do local yy = y; if spire then yy = y + abs(xx-x-w/2)*3 elseif (xx-x)//3%2 == 0 then yy = y+3 end; col(xx, yy) end end
  local arches = {}
  local function aqueduct(x0, x1, ya, yb, pitch, hw, gone) -- a row of arches; gone: pieces that fell
    for x = x0, x1 do local k = (x-x0)/(x1-x0); local t = ya + (yb-ya)*k + ((x//4)%2 == 0 and 0 or 2)
      local lost = 0; for _, g in ipairs(gone or {}) do if x > g[1] and x < g[2] then lost = g[3]*min(1, min(x-g[1], g[2]-x)/9 + S.hash(x//5, 5, 6)*.3) end end
      for y = floor(t+lost), H-1 do
        local a = x0 + (floor((x-x0)/pitch)+.5)*pitch; local dx = abs(x+.5-a); local top = ya + (yb-ya)*(a-x0)/(x1-x0) + 13
        if not (dx < hw and (y > top+hw or dx*dx + (y-top-hw)^2 < hw*hw)) then put(x, y) end end end end
  if FAR then
    for x = 0, W-1 do col(x, 238 - 92*math.exp(-((x-255)/92)^2) - 40*math.exp(-((x-90)/60)^2) - 60*math.exp(-((x-640)/120)^2) - 16*S.fbm(x/26, 1, 3, 4)) end
    for _, t in ipairs({ {596,16,150},{610,12,122},{622,20,140},{640,12,94,true},{650,22,118},{672,12,76,true},{682,18,112},{700,12,96,true},{712,24,132},{738,14,150} }) do castle(t[1], t[2], t[3], t[4]) end
    aqueduct(300, 560, 176, 158, 32, 11, { {404,430,70} })
  else
    for x = 0, W-1 do col(x, 292 - 60*math.exp(-((x-930)/170)^2) - 34*math.exp(-((x-60)/120)^2) - 22*S.fbm(x/40, 3, 5, 4)) end
    aqueduct(480, 900, 196, 116, 44, 15, { {560,602,120} }); castle(880, 34, 74); castle(892, 10, 52)
    aqueduct(60, 300, 214, 206, 46, 16, { {196,262,120} }); castle(118, 26, 168)
  end
  for k in pairs(h) do
    local x, y = k % W, k // W
    local row = y // 5; local cl = (x + (row%2)*4) // 9; local q = S.hash(cl, row, 3)
    local ex = (h[k+1] and 0 or .8) - (h[k-1] and 0 or .5); local ey = h[k-W] and 0 or -.8
    local n = (S.fbm(x/15, y/12, 31, 3)-.5)*.34 + (q-.5)*(FAR and .1 or .16) - (y%5 == 0 and q > .4 and .07 or 0)
    C.R[k], C.X[k], C.Y[k], C.Z[k], C.B[k] = r, 0, 0, 1, (FAR and -.16 or -.2) + n + (ex > 0 and .24 or 0) + (ey < 0 and .16 or 0) - (h[k-1] and 0 or .08)
  end
  local img, nor = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
  C:render(img, nor, 0, 0, { noline = true, dither = .12 })
  local mist = FAR and S.ramp("#3a4555", "#475364", "#566274", "#677385") or S.ramp("#28313e", "#34404f", "#425061", "#526073")
  for y = 0, H-1 do for x = 0, W-1 do if h[y*W+x] then
    local d = (y - (FAR and 168 or 196) + 34*(S.fbm(x/60, y/30, 12, 3)-.5))/(FAR and 100 or 120)
    local v = d + dith(x, y)*.22
    if v > .24 then img:drawPixel(x, y, mist[max(1, min(4, floor(v*4.4)))]) end end end end
  if FAR then for i = 1, 22 do local x, y = 612 + floor(S.hash(i,1,5)*120), 156 + floor(S.hash(i,2,5)*26)
    for k = 0, floor(S.hash(i,3,5)*3) do img:drawPixel(x, y-k, S.FIRE[min(4, 1+k)]) end end end
  save(img, "bg_" .. layer)

elseif layer == "storm" then -- the heavy clouds that hide the top of the tower: closed above, torn below, repeats sideways
  local W, H = 640, 400
  local img = Image(W, H, ColorMode.RGB)
  local r = S.ramp("#0b0d12", "#10131a", "#161a23", "#1d232e", "#262e3a", "#323c4a", "#435060", "#5a6b7b", "#788c9a")
  local function n1(x, y, s, wrap) -- smooth noise that repeats after "wrap" steps
    local xi, yi = floor(x), floor(y); local fx, fy = x-xi, y-yi; fx, fy = fx*fx*(3-2*fx), fy*fy*(3-2*fy)
    local a, b, c, d = S.hash(xi%wrap, yi, s), S.hash((xi+1)%wrap, yi, s), S.hash(xi%wrap, yi+1, s), S.hash((xi+1)%wrap, yi+1, s)
    return a + (b-a)*fx + (c-a)*fy + (a-b-c+d)*fx*fy
  end
  local function lumps(x, y, s, wrap, oct) local v, a, t = 0, .5, 0
    for i = 1, oct do local q = n1(x, y, s+i, wrap); v = v + a*(i < 2 and q or 1 - (2*q-1)^2); t = t + a; a = a*.52; x, y, wrap = x*2, y*2, wrap*2 end
    return v/t end
  local h, big = {}, {}
  for y = 0, H+11 do for x = 0, W-1 do
    local wx, wy = n1(x/64, y/40, 80, 10)*20, n1(x/64, y/40, 81, 10)*14
    h[y*W+x] = lumps((x+wx)/64, (y+wy)/42, 82, 10, 6); big[y*W+x] = lumps((x+wx)/160, (y+wy)/74, 90, 4, 3)
  end end
  for y = 0, H-1 do for x = 0, W-1 do
    local k = y*W+x; local v, b = h[k], big[k]
    local slope = v - h[(y+9)*W + (x+5)%W]; local fine = v - h[(y+3)*W + (x+2)%W] -- pale light comes from above
    local tone = .2 + slope*1.5 + fine*1.1 + max(0, b-.52)*1.7 - max(0, .46-b)*.9 + dith(x, y)*.07
    local low = max(0, (y-190)/200) -- the lower part breaks up
    local a = (v*.55 + b*.45 - .16 - low*.62)*6
    a = floor(max(0, min(1, a))*5 + dith(x, y)*.95 + .5)/5
    if a > 0 then local c = pick(r, max(0, min(.99, tone))); img:drawPixel(x, y, rgba(app.pixelColor.rgbaR(c), app.pixelColor.rgbaG(c), app.pixelColor.rgbaB(c), floor(min(1, a)*255))) end
  end end
  save(img, "storm")

elseif layer == "clouds" then -- a bank around the high tower, repeats sideways
  local W, H = 640, 200
  local img = Image(W, H, ColorMode.RGB)
  local r = S.ramp("#171b23", "#212630", "#2e343f", "#3f4651", "#555c67", "#717780")
  local function n(x, y) local a = x/W; return S.fbm(x/80, y/24, 52, 5)*(1-a) + S.fbm((x-W)/80, y/24, 52, 5)*a end
  for y = 0, H-1 do for x = 0, W-1 do
    local v = n(x, y); local e = 1 - abs(y - H/2)/(H/2)
    local c = v - .62 + .42*min(1, e*1.5)
    if c > 0 then
      local lit = (v - n(x, y+6))*3.4 -- the low sun lights them from below
      local col = pick(r, .34 + lit + (y/H-.5)*.3 + dith(x,y)*.09)
      local a = floor(min(1, c*7)*5 + dith(x,y)*.9 + .5)/5
      img:drawPixel(x, y, app.pixelColor.rgba(app.pixelColor.rgbaR(col), app.pixelColor.rgbaG(col), app.pixelColor.rgbaB(col), floor(max(0, min(1, a))*225)))
    end
  end end
  save(img, "clouds")

else -- fog that repeats sideways
  local W, H = 640, 200
  local img = Image(W, H, ColorMode.RGB)
  for y = 0, H-1 do for x = 0, W-1 do
    local a = x/W; local n = S.fbm(x/70, y/26, 50, 4)*(1-a) + S.fbm((x-W)/70, y/26, 50, 4)*a
    local v = max(0, n - .34) * 1.9 * min(1, y/110) * min(1, (H-y)/40 + .3)
    v = floor(min(1, v)*7 + dith(x,y)*.8 + .5)/7
    img:drawPixel(x, y, rgba(106, 121, 143, floor(max(0, min(1, v))*165)))
  end end
  save(img, "fog")
end
print(layer)
