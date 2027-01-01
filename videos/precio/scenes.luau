-- PROPS. The helmet, the bag of Robux and the sign whose post is only a stick
local helm,bag,board,post=set:WaitForChild("Helm"),set:WaitForChild("Bag"),set:WaitForChild("Board"),set:WaitForChild("Post") local HB,TAB=.6,2.5 set:WaitForChild("Helm2").CFrame=away
bag.Mesh.Scale*=1.14
do for _,p in set.Table:GetDescendants() do if p:IsA("BasePart") then p.Position=set.Table.WorldPivot.Position+(p.Position-set.Table.WorldPivot.Position)*V(.6,1,.61) p.Size*=V(.61,1,.6) end end end
local function prop(n,x,y,z,a) set:WaitForChild(n):PivotTo(BASE*C(V(x,y,z)*S)*A(0,a or 0,0)) end
prop("Table",1.95,0,.2) prop("Barrel",5.6,0,-3.4,.4) prop("Crate",4.35,0,-3.6,.25) prop("Crate2",4.3,1.9,-3.6,-.3)
do local x,z=10.1,-31.2 local r=workspace:Raycast(BASE*(V(x,40,z)*S),V(0,-60*S,0)) set:WaitForChild("Cone").CFrame=C(V(0,1.05*S,0)+(r and r.Position or BASE*(V(x,13.2,z)*S)))*BASE.Rotation*A(0,.4,0) end -- the noob's old rival, on guard duty
local G=board.SurfaceGui local function sprite(d,x,y,w,h,tint) local e=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(d.w,d.h)}) local b=buffer.create(d.w*d.h*4) local o=0 for a,n in d.run:gmatch("(%x%x)(%x%x)") do local c=tonumber(a,16)*8 local px=tonumber(d.pal:sub(c+7,c+8)..d.pal:sub(c+5,c+6)..d.pal:sub(c+3,c+4)..d.pal:sub(c+1,c+2),16) for _=1,tonumber(n,16) do buffer.writeu32(b,o,px) o+=4 end end e:WritePixelsBuffer(Vector2.zero,Vector2.new(d.w,d.h),b)
 local i=Instance.new("ImageLabel",G) i.BackgroundTransparency=1 i.Position=UDim2.fromOffset(x,y) i.Size=UDim2.fromOffset(w,h) i.ImageColor3=tint or Color3.new(1,1,1) i.ImageContent=Content.fromObject(e) return i end
local rob=sprite(require(RS:WaitForChild("Sprites")).robux,26,48,78,85) G.CanvasSize=Vector2.new(353,180) G.T.TextColor3=Color3.new(1,1,1) G.T.TextStrokeTransparency=1
local CANVAS local function sign(h,tx,tz,more) local o=O*C(V(.55,0,-1.25)*S)*A(tx or 0,0,tz or 0) post.CFrame=o*C(V(0,h+.72-post.Size.X/2/S,0)*S)*A(0,0,pi/2) board.CFrame=o*C(V(0,h,.21)*S)*A(0,pi,0)
 rob.Visible=not more G.T.Text=more and "x2.6" or "5,800" CANVAS=CANVAS or G.CanvasSize G.CanvasSize=more and Vector2.new(215,110) or CANVAS G.T.Position=UDim2.fromOffset(more and 5 or 108,more and -4 or 28) G.T.Size=UDim2.fromOffset(more and 205 or 236,more and 112 or 124) end
local SIGN=5.75
local function helmAt(x,y,z,a,b,c) helm.CFrame=O*C(V(x,y+HB,z)*S)*A(0,pi+(a or 0),0)*A(b or 0,0,c or 0) end
local HX,HZ=1.0,.5 local function helmTable() helmAt(HX,TAB,HZ,-.15) end
local function bagAt(x,y,z,a,c) bag.CFrame=O*C(V(x,y+.55,z)*S)*A(0,(a or 0),0)*A(0,0,c or 0) end -- y: where it rests
local BX,BZ=2.88,.3
-- hands on both sides of a thing, seen from who holds it
local function side(M_,s,pos,half,lift) local c=M_.UpperTorso.CFrame local r=c.RightVector*s return {pos+r*(half*S)+V(0,(lift or 0)*S,0),(c.LookVector-r*.15),-r,1} end
local function tuck(M_) helm.CFrame=M_.UpperTorso.CFrame*C(V(-1.5,-.62,-.3)*S)*A(0,.35,0)*A(.1,0,.12) local q=at(M_,-1,1.5,-1.2,.42,-.15,-.1,1,.1,1,0) q[4]=1.1 return q end
local function stride(M_,s,a) return at(M_,s,1.0,.55-1.5*math.cos(a),1.5*math.sin(a)+.1,-.05,-math.cos(a),math.sin(a)+.25,-1,0,0) end
local function desk(M_,s,x,z) return on(x,TAB+.17,z,s==1 and .25 or -.25,-.05,1,0,-1,0,1.2) end
local function chin(M_,s) return at(M_,s,.16,.62,.86,-.35,1,.1,-.1,.2,-1) end
local function feel(M_,q) clearFace() for n,v in q do face[n]=v end setFace(M_) end

local scene={}
-- 1. "El precio que ves puede ser mentira." He strolls in, something shines on a stall, he brakes; the helmet; then us.
scene[1]=function(t) sign(SIGN) helmTable()
 body(m,{x=-.25+k(t,{0,-4.35,.34,-3.62,.68,-2.76,1.02,-1.92,1.4,-1.18,1.9,-.98}),z=.45,y=k(t,{0,-.05,.17,0,.34,-.07,.51,0,.68,-.07,.85,0,1.02,-.07,1.36,-.13,1.9,0,3.3,0}),yaw=pi+k(t,{0,1.5,.9,1.45,1.5,.95,2.1,.7,2.6,.42,3.3,.38}),lean=k(t,{0,.06,.8,.08,1.15,-.14,1.5,.05,1.95,.2,2.3,.16,2.7,.0,3.3,.02}),
  twist=k(t,{0,.1,.34,-.1,.68,.1,1.02,-.08,1.5,0}),pitch=k(t,{0,.1,.7,.12,1.05,-.15,1.5,-.18,2.1,-.16,2.45,.06,3.3,.0}),turn=k(t,{0,-.35,.6,-.3,.95,-.1,1.3,.1,2.1,.3,2.5,-.12,3.3,-.16}),tilt=k(t,{0,.05,.9,0,1.6,.1,2.2,.05,2.7,-.1,3.3,-.06})})
 local w=k(t,{0,.1,.34,.55,.68,-.5,1.02,.5,1.4,.05}) local r,l=stride(m,1,w),stride(m,-1,-w)
 put(m,1,mix(mix(r,hip(m,1),k(t,{1.2,0,1.6,1})),at(m,1,.92,.12,.95,.1,.5,1,-.3,.6,.4),k(t,{2.3,0,2.75,1}))) put(m,-1,mix(mix(l,at(m,-1,.95,-.25,.85,.1,-.1,1,-.5,-.4,0),k(t,{1.0,0,1.5,1})),at(m,-1,1.1,-.15,.85,.5,.1,.8,0,1,-.1),k(t,{2.2,0,2.6,1})))
 face.JawDrop=math.max(talk(t,.1,2.9),k(t,{.95,0,1.1,.45,1.5,0})) face.OuterBrowRaiser=k(t,{0,.1,.9,.1,1.08,1,1.7,.5,2.3,.3,2.7,.2}) face.EyeUpperLidRaiser=k(t,{.9,0,1.05,.9,1.6,0}) face.BrowLowerer=k(t,{2.2,0,2.6,.5}) face.LipCornerPuller=k(t,{0,.6,1.0,.3,1.6,.6,2.4,.1}) face.EyesLookLeft=k(t,{.8,0,.95,.8,1.4,.5,2.2,.4,2.45,0}) face.EyesLookDown=k(t,{.9,0,1.05,.4,2.2,.4,2.45,0}) blinks(t,{.5,1.75,2.4})
 setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-.05,lean=k(t,{0,.22,1.0,.2,1.5,.05,3.3,.08}),pitch=k(t,{0,-.05,1.2,.05}),turn=k(t,{0,-.3,1.4,-.5,3.3,-.45}),tilt=k(t,{1.2,0,1.7,-.1,3.3,0})}) local wv=k(t,{1.05,0,1.4,1,2.3,1,2.7,0})
 put(seller,1,mix(desk(seller,1,1.78,-.6),at(seller,1,1.25+.16*math.sin((t-1.2)*13)*wv,.85,.75,.05*math.sin((t-1.2)*13),1,.1,-.1,0,1),wv)) put(seller,-1,desk(seller,-1,3.12,-.6)) feel(seller,{LipCornerPuller=.9,OuterBrowRaiser=k(t,{1,0,1.3,.8}),JawDrop=k(t,{1.3,0,1.5,.3,2.2,.25,2.5,0})})
 local z=k(t,{.5,0,2.0,1}) shot(V(.2,7.7,13),V(-.55+1.15*z,4.75-.15*z,0),7.3-.8*z)
