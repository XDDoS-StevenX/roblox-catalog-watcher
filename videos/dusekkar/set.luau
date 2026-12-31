-- Rebuild the filming set in an empty Baseplate: require this module and call it, then places.luau.
-- Take: the bacon "B", Matt Dusek's real avatar "Matt" (user 916), the hat "Duse", the silver gift "Box" and the lamps.
return function()
local L=game:GetService("Lighting")
if workspace:FindFirstChild("Take") then workspace.Take:Destroy() end
if L:FindFirstChild("Optic04") then L.Optic04:Destroy() end
local set=Instance.new("Model") set.Name="Take" set.Parent=workspace
local d=Instance.new("HumanoidDescription") d.HairAccessory="63690008" d.Shirt=144076358 d.Pants=144076760
d.Torso=86500008 d.LeftArm=86500054 d.RightArm=86500036 d.LeftLeg=86500064 d.RightLeg=86500078
local m=game.Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
for _,v in m:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
for _,v in m:GetDescendants() do if v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
m.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
m.Humanoid.EvaluateStateMachine=false
m.Name="B" m.Parent=set
-- Matt's own look, as his profile shows it; the hat is put on by actor.luau
local md=game.Players:GetHumanoidDescriptionFromUserIdAsync(916) md.HatAccessory=""
local matt=game.Players:CreateHumanoidModelFromDescriptionAsync(md,Enum.HumanoidRigType.R15)
for _,v in matt:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") or v:IsA("JointInstance") or v:IsA("Constraint") then v:Destroy() end end
matt.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None matt.Humanoid.EvaluateStateMachine=false
matt.Name="Matt" matt.Parent=set
local got=game:GetService("InsertService"):LoadAsset(1474657)
local ac=got:FindFirstChildWhichIsA("Accessory")
local hat=ac.Handle hat.Name="Duse" hat.Anchored=true hat.CanCollide=false hat.Parent=set got:Destroy()
-- new hats for the last scene (Frostfall Valkyrie, Dowager, Stormbreak Horns); Bare: it covers the hair
for i,v in {{113717396025516,false},{123100016173083,true},{76479271580913,false}} do local g=game:GetService("InsertService"):LoadAsset(v[1]) local h=g:FindFirstChildWhichIsA("Accessory").Handle
h.Name="Hat"..i h.Anchored=true h.CanCollide=false h:SetAttribute("Bare",v[2]) h.Parent=set g:Destroy() end
-- backstage: the traffic cone and the avatar of John Doe (user 2, Roblox's own account)
do local g=game:GetService("InsertService"):LoadAsset(1082932) local h=g:FindFirstChildWhichIsA("Accoutrement",true).Handle h.Name="Cone" h.Anchored=true h.CanCollide=false h.Parent=set g:Destroy()
local j=game.Players:CreateHumanoidModelFromUserIdAsync(2) for _,v in j:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false elseif v:IsA("BaseScript") then v:Destroy() end end
j.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None j.Name="JohnDoe" j.Parent=set end
-- two old R6 players: the joints become data, the official animations move them (actor.luau). Limbs a hair thinner: nothing shares a plane
for name,c in {Noob={"F5CD30","0D69AC","A4BD47"},Rival={"EAB892","1B2A35","635F62"}} do local e=Instance.new("HumanoidDescription")
 e.HeadColor=Color3.fromHex(c[1]) e.LeftArmColor=e.HeadColor e.RightArmColor=e.HeadColor e.TorsoColor=Color3.fromHex(c[2]) e.LeftLegColor=Color3.fromHex(c[3]) e.RightLegColor=e.LeftLegColor
 local r=game.Players:CreateHumanoidModelFromDescriptionAsync(e,Enum.HumanoidRigType.R6) r.Name=name r:ScaleTo(3) r.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None r.Humanoid.EvaluateStateMachine=false
 local js=Instance.new("Folder",r) js.Name="Joints" for _,v in r:GetDescendants() do if v:IsA("Motor6D") then local x=Instance.new("Folder",js) x.Name=v.Name x:SetAttribute("A",v.Part0.Name) x:SetAttribute("B",v.Part1.Name) x:SetAttribute("C0",v.C0) x:SetAttribute("C1",v.C1) end end
 for _,v in r:GetDescendants() do if v:IsA("BasePart") then v.Anchored=true v.CanCollide=false if v.Name:find("Arm") or v.Name:find("Leg") then v.Size*=.985 end elseif v:IsA("JointInstance") or v:IsA("BaseScript") then v:Destroy() end end r.Parent=set end
-- Roblox's own ClassicSword (47433) and RocketLauncher (47637), with their grip
for name,id in {Sword=47433,Launcher=47637} do local g=game:GetService("InsertService"):LoadAsset(id) local t=g:FindFirstChildWhichIsA("Tool") local h=t.Handle h.Name=name for _,v in h:GetDescendants() do if not v:IsA("SpecialMesh") then v:Destroy() end end
 h.Size*=3 local e=h:FindFirstChildWhichIsA("SpecialMesh") if e then e.Scale*=3 end h.Anchored=true h.CanCollide=false h:SetAttribute("Grip",t.Grip.Rotation+t.Grip.Position*3) h.Parent=set g:Destroy() end
local an=Instance.new("Folder",set) an.Name="Anims" for n,id in {idle=180435571,run=180426354,jump=125750702,fall=180436148,toolnone=182393478,slash=129967390,sit=178130996,wave=128777973} do local q=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id) q.Name=n q.Parent=an end
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local O=C(0,1050,0)
local function color(s) return Color3.fromHex(s) end
for _,p in m:GetChildren() do if p:IsA("BasePart") then p.Color=color("e1dcd2") end end
local decor=Instance.new("Folder",set) decor.Name="Decor"
local function part(n,x,y,z,w,h,d,col,mat)
local p=Instance.new('Part') p.Name=n p.Anchored=true p.CanCollide=false p.Size=V(w,h,d) p.CFrame=O*C(x,y,z) p.Color=color(col) p.Material=mat or Enum.Material.SmoothPlastic p.Parent=decor return p end
local function label(p,str,sz,hex)
local g=Instance.new('SurfaceGui',p) g.Face=Enum.NormalId.Back g.CanvasSize=Vector2.new(p.Size.X*150,p.Size.Y*150) g.LightInfluence=.05
local l=Instance.new("TextLabel",g) l.Name="Text" l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.ArialBold l.TextSize=sz l.TextColor3=color(hex) l.Text=str return l end
local wood=Enum.Material.Wood
part("Floor",0,-.2,0,50,.4,16,"a36d48",wood)
part("LeftWall",-12.96,5,-8,12.3,24,.4,"485963")
part("RightWall",10.55,5,-8,17.7,24,.4,"485963")
part("Header",-2.5,13.91,-8,8.75,8.14,.4,"485963")
part("Paneling",0,1.1,-7.45,36,2.2,.36,"48332e",wood)
part("ChairRail",0,2.28,-7.32,36,.16,.54,"936045",wood)
for _,x in {-6.62,-3.88,-1.09,1.7} do part("Mullion",x,6.08,-6.99,.125,7.8,.24,"1b1f2c") end
for _,y in {2.4,6.86,9.8} do part("Bar",-2.46,y,-6.96,8.54,.144,.32,"171925") end
part("WindowSill",-2.46,2.41,-6.82,8.7,.21,1.06,"8b563c",wood)
for _,x in {-6.66,1.66} do
 for i=0,5 do part("Pleat",x+.138*i,6,-6.6,.172,8.55,.21+.24*(i%2),i%2==0 and "264350" or "1b303e") end
