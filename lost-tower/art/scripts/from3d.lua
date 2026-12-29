-- Turns the pictures that Blender made (art/blender/out/NAME_0000.png) into pixel art: palettes, dither, lines, outline.
-- Writes art/src/NAME.aseprite (layers and tags), assets/sprites/NAME.png and NAME_n.png, or with look=1 one big picture.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local NAME, LOOK = app.params.name, app.params.look
local OUT = ROOT .. "/art/blender/out/"
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local pc, rgba = app.pixelColor, app.pixelColor.rgba
local RAMPS = {
  -- the Widow
  chitin = S.ramp("#07060a", "#100d14", "#1c1722", "#2c2433", "#423649", "#625064", "#957f92"),
  robe = S.ramp("#0b080d", "#171019", "#271b29", "#3b2a3c", "#543e52", "#745a6c", "#9a7e8c"),
  veil = S.ramp("#15131a", "#292530", "#443e4a", "#646065", "#8a8182", "#b2a89f", "#ddd2c2"),
  sac = S.ramp("#2b2220", "#4c3d36", "#735f50", "#9c856d", "#c2ac8c", "#e2d0ae"),
  silk = S.ramp("#3a3640", "#625c64", "#8f8788", "#bab1aa", "#e0d8ca", "#f6f0e2"),
  -- the Abbot
  habit = S.ramp("#070a0c", "#0e1518", "#182326", "#253536", "#374b48", "#536a62", "#7f9486"),
  drowned = S.ramp("#141b1c", "#26322f", "#40504a", "#617469", "#87998a", "#adbaa6", "#d4d8c2"),
  verdigris = S.ramp("#0d1414", "#182824", "#28453b", "#3f6a58", "#62937a", "#96c0a2", "#cfe6c6"),
  weed = S.ramp("#080d0a", "#111d14", "#1e3120", "#314a2c", "#4c683b", "#728b52", "#9fae78"),
  ghost = S.ramp("#1c6a56", "#2f9c7c", "#58cfa4", "#9af0ca", "#e2fff0"),
  -- Mother Gristle
  flesh = S.ramp("#1f1012", "#3a1d1c", "#5d322c", "#86503f", "#ad7558", "#ce9c78", "#e9c6a0"),
  apron = S.ramp("#1a1311", "#33261f", "#544236", "#7a6450", "#a08a6d", "#c3b08f", "#e2d4b5"),
  gore = S.ramp("#16060a", "#2e0a0f", "#4f1217", "#77201f", "#a03a2c", "#c8644a", "#e99a7a"),
  dress = S.ramp("#0c0809", "#1a1112", "#2c1e1d", "#43302b", "#5f473c", "#806452", "#a5886f"),
  -- the Captain
  coat = S.ramp("#07090f", "#10141d", "#1b2230", "#2a3446", "#3f4c61", "#5c6b80", "#8896a6"),
  mirror = S.ramp("#0a0f18", "#172231", "#2f4459", "#56738c", "#8badc2", "#c8dfe8", "#ffffff"), skinny = S.ramp("#15131a", "#2b2733", "#484251", "#6d6672", "#968d94", "#c0b6b5", "#e8dfd8"),
  pale = S.ramp("#1a1615", "#342c2a", "#574a45", "#80706a", "#a89689", "#cbbcaa", "#e8dcc8"), grey = S.ramp("#0e0d10", "#1d1b20", "#322f35", "#4e4a50", "#716b6e", "#98908e", "#c2b9b2"),
  -- the ones who get up again
  pall = S.ramp("#0c1514", "#182a28", "#2c4743", "#4a6b63", "#73958a", "#a3c0b2", "#d3e6d8"), char = S.ramp("#080506", "#150c0b", "#261412", "#3c1f19", "#5c2e22", "#8f4a2c", "#d07c3c"),
  -- the Plague Gardens
  spore = S.ramp("#241a10", "#43301a", "#6a4c24", "#957034", "#bf994c", "#dcc07a", "#f2e2b0"), straw = S.ramp("#1a130c", "#322414", "#534020", "#7a6232", "#a48a4c", "#c8b174", "#e6d6a4"),
  briar = S.ramp("#0b0a0c", "#18141a", "#2a2228", "#413437", "#5e4b48", "#83695c", "#ab9079"), violet = S.ramp("#0f0a14", "#1e1428", "#35223f", "#523658", "#755174", "#a07a96", "#cdadbf"),
  -- the Ember Forge
  cold = S.ramp("#05070a", "#0c1118", "#18202b", "#283443", "#3e4e5f", "#617488", "#97a9b8"), rust = S.ramp("#0f0807", "#22110c", "#3c2014", "#5c341f", "#80502f", "#a77549", "#cda274"),
  slag = S.ramp("#060506", "#100d0d", "#1f1918", "#322825", "#4a3b35", "#69554a", "#907a69"), ember = S.ramp("#24070a", "#541008", "#96250a", "#d44c0e", "#f5831c", "#ffbf4e", "#fff2b8"),
  sooty = S.ramp("#110c0c", "#261b18", "#423028", "#634838", "#89674f", "#ae8a6c", "#d2b090"), hide = S.ramp("#0c0808", "#1c1310", "#33231b", "#4e3828", "#6d5139", "#907050", "#b6956e"),
  -- the Black Library
  ink = S.ramp("#030206", "#090711", "#141021", "#241b36", "#3d2e55", "#66507f", "#a48fb8"), paper = S.ramp("#1b1510", "#3a3024", "#62543c", "#8e7d5b", "#b8a67c", "#dccda4", "#f6edd2"),
  cowl = S.ramp("#07070a", "#101015", "#1c1b22", "#2b2932", "#403c47", "#5d5762", "#857d86"), calf = S.ramp("#100807", "#23110d", "#3c1f17", "#593124", "#7b4935", "#a06a4e", "#c79a76"),
  -- the Death King, and what he was before
  wine = S.ramp("#0e070a", "#1c0d12", "#32161b", "#4d2426", "#6b3834", "#8c5447", "#b07a64"), rag = S.ramp("#130f0e", "#26201c", "#40362d", "#5e5142", "#80705a", "#a39276", "#c8b896"), tombs = S.ramp("#0c0d12", "#181a22", "#292d37", "#40454f", "#5c626b", "#7d8388", "#a6aaa8"),
  rope = S.ramp("#170f09", "#2c1d11", "#49321d", "#6b4c2c", "#906a40", "#b48f5c", "#d6b984"), soil = S.ramp("#0d0807", "#1a100d", "#2f1e17", "#4a3022", "#69472f", "#8b6343", "#ae845c"),
  doom = S.ramp("#08070b", "#131118", "#221f28", "#37323c", "#514a53", "#70676c", "#968a89", "#c2b4aa"), doomrim = S.ramp("#1a1518", "#372e31", "#5c4e4e", "#867470", "#b29c8f", "#d8c2ae", "#f4e4cf"),
  grave = S.ramp("#070508", "#100b0f", "#1d1317", "#2f1d21", "#462b2c", "#63403c", "#8a6156"), sack = S.ramp("#0a0808", "#161110", "#28201b", "#3e3229", "#594a3b", "#7a6852", "#a39074"),
  tower = S.ramp("#0a090f", "#14131c", "#201f2b", "#2f2c3b", "#413c4d", "#575060", "#726775", "#928386"),
  scarlet = S.ramp("#0f060a", "#1f0a10", "#380f17", "#571820", "#7a2226", "#a0342f", "#c65642"), shroud = S.ramp("#060509", "#0d0b11", "#17141c", "#241f29", "#352e38", "#4a414a"),
  magma = S.ramp("#3c0b08", "#7e1c0a", "#c63d0c", "#f2741a", "#ffb644", "#fff0a0"),
  bone = S.BONE, blood = S.BLOOD, iron = S.IRON, steel = S.STEEL, dark = S.DARK, fire = S.FIRE, gold = S.GOLD, wood = S.WOOD, hood = S.HOOD, linen = S.LINEN,
}
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }
local j = json.decode(io.open(OUT .. NAME .. ".json"):read("a"))
local W, H, COLS = j.cell[1], j.cell[2], j.cols
local LINE = rgba(11, 9, 14, 255)

