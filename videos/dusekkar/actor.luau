-- "The hidden fire" (Dusekkar, 1474657): the bacon host acted frame by frame. LocalScript for Play in a Baseplate with
-- workspace.Take (bacon "B" and hat "Duse"), Home (Happy Home in Robloxia) with Bar (counter) and Cross (Crossroads), everything x3 (set.luau, places.luau). Attributes of ReplicatedStorage: scene (1-13, see LEN; order in voz_a_escena.py), still (a
-- frame, to look at it) or go = true (films from frame 0). Each frame of video lasts K frames of screen; the squares on the
-- side write its number. The camera lies on its side. Fire and Smoke are the hat's own, only slowed down with TimeScale.
local set=workspace:WaitForChild("Take") local m=set:WaitForChild("B") local matt=set:WaitForChild("Matt") local hat=set:WaitForChild("Duse")
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
-- yard: the same garden without the counter, close to the pale wall (blue smoke shows there)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local office,game_=C(0,1050,0),C(8000,1050,0) local yard=C(0,1050.01,0) local O=office local S=3 local K=8 local pi=math.pi
local LEN={3.7,4.9,1.95,5.2,2.3,7.2,2.6,3.35,5.6,4.7,2.85,2.4,7.2}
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
local SPOT={house={4,105,0},slide={-80,5,0},trees={100,40,-40},wall={4,8,0}} local WHERE={"house","house","slide",nil,"wall","trees","house","house","house","trees",nil,"wall","slide"}
local home=workspace:WaitForChild("Home") local bar=workspace:WaitForChild("Bar") local barAt=bar:GetPivot()
local function spot(sc) local q=SPOT[WHERE[sc] or "house"] home:PivotTo(office*A(0,math.rad(q[3]),0)*C((4-q[1])*S,0,(105-q[2])*S)) bar:PivotTo((sc==5 or sc==12) and C(0,-900,0) or barAt) end

local function effects(h)
 local fi,sm=h:FindFirstChildWhichIsA("Fire",true),h:FindFirstChildWhichIsA("Smoke",true)
 fi.Enabled=false sm.Enabled=false fi.TimeScale=ts sm.TimeScale=ts
 return fi,sm
end
local fire,smoke=effects(hat)
-- a flame that is put out does not stay floating: what is left of it runs at full speed
local function burn(f,on) f.Enabled=on f.TimeScale=on and ts or 1 end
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
-- 1. "Solo una persona en todo Roblox podia encender esta calabaza." It burns, he shows it off, and it goes out in his face.
scene[1]=function(t)
 body(m,{x=k(t,{0,1.16,1.3,1.2,2.7,1.12,2.95,1.3,3.7,1.28}),yaw=k(t,{0,2.84,3,2.8}),lean=k(t,{0,.2,.45,.02,1.4,.04,2.2,.12,2.75,.2,2.92,-.18,3.3,-.04}),roll=k(t,{0,.04,.7,-.03,1.9,.03,3,-.02}),
  pitch=k(t,{0,.04,.5,-.06,2.1,-.02,2.7,.04,2.9,.14,3.3,-.08}),turn=k(t,{0,.0,.4,.22,1.7,.2,2.1,-.1,2.7,-.14,3.0,-.12,3.4,.2}),tilt=k(t,{0,.08,.6,-.1,1.5,.1,2.4,-.04,3.3,.12})})
 local up=k(t,{.15,0,.45,1,1.45,1,1.8,0}) local one=at(m,1,.72,.42,.95,.05,1,.15,-1,0,0) one[1]+=V(0,k(t,{.45,0,.6,.2,.78,0}),0)
 local show=k(t,{1.85,0,2.2,1,2.75,1,2.95,0}) local oh=k(t,{2.8,0,2.95,1,3.35,1,3.65,.4})
 put(m,1,mix(mix(rest(.62,1.1),one,up),at(m,1,.66,.05,1.1,.35,.3,1,0,1,-.2),show)) put(m,-1,mix(rest(2.12,1.0),at(m,-1,1.05,.45,1.0,.2,1,.1,-.3,0,1),oh))
 clearFace() face.LipCornerPuller=k(t,{0,.7,2.7,.6,2.85,0}) face.LipCornerDown=k(t,{3,0,3.3,.6}) face.OuterBrowRaiser=k(t,{0,.9,.7,.4,2,.7,2.8,.5,2.92,1,3.4,.4})
 face.EyeUpperLidRaiser=k(t,{0,.5,.5,0,2.82,0,2.92,1,3.4,.2}) face.EyesLookRight=k(t,{0,.4,.35,0,1.9,0,2.1,.45,3.1,.45,3.4,0}) face.JawDrop=math.max(talk(t,.05,2.8),k(t,{2.82,0,2.95,.5,3.3,0})) blinks(t,{.3,1.85,3.35})
 local o=2.82 hat.CFrame=table_(.95) burn(fire,t<o) ember.Brightness=k(t,{0,3.4,o-.02,3.4,o+.2,.9,3.7,.9})*flick(t)
 local z=k(t,{0,0,3.7,1}) shot(V(.0,5.0,10),V(-.12+.12*z,4.75-.15*z,.9),5.8-.6*z)
