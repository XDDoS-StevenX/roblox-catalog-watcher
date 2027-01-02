-- "The Town Nobody Fixes": acted frame by frame, 30 per second. LocalScript for Play in a place with the set of set.luau, everything x3.
-- Attributes of ReplicatedStorage: scene (1-16), still (a frame, to look at it) or go = true (films from frame 0). Each frame of video lasts
-- K frames of screen; the squares on the side write its number. The camera lies on its side. Made by mk_actor.py: helpers of videos/precio.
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
-- k(t, {second, value, second, value...}): a smooth curve through the values. It only stops where the movement turns or rests, as an animator would draw it
local function k(t,q) local n=#q if t<=q[1] then return q[2] end if t>=q[n-1] then return q[n] end
 local i=1 while t>=q[i+2] do i+=2 end local h=q[i+2]-q[i] local d=(q[i+3]-q[i+1])/h
 local function slope(j) if j<=1 or j>=n-1 then return 0 end local h0,h1=q[j]-q[j-2],q[j+2]-q[j] local d0,d1=(q[j+1]-q[j-1])/h0,(q[j+3]-q[j+1])/h1 if d0*d1<=0 then return 0 end local w0,w1=2*h1+h0,h1+2*h0 return (w0+w1)/(w0/d0+w1/d1) end
 local u=(t-q[i])/h local u2,u3=u*u,u*u*u return q[i+1]*(2*u3-3*u2+1)+slope(i)*h*(u3-2*u2+u)+q[i+3]*(3*u2-2*u3)+slope(i+2)*h*(u3-u2) end
local cam=workspace.CurrentCamera local ts=60/K/FPS
for _,M in CAST do for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso","LeftLowerArm","RightLowerArm"} do M[n].Size*=V(.982,1,.982) end end -- no two surfaces in the same place: they would flicker
-- the old look: flat fill light, hard shadows, no glow and no blur
L.EnvironmentDiffuseScale=0 L.EnvironmentSpecularScale=0 L.ShadowSoftness=.05 L.Brightness=2.2 L.ExposureCompensation=0
for _,v in L:GetChildren() do if v:IsA("PostEffect") then v.Enabled=false end end
local away=C(0,-900,0)
-- attribute look: 1 the old light; 2 the old light with a finish (soft shadows, bounced light, a light behind him, a little glow and colour); 3 the showiest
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
-- lim: how far the hand may bend from the forearm. The forearm turns with the hand, so that the wrist never breaks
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
-- body(M, {x,y,z,yaw, lean,twist,roll, pitch,turn,tilt}) ; hands are set after it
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
-- a hand: {position, fingers, palm, how much the wrist may bend}. at: measured from the chest; on: from the place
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
local function gait(M_,x,z,yaw,name,t) M_.HumanoidRootPart.CFrame=O*C(V(x,3.183,z)*S)*A(0,yaw,0) for _,q in RIG do local v=moved(name,q[2],t,true) or C() joint(M_,q[1],q[2],q[3],v.Rotation+v.Position*S) end end
local function pose15(M_) local o={} for _,q in RIG do local n_=q[3].."RigAttachment" o[q[2]]=(M_[q[1]].CFrame*M_[q[1]][n_].CFrame):ToObjectSpace(M_[q[2]].CFrame*M_[q[2]][n_].CFrame) end return {M_.HumanoidRootPart.CFrame,o} end
local function between(M_,a,b,w) M_.HumanoidRootPart.CFrame=a[1]:Lerp(b[1],w) for _,q in RIG do joint(M_,q[1],q[2],q[3],a[2][q[2]]:Lerp(b[2][q[2]],w)) end end
local function smooth(u) u=math.clamp(u,0,1) return u*u*(3-2*u) end
local function chin(M_,s) return at(M_,s,.16,.62,.86,-.35,1,.1,-.1,.2,-1) end
local function feel(M_,q) clearFace() for n,v in q do face[n]=v end setFace(M_) end
-- THE TOWN. HC the ruin, HF the finished house of the bacon, H2 and H3 the neighbours, Trees. Every part knows its place and where it lies broken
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
-- state: u=0 broken, u seconds after the button, u=99 all done. fall: angle of the front wall (0 up, 1 on the floor). gate: the house door is there
local LOW,WHOLE=false,false local TS,TF,TG,TL,TW local function build(u,fall,gate) u=math.min(u,9) if TS==u and TF==fall and TG==gate and TL==LOW and TW==WHOLE then return end local all=TS~=u or TW~=WHOLE TS,TF,TG,TL,TW=u,fall,gate,LOW,WHOLE
 for _,q in town do if all or q.wall or q.door then local c
  if q.g=="HC" then local w=ease((u-q.d)/.5) c=q.wall and low(q.home,WALL,fall*pi/2) or q.home if u>0 then c=w>=1 and away or C(0,-26*w*S,0)*c*A(w*2,0,w) end
  elseif q.g=="HF" then local w=ease((u-.35-q.d)/.95) if w<=0 then c=away elseif w<1 then c=q.bad:Lerp(q.home,w)+V(0,q.near and 0 or math.sin(w*pi)*7*S,0) else c=q.home end if w>=1 and q.wall then c=low(q.home,WALL,fall*pi/2) end if q.door and not gate then c=away end
  else local w=WHOLE and 1 or ease((u-.25-q.d)/1.0) c=w<=0 and q.bad or w>=1 and q.home or q.bad:Lerp(q.home,w)+V(0,math.sin(w*pi)*6*S,0) end
  if LOW and q.wall and (LOW==2 or c.Position.Z/S>-32.9) then c=away end -- the far end of the fallen wall would stand before a camera on the floor
  q.p.CFrame=c end end end
-- PROPS
local function pr(n) return set:WaitForChild(n) end local chair,tab,regen,cereal,spoon,letter,door,jeep,post,board=pr("Chair"),pr("Table"),pr("Regen"),pr("Cereal"),pr("Spoon"),pr("Letter"),pr("Door"),pr("Jeep"),pr("Post"),pr("Board")
for _,p in door:GetDescendants() do if p:IsA("BasePart") then p.Transparency=0 end end
local LAMP,BULB=Instance.new("Part") LAMP.Anchored=true LAMP.CanCollide=false LAMP.Transparency=1 LAMP.Size=V(1,1,1) LAMP.CFrame=C(V(1,8.5,-50)*S) LAMP.Parent=workspace do local l=Instance.new("PointLight") BULB=l l.Range=50 l.Brightness=.9 l.Color=Color3.fromHex("ffe7c4") l.Parent=LAMP end
local G_=.4 local CX,CZ=.75,-35 local TX,TZ=-1.72,-34.1 local TTOP=G_+2.21
local function pv(q,x,y,z,a,b,c) q:PivotTo(O*C(V(x,y,z)*S)*A(0,a or 0,0)*A(b or 0,0,c or 0)) end
local WH,STEER={}, {} do local num,nn={},0 for _,p in jeep:GetDescendants() do if p:IsA("BasePart") then local o=jeep:GetPivot():ToObjectSpace(p.CFrame) if p.Name:find("^Wheel_") then if not num[p.Name] then nn+=1 num[p.Name]=nn end table.insert(WH,{p=p,o=o,i=num[p.Name],out=p.Name:find("Left") and -1 or 1}) elseif p.Name=="Steer" then table.insert(STEER,{p=p,o=o}) end end end end
local seat=jeep:FindFirstChild("VehicleSeat",true) local SEAT=jeep:GetPivot():ToObjectSpace(seat.CFrame).Position/S
local G=Instance.new("SurfaceGui") G.Face=Enum.NormalId.Front G.CanvasSize=Vector2.new(640,460) G.LightInfluence=1 G.Parent=board
do local t=Instance.new("TextLabel",G) t.BackgroundTransparency=1 t.Font=Enum.Font.SourceSansBold t.Text="REGEN" t.TextScaled=true t.TextColor3=Color3.fromHex("fff3d6") t.Size=UDim2.fromOffset(560,210) t.Position=UDim2.fromOffset(40,20) local b=Instance.new("Frame",G) b.BorderSizePixel=0 b.BackgroundColor3=regen:FindFirstChildWhichIsA("BasePart",true).Color b.Size=UDim2.fromOffset(300,170) b.Position=UDim2.fromOffset(170,245) b.BackgroundTransparency=1 local e=Instance.new("UIStroke",b) e.Thickness=9 e.Color=Color3.fromHex("fff3d6") local q=t:Clone() q.Parent=b q.Text="?" q.Size=UDim2.fromScale(1,1.05) q.Position=UDim2.fromScale(0,-.03) end
-- dust where a wall lands: Roblox's own Smoke
local DUST={} for i=1,5 do local h=Instance.new("Part") h.Anchored=true h.CanCollide=false h.Transparency=1 h.Size=V(1,1,1) h.CFrame=away h.Parent=workspace local e=Instance.new("Smoke") e.Size=5 e.RiseVelocity=2 e.Opacity=.28 e.Color=Color3.fromHex("e6dccb") e.TimeScale=ts e.Enabled=false e.Parent=h DUST[i]={h=h,e=e} end
local function dust(on_) for i,d in DUST do d.h.CFrame=C(V(-9+3*i,.6,-29.5+((i==1 or i==5) and -4 or 0))*S) d.e.Enabled=on_ end end
local DUSTY=false
-- everything off the stage before each frame
local MOOD,mood local OFF=function() end
local function OUT() O=BASE BULB.Enabled=(TS or 0)>3 for _,M_ in CAST do for _,p in M_:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end for _,q in {letter,door,jeep} do q:PivotTo(away) end post.CFrame=away board.CFrame=away spoon.CFrame=away DUSTY=false LOW=false WHOLE=false MOOD=nil OFF()
 pv(chair,CX,G_,CZ,pi) pv(tab,TX,G_,TZ) pv(regen,CX,G_-.06,CZ+.4,pi) pv(cereal,TX+.1,TTOP,TZ+.15,.4) end
-- PEOPLE. Nobody is ever a statue: a slow breath and a slow look, each his own. gy: the height of the street, the path or the grass
local body0=body local function body(M_,q) local i=ID[M_] q.lean=(q.lean or 0)+.035*math.noise(LIFE*.9,i,.3) q.turn=(q.turn or 0)+.12*math.noise(LIFE*.7,i,7.3) q.tilt=(q.tilt or 0)+.06*math.noise(LIFE*.8,i,3.1) q.pitch=(q.pitch or 0)+.05*math.noise(LIFE*1.1,i,5.7) return body0(M_,q) end
local EARTH=RaycastParams.new() EARTH.FilterType=Enum.RaycastFilterType.Include EARTH.FilterDescendantsInstances={workspace:WaitForChild("Town")} local function gy(x,z) local h=workspace:Raycast(V(x,1.1,z)*S,V(0,-3,0)*S,EARTH) return h and h.Position.Y/S or 0 end
local function yawTo(x,z,tx,tz) return math.atan2(-(tx-x),-(tz-z)) end
local function st(M_,q) local y=q.yaw or pi q.g=q.g or gy(q.x,q.z) q.y=(q.g or 0)+(q.y or 0) q.feet={[1]={x=q.x+math.cos(y)*.06,y=q.g or 0,z=q.z-math.sin(y)*.06,yaw=y-.22-(q.w or 0)},[-1]={x=q.x-math.cos(y)*.1+math.sin(y)*.16,y=q.g or 0,z=q.z+math.sin(y)*.1+math.cos(y)*.16,yaw=y+.3+(q.w or 0)}} body(M_,q) end
local function sit(M_,x,z,g,yaw,h,q) q.x,q.z,q.yaw=x,z,yaw q.y=g+h-1.46*(SCL[M_] or 1) local f=V(-math.sin(yaw),0,-math.cos(yaw)) local r=V(math.cos(yaw),0,-math.sin(yaw)) local a,b=f*(q.f1 or 1.15)+r*.14,f*(q.f2 or .95)-r*.1 q.feet=q.feet or {[1]={x=x+a.X,y=g,z=z+a.Z,yaw=yaw-.2},[-1]={x=x+b.X,y=g,z=z+b.Z,yaw=yaw+.24}} body(M_,q) end
local function both(M_,a,b) put(M_,1,a) put(M_,-1,b or a) end
local function spoonIn(M_,tip,e) local h=M_.RightHand.CFrame local c=h*C(V(-.18,-.3,-.35)*S)*A(0,pi/2,0)*A(0,0,pi+(tip or .15)) if e and e>.45 then local H=M_.Head.CFrame local mo=H*V(.05*S,-.24*S,-.64*S) local gr=h*V(-.1*S,-.34*S,-.2*S) local x=(gr-mo).Unit local z=x:Cross(V(0,1,0)).Unit c=c:Lerp(CFrame.fromMatrix(mo+x*.36*S,x,z:Cross(x),z),ease((e-.45)/.5)) end spoon.CFrame=c end
local function mouth(M_) return M_.Head.CFrame*V(0,-.2*S,-.66*S) end
-- the breakfast. e: 0 the spoon in the bowl, 1 in his mouth
local function breakfast(q,e,left) sit(m,CX,CZ+.1,G_,pi,.98,q) local a=on(TX+.25,TTOP+.82,TZ-.15,.55,-.55,.2,.2,-.6,-.7,1) local b=at(m,1,.62,.62,1.05,-.75,.15,-.35,0,-.5,-.9) b[4]=1.1 put(m,1,mix(a,b,e)) put(m,-1,left and left() or at(m,-1,.72,-.62,.95,-.25,-.35,.8,-.2,-.9,-.1)) spoonIn(m,.15,e) end
local function walk(M_,x0,z0,x1,z1,u,t,g,name) local y=yawTo(x0,z0,x1,z1) local o=O O=O*C(0,(g or gy(x0+(x1-x0)*u,z0+(z1-z0)*u))*S,0) gait(M_,x0+(x1-x0)*u,z0+(z1-z0)*u,y,name or "walk15",t) O=o end
local CARY,WHEELY=.05,.63 local function carAt(x,z,yaw,wheels,tip) local c=O*C(V(x,wheels and CARY+WHEELY or CARY,z)*S)*A(0,yaw,0)*A(tip or 0,0,0) jeep:PivotTo(c) if not wheels then for _,w in WH do w.p.CFrame=away end end return c end
local function wheelsIn(c,u) for _,w in WH do local e=ease((u-.09*w.i)/.55) w.p.CFrame=c*C(w.out*9*S*(1-e),(1-e)*5*S*math.sin(e*pi),0)*C(w.o.Position)*A((1-e)*6,0,0)*w.o.Rotation end end
local function drive(c,q) local o=O O=c q.f1,q.f2=1.7,1.45 sit(mayor,SEAT.X,SEAT.Z+.1,1.0,0,.52,q) local w=q.wheel or 0 for _,p in STEER do p.p.CFrame=c*p.o*A(0,0,w) end local sc=c*STEER[1].o.Position
 for _,s in {1,-1} do local a=s*.35+w put(mayor,s,{sc+c:VectorToWorldSpace(V(s*.5*math.cos(w)-.0,s*.5*math.sin(-w)+.1,.28))*S,c:VectorToWorldSpace(V(-s*.25,.75,-.7)),c:VectorToWorldSpace(V(-s*.55,-.1,.6))}) end O=o end
-- steps of somebody who pushes: each foot holds the ground, then jumps ahead. gone: how far the car went; dir -1: he walks backwards
local function pushing(M_,bx,z,gone,ph,near,yaw,q) local L2=2.0 local f={} for _,s in {1,-1} do local u=gone/L2+ph+(s==1 and 0 or .5) local n,p=math.floor(u),u%1 local hold=.62 local plant=-(n-ph-(s==1 and 0 or .5))*L2+near local e=p>hold and ease((p-hold)/(1-hold)) or 0 f[s]={x=bx+gone+plant-L2*e,y=.0+.38*math.sin(e*pi),z=z+s*.42*(yaw>0 and -1 or 1),yaw=yaw-s*.14} f[s].y+=gy(f[s].x,f[s].z) end q.x,q.z,q.yaw,q.feet=bx,z,yaw,f q.y=(q.y or 0)+.05*math.sin((gone/L2+ph)*4*pi) body(M_,q) end
local function point(M_,x,y,z) local p=M_.UpperTorso.CFrame local sh=p*M_.UpperTorso.RightShoulderRigAttachment.Position local d=(O*V(x*S,y*S,z*S)-sh).Unit put(M_,1,{sh+d*1.72*S,d,(V(0,-1,0)+p.RightVector*-.4),.3}) end
local SPX,SPZ=.35,-33.45 local scene={}
local FALLT=.72 local function falling(t) return t<FALLT and .1+.9*(math.max(0,t)/FALLT)^2.1 or 1+.02*math.exp(-(t-FALLT)*9)*-math.abs(math.sin((t-FALLT)*22)) end
local function shake(t,t0) local u=t-t0 return u>0 and .16*math.exp(-u*8)*math.sin(u*46) or 0 end
-- 1. "En este pueblo, todo está roto." The front of his house falls on him and he fits in the hole of the door. He goes on eating his cereal.
scene[1]=function(t) FOC=V(0,0,-35) build(0,falling(t),false) DUSTY=t>FALLT-.03 and t<FALLT+.16
 local e=k(t,{0,.75,.3,1,.95,1,1.45,0,1.75,0,2.35,1,2.6,1})
 breakfast({lean=k(t,{0,.05,.9,.06,1.45,.2,1.8,.18,2.3,.03}),twist=k(t,{0,0,1.4,-.12,2.2,0}),pitch=k(t,{0,.02,.95,0,1.4,-.22,1.8,-.2,2.3,.06}),turn=k(t,{0,0,.78,.0,.95,.42,1.2,.4,1.45,-.28,1.8,-.25,2.3,0}),tilt=k(t,{0,.05,1,-.08,2.3,.04})},e)
 face.JawDrop=k(t,{0,.35,.2,.4,.35,0,.5,.22,.64,0,.8,.18,1.0,0,1.15,.15,1.3,0,2.05,0,2.3,.45,2.45,0}) face.LipCornerPuller=k(t,{0,.1,1.0,0,2.4,.6}) face.OuterBrowRaiser=k(t,{0,0,.74,0,.9,.55,1.4,.1}) face.EyesLookLeft=k(t,{.72,0,.85,.8,1.2,.7,1.4,0}) face.EyesLookDown=k(t,{1.3,0,1.5,.7,1.8,.6,2.1,0}) blinks(t,{.74,1.5,2.2}) setFace()
 local s=shake(t,FALLT) shot(V(.3,4.6+s,-16.5),V(-.1,4.9+s,-36),9.4)
end
-- 2. "Si se cae tu casa, se queda así." The whole street, and nobody cares.
local function street(t,dx) local z=k(t,{0,0,2.8,1}) shot(V(-24+2*z,15,22-1*z),V(-3+.5*z,4.5,-38),25) end
scene[2]=function(t) FOC=V(-20,0,-20) build(0,1,false) breakfast({lean=.12,pitch=-.1},k(t,{0,1,.7,0,1.2,0,1.9,1,2.8,1})) face.JawDrop=.1 setFace()
 walk(leo,-10.8,-19,-8.6,-6.5,t/2.8,t*.667) feel(leo,{LipCornerPuller=.5}) sit(ana,-46,-15,0,pi+.3,1.0,{lean=.1,pitch=-.25}) both(ana,at(ana,1,.5,-.3,.95,-.2,.3,.9,-.3,.8,-.3),at(ana,-1,.5,-.3,.95,-.2,.3,.9,-.3,.8,-.3))
 street(t)
end
-- 3. "El cartero toca puertas que ya no tienen casa."
scene[3]=function(t) FOC=V(-38,0,-8) build(0,1,false) local DX,DZ=-38,-8 local a=k(t,{1.35,0,1.95,1.75}) door:PivotTo(C(V(DX,.05,DZ-2.1)*S)*A(0,-pi/2,0)*A(0,-a,0)) -- it stands across the picture: he on one side, she on the other
 st(mail,{x=DX+2.95,z=DZ+.2,yaw=pi/2,lean=k(t,{0,.1,.9,.12,1.3,-.02,2.2,.1}),pitch=k(t,{0,0,1,-.02,2,.0}),turn=k(t,{0,0,.95,.15,1.15,.35,1.45,0,2.5,0,2.75,.3,3.3,.45}),tilt=k(t,{0,0,1.8,.1,2.6,.1,2.9,-.12})}) local kn=t<.95 and math.max(0,math.sin(t*20)) or 0 local give=k(t,{1.9,0,2.35,1})
 put(mail,1,mix(at(mail,1,.35,.62,1.25+.28*kn,-.1,.9,.5,0,.4,-1),at(mail,1,1.0,-.3,.85,.1,.1,1,-.6,-.3,0),k(t,{.95,0,1.3,1}))) if t>2.55 then put(mail,1,mix(at(mail,1,1.0,-.3,.85,.1,.1,1,-.6,-.3,0),at(mail,1,.62,1.3,.55,.3,.9,.3,-.3,.2,-1),k(t,{2.6,0,2.95,1}))) end local l=mix(at(mail,-1,.7,-.35,.95,-.1,.1,1,.1,1,0),at(mail,-1,.5,-.05,1.75,-.1,.1,1,.1,1,0),give*k(t,{2.6,1,3.0,.25})) put(mail,-1,l)
 feel(mail,{LipCornerPuller=k(t,{1.2,.2,1.7,.9}),OuterBrowRaiser=k(t,{1.3,.1,1.6,.7}),JawDrop=k(t,{1.7,0,1.85,.4,2.3,.3,2.5,0})})
 local wk=k(t,{1.0,0,1.5,1}) st(ana,{x=DX-4.65,z=DZ+.1,yaw=-pi/2,lean=k(t,{0,-.02,1.4,.05,2.2,.16,3.3,.05}),pitch=k(t,{0,0,2,-.1}),turn=k(t,{0,-.35,.45,-.3,.75,.1,1.4,0}),tilt=k(t,{0,.1,.45,.12,.8,-.14,1.3,-.05,2,-.1})}) put(ana,1,mix(at(ana,1,.9,-.05,.95,0,.2,1,-1,.1,0),mix(at(ana,1,.9,-.5,.85,0,-.1,1,-.7,-.4,0),at(ana,1,.45,0,1.75,-.1,.1,1,0,1,0),k(t,{2.0,0,2.45,1,2.75,1,3.1,.4})),k(t,{1.5,0,2.0,1}))) put(ana,-1,hip(ana,-1)) feel(ana,{LipCornerPuller=.9,OuterBrowRaiser=.4,JawDrop=k(t,{2.5,0,2.65,.35,3.0,.1})})
 local hh=t<2.55 and mail.LeftHand.CFrame or ana.RightHand.CFrame local lk=(t<2.55 and 1 or -1) letter:PivotTo(C(hh.Position+V(-lk*.45*S,.12*S,0))*A(.25,pi/2,0))
 local z=k(t,{0,0,3.3,1}) shot(V(DX+8.5-.6*z,5.4,DZ+17-1*z),V(DX-.2,4.0,DZ),10.4)