end
-- 2. "El precio promedio de este casco es de unos 5,800 Robux." He crouches, face to face with it, and reads the sign.
scene[2]=function(t) sign(SIGN) helmTable() local c=k(t,{.25,0,.85,1,1.75,1,2.35,.25,3.1,.1,4.3,.0})
 body(m,{x=-1.21+k(t,{0,0,.5,.03}),z=k(t,{0,.45,.5,.52}),y=-.95*c,yaw=pi+k(t,{0,.38,.7,.5,1.8,.5,2.4,.75,3.2,.45,4.3,.4}),lean=.02+.24*c,pitch=k(t,{0,0,.7,.05,1.0,.12,1.4,.04,1.85,.1,2.3,.34,2.95,.32,3.4,.02,4.3,0}),turn=k(t,{0,-.16,.7,.25,1.1,.4,1.5,.1,1.9,.3,2.3,.5,2.95,.45,3.4,-.1,4.3,-.05}),tilt=k(t,{0,-.06,.8,-.1,1.2,.16,1.6,-.12,2.2,0,3.4,.08,4.3,-.03})})
 put(m,-1,mix(mix(at(m,-1,1.1,-.15,.85,.5,.1,.8,0,1,-.1),on(.42,TAB+.17,.98,.5,-.05,-.3,0,-1,0,1.2),k(t,{.35,0,.8,1})),at(m,-1,1.05,.45,.9,.3,.9,.35,0,-.2,1),k(t,{2.0,0,2.5,1,3.3,1}))) put(m,-1,mix(mix(mix(at(m,-1,1.1,-.15,.85,.5,.1,.8,0,1,-.1),on(.42,TAB+.17,.98,.5,-.05,-.3,0,-1,0,1.2),k(t,{.35,0,.8,1})),at(m,-1,1.05,.45,.9,.3,.9,.35,0,-.2,1),k(t,{2.0,0,2.5,1,3.3,1})),at(m,-1,1.0,-.35,.8,.15,.0,1,-.6,-.3,0),k(t,{3.5,0,4.0,1})))
 put(m,1,mix(mix(at(m,1,.92,.12,.95,.1,.5,1,-.3,.6,.4),at(m,1,.95,-.75,.95,-.15,-.5,.8,-.2,-.8,-.3),k(t,{.2,0,.75,1})),mix(chin(m,1),open(m,1),k(t,{3.1,0,3.5,1})),k(t,{1.9,0,2.5,1})))
 face.JawDrop=talk(t,.1,3.9) face.LipCornerPuller=k(t,{0,.1,.8,.7,2,.4,2.5,0,3.5,.5}) face.OuterBrowRaiser=k(t,{0,.2,.9,.7,1.7,.3,2.3,1,3,.6,4.3,.3}) face.EyesLookLeft=k(t,{.3,0,.6,.5,1.8,.4,2.9,.4,3.2,0}) face.EyesLookUp=k(t,{1.8,0,2.1,.7,2.9,.5,3.2,0}) blinks(t,{.45,1.75,3.25}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-k(t,{0,.05,.8,.15}),lean=k(t,{0,.08,1.3,.1,1.8,-.05,4.3,.02}),twist=k(t,{1.3,0,1.9,-.25,3.4,-.2,4.1,0}),pitch=k(t,{0,.05,.6,-.1,1.4,-.12,1.9,.18,2.6,.15,3.1,-.02}),turn=k(t,{0,-.45,1.3,-.5,1.8,-.75,2.6,-.7,3.1,-.45}),tilt=k(t,{2.6,0,3.2,.12})})
 put(seller,1,mix(desk(seller,1,1.78,-.6),at(seller,1,1.35,.78,.75,.55,.8,.35,-.35,.3,1),k(t,{1.35,0,1.9,1,3.3,1,3.9,0}))) put(seller,-1,mix(desk(seller,-1,3.12,-.6),hip(seller,-1),k(t,{1.5,0,2.1,1}))) feel(seller,{LipCornerPuller=1,OuterBrowRaiser=k(t,{1.4,.2,1.8,.9,4.3,.6}),JawDrop=k(t,{1.6,0,1.8,.35,2.6,.3,2.9,0})})
 local z=k(t,{.2,0,1.0,1,1.8,.8,2.6,.1,4.3,.0}) shot(V(.2,7.7-.6*z,13),V(.6,4.6-.35*z,0),6.5-.85*z)
