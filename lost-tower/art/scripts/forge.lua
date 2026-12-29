-- What hangs, stands and glows in the Ember Forge (floors 61 to 70). Used by level.lua and wing.lua.
-- Hearths, racks, wheels, ladles, anvils and coal are Blender pictures: view/forge_view.gd puts them there.
return function(S, C, STONE, W, LV, list, rnd, kit, block, hole, line)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local IRON = S.ramp("#090b10", "#12151c", "#1d222c", "#2c333f", "#404957", "#586374", "#78869a", "#a2b0c0")
local RUST = S.ramp("#100907", "#20120c", "#371f14", "#54301e", "#76482a", "#9a6539", "#bd8850")
local SOOT = S.ramp("#060506", "#0d0b0c", "#171415", "#231e1f", "#322b2b", "#443b3a", "#5c504d")
local COAL = S.ramp("#050506", "#0c0c0f", "#17171b", "#26262b", "#3b3a40", "#5a585e")
local EMBER = S.ramp("#3c0f08", "#6e1d0b", "#a83a10", "#db661c", "#f59a37", "#ffd27a", "#fff0c0")
local HIDE = S.ramp("#120907", "#24130d", "#3c2217", "#583423", "#785036", "#9b7050")
local SAND = S.ramp("#120e0b", "#221b14", "#372c20", "#51422f", "#6f5c42", "#8f7a5a")
local K = {}

local function links(x0, y0, x1, y1, r, ramp, b) -- a real chain: one link seen from the front, one from the side
  local n = max(1, floor(sqrt((x1-x0)^2 + (y1-y0)^2)/(r*2.3))); local a = math.atan(y1-y0, x1-x0)
  for i = 0, n do local t = i/n; local x, y = x0+(x1-x0)*t, y0+(y1-y0)*t
    if i%2 == 0 then for j = 0, 9 do local p, q = j/10*2*pi, (j+1)/10*2*pi; local function at(z) local u, v = cos(z)*r*1.55, sin(z)*r*.95; return x+u*cos(a)-v*sin(a), y+u*sin(a)+v*cos(a) end; local ax, ay = at(p); local bx, by = at(q); C:limb(ax, ay, bx, by, r*.36, r*.36, ramp, { bias = b }) end
    else C:limb(x-cos(a)*r*1.4, y-sin(a)*r*1.4, x+cos(a)*r*1.4, y+sin(a)*r*1.4, r*.42, r*.42, ramp, { bias = b+.08 }) end end end
local function hook(x, y, s, b) C:limb(x, y, x, y+5, 1.4, 1.4, IRON, { bias = b }); for i = 0, 6 do local p, q = -pi/2 + i/7*pi*1.35, -pi/2 + (i+1)/7*pi*1.35; C:limb(x+cos(p)*4.4*s, y+9.4+sin(p)*4.4, x+cos(q)*4.4*s, y+9.4+sin(q)*4.4, 1.4-i*.1, 1.3-i*.1, IRON, { bias = b+.06 }) end end
local function rivets(x0, y0, x1, y1, n, b) for i = 0, n do local t = i/n; C:ball(x0+(x1-x0)*t, y0+(y1-y0)*t, 1.2, 1.2, IRON, { bias = b or .2 }) end end
local function pipe(x0, x1, y, r, seed) -- hot air for the fires
  C:limb(x0, y, x1, y, r, r, RUST, { bias = -.1, tex = function(t, s) return (S.fbm(t*(x1-x0)/9, seed, 14, 2)-.5)*.5 end })
  for x = x0, x1, 58 do C:limb(x, y-r-1, x, y+r+1, 2.4, 2.4, IRON, { bias = .02 }); rivets(x, y-r+1, x, y+r-1, 2, .22) end end
local function glow(x0, y0, x1, y1, k) for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do local n = S.fbm(x/5, y/4, 31, 3); if n > .34 then C:dot(x, y, EMBER, { flat = true, glow = k*(.4 + n) }) end end end end

