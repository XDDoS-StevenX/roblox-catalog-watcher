g=open('/home/user/roblox-catalog-watcher/videos/gingerbread/actor.luau').read().split('\n')
def find(s,a=0): 
    for i in range(a,len(g)):
        if g[i].startswith(s): return i
    raise SystemExit(s)
def rng(a,b): i=find(a); return '\n'.join(g[i:find(b,i)])+'\n'
def must(s,a,b):
    assert a in s,a; return s.replace(a,b)
def NOSC(x): return must(x,'s*9+SC','s*9')
head=r'''-- "The price you see may be a lie": the bacon at a market stall in Crossroads, acted frame by frame, 30 per second. LocalScript for Play in a
-- place with workspace.Take and Cross (set.luau), everything x3. Attributes of ReplicatedStorage: scene (1-10), still (a frame, to look at it)
-- or go = true (films from frame 0). Each frame of video lasts K frames of screen; the squares on the side write its number. The camera lies
-- on its side. The helpers of the body are the ones of videos/gingerbread/actor.luau.
local set=workspace:WaitForChild("Take") local m,seller,buyer,guard,pizza,jumper=set:WaitForChild("B"),set:WaitForChild("Seller"),set:WaitForChild("Buyer"),set:WaitForChild("Guard"),set:WaitForChild("Pizza"),set:WaitForChild("Jumper")
local CAST={m,seller,buyer,guard,pizza,jumper} local LEAD={[m]=true,[seller]=true,[buyer]=true} local ID={[m]=0,[seller]=50,[buyer]=90,[guard]=130,[pizza]=170,[jumper]=210}
local HT={[m]=3.183,[seller]=3.165,[buyer]=3.165,[guard]=3.165,[pizza]=3.192,[jumper]=3.192}
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S,K,FPS=3,5,30 local pi=math.pi
local BASE=C(44*S,-8.8*S,79*S)*A(0,-.67,0) -- the grey platform, in front of the little castle
local O=BASE
local LEN={3.3,4.3,3.8,4.3,3.5,4.9,4.7,3.7,4.3,6.4}
'''
EY='''local PASS,AHEAD=2,{} do local set_=setFace setFace=function(M_) if not M_ then for _,n_ in {"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"} do if PASS==1 then AHEAD[n_]=face[n_] else face[n_]=AHEAD[n_] or face[n_] end end end set_(M_) end end -- the eyes of the host arrive before his head
'''
AN=rng('local ANIM={}','local function person')+rng('local RIG=','do local five')
s=head+rng('local function P(x,y,z)','for _,M in {m,girl}')
s+='for _,M in CAST do for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso","LeftLowerArm","RightLowerArm"} do M[n].Size*=V(.982,1,.982) end end -- no two surfaces in the same place: they would flicker\n'
s+=must(must(rng('-- the old look','local STEP='),'far=math.max(far','if M==m then far=math.max(far').replace('(r+q))\nend','(r+q)) end\nend'),'L.ClockTime=n==3 and 8.6 or 10','L.ClockTime=RS:GetAttribute("clock") or 14.2')
s+=open('/tmp/d/steps.luau').read()
b=rng('local SC,TT,LIFE','-- a hand: {position')
b=must(b,'local g=M==m and STEP[SC] or M==girl and HERS if not g then return C(V(q.x or 0,3.183,q.z or 0)*S)','local g=STEP[M.Name] and STEP[M.Name][SC] if not g then return C(V(q.x or 0,HT[M],q.z or 0)*S)')
b=must(b,'if q.feet then local F=q.feet[s] return C(V(F.x,3.183+F.y','if q.feet then local F=q.feet[s] return C(V(F.x,HT[M]+F.y')
b=must(b,'C(V(x,3.183+.24*up,z)*S)','C(V(x,HT[M]+.24*up,z)*S)')
b=must(b,'local id=M==m and 0 or M==girl and 50 or 90','local id=ID[M]')
b=must(b,'(SC==5 and 4 or SC)*3.7','0')
b=must(b,'.018*n(1,.8)','(M==m and .018 or .045)*n(1,.8)');b=must(b,'.02*n(2,.6)','(M==m and .02 or .07)*n(2,.6)');b=must(b,'.035*n(4,1)','(M==m and .035 or .1)*n(4,1)');b=must(b,'.05*n(5,.8)','(M==m and .05 or .2)*n(5,.9)')
b=must(b,'V(q.x or 0,3.183+((M==m or M==girl)','V(q.x or 0,HT[M]+(LEAD[M]')
b=must(b,'local hopy=(M==m or M==girl) and','local hopy=LEAD[M] and')
b=must(b,'if M==m or M==girl then local _,a','if LEAD[M] then local _,a')
s+=b+NOSC(rng('-- a hand: {position','local function tray'))
s+=rng('local pairsOf','local hair,ghair').replace('local function setFace() for n,v in face do','local function setFace(M_) local f=M_ and M_.Head:FindFirstChildOfClass("FaceControls") or f if not f then return end for n,v in face do')
s+=EY
s+='local VOZ=RS:FindFirstChild("Voz") and require(RS.Voz) local M,O_,ON=0,0,0\n'+rng('local function talk','-- the pal: H is').replace('\n\n','\n')
s+=AN
s+=open('/tmp/d/scenes.luau').read()
open('/home/user/roblox-catalog-watcher/videos/precio/actor.luau','w').write(s)
