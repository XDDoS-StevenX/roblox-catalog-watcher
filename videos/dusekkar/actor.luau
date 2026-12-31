local set=workspace:WaitForChild("Take") local m=set:WaitForChild("B") local hat=set:WaitForChild("Duse")
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local O=C(0,1050,0) local S=3 local K=8 local N=150
local function P(x,y,z) return O*V(x*S,y*S,z*S) end
local function k(t,q) if t<=q[1] then return q[2] end for i=3,#q,2 do if t<q[i] then local u=(t-q[i-2])/(q[i]-q[i-2]) u=u*u*(3-2*u) return q[i-1]+(q[i+1]-q[i-1])*u end end return q[#q] end
local cam=workspace.CurrentCamera
local f=m.Head:WaitForChild("FaceControls")
local hair=m:WaitForChild("Pal Hair"):WaitForChild("Handle")
local fire,smoke=hat:FindFirstChildWhichIsA("Fire",true),hat:FindFirstChildWhichIsA("Smoke",true)
fire.Enabled=false smoke.Enabled=false
local ts=60/K/24
local function puff(parent,size,rise,op) local s=smoke:Clone() s.Size=size s.RiseVelocity=rise s.Opacity=op s.TimeScale=ts s.Enabled=false s.Parent=parent return s end
local jet=Instance.new("Part") jet.Transparency=1 jet.Anchored=true jet.CanCollide=false jet.CastShadow=false jet.Size=V(.6,.6,.6) jet.Parent=set
local mouth=jet:Clone() mouth.Size=V(.3,.3,.3) mouth.Parent=set
local pj=puff(jet,1.6,14,.75) local pm=puff(mouth,.25,5,.5)
local ember=Instance.new("PointLight",jet) ember.Color=Color3.fromRGB(255,154,51) ember.Range=9 ember.Brightness=0 ember.Shadows=false
local function joint(a,b,n,r) local at=n.."RigAttachment" m[b].CFrame=m[a].CFrame*m[a][at].CFrame*r*m[b][at].CFrame:Inverse() end
local function swing(a,b) a=a.Unit b=b.Unit local c=a:Cross(b) if c.Magnitude<1e-5 then return C() end return CFrame.fromAxisAngle(c.Unit,math.atan2(c.Magnitude,a:Dot(b))) end
local function arm(p,s,pos,dir,palm)
 local u,l,g=m[p.."UpperArm"],m[p.."LowerArm"],m[p.."Hand"]
 joint("UpperTorso",p.."UpperArm",p.."Shoulder",C()) joint(p.."UpperArm",p.."LowerArm",p.."Elbow",C())
 dir=dir.Unit palm=(palm-dir*palm:Dot(dir)).Unit
 local up=-dir local right=palm*-s -- right hand palm is -X, left hand palm is +X
 local hc=CFrame.fromMatrix(pos,right,up)
 local a=u[p.."ShoulderRigAttachment"].WorldPosition local b=u[p.."ElbowRigAttachment"].WorldPosition local c=l[p.."WristRigAttachment"].WorldPosition
 local goal=(hc*g[p.."WristRigAttachment"].CFrame).Position
 local r,q=(b-a).Magnitude,(c-b).Magnitude
 local axis=(goal-a).Unit local d=math.clamp((goal-a).Magnitude,math.abs(r-q)+.01,r+q-.01)
 local x=(r*r-q*q+d*d)/(2*d)
 local pole=m.UpperTorso.CFrame:VectorToWorldSpace(V(s*.8,-1,.35))
 local el=a+axis*x+(pole-axis*axis:Dot(pole)).Unit*math.sqrt(math.max(0,r*r-x*x))
 u.CFrame=C(a)*swing(b-a,el-a)*C(-a)*u.CFrame
 local b2=u[p.."ElbowRigAttachment"].WorldPosition
 l.CFrame=C(b2)*(swing(b-a,el-a))*C(-b)*l.CFrame
 local c2=l[p.."WristRigAttachment"].WorldPosition
 l.CFrame=C(b2)*swing(c2-b2,(a+axis*d)-b2)*C(-b2)*l.CFrame
 g.CFrame=hc+(l[p.."WristRigAttachment"].WorldPosition-goal)
 return (goal-a).Magnitude/(r+q)
