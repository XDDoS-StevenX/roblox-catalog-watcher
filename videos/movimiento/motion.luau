-- Motion: natural acting for any R15 body of our videos. ModuleScript; everything is a function of time, so any frame can be drawn alone.
--  1. clips: Roblox's own emotes (people's movement, a key in every frame), cut, mirrored, slowed and joined: Motion.play
--  2. beats: poses made by hand reach their place like those of good animators: wind up, 2-4 frames of movement, a little past, settle: Motion.snap
--  3. drag: shoulder, elbow and wrist arrive one after the other and swing past: Motion.drag
--  4. feet: a foot that carries weight does not slide: Motion.plant
local Mo={} local C,V=CFrame.new,Vector3.new
local RIG={{"HumanoidRootPart","LowerTorso","Root"},{"LowerTorso","UpperTorso","Waist"},{"UpperTorso","Head","Neck"}}
for _,p in {"Left","Right"} do for _,q in {{"UpperTorso",p.."UpperArm",p.."Shoulder"},{p.."UpperArm",p.."LowerArm",p.."Elbow"},{p.."LowerArm",p.."Hand",p.."Wrist"},{"LowerTorso",p.."UpperLeg",p.."Hip"},{p.."UpperLeg",p.."LowerLeg",p.."Knee"},{p.."LowerLeg",p.."Foot",p.."Ankle"}} do table.insert(RIG,q) end end
Mo.RIG=RIG
local function ease(u) u=math.clamp(u,0,1) return u*u*u*(u*(u*6-15)+10) end Mo.ease=ease
local function log(c) local a,g=c:ToAxisAngle() if g>math.pi then g-=2*math.pi end return a*g end
local function exp(v) local m=v.Magnitude return m<1e-6 and C() or CFrame.fromAxisAngle(v/m,m) end
Mo.log,Mo.exp=log,exp

-- 1. CLIPS ---------------------------------------------------------------------------------------------------------------
function Mo.clip(seq) local tr,len={},0 local ks=seq:GetKeyframes() table.sort(ks,function(a,b) return a.Time<b.Time end)
 for _,f in ks do len=math.max(len,f.Time) for _,p in f:GetDescendants() do if p:IsA("Pose") and p.Weight>0 then tr[p.Name]=tr[p.Name] or {} table.insert(tr[p.Name],{f.Time,p.CFrame}) end end end return {tr=tr,len=len} end
local function read(list,t) local n=#list if t<=list[1][1] then return list[1][2] end if t>=list[n][1] then return list[n][2] end
 local a,b=1,n while b-a>1 do local m=(a+b)//2 if list[m][1]<=t then a=m else b=m end end return list[a][2]:Lerp(list[b][2],(t-list[a][1])/(list[b][1]-list[a][1])) end
local function flip(c) local x,y,z,a,b,d,e,f,g,h,i,j=c:GetComponents() return C(-x,y,z,a,-b,-d,-e,f,g,-h,i,j) end
local function other(n) if n:sub(1,4)=="Left" then return "Right"..n:sub(5) elseif n:sub(1,5)=="Right" then return "Left"..n:sub(6) end return n end
function Mo.pose(clip,t,mirror,loop) if loop then t%=clip.len end local o={} for n,l in clip.tr do local c=read(l,t) if mirror then o[other(n)]=flip(c) else o[n]=c end end return o end
-- two poses; w: how much of the second one. late: the arms change a moment after the body, the hands after the arms
local LATE={LowerTorso=0,UpperTorso=.04,Head=-.03,UpperArm=.1,LowerArm=.17,Hand=.24,UpperLeg=0,LowerLeg=0,Foot=0} for _,s in {"Left","Right"} do for _,n in {"UpperArm","LowerArm","Hand","UpperLeg","LowerLeg","Foot"} do LATE[s..n]=LATE[n]+(s=="Left" and n~="UpperLeg" and n~="LowerLeg" and n~="Foot" and .05 or 0) end end
function Mo.mix(a,b,w,late) local o={} for _,q in RIG do local n=q[2] local d=late and LATE[n] or 0 local u=ease((w-d*(w<1 and 1 or 0))/math.max(.01,1-math.max(0,d))) o[n]=(a[n] or C()):Lerp(b[n] or C(),u) end return o end
-- play(t,{{clip=,at=,from=,speed=,mirror=,fade=,loop=,ramp={t,clipTime,...}},...}): one after the other, each one fading in over the one before
function Mo.play(t,list) local o for i,q in list do if i==1 or t>q.at then local u if q.ramp then u=Mo.curve(t-(q.at or 0),q.ramp) else u=(q.from or 0)+(t-(q.at or 0))*(q.speed or 1) end if not q.loop then u=math.clamp(u,0,q.to or q.clip.len) end
  local p=Mo.pose(q.clip,u,q.mirror,q.loop) o=o and Mo.mix(o,p,(t-q.at)/(q.fade or .3),true) or p end end return o end

