-- The Grave Eel: --script-param kind=small|elite
-- Black, 84 px long and thin, ribs showing, a blind white eye, teeth like nails, a string of prayer beads round its neck.
ROOT = app.params.root or ROOT
local S = dofile(ROOT .. "/art/scripts/solid.lua")
local ELITE = app.params.kind == "elite"
local K = ELITE and 1.5 or 1
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local SKIN = S.ramp("#07090c", "#10161a", "#1c272c", "#2d3d42", "#46595b", "#6c807c", "#a7b7ab")
local BELLY = S.ramp("#1a1f1e", "#323a36", "#535d54", "#7d8777", "#aeb49c", "#d9dcc2")
local FIN = S.ramp("#0b1210", "#17241f", "#28402f", "#3f6048", "#658766")
-- pts: from the head to the tail
local function eel(D, pts, jaw, o)
  o = o or {}; local C = S.scaled(D, K); local n = #pts; local body, fin = {}, {}
  for i, p in ipairs(pts) do local k = (i-1)/(n-1); local r = (k < .12 and 3.6 + k*14 or 5.3*(1-((k-.12)/.88)^1.7) + .5); body[i] = { p[1], p[2], r } end
  for i = 2, n do local k = (i-1)/(n-1); if k > .3 then local h = 3.4*sin((k-.3)/.7*pi)^.5; fin[#fin+1] = { pts[i][1], pts[i][2] - (o.flip and -1 or 1)*(body[i][3]*.6), h*.7 + .6 } end end
  C:loft(fin, FIN, { bias = -.04, tear = .3, seed = 2 })
  C:loft(body, SKIN, { bias = .02, curve = .95, tex = function(u, v) return ((v > .14 and v < .62 and sin(v*92) > .2 and u*(o.flip and -1 or 1) > -.2) and -.24 or 0) + (S.fbm(u*3, v*18, 5, 2)-.5)*.34 end })
  local h, q = pts[1], pts[2]; local a = math.atan(h[2]-q[2], h[1]-q[1]); local function H(f, s) return h[1] + cos(a)*f - sin(a)*s, h[2] + sin(a)*f + cos(a)*s end
  local x, y = H(1, 2.4); local x1, y1 = H(9 - jaw*.2, 2.6 + jaw); C:limb(x, y, x1, y1, 2.4, 1, BELLY, { bias = -.08 }) -- lower jaw
  x, y = H(-1, -.6); x1, y1 = H(11, -.4 - jaw*.35); C:limb(x, y, x1, y1, 4.4, 1.6, SKIN, { bias = .08 })
  if jaw > 2 then local dx, dy = H(5, 1.2 + jaw*.3); C:ball(dx, dy, 3.2, jaw*.36, S.BLOOD, { bias = -.3, rot = a }) end
  for i = 0, 4 do local tx, ty = H(3.6 + i*1.6, 1 - jaw*.2 + (i%2)*.2); local ux, uy = H(3.8 + i*1.6, 3 - jaw*.1); C:limb(tx, ty, ux, uy, .6, .3, S.BONE, { bias = .2 }); tx, ty = H(3.4 + i*1.3, 2 + jaw*.75); ux, uy = H(3.6 + i*1.3, .4 + jaw*.6); C:limb(tx, ty, ux, uy, .5, .3, S.BONE, { bias = .14 }) end
  x, y = H(3.6, -1.9); C:ball(x, y, 1.3, 1.2, S.LINEN, { bias = .3 }); D:dot(floor(x*K), floor(y*K), S.ramp("#d6e4dc", "#ffffff"), { flat = true, glow = 1 })
  local b = pts[3]; for i = -2, 2 do C:ball(b[1] + i*.5, b[2] + i*2.3, 1.1, 1.1, S.WOOD, { bias = .16 }) end; C:limb(b[1]-1, b[2]+5, b[1]-2, b[2]+8.6, .5, .5, S.GOLD); C:limb(b[1]-3.4, b[2]+7, b[1]-.4, b[2]+7.4, .5, .5, S.GOLD) -- beads
end
local function wave(x0, y, len, amp, ph, dy) local t = {}; for i = 0, 11 do local k = i/11; t[i+1] = { x0 - len*k, y + sin(ph + k*7.5)*amp*(.25 + k) + (dy or 0)*k } end; return t end
local function arc(x0, y0, a0, bend, len) local t, x, y, a = { {x0, y0} }, x0, y0, a0; for i = 1, 11 do x = x + cos(a)*len/11; y = y + sin(a)*len/11; a = a + bend/11; t[i+1] = { x, y } end; return t end
local function draw(C, i)
  C.clip = C.oy
  local ph = i/10*2*pi
  if i < 10 then eel(C, wave(34, -7, 78, 3.4, ph), .6) -- swims
  elseif i < 18 then local k = (i-10)/7; local t = wave(30 - 12*k, -8 - 6*k, 78 - 26*k, 3.4 + 4*k, 2 + k*2); t[1][2] = t[1][2] - 5*k; t[2][2] = t[2][2] - 3*k; eel(C, t, .6 + k*4) -- coils
  elseif i < 22 then local k = i-18; if k < 2 then eel(C, k == 0 and wave(26, -6, 74, 9, 1) or wave(26, -8, 74, 11, 3.6), 4) else eel(C, wave(24, -6, 74, 6, 5), 2) end -- the tail beats the ground
  elseif i < 28 then local k = (i-22)/5; eel(C, wave(24 + 8*k, -6, 74, 6 - 2.4*k, 5 + k*2), 2 - k*1.4)
  elseif i < 31 then eel(C, arc(18 - (i-28)*2, -20 + (i-28)*5, pi - .5, 1.2, 66), 5)
  elseif i < 38 then local k = min(1, (i-31)/4); local t = wave(28, -6 - 3*(1-k), 76, 5*(1-k) + .5, i); eel(C, t, 3 + k, { flip = k > .5 })
  elseif i < 42 then local k = i-38; eel(C, ({ arc(34, -30, 2.75, -.5, 80), arc(36, -20, 3.1, .15, 82), arc(36, -12, 3.5, .5, 82), arc(34, -6, 3.8, .6, 80) })[k+1], ({ 6, 7, 6, 3 })[k+1]) -- the leap
  elseif i < 48 then eel(C, wave(32, -7, 78, 2.2, (i-42)/6*2*pi), .6 + (i % 3)*.3)
  else local k = (i-48)/6*2*pi; local t = wave(26, -5, 72, 2.4, 1); for q = 1, 12 do t[q][2] = min(-3.4, t[q][2] - max(0, sin(k + q*.5))*(q < 4 and 6 or 3.4)) end; eel(C, t, 3 + 2.6*max(0, sin(k*2))) end -- fights for air
end
local w, h = ELITE and 288 or 192, ELITE and 100 or 68
S.sheet(ROOT, "eel" .. (ELITE and "_elite" or ""), w, h, 56, 8, w//2, h - 8, draw, { tags = { {"swim",0,9}, {"coil",10,17}, {"tail",18,21}, {"recover",22,27}, {"hurt",28,30}, {"dead",31,37}, {"leap",38,41}, {"idle",42,47}, {"stranded",48,53} } })
print(app.params.kind)
