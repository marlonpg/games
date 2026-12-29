-- The rats of the drains: --script-param kind=small|elite
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 2.3 or 1.15
local sin, cos, pi, max, min, floor = math.sin, math.cos, math.pi, math.max, math.min, math.floor
local FUR = ELITE and S.ramp("#0d090b", "#1d1315", "#33201f", "#4d302a", "#6b4537", "#8d614b", "#b08768") or S.ramp("#0b0a0c", "#17151a", "#28242a", "#3d363b", "#554a4b", "#716360", "#948480")
local PINK = S.ramp("#2a1416", "#4a2526", "#6e3b38", "#93564d", "#b87a69", "#d7a189")

-- p: x, y, crouch (front lowered), up (front raised), gait, stretch, open jaw, tail, curl
local function rat(D, p)
  local C = S.scaled(D, K)
  local x, y, up, st = p.x or 0, p.y or 0, p.up or 0, p.stretch or 0
  local hair = function(u, v) return (S.hash(floor(u*15*K^.6), floor(v*10*K^.6 + u*5), 5) - .5)*.26 end
  local rx, ry = -10 - st*2 + x, -8.4 + y -- rump
  local sx, sy = 7 + st*2 + x, -8.6 + y - up*9 -- shoulders
  local hx, hy = sx + 8.4 - up*2, sy + .6 - up*3 + (p.nod or 0)
  -- the tail
  local px, py, a = rx - 4, ry + 2, pi + (p.tail or 0)*.4
  for i = 1, 11 do
    a = a + sin(i*.62 + (p.wag or 0))*.24 - .05
    local qx, qy = px + cos(a)*2.4, min(-.8, py + sin(a)*2.4 + (py < -1.4 and .5 or 0))
    C:limb(px, py, qx, qy, 1.5 - i*.1, 1.4 - i*.1, PINK, { bias = -.08 + (i%2)*.05 }); px, py = qx, qy
  end
  local function leg(ax, ay, o, back, far)
    local fx, fy = ax + (back and -1 or 1.5), 0
    if p.gait then local q = (p.gait + o) % 1
      if q < .5 then fx = fx + 5 - 10*q/.5 else local v = (q-.5)/.5; fx = fx - 5 + 10*S.ease(v); fy = -4.5*sin(pi*v) end
    elseif p.air then fx = fx + (back and -6 or 6)*p.air; fy = y - 1.5 end
    if p.curl then fy = ay + 3; fx = ax + (back and 3 or 5) end
    if not back and up > .1 then fx = fx + up*4; fy = ay + 8 - up*3 end
    local kx, ky = S.joint(ax, ay, fx, fy - 1, back and 5.4 or 4.4, back and 5 or 4.4, back and 1 or -1)
    local b = far and -.22 or 0
    C:limb(ax, ay, kx, ky, back and 3.6 or 2.3, 1.4, FUR, { bias = b, tex = hair }); C:limb(kx, ky, fx, fy-1, 1.3, .8, FUR, { bias = b })
    C:limb(fx-.4, fy-.8, fx+2.6, fy-.6, .9, .5, PINK, { bias = b })
  end
  leg(rx+1.4, ry+2, .5, true, true); leg(sx, sy+3, .0, false, true)
  C:loft({ {rx-4.4, ry+.6, 3.2}, {rx, ry-.8, 6.6}, {(rx+sx)/2, (ry+sy)/2 - 1.4 - (p.arch or 0), 6.6}, {sx, sy, 5}, {hx-2, hy, 3.4} }, FUR, { curve = .93, tex = function(u, v) return hair(v*2, u) + (u > .55 and -.1 or 0) end })
  if ELITE then -- a wound that shows the ribs, and old spears
    for i = 0, 3 do C:limb(-5+x+i*2.5, -12.6+y, -5.6+x+i*2.5, -7.6+y, .6, .45, S.BONE, { bias = -.1 }) end
    C:limb(rx+1, ry-5, rx-5, ry-15, .5, .5, S.WOOD); C:limb(rx+6, ry-6, rx+4, ry-17, .5, .5, S.WOOD); C:limb(rx+4, ry-17, rx+3.4, ry-19.5, .9, .1, S.IRON)
  end
  leg(rx+2.4, ry+2, 0, true, false); leg(sx+1, sy+3, .5, false, false)
  -- head
  local o = p.open or 0
  C:limb(hx+1, hy+2.2, hx+6, hy+2.6+o*2.4, 1.6, .7, FUR, { bias = -.12 })
  C:ball(hx-2.4, hy-3.6, 2.2, 2.5, PINK, { bias = -.14 })
  C:limb(hx, hy, hx+7.4, hy+1.5-o*.6, 3.9, 1.1, FUR, { tex = hair, bias = .04 }); C:ball(hx-.6, hy-3.4, 2.1, 2.5, PINK, { bias = -.02 }); C:ball(hx-.4, hy-3.2, 1.2, 1.5, S.DARK, { shadow = .3 })
  C:ball(hx+8.2, hy+1.3-o*.6, 1, .9, PINK, { bias = .1 })
  for i = 0, 1 do C:limb(hx+6.4-i*1.3, hy+2.2-o*.4, hx+6.2-i*1.3, hy+4.1-o*.2, .5, .2, S.BONE, { bias = .15 }) end
  if not p.dead then local e = K > 2 and 1 or 0; for i = 0, e do for j = 0, e do D:dot(floor((hx+3)*K)+i, floor((hy-1)*K)+j, p.hot and S.FIRE or S.BLOOD, { flat = true, glow = (i+j == 0) and 1 or .8 }) end end end
  if ELITE then -- crown of finger bones
    C:limb(hx-2.6, hy-4, hx+2.4, hy-3.4, .9, .9, S.GOLD, { bias = -.1 })
    for i = 0, 3 do C:limb(hx-2.6+i*1.6, hy-4, hx-3+i*1.8, hy-8.4+(i%2)*1.4, .6, .3, S.BONE, { bias = .04 }) end
  end
