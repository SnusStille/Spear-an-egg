local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HuntEncounterConfig = require(Shared:WaitForChild("HuntEncounterConfig"))
local EggMutationLooks = require(Shared:WaitForChild("EggMutationLooks"))

local color = Color3.fromRGB(255, 238, 205)
local white = Color3.new(1, 1, 1)
local dict = { Normal = 0, Golden = 1, Chrome = 2, Void = 3, Rainbow = 4, Astral = 5 }
local dict2 = { Normal = 0, Big = 1, Huge = 2, Giant = 3, Colossal = 4, Titan = 5 }

local v = {
	Glow = "rbxassetid://85097580970216",
	Star = "rbxassetid://72390704396252",
	Star4 = "rbxassetid://124016390931885",
	Ring = "rbxassetid://127723997863676",
	Pressure = "rbxassetid://95770097223048",
	Streak = "rbxassetid://129403021329283",
	Ribbon = "rbxassetid://79600020375033",
	Glint = "rbxassetid://74067789537595",
	Aura = "rbxassetid://100692561203711",
}
task.spawn(function()
	local list = {}
	for _, v2 in pairs(v) do
		table.insert(list, v2)
	end
	pcall(function() ContentProvider:PreloadAsync(list) end)
end)

local function holdAt()
	if not RunService:IsStudio() then return nil end
	local debugFusionHoldAt = Players.LocalPlayer:GetAttribute("DebugFusionHoldAt")
	return if type(debugFusionHoldAt) == "number" then debugFusionHoldAt else nil
end

local function quality()
	local v = 1
	pcall(function()
		local savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
		if savedQualityLevel >= 1 and savedQualityLevel <= 3 then v = 0.55 end
	end)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		v = math.min(v, 0.6)
	end
	return v
end

local EggFusionFx = {}
EggFusionFx.__index = EggFusionFx

local currentEggFusionSfx
local function soundTemplate()
	local sound = HuntEncounterConfig.Fusion and HuntEncounterConfig.Fusion.Sound
	if type(sound) ~= "string" or sound == "" then return nil end
	if not currentEggFusionSfx then
		local eggFusionSfx = Instance.new("Sound")
		eggFusionSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		eggFusionSfx.Name = "EggFusionSfx"
		eggFusionSfx.SoundId = sound
		currentEggFusionSfx = eggFusionSfx
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync({ eggFusionSfx }) end) end)
	end
	return currentEggFusionSfx
end
local eggFusionCuesBySoundId = {}
local function evTemplate(soundId)
	if type(soundId) ~= "string" or soundId == "" then return nil end
	local eggFusionCue = eggFusionCuesBySoundId[soundId]
	if not eggFusionCue then
		eggFusionCue = Instance.new("Sound")
		eggFusionCue.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		eggFusionCue.Name = "EggFusionCue"
		eggFusionCue.SoundId = soundId
		eggFusionCuesBySoundId[soundId] = eggFusionCue
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync({ eggFusionCue }) end) end)
	end
	return eggFusionCue
end
local function playCue(soundId, volume: number, playbackSpeed: number)
	local eggFusionCue = evTemplate(soundId)
	if not eggFusionCue then return nil end
	local clone = eggFusionCue:Clone()
	clone.Volume = volume
	clone.PlaybackSpeed = playbackSpeed
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then clone.SoundGroup = sfx end
	clone.Parent = SoundService
	clone:Play()
	clone.Ended:Connect(function() clone:Destroy() end)
	task.delay(6, function()
		if clone.Parent then clone:Destroy() end
	end)
	return clone
end

local function choke(instance, duration: number)
	if not instance or not instance.Parent then return end
	local volume = instance.Volume
	local startTime = os.clock()
	task.spawn(function()
		while instance.Parent and os.clock() - startTime < duration do
			instance.Volume = volume * (1 - (os.clock() - startTime) / duration)
			task.wait()
		end
		if instance.Parent then instance:Destroy() end
	end)
end
task.defer(function()
	local fusion = HuntEncounterConfig.Fusion
	if fusion then
		evTemplate(fusion.SoundHit)
		evTemplate(fusion.SoundFinal)
		soundTemplate()
	end
end)