function K.behind()
  for i, q in ipairs(list("hugechain")) do local x, l = q[1], q[2] -- it goes on through the whole floor. Something at its end still pulls
    for k = 0, floor(l/520) do local a, b = x + k*520, min(W-60, x + (k+1)*520); for j = 0, 9 do local t0, t1 = j/10, (j+1)/10; local function sag(t) return 66 + 74*(1-(2*t-1)^2) end; links(a+(b-a)*t0, sag(t0), a+(b-a)*t1, sag(t1), 8.5, IRON, -.14) end; C:ball(a, 64, 13, 13, STONE, { bias = .02 }); C:ball(a, 64, 6, 6, IRON, { bias = .1 }) end end
  for i, q in ipairs(list("pipes")) do local x, w = q[1], q[2]; local y = 74 + (i%2)*10
    pipe(x, x+w, y, 9, x); pipe(x+24, x+w-30, y+23, 5, x+9); for _, d in ipairs({ .18, .7 }) do local px = x + w*d; C:limb(px, y+20, px, 152 + rnd(i, d*10)*40, 4, 4, RUST, { bias = -.14 }); C:ball(px, 154 + rnd(i, d*10)*40, 5, 4, IRON, { bias = -.02 }) end
    local vx = x + w*.46; for k = 0, 11 do local a, b = k/12*2*pi, (k+1)/12*2*pi; C:limb(vx+cos(a)*8, y+cos(a)*0+sin(a)*8, vx+cos(b)*8, y+sin(b)*8, 1.5, 1.5, IRON, { bias = .12 }) end; for k = 0, 1 do local a = k/2*pi+.4; C:limb(vx-cos(a)*8, y-sin(a)*8, vx+cos(a)*8, y+sin(a)*8, 1.1, 1.1, IRON, { bias = .06 }) end
    for k = 0, 2 do local dx = x + 40 + rnd(k, x)*(w-80); C:limb(dx, y+9, dx+1, y+18+rnd(k, x+1)*30, 1, .5, RUST, { bias = -.2 }) end end
  for i, q in ipairs(list("wallchains")) do local x, k = q[1], q[2] -- on some of them somebody still hangs
    for s = -1, 1, 2 do C:ball(x+s*22, 118, 5, 5, IRON, { bias = .04 }); C:ball(x+s*22, 118, 1.8, 1.8, IRON, { bias = .26 }) end
    if k == 1 then for s = -1, 1, 2 do links(x+s*22, 122, x+s*13, 158, 2.4, RUST, -.04); C:limb(x+s*13, 160, x+s*5, 176, 1.4, 1.2, S.BONE, { bias = -.24 }); C:ball(x+s*13, 160, 2.8, 2.2, IRON, { bias = .06 }) end
      kit.skull(x+2, 172, 1, nil, -.16); C:limb(x, 180, x-1, 214, 1.7, 1.4, S.BONE, { bias = -.24 }); for r = 0, 4 do C:limb(x-7+r*.6, 185+r*5, x+7-r*.6, 184+r*5, 1, .9, S.BONE, { bias = -.22 }) end; C:loft({ {x-1, 212, 6}, {x-2, 226, 7}, {x-1, 244, 5} }, HIDE, { bias = -.16, fold = { 2, .4, 1 }, tear = .5, seed = i }); for s = -1, 1, 2 do C:limb(x+s*3, 238, x+s*4, 264, 1.4, 1.1, S.BONE, { bias = -.26 }) end
    else links(x-22, 122, x-26, 196, 2.6, RUST, -.02); hook(x-26, 198, 1, 0); links(x+22, 122, x+20, 170, 2.6, RUST, -.06); for j = 0, 9 do local a, b = j/10*2*pi, (j+1)/10*2*pi; C:limb(x+20+cos(a)*6, 180+sin(a)*6, x+20+cos(b)*6, 180+sin(b)*6, 1.5, 1.5, IRON, { bias = .04 }) end end end
  for i, x in ipairs(list("bellowsbig")) do -- as high as a house. Six men pulled at it
    C:loft({ {x, 126, 40}, {x, 138, 46}, {x, 146, 42} }, S.WOOD, { bias = -.08, curve = .5 }); for j = 0, 6 do local y = 150 + j*13; local w = 30 + (j%2)*9; C:loft({ {x, y, w}, {x, y+6, w+7}, {x, y+13, w} }, HIDE, { bias = -.06 - (j%2)*.06, curve = .9, tex = function(u, v) return sin(u*24)*.09 + (S.fbm(u*5, v*3, x+j, 2)-.5)*.4 end }) end
    C:loft({ {x, 242, 42}, {x, 252, 47}, {x, 262, 40} }, S.WOOD, { bias = -.02, curve = .5 }); for s = -1, 1, 2 do C:limb(x+s*50, 60, x+s*50, 303, 4, 5, S.WOOD, { bias = -.12 }) end; C:limb(x-56, 118, x+56, 118, 4.4, 4.4, S.WOOD, { bias = .02 }); rivets(x-36, 134, x+36, 134, 6); rivets(x-38, 252, x+38, 252, 6)
    C:loft({ {x, 262, 13}, {x+4, 276, 8}, {x+16, 292, 6} }, IRON, { bias = .02 }); links(x-50, 62, x-22, 118, 3, RUST, -.1); links(x+50, 62, x+22, 118, 3, RUST, -.1); C:loft({ {x-2, 196, 3}, {x+3, 206, 5}, {x, 218, 2} }, S.DARK, { flat = true }) end -- a hole somebody made with a knife
  for i, q in ipairs(list("handprint")) do local x, y = q[1], q[2] -- burned into the stone, and too big
    C:ball(x, y, 15, 17, SOOT, { bias = -.2, flat = true, glow = .16 }); for f = -2, 2 do local a = -pi/2 + f*.3; local l = 32 - abs(f)*4; C:limb(x+cos(a)*13, y+sin(a)*13, x+cos(a)*l, y+sin(a)*l, 4.4, 3.4, SOOT, { flat = true, glow = .14 }) end; for k = 0, 8 do C:limb(x-12+k*3, y+8, x-12+k*3+rnd(k, 2)*3, y+22+rnd(k, x)*24, 1, .4, SOOT, { flat = true, glow = .12 }) end; for k = 0, 12 do C:dot(floor(x-11+rnd(k, 5)*22), floor(y-12+rnd(k, 6)*26), EMBER, { flat = true, glow = .3 }) end end
  for i, q in ipairs(list("banners")) do local x = q[1] -- the King's order, nailed to the wall so that he does not forget
    C:limb(x-24, 86, x+24, 86, 1.8, 1.8, IRON); C:loft({ {x, 88, 20}, {x-1, 130, 19.6}, {x+1, 176, 18} }, S.CAPE, { fold = { 2.8, .5, x }, tear = .4, seed = x, bias = -.14, curve = .4 })
    C:rows(x-8, 104, { "g...g.g...g...g.", "gg.ggggg.gg..gg.", "gggggggggggggg..", ".gggggggggggg...", "................", "..gggggggggg....", "..g..gggg..g....", "..gggggggggg....", "...gg.gg.gg.....", "....gggggg......" }, { g = { S.GOLD, .4 } }) end
  for i, x in ipairs(list("bighammer")) do -- the first one. It broke the floor under it, and nobody lifts it
    C:limb(x-92, 40, x-18, 206, 9, 10, S.WOOD, { bias = -.14, tex = function(t, s) return .14*sin(t*44+s*4) end }); for k = 0, 4 do C:limb(x-84+k*15, 56+k*33, x-74+k*15, 52+k*33, 3, 3, IRON, { bias = .04 }) end
    C:loft({ {x, 178, 60}, {x+1, 188, 66}, {x+2, 262, 64}, {x+2, 272, 72}, {x+3, 296, 71} }, IRON, { bias = -.06, curve = .55, tex = function(u, v) return (S.fbm(u*7, v*8, x, 3)-.5)*.55 + ((abs(v-.14) < .02 or abs(v-.76) < .015) and -.3 or 0) end }); rivets(x-56, 196, x+58, 196, 9); rivets(x-60, 280, x+66, 280, 11); C:loft({ {x-3, 210, 12}, {x-1, 232, 15}, {x-4, 252, 7} }, SOOT, { flat = true, glow = .2 }); for f = -2, 2 do C:limb(x-2+f*5, 216, x-2+f*8, 192+abs(f)*3, 3, 2.4, SOOT, { flat = true, glow = .2 }) end end
  for i, x in ipairs(list("masterpiece")) do -- it stands ready. The place for the head is empty (view/forge_view.gd puts it there)
    for _, s in ipairs({ -1, 1 }) do links(x+s*40, 34, x+s*30, 150, 4, IRON, -.06); C:limb(x+s*64, 40, x+s*60, 303, 7, 8, STONE, { bias = .02 }) end; block(x-58, 292, x+58, 304, STONE, .04); block(x-46, 282, x+46, 292, STONE, .1); links(x-62, 76, x+62, 76, 6, IRON, .02) end
