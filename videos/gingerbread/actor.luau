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
local LEN={3.4,5.6,2.6,3.9,2.4,4.6,4.4,2.3,5.2,3.4,8.4,2.9} -- 12 is the second half of line 5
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
-- feet stay where they are: STEP[scene] = {second, x, yaw}..., one foot after the other goes to the next mark. The hips follow the weight
local STEP={[2]={{0,-.1,.1},{2.75,-.1,-.32}},[3]={{0,0,0}},[4]={{0,-1.45,.55},{.2,-1.3,.6},{.95,-1.12,.66},{2.24,-1.42,.4},{2.75,-1.4,.2}},[5]={{0,-1.4,.22},{.5,-1.4,.42}},[7]={{0,-.1,.1}},[8]={{0,-.25,-.3}},[11]={{0,0,0},{2.5,0,-.28}},[12]={{0,-1.5,.68},{1.72,-1.5,.42}}}
local SC,TT,LIFE=1,0,0 local REST={}
local function planted(M,s,q) local g=M==m and STEP[SC] if not g then return C(V(q.x or 0,3.183,q.z or 0)*S)*A(0,q.yaw or pi,0) end
 local x,w,up=g[1][2],g[1][3],0 for i=2,#g do local t0=g[i][1]+((g[i][2]-g[i-1][2])*s>.02 and .17 or (g[i][2]-g[i-1][2])*s<-.02 and 0 or s==1 and 0 or .17) local u=math.clamp((TT-t0)/.27,0,1) local e=u*u*(3-2*u) x+=(g[i][2]-x)*e w+=(g[i][3]-w)*e if u>0 and u<1 then up=.2*math.sin(u*pi) end end
 return C(V(x,3.183+up,q.z or 0)*S)*A(0,pi+w,0) end
-- body(M, {x,y,z,yaw, lean,twist,roll, pitch,turn,tilt}) ; hands are set after it
local function body(M,q)
 local id=M==m and 0 or 50 local function n(o,f) return math.noise(LIFE*f,id+o+SC*3.7,.5) end -- nobody is ever completely still
 local lean,twist,roll,pitch,turn,tilt=(q.lean or 0)+.018*n(1,.8),(q.twist or 0)+.02*n(2,.6),(q.roll or 0)+.016*n(3,.7),(q.pitch or 0)+.035*n(4,1),(q.turn or 0)+.05*n(5,.8),(q.tilt or 0)+.035*n(6,.7)
 local root=O*C(V(q.x or 0,3.183+(q.y or 0),q.z or 0)*S)*A(0,q.yaw or pi,0) local drop=0
 if not REST[M] then REST[M]={} M.HumanoidRootPart.CFrame=C() joint(M,"HumanoidRootPart","LowerTorso","Root",C()) for _,p in {"Left","Right"} do joint(M,"LowerTorso",p.."UpperLeg",p.."Hip",C()) joint(M,p.."UpperLeg",p.."LowerLeg",p.."Knee",C()) joint(M,p.."LowerLeg",p.."Foot",p.."Ankle",C())
   local u,l,f_=M[p.."UpperLeg"],M[p.."LowerLeg"],M[p.."Foot"] REST[M][p]={foot=f_.CFrame,hip=u[p.."HipRigAttachment"].WorldPosition,ank=l[p.."AnkleRigAttachment"].WorldPosition,a=(u[p.."KneeRigAttachment"].WorldPosition-u[p.."HipRigAttachment"].WorldPosition).Magnitude,b=(l[p.."AnkleRigAttachment"].WorldPosition-l[p.."KneeRigAttachment"].WorldPosition).Magnitude} end end
 local hopy=math.max(0,q.y or 0)*S local feet={} for s,p in {[1]="Right",[-1]="Left"} do local pl=O*planted(M,s,q)+V(0,hopy,0) local R=REST[M][p] feet[p]=pl local ank,hip=pl*R.ank,root*R.hip local h=V(ank.X-hip.X,0,ank.Z-hip.Z).Magnitude drop=math.max(drop,(hip.Y-ank.Y)-math.sqrt(math.max(1,((R.a+R.b)*.998)^2-h*h))) end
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
 local c=M.UpperTorso.CFrame local d=c:VectorToWorldSpace(V(s*.2,-1,-.13).Unit) return {c*M.UpperTorso[p.."ShoulderRigAttachment"].Position+d*(len*.965+g[p.."WristRigAttachment"].Position.Magnitude),(d+c.LookVector*.12).Unit,c:VectorToWorldSpace(V(-s,0,-.15).Unit),.5} end
local function open(M,s) return at(M,s,1.12,-.05,.85,.6,.2,.6,0,1,-.2) end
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
local box,gift,step,tag=set:WaitForChild("Open"),set:WaitForChild("Gift"),set:WaitForChild("Gift2"),set:WaitForChild("Tag") for i,q in {gift,step} do q:ScaleTo((i==1 and .36 or .6)*S) q.PrimaryPart=nil q:PivotTo(C()) local b,s=q:GetBoundingBox() q.WorldPivot=C(b.Position-V(0,s.Y/2,0)) end
local old,new={},{} for i=1,4 do old[i]=set:WaitForChild("Old"..i) end for i=1,2 do new[i]=set:WaitForChild("New"..i) for _,e in new[i]:GetDescendants() do if e:IsA("ParticleEmitter") then e.TimeScale=ts end end end
local paper=set:WaitForChild("Paper") local clip=set:WaitForChild("Clip") local function sign(txt) local l=paper.SurfaceGui.T l.Text=txt l.TextColor3=Color3.fromHex(txt=="LIMITED" and "0c8a3e" or "2b2118") end
-- nine million of them: a courtyard full
local rnd=Random.new(7) local many={} do local F=Instance.new("Folder",workspace) F.Name="Many"
 for r=-3,17 do for c=-8,8 do local x,z=c*1.78+(r%2)*.89+rnd:NextNumber(-.42,.42),4.2-r*1.5+rnd:NextNumber(-.5,.5)
  if x*x+z*z>3.4 then local q=pal:Clone() for _,d in q:GetChildren() do d:Destroy() end q.CFrame=away q.Parent=F table.insert(many,{p=q,x=x,z=z,yaw=pi+rnd:NextNumber(-.5,.5),t=(math.abs(x)<2 and z>0) and .2+rnd:NextNumber(0,.5) or .25+rnd:NextNumber(0,2.9),spin=rnd:NextNumber(-3,3)}) end end end end
local function crowd(T) for _,q in many do if T~=99 and (q.z>1 or q.x*q.x+q.z*q.z<34) then q.p.CFrame=away continue end local u=T-q.t local y=u<0 and 20+(-u)*20 or 0 local lean=0 if u<0 then y=-u*26 lean=q.spin*math.min(1,-u) else y=.28*math.abs(math.sin(math.min(u/.3,1)*pi))*(u<.3 and 1 or 0) end
 q.p.CFrame=(y>40 or T==99 and q.z>4.6) and away or O*C(V(q.x,y+H,q.z)*S)*A(0,q.yaw,0)*A(0,0,lean) end end

