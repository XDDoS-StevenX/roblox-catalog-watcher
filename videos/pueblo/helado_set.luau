-- More people and props for "El helado de mi papa" (helado.luau), added to the set of set.luau. Nothing modelled by us:
-- cone that drips 17512352180 (mrkrabz2020); ice cream cart 8811941613 (NeedyBrat), retro fridge 6132127449 (Glowziing), cooler 83084738905628 (Northkubb); ice bag 337034730 (thetechlover0010); lamp 5722359085 (daholdguy).
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local set=workspace.Take
 for _,n in {"Papa","Tio","Hela","Cart","Fridge","FDoor","Cooler","Lid","IceBag","Cone","Cube","Lamp","Glass"} do local x=set:FindFirstChild(n) if x then x:Destroy() end end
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
 local function prop(id,name,k,turn) local q=free(id,name) if turn==0 then q:PivotTo(C()) turn=nil end local c,z=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(c.Position-V(0,z.Y/2,0)) q:PivotTo(C()) if turn then q.WorldPivot=turn end q:ScaleTo(k*S) q.Parent=set return q end
 do local old=game.ServerScriptService:FindFirstChild("CoolerCut") if old then old:Destroy() end end
 prop(8811941613,"Cart",1,0)
 do local q=set.Cart local _,z=q:GetBoundingBox() q:ScaleTo(q:GetScale()*6.1*S/z.Y) end
 -- the fridge: upper door on its own, hinge and handle changed sides. It looks to -Z and is hollow
 local f=free(6132127449,"Fridge") f:PivotTo(C()) local lo_,hi_=math.huge,-math.huge local liner for _,p in f:GetDescendants() do if p:IsA("MeshPart") then lo_=math.min(lo_,p.Position.Y-p.Size.Y/2) hi_=math.max(hi_,p.Position.Y+p.Size.Y/2) if p.Name=="fridge green back" then liner=p end end end
 local u=(hi_-lo_)/10.822 -- its size against the one it was measured at
 local mid=liner.Position-V(.0507,-.0055,.7717)*u local door=Instance.new("Model") door.Name="FDoor" local list={} for _,p in f:GetDescendants() do if p:IsA("BasePart") then table.insert(list,p) end end
 for _,p in list do if p.Name=="PrimaryHinge" then p:Destroy() else local r=(p.Position-mid)/u if math.abs(r.X)>2 then p.CFrame+=V(-2*r.X+.1,0,0)*u end if r.Y>.3 and r.Z<-1 then p.Parent=door end end end
 local k=.573*S/u f.PrimaryPart=nil f.WorldPivot=C(mid+V(.05,-5.41,.71)*u) door.WorldPivot=C(mid+V(2.95,3,-1.61)*u) f:ScaleTo(k) door:ScaleTo(k) f:PivotTo(C()) local off=V(2.9,8.41,-2.32)*.573*S door:PivotTo(C(off)) door:SetAttribute("hinge",off) f.Parent=set door.Parent=set
 -- the cooler: what it had inside is taken out, the lid is closed and hinged
 local c=free(83084738905628,"Cooler") c:PivotTo(C()) local lid=Instance.new("Model") lid.Name="Lid" local body,lp for _,p in c:GetDescendants() do if p:IsA("BasePart") then local r=p.Size/p.Size.X if p:IsA("MeshPart") and p.Name=="MeshPart" and math.abs(r.Y-.1095)<.01 then lp=p elseif p:IsA("MeshPart") and p.Name=="MeshPart" and math.abs(r.Y-.6093)<.01 then body=p end end end
 for _,p in c:GetDescendants() do if p:IsA("BasePart") and p~=lp and p~=body and math.abs(p.Size.X/body.Size.X-.9391)>.01 then p:Destroy() end end
 local w=body.Size.X/8.0414 local H=C(body.Position+V(0,2.3894,2.1087)*w) local open_=lp.CFrame.Rotation lid.WorldPivot=H*open_ lp.Parent=lid lid:PivotTo(H) lid.WorldPivot=H
 c.PrimaryPart=nil c.WorldPivot=C(body.Position-V(0,2.45,0)*w) local kk=.373*S/w c:ScaleTo(kk) lid:ScaleTo(kk) c:PivotTo(C()) local lh=V(0,4.8394,2.1087)*.373*S lid:PivotTo(C(lh)) lid:SetAttribute("hinge",lh) c.Parent=set lid.Parent=set
 prop(337034730,"IceBag",.52) prop(17512352180,"Cone",1.15) prop(5722359085,"Lamp",.3) local gl=prop(14050813747,"Glass",1,0) gl:ScaleTo(gl:GetScale()*.68*S/gl:GetExtentsSize().Y) for _,p in gl:GetDescendants() do if p:IsA("BasePart") then if p.Transparency>.95 then for _,k in p:GetChildren() do k.Parent=gl end p:Destroy() else p.Material=Enum.Material.SmoothPlastic p.Color=Color3.fromHex("dff3fb") p.Reflectance=.06 p.Transparency=p.Name=="HalfCapsule" and .25 or .62 end end end
 for _,p in set.IceBag:GetDescendants() do if p:IsA("BasePart") and p.Material==Enum.Material.Ice then local q=p:Clone() q.Name="Cube" q.Size=V(.34,.34,.34)*S q.CFrame=C(0,-900,0) q.Parent=set break end end
 local r={"ok".." "} for _,n in {"Papa","Tio","Hela","Cart","Fridge","FDoor","Cooler","Lid","IceBag","Cone","Cube","Lamp","Glass"} do local x=set:FindFirstChild(n) table.insert(r,n.." "..(x and tostring((x:IsA("Model") and x:GetExtentsSize() or x.Size)/S) or "MISSING")) end return table.concat(r,"\n")
end
