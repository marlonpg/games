-- The shapes of weapons, shields and helms, shared by the hero (hero.lua) and the item pictures (icons.lua).
return function(S)
local sin, cos, pi, max, min, abs, rad, floor = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.rad, math.floor
local G = {}
local PLATE = S.ramp("#121319", "#20232b", "#343943", "#505762", "#767d86", "#a3a8a9", "#dadad0")
local MAIL = S.ramp("#0f0f14", "#1a1b22", "#292b34", "#3d404a", "#565a63", "#747880")
local LEATHER = S.ramp("#130c0a", "#271811", "#3f281b", "#5b3c27", "#7b5537", "#9e7349", "#c49a68")
local BLACK = S.ramp("#0b0a10", "#171520", "#252230", "#373346", "#4f4a60", "#726c80", "#a8a1ad")
local CLOTH = S.ramp("#17120f", "#2a211b", "#40342a", "#5a4b3c", "#776551", "#96836a")
local PURPLE = S.ramp("#110a18", "#211330", "#35204a", "#4d3166", "#6a4884", "#8c68a2", "#b494c4")
local GREEN = S.ramp("#0c110d", "#182018", "#273324", "#3a4932", "#526244", "#70805a", "#97a57a")

-- the flooded crypts and the kitchens
local BRONZE = S.ramp("#0f1412", "#1f2a24", "#38463a", "#5a6549", "#83845a", "#b0a873", "#dcd3a0")
local VERD = S.ramp("#0d1416", "#1a272a", "#2c3f42", "#465d5e", "#68807c", "#94a89c", "#cbd6c6")
local WEED = S.ramp("#0b110d", "#152019", "#223326", "#354a34", "#4f6545", "#738557", "#9fab7a")
local ROBE = S.ramp("#0b0c0f", "#15171b", "#22262b", "#32383d", "#475053", "#646f70")
local HIDE = S.ramp("#170b09", "#2f1712", "#4c271c", "#6d3b29", "#8f553a", "#b27a56", "#d3a680")
local SOOT = S.ramp("#0b090a", "#171314", "#262021", "#393032", "#524547", "#746264", "#a08b88")
local EMBER = S.ramp("#3c0f08", "#6e1d0b", "#a83a10", "#db661c", "#f59a37", "#ffd27a", "#fff0c0")
-- the mage, the barracks and the mirrors
local ASH = S.ramp("#0f0e10", "#1c1a1e", "#2e2b30", "#454147", "#625d62", "#857f81", "#aba5a3")
local SILVER = S.ramp("#10131a", "#232a36", "#414d5e", "#6c7d91", "#9fb2c2", "#cfdde4", "#f6fcff")
local BANNER = S.ramp("#0b0f17", "#151d2b", "#233044", "#35475f", "#50657d", "#7b8f9e", "#a9b8c0")
local RUST = S.ramp("#160b08", "#2c1710", "#4a271a", "#6b3b26", "#8d5635", "#af7a4b", "#d0a375")
local SILK = S.ramp("#17141c", "#2b2633", "#4a4354", "#70687c", "#9c94a6", "#c8c2cd", "#eeeaf0")
local GHOST = S.ramp("#0c2a26", "#16504a", "#2a8878", "#55c4aa", "#a0f0d8", "#e8fff6")
-- the gardens
local THORN = S.ramp("#0c0a0a", "#181313", "#281f1d", "#3a2e29", "#54443a", "#766450", "#9c8a6c")
local ROSE = S.ramp("#1c0709", "#380c10", "#5e151a", "#8a2224", "#b43831", "#d8614c")
local ROOTS = S.ramp("#1a1412", "#30251f", "#4d3e32", "#6e5b48", "#927c60", "#b8a27e", "#dccaa4")
local DUSTY = S.ramp("#171009", "#2c2012", "#48361d", "#6b522b", "#92733d", "#b99a58", "#dcc386")
local WING = S.ramp("#15110f", "#28201b", "#43362b", "#655240", "#8a7258", "#b19877", "#d6c29f")
G.THORN, G.ROSE, G.ROOTS, G.DUSTY, G.WING = THORN, ROSE, ROOTS, DUSTY, WING
-- the forge
local COLD = S.ramp("#0a0d13", "#141922", "#232b38", "#364253", "#506176", "#7488a0", "#a4b6c8")
local SMOKE = S.ramp("#0d0c0f", "#19171c", "#2b272d", "#433d43", "#625a5e", "#8a8080", "#b8aca6")
G.COLD, G.SMOKE = COLD, SMOKE
-- the library
local VELLUM = S.ramp("#1a130e", "#33261b", "#54412e", "#7a6146", "#a08463", "#c4a985", "#e6d0ad")
local PAGE = S.ramp("#1b1712", "#332c22", "#544a39", "#7b6e55", "#a29475", "#c8bb99", "#ece2c4")
local INK = S.ramp("#07060d", "#0f0c1a", "#1b162e", "#2b2348", "#433868", "#665a96", "#a398d0")
local FELT = S.ramp("#100e10", "#1e1b1f", "#322d33", "#4a434a", "#675f65", "#898087", "#b3aaae")
local WAX = S.ramp("#1f0808", "#3f0f0e", "#691a16", "#96291f", "#bf412e", "#e06f4f")
G.VELLUM, G.PAGE, G.INK, G.FELT, G.WAX = VELLUM, PAGE, INK, FELT, WAX
-- the cathedral
local RELIC = S.ramp("#140c07", "#2b1a0d", "#4a2f16", "#704a22", "#9a6c33", "#c4954f", "#e8c98a")
local WINE = S.ramp("#14060a", "#2a0b10", "#471319", "#6a1d21", "#8f2d2b", "#b34a3c", "#d67a5c")
local ALTAR = S.ramp("#261013", "#4c2624", "#7c4f43", "#a87f66", "#c9b08c", "#e2d3ae", "#f4ecd2")
local CANDLE = S.ramp("#2a2016", "#50402c", "#7d6748", "#a98f68", "#cfb88c", "#ecdcb6", "#fbf4de")
local REDGLASS = S.ramp("#2a0609", "#560c10", "#8a1a18", "#c0332a", "#ec6a44", "#ffb27a")
-- the last floors: grave stone, clay, winding sheets, the red pall, old bone
local TOMB = S.ramp("#0d1012", "#1a2022", "#2c3537", "#445153", "#637171", "#8a9795", "#b9c3be")
local CLAY = S.ramp("#120b08", "#24160f", "#3d271a", "#5a3d29", "#7c583c", "#a27a55", "#c9a27a")
local SHEET = S.ramp("#191a19", "#30332f", "#51554c", "#7a7d6e", "#a4a592", "#cbcab4", "#eeebd8")
local REDPALL = S.ramp("#12070a", "#260e13", "#43181e", "#632729", "#874038", "#ab6350", "#cf9072")
local BONES = S.ramp("#1b1712", "#362f24", "#5a503c", "#847758", "#ae9f7a", "#d3c59e", "#f3ead0")
G.TOMB, G.CLAY, G.SHEET, G.REDPALL, G.BONES = TOMB, CLAY, SHEET, REDPALL, BONES
G.RELIC, G.WINE, G.ALTAR, G.CANDLE, G.REDGLASS = RELIC, WINE, ALTAR, CANDLE, REDGLASS
function G.rose(C, x, y, r, b) for j = 0, 4 do local a = j/5*2*pi; C:ball(x+cos(a)*r*.5, y+sin(a)*r*.5, r*.62, r*.58, ROSE, { bias = (b or 0) + .04 + (j%2)*.1 }) end; C:ball(x, y, r*.36, r*.36, ROSE, { bias = (b or 0) - .24 }) end
G.ASH, G.SILVER, G.BANNER, G.RUST, G.SILK, G.GHOST = ASH, SILVER, BANNER, RUST, SILK, GHOST
G.BRONZE, G.VERD, G.WEED, G.ROBE, G.HIDE, G.SOOT, G.EMBER = BRONZE, VERD, WEED, ROBE, HIDE, SOOT, EMBER
G.PLATE, G.MAIL, G.LEATHER, G.BLACK, G.CLOTH, G.PURPLE, G.GREEN = PLATE, MAIL, LEATHER, BLACK, CLOTH, PURPLE, GREEN

