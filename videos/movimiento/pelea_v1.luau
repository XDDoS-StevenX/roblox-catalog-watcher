-- The test scene: Leo and Ana argue and the ice cream man puts a cone in front of each one. Runs in ensayo.mjs and, through pelea_studio.luau, in Studio.
-- LOGIC GATE. Who: two neighbours shouting at each other (bodies and hands say it) and the ice cream man (pink trousers, ice cream hat, his cart).
--  Why the cones are here: in this town whoever fights is given one. Who brings them: he does, from his cart, seen behind them from the first second.
--  How held: cone upright in a closed hand, forearm bent; he lets go once the other hand has it. Light: midday sun, as in scene 45. Before: first scene of the video.
--  Would the town have noticed: yes, that is why he comes. Nobody takes a cone before seeing it.
-- Logic: he sees them shouting from his cart (he is behind them from the first second), walks over with one cone in each hand, and stops between them; they stop, look at the cones, at him, at each other, and each takes the one in front.
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local pi=math.pi
local S_={len=5.5,people=3,cam={V(.5,4.1,12),V(0,3.1,0),7.3}} local LX,AX=-2.65,2.65
local T1,T2,TOOK=2.85,3.4,4.0 -- he arrives; they look at each other; the cones are theirs
function S_.frame(t,M,Mo,CL,S,at) S=S or 1 at=at or C() local leo,ana,hela=M[1],M[2],M[3] local cv,tn=Mo.curve,Mo.turns local face={{},{},{}}
 local function root(m,x,z,yaw) return at*C(x*S,(Mo.height(m,S)-.03)*S,z*S)*A(0,yaw,0) end
 local idle=CL.idle
 -- LEO. He throws his arms, gets an answer, shakes his head, goes in again, and the cone stops him
 local pull=Mo.snap(t,{0,0,1.42,1,2.05,0,T1+.08,1.15,T1+.6,.25},{go=.13,past=.2,settle=.35})
 local rl,ra=root(leo,LX,0,-pi/2-.8),root(ana,AX,-.1,pi/2+.75) local G=at.Position.Y
 Mo.plant(leo,function(t) Mo.perform(leo,rl,{{clip=CL.getout,from=.45,speed=1.1},{clip=CL.disagree,at=1.3,from=.1,speed=1.1,fade=.32},{clip=CL.shrug,at=2.05,from=.2,speed=1,to=1.15,fade=.3},{clip=idle,at=T1+.1,from=.4,fade=.36,loop=true}},t,S,{add=function(x) local p=Mo.snap(x,{0,0,1.42,1,2.05,0,T1+.08,1.15,T1+.6,.25},{go=.13,past=.2,settle=.35}) local o=tn{lean=-.16*p,hips=-.05*p,push=-.14*p,pitch=.05*p} local low=cv(x,{1.36,0,1.52,1,1.8,1,2.05,0}) o.LeftUpperArm=A(-.6*low,0,0) o.RightUpperArm=A(-.6*low,0,0) return o end}) end,t,S_.len,S,G)
 -- ANA
 Mo.plant(ana,function(t) Mo.perform(ana,ra,{{clip=CL.bored,from=.5,speed=.8},{clip=CL.tantrum,at=1.15,from=.22,speed=1,to=1.25,fade=.3},{clip=CL.disagree,at=2.2,from=.1,speed=1.15,fade=.3,mirror=true},{clip=idle,at=T1+.2,from=1.1,fade=.4,loop=true,mirror=true}},t,S,{add=function(x) local p=Mo.snap(x,{0,0,.42,1,1.1,0,T1+.16,1.1,T1+.7,.2},{go=.13,past=.2,settle=.35}) local o=tn{lean=-.18*p,hips=-.05*p,push=-.16*p,pitch=.06*p} local low=cv(x,{1.4,0,1.58,1,T1+.1,1,T1+.5,0}) o.LeftUpperArm=A(-.95*low,0,0) o.UpperTorso=o.UpperTorso*A(0,.5*cv(x,{1.5,0,1.72,1,2.15,1,2.5,0}),0) o.RightUpperArm=A(-.55*low,0,0) return o end}) end,t,S_.len,S,G)
 -- HELA walks over from his cart
 local zs=function(x) return cv(x,{.5,-8.5,T1-.25,-2.5}) end local z=zs(t) local going=math.clamp((T1-.35-t)/.3,0,1)*math.clamp((t-.45)/.3,0,1)
 local step=CL.walk15 local dist=(z+8.5) Mo.perform(hela,root(hela,.1,z,pi),{{clip=idle,loop=true}},t,S,{add=function(x) local n=Mo.snap(x,{0,0,TOOK+.75,1,TOOK+1.0,.1},{go=.13,past=.15,settle=.3}) return tn{lean=.12*n,pitch=-.14*n} end}) if going>0 then local p=Mo.mix(Mo.pose(idle,t,false,true),Mo.pose(step,dist/Mo.stride(hela,idle,step,.55,S),false,true),.55*going) Mo.apply(hela,root(hela,.1,z,pi),p,S) end
 return S_.after(t,M,Mo,S,at,face) end
