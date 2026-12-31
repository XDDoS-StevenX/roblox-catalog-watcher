-- "The hidden fire" (Dusekkar, 1474657): the bacon host acted frame by frame. LocalScript for Play in a Baseplate with
-- workspace.Take (bacon "B" and hat "Duse"), Home (Happy Home in Robloxia) with Bar (counter) and Cross (Crossroads), everything x3 (set.luau, places.luau). Attributes of ReplicatedStorage: scene (1-11, see LEN; 11 follows 3, 9 and 10 follow 7), still (a
-- frame, to look at it) or go = true (films from frame 0). Each frame of video lasts K frames of screen; the squares on the
-- side write its number. The camera lies on its side. Fire and Smoke are the hat's own, only slowed down with TimeScale.
local set=workspace:WaitForChild("Take") local m=set:WaitForChild("B") local matt=set:WaitForChild("Matt") local hat=set:WaitForChild("Duse")
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local office,game_=C(0,1050,0),C(8000,1050,0) local O=office local S=3 local K=8 local pi=math.pi
local LEN={5.0,5.0,1.95,5.2,6.25,7.2,2.6,6.3,5.6,4.7,2.85}
local function P(x,y,z) return O*V(x*S,y*S,z*S) end
local function k(t,q) if t<=q[1] then return q[2] end for i=3,#q,2 do if t<q[i] then local u=(t-q[i-2])/(q[i]-q[i-2]) u=u*u*(3-2*u) return q[i-1]+(q[i+1]-q[i-1])*u end end return q[#q] end
local cam=workspace.CurrentCamera
local ts=60/K/24
-- light: bright and warm
local skin=Color3.fromHex("bdb5a9") L.Bloom.Intensity=.3 L.Bloom.Threshold=1.6
L.Brightness=2.1 L.ExposureCompensation=0 L.Ambient=Color3.fromRGB(112,104,100) L.OutdoorAmbient=Color3.fromRGB(120,118,120)
local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
for _,p in m:GetChildren() do if p:IsA("BasePart") then p.Color=skin end end
for _,v in set.Decor:GetChildren() do if v.Name=="Lamp" then local l=v.PointLight
 if l.Brightness>1.2 then l.Brightness=.3 l.Color=Color3.fromRGB(255,190,130) elseif l.Brightness<.6 then l.Brightness=.4 l.Shadows=false v.Position=P(-2.2,8.2,7) l.Range=60 end end end

-- the old look: flat fill light, hard shadows, no glow and no blur
L.EnvironmentDiffuseScale=0 L.EnvironmentSpecularScale=0 L.ShadowSoftness=.05 L.Ambient=Color3.fromRGB(176,174,172) L.OutdoorAmbient=Color3.fromRGB(196,194,192) L.Brightness=2.5
L.Bloom.Enabled=false L.Optic04.Enabled=false for _,v in set.Decor:GetChildren() do if v.Name=="Lamp" then v.PointLight.Enabled=false end end
-- corners of Happy Home: the map turns around the host {x, z, degrees}
local SPOT={house={4,105,0},slide={-80,5,0},trees={100,40,-40}} local WHERE={"house","house","slide",nil,"slide","trees","house","house","house","trees"}
local home=workspace:WaitForChild("Home")
local function spot(sc) local q=SPOT[WHERE[sc] or "house"] home:PivotTo(office*A(0,math.rad(q[3]),0)*C((4-q[1])*S,0,(105-q[2])*S)) end

local function effects(h)
 local fi,sm=h:FindFirstChildWhichIsA("Fire",true),h:FindFirstChildWhichIsA("Smoke",true)
 fi.Enabled=false sm.Enabled=false fi.TimeScale=ts sm.TimeScale=ts
 return fi,sm
end
local fire,smoke=effects(hat)
local function hidden(size) local j=Instance.new("Part") j.Transparency=1 j.Anchored=true j.CanCollide=false j.CastShadow=false j.Size=V(size,size,size) j.Parent=set return j end
local function puff(parent,size,rise,op) local s=smoke:Clone() s.Size=size s.RiseVelocity=rise s.Opacity=op s.TimeScale=ts s.Enabled=false s.Parent=parent return s end
local jet,mouth=hidden(.6),hidden(.3)
local pj,pm={},{} for i=1,3 do pj[i]=puff(jet,1.3+.45*i,13+3*i,1) end pm[1]=puff(mouth,.3,7,1)
local function blow(list,on) for _,s in list do s.Enabled=on s.TimeScale=.95 end end
local function glow(p) local e=Instance.new("PointLight",p) e.Color=Color3.fromRGB(255,140,40) e.Range=10 e.Brightness=0 e.Shadows=false return e end
local core=hidden(.6) local ember=glow(core) ember.Range=8
local spark=hidden(.6) local ember2=glow(spark) ember2.Range=16

-- the others: bacons that wear the hat (scene 4)
local crowd={}
for i=1,4 do local b=m:Clone() b.Name="Extra" b["Pal Hair"]:Destroy() b.Parent=set
 local h=hat:Clone() h.Parent=set crowd[i]={b=b,h=h,fire=effects(h),e=glow(h)} end

