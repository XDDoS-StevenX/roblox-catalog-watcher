-- 67. The jump over the bench and the kick: salto.luau on the real bodies, in the town of helado.luau. Joined inside it by mk_actor.py
-- needs the people and props of salto_set.luau in workspace.Take, and in ReplicatedStorage Motion and Salto (cargar.luau)
LEN[67]=7.4 if set:FindFirstChild("Hela2") then local nina,leo2,hela=who("Nina"),who("Leo2"),who("Hela2")
 for i_,M_ in {nina,leo2,hela} do table.insert(CAST,M_) LEAD[M_]=true ID[M_]=(14+i_)*41 HT[M_]=3.192 for _,n in {"LeftLowerLeg","RightLowerLeg","LowerTorso","LeftLowerArm","RightLowerArm"} do M_[n].Size*=V(.982,1,.982) end end
 local belt,bench,shoebox=nina.Belt,who("Bench"),who("Box") local BON,BOFF=belt:GetAttribute("on"),belt:GetAttribute("off") local Mo2,SA local USED={} bench:PivotTo(away) shoebox:PivotTo(away)
 local function faceOf(M_,q) local f=M_.Head:FindFirstChildOfClass("FaceControls") if not f then return end for n in USED do if not q[n] then f[n]=0 end end for n,v in q do if n:match("^%u") then USED[n]=true f[n]=v end end end
 local lamp=who("Lamp") local lampAt=lamp and lamp:GetPivot()
 scene[67]=function(t) if not Mo2 then Mo2=require(RS:WaitForChild("Motion")) SA=require(RS:WaitForChild("Salto")) end
  FOC=V(EX,0,EZ) town_() local g=gy(EX,EZ) cart:PivotTo(C(V(EX-5.6,gy(EX-5,EZ-8),EZ-8)*S)*A(0,.3,0)) if lamp then lamp:PivotTo(lampAt*C(0,0,-60)) end -- the lamp post of the corner stood between the camera and Leo
  if PASS==1 then return end
  local r=SA.frame(math.max(0,t),{leo2,nina,hela},Mo2,nil,S,C(V(EX,g,EZ)*S)) cone(1,r.props[1]) belt.CFrame=nina[BON].CFrame*BOFF bench:PivotTo(C(V(EX-1.5,g,EZ-.55)*S)*A(0,pi,0)) shoebox:PivotTo(r.box)
  for i,M_ in {leo2,nina,hela} do faceOf(M_,r.face[i]) end
  local c,o=r.cam,V(EX,g,EZ) shot(c[1]+o,c[2]+o,c[3]) MOOD=DAY({focus=V(EX+2,4,EZ-.5),sharp=5,near=.1,far=.12,key={1,"fff4e0",V(EX-4,8,EZ+10),V(EX+2,3.5,EZ)}}) end end
