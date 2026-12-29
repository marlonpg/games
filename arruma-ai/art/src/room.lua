-- Bedroom scenario: outside view, clouds, room (messy light / tidy light), front foliage
local L = dofile((ROOT or "C:/Users/gamba/Documents/github/games/arruma-ai").."/art/src/lib.lua")
local P,rnd,noise,hash = L.P,L.rnd,L.noise,L.hash
local W,H,CX,CY = 360,640,168,262
local floor,sin,cos,abs,max,min = math.floor,math.sin,math.cos,math.abs,math.max,math.min
L.seed(77)
local R = L.new(W,H,CX,CY)
-- One light patch per time of day: KA/KB = slant of the light entering the window
local TIMES = {"morning","afternoon","evening","night"}
local SLANT = {morning={-.30,1.15},afternoon={.22,1.02},evening={.62,1.3},night={.05,.9}}
local suns = {} for _,t in ipairs(TIMES) do suns[t]={} end
local function nosun(i) for _,t in ipairs(TIMES) do suns[t][i]=nil end end
-- window opening on the right wall
local WA0,WA1,WZ0,WZ1 = 54,180,80,192
local MA = {54,96,138,180}; local MZ = {80,150,192}
local function inpane(a,z) if a<WA0+3 or a>WA1-3 or z<WZ0+3 or z>WZ1-3 then return false end
  for _,m in ipairs(MA) do if abs(a-m)<3.5 then return false end end
  for _,m in ipairs(MZ) do if abs(z-m)<3 then return false end end return true end
local function sunT(a0,a1,b0,b1,z) for _,n in ipairs(TIMES) do local KA,KB,sun=SLANT[n][1],SLANT[n][2],suns[n]; local t=L.new(W,H,CX,CY)
  t:T(a0,a1,b0,b1,z,nil,function(u,v,x,y) local a,b=a0+u,b0+v; sun[y*W+x]=inpane(a-KA*b/KB,z+b/KB) and 1 or nil end) end end
local function place(fn,noout) local s=R:obj(fn,noout); for i in pairs(s.m) do nosun(i) end return s end

-- walls ------------------------------------------------------------------
local function plaster(base,s) return function(u,v,x,y) local n=noise(x/19,y/15,s)*1.0+noise(x/6,y/5,s+1)*.45-.7
  local crack = noise(x/9,y/22,s+5); if crack>.86 then n=n-.8 end return base+n - max(0,(v-150)/90) end end
R:Lf(0,190,0,0,360,P.wall,plaster(4.2,3))
R:R(0,200,0,0,360,P.wall,plaster(3.3,9))
-- wainscot (lower wood panels)
local function wains(l) return function(u,v) local k=u%15; if v>47 then return l+1.3 end if v>44 then return l-1.2 end return l+(k<1 and -1.3 or k<2 and .8 or 0)+noise(u/3,v/26,4)*.8-.4 end end
R:Lf(0,190,0,0,50,P.wood,wains(3.9)); R:R(0,200,0,0,50,P.wood,wains(3.0))
-- timber beams
local function grain(l,s) return function(u,v,x,y) return l+(noise(u/14,v/1.7,s)-.5)*1.7 end end
local function beamL(b0,b1,z0,z1,l) place(function(c) c:box(0,5,b0,b1,z0,z1,P.dark,grain(l+1.6,1),l-1,grain(l+.5,2)) end) end
local function beamR(a0,a1,z0,z1,l) place(function(c) c:box(a0,a1,0,5,z0,z1,P.dark,grain(l+1.6,3),grain(l-.3,4),l) end) end
beamL(5,190,212,226,4) beamR(0,200,212,226,4)
beamL(5,190,290,304,3.4) beamR(0,200,290,304,3.4)
for _,b in ipairs{62,136} do beamL(b,b+10,226,290,3.6) end
for _,a in ipairs{58,128} do beamR(a,a+10,226,290,3.6) end
beamL(0,8,50,212,3.8)
beamL(140,150,50,212,4)

-- window -------------------------------------------------------------------
place(function(c) c:R(WA0-7,WA1+7,0,WZ0-7,WZ1+8,P.wood,grain(4,7)) end)
for x=floor(CX+WA0),floor(CX+WA1) do local a=x-CX; for z=WZ0,WZ1 do if inpane(a,z) then R:clr(x,CY+floor(a/2)-z-1) end end end
-- light on mullion edges
for _,m in ipairs(MA) do for z=WZ0,WZ1 do R:add(CX+m-3,CY+floor((m-3)/2)-z,1.3) R:add(CX+m+3,CY+floor((m+3)/2)-z,-1) end end
for _,m in ipairs(MZ) do for a=WA0,WA1 do R:add(CX+a,CY+floor(a/2)-m-3,1.6) end end
-- curtains (soft linen, gathered)
local function curtain(a0,a1,s,z0) place(function(c) c:R(a0,a1,3,z0 or 66,204,P.linen,function(u,v,x,y)
    local w=(a1-a0); local gather=1-.30*math.exp(-((v-44)/20)^2); local uu=s>0 and u or w-u; if uu>w*gather then return nil end
    local f=sin(uu/gather*.75+sin(v/30)*.7)*1.25; if v<3 then f=f-1 end if v>41 and v<47 then return 4.5+f*.5,P.gold end return 4.9+f end) end) end
curtain(44,67,1) curtain(168,191,-1,80)
place(function(c) c:box(38,200,4,7,204,208,P.wood,6,4,5) end)
-- sill
place(function(c) c:box(WA0-10,WA1+10,0,11,71,78,P.wood,grain(5.9,8),grain(3.8,9),4) end)