end
-- 2. "Es la Dusekkar, un sombrero que hicieron para" (held up like a trophy) "Matt Dusek, uno de los primeros empleados" (Matt lights it)
scene[2]=function(t)
 if t<1.65 then
  local r=k(t,{0,-.5,.28,.1,.42,0})
  body(m,{x=0,y=k(t,{0,-.25,.25,.14,.42,0}),yaw=pi+.08*math.sin(t*1.6),lean=k(t,{0,.12,.3,-.08}),roll=k(t,{0,.04,.5,0,1.6,-.03}),pitch=k(t,{0,.1,.4,.04}),turn=0,tilt=k(t,{0,-.05,.5,.04,1.6,.06})})
  local uc=m.UpperTorso.CFrame local c=uc*V(0,(3.88+r)*S,-.75*S)
  hat.CFrame=C(c)*A(0,pi+k(t,{0,-.25,.5,.0,1.6,.18}),k(t,{0,.04,.5,0,1.6,-.03}))
  for _,s in {1,-1} do arm(m,s,c+uc.RightVector*(s*.92*S)-V(0,1.4*S,0)+uc.LookVector*(-.35*S),V(-s*.2,1,0),V(0,1,-.2)) end
  clearFace() face.LipCornerPuller=.5 face.OuterBrowRaiser=k(t,{0,.8,.8,.3,1.6,.5}) face.EyesLookDown=k(t,{.1,.5,.6,.5,.9,0}) blinks(t,{.75}) face.JawDrop=talk(t,.1,1.6)
  ember.Brightness=1.3*flick(t) shot(V(.2,5.2,12),V(0,5.15,.4),6.1-.3*k(t,{0,0,1.6,1})) return
 end
 gone(m) local u=t-1.7 local o=.42
 body(matt,{x=0,z=.1,yaw=pi+k(u,{0,.22,1.2,.08,3.2,-.06}),lean=k(u,{0,.1,.5,-.05,1.1,0,3.2,.02}),pitch=k(u,{0,-.26,.25,-.26,.55,.1,1.3,.0,2.2,.03,2.5,-.06,2.75,.02}),turn=k(u,{0,-.1,.6,0,1.5,.22,2.3,.18,2.8,0}),tilt=k(u,{0,0,1.4,.07,2.9,-.03})})
 for _,s in {1,-1} do local lo=at(matt,s,.95,-.62,.35,.1,-1,.2,-1,0,0) local q=lo
  if s==1 then q=mix(lo,at(matt,s,1.7,.5,.6,.35,1,.1,-.3,0,1),k(u,{0,.7,.2,1,.6,1,1.1,0})) end
  put(matt,s,mix(q,at(matt,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2),k(u,{1.2,0,1.6,1,2.7,.9,3.2,.5}))) end
 wear(matt,hat) burn(fire,u>=o) ember.Brightness=k(u,{o-.02,.2,o+.1,3,o+.4,2})*flick(t) clearFace()
 shot(V(0,4.6,15),V(0,5.75,.2),6.5-.5*k(u,{0,0,3.2,1}))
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
-- all dark when the voice says "menos a Matt"
local off={1.66,1.95,99,2.24,2.53} local soon={.04,.2,0,.36,.52} local px={-2.35,-1.2,0,1.2,2.35}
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
 for i,c in list do local n=place[i] local M,h=c[1],c[2] local o=off[n] local lit=t<o local main=n==3 local w=who[n] local T=t+soon[n]*math.clamp(t/1.2,0,1)
  body(M,{x=px[n]*1.5,z=main and .1 or -1.1-.9*math.abs(n-3),yaw=pi-px[n]*.05,lean=k(T,w.lean)+.012*math.sin(t*(1.5+.13*n)+n*2.1),twist=.35*k(T,w.turn),roll=.012*math.sin(t*(.9+.1*n)+n*1.7),
   pitch=k(T,w.pitch),turn=.65*k(T,w.turn)})
  for _,s in {1,-1} do local lo=at(M,s,.95,-.62,.35,.1,-1,.2,-1,0,0) local palms=at(M,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2) local up=at(M,s,1.05,.75,.75,.2,1,.1,-.3,0,1) local q=lo
   if n==1 then q=mix(lo,s==1 and palms or lo,k(t,{.1,0,.45,.8,1.2,.7,1.6,0})) q=mix(q,up,k(t,{o+.05,0,o+.22,1,o+.7,.9,o+1.1,0}))
   elseif n==2 then q=mix(lo,s==-1 and up or lo,k(t,{o+.1,0,o+.4,1,o+.85,.9,o+1.2,0}))
   elseif n==4 then q=mix(lo,palms,k(t,{o+.3,0,o+.6,1,o+1.5,1,o+1.9,.2}))
   elseif main then q=mix(lo,palms,k(t,{4.3,0,4.6,1})) end
   put(M,s,q) end
  if main then wear(matt,hat) else h.CFrame=M.Head.CFrame*M.Head.HatAttachment.CFrame*h.HatAttachment.CFrame:Inverse() end
  burn(c[3],lit) c[4].Brightness=(lit and 2 or 0)*flick(t+n) end
 clearFace() local z=k(t,{0,0,1.3,1}) local y=k(t,{3.2,0,3.75,1}) shot(V(0,4.6,15),V(0,6.3-.6*y,.2),8.9-.6*z-2.3*y)