-- 2. BEATS ---------------------------------------------------------------------------------------------------------------
-- a smooth curve through {time,value,...} that only stops where it turns
function Mo.curve(t,q) local n=#q if t<=q[1] then return q[2] end if t>=q[n-1] then return q[n] end local i=1 while t>=q[i+2] do i+=2 end local h=q[i+2]-q[i]
 local function slope(j) if j<=1 or j>=n-1 then return 0 end local h0,h1=q[j]-q[j-2],q[j+2]-q[j] local d0,d1=(q[j+1]-q[j-1])/h0,(q[j+3]-q[j+1])/h1 if d0*d1<=0 then return 0 end local w0,w1=2*h1+h0,h1+2*h0 return (w0+w1)/(w0/d0+w1/d1) end
 local u=(t-q[i])/h local u2,u3=u*u,u*u*u return q[i+1]*(2*u3-3*u2+1)+slope(i)*h*(u3-2*u2+u)+q[i+3]*(3*u2-2*u3)+slope(i+2)*h*(u3-u2) end
-- snap(t,{second,value,second,value...},{wind=,go=,past=,settle=}): holds each value; before the next second it winds up, arrives in `go`, passes by `past` and settles
function Mo.snap(t,q,o) o=o or {} local wind,go,past,set=o.wind or .1,o.go or .11,o.past or .14,o.settle or .3 local v=q[2]
 for i=3,#q,2 do local T,a,b=q[i],q[i-1],q[i+1] local d=b-a local w=math.min(.16,(i>3 and T-q[i-2] or 9)*.4)
  if t>T-w then if t<T then v=a-d*wind*ease((t-T+w)/w) elseif t<T+go then local u=(t-T)/go v=a-d*wind+d*(1+wind+past)*(u<.5 and 2*u*u or 1-2*(1-u)^2) else local u=t-T-go v=b+d*past*math.exp(-u*3.6/set)*math.cos(u*math.pi*1.1/set) end end end return v end
-- 3. DRAG ---------------------------------------------------------------------------------------------------------------
-- drag(f,t,lag,freq,damp): the value of f (number, Vector3 or CFrame) followed by a spring: late, and a little past
function Mo.drag(f,t,lag,freq,damp) freq,damp=freq or 4,damp or .5 lag=lag or 0 local w=2*math.pi*freq local wd=w*math.sqrt(1-damp*damp) local dt=1/60 local c0=f(t-lag) local cf=typeof(c0)=="CFrame" local sum,tot=nil,0
 for i=0,math.ceil(4.2/(damp*w)/dt) do local s=(i+.5)*dt local k=math.exp(-damp*w*s)*math.sin(wd*s) tot+=k local x=f(t-lag-s) if cf then local r=c0:ToObjectSpace(x) local l,p=log(r),r.Position if sum then sum[1]+=l*k sum[2]+=p*k else sum={l*k,p*k} end else sum=sum and sum+x*k or x*k end end
 if cf then return c0*(exp(sum[1]/tot)+sum[2]/tot) end return sum/tot end
