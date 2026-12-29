-- The things of the last ten floors:
--   court_things:set=thrones   nine thrones, one for each boss (176 x 184, foot at 88,176)
--   court_things:set=stuff     96 x 96, foot at 48,88: 0 lantern, 1 tomb, 2 half open grave, 3 open grave, 4-6 hands, 7-8 furrow, 9 clod, 10 the shovel he left, 11 broken tomb
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local rnd = function(i, s) return S.hash(floor(i), floor(s or 0), 63) end
local STONE = S.ramp("#0b0e10", "#151a1c", "#22292b", "#323b3d", "#475254", "#606c6d", "#7f8a89", "#a1aaa7", "#c6ccc6")
local EARTH = S.ramp("#0d0807", "#1a100d", "#2b1b15", "#40291e", "#5a3c2a", "#78543a", "#987050")
local TARN = S.ramp("#100f10", "#201e1d", "#37332d", "#544d3f", "#756b54", "#988c6d", "#bdb18d")
local BLACK = S.ramp("#060406", "#0d090c", "#171013", "#23191a", "#332523", "#48352e", "#634a3e", "#836655")
local RUST = S.ramp("#100907", "#20120c", "#371f14", "#54301e", "#76482a", "#9a6539", "#bd8850")
local WEB = S.ramp("#3a3a40", "#55555c", "#777880", "#9c9da2", "#c6c7c8")
local LIME = S.ramp("#101a18", "#1b2b27", "#2b413a", "#42604f", "#648467", "#8fa987", "#bccba9")
local PAGE = S.ramp("#15120f", "#27211b", "#40372c", "#5e5241", "#80725b", "#a3957a", "#c6b99b", "#e2d8bd")
local ROSE = S.ramp("#1c0709", "#350c0f", "#551418", "#7a1f20", "#a02f2b", "#c04a3c")
local SILVER = S.ramp("#15141c", "#282633", "#42404f", "#65626f", "#8f8b94", "#bab6ba", "#e6e2e0")
local THORN = S.ramp("#0c0a0a", "#181313", "#281f1d", "#3a2e29", "#54443a", "#766450", "#9c8a6c")
local function block(C, x0, y0, x1, y1, ramp, bias) C:begin(); for y = floor(y0), floor(y1) do for x = floor(x0), floor(x1) do C:add(x, y, x == floor(x0) and -.5 or (x == floor(x1) and .5 or 0), y == floor(y0) and -.8 or (y == floor(y1) and .7 or 0), .7, (S.fbm(x/9, y/5, 27, 3)-.5)*.4) end end; C:finish(ramp, { bias = bias or 0 }) end
local function chain(C, x0, y0, x1, y1, r) local n = floor(sqrt((x1-x0)^2 + (y1-y0)^2)/(r*2.4)); for i = 0, n do local t = i/max(1, n); C:ball(x0+(x1-x0)*t, y0+(y1-y0)*t + sin(t*pi)*4, i%2 == 0 and r or r*.55, r*1.4, S.IRON, { bias = .04 }) end end
local function skull(C, x, y, s, b) C:ball(x, y, 5*s, 4.8*s, S.BONE, { bias = b or 0 }); C:ball(x, y+4*s, 3*s, 2.4*s, S.BONE, { bias = (b or 0) - .06 }); C:ball(x-2*s, y+.4*s, 1.3*s, 1.5*s, S.DARK); C:ball(x+2.2*s, y+.4*s, 1.3*s, 1.5*s, S.DARK) end
if app.params.set == "thrones" then
  S.sheet(ROOT, "thrones", 176, 184, 9, 3, 88, 176, function(C, i) local k = i+1
    local R = ({ STONE, STONE, STONE, S.WOOD, SILVER, STONE, S.IRON, BLACK, STONE })[k]; local wide = ({ 34, 32, 44, 36, 28, 32, 46, 34, 33 })[k]; local top = ({ 122, 128, 104, 116, 146, 126, 118, 138, 152 })[k]
    block(C, -wide-20, -9, wide+20, 0, STONE, .02); block(C, -wide-12, -19, wide+12, -10, STONE, .1); block(C, -wide-4, -28, wide+4, -20, STONE, .06) -- three steps, one for each King who refused
    C:loft({ {0, -top, wide*.5}, {0, -top+14, wide*.84}, {0, -60, wide*.94}, {0, -28, wide} }, R, { bias = -.1, curve = .35, tex = function(u, v) return abs(abs(u)-.78) < .05 and .24 or (S.fbm(u*3+i, v*8, 9, 3)-.5)*.34 end })
    block(C, -wide+2, -62, wide-2, -54, R, .16); block(C, -wide+4, -53, wide-4, -29, R, -.12)
    for _, d in ipairs({ -1, 1 }) do C:limb(d*(wide-2), -82, d*(wide+5), -81, 5, 5.4, R, { bias = .12 }); C:limb(d*(wide+3), -78, d*(wide+4), -29, 4.6, 5, R, { bias = 0 }); C:ball(d*(wide+5), -83, 6, 5.6, R, { bias = .1 }); C:limb(d*wide*.8, -top+12, d*wide*.88, -top-10, 3.4, 1, R, { bias = .04 }) end
    if k == 1 then -- the Widow: legs that hold it, and web over everything
      for _, d in ipairs({ -1, 1 }) do for j = 0, 3 do local a = -30 - j*24; C:limb(d*wide*.8, a-14, d*(wide+20+j*3), a-34-j*4, 3.2, 2.4, S.SHELL, { bias = .06 }); C:limb(d*(wide+20+j*3), a-34-j*4, d*(wide+30-j*2), a+24, 2.4, .7, S.SHELL, { bias = 0 }) end end
      for j = 0, 9 do local a = j/9*pi; for r = 14, 50, 12 do local b = (j+1)/9*pi; if j < 9 then C:limb(cos(a)*r, -98-sin(a)*r*.6, cos(b)*r, -98-sin(b)*r*.6, .6, .6, WEB, { flat = true, glow = .3 }) end end; C:limb(0, -98, cos(a)*52, -98-sin(a)*31, .6, .5, WEB, { flat = true, glow = .36 }) end; for _, x in ipairs({ -22, 0, 19 }) do C:loft({ {x, -56, 2}, {x, -46, 6}, {x, -34, 3} }, WEB, { bias = -.14, fold = { 3, .5, x } }) end
    elseif k == 2 then for x = -40, 40, 7 do local l = 10 + rnd(x, 2)*34; C:limb(x, -82 - rnd(x, 3)*30, x+rnd(x, 4)*4-2, -82+l, 1.7, .6, LIME, { bias = -.02 }) end; for j = 0, 6 do C:ball(-34 + j*11 + rnd(j, 5)*4, -28, 4 + rnd(j, 6)*3, 3.4, LIME, { bias = -.04 }) end -- the Abbot: weed, lime and his cross
      C:limb(0, -118, 0, -78, 2.6, 2.6, TARN, { bias = .08 }); C:limb(-12, -104, 12, -104, 2.4, 2.4, TARN, { bias = .1 }); chain(C, -44, -84, -56, -26, 2)
    elseif k == 3 then for j = -3, 3 do C:limb(j*10, -96, j*12, -122 + abs(j)*5, 3, 1.2, S.BONE, { bias = -.02 }) end; for _, d in ipairs({ -1, 1 }) do chain(C, d*30, -98, d*30, -70, 1.8); C:loft({ {d*30, -70, 3}, {d*30, -58, 7}, {d*30, -48, 4} }, S.BLOOD, { bias = -.2 }) end -- the Cook: ribs, hooks, a plate
      C:loft({ {-19, -64, 1.6}, {0, -63, 2.4}, {19, -64, 1.6} }, SILVER, { bias = .02 }); skull(C, -6, -69, 1, -.04); C:limb(4, -67, 20, -71, 1.6, 1.8, S.BONE)
    elseif k == 4 then for _, d in ipairs({ -1, 1 }) do for j = 0, 2 do local x = d*(16 + j*13); C:limb(x, -40, x + d*(10+j*7), -136 + j*14, 1.6, 1.4, S.WOOD, { bias = .04 }); C:loft({ {x + d*(10+j*7), -136+j*14, 2.6}, {x+d*(11+j*7.4), -148+j*14, 2.8}, {x+d*(12+j*7.6), -158+j*14, .5} }, S.STEEL, { bias = .02 }) end end -- the Captain: made of the spears of those who ran
      C:loft({ {0, -92, 14}, {0, -80, 15}, {0, -66, 11}, {0, -56, 2} }, S.CAPE, { bias = -.04, curve = .7 }); C:limb(0, -90, 0, -60, 1.4, 1.4, TARN, { bias = .1 }); C:limb(-12, -78, 12, -78, 1.4, 1.4, TARN, { bias = .1 })
    elseif k == 5 then C:begin(); for y = -136, -64 do for x = -20, 19 do local r = (x/20)^2 + ((y+100)/38)^2; if r < 1 then C:add(x, y, 0, 0, 1, 0) end end end; C:finish(S.ramp("#0d1a22", "#18303c", "#2b4c59", "#4c7884", "#8db6bb", "#d9ecea"), { flat = true, glow = .22 }) -- the Faceless: a mirror you sit in
      for j = 0, 19 do local a = j/20*2*pi; C:ball(cos(a)*21, -100+sin(a)*39, 3.4, 3.4, SILVER, { bias = .02 + (j%2)*.12 }) end; for j = 0, 6 do local a = j*.93; C:limb(4, -108, 4+cos(a)*24, -108+sin(a)*30, .7, .4, S.DARK, { flat = true }) end; C:ball(0, -144, 6, 7, S.BONE, { bias = -.06 })
    elseif k == 6 then for _, d in ipairs({ -1, 1 }) do local px, py = d*(wide+4), 0; for j = 1, 16 do local x, y = d*(wide + 4 + 8*sin(j*.7)) - d*j*1.3, -j*8.6; C:limb(px, py, x, y, 4 - j*.14, 3.8 - j*.14, THORN, { bias = .02 }); if j%2 == 0 then C:limb(x, y, x + d*8, y-6, 1.2, .3, S.BONE, { bias = 0 }) end; px, py = x, y end end -- the Gardener: it grew
      for j = 0, 8 do local x, y = (rnd(j, 11)-.5)*76, -70 - rnd(j, 12)*62; for q = 0, 4 do C:ball(x+cos(q*1.26)*2.4, y+sin(q*1.26)*2.2, 2.6, 2.4, ROSE, { bias = .04 + (q%2)*.12 }) end end
    elseif k == 7 then for _, d in ipairs({ -1, 1 }) do for j = 0, 2 do chain(C, d*(wide-4), -96 + j*24, d*(wide+30), -128 + j*46, 3.6) end end; for y = -108, -34, 18 do C:loft({ {-wide+6, y, 3}, {wide-6, y, 3} }, RUST, { bias = .02 }); for x = -30, 30, 15 do C:ball(x, y, 1.8, 1.8, S.IRON, { bias = .3 }) end end -- the Chained: it holds him, not the other way
      C:ball(0, -122, 13, 11, S.IRON, { bias = .02 }); C:ball(0, -122, 7, 6, S.DARK, { flat = true })
    elseif k == 8 then local y = -124; while y < -34 do for _, d in ipairs({ -1, 1 }) do local w = 9 + rnd(y, d+4)*8; block(C, d*(wide+8)-w, y, d*(wide+8)+w, y+6, rnd(y, d+7) > .5 and S.CAPE or BLACK, .1); block(C, d*(wide+8)-w+2, y+2, d*(wide+8)+w-1, y+4, PAGE, -.12) end; y = y + 7 end -- the Archivist: books, and hands that turn them
      block(C, -22, -112, 22, -82, PAGE, -.04); C:limb(0, -112, 0, -82, 1, 1, S.DARK, { flat = true }); for yy = -107, -86, 4 do for _, d in ipairs({ -1, 1 }) do C:limb(d*4, yy, d*(12 + rnd(yy, d)*7), yy, .6, .5, S.DARK, { flat = true }) end end; for j = 0, 3 do C:limb(-26 + j*3, -84, -20 + j*3.4, -96 + j, 1.5, 1, S.BONE, { bias = -.04 }) end
    else for j = -4, 4 do local h = 44 - abs(j)*8; C:loft({ {j*7.4, -142-h*.5, 3}, {j*7.4, -96, 3}, {j*7.4, -90, 1} }, TARN, { bias = -.02 + (j%2)*.08, curve = .95 }); C:ball(j*7.4, -142-h*.5, 2.6, 1.2, S.DARK) end -- the Choir: an organ, and three heads
      for _, q in ipairs({ { 0, -100, 1.5 }, { -22, -84, 1.2 }, { 22, -84, 1.2 } }) do C:ball(q[1], q[2], 7*q[3], 8.4*q[3], STONE, { bias = .1 }); for _, d in ipairs({ -1, 1 }) do C:ball(q[1]+d*2.8*q[3], q[2]-1.4*q[3], 1.5*q[3], 1.3*q[3], S.DARK) end; C:ball(q[1], q[2]+4*q[3], 2.4*q[3], 3*q[3], S.DARK) end end
  end, { noline = true })
