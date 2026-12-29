-- What hangs, stands and lies in the Black Library (floors 71 to 80). Used by level.lua and wing.lua.
-- Desks, piles of books, lamps, loose shelves and ladders are Blender pictures: view/library_view.gd puts them there.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local BLACK = S.ramp("#060406", "#0d090c", "#171013", "#23191a", "#332523", "#48352e", "#634a3e", "#836655")
local PAPER = S.ramp("#15120f", "#27211b", "#40372c", "#5e5241", "#80725b", "#a3957a", "#c6b99b", "#e2d8bd")
local INK = S.ramp("#040309", "#090713", "#110d20", "#1c1632", "#2c234b", "#443869", "#66588d")
local BRASS = S.ramp("#120c06", "#24190c", "#3f2c14", "#604520", "#866431", "#b08a4a", "#d8b878")
local WAX = S.ramp("#1a0606", "#360b0b", "#5c1412", "#8a221b", "#b43c2c", "#d8674c")
local SPINES = { S.ramp("#0b0606", "#180c0b", "#291412", "#3d1e1a", "#552b24", "#703d32"), S.ramp("#06080a", "#0d1216", "#172026", "#223038", "#31434d", "#455b66"), S.ramp("#080906", "#11140c", "#1d2215", "#2b3220", "#3d452e", "#545d40"), S.ramp("#090609", "#130d14", "#20161f", "#30212f", "#443042", "#5c4458"), S.ramp("#0b0805", "#17110a", "#271d11", "#3a2c1a", "#524027", "#6e5738"), S.ramp("#08080a", "#111114", "#1c1c20", "#2a2a2f", "#3b3b41", "#515158") }
local K = {}

-- one row of books on a board. Some lean, some lie, some are gone, and now and then somebody left his head there
local function row(x0, x1, y, h, seed, b, full)
  local x, i = x0 + 1, 0
  while x < x1 - 3 do
    i = i + 1; local r, w = S.hash(i, seed, 11), 3 + floor(S.hash(i, seed, 12)*4.2)
    if r > (full or .9) then x = x + 5 + floor(S.hash(i, seed, 13)*13)
    elseif r > .865 and x + 15 < x1 then for k = 0, 1 + floor(S.hash(i, seed, 14)*3) do local l = 6 + S.hash(i, k, 15)*2.4; C:loft({ {x+7.6, y-2.4-k*3.6, l}, {x+7.6, y-k*3.6, l} }, SPINES[1 + floor(S.hash(i, k, 16)*5.99)], { bias = b, curve = .4 }) end; x = x + 17
    elseif r > .853 and h > 17 and x + 13 < x1 then kit.skull(x+6, y-5, .8, nil, b - .08); x = x + 14
    else
      local top = y - h + 3 + floor(S.hash(i, seed, 17)*min(8, h*.36)); local lean = S.hash(i, seed, 18) > .9 and 2.6 or 0; local ramp = SPINES[1 + floor(S.hash(i, floor(seed/3), 19)*5.99)]
      if x + w > x1 then break end
      local band = S.hash(i, seed, 20)
      C:loft({ {x+w/2+lean, top, w/2}, {x+w/2, y, w/2} }, ramp, { bias = b + (S.hash(i, seed, 21)-.5)*.16, curve = .85, tex = function(u, v) return (abs(v-.16) < .035 or abs(v-.84) < .035) and .2 or 0 end })
      if band > .8 and w > 4 then for yy = top+5, top+8 do C:dot(floor(x+w/2+lean*.6), floor(yy), BRASS, { flat = true, glow = .16 }) end end
      x = x + w + (lean > 0 and 3 or 0)
    end
  end
