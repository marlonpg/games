-- The floor 1 spiders: --script-param kind=small|elite
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 2 or 1
local sin, cos, pi, max, min, abs, floor = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.floor
local SHELL = ELITE and S.REDSHELL or S.SHELL
local function ease(k) return k*k*(3-2*k) end
local REST = { 28, 17, -15, -29 }
local RISE = { 12, 15, 16, 12 }

-- p: x, y body offset, tilt (front raised), open fangs, gait 0-1 or nil, reach (front legs up 0-1), curl, spread, hot
local function spider(C, p)
  local x, y, tilt = p.x or 0, p.y or 0, p.tilt or 0
  local function legs(from, to, far)
    for k = from, to do
      local ax, ay = 5 - (k-1)*2.2 + x, -12.5 + y - tilt*(3-k)*.3
      local fx, fy = REST[k] * (p.spread or 1) + (far and 4 or 0), 0
      if p.gait then
        local q = (p.gait + ((k + (far and 1 or 0)) % 2)*.5 + k*.07) % 1
        if q < .55 then fx = fx + 7 - 14*q/.55 else local v = (q-.55)/.45; fx = fx - 7 + 14*ease(v); fy = -7*sin(pi*v) end
      end
      if p.reach and k <= 2 then
        fx = fx + (k == 1 and 5 or 1)*p.reach; fy = fy - (k == 1 and 25 or 17)*p.reach - (far and 3 or 0)*p.reach
      end
      if p.air then fx = fx * (1 + .12*p.air); fy = fy - (k <= 2 and 9 or 3)*p.air end
      local kx, ky = ax + (fx-ax)*.52, min(ay, fy) - RISE[k]*(p.rise or 1)
      if p.curl then
        local c = p.curl
        fx = fx + (ax + (k<=2 and 5 or -5) - fx)*c; fy = fy + (ay + 7 - fy)*c
        kx = kx + (ax + (k<=2 and 13 or -13)*(1-c*.3) - kx)*c; ky = ky + (ay + 3 - ky)*c
      end
      local ramp, b = SHELL, far and -.24 or .05
      local band = function(t) return (t % .34 < .07) and .2 or -.03 end
      -- thigh, shin, claw
      local mx, my = kx + (fx-kx)*.5 + (fx > ax and 1.6 or -1.6), ky + (fy-ky)*.5
      C:limb(ax*K, ay*K, kx*K, ky*K, 1.9*K^.9, 1.35*K^.9, ramp, { bias = b, tex = band })
      C:limb(kx*K, ky*K, mx*K, my*K, 1.3*K^.9, .95*K^.9, ramp, { bias = b, tex = band })
      C:limb(mx*K, my*K, fx*K, (fy-.6)*K, .95*K^.9, .4*K, ramp, { bias = b - .08 })
      C:ball(kx*K, ky*K, 1.6*K^.9, 1.6*K^.9, ramp, { bias = b + .1 })
    end
  end
  legs(1, 4, true)
  legs(3, 4, false)
  local ax, ay = -12 + x, -15.5 + y + tilt*.35 + (p.breath or 0)
  if ELITE then
    for _, q in ipairs({ {-7,-4,-13,-10}, {-4,-6.5,-8,-15}, {1,-7,0,-16}, {5.5,-5.5,8,-12} }) do
      C:limb((ax+q[1])*K, (ay+q[2])*K, (ax+q[3])*K, (ay+q[4])*K, 1.7*K, .3*K, S.BONE, { tex = function(t) return .09*sin(t*24) - .25*(1-t)^3 end })
    end
  end
  local hair = function(u, v) return (S.hash(floor(u*13*K^.7), floor(v*9*K^.7 + u*4), 5) - .5) * .22 end
  C:ball(ax*K, ay*K, 11.5*K, 9*K, SHELL, { rot = -.12 + tilt*.012, tex = function(u, v) return hair(u, v) + (abs(sin(u*5.2)) < .13 and -.12 or 0) end })
  C:ball((ax-10.5)*K, (ay+3)*K, 2.4*K, 2*K, SHELL, { bias = -.06 })
  if ELITE then -- the skull of someone who lost this bet
    local sx, sy = ax*K - 2, ay*K - 1
    C:limb(sx-3, sy+9, sx+4, sy+9.5, 3.6, 3.2, S.BONE, { bias = -.06 })
    C:ball(sx, sy, 10, 9, S.BONE, { tex = function(u, v) return (abs(u - .2 - .25*sin(v*7)) < .05 and v < .1) and -.35 or 0 end })
    for _, e in ipairs({ -4, 4.4 }) do
      C:ball(sx+e, sy+1.5, 2.9, 3, S.DARK, { shadow = .5 })
      if not p.dead then C:rows(floor(sx+e)-1, floor(sy+1), { "ab", "ba" }, { a = { S.BLOOD, .95 }, b = { S.BLOOD, .75 } }) end
    end
    C:rows(floor(sx)-1, floor(sy+5), { ".k.", "kkk" }, { k = { S.DARK, .4 } })
    for t = -4, 5, 2 do C:rows(floor(sx+t), floor(sy+8), { "k", "k", "k" }, { k = { S.DARK, .7 } }) end
  else
    C:rows(floor(ax)-3, floor(ay)-5, { ".ppp.", "pkpkp", "ppppp", ".pkp." }, { p = { S.BONE, .62 }, k = { S.DARK, .5 } })
  end
  C:ball((3+x)*K, (-12+y-tilt*.2)*K, 7*K, 5.6*K, SHELL, { rot = -tilt*.02, bias = .03, tex = function(u, v) return hair(u, v) + (abs(u) < .08 and v < .2 and -.15 or 0) end })
  local hx, hy = 10.5 + x, -11 + y - tilt*.45
  C:ball(hx*K, hy*K, 4.6*K, 4*K, SHELL, { bias = .07, tex = hair })
  local o = p.open or 0
  for _, f in ipairs({ {-.8,-1}, {2.4,1} }) do
    local bx, by = hx+f[1], hy+3
    C:ball(bx*K, by*K, 1.9*K, 1.7*K, SHELL, { bias = .1 })
    C:limb(bx*K, (by+1)*K, (bx + f[2]*o*.8 + .7)*K, (by+5.2)*K, 1.25*K, .3*K, S.BONE)
  end
  legs(1, 2, false)
  if not p.dead then
    local v = p.hot and .8 or .9
    local ramp = p.hot and S.FIRE or S.BLOOD
    for _, e in ipairs({ {1.5,-2,1}, {3.4,-.6,1}, {0,-.4,0}, {-1.2,-2.2,0} }) do
      local ex, ey = floor((hx+e[1])*K), floor((hy+e[2])*K)
      for a = 0, (e[3] == 1 and K or K-1) - (K == 1 and 1 or 0) do for b = 0, K-1 do C:dot(ex+a, ey+b, ramp, { flat = true, glow = (a == 0 and b == 0) and 1 or v }) end end
    end
  end