end
-- 5. "La de Matt tambien soltaba humo azul." 12. "La tuya, ni fuego ni humo." Same place and same framing, to compare.
local function two() shot(V(0,4.6,15),V(0,6.15,.2),6.9) end
scene[5]=function(t)
 gone(m)
 body(matt,{x=0,z=.1,yaw=pi+k(t,{0,-.05,2.3,.05}),lean=k(t,{0,.02,.9,.0,1.2,-.08,2.3,-.05}),pitch=k(t,{0,.0,.8,.02,1.2,.24,1.7,.26,2.3,.02}),turn=k(t,{0,.12,.8,.0,1.3,-.1,2.3,.1})})
 for _,s in {1,-1} do local lo=at(matt,s,.95,-.62,.35,.1,-1,.2,-1,0,0) put(matt,s,mix(lo,at(matt,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2),k(t,{.6+.1*s,0,1.1+.1*s,1,2.3,.9}))) end
 wear(matt,hat) burn(fire,true) smoke.Enabled=t>=.12 smoke.TimeScale=math.min(1,ts*3) ember.Brightness=2*flick(t) clearFace() two()
end
scene[12]=function(t)
 body(m,{x=0,z=.1,y=k(t,{1.6,0,1.9,-.06}),yaw=pi+k(t,{0,-.05,2.4,.05}),lean=k(t,{0,-.1,.5,-.06,1.6,-.02,1.95,.2,2.4,.22}),pitch=k(t,{0,.0,.4,.02,.65,.3,1.5,.28,1.9,-.24,2.4,-.28}),turn=k(t,{0,.0,.6,-.2,1.05,-.16,1.25,.2,1.6,.0}),tilt=k(t,{0,0,1.8,.0,2.2,.1})})
 for _,s in {1,-1} do local lo=at(m,s,.95,-.62,.35,.1,-1,.2,-1,0,0) local up=at(m,s,1.05,.75,.75,.2,1,.1,-.3,0,1) put(m,s,mix(lo,up,s==1 and k(t,{.35,0,.65,1,1.55,1,1.85,0}) or k(t,{.85,0,1.15,1,1.6,1,1.9,0}))) end
 wear(m,hat) ember.Brightness=0 clearFace() two()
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
-- 8. "Si fuera tuya, querrias fuego para todos, o solo para Matt?" 
scene[8]=function(t)
 body(m,{x=1.3,yaw=k(t,{0,2.85,3.4,2.85,4.4,2.86}),lean=k(t,{0,0,.6,.1,1.6,.0,3.5,.03,3.8,-.2,4.3,.02,6.3,.04}),roll=.03*math.sin(t*2),pitch=k(t,{0,-.08,3.4,-.04,3.8,.1,4.2,.0,4.6,.12,5.2,-.02}),turn=k(t,{0,.22,3.4,.22,4.2,.0}),tilt=k(t,{0,.08,1.3,-.12,2.6,.12,4.4,.06})})
 local a=k(t,{.9,0,1.2,1,2.0,1,2.4,.0}) local b=k(t,{2.1,0,2.45,1,3.2,1,3.6,0})
 put(m,1,mix(mix(rest(.62,1.1),at(m,1,1.2,.1,1.0,.6,.25,.6,0,1,-.2),b),at(m,1,.75,1.1+k(t,{4.5,0,4.62,.09,4.78,0,4.9,.07,5.06,0}),.8,-.1,1,.1,-1,0,0),k(t,{4.1,0,4.45,1}))) put(m,-1,mix(rest(2.12,1.0),at(m,-1,1.2,.1,1.0,.6,.25,.6,0,1,-.2),a))
 clearFace() face.JawDrop=math.max(talk(t,.1,3.3),k(t,{3.7,0,4.0,.45,4.6,.3})) face.LipCornerPuller=k(t,{0,.45,3.5,.5,4,.75}) face.OuterBrowRaiser=k(t,{0,.3,1,.8,1.8,.3,2.5,.8,3.4,.4,4,.9}) face.EyesLookRight=k(t,{3.4,0,3.8,.45,4.2,0}) face.EyesLookUp=k(t,{4.3,0,4.5,.6,5.1,0}) face.EyeUpperLidRaiser=k(t,{3.6,0,3.95,.7}) blinks(t,{.8,2.2,3.5,5.3})
 hat.CFrame=table_(.95) ember.Brightness=1.3*flick(t)
 local z=k(t,{0,0,3.4,1}) local y=k(t,{3.4,0,4.3,1}) shot(V(.1,5.0,10),V(.2-.1*y,4.4+.4*y,.9),5.3-.3*z+.4*y)
