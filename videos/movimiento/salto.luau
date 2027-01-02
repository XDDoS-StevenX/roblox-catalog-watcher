-- The jump and the kick (steps 1 and 4 of the fight of "El hueco de la foto"), faces that change and somebody who waits. Runs in ensayo.mjs and, through salto_studio.luau, in Studio.
-- LOGIC GATE. Who: a girl with a karate belt; Leo, a big boy who has taken her shoebox; the ice cream man, who was waiting for customers beside his cart.
--  Why the jump: Leo thinks he is safe, with the bench between them, and teases her; she takes the short way, one foot on the seat and over the back. Why the kick: he lifts the box where a small girl cannot reach.
--  She kicks the box, never him. Why it comes back: it flies up and falls where she has run to. Light: midday sun. Where the box comes from: in his hands from the first picture.
--  How held: with both hands by its ends; then standing on his open hand; at the end hugged with both arms. Would the town have noticed: the ice cream man does, he stops in the middle of a lick.
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local pi=math.pi local S_={people=3,blocks={1,.8,1},len=7.4}
local K=.8 local BX,CUT2,CUT3,CUT4=-1.5,2.55,3.75,5.35 S_.cuts={CUT2,CUT3,CUT4}
-- story time: the top of the jump and the kick are held a moment, like a drawing that the eye has to read
local function warp(Mo,t) return Mo.curve(t,{0,0,1.16,1.16,1.5,1.3,1.75,1.55,4.34,4.14,4.46,4.26,4.86,4.34,5.05,4.53,7.4,6.88}) end
local GIRL,LEO
local function setup(Mo)
 local function X(t) return Mo.curve(t,{0,-7.3,.2,-6.02,.4,-4.74,.6,-3.5,.8,-2.25,.95,-1.3,1.27,.25,1.62,1.9,1.8,2.1}) end
 local R=Mo.falls({{-.2,-.03,-8.0},{.2,.37,-5.5},{.6,.76,-2.95}},X,K) local L=Mo.falls({{0,.17,-6.8},{.4,.57,-4.25}},X,K)
 -- R is the foot of the ground before the bench, L the one of the seat
 local f={"x","y","pitch","free"}
 for _,r in {{.84,-2.3,.9,-.3,1},{.95,-.75,2.45,0,1},{1.06,.55,2.95,0,1},{1.27,1.5,3.15,0,1},{1.42,2.1,2.1,.2,.7},{1.6,2.3,0,.1,0},{1.66,2.3,0,0,0},{2.2,2.3,0,0,0},{3.1,2.3,0,0,0},{3.46,2.3,0,0,0}} do table.insert(R,r) end
 for _,r in {{.64,-3.5,.95,-.3,1},{.73,-2.35,1.35,.1,.6},{.8,BX-.3,.87,0,0},{.94,BX-.3,.87,-.25,0},{1.0,BX-.3,1.1,-.7,.5},{1.13,-1.35,2.5,-.6,1},{1.27,-1.0,2.95,-.6,1},{1.42,.1,2.75,-.5,1},{1.58,1.1,1.1,-.3,1},{1.7,1.2,0,0,0},{1.76,1.2,0,0,0},{2.2,1.2,0,0,0},{2.36,1.42,.28,-.1,0},{2.5,1.55,0,0,0},{3.1,1.55,0,0,0},{3.46,1.55,0,0,0}} do table.insert(L,r) end
 return {X=X,R=R,L=L,f=f} end