end

local function draw(C, i)
  C.clip = C.oy
  local e, p = S.ease
  if i < 10 then local k = i/10; p = { gait = k, y = sin(k*4*pi)*1.1, stretch = sin(k*2*pi)*.9, arch = -sin(k*2*pi)*1.6, wag = k*2*pi }
  elseif i < 18 then local k = e((i-10)/7); p = { x = -6*k, y = 1.6*k, arch = 3*k, stretch = -1.6*k, open = 1.4*k, hot = true, nod = 1.5*k, wag = i*.9, tail = -2*k }
  elseif i < 22 then local k = (i-18)/3; p = { x = 5, y = -7+4*k, stretch = 2, up = .35-.4*k, air = 1, open = 2.2-k, hot = true, tail = .6 }
  elseif i < 28 then local k = 1-(i-22)/5; p = { x = 4*k, y = 2*k, nod = 3*k, stretch = k, wag = i }
  elseif i < 31 then local k = 1-(i-28)*.35; p = { x = -5*k, up = .5*k, open = 1.6*k, tail = 1*k, wag = i }
  elseif i < 38 then local k = e((i-31)/6); p = { dead = true, y = 2.4*k, nod = 5*k, open = k, tail = k, stretch = 1.4*k, curl = k > .5 and 1 or nil }
  elseif i < 42 then p = { y = -8, air = .8, up = .3, wag = i*1.6, open = 1 }
  else local k = (i-42)/6*2*pi; p = { nod = sin(k)*1, arch = sin(k)*.6, wag = k, up = i > 44 and .12 or 0 } end
  rat(C, p)
end
local w, h = ELITE and 168 or 92, ELITE and 100 or 56
S.sheet(ROOT, ELITE and "rat_elite" or "rat", w, h, 48, 8, w//2, h - 4, draw, { tags = { {"walk",0,9}, {"windup",10,17}, {"leap",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"drop",38,41}, {"idle",42,47} } })
