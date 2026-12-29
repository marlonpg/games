-- The mirrors of floors 41 to 50 and what comes off them: --script-param what=mirror|glass_things
-- mirror.png: 0 whole, 1 cracked, 2 only the frame. glass_things.png: 0-3 a thrown flame, 4 a splinter, 5-7 heaps of broken glass.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, floor, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.sqrt
local GLASS = S.ramp("#0b1018", "#131c29", "#1e2c3d", "#2e4256", "#466177", "#7291a3", "#c4dbe2")
local BRIGHT = S.ramp("#111a24", "#213343", "#3a566a", "#5f8296", "#92b3c0", "#c8dfe2", "#ffffff")
local FRAME = S.ramp("#120c09", "#241810", "#3d2a18", "#5d4224", "#806034", "#a5854e", "#cdb27a")
local EMBER = S.ramp("#7a1f0c", "#c2491f", "#e8782a", "#f7a83c", "#fff0b0")
if app.params.what == "mirror" then
  S.sheet(ROOT, "mirror", 64, 112, 3, 3, 32, 106, function(C, i)
    local function inside(x, y) return abs(x) < 15 and y > -86 and y < -6 and (y > -72 or (x/15)^2 + ((y+72)/14)^2 < 1) end
    C:begin(); for y = -88, -5 do for x = -16, 16 do if inside(x, y) then local d = (x*.9 + y*.55) % 34; C:add(x, y, 0, 0, 1, 0) end end end; C:finish(S.DARK, { flat = true, glow = 1 })
    if i < 2 then C:begin(); for y = -88, -5 do for x = -16, 16 do if inside(x, y) then
      local d = (x*.9 + y*.5 + 90) % 44; local n = S.fbm(x/9 + 4, y/13, 5, 3); C:add(x, y, 0, 0, 1, -.42 + (d < 5 and .26 or (d > 8 and d < 10 and .18 or 0)) + (n - .5)*.42 + (abs(x) > 12 and -.12 or 0) + (y > -26 and -.1 or 0)) end end end; C:finish(GLASS, { shadow = 0 }) end
    if i == 1 then local hx, hy = 4, -46; for q = 0, 8 do local a = q*.72; local x, y = hx, hy; for k = 0, 3 do local b = a + (S.hash(q, k, 3)-.5)*1.1; local x1, y1 = x + cos(b)*9, y + sin(b)*11; if inside(x1, y1) then C:limb(x, y, x1, y1, .55, .5, BRIGHT, { bias = .3, shadow = 0 }) end; x, y = x1, y1 end end end
    if i == 2 then for q = 0, 12 do local a = q/13*2*pi; local x, y = cos(a)*15, -45 + sin(a)*40; C:blade(x, y, a + pi + (S.hash(q, 1, 1)-.5)*.6, -2, 5 + S.hash(q, 2, 1)*8, function(f) local w = 3.4*(1-(f+2)/16); return -w, w end, function(f, k) return k-.5, .1 end, BRIGHT, { bias = -.1 }) end end
    for _, s in ipairs({ -1, 1 }) do -- a frame of black wood and old gold, on lion's feet
      C:limb(s*17, -72, s*17, -6, 2.8, 2.8, FRAME, { tex = function(t) return floor(t*22) % 3 == 0 and .16 or -.04 end }); C:ball(s*17, -4, 4, 3.4, FRAME, { bias = .06 }); C:limb(s*17, -2, s*21, 0, 2.6, 2, FRAME); C:ball(s*18, -40, 3.4, 5, FRAME, { bias = .1 })
    end
    for q = 0, 16 do local a = pi + q/16*pi; C:ball(cos(a)*17, -72 + sin(a)*17, 3, 3, FRAME, { bias = (q%2)*.12 }) end
    C:limb(-17, -4, 17, -4, 2.8, 2.8, FRAME, { bias = .02 }); C:ball(0, -92, 5.4, 6, FRAME, { bias = .1 }); C:ball(1.6, -92.6, 1.3, 1.2, S.DARK); C:ball(-1.8, -92.6, 1.3, 1.2, S.DARK) -- a face over the glass, worn smooth
    for _, s in ipairs({ -1, 1 }) do for q = 0, 4 do local a = -.2 - q*.32; C:ball(s*(5 + cos(a)*7), -91 + sin(a)*5 + q*.4, 2.4, 1.8, FRAME, { bias = .04 + (q%2)*.08 }) end end
  end, {})
else
  S.sheet(ROOT, "glass_things", 64, 64, 8, 8, 32, 40, function(C, i)
    if i < 4 then local s = sin(i*pi/2)
      for q = 5, 0, -1 do C:ball(-q*3.4, s*sin(q*1.1)*2.4, max(.9, 5 - q*.8), max(.8, 4.2 - q*.7), EMBER, { flat = true, glow = .3 + (5-q)*.1, lit = true }) end; C:ball(1, 0, 2.8, 2.4, EMBER, { flat = true, glow = 1, lit = true })
    elseif i == 4 then C:blade(0, 0, 0, -11, 11, function(f) local k = (f+11)/22; local w = 3.2*(k < .3 and k/.3 or (1-k)/.7); return -w, w*.7 end, function(f, k) return k < .5 and -.6 or .6, abs(k-.45) < .12 and .4 or .08 end, BRIGHT, {})
    else for q = 0, 15 do local x = -21 + S.hash(q, i, 4)*42; local up = S.hash(q, i, 5); C:blade(x, 0, up > .62 and -pi/2 + (S.hash(q, i, 6)-.5)*1.3 or (S.hash(q, i, 7)-.5)*.3 + (q%2)*pi, -1, 3 + S.hash(q, i, 8)*8, function(f) local w = 2.6*(1-(f+1)/12); return -w, w*.6 end, function(f, k) return k < .5 and -.6 or .6, abs(k-.5) < .14 and .3 or -.02 end, BRIGHT, { bias = -.06 + S.hash(q, i, 9)*.14 }) end end
  end, {})
end
