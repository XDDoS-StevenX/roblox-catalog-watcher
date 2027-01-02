-- The last cut: an ANIMATION TEST that Steven asked for (2 Jan 2027: "intenta replicar esa escena en studio"), after the end of canto IX of Limbus Company. NOT for publishing.
-- Studied frame by frame: long dark silence, one red gleam, a whip into the stance, stillness, white, the hands, the click, flashes of 1 to 3 frames, and the cut is seen only as lines across the whole picture.
-- LOGIC: she (Ryo) stands right of him and faces left; he (Rien) faces right, to her. She passes him, so she ends on his left with her back to him. No blood: he only understands late, and kneels.
-- frame(t,{ryo,rien},Mo,CL,S): one unit = S studs. Gives sword and sheath (X: to the tip, Y: back of the curve; origin: the guard, the mouth) and the camera
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local pi=math.pi local S_={people=2,blocks={1,1},len=17.4}
S_.T={close=3.2,gleam=4.1,whip=5.4,stance=5.53,coil=7.35,white=8.6,hands=9.3,jolt1=10.2,jolt2=10.75,click=11.3,flash=12.1,red=13.6,kneel=15.0} local T=S_.T
S_.sword=.7 -- units of the sword for one stud of the model
local function along(p,tip,up) tip=tip.Unit local y=(up-tip*up:Dot(tip)).Unit return CFrame.fromMatrix(p,tip,y) end
local function off(Y,f,r) return V(-math.sin(Y)*f+math.cos(Y)*r,0,-math.cos(Y)*f-math.sin(Y)*r) end
function S_.frame(t,M,Mo,CL,S) S=S or 1 local cv=Mo.curve local ryo,rien=M[1],M[2] local sword,sheath,cam local w=Mo.wait(t,2.2) local at=C()
 local H,HR=Mo.height(ryo,S),Mo.height(rien,S) local face={} local rf={"x","y","z","yaw","pitch"}
 local breath=math.sin(t*1.9)
 local he={x=40,y=HR-.03,z=0,yaw=-pi/2-.5,R={x=40.3,y=0,z=.3},L={x=39.7,y=0,z=-.3}}
 if t<T.whip then -- 1. she holds the sword against her face and does not move: only breath, and the weight that goes slowly to one leg
  local Y=-pi/2-.7 local o=off(Y,-.16,.33) local p=off(Y,.18,-.36)
  local br=.018*breath local q={x=.03*w.weight,y=H-.03+br*.5,z=0,yaw=Y,lean=.07-br,twist=.05,pitch=-.3+.03*breath*.5-.05*cv(t,{0,0,3,1}),tilt=-.1,turn=.04,sway=.03,R={x=o.X,y=0,z=o.Z,yaw=Y-.28},L={x=p.X,y=0,z=p.Z,yaw=Y+.16}}
  Mo.figure(ryo,S,1,at,q) local U=ryo.UpperTorso.CFrame
  Mo.hand(ryo,1,{-.2,.12+br,-1.3,palm=V(-.35,0,1)},S) Mo.hand(ryo,-1,{.5,-.58+br,-1.25,palm=V(-.35,0,1)},S)
  local g=U*(V(-.36,1.12,-.98)*S) local foot=g+V(.02,-4,-.03)*S sword=along(g,(foot-g),U.LookVector*-1) sheath=sword
  if t<T.close then local z=cv(t,{0,0,T.close,1}) cam={V(.3,3.7-.3*z,15),V(.25-.2*z,4.5-1.6*z,0),3.9+3.9*z} else local z=cv(t,{T.close,0,T.whip,1}) cam={V(2.6,4.35,11),V(.28,3.92,0),2.75-.16*z} end
  face[1]=Mo.face(t,{0,"rest",T.gleam-.06,"cut"},{})
 elseif t<T.hands then -- 2. the stance: she lands low, slides a little, and then nothing for more than a second. 3. she coils
  local u=t-T.stance local Y=pi/2+.36 local slide=.5*math.exp(-math.max(0,u)*7) local co=cv(t,{T.coil,0,T.coil+.75,1,T.white+.7,1.12}) local land=u<0 and 1 or math.exp(-u*6)*math.cos(u*9)
  local d=off(Y,slide,0) local f,b=off(Y,1.6,.3),off(Y,-1.62,-.45)
  local q={x=d.X*.9+.1,y=1.9-.16*land-.2*co+.012*breath,z=d.Z*.9,yaw=Y-.12*co,tip=.22+.05*co,lean=.34+.08*land+.14*co,twist=-.3+.42*co,roll=-.05,pitch=.42-.06*co,turn=.12-.3*co,tilt=.08,hips=.05,R={x=f.X+d.X,y=0,z=f.Z+d.Z,yaw=Y-.1},L={x=b.X+d.X,y=0,z=b.Z+d.Z,yaw=Y+.95}}
  Mo.figure(ryo,S,1,at,q) local U=ryo.UpperTorso.CFrame local near=cv(t,{T.stance,.7,T.stance+.3,0,T.coil-.25,0,T.coil+.1,1}) -- the right hand hangs open beside the hilt, and closes on it only when she coils
  local tip=V(-.82,.3-.12*co,.62) local gp=V(-.2-.06*co,-.5,-1.12) sword=along(U*(gp*S),U:VectorToWorldSpace(tip),U.UpVector) sheath=sword
  local hilt=gp-tip.Unit*.45 Mo.hand(ryo,1,{hilt.X+.1*(1-near),hilt.Y+.06+.05*(1-near),hilt.Z-.1*(1-near),palm=V(-.4,-.9,.2)},S) local lp=gp+tip.Unit*.42 Mo.hand(ryo,-1,{-lp.X,lp.Y-.04,lp.Z,palm=V(-.4,.7,.5)},S)
  local z=cv(t,{T.stance,0,T.coil,1}) local zc=cv(t,{T.coil,0,T.hands,1}) cam={V(.3,2.7,15),V(.25,2.75-.25*zc,0),7.4-.3*z-1.1*zc}
  face[1]=Mo.face(t,{0,"cut"},{})
 elseif t<T.flash then -- 4. the two hands; the body is not drawn (S_.only)
  Mo.figure(ryo,S,1,at,{x=0,y=H,z=-30,yaw=pi,R={x=.3,y=0,z=-30},L={x=-.3,y=0,z=-30}})
  local function hit(a) local u=t-a return u<0 and 0 or math.exp(-u*9)*math.cos(u*38) end local pull=cv(t,{T.jolt1-.3,0,T.jolt1,.35,T.jolt2,.55,T.click-.04,.6,T.click,1}) local j=.035*hit(T.jolt1)+.05*hit(T.jolt2)+.03*hit(T.click) local tr=.006*math.sin(t*47)*cv(t,{T.hands,0,T.jolt1,1,T.click,1,T.click+.05,0})
  local tip=V(-.62,-.76,-.1).Unit local g=V(.1+j,4.15+j*.6+tr,0) local open=.02+.3*cv(t,{T.click-.02,0,T.click+.05,1}) sword=along(g*S,tip,V(-.76,.62,0)) sheath=along((g+tip*open)*S,tip,V(-.76,.62,0))
  local function arm(s,p,dir) dir=dir.Unit local P=s==1 and "Right" or "Left" local y=-dir local x=(V(0,0,1):Cross(y)).Unit*-1 local R=CFrame.fromMatrix(V(0,0,0),x,y) for n,d in {Hand=0,LowerArm=.66,UpperArm=1.3} do end
   local h=ryo[P.."Hand"] h.CFrame=C(p*S)*R local l,u=ryo[P.."LowerArm"],ryo[P.."UpperArm"] l.CFrame=C((p-dir*-.66)*S)*R u.CFrame=C((p-dir*-1.8)*S)*R end
  arm(1,g-tip*.52+V(0,0,.16),V(.9,-.62,.12)) arm(-1,g+tip*(open+.62)+V(0,0,.16),V(-.96,-.2,.12)) S_.only=true
  local z=cv(t,{T.hands,0,T.flash,1}) cam={V(0,4.1,12),V(.02,4.1,0),3.25-.3*z}
 else -- 5. she has passed him. 6. he understands
  local u=t-T.flash local Y=pi/2+.42 local X,Z=-.95,1.5 local s=.55*math.exp(-u*1.5) local d=off(Y,-s,0) local f,b=off(Y,1.45,.25),off(Y,-1.35,-.45) local ease_=cv(t,{T.kneel-.2,0,T.kneel+1.4,1})
  local q={x=X+d.X,y=1.95+.02*breath,z=Z+d.Z,yaw=Y,tip=.16,lean=.2-.05*ease_,twist=.35,roll=.06,pitch=.16-.32*ease_,turn=-.25+.1*ease_,R={x=X+f.X+d.X,y=0,z=Z+f.Z+d.Z,yaw=Y-.1},L={x=X+b.X+d.X,y=0,z=Z+b.Z+d.Z,yaw=Y+.9}}
  Mo.figure(ryo,S,1,at,q) local U=ryo.UpperTorso.CFrame Mo.hand(ryo,1,{1.25,1.0-.05*ease_,-1.1,palm=V(-.5,0,-.8)},S)
  local gp=V(-.45,-.55,-.95) local tip=V(-.74,-.02,.7) sheath=along(U*(gp*S),U:VectorToWorldSpace(tip),U.UpVector) local lp=gp+tip.Unit*.4 Mo.hand(ryo,-1,{-lp.X,lp.Y,lp.Z,palm=V(-.4,.7,.5)},S)
  local h=ryo.RightHand.CFrame.Position local bd=V(.1,.98,.12).Unit sword=along(h+bd*(.5*S),bd,V(.98,-.1,0))
  local k=cv(t,{T.kneel,0,T.kneel+.55,1}) local sit=cv(t,{T.kneel+.45,0,T.kneel+.95,1}) local nod=cv(t,{T.kneel-.75,0,T.kneel-.1,1}) local YR=-pi/2-.62 local hx,hz=2.35,-2.3 local a,c=off(YR,-.05,.34),off(YR,.1,-.36) local a2,c2=off(YR,-.95,.34),off(YR,-.9,-.36)
  he={x=hx,y=HR-.03-.85*k-.42*sit,z=hz,yaw=YR,tip=.06*k,lean=.02+.1*nod+.16*sit,pitch=.05-.4*nod-.12*sit,tilt=.05+.07*sit,twist=-.06,roll=.04*sit,sway=.02,
   R={x=hx+a.X+(a2.X-a.X)*k,y=.16*k,z=hz+a.Z+(a2.Z-a.Z)*k,yaw=YR-.18,pitch=-1.35*k,free=k},L={x=hx+c.X+(c2.X-c.X)*k,y=.16*k,z=hz+c.Z+(c2.Z-c.Z)*k,yaw=YR+.2,pitch=-1.35*k,free=k}}
  local z=cv(t,{T.flash,0,S_.len,1}) cam={V(-.3,3.3,16),V(-.3,3.0,-.5),8.3+1.0*z} face[1]=Mo.face(t,{0,"cut",T.kneel+.3,"rest"},{}) face[2]=Mo.face(t,{0,"calm",T.kneel-.85,"late"},{T.kneel-.5}) end
 Mo.figure(rien,S,1,at,he) if t>=T.flash then local k=cv(t,{T.kneel-.1,0,T.kneel+.75,1}) Mo.hand(rien,1,Mo.between({.35,.05,-1.0,palm=V(-.3,0,1)},{1.12,-1.0,-.45},k),S) Mo.hand(rien,-1,Mo.between({1.2,-1.05,-.12},{1.15,-1.05,-.35},k),S) else Mo.hand(rien,1,{1.2,-1,-.1},S) Mo.hand(rien,-1,{1.2,-1,-.1},S) end
 local k=S_.sword*S local boxes={} local function box(c,l,x,y,w_,col) table.insert(boxes,{c=c*C((x)*S,y*S,0),s=V(l,w_,w_),k=col}) end box(sword,1.35,-.7,0,.16,"#a02020") box(sword,.05,0,0,.42,"#caa24a") box(sword,3.9,1.98,0,.08,"#eeeeee") box(sheath,4,2,.02,.17,"#3a3a8c")
 for i=1,2 do local o=face[i] or {} face[i]=o o.jaw=o.JawDrop or 0 o.angry=o.LeftBrowLowerer or 0 o.up=0 o.shut=o.RightEyeClosed or 0 end
 return {props={},boxes=boxes,face=face,cam=cam,sword=sword,sheath=sheath,only=t>=T.hands and t<T.flash} end
return S_