local page=Instance.new("Part") page.Anchored=true page.CanCollide=false page.CastShadow=false page.Transparency=1 page.Size=V(2.44,.01,3.8)*S page.CFrame=PLACE.desk*C(V(.39,3.322,3.35)*S)*A(0,-pi/2,0) clip:PivotTo(PLACE.desk*C(V(.5,3.2,3.35)*S)) page.Parent=workspace
do local u=Instance.new("SurfaceGui",page) u.Face=Enum.NormalId.Top u.CanvasSize=Vector2.new(840,540) u.LightInfluence=1 for i,id in {48474313,1029025,1073690,63690008,607702162,11459567378,1082932,1235488,1028606,376548738,42211573,62720797} do
 local c,r=(i-1)%4,(i-1)//4 local b=Instance.new("ImageLabel",u) b.Size=UDim2.fromOffset(166,162) b.Position=UDim2.fromOffset(24+c*206,14+r*176) b.BackgroundColor3=Color3.fromHex("dcdde0") b.BorderSizePixel=0 b.Image=`rbxthumb://type=Asset&id={id}&w=150&h=150` if id==11459567378 then local k_=Instance.new("UIStroke",b) k_.Color=Color3.fromHex("e0201c") k_.Thickness=9 end end end

local scene={}
-- 1. "Quizas tienes un limited... y no lo sabes." He digs in his box, old hats fly out, and he finds a pal he had forgotten.
local fly={{.28,.7,3.2,-3.5},{.8,-.7,-3.4,-4.5},{1.22,.7,4.2,-6},{1.6,-.7,-2.2,-7}} -- second, x, speed to the side, speed to the back
scene[1]=function(t)
 body(m,{z=-.5,y=k(t,{0,-.1,.3,.0,.5,-.16,.82,.0,1.0,-.16,1.24,0,1.4,-.12,1.62,0,2.6,0}),lean=k(t,{0,.72,.28,.5,.5,.76,.8,.52,1.02,.76,1.22,.55,1.42,.72,1.62,.5,1.85,.42,2.3,.34,2.75,.2}),
  twist=k(t,{0,-.2,.28,.25,.5,.15,.8,-.28,1.02,-.1,1.22,.25,1.42,.1,1.62,-.25,1.85,0}),pitch=k(t,{0,-.25,1.62,-.2,1.8,-.25,2.0,.42,2.3,.36,2.8,.02}),turn=k(t,{0,.15,.5,-.12,1.0,.15,1.6,0,2.4,0,2.8,.3,3.1,.28,3.35,.02}),tilt=k(t,{1.8,0,2.8,.07})})
 local function dig(s,list) local w=0 local q=on(-s*.55,1.75,1.15,0,-1,.25,s,0,0,.9) for _,a in list do w=math.max(w,k(t,{a-.2,0,a,1,a+.12,1,a+.32,0})) end return mix(q,on(-s*1.15,4.7,.7,-s*.3,1,-.1,0,.2,1,.9),w) end
 local r,l=dig(1,{.8,1.6}),dig(-1,{.28,1.22}) local y=k(t,{0,-.5,2.0,-.5,2.8,3.2,3.0,3.08}) local X=k(t,{2.3,.5,2.8,.78})
 put(m,1,mix(r,on(-1.0,2.67,.82,.3,-.1,1,0,-1,0,1.2),k(t,{1.75,0,2.1,1})))
 put(m,-1,mix(l,tray(X,y-.32,k(t,{2.3,1.5,2.8,.9})),k(t,{1.7,0,2.1,1}))) stand(pal,X,y,k(t,{2.3,1.62,2.8,.98}),k(t,{2.2,.5,2.9,-.12}))
 for i,q in fly do local u=t-q[1] local h=old[i] local half=h.Size.Y/2/S if u<-.12 then h.CFrame=away else local a=math.max(0,u) local vy=11 local y0=4.6 local lnd=(vy+math.sqrt(vy*vy+4*13*(y0-half)))/26 a=math.min(a,lnd) h.CFrame=O*C(V(q[2]*1.6+q[3]*a,y0+vy*a-13*a*a,.8+q[4]*a)*S)*A(-a/lnd*2*pi,a*2+i,0) end end
 box:PivotTo(O*C(0,0,1.85*S))
 face.JawDrop=math.max(talk(t,.1,2.9),k(t,{1.8,0,2.0,.5,2.3,.1})) face.LipCornerPuller=k(t,{2.4,0,2.8,.7}) face.OuterBrowRaiser=k(t,{0,.1,1.75,.1,1.95,1,3.4,.6}) face.EyeUpperLidRaiser=k(t,{1.8,0,1.95,1,2.5,.2}) face.EyesLookLeft=k(t,{2.6,0,2.8,.4,3.1,.4,3.3,0}) blinks(t,{.55,2.45})
 local z=k(t,{0,0,1.8,.3,2.6,1}) shot(V(.2,5.6-.3*z,12),V(.1,4.35+.05*z,.3),6.7-1.7*z)
