-- The servants of the Bone Kitchens: --script-param who=scullion|butcher|tallow|stoker --script-param kind=small|elite
-- They share the poses, but not the body: a bent ghoul under a pot, a tall man with a sack on his head, a man of candle fat, a black stoker.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local WHO, ELITE = app.params.who or "butcher", app.params.kind == "elite"
local sin, cos, pi, max, min, floor, rad, abs, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs, math.sqrt
local SIZE = { scullion = .64, butcher = 1, tallow = 1.04, stoker = .94 }
local K = SIZE[WHO] * (ELITE and 1.48 or 1)
local PALE = S.ramp("#15100e", "#2b201b", "#4a382d", "#6f5745", "#977a60", "#bd9f7e", "#dfc6a0")
local GHOUL = S.ramp("#12110d", "#26241b", "#413d2d", "#625b42", "#877d5b", "#aca079", "#cfc49b")
local SOOT = S.ramp("#070607", "#100e0f", "#1b1818", "#292424", "#3a3331", "#514641", "#6f6058")
local TALLOW = S.ramp("#2c1c0e", "#523819", "#7e5c2b", "#aa8443", "#cfac65", "#e8cf92", "#f8eabf")
local SACK = S.ramp("#1d1710", "#372c1f", "#584731", "#7d6747", "#a18963", "#c4ad85", "#e0cfa9")
local HIDE = S.ramp("#120b09", "#251612", "#3d241c", "#5a3629", "#784b38", "#99654b", "#bb8564")
local GORE = S.ramp("#14060a", "#24090c", "#390e11", "#531717", "#6f241e", "#8d3a2c")
local EMBER = S.ramp("#7a1f0c", "#c2491f", "#e8782a", "#f7a83c", "#fff0b0")
local RAG = S.ramp("#0c0a0a", "#191413", "#29211e", "#3c312b", "#54463c", "#706050")
--                hip     shoulder  head       feet         hand+weapon    other hand
local function P(hx,hy, sx,sy, dx,dy,dt, ax,ay, bx,by, gx,gy,wa, kx,ky, o) local p = { hx=hx,hy=hy,sx=sx,sy=sy,dx=dx,dy=dy,dt=dt,ax=ax,ay=ay,bx=bx,by=by,gx=gx,gy=gy,wa=wa,kx=kx,ky=ky, jaw=0, sway=0, gb=1, kb=1, bare=0, hook=1, open=0 }; for a, v in pairs(o or {}) do p[a] = v end; return p end
local STAND = P(-2,-32, 2,-54,  6,-61,8,    7,0, -8,0,   14,-30,60,    -5,-28)
local WIND  = P(-5,-31, -2,-53, 3,-61,-4,   7,0, -13,0,  -17,-60,-150, 13,-40, { gb=-1, jaw=1, sway=2 })
local HIT   = P(5,-28,  13,-47, 19,-53,16,  18,0, -14,0, 39,-39,12,    -5,-37, { jaw=3, sway=6, kb=-1 })
local BACK1 = P(0,-30,  8,-50,  14,-57,12,  12,0, -11,0, -4,-32,165,   -10,-40, { jaw=1, sway=1 })
local BACK2 = P(6,-28,  13,-48, 19,-55,12,  18,0, -14,0, 39,-52,-34,   -9,-30, { jaw=3, sway=6 })
local UP    = P(-4,-33, -1,-57, 2,-66,-16,  6,0, -12,0,  4,-83,-128,   10,-80, { gb=-1, kb=-1, jaw=2, sway=1 })
local DOWN  = P(8,-23,  19,-38, 26,-41,32,  20,0, -15,0, 37,-14,38,    30,-20, { jaw=3, sway=8 })
local SP1   = P(-4,-32, -2,-54, 3,-62,-6,   7,0, -12,0,  9,-34,70,     -22,-68, { kb=-1, jaw=1, sway=1 })
local SP2   = P(5,-29,  11,-50, 17,-57,14,  17,0, -13,0, -2,-33,110,   39,-46, { jaw=3, sway=5, hook=0, open=1 })
local HU    = P(-7,-31, -9,-53, -7,-61,-28, 6,0, -13,0,  8,-37,40,     -20,-40, { jaw=3, sway=-4 })
local D1    = P(-4,-18, 5,-37,  12,-42,38,  8,0, -14,0,  17,-10,20,    1,-12, { jaw=3, sway=2 })
local FLAT  = P(-13,-5, 10,-6,  20,-5,72,   0,-1, -31,-1, 29,-2,4,     18,-2, { jaw=2, sway=0 })
local lean = { scullion = { 6, 9, 5 }, butcher = { 0, 0, 0 }, tallow = { -1, 1, 0 }, stoker = { 5, 5, 3 } }