end
-- 3. "¿Y si alguien paga 100,000 por uno?" The other knight brings a sack of Robux and lets it fall.
scene[3]=function(t) local hit=1.3 local shake=t>hit and math.exp(-(t-hit)*7)*math.sin((t-hit)*42) or 0 sign(SIGN,0,.035*shake) local hop=t>hit and t<hit+.26 and math.sin((t-hit)/.26*pi)*.2 or 0 helmAt(HX+.06*k(t,{hit,0,hit+.26,1}),TAB+hop,HZ,-.15+.1*k(t,{hit,0,hit+.26,1}),0,.5*hop)
 body(buyer,{x=k(t,{0,6.05,.34,5.55,.68,4.9,1.0,4.7}),z=.38,y=k(t,{0,-.08,.17,0,.34,-.1,.5,0,.68,-.12,.95,-.02,1.08,.0,1.3,-.22,1.7,-.05}),yaw=pi+k(t,{0,-1.25,1.0,-1.0,3.8,-.8}),lean=k(t,{0,-.14,.7,-.12,1.02,-.24,1.28,.34,1.6,.28,2.1,-.04,3.8,-.08}),pitch=k(t,{0,.1,1.0,.18,1.28,-.25,1.7,-.2,2.2,.08}),turn=k(t,{1.5,0,2.0,-.25,2.8,.3,3.8,.35}),tilt=k(t,{2,0,2.5,.1})})
 local bx=k(t,{0,4.9,.34,4.37,.68,3.67,1.0,3.2,1.16,2.94,1.3,BX}) local by=t<1.16 and k(t,{0,3.15,.68,3.1,1.05,3.95,1.16,3.95}) or math.max(TAB,3.95-60*(t-1.16)^2) local sq=t>hit and math.exp(-(t-hit)*9)*math.sin((t-hit)*30) or 0 bagAt(bx,by,BZ,-.2,.05*sq)
 local mid=(O*C(V(bx,by+.75,BZ)*S)).Position for _,s in {1,-1} do put(buyer,s,mix(side(buyer,s,mid,.98),s==1 and hip(buyer,1) or hip(buyer,-1),k(t,{1.18,0,1.3,.1,1.75,.3,2.2,1}))) end feel(buyer,{LipCornerPuller=k(t,{1.2,.2,1.8,1}),BrowLowerer=k(t,{0,.6,1.3,.8,1.8,0}),OuterBrowRaiser=k(t,{1.7,0,2.1,.9})})
 body(m,{x=-.25+k(t,{0,-.93,1.3,-.95,1.75,-1.55,2.2,-1.62}),z=.5,y=k(t,{0,0,1.28,0,1.42,-.2,1.9,-.03}),yaw=pi+k(t,{0,.4,.5,.75,2.3,.75,2.9,.4,3.8,.35}),lean=k(t,{0,.02,.9,.1,1.26,.05,1.45,-.3,1.9,-.18,2.5,.1,3.0,.02}),pitch=k(t,{0,0,.5,.06,1.1,.15,1.4,-.1,1.8,.0,2.4,-.12,2.9,.04}),turn=k(t,{0,-.05,.45,.35,1.3,.3,1.45,-.15,1.9,.2,2.5,.25,2.9,-.15,3.8,-.1}),tilt=k(t,{0,-.03,1.3,0,1.45,.12,2,0,3.0,-.1})})
 local g=k(t,{1.26,0,1.42,1,1.75,1,2.25,0}) for _,s in {1,-1} do local a=s==1 and mix(open(m,1),at(m,1,.95,-.2,.9,.05,.2,1,-.5,-.3,.2),k(t,{0,0,.5,1})) or at(m,-1,1.0,-.35,.8,.15,.0,1,-.6,-.3,0) a=mix(a,wide(m,s),k(t,{2.5,0,2.9,s==1 and .9 or .7})) put(m,s,mix(a,at(m,s,s==1 and .5 or .72,s==1 and .5 or .28,1.02,-.25,1,.15,0,0,1),g)) end
 face.JawDrop=math.max(talk(t,.1,1.2),k(t,{1.28,0,1.38,.8,1.7,.3,2.1,.2}),talk(t,2.0,3.5)) face.LipCornerPuller=k(t,{0,.5,.45,0}) face.EyeClosed=k(t,{1.27,0,1.34,1,1.55,1,1.68,0}) face.OuterBrowRaiser=k(t,{0,.3,.5,.6,1.3,.3,1.7,1,3.8,.8}) face.EyeUpperLidRaiser=k(t,{1.65,0,1.8,1,2.6,.6,3.8,.5}) face.EyesLookLeft=k(t,{.2,0,.4,.7,1.3,.4,1.7,.6,2.6,.5,2.8,0}) blinks(t,{.5,2.75}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi+k(t,{0,-.15,.6,.35,3.8,.1}),lean=k(t,{0,.02,1.2,.05,1.4,-.2,1.9,.25,3.8,.2}),pitch=k(t,{0,0,1.3,0,1.45,.1,1.9,-.3,3.8,-.25}),turn=k(t,{0,-.45,.5,.5,1.3,.3,2,.1}),tilt=k(t,{0,.12,.5,0})}) for _,s in {1,-1} do put(seller,s,mix(s==1 and desk(seller,1,1.78,-.6) or hip(seller,-1),at(seller,s,1.1,.6,.9,.2,1,.1,-.2,0,1),k(t,{1.28,0,1.5,1,3.8,.85}))) end feel(seller,{LipCornerPuller=1,JawDrop=k(t,{1.3,0,1.5,.8,3,.5}),OuterBrowRaiser=k(t,{.5,0,.8,.7,1.5,1}),EyeUpperLidRaiser=k(t,{1.3,0,1.5,1})})
 local z=k(t,{0,0,.9,1}) local hitc=.1*shake shot(V(.2+.75*z,7.7,13+.5*z),V(.6+.85*z,4.6+hitc,0),6.5+2.5*z)
end
-- 4. "Con esa sola venta, el promedio sube a más del doble." The sign shoots up; he follows it with his head until he falls backwards.
scene[4]=function(t) helmAt(HX+.06,TAB,HZ,-.05) bagAt(BX,TAB,BZ,-.2) local h=SIGN+k(t,{.5,-.0,.62,-.18,.95,1.6,1.75,5.9,2.0,5.65,2.25,5.78}) local sh=t<.62 and .012*math.sin(t*60)*k(t,{.1,0,.4,1}) or .05*math.sin((t-1.75)*7)*k(t,{1.6,0,1.8,1,3.6,0}) sign(h,0,sh,t>1.15)
 body(m,{x=-.25+k(t,{0,-1.62,1.9,-1.6,2.5,-2.1,3.0,-2.2,3.6,-2.1}),z=k(t,{0,.5,2.2,.5,2.8,.25,3.6,.3}),y=k(t,{2.2,0,2.55,-.28,3.1,-.05,4.3,0}),yaw=pi+k(t,{0,.35,.5,.85,3.0,.85,3.6,.4,4.3,.35}),lean=k(t,{0,.02,.6,.08,1.2,-.1,1.9,-.34,2.3,-.5,2.62,-.2,2.95,.24,3.35,.04,4.3,.0}),
  pitch=k(t,{0,.04,.5,.02,.8,.15,1.5,.5,2.1,.72,2.5,.35,2.9,-.1,3.4,.05,4.3,.02}),turn=k(t,{0,-.1,.45,.3,2.3,.3,3.0,.2,3.4,-.1,4.3,-.12}),tilt=k(t,{0,-.1,.5,0,2.2,0,2.5,.14,3,-.06,3.6,.08}),roll=k(t,{2.1,0,2.45,.1,2.9,-.05,3.3,0})})
 local wind=k(t,{1.9,0,2.25,1,2.85,1,3.25,0}) local a=(t-2)*11 for _,s in {1,-1} do local f=a+(s==1 and 0 or 2.2) local q=mix(s==1 and open(m,1) or at(m,-1,1.0,-.35,.8,.15,.0,1,-.6,-.3,0),at(m,s,.95,s==1 and -.1 or -.3,.85,.2,.3,1,0,1,-.2),k(t,{.4,0,1.4,1})) q=mix(mix(s==1 and mix(open(m,1),at(m,1,.95,-.2,.9,.05,.2,1,-.5,-.3,.2),1) or at(m,-1,1.0,-.35,.8,.15,.0,1,-.6,-.3,0),wide(m,s),s==1 and .9 or .7),q,k(t,{0,0,.5,1})) q=mix(q,at(m,s,1.6+.1*math.cos(f),.45+.5*math.sin(f),.35+.35*math.cos(f),.9,.3*math.sin(f),.3,0,-.3,1),wind) put(m,s,mix(q,s==1 and at(m,1,.55,1.02,.62,-.7,.6,-.1,-.3,-.3,-1) or hip(m,-1),k(t,{3.2,0,3.6,1}))) end
 face.JawDrop=math.max(talk(t,.1,3.9),k(t,{0,.2,.3,0,.9,0,1.5,.7,2.3,.9,3.0,.2})) face.OuterBrowRaiser=k(t,{0,.8,.7,1,3,1,4,.5}) face.EyeUpperLidRaiser=k(t,{0,.5,.4,.3,.8,1,2.8,1,3.4,.2}) face.EyesLookUp=k(t,{.6,0,.9,.8,2.3,.6,2.7,0}) face.EyesLookLeft=k(t,{.2,0,.5,.5,3,.4,3.3,0}) face.LipCornerDown=k(t,{3.2,0,3.6,.4}) blinks(t,{.3,3.15,4.1}) setFace()
 local rub=math.sin(t*9)*.1 body(seller,{x=2.47,z=-1.92,yaw=pi+k(t,{0,.1,.6,-.1}),lean=k(t,{0,.2,1,.05,4.3,.12}),pitch=k(t,{0,-.25,.7,.0,1.6,.4,2.6,.35,3.2,-.05}),turn=k(t,{0,.1,.7,-.5,2.8,-.5,3.4,-.5}),tilt=k(t,{2.8,0,3.4,.12})}) for _,s in {1,-1} do put(seller,s,mix(at(seller,s,1.1,.6,.9,.2,1,.1,-.2,0,1),at(seller,s,.2,-.05+s*rub*.5,1.15+s*rub,-.3,.55,.7,-1,0,-.1),k(t,{.2,0,.8,1}))) end feel(seller,{LipCornerPuller=1,BrowLowerer=.4,JawDrop=k(t,{0,.5,.5,0})})
 body(buyer,{x=4.7,z=.38,yaw=pi-.8,lean=-.06,pitch=k(t,{0,.08,.7,.05,1.6,.4,2.7,.35,3.3,.05}),turn=k(t,{0,.35,.7,-.1,3,-.1,3.5,.1})}) put(buyer,1,hip(buyer,1)) put(buyer,-1,hip(buyer,-1)) feel(buyer,{LipCornerPuller=1,OuterBrowRaiser=.5})
 local z=k(t,{.55,0,1.7,1,3.3,1,4.3,.92}) shot(V(.95,7.7-3.2*z,13.5+1.5*z),V(1.45-.7*z,4.6+2.05*z,0),9.0+.9*z)
