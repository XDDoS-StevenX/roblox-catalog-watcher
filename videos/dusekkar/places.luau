-- The two places of the video, made by people and free in the Creator Store (scripts removed): the office is "Roblox office HQ"
-- by saber_axeline (120038727746226) and the game is "Classic Maps -- Crossroads", Roblox's own map (141621194).
-- Needs workspace.Take (set.luau). Everything x3; the office's counter takes the place of the desk.
return function()
 local set=workspace.Take local C,V=CFrame.new,Vector3.new
 for _,v in set.Decor:GetChildren() do if v.Name~="Lamp" then v:Destroy() end end
 local function get(name,id)
  local old=workspace:FindFirstChild(name) if old then old:Destroy() end
  local m=Instance.new("Model") m.Name=name
  for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=m end
  for _,d in m:GetDescendants() do if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false end end
  local b,s=m:GetBoundingBox() m.WorldPivot=C(b.Position-V(0,s.Y/2,0)) return m,s end
 local hq=get("HQ3",120038727746226) hq.WorldPivot=C(hq.WorldPivot.Position)
 hq:PivotTo(C(0,0,0)) hq.Parent=workspace
 -- counter: the two marble tops
 local tops={} for _,p in hq:GetDescendants() do if p:IsA("BasePart") and p.Material==Enum.Material.Marble and p.Parent.Name=="Table" and p.Size.X>10 then table.insert(tops,p) end end
 local c=(tops[1].Position+tops[2].Position)/2 local top=tops[1].Position.Y+tops[1].Size.Y/2
 -- the figure with the plate that stands on the carpet
 for _,p in hq:GetDescendants() do if p:IsA("BasePart") and p.Parent and p.Name~="Part" or p:IsA("Humanoid") then local r=p:IsA("Humanoid") and p.Parent if r then r:Destroy() end end end
 hq.WorldPivot=C(c.X,top-2.585,c.Z-1.45) hq:ScaleTo(3) hq:PivotTo(C(0,1050,0))
 -- the two halves of the counter touch
 table.sort(tops,function(a,b) return a.Position.X<b.Position.X end)
 local gap=(tops[2].Position.X-tops[2].Size.X/2)-(tops[1].Position.X+tops[1].Size.X/2)
 for _,p in tops[2].Parent:GetDescendants() do if p:IsA("BasePart") then p.CFrame-=V(gap,0,0) end end
 -- the crossing of the two paths, turned so that the green hill stays behind the actors
 local cr=get("Cross",141621194) cr:PivotTo(C(0,0,0)) cr:ScaleTo(3) cr.Parent=workspace
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={cr} rp.RespectCanCollide=false
 local ground=workspace:Raycast(V(-10,60,8),V(0,-80,0),rp)
 cr.WorldPivot=CFrame.lookAt(ground.Position,ground.Position+V(.8,0,-.6)) cr:PivotTo(C(4000,1050,0))
 return `gap {gap} ground {ground.Position} {ground.Instance.Name}`
end
