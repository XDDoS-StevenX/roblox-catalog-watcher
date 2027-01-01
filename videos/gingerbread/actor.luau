-- "The gift everybody forgot" (Gingerbread Pal, 11459567378): the bacon host acted frame by frame, 30 per second. LocalScript for Play in a
-- Baseplate with workspace.Take and Strong (set.luau), everything x3. Attributes of ReplicatedStorage: scene (1-12), still (a frame, to look
-- at it) or go = true (films from frame 0). Each frame of video lasts K frames of screen; the squares on the side write its number. The
-- camera lies on its side. The peppermints are the pal's own particles, only slowed down with TimeScale.
local set=workspace:WaitForChild("Take") local m,girl=set:WaitForChild("B"),set:WaitForChild("Girl") local pal,pal2=set:WaitForChild("Pal"),set:WaitForChild("Pal2")
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S,K,FPS=3,5,30 local pi=math.pi
-- corners of Santa's Winter Stronghold: in front of the tree, in front of the gate, Santa's desk, the castle wall
local function place(x,y,z,a) return C(x*S,y*S,z*S)*A(0,a or 0,0) end
local PLACE={tree=place(96,124.8,-134),gate=place(-149,67.2,122),desk=place(-192.35,211.2,-189,pi/2),wall=place(92,124.8,-140,-.45)}
local WHERE={"tree","tree","tree","gate","gate","tree","tree","tree","desk","desk","wall","gate"}
local LEN={3.4,5.6,2.6,3.9,2.4,4.6,4.4,2.3,5.2,3.4,6.2,2.9} -- 12 is the second half of line 5
local O=PLACE.tree
local function P(x,y,z) return O*V(x*S,y*S,z*S) end
local function D(x,y,z) return O:VectorToWorldSpace(V(x,y,z)) end
-- k(t, {second, value, second, value...}): a smooth curve through the values. It only stops where the movement turns or rests, as an animator would draw it
local function k(t,q) local n=#q if t<=q[1] then return q[2] end if t>=q[n-1] then return q[n] end
 local i=1 while t>=q[i+2] do i+=2 end local h=q[i+2]-q[i] local d=(q[i+3]-q[i+1])/h
 local function slope(j) if j<=1 or j>=n-1 then return 0 end local h0,h1=q[j]-q[j-2],q[j+2]-q[j] local d0,d1=(q[j+1]-q[j-1])/h0,(q[j+3]-q[j+1])/h1 if d0*d1<=0 then return 0 end local w0,w1=2*h1+h0,h1+2*h0 return (w0+w1)/(w0/d0+w1/d1) end
 local u=(t-q[i])/h local u2,u3=u*u,u*u*u return q[i+1]*(2*u3-3*u2+1)+slope(i)*h*(u3-2*u2+u)+q[i+3]*(3*u2-2*u3)+slope(i+2)*h*(u3-u2) end
local cam=workspace.CurrentCamera local ts=60/K/FPS
for _,M in {m,girl} do for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso"} do M[n].Size*=V(.982,1,.982) end end -- no two surfaces in the same place: they would flicker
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
 L.ClockTime=n==3 and 8.6 or 10 L.ColorShift_Top=n==1 and Color3.new() or two and rgb(20,14,4) or rgb(46,24,4)
 local b,c,r_,d=sun.BloomEffect,sun.ColorCorrectionEffect,sun.SunRaysEffect,sun.DepthOfFieldEffect b.Intensity=two and .2 or .3 b.Size=two and 18 or 30 b.Threshold=two and 2.2 or 1.9 c.Contrast=two and .06 or .1 c.Saturation=two and .1 or .16 c.TintColor=Color3.fromHex(two and "fffaf2" or "fff6e9") r_.Intensity=two and .02 or .05 r_.Spread=.6
 d.FocusDistance=(cam.CFrame.Position-O_*V(0,12,0)).Magnitude d.InFocusRadius=40 d.FarIntensity=two and .1 or .14 d.NearIntensity=0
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
 far=math.max(far,(goal-a).Magnitude/(r+q))
end
-- feet stay where they are until they step, and each has its own marks: STEP[scene][1 right, -1 left] = {second, x, z, yaw}... Toes out, one foot ahead, never both at once
local STEP={[1]={[1]={{0,-.02,-.4,-.25}},[-1]={{0,.02,-.55,.2}}},[2]={[1]={{0,-.12,.12,-.1},{2.62,-.18,.0,-.55},{4.0,-.26,.13,-.5}},[-1]={{0,-.08,-.1,.3},{2.98,-.02,.1,-.1}}},[3]={[1]={{0,-.03,.12,-.2},{1.75,-.06,-.02,-.28}},[-1]={{0,.02,-.05,.2},{1.0,.05,-.3,.27}}},
 [4]={[1]={{0,-1.5,.1,.35},{.22,-1.38,.2,.42},{2.3,-1.52,-.1,.2},{2.95,-1.44,.1,.0}},[-1]={{0,-1.42,-.08,.72},{.82,-1.08,.05,.85},{2.58,-1.36,-.14,.5}}},[5]={[1]={{0,-1.44,.1,.0},{1.52,-1.54,-.12,.18}},[-1]={{0,-1.36,-.14,.5},{.5,-1.33,.06,.66}}},
 [6]={[1]={{0,-.02,.12,-.2}},[-1]={{0,.02,-.1,.15},{.66,.1,.1,.32}}},[7]={[1]={{0,-.14,.12,-.12}},[-1]={{0,-.06,-.1,.3},{2.08,-.02,-.3,.36}}},[8]={[1]={{0,-.3,.1,-.5}},[-1]={{0,-.2,-.1,-.1}}},
 [11]={[1]={{0,-.02,.1,-.22},{1.5,-.1,.2,-.28},{2.72,-.12,-.02,-.55},{4.2,-.1,.16,-.46}},[-1]={{0,.04,-.08,.2},{3.08,.02,.12,-.05},{4.75,.1,-.06,.14}}},[12]={[1]={{0,-1.58,.1,.5},{1.9,-1.56,.0,.14}},[-1]={{0,-1.42,-.1,.95},{1.58,-1.4,.12,.56}}}}
local HERS={[1]={{0,1.42,.1,-.58}},[-1]={{0,1.56,-.12,-.1},{1.25,1.62,.08,-.2}}}
local SC,TT,LIFE=1,0,0 local REST={}
local function planted(M,s,q) if q.feet then local F=q.feet[s] return C(V(F.x,3.183+F.y,F.z or q.z)*S)*A(0,F.yaw,0) end local g=M==m and STEP[SC] or M==girl and HERS if not g then return C(V(q.x or 0,3.183,q.z or 0)*S)*A(0,q.yaw or pi,0),0 end
 g=g[s] local x,z,w,up,toe=g[1][2],g[1][3],g[1][4],0,0 for i=2,#g do local u=math.clamp((TT-g[i][1])/.34,0,1) local e=u*u*(3-2*u) x+=(g[i][2]-x)*e z+=(g[i][3]-z)*e w+=(g[i][4]-w)*e if u>0 and u<1 then up=math.sin(u*pi) toe=u<.55 and -.5*math.sin(u/.55*pi) or .22*math.sin((u-.55)/.45*pi) end end
 local ft=REST[M][s==1 and "Right" or "Left"].foot.Position return C(V(x,3.183+.24*up,z)*S)*A(0,pi+w,0)*C(s*.06*S,0,0)*C(ft)*A(toe,0,0)*C(-ft),up end
-- body(M, {x,y,z,yaw, lean,twist,roll, pitch,turn,tilt}) ; hands are set after it
local function body(M,q)
 local id=M==m and 0 or M==girl and 50 or 90 local function n(o,f) return math.noise(LIFE*f,id+o+(SC==5 and 4 or SC)*3.7,.5) end -- nobody is ever completely still
 local lean,twist,roll,pitch,turn,tilt=(q.lean or 0)+.018*n(1,.8),(q.twist or 0)+.02*n(2,.6),(q.roll or 0)+.016*n(3,.7),(q.pitch or 0)+.035*n(4,1),(q.turn or 0)+.05*n(5,.8),(q.tilt or 0)+.035*n(6,.7)
 local root=O*C(V(q.x or 0,3.183+((M==m or M==girl) and math.min(0,q.y or 0) or q.y or 0),q.z or 0)*S)*A(0,q.yaw or pi,0)*A(-(q.tip or 0),0,0) local drop=0
 if not REST[M] then REST[M]={} M.HumanoidRootPart.CFrame=C() joint(M,"HumanoidRootPart","LowerTorso","Root",C()) for _,p in {"Left","Right"} do joint(M,"LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C()) joint(M,p.."LowerLeg",p.."Foot",p.."Ankle",C())
   local u,l,f_=M[p.."UpperLeg"],M[p.."LowerLeg"],M[p.."Foot"] REST[M][p]={foot=f_.CFrame,hip=u[p.."HipRigAttachment"].WorldPosition,ank=l[p.."AnkleRigAttachment"].WorldPosition,a=(u[p.."KneeRigAttachment"].WorldPosition-u[p.."HipRigAttachment"].WorldPosition).Magnitude,b=(l[p.."AnkleRigAttachment"].WorldPosition-l[p.."KneeRigAttachment"].WorldPosition).Magnitude} end end
 local hopy=(M==m or M==girl) and 0 or math.max(0,q.y or 0)*S -- the hosts never leave the ground: no little hops (Steven, twice)
 local feet={}
 if M==m or M==girl then local _,a=planted(M,1,q) local _,b=planted(M,-1,q) root+=root.RightVector*(.11*(b-a)+.16*n(8,.45))*S end -- the weight goes to the leg that stays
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
local function at(M,s,x,y,z,fx,fy,fz,px,py,pz) local c=M.UpperTorso.CFrame return {c*V(s*x*S,y*S,-z*S),c:VectorToWorldSpace(V(s*fx,fy,-fz)),c:VectorToWorldSpace(V(s*px,py,-pz))} end
local function on(x,y,z,fx,fy,fz,px,py,pz,lim) return {P(x,y,z),D(fx,fy,fz),D(px,py,pz),lim} end
local function mix(a,b,w) if w<=0 then return a end if w>=1 then return b end return {a[1]:Lerp(b[1],w)+V(0,math.sin(w*pi)*.3,0),a[2].Unit:Lerp(b[2].Unit,w),a[3].Unit:Lerp(b[3].Unit,w),(a[4] or .5)+((b[4] or .5)-(a[4] or .5))*w} end
local function put(M,s,h) arm(M,s,h[1],h[2],h[3],h[4]) end
local function lo(M,s) local p=s==1 and "Right" or "Left" local u,l,g=M[p.."UpperArm"],M[p.."LowerArm"],M[p.."Hand"] local len=(u[p.."ShoulderRigAttachment"].Position-u[p.."ElbowRigAttachment"].Position).Magnitude+(l[p.."ElbowRigAttachment"].Position-l[p.."WristRigAttachment"].Position).Magnitude
 local c=M.UpperTorso.CFrame local w=math.noise(LIFE*.7,s*9+SC,.3)*.16 local d=c:VectorToWorldSpace(V(s*.24,-1,(s==1 and -.34 or -.2)+w).Unit) return {c*M.UpperTorso[p.."ShoulderRigAttachment"].Position+d*(len*(s==1 and .9 or .93)+g[p.."WristRigAttachment"].Position.Magnitude),(d+c.LookVector*.4).Unit,c:VectorToWorldSpace(V(-s,0,-.15).Unit),.5} end
local function open(M,s) return at(M,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2) end
local function hip(M,s) local q=at(M,s,1.2,-.66,.42,-.6,-.3,.55,-.75,-.25,-.6) q[4]=1 return q end
local function wide(M,s) return at(M,s,1.42,.2+.06*math.noise(LIFE*1.1,s*5,.7),.72,.65,.3,.6,0,1,-.25) end
local function shrug(M,s) return at(M,s,1.22,-.2,.78,.7,.15,.5,0,1,-.15) end
local function tray(x,y,z) return on(x,y,z,x>0 and -.25 or .25,0,1,0,1,0,.9) end
local pairsOf={"EyeClosed","LipCornerPuller","LipCornerDown","CheekPuff","OuterBrowRaiser","InnerBrowRaiser","BrowLowerer","EyeUpperLidRaiser"}
local f=m.Head:WaitForChild("FaceControls") local face={}
local function clearFace() for _,n in pairsOf do face[n]=0 end for _,n in {"JawDrop","Pucker","Funneler","EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do face[n]=0 end end
local function setFace() for n,v in face do v=math.clamp(v,0,1) if table.find(pairsOf,n) then if n=="InnerBrowRaiser" then else f["Left"..n]=v f["Right"..n]=v end else f[n]=v end end end
local function blinks(t,list) for _,b in list do face.EyeClosed=math.max(face.EyeClosed,k(t,{b-.07,0,b-.01,1,b+.03,1,b+.11,0})) end end
local hair,ghair=m:WaitForChild("Hair"):WaitForChild("Handle"),girl:WaitForChild("Hair"):WaitForChild("Handle")
-- with the recorded voice (ReplicatedStorage.Voz, made by voz_a_escena.py) it sets the pace and the mouth; without it, talk(t,start,end) guesses
local VOZ=RS:FindFirstChild("Voz") and require(RS.Voz) local M,O_,ON=0,0,0
local function talk(t,a,b) if VOZ then return M end if t<a or t>b then return 0 end local w=math.min(1,(t-a)/.08,(b-t)/.1) return w*math.clamp(.24+.2*math.sin(t*31)+.16*math.sin(t*19+1)+.1*math.sin(t*47),0,.62) end
local function warp(sc,i) local v=VOZ[sc] local T=math.max(0,i-1)/FPS local n=math.clamp(i,1,v.n) M,O_,ON=v.jaw[n],v.lips[n],v.on[n]
 local w=v.warp local a=w[1] for _,b in w do if b[1]<=T+1e-6 then a=b else return a[2]+(b[2]-a[2])*(T-a[1])/(b[1]-a[1]) end end return a[2] end
local function shot(e,g,w) local eye,to=P(e.X,e.Y,e.Z),P(g.X,g.Y,g.Z) cam.FieldOfView=2*math.deg(math.atan(w*S/2/(eye-to).Magnitude)) cam.CFrame=CFrame.lookAt(eye,to)*A(0,0,-pi/2) cam.Focus=C(to) end
local function gone(q) for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end

-- the pal: H is half of its height. stand: where its feet are. shoulder: where the game puts it
local H=pal.Size.Y/2/S local mint={} for _,p in {pal,pal2} do for _,e in p:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=ts e.ZOffset=-7 e.Enabled=false table.insert(mint,e) end end end
local function stand(p,x,y,z,yaw,lean) p.CFrame=O*C(V(x,y+H,z)*S)*A(0,pi+(yaw or 0),0)*A(0,0,lean or 0) end
local function shoulder(q) return q.UpperTorso.CFrame*q.UpperTorso.LeftCollarAttachment.CFrame*pal.LeftCollarAttachment.CFrame:Inverse() end
local function wear(h,at_) h.CFrame=m.Head.CFrame*m.Head.HatAttachment.CFrame*h.HatAttachment.CFrame:Inverse() end
local box,gift,step,tag=set:WaitForChild("Open"),set:WaitForChild("Gift"),set:WaitForChild("Gift2"),set:WaitForChild("Tag") for i,q in {gift,step} do q:ScaleTo((i==1 and .75 or 1.36)*S) q.PrimaryPart=nil q:PivotTo(C()) local b,s=q:GetBoundingBox() q.WorldPivot=C(b.Position-V(0,s.Y/2,0)) end
local old,new={},{} for i=1,4 do old[i]=set:WaitForChild("Old"..i) end for i=1,2 do new[i]=set:WaitForChild("New"..i) for _,e in new[i]:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=ts end end end
local paper=set:WaitForChild("Paper") local clip=set:WaitForChild("Clip") local G=paper.SurfaceGui local function sprite(d,x,y,w,h,tint) local e=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(d.w,d.h)}) local b=buffer.create(d.w*d.h*4) local o=0 for a,n in d.run:gmatch("(%x%x)(%x%x)") do local c=tonumber(a,16)*8 local px=tonumber(d.pal:sub(c+7,c+8)..d.pal:sub(c+5,c+6)..d.pal:sub(c+3,c+4)..d.pal:sub(c+1,c+2),16) for _=1,tonumber(n,16) do buffer.writeu32(b,o,px) o+=4 end end e:WritePixelsBuffer(Vector2.zero,Vector2.new(d.w,d.h),b)
 local i=Instance.new("ImageLabel",G) i.BackgroundTransparency=1 i.Position=UDim2.fromOffset(x,y) i.Size=UDim2.fromOffset(w,h) i.ImageColor3=tint or Color3.new(1,1,1) i.ImageContent=Content.fromObject(e) return i end
