-- What the hero's magic looks like: --script-param set=bolt | orb | burst | pillar | stones | frost | icons
-- bolt, orb and burst have one row for each kind of light (see "bolt" of the staffs in sim/rules.gd).
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local G = dofile(ROOT .. "/art/scripts/gear.lua")(S)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local ICE = S.ramp("#0c1a2c", "#1b3a58", "#33698c", "#5fa3c0", "#a4d8e4", "#e4fbff")
local LOOK = { G.EMBER, G.GHOST, S.ramp("#2a0d10", "#5c1a14", "#a33a18", "#e08a3a", "#f4d79a", "#fffbe8"), S.ramp("#3a1206", "#7a2a08", "#c65a10", "#f39a2c", "#ffd873", "#fffbe0"), S.ramp("#1a2140", "#34457c", "#5f7fc0", "#9cc0ea", "#dcf0ff", "#ffffff"), S.ramp("#2a0610", "#5e1020", "#a02338", "#dc4a58", "#f8a0a0", "#fff0ec"),
  S.ramp("#2a0a04", "#6a1c08", "#c04810", "#ff8a24", "#ffd066", "#fff6d8"), S.ramp("#120a26", "#2c1a56", "#57389a", "#8f6ad8", "#c8b0ff", "#f6f0ff"), S.ramp("#2c0a08", "#6a1a12", "#b84a20", "#f0a040", "#ffe08c", "#fffbe8"), S.ramp("#08241c", "#125040", "#2a9070", "#5ed8a4", "#b4ffd8", "#f4fff8") }
local set = app.params.set

-- a cloud of light: heat(x, y) from 0 to 1 decides if there is a pixel and how bright it is
local function fire(C, ramp, x0, y0, x1, y1, heat)
  local levels = {}
  for y = y0, y1 do for x = x0, x1 do local v = heat(x, y); if v > .16 then local q = floor(min(.99, v)*7); levels[q] = levels[q] or {}; table.insert(levels[q], { x, y }) end end end
  for q, l in pairs(levels) do C:begin(); for _, p in ipairs(l) do C:add(p[1], p[2], 0, 0, 1, 0) end; C:finish(ramp, { flat = true, glow = q/6 }) end
end
local function save(name, w, h, n, cols, ox, oy, draw) S.sheet(ROOT, "spell_" .. name, w, h, n, cols, ox, oy, draw, { noline = true }) end

