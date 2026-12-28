local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Util = {}
Util.UP = Vector3.yAxis

local Maid = {}
Maid.__index = Maid
function Maid.new()
	return setmetatable({ items = {} }, Maid)
end
function Maid:Add(item)
	table.insert(self.items, item)
	return item
end
function Maid:Clean()
	local items = self.items
	self.items = {}
	for i = #items, 1, -1 do
		local item = items[i]
		local success, result = pcall(function()
			local typeName = typeof(item)
			if typeName == "function" then
				item()
			elseif typeName == "RBXScriptConnection" then
				item:Disconnect()
			elseif typeName == "Instance" or typeName == "table" and item.Destroy then
				item:Destroy()
			end
		end)
		if not success then warn("[Crossing] cleanup step failed: " .. tostring(result)) end
	end
end
Util.Maid = Maid

function Util.clamp01(x): number
	return math.clamp(x, 0, 1)
end
function Util.seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
function Util.smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
function Util.ease(p, p2, p3)
	return Util.smooth(Util.seg(p, p2, p3))
end
function Util.lerp(a, b, t)
	return a + (b - a) * t
end
function Util.flat(lookVector)
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end
function Util.slerpDir(vector, p, alpha)
	local dot = math.clamp(vector:Dot(p), -1, 1)
	if dot > 0.9995 then return vector:Lerp(p, alpha).Unit end
	if dot < -0.9995 then
		local cross = vector:Cross(Util.UP)
		if cross.Magnitude < 0.001 then cross = vector:Cross(Vector3.xAxis) end
		local unit = cross.Unit
		return if alpha < 0.5 then Util.slerpDir(vector, unit, alpha * 2) else Util.slerpDir(unit, p, (alpha - 0.5) * 2)
	end
	local angle = math.acos(dot)
	return ((vector * math.sin((1 - alpha) * angle) + p * math.sin(alpha * angle)) / math.sin(angle)).Unit
end
function Util.shake(p, p2, value: number?)
	value = value or 0
	return Vector3.new(
		math.noise(p * 13.1, value + 1.3),
		math.noise(p * 11.7, value + 7.9),
		math.noise(p * 9.3, value + 4.1)
	)
		* p2
		* 2
end
function Util.bezier2(p, p2, p3, alpha)
	return p:Lerp(p2, alpha):Lerp(p2:Lerp(p3, alpha), alpha)
end

function Util.rayParams(options): RaycastParams
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	for _, option in ipairs(options or {}) do
		table.insert(filterDescendantsInstances, option)
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	return raycastParams
end
function Util.groundY(vector, raycastParams, p)
	local raycastResult = Workspace:Raycast(
		Vector3.new(vector.X, vector.Y + 7, vector.Z),
		Vector3.new(0, -24, 0),
		raycastParams
	)
	return if raycastResult then raycastResult.Position.Y else p
end

function Util.portalFrame(model)
	local pivot = model:GetPivot()
	local out = Util.flat(pivot.LookVector)
	local v = { model = model, P = pivot.Position, out = out, up = Util.UP, side = out:Cross(Util.UP) }
	local layer_1_Veil = model:FindFirstChild("Layer_1_Veil", true)
	if layer_1_Veil and layer_1_Veil:IsA("BasePart") then
		v.C = layer_1_Veil.Position + out * 0.2
	else
		v.C = pivot.Position + Util.UP * 10 - out * 2.3
	end
	v.radius = if layer_1_Veil and layer_1_Veil:IsA("BasePart") then math.min(layer_1_Veil.Size.X, 30) * 0.36 else 9
	function v.W(p, p2, value: number?)
		return v.P + out * p + v.side * p2 + Util.UP * (value or 0)
	end
	function v.fs(x): (number, number)
		local vector = x - v.P
		return vector:Dot(out), vector:Dot(v.side)
	end
	return v
end

function Util.cover(object, displayOrder)
	local crossingCover = Instance.new("ScreenGui")
	crossingCover.Name = "CrossingCover"
	crossingCover.IgnoreGuiInset = true
	crossingCover.ResetOnSpawn = false
	crossingCover.DisplayOrder = displayOrder or 9000
	crossingCover.ScreenInsets = Enum.ScreenInsets.None
	crossingCover:SetAttribute("CrossingGui", true)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BorderSizePixel = 0
	frame.BackgroundTransparency = 1
	frame.Parent = crossingCover
	crossingCover.Parent = LocalPlayer:WaitForChild("PlayerGui")
	object:Add(crossingCover)
	local v = { gui = crossingCover, alpha = 0 }
	function v.set(alpha, backgroundColor)
		v.alpha = math.clamp(alpha, 0, 1)
		frame.BackgroundTransparency = 1 - v.alpha
		if backgroundColor then frame.BackgroundColor3 = backgroundColor end
	end
	return v
end