end
-- 5. "Pero el casco sigue siendo el mismo." He knocks on it, looks inside, turns it around: nothing new.
scene[5]=function(t) sign(SIGN+5.75,0,.008*math.sin(t*3),true) bagAt(BX,TAB,BZ,-.2)
 local up=k(t,{.2,0,.75,1}) local spin=k(t,{1.5,0,2.3,1.9*pi,2.6,2*pi}) local hx,hy,hz=HX+.06+(-1.0-HX)*up+k(t,{1.4,0,1.8,-.12}),TAB+.42*up+k(t,{1.35,0,1.6,-.22,2.4,-.2,2.9,-.12}),HZ+(1.95-HZ)*up
 helmAt(hx,hy,hz,-.05+spin,k(t,{1.3,0,1.7,-.42,2.3,-.3,2.7,0}),0)
 body(m,{x=-1.22+k(t,{0,.2,.7,0}),z=.5,yaw=pi+k(t,{0,.75,.7,.3,2.6,.25,3.5,.15}),lean=k(t,{0,.22,.3,.24,.8,.05,1.4,.12,2.4,.1,2.9,-.03}),twist=k(t,{0,.1,.7,0}),pitch=k(t,{0,-.25,.7,-.2,1.0,-.12,1.5,-.32,2.4,-.26,2.8,.05,3.5,.0}),turn=k(t,{0,.2,.7,.1,1.0,-.28,1.35,-.3,1.7,.1,2.4,-.1,2.8,-.1}),tilt=k(t,{.6,0,1.0,.2,1.35,.2,1.7,-.1,2.3,.1,2.9,-.12})})
 local c=O*V(hx*S,(hy+.45)*S,hz*S) local under={c+D(.25*S,-.68*S,-.05*S),D(-.5,.05,.9),D(0,1,0),1.1} local onit={c+D(.86*S,.05*S,-.1*S),D(-.1,.1,1),D(-1,0,0),1.1}
 put(m,-1,mix(mix(on(HX+.5,TAB+.75,HZ-.3,-.1,.0,1,-1,0,0,1.1),under,k(t,{.3,0,.75,1})),onit,k(t,{1.3,0,1.6,1,2.4,1,2.75,0})))
 local kn=0 for _,a in {.98,1.2} do kn=math.max(kn,k(t,{a-.12,0,a,1,a+.1,0})) end local fist={c+D(-.95*S+.3*S*kn,.25*S,.35*S),D(.55,.75,-.1),D(.3,-.2,-1),1.1}
 put(m,1,mix(mix(mix({c+D(-.95*S,-.2*S,.1*S),D(.3,.1,1),D(1,0,0),1.1},fist,k(t,{.7,0,.92,1,1.3,1,1.5,0})),{c+D(-.86*S,.05*S,.05*S),D(.1,.1,1),D(1,0,0),1.1},k(t,{1.4,0,1.6,1})),shrug(m,1),k(t,{2.5,0,2.85,1})))
 face.JawDrop=talk(t,.1,2.9) face.BrowLowerer=k(t,{.6,0,1,.6,2.3,.5,2.7,0}) face.OuterBrowRaiser=k(t,{2.5,0,2.8,.9}) face.EyesLookDown=k(t,{0,.5,2.4,.5,2.7,0}) face.LipCornerDown=k(t,{2.5,0,2.8,.6}) blinks(t,{.5,1.45,2.6}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-.2,lean=.06,pitch=.02,turn=k(t,{0,-.4,1,-.5,3.5,-.35}),tilt=k(t,{1,0,1.6,.12,3,0})}) put(seller,1,hip(seller,1)) put(seller,-1,desk(seller,-1,3.12,-.6)) feel(seller,{LipCornerPuller=.5,OuterBrowRaiser=k(t,{.9,.1,1.1,.8,3,.3})})
 body(buyer,{x=4.7,z=.38,yaw=pi-.8,turn=-.1}) put(buyer,1,hip(buyer,1)) put(buyer,-1,hip(buyer,-1)) feel(buyer,{LipCornerPuller=.4})
 local z=k(t,{0,0,3.5,1}) shot(V(-1.2,6.3,12),V(-.6,4.25,.4),5.1-.25*z)
end
-- 6. 'A esto le dicen "projected": un promedio inflado.' One finger on the stick and the whole price sways.
scene[6]=function(t) bagAt(BX,TAB,BZ,-.2) local push=k(t,{1.28,0,1.5,1}) local sway=t>1.3 and .15*math.sin((t-1.3)*3.1)*k(t,{1.3,0,1.6,1,2.35,1,3.2,.0}) or 0 local tz=-sway-.012*push*0 sign(SIGN+5.75,0,tz,true)
 body(m,{x=k(t,{0,-1.02,.9,-.8,2.3,-.7,3.6,-.85}),z=k(t,{0,-1.58,3.3,-1.62,3.8,-1.5}),yaw=pi+k(t,{0,1.25,2.4,1.38,3.2,1.1,3.8,.85}),lean=k(t,{0,.02,.9,.14,1.5,.16,1.75,-.12,2.15,.2,2.9,.08,4.9,.03}),pitch=k(t,{0,.38,.7,.3,1.1,-.02,1.5,.1,1.9,.5,2.6,.45,3.2,.1,3.8,.0}),turn=k(t,{0,.1,1,.1,1.9,.1,3.0,-.1,3.5,-.5,4.9,-.45}),tilt=k(t,{0,.0,1,.1,1.7,0,3.5,.0,4,-.1})})
 local base=O*C(V(.55,0,-1.25)*S)*A(0,0,tz) local function pole(y,dx) return (base*C(V(dx,y,0)*S)).Position end
 local poke={pole(4.35,-.42-.28*k(t,{.9,1,1.2,.0,1.4,0,1.7,1.2}))+D(0,0,.05*S),D(1,.05,-.05),D(.0,-1,.0),.9} local grab={pole(4.15+.12*math.sin(t*5)*k(t,{3.2,0,3.6,1}),-.24)+D(0,0,.16*S),D(.75,.35,-.5),D(.5,0,-.9),1.2}
 put(m,1,mix(mix(mix(lo(m,1),poke,k(t,{.45,0,.95,1})),grab,k(t,{1.95,0,2.25,1})),grab,1*k(t,{2.25,0,2.3,1}))) put(m,-1,tuck(m))
 face.JawDrop=math.max(talk(t,.1,1.6),k(t,{1.6,0,1.8,.8,2.4,.4,2.8,0}),talk(t,2.6,4.5)) face.OuterBrowRaiser=k(t,{0,.4,1.4,.3,1.7,1,3,.8,4.9,.3}) face.EyeUpperLidRaiser=k(t,{1.5,0,1.7,1,2.8,.3}) face.EyesLookUp=k(t,{1.5,0,1.75,.8,2.9,.4,3.1,0}) face.LipCornerDown=k(t,{1.6,0,2,.6,4.9,.3}) face.EyesLookRight=k(t,{3.0,0,3.2,.5,3.6,0}) blinks(t,{.8,3.05,4.2}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-.15,y=k(t,{1.5,0,1.8,-.25,3,-.05}),lean=k(t,{0,.02,1.5,.02,1.8,.2,2.9,.0}),pitch=k(t,{0,.0,1.5,0,1.9,.4,2.8,.35,3.4,-.1}),turn=k(t,{0,-.5,1.5,-.5,2.0,-.3,2.5,-.6,3.2,-.3})}) for _,s in {1,-1} do put(seller,s,mix(mix(s==1 and hip(seller,1) or desk(seller,-1,3.12,-.6),at(seller,s,1.05,1.0,.55,-.5,.8,-.1,-.8,-.1,-.3),k(t,{1.6,0,1.95,1,2.9,1,3.4,0})),s==1 and at(seller,1,.35,.05,.95,-.9,.1,.3,0,0,-1) or hip(seller,-1),k(t,{3.1,0,3.6,1}))) end feel(seller,{LipCornerDown=k(t,{1.5,0,1.8,1,3,.2}),JawDrop=k(t,{1.6,0,1.85,.9,2.8,.4,3.3,.15}),OuterBrowRaiser=k(t,{1.5,0,1.8,1,3.2,.5}),EyeUpperLidRaiser=k(t,{1.5,0,1.8,1,3.2,.0}),EyeClosed=k(t,{3.3,0,3.45,1,3.9,1,4.05,0})})
 body(buyer,{x=4.7,z=.38,yaw=pi-.8,lean=k(t,{1.6,0,1.9,-.15,3,0}),pitch=k(t,{1.5,0,1.9,.4,3,.1}),turn=-.1}) put(buyer,1,mix(hip(buyer,1),open(buyer,1),k(t,{1.6,0,2,1,3,1,3.5,0}))) put(buyer,-1,hip(buyer,-1)) feel(buyer,{JawDrop=k(t,{1.6,0,1.9,.7,3,0}),OuterBrowRaiser=k(t,{1.6,0,1.9,1,3,.3})})
 shot(V(-.2,5.2,16),V(.35,6.55-.1*k(t,{3,0,4.9,1}),0),9.6-.35*k(t,{0,0,4.9,1}))