end

-- 13. "¿No tienes siete millones? En Sale Place te pruebas la Dusekkar gratis. Ahi ves los sombreros nuevos y tambien te los pruebas gratis. Buscalo en Roblox."
-- He has nothing, puts the Dusekkar on (no fire, as the story says), then three new hats, and points at the icon.
local hats={} for i=1,3 do hats[i]=set:WaitForChild("Hat"..i) hats[i].CFrame=away for _,e in hats[i]:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=ts end end end
local HT={2.5,3.5,4.1,4.7} local bare,covered=false,false
scene[13]=function(t)
 local which=0 for i=1,4 do if t>=HT[i] then which=i end end local since=which>0 and t-HT[which] or 9 local hop=since<.3 and math.sin(since/.3*pi) or 0
 body(m,{x=.1,y=.05*hop,yaw=pi+k(t,{0,-.12,1.4,.05,2.3,0,3.0,.12,3.5,.0,4.0,-.2,4.5,.2,5.2,-.05,7.2,.03}),lean=k(t,{0,.1,.5,.02,1.4,.05,1.7,-.06,2.3,.02,5.6,.0,6.1,.08,7.2,.04}),roll=k(t,{0,.03,1,-.03,2.4,0,3.0,.04,3.6,0,4.1,.05,4.7,-.04,5.6,0}),
  pitch=k(t,{0,-.1,.5,-.02,1.35,-.08,1.65,.16,2.2,.12,2.5,.0,5.8,.03,6.1,.12,6.7,.0}),turn=k(t,{0,0,.3,.2,.6,-.2,.9,.14,1.2,0,2.5,0,2.8,.22,3.2,-.2,3.5,.0,4.1,.12,4.7,-.14,5.4,.0}),tilt=k(t,{0,.1,1,-.08,2.6,.04,3.5,-.06,4.1,.07,4.8,-.06,5.8,.03,7.2,0})})
 local no=k(t,{0,.6,.3,1,1.15,1,1.5,0}) local ad=k(t,{2.25,0,2.5,1,5.2,1,5.55,0}) local pt=k(t,{5.6,0,5.95,1})
 for _,s in {1,-1} do local r=rest(s==1 and -.85 or 1.0,1.05) local q=mix(r,at(m,s,1.2,.1,1.0,.6,.25,.6,0,1,-.2),no)
  q=mix(q,at(m,s,1.42,.7-.06*hop,.6,.15,1,.15,-1,0,0),ad)
  if s==1 then q=mix(q,at(m,1,1.2,1.0+k(t,{6.1,0,6.22,.09,6.37,0,6.49,.07,6.65,0}),.85,-.1,1,.1,-1,0,0),pt) end put(m,s,q) end
 hat.CFrame=away for _,h in hats do h.CFrame=away end if which==1 then wear(m,hat) elseif which>1 then wear(m,hats[which-1]) end covered=which==1 bare=covered or which>1 and hats[which-1]:GetAttribute("Bare")
 clearFace() face.JawDrop=talk(t,.05,6.9) face.LipCornerDown=k(t,{0,.5,1.1,.5,1.4,0}) face.LipCornerPuller=k(t,{1.4,0,1.7,.7,7.2,.7})
 face.OuterBrowRaiser=math.max(k(t,{0,.6,1.2,.4,1.6,.8,2.2,.3}),.9*hop) face.EyeUpperLidRaiser=.8*hop face.EyesLookUp=k(t,{1.5,0,1.65,.5,2.2,.4,2.4,0}) blinks(t,{1.42,3.85,5.5,6.7}) ember.Brightness=0
 local z=k(t,{0,0,2.2,1}) shot(V(.1,5.0,10),V(.05,4.75,.9),5.5-.25*z-.1*k(t,{5.6,0,7.2,1}))
