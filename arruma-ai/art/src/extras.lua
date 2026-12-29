-- Containers (4 fill states), sleeping cat animation, UI kit, app icon
local L = dofile((ROOT or "C:/Users/gamba/Documents/github/games/arruma-ai").."/art/src/lib.lua")
local P,rnd,noise,hash = L.P,L.rnd,L.noise,L.hash
local floor,sin,cos,abs,max,min = math.floor,math.sin,math.cos,math.abs,math.max,math.min
local function grain(l,s) return function(u,v) return l+(noise(u/12,v/1.7,s)-.5)*1.4 end end
local function up(im,k) local o=im:clone(); o:resize(im.width*k,im.height*k); return o end
local W,H=88,98
local function bin(name,cx,cy,fn) local fr={} for f=0,3 do L.seed(9) local c=L.new(W,H,cx,cy); fn(c,f); if name=='clothes' then local d=c:like() d:blit(c,0,22) c=d end fr[#fr+1]=c:image(.15) end
  L.save("bin_"..name,W,H,{{name,fr}},"assets/art/bins/"..name..".png",4) end
-- bookcase
bin("books",34,56,function(c,f)
  c:obj(function(k) k:box(0,48,0,20,0,4,P.wood,5,3.6,3) k:R(0,48,20,0,38,P.wood,grain(4.4,3)) k:Lf(0,20,48,0,38,P.wood,grain(3.2,4)) k:T(0,48,0,20,38,P.wood,grain(5.8,5))
    k:R(3,45,20,4,34,P.dark,function(u,v) return v>26 and 1.2 or 2 end)
    for a=0,47 do k:add(k.cx+a-20,k.cy+floor((a+20)/2)-38,1) end end)
  local rs={P.red,P.teal,P.gold,P.blue,P.rose,P.leaf,P.violet,P.linen,P.navy}; local n=f*3; local a=4
  for i=1,n do local w=({5,4,5,4,5,4,4,5,4})[i]; local h=({25,22,27,20,26,23,27,21,24})[i]
    c:R(a,a+w,20,4,4+h,rs[i],function(u,v) if v>h*.68 and v<h*.68+2 then return 6.2,P.gold end if v>h-1.2 then return 6 end return u<1 and 5.6 or u>=w-1 and 2.8 or 4.4 end); a=a+w end
  if n==0 then c:R(8,40,20,16,17,P.dark,2.6) end
  c:obj(function(k) local x,y=k:pt(34,9,38); k:poly({x-5,y-8,x+5,y-8,x+4,y+1,x-4,y+1},P.red,function(u) return u<.3 and 5.6 or 4 end) k:bush(x,y-13,8,6,26,P.leaf,2.6,6.2) end) end)
-- toy chest
bin("toys",36,55,function(c,f)
  c:obj(function(k) for i=0,14 do local t=i/14; k:R(0,48,-2-t*4,22+t*16,24+t*16,P.red,3.2+t*2.4) end k:R(4,44,-5.5,25,36,P.red,3.4) end)
  c:obj(function(k) k:box(0,48,0,22,0,24,P.red,2,function(u,v) if v<3 or v>21 then return 5.4,P.gold end if u<3 or u>45 or (u>21 and u<27) then return 5,P.gold end if u>9 and u<17 or u>31 and u<39 then local x=(u%22)-13+0; if abs((u>24 and u-35 or u-13))+abs(v-12)<4.5 then return 6.4,P.linen end end return 4.2+(noise(u/10,v/2,3)-.5) end,function(u,v) if v<3 or v>21 or u<2.5 or u>19.5 then return 4,P.gold end return 3+(noise(u/10,v/2,3)-.5) end)
    k:T(3,45,3,19,24,P.dark,1.4) k:R(22,26,22,13,19,P.ink,4) end)
  if f>=2 then c:obj(function(k) local x,y=k:pt(38,9,26); k:ball(x,y-5,9,9,P.blue,2.6,5.8,function(u,v,xx,yy,l) if abs(u+v*.4)<.28 then return l+.6 end return l end) end) end
  if f>=3 then c:obj(function(k) local x,y=k:pt(24,9,26); k:box(20,30,6,16,26,38,P.gold,6,4.8,3.6) end) end
  if f>=1 then c:obj(function(k) local x,y=k:pt(11,10,26); k:ball(x-9,y-5,4,3,P.wood,3,5) k:ball(x+9,y-5,4,3,P.wood,3,5) k:ball(x,y-6,8.5,8.5,P.linen,4,6.8) k:ball(x,y-4,5.8,5,P.rose,6,6.8) k:rows(x-3,y-5,{"k....k","k....k"},{k={P.ink,1.4}}) end) end
  c:R(0,48,22,21,24,P.gold,5.6) end)
-- laundry basket
bin("clothes",0,0,function(c,f)
  c:obj(function(k) k:poly({14,30,74,30,67,66,58,71,44,73,30,71,21,66},P.gold,function(u,v,x,y) local row=floor((y-30)/4); local col=floor((x+row*3)/6); local l=(u<.25 and 4.8 or u<.65 and 4.3 or 3.2); local e=(y-30)%4; return l+((row+col)%2==0 and .7 or -.5)-(e==0 and 1 or 0)+(((x+row*3)%6)<1 and -.8 or 0) end) end)
  c:obj(function(k) k:ball(44,30,32,11,P.gold,4.6,6.2,function(u,v,x,y,l) return l+((x+y)%5<2 and -.8 or 0) end) k:ball(44,30,27,8,P.dark,1.2,2) end)
  local function cloth(x,y,rx,ry,r,s) c:obj(function(k) k:shape({x-rx,y+ry*.5,x-rx*.7,y-ry*.6,x-rx*.1,y-ry,x+rx*.6,y-ry*.7,x+rx,y+ry*.4,x+rx*.4,y+ry,x-rx*.4,y+ry*.9},r,function(u,v,xx,yy) return 5.4-v*1.6-u*.6+(noise((xx+yy)/5,yy/4,s)-.5)*2 end) end) end
  if f>=1 then cloth(34,26,18,12,P.blue,1) end if f>=2 then cloth(56,24,16,12,P.red,2) end if f>=3 then cloth(44,17,17,11,P.leaf,3) c:obj(function(k) k:shape({50,14,58,12,62,22,72,28,70,35,60,33,52,26},P.linen,function(u,v,x,y) return floor((x+y)/4)%2==0 and 6 or 5,floor((x+y)/4)%2==0 and P.linen or P.rose end) end) end
  -- front rim over the clothes
  c:obj(function(k) for x=12,76 do local u=(x+.5-44)/32; if abs(u)<1 then local y=30+math.sqrt(1-u*u)*11; for q=-4,0 do k:set(x,y+q,P.gold,5.4-u*.8+((x+q)%5<2 and -.8 or 0)-(q==0 and 1 or 0)) end end end end)
  c:obj(function(k) k:poly({38,46,50,46,50,56,44,60,38,56},P.linen,function(u) return u<.6 and 6 or 5 end) k:rows(41,49,{"a.a.a",".aaa.","..a.."},{a={P.blue,4}}) end) end)

-- sleeping calico cat, 4-frame breathing loop --------------------------------------------------
do local w,h=46,30; local fr={}
  for f=0,3 do local b=({0,.6,1.2,.6})[f+1]; local c=L.new(w,h)
    c:obj(function(k) k:ball(26,18-b*.6,17,10+b*.7,P.linen,3.4,6.6,function(u,v,x,y,l) local n=noise(x/7,y/6,12); if n>.58 and v<.4 then return l-.6,nil end return l end)
      for y=0,h-1 do for x=0,w-1 do if k:has(x,y) then local l=k.l[y*w+x]; if (x-32)^2/60+(y-11)^2/34<1 then k:set(x,y,P.gold,l-1) elseif (x-20)^2/22+(y-9)^2/16<1 then k:set(x,y,P.ink,l-2.6) end end end end end)
    c:obj(function(k) k:path({42,18,43,24,36,27,26,27,18,26},P.gold,4) k:path({42,17,42,23,36,26,26,26,18,25},P.gold,5) k:path({41,17,41,23,36,25,26,25,19,24},P.gold,4.4) end)
    c:obj(function(k) k:poly({5,17,6,8,12,13},P.ink,3.4) k:poly({15,12,20,8,21,17},P.gold,4.6) k:ball(12.5,18.5,9,7,P.linen,4.4,6.6)
      for y=10,18 do for x=3,22 do if k:has(x,y) then if x<9 and y<16 then k:set(x,y,P.ink,3.2) elseif x>15 and y<16 then k:set(x,y,P.gold,5) end end end end
      k:rows(6,18,{"k..k...k..k",".kk.....kk.","p....p....p",".....k....."},{k={P.ink,1.4},p={P.rose,4.6}}) end)
    fr[#fr+1]=c:image(.1) end
  L.save("cat_sleep",w,h,{{"cat",fr}},"assets/art/props/cat_sleep.png",4) end

-- UI kit (exported at 3x so it nine-slices at the same pixel size as the room) ----------------------
local function ui(n,c,k) local im=c.m and c:image(0) or c; L.save("ui_"..n,im.width,im.height,{{n,im}}); up(im,k or 3):saveAs(L.ROOT.."/assets/art/ui/"..n..".png") end
local function panel(n,w,h,edge,fill,le,lf,drop) local c=L.new(w,h); local hh=h-(drop or 0)
  local function rr(x,y,i) local a,b=x-i,y-i; local ww,q=w-2*i,hh-2*i; if a<0 or b<0 or a>=ww or b>=q then return false end local d=min(a,ww-1-a)+min(b,q-1-b); return d>=(i<2 and 3-i or 1) end
  if drop then for y=0,h-1 do for x=0,w-1 do if rr(x,y-drop,0) then c:out(x,y) end end end for y=0,h-1 do for x=0,w-1 do if rr(x,y-drop+1,1) then c:set(x,y,edge,le-2) end end end end
  for y=0,hh-1 do for x=0,w-1 do if rr(x,y,0) then if not rr(x,y,1) then c:out(x,y) elseif not rr(x,y,4) and edge~=fill then c:set(x,y,edge,le+((y<=1 or x<=1) and 1.4 or 0)+((y>=hh-2 or x>=w-2) and -1.4 or 0)-((x==3 or y==3) and 1 or 0)) else c:set(x,y,fill,lf+((edge==fill and y<=1) and 1.3 or 0)+((edge==fill and y>=hh-3) and -.9 or 0)) end end end end
  ui(n,c) end
panel("panel_paper",24,24,P.wood,P.linen,4,6) panel("panel_wood",24,24,P.wood,P.dark,5,3)
panel("btn_green",20,20,P.leaf,P.leaf,5,4.6,3) panel("btn_wood",20,20,P.wood,P.wood,5,4.6,3) panel("btn_cream",20,20,P.linen,P.linen,6,6,3) panel("btn_red",20,20,P.red,P.red,5,4.4,3) panel("btn_off",20,20,P.ink,P.ink,5,4.6,3)
panel("slot",24,24,P.gold,P.linen,4,5) panel("slot_ready",24,24,P.gold,P.linen,6,6.8) panel("bar_bg",12,12,P.dark,P.dark,3,2) panel("bar_fill",12,12,P.leaf,P.leaf,5,5)
local function icon(n,rows,leg) local c=L.new(16,16); c:rows(1,1,rows,leg); c:outline(); ui(n,c) end
local k={["#"]={P.linen,7},g={P.gold,5},G={P.gold,6.4},r={P.red,4.6},l={P.leaf,5},w={P.wood,4},b={P.sky,5}}
icon("ic_pause",{"","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###","..###...###"},k)
icon("ic_hint",{".....gggg.....","....gGGGGg....","...gG##GGGg...","...gG#GGGGg...","...gGGGGGGg...","...gGGGGGGg...","....gGGGGg....",".....gGGg.....",".....wwww.....",".....w##w.....",".....wwww.....","......ww......"},k)
icon("ic_back",{"","......##","....####","..######","############","#############","############","..######","....####","......##"},k)
icon("ic_restart",{"","....######..##","..##########..","..###....#####",".###....######",".##...........",".##...........",".##........##.",".###......###.","..###....###..","...########...",".....####....."},k)
icon("ic_gear",{".....####.....","..##.####.##..",".############.",".############.","..####..####..","####......####","####......####","####......####","..####..####..",".############.",".############.","..##.####.##..",".....####....."},k)
icon("ic_check",{"","...........ll","..........lll",".........lll.","ll......lll..","lll....lll...",".lll..lll....","..llllll.....","...llll......","....ll......."},k)
local star={"......GG......","......GG......",".....GGGG.....",".....GGGG.....","GGGGGGGGGGGGGG",".GGGGGGGGGGgg.","..GGGGGGGGgg..","...GGGGGGgg...","...GGGGGGgg...","..GGGGggGGgg..","..GGgg..gggg..",".GGg......ggg."}
icon("ic_star",star,k) icon("ic_star_off",star,{G={P.linen,4},g={P.linen,3}})
icon("ic_clock",{"....wwwwww....","..ww######ww..",".w####r#####w.",".w####r#####w.","w#####r######w","w#####r######w","w#####rrrr###w","w############w",".w##########w.",".w##########w.","..ww######ww..","....wwwwww...."},k)
icon("ic_lock",{"....######....","...##....##...","...##....##...","...##....##...","..gggggggggg..","..gGGGGGGGGg..","..gGGGwwGGGg..","..gGGGwwGGGg..","..gGGGGwGGGg..","..gGGGGGGGGg..","..gggggggggg.."},k)
icon("ic_leaf",{"..........lll.",".......llllll.",".....lllllll..","....llllGlll..","...llllGllll..","...lllGllll...","...llGllll....","...lGllll.....","..wGlll.......",".ww...........","ww............"},k)
icon("ic_search",{"....gggg......","..ggbbbbgg....","..gb##bbbg....",".gb##bbbbbg...",".gb#bbbbbbg...",".gbbbbbbbbg...",".gbbbbbbbbg...","..gbbbbbbg....","..ggbbbbggg...","....gggg.www..","..........www.","...........www","............w."},k)
icon("ic_box",{"......GG......","....GGGGGG....","..GGGGGGGGGG..","GGGGGGGGGGGGGG","wwGGGGGGGGGGgg","wwwwGGGGGGgggg","wwwwwwGGgggggg","wwwwwwwggggggg","wwwwwwwggggggg","wwwwwwwggggggg","..wwwwwggggg..","....wwwggg....","......wg......"},k)

-- app icon: toy chest-like crate with a book, in a warm round tile
do local c=L.new(64,64,32,26); c:poly({0,0,64,0,64,64,0,64},P.teal,function(u,v,x,y) local d=((x-32)^2+(y-30)^2)^.5; return 5.6-d/13 end)
  c:shadow(32,50,26,10,1.4)
  c:obj(function(s) s:box(0,24,0,24,0,20,P.wood,2,function(u,v) return (v%7<1 and 2.6 or 4.6) end,function(u,v) return (v%7<1 and 2 or 3.6) end) s:T(3,21,3,21,20,P.dark,1.4) end)
  c:obj(function(s) s:bush(20,22,9,8,40,P.leaf,3,6.4) end)
  c:obj(function(s) s:poly({30,8,42,11,42,33,30,30},P.red,function(u,v) return (v>.2 and v<.3) and 6 or u<.15 and 5.8 or 4.6 end) end)
  c:obj(function(s) s:ball(45,24,7,7,P.gold,3.6,6.6) end)
  c:obj(function(s) s:R(0,24,24,8,20,P.wood,function(u,v) return v>10 and 6 or v<1 and 2.6 or 4.6 end) s:Lf(0,24,24,8,20,P.wood,function(u,v) return v>10 and 5 or v<1 and 2 or 3.6 end) end)
  local im=c:image(.4); L.save("app_icon",64,64,{{"icon",im}}); up(im,8):saveAs(L.ROOT.."/icon.png") end
print("ok")