function Util.sounds(maid, soundIds)
	local crossingSounds = Instance.new("Folder")
	crossingSounds.Name = "CrossingSounds"
	crossingSounds.Parent = SoundService
	local sfx = SoundService:FindFirstChild("SFX", true)
	if sfx and not sfx:IsA("SoundGroup") then sfx = nil end
	local v = { list = {}, folder = crossingSounds }
	function v.play(key, volume, data): Instance?
		local soundId = soundIds[key]
		if not soundId or soundId == "" then return nil end
		local sound = Instance.new("Sound")
		sound.Name = "Cross_" .. key
		sound.SoundId = soundId
		sound.Volume = volume or 0.5
		sound.SoundGroup = sfx
		sound.PlaybackSpeed = data and data.speed or 1
		sound.Parent = crossingSounds
		if data and data.at then sound.TimePosition = data.at end
		if data and data.loop then sound.Looped = true end
		sound:Play()
		table.insert(v.list, sound)
		return sound
	end
	function v.stopAll(value: number?)
		for _, instance in ipairs(v.list) do
			if instance.Parent then
				TweenService:Create(instance, TweenInfo.new(value or 0.25), { Volume = 0 }):Play()
				Debris:AddItem(instance, (value or 0.25) + 0.1)
			end
		end
		v.list = {}
	end
	maid:Add(function()
		v.stopAll(0.2)
		Debris:AddItem(crossingSounds, 0.6)
	end)
	return v
end

function Util.musicHold(value: number?)
	local flag = false
	local music = SoundService:FindFirstChild("Music")
	if not music then
		music = Instance.new("SoundGroup")
		music.Name = "Music"
		music.Parent = SoundService
	end
	if music and music:IsA("SoundGroup") then
		local crossingDuck = Instance.new("EqualizerSoundEffect")
		crossingDuck.Name = "CrossingDuck"
		crossingDuck.Priority = 11
		crossingDuck.LowGain = 0
		crossingDuck.MidGain = 0
		crossingDuck.HighGain = 0
		crossingDuck.Parent = music
		TweenService:Create(
			crossingDuck,
			TweenInfo.new(math.max(value or 0.3, 0.03), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ LowGain = -70, MidGain = -70, HighGain = -70 }
		):Play()
		return function(value)
			if flag then return end
			flag = true
			if not crossingDuck.Parent then return end
			local tween = TweenService:Create(
				crossingDuck,
				TweenInfo.new(value or 2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ LowGain = 0, MidGain = 0, HighGain = 0 }
			)
			tween.Completed:Connect(function() crossingDuck:Destroy() end)
			tween:Play()
		end
	end
	local backgroundMusic = SoundService:FindFirstChild("BackgroundMusic")
	if not backgroundMusic or not backgroundMusic:IsA("Sound") then return function() end end
	local volume = backgroundMusic.Volume
	TweenService:Create(backgroundMusic, TweenInfo.new(value or 0.3), { Volume = 0 }):Play()
	return function(value)
		if not flag then
			flag = true
			TweenService:Create(backgroundMusic, TweenInfo.new(value or 2), { Volume = volume }):Play()
		end
	end
end

function Util.hushWorld(maid, p, duration)
	local count = 0
	for _, sound in ipairs(Workspace:GetDescendants()) do
		if sound:IsA("Sound") and sound.IsPlaying and sound.Looped and sound.Volume > 0 then
			local volume = sound.Volume
			TweenService:Create(sound, TweenInfo.new(duration), { Volume = volume * p }):Play()
			maid:Add(function()
				if sound.Parent then
					TweenService:Create(sound, TweenInfo.new(0.8), { Volume = volume }):Play()
				end
			end)
			count += 1
			if count >= 40 then
				break
			end
		end
	end
end

function Util.lockPlayer(maid)
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	pcall(function()
		local playerModule = LocalPlayer.PlayerScripts:FindFirstChild("PlayerModule")
		if playerModule then
			local controls = require(playerModule):GetControls()
			controls:Disable()
			maid:Add(function() controls:Enable() end)
		end
	end)

	local screenGuis = {}
	local function hide(screenGui)
		if screenGui:IsA("ScreenGui") and screenGui.Enabled and not screenGui:GetAttribute("CrossingGui") then
			screenGui.Enabled = false
			table.insert(screenGuis, screenGui)
		end
	end
	for _, child in ipairs(playerGui:GetChildren()) do
		hide(child)
	end
	maid:Add(playerGui.ChildAdded:Connect(function(child)
		task.defer(function()
			if child.Parent == playerGui then
				hide(child)
			end
		end)
	end))
	maid:Add(function()
		for _, item in ipairs(screenGuis) do
			if item.Parent then item.Enabled = true end
		end
	end)

	local coreGuiTypes = {
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.Backpack,
		Enum.CoreGuiType.EmotesMenu,
		Enum.CoreGuiType.Health,
	}
	for _, coreGuiType in ipairs(coreGuiTypes) do
		local success, result = pcall(function() return StarterGui:GetCoreGuiEnabled(coreGuiType) end)

		if coreGuiType == Enum.CoreGuiType.Chat and LocalPlayer:GetAttribute("CrossingChat") then
			success = true
			result = true
			LocalPlayer:SetAttribute("CrossingChat", nil)
		end
		if success and result then
			pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, false) end)
			maid:Add(function()
				pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, true) end)
			end)
		end
	end
