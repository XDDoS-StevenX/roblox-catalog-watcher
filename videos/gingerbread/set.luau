-- Filming set of the Gingerbread Pal story, in an empty Baseplate: require this module and call it.
-- Place: "Classic Maps -- Santas Winter Stronghold" (141621370), the original Roblox winter map, scripts removed. Everything x3.
-- Take: the bacon "B", a friend "Girl", the real Gingerbread Pal (11459567378) "Pal", the map's own presents, hats, two R6 players.
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local L=game:GetService("Lighting") local IS=game:GetService("InsertService")
 for _,n in {"Take","Strong","Baseplate","SpawnLocation","PalTest"} do local x=workspace:FindFirstChild(n) if x then x:Destroy() end end
 -- the map
 local map=Instance.new("Model") map.Name="Strong" for _,o in game:GetObjects("rbxassetid://141621370") do o.Parent=map end
 for _,d in map:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end
 for _,p in map:GetDescendants() do if p:IsA("BasePart") and p.Parent.Name=="Present" then p.Reflectance=0 end end
 map.WorldPivot=C() map:ScaleTo(S) map.Parent=workspace
 local set=Instance.new("Model") set.Name="Take" set.Parent=workspace
 local function still(M) for _,v in M:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,v in M:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
  M.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None M.Humanoid.EvaluateStateMachine=false end
 local skin=Color3.fromHex("bdb5a9")
 local function actor(name,hair,shirt,pants) local d=Instance.new("HumanoidDescription") d.HairAccessory=hair if shirt then d.Shirt=shirt end d.Pants=pants d.ShouldersAccessory="11459567378"
  d.Torso=86500008 d.LeftArm=86500054 d.RightArm=86500036 d.LeftLeg=86500064 d.RightLeg=86500078
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) still(m)
  local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  for _,p in m:GetChildren() do if p:IsA("BasePart") then p.Color=skin end end m.Name=name m.Parent=set
  -- the pal already has the size that Roblox gives it on this body
  for _,a in m:GetChildren() do if a:IsA("Accessory") then if a.Handle:FindFirstChild("LeftCollarAttachment") then local h=a.Handle h.Name=name=="B" and "Pal" or "Pal2" h.Parent=set a:Destroy() else a.Name="Hair" end end end return m end
 actor("B","63690008",144076358,144076760)
 local g=actor("Girl","376548738",nil,144076760) g.UpperTorso.Color=Color3.fromHex("e58fb4") for _,n in {"LeftUpperArm","RightUpperArm"} do g[n].Color=g.UpperTorso.Color end
 local function item(name,id) local x=IS:LoadAsset(id) local h=x:FindFirstChildWhichIsA("Accoutrement",true).Handle for _,v in h:GetDescendants() do if v:IsA("Weld") or v:IsA("LuaSourceContainer") then v:Destroy() end end h.Name=name h.Anchored=true h.CanCollide=false h.Parent=set x:Destroy() end
 for i,id in {48474313,1029025,1073690,1028606} do item("Old"..i,id) end -- thrown out of the box: Roblox's own old hats
 for i,id in {113717396025516,76479271580913} do item("New"..i,id) end -- the ending: Frostfall Valkyrie, Stormbreak Horns
 -- presents: Roblox's own gifts, never the ones of the map. Gift falls into his hands, Gift2 is the pedestal, the others take the place of the map's
 local GIFT={136172718,99850499,1237428,6203087,67316216,1459048} local function box_(i) local x=IS:LoadAsset(GIFT[i]) local h=x:FindFirstChild("Handle",true) for _,v in h:GetDescendants() do if not v:IsA("SpecialMesh") then v:Destroy() end end h.Anchored=true h.CanCollide=false local q=Instance.new("Model") h.Parent=q h.CFrame=C() q.WorldPivot=C(0,-h.Size.Y/2,0) q:PivotTo(C()) x:Destroy() return q end
 for i=1,2 do local q=box_(i) q.Name=i==1 and "Gift" or "Gift2" q.Parent=set end
 local kind={} for i=1,#GIFT do kind[i]=box_(i) end local old={} for _,v in map:GetDescendants() do if v.Name=="Present" and v:IsA("Model") then table.insert(old,v) end end
 for i,v in old do local b,z=v:GetBoundingBox() local n=(i*7)%#GIFT+1 local q=kind[n]:Clone() local w=q:GetExtentsSize() q:ScaleTo(.92*math.max(z.X,z.Z)/math.max(w.X,w.Z)) q:PivotTo(C(b.Position-V(0,z.Y/2,0))*A(0,(i%5-2)*.22,0)) q.Name="Present" q.Parent=v.Parent v:Destroy() end
 -- props made by people, never home-made: a cardboard box (KnightStudio 249271009), a paper sign (F1R3CPU Studio 14425476166), a clipboard (casual_developer 2524042766), Roblox's own Snowball gear (19328185)
 local function prop(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end for _,d in x:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end x.Name=name return x end
 local box=prop(249271009,"Open") do local c,z=box:GetBoundingBox() box.WorldPivot=C(c.Position) box:PivotTo(C()) local f=.85*6/math.max(z.X,z.Y,z.Z) box:ScaleTo(f)
  -- the flap on his side hangs down, outside the box; the floor of the box goes to y=0
  local lo_,back,wall=1e9,nil,nil for _,p in box:GetDescendants() do if p:IsA("BasePart") then local e=p.CFrame lo_=math.min(lo_,p.Position.Y-(math.abs(e.RightVector.Y)*p.Size.X+math.abs(e.UpVector.Y)*p.Size.Y+math.abs(e.LookVector.Y)*p.Size.Z)/2) if p.Size.Y<p.Size.X*.7 and p.Size.Y>.5 and (not back or p.Position.Z<back.Position.Z) then back=p end if p.Size.Y>p.Size.X*.8 and (not wall or p.Position.Z<wall.Position.Z) then wall=p end end end
  back.CFrame=C(wall.Position+V(0,wall.Size.Y/2-back.Size.Y/2,-back.Size.Z-.01)) box.WorldPivot=C(wall.Position.X,lo_,wall.Position.Z+wall.Size.X/2) box:PivotTo(C()) box.Parent=set end
 local clip=prop(2524042766,"Clip") for _,p in clip:GetDescendants() do if p:IsA("BasePart") and p.Color==Color3.fromHex("1b2a35") then p:Destroy() end end do local c,z=clip:GetBoundingBox() clip.WorldPivot=C(c.Position-V(0,z.Y/2,0)) clip:PivotTo(C()) clip:ScaleTo(4.3/z.X) for _,p in clip:GetDescendants() do if p:IsA("BasePart") then p.Size*=V(1,.35,1) p.Position*=V(1,.35,1) end end clip.Parent=set end
 do local x=IS:LoadAsset(19328185) local h=x:FindFirstChild("Handle",true) for _,v in h:GetDescendants() do if v:IsA("JointInstance") or v:IsA("LuaSourceContainer") or v:IsA("Sound") then v:Destroy() end end h.Name="Ball" h.Anchored=true h.CanCollide=false local q=Instance.new("Model") h.Parent=q q:ScaleTo(.5) h.Parent=set q:Destroy() x:Destroy() end
 -- two old R6 players: the joints become data, the official animations move them
 for name,c in {Noob={"F5CD30","0D69AC","A4BD47"},Rival={"EAB892","1B2A35","635F62"}} do local e=Instance.new("HumanoidDescription")
  e.HeadColor=Color3.fromHex(c[1]) e.LeftArmColor=e.HeadColor e.RightArmColor=e.HeadColor e.TorsoColor=Color3.fromHex(c[2]) e.LeftLegColor=Color3.fromHex(c[3]) e.RightLegColor=e.LeftLegColor
  local r=game.Players:CreateHumanoidModelFromDescriptionAsync(e,Enum.HumanoidRigType.R6) r.Name=name r.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None r.Humanoid.EvaluateStateMachine=false
  local js=Instance.new("Folder",r) js.Name="Joints" for _,v in r:GetDescendants() do if v:IsA("Motor6D") then local x=Instance.new("Folder",js) x.Name=v.Name x:SetAttribute("A",v.Part0.Name) x:SetAttribute("B",v.Part1.Name) x:SetAttribute("C0",v.C0.Rotation+v.C0.Position*S) x:SetAttribute("C1",v.C1.Rotation+v.C1.Position*S) end end
  for _,v in r:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false if v.Name:find("Arm") or v.Name:find("Leg") then v.Size*=.985 end elseif v:IsA("JointInstance") or v:IsA("BaseScript") then v:Destroy() end end r.Parent=set end
 -- the same two players in R15, for the fight: they bend at the waist, the elbows and the knees
 for name,c in {Noob15={"F5CD30","0D69AC","A4BD47"},Rival15={"EAB892","1B2A35","635F62"}} do local e=Instance.new("HumanoidDescription") e.HeadColor=Color3.fromHex(c[1]) e.LeftArmColor=e.HeadColor e.RightArmColor=e.HeadColor e.TorsoColor=Color3.fromHex(c[2]) e.LeftLegColor=Color3.fromHex(c[3]) e.RightLegColor=e.LeftLegColor
  local r=game.Players:CreateHumanoidModelFromDescriptionAsync(e,Enum.HumanoidRigType.R15) still(r) r.Name=name r.Parent=set for _,n_ in {"LeftLowerLeg","RightLowerLeg","LeftLowerArm","RightLowerArm","LowerTorso"} do r[n_].Size*=V(.985,1,.985) end end
 local an=Instance.new("Folder",set) an.Name="Anims" for n,id in {idle=180435571,run=180426354,jump=125750702,fall=180436148,toolnone=182393478,slash=129967390,sit=178130996,wave=128777973,climb=180436334,left=74894663,over=74897796,right=74813494,freeze=86504773,run15=913376220,walk15=913402848} do local q=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id):Clone() q.Name=n q.Parent=an end
 do local q=set.Pal2:Clone() q.Name="PalFis" for _,d in q:GetDescendants() do d:Destroy() end if q:IsA("MeshPart") then q.CollisionFidelity=Enum.CollisionFidelity.Default end q.Parent=set end
 -- the fight behind him: Roblox's own ice gears (Ice Breaker 87361662, Freezing Elf's Ice Sword 1213388821) with the block, the cold air and the sparkles of their own scripts
 for name,id in {IceBreaker=87361662,IceSword=1213388821} do local x=IS:LoadAsset(id) local tool=x:FindFirstChildWhichIsA("Tool",true) local h=tool.Handle:Clone() for _,v in h:GetDescendants() do if not v:IsA("SpecialMesh") then v:Destroy() end end
  local g=tool.Grip h:SetAttribute("Grip",g.Rotation+g.Position*S) h.Name=name h.Anchored=true h.CanCollide=false h.Parent=set
  if id==87361662 then local puff,cold,sp=tool.Server.Freeze.Puff,tool.Server.Puff,tool.Server.Freeze.FrostSparkles
   local ice=Instance.new("Part") ice.Name="Ice" ice.Anchored=true ice.CanCollide=false ice.Size=V(4.2,4,6.3) ice.Transparency=.4 local me=Instance.new("SpecialMesh",ice) me.MeshId="rbxassetid://66876751" me.TextureId="rbxassetid://66876766" ice.Parent=set
   local e=puff:Clone() e.Name="Puff" e.Enabled=false e.Parent=ice e=sp:Clone() e.Name="Sparkles" e.Enabled=false e.Parent=ice
   for _,n_ in {"ColdN","ColdR"} do e=cold:Clone() e.Name=n_ e.Enabled=false e.Parent=set end
   for i=1,8 do local b=Instance.new("Part") b.Name="Shard"..i b.Anchored=true b.CanCollide=false local q=Random.new(i) b.Size=V(q:NextNumber(.8,1.9),q:NextNumber(.8,1.9),q:NextNumber(.8,1.9)) b.Transparency=.3 b.Material=Enum.Material.Glass b.TopSurface=0 b.BottomSurface=0 b.Color=i%3==1 and Color3.fromRGB(170,255,255) or Color3.fromRGB(0,170,255) b.Parent=set end end x:Destroy() end
 set.WorldPivot=C() set:ScaleTo(S)
 -- the sign: its paper is written by actor.luau
 local tag=prop(14425476166,"x"):FindFirstChildWhichIsA("MeshPart",true) tag.Name="Tag" tag.Size*=2.1*S/tag.Size.X tag.Parent=set
 local pp=Instance.new("Part") pp.Name="Paper" pp.Anchored=true pp.CanCollide=false pp.CastShadow=false pp.Transparency=1 pp.Size=V(1.56,.86,.01)*S pp.Parent=set
 local u=Instance.new("SurfaceGui",pp) u.Face=Enum.NormalId.Back u.CanvasSize=Vector2.new(468,258) u.LightInfluence=1 local l=Instance.new("TextLabel",u) l.Name="T" l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.BuilderSansExtraBold l.TextScaled=true
 for _,v in L:GetChildren() do if v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("SunRaysEffect") then v:Destroy() elseif v:IsA("PostEffect") then v.Enabled=false end end
 local sky=Instance.new("Sky") -- "Classic Skybox No. 1: Broken Sky" by Gamefreak1109, 64668371: the maker of the skies of Sale Place
 for f,i in {Bk=1010388,Dn=1010389,Ft=1010386,Lf=1010387,Rt=1010385,Up=1010390} do sky["Skybox"..f]="rbxassetid://"..i end sky.SunAngularSize=0 sky.MoonAngularSize=0 sky.Parent=L
 L.FogEnd=1e6 L.ClockTime=10 L.GeographicLatitude=60
 for _,x in {set,map} do x.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end workspace.StreamingEnabled=false game.Players.CharacterAutoLoads=false
 return `pal {set.Pal.Size} emitter {set.Pal:FindFirstChildWhichIsA("ParticleEmitter",true).Size} noob {set.Noob.Torso.Size}`
end
