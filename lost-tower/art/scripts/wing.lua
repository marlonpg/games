-- Paints a wing of a floor (sim/wings.gd): shafts, galleries, flooded tunnels, chasms, ramparts.
--   wing:level=floor12:part=wall|ground:index=1
-- Everything that is no room is rock. Far inside the rock nothing is painted: the game shows black there.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local NAME, PART, INDEX = app.params.level, app.params.part, tonumber(app.params.index or "1")
local fh = io.open(ROOT .. "/art/levels.json"); local LV = json.decode(fh:read("a"))[NAME]; fh:close()
local Q = LV.wings[INDEX]
local X0, Y0 = floor(Q.x + .5), floor(Q.top)
local X1, Y1 = floor(Q.x + Q.w + .5), floor(Q.bottom)
local W, H = X1 - X0, Y1 - Y0
local FLOOR = tonumber(NAME:match("%d+"))
local CRYPT, KITCHEN, WAR, GLASS, GARDEN, FORGE = FLOOR < 21, FLOOR > 20 and FLOOR < 31, FLOOR > 30 and FLOOR < 41, FLOOR > 40 and FLOOR < 51, FLOOR > 50 and FLOOR < 61, FLOOR > 60 and FLOOR < 71
local COURT = FLOOR > 90
local DEAD = COURT and dofile(ROOT .. "/art/scripts/court.lua")(S)
local CATHEDRAL = FLOOR > 80 and FLOOR < 91
local LIBRARY = FLOOR > 70 and FLOOR < 81
local STONE = COURT and DEAD.stone(FLOOR-90) or CATHEDRAL and S.ramp("#070405", "#100a0c", "#1c1114", "#2b1b1e", "#3d282b", "#53393b", "#6e5050", "#8d6c69", "#b0918a") or LIBRARY and S.ramp("#060508", "#0d0b11", "#16131c", "#221d29", "#312a38", "#443b4a", "#5d5361", "#7b707c", "#a0959e") or FORGE and S.ramp("#080607", "#120d0d", "#1e1616", "#2c2120", "#3d2f2c", "#523f3a", "#6c554d", "#8a7065", "#ab9284") or GARDEN and S.ramp("#08070a", "#110f12", "#1c191c", "#2a2628", "#3a3535", "#4f4946", "#69615a", "#877f72", "#aaa291") or WAR and S.ramp("#07080d", "#0f1119", "#191c27", "#262a37", "#363b4a", "#4a5060", "#636a79", "#818894", "#a5abb3") or GLASS and S.ramp("#07060b", "#0f0d15", "#191622", "#262231", "#373143", "#4d4559", "#696072", "#8a8190", "#b3aab4") or KITCHEN and S.ramp("#080605", "#110c0a", "#1c1410", "#2a1f18", "#3a2b22", "#4d3b2f", "#655041", "#826a56", "#a48a72") or S.ramp("#060809", "#0b1213", "#121d1f", "#1c2b2e", "#28393c", "#384c4e", "#4d6262", "#6b807c", "#93a49c")
local MOSS = COURT and DEAD.moss(FLOOR-90) or CATHEDRAL and S.ramp("#0c0808", "#181010", "#281b19", "#3b2a26", "#523d36", "#6e564b", "#8f7566") or LIBRARY and S.ramp("#0b090a", "#161214", "#241e20", "#362e2e", "#4c4240", "#665a55", "#867971") or FORGE and S.ramp("#0a0908", "#151210", "#231d19", "#352c26", "#4b3f36", "#655649", "#85735f") or GARDEN and S.ramp("#100c08", "#1d170c", "#2f2611", "#463a18", "#645425", "#877339", "#ab9655") or KITCHEN and S.ramp("#120c06", "#20160b", "#342410", "#4c3718", "#6b5026", "#8f7040", "#b3945f") or WAR and S.ramp("#262b38", "#3c4454", "#5a6474", "#808c9a", "#a9b4be", "#cdd5da", "#eaeff0") or GLASS and S.ramp("#1a1620", "#2a2432", "#40384a", "#5c5266", "#7f7488", "#a69cac", "#cfc7d0") or S.ramp("#080d0b", "#101a15", "#1a2a20", "#28402f", "#3d5a41", "#5d7a58", "#8a9f7c")
local SILVER = S.ramp("#15141c", "#282633", "#42404f", "#65626f", "#8f8b94", "#bab6ba", "#e6e2e0")
local SLIME = S.ramp("#0b100d", "#141f13", "#22331c", "#374b28", "#536a38", "#7c8e54")
local SNOW = S.ramp("#3a4252", "#5a6474", "#808c9a", "#a9b4be", "#cdd5da", "#eef2f2")
local C = S.canvas(W, H, -X0, -Y0)
local kit = dofile(ROOT .. "/art/scripts/kit.lua")(S, C, MOSS, H)
local rnd = function(i, s) return S.hash(floor(i), floor(s or 0), 91 + INDEX) end
local G = 304
local rooms, sky, pools = Q.rooms, Q.sky or {}, {}
for _, b in ipairs(LV.basins or {}) do if b.x >= X0-1 and b.x + b.w <= X1+1 then pools[#pools+1] = b end end

local function inside(x, y, list) for _, r in ipairs(list) do if x >= r[1] and x < r[1]+r[3] and y >= r[2] and y < r[2]+r[4] then return r end end end
-- how far a stone is from the next open place, and where that lies
local open = {}
for _, r in ipairs(rooms) do open[#open+1] = r end
open[#open+1] = { X0-300, 32, 300, 272 }; open[#open+1] = { X1, 32, 300, 272 }
local function away(x, y)
  local best, bx, by = 999, 0, 0
  for _, r in ipairs(open) do
    local dx = x < r[1] and r[1]-x or (x >= r[1]+r[3] and r[1]+r[3]-1-x or 0)
    local dy = y < r[2] and r[2]-y or (y >= r[2]+r[4] and r[2]+r[4]-1-y or 0)
    local d = max(abs(dx), abs(dy)) + min(abs(dx), abs(dy))*.4
    if d < best then best, bx, by = d, dx, dy end
  end
  return best, bx, by
end
local function paint(mask, stone, ramp, from, to)
  local here, right = {}, {}
  local function at(col, x, y) local v = col[y]; if not v then v = { stone(x-X0, y) }; col[y] = v end; return v end
  for x = max(X0, floor(from or X0)), min(X1-1, floor(to or X1)) do
    for y = Y0, Y1-1 do
      local m, cx, cy = mask(x, y)
      if m then
        local v = at(here, x, y); local h, tone, d, rough = v[1], v[2], v[3], v[4]
        local nx, ny = (h - at(right, x+1, y)[1])*.42 + (cx or 0), (h - at(here, x, y+1)[1])*.42 + (cy or 0)
        local l = sqrt(nx*nx + ny*ny + 1)
        local k = (y-Y0)*W + x-X0
        C.R[k], C.X[k], C.Y[k], C.Z[k], C.E[k] = ramp, nx/l, ny/l, 1/l, nil
        C.B[k] = m + (tone-.5)*.2 + (rough and (rough-.5)*.18 or 0) - (d < .9 and .2 or 0)
      end
    end
    here, right = right, {}
  end
end
local function hole(x0, x1, y0, y1) C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do C:add(x, y, 0, 0, 1, 0) end end; C:finish(S.DARK, { shadow = .8 }) end
local function vault(cx, hw, top, base) C:begin(); for y = floor(top), floor(base) do for x = floor(cx-hw), floor(cx+hw) do local dx = abs(x+.5-cx); if y > top+hw or sqrt(dx*dx + (y+.5-top-hw)^2) < hw then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(S.DARK, { shadow = .8 }) end
local function block(x0, y0, x1, y1, ramp, bias)
  C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do
    C:add(x, y, 0, y == floor(y0) and -.8 or (y == floor(y1) and .7 or 0), .7, (S.fbm(x/14, y/2.2, 27, 2)-.5)*.34) end end
  C:finish(ramp, { bias = bias or 0 })
end
local function chain(x, y0, y1, b) for y = floor(y0), floor(y1), 4 do C:ball(x, y, (y//4)%2 == 0 and 1.8 or 1, 2.6, S.IRON, { bias = b or -.05 }) end end
local function ring(cx, cy, r, a0, a1, w, n, b) -- cut stones along a bow
  for k = 0, n-1 do local p, q = a0 + (a1-a0)*k/n + .02, a0 + (a1-a0)*(k+1)/n - .02; local m = (p+q)/2
    C:loft({ {cx+cos(p)*r, cy+sin(p)*r, w}, {cx+cos(m)*(r+.6), cy+sin(m)*(r+.6), w}, {cx+cos(q)*r, cy+sin(q)*r, w} }, STONE, { bias = b + (rnd(k, cx)-.5)*.16, curve = .7 }) end end
local function pier(x, y0, y1, w, b) local y = y0
  while y < y1 do local h = min(y1-y, 15 + floor(rnd(y, x)*7)); C:loft({ {x, y, w}, {x, y+h-1, w} }, STONE, { bias = b + (rnd(y, x+1)-.5)*.16, curve = .92, tex = function(u, v) return (S.fbm(u*3 + x, (y+v*h)/5, 80, 3)-.5)*.34 - (v > .9 and .16 or 0) end }); y = y + h end end
local function niche(x, base, what)
  vault(x, 14, base-38, base); ring(x, base-24, 17, pi, 2*pi, 3.6, 7, .02)
  C:loft({ {x-19, base+2, 3}, {x+19, base+2, 3} }, STONE, { bias = .1 })
  if what < .45 then kit.skull(x-3, base-6, .9); kit.skull(x+7, base-5, .7)
  elseif what < .6 then kit.candle(x+4, base-1, 8); kit.skull(x-5, base-6, .8)
  elseif what < .8 then C:loft({ {x, base-29, 3.4}, {x, base-18, 6}, {x+1, base-1, 7} }, S.HOOD, { bias = -.28, fold = { 2, .4, 1 } }); C:ball(x, base-31, 3.8, 4.4, S.BONE, { bias = -.3 }) end end
local function keg(x, y) C:loft({ {x, y-26, 7}, {x, y-13, 10}, {x, y, 7.6} }, S.WOOD, { bias = -.08, tex = function(u, v) return (abs(v-.2) < .05 or abs(v-.8) < .05) and -.34 or (abs(sin(u*8)) < .16 and -.14 or 0) end }) end
local function wooden(x0, x1, y0, b) -- boards on beams
  for x = x0, x1-3, 13 do local e = min(x1, x+12); block(x, y0 + (rnd(x, y0) > .85 and 1 or 0), e, y0+5, S.WOOD, .02 + (rnd(x, 7)-.5)*.16 + (b or 0)) end
  block(x0, y0+6, x1, y0+10, S.WOOD, -.14)
  for x = x0+14, x1-8, 62 do C:limb(x, y0+11, x - (x - x0 < 40 and 12 or -12), y0+24, 2.2, 2, S.WOOD, { bias = -.16 }) end
end

local GROWS -- the gardens have their own plants, also in the wings
if GARDEN or FORGE or LIBRARY or CATHEDRAL or COURT then GROWS = dofile(ROOT .. (COURT and "/art/scripts/court.lua" or CATHEDRAL and "/art/scripts/cathedral.lua" or FORGE and "/art/scripts/forge.lua" or LIBRARY and "/art/scripts/library.lua" or "/art/scripts/gardens.lua"))(S, C, STONE, W, LV, function() return {} end, rnd, kit, block, hole, function() end); kit.growth, kit.vine = GROWS.growth, GROWS.vine end
local pits = {}
for _, p in ipairs(LV.pits or {}) do if p.x >= X0-1 and p.x + p.w <= X1+1 then pits[#pits+1] = p end end
local function pit_at(x) for _, p in ipairs(pits) do if x > p.x-60 and x < p.x+p.w+60 then return p.y end end end
local function depth(y) return y > 520 and .0009*(y-520) or 0 end

if PART == "ground" then
  local rock = kit.courses(211 + INDEX, 12, 18, 16, 36, W, Y0-20, Y1+20)
  local ledge = kit.courses(230 + INDEX, 9, 12, 13, 26, W, Y0-20, Y1+20)
  paint(function(x, y)
    if inside(x, y, rooms) then return end
    local d, dx, dy = away(x, y)
    d = d + (S.fbm(x/11, y/11, 5, 2)-.5)*6
    if d > 56 then return end
    local b = .08 - min(.72, d*.0145)
    if dy < 0 and dx == 0 then b = b + (dy > -4 and .24 or .02) elseif dy > 0 and dx == 0 then b = b - .26 end -- the light falls from above
    local p = pit_at(x); if p then b = b - max(0, (y - p + 200)*.0042); if y > p and dy < 0 then return end end -- nobody has seen the ground down there
    return b, d < 5 and (dx > 0 and .55 or (dx < 0 and -.55 or 0)) or 0, d < 5 and dy > 0 and .4 or 0
  end, rock, STONE)
  local own = Q.solids or {}
  for n, r in ipairs(own) do
    local x0, x1, y0, y1 = r[1], r[1]+r[3], r[2], r[2]+r[4]
    if r[3] <= 16 or r[4] > 60 and (r[3] == 60) then -- a stair: worn edges, and the wall under it is one piece
      local function top(x) for _, q in ipairs(own) do if x > q[1] and x < q[1]+q[3] and q[2]+q[4] > y1-2 then return q[2] end end end
      local left, right = top(x0-2) or y1, top(x1+2) or y1
      paint(function(x, y)
        if x < x0 or x >= x1 or y < y0 or y >= y1 then return end
        local d = y-y0; local b = .06 - min(.6, d*.0036)
        if d < 2 then b = b + .3 elseif d < 4 then b = b - .16 end
        return b, d < 8 and ((x < x0+2 and left > y0+1) and -.7 or (x >= x1-2 and right > y0+1) and .7) or 0, 0
      end, ledge, STONE, x0-1, x1+1)
      if S.hash(n, 3, 8) > .6 then kit.growth(floor(x0), floor(x1), y0, 30 + floor(x0), .4) end
    elseif r[4] == 18 then -- the floor of a storey: stone on top, beams under it
      paint(function(x, y)
        if x < x0 or x >= x1 or y < y0 then return end
        local d, e = y-y0, min(x-x0, x1-1-x)
        if y >= y1 - (e < 5 and 4 or 0) + 3*S.fbm(x/8, n, 36, 2) then return end
        return .12 + (d < 3 and .24 or 0) - d*.02, e < 4 and (x-x0 < 4 and -.55 or .55) or 0, 0
      end, ledge, STONE, x0-1, x1+1)
      for x = x0+16, x1-10, 44 do block(x, y1-1, x+8, y1+5, S.WOOD, -.12) end
      kit.growth(floor(x0)+3, floor(x1)-3, y0, 30 + floor(x0), .4)
      for k = 1, floor(r[3]/90) do kit.vine(x0 + 8 + rnd(k, n+40)*(r[3]-16), y1+1, 8 + floor(rnd(k, n+41)*20), k+n) end
    elseif LIBRARY then
      GROWS.stands(floor(x0), floor(y0), floor(x1), floor(y1), n*17 + INDEX, r[4] > 60 and 27 or 20); kit.growth(floor(x0)+3, floor(x1)-3, y0, 30 + floor(x0), .4)
    else
      local hangs = not inside(x0+2, y0-3, rooms)
      local pit = y1 > G+300 -- a pillar that stands down there
      paint(function(x, y) if x >= x0 and x < x1 and y >= y0 and y < y1 then
        local e = min(x-x0, x1-1-x); local z = hangs and y1-1-y or y-y0
        if e + z*1.1 < 7*S.fbm(x/6, y/6, 12, 2) then return end
        if pit and e < 5*S.fbm(x0, y/9, 13, 3) - 1.4 then return end
        return .1 + ((not hangs and y < y0+3) and .24 or 0) - min(.8, (y-y0)*(pit and .0042 or .006)), e < 5 and (x-x0 < 5 and -.55 or .55) or 0, 0 end end, ledge, STONE, x0-1, x1+1)
      if not hangs then kit.growth(floor(x0)+3, floor(x1)-3, y0, 30 + floor(x0), .45) end
    end
  end
  for _, q in ipairs(Q.ropes or {}) do -- two ropes, and posts that hold them
    local a, b, sag = q[1], q[2], q[3]
    local function at(t, up) return G + 4*sag*t*(1-t) - up end
    for _, x in ipairs({ a-6, b+6 }) do C:loft({ {x, G-46, 3}, {x, G-20, 3.6}, {x, G+2, 4.4} }, S.WOOD, { bias = -.02 }); C:limb(x-3, G-40, x+3, G-40, 1.6, 1.6, S.LINEN, { bias = -.2 }) end
    for k = 0, floor((b-a)/6) do local t, u = k*6/(b-a), min(1, (k+1)*6/(b-a))
      C:limb(a+(b-a)*t, at(t, 38 - 9*4*t*(1-t)), a+(b-a)*u, at(u, 38 - 9*4*u*(1-u)), 1.2, 1.2, S.LINEN, { bias = -.22 })
      C:limb(a+(b-a)*t, at(t, -9), a+(b-a)*u, at(u, -9), 1.1, 1.1, S.LINEN, { bias = -.32 })
      if k%5 == 2 then C:limb(a+(b-a)*t, at(t, 36 - 9*4*t*(1-t)), a+(b-a)*t, at(t, -8), .8, .8, S.LINEN, { bias = -.3 }) end end
  end
  for i, r in ipairs(Q.planks or {}) do
    local x0, x1, y0 = floor(r[1]), floor(r[1]+r[3]), floor(r[2])
    local wood = r[3] > 100 or r[3] < 40 or WAR and Q.kind ~= "ramparts" or r[3] == 90
    if wood then wooden(x0, x1, y0)
    else
      local left = not inside(x0-6, y0+4, rooms)
      paint(function(x, y)
        if x < x0-2 or x >= x1+2 or y < y0 then return end
        local e = min(x-x0+2, x1+2-x); local far = left and x1-x or x-x0
        local th = 10 + 12*S.fbm(x/9, i*7, 70, 3)*min(1, e/14) + max(0, far-46)*.55
        if y < y0 + th then return .14 + (y < y0+3 and .25 or 0) - (y-y0)*.019, (x < x0+3 and -.6 or 0) + (x > x1-4 and .6 or 0), 0 end
      end, ledge, STONE, x0-3, x1+3)
      kit.growth(x0, x1, y0, 40+i, .5)
      kit.vine(x0+8+rnd(i,1)*20, y0+8, 14 + floor(rnd(i,2)*24), i); if rnd(i, 3) > .5 then kit.vine(x1-10-rnd(i,3)*18, y0+8, 10 + floor(rnd(i,4)*18), i+5) end
    end
  end
  -- what grows, lies and hangs at the edges of the rooms
  for i, r in ipairs(rooms) do if not (pit_at(r[1]+r[3]/2) and r[2]+r[4] > pit_at(r[1]+r[3]/2)) then
    local x0, x1, y1 = floor(r[1]), floor(r[1]+r[3]), floor(r[2]+r[4])
    local from
    for x = x0, x1 do
      local solid = x < x1 and not inside(x, y1+2, rooms)
      if solid and not from then from = x elseif not solid and from then
        if y1 <= G+1 or #pools == 0 then kit.growth(from+2, x-3, y1, 77+i, GLASS and .3 or .46) end
        for k = 1, floor((x-from)/76) do local px = from + 10 + rnd(k, i+30)*(x-from-20)
          if S.hash(k, i, 33) > .6 then kit.skull(px, y1-4, .8); C:limb(px+7, y1-1.4, px+15, y1-1, .9, .9, S.BONE, { bias = -.12 })
          else for j = 1, 3 do C:ball(px + j*5 - 8, y1-1 - (j%2), 2.5 + rnd(k*j,31)*2.4, 2 + rnd(k*j,32)*1.4, STONE, { bias = .06 }) end end end
        from = nil end
    end
    if not inside(r[1]+r[3]/2, r[2]+2, sky) then for k = 1, floor(r[3]/60) do local px = x0 + 6 + rnd(k, i+50)*(r[3]-12); if not inside(px, r[2]-3, rooms) then kit.vine(px, r[2]+1, 8 + floor(rnd(k, i+51)^2*46), k+i) end end end
  end end

else
  local wall = kit.courses(299 + FLOOR + INDEX, 13, 21, 20, 46, W, Y0-20, Y1+20)
  paint(function(x, y)
    local r = inside(x, y, rooms); if not r or inside(x, y, sky) then return end
    local b = -.12 - (KITCHEN and S.fbm(x/60, y/40, 71, 3)*.14 or 0)
    if Q.kind == "chasm" and y > G-30 then b = b - (y-G+30)*.0021 elseif y > G then b = b - .05 - depth(y) end
    if y - r[2] < 30 and not inside(x, r[2]-3, rooms) then b = b - (30-y+r[2])*.007 end
    if Q.kind == "stacks" then b = b + .03; for _, q in ipairs(Q.solids) do -- the shadow of a case on the wall behind it
      local d = max(q[1]-x, x-q[1]-q[3], q[2]-y, 0); if d < 20 then b = b - .34*(1-d/20) end end end
    for _, p in ipairs(pools) do if x >= p.x and x < p.x+p.w and y > p.y - 3 and y < p.bottom then b = b + (y < p.y+1 and .2 or -.05) end end
    return b
  end, wall, STONE)
  for i, r in ipairs(rooms) do
    local x0, y0, w, h = floor(r[1]), floor(r[2]), floor(r[3]), floor(r[4])
    local x1, y1, cx = x0+w, y0+h, x0+w/2
    local wet = false; for _, p in ipairs(pools) do if p.x < x1 and p.x + p.w > x0 and p.y < y1 and p.bottom > y0 then wet = true end end
    if Q.kind == "stacks" then -- bare stone: what has books in it here stands in his way
      if w > 200 then
        for k, q in ipairs(Q.solids) do for y = y0+50, q[2]-110, 126 do niche(q[1]+q[3]*(.3+.4*rnd(k, y)), y, rnd(k, y+3)) end end end
    elseif LIBRARY and not wet and w > 60 and h > 100 and not (Q.kind == "chasm" and y0 >= G) then GROWS.lined(x0, y0, x1, y1, FLOOR + i*3)
    elseif (CATHEDRAL or COURT) and not wet and w > 60 and h > 100 and not inside(cx, y0+2, sky) and not (Q.kind == "chasm" and y0 >= G) then GROWS.lined(x0, y0, x1, y1, FLOOR + i*3) else
    if inside(cx, y0+2, sky) then
      if y1 < G and h > 300 then -- the wall you walk on: merlons with snow, poles with torn flags
        for x = x0+8, x1-34, 58 do
          local gap = false; for _, q in ipairs(rooms) do if q ~= r and q[2] == y1 and x+34 > q[1] and x < q[1]+q[3] then gap = true end end
          if not gap then local t = 34 + floor(rnd(x, 3)*8) - (rnd(x, 4) > .8 and 16 or 0)
            for yy = y1-t, y1-1, 12 do for k = 0, 1 do local bx = x + k*17 - ((yy//12)%2)*3; block(bx, yy, min(x+33, bx+16), min(y1-1, yy+11), STONE, -.12 + (rnd(bx, yy)-.5)*.16) end end
            C:limb(x+1, y1-t, x+32, y1-t, 2.2, 2, SNOW, { bias = -.1 }); block(x+33, y1-14, x+57, y1-1, STONE, -.2)
            if rnd(x, 9) > .62 then C:limb(x+17, y1-t, x+15, y1-t-86, 1.6, 1.2, S.WOOD, { bias = -.04 }); C:loft({ {x+16, y1-t-80, 12}, {x+30, y1-t-76, 11}, {x+46, y1-t-68 + rnd(x, 2)*10, 9} }, S.CAPE, { fold = { 2.4, .5, x }, tear = .5, seed = x, bias = -.1 }) end end
        end
      end
    elseif w >= 300 and h < 200 then -- a gallery: piers and round vaults
      local n = max(2, floor(w/150 + .5)); local s = w/n
      for k = 0, n do local x = x0 + k*s; if k > 0 and k < n then
        if WAR and y1 > G+20 then -- the sappers held the roof up with wood
          for _, d in ipairs({ -1, 1 }) do C:limb(x+d*2, y0+8, x+d*3, y1, 4, 4.6, S.WOOD, { bias = -.1 }) end; C:limb(x-34, y0+6, x+34, y0+6, 4.4, 4.4, S.WOOD, { bias = -.04 }); C:limb(x-5, y0+34, x-26, y0+9, 2.6, 2.4, S.WOOD, { bias = -.14 }); C:limb(x+5, y0+34, x+26, y0+9, 2.6, 2.4, S.WOOD, { bias = -.14 })
        else pier(x, y0+min(44, h*.4), y1, GLASS and 9 or 11, -.06); C:loft({ {x-15, y0+min(44, h*.4), 4}, {x+15, y0+min(44, h*.4), 4} }, STONE, { bias = .06 }); C:loft({ {x-14, y1-4, 5}, {x+14, y1-4, 5} }, STONE, { bias = .04 }) end end
        if k < n and not (WAR and y1 > G+20) then local rr = s/2-4; local sq = min(1, (min(44, h*.4)-4)/rr)
          for j = 0, 12 do local a, b = pi + j/13*pi + .02, pi + (j+1)/13*pi - .02; C:loft({ {x+s/2+cos(a)*rr, y0+min(44, h*.4)+sin(a)*rr*sq, 4.6}, {x+s/2+cos(b)*rr, y0+min(44, h*.4)+sin(b)*rr*sq, 4.6} }, STONE, { bias = -.02 + (rnd(j, x)-.5)*.16, curve = .7 }) end end
        if k < n then local m = x + s/2; local t = rnd(k, i*5+2)
          if GLASS then -- a mirror in a silver frame, blind with age
            vault(m, 20, y1-104, y1-22); C:begin(); for yy = floor(y1-102), floor(y1-24) do for xx = floor(m-18), floor(m+18) do local dx = abs(xx+.5-m); if yy > y1-84 or sqrt(dx*dx + (yy-y1+84)^2) < 18 then C:add(xx, yy, .1*sin(yy/9), 0, 1, .1*sin((xx+yy)*.16) + (S.fbm(xx/9, yy/14, k, 3)-.5)*.5) end end end; C:finish(S.ramp("#0c0e16", "#171b28", "#262d3d", "#3a4456", "#566377"), { bias = -.5 })
            for j = 0, 9 do local a, b = pi + j/10*pi, pi + (j+1)/10*pi; C:limb(m+cos(a)*20, y1-84+sin(a)*20, m+cos(b)*20, y1-84+sin(b)*20, 2.2, 2.2, SILVER, { bias = -.06 }) end; for _, d in ipairs({ -1, 1 }) do C:limb(m+d*20, y1-84, m+d*20, y1-22, 2.2, 2.2, SILVER, { bias = -.06 }) end; C:limb(m-22, y1-21, m+22, y1-21, 2.6, 2.6, SILVER, { bias = -.02 })
          elseif t < .5 then niche(m, y1 - 40 - floor(rnd(k, 3)*10), rnd(k, i+8))
          elseif t < .66 then for _, q in ipairs({ {-16, 8}, {-4, 13}, {9, 9} }) do chain(m+q[1], y0+4, y0+q[2]*5, -.12); if KITCHEN then C:limb(m+q[1], y0+q[2]*5, m+q[1]+4, y0+q[2]*5+6, 1.4, 1, S.IRON) end end
          elseif t < .84 and CRYPT then hole(m-18, m+18, y1-74, y1-46); for x = m-14, m+14, 7 do C:limb(x, y1-74, x, y1-46, 1.3, 1.3, S.IRON) end; C:loft({ {m, y1-45, 5}, {m+1, y1-24, 6}, {m, y1, 9} }, SLIME, { fold = { 3, .5, k }, bias = -.12, curve = .6 })
          elseif KITCHEN then vault(m, 17, y1-58, y1-1); ring(m, y1-41, 21, pi, 2*pi, 4.4, 8, .02); for yy = y1-40, y1-8, 13 do for _, d in ipairs({ -1, 1 }) do block(m+d*21-4, yy, m+d*21+4, yy+11, STONE, (rnd(yy, m)-.5)*.16) end end
          elseif WAR then keg(m-12, y1-1); keg(m+9, y1-1); C:loft({ {m+28, y1-14, 4}, {m+30, y1-6, 9}, {m+29, y1, 9} }, S.LINEN, { bias = -.24, fold = { 2, .3, 2 } })
          else kit.vine(m, y0+30, 50, k) end end end
    elseif h > 250 and y1 > G-1 and Q.kind ~= "chasm" and w < 720 and w > 100 then -- a shaft: rings of cut stone, holes where beams were, dead men in the wall
      for y = y0+70, y1-60, 118 do C:loft({ {x0, y, 4.6}, {x1, y, 4.6} }, STONE, { bias = -.02, curve = .7 }); C:loft({ {x0, y+9, 2.6}, {x1, y+9, 2.6} }, STONE, { bias = -.12 })
        for k = 0, floor(w/85)-1 do local x = x0 + w*(k+.5)/floor(w/85) + (rnd(k, y+9)-.5)*20; local t = rnd(k, y)
          if t < .4 then niche(x, y-14, rnd(k, y+3)) elseif t < .62 then hole(x-6, x+6, y-36, y-22); C:loft({ {x-8, y-20, 2.4}, {x+8, y-20, 2.4} }, STONE, { bias = .06 }) elseif t < .74 and GLASS then C:limb(x, y-44, x, y-16, 9, 9, SILVER, { bias = -.3 }) end end end
      local a = x0 + w*(.34 + .3*rnd(i, 5)); chain(a, y0, y0 + h*.45, -.1); C:limb(a, y0+h*.45, a+4, y0+h*.45+6, 1.6, 1, S.IRON)
      if CRYPT then for k = 0, 2 do local x = x0 + 20 + rnd(k, 14)*(w-40); C:loft({ {x, y0+30+k*60, 3}, {x+2, y0+110+k*70, 5}, {x, y0+190+k*70, 2} }, SLIME, { fold = { 3, .5, k }, bias = -.16, curve = .6 }) end end
      if WAR then for k = 0, 1 do local y = y0 + 100 + k*170; if y < y1-60 then C:limb(x0, y, x1, y+16, 4.6, 4.6, S.WOOD, { bias = -.2 }); C:limb(x0, y+60, x1, y+34, 4, 4, S.WOOD, { bias = -.24 }) end end end
    elseif Q.kind == "chasm" and y1 > G+60 then -- piers of the old bridge, lower and lower into the dark
      local n = max(1, floor(w/170)); for k = 1, n do local x = x0 + w*k/(n+1)
        for y = y0+36, y0+230, 15 do C:loft({ {x, y, 20}, {x, y+14, 20} }, STONE, { bias = -.2 - (y-y0)*.0028 + (rnd(y, x)-.5)*.12, curve = .8 }) end
        for j = 0, 5 do local dx = (rnd(j, x)-.5)*40; C:ball(x+dx, y0+34 - rnd(j, x+1)*7, 6, 5, STONE, { bias = -.22 }) end end
      for _, q in ipairs({ .2, .52, .83 }) do chain(x0 + w*q, y0-200, y0 + 60 + 130*rnd(q*100, 5), -.24) end
    elseif h < G and w > 40 then -- the ways in and out: one pilaster, one niche
      if w > 120 then pier(x0+w*.5, y0, y1, 11, -.06); C:loft({ {x0+w*.5-16, y0+16, 5}, {x0+w*.5+16, y0+16, 5} }, STONE, { bias = .05 }); niche(x0+w*.22, y1-44, rnd(i, 4)) end
    end
    end
    if not LIBRARY and not CATHEDRAL and not COURT and Q.kind == "chasm" and y0 < 0 and w > 500 then for x = x0+110, x1-60, 170 do niche(x, 200, rnd(x, 6)); pier(x+85, y0+20, G, 12, -.1); C:loft({ {x+68, 40, 5}, {x+102, 40, 5} }, STONE, { bias = .03 }) end; C:loft({ {x0, 60, 4.6}, {x1, 60, 4.6} }, STONE, { bias = -.02 }) end
  end
  for _, q in ipairs(LV.ovens or {}) do if q[1] > X0 and q[1] < X1 and q[5] then local x, y, w = q[1]+q[2]/2, q[5], q[2]/2-6 -- mouths that breathe fire
    vault(x, w, y-66, y-1); ring(x, y-66+w, w+5, pi, 2*pi, 5, 10, .02); for yy = y-66+w, y-14, 14 do for _, d in ipairs({ -1, 1 }) do block(x+d*(w+5)-4, yy, x+d*(w+5)+4, yy+12, STONE, (rnd(yy, x)-.5)*.16) end end
    for d = -w+4, w-4, 7 do C:limb(x+d, y-14, x+d, y-1, 1.3, 1.3, S.IRON) end; C:limb(x-w, y-14, x+w, y-14, 1.6, 1.6, S.IRON); for k = 0, 9 do C:dot(floor(x-w+4 + rnd(k, x)*(2*w-8)), floor(y-3-rnd(k, 5)*4), S.FIRE, { flat = true, glow = .2 + .3*rnd(k, 6) }) end end end
end

if PART == "ground" then for _, p in ipairs(pits) do -- the dark comes up out of the pit, denser and denser
  for y = floor(p.y-190), Y1-1 do local k = (y - p.y + 190)/190
    for x = floor(p.x), floor(p.x+p.w)-1 do if S.hash(x, y, 17)*.5 + S.fbm(x/19, y/6, 41, 2)*.5 < k*(p.iron and .5 or 1.02) and inside(x, y, rooms) then C:dot(x, y, S.DARK, { flat = true, glow = .1 }) end end end end end
local img, nor = Image(W, H, ColorMode.RGB), Image(W, H, ColorMode.RGB)
C:render(img, nor, 0, 0, { noline = true })
local out = NAME .. "_wing" .. INDEX .. "_" .. PART
img:saveAs(ROOT .. "/assets/sprites/" .. out .. ".png"); nor:saveAs(ROOT .. "/assets/sprites/" .. out .. "_n.png")
local s = Sprite(W, H); s:newCel(s.layers[1], 1, img, Point(0,0)); s:saveAs(ROOT .. "/art/src/" .. out .. ".aseprite")
print(out)