end

function K.front()
  for i, q in ipairs(list("troughs")) do local x, w = q[1], q[2] -- where they cooled the iron
    block(x-6, 296, x+w+6, 304, IRON, -.04); for _, e in ipairs({ x-5, x+w+5 }) do C:loft({ {e, 284, 3.4}, {e, 303, 4} }, IRON, { bias = .06 }); rivets(e, 288, e, 300, 2) end; C:limb(x-6, 284, x+w+6, 284, 1.4, 1.4, IRON, { bias = -.1 }) end
  for i, q in ipairs(list("molds")) do local x, w = q[1], q[2] -- sand in frames, and iron that is not yet cold
    block(x-3, 292, x+w+3, 304, S.WOOD, -.12); C:loft({ {x, 293, 3}, {x+w/2, 292, 3.6}, {x+w, 293, 3} }, SAND, { bias = .06, tex = function(u, v) return (S.fbm(v*w/4, u*3, 8, 3)-.5)*.7 end }); local n = floor(w/30)
    for k = 0, n-1 do local a = x + 6 + k*(w/n); local kind = (k + i)%3; block(a-3, 290, a-2, 304, S.WOOD, .06)
      if kind == 0 then glow(a+2, 291, a+w/n-9, 292, .7) elseif kind == 1 then C:limb(a+4, 292, a+w/n-10, 292, 1.6, 1.2, IRON, { bias = .1 }) else for j = 0, 5 do C:ball(a+4+j*3, 292, 1.6, 1.2, SOOT) end end end end
  for i, x in ipairs(list("carts")) do -- it stopped here, and the men who pushed it did not
    C:loft({ {x-27, 266, 2}, {x-20, 288, 2} }, IRON, { bias = 0 }); C:begin(); for y = 268, 290 do local k = (y-268)/22; for px = floor(x-26+k*6), floor(x+26-k*6) do C:add(px, y, (px-x)/40, y < 270 and -.7 or 0, .8, (S.fbm(px/6, y/5, i, 3)-.5)*.5 + ((px-floor(x)) % 13 == 0 and -.2 or 0)) end end; C:finish(RUST, { bias = .02 }); C:limb(x-28, 268, x+28, 268, 1.8, 1.8, IRON, { bias = .1 })
    for j = 0, 10 do C:ball(x-20+j*4, 265 - sin(j/10*pi)*7 - rnd(j, i)*2, 4.4, 3.8, COAL, { bias = rnd(j, 4)*.2 }) end; for _, s in ipairs({ -13, 13 }) do C:ball(x+s, 296, 7.4, 7.4, IRON, { bias = -.06 }); C:ball(x+s, 296, 2.2, 2.2, RUST, { bias = .16 }) end; C:limb(x-44, 304, x+44, 304, 1.2, 1.2, IRON, { bias = .16 }) end