local SPR=require(RS:WaitForChild("Sprites")) local lab,rob=sprite(SPR.limited,24,87,420,84),sprite(SPR.robux,66,72,105,114,Color3.fromHex("2b2118")) G.T.Position=UDim2.fromOffset(182,48) G.T.Size=UDim2.fromOffset(230,162) G.T.Text="200" G.T.TextColor3=Color3.fromHex("2b2118") G.T.TextXAlignment=Enum.TextXAlignment.Left
local function sign(txt) local l=txt=="LIMITED" lab.Visible=l rob.Visible=not l G.T.Visible=not l end
-- nine million of them: a courtyard full
local rnd=Random.new(7) local many={} do local F=Instance.new("Folder",workspace) F.Name="Many"
 for r=-3,17 do for c=-8,8 do local x,z=c*1.78+(r%2)*.89+rnd:NextNumber(-.42,.42),4.2-r*1.5+rnd:NextNumber(-.5,.5)
  if x*x+z*z>3.4 then local q=pal:Clone() for _,d in q:GetChildren() do d:Destroy() end q.CFrame=away q.Parent=F table.insert(many,{p=q,x=x,z=z,yaw=pi+rnd:NextNumber(-.5,.5),t=(math.abs(x)<2 and z>0) and .2+rnd:NextNumber(0,.5) or .25+rnd:NextNumber(0,2.9),spin=rnd:NextNumber(-3,3),mess=A(rnd:NextNumber(-1.5,1.5),rnd:NextNumber(-pi,pi),rnd:NextNumber(-1.2,1.2)),my=rnd:NextNumber(.15,.95)}) end end end end
local function crowd(T) for _,q in many do if T==99 then q.p.CFrame=(q.z>3.4 or q.x*q.x+(q.z-.7)^2<14) and away or O*C(V(q.x,q.my,q.z)*S)*q.mess continue end if T~=99 and (q.z>1 or q.x*q.x+q.z*q.z<34) then q.p.CFrame=away continue end local u=T-q.t local y=u<0 and 20+(-u)*20 or 0 local lean=0 if u<0 then y=-u*26 lean=q.spin*math.min(1,-u) else y=.28*math.abs(math.sin(math.min(u/.3,1)*pi))*(u<.3 and 1 or 0) end
 q.p.CFrame=(y>40 or T==99 and q.z>4.6) and away or O*C(V(q.x,y+H,q.z)*S)*A(0,q.yaw,0)*A(0,0,lean) end end

local found local page=Instance.new("Part") page.Anchored=true page.CanCollide=false page.CastShadow=false page.Transparency=1 page.Size=V(2.44,.01,3.8)*S page.CFrame=PLACE.desk*C(V(.39,3.322,3.0)*S)*A(0,-pi/2,0) clip:PivotTo(PLACE.desk*C(V(.5,3.2,3.0)*S)) page.Parent=workspace
do local u=Instance.new("SurfaceGui",page) u.Face=Enum.NormalId.Top u.CanvasSize=Vector2.new(840,540) u.LightInfluence=1 for i,id in {48474313,1029025,1073690,63690008,607702162,11459567378,1082932,1235488,1028606,376548738,42211573,62720797} do
 local c,r=(i-1)%4,(i-1)//4 local b=Instance.new("ImageLabel",u) b.Size=UDim2.fromOffset(166,162) b.Position=UDim2.fromOffset(24+c*206,14+r*176) b.BackgroundColor3=Color3.fromHex("dcdde0") b.BorderSizePixel=0 b.Image=`rbxthumb://type=Asset&id={id}&w=150&h=150` if id==11459567378 then local k_=Instance.new("UIStroke",b) k_.Color=Color3.fromHex("e0201c") k_.Thickness=9 found={b=b,k=k_} end end end

local scene={}
-- 1. "Quizas tienes un limited... y no lo sabes." He digs in his box, old hats fly out, and he finds a pal he had forgotten.
local fly={{.28,.7,3.2,-3.5},{.8,-.7,-3.4,-4.5},{1.22,.7,4.2,-6},{1.6,-.7,-2.2,-7}} -- second, x, speed to the side, speed to the back
scene[1]=function(t)
 body(m,{z=-.5,y=k(t,{0,-.1,1.4,-.1,1.75,0,2.6,0}),lean=k(t,{0,.72,.28,.5,.5,.76,.8,.52,1.02,.76,1.22,.55,1.42,.72,1.62,.5,1.85,.42,2.3,.34,2.75,.2}),
  twist=k(t,{0,-.2,.28,.25,.5,.15,.8,-.28,1.02,-.1,1.22,.25,1.42,.1,1.62,-.25,1.85,0}),pitch=k(t,{0,-.25,1.62,-.2,1.8,-.25,2.0,.42,2.3,.36,2.8,.02}),turn=k(t,{0,.15,.5,-.12,1.0,.15,1.6,0,2.4,0,2.8,.3,3.1,.28,3.35,.02}),tilt=k(t,{1.8,0,2.8,.07})})
 local function dig(s,list) local w=0 local q=on(-s*.55,1.75,1.15,0,-1,.25,s,0,0,.9) for _,a in list do w=math.max(w,k(t,{a-.2,0,a,1,a+.12,1,a+.32,0})) end return mix(q,on(-s*1.15,4.7,.7,-s*.3,1,-.1,0,.2,1,.9),w) end
 local r,l=dig(1,{.8,1.6}),dig(-1,{.28,1.22}) local y=k(t,{0,-.5,2.0,-.5,2.8,2.86,3.0,2.76}) local X=k(t,{2.3,.6,2.8,1.2})
 put(m,1,mix(r,on(-1.0,2.67,.82,.3,-.1,1,0,-1,0,1.2),k(t,{1.75,0,2.1,1})))
 put(m,-1,mix(l,tray(X,y-.32,k(t,{2.3,1.5,2.8,.9})),k(t,{1.7,0,2.1,1}))) stand(pal,X,y,k(t,{2.3,1.62,2.8,.98}),k(t,{2.2,.5,2.9,-.12}))
 for i,q in fly do local u=t-q[1] local h=old[i] local half=h.Size.Y/2/S if u<-.12 then h.CFrame=away else local a=math.max(0,u) local vy=11 local y0=4.6 local lnd=(vy+math.sqrt(vy*vy+4*13*(y0-half)))/26 a=math.min(a,lnd) h.CFrame=O*C(V(q[2]*1.6+q[3]*a,y0+vy*a-13*a*a,.8+q[4]*a)*S)*A(-a/lnd*2*pi,a*2+i,0) end end
 box:PivotTo(O*C(0,0,1.85*S))
 face.JawDrop=math.max(talk(t,.1,2.9),k(t,{1.8,0,2.0,.5,2.3,.1})) face.LipCornerPuller=k(t,{2.4,0,2.8,.7}) face.OuterBrowRaiser=k(t,{0,.1,1.75,.1,1.95,1,3.4,.6}) face.EyeUpperLidRaiser=k(t,{1.8,0,1.95,1,2.5,.2}) face.EyesLookLeft=k(t,{2.6,0,2.8,.4,3.1,.4,3.3,0}) blinks(t,{.55,2.45})
 local z=k(t,{0,0,1.8,.3,2.6,1}) shot(V(.2,5.6-.3*z,12),V(.1,4.35+.05*z,.3),6.7-1.7*z)
end
-- 2. "Es el Gingerbread Pal, una galleta que va en tu hombro y suelta caramelos."
scene[2]=function(t) box:PivotTo(O*C(V(-3.75,0,-1.6)*S)*A(0,.12,0)) -- he tosses it: it turns once in the air and lands on his shoulder
 body(m,{x=-.1,y=k(t,{1.45,0,1.72,-.06,2.0,.0,2.44,.0,2.56,-.05,2.95,0}),yaw=pi+k(t,{0,.2,1.7,.2,2.5,.02,3.2,-.25,5.6,-.38}),twist=k(t,{0,.12,1.7,.12,2.3,0}),lean=k(t,{0,.02,1.5,.0,1.72,.1,1.95,-.1,2.44,-.03,2.55,.05,2.9,.0,3.9,.02,4.4,.1,5.4,.04}),roll=k(t,{0,0,1.9,.0,2.42,-.02,2.54,.07,2.9,0}),
  pitch=k(t,{0,-.12,.7,-.12,1.0,.02,1.5,-.05,1.72,-.12,2.05,.3,2.3,.22,2.52,.0,3.8,0,4.3,-.3,5.0,-.22,5.4,.03}),turn=k(t,{0,-.25,1.5,-.2,2.0,.0,2.45,.45,3.0,.5,3.4,.28,3.8,.25,4.3,.0,5.0,.05,5.4,.32}),tilt=k(t,{0,.05,.9,-.06,1.5,.05,2.44,-.04,2.56,.1,3.4,-.08,5.4,.05})})
 local toss=k(t,{1.5,0,1.72,-.22,1.92,.3,2.1,.25}) local y=3.02+k(t,{0,-.4,.4,-.04,.75,-.1,1.1,.0,1.5,-.04}) local a=O*C(V(1.24+k(t,{1.45,0,1.84,.1}),y+toss+H,.86+k(t,{.7,0,1.1,.06,1.5,0}))*S)*A(0,pi+k(t,{0,-.2,1.5,.15}),0) local b=shoulder(m)
 local u=math.clamp((t-1.92)/.53,0,1) local c=a:Lerp(b,u) pal.CFrame=C(c.Position+V(0,4*1.15*S*u*(1-u),0)+D(1.5*S*u*(1-u),0,1.6*S*u*(1-u)))*c.Rotation*A(0,0,2*pi*u)
 for _,e in {pal:FindFirstChildWhichIsA("ParticleEmitter",true)} do e.Enabled=true end
 local under=a*V(0,-(H+.08)*S,0) local function hold(dx) return {under+D(dx*S,-.24*S,-.06*S),D(-dx*.8,0,1),D(0,1,0),.9} end
 local catch=at(m,1,k(t,{4.3,.72,4.75,.92,5.2,.7}),k(t,{4.3,.02,4.75,.22,5.2,-.06}),1.2,-.1,.1,1,0,1,-.1) put(m,-1,mix(mix(hold(0),hip(m,-1),k(t,{2.05,0,2.65,1})),open(m,-1),k(t,{3.9,0,4.4,.85}))) put(m,1,mix(mix(mix(mix(on(-1.0,2.67,.82,.3,-.1,1,0,-1,0,1.2),lo(m,1),k(t,{.5,0,1.2,1})),at(m,1,.72,.02,1.12,-.75,.15,.6,0,1,-.1),k(t,{.25,0,.7,1,1.45,1,1.95,.35})),at(m,1,k(t,{2.8,.6,3.15,.8,3.6,.58}),k(t,{2.8,.3,3.15,.46,3.6,.2}),1.1,-.75,.55,.25,0,.1,-1),k(t,{2.12,0,2.8,1})),catch,k(t,{3.75,0,4.2,1})))
 face.JawDrop=math.max(talk(t,.1,1.5),k(t,{1.8,0,2.0,.5,2.4,.4,2.6,0}),talk(t,1.75,5.2)) face.LipCornerPuller=k(t,{0,.5,2.5,.4,2.8,.85,5.6,.8}) face.OuterBrowRaiser=k(t,{0,.5,1.2,.2,1.95,.9,2.45,.8,2.7,.4,3.4,.2,4.3,.8,5.2,.4}) face.EyesLookDown=k(t,{0,.4,.8,.3,1,0,1.55,.4,1.8,0,4.0,0,4.3,.5,5.1,.4,5.3,0}) face.EyesLookUp=k(t,{1.85,0,1.98,.8,2.25,.6,2.45,0}) face.EyesLookLeft=k(t,{0,.3,.9,0,2.0,0,2.3,.5,3.0,.6,3.3,0}) face.EyesLookRight=k(t,{4.0,0,4.3,.3,5.0,.3,5.2,0}) blinks(t,{.85,2.5,3.4,5.25})
 local z=k(t,{0,0,1.7,.1,2.9,1}) shot(V(-1.3+3.7*z,5.2,11.2),V(.1+.15*z+.16*k(t,{1.2,1,2.9,0}),4.2+.65*z-.25*k(t,{.95,1,1.6,0}),.3),4.9-1.3*k(t,{.95,1,1.6,0})-.35*z-.2*k(t,{3.6,0,5.6,1})+.5*k(t,{1.7,0,2.1,1,2.5,1,3.0,0}))
end
-- 3. "En 2022, Roblox lo regalaba." A present falls from the sky into his hands.
scene[3]=function(t)
 local p_=math.max(0,1-t/.95) local y=t<.95 and 2.72+3*p_-.8*p_*p_ or 2.72+k(t,{.95,0,1.08,-.35,1.35,.12,1.6,0}) local g=k(t,{.95,0,1.08,1,1.4,0})
 body(m,{y=-.18*g+k(t,{1.6,0,1.75,-.07,1.95,0}),yaw=pi+k(t,{0,.1,1.2,0,2.6,-.08}),lean=k(t,{0,-.14,.9,-.06,1.08,.2,1.5,.02,2.6,.0}),pitch=k(t,{0,.12,.5,.08,.95,-.15,1.15,-.32,1.6,-.2,1.9,.05}),turn=k(t,{0,-.62,.45,-.58,.95,-.08,1.9,.0,2.4,.12}),tilt=k(t,{0,.0,1.7,0,2.3,.1})})
 for _,s in {1,-1} do put(m,s,mix(at(m,s,.95,.1,1.05,0,.35,1,0,1,-.1),tray(-s*(s==1 and .84 or .95),(t<.95 and 2.72 or y)-.32,1.1),k(t,{.45,0,.85,1}))) end
 gift:PivotTo(O*C(V(-4.5*p_,y,1.32)*S)*A(0,k(t,{0,-1.2,.95,.25,2.6,.12}),0)*A(0,0,.35*p_))
 face.JawDrop=math.max(talk(t,.1,2.3),k(t,{0,.3,.9,.6,1.3,0})) face.LipCornerPuller=k(t,{0,.4,1.1,.4,1.5,.95}) face.OuterBrowRaiser=k(t,{0,.9,1.0,.8,1.6,.4,2,.7}) face.EyesLookRight=k(t,{0,.6,.6,.5,.95,0}) face.EyesLookDown=k(t,{1.0,0,1.2,.5,1.6,.3,1.85,0}) blinks(t,{1.05,2.1})
 local z=k(t,{0,0,2.6,1}) shot(V(.1,5.0,12),V(0,4.75-.25*z,.3),6.2-1.0*z)
