-- Objects and the symbols of the Reliquary: --script-param set=objects|symbols (the interface is in hud.lua)
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local G = dofile(ROOT .. "/art/scripts/gear.lua")(S)
local sin, cos, pi, max, min, abs, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor, math.sqrt
local STONE = S.ramp("#0a090f", "#13121a", "#1e1c28", "#2b2836", "#3b3746", "#4e4958", "#665f6c", "#827a82", "#a0969a")
local DIRT = S.ramp("#0e0a0b", "#1a1312", "#291e1a", "#3b2c24", "#503e31", "#685342")
local set = app.params.set
local grain = function(k) return function(u, v) return (S.fbm(u*2.2 + k, v*7 + k, 60, 3)-.5)*.34 end end

if set == "objects" then
  -- 0 closed, 1 awake, 2 open, 3 cursed
  S.sheet(ROOT, "chest", 80, 72, 4, 4, 40, 68, function(C, i)
    if i == 2 then
      C:loft({ {-22,-44, 4}, {-24,-32, 5}, {-22,-24, 4} }, S.WOOD, { bias = -.2 })
      C:loft({ {0,-47, 20}, {0,-36, 23}, {0,-25, 24} }, S.WOOD, { bias = -.24, curve = .5, tex = grain(3) })
      for k = 0, 34 do C:ball(-20 + S.hash(k,1,4)*40, -24 - S.hash(k,2,4)*6*(1-abs(k%17-8)/12), 2.8, 1.9, S.GOLD, { bias = -.04 }) end
      C:ball(5, -30, 3, 3, S.BLOOD, { bias = .2 })
    else
      C:loft({ {-25,-29, 9}, {0,-31, 10.5}, {25,-29, 9} }, S.WOOD, { curve = .95, tex = function(u, v) return grain(5)(v*4, u) + (abs(u) > .3 and abs(u) < .37 and -.2 or 0) end })
    end
    C:loft({ {0,-23, 25.5}, {0,-1, 24.5} }, S.WOOD, { curve = .3, tex = function(u, v) return grain(1)(v*4, u*1.4) + ((v*3) % 1 < .11 and -.28 or 0) end })
    for _, x in ipairs({ -21, 21 }) do
      C:loft({ {x, i == 2 and -24 or -38, 3}, {x, -1, 3} }, S.IRON, { curve = .7, bias = .04 })
      for _, y in ipairs({ -19, -11, -4 }) do C:ball(x, y, 1.3, 1.3, S.IRON, { bias = .25 }) end
    end
    C:loft({ {-26,-22.5, 1.9}, {26,-22.5, 1.9} }, S.IRON, { bias = .04 }); C:loft({ {-26,-1.8, 1.6}, {26,-1.8, 1.6} }, S.IRON)
    -- the skull that decides
    C:limb(-3, -11, 4, -10.8, 3.4, 3, S.BONE, { bias = -.08 })
    C:ball(0, -20, 8.6, 8.2, S.BONE, { tex = function(u, v) return abs(u - .3 - .2*sin(v*8)) < .05 and v < 0 and -.3 or 0 end })
    C:ball(-3.4, -18, 2.4, 2.6, S.DARK); C:ball(4, -18, 2.3, 2.6, S.DARK)
    if i == 1 or i == 3 then for _, x in ipairs({ -4, 3 }) do C:rows(x, -19, { "ab", "ba" }, { a = { i == 1 and S.FIRE or S.BLOOD, 1 }, b = { i == 1 and S.FIRE or S.BLOOD, .75 } }) end end
    C:rows(0, -15, { "k", "k" }, { k = { S.DARK, .7 } })
    for x = -3, 4, 2 do C:rows(x, -12, { "k", "k", "k" }, { k = { S.DARK, .9 } }) end
    if i == 3 then for _, q in ipairs({ {-15,13}, {-10,8}, {10,11}, {15,16} }) do C:limb(q[1], -27, q[1]+.5, -27+q[2], 1.1, .8, S.BLOOD, { bias = .1 }) end end
  end)
  S.sheet(ROOT, "door", 96, 112, 2, 2, 48, 110, function(C, i)
    C.clip = C.oy
    local function hole(ramp, tex)
      C:begin()
      for y = -96, 0 do for x = -27, 27 do
        if y > -66 or x*x + (y+66)^2 < 27*27 then local n, b = 0, 0; if tex then n, b = tex(x, y) end; C:add(x, y, n, 0, sqrt(1-n*n), b) end
      end end
      C:finish(ramp, { shadow = 0 })
    end
    if i == 0 then
      hole(S.WOOD, function(x, y) local k = (x+27) % 9; return (k-4.5)*.08, (S.fbm(x/3, y/16, (x+27)//9, 3)-.5)*.4 - (k < 1 and .3 or 0) - .08 end)
      for _, y in ipairs({ -70, -42, -14 }) do
        local w = y == -70 and 25 or 27
        C:loft({ {-w, y, 2.6}, {w, y, 2.6} }, S.IRON, { bias = .03 })
        for x = -22, 22, 11 do C:ball(x, y, 1.5, 1.5, S.IRON, { bias = .28 }) end
      end
      for _, x in ipairs({ -7, 7 }) do C:ball(x, -52, 2.4, 2.4, S.IRON, { bias = .15 }); for a = 0, 11 do local r = a/12*2*pi; C:ball(x+cos(r)*4.2, -47.5+sin(r)*4.2, 1.1, 1.1, S.IRON, { bias = .1 }) end end
    else
      hole(S.DARK)
      for s = 0, 5 do C:loft({ {-25+s*2.4, -3-s*7, 3}, {25-s*2.4, -3-s*7, 3} }, STONE, { bias = -.12 - s*.075, curve = .6, tex = function(u, v) return (S.fbm(v*14, s, 9, 2)-.5)*.3 end }) end
    end
    for k = 0, 12 do local a0, a1 = pi + k/13*pi + .015, pi + (k+1)/13*pi - .015
      C:loft({ {cos(a0)*32, -66+sin(a0)*32, 6}, {cos((a0+a1)/2)*32.6, -66+sin((a0+a1)/2)*32.6, k == 6 and 7.6 or 6.2}, {cos(a1)*32, -66+sin(a1)*32, 6} }, STONE, { bias = .05 + (S.hash(k,1,3)-.5)*.16, curve = .75 }) end
    for y = -65, -4, 13 do for _, s in ipairs({ -1, 1 }) do local w = 6 + S.hash(y, s+5, 3)*1.6
      C:loft({ {s*32.5, y, w}, {s*32.5, min(0, y+12), w} }, STONE, { bias = .05 + (S.hash(y,s+3,4)-.5)*.18, curve = .75, tex = function(u, v) return (S.fbm(u*2+y, v*3, 9, 3)-.5)*.3 end }) end end
  end)
  -- 0 grave, 1 grave with a purse in it, 2 forge, 3 venom
  S.sheet(ROOT, "props", 96, 72, 4, 4, 48, 68, function(C, i)
    if i < 2 then
      C:ball(0, 0, 23, 5.4, DIRT, { tex = function(u, v) return (S.hash(floor(u*20), floor(v*6), 3)-.5)*.4 end })
      C:loft({ {-1,-38, 6}, {-1,-33.5, 10}, {-.4,-20, 10.6}, {0,-2, 10.8} }, STONE, { curve = .4, bias = .1, tex = function(u, v)
        return ((abs(u) < .11 and v > .2 and v < .72) or (abs(u) < .42 and abs(v-.36) < .045)) and -.34 or (S.fbm(u*3, v*6, 33, 3)-.5)*.4 end })
      C:loft({ {-13,-1, 2}, {0,-3, 3.4}, {13,-1, 2} }, DIRT, { bias = .06, tex = function(u, v) return (S.hash(floor(v*26), floor(u*3), 5)-.5)*.4 end })
      C:limb(17, 0, 21, -14, .9, .9, S.WOOD); C:limb(16.6,-10, 24,-9, .8, .8, S.WOOD)
      if i == 1 then -- his purse broke, and the coins lie in the loose earth
        for _, q in ipairs({ {-23,-1}, {-19,.4}, {-13.5,.9}, {-7,.7}, {-3,-.8}, {-10,-1.4}, {3,.8}, {10,0} }) do
          C:ball(q[1], q[2]+.8, 2.5, 1.5, S.GOLD, { bias = -.4 }); C:ball(q[1], q[2], 2.5, 1.4, S.GOLD, { bias = .12 })
        end
        C:ball(-15.5, -3.2, 5.4, 4.6, S.WOOD, { bias = .04, tex = grain(6) }); C:limb(-12, -6, -9, -8.4, 2, 2.8, S.WOOD, { bias = .1 }); C:limb(-13, -7.6, -10.2, -4.6, .8, .8, S.GOLD, { bias = -.2 })
        for _, q in ipairs({ {-8.4,-3}, {-6.6,-.8}, {-10.4,-1} }) do C:ball(q[1], q[2], 2.2, 1.7, S.GOLD, { bias = .16 }) end
      end
    elseif i == 2 then
      for r = 0, 4 do for c = 0, 3 do C:loft({ {-38+c*9+(r%2)*3, -3-r*6.6, 3.1}, {-31+c*9+(r%2)*3, -3-r*6.6, 3.1} }, STONE, { bias = .02 + (S.hash(r,c,6)-.5)*.2 }) end end
      C:ball(-22, -13, 11, 8.5, S.DARK)
      for k = 0, 16 do C:ball(-31 + S.hash(k,1,7)*18, -7 - S.hash(k,2,7)*4, 1.8, 1.5, S.FIRE, { flat = true, glow = .15 + S.hash(k,3,7)*.7 }) end
      C:loft({ {21,-14, 10}, {21,-1, 9} }, S.WOOD, { tex = grain(2), curve = .9 })
      C:loft({ {9,-24, 1}, {15,-23.5, 3.4}, {30,-23.5, 4.4}, {36,-24, 4} }, S.IRON, { bias = .12 }); C:loft({ {22,-20, 4}, {22,-14.5, 6.5} }, S.IRON, { bias = .04 })
      C:limb(22, -29.5, 30, -30, 2.4, 2.4, S.IRON, { bias = .1 }); C:limb(25.5, -31, 17, -44, 1, 1, S.WOOD)
    else
      C:limb(-13, -32, 0, -34, .8, 3.4, S.ramp("#1c2a10", "#33491a", "#567125", "#86a037", "#bdcf5c", "#e9f2a0"), { bias = .1 })
      C:ball(1, -34, 5, 4.4, S.ramp("#1c2a10", "#33491a", "#567125", "#86a037", "#bdcf5c", "#e9f2a0"), { bias = .18 })
    end
  end)
  -- flame, 8 looping frames, with its iron bracket
  S.sheet(ROOT, "torch", 32, 52, 8, 8, 16, 34, function(C, i)
    C:limb(0, 16, 0, 1, 1.3, 1.7, S.WOOD); C:limb(0, 13, 0, 17, 2, 1.2, S.IRON)
    C:loft({ {-6,0, 2.4}, {6,0, 2.4} }, S.IRON, { bias = .1 }); C:limb(-5, 0, -3.4, 8, .8, .8, S.IRON); C:limb(5, 0, 3.4, 8, .8, .8, S.IRON)
    local a = i/8*2*pi
    for y = -30, 0 do for x = -11, 11 do
      local k = -y/28
      local sway = sin(a + k*5)*2.6*k + sin(2*a - k*7)*1.4*k
      local w = 6.6*(1-k)^.75*(.55 + .75*min(1, (k+.08)*3))
      local n = S.fbm(x/4 + cos(a)*1.3 + 20, y/6 + sin(a)*1.3 + 40, 44, 3)
      local v = 1 - abs(x - sway)/max(.5, w) - (n-.5)*1.1*(.3+k)
      if v > .06 then C:dot(x, y, S.FIRE, { flat = true, glow = max(.05, min(1, v*1.15 + (.3-k)*.75)) }) end
    end end
  end, { noline = false })

elseif set == "symbols" then
  -- skull, coins, flask, jewel, blade, axe, shovel, dagger, spear, greatsword
  S.sheet(ROOT, "symbols", 40, 40, 10, 10, 20, 20, function(C, i)
    if i == 0 then
      C:limb(-3, 11, 4, 11, 4.4, 4, S.BONE, { bias = -.1 }); C:ball(0, -2, 13, 11.6, S.BONE, { tex = function(u, v) return abs(u-.35-.16*sin(v*9)) < .04 and v < .1 and -.35 or 0 end })
      for _, x in ipairs({ -5, 6 }) do C:ball(x, 0, 3.8, 4, S.DARK); C:ball(x, .6, 1.2, 1.2, S.BLOOD, { flat = true, glow = .95 }) end
      C:rows(-1, 5, { ".k.", "kkk" }, { k = { S.DARK, .9 } }); for x = -4, 5, 3 do C:rows(x, 9, { "k","k","k","k" }, { k = { S.DARK, .9 } }) end
    elseif i == 1 then
      local function coin(x, y) -- lying flat, with a visible edge
        C:ball(x, y+2.6, 8, 4, S.GOLD, { bias = -.42 }); C:ball(x, y, 8, 4.2, S.GOLD, { bias = .02 })
        C:ball(x, y, 5.4, 2.6, S.GOLD, { bias = -.26, flat = true }); C:ball(x, y+.5, 4.4, 1.9, S.GOLD, { bias = .06, flat = true })
      end
      for k = 0, 2 do coin(-8, 11 - k*4.6) end
      for k = 0, 1 do coin(9, 11.5 - k*4.6) end
      C:ball(3, -7, 8.6, 8.8, S.GOLD, { bias = -.3 }); C:ball(2, -7.4, 8.2, 8.6, S.GOLD, { bias = .05 })
      C:ball(2, -7.4, 6, 6.4, S.GOLD, { bias = -.22, flat = true }); C:ball(2, -7.4, 5.2, 5.6, S.GOLD, { bias = .04, flat = true })
      C:rows(-1, -11, { "k.k.k", "kkkkk", ".kkk.", ".k.k.", ".kkk.", "kk.kk" }, { k = { S.GOLD, .2 } })
    elseif i == 2 then
      C:limb(0, -14, 0, -6, 3, 3.4, S.STEEL, { bias = -.08 }); C:limb(0, -16, 0, -14, 3.2, 3, S.WOOD); C:ball(0, 5, 11, 10.4, S.STEEL, { bias = -.2 })
      C:ball(0, 6.4, 9.2, 8.2, S.BLOOD, { bias = .1 }); C:ball(-4, 1, 2, 3, S.STEEL, { bias = .4, flat = true })
      C:loft({ {-4.5,-6.4, 1.6}, {4.5,-6.4, 1.6} }, S.WOOD, { bias = .06 })
    elseif i == 3 then G.jewel(S.scaled(C, 1.75), "bless")
    else
      local kind = ({ "sword", "axe", "shovel", "dagger", "spear", "greatsword" })[i-3]
      local a = -pi/4
      local function P(f, s) return cos(a)*f - sin(a)*(s or 0), sin(a)*f + cos(a)*(s or 0) end
      local function rod(f0, f1, r, ramp) local x0,y0 = P(f0); local x1,y1 = P(f1); C:limb(x0,y0,x1,y1,r,r,ramp) end
      if kind == "sword" then
        C:blade(0, 0, a, -8, 23, function(f) local k = (f+8)/31; local w = k < .8 and 3 or 3*(1-(k-.8)/.2); return -w, w end, function(f, k) return k < .5 and -.6 or .6, abs(k-.5) < .14 and -.12 or .08 end, S.STEEL)
        local x0,y0 = P(-9,-7); local x1,y1 = P(-9,7); C:limb(x0,y0,x1,y1,1.6,1.6,S.GOLD); rod(-19, -10, 1.7, S.WOOD); local x,y = P(-20.5); C:ball(x,y,2.4,2.4,S.GOLD)
      elseif kind == "axe" then
        rod(-21, 20, 1.6, S.WOOD); local x,y = P(11)
        C:blade(x, y, a + pi/2, -5, 14, function(f) local w = f < 0 and 3 or 3 + (f/14)^1.4*7.5; if f > 11 then w = w*(1-((f-11)/3)^3*.5) end; return -w, w end, function(f, k) return (k-.5)*1.1, f > 11 and .28 or 0 end, S.STEEL)
      elseif kind == "dagger" then
        C:blade(0, 0, a, -5, 17, function(f) local w = 3.4*(1-((f+5)/22)^2); return -w*.8, w end, function(f, k) return k < .45 and -.6 or .6, k > .72 and .2 or 0 end, S.STEEL)
        local x0,y0 = P(-6,-5.4); local x1,y1 = P(-6,5.4); C:limb(x0,y0,x1,y1,1.5,1.5,S.GOLD); rod(-15, -7, 1.8, S.COAT); local x,y = P(-16.5); C:ball(x,y,2.2,2.2,S.GOLD)
      elseif kind == "spear" then
        rod(-23, 8, 1.4, S.WOOD); rod(4, 9, 2.4, S.IRON)
        C:blade(0, 0, a, 8, 24, function(f) local k = (f-8)/16; local w = k < .3 and 2 + 10*k or 5*(1-((k-.3)/.7)^1.2); return -w, w end, function(f, k) return k < .5 and -.7 or .7, abs(k-.5) < .12 and .2 or 0 end, S.STEEL)
        for q = 0, 2 do local x0,y0 = P(5-q*1.4, 1); local x1,y1 = P(-3-q*3, 7+q); C:limb(x0,y0,x1,y1,1.2,.5,S.CAPE) end
      elseif kind == "greatsword" then
        C:blade(0, 0, a, -9, 25, function(f) local k = (f+9)/34; local w = k < .86 and 4.8 or 4.8*(1-(k-.86)/.14); return -w, w end, function(f, k) local e = abs(k-.5); return k < .5 and -.6 or .6, e < .14 and -.2 or (e > .4 and .2 or -.03) end, S.STEEL)
        local x0,y0 = P(-10,-8.5); local x1,y1 = P(-10,8.5); C:limb(x0,y0,x1,y1,1.8,1.8,S.IRON, { bias = .12 }); rod(-21, -11, 1.8, S.COAT); local x,y = P(-22); C:ball(x,y,2.5,2.5,S.IRON, { bias = .1 })
      else
        rod(-20, 8, 1.6, S.WOOD); local x0,y0 = P(-20,-4); local x1,y1 = P(-20,4); C:limb(x0,y0,x1,y1,1.7,1.7,S.WOOD)
        C:blade(0, 0, a, 6, 23, function(f) local k = (f-6)/17; local w = k < .55 and 6 or 6*(1-((k-.55)/.45)^1.8); return -w, w end, function(f, k) return (k-.5)*-1.3, abs(k-.5) > .4 and .2 or 0 end, S.STEEL)
      end
    end
  end)

elseif set == "anvil" then -- the blacksmith's anvil on its stump, for the item screen
  S.sheet(ROOT, "anvil", 96, 56, 1, 1, 48, 8, function(C)
    C:loft({ {0, 26, 21}, {0, 34, 19}, {0, 47, 23} }, S.WOOD, { curve = .8, bias = -.12, tex = function(u, v) return grain(4)(u*2, v*.7) - (abs(v - .3) < .05 and .3 or 0) end })
    for _, y in ipairs({ 31 }) do C:loft({ {-20, y, 1.8}, {20, y, 1.8} }, S.IRON, { bias = .06 }) end
    C:loft({ {0, 10, 12}, {0, 15, 8.4}, {0, 20, 9.4}, {0, 26, 18} }, S.IRON, { curve = .8, bias = -.08 })
    C:loft({ {-15, 5, 5.4}, {-26, 4, 3.4}, {-38, 1.6, .7} }, S.IRON, { bias = -.02 }) -- the horn
    C:loft({ {0, 1, 22}, {0, 10, 20} }, S.IRON, { curve = .35, bias = -.02, tex = function(u, v) return (S.fbm(u*6, v*4, 8, 3)-.5)*.24 end })
    C:loft({ {-20, 0, 1.6}, {23, 0, 1.6} }, S.STEEL, { bias = .1 })
    for x = -16, 18, 5 do C:dot(x + S.hash(x,1,3)*4, 0, S.FIRE, { flat = true, glow = .3 + S.hash(x,2,5)*.6 }) end
  end)
end
