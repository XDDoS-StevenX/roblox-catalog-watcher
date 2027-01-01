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
 u.CFrame=C(hip)*swing(kn-hip,K-hip)*C(-hip)*u.CFrame local j=p.."KneeRigAttachment" local r=u.CFrame*u[j].CFrame l.CFrame=r*l[j].CFrame:Inverse() l.CFrame=C(K)*swing(l[p.."AnkleRigAttachment"].WorldPosition-K,A-K)*C(-K)*l.CFrame f.CFrame=foot end
-- steps{{time, rx,rz,ryaw, lx,lz,lyaw},...}: where each foot stands (studs/S from `base`), and when it moves there. Gives the two feet at t
function Mo.feet(t,keys,lift) local o={} for s=0,1 do local b=2+3*s local x,z,y,up,toe=keys[1][b],keys[1][b+1],keys[1][b+2],0,0 for i=2,#keys do local K=keys[i] if K[b] then local u=math.clamp((t-K[1]-(K.both and s*.16 or 0))/(K.d or .3),0,1) local e=ease(u) local far=math.min(1,V(K[b]-x,0,K[b+1]-z).Magnitude/.5+.35) x+=(K[b]-x)*e z+=(K[b+1]-z)*e y+=(K[b+2]-y)*e if u>0 and u<1 then up=math.sin(u*math.pi)*(lift or .2)*far toe=-.45*math.sin(u*math.pi*1.0)*(1-u)*far end end end o[s==0 and "Right" or "Left"]={x=x,z=z,yaw=y,up=up,toe=toe} end return o end
return Mo