-- posters: original little artworks -------------------------------------------
place(function(c) c:R(10,43,0,120,172,P.linen,5) ; c:R(13,40,0,123,169,P.navy,function(u,v,x,y) -- moon & paper boat
  local d=(u-18)^2+(v-32)^2; if d<52 then return d<30 and 6.5 or 6,P.gold end
  if v<13 then return 3.4+((floor(v/2)+floor((u+v)/6))%2)*.9,P.teal end
  if hash(u,v,3)>.965 then return 7,P.linen end return 2.5+(46-v)/22 end)
  c:rows(CX+20,CY+13-140,{"...a...","..aab..",".aaabb.","ccccccc",".ccccc."},{a={P.linen,7},b={P.linen,5},c={P.red,5}}) end)
place(function(c) c:R(14,38,0,82,112,P.gold,5) ; c:R(16,36,0,84,110,P.teal,function(u,v) -- hill & lone tree
  if v<7+sin(u/4)*3 then return 5,P.leaf end if (u-10)^2+(v-15)^2<34 then return 4+(v-12)/5,P.leaf end if abs(u-10)<1 and v<12 then return 2,P.wood end return 6.4,P.sky end) end)

-- left wall shelves -------------------------------------------------------------
local cols={P.red,P.blue,P.teal,P.gold,P.linen,P.rose,P.navy,P.violet,P.leaf}
local function books(c,b0,b1,z,maxh) local b=b0; local k=0; while b<b1-3 do local w=floor(rnd(4,8)); if b+w>b1 then w=b1-b end local h=floor(rnd(maxh*.68,maxh)); local r=cols[floor(rnd()*#cols)+1]
  c:box(2,11,b,b+w,z,z+h,r,5.5,3,function(u,v) if v>h*.70 and v<h*.70+2 and w>4 then return 6 end if v==3 then return 5 end return (u<1 and 5 or u>=w-1 and 2.6 or 4)+0 end); b=b+w; k=k+1 end end
local function shelf(b0,b1,z) R:shade(function(x,y) return 0 end)
  R:Lf(b0-2,b1+4,0,z-17,z-5,nil,function(u,v,x,y) R:add(x,y,-1.1) end)
  for _,b in ipairs{b0+10,b1-14} do place(function(c) c:box(0,9,b,b+4,z-14,z-4,P.dark,4,3,4) end) end
  place(function(c) c:box(0,17,b0,b1,z-4,z,P.wood,grain(5.6,11),3,grain(4.2,12)) end) end
shelf(24,132,158) shelf(34,126,108)
place(function(c) books(c,26,62,158,27) end)
place(function(c) books(c,106,130,158,25) end)
place(function(c) books(c,84,124,108,25) end)
place(function(c) books(c,36,50,108,24) end)
-- shelf ornaments: globe, jar of marbles, little house, camera-less clutter
place(function(c) local x,y=c:pt(9,96,158); c:ball(x,y-13,9,9,P.sky,3,6,function(u,v,xx,yy,l) if noise(xx/4,yy/3.5,31)>.55 then return nil end return l end)
  c:ball(x,y-13,9,9,P.leaf,3,6,function(u,v,xx,yy,l) if noise(xx/4,yy/3.5,31)>.55 then return l end return nil end) end)
place(function(c) local x,y=c:pt(9,96,158); c:rows(x-5,y-4,{"....a....","....a....","..aabbb..",".aabbbbb."},{a={P.gold,5},b={P.gold,4}}) end)
place(function(c) c:box(3,14,60,74,108,120,P.linen,5,4,function(u,v) if (u>3 and u<7 and v>3 and v<8) then return 6,P.gold end return 5.4 end)
  local x,y=c:pt(14,74,120) local x2,y2=c:pt(14,60,120); local x3,y3=c:pt(3,60,120) c:poly({x-2,y+1,x2+2,y2+1,x3+2,y3-6,x-1+4,y-14},P.red,function(u,v) return 4.6-(v>.8 and 1 or 0)+((floor(u*8+v*3)%2)*.5) end) end)
place(function(c) local x,y=c:pt(9,80,158); c:poly({x-6,y-13,x+6,y-13,x+6,y+1,x-6,y+1},P.teal,function(u) return u<.25 and 6.4 or u>.8 and 4 or 5.2 end); for i=1,16 do c:ball(x-4+rnd(0,8),y-1-rnd(0,8),1.6,1.6,cols[floor(rnd()*#cols)+1],5,7) end c:poly({x-5,y-16,x+5,y-16,x+5,y-13,x-5,y-13},P.wood,5) end)
-- potted trailing plants on the top shelf
local function pot(c,x,y,r) c:poly({x-8,y-12,x+8,y-12,x+6,y+1,x-6,y+1},r,function(u,v) return (u<.3 and 5.6 or u>.75 and 3.2 or 4.5)-(v<.22 and -.7 or 0)-(v>.22 and v<.34 and 1 or 0) end) end
place(function(c) local x,y=c:pt(9,70,158); pot(c,x,y,P.red) end)
place(function(c) local x,y=c:pt(11,70,158); c:bush(x,y-18,17,10,70,P.leaf,2.2,6) for i=1,5 do c:vine(x-14+i*5,y-14,20+floor(rnd(8,38)),6,P.leaf,3,6) end end)
place(function(c) local x,y=c:pt(9,54,108); pot(c,x,y,P.blue) ; c:bush(x,y-18,10,8,40,P.leaf,3,6.4) end)
-- pinned notes under the shelves & string of paper flags
for _,n in ipairs{{104,70,P.gold},{118,74,P.linen},{88,66,P.rose}} do place(function(c) c:Lf(n[1],n[1]+11,0,n[2],n[2]+13,n[3],function(u,v) if v==11 and u>4 and u<7 then return 3 end if v<9 and v%3==0 and u>1 and u<9 then return 4.4 end return 6 end) end) end

for x=95,160 do local b=CX-x; for z=52,104 do local bb,zz=b-14-(z-52)*.25,z-52; local cu,cz=bb%24,zz%27; if bb>0 and bb<48 and cu>2.5 and cz>2.5 then local y=CY+floor(b/2)-z; if R.m[y*W+x]==P.wall then R:add(x,y,1.1) end end end end
-- small framed sketch on the left wall
place(function(c) c:Lf(12,27,0,70,92,P.wood,4.6) c:Lf(14,25,0,72,90,P.linen,function(u,v) if (u-5)^2+(v-10)^2<13 then return 2.5,P.navy end if v>4 and v<7 and u>2 and u<9 then return 3,P.navy end return 4.8 end) end)
-- floor ---------------------------------------------------------------------------
R:T(0,760,0,760,0,P.floor,function(u,v,x,y) local w=16; local k=floor(v/w); local f=v%w; local len=92; local o=hash(k,3,1)*len; local j=(u+o)%len; local t=hash(k,floor((u+o)/len),8)
  local l=3.7+(t-.5)*.95+(noise(u/16,v/1.5,14)-.5)*1.05; if f<1.05 then l=l-1.7 elseif f<2.1 then l=l+.55 end if j<1.1 then l=l-1.5 end
  if (f>4 and f<5.6 or f>10.5 and f<12) and j>2.5 and j<4.2 then l=l-1 end return l end)
-- skirting shadow
R:T(0,760,0,5,0,nil,function(u,v,x,y) R:add(x,y,-1.6) end) R:T(0,5,0,760,0,nil,function(u,v,x,y) R:add(x,y,-1.6) end)
R:T(5,760,5,20,0,nil,function(u,v,x,y) R:add(x,y,-.7) end)
-- rug: woven, with leaf-green border and tassels
local ra0,ra1,rb0,rb1=126,262,104,234
R:shadowT(ra0+2,ra1+4,rb0+2,rb1+4,0,1.3)
for b=rb0,rb1,3 do R:T(ra1,ra1+6,b,b+1.6,0,P.linen,4.4) R:T(ra0-6,ra0,b,b+1.6,0,P.linen,4.4) end
R:obj(function(c)
  c:T(ra0,ra1,rb0,rb1,0,P.linen,function(u,v,x,y) local w,h=ra1-ra0,rb1-rb0; local e=min(u,v,w-u,h-v); local tex=((floor(u/2)+floor(v/2))%2)*.35+noise(u/7,v/7,21)*.5-.3
    if e<4 then return 3.9+tex,P.teal end if e>8 and e<11 then return 4.3+tex,P.teal end
    if e>=16 and e<18 then return 4.5+tex,P.gold end
    if e>=22 then local cu,cv=abs((u-w/2)%26-13),abs((v-h/2)%26-13); if (cu<1.2 or cv<1.2) and cu+cv<10 then return 4.6+tex,P.gold end end
    return 4.2+tex end) end)
sunT(0,420,0,420,0)

-- bed ---------------------------------------------------------------------------------
R:shadowT(2,86,4,160,0,1.8)
place(function(c) c:box(2,76,4,10,0,66,P.wood,grain(6,31),function(u,v) return 3.7+(u%14<1 and -1.2 or 0)+(noise(u/2,v/18,3)-.5)*1.2 end,5) end)
place(function(c) c:box(4,74,10,148,8,20,P.wood,5,3,grain(4.3,33)) c:box(6,73,10,147,20,33,P.linen,5.6,4,4.6) end)
local bedf=function(u,v,x,y) return 6.0+(noise(u/11,v/7,41)-.5)*2.2 end
place(function(c) c:T(6,73,10,60,34,P.linen,bedf) end,true)
-- pillows
local function pillow(a,b,z,r,s) place(function(c) local x,y=c:pt(a,b,z); c:shape({x-25,y+3,x-16,y-10,x+4,y-17,x+22,y-11,x+27,y,x+16,y+10,x-4,y+16,x-20,y+12},r,function(u,v,xx,yy) return 6.6-v*2.3-(u>.75 and .6 or 0)+(noise(xx/5,yy/4,s)-.5)*1.6 end) end) end
pillow(30,24,44,P.linen,51) pillow(54,27,41,P.rose,52)
-- quilt with fold-over and hanging side
place(function(c)
  c:Lf(50,148,74,0,37,P.blue,function(u,v) local hem=7+sin(u/6.5)*3+sin(u/2.9+1)*1.4; if v<hem then return nil end if v<hem+2.5 then return 5.5,P.gold end
    local f=sin(u/4.3+sin(v/11)*.8); return 2.8+f*.95+v/34 end)
  c:T(2,74,50,148,37,P.blue,function(u,v,x,y) local f=noise(u/13+v/60,v/11,61); local f2=noise(u/5,v/15+u/24,62); local l=3.7+(f-.5)*3.0+(f2-.5)*1.4
    if v<13 then return 6.1+(f-.5)*2.4,P.linen end if v<15 then return 3.2 end
    local cu,cv=u%24,(v-15)%24; if cu<1.2 or cv<1.2 then l=l-.9 end
    local d=abs(cu-12)+abs(cv-12); if d<3 then return l+.8 end return l end) end)
sunT(6,74,10,148,36)
place(function(c)
  c:Lf(112,140,76,0,39,P.red,function(u,v) local hem=3+sin(u/3.1)*2+u*.25; if v<hem or u<sin(v/6)*1.5+1 then return nil end return 3.6+sin(u/2.6+v/16)*1.1+v/40 end)
  c:T(30,76,112,140,39,P.red,function(u,v,x,y) if u<4+sin(v/3)*3 then return nil end return 4.3+(noise(u/9+v/9,v/4,91)-.5)*3 end) end)
-- footboard
place(function(c) c:box(2,78,147,153,0,46,P.wood,grain(6,35),function(u,v) if v>37 or v<6 then return 4.2+(noise(u/14,v/2,6)-.5)*1.3 end if v>35 or v<8 then return 2.4 end return 3.4+(u%12<1 and -1.2 or u%12<2 and .7 or 0)+(noise(u/2,v/18,3)-.5)*1.2 end,5) end)

-- bedside bookcase in the left foreground wall --------------------------------------------
R:shadowT(2,40,158,215,0,1.6)
place(function(c) c:box(0,30,158,220,0,74,P.wood,grain(5.8,36),3,function(u,v) if u<4 or u>58 or v<5 or v>69 or (v>34 and v<39) then return 4.5+(noise(u/9,v/2,6)-.5) end return 1.6 end) end)
place(function(c) local function bk(z,h) local b=163; while b<215 do local w=floor(rnd(4,8)); local hh=floor(rnd(h*.7,h)); local r=cols[floor(rnd()*#cols)+1]; c:Lf(b,b+w,28,z,z+hh,r,function(u,v) if v>hh*.7 and v<hh*.7+2 then return 5.8 end return u<1 and 5 or u>=w-1 and 2.4 or 3.8 end) b=b+w end end bk(39,27) bk(5,26) end,true)
place(function(c) local x,y=c:pt(15,178,74); c:poly({x-6,y-10,x+7,y-10,x+5,y+2,x-4,y+2},P.teal,function(u) return u<.3 and 5.8 or 4 end) c:bush(x,y-20,14,13,64,P.leaf,2.4,6.2) end)

-- desk under the window ---------------------------------------------------------------------
R:shadowT(98,205,0,64,0,1.9)
place(function(c) c:box(104,109,40,45,0,44,P.wood,4,3,4) c:box(100,200,2,6,14,44,P.dark,3,2,3)
  c:box(156,200,6,46,0,44,P.wood,4,function(u,v) local k=v%15; if k<1.5 then return 2 end if u<3 or u>40 then return 3 end if k>7 and k<9.5 and u>17 and u<26 then return 5.5,P.gold end return 3.7+(noise(u/9,v/1.6,6)-.5) end,4.4) end)
place(function(c) c:box(98,206,0,52,44,50,P.wood,function(u,v,x,y) local l=5.3+(noise(u/20,v/1.8,71)-.5)*1.5; if v%17<1 then l=l-.8 end return l end,grain(3.9,72),4.6) end)
sunT(98,206,0,52,50)
for _,t in ipairs(TIMES) do local sun=suns[t]; for i in pairs(sun) do local x,y=i%W,i//W; if y<300 and x>250 and R.m[i]~=P.wood then sun[i]=nil end end end
-- desk props
R:shadowT(118,150,24,46,50,.9)
place(function(c) c:T(118,146,26,46,51,P.linen,function(u,v) if u<1 or v<1 then return 5.4 end if u>13 and u<15 then return 4 end if u<13 then return (v%4<1 and u>2 and u<11) and 4.4 or 6.4 end if v>14 then return 5,P.leaf end if (u-22)^2+(v-7)^2<8 then return 6,P.gold end return 6,P.sky end) end)
place(function(c) for i=0,3 do c:box(100+i%2*2,121+i%2,4,19,50+i*6,56+i*6,({P.navy,P.teal,P.linen,P.red})[i+1],5,function(u,v) if v>1 and v<4.5 then return 5.6,P.linen end return 3.8 end,3) end end)
place(function(c) local x,y=c:pt(134,7,50); for i,k in ipairs{-4,-2,1,3} do c:line(x+k,y-10,x+k*1.5,y-19-i%2*3,cols[i],5) end c:poly({x-6,y-11,x+6,y-11,x+5,y+1,x-5,y+1},P.teal,function(u) return u<.3 and 6 or u>.75 and 3.4 or 4.6 end) end)
-- monitor: dark bezel, painted landscape on screen
local screen=place(function(c) c:box(164,182,16,28,50,52,P.ink,4,3,2) c:box(171,175,18,21,52,66,P.ink,4,3,2)
  c:box(150,204,16,19,60,97,P.ink,4,2.6,2) c:R(153,201,19,63,94,P.sky,function(u,v) if (u-12)^2+(v-23)^2<9 then return 6.6,P.cloud end if (u-33)^2/30+(v-22)^2/9<1 or (u-28)^2/16+(v-24)^2/7<1 then return 6.4,P.cloud end
    if u>21 and u<27 and v<17 and v>8 then return 5.8,P.linen end if v>=17 and v<17+4-abs(u-24) then return 5,P.red end
    if v<9+sin(u/6)*3 then return 4+noise(u/2,v/2,7)*2,P.tree end if v<14+sin(u/9+2)*3 then return 3.4+noise(u/2,v/2,8)*1.6,P.tree end return 3+v/9 end) end)
place(function(c) c:box(158,190,34,45,50,52,P.ink,function(u,v) return (u%3<1 or v%3<1) and 2.4 or 5 end,2.4,2) end) -- keyboard
place(function(c) local x,y=c:pt(196,46,50); c:ball(x-6,y-5,6,7,P.ink,2,5) c:ball(x+8,y-2,6,7,P.ink,2,4.6) c:path({x-7,y-11,x+1,y-17,x+10,y-9},P.ink,4.6) c:path({x-7,y-10,x+1,y-16,x+10,y-8},P.ink,3) end)
-- lamp (dark articulated arm)
place(function(c) local x,y=c:pt(146,10,50); c:ball(x,y-1,7,3.6,P.ink,2.6,5) c:line(x,y-3,x+5,y-22,P.ink,4.6) c:line(x+1,y-3,x+6,y-22,P.ink,3) c:line(x+5,y-22,x-5,y-36,P.ink,4.6) c:line(x+6,y-22,x-4,y-37,P.ink,3)
  c:shape({x-17,y-26,x-14,y-36,x-6,y-41,x+1,y-36,x+1,y-26,x-8,y-22},P.ink,function(u,v) return 5.2-u*2.4-v*.6 end) end)
place(function(c) local x,y=c:pt(146,10,50); c:ball(x-8,y-24,8,3,P.glow,5,7) end,true)
place(function(c) local x,y=c:pt(110,42,50); c:poly({x-6,y-11,x+6,y-11,x+6,y+1,x-6,y+1},P.linen,function(u) return u<.3 and 6 or u>.8 and 3.6 or 5 end); c:line(x-7,y-8,x-9,y-7,P.linen,5) c:line(x-9,y-7,x-9,y-4,P.linen,4) c:line(x-9,y-4,x-7,y-2,P.linen,4) c:line(x-5,y-11,x+4,y-11,P.wood,2) c:rows(x-2,y-7,{"a.a","aaa",".a."},{a={P.blue,3.4}}) end)
-- window-sill pots
for _,q in ipairs{{70,P.red},{88,P.linen}} do place(function(c) local x,y=c:pt(q[1],6,78); c:poly({x-5,y-8,x+5,y-8,x+4,y+1,x-4,y+1},q[2],function(u) return u<.3 and 5.8 or u>.7 and 3.6 or 4.8 end) c:bush(x,y-13,7,6,22,P.leaf,3,6.6) if q[1]==88 then for i=1,5 do c:ball(x+rnd(-6,6),y-14+rnd(-5,3),1.6,1.6,P.rose,5,7) end end end) end

-- backpack leaning between bed and desk
do local x,y=R:pt(92,56,0); R:shadow(x+1,y+1,19,8,1.6)
place(function(c) c:shape({x-14,y-2,x-13,y-24,x-6,y-37,x+6,y-37,x+13,y-26,x+15,y-3,x+6,y+4,x-7,y+3},P.navy,function(u,v,xx,yy) return 3.6-u*1.2+(noise(xx/4,yy/6,5)-.5)*1.2 end)
  c:path({x-4,y-37,x,y-42,x+4,y-37},P.navy,4) c:shape({x-10,y-1,x-10,y-14,x+9,y-14,x+10,y-1},P.navy,function(u,v) return v<.16 and 5 or 3.2-u end)
  c:line(x-11,y-19,x+11,y-19,P.gold,3.6) c:line(x-6,y-30,x-6,y-15,P.gold,3) c:line(x+6,y-30,x+6,y-15,P.gold,2.6) c:rows(x-1,y-12,{"gg","gg","g."},{g={P.gold,5.6}}) end) end
-- office chair with a red throw over the backrest
do local x,y=R:pt(152,84,0); R:shadow(x+2,y+4,30,14,1.7)
place(function(c) for _,q in ipairs{{-24,2},{-13,13},{10,14},{25,5},{9,-6}} do c:line(x+2,y-7,x+q[1],y+q[2]-4,P.ink,3.6) c:line(x+2,y-6,x+q[1],y+q[2]-3,P.ink,2.4) c:line(x+2,y-8,x+q[1],y+q[2]-5,P.ink,4.6) c:ball(x+q[1],y+q[2],3,3,P.ink,1.6,4) end
  c:poly({x,y-26,x+5,y-26,x+5,y-6,x,y-6},P.ink,function(u) return u<.4 and 4.6 or 2.4 end) end)
place(function(c) c:ball(x+5,y-29,24,11,P.ink,2,4.6,function(u,v,xx,yy,l) return l+(noise(xx/3,yy/3,4)-.5) end) end)
place(function(c) c:line(x+25,y-30,x+25,y-45,P.ink,3) c:line(x+26,y-30,x+26,y-45,P.ink,4) c:shape({x+12,y-48,x+18,y-52,x+34,y-46,x+33,y-42,x+16,y-45},P.ink,4.6) end)
place(function(c) c:shape({x-24,y-68,x-14,y-80,x+3,y-76,x+9,y-58,x+7,y-34,x-6,y-27,x-19,y-34,x-25,y-50},P.ink,function(u,v,xx,yy) return 4.2-u*2+(noise(xx/3,yy/3,6)-.5)*.8 end) end)
place(function(c) c:shape({x-28,y-66,x-20,y-82,x-6,y-84,x+3,y-74,x+2,y-54,x+5,y-30,x-1,y-10,x-8,y-20,x-14,y-3,x-22,y-16,x-31,y-14,x-29,y-40},P.red,function(u,v,xx,yy) return 4.6-u*1.6-v*.7+sin(xx/2.3+sin(yy/11)*1.6)*1.0 end) end) end
-- cardboard boxes, stacked books and a warm cup
R:shadowT(40,102,170,210,0,1.6)
local function carton(a0,a1,b0,b1,h) place(function(c) c:box(a0,a1,b0,b1,0,h,P.gold,function(u,v) if abs(v-(b1-b0)/2)<2 then return 4.6,P.linen end return 4 end,function(u,v) return 3+(v<2 and -.5 or 0)+(noise(u/6,v/5,3)-.5)*.7 end,function(u,v) if abs(u-(b1-b0)/2)<2 and v>h-7 then return 4,P.linen end return 2.4 end) end) end
carton(40,68,172,200,28)
place(function(c) for i=0,2 do c:box(44+i,64+i,175,195,28+i*6,34+i*6,({P.blue,P.linen,P.red})[i+1],function(u,v) return (u>5 and u<15 and v>5 and v<14) and 5.8 or 4.8,(u>5 and u<15 and v>5 and v<14) and P.linen or nil end,function(u,v) if v>1 and v<4.5 then return 5.4,P.linen end return 3.6 end,3) end end)
carton(76,98,176,198,17)
place(function(c) local x,y=c:pt(87,187,17); c:line(x+1,y-13,x+6,y-25,P.wood,6) c:line(x+4,y-13,x+9,y-24,P.wood,5) c:poly({x-8,y-14,x+8,y-14,x+6,y+3,x-6,y+3},P.linen,function(u,v) if v>.35 and v<.7 then return 4.6,P.red end return u<.3 and 6 or u>.75 and 4 or 5.2 end) c:ball(x,y-14,8,3,P.linen,5,6.4) end)
-- loose sketches on the floor
for i,q in ipairs{{118,86,12},{196,262,13},{318,84,12}} do R:obj(function(c) c:T(q[1],q[1]+18,q[2],q[2]+q[3],0,P.linen,function(u,v) if u>3 and u<15 and v>3 and v<q[3]-2 and floor(v)%3==0 then return 3.4 end return 4.8 end) end) end
-- low chest in the right foreground
R:shadowT(278,360,106,150,0,1.6)
place(function(c) c:box(290,345,96,136,0,30,P.wood,grain(5,81),function(u,v) if v>13 and v<15 then return 1.8 end return 3.2+(noise(u/9,v/1.6,6)-.5) end,3) end)
place(function(c) c:box(292,312,112,130,30,36,P.blue,function(u,v) return (u>5 and u<14 and v>4 and v<13) and 6 or 4.6,(u>5 and u<14 and v>4 and v<13) and P.gold or nil end,function(u,v) if v>1 and v<4.5 then return 5.4,P.linen end return 3.6 end,3) end)

-- paper lantern --------------------------------------------------------------------------------
place(function(c) c:line(52,0,52,96,P.ink,2) c:line(53,0,53,96,P.ink,3) end,true)
place(function(c) c:ball(53,122,27,26,P.glow,3.6,7,function(u,v,x,y,l) local d=u*u+v*v; l=6.9-d*2.3+(-u*.35); if (y-96)%7==0 then l=l-1 end
    -- original motif: two swallows over reeds
    if y>134 and (x*7+floor(y/9)*3)%5==0 then l=l-1.4 end return l end)
  local g={k={P.red,2.2}}; c:rows(37,112,{"kk.....kk",".kkk.kkk.","..kkkkk..","....kk...","....k.k.."},g) c:rows(55,122,{"k....k",".kkkk.","..kk..","..k..."},g)
  c:poly({43,95,63,95,63,99,43,99},P.dark,3.5) c:poly({44,146,62,146,62,150,44,150},P.dark,3) c:line(53,150,53,160,P.red,4) c:line(52,150,52,159,P.red,5) end)

-- hanging ivy from the beams ---------------------------------------------------------------------
place(function(c) c:bush(150,58,30,12,90,P.leaf,2,5.6) for i=1,7 do c:vine(124+i*8,60,floor(rnd(14,60)),7,P.leaf,2.6,5.8) end end)
place(function(c) c:bush(340,122,24,17,90,P.leaf,1.8,5.4) for i=1,5 do c:vine(320+i*7,128,floor(rnd(26,84)),8,P.leaf,2.4,5.8) end end)
place(function(c) for i=1,5 do c:vine(1+i*5,150,floor(rnd(20,70)),7,P.leaf,2,4.8) end c:bush(8,146,26,16,90,P.leaf,1.8,5) end)

place(function(c) for i=1,6 do c:vine(i*6,356,floor(rnd(20,60)),6,P.leaf,2.4,5.6) end c:bush(18,352,22,9,70,P.leaf,2.2,6) end)
place(function(c) for i=1,4 do c:vine(76+i*6,214,floor(rnd(10,34)),6,P.leaf,2.8,6) end end)
place(function(c) for i=1,8 do c:vine(214+i*13,64+i*6,floor(rnd(8,34)),6,P.leaf,2.2,5.4) end end)
-- lighting ------------------------------------------------------------------------------------------
local function glow(x,y,cx,cy,r,k) local d=((x-cx)^2+((y-cy)*1.15)^2)^.5/r; return d<1 and k*(1-d)^1.3 or 0 end
local LOOK = { -- amb/sun/lamp tints; lvl = ambient level shift; s = strength of the window light; g = lamp strength
  morning  ={amb={1.02,1.0,1.10}, sun={1.08,1,.80},  lamp={1.03,1,1},lvl=.4, s=1.0,g=.35},
  afternoon={amb={1,1,1},        sun={1,1,1},       lamp={1,1,1},    lvl=0,  s=1.0,g=1.0},
  evening  ={amb={.95,.78,.84},  sun={1.10,.84,.64},lamp={1.05,.88,.7},lvl=-.15,s=.95,g=1.3},
  night    ={amb={.50,.58,.92},  sun={.62,.80,1.12},lamp={1.02,.88,.70},lvl=-.35,s=.7,g=1.9}}
local emit={} for i,r in pairs(screen.m) do local x=i%W if not screen.o[i] and (r==P.sky or r==P.cloud or r==P.tree or r==P.red or r==P.linen) and R.m[i]==r then emit[i]=true end end
local function lampw(x,y) return max(glow(x,y,53,124,175,1),glow(x,y,304,276,100,1)) end
local function lightmap(time,tidy) local K,sun=LOOK[time],suns[time]; return function(x,y,l) local i=y*W+x
  if R.m[i]==P.glow then return y<160 and (tidy and 0 or -.4) or 0 end if emit[i] then return 0 end
  local d=K.lvl; if sun[i] then d=d+(tidy and 1.7 or .9)*K.s end
  d=d+(glow(x,y,53,124,150,tidy and 1.9 or 1.2)+glow(x,y,304,276,85,tidy and 1.4 or .8))*K.g
  local ex=abs(x-180)/180; local vy=y>470 and (y-470)/170 or y<70 and (70-y)/90 or 0
  return d-(ex^3)*(tidy and .8 or 1.2)-vy*(tidy and 1.2 or 1.7)+(tidy and .2 or -.4) end end
local function grade(time) if time=="afternoon" then return nil end local K,sun=LOOK[time],suns[time]
  return function(x,y,t,r) local i=y*W+x; if r==P.glow or emit[i] then return nil end if sun[i] and r then return K.sun end return lampw(x,y)>.12+t*.38 and K.lamp or K.amb end end
local rooms={}
for _,t in ipairs(TIMES) do rooms[t]={R:image(.42,lightmap(t,false),grade(t)),R:image(.42,lightmap(t,true),grade(t))} end

-- outside: painted sky, layered hills, lake and a lone windmill ---------------------------------------
local O=L.new(150,200)
local function hill(y0,amp,fr,ph,r,lo,hi,n,rs) local top={} for x=0,149 do top[x]=y0+sin(x/fr+ph)*amp+sin(x/(fr*.37)+ph*2)*amp*.35 end
  for x=0,149 do for y=floor(top[x]),199 do O:set(x,y,r,lo+.2) end end
  for i=1,n do local x=floor(rnd(-3,152)); local base=top[max(0,min(149,x))]; local y=base+(i/n)*rnd(20,62); local q=rnd(rs*.7,rs*1.2)
    O:ball(x,y,q,q*.82,r,lo,hi,function(u,v,xx,yy,l) return l+(hash(xx//2,yy//2,i)-.5)*1.1 end) end end
O:shape({-10,104,18,78,42,92,70,82,104,96,130,80,160,100,160,150,-10,150},P.sky,function(u,v) return 3.1+v*2.5 end)
hill(110,7,22,1,P.tree,4.4,6.4,60,8)
-- windmill (original landmark)
O:obj(function(c) c:poly({76,82,86,82,89,112,73,112},P.linen,function(u) return u<.4 and 6.4 or 4.6 end) c:poly({74,82,81,73,88,82},P.red,4.6) c:poly({79,100,83,100,83,112,79,112},P.wood,3)
  for i=0,3 do local a=.5+i*1.5708; c:line(81,84,81+cos(a)*17,84+sin(a)*17,P.wood,3) c:line(81+cos(a)*5-sin(a)*3,84+sin(a)*5+cos(a)*3,81+cos(a)*17-sin(a)*3,84+sin(a)*17+cos(a)*3,P.linen,6) c:line(81+cos(a)*5-sin(a)*2,84+sin(a)*5+cos(a)*2,81+cos(a)*17-sin(a)*2,84+sin(a)*17+cos(a)*2,P.linen,5) end end,true)
hill(124,8,17,3,P.tree,3.2,6,80,9) hill(150,7,14,5,P.tree,2.2,5.4,90,11) hill(176,6,12,2,P.leaf,2,5,70,12)


-- clouds strip (tiles horizontally) ----------------------------------------------------------------------
local K=L.new(300,90)
local function cloud(x,y,s,n) local t={} for i=1,n do local u=(i-.5)/n*2-1; t[#t+1]={x+u*s*1.9,y-(1-u*u)*s*.75*rnd(.7,1.15),s*(.42+.5*(1-u*u))*rnd(.8,1.1)} end
  for p=1,3 do for _,q in ipairs(t) do local rr=q[3]*(1.12-p*.2); for yy=floor(q[2]-rr),floor(q[2]+rr) do for xx=floor(q[1]-rr),floor(q[1]+rr) do local d=((xx-q[1])/rr)^2+((yy-q[2])/rr)^2
    if d<1 and yy<=y+2 then local l=({4.2,5.4,6.8})[p]-(yy>y-3 and 1.4 or 0); local ox=(xx-(p-1)*s*.10)%300; K:set(ox,yy-(p-1)*s*.10,P.cloud,l) end end end end end end
cloud(60,66,25,8) cloud(168,38,13,6) cloud(238,74,20,7) cloud(120,82,11,5)


local SKY={morning=L.ramp"8fa8d8 aab6de cbc2de ead0d6 f8dcc8 fde6c0 fff0cc",afternoon=P.sky,
  evening=L.ramp"4a3f7a 74508c a8628e d97c80 f19c70 f9be74 fddc94",night=L.ramp"10142e 161d40 1d2951 273763 334775 425a88 587099"}
local VIEW={morning={1.2,1.1,1.08},evening={1.0,.66,.62},night={.30,.38,.62}}
local CLOUD={morning={1.05,.93,.93},evening={1.05,.74,.70},night={.36,.42,.66}}
local skies,hills,clouds={},{},{}
for _,t in ipairs(TIMES) do local S=L.new(150,200)
  S:poly({0,0,150,0,150,200,0,200},SKY[t],function(u,v) return (t=="afternoon" and 1.6 or 1)+v*(t=="night" and 8.5 or 10) end)
  if t=="night" then L.seed(21) for i=1,70 do S:set(rnd(0,150),rnd(0,110),P.linen,rnd(3,7)) end S:ball(76,60,9,9,P.glow,6,7) S:ball(73,58,2.4,2,P.glow,5,5.4) S:ball(79,64,1.8,1.6,P.glow,5,5.4) end
  if t=="evening" then S:ball(60,86,15,15,P.glow,5.6,7) end
  if t=="morning" then S:ball(112,58,11,11,P.glow,6.4,7) end
  skies[t]=S:image(.6)
  local v,c=VIEW[t],CLOUD[t]; hills[t]=O:image(.5,nil,v and function() return v end); clouds[t]=K:image(.4,nil,c and function() return c end)
  if t=="night" then local w=string.char(0xfd,0xe0,0x8c,255); for y=94,97 do for x=79,82 do hills[t]:drawPixel(x,y,Color{r=253,g=224,b=140}) end end end end
-- front foliage (sways in game) ----------------------------------------------------------------------------
local F=L.new(W,220)
L.seed(5)
-- broad arching leaves in a clay pot; k = tilt per leaf
local function leaf(x0,y0,ang,len,w,l) F:obj(function(c) local dx,dy=cos(ang),sin(ang); local p,q={},{}
  for i=0,10 do local t=i/10; local x=x0+dx*len*t; local y=y0+dy*len*t+(t*t)*len*.38; local ww=w*sin(math.pi*min(1,(t*.92+.08)))^.8; p[#p+1]={x-dy*ww,y+dx*ww} q[#q+1]={x+dy*ww,y-dx*ww} end
  local o={} for i=1,#p do o[#o+1]=p[i][1] o[#o+1]=p[i][2] end for i=#q,1,-1 do o[#o+1]=q[i][1] o[#o+1]=q[i][2] end
  c:poly(o,P.leaf,function(u,v,x,y) return l+(noise(x/6,y/6,3)-.5)*.9 end)
  local lx,ly for i=0,20 do local t=i/20; local x=x0+dx*len*t; local y=y0+dy*len*t+(t*t)*len*.38; if lx then c:line(lx,ly,x,y,P.leaf,l+1.5) end
    if i%3==1 and i<18 then for k=1,floor(w*.75) do c:add(x-dy*k+dx*k*.6,y+dx*k+dy*k*.6,-.8) c:add(x+dy*k+dx*k*.6,y-dx*k+dy*k*.6,.7) end end lx,ly=x,y end end) end
local function plant(x,y,s,m) for i,q in ipairs{{-2.7,66,9,2.1},{-.45,66,9,2.1},{-2.2,80,10,2.7},{-.9,80,10,2.7},{-1.57,86,10,3.1},{-1.95,62,11,3.8},{-1.2,64,11,3.8},{-2.5,46,9,4.3},{-.65,46,9,4.3},{-1.6,42,9,4.7}} do leaf(x,y,q[1],q[2]*s,q[3]*s,q[4]) end
  F:obj(function(c) c:poly({x-24,y-6,x+24,y-6,x+18,y+38,x-18,y+38},P.red,function(u,v) return (u<.3 and 4.6 or u>.72 and 2.6 or 3.6)-(v>.16 and v<.24 and 1 or 0) end) end) end
plant(-6,150,1.0) plant(364,160,1.05)
local front=F:image(.4)

local layers={}
for _,t in ipairs(TIMES) do local v=Image(W,H,ColorMode.RGB) v:drawImage(skies[t],Point(212,90)) v:drawImage(hills[t],Point(212,90)); layers[#layers+1]={t.."_view",v} layers[#layers+1]={t.."_messy",rooms[t][1]} layers[#layers+1]={t.."_tidy",rooms[t][2]} end
L.save("room",W,H,layers)
local function png(n,im) im:saveAs(L.ROOT.."/assets/art/room/"..n..".png") end
for _,t in ipairs(TIMES) do png("sky_"..t,skies[t]) png("hills_"..t,hills[t]) png("clouds_"..t,clouds[t]) png("room_messy_"..t,rooms[t][1]) png("room_tidy_"..t,rooms[t][2]) end
L.save("front_foliage",W,220,{{"front",front}},"assets/art/room/front_foliage.png")
