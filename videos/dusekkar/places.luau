-- The two classic places of the video, original maps kept in the Creator Store (scripts removed): the host stands in front of
-- "Classic Maps -- Happy Home In Robloxia" (141621248) and the game is "Classic Maps -- Crossroads" (141621194).
-- Needs workspace.Take (set.luau). Everything x3. The counter is made of the same plastic bricks as the house. Old cloudy sky.
return function()
 local set=workspace.Take local C,V=CFrame.new,Vector3.new local S=3
 for _,v in set.Decor:GetChildren() do if v.Name~="Lamp" then v:Destroy() end end
 local function get(name,id)
  local old=workspace:FindFirstChild(name) if old then old:Destroy() end
  local m=Instance.new("Model") m.Name=name
  for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=m end
  for _,d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end
  local b,s=m:GetBoundingBox() m.WorldPivot=C(b.Position-V(0,s.Y/2,0)) return m,s end
 -- the red-roofed house, 113 studs behind the host
 local home=get("Home",141621248) home:PivotTo(C(0,0,0)) home.WorldPivot=C(4,.4,105) home:ScaleTo(S) home:PivotTo(C(0,1050,0)) home.Parent=workspace
 -- counter: three rows of red bricks and a grey slab. Its back edge (z = .92) stays in front of the host
 local bar=Instance.new("Model") bar.Name="Bar"
 local function brick(x,y,z,w,h,d,col) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.Material=Enum.Material.Plastic p.BrickColor=BrickColor.new(col) p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
  p.Size=V(w,h,d)*S p.CFrame=C(0,1050,0)*C(V(x,y,z)*S) p.Parent=bar return p end
 brick(0,2.4,2.16,18,.37,2.48,"Dark stone grey")
 for r=0,2 do for i=-5,5 do brick(i*2+(r%2),.37+.74*r,2.1,1.975,.72,2.1,"Bright red") end end
 brick(0,1.1,2.05,17.9,2.2,2.09,"Black") bar.Parent=workspace
 -- the crossing of the two paths, turned so that the green hill stays behind the actors
 local cr=get("Cross",141621194) cr:PivotTo(C(0,0,0)) cr:ScaleTo(S) cr.Parent=workspace
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={cr} rp.RespectCanCollide=false
 local ground=workspace:Raycast(V(-10,60,8),V(0,-80,0),rp)
 cr.WorldPivot=CFrame.lookAt(ground.Position,ground.Position+V(.8,0,-.6)) cr:PivotTo(C(8000,1050,0))
 local L=game:GetService("Lighting")
 for _,v in L:GetChildren() do if v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("SunRaysEffect") or v.Name=="DepthOfField" then v:Destroy() end end
 local sky=Instance.new("Sky") for _,f in {"Bk","Dn","Ft","Lf","Rt","Up"} do sky["Skybox"..f]="rbxasset://textures/sky/sky512_"..f:lower()..".tex" end
 sky.SunAngularSize=0 sky.MoonAngularSize=0 sky.Parent=L
 L.FogEnd=1e6 L.ClockTime=14.5 L.GeographicLatitude=60 -- the sun is behind the camera, on the left
 for _,n in {"Try1","Try2","Try3","HQ3"} do local x=workspace:FindFirstChild(n) if x then x:Destroy() end end
 for _,x in {set,home,bar,cr} do x.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end
 workspace.StreamingEnabled=false game.Players.CharacterAutoLoads=false
 return `ground {ground.Position} {ground.Instance.Name}`
end