end
-- a case of black wood, from the floor to y0
function K.case(x0, y0, x1, y1, seed, b, tall)
  b = b or 0; tall = tall or 25
  hole(x0+2, x1-3, y0+3, y1-1)
  local bays = max(1, floor((x1-x0)/62 + .4)); local s = (x1-x0-4)/bays
  local n = max(1, floor((y1-y0-6)/tall + .3)); local h = (y1-y0-6)/n
  for k = 1, n do local y = floor(y0 + 4 + k*h)
    for j = 0, bays-1 do row(floor(x0+4+j*s), floor(x0+1+(j+1)*s), y-1, h-3, seed + k*31 + j*7, b - .1 - min(.24, (y-y0)*.0006), .93) end
    block(x0+2, y, x1-3, y+2, BLACK, b + .06) end
  for j = 0, bays do local x = x0 + 2 + j*s; C:limb(x, y0+2, x, y1-1, 2, 2, BLACK, { bias = b + .02 }) end
  block(x0, y0, x1-1, y0+3, BLACK, b + .26); C:limb(x0+1, y0+5, x1-2, y0+5, 1.2, 1.2, BLACK, { bias = b - .1 })
end
-- a case that stands in his way. It must never look like the shelves on the wall: posts of paler wood, a heavy top, a foot, brass
local OAK = S.ramp("#0d0806", "#1d120d", "#352116", "#523322", "#734a31", "#976844", "#bd8e62")
function K.stands(x0, y0, x1, y1, seed, tall)
  local high = y1 - y0 > 60; local p = high and 5 or 3
  K.case(x0+p, y0+3, x1-p, y1-3, seed, high and .06 or .05, tall)
  local n = high and max(1, floor((x1-x0)/90 + .5)) or 1
  for k = 0, n do local x = k == 0 and x0+p or k == n and x1-1-p or x0 + (x1-x0)*k/n; local w = (k == 0 or k == n) and p or p-1.6
    C:loft({ {x, y0+4, w}, {x, y1-1, w} }, OAK, { bias = high and .1 or .02, curve = .8, tex = function(u, v) return (S.fbm(u*3 + x, (y0+v*(y1-y0))/22, 61, 3)-.5)*.3 - (abs(u) < .22 and .16 or 0) end })
    if high then for y = y0+22, y1-20, 54 do C:loft({ {x, y, w+.8}, {x, y+4, w+.8} }, BRASS, { bias = -.02, curve = .8 }) end end end
  local t = high and 7 or 4
  block(x0-2, y0, x1+1, y0+t, OAK, .16); C:limb(x0-1, y0+t+2, x1, y0+t+2, 1.4, 1.4, S.DARK, { flat = true })
  if high then block(x0-1, y1-9, x1, y1-1, OAK, -.02) end
end
local function eye(x, y, r, look) -- it has only just opened, in the ink
  C:ball(x, y+1, r*1.7, r*1.25, INK, { bias = -.1 }); for k = 0, 7 do local a = k/8*2*pi + r; C:limb(x+cos(a)*r, y+sin(a)*r*.8, x+cos(a)*r*(1.9+rnd(k, x)), y+sin(a)*r*(1.5+rnd(k, y)), 1.6, .4, INK, { bias = -.04 }) end
  C:ball(x, y, r, r*.72, PAPER, { bias = -.06 }); C:ball(x+look, y, r*.46, r*.5, S.DARK, { flat = true }); C:dot(floor(x+look-1), floor(y-1), PAPER, { flat = true, glow = .8 })
  C:limb(x-r-1, y-1, x, y-r*.8, 1.4, 1.6, INK, { bias = .06 }); C:limb(x, y-r*.8, x+r+1, y-1, 1.6, 1.4, INK, { bias = .06 }) end
local function sheet(x, y, s, a, b) C:loft({ {x, y, 3.6*s}, {x+sin(a)*5*s, y+9*s, 3.8*s} }, PAPER, { bias = b or -.14, curve = .3, tex = function(u, v) return (floor(v*7)%2 == 0 and abs(u) < .7) and -.16 or 0 end }) end
local function script(x0, y0, w, n, seed, ramp, g) for k = 0, n-1 do local x = x0; while x < x0 + w - rnd(k, seed)*w*.3 do local l = 2 + floor(S.hash(floor(x), k, seed)*6); for j = 0, l do if S.hash(floor(x)+j, k, seed+1) > .22 then C:dot(floor(x+j), floor(y0 + k*6 + sin((x+j)*1.7)*1.3), ramp, { flat = true, glow = g }) end end; x = x + l + 3 end end end