end
-- 4. "El alcalde maneja un carro sin ruedas." Two neighbours push it.
scene[4]=function(t) FOC=V(-20,0,36) build(0,1,false) local gone=3.3*t+.1*math.sin(t*6.6) local x=-13-gone local bump=.012*math.sin(t*18) local c=carAt(x,36,pi/2,false,bump)
 drive(c,{lean=.04,wheel=.5*math.sin(t*3.4),turn=k(t,{0,.1,.9,.35,1.5,.3,2.0,-.25,2.35,-.3,2.9,.15}),pitch=k(t,{0,.1,1.5,.12,2.2,-.08,2.9,.1}),tilt=.06*math.sin(t*2)}) feel(mayor,{BrowLowerer=.3,LipCornerDown=.35,OuterBrowRaiser=.3})
 local push=.06*math.sin(t*6.6) -- Leo bends and shoves with both hands; Sol shoves with his back and digs in his heels
 pushing(leo,x+10.1,37.9,gone,0,.1,pi/2,{lean=.62+push,pitch=k(t,{0,-.25,1.2,.1,1.7,.15,2.3,-.3}),turn=k(t,{0,.1,1.0,.0,1.3,-.5,1.9,-.45,2.3,0}),y=-.1}) for _,s in {1,-1} do put(leo,s,{V((x+8.0)*S,2.86*S,(37.6-s*.72)*S),V(-1,.25,s*.15),V(0,-1,0),1}) end feel(leo,{BrowLowerer=.9,JawDrop=k(t,{0,.1,.8,.5,1.3,.1,2.2,.6}),LipCornerDown=.5,EyeClosed=.35})
 pushing(sol,x+9.45,33.9,gone,.27,.45,-pi/2,{lean=-.34-push,pitch=k(t,{0,.35,.9,.3,1.3,-.2,2.0,-.15,2.5,.4}),turn=k(t,{0,-.2,.9,-.3,1.3,.5,2.0,.45,2.5,0}),y=-.2}) for _,s in {1,-1} do put(sol,s,{V((x+8.1)*S,2.82*S,(33.9+s*1.25)*S),V(-.8,-.1,s*.5),V(0,-1,0),1}) end feel(sol,{EyeClosed=k(t,{0,.9,1,.9,1.3,.1,2.1,.1,2.5,.9}),LipCornerPuller=.45,BrowLowerer=.7,JawDrop=.3})
 local z=k(t,{0,0,2.9,1}) shot(V(x-20+1.5*z,7.2,54.5),V(x+.1,5.6,36),18.2)
end
-- 5. "Y todos le echamos la culpa a él."
scene[5]=function(t) FOC=V(-22,0,34) build(0,1,false) local c=carAt(-22,31,pi,false) local dn=k(t,{.55,0,1.5,1,2.6,1.15})
 drive(c,{lean=-.02-.12*dn,pitch=k(t,{0,.05,.5,.08,1.5,-.12}),turn=k(t,{0,.35,.35,.4,.6,-.35,.95,-.3,1.25,0,1.6,.2,2.0,-.22,2.4,.2,2.6,.1}),tilt=k(t,{1.2,0,1.8,.12,2.6,-.06}),y=0}) local off=V(0,-.55*dn*S,0) for _,p in mayor:GetChildren() do if p:IsA("BasePart") and not p.Name:find("Foot") and not p.Name:find("Leg") and not p.Name:find("Hand") then p.CFrame+=off*0 end end
 feel(mayor,{InnerBrowRaiser=1,LipCornerDown=k(t,{.5,.1,1,1}),OuterBrowRaiser=k(t,{.4,.2,.7,1,2,.6}),EyesLookLeft=k(t,{0,.8,.45,.8,.6,0}),EyesLookRight=k(t,{.5,0,.6,.8,1,.8,1.2,0})})
 for i,q in {{leo,-27.5,39.0,.0},{sol,-16.5,40.0,.2},{mail,-28.0,31.2,.45},{ana,-15.9,30.2,.6}} do local M_=q[1] local y=yawTo(q[2],q[3],-22,q[3]<36 and 33.5 or 32) st(M_,{x=q[2],z=q[3],yaw=y,lean=k(t,{q[4],-.03,q[4]+.3,.16}),pitch=.05,tilt=.05*(i%2*2-1)}) local w=k(t,{q[4],0,q[4]+.3,1}) local tmp=at(M_,1,1.0,-.4,.8,.1,.1,1,-.6,-.3,0) point(M_,-22,5,31.5) local h=M_.RightHand put(M_,1,mix(tmp,{M_.UpperTorso.CFrame*M_.UpperTorso.RightShoulderRigAttachment.Position+(V(-22,5.2,31.5)*S-M_.UpperTorso.Position).Unit*(1.7+.08*math.sin(t*11+i))*S,(V(-22,5.2,31.5)*S-M_.UpperTorso.Position).Unit,V(0,-1,0),.3},w)) put(M_,-1,hip(M_,-1)) feel(M_,{BrowLowerer=.9,LipCornerDown=.6,JawDrop=math.max(0,.4*math.sin(t*13+i*2))*w}) end
 local z=k(t,{0,0,2.6,1}) shot(V(-22,9.4,57-1.5*z),V(-22,5.2,34),17.2-.8*z)
end
-- 6 and 7. "Porque hace tres años se perdió el botón REGEN." "El que vuelve a armar todo el pueblo." The sign of the button, and nothing under it.
local SX,SZ=-20,-4 local function signAt(sw) local o=C(V(SX,0,SZ)*S)*A(0,0,sw or 0) post.CFrame=o*C(V(0,2.4,0)*S)*A(0,0,pi/2) board.CFrame=o*C(V(0,5.4,.28)*S)*A(0,pi,0) end
scene[6]=function(t) FOC=V(SX,0,SZ) build(0,1,false) signAt(.02*math.sin(t*2))
 st(mayor,{x=SX+2.5,z=SZ+1.15,yaw=pi+k(t,{0,-.55,1.5,-.5,2,-.2}),lean=k(t,{0,.1,1.3,.12,1.9,.0,3.2,.05}),pitch=k(t,{0,-.16,1.3,-.2,1.8,.1,3.2,.05}),turn=k(t,{0,.35,.35,.5,.8,-.1,1.3,.2,1.9,0,2.2,.25,2.5,-.22,2.8,.2,3.2,.05}),tilt=k(t,{1.5,0,2.0,-.14,3.2,.05})}) local sh=k(t,{1.5,0,2.0,1}) put(mayor,1,mix(chin(mayor,1),shrug(mayor,1),sh)) put(mayor,-1,mix(at(mayor,-1,.35,-.3,.85,-.9,.1,.2,0,-.4,-1),shrug(mayor,-1),sh)) feel(mayor,{BrowLowerer=k(t,{1.4,.6,1.9,0}),OuterBrowRaiser=k(t,{1.5,0,1.9,1}),LipCornerDown=.5})
 local lo_=.55*k(t,{0,.2,.5,1,2.2,1,2.8,.3}) st(mail,{x=SX-2.3,z=SZ+1.4,yaw=pi+.6,y=-.5*lo_,w=.1,lean=.1+.45*lo_,pitch=-.2*lo_,turn=k(t,{0,-.3,.6,.35,1.2,-.35,1.8,.3,2.4,-.2,3.2,-.5})}) for _,s in {1,-1} do put(mail,s,mix(hip(mail,s),at(mail,s,.75,-.85,1.0,-.1,-.7,.7,-.2,-.5,-.7),lo_)) end feel(mail,{BrowLowerer=.5,JawDrop=.15})
 shot(V(SX+.2,5.6,SZ+17.5),V(SX,4.0,SZ),10.4)
end
scene[7]=function(t) FOC=V(SX,0,SZ) build(0,1,false) signAt(.012*math.sin(t*2+2))
 st(mayor,{x=SX+2.8,z=SZ+1.0,yaw=pi+k(t,{0,-.2,.5,.25}),lean=k(t,{0,.05,.5,.1,1.6,.02}),pitch=.03,turn=k(t,{0,-.1,.4,.55,1.2,.5,1.7,-.3,2.6,-.3}),tilt=k(t,{0,0,1,.1,2,-.08})}) put(mayor,1,mix(shrug(mayor,1),on(SX+1.45,4.85+.1*math.sin(t*7),SZ+.75,-.8,.45,-.1,.1,-.2,-1),k(t,{.05,0,.5,1}))) local cir=t*5 put(mayor,-1,mix(shrug(mayor,-1),at(mayor,-1,.95+.16*math.cos(cir),-.1+.16*math.sin(cir),1.0,.3,.35,.8,0,.9,-.3),k(t,{.6,0,1.1,1}))) feel(mayor,{LipCornerPuller=.3,OuterBrowRaiser=.8,JawDrop=talk(t,.1,2.4)})
 shot(V(SX+.9,5.8,SZ+13),V(SX+1.15,5.1,SZ),8)
end
local ROOF=RaycastParams.new() ROOF.FilterType=Enum.RaycastFilterType.Include ROOF.FilterDescendantsInstances={workspace.H2}
-- 8. "Lo buscamos en los árboles, en los techos y hasta en el cereal." Three places.
scene[8]=function(t) build(0,1,false) local a,b=1.35,2.7
 if t<a then FOC=V(-36,0,-2) -- Leo's legs out of a tree
  local tr=TREE8 or V(-36,18,-10) O=C(V(tr.X,0,tr.Z)*S) local sw=.12*math.sin(t*9) body(leo,{x=.3,z=3.1,y=8.6-3.19,yaw=pi+.2,tip=0,lean=.1,pitch=-.2,turn=.6*math.sin(t*6),tilt=sw,feet={[1]={x=.5,z=3.3+.35*math.sin(t*10),y=5.7+.25*math.sin(t*10),yaw=pi},[-1]={x=.1,z=3.3-.35*math.sin(t*10),y=5.8-.25*math.sin(t*10),yaw=pi+.3}}}) both(leo,at(leo,1,1.0,1.35+.1*math.sin(t*12),.45,-.1,1,.1,0,.1,1),at(leo,-1,.9,1.3-.1*math.sin(t*12),.5,-.1,1,.1,0,.1,1)) feel(leo,{BrowLowerer=.4,JawDrop=.3}) O=BASE shot(V(tr.X+1.5,5.5,tr.Z+22),V(tr.X+.2,10.5,tr.Z),12.5)
 elseif t<b then local u=t-a FOC=V(-85,0,-2) local X,Z=-85.9,2 local function top(x,z) local h=workspace:Raycast(V(x,20,z)*S,V(0,-25,0)*S,ROOF) return h and h.Position.Y/S or 4.6 end local g=math.min(top(X-.35,Z),top(X+.35,Z+.25))
  body(sol,{x=X,z=Z,y=g-.12,yaw=pi+.1,lean=.22,pitch=-.05,turn=k(u,{0,-.75,.35,-.7,.75,.65,1.35,.7}),tilt=.05,feet={[1]={x=X-.35,z=Z,y=top(X-.35,Z),yaw=pi-.2},[-1]={x=X+.35,z=Z+.25,y=top(X+.35,Z+.25),yaw=pi+.3}}}) both(sol,at(sol,1,.35,1.28,.95,-.8,.2,.2,0,-.9,-.4),hip(sol,-1)) feel(sol,{BrowLowerer=.3,JawDrop=.1}) shot(V(-75,9,24),V(-85.0,5.2,1),14)
 else local u=t-b FOC=V(0,0,-35) LOW=2 build(0,1,false) breakfast({lean=-.08,pitch=k(u,{0,-.1,.5,-.05}),turn=k(u,{0,.1,.35,.62,1.5,.6}),tilt=.05},.95,function() return mix(at(m,-1,.72,-.62,.95,-.25,-.35,.8,-.2,-.9,-.1),at(m,-1,.95,-.15,.95,.3,.3,.8,0,.9,-.3),k(u,{.45,0,.8,1,1.3,.8})) end) face.OuterBrowRaiser=k(u,{0,.1,.4,1}) face.EyesLookRight=.5 face.LipCornerDown=.5 setFace() st(mail,{x=TX-2.35,z=TZ+.25,g=G_,yaw=-pi/2,y=-.32,lean=1.05,pitch=-.35,turn=.35*math.sin(u*9),tilt=.1*math.sin(u*7)}) both(mail,on(TX-1.2,TTOP+.5,TZ+.85,.9,0,-.2,0,-1,0,1.1),on(TX-1.2,TTOP+.5,TZ-.7,.9,0,.2,0,-1,0,1.1)) feel(mail,{BrowLowerer=.5,JawDrop=.3}) shot(V(-.6,4.8,-19.5),V(-1.3,3.5,-35),7.6) end
end
-- 9. "Y hoy se me cayó la cuchara." It jumps out of his hand, bounces twice and ends under the chair.
scene[9]=function(t) FOC=V(0,0,-35) LOW=true build(0,1,false) local go=.75 local e=k(t,{0,.35,.7,.7,1.2,.55})
 breakfast({lean=k(t,{0,.1,.7,.05,1.5,.2,2.3,.42,2.9,.48}),twist=k(t,{1.4,0,2.2,-.15}),pitch=k(t,{0,0,.8,.0,1.1,-.2,1.7,-.12,2.3,.12,2.9,.14}),turn=k(t,{0,.1,.8,-.1,1.2,-.25,1.8,.0}),tilt=k(t,{0,0,1,.1,2.3,-.05})},e)
 if t>go then local u=t-go local p0=V(-.35,3.4,-33.6) local seg={{0,.38,p0,V(-.2,.52,-32.6),.6},{.38,.66,V(-.2,.52,-32.6),V(.3,.52,-33.2),1.0},{.66,.86,V(.3,.52,-33.2),V(.55,.52,-33.9),.35},{.86,1.25,V(.55,.52,-33.9),V(SPX,.5,SPZ),0}} local p=seg[4][4] for _,s in seg do if u>=s[1] and u<s[2] then local w=(u-s[1])/(s[2]-s[1]) p=s[3]:Lerp(s[4],s[5]==0 and 1-(1-w)^2 or w)+V(0,4*s[5]*w*(1-w),0) end end local w=math.min(1,u/1.25) spoon.CFrame=C(p*S)*A(0,7.2*w+.4,0)*A(0,0,(1-w)*9) 
  local o=k(t,{go,0,go+.15,1,1.5,1,2.1,0}) put(m,1,mix(at(m,1,.4,-.55,.85,-.2,-.4,.8,-.2,-.9,-.1),at(m,1,.85,.35,1.15,.1,.6,.7,-.2,.4,-.9),o)) end
 face.JawDrop=k(t,{.6,.1,.8,.5,1.3,.35,2,.1}) face.OuterBrowRaiser=k(t,{.7,0,.9,1,1.8,.5}) face.LipCornerDown=k(t,{.8,0,1.1,.7}) face.EyesLookDown=k(t,{.8,0,1,.9}) setFace() blinks(t,{1.9})
 local z=k(t,{1.2,0,2.4,1}) shot(V(-.1,4.5-2.2*z,-20),V(-.2+.5*z,3.4-1.5*z,-35),7.6-1.9*z)
end
-- 10. "Estaba debajo de mi silla." From the floor: the button between the legs of the chair, and his face beside it.
local function kneel(t,q) q.x,q.z,q.g,q.yaw=CX-2.0,CZ+.75,G_,yawTo(CX-2.0,CZ+.75,CX+.1,CZ+1.5) q.y=-1.0 q.w=.1 st(m,q) end
local function under() spoon.CFrame=C(V(SPX,.5,SPZ)*S)*A(0,7.6,0) end
scene[10]=function(t) FOC=V(0,0,-35) LOW=true build(0,1,false) under() pv(tab,TX-2.35,G_,TZ-1.2) pv(cereal,TX-2.25,TTOP,TZ-1.05,.4) kneel(t,{lean=k(t,{0,.75,.8,.82,1.35,1.0,2.4,1.02}),pitch=k(t,{0,-.1,.8,-.05,1.35,.38,2.4,.42}),turn=k(t,{0,0,.9,-.05,1.35,-.35,2.4,-.3}),tilt=k(t,{0,0,.9,-.1,1.4,-.48,2.4,-.42})})
 both(m,on(CX-1.45,G_+.55,CZ+1.75,.3,-.55,.8,0,-1,-.3,1.2),mix(mix(at(m,-1,.8,-.3,1.0,-.1,.1,.9,0,-.6,-.6),at(m,-1,.55,-.3,1.1,-.1,-.3,.9,-.3,-.7,-.3),k(t,{1.0,0,1.3,1})),at(m,-1,.3,.1,.8,-.7,.5,.1,0,.1,-1),k(t,{1.6,0,1.95,1})))
 face.OuterBrowRaiser=k(t,{1.0,.1,1.3,1}) face.EyeUpperLidRaiser=k(t,{1.0,.1,1.3,1}) face.JawDrop=k(t,{1.1,0,1.5,.6,2.4,.7}) face.EyesLookLeft=.6 setFace() if t<1.0 then for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame+=V(-4*S,0,0) end end local w=t/1.0 shot(V(.85,4.1-.1*w,-28.3),V(.72,.95,-34.3),3.5-.3*w) return end local z=k(t,{1.0,0,2.4,1}) shot(V(.6,2.6,-25.5),V(-.25+.25*z,1.75-.1*z,-35),5.6-.9*z)
end
-- 11. "Tres años sentado encima." He stands up slowly. Has anybody seen it?
scene[11]=function(t) FOC=V(0,0,-35) LOW=true build(0,1,false) under() local u=k(t,{0,0,.7,1}) st(m,{x=CX-2.1,z=CZ+.9,g=G_,yaw=pi,y=-.9*(1-u),lean=.55*(1-u)+k(t,{1.0,0,1.5,.05,2.6,.02}),pitch=k(t,{0,-.2,.6,.05}),turn=k(t,{0,-.2,.7,0,.95,.5,1.45,.5,1.75,-.5,2.25,-.5,2.5,-.1}),twist=k(t,{.7,0,1,.2,1.45,.2,1.8,-.2,2.3,-.2,2.6,0}),tilt=k(t,{1.5,0,2,.08})}) pv(tab,TX-2.35,G_,TZ-1.2) pv(cereal,TX-2.25,TTOP,TZ-1.05,.4)
 both(m,mix(lo(m,1),at(m,1,.32,.35,.9,-.55,.75,.1,.1,.1,-1),k(t,{.3,0,.8,1})),mix(at(m,-1,.45,-.2,.85,-.7,.3,.3,0,.1,-1),at(m,-1,.95,-.35,.8,.2,-.2,.9,0,-.9,-.3),k(t,{1.45,0,1.8,1,2.2,1,2.55,.2}))) face.EyeUpperLidRaiser=.8 face.OuterBrowRaiser=.9 face.LipCornerDown=.5 face.EyesLookLeft=k(t,{.8,0,.95,1,1.45,1,1.6,0}) face.EyesLookRight=k(t,{1.5,0,1.7,1,2.25,1,2.4,0}) setFace()
 shot(V(-.5,4.9,-20.5),V(-.55,3.6,-35),7.4)
end
-- 12. No voice. He moves the chair, steps on the button, and the town comes back: the street, and the wheels of the mayor.
local T12=1.45 local T12b=4.05
scene[12]=function(t) if t<T12 then FOC=V(0,0,-35) LOW=true build(0,1,false) local sl=1-(1-math.clamp((t-.1)/.6,0,1))^3 pv(chair,CX+2.2*sl,G_,CZ-.3*sl,pi-.35*sl) pv(tab,TX-2.35,G_,TZ-1.2) pv(cereal,TX-2.25,TTOP,TZ-1.05,.4) local pr_=k(t,{1.12,0,1.22,1}) pv(regen,CX,G_-.06-.14*pr_,CZ+.4,pi)
  local up=k(t,{.55,0,.85,1,1.05,1,1.2,0}) local fw=k(t,{.5,0,1.2,1}) under()
  local x,z=CX-1.75,CZ+.3 body(m,{x=x+.45*fw,z=z,y=G_-.1*fw,yaw=pi-.45,lean=.1+.1*up,pitch=-.14,turn=-.05,feet={[1]={x=x-.1,y=G_,z=z,yaw=pi-.2},[-1]={x=x+1.35*fw-.1,y=G_+.9*up+.3*fw*(1-pr_*.45),z=z+.1,yaw=pi-.45}}}) both(m,at(m,1,1.25,-.25+.3*up,.5,.7,.2,.4,0,-1,0),at(m,-1,1.2,-.1+.35*up-.2*pr_,.6,.7,.3,.4,0,-1,0)) face.JawDrop=.15 face.OuterBrowRaiser=.7 setFace() shot(V(2.2,2.9,-26),V(.25,.95,-34.7),3.7)
 elseif t<T12b then local u=t-T12 FOC=V(-20,0,-20) build(u+.12,1,true) pv(chair,CX+2.2,G_,CZ-.3,pi-.35) st(m,{x=CX,z=CZ+.35,g=G_+.17,yaw=pi,lean=-.1,pitch=.3,turn=k(u,{.3,0,.7,.5,1.4,.4,1.8,-.4})}) local wv=.18*math.sin(u*6) both(m,at(m,1,1.3,.2+wv,.7,.65,.3,.6,0,1,-.25),at(m,-1,1.3,.2-wv,.7,.65,.3,.6,0,1,-.25)) st(ana,{x=-30,z=-9,yaw=.5,lean=-.1,pitch=.35}) both(ana,wide(ana,1),wide(ana,-1)) street(.6+u*.5)
 else local u=t-T12b FOC=V(-22,0,36) build(99,0,true) local r=ease((u-.55)/.25) local c=O*C(V(-22,CARY+WHEELY*r,36)*S)*A(0,pi*.78,0) jeep:PivotTo(c) wheelsIn(c,u) drive(c,{lean=-.05-.1*r,pitch=.12,turn=k(u,{0,-.5,.5,.4,.8,.5,1.15,-.3,1.35,-.2})}) feel(mayor,{OuterBrowRaiser=1,EyeUpperLidRaiser=1,JawDrop=k(u,{.3,0,.6,.8})}) shot(V(-20,7.5,64),V(-22,4.9,36),17) end