end
-- 4. "Y en esta Navidad volvio, pero por 200 Robux." / 5. "Dias despues, se volvio limited." The present is the pedestal and the sign its price.
local PX=1.05 local TOP_=select(2,step:GetBoundingBox()).Y/S*.8 local PZ=1.12
local function shop(t) step:PivotTo(O*C(V(PX,0,.5)*S)*A(0,-.12,0)) end
local function ask() return at(m,-1,1.02,.02,.95,.2,.1,1,0,1,-.1) end -- two hundred?! the open hand towards the sign
scene[4]=function(t) shop(t)
 local y=t<.35 and TOP_+(1-(t/.35)^2)*5 or TOP_+k(t,{.35,0,.47,.3,.6,0}) stand(pal,PX,y,PZ,k(t,{0,2.5,.5,-.12}))
 local d=k(t,{1.84,-3.1,2.14,.2,2.3,-.05,2.42,0}) tag.CFrame=t<1.84 and O*C(V(PX,-3,2.05)*S) or O*C(V(PX,1.03+d,2.05)*S)*A(-.08,-.1,k(t,{1.84,.2,2.2,-.06,2.4,.0})) sign("200 Robux")
 body(m,{x=k(t,{0,-1.45,.5,-1.3,1.3,-1.14,2.2,-1.14,2.75,-1.4}),yaw=pi+k(t,{0,.55,1.4,.7,2.2,.7,2.6,.35,3.2,.15}),lean=k(t,{0,-.05,.4,-.14,.9,.12,2.1,.2,2.48,-.16,2.9,-.03,3.3,.1,3.9,.03}),pitch=k(t,{0,.3,.5,-.05,2.1,-.1,2.45,.12,2.85,-.18,3.3,-.26,3.75,.0}),turn=k(t,{0,.1,2.3,.05,2.8,.3,3.4,.34,3.9,.1}),tilt=k(t,{0,0,1.2,.06,2.4,0,3.7,-.1})})
 local reach=k(t,{.55,0,1.15,1,2.16,1,2.5,0}) local wow=k(t,{2.16,0,2.5,1,2.85,.95,3.25,0}) 
 for _,s in {1,-1} do local last=s==1 and hip(m,1) or ask(t) put(m,s,mix(mix(mix(wide(m,s),last,k(t,{2.3,0,2.5,1})),at(m,s,.62,.24,1.35,.0,.15,1,0,.9,-.3),reach),at(m,s,1.05,.35,.8,.1,1,.1,-.2,0,1),wow)) end
 face.JawDrop=math.max(talk(t,.1,3.5),k(t,{2.2,0,2.35,.6,2.8,.1})) face.LipCornerPuller=k(t,{0,.6,.6,.95,2.15,.9,2.3,0}) face.LipCornerDown=k(t,{2.4,0,2.8,.7}) face.OuterBrowRaiser=k(t,{0,.9,1.2,.5,2.2,.4,2.35,1,3.0,.2}) face.BrowLowerer=k(t,{3.0,0,3.4,.6}) face.EyeUpperLidRaiser=k(t,{.2,0,.4,.6,.9,0,2.2,0,2.32,.9,2.8,0}) blinks(t,{1.1,2.75,3.6})
 local z=k(t,{0,0,1.9,1}) shot(V(.1,8.6,12),V(.12,4.35,.3),6.7-.2*z-.2*k(t,{2.2,0,3.9,1}))
end
scene[5]=function(t) shop(t) stand(pal,PX,TOP_,PZ,-.12)
 local a=k(t,{.95,0,1.55,4*pi}) sign(a<pi and "200 Robux" or "LIMITED") tag.CFrame=O*C(V(PX,1.03+.5*math.sin(math.clamp((t-.95)/.6,0,1)*pi),k(t,{.5,2.05,.95,2.15}))*S)*A(-.08,-.1+a,0)
 body(m,{x=-1.4,y=k(t,{1.4,0,1.55,-.045,1.95,0}),yaw=pi+k(t,{0,.15,.8,.45,2.4,.4}),lean=k(t,{0,.03,.9,.16,1.45,.2,1.62,-.14,2.4,-.04}),pitch=k(t,{0,.0,.7,-.22,1.45,-.26,1.65,-.06,2.4,-.1}),turn=k(t,{0,.1,.6,.3,2.4,.24}),tilt=k(t,{0,-.1,.8,.05,1.6,0,2.4,.1})})
 local chin=k(t,{.1,0,.62,1,1.42,1,1.6,0}) local up=k(t,{1.42,0,1.6,1}) for _,s in {1,-1} do local a_=mix(s==1 and hip(m,1) or ask(),s==1 and at(m,1,.2,.66,.8,-.3,1,.1,-.1,.2,-1) or at(m,-1,.05,-.35,.98,-1,.1,.1,0,0,-1),chin) a_={a_[1]+m.UpperTorso.CFrame.LookVector*(.55*S*math.sin(chin*pi)),a_[2],a_[3],a_[4]} put(m,s,mix(a_,at(m,s,1.05,.35,.8,.1,1,.1,-.2,0,1),up)) end
 face.JawDrop=math.max(talk(t,.1,2.2),k(t,{1.5,0,1.65,.45,2.4,.3})) face.LipCornerDown=k(t,{0,.7,.6,.1,1.4,0}) face.BrowLowerer=k(t,{0,.6,1.4,.5,1.55,0}) face.OuterBrowRaiser=k(t,{0,.2,.3,0,1.45,0,1.6,1}) face.EyeUpperLidRaiser=k(t,{1.45,0,1.6,.9}) face.EyesLookDown=k(t,{.4,0,.7,.3,2.4,.3}) blinks(t,{.4,1.5})
 local z=k(t,{.7,0,1.6,1}) shot(V(.1,8.6,12),V(.12,4.35-.05*z,.3),6.3-.25*z)
end
-- 12 (second half of line 5). "Ya solo lo venden otros jugadores." Another player has it and holds out her hand.
scene[12]=function(t)
 body(m,{x=-1.5,yaw=pi+k(t,{0,.75,1.6,.7,2.2,.35}),lean=k(t,{0,.06,.9,.02,1.5,.12,2.1,-.02}),pitch=k(t,{0,.0,1.0,-.05,1.4,-.35,1.9,-.3,2.3,.03}),turn=k(t,{0,.1,1.3,.1,1.6,-.1,2.0,-.1,2.4,-.15}),tilt=k(t,{1.9,0,2.4,.14})})
 put(m,1,mix(mix(shrug(m,1),lo(m,1),k(t,{.75,0,1.1,.5})),at(m,1,.7,-.12,1.0,.25,.1,1,0,1,-.1),k(t,{1.12,0,1.5,1}))) put(m,-1,mix(hip(m,-1),lo(m,-1),k(t,{1.55,0,2.1,1})))
 body(girl,{x=1.5,yaw=pi-k(t,{0,.35,2.9,.45}),lean=k(t,{0,0,.6,.06,2.9,.04}),pitch=k(t,{0,.0,.7,.05,1.2,-.05,1.4,.04,2.9,.0}),turn=k(t,{0,.0,.3,-.25,2.0,-.25,2.4,.0}),tilt=k(t,{0,-.05,1.5,.05,2.9,-.05})})
 put(girl,1,mix(lo(girl,1),at(girl,1,.45,.2,1.2,-.05,.1,1,0,1,-.1),k(t,{.2,0,.65,1}))) put(girl,-1,hip(girl,-1)) pal2.CFrame=shoulder(girl) pal2:FindFirstChildWhichIsA("ParticleEmitter",true).Enabled=true
 face.JawDrop=talk(t,.1,2.5) face.LipCornerPuller=k(t,{0,.3,1.4,.1}) face.LipCornerDown=k(t,{1.4,0,1.8,.7}) face.InnerBrowRaiser=k(t,{1.4,0,1.8,.9}) face.EyesLookDown=k(t,{1.2,0,1.5,.6,1.9,.5,2.2,0}) blinks(t,{.7,2.15})
 local near=k(t,{.35,1,1.25,0}) local z=k(t,{0,0,2.9,1}) shot(V(-1.7+.3*z,8.3,12.5),V(-.05+1.8*near,4.65+.3*near,.2),6.5-.3*z-2.3*near)
end
-- 6. "Hay nueve millones. Es el limited con mas copias de Roblox." It rains pals until only his head is out. The rain is Roblox's own physics, recorded once before filming.
local HEAP={n=500,T=4.7} do local rng=Random.new(11) HEAP.p={} for i=1,HEAP.n do local x,z repeat x,z=rng:NextNumber(-1,1),rng:NextNumber(-1,1) until x*x+z*z<1 and (i<4 or z<.42 or math.abs(x)>.62 and z<.62) local w=1 if i>3 then local q=math.sqrt(x*x+z*z) if i%2==0 then w=1.75 else w=(2.1+1.0*q)/math.max(q,.05) end end
  HEAP.p[i]={t=i==1 and .12 or i==2 and .55 or i==3 and .8 or 1.0+2.0*((i-3)/(HEAP.n-3))^.85,x=i==1 and 1.5 or i==2 and -1.6 or x*w*1.5,z=i==1 and 1.2 or i==2 and .9 or z*w*1.4+.7,r=A(rng:NextNumber(-.6,.6),rng:NextNumber(-pi,pi),rng:NextNumber(-.6,.6)),v=V(rng:NextNumber(-3,3),0,rng:NextNumber(-3,3))} end end