if set == "bolt" then save("bolt", 36, 20, 60, 6, 24, 10, function(C, i)
    local r, f = LOOK[i//6 + 1], i%6
    fire(C, r, -23, -9, 11, 9, function(x, y)
      if x > 0 then local d = sqrt((x/8)^2 + (y/5.4)^2); return 1.25 - d*1.1 + (S.fbm(x*.4, y*.4 + f*3, 3, 2)-.5)*.3 end
      local k = -x/23; local wide = 5.4*(1-k)^.8; local wob = sin(x*.4 + f*pi/3)*1.7*k
      return (1 - abs(y - wob)/max(.3, wide))*1.15*(1-k*.7) + (S.fbm((x + f*4)*.3, y*.5, 5, 2)-.5)*1.1*k end) end)
elseif set == "orb" then save("orb", 48, 40, 60, 6, 26, 20, function(C, i)
    local r, f = LOOK[i//6 + 1], i%6
    fire(C, r, -25, -19, 20, 19, function(x, y)
      local d = sqrt(x*x + y*y)/13; local a = math.atan(y, x); local ring = sin(a*3 + f*pi/3 - d*5)*.22
      local core = 1.25 - d*d + ring*d + (S.fbm(x*.25, y*.25 + f*2, 7, 3)-.5)*.6
      if x < 0 then local k = -x/25; core = max(core, (1 - abs(y - sin(x*.3 + f)*2)/max(.5, 11*(1-k)))*(1-k) + (S.fbm((x+f*5)*.22, y*.4, 9, 2)-.5)*.9*k) end
      return core end) end)
elseif set == "burst" then save("burst", 96, 96, 80, 8, 48, 48, function(C, i)
    local r, f = LOOK[i//8 + 1], i%8; local k = (f + .6)/8
    fire(C, r, -47, -47, 47, 47, function(x, y)
      local d = sqrt(x*x + y*y); local a = math.atan(y, x); local R = 44*(1-(1-k)^2.4)
      local wall = 1 - abs(d - R*.72)/(R*.36*(1-k*.7) + 1); local spikes = (S.fbm(cos(a)*2.4 + 5, sin(a)*2.4 + 5, 4, 3)-.42)*1.6
      local core = f < 3 and 1.5*(1 - d/(12 + f*9)) or 0
      return max(core, wall + spikes*.8 - k*.75 + (S.fbm(x*.2, y*.2, 2 + f, 2)-.5)*.7) end) end)
elseif set == "pillar" then save("pillar", 72, 136, 12, 12, 36, 128, function(C, i)
    local up = i < 3 and 0 or min(1, (i-2)/2.4); local fade = i > 8 and (i-8)/4 or 0
    fire(C, G.EMBER, -35, -127, 35, 7, function(x, y)
      local glow = (1 - sqrt((x/ (i < 3 and 14+i*4 or 28))^2 + ((y-1)/5)^2))*1.2 - fade*.6 -- the hot floor
      if up == 0 then return glow + (S.fbm(x*.3, i*2, 5, 2)-.5)*.4 end
      local h = 122*up; local k = -y/h; if k < 0 or k > 1 then return glow end
      local w = (17 - 5*k + 5*sin(k*7 + i*1.3))*(1 - k^5)*(1 - fade*.55); local wob = sin(k*6 - i*1.1)*4*k
      return max(glow, (1 - (abs(x - wob)/w)^1.6)*1.35 + (S.fbm(x*.16, (y + i*17)*.09, 8, 3)-.5)*1.3 - fade*.95 - k*.2) end) end)
elseif set == "stones" then S.sheet(ROOT, "spell_stones", 72, 52, 8, 8, 36, 46, function(C, i) -- slabs that break out of the floor
    for n = -2, 2 do local p = (i/8 + n*.23 + .5) % 1; local h = sin(p*pi)*(27 - abs(n)*5); local x = n*11 + sin(n*7)*2
      if h > 3 then C:blade(x, 2, -pi/2 + n*.16 + .12, 0, h, function(f) local k = f/h; return -4.6*(1-k*.6) - sin(n*5+f*.6), 4.6*(1-k*.75) end, function(f, k) return (k-.5)*1.6, (S.fbm(f*.2, k*3, n+4, 2)-.5)*.5 end, G.ASH) end end
    for n = 0, 6 do local a = n*2.4 + i; C:ball(cos(a)*24, -5 - abs(sin(a*1.3))*24, 1.5, 1.4, G.ASH) end end)
elseif set == "frost" then S.sheet(ROOT, "spell_frost", 48, 56, 6, 6, 24, 50, function(C, i) -- ice around a frozen enemy
    local g = min(1, (i+1)/3)
    for n = -3, 3 do local h = (30 - abs(n)*5 + (n%2)*7)*g; C:blade(n*5.6, 1, -pi/2 + n*.11, -2, h, function(f) local k = f/h; local w = k < .7 and 3.4 or 3.4*(1-(k-.7)/.3); return -w, w end, function(f, k) return k < .45 and -.7 or .6, (k > .4 and k < .5) and .34 or .08 end, ICE) end end)
else -- pictures of the eight skills, 24 x 24
  local LIST = { "whirl", "wave", "iron", "burial", "pillar", "blink", "barrier", "frost" }
  S.sheet(ROOT, "skills", 24, 24, 8, 8, 12, 12, function(C, i)
    local n = LIST[i+1]
    if n == "whirl" then for k = 0, 15 do local a, b = k/16*1.7*pi, (k+1)/16*1.7*pi; C:limb(cos(a)*8.4, sin(a)*7.4, cos(b)*8.4, sin(b)*7.4, .4 + k*.14, .5 + k*.14, S.STEEL, { bias = .06 }) end; C:limb(8.4, 1, 9.6, -7.6, 1.8, .4, S.STEEL, { bias = .2 }); C:ball(0, 0, 2.4, 3, S.CAPE)
    elseif n == "wave" then for q = 0, 3 do local h = ({ 7, 11, 15, 9 })[q+1]; C:blade(-8 + q*5.4, 9, -pi/2 + .2, 0, h, function(f) local w = 2.8*(1-f/h*.7); return -w, w end, function(f, k) return (k-.5)*1.4, 0 end, G.ASH) end; C:limb(-10, 9.4, 10, 9.4, 1.1, 1.1, G.RUST)
    elseif n == "iron" then G.helm(S.scaled(C, 1.5), "iron", 0, .4, 0, true)
    elseif n == "burial" then G.shield(S.scaled(C, .74), "coffin", 0, -2.4, 0, 1, .06); for _, s in ipairs({ -1, 1 }) do C:limb(s*5, 9.6, s*10, 6.4, 1, .4, S.LINEN, { bias = .2 }) end; C:limb(-7, 10.4, 7, 10.4, .8, .8, G.RUST)
    elseif n == "pillar" then fire(C, G.EMBER, -11, -11, 11, 11, function(x, y) local k = (11-y)/22; local w = 7*(1-k)^.7 + 1.4; return (1 - abs(x - sin(k*6)*2.4*k)/w)*1.5 - k*.35 end)
    elseif n == "blink" then for q = 0, 2 do local x = -7 + q*6.4; local r = q == 2 and S.LINEN or (q == 1 and G.PURPLE or G.BLACK); C:ball(x, -5.4, 2.4, 2.7, r); C:loft({ {x, -3, 2}, {x-.4, 3, 3}, {x-1, 9, 3.4} }, r, { tear = .3, seed = q }) end
    elseif n == "barrier" then for k = 0, 23 do local a, b = k/24*2*pi, (k+1)/24*2*pi; C:limb(cos(a)*8.6, sin(a)*9.6, cos(b)*8.6, sin(b)*9.6, 1.2, 1.2, ICE, { bias = .1 }) end; C:ball(0, -3.4, 2.4, 2.8, S.LINEN); C:loft({ {0, -1, 2}, {0, 6.6, 3.4} }, S.CAPE)
    else for k = 0, 5 do local a = k/6*2*pi + pi/6; C:limb(0, 0, cos(a)*9.6, sin(a)*9.6, 1.2, .6, ICE, { bias = .16 }); for _, s in ipairs({ -.5, .5 }) do C:limb(cos(a)*5.6, sin(a)*5.6, cos(a)*5.6 + cos(a+s*1.7)*3.4, sin(a)*5.6 + sin(a+s*1.7)*3.4, .8, .4, ICE, { bias = .1 }) end end end
  end)
end
print("spells", set)
