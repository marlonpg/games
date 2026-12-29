-- Arruma Aí pixel-art toolkit (runs inside Aseprite).
-- Every pixel stores a RAMP + a float shade LEVEL (1 = darkest, 7 = lightest).
-- Lighting only moves levels, so any light keeps the palette cohesive.
-- Isometric 2:1 projection:  x = cx + (a - b)   y = cy + (a + b)/2 - z
--   a runs right-down along the right wall, b runs left-down along the left wall.
local L = {}
L.ROOT = ROOT or "C:/Users/gamba/Documents/github/games/arruma-ai"

local function hex(s) return tonumber(s:sub(1,2),16), tonumber(s:sub(3,4),16), tonumber(s:sub(5,6),16) end
local function ramp(str) local r = {} for h in str:gmatch("%x+") do local a,b,c = hex(h); r[#r+1] = string.char(a,b,c,255) end return r end
L.ramp = ramp
L.P = {
  wood   = ramp"2a1828 472830 6a3a31 8f5436 b6723f d9994f f0c376",
  dark   = ramp"1e1424 32202c 4a2c30 653c36 82503d a36c48 c8925e",
  floor  = ramp"37202e 553036 744437 935c42 b3774c d3985d efc27e",
  wall   = ramp"40344f 5b4a62 7b6473 9c8283 bfa592 dfcaa9 f5e7c4",
  linen  = ramp"4c4666 706a88 9891a3 c2b9b8 e2d8c8 f5ecd8 fffbee",
  blue   = ramp"1b2142 283a62 365784 4c78a4 6e9dbf 9cc2d2 cfe6e2",
  navy   = ramp"15162c 1f2542 2d3a5c 415479 5f7798 8aa0b4 bccbd0",
  red    = ramp"38142a 5e1f33 8d2f39 b8463f d96b4f ec9670 f8c49a",
  leaf   = ramp"12261f 1c3d2c 2d5c35 47803a 6da33f 9cc44f d2e27a",
  tree   = ramp"1c4444 285c4e 3a7a55 58985a 7fb563 abd074 dbe898",
  teal   = ramp"152c38 1e4a50 2d6b66 458c79 6db08f 9fcfae d5ebcb",
  gold   = ramp"4a2830 7c4634 b06c35 dc9c40 f3c55c fbe28e fff6cc",
  rose   = ramp"46203e 74345a a34f6e cb7484 e69c9c f4c3b6 fde6d6",
  violet = ramp"241a40 3b2b60 574482 7863a3 9d8bc0 c2b5d8 e6def0",
  ink    = ramp"15111e 231e2e 363040 504958 746c76 9f969a cdc4bb",
  cloud  = ramp"6f9cc4 8db4d2 aecbdc cbdde2 e6ebe4 f8f5e8 fffdf5",
  sky    = ramp"3f86c6 4f97d0 63a8d9 7cbbe1 9acce7 badcea d9ecec",
  glow   = ramp"8a4b32 c0743a e8a548 f8c964 fde08c fff0b8 fffbe2",
}
L.OUT = string.char(0x1d,0x13,0x22,255)
local P = L.P

local bayer = {[0]=0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5}
local floor,max,min,sqrt,abs,sin,cos = math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos

local seed = 1
function L.seed(s) seed = s end
function L.rnd(a,b) seed = (seed*1103515245 + 12345) & 0x7fffffff; local f = (seed>>8)/0x7fffff; if a then return a + f*(b-a) end return f end
function L.hash(x,y,s) local h = (floor(x)*374761393 + floor(y)*668265263 + (s or 0)*2147483647) & 0xffffffff; h = ((h ~ (h>>13))*1274126177) & 0xffffffff; return ((h ~ (h>>16)) & 0xffff)/65535 end
function L.noise(x,y,s) local xi,yi=floor(x),floor(y); local fx,fy=x-xi,y-yi; fx=fx*fx*(3-2*fx); fy=fy*fy*(3-2*fy)
  local h=L.hash; local a,b,c,d=h(xi,yi,s),h(xi+1,yi,s),h(xi,yi+1,s),h(xi+1,yi+1,s)
  return (a+(b-a)*fx)+((c+(d-c)*fx)-(a+(b-a)*fx))*fy end

local C = {} C.__index = C
L.C = C
function L.new(w,h,cx,cy) return setmetatable({w=w,h=h,cx=cx or 0,cy=cy or 0,m={},l={},o={}},C) end
function C:like() local c=L.new(self.w,self.h,self.cx,self.cy) c.k=self.k return c end
-- optional uniform scale k around the canvas centre: shapes are re-rasterised, never resampled
function C:sx(x) return self.k and self.w/2+(x-self.w/2)*self.k or x end
function C:sy(y) return self.k and self.h/2+(y-self.h/2)*self.k or y end
function C:sset(x,y,r,l) self:set(self:sx(x),self:sy(y),r,l) end
local function rk(c,v) return c.k and floor(v*c.k+.5) or v end
function C:org() if self.k then return floor(self:sx(self.cx)+.5),floor(self:sy(self.cy)+.5) end return self.cx,self.cy end
function C:set(x,y,r,l) x=floor(x) y=floor(y) if x<0 or y<0 or x>=self.w or y>=self.h then return end
  local i=y*self.w+x; self.m[i]=r; self.l[i]=l or 4; self.o[i]=nil end
function C:has(x,y) if x<0 or y<0 or x>=self.w or y>=self.h then return false end return self.m[y*self.w+x]~=nil or self.o[y*self.w+x]~=nil end
function C:clr(x,y) if x<0 or y<0 or x>=self.w or y>=self.h then return end local i=floor(y)*self.w+floor(x); self.m[i]=nil self.o[i]=nil end
function C:out(x,y) x=floor(x) y=floor(y) if x<0 or y<0 or x>=self.w or y>=self.h then return end local i=y*self.w+x; self.m[i]=P.ink; self.l[i]=1; self.o[i]=L.OUT end
function C:add(x,y,d) x=floor(x) y=floor(y) if x<0 or y<0 or x>=self.w or y>=self.h then return end local i=y*self.w+x; if self.l[i] then self.l[i]=self.l[i]+d end end
-- f may be: number level, or function(u,v,x,y) -> level [,ramp]; return nil level to skip
local function put(c,x,y,r,f,u,v) if type(f)=="function" then local l,rr=f(u,v,x,y); if l then c:set(x,y,rr or r,l) end else c:set(x,y,r,f) end end

-- plane faces -------------------------------------------------------------
function C:R(a0,a1,b,z0,z1,r,f) -- plane parallel to the right wall (b const)
  local cx,cy=self:org(); local k=self.k or 1; a0,a1,b,z0,z1=rk(self,a0),rk(self,a1),rk(self,b),rk(self,z0),rk(self,z1)
  for x=floor(cx+a0-b), floor(cx+a1-b)-1 do local a=x-cx+b; local base=cy+floor((a+b)/2)
    for z=z0,z1-1 do put(self,x,base-z-1,r,f,(a-a0)/k,(z-z0)/k) end end end
function C:Lf(b0,b1,a,z0,z1,r,f) -- plane parallel to the left wall (a const)
  local cx,cy=self:org(); local k=self.k or 1; b0,b1,a,z0,z1=rk(self,b0),rk(self,b1),rk(self,a),rk(self,z0),rk(self,z1)
  for x=floor(cx+a-b1), floor(cx+a-b0)-1 do local b=cx+a-x-1; local base=cy+floor((a+b)/2)
    for z=z0,z1-1 do put(self,x,base-z-1,r,f,(b-b0)/k,(z-z0)/k) end end end
function C:T(a0,a1,b0,b1,z,r,f)
  local cx,cy=self:org(); local k=self.k or 1; a0,a1,b0,b1,z=rk(self,a0),rk(self,a1),rk(self,b0),rk(self,b1),rk(self,z)
  local x0,x1=floor(cx+a0-b1),floor(cx+a1-b0); local y0,y1=floor(cy+(a0+b0)/2-z),floor(cy+(a1+b1)/2-z)
  for y=max(0,y0-1),min(self.h-1,y1) do for x=max(0,x0),min(self.w-1,x1) do local p=x+.5-cx; local q=2*(y+.5+z-cy)
    local a,b=(p+q)/2,(q-p)/2; if a>=a0 and a<a1 and b>=b0 and b<b1 then put(self,x,y,r,f,(a-a0)/k,(b-b0)/k) end end end end
function C:edgeA(a0,a1,b,z,d) local cx,cy=self:org(); a0,a1,b,z=rk(self,a0),rk(self,a1),rk(self,b),rk(self,z); for a=a0,a1-1 do self:add(cx+a-b,cy+floor((a+b)/2)-z,d) end end
function C:edgeB(b0,b1,a,z,d) local cx,cy=self:org(); b0,b1,a,z=rk(self,b0),rk(self,b1),rk(self,a),rk(self,z); for b=b0,b1-1 do self:add(cx+a-b-1,cy+floor((a+b)/2)-z,d) end end
-- box: lt/ll/lr are levels or shaders for top, left-lower face (b=b1), right-lower face (a=a1)
function C:box(a0,a1,b0,b1,z0,z1,r,lt,ll,lr,noedge)
  self:R(a0,a1,b1,z0,z1,r,ll or 3); self:Lf(b0,b1,a1,z0,z1,r,lr or 4); self:T(a0,a1,b0,b1,z1,r,lt or 5)
  if not noedge then
    self:edgeA(a0,a1,b1,z1,1) self:edgeB(b0,b1,a1,z1,1)
  end end
function C:pt(a,b,z) return self.cx+a-b, self.cy+(a+b)/2-(z or 0) end

-- free shapes ---------------------------------------------------------------
function C:poly(p,r,f) -- p = {x,y,x,y,...}
  if self.k then local q={} for i=1,#p,2 do q[i]=self:sx(p[i]) q[i+1]=self:sy(p[i+1]) end p=q end
  local n=#p//2; local y0,y1,x0,x1=1e9,-1e9,1e9,-1e9
  for i=1,n do x0=min(x0,p[2*i-1]) x1=max(x1,p[2*i-1]) y0=min(y0,p[2*i]) y1=max(y1,p[2*i]) end
  for y=floor(y0),floor(y1) do local yc=y+.5; local xs={}
    for i=1,n do local j=i%n+1; local ax,ay,bx,by=p[2*i-1],p[2*i],p[2*j-1],p[2*j]
      if (ay<=yc and by>yc) or (by<=yc and ay>yc) then xs[#xs+1]=ax+(yc-ay)/(by-ay)*(bx-ax) end end
    table.sort(xs)
    for i=1,#xs-1,2 do for x=floor(xs[i]+.5),floor(xs[i+1]-.5) do put(self,x,y,r,f,(x-x0)/max(1,x1-x0),(y-y0)/max(1,y1-y0)) end end end end
-- smooth closed curve through points (Catmull-Rom), filled
function L.curve(p,closed,k) local n=#p//2; local o={}; k=k or 8
  local function g(i) if closed then i=(i-1)%n+1 else i=max(1,min(n,i)) end return p[2*i-1],p[2*i] end
  for i=1,closed and n or n-1 do local x0,y0=g(i-1) local x1,y1=g(i) local x2,y2=g(i+1) local x3,y3=g(i+2)
    for s=0,k-1 do local t=s/k; local t2,t3=t*t,t*t*t
      o[#o+1]=.5*(2*x1+(x2-x0)*t+(2*x0-5*x1+4*x2-x3)*t2+(3*x1-x0-3*x2+x3)*t3)
      o[#o+1]=.5*(2*y1+(y2-y0)*t+(2*y0-5*y1+4*y2-y3)*t2+(3*y1-y0-3*y2+y3)*t3) end end
  if not closed then local x,y=g(n) o[#o+1]=x o[#o+1]=y end
  return o end
function C:shape(p,r,f) self:poly(L.curve(p,true),r,f) end
function C:line(x0,y0,x1,y1,r,l,add) if self.k then x0,y0,x1,y1=self:sx(x0),self:sy(y0),self:sx(x1),self:sy(y1) end x0,y0,x1,y1=floor(x0),floor(y0),floor(x1),floor(y1); local dx,dy=abs(x1-x0),-abs(y1-y0); local sx,sy=x0<x1 and 1 or -1,y0<y1 and 1 or -1; local e=dx+dy
  while true do if add then self:add(x0,y0,l) elseif r=="out" then self:out(x0,y0) else self:set(x0,y0,r,l) end
    if x0==x1 and y0==y1 then break end local e2=2*e; if e2>=dy then e=e+dy x0=x0+sx end if e2<=dx then e=e+dx y0=y0+sy end end end
function C:path(p,r,l,add) local c=L.curve(p,false); local lx,ly
  for i=1,#c,2 do local x,y=floor(c[i]),floor(c[i+1]); if lx then self:line(lx,ly,x,y,r,l,add and l or nil) end lx,ly=x,y end end
-- lit ball/ellipsoid; light from the top-left, banded so it reads as pixel clusters
function C:ball(x0,y0,rx,ry,r,lo,hi,f) lo=lo or 2.5 hi=hi or 5.6
  if self.k then x0,y0,rx,ry=self:sx(x0),self:sy(y0),max(1,rx*self.k),max(1,ry*self.k) end
  for y=floor(y0-ry),floor(y0+ry) do for x=floor(x0-rx),floor(x0+rx) do local u,v=(x+.5-x0)/rx,(y+.5-y0)/ry; local d=u*u+v*v
    if d<=1 then local nz=sqrt(1-d); local t=(-u*.5-v*.65+nz*.57); t=max(0,min(1,(t+.35)/1.3)); local l=lo+(hi-lo)*t
      if f then l=f(u,v,x,y,l) end if l then self:set(x,y,r,l) end end end end end
function C:rows(x,y,rows,leg) if self.k then local w,h=#rows[1]/2,#rows/2; x,y=floor(self:sx(x+w)-w+.5),floor(self:sy(y+h)-h+.5) end for j,row in ipairs(rows) do for i=1,#row do local e=leg[row:sub(i,i)]; if e then
  if e=="out" then self:out(x+i-1,y+j-1) else self:set(x+i-1,y+j-1,e[1],e[2]) end end end end end
-- 1px silhouette outline (outside); inner=true darkens the rim instead
function C:outline() local t={} local w=self.w
  for i in pairs(self.m) do local x,y=i%w,i//w
    if not self:has(x-1,y) and x>0 then t[#t+1]=i-1 end if not self:has(x+1,y) and x<w-1 then t[#t+1]=i+1 end
    if not self:has(x,y-1) and y>0 then t[#t+1]=i-w end if not self:has(x,y+1) and y<self.h-1 then t[#t+1]=i+w end end
  for _,i in ipairs(t) do self.m[i]=P.ink self.l[i]=1 self.o[i]=L.OUT end return self end
-- softly light the top-left rim and shade the bottom-right rim of a silhouette
function C:rim(hi,lo) local w=self.w; local t={}
  for i in pairs(self.m) do local x,y=i%w,i//w; if not self.o[i] then
    if not self:has(x,y-1) or not self:has(x-1,y) then t[i]=hi elseif not self:has(x,y+1) or not self:has(x+1,y) then t[i]=-(lo or hi) end end end
  for i,d in pairs(t) do self.l[i]=self.l[i]+d end return self end
function C:blit(s,dx,dy) dx=dx or 0 dy=dy or 0
  for i,r in pairs(s.m) do local x,y=i%s.w+dx,i//s.w+dy; if x>=0 and y>=0 and x<self.w and y<self.h then local j=y*self.w+x; self.m[j]=r self.l[j]=s.l[i] self.o[j]=s.o[i] end end return self end
-- draw an object on its own canvas, outline it, then stamp it
function C:obj(fn,noout) local s=self:like(); fn(s); if not noout then s:outline() end self:blit(s) return s end
function C:shade(f) local w=self.w; for i,l in pairs(self.l) do if not self.o[i] then local d=f(i%w,i//w); if d and d~=0 then self.l[i]=l+d end end end return self end
-- soft contact shadow on whatever is already drawn (floor-space ellipse)
function C:shadow(x0,y0,rx,ry,d) for y=floor(y0-ry),floor(y0+ry) do for x=floor(x0-rx),floor(x0+rx) do local u,v=(x+.5-x0)/rx,(y+.5-y0)/ry; local q=u*u+v*v; if q<1 then self:add(x,y,-(d or 1.6)*(q<.55 and 1 or .55)) end end end end
function C:shadowT(a0,a1,b0,b1,z,d) self:T(a0,a1,b0,b1,z,nil,function(u,v,x,y) self:add(x,y,-(d or 1.5)) end) end

-- grade(x,y,threshold) may return a tint {r,g,b}; tints are discrete so the palette stays small
local tcache={}
local function tinted(c,t) local m=tcache[t]; if not m then m={} tcache[t]=m end local o=m[c]; if not o then local a,b,d=c:byte(1,3); o=string.char(min(255,floor(a*t[1])),min(255,floor(b*t[2])),min(255,floor(d*t[3])),255) m[c]=o end return o end
function C:image(dither,light,grade) local w,h=self.w,self.h; local t={}; local em="\0\0\0\0"; dither=dither or .3
  for i=0,w*h-1 do local r=self.m[i]; if not r then t[i+1]=em elseif self.o[i] then t[i+1]=self.o[i] if grade then t[i+1]=tinted(self.o[i],grade(i%w,i//w,.5)) end else
    local x,y=i%w,i//w; local l=self.l[i]; if light then l=l+light(x,y,l) end
    l=floor(l+.5+(bayer[(y%4)*4+x%4]/16-.47)*dither); local col=r[l<1 and 1 or l>#r and #r or l]; if grade then local g=grade(x,y,bayer[(y%4)*4+x%4]/16,r); if g then col=tinted(col,g) end end t[i+1]=col end end
  local im=Image(w,h,ColorMode.RGB); im.bytes=table.concat(t); return im end

-- foliage -------------------------------------------------------------------
local LEAVES={
 {"..#..",".###.","#####","####.",".##.."},{".##..","####.","#####",".###.","..#.."},{"##...","####.",".####","..##."},{"...##",".####","####.",".##.."},{".#.","###","###",".#."}}
function C:leafAt(x,y,r,l,k) local s=LEAVES[k or floor(L.rnd()*#LEAVES)+1]
  for j,row in ipairs(s) do for i=1,#row do if row:sub(i,i)=="#" then self:set(x+i-3,y+j-3,r,l+((i+j<=4) and .9 or (i+j>=8 and -.9 or 0))) end end end end
function C:vine(x,y,len,spread,r,lo,hi) local px=x; for i=0,len do local t=i/len; px=px+L.rnd(-.7,.7); self:set(px,y+i,r,2)
  if i%3==0 then local s=(i//3)%2==0 and -1 or 1; local k=spread*(1-t*.55); self:leafAt(px+s*L.rnd(1.5,k),y+i+L.rnd(-1,2),r,lo+(hi-lo)*L.rnd()) end end end
function C:bush(x0,y0,rx,ry,n,r,lo,hi) for i=1,n do local a=L.rnd(0,6.283); local d=sqrt(L.rnd()); local u,v=cos(a)*d,sin(a)*d
  local t=i/n; self:leafAt(x0+u*rx,y0+v*ry,r,lo+(hi-lo)*max(0,min(1,(t*.65+(-v*.5-u*.3+.5)*.45)))) end end

-- files -----------------------------------------------------------------------
function L.save(name,w,h,layers,png,frames)
  local s=Sprite(w,h,ColorMode.RGB); local first=s.layers[1]
  frames=frames or 1; for i=2,frames do s:newEmptyFrame() end
  for _,ly in ipairs(layers) do local l=s:newLayer(); l.name=ly[1]; if ly.opacity then l.opacity=ly.opacity end
    if type(ly[2])=="table" then for f,im in ipairs(ly[2]) do s:newCel(l,s.frames[f],im,Point(0,0)) end else s:newCel(l,s.frames[1],ly[2],Point(0,0)) end end
  s:deleteLayer(first); s:saveAs(L.ROOT.."/art/aseprite/"..name..".aseprite")
  if png then if frames>1 then local sh=Image(w*frames,h,ColorMode.RGB); for f=1,frames do sh:drawSprite(s,f,Point((f-1)*w,0)) end sh:saveAs(L.ROOT.."/"..png)
    else s:saveCopyAs(L.ROOT.."/"..png) end end
  s:close() end
return L