end
-- 2. "Es el Gingerbread Pal, una galleta que va en tu hombro y suelta caramelos."
scene[2]=function(t) -- he tosses it: it turns once in the air and lands on his shoulder
 body(m,{x=-.1,y=k(t,{1.5,0,1.72,-.13,1.9,.0,2.44,.0,2.53,-.1,2.8,0}),yaw=pi+k(t,{0,.2,1.7,.2,2.5,.02,3.2,-.25,5.6,-.38}),twist=k(t,{0,.12,1.7,.12,2.3,0}),lean=k(t,{0,.02,1.5,.0,1.72,.1,1.95,-.1,2.44,-.03,2.55,.05,2.9,.0,3.9,.02,4.4,.1,5.4,.04}),roll=k(t,{0,0,1.9,.0,2.42,-.02,2.54,.07,2.9,0}),
  pitch=k(t,{0,-.12,.7,-.12,1.0,.02,1.5,-.05,1.72,-.12,2.05,.3,2.3,.22,2.52,.0,3.8,0,4.3,-.3,5.0,-.22,5.4,.03}),turn=k(t,{0,-.25,1.5,-.2,2.0,.0,2.45,.45,3.0,.5,3.4,.28,3.8,.25,4.3,.0,5.0,.05,5.4,.32}),tilt=k(t,{0,.05,.9,-.06,1.5,.05,2.44,-.04,2.56,.1,3.4,-.08,5.4,.05})})
 local toss=k(t,{1.5,0,1.72,-.22,1.92,.3,2.1,.25}) local y=2.8+k(t,{0,-.4,.4,.06,.7,0}) local a=O*C(V(.42,y+toss+H,1.2)*S)*A(0,pi+k(t,{0,-.2,1.5,.15}),0) local b=shoulder(m)
 local u=math.clamp((t-1.92)/.53,0,1) local c=a:Lerp(b,u) pal.CFrame=C(c.Position+V(0,4*1.15*S*u*(1-u),0)+D(2.3*S*u*(1-u),0,1.6*S*u*(1-u)))*c.Rotation*A(0,0,2*pi*u)
 for _,e in {pal:FindFirstChildWhichIsA("ParticleEmitter",true)} do e.Enabled=true end
 local under=a*V(0,-(H+.08)*S,0) local function hold(dx) return {under+D(dx*S,-.24*S,-.06*S),D(-dx*.8,0,1),D(0,1,0),.9} end
 local catch=at(m,1,.72,.02,1.2,-.1,.1,1,0,1,-.1) put(m,-1,mix(hold(.3),lo(m,-1),k(t,{2.05,0,2.6,1}))) put(m,1,mix(mix(hold(-.3),lo(m,1),k(t,{2.12,0,2.75,1})),catch,k(t,{3.75,0,4.2,1})))
 face.JawDrop=math.max(talk(t,.1,1.5),k(t,{1.8,0,2.0,.5,2.4,.4,2.6,0}),talk(t,1.75,5.2)) face.LipCornerPuller=k(t,{0,.5,2.5,.4,2.8,.85,5.6,.8}) face.OuterBrowRaiser=k(t,{0,.5,1.2,.2,1.95,.9,2.45,.8,2.7,.4,3.4,.2,4.3,.8,5.2,.4}) face.EyesLookDown=k(t,{0,.4,.8,.3,1,0,1.55,.4,1.8,0,4.0,0,4.3,.5,5.1,.4,5.3,0}) face.EyesLookUp=k(t,{1.85,0,1.98,.8,2.25,.6,2.45,0}) face.EyesLookLeft=k(t,{0,.3,.9,0,2.0,0,2.3,.5,3.0,.6,3.3,0}) face.EyesLookRight=k(t,{4.0,0,4.3,.3,5.0,.3,5.2,0}) blinks(t,{.85,2.5,3.4,5.25})
 local z=k(t,{0,0,1.7,.1,2.9,1}) shot(V(-1.3+3.7*z,5.2,11.2),V(.1+.15*z,4.2+.65*z,.3),4.9-.35*z-.2*k(t,{3.6,0,5.6,1})+.5*k(t,{1.7,0,2.1,1,2.5,1,3.0,0}))
end
-- 3. "En 2022, Roblox lo regalaba." A present falls from the sky into his hands.
scene[3]=function(t)
 local y=t<.95 and 2.5+(1-(t/.95)^2)*8 or 2.5+k(t,{.95,0,1.08,-.35,1.35,.12,1.6,0}) local g=k(t,{.95,0,1.08,1,1.4,0})
 body(m,{y=-.18*g+k(t,{1.6,0,1.75,.22,1.92,0}),yaw=pi+k(t,{0,.1,1.2,0,2.6,-.08}),lean=k(t,{0,-.14,.9,-.06,1.08,.2,1.5,.02,2.6,.0}),pitch=k(t,{0,.55,.5,.5,.95,-.1,1.15,-.32,1.6,-.2,1.9,.05}),turn=k(t,{0,-.1,.8,0,1.9,.0,2.4,.12}),tilt=k(t,{0,.0,1.7,0,2.3,.1})})
 for _,s in {1,-1} do put(m,s,mix(at(m,s,.6,.35,1.1,0,.35,1,0,1,-.1),tray(-s*.46,y-.32,1.02),k(t,{.6,0,.95,1}))) end
 gift:PivotTo(O*C(V(0,y,1.32)*S)*A(0,k(t,{0,-1.2,.95,.25,2.6,.12}),0))
 face.JawDrop=math.max(talk(t,.1,2.3),k(t,{0,.3,.9,.6,1.3,0})) face.LipCornerPuller=k(t,{0,.4,1.1,.4,1.5,.95}) face.OuterBrowRaiser=k(t,{0,.9,1.0,.8,1.6,.4,2,.7}) face.EyesLookUp=k(t,{0,.5,.7,.4,.95,0}) face.EyesLookDown=k(t,{1.0,0,1.2,.5,1.6,.3,1.85,0}) blinks(t,{1.05,2.1})
 local z=k(t,{0,0,2.6,1}) shot(V(.1,5.0,12),V(0,4.75-.25*z,.3),6.2-1.0*z)
end
-- 4. "Y en esta Navidad volvio, pero por 200 Robux." / 5. "Dias despues, se volvio limited." The present is the pedestal and the sign its price.
local PX=1.05 local TOP_=select(2,step:GetBoundingBox()).Y/S
local function shop(t) step:PivotTo(O*C(V(PX,0,.5)*S)*A(0,-.12,0)) end
scene[4]=function(t) shop(t)
 local y=t<.35 and TOP_+(1-(t/.35)^2)*5 or TOP_+k(t,{.35,0,.47,.3,.6,0}) stand(pal,PX,y,.5,k(t,{0,2.5,.5,-.12}))
 local d=k(t,{2.0,6,2.2,0,2.28,.14,2.38,0}) tag.CFrame=t<2.0 and O*C(V(PX,-3,2.05)*S) or O*C(V(PX,1.03+d,2.05)*S)*A(-.08,-.1,k(t,{2.0,.2,2.2,-.06,2.4,.0})) sign("200 Robux")
 body(m,{x=k(t,{0,-1.45,.5,-1.3,1.3,-1.12,2.2,-1.12,2.4,-1.4}),yaw=pi+k(t,{0,.55,1.4,.7,2.2,.7,2.6,.35,3.2,.15}),lean=k(t,{0,-.05,.4,-.14,.9,.12,2.15,.2,2.32,-.2,2.7,-.02,3.1,.12,3.5,.0}),pitch=k(t,{0,.3,.5,-.05,2.1,-.1,2.3,.15,2.7,-.2,3.1,-.32,3.4,.04}),turn=k(t,{0,.1,2.3,.05,2.7,.28,3.1,.3,3.4,-.05}),tilt=k(t,{0,0,1.2,.06,2.4,0,3.5,-.12})})
 local reach=k(t,{.8,0,1.3,1,2.18,1,2.34,0}) local wow=k(t,{2.18,0,2.34,1,2.8,.9,3.2,0}) 
 for _,s in {1,-1} do put(m,s,mix(mix(lo(m,s),at(m,s,.62,.24,1.35,.0,.15,1,0,.9,-.3),reach),at(m,s,1.05,.35,.8,.1,1,.1,-.2,0,1),wow)) end
 face.JawDrop=math.max(talk(t,.1,3.5),k(t,{2.2,0,2.35,.6,2.8,.1})) face.LipCornerPuller=k(t,{0,.6,.6,.95,2.15,.9,2.3,0}) face.LipCornerDown=k(t,{2.4,0,2.8,.7}) face.OuterBrowRaiser=k(t,{0,.9,1.2,.5,2.2,.4,2.35,1,3.0,.2}) face.BrowLowerer=k(t,{3.0,0,3.4,.6}) face.EyeUpperLidRaiser=k(t,{.2,0,.4,.6,.9,0,2.2,0,2.32,.9,2.8,0}) blinks(t,{1.1,2.75,3.6})
 local z=k(t,{0,0,1.9,1}) shot(V(.1,4.9,12),V(.12,3.75,.3),6.5-.2*z-.2*k(t,{2.2,0,3.9,1}))