end
-- plates of iron over the old stone, and slag that set between them
function K.soil()
  C:begin(); for x = 0, W-1 do for y = 304, 309 do local p = x % 94; local n = S.fbm(x/7, y/3, 41, 3); C:add(x, y, p < 1 and -.6 or (p > 92 and .6 or 0), y == 304 and -.85 or (y == 309 and .7 or 0), .7, (n-.5)*.6 + (y == 304 and .16 or -.02) - (p < 1 and .4 or 0)) end end; C:finish(IRON, { bias = -.06 })
  for x = 8, W, 94 do for _, d in ipairs({ 0, 38, 76 }) do C:ball(x+d, 307, 1.3, 1.1, IRON, { bias = .16 }) end end
  for i = 1, floor(W/60) do local x = rnd(i, 131)*W; local l = 4 + rnd(i, 132)^2*22; C:limb(x, 309, x + (rnd(i, 133)-.5)*3, 309+l, 2.2, 1, SOOT, { bias = .02 }); C:ball(x, 310+l, 1.8, 2.4, SOOT, { bias = .06 }); if rnd(i, 134) > .72 then C:dot(floor(x), floor(309+l), EMBER, { flat = true, glow = .34 }) end end
end
-- ash and cinders instead of moss
function K.growth(x0, x1, y, seed, dens)
  for x = x0, x1 do local n = S.fbm(x/23, seed, 60, 3)
    if n > 1 - dens then local k = (n-1+dens)/dens; if S.hash(x, 3, seed) < .3 + k then C:ball(x, y - k*2.4*S.hash(x, 1, seed), 1.7 + S.hash(x, 2, seed)*1.4, 1.2 + k*1.4, S.hash(x, 5, seed) > .4 and COAL or SOOT, { bias = .1*S.hash(x, 4, seed), shadow = .3 }) end
      if S.hash(x, 7, seed) > .988 then C:dot(x, y-1, EMBER, { flat = true, glow = .36 }) end end end end
function K.vine(x, y, len, seed) if S.hash(floor(seed), 2, 71) > .5 or len < 14 then return end; links(x, y, x, y+len, 1.7, RUST, -.16); if S.hash(floor(seed), 3, 71) > .4 then hook(x, y+len, S.hash(floor(seed), 4, 71) > .5 and 1 or -1, -.1) end end
return K
end