end
-- 7. "A veces lo hacen a propósito, para que pagues de más." Behind his back the seller returns the sack. He turns; they pretend.
scene[7]=function(t) sign(SIGN+4.0,0,0,true) local caught=2.25 local g=k(t,{.35,0,.75,1}) local give=k(t,{.9,0,1.6,1}) local away_=k(t,{1.75,0,2.3,1})
 body(seller,{x=k(t,{0,2.85,2.2,2.85,2.6,2.55}),z=-1.85,yaw=pi+k(t,{0,.3,1.6,.65,caught,.5,2.6,-.05}),lean=k(t,{0,.2,.7,.32,1.6,.15,2.15,.05,2.5,-.05}),pitch=k(t,{0,-.2,1.5,-.05,caught,.0,2.55,.42,4.7,.38}),turn=k(t,{0,.1,.5,-.3,.8,.2,2.1,.2,2.25,-.5,2.5,.35,4.7,.4}),tilt=k(t,{2.4,0,2.8,.12,3.6,-.06,4.7,.08}),roll=.03*math.sin((t-2.6)*4)*k(t,{2.6,0,2.8,1})})
 body(buyer,{x=4.6,z=k(t,{0,.38,4.7,.38}),yaw=pi+k(t,{0,-1.0,1.6,-1.1,2.35,-.25,4.7,-.2}),lean=k(t,{0,.05,1.4,.16,1.9,-.04,2.5,-.08}),pitch=k(t,{0,0,1.5,-.2,2.2,.0,2.6,.25}),turn=k(t,{0,-.1,1.7,-.1,2.25,-.3,2.55,.6,3.4,.5,3.7,-.45,4.1,.55}),tilt=k(t,{2.5,0,2.9,-.1})})
 local sx,sy,sz=BX,TAB+.45*g,BZ+(-.35-BZ)*g local p0=V(sx+.15*g,sy,sz) local p1=V(3.6,3.0,-.35) local front=p0:Lerp(p1,give) local cB=buyer.UpperTorso.CFrame local behind=O:PointToObjectSpace(cB*V(.15*S,-1.55*S,1.25*S))/S local hold2=O:PointToObjectSpace(cB*V(0,-1.0*S,-1.45*S))/S
 local q=front:Lerp(hold2,k(t,{1.5,0,1.85,1})) local arc=away_ local sideP=O:PointToObjectSpace(cB*V(-1.9*S,-1.3*S,-.1*S))/S q=q:Lerp(sideP,k(t,{1.85,0,2.1,1})):Lerp(behind,k(t,{2.08,0,2.36,1})) bagAt(q.X,q.Y,q.Z,-.2+k(t,{1.5,0,2.2,-.6})) local mid=(O*C((q+V(0,.75,0))*S)).Position
 for _,s in {1,-1} do local hold_=side(seller,s,mid,.98) put(seller,s,mix(mix(s==1 and hip(seller,1) or desk(seller,-1,3.12,-.6),hold_,k(t,{0,0,.4,1,1.62,1,1.95,0})),s==1 and at(seller,1,.55,-.3,.95,-.8,.1,.5,0,0,-1) or at(seller,-1,.5,-.42,1.05,-.8,.1,.5,0,0,-1),k(t,{1.9,0,2.45,1}))) end
 for _,s in {1,-1} do local h2=side(buyer,s,mid,.98) local bk=at(buyer,s,.75,-.95,-.75,-.3,-.6,-.6,-.6,0,.6) bk[4]=1.2 put(buyer,s,mix(mix(hip(buyer,s),h2,k(t,{.95,0,1.4,1})),bk,k(t,s==1 and {1.9,0,2.15,1} or {2.1,0,2.35,1}))) end
 local wh=k(t,{2.5,0,2.75,1}) feel(seller,{LipCornerPuller=k(t,{0,.9,2.1,.8,2.4,0}),Pucker=wh,Funneler=.5*wh,OuterBrowRaiser=k(t,{2.1,0,2.3,1,4.7,.8}),EyeUpperLidRaiser=k(t,{2.1,0,2.25,1,2.5,0}),EyesLookUp=k(t,{2.4,0,2.6,.8})}) feel(buyer,{LipCornerPuller=k(t,{0,.9,2.1,.8,2.5,1}),OuterBrowRaiser=k(t,{2.1,0,2.3,1}),EyeUpperLidRaiser=k(t,{2.1,0,2.25,1,2.7,.3})})
 body(m,{x=-.98,z=k(t,{0,1.88,4.7,1.92}),yaw=pi+k(t,{0,.0,1.5,.05,2.4,.95,3.1,.95,3.7,.35,4.7,.3}),lean=k(t,{0,.03,1.2,.06,2.3,-.02,2.7,.08,3.3,.0}),twist=k(t,{1.5,0,2.2,.2,3.1,.2,3.6,0}),pitch=k(t,{0,-.2,1.2,-.16,1.55,.0,2.6,.02,3.5,-.05}),turn=k(t,{0,-.1,.7,.1,1.3,.0,1.55,.1,2.15,.6,3.0,.6,3.5,-.25,4.7,-.2}),tilt=k(t,{0,.1,.8,-.06,1.5,.08,2.4,0,3.0,.1,3.6,-.1})})
 helm.CFrame=m.UpperTorso.CFrame*C(V(0,-.62,-1.5)*S)*A(.12,.25*math.sin(t*1.3),0) local hc=helm.Position for _,s in {1,-1} do local q2=side(m,s,hc,.9,-.1) if s==1 then local sc_=at(m,1,.78+.05*math.sin(t*11),1.25,.35,-.6,.7,-.2,-.5,-.5,-.4) sc_[4]=1.1 q2=mix(q2,sc_,k(t,{.05,1,1.05,1,1.55,0})) end put(m,s,s==1 and mix(q2,at(m,1,.5,.35,1.05,-.5,1,.1,-.3,0,-1),k(t,{3.2,0,3.7,1})) or mix(q2,{hc+V(0,-.66*S,0)+m.UpperTorso.CFrame.RightVector*-.1*S,(m.UpperTorso.CFrame.LookVector+m.UpperTorso.CFrame.RightVector*.4).Unit,V(0,1,0),1.1},k(t,{2.9,0,3.3,1}))) end
 face.JawDrop=talk(t,.1,4.2) face.EyesLookDown=k(t,{0,.6,1.1,.5,1.4,0}) face.EyesLookLeft=k(t,{1.3,0,1.5,.9,2.3,.4,3.0,.5,3.3,0}) face.BrowLowerer=k(t,{2.3,0,2.7,.8,4.7,.6}) face.OuterBrowRaiser=k(t,{1.3,0,1.5,.6,2.3,0}) face.LipCornerDown=k(t,{2.4,0,2.8,.5}) blinks(t,{.9,2.05,3.4}) setFace()
 local z=k(t,{0,0,2.2,1,3.3,1,4.7,.6}) shot(V(-.1,7.2,13.5),V(1.45,4.1,0),8.9-.3*z)
