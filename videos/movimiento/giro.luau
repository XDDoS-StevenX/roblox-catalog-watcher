-- The spinning ninja kick of "El hueco de la foto" (Steven, 1 Jan 2027: "una patada ninja giratoria para un toque gracioso y de eso caian las fotos"). First the jump of salto.luau, then this.
-- Same frame(T,{thief,girl,uncle},Mo,CL,S,at) as salto.luau; gives also lid (like box: where the closed box would be) and paper (the cutout that lands on his face).
-- LOGIC GATE. Why the kick: he lifts the box where she cannot reach and laughs at her. She is small, so she needs the turn to get up there. Her foot lands in his belly, flat, like a push:
--  the box jumps out of his hand, he folds, shoots off like a spinning top and lands sitting. Nobody is hurt: he is only dizzy. The box falls on his head like a hat; what was inside rains; one piece lands on his face.
--  The held pose (S_.hit, story S_.hitT) is the hole of the mayor's photo: one leg straight, the other knee tucked, the body leaning back, face and belt to the camera.
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local pi=math.pi local S_={people=3,blocks={1,.8,1},len=9}
local K=.8 local HIT=4.32 local BX,CUT2,CUT3,CUT4=-1.5,2.55,3.5,5.2 S_.hit=4.8 S_.hat=.95 S_.cuts={CUT2,CUT3,CUT4}
-- story time: the top of the jump and the kick are held a moment, like a drawing that the eye has to read
local function warp(Mo,t) return Mo.curve(t,{0,0,1.16,1.16,1.5,1.3,1.75,1.55,4.5,4.3,4.6,4.345,5.14,4.385,5.26,4.46,9,8.2}) end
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
local function off(Y,f,r) return V(-math.sin(Y)*f+math.cos(Y)*r,0,-math.cos(Y)*f-math.sin(Y)*r) end -- f ahead and r to the right of somebody who looks to Y
local sn={go=.13,past=.15,settle=.32} local slow={go=.22,past=.08,settle=.3}
function S_.frame(T,M,Mo,CL,S,at) S=S or 1 at=at or C() if not S_.heads and not S_.rec then S_.rec={} for i=0,math.floor(S_.len*30) do S_.frame(i/30,M,Mo,CL,S,at) end S_.heads=Mo.calm(S_.rec) S_.rec=nil end -- the whole path of each head first, to take the jerks out
 local leo,nina,hela=M[1],M[2],M[3] local cv=Mo.curve local t=warp(Mo,T) GIRL=GIRL or setup(Mo) local SK=S*K
 local boxes,face={}, {} local w1,w3=Mo.wait(t,1.3),Mo.wait(t,4.7)
 local function P(x,y,z) return at*(V(x,y,z)*S) end
 -- NINA ------------------------------------------------------------------------------------------------------------------
 local HN=Mo.height(nina,SK)*K local q=Mo.rows(t,{"y","tip","lean","twist","turn","pitch","yawd"},{
  {0,2.42,.22,.12,0,0,.1,0},{.6,2.4,.2,.14,0,0,.12,0},{.72,2.34,.24,.2,0,0,.1,0},{.84,2.75,.2,.22,0,0,0,0},{.95,3.4,.12,.05,0,0,.05,0},{1.27,4.3,.06,.06,0,0,.0,0},{1.45,3.6,.1,.12,0,0,.1,0},{1.62,2.1,.16,.3,0,0,.2,0},{1.74,1.62,.2,.55,0,0,-.1,0},{1.9,1.68,.2,.5,0,0,-.2,0},
  {2.2,2.4,.02,.1,0,0,.1,.3},{2.45,2.5,0,.02,0,0,.2,.62},{3.05,2.5,0,.0,0,0,.2,.62},{3.4,2.5,.02,.05,.1,0,.15,.3},
  {3.52,2.2,.1,.15,.1,0,.1,-.3},{3.64,1.72,.25,.35,.2,0,.0,-.55},{3.76,2.5,.0,.1,0,0,0,.5},{3.92,3.6,0,0,0,0,0,2.6},{4.08,3.95,0,0,0,0,0,4.9},{4.24,3.8,0,0,0,0,0,7.1},{4.32,3.68,0,0,0,0,0,7.55},{4.39,3.66,0,0,0,0,0,7.58},{4.52,3.3,.1,0,0,0,0,7.3},{4.68,2.3,.1,0,0,0,0,6.9},{4.8,1.75,.2,0,0,0,0,6.75},{5.05,2.4,.0,.0,0,0,.1,6.75},{7.7,2.48,0,0,0,0,.1,6.75}})
 q.x=t<1.8 and GIRL.X(t) or cv(t,{1.8,2.1,2.1,1.95,2.5,1.9,3.3,1.9,3.64,1.7,3.8,1.75,4.1,1.95,4.32,2.0,4.39,2.03,4.55,1.95,4.8,1.9,5.05,1.9,7.7,1.9})
 q.bank=cv(t,{3.7,0,3.95,-.12,4.18,-.25,4.32,-.95,4.39,-.98,4.6,-.35,4.75,0})
 local zz=-.55 q.z=zz+cv(t,{3.3,0,3.64,.35,3.76,1.05,4.2,1.05,4.32,.72,4.42,.7,4.75,.32}) -- round the arm that holds the box, on the side of the camera
 q.yaw=-pi/2-(q.yawd or 0)
 local f=GIRL.f local R,L=Mo.rows(t,f,GIRL.R),Mo.rows(t,f,GIRL.L)
 local fly=cv(t,{3.7,0,3.84,1,4.5,1,4.72,0})
 if t>3.3 then -- she gathers herself, spins with her knees up, one leg shoots out, lands
  R=Mo.rows(t,f,{{3.3,2.3,0,0,0},{3.66,2.3,0,0,0},{3.72,2.3,.05,-.6,.2},{3.8,2.25,.5,-.7,1},{4.5,2.35,.9,-.4,1},{4.7,2.4,0,.05,0},{4.78,2.4,0,0,0},{7.7,2.4,0,0,0}})
  L=Mo.rows(t,f,{{3.3,1.55,0,0,0},{3.4,1.35,.2,-.1,.1},{3.5,1.1,0,0,0},{3.68,1.1,0,-.3,0},{3.76,1.2,.2,-.8,.6},{3.86,1.5,.9,-.6,1},{4.5,2.2,1.6,-.4,1},{4.74,1.45,0,.05,0},{4.82,1.45,0,0,0},{7.7,1.45,0,0,0}}) end
 R.z=zz+.3*K+cv(t,{3.72,0,3.82,.32}) L.z=zz-.3*K-.24*cv(t,{2.2,0,2.45,1,3.4,1,3.5,0,4.6,0,4.8,1})+cv(t,{3.4,0,3.5,.35})
 local open_=cv(t,{2.2,0,2.45,1,3.4,1,3.7,0,4.6,0,4.8,1})   q.R=R q.L=L
 if fly>0 then local Y=q.yaw -- in the air the feet go with the body
   local function near(F,f_,r,y) local p=off(Y,f_*K,r*K) F.x+=(q.x+p.X-F.x)*fly F.z+=(q.z+p.Z-F.z)*fly F.y+=(q.y+y*K-F.y)*fly F.free=math.max(F.free or 0,fly) F.yaw=Y end
   near(R,.5,.3-.25*cv(t,{4.15,0,4.32,1}),-2.15+.5*cv(t,{4.15,0,4.32,1})) near(L,.35,-.3,-2.3) local ex=cv(t,{4.17,0,4.31,1,4.4,1,4.52,0}) L.x+=(4.4-L.x)*ex L.y+=(3.05-L.y)*ex L.z+=(-.42-L.z)*ex end
 q.sway0=0 q.lean+=.02*w1.lean q.roll=.04*w1.tilt*open_ q.sway=.03*w1.weight*open_+q.sway0 Mo.figure(nina,S,K,at,q)
 local ph=(t-.28)/.4*2*pi local run=math.cos(ph) -- arms against the legs
 local function arm(s) local r=Mo.between(PULL,PUMP,.5+.5*run*-s) local o=s==1
  local fly=o and {1.1,.25,1.5} or {1.0,.55,-1.5} local kick=o and {1.35,-.05,1.35} or {1.2,.1,1.45}
  local hug={.62,-.28,-.98,palm=V(-.8,0,-.6)} local up={.85,.15,-1.45,palm=V(-.4,1,0)}
  if t<.78 then return r end
  return Mo.path(t,{.78,Mo.between(PULL,PUMP,.5+.5*math.cos((.78-.28)/.4*2*pi)*-s),1.02,fly,1.32,fly,1.62,{1.6,.45,-.5},1.76,{1.7,.1,-.35},1.95,{1.6,-.3,-.6},2.25,o and GUARD or GUARD2,2.5,o and {1.25,-.75,-.75} or LOOSE,3.1,o and {1.25,-.75,-.75} or LOOSE,3.44,o and GUARD2 or GUARD,3.64,o and {1.5,-.3,-.9} or {1.5,-.5,.7},3.8,{.75,-.15,-.95},4.16,{.7,-.1,-.95},4.32,o and {1.95,.5,-.1} or {.75,-.25,-.95},4.4,o and {1.95,.55,-.1} or {.72,-.25,-.95},4.62,{1.75,.2,-.4},4.8,{1.6,-.2,-.6},5.05,o and {1.0,.1,-1.35} or {.95,-.35,-1.0},7.7,o and {1.0,.1,-1.35} or {.95,-.35,-1.0}}) end
 for _,s in {1,-1} do Mo.hand(nina,s,Mo.drag(function(x) local keep=t t=x ph=(t-.28)/.4*2*pi run=math.cos(ph) local a=arm(s) t=keep return V(a[1],a[2],a[3]) end,t,0,5,.7) and (function() ph=(t-.28)/.4*2*pi run=math.cos(ph) local a=arm(s) return a end)(),SK) end
 -- LEO -------------------------------------------------------------------------------------------------------------------
 local LY=pi/2+.62 local l=Mo.rows(t,{"x","tip","lean","twist","roll","pitch","dip","yawd"},{
  {0,3.75,0,.12,0,.03,-.05,.06,0},{.16,3.75,0,.02,.12,-.06,.04,.1,0},{.34,3.75,0,.16,-.12,.06,-.05,.06,0},{.52,3.75,0,.05,.1,-.05,.05,.1,0},{.72,3.75,0,.1,0,.02,0,.05,0},{1.0,3.78,0,-.05,0,0,.05,.05,0},{1.2,3.9,-.02,-.22,.05,0,.1,.12,0},{1.45,4.3,-.05,-.3,.1,0,.05,.25,0},{1.7,4.7,-.04,-.28,0,0,-.2,.22,0},{2.05,4.72,0,-.12,-.2,.05,-.25,.05,.05},
  {2.35,4.7,0,-.06,-.25,.08,-.3,.03,.1},{2.9,4.7,0,.02,-.22,.06,-.34,.03,.1},{3.4,4.7,0,-.04,-.25,.08,-.2,.03,.05},{3.7,4.7,0,.04,-.2,.08,-.3,.03,.1},{3.95,4.72,0,-.12,0,0,.1,.08,.05},{4.2,4.8,-.03,-.16,0,0,.1,.12,0},{4.3,4.85,0,0,0,0,.1,.1,0}})
 l.y=Mo.height(leo,S)-l.dip l.z=-.35 l.yaw=LY+(l.yawd or 0) l.twist=-l.twist l.turn=.05*w3.turn l.sway=.04*w3.weight l.tilt=.05*w3.tilt
 local lf={"x","z","y","pitch","yaw"} local RF=Mo.rows(t,lf,{{0,3.95,-.95,0,0,LY+.1},{1.28,3.95,-.95,0,0,LY+.1},{1.4,4.6,-1.0,.25,-.1,LY+.1},{1.5,5.2,-1.0,0,0,LY+.05},{7.7,5.2,-1.0,0,0,LY+.05}})
 local LF=Mo.rows(t,lf,{{0,3.45,.3,0,0,LY+.35},{1.5,3.45,.3,0,0,LY+.35},{1.62,3.9,.3,.2,-.1,LY+.35},{1.74,4.35,.3,0,0,LY+.35},{7.7,4.35,.3,0,0,LY+.35}}) l.R=RF l.L=LF
 local SPIN=cv(t,{4.42,0,4.52,.8,4.75,8.0,4.95,12.2,5.12,4*pi}) -- two turns like a top
 if t>4.27 then local H=Mo.height(leo,S) local diz=cv(t,{5.1,0,5.3,1,5.7,1,6.2,.25,6.6,0}) local hitbox=cv(t,{5.7,0,5.76,1,5.95,-.25,6.15,0})
  local z_=Mo.rows(t,{"x","y","tip","lean","pitch","yawd","bank"},{{4.27,4.85,H-.1,0,0,0,0,0},{4.32,5.25,H-.02,.05,.15,.1,-.2,0},{4.345,5.6,H+.12,.12,.4,.1,-.3,0},{4.385,5.7,H+.2,.14,.45,.1,-.3,0},{4.5,6.2,H+.5,.05,.25,0,0,-.1},{4.7,6.7,H+.55,-.1,0,0,0,.12},{4.88,7.05,2.5,-.2,.1,0,.1,0},{4.98,7.2,1.6,-.3,.3,-.1,.15,0},{5.1,7.3,1.66,-.22,.1,.1,.15,0},{5.3,7.45,1.58,-.18,.05,0,.3,0},{7.7,7.45,1.58,-.18,.05,0,.3,0}})
  for n,v in z_ do l[n]=v end l.y-=.05*math.max(0,hitbox) l.twist=0 l.turn=0 l.roll=.2*diz*math.sin((t-5.1)*8.5) l.lean+=.13*diz*math.cos((t-5.1)*8.5)+.14*math.max(0,hitbox) l.tilt=.22*diz*math.sin((t-5.1)*8.5-.7)+cv(t,{6.95,0,7.25,.16,7.65,.12,7.95,-.1}) l.sway=0 l.yaw=LY+l.yawd+SPIN
  local up=cv(t,{4.3,0,4.345,1}) local sit=cv(t,{4.74,0,4.96,1}) local Y=l.yaw for n,r in {R=.32,L=-.32} do local F=l[n] local a=off(Y,1.15,r) local b=off(Y,1.95,r*2.3) local p=a:Lerp(b,sit) local y=(l.y-2.45+.22*(r>0 and 1 or -1)*(1-sit)) y+=(.34+(n=="R" and .1*math.max(0,hitbox) or .05*math.max(0,hitbox))-y)*sit F.x+=(l.x+p.X-F.x)*up F.z+=(l.z+p.Z-F.z)*up F.y+=(y-F.y)*up F.yaw=Y F.free=up end end Mo.figure(leo,S,1,at,l)
 local BH=1.18 local shake=cv(t,{0,1,.55,1,.8,0}) local wob=.16*shake*math.sin(t*15) local lift=cv(t,{1.55,0,1.72,-.12,1.98,1.04,2.1,1}) -- the box: two hands, then up on the far one
 local hold={BH,.05+wob*.6,-1.2,palm=V(-1,0,0)} local bob=.14*cv(t,{2.7,0,2.8,1,2.95,0,3.1,0,3.18,.7,3.36,0}) local hiR={1.5,1.6+bob,-1.15,palm=V(0,1,0)} -- twice he shakes it at her: come and get it
 local P_=V(0,1,0) local rh=t<4.27 and Mo.between(hold,Mo.between(hiR,{1.55,1.95,-.6,palm=P_},cv(t,{3.55,0,3.8,1})),lift) or Mo.path(t,{4.27,{1.55,1.95,-.6,palm=P_},4.345,{1.75,1.35,-.6},4.385,{1.8,1.35,-.6},4.5,{2.0,1.2,-.1},4.64,{2.45,.4,.1},4.84,{2.45,.45,.1},4.98,{1.7,-.9,.4},5.12,{1.5,-1.3,.55},6.25,{1.5,-1.3,.55},6.62,{1.0,-.9,-.9,palm=P_},6.85,{.5,-.45,-1.25,palm=P_},7.05,{.45,-.05,-1.4,palm=V(-.5,.3,1)},7.7,{.45,.05,-1.4,palm=V(-.5,.3,1)},8.2,{.5,.0,-1.35,palm=V(-.5,.3,1)}})
 local lh=Mo.path(t,{1.55,{BH,.05,-1.2},1.8,{1.4,-.1,-1.25,palm=V(0,0,-1)},2.15,{1.35,-.35,-1.35,palm=V(0,0,-1)},2.4,{1.3,-.85,-.55,palm=V(-.6,0,.6)},3.75,{1.3,-.85,-.55,palm=V(-.6,0,.6)},4.1,{1.5,-.35,-.9},4.27,{1.6,-.4,-.7},4.345,{2.0,-.2,.55},4.385,{2.05,-.1,.6},4.5,{2.3,.2,.3},4.64,{2.45,.4,.1},4.84,{2.45,.45,.1},4.98,{1.7,-.9,.4},5.12,{1.5,-1.3,.55},7.7,{1.5,-1.3,.55}}) if t<1.55 then lh={BH,.05-wob*.6,-1.2} end
 Mo.hand(leo,1,rh,S) Mo.hand(leo,-1,lh,S)
 -- THE BOX ------------------------------------------------------------------------------------------------------------------
 local a,b=leo.RightHand.CFrame.Position,leo.LeftHand.CFrame.Position local T1=leo.UpperTorso.CFrame local two=CFrame.fromMatrix((a+b)*.5,T1.LookVector*-1,T1.UpVector) two=two local side=(a-b).Unit two=CFrame.fromMatrix((a+b)*.5,side:Cross(T1.UpVector).Unit*-1,T1.UpVector)
 local function onHand() local h=leo.RightHand.CFrame.Position return C(h+V(0,.43*S,0))*A(0,LY+pi/2-.15,0) end
 local box if t<1.55 then box=two elseif t<4.27 then box=two:Lerp(onHand(),math.clamp(lift,0,1)) else
  box=onHand() end
 local lid,paper=box,nil if t>=4.3 then local u=t-4.3 local D=5.72-4.3 -- up out of the picture, and down on his head, upside down, like a hat. The lid goes its own way
  local hd=leo.Head.CFrame local onHead=hd*C(0,S_.hat*S,0)*A(.1,.35,pi-.1) local from=S_.from or C(3.5*S,5.6*S,-.72*S) local k=math.min(1,u/D) local to=onHead.Position
  if t>=5.72 then box=onHead else local g=17 local x=at:Inverse()*to/S local p0=V(3.55,5.6,-.72) local vy=(x.Y-p0.Y+.5*g*D*D)/D box=at*C(V(p0.X+(x.X-p0.X)*k,p0.Y+vy*u-.5*g*u*u,p0.Z+(x.Z-p0.Z)*k)*S)*(A(0,LY+pi/2-.15,0):Lerp(onHead.Rotation*A(0,0,pi),k))*A(.35*math.sin(k*pi),0,-k*3*pi) end
  local v=math.min(u,1.54) local ly=math.max(-.2,5.6+6.2*v-.5*13*v*v) lid=at*C(V(3.55+1.6*v,ly,-.72-1.1*v)*S)*A(0,LY+pi/2-.15+1.2*v,0)*A(ly>-.2 and v*7 or 0,0,0)
  -- the piece that finds his face: it swings down, sticks a moment, slides off into his hand
  local face_=hd*C(0,.02*S,-.68*S) local air=cv(t,{5.3,0,6.15,1}) local sl=cv(t,{6.45,0,6.8,1}) local h=leo.RightHand.CFrame.Position local e=C(h+V(0,.58*S,0))*(hd.Rotation)
  if t>5.0 then local w=(1-air) paper=(face_+V(.9*math.sin(t*6)*w+1.1*w,6.5*w,.5*w)*S)*A(.7*w*math.sin(t*7),.5*w*math.sin(t*5),.6*w*math.sin(t*6+1)) if sl>0 then paper=paper:Lerp(e,sl)*C(0,0,-.25*math.sin(sl*pi)*S) end paper=paper*A(0,pi,0) end end
 boxes[1]={c=box,s=V(.88,.53,1.34),k="#e0803a"} boxes[2]={c=lid*C(0,.24*S,0),s=V(.94,.14,1.4),k="#b85f22"} boxes[3]={c=paper or C(0,-90,0),s=V(.75,.95,.03),k="#ffffff"}
 -- HELA, who waits with his own cone ------------------------------------------------------------------------------------
 local seen=cv(t,{.5,0,.62,1}) local fl=cv(t,{1.2,0,1.4,1,2.2,1,2.8,.35,3.7,.35,3.95,1,7.7,1}) local calm=1-seen
 local hq={x=-3.6+.1*w1.weight*(1-.6*seen),z=-4.6,yaw=pi-.1,y=Mo.height(hela,S)-.04,lean=.03+.05*w1.lean*calm-.16*fl,sway=.05*w1.weight*(1-.5*seen),roll=-.04*w1.weight,twist=.06*w1.turn*calm+.18*cv(t,{.5,0,.7,1,1.3,0,1.6,-1,5.3,-1,6,-.5}),tilt=.1*w1.tilt*calm+.08*cv(t,{6,0,6.3,1}),pitch=-.03+.06*w1.pitch*calm}
 local hst=cv(t,{1.22,0,1.36,1}) local up=math.sin(math.clamp((t-1.22)/.14,0,1)*pi)*.16 hq.z-=.35*hst hq.R={x=-4.1,y=0,z=-4.65,yaw=pi+.25} hq.L={x=-3.08,y=up,z=-4.5-.6*hst,yaw=pi-.3}
  Mo.figure(hela,S,1,at,hq)
 local lick=cv(t,{.12,0,.42,1,2.5,1,2.9,.25}) Mo.hand(hela,1,Mo.between(Mo.between({1.0,-.35,-1.15},{.42,.42,-1.28},lick),{1.75,.3,-.55},0),S)
 Mo.hand(hela,-1,Mo.between(Mo.between({1.35,-1.0,-.35},{1.2,-.85,-.55},.5+.5*w1.hand),{1.45,.1,-.95},fl),S)
 local cone=C(hela.RightHand.CFrame.Position-V(0,.02*S,0))*A(.25*lick,0,0)
 -- LOOKS AND FACES: the eyes go first -------------------------------------------------------------------------------------
 local hl,hn,hh=leo.Head.CFrame.Position,nina.Head.CFrame.Position,hela.Head.CFrame.Position local bp=box.Position local cam=P(2,4,12)
 local palm_=leo.RightHand.CFrame.Position local function pick(x,list) local r=list[2] for i=3,#list,2 do if x>=list[i] then r=list[i+1] end end return r end
 local LN={0,hn,2.9,bp,3.25,hn,4.27,hn,4.9,cam,5.5,bp,5.78,cam,6.0,P(7.45,7,1.2),6.85,paper and paper.Position or cam,7.72,cam} local NL={0,hl,2.45,bp,3.12,hl}
 local HE={0,P(-1+2*w1.eyes,3.6+1.5*w1.eyesY,4),.12,cone.Position,.52,hn,2.5,bp,3.3,hn,4.35,hl}
 local function head(m,list,w,Sx) local f=function(x) return pick(x,list) end local p=Mo.drag(f,t,.05,3.4,.75) Mo.look(m,p,w,Sx) end
 head(leo,LN,cv(t,{0,.75,2.5,.75,2.7,.55,3.6,.75,4.25,.75,4.32,0,5.2,0,5.5,.0,5.95,.0,6.1,.5,6.3,.3,6.8,.3,7.0,.85,7.7,.85}),S) head(nina,NL,cv(t,{0,.5,1.1,.35,1.7,.7,3.6,.7,3.74,0,4.16,0,4.3,1,4.45,1,4.75,.7,7.7,.7}),SK) head(hela,HE,.8,S)
 -- the calm of the heads is measured without the turn of the whole body
 local TURN={A(0,SPIN,0),A(0,-cv(t,{3.3,0,3.64,-.55,3.76,.5,3.92,2.6,4.08,4.9,4.24,7.1,4.32,7.55,4.39,7.58,4.52,7.3,4.68,6.9,4.8,2*pi}),0),C()}
 if S_.rec then local o={} for i=1,3 do o[i]=(TURN[i]:Inverse()*at:Inverse()*M[i].Head.CFrame).Rotation end table.insert(S_.rec,o) return end for i=1,3 do Mo.headAt(M[i],S_.heads[i],T,at*TURN[i]) end
 face[1]=Mo.face(t,{0,"tease",1.0,"shock",1.85,"smug",3.3,"tease",3.95,"shock",4.3,"oof",4.45,"shock",5.0,"dizzy",5.74,"oof",6.0,"puzzled",6.12,"shock",6.3,"oof",6.85,"puzzled",7.7,"shock"},{.55,1.0,1.86,2.95,3.3,5.35,5.74,6.2,6.95,7.7})
 face[2]=Mo.face(t,{0,"stern",.72,"effort",1.5,"stern",2.52,"puzzled",3.08,"idea",3.5,"stern",4.2,"effort",4.7,"stern",5.3,"idea"},{.5,1.72,2.5,3.1,3.5,4.8})
 face[3]=Mo.face(t,{0,"bored",.56,"puzzled",1.0,"shock",2.6,"scared",4.0,"shock"},{.3,1.9,2.6,3.5})
 Mo.gaze(leo,pick(t+.04,LN),face[1]) Mo.gaze(nina,pick(t+.04,NL),face[2]) Mo.gaze(hela,pick(t+.04,HE),face[3])
 local dz=cv(t,{5.0,0,5.1,1,5.7,1,5.74,0}) if dz>0 then local a=(t-5)*11 local o=face[1] o.EyesLookRight=dz*math.max(0,math.sin(a))*.8 o.EyesLookLeft=dz*math.max(0,-math.sin(a))*.8 o.EyesLookUp=dz*math.max(0,math.cos(a))*.8 o.EyesLookDown=dz*math.max(0,-math.cos(a))*.8 end
 for i,o in face do o.jaw=o.JawDrop or 0 o.angry=o.LeftBrowLowerer or 0 o.up=o.LeftOuterBrowRaiser or 0 o.shut=o.RightEyeClosed or 0 end
 -- the bench, for the rehearsal
 local bench=C(BX*S,0,-.55*S)*A(0,pi,0) for _,b_ in {{.433,.173,3.9,.691,.78,0,0},{.433,.173,3.9,.258,.78,0,0},{.433,.173,3.9,-.176,.78,0,0},{.433,.173,3.9,-.304,1.201,0,-1.23},{.433,.173,3.9,-.447,1.61,0,-1.23},{.433,.173,3.9,-.59,2.018,0,-1.23},{1.3,.69,.433,.258,.347,1.73,0},{1.3,.69,.433,.258,.347,-1.73,0}} do table.insert(boxes,{c=bench*C(V(b_[4],b_[5],b_[6])*S)*A(0,0,b_[7]),s=V(b_[1],b_[2],b_[3]),k="#a5542a"}) end
 local cm if T<CUT2 then local z=cv(T,{0,0,CUT2,1}) cm={V(-.15+1.25*z,3.9,13),V(-.15+1.25*z,3.3,-.5),11-.9*z} elseif T<CUT3 then local z=cv(T,{CUT2,0,CUT3,1}) cm={V(3.5+.2*z,3.4,9),V(3.35,4.0,-.5),6.9-.5*z} elseif T<CUT4 then local z=cv(T,{CUT3,0,CUT4,1}) cm={V(3.2,3.5,13),V(3.35,3.65,-.5),8.7-.8*z} else local z=cv(T,{CUT4,0,5.95,1}) local y=cv(T,{5.9,0,8.5,1}) cm={V(5.3+1.9*z,3.9,13),V(5.3+1.9*z,3.3-.55*z,-.4),7.6-.6*z-1.0*y} end
 return {props={cone},boxes=boxes,face=face,cam=cm,t=t,box=box,lid=lid,paper=paper} end
return S_
