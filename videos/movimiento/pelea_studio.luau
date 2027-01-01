-- 66. The quarrel of scene 45, acted with movimiento/motion.luau: pelea.luau on the real bodies, town, cart and cones of helado.luau. Joined inside it by mk_actor.py
-- needs in ReplicatedStorage: Motion (motion.luau), Pelea (pelea.luau), Moves (the KeyframeSequences of clips.mjs, by name): movimiento/cargar.luau puts them there
LEN[66]=5.5 local Mo_,PE,MV_
scene[66]=function(t) if not Mo_ then Mo_=require(RS:WaitForChild("Motion")) PE=require(RS:WaitForChild("Pelea")) MV_={} for _,q in RS:WaitForChild("Moves"):GetChildren() do MV_[q.Name]=Mo_.clip(q) end end
 FOC=V(EX,0,EZ) town_() local g=gy(EX,EZ) cart:PivotTo(C(V(EX+2.9,gy(EX+3,EZ-10),EZ-10)*S)*A(0,.3,0)) if PASS==1 then return end
 local people={leo,ana,hela} local r=PE.frame(math.max(0,t),people,Mo_,MV_,S,C(V(EX,g,EZ)*S))
 for i,c in r.props do cone(i,c*C(0,(.52-.36*cs)*S,0)) end
 for i,q in r.face do local M_=people[i] local e={JawDrop=q.jaw or 0,BrowLowerer=.9*(q.angry or 0),LipCornerDown=.5*(q.angry or 0),OuterBrowRaiser=q.up or 0,EyeClosed=q.shut or 0,LipCornerPuller=q.smile or 0}
  if q.look then local d=M_.Head.CFrame:PointToObjectSpace(q.look) local yaw,pit=math.atan2(d.X,-d.Z)/.6,math.atan2(d.Y,math.abs(d.Z))/.5 e.EyesLookRight=math.clamp(yaw,0,.9) e.EyesLookLeft=math.clamp(-yaw,0,.9) e.EyesLookUp=math.clamp(pit,0,.8) e.EyesLookDown=math.clamp(-pit,0,.8) end feel(M_,e) end
 local z=Mo_.curve(t,{0,0,5.5,1}) shot(V(EX+.5,g+4.1,EZ+12-.7*z),V(EX-.15,g+3.1,EZ),8.9-.5*z) MOOD=DAY({focus=V(EX,4,EZ-.5),sharp=4,near=.1,far=.12,key={1,"fff4e0",V(EX-4,8,EZ+10),V(EX,3.5,EZ)}}) end
