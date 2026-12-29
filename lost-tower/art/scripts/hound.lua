-- The Gristle Hound: --script-param kind=small|elite     A dog without skin: red muscle, white sinew, a bare skull, a collar with a torn chain.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.62 or 1.06
local sin, cos, pi, max, min, floor, rad, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.rad, math.abs
local MEAT = S.ramp("#130608", "#270b0e", "#411416", "#5f211f", "#7f342b", "#a1513f", "#c47a5f")
local SINEW = S.ramp("#2a1b17", "#4d352b", "#785848", "#a68470", "#cfae96", "#ecd5bd")
local EMBER = S.ramp("#c2491f", "#f7a83c", "#fff0b0")
-- x, y of the whole body; up: chest raised, down: chest lowered, st: stretched, jaw, neck angle
local function dog(D, p)
  local C = S.scaled(D, K)
  local x, y, st, up = p.x or 0, p.y or 0, p.st or 0, p.up or 0
  local tex = function(t, s) return sin(s*5 + t*3)*.12 + (S.fbm(t*7+3, s*3, 5, 2)-.5)*.3 end
  local rx, ry = -13 - st*3 + x, -19.6 + y + (p.sit or 0)*7 -- hips
  local sx, sy = 9 + st*3 + x, -19.4 + y - up*7 -- shoulders
  local px, py = rx-3, ry-1; local a = pi + .5 + (p.tail or 0) -- a tail of bare bones
  for i = 1, 8 do a = a + sin(i*.8 + (p.wag or 0))*.22 + .04; local qx, qy = px + cos(a)*2.6, min(-1, py - sin(a)*2.6 + (p.dead and 1.4 or 0)); C:limb(px, py, qx, qy, 1.3 - i*.1, 1.1 - i*.1, SINEW, { bias = -.1 + (i%2)*.12 }); px, py = qx, qy end
  local function leg(ax, ay, o, back, far)
    local fx, fy = ax + (back and -2 or 2), 0
    if p.gait then local q = (p.gait + o) % 1; if q < .46 then fx = ax + 10 - 20*q/.46 else local v = (q-.46)/.54; fx = ax - 10 + 20*S.ease(v); fy = -7*sin(pi*v) end
    elseif p.air then fx = ax + (back and -13 or 13)*p.air; fy = y - 3 end
    if p.curl then fx = ax + (back and 9 or 8); fy = far and -5 or -1 end
    if (p.paw or 0) > 0 and not back and not far then fx = ax + 8 + p.paw*8; fy = -8 - p.paw*13 end
    local b = far and -.22 or 0
    if back then -- thigh, hock, paw
      local hx, hy = fx - 3, fy - 7.4; local kx, ky = S.joint(ax, ay, hx, hy, 9, 8, -1)
      C:limb(ax, ay, kx, ky, 4, 2, MEAT, { bias = b, tex = tex }); C:limb(kx, ky, hx, hy, 1.9, 1.1, MEAT, { bias = b, tex = tex }); C:limb(hx, hy, fx, fy-1.4, 1.1, 1, SINEW, { bias = b - .06 })
    else local kx, ky = S.joint(ax, ay, fx, fy-2, 9.4, 9.6, 1); C:limb(ax, ay, kx, ky, 3.2, 1.6, MEAT, { bias = b, tex = tex }); C:limb(kx, ky, fx, fy-1.6, 1.4, 1, SINEW, { bias = b - .04 }) end
    C:limb(fx-.8, fy-1.2, fx+3.4, fy-1, 1.4, .8, SINEW, { bias = b }); for i = 0, 1 do C:limb(fx+2.4+i, fy-1.2, fx+4.6+i, fy-.4, .5, .3, S.BONE, { bias = b + .1 }) end
  end
  leg(rx+1.6, ry+2, .5, true, true); leg(sx-1, sy+4, .08, false, true)
  C:loft({ {rx-3.4, ry+.4, 3.4}, {rx+1, ry-.6, 5}, {(rx*2+sx)/3, (ry*2+sy)/3 - 1.4 - (p.arch or 0), 3.7}, {(rx+sx*2)/3, (ry+sy*2)/3 + .8 - (p.arch or 0)*.6, 6.4}, {sx, sy+.6, 6.6}, {sx+4, sy-1, 4.6} }, MEAT, { curve = .94, tex = function(u, v)
    local rib = (v > .42 and v < .8 and u > -.45) and (sin(v*64) > .15 and .24 or -.24) or 0; return rib + sin(u*7 + v*5)*.1 + (S.fbm(v*12, u*3, 4, 2)-.5)*.24 end })
  for i = 0, 6 do local t = i/6; C:ball(rx + (sx-rx)*t, ry + (sy-ry)*t - 5 - (p.arch or 0)*sin(t*pi) + abs(t-.4)*1.2, 1, 1.2, SINEW, { bias = .1 }) end -- the spine
  leg(rx+2, ry+2, 0, true, false); leg(sx+1, sy+4, .58, false, false)
  local na = rad(p.neck or -32); local hx, hy = sx + 4 + cos(na)*10, sy - 1 + sin(na)*10
  C:limb(sx+2, sy-.4, hx-1, hy+.6, 4.4, 2.7, MEAT, { tex = tex }); C:limb(sx+3, sy-3, hx-1, hy-1.4, .9, .7, SINEW, { bias = .1 })
  local cx, cy = sx + 2 + cos(na)*5, sy - .8 + sin(na)*5; local nx, ny = -sin(na), cos(na) -- the collar, with nails
  C:limb(cx - nx*4, cy - ny*4, cx + nx*4.2, cy + ny*4.2, 1.5, 1.5, S.IRON, { bias = .06 }); for i = -1, 1 do C:limb(cx + nx*i*3, cy + ny*i*3, cx + nx*i*3 - cos(na)*.4 + nx*i*2.6, cy + ny*i*3 + ny*i*2.6 - 1.6*(i == 0 and 1 or 0), .8, .2, S.STEEL, {}) end
  for i = 0, 4 do C:ball(cx + nx*5 - i*(1 + (p.gait and 1 or 0)), min(-1, cy + ny*5 + i*2.2), i%2 == 0 and 1.3 or .8, i%2 == 0 and .9 or 1.3, S.IRON, { bias = .04 }) end
  -- the skull
  local r = rad(p.head or 8); local function H(u, v) return hx + u*cos(r) - v*sin(r), hy + u*sin(r) + v*cos(r) end
  local j = p.jaw or .4; local jr = r + j*.16
  C:limb(hx+.4, hy+2.4, hx + cos(jr)*9.6, hy + 2.4 + sin(jr)*9.6, 1.6, .9, S.BONE, { bias = -.16 })
  for i = 0, 3 do local q = 3.4 + i*1.8; local tx, ty = hx + cos(jr)*q, hy + 1.6 + sin(jr)*q; C:limb(tx, ty, tx+.2, ty-2, .5, .2, S.BONE, { bias = .14 }) end
  if j > 1 then local tx, ty = H(3, 2.6); C:limb(tx, ty, hx + cos(jr)*8, hy + 1.4 + sin(jr)*8, 1, .8, MEAT, { bias = .06 }) end
  local ax, ay = H(-1, -.4); C:ball(ax, ay, 4.4, 3.7, S.BONE, { rot = r, tex = function(u, v) return (S.fbm(u*3+3, v*3, 6, 2)-.5)*.3 end })
  local bx, by = H(9.6, 1); ax, ay = H(1, 0); C:limb(ax, ay, bx, by, 3, 1.5, S.BONE, { bias = .02 }); ax, ay = H(9.8, .2); C:ball(ax, ay, 1.1, .9, S.DARK, {})
  for i = 0, 4 do ax, ay = H(3 + i*1.7, 2.2); C:limb(ax, ay, ax-.1, ay + (i == 4 and 3 or 2), .55, .2, S.BONE, { bias = .16 }) end
  ax, ay = H(-2, 1); C:limb(ax, ay, sx+5, sy-2, 1.6, 2, MEAT, { tex = tex })
  ax, ay = H(-3, -3); bx, by = H(-7, -5.6); C:limb(ax, ay, bx, by, 1.3, .3, MEAT, { bias = .1 })
  ax, ay = H(1.6, -.8); C:ball(ax, ay, 1.4, 1.2, S.DARK); if not p.dead then D:dot(floor(ax*K), floor(ay*K), EMBER, { flat = true, glow = .8 }); if ELITE then D:dot(floor(ax*K)+1, floor(ay*K), EMBER, { flat = true, glow = 1 }) end end
  if ELITE then for i = 0, 2 do ax, ay = (rx+sx)/2 - 8 + i*7, (ry+sy)/2 - 5; C:limb(ax, ay, ax - 5, ay - 13 + i, .7, .6, S.IRON, { bias = .06 }); C:ball(ax-5.4, ay-14+i, 1.4, 1.4, S.IRON, { bias = .1 }) end end -- old spits in its back
