-- People and props of the jump-and-kick test (salto.luau), added to the set of set.luau and helado_set.luau. Run in Edit, in movimiento-prueba.rbxl. Nothing modelled by us:
-- ice cream man: "ice cream man" shirt 102392739735467 and trousers 72928850897242 (Miwa ko!), hat 78033458. bench 23153972 (Roblox). Shoebox 3020690457 (nvkri), without its logo. Girl: Black Ponytail 3.0 62241601 (Roblox), Black Belt 123589530225962 (DAYMENSION), white gi kimono 120029158258663 (spiketrap), Y-Form Dobok Leg 139092954162427 (ROBLOX TAEKWONDO ASSOCIATION). Leo2: Leo's own clothes, ROBLOX U Beanie 173784332 + Normal Boy Hair 13477818 (Roblox): nothing over his face
return function()
 local C,V=CFrame.new,Vector3.new local S=3 local set=workspace.Take for _,n in {"Nina","Leo2","Hela2","Bench","Box"} do local x=set:FindFirstChild(n) if x then x:Destroy() end end
 local function free(id,name) local x=Instance.new("Model") for _,o in game:GetObjects("rbxassetid://"..id) do o.Parent=x end x.Name=name
  for _,d in x:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ClickDetector") or d:IsA("JointInstance") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true d.CanCollide=false d.TopSurface=Enum.SurfaceType.Smooth d.BottomSurface=Enum.SurfaceType.Smooth end end return x end
 local function actor(name,o) local d=Instance.new("HumanoidDescription") d.HairAccessory=o.hair or "" d.HatAccessory=o.hat or "" d.WaistAccessory=o.waist or "" if o.shirt then d.Shirt=o.shirt end if o.pants then d.Pants=o.pants end
  local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
  for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
  for _,a in m:GetChildren() do if a:IsA("Accessory") then local t for _,z in a.Handle:GetChildren() do if z:IsA("Attachment") then t=z end end
    if t.Name:find("Waist") then local h=a.Handle:Clone() local on,at for _,b in m:GetChildren() do if b:IsA("BasePart") and b:FindFirstChild(t.Name) then on,at=b,b[t.Name] end end h.Name="Belt" h:SetAttribute("on",on.Name) h:SetAttribute("off",at.CFrame*t.CFrame:Inverse()) h.Parent=m a:Destroy()
    else a.Name=t.Name=="HatAttachment" and "Hat" or "Hair" end end end
  for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end local bc=m:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
  m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None m.Humanoid.EvaluateStateMachine=false
  for _,q in o.color do for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Name~="Belt" and p.Name:find(q[1]) then p.Color=Color3.fromHex(q[2]) end end end
  m.Name=name m.Parent=set m:ScaleTo(1) m.WorldPivot=C() m:ScaleTo(S*(o.k or 1)) local b=m:FindFirstChild("Belt") if b then local off=b:GetAttribute("off") b:SetAttribute("off",off.Rotation+off.Position*S*(o.k or 1)) end return m end
 actor("Nina",{hair="62241601",waist="123589530225962",shirt=120029158258663,pants=139092954162427,k=.8,color={{".","eab892"}}})
 actor("Hela2",{hat="78033458",shirt=102392739735467,pants=72928850897242,color={{".","cc8e69"}}}) -- never a body of plain colours (Steven, 1 Jan 2027)
 actor("Leo2",{hair="13477818",hat="173784332",shirt=1451301802,pants=129458426,color={{".","7c5c46"}}}) do local h=set.Leo2.Hair.Handle h.Size*=V(.95,.9,.84) for _,a in h:GetChildren() do if a:IsA("Attachment") then a.Position+=V(0,.22,0) end end end -- the hair stays under the hat
 local function prop(id,name,long) local q=free(id,name) local c,z=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(c.Position-V(0,z.Y/2,0))*c.Rotation q:PivotTo(C()) q:ScaleTo(q:GetScale()*long*S/math.max(z.X,z.Z)) q.Parent=set return q end
 prop(23153972,"Bench",3.9)
 do local q=free(3020690457,"Box") for _,p in q:GetDescendants() do if p:IsA("BasePart") and p.Size.X<1.5 then p:Destroy() end end local tmp=Instance.new("Model") for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.Parent=tmp end end tmp.Name="Box" local c,z=tmp:GetBoundingBox() tmp.WorldPivot=c tmp:PivotTo(C()) tmp:ScaleTo(1.35*S/math.max(z.X,z.Z)) tmp.Parent=set end -- its middle is the pivot
 local r={} for _,n in {"Nina","Leo2","Hela2","Bench","Box"} do local x=set:FindFirstChild(n) table.insert(r,n.." "..(x and tostring(x:GetExtentsSize()/S) or "-")) end return table.concat(r,"\n") end