end
scene[5]=function(t) shop(t) stand(pal,PX,TOP_,.5,-.12)
 local a=k(t,{.95,0,1.55,4*pi}) sign(a<pi and "200 Robux" or "LIMITED") tag.CFrame=O*C(V(PX,1.03+.5*math.sin(math.clamp((t-.95)/.6,0,1)*pi),2.15)*S)*A(-.08,-.1+a,0)
 body(m,{x=-1.4,y=k(t,{1.45,0,1.55,.12,1.7,0}),yaw=pi+k(t,{0,.2,.8,.45,2.4,.4}),lean=k(t,{0,.0,.9,.16,1.45,.2,1.62,-.14,2.4,-.04}),pitch=k(t,{0,.0,.7,-.22,1.45,-.26,1.65,-.06,2.4,-.1}),turn=k(t,{0,-.1,.6,.3,2.4,.24}),tilt=k(t,{0,-.08,.8,.05,1.6,0,2.4,.1})})
 local chin=k(t,{.1,0,.5,1,1.42,1,1.6,0}) local up=k(t,{1.42,0,1.6,1}) for _,s in {1,-1} do put(m,s,mix(mix(lo(m,s),s==1 and at(m,1,.2,.66,.8,-.3,1,.1,-.1,.2,-1) or at(m,-1,.05,-.35,.98,-1,.1,.1,0,0,-1),chin),at(m,s,1.05,.35,.8,.1,1,.1,-.2,0,1),up)) end
 face.JawDrop=math.max(talk(t,.1,2.2),k(t,{1.5,0,1.65,.45,2.4,.3})) face.BrowLowerer=k(t,{0,.4,1.4,.5,1.55,0}) face.OuterBrowRaiser=k(t,{1.45,0,1.6,1}) face.EyeUpperLidRaiser=k(t,{1.45,0,1.6,.9}) face.EyesLookDown=k(t,{.4,0,.7,.3,2.4,.3}) blinks(t,{.4,1.5})
 local z=k(t,{.7,0,1.6,1}) shot(V(.1,4.9,12),V(.12,3.75-.1*z,.3),6.1-.35*z)
end
-- 12 (second half of line 5). "Ya solo lo venden otros jugadores." Another player has it and holds out her hand.
scene[12]=function(t)
 body(m,{x=-1.5,yaw=pi+k(t,{0,.75,1.6,.7,2.2,.35}),lean=k(t,{0,.06,.9,.02,1.5,.12,2.1,-.02}),pitch=k(t,{0,.0,1.0,-.05,1.4,-.35,1.9,-.3,2.3,.03}),turn=k(t,{0,.1,1.3,.1,1.6,-.1,2.0,-.1,2.4,-.15}),tilt=k(t,{1.9,0,2.4,.14})})
 put(m,1,mix(lo(m,1),at(m,1,.7,-.12,1.0,.25,.1,1,0,1,-.1),k(t,{1.12,0,1.5,1}))) put(m,-1,lo(m,-1))
 body(girl,{x=1.5,yaw=pi-k(t,{0,.35,2.9,.45}),lean=k(t,{0,0,.6,.06,2.9,.04}),pitch=k(t,{0,.0,.7,.05,1.2,-.05,1.4,.04,2.9,.0}),turn=k(t,{0,.0,.3,-.25,2.0,-.25,2.4,.0}),tilt=k(t,{0,-.05,1.5,.05,2.9,-.05})})
 put(girl,1,mix(lo(girl,1),at(girl,1,.45,.2,1.2,-.05,.1,1,0,1,-.1),k(t,{.2,0,.65,1}))) put(girl,-1,lo(girl,-1)) pal2.CFrame=shoulder(girl) pal2:FindFirstChildWhichIsA("ParticleEmitter",true).Enabled=true
 face.JawDrop=talk(t,.1,2.5) face.LipCornerPuller=k(t,{0,.3,1.4,.1}) face.LipCornerDown=k(t,{1.4,0,1.8,.7}) face.InnerBrowRaiser=k(t,{1.4,0,1.8,.9}) face.EyesLookDown=k(t,{1.2,0,1.5,.6,1.9,.5,2.2,0}) blinks(t,{.7,2.15})
 local z=k(t,{0,0,2.9,1}) shot(V(.1,5.0,13),V(.05,4.3,.2),7.0-.35*z)
end
-- 6. "Hay nueve millones. Es el limited con mas copias de Roblox." It rains pals until only his head is out. The rain is Roblox's own physics, recorded once before filming.
local HEAP={n=560,T=4.7} do local rng=Random.new(11) HEAP.p={} for i=1,HEAP.n do local x,z repeat x,z=rng:NextNumber(-1,1),rng:NextNumber(-1,1) until x*x+z*z<1 local w=1 if i>3 then local q=math.sqrt(x*x+z*z) if i%2==0 then w=1.75 else w=(2.1+1.0*q)/math.max(q,.05) end end
  HEAP.p[i]={t=i==1 and .12 or i==2 and .55 or i==3 and .8 or 1.0+2.0*((i-3)/(HEAP.n-3))^.85,x=i==1 and 1.5 or i==2 and -1.6 or x*w*1.5,z=i==1 and 1.2 or i==2 and .9 or z*w*1.4+.7,r=A(rng:NextNumber(-.6,.6),rng:NextNumber(-pi,pi),rng:NextNumber(-.6,.6)),v=V(rng:NextNumber(-3,3),0,rng:NextNumber(-3,3))} end end
