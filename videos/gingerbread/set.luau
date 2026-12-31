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
 -- one present of the map, without its ball, as a model called Gift
 local one for _,v in map:GetDescendants() do if v.Name=="Present" and v:IsA("Model") then one=v:Clone() break end end one:ScaleTo(1) one.Name="Gift" local b=one:GetBoundingBox() one.WorldPivot=C(b.Position-V(0,2.1,0)) one:PivotTo(C()) one.Parent=set
 local two=one:Clone() two.Name="Gift2" two.Parent=set for _,p in two:GetDescendants() do if p:IsA("BasePart") and p.Shape==Enum.PartType.Ball then p:Destroy() end end
 -- the same present, open: he digs in it
 local box=Instance.new("Model") box.Name="Open" local function brick(x,y,z,w,h,d,col) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.Material=Enum.Material.Plastic p.BrickColor=BrickColor.new(col) p.TopSurface=0 p.BottomSurface=0 p.Size=V(w,h,d) p.CFrame=C(x,y,z) p.Parent=box return p end
 brick(0,.12,0,3.3,.22,2.1,"Bright red") for _,s in {1,-1} do brick(0,1.2,s*1.1,3.6,2.4,.24,"Bright red") brick(s*1.68,1.21,0,.24,2.38,1.96,"Bright red") brick(s*1.86,1.2,0,.12,2.44,.7,"Dark green") end
 brick(0,1.2,1.28,.8,2.46,.12,"Dark green") brick(0,.62,1.27,3.66,.3,.1,"Dark green")
 local lid=Instance.new("Model",box) lid.Name="Lid" for _,q in {{0,0,0,3.9,.5,2.7,"Bright red"},{0,.02,0,.8,.56,2.78,"Dark green"},{0,.03,0,3.98,.55,.7,"Dark green"}} do brick(table.unpack(q)).Parent=lid end local ball=brick(0,.65,0,.9,.9,.9,"Bright yellow") ball.Shape=Enum.PartType.Ball ball.Parent=lid
 lid.WorldPivot=C() box.WorldPivot=C() lid:PivotTo(C(-3.1,.27,.4)*A(0,.35,0)) box.Parent=set
 -- two old R6 players: the joints become data, the official animations move them
 for name,c in {Noob={"F5CD30","0D69AC","A4BD47"},Rival={"EAB892","1B2A35","635F62"}} do local e=Instance.new("HumanoidDescription")
  e.HeadColor=Color3.fromHex(c[1]) e.LeftArmColor=e.HeadColor e.RightArmColor=e.HeadColor e.TorsoColor=Color3.fromHex(c[2]) e.LeftLegColor=Color3.fromHex(c[3]) e.RightLegColor=e.LeftLegColor
  local r=game.Players:CreateHumanoidModelFromDescriptionAsync(e,Enum.HumanoidRigType.R6) r.Name=name r.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None r.Humanoid.EvaluateStateMachine=false
  local js=Instance.new("Folder",r) js.Name="Joints" for _,v in r:GetDescendants() do if v:IsA("Motor6D") then local x=Instance.new("Folder",js) x.Name=v.Name x:SetAttribute("A",v.Part0.Name) x:SetAttribute("B",v.Part1.Name) x:SetAttribute("C0",v.C0.Rotation+v.C0.Position*S) x:SetAttribute("C1",v.C1.Rotation+v.C1.Position*S) end end
  for _,v in r:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false if v.Name:find("Arm") or v.Name:find("Leg") then v.Size*=.985 end elseif v:IsA("JointInstance") or v:IsA("BaseScript") then v:Destroy() end end r.Parent=set end
 local an=Instance.new("Folder",set) an.Name="Anims" for n,id in {idle=180435571,run=180426354,jump=125750702,fall=180436148,toolnone=182393478,slash=129967390,sit=178130996,wave=128777973} do local q=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id) q.Name=n q.Parent=an end
 set.WorldPivot=C() set:ScaleTo(S)
 -- the green sign: its text is changed by actor.luau
 local tag=Instance.new("Part") tag.Name="Tag" tag.Anchored=true tag.CanCollide=false tag.Size=V(2.5,.78,.14)*S tag.Color=Color3.fromHex("0c8a3e") tag.Material=Enum.Material.SmoothPlastic tag.Parent=set
 for _,f in {"Back","Front"} do local u=Instance.new("SurfaceGui",tag) u.Name=f u.Face=Enum.NormalId[f] u.CanvasSize=Vector2.new(400,125) u.LightInfluence=.2 local l=Instance.new("TextLabel",u) l.Name="T" l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.BuilderSansExtraBold l.TextScaled=true l.TextColor3=Color3.new(1,1,1) end
 for _,v in L:GetChildren() do if v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("SunRaysEffect") then v:Destroy() elseif v:IsA("PostEffect") then v.Enabled=false end end
 local sky=Instance.new("Sky") for _,f in {"Bk","Dn","Ft","Lf","Rt","Up"} do sky["Skybox"..f]="rbxasset://textures/sky/sky512_"..f:lower()..".tex" end sky.SunAngularSize=0 sky.MoonAngularSize=0 sky.Parent=L
 L.FogEnd=1e6 L.ClockTime=10 L.GeographicLatitude=60
 for _,x in {set,map} do x.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end workspace.StreamingEnabled=false game.Players.CharacterAutoLoads=false
 return `pal {set.Pal.Size} emitter {set.Pal:FindFirstChildWhichIsA("ParticleEmitter",true).Size} noob {set.Noob.Torso.Size}`
end