local FOLLOW={Head={.0,3.6,.6},UpperArm={0,4.6,.62},LowerArm={.02,4,.52},Hand={.035,3.4,.45}}
-- follow(f,t,amount): a whole pose f(t); the body leads, head, arms and hands follow it. Use it on poses made by hand and on joins of clips
function Mo.follow(f,t,amount) local memo={} local function g(x) local k=math.floor(x*480+.5) local p=memo[k] if not p then p=f(x) memo[k]=p end return p end local o={} local now=g(t) amount=amount or 1
 for _,q in RIG do local n=q[2] local s=FOLLOW[n:gsub("Left",""):gsub("Right","")] if s and amount>0 then local d=Mo.drag(function(x) return g(x)[n] or C() end,t,s[1]*amount,s[2],s[3]) o[n]=(now[n] or C()):Lerp(d,amount) else o[n]=now[n] end end return o end

-- 4. THE BODY -----------------------------------------------------------------------------------------------------------
local function joint(M,q,r) local n=q[3].."RigAttachment" M[q[2]].CFrame=M[q[1]].CFrame*M[q[1]][n].CFrame*r*M[q[2]][n].CFrame:Inverse() end
function Mo.apply(M,root,pose,S) M.HumanoidRootPart.CFrame=root for _,q in RIG do local r=pose[q[2]] or C() joint(M,q,r.Rotation+r.Position*S) end end
local function swing(a,b) a=a.Unit b=b.Unit local c=a:Cross(b) if c.Magnitude<1e-5 then return C() end return CFrame.fromAxisAngle(c.Unit,math.atan2(c.Magnitude,a:Dot(b))) end
-- leg(M,side,foot): the foot goes to this CFrame, the knee keeps the direction it had
function Mo.leg(M,p,foot) local u,l,f=M[p.."UpperLeg"],M[p.."LowerLeg"],M[p.."Foot"] local hip=u[p.."HipRigAttachment"].WorldPosition local kn=u[p.."KneeRigAttachment"].WorldPosition local an=foot*f[p.."AnkleRigAttachment"].Position
 local a=(kn-hip).Magnitude local b=(l[p.."AnkleRigAttachment"].Position-l[p.."KneeRigAttachment"].Position).Magnitude local ax=an-hip local d=math.clamp(ax.Magnitude,math.abs(a-b)+.01,a+b-.002) ax=ax.Unit
 local fw=(kn-hip)-ax*ax:Dot(kn-hip)+M.LowerTorso.CFrame.LookVector*.12*a fw-=ax*ax:Dot(fw) fw=fw.Unit local x=(a*a-b*b+d*d)/(2*d) local K=hip+ax*x+fw*math.sqrt(math.max(0,a*a-x*x)) local A=hip+ax*d
 u.CFrame=C(hip)*swing(kn-hip,K-hip)*C(-hip)*u.CFrame local j=p.."KneeRigAttachment" local r=u.CFrame*u[j].CFrame l.CFrame=r*l[j].CFrame:Inverse() l.CFrame=C(K)*swing(l[p.."AnkleRigAttachment"].WorldPosition-K,A-K)*C(-K)*l.CFrame f.CFrame=foot+(A-an) end