end
local LEAN={0,.05,.55,.22,.75,.22,1.1,-.16,1.25,-.16,1.5,.32,1.95,.36,2.15,.02,2.9,-.02,3.1,.0,3.6,.42,3.86,.44,3.99,-.36,4.3,-.26,4.6,-.02,5.5,0,5.58,.10,5.8,.0}
local far
local function pose(t)
 local lean=k(t,LEAN)
 local x=k(t,{0,1.30,.55,1.18,1.1,1.36,1.5,1.12,1.95,1.10,2.2,1.32,3.1,1.3,3.6,1.02,3.86,1.0,3.99,1.52,4.5,1.42,6,1.38})
 local yaw=k(t,{0,2.45,1.95,2.4,2.2,2.55,3.1,2.5,3.6,2.25,3.9,2.25,4.05,2.6,4.8,2.75,6.2,2.75})
 local breathe=.012*math.sin(t*4.4)
 m.HumanoidRootPart.CFrame=C(P(x,3.183+k(t,{1.95,0,2.1,.07,2.22,0,2.32,.05,2.44,0,3.9,0,3.98,.12,4.2,0}),.02))*A(0,yaw,0)
 joint("HumanoidRootPart","LowerTorso","Root",C())
 joint("LowerTorso","UpperTorso","Waist",A(-lean+breathe,k(t,{1.95,0,2.3,.1,3,-.06,3.4,0}),k(t,{0,.03,.55,-.05,1.1,.04,2,0,3.6,.09,3.95,-.06,4.6,0})))
 joint("UpperTorso","Head","Neck",A(
  k(t,{0,-.1,.55,-.02,1.1,.2,1.5,-.06,1.95,-.05,2.2,-.08,2.9,-.1,3.6,.18,3.86,.2,3.98,.42,4.35,.1,4.8,-.05,5.45,-.03,5.58,-.2,5.8,-.04}),
  k(t,{0,-.35,.6,-.5,1.95,-.5,2.3,-.45,2.7,-.45,2.9,.42,3.12,.42,3.45,-.35,3.86,-.35,4.0,.0,4.9,.0,5.15,.34,6.2,.36}),
  k(t,{0,.12,.55,-.1,1.1,.03,1.95,0,2.25,.16,2.7,.05,3.6,-.16,3.95,.1,4.4,-.08,4.9,.03,5.5,0})))
 for _,p in {"Left","Right"} do joint("LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(p.."UpperLeg",p.."LowerLeg",p.."Knee",C()) joint(p.."LowerLeg",p.."Foot",p.."Ankle",C()) end
 local up=k(t,{1.95,0,2.18,1,2.72,1,3.05,0,3.88,0,4.0,1.25,4.3,.9,4.75,0})
 local jig=math.sin(t*26)*.045*k(t,{2.1,0,2.2,1,2.6,1,2.75,0})
 local worst=0
 for _,s in {1,-1} do local p=s==1 and "Right" or "Left"
  local rest=s==1 and P(.62,2.93,1.12) or P(2.12,2.93,.98)
  local ut=m.UpperTorso.CFrame
  local high=ut*V(s*.86*S,(.12+jig*s)*S+k(t,{3.88,0,4,.35*S}),-1.05*S)
  local fwd=V(s*-.18,-.35,1).Unit
  local w=math.clamp(up,0,1)
  worst=math.max(worst,arm(p,s,rest:Lerp(high,w)+V(0,math.sin(w*math.pi)*.3,0),fwd:Lerp(ut.UpVector+ut.LookVector*.25,w),V(0,-1,0):Lerp(ut.LookVector*k(t,{3.8,0,3.9,1})+ut.RightVector*-s*k(t,{3.8,1,3.9,0}),w)))
 end
 far=math.max(far or 0,worst)
 -- face
 local function both(n,v) f["Left"..n]=v f["Right"..n]=v end
 local blink=k(t,{.3,0,.36,1,.4,1,.48,0})+k(t,{2.76,0,2.81,1,2.84,1,2.9,0})+k(t,{3.9,0,3.94,1,4.62,1,4.72,0})+k(t,{4.86,0,4.91,1,4.94,1,5.0,0})+k(t,{5.04,0,5.09,1,5.12,1,5.2,0})+k(t,{5.5,0,5.55,1,5.62,1,5.72,0})
 both("EyeClosed",math.clamp(blink+.32*k(t,{1.2,0,1.4,1,1.85,1,1.95,0})+.36*k(t,{3.3,0,3.5,1,3.84,1,3.88,0})+.3*k(t,{4.95,0,5.2,1}),0,1))
 local smile=k(t,{0,.55,.6,.55,.95,0,1.95,0,2.15,1,2.6,1,2.85,0})
 both("LipCornerPuller",smile)
 both("LipCornerDown",k(t,{2.7,0,2.9,.7,3.2,.5,3.5,.0,4.7,0,5.15,.55,6,.6}))
 f.JawDrop=k(t,{.65,0,1.05,.55,1.2,.2,1.35,.12,1.95,.1,2.15,.45,2.6,.4,2.8,0,3.86,0,3.94,.75,4.25,.3,4.6,0,5.45,0,5.55,.5,5.75,.0})
 f.Pucker=k(t,{1.1,0,1.3,1,1.9,1,2.0,0,5.48,0,5.55,.6,5.7,0}) f.Funneler=k(t,{1.1,0,1.3,.5,1.9,.5,2.0,0})
 both("CheekPuff",k(t,{.95,0,1.15,1,1.85,.5,1.95,0}))
 both("OuterBrowRaiser",k(t,{0,.6,.6,.6,1.1,1,1.3,0,1.95,0,2.15,1,2.6,1,2.85,0,3.88,0,3.95,1,4.4,0}))
 both("BrowLowerer",k(t,{1.2,0,1.4,.7,1.9,.7,2,0,3.2,0,3.5,.6,3.85,.6,3.9,0,4.9,0,5.2,.45}))
 both("EyeUpperLidRaiser",k(t,{2,0,2.15,.8,2.6,.8,2.8,0}))
 local look=k(t,{0,.25,1.95,.25,2.7,.3,2.9,0,3.1,0,3.4,.2,3.9,0})
 f.EyesLookRight=look f.EyesLookLeft=0
 f.EyesLookDown=k(t,{0,.35,1.95,.35,2.2,.25,2.7,.25,2.9,0,3.15,0,3.5,.3,3.88,.1,4.6,0})
 -- things
 hair.CFrame=m.Head.CFrame*A(k(t,{3.88,0,3.98,.12,4.2,-.03,4.4,0}),0,0)*m.Head.HairAttachment.CFrame*hair.HairAttachment.CFrame:Inverse()
 local hop=k(t,{3.8,0,3.86,-.04,3.95,.16,4.08,0,4.15,.04,4.22,0})
 local shake=.03*math.sin(t*95)*k(t,{3.62,0,3.82,1,3.9,1,4.1,0})
 hat.CFrame=C(P(-1.12+shake,2.57+hat.Size.Y/S/2+hop,1.72))*A(0,math.pi-.42,shake)
 local face=(m.Head.CFrame*C(0,-.1*S,-.6*S)).Position
 local from=hat.CFrame*V(0,-.35*S,0)
 jet.CFrame=C(from)*swing(V(0,1,0),face-from)
 mouth.CFrame=m.Head.CFrame*C(0,-.27*S,-.62*S)*A(-math.pi/2+.35,0,0)
 ember.Brightness=k(t,{1.3,0,1.8,3,2.1,2.2,2.3,2.8,2.5,1,2.62,1.6,2.8,0})*(1+.25*math.sin(t*37)*math.sin(t*23))
 pj.Enabled=t>=3.88 and t<4.12 pm.Enabled=t>=5.54 and t<5.72
 smoke.Enabled=t>=3.88 smoke.TimeScale=ts
 -- camera
 local e,g,w
 if t<1.98 then local z=k(t,{0,0,1.98,1}) e,g,w=V(-.5+.35*z,5.1,10),V(.02,4.25,1.0),5.5-.6*z
 elseif t<3.14 then local z=k(t,{1.98,0,3.1,1}) e,g,w=V(-.3,5.0,8),V(.82+.06*z,4.55,.6),3.9-.35*z
 elseif t<4.55 then local z=k(t,{3.14,0,3.84,1,3.9,1,4.05,.3}) e,g,w=V(.4,4.75,9),V(.1,4.35,1.0),4.7-.7*z
 else local z=k(t,{4.55,0,6.2,1}) e,g,w=V(.35,5.0,7),V(1.22,4.72,.4),3.15-.65*z end
 local sh=.05*k(t,{3.86,0,3.9,1,4.3,0}) g+=V(math.sin(t*80)*sh,math.sin(t*67)*sh,0)
 local eye,to=P(e.X,e.Y,e.Z),P(g.X,g.Y,g.Z)
 cam.FieldOfView=2*math.deg(math.atan(w*S/2/(eye-to).Magnitude))
 cam.CFrame=CFrame.lookAt(eye,to)*A(0,0,-math.pi/2) cam.Focus=C(to)
 L.Optic04.FocusDistance=(eye-to).Magnitude L.Optic04.InFocusRadius=3.2*S
end
local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,8 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[8].BackgroundColor3=Color3.new(1,0,0)
local n=0
Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local still=RS:GetAttribute("still")
 local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/K),N) n+=1 elseif not still then n=0 end
 for b=0,7 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 pose(i/24) RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)