end
-- 13. "Todos abrazaron al alcalde." He does not understand a thing.
scene[13]=function(t) FOC=V(-22,0,12) build(99,0,true) local X,Z=-22,12 local hug=k(t,{0,.55,.45,1}) local sq=.07*math.sin(t*9)*hug
 st(mayor,{x=X,z=Z,yaw=pi,roll=sq,lean=-.03,pitch=.04,turn=k(t,{0,-.4,.5,-.3,.9,.45,1.5,.4,1.9,-.1,2.3,-.35,2.6,-.1}),tilt=k(t,{0,0,.9,.14,1.8,-.1})}) for _,s_ in {1,-1} do put(mayor,s_,mix(at(mayor,s_,.62,-.35,.95,0,-.2,.9,0,-.9,-.2),at(mayor,s_,.38,.02+.05*math.sin(t*4+s_),.95,-.1,.8,.5,0,.5,-.9),hug)) end feel(mayor,{OuterBrowRaiser=.9,LipCornerPuller=k(t,{1,0,2,.6}),JawDrop=k(t,{.3,0,.6,.35,1.2,0}),EyesLookLeft=.3})
 for i,q in {{leo,1,.0},{sol,-1,.3}} do local s=q[2] local M_=q[1] local w=k(t,{q[3],0,q[3]+.4,1}) local x=X+s*(1.72+1.0*(1-w)) local y=pi-s*1.12 local hop=.28*math.sin(math.pi*math.clamp((t-q[3])/.4,0,1))
  st(M_,{x=x,z=Z+.3,yaw=y,y=hop*.5,lean=.16*w,twist=.09*math.sin(t*2.3+i*2.2),roll=.05*math.sin(t*1.9+i),tilt=s*(.22+.1*math.sin(t*3.4+i*1.3))*w,pitch=-.04+.07*math.sin(t*2.1+i*2),turn=s*.28*w}) local pat=.16*math.max(0,math.sin(t*11+i*1.7))*k(t,{.9,0,1.2,1,2.1,1,2.4,0})
  put(M_,s,mix(at(M_,s,1.1,.5,.7,.3,.5,.8,-.3,0,-.9),at(M_,s,.5,.2,1.2,-.3,.2,.9,-.8,0,-.3),w)) put(M_,-s,mix(at(M_,-s,1.1,.5,.7,.3,.5,.8,-.3,0,-.9),at(M_,-s,.72,-.3+pat,1.25,-.15,0,1,-.9,0,-.2),w)) feel(M_,{EyeClosed=.9*w,LipCornerPuller=1}) end
 for i,q in {{ana,-4.0,-3.3,0},{mail,4.1,-3.2,.37}} do local M_=q[1] st(M_,{x=X+q[2],z=Z+q[3],yaw=pi+(q[2]>0 and .5 or -.5),lean=-.05,pitch=.15,tilt=.1*math.sin(t*5+i*2)}) local h=.15*math.sin(t*10+i*2.1) both(M_,at(M_,1,.95,1.15+h,.4,.15,1,0,0,.1,1),at(M_,-1,1.0,1.1-h*.6,.4,.2,1,0,0,.1,1)) feel(M_,{LipCornerPuller=1,JawDrop=.5}) end
 shot(V(X+.3,5.8,Z+18),V(X,4.4,Z),10.2)
end
-- 14. "Yo volví a sentarme a desayunar." He pulls the chair back, over the button, and sits.
local function steps(u,n,a,b) local f={} for s_=1,2 do local d,lift=0,0 for j=1,n do local q0=((j-1)*2+s_-1)/(2*n) local w=math.clamp((u-q0)*2*n,0,1) d+=ease(w)/n if w>0 and w<1 then lift=math.sin(w*pi)*.05 end end f[s_]={a+(b-a)*d,lift} end return f end
scene[14]=function(t) FOC=V(0,0,-35) build(99,0,false) local w=k(t,{.25,0,1.0,1}) pv(chair,CX+1.7*(1-w),G_,CZ-.3*(1-w),pi-.35*(1-w)) local dn=k(t,{1.15,0,1.75,1})
 if t<1.15 then local sf=steps(math.clamp((t-.2)/.85,0,1),2,CX+1.55,CX-.1) local bx=(sf[1][1]+sf[2][1])/2 body(m,{x=bx,z=CZ+1.55,y=G_,yaw=pi-.15,feet={[1]={x=sf[1][1]-.1,y=G_+sf[1][2],z=CZ+1.6,yaw=pi-.3},[-1]={x=sf[2][1]+.1,y=G_+sf[2][2],z=CZ+1.45,yaw=pi+.15}},lean=.22*k(t,{0,.6,.3,1,.9,1,1.15,.3}),pitch=-.1,turn=k(t,{0,.1,.5,.2,1.1,0})}) both(m,mix(at(m,1,1.0,-.75,-.35,.1,-.7,-.6,-.6,0,.4),at(m,1,.9,-.5,.8,0,0,1,0,-1,0),k(t,{.95,0,1.15,1})),mix(at(m,-1,1.0,-.75,-.35,.1,-.7,-.6,-.6,0,.4),at(m,-1,.9,-.5,.8,0,0,1,0,-1,0),k(t,{.95,0,1.15,1})))
 else local e=k(t,{1.7,0,2.0,0,2.7,.75}) local sf=steps(dn,1,CZ+1.55,CZ+.1+1.08) sit(m,CX,CZ+.1+1.45*(1-dn),G_,pi,.98+2.2*(1-dn)*.67,{feet={[1]={x=CX-.2-.0,y=G_+sf[1][2],z=sf[1][1]+.05,yaw=pi-.2},[-1]={x=CX+.18,y=G_+sf[2][2],z=sf[2][1]-.1,yaw=pi+.24}},lean=.3*math.sin(dn*pi)+.05*dn,pitch=-.05,turn=k(t,{1.2,0,1.9,.25,2.5,0}),tilt=.06}) local a=on(TX+.25,TTOP+.82,TZ-.15,.55,-.55,.2,.2,-.6,-.7,1) local b=at(m,1,.62,.62,1.05,-.75,.15,-.35,0,-.5,-.9) b[4]=1.1 both(m,mix(at(m,1,.9,-.5,.8,0,0,1,0,-1,0),mix(a,b,e),k(t,{1.5,0,1.9,1})),at(m,-1,.72,-.62,.95,-.25,-.35,.8,-.2,-.9,-.1)) end
 if t>1.85 then spoonIn(m,.15,k(t,{1.7,0,2.0,0,2.7,.75})) else spoon.CFrame=C(V(TX+.1,TTOP+.75,TZ+.15)*S)*A(0,.4,1) end
 face.LipCornerPuller=.9 face.OuterBrowRaiser=.3 blinks(t,{.6,1.6}) setFace() shot(V(.3,4.6,-16.5),V(-.1,4.9,-36),9.4)
end
-- 15. No voice. The wall falls again. Everybody turns to look at the mayor.
local T15=1.35
scene[15]=function(t) if t<T15 then FOC=V(0,0,-35) local u=t-.22 build(99,u<0 and 0 or falling(u)-.1*math.max(0,1-u/.25),false) DUSTY=u>FALLT-.03 and u<FALLT+.16 breakfast({lean=.05,pitch=.02,turn=k(t,{.9,0,1.05,.3,1.35,.3})},k(t,{0,.75,.35,1,1.35,1})) face.JawDrop=k(t,{0,.35,.3,.45,.45,0}) face.EyeUpperLidRaiser=k(t,{.9,0,1,1}) face.OuterBrowRaiser=k(t,{.9,0,1,1}) setFace() local s=shake(u,FALLT) shot(V(.3,4.6+s,-16.5),V(-.1,4.9+s,-36),9.4)
 else local u=t-T15 FOC=V(-22,0,12) build(99,1,false) local X,Z=-22,12 st(mayor,{x=X,z=Z,yaw=pi,lean=-.04-.1*k(u,{.45,0,.7,1}),pitch=.02,turn=k(u,{0,0,.4,0,.65,.5,1.0,.5,1.25,-.5,1.55,-.5,1.85,0})}) for _,s_ in {1,-1} do put(mayor,s_,mix(at(mayor,s_,.38,.02,.95,-.1,.8,.5,0,.5,-.9),at(mayor,s_,1.0,.62+.05*math.sin(u*13+s_),.75,.25,.95,.25,0,.1,1),k(u,{.5,0,.75,1}))) end feel(mayor,{LipCornerPuller=k(u,{0,1,.3,0}),LipCornerDown=k(u,{.3,0,.6,.9}),OuterBrowRaiser=1,EyeUpperLidRaiser=.7})
  for i,q in {{leo,2.9,.9},{sol,-2.9,.9},{ana,-4.0,-3.0},{mail,4.1,-3.0}} do local M_=q[1] local y=yawTo(q[2],q[3],0,0) local w=k(u,{.32+.02*i,0,.55+.02*i,1}) st(M_,{x=X+q[2],z=Z+q[3],yaw=pi+(y-pi+(y<0 and 2*pi or 0))*.6,lean=.2*w,pitch=-.03-.1*k(u,{.9+.1*i,0,1.15+.1*i,1}),tilt=(i%2==0 and .2 or -.2)*k(u,{.6+.1*i,0,.95+.1*i,1}),turn=(q[2]>0 and 1 or -1)*(-.75+1.25*w)}) both(M_,mix(lo(M_,1),hip(M_,1),w),mix(lo(M_,-1),hip(M_,-1),w)) feel(M_,{BrowLowerer=w,LipCornerDown=w}) end shot(V(X+.3,5.8,Z+18),V(X,4.4,Z),10.2) end
end
-- 16. "¿Se lo digo?" The spoon in his mouth, and his eyes.
scene[16]=function(t) FOC=V(0,0,-35) build(99,1,false) breakfast({lean=k(t,{0,.06,2.8,.08}),pitch=.03,turn=k(t,{0,.25,.5,.2,.8,-.2,1.3,-.2,1.7,0,2.8,0}),tilt=k(t,{1.5,0,2,.1,2.8,.05})},k(t,{0,1,1.35,1,1.9,.5,2.8,.5}),function() return mix(at(m,-1,.72,-.62,.95,-.25,-.35,.8,-.2,-.9,-.1),at(m,-1,.95,-.1,.95,.3,.3,.8,0,.9,-.3),k(t,{.55,0,.85,.5,1.25,.5,1.6,1,2.3,1,2.75,0})) end)
 face.EyesLookLeft=k(t,{0,.9,.55,.9,.7,0}) face.EyesLookRight=k(t,{.6,0,.75,.9,1.3,.9,1.5,0}) face.OuterBrowRaiser=k(t,{0,.6,1.6,.3,1.8,1,2.8,.8}) face.CheekPuff=k(t,{1.3,.3,1.6,0}) face.LipCornerPuller=k(t,{1.6,0,2.0,1}) face.EyeUpperLidRaiser=k(t,{1.6,0,1.9,.8}) blinks(t,{1.55,2.2}) setFace() local z=k(t,{0,0,2.8,1}) shot(V(.35,4.5,-22.5+1.2*z),V(-.1,3.75,-35),6.0-.5*z)
end

-- TEST SHOTS of the grandfather story (17-22): light with a feeling, a camera that goes with somebody, things seen in a hand or in a look
local flash,hammer=pr("Flash"):FindFirstChild("Body",true),pr("Hammer"):FindFirstChild("Body",true) local RAY=Instance.new("Part") RAY.Anchored=true RAY.CanCollide=false RAY.Transparency=1 RAY.Size=V(.2,.2,.2) RAY.CFrame=away RAY.Parent=workspace
local SPOT=Instance.new("SpotLight") SPOT.Face=Enum.NormalId.Front SPOT.Angle=46 SPOT.Range=60 SPOT.Brightness=9 SPOT.Color=Color3.fromHex("fff0c4") SPOT.Shadows=true SPOT.Parent=RAY
local a0,a1=Instance.new("Attachment",RAY),Instance.new("Attachment",RAY) a1.Position=V(0,0,-9*S) local CONE=Instance.new("Beam") CONE.Attachment0=a0 CONE.Attachment1=a1 CONE.FaceCamera=true CONE.Width0=.3*S CONE.Width1=4.6*S CONE.Segments=12 CONE.LightEmission=1 CONE.LightInfluence=0 CONE.Color=ColorSequence.new(Color3.fromHex("fff0c4")) CONE.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(.5,.93),NumberSequenceKeypoint.new(1,1)}) CONE.Parent=RAY
local FILL=Instance.new("Part") FILL.Anchored=true FILL.CanCollide=false FILL.Transparency=1 FILL.Size=V(1,1,1) FILL.Parent=workspace local FL=Instance.new("PointLight",FILL) FL.Enabled=false
OFF=function() SPOT.Brightness=9 SPOT.Angle=46 flash.CFrame=away hammer.CFrame=away RAY.CFrame=away SPOT.Enabled=false CONE.Enabled=false FL.Enabled=false sun.DepthOfFieldEffect.NearIntensity=0 sun.DepthOfFieldEffect.InFocusRadius=40 end
-- the light of a scene, after the usual one. key and rim: {brightness, colour}; fill: {place, brightness, colour, range}
-- classic skies by Gamefreak1109: Broken Sky (64668371), Winterness (64668606), Starry Night (64669546). Order: Bk Dn Ft Lf Rt Up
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
-- a hand that aims: the thing it holds looks at a point
local function aim(M_,s,x,y,z,tx,ty,tz,on_) local c=M_.UpperTorso.CFrame local pos=c*V(s*x*S,y*S,-z*S) local to=V(tx,ty,tz)*S local a=(to-pos).Unit local p=(c.RightVector*-s) p=(p-a*p:Dot(a)).Unit put(M_,s,{pos,p:Cross(a)*s,p,1.1}) local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame local b=h*V(0,-.28*S,0) flash.CFrame=CFrame.lookAt(b,to)*C(0,0,-.3*S) RAY.CFrame=flash.CFrame*C(0,0,-.62*S) SPOT.Enabled=on_ CONE.Enabled=on_ end
local function bare() pv(chair,0,-900,0) pv(tab,0,-900,0) pv(cereal,0,-900,0) pv(regen,0,-900,0) end
-- two feet that turn one after the other, each lifted. Y: {second it starts, angle...} pairs of the body angle
local function turnFeet(x,z,t,Y,first) local f={} for _,s in {1,-1} do local a,up=Y[1][2],0 for i=2,#Y do local o=Y[i][1]+(s==(first or 1) and 0 or .2) local u=ease((t-o)/.22) a+=(Y[i][2]-a)*u if u>0 and u<1 then up=.16*math.sin(u*pi) end end local c_=V(math.cos(a),0,-math.sin(a)) local b_=V(math.sin(a),0,math.cos(a)) local p=V(x,0,z)+c_*(s*.1)+b_*(s==1 and 0 or .14) f[s]={x=p.X,y=gy(x,z)+up,z=p.Z,yaw=a-s*.24} end return f end
local function stf(M_,q,f) q.g=q.g or gy(q.x,q.z) q.y=q.g q.feet=f body(M_,q) end
-- 17. Night. Over the boy's shoulder: grandpa stands still with the light hanging; he feels the look and starts to search. That is the clue
scene[17]=function(t) FOC=V(.8,0,-23) LOW=2 build(0,1,false) bare()
 st(m,{x=-.95,z=-32.4,g=G_,yaw=pi-.12,lean=k(t,{0,.02,1.2,.02,2.0,.1}),turn=k(t,{0,-.1,1.4,-.12,2.1,-.02}),tilt=k(t,{1.5,0,2.2,-.1})}) put(m,1,lo(m,1)) put(m,-1,lo(m,-1))
 local w=k(t,{.95,0,1.25,1}) local sw=math.max(0,t-1.3) local s_=math.sin(sw*4.2)
 stf(abu,{x=.95,z=-23,yaw=k(t,{0,-1.45,.55,-1.45,.82,-.1,1.15,-.1,1.5,-.95}),lean=k(t,{0,.1,.8,.0,1.0,-.02,1.4,.62,2.8,.66}),pitch=k(t,{0,-.25,.55,-.25,.8,.08,1.05,.08,1.4,-.2}),turn=k(t,{0,-.1,.5,-.1,.68,.5,.95,.1,1.15,.1,1.45,0})+.3*s_*w,tilt=k(t,{0,.08,.8,0})},turnFeet(.95,-23,t,{{0,-1.45},{.5,-.1},{1.1,-.95}},-1))
 put(abu,-1,mix(lo(abu,-1),at(abu,-1,1.3,.1,.5,.7,-.2,.4,0,-1,-.1),w)) local tx,tz=3.0+1.5*s_*w,-25.2 aim(abu,1,.75+.1*w,-.75+.35*w,.55+.35*w,k(t,{0,2.2,.55,2.2,.9,.6})*(1-w)+tx*w,0,k(t,{0,-23.3,.9,-25.5})*(1-w)+tz*w,true) feel(abu,{InnerBrowRaiser=1,BrowLowerer=.3*w})
 local z=k(t,{0,0,2.8,1}) shot(V(.95-.15*z,5.3,-39.2+.7*z),V(.35,3.5,-23),6.4) MOOD=NIGHT({focus=V(.9,3,-23),sharp=4,near=.35,far=.25,rim={6,"8fb0ff",V(7,11,-14),V(0,3,-27)},key={1.1,"7f9cf0",V(-6,9,-40),V(0,3,-27)}}) end
-- 18. Sunset, from the floor: he mends the chair, always the same one
scene[18]=function(t) FOC=V(CX+.8,0,CZ) LOW=2 build(0,1,false) bare() local hit={.42,.84,1.26} local f_=0 local up=k(t,{0,.2,.2,1,.42,0,.62,.9,.84,0,1.04,1,1.26,0,1.5,.15,2.2,.1}) for _,b in hit do if t>b then f_=math.exp(-(t-b)*13)*math.sin((t-b)*50) end end
 pv(chair,CX,G_+.03*math.abs(f_),CZ,pi-.35,0,.025*f_) local GX,GZ=CX+2.45,CZ+.15
 st(abu,{x=GX,z=GZ,g=G_,yaw=pi/2+.25,y=-.95,lean=.42-.16*up+k(t,{1.5,0,1.9,-.18}),pitch=-.18+.1*up+k(t,{1.5,0,1.9,.15}),turn=k(t,{0,0,1.5,0,1.85,.35,2.2,.35}),tilt=k(t,{0,.1,1.5,.1,1.9,-.08})}) put(abu,-1,on(CX+1.1,G_+1.35,CZ+.75,-1,-.2,.1,0,-1,0,1))
 local hp=V(CX+1.3,G_+1.42+1.7*up,CZ-.1) local dir=V(-1,-.12+1.7*up,0).Unit -- the handle goes from his fist to the seat
 local wipe=k(t,{1.45,0,1.8,1}) put(abu,1,mix({hp*S,V(-.5,-.6,0),V(0,0,1),1.1},at(abu,1,.35,1.25,.75,-.8,.3,.1,0,.1,-1),wipe)) local h=abu.RightHand.CFrame*V(0,-.28*S,0) if wipe>0 then dir=dir:Lerp(V(-.2,1,.4),wipe).Unit end local x_=dir:Cross(V(0,0,1)).Unit hammer.CFrame=CFrame.fromMatrix(h+dir*.36*S,x_,dir:Cross(x_),dir)
 feel(abu,{EyeClosed=k(t,{1.5,0,1.7,.8,2.0,.8}),BrowLowerer=k(t,{0,.7,1.5,.7,1.8,0}),LipCornerPuller=k(t,{1.5,0,1.8,.9})})
 shot(V(CX-1.4,.95+.02*f_,CZ+8.2),V(CX+1.3,2.35,CZ),5.1) cam.CFrame*=A(0,0,.07) MOOD=DUSK({focus=V(CX+1,2.5,CZ),sharp=3,near=.2,far=.35,rim={9,"ff8a3a",V(CX+5,6,CZ-8),V(CX+1,2.6,CZ)},key={1.5,"ffd9b0",V(CX-4,5,CZ+8),V(CX+1,2.6,CZ)}}) end
-- 19. Morning, with the boy's eyes: the bowl comes to the table and the old man bends to look at him
scene[19]=function(t) FOC=V(-1.8,0,-32.4) LOW=2 build(0,1,false) local e=ease(t/.55) local bx,by,bz=TX+.15,TTOP+1.1*(1-e),TZ+.05+.7*(1-e) pv(chair,0,-900,0) pv(cereal,bx,by,bz,.4) local l=k(t,{.6,0,1.2,1}) st(abu,{x=-2.05,z=-31.9,g=G_,yaw=-.3,lean=.3+.22*l,pitch=k(t,{0,-.3,.55,-.3,1.1,.22}),turn=k(t,{0,-.1,1.2,.1}),tilt=k(t,{.6,0,1.25,.2,2.4,.16})})
 local c_=V(bx,by,bz) local gone_=k(t,{.6,0,1.05,1}) put(abu,1,mix({(c_+V(.84,.2,.1))*S,V(-.3,-.2,-1),V(-1,0,.1),1.1},on(TX+1.02,TTOP+.26,TZ+.62,.2,-.1,-1,0,-1,0,1.1),gone_)) put(abu,-1,mix({(c_+V(-.84,.2,.1))*S,V(.3,-.2,-1),V(1,0,.1),1.1},on(TX-.9,TTOP+.26,TZ+.62,-.2,-.1,-1,0,-1,0,1.1),gone_))
 feel(abu,{InnerBrowRaiser=.5,LipCornerPuller=k(t,{.6,.2,1.2,1}),OuterBrowRaiser=k(t,{.6,0,1.1,.6}),EyeClosed=k(t,{1.5,0,1.57,1,1.64,1,1.75,0})})
 local z=k(t,{.5,0,1.4,1}) shot(V(.15,4.5,-36.6),V(-1.75,3.55+.3*z,-32.6),4.1-.4*z) MOOD={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.16,rim={5,"ffe0a8",V(4,9,-27),V(-2,4,-32)},key={.7,"fff0d8",V(2,6,-39),V(-2,4,-32)},haze={.28,1.2,"ffeccc","f4cfa0"},focus=V(-2,4,-32.4),sharp=2.5,near=.15,far=.35} end