function K.behind()
  for i, q in ipairs(list("greatshelves")) do K.case(q[1], 42, q[1]+q[2], 303, 50 + i, -.13, 29); for x = q[1]+6, q[1]+q[2]-6, 118 do C:loft({ {x, 40, 5}, {x, 52, 7}, {x, 60, 4} }, BLACK, { bias = .02 }) end end
  for i, q in ipairs(list("shelves")) do local x, w = q[1], q[2]; K.case(x, 92, x+w, 303, floor(x), -.12)
    C:limb(x-3, 90, x+w+2, 90, 3, 3, BLACK, { bias = .04 }); C:loft({ {x+w/2, 74, 5}, {x+w/2, 82, 16}, {x+w/2, 88, w/2-6} }, BLACK, { bias = -.06, curve = .4 }); C:ball(x+w/2, 80, 5, 4, BRASS, { bias = -.16 }) end
  for i, q in ipairs(list("drawers")) do local x, w = q[1], q[2] -- one little drawer for everybody who was ever here
    block(x, 80, x+w, 303, BLACK, -.14); C:limb(x-3, 78, x+w+3, 78, 3, 3, BLACK, { bias = .06 })
    for yy = 86, 284, 17 do for xx = x+4, x+w-20, 20 do local r = rnd(xx, yy); local o = r > .93 and 5 or 0
      block(xx, yy, xx+17, yy+14, BLACK, -.05 + (r-.5)*.14 + o*.012); if o > 0 then hole(xx+1, xx+16, yy-1, yy+2); for k = 0, 3 do sheet(xx+4+k*3, yy-7+rnd(k, xx)*4, .5, rnd(k, yy)-.5, -.1) end end
      block(xx+5, yy+3, xx+12, yy+6, PAPER, -.24); C:ball(xx+8.5, yy+10, 1.4, 1.2, BRASS, { bias = .02 }) end end end
  for i, x in ipairs(list("portraits")) do -- the readers before him. Somebody took their eyes
    block(x-25, 104, x+25, 178, BRASS, -.2); block(x-21, 108, x+21, 174, S.HOOD, -.3); C:loft({ {x, 128, 8}, {x, 146, 15}, {x, 173, 19} }, S.HOOD, { bias = -.16, fold = { 2, .4, x } }); C:ball(x, 130, 7.4, 9.4, S.BONE, { bias = -.24 }); C:ball(x, 122, 8, 5, S.HOOD, { bias = -.1 })
    for _, s in ipairs({ -1, 1 }) do C:ball(x+s*3, 129, 2.2, 1.7, S.DARK, { flat = true }); C:limb(x+s*3, 130, x+s*3.6, 143+rnd(x, s)*8, .8, .5, INK, { flat = true, glow = .1 }) end; C:limb(x, 92, x-14, 104, .8, .8, S.IRON); C:limb(x, 92, x+14, 104, .8, .8, S.IRON) end
  for i, x in ipairs(list("globes")) do C:limb(x, 262, x, 303, 2.6, 3.4, BRASS, { bias = -.1 }); C:loft({ {x-14, 301, 2}, {x+14, 301, 2} }, BRASS, { bias = -.06 }); C:ball(x, 244, 21, 21, PAPER, { bias = -.3 }); for k = 0, 90 do local a, r = rnd(k, x)*2*pi, sqrt(rnd(k, x+1))*17; C:dot(floor(x+cos(a)*r), floor(244+sin(a)*r), INK, { flat = true, glow = .1 }) end
    for k = 0, 11 do local a, b = k/12*2*pi, (k+1)/12*2*pi; C:limb(x+cos(a)*24*.4, 244+sin(a)*24, x+cos(b)*24*.4, 244+sin(b)*24, 1.2, 1.2, BRASS, { bias = .02 }) end end
  for i, x in ipairs(list("quills")) do -- a pen that writes, and nobody holds it
    script(x-32, 150, 74, 7, x, INK, .34); C:limb(x+18, 189, x+30, 160, 1, 1.4, PAPER, { bias = .1 }); C:loft({ {x+30, 162, 1}, {x+36, 146, 5}, {x+45, 126, 1} }, PAPER, { bias = .02 }); C:limb(x+42, 188, x+44, 228, 1.4, .6, INK, { bias = -.04 }) end
  for i, x in ipairs(list("names")) do script(x-44, 116, 96, 14, x+3, WAX, .3); for k = 0, 4 do local px = x-40+rnd(k, x)*86; C:limb(px, 196, px+1, 206+rnd(k, 4)*48, 1, .4, WAX, { flat = true, glow = .2 }) end end
  for i, x in ipairs(list("faces")) do for k = 0, 3 do local px, py = x-40+k*27, 134+(k%2)*24; block(px-10, py-14, px+10, py+15, PAPER, -.26); C:ball(px, py-2, 5.4, 7, INK, { bias = .02 }); for _, s in ipairs({ -1, 1 }) do C:dot(floor(px+s*2), floor(py-3), PAPER, { flat = true, glow = .4 }) end; C:limb(px-3, py+3, px+3, py+3+(k%2)*2, .7, .7, PAPER, { bias = -.1 }); C:limb(px, py-15, px, py-17, 1.2, 1.2, S.IRON) end end
  for i, x in ipairs(list("hands")) do for k = 0, 6 do local px, py = x-50+k*17, 128+rnd(k, x)*70; C:ball(px, py, 4, 4.6, INK, { bias = .02 }); for f = -2, 2 do local a = -pi/2+f*.36+(rnd(k, 5)-.5); C:limb(px+cos(a)*3, py+sin(a)*3, px+cos(a)*(9-abs(f)), py+sin(a)*(9-abs(f)), 1.3, 1, INK, { bias = .04 }) end; C:limb(px, py+4, px+1, py+14+rnd(k, 9)*20, 1.2, .4, INK, { bias = -.06 }) end end
  for i, q in ipairs(list("eyes")) do local x, y = q[1], q[2]; for k = 0, 4 + i%3 do eye(x + (rnd(k, x)-.5)*66, y + (rnd(k, x+1)-.5)*50, k == 0 and 9 or 3 + rnd(k, 7)*3.4, (rnd(k, 8)-.5)*3) end end
  for i, x in ipairs(list("sewnchair")) do -- the chair where they helped him not to read any more
    for _, s in ipairs({ -1, 1 }) do C:limb(x+s*17, 206, x+s*18, 303, 3.4, 3.8, BLACK, { bias = -.02 }); C:limb(x+s*18, 262, x+s*30, 264, 3, 3, BLACK, { bias = .06 }); C:limb(x+s*29, 264, x+s*28, 303, 2.6, 2.8, BLACK); C:limb(x+s*24, 257, x+s*24, 270, 2, 2, BRASS, { bias = -.1 }) end
    C:loft({ {x, 204, 15}, {x, 262, 16} }, WAX, { bias = -.32, curve = .4 }); block(x-20, 268, x+20, 276, BLACK, .1); for k = 0, 9 do local a, b = k/10*2*pi, (k+1)/10*2*pi; C:limb(x+cos(a)*10, 196+sin(a)*8, x+cos(b)*10, 196+sin(b)*8, 1.4, 1.4, S.IRON, { bias = .02 }) end
    C:loft({ {x+48, 268, 12}, {x+48, 271, 12} }, BRASS, { bias = .08 }); C:limb(x+48, 272, x+48, 303, 2, 3, BLACK); for _, s in ipairs({ -1, 1 }) do C:loft({ {x+48+s*5, 264, 3.6}, {x+48+s*5, 267, 3} }, S.BONE, { bias = -.06 }); for k = -1, 1 do C:limb(x+48+s*5+k*2, 265, x+48+s*5+k*2.4, 269, .6, .5, S.DARK, { flat = true }) end end; C:limb(x+40, 262, x+58, 258, .7, .5, S.IRON, { bias = .3 }) end
  for i, q in ipairs(list("skins")) do local x, w = q[1], q[2] -- vellum on a line. There are letters on it already
    C:limb(x-6, 108, x+w+6, 111, 1, 1, S.LINEN, { bias = -.2 }); local n = max(2, floor(w/42)); for k = 0, n-1 do local px = x + (k+.5)*w/n; C:loft({ {px, 110, 9}, {px-1, 122, 15}, {px+1, 146, 13}, {px-2, 166, 16}, {px, 180, 7} }, S.BONE, { bias = -.3, curve = .3, tear = .3, seed = k+x, fold = { 2, .2, k } }); script(px-8, 126, 18, 6, k+x, INK, .2); for _, s in ipairs({ -1, 1 }) do C:limb(px+s*13, 164, px+s*18, 186, 3, 1.4, S.BONE, { bias = -.32 }) end; C:limb(px-6, 107, px-6, 113, 1.4, 1.2, BLACK, { bias = .2 }); C:limb(px+6, 107, px+6, 113, 1.4, 1.2, BLACK, { bias = .2 }) end end
  for i, q in ipairs(list("threads")) do local x, w = q[1], q[2]; for k = 0, 9 do local a, b = x + rnd(k, x)*w, x + rnd(k, x+1)*w; local ya, yb = 40, 120 + rnd(k, x+2)*130; for j = 0, 7 do local t0, t1 = j/8, (j+1)/8; C:limb(a+(b-a)*t0, ya+(yb-ya)*t0+18*sin(t0*pi), a+(b-a)*t1, ya+(yb-ya)*t1+18*sin(t1*pi), .7, .7, WAX, { bias = -.2 }) end; if k%3 == 0 then sheet(b, yb-2, 1.3, rnd(k, 3)-.5, -.14) elseif k%3 == 1 then C:limb(b, yb, b+1, yb+11, .9, .4, S.IRON, { bias = .24 }) end end end
  for i, x in ipairs(list("presses")) do -- it presses books. Books, mostly
    for _, s in ipairs({ -1, 1 }) do C:limb(x+s*30, 168, x+s*30, 303, 5, 6, BLACK, { bias = .02 }) end; block(x-40, 158, x+40, 172, BLACK, .1); for y = 174, 226, 5 do C:limb(x-5, y, x+5, y+2.4, 1.8, 1.8, S.IRON, { bias = .02 }) end; C:limb(x-24, 206, x+24, 200, 2, 2, S.IRON, { bias = .1 }); C:ball(x-25, 206, 3.4, 3.4, S.IRON); C:ball(x+25, 200, 3.4, 3.4, S.IRON)
    block(x-25, 228, x+25, 238, BLACK, .14); for k = 0, 4 do C:loft({ {x, 241+k*6, 19-k%2*3}, {x, 245+k*6, 19-k%2*3} }, SPINES[1+(k+i)%6], { bias = .02, curve = .3 }) end; block(x-38, 272, x+38, 284, BLACK, .12); C:loft({ {x+16, 284, 3}, {x+17, 303, 7} }, WAX, { bias = -.24 }) end
  for i, q in ipairs(list("leaves")) do local x, w = q[1], q[2]; for k = 0, floor(w/7) do local px, py = x + rnd(k, x)*w, 60 + rnd(k, x+1)^.7*210; sheet(px, py, .8 + rnd(k, 4)*.6, (rnd(k, 5)-.5)*3, -.2 + rnd(k, 6)*.12) end end
  for i, q in ipairs(list("dust")) do local x, w = q[1], q[2]; for k = 0, floor(w/16) do local px = x + rnd(k, x)*w; for j = 0, 26 do C:dot(floor(px + (rnd(j, k)-.5)*9 + j*.2), floor(44 + j*7 + rnd(j, k+1)*6), STONE, { flat = true, glow = .16 + .1*rnd(j, 3) }) end end end
  for i, x in ipairs(list("ladders")) do for _, s in ipairs({ 0, 13 }) do C:limb(x+s, 76, x+s+24, 303, 1.8, 2, BLACK, { bias = .16 }) end; for y = 88, 296, 13 do C:limb(x+(y-76)*.106, y, x+13+(y-76)*.106, y, 1.4, 1.4, BLACK, { bias = .1 }) end end