local function figure(D, p)
  local C = S.scaled(D, K)
  local L = lean[WHO]
  local up = p.sy < -30 and 1 or .2 -- how much of the bend is left when it lies down
  local hx, hy, sx, sy = p.hx, p.hy + L[2]*.35*up, p.sx + L[1]*up, p.sy + L[2]*up
  local dx, dy = p.dx + (L[1]+L[3])*up, p.dy + (L[2]+L[3]*.6)*up
  local SKIN = WHO == "scullion" and GHOUL or (WHO == "stoker" and SOOT or (WHO == "tallow" and TALLOW or PALE))
  local fat = WHO == "scullion" and 1.35 or (WHO == "tallow" and 1.35 or 1)
  local function skin(x0, y0, x1, y1, r0, r1, b) C:limb(x0, y0, x1, y1, r0*fat, r1*fat, SKIN, { bias = b, tex = function(t, s) return (S.fbm(t*5+x0*.2, s*2+y0*.1, 7, 2)-.5)*(WHO == "tallow" and .22 or .34) + (WHO == "butcher" and abs(s-.35) < .16 and .1 or 0) end }) end
  local function drip(x, y, l, r, b) if WHO == "tallow" then local e = min(-.6, y + l); C:limb(x, y, x - p.sway*.12, e, r, r*.5, TALLOW, { bias = b }); C:ball(x - p.sway*.12, e, r*.8, r, TALLOW, { bias = b + .14 }) end end
  local function leg(x, y, fx, fy, b, dead)
    local kx, ky = S.joint(x, y, fx, fy-2.6, 16.6, 16, y > -9 and 1 or -1)
    skin(x, y, kx, ky, 2.7, 1.9, b); skin(kx, ky, fx, fy-2.6, 1.9, 1.3, b)
    if WHO == "butcher" or WHO == "stoker" then C:limb(kx+(fx-kx)*.4, ky+(fy-2.6-ky)*.4, fx, fy-2.4, 2.5, 2.1, S.BOOT, { bias = b+.06 }); C:limb(fx-1.8, fy-1.6, fx+6, fy-1.3, 2, 1.4, S.BOOT, { bias = b + .06 })
    elseif WHO == "tallow" then C:ball(fx+1, fy-1.6, 6.4, 2.4, TALLOW, { bias = b }); drip(kx, ky, 7, 1.1, b)
    else C:limb(fx-1.6, fy-1.3, fx+7, fy-1, 1.7, 1, SKIN, { bias = b + .05 }) end
  end
  local function hand(x, y, a, b) C:ball(x, y, 2.3*fat, 2*fat, SKIN, { bias = b }); for i = -1, 1 do local r = rad(a + i*24); C:limb(x, y, x+cos(r)*4.6, y+sin(r)*4.6, .95*fat, .6, WHO == "tallow" and S.BONE or SKIN, { bias = b+.08 }) end end
  local function arm(x, y, qx, qy, b, bend)
    local ex, ey = S.joint(x, y, qx, qy, 14.8, 15.4, bend)
    skin(x, y, ex, ey, 2.5, 1.8, b); skin(ex, ey, qx, qy, 1.9, 1.3, b + .02)
    if WHO == "butcher" then C:limb(x, y, x+(ex-x)*.5, y+(ey-y)*.5, 3.1, 2.7, RAG, { bias = b + .04 }) end
    if WHO == "stoker" then C:limb(ex+(qx-ex)*.35, ey+(qy-ey)*.35, qx, qy, 2.4, 2.8, HIDE, { bias = b - .02 }) end
    if WHO == "tallow" then for i = 0, 2 do local q = .25 + i*.3; drip(ex+(qx-ex)*q, ey+(qy-ey)*q, 5 + S.hash(i, floor(x), 3)*8, 1.1, b) end; drip(ex, ey, 9, 1.4, b) end
    return ex, ey
  end
  -- weapons
  local function knife(x, y, a, b) local r = rad(a); C:limb(x-cos(r)*3, y-sin(r)*3, x+cos(r)*2, y+sin(r)*2, 1.4, 1.3, S.WOOD, { bias = b }); C:blade(x, y, r, 2, 19, function(f) return -1.6, 1.9 - max(0, f-12)*.45 end, function(f, k) return k*1.2-.5, k > .7 and .24 or .04 end, S.STEEL, { bias = b }) end
  local function cleaver(x, y, a, b) local r = rad(a)
    C:limb(x-cos(r)*4, y-sin(r)*4, x+cos(r)*5, y+sin(r)*5, 1.4, 1.4, S.WOOD, { bias = b })
    C:blade(x, y, r, 5, 23, function(f) return -3 - (f > 20 and 0 or 0), 7.6 - max(0, 8-f)*.8 end, function(f, k, s) local e = S.fbm(f*.4, s*.6, 4, 2); return k*.9-.4, (k > .84 and .3 or -.04) + (e > .6 and -.2 or 0) end, S.IRON, { bias = b + .08 })
    C:blade(x, y, r, 7, 22, function(f) return 4.4 + sin(f*1.7)*1.2, 7.2 end, function() return .3, 0 end, GORE, { bias = b }); local q = { x + cos(r)*20 + sin(r)*1, y + sin(r)*20 - cos(r)*1 }; C:ball(q[1], q[2], 1, 1, S.DARK, { flat = true })
  end
  local function shovel(x, y, a, b) local r = rad(a); local c, s = cos(r), sin(r)
    C:limb(x-c*24, y-s*24, x+c*16, y+s*16, 1.25, 1.25, S.WOOD, { bias = b, tex = function(t) return .1*sin(t*40) end }); C:limb(x-c*24+s*3, y-s*24-c*3, x-c*24-s*3, y-s*24+c*3, 1.2, 1.2, S.WOOD, { bias = b })
    C:blade(x, y, r, 15, 33, function(f) local h = min(6.2, 2 + (f-15)*1.4); return -h, h end, function(f, k) return (k-.5)*-1.3, (k < .1 or k > .9 or f > 31.4) and .26 or -.1 end, S.IRON, { bias = b + .04 })
    if p.coal then for i = 0, 5 do C:ball(x + c*(19+i*2) + s*(S.hash(i,1,2)*5-1), y + s*(19+i*2) - c*(S.hash(i,1,2)*5-1), 2, 1.8, i%2 == 0 and SOOT or EMBER, i%2 == 1 and { flat = true, glow = .5 + S.hash(i,5,5)*.4 } or { bias = b }) end end
  end
  local function hook(x, y, a, b) local r = rad(a); C:limb(x, y, x+cos(r)*6, y+sin(r)*6, 1, 1, S.IRON, { bias = b+.1 }); local px, py = x+cos(r)*6, y+sin(r)*6
    for i = 1, 7 do local q = r - pi/2 + i/7*1.35*pi; local nx, ny = x+cos(r)*6 + cos(r)*0 + (cos(q))*4.4 - cos(r-pi/2)*4.4, y+sin(r)*6 + sin(q)*4.4 - sin(r-pi/2)*4.4; C:limb(px, py, nx, ny, 1.1, i == 7 and .3 or 1, S.STEEL, { bias = b+.08 }); px, py = nx, ny end end
  local function weapon(b)
    if WHO == "scullion" then knife(p.gx+L[1]*.5, p.gy+L[2]*.5, p.wa, b) elseif WHO == "butcher" then cleaver(p.gx, p.gy, p.wa, b) elseif WHO == "stoker" then shovel(p.gx, p.gy, p.wa, b) end
  end
  local gx, gy = p.gx, p.gy; if WHO == "scullion" then gx, gy = gx+L[1]*.5, gy+L[2]*.5 end
  local kx, ky = p.kx, p.ky
  if WHO == "stoker" and p.wa < 900 then local r = rad(p.wa); kx, ky = gx - cos(r)*15, gy - sin(r)*15 end -- both hands on the shaft
  -- far side
  arm(sx-2.2, sy+1, kx, ky, -.2, p.kb); hand(kx, ky, WHO == "stoker" and p.wa or 70, -.14)
  if WHO == "butcher" and p.hook > .5 then
    for i = 0, 6 do C:ball(kx + sin(i*.9)*1.2, min(-1.6, ky + 3 + i*2.6), i%2 == 0 and 1.6 or 1, i%2 == 0 and 1.1 or 1.7, S.IRON, { bias = .02 }) end; if ky < -24 then hook(kx, ky + 21, 90, 0) end
  elseif WHO == "scullion" and p.hook > .5 and p.sp then knife(kx, ky, -100, -.05) end
  leg(hx-1.8, hy, p.bx, p.by, -.2); leg(hx+1.6, hy, p.ax, p.ay, -.02)
  local sw = p.sway
  if WHO == "stoker" then -- the basket with embers on his back
    local bx, by = sx*.6+hx*.4 - 9, sy*.6+hy*.4 - 1
    C:loft({ {bx-1, by-10, 6.4}, {bx, by, 6}, {bx+1, by+10, 4.6} }, S.WOOD, { bias = -.06, tex = function(u, v) return ((floor(u*5) + floor(v*9)) % 2 == 0) and .1 or -.12 end })
    for i = 0, 8 do local q = S.hash(i, 2, 9); C:ball(bx - 6 + i*1.4, by - 10.6 - q*2.4, 1.9, 1.6, q > .45 and EMBER or SOOT, q > .45 and { flat = true, glow = .35 + q*.5 } or {}) end
    C:limb(bx+4, by-9, sx+3, sy-1, 1, 1, HIDE, { bias = .06 })
  end
  -- body
  if WHO == "tallow" then
    C:loft({ {sx-.6, sy-3, 5}, {sx*.7+hx*.3-.5, sy*.7+hy*.3, 8}, {sx*.3+hx*.7, sy*.3+hy*.7, 7}, {hx, hy+2, 7.6}, {hx-1-sw*.3, hy*.5, 7.4}, {hx-1-sw*.5, min(-3, hy*.24), 9} }, TALLOW, { fold = { 3.4, .34, sw*.2+1 }, tear = .3, seed = 4, curve = .95, tex = function(u, v) return (S.fbm(u*3+2, v*9, 5, 3)-.5)*.3 + (v > .08 and v < .34 and u > -.2 and sin(v*70) > .3 and -.16 or 0) end })
    for i = 0, 6 do local q = S.hash(i, 7, 3); drip(sx*.4+hx*.6 - 7 + i*2.3, hy + 2 + q*6, 6 + q*9, 1.3, -.02 + q*.1) end
    for i = 0, 2 do local y = sy + 5 + i*3.2; C:limb(sx+1, y, sx+6.4, y+1, .7, .5, S.BONE, { bias = .02 }) end -- ribs shine through the fat
  else
    C:loft({ {sx, sy-1.4, 4.6}, {sx*.72+hx*.28, sy*.72+hy*.28, WHO == "scullion" and 6.6 or 6.4}, {sx*.3+hx*.7, sy*.3+hy*.7, 4}, {hx, hy, 4.4} }, WHO == "stoker" and SOOT or SKIN, { curve = .92, tex = function(u, v) return (v > .1 and v < .62 and sin(v*46) > .25 and u > -.5) and -.22 or (S.fbm(u*4, v*8, 3, 2)-.5)*.2 end })
    if WHO == "scullion" then for i = 0, 4 do C:ball(sx*(1-i*.2)+hx*i*.2 - 5.6, sy*(1-i*.2)+hy*i*.2 - 1.4 + i*.4, 1.4, 1.4, SKIN, { bias = .12 }) end end -- the spine
  end
  if WHO == "butcher" then -- a long apron of hide, stiff with blood
    C:loft({ {sx+2.6, sy+5, 3.4}, {sx*.5+hx*.5+3.4, sy*.5+hy*.5, 5}, {hx+2.4, hy, 5.8}, {hx+2.6-sw*.4, hy*.56, 6.6}, {hx+2-sw*.9, hy*.18, 7} }, HIDE, { fold = { 2.4, .5, sw*.3+1 }, tear = .22, seed = 3, tex = function(u, v) local e = S.fbm(u*2.4+4, v*7, 8, 3); return e > .56 and -.26 or 0 end })
    for i = 0, 4 do local q = S.hash(i, 4, 6); local x0, y0 = hx - 1 + i*1.9, hy*(.98 - q*.2); C:limb(x0, y0, x0 - sw*.3 + (q-.5)*2, y0 + 5 + q*13, 1.2, .4, GORE, { bias = -.16 }) end
    C:limb(hx-4.6, hy-2, hx+7.6, hy-1.4, 1.2, 1.2, S.WOOD, { bias = .06 }); C:limb(sx-3, sy-2, sx+4, sy+6, 1, .9, HIDE, { bias = .1 })
    knife(hx-5, hy, 100 + sw, -.08)
  elseif WHO == "scullion" then
    C:loft({ {hx+1.6, hy-4, 5}, {hx+2-sw*.4, hy*.5, 6}, {hx+1-sw, hy*.12, 5.4} }, RAG, { fold = { 2.6, .7, sw*.3 }, tear = .6, seed = 7, bias = .06, tex = function(u, v) return S.fbm(u*3, v*5, 2, 2) > .6 and -.2 or 0 end })
  elseif WHO == "stoker" then
    C:loft({ {sx+3, sy+6, 3}, {hx+3, hy, 5.4}, {hx+2-sw*.8, hy*.3, 6.4} }, HIDE, { fold = { 2.4, .5, sw*.3 }, tear = .3, seed = 5, bias = -.08, tex = function(u, v) return S.fbm(u*3, v*7, 2, 2) > .58 and -.3 or 0 end })
    C:limb(hx-4.6, hy-2, hx+6, hy-1.6, 1.2, 1.2, HIDE, { bias = .1 })
  end
  -- head
  local r = rad(p.dt); local function H(x, y) return dx + x*cos(r) - y*sin(r), dy + x*sin(r) + y*cos(r) end
  local nx, ny = H(-2, 4); skin(sx+.4, sy-1, nx, ny, 2.2, 2, -.08)
  local x, y
  if WHO == "scullion" then
    x, y = H(2, 4.4 + p.jaw); C:ball(x, y, 4.4, 2.2, GHOUL, { rot = r, bias = -.08 }); x, y = H(3, 3 + p.jaw*.4); C:ball(x, y, 3.6, 1 + p.jaw*.6, S.DARK, { rot = r })
    x, y = H(0, -.4); C:ball(x, y, 6, 5.2, GHOUL, { rot = r, tex = function(u, v) return (S.fbm(u*3+5, v*3, 6, 2)-.5)*.3 end })
    x, y = H(5, .4); local x1, y1 = H(9.4, 2.4); C:limb(x, y, x1, y1, 1.7, .9, GHOUL, { bias = .1 }) -- a long nose
    for i = 0, 3 do x, y = H(1.6 + i*1.5, 2.6); C:limb(x, y, x + .2, y + 1.8, .7, .3, S.BONE, { bias = .1 }) end
    x, y = H(-4, 1); x1, y1 = H(-9, -1.4); C:limb(x, y, x1, y1, 1.8, .5, GHOUL, { bias = .02 }) -- an ear
    x, y = H(3, -1.4); C:ball(x, y, 1.6, 1.4, S.DARK); if not p.dead then D:dot(floor(x*K+.5), floor(y*K), EMBER, { flat = true, glow = .9 }); if K > .8 then D:dot(floor(x*K+1.5), floor(y*K), EMBER, { flat = true, glow = .7 }) end end
    local a, b = H(.6, -3.2); local a1, b1 = H(-.2, -7); local a2, b2 = H(-1.4, -12.4) -- the pot, upside down
    C:loft({ {a, b, 8.4}, {a1, b1, 7.8}, {a2, b2, 6} }, S.IRON, { curve = .95, bias = -.02, tex = function(u, v) return (v < .14 and .22 or 0) + (S.fbm(u*3, v*4, 9, 2) > .62 and -.2 or 0) end })
    a, b = H(-8, -5); a1, b1 = H(-15, -8); C:limb(a, b, a1, b1, 1.3, 1.1, S.IRON, { bias = .06 })
    if ELITE then a, b = H(6.4, -8); C:limb(a, b, a+5, b-8, .7, .6, S.STEEL); C:ball(a+5.6, b-9.4, 2, 2.6, S.STEEL, { bias = -.06 }) end -- a spoon stuck in it
  elseif WHO == "butcher" then
    x, y = H(1, 5); C:loft({ { select(1, H(-.4, 9)), select(2, H(-.4, 9)), 4.6 }, { x, y, 3.4 }, { select(1, H(.6, 0)), select(2, H(.6, 0)), 6 }, { select(1, H(-.8, -6)), select(2, H(-.8, -6)), 5 }, { select(1, H(-4, -10.6)), select(2, H(-4, -10.6)), 1.6 } }, SACK, { fold = { 2.6, .42, 1 }, curve = .9, tex = function(u, v) return ((floor(u*7) + floor(v*22)) % 2 == 0 and .05 or -.05) + (S.fbm(u*2+3, v*4, 5, 2) > .62 and -.24 or 0) end })
    local a, b = H(-3.4, 5); local a1, b1 = H(4.4, 5.4); C:limb(a, b, a1, b1, 1, 1, S.WOOD, { bias = .1 }); C:limb(a1, b1, a1+.6, b1+5, .7, .5, S.WOOD, { bias = .06 })
    x, y = H(3.6, -1); C:ball(x, y, 1.7, 1.9, S.DARK, { flat = true }); x, y = H(-.4, -1.2); C:ball(x, y, 1.3, 1.6, S.DARK, { flat = true })
    if not p.dead then x, y = H(3.8, -.8); D:dot(floor(x*K), floor(y*K), S.BONE, { flat = true, glow = .8 }) end
    x, y = H(3.4, 3.2); C:ball(x, y, 1.7, .8 + p.jaw*.3, S.DARK, {}); C:limb(x-1, y+1, x-1.6, y+4, .8, .3, GORE, { bias = -.24 }) -- where he breathes the cloth is red
    if ELITE then for i = -2, 2 do local q = i*.5; x, y = H(q*5 - 1, -7 + abs(i)*.8); a, b = H(q*10 - 2, -14 + abs(i)*2.4); C:limb(x, y, a, b, 1, .3, S.IRON, { bias = .1 }) end end -- a crown of meat hooks
  elseif WHO == "tallow" then
    x, y = H(.4, 1.6); C:ball(x, y, 5.6, 7, TALLOW, { rot = r, tex = function(u, v) return (S.fbm(u*3+1, v*4, 4, 2)-.5)*.3 end })
    x, y = H(0, -5); C:ball(x, y, 4.2, 3, TALLOW, { rot = r, bias = .08 })
    x, y = H(3.2, -.6); C:ball(x, y, 1.9, 2.3, S.DARK, { rot = r }); if not p.dead then D:dot(floor(x*K), floor(y*K+1), EMBER, { flat = true, glow = .8 }) end
    x, y = H(3, 5 + p.jaw*.5); C:ball(x, y, 1.9, 1.6 + p.jaw*.7, S.DARK, { rot = r }); drip(x-1.6, y+.6, 7, 1, .1); drip(x+1.6, y-1.4, 5 + p.jaw, .9, .16)
    for i = 0, 3 do local q = S.hash(i, 5, 2); x, y = H(-4 + i*2.4, 5); drip(x, y, 5 + q*5, 1.2, .06) end
    x, y = H(0, -7); local a, b = H(1.4, -13); C:limb(x, y, a, b, .8, .8, SOOT, { bias = .1 }); C:dot(a, b, EMBER, { flat = true, glow = .7 })
    if ELITE then for i = -1, 1, 2 do x, y = H(i*4, -4.6); a, b = H(i*6, -11 + i); C:limb(x, y, a, b, 1.7, 1.3, TALLOW, { bias = .1 }); C:limb(a, b, a+.6, b-3.4, .6, .6, SOOT, {}) end end
  else
    x, y = H(.4, .6); C:ball(x, y, 5, 5.6, SOOT, { rot = r, bias = .08 })
    x, y = H(3, 4 + p.jaw*.5); C:ball(x, y, 2.8, 2 + p.jaw*.4, SOOT, { rot = r, bias = .06 }); x, y = H(4, 3.6); C:ball(x, y, 1.9, .7 + p.jaw*.5, S.DARK)
    for i = 0, 2 do x, y = H(3 + i*1.1, 3); C:dot(x, y, S.BONE, { flat = true, glow = .6 }) end
    local pts = {}; for i, q in ipairs({ {-2,8,6}, {-1.4,1,6.6}, {-1.6,-5,5}, {-5,-9.6,1.6} }) do local a, b = H(q[1], q[2]); pts[i] = { a, b, q[3] } end
    C:loft(pts, HIDE, { fold = { 2, .4, 2 }, bias = -.12, tex = function(u, v) return u > .5 and -.16 or 0 end }) -- a leather hood against the heat
    for _, q in ipairs({ {3.4, -.4}, {5.4, -.2} }) do x, y = H(q[1], q[2]); C:ball(x, y, 1.3, 1.1, S.DARK); if not p.dead then D:dot(floor(x*K), floor(y*K), EMBER, { flat = true, glow = 1 }) end end
    if ELITE then for i = -1, 1, 2 do x, y = H(-1.4 + i*3, -5); local a, b = H(-3 + i*8, -13); C:limb(x, y, a, b, 1.6, .4, S.IRON, { bias = .06 }) end end -- fire irons like horns
  end
  if p.sm0 then S.smear(D, sx*K, sy*K, (WHO == "stoker" and 60 or 50)*K, p.sm0, p.sm1, p.sm, WHO == "tallow" and S.ramp("#8a6428", "#d2a957", "#f7e6b0") or nil) end
  weapon(0)
  arm(sx+1.6, sy+1.6, gx, gy, .04, p.gb); hand(gx, gy, WHO == "tallow" and p.wa or p.wa+80, .08)
  if WHO == "tallow" then drip(sx+2, sy+4, 11, 1.8, .06) end
  if p.flour then C:ball(kx, ky, 3, 3, TALLOW, {}) end
