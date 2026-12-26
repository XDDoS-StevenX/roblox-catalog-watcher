-- Films several takes in a row (Studio, together with filmar.lua). LocalScript in StarterPlayerScripts. The takes are in the
-- attribute "takes" of ReplicatedStorage, one per line: id who|- half up n base acts|- off lift bald(0|1)
-- The attribute "first" says which one to start with. Each time "step" changes it films up to 208 frames (what fits in one
-- recording) and then sets rec = true; busy = false means that it is ready for the next recording, and at = 99 that all is done.
local RS = game:GetService("ReplicatedStorage")
local Rendered = game:GetService("RunService").RenderStepped
local takes = {}
for line in string.gmatch(RS:GetAttribute("takes"), "[^\n]+") do table.insert(takes, string.split(line, " ")) end

local function hold(on) -- the effects freeze too, so that the cuts join
	RS:SetAttribute("hold", on)
	for _, e in workspace:GetDescendants() do if e:IsA("ParticleEmitter") or e:IsA("Fire") then e.TimeScale = if on then 0 else 0.25 end end
end

local i, left = RS:GetAttribute("first") - 1, 0
local function load()
	i += 1
	local take = takes[i]
	if not take then RS:SetAttribute("at", 99) return end
	RS:SetAttribute("go", false)
	RS:SetAttribute("hold", false)
	RS:SetAttribute("worn", take[2] ~= "-")
	RS:SetAttribute("who", take[2])
	RS:SetAttribute("acts", if take[7] == "-" then "" else take[7])
	RS:SetAttribute("bald", take[10] == "1")
	RS:SetAttribute("from", 0)
	for name, k in { id = 1, half = 3, up = 4, n = 5, base = 6, off = 8, lift = 9 } do RS:SetAttribute(name, tonumber(take[k])) end
	RS:SetAttribute("take", RS:GetAttribute("take") + 1)
	task.wait(5)
	left = tonumber(take[5]) + 3
	RS:SetAttribute("at", i)
end

RS:SetAttribute("busy", true)
task.wait(6)
load()
RS:SetAttribute("busy", false)
RS:GetAttributeChangedSignal("step"):Connect(function()
	RS:SetAttribute("busy", true)
	hold(false)
	RS:SetAttribute("go", true)
	local frames = math.min(left, 208)
	for _ = 1, frames * 8 do Rendered:Wait() end
	left -= frames
	hold(true)
	RS:SetAttribute("rec", true)
	if left <= 0 then task.wait(3) load() end
	RS:SetAttribute("busy", false)
end)
