-- Volume renderer for Lost Tower sprites. Every part stores a surface direction per pixel.
-- The result is a shaded sprite plus a normal map, so lights in the game shape it.
local S = {}
local floor, sqrt, max, min, sin, cos, abs, pi = math.floor, math.sqrt, math.max, math.min, math.sin, math.cos, math.abs, math.pi
S.OUT = 0
local rgba = app.pixelColor.rgba
local BAYER = { [0]=0,8,2,10, 12,4,14,6, 3,11,1,9, 15,7,13,5 }

function S.ramp(...)
  local r = {}
  for _, h in ipairs({...}) do
    r[#r+1] = rgba(tonumber(h:sub(2,3),16), tonumber(h:sub(4,5),16), tonumber(h:sub(6,7),16), 255)
  end
  return r
end
S.HOOD = S.ramp("#12101a", "#1e1a29", "#2d2739", "#40384c", "#574d63", "#74697f", "#978c9d")
S.CAPE = S.ramp("#1a0b10", "#301219", "#4b1d22", "#6b2c2b", "#8b4235", "#ab6046", "#c78462")
S.COAT = S.ramp("#140e0d", "#241813", "#38281e", "#50392a", "#6c503a", "#8b6c4e", "#ab8e69")
S.STEEL = S.ramp("#1a1d25", "#2e3440", "#495260", "#6a7583", "#919ba5", "#bbc3c7", "#eef1ec")
S.WOOD = S.ramp("#180e0a", "#2b1911", "#43291b", "#603d27", "#805637", "#a5794e", "#c79f6e")
S.LINEN = S.ramp("#29211c", "#443930", "#645643", "#87775b", "#a99a77", "#c9bc97", "#e6dfbf")
S.BOOT = S.ramp("#0e0b0d", "#1a1517", "#2a2222", "#3d3230", "#554640", "#705e52", "#8c7867")
S.SKIN = S.ramp("#2c1a19", "#4b2d26", "#6e4536", "#94644b", "#b88566", "#d6a986")
S.BONE = S.ramp("#262019", "#453b2d", "#6a5d46", "#928464", "#b8aa84", "#d8cda8", "#f0e9cd")
S.GOLD = S.ramp("#2d1a0c", "#553213", "#84551d", "#b57f2c", "#dcaa45", "#f4d376", "#fdf0b6")
S.BLOOD = S.ramp("#1f070b", "#3f0d13", "#66161b", "#932524", "#c0402f", "#e36a4a", "#f7a47c")
S.IRON = S.ramp("#121318", "#1e2128", "#2f343d", "#454c56", "#626a73", "#858c91", "#abb0b0")
S.SHELL = S.ramp("#0f0b0e", "#1d1618", "#302525", "#473735", "#634e47", "#85705f", "#a9957c")
S.REDSHELL = S.ramp("#14070c", "#270d13", "#41151b", "#5f2123", "#82342c", "#a8523c", "#cc7c56")
S.FIRE = S.ramp("#c2491f", "#e8782a", "#f7a83c", "#fdd467", "#fff3b8")
S.DARK = S.ramp("#050407", "#08070b", "#0c0a10")

function S.canvas(w, h, ox, oy)
  local C = { w = w, h = h, ox = ox or 0, oy = oy or 0, R = {}, X = {}, Y = {}, Z = {}, B = {}, E = {}, L = {} }
  local part, order
  function C:begin() part, order = {}, {} end
  function C:add(x, y, nx, ny, nz, b)
    x, y = floor(x + self.ox), floor(y + self.oy)
    if x < 0 or y < 0 or x >= w or y >= h or (self.clip and y > self.clip) then return end
    local k = y * w + x
    if not part[k] then order[#order+1] = k end
    part[k] = { nx, ny, nz, b or 0 }
  end
  function C:finish(ramp, o)
    o = o or {}
    if not o.flat then -- soft shadow on whatever lies under the edge
      local s = {}
      for _, k in ipairs(order) do
        for _, d in ipairs({ {1, .13}, {w, .2}, {w+1, .13}, {-1, .1}, {-w, .06}, {2*w, .1} }) do
          local q = k + d[1]
          if not part[q] and self.R[q] and not self.E[q] then s[q] = max(s[q] or 0, d[2]) end
        end
      end
      for q, v in pairs(s) do self.B[q] = self.B[q] - v * (o.shadow or 1) end
    end
    for _, k in ipairs(order) do
      local p = part[k]
      self.R[k], self.X[k], self.Y[k], self.Z[k], self.B[k], self.E[k] = ramp, p[1], p[2], p[3], p[4] + (o.bias or 0), o.glow
      self.L[k] = o.lit
    end
  end
  -- Round limb. o.tex(t, side) returns extra brightness.
  function C:limb(x0, y0, x1, y1, r0, r1, ramp, o)
    self:begin()
    local dx, dy = x1-x0, y1-y0
    local len = max(1e-4, dx*dx + dy*dy)
    local r = max(r0, r1) + 1
    local tex = o and o.tex
    for y = floor(min(y0,y1)-r), floor(max(y0,y1)+r) do for x = floor(min(x0,x1)-r), floor(max(x0,x1)+r) do
      local px, py = x + .5 - x0, y + .5 - y0
      local t = max(0, min(1, (px*dx + py*dy) / len))
      local ex, ey, rr = px - dx*t, py - dy*t, r0 + (r1-r0)*t
      local d2 = (ex*ex + ey*ey) / (rr*rr)
      if d2 <= 1 then self:add(x, y, ex/rr, ey/rr, sqrt(1-d2), tex and tex(t, (ex*dy - ey*dx) / (rr * sqrt(len))) or 0) end
    end end
    self:finish(ramp, o)
  end
  function C:ball(cx, cy, rx, ry, ramp, o)
    self:begin()
    local tex, rot = o and o.tex, o and o.rot or 0
    local c, s, R = cos(rot), sin(rot), max(rx, ry) + 1
    for y = floor(cy-R), floor(cy+R) do for x = floor(cx-R), floor(cx+R) do
      local px, py = x+.5-cx, y+.5-cy
      local u, v = (px*c + py*s)/rx, (-px*s + py*c)/ry
      local d2 = u*u + v*v
      if d2 <= 1 then self:add(x, y, u*c - v*s, u*s + v*c, sqrt(1-d2), tex and tex(u, v) or 0) end
    end end
    self:finish(ramp, o)
  end
  -- Cloth or body along a curve. pts = {x, y, half width}. o.fold = {count, strength, phase},
  -- o.tear = ragged length at the end, o.curve = how round it is.
  function C:loft(pts, ramp, o)
    o = o or {}
    self:begin()
    local n = #pts - 1
    local fold, tear, curve = o.fold, o.tear or 0, o.curve or .85
    local function at(v, i)
      local f = max(0, min(n - 1e-6, v * n)); local a = floor(f); f = f - a
      local p0, p1, p2, p3 = pts[max(1,a)][i], pts[a+1][i], pts[a+2][i], pts[min(n+1,a+3)][i]
      return .5 * (2*p1 + (p2-p0)*f + (2*p0-5*p1+4*p2-p3)*f*f + (3*p1-p0-3*p2+p3)*f*f*f)
    end
    local len = 0
    for i = 1, n do len = len + sqrt((pts[i+1][1]-pts[i][1])^2 + (pts[i+1][2]-pts[i][2])^2) end
    local steps = math.ceil(len * 2.4)
    for i = 0, steps do
      local v = i / steps
      local x, y, hw = at(v, 1), at(v, 2), max(.3, at(v, 3))
      local tx, ty = at(min(1, v+.02), 1) - at(max(0, v-.02), 1), at(min(1, v+.02), 2) - at(max(0, v-.02), 2)
      local tl = max(1e-4, sqrt(tx*tx + ty*ty)); tx, ty = tx/tl, ty/tl
      local px, py = -ty, tx -- across
      local m = math.ceil(hw * 2.6)
      for j = -m, m do
        local u = j / m
        local stop = 1
        if tear > 0 then stop = 1 - tear * (.5 + .5*sin(u*7.3 + 1.7) * cos(u*13.1 + (o.seed or 0))) end
        if v <= stop then
          local a, b = u * curve, 0
          if fold then
            local w = sin(u * fold[1] * pi + fold[3] + v * 2.2) * min(1, v * 2.5 + .2)
            a = max(-.95, min(.95, a * .7 + w * fold[2])); b = -abs(w) * .05 + w * .04
          end
          if o.tex then b = b + o.tex(u, v) end
          self:add(x + px*u*hw, y + py*u*hw, px*a + tx*(o.tilt or 0), py*a + ty*(o.tilt or 0), sqrt(max(.05, 1 - a*a)), b)
        end
      end
    end
    self:finish(ramp, o)
  end
  -- Flat piece in weapon space: f along the angle, s across. shape(f) returns s range, nor(f, s01) the bevel.
  function C:blade(gx, gy, a, f0, f1, shape, nor, ramp, o)
    self:begin()
    local dx, dy = cos(a), sin(a)
    for i = 0, math.ceil((f1-f0) * 2.4) do
      local f = min(f1, f0 + i / 2.4)
      local s0, s1 = shape(f)
      if s0 then
        for j = 0, math.ceil((s1-s0) * 2.4) do
          local s = min(s1, s0 + j / 2.4)
          local k = s1 > s0 and (s-s0)/(s1-s0) or .5
          local n, b = nor(f, k, s)
          self:add(gx + dx*f - dy*s, gy + dy*f + dx*s, -dy*n, dx*n, sqrt(max(.05, 1-n*n)), b)
        end
      end
    end
    self:finish(ramp, o)
  end
  function C:dot(x, y, ramp, o) self:begin(); self:add(x, y, 0, 0, 1, 0); self:finish(ramp, o or { flat = true }) end
  function C:rows(x, y, rows, legend)
    for j, r in ipairs(rows) do for i = 1, #r do
      local c = legend[r:sub(i,i)]
      if c then self:dot(x+i-1, y+j-1, c[1], { flat = true, glow = c[2], bias = c[3] }) end
    end end
  end
  -- Paint lamps into the brightness. Each light is { x, y, radius, power }.
  function C:bake(lights)
    for _, q in ipairs(lights) do
      local lx, ly, r, power = q[1] + self.ox, q[2] + self.oy, q[3], q[4]
      for y = max(0, floor(ly-r)), min(h-1, floor(ly+r)) do for x = max(0, floor(lx-r)), min(w-1, floor(lx+r)) do
        local k = y*w + x
        if self.R[k] and not self.E[k] then
          local dx, dy = lx-x, ly-y; local d = sqrt(dx*dx + dy*dy)
          if d < r then
            local l = sqrt(d*d + 260); local facing = max(0, (self.X[k]*dx + self.Y[k]*dy + self.Z[k]*16)/l)
            self.B[k] = self.B[k] + power * (1-d/r)^1.7 * (.3 + .8*facing)
          end
        end
      end end
    end
  end
  -- Shade into two images at (px, py). o.lit is a third one for windows and fire.
  function C:render(img, nor, px, py, o)
    o = o or {}
    local out = {}
    for k, r in pairs(self.R) do
      local nx, ny, nz = self.X[k], self.Y[k], self.Z[k]
      local x, y = k % w, k // w
      local n, c = #r, nil
      if self.E[k] then
        c = r[max(1, min(n, floor(self.E[k] * n + .999)))]
        if o.lit and self.L[k] then o.lit:drawPixel(px+x, py+y, c) end
      else
        local key = max(0, nx*-.52 + ny*-.68 + nz*.52)
        local rim = max(0, nx*.85 + ny*-.35 + nz*.05)
        local v = .1 + key*.72 + rim*rim*.16 + self.B[k]
        v = v * n + (BAYER[(y%4)*4 + x%4] / 16 - .5) * (o.dither or .35)
        c = r[max(1, min(n, floor(v) + 1))]
      end
      img:drawPixel(px+x, py+y, c)
      nor:drawPixel(px+x, py+y, rgba(floor((nx*.5+.5)*255), floor((-ny*.5+.5)*255), floor((nz*.5+.5)*255), 255))
      if not o.noline and not self.E[k] then
        for _, d in ipairs({ -1, 1, -w, w }) do
          local q = k + d
          if not self.R[q] and not out[q] and not (d == -1 and x == 0) and not (d == 1 and x == w-1) and q >= 0 and q < w*h then
            out[q] = true
            img:drawPixel(px + q%w, py + q//w, rgba(11, 9, 14, 255))
            nor:drawPixel(px + q%w, py + q//w, rgba(floor((nx*.5+.5)*255), floor((-ny*.5+.5)*255), floor((nz*.5+.5)*255), 255))
          end
        end
      end
    end
  end
  return C
end

function S.joint(ax, ay, bx, by, l1, l2, side)
  local dx, dy = bx-ax, by-ay
  local d = max(.01, min(sqrt(dx*dx+dy*dy), l1+l2-.01))
  local a = (l1*l1 - l2*l2 + d*d) / (2*d)
  local h = sqrt(max(0, l1*l1 - a*a)) * side
  local ux, uy = dx/d, dy/d
  return ax + ux*a - uy*h, ay + uy*a + ux*h
end

-- The same drawing calls, K times bigger. Used for Elites.
function S.scaled(C, K)
  if K == 1 then return C end
  local Q = {}
  function Q:limb(a, b, c, d, r, s, ramp, o) C:limb(a*K, b*K, c*K, d*K, r*K, s*K, ramp, o) end
  function Q:ball(x, y, a, b, ramp, o) C:ball(x*K, y*K, a*K, b*K, ramp, o) end
  function Q:loft(pts, ramp, o) local t = {}; for i, p in ipairs(pts) do t[i] = { p[1]*K, p[2]*K, p[3]*K } end; C:loft(t, ramp, o) end
  function Q:blade(x, y, a, f0, f1, shape, nor, ramp, o)
    C:blade(x*K, y*K, a, f0*K, f1*K, function(f) local p, q = shape(f/K); if p then return p*K, q*K end end, function(f, k, s) return nor(f/K, k, s/K) end, ramp, o)
  end
  function Q:dot(x, y, ramp, o) for i = 0, math.ceil(K)-1 do for j = 0, math.ceil(K)-1 do C:dot(floor(x*K)+i, floor(y*K)+j, ramp, o) end end end
  return Q
end
-- The bright trail of a swing, angles in degrees.
function S.smear(C, x, y, R, d0, d1, glow, ramp)
  local a0, a1 = math.rad(d0), math.rad(d1)
  C:begin()
  local n = math.ceil(R * abs(a1-a0) * 2.4)
  for i = 0, n do
    local k = i/n; local a = a0 + (a1-a0)*k; local band = R*(.05 + .36*k^1.3)
    for j = 0, math.ceil(band*2) do local r = R - j/2
      if j/(band*2) + S.hash(floor(r), floor(k*18), 3)*.18*(1-k) < k*1.15 + .1 then C:add(x + cos(a)*r, y + sin(a)*r, 0, 0, 1, 0) end end
  end
  C:finish(ramp or S.ramp("#8b97a3", "#b9c4c8", "#eef4ee"), { flat = true, glow = glow or .9 })
end
function S.ease(k) return k*k*(3-2*k) end
-- Poses between keys: list of {time, pose, "in"|"out"}. A pose is a table of numbers.
function S.keys(list, t)
  for i = 1, #list-1 do local a, b = list[i], list[i+1]
    if t <= b[1] then
      local k = (t-a[1])/(b[1]-a[1])
      if b[3] == "in" then k = k*k elseif b[3] == "out" then k = 1-(1-k)*(1-k) else k = S.ease(k) end
      local p = {}; for f, v in pairs(a[2]) do p[f] = v + ((b[2][f] or v)-v)*k end; return p
    end
  end
  local p = {}; for f, v in pairs(list[#list][2]) do p[f] = v end; return p
end

-- Smooth value noise, 0 to 1.
local function h2(x, y, s) local n = (x*374761393 + y*668265263 + s*1442695041) & 0x7fffffff; n = ((n ~ (n >> 13)) * 1274126177) & 0x7fffffff; return ((n ~ (n >> 16)) & 0xffff) / 65535 end
S.hash = h2
function S.noise(x, y, s)
  local xi, yi = floor(x), floor(y); local fx, fy = x-xi, y-yi
  fx, fy = fx*fx*(3-2*fx), fy*fy*(3-2*fy)
  local a, b, c, d = h2(xi,yi,s), h2(xi+1,yi,s), h2(xi,yi+1,s), h2(xi+1,yi+1,s)
  return a + (b-a)*fx + (c-a)*fy + (a-b-c+d)*fx*fy
end
function S.fbm(x, y, s, n)
  local v, a, t = 0, .5, 0
  for i = 1, n do v = v + a*S.noise(x, y, s+i); t = t + a; a = a*.5; x, y = x*2.03, y*2.03 end
  return v / t
end

-- A grid sheet of frames: the .aseprite source keeps each frame, the game gets two PNGs.
function S.sheet(root, name, w, h, count, cols, ox, oy, draw, o)
  local rows = math.ceil(count / cols)
  local img, nor = Image(w*cols, h*rows, ColorMode.RGB), Image(w*cols, h*rows, ColorMode.RGB)
  local spr = Sprite(w, h)
  spr.layers[1].name = "art"
  local nl = spr:newLayer(); nl.name = "normals"; nl.isVisible = false
  for i = 1, count do
    if i > 1 then spr:newEmptyFrame() end
    local C = S.canvas(w, h, ox, oy)
    draw(C, i - 1)
    local a, b = Image(w, h, ColorMode.RGB), Image(w, h, ColorMode.RGB)
    C:render(a, b, 0, 0, o)
    spr:newCel(spr.layers[1], i, a, Point(0,0)); spr:newCel(nl, i, b, Point(0,0))
    img:drawImage(a, Point((i-1)%cols*w, (i-1)//cols*h)); nor:drawImage(b, Point((i-1)%cols*w, (i-1)//cols*h))
  end
  for _, t in ipairs(o and o.tags or {}) do local g = spr:newTag(t[2]+1, t[3]+1); g.name = t[1] end
  spr:saveAs(root .. "/art/src/" .. name .. ".aseprite")
  img:saveAs(root .. "/assets/sprites/" .. name .. ".png"); nor:saveAs(root .. "/assets/sprites/" .. name .. "_n.png")
end
return S