-- steps{{time, rx,rz,ryaw, lx,lz,lyaw},...}: where each foot stands (studs/S from `base`), and when it moves there. Gives the two feet at t
function Mo.feet(t,keys,lift) local o={} for s=0,1 do local b=2+3*s local x,z,y,up,toe=keys[1][b],keys[1][b+1],keys[1][b+2],0,0 for i=2,#keys do local K=keys[i] if K[b] then local u=math.clamp((t-K[1]-(K.both and s*.16 or 0))/(K.d or .3),0,1) local e=ease(u) local far=math.min(1,V(K[b]-x,0,K[b+1]-z).Magnitude/.5+.35) x+=(K[b]-x)*e z+=(K[b+1]-z)*e y+=(K[b+2]-y)*e if u>0 and u<1 then up=math.sin(u*math.pi)*(lift or .2)*far toe=-.45*math.sin(u*math.pi*1.0)*(1-u)*far end end end o[s==0 and "Right" or "Left"]={x=x,z=z,yaw=y,up=up,toe=toe} end return o end
-- perform(M,root,list,t,S,o): play() on a body. Between two clips each foot takes a step instead of sliding; o.add(t): more turns on top; o.follow: how much the joins are followed
function Mo.perform(M,root,list,t,S,o) o=o or {} local function f(x) local p=Mo.play(x,list) return p end
 local a,b,w for i=2,#list do local q=list[i] local u=(t-q.at)/(q.fade or .3) if u>0 and u<1 then a,b,w=i-1,i,u end end
 local function at(x) local p=Mo.play(x,list) if o.add then for n,c in o.add(x) do p[n]=(p[n] or C())*c end end return p end
 local near=0 for i=2,#list do local u=t-list[i].at if u>-.05 and u<(list[i].fade or .3)+.5 then near=1 end end
 local fl=math.max(o.follow or 0,near*(o.join or .6)) local P=Mo.follow(at,t,fl)
 local feet if w then feet={} local function solo(i) local one={} for j=1,i do one[j]=list[j] end Mo.apply(M,root,Mo.play(i==a and math.max(t,(list[i].at or 0)+(list[i].fade or .3)) or t,i==b and {list[i]} or one),S) return M.LeftFoot.CFrame,M.RightFoot.CFrame end
  local l1,r1=solo(a) local l2,r2=solo(b) for n,q in {Left={l1,l2,0},Right={r1,r2,.3}} do local u=ease((w-q[3])/.7) local d=(q[2].Position-q[1].Position).Magnitude/S feet[n]=q[1]:Lerp(q[2],u)+V(0,math.sin(u*math.pi)*.3*math.min(1,d/.5)*S,0) end end
 Mo.apply(M,root,P,S) if feet then for n,c in feet do Mo.leg(M,n,c) end end return P end
local HIGH={} local function sole(M,n) local ok,z=pcall(function() return M[n.."Foot"].Size.Y/2 end) return ok and z or nil end
-- height(M,S): how high the root of this body is when it stands with straight legs, in studs/S. Too low and everybody walks with bent knees
function Mo.height(M,S) if not HIGH[M] then Mo.apply(M,C(),{},S) local z=sole(M,"Right") HIGH[M]=(-M.RightFoot.CFrame.Position.Y+(z or .24*S))/S end return HIGH[M] end
-- the soles never go below the ground
function Mo.ground(M,y,S,half) half=half or (sole(M,"Right") or .24*S)/S for _,n in {"Left","Right"} do local f=M[n.."Foot"].CFrame local lo=f.Position.Y-half*S if lo<y*S then Mo.leg(M,n,f+V(0,math.max(0,y*S-lo),0)) end end end
-- plant(M,f,t,len,S,y): f(t) poses the body. The first time it is played whole, without being seen: each foot stays where it is and, when the body has gone too far from it,
-- takes a step, one foot at a time. Nothing slides. y: the ground in studs; o.key: a name when the same body has more than one scene
local STEPS={} local function flat(c,y,h) local l=c.LookVector return C(c.X,y+h,c.Z)*CFrame.Angles(0,math.atan2(-l.X,-l.Z),0) end
local function turn(a,b) local d=math.atan2(-b.LookVector.X,-b.LookVector.Z)-math.atan2(-a.LookVector.X,-a.LookVector.Z) return math.abs((d+math.pi)%(2*math.pi)-math.pi) end
function Mo.plant(M,f,t,len,S,y,key) key=key or M local P=STEPS[key] local N=math.ceil(len*30)+4
 if not P then P={} STEPS[key]=P local raw={Left={},Right={}} for k=0,N do f(k/30) for n,r in raw do r[k]=M[n.."Foot"].CFrame end end local h=sole(M,"Left") or .24*S
  local st={} for n,r in raw do P[n]={} st[n]={L=flat(r[0],y,h)} end
  for k=0,N do local best,bd for n,q in st do if not q.to then local r=raw[n] local a=flat(r[math.min(N,k+3)],y,h) local d=(a.Position-q.L.Position).Magnitude/S+turn(a,q.L)*.45 if d>.24 and d>(bd or 0) then best,bd=n,d end end end
   local busy for _,q in st do if q.to and (k-q.k0)/q.n<.75 then busy=true end end
   if best and not busy then local q=st[best] q.n=bd>.75 and 6 or 8 q.k0=k q.from=q.L q.to=flat(raw[best][math.min(N,k+q.n+3)],y,h) q.up=.1+.22*math.min(1,bd) end
   for n,q in st do local c=q.L if q.to then local u=(k-q.k0)/q.n if u>=1 then q.L=q.to q.to=nil c=q.L else c=q.from:Lerp(q.to,ease(u))+V(0,math.sin(u*math.pi)*q.up*S,0) c*=CFrame.Angles(-.35*math.sin(u*math.pi)*(1-u),0,0) end end P[n][k]=c end end end
 f(t) local k=math.clamp(t*30,0,N-1) local i=math.floor(k) for n,r in P do Mo.leg(M,n,r[i]:Lerp(r[i+1],k-i)) end end