end
part("Cabinet",5.13,3.7,-6.88,5.12,7.42,1.23,"533528",wood)
part("Recess",5.13,5.26,-6.225,4.8,3.89,.08,"251d24")
for _,h in {3.25,5.62,7.32} do part("Shelf",5.14,h,-5.99,5.17,.14,.91,"996241",wood) end
for j=0,6 do local h=.84+.16*((j*7)%4) local x=2.99+.29*j
 part("Volume",x,5.69+h/2,-5.93,.27,h,.47,({"672a23","6e6151","16414c","434155","2f3038","773930","908367"})[j+1])
 part("Binding",x,5.91,-5.677,.21,.034,.03,"e2b175") end
part("Box",6.05,6.17,-5.91,1.68,.96,.62,"883f2d")
part("Lid",6.05,6.7,-5.91,1.76,.11,.68,"ac5438")
label(part("Ticket",6.05,6.18,-5.58,.88,.34,.026,"eadcbf"),"2010",37,"412e23")
local function disc(n,x,y,z,w,h,col)
 local p=part(n,x,y,z,h,w,w,col) p.Shape=Enum.PartType.Cylinder p.CFrame*=A(0,0,math.pi/2) return p end
disc("Foot",3.66,3.38,-5.91,.81,.12,"291b1a")
disc("Stem",3.66,3.98,-5.91,.089,1.22,"dc9743")
local glow=disc("Shade",3.66,4.71,-5.91,1.31,.86,"efc793") glow.Material=Enum.Material.SmoothPlastic
disc("Rim",3.66,5.16,-5.91,1.33,.055,"69362a") disc("Rim",3.66,4.26,-5.91,1.33,.055,"69362a")
local bulb=Instance.new("PointLight",glow) bulb.Color=color("ff9d4d") bulb.Brightness=.48 bulb.Range=12
for i=0,2 do part("Books",5.94+i*.07,3.46+i*.278,-5.93,1.95-.15*i,.256,.67,({"293443","c39359","6f2a1a"})[i+1]) end
part("Desk",0,2.42,2,18,.24,2.54,"ac7145",wood)
part("Edge",0,2.23,2,18,.18,2.45,"69422d",wood)
part("Mat",0,2.555,2,5,.03,2.31,"24474c")
part("Case",-4.6,4.18,1.46,4.72,2.96,.56,"25282b")
part("Base",-4.6,2.62,1.48,2.6,.16,1.48,"191b1d")
part("Glass",-4.6,4.21,1.76,4.51,2.66,.05,"0e1015")
part("Keys",-4.6,2.61,2.61,3.5,.14,.93,"343b41")
for j=1,4 do for k=1,14 do part("Key",-6.4+.24*k,2.71,2.06+.21*j,.21,.08,.17,"646974") end end
local light=Instance.new("PointLight",decor.Glass) light.Range=7 light.Brightness=.45 light.Color=color("addafa")
local gui=Instance.new("SurfaceGui",decor.Glass) gui.Name="Site" gui.Face=Enum.NormalId.Back gui.CanvasSize=Vector2.new(924,545) gui.LightInfluence=0
local function box(n,x,y,w,h,c,txt,size,ink,align)
local l=Instance.new("TextLabel",gui) l.Name=n l.Position=UDim2.fromOffset(x,y) l.Size=UDim2.fromOffset(w,h) l.BorderSizePixel=0 l.BackgroundColor3=color(c or '121317') l.BackgroundTransparency=c and 0 or 1 l.Text=txt or "" l.TextSize=size or 24 l.Font=Enum.Font.BuilderSansBold l.TextColor3=color(ink or 'ffffff') l.TextXAlignment=align and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center return l end
local function rounded(l,r) local c=Instance.new("UICorner",l) c.CornerRadius=UDim.new(0,r) return l end
box("Page",0,0,924,545,"121317")
box("Nav",0,0,924,54,"212227","   Discover       Marketplace       Create       Robux",23,nil,true)
rounded(box("Balance",775,6,130,42,"34363b","R$   12",26),9)
local a=rounded(box("Tile",29,78,332,315,"292b31"),10)
local im=Instance.new("ImageLabel",a) im.Size=UDim2.fromScale(1,1) im.BackgroundTransparency=1 im.Image="rbxthumb://type=Asset&id=1474657&w=420&h=420"
box("Badge",29,355,133,38,"108142","LIMITED",26)
rounded(box("Try",241,344,108,40,"14161a","Try On",23),7)
box("Name",389,75,510,56,nil,"The Dusekkar",46,nil,true)
box("Creator",390,135,490,34,nil,"By Roblox",25,"d2d4da",true)
rounded(box("Check",514,140,24,24,"3187ff","\u{2713}",19),12)
box("Rule",389,182,490,2,"393c41")
box("Price",390,194,491,68,"121317","R$ 13,000,000",47,nil,true)
box("Ask",390,266,470,33,nil,"Best Price   \u{2022}   See Resellers",24,"b5b9c4",true)
rounded(box("Buy",390,316,492,63,"335fff","Buy",32),10)
box("Tabs",30,414,852,49,"23252b","Resellers                           Owners                         Price Chart",25)
box("Active",30,459,271,4,"f5f6fa")
box("Info",31,480,850,43,nil,"7 sellers                                  Lowest price    R$ 13,000,000",26,"dadde6")
local arrow=box("Pointer",0,0,59,62,nil,"",48) arrow.Rotation=-128 arrow.ZIndex=8 arrow.TextStrokeTransparency=0
part("Front",0,1.12,2.91,18,2.24,.24,"38494b")
part("Trim",0,1.96,3.06,18,.055,.07,"c49a57")
arrow.Text="" arrow.Rotation=0
for _,v in {{0,0,7,39,0},{11,12,7,37,-48},{13,30,8,24,-25},{11,22,21,7,0},{7,14,8,23,0}} do
for i=1,2 do local l=Instance.new("Frame",arrow) l.BorderSizePixel=0 l.BackgroundColor3=color(i==1 and "121317" or "ffffff") l.ZIndex=8+i
local b=i==1 and 3 or 0 l.Position=UDim2.fromOffset(v[1]-b,v[2]-b) l.Size=UDim2.fromOffset(v[3]+2*b,v[4]+2*b) l.Rotation=v[5] end end
set.WorldPivot=O
local roof=part("Top",0,13,0,46,.45,16,"d6dbe1")
local function lamp(x,y,z,col,str,range)
local p=part("Lamp",x,y,z,.2,.2,.2,col) p.Transparency=1
local l=Instance.new("PointLight",p) l.Color=color(col) l.Brightness=str l.Range=range l.Shadows=false end
lamp(-4,8,4,"ffecd3",1.55,12)
lamp(4,7,-3,"c6e1ff",1.05,10)
local blur=Instance.new("DepthOfFieldEffect",L) blur.Name="Optic04" blur.FarIntensity=.27 blur.NearIntensity=0 blur.InFocusRadius=2.8

