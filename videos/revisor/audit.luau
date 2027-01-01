-- The automatic reviewer. It does not know the story: it measures every frame of every scene and says what looks wrong.
-- ReplicatedStorage.Audit; in Play, client: require(RS.Audit){order={1,2,...}, len={...}, host="B", people={"Girl","Noob15",...}, effects={[2]={"mint"}}, allow={...}}
-- The actor script must obey the attributes scene and still (frame) and answer with "at". Sizes in units of S studs.
local RS,Run=game:GetService("ReplicatedStorage"),game:GetService("RunService")
return function(o)
 local S,FPS=o.S or 3,o.FPS or 30 local set=workspace:WaitForChild("Take") local cam=workspace.CurrentCamera local out={} local V=Vector3.new
 local allow={} for _,a in o.allow or {} do allow[a]=true end
 local function say(sc,who,what,a,b,more) if allow[sc.." "..who.." "..what] then return end table.insert(out,string.format("scene %s | %s | %s | %.2f-%.2f s %s",sc,who,what,a/FPS,b/FPS,more or "")) end
 -- runs of frames where f is true, at least n long; small gaps are forgiven
 local function runs(list,f,n,fn) local s,e,gap for i=1,#list+1 do local ok=list[i] and f(list[i],i) if ok then s=s or i e=i gap=0 elseif s then gap=(gap or 0)+1 if gap>2 or not list[i] then if e-s+1>=n then fn(list[s],list[e],e-s+1) end s=nil end end end end
 local people={} for i,n in {o.host,table.unpack(o.people or {})} do local M=set:FindFirstChild(n) if M then local r15=M:FindFirstChild("UpperTorso")~=nil local parts={} for _,p in M:GetChildren() do if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then parts[p.Name]=p end end
  table.insert(people,{n=n,M=M,r15=r15,host=i==1,parts=parts,torso=parts.UpperTorso or parts.Torso,head=parts.Head,feet=r15 and {parts.RightFoot,parts.LeftFoot} or {parts["Right Leg"],parts["Left Leg"]},hands=r15 and {parts.RightHand,parts.LeftHand} or {parts["Right Arm"],parts["Left Arm"]}}) end end
 local probe=Instance.new("Part") probe.Anchored=true probe.CanCollide=false probe.Transparency=1 probe.Name="AuditProbe" probe.Parent=workspace
 local solid=OverlapParams.new() solid.FilterType=Enum.RaycastFilterType.Exclude local skip={probe} for _,q in people do table.insert(skip,q.M) end for _,n in {"Many","Heap"} do local f=workspace:FindFirstChild(n) if f then table.insert(skip,f) end end for _,n in o.ignore or {} do local f=set:FindFirstChild(n) if f then table.insert(skip,f) end end solid.FilterDescendantsInstances=skip
 local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude ray.FilterDescendantsInstances=skip
 local function real(p) return p.Transparency<.95 and not (p:IsA("Part") and p.Shape==Enum.PartType.Ball and p.Size.X<.5*S) end
 local function near(pos,r) for _,p in workspace:GetPartBoundsInRadius(pos,r,solid) do if real(p) then return true end end return false end
 local effects={} for _,e in workspace:GetDescendants() do if e:IsA("ParticleEmitter") or e:IsA("Trail") or e:IsA("Beam") or e:IsA("Fire") or e:IsA("Smoke") or e:IsA("Sparkles") then table.insert(effects,e) end end
 local function seen(pos) local p,on=cam:WorldToViewportPoint(pos) return on and p.Z<420 end
 local function put(i) RS:SetAttribute("still",i) local t0=os.clock() repeat Run.RenderStepped:Wait() until RS:GetAttribute("at")==i or os.clock()-t0>3 end
 -- precise stand-ins for things whose own collision is only a box: {Pal="PalFis"}
 local twin,blockers={}, {} for a,b in o.precise or {} do local A,B=set:FindFirstChild(a),set:FindFirstChild(b) if A and B then local c=B:Clone() c.Name=a c.Anchored=true c.CanQuery=true c.CanCollide=false c.Transparency=1 c.Parent=workspace twin[A]=c table.insert(blockers,c) end end
 for _,n in o.cover or {} do local f=set:FindFirstChild(n) if f and not twin[f] then table.insert(blockers,f) end end for _,q in people do for n,p in q.parts do if n:find("Hand") or n:find("LowerArm") or n:find("UpperArm") then table.insert(blockers,p) end end end
 local eye=RaycastParams.new() eye.FilterType=Enum.RaycastFilterType.Include eye.FilterDescendantsInstances=blockers
 local function inown(x,part) local l=part.CFrame:PointToObjectSpace(x) local z=part.Size*.5*.86 return math.abs(l.X)<z.X and math.abs(l.Y)<z.Y and math.abs(l.Z)<z.Z end
 local things,owner,all={}, {}, {} for _,n in o.things or {} do local f=set:FindFirstChild(n,true) if f then local parts={} for _,p in (f:IsA("BasePart") and {f,table.unpack(f:GetDescendants())} or f:GetDescendants()) do if p:IsA("BasePart") then table.insert(parts,p) owner[p]=n table.insert(all,p) end end table.insert(things,{n=n,parts=parts}) else say("-",n,"THING NOT FOUND",0,0) end end
 local thing=OverlapParams.new() thing.FilterType=Enum.RaycastFilterType.Include thing.FilterDescendantsInstances=all
 local last
 for _,sc in o.order do RS:SetAttribute("go",false) RS:SetAttribute("still",0) RS:SetAttribute("scene",sc) task.wait(.3)
  local F={} for _,q in people do F[q.n]={} end local fx={} local touch={} local first
  for i=0,math.floor(o.len[sc]*FPS+.5) do put(i)
   for _,q in people do local t=q.torso if t.Position.Y>-500*S and seen(t.Position) then local c=t.CFrame local r={i=i,c=c,y=t.Position.Y/S,hit={}}
     r.root=(q.parts.LowerTorso or t).Position/S r.hand={} r.hang={} r.foot={} r.hold={} local rel={}
     for s=1,2 do local h,f=q.hands[s],q.feet[s] local pr=s==1 and "Right" or "Left" r.hand[s]=c:PointToObjectSpace(h.Position)/S
      if q.r15 then local sh=q.parts[pr.."UpperArm"] local lo=q.parts[pr.."LowerArm"] r.hang[s]=(t.Position.Y-h.Position.Y)/S>.95 and sh.CFrame.UpVector:Dot(lo.CFrame.UpVector)>.93 end
      local hit=workspace:Raycast(f.Position,V(0,-8*S,0),ray) r.foot[s]={p=f.Position/S,yaw=math.atan2(f.CFrame.LookVector.X,f.CFrame.LookVector.Z),gap=hit and (hit.Distance-math.abs(f.Size.Y)/2)/S or 9,seen=seen(f.Position)} end
     if q.r15 and (q.host or q.n==o.partner) then for a,c_ in twin do c_.CFrame=a.CFrame end
      for _,pr in {"Right","Left"} do local l,h=q.parts[pr.."LowerArm"],q.parts[pr.."Hand"] local el,wr=l[pr.."ElbowRigAttachment"].WorldPosition,l[pr.."WristRigAttachment"].WorldPosition for nm,x in {elbow=el,forearm=el:Lerp(wr,.5),wrist=wr,hand=h.Position} do for _,b in {"UpperTorso","LowerTorso","Head"} do if inown(x,q.parts[b]) then r.own=(r.own or "")..pr.." "..nm.." in "..b..", " end end end end
      if q.host then r.far=RS:GetAttribute("far") or 0 end
      local hd=q.head local fz=-hd.Size.Z/2*1.02 for nm,x in {mouth=V(0,-.24*hd.Size.Y,fz),["right eye"]=V(.17*hd.Size.X,.08*hd.Size.Y,fz),["left eye"]=V(-.17*hd.Size.X,.08*hd.Size.Y,fz)} do local w=hd.CFrame*x local d=w-cam.CFrame.Position if d:Dot(hd.CFrame.LookVector)<0 and hd.CFrame.LookVector:Dot(d.Unit)<-.25 then local z=workspace:Raycast(cam.CFrame.Position,d*.995,eye) if z then r.cov=(r.cov or "")..nm.." behind "..z.Instance.Name..", " end end end end
     r.stand=near(q.feet[1].Position,(q.r15 and .75 or 1.15)*S) or near(q.feet[2].Position,(q.r15 and .75 or 1.15)*S)
     for n,p in q.parts do if p~=t then rel[n]=c:ToObjectSpace(p.CFrame) end end r.rel=rel
     if i%2==0 then for n,p in q.parts do probe.Size=p.Size*.45 probe.CFrame=p.CFrame for _,w in workspace:GetPartsInPart(probe,solid) do if real(w) then r.hit[n.." in "..w.Parent.Name.."."..w.Name]=true end end
       for _,z in people do if z~=q then for _,w in z.parts do if (w.Position-p.Position).Magnitude<2.5*S then local d=w.CFrame:PointToObjectSpace(p.Position) local h=w.Size/2 if math.abs(d.X)<h.X*.8 and math.abs(d.Y)<h.Y*.8 and math.abs(d.Z)<h.Z*.8 then r.hit[n.." in "..z.n] =true end end end end end end end
     table.insert(F[q.n],r) end end
   -- objects against objects, also while one of them moves: o.things={"Cone","Lid",...}; o.inside={["Cone in Glass"]=true} where touching is right
   for _,t in things do for _,p in t.parts do if p.Transparency<.95 and p.Position.Y>-500*S and seen(p.Position) then probe.Size=p.Size*.8 probe.CFrame=p.CFrame for _,w in workspace:GetPartsInPart(probe,thing) do local z=owner[w]
     if z and z~=t.n and w.Transparency<.95 and not (o.inside or {})[t.n.." in "..z] and not (o.inside or {})[z.." in "..t.n] then local k=t.n<z and t.n.." / "..z or z.." / "..t.n touch[k]=touch[k] or {i,i,0} if touch[k].last~=i then touch[k].last=i touch[k][2]=i touch[k][3]+=1 end end end end end end
   local now={} for _,e in effects do if e.Enabled and e.Parent and e:IsDescendantOf(workspace) then local a=e:FindFirstAncestorWhichIsA("BasePart") if a and a.Position.Y>-500*S and seen(a.Position) then now[a.Name.."/"..e.Name]=true end end end
   for _,q in people do local ff=q.M:FindFirstChildOfClass("ForceField") if ff then now[q.n.."/ForceField"]=true end end
   for n in now do fx[n]=fx[n] or {i,i} fx[n][2]=i end
   local H=people[1] local shot={cam=cam.CFrame,fov=cam.FieldOfView,pts={}} for n,p in H.parts do shot.pts[H.n.."."..n]=p.Position end for _,n in o.props or {} do local p=set:FindFirstChild(n) if p then shot.pts[n]=p:GetPivot().Position end end
   local scr={} for n,p in shot.pts do local w=cam:WorldToViewportPoint(p) if w.Z>0 and p.Y>-500*S then scr[n]=Vector2.new(w.X,w.Y)/cam.ViewportSize.Y end end shot.scr=scr
   if i==0 then first=shot if last then local ang=math.deg(math.acos(math.clamp(last.cam.LookVector:Dot(shot.cam.LookVector),-1,1))) local same=(last.cam.Position-shot.cam.Position).Magnitude<4.5*S and ang<14 and math.abs(last.fov/shot.fov-1)<.22
     if same then local w,wn=0,"" for n,a in last.scr do local b=scr[n] if b and (a-b).Magnitude>w then w=(a-b).Magnitude wn=n end end if w>.012 then say(last.sc..">"..sc,"cut","JUMP CUT: same framing, but the picture jumps",0,0,string.format("(%s moves %.0f%% of the picture)",wn,w*100)) end end end end
   last=shot last.sc=sc end
  for n,a in touch do if a[3]>=2 then say(sc,n,"OBJECT GOES THROUGH OBJECT",a[1],a[2],"("..a[3].." frames; a mesh counts as its collision box, look close up)") end end
  for n,a in fx do local ok=false for _,d in (o.effects or {})[sc] or {} do if n:find(d,1,true) then ok=true end end if not ok then say(sc,n,"EFFECT without a written reason",a[1],a[2]) end end
  for _,q in people do local L=F[q.n] if #L>6 then
    local function span(a,b,g) local lo,hi=g(L[a]),g(L[a]) for j=a,b do local p=g(L[j]) lo=lo:Min(p) hi=hi:Max(p) end return (hi-lo).Magnitude end
    runs(L,function(r) return r.own end,3,function(a,b) say(sc,q.n,"ARM INSIDE HIS OWN BODY",a.i,b.i,"("..a.own:sub(1,-3)..")") end)
    runs(L,function(r) return r.cov end,3,function(a,b) say(sc,q.n,"FACE COVERED",a.i,b.i,"("..a.cov:sub(1,-3)..")") end)
    if q.host then runs(L,function(r) return r.far>1.12 end,3,function(a,b) say(sc,q.n,"HAND DOES NOT REACH",a.i,b.i,string.format("(%.2f)",a.far)) end) end
    -- arms
    if q.r15 then runs(L,function(r) return r.hang[1] and r.hang[2] end,.6*FPS,function(a,b) say(sc,q.n,"BOTH ARMS HANG straight",a.i,b.i) end) end
    local W=math.floor((o.stillSeconds or 1.2)*FPS) if q.host or o.allStill then runs(L,function(_,j) local b=math.min(#L,j+W) local a=b-W if a<1 then return false end return span(a,b,function(r) return r.hand[1] end)<.07 and span(a,b,function(r) return r.hand[2] end)<.07 end,2,function(a,b) say(sc,q.n,"ARMS STILL (both hands, more than "..(o.stillSeconds or 1.2).." s)",a.i,math.min(L[#L].i,b.i+W)) end) end
    -- stiff: crosses the picture or stands there and no joint works
    if not q.host then local N=math.floor(.7*FPS) runs(L,function(_,j) local b=math.min(#L,j+N) local a=b-N if a<1 then return false end local m=0 for n,c in L[a].rel do for z=a,b,3 do local _,g=c:ToObjectSpace(L[z].rel[n] or c):ToAxisAngle() m=math.max(m,math.abs(g)) end end return m<math.rad(7) end,2,function(a,b) say(sc,q.n,"STIFF BODY: no joint moves",a.i,math.min(L[#L].i,b.i+N)) end) if not q.r15 then say(sc,q.n,"STIFF BODY: R6, no elbows, knees or waist",L[1].i,L[#L].i) end end
    -- feet
    if q.r15 then local twins,slide=0,{} for j=2,#L do local a,b=L[j-1],L[j] local c=b.foot local d=math.abs(c[1].yaw-c[2].yaw) d=math.min(d,2*math.pi-d) local look=b.c.LookVector local dz=math.abs((c[1].p-c[2].p):Dot(V(look.X,0,look.Z).Unit)) if d<math.rad(7) and dz<.09 then twins+=1 end
      local mv={} for s=1,2 do local v=b.foot[s].p-a.foot[s].p local y=math.abs(b.foot[s].yaw-a.foot[s].yaw) mv[s]={V(v.X,0,v.Z).Magnitude,math.min(y,2*math.pi-y)} end b.both=mv[1][1]+mv[1][2]*.3>.004 and mv[2][1]+mv[2][2]*.3>.004 b.slip=(mv[1][1]>.012 and c[1].gap<.03 and a.foot[1].gap<.03) or (mv[2][1]>.012 and c[2].gap<.03 and a.foot[2].gap<.03) end
      local vis=L[#L].foot[1].seen or L[1].foot[1].seen if q.host or q.n==o.partner then if twins>.5*#L and vis then say(sc,q.n,"FEET ALIKE: parallel and level",L[1].i,L[#L].i) end runs(L,function(r) return r.both end,4,function(a,b) if vis then say(sc,q.n,"FEET MOVE TOGETHER",a.i,b.i) end end) end
      runs(L,function(r) return r.slip end,4,function(a,b) local d=math.max((a.foot[1].p-b.foot[1].p).Magnitude,(a.foot[2].p-b.foot[2].p).Magnitude) if vis and d>.25 then say(sc,q.n,"FOOT SLIDES on the ground",a.i,b.i,string.format("(%.2f)",d)) end end) end
    -- hops, bobbing and floating
    if q.host or q.n==o.partner then runs(L,function(r) return math.min(r.foot[1].gap,r.foot[2].gap)>.035 end,2,function(a,b) say(sc,q.n,"LITTLE HOP: both feet off the ground",a.i,b.i) end)
     local dir,ext,ei,small=0,L[1].root.Y,1,{} for j=2,#L do local y=L[j].root.Y local nd=y>L[j-1].root.Y+1e-4 and 1 or y<L[j-1].root.Y-1e-4 and -1 or dir if nd~=dir then if dir~=0 and math.abs(L[j-1].root.Y-ext)>.05 and j-1-ei<.3*FPS then table.insert(small,j-1) end ext=L[j-1].root.Y ei=j-1 dir=nd end end
     for z=2,#small do if small[z]-small[z-1]<.34*FPS then say(sc,q.n,"BOBBING: quick down and up",L[small[z-1]].i,L[small[z]].i) end end
    else runs(L,function(r) return not r.stand end,.75*FPS,function(a,b) say(sc,q.n,"FLOATS: nothing under the feet",a.i,b.i) end) end
    -- through things
    local who={} for _,r in L do for n in r.hit do who[n]=who[n] or {r.i,r.i,0} who[n][2]=r.i who[n][3]+=1 end end local by={} for n,a in who do if a[3]>=2 then local p,w=n:match("^(.-) in (.+)$") by[w]=by[w] or {a[1],a[2],{}} by[w][1]=math.min(by[w][1],a[1]) by[w][2]=math.max(by[w][2],a[2]) table.insert(by[w][3],p) end end
    for w,a in by do say(sc,q.n,"GOES THROUGH "..w,a[1],a[2],"("..table.concat(a[3],", ",1,math.min(4,#a[3]))..")") end
   end end end
 for _,c in twin do c:Destroy() end probe:Destroy() RS:SetAttribute("still",nil) return table.concat(out,"\n").."\n"..#out.." findings" end
