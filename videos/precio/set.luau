-- Filming set of "El precio que ves puede ser mentira": require this module and call it, in an empty place.
-- Place: "Classic Maps -- Crossroads" (141621194, Gamefreak1109), scripts removed. Everything x3. Nothing here was modelled by us.
-- Take: the bacon "B", the knights "Seller" and "Buyer", a third one "Guard", "Pizza" and "Jumper" for the background, and the props.
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local L=game:GetService("Lighting") local IS=game:GetService("InsertService")
 for _,n in {"Take","Cross","Try","Baseplate","SpawnLocation"} do local x=workspace:FindFirstChild(n) if x then x:Destroy() end end
 local function clean(M) for _,d in M:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end return M end
 local function free(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end x.Name=name return clean(x) end
 -- the map
 local map=free(141621194,"Cross") map.WorldPivot=C() map:ScaleTo(S) map.Parent=workspace
 local set=Instance.new("Model") set.Name="Take" set.Parent=workspace
 -- the actors, R15. Their joints become numbers: actor.luau moves them
 local function actor(name,o) local d=Instance.new("HumanoidDescription") d.HairAccessory=o.hair or "" d.HatAccessory=o.hat or "" if o.shirt then d.Shirt=o.shirt end if o.pants then d.Pants=o.pants end
  if o.body then d.Torso,d.RightArm,d.LeftArm,d.LeftLeg,d.RightLeg=table.unpack(o.body) end
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
  for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,a in m:GetChildren() do if a:IsA("Accessory") then a.Name=a.Handle:FindFirstChild("HatAttachment") and "Hat" or "Hair" end end
  for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
  local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None m.Humanoid.EvaluateStateMachine=false
  for _,q in o.color or {} do for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Name:find(q[1]) then p.Color=Color3.fromHex(q[2]) end end end
  m.Name=name m.Parent=set return m end
 local skin="bdb5a9"
 actor("B",{hair="63690008",shirt=144076358,pants=144076760,body={86500008,86500036,86500054,86500064,86500078},color={{".",skin}}})
 local red={56559353,56559428,56559463,56559496,56559545} -- Redcliff Knight, Roblox, bundle 274
 actor("Seller",{hat="1587191354",body=red,color={{"Head","eab892"}}})
 actor("Buyer",{hat="2666845481",body=red,color={{"Head","cc8e69"}}})
 actor("Guard",{hat="55728929",body=red,color={{"Head","eab892"}}})
 actor("Pizza",{hat="6590412825",color={{".","f5cd30"},{"Torso","c4281c"},{"UpperArm","c4281c"},{"Leg","1b2a35"},{"Foot","1b2a35"}}})
 actor("Jumper",{hat="1028606",color={{".","f5cd30"},{"Torso","287f47"},{"Leg","a4bd47"},{"Foot","a4bd47"}}})
 local function item(name,id) local x=IS:LoadAsset(id) local h=x:FindFirstChild("Handle",true) for _,v in h:GetDescendants() do if not (v:IsA("SpecialMesh") or v:IsA("Attachment")) then v:Destroy() end end h.Name=name h.Anchored=true h.CanCollide=false h.Parent=set x:Destroy() return h end
 item("Helm",10351018) item("Helm2",10351018) item("Bag",16722267) item("Launcher",32356064) item("Cone",1082932)
 set.WorldPivot=C() set:ScaleTo(S)
 -- props made by people: market table, crates and barrels (Scripted_Kool 16263631766), wooden sign (Violaswamp2011 10466445450), pizza box
 local m0=free(16263631766,"x") local function pick(mesh,n) local k=0 for _,d in m0:GetDescendants() do if d:IsA("Model") and not d.Name:find("stall") then local p=d:FindFirstChildWhichIsA("MeshPart") if p and p.MeshId:find(mesh) then k+=1 if k==(n or 1) then return d:Clone() end end end end end
 local function prop(q,name,size) local c,z=q:GetBoundingBox() for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false end end q.PrimaryPart=nil q.WorldPivot=C(c.Position) q:PivotTo(C()) q:ScaleTo(size*S/z.Y) c,z=q:GetBoundingBox() q.WorldPivot=C(c.Position-V(0,z.Y/2,0)) q.Name=name q.Parent=set return z/S end
 local z=prop(pick("10925274490",3),"Table",2.5) prop(pick("10948206337"),"Crate",1.9) prop(pick("10948206337"),"Crate2",1.5) prop(pick("10937155694"),"Barrel",2.7)
 local sg=free(10466445450,"s") for _,p in sg:GetDescendants() do if p:IsA("BasePart") then local post=p.Size.X<4.1 and p.Size.Y<2 p.Name=post and "Post" or "Board" p.Size=post and V(9,.2,.2)*S or V(2.35,1.2,.22)*S p.Parent=set end end
 local u=Instance.new("SurfaceGui",set.Board) u.Face=Enum.NormalId.Front u.CanvasSize=Vector2.new(705,360) u.LightInfluence=1
 local l=Instance.new("TextLabel",u) l.Name="T" l.BackgroundTransparency=1 l.Font=Enum.Font.BuilderSansExtraBold l.TextScaled=true
 local pb=free(3584204599,"PizzaBox") do local c,q=pb:GetBoundingBox() pb.WorldPivot=C(c.Position) pb:PivotTo(C()) pb:ScaleTo(1.7*S/math.max(q.X,q.Z)) pb.Parent=set end
 local an=Instance.new("Folder",set) an.Name="Anims" for n,id in {run15=913376220,walk15=913402848} do local q=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id):Clone() q.Name=n q.Parent=an end
 for _,v in L:GetChildren() do if v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("SunRaysEffect") then v:Destroy() elseif v:IsA("PostEffect") then v.Enabled=false end end
 local sky=Instance.new("Sky") -- "Classic Skybox No. 2: The Great West" by Gamefreak1109, 64668572
 for f,i in {Bk=1327340,Dn=1327341,Ft=1327338,Lf=1327339,Rt=1327337,Up=1327342} do sky["Skybox"..f]="rbxassetid://"..i end sky.SunAngularSize=0 sky.MoonAngularSize=0 sky.Parent=L
 L.FogEnd=1e6 L.ClockTime=10 L.GeographicLatitude=60
 for _,x in {set,map} do x.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end workspace.StreamingEnabled=false game.Players.CharacterAutoLoads=false
 return "table "..tostring(z).." pizza "..tostring(pb:GetExtentsSize()/S).." helm "..tostring(set.Helm.Size/S).." bag "..tostring(set.Bag.Size/S)
end