end

-- BACKSTAGE: small lives of their own behind the host, in real seconds (T). A classic noob and his rival with the traffic cone:
-- chase (1), search (3), rocket at Crossroads (11), obby fall and respawn (6), the tower knocked down (9), John Doe at the tree (10), the chase turned around (8), friends (13).
local BS=Instance.new("Folder",workspace) BS.Name="Backstage"
local function piece(M,w,h,d,col) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.Size=V(w,h,d)*S p.BrickColor=BrickColor.new(col) p.Material=Enum.Material.Plastic p.TopSurface=0 p.BottomSurface=0 p.CFrame=away p.Parent=M return p end
local function person(name,skinc,shirt,pants)
 local M_=Instance.new("Model") M_.Name=name local q={M=M_} q.torso=piece(M_,2,2,1,shirt) q.torso.Name="Torso" q.head=piece(M_,2,1,1,skinc) q.head.Name="Head"
 local e=Instance.new("SpecialMesh",q.head) e.MeshType=Enum.MeshType.Head e.Scale=V(1.25,1.25,1.25) local d=Instance.new("Decal",q.head) d.Texture="rbxasset://textures/face.png" d.Face=Enum.NormalId.Front
 q.ra=piece(M_,1,2,1,skinc) q.la=piece(M_,1,2,1,skinc) q.rl=piece(M_,1,2,1,pants) q.ll=piece(M_,1,2,1,pants) M_.Parent=BS return q end