function S_.after(t,M,Mo,S,at,face) local leo,ana,hela=M[1],M[2],M[3] local cv,sn=Mo.curve,Mo.snap
 for i,m in M do Mo.ground(m,at.Position.Y/S,S) end
 local function up(m,s,p) return CFrame.fromMatrix(p,V(0,0,0)+m.UpperTorso.CFrame.RightVector*1,V(0,1,0)) end
 -- a hand that holds something upright: the fist's hole looks up. pos: where the thing is held
 local function fist(m,s,p,out) local f=(m.UpperTorso.CFrame.LookVector*Vector3.new(1,0,1)).Unit local r=V(-f.Z,0,f.X) local palm=-s*r*(1-(out or 0))+f*0 local x=-palm*s  -- right palm looks left
  local fing=(f*.96+V(0,.12,0)+(-s)*r*.25).Unit local yv=-fing local xv=(x-yv*x:Dot(yv)).Unit return CFrame.fromMatrix(p-fing*.12*S-palm*.10*S,xv,yv) end
 -- the cones: first in his hands, then where they wait, then in theirs
 local function wait_(s) local g=Mo.drag(function(x) return cv(x,{T1-.35,0,T1+.02,1}) end,t,0,3.6,.5) local b=hela.UpperTorso.CFrame return b*V(s*(.55+.12*g)*S,(-.05+.2*g)*S,-(.95+.85*g)*S) end
 local out={} local faces={leo,ana}
 for i,m in faces do local side=i==1 and -1 or 1 -- each takes it with the far hand: short way, and no arm in front of the chest or the face
  local hs=i==1 and 1 or -1 local w0=wait_(hs) Mo.reach(hela,hs,fist(hela,hs,w0),1,S)
  local d=(i-1)*.27 local r=Mo.drag(function(x) return cv(x,{T2+.28+d,0,T2+.62+d,1}) end,t,0,4.2,.62) local own=Mo.drag(function(x) return cv(x,{TOOK+.1+d,0,TOOK+.55+d,1}) end,t,0,3.4,.5)
  local T=m.UpperTorso.CFrame local home=T*(((i==1 and V(-.6,-.32,-1.25) or V(.5,.02,-1.2))+V(0,.3,.07)*(i==1 and cv(t,{4.65,0,4.95,1,5.4,.15}) or cv(t,{5.0,0,5.3,.7})))*S) local p=w0:Lerp(home,own) local free=math.clamp(own*2.6,0,1) local grab=p+at:VectorToWorldSpace(V((i==1 and -1 or 1)*.78,-.06,.22))*S*(1-free)
  if r>0 then Mo.reach(m,side,fist(m,side,grab-V(0,.1*(1-own)*S,0)),math.min(1,r),S) end
  local lag=Mo.drag(function(x) return cv(x,{TOOK+.1+d,0,TOOK+.55+d,1}) end,t,.05,3,.35) local tip=(lag-own)*.9 out[i]=(CFrame.new(p)-V(0,.3*S,0))*A(tip,0,-(i==1 and 1 or -1)*tip*.6)
  if own>=.01 then Mo.reach(hela,hs,fist(hela,hs,hela.UpperTorso.CFrame*V(hs*.42*S,(-.5+.05*math.sin(t*9+hs))*S,(-1.0+.1*hs*math.sin(t*9))*S)),free,S) end end
 -- Ana listens with her fists on her hips, until it is her turn
 local hp=1-Mo.drag(function(x) return cv(x,{1.02,0,1.3,1}) end,t,0,4,.6) for _,s in {1,-1} do local L=ana.LowerTorso.CFrame local R=L.RightVector local f=L.LookVector local hp=s==-1 and math.max(hp,Mo.drag(function(x) return cv(x,{T1+.3,0,T1+.62,1}) end,t,0,4,.6)) or hp Mo.reach(ana,s,CFrame.fromMatrix(L*V(s*1.02*S,.22*S,-.28*S),(f*-s*-1+R*.3).Unit,(V(0,.55,0)+R*s*.75-f*.35).Unit),hp,S) end
 -- eyes, then head. at the other one, at the cone, at the other one, at the own cone
 for i,m in faces do local o=faces[3-i] local d=(i-1)*.1 local eye=o.Head.CFrame.Position local cone=out[i].Position+V(0,.55*S,0)
  local toC=Mo.drag(function(x) return (x>T1+.02+d and x<T2+d or x>TOOK+.25+d) and 1 or 0 end,t,.04,4,.7) if t>TOOK+.85 then toC=Mo.drag(function(x) return x>TOOK+.95+d*1.6 and 0 or 1 end,t,0,3.4,.65) end local look=eye:Lerp(cone,math.clamp(toC,0,1.05)) Mo.look(m,look,cv(t,{0,.45,T1-.1,.5,T1+.25,.9}),S)
  local talk=i==1 and ((t>.05 and t<1.2) or (t>2.15 and t<T1)) or i==2 and (t>1.2 and t<2.3) local j=talk and .35+.35*math.abs(math.sin(t*13+i))*(.6+.4*math.sin(t*7.3)) or 0 local hush=cv(t,{T1+.05,0,T1+.18,1,T1+.6,1,T1+.8,.25})
  face[i]={jaw=t<T1+.05 and j or .45*hush,angry=cv(t,{T1+.02,1,T1+.15,0}),up=cv(t,{T1+.02,0,T1+.15,1,T2+.5,.7}),look=look,shut=math.max(cv(t,{T1-.02,0,T1+.04,1,T1+.1,0}),cv(t,{T2-.04+d,0,T2+.03+d,1,T2+.1+d,0}),cv(t,{TOOK+.24+d,0,TOOK+.3+d,1,TOOK+.38+d,0}))} end
 Mo.look(hela,leo.Head.CFrame.Position:Lerp(ana.Head.CFrame.Position,cv(t,{T1+.1,.5,T1+.4,.15,T1+.9,.15,T1+1.2,.85,5,.85})),.8,S) face[3]={jaw=0,up=.4,smile=1}
 return {props=out,face=face} end
return S_