local function joint(M,a,b,n,r) local at=n.."RigAttachment" M[b].CFrame=M[a].CFrame*M[a][at].CFrame*r*M[b][at].CFrame:Inverse() end
local function swing(a,b) a=a.Unit b=b.Unit local c=a:Cross(b) if c.Magnitude<1e-5 then return C() end return CFrame.fromAxisAngle(c.Unit,math.atan2(c.Magnitude,a:Dot(b))) end
local far=0
local function arm(M,s,pos,dir,palm)
 local p=s==1 and "Right" or "Left"
 local u,l,g=M[p.."UpperArm"],M[p.."LowerArm"],M[p.."Hand"]
 joint(M,"UpperTorso",p.."UpperArm",p.."Shoulder",C()) joint(M,p.."UpperArm",p.."LowerArm",p.."Elbow",C())
 dir=dir.Unit palm=(palm-dir*palm:Dot(dir)).Unit
 local hc=CFrame.fromMatrix(pos,palm*-s,-dir) -- the right palm is -X, the left one +X
 local a=u[p.."ShoulderRigAttachment"].WorldPosition local b=u[p.."ElbowRigAttachment"].WorldPosition local c=l[p.."WristRigAttachment"].WorldPosition
 local goal=(hc*g[p.."WristRigAttachment"].CFrame).Position
 local r,q=(b-a).Magnitude,(c-b).Magnitude
 local axis=(goal-a).Unit local d=math.clamp((goal-a).Magnitude,math.abs(r-q)+.01,r+q-.01)
 local x=(r*r-q*q+d*d)/(2*d)
 local pole=M.UpperTorso.CFrame:VectorToWorldSpace(V(s*.8,-1,.35))
 local el=a+axis*x+(pole-axis*axis:Dot(pole)).Unit*math.sqrt(math.max(0,r*r-x*x))
 local sw=swing(b-a,el-a)
 u.CFrame=C(a)*sw*C(-a)*u.CFrame
 local b2=u[p.."ElbowRigAttachment"].WorldPosition
 l.CFrame=C(b2)*sw*C(-b)*l.CFrame
 local c2=l[p.."WristRigAttachment"].WorldPosition
 l.CFrame=C(b2)*swing(c2-b2,(a+axis*d)-b2)*C(-b2)*l.CFrame
 g.CFrame=hc+(l[p.."WristRigAttachment"].WorldPosition-goal)
 far=math.max(far,(goal-a).Magnitude/(r+q))