end

function K.front()
  for i, x in ipairs(list("barrels")) do -- ink, enough for everything that will ever happen
    for _, d in ipairs({ {-19, 0}, {17, 0}, {-1, -31} }) do local bx, by = x+d[1], 303+d[2]; C:loft({ {bx, by-31, 12}, {bx, by-16, 17}, {bx, by, 13} }, BLACK, { bias = .02, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.3 or (abs(sin(u*8)) < .16 and -.12 or 0) end }) end
    C:ball(x-1, 252, 3, 3, BRASS); C:limb(x-1, 254, x-2, 303, 1.8, 2.6, INK, { bias = .1 }); C:loft({ {x-30, 303, 1.4}, {x+34, 303, 1.4} }, INK, { bias = .1 }) end
  for i, x in ipairs(list("drips")) do for k = 0, 5 do local px, l = x-20+k*8+rnd(k, x)*4, 40+rnd(k, x+1)^2*150; C:limb(px, 34, px+rnd(k, 2)*2, 34+l, 2.2, .8, INK, { bias = .04 }); C:ball(px+1, 35+l, 1.7, 2.6, INK, { bias = .16 }) end end
  for i, x in ipairs(list("candles")) do for k = 0, 4 do kit.candle(x-14+k*7, 303, 6+floor(rnd(k, x)*12)) end; C:loft({ {x-19, 303, 1.6}, {x+19, 303, 1.6} }, PAPER, { bias = -.1 }) end
  for i, x in ipairs(list("openbook")) do script(x-60, 130, 120, 16, x, INK, .4) end