end
local function copy(p) local q = {}; for k, v in pairs(p) do q[k] = v end; return q end
local function smear(p, a, b, k) p.sm0, p.sm1, p.sm = a, b, k; return p end
local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then local k = i/10; local reach, lift = WHO == "tallow" and 7 or 13, WHO == "tallow" and 2 or (WHO == "scullion" and 8 or 5)
    local function foot(o) local q = (k+o)%1; if q < .5 then return reach - 2*reach*q/.5 - 1, 0 end; local v = (q-.5)/.5; return -reach + 2*reach*S.ease(v) - 1, -lift*sin(pi*v) end
    p = copy(STAND); p.ax, p.ay = foot(0); p.bx, p.by = foot(.5); local b = sin(k*4*pi); p.hy = p.hy + 1.6 + b*1.2; p.sy = p.sy + 1.4 + b*1.1; p.dy = p.dy + 1.4 + b*.9; p.sx = p.sx + 2; p.dx = p.dx + 2; local s = sin(k*2*pi); p.gx = p.gx - s*4; p.kx = p.kx + s*6; p.wa = p.wa - s*8; p.sway = 3 + s*3
  elseif i < 18 then p = S.keys({ {0,STAND}, {6,WIND,"out"}, {7,WIND} }, i-10); p.gb = i > 12 and -1 or 1
  elseif i < 22 then p = S.keys({ {0,WIND}, {1,HIT}, {3,HIT} }, i-18 + (i == 18 and .6 or 0)); if i == 18 then p.gx, p.gy, p.wa = 14, -72, -70; p.gb = -1; smear(p, -150, -60, .8) elseif i == 19 then smear(p, -110, 16, .8) elseif i == 20 then smear(p, -30, 18, .45) end
  elseif i < 28 then p = S.keys({ {0,HIT}, {1.4,HIT}, {5,STAND} }, i-22)
  elseif i < 31 then p = copy(HU); local s = i - 29; p.sy = p.sy + s; p.dy = p.dy + s*1.4; p.dt = p.dt + s*5; if WHO ~= "scullion" then p.hy = p.hy + 5; p.sy = p.sy + 7; p.dy = p.dy + 9; p.dx = p.dx + 6; p.dt = 24 + s*4; p.gy = -18; p.wa = 70 end
  elseif i < 38 then p = S.keys({ {0,HU}, {2.6,D1,"out"}, {5.2,FLAT,"in"}, {6,FLAT} }, i-31); p.dead = i > 34
  elseif i < 42 then p = S.keys({ {0,SP1}, {1,SP2}, {3,SP2} }, i-38 + (i == 38 and .5 or 0)); p.hook = 0; p.kb = i == 38 and -1 or 1
    if WHO == "stoker" then p = S.keys({ {0,WIND}, {1,BACK2}, {3,BACK2} }, i-38 + (i == 38 and .5 or 0)); if i < 40 then smear(p, -130 + (i-38)*50, -60 + (i-38)*30, .5) end end
    if WHO == "tallow" then p = copy(SP2); p.dx = p.dx + 3; p.dt = 20 - (i-38)*3; p.jaw = 6 - (i-38)*1.4; p.kx, p.ky = 12, -28 end
  elseif i < 48 then local s = sin((i-42)/6*2*pi); p = copy(STAND); p.sy = p.sy + s*.8; p.dy = p.dy + s*1.2; p.gy = p.gy + s; p.ky = p.ky + s*.8; p.sway = s
  elseif i < 56 then p = S.keys({ {0,STAND}, {5,UP,"out"}, {7,UP} }, i-48); p.gb = i > 49 and -1 or 1; p.kb = i > 49 and -1 or 1; p.hook = 0; if WHO == "stoker" then p.wa = p.wa + 20 end
  elseif i < 60 then p = copy(DOWN); p.hook = 0; if i == 56 then p.gx, p.gy, p.wa = 38, -44, -20; smear(p, -120, -4, .85) elseif i == 57 then smear(p, -50, 34, .7) end
  elseif i < 64 then p = S.keys({ {0,STAND}, {3,SP1,"out"} }, i-60 + .4); p.sp = true; p.kb = i > 60 and -1 or 1; if WHO == "stoker" then p = S.keys({ {0,DOWN}, {1,D1}, {3,WIND} }, i-60 + .3); p.hy = min(p.hy, -26); p.coal = true end
    if WHO == "tallow" then p = S.keys({ {0,STAND}, {3,HU,"out"} }, i-60 + .4); p.jaw = (i-60)*1.6 end
  elseif i < 66 then p = S.keys({ {0,HIT}, {1,BACK1} }, i-64 + .4)
  elseif i < 68 then p = copy(BACK2); if i == 66 then p.gx, p.gy, p.wa = 30, -30, 30; smear(p, 100, 10, .8) else smear(p, 40, -36, .6) end
  elseif i < 70 then p = copy(DOWN); p.sy = p.sy + (i-68)*1.2; p.dy = p.dy + (i-68)*1.6; p.sway = 4; p.hook = 0 -- the blade sticks in the floor
  else p = S.keys({ {0,DOWN}, {2.4,STAND} }, i-69) end
  figure(C, p)
end
local w, h = math.ceil(172*K/4)*4, math.ceil(118*K/4)*4
local ox, oy = floor(72*K), h - 6
S.sheet(ROOT, WHO .. (ELITE and "_elite" or ""), w, h, 72, 8, ox, oy, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"strike",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"special",38,41}, {"idle",42,47}, {"raise",48,55}, {"chop",56,59}, {"ready",60,63}, {"back windup",64,65}, {"back",66,67}, {"stuck",68,71} } })
print(WHO, w, h, ox, oy)