local sounds = {}
local function pooled(soundId, p: string)
	if type(soundId) ~= "string" or soundId == "" then return nil end
	local text = soundId .. "#" .. p
	local sound = sounds[text]
	if sound and sound.Parent then return sound end
	local sound2 = Instance.new("Sound")
	sound2.Name = "EggFusionCue_" .. p
	sound2.SoundId = soundId
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound2.SoundGroup = sfx end
	sound2.Parent = SoundService
	sounds[text] = sound2
	return sound2
end
local function playPooled(soundId, text: string, volume: number, playbackSpeed: number)
	local pooled2 = pooled(soundId, text)
	if not pooled2 then return nil end
	pooled2:Stop()
	pooled2.TimePosition = 0
	pooled2.Volume = volume
	pooled2.PlaybackSpeed = playbackSpeed
	pooled2:Play()
	return pooled2
end
task.defer(function()
	local fusion = HuntEncounterConfig.Fusion
	if not fusion then return end
	local list = {}
	for i = 1, 6 do
		local pooled2 = pooled(fusion.SoundHit, "hit" .. i)
		if pooled2 then table.insert(list, pooled2) end
	end
	local pooled2 = pooled(fusion.SoundFinal, "final")
	if pooled2 then table.insert(list, pooled2) end
	pcall(function() ContentProvider:PreloadAsync(list) end)
end)
local function perEvent(): boolean
	local fusion = HuntEncounterConfig.Fusion
	return fusion ~= nil and type(fusion.SoundHit) == "string" and fusion.SoundHit ~= ""
end

local function sm(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end
local function ns(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2], item[3] or 0))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function colOf(kind: string?)
	local def = kind and EggMutationLooks.Defs[kind]
	if not def or kind == "Normal" then return color end
	if kind == "Rainbow" then return Color3.fromHSV(os.clock() * 0.6 % 1, 0.55, 1) end
	return def.rim or def.light and def.light.color or color
end
local function part(name: string, parent)
	local part2 = Instance.new("Part")
	part2.Name = name
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Transparency = 1
	part2.Size = Vector3.new(0.2, 0.2, 0.2)
	part2.Parent = parent
	return part2
end

local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Rate = 0
	particleEmitter.LightInfluence = 0
	particleEmitter.LockedToPart = false
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