local function pour() local bad=0 HEAP.ok=false local o=PLACE.tree if workspace:FindFirstChild("Heap") then workspace.Heap:Destroy() end local F=Instance.new("Folder",workspace) F.Name="Heap" local src=set:WaitForChild("PalFis") local solid={}
 local function wall(x,y,z,w,h,d,ball) local p=Instance.new("Part") p.Anchored=true p.Transparency=1 p.Size=V(w,h,d)*S if ball then p.Shape=Enum.PartType.Ball end p.CFrame=o*C(V(x,y,z)*S) p.CustomPhysicalProperties=PhysicalProperties.new(1,.6,0) p.Parent=workspace table.insert(solid,p) end
 wall(0,-1,0,60,2,60) wall(0,2.25,0,2.75,4.5,1.5) wall(0,5,0,1.5,1.5,1.5,true) for i=0,7 do local w_=pi/4*i wall(0,0,0,2.2,1.5,.3) solid[#solid].CFrame=o*A(0,w_,0)*C(V(0,.65,2.35)*S)*A(.45,0,0) end
 for i,q in HEAP.p do local c=src:Clone() c.Anchored=true c.CanCollide=true c.CFrame=away c.CustomPhysicalProperties=PhysicalProperties.new(1.5,.75,.05) c.Parent=F q.p=c q.f={} q.on=false end
 local t,f_=0,0 while f_<=HEAP.T*FPS do for _,q in HEAP.p do if not q.on and not q.skip and t>=q.t then q.on=true q.p.CFrame=o*C(V(q.x,13,q.z)*S)*q.r q.p.Anchored=false q.p.AssemblyLinearVelocity=V(q.v.X,-55,q.v.Z) end end
  while f_<=t*FPS do f_+=1 for _,q in HEAP.p do q.f[f_]=q.on and q.p.CFrame or away end end t+=Run.PostSimulation:Wait() end
 local top=0 for _,q in HEAP.p do q.p.Anchored=true local l=o:PointToObjectSpace(q.p.Position)/S if math.abs(l.X)<1.6 and l.Z>.5 and l.Z<2 then top=math.max(top,l.Y) end if q.on and math.abs(l.X)<1 and l.Z>.2 and l.Y>4.15 then q.skip=true end for _,f in q.f do local v=f~=away and o:PointToObjectSpace(f.Position)/S if v and v.Z>.5 and v.Z<11 and math.abs(v.X)<1.25*(1-v.Z/13)+.35 and v.Y>3.3 and v.Y<7.5 then q.skip=true break end end if q.skip and q.on then bad+=1 q.f={} end q.p.CFrame=away end for _,p in solid do p:Destroy() end HEAP.ok=true return bad end
-- what would pass in front of his face never falls: the whole fall is worked out again without it, so nothing is left hanging
function _G.rain() local log={} for _=1,6 do local b=pour() table.insert(log,b) if b==0 then break end end return table.concat(log," ") end
local function heap(T) if not HEAP.ok then return end local i=T and math.clamp(math.floor(T*FPS+1.5),1,math.floor(HEAP.T*FPS)) for _,q in HEAP.p do local f=T and q.f[i] or away if T==99 and f~=away then f-=V(0,1.15*S,0) local l=PLACE.tree:PointToObjectSpace(f.Position)/S if l.Y<-.4 or (l.X/3.1)^2+((l.Z-.2)/3.2)^2<1 then f=away end end q.p.CFrame=f end end
scene[6]=function(t) crowd(t)
 body(m,{y=k(t,{0,0,1.0,0,1.25,-.1,3.0,-.12,3.5,0}),yaw=pi+k(t,{0,-.1,.4,-.12,1.2,.0,4.6,.0}),lean=k(t,{0,.0,.35,.06,.8,.02,1.1,-.05,1.4,.06,3.0,.05,3.5,.0}),
  pitch=k(t,{0,.05,.25,.28,.42,-.12,.68,-.15,.95,.42,1.15,.45,1.35,-.25,2.9,-.22,3.25,.04,4.0,.02,4.16,-.12,4.32,.12,4.6,.1}),turn=k(t,{0,-.1,.15,-.1,.42,.42,.6,.42,.78,-.36,.9,-.3,1.05,.0,3.05,.0,3.4,.5,3.6,.48,3.95,-.42,4.05,-.38,4.2,.0}),tilt=k(t,{1.2,0,1.5,.08,2.2,-.06,3.0,.02,3.4,0,4.16,.06,4.5,-.05})})
 for _,s in {1,-1} do put(m,s,mix(mix(lo(m,s),s==1 and at(m,1,1.1,.1,1.0,.2,.2,1,0,1,-.1) or wide(m,-1),k(t,s==1 and {0,.55,.4,1} or {0,.3,.45,.3,.8,1})),at(m,s,k(t,{1.2,.42,1.6,.62,2.1,.4,3.1,.4,3.5,.6,4.0,.48,4.3,.62}),.3-.2*s+k(t,{1.2,0,1.6,.1*s,2.1,-.12,3.1,-.12,3.5,.16*s,4.0,-.04,4.3,.14}),.98,-.7,.6,.25,0,.1,-1),k(t,{.95,0,1.2,1}))) end
 if t>=3.75 then local u=math.clamp((t-3.75)/.4,0,1) local top=m.Head.CFrame*C(0,m.Head.Size.Y*.5+(H+.2)*S,0) pal.CFrame=top*C(0,(1-u*u)*9*S,0)*A(0,.15,0)*A(0,0,k(t,{3.75,.5,4.15,.12,4.35,-.06,4.6,.03})) end
 face.JawDrop=math.max(talk(t,.1,.95),k(t,{.85,0,1.05,.8,1.3,.2,1.5,0}),talk(t,2.9,4.0)) face.EyeClosed=k(t,{1.2,0,1.35,1,2.95,1,3.12,0}) face.BrowLowerer=k(t,{1.15,0,1.35,1,2.9,1,3.1,0}) face.OuterBrowRaiser=k(t,{0,.3,.3,.8,1.0,1,1.2,0,3.05,0,3.2,.9,4.6,.8}) face.EyeUpperLidRaiser=k(t,{.8,0,.98,1,1.15,0,3.1,0,3.2,.7,4.6,.6}) face.LipCornerDown=k(t,{1.2,0,1.4,.6,3.3,.5,4.6,.5}) face.CheekPuff=k(t,{1.3,0,1.5,.8,2.9,.8,3.1,0})
 face.EyesLookLeft=k(t,{.2,0,.35,.8,.6,.6,.7,0,3.1,0,3.25,.8,3.6,.7,3.75,0}) face.EyesLookRight=k(t,{.6,0,.72,.8,.88,.5,1,0,3.65,0,3.8,.8,4.0,.6,4.1,0}) face.EyesLookDown=k(t,{.3,0,.42,.5,.85,.5,.92,0}) face.EyesLookUp=k(t,{0,.4,.25,.5,.35,0,.9,0,1.0,.8,1.2,.4,4.14,0,4.25,1,4.6,.9}) blinks(t,{.66,3.55,4.45})
 local z=k(t,{0,0,.9,.1,3.1,1,4.6,.86}) shot(V(.1,5.2+2.6*z,12+2*z),V(0,4.5-.9*z,.3-.6*z),5.6+4.0*z)
end
-- 7. "Con tantos, sera barato? Hoy piden cientos de Robux." He is about to bite it, sees the price and hugs it.
scene[7]=function(t) crowd(99)
 local b=k(t,{0,0,.35,.15,1.5,1,1.98,1.12,2.12,.75}) local h=k(t,{2.5,0,2.95,1})
 body(m,{x=-.1,yaw=pi+k(t,{0,.2,2.4,.2,3.0,.22,3.6,.04}),lean=k(t,{0,.0,.5,-.04,1.6,.1,1.98,.14,2.14,-.16,2.5,-.12,3.0,-.02,4.4,.0}),twist=k(t,{0,.12,2.5,.12,3.1,.1}),roll=k(t,{2.9,0,3.3,.05,3.9,-.03,4.4,0}),
  pitch=k(t,{0,-.12,.5,.04,1.5,-.06,1.98,-.1,2.14,.1,2.6,.06,3.0,-.1,4.4,-.02}),turn=-.34+k(t,{0,.1,.5,.3,1.2,.36,2.0,.4,2.2,.0,2.9,.05,3.4,-.12,4.0,.12,4.4,.08}),tilt=k(t,{0,.08,.7,-.08,1.5,.06,2.0,.06,2.2,0,3.0,-.2,4.4,-.14})})
 local y,z_=2.9+.12*b,.96-.04*b stand(pal,1.14,y+(2.98-y)*h,z_+(.92-z_)*h,k(t,{0,.0,2.5,.1,3,0})) pal.CFrame=(pal.CFrame+V(0,.42*S*k(t,{3.95,0,4.4,1}),0))*A(.36*b*(1-h),0,0)
 local under=pal.CFrame*V(0,-(H+.08)*S,0)
 put(m,-1,{under+D(0,-.24*S,-.08*S),D(-.15,0,1),D(0,1,0),.9})
 put(m,1,mix(mix(mix(lo(m,1),at(m,1,1.12,.12+.14*b,.95,.15,.1,1,0,1,-.1),k(t,{.25,0,.75,1})),wide(m,1),k(t,{1.98,0,2.2,1})),at(m,1,.6,.3,1.1,-.75,.55,.25,0,.1,-1),k(t,{2.95,0,3.5,1})))
 face.JawDrop=math.max(talk(t,.1,1.35)*(1-b*.4),k(t,{1.2,0,1.75,.95,2.0,1,2.2,.75,2.6,.3,3.2,0}),talk(t,2.7,4.0)*.8) face.EyesLookDown=k(t,{0,.3,1.9,.5,2.08,0}) face.EyesLookRight=k(t,{2.0,0,2.12,.4,2.9,.3,3.1,0}) face.LipCornerPuller=k(t,{0,.5,1.4,.6,2.0,0,3.2,0,3.7,.7}) face.OuterBrowRaiser=k(t,{0,.3,1.5,.4,2.0,.4,2.14,1,3.4,.5}) face.EyeUpperLidRaiser=k(t,{2.0,0,2.12,1,3.0,.2}) face.EyeClosed=k(t,{3.5,0,3.65,1,4.0,1,4.15,0}) blinks(t,{.6,2.75})
 local z=k(t,{0,0,1.9,.7,4.4,1}) shot(V(-1.5,5.3,12),V(.12,4.3,.4),5.4-.45*z)
end
-- 8. "Por algo que fue gratis." He and the pal look at each other.
scene[8]=function(t) crowd(99) pal.CFrame=shoulder(m)
 body(m,{x=-.25,yaw=pi-.3,lean=k(t,{0,0,1,.03,2.3,.0}),pitch=k(t,{0,-.02,.7,.06,1.4,.04,1.8,.0}),turn=k(t,{0,.25,.25,.25,.75,.56,1.45,.53,1.85,.3}),tilt=k(t,{.2,0,.8,-.08,1.5,-.06,2.0,.09})}) for _,s in {1,-1} do put(m,s,mix(shrug(m,s),s==1 and lo(m,1) or hip(m,-1),k(t,s==1 and {.75,0,1.25,1} or {.6,0,1.05,1}))) end put(m,-1,mix(at(m,-1,1.62,.95,.42,-.25,1,.15,-1,-.1,0),hip(m,-1),k(t,{.16,0,.75,1})))
 face.JawDrop=talk(t,.1,1.9) face.EyesLookLeft=k(t,{.1,0,.4,.8,1.4,.6,1.6,0}) face.OuterBrowRaiser=k(t,{0,.1,1.7,.1,2.0,.9}) face.LipCornerDown=k(t,{0,.4,1.4,.3,1.8,0}) face.LipCornerPuller=k(t,{1.8,0,2.1,.35}) blinks(t,{.35,1.6})
 local z=k(t,{0,0,2.3,1}) shot(V(2.4,5.3,11),V(.2,5.0,.2),4.1-.25*z)
end
-- 9. "Busca en tu inventario. Para revenderlo necesitas Roblox Plus." At Santa's desk, with his list.
scene[9]=function(t) local give=k(t,{2.75,0,3.25,1,4.5,1,5.0,.8}) local X,Y,Z=1.42-.32*give,3.335+.45*give,2.5-.65*give stand(pal,X,Y,Z,-.15+.12*give,k(t,{3.1,0,3.5,.09,4.1,-.07,4.7,.04}))
 found.k.Enabled=t>=1.0 local z_=1+.16*k(t,{.98,0,1.1,1,1.4,0}) found.b.Size=UDim2.fromOffset(166*z_,162*z_) found.b.Position=UDim2.fromOffset(313-83*z_,271-81*z_)
 body(m,{z=.0,yaw=pi+k(t,{0,-.05,1.2,.0,5.2,.03}),lean=k(t,{0,.46,.9,.5,1.1,.5,1.55,.1,2.1,.1,2.6,.2,3.2,.16,5.2,.1}),twist=k(t,{0,-.12,.5,.1,.9,.05,1.5,0,5.2,.0}),pitch=k(t,{0,-.42,1.05,-.42,1.4,.02,2.1,.0,2.5,-.16,3.1,.02,5.2,.02}),turn=k(t,{0,-.2,.5,.2,.9,.0,1.4,0,2.1,.0,2.5,.3,3.1,.05,3.8,-.1,4.4,.12,5.0,0}),tilt=k(t,{0,0,1.5,.08,2.4,0,3.5,-.07,4.2,.06,5.0,.0})})
 local yo=k(t,{1.2,0,1.55,1,2.1,1,2.45,0}) local fx=k(t,{0,-1.25,.48,.2,.86,-.09}) local fz=k(t,{0,1.75,.5,1.8,.86,2.5}) local fy=3.56+k(t,{.86,.0,.95,.14,1.02,.0,1.09,.1,1.16,0})
 local q=on(fx,fy,fz,0,-.16,1,0,-1,0,1.2) q=mix(q,at(m,1,.55,.3,1.3,-.05,.12,1,-.5,.6,0),yo)
 local function side(s) return on(X-s*.66,Y+.42,Z-.1,s*.12,.1,1,s,0,0,1) end local g_=k(t,{2.15,0,2.65,1}) local under=pal.CFrame*V(0,-(H+.08)*S,0) put(m,1,mix(q,at(m,1,k(t,{2.6,.95,3.2,1.2,3.9,1.0,4.5,1.15}),k(t,{2.6,-.02,3.2,.2,3.9,.02,4.5,.14}),.9,.45,.2,.7,0,1,-.2),g_)) put(m,-1,mix(mix(on(.95,3.49,1.75,-.1,-.1,1,0,-1,0,1.2),side(-1),g_),{under+D(0,-.24*S,-.08*S),D(-.15,0,1),D(0,1,0),.9},k(t,{2.8,0,3.15,1})))
 face.JawDrop=talk(t,.1,4.8) face.EyesLookDown=k(t,{0,.6,.9,.5,1.1,0}) face.BrowLowerer=k(t,{0,.35,1.0,.3,1.2,0}) face.OuterBrowRaiser=k(t,{1.1,0,1.4,.9,2.2,.3,3.49,.7,4.8,.3}) face.LipCornerPuller=k(t,{1.1,0,1.5,.5,5.2,.4}) blinks(t,{.95,2.3,3.1,4.6})
 local z=k(t,{0,0,1.3,1}) shot(V(.1,7.4-1.2*z,11),V(.12,4.1+.4*z,.6),5.6-.2*z-.2*k(t,{2.2,0,5.2,1}))
end
-- 10. "Si lo tienes, lo vendes o te lo quedas?" He pushes it away and cannot let it go.
scene[10]=function(t)
 local down=k(t,{0,1,.5,0}) local z=k(t,{0,1.98,.5,1.35,1.15,2.2,1.95,2.2,2.3,1.02}) local y=3.22+.47*down+k(t,{1.95,0,2.2,.42,2.45,.36}) local X=k(t,{0,1.16,.5,.95,1.95,.95,2.4,.98}) stand(pal,X,y,z,k(t,{0,.05,1.2,-.1,2.3,.0}),k(t,{2.3,0,2.8,.07}))
 local hug=k(t,{1.95,0,2.4,1})
 body(m,{z=.0,yaw=pi,twist=k(t,{1.95,0,2.4,.36}),lean=k(t,{0,.08,.4,.1,1.15,.42,1.6,.36,1.95,.42,2.35,-.04,3.4,.0}),roll=k(t,{2.3,0,2.7,.05,3.1,-.04,3.4,0}),pitch=k(t,{0,.0,1.1,-.1,1.6,.1,2.0,-.1,2.4,-.12,3.4,-.05}),turn=k(t,{0,-.08,.8,.05,1.3,.25,1.7,-.2,2.0,0}),tilt=k(t,{0,.0,1.5,.1,2.0,0,2.7,-.22,3.4,-.18})})
 for _,s in {1,-1} do local side=on(X-s*.82,y+.42,z-.1,s*.15,.1,1,s,0,0,1) local cup={pal.CFrame*V(0,-(H+.08)*S,0)+D(0,-.24*S,-.08*S),D(-.15,0,1),D(0,1,0),.9} local h=s==1 and on(X-.72,y+.5,z+.34,1,.05,.1,0,0,-1,1.2) or cup side=mix(side,s==1 and at(m,1,1.15,.14,.9,.45,.2,.7,0,1,-.2) or cup,k(t,{0,1,.15,1,.55,0})) put(m,s,mix(mix(side,at(m,s,1.0,.2,1.0,.4,.6,.7,0,.6,.8),k(t,{1.2,0,1.5,1,1.72,1,1.95,0})),h,hug)) end
 face.JawDrop=talk(t,.1,2.9) face.OuterBrowRaiser=k(t,{0,.5,1.2,.2,1.6,.9,2.2,.6,3.4,.3}) face.InnerBrowRaiser=k(t,{1.0,0,1.4,.9,2.2,0}) face.LipCornerDown=k(t,{1.0,0,1.4,.5,2.0,0}) face.LipCornerPuller=k(t,{2.1,0,2.5,.95}) face.EyesLookDown=k(t,{.2,0,.6,.4,1.2,.3,1.5,0}) face.EyeClosed=k(t,{2.55,0,2.7,1,3.4,1}) blinks(t,{.3,1.55})
 shot(V(-3.0,5.9,10.4),V(.22,4.55,.9),4.9-.45*k(t,{1.95,0,3.4,1}))
end
-- 11. "No lo tienes? En Sale Place te lo pruebas gratis. Y ves los sombreros nuevos cuando salen. Buscalo en Roblox."
scene[11]=function(t)
 local hop=0 for _,a in {2.6} do local u=t-a if u>=0 and u<.3 then hop=math.sin(u/.3*pi) end end
 body(m,{yaw=pi+k(t,{0,-.1,1.4,.0,2.4,-.15,3.2,-.35,4.2,-.3,4.8,-.38,6.2,-.3}),lean=k(t,{0,.08,.6,.0,1.4,.04,1.75,-.06,2.6,.0,4.3,.0,4.7,.07,6.2,.03}),roll=k(t,{0,.03,1,-.03,2.4,0}),
  pitch=k(t,{0,-.05,.5,.0,1.4,-.05,1.7,.2,2.3,.12,2.6,.0,4.2,.03,4.55,.13,5.2,.0}),turn=k(t,{0,0,.35,.2,.7,-.2,1.05,.0,2.5,.1,2.85,.6,3.4,.55,3.8,.25,4.6,.3,5.4,.08,6.2,.2}),tilt=k(t,{0,.1,1,-.08,2.6,.0,3.8,.07,4.6,-.05,5.4,.05,6.2,0})})
 local no=k(t,{0,.75,.3,1,1.15,1,1.5,0}) local wl=k(t,{1.2,0,1.6,1,2.45,1,2.95,0}) local pt=k(t,{4.1,0,4.5,1})
 for _,s in {1,-1} do local q=mix(mix(mix(lo(m,s),hip(m,s),s==1 and k(t,{2.0,0,2.4,1}) or k(t,{4.3,0,4.8,1})),shrug(m,s),no),wide(m,s),wl) if s==1 then q=mix(q,at(m,1,1.2,1.0+k(t,{4.7,0,4.82,.09,4.97,0,5.09,.07,5.25,0}),.85,-.1,1,.1,-.3,0,1),pt) else q=mix(q,at(m,-1,k(t,{2.7,1.12,3.2,1.34,3.7,1.1,4.1,1.2}),k(t,{2.7,-.05,3.2,.34,3.7,.05,4.1,-.05}),.85,.6,.2,.6,0,1,-.2),k(t,{2.3,0,2.7,.9,4.1,.9,4.6,0})) q=mix(q,wide(m,-1),k(t,{5.0,0,5.4,1})) end put(m,s,q) end
 if t>=2.6 then pal.CFrame=shoulder(m) pal:FindFirstChildWhichIsA("ParticleEmitter",true).Enabled=false end
 face.JawDrop=talk(t,.05,5.7) face.LipCornerDown=k(t,{0,.5,1.1,.5,1.4,0}) face.LipCornerPuller=k(t,{1.4,0,1.7,.7,8.4,.75}) face.OuterBrowRaiser=math.max(k(t,{0,.6,1.2,.4,1.6,.8,2.2,.3}),.9*hop) face.EyeUpperLidRaiser=.8*hop face.EyesLookUp=k(t,{1.5,0,1.65,.5,2.3,.4,2.5,0}) face.EyesLookLeft=k(t,{2.6,0,2.8,.4,3.6,.3,3.9,0}) blinks(t,{1.42,3.75,5.0,5.9})
 local z=k(t,{0,0,2.2,1}) shot(V(.1+1.8*z,5.2,11),V(.15,4.75,.3),5.6-.3*z)
end

-- BACKSTAGE: small and far away, in real seconds (T). A noob (R15, Roblox's own run and walk, the rest by hand) throws his pal away while it
-- is free (3), at the gate two players fight with Roblox's ice gears: the noob is frozen (4), the ice
-- bursts (5), he comes back and does the same to the rival (12), he climbs the tower's ladder (7) and at the end comes back running for his pal (11). All of it uses what the map has.
local ANIM={} for _,q in set:WaitForChild("Anims"):GetChildren() do local tr,len={},0 -- each part: {time, movement} in order
 local fs=q:GetKeyframes() table.sort(fs,function(a,b) return a.Time<b.Time end)
 for _,f in fs do len=math.max(len,f.Time) for _,p in f:GetDescendants() do if p:IsA("Pose") and p.Weight>0 then tr[p.Name]=tr[p.Name] or {} table.insert(tr[p.Name],{f.Time,p.CFrame}) end end end ANIM[q.Name]={tr=tr,len=len} end
local function moved(name,part,t,loop) local an=ANIM[name] local tr=an.tr[part] if not tr then return nil end if loop then t%=an.len end
 if t<=tr[1][1] then return tr[1][2] end for i=2,#tr do if t<tr[i][1] then return tr[i-1][2]:Lerp(tr[i][2],(t-tr[i-1][1])/(tr[i][1]-tr[i-1][1])) end end return tr[#tr][2] end
local function person(name) local M_=set:WaitForChild(name) local q={M=M_,j={}}
 for _,v in M_:WaitForChild("Joints"):GetChildren() do local d={a=v:GetAttribute("A"),b=v:GetAttribute("B"),c0=v:GetAttribute("C0"),c1=v:GetAttribute("C1"):Inverse()} table.insert(q.j,d) end
 table.sort(q.j,function(a,b) return (a.a=="HumanoidRootPart" and 0 or 1)<(b.a=="HumanoidRootPart" and 0 or 1) end) return q end
local noob,rival=person("Noob"),person("Rival")
-- pose(q, x, z, yaw, {{animation, second, weight, loop, only these parts}...}, y): each animation covers the ones before it
local function pose(q,x,z,yaw,list,y) local M_=q.M M_.HumanoidRootPart.CFrame=O*C(x*S,(3+(y or 0))*S,z*S)*A(0,yaw,0)
 for _,d in q.j do local m_=C() for _,e in list do if not e[5] or e[5][d.b] then local v=moved(e[1],d.b,e[2],e[4]) if v then m_=m_:Lerp(v,e[3]) end end end
  M_[d.b].CFrame=M_[d.a].CFrame*d.c0*(m_.Rotation+m_.Position*S)*d.c1 end end
local function off_(q) for _,v in q.M:GetChildren() do if v:IsA("BasePart") then v.CFrame=away end end end
local ARM={["Right Arm"]=true}
local back={} local fightReset,fightClear
local function lying(x,z) pal2.CFrame=O*C(V(x,.25,z)*S)*A(-pi/2,0,.5) end
do
-- THE FIGHT: two R15 players with Roblox's ice gears. Every key is written by hand: feet that step, hips that give, a head that follows the rival.
-- u: along the line between them (the rival on the left looks to +u, the noob to -u). Grips: {second, forward, up, right, blade forward, up, right} seen from him
local ice,puff,sparkles=set:WaitForChild("Ice"),set.Ice:WaitForChild("Puff"),set.Ice:WaitForChild("Sparkles") local shard={} for i=1,8 do shard[i]=set:WaitForChild("Shard"..i) end
local N,R_=set:WaitForChild("Noob15"),set:WaitForChild("Rival15") local COLD={[N]=set.ColdN,[R_]=set.ColdR} for q,e in COLD do e.Parent=q.LeftHand e.EmissionDirection=Enum.NormalId.Right end
local hitp=Instance.new("Part") hitp.Anchored=true hitp.CanCollide=false hitp.Transparency=1 hitp.Size=V(.2,.2,.2) hitp.CFrame=away hitp.Parent=workspace local spark=sparkles:Clone() spark.Parent=hitp
for _,e in {puff,sparkles,spark,COLD[N],COLD[R_]} do e.TimeScale=ts e.Enabled=false end
local FX,FZ=.3,-26 local PARTS={"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}
local iceMesh=ice:WaitForChild("Mesh") local iceScale=iceMesh.Scale
local cols={} local function col(list,i) local c=cols[list] if not c then c={} cols[list]=c end if not c[i] then local o={} for _,r in list do table.insert(o,r[1]) table.insert(o,r[i]) end c[i]=o end return c[i] end
local function vec(T,list,i) return V(k(T,col(list,i)),k(T,col(list,i+1)),k(T,col(list,i+2))) end
local BLADE={}
local function fighter(M_,d,T,e,tool) local function v(c,z) return c and k(T,c) or z or 0 end local base=e.base or d==1 and -pi/2 or pi/2 local dx,dz=e.base and -math.sin(base) or 1,e.base and -math.cos(base) or 0 local cx,cz=e.cx or FX,e.cz or FZ local x,z_=cx+dx*v(e.u),cz+dz*v(e.u)
 local keep=LIFE LIFE=e.life or LIFE body(M_,{x=x,y=v(e.h),z=z_,yaw=base+v(e.yaw),tip=v(e.tip),lean=v(e.lean),twist=v(e.twist),roll=v(e.roll),pitch=v(e.pitch),turn=v(e.turn),tilt=v(e.tilt),feet={[1]={x=cx+dx*v(e.fr),z=cz+dz*v(e.fr),y=v(e.yr),yaw=base+v(e.yaw)*(e.spin and 1 or .4)-.3},[-1]={x=cx+dx*v(e.fl),z=cz+dz*v(e.fl),y=v(e.yl),yaw=base+v(e.yaw)*(e.spin and 1 or .4)+.45}}}) LIFE=keep
 local F=O*C(V(x,0,z_)*S)*A(0,base+v(e.yaw),0) local hop=math.max(0,v(e.h)) local function pt(p) return F*(V(p.Z,p.Y+hop,-p.X)*S) end local function dr(p) return F:VectorToWorldSpace(V(p.Z,p.Y,-p.X)).Unit end
 local function reach(s,pos,b) local a=M_[s==1 and "RightUpperArm" or "LeftUpperArm"][(s==1 and "Right" or "Left").."ShoulderRigAttachment"] local sh=M_.UpperTorso.CFrame*M_.UpperTorso[(s==1 and "Right" or "Left").."ShoulderRigAttachment"].Position local g=pos-sh g-=b*g:Dot(b) return g.Magnitude>.05 and g.Unit or F.LookVector end
 if tool then local p,b=pt(vec(T,e.g,2)),dr(vec(T,e.g,5)) local g=reach(1,p,b) arm(M_,1,p-g*.16*S,g,b:Cross(g),1.1) local h=set[tool] h.CFrame=M_.RightHand.CFrame*C(M_.RightHand.RightGripAttachment.Position)*A(-pi/2,0,0)*h:GetAttribute("Grip"):Inverse()
  local real=M_.RightHand.CFrame.LookVector local hold_=M_.RightHand.CFrame*M_.RightHand.RightGripAttachment.Position BLADE[tool]={hold_,real}
  local w=v(col(e.l,2)) local q=vec(T,e.l,3) local free={pt(q),dr(vec(T,e.l,6)),dr(vec(T,e.l,9)),1} if w>0 then local lp=hold_-real*.92*S local lg=reach(-1,lp,real) local on_={lp-lg*.16*S,lg,lg:Cross(real),1.1} free=mix(free,on_,w) end put(M_,-1,free)
 else for _,s in {1,-1} do local L_=s==1 and e.g or e.l local i=s==1 and 2 or 3 put(M_,s,{pt(vec(T,L_,i)),dr(vec(T,L_,i+3)),dr(vec(T,L_,i+6)),1}) end end
 local f_=M_.Head:FindFirstChildOfClass("FaceControls") if f_ then for _,s in {"Left","Right"} do f_[s.."BrowLowerer"]=v(e.brow,.7) f_[s.."LipCornerPuller"]=v(e.smile) f_[s.."OuterBrowRaiser"]=v(e.up) f_[s.."EyeUpperLidRaiser"]=v(e.up) end f_.JawDrop=v(e.jaw) end end
local function frozen(M_,u) if u<=0 then return end ice.CFrame=C(M_.LowerTorso.Position+V(0,.35*S,0))*(O*A(0,M_==N and pi/2 or -pi/2,0)).Rotation*A(-pi/2,0,0) iceMesh.Scale=iceScale*(.1+.92*math.min(1,u)) end
-- broken the old way: the parts fly from the pose they had, bounce once and stay on the floor. The ice becomes pieces of glass
local flown={} local function flying(p,o,i,T,push,power,size) local rg=Random.new(40+i) local v=V(push*rg:NextNumber(-.5,5)+rg:NextNumber(-1.5,1.5),rg:NextNumber(4,11)*power,rg:NextNumber(-2,3.5)) local g=40 local fl=size
 local y0=math.max(0,o.Y/S-fl) local t1=(v.Y+math.sqrt(v.Y*v.Y+2*g*y0))/g local vb=(g*t1-v.Y)*.3 local t2=t1+2*vb/g local u=math.min(T,t2) local y=u<t1 and y0+v.Y*u-g*u*u/2 or vb*(u-t1)-g*(u-t1)^2/2 local far_=T<t2 and u or t2+.12*(1-math.exp(-(T-t2)/.12))
 local flat=A(0,rg:NextNumber(-pi,pi),0)*A(pi/2,0,0) p.CFrame=O*C(V(o.X/S+v.X*far_,fl+math.max(0,y),o.Z/S+v.Z*far_)*S)*o.Rotation:Lerp(flat,math.min(1,T/t2)) end
local burst_=nil local function burst(M_,T,push) local c=O:PointToObjectSpace(M_.LowerTorso.Position) for i,n_ in PARTS do local p=M_[n_] local z=p.Size/S flying(p,O:ToObjectSpace(p.CFrame),i,T,push,1,math.max(.15,z.Z/2)) end
 for i,p in shard do local z=p.Size/S flying(p,C(c+V((i%3-1)*1.1,(i%4-1)*1.2,(i%2)*1.2-.3)*S),i+20,T,push,1.35,z.Z/2) p.Transparency=.3+.7*math.clamp((T-1)/.6,0,1) end
 if T<.12 then ice.CFrame=O*C(c) ice.Transparency=1 if not burst_ then burst_=true sparkles:Emit(45) end end end
local lastspark=nil local function clash(T,at_,key,n) if T>=at_ and T<at_+.1 then local a,b=BLADE.IceSword,BLADE.IceBreaker if a and b then -- where the two blades are closest
  local w=a[1]-b[1] local A_,B_=a[2],b[2] local bb=A_:Dot(B_) local d_,e_=A_:Dot(w),B_:Dot(w) local den=math.max(.02,1-bb*bb) local s_=math.clamp((bb*e_-d_)/den,0,3.6*S) local p_=b[1]+B_*math.clamp((b[2]:Dot(a[1]+A_*s_-b[1])),0,3.6*S) hitp.CFrame=C((a[1]+A_*s_+p_)/2) RS:SetAttribute("gap",((a[1]+A_*s_)-p_).Magnitude/S) end if lastspark~=key then lastspark=key spark:Emit(n or 14) end end end
local GUARD={.95,3.3,.3,.45,.9,-.1}
local function keys(l) for _,r in l do if #r==1 then for _,x in GUARD do table.insert(r,x) end end end return l end
-- scene 4: they measure each other; he cuts from above and is blocked; cuts to the side and the rival ducks; the rival answers, blades lock, he kicks him away and freezes him
local n4={u={0,3.5,.35,3.1,.58,3.35,.92,1.7,1.12,1.95,1.28,1.8,1.46,1.2,1.7,1.45,1.95,1.75,2.12,1.75,2.32,2.7,2.6,3.3,2.8,3.4},
 fr={0,2.7,.12,2.7,.3,2.35,.66,2.35,.9,.85,1.3,.85,1.44,.35,1.72,.35,1.9,.95,2.14,.95,2.34,2.35,2.5,2.35,2.66,2.7},yr={0,0,.12,0,.2,.15,.3,0,.66,0,.78,.45,.9,0,1.3,0,1.37,.2,1.44,0,1.72,0,1.81,.2,1.9,0,2.14,0,2.22,.7,2.34,0,2.5,0,2.58,.2,2.66,0},
 fl={0,4.2,.24,4.2,.44,3.85,.76,3.85,.96,2.55,1.4,2.55,1.56,2.1,1.84,2.1,2.0,2.55,2.2,2.55,2.42,4.2},yl={0,0,.24,0,.34,.12,.44,0,.76,0,.86,.25,.96,0,1.4,0,1.48,.15,1.56,0,1.84,0,1.92,.12,2.0,0,2.2,0,2.3,.4,2.42,0},
 h={0,-.25,.3,-.18,.58,-.42,.76,.0,.95,-.5,1.15,-.25,1.3,-.35,1.46,-.5,1.7,-.35,1.95,-.4,2.12,-.3,2.32,-.15,2.55,-.75,2.85,-.35},
 yaw={0,-.35,.58,-.65,.92,.1,1.15,-.1,1.28,-.7,1.48,.55,1.68,.75,1.95,-.1,2.12,-.1,2.3,.35,2.7,-.3},tip={0,0,.92,.12,1.2,.0,2.1,.0,2.24,-.42,2.45,-.2,2.65,.1,2.85,-.05},
 lean={0,.15,.5,-.15,.62,-.2,.92,.45,1.15,.1,1.46,.35,1.7,.2,1.95,.1,2.12,.0,2.24,.3,2.42,-.2,2.62,.4,2.85,-.18},twist={0,-.15,.58,-.35,.92,.2,1.28,-.5,1.48,.35,1.7,.5,1.95,.0,2.24,-.2,2.7,.0},roll={0,.04,.58,.1,.92,-.05,1.3,-.1,1.55,.12,1.9,0,2.3,.12,2.6,-.08,2.85,0},
 pitch={0,-.05,.58,.15,.92,-.1,1.46,-.3,1.8,0,2.12,-.05,2.24,.3,2.45,-.3,2.65,-.1,2.85,.1},turn={0,.35,.58,.6,.92,-.1,1.28,.7,1.48,-.6,1.7,-.7,1.95,.1,2.3,-.2,2.7,.35},
 brow={0,.8,2.1,.8,2.2,0,2.6,.5,2.75,0},up={2.1,0,2.2,1,2.5,.2,2.75,.3,2.9,1},jaw={0,0,.6,0,.85,.7,1.05,.1,1.3,.1,1.45,.6,1.7,.2,2.1,.1,2.2,.9,2.5,.3,2.8,.4,2.95,.9},
 g=keys{{0},{.25,1.0,3.5,.2,.3,.95,-.15},{.58,-.05,5.0,.45,-.6,.8,.1},{.72,.35,5.4,.35,-.1,1,.05},{.92,1.25,4.3,.25,.9,.4,.0},{1.0,1.2,4.35,.25,.88,.48,.0},{1.12,1.0,4.3,.35,.6,.8,.1},{1.28,.15,4.05,1.25,-.35,.35,.9},{1.38,.95,4.4,.95,.6,.05,.8},{1.46,1.35,4.45,.25,1,.0,.05},{1.55,1.0,4.25,-.55,.45,-.05,-.9},{1.68,.6,3.8,-.75,-.2,.15,-.95},{1.82,.75,3.4,-.3,.2,.75,-.6},{1.95,1.05,3.35,.1,.12,1,.05},{2.12,.9,3.45,.1,.0,1,.05},{2.24,.55,4.5,1.0,-.35,.85,.45},{2.45,.35,4.2,1.25,.0,.8,.6},{2.65,.9,3.0,.6,.6,.6,.4},{2.85,.95,3.9,.35,.1,.9,-.5}},
 l={{0,1,.7,3,-.3,1,0,0,0,1,0},{1.0,1,.7,3,-.3,1,0,0,0,1,0},{1.2,0,.6,3.4,-1.2,.6,.3,-.5,.3,0,1},{1.46,0,-.2,3.4,-1.35,-.2,-.2,-1,0,-1,0},{1.7,0,.2,3.0,-1.3,.2,-.5,-.8,0,-.5,1},{1.95,1,.7,3,-.5,1,0,0,0,1,0},{2.12,1,.7,3,-.5,1,0,0,0,1,0},{2.24,0,.9,4.4,-1.2,.7,.5,-.5,.4,.2,1},{2.45,0,.4,4.2,-1.6,.2,.5,-.9,.5,-.6,0},{2.62,0,.7,2.6,-1.1,.7,-.5,-.2,0,-.6,1},{2.85,0,1.05,4.5,-.35,.25,.85,.4,.9,0,-.2}}}
local r4={u={0,-2.5,.4,-2.2,.7,-2.35,.92,-2.4,1.02,-2.75,1.2,-2.6,1.46,-2.95,1.72,-2.6,1.95,-1.0,2.04,-.85,2.18,-.5,2.27,-.5,2.5,-.8,2.8,-1.0,3.35,-1.0,3.85,.35},
 fr={0,-1.65,.1,-1.65,.28,-1.4,.93,-1.4,1.05,-1.85,1.32,-1.85,1.44,-2.25,1.74,-2.25,1.92,-.25,2.06,-.25,2.18,1.3,2.26,1.25,2.46,-.3,2.68,-.3,3.4,-.35,3.6,1.15},yr={0,0,.1,0,.19,.12,.28,0,.93,0,.99,.1,1.05,0,1.32,0,1.38,.12,1.44,0,1.74,0,1.83,.4,1.92,0,2.06,0,2.12,1.2,2.18,2.5,2.26,2.4,2.46,0,2.68,0,3.4,0,3.5,.35,3.6,0},
 fl={0,-3.3,.96,-3.3,1.08,-3.6,1.88,-3.6,2.04,-.9,2.5,-.9,2.66,-1.9,3.56,-1.9,3.78,-.55},yl={0,0,.96,0,1.02,.1,1.08,0,1.88,0,1.96,.3,2.04,0,2.5,0,2.58,.2,2.66,0,3.56,0,3.67,.25,3.78,0},
 h={0,-.3,.4,-.2,.85,-.35,1.02,-.7,1.2,-.4,1.28,-.75,1.4,-1.6,1.6,-1.4,1.78,-.7,1.95,-.3,2.16,-.05,2.5,-.45,2.8,-.35,3.35,-.35,3.6,-.3,3.85,-.02},
 yaw={0,.35,.85,.15,1.02,.1,1.44,.4,1.72,.7,1.95,-.15,2.16,-.5,2.5,.1,2.8,.35,3.4,.35,3.85,.1},tip={0,0,1.02,-.08,1.25,0,2.05,-.05,2.16,-.32,2.5,.05,3.5,0,3.85,-.06},
 lean={0,.15,.85,.05,1.02,-.1,1.25,.05,1.44,.6,1.6,.55,1.95,.25,2.16,-.05,2.5,.15,2.75,.18,3.3,.15,3.6,.1,3.85,-.25},twist={0,.15,.9,-.1,1.44,-.25,1.72,-.5,1.95,.3,2.16,.2,2.5,0,2.75,.35,3.3,.35,3.85,-.1},roll={0,-.04,1.02,.06,1.44,-.1,1.9,.05,2.16,.12,2.5,0},
 pitch={0,.0,.75,.15,.92,.2,1.05,-.05,1.44,.25,1.65,.3,1.95,0,2.16,-.2,2.6,0,3.85,.12},turn={0,-.35,.9,-.05,1.44,-.1,1.72,-.2,1.95,-.1,2.16,.3,2.8,-.6,3.4,-.6,3.85,0},
 brow={0,.6,.8,0,1.1,.6,1.35,0,1.6,.9},up={.7,0,.88,1,1.1,.1,1.3,.8,1.6,0},jaw={0,0,.85,.1,1.0,.6,1.2,.1,1.75,.2,1.95,.7,2.05,.3,2.16,.8,2.5,.1,2.75,.5,3.3,.4,3.5,.1},smile={2.2,0,2.6,.8,3.9,.9},
 g=keys{{0},{.3,1.0,3.2,.35,.55,.8,-.1},{.7,.75,3.8,.6,.35,.8,-.4},{.79,1.05,4.5,.8,.5,.5,-.7},{.88,1.0,5.0,.8,.12,.2,-1},{.96,.95,4.9,.8,.1,.12,-1},{1.04,.85,4.5,.8,.1,.1,-1},{1.13,1.0,4.1,.75,.5,.5,-.6},{1.22,.9,3.5,.6,.35,.8,-.3},{1.34,.75,2.7,1.0,-.15,.65,.55},{1.44,.65,2.05,1.35,-.3,.15,.95},{1.53,.5,1.95,1.3,-.45,.35,.8},{1.6,.35,1.95,1.05,-.6,.5,.6},{1.74,.15,2.5,1.15,-.75,.0,.65},{1.86,.9,3.0,.8,.5,-.05,.8},{1.95,1.3,3.75,-.1,.6,.75,.0},{2.06,1.2,3.95,.1,.45,.88,.0},{2.16,.5,3.8,1.0,-.1,.9,.4},{2.45,.2,2.9,1.2,-.3,.6,.7},{2.75,-.15,2.65,1.2,-.8,-.2,.5},{3.3,-.15,2.65,1.2,-.8,-.2,.5},{3.55,.4,3.6,.7,-.2,.9,.2},{3.85,-.1,5.2,.3,-.7,.7,.05}},
 l={{0,1,.7,3,-.3,1,0,0,0,1,0},{.7,1,.7,3,-.3,1,0,0,0,1,0},{.86,0,1.05,4.85,-.95,.3,.9,.0,1,-.2,0},{1.05,0,.95,4.35,-.95,.3,.9,.0,1,-.2,0},{1.25,.6,.7,3.2,-.5,.8,.2,.4,0,1,0},{1.44,0,.9,1.7,-1.1,.6,-.7,-.2,0,-.5,1},{1.72,0,1.0,2.7,-1.0,.8,0,.2,0,-1,.3},{1.95,0,-.1,3.0,-1.35,-.3,-.6,-.6,0,0,1},{2.16,0,-.3,3.5,-1.5,-.2,.2,-.9,0,-.8,.2},{2.5,0,.5,3.2,-1.2,.6,.1,-.4,.2,-.8,.6},{2.75,0,1.6,4.0,-.55,.25,.95,.0,1,-.2,0},{3.3,0,1.62,4.0,-.55,.25,.95,.0,1,-.2,0},{3.55,.3,1.0,3.6,-.4,.7,.5,.4,.3,.4,1},{3.85,1,.7,4.6,-.2,.4,.8,.2,.4,0,1}}}
back[4]=function(T) local tf=math.min(T,3.12) n4.life=tf fighter(N,-1,tf,n4,"IceSword") fighter(R_,1,T,r4,"IceBreaker") clash(T,.92,"4a",18) clash(T,1.95,"4b",18)
 COLD[R_].Enabled=T>2.72 and T<3.3 frozen(N,k(T,{2.98,0,3.4,1})) puff.Enabled=T>3.05 and T<3.45 end
-- scene 5: the blow with the whole body, the ice bursts, and he shows off until he hears something
local r5={u={0,.35,.3,.2,.43,1.05,.7,1.1,1.1,.9,2.4,.9},fr={0,1.15,.26,1.15,.41,2.0,.95,2.0,1.15,1.5},yr={0,0,.26,0,.33,.4,.41,0,.95,0,1.05,.15,1.15,0},fl={0,-.55,.4,-.55,.56,.0,1.15,.0,1.35,.3},yl={0,0,.4,0,.48,.15,.56,0,1.15,0,1.25,.1,1.35,0},
 h={0,-.05,.24,.0,.43,-.6,.55,-.75,.8,-.65,1.15,-.05,1.4,.0,1.55,-.12,1.72,.0,2.4,-.04},yaw={0,.1,.3,.2,.43,-.1,.8,-.1,1.2,-.75,1.95,-.75,2.2,-.5},tip={0,-.06,.28,-.14,.43,.14,.8,.08,1.15,0},
 lean={0,-.25,.28,-.4,.43,.5,.56,.62,.8,.5,1.15,.0,1.5,-.1,2.0,.0,2.4,.05},twist={0,-.1,.28,-.15,.43,.1,.8,.05,1.2,-.15,2.4,-.1},roll={1.2,0,1.5,.06,1.9,-.04,2.4,0},pitch={0,.12,.28,.3,.43,-.15,.7,-.05,1.15,.05,1.5,.15,1.7,.05,2.4,.05},turn={0,0,.8,.0,1.2,-.4,1.9,-.45,2.08,.55,2.4,.65},tilt={1.2,0,1.5,.14,1.9,-.05,2.4,.05},
 brow={0,.9,.8,.6,1.1,0,2.05,0},smile={0,.8,.9,.6,1.2,1,1.95,1,2.1,0},up={1.95,0,2.1,1},jaw={0,.1,.3,.2,.43,.9,.7,.4,1.0,.1,1.3,.5,1.8,.4,2.0,.1,2.15,.4},
 g={{0,-.1,5.2,.3,-.7,.7,.05},{.27,-.25,5.35,.25,-.92,.4,.05},{.35,.4,5.3,.2,.3,.95,.0},{.43,1.35,4.0,.1,.95,.3,.0},{.52,1.2,2.9,.05,.95,-.12,.0},{.8,1.15,2.75,.05,.95,-.1,.0},{1.0,.95,3.0,.5,.4,.85,.2},{1.25,.55,3.3,.8,-.75,.65,.12},{2.4,.55,3.3,.8,-.75,.65,.12}},
 l={{0,1,.7,4.6,-.2,.4,.8,.2,.4,0,1},{.85,1,.7,3,-.3,1,0,0,0,1,0},{1.05,0,.5,2.8,-1.2,.4,-.7,-.2,0,0,1},{1.35,0,.35,3.6,-1.4,.2,.8,-.2,.3,0,1},{1.52,0,.3,5.3,-1.15,-.05,1,-.1,.2,0,1},{1.62,0,.35,4.9,-1.2,.0,1,-.1,.2,0,1},{1.74,0,.3,5.35,-1.15,-.05,1,-.1,.2,0,1},{1.95,0,.35,4.8,-1.2,.1,1,-.1,.2,0,1},{2.2,0,.45,2.9,-1.2,.3,-.8,-.2,0,0,1}}}
back[5]=function(T) n4.life=3.12 fighter(N,-1,3.12,n4,"IceSword") fighter(R_,1,T,r5,"IceBreaker") local hit=.45 if T<hit then frozen(N,1) else burst(N,T-hit,1) local u=math.min(T-hit,.62) set.IceSword.CFrame=O*C(V(FX+3.6+3.2*u,math.max(.25,3.4+6*u-20*u*u),FZ-1.6*u)*S)*A(0,2+u*3,0)*A(0,0,u<.62 and u*14 or .62*14)*A(0,0,0) end
 if T>1.35 then local w=math.clamp((T-1.35)/.25,0,1) for _,n_ in PARTS do N[n_].Transparency=w end set.IceSword.Transparency=w for _,p in shard do p.Transparency=math.max(p.Transparency,w) end end end
-- scene 12: the noob comes back, jumps on him, spins, takes the gear off his hands, freezes him and touches the ice with the tip
local function run(T,u,s) local a=T*2*pi*2.7+(s==1 and 0 or pi) return u-.95*math.sin(a)*-1,math.max(0,.85*math.cos(a)) end
local n12={u={0,6.0,.42,3.9,.66,1.75,.85,1.95,1.05,1.7,1.22,1.35,1.5,1.7,1.9,1.7,2.05,1.95,2.16,1.1,2.4,1.5,2.9,1.5},
 fr={.4,3.2,.62,.95,.84,.95,1.0,1.9,1.18,.55,1.36,.55,1.5,1.0,2.04,1.0,2.15,.3,2.3,.3,2.45,1.1},yr={.4,.3,.5,.9,.62,0,.84,0,1.0,.3,1.18,0,1.36,0,1.43,.12,1.5,0,2.04,0,2.1,.25,2.15,0,2.3,0,2.38,.15,2.45,0},
 fl={.4,4.6,.68,2.6,.92,2.6,1.08,.9,1.26,2.2,1.42,2.2,1.56,2.6,2.14,2.6,2.28,2.0,2.45,2.0},yl={.4,.1,.52,1.1,.68,0,.92,0,1.08,.3,1.26,0,1.42,0,1.49,.12,1.56,0,2.14,0,2.2,.1,2.28,0},
 h={0,-.2,.36,-.45,.52,1.0,.64,.1,.7,-.75,.86,-.4,1.05,-.25,1.22,-.45,1.5,-.25,2.05,-.4,2.16,-.45,2.42,-.05,2.9,.0},yaw={0,0,.36,-.3,.66,.05,.86,-.3,1.22,2*pi+.15,1.5,2*pi-.35,2.05,2*pi-.6,2.16,2*pi+.1,2.42,2*pi+1.0,2.9,2*pi+1.05},spin=true,
 tip={0,.22,.36,.05,.52,-.1,.68,.15,.9,0},lean={0,.25,.36,.2,.5,-.35,.68,.55,.88,.05,1.22,.25,1.5,.05,1.85,.1,2.05,-.05,2.16,.4,2.42,-.05,2.6,-.12},twist={0,0,.5,-.2,.66,.15,.86,-.4,1.22,.35,1.5,.3,1.9,.3,2.05,-.4,2.16,.25,2.42,0},roll={.8,0,1.0,.1,1.3,-.05,1.5,0},
 pitch={0,.1,.5,-.15,.68,-.1,1.22,0,2.05,0,2.42,.15,2.9,.1},turn={0,0,.86,.3,.98,.9,1.08,-.8,1.22,-.1,1.5,.0,2.05,.7,2.16,-.1,2.42,-.2,2.9,.0},tilt={1.5,0,1.9,.12,2.1,0},
 brow={0,.9,1.4,.7,2.2,.3,2.4,0},smile={1.3,0,1.6,.9,2.9,1},up={2.1,0,2.4,.6},jaw={0,.4,.5,.6,.64,1,.85,.2,1.1,.3,1.22,.9,1.45,.1,2.0,.1,2.4,.8,2.9,.6},
 g={{0,.7,3.1,.9,-.3,.9,.3},{.34,.2,4.4,.7,-.5,.85,.1},{.5,-.05,5.4,.35,-.6,.8,.0},{.66,1.2,4.6,.3,.85,.5,.0},{.74,1.15,4.5,.3,.83,.56,.0},{.88,.9,3.7,.8,.1,.7,.7},{1.0,.8,3.4,1.1,.1,.15,1},{1.14,1.2,3.2,.7,.5,.35,.8},{1.22,1.3,3.6,.25,.7,.7,.1},{1.34,.9,3.6,-.5,.3,.6,-.75},{1.55,.55,2.6,.95,.2,-.35,.9},{1.9,.3,2.8,1.1,.5,-.1,.8},{2.04,.15,3.3,.95,.98,.05,.1},{2.16,1.55,3.5,.35,1,.0,-.05},{2.26,1.3,3.5,.4,.95,.2,.0},{2.45,.35,4.9,.95,.05,1,.1},{2.9,.35,5.1,.95,.0,1,.1}},
 l={{0,0,.2,3.2,-1.2,.3,-.7,-.2,0,0,1},{.17,0,1.0,3.6,-.9,.7,.4,0,0,0,1},{.34,0,.3,3.4,-1.2,.4,-.4,-.3,0,0,1},{.48,1,.7,4.6,-.2,.4,.8,.2,.4,0,1},{.74,1,.7,3,-.3,1,0,0,0,1,0},{.9,0,.5,3.4,-1.2,.4,0,-.7,0,-1,0},{1.22,0,-.2,3.3,-1.4,-.2,-.2,-1,0,-1,0},{1.4,0,1.55,4.0,-.55,.25,.95,.0,1,-.2,0},{1.85,0,1.6,4.0,-.55,.25,.95,.0,1,-.2,0},{2.05,0,.8,3.4,-1.1,.7,.1,-.4,0,-.8,.6},{2.2,0,-.2,3.0,-1.4,-.2,-.4,-.8,0,-.8,.4},{2.45,0,.4,2.6,-1.15,-.1,-.6,.8,-.4,0,.9},{2.9,0,.4,2.6,-1.15,-.1,-.6,.8,-.4,0,.9}}}
local r12={u={0,.9,.2,.9,.5,-1.3,.66,-1.65,.78,-2.0,1.1,-1.9,1.24,-2.2,1.45,-2.75,1.6,-2.8},fr={0,1.5,.2,1.5,.44,-.75,.68,-.75,.8,-1.1,1.26,-1.1,1.4,-2.2},yr={0,0,.2,0,.32,.3,.44,0,.68,0,.74,.08,.8,0,1.26,0,1.33,.25,1.4,0},fl={0,.3,.14,.3,.36,-2.4,.7,-2.4,.84,-2.9,1.36,-2.9,1.5,-3.4},yl={0,0,.14,0,.25,.3,.36,0,.7,0,.77,.1,.84,0,1.36,0,1.43,.15,1.5,0},
 h={0,-.05,.2,.05,.45,-.3,.64,-.4,.76,-1.35,1.0,-.8,1.22,-.6,1.32,-.75,1.6,-.2},yaw={0,-.4,.2,-.1,.5,.15,.78,.1,1.1,.1,1.26,.55,1.6,.05},tip={0,0,.76,-.15,1.0,-.03,1.26,-.1,1.6,-.12},lean={0,.0,.2,-.1,.6,.1,.76,-.2,1.0,.1,1.26,-.15,1.6,-.12},twist={0,0,.6,-.1,1.1,-.1,1.26,.5,1.6,0},roll={1.1,0,1.28,.16,1.6,0},
 pitch={0,.05,.2,.15,.6,.25,.78,.05,1.2,0,1.4,.1,1.6,.12},turn={0,.5,.2,.1,1.2,0,1.28,.6,1.45,.25,1.55,-.2,1.68,.2},tilt={1.3,0,1.5,.12},brow={0,0,.4,.5,1.2,.4,1.3,0},up={0,.6,.2,1,.6,.7,1.1,.2,1.26,1},jaw={0,.3,.2,.7,.6,.3,.76,.7,1.1,.2,1.26,.8,1.6,.9},
 g={{0,.55,3.3,.8,-.75,.65,.12},{.18,.6,3.4,.8,-.6,.75,.1},{.4,.8,3.9,.7,.3,.8,-.3},{.6,1.0,5.05,.8,.12,.2,-1},{.68,.95,4.95,.8,.1,.12,-1},{.78,.85,4.4,.8,.1,.08,-1},{.92,1.05,4.0,.7,.55,.5,-.6},{1.05,1.0,3.5,.5,.5,.8,-.2},{1.22,1.15,3.4,.35,.6,.75,-.1},{1.3,.7,3.3,-.6,.4,.4,-.8}},
 l={{0,0,.45,2.9,-1.2,.3,-.8,-.2,0,0,1},{.3,0,.8,3.4,-1.1,.7,.2,-.2,0,-.8,.5},{.58,0,1.05,4.9,-.95,.3,.9,.0,1,-.2,0},{.8,0,.95,4.2,-.95,.3,.9,.0,1,-.2,0},{1.0,.8,.7,3,-.3,1,0,0,0,1,0},{1.22,.8,.7,3,-.3,1,0,0,0,1,0},{1.3,0,.5,3.6,-1.4,.3,.3,-.8,.4,-.6,.4}}}
-- after he loses the gear both hands are open in front of him: wait!
local r12b={} for a,b in r12 do r12b[a]=b end r12b.g={{1.22,1.15,3.4,.35,.8,.3,0,0,0,-1},{1.32,.6,3.4,-.5,.5,.1,-.7,0,-.6,-.5},{1.48,1.15,4.0,.85,.2,.95,.15,1,-.1,0},{1.58,1.35,4.1,.8,.2,.95,.1,1,-.1,0},{1.68,1.2,4.0,.85,.2,.95,.15,1,-.1,0}} r12b.l={{1.22,0,.9,3.2,-.5,.8,.3,0,0,0,1},{1.32,0,.5,3.6,-1.4,.3,.3,-.8,.4,-.6,.4},{1.48,0,1.15,4.0,-.85,.2,.95,-.15,1,-.1,0},{1.58,0,1.35,4.1,-.8,.2,.95,-.1,1,-.1,0},{1.68,0,1.2,4.0,-.85,.2,.95,-.15,1,-.1,0}}
back[12]=function(T) local e=n12 if T<.4 then e={} for a,b in n12 do e[a]=b end local u=k(T,n12.u) local a,ya=run(T,u,1) local b,yb=run(T,u,-1) local w=math.clamp((T-.3)/.1,0,1) e.fr={0,a+(3.2-a)*w} e.yr={0,ya+(.3-ya)*w} e.fl={0,b+(4.6-b)*w} e.yl={0,yb+(.1-yb)*w} for _,q in {"fr","yr","fl","yl"} do table.insert(e[q],1) table.insert(e[q],e[q][2]) end end
 fighter(N,-1,T,e,"IceSword") local tf=math.min(T,1.7) r12.life=tf r12b.life=tf local off=1.22 if T<off then fighter(R_,1,tf,r12,"IceBreaker") else fighter(R_,1,tf,r12b,nil) local u=math.min(T-off,.72) local w=u/.72 set.IceBreaker.CFrame=O*C(V(FX-1.0-1.2*u,math.max(.2,3.5+9*u-18.5*u*u),FZ-.3-4.6*u)*S)*A(0,-.6,0)*A(0,0,pi/2+4*pi*w) end
 clash(T,.66,"12a",18) clash(T,1.2,"12b",18) COLD[N].Enabled=T>1.42 and T<1.85 local hit=2.12 if T<hit then frozen(R_,k(T,{1.6,0,1.95,1})) puff.Enabled=T>1.65 else burst(R_,T-hit,-1) end end

-- THE NOOB ALONE, in R15 too. Roblox's own run and walk carry him from place to place; the rest is written by hand
local RIG={{"HumanoidRootPart","LowerTorso","Root"},{"LowerTorso","UpperTorso","Waist"},{"UpperTorso","Head","Neck"}} for _,p in {"Left","Right"} do for _,q in {{"UpperTorso",p.."UpperArm",p.."Shoulder"},{p.."UpperArm",p.."LowerArm",p.."Elbow"},{p.."LowerArm",p.."Hand",p.."Wrist"},{"LowerTorso",p.."UpperLeg",p.."Hip"},{p.."UpperLeg",p.."LowerLeg",p.."Knee"},{p.."LowerLeg",p.."Foot",p.."Ankle"}} do table.insert(RIG,q) end end
local function gait(M_,x,z,yaw,name,t) M_.HumanoidRootPart.CFrame=O*C(V(x,3.183,z)*S)*A(0,yaw,0) for _,q in RIG do local v=moved(name,q[2],t,true) or C() joint(M_,q[1],q[2],q[3],v.Rotation+v.Position*S) end end
local function pose15(M_) local o={} for _,q in RIG do local n_=q[3].."RigAttachment" o[q[2]]=(M_[q[1]].CFrame*M_[q[1]][n_].CFrame):ToObjectSpace(M_[q[2]].CFrame*M_[q[2]][n_].CFrame) end return {M_.HumanoidRootPart.CFrame,o} end
local function between(M_,a,b,w) M_.HumanoidRootPart.CFrame=a[1]:Lerp(b[1],w) for _,q in RIG do joint(M_,q[1],q[2],q[3],a[2][q[2]]:Lerp(b[2][q[2]],w)) end end
local function smooth(u) u=math.clamp(u,0,1) return u*u*(3-2*u) end
do local five=back[5] back[5]=function(T) five(T)
 if T>=1.62 then local w=(2.45-T)/.83 local dx,dz=.9,9.5 local fade=math.clamp(1-(T-1.62)/.2,0,1) for _,n_ in PARTS do N[n_].Transparency=fade end set.IceSword.Transparency=fade gait(N,FX+5.5-dx*w,FZ-dz*w,pi+math.atan2(dx,dz),"run15",T-1.62) local h=set.IceSword h.CFrame=N.RightHand.CFrame*C(N.RightHand.RightGripAttachment.Position)*A(-pi/2,0,0)*h:GetAttribute("Grip"):Inverse() end end end
-- scene 3: he looks at his pal, throws it over his shoulder height like a ball, dusts his hands off and strolls away
local e3={base=-3*pi/4,cx=5.1,cz=-23,spin=true,u={0,0,.3,-.28,.46,-.3,.64,.5,.85,.55,1.2,.1,1.7,.1},fr={0,-.2,1.3,-.2},yr={0,0,1,0},fl={0,.35,.4,.35,.58,1.0,1.1,1.0,1.28,.3},yl={0,0,.4,0,.49,.4,.58,0,1.1,0,1.19,.15,1.28,0},
 h={0,-.08,.4,-.3,.56,-.25,.7,-.4,1.1,-.1,1.7,-.03},yaw={0,0,.4,-.5,.64,.35,.9,.2,1.15,0,1.4,.1,1.72,.75},tip={0,0,.42,-.1,.64,.14,1.1,0},lean={0,.06,.4,-.2,.64,.22,.85,.25,1.15,.05,1.4,.08,1.7,0},twist={0,0,.4,-.4,.64,.3,.85,.3,1.15,0},roll={0,.04,.4,.08,.64,-.08,1.1,0},
 pitch={0,-.25,.22,-.2,.4,.1,.64,-.1,1.0,-.25,1.35,-.2,1.6,.1},turn={0,-.45,.2,-.4,.4,.5,.64,-.1,1.0,0,1.3,0,1.5,.35,1.7,0},tilt={0,.12,.3,0,1.0,.1,1.5,0},brow={0,.9,.7,.9,1.1,0},smile={.9,0,1.2,.9},up={1.1,0,1.3,.7},jaw={.3,0,.55,.6,.8,.2,1.3,.1},
 g={{0,1.15,3.35,.75,.25,.95,.1,-.6,.1,-.8},{.2,1.1,3.4,.8,.25,.95,.1,-.6,.1,-.8},{.42,-.85,4.6,1.15,-.45,.85,.1,.85,.45,-.2},{.53,.25,5.3,1.3,.1,1,.1,1,0,-.1},{.63,1.5,4.5,1.25,.95,.3,0,.3,-.95,0},{.76,1.35,2.9,.6,.6,-.8,-.2,-.6,-.6,-.4},{.95,.8,2.9,.3,.85,.1,-.3,0,-.2,-1},{1.04,.95,3.25,.16,.9,.3,-.2,0,-.1,-1},{1.14,.95,2.95,.16,.9,.1,-.2,0,-.1,-1},{1.24,.95,3.25,.16,.9,.3,-.2,0,-.1,-1},{1.34,.95,3.0,.2,.9,.1,-.2,0,-.1,-1},{1.56,.35,2.0,1.15,.25,-1,.05,0,0,-1},{1.8,.3,1.95,1.15,.25,-1,.05,0,0,-1}},
 l={{0,0,.1,1.95,-1.15,.2,-1,-.05,0,0,1},{.25,0,.15,2.0,-1.2,.2,-1,-.05,0,0,1},{.42,0,1.3,4.0,-.7,.9,.3,0,0,-1,.2},{.63,0,-.1,2.9,-1.35,-.3,-.8,-.4,0,0,1},{.8,0,.2,2.6,-1.2,.4,-.8,0,0,0,1},{.95,0,.8,2.95,-.3,.85,.2,.3,0,.2,1},{1.04,0,.95,2.95,-.16,.9,.1,.2,0,.1,1},{1.14,0,.95,3.25,-.16,.9,.3,.2,0,.1,1},{1.24,0,.95,2.95,-.16,.9,.1,.2,0,.1,1},{1.34,0,.95,3.2,-.2,.9,.3,.2,0,.1,1},{1.56,0,.35,2.0,-1.15,.25,-1,-.05,0,0,1},{1.8,0,.3,1.95,-1.15,.25,-1,-.05,0,0,1}}}
local function held() local h=N.RightHand.CFrame return h*C(-.28*S,-.95*S,0)*A(pi,0,0)*A(0,pi/2,0) end
local left3
back[3]=function(T) local OUT=.62 fighter(N,-1,math.min(T,OUT),e3,nil) local at_=O:ToObjectSpace(held()) if T>OUT then left3=at_ fighter(N,-1,math.min(T,1.72),e3,nil) end
 if T>1.55 then local a=pose15(N) local u=T-1.55 gait(N,5.17+5.2*u,-23.07-.9*u,-pi/2+.17,"walk15",u*.95+.1) between(N,a,pose15(N),smooth(u/.22)) end
 if T<=OUT then pal2.CFrame=O*at_ else local u=(T-OUT)/.5 local b=C(V(6.0,.22,-20.7)*S)*A(-pi/2,0,-.5) if u>=1 then pal2.CFrame=O*b else local p=at_.Position:Lerp(b.Position,u)+V(0,1.6*S*4*u*(1-u)*.5,0) pal2.CFrame=O*(C(p)*at_.Rotation:Lerp(b.Rotation,smooth(u))*A(0,0,2*pi*smooth(u))) end end end
-- scene 7: up the tower's ladder. A hand and the opposite foot go to the next rung together, then the other two; on top he holds the edge and looks around
local RUNG={17.2,19.2,21.2,22.4}
back[7]=function(T) local c=1.25 local function step_(off) local u=T/c-off local n_=math.floor(u) local f_=(u-n_)/.44 local q=n_+smooth(f_) if q>=3 then return 3,0 end return math.max(0,q),(f_<1 and n_>=0) and math.sin(f_*pi) or 0 end
 local a,la=step_(0) local b,lb=step_(.5) local function rung(q) local i=math.min(3,math.floor(q)) return RUNG[i+1]+((RUNG[i+2] or RUNG[i+1])-RUNG[i+1])*(q-i) end
 local fy=13.2+(a+b) local y=fy-.35 local top=smooth((T-3.55)/.4)
 body(N,{x=33+.1*(la-lb),y=y,z=-93.55,yaw=0,lean=.1+.05*(la+lb),roll=.07*(la-lb),twist=.08*(la-lb),pitch=.22-.1*top,turn=.12*(la-lb)+.9*top*math.sin(math.min(1,(T-3.55)/.5)*pi/2),feet={[1]={x=33.08,z=-94.72+.45*lb,y=13.2+2*b+.12*lb-y,yaw=-.12},[-1]={x=32.92,z=-94.72+.45*la,y=13.2+2*a+.12*la-y,yaw=.12}}})
 for _,s in {1,-1} do local q,l_=s==1 and a or b,s==1 and la or lb put(N,s,on(33+s*.62,rung(q)+.2+.25*l_,-94.72+.35*l_,0,.15,-1,0,-1,-.1,1)) end end
-- scene 11: he comes back running from the castle, brakes, picks his pal up with both hands, lifts it, jumps for joy and hugs it
local X11,Z11=2.55,-26.6 local e11={base=pi+.12,cx=X11,cz=Z11,u={4.9,-.3,5.1,.1,5.3,-.05,5.75,.25,6.2,.05,6.6,.0},fr={4.9,.35,5.9,.35,6.05,.05},yr={5.9,0,5.98,.1,6.05,0,6.45,0,6.64,.6,6.86,0},fl={4.9,-.4,5.12,-.4,5.28,-.25},yl={5.12,0,5.2,.12,5.28,0},
 h={4.9,-.25,5.1,-.45,5.3,-.15,5.72,-1.25,5.9,-1.2,6.2,-.1,6.4,-.3,6.62,-.02,6.88,-.2,7.1,-.06,8.4,-.04},tip={5.3,0,5.72,.25,5.9,.22,6.2,-.04},lean={4.9,-.1,5.1,-.2,5.3,.1,5.72,1.1,5.9,1.05,6.2,-.12,6.4,.1,6.6,-.15,6.88,.12,7.1,.02,7.5,.06,8.4,.02},twist={7.0,0,7.4,.14,7.9,-.12,8.4,-.05},roll={7.0,0,7.4,.06,7.9,-.06,8.4,0},
 pitch={4.9,-.1,5.2,-.3,5.72,.1,5.9,.1,6.2,.35,6.9,.25,7.15,-.2,7.7,-.2,7.95,.0,8.4,.02},turn={7.6,0,7.95,.3,8.4,.3},tilt={7.0,0,7.3,.2,7.8,.15,8.1,-.05},brow={5.0,.5,5.3,0},up={4.9,.8,5.2,1,5.9,.3,6.2,1,7.0,.4,8.4,.5},jaw={4.9,.5,5.3,.7,5.8,.2,6.2,.9,6.9,.7,7.3,.15},smile={5.3,0,5.9,.7,6.2,1},
 g={{4.9,.5,2.6,1.2,.7,-.5,.2,0,-.4,-1},{5.1,.6,3.2,1.5,.6,.3,.7,.1,-1,0},{5.35,.6,2.6,1.1,.6,-.7,0,0,-.3,-1},{5.72,1.35,.75,.72,.7,-.7,0,0,-.2,-1},{5.9,1.35,.72,.66,.7,-.7,0,0,-.1,-1},{6.05,1.3,2.6,.68,.9,.1,0,0,0,-1},{6.13,1.15,4.2,.95,.5,.8,0,0,0,-1},{6.24,.4,5.65,.98,.1,1,0,0,0,-1},{6.4,.45,5.45,.98,.15,1,0,0,0,-1},{6.6,.35,5.75,.98,.1,1,0,0,0,-1},{6.9,.45,5.4,.98,.15,1,0,0,0,-1},{7.02,1.1,4.2,.95,.6,.7,0,0,0,-1},{7.24,1.0,3.1,.68,.85,.3,-.2,-.1,0,-1},{8.4,1.0,3.1,.68,.85,.3,-.2,-.1,0,-1}}} e11.l={} for i,q in e11.g do e11.l[i]={q[1]+((q[1]>6.1 and q[1]<7.1) and .06 or 0),0,q[2],q[3],-q[4],q[5],q[6],-q[7],q[8],q[9],-q[10]} end
back[11]=function(T) T+=2 local GO,STOP=3.9,5.02 local lie=C(V(X11-.12,.22,Z11+1.85)*S)*A(-pi/2,0,.15) if T<GO then pal2.CFrame=O*lie return end
 local V_=12.6 local dx,dz=.384,.923 local function run_(t) local w=(STOP-t) gait(N,X11+.03-dx*V_*w,Z11-.3-dz*V_*w,pi+.394,"run15",(t-GO)*1.0) end
 if T<STOP then run_(T) else fighter(N,-1,T,e11,nil) if T<STOP+.2 then local a=pose15(N) run_(STOP) between(N,pose15(N),a,smooth((T-STOP)/.2)) end end
 local w=smooth((T-5.86)/.2) if w<=0 then pal2.CFrame=O*lie else local a,b=N.RightHand.Position,N.LeftHand.Position local up=k(T,{6.05,0,6.22,.55,6.9,.55,7.2,.1}) local hold=O:ToObjectSpace(C((a+b)/2)*O.Rotation*A(0,pi+.12+k(T,{7.0,0,7.4,.1}),0)*C(V(0,up,0)*S)*A(k(T,{6.0,.2,6.3,0}),0,k(T,{6.2,0,6.45,.12,6.75,-.12,7.0,0,7.4,.08}))) pal2.CFrame=O*lie:Lerp(hold,w) end end
 fightReset=function(sc,T) for _,p in shard do p.CFrame=away end for _,n_ in {"IceBreaker","IceSword","Ice"} do set[n_].CFrame=away end if sc~=4 and sc~=5 and sc~=12 then for _,M_ in {N,R_} do for _,n_ in PARTS do M_[n_].CFrame=away end end end for _,n_ in PARTS do N[n_].Transparency=0 end set.IceSword.Transparency=0 hitp.CFrame=away ice.Transparency=.4 puff.Enabled=false COLD[R_].Enabled=false COLD[N].Enabled=false if T<.02 then burst_=nil lastspark=nil end end
 fightClear=function() for _,e in {puff,sparkles,spark,COLD[N],COLD[R_]} do e:Clear() end end
end
local function backstage(sc,T) fightReset(sc,T) if sc~=12 then pal2.CFrame=away end off_(noob) off_(rival) if back[sc] then back[sc](T) end end
-- snow: soft flakes that fall slowly, the same ones for the same second
local flakes={} for i=1,170 do local p=Instance.new("Part") p.Shape=Enum.PartType.Ball p.Anchored=true p.CanCollide=false p.CastShadow=false local s=rnd:NextNumber(.05,.12)*S p.Size=V(s,s,s) p.Color=Color3.new(1,1,1) p.Material=Enum.Material.Neon p.Parent=workspace
 flakes[i]={p=p,x=rnd:NextNumber(-11,11),z=rnd:NextNumber(-26,-1.6),y=rnd:NextNumber(0,20),v=rnd:NextNumber(1.1,1.9),a=rnd:NextNumber(0,6),w=rnd:NextNumber(.1,.35)} end
local function snow(sc,T) local inside=WHERE[sc]=="desk" for _,q in flakes do q.p.CFrame=inside and away or O*C(V(q.x+q.w*math.sin(T*.9+q.a),(q.y-q.v*T)%20,q.z)*S) end end

local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,9 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[9].BackgroundColor3=Color3.new(1,0,0)
local function hairs(M_,h) h.CFrame=M_.Head.CFrame*M_.Head.HairAttachment.CFrame*h.HairAttachment.CFrame:Inverse() end
local gf=girl.Head:FindFirstChild("FaceControls") if gf then for _,s in {"Left","Right"} do gf[s.."LipCornerPuller"]=.7 gf[s.."OuterBrowRaiser"]=.3 end end
local n,last=0,nil
Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local sc=RS:GetAttribute("scene") or 1 local still=RS:GetAttribute("still") local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/(RS:GetAttribute("K") or K)),(VOZ and VOZ[sc].n or math.floor(LEN[sc]*FPS+.5))) n+=1 elseif not still then n=0 end
 if last~=sc then if not (last==4 and sc==5) then fightClear() end last=sc for _,q in many do q.p.CFrame=away end gone(girl) pal2.CFrame=away for _,e in mint do e:Clear() e.ZOffset=-7 end
  local warm=WHERE[sc]=="desk" L.Ambient=warm and Color3.fromRGB(240,222,198) or Color3.fromRGB(176,174,172) L.OutdoorAmbient=warm and L.Ambient or Color3.fromRGB(190,190,194) end
 look(PLACE[WHERE[sc]],WHERE[sc]=="desk") for b=0,8 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 local t=i/FPS if VOZ then t=warp(sc,i) end O=PLACE[WHERE[sc]] SC,TT,LIFE=sc,t,i/FPS+(sc==5 and (VOZ and VOZ[4].n+1 or 118)/30 or 0)
 for _,h in old do h.CFrame=away end for _,h in new do h.CFrame=away end pal.CFrame=away tag.CFrame=away box:PivotTo(away) gift:PivotTo(away) step:PivotTo(away)
 for _,e in mint do e.Acceleration=(sc==9 or sc==10) and D(14,3,0) or V(0,0,0) e.Enabled=(sc==6 or sc==7 or sc==8 or sc==9 or sc==10) and e:IsDescendantOf(pal) end
 far=0 local ahead={} clearFace() scene[sc](t+.09) for _,n_ in {"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do ahead[n_]=face[n_] end -- the eyes arrive before the head
 for _,h in new do h.CFrame=away end pal.CFrame=away clearFace() scene[sc](t) for n_,v in ahead do face[n_]=v end backstage(sc,t) paper.CFrame=tag.CFrame*C(V(0,.343,.176)*S) if WHERE[sc]=="desk" then local z=O:PointToObjectSpace(pal:GetPivot().Position).Z for _,e in mint do e.ZOffset=-(z+.4*S) end end snow(sc,LIFE) heap(sc==6 and t or (sc==7 or sc==8) and 99 or nil) if VOZ and ON>0 then local more=face.JawDrop-M face.JawDrop=M+.2*math.max(0,more) face.Funneler=math.max(face.Funneler,O_*.8) face.Pucker=math.max(face.Pucker,O_*.35) end setFace()
 local nr=RS:GetAttribute("near") if nr then if typeof(nr)=="Vector3" then shot(nr+V(0,2,16),nr,8) else shot(V(1,5.5,-9),V(1,3.3,-26),11) end end m.Head.Transparency=0 hairs(m,hair) if sc==12 then hairs(girl,ghair) end
 RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)

-- rain: once, before filming. film({1,2}): films these scenes one after the other.
function _G.film(list) local out={} RS:SetAttribute("still",nil) for _,s in list do RS:SetAttribute("go",false) RS:SetAttribute("scene",s) task.wait(.25) RS:SetAttribute("go",true) local N=VOZ and VOZ[s].n or math.floor(LEN[s]*FPS+.5) local t0=os.clock() repeat task.wait() until (RS:GetAttribute("at") or 0)>=N or os.clock()-t0>60 table.insert(out,s..":"..RS:GetAttribute("at")) end RS:SetAttribute("go",false) return table.concat(out," ") end
-- check({1,2}): goes through every frame and tells when a hand, a forearm or an elbow is inside the body, a wrist breaks, a hand does not reach or something jumps
function _G.check(list) local out={} RS:SetAttribute("go",false) for _,s in list do RS:SetAttribute("scene",s) local hit,last,vel={}, {}, {} local function note(w,i) hit[w]=hit[w] or {} table.insert(hit[w],i) end
  local function inside(x,part) local l=part.CFrame:PointToObjectSpace(x) local z=part.Size*.5*.86 return math.abs(l.X)<z.X and math.abs(l.Y)<z.Y and math.abs(l.Z)<z.Z end
  for i=0,math.floor(LEN[s]*FPS+.5) do far=0 RS:SetAttribute("still",i) repeat Run.RenderStepped:Wait() until RS:GetAttribute("at")==i if far>1.03 then note(string.format("short of reach"),i) hit.max=math.max(hit.max or 0,far) end
   for _,M in {m,s==12 and girl or nil} do local w=M==girl and "girl " or "" for _,p in {"Left","Right"} do local h,l=M[p.."Hand"],M[p.."LowerArm"] for n_,x in {hand=h.Position,fingers=h.CFrame*V(0,-h.Size.Y*.4,0),forearm=l.Position,elbow=l[p.."ElbowRigAttachment"].WorldPosition} do for _,B in {m,s==12 and girl or nil} do for _,b in {"UpperTorso","LowerTorso","Head","LeftUpperLeg","RightUpperLeg"} do if inside(x,B[b]) then note(w..p.." "..n_.." in "..(B==girl and "girl " or "")..b,i) end end end end
    for _,o_ in {"LeftHand","RightHand"} do local q=(M==girl and m or M)[o_] if q~=h and inside(h.Position,q) then note(w..p.." hand in "..o_,i) end end
    local e=(l[p.."WristRigAttachment"].WorldPosition-l[p.."ElbowRigAttachment"].WorldPosition).Unit if e:Dot(-h.CFrame.UpVector)<.35 then note(w..p.." wrist",i) end end end
   for _,n in {"LeftHand","RightHand","Head","LeftFoot","RightFoot"} do local x=O:PointToObjectSpace(m[n].Position)/S if last[n] then local v=x-last[n] if vel[n] and (v-vel[n]).Magnitude>.2 then note("jump "..n,i) end vel[n]=v end last[n]=x end end
  for w,q in hit do if type(q)=="number" then table.insert(out,s..string.format(" farthest %.2f",q)) continue end local r_,a_,b_={},q[1],q[1] for j=2,#q+1 do if q[j]==b_+1 or q[j]==b_ then b_=q[j] else table.insert(r_,a_==b_ and tostring(a_) or a_.."-"..b_) a_,b_=q[j],q[j] end end table.insert(out,s.." "..w..": "..table.concat(r_,",")) end end RS:SetAttribute("still",nil) table.sort(out) return table.concat(out,"\n") end
-- From outside: ReplicatedStorage.Do:Invoke("rain"), :Invoke("film",{1,2}), :Invoke("check",{1,2})
local do_=Instance.new("BindableFunction") do_.Name="Do" do_.OnInvoke=function(what,list) return _G[what](list) end do_.Parent=RS
