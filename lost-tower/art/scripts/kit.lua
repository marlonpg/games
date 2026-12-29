-- Pieces that the floors and the great tower share: courses of stone, plants, skulls and candles.
return function(S, C, MOSS, H)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
-- Irregular courses of stone. Returns height and tone at a point.
local function courses(seed, hmin, hmax, wmin, wmax, width, ya, yb)
  local rows, rowat, y = {}, {}, floor(ya or -20)
  while y < (yb or H + 40) do
    local h = hmin + floor(S.hash(y, seed, 1)*(hmax-hmin+1)); local r = { y = y, h = h, at = {} }
    local x = -40 - floor(S.hash(y, seed, 2)*wmax)
    while x < width + 40 do
      local w = wmin + floor(S.hash(x, y, seed+3)*(wmax-wmin+1))
      local b = { x, w, S.hash(x, y, seed+4), S.hash(x, y, seed+5) }
      for i = x, x+w-1 do r.at[i] = b end
      x = x + w
    end
    rows[#rows+1] = r
    for i = y, y+h-1 do rowat[i] = r end
    y = y + h
  end
  return function(x, y)
    local wx, wy = x + (S.noise(x/8, y/8, seed+6)-.5)*3.6, y + (S.noise(x/9, y/9, seed+7)-.5)*3.2
    local r = rowat[floor(wy)]; if not r then return 0, .5, 9 end
    local b = r.at[floor(wx)]; if not b then return 0, .5, 9 end
    local d = min(wx-b[1], b[1]+b[2]-wx, wy-r.y, r.y+r.h-wy)
    local e = max(0, min(1, d/3.2)); e = e*e*(3-2*e)
    local rough = S.fbm(x/4.6, y/4.6, seed+8, 3)
    local h = e*(2.3 + b[3]*1.8) + (rough-.5)*2.6*e
    if b[4] > .8 then -- a crack through this stone
      local c = abs((wx-b[1]) - b[2]*.5 - sin((wy-r.y)*.9 + b[3]*9)*2.2 - (wy-r.y-r.h/2)*(b[3]-.5)); if c < .8 then h = h - 1.6 end
    end
    return h, b[3], d, rough
  end
end

local function leaf(x, y, v, s)
  local a = S.hash(floor(x*3), floor(y*3), 12)*6.28
  C:begin()
  for _, o in ipairs(s and { {0,0},{1,0},{0,1},{1,1},{2,1},{1,2} } or { {0,0},{1,0},{0,1} }) do C:add(x+o[1], y+o[2], cos(a)*.6 + (o[1]-.5)*.3, -.45 + o[2]*.4, .65, v) end
  C:finish(MOSS, { shadow = .8 })
end
local function vine(x, y, len, seed)
  local px = x
  for i = 0, len do
    local sx = x + sin(i*.21 + seed)*2.6 + sin(i*.07 + seed*2)*3
    C:limb(px, y+i-1, sx, y+i, .6, .6, MOSS, { bias = -.22 }); px = sx
    if S.hash(i, seed, 5) > .46 then leaf(sx + (i%2 == 0 and -2 or 1), y+i, .02 + .3*S.hash(i, seed, 6) - i/len*.12, S.hash(i, seed, 7) > .55) end
  end
end
local function growth(x0, x1, y, seed, dens) -- grass and moss along a ledge
  for x = x0, x1 do
    local n = S.fbm(x/17, seed, 60, 3)
    if n > 1 - dens then
      local k = (n - 1 + dens)/dens
      for i = 1, 1 + floor(k*3) do
        local h = 2 + S.hash(x, i, seed)*7*k
        C:limb(x, y+1, x + (S.hash(x, i, seed+1)-.5)*5, y - h, .7, .35, MOSS, { bias = -.05 + .25*S.hash(x, i, seed+2), shadow = .3 })
      end
      for j = 0, floor(S.hash(x, 9, seed)*7*k) do if S.hash(x, j, seed+4) > .35 then leaf(x, y + j, .18 - j*.03, false) end end
      if S.hash(x, 3, seed) > .955 then vine(x, y+2, 10 + floor(S.hash(x, 4, seed)*30), x % 17) end
    end
  end
end
local function skull(x, y, s, ramp, b)
  ramp = ramp or S.BONE; b = b or 0
  C:limb(x-1, y+4*s, x+2, y+4*s, 2.2*s, 2*s, ramp, { bias = b-.16 }); C:ball(x, y, 5*s, 4.6*s, ramp, { bias = b-.08 })
  C:ball(x-1.6*s, y+.8, 1.4*s, 1.5*s, S.DARK); C:ball(x+2.6*s, y+.8, 1.3*s, 1.5*s, S.DARK)
end
local function candle(x, y, h)
  C:limb(x, y-h, x, y, 1.7, 1.9, S.LINEN, { bias = -.05 })
  C:rows(floor(x)-1, floor(y-h)-5, { ".o.", ".y.", "yWy", ".W." }, { o = { S.FIRE, .3 }, y = { S.FIRE, .65 }, W = { S.FIRE, 1 } })
end
return { courses = courses, leaf = leaf, vine = vine, growth = growth, skull = skull, candle = candle }
end
