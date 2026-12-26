-- Films an item (alone or on an animated character) in Roblox Studio: every item with effects (Steven wants Roblox's own, not
-- ours) and those whose parts Roblox keeps private, which bajar.mjs can't have. How to use it, in an empty Baseplate:
--   1. In ReplicatedStorage: the accessory as "I<item id>" (InsertService:LoadAsset); the characters by name
--      (Players:CreateHumanoidModelFromUserId for a player; the bacon is outfit 131929496 with Head and Face 0, shirt 144076358,
--      pants 144076760, hair 63690008, skin 242 243 243 and the classic face.png on the head); and Clips/R6 and Clips/R15 with the official
--      animations (KeyframeSequence, ids in personajes.mjs), named as there. This file goes in StarterPlayerScripts.
--   2. Set the attributes of ReplicatedStorage before Play: id (0: only the character), worn, who, half (studs from the middle
--      to the side), up (height of the camera), dist, from and n (first and last frame), acts ("wave:0.4:2.1;dance2:2.6:7"), base
--      and spin (seconds), take, go = false.
--      (optional: headless, when the item is the head; bald, when it covers the hair; lift, studs to raise a small hat over the
--      bacon hair, 0.42 for a crown; off, added to the number that is written, so that several takes share one folder of frames).
--   3. Start recording, set go = true, wait (n - from + 3) * 8 frames, stop. For another take: go = false, new values, take + 1.
--      A recording stops by itself at 30 seconds, 208 frames of video: for more, set hold = true (everything freezes, the
--      effects too), stop, start another recording, hold = false, and go on. The cuts join without a jump. filmar_tandas.lua does all this for a list of takes.
--   Traps of a new Baseplate: delete Atmosphere and the effects in Lighting (they turn the black wall gray); the bacon comes with
--   the newest head (put mesh 7430070993, no TextureID, no FaceControls) and with AnimationConstraints instead of Motor6D (make a
--   Motor6D from each one: Part0, Part1, C0 and C1 are its two attachments), or it does not move. Studio must be on the screen.
-- Each frame of video lasts 8 frames of screen: 4 over black and 4 over white, so the cut knows what is see-through; the squares
-- on the side write the number of the frame. The camera lies on its side to use the whole screen.
-- A see-through item needs a dark sky in the video, or it can hardly be seen.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local get = function(name) return RS:GetAttribute(name) end
local clean = function() end
local K = 8

local function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end

local function clip(sequence)
	local tracks, last = {}, 0
	for _, key in sequence:GetChildren() do
		if key:IsA("Keyframe") then
			last = math.max(last, key.Time)
			for _, pose in key:GetDescendants() do
				if pose:IsA("Pose") and pose.Weight > 0 then
					tracks[pose.Name] = tracks[pose.Name] or {}
					table.insert(tracks[pose.Name], { key.Time, pose.CFrame })
				end
			end
		end
	end
	for _, list in tracks do table.sort(list, function(a, b) return a[1] < b[1] end) end
	return { tracks = tracks, seconds = last }
end