end
-- black boards, and a carpet that was red
function K.soil()
  C:begin(); for x = 0, W-1 do for y = 304, 310 do local p = x % 61; local n = S.fbm(x/16, y/1.6, 43, 3); C:add(x, y, p < 1 and -.6 or (p > 59 and .6 or 0), y == 304 and -.8 or (y == 310 and .7 or 0), .7, (n-.5)*.6 + (y == 304 and .14 or 0) - (p < 1 and .4 or 0)) end end; C:finish(BLACK, { bias = .06 })
  for i = 0, floor(W/330) do local a = 60 + i*330 + rnd(i, 140)*110; local b = a + 90 + rnd(i, 141)*110; if b < W then C:begin(); for x = floor(a), floor(b) do for y = 303, 306 do local e = min(x-a, b-x); if e > 5*S.fbm(x/2, y, 44, 2) + (y-303) then C:add(x, y, 0, y == 303 and -.8 or 0, .7, (S.fbm(x/5, y/2, 45, 2)-.5)*.6 + ((y == 304 and x%9 < 4) and .2 or 0)) end end end; C:finish(WAX, { bias = -.3 }); for x = floor(a), floor(a)+6, 2 do C:limb(x, 304, x-4, 306, .6, .4, WAX, { bias = -.2 }) end end end
