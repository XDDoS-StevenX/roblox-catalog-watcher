-- More people and props for "El helado de mi papa" (helado.luau), added to the set of set.luau. Nothing modelled by us:
-- cone that drips 17512352180 (mrkrabz2020); cart 123619825578669, refrigerator 100466835805942 and cooler 85134989899874 (cube3D); ice bag 337034730 (thetechlover0010); lamp 5722359085 (daholdguy).
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local set=workspace.Take
 for _,n in {"Papa","Tio","Hela","Cart","Fridge","FDoor","Cooler","Lid","IceBag","Cone","Cube","Lamp"} do local x=set:FindFirstChild(n) if x then x:Destroy() end end
 local function clean(M) for _,d in M:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ClickDetector") or d:IsA("JointInstance") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.TopSurface=Enum.SurfaceType.Smooth d.BottomSurface=Enum.SurfaceType.Smooth end end return M end
 local function free(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end x.Name=name return clean(x) end
 local function actor(name,o) local d=Instance.new("HumanoidDescription") d.HairAccessory=o.hair or "" d.HatAccessory=o.hat or "" d.FaceAccessory=o.face or "" if o.shirt then d.Shirt=o.shirt end if o.pants then d.Pants=o.pants end if o.tee then d.GraphicTShirt=o.tee end
  if o.body then d.Torso,d.RightArm,d.LeftArm,d.LeftLeg,d.RightLeg=table.unpack(o.body) end
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
  for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,a in m:GetChildren() do if a:IsA("Accessory") then a.Name=a.Handle:FindFirstChild("HatAttachment") and "Hat" or a.Handle:FindFirstChild("HairAttachment") and "Hair" or "Face" end end
  for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
  local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None m.Humanoid.EvaluateStateMachine=false
  for _,q in o.color or {} do for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Name:find(q[1]) then p.Color=Color3.fromHex(q[2]) end end end
  m.Name=name m.Parent=set m:ScaleTo(1) m.WorldPivot=C() m:ScaleTo(S) return m end
 local all=function(skin,more) local t={{".",skin}} for _,q in more or {} do table.insert(t,q) end return t end
 -- two brothers: the same hair and the same skin. The ice cream man wears Roblox's Ice Cream with Rainbow Sprinkles
 actor("Papa",{hair="376548738",shirt=382538295,pants=382537569,color=all("bdb5a9")})
 actor("Tio",{hair="376548738",face="158066137",shirt=144076436,pants=129458426,color=all("bdb5a9")})
 actor("Hela",{hat="78033458",color=all("cc8e69",{{"Torso","f6f3ec"},{"UpperArm","f6f3ec"},{"LowerArm","f6f3ec"},{"Leg","e58fa9"},{"Foot","ffffff"}})})
 local function prop(id,name,k,turn) local q=free(id,name) local c,z=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(c.Position-V(0,z.Y/2,0)) q:PivotTo(C()) if turn then q.WorldPivot=turn end q:ScaleTo(k*S) q.Parent=set return q end
 prop(123619825578669,"Cart",1.0)
 local f=prop(100466835805942,"Fridge",1) local o={} local body for _,p in f:GetDescendants() do if p:IsA("BasePart") and p.Parent.Name=="Body" and p.Size.Y>5.9*S then body=p end end
 local base=f:GetPivot() local bb,bz=f:GetBoundingBox() local mid=bb.Position -- the model looks to -Z
 local door=Instance.new("Model") door.Name="FDoor" for _,p in f:GetDescendants() do if p.Name=="FreezerDoor" and not p:IsA("BasePart") then for _,q in p:GetDescendants() do if q:IsA("BasePart") then table.insert(o,q) end end end end for _,q in o do q.Parent=door end
 local cut=Instance.new("Part") cut.Anchored=true cut.Size=V(2.7,1.62,2.2)*S cut.CFrame=C(mid+V(0,2.15,-.25)*S) cut.Color=Color3.fromHex("eef4f8") cut.Material=Enum.Material.SmoothPlastic cut.Parent=workspace
 local ok,hollow=pcall(function() return body:SubtractAsync({cut}) end) if ok then hollow.Name="Hollow" hollow.Anchored=true hollow.CanCollide=false hollow.UsePartColor=false hollow.Parent=body.Parent body:Destroy() end cut:Destroy() -- the same fridge, with room inside its freezer
 f.WorldPivot=C(mid-V(0,bz.Y/2,0)) door.WorldPivot=C(mid+V(1.6*S,2.15*S,-1.18*S)) door.Parent=set f:ScaleTo(f:GetScale()*.88) local off=V(1.6,2.15+3.195,-1.18)*.88*S door:ScaleTo(.88) f:PivotTo(C()) door:PivotTo(C(off)) door:SetAttribute("hinge",off)
 local c=prop(85134989899874,"Cooler",1) local lid=Instance.new("Model") lid.Name="Lid" local lp for _,p in c:GetDescendants() do if p:IsA("BasePart") and p.Name=="lid_geom" then lp=p end end lp.Parent=lid lid.WorldPivot=C(lp.Position+V(0,-lp.Size.Y/2,lp.Size.Z/2)) lid:SetAttribute("hinge",lid.WorldPivot.Position) lid.Parent=set
 -- the same cooler, hollow: cut by the server when Play starts, because a cut mesh is not kept with the place
 do local old=game.ServerScriptService:FindFirstChild("CoolerCut") if old then old:Destroy() end local q=Instance.new("Script") q.Name="CoolerCut" q.Source=[[local b=workspace:WaitForChild("Take"):WaitForChild("Cooler"):FindFirstChild("body_geom",true) local cut=Instance.new("Part") cut.Anchored=true cut.Size=Vector3.new(2.35,1.5,1.35)*3 cut.CFrame=b.CFrame*CFrame.new(0,b.Size.Y/2-1.2,0) cut.Parent=workspace local q=b:SubtractAsync({cut}) cut:Destroy() q.Name="CoolerHollow" q.Anchored=true q.CanCollide=false q.PivotOffset=b.PivotOffset q.Parent=game.ReplicatedStorage]] q.Parent=game.ServerScriptService end
 prop(337034730,"IceBag",.52) prop(17512352180,"Cone",1.15) prop(5722359085,"Lamp",.3)
 for _,p in set.IceBag:GetDescendants() do if p:IsA("BasePart") and p.Material==Enum.Material.Ice then local q=p:Clone() q.Name="Cube" q.Size=V(.34,.34,.34)*S q.CFrame=C(0,-900,0) q.Parent=set break end end
 local r={tostring(ok).." "..(ok and "" or tostring(hollow))} for _,n in {"Papa","Tio","Hela","Cart","Fridge","FDoor","Cooler","Lid","IceBag","Cone","Cube","Lamp"} do local x=set:FindFirstChild(n) table.insert(r,n.." "..(x and tostring((x:IsA("Model") and x:GetExtentsSize() or x.Size)/S) or "MISSING")) end return table.concat(r,"\n")
end