-- 20. From the floor, behind the chair: the spoon falls, his face comes down between his knees, and he sees what was under him
scene[20]=function(t) FOC=V(CX,0,CZ) LOW=2 build(0,1,false) local d=k(t,{.45,0,1.05,1}) local q={lean=.1+1.95*d,pitch=-.15-.5*d,turn=k(t,{1.1,0,1.3,.1}),tilt=k(t,{1.2,0,1.5,.14}),feet={[1]={x=CX-.4-.55*d,y=G_+.12*math.sin(d*pi),z=CZ+1.3-.25*d,yaw=pi-.05-.25*d},[-1]={x=CX+.4+.55*d,y=G_+.12*math.sin(d*pi),z=CZ+1.3-.25*d,yaw=pi+.05+.25*d}}} sit(m,CX,CZ+.1,G_,pi,.98,q)
 both(m,mix(at(m,1,.8,-.6,.9,-.1,-.4,.9,-.1,-.9,-.1),on(CX-1.4,G_+.85,CZ+1.6,.2,-.9,-.3,.9,0,-.3,1.2),d),mix(at(m,-1,.8,-.6,.9,-.1,-.4,.9,-.1,-.9,-.1),on(CX+1.4,G_+.6,CZ+1.6,-.2,-.9,-.3,-.9,0,-.3,1.2),d))
 do local u=math.clamp(t/.3,0,1) local y=u<1 and 2.2-1.75*u*u or .45+.35*math.abs(math.sin((t-.3)*13))*math.exp(-(t-.3)*6) local x=k(t,{.3,CX-.1,.8,CX+.2}) spoon.CFrame=C(V(x,y+.06,CZ+1.2)*S)*A(0,1+5*math.min(t,.8),0)*A(0,0,(1-u)*5) end
 local z=k(t,{1.05,0,1.35,1}) face.OuterBrowRaiser=z face.EyeUpperLidRaiser=z face.JawDrop=k(t,{1.05,0,1.35,.55,2.4,.65}) face.EyesLookUp=.3*z face.BrowLowerer=.4*(1-z) blinks(t,{1.0,1.7}) setFace()
 local y=k(t,{0,0,2.4,1}) pv(regen,CX,G_-.06,CZ-.1,0) shot(V(CX-.1,.98,CZ-1.45+.15*y),V(CX,.82,CZ+1.2),2.35-.25*y) MOOD={clock=9.5,sun=2.2,amb="6e6a78",out="8a8690",tint="fff2e4",exp=.35,con=.14,sat=.16,rim={4,"ffe2b4",V(4,7,CZ+9),V(CX,1,CZ)},key={1,"ffe8d0",V(-4,3,CZ-7),V(CX,1,CZ)},haze={.25,1,"ffeccc","f4cfa0"},fill={V(CX,G_+.9,CZ-.5),k(t,{1.05,.15,1.4,.6}),"ff5040",3},focus=V(CX,1.1,CZ+k(t,{.9,-.2,1.25,1.0})),sharp=.9,near=.35,far=.4} end
-- 21 and 22. Dusk in the street. "Ya sé. Yo lo puse ahí." His face over the boy's shoulder; then the boy
local function two(t) build(0,1,false) bare() st(m,{x=-1.0,z=-12.7,yaw=0,lean=k(t,{0,.1,.6,.06,1.6,.05,1.95,-.07,2.8,-.05,3.5,-.1,4.6,.1}),pitch=k(t,{0,.05,1.2,.02,1.7,.02,2.1,.1,3.0,.08,3.6,.1,4.6,-.12}),turn=k(t,{0,.1,.9,-.12,1.9,-.14,2.3,-.2,3.2,-.1,4.6,-.16}),tilt=k(t,{1.6,0,2.2,-.1,3.2,-.02,4.5,.12}),roll=k(t,{1.6,0,2.1,.04,4.6,-.03})}) local u=k(t,{1.6,0,2.0,1,3.0,.7,3.6,1,4.6,0}) for _,s in {1,-1} do put(m,s,mix(lo(m,s),at(m,s,1.0,-.75,.55,.1,-.8,.5,-.8,0,-.3),u*.2)) end end
local STREET=function(q) return NIGHT({clock=18.3,amb="6c6690",out="7a7298",tint="ffe6dc",exp=.2,rim={7,"ff9468",V(5,7,-22),V(0,4,-14)},key={1.1,"9fb0ff",V(-4,7,-6),V(0,4,-14)},haze={.34,1.6,"8a6a90","d0785a"},fill={V(.2,4.4,-11.6),.5,"ffd8a8",5},focus=q,sharp=1.6,near=.3,far=.4}) end
scene[21]=function(t) FOC=V(0,0,-14) two(t) st(abu,{x=.45,z=-14.6,yaw=pi-.22,lean=k(t,{0,.1,1.3,.1,1.9,.2}),pitch=k(t,{0,-.3,.45,-.34,.95,.0,2.8,.04}),turn=k(t,{0,.35,.5,.3,1.0,0}),tilt=k(t,{.9,0,1.5,.12,2.8,.15})}) aim(abu,1,.7,-.75,.6,-.3,0,-13.2,true)
 local r=ease((t-1.35)/.5) put(abu,-1,mix(lo(abu,-1),{(m.UpperTorso.CFrame*m.UpperTorso.RightShoulderRigAttachment.Position)+V(.62,-.8,-.05)*S,V(-.25,.1,1),V(-1,-.1,0),1.1},r)) feel(abu,{InnerBrowRaiser=1,BrowLowerer=.15,EyesLookDown=k(t,{0,.8,.6,.8,.85,0}),LipCornerPuller=k(t,{1.4,0,2.0,.55}),JawDrop=math.max(talk(t,.95,1.5),talk(t,1.7,2.5)),EyeClosed=k(t,{.6,0,.7,1,.78,1,.9,0,2.1,0,2.17,1,2.24,1,2.34,0})})
 local z=k(t,{0,0,2.8,1}) shot(V(-.25+.1*z,5.5,-7.6-.5*z),V(.22,4.2,-14.6),3.7-.35*z) MOOD=STREET(V(.45,4.3,-14.4)) end
scene[22]=function(t) FOC=V(0,0,-14) two(t+2.8)
 face.InnerBrowRaiser=k(t,{.2,0,.6,1}) face.OuterBrowRaiser=k(t,{0,.8,.5,.9,1.3,.1}) face.JawDrop=k(t,{0,.1,.45,.45,1.1,.35,1.5,.08}) face.EyeUpperLidRaiser=k(t,{0,.3,.4,.9,1.2,.2}) face.LipCornerDown=k(t,{.7,0,1.3,.9}) face.EyesLookDown=k(t,{1.1,0,1.4,.7}) blinks(t,{1.0}) setFace()
 local z=k(t,{0,0,1.8,1}) shot(V(-1.45,4.2,-17.2+.4*z),V(-1.0,4.5,-12.7),2.1-.25*z) MOOD=STREET(V(-1.0,4.4,-13.1)) MOOD.fill={V(-.4,4.2,-15.6),.12,"ffd8a8",5} MOOD.rim={2.2,"ffa070",V(5,6,-18),V(-1,4,-12.7)} end
-- "LO QUE SE ARREGLA" (23-43). What is repaired goes back to its first day. HF is a finished house, HC the boy's home, where nothing is repaired
local satch,frame=pr("Satchel"),pr("Frame") local hx=Color3.fromHex
local DAY=function(t) local q={clock=14.6,sun=2.5,amb="8c93a4",out="98a0b2",top="2e1804",tint="fff6e9",exp=-.05,con=.12,sat=.18,rim={4,"ffe9c0"},key={.6,"fff4e0"},haze={.2,.8,"a8d2fb","d8e6f4"}} for n_,v in t or {} do q[n_]=v end return q end
-- drawings made by players, stuck on a door: Petar's drawing #1 (80294147970902, Miffy_2010), casa (14570462980, nickzin_dosCria), my art (3698289189, BillyBobbyPie), five (13937662078, yourmustang)
local DRAW={} for i,q in {{80294147970902,-.75,6.1,2.3,.05},{14570462980,1.35,6.6,1.6,-.09},{3698289189,-.55,4.35,1.5,-.06},{13937662078,1.1,5.05,1.7,.08}} do local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.Color=hx("fbf7ec") p.Material=Enum.Material.SmoothPlastic p.Size=V(q[4],q[4]*.8,.03)*S p.CFrame=away p.Parent=workspace local d=Instance.new("Decal",p) d.Face=Enum.NormalId.Back d.Texture="rbxthumb://type=Asset&id="..q[1].."&w=420&h=420" DRAW[i]={p=p,q=q} end
-- a crack by dipsyxlipsy (125856683358107)
local CRACK=Instance.new("Part") CRACK.Anchored=true CRACK.CanCollide=false CRACK.Transparency=1 CRACK.Size=V(5.2,5.2,.02)*S CRACK.CFrame=away CRACK.Parent=workspace do local d=Instance.new("Decal",CRACK) d.Face=Enum.NormalId.Back d.Texture="rbxthumb://type=Asset&id=125856683358107&w=420&h=420" d.Transparency=.15 end
-- the two photos: a little stage inside the frame, with the same actors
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
-- c: middle of the picture; it is seen from its +Z
local function pic(i,c) PHOTO[i].p.CFrame=c*C(0,0,.035*S) FR[i]:PivotTo(c*FRMID:Inverse()) end
local function ham(M_,s,dir,side) local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.28*S,0) dir=dir.Unit local x_=dir:Cross(side or V(0,0,1)).Unit hammer.CFrame=CFrame.fromMatrix(h+dir*.36*S,x_,dir:Cross(x_),dir) end
local function off(q) q:PivotTo(away) end
local function home() WHOLE=true LOW=2 build(0,1,false) off(regen) end
local function townOK() build(99,0,true) for _,q in {regen,chair,tab,cereal} do off(q) end end
local HN=function(t) local q={sun=.28,exp=.42,sat=.02} for n_,v in t do q[n_]=v end return NIGHT(q) end
-- 23. A garage door full of drawings. One knock, and it is a new door: the drawings are gone
for _,p in workspace.Town:GetChildren() do if p:IsA("BasePart") and (p.Size-V(1,1.2,2)*S).Magnitude<.1 and (p.Position/S-V(-15.2,1.6,-20.8)).Magnitude<4.5 then p.Parent=nil end end -- a pile of blocks where they stand
scene[23]=function(t) local DX,W=-13.4,-25.8 FOC=V(DX+1,0,W+2) townOK() local hit=1.25 local sh=t>hit and math.exp(-(t-hit)*9)*math.sin((t-hit)*60) or 0
 for i,d in DRAW do local q=d.q local u=t>hit+.05*i and 1 or 0 d.p.CFrame=u==0 and C(V(DX+q[2]*1.15,q[3]-.35,W+.06)*S)*A(0,0,q[5]) or away end
 if t<=hit then CRACK.CFrame=C(V(DX+.1,6.3,W+.03)*S)*A(0,0,.5) end local r=k(t,{0,.55,.75,1,1.05,1,hit,0,1.6,.1,3,.1}) st(sol,{x=DX+2.75,z=W+2.35,yaw=.7,lean=.06+.1*(1-r),pitch=-.05,turn=k(t,{0,.1,1.5,.1,1.9,-.75,3,-.7}),tilt=.05}) local hp=V(DX+1.85,3.9+.75*r,W+.85+.55*r) put(sol,1,{hp*S,V(-.5,.35+.6*r,-.6),V(-.6,-.3,-.5),1.1}) ham(sol,1,V(-.55,.15+1.3*r,-.7+.5*r),V(1,0,0)) put(sol,-1,lo(sol,-1)) feel(sol,{LipCornerPuller=k(t,{1.4,.3,1.8,.9}),EyeClosed=k(t,{1.15,0,1.25,.8,1.4,0})})
 local l=k(t,{1.45,0,1.95,1}) st(ana,{x=DX+2.7,z=W+5.0,yaw=.5,lean=.02+.14*l,pitch=k(t,{0,.05,1.5,.02,2.2,-.1}),turn=k(t,{0,.1,1.2,.15,1.7,.3}),tilt=k(t,{0,.1,1.4,.05,2.2,-.15})}) put(ana,1,mix(lo(ana,1),at(ana,1,.75,.25,1.25,-.1,.5,1,-1,0,0),l)) put(ana,-1,mix(at(ana,-1,.3,-.15,.8,-.6,.4,.2,0,0,-1),at(ana,-1,.12,.95,.75,-.5,.7,.1,0,.1,-1),l)) feel(ana,{LipCornerPuller=k(t,{1.3,.9,1.7,0}),InnerBrowRaiser=k(t,{1.4,0,1.9,1}),LipCornerDown=k(t,{1.6,0,2.2,.8}),JawDrop=k(t,{1.35,.1,1.6,.6,2.4,.25}),OuterBrowRaiser=k(t,{1.2,0,1.5,.8})})
 local z=k(t,{0,0,3,1}) shot(V(DX-7.6+.4*z,4.7+.03*sh,W+8.2-.4*z),V(DX+1.3,4.2+.03*sh,W+2.2),9.0-.5*z) MOOD=DAY({focus=V(DX+1,4,W+2.5),sharp=5,near=.1,far=.12,key={1.1,"fff0d4",V(DX-4,8,W+10),V(DX+1,4,W+2)}}) end
-- 24. The mailman shakes his mended bag: nothing
local MX,MZ=-19,3
scene[24]=function(t) FOC=V(MX,0,MZ) townOK() local up=k(t,{0,1,1.25,1,1.6,0}) local sk=up*.16*math.sin(t*19)*k(t,{0,1,1.1,1,1.3,0}) st(mail,{x=MX,z=MZ,yaw=-pi/2-.38,lean=.06+.14*(1-up),pitch=k(t,{0,-.1,1.2,-.1,1.6,-.38,2.3,-.4}),turn=k(t,{0,.12,1.2,.1,1.7,0}),tilt=k(t,{0,.1,1.3,-.05,2.3,-.14})})
 local c=mail.UpperTorso.CFrame*C(V(0,-.45+.45*up+sk,-1.5)*S)*A(0,pi,0)*A(pi*.92*up+(1-up)*-.35,0,.1*math.sin(t*5)) local z_=satch:GetExtentsSize() satch:PivotTo(c*C(0,-.45*S,0)) for _,s in {1,-1} do put(mail,s,{(mail.UpperTorso.CFrame*C(V(s*.74,-.45+.45*up+sk,-1.5)*S)).Position,mail.UpperTorso.CFrame:VectorToWorldSpace(V(-s*.15,.2,-1)),mail.UpperTorso.CFrame:VectorToWorldSpace(V(-s,0,0)),1.1}) end
 feel(mail,{OuterBrowRaiser=k(t,{1.3,0,1.7,1}),InnerBrowRaiser=k(t,{1.4,0,1.8,1}),JawDrop=k(t,{1.4,.05,1.8,.4}),LipCornerDown=.5,BrowLowerer=.5*up}) local z=k(t,{0,0,2.3,1}) shot(V(MX+7.8-.6*z,3.9,MZ+3.9),V(MX,3.85,MZ),5.3-.3*z) MOOD=DAY({focus=V(MX+.5,4.2,MZ),sharp=2.5,near=.1,far=.12,key={1,"fff4e0",V(MX+8,7,MZ+8),V(MX,3.5,MZ)}}) end
-- 25. Ana and Leo mended their marriage: now they meet for the first time
local function chat(t,a,b) if t<a or t>b then return 0 end return math.min(1,(t-a)/.08,(b-t)/.1)*math.clamp(.24+.2*math.sin(t*31)+.16*math.sin(t*19+1)+.1*math.sin(t*47),0,.62) end -- two who talk while the narrator tells it: not his voice
scene[25]=function(t) local X,Z=-20,8 FOC=V(X,0,Z) townOK() local g=k(t,{.15,0,.55,1,1.9,1,2.3,.15}) local pump=.13*math.sin((t-.55)*13)*k(t,{.5,0,.65,1,1.5,1,1.8,0}) local bow=k(t,{1.5,0,1.85,1,2.3,.15})
 st(leo,{x=X-1.68,z=Z,yaw=-pi/2-.12,lean=.03+.26*bow,pitch=-.15*bow,tilt=k(t,{0,0,1,.08}),turn=.05}) st(ana,{x=X+1.68,z=Z,yaw=pi/2+.12,lean=.03+.24*bow,pitch=-.1*bow,tilt=k(t,{0,0,1,-.08}),turn=-.05}) local hp=V(X,3.55+pump,Z+.15)
 put(leo,1,mix(lo(leo,1),{(hp+V(-.13,0,.06))*S,V(1,0,.12),V(0,-.15,-1),.9},g)) put(ana,1,mix(lo(ana,1),{(hp+V(.13,0,-.06))*S,V(-1,0,-.12),V(0,-.15,1),.9},g)) put(leo,-1,at(leo,-1,.62,-.75,-.3,-.5,-.6,-.3,0,0,1)) put(ana,-1,at(ana,-1,.35,-.35,.75,-.7,.1,.2,0,0,-1)) feel(leo,{OuterBrowRaiser=.8,LipCornerPuller=.45,JawDrop=chat(t,.5,1.4)}) feel(ana,{OuterBrowRaiser=.6,LipCornerPuller=.5,JawDrop=chat(t,1.3,2.2)})
 local z=k(t,{0,0,2.6,1}) shot(V(X+3.4-.7*z,4.5,Z-11),V(X,4.2,Z),6.5-.3*z) MOOD=DAY({focus=V(X,4,Z),sharp=3,near=.1,far=.12,key={.45,"fff4e0",V(X+4,7,Z-10),V(X,3.5,Z)}}) end
-- 26. Nobody mended like grandpa. Sunset: three knocks on the table
local AX,AZ=1.2,-14 
local function bench() local x=AX+1.75 tab:PivotTo(C(V(x,gy(x,AZ),AZ+.5)*S)*A(0,.15,0)) return gy(x,AZ)+2.21 end
local AY=-(pi/2+.7)
scene[26]=function(t) FOC=V(AX,0,AZ) townOK() local top=bench() local up=k(t,{0,.3,.25,1,.45,0,.72,.95,.95,0,1.22,1,1.45,0,1.75,.35,2.2,.3}) local f_=0 for _,b in {.45,.95,1.45} do if t>b then f_=math.exp(-(t-b)*14)*math.sin((t-b)*55) end end
 st(abu,{x=AX-.35,z=AZ-.6,yaw=AY,lean=.36-.12*up,pitch=-.14+.06*up+k(t,{1.5,0,1.8,.15}),turn=k(t,{0,.05,1.5,0,1.9,.2}),tilt=k(t,{0,-.08,1.5,-.08,1.9,.06})}) local hp=V(AX+.72,top+.38+1.0*up,AZ+.75) put(abu,1,{hp*S,V(.8,-.2+.9*up,-.1),V(0,-.2,-1),1.1}) ham(abu,1,V(.95,-.08+1.5*up,-.15)) put(abu,-1,{V(AX+1.2,top+.14,AZ-.55)*S,V(.8,-.1,.4),V(0,-1,0),1.1})
 feel(abu,{LipCornerPuller=k(t,{1.3,.35,1.8,1}),BrowLowerer=k(t,{0,.5,1.5,.5,1.8,0}),EyesLookDown=.4}) shot(V(AX+2.6,2.9+.02*f_,AZ+8),V(AX+.45,3.6+.02*f_,AZ),5.4-.1*t) cam.CFrame*=A(0,0,-.05) MOOD=DUSK({focus=V(AX+.2,4,AZ),sharp=3,near=.15,far=.35,rim={9,"ff8a3a",V(AX-5,7,AZ-8),V(AX,4,AZ)},key={1.4,"ffd9b0",V(AX+5,6,AZ+8),V(AX,4,AZ)}}) end
-- 27. One day he puts the hammer down and lets it go
scene[27]=function(t) FOC=V(AX,0,AZ) townOK() local top=bench() local d=k(t,{0,.6,.8,0}) local let=k(t,{1.05,0,1.7,1}) local hp=V(AX+1.25,top+.13+.6*d,AZ+.7)
 st(abu,{x=AX-.1,z=AZ-.6,yaw=AY,lean=k(t,{0,.24,.8,.38,1.2,.38,2.2,.1}),pitch=k(t,{0,-.15,.9,-.34,1.6,-.36,2.3,-.2}),turn=k(t,{0,.1,1.4,.12,2.3,-.3}),tilt=k(t,{0,-.05,2.3,-.14})}) local a_={hp*S,V(.9,-.1,-.1),V(0,-1,-.1),1.1} put(abu,1,a_) ham(abu,1,V(.98,0,-.15),V(0,1-.8*d,1.2*d)) hammer.CFrame+=V(0,(top+.09+.6*d)*S-hammer.Position.Y,0) if let>0 then put(abu,1,mix(a_,lo(abu,1),let)) end put(abu,-1,mix({V(AX+1.35,top+.14,AZ-.5)*S,V(.8,-.1,.4),V(0,-1,0),1.1},lo(abu,-1),let))
 feel(abu,{InnerBrowRaiser=1,LipCornerDown=.7,EyesLookDown=.6,EyeClosed=k(t,{1.1,.2,1.5,.9,2.0,.9,2.3,.4})}) local z=k(t,{0,0,2.4,1}) shot(V(AX+2.6-.4*z,3.7,AZ+7),V(AX+.95-.3*z,3.3+.3*z,AZ),3.9-.2*z) MOOD=DUSK({sun=1.5,exp=-.08,sat=.08,focus=V(AX-.1,4.4,AZ+.2),sharp=2.2,near=.15,far=.4,rim={7,"ff8a3a",V(AX-5,7,AZ-8),V(AX,4,AZ)},key={.8,"e8c8d8",V(AX+5,6,AZ+8),V(AX,4,AZ)}}) end