end

function Util.takeCamera(maid)
	local currentCamera = Workspace.CurrentCamera
	local v = {
		type = currentCamera.CameraType,
		fov = currentCamera.FieldOfView,
		cf = currentCamera.CFrame,
		zoom = (currentCamera.Focus.Position - currentCamera.CFrame.Position).Magnitude,
	}
	currentCamera.CameraType = Enum.CameraType.Scriptable
	maid:Add(function()
		currentCamera.CFrame = v.exit or v.cf
		currentCamera.FieldOfView = v.fov
		currentCamera.CameraType = if v.type == Enum.CameraType.Scriptable then Enum.CameraType.Custom else v.type
	end)
	return currentCamera, v
end

function Util.hideCharacter(maid, instance)
	local descendants = {}
	local descendants2 = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			table.insert(descendants, descendant)
		elseif
			(
				descendant:IsA("BillboardGui")
				or descendant:IsA("ParticleEmitter")
				or descendant:IsA("Beam")
				or descendant:IsA("Trail")
				or descendant:IsA("Highlight")
			)
			and descendant.Enabled
		then
			descendant.Enabled = false
			table.insert(descendants2, descendant)
		end
	end
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and not humanoidRootPart.Anchored then
		humanoidRootPart.Anchored = true
		maid:Add(function()
			if humanoidRootPart.Parent then humanoidRootPart.Anchored = false end
		end)
	end
	local v = { hidden = true }
	function v.step()
		if v.hidden then
			for _, descendant in ipairs(descendants) do
				descendant.LocalTransparencyModifier = 1
			end
		end
	end
	function v.show()
		v.hidden = false
		for _, descendant in ipairs(descendants) do
			if descendant.Parent then descendant.LocalTransparencyModifier = 0 end
		end
		for _, descendant in ipairs(descendants2) do
			if descendant.Parent then descendant.Enabled = true end
		end
	end
	maid:Add(v.show)
	return v
end

function Util.makeActor(a, b)
	local success, result = pcall(function()
		local controllers = LocalPlayer.PlayerScripts:WaitForChild("Controllers", 3)
		local throwModules = controllers and controllers:WaitForChild("ThrowModules", 3)
		local hatchCine = throwModules and throwModules:WaitForChild("HatchCine", 3)
		local avatarActor = hatchCine and hatchCine:WaitForChild("AvatarActor", 3)
		return avatarActor and require(avatarActor)
	end)
	if not success or not result then return nil, "AvatarActor module not found" end
	local success2, result2, v = pcall(result.new, a, b)
	if not success2 then return nil, tostring(result2) end
	if not result2 then return nil, v end
	return result2, result
end

function Util.fadeActor(p, p2)
	for _, descendant in ipairs(p.model:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = if descendant.Name == "HumanoidRootPart" then 1 else p2
		end
	end
end

function Util.timeline(name, callback, callback2)
	local elapsed = 0
	local done = false
	local v
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if done then return end
		dt = math.min(dt, 1 / 12)
		local crossingHold = LocalPlayer:GetAttribute("CrossingHold")
		if typeof(crossingHold) == "number" and crossingHold < elapsed + dt then
			dt = math.max(crossingHold - elapsed, 0)
		end
		elapsed += dt
		local success, result = pcall(callback, elapsed, dt)
		if not success then
			v = result
			done = true
			return
		end
		if callback2(elapsed) then done = true end
	end)
	while not done do
		task.wait()
	end
	RunService:UnbindFromRenderStep(name)
	if v then warn("[Crossing] " .. name .. " stopped early: " .. tostring(v)) end
	return elapsed, v
end

function Util.cues(list)
	table.sort(list, function(a, b) return a[1] < b[1] end)
	local i = 1
	return function(x)
		while list[i] and list[i][1] <= x do
			local callback = list[i][2]
			i += 1
			local success, result = pcall(callback)
			if not success then warn("[Crossing] cue failed: " .. tostring(result)) end
		end
	end
end

function Util.seq(...): NumberSequence
	local numberSequenceKeypoints = {}
	for _, v in ipairs({ ... }) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v[1], v[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function Util.new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

function Util.fxPart(parent, cframe, size)
	return Util.new("Part", {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1,
		Size = size or Vector3.new(0.2, 0.2, 0.2), CFrame = cframe, Name = "CrossFx",
	}, parent)
end
return Util