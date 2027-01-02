-- The test scene, second version: acted by hand for bodies made of blocks. Runs in ensayo.mjs and, through pelea_studio.luau, in Studio. (pelea_v1.luau: with emotes; Steven, 1 Jan 2027: "se vio un poco raro")
-- One acts, the other listens: Leo complains; Ana answers, he steps back; both stick their faces out at each other; two cones come in between.
-- LOGIC GATE. Who: two neighbours quarrelling (bodies and hands say it) and the ice cream man (pink trousers, ice cream hat, his cart).
--  Why the cones are here: in this town whoever fights is given one. Who brings them: he does, from his cart, seen behind them from the first second.
--  How held: inside a closed hand, upright, forearm bent; he lets go once the other hand has it. Light: midday sun, as in scene 45. Before: first scene of the video.
--  Would the town have noticed: yes, that is why he comes. Nobody takes a cone before seeing it.
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local pi=math.pi
local S_={len=5.8,people=3,cam={V(.5,4.1,12),V(0,3.1,0),8.6}} local LX,AX=-2.55,2.55
local T1,T2,TOOK=2.9,3.45,4.15 -- the cones arrive; they look at each other; the cones are theirs
local HIP={1.25,-1.0,-.38,palm=V(-.4,0,1)} local LOW={1.5,-1.3,-.35} local POINT={2.0,.4,-1.15,palm=V(0,-1,0)} local JAB={2.25,.55,-1.42,palm=V(0,-1,0)} local OPEN={1.75,-.25,-1.25,palm=V(-.1,1,-.1)} local WIDE={2.35,-.15,-.75,palm=V(0,.9,-.4)} local REST={1.45,-1.0,-.75}
local sn={go=.13,past=.16,settle=.34} local slow={go=.2,past=.08,settle=.3}
function S_.frame(t,M,Mo,CL,S,at) S=S or 1 at=at or C() local leo,ana,hela=M[1],M[2],M[3] local cv,tn=Mo.curve,Mo.turns local face={{},{},{}} local G=at.Position.Y
 local function root(m,x,z,yaw) return at*C(x*S,(Mo.height(m,S)-.04)*S,z*S)*A(0,yaw,0) end local idle=CL.idle
 local function body(m,x0,yaw,side,key,lean,step,more) Mo.plant(m,function(t) local l,s=Mo.snap(t,lean,sn),Mo.snap(t,step,slow) local l2=Mo.drag(function(x) return Mo.snap(x,lean,sn) end,t,.03,3.4,.5) local q=more and more(t) or {}
   local p=Mo.pose(idle,t*.8+key,side==1,true) for n,c in p do p[n]=C():Lerp(c,n:find("Torso") and .7 or n=="Head" and .5 or 1) end
   for n,c in tn{lean=.55*l,hips=.45*l,push=.55*l,dip=.28*math.max(0,l)+(q.dip or 0),pitch=.5*l-.9*(l2-l),tilt=q.tilt,turn=q.turn,twist=q.twist,roll=q.roll,sway=q.sway} do p[n]=(p[n] or C())*c end Mo.apply(m,root(m,x0+side*s,0,yaw),p,S) end,t,S_.len,S,G) end
 -- LEO: jabs at her, steps back when she answers, comes in again with his chin
 body(leo,LX,-pi/2-.72,1,0,{0,.1,.42,.3,.78,.14,1.28,-.2,2.12,.42,T1+.06,-.16,T2+.1,.0},{0,0,.42,.12,1.3,-.3,2.1,.18,T1+.1,-.02},function(t) return {twist=Mo.snap(t,{0,-.12,.42,-.26,1.28,.12,2.1,0},sn),tilt=Mo.snap(t,{0,0,1.28,.12,2.1,-.1,T2,0},sn)} end)
 Mo.hold(leo,-1,t,{0,POINT,.42,JAB,.78,POINT,1.24,{1.3,-.15,-1.05,palm=V(0,.5,-1)},2.1,LOW,T1+.1,REST},S,sn) Mo.hold(leo,1,t,{0,HIP,1.32,OPEN,2.12,HIP,T1+.35,LOW},S,sn)
 -- ANA: listens with her fists on her hips and says no; then it is her turn
 body(ana,AX,pi/2+.68,-1,1.3,{0,-.06,.5,-.16,1.2,.34,1.62,.12,2.18,.42,T1+.12,-.14,T2+.2,0},{0,0,1.2,.3,T1+.16,.0},function(t) local no=cv(t,{.45,0,.6,1,1.0,1,1.15,0}) return {turn=.3*no*math.sin((t-.45)*15),twist=Mo.snap(t,{0,.1,1.2,.26,1.62,-.05},sn),tilt=Mo.snap(t,{0,-.1,1.2,0,1.62,.14,2.18,.08,T2,0},sn)} end)
 Mo.hold(ana,1,t,{0,HIP,1.2,{2.2,-.05,-1.5,palm=V(0,-1,0)},1.62,{1.55,-.45,-1.2,palm=V(-.1,1,-.1)},2.16,HIP,T1+.16,LOW},S,sn) Mo.hold(ana,-1,t,{0,HIP,1.66,WIDE,2.2,HIP},S,sn)
 -- HELA walks over from his cart
 local z=cv(t,{.3,-8.5,T1-.2,-2.5}) local going=math.clamp((T1-.3-t)/.3,0,1)*math.clamp((t-.25)/.3,0,1) local p=Mo.mix(Mo.pose(idle,t,false,true),Mo.pose(CL.walk15,(z+8.5)/Mo.stride(hela,idle,CL.walk15,.55,S),false,true),.55*going) local nod=Mo.snap(t,{0,0,TOOK+.8,1,TOOK+1.1,.1},sn) local ask=Mo.snap(t,{0,0,T1+.1,.8,T2+.25,1.5,TOOK+.5,.2},slow) for n,c in tn{lean=.1*nod+.12*ask,pitch=-.15*nod+.06*ask,tilt=Mo.snap(t,{0,0,T2+.1,.16,TOOK+.5,-.08},sn)} do p[n]=(p[n] or C())*c end Mo.apply(hela,root(hela,.05,z,pi),p,S)
 for _,m in M do Mo.ground(m,G/S,S) end
 -- the cones sit inside the hands. Each one is taken with the far hand: short way, and no arm in front of a chest or a face
 local out={} local people={leo,ana}
 for i,m in people do local hs=i==1 and 1 or -1 local side=-hs local d=(i-1)*.3 local gv=Mo.drag(function(x) return cv(x,{T1-.02,0,T1+.26,1}) end,t,0,3.4,.55) local function hand(b,s) return b[s==1 and "RightHand" or "LeftHand"] end
  local gone=cv(t,{TOOK-.02+d,0,TOOK+.1+d,1}) local back=cv(t,{TOOK+.1+d,0,TOOK+.52+d,1}) local hold={.62+.1*gv,-.1+.16*gv,-1.05-.62*gv,palm=V(-1,0,0)} local away=i==1 and {1.42,-1.34,-.3} or {1.38,-1.28,-.42}
  Mo.hold(hela,hs,9,{0,{hold[1]+(away[1]-hold[1])*back,hold[2]+(away[2]-hold[2])*back,hold[3]+(away[3]-hold[3])*back}},S)
  local giver=hand(hela,hs).CFrame.Position local r=cv(t,{T2+.3+d,0,TOOK-.02+d,1}) local own=Mo.drag(function(x) return cv(x,{TOOK+.1+d,0,TOOK+.5+d,1}) end,t,0,3.2,.55)
  if r>0 then local T=m.UpperTorso.CFrame local look=i==1 and cv(t,{4.85,0,5.15,1}) or cv(t,{5.0,0,5.3,1}) local still=hela.UpperTorso.CFrame*(V(hs*hold[1],hold[2],hold[3])*S) local home=T*(V(side*(i==1 and .95 or .8),(i==1 and -.42 or -.05)+.12*look,-1.35)*S) local near_=at:VectorToWorldSpace(V(-hs*.45,-.35,.5))*S local p=(still+near_):Lerp(home,math.clamp(own,0,1.08))
   local f=-m[(side==1 and "Right" or "Left").."LowerArm"].CFrame.UpVector for k=1,3 do local x=-(-side*T.RightVector)*side x=V(0,1,0)*0+x local y=-f x=(x-y*x:Dot(y)).Unit Mo.reach(m,side,CFrame.fromMatrix(p,x,y),math.min(1,r),S) f=-m[(side==1 and "Right" or "Left").."LowerArm"].CFrame.UpVector end end
  local c=giver:Lerp(hand(m,side).CFrame.Position,gone) out[i]=C(c-V(0,.02*S,0))*A((own-math.clamp(own,0,1))*.8+.04,0,(hs)*.05) end
 -- eyes first, then the head: at the other one, the cone, the other one again, the own cone, and each other
 for i,m in people do local o=people[3-i] local d=(i-1)*.12 local eye=o.Head.CFrame.Position local cone=out[i].Position+V(0,.8*S,0)
  local function seen(x) return (x>T1+.02+d and x<T2+d or x>T2+.3+d and x<TOOK+.95+d*2) and 1 or 0 end local now=seen(t) local w=math.clamp(Mo.drag(seen,t,.05,3.2,.72),0,1.04)
  Mo.look(m,eye:Lerp(cone,w),cv(t,{0,.5,T1,.5,T1+.3,.6,TOOK+.1,.6,TOOK+.5,.8,5,.55}),S)
  local talk=i==1 and t>.1 and t<1.1 or i==2 and t>1.15 and t<2.1 or t>2.15 and t<T1 local j=talk and .3+.5*math.abs(math.sin(t*11+i))*(.65+.35*math.sin(t*6.1)) or 0 local hush=cv(t,{T1+.05,0,T1+.18,1,T2,1,T2+.2,.1})
  local function wink(a) return cv(t,{a-.06,0,a,1,a+.08,0}) end face[i]={jaw=t<T1+.05 and j or .5*hush,angry=cv(t,{T1+.02,1,T1+.15,0}),up=cv(t,{T1+.02,0,T1+.15,1,T2+.5,.6}),look=eye:Lerp(cone,now),smile=cv(t,{5.1+d,0,5.45+d,.55}),shut=math.max(wink(T1+.05),wink(T2+d),wink(T2+.32+d),wink(TOOK+.95+d*2))} end
 Mo.look(hela,leo.Head.CFrame.Position:Lerp(ana.Head.CFrame.Position,cv(t,{T1+.1,.5,T1+.4,.2,TOOK,.2,TOOK+.3,.85})),.7,S) face[3]={jaw=0,up=.4,smile=1}
 return {props=out,face=face} end
return S_
