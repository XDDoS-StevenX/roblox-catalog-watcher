-- People, workshop and painted town for "El cuadro de mi papa" (pintor.luau). Run in Edit. Everything in workspace.Paint; its origin: PO.
-- Models by people of Roblox: bakery 5251351968 (littlez021); tall shop 16438349425 (Myzicx); brick shop 3135152504 (SK1_Ghost); bull 8267598672 (applepiggy); shark 7934677313 (r5styy);
-- swim ring 5150074153 (RobloxianSSP); bed 204882609 (cal506); bucket 13948387948 (R juego); wide brush 2789961652 (SuperLean23); easel 177389895 (LUHCID). Hair and hats by Roblox
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local set=workspace.Take local hx=Color3.fromHex
 local PEOPLE={"QDad","QTwin","QGirl","QGirl2","QGirl3","QSwim","QMayor","Q1","Q2","Q3"}
 for _,n in PEOPLE do local x=set:FindFirstChild(n) if x then x:Destroy() end end for _,n in {"Paint","CAND"} do local x=workspace:FindFirstChild(n) if x then x:Destroy() end end
 local function free(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end x.Name=name
  for _,d in x:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ClickDetector") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("ParticleEmitter") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.TopSurface=Enum.SurfaceType.Smooth d.BottomSurface=Enum.SurfaceType.Smooth end end return x end
 local function actor(name,o) local d=Instance.new("HumanoidDescription") d.HairAccessory=o.hair or "" d.HatAccessory=o.hat or "" d.FaceAccessory=o.face or "" d.WaistAccessory=o.waist or "" if o.shirt then d.Shirt=o.shirt end if o.pants then d.Pants=o.pants end if o.tee then d.GraphicTShirt=o.tee end
  if o.body then d.Torso,d.RightArm,d.LeftArm,d.LeftLeg,d.RightLeg=table.unpack(o.body) end
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
  for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,a in m:GetChildren() do if a:IsA("Accessory") then local t for _,z in a.Handle:GetChildren() do if z:IsA("Attachment") then t=z end end
    if t.Name:find("Waist") then local h=a.Handle:Clone() local on,at for _,b in m:GetChildren() do if b:IsA("BasePart") and b:FindFirstChild(t.Name) then on,at=b,b[t.Name] end end h.Name="Belt" h:SetAttribute("on",on.Name) h:SetAttribute("off",at.CFrame*t.CFrame:Inverse()) h.Parent=m a:Destroy()
    else a.Name=t.Name=="HatAttachment" and "Hat" or t.Name=="HairAttachment" and "Hair" or "Face" end end end
  for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None m.Humanoid.EvaluateStateMachine=false
  for _,q in o.color do for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Name~="Belt" and p.Name:find(q[1]) then p.Color=Color3.fromHex(q[2]) end end end
  local k=S*(o.k or 1) m.Name=name m.Parent=set m:ScaleTo(1) m.WorldPivot=C() m:ScaleTo(k) local b=m:FindFirstChild("Belt") if b then local off=b:GetAttribute("off") b:SetAttribute("off",off.Rotation+off.Position*k) end return m end
 -- PEOPLE: nobody from the other stories
 local skin={{".","e0ac85"}}
 for _,n in {"QDad","QTwin"} do actor(n,{hair="7193401217",hat="12590432878",face="99947589089721",shirt=14001984459,pants=129458426,color=skin}) end
 for _,n in {"QDad","QTwin"} do local h=set[n].Hair.Handle h.Size*=V(.96,.86,.96) for _,a in h:GetChildren() do if a:IsA("Attachment") then a.Position+=V(0,.12,0) end end h=set[n].Hat.Handle for _,a in h:GetChildren() do if a:IsA("Attachment") then a.Position-=V(0,.16,0) end end end
 actor("QGirl",{hair="9244114211",shirt=1090857373,pants=382537950,k=.78,color=skin})
 actor("QGirl2",{hair="9244114211",shirt=982074715,pants=382538503,k=.78,color=skin}) actor("QGirl3",{hair="9244114211",shirt=105082805467082,pants=382537950,k=.78,color=skin})
 actor("QSwim",{hair="7193445686",shirt=9026542858,pants=382537950,color={{".","cf9a72"}}})
 actor("QMayor",{hat="91499836270732",face="16464787717",shirt=8976203321,pants=382537569,color={{".","d9a07c"}}})
 actor("Q1",{hair="9244021842",shirt=15889036105,pants=129459077,color={{".","8d5f45"}}})
 actor("Q2",{hair="6993754725",shirt=105082805467082,pants=398633812,color={{".","eab892"}}})
 actor("Q3",{hair="9174354743",shirt=14853546882,pants=382538503,color={{".","b97f5c"}}})
 local PAINT=Instance.new("Model") PAINT.Name="Paint" local PO=C(V(420,0,-420)*S) local function sub(n) local m=Instance.new("Model") m.Name=n m.Parent=PAINT return m end
 local W,ROOM,BEACH,NAP,PROPS=sub("World"),sub("Room"),sub("Beach"),sub("Nap"),sub("Props")
 local rng=Random.new(11)
 local function box(par,x,y,z,a,b,c,col,mat,rot,name) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.TopSurface=0 p.BottomSurface=0 p.Size=V(a,b,c)*S p.CFrame=PO*C(V(x,y,z)*S)*(rot or C()) p.Color=typeof(col)=="string" and hx(col) or col p.Material=mat or Enum.Material.SmoothPlastic p.Name=name or "P" p.Parent=par return p end
 local function shade(c,d) local h,s,v=c:ToHSV() return Color3.fromHSV((h+d*.06)%1,math.clamp(s*(1+d*.5),0,1),math.clamp(v*(1+d),0,1)) end
 local function prop(q,name,long,turn) q.Name=name if turn then q.WorldPivot=C() q:PivotTo(turn) end local c,z=q:GetBoundingBox() c=C(c.Position) local lo,hi=V(1,1,1)*1e9,V(1,1,1)*-1e9
  for _,p in q:GetDescendants() do if p:IsA("BasePart") then local f,s=p.CFrame,p.Size/2 for _,a in {-1,1} do for _,b in {-1,1} do for _,d in {-1,1} do local w=f*V(s.X*a,s.Y*b,s.Z*d) lo,hi=lo:Min(w),hi:Max(w) end end end end end
  q.PrimaryPart=nil q.WorldPivot=C((lo.X+hi.X)/2,lo.Y,(lo.Z+hi.Z)/2) q:PivotTo(C()) local e=hi-lo q:ScaleTo(q:GetScale()*long*S/math.max(e.X,e.Y,e.Z)) q.Parent=PROPS return q end

 local function place(q,par,x,z,yaw,long,y) local b,z_=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(b.Position-V(0,z_.Y/2,0)) if long then q:ScaleTo(q:GetScale()*long*S/math.max(z_.X,z_.Z)) end q:PivotTo(PO*C(V(x,y or 0,z)*S)*A(0,yaw or 0,0)) q.Parent=par return q end
 local function town(n) local M=Instance.new("Model") M.Name=n for _,p in workspace[n]:GetDescendants() do if p:IsA("BasePart") and p.Transparency<1 then local q=p:Clone() for _,d in q:GetChildren() do if not d:IsA("DataModelMesh") and not d:IsA("Decal") then d:Destroy() end end q.Anchored=true q.Parent=M end end return M end
 local function vivid(M,to) for _,p in M:GetDescendants() do if p:IsA("BasePart") then local h,s,v=p.Color:ToHSV() if to and to[p.Color:ToHex()] then p.Color=hx(to[p.Color:ToHex()]) else p.Color=Color3.fromHSV(h,math.min(1,s*1.35),math.min(1,v*1.08)) end end end return M end
 -- THE PAINTED TOWN ------------------------------------------------------------------------------------
 for i=-7,7 do for j=0,13 do local x,z=i*6,-3.2-j*6 local pl=math.abs(x)<17 and z>-46 local c=pl and hx(({"e9cf9c","e3c48c","efd9ac"})[rng:NextInteger(1,3)]) or hx(({"6fb04a","7dbb52","63a445"})[rng:NextInteger(1,3)]) box(W,x,-.15,z,6,.3,6,c,nil,nil,"Ground") 
  for n=1,3 do box(W,x+rng:NextNumber(-2.6,2.6),.012+.004*n,z+rng:NextNumber(-2.6,2.6),rng:NextNumber(1.6,3.6),.01,rng:NextNumber(.18,.42),shade(c,rng:NextNumber(-.12,.1)),nil,A(0,rng:NextNumber(-.5,.5)+(pl and 0 or 1.2),0),"Stroke").CastShadow=false end end end
 local bak=free(5251351968,"Bakery") place(bak,W,3,-54,math.pi,25)
 local tall=free(16438349425,"Tall") for _,p in tall:GetDescendants() do if p:IsA("Light") then p:Destroy() end end place(vivid(tall),W,-19,-54,math.pi/2,22)
 for i,z in {-17,-37} do local q=free(3135152504,"Shop"..i) for _,p in q:GetDescendants() do if p:IsA("BasePart") then local h,s,v=p.Color:ToHSV() if p.Material==Enum.Material.Brick or s>.25 then p.Color=hx(i==1 and "4f9fc4" or "e08a3c") end elseif p:IsA("Decal") or p:IsA("SurfaceGui") then p:Destroy() end end place(q,W,30,z,math.pi/2,25) end
 for _,q in {{"H2",-31,-38,math.pi/2,.5},{"HF",-31,-14,math.pi/2,.5},{"H3",28,-66,0,.55}} do local m=vivid(town(q[1])) m:ScaleTo(q[5]) place(m,W,q[2],q[3],q[4]) end
 local n=0 for _,t in workspace.Trees:GetChildren() do if n<6 then n+=1 local q=t:Clone() for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.Transparency=0 end end local a=({{-14,-44},{15.5,-8},{-16,-20},{16,-47},{-15,-62},{14,-66}})[n] place(vivid(q),W,a[1],a[2],n) end end
 for i=-3,3 do local b=box(W,i*17,-6,-92+math.abs(i)*3,30,26+4*(i%2),14,({"5f9f52","76b35c","8abf66"})[(i+3)%3+1],nil,nil,"Hill") b.Shape=Enum.PartType.Ball b.Size=V(30,30,30)*S*({.9,1.1,1})[(i+3)%3+1] b.CastShadow=false end
 -- the sky: rows of panels and, over them, long strokes of the brush
 local R0,CZ=88,-30 local ROWS={"f7d9a0","d9dcd0","a9d3e8","86c3ec","66b0e8","4f9fe0","3f8fd6"}
 for r=1,7 do local e0,e1=math.rad(-4+(r-1)*13.5),math.rad(-4+r*13.5) for i=0,23 do local a=i/24*2*math.pi local e=(e0+e1)/2 local d=V(math.sin(a)*math.cos(e),math.sin(e),math.cos(a)*math.cos(e)) local w=2*R0*math.cos(math.max(0,e0))*math.tan(math.pi/24)+1.5 local pos=d*R0 local cf=CFrame.lookAt(pos*S,V()) local p=box(W,0,0,0,w,R0*(e1-e0)+1.5,.3,shade(hx(ROWS[r]),rng:NextNumber(-.02,.02)),nil,nil,"Sky") p.CFrame=PO*C(V(0,0,CZ)*S)*cf p.CastShadow=false p.Material=Enum.Material.Neon p.Color=p.Color:Lerp(Color3.new(0,0,0),.42)
   for k=1,3 do local q=box(W,0,0,0,rng:NextNumber(9,24),rng:NextNumber(.5,1.3),.06,shade(hx(ROWS[math.clamp(r+rng:NextInteger(-1,1),1,7)]),rng:NextNumber(-.04,.05)):Lerp(Color3.new(0,0,0),.33),Enum.Material.Neon,nil,"SkyStroke") q.CFrame=p.CFrame*C(V(rng:NextNumber(-w/2,w/2),rng:NextNumber(-9,9),-.4-.1*k)*S)*A(0,0,.35*math.sin(a*3+r)) q.CastShadow=false end end end
 do local p=box(W,0,0,0,9,9,.2,"fff0a8",Enum.Material.Neon,nil,"Sun") p.Shape=Enum.PartType.Cylinder p.Size=V(.3,11,11)*S local e,a=math.rad(27),math.rad(197) local d=V(math.sin(a)*math.cos(e),math.sin(e),math.cos(a)*math.cos(e)) p.CFrame=PO*C(V(0,0,CZ)*S)*CFrame.lookAt(d*(R0-2)*S,V())*A(0,math.pi/2,0) p.CastShadow=false end
 -- the edge of the picture, seen from inside: a yellow wall round the way out
 for _,q in {{-16,15,20,30},{16,15,20,30},{0,21.5,12,17}} do box(W,q[1],q[2],-.75,q[3],q[4],.3,"dca545",nil,nil,"Edge") for k=1,16 do box(W,q[1]+rng:NextNumber(-q[3]/2+2,q[3]/2-2),q[2]+rng:NextNumber(-q[4]/2+.5,q[4]/2-.5),-.93-.005*k,rng:NextNumber(2,4),rng:NextNumber(.25,.6),.02,shade(hx("dca545"),rng:NextNumber(-.12,.1)),nil,A(0,0,rng:NextNumber(-.15,.15)),"Edge") end end
 -- THE WORKSHOP ------------------------------------------------------------------------------------------
 local function frame(par,x,w,h) local y0=.35 for k,q in {{.95,.55,"8a5a2b"},{.6,.8,"c8963e"},{.25,1.0,"8a5a2b"}} do local t,d,col=q[1],q[2],q[3] local m=Enum.Material.Wood box(par,x,h+t/2,.1,w+2*t,t,d,col,m) box(par,x,y0/2,.1,w+2*t,y0*(1-.1*k),d,col,m) for _,s in {-1,1} do box(par,x+s*(w/2+t/2),h/2,.1,t,h,d,col,m) end end end
 local function room(par,x,w,h,wall) local H,D,hw=26,27,13 box(par,x-(hw+w/2)/2,H/2,0,hw-w/2,H,.5,wall,Enum.Material.Concrete) box(par,x+(hw+w/2)/2,H/2,0,hw-w/2,H,.5,wall,Enum.Material.Concrete) box(par,x,(H+h)/2,0,w,H-h,.5,wall,Enum.Material.Concrete)
  for i=0,12 do box(par,x-hw+1+i*2,-.15,D/2,1.96,.3,D,shade(hx("9c6b43"),rng:NextNumber(-.1,.08)),Enum.Material.WoodPlanks) end box(par,x,-.3,D/2,2*hw,.2,D,"4a3120") box(par,x-hw,H/2,D/2,.5,H,D,wall,Enum.Material.Concrete) box(par,x+hw,H/2,D/2,.5,H,D,wall,Enum.Material.Concrete) box(par,x,.5,.32,2*hw,1,.2,"7a4f30",Enum.Material.Wood) frame(par,x,w,h) end
 room(ROOM,0,12,13,"b9a58e") room(BEACH,120,9,11,"8fa7a0") room(NAP,180,9,11,"b58f86")
 for _,p in ROOM:GetChildren() do if p.Position.Y<1.5*S and p.Size.X>25*S and p.Size.Z<.3*S then p:Destroy() end end for _,l in {{BEACH,120},{NAP,180}} do for _,p in l[1]:GetChildren() do if p.Size.X>25*S and p.Size.Z<.3*S then p:Destroy() end end end
 -- beach
 do local X=120 box(BEACH,X,-.1,-5,24,.3,12,"d9b673",Enum.Material.Sand) box(BEACH,X,-.16,-24,50,.3,28,"38a9c9",Enum.Material.SmoothPlastic,nil,"Sea") for i=1,26 do box(BEACH,X+rng:NextNumber(-14,14),.0+.004*i,-12-rng:NextNumber(0,24),rng:NextNumber(2,6),.02,rng:NextNumber(.15,.4),({"7fd3e2","e8fbff","2b93b8"})[i%3+1],nil,nil,"SeaStroke").CastShadow=false end
  for r=1,6 do box(BEACH,X,r*6-4,-38,70,6.1,.4,hx(({"f4cf92","bcdbe2","8ccbee","6bb8ea","54a6e2","4494da"})[r]):Lerp(Color3.new(0,0,0),.4),Enum.Material.Neon,nil,"Sky").CastShadow=false end for i=1,40 do box(BEACH,X+rng:NextNumber(-25,25),rng:NextNumber(1,30),-37.6,rng:NextNumber(3,9),rng:NextNumber(.3,.8),.05,hx(({"fff4dc","c4e6f6","8ccdf2"})[i%3+1]):Lerp(Color3.new(0,0,0),.36),Enum.Material.Neon,nil,"Sky").CastShadow=false end
  for i=1,26 do local r=rng:NextNumber(.25,1.1) local b=box(BEACH,X+rng:NextNumber(-3.6,3.6),-.02,rng:NextNumber(.3,2.6),r*2,.12,r*1.6,"d9b673",Enum.Material.Sand,A(0,rng:NextNumber(0,3),0)) b.Shape=Enum.PartType.Ball b.Size=V(r,r*.3,r)*S end end
 -- nap
 do local X=180 box(NAP,X,-.1,-8,26,.3,16,"8d6bb0",Enum.Material.Fabric) box(NAP,X,8,-15,26,18,.3,"4c5fa8") for i=1,30 do box(NAP,X+rng:NextNumber(-11,11),rng:NextNumber(1,15),-14.8,rng:NextNumber(2,5),rng:NextNumber(.3,.7),.04,({"5a70ba","42549a","6d83c9"})[i%3+1]).CastShadow=false end for i=1,9 do local b=box(NAP,X+rng:NextNumber(-7,7),rng:NextNumber(8,14),-14.6,.5,.5,.1,"ffe68a",Enum.Material.Neon) b.Shape=Enum.PartType.Ball b.Size=V(.35,.35,.35)*S end
  local bed=free(204882609,"Bed") place(bed,NAP,X-1,-8,math.pi/2+.5,9) end
 -- things of a painter in the workshop
 for i,q in {{8.6,4.2,-.5},{-9.6,6,.6},{10,11,-1.2}} do local e=free(177389895,"Easel"..i) place(e,ROOM,q[1],q[2],q[3]+math.pi/2,nil) e:ScaleTo(e:GetScale()*S*.82) place(e,ROOM,q[1],q[2],q[3]+math.pi/2) for _,p in e:GetDescendants() do if p:IsA("BasePart") and p.Name=="Picture" then for k=1,14 do local b=p:Clone() b:ClearAllChildren() b.Size=V(.03*S,rng:NextNumber(.12,.3)*S,rng:NextNumber(.5,1.3)*S) b.CFrame=p.CFrame*C(-.5*p.Size.X-.012*k,rng:NextNumber(-.4,.4)*p.Size.Y,rng:NextNumber(-.2,.2)*p.Size.Z)*A(rng:NextNumber(-.5,.5),0,0) b.Color=hx(({{"e8a13a","d8643a","f2d16b"},{"3b7fb8","7fc0d8","2f5d8a"},{"5a9a4a","a7c65a","2f6b3a"}})[i][k%3+1]) b.Parent=e end end end end
 for i,q in {{-7.6,2.0,"3f8fd6"},{-8.9,2.9,"e24a3b"},{7.2,1.7,"f1c232"}} do local b=free(13948387948,"Can"..i) for _,p in b:GetDescendants() do if p.Name=="Paint brush" then p:Destroy() end end place(b,ROOM,q[1],q[2],i) b:ScaleTo(b:GetScale()*1.45) place(b,ROOM,q[1],q[2],i) local z_=b:GetExtentsSize() local d=box(ROOM,q[1],z_.Y/S*.83,q[2],.08,1.0,1.0,q[3],nil,A(0,0,math.pi/2)) d.Shape=Enum.PartType.Cylinder end
 for i=1,46 do local r=rng:NextNumber(.1,.5) local b=box(ROOM,rng:NextNumber(-9,9),.012+.0006*i,rng:NextNumber(.8,9),.02,r,r*rng:NextNumber(.6,1),({"3f8fd6","e24a3b","f1c232","5cb85c","f4f1e8","f08a24"})[i%6+1],nil,A(0,rng:NextNumber(0,3),math.pi/2)) b.Shape=Enum.PartType.Cylinder b.CastShadow=false end
 PAINT.Parent=workspace
 -- PROPS, pivot at the ground ------------------------------------------------------------------------------
 local bull=free(8267598672,"x") prop(bull,"Bull",7.6) prop(free(7934677313,"x"),"Shark",8) local ring=free(5150074153,"x") for _,p in ring:GetDescendants() do if p:IsA("Seat") then p:Destroy() end end prop(ring,"Ring",3.4)
 do local b=free(13948387948,"x") for _,p in b:GetDescendants() do if p.Name=="Paint brush" then p:Destroy() end end prop(b,"Bucket",1.5) end
 do local b=free(2789961652,"x") for _,p in b:GetDescendants() do if p:IsA("BasePart") and p.Parent.Name:find("Buck") then p:Destroy() end end prop(b,"Brush",2.6) end
 prop(free(177389895,"x"),"Easel",5.2) prop(free(1842436,"x"),"Cup",1.7)
 local r={} for _,l in {W,ROOM,BEACH,NAP} do table.insert(r,l.Name.." "..#l:GetDescendants()) end for _,M in W:GetChildren() do if M:IsA("Model") then local b,z=M:GetBoundingBox() local q=PO:PointToObjectSpace(b.Position)/S table.insert(r,M.Name..string.format(" at %.0f,%.0f,%.0f size %.0f,%.0f,%.0f",q.X,q.Y,q.Z,z.X/S,z.Y/S,z.Z/S)) end end for _,l in {set,PROPS} do for _,n in l==set and PEOPLE or {"Bull","Shark","Ring","Bucket","Brush","Easel","Cup"} do local x=l:FindFirstChild(n) table.insert(r,n.." "..(x and tostring(x:GetExtentsSize()/S) or "MISSING")) end end return table.concat(r,"\n")
end