local noob=person("Noob","Bright yellow","Bright blue","Br. yellowish green") local rival=person("Rival","Light orange","Black","Dark stone grey")
local cone=set:WaitForChild("Cone") local doe=set:WaitForChild("JohnDoe") local doeBase do local b,s=doe:GetBoundingBox() doeBase=C(0,doe:GetPivot().Y-b.Y+s.Y/2,0) end
local sword=piece(BS,1,.8,4,"Medium stone grey") do local e=Instance.new("SpecialMesh",sword) e.MeshId="rbxasset://fonts/sword.mesh" e.TextureId="rbxasset://textures/SwordTexture.png" e.Scale=V(S,S,S) end
local tube=piece(BS,.8,.8,3.2,"Dark green") local rocket=piece(BS,.6,.6,2,"Bright red") local flame=Instance.new("Fire",rocket) flame.Size=5 flame.Heat=0 flame.TimeScale=ts flame.Enabled=false
local COL={"Bright red","Bright yellow","Bright blue","Bright green","Bright orange","Bright violet"} local bricks={} for i=1,6 do bricks[i]=piece(BS,2.6,1.2,2.6,COL[i]) end
local shield=Instance.new("ForceField") local boomed=false
local PARTS={{"torso",0,3,0},{"head",0,4.5,0},{"ra",1.5,3,0},{"la",-1.5,3,0},{"rl",.5,1,0},{"ll",-.5,1,0}}
local function pose(q,x,z,yaw,o) o=o or {} local R=O*C(x*S,(o.y or 0)*S,z*S)*A(o.lean or 0,yaw,0)*A(o.tip or 0,0,0) q.R=R
 q.torso.CFrame=R*C(0,3*S,0) q.head.CFrame=R*C(0,4.5*S,0)*A(0,o.turn or 0,0)
 for _,l in {{"ra",1.5,3.5,.5,o.ra},{"la",-1.5,3.5,.5,o.la},{"rl",.5,2,1,o.rl},{"ll",-.5,2,1,o.ll}} do q[l[1]].CFrame=R*C(l[2]*S,l[3]*S,0)*A(l[5] or 0,0,0)*C(0,-l[4]*S,0) end end
local function run(d) local w=math.sin(d*.85) return w end -- the step follows the distance walked
local function runs(q,x,z,yaw,d,o) o=o or {} local w=run(d)*.95 o.rl=w o.ll=-w o.ra=o.ra or -w o.la=o.la or w pose(q,x,z,yaw,o) end
-- the old way to lose: the six pieces fall apart on their own
local function broken(q,R,t,push) for i,v in PARTS do local s1,s2=math.sin(i*2.3),math.cos(i*4.1) local vx,vy,vz=s1*5+(push or 0),9+4*s2,s2*4
 local y=v[3]+vy*t-24*t*t local b=t if y<.5 then y=.5 b=(vy+math.sqrt(vy*vy+96*(v[3]-.5)))/48 end
 q[v[1]].CFrame=R*C((v[2]+vx*b)*S,y*S,(v[4]+vz*b)*S)*A(b*s1*7,b*s2*5,b*4*s1) end end
local function hold(q,g,c) g.CFrame=q.ra.CFrame*C(0,-1*S,0)*(c or A(-pi/2,0,0)*C(0,0,-1.5*S)) end
local function line(T,a,b,x0,x1) return x0+(x1-x0)*math.clamp((T-a)/(b-a),0,1) end
local function hop(T,at,len,h) local u=(T-at)/len return (u>0 and u<1) and 4*h*u*(1-u) or 0 end
local function off_(q) for _,v in PARTS do q[v[1]].CFrame=away end end
local back={}
back[1]=function(T) -- the noob runs for his life, the rival comes behind with the sword
 local d=line(T,.2,2.0,-15,17) runs(noob,d,-24,-pi/2,d,{y=hop(T,1.0,.5,1.6),ra=2.7,la=2.9})
 local e=line(T,.75,2.5,-15,17) runs(rival,e,-24.6,-pi/2,e,{ra=pi/2+k(T,{1.2,0,1.35,.9,1.5,-.3,1.7,0})}) hold(rival,sword) end
back[3]=function(T) -- he lost him: walks in, looks to one side and to the other
 local d=line(T,0,.8,-8,-4.6) local yaw=k(T,{.75,-pi/2,1.0,pi*.85}) if T<.8 then runs(rival,d,-17,yaw,d,{ra=.5}) else pose(rival,d,-17,yaw,{turn=k(T,{1.0,0,1.25,.8,1.6,.8,1.9,-.8}),ra=.4}) end hold(rival,sword) end
back[11]=function(T) -- Crossroads: the noob answers with a rocket
 pose(noob,-4.6,-13,-pi/2,{ra=pi/2+k(T,{.62,0,.68,.35,.95,0}),la=pi/2,lean=0}) tube.CFrame=noob.ra.CFrame*A(-pi/2,0,0)*C(0,.4*S,.6*S)
 local hit=1.25 if T<hit then local d=line(T,0,1.2,8.5,5.2) runs(rival,d,-13.4,pi/2,d) else broken(rival,rival.R or C(),T-hit,-5) end
 if T>=.62 and T<hit then rocket.CFrame=O*C(line(T,.62,hit,-3,5)*S,4.0*S,-13.2*S)*A(0,-pi/2,0) flame.Enabled=true end
 if T>=hit and not boomed then boomed=true local x=Instance.new("Explosion") x.BlastPressure=0 x.BlastRadius=9 x.DestroyJointRadiusPercent=0 x.TimeScale=ts*1.5 x.Position=(O*C(5*S,3*S,-13.2*S)).Position x.Parent=workspace end end