function _G.rain() local o=PLACE.tree local F=Instance.new("Folder",workspace) F.Name="Heap" local src=set:WaitForChild("PalFis") local solid={}
 local function wall(x,y,z,w,h,d,ball) local p=Instance.new("Part") p.Anchored=true p.Transparency=1 p.Size=V(w,h,d)*S if ball then p.Shape=Enum.PartType.Ball end p.CFrame=o*C(V(x,y,z)*S) p.CustomPhysicalProperties=PhysicalProperties.new(1,.6,0) p.Parent=workspace table.insert(solid,p) end
 wall(0,-1,0,60,2,60) wall(0,2.25,0,2.75,4.5,1.5) wall(0,5,0,1.5,1.5,1.5,true) for i=0,7 do local w_=pi/4*i wall(math.sin(w_)*3,1.4,math.cos(w_)*3,2.6,2.8,.3) solid[#solid].CFrame=o*A(0,w_,0)*C(V(0,1.4,3)*S)*A(.2,0,0) end
 for i,q in HEAP.p do local c=src:Clone() c.Anchored=true c.CanCollide=true c.CFrame=away c.CustomPhysicalProperties=PhysicalProperties.new(1.5,.75,.05) c.Parent=F q.p=c q.f={} end
 local t,f_=0,0 while f_<=HEAP.T*FPS do for _,q in HEAP.p do if not q.on and t>=q.t then q.on=true q.p.CFrame=o*C(V(q.x,13,q.z)*S)*q.r q.p.Anchored=false q.p.AssemblyLinearVelocity=V(q.v.X,-55,q.v.Z) end end
  while f_<=t*FPS do f_+=1 for _,q in HEAP.p do q.f[f_]=q.on and q.p.CFrame or away end end t+=Run.PostSimulation:Wait() end
 local top=0 for _,q in HEAP.p do q.p.Anchored=true local l=o:PointToObjectSpace(q.p.Position)/S if math.abs(l.X)<1.6 and l.Z>.5 and l.Z<2 then top=math.max(top,l.Y) end if math.abs(l.X)<1 and l.Z>.2 and l.Y>4.15 then q.f={} end q.p.CFrame=away end for _,p in solid do p:Destroy() end HEAP.ok=true return top end
local function heap(T) if not HEAP.ok then return end local i=T and math.clamp(math.floor(T*FPS+1.5),1,math.floor(HEAP.T*FPS)) for _,q in HEAP.p do q.p.CFrame=T and q.f[i] or away end end
scene[6]=function(t) crowd(t)
 body(m,{y=k(t,{0,0,1.0,0,1.25,-.1,3.0,-.12,3.5,0}),yaw=pi+k(t,{0,-.1,.4,-.12,1.2,.0,4.6,.0}),lean=k(t,{0,.0,.35,.06,.8,.02,1.1,-.05,1.4,.06,3.0,.05,3.5,.0}),
  pitch=k(t,{0,.05,.25,.28,.42,-.12,.68,-.15,.95,.42,1.15,.45,1.35,-.25,2.9,-.22,3.25,.04,4.0,.02,4.16,-.12,4.32,.12,4.6,.1}),turn=k(t,{0,-.1,.15,-.1,.42,.42,.6,.42,.78,-.36,.9,-.3,1.05,.0,3.05,.0,3.4,.5,3.6,.48,3.95,-.42,4.05,-.38,4.2,.0}),tilt=k(t,{1.2,0,1.5,.08,2.2,-.06,3.0,.02,3.4,0,4.16,.06,4.5,-.05})})
 for _,s in {1,-1} do put(m,s,lo(m,s)) end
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
 local y,z_=2.85+.2*b,1.35-.12*b stand(pal,.5*1,y+(3.05-y)*h,z_+(1.02-z_)*h,k(t,{0,.0,2.5,.1,3,0})) pal.CFrame*=A(.36*b*(1-h),0,0)
 local under=pal.CFrame*V(0,-(H+.08)*S,0) local X,Y=.5,3.05
 for _,s in {1,-1} do local hold={under+D(-s*.3*S,-.24*S,-.08*S),D(s*.8,0,1),D(0,1,0),.9} local g=on(X-s*.36,Y+(s==1 and .45 or .95),1.44,s,.05,.1,0,0,-1,1.2) put(m,s,mix(hold,g,h)) end
 face.JawDrop=math.max(talk(t,.1,1.35)*(1-b*.4),k(t,{1.2,0,1.75,.95,2.0,1,2.2,.75,2.6,.3,3.2,0}),talk(t,2.7,4.0)*.8) face.EyesLookDown=k(t,{0,.3,1.9,.5,2.08,0}) face.EyesLookRight=k(t,{2.0,0,2.12,.4,2.9,.3,3.1,0}) face.LipCornerPuller=k(t,{0,.5,1.4,.6,2.0,0,3.2,0,3.7,.7}) face.OuterBrowRaiser=k(t,{0,.3,1.5,.4,2.0,.4,2.14,1,3.4,.5}) face.EyeUpperLidRaiser=k(t,{2.0,0,2.12,1,3.0,.2}) face.EyeClosed=k(t,{3.5,0,3.65,1,4.0,1,4.15,0}) blinks(t,{.6,2.75})
 local z=k(t,{0,0,1.9,.7,4.4,1}) shot(V(-1.5,5.3,12),V(.12,4.3,.4),5.4-.45*z)
end
-- 8. "Por algo que fue gratis." He and the pal look at each other.
scene[8]=function(t) crowd(99) pal.CFrame=shoulder(m)
 body(m,{x=-.25,yaw=pi-.3,lean=k(t,{0,0,1,.03,2.3,.0}),pitch=k(t,{0,-.02,.7,.06,1.4,.04,1.8,.0}),turn=k(t,{0,.25,.25,.25,.75,.85,1.45,.82,1.85,.3}),tilt=k(t,{.2,0,.8,-.08,1.5,-.06,2.0,.09})}) for _,s in {1,-1} do put(m,s,lo(m,s)) end
 face.JawDrop=talk(t,.1,1.9) face.EyesLookLeft=k(t,{.1,0,.4,.8,1.4,.6,1.6,0}) face.OuterBrowRaiser=k(t,{0,.1,1.7,.1,2.0,.9}) face.LipCornerDown=k(t,{0,.4,1.4,.3,1.8,0}) face.LipCornerPuller=k(t,{1.8,0,2.1,.35}) blinks(t,{.35,1.6})
 local z=k(t,{0,0,2.3,1}) shot(V(2.4,5.3,11),V(.2,5.0,.2),4.1-.25*z)
end
-- 9. "Busca en tu inventario. Para venderlo necesitas Plus o Premium." At Santa's desk, with his list.
scene[9]=function(t) stand(pal,1.42,3.335,2.5,-.15)
 body(m,{z=.0,yaw=pi+k(t,{0,-.05,1.2,.0,5.2,.03}),lean=k(t,{0,.5,.9,.52,1.35,.1,2.0,.1,2.5,.12,5.2,.03}),twist=k(t,{0,.05,1.3,0,2.4,.12,3.0,0}),pitch=k(t,{0,-.42,.85,-.4,1.2,.02,2.3,.0,2.6,-.1,3.1,.02,5.2,.02}),turn=k(t,{0,.06,.5,-.12,.85,.06,1.2,0,2.3,.0,2.6,.35,3.0,.05,3.7,-.12,4.3,.16,4.8,0}),tilt=k(t,{0,0,1.3,.08,2.4,0,3.7,-.05,4.8,.08})})
 local yo=k(t,{1.05,0,1.35,1,2.1,1,2.45,0}) local fx=k(t,{0,-.9,.45,-.3,.55,-.8,1.0,-.35}) local fz=k(t,{0,2.15,.45,2.15,.6,2.25,1.0,2.25})
 local q=on(fx,3.49,fz,0,-.12,1,0,-1,0,1.2) q=mix(q,at(m,1,.55,.3,1.3,-.05,.12,1,-.5,.6,0),yo) q=mix(q,on(-.75,3.49,2.1,.1,-.1,1,0,-1,0,1.2),k(t,{2.1,0,2.45,1})) q=mix(q,at(m,1,1.05,.4,.95,.3,.4,.8,0,1,-.2),k(t,{3.2,0,3.55,1,4.9,1,5.2,.7})) put(m,1,q)
 local p=on(.75,3.49,2.1,-.1,-.1,1,0,-1,0,1.2) p=mix(p,on(.68,4.2,2.3,.6,.2,.4,.9,0,.2,1),k(t,{2.25,0,2.6,1,2.95,1,3.25,0})) p=mix(p,at(m,-1,1.05,.4,.95,.3,.4,.8,0,1,-.2),k(t,{3.9,0,4.25,1,4.9,1,5.2,.7})) put(m,-1,p)
 face.JawDrop=talk(t,.1,4.8) face.EyesLookDown=k(t,{0,.6,.9,.5,1.1,0}) face.BrowLowerer=k(t,{0,.35,1.0,.3,1.2,0}) face.OuterBrowRaiser=k(t,{1.1,0,1.4,.9,2.2,.3,3.49,.7,4.8,.3}) face.LipCornerPuller=k(t,{1.1,0,1.5,.5,5.2,.4}) blinks(t,{.95,2.3,3.1,4.6})
 local z=k(t,{0,0,1.3,1}) shot(V(.1,7.4-1.2*z,11),V(.12,4.1+.4*z,.6),5.6-.2*z-.2*k(t,{2.2,0,5.2,1}))
end
-- 10. "Si lo tienes, lo vendes o te lo quedas?" He pushes it away and cannot let it go.
scene[10]=function(t)
 local z=k(t,{0,1.35,.35,1.35,1.15,2.2,1.95,2.2,2.3,1.02}) local y=3.22+k(t,{1.95,0,2.15,.25,2.4,-.12}) local X=k(t,{0,.75,1.95,.75,2.4,.62}) stand(pal,X,y,z,k(t,{0,.05,1.2,-.1,2.3,.0}),k(t,{2.3,0,2.8,.07}))
 local hug=k(t,{1.95,0,2.4,1})
 body(m,{z=.0,yaw=pi,lean=k(t,{0,.08,.4,.1,1.15,.42,1.6,.36,1.95,.42,2.35,-.04,3.4,.0}),roll=k(t,{2.3,0,2.7,.05,3.1,-.04,3.4,0}),pitch=k(t,{0,.0,1.1,-.1,1.6,.1,2.0,-.1,2.4,-.12,3.4,-.05}),turn=k(t,{0,-.08,.8,.05,1.3,.25,1.7,-.2,2.0,0}),tilt=k(t,{0,.0,1.5,.1,2.0,0,2.7,-.22,3.4,-.18})})
 for _,s in {1,-1} do local side=on(X-s*.82,y+.42,z-.1,s*.15,.1,1,s,0,0,1) local h=on(X-s*.36,y+(s==1 and .45 or .95),z+.42,s*1,.05,.1,0,0,-1,1.2) put(m,s,mix(mix(side,at(m,s,1.0,.2,1.0,.4,.6,.7,0,.6,.8),k(t,{1.2,0,1.5,1,1.72,1,1.95,0})),h,hug)) end
 face.JawDrop=talk(t,.1,2.9) face.OuterBrowRaiser=k(t,{0,.5,1.2,.2,1.6,.9,2.2,.6,3.4,.3}) face.InnerBrowRaiser=k(t,{1.0,0,1.4,.9,2.2,0}) face.LipCornerDown=k(t,{1.0,0,1.4,.5,2.0,0}) face.LipCornerPuller=k(t,{2.1,0,2.5,.95}) face.EyesLookDown=k(t,{.2,0,.6,.4,1.2,.3,1.5,0}) face.EyeClosed=k(t,{2.55,0,2.7,1,3.4,1}) blinks(t,{.3,1.55})
 shot(V(.1,6.2,11),V(.15,4.5,.8),5.4-.6*k(t,{1.95,0,3.4,1}))
end
-- 11. "No lo tienes? En Sale Place te lo pruebas gratis. Y ves los sombreros nuevos cuando salen. Buscalo en Roblox."
scene[11]=function(t)
 local hop=0 for _,a in {2.6,4.75,5.55} do local u=t-a if u>=0 and u<.3 then hop=math.sin(u/.3*pi) end end
 body(m,{y=.06*hop,yaw=pi+k(t,{0,-.1,1.4,.0,2.4,-.15,3.2,-.35,4.2,-.3,4.9,-.4,5.6,-.1,6.4,-.3,8.4,-.28}),lean=k(t,{0,.08,.6,.0,1.4,.04,1.75,-.06,2.6,.0,7.0,.0,7.4,.07,8.4,.03}),roll=k(t,{0,.03,1,-.03,2.4,0}),
  pitch=k(t,{0,-.05,.5,.0,1.4,-.05,1.7,.2,2.3,.12,2.6,.0,6.9,.03,7.2,.13,7.8,.0}),turn=k(t,{0,0,.35,.2,.7,-.2,1.05,.0,2.5,.1,2.85,.6,3.6,.55,4.0,.25,4.8,.3,5.6,.05,6.3,.25}),tilt=k(t,{0,.1,1,-.08,2.6,.0,3.8,.07,4.9,.05,5.7,-.06,6.9,.03,8.4,0})})
 local no=k(t,{0,.6,.3,1,1.15,1,1.5,0}) local ad=k(t,{4.5,0,4.75,1,6.2,1,6.6,0}) local pt=k(t,{6.8,0,7.15,1})
 for _,s in {1,-1} do local q=mix(lo(m,s),open(m,s),no) if s==1 then q=mix(q,at(m,1,1.42,.72-.06*hop,.6,.15,1,.15,-.5,0,1),ad) q=mix(q,at(m,1,1.2,1.0+k(t,{7.3,0,7.42,.09,7.57,0,7.69,.07,7.85,0}),.85,-.1,1,.1,-.3,0,1),pt) else q=mix(q,open(m,s),math.max(k(t,{3.0,0,3.4,.8,4.2,.8,4.6,0}),ad*.8)) end put(m,s,q) end
 if t>=2.6 then pal.CFrame=shoulder(m) pal:FindFirstChildWhichIsA("ParticleEmitter",true).Enabled=true end if t>=4.75 and t<5.55 then wear(new[1]) elseif t>=5.55 then wear(new[2]) end
 face.JawDrop=talk(t,.05,8.0) face.LipCornerDown=k(t,{0,.5,1.1,.5,1.4,0}) face.LipCornerPuller=k(t,{1.4,0,1.7,.7,8.4,.75}) face.OuterBrowRaiser=math.max(k(t,{0,.6,1.2,.4,1.6,.8,2.2,.3}),.9*hop) face.EyeUpperLidRaiser=.8*hop face.EyesLookUp=k(t,{1.5,0,1.65,.5,2.3,.4,2.5,0}) face.EyesLookLeft=k(t,{2.6,0,2.8,.4,3.6,.3,3.9,0}) blinks(t,{1.42,3.85,5.1,6.7,7.9})
 local z=k(t,{0,0,2.2,1}) shot(V(.1+1.8*z,5.2,11),V(.15,4.75,.3),5.6-.3*z)
end

-- BACKSTAGE: small and far away, in real seconds (T). An old R6 noob moves with Roblox's own R6 animations: he throws his pal away while it
-- is free (3), at the gate two players fight with Roblox's ice gears: the noob is frozen (4), the ice
-- bursts (5), he respawns with his force field and does the same to the rival (12), he climbs the tower's ladder (7) and at the end comes back running for his pal (11). All of it uses what the map has.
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
local back={}
local function lying(x,z) pal2.CFrame=O*C(V(x,.25,z)*S)*A(-pi/2,0,.5) end
back[3]=function(T) -- the noob throws his pal away and leaves
 local Z=-26.5 if T<1.15 then pose(noob,4.2,Z,-pi/2,{{"idle",T,1,true},{"toolnone",0,1,false,ARM},{"slash",T-.45,(T>.45 and T<.85) and 1 or 0,false,ARM}}) else pose(noob,4.2-8*(T-1.15),Z,pi/2,{{"run",T*1.2,1,true}}) end
 local u=math.clamp((T-.62)/.5,0,1) local hand=noob.M["Right Arm"].CFrame*V(0,-S,0) if u==0 then pal2.CFrame=C(hand)*O.Rotation*A(0,pi,0)*C(0,H*S*.6,0) else local a,b=P(5.2,3.2,Z),P(5.4,.25,Z+1) pal2.CFrame=C(a:Lerp(b,u)+V(0,2*S*u*(1-u),0))*O.Rotation*A(-pi/2*u-2*pi*u*(1-u),0,.5*u) end end
back[11]=function(T) -- he comes back running for it
 local Z,X=-26,1.1 local x=math.max(X+.8,16-8*(T-3.9)) local run=x>X+.8 local got=T>5.95
 local up=(T>6.3 and T<6.9) and (T-6.3)/.6 or nil pose(noob,T<3.9 and 60 or x,Z,pi/2+k(T,{5.95,0,6.2,pi/2}),run and {{"run",T*1.2,1,true}} or up and {{"jump",up*.3,1,false}} or {{"idle",T,1,true}},up and 6*up*(1-up) or 0)
 if got then pal2.CFrame=noob.M.Torso.CFrame*C(V(1.25,1+H,0)*S) else lying(X,Z+.6) end end
-- broken the old way: the six parts fly from the pose they had at the hit, bounce once and stay on the floor
local function broken(q,T,push) local rg=Random.new(5) local i=0 for _,n_ in {"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"} do i+=1 local p=q.M[n_] local o=O:ToObjectSpace(p.CFrame) local v=V(push*rg:NextNumber(.6,3)+(i%2==0 and -1 or 1)*rg:NextNumber(.4,1.6),({9,5,7,7,3,3})[i]*rg:NextNumber(.9,1.2),rg:NextNumber(-1.5,2))
  local g=40 local y0=o.Y/S-.5 local t1=(v.Y+math.sqrt(v.Y*v.Y+2*g*y0))/g local vb=(g*t1-v.Y)*.28 local t2=t1+2*vb/g local u=math.min(T,t2) local y=u<t1 and y0+v.Y*u-g*u*u/2 or vb*(u-t1)-g*(u-t1)^2/2
  local far_=T<t2 and u or t2+.12*(1-math.exp(-(T-t2)/.12)) local turn=o.Rotation*A(0,0,0) local flat=A(0,rg:NextNumber(-pi,pi),0)*A(pi/2,0,0) local w=math.min(1,T/t2) p.CFrame=O*C(V(o.X/S+v.X*far_,.5+math.max(0,y),o.Z/S+v.Z*far_)*S)*turn:Lerp(flat,w) end end
local field=Instance.new("ForceField")
local ice,puff,sparkles=set:WaitForChild("Ice"),set.Ice:WaitForChild("Puff"),set.Ice:WaitForChild("Sparkles") local shard={} for i=1,8 do shard[i]=set:WaitForChild("Shard"..i) end
local COLD={[noob]=noob.M["Left Arm"].Cold,[rival]=rival.M["Left Arm"].Cold} for _,e in {puff,sparkles,COLD[noob],COLD[rival]} do e.TimeScale=ts end
local function hold(q,tool) local h=set[tool] h.CFrame=q.M["Right Arm"].CFrame*C(0,-S,0)*A(-pi/2,0,0)*h:GetAttribute("Grip"):Inverse() end
-- frozen(q, u): the block of the gear's own script grows around him; u goes from 0 to 1
local iceMesh,iceSize=ice:WaitForChild("Mesh"),ice.Size local iceScale=iceMesh.Scale
local function frozen(q,u) if u<=0 then return end local w=.1+.9*math.min(1,u) ice.CFrame=q.M.Torso.CFrame*A(-pi/2,0,0) iceMesh.Scale=iceScale*w end
-- the ice bursts: pieces of glass and the gear's sparkles
local boom_=nil local function burst(q,T,x,z,push) broken(q,T,push) local rg=Random.new(9) for i,p in shard do local v=V(push*rg:NextNumber(-1,5),rg:NextNumber(7,14),rg:NextNumber(-3,3)) local y0=1+i%4 local g=40 local t1=(v.Y+math.sqrt(v.Y^2+2*g*(y0-.5)))/g local u=math.min(T,t1) local fade=math.clamp((T-1)/.6,0,1)
  p.CFrame=O*C(V(x+rg:NextNumber(-1,1)+v.X*u,y0+v.Y*u-g*u*u/2,z+v.Z*u)*S)*A(rg:NextNumber(-9,9)*u,rg:NextNumber(-9,9)*u,i) p.Transparency=.3+.7*fade end
 if T<.1 and not boom_ then boom_=true ice.CFrame=O*C(V(x,3,z)*S) sparkles:Emit(100) elseif T<.1 then ice.CFrame=O*C(V(x,3,z)*S) ice.Transparency=1 end end
local FX,FZ=-.5,-32 -- where the rival fights; the noob is 3.6 to his right
-- a swing of the gear at second a, w faster than the original
local function swing_(T,name,a,w) local u=(T-a)*(w or 1) return {name,math.clamp(u,0,1),(u>0 and u<1) and math.min(1,u/.12,(1-u)/.15) or 0,false} end
local HOLD={"toolnone",0,1,false,ARM}
back[4]=function(T) -- the noob attacks, the rival steps back, freezes him with the Ice Breaker and he stays inside the block
 local e=k(T,{1.25,0,1.4,1}) local rx=FX+k(T,{0,0,.35,0,.6,-1.1,1.1,-1.0,3.0,-1.0,3.5,0}) local nx=FX+3.6+k(T,{0,2.6,.45,-.1,1.0,-.35})
 pose(noob,nx,FZ,pi/2,T<.4 and {{"run",T*1.3,1,true},HOLD,swing_(T,"right",.2,1.6)} or {{"idle",math.min(T,1.5),1,true},HOLD,swing_(math.min(T,1.5),"right",.2,1.6)}) hold(noob,"IceSword")
 pose(rival,rx,FZ,-pi/2,{((T>.35 and T<.6) or (T>3 and T<3.5)) and {"run",T*1.1,1,true} or {"idle",T,1,true},HOLD,{"freeze",k(T,{1.0,.3,2.6,2.2}),k(T,{1.0,0,1.25,1,2.5,1,2.8,0}),false}}) hold(rival,"IceBreaker")
 COLD[rival].Enabled=T>1.2 and T<2.3 frozen(noob,k(T,{1.5,0,1.95,1})) puff.Enabled=T>1.6 and T<3 end
back[5]=function(T) -- the hammer comes down and the ice bursts with him inside
 local hit=.5 pose(noob,FX+3.25,FZ,pi/2,{{"idle",1.5,1,true},HOLD}) hold(noob,"IceSword") if T<hit then frozen(noob,1) else burst(noob,T-hit,FX+3.25,FZ,1) end
 local up=(T>1.35 and T<1.9) and (T-1.35)/.55 or nil pose(rival,FX,FZ,-pi/2-k(T,{1.05,0,1.3,pi/2}),{up and {"jump",up*.3,1,false} or {"idle",T,1,true},HOLD,swing_(T,"over",.02,1.15)},up and 5*up*(1-up) or 0) hold(rival,"IceBreaker") if T>=hit then set.IceSword.CFrame=O*C(V(FX+4.6,.25,FZ+1.6)*S)*A(0,.7,pi/2) end end
back[12]=function(T) -- the noob is back with the force field of the respawns and does the same to him
 local hit=1.75 local x=FX+3.5+k(T,{0,5.5,.65,0}) local up=(T>2.25 and T<2.8) and (T-2.25)/.55 or nil
 pose(noob,x,FZ,pi/2+k(T,{2.05,0,2.25,pi/2}),{T<.62 and {"run",T*1.3,1,true} or up and {"jump",up*.3,1,false} or {"idle",T,1,true},HOLD,swing_(T,"left",.5,1.7),swing_(T,"over",1.28,1.15)},up and 5*up*(1-up) or 0) hold(noob,"IceSword")
 local f_=.85 pose(rival,FX,FZ,-pi/2-k(math.min(T,f_),{.3,pi/2,.6,0}),{{"idle",math.min(T,f_),1,true},HOLD}) hold(rival,"IceBreaker") if T<hit then frozen(rival,k(T,{f_,0,1.2,1})) puff.Enabled=T>.9 else burst(rival,T-hit,FX,FZ,-1) set.IceBreaker.CFrame=O*C(V(FX-1.4,.2,FZ+1.8)*S)*A(0,-.5,0)*A(0,0,pi/2) end end
back[7]=function(T) pose(noob,33,-94.35,0,{{"climb",T*1.1,1,true}},11.3+2.1*T) end
local function backstage(sc,T) field.Parent=(sc==12 and T<1.6) and noob.M or nil for _,p in shard do p.CFrame=away end for _,n_ in {"IceBreaker","IceSword","Ice"} do set[n_].CFrame=away end ice.Transparency=.4 puff.Enabled=false COLD[rival].Enabled=false COLD[noob].Enabled=false if T<.02 then boom_=nil end if sc~=12 then pal2.CFrame=away end off_(noob) off_(rival) if back[sc] then back[sc](T) end end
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
 if last~=sc then last=sc for _,e in {puff,sparkles,COLD[noob],COLD[rival]} do e:Clear() end for _,q in many do q.p.CFrame=away end gone(girl) pal2.CFrame=away for _,e in mint do e:Clear() e.ZOffset=WHERE[sc]=="desk" and -1.5 or -7 end
  local warm=WHERE[sc]=="desk" L.Ambient=warm and Color3.fromRGB(240,222,198) or Color3.fromRGB(176,174,172) L.OutdoorAmbient=warm and L.Ambient or Color3.fromRGB(190,190,194) end
 look(PLACE[WHERE[sc]],WHERE[sc]=="desk") for b=0,8 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 local t=i/FPS if VOZ then t=warp(sc,i) end O=PLACE[WHERE[sc]] SC,TT,LIFE=sc,t,i/FPS
 for _,h in old do h.CFrame=away end for _,h in new do h.CFrame=away end pal.CFrame=away tag.CFrame=away box:PivotTo(away) gift:PivotTo(away) step:PivotTo(away)
 for _,e in mint do e.Enabled=(sc==6 or sc==7 or sc==8 or sc==9 or sc==10) and e:IsDescendantOf(pal) end
 local ahead={} clearFace() scene[sc](t+.09) for _,n_ in {"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do ahead[n_]=face[n_] end -- the eyes arrive before the head
 clearFace() scene[sc](t) for n_,v in ahead do face[n_]=v end backstage(sc,i/FPS) paper.CFrame=tag.CFrame*C(V(0,.343,.176)*S) snow(sc,i/FPS) heap(sc==6 and i/FPS or nil) if VOZ and ON>0 then local more=face.JawDrop-M face.JawDrop=M+.2*math.max(0,more) face.Funneler=math.max(face.Funneler,O_*.8) face.Pucker=math.max(face.Pucker,O_*.35) end setFace()
 m.Head.Transparency=0 hairs(m,hair) if sc==12 then hairs(girl,ghair) end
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
