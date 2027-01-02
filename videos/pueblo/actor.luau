local set=workspace:WaitForChild("Take") local function who(n) return set:WaitForChild(n) end
local m,mayor,mail,ana,leo,sol,abu=who("B"),who("Mayor"),who("Mail"),who("Ana"),who("Leo"),who("Sol"),who("Abu")
local SCL={} local function copy(n,k) local q=m:Clone() q.Name=n q.Parent=set q:ScaleTo(q:GetScale()*k) return q end local tiny,older=copy("Tiny",.56),copy("Older",.97) m:ScaleTo(m:GetScale()*.8) SCL[m],SCL[tiny],SCL[older]=.8,.56,.97 -- the boy now, on his first day, and in the photo
local CAST={m,mayor,mail,ana,leo,sol,abu,tiny,older} local LEAD={} local ID={} local HT={} for i,M in CAST do LEAD[M]=true ID[M]=i*41 HT[M]=SCL[M] and 3.183*SCL[M] or 3.192 end
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S,K,FPS=3,5,30 local pi=math.pi
local BASE=C() -- the grass between the bacon's house (-z) and the street (+z)
local O=BASE local FOC=V(0,0,-35)
local LEN={2.6,2.8,3.3,2.9,2.6,3.2,2.6,4.2,2.9,2.4,2.6,5.4,2.6,2.8,3.3,2.8, 2.8,2.2,2.4,2.4,2.8,1.8, 3,2.3,2.6,2.2,2.4,2.5,2.7,2.5,2.0,2.8,1.8,2.7,2.6,2.4,2.4,2.8,2.8,2.6,2.7,2.5,2.7,1.9, 3,2.4,2.6,2.6,2.8,2.2,2.8,2.8,2.4,2.6,2.6,2.2,2.2,2.2,2.4,2.5,3,3,2.8,2.8,2.8}
local function P(x,y,z) return O*V(x*S,y*S,z*S) end
local function D(x,y,z) return O:VectorToWorldSpace(V(x,y,z)) end
local function k(t,q) local n=#q if t<=q[1] then return q[2] end if t>=q[n-1] then return q[n] end
 local i=1 while t>=q[i+2] do i+=2 end local h=q[i+2]-q[i] local d=(q[i+3]-q[i+1])/h
 local function slope(j) if j<=1 or j>=n-1 then return 0 end local h0,h1=q[j]-q[j-2],q[j+2]-q[j] local d0,d1=(q[j+1]-q[j-1])/h0,(q[j+3]-q[j+1])/h1 if d0*d1<=0 then return 0 end local w0,w1=2*h1+h0,h1+2*h0 return (w0+w1)/(w0/d0+w1/d1) end
 local u=(t-q[i])/h local u2,u3=u*u,u*u*u return q[i+1]*(2*u3-3*u2+1)+slope(i)*h*(u3-2*u2+u)+q[i+3]*(3*u2-2*u3)+slope(i+2)*h*(u3-u2) end
local cam=workspace.CurrentCamera local ts=60/K/FPS
for _,M in CAST do for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso","LeftLowerArm","RightLowerArm"} do M[n].Size*=V(.982,1,.982) end end -- no two surfaces in the same place: they would flicker
L.EnvironmentDiffuseScale=0 L.EnvironmentSpecularScale=0 L.ShadowSoftness=.05 L.Brightness=2.2 L.ExposureCompensation=0
for _,v in L:GetChildren() do if v:IsA("PostEffect") then v.Enabled=false end end
local away=C(0,-900,0)
local sun={} for _,n in {"BloomEffect","ColorCorrectionEffect","SunRaysEffect","DepthOfFieldEffect"} do local e=Instance.new(n) e.Enabled=false e.Parent=L sun[n]=e end local air=Instance.new("Atmosphere") local lamps={}
for i,q in {{V(-5,9,-7),"dbe9ff"},{V(6,9,9),"ffe2b8"}} do local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CastShadow=false p.Transparency=1 p.Size=V(1,1,1) p.Parent=workspace local l=Instance.new("SpotLight",p) l.Face=Enum.NormalId.Front l.Angle=70 l.Range=60 l.Color=Color3.fromHex(q[2]) lamps[i]={p=p,l=l,at=q[1]} end
local function look(O_,warm) local n=RS:GetAttribute("look") or 3 local two=n==2 local rgb=Color3.fromRGB for _,e in sun do e.Enabled=n>1 end
 L.ShadowSoftness=n==1 and .05 or two and .3 or .4 L.EnvironmentDiffuseScale=n==1 and 0 or two and .25 or .45 L.EnvironmentSpecularScale=n==1 and 0 or two and .25 or .6 L.Brightness=n==1 and 2.2 or two and 2 or 2.5 L.ExposureCompensation=n==1 and 0 or two and -.12 or -.1
 if n>1 then L.Ambient=warm and (two and rgb(196,178,156) or rgb(158,136,116)) or two and rgb(118,118,126) or rgb(88,94,114) L.OutdoorAmbient=warm and L.Ambient or two and rgb(126,130,142) or rgb(94,102,126) end
 L.ClockTime=RS:GetAttribute("clock") or 14.6 L.ColorShift_Top=n==1 and Color3.new() or two and rgb(20,14,4) or rgb(46,24,4)
 local b,c,r_,d=sun.BloomEffect,sun.ColorCorrectionEffect,sun.SunRaysEffect,sun.DepthOfFieldEffect b.Intensity=two and .2 or .3 b.Size=two and 18 or 30 b.Threshold=two and 2.2 or 1.9 c.Contrast=two and .06 or .1 c.Saturation=two and .1 or .16 c.TintColor=Color3.fromHex(two and "fffaf2" or "fff6e9") r_.Intensity=two and .02 or .05 r_.Spread=.6
 d.FocusDistance=(cam.CFrame.Position-O_*V(0,4*S,0)).Magnitude d.InFocusRadius=40 d.FarIntensity=two and .1 or .14 d.NearIntensity=0
 air.Parent=(n==3 and not warm) and L or nil air.Density=.2 air.Haze=1 air.Color=Color3.fromHex("d9e6f5") air.Decay=Color3.fromHex("f0c9a0") air.Glare=.4
 for i,q in lamps do q.p.CFrame=CFrame.lookAt(O_*(q.at*S),O_*V(0,4.2*S,0)) q.l.Enabled=n>1 q.l.Brightness=i==1 and (two and 1.2 or 1.8) or (two and .12 or .3) q.l.Shadows=n==3 end end
local function joint(M,a,b,n,r) local at=n.."RigAttachment" M[b].CFrame=M[a].CFrame*M[a][at].CFrame*r*M[b][at].CFrame:Inverse() end
local function swing(a,b) a=a.Unit b=b.Unit local c=a:Cross(b) if c.Magnitude<1e-5 then return C() end return CFrame.fromAxisAngle(c.Unit,math.atan2(c.Magnitude,a:Dot(b))) end
local far=0
local function arm(M,s,pos,dir,palm,lim)
 local p=s==1 and "Right" or "Left" lim=lim or .5
 local u,l,g=M[p.."UpperArm"],M[p.."LowerArm"],M[p.."Hand"]
 joint(M,"UpperTorso",p.."UpperArm",p.."Shoulder",C()) joint(M,p.."UpperArm",p.."LowerArm",p.."Elbow",C())
 dir=dir.Unit local want=dir
 local a=u[p.."ShoulderRigAttachment"].WorldPosition local b=u[p.."ElbowRigAttachment"].WorldPosition local c=l[p.."WristRigAttachment"].WorldPosition
 local r,q=(b-a).Magnitude,(c-b).Magnitude local pole=M.UpperTorso.CFrame:VectorToWorldSpace(lim>=.9 and V(s*1.5,-.7,-.45) or V(s*1.3,-1,.3)) local hc,goal,el,wr
 for _=1,4 do
  palm=(palm-dir*palm:Dot(dir)).Unit hc=CFrame.fromMatrix(pos,palm*-s,-dir) -- the right palm is -X, the left one +X
  goal=(hc*g[p.."WristRigAttachment"].CFrame).Position
  local axis=(goal-a).Unit local d=math.clamp((goal-a).Magnitude,math.abs(r-q)+.01,r+q-.01) local x=(r*r-q*q+d*d)/(2*d)
  el=a+axis*x+(pole-axis*axis:Dot(pole)).Unit*math.sqrt(math.max(0,r*r-x*x)) wr=a+axis*d
  local f=(wr-el).Unit local ang=math.acos(math.clamp(f:Dot(want),-1,1))
  dir=ang>lim and CFrame.fromAxisAngle(f:Cross(want).Unit,lim):VectorToWorldSpace(f) or want
 end
 palm=(palm-dir*palm:Dot(dir)).Unit hc=CFrame.fromMatrix(pos,palm*-s,-dir) goal=(hc*g[p.."WristRigAttachment"].CFrame).Position
 u.CFrame=C(a)*swing(b-a,el-a)*C(-a)*u.CFrame
 local f=(wr-el).Unit local px=palm*-s px=(px-f*px:Dot(f)).Unit local R=CFrame.fromMatrix(V(),px,-f)
 l.CFrame=C(el)*R*l[p.."ElbowRigAttachment"].CFrame.Rotation:Inverse()*C(-l[p.."ElbowRigAttachment"].Position)
 l.CFrame=C(el)*swing(l[p.."WristRigAttachment"].WorldPosition-el,wr-el)*C(-el)*l.CFrame
 g.CFrame=hc+(l[p.."WristRigAttachment"].WorldPosition-goal)
 if M==m then far=math.max(far,(goal-a).Magnitude/(r+q)) end
end
local STEP={} local SC,TT,LIFE=1,0,0 local REST={}
local function planted(M,s,q) if q.feet then local F=q.feet[s] return C(V(F.x,HT[M]+F.y,F.z or q.z)*S)*A(0,F.yaw,0),0 end local g=STEP[M.Name] and STEP[M.Name][SC] if not g then return C(V(q.x or 0,HT[M],q.z or 0)*S)*A(0,q.yaw or pi,0),0 end
 g=g[s] local x,z,w,up,toe=g[1][2],g[1][3],g[1][4],0,0 for i=2,#g do local u=math.clamp((TT-g[i][1])/.34,0,1) local e=u*u*(3-2*u) x+=(g[i][2]-x)*e z+=(g[i][3]-z)*e w+=(g[i][4]-w)*e if u>0 and u<1 then up=math.sin(u*pi) toe=u<.55 and -.5*math.sin(u/.55*pi) or .22*math.sin((u-.55)/.45*pi) end end
 local ft=REST[M][s==1 and "Right" or "Left"].foot.Position return C(V(x,HT[M]+.24*up,z)*S)*A(0,pi+w,0)*C(s*.06*S,0,0)*C(ft)*A(toe,0,0)*C(-ft),up end