-- 28. Breakfast on a lame chair: it tips, the bowl slides and he stops it
local function lame(r) chair:PivotTo(C(V(CX+.55,G_,CZ)*S)*A(0,0,r)*C(V(-.55,0,0)*S)*A(0,pi,0)) end
scene[28]=function(t) FOC=V(0,0,-35) home() local r=k(t,{0,0,.35,-.02,.62,-.24,.75,-.21,1.5,-.22,1.85,.0,2.0,-.03,2.5,0}) lame(-r) local sl=k(t,{.45,0,.95,1}) pv(cereal,TX+.1-.62*sl,TTOP,TZ+.15,.4) tab:PivotTo(C(V(TX,G_,TZ)*S)*A(0,0,.0))
 sit(m,CX+.6*r,CZ+.42,G_,pi,1.08-.25*math.abs(r),{roll=r*.9,lean=k(t,{0,.1,.6,0,1,.25,2.5,.12}),pitch=k(t,{0,0,.6,.1,1,-.1,1.7,0}),turn=k(t,{0,.1,.55,0,.9,.6,1.5,.6,2,0}),tilt=-r*1.1}) local b=V(TX+.1-.62*sl,TTOP+.35,TZ+.15) local c_=k(t,{.55,0,.95,1}) put(m,-1,at(m,-1,.8,-.6,.7,-.1,-.5,.6,0,-1,-.1)) put(m,1,mix(at(m,1,.75,-.1,1.0,-.1,.1,1,0,-1,0),{(b+V(.7,.05,.32))*S,V(-.7,-.1,-.5),V(-.9,0,-.3),1.1},c_)) do local s_=m.LeftHand.Position.X<m.RightHand.Position.X end
 face.OuterBrowRaiser=k(t,{.4,0,.65,1,1.6,.2}) face.JawDrop=k(t,{.4,.1,.6,.55,1.1,.1}) face.LipCornerDown=k(t,{1.2,0,1.7,.7}) blinks(t,{1.7,1.95}) setFace() st(abu,{x=-2.9,z=-38.6,g=G_,yaw=pi-.5,lean=.05,pitch=-.05,turn=k(t,{0,.1,.7,.1,1.1,-.45})}) put(abu,1,hip(abu,1)) put(abu,-1,lo(abu,-1)) feel(abu,{LipCornerDown=.3,InnerBrowRaiser=.8})
 shot(V(1.2,3.6,-25.4),V(-.55,2.75,-35),6.3) MOOD={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.16,rim={5,"ffe0a8",V(4,9,-43),V(0,3,-35)},key={1,"fff0d8",V(3,6,-25),V(0,3,-35)},haze={.3,1.3,"cfe0f0","f4dcb8"},focus=V(0,3,-34.5),sharp=3,near=.1,far=.3} end
-- 29. Ana measures him with her hand. "Otra vez": she should not have said that
scene[29]=function(t) local X,Z=-6,-13 FOC=V(X,0,Z) home() for _,q in {chair,tab,cereal} do off(q) end local oops=k(t,{1.55,0,1.85,1}) st(m,{x=X-1.15,z=Z,yaw=-pi/2-.35,lean=-.05,pitch=k(t,{0,.22,1.5,.25,2,.18}),turn=k(t,{0,0,1.9,0,2.3,.15}),tilt=k(t,{0,.05,1.9,0,2.3,.22})}) put(m,1,lo(m,1)) put(m,-1,lo(m,-1)) feel(m,{LipCornerPuller=k(t,{0,.9,1.6,.9,2.1,.1}),OuterBrowRaiser=.5,InnerBrowRaiser=k(t,{1.7,0,2.2,1})})
 st(ana,{x=X+1.45,z=Z-.1,yaw=pi/2+.3,lean=k(t,{0,.2,1.4,.24,1.8,-.06}),pitch=k(t,{0,-.15,1.5,-.15,1.9,.05}),turn=k(t,{0,0,1.7,0,2.0,-.45,2.7,-.4}),tilt=k(t,{0,-.12,1.5,-.1,1.9,.04})}) local top=m.Head.Position/S+V(.25,.82,.05) local h=k(t,{0,.55,.5,0,1.5,0}) put(ana,1,mix({(top+V(0,h,0))*S,V(-1,0,.1),V(0,-1,0),1.1},at(ana,1,.12,1.05,.72,-.6,.6,.1,0,.1,-1),oops)) put(ana,-1,mix(hip(ana,-1),at(ana,-1,.3,-.1,.8,-.6,.5,.2,0,0,-1),oops)) feel(ana,{LipCornerPuller=k(t,{0,1,1.5,1,1.8,0}),JawDrop=math.max(talk(t,.2,1.0),talk(t,1.25,1.6)),EyeUpperLidRaiser=oops,OuterBrowRaiser=.4+.6*oops})
 local z=k(t,{0,0,2.7,1}) shot(V(X-.6,4.0,Z+10.5-.8*z),V(X+.15,3.75,Z),5.4-.5*z) MOOD=DAY({focus=V(X,4,Z),sharp=3,near=.1,far=.14}) end
-- 30. At night he looks for the hammer, to mend the chair as a present
local function dark() home() tab:PivotTo(C(V(TX,G_,TZ)*S)) off(cereal) end
scene[30]=function(t) FOC=V(-1,0,-35) dark() local X,Z=.9,-35.6 off(chair) local sw=k(t,{0,-2.8,.7,-.6,1.3,-3.2,1.9,-1.9,2.5,-1.75}) st(m,{x=X,z=Z,g=G_,yaw=pi-.15+.18*sw/3,lean=k(t,{0,.12,1.3,.1,2.1,.28}),pitch=k(t,{0,-.05,1.4,0,2.1,-.18}),turn=-(sw+1.6)*.18,tilt=k(t,{0,.1,1.2,-.08,2.3,.08})}) aim(m,1,.62,-.15,1.15,sw,k(t,{0,.5,1.3,.7,2.0,TTOP+.3}),k(t,{0,-31,1.3,-31,2,-34.2}),true) put(m,-1,at(m,-1,.75,-.25,.85,.1,.1,1,0,-1,0)) feel(m,{OuterBrowRaiser=k(t,{1.7,.2,2.1,1}),JawDrop=k(t,{1.7,.05,2.2,.35}),BrowLowerer=k(t,{0,.4,1.6,.4,1.9,0})})
 pic(1,C(V(TX-.1,TTOP+.6,TZ-.1)*S)*A(0,1.35,0)*A(-.15,0,0)) local z=k(t,{0,0,2.5,1}) shot(V(-2.1,3.1,-26.5-.5*z),V(-.1,3.1,-35.4),5.4-.4*z) MOOD=HN({focus=V(.8,3.4,-35.4),sharp=3,near=.2,far=.25,rim={6,"8fb0ff",V(5,9,-43),V(.5,3,-35)},key={1.3,"7f9cf0",V(-6,8,-26),V(.5,3,-35)}}) end
-- 31. Over his shoulder: the light finds the photo and his hand takes it
scene[31]=function(t) FOC=V(TX,0,TZ) dark() off(chair) local g=k(t,{.1,0,.65,1}) local l=k(t,{.8,0,1.6,1}) local X,Z=-.75,-35.7 local y=yawTo(X,Z,TX,TZ) st(m,{x=X,z=Z,g=G_,yaw=y,lean=.16+.1*g-.1*l,pitch=-.2,turn=k(t,{0,-.15,1,.05}),tilt=-.05})
 local c=C((V(TX-.05,TTOP+.6,TZ-.15):Lerp(V(TX+.2,TTOP+1.0,TZ-.4),l))*S)*A(0,y+.35*(1-l)+.3,0)*A(-.15-.15*l,0,0) pic(1,c) put(m,-1,mix(at(m,-1,.7,-.3,.9,0,.1,1,-1,0,0),{c*V(-.5*S,-.25*S,-.03*S),c:VectorToWorldSpace(V(.5,.3,-.8)),c:VectorToWorldSpace(V(1,0,.1)),1.2},g)) put(m,1,lo(m,1)) SPOT.Enabled=true SPOT.Brightness=2 CONE.Enabled=false RAY.CFrame=CFrame.lookAt(V(X+1.5,5.5,Z-1.2)*S,c.Position)
 shot(V(X+2.45,4.75,Z+.35),V(TX+.35,TTOP+.9,TZ-.5),3.7-.6*l) MOOD=HN({focus=V(TX,TTOP+.7,TZ),sharp=1.8,near=.25,far=.45,key={1,"7f9cf0",V(4,8,-42),V(X,3,Z)},rim={3,"8fb0ff",V(-6,8,-28),V(X,3,Z)}}) end
-- 32. With his eyes: grandpa and him, and he is taller than now
scene[32]=function(t) FOC=V(TX,0,-36) dark() off(chair) off(tab) local X,Z=0,-36 st(m,{x=X,z=Z,g=G_,yaw=pi,lean=.1,pitch=-.2}) local b=m.UpperTorso.Position/S local c=C(V(X+.03*math.sin(t*1.3),b.Y+.3,Z+1.55)*S)*A(0,pi+.05*math.sin(t*1.1),0)*A(-.25,0,.03*math.sin(t*1.5)) pic(1,c) for _,s in {1,-1} do put(m,s,{c*V(s*.47*S,-.36*S,-.02*S),c:VectorToWorldSpace(V(-s*.35,.5,-.8)),c:VectorToWorldSpace(V(-s,0,0)),1.2}) end for _,n in {"Head","UpperTorso","LowerTorso"} do m[n].CFrame=away end SPOT.Enabled=true SPOT.Angle=60 SPOT.Brightness=.55 CONE.Enabled=false RAY.CFrame=CFrame.lookAt(c*V(.9*S,1.1*S,2.4*S),c.Position)
 local z=k(t,{0,0,2.8,1}) local e=c*V(0,.06*S,(1.95-.35*z)*S)/S shot(e,(c*V(0,-.04*S,0))/S,1.45-.4*z) MOOD=HN({focus=c.Position/S,sharp=.8,near=0,far=.5,key={.2,"7f9cf0"}}) end
-- 33. His face over the frame; and a light behind him
scene[33]=function(t) FOC=V(TX,0,TZ) dark() off(chair) off(tab) local X,Z=-.6,-34 local u=k(t,{1.0,0,1.5,1}) st(m,{x=X,z=Z,g=G_,yaw=pi,lean=.06,pitch=k(t,{0,-.24,.5,-.2,1.0,-.05,1.5,.05}),turn=k(t,{0,.05,1.0,0,1.5,.55}),tilt=k(t,{0,.08,.6,-.1,1.3,0})}) local c=m.UpperTorso.CFrame*C(V(0,-.25,-1.0)*S)*A(-.7,0,0) pic(1,c) for _,s in {1,-1} do put(m,s,{c*V(s*.47*S,-.2*S,-.03*S),m.UpperTorso.CFrame:VectorToWorldSpace(V(-s*.3,.3,-.9)),m.UpperTorso.CFrame:VectorToWorldSpace(V(-s,0,0)),1.2}) end feel(m,{InnerBrowRaiser=1,OuterBrowRaiser=k(t,{0,.3,.6,.9}),EyesLookDown=k(t,{0,.9,.9,.9,1.1,0}),JawDrop=k(t,{.2,0,.7,.35,1.2,.15}),EyesLookLeft=k(t,{1.0,0,1.15,.8}),EyeUpperLidRaiser=.4*u})
 local z=k(t,{0,0,1.8,1}) shot(V(X+.5,3.7,Z+6.3),V(X,3.7,Z),2.9-.25*z) MOOD=HN({focus=V(X,4,Z+.5),sharp=1.4,near=.2,far=.45,fill={V(X+.3,3.2,Z+1.9),.7,"ffe7c0",5},rim={4+3*u,"ffc98a",V(X+4,7,Z-7),V(X,4,Z)}}) end
-- 34. Grandpa comes out of the dark. "Hace ocho años te rompiste"
local function talkPair(t,T) end
scene[34]=function(t) FOC=V(0,0,-36) dark() off(chair) off(tab) st(m,{x=-1.0,z=-33.2,g=G_,yaw=-.1,lean=k(t,{0,0,2.7,.05}),pitch=k(t,{0,.15,.9,.18,1.4,-.06,1.9,.0,2.4,.22}),turn=k(t,{0,.1,1,.05,1.6,-.12,2.5,.06}),tilt=k(t,{0,-.05,1.6,.1,2.6,-.12})}) put(m,1,lo(m,1)) put(m,-1,lo(m,-1)) local u=k(t,{0,0,1.1,1}) local f=steps(u,2,-38.6,-36.3) local yaw=pi-.3 stf(abu,{x=1.05,z=-38.6+2.3*u,g=G_,yaw=yaw,lean=.06+.04*u,pitch=k(t,{0,-.1,1,-.05,1.5,-.22,2.1,-.1,2.7,-.12}),turn=k(t,{0,0,1.2,.05,1.7,.2,2.3,.02}),tilt=k(t,{1,0,1.7,.1,2.7,.14})},{[1]={x=.85,y=G_+f[1][2]*3,z=f[1][1],yaw=yaw-.2},[-1]={x=1.3,y=G_+f[2][2]*3,z=f[2][1]+.15,yaw=yaw+.25}}) put(abu,1,lo(abu,1)) put(abu,-1,mix(lo(abu,-1),at(abu,-1,.3,-.25,.68,-.8,.3,.1,0,0,-1),k(t,{1.1,0,1.7,1}))) feel(abu,{InnerBrowRaiser=1,LipCornerDown=.45,JawDrop=math.max(talk(t,.9,1.6),talk(t,1.75,2.4)),EyeClosed=k(t,{1.55,0,1.65,1,1.78,1,1.9,0})})
 local z=k(t,{0,0,2.7,1}) shot(V(-1.35,4.55,-27.2-.5*z),V(.25,4.0,-36.4),5.0-.5*z) MOOD=HN({focus=V(.5,4.4,-36.3),sharp=2,near=.35,far=.3,rim={6,"8fb0ff",V(6,10,-43),V(.5,4,-36)},key={1.2,"ffd9a8",V(-3,5,-28),V(.5,4,-36)}}) end
-- 35. Eight years ago, sunset. From behind: he kneels and mends. Nothing else is shown
local BX,BZ=-6,-13 local GOLD=function(q_) return DUSK({tint="ffdcae",sat=.1,focus=q_,sharp=3,near=.2,far=.3}) end
local function kneels(M_,x,z,yaw,q) q.x,q.z,q.yaw=x,z,yaw q.g=gy(x,z) q.y=-.98+(q.up or 0) q.w=.12 st(M_,q) end
scene[35]=function(t) FOC=V(BX,0,BZ) townOK() local up=k(t,{0,.2,.3,.9,.6,0,1.0,.75,1.35,0,1.8,.05}) local y=-1.0 local f=V(-math.sin(y),0,-math.cos(y)) local r=V(math.cos(y),0,-math.sin(y)) kneels(abu,BX,BZ,y,{lean=.42-.1*up+k(t,{1.4,0,2.1,.16}),pitch=-.3,turn=.05,tilt=k(t,{0,.05,1.5,.05,2.2,-.12})}) local p=V(BX,0,BZ)+f*(1.35-.35*up)+r*.95 put(abu,1,{(p+V(0,1.55+3.0*up,0))*S,f+V(0,.9*up-.1,0),-r,1.1}) ham(abu,1,f+V(0,-.15+1.9*up,0),r) put(abu,-1,{(V(BX,1.25,BZ)+f*1.45-r*.5)*S,f+V(0,-.4,0),V(0,-1,0),1.1})
 local z=k(t,{0,0,2.6,1}) shot(V(BX-3.6+.5*z,2.3,BZ+8.6-.6*z),V(BX+.35,2.75,BZ),5.6-.3*z) MOOD=GOLD(V(BX,3,BZ)) MOOD.clock=17.6 MOOD.rim={10,"ffb060",V(BX+5,5,BZ-9),V(BX,3,BZ)} MOOD.key={.8,"ffc8a0",V(BX-5,5,BZ+8),V(BX,3,BZ)} end
-- 36. The boy, as on his first day: tiny. He touches grandpa's beard. 37: grandpa's face
local function meet(t) townOK() kneels(abu,BX+1.35,BZ,pi/2+.15,{lean=k(t,{0,.3,2.4,.34,4.8,.24}),pitch=k(t,{0,-.18,2.4,-.16,3.2,-.24,4.8,-.1}),tilt=k(t,{0,0,1.5,.1,3,.14,4.8,.06}),turn=0}) local w=k(t,{.5,0,1.1,1,2.4,1,3.0,1,3.6,0}) st(tiny,{x=BX-.75,z=BZ+.1,yaw=-pi/2-.3,lean=.05+.1*w,pitch=k(t,{0,.15,1,.3,4.8,.28}),turn=k(t,{0,-.5,.5,0,3.6,0,4.2,.2}),tilt=k(t,{0,0,1.2,.2,2.4,.15,3.3,-.2,4.8,-.22})}) local mo=mouth(abu)+V(-.05,-.22,.1)*S put(tiny,1,mix(lo(tiny,1),{mo,V(1,.5,-.1),V(.2,-.3,-1),1.1},w)) put(tiny,-1,lo(tiny,-1)) put(abu,-1,{V(BX+.45,1.5,BZ+1.05)*S,V(-.8,-.5,-.1),V(0,-1,0),1.1}) put(abu,1,{V(BX+.45,1.5,BZ-1.05)*S,V(-.8,-.5,0),V(0,-1,0),1.1}) end
scene[36]=function(t) FOC=V(BX,0,BZ) meet(t) feel(tiny,{OuterBrowRaiser=.8,EyeUpperLidRaiser=.5,JawDrop=k(t,{.6,0,1.1,.25}),LipCornerPuller=.2,EyeClosed=k(t,{.55,0,.62,1,.68,1,.78,0})}) feel(abu,{InnerBrowRaiser=1,LipCornerPuller=k(t,{0,.2,1.2,.9})}) local z=k(t,{0,0,2.4,1}) shot(V(BX-.3,2.5,BZ+8.2-.7*z),V(BX+.15,2.75,BZ),4.3-.35*z) MOOD=GOLD(V(BX,3,BZ)) MOOD.rim={8,"ffb060",V(BX-2,6,BZ-9),V(BX,3,BZ)} MOOD.key={1.5,"ffe0b8",V(BX-2,5,BZ+8),V(BX,2.8,BZ)} end
scene[37]=function(t) FOC=V(BX,0,BZ) meet(t+2.4) feel(tiny,{OuterBrowRaiser=.8}) feel(abu,{InnerBrowRaiser=1,LipCornerPuller=k(t,{0,.9,.7,.5,1.5,.15,2.4,.5}),LipCornerDown=k(t,{.6,0,1.3,.5,2.2,0}),EyeClosed=k(t,{1.0,0,1.25,1,1.55,1,1.8,.1}),EyesLookDown=.35}) local z=k(t,{0,0,2.4,1}) shot(V(BX-2.9,3.3,BZ+5.0),V(BX+1.0,3.75,BZ),3.3-.3*z) MOOD=GOLD(V(BX+1,4,BZ)) MOOD.sharp=1.5 MOOD.near=.35 MOOD.rim={8,"ffb060",V(BX+5,7,BZ-7),V(BX+1,4,BZ)} MOOD.key={1.3,"ffe0b8",V(BX-5,5,BZ+6),V(BX+1,4,BZ)} end
-- 38. He teaches him to walk again, hand in hand, with the low sun in front
scene[38]=function(t) local X,Z=-20,20 FOC=V(X,0,Z-2) townOK() local d=1.75*t local z0=Z-d local yw=0 local o=O
 local ph=t*.62 do local q,f={x=X+.95,z=z0,yaw=0,lean=.05,pitch=-.12+.03*math.sin(t*2),turn=k(t,{0,.3,1.2,.1,2.8,.34}),tilt=k(t,{0,.08,2.8,.12}),roll=.045*math.sin(t*5.34)},{} for _,s in {1,-1} do local u=t*.85+(s==1 and .35 or .85) local n,p=math.floor(u),u%1 local L=1.75/.85 local e=p>.58 and ease((p-.58)/.42) or 0 f[s]={x=X+.95+s*.3,z=Z-(n-(s==1 and .35 or .85))*L-L*.28-L*e,y=gy(X,z0)+(p>.58 and .3*math.sin((p-.58)/.42*pi) or 0),yaw=-s*.12} end stf(abu,q,f) put(abu,1,at(abu,1,1.08,-.95,.15+.3*math.sin(t*5.34+2.2),.05,-1,.25,-1,0,0)) end
 local q={x=X-1.4,z=z0-.1,yaw=-.05,lean=.06,pitch=.1+.05*math.sin(t*3),turn=k(t,{0,-.3,1,-.45,1.9,0,2.8,-.35}),tilt=.05,roll=.08*math.sin(t*7.4)} local f={} for _,s in {1,-1} do local u=t*1.18+(s==1 and 0 or .5) local n,p=math.floor(u),u%1 local L=1.75/1.18 local e=p>.55 and ease((p-.55)/.45) or 0 local zz=Z-(n-(s==1 and 0 or .5))*L-L*.28-L*e f[s]={x=X-1.4+s*.16,z=zz,y=gy(X,z0)+(p>.55 and .3*math.sin((p-.55)/.45*pi) or 0),yaw=-.05-s*.15} end stf(tiny,q,f)
 local hp=V(X-.3,2.35+.04*math.sin(t*7),z0-.2)*S put(tiny,1,{hp,V(.8,.6,-.1),V(.9,-.2,0),1.2}) put(abu,-1,{hp+V(.06,.1,0)*S,V(-.25,-1,-.1),V(-1,0,0),1}) put(tiny,-1,at(tiny,-1,1.1,-.2,.3,.7,-.2,.4,0,-1,0)) shot(V(X-1.9,2.4,Z+9.5-d*.75),V(X+.2,3.0,z0-1),6.6) MOOD=DUSK({clock=17.75,focus=V(X,3,z0),sharp=4,near=.1,far=.2,rim={11,"ffb060",V(X+2,5,z0-12),V(X,3,z0)},exp=.25,key={1.1,"ffc8a0",V(X-4,5,z0+8),V(X,3,z0)}}) end
