-- "The Town Nobody Fixes": acted frame by frame, 30 per second. LocalScript for Play in a place with the set of set.luau, everything x3.
-- Attributes of ReplicatedStorage: scene (1-16), still (a frame, to look at it) or go = true (films from frame 0). Each frame of video lasts
-- K frames of screen; the squares on the side write its number. The camera lies on its side. Made by mk_actor.py: helpers of videos/precio.
local set=workspace:WaitForChild("Take") local function who(n) return set:WaitForChild(n) end
local m,mayor,mail,ana,leo,sol,abu=who("B"),who("Mayor"),who("Mail"),who("Ana"),who("Leo"),who("Sol"),who("Abu")
local SCL={} local function copy(n,k) local q=m:Clone() q.Name=n q.Parent=set q:ScaleTo(q:GetScale()*k) return q end local tiny,older=copy("Tiny",.56),copy("Older",.97) m:ScaleTo(m:GetScale()*.8) SCL[m],SCL[tiny],SCL[older]=.8,.56,.97 -- the boy now, on his first day, and in the photo
local CAST={m,mayor,mail,ana,leo,sol,abu,tiny,older} local LEAD={} local ID={} local HT={} for i,M in CAST do LEAD[M]=true ID[M]=i*41 HT[M]=SCL[M] and 3.183*SCL[M] or 3.192 end
local L=game:GetService("Lighting") local Run=game:GetService("RunService") local RS=game:GetService("ReplicatedStorage")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles local S,K,FPS=3,5,30 local pi=math.pi
local BASE=C() -- the grass between the bacon's house (-z) and the street (+z)
local O=BASE local FOC=V(0,0,-35)
local LEN={2.6,2.8,3.3,2.9,2.6,3.2,2.6,4.2,2.9,2.4,2.6,5.4,2.6,2.8,3.3,2.8, 2.8,2.2,2.4,2.4,2.8,1.8, 3,2.3,2.6,2.2,2.4,2.5,2.7,2.5,2.0,2.8,1.8,2.7,2.6,2.4,2.4,2.8,2.8,2.6,2.7,2.5,2.7,1.9, 3,2.4,2.6,2.6,2.8,2.2,2.8,2.8,2.4,2.6,2.6,2.2,2.2,2.2,2.4,2.5,3,3,2.4,2.8,2.8}