function EggFusionFx.new(fe, ci: number, t0: number)
	local fusion = HuntEncounterConfig.Fusion
	local self = setmetatable({}, EggFusionFx)
	self.fe = fe
	self.ci = ci
	self.t0 = t0
	self.T = math.clamp(tonumber(fusion.Time) or 0.84, 0.3, 2.5)
	self.chosen = fe.eggs[ci]
	self.byIdx = {}
	self.absorbed = 0
	self.pulses = {}
	self.kicks = {}
	self.growFrom, self.growAt = 1, nil
	self.q = quality()
	self.motion = if GuiService.ReducedMotionEnabled then 0.3 else 1
	local centre = self:Centre()
	local list = {}
	for i, egg in ipairs(fe.eggs) do
		if i ~= ci and egg.model and egg.model.Parent and not egg.gone then
			local position = egg.model:GetPivot() * Vector3.new(0, egg.H * 0.45, 0)
			table.insert(list, {
				i = i, e = egg, col = colOf(egg.lookName), look = egg.lookName,
				rank = (dict[egg.lookName or "Normal"] or 0) * 10 + (dict2[egg.size or "Normal"] or 0), dist = (
					position - centre
				).Magnitude,
			})
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	local index
	local rank = -1
	for i, item in ipairs(list) do
		if rank < item.rank then
			index = i
			rank = item.rank
		end
	end
	if index and index ~= #list then table.insert(list, table.remove(list, index)) end
	local len = #list

	local fly = math.clamp(tonumber(fusion.Fly) or 0.16, 0.08, 0.5)
	local gap = math.clamp(tonumber(fusion.Gap) or 0.11, 0.04, 0.6)
	local finalPause = math.clamp(tonumber(fusion.FinalPause) or 0.1, 0, 0.6)
	local lastArr = fly
	for i, item in ipairs(list) do
		local sum = fly + (i - 1) * gap + (if i == len and len > 1 then finalPause else 0)
		item.k = i
		item.s = sum - fly
		item.fly = fly
		item.final = i == len
		item.power = if len > 1 then (i - 1) / (len - 1) else 1
		self.byIdx[item.i] = item
		lastArr = sum
	end
	self.T = math.max(self.T, lastArr + 0.02)
	self.list = list
	self.n = len
	self.lastArr = lastArr

	local eggFusionFx = Instance.new("Folder")
	eggFusionFx.Name = "EggFusionFx"
	eggFusionFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
	self.folder = eggFusionFx
	local h = self.chosen.H
	local _q = self.q
	local core = part("FusionCore", eggFusionFx)
	self.core = core
	local zOffset = math.clamp(self.chosen.R * 1.2, 1, 4)

	self.fxFlash = emitter(core, {
		Texture = v.Glow, LightEmission = 1, Brightness = 6, ZOffset = zOffset + 0.5,
		Size = ns({ { 0, 0 }, { 0.25, h * 1.1 }, { 1, h * 1.3 } }), Transparency = ns({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.09), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360),
	})
	self.fxStar = emitter(core, {
		Texture = v.Star4, LightEmission = 1, Brightness = 5, ZOffset = zOffset + 0.8,
		Size = ns({ { 0, h * 0.25 }, { 0.3, h * 0.75 }, { 1, h * 0.2 } }), Transparency = ns({
			{ 0, 0 },
			{ 0.7, 0.2 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.1, 0.15), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120),
	})
	self.fxStarW = emitter(core, {
		Texture = v.Star, LightEmission = 1, Brightness = 8, ZOffset = zOffset + 1, Color = ColorSequence.new(white),
		Size = ns({ { 0, h * 0.15 }, { 0.3, h * 0.45 }, { 1, 0 } }), Transparency = ns({ { 0, 0 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.08, 0.12), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360),
	})
	self.fxStreak = emitter(core, {
		Texture = v.Streak, LightEmission = 1, Brightness = 4, ZOffset = zOffset,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = ns({ { 0, 1.5 }, { 1, 0 } }), Rotation = NumberRange.new(-90),
		Size = ns({ { 0, h * 0.1 }, { 0.2, h * 0.16 }, { 1, 0 } }), Transparency = ns({
			{ 0, 0 },
			{ 0.6, 0.2 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.18, 0.32), Speed = NumberRange.new(h * 7, h * 13), Drag = 9, SpreadAngle = Vector2.new(180, 180),
	})
	self.fxRing = emitter(core, {
		Texture = v.Ring, LightEmission = 1, Brightness = 3, ZOffset = zOffset - 0.3,
		Size = ns({ { 0, h * 0.5 }, { 1, h * 1.7 } }), Transparency = ns({ { 0, 0.15 }, { 0.6, 0.55 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.24), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360),
	})
	self.fxAura = emitter(core, {
		Texture = v.Aura, LightEmission = 1, Brightness = 1.4, ZOffset = -zOffset, LockedToPart = true,
		Size = ns({ { 0, h * 0.9 }, { 1, h * 1.35 } }), Transparency = ns({ { 0, 0.35 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.3), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
	})
	self.fxSuck = emitter(core, {
		Texture = v.Glow, LightEmission = 1, Brightness = 3, ZOffset = zOffset - 0.5,
		Size = ns({ { 0, h * 2.6 }, { 1, 0 } }), Transparency = ns({ { 0, 1 }, { 0.3, 0.45 }, { 1, 0.2 } }),
		Lifetime = NumberRange.new(0.11), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-600, -500),
	})
	self.fxWave = emitter(core, {
		Texture = v.Pressure, LightEmission = 1, Brightness = 3, ZOffset = zOffset - 0.4,
		Size = ns({ { 0, h * 0.6 }, { 1, h * 4.2 } }), Transparency = ns({ { 0, 0.05 }, { 0.5, 0.45 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.42), Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360),
	})
	self.fxEmber = emitter(core, {
		Texture = v.Glint, LightEmission = 1, Brightness = 4, ZOffset = zOffset,
		Size = ns({ { 0, 0 }, { 0.15, math.clamp(h * 0.06, 0.12, 0.45) }, { 1, 0 } }), Transparency = ns({
			{ 0, 0 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(h * 2, h * 6), Drag = 4, Acceleration = Vector3.new(0, h * 0.8, 0),
		SpreadAngle = Vector2.new(180, 180),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Range = 0
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Color = color
	pointLight.Parent = core
	self.light = pointLight
	local launch = part("FusionLaunch", eggFusionFx)
	self.launch = launch
	self.fxLaunch = emitter(launch, {
		Texture = v.Glow, LightEmission = 1, Brightness = 3,
		Size = ns({ { 0, 0 }, { 0.3, h * 0.6 }, { 1, h * 0.8 } }), Transparency = ns({ { 0, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.14), Speed = NumberRange.new(0.01),
	})
	self.fxLaunchStreak = emitter(launch, {
		Texture = v.Streak, LightEmission = 1, Brightness = 3,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = ns({ { 0, 1.2 }, { 1, 0 } }), Rotation = NumberRange.new(-90),
		Size = ns({ { 0, h * 0.07 }, { 1, 0 } }), Transparency = ns({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.15, 0.25), Speed = NumberRange.new(h * 4, h * 8), Drag = 9, SpreadAngle = Vector2.new(180, 180),
	})
	for _, item in ipairs(list) do
		local comet = part("FusionComet", eggFusionFx)
		local y = math.clamp(item.e.R * 0.55, 0.3, 2)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, y, 0)
		attachment.Parent = comet
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0, -y, 0)
		attachment2.Parent = comet
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Texture = v.Ribbon
		trail.TextureMode = Enum.TextureMode.Stretch
		trail.FaceCamera = true
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Brightness = 3
		trail.Lifetime = 0.12
		trail.MinLength = 0.02
		trail.Color = ColorSequence.new(white, item.col)
		trail.WidthScale = ns({ { 0, 1 }, { 1, 0.1 } })
		trail.Transparency = ns({ { 0, 0 }, { 1, 1 } })
		trail.Enabled = false
		trail.Parent = comet
		local head = emitter(comet, {
			Texture = v.Glow, LightEmission = 1, Brightness = 4, Color = ColorSequence.new(white, item.col), LockedToPart = true,
			Size = ns({ { 0, item.e.H * 0.75 }, { 1, item.e.H * 0.35 } }), Transparency = ns({ { 0, 0.2 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.06), Speed = NumberRange.new(0.01),
		})
		item.comet = comet
		item.trail = trail
		item.head = head
	end

	self.skipReadyAt = os.clock() + 0.12
	ContextActionService:BindActionAtPriority(
		"EggFusionSkip",
		function(_, userInputState)
			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			if os.clock() < self.skipReadyAt or self.done or self.skipped then
				return Enum.ContextActionResult.Pass
			end
			self.skipRequested = true
			return Enum.ContextActionResult.Sink
		end,
		false,
		3300,
		Enum.UserInputType.MouseButton1,
		Enum.UserInputType.Touch,
		Enum.KeyCode.ButtonA,
		Enum.KeyCode.ButtonR2,
		Enum.KeyCode.Space
	)
	self.bound = true

	local instance = if perEvent() then nil else soundTemplate()
	if instance then
		local clone = instance:Clone()
		clone.Volume = tonumber(fusion.SoundVolume) or 0.8
		local sfx = SoundService:FindFirstChild("SFX")
		if sfx and sfx:IsA("SoundGroup") then clone.SoundGroup = sfx end
		clone.Parent = SoundService
		clone:Play()
		clone.Ended:Connect(function() clone:Destroy() end)
		task.delay(6, function()
			if clone.Parent then clone:Destroy() end
		end)
		self.sound = clone
	end
	return self
end

function EggFusionFx:Centre(): Vector3
	local chosen = self.chosen
	return chosen.model:GetPivot() * Vector3.new(0, chosen.H * 0.45, 0)
end
function EggFusionFx:Result()
	if self.result then return self.result end
	local hatch = self.fe.payload and self.fe.payload.Hatch
	local fusion = type(hatch) == "table" and hatch.Fusion
	if type(fusion) == "table" and (fusion.Index == nil or fusion.Index == self.chosen.descIndex) then
		self.result = fusion
	end
	return self.result
end
function EggFusionFx:HasResult(): boolean
	return self:Result() ~= nil
end
function EggFusionFx:Answered()
	local hatch = self.fe.payload and self.fe.payload.Hatch
	return self:HasResult() or type(hatch) == "table" and hatch.InstanceId ~= nil
end
function EggFusionFx:Holding(): boolean
	return holdAt() ~= nil
end
function EggFusionFx:Finished(p: number)
	return self.skipped or p >= self.t0 + self.T
end

function EggFusionFx:Donor(key: number, p0: CFrame, p: number)
	local result = holdAt()
	if result then p = math.min(p, self.t0 + result) end
	local entry = self.byIdx[key]
	if not entry then return nil, 1, 1 end
	if entry.absorbedAt or self.skipped then return p0, 0, 0.3 end
	local y = entry.e.H * 0.45
	local value = (p - self.t0 - entry.s) / entry.fly
	if value <= 0 then
		local difference = p0 * Vector3.new(0, y, 0) - self:Centre()
		local unit = if difference.Magnitude > 0.001 then difference.Unit else Vector3.yAxis
		local result2 = sm(1 + value * 7)
		entry.pc = p0 * Vector3.new(0, y, 0) + unit * (result2 * 0.3)
		return p0 + unit * (result2 * 0.3), 1, result2 * 0.08 + 1
	end
	if not entry.P0 then
		entry.P0 = p0
		entry.c0 = p0 * Vector3.new(0, y, 0)
	end
	local clamped = math.clamp(value, 0, 1)
	local alpha = clamped * clamped * (1.7 - clamped * 0.7)
	local centre = self:Centre()
	local distance = (centre - entry.c0).Magnitude
	local pc = entry.c0:Lerp(centre, alpha) + Vector3.yAxis * (math.min(2, distance * 0.1) * math.sin(math.pi * alpha))
	entry.pc = pc
	local remaining = 1 - alpha * 0.8 * alpha
	local cframe = entry.P0.Rotation * CFrame.Angles(0, alpha * 2.5, alpha * 0.8)
	return CFrame.new(pc) * cframe * CFrame.new(0, -y * remaining, 0), 1, remaining
end

function EggFusionFx:_ratio()
	if self.ratio then return self.ratio end
	local result = self:Result()
	if not result or not result.Up then return 1 end
	local chosen = self.chosen
	local v = if EggMutationLooks.Defs[result.Visual] then result.Visual else chosen.lookName
	local size = if EggMutationLooks.SizeScale[result.Size] then result.Size else chosen.size
	self.ratio = EggMutationLooks.ScaleOf(v, size)
		/ math.max(0.01, EggMutationLooks.ScaleOf(chosen.lookName, chosen.size))
	return self.ratio
end

function EggFusionFx:ChosenScale()
	local now = os.clock()
	local v = 1
	for _, pulse in ipairs(self.pulses) do
		local elapsed = now - pulse.at
		if elapsed >= 0 and elapsed < 0.4 then
			v += pulse.amp * math.exp(-elapsed * 16) * math.cos(elapsed * 30)
		end
	end
	if not self.transformed then
		local ratio = self:_ratio()
		if ratio > 1.001 and (self.n or 0) > 1 then
			local sum = 0
			for _, item in ipairs(self.list) do
				if item.absorbedAt and not item.final then
					local progress = math.clamp((now - item.absorbedAt) / 0.18, 0, 1)
					sum += progress * progress * (3 - progress * 2)
				end
			end
			self.progK = 1 + (ratio - 1) * 0.75 * sum / (self.n - 1)
			v *= self.progK
		end
	end
	if self.growAt then
		local progress = math.clamp((now - self.growAt) / 0.2, 0, 1)

		local sum = (progress - 1) ^ 3 * 2.9 + 1 + (progress - 1) ^ 2 * 1.9
		v *= self.growFrom + (1 - self.growFrom) * sum
	end
	return v
end

function EggFusionFx:CameraKick()
	local now = os.clock()
	local v, sum, sum2 = 0, 0, 0
	local kicks = {}
	for _, kick in ipairs(self.kicks) do
		local elapsed = now - kick.at
		if elapsed < 0.8 then
			table.insert(kicks, kick)

			local product = math.min(1, elapsed / 0.035) * math.exp(-elapsed * 9)
			v -= kick.fov * product

			local product2 = kick.shake * math.exp(-elapsed * 15)
			sum += product2 * (kick.side * 0.8 * math.cos(elapsed * 52) + math.sin(elapsed * 71) * 0.25)
			sum2 += product2 * (math.sin(elapsed * 63 + 0.7) * 0.6)
		end
	end
	self.kicks = kicks
	local motion = self.motion
	return CFrame.Angles(math.rad(sum2 * motion), math.rad(sum * motion), 0), v * motion
end

function EggFusionFx:_flashLight(color: Color3, lightB: number, lightR: number)
	self.light.Color = color
	self.lightAt = os.clock()
	self.lightB = lightB
	self.lightR = lightR
end

function EggFusionFx:_launch(state)
	if state.launched then return end
	state.launched = true
	local position = state.e.model:GetPivot() * Vector3.new(0, state.e.H * 0.45, 0)
	self.launch.CFrame = CFrame.new(position)
	self.fxLaunch.Color = ColorSequence.new(white, state.col)
	self.fxLaunch:Emit(1)
	self.fxLaunchStreak.Color = ColorSequence.new(white, state.col)
	self.fxLaunchStreak:Emit(math.max(2, math.floor(5 * self.q)))
	if state.trail then
		state.trail.Enabled = true
		state.trail:Clear()
	end
	if state.head then state.head.Rate = 60 end
end

function EggFusionFx:_absorb(state)
	if state.absorbedAt then return end
	state.absorbedAt = os.clock()
	if state.trail then state.trail.Enabled = false end
	if state.head then state.head.Rate = 0 end
	self.absorbed += 1
	local power, q = state.power, self.q
	local color = colOf(state.look)
	local final = state.final
	local colorSequence = ColorSequence.new(white, color)
	self.fxFlash.Color = colorSequence
	self.fxFlash.Size = ns({
		{ 0, 0 },
		{ 0.25, self.chosen.H * (final and 2.2 or 0.6 + 0.35 * power) },
		{ 1, self.chosen.H * (final and 2.6 or 0.75 + 0.4 * power) },
	})
	self.fxFlash.Transparency = if final then ns({ { 0, 0 }, { 1, 1 } }) else ns({ { 0, 0.35 }, { 1, 1 } })
	self.fxFlash:Emit(1)
	self.fxStar.Color = ColorSequence.new(color)
	self.fxStar:Emit(if final then 4 elseif power > 0.5 then 2 else 1)
	self.fxStarW:Emit(1)
	self.fxStreak.Color = colorSequence
	self.fxStreak:Emit(math.max(3, math.floor((final and 34 or 7 + 9 * power) * q)))
	self.fxRing.Color = ColorSequence.new(color)
	self.fxRing:Emit(1)
	self.fxAura.Color = ColorSequence.new(color:Lerp(white, 0.3))
	self.fxAura.Size = ns({
		{ 0, self.chosen.H * (0.85 + 0.25 * power) },
		{ 1, self.chosen.H * (1.25 + 0.35 * power) },
	})
	self.fxAura:Emit(1)
	self:_flashLight(color, if final then 9 else 3 + 3 * power, self.chosen.H * (final and 3.2 or 1.6 + 0.8 * power))
	table.insert(self.pulses, { at = os.clock(), amp = if final then 0.2 else 0.05 + 0.06 * power })

	local side = 0
	local currentCamera = Workspace.CurrentCamera
	if currentCamera and state.c0 then
		side = if (state.c0 - self:Centre()):Dot(currentCamera.CFrame.RightVector) < 0 then 1 else -1
	end
	table.insert(self.kicks, {
		at = os.clock(),
		fov = if final then 6 else 1 + 1.6 * power,
		shake = if final then 1 else 0.25 + 0.3 * power,
		side = side,
	})
	if final then
		self.finalAt = os.clock()
		self.fxWave.Color = ColorSequence.new(white, color)
		self.fxWave:Emit(1)
		task.delay(0.05, function()
			if self.fxWave.Parent then self.fxWave:Emit(1) end
		end)
		self.fxEmber.Color = colorSequence
		self.fxEmber:Emit(math.max(8, math.floor(26 * q)))
	end
end

function EggFusionFx:_transform(result)
	if self.transformed then return end
	self.transformed = true
	local chosen = self.chosen
	local v = if EggMutationLooks.Defs[result.Visual] then result.Visual else chosen.lookName
	local size = if EggMutationLooks.SizeScale[result.Size] then result.Size else chosen.size
	local ratio = EggMutationLooks.ScaleOf(v, size)
		/ math.max(0.01, EggMutationLooks.ScaleOf(chosen.lookName, chosen.size))
	if self.fe._fusionApply then
		local success, result2 = pcall(self.fe._fusionApply, self.fe, v, size, ratio)
		if not success then warn("[EggFusionFx] apply:", result2) end
	end

	if ratio > 1.001 then
		self.growFrom, self.growAt = math.min(1, (self.progK or 1) / ratio), os.clock()
	end
	local color = colOf(v)
	self.fxStar.Color = ColorSequence.new(color)
	self.fxStar:Emit(3)
	self.fxEmber.Color = ColorSequence.new(white, color)
	self.fxEmber:Emit(math.max(6, math.floor(16 * self.q)))
	self:_flashLight(color, 10, chosen.H * 3.4)

	local displayName = EggMutationLooks.DisplayName(v, size) or size
	local fusionTag = Instance.new("BillboardGui")
	fusionTag.Name = "FusionTag"
	fusionTag.AlwaysOnTop = true
	fusionTag.LightInfluence = 0
	fusionTag.Size = UDim2.fromOffset(260, 64)
	fusionTag.StudsOffsetWorldSpace = Vector3.new(0, chosen.H * 0.62 + 1.2, 0)
	fusionTag.Adornee = self.core
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 0.48)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.Text = "UPGRADE!"
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.fromRGB(255, 236, 120)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 2.5
	uiStroke.Color = Color3.fromRGB(40, 24, 6)
	uiStroke.Parent = textLabel
	textLabel.Parent = fusionTag
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.BackgroundTransparency = 1
	textLabel2.Position = UDim2.fromScale(0, 0.5)
	textLabel2.Size = UDim2.fromScale(1, 0.5)
	textLabel2.Font = Enum.Font.FredokaOne
	textLabel2.Text = string.upper(tostring(displayName))
	textLabel2.TextScaled = true
	textLabel2.TextColor3 = EggMutationLooks.LabelColor(v) or white
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 2
	uiStroke2.Color = Color3.fromRGB(20, 16, 30)
	uiStroke2.Parent = textLabel2
	textLabel2.Parent = fusionTag
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.4
	uiScale.Parent = fusionTag
	fusionTag.Parent = self.folder
	self.tag = {
		bb = fusionTag,
		t1 = textLabel,
		t2 = textLabel2,
		s1 = uiStroke,
		s2 = uiStroke2,
		sc = uiScale,
		at = os.clock(),
	}
end

function EggFusionFx:_playFinal()
	if self.finalPlayed or not perEvent() then
		return
	end
	self.finalPlayed = true
	local fusion = HuntEncounterConfig.Fusion
	playPooled(
		if fusion.SoundFinal ~= "" then fusion.SoundFinal else fusion.SoundHit,
		"final",
		tonumber(fusion.FinalVolume) or 1,
		tonumber(fusion.FinalSpeed) or 1
	)
end

function EggFusionFx:_cues(p: number)
	if not perEvent() then
		return
	end
	local fusion = HuntEncounterConfig.Fusion
	for i, item in ipairs(self.list) do
		if not item.cued and not self.skipped then
			local sum = self.t0 + item.s + item.fly
			if item.final then
				local finalSpeed = tonumber(fusion.FinalSpeed) or 1
				if p >= sum - (tonumber(fusion.FinalLead) or 0) / finalSpeed then
					item.cued = true
					self:_playFinal()
				end
			else
				local hitSemitone = fusion.HitSemitones and fusion.HitSemitones[math.min(i, #fusion.HitSemitones)] or 0
				local playbackSpeed = 2 ^ (hitSemitone / 12)
				if p >= sum - (tonumber(fusion.HitLead) or 0) / playbackSpeed then
					item.cued = true
					local volume = fusion.HitVolume and fusion.HitVolume[math.min(i, #fusion.HitVolume)] or 0.8
					self.lastHit = playPooled(fusion.SoundHit, "hit" .. math.min(i, 6), volume, playbackSpeed)
				end
			end
		end
	end
end

function EggFusionFx:Skip()
	if self.skipped then return end
	self.skipped = true
	local sound = self.sound
	if sound and sound.Parent and sound.IsPlaying then
		local soundFinalAt = tonumber(HuntEncounterConfig.Fusion.SoundFinalAt) or 0.585
		if sound.TimePosition < soundFinalAt - 0.03 then
			sound.TimePosition = math.max(0, soundFinalAt - 0.015)
		end
	end
	self:_playFinal()

	local foundItem
	for _, item in ipairs(self.list) do
		if not item.absorbedAt then
			if item.trail then item.trail.Enabled = false end
			if item.head then item.head.Rate = 0 end
			foundItem = item
		end
	end
	for _, item in ipairs(self.list) do
		if not item.absorbedAt and item ~= foundItem then item.absorbedAt = os.clock() end
	end
	if foundItem then
		foundItem.final = true
		foundItem.power = 1
		self:_absorb(foundItem)
	end
	self.finalAt = self.finalAt or os.clock()
end

function EggFusionFx:Update(p: number, dt: number)
	if self.done then return end
	local result = holdAt()
	if result then p = math.min(p, self.t0 + result) end
	if self.skipRequested and not self.skipped then self:Skip() end
	local position = self:Centre()
	self.core.CFrame = CFrame.new(position)
	if not result then self:_cues(p) end
	for _, state in ipairs(self.list) do
		if not state.absorbedAt then
			local ratio = (p - self.t0 - state.s) / state.fly
			if ratio >= 1 then
				self:_absorb(state)
			elseif ratio > 0 then
				if not state.launched then self:_launch(state) end
				if state.pc and state.comet then state.comet.CFrame = CFrame.new(state.pc) end
				if state.look == "Rainbow" and state.trail then
					state.trail.Color = ColorSequence.new(white, colOf("Rainbow"))
				end
			end
		end
	end

	local item = self.list[self.n]
	if
		item
		and not self.sucked
		and not self.skipped
		and not item.absorbedAt
		and p >= self.t0 + item.s + item.fly - 0.11
	then
		self.sucked = true
		self.fxSuck.Color = ColorSequence.new(colOf(item.look), white)
		self.fxSuck:Emit(1)
	end

	local result2 = self:Result()
	if result2 and result2.Up and not self.transformed and self.finalAt then
		self:_transform(result2)
	end

	local now = os.clock()
	if self.lightAt then
		local elapsed = now - self.lightAt
		local v = math.exp(-elapsed * 8)
		self.light.Brightness = (self.lightB or 0) * v
		self.light.Range = math.clamp((self.lightR or 8) * ((1 - v) * 0.6 + 0.6), 0, 26)
	end

	if self.tag then
		local tag = self.tag
		local elapsed = now - tag.at
		tag.sc.Scale =
			if elapsed < 0.16 then sm(elapsed / 0.16) * 0.75 + 0.4 else 1.15 - sm((elapsed - 0.16) / 0.12) * 0.15
		local result3 = sm((elapsed - 0.7) / 0.25)
		local t1, t2 = tag.t1, tag.t2
		t1.TextTransparency = result3
		t2.TextTransparency = result3
		local s1, s2 = tag.s1, tag.s2
		s1.Transparency = result3
		s2.Transparency = result3
		tag.bb.StudsOffsetWorldSpace += Vector3.new(0, dt * 1.2, 0)
		if elapsed > 0.98 then
			tag.bb:Destroy()
			self.tag = nil
		end
	end
	if self.bound and (self.skipped or p > self.t0 + self.T) then
		ContextActionService:UnbindAction("EggFusionSkip")
		self.bound = false
	end
end

function EggFusionFx:Destroy()
	if self.done then return end
	self.done = true
	if self.bound then
		ContextActionService:UnbindAction("EggFusionSkip")
		self.bound = false
	end
	if self.tag then
		self.tag.bb:Destroy()
		self.tag = nil
	end
	local folder = self.folder
	self.folder = nil
	if folder then
		for _, item in ipairs(self.list) do
			if item.head then item.head.Rate = 0 end
			if item.trail then item.trail.Enabled = false end
		end
		task.delay(1.4, function() folder:Destroy() end)
	end
end

return EggFusionFx