-- 39. Night again. His hand on the back of the chair: "Esa silla la rompiste tú. El de antes"
local HX,HZ=.75,-35
scene[39]=function(t) FOC=V(HX,0,HZ) dark() off(tab) lame(.13) local s_=k(t,{.2,0,1.4,1,2.8,.6}) st(abu,{x=HX+1.95,z=HZ-.55,g=G_,yaw=pi/2+.55,lean=.3,pitch=k(t,{0,-.3,1.5,-.25,2.1,0}),turn=k(t,{0,-.05,1.5,0,2.0,.3}),tilt=.1}) put(abu,1,{V(HX+.55-.75*s_,G_+2.94,HZ-.5)*S,V(-.85,-.1,.35),V(0,-1,0),1.1}) put(abu,-1,lo(abu,-1)) st(m,{x=HX-2.2,z=HZ+.55,g=G_,yaw=-pi/2-.45,lean=.06,pitch=k(t,{0,-.28,.7,-.24,1.1,-.02,1.9,-.06,2.4,.2}),turn=k(t,{0,-.05,1.1,-.22,1.9,-.2,2.4,.04}),tilt=k(t,{0,-.1,1.6,.04,2.5,-.1})}) local c=m.UpperTorso.CFrame*C(V(0,-.35,-.62)*S)*A(-.5,0,0) pic(1,c) for _,s in {1,-1} do put(m,s,{c*V(s*.47*S,-.15*S,-.03*S),m.UpperTorso.CFrame:VectorToWorldSpace(V(-s*.3,.3,-.9)),m.UpperTorso.CFrame:VectorToWorldSpace(V(-s,0,0)),1.2}) end feel(abu,{InnerBrowRaiser=1,LipCornerPuller=k(t,{0,.1,1.5,.6}),JawDrop=math.max(talk(t,.1,1.3),talk(t,1.6,2.4)),EyesLookDown=k(t,{0,.6,1.6,.6,1.9,0})}) feel(m,{InnerBrowRaiser=1,JawDrop=k(t,{1.5,0,2.1,.3})})
 local z=k(t,{0,0,2.8,1}) shot(V(HX-.6,3.7,HZ+9.6-.6*z),V(HX-.2,3.55,HZ),6.0-.4*z) MOOD=HN({focus=V(HX,3.6,HZ),sharp=3,near=.2,far=.3,rim={6,"8fb0ff",V(HX+5,10,HZ-8),V(HX,3,HZ)},key={1.7,"ffd9a8",V(HX-3,6,HZ+8),V(HX,3.4,HZ)}}) end
-- 40. He hugs him. Over grandpa's shoulder, the boy's face
scene[40]=function(t) FOC=V(HX,0,HZ) dark() off(tab) off(chair) local w=k(t,{0,.35,.55,1}) local X,Z=.3,-34.6 kneels(abu,X+.15,Z,0,{lean=.08+.06*w,pitch=-.05,turn=k(t,{0,0,.7,-.25}),tilt=k(t,{0,0,.7,-.2})}) abu.Head.CFrame=abu.Head.CFrame st(m,{x=X-.5,z=Z-1.75+.62*w,g=G_,yaw=pi,lean=.1+.12*w,pitch=k(t,{0,.05,.7,.02}),turn=k(t,{0,0,.7,.2}),tilt=k(t,{0,0,.7,-.2})}) local b=abu.UpperTorso.CFrame for _,s in {1,-1} do put(m,s,{b*V((-s*(.95-.55*w)-.1)*S,(.35+.2*s)*S,(.1+.52*w)*S),b:VectorToWorldSpace(V(s*.8*w,-.25,.7-.5*w)),b:VectorToWorldSpace(V(0,0,-1)),1.3}) local c=m.UpperTorso.CFrame put(abu,s,{c*V(-s*(.9-.5*w)*S,(-.1+s*.15)*S,(.2+.42*w)*S),c:VectorToWorldSpace(V(s*.8*w,.1,.7-.5*w)),c:VectorToWorldSpace(V(0,0,-1)),1.3}) end feel(m,{EyeClosed=k(t,{.3,0,.7,1}),InnerBrowRaiser=1,LipCornerPuller=k(t,{.6,0,1.5,.8})}) feel(abu,{EyeClosed=1})
 local z=k(t,{0,0,2.6,1}) shot(V(X-2.0,4.7,Z+6.2-.5*z),V(X-.3,3.7,Z-.7),3.7-.5*z) MOOD=HN({focus=V(X-.4,4,Z-1),sharp=1.8,near=.15,far=.35,rim={6,"8fb0ff",V(X+5,9,Z-8),V(X,3,Z)},key={1.5,"ffd9a8",V(X-3,6,Z+7),V(X,3.7,Z-1)}}) end
-- 41. Morning. The chair is still lame: grandpa's foot holds it
scene[41]=function(t) FOC=V(HX,0,HZ) home() pv(cereal,TX+.1,TTOP,TZ+.15,.4) local r=k(t,{0,-.16,.5,-.17,.95,-.02,1.2,0}) lame(-r) sit(m,CX+.6*r,CZ+.42,G_,pi,1.08-.25*math.abs(r),{roll=r*.9,lean=.1,pitch=k(t,{0,-.05,.9,0,1.5,.16,2.7,.1}),turn=k(t,{0,.1,1,0,1.5,-.6,2.2,-.6,2.7,-.2}),tilt=-r*1.1}) both(m,at(m,1,.72,-.62,.85,-.25,-.35,.8,-.2,-.9,-.1),at(m,-1,.72,-.62,.85,-.25,-.35,.8,-.2,-.9,-.1)) feel(m,{LipCornerPuller=k(t,{.6,.1,1.4,1}),OuterBrowRaiser=k(t,{0,.8,1,.4})})
 local p=k(t,{.3,0,.9,1}) local y=pi/2+.75 stf(abu,{x=CX+2.25,z=CZ-.35,g=G_,yaw=y,lean=.1,pitch=-.2,turn=k(t,{0,0,1.4,.0}),tilt=k(t,{1,0,1.6,.12})},{[-1]={x=CX+2.3,y=G_,z=CZ-.75,yaw=y+.25},[1]={x=CX+2.1-.72*p,y=G_+.22*math.sin(p*pi),z=CZ+.15,yaw=y-.1}}) put(abu,1,mix(lo(abu,1),{V(CX+.55,G_+2.9,CZ-.5)*S,V(-.9,-.1,.3),V(0,-1,0),1.1},p)) put(abu,-1,lo(abu,-1)) feel(abu,{LipCornerPuller=.8,InnerBrowRaiser=.6})
 local z=k(t,{0,0,2.7,1}) shot(V(.4,3.3,-24.9-.5*z),V(.6,3.05,-35),6.5-.5*z) MOOD={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.18,rim={5,"ffe0a8",V(4,9,-43),V(0,3,-35)},key={1.1,"fff0d8",V(-3,6,-25),V(.5,3,-35)},haze={.3,1.3,"cfe0f0","f4dcb8"},focus=V(.5,3,-34.8),sharp=3,near=.1,far=.3} end
-- 42. Two photos on the table: the one of before and the one of now
scene[42]=function(t) FOC=V(TX,0,TZ) home() off(chair) off(cereal) pic(1,C(V(TX-.72,TTOP+.66,TZ-.05)*S)*A(0,.16,0)*A(-.1,0,0)) local d=k(t,{0,1,.6,0}) local c=C(V(TX+.72,TTOP+.66+.7*d,TZ+.05)*S)*A(0,-.16,0)*A(-.1,0,0) pic(2,c) local aw=k(t,{.9,0,1.5,1}) st(m,{x=TX+1.15,z=TZ-2.0,g=G_,yaw=pi+.15,lean=.2,pitch=-.2}) put(m,-1,mix({c*V(.56*S,-.1*S,-.05*S),V(-.3,.1,1),V(-1,0,0),1.2},lo(m,-1),aw)) put(m,1,lo(m,1)) feel(m,{LipCornerPuller=1})
 local z=k(t,{0,0,2.5,1}) shot(V(TX+.1,TTOP+1.3,TZ+5.2),V(TX,TTOP+.75,TZ),3.5-.3*z) MOOD={clock=9.5,sun=2.1,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.18,rim={4,"ffe0a8",V(4,9,-41),V(TX,3,TZ)},key={1.1,"fff0d8",V(-4,6,-26),V(TX,3,TZ)},haze={.3,1.3,"cfe0f0","f4dcb8"},focus=V(TX,TTOP+.7,TZ),sharp=1.6,near=.1,far=.4} end
-- 43. "¿Tú me habrías arreglado?"
scene[43]=function(t) FOC=V(HX,0,HZ) home() pv(cereal,TX+.1,TTOP,TZ+.15,.4) lame(0) sit(m,CX,CZ+.42,G_,pi,1.08,{lean=k(t,{0,.05,1,.16}),pitch=k(t,{0,-.1,.5,.02,2.7,.0}),turn=k(t,{0,.5,.45,.45,.85,0,2.7,-.04}),tilt=k(t,{0,0,1,-.1,2.0,.13,2.7,.1})}) both(m,at(m,1,.72,-.62,.85,-.25,-.35,.8,-.2,-.9,-.1),at(m,-1,.72,-.62,.85,-.25,-.35,.8,-.2,-.9,-.1)) face.InnerBrowRaiser=1 face.OuterBrowRaiser=k(t,{.7,.1,1.1,.7}) face.LipCornerPuller=k(t,{0,.6,1.9,.35}) face.JawDrop=talk(t,.9,2.0) blinks(t,{.7,2.2}) setFace()
 st(abu,{x=CX+1.55,z=CZ-3.0,g=G_,yaw=pi+.15,lean=.02,pitch=-.05,turn=-.1,tilt=.08}) put(abu,1,lo(abu,1)) put(abu,-1,hip(abu,-1)) feel(abu,{LipCornerPuller=.7}) local z=k(t,{0,0,2.7,1}) shot(V(.5,3.7,-27.4),V(.8,3.4,-35),3.9-.6*z) MOOD={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.18,rim={5,"ffe0a8",V(4,9,-43),V(0,3,-35)},key={1.1,"fff0d8",V(-3,6,-25),V(.7,3,-35)},haze={.3,1.3,"cfe0f0","f4dcb8"},focus=V(.75,3.7,-34.7),sharp=1.6,near=.1,far=.4} end

-- 44 (between 32 and 33). The same pose as in the photo, now: he only comes up to grandpa's chest
scene[44]=function(t) local X,Z=-6,-13 FOC=V(X,0,Z) home() for _,q in {chair,tab,cereal} do off(q) end local g=gy(X,Z) local h=k(t,{.25,0,.7,1}) st(abu,{x=X+.72,z=Z,yaw=pi+.1,lean=-.02,pitch=k(t,{.5,-.05,.9,-.2}),turn=k(t,{.5,0,.9,.25}),tilt=.1}) st(m,{x=X-1.95,z=Z+.15,yaw=pi-.12,lean=.02,pitch=k(t,{.6,.02,1.0,.22}),turn=k(t,{.6,0,1.0,-.35}),tilt=-.06})
 put(abu,1,lo(abu,1)) put(abu,-1,hip(abu,-1)) put(m,1,lo(m,1)) local top=m.Head.Position/S+V(0,.78,.35) put(m,-1,mix(lo(m,-1),{(top+V(.95,-.05,.3))*S,V(-1,0,-.1),V(0,-1,0),1},h)) feel(abu,{LipCornerPuller=.8}) feel(m,{LipCornerPuller=.9,OuterBrowRaiser=.6*h})
 local z=k(t,{0,0,1.9,1}) shot(V(X-.5,g+4.3,Z+12.5),V(X-.5,g+3.45-.1*z,Z),6.9-.35*z) MOOD=DAY({focus=V(X,4,Z),sharp=3,near=.1,far=.14,key={1,"fff4e0",V(X-4,7,Z+10),V(X,3.5,Z)}}) end
-- "EL HELADO DE MI PAPA" (45-65). A fight gives each one an ice cream; if it melts before they make up, they never speak again. Set: helado_set.luau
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
-- lamps: how lit each of the three is
local function street(a,b,c,d_) for i,l in LAMPS do local g=gy(l.x,l.z) local on_=({a or 0,b or a or 0,c or a or 0,d_ or a or 0})[i] l.m:PivotTo(C(V(l.x,g,l.z)*S)) l.h.CFrame=C(V(l.x,g+6.6,l.z)*S) l.l.Brightness=(i==4 and 7 or 2.4)*on_ for j,q in l.g do q.h.CFrame=C(V(l.x+({1,-1,0,0})[j],g+7,l.z+({0,0,1,-1})[j])*S) q.l.Brightness=14*on_ end for _,s in l.s do s.Enabled=false end end end
local function town_(a,b,c,d_) townOK() street(a,b,c,d_) end
local function home_() WHOLE=true build(99,0,true) off(regen) street(0) end -- the house with its wall and its door
local function cone(i,c) CONE_[i]:PivotTo(c) end
-- a cone standing in its glass. c: middle of the glass' bottom (studs). Gives the underside of the ball
local function glass(i,c,lean,roll) GLASS[i]:PivotTo(c) cone(i,c*C(0,.06*S,0)*A(lean or .05,0,roll or .08)) return c end
-- what melts stays in the glass: a drop runs down the cone and the pink at the bottom grows
local function melt(t,c,ts) local n=0 local tip=CONE_[1]:GetPivot() for i,t0 in ipairs(ts) do local u=t-t0 local q=DROP[i] if u>=0 and u<.8 then local a=({.9,2.5,5.6,4.2})[i] local w=.1*ease(math.min(1,u/.25)) local y=u<.25 and .80 or .80-.72*((u-.25)/.55)^1.6 q.p.Size=V(w,w*(u<.25 and 1.1 or 1.5),w)*S local r=.165*y/.8+.03 q.p.CFrame=tip*C(V(math.cos(a)*r,y,math.sin(a)*r)*S) end if u>.7 then n+=math.min(1,(u-.7)/.25) end end local p=DROP[8].p local h=.03+.035*n+(ts.had or .03) p.Shape=Enum.PartType.Cylinder p.Size=V(h,.37,.37)*S p.CFrame=c*C(0,(.045+h/2)*S,0)*A(0,0,pi/2) end
-- a cone in a hand, always upright. cup: the pose of that hand
local function cup(M_,s,x,y,z) local q=at(M_,s,x,y,z,-.3,.12,1,-1,0,-.25) q[4]=1 return q end
local function grip(M_,s,i,tilt_,roll_) local k_=SCL[M_] or 1 local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.24*S*k_,0) local c=C(h)*M_.UpperTorso.CFrame.Rotation local _,y=c:ToEulerAnglesYXZ() c=C(h)*A(0,y,0)*A(tilt_ or 0,0,roll_ or 0) cone(i,c*C(0,-.36*cs*S,0)) return c*V(0,.30*cs*S,0)/S,c*V(0,-.36*cs*S,0)/S end
local function gripG(M_,s,i,tilt_,roll_) local k_=SCL[M_] or 1 local h=M_[(s==1 and "Right" or "Left").."Hand"].CFrame*V(0,-.24*S*k_,0) local c=C(h)*M_.UpperTorso.CFrame.Rotation local _,y=c:ToEulerAnglesYXZ() c=C(h)*A(0,y,0)*A(tilt_ or 0,0,roll_ or 0)*C(-s*.2*S,-.34*S,-.12*S) return glass(i,c) end
-- a drop that swells, lets go and falls to the floor y1; then it is a stain. d: which ones
local function stain(d,x,y,z,r) local p=DROP[d].p p.Shape=Enum.PartType.Cylinder p.Size=V(.022,r,r)*S p.CFrame=C(V(x,y+.012+.004*d,z)*S)*A(0,0,pi/2) end
local function drip(d,t,t0,p,y1,size) local q=DROP[d] local u=t-t0 size=size or .16 if u<0 then return end local g=ease(u/.3) local w=size*(u<.3 and g or 1) q.p.Size=V(w,w,w)*S if u<.3 then q.p.CFrame=C((p-V(0,.04*g,0))*S) return end local y=p.Y-.04-16*(u-.3)^2 if y>y1+.05 then q.p.CFrame=C(V(p.X,y,p.Z)*S) else stain(d,p.X,y1,p.Z,size*2.2) end end
local FX,FZ=4.85,-38.2 local HINGE=fdoor:GetAttribute("hinge")/S
local function fridge_(a) local b=C(V(FX,G_,FZ)*S)*A(0,pi,0) fridge:PivotTo(b) fdoor:PivotTo(b*C(HINGE*S)*A(0,-(a or 0),0)) end -- a: how open the freezer is
local SHELF=G_+3.42 -- floor of the freezer
local function frost(lit) local r=Random.new(3) for i=1,16 do local side=i%2==0 and 1 or -1 CUBE[i].CFrame=C(V(FX-.1+side*(i>11 and r:NextNumber(.5,.7) or r:NextNumber(.42,.88)),SHELF+.15+(i>11 and .27 or 0),FZ+r:NextNumber(0,.95))*S)*A(r:NextNumber(-.4,.4),r:NextNumber(0,3),r:NextNumber(-.4,.4)) end COLD.CFrame=C(V(FX+.6,SHELF+1.15,FZ+.6)*S) CL.Brightness=lit end
local CNX,CNZ=FX-.1,FZ+.6 local function kept() return glass(1,C(V(CNX,SHELF+.03,CNZ)*S)*A(0,2.2,0)) end
local KS=cooler:GetExtentsSize()/S local LH=lid:GetAttribute("hinge")/S local RIM=(2.44+2.45)*.373
-- the cooler, its lid (o: how open) and the ice heaped in it; hole: the place kept for the other one
local UP=0 local function cool(c,o,ice,hole) cooler:PivotTo(c) lid:PivotTo(c*C(LH*S)*A(o or 0,0,0)) if ice then local r=Random.new(5) local n=16 for l_=0,1 do for a=-4,4 do for b=-2,2 do local x,z=a*.255+r:NextNumber(-.04,.04),b*.27+r:NextNumber(-.05,.05) local out_=l_==1 and (math.abs(a)>3 or math.abs(b)>2) n+=1 local u,w=r:NextNumber(-.5,.5),r:NextNumber(0,3) if CUBE[n] and not out_ and not ((V(x,0,z)-V(hole or .6,0,0)).Magnitude<.45) and not (hole and (V(x,0,z)-V(-.58,0,0)).Magnitude<.45) then CUBE[n].CFrame=c*C(V(x,RIM-1.13+UP+.2*l_+r:NextNumber(-.04,.05),z)*S)*A(u,w,u) end end end end end end
local function inCooler(i,c,x,z,lift,ti) return glass(i,c*C(V(x,RIM-1.34+UP+(lift or 0),z or 0)*S)*A(ti or -.16,0,-x*.1),.06,-x*.1) end -- their own side: x goes to the right of whoever stands behind it
-- runs, and holds something in front of his chest
local function run(M_,x0,z0,x1,z1,u,t,ph) walk(M_,x0,z0,x1,z1,u,t*.78+(ph or 0),nil,"run15") end
local function carry(M_,c,w) local u=M_.UpperTorso.CFrame for _,s in {1,-1} do put(M_,s,{c*V(s*w*S,.35*S,.05*S),u:VectorToWorldSpace(V(-s*.15,-.5,-.85)),u:VectorToWorldSpace(V(-s,0,-.1)),1.3}) end end
local function bagAt(c) bag:PivotTo(c*CFrame.fromMatrix(V(),V(0,1,0),V(0,0,-1))*C(0,-.26*S,0)) end -- the model lies down
local N2=function(t) local q={exp=.62,ang=165} for n_,v in t do q[n_]=v end return NIGHT(q) end
local ROOM=function(t) local q={clock=9.5,sun=2.3,amb="98907e",out="a49c8a",top="2a1a04",tint="fff2dc",con=.1,sat=.18,rim={4,"ffe0a8",V(10,9,-38),V(3,3,-36)},key={1.1,"fff0d8",V(-1,7,-26),V(FX,4,-37)},haze={.3,1.3,"cfe0f0","f4dcb8"},sharp=3,near=.1,far=.25} for n_,v in t do q[n_]=v end return q end

-- somebody talks on screen: the mouth of the recorded voice, if there is one, between x and y
local function said(t,a,b,x,y) if VOZ then return t>=x and t<y and M or 0 end return chat(t,a,b) end
-- 45. Ana and Leo shout at each other in the street; a hand, a cart and two cones come in between
local EX,EZ=-20,10
local function quarrel(M_,s,x,z,yaw,t,ph,got) local a=.5+.5*math.sin(t*9+ph) local w=1-got st(M_,{x=x,z=z,yaw=yaw,lean=.05+.17*w*(.55+.45*math.sin(t*5+ph))-.05*got,pitch=-.05+.1*a*w+.05*got,turn=.04,tilt=.1*math.sin(t*4+ph)*w}) return a,w end
scene[45]=function(t) FOC=V(EX,0,EZ) town_() local got=k(t,{1.15,0,1.6,1}) local a,w=quarrel(leo,1,EX-1.75,EZ,-pi/2-.15,t,0,got) local b,v=quarrel(ana,1,EX+1.75,EZ,pi/2+.15,t,2.4,got)
 put(leo,1,mix(at(leo,1,.45,.05+.55*a,1.35,-.1,.5+.5*a,.9,-.8,-.3,0),cup(leo,1,.42,.05,1.1),got)) put(leo,-1,mix(at(leo,-1,1.15,-.1+.35*(1-a),.8,.5,.4,.6,0,1,-.2),lo(leo,-1),got)) put(ana,-1,mix(at(ana,-1,.5,.1+.5*b,1.3,-.1,.6,.8,-.8,-.3,0),hip(ana,-1),got)) put(ana,1,mix(hip(ana,1),cup(ana,1,.42,.05,1.1),got))
 feel(leo,{BrowLowerer=.9*(1-got),JawDrop=got<.5 and .15+.45*a or .25*(1-got)+.12,OuterBrowRaiser=got,LipCornerDown=.5}) feel(ana,{BrowLowerer=.9*(1-got),JawDrop=got<.5 and .15+.4*b or .12,OuterBrowRaiser=got,LipCornerDown=.5})
 local i_=k(t,{.1,0,1.0,1}) local hz=EZ-2.6-2.4*(1-i_) st(hela,{x=EX,z=hz,yaw=pi,lean=.1*i_,pitch=-.08,turn=.1*math.sin(t*3),tilt=.06}) cart:PivotTo(C(V(EX+2.9,gy(EX+4,EZ-5),EZ-5)*S)*A(0,.3,0)) for _,s in {1,-1} do local give=cup(hela,s,.35+.55*i_,.15,1.15+.35*i_) put(hela,s,give) end feel(hela,{LipCornerPuller=1,OuterBrowRaiser=.6})
 if got<.55 then grip(hela,1,1) grip(hela,-1,2) else grip(leo,1,1) grip(ana,1,2) end
 local z=k(t,{0,0,3,1}) shot(V(EX+1.2,4.9,EZ+10.2-.7*z),V(EX+.1,3.75,EZ-1),7.0-.5*z) MOOD=DAY({focus=V(EX,4,EZ-.5),sharp=4,near=.1,far=.12,key={1,"fff4e0",V(EX-4,8,EZ+10),V(EX,3.5,EZ)}}) end