back[6]=function(T) -- a small obby: two good jumps, the third is short, and he comes back with the shield. Low and far: it stays under the forum card
 local X={-9.6,-5.7,-1.8,2.1} local Z,H=-28,.65 for i=1,4 do bricks[i].CFrame=O*C(X[i]*S,(H*i*.55)*S,Z*S) end
 local J={.5,1.4,2.45} local x,y=X[1],H*.55+.6 for i=1,3 do local u=math.clamp((T-J[i])/.55,0,1) if T>=J[i] then local short=i==3 and .55 or 1 x=X[i]+3.9*u*short y=(i+(i<3 and u or 0))*H*.55+.6+4*1.3*u*(1-u) end end
 local fall=T-3.0 if fall>0 then y=math.max(0,3*H*.55+.6-24*fall*fall) end local dead=3.0+math.sqrt((3*H*.55+.6)/24)
 local air=hop(T,.5,.55,1)+hop(T,1.4,.55,1)+(T>2.45 and 1 or 0)
 if T<dead then pose(noob,x,Z,-pi/2,{y=y,ra=.2+2.7*math.min(1,air),la=2.9*math.min(1,air),rl=.5*math.min(1,air),ll=-.5*math.min(1,air)}) elseif T<dead+1.15 then broken(noob,O*C(x*S,0,Z*S)*A(0,-pi/2,0),T-dead)
 else pose(noob,.1,Z+3,pi+k(T,{dead+1.4,0,dead+1.8,.75}),{turn=k(T,{dead+1.3,0,dead+1.6,-.4,dead+2.3,.5})}) shield.Parent=noob.M end end
back[9]=function(T) -- the rival builds a tower; the noob goes through it
 local bx,Z,hit=-5.6,-21,2.35 local born={0,0,0,.35,.95,1.55}
 for i=1,6 do if T>=born[i] then local u=T-hit-.02*i if u<=0 then bricks[i].CFrame=O*C(bx*S,(.6+1.2*(i-1)+k(T,{born[i],.8,born[i]+.12,0}))*S,Z*S)*A(0,.12*math.sin(i*2),0)
   else local y0=.6+1.2*(i-1) local vy=5+i local y=y0+vy*u-24*u*u local b=u if y<.6 then y=.6 b=(vy+math.sqrt(vy*vy+96*(y0-.6)))/48 end bricks[i].CFrame=O*C((bx+(5+1.3*i)*b)*S,y*S,(Z+3*math.sin(i*2.4)*b)*S)*A(b*4*math.sin(i),b*3,-b*5) end end end
 local put_=0 for _,b in {.35,.95,1.55} do put_=math.max(put_,k(T,{b-.25,0,b,1,b+.25,0})) end
 if T<hit+.9 then pose(rival,-2.4,Z+.3,pi/2+k(T,{2.45,0,2.75,.0}),{ra=2.3*put_+k(T,{2.45,0,2.6,2.8}),la=2.1*put_+k(T,{2.45,0,2.6,2.8}),y=hop(T,2.7,.4,1.1)}) else local d=line(T,hit+.9,hit+2.1,-2.4,14) runs(rival,d,Z+.3,-pi/2,d,{ra=1.5,la=1.5}) end
 local n=line(T,1.6,3.6,-17,15) runs(noob,n,Z-1.6*k(n,{-6,0,-3.4,1.4}),-pi/2,n) end
back[10]=function(T,t) -- John Doe looks from behind the tree; when the host faints he is in the open, closer
 local function put_(x,z,yaw,roll) doe:PivotTo(O*C(x*S,0,z*S)*A(0,yaw,roll or 0)*doeBase) end
 if t<2.0 then local u=k(T,{.5,0,1.5,1}) put_(-5.9+1.7*u,-46.5,pi+.12,-.12*u) else put_(.2,-30,pi+.02) end end
