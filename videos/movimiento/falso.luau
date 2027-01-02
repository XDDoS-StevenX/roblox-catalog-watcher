-- Just enough of Roblox's Vector3, CFrame and R15 bodies to run motion.luau and the acting outside Studio (ensayo.mjs)
local VM={} VM.__index=function(v,k) if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) elseif k=="Unit" then local m=v.Magnitude return v/m end return VM[k] end
local function V3(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},VM) end
VM.__add=function(a,b) return V3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end VM.__sub=function(a,b) return V3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end VM.__unm=function(a) return V3(-a.X,-a.Y,-a.Z) end
VM.__mul=function(a,b) if type(a)=="number" then a,b=b,a end if type(b)=="number" then return V3(a.X*b,a.Y*b,a.Z*b) end return V3(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end VM.__div=function(a,b) return V3(a.X/b,a.Y/b,a.Z/b) end
function VM:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end function VM:Cross(b) return V3(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end function VM:Lerp(b,u) return self+(b-self)*u end
local Vector3={new=V3,zero=V3(),xAxis=V3(1,0,0),yAxis=V3(0,1,0),zAxis=V3(0,0,1)}
local CM={} local function mk(x,y,z,r) return setmetatable({p=V3(x,y,z),r=r},CM) end
CM.__index=function(c,k) if k=="Position" then return rawget(c,"p") elseif k=="Rotation" then return mk(0,0,0,c.r) elseif k=="LookVector" then local r=c.r return V3(-r[3],-r[6],-r[9]) elseif k=="RightVector" then local r=c.r return V3(r[1],r[4],r[7]) elseif k=="UpVector" then local r=c.r return V3(r[2],r[5],r[8]) elseif k=="X" or k=="Y" or k=="Z" then return rawget(c,"p")[k] end return CM[k] end
local function rot(r,v) return V3(r[1]*v.X+r[2]*v.Y+r[3]*v.Z,r[4]*v.X+r[5]*v.Y+r[6]*v.Z,r[7]*v.X+r[8]*v.Y+r[9]*v.Z) end
local function mm(a,b) local o={} for i=0,2 do for j=1,3 do o[i*3+j]=a[i*3+1]*b[j]+a[i*3+2]*b[3+j]+a[i*3+3]*b[6+j] end end return o end
local function isC(x) return getmetatable(x)==CM end
CM.__mul=function(a,b) if isC(b) then local p=rot(a.r,b.p)+a.p return mk(p.X,p.Y,p.Z,mm(a.r,b.r)) end return rot(a.r,b)+a.p end
CM.__add=function(a,v) return mk(a.p.X+v.X,a.p.Y+v.Y,a.p.Z+v.Z,a.r) end CM.__sub=function(a,v) return a+(-v) end
function CM:Inverse() local r=self.r local t={r[1],r[4],r[7],r[2],r[5],r[8],r[3],r[6],r[9]} local p=-rot(t,self.p) return mk(p.X,p.Y,p.Z,t) end
function CM:ToObjectSpace(b) return self:Inverse()*b end function CM:VectorToWorldSpace(v) return rot(self.r,v) end function CM:VectorToObjectSpace(v) return rot(self:Inverse().r,v) end function CM:PointToObjectSpace(v) return self:Inverse()*v end
function CM:ToAxisAngle() local r=self.r local c=math.clamp((r[1]+r[5]+r[9]-1)/2,-1,1) local a=math.acos(c) if a<1e-6 then return V3(1,0,0),0 end local v=V3(r[8]-r[6],r[3]-r[7],r[4]-r[2]) if v.Magnitude<1e-5 then v=V3(math.sqrt(math.max(0,(r[1]+1)/2)),math.sqrt(math.max(0,(r[5]+1)/2)),math.sqrt(math.max(0,(r[9]+1)/2))) end return v.Unit,a end
function CM:GetComponents() return self.p.X,self.p.Y,self.p.Z,table.unpack(self.r) end
local CFrame={} function CFrame.new(x,y,z,...) if type(x)=="table" then return mk(x.X,x.Y,x.Z,{1,0,0,0,1,0,0,0,1}) end local r={...} if #r==9 then return mk(x,y,z,r) end return mk(x or 0,y or 0,z or 0,{1,0,0,0,1,0,0,0,1}) end
function CFrame.fromAxisAngle(a,g) a=a.Unit local c,s=math.cos(g),math.sin(g) local t=1-c local x,y,z=a.X,a.Y,a.Z return mk(0,0,0,{t*x*x+c,t*x*y-s*z,t*x*z+s*y,t*x*y+s*z,t*y*y+c,t*y*z-s*x,t*x*z-s*y,t*y*z+s*x,t*z*z+c}) end
function CFrame.Angles(x,y,z) return CFrame.fromAxisAngle(V3(1,0,0),x)*CFrame.fromAxisAngle(V3(0,1,0),y)*CFrame.fromAxisAngle(V3(0,0,1),z) end
function CFrame.fromMatrix(p,x,y,z) z=z or x:Cross(y).Unit return mk(p.X,p.Y,p.Z,{x.X,y.X,z.X,x.Y,y.Y,z.Y,x.Z,y.Z,z.Z}) end
function CM:Lerp(b,u) local d=self.Rotation:Inverse()*b.Rotation local a,g=d:ToAxisAngle() local r=g<1e-6 and self.Rotation or self.Rotation*CFrame.fromAxisAngle(a,g*u) return r+self.p:Lerp(b.p,u) end
local typeof=function(x) local m=getmetatable(x) return m==CM and "CFrame" or m==VM and "Vector3" or type(x) end
-- a body: the joints of the bacon's R15 (personajes.mjs)
local J={LowerTorso={"HumanoidRootPart","Root",{0,-1,0},{0,-.3282,-.02013}},UpperTorso={"LowerTorso","Waist",{0,.07182,-.02013},{0,-.6504,.01925}},Head={"UpperTorso","Neck",{0,.9496,.01925},{0,-.5,0}}}
for s,p in {[1]="Right",[-1]="Left"} do J[p.."UpperArm"]={"UpperTorso",p.."Shoulder",{.916*s,.6032,.01925},{-.2318*s,.3387,-.07464}} J[p.."LowerArm"]={p.."UpperArm",p.."Elbow",{.1062*s,-.2393,-.07464},{-.1397*s,.2952,.0009}} J[p.."Hand"]={p.."LowerArm",p.."Wrist",{.0683*s,-.4508,-.2041},{-.04431*s,.2333,.1241}}
 J[p.."UpperLeg"]={"LowerTorso",p.."Hip",{.5*s,-.3282,-.02015},{.1096*s,.4356,-.01027}} J[p.."LowerLeg"]={p.."UpperLeg",p.."Knee",{.1096*s,-.5227,-.01027},{.07993*s,.2835,-.01023}} J[p.."Foot"]={p.."LowerLeg",p.."Ankle",{.07993*s,-.2849,-.01022},{.07993*s,.06118,.1845}} end
-- BLOCK: the joints and sizes of Roblox's block body as it is in the filming place (Leo), in units
local BJ={LowerTorso={"HumanoidRootPart","Root",{0,-1,0},{0,-.2,0}},UpperTorso={"LowerTorso","Waist",{0,.2,0},{0,-.849,0}},Head={"UpperTorso","Neck",{0,.849,0},{0,-.576,0}}} local BZ={Head={1.16,1.18,1.16},UpperTorso={1.94,1.7,1},LowerTorso={1.99,.4,1}}
for s,p in {[1]="Right",[-1]="Left"} do BJ[p.."UpperArm"]={"UpperTorso",p.."Shoulder",{.972*s,.598,0},{-.501*s,.419,0}} BJ[p.."LowerArm"]={p.."UpperArm",p.."Elbow",{0,-.355,0},{0,.275,0}} BJ[p.."Hand"]={p.."LowerArm",p.."Wrist",{0,-.532,0},{0,.132,0}}
 BJ[p.."UpperLeg"]={"LowerTorso",p.."Hip",{.498*s,-.2,0},{0,.471,0}} BJ[p.."LowerLeg"]={p.."UpperLeg",p.."Knee",{0,-.449,0},{0,.413,0}} BJ[p.."Foot"]={p.."LowerLeg",p.."Ankle",{0,-.596,0},{0,.106,0}}
 BZ[p.."UpperArm"]={1,1.24,1} BZ[p.."LowerArm"]={.99,1.12,.99} BZ[p.."Hand"]={.98,.32,1.03} BZ[p.."UpperLeg"]={.99,1.36,.97} BZ[p.."LowerLeg"]={.98,1.3,.96} BZ[p.."Foot"]={1,.31,1} end
local function Body(k) local J=k and BJ or J local M={} local function part(n) if not M[n] then M[n]={CFrame=CFrame.new(),name=n} setmetatable(M[n],{__index=function(t,k) if k=="Position" then return rawget(t,"CFrame").Position end end}) end return M[n] end
 local function att(p,n,q) local c=CFrame.new(q[1]*(k or 1),q[2]*(k or 1),q[3]*(k or 1)) p[n.."RigAttachment"]=setmetatable({CFrame=c,Position=c.Position},{__index=function(_,k) if k=="WorldPosition" then return rawget(p,"CFrame")*c.Position elseif k=="WorldCFrame" then return rawget(p,"CFrame")*c end end}) end
 for n,j in J do att(part(j[1]),j[2],j[3]) att(part(n),j[2],j[4]) end if k then for n,z in BZ do rawset(M[n],"Size",V3(z[1]*k,z[2]*k,z[3]*k)) end end return M end
local function CLIPS(t) for _,c in t do for _,l in c.tr do for i,k in l do l[i]={k[1],CFrame.new(k[2],k[3],k[4],k[5],k[6],k[7],k[8],k[9],k[10],k[11],k[12],k[13])} end end end return t end