-- stride(M,idle,walk,w,S): studs/S that this body walks in a second of the clip `walk` mixed in by w. clip time = distance/stride: the feet do not skate
local STR={} function Mo.stride(M,idle,clip,w,S) local k=STR[M] or {} STR[M]=k local id=clip.len..":"..w if k[id] then return k[id] end local z,y,lo={}, {},math.huge for i=0,60 do Mo.apply(M,C(),Mo.mix(Mo.pose(idle,0),Mo.pose(clip,i/60*clip.len,false,true),w),S) local f=M.LeftFoot.CFrame.Position/S z[i]=f.Z y[i]=f.Y lo=math.min(lo,f.Y) end
 local s,n=0,0 for i=1,60 do if y[i]<lo+.06 and z[i]>z[i-1] then s+=z[i]-z[i-1] n+=1 end end k[id]=s/n*60/clip.len return k[id] end
-- look(M,point,w): the head turns to a point, as far as a neck can
function Mo.look(M,p,w,S) local u=M.UpperTorso.CFrame local d=u:VectorToObjectSpace(p-M.Head.CFrame.Position) local yaw=math.clamp(math.atan2(-d.X,-d.Z),-1.15,1.15) local pit=math.clamp(math.atan2(d.Y,math.sqrt(d.X*d.X+d.Z*d.Z)),-.6,.55)
 local n="NeckRigAttachment" local j=u*M.UpperTorso[n].CFrame local now=j:ToObjectSpace(M.Head.CFrame*M.Head[n].CFrame) local want=CFrame.Angles(0,yaw,0)*CFrame.Angles(pit,0,0) M.Head.CFrame=j*now:Lerp(want+now.Position,math.clamp(w,0,1))*M.Head[n].CFrame:Inverse() end