end
-- body(M, {x,y,z,yaw, lean,twist,roll, pitch,turn,tilt}) ; hands are set after it
local function body(M,q)
 local bx=q.x or 0 if O==office and bx>.9 then bx+=.15 end -- clear of the antler
 M.HumanoidRootPart.CFrame=C(P(bx,3.183+(q.y or 0),q.z or .02))*A(0,q.yaw or pi,0)
 joint(M,"HumanoidRootPart","LowerTorso","Root",C())
 joint(M,"LowerTorso","UpperTorso","Waist",A(-(q.lean or 0),q.twist or 0,q.roll or 0))
 joint(M,"UpperTorso","Head","Neck",A((q.pitch or 0)+(O==office and .17 or 0),q.turn or 0,q.tilt or 0))
 for _,p in {"Left","Right"} do joint(M,"LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C()) joint(M,p.."LowerLeg",p.."Foot",p.."Ankle",C()) end
end
-- a hand between places: each place is {position, fingers, palm}
local function rest(x,z) if x>.5 then x+=.15 end return {P(x,3.05,z+.17),V(0,-.35,1),V(0,-1,0)} end
local function at(M,s,x,y,z,fx,fy,fz,px,py,pz) local c=M.UpperTorso.CFrame return {c*V(s*x*S,y*S,-z*S),c:VectorToWorldSpace(V(s*fx,fy,-fz)),c:VectorToWorldSpace(V(s*px,py,-pz))} end
local function mix(a,b,w) if w<=0 then return a end if w>=1 then return b end return {a[1]:Lerp(b[1],w)+V(0,math.sin(w*pi)*(O==office and .9 or .35),0),a[2].Unit:Lerp(b[2].Unit,w),a[3].Unit:Lerp(b[3].Unit,w)} end
local function put(M,s,h) arm(M,s,h[1],h[2],h[3]) end

local f=m.Head:WaitForChild("FaceControls")
local hair=m:WaitForChild("Pal Hair"):WaitForChild("Handle")
local pairsOf={"EyeClosed","LipCornerPuller","LipCornerDown","CheekPuff","OuterBrowRaiser","InnerBrowRaiser","BrowLowerer","EyeUpperLidRaiser"}
local face={}
local function clearFace() for _,n in pairsOf do face[n]=0 end for _,n in {"JawDrop","Pucker","Funneler","EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do face[n]=0 end end
local function setFace() for n,v in face do v=math.clamp(v,0,1) if table.find(pairsOf,n) then if n=="InnerBrowRaiser" then else f["Left"..n]=v f["Right"..n]=v end else f[n]=v end end end
local function blinks(t,list) for _,b in list do face.EyeClosed=math.max(face.EyeClosed,k(t,{b-.07,0,b-.01,1,b+.03,1,b+.11,0})) end end
-- with the recorded voice (ReplicatedStorage.Voz, made by voz_a_escena.py) it sets the pace and the mouth; without it, talk(t,start,end) guesses
local VOZ=RS:FindFirstChild("Voz") and require(RS.Voz) local M,O_,ON=0,0,0
local function talk(t,a,b) if VOZ then return M end if t<a or t>b then return 0 end local w=math.min(1,(t-a)/.08,(b-t)/.1) return w*math.clamp(.24+.2*math.sin(t*31)+.16*math.sin(t*19+1)+.1*math.sin(t*47),0,.62) end

local hs0=hat.Size local HOME=C(P(-1.12,2.585,1.72)) local HY=hat.Size.Y/2
local function table_(yaw,x,z) return C(P(x or -1.3,2.585,z or 1.72)+V(0,HY,0))*A(0,pi+(yaw or .8),0) end
local away=C(0,-400,0)
local function wear(M,h) h.CFrame=M.Head.CFrame*M.Head.HatAttachment.CFrame*h.HatAttachment.CFrame:Inverse() end
local function shot(e,g,w) if O==office then e+=V(0,RS:GetAttribute("up") or 1.1,0) end local eye,to=P(e.X,e.Y,e.Z),P(g.X,g.Y,g.Z)
 cam.FieldOfView=2*math.deg(math.atan(w*S/2/(eye-to).Magnitude))
 cam.CFrame=CFrame.lookAt(eye,to)*A(0,0,-pi/2) cam.Focus=C(to)
 L.Optic04.FocusDistance=(eye-to).Magnitude L.Optic04.InFocusRadius=3.4*S end
local function gone(M) for _,p in M:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end
local flick=function(t) return .55+.12*math.sin(t*37)*math.sin(t*23) end

local scene={}
local function warp(sc,i) -- frame 1 is the first one that is used
 local v=VOZ[sc] local T=math.max(0,i-1)/24 local n=math.clamp(i,1,v.n) M,O_,ON=v.jaw[n],v.lips[n],v.on[n]
 local w=v.warp local a=w[1] for _,b in w do if b[1]<=T+1e-6 then a=b else return a[2]+(b[2]-a[2])*(T-a[1])/(b[1]-a[1]) end end
 return a[2]
end
-- 1. "Esta calabaza esconde un fuego. Y solo una persona en todo Roblox podia encenderlo."
scene[1]=function(t)
 body(m,{x=k(t,{0,1.12,1.2,1.12,1.9,1.3,5,1.3}),yaw=k(t,{0,2.86,1.7,2.84,2.2,2.84,5,2.88}),lean=k(t,{0,.24,1.0,.3,1.35,.34,1.9,.02,2.6,.0,3.0,.1,3.6,.02}),roll=.03*math.sin(t*2),
  pitch=k(t,{0,.02,1.3,.05,1.9,-.04,3,-.1,5,-.02}),turn=k(t,{0,.0,1.6,-.03,2.1,.2,2.9,.25,3.3,.1,5,.22}),tilt=k(t,{0,.06,1.2,-.1,2,.05,3.1,.14,4.2,-.05})})
 local up=k(t,{2.35,0,2.7,1,4.5,1,4.9,.6}) local one=at(m,1,.72,.42,.95,.05,1,.15,-1,0,0) one[1]+=V(0,k(t,{2.9,0,3.0,.25,3.12,0,3.55,0,3.65,.25,3.8,0}),0)
 put(m,1,mix(rest(.62,1.1),one,up)) put(m,-1,rest(2.12,1.0))
 clearFace() face.LipCornerPuller=k(t,{0,.75,1.2,.75,1.5,.25,3.6,.3,5,.4}) face.OuterBrowRaiser=k(t,{0,.9,1.3,.9,1.7,.2,2.7,.8,4,.4})
 face.EyeUpperLidRaiser=k(t,{0,.7,1.2,.7,1.6,0}) face.EyesLookRight=k(t,{0,.45,1.6,.45,1.95,0}) face.EyesLookDown=k(t,{0,.2,1.6,.2,1.95,0})
 face.JawDrop=math.max(k(t,{0,.3,.3,.1,.4,0}),talk(t,.15,1.9),talk(t,2.3,4.75)) blinks(t,{1.62,3.35,4.6})
 hat.CFrame=table_(.95) fire.Enabled=t<1.15
 ember.Brightness=k(t,{0,3.4,1.0,3.4,1.5,2.2,2.6,1.5,5,1.3})*flick(t)
 if t<2.0 then local z=k(t,{0,0,2,1}) shot(V(.2,5.0,9),V(.0,4.72,1),5.0-.35*z) elseif t<3.6 then local z=k(t,{2,0,3.6,1}) shot(V(.1,5.0,10),V(.12+.06*z,4.45,.9),5.3-.2*z) else local z=k(t,{3.6,0,5,1}) shot(V(.3,5.0,8),V(1.0,4.55,.6),3.7-.2*z) end
end
-- 2. "Es la Dusekkar. La hicieron para Matt Dusek, uno de los primeros empleados de Roblox."
scene[2]=function(t)
 if t<1.6 then -- held up high, like a trophy
  local r=k(t,{0,-.5,.28,.1,.42,0})
  body(m,{x=0,y=k(t,{0,-.25,.25,.14,.42,0}),yaw=pi+.08*math.sin(t*1.6),lean=k(t,{0,.12,.3,-.08}),roll=k(t,{0,.04,.5,0,1.6,-.03}),pitch=k(t,{0,.1,.4,.04}),turn=0,tilt=k(t,{0,-.05,.5,.04,1.6,.06})})
  local uc=m.UpperTorso.CFrame local c=uc*V(0,(3.88+r)*S,-.75*S)
  hat.CFrame=C(c)*A(0,pi+k(t,{0,-.25,.5,.0,1.6,.18}),k(t,{0,.04,.5,0,1.6,-.03}))
  for _,s in {1,-1} do arm(m,s,c+uc.RightVector*(s*.92*S)-V(0,1.4*S,0)+uc.LookVector*(-.35*S),V(-s*.2,1,0),V(0,1,-.2)) end
 else
  local u=t-1.6
  body(m,{x=1.3,yaw=2.85+.05*math.sin(t),lean=k(u,{0,.06,.5,.02,1.2,.1,2,.0,3.4,.05}),roll=.035*math.sin(t*2.1),twist=k(u,{0,-.05,1.4,.1,3.2,-.05}),pitch=k(u,{0,-.02,1.2,-.1,3.4,-.05}),turn=k(u,{0,-.1,.6,.2,3.4,.22}),tilt=k(u,{0,.08,.9,-.08,2,.12,3.2,-.04})})
  hat.CFrame=table_(.95)
  local w=k(u,{.1,0,.45,1,1.7,1,2.1,0}) local b=k(u,{1.7,0,2.05,1,2.9,1,3.3,.2})
  put(m,1,mix(rest(.62,1.1),{P(.3,3.75+.05*math.sin(t*6),1.95),V(-1,.12,.15),V(0,-1,.2)},w))
  put(m,-1,mix(rest(2.12,1.0),at(m,-1,1.15,.12,1.0,.6,.3,.6,0,1,-.2),b))
 end
 clearFace() face.LipCornerPuller=.5 face.OuterBrowRaiser=k(t,{0,.8,.8,.3,2,.7,3,.2}) face.EyesLookDown=k(t,{.1,.5,.6,.5,.9,0})
 face.JawDrop=math.max(talk(t,.1,1.05),talk(t,1.35,4.7)) blinks(t,{.75,2.5,4.1})
 ember.Brightness=1.3*flick(t)
 if t<1.6 then shot(V(.2,5.2,12),V(0,5.15,.4),6.1-.3*k(t,{0,0,1.6,1})) elseif t<3.5 then local z=k(t,{1.6,0,3.5,1}) shot(V(.1,5.0,10),V(.12+.06*z,4.45,.9),5.35-.25*z) else local z=k(t,{3.5,0,5,1}) shot(V(.5,4.9,8),V(1.05,4.5,.6),3.8-.2*z) end
end
-- 3. "En la foto salia con llamas. Te la ponias en un juego y... nada."
scene[3]=function(t)
 hat.CFrame=table_(.95) ember.Brightness=1.2*flick(t)
 body(m,{x=1.3,yaw=2.8,lean=k(t,{0,.1,.3,-.12,1.95,-.05}),roll=.03*math.sin(t*3),pitch=k(t,{0,.05,.3,.24,1.95,.2}),turn=k(t,{0,.1,.3,-.12,1.95,-.05}),tilt=k(t,{0,0,.4,-.12,1.3,.08})})
 put(m,1,mix(rest(.62,1.1),at(m,1,.75,1.0,.75,-.15,1,.2,-1,0,0),k(t,{0,.2,.3,1,1.95,.9}))) put(m,-1,rest(2.12,1.0))
 clearFace() face.OuterBrowRaiser=.9 face.EyeUpperLidRaiser=k(t,{0,0,.3,.9,1.2,.3}) face.LipCornerPuller=.45 face.EyesLookUp=.5 face.JawDrop=talk(t,.1,1.8) blinks(t,{1.25})
 local z=k(t,{0,0,1.95,1}) shot(V(.3,5.0,10),V(.12,4.75,.9),5.4-.25*z)
end
scene[11]=function(t)
  local u=t
  body(m,{x=0,y=k(u,{0,-.15,.18,.1,.35,0,1.5,0,1.75,-.12}),z=.3,yaw=pi+k(u,{0,.25,.35,0,1.4,0,1.9,.16}),lean=k(u,{0,.1,.3,-.12,1.4,-.1,1.8,.16,2.8,.18}),roll=k(u,{0,0,1.1,0,1.4,.1,1.9,0}),
   pitch=k(u,{0,0,.3,.12,.9,.12,1.15,.34,1.5,.34,1.9,-.22,2.8,-.26}),turn=k(u,{0,.1,.4,0,1.0,0,1.2,.22,1.55,-.2,1.85,0}),tilt=k(u,{0,0,1.7,0,2.1,.12})})
  local w=k(u,{0,0,.25,1,1.45,1,1.8,0})
  for _,s in {1,-1} do local lo=at(m,s,.95,-.62,.35,.1,-1,.2,-1,0,0) put(m,s,mix(lo,at(m,s,1.5,.78,.5,.5,1,.1,-.3,0,1),w)) end
  wear(m,hat) ember.Brightness=k(u,{0,.2,1.6,.2,1.9,.0})
  clearFace() shot(V(.35,5.1,11),V(0,4.55+.1*k(u,{0,0,2.8,1}),.5),k(u,{0,5.6,1.3,5.6,1.6,4.9,2.8,4.6}))
end
-- 4. "Por que? Llevaba un codigo que apagaba el fuego a todos, menos a Matt."
-- Nobody bounces or loops: each one stands, breathes and has one own reason to move; at the end the four look at Matt.
local off={1.7,2.15,99,2.6,3.05} local px={-2.35,-1.2,0,1.2,2.35}
local who={
 {turn={0,.1,.5,.32,1.5,.28,1.78,0,2.7,0,3.05,.5},pitch={0,.0,.4,.03,1.72,.03,1.9,.3,2.5,.28,2.85,-.02},lean={0,.0,1.72,.0,1.85,-.12,2.3,-.03,3,.03}}, -- chats with the next one, then looks up
 {turn={0,-.1,.6,-.2,1.3,-.16,1.7,-.12,1.86,-.28,2.12,-.26,2.3,.0,2.9,.0,3.2,.45},pitch={0,.02,2.15,.02,2.35,.28,2.8,.26,3.1,-.02},lean={0,.02,2.2,.04,2.35,-.08,2.9,.02}}, -- sees the first one go out
 {turn={0,.0,.9,.1,1.7,.04,2.3,-.12,3.1,-.1,3.4,-.42,3.75,-.4,4.0,.4,4.35,.38,4.62,.0},pitch={0,.0,3.3,.0,4.5,-.02,4.7,.07},lean={0,.0,4.5,.0,4.75,-.05}}, -- Matt: checks both sides, then shrugs
 {turn={0,.05,.8,.1,1.7,.06,2.0,-.3,2.5,-.28,2.75,.0,3.1,.0,3.4,-.45},pitch={0,.22,.9,.26,1.5,.05,2.6,.0,2.8,.3,3.05,.26,3.35,-.02},lean={0,-.05,1.5,.0,2.7,-.02}}, -- admires the fire
 {turn={0,-.2,.9,-.05,1.9,-.1,2.2,-.42,3.0,-.4,3.2,-.05,3.5,-.05,3.8,-.5},pitch={0,.0,3.05,.02,3.2,.26,3.45,.2,3.75,-.12},lean={0,.0,3.2,-.05,3.7,.1}}, -- the last one gives up
}
scene[4]=function(t)
 gone(m) local list={{matt,hat,fire,ember}} for _,c in crowd do table.insert(list,{c.b,c.h,c.fire,c.e}) end
 local place={3,1,2,4,5}
 for i,c in list do local n=place[i] local M,h=c[1],c[2] local o=off[n] local lit=t<o local main=n==3 local w=who[n]
  body(M,{x=px[n]*1.5,z=main and .1 or -1.1-.9*math.abs(n-3),yaw=pi-px[n]*.05,lean=k(t,w.lean)+.012*math.sin(t*(1.5+.13*n)+n*2.1),twist=.35*k(t,w.turn),roll=.012*math.sin(t*(.9+.1*n)+n*1.7),
   pitch=k(t,w.pitch),turn=.65*k(t,w.turn)})
  for _,s in {1,-1} do local lo=at(M,s,.95,-.62,.35,.1,-1,.2,-1,0,0) local palms=at(M,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2) local up=at(M,s,1.05,.75,.75,.2,1,.1,-.3,0,1) local q=lo
   if n==1 then q=mix(lo,s==1 and palms or lo,k(t,{.1,0,.45,.8,1.2,.7,1.6,0})) q=mix(q,up,k(t,{o+.05,0,o+.22,1,o+.7,.9,o+1.1,0}))
   elseif n==2 then q=mix(lo,s==-1 and up or lo,k(t,{o+.1,0,o+.4,1,o+.85,.9,o+1.2,0}))
   elseif n==4 then q=mix(lo,palms,k(t,{o+.3,0,o+.6,1,o+1.5,1,o+1.9,.2}))
   elseif main then q=mix(lo,palms,k(t,{4.3,0,4.6,1})) end
   put(M,s,q) end
  if main then wear(matt,hat) else h.CFrame=M.Head.CFrame*M.Head.HatAttachment.CFrame*h.HatAttachment.CFrame:Inverse() end
  c[3].Enabled=lit c[4].Brightness=(lit and 2 or 0)*flick(t+n) end
 clearFace() local z=k(t,{0,0,1.3,1}) local y=k(t,{3.2,0,3.75,1}) shot(V(0,4.6,15),V(0,6.3-.6*y,.2),8.9-.6*z-2.3*y)
end
-- 5. The bacon tries to light it. No words.
scene[5]=function(t)
 body(m,{x=k(t,{0,1.30,.55,1.18,1.1,1.36,1.5,1.12,1.95,1.10,2.2,1.32,3.1,1.3,3.6,1.02,3.86,1.0,3.99,1.52,4.5,1.42,6,1.38}),y=k(t,{1.95,0,2.1,.07,2.22,0,2.32,.05,2.44,0,3.9,0,3.98,.12,4.2,0}),
  yaw=k(t,{0,2.72,1.95,2.68,2.2,2.75,3.1,2.72,3.6,2.62,3.9,2.62,4.05,2.7,4.8,2.75,6.2,2.75}),
  lean=k(t,{0,.05,.55,.22,.75,.22,1.1,-.16,1.25,-.16,1.5,.32,1.95,.36,2.15,.02,2.9,-.02,3.1,.0,3.6,.42,3.86,.44,3.99,-.36,4.3,-.26,4.6,-.02,5.5,0,5.58,.10,5.8,.0})+.012*math.sin(t*4.4),
  twist=k(t,{1.95,0,2.3,.1,3,-.06,3.4,0}),roll=k(t,{0,.03,.55,-.05,1.1,.04,2,0,3.6,.09,3.95,-.06,4.6,0}),
  pitch=k(t,{0,-.1,.55,-.02,1.1,.2,1.5,-.06,1.95,-.05,2.2,-.08,2.9,-.1,3.6,.18,3.86,.2,3.98,.42,4.35,.1,4.8,-.05,5.45,-.03,5.58,-.2,5.8,-.04}),
  turn=k(t,{0,-.08,.6,-.12,1.95,-.12,2.3,-.06,2.7,-.06,2.9,.3,3.12,.3,3.45,-.1,3.86,-.1,4.0,.0,4.9,.0,5.15,.34,6.2,.36}),
  tilt=k(t,{0,.12,.55,-.1,1.1,.03,1.95,0,2.25,.16,2.7,.05,3.6,-.16,3.95,.1,4.4,-.08,4.9,.03,5.5,0})})
 local fists=k(t,{1.95,0,2.18,1,2.72,1,3.05,0}) local scare=k(t,{3.88,0,4.0,1,4.3,.8,4.75,0}) local jig=math.sin(t*26)*.045*k(t,{2.1,0,2.2,1,2.6,1,2.75,0})
 for _,s in {1,-1} do local r=s==1 and rest(.62,1.12) or rest(2.12,.98)
  put(m,s,mix(mix(r,at(m,s,.62,.12+jig*s,1.0,0,1,.25,-1,0,0),fists),at(m,s,1.0,.5,1.0,.25,1,.1,-.2,0,1),scare)) end
 clearFace() blinks(t,{.38,2.82,4.93,5.11,5.6})
 face.EyeClosed=math.max(face.EyeClosed,k(t,{3.9,0,3.94,1,4.62,1,4.72,0}),.32*k(t,{1.2,0,1.4,1,1.85,1,1.95,0}),.36*k(t,{3.3,0,3.5,1,3.84,1,3.88,0}),.3*k(t,{4.95,0,5.2,1}))
 face.LipCornerPuller=k(t,{0,.55,.6,.55,.95,0,1.95,0,2.15,1,2.6,1,2.85,0}) face.LipCornerDown=k(t,{2.7,0,2.9,.7,3.2,.5,3.5,.0,4.7,0,5.15,.55,6,.6})
 face.JawDrop=k(t,{.65,0,1.05,.55,1.2,.2,1.35,.12,1.95,.1,2.15,.45,2.6,.4,2.8,0,3.86,0,3.94,.75,4.25,.3,4.6,0,5.45,0,5.55,.5,5.75,.0}) if VOZ and t>4 then face.JawDrop=math.max(face.JawDrop,M) end
 face.Pucker=k(t,{1.1,0,1.3,1,1.9,1,2.0,0,5.48,0,5.55,.6,5.7,0}) face.Funneler=k(t,{1.1,0,1.3,.5,1.9,.5,2.0,0}) face.CheekPuff=k(t,{.95,0,1.15,1,1.85,.5,1.95,0})
 face.OuterBrowRaiser=k(t,{0,.6,.6,.6,1.1,1,1.3,0,1.95,0,2.15,1,2.6,1,2.85,0,3.88,0,3.95,1,4.4,0}) face.BrowLowerer=k(t,{1.2,0,1.4,.7,1.9,.7,2,0,3.2,0,3.5,.6,3.85,.6,3.9,0,4.9,0,5.2,.45})
 face.EyeUpperLidRaiser=k(t,{2,0,2.15,.8,2.6,.8,2.8,0}) face.EyesLookRight=k(t,{0,.35,1.95,.35,2.7,.4,2.9,0,3.1,0,3.4,.4,3.9,0}) face.EyesLookDown=k(t,{0,.35,1.95,.35,2.2,.25,2.7,.25,2.9,0,3.15,0,3.5,.3,3.88,.1,4.6,0})
 local shake=.03*math.sin(t*95)*k(t,{3.62,0,3.82,1,3.9,1,4.1,0})
 hat.CFrame=table_(.95)*A(0,0,shake)+V(shake,k(t,{3.8,0,3.86,-.04,3.95,.16,4.08,0,4.15,.04,4.22,0}),0)*S
 local mo=(m.Head.CFrame*C(0,-.1*S,-.6*S)).Position local from=hat.Position+V(.75,.1,.75)*S jet.CFrame=C(from)*swing(V(0,1,0),mo-from)
 mouth.CFrame=m.Head.CFrame*C(0,-.27*S,-.62*S)*A(-pi/2+.35,0,0)
 ember.Brightness=k(t,{0,.9,1.3,.9,1.8,3.2,2.1,2.4,2.3,3.2,2.5,1,2.62,1.8,2.8,.2})*flick(t)
 blow(pj,t>=3.8 and t<4.25) blow(pm,t>=5.5 and t<5.66) for _,s in pm do s.TimeScale=.6 end smoke.Enabled=t>=3.83
 local sh=.05*k(t,{3.86,0,3.9,1,4.3,0}) local j=V(math.sin(t*80)*sh,math.sin(t*67)*sh,0)
 if t<1.98 then local z=k(t,{0,0,1.98,1}) shot(V(-.1+.3*z,5.1,10),V(.0,4.45,1.0),5.4-.6*z)
 elseif t<3.14 then local z=k(t,{1.98,0,3.1,1}) shot(V(.1,5.0,8),V(.86+.06*z,4.55,.6),3.9-.35*z)
 elseif t<4.55 then local z=k(t,{3.14,0,3.84,1,3.9,1,4.05,.3}) shot(V(.5,4.85,9),V(.1,4.5,1.0)+j,4.7-.7*z)
 else local z=k(t,{4.55,0,6.2,1}) shot(V(.55,5.0,7),V(1.25,4.72,.4),3.15-.65*z) end
end
-- 6. "En 2025, los jugadores pidieron que lo arreglaran. Y que paso? Quitaron el fuego de la foto tambien."
scene[6]=function(t)
 hat.CFrame=table_(.95) ember.Brightness=1.2*flick(t)
 body(m,{x=k(t,{0,1.5,4.7,1.48,4.9,1.62,7.2,1.5}),yaw=k(t,{0,2.88,3.2,2.85,3.7,2.72,5.4,2.7,5.8,2.85}),lean=k(t,{0,.02,1,.08,2,.0,3.3,.0,3.9,.14,4.75,.17,4.92,-.24,5.4,-.12,6,.02}),roll=.03*math.sin(t*2.2),
  pitch=k(t,{0,.02,.5,.16,1.1,-.02,3.2,-.02,3.6,.2,4.8,.22,4.95,.3,5.6,.02,7.2,-.08}),turn=k(t,{0,.15,3.2,.15,3.7,-.2,5.4,-.2,5.8,.22,7.2,.25}),tilt=k(t,{0,0,1,.1,2.4,-.08,3.4,0,6.2,.12})})
 local beg=k(t,{.8,0,1.2,1,2.7,1,3.1,0}) local wow=k(t,{4.8,0,4.98,1,5.5,1,5.9,0}) local sh=k(t,{6,0,6.3,1,6.8,1,7.1,.3})
 for _,s in {1,-1} do local r=s==1 and rest(1.0,1.1) or rest(2.3,1.0)
  local b=at(m,s,.3,.3+.05*math.sin(t*14),1.15,-.12,1,.3,-1,0,0)
  put(m,s,mix(mix(mix(r,b,beg),at(m,s,.78,.95,.62,-.1,1,.0,-1,0,0),wow),at(m,s,1.25,.05,.95,.7,.25,.6,0,1,-.2),sh)) end
 clearFace() face.JawDrop=math.max(talk(t,.1,2.95),talk(t,3.25,4.1),k(t,{4.8,0,4.95,.85,5.4,.7,5.7,0}),talk(t,5.75,6.9)*.8)
 face.OuterBrowRaiser=k(t,{0,.2,1,.8,2.6,.6,3.2,.2,4.8,.3,4.95,1,5.6,.8,6,.2}) face.LipCornerPuller=k(t,{0,.35,3,.35,3.6,.8,4.7,.8,4.85,0}) face.LipCornerDown=k(t,{5.3,0,5.8,.6,7.2,.7}) face.EyeUpperLidRaiser=k(t,{4.8,0,4.95,1,5.5,.7,5.8,0})
 face.EyesLookRight=k(t,{3.2,0,3.5,.4,5.4,.4,5.7,0}) blinks(t,{1.5,3.3,5.66,6.5})
 if t<3.2 then local z=k(t,{0,0,3.2,1}) shot(V(.2,5.0,10),V(.14,4.75,.9),5.45-.25*z) elseif t<5.45 then local z=k(t,{3.2,0,4.6,1}) shot(V(.5,4.95,8),V(1.1,4.95,.5),4.5-.3*z) else local z=k(t,{5.45,0,7.2,1}) shot(V(.2,5.0,10),V(.2+.1*z,4.7,.9),5.2-.35*z) end
end
-- 7. "El fuego sigue ahi dentro, apagado. Y desde el 28 de diciembre es limited: la mas barata pasa de 7 millones de Robux."
scene[7]=function(t)
 hat.CFrame=table_(.12,0)
 ember.Brightness=k(t,{0,.6,.6,2.6,1.6,3,2.4,1.2})*flick(t)
 body(m,{x=k(t,{0,.35,.6,.12,2.5,.05}),z=-.55,y=k(t,{0,-.5,.5,.18,2.5,.2}),yaw=pi,lean=.42,pitch=.1,tilt=k(t,{0,.2,.8,-.1,2.5,.08})})
  for _,s in {1,-1} do put(m,s,rest(s==1 and -1.1 or 1.2,.95)) end
  clearFace() face.EyesLookDown=.8 face.EyeUpperLidRaiser=.5 face.OuterBrowRaiser=.8 face.LipCornerPuller=.3 face.JawDrop=talk(t,.1,2.2) blinks(t,{1.3})
  local z=k(t,{.2,0,2.5,.7}) shot(V(.1,4.5,9),V(0,4.55-.65*z,1.7),4.9-2.3*z)
end
-- 10. "Hoy, la mas barata pasa de 7 millones de Robux." (its clock starts at 4.6 of the old scene 7)
scene[10]=function(u) local t=u+4.45
  hat.CFrame=table_(.95) ember.Brightness=1.2*flick(t)
  body(m,{x=k(t,{2.5,1.2,6.4,1.25,6.6,1.45,8,1.4}),y=k(t,{6.4,0,6.52,.26,6.72,0,7.1,0,7.42,-2.3,7.95,-2.3,8.25,-1.0,9.2,-.95}),z=k(t,{7.0,.02,7.3,-.45}),yaw=k(t,{2.5,2.7,8,2.85}),lean=k(t,{2.5,.1,3.2,.0,4.6,.06,6.35,.05,6.55,-.26,7,-.14,8,-.02}),roll=.035*math.sin(t*2.3),
   pitch=k(t,{2.5,.0,4,-.06,6.35,-.05,6.55,.22,7.2,.02}),turn=k(t,{2.5,.1,5,.2,8,.24}),tilt=k(t,{2.5,.1,3.8,-.08,5,.1,6.3,-.03,7.5,.1})})
  local pt=k(t,{2.7,0,3.05,1,4.4,1,4.8,0}) local oh=k(t,{6.38,0,6.56,1,7.6,1,7.95,.4})
  for _,s in {1,-1} do local r=s==1 and rest(.62,1.1) or rest(2.12,1.0) local q=s==1 and mix(r,at(m,s,.95,.2,1.15,.35,.2,1,0,1,-.2),pt) or r
   put(m,s,mix(mix(q,at(m,s,.78,.95,.62,-.1,1,.0,-1,0,0),oh),mix(at(m,s,.95,-.4,.35,.1,-1,.2,-1,0,0),r,k(t,{7.95,0,8.25,1})),k(t,{7.1,0,7.35,1}))) end -- faints behind the counter and peeks
  clearFace() face.JawDrop=math.max(talk(t,2.7,6.3),k(t,{6.38,0,6.55,.9,7.5,.7,8,.3})) face.LipCornerPuller=k(t,{2.5,.4,6.2,.4,6.4,0}) face.OuterBrowRaiser=k(t,{2.5,.3,3,.8,4,.3,6.38,.3,6.55,1}) face.EyeUpperLidRaiser=k(t,{6.38,0,6.55,1,7.8,.6}) blinks(t,{3.2,4.9,7.3})
  local z=k(t,{2.55,0,6.3,1,6.6,2}) if t<6.42 then shot(V(.3,5.0,10),V(.1+.06*z,4.5,.9),5.45-.22*z) else shot(V(.5,4.95,8),V(1.2,4.75,.5),4.0-.35*k(t,{6.42,0,8.2,1})) end
end
-- 9. "En 2010 salio de un regalo del Giftsplosion. Y el 28 de diciembre, en el nuevo Giftsplosion, Roblox la volvio limited."
local box=set:WaitForChild("Box") local bs=box.Size*4 box.CFrame=away
local stars=Instance.new("Sparkles",spark) stars.Enabled=false stars.SparkleColor=Color3.fromRGB(255,214,120) stars.TimeScale=.7
local tag=Instance.new("Part") tag.Anchored=true tag.CanCollide=false tag.Size=V(2.5,.72,.14)*S tag.Color=Color3.fromHex("0c8a3e") tag.Material=Enum.Material.SmoothPlastic tag.CFrame=away tag.Parent=set
do local g=Instance.new("SurfaceGui",tag) g.Face=Enum.NormalId.Back g.CanvasSize=Vector2.new(400,115) g.LightInfluence=.2
 local l=Instance.new("TextLabel",g) l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.BuilderSansExtraBold l.TextScaled=true l.TextColor3=Color3.new(1,1,1) l.Text="LIMITED" end
scene[9]=function(t)
 local pop=1.25 local X,Z=-1.18,1.55
 body(m,{x=k(t,{0,1.42,.8,1.3,1.2,1.25,1.4,1.62,2.4,1.4}),y=k(t,{pop,0,pop+.12,.16,pop+.3,0,3.55,0,3.66,.1,3.8,0}),yaw=k(t,{0,2.7,1.9,2.7,2.5,2.86}),lean=k(t,{0,.12,.9,.28,pop,.3,pop+.14,-.3,pop+.5,-.12,2.3,.02,3.3,-.08,3.52,.22,3.9,.02}),roll=.03*math.sin(t*2.2),
  pitch=k(t,{0,.02,1.2,.1,1.4,.3,1.9,.14,2.5,-.05}),turn=k(t,{0,-.12,2.1,-.12,2.5,.2,3.3,.1,3.6,-.1,4.0,.2}),tilt=k(t,{0,.1,.6,-.12,1.1,.1,1.5,0,3,.1,4.6,-.08})})
 local wow=k(t,{pop,0,pop+.14,1,1.95,1,2.35,0}) local raise=k(t,{2.95,0,3.25,1,3.42,1,3.55,0}) local open=k(t,{4.1,0,4.4,1,5.1,1,5.4,.3})
 for _,s in {1,-1} do local r=s==1 and rest(.72,1.12) or rest(2.2,1.0)
  local q=mix(r,at(m,s,.8,.9,.7,-.1,1,.0,-1,0,0),wow) if s==1 then q=mix(q,at(m,s,.8,1.15,.75,0,1,.1,-1,0,0),raise) end
  put(m,s,mix(q,at(m,s,1.2,.1,1.0,.6,.25,.6,0,1,-.2),open)) end
 local sh=k(t,{.25,0,.5,1,1.2,1.8})*(t<pop and 1 or 0)
 local g=k(t,{1.0,1,pop,1.16}) local bh=bs.Y*g
 box.Size=bs*g box.CFrame=t<pop and C(P(X,2.585,Z)+V(0,bh/2+math.abs(math.sin(t*22))*.16*sh,0))*A(0,pi+.25+.05*sh*math.sin(t*41),.06*sh*math.sin(t*34)) or away
 local z=k(t,{pop,.25,pop+.22,1.12,pop+.36,1}) hat.Size=hs0*z
 hat.CFrame=t<pop and away or C(P(X-.12,2.585+k(t,{pop,.55,pop+.24,1.25,pop+.5,0,pop+.58,.12,pop+.68,0}),Z+.17)+V(0,HY*z,0))*A(0,pi+.95+k(t,{pop,-3.2,pop+.5,0}),0)
 spark.CFrame=C(P(X,3.9,Z)) stars.Enabled=t>=pop and t<pop+.35 ember2.Brightness=k(t,{pop-.01,0,pop,1.3,pop+.5,0})
 ember.Brightness=t<pop and 0 or 1.6*flick(t)
 local d=k(t,{3.42,3.2,3.56,0,3.62,.1,3.7,0}) tag.CFrame=t<3.42 and away or C(P(.25,2.95+d,3.76))*A(-.12,-.03,k(t,{3.42,.25,3.56,-.05,3.7,.02}))
 clearFace() face.JawDrop=math.max(talk(t,.1,1.15),k(t,{pop,0,pop+.1,.85,1.8,.4,2.0,0}),talk(t,2.05,3.3),talk(t,3.75,5.3)) face.LipCornerPuller=k(t,{0,.4,1.1,.6,1.3,0,1.9,.7,3.3,.4,3.7,.8,5.6,.5}) face.OuterBrowRaiser=k(t,{0,.6,1.1,.8,1.3,1,2,.5,3,.2,3.6,.9,4.4,.3})
 face.EyeUpperLidRaiser=k(t,{pop,0,pop+.1,1,1.9,0}) face.EyesLookRight=k(t,{0,.4,1.9,.4,2.3,0}) face.EyesLookDown=k(t,{0,.3,1.1,.3,1.3,0,3.4,0,3.55,.5,3.9,0}) blinks(t,{.6,2.2,3.95,5.0})
 local j=.05*k(t,{3.54,0,3.57,1,3.85,0})*math.sin(t*75)
 if t<2.3 then local y=k(t,{0,0,1.2,1}) shot(V(.1,5.0,10),V(.12,4.5+.12*k(t,{pop,0,pop+.3,1}),.9),5.35-.3*y) else local y=k(t,{2.3,0,5.6,1}) shot(V(.0,4.9,10),V(.14,4.35+j,1),5.2-.25*y) end
end
-- 8. "Si fuera tuya, querrias fuego para todos, o solo para Matt?" Then the fire wakes up and the host points at the card of the game.
scene[8]=function(t)
 body(m,{x=1.3,yaw=k(t,{0,2.85,3.4,2.85,4.4,2.86}),lean=k(t,{0,0,.6,.1,1.6,.0,3.5,.03,3.8,-.2,4.3,.02,6.3,.04}),roll=.03*math.sin(t*2),pitch=k(t,{0,-.08,3.4,-.04,3.8,.1,4.2,.0,4.6,.12,5.2,-.02}),turn=k(t,{0,.22,3.4,.22,4.2,.0}),tilt=k(t,{0,.08,1.3,-.12,2.6,.12,4.4,.06})})
 local a=k(t,{.9,0,1.2,1,2.0,1,2.4,.0}) local b=k(t,{2.1,0,2.45,1,3.2,1,3.6,0})
 put(m,1,mix(mix(rest(.62,1.1),at(m,1,1.2,.1,1.0,.6,.25,.6,0,1,-.2),b),at(m,1,.75,1.1+k(t,{4.5,0,4.62,.09,4.78,0,4.9,.07,5.06,0}),.8,-.1,1,.1,-1,0,0),k(t,{4.1,0,4.45,1}))) put(m,-1,mix(rest(2.12,1.0),at(m,-1,1.2,.1,1.0,.6,.25,.6,0,1,-.2),a))
 clearFace() face.JawDrop=math.max(talk(t,.1,3.3),k(t,{3.7,0,4.0,.45,4.6,.3})) face.LipCornerPuller=k(t,{0,.45,3.5,.5,4,.75}) face.OuterBrowRaiser=k(t,{0,.3,1,.8,1.8,.3,2.5,.8,3.4,.4,4,.9}) face.EyesLookRight=k(t,{3.4,0,3.8,.45,4.2,0}) face.EyesLookUp=k(t,{4.3,0,4.5,.6,5.1,0}) face.EyeUpperLidRaiser=k(t,{3.6,0,3.95,.7}) blinks(t,{.8,2.2,3.5,5.3})
 hat.CFrame=table_(.95) ember.Brightness=k(t,{0,1.3,3.4,1.5,3.8,3.4})*flick(t) fire.Enabled=t>=3.5
 local z=k(t,{0,0,3.4,1}) local y=k(t,{3.4,0,4.3,1}) shot(V(.1,5.0,10),V(.2-.1*y,4.4+.4*y,.9),5.3-.3*z+.4*y)
end

local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,8 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[8].BackgroundColor3=Color3.new(1,0,0)
local n,last=0,nil
Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local sc=RS:GetAttribute("scene") or 1 local still=RS:GetAttribute("still") local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/K),(VOZ and VOZ[sc].n or math.floor(LEN[sc]*24+.5))) n+=1 elseif not still then n=0 end
 if last~=sc then last=sc spot(sc) gone(matt) for _,c in crowd do c.fire.Enabled=false c.h.CFrame=away gone(c.b) end box.CFrame=away tag.CFrame=away hat.Size=hs0 hat.CFrame=away stars.Enabled=false fire.Enabled=false smoke.Enabled=false blow(pj,false) blow(pm,false) ember2.Brightness=0 end
 for b=0,7 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 O=(sc==4 or sc==11) and game_ or office local t=i/24 if VOZ then t=warp(sc,i) end clearFace() scene[sc](t) if VOZ and ON>0 then local more=face.JawDrop-M face.JawDrop=M+.2*math.max(0,more) face.Funneler=math.max(face.Funneler,O_*.8) face.Pucker=math.max(face.Pucker,O_*.35) end setFace() core.CFrame=hat.CFrame*C(0,-.35*S,0)
 local wearing=sc==4 or sc==11 m.Head.Transparency=wearing and 1 or 0
 for _,c in crowd do c.b.Head.Transparency=1 end
 hair.CFrame=wearing and away or m.Head.CFrame*(sc==5 and A(k(t,{3.88,0,3.98,.12,4.2,-.03,4.4,0}),0,0) or C())*m.Head.HairAttachment.CFrame*hair.HairAttachment.CFrame:Inverse()
 RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)
