-- People and props for "El hueco de la foto" (hueco.luau), added to the set of set.luau. Run in Edit. Nothing modelled by us:
-- camera on a tripod 10708741412 (DOCTORBLU3); cat 13124252650 (LittleEly); school bus 1972763122 (JuriaanT); burger 10801681515 (Guest_I48o); hanging lamp 9521141955 (Jayking0506), the black one of three;
-- dinner table 56937577 (legoboy23), without its plates; spaghetti 130324987 (Searchlites); bench 23153972 (Roblox); shoebox 3020690457 (nvkri), without its logo, made hollow; karate belt 123589530225962 (DAYMENSION)
-- Hair and hats by Roblox: 62724852 mom, 62234425 dad, 376524487 uncle, 62743701 lady, 13477818 + ROBLOX U Beanie 173784332 thief, 62241601 Nina. Her gi: 120029158258663 (spiketrap), 139092954162427 (ROBLOX TAEKWONDO ASSOCIATION). Other clothes by Roblox, or plain colours
return function()
 local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S=3 local set=workspace.Take
 local PEOPLE,PROPS={"Boy","Mayor2","Mail2","N1","N2","N3","Mom","Dad","Unc","Lady","Thief","Nina","MomB","DadB","BB","NinaB"},{"Tripod","Cat","Bus","Burger","PLamp","DTable","Pasta","Bench","Box","BoxLid"}
 for _,l in {PEOPLE,PROPS} do for _,n in l do local x=set:FindFirstChild(n) if x then x:Destroy() end end end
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
 local function plain(skin,top,leg,foot,short) local t={{".",skin},{"Torso",top},{"UpperArm",top},{"Leg",leg},{"Foot",foot}} if not short then table.insert(t,{"LowerArm",top}) end return t end
 -- the family has the boy's skin; the uncle wears his own shirt, so he is known from far away
 -- Nobody from the other stories (Steven, 1 Jan, 8:43 PM). Hair, hats and faces by Roblox
 local fam={{".","e6bd9c"}}
 actor("Boy",{hair="212967757",shirt=78121192434633,pants=382537950,k=.8,color=fam})
 actor("Mom",{hair="62724852",shirt=398634295,pants=382538503,color=fam}) actor("Dad",{hair="62234425",shirt=8307177695,pants=129458426,color=fam})
 actor("Unc",{hair="376524487",shirt=6902364805,pants=139640721285969,color=fam})
 actor("Lady",{hair="62743701",shirt=10769916745,pants=131681646990405,color={{".","cc8e69"}}})
 actor("Thief",{hair="13477818",hat="173784332",shirt=107583279445164,pants=398635338,color={{".","eab892"}}}) do local h=set.Thief.Hair.Handle h.Size*=V(.95,.9,.84) for _,a in h:GetChildren() do if a:IsA("Attachment") then a.Position+=V(0,.22,0) end end end -- the hair stays under the hat
 actor("Nina",{hair="62241601",waist="123589530225962",shirt=120029158258663,pants=139092954162427,k=.8,color={{".","eab892"}}})
 actor("Mail2",{hair="7193450455",shirt=14979305684,pants=6528834787,color={{".","7c5c46"}}})
 actor("Mayor2",{hat="376809437",face="14202296723",shirt=16863861527,pants=129459077,color={{".","a9745a"}}})
 actor("N1",{hair="11913660",shirt=124262813701530,pants=382538503,color={{".","cc8e69"}}})
 actor("N2",{hat="116778296",face="1016500192",shirt=135978357950269,pants=129458426,color={{".","eab892"}}})
 actor("N3",{hair="9244125859",shirt=5176181003,pants=129459077,color={{".","7c5c46"}}})
 for _,p in set.B:GetChildren() do if p:IsA("BasePart") then p.Color=Color3.fromHex("bdb5a9") end end -- as in the other stories
 -- one year later: other clothes
 actor("MomB",{hair="62724852",shirt=3933661573,pants=144076512,color=fam}) actor("DadB",{hair="62234425",shirt=16792648782,pants=129459077,color=fam})
 actor("BB",{hair="212967757",shirt=140257817,pants=129458426,k=.84,color=fam}) actor("NinaB",{hair="62241601",shirt=382537085,pants=398634487,k=.84,color={{".","eab892"}}})
 -- props; pivot: where they touch the ground. long: the size of the longest side, in studs/S
 local function prop(q,name,long,turn) q.Name=name if turn then q.WorldPivot=C() q:PivotTo(turn) end local c,z=q:GetBoundingBox() c=C(c.Position) local lo,hi=V(1,1,1)*1e9,V(1,1,1)*-1e9
  for _,p in q:GetDescendants() do if p:IsA("BasePart") then local f,s=p.CFrame,p.Size/2 for _,a in {-1,1} do for _,b in {-1,1} do for _,d in {-1,1} do local w=f*V(s.X*a,s.Y*b,s.Z*d) lo,hi=lo:Min(w),hi:Max(w) end end end end end
  q.PrimaryPart=nil q.WorldPivot=C((lo.X+hi.X)/2,lo.Y,(lo.Z+hi.Z)/2) q:PivotTo(C()) local e=hi-lo q:ScaleTo(q:GetScale()*long*S/math.max(e.X,e.Y,e.Z)) q.Parent=set return q end
 prop(free(10708741412,"x"),"Tripod",4.3) prop(free(13124252650,"x"),"Cat",1.9) prop(free(1972763122,"x"),"Bus",27) prop(free(10801681515,"x"),"Burger",.8) prop(free(130324987,"x"),"Pasta",1.15)
 do local q=free(23153972,"Bench") local c,z=q:GetBoundingBox() q.PrimaryPart=nil q.WorldPivot=C(c.Position-V(0,z.Y/2,0))*c.Rotation q:PivotTo(C()) q:ScaleTo(q:GetScale()*3.9*S/math.max(z.X,z.Z)) q.Parent=set end -- as in salto_set.luau
 do local l=free(9521141955,"x") for _,p in l:GetDescendants() do if p:IsA("BasePart") and p.BrickColor.Name~="Really black" then p:Destroy() end end prop(l,"PLamp",5.2) end
 do local l=free(56937577,"x") for _,p in l:GetDescendants() do if p:IsA("BasePart") and (p.Name=="Plate" or p.Name=="Fruit Bowl") then p:Destroy() end end prop(l,"DTable",6.4,A(0,math.pi/2,0)) end
 do local b=free(3020690457,"x") local body,lid for _,p in b:GetDescendants() do if p:IsA("MeshPart") then p:Destroy() elseif p:IsA("BasePart") then if p.Size.Y>.9 then body=p elseif p.Size.Z>3.2 then lid=p end end end
  local cut=Instance.new("Part") cut.Size=body.Size-V(.16,0,.16) cut.CFrame=body.CFrame+V(0,.12,0) cut.Anchored=true cut.Parent=workspace local u=body:SubtractAsync({cut}) u.UsePartColor=true u.Color=body.Color u.Anchored=true u.CanCollide=false u.Name="Body" u.Parent=b
  local cut2=Instance.new("Part") cut2.Size=lid.Size-V(.07,0,.07) cut2.CFrame=lid.CFrame-V(0,.06,0) cut2.Anchored=true cut2.Parent=workspace local w=lid:SubtractAsync({cut2}) w.UsePartColor=true w.Color=lid.Color w.Anchored=true w.CanCollide=false w.Name="Lid" cut:Destroy() cut2:Destroy()
  local L=Instance.new("Model") w.Parent=L local k=1.45*S/body.Size.Z local c0=body.Position-V(0,body.Size.Y/2,0) body:Destroy() lid:Destroy() -- the same pivot for both: the middle of the floor of the box
  for _,q in {b,L} do q.PrimaryPart=nil q.WorldPivot=C(c0) q:PivotTo(C()) q:ScaleTo(k) q.Parent=set end b.Name="Box" L.Name="BoxLid" end
 local r={} for _,l in {PEOPLE,PROPS} do for _,n in l do local x=set:FindFirstChild(n) table.insert(r,n.." "..(x and tostring(x:GetExtentsSize()/S) or "MISSING")) end end return table.concat(r,"\n")
end