-- 46. Close: the cone in Leo's hand, a drop, his eyes
scene[46]=function(t) FOC=V(EX,0,EZ) town_() st(leo,{x=EX-1.75,z=EZ,yaw=pi-.35,lean=.05,pitch=k(t,{0,-.1,.8,-.3,2.4,-.36}),turn=k(t,{0,.2,.9,-.08}),tilt=k(t,{0,0,1,.12,2.4,-.05})}) put(leo,1,cup(leo,1,.12,.28,1.18)) put(leo,-1,lo(leo,-1)) local top,tip=grip(leo,1,1,0,-.06) feel(leo,{EyesLookDown=.5,OuterBrowRaiser=k(t,{.6,.1,.9,1}),JawDrop=k(t,{.7,0,1.0,.45,2.4,.2}),LipCornerDown=.5})
 drip(1,t,.35,top+V(-.13,-.1,.14),gy(EX,EZ),.13) drip(2,t,1.0,top+V(.14,-.16,.12),gy(EX,EZ),.13) drip(3,t,1.6,top+V(-.05,-.14,.17),gy(EX,EZ),.13) local z=k(t,{0,0,2.4,1}) local X=EX-1.75 shot(V(X+.9,4.5,EZ+6.2),V(X+.1,4.15-.12*z,EZ+.4),3.1-.5*z) MOOD=DAY({focus=V(X,4,EZ+1),sharp=1.6,near=.2,far=.3,key={1.1,"fff4e0",V(X-3,7,EZ+8),V(X,4,EZ)}}) end
-- 47. The mayor and the mailman, years later: a letter handed over without a look. Their stains are still on the ground
scene[47]=function(t) local X,Z=-106,2 FOC=V(X,0,Z) town_() local g=gy(X,Z) local r=k(t,{.1,0,.7,1}) local tk=k(t,{.95,0,1.3,1,1.7,1}) st(mail,{x=X-1.9,z=Z,yaw=pi+.3,lean=.02,pitch=.12,turn=k(t,{0,.5,.5,.85,2.6,.8}),tilt=.05}) st(mayor,{x=X+1.9,z=Z,yaw=pi-.3,lean=0,pitch=.16,turn=k(t,{0,-.5,.6,-.8,1.15,-.8,1.35,-.35,1.6,-.85}),tilt=-.05})
 local p=V(X-.1+.5*tk,3.1,Z+1.1) put(mail,-1,mix(lo(mail,-1),{(p+V(-.55,0,0))*S,V(1,0,.25),V(0,1,0),1.2},r*(1-k(t,{1.5,0,2.0,1})))) put(mail,1,hip(mail,1)) put(mayor,1,mix(at(mayor,1,.5,-.3,.9,-.6,.3,.5,0,0,-1),{(p+V(.55,0,0))*S,V(-1,0,.25),V(0,1,0),1.2},k(t,{.6,0,1.05,1}))) put(mayor,-1,lo(mayor,-1)) letter:PivotTo(C(p*S)*A(-1.1,0,.06)) feel(mail,{LipCornerDown=.9,BrowLowerer=.7,EyeClosed=.35}) feel(mayor,{LipCornerDown=.9,BrowLowerer=.7,EyeClosed=k(t,{1.1,.5,1.3,.1,1.6,.5})})
 stain(1,X-1.3,g,Z+2.0,1.0) stain(2,X+1.35,g,Z+1.9,1.2) stain(3,X-.75,g,Z+2.4,.5) stain(4,X+1.95,g,Z+2.3,.45) bald(1,1) bald(2,1) cone(1,C(V(X-.95,g+.17,Z+2.2)*S)*A(pi/2-.1,.9,0)) cone(2,C(V(X+1.5,g+.17,Z+2.5)*S)*A(pi/2-.1,-2.2,0)) local z=k(t,{0,0,2.6,1}) shot(V(X,4.6,Z+11-.6*z),V(X,2.45,Z),7.2-.4*z) MOOD=DAY({focus=V(X,3.5,Z),sharp=3.5,near=.1,far=.12,key={1,"fff4e0",V(X-4,8,Z+10),V(X,3.5,Z)}}) end
-- 48. So fights are short: Ana and Leo make up in a hurry, with the cones dripping
scene[48]=function(t) local X,Z=-28,6 FOC=V(X,0,Z) town_() local g=k(t,{0,.4,.3,1}) local pump=.12*math.sin(t*21)*k(t,{0,1,1.2,1,1.5,0}) local li=k(t,{1.5,0,1.95,1}) st(leo,{x=X-1.6,z=Z,yaw=-pi/2+.5,lean=.12,pitch=k(t,{0,.05,1.5,0,1.9,-.08}),turn=k(t,{0,-.1,1.4,-.1,1.9,.2}),tilt=-.08}) st(ana,{x=X+1.6,z=Z,yaw=pi/2-.5,lean=.12,pitch=0,turn=k(t,{0,.1,1.4,.1,1.9,-.2}),tilt=.08}) local hp=V(X,3.35+pump,Z-.35)
 put(leo,1,{(hp+V(-.13,0,.05))*S,V(1,0,0),V(0,-.15,-1),1}) put(ana,-1,{(hp+V(.13,0,-.05))*S,V(-1,0,0),V(0,-.15,1),1}) put(leo,-1,mix(cup(leo,-1,.75,.2,1.0),cup(leo,-1,.1,.62,1.12),li)) put(ana,1,mix(cup(ana,1,.75,.2,1.0),cup(ana,1,.1,.62,1.12),li)) local a=grip(leo,-1,1) local b=grip(ana,1,2) feel(leo,{LipCornerPuller=1,JawDrop=math.max(chat(t,0,1.2),.35*li),OuterBrowRaiser=.7}) feel(ana,{LipCornerPuller=1,JawDrop=math.max(chat(t,.3,1.4),.35*li),OuterBrowRaiser=.7}) local G=gy(X,Z) drip(1,t,.1,a+V(.1,-.15,-.14),G,.13) drip(2,t,.5,b+V(-.1,-.15,-.14),G,.13)
 local z=k(t,{0,0,2.6,1}) shot(V(X+2.6,4.6,Z-8.6+.5*z),V(X,3.9,Z),5.8-.4*z) MOOD=DAY({focus=V(X,4,Z),sharp=3,near=.1,far=.12,key={1.1,"fff4e0",V(X+4,8,Z-9),V(X,3.5,Z)}}) end
-- 49. The freezer at home. Over their shoulders: one cone, in the cold light
scene[49]=function(t) FOC=V(FX,0,FZ+3) home_() for _,q in {chair,tab,cereal} do off(q) end local o=k(t,{.25,0,1.05,1.75,2.8,1.85}) fridge_(o) frost(.9*math.min(1,o)) kept() st(papa,{x=FX+1.45,z=-34.5,g=G_,yaw=.42,lean=.04,pitch=k(t,{0,0,1.2,.03}),turn=k(t,{0,.1,1.4,.12,2.2,.2}),tilt=k(t,{1,0,2.2,.12})}) put(papa,-1,mix({V(FX+1.0,SHELF+.5,FZ+2.0)*S,V(-.5,.1,-1),V(0,0,-1),1.2},lo(papa,-1),k(t,{.5,0,1.1,1}))) put(papa,1,lo(papa,1)) feel(papa,{InnerBrowRaiser=1,LipCornerDown=.3})
 st(m,{x=FX-1.35,z=-34.0,g=G_,yaw=-.2,lean=.05,pitch=k(t,{0,.1,1.2,.34}),turn=k(t,{0,-.2,1.3,-.1}),tilt=k(t,{.8,0,1.6,.12})}) put(m,1,lo(m,1)) put(m,-1,lo(m,-1)) local z=k(t,{0,0,2.8,1}) shot(V(FX-.1,6.5,-27.6-1.2*z),V(FX-.1,4.35,-37),5.9-1.1*z) MOOD=ROOM({focus=V(CNX,4.6,CNZ),sharp=3,near=.22,far=.1,exp=-.22,rim={2.2,"ffe0a8",V(10,9,-38),V(3,3,-36)}}) end
-- 50. He reaches for it. The door closes: that one is not to be touched
scene[50]=function(t) FOC=V(FX,0,FZ+3) home_() for _,q in {chair,tab,cereal} do off(q) end local o=k(t,{0,1.5,.75,1.5,1.15,0}) fridge_(o) frost(.9*math.min(1,o)) kept() local r=k(t,{0,.2,.55,1,.85,1,1.2,0}) st(m,{x=FX-.1,z=-34.9+.35*(1-r),g=G_,yaw=0,lean=.08+.06*r-.12*(1-r),pitch=k(t,{0,.3,1,.25,1.5,.1}),turn=k(t,{0,0,1.15,0,1.6,.75}),tilt=0}) put(m,1,mix(at(m,1,.5,0,.9,-.1,.5,.7,-1,0,0),{V(FX+.1,SHELF+.45,FZ+1.9)*S,V(0,.35,-1),V(-.2,-1,0),1.1},r)) put(m,-1,lo(m,-1)) feel(m,{OuterBrowRaiser=.9,JawDrop=k(t,{0,.2,1.1,.5,1.8,.15}),EyeClosed=k(t,{1.08,0,1.14,1,1.2,1,1.3,0})})
 local dh=C(V(FX,G_,FZ)*S)*A(0,pi,0)*C(HINGE*S)*A(0,-o,0)*V(-2.3*S,-.4*S,-.8*S) st(papa,{x=FX-3.3,z=-33.7,g=G_,yaw=-.75,lean=k(t,{0,.02,1,.16,1.6,.05}),pitch=-.1,turn=k(t,{0,-.2,1.2,-.25,1.7,-.35}),tilt=-.06}) put(papa,1,mix(lo(papa,1),{dh,V(.9,.1,-.5),V(.3,0,-1),1.3},k(t,{.3,0,.75,1}))) put(papa,-1,lo(papa,-1)) feel(papa,{BrowLowerer=.5,InnerBrowRaiser=1,LipCornerDown=.5,JawDrop=said(t,1.15,2.0,0,9)})
 local z=k(t,{0,0,2.2,1}) shot(V(FX+5.6,4.7,-29.2),V(FX-.9,3.9,-35.4),6.9-.4*z) MOOD=ROOM({focus=V(FX,4.2,-35),sharp=3,exp=-.22,rim={2.2,"ffe0a8",V(10,9,-38),V(3,3,-36)}}) end
-- 51. The uncle goes by with his bag of ice. His house, the blue one, is behind him
scene[51]=function(t) local X,Z=-22,-4 FOC=V(X,0,Z) town_() local u=t/2.8 local x=X+4.6-8.4*u walk(tio,X+4.6,Z,X-3.8,Z,u,t*.82) local c=tio.UpperTorso.CFrame*C(V(.1,-.25,-1.05)*S)*A(.12,0,.1) bagAt(c) carry(tio,c,.55) tio.Head.CFrame=tio.Head.CFrame*A(.05,k(t,{0,0,1.0,0,1.5,-.75,2.1,-.75,2.5,0}),0) feel(tio,{LipCornerDown=.4,InnerBrowRaiser=.8})
 local z=k(t,{0,0,2.8,1}) shot(V(x-7.2+1.2*z,4.2,Z+8.2),V(x+.1,3.7,Z),6.0) MOOD=DAY({focus=V(x,4,Z),sharp=3,near=.1,far=.12,key={1,"fff4e0",V(X,8,Z+10),V(X,3.5,Z)}}) end
-- 52. The two brothers see each other, and look away in the same instant, the same way
scene[52]=function(t) local X,Z=-58,4 FOC=V(X,0,Z) town_() local lk=k(t,{0,0,.35,1,1.05,1,1.28,0}) local aw=k(t,{1.08,0,1.34,1,2.05,1,2.3,.55,2.55,1}) for i_,M_ in {papa,tio} do local s=i_==1 and 1 or -1 st(M_,{x=X+2.35*s,z=Z,yaw=pi-.25*s,lean=.02-.06*aw,pitch=.02+.2*aw,turn=s*(-.85*lk+.75*aw),tilt=.05*s}) feel(M_,{BrowLowerer=.6*aw,LipCornerDown=.25+.6*aw,EyeClosed=.75*k(t,{1.2,0,1.4,1,2.05,1,2.25,0,2.5,1}),OuterBrowRaiser=.8*lk,JawDrop=.25*lk}) end
 local cr=k(t,{1.1,0,1.55,1}) put(papa,1,mix(lo(papa,1),at(papa,1,-.25,-.1,.92,-1,.1,.1,0,-.3,-1),cr)) put(papa,-1,mix(lo(papa,-1),at(papa,-1,-.2,.15,1.08,-1,.05,.1,0,-.2,-1),cr)) local c=tio.UpperTorso.CFrame*C(V(0,-.25,-1.05)*S)*A(.12,0,.1) bagAt(c) carry(tio,c,.55)
 local z=k(t,{0,0,2.8,1}) shot(V(X,4.4,Z+12-.7*z),V(X,3.7,Z),8.4-.4*z) MOOD=DAY({focus=V(X,4,Z),sharp=4,near=.1,far=.12,key={1,"fff4e0",V(X-4,8,Z+10),V(X,3.5,Z)}}) end
-- 53. The boy, chin in hand, and the closed freezer behind him
scene[53]=function(t) FOC=V(HX,0,HZ) home_() fridge_(0) off(cereal) tab:PivotTo(C(V(CX-.1,G_,CZ+1.9)*S)) sit(m,CX,CZ+.1,G_,pi,1.08,{lean=.26,pitch=k(t,{0,.02,1,-.06}),turn=k(t,{0,-.85,.9,-.8,1.5,.1,2.4,.05}),tilt=k(t,{0,.05,1.5,.16,2.4,.2})}) put(m,1,chin(m,1)) put(m,-1,{V(CX-.75,TTOP+.13,CZ+1.5)*S,V(.8,-.1,.4),V(0,-1,0),1.2}) feel(m,{InnerBrowRaiser=1,LipCornerDown=.5,EyeClosed=k(t,{1.05,0,1.15,1,1.25,0})})
 local z=k(t,{0,0,2.4,1}) shot(V(CX-1.3,4.1,-25.6-.6*z),V(CX+1.3,3.5,-35),5.9-.5*z) MOOD=ROOM({focus=V(CX,3.7,-34.6),sharp=2,near=.1,far=.35,exp=-.15,rim={2.2,"ffe0a8",V(10,9,-38),V(3,3,-36)}}) end
-- 54. Night. The lamps of the street go out one after the other
scene[54]=function(t) FOC=V(-27,0,14) local function on_(a) return t<a and (t>a-.25 and (math.floor(t*30)%4<2 and .25 or 1) or 1) or 0 end town_(on_(.7),on_(1.1),on_(1.5),on_(1.5)) st(ana,{x=-19.5,z=18.5,yaw=1.1,lean=.02,pitch=k(t,{0,0,.9,.25,2.6,.2}),turn=k(t,{0,.3,.9,-.3,1.7,.45}),tilt=.05}) st(leo,{x=-22.4,z=21,yaw=1.5,lean=.02,pitch=k(t,{0,0,1.1,.28}),turn=k(t,{0,.3,1,-.5,1.9,.4}),tilt=-.05}) for _,M_ in {ana,leo} do for _,s in {1,-1} do put(M_,s,lo(M_,s)) end end
 local z=k(t,{0,0,2.6,1}) shot(V(2-1.5*z,5.4,25),V(-27.7,5.0,15.4),14.5-.6*z) MOOD=N2({focus=V(-24,5,16),sharp=14,near=.1,far=.1,exp=.5,rim={3,"8fb0ff",V(-20,14,0),V(-27,3,18)},key={.25,"7f9cf0",V(-6,9,32),V(-24,4,16)}}) end
-- 55. Inside, in the dark: the boy's light on the cone. It drips
scene[55]=function(t) FOC=V(FX,0,FZ+3) home_() for _,q in {chair,tab,cereal} do off(q) end fridge_(1.8) frost(0) melt(t,kept(),{.15,.75,1.25,1.7})
 st(m,{x=FX-1.9,z=-33.9,g=G_,yaw=-.5,lean=.05,pitch=.3,turn=0,tilt=.05}) aim(m,1,.45,.95,1.1,CNX+.05*math.sin(t*5),SHELF+.6+.04*math.sin(t*7),CNZ,true) put(m,-1,lo(m,-1)) SPOT.Shadows=false SPOT.Brightness=4.5 CONE.Enabled=false
 local z=k(t,{0,0,2.6,1}) shot(V(FX+.35,4.95,-31.9-1.0*z),V(CNX+.05,SHELF+.5,CNZ),2.5-.3*z) MOOD=HN({focus=V(CNX,SHELF+.6,CNZ),sharp=1.4,near=.3,far=.3,exp=-.25,rim={.8,"8fb0ff",V(10,9,-34),V(FX,4,-36)},key={.2,"7f9cf0",V(2,8,-26),V(FX,4,-36)}}) end
-- 56. From inside the freezer: his face, and the cone between him and us
scene[56]=function(t) FOC=V(FX,0,FZ+3) home_() for _,q in {chair,tab,cereal} do off(q) end fridge_(1.7) frost(0) local X,Z=FX+.3,-35.0 local cx,cz=FX-.42,FZ+.92 local gc=glass(1,C(V(cx,SHELF+.03,cz)*S)*A(0,2.6,0)) melt(t,gc,{.1,.85,1.4}) for i=1,16 do local p=CUBE[i].Position/S if p.Z<FZ+.3 or (p-V(cx,p.Y,cz)).Magnitude<.45 then CUBE[i].CFrame=away end end
 st(papa,{x=X,z=Z,g=G_,yaw=.1,lean=.1+k(t,{.6,0,1.6,.08}),pitch=k(t,{0,.04,1,-.02}),turn=k(t,{0,.05,1.3,.05,1.65,-.5,2.2,-.55}),tilt=k(t,{0,-.06,1.2,.08})}) put(papa,1,at(papa,1,.6,.45,.95,-.5,.8,.1,0,0,-1)) put(papa,-1,lo(papa,-1)) feel(papa,{InnerBrowRaiser=1,OuterBrowRaiser=k(t,{0,.5,.7,1}),JawDrop=k(t,{0,.1,.7,.45,1.5,.3}),LipCornerDown=.8,EyeUpperLidRaiser=.8,EyesLookDown=k(t,{0,.5,1.2,.4,1.5,0})})
 local z=k(t,{0,0,2.2,1}) shot(V(FX+.02,SHELF+.95,FZ-.62+.15*z),V(FX-.02,SHELF+1.0,-35),4.9-.3*z) MOOD=HN({focus=V(X,4.9,Z-.6),sharp=1.6,near=.18,far=.35,rim={4,"8fb0ff",V(9,9,-29),V(X,4.5,Z)},key={1.1,"ffe2b0",V(FX+.5,SHELF+1.5,FZ+.2),V(X,4.7,Z)}}) end
-- 57. He runs out with it
scene[57]=function(t) local x0,z0,x1,z1=-4,-16,-14,5 town_(0) local u=t/2.2*.98 FOC=V(-9,0,-5) run(papa,x0,z0,x1,z1,u,t) local x,z=x0+(x1-x0)*u,z0+(z1-z0)*u papa.Head.CFrame=papa.Head.CFrame*A(k(t,{0,-.25,.7,.1,1.2,-.25,2.2,.05}),0,0) put(papa,1,cup(papa,1,.1,.25+.05*math.sin(t*16),1.2)) put(papa,-1,at(papa,-1,.05,-.35,1.15,-.4,.1,.9,0,1,0)) melt(t,gripG(papa,1,1,.06+.05*math.sin(t*16)),{.2,.8,1.4}) feel(papa,{InnerBrowRaiser=1,JawDrop=.5+.2*math.sin(t*12),OuterBrowRaiser=.8,LipCornerDown=.5})
 shot(V(x-2.2,4.0,z+9.6),V(x-.1,3.7,z),5.6) MOOD=N2({focus=V(x,4,z),sharp=3,near=.1,far=.18,rim={3.5,"8fb0ff",V(x+6,10,z-9),V(x,3.5,z)},key={1.3,"b8c8ff",V(x-4,7,z+9),V(x,3.8,z)}}) end
-- 58. And his brother comes running too, with the cooler in his arms
scene[58]=function(t) local x0,z0,x1,z1=-90,-6,-68,4 town_(0) local u=t/2.2*.98 FOC=V(-79,0,0) run(tio,x0,z0,x1,z1,u,t,.3) local x,z=x0+(x1-x0)*u,z0+(z1-z0)*u tio.Head.CFrame=tio.Head.CFrame*A(.04,0,0) local c=tio.UpperTorso.CFrame*C(V(0,-1.3,-1.75)*S)*A(.06,0,.03*math.sin(t*16)) cool(c,0) carry(tio,c*C(0,.35*S,0),KS.X/2+.05) feel(tio,{InnerBrowRaiser=1,JawDrop=.5+.2*math.sin(t*12),OuterBrowRaiser=.8})
 shot(V(x+8.8,4.0,z+6.2),V(x+.2,3.6,z),6.2) MOOD=N2({focus=V(x,4,z),sharp=3,near=.1,far=.18,rim={3.5,"8fb0ff",V(x-7,10,z-8),V(x,3.5,z)},key={1.3,"b8c8ff",V(x+6,7,z+8),V(x,3.8,z)}}) end
-- 59. Face to face, out of breath, after eleven years
local WX,WZ=-43,7 local function puff(t,ph) return .5+.5*math.sin(t*9.5+ph) end
scene[59]=function(t) FOC=V(WX,0,WZ) town_(0) local c_=k(t,{1.5,0,2.4,1}) local a,b=puff(t,0),puff(t,1.8) st(papa,{x=WX+2.3,z=WZ,yaw=pi/2+.2,lean=.16+.06*a*(1-.5*c_),pitch=k(t,{0,.12,1,.05,1.4,-.2,2.0,.05}),turn=k(t,{0,0,1.5,.05}),tilt=k(t,{0,0,1.6,.1})}) put(papa,1,mix(cup(papa,1,.15,-.1,.95),cup(papa,1,.2,.1,1.35),k(t,{1.1,0,1.6,1}))) put(papa,-1,at(papa,-1,.1,-.5,1.05,-.4,.1,.9,0,1,0)) melt(t,gripG(papa,1,1),{.3,1.1,1.8,had=.09}) feel(papa,{InnerBrowRaiser=1,LipCornerDown=.7,OuterBrowRaiser=.5,JawDrop=t<(VOZ and .6 or 1.15) and .2+.3*a or math.max(.1,said(t,1.2,2.2,0,9))})
 st(tio,{x=WX-2.3,z=WZ,yaw=-pi/2-.2,lean=.02+.06*b,pitch=k(t,{0,.08,1.4,.04,1.8,-.16,2.4,-.1}),turn=0,tilt=k(t,{1.4,0,2,-.1})}) local c=tio.UpperTorso.CFrame*C(V(0,-1.0+.04*b,-1.6)*S) cool(c,0) carry(tio,c*C(0,.35*S,0),KS.X/2+.05) feel(tio,{InnerBrowRaiser=1,OuterBrowRaiser=.7,JawDrop=.15+.3*b*(1-c_)})
 local z=k(t,{0,0,2.4,1}) shot(V(WX+.2,4.3,WZ+10.6-.8*z),V(WX+.1,3.75,WZ),7.4-.6*z) MOOD=N2({focus=V(WX,4,WZ),sharp=3.5,near=.1,far=.16,rim={3.5,"8fb0ff",V(WX+3,11,WZ-10),V(WX,3.5,WZ)},key={1.4,"c8d2ff",V(WX-3,7,WZ+9),V(WX,3.8,WZ)}}) end