local FWD,BACK={.95,.35,-1.5,palm=V(-1,0,0)},{1.15,.15,1.35,palm=V(-1,0,0)} local PUMP,PULL={.8,.0,-1.25},{1.2,-.55,.65}
local GUARD={.85,-.05,-1.15} local GUARD2={.95,-.35,-.85} local LOOSE={1.45,-1.05,-.45} local SIDE={1.75,-.55,-.1}
local sn={go=.13,past=.15,settle=.32} local slow={go=.22,past=.08,settle=.3}
function S_.frame(T,M,Mo,CL,S,at) S=S or 1 at=at or C() if not S_.heads and not S_.rec then S_.rec={} for i=0,math.floor(S_.len*30) do S_.frame(i/30,M,Mo,CL,S,at) end S_.heads=Mo.calm(S_.rec) S_.rec=nil end -- the whole path of each head first, to take the jerks out
 local leo,nina,hela=M[1],M[2],M[3] local cv=Mo.curve local t=warp(Mo,T) GIRL=GIRL or setup(Mo) local SK=S*K
 local boxes,face={}, {} local w1,w3=Mo.wait(t,1.3),Mo.wait(t,4.7)
 local function P(x,y,z) return at*(V(x,y,z)*S) end
 -- NINA ------------------------------------------------------------------------------------------------------------------
 local HN=Mo.height(nina,SK)*K local q=Mo.rows(t,{"y","tip","lean","twist","turn","pitch","yawd"},{
  {0,2.42,.22,.12,0,0,.1,0},{.6,2.4,.2,.14,0,0,.12,0},{.72,2.34,.24,.2,0,0,.1,0},{.84,2.75,.2,.22,0,0,0,0},{.95,3.4,.12,.05,0,0,.05,0},{1.27,4.3,.06,.06,0,0,.0,0},{1.45,3.6,.1,.12,0,0,.1,0},{1.62,2.1,.16,.3,0,0,.2,0},{1.74,1.62,.2,.55,0,0,-.1,0},{1.9,1.68,.2,.5,0,0,-.2,0},
  {2.2,2.4,.02,.1,0,0,.1,.3},{2.45,2.5,0,.02,0,0,.2,.62},{3.05,2.5,0,.0,0,0,.2,.62},{3.4,2.5,.02,.05,.1,0,.15,.3},
  {3.66,2.36,.05,.1,.2,0,0,0},{3.86,1.85,.18,.42,.35,0,.35,0},{3.98,2.3,-.05,.1,.1,0,.2,0},{4.14,3.75,-.42,-.12,-.25,0,.2,0},{4.26,4.25,-.62,-.18,-.35,0,-.1,0},{4.34,4.3,-.64,-.18,-.35,0,-.1,0},{4.5,3.7,-.35,.1,-.1,0,.2,0},{4.68,2.2,.1,.3,0,0,-.2,0},{4.8,1.8,.15,.4,0,0,.4,0},{5.05,2.35,0,.05,0,0,.3,.1},{5.3,2.48,-.04,-.05,-.05,0,.3,.2},{5.72,2.46,-.04,-.05,-.05,0,.3,.2},{5.84,2.3,.06,.2,-.08,0,0,.35},{6.05,2.48,0,.08,-.2,0,0,.95},{6.9,2.5,0,.02,-.22,0,0,.95}})
 q.x=t<1.8 and GIRL.X(t) or cv(t,{1.8,2.1,2.1,1.95,2.5,1.9,3.46,1.9,3.66,1.75,3.86,1.7,3.98,1.85,4.14,2.05,4.26,2.1,4.34,2.12,4.5,1.95,4.68,1.75,4.8,1.72,5.05,1.9,5.3,2.1,5.72,2.15,6.9,2.15})
 local zz=-.55 q.z=zz q.yaw=-pi/2-(q.yawd or 0)
 local f=GIRL.f local R,L=Mo.rows(t,f,GIRL.R),Mo.rows(t,f,GIRL.L)
 if t>3.3 then -- the wind-up, the kick, the landing and the steps under the box
  R=Mo.rows(t,f,{{3.3,2.3,0,0,0},{3.48,2.3,0,0,0},{3.6,1.75,.45,-.1,.3},{3.72,1.15,0,0,0},{3.96,1.15,0,-.5,0},{4.02,1.3,.25,-.7,.6},{4.1,2.3,2.0,0,1},{4.18,2.75,3.5,0,1},{4.25,3.1,4.95,0,1},{4.34,3.12,5.0,0,1},{4.44,2.95,3.6,0,1},{4.58,2.6,1.3,0,1},{4.72,2.35,0,.05,0},{4.8,2.35,0,0,0},{5.84,2.35,0,0,0},{5.94,2.32,.15,-.1,.1},{6.04,2.28,0,0,0},{6.9,2.28,0,0,0}})
  L=Mo.rows(t,f,{{3.3,1.55,0,0,0},{3.74,1.55,0,0,0},{3.86,2.0,.12,0,.1},{3.9,2.1,0,0,0},{4.0,2.1,0,-.5,0},{4.06,2.05,.2,-.8,.4},{4.18,1.75,1.7,-.6,1},{4.28,1.5,2.0,-.6,1},{4.34,1.5,2.05,-.6,1},{4.5,1.4,1.5,-.4,1},{4.64,1.45,.1,-.2,.2},{4.68,1.45,0,0,0},{5.02,1.45,0,0,0},{5.15,1.6,.3,-.1,.1},{5.28,1.75,0,0,0},{6.06,1.75,0,0,0},{6.16,1.78,.13,-.1,.1},{6.26,1.8,0,0,0},{6.9,1.8,0,0,0}}) end
 local open_=cv(t,{2.2,0,2.45,1,3.4,1,3.7,0,5.0,0,5.3,1}) R.z=zz+.3*K L.z=zz-.3*K-.24*open_ local tn=cv(t,{5.84,0,6.04,1}) local tl=cv(t,{6.06,0,6.26,1}) R.yaw=-pi/2-.28*open_-.75*tn L.yaw=-pi/2+.05*open_-.55*tl R.x-=.12*tn q.R=R q.L=L
 local alive=cv(t,{6.0,0,6.2,1}) q.turn+=alive*.06*math.sin((t-6)*3.1) q.tilt=alive*cv(t,{6.1,0,6.35,.2,6.55,.17,6.85,-.1}) q.sway0=alive*cv(t,{6.05,0,6.35,.1,6.9,-.05}) q.bank=.0 q.lean+=.02*w1.lean q.roll=.04*w1.tilt*open_ q.sway=.03*w1.weight*open_+q.sway0 Mo.figure(nina,S,K,at,q)
 local ph=(t-.28)/.4*2*pi local run=math.cos(ph) -- arms against the legs
 local function arm(s) local r=Mo.between(PULL,PUMP,.5+.5*run*-s) local o=s==1
  local fly=o and {1.1,.25,1.5} or {1.0,.55,-1.5} local kick=o and {1.35,-.05,1.35} or {1.2,.1,1.45}
  local hug={.62,-.28,-.98,palm=V(-.8,0,-.6)} local up={.85,.15,-1.45,palm=V(-.4,1,0)}
  if t<.78 then return r end
  return Mo.path(t,{.78,Mo.between(PULL,PUMP,.5+.5*math.cos((.78-.28)/.4*2*pi)*-s),1.02,fly,1.32,fly,1.62,{1.6,.45,-.5},1.76,{1.7,.1,-.35},1.95,{1.6,-.3,-.6},2.25,o and GUARD or GUARD2,2.5,o and {1.25,-.75,-.75} or LOOSE,3.1,o and {1.25,-.75,-.75} or LOOSE,3.5,o and GUARD2 or GUARD,3.66,o and GUARD2 or GUARD,3.86,o and {1.35,-.7,.9} or {1.3,-.6,.95},4.02,o and {1.2,.1,-1.1} or {1.1,.3,-1.3},4.2,kick,4.36,kick,4.56,{1.6,.35,-.4},4.76,{1.6,-.2,-.6},5.05,{1.3,-.3,-1.0},5.3,up,5.72,up,5.84,hug,6.1,hug,6.9,hug}) end
 for _,s in {1,-1} do Mo.hand(nina,s,Mo.drag(function(x) local keep=t t=x ph=(t-.28)/.4*2*pi run=math.cos(ph) local a=arm(s) t=keep return V(a[1],a[2],a[3]) end,t,0,5,.7) and (function() ph=(t-.28)/.4*2*pi run=math.cos(ph) local a=arm(s) return a end)(),SK) end
 -- LEO -------------------------------------------------------------------------------------------------------------------
 local LY=pi/2+.62 local l=Mo.rows(t,{"x","tip","lean","twist","roll","pitch","dip","yawd"},{
  {0,3.75,0,.12,0,.03,-.05,.06,0},{.16,3.75,0,.02,.12,-.06,.04,.1,0},{.34,3.75,0,.16,-.12,.06,-.05,.06,0},{.52,3.75,0,.05,.1,-.05,.05,.1,0},{.72,3.75,0,.1,0,.02,0,.05,0},{1.0,3.78,0,-.05,0,0,.05,.05,0},{1.2,3.9,-.02,-.22,.05,0,.1,.12,0},{1.45,4.3,-.05,-.3,.1,0,.05,.25,0},{1.7,4.7,-.04,-.28,0,0,-.2,.22,0},{2.05,4.72,0,-.12,-.2,.05,-.25,.05,.05},
  {2.35,4.7,0,-.06,-.25,.08,-.3,.03,.1},{2.9,4.7,0,.02,-.22,.06,-.34,.03,.1},{3.4,4.7,0,-.04,-.25,.08,-.2,.03,.05},{3.9,4.7,0,-.02,-.22,.08,-.3,.06,0},{4.14,4.72,0,-.1,-.2,.08,-.1,.1,0},{4.27,4.75,-.02,-.16,-.2,.08,.0,.12,0},{4.34,4.8,-.03,-.2,-.25,.06,.05,.14,0},{4.5,5.0,-.08,-.4,-.5,.0,.1,.25,0},{4.75,5.1,-.02,-.18,-.25,0,0,.1,-.1},{5.0,5.05,0,-.02,-.1,0,.1,.04,-.35},{5.25,5.0,0,-.1,0,0,.45,.04,-.4},{5.7,4.95,0,-.05,0,0,.1,.04,-.3},{5.9,4.9,0,.04,-.05,0,-.1,.05,-.1},{6.3,4.9,0,.14,-.14,.06,-.05,.14,.1},{6.9,4.9,0,.15,-.16,.08,-.08,.15,.1}})
 l.y=Mo.height(leo,S)-l.dip l.z=-.35 l.yaw=LY+(l.yawd or 0) l.twist=-l.twist l.turn=.05*w3.turn l.sway=.04*w3.weight l.tilt=.05*w3.tilt
 local lf={"x","z","y","pitch","yaw"} local RF=Mo.rows(t,lf,{{0,3.95,-.95,0,0,LY+.1},{1.28,3.95,-.95,0,0,LY+.1},{1.4,4.6,-1.0,.25,-.1,LY+.1},{1.5,5.2,-1.0,0,0,LY+.05},{4.4,5.2,-1.0,0,0,LY+.05},{4.52,5.4,-1.0,.22,-.1,LY},{4.62,5.6,-1.0,0,0,LY},{6.9,5.6,-1.0,0,0,LY}})
 local LF=Mo.rows(t,lf,{{0,3.45,.3,0,0,LY+.35},{.3,3.45,.3,0,.0,LY+.35},{1.5,3.45,.3,0,0,LY+.35},{1.62,3.9,.3,.2,-.1,LY+.35},{1.74,4.35,.3,0,0,LY+.35},{4.64,4.35,.3,0,0,LY+.35},{4.76,4.42,.35,.15,-.1,LY+.1},{4.88,4.5,.4,0,0,LY+.1},{6.9,4.5,.4,0,0,LY+.1}}) l.R=RF l.L=LF Mo.figure(leo,S,1,at,l)
 local BH=1.18 local shake=cv(t,{0,1,.55,1,.8,0}) local wob=.16*shake*math.sin(t*15) local lift=cv(t,{1.55,0,1.72,-.12,1.98,1.04,2.1,1}) local kicked=cv(t,{4.27,0,4.33,0,4.45,1}) -- the box: two hands, then up on the far one
 local hold={BH,.05+wob*.6,-1.2,palm=V(-1,0,0)} local bob=.14*cv(t,{2.7,0,2.8,1,2.95,0,3.1,0,3.18,.7,3.36,0}) local hiR={1.5,1.6+bob,-1.15,palm=V(0,1,0)} -- twice he shakes it at her: come and get it
 local rh=t<4.27 and Mo.between(hold,hiR,lift) or Mo.path(t,{4.27,hiR,4.42,{1.75,1.5,.3},4.7,{1.6,1.2,-.7},5.0,{1.15,.55,-1.25,palm=V(0,1,0)},5.2,{1.1,.45,-1.25,palm=V(0,1,0)},5.55,{1.25,-.2,-1.0},6.0,{1.35,-1.0,-.5},6.3,{1.3,-1.1,-.35},6.9,{1.3,-1.1,-.35}})
 local lh=Mo.path(t,{1.55,{BH,.05,-1.2},1.8,{1.4,-.1,-1.25,palm=V(0,0,-1)},2.15,{1.35,-.35,-1.35,palm=V(0,0,-1)},2.4,{1.3,-.85,-.55,palm=V(-.6,0,.6)},3.5,{1.3,-.85,-.55,palm=V(-.6,0,.6)},4.1,{1.45,-.75,-.75},4.3,{1.5,-.5,-.9},4.5,{1.9,.35,-.35},4.8,{1.6,-.4,-.7},5.25,{1.45,-1.0,-.5},5.7,{1.4,-1.05,-.4},6.9,{1.4,-1.1,-.3}}) if t<1.55 then lh={BH,.05-wob*.6,-1.2} end
 Mo.hand(leo,1,rh,S) Mo.hand(leo,-1,lh,S)
 -- THE BOX ------------------------------------------------------------------------------------------------------------------
 local a,b=leo.RightHand.CFrame.Position,leo.LeftHand.CFrame.Position local T1=leo.UpperTorso.CFrame local two=CFrame.fromMatrix((a+b)*.5,T1.LookVector*-1,T1.UpVector) two=two local side=(a-b).Unit two=CFrame.fromMatrix((a+b)*.5,side:Cross(T1.UpVector).Unit*-1,T1.UpVector)
 local function onHand() local h=leo.RightHand.CFrame.Position return C(h+V(0,.43*S,0))*A(0,LY+pi/2-.15,0) end
 local box if t<1.55 then box=two elseif t<4.27 then box=two:Lerp(onHand(),math.clamp(lift,0,1)) else
  local u=t-4.27 local hug=P(3.15,2.72,-.4) -- it rises out of the picture and falls into her arms
  local D=5.78-4.27 local g=20 local vy=(2.72-5.6+.5*g*D*D)/D local x=3.34+(3.15-3.34)*math.min(1,u/D) box=C(P(x+1.1*math.sin(math.min(1,u/D)*pi),5.6+vy*u-.5*g*u*u,-.72+(.32)*math.min(1,u/D)))*A(0,LY+pi/2-.15,0)*A(0,0,-math.min(u,D)*2*pi*2/D)*A(.5*math.sin(math.min(1,u/D)*pi),0,0)
  if u>=D-.02 then local w=cv(t,{5.76,0,5.86,1}) local N=nina.UpperTorso.CFrame local h=N*C(V(0,-.22,-1.0)*SK) h=CFrame.fromMatrix(h.Position,N.LookVector*-1,N.UpVector) box=box:Lerp(h,w) end end
 boxes[1]={c=box,s=V(.88,.53,1.34),k="#e0803a"}
 -- HELA, who waits with his own cone ------------------------------------------------------------------------------------
 local seen=cv(t,{.5,0,.62,1}) local fl=cv(t,{1.2,0,1.4,1,2.2,1,2.8,.35,4.1,.35,4.25,1,5.3,1,6.0,0}) local calm=1-seen
 local hq={x=-3.6+.1*w1.weight*(1-.6*seen),z=-4.6,yaw=pi-.1,y=Mo.height(hela,S)-.04,lean=.03+.05*w1.lean*calm-.16*fl,sway=.05*w1.weight*(1-.5*seen),roll=-.04*w1.weight,twist=.06*w1.turn*calm+.18*cv(t,{.5,0,.7,1,1.3,0,1.6,-1,5.3,-1,6,-.5}),tilt=.1*w1.tilt*calm+.08*cv(t,{6,0,6.3,1}),pitch=-.03+.06*w1.pitch*calm}
 local hst=cv(t,{1.22,0,1.36,1}) local up=math.sin(math.clamp((t-1.22)/.14,0,1)*pi)*.16 hq.z-=.35*hst hq.R={x=-4.1,y=0,z=-4.65,yaw=pi+.25} hq.L={x=-3.08,y=up,z=-4.5-.6*hst,yaw=pi-.3}
 local wk=cv(t,{5.0,0,6.25,1}) if t>5.0 then local function HX(x) return cv(x,{5.0,-3.6,6.25,-.2}) end hq.x=HX(t) hq.z=-4.6+.85*wk local be=1-cv(t,{5.0,0,5.35,1}) hq.yaw=pi-.1+(pi/2-.25)*cv(t,{5.0,0,5.45,1})-.75*cv(t,{5.95,0,6.4,1}) hq.lean=hq.lean*be+.1*math.sin(wk*pi)+.1*cv(t,{6.1,0,6.4,1}) hq.twist*=be hq.y-=.06*math.sin(wk*pi)
  local function ft(list,z0,z1,y0,y1,a,b,c,d) local r=Mo.rows(t,{"x","y","pitch","free"},Mo.falls(list,HX,.8)) r.z=z0+(z1-z0)*cv(t,{a,0,b,.5,c,.5,d,1}) r.yaw=y0+(y1-y0)*cv(t,{a,0,b,1}) r.free*=.5 return r end
  hq.R=ft({{0,5.06,-4.1},{5.34,5.6,-1.95},{5.86,9,-.65}},-4.65,-3.45,pi+.25,pi*1.5-.35,5.06,5.34,5.6,5.86) hq.L=ft({{0,5.3,-3.08},{5.6,5.86,-.85},{6.12,9,.3}},-5.1,-4.1,pi-.3,pi*1.5-.6,5.3,5.6,5.86,6.12) end Mo.figure(hela,S,1,at,hq)
 local lick=cv(t,{.12,0,.42,1,2.5,1,2.9,.25}) Mo.hand(hela,1,Mo.between(Mo.between({1.0,-.35,-1.15},{.42,.42,-1.28},lick),{1.75,.3,-.55},cv(t,{6.0,0,6.3,1.06,6.5,1,6.9,.94})),S) -- he raises his cone to her Mo.hand(hela,-1,Mo.between(Mo.between({1.35,-1.0,-.35},{1.2,-.85,-.55},.5+.5*w1.hand),{1.45,.1,-.95},fl),S)
 local cone=C(hela.RightHand.CFrame.Position-V(0,.02*S,0))*A(.25*lick,0,0)
 -- LOOKS AND FACES: the eyes go first -------------------------------------------------------------------------------------
 local hl,hn,hh=leo.Head.CFrame.Position,nina.Head.CFrame.Position,hela.Head.CFrame.Position local bp=box.Position local cam=P(2,4,12)
 local palm_=leo.RightHand.CFrame.Position local function pick(x,list) local r=list[2] for i=3,#list,2 do if x>=list[i] then r=list[i+1] end end return r end
 local LN={0,hn,2.9,bp,3.25,hn,4.0,hn,4.27,bp,4.5,palm_,5.05,palm_,5.3,bp,5.95,hn,6.4,P(3.5,.5,1.5)} local NL={0,hl,2.45,bp,3.12,hl,3.5,bp,4.9,bp,5.85,bp,6.38,hh}
 local HE={0,P(-1+2*w1.eyes,3.6+1.5*w1.eyesY,4),.12,cone.Position,.52,hn,2.5,bp,3.3,hn,4.3,bp,5.9,hn}
 local function head(m,list,w,Sx) local f=function(x) return pick(x,list) end local p=Mo.drag(f,t,.05,3.4,.75) Mo.look(m,p,w,Sx) end
 head(leo,LN,cv(t,{0,.75,2.5,.75,2.7,.55,3.6,.55,4.0,.75,5.0,.8,6.3,.6}),S) head(nina,NL,cv(t,{0,.5,1.1,.35,1.7,.7,4.0,.7,4.2,.6,5.8,.7,6.1,.35,6.4,.55}),SK) head(hela,HE,.8,S)
 if S_.rec then local o={} for i=1,3 do o[i]=(at:Inverse()*M[i].Head.CFrame).Rotation end table.insert(S_.rec,o) return end for i=1,3 do Mo.headAt(M[i],S_.heads[i],T,at) end
 face[1]=Mo.face(t,{0,"tease",1.0,"shock",1.85,"smug",4.17,"shock",4.95,"puzzled",5.5,"shock",5.98,"sorry"},{.55,1.0,1.86,2.95,3.3,4.95,5.22,5.98,6.5})
 face[2]=Mo.face(t,{0,"stern",.72,"effort",1.5,"stern",2.52,"puzzled",3.08,"idea",3.7,"stern",4.02,"effort",4.5,"stern",4.95,"scared",5.82,"joy",6.15,"tender",6.62,"joy"},{.5,1.72,2.5,3.1,3.6,4.8,6.6})
 face[3]=Mo.face(t,{0,"bored",.56,"puzzled",1.0,"shock",2.6,"scared",4.28,"shock",5.95,"joy"},{.3,1.9,2.6,3.5,5.2,5.95})
 Mo.gaze(leo,pick(t+.04,LN),face[1]) Mo.gaze(nina,pick(t+.04,NL),face[2]) Mo.gaze(hela,pick(t+.04,HE),face[3])
 for i,o in face do o.jaw=o.JawDrop or 0 o.angry=o.LeftBrowLowerer or 0 o.up=o.LeftOuterBrowRaiser or 0 o.shut=o.RightEyeClosed or 0 end
 -- the bench, for the rehearsal
 local bench=C(BX*S,0,-.55*S)*A(0,pi,0) for _,b_ in {{.433,.173,3.9,.691,.78,0,0},{.433,.173,3.9,.258,.78,0,0},{.433,.173,3.9,-.176,.78,0,0},{.433,.173,3.9,-.304,1.201,0,-1.23},{.433,.173,3.9,-.447,1.61,0,-1.23},{.433,.173,3.9,-.59,2.018,0,-1.23},{1.3,.69,.433,.258,.347,1.73,0},{1.3,.69,.433,.258,.347,-1.73,0}} do table.insert(boxes,{c=bench*C(V(b_[4],b_[5],b_[6])*S)*A(0,0,b_[7]),s=V(b_[1],b_[2],b_[3]),k="#a5542a"}) end
 local cm if T<CUT2 then local z=cv(T,{0,0,CUT2,1}) cm={V(-.15+1.25*z,3.9,13),V(-.15+1.25*z,3.3,-.5),11-.9*z} elseif T<CUT3 then local z=cv(T,{CUT2,0,CUT3,1}) cm={V(3.5+.2*z,3.4,9),V(3.35,4.0,-.5),6.9-.5*z} elseif T<CUT4 then local z=cv(T,{CUT3,0,CUT4,1}) cm={V(3.05,3.3,13),V(3.1,3.75,-.5),8.0-.3*z} else local z=cv(T,{CUT4,0,7.4,1}) cm={V(3.35,4.2,12),V(2.85,3.35,-.6),9.2-.8*z} end
 return {props={cone},boxes=boxes,face=face,cam=cm,t=t,box=box} end
return S_
