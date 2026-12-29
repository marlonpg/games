-- Things that move, hold and heal in the wings of the floors (sim/terrain.gd):
--   terrain:set=ladder | lifts | slabs | font | stairs | gate
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local SET = app.params.set
local rnd = function(i, s) return S.hash(floor(i), floor(s or 0), 57) end
-- one ramp of stone for every ten floors, like in level.lua
local STONES = { S.ramp("#0a090f", "#13121a", "#1e1c28", "#2b2836", "#3b3746", "#4e4958", "#665f6c", "#827a82", "#a0969a"), S.ramp("#060809", "#0b1213", "#121d1f", "#1c2b2e", "#28393c", "#384c4e", "#4d6262", "#6b807c", "#93a49c"),
  S.ramp("#080605", "#110c0a", "#1c1410", "#2a1f18", "#3a2b22", "#4d3b2f", "#655041", "#826a56", "#a48a72"), S.ramp("#07080d", "#0f1119", "#191c27", "#262a37", "#363b4a", "#4a5060", "#636a79", "#818894", "#a5abb3"), S.ramp("#07060b", "#0f0d15", "#191622", "#262231", "#373143", "#4d4559", "#696072", "#8a8190", "#b3aab4"), S.ramp("#08070a", "#110f12", "#1c191c", "#2a2628", "#3a3535", "#4f4946", "#69615a", "#877f72", "#aaa291"),
  S.ramp("#080607", "#120d0d", "#1e1616", "#2c2120", "#3d2f2c", "#523f3a", "#6c554d", "#8a7065", "#ab9284"), S.ramp("#060508", "#0d0b11", "#16131c", "#221d29", "#312a38", "#443b4a", "#5d5361", "#7b707c", "#a0959e"),
  S.ramp("#070405", "#100a0c", "#1c1114", "#2b1b1e", "#3d282b", "#53393b", "#6e5050", "#8d6c69", "#b0918a"),
  S.ramp("#070a0b", "#0f1416", "#1a2123", "#273133", "#384446", "#4e5c5d", "#697877", "#8a9894", "#aebab4") }
local BLACK = S.ramp("#060406", "#0d090c", "#171013", "#23191a", "#332523", "#48352e", "#634a3e", "#836655")
local BRASS = S.ramp("#120c06", "#24190c", "#3f2c14", "#604520", "#866431", "#b08a4a", "#d8b878")
local PAGE = S.ramp("#15120f", "#27211b", "#40372c", "#5e5241", "#80725b", "#a3957a", "#c6b99b", "#e2d8bd")
local INK = S.ramp("#040309", "#090713", "#110d20", "#1c1632", "#2c234b", "#443869", "#6a55b0", "#a99ae0")
local RUST = S.ramp("#100907", "#20120c", "#371f14", "#54301e", "#76482a", "#9a6539", "#bd8850")
local EMBER = S.ramp("#3c0f08", "#6e1d0b", "#a83a10", "#db661c", "#f59a37", "#ffd27a", "#fff0c0")
local THORN = S.ramp("#0c0a0a", "#181313", "#281f1d", "#3a2e29", "#54443a", "#766450", "#9c8a6c")
local ROSE = S.ramp("#1c0709", "#350c0f", "#551418", "#7a1f20", "#a02f2b", "#c04a3c")
local function rose(C, x, y, r) for j = 0, 4 do local a = j/5*2*pi; C:ball(x+cos(a)*r*.55, y+sin(a)*r*.5, r*.6, r*.55, ROSE, { bias = .06 + (j%2)*.12 }) end; C:ball(x, y, r*.4, r*.4, ROSE, { bias = -.24 }) end
local SILVER = S.ramp("#15141c", "#282633", "#42404f", "#65626f", "#8f8b94", "#bab6ba", "#e6e2e0")
local PANE = S.ramp("#1b2a38", "#2c4557", "#46677b", "#6d92a3", "#a0c1cb", "#d3e7ea", "#f6ffff")
local WATER = S.ramp("#0c1a22", "#16323e", "#24525f", "#3b7c88", "#6cb0b4", "#b2dcd6", "#eafff7")
local function block(C, x0, y0, x1, y1, ramp, bias)
  C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    C:add(x, y, x == floor(x0) and -.5 or (x == floor(x1) and .5 or 0), y == floor(y0) and -.8 or (y == floor(y1) and .7 or 0), .7, (S.fbm(x/14, y/2.2, 27, 2)-.5)*.34) end end
  C:finish(ramp, { bias = bias or 0 })