local function body(M,q)
 local id=ID[M] local function n(o,f) return math.noise(LIFE*f,id+o+0,.5) end -- nobody is ever completely still
 local lean,twist,roll,pitch,turn,tilt=(q.lean or 0)+(M==m and .018 or .045)*n(1,.8),(q.twist or 0)+(M==m and .02 or .07)*n(2,.6),(q.roll or 0)+.016*n(3,.7),(q.pitch or 0)+(M==m and .035 or .1)*n(4,1),(q.turn or 0)+(M==m and .05 or .2)*n(5,.9),(q.tilt or 0)+.035*n(6,.7)
 local root=O*C(V(q.x or 0,HT[M]+(q.y or 0),q.z or 0)*S)*A(0,q.yaw or pi,0)*A(-(q.tip or 0),0,0) local drop=0
 if not REST[M] then REST[M]={} M.HumanoidRootPart.CFrame=C() joint(M,"HumanoidRootPart","LowerTorso","Root",C()) for _,p in {"Left","Right"} do joint(M,"LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C()) joint(M,p.."LowerLeg",p.."Foot",p.."Ankle",C())
   local u,l,f_=M[p.."UpperLeg"],M[p.."LowerLeg"],M[p.."Foot"] REST[M][p]={foot=f_.CFrame,hip=u[p.."HipRigAttachment"].WorldPosition,ank=l[p.."AnkleRigAttachment"].WorldPosition,a=(u[p.."KneeRigAttachment"].WorldPosition-u[p.."HipRigAttachment"].WorldPosition).Magnitude,b=(l[p.."AnkleRigAttachment"].WorldPosition-l[p.."KneeRigAttachment"].WorldPosition).Magnitude} end end
 local hopy=(q.hop or 0)*S -- the hosts never leave the ground: no little hops (Steven, twice)
 local feet={}
 if LEAD[M] then local _,a=planted(M,1,q) local _,b=planted(M,-1,q) root+=root.RightVector*(.11*(b-a)+.16*n(8,.45))*S end -- the weight goes to the leg that stays
 for s,p in {[1]="Right",[-1]="Left"} do local pl=O*planted(M,s,q)+V(0,hopy,0) local R=REST[M][p] feet[p]=pl local ank,hip=pl*R.ank,root*R.hip local h=V(ank.X-hip.X,0,ank.Z-hip.Z).Magnitude drop=math.max(drop,(hip.Y-ank.Y)-math.sqrt(math.max(1,((R.a+R.b)*.998)^2-h*h))) end
 M.HumanoidRootPart.CFrame=root-V(0,drop,0)
 joint(M,"HumanoidRootPart","LowerTorso","Root",C())
 joint(M,"LowerTorso","UpperTorso","Waist",A(-lean,twist,roll))
 joint(M,"UpperTorso","Head","Neck",A(pitch+.06,turn,tilt))
 for p,pl in feet do local R=REST[M][p] local u,l=M[p.."UpperLeg"],M[p.."LowerLeg"] joint(M,"LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C())
  local a_,b_=u[p.."HipRigAttachment"].WorldPosition,u[p.."KneeRigAttachment"].WorldPosition local c_=pl*R.ank local ax=c_-a_ local d=math.clamp(ax.Magnitude,1,R.a+R.b-.001) ax=ax.Unit
  local fw=(root.LookVector+pl.LookVector).Unit local x=(R.a^2-R.b^2+d*d)/(2*d) local kn=a_+ax*x+(fw-ax*ax:Dot(fw)).Unit*math.sqrt(math.max(0,R.a^2-x*x))
  u.CFrame=C(a_)*swing(b_-a_,kn-a_)*C(-a_)*u.CFrame joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C())
  local k_=l[p.."KneeRigAttachment"].WorldPosition l.CFrame=C(k_)*swing(l[p.."AnkleRigAttachment"].WorldPosition-k_,c_-k_)*C(-k_)*l.CFrame
  M[p.."Foot"].CFrame=pl*R.foot end
end
local function at(M,s,x,y,z,fx,fy,fz,px,py,pz) local c=M.UpperTorso.CFrame local S=S*(SCL[M] or 1) return {c*V(s*x*S,y*S,-z*S),c:VectorToWorldSpace(V(s*fx,fy,-fz)),c:VectorToWorldSpace(V(s*px,py,-pz))} end
local function on(x,y,z,fx,fy,fz,px,py,pz,lim) return {P(x,y,z),D(fx,fy,fz),D(px,py,pz),lim} end
local function mix(a,b,w) if w<=0 then return a end if w>=1 then return b end return {a[1]:Lerp(b[1],w)+V(0,math.sin(w*pi)*.3,0),a[2].Unit:Lerp(b[2].Unit,w),a[3].Unit:Lerp(b[3].Unit,w),(a[4] or .5)+((b[4] or .5)-(a[4] or .5))*w} end
local function put(M,s,h) arm(M,s,h[1],h[2],h[3],h[4]) end
local function lo(M,s) local p=s==1 and "Right" or "Left" local u,l,g=M[p.."UpperArm"],M[p.."LowerArm"],M[p.."Hand"] local len=(u[p.."ShoulderRigAttachment"].Position-u[p.."ElbowRigAttachment"].Position).Magnitude+(l[p.."ElbowRigAttachment"].Position-l[p.."WristRigAttachment"].Position).Magnitude
 local c=M.UpperTorso.CFrame local w=math.noise(LIFE*.7,s*9,.3)*.16 local d=c:VectorToWorldSpace(V(s*.24,-1,(s==1 and -.34 or -.2)+w).Unit) return {c*M.UpperTorso[p.."ShoulderRigAttachment"].Position+d*(len*(s==1 and .9 or .93)+g[p.."WristRigAttachment"].Position.Magnitude),(d+c.LookVector*.4).Unit,c:VectorToWorldSpace(V(-s,0,-.15).Unit),.5} end
local function open(M,s) return at(M,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2) end
local function hip(M,s) local q=at(M,s,1.2,-.66,.42,-.6,-.3,.55,-.75,-.25,-.6) q[4]=1 return q end
local function wide(M,s) return at(M,s,1.42,.2+.06*math.noise(LIFE*1.1,s*5,.7),.72,.65,.3,.6,0,1,-.25) end
local function shrug(M,s) return at(M,s,1.22,-.2,.78,.7,.15,.5,0,1,-.15) end
local pairsOf={"EyeClosed","LipCornerPuller","LipCornerDown","CheekPuff","OuterBrowRaiser","InnerBrowRaiser","BrowLowerer","EyeUpperLidRaiser"}
local f=m.Head:WaitForChild("FaceControls") local face={}
local function clearFace() for _,n in pairsOf do face[n]=0 end for _,n in {"JawDrop","Pucker","Funneler","EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do face[n]=0 end end
local function setFace(M_) local f=M_ and M_.Head:FindFirstChildOfClass("FaceControls") or f if not f then return end for n,v in face do v=math.clamp(v,0,1) if table.find(pairsOf,n) then if n=="InnerBrowRaiser" then else f["Left"..n]=v f["Right"..n]=v end else f[n]=v end end end
local function blinks(t,list) for _,b in list do face.EyeClosed=math.max(face.EyeClosed,k(t,{b-.07,0,b-.01,1,b+.03,1,b+.11,0})) end end
local PASS,AHEAD=2,{} do local set_=setFace setFace=function(M_) if not M_ then for _,n_ in {"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do if PASS==1 then AHEAD[n_]=face[n_] else face[n_]=AHEAD[n_] or face[n_] end end end set_(M_) end end -- the eyes of the host arrive before his head
local VOZ=RS:FindFirstChild("Voz") and require(RS.Voz) local M,O_,ON=0,0,0
local function talk(t,a,b) if VOZ then return M end if t<a or t>b then return 0 end local w=math.min(1,(t-a)/.08,(b-t)/.1) return w*math.clamp(.24+.2*math.sin(t*31)+.16*math.sin(t*19+1)+.1*math.sin(t*47),0,.62) end
local function warp(sc,i) local v=VOZ[sc] local T=math.max(0,i-1)/FPS local n=math.clamp(i,1,v.n) M,O_,ON=v.jaw[n],v.lips[n],v.on[n]
 local w=v.warp local a=w[1] for _,b in w do if b[1]<=T+1e-6 then a=b else return a[2]+(b[2]-a[2])*(T-a[1])/(b[1]-a[1]) end end return a[2] end
local function shot(e,g,w) local eye,to=P(e.X,e.Y,e.Z),P(g.X,g.Y,g.Z) cam.FieldOfView=2*math.deg(math.atan(w*S/2/(eye-to).Magnitude)) cam.CFrame=CFrame.lookAt(eye,to)*A(0,0,-pi/2) cam.Focus=C(to) end
local function gone(q) for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end
local ANIM={} for _,q in set:WaitForChild("Anims"):GetChildren() do local tr,len={},0 -- each part: {time, movement} in order
 local fs=q:GetKeyframes() table.sort(fs,function(a,b) return a.Time<b.Time end)
 for _,f in fs do len=math.max(len,f.Time) for _,p in f:GetDescendants() do if p:IsA("Pose") and p.Weight>0 then tr[p.Name]=tr[p.Name] or {} table.insert(tr[p.Name],{f.Time,p.CFrame}) end end end ANIM[q.Name]={tr=tr,len=len} end
local function moved(name,part,t,loop) local an=ANIM[name] local tr=an.tr[part] if not tr then return nil end if loop then t%=an.len end
 if t<=tr[1][1] then return tr[1][2] end for i=2,#tr do if t<tr[i][1] then return tr[i-1][2]:Lerp(tr[i][2],(t-tr[i-1][1])/(tr[i][1]-tr[i-1][1])) end end return tr[#tr][2] end
local RIG={{"HumanoidRootPart","LowerTorso","Root"},{"LowerTorso","UpperTorso","Waist"},{"UpperTorso","Head","Neck"}} for _,p in {"Left","Right"} do for _,q in {{"UpperTorso",p.."UpperArm",p.."Shoulder"},{p.."UpperArm",p.."LowerArm",p.."Elbow"},{p.."LowerArm",p.."Hand",p.."Wrist"},{"LowerTorso",p.."UpperLeg",p.."Hip"},{p.."UpperLeg",p.."LowerLeg",p.."Knee"},{p.."LowerLeg",p.."Foot",p.."Ankle"}} do table.insert(RIG,q) end end
local function gait(M_,x,z,yaw,name,t) M_.HumanoidRootPart.CFrame=O*C(V(x,3.183*(SCL[M_] or 1),z)*S)*A(0,yaw,0) for _,q in RIG do local v=moved(name,q[2],t,true) or C() joint(M_,q[1],q[2],q[3],v.Rotation+v.Position*S*(SCL[M_] or 1)) end end
local function pose15(M_) local o={} for _,q in RIG do local n_=q[3].."RigAttachment" o[q[2]]=(M_[q[1]].CFrame*M_[q[1]][n_].CFrame):ToObjectSpace(M_[q[2]].CFrame*M_[q[2]][n_].CFrame) end return {M_.HumanoidRootPart.CFrame,o} end
local function between(M_,a,b,w) M_.HumanoidRootPart.CFrame=a[1]:Lerp(b[1],w) for _,q in RIG do joint(M_,q[1],q[2],q[3],a[2][q[2]]:Lerp(b[2][q[2]],w)) end end
local function smooth(u) u=math.clamp(u,0,1) return u*u*(3-2*u) end
local function chin(M_,s) return at(M_,s,.16,.62,.86,-.35,1,.1,-.1,.2,-1) end
local function feel(M_,q) clearFace() for n,v in q do face[n]=v end setFace(M_) end
local TREE8 local town={} local rng_=Random.new(7) local DOORS={}
local function low(c,base,ang) return C(base*S)*A(ang,0,0)*C(-base*S)*c end -- falls forward round the foot of the wall
local CX0,CZ0=.75,-35 local function WILD(p) return V(p.Position.X/S-CX0,0,p.Position.Z/S-CZ0).Magnitude<9 and 0 or 1 end
local WALL=V(0,.4,-39.8) -- foot of the front wall with the door hole
local function wallPart(p) local q=p.Position/S return math.abs(q.Z+40.3)<.62 and math.abs(q.X)<8.2 end
do
 for _,p in workspace:WaitForChild("HC"):GetDescendants() do if p:IsA("BasePart") then table.insert(town,{p=p,g="HC",home=p.CFrame,wall=wallPart(p),d=rng_:NextNumber(0,.35)}) end end
 for _,p in workspace:WaitForChild("HF"):GetDescendants() do if p:IsA("BasePart") then local w=wallPart(p) local isdoor=w and (p.BrickColor.Name=="Institutional white" or p.BrickColor.Name=="New Yeller") or p.BrickColor.Name=="New Yeller" or (p.BrickColor.Name=="Institutional white" and math.abs(p.Position.X/S)<.5 and math.abs(p.Position.Z/S+40.5)<1.2)
   local far=V(rng_:NextNumber(-16,16),0,rng_:NextNumber(-4,16))*S table.insert(town,{p=p,g="HF",home=p.CFrame,wall=w and not isdoor,door=isdoor,near=V(p.Position.X/S-CX0,0,p.Position.Z/S-CZ0).Magnitude<9,bad=C(V(p.Position.X/S-CX0,0,p.Position.Z/S-CZ0).Magnitude<9 and p.Position+V(0,(p.Position.Y/S<.6 and -4 or 30)*S,0) or V(p.Position.X,-9*S,p.Position.Z)+far)*A(rng_:NextNumber(-2,2)*WILD(p),rng_:NextNumber(-2,2)*WILD(p),rng_:NextNumber(-2,2)*WILD(p)),d=rng_:NextNumber(.15,.75)+(p.Position.Y/S>11 and .55 or 0)}) end end
 local function roofOff(n,c,T) for _,p in workspace:WaitForChild(n):GetDescendants() do if p:IsA("BasePart") then local y=p.Position.Y/S local b=p.CFrame if y>(n=="H2" and 11.9 or 23.4) then b=T*C(-c*S)*p.CFrame end table.insert(town,{p=p,g=n,home=p.CFrame,bad=b,d=rng_:NextNumber(0,.7)}) end end end
 roofOff("H2",V(-100,12,-53),C(V(-88,.2,-20)*S)*A(.1,.5,.13)) roofOff("H3",V(-185,23.5,-53),C(V(-160,1,-8)*S)*A(-.1,-.4,-.2))
 local n=0 for _,t in workspace:WaitForChild("Trees"):GetChildren() do local tr for _,p in t:GetChildren() do if p.Material==Enum.Material.Wood then tr=p end end if tr then local b=V(tr.Position.X,0,tr.Position.Z) n+=1 local q=b/S local down=math.abs(q.Z-35)>24 and math.abs(q.X+70)<110 and n%3==0 and (q-V(0,0,-30)).Magnitude>22 local a=rng_:NextNumber(0,6.28) local d=rng_:NextNumber(0,.6)
   for _,p in t:GetChildren() do table.insert(town,{p=p,g="T",home=p.CFrame,bad=down and C(b)*A(0,a,0)*A(1.42,0,0)*A(0,-a,0)*C(-b)*p.CFrame+V(0,1.2*S,0) or p.CFrame,d=d}) end
   if not down and (q-V(11,0,-8.5)).Magnitude>4 and (not TREE8 or (q-V(-36,0,-8)).Magnitude<(V(TREE8.X,0,TREE8.Z)-V(-36,0,-8)).Magnitude) then for _,p in t:GetChildren() do if p~=tr then TREE8=p.Position/S end end end
   if (q-V(11,0,-8.5)).Magnitude<4 then for _,p in t:GetChildren() do p.Transparency=1 end end end end -- this one stood between the camera and the porch
end
local away=C(0,-900,0)
local function ease(u) u=math.clamp(u,0,1) return u*u*(3-2*u) end
local LOW,WHOLE=false,false local TS,TF,TG,TL,TW local function build(u,fall,gate) u=math.min(u,9) if TS==u and TF==fall and TG==gate and TL==LOW and TW==WHOLE then return end local all=TS~=u or TW~=WHOLE TS,TF,TG,TL,TW=u,fall,gate,LOW,WHOLE
 for _,q in town do if all or q.wall or q.door then local c
  if q.g=="HC" then local w=ease((u-q.d)/.5) c=q.wall and low(q.home,WALL,fall*pi/2) or q.home if u>0 then c=w>=1 and away or C(0,-26*w*S,0)*c*A(w*2,0,w) end
  elseif q.g=="HF" then local w=ease((u-.35-q.d)/.95) if w<=0 then c=away elseif w<1 then c=q.bad:Lerp(q.home,w)+V(0,q.near and 0 or math.sin(w*pi)*7*S,0) else c=q.home end if w>=1 and q.wall then c=low(q.home,WALL,fall*pi/2) end if q.door and not gate then c=away end
  else local w=WHOLE and 1 or ease((u-.25-q.d)/1.0) c=w<=0 and q.bad or w>=1 and q.home or q.bad:Lerp(q.home,w)+V(0,math.sin(w*pi)*6*S,0) end
  if LOW and q.wall and (LOW==2 or c.Position.Z/S>-32.9) then c=away end -- the far end of the fallen wall would stand before a camera on the floor
  q.p.CFrame=c end end end
local function pr(n) return set:WaitForChild(n) end local chair,tab,regen,cereal,spoon,letter,door,jeep,post,board=pr("Chair"),pr("Table"),pr("Regen"),pr("Cereal"),pr("Spoon"),pr("Letter"),pr("Door"),pr("Jeep"),pr("Post"),pr("Board")
for _,p in door:GetDescendants() do if p:IsA("BasePart") then p.Transparency=0 end end
local LAMP,BULB=Instance.new("Part") LAMP.Anchored=true LAMP.CanCollide=false LAMP.Transparency=1 LAMP.Size=V(1,1,1) LAMP.CFrame=C(V(1,8.5,-50)*S) LAMP.Parent=workspace do local l=Instance.new("PointLight") BULB=l l.Range=50 l.Brightness=.9 l.Color=Color3.fromHex("ffe7c4") l.Parent=LAMP end
local G_=.4 local CX,CZ=.75,-35 local TX,TZ=-1.72,-34.1 local TTOP=G_+2.21
local function pv(q,x,y,z,a,b,c) q:PivotTo(O*C(V(x,y,z)*S)*A(0,a or 0,0)*A(b or 0,0,c or 0)) end
local WH,STEER={}, {} do local num,nn={},0 for _,p in jeep:GetDescendants() do if p:IsA("BasePart") then local o=jeep:GetPivot():ToObjectSpace(p.CFrame) if p.Name:find("^Wheel_") then if not num[p.Name] then nn+=1 num[p.Name]=nn end table.insert(WH,{p=p,o=o,i=num[p.Name],out=p.Name:find("Left") and -1 or 1}) elseif p.Name=="Steer" then table.insert(STEER,{p=p,o=o}) end end end end
local seat=jeep:FindFirstChild("VehicleSeat",true) local SEAT=jeep:GetPivot():ToObjectSpace(seat.CFrame).Position/S
local G=Instance.new("SurfaceGui") G.Face=Enum.NormalId.Front G.CanvasSize=Vector2.new(640,460) G.LightInfluence=1 G.Parent=board
do local t=Instance.new("TextLabel",G) t.BackgroundTransparency=1 t.Font=Enum.Font.SourceSansBold t.Text="REGEN" t.TextScaled=true t.TextColor3=Color3.fromHex("fff3d6") t.Size=UDim2.fromOffset(560,210) t.Position=UDim2.fromOffset(40,20) local b=Instance.new("Frame",G) b.BorderSizePixel=0 b.BackgroundColor3=regen:FindFirstChildWhichIsA("BasePart",true).Color b.Size=UDim2.fromOffset(300,170) b.Position=UDim2.fromOffset(170,245) b.BackgroundTransparency=1 local e=Instance.new("UIStroke",b) e.Thickness=9 e.Color=Color3.fromHex("fff3d6") local q=t:Clone() q.Parent=b q.Text="?" q.Size=UDim2.fromScale(1,1.05) q.Position=UDim2.fromScale(0,-.03) end
local DUST={} for i=1,5 do local h=Instance.new("Part") h.Anchored=true h.CanCollide=false h.Transparency=1 h.Size=V(1,1,1) h.CFrame=away h.Parent=workspace local e=Instance.new("Smoke") e.Size=5 e.RiseVelocity=2 e.Opacity=.28 e.Color=Color3.fromHex("e6dccb") e.TimeScale=ts e.Enabled=false e.Parent=h DUST[i]={h=h,e=e} end
local function dust(on_) for i,d in DUST do d.h.CFrame=C(V(-9+3*i,.6,-29.5+((i==1 or i==5) and -4 or 0))*S) d.e.Enabled=on_ end end
local DUSTY=false
local MOOD,mood local OFF=function() end
local function OUT() O=BASE BULB.Enabled=(TS or 0)>3 for _,M_ in CAST do for _,p in M_:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end for _,q in {letter,door,jeep} do q:PivotTo(away) end post.CFrame=away board.CFrame=away spoon.CFrame=away DUSTY=false LOW=false WHOLE=false MOOD=nil OFF()
 pv(chair,CX,G_,CZ,pi) pv(tab,TX,G_,TZ) pv(regen,CX,G_-.06,CZ+.4,pi) pv(cereal,TX+.1,TTOP,TZ+.15,.4) end
local body0=body local function body(M_,q) local i=ID[M_] q.lean=(q.lean or 0)+.035*math.noise(LIFE*.9,i,.3) q.turn=(q.turn or 0)+.12*math.noise(LIFE*.7,i,7.3) q.tilt=(q.tilt or 0)+.06*math.noise(LIFE*.8,i,3.1) q.pitch=(q.pitch or 0)+.05*math.noise(LIFE*1.1,i,5.7) return body0(M_,q) end
local EARTH=RaycastParams.new() EARTH.FilterType=Enum.RaycastFilterType.Include EARTH.FilterDescendantsInstances={workspace:WaitForChild("Town")} local function gy(x,z) local h=workspace:Raycast(V(x,1.1,z)*S,V(0,-3,0)*S,EARTH) return h and h.Position.Y/S or 0 end
local function yawTo(x,z,tx,tz) return math.atan2(-(tx-x),-(tz-z)) end
local function st(M_,q) local y=q.yaw or pi q.g=q.g or gy(q.x,q.z) q.y=(q.g or 0)+(q.y or 0) q.feet={[1]={x=q.x+math.cos(y)*.06,y=q.g or 0,z=q.z-math.sin(y)*.06,yaw=y-.22-(q.w or 0)},[-1]={x=q.x-math.cos(y)*.1+math.sin(y)*.16,y=q.g or 0,z=q.z+math.sin(y)*.1+math.cos(y)*.16,yaw=y+.3+(q.w or 0)}} body(M_,q) end
local function sit(M_,x,z,g,yaw,h,q) q.x,q.z,q.yaw=x,z,yaw q.y=g+h-1.46*(SCL[M_] or 1) local f=V(-math.sin(yaw),0,-math.cos(yaw)) local r=V(math.cos(yaw),0,-math.sin(yaw)) local a,b=f*(q.f1 or 1.15)+r*.14,f*(q.f2 or .95)-r*.1 q.feet=q.feet or {[1]={x=x+a.X,y=g,z=z+a.Z,yaw=yaw-.2},[-1]={x=x+b.X,y=g,z=z+b.Z,yaw=yaw+.24}} body(M_,q) end
local function both(M_,a,b) put(M_,1,a) put(M_,-1,b or a) end
local function spoonIn(M_,tip,e) local h=M_.RightHand.CFrame local c=h*C(V(-.18,-.3,-.35)*S)*A(0,pi/2,0)*A(0,0,pi+(tip or .15)) if e and e>.45 then local H=M_.Head.CFrame local mo=H*V(.05*S,-.24*S,-.64*S) local gr=h*V(-.1*S,-.34*S,-.2*S) local x=(gr-mo).Unit local z=x:Cross(V(0,1,0)).Unit c=c:Lerp(CFrame.fromMatrix(mo+x*.36*S,x,z:Cross(x),z),ease((e-.45)/.5)) end spoon.CFrame=c end
local function mouth(M_) return M_.Head.CFrame*V(0,-.2*S,-.66*S) end
local function breakfast(q,e,left) sit(m,CX,CZ+.1,G_,pi,.98,q) local a=on(TX+.25,TTOP+.82,TZ-.15,.55,-.55,.2,.2,-.6,-.7,1) local b=at(m,1,.62,.62,1.05,-.75,.15,-.35,0,-.5,-.9) b[4]=1.1 put(m,1,mix(a,b,e)) put(m,-1,left and left() or at(m,-1,.72,-.62,.95,-.25,-.35,.8,-.2,-.9,-.1)) spoonIn(m,.15,e) end
local function walk(M_,x0,z0,x1,z1,u,t,g,name) local y=yawTo(x0,z0,x1,z1) local o=O O=O*C(0,(g or gy(x0+(x1-x0)*u,z0+(z1-z0)*u))*S,0) gait(M_,x0+(x1-x0)*u,z0+(z1-z0)*u,y,name or "walk15",t) O=o end
local CARY,WHEELY=.05,.63 local function carAt(x,z,yaw,wheels,tip) local c=O*C(V(x,wheels and CARY+WHEELY or CARY,z)*S)*A(0,yaw,0)*A(tip or 0,0,0) jeep:PivotTo(c) if not wheels then for _,w in WH do w.p.CFrame=away end end return c end
local function wheelsIn(c,u) for _,w in WH do local e=ease((u-.09*w.i)/.55) w.p.CFrame=c*C(w.out*9*S*(1-e),(1-e)*5*S*math.sin(e*pi),0)*C(w.o.Position)*A((1-e)*6,0,0)*w.o.Rotation end end
local function drive(c,q) local o=O O=c q.f1,q.f2=1.7,1.45 sit(mayor,SEAT.X,SEAT.Z+.1,1.0,0,.52,q) local w=q.wheel or 0 for _,p in STEER do p.p.CFrame=c*p.o*A(0,0,w) end local sc=c*STEER[1].o.Position
 for _,s in {1,-1} do local a=s*.35+w put(mayor,s,{sc+c:VectorToWorldSpace(V(s*.5*math.cos(w)-.0,s*.5*math.sin(-w)+.1,.28))*S,c:VectorToWorldSpace(V(-s*.25,.75,-.7)),c:VectorToWorldSpace(V(-s*.55,-.1,.6))}) end O=o end
local function pushing(M_,bx,z,gone,ph,near,yaw,q) local L2=2.0 local f={} for _,s in {1,-1} do local u=gone/L2+ph+(s==1 and 0 or .5) local n,p=math.floor(u),u%1 local hold=.62 local plant=-(n-ph-(s==1 and 0 or .5))*L2+near local e=p>hold and ease((p-hold)/(1-hold)) or 0 f[s]={x=bx+gone+plant-L2*e,y=.0+.38*math.sin(e*pi),z=z+s*.42*(yaw>0 and -1 or 1),yaw=yaw-s*.14} f[s].y+=gy(f[s].x,f[s].z) end q.x,q.z,q.yaw,q.feet=bx,z,yaw,f q.y=(q.y or 0)+.05*math.sin((gone/L2+ph)*4*pi) body(M_,q) end
local function point(M_,x,y,z) local p=M_.UpperTorso.CFrame local sh=p*M_.UpperTorso.RightShoulderRigAttachment.Position local d=(O*V(x*S,y*S,z*S)-sh).Unit put(M_,1,{sh+d*1.72*S,d,(V(0,-1,0)+p.RightVector*-.4),.3}) end
local SPX,SPZ=.35,-33.45 local scene={}
local FALLT=.72 local function falling(t) return t<FALLT and .1+.9*(math.max(0,t)/FALLT)^2.1 or 1+.02*math.exp(-(t-FALLT)*9)*-math.abs(math.sin((t-FALLT)*22)) end
local function shake(t,t0) local u=t-t0 return u>0 and .16*math.exp(-u*8)*math.sin(u*46) or 0 end
local function street(t,dx) local z=k(t,{0,0,2.8,1}) shot(V(-24+2*z,15,22-1*z),V(-3+.5*z,4.5,-38),25) end
local SX,SZ=-20,-4 local function signAt(sw) local o=C(V(SX,0,SZ)*S)*A(0,0,sw or 0) post.CFrame=o*C(V(0,2.4,0)*S)*A(0,0,pi/2) board.CFrame=o*C(V(0,5.4,.28)*S)*A(0,pi,0) end
local ROOF=RaycastParams.new() ROOF.FilterType=Enum.RaycastFilterType.Include ROOF.FilterDescendantsInstances={workspace.H2}
local function kneel(t,q) q.x,q.z,q.g,q.yaw=CX-2.0,CZ+.75,G_,yawTo(CX-2.0,CZ+.75,CX+.1,CZ+1.5) q.y=-1.0 q.w=.1 st(m,q) end
local function under() spoon.CFrame=C(V(SPX,.5,SPZ)*S)*A(0,7.6,0) end
local T12=1.45 local T12b=4.05
local function steps(u,n,a,b) local f={} for s_=1,2 do local d,lift=0,0 for j=1,n do local q0=((j-1)*2+s_-1)/(2*n) local w=math.clamp((u-q0)*2*n,0,1) d+=ease(w)/n if w>0 and w<1 then lift=math.sin(w*pi)*.05 end end f[s_]={a+(b-a)*d,lift} end return f end
local T15=1.35

local flash,hammer=pr("Flash"):FindFirstChild("Body",true),pr("Hammer"):FindFirstChild("Body",true) local RAY=Instance.new("Part") RAY.Anchored=true RAY.CanCollide=false RAY.Transparency=1 RAY.Size=V(.2,.2,.2) RAY.CFrame=away RAY.Parent=workspace
local SPOT=Instance.new("SpotLight") SPOT.Face=Enum.NormalId.Front SPOT.Angle=46 SPOT.Range=60 SPOT.Brightness=9 SPOT.Color=Color3.fromHex("fff0c4") SPOT.Shadows=true SPOT.Parent=RAY
local a0,a1=Instance.new("Attachment",RAY),Instance.new("Attachment",RAY) a1.Position=V(0,0,-9*S) local CONE=Instance.new("Beam") CONE.Attachment0=a0 CONE.Attachment1=a1 CONE.FaceCamera=true CONE.Width0=.3*S CONE.Width1=4.6*S CONE.Segments=12 CONE.LightEmission=1 CONE.LightInfluence=0 CONE.Color=ColorSequence.new(Color3.fromHex("fff0c4")) CONE.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(.5,.93),NumberSequenceKeypoint.new(1,1)}) CONE.Parent=RAY
local FILL=Instance.new("Part") FILL.Anchored=true FILL.CanCollide=false FILL.Transparency=1 FILL.Size=V(1,1,1) FILL.Parent=workspace local FL=Instance.new("PointLight",FILL) FL.Enabled=false
OFF=function() SPOT.Brightness=9 SPOT.Angle=46 flash.CFrame=away hammer.CFrame=away RAY.CFrame=away SPOT.Enabled=false CONE.Enabled=false FL.Enabled=false sun.DepthOfFieldEffect.NearIntensity=0 sun.DepthOfFieldEffect.InFocusRadius=40 end
local SKY=L:FindFirstChildOfClass("Sky") local SKIES={day={1010388,1010389,1010386,1010387,1010385,1010390},dusk={1327358,1327359,1327355,1327357,1327356,1327360},night={1014342,1014343,1014340,1014341,1014339,1014344}} local skyNow
local function setSky(n) if n==skyNow then return end skyNow=n for i,f in {"Bk","Dn","Ft","Lf","Rt","Up"} do SKY["Skybox"..f]="rbxassetid://"..SKIES[n][i] end end
task.spawn(function() local l={} for _,g in SKIES do for _,i in g do local d=Instance.new("Decal") d.Texture="rbxassetid://"..i l[#l+1]=d end end game:GetService("ContentProvider"):PreloadAsync(l) end)
mood=function(q) setSky(q.sky or "day") SKY.CelestialBodiesShown=false local hx=Color3.fromHex L.ClockTime=q.clock or 14.6 L.Brightness=q.sun or 2.5 L.Ambient=hx(q.amb) L.OutdoorAmbient=hx(q.out or q.amb) L.ExposureCompensation=q.exp or 0 L.ColorShift_Top=hx(q.top or "000000") local c=sun.ColorCorrectionEffect c.TintColor=hx(q.tint or "ffffff") c.Contrast=q.con or .12 c.Saturation=q.sat or .1
 for i,z in {q.rim,q.key} do local l=lamps[i] l.l.Brightness=z[1] l.l.Angle=q.ang or 70 l.l.Color=hx(z[2]) if z[3] then l.p.CFrame=CFrame.lookAt(z[3]*S,(z[4] or FOC+V(0,3.5,0))*S) end end
 air.Parent=q.haze and L or nil if q.haze then air.Density=q.haze[1] air.Haze=q.haze[2] air.Color=hx(q.haze[3]) air.Decay=hx(q.haze[4]) air.Glare=0 end
 if q.fill then FL.Enabled=true FILL.CFrame=C(q.fill[1]*S) FL.Brightness=q.fill[2] FL.Color=hx(q.fill[3]) FL.Range=(q.fill[4] or 8)*S end
 local d=sun.DepthOfFieldEffect if q.focus then d.FocusDistance=(cam.CFrame.Position-q.focus*S).Magnitude d.InFocusRadius=(q.sharp or 3)*S d.FarIntensity=q.far or .3 d.NearIntensity=q.near or .5 end end
local NIGHT=function(t) local q={sky="night",clock=10.5,sun=.5,amb="6f82bd",out="7688c4",tint="d6e2ff",exp=.75,con=.16,sat=.08,rim={5,"8fb0ff"},key={.15,"6f8fe0"},haze={.3,1.2,"6a80c0","3a4c86"}} for n_,v in t or {} do q[n_]=v end return q end
local DUSK=function(t) local q={sky="dusk",clock=17.4,sun=2.2,amb="8a6a72",out="96747c",top="402000",tint="ffe2c0",exp=.05,con=.14,sat=.2,rim={7,"ff9a4a"},key={.8,"ffd0a0"},haze={.34,1.8,"ffc79a","e0885a"}} for n_,v in t or {} do q[n_]=v end return q end
local function aim(M_,s,x,y,z,tx,ty,tz,on_) local c=M_.UpperTorso.CFrame local pos=c*V(s*x*S,y*S,-z*S) local to=V(tx,ty,tz)*S local a=(to-pos).Unit local p=(c.RightVector*-s) p=(p-a*p:Dot(a)).Unit put(M_,s,{pos,p:Cross(a)*s,p,1.1}) local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame local b=h*V(0,-.28*S,0) flash.CFrame=CFrame.lookAt(b,to)*C(0,0,-.3*S) RAY.CFrame=flash.CFrame*C(0,0,-.62*S) SPOT.Enabled=on_ CONE.Enabled=on_ end
local function bare() pv(chair,0,-900,0) pv(tab,0,-900,0) pv(cereal,0,-900,0) pv(regen,0,-900,0) end
local function turnFeet(x,z,t,Y,first) local f={} for _,s in {1,-1} do local a,up=Y[1][2],0 for i=2,#Y do local o=Y[i][1]+(s==(first or 1) and 0 or .2) local u=ease((t-o)/.22) a+=(Y[i][2]-a)*u if u>0 and u<1 then up=.16*math.sin(u*pi) end end local c_=V(math.cos(a),0,-math.sin(a)) local b_=V(math.sin(a),0,math.cos(a)) local p=V(x,0,z)+c_*(s*.1)+b_*(s==1 and 0 or .14) f[s]={x=p.X,y=gy(x,z)+up,z=p.Z,yaw=a-s*.24} end return f end
local function stf(M_,q,f) q.g=q.g or gy(q.x,q.z) q.y=q.g q.feet=f body(M_,q) end
local function two(t) build(0,1,false) bare() st(m,{x=-1.0,z=-12.7,yaw=0,lean=k(t,{0,.1,.6,.06,1.6,.05,1.95,-.07,2.8,-.05,3.5,-.1,4.6,.1}),pitch=k(t,{0,.05,1.2,.02,1.7,.02,2.1,.1,3.0,.08,3.6,.1,4.6,-.12}),turn=k(t,{0,.1,.9,-.12,1.9,-.14,2.3,-.2,3.2,-.1,4.6,-.16}),tilt=k(t,{1.6,0,2.2,-.1,3.2,-.02,4.5,.12}),roll=k(t,{1.6,0,2.1,.04,4.6,-.03})}) local u=k(t,{1.6,0,2.0,1,3.0,.7,3.6,1,4.6,0}) for _,s in {1,-1} do put(m,s,mix(lo(m,s),at(m,s,1.0,-.75,.55,.1,-.8,.5,-.8,0,-.3),u*.2)) end end
local STREET=function(q) return NIGHT({clock=18.3,amb="6c6690",out="7a7298",tint="ffe6dc",exp=.2,rim={7,"ff9468",V(5,7,-22),V(0,4,-14)},key={1.1,"9fb0ff",V(-4,7,-6),V(0,4,-14)},haze={.34,1.6,"8a6a90","d0785a"},fill={V(.2,4.4,-11.6),.5,"ffd8a8",5},focus=q,sharp=1.6,near=.3,far=.4}) end
local satch,frame=pr("Satchel"),pr("Frame") local hx=Color3.fromHex
local DAY=function(t) local q={clock=14.6,sun=2.5,amb="8c93a4",out="98a0b2",top="2e1804",tint="fff6e9",exp=-.05,con=.12,sat=.18,rim={4,"ffe9c0"},key={.6,"fff4e0"},haze={.2,.8,"a8d2fb","d8e6f4"}} for n_,v in t or {} do q[n_]=v end return q end
local DRAW={} for i,q in {{80294147970902,-.75,6.1,2.3,.05},{14570462980,1.35,6.6,1.6,-.09},{3698289189,-.55,4.35,1.5,-.06},{13937662078,1.1,5.05,1.7,.08}} do local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.Color=hx("fbf7ec") p.Material=Enum.Material.SmoothPlastic p.Size=V(q[4],q[4]*.8,.03)*S p.CFrame=away p.Parent=workspace local d=Instance.new("Decal",p) d.Face=Enum.NormalId.Back d.Texture="rbxthumb://type=Asset&id="..q[1].."&w=420&h=420" DRAW[i]={p=p,q=q} end
local CRACK=Instance.new("Part") CRACK.Anchored=true CRACK.CanCollide=false CRACK.Transparency=1 CRACK.Size=V(5.2,5.2,.02)*S CRACK.CFrame=away CRACK.Parent=workspace do local d=Instance.new("Decal",CRACK) d.Face=Enum.NormalId.Back d.Texture="rbxthumb://type=Asset&id=125856683358107&w=420&h=420" d.Transparency=.15 end
local PHOTO={} do local near=nil
 for i,q in {{older,-1.02},{m,-.98}} do local boy=q[1] local k_=SCL[boy] O=C() LIFE=3 body(abu,{x=.72,z=0,y=0,yaw=pi+.1,lean=-.02,tilt=.13}) body(boy,{x=q[2],z=.1,y=0,yaw=pi-.12,lean=.02,tilt=-.16}) 
  for _,s_ in {1,-1} do put(abu,s_,lo(abu,s_)) put(boy,s_,lo(boy,s_)) end put(abu,1,{boy.UpperTorso.CFrame*V(.1*S,.3*S,.8*S*k_),V(-1,0,0),V(0,0,1),1.2}) put(boy,1,at(boy,1,.95,.75,.55,.1,1,.2,0,0,1))
  local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Back g.CanvasSize=Vector2.new(700,854) g.LightInfluence=.8 g.ResetOnSpawn=false local pa=Instance.new("Frame",g) pa.Size=UDim2.fromScale(1,1) pa.BorderSizePixel=0 pa.BackgroundColor3=hx("f3ead6") local v=Instance.new("ViewportFrame",g) v.Size=UDim2.fromOffset(640,794) v.Position=UDim2.fromOffset(30,30) v.BackgroundColor3=hx(i==1 and "c9b48a" or "9cc8ee") v.BorderSizePixel=0 v.Ambient=hx("b8b0a4") v.LightColor=hx("fff0d8") v.LightDirection=V(.4,-.6,-1) v.ImageColor3=i==1 and hx("ffe2b0") or hx("ffffff")
  for _,M_ in {abu,boy} do M_.Archivable=true local c=M_:Clone() for _,a in c:GetChildren() do if a:IsA("Accessory") then local h=a.Handle for _,z in h:GetChildren() do if z:IsA("Attachment") and c.Head:FindFirstChild(z.Name) then h.CFrame=c.Head.CFrame*c.Head[z.Name].CFrame*z.CFrame:Inverse() end end end end local f_=c.Head:FindFirstChildOfClass("FaceControls") if f_ then f_.LeftLipCornerPuller=1 f_.RightLipCornerPuller=1 end if M_==boy then c.LeftHand:Destroy() c.LeftLowerArm:Destroy() end c.Parent=v end
  local c=Instance.new("Camera",v) v.CurrentCamera=c c.FieldOfView=30 c.CFrame=CFrame.lookAt(V(-.15,4.3,9.4)*S,V(-.15,3.75,0)*S)
  local card=Instance.new("Part") card.Anchored=true card.CanCollide=false card.Size=V(.7,.854,.02)*S card.Color=hx("7a5a3c") card.Material=Enum.Material.SmoothPlastic card.CFrame=away card.Parent=workspace g.Adornee=card g.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui") PHOTO[i]={p=card} end O=BASE end
local FR={} for i=1,2 do local f_=i==1 and frame or frame:Clone() f_.Parent=set FR[i]=f_ end
local off2=OFF OFF=function() off2() for _,d in DRAW do d.p.CFrame=away end for i=1,2 do PHOTO[i].p.CFrame=away FR[i]:PivotTo(away) end satch:PivotTo(away) CRACK.CFrame=away end
local FRMID=frame:GetPivot():ToObjectSpace(frame:FindFirstChild("Picture",true).CFrame) for _,f_ in FR do for _,d in f_:GetDescendants() do if d:IsA("SurfaceGui") or d:IsA("Decal") then d:Destroy() end end end
local function pic(i,c) PHOTO[i].p.CFrame=c*C(0,0,.035*S) FR[i]:PivotTo(c*FRMID:Inverse()) end
local function ham(M_,s,dir,side) local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.28*S,0) dir=dir.Unit local x_=dir:Cross(side or V(0,0,1)).Unit hammer.CFrame=CFrame.fromMatrix(h+dir*.36*S,x_,dir:Cross(x_),dir) end
local function off(q) q:PivotTo(away) end
local function home() WHOLE=true LOW=2 build(0,1,false) off(regen) end
local function townOK() build(99,0,true) for _,q in {regen,chair,tab,cereal} do off(q) end end
local HN=function(t) local q={sun=.28,exp=.42,sat=.02} for n_,v in t do q[n_]=v end return NIGHT(q) end
for _,p in workspace.Town:GetChildren() do if p:IsA("BasePart") and (p.Size-V(1,1.2,2)*S).Magnitude<.1 and (p.Position/S-V(-15.2,1.6,-20.8)).Magnitude<4.5 then p.Parent=nil end end -- a pile of blocks where they stand
local MX,MZ=-19,3
local function chat(t,a,b) if t<a or t>b then return 0 end return math.min(1,(t-a)/.08,(b-t)/.1)*math.clamp(.24+.2*math.sin(t*31)+.16*math.sin(t*19+1)+.1*math.sin(t*47),0,.62) end -- two who talk while the narrator tells it: not his voice
local AX,AZ=1.2,-14 
local function bench() local x=AX+1.75 tab:PivotTo(C(V(x,gy(x,AZ),AZ+.5)*S)*A(0,.15,0)) return gy(x,AZ)+2.21 end
local AY=-(pi/2+.7)
local function lame(r) chair:PivotTo(C(V(CX+.55,G_,CZ)*S)*A(0,0,r)*C(V(-.55,0,0)*S)*A(0,pi,0)) end
local function dark() home() tab:PivotTo(C(V(TX,G_,TZ)*S)) off(cereal) end
local function talkPair(t,T) end
local BX,BZ=-6,-13 local GOLD=function(q_) return DUSK({tint="ffdcae",sat=.1,focus=q_,sharp=3,near=.2,far=.3}) end
local function kneels(M_,x,z,yaw,q) q.x,q.z,q.yaw=x,z,yaw q.g=gy(x,z) q.y=-.98+(q.up or 0) q.w=.12 st(M_,q) end
local function meet(t) townOK() kneels(abu,BX+1.35,BZ,pi/2+.15,{lean=k(t,{0,.3,2.4,.34,4.8,.24}),pitch=k(t,{0,-.18,2.4,-.16,3.2,-.24,4.8,-.1}),tilt=k(t,{0,0,1.5,.1,3,.14,4.8,.06}),turn=0}) local w=k(t,{.5,0,1.1,1,2.4,1,3.0,1,3.6,0}) st(tiny,{x=BX-.75,z=BZ+.1,yaw=-pi/2-.3,lean=.05+.1*w,pitch=k(t,{0,.15,1,.3,4.8,.28}),turn=k(t,{0,-.5,.5,0,3.6,0,4.2,.2}),tilt=k(t,{0,0,1.2,.2,2.4,.15,3.3,-.2,4.8,-.22})}) local mo=mouth(abu)+V(-.05,-.22,.1)*S put(tiny,1,mix(lo(tiny,1),{mo,V(1,.5,-.1),V(.2,-.3,-1),1.1},w)) put(tiny,-1,lo(tiny,-1)) put(abu,-1,{V(BX+.45,1.5,BZ+1.05)*S,V(-.8,-.5,-.1),V(0,-1,0),1.1}) put(abu,1,{V(BX+.45,1.5,BZ-1.05)*S,V(-.8,-.5,0),V(0,-1,0),1.1}) end
local HX,HZ=.75,-35
do (function() local papa,tio,hela=who("Papa"),who("Tio"),who("Hela") for i_,M_ in {papa,tio,hela} do table.insert(CAST,M_) LEAD[M_]=true ID[M_]=(9+i_)*41 HT[M_]=3.192 end
local cart,fridge,fdoor,cooler,lid,bag=pr("Cart"),pr("Fridge"),pr("FDoor"),pr("Cooler"),pr("Lid"),pr("IceBag")
local cone0=pr("Cone") local CONE_,DROP,CUBE,LAMPS={},{},{},{} for i=1,5 do local q=i==1 and cone0 or cone0:Clone() q.Parent=set CONE_[i]=q end
local GLASS={} for i=1,2 do local q=i==1 and pr("Glass") or pr("Glass"):Clone() q.Parent=set GLASS[i]=q end local LM={}
local PINK={} for i,q in CONE_ do PINK[i]={} for _,p in q:GetDescendants() do if p:IsA("BasePart") and p.BrickColor.Name=="Carnation pink" then table.insert(PINK[i],p) end end end local function bald(i,v) for _,p in PINK[i] do p.Transparency=v end end
local cs=cone0:GetExtentsSize().Y/S -- its pivot is the tip
do local ball for _,p in cone0:GetDescendants() do if p:IsA("BasePart") and (not ball or p.Size.Y*p.Size.X*p.Size.Z>ball.Size.X*ball.Size.Y*ball.Size.Z) and p.BrickColor.Name=="Carnation pink" then ball=p end end for i=1,8 do local d=ball:Clone() d.Parent=set DROP[i]={p=d,k=ball.Size} end end
for i=1,110 do local q=i==1 and pr("Cube") or pr("Cube"):Clone() q.Color=hx(({"d9f1fb","c4e6f6","eaf8fd"})[i%3+1]) q.Transparency=.12 q.Parent=set CUBE[i]=q end
for i,x in {-16,-34,-52,-38.9} do local q=i==1 and pr("Lamp") or pr("Lamp"):Clone() q.Parent=set local l=Instance.new("PointLight") l.Color=hx("ffd9a0") l.Range=17*S l.Brightness=0 l.Shadows=false local h=Instance.new("Part") h.Anchored=true h.CanCollide=false h.Transparency=1 h.Size=V(1,1,1) h.Parent=workspace l.Parent=h LAMPS[i]={m=q,l=l,h=h,x=x,z=i==4 and -2.2 or 17,s={},g={}} for j=1,4 do local h2=Instance.new("Part") h2.Anchored=true h2.CanCollide=false h2.Transparency=1 h2.Size=V(.2,.2,.2) h2.Parent=workspace local g=Instance.new("PointLight",h2) g.Color=hx("ffce86") g.Range=1.7*S g.Brightness=0 LAMPS[i].g[j]={h=h2,l=g} end for _,d in q:GetDescendants() do if d:IsA("SurfaceLight") then table.insert(LAMPS[i].s,d) end end end
local COLD=Instance.new("Part") COLD.Anchored=true COLD.CanCollide=false COLD.Transparency=1 COLD.Size=V(.2,.2,.2) COLD.Parent=workspace local CL=Instance.new("PointLight",COLD) CL.Color=hx("cfeaff") CL.Range=5*S
local off3=OFF OFF=function() off3() for _,q in {cart,fridge,fdoor,cooler,lid,bag} do q:PivotTo(away) end for _,q in CONE_ do q:PivotTo(away) end for _,d in DROP do d.p.CFrame=away if d.p.Shape~=Enum.PartType.Ball then d.p.Shape=Enum.PartType.Ball end end bald(1,0) bald(2,0) for _,q in GLASS do q:PivotTo(away) end for _,c in CUBE do c.CFrame=away end for _,l in LAMPS do l.m:PivotTo(away) l.h.CFrame=away l.l.Brightness=0 for _,q in l.g do q.h.CFrame=away q.l.Brightness=0 end for _,s in l.s do s.Enabled=false end end COLD.CFrame=away CL.Brightness=0 end
local function street(a,b,c,d_) for i,l in LAMPS do local g=gy(l.x,l.z) local on_=({a or 0,b or a or 0,c or a or 0,d_ or a or 0})[i] l.m:PivotTo(C(V(l.x,g,l.z)*S)) l.h.CFrame=C(V(l.x,g+6.6,l.z)*S) l.l.Brightness=(i==4 and 7 or 2.4)*on_ for j,q in l.g do q.h.CFrame=C(V(l.x+({1,-1,0,0})[j],g+7,l.z+({0,0,1,-1})[j])*S) q.l.Brightness=14*on_ end for _,s in l.s do s.Enabled=false end end end
local function town_(a,b,c,d_) townOK() street(a,b,c,d_) end
local function home_() WHOLE=true build(99,0,true) off(regen) street(0) end -- the house with its wall and its door
local function cone(i,c) CONE_[i]:PivotTo(c) end
local function glass(i,c,lean,roll) GLASS[i]:PivotTo(c) cone(i,c*C(0,.06*S,0)*A(lean or .05,0,roll or .08)) return c end
local function melt(t,c,ts) local n=0 local tip=CONE_[1]:GetPivot() for i,t0 in ipairs(ts) do local u=t-t0 local q=DROP[i] if u>=0 and u<.8 then local a=({.9,2.5,5.6,4.2})[i] local w=.1*ease(math.min(1,u/.25)) local y=u<.25 and .80 or .80-.72*((u-.25)/.55)^1.6 q.p.Size=V(w,w*(u<.25 and 1.1 or 1.5),w)*S local r=.165*y/.8+.03 q.p.CFrame=tip*C(V(math.cos(a)*r,y,math.sin(a)*r)*S) end if u>.7 then n+=math.min(1,(u-.7)/.25) end end local p=DROP[8].p local h=.03+.035*n+(ts.had or .03) p.Shape=Enum.PartType.Cylinder p.Size=V(h,.37,.37)*S p.CFrame=c*C(0,(.045+h/2)*S,0)*A(0,0,pi/2) end
local function cup(M_,s,x,y,z) local q=at(M_,s,x,y,z,-.3,.12,1,-1,0,-.25) q[4]=1 return q end
local function grip(M_,s,i,tilt_,roll_) local k_=SCL[M_] or 1 local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.24*S*k_,0) local c=C(h)*M_.UpperTorso.CFrame.Rotation local _,y=c:ToEulerAnglesYXZ() c=C(h)*A(0,y,0)*A(tilt_ or 0,0,roll_ or 0) cone(i,c*C(0,-.36*cs*S,0)) return c*V(0,.30*cs*S,0)/S,c*V(0,-.36*cs*S,0)/S end
local function gripG(M_,s,i,tilt_,roll_) local k_=SCL[M_] or 1 local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.24*S*k_,0) local c=C(h)*M_.UpperTorso.CFrame.Rotation local _,y=c:ToEulerAnglesYXZ() c=C(h)*A(0,y,0)*A(tilt_ or 0,0,roll_ or 0)*C(-s*.2*S,-.34*S,-.12*S) return glass(i,c) end
local function stain(d,x,y,z,r) local p=DROP[d].p p.Shape=Enum.PartType.Cylinder p.Size=V(.022,r,r)*S p.CFrame=C(V(x,y+.012+.004*d,z)*S)*A(0,0,pi/2) end
local function drip(d,t,t0,p,y1,size) local q=DROP[d] local u=t-t0 size=size or .16 if u<0 then return end local g=ease(u/.3) local w=size*(u<.3 and g or 1) q.p.Size=V(w,w,w)*S if u<.3 then q.p.CFrame=C((p-V(0,.04*g,0))*S) return end local y=p.Y-.04-16*(u-.3)^2 if y>y1+.05 then q.p.CFrame=C(V(p.X,y,p.Z)*S) else stain(d,p.X,y1,p.Z,size*2.2) end end
local FX,FZ=4.85,-38.2 local HINGE=fdoor:GetAttribute("hinge")/S
local function fridge_(a) local b=C(V(FX,G_,FZ)*S)*A(0,pi,0) fridge:PivotTo(b) fdoor:PivotTo(b*C(HINGE*S)*A(0,-(a or 0),0)) end -- a: how open the freezer is
local SHELF=G_+3.42 -- floor of the freezer
local function frost(lit) local r=Random.new(3) for i=1,16 do local side=i%2==0 and 1 or -1 CUBE[i].CFrame=C(V(FX-.1+side*(i>11 and r:NextNumber(.5,.7) or r:NextNumber(.42,.88)),SHELF+.15+(i>11 and .27 or 0),FZ+r:NextNumber(0,.95))*S)*A(r:NextNumber(-.4,.4),r:NextNumber(0,3),r:NextNumber(-.4,.4)) end COLD.CFrame=C(V(FX+.6,SHELF+1.15,FZ+.6)*S) CL.Brightness=lit end
local CNX,CNZ=FX-.1,FZ+.6 local function kept() return glass(1,C(V(CNX,SHELF+.03,CNZ)*S)*A(0,2.2,0)) end
local KS=cooler:GetExtentsSize()/S local LH=lid:GetAttribute("hinge")/S local RIM=(2.44+2.45)*.373
local UP=0 local function cool(c,o,ice,hole) cooler:PivotTo(c) lid:PivotTo(c*C(LH*S)*A(o or 0,0,0)) if ice then local r=Random.new(5) local n=16 for l_=0,1 do for a=-4,4 do for b=-2,2 do local x,z=a*.255+r:NextNumber(-.04,.04),b*.27+r:NextNumber(-.05,.05) local out_=l_==1 and (math.abs(a)>3 or math.abs(b)>2) n+=1 local u,w=r:NextNumber(-.5,.5),r:NextNumber(0,3) if CUBE[n] and not out_ and not ((V(x,0,z)-V(hole or .6,0,0)).Magnitude<.45) and not (hole and (V(x,0,z)-V(-.58,0,0)).Magnitude<.45) then CUBE[n].CFrame=c*C(V(x,RIM-1.13+UP+.2*l_+r:NextNumber(-.04,.05),z)*S)*A(u,w,u) end end end end end end
local function inCooler(i,c,x,z,lift,ti) return glass(i,c*C(V(x,RIM-1.34+UP+(lift or 0),z or 0)*S)*A(ti or -.16,0,-x*.1),.06,-x*.1) end -- their own side: x goes to the right of whoever stands behind it
local function run(M_,x0,z0,x1,z1,u,t,ph) walk(M_,x0,z0,x1,z1,u,t*.78+(ph or 0),nil,"run15") end
local function carry(M_,c,w) local u=M_.UpperTorso.CFrame for _,s in {1,-1} do put(M_,s,{c*V(s*w*S,.35*S,.05*S),u:VectorToWorldSpace(V(-s*.15,-.5,-.85)),u:VectorToWorldSpace(V(-s,0,-.1)),1.3}) end end
local function bagAt(c) bag:PivotTo(c*CFrame.fromMatrix(V(),V(0,1,0),V(0,0,-1))*C(0,-.26*S,0)) end -- the model lies down
local N2=function(t) local q={exp=.62,ang=165} for n_,v in t do q[n_]=v end return NIGHT(q) end
local ROOM=function(t) local q={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.18,rim={4,"ffe0a8",V(10,9,-38),V(3,3,-36)},key={1.1,"fff0d8",V(-1,7,-26),V(FX,4,-37)},haze={.3,1.3,"cfe0f0","f4dcb8"},sharp=3,near=.1,far=.25} for n_,v in t do q[n_]=v end return q end

local function said(t,a,b,x,y) if VOZ then return t>=x and t<y and M or 0 end return chat(t,a,b) end
local EX,EZ=-20,10
local function quarrel(M_,s,x,z,yaw,t,ph,got) local a=.5+.5*math.sin(t*9+ph) local w=1-got st(M_,{x=x,z=z,yaw=yaw,lean=.05+.17*w*(.55+.45*math.sin(t*5+ph))-.05*got,pitch=-.05+.1*a*w+.05*got,turn=.04,tilt=.1*math.sin(t*4+ph)*w}) return a,w end
local WX,WZ=-43,7 local function puff(t,ph) return .5+.5*math.sin(t*9.5+ph) end
local function kneel2(t,o,papaQ,tioQ) local g=gy(WX,WZ) local c=C(V(WX,g,WZ+.35)*S)*A(0,pi,0) cool(c,o,o>.02,.6) papaQ.up,tioQ.up=.1,.1 kneels(papa,WX+2.55,WZ-.35,pi/2+.25,papaQ) kneels(tio,WX-2.55,WZ-.35,-pi/2-.25,tioQ) return c end
if set:FindFirstChild("Nina") then (function() local Mo,SA=require(RS:WaitForChild("Motion")),require(RS:WaitForChild("Salto"))
local mom,dad,unc,lady,thief,nina,momB,dadB,bb,ninaB=who("Mom"),who("Dad"),who("Unc"),who("Lady"),who("Thief"),who("Nina"),who("MomB"),who("DadB"),who("BB"),who("NinaB")
local m,mayor,mail,ana,leo,sol=who("Boy"),who("Mayor2"),who("Mail2"),who("N1"),who("N2"),who("N3") -- a cast of its own (Steven, 1 Jan, 8:43 PM: different characters in each story)
for i_,M_ in {mom,dad,unc,lady,thief,nina,momB,dadB,bb,ninaB,m,mayor,mail,ana,leo,sol} do table.insert(CAST,M_) LEAD[M_]=true ID[M_]=(20+i_)*41 HT[M_]=3.192 end for M_,k_ in {[nina]=.8,[bb]=.84,[ninaB]=.84,[m]=.8} do SCL[M_]=k_ HT[M_]=3.192*k_ end
for i=66,70 do LEN[i]=LEN[i] or 1 end for i,x in {3,2.7,4.1,2.6,3.4,2.5,2.3,2.2,4.7,4.0,2,4.6,1.2,3.85,3.3,1.7,4.5,4.0,2.8,3.0,3} do LEN[70+i]=x end
local tripod,cat,bus,burger,plamp,dtable,pasta,bench,box,boxlid=pr("Tripod"),pr("Cat"),pr("Bus"),pr("Burger"),pr("PLamp"),pr("DTable"),pr("Pasta"),pr("Bench"),pr("Box"),pr("BoxLid")
for _,p in plamp:GetDescendants() do if p:IsA("UnionOperation") and p.Material==Enum.Material.Neon and p.Size.X>.3*S then p.UsePartColor=true p.Color=hx("ffe2a6") elseif p:IsA("Light") then p:Destroy() end end -- the bulb is lit
local PASTA,SEATS={},{} for i=1,4 do PASTA[i]=i==1 and pasta or pasta:Clone() PASTA[i].Parent=set end for i=1,3 do SEATS[i]=chair:Clone() SEATS[i].Parent=set end
for _,M_ in {m,mayor,thief} do for _,n in {"LeftHand","RightHand"} do Instance.new("SurfaceAppearance",M_[n]) end end -- their sleeves were painted over the hands: bare skin (Steven, 1 Jan: problems with the hands)
local belt=nina.Belt local BON,BOFF=belt:GetAttribute("on"),belt:GetAttribute("off") local function wear() belt.CFrame=nina[BON].CFrame*BOFF end
local PGUI=game.Players.LocalPlayer:WaitForChild("PlayerGui") local KEY,BACK=hx("ff00ff"),hx("4a3626")
local PH,CU={},{} local PW,PH_=1.68,1.12 local CW,CH=1260,840
local function still(M_,q,kk,dx) -- a copy of somebody as he stands now; kk: smaller, as in the photos of other years
 M_.Archivable=true local c=M_:Clone() for _,a in c:GetChildren() do if a:IsA("Accessory") then local h=a.Handle for _,z in h:GetChildren() do if z:IsA("Attachment") and c.Head:FindFirstChild(z.Name) then h.CFrame=c.Head.CFrame*c.Head[z.Name].CFrame*z.CFrame:Inverse() end end end end
 if c:FindFirstChild("Belt") then c.Belt.CFrame=c[BON].CFrame*BOFF end local f_=c.Head:FindFirstChildOfClass("FaceControls") if f_ then for n,v in q or {} do f_[n]=v end end
 if kk or dx then kk=kk or 1 local p=c:GetPivot() c:ScaleTo(c:GetScale()*kk) c:PivotTo(C(p.X+(dx or 0)*S,p.Y*kk,p.Z)*p.Rotation) end return c end
local function flat(c) c=c:Clone() for _,d in c:GetDescendants() do if d:IsA("Decal") or d:IsA("SurfaceAppearance") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("FaceControls") then d:Destroy() elseif d:IsA("BasePart") then d.Color=Color3.new(1,1,1) d.Material=Enum.Material.SmoothPlastic d.Reflectance=0 if d:IsA("MeshPart") then d.TextureID="" end elseif d:IsA("SpecialMesh") then d.TextureId="" d.VertexColor=V(1,1,1) end end return c end
local function gui(card,face_,li,z) local g=Instance.new("SurfaceGui") g.Face=face_ g.CanvasSize=Vector2.new(CW,CH) g.LightInfluence=li g.ZOffset=z or 0 g.ResetOnSpawn=false g.Adornee=card g.Parent=PGUI return g end
local function view(g,cf,inset,dx,lit) local v=Instance.new("ViewportFrame",g) v.BackgroundTransparency=1 v.BorderSizePixel=0 v.Size=UDim2.fromOffset(CW-2*inset,CH-2*inset) v.Position=UDim2.fromOffset(inset+(dx or 0),inset+(dx or 0)) local c=Instance.new("Camera",v) c.FieldOfView=12 c.CFrame=cf v.CurrentCamera=c if lit then v.Ambient=hx("b4b0aa") v.LightColor=hx("fff4e2") v.LightDirection=V(.35,-.7,-1) else v.Ambient=Color3.new(1,1,1) v.LightColor=Color3.new() end return v end
local function eye(back) local d=3.3/math.tan(math.rad(6)) return CFrame.lookAt(V(0,3.02,back and -d or d)*S,V(0,3.02,0)*S) end
local function card_(w) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CastShadow=true p.Size=V(w or PW,(w or PW)/1.5,.014)*S p.Material=Enum.Material.SmoothPlastic p.Color=hx("f3ecdc") p.CFrame=away p.Parent=workspace return p end
local SCENERY do local M_=Instance.new("Model") for _,p in workspace:WaitForChild("H2"):GetDescendants() do if p:IsA("BasePart") and p.Transparency<1 then local q=p:Clone() q:ClearAllChildren() q.Parent=M_ end end local b,z=M_:GetBoundingBox() M_.WorldPivot=C(b.X,b.Y-z.Y/2,b.Z+z.Z/2) M_:PivotTo(C(V(-1,0,-20)*S)) local n=0 for _,t_ in workspace.Trees:GetChildren() do if n<2 then local c=t_:Clone() local bb_,zz=c:GetBoundingBox() c.WorldPivot=C(bb_.X,bb_.Y-zz.Y/2,bb_.Z) c:PivotTo(C(V(n==0 and -6.5 or 7.5,0,-13)*S)) for _,p in c:GetDescendants() do if p:IsA("BasePart") then p.Transparency=0 end end c.Parent=M_ n+=1 end end
 local g=Instance.new("Part") g.Size=V(160,.2,120) g.Color=hx("6fae45") g.Material=Enum.Material.Grass g.CFrame=C(0,-.1,-45) g.Parent=M_ SCENERY=M_ end
local function photo(name,people,hole) local card=card_() local P_={p=card,fills={}} -- people, hole: copies made with still()
 local g=gui(card,Enum.NormalId.Back,.75) local pa=Instance.new("Frame",g) pa.Size=UDim2.fromScale(1,1) pa.BorderSizePixel=0 pa.BackgroundColor3=hx("f6f0e2") local v=view(g,eye(),26,0,true) v.BackgroundTransparency=0 v.BackgroundColor3=hx("a9d2ef") v.ImageColor3=hx("fff8ea") SCENERY:Clone().Parent=v for _,c in people do c.Parent=v end
 if hole then local w=flat(hole) for _,o in {5,-4} do local e=view(g,eye(),26,o) w:Clone().Parent=e e.ImageColor3=hx("fffdf6") end
  local g2=gui(card,Enum.NormalId.Back,0,.5) local h=view(g2,eye(),26) w:Clone().Parent=h table.insert(P_.fills,{g=g2,v=h}) end
 local gb=gui(card,Enum.NormalId.Front,.8) local pb=Instance.new("Frame",gb) pb.Size=UDim2.fromScale(1,1) pb.BorderSizePixel=0 pb.BackgroundColor3=hx("ece3cf") if hole then local g3=gui(card,Enum.NormalId.Front,0,.5) local h=view(g3,eye(true),26) flat(hole).Parent=h table.insert(P_.fills,{g=g3,v=h}) end PH[name]=P_ return P_ end
local function piece(hole,w) local p=card_(w) p.Transparency=1 p.CastShadow=false local g=gui(p,Enum.NormalId.Back,.75,1) for _,o in {5,-4} do local e=view(g,eye(),26,o) flat(hole).Parent=e e.ImageColor3=hx("fffdf6") end local v=view(g,eye(),26,0,true) hole:Clone().Parent=v v.ImageColor3=hx("fff8ea") local gb=gui(p,Enum.NormalId.Front,.8) local b=view(gb,eye(true),26) flat(hole).Parent=b b.ImageColor3=hx("ece3cf") return {p=p,w=w or PW} end
local SMILE={LeftLipCornerPuller=1,RightLipCornerPuller=1}
local function hd(M_,s,t,keys,o) put(M_,s,lo(M_,s)) Mo.hold(M_,s,t,keys,S*(SCL[M_] or 1),o) end
local RESTH={1.28,-1.12,-.32} local function rest(M_,s) hd(M_,s,0,{0,RESTH}) end
local function P0(M_,x,yaw,q) q=q or {} q.x,q.z,q.yaw,q.g=x,q.z or 0,pi+(yaw or 0),0 st(M_,q) rest(M_,1) rest(M_,-1) end
local function shift(c,x,y,z) local b=c:GetPivot() c:PivotTo(b+V(x,y or 0,z or 0)*S) return c end
local function middle(c) local a=c.UpperTorso.Position.X/S return a end
do OUT() -- the girl's four shapes. KICK and JUMP are the very frames of the fight
 LIFE=0 local function girl() return still(nina) end
 local function fromFight(T) SA.frame(T,{thief,nina,unc},Mo,nil,S,C()) local c=girl() return shift(c,-middle(c),0,0) end
 local JUMP,KICK=fromFight(1.33),fromFight(SA.hit)
 body(nina,{x=0,y=-.22,z=0,yaw=pi,g=0,lean=.02,turn=1.15,tilt=.05,feet={[1]={x=-.85,y=0,z=0,yaw=pi-.4},[-1]={x=.85,y=0,z=0,yaw=pi+.4}}}) hd(nina,1,0,{0,{1.75,1.45,-.15,palm=V(0,0,-1)}}) hd(nina,-1,0,{0,{1.9,.1,-.2,palm=V(0,-1,0)}}) local STAR=girl()
 P0(nina,0,.1) hd(nina,-1,0,{0,{1.7,1.35,-.2,palm=V(0,0,-1)}}) local WAVE=girl()
 P0(mom,-3.45,-.12) put(mom,1,hip(mom,1)) P0(dad,3.45,.15) put(dad,-1,hip(dad,-1)) P0(m,1.2,0) local mo_,da,bo=still(mom,SMILE),still(dad,SMILE),still(m,SMILE)
 photo("FAM",{mo_,da,bo},shift(STAR:Clone(),-1.1)) PH.FAM.cut=shift(STAR:Clone(),-1.1)
 local function small(c,kk,x) c=c:Clone() local p=c:GetPivot() c:ScaleTo(c:GetScale()*kk) c:PivotTo(C(p.X+(x or 0)*S,p.Y*kk,p.Z)*p.Rotation) return c end
 photo("ONE",{mo_:Clone(),da:Clone(),small(bo,.56,-.25)},small(WAVE,.56,-.75))
 photo("TWO",{mo_:Clone(),da:Clone(),small(bo,.78,0)},small(WAVE,.78,-.9))
 -- the year of the cat: it sits on a chair in the empty place, and the hole jumps over it
 local cc,ch2=cat:Clone(),chair:Clone() ch2:PivotTo(C(V(-.75,0,.2)*S)*A(0,pi,0)) cc:PivotTo(C(V(-.75,1.0,.25)*S)*A(0,pi,0)) local j=small(JUMP,.74) local b_=j.LowerTorso.Position.Y/S shift(j,-.75-middle(j),3.95-b_,0) photo("CAT",{mo_:Clone(),da:Clone(),small(bo,.7,.25),cc,ch2},j)
 -- the year of the mayor: he has to bend to fit there, and the hole kicks his hat off
 P0(mayor,.25,.1,{y=-1.05,lean=.2,roll=-.1,tilt=-.25}) for _,s in {1,-1} do hd(mayor,s,0,{0,{.75,-.55,-.75}}) end local my=still(mayor,{LeftLipCornerDown=1,RightLipCornerDown=1,JawDrop=.4,LeftInnerBrowRaiser=1,RightInnerBrowRaiser=1}) local kk=small(KICK,.8) local toe=kk.LeftFoot.Position/S for _,a in my:GetChildren() do if a.Name=="Hat" then a.Handle.CFrame=C(V(1.7,4.95,0)*S)*a.Handle.CFrame.Rotation*A(0,0,-.5) end end local hat=my.Hat.Handle.Position/S shift(kk,hat.X-.75-toe.X,hat.Y-.15-toe.Y,0) photo("MAY",{shift(mo_:Clone(),-.3),da:Clone(),small(bo,.86,.75),my},kk) PH.MAY.cut=kk
 -- the uncle's: he was running, with a hamburger
 O=BASE gait(unc,0,0,pi/2+.35,"run15",.18) put(unc,1,at(unc,1,.35,.55,1.35,0,.4,1,-1,0,0)) put(unc,-1,at(unc,-1,1.0,-.35,-.6,0,-.6,-.6,-1,0,0)) local u=still(unc) local bu=burger:Clone() bu:ScaleTo(bu:GetScale()*1.7) bu:PivotTo(C(unc.RightHand.Position+V(-.42,.3,0)*S)) bu.Parent=u shift(u,-middle(u)-.35,-.15,0) P0(ana,-3.0,-.1) P0(leo,1.6,0) P0(sol,3.6,-.1,{z=-.3}) hd(ana,1,0,{0,{1.0,1.1,-.5,palm=V(0,0,-1)}}) photo("UNC",{still(ana,SMILE),still(leo,SMILE),still(sol,SMILE)},u) PH.UNC.cut=u
 -- one year later: all four, and a tiny hole in her arms
 P0(momB,-2.3,-.1) put(momB,1,at(momB,1,.12,-.42,.95,-1,.05,.25,0,1,0)) put(momB,-1,at(momB,-1,.1,-.18,1.0,-1,.1,.2,0,1,0)) P0(dadB,3.75,.15) put(dadB,-1,hip(dadB,-1)) P0(bb,-.25,0) P0(ninaB,1.7,.05,{z=-.78}) hd(ninaB,-1,0,{0,{1.0,1.95,-.1,palm=V(0,0,-1)}}) hd(bb,1,0,{0,{1.0,1.95,-.1,palm=V(0,0,-1)}}) P0(tiny,0,0) local ba=still(tiny) for _,n in {"Hair","LeftLowerArm","RightLowerArm","LeftHand","RightHand"} do if ba:FindFirstChild(n) then ba[n]:Destroy() end end ba:ScaleTo(ba:GetScale()*.62) local ch=momB.UpperTorso.CFrame*V(.1*S,.02*S,-1.15*S) ba:PivotTo(C(ch)*A(0,0,pi/2-.18)*A(.25,0,0)) photo("FIN",{still(momB,SMILE),still(dadB,SMILE),still(bb,SMILE),still(ninaB,SMILE)},ba)
 local function centred(c,y) c=c:Clone() return shift(c,-middle(c),(y or 3)-c.LowerTorso.Position.Y/S,0) end
 CU.FAM=piece(PH.FAM.cut) CU.UNC=piece(PH.UNC.cut) CU.MAY=piece(PH.MAY.cut) for i,q in {{STAR,1.5},{JUMP,1.35},{KICK,1.45},{WAVE,.95},{JUMP,1.1},{WAVE,1.2},{KICK,1.15},{STAR,1.25}} do CU[i]=piece(centred(q[1]),q[2]) end OUT() end
local function ph(n,c,fill) local q=PH[n] for _,f_ in q.fills do f_.v.ImageColor3=fill or KEY f_.g.LightInfluence=fill and .8 or 0 end q.p.CFrame=(not fill and RS:GetAttribute("plate")) and away or c end
local FR2={} for i=1,4 do local f_=frame:Clone() f_.Parent=set FR2[i]=f_ end local FSZ=frame:FindFirstChild("Picture",true).Size/S
local function framed(i,n,c,w) local f_=FR2[i] local k_=w/PW ph(n,c*C(0,0,.05*S),BACK) PH[n].p.Size=V(PW,PH_,.014)*S*k_ f_:PivotTo(c*A(0,0,pi/2)*FRMID:Inverse()) end
for _,f_ in FR2 do local p=f_:FindFirstChild("Picture",true) f_:ScaleTo(f_:GetScale()*2.0*.96/(p.Size.Y/S)) for _,d in f_:GetDescendants() do if d.Name=="Plaque" then for _,x in d:GetDescendants() do if not x:IsA("SpecialMesh") then x:Destroy() end end d.Color=hx("a87b4f") d.Material=Enum.Material.Wood end end end FRMID=FR2[1]:GetPivot():ToObjectSpace(FR2[1]:FindFirstChild("Picture",true).CFrame)
local GLOW=Instance.new("Part") GLOW.Shape=Enum.PartType.Ball GLOW.Size=V(.34,.34,.34)*S GLOW.Anchored=true GLOW.CanCollide=false GLOW.CastShadow=false GLOW.Material=Enum.Material.Neon GLOW.Color=hx("ffe2a6") GLOW.Parent=set GLOW.CFrame=away local off4=OFF OFF=function() off4() GLOW.CFrame=away for _,q in {tripod,cat,bus,burger,plamp,dtable,bench,box,boxlid} do off(q) end for _,l in {PASTA,SEATS,FR2} do for _,q in l do off(q) end end for _,q in PH do q.p.CFrame=away q.p.Size=V(PW,PH_,.014)*S end for _,q in CU do q.p.CFrame=away q.p.Size=V(q.w,q.w/1.5,.014)*S end belt.CFrame=away end
local function holds(M_,c,d,w,only) for _,s in {1,-1} do if not only or only==s then put(M_,s,{c*V(s*d*((w or PW)/2+.06)*S,-.3*S,-.25*S),c:VectorToWorldSpace(V(-s*d*.35,.9,0)),c:VectorToWorldSpace(V(-s*d*.15,0,1)),1.4}) end end end
local function faceOf(M_,o) local f_=M_.Head:FindFirstChildOfClass("FaceControls") if f_ then for n,v in o do if n:match("^%u") then f_[n]=v end end end end
local ZERO={} for _,n in {"EyeClosed","LipCornerPuller","LipCornerDown","CheekPuff","OuterBrowRaiser","InnerBrowRaiser","BrowLowerer","EyeUpperLidRaiser","CheekRaiser","LipStretcher","UpperLipRaiser","NoseWrinkler"} do ZERO["Left"..n]=0 ZERO["Right"..n]=0 end for _,n in {"JawDrop","Pucker","LipsTogether","LipPresser","ChinRaiser","EyesLookLeft","EyesLookRight","EyesLookUp","EyesLookDown"} do ZERO[n]=0 end
local function act(M_,t,q,bl,look_,more) local o=table.clone(ZERO) for n,v in Mo.face(t,q,bl) do o[n]=v end if look_ then Mo.gaze(M_,look_*S,o) end for n,v in more or {} do o[n]=math.max(o[n] or 0,v) end faceOf(M_,o) end
local function eyes(M_) return M_.Head.Position/S end
local HEAD=.55 local function kh(t,q) local a,n=0,0 for i=-5,5 do local w=.5+.5*math.cos(i/5.5*pi) a+=w*k(t+i/10*HEAD-.08,q) n+=w end return a/n end
local st1=st local function st(M_,q) local w=Mo.wait(math.max(0,TT)+5,ID[M_]%17) q.roll=(q.roll or 0)+.022*w.weight q.lean=(q.lean or 0)+.018*w.lean q.turn=(q.turn or 0)+.06*w.turn q.tilt=(q.tilt or 0)+.035*w.tilt return st1(M_,q) end
local PX,PZ=-20,8 local function plaza() town_() FOC=V(PX,0,PZ) for _,l in LAMPS do if math.abs(l.x+16)<2 and math.abs(l.z-17)<2 then l.m:PivotTo(away) l.h.CFrame=away for _,q in l.g do q.h.CFrame=away end end end end local function late(t,t0,T,z,dir,x0) local u=(t-t0)/T if u<-.05 or u>1.1 then return end local a,b=PX-(x0 or 9)*dir,PX+(x0 or 9)*dir run(unc,a,z,b,z,u,t) put(unc,1,at(unc,1,.3,.5+.06*math.sin(t*15),1.3,0,.4,1,-1,0,0)) burger:PivotTo(C(unc.RightHand.Position+V(0,.12,0)*S)) act(unc,t,{0,"scared"},nil,nil,{JawDrop=.5}) end
local function trip(x,z,yaw) tripod:PivotTo(C(V(x,gy(x,z),z)*S)*A(0,yaw,0)) end
local LS=letter:GetScale() letter=letter:Clone() letter.Parent=set letter:ScaleTo(LS*1.6) for _,p in letter:GetDescendants() do if p:IsA("BasePart") and p.Color.R>.75 then p.Color=hx("dfa63c") elseif p:IsA("Decal") then p.Color3=hx("f0b64a") end end
local MAILS={} for i=1,5 do local l=letter:Clone() l.Parent=set l:ScaleTo(LS*.95) MAILS[i]=l end local off7=OFF OFF=function() off7() letter:PivotTo(away) for _,l in MAILS do l:PivotTo(away) end end local UPRIGHT=A(0,pi/2,0)
local WX0,WZ0,WY=-3.2,-39.03,5.0 local PANEL=Instance.new("Part") PANEL.Anchored=true PANEL.CanCollide=false PANEL.Size=V(24,14,.1)*S PANEL.Color=hx("d98a7c") PANEL.Material=Enum.Material.Concrete PANEL.Parent=workspace do local w for _,p in workspace:GetDescendants() do if p:IsA("BasePart") and p.Color.R>.7 and p.Color.G<.6 and p.Color.B<.6 and p.Parent and p.Parent.Name=="HF" then w=p end end if w then PANEL.Color=w.Color PANEL.Material=w.Material PANEL.MaterialVariant=w.MaterialVariant end end PANEL.CFrame=away local off5=OFF OFF=function() off5() PANEL.CFrame=away end -- a whole wall, over the one with the door
local function wall() home_() PANEL.CFrame=C(V(0,G_+7,-39.15)*S) for _,q in {chair,tab,cereal} do off(q) end FOC=V(WX0,0,-36) end local HOME=function(f_,t) local q={clock=10,sun=1.9,amb="a2968a",out="aaa294",top="2a1a04",tint="fff4e2",con=.1,sat=.16,rim={2.5,"ffe8c0",V(8,9,-30),V(WX0,4,-38)},key={.75,"fff2dc",V(WX0-2,7,-24),V(WX0,4,-38)},focus=f_,sharp=3,near=.1,far=.1} for n_,v in t or {} do q[n_]=v end return q end
local function four(x0) for i,n in {"ONE","CAT","MAY","FAM"} do framed(i,n,C(V(x0+(i-1)*2.85,WY+1.25,WZ0)*S)*A(0,0,({.01,-.015,.02,0})[i]),2.0) end end
local LINE=Instance.new("Part") LINE.Anchored=true LINE.CanCollide=false LINE.CastShadow=false LINE.Material=Enum.Material.Neon LINE.Color=hx("ffc81e") LINE.Size=V(.8,.034,.012)*S LINE.Parent=set LINE.CFrame=away local off6=OFF OFF=function() off6() LINE.CFrame=away end
local BX_,BZ_=-34,24 local function hug(M_,c) local k_=SCL[M_] or 1 box:PivotTo(c) boxlid:PivotTo(c) local z=box:GetExtentsSize()/S c=c*A(0,-pi/2,0) for _,s in {1,-1} do put(M_,s,{c*V(s*(z.Z/2+.02)*S,(s==1 and .16 or .3)*S,-.02*S),c:VectorToWorldSpace(V(-s*.35,-.1,-1)),c:VectorToWorldSpace(V(-s,0,0)),1.3}) end end
local BX90=A(0,pi/2,0) local function atChest(M_,dy) return M_.UpperTorso.CFrame*C(V(0,-.55+(dy or 0),-1.16)*S*(SCL[M_] or 1))*BX90 end
local function fight(T) plaza() local g=gy(PX,PZ) if PASS==1 then return end local r=SA.frame(math.clamp(T,0,8.99),{thief,nina,unc},Mo,nil,S,C(V(PX,g,PZ)*S)) wear() bench:PivotTo(C(V(PX-1.5,g,PZ-.55)*S)*A(0,pi,0)) box:PivotTo(r.box*C(0,-.26*S,0)) boxlid:PivotTo(r.lid*C(0,-.26*S,0)) burger:PivotTo(C(unc.RightHand.Position+V(0,.15,0)*S)) for i,M_ in {thief,nina,unc} do local o=table.clone(ZERO) for n,v in r.face[i] do o[n]=v end faceOf(M_,o) end local c,o=r.cam,V(PX,g,PZ) shot(c[1]+o,c[2]+o,c[3]) local x=T>5.2 and 7 or 2 MOOD=DAY({focus=V(PX+x,4,PZ-.5),sharp=5,near=.1,far=.12,key={1,"fff4e0",V(PX+x-6,8,PZ+10),V(PX+x,3.5,PZ)}}) return r end
LEN[82]=4.6 scene[82]=function(t) fight(t) end
local function burst(u,x,z,y0,g) local r=Random.new(5) for i=2,8 do local q=CU[i] local a,c,d=r:NextNumber(.85,1.15),r:NextNumber(.9,1.25),r:NextNumber(0,6) local far=({-3.1,2.9,-2.2,3.6,-1.6,2.1,-3.9})[i-1] local w=math.max(0,u-.03*i) local X=x+far*(1-math.exp(-w*2.6))+.3*math.sin(w*3*c+d)*math.min(1,w*2) local y=y0+2.6*a*math.min(w,.45)-math.max(0,w-.3)^1.25*2.5*c local ty=g+.04+.01*i local fl=y<=ty local e=C(V(X,math.max(y,ty),z+({1.3,.9,-1.2,1.1,-1.5,-1.0,-.8})[i-1])*S) if u>0 then q.p.CFrame=fl and e*A(0,d,0)*A(-pi/2,0,0) or e*A(.45*math.sin(w*3.1*c+d),.55*math.sin(w*2.3+d),.6*math.sin(w*2.7*c+d)) end end end
LEN[84]=3.85 scene[84]=function(t) local r=fight(5.14+t) if not r then return end for i=1,8 do CU[i].p.Size=V(CU[i].w,CU[i].w/1.5,.014)*S*(i==1 and 1.7 or 1.45) end burst(t-.1,PX+6.6,PZ-.9,7.0,gy(PX,PZ)) CU[1].p.CFrame=r.paper or away end
local function ground() local r=Random.new(4) for i=2,8 do CU[i].p.CFrame=C(V(PX+r:NextNumber(-3.6,3.6),gy(PX,PZ)+.02+.008*i,PZ+r:NextNumber(-2.4,-.9))*S)*A(0,r:NextNumber(0,6),0)*A(-pi/2,0,0) end end
for _,p in workspace:GetDescendants() do if p:IsA("BasePart") and (p.Size-V(3,1.2,3)).Magnitude<.05 and p.Color.R>.5 and p.Color.G>.5 and p.Color.B<.35 then p.Transparency=1 end end -- the yellow lamps of the houses look like balls floating beside a head
if workspace:FindFirstChild("Paint") and set:FindFirstChild("QDad") then (function()
local PO=C(V(420,0,-420)*S) local PT=workspace.Paint local WORLD,PR=PT.World,PT.Props local function wl(v) return PO*(v*S)/S end
local dad,twin,girl,swim,may,q1,q2,q3=who("QDad"),who("QTwin"),who("QGirl"),who("QSwim"),who("QMayor"),who("Q1"),who("Q2"),who("Q3")
for i_,M_ in {dad,twin,girl,swim,may,q1,q2,q3} do table.insert(CAST,M_) LEAD[M_]=true ID[M_]=(40+i_)*41 HT[M_]=3.192 for _,n in {"LeftHand","RightHand"} do Instance.new("SurfaceAppearance",M_[n]) end end SCL[girl]=.78 HT[girl]=3.192*.78
for i=92,100 do LEN[i]=1 end for i=101,124 do LEN[i]=3 end local function SC_(n,len,f) LEN[n]=len scene[n]=function(t) O=PO FOC=wl(V(0,0,-20)) f(t) end end
local ST={} do local r=Random.new(4) for i,q in {{-.45,.35,"e24a3b"},{.3,.1,"3f8fd6"},{-.1,-.35,"f1c232"},{.55,.5,"5cb85c"},{.1,.6,"e24a3b"},{-.6,-.2,"3f8fd6"},{.5,-.5,"f08a24"},{-.3,-.65,"5cb85c"},{.05,-.05,"ffffff"}} do local p=Instance.new("Part") p.Shape=Enum.PartType.Cylinder p.Size=V(.03,r:NextNumber(.14,.34),r:NextNumber(.14,.3))*S p.Color=hx(q[3]) p.Anchored=true p.CanCollide=false p.CastShadow=false p.Material=Enum.Material.SmoothPlastic p.Parent=set ST[i]={p=p,o=C(V(q[1],q[2],0)*S)} end end
local function part(shape,size,col,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CastShadow=false if shape then p.Shape=Enum.PartType[shape] end p.Size=size*S p.Color=hx(col) p.Material=mat or Enum.Material.SmoothPlastic p.CFrame=away p.Parent=set return p end
local BALL,USED={},0 for i=1,170 do BALL[i]=part("Ball",V(1,1,1),"ffffff") end
local function drop(pos,r,col) USED+=1 local b=BALL[USED] if not b then return end b.Size=V(r,r,r)*S b.Color=typeof(col)=="string" and hx(col) or col b.CFrame=C(pos*S) return b end -- absolute studs/S
local BAR,UB={},0 for i=1,260 do BAR[i]=part(nil,V(1,1,1),"ffffff") end
local function bar(a,b,w,col,thick) UB+=1 local p=BAR[UB] if not p or (a-b).Magnitude<.01 then return end p.Size=V(w,thick or .08,(a-b).Magnitude+w*.35)*S p.Color=typeof(col)=="string" and hx(col) or col p.CFrame=CFrame.lookAt((a+b)/2*S,b*S) end
local function splash(c,u,n,dir,col,speed,size,seed,g) if u<0 or u>1.4 then return end g=g or 13 local r=Random.new(seed or 1) for i=1,n do local a=V(r:NextNumber(-1,1),r:NextNumber(-.4,1),r:NextNumber(-1,1)) local v=(dir+a*.7)*speed*r:NextNumber(.35,1.1) local x=math.max(0,u-.015) local p=c+v*u-V(0,g*u*u/2,0) local w=v-V(0,g*u,0) local s_=(size or .3)*r:NextNumber(.35,1.1) local co=typeof(col)=="table" and col[i%#col+1] or col
  if p.Y>.06 then local d=w*math.min(.07,.02+u*.1) bar(wl(p-d),wl(p+d),s_*.7,co,s_*.45) if i%3==0 then drop(wl(p+d*1.6),s_*.5,co) end elseif u<1.2 then drop(wl(V(p.X,.02,p.Z)),s_*(1.2-u),co) end end end
local brush,brush2=PR.Brush,PR.Brush:Clone() brush2.Parent=PR local bucket,bull0,shark,ring,easel=PR.Bucket,PR.Bull,PR.Shark,PR.Ring,PR.Easel brush:ScaleTo(brush:GetScale()*1.25) brush2:ScaleTo(brush2:GetScale()*.8)
local BL,BL2=2.6*1.25,2.6*.8 local function hairs(q) local b for _,p in q:GetDescendants() do if p:IsA("BasePart") and (not b or p.Size.X*p.Size.Y>b.Size.X*b.Size.Y) then b=p end end return b end
local BR0 local HAIR={} for _,q in {brush,brush2} do local top,ty for _,p in q:GetDescendants() do if p:IsA("BasePart") then local y=q:GetPivot():PointToObjectSpace(p.Position).Y if not ty or y>ty then top,ty=p,y end end end HAIR[q]=top if top:IsA("UnionOperation") then top.UsePartColor=true end end
local WHITE=part("Cylinder",V(.1,1.1,1.1),"ffffff") -- the paint in the bucket
local function grip(M_,s,pos,axis,f,q,at_) axis=axis.Unit f=f or (pos-M_.UpperTorso.CFrame*M_.UpperTorso[(s==1 and "Right" or "Left").."ShoulderRigAttachment"].Position) f=(f-axis*f:Dot(axis)).Unit put(M_,s,{pos,f,f:Cross(axis)*-s,1.25}) local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame if q then local up=h.LookVector local x=h.UpVector q:PivotTo(CFrame.fromMatrix(h.Position-up*(at_ or .55)*S,x,up)) end return h end
local function ch(M_,x,y,z) return M_.UpperTorso.CFrame*(V(x,y,z)*S*(SCL[M_] or 1)) end local function cd(M_,x,y,z) return M_.UpperTorso.CFrame:VectorToWorldSpace(V(x,y,z)) end
local function tip(q) return q:GetPivot()*V(0,(q==brush and BL or BL2)*S,0) end
local function arc(M_,a,r,fw,cy) return ch(M_,math.cos(a)*r,math.sin(a)*r+(cy or .1),-(fw or .95)),cd(M_,math.cos(a),math.sin(a),-.55) end
local function paintArc(M_,a0,a1,u,keep,col,r,len,fw,w) for i=0,13 do local x0,x1=i/14,(i+1)/14 if x1<=u and u-x1<(keep or 9) then local h,d=arc(M_,a0+(a1-a0)*x0,r or 1.2,fw) local h2,d2=arc(M_,a0+(a1-a0)*x1,r or 1.2,fw) bar((h+d*len*S)/S,(h2+d2*len*S)/S,(w or .5)*(1-.35*math.abs(x0*2-1)),typeof(col)=="table" and col[i%#col+1] or col) end end end
local WP={} do local r=Random.new(3) for _,p in WORLD:GetDescendants() do if p:IsA("BasePart") then local q=PO:PointToObjectSpace(p.Position)/S local sky=p.Name=="Sky" or p.Name=="SkyStroke" or p.Name=="Sun" or p.Name=="Hill" local z=q.Z+r:NextNumber(-2,2) if sky then z=-34+math.clamp(q.Y/75,0,1)*30+r:NextNumber(-3,3) if p.Name=="Hill" then z=-52 end end
  table.insert(WP,{p=p,z=z,c=p.Color,m=p.Material,t=p.Transparency,tex=p:IsA("MeshPart") and p.TextureID or nil,keep=sky or p.Name=="Ground" or p.Name=="Edge",dec=(function() local o={} for _,d in p:GetChildren() do if d:IsA("Decal") then table.insert(o,d) end end return #o>0 and o or nil end)(),w=0,g=0}) if p:IsA("UnionOperation") then p.UsePartColor=true end end end end
local WNOW local function erase(front,gone) front=front or -200 gone=gone or 14 if WNOW==front then return end WNOW=front for _,q in WP do local w=math.clamp((front-q.z)/3.2,0,1) w=math.floor(w*8+.5)/8 local g=q.keep and 0 or math.clamp((front-q.z-gone)/6,0,1) g=math.floor(g*6+.5)/6
   if w~=q.w then q.w=w q.p.Color=q.c:Lerp(Color3.new(1,1,1),w) local on_=w>=.5 q.p.Material=(on_ and q.m~=Enum.Material.Neon) and Enum.Material.SmoothPlastic or q.m if q.tex then q.p.TextureID=on_ and "" or q.tex end if q.dec then for _,d in q.dec do d.Transparency=w end end end
   if g~=q.g then q.g=g q.p.Transparency=q.t+(1-q.t)*g end end end
local BULLS={} do local sets={1,1.55,2.5} for i,k_ in sets do local M_=i==1 and bull0 or bull0:Clone() M_.Parent=PR local L_=Instance.new("Model") L_.Name="Lines" L_.Parent=PR local hl=Instance.new("Highlight") hl.FillColor=hx("fffdf5") hl.FillTransparency=0 hl.OutlineColor=hx("2b2420") hl.OutlineTransparency=0 hl.DepthMode=Enum.HighlightDepthMode.Occluded hl.Adornee=L_ hl.Parent=L_ M_:ScaleTo(M_:GetScale()*k_)
  local base=M_:GetPivot() local head,hip for _,p in M_:GetDescendants() do if p:IsA("BasePart") then local q=base:PointToObjectSpace(p.Position) if p.Name=="Hip" then hip=q elseif p.Name=="Head" or p.Name=="Eyelid1" then if not head or q.Z>head.Z then head=q end end end end
  local yaw=math.atan2(head.X-hip.X,head.Z-hip.Z) local fix=A(0,-yaw,0) local U=S*k_*7.6/8.1 local B={m=M_,l=L_,k=k_,U=U,q={},hl=hl}
  for _,p in M_:GetDescendants() do if p:IsA("BasePart") then local c=fix*base:ToObjectSpace(p.CFrame) local v=c.Position/U local n=p.Name local g="body" if n:find("Thigh") or n:find("LowerLeg") or n:find("Foot") or (v.Y<1.5 and v.Z<-1.5) then g=v.X>0 and "HR" or "HL" elseif n:find("UpperArm") or n:find("LowerArm") or n:find("Hand") or n:find("Wrist") or (v.Y<2.0 and v.Z>-1.2 and v.Z<2) then g=v.X>0 and "FR" or "FL" elseif v.Z>1.55 then g="head" elseif n:find("Tail") then g="tail" end if p:IsA("UnionOperation") then p.UsePartColor=true end table.insert(B.q,{p=p,c=c,v=v,g=g,col=p.Color}) end end
  B.H=0 for _,q in B.q do B.H=math.max(B.H,q.v.Y) end BULLS[i]=B end end
local function bull(i,c,ph,o) o=o or {} local B=BULLS[i] local U=B.U local a=ph*2*pi local amp=o.amp or 1 local R=PO*C(c.Position*S)*c.Rotation*A(0,pi,0)*C(0,(.35*math.abs(math.sin(a/2+.4)))*amp*U*.8,0)*C(0,2*U,0)*A(.13*math.sin(a)*amp,0,0)*C(0,-2*U,0)
 local T={HR={V(.4,3.2,-2.5),.95*math.sin(a+.25)},HL={V(-.4,3.2,-2.5),.95*math.sin(a-.25)},FR={V(.4,3.2,.5),.95*math.sin(a+pi+.3)},FL={V(-.4,3.2,.5),.95*math.sin(a+pi-.3)},head={V(0,3.4,1.2),(o.low or .25)+.1*math.sin(a+1)},tail={V(0,4,-3.3),.5+.3*math.sin(a*.5+1)}}
 for _,q in B.q do local x=(q.v.Z+3.7)/7.6 local w=T[q.g] local cf=w and R*C(w[1]*U)*A(w[2]*(w==T.head and 1 or w==T.tail and 1 or amp),0,0)*C(-w[1]*U)*q.c or R*q.c local wh=o.hit and math.clamp((o.hit*1.5-(1-x))/.25,0,1) or 0
  if 1-x>(o.seen or 1) or wh>=1 then q.p.CFrame=away else q.p.CFrame=cf local line=1-x>(o.draw or 1) and wh==0 local par=line and B.l or B.m if q.p.Parent~=par then q.p.Parent=par end q.p.Color=q.col:Lerp(Color3.new(1,1,1),wh) q.p.Material=wh>0 and Enum.Material.Neon or Enum.Material.SmoothPlastic end end end
local function lineF(g,x0,y0,x1,y1,w,col) local f_=Instance.new("Frame",g) f_.BorderSizePixel=0 f_.BackgroundColor3=hx(col) f_.AnchorPoint=Vector2.new(.5,.5) f_.Position=UDim2.fromOffset((x0+x1)/2,(y0+y1)/2) f_.Size=UDim2.fromOffset(math.sqrt((x1-x0)^2+(y1-y0)^2)+w,w) f_.Rotation=math.deg(math.atan2(y1-y0,x1-x0)) local c=Instance.new("UICorner",f_) c.CornerRadius=UDim.new(1,0) return f_ end
local function ringF(g,x,y,r,w,col,fill) local f_=Instance.new("Frame",g) f_.BorderSizePixel=0 f_.AnchorPoint=Vector2.new(.5,.5) f_.Position=UDim2.fromOffset(x,y) f_.Size=UDim2.fromOffset(r*2,r*2) f_.BackgroundTransparency=fill and 0 or 1 f_.BackgroundColor3=hx(fill or "ffffff") Instance.new("UICorner",f_).CornerRadius=UDim.new(1,0) local s_=Instance.new("UIStroke",f_) s_.Thickness=w s_.Color=hx(col) end
local function kid(g,x,y,k_,who_) local function L_(a,b,c_,d,w,col) lineF(g,x+a*k_,y+b*k_,x+c_*k_,y+d*k_,w*k_,col) end local j=who_=="dad" local c1=j and "3b3b46" or "d8392f" local c2=j and "2f6fb5" or "3c78d0"
 ringF(g,x,y-52*k_,20*k_,6*k_,j and "3a3a3a" or "8a4a20") L_(-7,-55,-7,-54,5,"222222") L_(8,-56,8,-54,5,"222222") L_(-9,-44,0,-40,4,"222222") L_(0,-40,9,-45,4,"222222") if j then for i=-3,3 do L_(i*5,-36,i*5+(i%2)*2,-26,5,"5a3a22") end L_(-17,-68,17,-69,9,"3a3a3a") else L_(16,-64,30,-50,7,"c0562a") L_(18,-62,33,-58,6,"c0562a") end
 L_(0,-30,1,10,j and 24 or 20,c1) L_(-4,12,-13,45,9,c2) L_(6,12,13,46,9,c2) L_(j and 8 or 6,-18,j and 34 or 36,-4,8,c1) L_(-6,-18,-36,-2,8,c1) end
local function paper(w,h,cw,ch_,col) local p=part(nil,V(w,h,.02),col or "fbf7ec") local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Back g.CanvasSize=Vector2.new(cw,ch_) g.LightInfluence=.8 g.ResetOnSpawn=false g.Adornee=p g.Parent=PGUI return p,g end
local SHEET,SG=paper(1.15,.9,460,360) kid(SG,130,205,2,"girl") lineF(SG,300,330,430,324,7,"5cb85c") lineF(SG,20,332,240,328,7,"5cb85c") ringF(SG,400,60,26,7,"f1b91e","f9d84a")
local function sheet(c) SHEET.CFrame=c end local function sheetIn(M_,s,c) sheet(c) for _,q in s==0 and {1,-1} or {s} do put(M_,q,{c*V(q*(s==0 and .6 or 0)*S,(s==0 and -.12 or -.5)*S,-.16*S),c:VectorToWorldSpace(V(s==0 and -q*.4 or 0,.9,0)),c:VectorToWorldSpace(V(s==0 and -q*.15 or 0,0,1)),1.3}) end end
local PUD={} for i=1,5 do PUD[i]=part('Cylinder',V(.04,1,1),'ffffff') end local function puddle(x,z,r) if r<=.02 then return end for i,q in {{0,0,1},{.8,.3,.6},{-.7,.35,.55},{.2,.8,.5},{1.3,-.1,.3}} do PUD[i].Size=V(.04,2*r*q[3],2*r*q[3]*.8)*S PUD[i].CFrame=PO*C(V(x+q[1]*r,.05,z+q[2]*r)*S)*A(0,0,pi/2) end end
local REAL={dad,girl,brush,bucket,SHEET,WHITE,swim,ring,may,q1,q2,q3} local masked=false
local function mask() if masked or not RS:GetAttribute("mask") then return end masked=true local M_=hx("ff00ff") local function f_(p) if p:IsA("BasePart") then p.Color=M_ p.Material=Enum.Material.Neon if p:IsA("MeshPart") then p.TextureID="" end elseif p:IsA("SpecialMesh") then p.TextureId="" p.VertexColor=V(1,0,1) elseif p:IsA("Decal") or p:IsA("SurfaceAppearance") or p:IsA("Shirt") or p:IsA("Pants") or p:IsA("ShirtGraphic") then p:Destroy() end end
 for _,q in REAL do f_(q) for _,p in q:GetDescendants() do f_(p) end end for _,q in ST do q.p.Transparency=1 end SG.Enabled=false end
local offP=OFF OFF=function() offP() mask() USED=0 UB=0 for _,b in BALL do b.CFrame=away end for _,b in BAR do b.CFrame=away end for _,q in {brush,brush2,bucket,shark,ring,easel} do q:PivotTo(away) end for _,B in BULLS do for _,q in B.q do q.p.CFrame=away end end SHEET.CFrame=away for _,p in PUD do p.CFrame=away end WHITE.CFrame=away for _,q in ST do q.p.CFrame=away end end
local function stains() local c=dad.UpperTorso.CFrame if c.Y<-500 then return end for _,q in ST do q.p.CFrame=c*C(0,0,-.5*dad.UpperTorso.Size.Z-.01*S)*q.o*A(0,pi/2,0) end end
local function buck(x,y,z,rot) local c=PO*C(V(x,y,z)*S)*(rot or C()) bucket:PivotTo(c) WHITE.CFrame=c*C(0,1.22*S,0)*A(0,0,pi/2) end
local function PM(f_,e,t) local q={clock=13.2,sun=1.9,amb="a7a9b6",out="aeb0bd",top="2a1a06",tint="fff9ee",con=.1,sat=.22,rim={2.2,"ffe9c0",wl(f_+V(7,8,-8)),wl(f_)},key={1,"fff4e0",wl(e or f_+V(-4,5,9)),wl(f_)},focus=wl(f_),sharp=7,near=.05,far=.07,haze={.03,0,"cfe2f0","ffe9c8"}} for n_,v in t or {} do q[n_]=v end MOOD=DAY(q) end
local function P1(M_,x,z,yaw,q) q=q or {} q.x,q.z,q.yaw,q.g=x,z,yaw,q.g or 0 st(M_,q) end
local function kk(t,...) return k(t,{...}) end local BROWN={"6a3909","7d4a16","5a2f08","8a5a26"}
local DX,DZ,TX_,TZ_=2,-18,-3,-39 -- where dad stands and where the painted one stands
local function guard(x,z,yaw,t,a,o) o=o or {} local lo_=o.low or .35 P1(dad,x,z,yaw,{y=-lo_,lean=.14+(o.lean or 0),twist=o.twist,pitch=.05+(o.pitch or 0),turn=o.turn,tilt=o.tilt,roll=o.roll}) local f_={} for s=-1,1,2 do f_[s]={x=x+math.cos(yaw)*s*.85-math.sin(yaw)*(-s*.35),y=0,z=z-math.sin(yaw)*s*.85-math.cos(yaw)*(-s*.35),yaw=yaw-s*.35} end body(dad,{x=x,z=z,y=-lo_,g=0,yaw=yaw,lean=.14+(o.lean or 0),twist=o.twist,pitch=.05+(o.pitch or 0),turn=o.turn,tilt=o.tilt,roll=o.roll,feet=f_}) local h,d=arc(dad,a,o.r or 1.25,o.fw or .8) grip(dad,1,h,d,nil,brush) HAIR[brush].Color=Color3.new(1,1,1) end
local function twinAt(t,x,z,yaw,q) P1(twin,x,z,yaw,q) end
SC_(115,6.5,function(t) erase() 
 if t<1.45 then -- A. he paints it: two long strokes and it is there, the front finished, the back only lines
  local u1,u2=ease((t-.12)/.3),ease((t-.55)/.34) local a=t<.5 and -.35+2.9*u1 or 2.55-2.75*u2 twinAt(t,TX_,TZ_,pi,{lean=.05,twist=kk(t,0,-.25,.12,-.3,.42,.35,.55,.4,.9,-.3,1.4,-.25),turn=kk(t,0,0,.5,-.15,1,.1),pitch=-.02,tilt=.05}) local h,d=arc(twin,a,1.25,.95) grip(twin,1,h,d,nil,brush2) put(twin,-1,hip(twin,-1)) HAIR[brush2].Color=hx("6a3909") act(twin,t,{0,"calm"},{.95},wl(V(DX,4,DZ)))
  paintArc(twin,-.35,2.55,u1,9,BROWN,1.25,1.9,.95,.6) paintArc(twin,2.55,-.2,t>.5 and u2 or 0,9,BROWN,1.25,1.5,1.15,.5)
  local sn=ease((t-.5)/.6) bull(1,C(TX_+3.5,0,TZ_+1.2)*A(0,pi+.75,0),t*.3,{amp=.12,seen=sn*1.05,draw=.52,low=.1}) shot(V(TX_+1.9,4.2,TZ_+15),V(TX_+1.9,3.5,TZ_),kk(t,0,7.0,1.45,8.8)) PM(V(TX_+1,3,TZ_+1))
 elseif t<2.75 then -- B. over his shoulder: it comes, he waits, one touch
  local u=t-1.45 local hit=.82 local z=kk(u,0,-36,hit,DZ-4.6,1.3,DZ-3.4) twinAt(t,TX_-2,TZ_-4,pi,{lean=.03}) rest(twin,1) rest(twin,-1) act(twin,t,{0,"calm"}) local sw=ease((u-hit+.13)/.17) bull(1,C(DX+2.2,0,z)*A(0,pi,0),u*2.1,{draw=.52,low=.45,hit=u>hit and (u-hit)/.3 or nil})
  guard(DX,DZ,0,t,-.55+3.1*sw-.25*ease((u-.1)/.4)*(1-sw),{twist=-.45+1.05*sw,low=.35+.25*ease((u-.2)/.4),lean=.1*sw}) hd(dad,-1,t,{0,{1.35,-.4,-.7}}) act(dad,t,{0,"stern"}) paintArc(dad,-.8,2.3,sw,.0+(u>hit+.35 and 0 or 9),"ffffff",1.25,2.5,.8,.9) splash(V(DX+1.8,2.6,DZ-3),u-hit,60,V(0,.5,-.3),"ffffff",7,.5,3)
  shot(V(DX+4.6,4.2,DZ+9.5),V(DX+1.2,3.0,DZ-5),8.8+kk(u,0,0,1.3,-.6)) PM(V(DX,3,DZ-3),V(DX+3,7,DZ+8),{sharp=14})
 elseif t<3.2 then -- C. he does not even blink: the same stroke again
  local u=t-2.75 local w=ease((u-.05)/.24) twinAt(t,TX_,TZ_,pi,{lean=.06,twist=-.3+.65*w,pitch=.0}) local h,d=arc(twin,-.3+2.8*w,1.25,.95) grip(twin,1,h,d,nil,brush2) put(twin,-1,hip(twin,-1)) act(twin,t,{0,"calm"}) paintArc(twin,-.3,2.5,w,9,BROWN,1.25,1.9,.95,.8) HAIR[brush2].Color=hx("6a3909") shot(V(TX_-.6,4.3,TZ_+9),V(TX_,3.9,TZ_),4.3) PM(V(TX_,4,TZ_))
 elseif t<4.35 then -- D. bigger, from the side: he goes under the horns and wipes it from below
  local u=t-3.2 local hit=.72 local x=kk(u,0,-19,hit,DX-6.4,1.15,DX-4.6) bull(2,C(x,0,DZ-1.1)*A(0,-pi/2,0),u*2.0,{draw=.6,low=.5,hit=u>hit and (u-hit)/.34 or nil}) local dn=kk(u,.25,0,.6,1,.95,.55) local sw=ease((u-hit+.12)/.2)
  guard(DX+.9*ease((u-.45)/.4)*0,DZ,pi/2,t,-1.0+2.75*sw,{low=.35+.75*dn,twist=-.35+.5*sw,lean=.28*dn,pitch=.25*dn,r=1.3}) hd(dad,-1,t,{0,{1.5,-.1,-.3}}) act(dad,t,{0,"effort"}) paintArc(dad,-1.1,1.6,sw,u>hit+.3 and 0 or 9,"ffffff",1.3,2.5,.8,1) splash(V(DX-3.4,3.6,DZ-.6),u-hit,80,V(-.3,.7,.3),"ffffff",8,.6,5)
  shot(V(DX-3.6,3.3,DZ+15),V(DX-3.6,3.5,DZ),10.8) PM(V(DX-2,3,DZ))
 else -- E. the third one: from the ground, as high as the roofs
  local u=t-4.35 local tz=-34 if u<.42 then local w=ease(u/.3) twinAt(t,TX_,TZ_,pi,{lean=.0,twist=.3-.7*w,pitch=.05}) local h,d=arc(twin,2.6-2.9*w,1.3,.95) grip(twin,1,h,d,nil,brush2) put(twin,-1,hip(twin,-1)) act(twin,t,{0,"calm"}) HAIR[brush2].Color=hx("6a3909") paintArc(twin,2.6,-.3,w,9,BROWN,1.3,2.1,.95,1.1) shot(V(TX_+.8,3.2,TZ_+8),V(TX_,4.1,TZ_),4.6) PM(V(TX_,4,TZ_))
  else local v=u-.42 bull(3,C(DX+2.2,0,-35+2.6*v)*A(0,pi,0),.25+.35*v,{amp=.25,draw=.66,low=kk(v,0,-.25,.6,-.35,1.2,.3,1.7,.55),seen=1}) guard(DX,DZ,0,t,-.5+.15*math.sin(v*3),{low=.3,twist=-.3,pitch=kk(v,0,.1,.7,.35,1.7,.25)}) hd(dad,-1,t,{0,{1.3,-.5,-.6}}) act(dad,t,{0,"scared"}) local z_=kk(v,0,0,1.73,1) shot(V(DX+.2,1.3,DZ+9-.8*z_),V(DX+1.3,5.6,DZ-8),10.5) PM(V(DX,4,DZ-5),V(DX+4,5,DZ+9),{sharp=20}) end end stains() end)
SC_(116,4.6,function(t) erase() local hitT=2.75
 if t<1.15 then local u=t/1.15 local z=kk(t,0,DZ+1,1.15,DZ-5.5) O=PO local zz=z bull(3,C(DX-.5,0,kk(t,0,-44,1.15,-36))*A(0,pi,0),t*1.3,{draw=.66,low=.5}) run(dad,DX,DZ+4,DX,DZ-9,(DZ+4-zz)/13,t) end
 if t<1.15 then local h=ch(dad,1.25,.75,.55) grip(dad,1,h,cd(dad,.25,.8,.75),nil,brush) HAIR[brush].Color=Color3.new(1,1,1) hd(dad,-1,0,{0,{1.1,.2,-1.1}}) act(dad,t,{0,"effort"}) shot(V(DX+5.5,1.8,DZ+6),V(DX-.6,4.6,-30),12.5) PM(V(DX,4,DZ-5),V(DX+4,5,DZ+9),{sharp=20})
 elseif t<2.45 then local u=t-1.15 local d=kk(u,.15,0,.6,1) guard(DX,DZ-6,0,t,1.25,{low=.25,twist=-.35+.15*d,turn=.12*d,pitch=.06*d,lean=-.1*d}) hd(dad,-1,t,{0,{1.1,.2,-1.1},.3,{1.2,-.3,-.8}}) act(dad,u,{0,"effort",.35,"shock",.8,"sorry"},{.34},wl(V(DX,9,-48))) 
  if u<.62 then shot(V(DX-1.3,4.5,DZ-14),V(DX+.05,4.25,DZ-6),3.1-.5*u) PM(V(DX,4.3,DZ-6),V(DX-4,6,DZ-15)) else for _,q_ in dad:GetDescendants() do if q_:IsA('BasePart') then q_.CFrame=away end end brush:PivotTo(away) dad.UpperTorso.CFrame=away bull(3,C(3+7.5,0,-33+1.5*u)*A(0,pi,0),u*1.2,{draw=.66,low=.4}) shot(V(3.6,2.2,DZ-4-1.2*(u-.62)),V(3,10.5,-44),22-2.5*(u-.62)) PM(V(3,8,-44),V(3,9,-25),{sharp=30}) end
 else local u=t-2.45 local h=.32 local z=kk(u,0,DZ-13,h,DZ-9.6,.8,DZ-7.5,2.2,DZ-6.5) bull(3,C(DX,0,z)*A(0,pi,0),u*1.5+.2,{draw=.66,low=kk(u,0,.65,h,.55,h+.2,-.15,1,.1),amp=kk(u,0,1,.6,1,1.2,.2)})
  if u<h then guard(DX,DZ-4,0,t,1.2,{low=.2,lean=-.12}) hd(dad,-1,t,{0,{1.3,.1,-1}}) act(dad,t,{0,"shock"}) else local v=u-h local L_=.62 local f_=math.min(1,v/L_) local zz=DZ-4+7.5*(1-(1-f_)^1.5)+1.2*ease((v-L_)/.45) local y=3.2*4*f_*(1-f_)*.55 local tip_=f_<1 and -1.1*ease(f_*1.5) or -1.5 -- he flies backwards and slides on his back
     body(dad,{x=DX,z=zz,y=f_<1 and y+.0-2.35*ease((f_-.45)/.55) or -2.6,g=0,yaw=0,tip=tip_,lean=f_<1 and .5 or .12,pitch=f_<1 and .5 or .25,tilt=.15,turn=v>.9 and -.35 or 0,feet={[1]={x=DX+.5,z=zz-2.6-.3*f_,y=f_<1 and y+1.3*(1-f_)+.2 or .1,yaw=0},[-1]={x=DX-.55,z=zz-2.3,y=f_<1 and y+1.0*(1-f_)+.5 or .45,yaw=.15}}}) hd(dad,1,t,{0,{1.9,.2,-.2}}) hd(dad,-1,t,{0,{1.9,.4,-.3}}) act(dad,t,{0,"oof",3.5,"sorry"},{3.3}) 
     local b=math.min(1,v/.8) local bx=C(V(DX+1.5+2.3*b,.1+6*b*(1-b)+.06,DZ+.5*b)*S)*A(v<.8 and v*9 or 7.2,0,1.45) brush:PivotTo(PO*bx) end
  splash(V(DX,3,DZ-4),u-h,34,V(0,.6,.9),BROWN,6,.35,7) local r=ease((u-h)/1.3) buck(DX-2.2-1.7*r,.58,DZ+1+1.0*r,A(0,.4,0)*A(0,0,pi/2*(u<h and 0 or 1))*A(0,-4*r,0)) if u<h then buck(DX-2.2,0,DZ+1) end
  puddle(DX-3.4,DZ+2.2,1.5*ease((u-h-.2)/1.4))
  shot(V(DX+3.2,2.3+.1*math.sin(u*50)*math.exp(-math.max(0,u-h)*6)*(u>h and 1 or 0),DZ+10),V(DX-.3,2.9,DZ-2),9.6) PM(V(DX,2,DZ+2),V(DX+4,6,DZ+10),{sharp=14}) end stains() end)
local FX,FZ,GX,GZ=DX,DZ+4.7,-7.5,-15.5 local BKX,BKZ=DX-3.9,DZ+2
local function crouchGirl(t,o) o=o or {} P1(girl,GX,GZ,-pi/2-.25,{lean=.06+.02*math.sin(t*6),pitch=o.pitch or .1,turn=o.turn or 0,tilt=o.tilt or .1,y=-.1}) end
SC_(117,2.6,function(t) erase() local up=ease((t-.25)/.7) crouchGirl(t,{pitch=kk(t,0,-.2,.5,-.1,1.1,.16),tilt=kk(t,0,0,1.1,.14,2.6,.08)}) local c=girl.UpperTorso.CFrame*C(V(.02*math.sin(t*19)*(1-up*.5),-.85+.7*up,-1.05)*S*.78)*A(-.25+.2*up,pi,.03*math.sin(t*17)) sheetIn(girl,0,c) act(girl,t,{0,"scared",1.15,"sorry"},{.9,1.95},wl(V(FX,1.6,FZ)),{JawDrop=kk(t,1.35,0,1.45,.35,1.6,.1,1.75,.3,1.95,0)})
 local z=kk(t,0,0,2.6,1) shot(V(GX+8.5-1.2*z,1.5,GZ+2.3),V(GX,2.55,GZ),4.6-.7*z) PM(V(GX,2.6,GZ),V(GX+6,6,GZ+6),{sharp=3.5,far=.14}) stains() end)
local function kneel(t,q) local x,z=FX-.4,FZ-.6 body(dad,{x=x,z=z,y=-1.45+(q.y or 0),g=0,yaw=0,lean=q.lean,twist=q.twist,pitch=q.pitch,turn=q.turn,tilt=q.tilt,feet={[1]={x=x+.55,z=z-1.15,y=0,yaw=-.1},[-1]={x=x-.5,z=z+1.5,y=.05,yaw=0}}}) end
SC_(118,5.6,function(t) erase() bull(3,C(DX+2.5,0,DZ-14)*A(0,pi,0),.1+t*.05,{draw=.66,low=.2+.1*math.sin(t*2),amp=.15}) twinAt(t,TX_,TZ_,pi,{lean=.03}) rest(twin,-1) grip(twin,1,ch(twin,1.3,-.6,-.75),cd(twin,.1,.5,-1),nil,brush2) act(twin,t,{0,"calm"})
 local function him(tt) kneel(t,{lean=kk(tt,0,.55,.8,.3,2.6,.22),pitch=kk(tt,0,-.25,.7,.12,1.3,.16,1.9,.0),turn=kh(tt,{0,-.1,.9,-.18,1.35,-.15,1.95,.62,3,.6}),tilt=kk(tt,0,.1,1.3,.02,2.0,-.08)}) hd(dad,1,t,{0,{1.05,-1.0,-.55}}) hd(dad,-1,t,{0,{1.15,-.95,-.5}}) act(dad,tt,{0,"dizzy",.7,"sorry",2.45,"calm"},{.62,1.5,2.4},wl(tt<1.45 and V(3,10,-50) or V(GX,2.4,GZ)),{JawDrop=kk(tt,2.75,0,2.85,.4,3.0,.15,3.1,.0),Pucker=kk(tt,2.7,0,2.8,.7,2.95,.2,3.1,0),LeftBrowLowerer=kk(tt,2.4,0,2.7,.7),RightBrowLowerer=kk(tt,2.4,0,2.7,.7)}) end
 if t<3.3 then him(t) buck(BKX,.58,BKZ,A(0,.4,0)*A(0,0,pi/2)) puddle(BKX-.5,BKZ+.9,1.5) local h=dad.Head.Position local e=PO:PointToObjectSpace(h)/S local z=ease((t-2.15)/.25) local w=ease((t-2.9)/.35)
  shot(V(e.X-1.6-.6*z,e.Y-.5+.35*z,e.Z-8),V(e.X+.02,e.Y-.25+.3*z,e.Z),3.9-.3*ease(t/2)-1.7*z) PM(V(e.X,e.Y,e.Z),V(e.X-3,e.Y+1.5,e.Z-7),{sharp=2.2,far=.16,key={.9+2.6*w,"ffffff",wl(V(e.X-2,e.Y+.3,e.Z-6)),wl(e)}})
 elseif t<4.25 then local u=t-3.3 -- the whole brush into the white
  kneel(t,{lean=.75,twist=-.25,pitch=-.35,turn=.25}) buck(BKX,0,BKZ) puddle(BKX-.4,BKZ+.9,1.5) local d=kk(u,0,0,.1,-.08,.24,1,.95,.97) local p=V(BKX+.1,4.2-1.75*d,BKZ+.05) local a=PO:VectorToWorldSpace(V(.05,-1,.03)) brush:PivotTo(CFrame.fromMatrix(PO*(p*S),PO:VectorToWorldSpace(V(1,0,0)),a)) grip(dad,1,PO*((p-V(0,.6,0))*S),a,PO:VectorToWorldSpace(V(-.8,0,-.5)),nil) hd(dad,-1,t,{0,{1.1,-.9,-.6}}) splash(V(BKX,1.35,BKZ),u-.2,46,V(0,1,0),"ffffff",5,.26,9,15)
  shot(V(BKX-3.2,3.6,BKZ-6.5),V(BKX,1.45,BKZ),3.5) PM(V(BKX,1.5,BKZ),V(BKX-3,5,BKZ-5),{sharp=2.5})
 else local u=t-4.25 local r=ease((u+.05)/.42) guard(FX-.2,FZ-1,0,t,-.95+.1*(1-r),{low=.35+.9*(1-r)+.12*ease((u-.5)/.5),twist=-.55,lean=.2*(1-r),turn=.45,pitch=-.05,r=1.3}) hd(dad,-1,t,{0,{1.15,-.1,-1.05}}) act(dad,t,{0,"stern"},nil,wl(V(TX_,4,TZ_))) local p=PO:PointToObjectSpace(tip(brush))/S for i=1,4 do local v=(u*1.3+i*.25)%1 drop(wl(p+V(.1*i-.2,-.2-3*v*v,0)),.13,"ffffff") end
  shot(V(FX-3.6,1.1,FZ-9+.5*u),V(FX-.1,3.1,FZ-1),7.6) PM(V(FX,3,FZ-1),V(FX-4,5,FZ-9),{sharp=5}) end stains() end)
local function wideShot(z) shot(V(FX-2.2,2.2,FZ+8.6-.5*z),V(FX-.9,5.0,DZ-12),10.8) PM(V(FX,4,DZ-8),V(FX-4,6,FZ+9),{sharp=30,far=.03}) end
local function after(t) guard(FX-.2,FZ-1,0,t,2.35,{low=.55,twist=.55,lean=.22,turn=-.25,pitch=-.1,r=1.35}) hd(dad,-1,t,{0,{1.55,-.3,.5}}) act(dad,t,{0,"stern"}) end
local function foe(fr,o) bull(3,C(DX+2.6,0,DZ-9.5)*A(0,pi,0),.38,{draw=.66,low=.45,amp=.9}) end
SC_(119,4.3,function(t) erase() if t<1.75 then guard(FX-.2,FZ-1,0,0,-.95,{low=.47,twist=-.55,turn=.45,pitch=-.05,r=1.3}) hd(dad,-1,0,{0,{1.15,-.1,-1.05}}) act(dad,0,{0,"stern"}) local p=PO:PointToObjectSpace(tip(brush))/S local f_=ease(t/.55) local v=math.max(0,t-.55) local y=p.Y-.12-.25*f_-1.15*v*v drop(wl(V(p.X+.02,y,p.Z)),.16+.08*f_,"ffffff") if v<.12 then bar(wl(V(p.X+.02,p.Y-.05,p.Z)),wl(V(p.X+.02,y,p.Z)),.1*(1-v*6),"ffffff") end
   twinAt(0,TX_,TZ_,pi,{lean=.03}) grip(twin,1,ch(twin,1.3,-.6,-.75),cd(twin,.1,.5,-1),nil,brush2) bull(3,C(DX+2.6,0,DZ-14+2.5*t/1.75)*A(0,pi,0),.1+.16*t,{draw=.66,low=.45,amp=.9})
   shot(V(p.X-.9,p.Y-.35-.25*v,p.Z+6),V(p.X-.25,p.Y-.45-.35*v,p.Z),2.5) PM(p,p+V(-3,3,5),{sharp=1.2,far=.35})
  else local u=t-1.75 foe() twinAt(0,TX_,TZ_,pi,{lean=.03}) grip(twin,1,ch(twin,1.3,-.6,-.75),cd(twin,.1,.5,-1),nil,brush2) put(twin,-1,hip(twin,-1)) act(twin,0,{0,"calm"}) if u<.3 then local w=u<.13 and 0 or ease((u-.13)/.15) guard(FX-.2,FZ-1,0,0,-.95+3.3*w,{low=.5+.1*w,twist=-.6+1.15*w,lean=.22*w,turn=.45-.7*w,pitch=-.05,r=1.35}) hd(dad,-1,0,{0,{1.15+.4*w,-.1-.2*w,-1.05+1.55*w}}) act(dad,0,{0,"stern"}) else after(0) end wideShot(0) end stains() end)
local TOUCH=3.42 SC_(120,5.0,function(t) erase() if t<2.75 then local o=ease((t-1.95)/.3) twinAt(t,TX_,TZ_,pi,{lean=.03,pitch=kk(t,0,0,.35,-.02,.85,-.34,1.9,-.36,2.6,-.2),turn=kh(t,{0,0,.9,-.28,1.9,-.28,2.6,-.1}),tilt=kk(t,0,0,1,.1,2.6,-.06)}) local lift=kk(t,.1,0,.8,1) local p=ch(twin,1.0,-.75+.75*lift,-1.0-.1*lift) if o<=0 then grip(twin,1,p,cd(twin,-.9*lift,.45,-.9+.6*lift),cd(twin,.15,.55,-.6),brush2) BR0=brush2:GetPivot() else put(twin,1,mix({p,cd(twin,.15,.55,-.6),cd(twin,0,.6,.8),1.2},{p+V(0,-.1*S,0),cd(twin,.2,.25,-1),cd(twin,0,1,.15),1.1},o)) local v=math.max(0,t-2.05) brush2:PivotTo((BR0 or brush2:GetPivot())*A(v*1.5,0,0)+V(0,-8*v*v*S,0)) end rest(twin,-1) act(twin,t,{0,"calm",.9,"puzzled",2.0,"tender"},{.8,1.85},t<.35 and wl(V(FX,3,FZ)) or twin.RightHand.Position/S,t>1.9 and {LeftEyeClosed=.35,RightEyeClosed=.35} or nil)
   local z=kk(t,0,0,2.7,1) shot(V(TX_-1.6,4.4,TZ_+9),V(TX_+.15,3.95,TZ_),4.3-.5*z) PM(V(TX_,4,TZ_),V(TX_-4,6,TZ_+8),{sharp=3})
  else local u=t-2.75 foe() after(0) twinAt(0,TX_,TZ_,pi,{lean=.05,pitch=-.15}) rest(twin,1) rest(twin,-1) act(twin,0,{0,"tender"}) local v=math.min(1,u/(TOUCH-2.75)) brush2:PivotTo(PO*C(V(TX_+1.5,.12+4*(1-v*v),TZ_+1.3)*S)*A(v<1 and v*4 or pi/2,.4,0)) wideShot(0) end stains() end)
local function carry(t) local b=PO:ToObjectSpace(dad.UpperTorso.CFrame) local f=b.LookVector local y=math.atan2(-f.X,-f.Z) local r=b.RightVector local p=b.Position/S+f*.98-r*.1 local fx,fz=f.X,f.Z local gy_=p.Y-2.0 body(girl,{x=p.X,z=p.Z,y=gy_-2.49+2.05,g=0,yaw=y+pi,lean=.12,pitch=-.05,turn=.35,tilt=.18,feet={[1]={x=p.X-r.X*.75-fx*.1,z=p.Z-r.Z*.75-fz*.1,y=gy_-.95+.14*math.sin(t*13),yaw=y+pi},[-1]={x=p.X+r.X*.75-fx*.1,z=p.Z+r.Z*.75-fz*.1,y=gy_-.95-.14*math.sin(t*13),yaw=y+pi}}}) 
 local T=dad.UpperTorso.CFrame for s=-1,1,2 do put(girl,s,{T*(V(-s*.55,.55,.62)*S),T:VectorToWorldSpace(V(s*.8,-.1,.5)),T:VectorToWorldSpace(V(0,0,-1)),1.3}) put(dad,s,{T*(V(s*.12,(s==1 and -.75 or -.1),-1.62)*S),T:VectorToWorldSpace(V(-s*1,.1,-.15)),T:VectorToWorldSpace(V(0,0,1)),1.3}) end local h=girl.RightHand.CFrame sheet(CFrame.fromMatrix(h.Position+V(0,-.42*S,0),T.RightVector,V(0,1,0))*A(.25*math.sin(t*15),0,.15*math.sin(t*11))) end
SC_(121,6.2,function(t)
 if t<1.25 then erase(-62+14*t) local u=t local go=ease(u/.62) local x0,z0,x1,z1=FX-3,FZ-1,GX+1.35,GZ+.3 local lift=ease((u-.72)/.4) local yw=math.atan2(-(x1-x0),-(z1-z0)) if u<.55 then run(dad,x0,z0,x1,z1,go,t) hd(dad,1,0,{0,{1.1,-.1,-1.2}}) hd(dad,-1,0,{0,{1.1,.1,-1.2}}) crouchGirl(t,{pitch=.15}) for s=-1,1,2 do hd(girl,s,t,{0,{1.1,.1,-.9}}) end sheet(girl.RightHand.CFrame*C(0,-.3*S,-.2*S)) else local d=kk(u,.55,.2,.74,1,1.1,0) P1(dad,x1,z1,yw+lift*1.0,{y=-1.15*d,lean=.45*d,pitch=.1*d}) if lift<=0 then crouchGirl(t,{pitch=.15}) for s=-1,1,2 do hd(girl,s,t,{0,{1.1,.3,-1.1}}) put(dad,s,{girl.UpperTorso.CFrame*(V(-s*.85,-.1,-.1)*S),girl.UpperTorso.CFrame:VectorToWorldSpace(V(0,.1,1)),girl.UpperTorso.CFrame:VectorToWorldSpace(V(s,0,0)),1.3}) end sheet(girl.RightHand.CFrame*C(0,-.3*S,-.2*S)) else carry(t) end end
  act(dad,t,{0,"effort",.9,"tender"}) act(girl,t,{0,"shock",.95,"tender"}) shot(V(GX+7,2.4,GZ+12),V(GX+1.4,2.9,GZ),8.2) PM(V(GX,3,GZ),V(GX+5,6,GZ+10),{sharp=9})
 elseif t<3.5 then local u=(t-1.25)/2.25 local z0,z1=-30,-9 local z=z0+(z1-z0)*u erase(z-13+11.5*ease(u*1.1)) run(dad,0,z0,0,z1,u,t) carry(t) act(dad,t,{0,"effort",2.6,"scared"},{1.9,2.9}) act(girl,t,{0,"scared"},{2.2}) local s_=.05*math.sin(t*23) shot(V(-1.2+s_,2.5,z+10.5),V(0,3.3+s_,z),8.6-1.2*u) PM(V(0,3,z),V(-4,6,z+9),{sharp=8}) 
  for i=1,26 do local r=Random.new(i) local a=(t*r:NextNumber(.5,1.1)+r:NextNumber())%1 local x=r:NextNumber(-7,7) bar(wl(V(x,7*a+.2,z-4-r:NextNumber(0,7)+2*a)),wl(V(x+.2,7*a+.9,z-4-r:NextNumber(0,7)+2*a)),.3*(1-a),"ffffff") end
 elseif t<4.7 then local u=(t-3.5)/1.2 local z0,z1=-24,-7 local z=z0+(z1-z0)*u erase(z-1.2,9) run(dad,5,z0,5,z1,u,t) carry(t) act(dad,t,{0,"effort"}) act(girl,t,{0,"scared"}) shot(V(-13,3.2,z+2.5),V(6,4.2,z-1.2),11) PM(V(5,3,z),V(-4,7,z+4),{sharp=12})
 else local u=(t-4.7)/1.5 erase(-13+15*ease(u*1.15)) local f_=math.clamp((u-.42)/.5,0,1) local z=u<.42 and -13+10.5*(u/.42) or -2.5+9.5*f_ local y=f_>0 and 2.3*4*f_*(1-f_)*.8 or 0 if f_<=0 then run(dad,0,-13,0,-2.5,u/.42,t) else body(dad,{x=0,z=z,y=y,g=0,yaw=pi,lean=.3,pitch=.1,tip=.25*f_,feet={[1]={x=-.4,z=z+1.3-2.2*f_,y=y+.5,yaw=pi},[-1]={x=.45,z=z-1.5+.5*f_,y=y+.9,yaw=pi}}}) end carry(t) act(dad,t,{0,"effort",5.3,"shock"}) act(girl,t,{0,"tender"}) shot(V(-.8,2.8,20),V(0,4.4,0),11.5) PM(V(0,4,0),V(-4,8,16),{sharp=14}) end stains() end)
end)() end
end)() end
end)() end
local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,9 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[9].BackgroundColor3=Color3.new(1,0,0)
for _,M_ in CAST do for _,q in M_:GetChildren() do if q:IsA("MeshPart") and (q.Name:find("Leg") or q.Name=="LowerTorso") then q.Material=Enum.Material.Fabric end end end -- plastic trousers shine in patches
local worn={} for _,M_ in CAST do for _,a in M_:GetChildren() do if a:IsA("Accessory") then local h=a:WaitForChild("Handle") local t for _,z in h:GetChildren() do if z:IsA("Attachment") and M_.Head:FindFirstChild(z.Name) then t=z end end table.insert(worn,{h=h,M=M_,o=M_.Head[t.Name].CFrame*t.CFrame:Inverse()}) end end end
local SINCE={0} for i=1,#LEN-1 do SINCE[i+1]=SINCE[i]+(VOZ and VOZ[i].n or math.floor(LEN[i]*FPS+.5))/FPS end local n,last=0,nil local EYES={"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"}
local DONE Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local sc=RS:GetAttribute("scene") or 1 local still=RS:GetAttribute("still") local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/(RS:GetAttribute("K") or K))*(RS:GetAttribute("step") or 1),(VOZ and VOZ[sc].n or math.floor(LEN[sc]*FPS+.5))) n+=1 elseif not still then n=0 end
 if last~=sc then last=sc L.Ambient=Color3.fromRGB(176,174,172) L.OutdoorAmbient=Color3.fromRGB(190,190,194) end
 for b=0,8 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 local t=i/FPS if VOZ then t=warp(sc,i) end O=BASE SC,TT,LIFE=sc,t,i/FPS+SINCE[sc]
 local key=sc*1000+i if key==DONE and not RS:GetAttribute("near") then return end DONE=key -- nothing new to draw: spare the computer
 far=0 PASS=1 clearFace() OUT() scene[sc](t+.09) -- the eyes arrive before the head
 PASS=2 clearFace() OUT() scene[sc](t) O=BASE dust(DUSTY) look(C(FOC*S),false) if MOOD then mood(MOOD) end
 local nr=RS:GetAttribute("near") if nr then local w=RS:GetAttribute("wide") or 8 shot(nr+(RS:GetAttribute("eye") or V(0,2,16)),nr,w) end for _,q in worn do q.h.CFrame=q.M.Head.CFrame*q.o end
 RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)
function _G.film(list) local out={} RS:SetAttribute("still",nil) for _,s in list do RS:SetAttribute("go",false) RS:SetAttribute("scene",s) task.wait(1.6) RS:SetAttribute("go",true) local N=VOZ and VOZ[s].n or math.floor(LEN[s]*FPS+.5) local t0=os.clock() repeat task.wait() until (RS:GetAttribute("at") or 0)>=N or os.clock()-t0>60 table.insert(out,s..":"..RS:GetAttribute("at")) end RS:SetAttribute("go",false) return table.concat(out," ") end
local do_=Instance.new("BindableFunction") do_.Name="Do" do_.OnInvoke=function(what,list) return _G[what](list) end do_.Parent=RS