back[8]=function(T) -- now the noob has the sword
 local d=line(T,.05,1.4,9,-12) runs(rival,d,-15,pi/2,-d,{ra=2.7,la=2.9,y=hop(T,.8,.45,1.4)}) local e=line(T,.45,1.8,9,-12) runs(noob,e,-15.6,pi/2,-e,{ra=pi/2+k(T,{.9,0,1.05,.9,1.2,-.2})}) hold(noob,sword) end
back[13]=function(T,t) -- friends: they come to see the hats
 local a=line(T,.5,2.3,-11.4,-5.1) local z=line(T,.5,2.3,-34,-14) local yaw=math.atan2(-6.3,-20) local go=T<2.3
 local up=k(t,{HT[2],0,HT[2]+.18,1,HT[2]+.6,1,HT[2]+.8,0}) if go then runs(noob,a,z,yaw,z) else pose(noob,a,z,k(T,{2.3,yaw+2*pi,2.6,pi-.15}),{turn=k(T,{2.5,0,2.8,-.35}),ra=2.8*up,la=2.8*up,y=hop(t,HT[2]+.05,.4,1.1)}) end
 local b=line(T,1.2,3.1,5.5,4.6) local zb=line(T,1.2,3.1,-31,-15) local yb=math.atan2(.9,-16) local cl=k(t,{HT[4],0,HT[4]+.2,1,6.4,1,6.7,0})
 if T<3.1 then runs(rival,b,zb,yb,zb) else pose(rival,b,zb,k(T,{3.1,yb+2*pi>pi*1.5 and yb or yb+2*pi,3.4,pi+.2}),{turn=k(T,{3.3,0,3.6,.3}),ra=2.7*cl}) end end
local function backstage(sc,T,t) off_(noob) off_(rival) sword.CFrame=away tube.CFrame=away rocket.CFrame=away cone.CFrame=away for _,b in bricks do b.CFrame=away end shield.Parent=nil flame.Enabled=false doe:PivotTo(away)
 if T<=0 then boomed=false end if back[sc] then back[sc](T,t) end
 if rival.head.Position.Y>0 then cone.CFrame=rival.head.CFrame*C(0,.6*S,0)*cone.HatAttachment.CFrame:Inverse() end end

local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,8 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[8].BackgroundColor3=Color3.new(1,0,0)
local mattHead={matt.Head} for _,v in matt.Head:GetDescendants() do if v:IsA("Decal") then table.insert(mattHead,v) end end
local n,last=0,nil
Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local sc=RS:GetAttribute("scene") or 1 local still=RS:GetAttribute("still") local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/K),(VOZ and VOZ[sc].n or math.floor(LEN[sc]*24+.5))) n+=1 elseif not still then n=0 end
 if last~=sc then last=sc spot(sc) gone(matt) for _,c in crowd do c.fire.Enabled=false c.h.CFrame=away gone(c.b) end box.CFrame=away tag.CFrame=away hat.Size=hs0 hat.CFrame=away stars.Enabled=false fire.Enabled=false smoke.Enabled=false blow(pj,false) blow(pm,false) ember2.Brightness=0 end
 for b=0,7 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 local t=i/24 if VOZ then t=warp(sc,i) end O=(sc==4 or sc==11 or sc==2 and t>=1.65) and game_ or (sc==5 or sc==12) and yard or office bare=false covered=false if sc~=13 then for _,h in hats do h.CFrame=away end end clearFace() scene[sc](t) backstage(sc,i/24,t) if VOZ and ON>0 then local more=face.JawDrop-M face.JawDrop=M+.2*math.max(0,more) face.Funneler=math.max(face.Funneler,O_*.8) face.Pucker=math.max(face.Pucker,O_*.35) end setFace() core.CFrame=hat.CFrame*C(0,-.35*S,0)
 local wearing=O~=office or covered m.Head.Transparency=wearing and 1 or 0
 for _,c in crowd do c.b.Head.Transparency=1 end
 for _,v in mattHead do v.Transparency=1 end -- like the others: the head under the pumpkin came out through the eyes
 hair.CFrame=(wearing or bare) and away or m.Head.CFrame*m.Head.HairAttachment.CFrame*hair.HairAttachment.CFrame:Inverse()
 RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)