end
-- 8. "Antes de comprar, mira la gráfica de precios." / 9. "¿Un pico solo? Desconfía." One shot: the chart floats above (montar.py); his finger follows it.
local function chart(t) -- t runs through both scenes
 local w=k(t,{5.35,0,5.75,1,6.3,1,6.6,0}) local leave=k(t,{6.9,0,7.6,1,8.1,1.9})
 body(m,{x=-1.57+k(t,{5.2,0,5.75,.38,6.8,.38,7.35,-.35,8.05,-1.4}),z=k(t,{0,.7,5.7,.55,8,.7}),y=k(t,{6.85,0,7.0,-.05,7.3,0,7.5,-.06,7.8,0}),yaw=pi+k(t,{0,.1,5.2,.1,5.75,.6,6.4,.55,6.9,.0,7.5,-1.05}),lean=k(t,{0,.02,.8,-.1,3.5,-.08,4.6,-.1,5.2,.0,5.8,.26,6.35,.2,6.8,.0}),twist=k(t,{0,0,5.4,0,5.8,.2,6.5,0}),
  pitch=k(t,{0,.0,.5,.0,.9,.34,2.0,.38,2.6,.05,3.3,.08,3.8,.38,4.6,.4,5.0,.0,5.7,-.25,6.3,-.15,6.8,.03}),turn=k(t,{0,-.1,.8,-.18,1.6,.0,2.5,.1,3.3,.05,3.8,.25,4.6,.25,5.0,-.1,5.3,.0,5.8,.3,6.4,-.05,6.9,.1,7.4,.5,8.1,.3}),tilt=k(t,{0,.06,1,0,2.6,-.1,3.4,-.08,3.9,0,4.95,.1,5.3,-.05,6.5,.08,7.2,0})})
 local fx=k(t,{.35,-2.65,.95,-2.75,1.5,-2.8,2.2,-2.47,2.6,-2.55,3.4,-2.65,3.95,-2.47,4.7,-2.47}) local fy=k(t,{.35,4.4,.95,6.25,1.5,6.1,2.2,6.2,2.7,5.1,3.4,5.2,3.95,6.4,4.17,6.15,4.37,6.42,4.7,6.35})
 local pt=on(fx,fy,1.1,.12,1,.1,.1,-.1,1,1) local r=mix(hip(m,1),pt,k(t,{.3,0,.9,1,4.65,1,5.1,0})) r=mix(r,at(m,1,1.05,.25,.95,.25,1,.2,0,0,1),k(t,{4.75,0,5.1,1,5.35,1,5.8,0})) local sw=k(t,{6.9,0,7.25,.45,7.6,-.45,8.0,.4}) r=mix(r,stride(m,1,sw),k(t,{6.6,0,6.95,1}))
 local carry=tuck(m) if t>5.3 then local e=k(t,{5.3,0,5.8,1}) local a=helm.CFrame local b=O*C(V(HX,TAB+HB,HZ)*S)*A(0,pi-.15,0) helm.CFrame=C(a.Position:Lerp(b.Position,e)+V(0,.75*S*math.sin(e*pi),0)+D(0,0,1.0*S*math.sin(e*pi)))*a.Rotation:Lerp(b.Rotation,e) local onit={helm.Position+D(-.1*S,-.2*S,.95*S),D(.75,-.2,-.3),D(0,0,-1),1.2} local top={helm.Position+D(-.82*S,-.1*S,.25*S),D(.3,-.1,-.9),D(1,0,0),1.2} carry=mix(mix(carry,top,k(t,{5.3,0,5.5,1})),stride(m,-1,-sw),k(t,{6.05,0,6.6,1})) end put(m,1,r) put(m,-1,carry)
 face.JawDrop=math.max(talk(t,.1,3.2),talk(t,3.8,4.9),talk(t,5.3,6.6)) face.EyesLookUp=k(t,{.4,0,.7,.7,2.2,.5,2.5,0,3.6,0,3.8,.8,4.6,.6,4.8,0}) face.OuterBrowRaiser=k(t,{0,.2,.8,.7,2.5,.4,3.8,.9,4.7,.2}) face.BrowLowerer=k(t,{4.6,0,5.0,.8,6.6,.5,7.2,0}) face.LipCornerDown=k(t,{4.7,0,5.1,.6,6.8,.2}) face.LipCornerPuller=k(t,{2.4,0,2.8,.4,3.6,0,7.0,0,7.4,.5}) blinks(t,{.45,2.45,3.65,4.85,6.5}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-.15,y=k(t,{6.1,0,6.9,-.12}),lean=k(t,{0,.05,3.6,.05,4.2,.15,5.8,.12,6.2,-.05,6.9,.3,8,.34}),pitch=k(t,{0,.05,.9,.25,3,.2,4,.25,5.0,-.05,6.2,-.1,6.9,-.5,8,-.55}),turn=k(t,{0,-.5,5,-.5,6.3,-.4,6.9,-.05}),tilt=k(t,{6.2,0,7,.08})})
 for _,s in {1,-1} do local q=mix(s==1 and hip(seller,1) or desk(seller,-1,3.12,-.6),at(seller,s,.7,.1,1.05,-.2,.7,.6,0,-.1,1),s==1 and k(t,{4.0,0,4.5,1,6.2,1,6.7,0}) or k(t,{4.9,0,5.4,1,6.2,1,6.7,0})) put(seller,s,mix(q,desk(seller,s,s==1 and 1.78 or 3.12,-.6),k(t,{6.2,0,6.85,1}))) end feel(seller,{LipCornerPuller=k(t,{0,.5,3.8,.4,4.3,0}),LipCornerDown=k(t,{4,0,4.5,.6,6.8,1}),InnerBrowRaiser=1,OuterBrowRaiser=k(t,{3.8,0,4.2,1,6.2,.6,6.9,0}),EyesLookDown=k(t,{6.3,0,6.8,.8}),EyeClosed=k(t,{6.7,0,7,.45})})
 local z=k(t,{5.0,0,5.9,1}) local e=k(t,{0,0,3.7,1}) shot(V(-1.6+.8*z,6.6,13),V(-.85+1.25*z,5.72-.25*z,0),6.3-.2*e+.8*z)
end
scene[8]=function(t) sign(-3,0,0,true) chart(t) end scene[9]=function(t) sign(-3,0,0,true) chart(t+3.7) end
-- 10. "¿Tú lo habrías notado? Ponte a prueba en Spot the Scam, gratis, en Sale Place."
scene[10]=function(t) helmTable() sign(-3,0,0,true)
 body(m,{x=-.18,z=2.15,yaw=pi+k(t,{0,-.15,1.3,-.1,2.2,.15,3.8,-.12,6.4,-.05}),lean=k(t,{0,.0,.35,-.05,.65,.16,1.5,.1,2.0,-.06,3.0,.02,4.4,.05,6.4,.0}),twist=k(t,{0,-.05,.65,.12,1.6,.05,2.3,0}),pitch=k(t,{0,.05,.65,-.05,1.5,.0,2.1,.25,2.9,.22,3.3,.0,4.5,-.03,4.8,.06,6.4,.02}),turn=k(t,{0,.1,.6,-.1,1.6,-.05,2.2,-.28,3.0,-.26,3.4,-.2,6.4,-.24}),tilt=k(t,{0,0,.7,-.12,1.6,-.08,2.3,.06,3.6,-.06,4.6,.09,6.4,-.02})})
 local p_=k(t,{.2,0,.6,1,1.45,1,1.95,0}) local up=k(t,{1.75,0,2.2,1,3.0,1,3.5,0}) local th=k(t,{4.1,0,4.7,1})
 put(m,1,mix(mix(mix(hip(m,1),at(m,1,.52,.5+.05*k(t,{.55,0,.7,1,.9,0}),1.55,-.05,.05,1,-.35,-1,0),p_),at(m,1,1.05,.95,.75,.1,1,.1,-.35,0,1),up),at(m,1,.95,.25,1.1,-.1,.35,1,-.2,.9,-.3),k(t,{3.1,0,3.6,1}))) if t>4.6 then local b=k(t,{4.6,0,5.0,1}) local y=.3+.14*math.sin((t-4.8)*5.5)*k(t,{4.8,0,5.1,1,5.9,1,6.3,.2}) put(m,1,mix(at(m,1,.95,.25,1.1,-.1,.35,1,-.2,.9,-.3),at(m,1,1.0,y,1.05,-.1,.45,1,-.2,.9,-.3),b)) end
 put(m,-1,mix(mix(hip(m,-1),at(m,-1,1.25,.15,.8,.5,.35,.6,0,1,-.25),k(t,{2.5,0,3.1,1})),mix(hip(m,-1),at(m,-1,1.25,.35,.75,.45,.7,.5,-.1,.6,-.6),k(t,{4.7,0,5.2,1,6.0,1,6.4,.7})),th))
 face.JawDrop=talk(t,.1,5.8) face.OuterBrowRaiser=k(t,{0,.3,.6,.9,1.6,.5,2.2,.8,3.3,.3,4.6,.7,6.4,.3}) face.LipCornerPuller=k(t,{0,.2,1.5,.4,2.2,.8,6.4,.9}) face.BrowLowerer=k(t,{.4,0,.7,.3,1.5,0}) face.EyesLookUp=k(t,{1.9,0,2.1,.7,2.9,.5,3.1,0}) blinks(t,{1.55,3.15,4.7,5.9}) setFace()
 body(seller,{x=2.47,z=-1.92,yaw=pi-.1,y=-.25,lean=k(t,{0,.42,6.4,.46}),pitch=k(t,{0,-.1,3,-.05,3.4,.05,6.4,-.1}),turn=k(t,{0,.2,2.6,.2,3.3,-.35,4.6,-.3,5.3,.1}),tilt=k(t,{0,.16,6.4,.2})}) put(seller,-1,at(seller,-1,.28,.5,.95,-.35,1,-.1,-.1,.2,-1)) local tap=math.max(0,math.sin(t*8)) put(seller,1,on(1.85,TAB+.2+.06*tap,-.55,.25,.0,1,0,-1,0,1.2)) feel(seller,{LipCornerDown=.7,BrowLowerer=.3,EyeClosed=.25})
 local z=k(t,{0,0,.7,1,6.4,1.6}) shot(V(2.6,6.4,13.5),V(.3,5.5,1.4),6.3-.25*z)
