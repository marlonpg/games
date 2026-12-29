-- Interactive objects. 56x48 canvas each, iso 3/4 view, light from the top-left.
local L = dofile((ROOT or "C:/Users/gamba/Documents/github/games/arruma-ai").."/art/src/lib.lua")
local P,noise,hash = L.P,L.noise,L.hash
local floor,sin,cos,abs,max,min = math.floor,math.sin,math.cos,math.abs,math.max,math.min
local W,H=56,48
-- Relative scale of every object, so a yo-yo is not as big as a coat
local K={book_red=.8,book_green=.8,book_blue=.8,notebook=.78,magazine=.86,book_stack=.82,comic=.8,atlas=.92,
 toy_car=.74,yoyo=.5,ball=.8,blocks=.78,robot=.84,duck=.66,top=.62,
 tshirt=.92,sock=.66,cap=.7,scarf=.86,shorts=.84,gloves=.66,
 camera=.7,mug=.52,key=.52,headphones=.74,glasses=.62,watering_can=.84}
local done={}
local function item(n,cx,cy,fn) L.seed(#n*31+7); local c=L.new(W,H,cx,cy); c.k=K[n]; fn(c); c:outline(); local im=c:image(.12)
  L.save("item_"..n,W,H,{{n,im}},"assets/art/items/"..n..".png"); done[#done+1]=im end

-- books: cover, page block, spine on the left-lower face ------------------------------------
local function book(c,a,b,h,r,z,cover)
  c:box(0,a,0,b,z,z+h,r,5,4,3)
  c:R(1,a,b,z+2,z+h-2,r,4.2)                       -- spine (left-lower)
  c:Lf(1,b-1,a,z+2,z+h-2,P.linen,function(u,v) return v%2<1 and 6.2 or 4.8 end) -- pages
  c:R(5,7,b,z+1,z+h-1,P.gold,5) c:R(a-7,a-5,b,z+1,z+h-1,P.gold,5)
  c:T(0,a,0,b,z+h,r,cover) 
  c:edgeA(0,a,b,z+h,1) end
local function framed(a,b,fn) return function(u,v) local e=min(u,v,a-u,b-v); if e<1 then return 5.8 end if e>3 and e<4.4 then return 5.4,P.gold end local l,r=fn(u,v,e); return l or 5,r end end
item("book_red",28,14,function(c) book(c,26,24,9,P.red,0,framed(26,24,function(u,v) local d=(u-13)^2+(v-12)^2; if d<20 then return 5.6,P.gold end if d<34 then return 3.6 end return 4.8 end)) end)
item("book_green",28,14,function(c) book(c,26,24,11,P.leaf,0,framed(26,24,function(u,v) local x,y=(u-13),(v-12); if abs(x-y)<1.2 and abs(x+y)<14 then return 6,P.gold end if abs(x+y)<9 and abs(x-y)<8-abs(x+y)*.8 then return 5.8,P.gold end return 4 end)) end)
item("book_blue",28,15,function(c) book(c,25,24,8,P.blue,0,framed(25,24,function(u,v) if abs(v-15-sin(u/2.2)*1.6)<1 or abs(v-19-sin(u/2.2)*1.4)<.9 then return 6.6 end if (u-9)^2+(v-8)^2<8 then return 6.4,P.linen end return 4 end)) end)
item("notebook",28,16,function(c) c:box(0,26,0,24,0,5,P.gold,5,4,3); c:Lf(1,23,26,1,4,P.linen,6) c:T(0,26,0,24,5,P.gold,function(u,v) if v>20 then return 3,P.red end if u>6 and u<20 and v>5 and v<14 then return (v>7 and v<8.5 or v>10 and v<11.5) and u>8 and u<18 and 3.4 or 6.4,P.linen end return 4.8 end)
  for i=1,24,3 do local x,y=c:pt(i,24,5); c:line(x,y-3,x,y+3,P.ink,5) end
  c:line(20,18,38,24,P.blue,4) c:line(20,17,38,23,P.blue,6) c:sset(39,24,P.gold,6) c:sset(40,25,P.ink,2) end)
item("magazine",28,16,function(c) c:box(0,27,0,25,0,3,P.linen,6,5,4) c:T(0,27,0,25,3,P.teal,function(u,v) if v<7 then if v>2 and v<5 and u>3 and u<23 and floor(u/2.5)%2==0 then return 6.6,P.linen end return 4,P.red end if (u-14)^2+(v-16)^2<36 then if (u-12)^2+(v-15)^2<10 then return 6.6,P.gold end return 5.4,P.rose end return u<1 and 6 or 4.4 end) end)
item("book_stack",28,17,function(c) book(c,25,23,7,P.violet,0,function() return 5 end) c.cx=29 c:shadowT(0,24,0,23,7,1) book(c,22,22,7,P.rose,8,framed(22,22,function(u,v) if abs(u-11)+abs(v-11)<5 then return 6.6 end return 4.2 end)) end)

-- toys ------------------------------------------------------------------------------------------
item("toy_car",22,16,function(c)
  local function wheel(x,y) c:ball(x,y,4.6,4.8,P.ink,1.8,4) c:ball(x,y,2,2.1,P.gold,4.4,6) end
  c:box(0,30,0,16,4,11,P.red,5.2,function(u,v) if u>25 and v>3 then return 6.6,P.glow end return v<2 and 3 or 4.4 end,function(u,v) if v<2 then return 5,P.ink end if (u<4 or u>12) and v>3 then return 6.4,P.glow end return 3.6 end)
  c:box(7,22,1,15,11,18,P.red,5.8,function(u,v) if v>0 and v<6 and u>1 and u<14 and abs(u-7)>1 then return 5.4+(u+v>14 and .8 or 0),P.blue end return 4.8 end,function(u,v) if v>0 and v<6 and u>1 and u<13 then return 4.6,P.blue end return 4 end)
  local x,y=c:pt(7,17,4) wheel(x,y) x,y=c:pt(24,17,4) wheel(x,y) end)
item("plush",28,40,function(c) -- original character: "Nubo", a sleepy cloud-lamb
  local F,D=P.linen,P.rose
  c:ball(20,41,5.5,4,P.wood,3.4,5) c:ball(36,41,5.5,4,P.wood,3.0,4.6)
  for _,q in ipairs{{28,32,12,10},{18,31,6,6},{38,31,6,6},{22,37,6,5},{34,37,6,5}} do c:ball(q[1],q[2],q[3],q[4],F,3.6,6) end
  c:ball(12,20,6,3.6,P.wood,3.4,5.4) c:ball(44,20,6,3.6,P.wood,3,4.8)
  for _,q in ipairs{{28,17,13,11},{19,12,6,5.5},{28,8,7,5.5},{37,12,6,5.5}} do c:ball(q[1],q[2],q[3],q[4],F,4.2,6.8) end
  c:ball(28,20,9.5,7.6,P.gold,5.8,6.8) c:ball(28,20,9.5,7.6,P.rose,6.2,7)
  local k={k={P.ink,1.4},p={P.rose,4.6}}
  c:rows(21,18,{"k...k.....k...k",".kkk.......kkk."},k) c:rows(20,22,{"pp...........pp","......k.k.k....",".......k.k....."},k)
  c:rows(24,28,{"r.......r","rrrrrrrrr",".rrrrrrr.","....rr...","....rrr..","....r.r.."},{r={P.red,5}}) end)
item("yoyo",0,0,function(c) 
  c:path({30,16,38,8,46,12,44,22,49,30,43,37,47,42},P.linen,6) c:ball(46,42,2.5,2.5,P.gold,4,6)
  c:ball(26,29,15,14,P.blue,2.4,4.4) c:ball(22,27,15,14,P.gold,3,6) 
  c:ball(22,27,11,10,P.red,3.6,5.6) c:ball(22,27,5.4,5,P.gold,4.4,6.4) c:line(17,18,21,16,P.linen,7) c:line(14,21,15,20,P.linen,7) end)
item("ball",28,24,function(c) c:ball(28,26,17,17,P.red,3,6,function(u,v,x,y,l) local a=math.atan(v+.35,u+.25); local k=floor((a+3.1416)/6.2832*6+(u*v)*.5); if (u+.25)^2+(v+.35)^2<.035 then return l+.6,nil end return l end)
  for y=0,H-1 do for x=0,W-1 do local u,v=(x+.5-c:sx(28))/(17*c.k),(y+.5-c:sy(26))/(17*c.k); if u*u+v*v<1 and c.l[y*W+x] then local a=math.atan(v+.3,u+.2); local k=floor((a+3.1416)/6.2832*6)%3; local l=c.l[y*W+x]; c:set(x,y,k==0 and P.linen or k==1 and P.blue or P.red,l+(k==0 and .4 or 0)) end end end
  c:ball(24.5,21,3.4,3,P.gold,5,6.6) c:line(18,15,22,12,P.linen,7) end)
item("blocks",28,18,function(c) local function b(a,bb,z,r,ch) c:box(a,a+12,bb,bb+12,z,z+12,r,5.6,function(u,v) local e=min(u,v,12-u,12-v); if e<2 then return 4.6 end if ch=="o" and (u-6)^2+(v-6)^2<9 then return 6.6,P.linen end if ch=="x" and (abs(u-v)<1.5 or abs(u+v-12)<1.5) then return 6.6,P.linen end return 3.8 end,function(u,v) local e=min(u,v,12-u,12-v); if e<2 then return 4 end if abs(u-6)+abs(v-6)<3.6 then return 6,P.linen end return 3.2 end) end
  b(1,14,0,P.teal,"o") b(15,2,0,P.gold,"x") c:shadowT(8,20,8,20,12,1) b(8,8,12,P.red,"x") b(16,16,0,P.blue,"o") end)
item("robot",24,31,function(c)
  c:box(2,8,2,10,0,6,P.ink,5,4,3) c:box(10,17,2,10,0,6,P.ink,5,4,3)
  c:box(0,18,0,12,6,20,P.teal,5.6,function(u,v) if u>3 and u<14 and v>3 and v<11 then if (u-6)^2+(v-7)^2<4 then return 5.6,P.red end if (u-11)^2+(v-7)^2<4 then return 6,P.gold end return 6,P.linen end return 4.6 end,3.4)
  c:box(-4,0,4,9,9,19,P.gold,5.6,4.6,3.6) c:box(18,22,4,9,9,19,P.gold,5.6,4.6,3.6)
  c:box(3,15,0,12,20,30,P.teal,6,function(u,v) if v>4 and v<9 and (u>1.5 and u<5 or u>7 and u<10.5) then return 6.8,P.glow end if v>1 and v<3 and u>2 and u<10 then return 2.4 end return 5 end,3.8)
local x,y=c:pt(9,6,30) c:line(x,y,x,y-3,P.ink,5) c:ball(x,y-4,2.4,2.4,P.red,4,6) end)

-- clothes (lying on the floor, folded into the perspective) ------------------------------------
local function fold(base,amp,s) return function(u,v,x,y) return base-(v-.5)*1.1-(u-.5)*.7+(noise((x+y*2)/7,(y-x*.4)/5,s)-.5)*amp end end
item("tshirt",0,0,function(c) 
  c:shape({15,14,24,9,31,11,38,8,45,12,54,22,47,28,42,25,43,38,36,44,20,43,14,38,15,27,9,29,2,23},P.blue,fold(4.8,2.2,3))
  c:shape({23,10,28,8,36,9,34,14,28,16,24,14},P.navy,2.6) c:path({22,10,25,15,30,17,35,14,38,9},P.blue,6.4)
  c:path({15,17,17,26,16,34},P.blue,-1,true) c:path({42,15,41,24,42,32},P.blue,-1.1,true) c:path({22,40,26,33,25,26},P.blue,-1,true) c:path({35,41,33,34,36,28},P.blue,-.9,true)
  c:poly({15,30,43,29,43,32,15,33},P.linen,function(u) return 6-(u>.7 and 1 or 0) end) end)
item("sock",0,0,function(c) local function one(dx,dy,s) c:obj(function(k) k:shape({14+dx,6+dy,25+dx,5+dy,27+dx,17+dy,30+dx,24+dy,42+dx,28+dy,44+dx,35+dy,36+dx,39+dy,20+dx,35+dy,14+dx,28+dy,14+dx,16+dy},P.red,function(u,v,px,py) local x,y=W/2+(px+.5-W/2)/c.k,H/2+(py+.5-H/2)/c.k; local l=5.1-(u*.9)-(v>.85 and .8 or 0); if y-dy<11 then return l+.8+((px%2==0) and -.8 or 0),P.linen end
    if (x-dx)>35 then return l+.6,P.gold end if (y-dy)>27 and (x-dx)<21 then return l+.4,P.gold end return l+(floor((y-dy-(x-dx>26 and (x-dx-26)*.3 or 0))/4)%2==0 and 1 or 0),(floor((y-dy)/4)%2==0) and P.linen or P.red end) end) end
  one(7,1,1) one(-6,5,2) end)
item("coat",0,0,function(c)
  c:shape({13,13,24,7,33,7,44,13,54,30,49,37,43,33,44,43,29,46,13,43,13,33,7,37,2,30},P.gold,fold(3.7,2.0,8))
  c:shape({20,8,28,4,37,8,35,16,28,19,21,16},P.leaf,fold(4.2,1.4,5)) c:shape({24,9,28,7,33,9,31,14,28,15,25,14},P.dark,2)
  c:line(28,18,28,45,P.gold,2) c:line(29,18,29,45,P.gold,4.8) for _,y in ipairs{23,30,37} do c:ball(32.5,y,1.7,1.7,P.linen,5,6.6) end
  c:path({13,17,14,26,13,33},P.gold,-1.2,true) c:path({44,17,43,26,44,33},P.gold,-1.2,true)
  c:poly({17,32,25,33,25,39,17,38},P.gold,3) c:line(17,32,25,33,P.gold,5) c:poly({34,33,41,32,41,38,34,39},P.gold,2.6) c:line(34,33,41,32,P.gold,4.6) end)
item("cap",0,0,function(c) c:ball(27,30,19,8,P.teal,3.4,5) 
  c:ball(27,22,17,17,P.teal,2.8,5.8,function(u,v,x,y,l) if v>.55 then return nil end if x%5==0 then l=l-.8 end return l end)
  c:shape({7,28,16,33,28,35,40,33,48,28,49,34,41,40,28,42,14,40,6,34},P.teal,function(u,v,x) return 5-(u*.8)+(floor(x/2)%2==0 and .7 or -.5) end) 
  c:ball(27,8,6,5.4,P.linen,4,6.8,function(u,v,x,y,l) return l+(hash(x,y,2)-.5)*1.4 end) for i=0,2 do c:rows(16+i*9,24,{".a.","aaa",".a."},{a={P.gold,5.6}}) end end)
item("scarf",0,0,function(c) local function band(p,w,s) local q=L.curve(p,false,14); local t=0; for i=1,#q-3,2 do local dx,dy=q[i+2]-q[i],q[i+3]-q[i+1]; local n=math.sqrt(dx*dx+dy*dy)+1e-6; t=t+n; for k=-w,w,.5 do local x,y=q[i]-dy/n*k,q[i+1]+dx/n*k; local st=floor(t/5)%3; c:sset(x,y,st==0 and P.gold or P.red,4.8-k/w*1.0+sin(t/6+s)*.5) end end end
  c:obj(function(k) local o=c; c=k; band({8,37,16,41,28,38,36,30,46,24},5,0) c=o end) c:obj(function(k) local o=c; c=k; band({47,38,38,38,28,30,18,24,14,16,24,10,38,13,44,20},5,2) c=o end)
  for i=0,4 do c:line(47+i%2,33+i*2,52,33+i*2+1,P.gold,5) end end)
item("shorts",0,0,function(c) c:shape({12,11,28,8,45,12,50,28,51,38,40,42,31,39,28,28,24,39,14,41,5,36,7,24},P.violet,fold(4.4,2.2,12))
  c:poly({12,10,45,11,46,16,11,15},P.violet,function(u,v,x) return 5.4+(x%3==0 and -1 or 0) end) c:line(28,17,28,28,P.violet,2.4) c:path({25,15,22,20,24,24},P.linen,6.4) c:path({30,15,33,20,31,25},P.linen,6)
  c:line(7,33,24,36,P.linen,5.6) c:line(32,36,50,34,P.linen,5) end)

-- extra treasures for the Encontrar mode -------------------------------------------------------
item("camera",20,23,function(c) c:box(0,28,0,12,0,18,P.ink,5,function(u,v) if v>12 then return 5.4,P.linen end return 3+((floor(u)+floor(v))%2)*.7 end,3) c:box(9,19,1,11,18,22,P.linen,6,5,4) c:box(2,7,3,8,18,20,P.red,5.6,4.6,4)
  local x,y=c:pt(14,12,8) c:ball(x-2,y+2,7.5,7.5,P.ink,3.4,5.6) c:ball(x-3,y+3,5.4,5.4,P.navy,1.6,4.6) c:ball(x-5,y+1,1.6,1.6,P.linen,6,7) end)
item("mug",0,0,function(c) for t=0,40 do local a=-1.4+t/40*2.8; for k=5,7.4,.5 do c:sset(37+cos(a)*k,25+sin(a)*(k+1),P.teal,4.4-sin(a)) end end
  c:poly({14,14,40,14,40,36,37,40,31,43,23,43,17,40,14,36},P.teal,function(u,v) return (u<.12 and 5 or u<.35 and 6 or u<.7 and 4.8 or 3.6) end) c:ball(27,14,13,5.6,P.teal,6,6.6) c:ball(27,14.5,10.6,4,P.wood,2.4,3.6) 
  c:rows(21,25,{"aa.aa","aaaaa",".aaa.","..a.."},{a={P.red,5}}) c:path({22,7,25,4,23,1},P.linen,6) c:path({31,8,34,5,32,1},P.linen,6) end)
item("key",0,0,function(c) c:ball(16,19,11,10,P.gold,3.6,6) for y=0,47 do for x=0,55 do if ((x+.5-c:sx(16))/(5*c.k))^2+((y+.5-c:sy(19))/(4.6*c.k))^2<1 then c:clr(x,y) end end end
  c:poly({25,20,28,17,50,33,47,37},P.gold,function(u,v) return 5.6-v*1.2+u*.6 end) c:poly({42,33,46,36,41,42,37,39},P.gold,4.4) c:poly({35,29,38,31,34,36,31,34},P.gold,4.4) c:path({9,26,6,33,10,39},P.red,5) c:path({10,26,8,33,12,40},P.red,4) end)
item("headphones",0,0,function(c) for t=0,90 do local a=3.1416+t/90*3.1416; for k=0,4,.5 do c:sset(28+cos(a)*(19-k),27+sin(a)*(20-k),P.navy,k<1.5 and 5.6 or 3.8) end end c:ball(12,31,8,11,P.red,3,5.8) c:ball(15,32,5,8,P.ink,2.4,4) c:ball(44,31,8,11,P.red,2.6,5) c:ball(41,32,5,8,P.ink,2,3.6) end)
item("glasses",0,0,function(c) local function ring(x,y) c:ball(x,y,10.5,9,P.red,4,5.6) c:ball(x,y,7.6,6.4,P.sky,5.4,7) c:line(x-4,y+1,x+1,y-4,P.linen,7) end c:line(9,20,22,8,P.red,3.6) c:line(9,19,22,7,P.red,5) c:line(46,28,51,12,P.red,3.6) c:line(47,28,52,12,P.red,4.6) ring(15,26) ring(39,31) c:line(24,27,30,28,P.red,5) c:line(24,28,30,29,P.red,3.6) end)
item("watering_can",0,0,function(c) for t=0,60 do local a=3.6+t/60*3.6; for k=0,2.5,.5 do c:sset(36+cos(a)*(13-k),18+sin(a)*(12-k),P.gold,5-k*.5) end end c:poly({18,27,8,14,5,16,16,35},P.teal,5) c:ball(6,13,5,3.4,P.gold,4.4,6.2)
  c:poly({17,18,43,18,45,40,38,44,22,44,15,40},P.teal,function(u,v) local l=u<.3 and 5.8 or u<.7 and 4.7 or 3.6; if v>.3 and v<.37 or v>.8 and v<.87 then l=l+.9 end return l end) c:ball(30,18,13,4.6,P.teal,5.6,6) c:ball(30,18.5,10,3,P.navy,2,3) end)
-- second batch -----------------------------------------------------------------------------------
item("comic",28,16,function(c) c:box(0,25,0,26,0,4,P.linen,6,5,4) c:T(0,25,0,26,4,P.gold,function(u,v) if u<1.2 or v<1.2 then return 6.4 end if v<8 then return (floor((u+v)/4)%2==0) and 5 or 4,P.red end
    if (u-12)^2+(v-17)^2<44 then if (u-12)^2+(v-17)^2<14 then return 6.6,P.linen end return 4.4,P.blue end return (floor((u-v)/4)%2==0) and 5.6 or 4.8 end) end)
item("atlas",28,13,function(c) book(c,27,25,13,P.navy,0,framed(27,25,function(u,v) local d=(u-13.5)^2+(v-12.5)^2; if d<52 then if noise(u/3.4,v/3,5)>.5 then return 4.8,P.leaf end return 5.4,P.sky end return 3.4 end)) end)
item("duck",0,0,function(c) c:ball(27,33,21,12,P.gold,3.4,6.2) c:shape({42,30,52,20,53,30,46,38},P.gold,4.8) c:ball(18,16,12,11.5,P.gold,4,6.6) c:shape({3,18,9,14,13,18,10,23,4,22},P.red,5.2)
  c:ball(31,32,10,6,P.gold,3,5) c:ball(14,14,2,2.6,P.ink,1.4,2) end)
item("top",0,0,function(c) c:poly({12,24,44,24,30,45,26,45},P.red,function(u,v) return 5.2-u*2+(v>.4 and v<.6 and 1 or 0),(v>.4 and v<.62) and P.gold or P.red end) c:ball(28,23,18,8,P.teal,3.4,6) c:ball(28,21,12,5,P.gold,4.4,6.4) c:poly({25,6,31,6,31,20,25,20},P.wood,function(u) return u<.4 and 6 or 4 end) c:ball(28,6,5,4,P.red,4,6.2) end)
item("dress",0,0,function(c) c:shape({20,5,25,8,31,8,36,5,41,15,37,19,38,24,50,42,38,46,28,44,17,46,6,42,18,24,19,19,15,15},P.rose,function(u,v,x,y) return 5-(u-.4)*1.8-(v>.5 and .3 or 0)+sin((x-28)/(2+y/14))*.8 end)
  c:poly({18,20,38,20,38,24,18,24},P.red,function(u) return 5-u end) c:path({24,8,28,12,32,8},P.linen,6.4) c:path({8,41,17,44,28,42,38,44,48,40},P.linen,6) end)
item("gloves",0,0,function(c) local function g(dx,dy) c:obj(function(k) k:shape({10+dx,30+dy,9+dx,14+dy,13+dx,7+dy,20+dx,6+dy,25+dx,12+dy,25+dx,30+dy},P.leaf,function(u,v) return 5.4-u*1.5-v*.4 end) k:shape({23+dx,24+dy,28+dx,14+dy,32+dx,15+dy,31+dx,23+dy,25+dx,31+dy},P.leaf,4.4)
    k:poly({8+dx,29+dy,26+dx,29+dy,26+dx,37+dy,8+dx,37+dy},P.linen,function(u,v,x) return x%2==0 and 6 or 4.8 end) end) end g(20,6) g(-2,0) end)
local sheet=Image(W*6,H*5,ColorMode.RGB); for i,im in ipairs(done) do sheet:drawImage(im,Point(((i-1)%6)*W,((i-1)//6)*H)) end
L.save("_items_overview",W*6,H*5,{{"items",sheet}})
print(#done)