end
local function draw(C, i)
  C.clip = C.oy
  local p; local e = S.ease
  if i < 10 then local k = i/10; p = { gait = k, y = sin(k*2*pi)*1.8, st = sin(k*2*pi + .6)*1, arch = -sin(k*2*pi)*2.4, wag = k*2*pi, neck = -20 + sin(k*2*pi)*6, jaw = 1.4, tail = -.5, head = 10 }
  elseif i < 18 then local k = e((i-10)/7); p = { x = -5*k, y = 3*k, up = -.5*k, arch = 2*k, neck = -30 + 26*k, jaw = .6 + k*.8, wag = i, head = 8 - 4*k }
  elseif i < 22 then local k = (i-18)/3; p = { x = 6, st = 1.4 - k*.5, up = .2, neck = -6 + k*6, jaw = ({ 4.4, 3, .2, .4 })[i-17], head = 4 + k*12, y = 1, wag = i }
  elseif i < 28 then local k = 1 - (i-22)/5; p = { x = 5*k, neck = -32 + 34*k, head = 8 + 14*k, y = k, jaw = .4 + k, wag = i }
  elseif i < 31 then local k = i-29; p = { x = -4, y = 2 + k, up = .5 - k*.2, neck = -62 + k*14, head = -22 + k*16, jaw = 3, sit = .8, wag = i, tail = -.8 }
  elseif i < 38 then local k = e((i-31)/6); p = { dead = i > 33, y = 13*k, neck = -50 + 60*k, head = -10 + 24*k, jaw = 2.4 - k, curl = k > .45 and 1 or nil, tail = .3*k, sit = .4*(1-k) }
  elseif i < 42 then local k = i-38; p = { y = ({ -5, -9, -8, -3 })[k+1], air = ({ .7, 1, 1, .5 })[k+1], st = 1.8, up = ({ .7, .4, 0, -.5 })[k+1], neck = -14 + k*6, head = -8 + k*8, jaw = ({ 2.6, 4.4, 4.6, 2 })[k+1], tail = -.6, wag = i }
  elseif i < 48 then local k = (i-42)/6*2*pi; p = { up = sin(k)*.05, arch = sin(k)*.5, neck = -8 + sin(k)*4, head = 22, jaw = .5 + (i%3 == 0 and .4 or 0), wag = k }
  elseif i < 56 then local k = e((i-48)/7); p = { x = -8*k, y = 5*k, sit = .5*k, up = -.7*k, arch = 2.4*k, neck = -30 + 20*k, jaw = 1 + k, head = 6 - 14*k, wag = i*1.4 } -- it crouches before the jump
  elseif i < 60 then local k = i-56; p = { x = 5, up = 1.1 - k*.1, sit = .3, paw = ({ .4, 1, .7, .2 })[k+1], neck = -40 + k*8, head = -4 + k*6, jaw = 3.6 - k*.6, wag = i } -- claws at the shield
  else local k = e((i-60)/3); p = { x = 3 - 3*k, y = 5*(1-k), up = -.7*(1-k), neck = -10 - 20*k, head = 20 - 10*k, jaw = 1.4, sit = 0, wag = i } end
  dog(C, p)
end
local w, h = floor(104*K/4)*4, math.ceil(56*K/4)*4
S.sheet(ROOT, "hound" .. (ELITE and "_elite" or ""), w, h, 64, 8, w//2, h - 5, draw, { tags = { {"run",0,9}, {"windup",10,17}, {"bite",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"leap",38,41}, {"idle",42,47}, {"crouch",48,55}, {"tear",56,59}, {"land",60,63} } })
print("hound", w, h, w//2, h-5)