end

local function flip(C) -- onto its back
  local top = C.h
  for k in pairs(C.R) do top = min(top, k // C.w) end
  for _, n in ipairs({ "R", "X", "Y", "Z", "B", "E" }) do
    local t = {}
    for k, v in pairs(C[n]) do
      local q = (C.oy - 1 - (k // C.w - top)) * C.w + k % C.w
      if q >= 0 then t[q] = n == "Y" and -v or v end
    end
    C[n] = t
  end
end

local function draw(C, i)
  C.clip = C.oy
  local p
  if i < 10 then local k = i/10; p = { gait = k, y = sin(k*4*pi)*.9, x = sin(k*2*pi)*.6, tilt = sin(k*4*pi+1)*.8 }
  elseif i < 18 then local k = ease((i-10)/7); p = { x = -7*k, y = 2.5*k, tilt = 13*k, reach = k, open = 2.4*k, hot = true, rise = 1-.35*k }
  elseif i < 22 then local k = (i-18)/3; p = { x = 7-3*k, y = -7+3*k, tilt = 6-9*k, air = 1-.3*k, open = 2.6, hot = true, rise = .75 }
  elseif i < 28 then local k = (i-22)/5; p = { x = 4*(1-k), y = 5.5*(1-k)^1.5, tilt = -4*(1-k), rise = 1+.2*(1-k), spread = 1+.12*(1-k), open = 1-k }
  elseif i < 31 then local k = 1-(i-28)*.35; p = { x = -5*k, y = 2*k, tilt = 8*k, open = 1.5*k, rise = 1-.2*k }
  elseif i < 38 then local k = (i-31)/6; p = { dead = true, curl = ease(k), spread = 1-.3*k }
  elseif i < 42 then local k = sin((i-38)/4*2*pi); p = { y = -9, spread = .55+.03*k, air = .5, rise = .7+.05*k }
  else local k = sin((i-42)/6*2*pi); p = { breath = k*.7, y = k*.4 } end
  spider(C, p)
  if i >= 31 and i < 38 then flip(C) end
end
local w, h = ELITE and 176 or 92, ELITE and 116 or 60
S.sheet(ROOT, ELITE and "spider_elite" or "spider", w, h, 48, 8, w//2, h - (ELITE and 6 or 4), draw,
  { tags = { {"walk",0,9}, {"windup",10,17}, {"leap",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"hang",38,41}, {"idle",42,47} } })
