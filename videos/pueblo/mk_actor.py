"""Joins the shared helpers of precio/actor.luau with scenes.luau of this story -> actor.luau"""
import os
D=os.path.dirname(os.path.abspath(__file__))
g=open(D+'/../precio/actor.luau').read().split('\n')
def find(s,a=0):
    for i in range(a,len(g)):
        if g[i].startswith(s): return i
    raise SystemExit('missing '+s)
def rng(a,b): i=find(a); return '\n'.join(g[i:find(b,i+1)])+'\n'
def must(s,a,b):
    assert a in s,a; return s.replace(a,b)
s=open(D+'/head.luau').read()
s+=rng('local function P(x,y,z)','-- feet stay where')
s=must(s,'O_*V(0,12*S,0)' if 'O_*V(0,12*S,0)' in s else 'O_*V(0,12,0)','O_*V(0,4*S,0)')
s=must(s,'L.ClockTime=RS:GetAttribute("clock") or 14.2','L.ClockTime=RS:GetAttribute("clock") or 14.6')
s+='local STEP={} local SC,TT,LIFE=1,0,0 local REST={}\n'
b=rng('local function planted','-- a hand: {position')
b=must(b,'(LEAD[M] and math.min(0,q.y or 0) or q.y or 0)','(q.y or 0)')
b=must(b,'local hopy=LEAD[M] and 0 or math.max(0,q.y or 0)*S','local hopy=(q.hop or 0)*S')
b=must(b,'(q.feet) then' if '(q.feet) then' in b else 'if q.feet then','if q.feet then')
b=must(b,'*A(0,F.yaw,0) end local g=','*A(0,F.yaw,0),0 end local g=')
h_=rng('-- a hand: {position','local VOZ=')
h_=must(h_,'local c=M.UpperTorso.CFrame return {c*V(s*x*S,y*S,-z*S)','local c=M.UpperTorso.CFrame local S=S*(SCL[M] or 1) return {c*V(s*x*S,y*S,-z*S)') # a small body has short arms
s+=b+h_
s+=rng('local VOZ=','-- PROPS')
s+=rng('local function chin(','scene=' if False else 'local scene={}').replace('\n\n','\n')
s=must(s,'O*C(V(x,3.183,z)*S)*A(0,yaw,0) for _,q in RIG do local v=moved(name,q[2],t,true) or C() joint(M_,q[1],q[2],q[3],v.Rotation+v.Position*S)','O*C(V(x,3.183*(SCL[M_] or 1),z)*S)*A(0,yaw,0) for _,q in RIG do local v=moved(name,q[2],t,true) or C() joint(M_,q[1],q[2],q[3],v.Rotation+v.Position*S*(SCL[M_] or 1))') # a small body walks on the ground, not above it
s+=open(D+'/scenes.luau').read()+open(D+'/prueba.luau').read()+open(D+'/arreglo.luau').read()+must(open(D+'/helado.luau').read(),'\nend)() end','\n'+open(D+'/hueco.luau').read().rstrip()[:-len('end)() end')]+open(D+'/pintor.luau').read().rstrip()+'\nend)() end'+'\nend)() end')
t=rng('local gui=Instance.new("ScreenGui")','zzz') if False else '\n'.join(g[find('local gui=Instance.new("ScreenGui")'):])
a=t.index('for _,q in CAST.B'); e=t.index('local worn'); t=t[:a]+'for _,M_ in CAST do for _,q in M_:GetChildren() do if q:IsA("MeshPart") and (q.Name:find("Leg") or q.Name=="LowerTorso") then q.Material=Enum.Material.Fabric end end end -- plastic trousers shine in patches\n'+t[e:]
t=must(t,'local t=h:FindFirstChild("HatAttachment") or h:FindFirstChild("HairAttachment") table.insert(worn,{h=h,M=M_,o=M_.Head:WaitForChild(t.Name).CFrame*t.CFrame:Inverse()})','local t for _,z in h:GetChildren() do if z:IsA("Attachment") and M_.Head:FindFirstChild(z.Name) then t=z end end table.insert(worn,{h=h,M=M_,o=M_.Head[t.Name].CFrame*t.CFrame:Inverse()})')
t=must(t,'for i=1,9 do SINCE','for i=1,#LEN-1 do SINCE')
a=t.index(' if last~=sc then'); e=t.index(' for b=0,8 do bits'); t=t[:a]+' if last~=sc then last=sc L.Ambient=Color3.fromRGB(176,174,172) L.OutdoorAmbient=Color3.fromRGB(190,190,194) end\n'+t[e:]
a=t.index(' far=0 PASS=1'); e=t.index(' local nr=RS'); t=t[:a]+''' local key=sc*1000+i if key==DONE and not RS:GetAttribute("near") then return end DONE=key -- nothing new to draw: spare the computer
 far=0 PASS=1 clearFace() OUT() scene[sc](t+.09) -- the eyes arrive before the head
 PASS=2 clearFace() OUT() scene[sc](t) O=BASE dust(DUSTY) look(C(FOC*S),false) if MOOD then mood(MOOD) end
'''+t[e:]
t=must(t,'math.floor(n/(RS:GetAttribute("K") or K))','math.floor(n/(RS:GetAttribute("K") or K))*(RS:GetAttribute("step") or 1)') # step: a quick draft, one frame of every few
t=must(t,'Run:BindToRenderStep("take"','local DONE Run:BindToRenderStep("take"')
t=must(t,'task.wait(.4) RS:SetAttribute("go",true)','task.wait(1.6) RS:SetAttribute("go",true)') # the air of Roblox takes a moment to change colour
s+=t
# Studio takes scripts of up to 200,000 letters: the acting of the stories already filmed stays out. STORY=old keeps it
if os.environ.get('STORY') != 'old':
    import re
    o=[]; skip=False
    for l in s.split('\n'):
        if re.match(r'scene\[\d+\]=function',l): skip=True; continue
        if skip and (l.startswith(' ') or l==''): continue
        if skip and l.rstrip()=='end': skip=False; continue
        skip=False
        if not l.startswith('-- '): o.append(l)
    s='\n'.join(o)
open(D+'/actor.luau','w').write(s)