function G.weapon(C, KIND, gx, gy, deg)
  local a = rad(deg)
  local function P(f, s) return gx + cos(a)*f - sin(a)*(s or 0), gy + sin(a)*f + cos(a)*(s or 0) end
  local function rod(f0, f1, r, ramp, tex) local x0,y0 = P(f0); local x1,y1 = P(f1); C:limb(x0,y0,x1,y1,r,r,ramp,{ tex = tex }) end
  local grain = function(t, s) return .06 * sin(t*31) - .05 * abs(s) end
  if KIND == "shovel" then
    rod(-11, 23, 1.1, S.WOOD, grain)
    local x0,y0 = P(-11,-3.2); local x1,y1 = P(-11,3.2); C:limb(x0,y0,x1,y1,1.4,1.4,S.WOOD)
    rod(17, 22, 1.9, S.IRON)
    C:blade(gx, gy, a, 21, 34, function(f)
      local k = (f-21)/13; local w = k < .14 and 3.7*(k/.14)^.4 or (k < .55 and 4.2 or 4.2*(1-((k-.55)/.45)^1.8)); return -w, w end,
      function(f, k) local e = (k-.5)*2; return e * -.65, (abs(e) > .72 and .2 or -.04) + (f > 31 and .12 or 0) end, S.STEEL)
  elseif KIND == "axe" then
    rod(-9, 22, 1.15, S.WOOD, grain)
    rod(-6, 2, 1.7, S.COAT, function(t) return .12 * sin(t*26) end)
    local px, py = P(17)
    C:blade(px, py, a + pi/2, -4, 11, function(f)
      local w = f < 0 and 2.6 + f*.35 or 2.3 + (f/11)^1.5 * 5.4
      if f > 8 then w = w * (1 - ((f-8)/3)^3 * .55) end
      return -w, w end,
      function(f, k) return (k-.5)*1.1, f > 8 and .3 or (f > 6.8 and -.16 or -.02) end, S.STEEL)
    rod(15, 19, 2, S.IRON)
  elseif KIND == "dagger" then
    rod(-5, 2, 1.3, S.COAT, function(t) return .14 * sin(t*24) end)
    local x,y = P(-5.6); C:ball(x, y, 1.4, 1.4, S.GOLD)
    C:blade(gx, gy, a, 3, 19, function(f) local k = (f-3)/16; local w = 1.9*(1-k^2.2); return -w*.8, w end,
      function(f, k) return k < .45 and -.6 or .6, k > .7 and .22 or .02 end, S.STEEL)
    local x0,y0 = P(2.6,-3); local x1,y1 = P(2.6,3); C:limb(x0,y0,x1,y1,.9,.9,S.GOLD)
  elseif KIND == "spear" then
    rod(-24, 36, 1.05, S.WOOD, grain)
    rod(31, 35, 1.8, S.IRON); rod(-25, -22, 1.5, S.IRON)
    C:blade(gx, gy, a, 34, 47, function(f) local k = (f-34)/13; local w = k < .28 and 1.2 + 8*k or 3.4*(1-((k-.28)/.72)^1.2); return -w, w end,
      function(f, k) return k < .5 and -.7 or .7, abs(k-.5) < .13 and .2 or 0 end, S.STEEL)
    for q = 0, 2 do local x0,y0 = P(30-q, 1); local x1,y1 = P(25-q*2, 4.6+q); C:limb(x0,y0,x1,y1,.8,.4,S.CAPE) end -- red cloth
  elseif KIND == "mace" then -- a small bell on a stick
    rod(-9, 19, 1.2, S.WOOD, grain); rod(-7, 2, 1.7, S.COAT, function(t) return .12 * sin(t*26) end); rod(15, 18, 2, S.IRON)
    C:blade(gx, gy, a, 17, 31, function(f) local k = (f-17)/14; local w = k < .2 and 2.4 + k*8 or (k < .8 and 4 + (k-.2)^2*3 or 5.6); return -w, w end,
      function(f, k) local e = (k-.5)*2; return e*.9, (f > 28.6 and .16 or 0) + (abs(f-26.4) < .6 and -.24 or 0) + (abs(f-20) < .6 and -.16 or 0) + (S.fbm(f/3, k*4, 4, 2)-.5)*.3 end, BRONZE)
    local x,y = P(32); C:ball(x, y, 1.7, 1.7, S.IRON, { bias = .1 })
  elseif KIND == "halberd" then -- a hook on a long pole
    rod(-22, 38, 1.1, S.WOOD, grain); rod(-23, -20, 1.6, S.IRON); rod(29, 38, 1.8, S.IRON)
    C:blade(gx, gy, a, 37, 50, function(f) local w = 2.4*(1-((f-37)/13)^1.3); return -w, w end, function(f, k) return k < .5 and -.7 or .7, .06 end, S.STEEL)
    C:blade(gx, gy, a, 28, 40, function(f) local k = (f-28)/12; local w = 3 + 6.4*sin(k*pi*.62)^1.6; return .8, w end, function(f, k) return .5, k > .74 and .28 or -.04 end, S.STEEL)
    for i = 0, 5 do local q0, q1 = i/6, (i+1)/6; local x0,y0 = P(36 - 6*q0^2, -1.6 - q0*7); local x1,y1 = P(36 - 6*q1^2, -1.6 - q1*7); C:limb(x0, y0, x1, y1, 1.5*(1-q0)+.3, 1.5*(1-q1)+.3, S.STEEL, { bias = .1 }) end
  elseif KIND == "cleaver" then
    rod(-7, 4, 1.5, S.WOOD, grain); rod(-3, -2, 1.8, S.IRON); rod(1, 2, 1.8, S.IRON)
    C:blade(gx, gy, a, 4, 28, function(f) local k = (f-4)/24; if (f-24)^2 < 2.4 and false then return end; return -1.7, k < .1 and 1.6 + k*48 or (k > .93 and 6.8 - (k-.93)*20 or 6.4 + k*.6) end,
      function(f, k, s) if (f-24)^2 + (s-1)^2 < 2.6 then return 0, -.6 end; return (k-.4)*.4, (k > .82 and .3 or -.04) + (abs(k-.8) < .03 and -.14 or 0) + (S.fbm(f/4, s/3, 8, 3)-.5)*.42 end, S.STEEL)
    for i = 0, 3 do local x,y = P(9 + i*5 + (i%2)*2, 4.4 + (i%2)); C:dot(x, y, S.BLOOD, { flat = true, glow = .35 }) end
  elseif KIND == "spit" then -- an iron bar for a whole ox
    rod(-22, 40, 1, S.IRON, function(t, s) return .1*sin(t*60) end); rod(-6, 3, 1.5, S.COAT, function(t) return .14*sin(t*30) end)
    C:blade(gx, gy, a, 38, 50, function(f) local w = 1.7*(1-((f-38)/12)^1.2); return -w, w end, function(f, k) return k < .5 and -.7 or .7, .1 end, S.STEEL)
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(33, 0); local x1,y1 = P(33.6, s*4); local x2,y2 = P(39, s*4.4); C:limb(x0,y0,x1,y1,1,.9,S.IRON,{ bias = .08 }); C:limb(x1,y1,x2,y2,.9,.3,S.STEEL,{ bias = .1 }) end
    local x0,y0 = P(-22, 0); local x1,y1 = P(-22, 4); local x2,y2 = P(-26, 4); C:limb(x0,y0,x1,y1,1,1,S.IRON); C:limb(x1,y1,x2,y2,1.2,1.2,S.WOOD)
  elseif KIND == "branch" then -- torn from the gallows tree
    local pts = { {-26,.6}, {-14,-1}, {-3,.7}, {8,-.8}, {18,1.2}, {27,-1}, {34,1.6} }
    for i = 1, #pts-1 do local x0,y0 = P(pts[i][1], pts[i][2]); local x1,y1 = P(pts[i+1][1], pts[i+1][2]); C:limb(x0,y0,x1,y1,1.5,1.4,S.WOOD,{ tex = grain }) end
    local function twig(f0,s0,f1,s1,r) local x0,y0 = P(f0,s0); local x1,y1 = P(f1,s1); C:limb(x0,y0,x1,y1,r,.4,S.WOOD,{ bias = .06 }) end
    twig(27,-1, 35,-6, 1.2); twig(33,1, 40,6, 1.2); twig(34,1.6, 43,0, 1.1); twig(18,1.2, 24,6, 1); twig(37,4, 39,9, .7); twig(31,-3.4, 32,-8, .7)
    local x0,y0 = P(24,6); C:limb(x0,y0,x0,y0+5,.5,.5,S.LINEN); C:ball(x0,y0+7,2.1,2.3,S.BONE,{ bias = .1 }); C:dot(x0+.6,y0+7,S.DARK,{ flat = true, glow = .3 }); C:dot(x0-.8,y0+7,S.DARK,{ flat = true, glow = .3 })
  elseif KIND == "candle" then -- a church candlestick, and the wax of a hundred years
    rod(-26, 28, 1.1, S.IRON, function(t, s) return .1*sin(t*44) end); rod(-5, 3, 1.6, S.COAT, function(t) return .14*sin(t*30) end)
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(22, 0); local x1,y1 = P(24, s*5); local x2,y2 = P(28.5, s*5.4); C:limb(x0,y0,x1,y1,.9,.8,S.IRON,{ bias = .1 }); C:limb(x1,y1,x2,y2,1,1.3,S.LINEN,{ bias = .06 }); C:dot(x2,y2,EMBER,{ flat = true, glow = .8 }) end
    local x0,y0 = P(27.4,-3.4); local x1,y1 = P(27.4,3.4); C:limb(x0,y0,x1,y1,1.1,1.1,S.GOLD); rod(28, 36, 2.2, S.LINEN, function(t, s) return .1*sin(t*20+s*3) end)
    C:blade(gx, gy, a, 36, 43, function(f) local k = (f-36)/7; local w = 2.2*sin(min(1,k*1.5+.25)*pi*.5)*(1-k^2); return -w, w end, function(f, k) return 0, .3 - abs(k-.5)*.5 end, EMBER)
  elseif KIND == "crosier" then -- the crook of the Abbot, with his light in it
    rod(-26, 28, 1.15, BRONZE, function(t, s) return .1*sin(t*50) end); rod(-5, 3, 1.6, WEED, function(t) return .14*sin(t*30) end); rod(23, 26, 2, BRONZE)
    for i = 0, 13 do local function q(j) local w = j/14*1.62*pi; local r = 7 - j*.17; return P(30 + sin(w)*r + 1, (1-cos(w))*r) end; local x0,y0 = q(i); local x1,y1 = q(i+1); C:limb(x0,y0,x1,y1,1.4-i*.04,1.36-i*.04,BRONZE,{ bias = .08 }) end
    local x,y = P(31.4, 6.4); C:ball(x,y,2.5,2.5,GHOST,{ bias = .3 }); C:dot(x,y,GHOST,{ flat = true, glow = 1 })
  elseif KIND == "marrow" then -- one long bone, still hot inside
    rod(-25, 30, 1.5, S.BONE, function(t, s) return (S.fbm(t*9, s*2, 3, 2)-.5)*.3 end); rod(-5, 3, 1.9, S.COAT, function(t) return .14*sin(t*30) end)
    for _, s in ipairs({ -1, 1 }) do local x,y = P(-26, s*1.6); C:ball(x,y,2,2,S.BONE,{ bias = .04 }); x,y = P(31, s*3); C:ball(x,y,3,3,S.BONE,{ bias = .06 }); local x0,y0 = P(32, s*3); local x1,y1 = P(39, s*5.6); local x2,y2 = P(44, s*2.6); C:limb(x0,y0,x1,y1,1.6,1.1,S.BONE,{ bias = .1 }); C:limb(x1,y1,x2,y2,1.1,.4,S.BONE,{ bias = .1 }) end
    local x,y = P(37, 0); C:ball(x,y,2.8,2.8,EMBER,{ bias = .2 }); C:dot(x,y,EMBER,{ flat = true, glow = 1 }); for q = 0, 3 do local u,v = P(10+q*5, 0); C:dot(u,v,EMBER,{ flat = true, glow = .5 }) end
  elseif KIND == "beacon" then -- the signal fire of a wall that fell
    rod(-26, 28, 1.25, S.WOOD, grain); rod(-5, 3, 1.7, S.COAT, function(t) return .14*sin(t*30) end); rod(-27, -23, 1.7, S.IRON); rod(24, 29, 2.1, S.IRON)
    C:blade(gx, gy, a, 30, 41, function(f) local k = (f-30)/11; local w = 4*sin(min(1, k*1.3+.3)*pi*.5)*(1-k^3); return -w, w end, function(f, k) return 0, .26 - abs(k-.5)*.6 end, EMBER)
    for _, s in ipairs({ -5.4, 0, 5.4 }) do local x0,y0 = P(29, s*.5); local x1,y1 = P(35, s); local x2,y2 = P(42, s*.7); C:limb(x0,y0,x1,y1,.8,.8,S.IRON,{ bias = .1 }); C:limb(x1,y1,x2,y2,.8,.5,S.IRON,{ bias = .1 }) end
    for _, f in ipairs({ 30, 36 }) do local x0,y0 = P(f,-5.2); local x1,y1 = P(f,5.2); C:limb(x0,y0,x1,y1,.8,.8,S.IRON,{ bias = .16 }) end
  elseif KIND == "mirror" then -- a hand mirror for somebody very tall
    rod(-26, 27, 1.15, SILVER, function(t, s) return .1*sin(t*60) end); rod(-5, 3, 1.6, PURPLE, function(t) return .14*sin(t*30) end); rod(24, 27, 2, S.GOLD)
    C:blade(gx, gy, a, 27, 45, function(f) local w = 7*math.sqrt(max(0, 1-((f-36)/9)^2)); return -w, w end, function(f, k) local e = (k-.5)*2; return e*.2, (sin((f+k*14)*.5) > .6 and .34 or -.06) end, SILVER)
    for i = 0, 15 do local q0, q1 = i/16*2*pi, (i+1)/16*2*pi; local x0,y0 = P(36+cos(q0)*9, sin(q0)*7); local x1,y1 = P(36+cos(q1)*9, sin(q1)*7); C:limb(x0,y0,x1,y1,1.1,1.1,S.GOLD,{ bias = .02 }) end
    local x,y = P(46.5, 0); C:ball(x,y,1.6,1.6,PURPLE,{ bias = .3 })
  elseif KIND == "hammer" then -- it opened gates
    rod(-14, 26, 1.35, S.WOOD, grain); rod(-9, 3, 1.8, S.COAT, function(t) return .14*sin(t*36) end); rod(-15, -13, 2, S.IRON); rod(18, 21, 2.1, S.IRON)
    local px, py = P(27); C:blade(px, py, a + pi/2, -10, 10, function(f) local w = abs(f) > 7.4 and 6.2 or (abs(f) > 5 and 4.4 or 5); return -w, w end,
      function(f, k) return (k-.5)*1.2, (abs(f) > 7.4 and .12 or -.06) + (abs(abs(f)-7) < .5 and -.26 or 0) + (S.fbm(f/3, k*4, 6, 2)-.5)*.36 end, S.IRON)
    C:blade(gx, gy, a, 32, 39, function(f) local w = 2.4*(1-(f-32)/7); return -w, w end, function(f, k) return k < .5 and -.7 or .7, .06 end, S.STEEL)
    local x0,y0 = P(22,-3); local x1,y1 = P(32,-3); C:limb(x0,y0,x1,y1,.8,.8,RUST,{ bias = .1 })
  elseif KIND == "saber" then -- the captain's own
    rod(-6, 3, 1.35, S.COAT, function(t) return .14*sin(t*24) end); local x,y = P(-7); C:ball(x, y, 1.5, 1.5, S.GOLD, { bias = .1 })
    C:blade(gx, gy, a, 4, 34, function(f) local k = (f-4)/30; local c = -4.6*k*k; local w = k < .8 and 2 + .4*k or 2.3*(1-(k-.8)/.2); return c - w*.7, c + w end,
      function(f, k) return k < .4 and -.5 or .6, (k > .72 and .26 or (k < .3 and -.16 or .02)) end, S.STEEL)
    for i = 0, 6 do local q0, q1 = i/7*pi, (i+1)/7*pi; local x0,y0 = P(-2 - cos(q0)*5.4, sin(q0)*3.8); local x1,y1 = P(-2 - cos(q1)*5.4, sin(q1)*3.8); C:limb(x0,y0,x1,y1,.8,.8,S.GOLD,{ bias = .06 }) end
  elseif KIND == "rapier" then
    rod(-7, 3, 1.1, S.COAT, function(t) return .14*sin(t*30) end); local x,y = P(-8); C:ball(x, y, 1.6, 1.6, SILVER, { bias = .1 })
    C:blade(gx, gy, a, 4, 41, function(f) local w = 1.3*(1-((f-4)/37)^3) + .1; return -w, w end, function(f, k) return k < .5 and -.6 or .6, .16 end, SILVER)
    C:blade(gx, gy, a, 1.6, 6, function(f) local w = 4.8*math.sqrt(max(0, 1-((f-1.6)/4.6)^2)); return -w, w end, function(f, k) return (k-.5)*1.4, .02 end, S.GOLD)
    local x0,y0 = P(2,4); local x1,y1 = P(-6,3.4); C:limb(x0,y0,x1,y1,.7,.6,S.GOLD,{ bias = .1 })
  elseif KIND == "shard" then -- a piece of the great mirror
    rod(-13, 5, 1.6, S.LINEN, function(t) return .2*sin(t*30) end); rod(4, 8, 2.4, S.IRON)
    C:blade(gx, gy, a, 6, 50, function(f) local k = (f-6)/44; local j = (S.hash(floor(f/5), 3, 8)-.5)*2.2; local w = (4.6 - k*1.4)*(k > .8 and (1-k)/.2 or 1); return -w + (k < .8 and j or 0) - k*2, w + (k < .8 and j*.4 or 0) - k*2 end,
      function(f, k) local band = sin(f*.5 + k*5); return k < .5 and -.5 or .5, (band > .7 and .4 or (band < -.6 and -.16 or 0)) + (abs(k-.42) < .06 and .22 or 0) end, SILVER)
    for q = 0, 2 do local x0,y0 = P(5-q*4, -1); local x1,y1 = P(2-q*4, 4+q); C:limb(x0,y0,x1,y1,.8,.4,S.LINEN) end
  elseif KIND == "thorn" then -- two stems that strangle each other, and a flower that opens for blood
    for _, s in ipairs({ -1, 1 }) do local px, py; for i = 0, 22 do local f = -26 + i*2.5; local x, y = P(f, s*1.5*sin(i*.62)); if px then C:limb(px, py, x, y, 1.15, 1.1, THORN, { bias = s*.05 + .06 }) end; px, py = x, y end end
    rod(-5, 3, 1.7, S.COAT, function(t) return .14*sin(t*30) end)
    for i = 0, 8 do local f, s = -22 + i*6, i%2 == 0 and 1 or -1; if f < -7 or f > 5 then local x0,y0 = P(f, s*1.6); local x1,y1 = P(f+1.6, s*4.6); C:limb(x0,y0,x1,y1,.8,.2,S.BONE,{ bias = .02 }) end end
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(28, s); local x1,y1 = P(34, s*6); local x2,y2 = P(42, s*5.4); C:limb(x0,y0,x1,y1,1.2,1,THORN,{ bias = .08 }); C:limb(x1,y1,x2,y2,1,.3,THORN,{ bias = .1 }) end
    local x,y = P(36.4, 0); G.rose(C, x, y, 5, .1); C:dot(x, y, EMBER, { flat = true, glow = .5 })
  elseif KIND == "sickle" then -- for grafting. It knows where to cut
    rod(-7, 5, 1.4, S.WOOD, grain); rod(4, 7, 1.9, S.IRON); local px, py = P(-7.6); C:ball(px, py, 1.7, 1.7, S.WOOD, { bias = .1 })
    local lx, ly; for i = 0, 15 do local k = i/15; local w = -1.5 + k*3.5; local r = 9.4; local f, s = 15.6 + sin(w)*r, 4.6 - cos(w)*r; local x, y = P(f, s); if lx then C:limb(lx, ly, x, y, 2.5*(1-k)^.6 + .35, 2.5*(1-k)^.6 + .3, S.STEEL, { bias = k > .7 and .16 or .02 }); local ex, ey = P(15.6 + sin(w)*(r-1.7), 4.6 - cos(w)*(r-1.7)); C:dot(ex, ey, S.STEEL, { flat = true, glow = .95 }) end; lx, ly = x, y end
  elseif KIND == "scythe" then -- for wheat, once
    local bow = function(f) return 1.8*sin((f+22)/58*pi) end
    local px, py; for i = 0, 14 do local f = -22 + i*4.2; local x, y = P(f, bow(f)); if px then C:limb(px, py, x, y, 1.3, 1.25, S.WOOD, { tex = grain, bias = .02 }) end; px, py = x, y end
    local hx, hy = P(6, 1.6); local kx, ky = P(8, -4.4); C:limb(hx, hy, kx, ky, 1, 1.1, S.WOOD, { bias = .1 }); rod(33, 39, 2.1, S.IRON)
    local lx, ly; for i = 0, 22 do local k = i/22; local s = 1 + k*30; local f = 38.6 + 3.4*sin(k*2.2) - 15*k^2.1; local x, y = P(f, s); local w = 3.3*(1-k^1.8) + .3; if lx then C:limb(lx, ly, x, y, w, w, S.STEEL, { bias = -.05 + (S.fbm(k*9, 3, 4, 2)-.5)*.3 }) end; lx, ly = x, y end
    for i = 1, 40 do local k = i/40; local s = 1 + k*30; local f = 38.6 + 3.4*sin(k*2.2) - 15*k^2.1 - 3*(1-k^1.8); local x, y = P(f, s); C:dot(x, y, S.STEEL, { flat = true, glow = .92 }) end
  elseif KIND == "brand" then -- it writes his mark, and it is never cold
    rod(-9, 5, 1.6, S.COAT, function(t) return .14*sin(t*30) end); rod(-11, -9, 2, S.IRON); rod(4, 27, 1.3, COLD, function(t) return .08*sin(t*22) end); rod(5, 7, 2, S.IRON); rod(20, 27, 1.4, RUST)
    local function arc(f, s, r, q0, q1, n) for i = 0, n-1 do local a0, a1 = q0 + (q1-q0)*i/n, q0 + (q1-q0)*(i+1)/n; local x0,y0 = P(f+cos(a0)*r, s+sin(a0)*r); local x1,y1 = P(f+cos(a1)*r, s+sin(a1)*r); C:limb(x0,y0,x1,y1,1.5,1.5,EMBER,{ bias = .12 }) end end
    arc(33, 0, 5, .5, 2*pi-.5, 12); for _, q in ipairs({ {-4, 0, 5, 0}, {0, -5, 0, 5} }) do local x0,y0 = P(33+q[1], q[2]); local x1,y1 = P(33+q[3], q[4]); C:limb(x0,y0,x1,y1,1.2,1.2,EMBER,{ bias = .2 }) end
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(37, s*2.6); local x1,y1 = P(42, s*4.4); C:limb(x0,y0,x1,y1,1.4,.5,EMBER,{ bias = .3 }) end; local x,y = P(33, 0); C:dot(x, y, EMBER, { flat = true, glow = 1 })
  elseif KIND == "maul" then -- half an anvil on a beam
    rod(-20, 34, 1.7, S.WOOD, grain); rod(-10, 4, 2.2, S.COAT, function(t) return .14*sin(t*36) end); rod(-22, -19, 2.4, S.IRON); rod(28, 32, 2.8, RUST)
    local px, py = P(39); C:blade(px, py, a + pi/2, -11, 17, function(f) if f > 8 then local w = 5.4*(1-(f-8)/9.4)^.8; return -w-1.6, w-1.6 end; local w = f < -8.6 and 7.8 or (f < -7 and 6 or 6.8); return -w, w end,
      function(f, k) return (k-.5)*1.3, (f < -8.6 and .2 or -.04) + (abs(f+7.8) < .6 and -.28 or 0) + (S.fbm(f/3, k*4, 16, 2)-.5)*.34 end, COLD)
    for _, q in ipairs({ -3, 2 }) do local x0,y0 = P(32, q); local x1,y1 = P(46, q); C:limb(x0,y0,x1,y1,.8,.8,RUST,{ bias = .1 }) end; for i = 0, 3 do local x,y = P(34+i*3.4, -11); C:dot(x, y, EMBER, { flat = true, glow = .4 + i*.12 }) end
  elseif KIND == "crucible" then -- a little pot that never cools, in an iron claw
    rod(-26, 27, 1.2, COLD, function(t) return .07*sin(t*40) end); rod(-5, 3, 1.7, S.COAT, function(t) return .14*sin(t*30) end); rod(-28, -25, 1.7, S.IRON); rod(24, 28, 2.1, RUST)
    C:blade(gx, gy, a, 29, 39, function(f) local k = (f-29)/10; local w = 3 + 3.4*k^.6; return -w, w end, function(f, k) return (k-.5)*1.4, (f > 37.4 and .24 or 0) + (S.fbm(f/2, k*4, 6, 2)-.5)*.3 end, S.IRON)
    for i = 0, 8 do local s = -5 + i*1.25; local x0,y0 = P(39.6, s); C:ball(x0, y0, 1.5, 1.5, EMBER, { bias = .3 }) end; for _, q in ipairs({ {-3, 5}, {2.4, 7} }) do local x0,y0 = P(39, q[1]); local x1,y1 = P(39-q[2], q[1]*1.5); C:limb(x0,y0,x1,y1,.9,.6,EMBER,{ bias = .06 }) end
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(27, s*1.6); local x1,y1 = P(33, s*8); local x2,y2 = P(43, s*7.4); C:limb(x0,y0,x1,y1,1.1,1,COLD,{ bias = .1 }); C:limb(x1,y1,x2,y2,1,.4,COLD,{ bias = .14 }) end; local x,y = P(42, 0); C:dot(x, y, EMBER, { flat = true, glow = 1 }); x,y = P(44.4, 1.6); C:dot(x, y, EMBER, { flat = true, glow = .8 })
  elseif KIND == "quill" then -- a feather as long as a man, and a point of steel. It still drips
    rod(-24, 38, 1.05, S.BONE, function(t, s) return .08*sin(t*40) end); rod(-5, 3, 1.5, S.COAT, function(t) return .14*sin(t*30) end); rod(33, 37, 1.7, S.GOLD)
    for _, d in ipairs({ -1, 1 }) do C:blade(gx, gy, a, -25, -7, function(f) local k = (f+25)/18; local w = 5.4*sin(min(1, .16 + k*1.1)*pi)^.7 * (S.hash(floor(f/2), d+3, 5) > .8 and .6 or 1); if d < 0 then return -w, 0 end; return 0, w*.7 end, function(f, k) return d*.7, .08 + .16*sin(f*1.9 + k*5) end, PAGE) end
    C:blade(gx, gy, a, 36, 49, function(f) local k = (f-36)/13; local w = k < .3 and 1.2 + 6*k or 3*(1-((k-.3)/.7)^1.1); return -w, w end, function(f, k) return k < .5 and -.7 or .7, abs(k-.5) < .1 and -.5 or .06 end, S.STEEL)
    for _, f in ipairs({ 43, 45, 47, 49 }) do local x,y = P(f, 0); C:ball(x, y, 1.2, 1, INK, { bias = .12 }) end
  elseif KIND == "tome" then -- a book with iron corners on a chain, and the chain on a stick
    rod(-14, 12, 1.5, S.WOOD, grain); rod(-9, 3, 2, S.COAT, function(t) return .14*sin(t*36) end); rod(-16, -13, 2.2, S.IRON); rod(11, 14, 2.1, S.IRON)
    for i = 0, 5 do local x,y = P(15 + i*2.6, sin(i*1.3)*.8); C:ball(x, y, i%2 == 0 and 2 or 1.2, i%2 == 0 and 1.3 or 1.8, S.IRON, { bias = .12 }) end
    C:blade(gx, gy, a, 29, 50, function(f) return -8, 8 end, function(f, k, s) local rim = f < 31 or f > 48 or k > .9; if k < .14 then return -.6, .1 end; if k > .86 then return .3, (floor(f*1.4) % 2 == 0) and .24 or -.04 end; return (k-.5)*.7, (rim and .1 or -.04) + (S.fbm(f/4, k*4, 6, 3)-.5)*.4 end, HIDE)
    for _, q in ipairs({ {30.4, -6.6}, {30.4, 6.4}, {48.6, -6.6}, {48.6, 6.4} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 2.3, 2.3, S.IRON, { bias = .16 }) end
    for _, f in ipairs({ 35, 44 }) do local x0,y0 = P(f, -8); local x1,y1 = P(f, 8.4); C:limb(x0,y0,x1,y1,1.1,1.1,S.IRON,{ bias = .1 }) end; local x,y = P(39.5, 0); C:ball(x, y, 2.8, 2.8, S.GOLD, { bias = .04 }); C:dot(x, y, S.DARK, { flat = true, glow = .3 })
  elseif KIND == "inkwell" then -- a well of glass in a claw of brass. It is never empty
    rod(-26, 27, 1.15, BLACK, function(t) return .08*sin(t*44) end); rod(-5, 3, 1.6, S.COAT, function(t) return .14*sin(t*30) end); rod(-28, -25, 1.6, S.GOLD); rod(24, 28, 2, S.GOLD)
    local cx, cy = P(35, 0); C:ball(cx, cy, 6, 6, INK, { bias = .1 }); for _, q in ipairs({ {38, -2.6}, {37, -3.6}, {33, 2.6} }) do local x,y = P(q[1], q[2]); C:dot(x, y, INK, { flat = true, glow = 1 }) end
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(28, s*1.4); local x1,y1 = P(32, s*7); local x2,y2 = P(40, s*5.6); C:limb(x0,y0,x1,y1,1,.9,S.GOLD,{ bias = .02 }); C:limb(x1,y1,x2,y2,.9,.4,S.GOLD,{ bias = .06 }) end
    local x0,y0 = P(41, -2.6); local x1,y1 = P(41, 2.6); C:limb(x0,y0,x1,y1,1.2,1.2,S.GOLD,{ bias = .1 }); for i, q in ipairs({ {44, 1}, {47.4, -1.6}, {50, .6} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 1.9 - i*.4, 1.9 - i*.4, INK, { bias = .3 }) end
  elseif KIND == "nail" then -- as long as an arm, forged with four edges, and the head is still flat from the hammer
    rod(-8, 5, 1.6, S.COAT, function(t) return .16*sin(t*36) end); C:blade(gx, gy, a, -13, -8, function(f) local w = 4.6 - abs(f+10.5)*.3; return -w, w end, function(f, k) return (k-.5)*1.2, (f < -11.4 and .22 or -.04) + (S.fbm(f, k*4, 3, 2)-.5)*.3 end, S.IRON)
    C:blade(gx, gy, a, 4, 45, function(f) local k = (f-4)/41; local w = 2.9*(1 - k^1.5) + .2; return -w, w end, function(f, k) return k < .5 and -.75 or .75, (abs(k-.5) < .12 and .24 or -.02) + (S.fbm(f/3, k*3, 4, 3)-.5)*.4 end, S.STEEL)
    for _, q in ipairs({ {30, .6}, {33, -.4}, {36, .3}, {38, 0}, {41, .2} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 1.7, .9, S.BLOOD, { bias = .06, rot = a }) end; local x0,y0 = P(5, -3.4); local x1,y1 = P(5, 3.4); C:limb(x0,y0,x1,y1,1.2,1.2,S.IRON,{ bias = .1 })
  elseif KIND == "cross" then -- it was carried in front of kings. The gold is thin, and below it is iron
    rod(-14, 24, 1.5, S.WOOD, grain); rod(-9, 3, 2, WINE, function(t) return .14*sin(t*36) end); rod(-16, -13, 2.2, RELIC); rod(20, 25, 2.4, RELIC)
    C:blade(gx, gy, a, 24, 52, function(f) local w = 2.8 + (f > 50 and 1 or 0); return -w, w end, function(f, k) return (k-.5)*1.4, (k < .2 or k > .8) and .16 or (S.fbm(f/3, k*4, 6, 3)-.5)*.4 end, RELIC); C:blade(gx, gy, a, 36, 42.4, function(f) return -11, 11 end, function(f, k) return (f-39)*.2, (S.fbm(f/3, k*9, 7, 3)-.5)*.4 end, RELIC)
    for _, q in ipairs({ {39.2, -11.4}, {39.2, 11.4}, {52, 0} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 2.8, 2.8, RELIC, { bias = .12 }) end; for i = 0, 15 do local t0, t1 = i/16*2*pi, (i+1)/16*2*pi; local x0,y0 = P(39.2+cos(t0)*7.6, sin(t0)*7.6); local x1,y1 = P(39.2+cos(t1)*7.6, sin(t1)*7.6); C:limb(x0,y0,x1,y1,.9,.9,S.IRON,{ bias = .14 }) end
    local x,y = P(39.2, 0); C:ball(x, y, 2.9, 2.9, REDGLASS, { bias = .1 }); C:dot(x-1, y-1, REDGLASS, { flat = true, glow = 1 })
  elseif KIND == "censer" then -- a crook, and a pot of coals hangs in it
    rod(-26, 26, 1.15, S.WOOD, function(t) return .08*sin(t*44) end); rod(-5, 3, 1.6, S.COAT, function(t) return .14*sin(t*30) end); rod(-28, -25, 1.6, RELIC); rod(22, 27, 1.9, RELIC)
    local px, py = P(26, 0); for i = 1, 9 do local t = i/9*3.9; local x,y = P(33 - cos(t)*7, -6 + 6 + sin(t)*6.4); C:limb(px, py, x, y, 1.3, 1.2, RELIC, { bias = .04 }); px, py = x, y end
    local cx, cy = P(35, -1); C:ball(cx, cy, 4.6, 4.2, S.IRON, { bias = .06 }); C:ball(cx, cy - 1.6, 3.8, 1.6, EMBER, { bias = .2 }); for _, q in ipairs({ {-2, -2}, {0, -3}, {2, -2}, {1, -1} }) do C:dot(cx+q[1], cy+q[2], EMBER, { flat = true, glow = .7 + .3*(q[1]%2) }) end; C:limb(cx-4.4, cy, cx+4.4, cy, .8, .8, RELIC, { bias = .16 }); C:limb(cx, cy+4, cx, cy+6.4, 1.1, .4, RELIC, { bias = .1 })
    for i, q in ipairs({ {42, .8}, {46, -1.4}, {50, .4} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 2 - i*.35, 2 - i*.35, SMOKE, { bias = .1 }) end
  elseif KIND == "regent" then -- the sword of whoever was King. Nine names on it, and room for one more
    rod(-9, 4, 1.4, WINE, function(t) return .16*sin(t*36) end); rod(-12, -9, 2.4, S.GOLD); local x,y = P(-12.6); C:ball(x, y, 2.3, 2.3, REDGLASS, { bias = .16 })
    C:blade(gx, gy, a, 5, 40, function(f) local k = (f-5)/35; local w = k < .84 and 2.7-.4*k or 2.4*(1-(k-.84)/.16)^.8; return -w, w end, function(f, k) return k < .5 and -.65 or .65, (abs(k-.5) < .16 and (floor(f/3)%2 == 0 and -.34 or -.12) or .06) + ((k < .14 or k > .86) and .18 or 0) end, S.STEEL)
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(4.6, 0); local x1,y1 = P(4.2, s*6.4); local x2,y2 = P(8, s*8.2); C:limb(x0,y0,x1,y1,1.5,1.3,S.GOLD,{ bias = .04 }); C:limb(x1,y1,x2,y2,1.2,.4,S.GOLD,{ bias = .12 }) end; for k = -1, 1 do local x0,y0 = P(5, k*2.2); local x1,y1 = P(9.6 - abs(k)*1.4, k*2.6); C:limb(x0,y0,x1,y1,1.1,.4,S.GOLD,{ bias = .1 }) end
  elseif KIND == "spade" then -- it was his second best one. As long as a man, and the blade has a cutting edge
    rod(-20, 28, 1.5, S.WOOD, grain); local x0,y0 = P(-21, -4.4); local x1,y1 = P(-21, 4.4); C:limb(x0,y0,x1,y1,1.6,1.6,S.WOOD,{ bias = .1 }); rod(-4, 3, 1.9, S.COAT, function(t) return .14*sin(t*36) end); rod(25, 32, 2.4, S.IRON)
    C:blade(gx, gy, a, 30, 52, function(f) local k = (f-30)/22; local w = k < .1 and 6 + k*22 or (k < .66 and 8.2 or 8.2*math.sqrt(max(.02, 1 - ((k-.66)/.36)^2))); return -w, w end, function(f, k) local rim = k < .1 or k > .9 or f > 50; return (k-.5)*1.1, (rim and .24 or -.04) + (abs(k-.5) < .06 and .2 or 0) + (S.fbm(f/4, k*5, 6, 3)-.5)*.5 end, TOMB)
    for _, q in ipairs({ {45, 3.4, 2}, {48, -2.6, 2.4}, {41, -4.6, 1.6}, {50, 1, 1.8} }) do local x,y = P(q[1], q[2]); C:ball(x, y, q[3], q[3]*.7, CLAY, { bias = .02 }) end
  elseif KIND == "gravelamp" then -- the lantern of the night watch on a long hook. It burns green for whoever is under the ground
    rod(-26, 27, 1.2, S.WOOD, function(t) return .08*sin(t*44) end); rod(-5, 3, 1.6, S.COAT, function(t) return .14*sin(t*30) end); rod(-28, -25, 1.7, S.IRON); rod(22, 27, 1.8, S.IRON)
    local px, py = P(27, 0); for i = 1, 8 do local t = i/8*pi; local x,y = P(27 + sin(t)*13, -5.4 + cos(t)*5.4); C:limb(px, py, x, y, 1.3, 1.1, S.IRON, { bias = .1 }); px, py = x, y end
    local cx, cy = P(35, -7); C:limb(cx, cy-7, cx, cy-4, .8, .8, S.IRON); C:ball(cx, cy-3.6, 4.4, 1.8, S.IRON, { bias = .1 }); C:ball(cx, cy+1, 3.6, 4, GHOST, { bias = .24 }); C:dot(cx, cy+1, GHOST, { flat = true, glow = 1 }); C:dot(cx, cy, GHOST, { flat = true, glow = 1 }); C:dot(cx, cy-1, GHOST, { flat = true, glow = .8 }); for _, d in ipairs({ -3.4, 0, 3.4 }) do C:limb(cx+d, cy-2.6, cx+d, cy+4.6, .6, .6, S.IRON, { bias = .14 }) end; C:ball(cx, cy+5.2, 4.2, 1.5, S.IRON, { bias = .06 })
  elseif KIND == "headsman" then -- a wide, long edge, and a beard. The wood is dark where the hands were
    rod(-13, 31, 1.35, S.WOOD, grain); rod(-9, 3, 1.8, S.COAT, function(t) return .14*sin(t*36) end); rod(-15, -12, 1.9, S.IRON); rod(21, 30, 2.1, S.IRON)
    local px, py = P(26); C:blade(px, py, a + pi/2, -5, 14, function(f) if f < 0 then return -2.4 - f*.3, 2.4 + f*.3 end; local k = f/14; return -(2.6 + k^1.4*6.2), 2.6 + k^1.2*8.6*(1 - max(0, k-.86)*1.6) end,
      function(f, k) local e = f > 11; return (k-.5)*1.1, (e and .32 or (f > 9.6 and -.2 or -.03)) + (S.fbm(f/3, k*6, 5, 3)-.5)*.42 end, S.STEEL)
    for _, q in ipairs({ {22.6, 9}, {25, 11}, {20.4, 10} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 1.5, 1, S.BLOOD, { bias = .02 }) end
  elseif KIND == "stake" then -- the pole of a scarecrow, cut to a point and burnt hard. Straw and one red rag still hang on it
    rod(-25, 42, 1.4, G.ROOTS, function(t, s) return (S.fbm(t*12, s*2, 3, 2)-.5)*.5 end); rod(-5, 3, 1.8, S.COAT, function(t) return .14*sin(t*30) end)
    C:blade(gx, gy, a, 37, 50, function(f) local k = (f-37)/13; local w = 2.5*(1-k^1.3); return -w, w end, function(f, k) return k < .5 and -.6 or .6, (f > 45 and -.3 or .02) + (S.fbm(f/2, k*4, 8, 2)-.5)*.4 end, G.THORN)
    for i = 0, 5 do local x0,y0 = P(30 + (i%3)*1.6, 0); local s = i < 3 and 1 or -1; local x1,y1 = P(23 - (i%3)*2.4, s*(4 + (i%3)*1.4)); C:limb(x0,y0,x1,y1,.9,.3,G.DUSTY,{ bias = .04 + i*.02 }) end
    for _, f in ipairs({ 29, 31, 33 }) do local x0,y0 = P(f,-2); local x1,y1 = P(f+.6,2); C:limb(x0,y0,x1,y1,.7,.7,G.DUSTY,{ bias = -.12 }) end; local x0,y0 = P(29, 1); local x1,y1 = P(20, 5.4); C:limb(x0,y0,x1,y1,1.2,.5,G.ROSE)
  elseif KIND == "furnace" then -- it still has the colour of the fire
    rod(-13, 30, 1.45, G.COLD, function(t, s) return .08*sin(t*36) end); rod(-9, 3, 1.9, G.HIDE, function(t) return .16*sin(t*34) end); rod(-15, -12, 2.1, S.IRON); rod(21, 32, 2.3, S.IRON)
    local px, py = P(27); C:blade(px, py, a + pi/2, -8, 14, function(f) if f < 0 then local k = -f/8; return -3*(1-k*.75), 3*(1-k*.75) end; local k = f/14; return -(3 + k^1.7*6.4), 3 + k^1.7*6.4 end, function(f, k) return (k-.5)*1, (S.fbm(f/3, k*6, 9, 3)-.5)*.5 - .06 end, G.SOOT)
    C:blade(px, py, a + pi/2, 9.4, 14.4, function(f) local w = 5.4 + ((f-9)/5)*3.6; return -w, w end, function(f, k) return 0, (f > 12.6 and .44 or (f > 11 and .16 or -.16)) + (S.fbm(f, k*8, 3, 2)-.5)*.3 end, EMBER)
    for _, q in ipairs({ {27, 4}, {25, 6.4}, {29.4, 6.8}, {27.6, 1.6} }) do local x,y = P(q[1], q[2]); C:dot(x, y, EMBER, { flat = true, glow = .72 }) end
  elseif KIND == "lance" then -- a plain spear of a soldier. Somebody put gold on it later
    rod(-25, 38, 1.2, S.WOOD, grain); rod(-5, 3, 1.7, WINE, function(t) return .14*sin(t*30) end); rod(-27, -24, 1.8, RELIC); rod(31, 38, 2, RELIC); for _, f in ipairs({ 32, 35, 38 }) do local x0,y0 = P(f,-2.3); local x1,y1 = P(f,2.3); C:limb(x0,y0,x1,y1,.8,.8,S.GOLD,{ bias = .1 }) end
    C:blade(gx, gy, a, 37, 52, function(f) local k = (f-37)/15; local w = k < .24 and 1.6 + k*10 or 4*(1-((k-.24)/.76)^1.15); return -w, w end, function(f, k) return k < .5 and -.75 or .75, (abs(k-.5) < .1 and .3 or 0) + (f < 39 and -.1 or 0) end, S.STEEL)
    for _, s in ipairs({ -1, 1 }) do local x0,y0 = P(36, s*1); local x1,y1 = P(39.4, s*5.4); C:limb(x0,y0,x1,y1,1.1,.4,S.STEEL,{ bias = .04 }) end; for _, q in ipairs({ {47, .4}, {44, 1}, {41, .8}, {38, 1.4}, {34, 1.2} }) do local x,y = P(q[1], q[2]); C:ball(x, y, 1.3, .8, S.BLOOD, { bias = .1, rot = a }) end
  elseif KIND == "splitter" then -- two edges, a skull between them, and the piece of a crown that never came out
    rod(-15, 35, 1.5, BLACK, function(t) return .08*sin(t*44) end); rod(-10, 3, 1.9, REDPALL, function(t) return .16*sin(t*36) end); local x,y = P(-16.4); C:ball(x, y, 2.3, 2.3, BONES, { bias = .06 }); rod(23, 35, 2.4, S.IRON)
    local px, py = P(30); for _, s in ipairs({ -1, 1 }) do C:blade(px, py, a + s*pi/2, 1, 13, function(f) local k = f/13; local w = 3 + k^1.5*6.6; return -w, w*(1 - max(0, k-.9)) end, function(f, k) return (k-.5)*1.1*s, (f > 10.8 and .32 or (f > 9.6 and -.22 or -.05)) + (S.fbm(f/3, k*6, 7+s, 3)-.5)*.44 end, s > 0 and S.STEEL or TOMB) end
    x,y = P(30.4); C:ball(x, y, 3.2, 3.2, BONES, { bias = .1 }); for _, q in ipairs({ -1.2, 1.2 }) do local u,v = P(31, q); C:dot(u, v, S.DARK, { flat = true, glow = .1 }) end; for i = -1, 1 do local x0,y0 = P(33.6, 7 + i*2); local x1,y1 = P(37.6 - abs(i), 7.4 + i*2.8); C:limb(x0,y0,x1,y1,1,.4,S.GOLD,{ bias = .1 }) end
  elseif KIND == "greatsword" then
    rod(-13, 4, 1.4, S.COAT, function(t) return .16 * sin(t*36) end)
    local x,y = P(-14); C:ball(x, y, 2.1, 2.1, S.IRON, { bias = .1 })
    C:blade(gx, gy, a, 5, 50, function(f) local k = (f-5)/45; local w = k < .86 and 3.7-.5*k or 3.3*(1-((k-.86)/.14)^1.5); if S.hash(floor(f/3), 4, 8) > .86 then w = w-.7 end; return -w, w end,
      function(f, k) local e = abs(k-.5); return k < .5 and -.6 or .6, (e < .13 and -.2 or (e > .4 and .2 or -.04)) + (S.hash(floor(f/2), 2, 5) > .8 and -.1 or 0) end, S.STEEL)
    local x0,y0 = P(4.6,-8); local x1,y1 = P(4.6,8); C:limb(x0,y0,x1,y1,1.4,1.4,S.IRON, { bias = .12 })
    rod(6, 10, 2.2, S.IRON)
  else
    rod(-6, 3, 1.35, S.COAT, function(t) return .14 * sin(t*24) end)
    local x,y = P(-7); C:ball(x, y, 1.5, 1.5, S.IRON, { bias = .15 })
    C:blade(gx, gy, a, 4, 34, function(f) local k = (f-4)/30; local w = k < .82 and 1.9-.4*k or 1.6*(1-(k-.82)/.18); return -w, w end,
      function(f, k) return k < .5 and -.6 or .6, (abs(k-.5) < .14 and -.14 or .08) + (k < .16 and .16 or 0) end, S.STEEL)
    local x0,y0 = P(3.6,-5); local x1,y1 = P(3.6,5); C:limb(x0,y0,x1,y1,1,1,S.IRON, { bias = .15 })
  end
end

-- Shields. wide: how much of the face you see.
local LID = S.ramp("#120b09", "#24160f", "#392417", "#523621", "#6d4a2d", "#8a623d", "#a67d52")
function G.shield(C, kind, x, y, deg, wide, bias)
  bias = bias or 0
  local a = rad(deg + 90)
  local function P(f, s) return x + cos(a)*f - sin(a)*s, y + sin(a)*f + cos(a)*s end
  local function line(f0, s0, f1, s1, r, ramp, b) local x0,y0 = P(f0, s0); local x1,y1 = P(f1, s1); C:limb(x0,y0,x1,y1,r,r,ramp,{ bias = (b or .1) + bias }) end
  if kind == "coffin" then -- an old coffin lid with iron bands
    local function half(f) return (f < -5 and 4.4 + (f+13)*.42 or 7.8 - (f+5)*.2)*wide end
    C:blade(x, y, a, -13, 15, function(f) local w = half(f); return -w, w end,
      function(f, k, s) local e = (k-.5)*2; local rim = abs(e) > .8 or f < -11.6 or f > 13.6
        local board = floor((e+1)*1.5) -- three planks
        return e*.5, (rim and -.24 or .06) + ((abs(e+.33) < .07 or abs(e-.33) < .07) and -.24 or 0) + board*.03 + (S.hash(floor(f/4), board, 3)-.5)*.08 + bias end, LID)
    for _, f in ipairs({ -8, 8.5 }) do local w = half(f); line(f, -w, f, w, 1.2, S.IRON) end
    if wide > .6 then line(-4.5, 0, 5, 0, .9, S.STEEL); line(-1.8, -3*wide, -1.8, 3*wide, .9, S.STEEL) end -- the mark of the grave
  elseif kind == "buckler" then -- small and round
    C:blade(x, y, a, -8.6, 8.6, function(f) local w = 8.6*math.sqrt(max(0, 1-(f/8.7)^2))*wide; return -w, w end,
      function(f, k, s) local r = math.sqrt((f/8.6)^2 + ((k-.5)*2*math.sqrt(max(0, 1-(f/8.7)^2)))^2); return (k-.5)*1.3, (r > .8 and .16 or -.04) + ((floor((s/wide+20)/3) % 2 == 0) and .04 or -.04) + bias end, S.WOOD)
    for i = 0, 11 do local q0, q1 = i/12*2*pi, (i+1)/12*2*pi; line(cos(q0)*8.2, sin(q0)*8.2*wide, cos(q1)*8.2, sin(q1)*8.2*wide, 1.1, S.IRON, .14) end
    local cx, cy = P(0, 0); C:ball(cx, cy, 2.9*max(.6, wide), 2.9, S.STEEL, { bias = .08 + bias })
  elseif kind == "kite" then -- the red cross of the drowned guard
    local function half(f) return (f < -7 and 6.4 + (f+13)*.3 or 8.2*(1 - max(0, (f+7)/24.5)^2.1))*wide end
    local RED = S.ramp("#1f0b0f", "#3f1218", "#661c20", "#8f2a28", "#b5402f", "#d8653f")
    C:blade(x, y, a, -13, 17, function(f) local w = half(f); return -w, w end,
      function(f, k, s) local e = (k-.5)*2; return e*.7, (abs(e) > .8 and .1 or -.02) + bias end, RED)
    local px, py; for i = 0, 12 do local f = -13 + i*2.5; local w = half(min(16.8, f)); if px then line(px, -py, f, -w, 1, S.STEEL, .06); line(px, py, f, w, 1, S.STEEL, .06) end; px, py = f, w end
    line(-13, -half(-13), -13, half(-13), 1, S.STEEL, .1); line(-11, 0, 13, 0, 1.1*max(.7, wide), S.LINEN, .1); line(-4.5, -half(-4.5)*.8, -4.5, half(-4.5)*.8, 1.2, S.LINEN, .1)
  elseif kind == "round" then -- hide and a star, from the back of a dead soldier
    C:blade(x, y, a, -11, 11, function(f) local w = 11*math.sqrt(max(0, 1-(f/11.1)^2))*wide; return -w, w end,
      function(f, k, s) local u, v = s/(11*max(.2, wide)), f/11; local r = math.sqrt(u*u + v*v); local star = abs(u)*abs(v) < .01 + .02*max(0, .3-r) and r < .58
        return u*.8, (r > .8 and .2 or -.06) + (star and .4 or 0) + (abs(r-.78) < .04 and -.3 or 0) + (S.fbm(u*4+3, v*4, 9, 3)-.5)*.32 + bias end, HIDE)
    local cx, cy = P(0, 0); C:ball(cx, cy, 2*max(.6, wide), 2, S.IRON, { bias = .12 + bias })
  elseif kind == "pot" then -- the lid of a cauldron
    C:blade(x, y, a, -12.4, 12.4, function(f) local w = 12.4*math.sqrt(max(0, 1-(f/12.5)^2))*wide; return -w, w end,
      function(f, k, s) local u, v = s/(12.4*max(.2, wide)), f/12.4; local r = math.sqrt(u*u + v*v)
        return u*1.1, (r > .86 and .18 or 0) + (abs(r-.82) < .03 and -.3 or 0) + (abs(r-.45) < .03 and -.14 or 0) + (S.fbm(u*4+3, v*4, 19, 3)-.5)*.36 + bias end, SOOT)
    local cx, cy = P(0, 0); C:ball(cx, cy, 3.4*max(.5, wide), 2, S.IRON, { bias = .2 + bias }); for i = 0, 3 do local q = i/4*2*pi + .8; line(cos(q)*10.4, sin(q)*10.4*wide, cos(q)*10.8, sin(q)*10.8*wide, .8, S.IRON, .24) end
  elseif kind == "pavise" then -- a door for archers, with the mark of the lost company
    local function half(f) return (f < -13 and 6 + (f+17)*.7 or 9)*wide end
    C:blade(x, y, a, -17, 19, function(f) local w = half(f); return -w, w end,
      function(f, k, s) local e = (k-.5)*2; return e*.7, (abs(e) > .84 and -.2 or 0) + (abs(e) < .2 and .16 or 0) + ((floor((e+1)*2.5) % 2 == 0) and .04 or -.05) + (S.fbm(e*3, f/6, 5, 3)-.5)*.4 + bias end, BANNER)
    for _, f in ipairs({ -13, 15 }) do local w = half(f); line(f, -w, f, w, 1.1, S.IRON) end
    if wide > .5 then line(-7, -4*wide, 5, 4*wide, 1.1, S.LINEN, -.02); line(-7, 4*wide, 5, -4*wide, 1.1, S.LINEN, -.02) end
    for _, q in ipairs({ {8, 3}, {-3, -5}, {11, -4} }) do line(q[1], q[2]*wide, q[1]+1, q[2]*wide + .6, .8, S.DARK) end -- holes of bolts
  elseif kind == "glass" then -- a round mirror
    C:blade(x, y, a, -11, 11, function(f) local w = 11*math.sqrt(max(0, 1-(f/11.1)^2))*wide; return -w, w end,
      function(f, k, s) local u, v = s/(11*max(.2, wide)), f/11; local r = math.sqrt(u*u + v*v); return u*.2, (sin((u*1.4 + v)*5) > .62 and .4 or -.04) + (abs(u*.7 - v*.3 + .15) < .03 and -.34 or 0) + bias end, SILVER)
    for i = 0, 15 do local q0, q1 = i/16*2*pi, (i+1)/16*2*pi; line(cos(q0)*11, sin(q0)*11*wide, cos(q1)*11, sin(q1)*11*wide, 1.4, S.GOLD, -.02) end
  elseif kind == "hedge" then -- woven thorns, still growing
    C:blade(x, y, a, -13, 14, function(f) local w = 10*math.sqrt(max(0, 1-(f/14.6)^2))*wide; return -w, w end, function(f, k, s) return (k-.5)*1.2, -.2 + (S.fbm(f*.4, s*.4, 5, 2)-.5)*.5 + bias end, THORN)
    for i = 0, 6 do local q = -9 + i*3; local e = math.sqrt(max(0, 1-(q/12)^2))*12; line(-e, q*wide, e, (q*.6 + (i%2)*3-1.5)*wide, 1.1, THORN, .1) end
    for i = 0, 5 do local f = -11 + i*4.4; local e = 9*math.sqrt(max(0, 1-(f/14)^2)); line(f, -e*wide, f + (i%2)*3, e*wide, 1, THORN, .2) end
    for i = 0, 15 do local q0, q1 = i/16*2*pi, (i+1)/16*2*pi; line(cos(q0)*13.4, sin(q0)*9.6*wide, cos(q1)*13.4, sin(q1)*9.6*wide, 1.3, THORN, .16); if i%2 == 0 then line(cos(q0)*13.4, sin(q0)*9.6*wide, cos(q0)*16.6, sin(q0)*12.6*wide, .6, S.BONE, 0) end end
    if wide > .4 then for _, q in ipairs({ {-5, -3, 2.6}, {4, 4, 3}, {7.4, -4, 2.2} }) do local px, py = P(q[1], q[2]*wide); G.rose(C, px, py, q[3], bias) end end
  elseif kind == "door" then -- of a furnace. It was open once
    local function half(f) return (f < -9 and 6 + (f+15)*.6 or 9.6)*wide end
    C:blade(x, y, a, -15, 15, function(f) local w = half(f); return -w, w end,
      function(f, k, s) local e = (k-.5)*2; return e*.8, ((abs(e) > .8 or abs(f) > 13) and .16 or -.04) + (abs(abs(e)-.76) < .05 and -.3 or 0) + (S.fbm(e*3+4, f/5, 8, 3)-.5)*.36 + bias end, SOOT)
    for k = -2, 2 do line(-4 + k*2.4, -5*wide, -4 + k*2.4, 5*wide, .8, EMBER, -.08 + (k%2)*.16) end; for _, s in ipairs({ -1, 1 }) do line(-10, s*6.2*wide, 2.4, s*6.2*wide, 1, S.IRON, .14) end
    line(7, -4.4*wide, 7, 4.4*wide, 1.4, S.IRON, .2); for _, f in ipairs({ -10, 0, 10 }) do line(f, -half(f)*.94, f+.4, -half(f)*.9, 1.2, RUST, .12) end
  elseif kind == "headstone" then -- a grave stone with two straps. The name is scratched out
    C:blade(x, y, a, -14, 14, function(f) local w = f < -5 and math.sqrt(max(0, 1 - ((f+5)/9.4)^2))*9.6 or 9.6 + (f > 10 and 1 or 0); w = w*wide; return -w, w end, function(f, k, s) local e = (k-.5)*2; return e*.7, ((abs(e) > .86 or f < -12 or f > 12) and .16 or -.02) + (S.fbm(e*3+4, f/5, 8, 3)-.5)*.6 + bias end, TOMB)
    line(-9.6, 0, -2.6, 0, 1, S.DARK, 0); line(-7.4, -2.8*wide, -7.4, 2.8*wide, 1, S.DARK, 0); for k = 0, 2 do line(1 + k*3, -5.4*wide, 1 + k*3, (4.8 - k*1.4)*wide, .7, S.DARK, 0) end; line(-1, 5.6*wide, 7, -5*wide, .8, TOMB, .36); line(0, 2.4*wide, 7.6, -6.4*wide, .6, TOMB, .3)
    for k = -1, 1 do local px, py = P(13, k*6*wide); C:ball(px, py, 3*max(.4, wide), 1.7, CLAY, { bias = bias }) end
  elseif kind == "rose" then -- red glass in lead. It has stopped worse things than you
    C:blade(x, y, a, -13, 13, function(f) local w = math.sqrt(max(0, 169 - f*f))*wide; return -w, w end, function(f, k, s) local e = (k-.5)*2*math.sqrt(max(0, 169 - f*f)); local d = math.sqrt(f*f + e*e); return e/13*.8, (d > 10.8 and .1 or -.3) + (S.fbm(e/4+4, f/4, 9, 3)-.5)*.3 + bias end, S.IRON)
    for j = 0, 7 do local t = j/8*2*pi; local px, py = P(cos(t)*7.4, sin(t)*7.4*wide); C:ball(px, py, 2.9*max(.5, wide), 2.9, j%3 == 1 and RELIC or REDGLASS, { bias = (j%2)*.16 + bias }) end
    for j = 0, 7 do local t = (j+.5)/8*2*pi; line(cos(t)*3, sin(t)*3*wide, cos(t)*11, sin(t)*11*wide, .8, S.IRON, .16) end
    local px, py = P(0, 0); C:ball(px, py, 3.4*max(.5, wide), 3.4, REDGLASS, { bias = .24 + bias }); if wide > .4 then C:dot(px-1, py-1, REDGLASS, { flat = true, glow = 1 }) end
    for j = 0, 3 do local t = j/4*2*pi; local qx, qy = P(cos(t)*12, sin(t)*12*wide); C:ball(qx, qy, 1.7*max(.5, wide), 1.7, RELIC, { bias = .14 + bias }) end
  elseif kind == "book" then -- it is locked, and that is good
    C:blade(x, y, a, -14, 14, function(f) return -9.6*wide, 9.6*wide end, function(f, k, s) local e = (k-.5)*2
      if e > .8 then return .4, ((floor(f*1.5) % 2 == 0) and .3 or .06) + bias end
      return e*.4, ((abs(f) > 12.4 or e < -.84) and .12 or -.02) + (abs(abs(f)-11.6) < .5 and -.26 or 0) + (S.fbm(e*3+4, f/5, 12, 3)-.5)*.42 + bias end, HIDE)
    for _, q in ipairs({ {-12.4, -1}, {-12.4, 1}, {12.4, -1}, {12.4, 1} }) do local px, py = P(q[1], q[2]*8*wide); C:ball(px, py, 2.4*max(.5, wide), 2.4, S.IRON, { bias = .14 + bias }) end
    for _, f in ipairs({ -6.4, 6.4 }) do line(f, -9.4*wide, f, 9.8*wide, 1.3, S.IRON, .14) end; line(-6, 0, 6, 0, .9, S.IRON, .02)
    local px, py = P(0, 0); C:ball(px, py, 4*max(.5, wide), 4, S.GOLD, { bias = .02 + bias }); if wide > .4 then C:dot(px, py, S.DARK, { flat = true, glow = .2 }); C:dot(px, py+1, S.DARK, { flat = true, glow = .2 }) end
  else -- a wall you can carry
    local function half(f) return (f > 14 and 8.4 - (f-14)*1.1 or 8.4)*wide end
    C:blade(x, y, a, -16, 18, function(f) local w = half(f); return -w, w end,
      function(f, k, s) local e = (k-.5)*2; return e*.85, (abs(e) > .82 and .16 or -.02) + (S.hash(floor(f/5), floor(s/3), 3)-.5)*.1 + bias end, BLACK)
    for _, f in ipairs({ -15.4, 0, 15 }) do local w = half(f); line(f, -w, f, w, 1.2, S.GOLD, -.04) end
    if wide > .6 then for _, s in ipairs({ -3, 0, 3 }) do line(-9, s*wide, -5 + (s == 0 and 1 or 0), s*wide, 1, S.GOLD, .04) end; line(-4.6, -4*wide, -4.6, 4*wide, 1, S.GOLD, .04); line(4, -2.6*wide, 10, -2.6*wide, .9, S.GOLD); line(4, 2.6*wide, 10, 2.6*wide, .9, S.GOLD) end
  end
end
function G.helm(C, kind, x, y, tilt, empty) -- empty: nobody inside
  local face = empty and S.DARK or S.SKIN
  local r = rad(tilt or 0)
  local function P(a, b) return x + a*cos(r) - b*sin(r), y + a*sin(r) + b*cos(r) end
  local function L(a, b, c, d, r0, r1, ramp, o) local x0,y0 = P(a, b); local x1,y1 = P(c, d); C:limb(x0, y0, x1, y1, r0, r1, ramp, o) end
  local function B(a, b, rx, ry, ramp, o) local x0,y0 = P(a, b); o = o or {}; o.rot = r; C:ball(x0, y0, rx, ry, ramp, o) end
  local function D(a, b, ramp, g) local x0,y0 = P(a, b); C:dot(x0, y0, ramp, { flat = true, glow = g or .3 }) end
  if kind == "hood" then -- a cloth hood, with the face in its shadow
    L(-1, 3, -.6, 7.4, 3.2, 3.6, S.HOOD, { bias = -.06 }); B(-.6, -.4, 4.5, 5, S.HOOD, { bias = .1 }); L(-3, -3, -5.4, -1, 2, .8, S.HOOD, { bias = .06 })
    B(1.8, .6, 2.6, 3.3, face, { bias = -.2 }); if not empty then L(.6, 2.8, 3.4, 3, 1.4, 1.2, CLOTH, { bias = -.02 }); D(3, -.2, S.DARK); D(1.6, -.2, S.DARK) end
  elseif kind == "cap" then -- leather cap with an iron rim
    if not empty then L(-.8, 4, -.4, 7, 1.9, 2.1, S.COAT, { bias = -.1 }) end; B(.6, empty and .2 or 1, 3.6, empty and 2.6 or 4, face, { bias = -.04 }); if not empty then L(.4, 4, 3, 3.6, 1.7, 1.3, S.WOOD, { bias = -.12 }) end
    B(-.4, -2, 4.4, 3.8, LEATHER, { bias = .06, tex = function(u) return abs(u-.1) < .1 and .16 or 0 end }); L(-4.4, -.8, 4, -.6, .9, .9, S.IRON, { bias = .16 }); L(-3, 0, -2.6, 3.6, 1.4, 1, LEATHER, { bias = -.06 }); if not empty then D(3, .8, S.DARK); D(1.4, .8, S.DARK) end
  elseif kind == "iron" then -- tall, narrow, with a dark eye slit
    L(-.8, 4, -.4, 7, 1.9, 2.1, MAIL, { bias = -.1 }); B(-.3, -.6, 4, 4.7, PLATE, { bias = .06 }); L(1.4, .6, 2, 3.6, 2.4, 1.5, PLATE, { bias = .12 }); L(-3.6, -2.6, 1.6, -5.2, .7, .9, PLATE, { bias = .2 })
    for k = 0, 3 do D(1 + k*.95, -.6 + k*.12, S.DARK) end; D(2.4, 1.7, MAIL); D(2.6, 3.1, MAIL)
  elseif kind == "knight" then -- a great helm with a gilded cross and a red crest
    L(-.8, 4, -.4, 7, 2.1, 2.3, MAIL, { bias = -.1 }); L(-2, -7, -6.4, -3.4, 1.6, 1.5, S.BLOOD, { bias = .1 }); L(-6.4, -3.4, -8, 2, 1.5, .6, S.BLOOD, { bias = .02 })
    L(-.2, -3.4, .4, 3.4, 4.3, 3.9, S.STEEL, { bias = -.04 }); L(-3.8, -4.6, 3.6, -4.8, 1, 1, S.STEEL, { bias = .14 }); L(2.2, -4, 2.8, 4.6, .8, .7, S.GOLD, { bias = .06 }); L(-.6, -.4, 4.6, -.2, .7, .7, S.GOLD, { bias = .02 })
    for k = 0, 4 do if k ~= 2 then D(.4 + k*.95, .5, S.DARK) end end; D(1.2, 2.8, S.DARK); D(4, 2.8, S.DARK)
  elseif kind == "cowl" then -- a wet pointed hood
    L(-1, 3, -.6, 7.4, 3.4, 4, ROBE, { bias = -.04 }); B(-.8, -.6, 4.8, 5.4, ROBE, { bias = .1, tex = function(u, v) return sin(u*7 + v*3)*.08 end }); L(-2.4, -4, -5.8, -7.6, 2.6, .6, ROBE, { bias = .08 })
    B(1.9, .8, 2.7, 3.7, S.DARK); if not empty then B(2.2, 1.2, 1.7, 2.2, face, { bias = -.34 }) end; L(.4, -3.6, 4, -1.4, .7, .7, S.GOLD, { bias = -.16 }); L(4, -1.4, 3.6, 4, .7, .6, S.GOLD, { bias = -.2 }); L(-3.6, 1, -4.4, 6, .7, .3, WEED, { bias = .1 })
  elseif kind == "bell" then -- a church bell with a slit
    L(-.8, 4, -.4, 7, 2.1, 2.3, MAIL, { bias = -.1 }); B(-.1, -7, 1.3, 1.3, S.IRON, { bias = .1 }); L(-.2, -4.4, .2, 1.4, 3.7, 4.8, BRONZE, { bias = .02, tex = function(t, s) return (S.fbm(t*3, s*3, 5, 2)-.5)*.3 end }); L(-4.6, 4, 5, 3.8, 1.3, 1.3, BRONZE, { bias = .16 }); L(-4, -1.6, 4.2, -1.8, .5, .5, BRONZE, { bias = -.24 })
    for k = 0, 4 do D(.4 + k*.95, .4, S.DARK) end; D(2.6, 1.6, S.DARK); D(2.6, 2.4, S.DARK)
  elseif kind == "sack" then -- a sack with two holes
    B(.2, -.6, 4.7, 5.6, S.LINEN, { bias = -.1, tex = function(u, v) return sin(u*6 + v*5)*.1 + (S.fbm(u*3+2, v*3, 7, 2)-.5)*.3 end }); L(-3.4, 4.2, 3.8, 4, 1.3, 1.3, S.WOOD, { bias = .1 }); L(-2.8, 5.6, 3, 5.6, 2, 2, S.LINEN, { bias = -.2 }); L(-1, -5.6, -2.6, -8, 1.8, .8, S.LINEN, { bias = -.06 })
    B(3.2, -.8, 1, 1.2, S.DARK); B(.8, -.7, 1.1, 1.3, S.DARK); for k = 0, 2 do D(1 + k*1.2, 2.4, S.COAT, .2) end; D(3, .9, S.BLOOD, .3); D(3, 1.7, S.BLOOD, .3)
  elseif kind == "cinder" then -- an oven door with a glow behind it
    L(-.8, 4, -.4, 7, 2.2, 2.5, MAIL, { bias = -.1 }); B(-.4, -.8, 4.7, 5.2, SOOT, { bias = .06 }); L(.4, -.2, 1.6, 4, 4, 2.8, SOOT, { bias = .08 }); L(-3.4, -4.4, 3.8, -3.6, .8, .8, S.IRON, { bias = .14 }); L(-1, -5.6, -4.8, -8.4, 1.5, .5, SOOT, { bias = .2 })
    for k = 0, 4 do D(.4 + k*.95, -.4, EMBER, .55) end; for _, q in ipairs({ {2, 2}, {3.4, 2}, {2.6, 3.4} }) do D(q[1], q[2], EMBER, .35) end
  elseif kind == "hat" then -- a wide black hat, bent by many rains
    L(-1, 3, -.6, 7.2, 2.6, 3.4, ASH, { bias = -.14 }); B(.6, 1, 3.5, 4, face, { bias = -.16 }); if not empty then L(-2.6, 1, -3.6, 7, 1.8, 1, S.WOOD, { bias = -.1 }); D(3, 1, S.DARK); D(1.5, 1, S.DARK); L(.6, 4, 3, 4.2, 1.5, 1.1, CLOTH, { bias = -.06 }) end
    L(-9, -.6, 8.4, -2.4, 1.1, .9, BLACK, { bias = .14 }); L(-5, -1.8, 5, -2.8, 1.9, 1.6, BLACK, { bias = .02 }); L(-.4, -4, -2.6, -9, 3.6, 2, BLACK, { bias = .1 }); L(-2.6, -9, -7, -11.4, 1.8, .5, BLACK, { bias = .12 }); L(-3.8, -4, 3.6, -4.6, .9, .9, S.CAPE, { bias = .1 })
  elseif kind == "veil" then -- black lace from a silver ring
    B(0, 0, 4.3, 5, face, { bias = -.26 }); B(-.6, -1.6, 4.9, 4.6, BLACK, { bias = .08 }); L(-2.6, 0, -4.4, 9.4, 2.8, 2.4, BLACK, { bias = .02 }); L(1.8, 1.4, 2.4, 7, 2.6, 1.6, BLACK, { bias = -.1, tex = function(t, s) return ((floor(t*7) + floor(s*3)) % 2 == 0) and .12 or -.08 end })
    L(-4.4, -3, 4.2, -3.6, .8, .8, SILVER, { bias = .1 }); D(4, -4.6, SILVER, .9); D(2.9, .4, GHOST, .5); D(1.5, .4, GHOST, .4)
  elseif kind == "sallet" then -- a soldier's helm with a long tail, dented
    L(-.8, 4, -.4, 7, 2.1, 2.3, MAIL, { bias = -.1 }); if not empty then B(1.2, 2, 2.8, 3, face, { bias = -.16 }) end; B(-.4, -1.6, 4.9, 4.5, PLATE, { bias = .1 }); L(-3, 1.2, -7.6, 3.4, 1.9, .7, PLATE, { bias = .06 }); L(-3.4, .8, 4.6, .4, 1.4, 1.1, PLATE, { bias = .02 }); L(-3.6, -4.6, 2.4, -5.6, .6, .6, PLATE, { bias = .24 })
    for k = 0, 4 do D(.4 + k*.95, -.8, S.DARK) end; L(-1.6, -6, -3.8, -9.6, 1, .5, BANNER, { bias = .16 }); L(-3.8, -9.6, -7.4, -7.4, .9, .4, BANNER, { bias = .1 })
  elseif kind == "miter" then -- the field chaplain's hood and iron cross
    L(-1, 3, -.6, 7.4, 3.2, 3.8, BANNER, { bias = -.06 }); B(-.6, -.6, 4.7, 5.2, BANNER, { bias = .1 }); L(-1, -4.4, -.4, -9.4, 3, .9, BANNER, { bias = .1 }); B(1.9, .8, 2.6, 3.5, face, { bias = -.24 }); if not empty then D(3.1, .2, S.DARK); D(1.7, .2, S.DARK) end
    L(1.4, -3, .6, -8.4, .7, .5, S.LINEN, { bias = .04 }); L(-.6, -5.4, 3, -5.2, .6, .6, S.LINEN, { bias = .04 }); L(-3.8, 2.6, 3.6, 4.6, .7, .7, S.IRON, { bias = .1 })
  elseif kind == "beak" then -- the herbs are in the beak
    L(-1, 3, -.6, 7.4, 3, 3.8, BLACK, { bias = -.04 }); B(-.6, -.6, 4.6, 5.2, LEATHER, { bias = -.08 }); L(2.2, 1, 6.6, 2.6, 2.9, 2, LEATHER, { bias = .12 }); L(6.6, 2.6, 11.4, 6, 2, .5, LEATHER, { bias = .06 }); L(3.6, 3.4, 9.6, 5.6, .5, .4, S.DARK)
    B(1.9, -1, 1.9, 1.9, S.IRON, { bias = .16 }); D(1.6, -1, EMBER, .3); D(2.4, -1.4, EMBER, .55); D(2.4, -.6, EMBER, .3); L(-4.6, .4, .4, -.4, .6, .6, S.BOOT, { bias = .1 }); L(-7, -3.6, 5.6, -5, .9, .8, BLACK, { bias = .16 }); L(-3, -5, 2.4, -6, 3, 2.4, BLACK, { bias = .08 })
  elseif kind == "wreath" then -- it drinks a little
    if not empty then L(-.8, 4, -.4, 7, 1.9, 2.1, S.COAT, { bias = -.1 }) end; B(.6, .8, 3.6, 4.2, face, { bias = -.06 }); if not empty then L(-3, -1, -3.8, 7, 2.2, 1.2, S.WOOD, { bias = -.12 }); L(-2, -2.6, 2, -3, 2, 1.4, S.WOOD, { bias = -.06 }); D(3.2, .6, S.DARK); D(1.6, .6, S.DARK) end
    for k = 0, 9 do local q0, q1 = k/10*2*pi, (k+1)/10*2*pi; L(cos(q0)*5, -2.6 + sin(q0)*1.5 + (k%2), cos(q1)*5, -2.6 + sin(q1)*1.5 + ((k+1)%2), 1.1, 1, THORN, { bias = .08 }) end
    for k = -2, 2 do L(k*2.1, -4, k*2.7 + .4, -7.6 + abs(k)*.8, .8, .25, THORN, { bias = .16 }) end; local rx, ry = P(3.4, -2.8); G.rose(C, rx, ry, 2.2, .08); rx, ry = P(-1.4, -2); G.rose(C, rx, ry, 1.9, .02); D(2.6, 1.8, S.BLOOD, .5)
  elseif kind == "weld" then -- a plate in front of the face, and one black window
    if not empty then L(-.8, 4, -.4, 7, 1.9, 2.1, S.COAT, { bias = -.1 }) end; B(-1, -1, 4.6, 4.8, HIDE, { bias = -.06 }); L(1.6, -3.6, 2.6, 4.6, 3.4, 2.6, COLD, { bias = .06 }); L(-3.8, -3.6, 3.4, -4.8, .9, .9, COLD, { bias = .24 }); L(-3.4, -.4, -.6, -.4, 1.2, 1.2, S.IRON, { bias = .16 })
    for k = 0, 3 do D(1.6 + k*.95, -.8, S.DARK); D(1.6 + k*.95, .1, k == 2 and EMBER or S.DARK, k == 2 and .5 or .2) end; for _, q in ipairs({ {1, 3.6}, {2.6, 4.4}, {4, 3.4} }) do D(q[1], q[2], S.DARK) end
  elseif kind == "soothood" then -- a grey hood that smokes, with a rim of iron
    L(-1, 3, -.6, 7.4, 3.3, 3.9, SMOKE, { bias = -.06 }); B(-.7, -.6, 4.8, 5.4, SMOKE, { bias = .06, tex = function(u, v) return sin(u*6 + v*4)*.08 end }); L(-2, -4.4, -5, -8.4, 2.6, .9, SMOKE, { bias = .1 }); L(-5, -8.4, -8.6, -8.8, 1, .3, SMOKE, { bias = .2 })
    B(1.9, .8, 2.7, 3.7, S.DARK); if not empty then B(2.2, 1.2, 1.7, 2.2, face, { bias = -.34 }) end; L(.2, -3.8, 4, -1.6, .8, .8, RUST, { bias = .1 }); L(4, -1.6, 3.4, 4.2, .8, .6, RUST, { bias = .02 }); D(2.9, .3, EMBER, .75); D(1.5, .3, EMBER, .6); D(4, -2.6, EMBER, .5)
  elseif kind == "digger" then -- the hood of the King. The hair in it is not yours
    L(-1.6, 3.4, -2, 8.4, 4.6, 5.4, REDPALL, { bias = -.1, tex = function(u, v) return sin(u*8)*.1 end }); B(-.7, -.8, 5.4, 5.9, REDPALL, { bias = .02, tex = function(u, v) return sin(u*6 + v*4)*.08 end }); L(-2.4, -5, -6, -7.8, 2.6, .8, REDPALL, { bias = .06 }); L(1.4, -5.6, 4.6, -2.6, 1.5, 1.2, REDPALL, { bias = .14 }); L(4.6, -2.6, 3.9, 4.6, 1.2, .9, REDPALL, { bias = .04 })
    B(2, .8, 2.8, 4, S.DARK); for k = 0, 3 do L(1 + k*.95, 1.6 + (k%2), .8 + k*1.05, 7.6 + ((k*k+1)%3)*1.3, .55, .35, SHEET, { bias = .14 - (k%2)*.16 }) end; if not empty then D(2, -.2, S.FIRE, .6); D(4, -.2, S.FIRE, .6) end
  elseif kind == "diadem" then -- a thin crown over a grey veil, with a green stone that is awake
    L(-1.4, 1, -2.6, 8.8, 4.6, 4.2, SHEET, { bias = -.16, tex = function(u, v) return sin(u*7)*.1 end }); B(-.6, -.8, 4.8, 5.2, SHEET, { bias = -.06 }); if not empty then B(2.2, 1.2, 2.2, 3.2, face, { bias = -.2 }) else B(2.2, 1.2, 2.2, 3.2, S.DARK) end
    L(-5, -2.6, 4.8, -3.4, 1.2, 1.2, BONES, { bias = 0 }); for k = -2, 2 do L(k*2.2 - .1, -3.2, k*2.5 - .1, -8.4 + abs(k)*1.3, 1, .3, BONES, { bias = .08 }) end; B(3.2, -3.4, 1.4, 1.5, GHOST, { bias = .3 }); D(3.2, -3.8, GHOST, 1)
  elseif kind == "cone" then -- a pointed hood without a face. Two holes
    L(-1, 3.4, -.8, 7.6, 3.4, 4.2, S.LINEN, { bias = -.14 }); L(.2, .4, -1.2, -5, 5, 3.4, S.LINEN, { bias = -.02 }); L(-1.2, -5, -4.2, -13, 3.3, .7, S.LINEN, { bias = -.04 }); L(2, 3, 1.4, 7.4, 2.8, 1.4, S.LINEN, { bias = -.1 })
    for _, q in ipairs({ 1.2, 3.8 }) do D(q, -.2, S.DARK); D(q, .7, S.DARK); D(q, 1.6, WINE, .4); D(q, 2.6, WINE, .3) end; L(-5, -2.6, 4.6, -3, .7, .7, S.WOOD, { bias = .06 })
  elseif kind == "halo" then -- a veil, and a ring of candles that drips on it
    L(-1.4, 1, -2.4, 8.4, 4.6, 4, S.LINEN, { bias = -.06, tex = function(u, v) return sin(u*7)*.08 end }); B(-.6, -.8, 4.8, 5.2, S.LINEN, { bias = .02 }); if not empty then B(2.2, 1.2, 2.2, 3.2, face, { bias = -.2 }) else B(2.2, 1.2, 2.2, 3.2, S.DARK) end
    L(-5, -4, 4.6, -4.6, 1.1, 1.1, RELIC, { bias = .06 }); for k = -2, 2 do local h = 3 + ((k*k+k) % 3); L(k*2.2 - .2, -4.6, k*2.3 - .2, -4.6-h, .9, .8, CANDLE, { bias = .08 }); D(k*2.3 - .2, -6-h, S.FIRE, .95); D(k*2.3 - .2, -7-h, S.FIRE, .5) end
  elseif kind == "fold" then -- a helm of old iron, and a cloth that nobody has taken off since
    L(-.8, 4, -.4, 7, 2.1, 2.3, MAIL, { bias = -.1 }); B(-.3, -1.2, 4.9, 5.2, PLATE, { bias = .04 }); L(1.2, 1.6, 2, 4, 2.4, 1.6, PLATE, { bias = .02 }); L(-3, -5, 2.6, -5.4, .7, .7, S.IRON, { bias = .24 }); for k = 0, 2 do D(1.6 + k, 3.4, S.DARK) end
    L(-4.6, -.8, 4.4, -.4, 1.3, 1.3, VELLUM, { bias = .04 }); L(-4.6, -.6, -6.6, 4.4, 1, .4, VELLUM, { bias = -.06 }); L(-4.6, -.6, -5.2, 5.6, .9, .3, VELLUM, { bias = -.16 }); D(3.2, .4, INK, .4); D(3.2, 1.2, INK, .3); D(1.4, .4, INK, .4); D(1.4, 1.2, INK, .3)
  elseif kind == "reader" then -- a deep hood with a strip of writing round its edge
    L(-1, 3, -.6, 7.4, 3.3, 3.9, INK, { bias = .04 }); B(-.7, -.6, 4.9, 5.5, INK, { bias = .16, tex = function(u, v) return sin(u*6 + v*4)*.08 end }); L(-2.2, -4.4, -5.4, -7.4, 2.5, .8, INK, { bias = .2 })
    B(1.9, .8, 2.7, 3.7, S.DARK); if not empty then B(2.2, 1.2, 1.7, 2.2, face, { bias = -.34 }) end; L(.2, -3.8, 4, -1.6, .9, .9, PAGE, { bias = -.02 }); L(4, -1.6, 3.4, 4.2, .9, .7, PAGE, { bias = -.08 }); D(1.6, -3, INK, .3); D(3, -2, INK, .3); D(3.8, .8, INK, .3); D(3.6, 2.8, INK, .3)
  elseif kind == "mask" then -- a white face that never moves
    L(-1, 3, -.6, 7.4, 2.6, 3.4, BLACK, { bias = -.06 }); B(-1, -.6, 4.6, 5.2, BLACK, { bias = .06 }); B(1.4, .2, 3.3, 4.6, SILK, { bias = .2 }); D(3.4, -.4, S.DARK); D(3.4, .4, S.DARK, .4); D(1.5, -.4, S.DARK); D(1.5, .4, S.DARK, .4); D(2.6, 2.8, S.BLOOD, .4); D(3.4, 2.6, S.BLOOD, .4); D(1.5, 1.6, S.DARK, .9); L(-.8, -3.8, 3.4, -4.4, .7, .7, S.GOLD, { bias = .02 })
  else -- a skull under a black crown
    L(-1, 4, -.6, 7, 2.6, 3, PURPLE, { bias = -.1 }); B(-.6, -.4, 4.8, 5.2, PURPLE, { bias = -.04 }); B(1.2, .1, 3.6, 4, S.BONE, { bias = .02 }); L(1.6, 3.4, 3, 3.8, 1.6, 1.3, S.BONE, { bias = -.06 })
    for _, q in ipairs({ {1,-.2}, {1,.7}, {3.4,-.1}, {3.4,.8} }) do D(q[1], q[2], S.DARK) end; D(2.6, 2.2, S.DARK); D(1.6, 4, S.DARK); D(3.2, 4, S.DARK)
    L(-4.4, -3.6, 4.2, -4, 1.2, 1.2, BLACK, { bias = .1 }); for _, k in ipairs({ -4, -1.4, 1.2, 3.8 }) do L(k, -4.4, k*1.12, -9 + abs(k)*.3, 1, .4, BLACK, { bias = .16 }); D(k*1.1, -5.4, S.GOLD, .8) end
  end
end
-- The same helms from behind, for the ladder.
function G.nape(C, kind, x, y)
  local function L(a, b, c, d, r0, r1, ramp, o) C:limb(x+a, y+b, x+c, y+d, r0, r1, ramp, o) end
  local function B(a, b, rx, ry, ramp, o) C:ball(x+a, y+b, rx, ry, ramp, o) end
  local function D(a, b, ramp, g) C:dot(x+a, y+b, ramp, { flat = true, glow = g or .3 }) end
  local function neck(ramp, b) L(0, 3.6, 0, 7, 2.5, 3.4, ramp, { bias = b or -.1 }) end
  local function hooded(ramp, b, tip) L(0, 2.6, 0, 7.6, 3.8, 5.2, ramp, { bias = b - .1 }); B(0, -.5, 4.8, 5.4, ramp, { bias = b, tex = function(u, v) return sin(u*6 + v*4)*.07 - (abs(u) < .09 and .16 or 0) end }); if tip then L(0, -3.6, 1.4, -3.6 - tip, 2.8, .6, ramp, { bias = b + .02 }) end; L(-4, 4.4, 4, 4.4, .5, .5, ramp, { bias = b - .24 }) end
  local function hair() B(0, .8, 3.8, 4.4, S.WOOD, { bias = -.1, tex = function(u) return sin(u*11)*.12 end }); L(0, 2, 0, 7, 3.2, 2, S.WOOD, { bias = -.14, tex = function(t, s) return sin(s*7)*.12 end }) end
  if kind == "hood" then hooded(S.HOOD, .06, 2.4)
  elseif kind == "cap" then neck(S.COAT); B(0, 1.4, 3.6, 3.6, S.WOOD, { bias = -.14, tex = function(u) return sin(u*11)*.12 end }); B(0, -1.8, 4.5, 4, LEATHER, { bias = .06, tex = function(u) return abs(u) < .1 and .16 or 0 end }); L(-4.3, -.2, 4.3, -.2, .9, .9, S.IRON, { bias = .14 }); for _, d in ipairs({ -1, 1 }) do L(d*3.8, .4, d*3.4, 4, 1.2, .8, LEATHER, { bias = -.06 }) end
  elseif kind == "iron" then neck(MAIL); B(0, -.6, 4.3, 4.9, PLATE, { bias = .06 }); L(-3.4, 2.8, 3.4, 2.8, 1.2, 1.2, PLATE, { bias = .1 }); L(0, -5.2, 0, 2.6, .7, .7, PLATE, { bias = .24 })
  elseif kind == "knight" then neck(MAIL); L(0, -3.4, 0, 3.4, 4.4, 4.2, S.STEEL, { bias = -.04 }); L(-3.8, -4.7, 3.8, -4.7, 1, 1, S.STEEL, { bias = .14 }); L(-3.8, 3.8, 3.8, 3.8, .8, .8, S.GOLD); L(0, -7.4, 0, -3.4, 1.8, 1.8, S.BLOOD, { bias = .1 }); L(0, -3.4, .6, 6, 1.7, .6, S.BLOOD, { bias = .02 })
  elseif kind == "cowl" then hooded(ROBE, .06, 5); L(-2.6, 0, -3.2, 6, .7, .3, WEED, { bias = .1 }); L(2, -3, 2.6, 3, .6, .3, WEED, { bias = .06 })
  elseif kind == "bell" then neck(MAIL); B(0, -7, 1.3, 1.3, S.IRON, { bias = .1 }); L(0, -4.4, 0, 1.4, 3.7, 4.8, BRONZE, { bias = .02, tex = function(t, s) return (S.fbm(t*3+4, s*3, 5, 2)-.5)*.3 end }); L(-4.8, 3.9, 4.8, 3.9, 1.3, 1.3, BRONZE, { bias = .16 }); L(-4, -1.7, 4, -1.7, .5, .5, BRONZE, { bias = -.24 })
  elseif kind == "sack" then B(0, -.6, 4.8, 5.6, S.LINEN, { bias = -.1, tex = function(u, v) return sin(u*6 + v*5)*.1 + (S.fbm(u*3+5, v*3, 7, 2)-.5)*.3 end }); L(-3, 5.6, 3, 5.6, 2.2, 2.2, S.LINEN, { bias = -.2 }); L(-3.8, 4.1, 3.8, 4.1, 1.2, 1.2, S.WOOD, { bias = .1 }); L(.6, 4.4, 1.6, 8.4, .8, .5, S.WOOD, { bias = .06 }); L(0, -5.4, 1, -8, 1.8, .8, S.LINEN, { bias = -.06 })
  elseif kind == "cinder" then neck(MAIL); B(0, -.6, 4.9, 5.4, SOOT, { bias = .06 }); L(-3.6, 3, 3.6, 3, 1.6, 1.6, SOOT, { bias = .1 }); L(-3.8, -4, 3.8, -4, .8, .8, S.IRON, { bias = .14 }); L(0, -5.6, 0, -8.4, 1.6, .5, SOOT, { bias = .2 }); for k = -1, 1 do L(k*2, -1, k*2, 1.4, .5, .5, EMBER, { bias = -.04 }) end
  elseif kind == "hat" then L(0, 3, 0, 7.4, 3, 4.6, ASH, { bias = -.14 }); hair(); L(-9.4, -1.4, 9.4, -1.8, 1.2, 1.1, BLACK, { bias = .14 }); L(-5, -2.6, 5, -2.8, 1.9, 1.8, BLACK, { bias = .02 }); L(0, -4, 1.4, -9, 3.8, 2.1, BLACK, { bias = .1 }); L(1.4, -9, 5, -11, 1.8, .5, BLACK, { bias = .12 }); L(-3.8, -4.4, 3.8, -4.5, .9, .9, S.CAPE, { bias = .1 })
  elseif kind == "veil" then L(0, 0, .4, 10, 4.8, 5.4, BLACK, { bias = 0, tex = function(t, s) return ((floor(t*8) + floor(s*3+9)) % 2 == 0) and .1 or -.08 end }); B(0, -1.2, 4.9, 4.8, BLACK, { bias = .08 }); L(-4.4, -3.2, 4.4, -3.2, .8, .8, SILVER, { bias = .1 })
  elseif kind == "sallet" then neck(MAIL); B(0, -1.4, 5, 4.7, PLATE, { bias = .1 }); L(0, 1, 0, 4.4, 4.7, 3.4, PLATE, { bias = .02 }); L(-4.6, 1, 4.6, 1, .7, .7, PLATE, { bias = .22 }); L(0, -5.6, 0, 1, .6, .6, PLATE, { bias = .24 }); L(0, -6, 1, -9.6, 1, .6, BANNER, { bias = .16 }); L(1, -9.6, 3, -6, .9, .4, BANNER, { bias = .1 })
  elseif kind == "miter" then hooded(BANNER, .08); L(0, -4.4, 0, -9.6, 3.4, 1, BANNER, { bias = .1 }); for _, d in ipairs({ -1, 1 }) do L(d*1.6, 2, d*2, 10, 1.1, 1.1, S.LINEN, { bias = -.08 }) end
  elseif kind == "beak" then L(0, 3, 0, 7.4, 3.2, 4.8, BLACK, { bias = -.04 }); B(0, -.6, 4.7, 5.3, LEATHER, { bias = -.06 }); L(-4.4, .4, 4.4, .4, .7, .7, S.BOOT, { bias = .12 }); L(0, .4, 0, 4.6, .7, .7, S.BOOT, { bias = .12 }); L(-6.6, -4.2, 6.6, -4.2, 1, 1, BLACK, { bias = .16 }); L(-2.6, -5.6, 2.6, -5.8, 2.8, 2.8, BLACK, { bias = .08 })
  elseif kind == "wreath" then neck(S.COAT); hair(); B(0, -2, 3.9, 3.4, S.WOOD, { bias = -.06, tex = function(u) return sin(u*11)*.12 end }); for k = 0, 7 do L(-4.6 + k*1.15, -2.4 + (k%2)*1.3, -3.45 + k*1.15, -2.4 + ((k+1)%2)*1.3, 1.1, 1.1, THORN, { bias = .08 }) end; for k = -2, 2 do L(k*2.1, -3.4, k*2.6, -7 + abs(k)*.8, .8, .25, THORN, { bias = .16 }) end; G.rose(C, x-2.6, y-1.6, 2, .04)
  elseif kind == "weld" then neck(S.COAT); for _, d in ipairs({ -1, 1 }) do L(d*4.4, -3.4, d*3.9, 4, 1.4, 1.2, COLD, { bias = .08 }) end; B(0, -.8, 4.5, 5, HIDE, { bias = -.04 }); L(-4.4, -.4, 4.4, -.4, 1.1, 1.1, S.IRON, { bias = .14 }); L(0, -5.4, 0, -.4, .8, .8, S.BOOT, { bias = .1 }); B(0, -.4, 1.5, 1.5, S.IRON, { bias = .26 })
  elseif kind == "soothood" then hooded(SMOKE, .06, 6); L(-4.6, 5.6, 4.6, 5.6, .7, .7, RUST, { bias = .1 })
  elseif kind == "digger" then L(0, 3, 0, 9.4, 5, 6, REDPALL, { bias = -.12, tex = function(t, q) return sin(q*7)*.1 end }); B(0, -1, 5.6, 5.8, REDPALL, { bias = .02 }); L(0, -5.4, -1.4, -9, 2.6, .8, REDPALL, { bias = .06 }); L(-.4, -6, 0, 6, .6, .6, REDPALL, { bias = .16 }); for _, d in ipairs({ -1, 1 }) do L(d*5, 3, d*5.4, 9, .6, .4, SHEET, { bias = .06 }) end
  elseif kind == "diadem" then L(0, 0, .3, 10, 4.9, 5.8, SHEET, { bias = -.14, tex = function(t, q) return sin(q*7)*.1 end }); B(0, -1.2, 4.9, 4.8, SHEET, { bias = -.06 }); L(-4.8, -3, 4.8, -3, 1.2, 1.2, BONES, { bias = 0 }); for k = -2, 2 do L(k*2.2, -3.4, k*2.5, -8 + abs(k)*1.2, 1, .3, BONES, { bias = .08 }) end
  elseif kind == "cone" then L(0, 3, 0, 8.6, 4, 5.4, S.LINEN, { bias = -.12 }); L(0, 0, 0, -5, 5.2, 3.6, S.LINEN, { bias = -.02 }); L(0, -5, -.6, -13, 3.5, .7, S.LINEN, { bias = -.04 }); L(-4.8, -2.6, 4.8, -2.6, .7, .7, S.WOOD, { bias = .06 })
  elseif kind == "halo" then L(0, 0, .3, 10, 4.9, 5.8, S.LINEN, { bias = -.04, tex = function(t, s) return sin(s*7)*.08 end }); B(0, -1.2, 4.9, 4.8, S.LINEN, { bias = .02 }); L(-4.8, -4.2, 4.8, -4.2, 1.1, 1.1, RELIC, { bias = .06 }); for k = -2, 2 do local h = 3 + ((k*k+k) % 3); L(k*2.2, -4.8, k*2.3, -4.8-h, .9, .8, CANDLE, { bias = .08 }); D(k*2.3, -6-h, S.FIRE, .95) end
  elseif kind == "fold" then neck(MAIL); B(0, -1, 5, 5.2, PLATE, { bias = .04 }); L(0, -5.8, 0, -2, .7, .7, S.IRON, { bias = .24 }); L(-4.6, -.4, 4.6, -.4, 1.4, 1.4, VELLUM, { bias = .04 }); L(-.4, 0, -2.4, 8, 1.2, .6, VELLUM, { bias = -.02 }); L(.4, 0, 2, 9.4, 1.2, .6, VELLUM, { bias = -.1 }); B(0, -.2, 1.7, 1.6, VELLUM, { bias = .16 })
  elseif kind == "reader" then hooded(INK, .16, 5); L(-4.8, 6, 4.8, 6, 1, 1, PAGE, { bias = -.04 }); for k = -2, 2 do D(k*1.9, 6, INK, .3) end
  elseif kind == "mask" then L(0, 3, 0, 7.4, 3, 4.4, BLACK, { bias = -.06 }); B(0, -.6, 4.7, 5.4, BLACK, { bias = .06 }); L(-4.4, -.4, 4.4, -.4, .7, .7, S.GOLD, { bias = .02 }); L(0, 0, -1.6, 5.4, .8, .4, SILK, { bias = -.04 }); L(0, 0, 1.8, 6.4, .8, .4, SILK, { bias = -.1 }); B(0, -.3, 1.2, 1.1, SILK, { bias = .1 })
  else hooded(PURPLE, -.02); L(-4.5, -3.8, 4.5, -3.8, 1.2, 1.2, BLACK, { bias = .1 }); for _, k in ipairs({ -4, -1.4, 1.4, 4 }) do L(k, -4.4, k*1.12, -9 + abs(k)*.3, 1, .4, BLACK, { bias = .16 }); D(k*1.1, -5.4, S.GOLD, .8) end end
end
-- The jewels, about 20 px high around (0, 0). bless: a clear crystal. soul: a cold flame. chaos: burning splinters.
local BLESS = S.ramp("#16222e", "#2c4a5c", "#4f7f94", "#86b8c6", "#c4e4e6", "#f2fdf8")
local SOUL = S.ramp("#120b2c", "#251a5e", "#4234a0", "#6a5ad6", "#a092f4", "#dcd4ff")
local CHAOS = S.ramp("#240907", "#57190b", "#97380f", "#d46d1b", "#f6ae3e", "#ffeaa6")
local GROW = S.ramp("#0c1a10", "#1c3a1e", "#34692c", "#5d9c3e", "#9ad46a", "#e6ffb8")
local ROSE = S.ramp("#26101a", "#561c34", "#94324f", "#cc5674", "#f08aa0", "#ffe0e0")
function G.jewel(C, kind)
  local up, sqrt = -math.pi/2, math.sqrt
  local function shard(x, y, a, len, w, ramp, b)
    C:blade(x, y, a, 0, len, function(f) local k = f/len; local h = w*(k < .3 and .6 + k*1.33 or (1-k)/.7); return -h, h end, function(f, k)
      if k < .38 then return -.7, (b or 0) + .16 elseif k < .46 then return 0, (b or 0) + .34 end
      return .72, (b or 0) - .14 end, ramp)
  end
  if kind == "charm" then -- a coin from somebody's eye, on a string. A shovel is on it
    C:limb(-3, -8.6, 0, -5, .7, .7, G.HIDE); C:limb(3, -8.6, 0, -5, .7, .7, G.HIDE); C:ball(0, 1.4, 7, 7, S.GOLD, { bias = -.04 }); C:ball(0, 1.4, 5.4, 5.4, S.GOLD, { bias = -.24, flat = true })
    C:limb(0, -2.6, 0, 2, .8, .8, S.GOLD, { bias = .3 }); C:limb(-1.6, -3, 1.6, -3, .7, .7, S.GOLD, { bias = .3 }); C:blade(0, 0, math.pi/2, 1.4, 6, function(f) local w = 2*(1 - max(0, f-4)/2.4); return -w, w end, function(f, k) return 0, .3 end, S.GOLD); C:dot(-4, -2, S.GOLD, { flat = true, glow = 1 })
  elseif kind == "nail" then -- square, bent, and still with a little of the wood
    C:blade(0, 0, up + .5, -8, 6, function(f) local w = .3 + 2*((f+8)/14); return -w, w end, function(f, k) return k < .5 and -.75 or .75, (k > .4 and k < .55 and .3 or 0) end, S.STEEL); local x, y = math.cos(up+.5)*6.6, math.sin(up+.5)*6.6
    C:limb(x - 4*math.cos(.5), y - 4*math.sin(.5), x + 4*math.cos(.5), y + 4*math.sin(.5), 1.7, 1.7, S.IRON, { bias = .2 }); C:ball(-2, 3, 3.6, 1.5, S.WOOD, { rot = .5 }); C:ball(-1.4, 2.6, 1, .6, S.BLOOD, { bias = .1 })
  elseif kind == "creation" then -- a seed of glass that opens
    shard(-3.4, 6, up - .95, 9, 2.6, GROW, -.16); shard(3.4, 6, up + .95, 9, 2.6, GROW, -.2)
    shard(-2.2, 7, up - .42, 13, 3.2, GROW, -.04); shard(2.2, 7, up + .42, 13, 3.2, GROW, -.08)
    C:ball(0, 2.4, 3.8, 4.8, GROW, { bias = .24 }); C:ball(0, 8, 4.6, 1.8, G.BLACK or S.IRON, { bias = -.1 })
    C:dot(-1, 0, GROW, { flat = true, glow = 1 }); C:dot(-1, 1, GROW, { flat = true, glow = 1 }); C:dot(0, 3, GROW, { flat = true, glow = .95 })
  elseif kind == "harmony" then -- two halves that never touch
    for _, s in ipairs({ -1, 1 }) do C:blade(s*3.6, s*1.2, up, -7.4, 7.4, function(f) local w = 3.9*(1 - math.abs(f)/7.4)^.7; return s < 0 and -w or -w*.35, s < 0 and w*.35 or w end, function(f, k) return s*(k - .3)*1.2, (s < 0 and .2 or -.06) + (math.abs(f) < .6 and .2 or 0) end, s < 0 and ROSE or BLESS) end
    C:ball(0, 0, 1.7, 1.7, ROSE, { bias = .5 }); C:dot(0, 0, ROSE, { flat = true, glow = 1 }); C:dot(-4, -2, ROSE, { flat = true, glow = 1 }); C:dot(4, 2, BLESS, { flat = true, glow = .95 })
  elseif kind == "bless" then
    C:blade(0, 0, up, -9, 9, function(f) local w = 6.4*(1 - math.abs(f - 1.4)/(f > 1.4 and 7.6 or 10.4)); return -w, w end, function(f, k)
      local top = f > 1.4
      if math.abs(f - 1.4) < .5 then return 0, .3 end
      if k < .3 then return -.8, top and .1 or -.16 elseif k < .68 then return -.05, top and .36 or .1 end
      return .8, top and -.02 or -.3 end, BLESS)
    C:dot(-2, -5, BLESS, { flat = true, glow = 1 }); C:dot(-2, -4, BLESS, { flat = true, glow = 1 }); C:dot(1, 3, BLESS, { flat = true, glow = .9 })
  elseif kind == "soul" then
    shard(-4, 7, up - .5, 10, 2.4, SOUL, -.14); shard(4.4, 7, up + .55, 9, 2.4, SOUL, -.2)
    C:blade(0, 1, up, -7.6, 10, function(f) local w = f < 0 and 5.6*sqrt(max(0, 1 - (f/7.6)^2)) or 5.6*(1 - f/10)^.8; local bend = f > 0 and math.sin(f*.42)*1.5 or 0; return -w + bend, w + bend end, function(f, k)
      local e = (k - .5)*2; return e*.85, f < 1 and math.abs(e) < .5 and .36 or 0 end, SOUL, { bias = .06 })
    C:dot(0, 3, SOUL, { flat = true, glow = 1 }); C:dot(0, 2, SOUL, { flat = true, glow = 1 }); C:dot(-1, 4, SOUL, { flat = true, glow = .85 }); C:dot(-3, -1, SOUL, { flat = true, glow = .95 })
  else
    shard(-2.6, 7, up - .72, 9, 2.5, CHAOS, -.12); shard(3, 7, up + .74, 8.6, 2.5, CHAOS, -.12)
    shard(-2.4, 8, up - .3, 11.6, 2.8, CHAOS, -.02); shard(1, 8.4, up + .1, 16.6, 3.8, CHAOS, .06)
    C:ball(0, 7, 6.4, 2.6, G.BLACK or S.IRON, { bias = -.1 }); C:dot(-3, -2, CHAOS, { flat = true, glow = 1 }); C:dot(1, 1, CHAOS, { flat = true, glow = 1 }); C:dot(0, 5, CHAOS, { flat = true, glow = .9 })
  end
end
return G
end