-- the cooler on the ground between them, both kneeling
local function kneel2(t,o,papaQ,tioQ) local g=gy(WX,WZ) local c=C(V(WX,g,WZ+.35)*S)*A(0,pi,0) cool(c,o,o>.02,.6) papaQ.up,tioQ.up=.1,.1 kneels(papa,WX+2.55,WZ-.35,pi/2+.25,papaQ) kneels(tio,WX-2.55,WZ-.35,-pi/2-.25,tioQ) return c end
-- 60. He opens it: ice, all of it, for his brother's ice cream
scene[60]=function(t) UP=0 FOC=V(WX,0,WZ) town_(0) local o=k(t,{.35,0,1.0,1.05}) local c=kneel2(t,o,{lean=k(t,{0,-.02,1.05,-.02,1.7,.07}),pitch=k(t,{0,-.1,1,-.25,1.7,-.3,2.3,0}),turn=k(t,{0,.1,1.8,.05,2.4,-.05}),tilt=.06},{lean=.22,pitch=k(t,{0,-.3,1.2,-.25,1.6,.02}),turn=0,tilt=k(t,{1.2,0,1.8,-.12})}) inCooler(2,c,.6,0) local e=c*C(LH*S)*A(o,0,0)*V(.9*S,.2*S,-1.8*S) put(tio,1,mix({e,V(.8,-.1,.1),V(0,-1,-.2),1.3},at(tio,1,.85,-.25,1.1,.4,.1,.7,0,1,0),k(t,{1.0,0,1.5,1}))) put(tio,-1,{c*V((KS.X/2+.1)*S,KS.Y*.6*S,-.2*S),V(.4,-.6,.2),V(1,0,0),1.2}) put(papa,1,mix(cup(papa,1,.42,.22,.56),cup(papa,1,.3,.34,.64),k(t,{1.15,0,1.7,1}))) put(papa,-1,lo(papa,-1)) melt(t,gripG(papa,1,1),{.6,1.5,had=.14})
 feel(tio,{InnerBrowRaiser=1,LipCornerPuller=k(t,{1.2,0,1.9,.6}),JawDrop=said(t,1.0,2.1,0,9)}) feel(papa,{InnerBrowRaiser=1,OuterBrowRaiser=k(t,{.8,.2,1.2,1}),JawDrop=k(t,{.8,.05,1.2,.5,2.2,.3})}) local z=k(t,{0,0,2.5,1}) shot(V(WX+.6,6.4,WZ+8.8-.7*z),V(WX,2.5,WZ),6.6-.5*z) MOOD=N2({focus=V(WX,2.8,WZ),sharp=3,near=.1,far=.18,fill={V(WX,3.0,WZ+1.4),.5,"dcecff",6},rim={3.5,"8fb0ff",V(WX+3,10,WZ-9),V(WX,2.6,WZ)},key={1.5,"c8d2ff",V(WX-3,6,WZ+8),V(WX,2.8,WZ)}}) end
-- 61. With dad's eyes: the other ice cream, and beside it an empty place; his own goes in
scene[61]=function(t) UP=.3 FOC=V(WX,0,WZ) town_(0) local g=gy(WX,WZ) local c=C(V(WX,g,WZ+.35)*S)*A(0,pi,0) cool(c,1.05,true,.6) inCooler(2,c,.6,0) local d=k(t,{1.3,1,2.2,0}) melt(t,inCooler(1,c,-.6,0,1.7*d,-.16-.1*d),{had=.18}) local h=c*V(-.6*S,(RIM-1.34+UP+.56+1.7*d)*S,0)+V(.27,0,0)*S st(papa,{x=WX+1.0,z=WZ+3.3,yaw=.25,lean=.5,pitch=-.3}) for _,n in {"Head","UpperTorso","LowerTorso","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"} do papa[n].CFrame=papa[n].CFrame end put(papa,1,{h+V(.3,.05+.25*k(t,{2.3,0,2.9,1}),.02)*S,V(-.35,-.35,-.9),V(-1,0,.2),1.3}) put(papa,-1,lo(papa,-1)) for _,n in {"Head","UpperTorso","LowerTorso","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot","LeftUpperArm","LeftLowerArm","LeftHand"} do papa[n].CFrame=away end
 local z=k(t,{0,0,3,1}) shot(V(WX+.1,g+5.9-.5*z,WZ+4.2-.3*z),V(WX+.02,g+KS.Y*.95,WZ+.3),3.3-.45*z) MOOD=N2({focus=V(WX,g+1.3,WZ+.2),sharp=1.6,near=.1,far=.3,fill={V(WX-.6,g+3.4,WZ+1.6),.9,"e8f2ff",6},rim={.5,"8fb0ff",V(WX+3,9,WZ-7),V(WX,1.5,WZ)},key={1.2,"c8d2ff",V(WX-3,6,WZ+6),V(WX,1.5,WZ)}}) end
-- 62. "I thought you were still mad." "Me too"
scene[62]=function(t) UP=.3 FOC=V(WX,0,WZ) town_(0) local c=kneel2(t,1.05,{lean=.16,pitch=k(t,{0,-.3,.5,-.05,1.4,-.02,2.0,-.14,3,0}),turn=k(t,{0,.1,.6,0,3,0}),tilt=k(t,{0,.05,1.2,.14,2.2,-.05})},{lean=k(t,{0,.1,2,.2}),pitch=k(t,{0,0,1.3,0,1.65,-.22,2.1,.03}),turn=0,tilt=k(t,{0,-.05,1.5,-.05,2.2,-.18})}) inCooler(2,c,.6,0) melt(t,inCooler(1,c,-.6,0),{had=.18}) put(papa,1,mix({V(WX+1.62,2.02,WZ+.7)*S,V(-.8,-.3,.1),V(0,-1,0),1.2},at(papa,1,.5,-.15,.62,-.6,.5,.2,0,0,-1),k(t,{.3,0,.9,1}))) put(papa,-1,lo(papa,-1)) put(tio,-1,{V(WX-1.62,2.02,WZ+.7)*S,V(.8,-.3,.1),V(0,-1,0),1.2}) put(tio,1,mix(lo(tio,1),at(tio,1,.1,.95,.8,-.5,.8,.1,0,.1,-1),k(t,{1.9,0,2.5,1,2.9,.9})))
 feel(papa,{InnerBrowRaiser=1,LipCornerDown=k(t,{1.6,.6,2.4,0}),LipCornerPuller=k(t,{2.1,0,2.7,.7}),JawDrop=said(t,.35,1.5,0,1.72)}) feel(tio,{InnerBrowRaiser=1,LipCornerPuller=k(t,{1.5,0,2.2,.9}),JawDrop=said(t,1.75,2.4,1.72,9),EyeClosed=k(t,{2.4,0,2.65,1})}) local z=k(t,{0,0,3,1}) shot(V(WX-.6+1.2*z,6.2,WZ+8.0-.9*z),V(WX,2.95,WZ),6.0-.5*z) MOOD=N2({focus=V(WX,3.6,WZ),sharp=3,near=.1,far=.2,fill={V(WX,2.9,WZ+1.2),.45,"dcecff",6},rim={.5,"8fb0ff",V(WX+3,10,WZ-9),V(WX,3,WZ)},key={1.6,"c8d2ff",V(WX-2,6,WZ+8),V(WX,3.2,WZ)}}) end
-- 63. Brothers again: a shove on the shoulder, another one back, and the boy in the middle. The lamp behind them lights up
scene[63]=function(t) UP=.3 FOC=V(WX,0,WZ) local function b_(a) return t>a and (t<a+.2 and (math.floor(t*30)%4<2 and .3 or 1) or 1) or 0 end town_(.12*b_(1.5),.12*b_(1.65),.12*b_(1.75),.8*b_(1.3)) local X,Z=WX,WZ local lit=b_(1.3)
 local h1,h2=k(t,{.1,0,.4,1,.55,1,.85,0}),k(t,{.75,0,1.02,1,1.15,1,1.4,0}) local r1,r2=k(t,{.36,0,.52,1,.95,0}),k(t,{.98,0,1.14,1,1.55,0}) local on_=k(t,{1.5,0,2.0,1}) local look=k(t,{1.35,0,1.65,1,2.3,1,2.7,.3}) local laugh=k(t,{.35,0,.6,1,1.3,1,1.6,.5})
 st(papa,{x=X+1.85+.14*r1,z=Z-.4,yaw=pi-.3,lean=.02-.05*r1,pitch=.05+.12*laugh*(.6+.4*math.sin(t*8))+.1*look,turn=-.45+1.0*look,tilt=.2*r1-.06}) st(tio,{x=X-1.85-.14*r2,z=Z-.4,yaw=pi+.3,lean=.02-.05*r2,pitch=.05+.12*laugh*(.6+.4*math.sin(t*8+1.5))+.1*look,turn=.45+.25*look,tilt=.06-.2*r2})
 st(m,{x=X,z=Z+1.1,yaw=pi,lean=.02,pitch=.08+.1*look,turn=k(t,{0,-.4,.35,-.4,.6,.45,1.0,.45,1.2,-.35,1.4,-.1,1.7,.55,2.3,.5,2.7,0}),tilt=.05})
 local function shove(M_,s,O_,side,h) local u=O_.UpperTorso.CFrame local away_=u.Position+V(-side*1.12,.3,.25)*S local kid=m.UpperTorso.CFrame*(V(s==-1 and .75 or -.75,.62,-.05)*S) put(M_,s,mix(mix(at(M_,s,.45,-.3,.85,-.5,.3,.5,0,0,-1),{away_,V(side*.9,.25,.1),V(side*.3,-.5,.5),1.2},h),{kid,V(side*.5,-.3,.6),V(0,-1,0),1.2},on_)) end
 shove(tio,-1,papa,1,h1) shove(papa,1,tio,-1,h2) put(tio,1,hip(tio,1)) put(papa,-1,at(papa,-1,1.0,-1.22,.22,-.12,-1,.12,-1,0,-.1)) put(m,1,lo(m,1)) put(m,-1,lo(m,-1))
 for i_,M_ in {papa,tio} do feel(M_,{LipCornerPuller=1,JawDrop=laugh*(.28+.2*math.sin(t*16+i_*2)),EyeClosed=k(t,{.4+.3*(i_-1),0,.6+.3*(i_-1),.8,1.1,.8,1.3,0}),OuterBrowRaiser=.3+.6*look}) end face.LipCornerPuller=1 face.JawDrop=.25*laugh+.2*look face.OuterBrowRaiser=.4+.5*look blinks(t,{2.2}) setFace()
 local c=C(V(X-1.35,gy(X,Z),Z+3.5)*S)*A(0,-pi/2-.75,0) cool(c,1.05,true,.6) inCooler(2,c,.6,0) melt(t,inCooler(1,c,-.6,0),{had=.18})
 local z=k(t,{0,0,2.8,1}) shot(V(X-.9,6.3,Z+13.0-.8*z),V(X+.55,3.75,Z),8.4-.5*z) MOOD=N2({focus=V(X,4,Z+.6),sharp=4,near=.1,far=.1,exp=.62,rim={2,"8fb0ff",V(X+4,12,Z-9),V(X,3.5,Z)},key=lit>.5 and {1.5,"ffd09a",V(X-3,7,Z+10),V(X,3.6,Z)} or {.9,"a9bbf2",V(X-3,7,Z+10),V(X,3.6,Z)}}) end
-- 64. Morning. They eat them: eleven years old
scene[64]=function(t) local X,Z=-24,4 FOC=V(X,0,Z) town_() local l=k(t,{.1,0,.55,1,.85,1,1.2,0}) local y=k(t,{.95,0,1.2,1,1.9,.85,2.3,.2}) for i_,M_ in {papa,tio} do local s=i_==1 and 1 or -1 st(M_,{x=X+2.1*s,z=Z+.3,yaw=.2*s,lean=.04+.07*l-.08*y,pitch=-.05*l+.1*y,turn=-s*(.05-.05*l+k(t,{1.7,0,2.2,-.65,2.8,-.6})),tilt=-s*(.06+.16*y)}) local h=s put(M_,h,mix(cup(M_,h,.35,.2,1.1),cup(M_,h,.02,.72,1.08),l)) put(M_,-h,mix(hip(M_,-h),at(M_,-h,1.1,.15,.7,.5,.6,.4,0,0,1),y)) grip(M_,h,i_) feel(M_,{JawDrop=.45*l+.35*y*(.6+.4*math.sin(t*20)),EyeClosed=math.max(y>.6 and 1 or 0),BrowLowerer=y,LipCornerDown=y*.9,LipCornerPuller=k(t,{0,.7,.9,.7,1.1,0,2.0,0,2.4,1})}) end
 st(m,{x=X,z=Z-.5,yaw=0,lean=0,pitch=.2,turn=k(t,{0,-.5,.6,-.55,1.1,.45,1.9,.5,2.3,0}),tilt=k(t,{1,0,1.5,.1})}) put(m,1,lo(m,1)) put(m,-1,lo(m,-1)) feel(m,{LipCornerPuller=k(t,{0,.6,1,.2,1.5,1}),OuterBrowRaiser=k(t,{.9,0,1.2,1})}) local z=k(t,{0,0,2.8,1}) shot(V(X,4.5,Z-11.4+.7*z),V(X,3.6,Z),7.4-.5*z) MOOD=DAY({focus=V(X,4,Z),sharp=3.5,near=.1,far=.12,key={1.1,"fff4e0",V(X+4,8,Z-10),V(X,3.5,Z)}}) end
-- 65. "Who are you keeping an ice cream for?" Behind him the brothers argue again, and the cart is already coming
scene[65]=function(t) local X,Z=-20,16 FOC=V(X,0,Z) town_() st(m,{x=X-.55,z=Z,yaw=pi,lean=k(t,{0,0,1,.1}),pitch=k(t,{0,-.05,.5,.02}),turn=k(t,{0,-.75,.45,-.7,.85,0,2.8,.03}),tilt=k(t,{0,0,1,-.1,1.9,.12,2.8,.08})}) put(m,1,mix(lo(m,1),open(m,1),k(t,{.9,0,1.4,1,2.3,1,2.8,.7}))) put(m,-1,lo(m,-1)) face.InnerBrowRaiser=1 face.OuterBrowRaiser=k(t,{.7,.1,1.1,.7}) face.LipCornerPuller=k(t,{0,.9,1.6,.45}) face.JawDrop=said(t,.9,2.2,0,9) blinks(t,{.75,2.35}) setFace()
 for i_,M_ in {papa,tio} do local s=i_==1 and 1 or -1 local a=quarrel(M_,1,X+2.9+1.6*s,Z-7,s*(pi/2+.35),t,i_*2.2,0) put(M_,1,at(M_,1,.5,.1+.45*a,1.25,-.1,.6,.8,-.8,-.3,0)) put(M_,-1,at(M_,-1,1.15,-.1+.3*(1-a),.8,.5,.4,.6,0,1,-.2)) feel(M_,{BrowLowerer=.7,JawDrop=.15+.4*a}) end local u=k(t,{.8,0,2.8,1}) local hx_=X-8.2+3.2*u cart:PivotTo(C(V(hx_+2.6,gy(hx_,Z-7),Z-9)*S)*A(0,.1,0)) walk(hela,X-8.2,Z-9,X-5,Z-9,u,t*.6) for _,s in {1,-1} do put(hela,s,at(hela,s,.55,-.2,1.25,0,.1,1,0,-1,0)) end feel(hela,{LipCornerPuller=1})
 local z=k(t,{0,0,2.8,1}) shot(V(X-.1,4.0,Z+7.6-.7*z),V(X+.15,3.75,Z),5.0-.4*z) MOOD=DAY({focus=V(X,3.7,Z+.3),sharp=2.5,near=.1,far=.16,key={1.1,"fff4e0",V(X-4,7,Z+9),V(X,3.5,Z)}}) end-- 66. The quarrel of scene 45, acted with movimiento/motion.luau: pelea.luau on the real bodies, town, cart and cones of helado.luau. Joined inside it by mk_actor.py
-- needs in ReplicatedStorage: Motion (motion.luau), Pelea (pelea.luau), Moves (the KeyframeSequences of clips.mjs, by name): movimiento/cargar.luau puts them there
LEN[66]=5.8 local Mo_,PE,MV_
scene[66]=function(t) if not Mo_ then Mo_=require(RS:WaitForChild("Motion")) PE=require(RS:WaitForChild("Pelea")) MV_={} for _,q in RS:WaitForChild("Moves"):GetChildren() do MV_[q.Name]=Mo_.clip(q) end end
 FOC=V(EX,0,EZ) town_() local g=gy(EX,EZ) cart:PivotTo(C(V(EX+2.9,gy(EX+3,EZ-10),EZ-10)*S)*A(0,.3,0)) if PASS==1 then return end
 local people={leo,ana,hela} local r=PE.frame(math.max(0,t),people,Mo_,MV_,S,C(V(EX,g,EZ)*S))
 for i,c in r.props do cone(i,c) end
 for i,q in r.face do local M_=people[i] local e={JawDrop=q.jaw or 0,BrowLowerer=.9*(q.angry or 0),LipCornerDown=.5*(q.angry or 0),OuterBrowRaiser=q.up or 0,EyeClosed=q.shut or 0,LipCornerPuller=q.smile or 0}
  if q.look then local d=M_.Head.CFrame:PointToObjectSpace(q.look) local yaw,pit=math.atan2(d.X,-d.Z)/.6,math.atan2(d.Y,math.abs(d.Z))/.5 e.EyesLookRight=math.clamp(yaw,0,.9) e.EyesLookLeft=math.clamp(-yaw,0,.9) e.EyesLookUp=math.clamp(pit,0,.8) e.EyesLookDown=math.clamp(-pit,0,.8) end feel(M_,e) end
 local z=Mo_.curve(t,{0,0,5.8,1}) shot(V(EX+.5,g+4.1,EZ+12-.7*z),V(EX-.15,g+3.1,EZ),8.9-.5*z) MOOD=DAY({focus=V(EX,4,EZ-.5),sharp=4,near=.1,far=.12,key={1,"fff4e0",V(EX-4,8,EZ+10),V(EX,3.5,EZ)}}) end
-- 67. The jump over the bench and the kick: salto.luau on the real bodies, in the town of helado.luau. Joined inside it by mk_actor.py
-- needs the people and props of salto_set.luau in workspace.Take, and in ReplicatedStorage Motion and Salto (cargar.luau)
LEN[67]=7.4 if set:FindFirstChild("Hela2") then local nina,leo2,hela=who("Nina"),who("Leo2"),who("Hela2")
 for i_,M_ in {nina,leo2,hela} do table.insert(CAST,M_) LEAD[M_]=true ID[M_]=(14+i_)*41 HT[M_]=3.192 for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso","LeftLowerArm","RightLowerArm"} do M_[n].Size*=V(.982,1,.982) end end
 local belt,bench,shoebox=nina.Belt,who("Bench"),who("Box") local BON,BOFF=belt:GetAttribute("on"),belt:GetAttribute("off") local Mo2,SA local USED={} bench:PivotTo(away) shoebox:PivotTo(away)
 local function faceOf(M_,q) local f=M_.Head:FindFirstChildOfClass("FaceControls") if not f then return end for n in USED do if not q[n] then f[n]=0 end end for n,v in q do if n:match("^%u") then USED[n]=true f[n]=v end end end
 local lamp=who("Lamp") local lampAt=lamp and lamp:GetPivot()
 scene[67]=function(t) if not Mo2 then Mo2=require(RS:WaitForChild("Motion")) SA=require(RS:WaitForChild("Salto")) end
  FOC=V(EX,0,EZ) town_() local g=gy(EX,EZ) cart:PivotTo(C(V(EX-5.6,gy(EX-5,EZ-8),EZ-8)*S)*A(0,.3,0)) if lamp then lamp:PivotTo(lampAt*C(0,0,-60)) end -- the lamp post of the corner stood between the camera and Leo
  if PASS==1 then return end
  local r=SA.frame(math.max(0,t),{leo2,nina,hela},Mo2,nil,S,C(V(EX,g,EZ)*S)) cone(1,r.props[1]) belt.CFrame=nina[BON].CFrame*BOFF bench:PivotTo(C(V(EX-1.5,g,EZ-.55)*S)*A(0,pi,0)) shoebox:PivotTo(r.box)
  for i,M_ in {leo2,nina,hela} do faceOf(M_,r.face[i]) end
  local c,o=r.cam,V(EX,g,EZ) shot(c[1]+o,c[2]+o,c[3]) MOOD=DAY({focus=V(EX+2,4,EZ-.5),sharp=5,near=.1,far=.12,key={1,"fff4e0",V(EX-4,8,EZ+10),V(EX+2,3.5,EZ)}}) end end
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
-- film({1,2}): films these scenes one after the other. From outside: ReplicatedStorage.Do:Invoke("film",{1,2})
function _G.film(list) local out={} RS:SetAttribute("still",nil) for _,s in list do RS:SetAttribute("go",false) RS:SetAttribute("scene",s) task.wait(1.6) RS:SetAttribute("go",true) local N=VOZ and VOZ[s].n or math.floor(LEN[s]*FPS+.5) local t0=os.clock() repeat task.wait() until (RS:GetAttribute("at") or 0)>=N or os.clock()-t0>60 table.insert(out,s..":"..RS:GetAttribute("at")) end RS:SetAttribute("go",false) return table.concat(out," ") end
local do_=Instance.new("BindableFunction") do_.Name="Do" do_.OnInvoke=function(what,list) return _G[what](list) end do_.Parent=RS
