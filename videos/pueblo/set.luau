-- Filming set of "El pueblo que nadie arregla" (The Town Nobody Fixes): require this module and call it, in an empty place.
-- Town: "Welcome to the Town of Robloxia (My Version)" (901690176, AmberLuminim), scripts removed, only the street that is seen. Everything x3.
-- Jeep: Old Car (173835166, Modelmaker3000000000). Button: Regen Button (4768674370, wiki0929). Chair: Classic Wooden Chair (12112095180, xIamNotD3mon).
-- Table: Small Wooden table (184802648, wolfbane3333). Cereal: Bacon Flakes with milk (2682737821, coffeeman1256). Letter: giant envelope (302096566, didie78).
-- Surfaces: free 2010 Roblox textures (93756065730422, idelww): grass, slate, concrete, wood. No extra pieces, no studs.
-- Nothing here was modelled by us. Take: people and props. Town: what never moves. HC, HF, H2, H3, Trees: what is broken and comes back (actor.luau moves it).
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local L=game:GetService("Lighting")
 local O0=V(-73.7,8.1,222) -- town position of the centre of the story
 for _,n in {"Take","Town","HC","HF","H2","H3","Trees","TownSrc","Look","Cross","Baseplate","SpawnLocation"} do local x=workspace:FindFirstChild(n) if x then x:Destroy() end end
 local function clean(M) for _,d in M:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ClickDetector") or d:IsA("JointInstance") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.TopSurface=Enum.SurfaceType.Smooth d.BottomSurface=Enum.SurfaceType.Smooth end end return M end
 local function free(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end x.Name=name return clean(x) end
 local function aabb(p) local c,s=p.CFrame,p.Size local r,u,l=c.RightVector,c.UpVector,c.LookVector local e=V(math.abs(r.X)*s.X+math.abs(u.X)*s.Y+math.abs(l.X)*s.Z,math.abs(r.Y)*s.X+math.abs(u.Y)*s.Y+math.abs(l.Y)*s.Z,math.abs(r.Z)*s.X+math.abs(u.Z)*s.Y+math.abs(l.Z)*s.Z)/2 return p.Position-e,p.Position+e end
 local src=free(901690176,"TownSrc") local top=src:FindFirstChildWhichIsA("Model") or src
 local town=Instance.new("Model") town.Name="Town" local G={} local function group(n) local g=Instance.new("Model") g.Name=n G[n]=g return g end
 for _,n in {"HC","HF","H2","H3","Trees"} do group(n) end
 -- the houses by their centre
 local function house(name,x,z) for _,d in src:GetDescendants() do if d:IsA("Model") and d.Name==name then local c=d:GetBoundingBox().Position if math.abs(c.X-x)<3 and math.abs(c.Z-z)<3 then return d end end end error(name) end
 local hc,h2,h3=house("House(construction)",-80.2,164.2),house("House",-162.2,164.2),house("House(two-story)",-247.2,164.2)
 local function inside(p,x0,x1) local a,b=aabb(p) return a.X>x0-.3 and b.X<x1+.3 and a.Z>140.8 and b.Z<197.6 and b.Y>8.7 end
 -- the finished house of the bacon is its neighbour's twin, moved 85.5 studs and painted like the ruin
 local pink,roof=BrickColor.new("Medium red"),BrickColor.new("Brick yellow")
 for _,p in h2:GetDescendants() do if p:IsA("BasePart") and inside(p,-196.2,-151.2) then local q=p:Clone() q.CFrame+=V(85.5,0,0) if q.BrickColor.Name=="Cool yellow" then q.BrickColor=pink elseif q.BrickColor.Name=="Light stone grey" then q.BrickColor=roof end q.Parent=G.HF end end
 for _,q in {{hc,"HC",-121,-60},{h2,"H2",-196.2,-151.2},{h3,"H3",-281.7,-236.7}} do for _,p in q[1]:GetDescendants() do if p:IsA("BasePart") and inside(p,q[3],q[4]) and p.BrickColor.Name~="Dark green" and p.BrickColor.Name~="Brown" then p.Parent=G[q[2]] end end end
 -- the trees: a brown trunk and its green top
 local tops,browns={},{} for _,p in src:GetDescendants() do if p:IsA("BasePart") then if p.BrickColor.Name=="Dark green" and p.Size.Y>8 then table.insert(tops,p) elseif p.BrickColor.Name=="Brown" and p.Size.Y>5 then table.insert(browns,p) end end end
 for _,t in tops do local a=t.Position if math.abs(a.X+150)<190 and math.abs(a.Z-240)<150 then local m=Instance.new("Model") m.Name="Tree" t.Parent=m for _,p in browns do if (V(p.Position.X,0,p.Position.Z)-V(a.X,0,a.Z)).Magnitude<1 then p.Parent=m break end end m.Parent=G.Trees end end task.wait()
 -- the rest of the street; what floats or is far away is left out
 local n=0 for _,p in src:GetDescendants() do if p:IsA("BasePart") and p.Transparency<1 then local a,b=aabb(p) if b.Y<110 and b.X>-520 and a.X<160 and b.Z>20 and a.Z<460 then p.Parent=town n+=1 end end end
 local function place(M) M.WorldPivot=C(O0) M:PivotTo(C()) M:ScaleTo(S) M.Parent=workspace return M end
 place(town) for _,g in G do place(g) end src:Destroy() task.wait()
 local set=Instance.new("Model") set.Name="Take" set.Parent=workspace
 -- the actors, R15. Their joints become numbers: actor.luau moves them
 local function actor(name,o) local d=Instance.new("HumanoidDescription") d.HairAccessory=o.hair or "" d.HatAccessory=o.hat or "" d.FaceAccessory=o.face or "" if o.shirt then d.Shirt=o.shirt end if o.pants then d.Pants=o.pants end if o.tee then d.GraphicTShirt=o.tee end
  if o.body then d.Torso,d.RightArm,d.LeftArm,d.LeftLeg,d.RightLeg=table.unpack(o.body) end
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
  for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,a in m:GetChildren() do if a:IsA("Accessory") then a.Name=a.Handle:FindFirstChild("HatAttachment") and "Hat" or a.Handle:FindFirstChild("HairAttachment") and "Hair" or "Face" end end
  for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
  local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None m.Humanoid.EvaluateStateMachine=false
  for _,q in o.color or {} do for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Name:find(q[1]) then p.Color=Color3.fromHex(q[2]) end end end
  m.Name=name m.Parent=set return m end
 local all=function(skin,more) local t={{".",skin}} for _,q in more or {} do table.insert(t,q) end return t end
 actor("B",{hair="63690008",shirt=144076358,pants=144076760,body={86500008,86500036,86500054,86500064,86500078},color=all("bdb5a9")})
 actor("Mayor",{hat="1028715",face="987022351",shirt=607785314,pants=382537569,tee=1031862,color=all("eab892")}) -- a suit with a purple tie, all by Roblox
 actor("Mail",{hat="32710961",color=all("cc8e69",{{"Torso","2f55c8"},{"UpperArm","2f55c8"},{"LowerArm","2f55c8"},{"Leg","1b2a4a"},{"Foot","1b1b22"}})}) -- Postal Pal
 actor("Ana",{hair="233621251",shirt=398633584,pants=144076512,color=all("eab892")})
 actor("Leo",{hair="1772336109",shirt=1451301802,pants=129458426,color=all("7c5c46")})
 actor("Sol",{hat="30267476",shirt=382537702,pants=398633812,color=all("cc8e69")})
 actor("Abu",{hat="131592357",face="1074739650,11884330",shirt=398635081,pants=382537569,color=all("eab892")}) -- the grandfather: Fall Flat Cap, Unconvincing Costume Beard, Nerd Glasses mended with tape, Blue Plaid Shirt, all by Roblox
 set.WorldPivot=C() set:ScaleTo(S)
 -- props; pivot: where they touch the ground
 local function prop(id,name,k,turn) local q=free(id,name) local c,z=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(c.Position-V(0,z.Y/2,0)) q:PivotTo(C()) if turn then q.WorldPivot=turn end q:ScaleTo(k*S) q.Parent=set return q end
 local ch=prop(12112095180,"Chair",1) local function h(y) return y<4.45 and y*.22 or .98+(y-4.45)*.4 end
 for _,p in ch:GetDescendants() do if p:IsA("Seat") then p:Destroy() elseif p:IsA("BasePart") then local q=p.Position/S local a,b=h(q.Y-p.Size.Y/2/S),h(q.Y+p.Size.Y/2/S) p.Size=V(p.Size.X*.42,(b-a)*S,p.Size.Z*.42) p.Position=V(q.X*.42,(a+b)/2,q.Z*.42)*S end end
 prop(184802648,"Table",.92) prop(4768674370,"Regen",.55) prop(302096566,"Letter",1.15/51)
 local ce=prop(2682737821,"Cereal",.52) local sp for _,p in ce:GetDescendants() do if p:IsA("UnionOperation") and p.BrickColor.Name=="Mid gray" then sp=p end end sp.Name="Spoon" sp.Parent=set for _,p in ce:GetDescendants() do if p:IsA("Accoutrement") then p.Handle.Parent=ce p:Destroy() elseif p:IsA("Camera") then p:Destroy() end end
 local sg=free(10466445450,"s") for _,p in sg:GetDescendants() do if p:IsA("BasePart") then local post=p.Size.X<4.1 and p.Size.Y<2 p.Name=post and "Post" or "Board" p.Size=post and V(7,.3,.3)*S or V(3.2,2.3,.25)*S p.Parent=set end end -- wooden sign by Violaswamp2011
 prop(516522664,"Flash",.62) do local q=set.Flash for _,d in q:GetDescendants() do if d:IsA("SpotLight") then d:Destroy() end end q:FindFirstChildWhichIsA("BasePart",true).Name="Body" end -- Realistic Flashlight by tucann
 prop(84088511852937,"Satchel",1) prop(2864253370,"Frame",1) -- Satchel by cube3D; Wooden Picture Frame by Tix_Guru. Sized below
 for n_,w_ in {Satchel=1.75,Frame=1.35} do local q=set[n_] local z=q:GetExtentsSize()/S q:ScaleTo(q:GetScale()*w_/math.max(z.X,z.Y,z.Z)) end
 prop(1951249264,"Hammer",.8) set.Hammer:FindFirstChildWhichIsA("BasePart",true).Name="Body" -- Building Hammer by InternalFighter86
 local door=Instance.new("Model") door.Name="Door" for _,p in G.HF:GetChildren() do if p:IsA("BasePart") and (p.BrickColor.Name=="Institutional white" and p.Size.Y*p.Size.X*p.Size.Z>40*27 and math.abs(p.Position.X)<S or p.BrickColor.Name=="New Yeller" and math.abs(p.Position.X)<4*S) and math.abs(p.Position.Z/S+40.5)<1.5 then p:Clone().Parent=door end end
 do local c,z=door:GetBoundingBox() door.WorldPivot=C(c.Position-V(z.X/2,z.Y/2,0)) door:PivotTo(C()) door:ScaleTo(.72) door.Parent=set end -- a door of the town's own houses; pivot: the hinge
 local car=free(173835166,"Jeep") do local c,z=car:GetBoundingBox() car.PrimaryPart=nil car.WorldPivot=C(c.Position-V(0,z.Y/2,0)) car:PivotTo(C()) end for _,p in car:GetDescendants() do if p:IsA("LayerCollector") or p:IsA("Light") or p:IsA("ValueBase") or p:IsA("BasePart") and p.Transparency>.95 and not p:FindFirstChildWhichIsA("Decal") then p:Destroy() end end
 for _,p in car:GetDescendants() do if p:IsA("BasePart") then local q,m=p.Position,p:FindFirstChildWhichIsA("SpecialMesh") if p.Size==V(3,3,3) then p.Name="Wheel_"..(q.Z>0 and "Front" or "Rear")..(q.X>0 and "Left" or "Right") elseif m and m.MeshId:find("3270017") and (q-V(1.3,4.1,.6)).Magnitude<.5 then p.Name="Steer" elseif p.BrickColor.Name=="Medium stone grey" then for _,c in {V(3.05,3.1,2.9),V(-3.05,3.1,2.9),V(0,4.05,-6.95)} do if (q-c).Magnitude<.45 then p:Destroy() break end end if q.Z>8.4 and q.Z<8.8 and math.abs(q.Y-3.325)<.03 and p.Size.X>.7 and math.abs(q.X)<1.6 then p.Size=V(.2,p.Size.Y,.2) end p.Color=Color3.fromHex("72777c") end end end -- a town without wheels has no spare ones either
 car.PrimaryPart=nil car.WorldPivot=C(0,1.26,0)*A(0,math.pi,0) car:PivotTo(C()) car:ScaleTo(S*.95) car.Parent=set -- pivot: under the body; it looks to -Z
 -- the old surfaces
 local MS=game:GetService("MaterialService") for _,v in MS:GetChildren() do if v:IsA("MaterialVariant") then v:Destroy() end end for _,r in game:GetObjects("rbxassetid://93756065730422") do for _,v in r:GetDescendants() do if v:IsA("MaterialVariant") then local w=v:Clone() w.StudsPerTile=({grass_low_10=16,slate_low_10=9})[w.Name] or w.StudsPerTile*S if w.Name=="slate_low_10" then w.MaterialPattern=Enum.MaterialPattern.Organic end w.Parent=MS end end end
 local M=Enum.Material local function mat(p,m,n,c,w) p.Material=m p.MaterialVariant=n.."_low_10" if c then p.Color=p.Color:Lerp(Color3.fromHex(c),w) end end local WOOD={Brown=1,["Reddish brown"]=1,["CGA brown"]=1,Nougat=1}
 for _,g in {town,G.HC,G.HF,G.H2,G.H3,G.Trees} do for i,p in g:GetDescendants() do if p:IsA("BasePart") and p.Transparency<.1 then local n,a,big=p.BrickColor.Name,p.Size.X*p.Size.Z/S/S,math.max(p.Size.X,p.Size.Y,p.Size.Z)/S
  if WOOD[n] then mat(p,M.Wood,"wood","ffffff",.15) elseif n=="Bright green" then mat(p,M.Grass,"grass","c8f08c",.5) elseif n=="Dark green" and p.Size.Y>8*S and not p:IsA("WedgePart") then mat(p,M.Grass,"grass","c8f08c",.3)
  elseif n=="Dark stone grey" and a>1000 then mat(p,M.Slate,"slate","ffffff",.25) elseif (n:find("grey") or n:find("gray") or n:find("white") or n=="White" or n=="Pastel brown") and big>20 then mat(p,M.Concrete,"concrete","77736b",.35) elseif n~="Bright blue" and n~="Black" and n~="Really black" and n~="Bright yellow" and n~="Br. yellowish green" and big>2 then mat(p,M.Concrete,"concrete") end end if i%1000==0 then task.wait() end end end
 local an=Instance.new("Folder",set) an.Name="Anims" for n,id in {run15=913376220,walk15=913402848} do local q=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id):Clone() q.Name=n q.Parent=an end
 for _,v in L:GetChildren() do if v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("SunRaysEffect") then v:Destroy() elseif v:IsA("PostEffect") then v.Enabled=false end end
 local sky=game:GetObjects("rbxassetid://64668371")[1] sky=sky:IsA("Sky") and sky or sky:FindFirstChildWhichIsA("Sky",true) -- "Broken Sky", a classic sky shared by Gamefreak1109
 sky.SunAngularSize=0 sky.MoonAngularSize=0 sky.Parent=L L.FogEnd=1e6
 for _,x in {set,town,G.HC,G.HF,G.H2,G.H3,G.Trees} do x.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end workspace.StreamingEnabled=false game.Players.CharacterAutoLoads=false
 local o={"town "..n} for k,g in G do table.insert(o,k.." "..#g:GetChildren()) end for _,x in set:GetChildren() do if x:IsA("Model") and not x:FindFirstChild("Humanoid") then table.insert(o,x.Name.." "..tostring(x:GetExtentsSize()/S)) end end table.insert(o,"spoon "..tostring(sp.Size/S).." "..tostring(sp.CFrame:ToObjectSpace(C()))) return table.concat(o,"\n")
end