end

-- BACKSTAGE, small and far away, in real seconds of the story. The pizza guy (Work at a Pizza Place) walks to the little castle (1), calls, throws
-- the box up, a knight catches it and hides without paying (2); he waits with his hand out for the rest of the video. A player tries the old
-- rocket jump to the yellow post and overshoots it (6). On the wall, the traffic cone is on guard.
local GX,GZ=4.3,-25.2 local CAMY=0
local function from(x,y,z,a) O=BASE*C(V(x,y,z)*S)*A(0,a or 0,0) end
local box=set:WaitForChild("PizzaBox") local function boxOn(p,rot) box:PivotTo(C(p)*(rot or O.Rotation)) end
local function still_(M_,q) q.feet={[1]={x=q.x or 0,y=0,z=(q.z or 0)+.1,yaw=-.3},[-1]={x=q.x or 0,y=0,z=(q.z or 0)-.1,yaw=.3}} for _,s in {1,-1} do q.feet[s].yaw+=q.yaw or pi end body(M_,q) end
local gap={0,3.3,7.6,11.4,15.7,19.2,24.1,28.8,32.5,36.8}
local function waiting(T,px) -- the hand out, the other on the hip, he looks at the wall, at his hand, at the wall...
 from(px or GX,1.2,GZ,pi-.55) local c=T%9 still_(pizza,{lean=-.03,twist=.05*math.sin(T*.7),pitch=k(c,{0,.45,1.6,.45,2.0,-.25,3.0,-.25,3.4,.45,6,.5,6.4,.0,7.4,.0,7.8,.45,9,.45}),turn=k(c,{0,0,1.6,0,2.0,-.35,3.0,-.35,3.4,0,6,0,6.4,.6,7.4,.6,7.8,0,9,0}),tilt=k(c,{0,0,4,.12,5.5,-.1,9,0})})
 put(pizza,1,at(pizza,1,.95,.12+.05*math.sin(T*5)*k(c,{4,0,4.3,1,5.2,1,5.5,0}),1.15,0,.15,1,0,1,-.1)) put(pizza,-1,hip(pizza,-1)) end
