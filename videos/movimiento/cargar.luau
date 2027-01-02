-- In Edit, in a COPY of the filming place: loads actor, Motion, Pelea and Roblox's emotes. return function(sha)
return function(sha) local H=game:GetService("HttpService") local RS=game:GetService("ReplicatedStorage") local base="https://raw.githubusercontent.com/XDDoS-StevenX/roblox-catalog-watcher/"..sha.."/videos/"
 local function module(name,path) local m=RS:FindFirstChild(name) if m then m:Destroy() end m=Instance.new("ModuleScript") m.Name=name m.Source=H:GetAsync(base..path) m.Parent=RS end
 module("Motion","movimiento/motion.luau") module("Pelea","movimiento/pelea.luau") module("Salto","movimiento/salto.luau")
 local P=game:GetService("StarterPlayer").StarterPlayerScripts local a=P:FindFirstChild("Actor") or Instance.new("LocalScript") a.Name="Actor" a.Source=H:GetAsync(base.."pueblo/actor.luau") a.Parent=P
 local ids={getout=10714345862,point2=10714395441,tantrum=10714340558,disagree=10714065135,agree=10713954623,confused=4940561610,sad=10714392876,shrug=10714374484,shy=10714369325,cower=4940563117,bored=10713992055,haha=10714350889,beckon=10713984554,happy=10714352626,hello=10714359093,sneaky=10714358528,dizzy=10714066964,walk15=913402848,run15=913376220,idle=507766388}
 local f=RS:FindFirstChild("Moves") if not f then f=Instance.new("Folder") f.Name="Moves" f.Parent=RS end local bad={}
 for n,id in ids do if not f:FindFirstChild(n) then local ok,q=pcall(function() return game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync("rbxassetid://"..id) end) if ok then q.Name=n q.Parent=f else table.insert(bad,n.." "..tostring(q)) end end end
 return #f:GetChildren().." moves; missing: "..table.concat(bad,", ") end