end
local function chain(C, x, y0, y1, b) for y = floor(y0), floor(y1), 4 do C:ball(x, y, (y//4)%2 == 0 and 1.8 or 1, 2.6, S.IRON, { bias = b or .04 }) end end
local function stones(C, zone, x0, y0, x1, y1, bias) -- cut stones in courses
  for y = y0, y1-1, 9 do local x = x0 - ((y-y0)//9 % 2)*7; while x < x1 do local a, b = max(x0, x), min(x1, x+15); if b - a > 2 then block(C, a, y, b-1, min(y1, y+8), STONES[zone], (bias or 0) + (rnd(x, y)-.5)*.16) end; x = x + 16 end end
end

if SET == "ladder" then -- zones 2 to 10, 24 x 24, repeated upwards
  S.sheet(ROOT, "ladder", 24, 24, 9, 9, 0, 0, function(C, i)
    if i == 0 then -- iron rungs in the wall, eaten by the water
      for y = 3, 20, 8 do C:limb(6, y+1, 18, y+1, 1.7, 1.7, S.IRON, { bias = .1, tex = function(t) return (S.fbm(t*9, y, 5, 2)-.5)*.5 end }); C:limb(6, y-1, 6, y+2, 1.8, 1.8, S.IRON, { bias = .04 }); C:limb(18, y-1, 18, y+2, 1.8, 1.8, S.IRON, { bias = .04 }) end
    elseif i == 1 then chain(C, 6, 0, 23, .1); chain(C, 18, 2, 23, .1); for y = 4, 20, 8 do C:limb(5, y, 19, y+(y//8)%2, 1.6, 1.6, S.BONE, { bias = -.06 }) end
    elseif i == 2 then for _, x in ipairs({ 5, 19 }) do block(C, x-1, 0, x+1, 23, S.WOOD, .06) end; for y = 3, 20, 8 do block(C, 4, y, 20, y+2, S.WOOD, .1); C:dot(5, y+1, S.IRON, { flat = true, glow = .7 }); C:dot(19, y+1, S.IRON, { flat = true, glow = .7 }) end
    elseif i == 8 then -- handles of shovels, tied with rope
      for _, x in ipairs({ 5, 19 }) do C:limb(x, 0, x, 23, 1.8, 1.7, S.WOOD, { bias = -.04 }) end; for y = 3, 20, 8 do C:limb(3, y, 21, y + (y//8)%2, 1.6, 1.5, S.WOOD, { bias = .08 }); for _, x in ipairs({ 5, 19 }) do C:limb(x-2, y-2, x+2, y+2, .9, .9, S.LINEN, { bias = -.1 }); C:limb(x+2, y-2, x-2, y+2, .9, .9, S.LINEN, { bias = -.04 }) end end
    elseif i == 7 then -- gold once. The steps are bones of somebody important
      for _, x in ipairs({ 5, 19 }) do C:limb(x, 0, x, 23, 1.7, 1.7, BRASS, { bias = -.06 }); C:ball(x, 12, 2.4, 1.8, BRASS, { bias = .1 }); C:ball(x, 0, 1.6, 1.4, ROSE, { bias = .1 }) end
      for y = 3, 20, 8 do C:limb(4, y, 20, y, 1.5, 1.5, S.BONE, { bias = -.14 }); C:ball(4, y, 2, 2, S.BONE, { bias = -.06 }); C:ball(20, y, 2, 2, S.BONE, { bias = -.06 }) end
    elseif i == 6 then -- it stands on wheels, and the steps are worn by five hundred years of soft shoes
      for _, x in ipairs({ 5, 19 }) do C:limb(x, 0, x, 23, 1.8, 1.8, BLACK, { bias = .16 }); C:ball(x, 12, 2, 1.6, BRASS, { bias = .06 }) end; for y = 3, 20, 8 do block(C, 5, y, 19, y+2, BLACK, .2); C:limb(9, y, 15, y, .6, .6, PAGE, { bias = -.22 }) end
    elseif i == 5 then -- bars bent into the wall, worn bright in the middle
      for y = 3, 20, 8 do C:limb(4, y, 20, y, 1.8, 1.8, RUST, { bias = .04 }); C:limb(9, y-.6, 15, y-.6, 1, 1, S.STEEL, { bias = -.12 }); for _, x in ipairs({ 4, 20 }) do C:limb(x, y, x, y+3, 1.8, 1.5, S.IRON, { bias = .02 }); C:ball(x, y+3, 2.2, 1.8, S.IRON, { bias = .1 }) end end
    elseif i == 4 then -- a gardener's ladder. Something climbs it too
      for _, x in ipairs({ 5, 19 }) do C:limb(x, 0, x, 23, 1.7, 1.7, S.WOOD, { bias = .02 }) end; for y = 3, 20, 8 do C:limb(4, y, 20, y + (y//8)%2, 1.5, 1.4, S.WOOD, { bias = .12 }) end
      for y = 0, 23 do local x = 5 + 2.4*sin(y/24*2*pi); C:ball(x, y, 1, 1, THORN, { bias = .02 }); if y%5 == 2 then C:limb(x, y, x + (y%2 == 0 and 3 or -3), y-2, .6, .2, S.BONE, { bias = -.06 }) end end; rose(C, 19, 14, 2.4)
    else for _, x in ipairs({ 5, 19 }) do C:limb(x, 0, x, 23, 1.6, 1.6, SILVER, { bias = -.02 }) end; for y = 3, 20, 8 do C:limb(5, y, 19, y, 1.3, 1.3, SILVER, { bias = .06 }); C:ball(12, y, 2, 2, SILVER, { bias = .1 }) end end
  end, { noline = true })
elseif SET == "lifts" then -- 0 cage (92 wide), 1 hoist (64), 2 lamp (72). The feet stand at y = 0
  S.sheet(ROOT, "lifts", 112, 120, 3, 3, 56, 92, function(C, i)
    if i == 0 then
      for _, s in ipairs({ -1, 1 }) do C:limb(s*43, 0, s*43, -58, 1.8, 1.8, S.IRON, { bias = .02 }); C:limb(s*43, -58, 0, -78, 1.6, 1.6, S.IRON, { bias = .04 }); C:limb(s*43, -30, s*43, -30, 2.6, 2.6, S.IRON, { bias = .1 }) end
      C:limb(-43, -58, 43, -58, 1.7, 1.7, S.IRON, { bias = .06 }); chain(C, 0, -92, -78); for x = -38, 38, 11 do C:limb(x, -30, x, 0, .8, .8, S.IRON, { bias = -.1 }) end; C:limb(-43, -30, 43, -30, 1.1, 1.1, S.IRON, { bias = -.02 })
      for x = -46, 44, 13 do block(C, x, 0, min(45, x+12), 5, S.WOOD, .06 + (rnd(x, 1)-.5)*.16) end; block(C, -46, 6, 45, 9, S.IRON, .02); for x = -40, 40, 16 do C:ball(x, 7.6, 1.2, 1.2, S.IRON, { bias = .2 }) end
      C:limb(-30, 10, -18, 17, 2, 1.6, S.WOOD, { bias = -.1 }); C:limb(30, 10, 18, 17, 2, 1.6, S.WOOD, { bias = -.1 })
    elseif i == 1 then -- a meat tray on four chains
      for _, s in ipairs({ -1, 1 }) do for k = 0, 11 do local t = k/11; C:ball(s*(29 - 25*t), -t*66, k%2 == 0 and 1.8 or 1, 2.6, S.IRON, { bias = .05 }) end end
      chain(C, 0, -92, -68); C:limb(-6, -67, 6, -67, 2, 2, S.IRON, { bias = .1 })
      block(C, -32, 0, 31, 4, S.WOOD, .04); block(C, -32, 5, 31, 8, S.IRON, 0); for x = -28, 28, 14 do C:ball(x, 6.4, 1.2, 1.2, S.IRON, { bias = .2 }) end
      C:loft({ {-20, 1, 1.6}, {-8, 1, 2.2}, {2, 1, 1} }, S.BLOOD, { bias = -.24 }); for _, x in ipairs({ -22, 20 }) do C:limb(x, 9, x+2, 17, 1.4, 1, S.IRON); C:limb(x+2, 17, x+6, 14, 1, .6, S.IRON) end
    else -- a chandelier that fell half way. The candles burn on the rim
      for _, s in ipairs({ -1, 1 }) do for k = 0, 11 do local t = k/11; C:ball(s*(33 - 30*t), -t*62, k%2 == 0 and 1.6 or 1, 2.4, SILVER, { bias = -.1 }) end end
      chain(C, 0, -92, -62, -.02); C:ball(0, -60, 4, 4, SILVER, { bias = 0 })
      C:loft({ {-36, 3, 3}, {0, 3.4, 3.2}, {36, 3, 3} }, SILVER, { bias = .02, tex = function(u, v) return .14*sin(v*70) end }); C:loft({ {-28, 9, 2.4}, {0, 13, 3.4}, {28, 9, 2.4} }, SILVER, { bias = -.12, tex = function(u, v) return .14*sin(v*50) end }); C:ball(0, 19, 3, 5, SILVER, { bias = 0 })
      for k = -3, 3 do local x = k*9.6; C:ball(x, 14 - abs(k)*1.4, 1.5, 2.6, PANE, { bias = -.1 }) end
      for _, x in ipairs({ -36, -33, 33, 36 }) do C:limb(x, -6 - rnd(x, 2)*4, x, 0, 1.5, 1.6, S.LINEN); C:rows(x-1, -11 - floor(rnd(x, 2)*4), { ".o.", ".y.", "yWy", ".W." }, { o = { S.FIRE, .3 }, y = { S.FIRE, .65 }, W = { S.FIRE, 1 } }) end
    end
  end, { noline = true })
elseif SET == "slabs" then -- 0-5 loose slab of zones 2 to 7 whole, 6-11 cracked, 12 pane of glass, 13 pane that fades. 96 wide: the game takes both ends of it
  S.sheet(ROOT, "slabs", 96, 24, 20, 5, 0, 4, function(C, i) -- 14 and 15: zone 8, a board with books under it
    if i > 17 then local dark = i == 19 -- 18 and 19: zone 10, a plate that carries only in the light of the lantern, lit and dark
      for x = 0, 95 do for y = 0, 8 do local e = min(x, 95-x, y, 8-y); if not dark or e < 1 and (x+y)%3 > 0 then C:dot(x, y, STONES[10], { bias = .1 + (y == 0 and .4 or -y*.03) + (S.fbm(x/6, y/3, 12, 2)-.5)*.4 - ((x%24 == 0 or y == 8) and .3 or 0) }) end end end
      if not dark then for x = 8, 86, 6 do if rnd(x, 3) > .3 then C:limb(x, 5, x+2+rnd(x, 4)*2, 5, .7, .6, S.DARK, { flat = true }) end end; for x = 10, 88, 15 do C:limb(x, 9, x+1, 11 + rnd(x, 7)*6, 1.2, .5, STONES[10], { bias = -.06 }) end end
    elseif i > 15 then local broken = i == 17 -- 16 and 17: zone 9, a grave slab with a name nobody can read
      block(C, 0, 0, 95, 7, STONES[9], .14); block(C, 3, 8, 92, 10, STONES[9], -.1); for x = 8, 86, 5 do if rnd(x, 3) > .3 then C:limb(x, 4, x+2+rnd(x, 4)*2, 4, .7, .6, S.DARK, { flat = true }) end end; for _, x in ipairs({ 1, 94 }) do C:ball(x, 4, 2, 2.6, BRASS, { bias = -.02 }) end
      for x = 12, 88, 17 do if rnd(x, 6) > .4 then C:limb(x, 9, x+1, 12+rnd(x, 7)*6, 1, .5, ROSE, { bias = -.06 }) end end
      if broken then for k = 1, 5 do local cx = k*16 + floor(rnd(k, 9)*6); C:limb(cx, 0, cx-3, 5, .9, .6, S.DARK, { flat = true }); C:limb(cx-3, 5, cx, 9, .7, .5, S.DARK, { flat = true }) end end
    elseif i > 13 then local broken = i == 15
      for x = 0, 95, 24 do block(C, x, 0, min(95, x+23), 3, BLACK, .2 + (rnd(x, 3)-.5)*.14) end; local x = 3; while x < 90 do local w = 5 + floor(rnd(x, 5)*7); local h = 5 + floor(rnd(x, 6)*4); if not broken or rnd(x, 7) > .3 then block(C, x, 4, min(93, x+w-1), 4+h, rnd(x, 8) > .6 and PAGE or BLACK, rnd(x, 8) > .6 and -.24 or .1); C:dot(x+1, 6, BRASS, { flat = true, glow = .4 }) end; x = x + w end
      if broken then for k = 1, 5 do local cx = k*16 + floor(rnd(k, 9)*6); C:limb(cx, 0, cx-2, 4, .8, .5, S.DARK, { flat = true }) end end
    elseif i < 12 then local zone, broken = i%6 + 2, i > 5
      C:begin(); for x = 0, 95 do local e = min(x, 95-x); local th = 9 + 5*S.fbm(x/7, zone, 8, 3) - (e < 3 and 3-e or 0)
        for y = 0, floor(th) do local n = S.fbm(x/5, y/4, 11+zone, 3)
          local crack = abs((x + 7*sin(y*.7 + x*.02)) % 19 - 9) < (broken and 1.3 or .5) and (broken or rnd(x//19, 4) > .5)
          C:add(x, y, e < 2 and (x < 48 and -.6 or .6) or (n-.5)*.6, y < 2 and -.7 or (y > th-2 and .6 or 0), .7, (n-.5)*.4 + (y < 2 and .2 or -y*.02) - (crack and .4 or 0)) end end
      C:finish(STONES[zone], { bias = .1 })
      if zone == 4 then for x = 4, 90, 3 do C:ball(x, .5, 2.4, 1 + rnd(x, 3)*1.2, S.ramp("#5a6474", "#808c9a", "#a9b4be", "#cdd5da", "#eef2f2"), { bias = -.05 }) end elseif zone == 6 then for x = 4, 90, 5 do C:limb(x, 1, x + rnd(x, 7)*6 - 3, -2 - rnd(x, 8)*2, .7, .4, S.ramp("#14100a", "#3a2d16", "#7a612f", "#c4a968"), { bias = -.1 }); if rnd(x, 9) > .6 then C:limb(x, 9, x + rnd(x, 7)*5 - 2, 13 + rnd(x, 10)*5, .9, .4, S.BONE, { bias = -.24 }) end end
      elseif zone == 7 then for x = 3, 92 do if S.fbm(x/9, 3, 5, 2) > .5 then C:dot(x, 1, S.IRON, { bias = .1 }) end end; for x = 10, 88, 13 do if rnd(x, 9) > .5 then C:limb(x, 9, x+1, 13 + rnd(x, 10)*6, 1.4, .6, S.IRON, { bias = -.1 }) end end; if broken then for x = 8, 88, 3 do if S.hash(x, 2, 9) > .5 then C:dot(x, 3 + floor(rnd(x, 3)*6), EMBER, { flat = true, glow = .5 }) end end end
      elseif zone == 2 then for x = 5, 90, 7 do if rnd(x, 6) > .4 then C:limb(x, 1, x + rnd(x, 7)*4 - 2, 5 + rnd(x, 8)*7, .8, .4, S.ramp("#101a15", "#1a2a20", "#28402f", "#3d5a41", "#5d7a58")) end end end
    else local fades = i == 13
      C:begin(); for x = 0, 95 do for y = 0, 6 do
        local v = .5 + .3*sin((x*1.4 + y*5)*.12) + (S.fbm(x/9, y/3, 21, 2)-.5)*.5
        if not fades or S.hash(x, y, 9) > .42 then C:add(x, y, 0, y == 0 and -.7 or 0, .8, v*.4 - .1 + (y == 0 and .5 or (y == 6 and -.2 or 0))) end end end
      C:finish(PANE, { bias = fades and -.2 or 0 })
      for _, x in ipairs({ 0, 1, 2, 93, 94, 95 }) do for y = -1, 7 do C:dot(x, y, SILVER, { bias = .1 }) end end
      for x = 6, 90, 13 do if rnd(x, 3) > .5 then C:limb(x, 7, x+1, 9 + rnd(x, 5)*4, 1, .4, PANE, { bias = -.1 }) end end
    end
  end, { noline = true })
elseif SET == "font" then -- a basin in the wall, for every ten floors: full, empty
  S.sheet(ROOT, "font", 56, 72, 20, 10, 28, 66, function(C, i) local zone, dry = i%10 + 1, i > 9
    C:begin(); for y = -62, -20 do for x = -17, 16 do local dx = abs(x+.5); if y > -45 or sqrt(dx*dx + (y+45)^2) < 17 then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(S.DARK, {})
    for k = 0, 8 do local a = pi + (k+.5)/9*pi; C:limb(cos(a)*20 - 2, -45 + sin(a)*20, cos(a)*20 + 2, -45 + sin(a)*20, 3.6, 3.6, STONES[zone], { bias = .06 + (rnd(k, zone)-.5)*.16 }) end
    for y = -44, -22, 11 do for _, s in ipairs({ -1, 1 }) do block(C, s*20-4, y, s*20+3, y+9, STONES[zone], .02 + (rnd(y, s+5)-.5)*.16) end end
    C:loft({ {0, -42, 3.6}, {0, -34, 5}, {1, -24, 5.6} }, S.HOOD, { bias = -.02, fold = { 2, .4, 1 } }); C:ball(0, -44, 5, 5.6, S.HOOD, { bias = .06 }); C:ball(1.6, -43, 2.6, 3.4, S.BONE, { bias = -.3 }); C:limb(-3, -36, -9, -27, 1.6, 1.2, S.HOOD, { bias = .04 }); C:limb(4, -36, 10, -27, 1.6, 1.2, S.HOOD, { bias = .04 }) -- the one who still pours it
    C:loft({ {-26, -20, 3.4}, {26, -20, 3.4} }, STONES[zone], { bias = .16 }); C:loft({ {0, -17, 23}, {0, -9, 17}, {0, -4, 8} }, STONES[zone], { bias = -.02, curve = .9, tex = function(u, v) return .12*sin(u*14) end }); C:loft({ {0, -5, 7}, {0, 0, 11} }, STONES[zone], { bias = 0, curve = .8 })
    if not dry then C:begin(); for x = -21, 20 do for y = -22, -21 do C:add(x, y, 0, -.6, .8, 0) end end; C:finish(WATER, { flat = true, glow = .62 })
      for _, x in ipairs({ -9, 10 }) do for y = -27, -22 do C:dot(x + (y%2), y, WATER, { flat = true, glow = .5 + rnd(y, x)*.4 }) end end; for k = 0, 7 do C:dot(-18 + floor(rnd(k, 3)*36), -22, WATER, { flat = true, glow = 1 }) end
    else C:limb(6, -20, 3, -8, .7, .5, S.DARK) end
    if zone == 10 then for s = -1, 1, 2 do C:loft({ {s*25, -22, 3}, {s*25, -17, 5.4}, {s*25, 0, 6} }, STONES[10], { bias = .08, curve = .5 }); C:limb(s*25, -15, s*25, -8, .9, .9, S.DARK, { flat = true }); C:limb(s*25-2, -12, s*25+2, -12, .9, .9, S.DARK, { flat = true }) end; for k = -2, 2 do C:limb(k*3, -64, k*3.8, -72 + abs(k)*1.4, 1.5, .5, BRASS, { bias = .04 }) end end
    if zone == 7 then for s = -1, 1, 2 do for y = -58, -6, 5 do C:ball(s*25, y, (y//5)%2 == 0 and 2.2 or 1.2, 3, RUST, { bias = .02 }) end; C:ball(s*25, -60, 3.4, 3.4, S.IRON, { bias = .1 }) end end
    if zone == 9 then for s = -1, 1, 2 do for k = 0, 2 do local x, h = s*(20 + k*4), 5 + rnd(k, s+5)*8 - k; C:limb(x, 0, x, -h, 1.9, 1.6, S.LINEN, { bias = .02 }); C:dot(x, floor(-h-3), S.FIRE, { flat = true, glow = .9 }); C:dot(x, floor(-h-4), S.FIRE, { flat = true, glow = .5 }) end; C:ball(s*22, -62, 3.6, 4.4, S.BONE, { bias = -.16 }); C:ball(s*22, -60, 1.2, 1.8, S.DARK, { flat = true }) end; C:limb(0, -68, 0, -60, 1.3, 1.3, BRASS, { bias = .06 }); C:limb(-3, -65, 3, -65, 1.3, 1.3, BRASS, { bias = .06 }) end
    if zone == 8 then for s = -1, 1, 2 do for k = 0, 5 do local w = 4 + rnd(k, s+4)*2; block(C, floor(s*24 - w), -4 - k*5, floor(s*24 + w), -k*5, k%3 == 1 and PAGE or BLACK, k%3 == 1 and -.2 or .12) end; C:limb(s*24, -36, s*24, -31, 1.6, 1.8, S.LINEN); C:dot(s*24, -38, S.FIRE, { flat = true, glow = .9 }); C:dot(s*24, -39, S.FIRE, { flat = true, glow = .5 }) end end
    if zone == 6 then for s = -1, 1, 2 do for k = 0, 9 do local y = -k*6.4; local x = s*(24 + 2.4*sin(k*1.3 + s)); C:limb(x, y, s*(24 + 2.4*sin((k+1)*1.3 + s)), y-6.4, 1.3, 1.2, THORN, { bias = .02 }); C:limb(x, y, x + s*3, y-3, .6, .2, S.BONE, { bias = -.06 }) end; rose(C, s*25, -30, 3); rose(C, s*22, -56, 2.6) end end
  end, { noline = true })
elseif SET == "stairs" then -- the way down, for every ten floors: a bow in the wall with steps into the dark
  S.sheet(ROOT, "stairsdown", 72, 104, 10, 10, 36, 100, function(C, i) local zone = i+1
    C:begin(); for y = -80, 0 do for x = -23, 22 do local dx = abs(x+.5); if y > -57 or sqrt(dx*dx + (y+57)^2) < 23 then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(S.DARK, {})
    for k = 0, 5 do local x, y = -22 + k*7, -1 + k*0; local top = -4 + k*5 -- the steps fall away to the right
      C:begin(); for xx = x, min(22, x+6) do for yy = -26 + k*5, 0 do C:add(xx, yy, xx == x+6 and .5 or 0, yy < -24 + k*5 and -.8 or 0, .7, (S.fbm(xx/5, yy/4, 9, 2)-.5)*.3 - k*.075 - (yy+26-k*5)*.012) end end; C:finish(STONES[zone], { bias = .06 }) end
    for k = 0, 10 do local a = pi + (k+.5)/11*pi; C:limb(cos(a)*27 - 2, -57 + sin(a)*27, cos(a)*27 + 2, -57 + sin(a)*27, 4.4, 4.4, STONES[zone], { bias = .08 + (rnd(k, zone)-.5)*.16 }) end
    for y = -56, -8, 13 do for _, s in ipairs({ -1, 1 }) do block(C, s*27-5, y, s*27+4, y+11, STONES[zone], .04 + (rnd(y, s+zone)-.5)*.16) end end
    C:limb(-24, -44, 14, -20, 1.2, 1.2, S.IRON, { bias = .06 }); for k = 0, 3 do local x = -20 + k*10; C:limb(x, -42 + k*6.4, x, -26 + k*7, .9, .9, S.IRON) end -- a rail
    C:ball(0, -84, 4.4, 5, S.BONE, { bias = -.06 }); C:ball(-1.6, -83.5, 1.2, 1.4, S.DARK); C:ball(1.9, -83.5, 1.2, 1.4, S.DARK)
  end, { noline = true })
elseif SET == "gate" then -- a mirror as high as a man. 6 pictures: something moves behind the glass
  S.sheet(ROOT, "gate", 72, 104, 6, 6, 36, 100, function(C, i) local t = i/6*2*pi
    C:begin(); for y = -84, -4 do for x = -20, 19 do local dx = abs(x+.5); if y > -64 or sqrt(dx*dx + (y+64)^2) < 20 then
      local r = sqrt(x*x + (y+44)^2*.4); local v = .5 + .5*sin(r*.42 - t) ; local w = S.fbm(x/8 + cos(t)*.6, y/11 + sin(t)*.6, 13, 3)
      C:add(x, y, 0, 0, 1, 0); C:finish(PANE, { flat = true, glow = min(1, max(.02, .1 + v*.26*max(0, 1-r/36) + (w-.45)*.7)) }); C:begin() end end end
    for k = 0, 15 do local a, b = pi + k/16*pi, pi + (k+1)/16*pi; C:limb(cos(a)*23, -64+sin(a)*23, cos(b)*23, -64+sin(b)*23, 3.4, 3.4, SILVER, { bias = -.04 + (k%2)*.12 }) end
    for y = -64, -8, 7 do for _, s in ipairs({ -1, 1 }) do C:limb(s*23, y, s*23, y+6, 3.4, 3.4, SILVER, { bias = -.06 + ((y//7)%2)*.12 }) end end
    block(C, -28, -5, 27, 0, SILVER, -.06); C:ball(0, -89, 6, 6, SILVER, { bias = .04 }); C:ball(-2, -89, 1.5, 1.8, S.DARK); C:ball(2.4, -89, 1.5, 1.8, S.DARK); for _, s in ipairs({ -1, 1 }) do C:limb(s*6, -88, s*17, -94, 2, .6, SILVER, { bias = .06 }); C:ball(s*28, -2, 4, 4, SILVER, { bias = .04 }) end
  end, { noline = true })
elseif SET == "bookgate" then -- a shelf that is a door. 6 pictures: letters fall upwards behind it
  S.sheet(ROOT, "bookgate", 72, 104, 6, 6, 36, 100, function(C, i)
    C:begin(); for y = -90, 0 do for x = -21, 20 do C:add(x, y, 0, 0, 1, 0) end end; C:finish(INK, { flat = true, glow = .1 })
    for k = 0, 46 do local x = -18 + floor(rnd(k, 3)*36); local y = -4 - floor((rnd(k, 4)*84 + i*14*(k%2 == 0 and 1 or 2)) % 84); local g = .35 + .6*rnd(k, 5); for j = 0, 3 do C:dot(x, y-j, INK, { flat = true, glow = g }) end; if k%2 == 0 then C:dot(x+1, y-3, INK, { flat = true, glow = g }); C:dot(x+2, y-1, INK, { flat = true, glow = g }) else C:dot(x+1, y, INK, { flat = true, glow = g }); C:dot(x-1, y-2, INK, { flat = true, glow = g }) end end
    for _, s in ipairs({ -1, 1 }) do block(C, s*25-4, -92, s*25+4, 0, BLACK, .16); for y = -88, -8, 16 do block(C, s*25-3, y+11, s*25+3, y+12, BLACK, .34); for x = -3, 2, 2 do local h = 6 + floor(rnd(x+y, s+8)*4); block(C, s*25+x, y+11-h, s*25+x+1, y+10, rnd(x*y, s) > .6 and PAGE or S.CAPE, -.12) end end end
    block(C, -31, -98, 30, -92, BLACK, .22); block(C, -31, -2, 30, 0, BLACK, .3); C:ball(0, -96, 5, 4, BRASS, { bias = .1 }); for _, s in ipairs({ -1, 1 }) do C:ball(s*24, -99, 2.4, 3, BRASS, { bias = .06 }) end
  end, { noline = true })
elseif SET == "firebowl" then -- what the great fires on the pillars burn in. It stands before the flame. The foot is where the flame starts
  S.sheet(ROOT, "firebowl", 64, 48, 1, 1, 32, 16, function(C, i)
    for _, s in ipairs({ -1, 1 }) do C:limb(s*13, 26, s*20, 2, 1.7, 1.5, S.IRON, { bias = .02 }); C:limb(s*20, 2, s*22, -9, 1.5, .7, S.IRON, { bias = .12 }) end -- two arms, and they end as thorns
    C:loft({ {0, 23, 16.5}, {0, 28, 16.5} }, S.IRON, { bias = .02, curve = .9 }); for k = -1, 1 do C:ball(k*11, 25.5, 1.4, 1.4, S.IRON, { bias = .3 }) end -- the band round the pillar
    C:loft({ {0, -2, 20}, {0, 5, 18}, {0, 11, 11}, {0, 15, 4} }, S.IRON, { bias = -.06, curve = .95, tex = function(u, v) return (S.fbm(u*4, v*5, 31, 3)-.5)*.3 end })
    C:loft({ {0, -5, 21.5}, {0, -1.5, 21.5} }, S.IRON, { bias = .16, curve = .9 }); for k = -3, 3 do C:limb(k*6.4, -4, k*6.9, -10 - (k%2)*2, 1.5, .5, S.IRON, { bias = .1 }) end
    for k = -2, 2 do C:dot(k*7 + 1, 4 + abs(k), S.IRON, { bias = .4 }) end; C:ball(0, 17, 2.2, 2.6, S.IRON, { bias = .1 })
  end, { noline = true })
end
print("terrain", SET)