local function at(c, u, loop)
	if c.make then return c.make(u) end
	if loop then u %= c.seconds end
	local out = {}
	for name, list in c.tracks do
		local result = list[#list][2]
		for i = 1, #list do
			if list[i][1] > u then
				local a, b = list[math.max(1, i - 1)], list[i]
				result = if b[1] > a[1] then a[2]:Lerp(b[2], math.clamp((u - a[1]) / (b[1] - a[1]), 0, 1)) else b[2]
				break
			end
		end
		out[name] = result
	end
	return out
end

local function character(item, spot)
	local rig = RS[get("who")]:Clone()
	rig.Parent = workspace
	rig:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	rig.HumanoidRootPart.Anchored = true
	if rig:FindFirstChild("Animate") then rig.Animate:Destroy() end
	if get("id") ~= 0 then item.Parent = rig end
	local weld = Instance.new("Weld")
	local place = rig.Head.HatAttachment
	for _, d in rig:GetDescendants() do if d:IsA("Attachment") and d.Name == spot.Name and not d:FindFirstAncestorWhichIsA("Accoutrement") then place = d end end
	weld.Part0, weld.Part1, weld.C0, weld.C1 = place.Parent, item.Handle, place.CFrame + Vector3.new(0, 1, -0.28) * (get("lift") or 0), spot.CFrame
	weld.Parent = item.Handle
	item.Handle.Anchored, item.Handle.CanCollide = false, false
	if get("bald") then -- the item covers the whole head: no hair through it
		for _, x in rig:GetChildren() do if x:IsA("Accoutrement") and x ~= item then x:Destroy() end end
	end
	if get("headless") then -- the item is the head
		rig.Head.Transparency = 1
		for _, d in rig.Head:GetChildren() do if d:IsA("Decal") then d.Transparency = 1 end end
		for _, x in rig:GetChildren() do if x:IsA("Accoutrement") and x ~= item then x:Destroy() end end
	end
	local classic = rig:FindFirstChild("Torso") ~= nil
	if classic then -- slightly thinner limbs: no two faces in the same plane (z-fighting)
		for _, l in { "Right Arm", "Left Arm" } do rig[l].Size = Vector3.new(1, 2, 0.97) end
		for _, l in { "Right Leg", "Left Leg" } do rig[l].Size = Vector3.new(0.95, 2, 0.96) end
	end
	local joints, clips, plan = {}, {}, {}
	for _, j in rig:GetDescendants() do if j:IsA("Motor6D") and j.Part1 then joints[j.Part1.Name] = { j, j.C0 } end end
	for _, s in RS.Clips[if classic then "R6" else "R15"]:GetChildren() do clips[s.Name] = clip(s) end
	if classic then
		clips.shrug = { seconds = 1.7, make = function(u)
			local k = ease(u / 0.3) * (1 - ease((u - 1.35) / 0.35))
			local arm = CFrame.Angles(-1.2 * k * (1 + 0.08 * math.sin(u * 9)), 0, 0)
			return { ["Right Arm"] = arm, ["Left Arm"] = arm, Head = CFrame.Angles(0, 0.22 * k, 0) }
		end }
	end
	for name, a, b in string.gmatch(get("acts"), "(%w+):([%d%.]+):([%d%.]+)") do
		table.insert(plan, { clips[name], tonumber(a), tonumber(b), name:sub(1, 5) == "dance" })
	end
	return rig, function(t, T)
		local now = at(clips.idle, T, true)
		for _, p in plan do
			local k = math.min(ease((t - p[2]) / 0.22), 1 - ease((t - p[3] + 0.2) / 0.25))
			if t >= p[2] and t <= p[3] + 0.1 and k > 0 then
				local nextPose, mix = at(p[1], t - p[2], p[4]), {}
				for name in joints do mix[name] = (now[name] or CFrame.identity):Lerp(nextPose[name] or CFrame.identity, k) end
				now = mix
			end
		end
		for name, j in joints do j[1].C0 = j[2] * (now[name] or CFrame.identity) end
	end
end

local function film()
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	local cam = workspace.CurrentCamera
	repeat task.wait() cam.CameraType = Enum.CameraType.Scriptable until cam.CameraType == Enum.CameraType.Scriptable
	local sun = game:GetService("Lighting"):GetSunDirection()
	local W = CFrame.lookAt(Vector3.new(0, 100, 0), Vector3.new(0, 100, 0) - Vector3.new(sun.X, 0, sun.Z).Unit) * CFrame.Angles(0, 0.5, 0)
	local item = if get("id") == 0 then RS:FindFirstChildWhichIsA("Accoutrement"):Clone() else RS["I" .. get("id")]:Clone()
	for _, d in item:GetDescendants() do -- the effects slow down as much as the recording
		if d:IsA("ParticleEmitter") or d:IsA("Fire") then d.TimeScale = 2 / K elseif d:IsA("Beam") then d.TextureSpeed *= 2 / K end
	end
	local spot, rig, pose = item.Handle:FindFirstChildWhichIsA("Attachment"), nil, nil
	if get("worn") then rig, pose = character(item, spot) else item.Parent = workspace item.Handle.Anchored = true end

	local gui = Players.LocalPlayer.PlayerGui
	local wall = Instance.new("Part")
	wall.Anchored, wall.Size, wall.CFrame, wall.Parent = true, Vector3.new(400, 400, 1), W * CFrame.new(0, 0, -60), workspace
	-- A bright part, not a SurfaceGui: a SurfaceGui is drawn over see-through items (Frostfall Valkyrie) and hides them.
	wall.Material, wall.CastShadow = Enum.Material.Neon, false
	local marks = Instance.new("ScreenGui")
	marks.IgnoreGuiInset, marks.Parent = true, gui
	local bits = {}
	for i = 0, 12 do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.Size, f.AnchorPoint = 0, UDim2.fromOffset(22, 22), Vector2.new(1, 0)
		f.Position = if i < 6 then UDim2.new(1, -4, 0, 4 + i * 28) else UDim2.new(1, -4, 1, -26 - (i - 6) * 28)
		f.Parent = marks
		bits[i] = f
	end
	bits[12].BackgroundColor3 = Color3.new(1, 0, 0)
	game:GetService("ContentProvider"):PreloadAsync({ item })
	task.wait(2)

	local n = 0
	Run:BindToRenderStep("film", Enum.RenderPriority.Last.Value, function()
		if not get("go") then n = 0 end
		local i = math.min(get("from") + math.floor(n / K), get("n"))
		local t = i / 30
		wall.Color = if n % K >= K / 2 then Color3.new(0.5, 0.5, 0.5) else Color3.new(0, 0, 0)
		for b = 0, 11 do bits[b].BackgroundColor3 = if bit32.band(i + (get("off") or 0), 2 ^ b) ~= 0 then Color3.new(1, 1, 1) else Color3.new(0, 0, 0) end
		if rig then
			local T, spin = t + get("base"), get("spin")
			local turn = if t < spin then 0 else -(1 - ease((t - spin) / 1.1)) * math.pi * 2
			rig.HumanoidRootPart.CFrame = W * CFrame.new(0.14 * math.sin(T * 0.7), 0.2 * math.sin(T * 1.05), 0)
				* CFrame.fromEulerAnglesYXZ(0.12 + 0.1 * math.sin(T * 0.8 + 1), math.pi + 0.3 * math.sin(T * 0.95 - 0.7) + turn, 0.12 * math.sin(T * 0.75))
			pose(t, T)
		else
			item.Handle.CFrame = W * CFrame.fromEulerAnglesXYZ(0.42 + 0.12 * math.sin(t * 0.8), math.pi + 0.8 * math.sin(0.75 * t - 0.6), 0.12 * math.sin(t * 0.7)) * spot.CFrame.Rotation:Inverse()
		end
		cam.FieldOfView = 2 * math.deg(math.atan(get("half") / get("dist")))
		cam.CFrame = W * CFrame.new(0, get("up"), get("dist")) * CFrame.Angles(0, 0, math.pi / 2)
		cam.Focus = W
		if not get("hold") then n += 1 end
	end)
	clean = function()
		Run:UnbindFromRenderStep("film")
		for _, x in { item, wall, marks } do x:Destroy() end
		if rig then rig:Destroy() end
	end
end

film()
RS:GetAttributeChangedSignal("hold"):Connect(function()
	for _, d in workspace:GetDescendants() do if d:IsA("ParticleEmitter") or d:IsA("Fire") then d.TimeScale = if get("hold") then 0 else 2 / K end end
end)
RS:GetAttributeChangedSignal("take"):Connect(function() clean() film() end)