local function draw(i)
  local src = Image{ fromFile = string.format("%s%s_%04d.png", OUT, NAME, i) }
  local art, nor = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
  local at = {}
  for y = 0, H-1 do for x = 0, W-1 do
    local a = src:getPixel(x, y)
    if pc.rgbaA(a) > 0 and j.ramps[pc.rgbaR(a)] then
      local d = src:getPixel(x + 2*W, y)
      at[y*W + x] = { id = pc.rgbaR(a), v = pc.rgbaG(a)/255, glow = pc.rgbaB(a)/255, n = src:getPixel(x + W, y), z = pc.rgbaR(d), part = pc.rgbaG(d) }
    end
  end end
  for k, p in pairs(at) do -- single pixels that float in the air are dust, not drawing
    local n, x = 0, k % W
    for dy = -1, 1 do for dx = -1, 1 do local u = x + dx; if (dx ~= 0 or dy ~= 0) and u >= 0 and u < W and at[k + dy*W + dx] then n = n + 1 end end end
    p.alone = n < 1
  end
  local line = {}
  for k, p in pairs(at) do if not p.alone then
    local x, y, r = k % W, k // W, RAMPS[j.ramps[p.id]]
    local n, c = #r, nil
    if p.glow > 0 then
      c = r[max(1, min(n, floor((p.glow * (.72 + .5*p.v)) * n + .999)))]
    else
      local v = p.v
      for _, d in ipairs({ {1,.1}, {-1,.1}, {-W,.13}, {W,.05} }) do -- a part in front throws a dark line on what is behind it
        local q = at[k + d[1]]
        if q and q.part ~= p.part and p.z - q.z > 3 then v = v - d[2] - min(.08, (p.z - q.z) * .004) end
      end
      local lit = j.edges and j.edges[tostring(p.id)]
      if lit then -- the edge of a plate that looks to the light
        local up, left, dn = at[k - W], at[k - 1], at[k + W]
        if (not up or (up.part ~= p.part and up.z - p.z > 1)) or (not left or (left.part ~= p.part and left.z - p.z > 1)) then v = v + lit * min(1, .35 + p.v * 1.3)
        elseif not dn or (dn.part ~= p.part and dn.z - p.z > 1) then v = v - lit * .6 end
      end
      v = v * n + (BAYER[(y%4)*4 + x%4]/16 - .5) * .3
      c = r[max(1, min(n, floor(v) + 1))]
    end
    art:drawPixel(x, y, c); nor:drawPixel(x, y, rgba(pc.rgbaR(p.n), pc.rgbaG(p.n), pc.rgbaB(p.n), 255))
    if p.glow == 0 then for _, d in ipairs({ -1, 1, -W, W }) do
      local q = k + d
      if q >= 0 and q < W*H and not at[q] and not line[q] and not (d == -1 and x == 0) and not (d == 1 and x == W-1) then
        line[q] = true; art:drawPixel(q%W, q//W, LINE); nor:drawPixel(q%W, q//W, rgba(pc.rgbaR(p.n), pc.rgbaG(p.n), pc.rgbaB(p.n), 255)) end
    end end
  end end
  return art, nor
end

if LOOK then
  local n, k = j.look, 3; local cols = min(n, 3); local rows = math.ceil(n / cols)
  local big = Image(W*cols, H*rows, ColorMode.RGB); big:clear(rgba(38, 33, 40, 255))
  for i = 0, n-1 do local a = draw(1000 + i); big:drawImage(a, Point(i%cols*W, i//cols*H)) end
  big:resize{ width = W*cols*k, height = H*rows*k, method = "nearest" }; big:saveAs(OUT .. NAME .. "_look.png")
  return
end
local rows = math.ceil(j.count / COLS)
local img, nim = Image(W*COLS, H*rows, ColorMode.RGB), Image(W*COLS, H*rows, ColorMode.RGB)
local spr = Sprite(W, H); spr.layers[1].name = "art"
local nl = spr:newLayer(); nl.name = "normals"; nl.isVisible = false
for i = 0, j.count-1 do
  if i > 0 then spr:newEmptyFrame() end
  local a, b = draw(i)
  spr:newCel(spr.layers[1], i+1, a, Point(0,0)); spr:newCel(nl, i+1, b, Point(0,0))
  img:drawImage(a, Point(i%COLS*W, i//COLS*H)); nim:drawImage(b, Point(i%COLS*W, i//COLS*H))
end
for _, t in ipairs(j.anims) do local g = spr:newTag(t[2]+1, t[2]+t[3]); g.name = t[1] end
spr:saveAs(ROOT .. "/art/src/" .. NAME .. ".aseprite")
img:saveAs(ROOT .. "/assets/sprites/" .. NAME .. ".png"); nim:saveAs(ROOT .. "/assets/sprites/" .. NAME .. "_n.png")