-- reach(M,side,hand,w,S): the hand goes to this CFrame (palm and fingers too); the arm bends at the elbow, in an arc
function Mo.reach(M,s,hand,w,S) if w<=0 then return end local p=s==1 and "Right" or "Left" local u,l,g=M[p.."UpperArm"],M[p.."LowerArm"],M[p.."Hand"] local wr_=g[p.."WristRigAttachment"].CFrame
 local sh=u[p.."ShoulderRigAttachment"].WorldPosition local el=u[p.."ElbowRigAttachment"].WorldPosition local wr=l[p.."WristRigAttachment"].WorldPosition local a,b=(el-sh).Magnitude,(wr-el).Magnitude
 local to=g.CFrame:Lerp(hand,w) local goal=(to*wr_).Position local d0,d1=wr-sh,(hand*wr_).Position-sh -- swings round the shoulder, not through the chest
 local far=d0.Magnitude+(d1.Magnitude-d0.Magnitude)*w goal=sh+(CFrame.new():Lerp(swing(d0,d1),w)*d0).Unit*far
 local ax=goal-sh local d=math.clamp(ax.Magnitude,math.abs(a-b)+.02,a+b-.01) ax=ax.Unit local T=M.UpperTorso.CFrame local pole=(el-sh).Unit*(1-.6*w)+T:VectorToWorldSpace(V(s*.55,-1,.25))*.6*w pole=(pole-ax*ax:Dot(pole)).Unit
 local x=(a*a-b*b+d*d)/(2*d) local E=sh+ax*x+pole*math.sqrt(math.max(0,a*a-x*x)) local W=sh+ax*d
 u.CFrame=C(sh)*swing(el-sh,E-sh)*C(-sh)*u.CFrame local j=p.."ElbowRigAttachment" l.CFrame=u.CFrame*u[j].CFrame*l[j].CFrame:Inverse() l.CFrame=C(E)*swing(l[p.."WristRigAttachment"].WorldPosition-E,W-E)*C(-E)*l.CFrame g.CFrame=(to.Rotation+W)*C(-wr_.Position) end
-- hold(M,s,t,keys,S,o): an arm acted by hand, for bodies made of blocks. keys={second,pose,second,pose...}; pose={x,y,z,palm=V}: where the hand is, from the chest (x outwards, z forwards negative).
-- winds up, goes round the shoulder in an arc, passes a little and settles. The hand always follows the forearm: no broken wrist
function Mo.hold(M,s,t,keys,S,o) local i=1 while keys[i+2] and t>keys[i+2]-.16 do i+=2 end local a,b=keys[math.max(2,i-1)],keys[i+1] local u=i==1 and 1 or Mo.snap(t,{-9,0,keys[i],1},o) local T=M.UpperTorso.CFrame
 local side=s==1 and "Right" or "Left" local sh=V(s*1.0,.42,0) local function p(q) return V(q[1]*s,q[2],q[3]) end local A,B=p(a)-sh,p(b)-sh local ax,an=(swing(A,B)):ToAxisAngle() local d=CFrame.fromAxisAngle(ax,an*u)*A if A.Magnitude<1e-3 or an<1e-4 then d=A end d=d.Unit*(A.Magnitude+(B.Magnitude-A.Magnitude)*u)
 local drift=V(math.sin(t*1.9+s),math.sin(t*2.3+2*s),0)*.018 local pos=T*((sh+d+drift)*S) local pa,pb=a.palm or V(-1,0,0),b.palm or V(-1,0,0) pa,pb=V(pa.X*s,pa.Y,pa.Z),V(pb.X*s,pb.Y,pb.Z) local palm=T:VectorToWorldSpace(pa:Lerp(pb,math.clamp(u,0,1)))
 local l=M[side.."LowerArm"] local f=(pos-T*(sh*S)).Unit for k=1,3 do local y=-f local x=-palm*s x=(x-y*x:Dot(y)) x=x.Magnitude<.05 and T.RightVector or x.Unit Mo.reach(M,s,CFrame.fromMatrix(pos,x,y),1,S) f=-l.CFrame.UpVector end end
-- add(...): turns on top of a pose: lean (forward), twist, roll of the chest; pitch, turn, tilt of the head; dip and shift of the hips
function Mo.turns(q) return {LowerTorso=C(q.shift or 0,-(q.dip or 0),-(q.push or 0))*CFrame.Angles(-(q.hips or 0),0,q.sway or 0),UpperTorso=CFrame.Angles(-(q.lean or 0),q.twist or 0,q.roll or 0),Head=CFrame.Angles(q.pitch or 0,q.turn or 0,q.tilt or 0)} end
return Mo