end
-- dust and scraps of paper instead of moss
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/23, seed, 60, 3); if n > 1 - dens then local k = (n-1+dens)/dens; if S.hash(x, 3, seed) < .16 + k*.5 then C:ball(x, y - k*1.4*S.hash(x, 1, seed), 1.6 + S.hash(x, 2, seed), .9 + k*.6, STONE, { bias = .14, shadow = .3 }) end end
    if S.hash(x, 7, seed) > .972 then local a = (S.hash(x, 8, seed)-.5)*1.2; C:limb(x-3, y-.6-abs(a), x+3, y-.6+a*.4, 1, .8, PAPER, { bias = -.16 }) end end end
function K.vine(x, y, len, seed) local h = S.hash(floor(seed), 2, 71); if h > .62 or len < 10 then return end -- threads, and ribbons that marked a page
  C:limb(x, y, x+(h-.3)*6, y+len, .7, .6, h > .3 and WAX or S.LINEN, { bias = -.24 }); if h > .3 then sheet(x+(h-.3)*6, y+len-1, .9, h*2-1, -.2) end end
-- the walls of a wing: shelves up to the roof, with one bay of stone now and then
function K.lined(x0, y0, x1, y1, seed)
  local x = x0 + 4; local i = 0; while x < x1 - 34 do i = i + 1; local w = min(x1 - 4 - x, 74 + floor(S.hash(i, seed, 81)*70)); if x1 - x - w < 40 then w = x1 - 4 - x end; if S.hash(i, seed, 82) < .84 then K.case(x, y0+6+floor(S.hash(i, seed, 83)*26), x+w, y1, seed*7+i, -.17, 27) end; x = x + w + 5 end end
return K
end