else
  S.sheet(ROOT, "court_stuff", 96, 96, 12, 4, 48, 88, function(C, i)
    if i == 0 then -- the light of the King. It hangs from nothing you can see. Its middle is at -40
      chain(C, 0, -86, 0, -68, 2); C:limb(-9, -66, 9, -66, 2, 2, S.IRON, { bias = .1 }); C:loft({ {0, -72, 3}, {0, -66, 11}, {0, -62, 13} }, S.IRON, { bias = .04 })
      C:begin(); for y = -60, -22 do for x = -10, 10 do C:add(x, y, 0, 0, 1, 0) end end; C:finish(S.FIRE, { flat = true, glow = .28 }); C:loft({ {0, -48, 1}, {0, -40, 5}, {0, -30, 6}, {0, -26, 3} }, S.FIRE, { flat = true, glow = .85 })
      for _, x in ipairs({ -12, -4, 4, 12 }) do C:limb(x, -61, x, -21, 1.3, 1.3, S.IRON, { bias = .1 }) end; C:limb(-12, -41, 12, -41, 1, 1, S.IRON, { bias = .06 }); C:loft({ {0, -20, 14}, {0, -16, 12}, {0, -12, 4} }, S.IRON, { bias = .04 })
    elseif i == 1 or i == 11 then local b = i == 11 -- a gravestone. He throws it down from above
      C:loft(b and { {-6, -20, 9}, {-3, -14, 15}, {0, 0, 17} } or { {0, -62, 8}, {0, -56, 14}, {0, -28, 16}, {0, 0, 17} }, STONE, { bias = .06, curve = .5, tex = function(u, v) return (abs(u) < .6 and v > .28 and v < .7 and floor(v*22)%3 == 0 and rnd(floor(u*8), floor(v*22)) > .2) and -.36 or (S.fbm(u*3, v*6, 7, 3)-.5)*.5 end })
      if b then for j = 0, 9 do C:ball((rnd(j, 3)-.5)*64, -3 - rnd(j, 4)*7, 3 + rnd(j, 5)*5, 2.6 + rnd(j, 6)*3, STONE, { bias = .02 }) end else C:limb(0, -52, 0, -36, 1.4, 1.4, S.DARK, { flat = true }); C:limb(-5, -47, 5, -47, 1.4, 1.4, S.DARK, { flat = true }) end
    elseif i == 2 or i == 3 then local w, d = i == 2 and 17 or 29, i == 2 and 7 or 30 -- the grave is cut into the ground: y > 0. The sheet ends at 8, so it is drawn 30 higher
      C:begin(); for x = -w, w do local top = -30 - floor(S.fbm(x/5, 3, 2, 2)*2); for y = top, -30+d do C:add(x, y, 0, 0, 1, 0) end end; C:finish(S.DARK, { flat = true })
      for _, s in ipairs({ -1, 1 }) do for y = -30, -30+d, 3 do C:ball(s*(w+1) + (rnd(y, s)-.5)*3, y, 3, 2.6, EARTH, { bias = -.04 - (y+30)*.006 }) end; for j = 0, (i == 2 and 3 or 7) do C:ball(s*(w+3+j*1.7), -31 - (3.4-abs(j-3))*(i == 2 and .8 or 1.7), 3.6, 3, EARTH, { bias = .1 + (rnd(j, s)-.5)*.2 }) end end
      if i == 3 then for j = 0, 2 do C:limb(-13+j*5, -3, -15+j*6, -15-(j%2)*4, 1.3, .9, S.BONE, { bias = -.3 }) end end
    elseif i >= 4 and i <= 6 then local h = ({ 12, 30, 40 })[i-3] -- hands of the buried
      for _, q in ipairs({ { -24, .8, -.2 }, { -4, 1.05, .1 }, { 18, .9, .22 }, { 33, .62, -.1 } }) do local x, l = q[1], h*q[2]; local tx = x + q[3]*l; C:limb(x, 2, tx, -l, 3, 2, S.BONE, { bias = -.06 }); C:ball(tx, -l-2, 3.2, 3, S.BONE, { bias = 0 }); for j = -2, 2 do local a = -pi/2 + q[3] + j*.36*(i == 6 and .6 or 1.1); C:limb(tx+cos(a)*2, -l-3, tx+cos(a)*(9-abs(j)), -l-3+sin(a)*(10-abs(j)), 1.2, .7, S.BONE, { bias = .06 }) end; for j = -1, 1 do C:ball(x+j*5, 0, 4, 2.6, EARTH, { bias = .06 }) end end
    elseif i == 7 or i == 8 then -- the earth runs, with everything that was in it
      for j = 0, 12 do local u = j/12; local x = -34 + u*66; local h = 30*u^1.6*(1.05 - max(0, u-.86)*5); C:loft({ {x, -h - (rnd(j, i)*6), 3}, {x, -h*.5, 5}, {x, 0, 6} }, EARTH, { bias = .04 + (rnd(j, i+3)-.5)*.2 }) end
      for j = 0, 9 do C:ball(-30 + rnd(j, i+5)*66, -8 - rnd(j, i+6)*36, 1.4 + rnd(j, 7)*2.4, 1.4 + rnd(j, 8)*2, EARTH, { bias = .1 }) end; if i == 7 then skull(C, 14, -24, 1, 0); C:limb(-8, -12, 4, -20, 1.5, 1.3, S.BONE) else C:limb(12, -18, 24, -34, 1.6, 1.3, S.BONE); C:limb(-4, -10, 9, -14, 1.5, 1.3, S.BONE); skull(C, -12, -8, .9, 0) end
    elseif i == 9 then C:ball(0, -14, 13, 11, EARTH, { bias = .06 }); for j = 0, 9 do C:ball((rnd(j, 3)-.5)*24, -14 + (rnd(j, 4)-.5)*20, 3 + rnd(j, 5)*3, 3 + rnd(j, 6)*2, EARTH, { bias = .1 + (rnd(j, 7)-.5)*.3 }) end; C:limb(5, -20, 14, -28, 1.4, 1, S.BONE); C:ball(-6, -10, 2.4, 2, STONE)
    else C:limb(0, -72, 1, -10, 2, 2.2, S.WOOD, { bias = .06 }); C:limb(-7, -73, 7, -73, 2.2, 2.2, S.WOOD, { bias = .12 }); C:loft({ {1, -14, 10}, {1, -6, 11}, {1, 2, 9} }, RUST, { bias = .1 }); for j = -4, 4 do C:ball(j*4, 1 - (4-abs(j)), 4, 3, EARTH, { bias = .06 }) end end
  end, { noline = true })
end
print("court_things", app.params.set)