-- the blast: Roblox's own Fire and Smoke objects, slowed down with the rest
local hole=Instance.new("Part") hole.Anchored=true hole.CanCollide=false hole.Transparency=1 hole.Size=V(.2,.2,.2)*S hole.CFrame=away hole.Parent=workspace local trail=hole:Clone() trail.Parent=workspace
local function puff_(p,size,rise,col) local e=Instance.new("Smoke") e.Size=size e.RiseVelocity=rise e.Opacity=.5 e.Color=Color3.fromHex(col) e.TimeScale=ts e.Enabled=false e.Parent=p return e end
local boom,wake=puff_(hole,9,6,"d8d2c8"),puff_(trail,2.2,-3,"e8e4dc") local flame=Instance.new("Fire") flame.Size=16 flame.Heat=14 flame.TimeScale=ts flame.Enabled=false flame.Parent=hole
local function blast(u,at_,who) if u<0 then boom.Enabled=false wake.Enabled=false flame.Enabled=false return end hole.CFrame=C(at_) trail.CFrame=C(who) flame.Enabled=u<.25 boom.Enabled=u<.35 wake.Enabled=u<.7 end
local function backstage(sc,T) for _,M_ in {guard,pizza,jumper} do for _,p in M_:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end end boxOn(V(0,-900,0)) set.Launcher.CFrame=away
 if sc==1 then from(0,1.2,0) local dx,dz=GX+8.6,GZ+22 local u=math.min(1,T/3.3) gait(pizza,-8.6+dx*u,-22+dz*u,pi+math.atan2(dx,dz),"walk15",T*1.15) put(pizza,1,at(pizza,1,.95,.42,1.0,.1,.2,1,0,1,0)) put(pizza,-1,at(pizza,-1,.95,.42,1.0,.1,.2,1,0,1,0)) local c=pizza.UpperTorso.CFrame boxOn((pizza.RightHand.Position+pizza.LeftHand.Position)/2+c.LookVector*.45*S+V(0,.3*S,0),c.Rotation)
 elseif sc==2 then from(GX,1.2,GZ,pi-.55-.78*(1-k(T,{0,0,.5,1}))) -- he looks up at the wall
  local turnin=1-k(T,{0,0,.4,1}) local thr=1.75 still_(pizza,{yaw=pi+.95*turnin*0,y=k(T,{1.2,0,1.5,-.45,1.72,.0,2.0,0}),lean=k(T,{0,.0,.5,-.1,1.2,.0,1.5,.3,1.75,-.25,2.2,-.05}),pitch=k(T,{0,.0,.4,.5,1.3,.5,1.5,.15,1.8,.55,3.0,.5,3.3,-.2,3.7,-.2,4.1,.45})})
  local call=k(T,{.25,0,.5,1,1.0,1,1.25,0}) local sy=k(T,{0,.1,1.2,.1,1.5,-.55,1.75,1.15,2.1,.9}) local hold_=T<2.5 and 1-k(T,{1.95,0,2.45,1}) or 0
  for _,s in {1,-1} do local q=at(pizza,s,.72,sy,1.15-.35*k(T,{1.5,0,1.75,1}),0,.25,1,0,1,-.2) if s==-1 then q=mix(q,at(pizza,-1,.45,.95,.8,-.2,1,-.2,-.9,0,-.3),call) end put(pizza,s,mix(s==1 and at(pizza,1,.95,.12,1.15,0,.15,1,0,1,-.1) or hip(pizza,-1),q,hold_)) end
  local c=pizza.UpperTorso.CFrame local held=T<thr and (c*V(0,(sy+.15)*S,-(1.5-.35*k(T,{1.5,0,1.75,1}))*S)) local pO=O
  local top=k(T,{.75,0,1.15,1,3.05,1,3.5,0}) from(7.2,10.8-3.35+(-5)*(1-top),-32.2,-.0) still_(guard,{z=-1.1*k(T,{2.65,0,3.05,1})-1.6*(1-k(T,{.98,0,1.25,1})),yaw=pi-.05,lean=k(T,{.9,.1,1.5,.2,2.2,.25,2.5,-.05,3.0,.1}),pitch=k(T,{1,-.35,1.7,-.4,2.2,.1,2.5,-.2,3.0,-.3}),turn=k(T,{2.6,0,2.8,.35,3.0,.3})}) local ct=2.42
  local gc=guard.UpperTorso.CFrame local got=gc*V(0,(k(T,{2.42,.5,2.75,.62,3.0,.5}))*S,-(1.35-.25*k(T,{2.7,0,3.0,1}))*S) for _,s in {1,-1} do put(guard,s,mix(at(guard,s,1.05,.35,1.05,.1,.5,.8,-.4,.2,.9),side(guard,s,got,.95,-.1),k(T,{1.6,0,2.3,1}))) end
  O=pO if T<thr then boxOn(held,c.Rotation) _G.thrown=held elseif T<ct then local a=(c*V(0,1.3*S,-1.15*S)) local u=(T-thr)/(ct-thr) boxOn(a:Lerp(got,u)+V(0,4*1.7*S*u*(1-u),0),c.Rotation:Lerp(gc.Rotation,u)*A(0,u*2*pi,0)) else boxOn(got,gc.Rotation) end if T>3.5 or T<.75 then for _,p in guard:GetDescendants() do if p:IsA("BasePart") then p.CFrame=away end end if T>3.5 then boxOn(V(0,-900,0)) end end
 else waiting(gap[sc]+T-7.6,sc==6 and 15 or sc==10 and -1.65 or nil) end
 if sc==6 then T+=.95 -- the rocket jump; it is over when the definition comes in
  local go=1.45 local sx,sz=-4.6,-24.5 local dx,dz=-6.4,-9.5 local len=1.2 local a=math.atan2(dx,dz) local u=math.max(0,T-go) local vy,gv=27,16 from(sx+dx/len*u,1.2+math.max(-14,vy*u-gv*u*u/2),sz+dz/len*u,a)
  local fly_=k(T,{go,0,go+.15,1}) local kick=math.sin(T*13) local tip=-.9*k(T,{go,0,go+1.4,1,go+3,2.2})
  if u<=0 then still_(jumper,{y=k(T,{0,0,.7,0,1.1,-.35,1.3,-.95,go-.03,-.5}),lean=k(T,{0,-.05,.6,.0,1.1,.25,go,.3}),pitch=k(T,{0,.45,.55,.45,.9,-.4,go,-.3}),turn=k(T,{0,.05,.5,-.05})})
  else body(jumper,{tip=tip,lean=-.25+.1*kick,pitch=.1,turn=.3*kick,roll=.1*kick,feet={[1]={x=0,z=.5+.5*kick,y=.55+.2*kick,yaw=pi-.3},[-1]={x=0,z=.2-.5*kick,y=.5-.2*kick,yaw=pi+.3}}}) O=O*C(V(0,HT[jumper],0)*S)*A(tip,0,0)*C(V(0,-HT[jumper],0)*S) end
  local aim=k(T,{.45,0,.95,1}) local g_=at(jumper,1,.55,-.25-.35*aim,1.0-.25*aim,-.2,-.2-.9*aim,1-.6*aim,-.4,-.3,-.2) local l_=at(jumper,-1,-.05,-.55-.45*aim,1.25-.35*aim,-.4,-.2-.6*aim,.9-.4*aim,.2,1,0) local ba=T*15 put(jumper,1,mix(g_,at(jumper,1,1.3,.7+.35*math.sin(ba),.3,.6,.9,.1,0,0,1),fly_)) put(jumper,-1,mix(l_,at(jumper,-1,1.3,.5+.5*math.cos(ba),.3*math.sin(ba),.9,.5,.1,0,0,1),fly_))
  local h=jumper.RightHand.CFrame local c=jumper.UpperTorso.CFrame local d=c:VectorToWorldSpace(V(-.25,-.15-.95*aim,-1+.85*aim).Unit) set.Launcher.CFrame=CFrame.lookAt(h.Position+d*.55*S,h.Position+d*3*S,c.UpVector+c.LookVector)*A(-pi/2,0,0)
  blast(T-go,(BASE*C(V(sx,1.3,sz)*S)).Position,jumper.LowerTorso.Position) else blast(-1) end
 O=BASE end

local gui=Instance.new("ScreenGui") gui.IgnoreGuiInset=true gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local bits={} for i=0,9 do local b=Instance.new("Frame") b.BorderSizePixel=0 b.Size=UDim2.fromOffset(20,20) b.AnchorPoint=Vector2.new(1,0) b.Position=UDim2.new(1,-4,0,4+i*28) b.Parent=gui bits[i]=b end
bits[9].BackgroundColor3=Color3.new(1,0,0)
for _,q in CAST.B and CAST.B:GetChildren() or set.B:GetChildren() do if q:IsA("MeshPart") and (q.Name:find("Leg") or q.Name=="LowerTorso") then q.Material=Enum.Material.Fabric end end -- plastic trousers shone in patches
local worn={} for _,M_ in CAST do for _,a in M_:GetChildren() do if a:IsA("Accessory") then local h=a:WaitForChild("Handle") local t=h:FindFirstChild("HatAttachment") or h:FindFirstChild("HairAttachment") table.insert(worn,{h=h,M=M_,o=M_.Head:WaitForChild(t.Name).CFrame*t.CFrame:Inverse()}) end end end
local SINCE={0} for i=1,9 do SINCE[i+1]=SINCE[i]+(VOZ and VOZ[i].n or math.floor(LEN[i]*FPS+.5))/FPS end local n,last=0,nil local EYES={"EyesLookRight","EyesLookLeft","EyesLookDown","EyesLookUp"}
Run:BindToRenderStep("take",Enum.RenderPriority.Last.Value,function()
 cam.CameraType=Enum.CameraType.Scriptable
 local sc=RS:GetAttribute("scene") or 1 local still=RS:GetAttribute("still") local i=still or 0
 if RS:GetAttribute("go") then i=math.min(math.floor(n/(RS:GetAttribute("K") or K)),(VOZ and VOZ[sc].n or math.floor(LEN[sc]*FPS+.5))) n+=1 elseif not still then n=0 end
 if last~=sc then last=sc L.Ambient=Color3.fromRGB(176,174,172) L.OutdoorAmbient=Color3.fromRGB(190,190,194) for _,p in {buyer,bag,helm} do for _,q in p:GetDescendants() do if q:IsA("BasePart") then q.CFrame=away end end if p:IsA("BasePart") then p.CFrame=away end end end
 for b=0,8 do bits[b].BackgroundColor3=bit32.band(i,2^b)~=0 and Color3.new(1,1,1) or Color3.new() end
 local t=i/FPS if VOZ then t=warp(sc,i) end O=BASE SC,TT,LIFE=sc,t,i/FPS+SINCE[sc]
 far=0 PASS=1 clearFace() scene[sc](t+.09) -- the eyes arrive before the head
 PASS=2 clearFace() scene[sc](t) O=BASE backstage(sc,t) O=BASE look(BASE,false)
 local nr=RS:GetAttribute("near") if nr then local w=RS:GetAttribute("wide") or 8 shot(nr+(RS:GetAttribute("eye") or V(0,2,16)),nr,w) end for _,q in worn do q.h.CFrame=q.M.Head.CFrame*q.o end
 RS:SetAttribute("far",far) RS:SetAttribute("at",i)
end)
-- film({1,2}): films these scenes one after the other. From outside: ReplicatedStorage.Do:Invoke("film",{1,2})
function _G.film(list) local out={} RS:SetAttribute("still",nil) for _,s in list do RS:SetAttribute("go",false) RS:SetAttribute("scene",s) task.wait(.4) RS:SetAttribute("go",true) local N=VOZ and VOZ[s].n or math.floor(LEN[s]*FPS+.5) local t0=os.clock() repeat task.wait() until (RS:GetAttribute("at") or 0)>=N or os.clock()-t0>60 table.insert(out,s..":"..RS:GetAttribute("at")) end RS:SetAttribute("go",false) return table.concat(out," ") end
local do_=Instance.new("BindableFunction") do_.Name="Do" do_.OnInvoke=function(what,list) return _G[what](list) end do_.Parent=RS