set:ScaleTo(1)
decor.Top.CastShadow=true decor.Top.Position=O*V(0,15.9,0)
for _,v in decor:GetChildren() do if v.Name=="Lamp" then
 local l=v.PointLight
 if v.Position.X<0 then l.Range=36 l.Brightness=.59 v.Position=O*V(-3.65,7.4,3.5)
 else l.Range=29 l.Brightness=.63 v.Position=O*V(3.9,7.6,-.85) end end end
decor.Glass.PointLight.Range=18
decor.Glass.PointLight.Brightness=.2
local shade=Instance.new("SurfaceGui",decor.Mat) shade.Name="Shade" shade.Face=Enum.NormalId.Top shade.CanvasSize=Vector2.new(1300,600) shade.LightInfluence=0
local fog=Instance.new("CanvasGroup",shade) fog.Name="Contact" fog.AnchorPoint=Vector2.new(.5,.5) fog.Size=UDim2.fromScale(.65,.87) fog.Position=UDim2.fromScale(.5,.5) fog.BackgroundTransparency=1
for i=1,42 do
local p=Instance.new("Frame",fog) p.AnchorPoint=Vector2.new(.5,.5) p.Position=UDim2.fromScale(.5,.5) p.Size=UDim2.fromScale(i/42,i/42) p.BorderSizePixel=0 p.BackgroundColor3=color("070e17") p.BackgroundTransparency=.963+.036*(i/42)^2
local corner=Instance.new("UICorner",p) corner.CornerRadius=UDim.new(1,0)
end
set:ScaleTo(1)
for _,v in decor:GetChildren() do if v.Name=="Key" and v.Position.Z>2.83 and math.abs(v.Position.X+4.6)<.79 then v:Destroy() end end
part("Space",-4.6,2.71,2.9,1.62,.08,.17,"989da2")
L.Optic04.FarIntensity=.075
decor.Glass.PointLight.Brightness=.16
set.WorldPivot=O
local core=Instance.new("Part") core.Name="Core" core.Shape=Enum.PartType.Ball core.Size=V(1.47,1.47,1.47) core.Material=Enum.Material.SmoothPlastic core.Color=color("ffcf26") core.Anchored=true core.CanCollide=false core.CastShadow=false core.Parent=set
set:SetAttribute("HatSize",hat.Size)
set:ScaleTo(3)
do local p=decor.Lamp:Clone() p.Position=O*V(-1.6*3,7*3,-2*3) p.PointLight.Brightness=1.5 p.PointLight.Range=36 p.Parent=decor end
local g=game:GetService("InsertService"):LoadAsset(42211573) local b=g:FindFirstChildWhichIsA("Accessory").Handle
b.Name="Box" b.Anchored=true b.CanCollide=false b.Parent=set g:Destroy()
return set
end
