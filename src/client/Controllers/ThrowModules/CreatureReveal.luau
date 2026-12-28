local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetAnimator = require(Shared:WaitForChild("PetAnimator"))
local CreatureFxConfig = require(Shared:WaitForChild("CreatureFxConfig"))
local SplitFX = require(script.Parent:WaitForChild("SplitFX"))

local white = Color3.new(1, 1, 1)

local CreatureReveal = {}
CreatureReveal.__index = CreatureReveal

local function newPart(parent, options)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	for k, option in pairs(options or {}) do
		part[k] = option
	end
	part.Parent = parent
	return part
end

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function ns(a, b): NumberSequence
	return NumberSequence.new(a, b)
end
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function colors(colors2): ColorSequence
	if typeof(colors2) == "Color3" then return ColorSequence.new(colors2) end
	return ColorSequence.new(colors2[1], colors2[2] or colors2[1])
end

function CreatureReveal.Supports(instance)
	return PetAnimator.IsAnimated(instance) and type(instance:GetAttribute("AnimHatch")) == "number"
end

function CreatureReveal.EggColors(instance)
	if not instance then return nil, nil end
	local result = CreatureFxConfig.Get(instance:GetAttribute("FxPreset"))
	if not result then return nil, nil end
	return result.EggGlow, result.EggGlow2
end

function CreatureReveal.New(model, options)
	options = options or {}
	local scale = model:GetScale()
	local self = setmetatable({}, CreatureReveal)
	self.model = model
	self.preset = CreatureFxConfig.Get(model:GetAttribute("FxPreset")) or { Events = {} }
	self.finalScale = options.scale or scale

	self.templateScale = tonumber(model:GetAttribute("FxAuthorScale"))
		or tonumber(model:GetAttribute("DisplayScale"))
		or scale
	local cframe, size = model:GetBoundingBox()
	self.unitSize = size / scale

	local ratio = model:GetPivot():PointToObjectSpace(cframe.Position) / scale
	local halfUnitSize = self.unitSize / 2
	local v, v2 = ratio - halfUnitSize, ratio + halfUnitSize
	local displayScale = tonumber(model:GetAttribute("DisplayScale")) or scale
	local revealSize = model:GetAttribute("RevealSize")
	local revealCenter = model:GetAttribute("RevealCenter")
	if typeof(revealSize) == "Vector3" then
		local ratio2 = (if typeof(revealCenter) == "Vector3" then revealCenter else Vector3.zero) / displayScale
		local v3 = revealSize / displayScale / 2
		v = v:Min(ratio2 - v3)
		v2 = v2:Max(ratio2 + v3)
	end
	self.boxMin = v
	self.boxMax = v2
	self.boxMinS = v
	self.boxMaxS = v2

	self.bones = {}
	for _, bone in ipairs(model:GetDescendants()) do
		if bone:IsA("Bone") then self.bones[bone.Name] = bone end
	end

	for _, v3 in ipairs({ { "Head", "head" }, { "Body", "body" }, { "Neck", "neck" }, { "Jaw", "jaw" } }) do
		if not self.bones[v3[1]] and self.bones[v3[2]] then
			self.bones[v3[1]] = self.bones[v3[2]]
		end
	end
	self.eyes = {}
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and part.Name:match("_Eyes$") then table.insert(self.eyes, part) end
	end

	self.eyeGlows, self.eyeLights = {}, {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BillboardGui") and descendant.Name == "EyeGlow" then
			table.insert(self.eyeGlows, descendant)
		end
		if descendant:IsA("PointLight") and descendant.Name == "EyeLight" then
			table.insert(self.eyeLights, descendant)
		end
	end
	self.fx = Instance.new("Folder")
	self.fx.Name = "CreatureRevealFx"
	self.fx.Parent = options.folder or workspace

	local mouth = self.preset.Mouth
	local mouthBone = mouth and self.bones[mouth.bone or "Head"]
	if mouth and mouthBone then
		local pivot = model:GetPivot()
		local worldPoint = pivot:PointToWorldSpace(mouth.point * scale)
		local worldVector = pivot:VectorToWorldSpace(CFrame.Angles(math.rad(mouth.pitch or 0), 0, 0).LookVector)
		local localCFrame = mouthBone.WorldCFrame:ToObjectSpace(CFrame.lookAt(worldPoint, worldPoint + worldVector))
		self.mouthBone = mouthBone
		self.mouthPos = localCFrame.Position / scale
		self.mouthRot = localCFrame.Rotation
		local mouthHost = newPart(self.fx, { Name = "MouthHost" })
		local revealMouth = Instance.new("Attachment")
		revealMouth.Name = "RevealMouth"
		revealMouth.Parent = mouthHost
		self.mouthHost = mouthHost
		self.mouth = revealMouth
	end
	self.anim = nil

	self.plot = options.plot == true
	self.events = table.clone(options.events or self.preset.Events or {})

	if not options.events then
		local flag = false
		for _, event in ipairs(self.events) do
			if event.fx == "sound" or event.fx == "fire" and event.sound then flag = true end
		end
		local voice = self.preset.Voice
		if voice and voice.id and not flag then
			table.insert(self.events, {
				at = voice.at or 0.8,
				fx = "sound",
				id = voice.id,
				vol = voice.vol,
				speed = voice.speed,
				maxLen = voice.maxLen,
				fadeOut = voice.fadeOut,
				skip = voice.skip,
			})
		end
	end
	self.trim = 0
	self.holding = false
	table.sort(self.events, function(a, b) return a.at < b.at end)
	self.nextEvent = 1
	self.active = {}
	self.sounds = {}
	self.faceK = 0
	self.shake = 0
	self.started = false
	self.walking = false
	self.t = 0
	self.withSound = options.sound ~= false

	self.preSounds = {}
	if self.withSound and not self.plot then
		local creatureRevealSfxes = {}
		for _, event in ipairs(self.events) do
			local v3 = if event.fx == "sound" then event elseif type(event.sound) == "table" then event.sound else nil
			if v3 and v3.id then
				local creatureRevealSfx = Instance.new("Sound")
				creatureRevealSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
				creatureRevealSfx.Name = "CreatureRevealSfx"
				creatureRevealSfx.SoundId = "rbxassetid://" .. string.format("%.0f", v3.id)
				creatureRevealSfx.Volume = 0
				creatureRevealSfx.Parent = SoundService
				self.preSounds[v3.id] = self.preSounds[v3.id] or {}
				table.insert(self.preSounds[v3.id], creatureRevealSfx)
				table.insert(creatureRevealSfxes, creatureRevealSfx)
			end
		end
		if #creatureRevealSfxes > 0 then
			task.spawn(function()
				pcall(function()
					game:GetService("ContentProvider"):PreloadAsync(creatureRevealSfxes)
				end)
			end)
		end
	end
	return self
end

function CreatureReveal:K()
	return self.finalScale / self.templateScale
end

function CreatureReveal:HatchLength()
	return if self.anim then self.anim:Length("Hatch") else 0
end

function CreatureReveal:Start(options)
	if self.started then return end
	options = options or {}
	self.started = true
	self.t0 = os.clock()
	self.trim = math.max(0, tonumber(options.trim) or 0)
	self.holding = options.hold == true
	self.noAutoWalk = options.noAutoWalk == true
	self.anim = PetAnimator.New(self.model)
	if self.anim then
		local track = self.anim:Play("Hatch", 0.08)
		if track then
			self:_applyTrim(track)
		else
			if not self.noAutoWalk then self.anim:WalkInPlace(0.3, 0.85) end
			self.walking = true
		end
	end
end

function CreatureReveal:_applyTrim(track)
	if not self.trimmed and self.trim > 0 and track.Length > 0 then
		track.TimePosition = math.min(self.trim, math.max(0, track.Length - 0.6))
		self.trimmed = true
	end
	if self.holding then track:AdjustSpeed(0) end
end

function CreatureReveal:Resume()
	self.holding = false
	local hatch = self.anim and self.anim.tracks.Hatch
	if hatch then
		self:_applyTrim(hatch)
		hatch:AdjustSpeed(1)
	end
end

function CreatureReveal:_clipTime()
	local now = os.clock()
	local hatch = self.anim and self.anim.tracks.Hatch
	if hatch and not self.walking then
		if hatch.IsPlaying and hatch.Length > 0 then
			if not self.trimmed and self.trim > 0 then self:_applyTrim(hatch) end
			if self.holding and hatch.Speed ~= 0 then hatch:AdjustSpeed(0) end
			self.clipSeen = true
			self.tOffset = hatch.TimePosition - now
			return hatch.TimePosition
		end
		if not self.clipSeen then
			if now - self.t0 > 0.5 and now - (self.lastRetry or 0) > 0.7 and (self.retries or 0) < 4 then
				self.lastRetry = now
				self.retries = (self.retries or 0) + 1
				pcall(function()
					hatch:Stop(0)
					local animation = Instance.new("Animation")
					animation.AnimationId = hatch.Animation.AnimationId
					local track = self.anim.animator:LoadAnimation(animation)
					track.Priority = hatch.Priority
					track.Looped = false
					self.anim.tracks.Hatch = track
					track:Play(0.08)
					self.trimmed = false
					if self.holding then track:AdjustSpeed(0) end
				end)
			end
			if now - self.t0 < 3.5 then return self.trim end
			self.tOffset = self.tOffset or 3.5 - now
		end
	end
	return if self.tOffset then now + self.tOffset else now - self.t0
end

function CreatureReveal:HatchDone()
	if not self.started then return false end
	local hatchLength = self:HatchLength()
	return self.walking or hatchLength > 0 and hatchLength <= self.t or self.t > 8
end

function CreatureReveal:_feet(): Vector3
	return self.model:GetPivot().Position
end

function CreatureReveal:_point(key: string?, flag: boolean?)
	local bone = key and self.bones[key]
	local vector = if bone then bone.WorldPosition else self:_feet()
	if flag then vector = Vector3.new(vector.X, self:_feet().Y + 0.15, vector.Z) end
	return vector
end

function CreatureReveal:_host(data, vector3: Vector3?)
	if data.bone and self.bones[data.bone] and not vector3 then
		local revealFx = Instance.new("Attachment")
		revealFx.Name = "RevealFx"
		revealFx.Parent = self.bones[data.bone]
		return revealFx, nil
	end
	if data.volume then
		self:K()
		local vector = self.unitSize * self.finalScale
		local max = math.max(vector.X, vector.Z)
		local part = newPart(self.fx, {
			Name = "FxVolume",
			Size = Vector3.new(math.min(vector.X, max) * 0.85, (data.low and 0.25 or 0.8) * vector.Y, vector.Z * 0.85),
		})

		table.insert(self.active, { kind = "follow", part = part, low = data.low, h = vector.Y, life = math.huge })
		return part, part
	end
	local part = newPart(self.fx, { Name = "FxSpot", CFrame = CFrame.new(vector3 or self:_point(data.bone)) })
	return part, part
end

function CreatureReveal:_emitter(parent, data, options)
	local result = self:K()
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = data.texture == "smoke" and "rbxasset://textures/particles/smoke_main.dds"
		or "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = colors(data.colors or data.color or white)
	particleEmitter.LightEmission = if data.texture == "smoke" then 0.15 else 1
	particleEmitter.LightInfluence = if data.texture == "smoke" then 0.6 else 0
	local product = (data.size or 0.5) * result
	particleEmitter.Size = seq({ { 0, product * 0.4 }, { 0.25, product }, { 1, 0 } })
	if data.texture == "smoke" then
		particleEmitter.Size = seq({ { 0, product * 0.6 }, { 1, product * 1.6 } })
	end
	particleEmitter.Transparency = seq({ { 0, 1 }, { 0.12, data.transparency or 0.05 }, { 1, 1 } })
	local speed = data.speed or { 1, 3 }
	particleEmitter.Speed = NumberRange.new(speed[1] * result, speed[2] * result)
	local life = data.life or { 0.6, 1.1 }
	particleEmitter.Lifetime = NumberRange.new(life[1], life[2])
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.RotSpeed = NumberRange.new(-90, 90)
	particleEmitter.Drag = 2
	particleEmitter.Rate = 0
	if data.rise then particleEmitter.Acceleration = Vector3.new(0, data.rise * result, 0) end
	if data.swirl then
		particleEmitter.SpreadAngle = Vector2.new(25, 25)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.RotSpeed = NumberRange.new(-260, 260)
	end

	if data.tex then
		particleEmitter.Texture = data.tex
		if data.flip then
			particleEmitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			if data.flip == "loop" then
				particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
			else
				particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			end
			particleEmitter.FlipbookStartRandom = data.flip == "loop"
			if data.flip == "loop" then
				particleEmitter.FlipbookFramerate = NumberRange.new(22, 28)
			end
		end
	end
	if data.le then particleEmitter.LightEmission = data.le end
	if data.orient == "up" then
		particleEmitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
		particleEmitter.RotSpeed = NumberRange.new(0, 0)
		particleEmitter.Rotation = NumberRange.new(0, 0)
	elseif data.orient == "vel" then
		particleEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel
	end
	if data.dir == "up" then
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.SpreadAngle = Vector2.new(data.spread or 30, data.spread or 30)
	end
	for k, option in pairs(options or {}) do
		particleEmitter[k] = option
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

function CreatureReveal:_sound(data)
	if not self.withSound then return end
	local preSound = self.preSounds and self.preSounds[data.id]
	local creatureRevealSfx = preSound and table.remove(preSound, 1)
	if not creatureRevealSfx then
		creatureRevealSfx = Instance.new("Sound")
		creatureRevealSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		creatureRevealSfx.Name = "CreatureRevealSfx"
		creatureRevealSfx.SoundId = "rbxassetid://" .. string.format("%.0f", data.id)
	end
	creatureRevealSfx.Volume = data.vol or 0.8
	creatureRevealSfx.PlaybackSpeed = data.speed or 1
	if self.plot and self.soundHost and self.soundHost.Parent then
		creatureRevealSfx.RollOffMinDistance = 14
		creatureRevealSfx.RollOffMaxDistance = 100
		creatureRevealSfx.Volume *= 0.85
		creatureRevealSfx.Parent = self.soundHost
	else
		creatureRevealSfx.Parent = SoundService
	end
	if data.skip and data.skip > 0 then creatureRevealSfx.TimePosition = data.skip end

	local success, result = pcall(function()
		return require(game:GetService("ReplicatedStorage").Shared:WaitForChild("CreatureVoiceMix", 2)).Apply(creatureRevealSfx)
	end)
	if success and result == false then
		creatureRevealSfx:Destroy()
		return
	end
	creatureRevealSfx:Play()
	table.insert(self.sounds, creatureRevealSfx)
	if data.maxLen then
		task.delay(data.maxLen, function()
			if creatureRevealSfx.Parent then
				TweenService:Create(creatureRevealSfx, TweenInfo.new(data.fadeOut or 0.5), { Volume = 0 }):Play()
				task.delay((data.fadeOut or 0.5) + 0.05, function() creatureRevealSfx:Destroy() end)
			end
		end)
	end
	creatureRevealSfx.Ended:Connect(function()
		task.defer(function() creatureRevealSfx:Destroy() end)
	end)
	task.delay(12, function()
		if creatureRevealSfx.Parent then creatureRevealSfx:Destroy() end
	end)
end

function CreatureReveal:_light(options)
	local result = self:K()
	local instance = if options.bone and self.bones[options.bone]
		then self:_host(options)
		else self:_host(
			{ volume = false },
			self:_point(nil) + Vector3.new(0, self.unitSize.Y * self.finalScale * 0.5, 0)
		)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = options.color or white
	pointLight.Range = math.min((options.range or 12) * result, 60)
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = instance
	local rise, hold, fall = options.rise or 0.2, options.hold or 0.3, options.fall or 0.5

	TweenService:Create(pointLight, TweenInfo.new(rise, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Brightness = (options.brightness or 2) * 0.55,
	}):Play()
	task.delay(rise + hold, function()
		if pointLight.Parent then
			TweenService:Create(pointLight, TweenInfo.new(fall, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				Brightness = 0,
			}):Play()
		end
	end)
	task.delay(rise + hold + fall + 0.1, function()
		if instance.Parent then instance:Destroy() end
	end)
end

function CreatureReveal:_timedEmitter(options, options2)
	local host = self:_host(options)
	local emitter = self:_emitter(host, options, options2)
	emitter.Rate = options.rate or 10
	table.insert(self.active, {
		kind = "emit",
		emitter = emitter,
		host = host,
		life = options.dur or 1,
		t0 = self.t,
		rate = emitter.Rate,
	})
	return emitter
end

function CreatureReveal:_fx(options)
	local result = self:K()
	local fx = options.fx
	if fx == "sound" then
		self:_sound(options)
	elseif fx == "shake" then
		if self.plot then return end
		self.shakeAmp = math.max(self.shakeAmp or 0, (options.amount or 0.1) * math.sqrt(result))
		self.shakeUntil = self.t + (options.dur or 0.3)
		self.shakeDur = options.dur or 0.3
	elseif fx == "ring" then
		local ring = SplitFX.NewRing(self.fx, options.color or white, (options.width or 0.6) * result)
		local position = self:_point(options.bone, true)
		table.insert(self.active, {
			kind = "ring",
			ring = ring,
			cf = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0),
			max = (options.radius or 10) * result,
			w = (options.width or 0.6) * result,
			t0 = self.t,
			life = options.dur or 0.8,
		})
	elseif fx == "burst" then
		local instance = self:_host(options, self:_point(options.bone))
		local particleEmitter = self:_emitter(instance, options)
		particleEmitter:Emit(options.count or 20)
		task.delay(2.5, function() instance:Destroy() end)
	elseif fx == "dust" then
		local position = self:_point(options.bone, true)
		local part = newPart(self.fx, {
			Name = "Dust",
			Size = Vector3.new((options.radius or 6) * 2 * result, 0.3, (options.radius or 6) * 2 * result),
			CFrame = CFrame.new(position),
		})
		local particleEmitter = self:_emitter(part, {
			texture = "smoke",
			colors = { options.color, options.color },
			size = options.size or 2,
			speed = { 2, 6 },
			life = { 0.9, 1.6 },
			transparency = 0.45,
		}, {
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(70, 70), Shape = Enum.ParticleEmitterShape.Disc,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Acceleration = Vector3.new(0, -1.5 * result, 0),
			Drag = 3,
		})
		particleEmitter:Emit(options.count or 20)
		task.delay(2.2, function() part:Destroy() end)
	elseif fx == "emit" then
		self:_timedEmitter(options)
	elseif fx == "streaks" then
		self:_timedEmitter(options, {
			Orientation = Enum.ParticleOrientation.VelocityParallel, Texture = "rbxasset://textures/particles/sparkles_main.dds", Squash = NumberSequence.new(-2.5),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(35, 35), Lifetime = NumberRange.new(0.25, 0.45),
			Drag = 1,
		})
	elseif fx == "light" then
		self:_light(options)
	elseif fx == "eyes" then
		local dur = options.dur or 0.6
		for _, instance in ipairs(self.eyeGlows) do
			local brightness, size = instance.Brightness, instance.Size
			TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = brightness * 1.5,
				Size = UDim2.fromScale(size.X.Scale * 1.15, size.Y.Scale * 1.15),
			}):Play()
			task.delay(dur, function()
				if instance.Parent then
					TweenService:Create(instance, TweenInfo.new(0.5), { Brightness = brightness, Size = size }):Play()
				end
			end)
		end
		for _, instance in ipairs(self.eyeLights) do
			local brightness = instance.Brightness
			TweenService:Create(instance, TweenInfo.new(0.15), { Brightness = brightness * 1.6 }):Play()
			task.delay(dur, function()
				if instance.Parent then
					TweenService:Create(instance, TweenInfo.new(0.5), { Brightness = brightness }):Play()
				end
			end)
		end
		for _, instance in ipairs(self.eyes) do
			local color = instance.Color
			local tween = TweenService:Create(instance, TweenInfo.new(0.18), {
				Color = color:Lerp(options.color or white, 0.65),
			})
			tween:Play()
			task.delay(options.dur or 0.6, function()
				if instance.Parent then
					TweenService:Create(instance, TweenInfo.new(0.45), { Color = color }):Play()
				end
			end)
		end
	elseif fx == "runes" then
		local at = self:_feet() + Vector3.new(0, 0.12, 0)
		local r = (options.radius or 8) * result
		local parts = {}
		local outer = SplitFX.NewRing(self.fx, options.color or white, 0.25 * result)
		local inner = SplitFX.NewRing(self.fx, options.color or white, 0.18 * result)
		for i = 1, options.count or 8 do
			local angle = (i - 1) / (options.count or 8) * math.pi * 2
			local part = newPart(self.fx, {
				Name = "Rune",
				Material = Enum.Material.Neon,
				Color = options.color or white,
				Transparency = 1,
				Size = Vector3.new(0.9 * result, 0.06, 0.9 * result),
			})
			part.CFrame = CFrame.new(at + Vector3.new(math.cos(angle) * r * 0.86, 0, math.sin(angle) * r * 0.86))
				* CFrame.Angles(0, angle + math.rad(45), 0)
			table.insert(parts, part)
		end
		table.insert(self.active, {
			kind = "runes",
			parts = parts,
			outer = outer,
			inner = inner,
			at = at,
			R = r,
			t0 = self.t,
			life = options.dur or 2,
		})
	elseif fx == "arcs" then
		local arcs = {}
		for i = 1, options.count or 3 do
			arcs[i] = SplitFX.NewArc(self.fx, 6, 0.08 * result)
		end
		table.insert(self.active, {
			kind = "arcs",
			arcs = arcs,
			bones = options.bones or {},
			color = options.color or white,
			t0 = self.t,
			life = options.dur or 1,
			last = 0,
			rng = Random.new(),
		})
	elseif fx == "debris" then
		local random = Random.new()
		local position = self:_point("Body")
		local chunks = {}
		for _ = 1, options.count or 10 do
			local x = (options.size or 0.8) * result * random:NextNumber(0.5, 1.2)
			local part = newPart(self.fx, {
				Name = "Debris",
				Transparency = 0,
				Material = Enum.Material.Slate,
				Color = options.color or Color3.fromRGB(120, 116, 110),
				Size = Vector3.new(x, x * 0.7, x * 0.9),
				CFrame = CFrame.new(position),
			})
			local vector3 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(0.4, 1.2), random:NextNumber(-1, 1))
			local unit = vector3.Unit
			local speed = options.speed or { 10, 18 }
			table.insert(chunks, {
				part = part,
				vel = unit * random:NextNumber(speed[1], speed[2]) * math.sqrt(result),
				spin = Vector3.new(random:NextNumber(-8, 8), random:NextNumber(-8, 8), random:NextNumber(-8, 8)),
			})
		end
		table.insert(self.active, {
			kind = "debris",
			chunks = chunks,
			t0 = self.t,
			life = 1.3,
			ground = self:_feet().Y,
			last = self.t,
		})
	elseif fx == "sunburst" then
		local count = options.count or 12
		local rays = {}
		for i = 1, count do
			local color = if i % 2 == 0 then options.color2 or options.color or white else options.color or white
			table.insert(rays, newPart(self.fx, { Name = "SunRay", Material = Enum.Material.Neon, Color = color }))
		end
		local disc
		if options.disc then
			disc = newPart(self.fx, {
				Name = "SunDisc",
				Shape = Enum.PartType.Cylinder,
				Material = Enum.Material.Neon,
				Color = options.discColor or options.color2 or options.color or white,
			})
		end
		table.insert(self.active, {
			kind = "sunburst", rays = rays, disc = disc, bone = options.bone, R = (options.radius or 6) * result, w = (
				options.width
				or 0.25
			)
				* result,
			back = (options.back or 2) * result, spin = options.spin or 0.5, a0 = math.random() * math.pi, t0 = self.t, life = options.dur
				or 1.6,
			power = options.power or 0.8,
		})
	elseif fx == "pillar" then
		local outer = newPart(self.fx, {
			Name = "SunPillar",
			Shape = Enum.PartType.Cylinder,
			Material = Enum.Material.Neon,
			Color = options.color or white,
		})
		local core = newPart(self.fx, {
			Name = "SunPillarCore",
			Shape = Enum.PartType.Cylinder,
			Material = Enum.Material.Neon,
			Color = options.color2 or white,
		})
		table.insert(self.active, {
			kind = "pillar",
			outer = outer,
			core = core,
			R = (options.radius or 4) * result,
			H = (options.height or 70) * result,
			t0 = self.t,
			life = options.dur or 1.2,
		})
	elseif fx == "vines" then
		local count = options.count or 6
		local segments = options.segments or 8
		local random = Random.new()
		local vines = {}
		local base = self:_point(options.bone, true)
		for i = 1, count do
			local segs = {}
			for j = 1, segments do
				local color = if j % 2 == 0 then options.color2 or options.color or white else options.color or white
				table.insert(segs, newPart(self.fx, { Name = "Vine", Material = Enum.Material.Neon, Color = color }))
			end
			local leaf = newPart(self.fx, {
				Name = "VineLeaf",
				Material = Enum.Material.Neon,
				Color = options.leaf or options.color2 or options.color or white,
			})
			table.insert(vines, {
				segs = segs, leaf = leaf, a = (i - 1) / count * math.pi * 2 + random:NextNumber(-0.25, 0.25),
				r = (options.radius or 6) * result * random:NextNumber(0.85, 1.15), h = (options.height or 6)
					* result
					* random:NextNumber(0.75, 1.15),
				tw = (options.twist or 1.4) * (i % 2 == 0 and 1 or -1), delay = random:NextNumber(0, options.spread or 0.25),
			})
		end
		table.insert(self.active, {
			kind = "vines",
			vines = vines,
			base = base,
			w = (options.width or 0.35) * result,
			t0 = self.t,
			life = options.dur or 1.6,
		})
	elseif fx == "pulse" then
		local shell = newPart(self.fx, {
			Name = "PulseShell",
			Shape = Enum.PartType.Ball,
			Material = Enum.Material.ForceField,
			Color = options.color or white,
		})
		local core = newPart(self.fx, {
			Name = "PulseCore",
			Shape = Enum.PartType.Ball,
			Material = Enum.Material.Neon,
			Color = options.color2 or white,
		})
		table.insert(self.active, {
			kind = "pulse",
			shell = shell,
			core = core,
			bone = options.bone,
			R = (options.radius or 12) * result,
			t0 = self.t,
			life = options.dur or 1.2,
		})
	elseif fx == "fire" then
		self:_startFire(options)
	elseif fx == "frost" then
		local position = self:_point(options.bone, true)
		local random = Random.new()
		local count = options.count or 8
		local product = (options.radius or 6) * result
		local product2 = (options.height or 3) * result
		local parts = {}
		for i = 1, count do
			local angle = (i - 1) / count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
			local product3 = product * random:NextNumber(0.75, 1.1)
			local y = product2 * random:NextNumber(0.6, 1.25)
			local x = y * random:NextNumber(0.22, 0.32)
			local position2 = position + Vector3.new(math.cos(angle) * product3, 0, math.sin(angle) * product3)
			local cframe = CFrame.Angles(0, -angle, 0) * CFrame.Angles(0, 0, math.rad(random:NextNumber(10, 28)))
			local part = newPart(self.fx, {
				Name = "FrostSpike", Material = Enum.Material.Glass, Color =
					if i % 2 == 0 then options.color2 or options.color or white else options.color or white,
				Transparency = 0.15, Reflectance = 0.1,
				Size = Vector3.new(x, 0.05, x),
			})
			local cframe2 = CFrame.new(position2) * cframe
			part.CFrame = cframe2
			local duration = random:NextNumber(0, options.spread or 0.12)
			task.delay(duration, function()
				if not part.Parent then return end
				TweenService:Create(part, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = Vector3.new(x, y, x),
					CFrame = cframe2 * CFrame.new(0, y / 2, 0),
				}):Play()
			end)
			task.delay(duration + (options.dur or 1.2), function()
				if not part.Parent then return end
				TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = Vector3.new(x * 0.6, 0.05, x * 0.6),
					CFrame = cframe2,
					Transparency = 1,
				}):Play()
			end)
			table.insert(parts, part)
		end
		local part = newPart(self.fx, {
			Name = "FrostMist",
			Size = Vector3.new(product * 2, 0.3, product * 2),
			CFrame = CFrame.new(position),
		})
		if options.mist ~= false then
			local particleEmitter = self:_emitter(part, {
				texture = "smoke",
				tex = options.mistTex,
				le = 0.35,
				colors = { options.mistColor or white, options.color or white },
				size = options.mistSize or 3.2,
				speed = { 3, 7 },
				life = { 1, 1.8 },
				transparency = 0.35,
			}, {
				EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(80, 80), Shape = Enum.ParticleEmitterShape.Disc,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Acceleration = Vector3.new(0, -0.8 * result, 0), Drag = 2.5,
				Size = seq({
					{ 0, (options.mistSize or 3.2) * result * 0.6 },
					{ 1, (options.mistSize or 3.2) * result * 1.7 },
				}),
				RotSpeed = NumberRange.new(-30, 30),
			})
			particleEmitter:Emit(options.mistCount or 18)
		end
		if options.shardTex then
			local particleEmitter = self:_emitter(part, {
				tex = options.shardTex,
				flip = "oneshot",
				le = 0.6,
				colors = { white, options.color or white },
				size = options.shardSize or 2.2,
				speed = { 6, 14 },
				life = { 0.45, 0.7 },
				transparency = 0,
			}, {
				EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -30 * result, 0),
				Drag = 0.5,
			})
			particleEmitter:Emit(options.shardCount or 10)
		end
		task.delay((options.spread or 0.12) + (options.dur or 1.2) + 0.7, function()
			for _, part2 in ipairs(parts) do
				part2:Destroy()
			end
			part:Destroy()
		end)
	elseif fx == "quake" then
		local point = self:_point(options.bone, true)
		local y = point.Y - 0.1
		local random = Random.new()
		local count, product = options.count or 6, (options.length or 6) * result
		local product2 = (options.width or 0.35) * result
		local color = options.color or Color3.fromRGB(255, 140, 60)
		local rim = options.rim or Color3.fromRGB(46, 34, 28)
		local segments = options.segments or 3
		local dur = options.dur or 1.2
		local spread = options.spread or 0.05
		local parts = {}
		local midpoints = {}
		local positions = {}
		local number = random:NextNumber(0, 2 * math.pi)
		for i = 1, count do
			local angle = number + (i - 1) / count * math.pi * 2 + random:NextNumber(-0.3, 0.3)
			local product3 = product * random:NextNumber(0.7, 1.15)
			local position = Vector3.new(point.X, y, point.Z)
				+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * (options.inner or 1.2) * result
			for j = 1, segments do
				local angle2 = angle + random:NextNumber(-0.45, 0.45)
				local z = product3 / segments
				local target = position + Vector3.new(math.cos(angle2), 0, math.sin(angle2)) * z
				local x = product2 * (1 - (j - 1) / segments * 0.55)
				local cframe = CFrame.lookAt((position + target) / 2, target)
				local cframe2 = CFrame.lookAt(position, target)
				local part = newPart(self.fx, {
					Name = "QuakeRim",
					Material = Enum.Material.Slate,
					Color = rim,
					Transparency = 0,
					Size = Vector3.new(x * 2.1, 0.06, 0.05),
					CFrame = cframe2,
				})
				local part2 = newPart(self.fx, {
					Name = "QuakeCore",
					Material = Enum.Material.Neon,
					Color = color,
					Transparency = 0,
					Size = Vector3.new(x, 0.1, 0.05),
					CFrame = cframe2 + Vector3.new(0, 0.02, 0),
				})
				local duration = (j - 1) * 0.045 + random:NextNumber(0, spread)
				task.delay(duration, function()
					if not part.Parent then return end
					local tweenInfo = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					TweenService:Create(part, tweenInfo, {
						Size = Vector3.new(x * 2.1, 0.06, z * 1.04),
						CFrame = cframe,
					}):Play()
					TweenService:Create(part2, tweenInfo, {
						Size = Vector3.new(x, 0.1, z),
						CFrame = cframe + Vector3.new(0, 0.02, 0),
					}):Play()
				end)
				task.delay(duration + dur, function()
					if not part.Parent then return end
					local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					TweenService:Create(part2, tweenInfo, { Color = rim, Transparency = 1 }):Play()
					TweenService:Create(part, tweenInfo, { Transparency = 1 }):Play()
				end)
				table.insert(parts, part)
				table.insert(parts, part2)
				table.insert(midpoints, (position + target) / 2)
				position = target
			end
			table.insert(positions, position)
		end

		if (options.rocks or 0) > 0 and #midpoints > 0 then
			local chunks = {}
			for i = 1, options.rocks do
				local midpoint = midpoints[(i - 1) % #midpoints + 1]
				local x = (options.rockSize or 0.9) * result * random:NextNumber(0.6, 1.25)
				local part = newPart(self.fx, {
					Name = "QuakeRock", Transparency = 0, Material = Enum.Material.Plastic, Color = options.rockColor
						or Color3.fromRGB(112, 92, 74),
					Size = Vector3.new(x, x * 0.8, x), CFrame = CFrame.new(midpoint + Vector3.new(0, x * 0.4, 0))
						* CFrame.Angles(0, random:NextNumber(0, 6.28), 0),
				})
				pcall(function() part.MaterialVariant = "EnvStud" end)
				local vector3 = Vector3.new(random:NextNumber(-0.5, 0.5), 1, random:NextNumber(-0.5, 0.5))
				local unit = vector3.Unit
				local rockSpeed = options.rockSpeed or { 9, 16 }
				table.insert(chunks, {
					part = part,
					vel = unit * random:NextNumber(rockSpeed[1], rockSpeed[2]) * math.sqrt(result),
					spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)),
				})
			end
			table.insert(self.active, {
				kind = "debris",
				chunks = chunks,
				t0 = self.t,
				life = 1.3,
				ground = self:_feet().Y,
				last = self.t,
			})
		end

		if options.molten then
			for i, position in ipairs(positions) do
				if i <= (options.spurts or 4) then
					local part = newPart(self.fx, { Name = "MagmaSpurt", CFrame = CFrame.new(position) })
					local particleEmitter = self:_emitter(part, {
						colors = { options.color2 or white, color },
						size = options.spurtSize or 0.6,
						speed = { 10, 20 },
						life = { 0.6, 1 },
					}, {
						EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(18, 18), Acceleration = Vector3.new(0, -38 * result, 0),
						Drag = 0.6,
					})
					particleEmitter:Emit(options.spurtCount or 10)
					local particleEmitter2 = self:_emitter(part, {
						texture = "smoke",
						colors = { Color3.fromRGB(70, 56, 52), Color3.fromRGB(30, 26, 26) },
						size = 2.4,
						speed = { 3, 6 },
						life = { 1.2, 1.8 },
						transparency = 0.35,
						rise = 3,
					}, {
						EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25),
					})
					particleEmitter2:Emit(4)
					table.insert(parts, part)
				end
			end
		end
		task.delay(spread + segments * 0.045 + dur + 1, function()
			for _, part in ipairs(parts) do
				part:Destroy()
			end
		end)
	elseif fx == "maelstrom" then
		local arms = options.arms or 5
		local tiles = options.tiles or 6
		local list = {
			options.color or white,
			options.color2 or options.color or white,
			options.dark or Color3.new(0, 0, 0),
		}
		local random = Random.new()
		local tiles2 = {}
		for i = 1, arms do
			for j = 1, tiles do
				local v = (i + j) % 3 + 1
				local part = newPart(self.fx, {
					Name = "MaelTile",
					Material = if v == 3 then Enum.Material.SmoothPlastic else Enum.Material.Neon,
					Color = list[v],
				})
				table.insert(tiles2, { part = part, arm = i, s = (j - 1) / math.max(1, tiles - 1), dark = v == 3 })
			end
		end
		local spouts = {}
		for i = 1, options.spouts or 0 do
			local segs = {}
			for j = 1, 3 do
				table.insert(segs, newPart(self.fx, {
					Name = "MaelSpout",
					Material = Enum.Material.Neon,
					Color = if j == 3 then list[2] else list[1],
				}))
			end
			table.insert(spouts, {
				segs = segs, a = (i - 1) / options.spouts * math.pi * 2 + random:NextNumber(-0.3, 0.3), r = random:NextNumber(0.55, 0.85),
				h = (options.spoutHeight or 8) * result * random:NextNumber(0.7, 1.15), d = random:NextNumber(0, 0.18),
				sprayed = false,
			})
		end

		local ground = options.ground == true or not (options.bone and self.bones[options.bone])
		table.insert(self.active, {
			kind = "maelstrom", tiles = tiles2, spouts = spouts, bone = options.bone, ground = ground, mode = options.mode
				or "blast",
			R = (options.radius or 10) * result, size = (options.size or 1) * result, turns = options.turns or 0.9, nA = arms, a0 = random:NextNumber(0, 2 * math.pi),
			w = (options.spoutWidth or 1.2) * result, spray = list[2], ahead = (options.ahead or 0) * result, t0 = self.t, life = options.dur
				or 1.2,
		})
	elseif fx == "crescent" then
		local segs = {}
		for _ = 1, options.count or 9 do
			local back = newPart(self.fx, {
				Name = "CrescentBack",
				Material = Enum.Material.SmoothPlastic,
				Color = options.color2 or Color3.new(0, 0, 0),
			})
			local core = newPart(self.fx, {
				Name = "Crescent",
				Material = Enum.Material.Neon,
				Color = options.color or white,
			})
			table.insert(segs, { back = back, core = core })
		end
		local pivot = self.model:GetPivot()
		local vector3 = Vector3.new(pivot.LookVector.X, 0, pivot.LookVector.Z)
		local unit = if vector3.Magnitude > 0.001 then vector3.Unit else -Vector3.zAxis
		local position = self:_point(options.bone)
		local cframe = CFrame.lookAt(position, position + unit) * CFrame.Angles(0, 0, math.rad(options.tilt or 0))
		local r = (options.radius or 8) * result
		local host = newPart(self.fx, { Name = "CrescentSparks", CFrame = cframe * CFrame.new(0, r * 0.45, -1) })
		local particleEmitter = self:_emitter(host, {
			colors = { options.color or white, options.color2 or white },
			size = 0.6,
			speed = { 6, 14 },
			life = { 0.3, 0.6 },
		})
		particleEmitter:Emit(options.sparks or 18)
		table.insert(self.active, {
			kind = "crescent", segs = segs, base = cframe, R = r, travel = (options.travel or 8) * result,
			arc = math.rad(options.arc or 140), w = (options.width or 1.5) * result, sweep = options.sweep or 0.1, host = host, t0 = self.t, life = options.dur
				or 0.5,
		})
	elseif fx == "orbit" then
		local count = options.count or 8
		local bits = {}
		local colors2 = options.colors or { options.color or white }
		for i = 1, count do
			local color = colors2[(i - 1) % #colors2 + 1]
			local v = i % 2 == 1 or options.allPearls
			local product = (options.size or 0.6) * result * (v and 1 or 0.8)
			table.insert(bits, newPart(self.fx, {
				Name = "OrbitBit", Shape = if v then Enum.PartType.Ball else Enum.PartType.Block,
				Material = Enum.Material.Neon, Color = color, Size =
					if v then Vector3.one * product else Vector3.new(product * 0.7, product * 1.3, product * 0.7),
			}))
		end
		table.insert(self.active, {
			kind = "orbit", bits = bits, bone = options.bone, R = (options.radius or 6) * result, H = (
				options.height
				or 0
			)
				* result,
			spin = options.spin or 2.2, tilt = math.rad(options.tilt or 12), t0 = self.t, life = options.dur or 1.6, a0 = math.random()
				* math.pi
				* 2,
		})
	end
end

function CreatureReveal:_startFire(options)
	local mouth = self.mouth
	if not mouth then return end

	if options.sound then self:_sound(options.sound) end
	local result = self:K()

	local isLava = options.palette == "lava"
	local function cs(list): ColorSequence
		local colorSequenceKeypoints = {}
		for _, item in ipairs(list) do
			table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], item[2]))
		end
		return ColorSequence.new(colorSequenceKeypoints)
	end
	local function em(items)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.EmissionDirection = Enum.NormalId.Front
		particleEmitter.LightInfluence = 0
		particleEmitter.Rate = 0
		particleEmitter.Rotation = NumberRange.new(0, 360)
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = mouth
		return particleEmitter
	end
	local core = em({
		Texture = "rbxasset://textures/particles/fire_main.dds", LightEmission = 1, Brightness = 1.5,

		Color = if isLava
			then cs({
				{ 0, Color3.fromRGB(255, 250, 220) },
				{ 0.2, Color3.fromRGB(255, 214, 90) },
				{ 0.6, Color3.fromRGB(255, 120, 30) },
				{ 1, Color3.fromRGB(200, 50, 15) },
			})
			else ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.2, Color3.fromRGB(190, 235, 255)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(110, 190, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 130, 255)),
			}),
		Size = seq({ { 0, 0.5 * result }, { 0.25, 1.8 * result }, { 1, 3.6 * result } }), Transparency = seq({
			{ 0, 0 },
			{ 0.6, 0.15 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.34, 0.48), Speed = NumberRange.new(40 * result, 52 * result), SpreadAngle = Vector2.new(5, 5), Drag = 0.7,
		RotSpeed = NumberRange.new(-180, 180),
	})
	local tongues = em({
		Texture = "rbxasset://textures/particles/fire_main.dds", LightEmission = 0.75, Brightness = 1.3,

		Color = if isLava
			then cs({
				{ 0, Color3.fromRGB(255, 190, 70) },
				{ 0.45, Color3.fromRGB(255, 100, 25) },
				{ 1, Color3.fromRGB(150, 35, 15) },
			})
			else ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 225, 255)),
				ColorSequenceKeypoint.new(0.45, Color3.fromRGB(80, 165, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 105, 235)),
			}),
		Size = seq({ { 0, 0.8 * result }, { 0.4, 2.9 * result }, { 1, 5.2 * result } }), Transparency = seq({
			{ 0, 0.15 },
			{ 0.5, 0.35 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.42, 0.62), Speed = NumberRange.new(30 * result, 42 * result), SpreadAngle = Vector2.new(11, 11), Drag = 0.9,
		RotSpeed = NumberRange.new(-140, 140), Acceleration = Vector3.new(0, 2.5 * result, 0),
	})
	local warm = em({
		Texture = "rbxasset://textures/particles/fire_main.dds", LightEmission = 1, Brightness = 1,

		Color = ColorSequence.new(Color3.fromRGB(255, 236, 190), Color3.fromRGB(255, 196, 120)),
		Size = seq({ { 0, 0.4 * result }, { 0.5, 1.6 * result }, { 1, 0.2 * result } }), Transparency = seq({
			{ 0, 0.3 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(30 * result, 40 * result), SpreadAngle = Vector2.new(5, 5),
		Drag = 1.5,
	})
	local tips = em({
		Texture = "rbxasset://textures/particles/sparkles_main.dds", LightEmission = 1, Brightness = 2,

		Color = if isLava
			then ColorSequence.new(Color3.fromRGB(255, 240, 180), Color3.fromRGB(255, 140, 40))
			else ColorSequence.new(white, Color3.fromRGB(140, 210, 255)),
		Size = seq({ { 0, 0.5 * result }, { 1, 0 } }), Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(34 * result, 58 * result),
		SpreadAngle = Vector2.new(20, 20), Drag = 1.2, Acceleration = Vector3.new(0, 4 * result, 0),
	})
	local embers = em({
		Texture = "rbxasset://textures/particles/sparkles_main.dds", LightEmission = 1,

		Color = if isLava
			then ColorSequence.new(Color3.fromRGB(255, 210, 120), Color3.fromRGB(255, 80, 20))
			else ColorSequence.new(Color3.fromRGB(230, 248, 255), Color3.fromRGB(110, 190, 255)),
		Size = seq({ { 0, 0.35 * result }, { 1, 0 } }), Lifetime = NumberRange.new(0.9, 1.6), Speed = NumberRange.new(4 * result, 12 * result),
		SpreadAngle = Vector2.new(30, 30), Drag = 2.2, Acceleration = Vector3.new(0, 3 * result, 0),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = if isLava then Color3.fromRGB(255, 150, 60) else Color3.fromRGB(190, 230, 255)
	pointLight.Range = math.min(18 * result, 40)
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = mouth
	table.insert(self.active, {
		kind = "fire",
		t0 = self.t, life = (options.stop or 1) + 1.2, expand = options.expand or 0.17, diminish = options.diminish
			or 0.67,
		stop = options.stop or 1,
		core = core, tongues = tongues, warm = warm, tips = tips, embers = embers, light = pointLight, k = result,
	})

	core.Speed = NumberRange.new(5 * result, 9 * result)
	core.Lifetime = NumberRange.new(0.14, 0.22)
	core:Emit(10)
	warm:Emit(4)
	pointLight.Brightness = 0.9
end

local function stepFire(data, p: number)
	local k = data.k
	local flag = p < data.expand
	local v = (p - data.expand) / 0.18
	local smoothed = smooth(v)
	local ratio = (p - data.diminish) / math.max(0.1, data.stop - data.diminish)
	local remaining = 1 - smooth(ratio)
	local v2 = if data.stop <= p then 0 elseif flag then 0 else smoothed * remaining
	if flag then
		local ratio2 = p / data.expand
		local smoothed2 = smooth(ratio2)
		data.core.Rate = 40 * smoothed2
		data.core.Speed = NumberRange.new(4 * k, 7 * k)
		data.core.Lifetime = NumberRange.new(0.12, 0.18)
		data.light.Brightness = 0.6 * smoothed2
	else
		data.core.Speed = NumberRange.new(36 * k, 48 * k)
		data.core.Lifetime = NumberRange.new(0.35, 0.5)
		data.core.Rate = 150 * v2
		data.tongues.Rate = 95 * v2
		data.warm.Rate = 40 * v2
		data.tips.Rate = 70 * v2
		data.light.Brightness = 0.6 + 1.4 * v2
	end

	data.embers.Rate =
		if p >= data.diminish - 0.1 and p < data.stop + 0.35 then 45 * (1 - smooth((p - data.stop) / 0.35)) else 0
	if data.stop <= p then
		data.light.Brightness = math.max(0, 0.6 * (1 - (p - data.stop) / 0.5))
	end
end

function CreatureReveal:_trackBox(p: number)
	local model = self.model
	if not model.Parent then return end
	local pivot = model:GetPivot()
	local scale = math.max(model:GetScale(), 0.001)
	local v = (self.boxMax.Y - self.boxMin.Y) * 0.06
	local product = Vector3.one * v
	local boxMin, boxMax = self.boxMin, self.boxMax
	for _, bone in pairs(self.bones) do
		local ratio = pivot:PointToObjectSpace(bone.TransformedWorldCFrame.Position) / scale
		boxMin = boxMin:Min(ratio - product)
		boxMax = boxMax:Max(ratio + product)
	end
	self.boxMin = boxMin
	self.boxMax = boxMax
	local alpha = 1 - math.exp(-math.max(p, 0) * 2.5)
	self.boxMinS = self.boxMinS:Lerp(boxMin, alpha)
	self.boxMaxS = self.boxMaxS:Lerp(boxMax, alpha)
end

CreatureReveal.FRAME_MARGIN = 1.12
CreatureReveal.PITCH = 0.21655030497608926

function CreatureReveal:ViewExtents(vector: Vector3, p: number?, p2: number?)
	local v = p2 or self.model:GetScale()
	local pivot = self.model:GetPivot()
	local product, product2 = self.boxMinS * v, self.boxMaxS * v
	local vector_2 = (product2 - product) / 2
	local worldPoint = pivot:PointToWorldSpace((product + product2) / 2)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local angle = p or CreatureReveal.PITCH
	local direction = (unit * math.cos(angle) - Vector3.yAxis * math.sin(angle)).Unit
	local cross = unit:Cross(Vector3.yAxis)
	local crossUnit = cross.Unit
	local unitCross = crossUnit:Cross(direction)
	local unit2 = unitCross.Unit
	local vectors = { pivot.XVector, pivot.YVector, pivot.ZVector }
	local list = { vector_2.X, vector_2.Y, vector_2.Z }
	local sum, sum2, sum3 = 0, 0, 0
	for i = 1, 3 do
		sum += math.abs(vectors[i]:Dot(crossUnit)) * list[i]
		sum2 += math.abs(vectors[i]:Dot(unit2)) * list[i]
		sum3 += math.abs(vectors[i]:Dot(direction)) * list[i]
	end
	return worldPoint, sum, sum2, sum3
end

function CreatureReveal:FitDistance(p, vector: Vector3, p2: number?, p3: number?, value: number?, value2: number?)
	local worldPoint, sum, sum2, sum3 = self:ViewExtents(vector, p2, p3)
	local viewportSize = p.ViewportSize
	local fieldOfView = math.rad(p.FieldOfView)
	local v = math.atan(math.tan(fieldOfView / 2) * (viewportSize.X / math.max(viewportSize.Y, 1))) * 2
	local product = CreatureReveal.FRAME_MARGIN * (tonumber(self.model:GetAttribute("CameraFrameScale")) or 1)
	return
		math.max(sum2 / (value or 1) / math.tan(fieldOfView / 2), sum * (value2 or 1) / math.tan(v / 2)) * product + sum3,
		worldPoint,
		sum2
end

function CreatureReveal:StartPlot()
	if self.started then return end
	self.started = true
	self.walking = true
	self.t0 = os.clock()
	local primaryPart = self.model.PrimaryPart or self.model:FindFirstChild("RootPart")
	if primaryPart and primaryPart:IsA("BasePart") then
		local plotFxSound = Instance.new("Attachment")
		plotFxSound.Name = "PlotFxSound"
		plotFxSound.Position = Vector3.new(0, self.unitSize.Y * self.model:GetScale() * 0.4, 0)
		plotFxSound.Parent = primaryPart
		self.soundHost = plotFxSound
	end
end

function CreatureReveal:Step()
	if not self.started or self.destroyed then return end
	if not self.plot then
		local now = os.clock()
		local _success = pcall(self._trackBox, self, now - (self.boxClk or now))
		self.boxClk = now
	end

	self.t = self:_clipTime()
	local t = self.t

	while self.nextEvent <= #self.events and t >= self.events[self.nextEvent].at do
		local event = self.events[self.nextEvent]
		self.nextEvent += 1
		if not self.endedFx then
			local success, result = pcall(self._fx, self, event)
			if not success then warn("[CreatureReveal]", event.fx, result) end
		end
	end

	local hatchLength = self:HatchLength()
	if self.anim and not self.walking and not self.holding and hatchLength > 0 and t >= hatchLength - 0.4 then
		self.walking = true
		if not self.noAutoWalk then self.anim:WalkInPlace(0.45, 0.85) end
		self.anim:Stop("Hatch", 0.45)
	end

	local v = 0
	for _, cue in ipairs(self.preset.Camera or {}) do
		if t >= cue.from and t <= cue.to then
			v = 1
			self.cue = cue
		end
	end
	local now = os.clock()
	local elapsed = math.clamp(now - (self.lastClk or now), 0, 0.1)
	self.lastClk = now
	self.faceK += (v - self.faceK) * math.min(1, elapsed * 3.2)

	if self.shakeUntil and t < self.shakeUntil then
		self.shake = self.shakeAmp * ((self.shakeUntil - t) / self.shakeDur)
	else
		self.shake = 0
	end

	if self.mouthHost and self.mouthBone then
		self.mouthHost.CFrame = self.mouthBone.TransformedWorldCFrame
			* CFrame.new(self.mouthPos * self.model:GetScale())
			* self.mouthRot
	end

	local pivot = self.model:GetPivot()
	for i = #self.active, 1, -1 do
		local data = self.active[i]
		local difference = t - (data.t0 or 0)
		local flag = difference >= data.life
		if data.kind == "follow" then
			data.part.CFrame = pivot * CFrame.new(0, data.h * (data.low and 0.12 or 0.45), 0)
		elseif data.kind == "emit" then
			if flag then
				data.emitter.Rate = 0
				local host = data.host
				task.delay(2.5, function()
					if host.Parent and host:IsA("Attachment") then host:Destroy() end
				end)
			else
				data.emitter.Rate = data.rate
					* smooth(difference / 0.2)
					* (1 - smooth((difference - (data.life - 0.3)) / 0.3))
			end
		elseif data.kind == "ring" then
			local ratio = difference / data.life
			if flag then
				data.ring.anchor:Destroy()
			else
				data.ring:set(
					data.cf,
					0.4 + data.max * (1 - (1 - ratio) ^ 3),
					ratio * ratio,
					data.w * (1 - 0.6 * ratio)
				)
			end
		elseif data.kind == "runes" then
			local v2 = difference / 0.4
			local product = smooth(v2) * (1 - smooth((difference - (data.life - 0.6)) / 0.6))
			local v3 = difference * 0.35
			local position = pivot.Position + Vector3.new(0, 0.12, 0)
			for j, part in ipairs(data.parts) do
				local angle = (j - 1) / #data.parts * math.pi * 2 + v3
				part.CFrame = CFrame.new(
					position + Vector3.new(math.cos(angle) * data.R * 0.86, 0, math.sin(angle) * data.R * 0.86)
				)
					* CFrame.Angles(0, -angle + math.rad(45), 0)
				part.Transparency = 1 - 0.65 * product * (math.sin(difference * 6 + j) * 0.25 + 0.75)
			end
			local cframe = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)
			data.outer:set(cframe, data.R, 1 - 0.55 * product)
			data.inner:set(cframe, data.R * 0.72, 1 - 0.4 * product)
			if flag then
				for _, part in ipairs(data.parts) do
					part:Destroy()
				end
				data.outer.anchor:Destroy()
				data.inner.anchor:Destroy()
			end
		elseif data.kind == "arcs" then
			if flag then
				for _, arc in ipairs(data.arcs) do
					for _, part in ipairs(arc.parts) do
						part:Destroy()
					end
				end
			elseif t - data.last > 0.06 then
				data.last = t
				local v2 = difference / 0.25
				local product = smooth(v2) * (1 - smooth((difference - (data.life - 0.3)) / 0.3))
				for _, arc in ipairs(data.arcs) do
					local bone = self.bones[data.bones[data.rng:NextInteger(1, #data.bones)]]
					local bone2 = self.bones[data.bones[data.rng:NextInteger(1, #data.bones)]]
					if bone and bone2 and bone ~= bone2 and data.rng:NextNumber() < 0.75 then
						arc:set(bone.WorldPosition, bone2.WorldPosition, data.rng, 0.22, data.color, 1 - 0.85 * product)
					else
						for _, part in ipairs(arc.parts) do
							part.Transparency = 1
						end
					end
				end
			end
		elseif data.kind == "debris" then
			local clamped = math.clamp(t - data.last, 0, 0.1)
			data.last = t
			for _, chunk in ipairs(data.chunks) do
				chunk.vel += Vector3.new(0, -60, 0) * clamped
				local position = chunk.part.Position + chunk.vel * clamped
				if position.Y < data.ground + chunk.part.Size.Y * 0.4 then
					position = Vector3.new(position.X, data.ground + chunk.part.Size.Y * 0.4, position.Z)
					chunk.vel = Vector3.new(chunk.vel.X * 0.4, math.abs(chunk.vel.Y) * 0.25, chunk.vel.Z * 0.4)
				end
				chunk.part.CFrame = CFrame.new(position)
					* chunk.part.CFrame.Rotation
					* CFrame.Angles(chunk.spin.X * clamped, chunk.spin.Y * clamped, chunk.spin.Z * clamped)
				local part = chunk.part
				local v2 = (difference - 0.8) / 0.5
				part.Transparency = smooth(v2)
			end
			if flag then
				for _, chunk in ipairs(data.chunks) do
					chunk.part:Destroy()
				end
			end
		elseif data.kind == "sunburst" then
			if flag then
				for _, ray in ipairs(data.rays) do
					ray:Destroy()
				end
				if data.disc then data.disc:Destroy() end
			else
				local currentCamera = workspace.CurrentCamera
				local bone = data.bone and self.bones[data.bone]
				local position
				if bone then
					position = bone.TransformedWorldCFrame.Position
				else
					position = pivot.Position + Vector3.new(0, self.unitSize.Y * self.model:GetScale() * 0.6, 0)
				end
				local cframe = currentCamera.CFrame
				local offset = position - cframe.Position
				local vector = if offset.Magnitude > 0.001 then offset.Unit else cframe.LookVector
				position += vector * data.back
				local cross = vector:Cross(Vector3.yAxis)
				local vector_2 = if cross.Magnitude > 0.001 then cross.Unit else cframe.RightVector
				local vectorCross = vector_2:Cross(vector)
				local unit = vectorCross.Unit
				local v2 = difference / 0.3
				local smoothed = smooth(v2)
				local v3 = (difference - (data.life - 0.5)) / 0.5
				local product = smoothed * (1 - smooth(v3))
				local v4 = data.R * 0.3
				for j, ray in ipairs(data.rays) do
					local angle = data.a0 + (j - 1) / #data.rays * math.pi * 2 + difference * data.spin
					local v5 = if j % 2 == 1 then 1 else 0.6
					local product2 = data.R
						* v5
						* (0.45 + 0.55 * smoothed)
						* (math.sin(difference * 7 + j * 1.7) * 0.1 + 0.9)
					local sum = vector_2 * math.cos(angle) + unit * math.sin(angle)
					local sum2 = vector_2 * -math.sin(angle) + unit * math.cos(angle)
					ray.Size = Vector3.new(data.w * (v5 == 1 and 1 or 0.7), math.max(0.05, product2), 0.05)
					ray.CFrame = CFrame.fromMatrix(position + sum * (v4 + product2 / 2), sum2, sum)
					ray.Transparency = 1 - data.power * product * (math.sin(difference * 9 + j) * 0.2 + 0.8)
				end
				if data.disc then
					local product2 = v4 * 2.1 * (0.6 + 0.4 * smoothed)
					data.disc.Size = Vector3.new(0.05, product2, product2)
					data.disc.CFrame = CFrame.fromMatrix(position + vector * 0.1, vector, unit)
					data.disc.Transparency = 1 - 0.55 * data.power * product
				end
			end
		elseif data.kind == "pillar" then
			if flag then
				data.outer:Destroy()
				data.core:Destroy()
			else
				local position = pivot.Position
				local v2 = difference / 0.22
				local smoothed = smooth(v2)
				local y = position.Y + data.H
				local difference2 = y - data.H * smoothed
				local x = math.max(0.1, y - difference2)
				local ratio = (difference - 0.3) / math.max(0.1, data.life - 0.3)
				local remaining = 1 - smooth(ratio)
				local v3 = 1 + 0.7 * smooth((difference - 0.2) / math.max(0.1, data.life - 0.2))
				local cframe = CFrame.new(position.X, (y + difference2) / 2, position.Z)
					* CFrame.Angles(0, 0, math.rad(90))
				data.outer.Size = Vector3.new(x, data.R * 2 * v3, data.R * 2 * v3)
				data.outer.CFrame = cframe
				data.outer.Transparency = 1 - 0.4 * remaining * smoothed
				data.core.Size = Vector3.new(x, data.R * 0.5 * v3, data.R * 0.5 * v3)
				data.core.CFrame = cframe
				data.core.Transparency = 1 - 0.65 * remaining * smoothed
			end
		elseif data.kind == "vines" then
			if flag then
				for _, vine in ipairs(data.vines) do
					for _, seg in ipairs(vine.segs) do
						seg:Destroy()
					end
					vine.leaf:Destroy()
				end
			else
				local v2 = (difference - (data.life - 0.5)) / 0.5
				local smoothed = smooth(v2)
				for _, vine in ipairs(data.vines) do
					local v3 = (difference - vine.delay) / 0.45
					local product = smooth(v3) * (1 - smoothed)
					local len = #vine.segs
					local function P(x)
						local angle = vine.a + vine.tw * x
						local product = vine.r * (1 - 0.5 * x)
						return data.base
							+ Vector3.new(
								math.cos(angle) * product,
								vine.h * x + math.sin(difference * 5 + vine.a) * 0.15 * x * vine.h * 0.1,
								math.sin(angle) * product
							)
					end
					for j, seg in ipairs(vine.segs) do
						local ratio, v4 = (j - 1) / len, j / len
						if ratio >= product then
							seg.Transparency = 1
						else
							v4 = math.min(v4, product)
							local result = P(ratio)
							local target = P(v4)
							local x = data.w * (1 - 0.55 * ratio)
							seg.Size = Vector3.new(x, x, (target - result).Magnitude + x * 0.4)
							seg.CFrame = CFrame.lookAt((result + target) / 2, target)
							seg.Transparency = 0.12 + 0.6 * smoothed
						end
					end
					if product > 0.95 then
						local position = P(product)
						local x = data.w * 2.2
						vine.leaf.Size = Vector3.new(x, data.w * 0.3, x * 1.4)
						vine.leaf.CFrame = CFrame.new(position) * CFrame.Angles(0, vine.a + difference * 2, 0.5)
						vine.leaf.Transparency = 0.15 + 0.6 * smoothed
					else
						vine.leaf.Transparency = 1
					end
				end
			end
		elseif data.kind == "pulse" then
			if flag then
				data.shell:Destroy()
				data.core:Destroy()
			else
				local bone = data.bone and self.bones[data.bone]
				local position
				if bone then
					position = bone.TransformedWorldCFrame.Position
				else
					position = pivot.Position + Vector3.new(0, self.unitSize.Y * self.model:GetScale() * 0.5, 0)
				end
				local clamp01_2 = clamp01(difference / data.life)
				local v2 = 1 + data.R * (1 - (1 - clamp01_2) ^ 3)
				data.shell.Size = Vector3.one * v2 * 2
				data.shell.CFrame = CFrame.new(position)
				data.shell.Transparency = 0.15 + 0.85 * smooth(clamp01_2)
				local v3 = difference / 0.35
				local remaining = 1 - smooth(v3)
				data.core.Size = Vector3.one * (1.5 + data.R * 0.25 * smooth(difference / 0.15))
				data.core.CFrame = CFrame.new(position)
				data.core.Transparency = 1 - 0.7 * remaining
			end
		elseif data.kind == "orbit" then
			if flag then
				for _, bit in ipairs(data.bits) do
					bit:Destroy()
				end
			else
				local bone = data.bone and self.bones[data.bone]
				local position = (if bone then bone.TransformedWorldCFrame.Position else pivot.Position + Vector3.new(
					0,
					self.unitSize.Y * self.model:GetScale() * 0.5,
					0
				))
					+ Vector3.new(0, data.H, 0)
				local v2 = difference / 0.35
				local smoothed = smooth(v2)
				local v3 = (difference - (data.life - 0.45)) / 0.45
				local smoothed2 = smooth(v3)
				local product = data.R * (0.35 + 0.65 * smoothed) * (1 + 0.8 * smoothed2)
				for j, bit in ipairs(data.bits) do
					local angle = data.a0 + (j - 1) / #data.bits * math.pi * 2 + difference * data.spin
					local vector3 = Vector3.new(
						math.cos(angle) * product,
						math.sin(angle * 2 + j) * 0.12 * data.R + math.sin(angle) * product * math.sin(data.tilt),
						math.sin(angle) * product * math.cos(data.tilt)
					)
					bit.CFrame = CFrame.new(position + vector3) * CFrame.Angles(difference * 3 + j, difference * 2, 0)
					bit.Transparency = 1 - 0.9 * smoothed * (1 - smoothed2)
				end
			end
		elseif data.kind == "maelstrom" then
			if flag then
				for _, tile in ipairs(data.tiles) do
					tile.part:Destroy()
				end
				for _, spout in ipairs(data.spouts) do
					for _, seg in ipairs(spout.segs) do
						seg:Destroy()
					end
				end
			else
				local bone = not data.ground and data.bone and self.bones[data.bone]
				local position
				if bone then
					position = bone.TransformedWorldCFrame.Position
				else
					position = pivot.Position + Vector3.new(0, 0.25, 0)
				end
				if data.ahead ~= 0 then
					local vector3 = Vector3.new(pivot.LookVector.X, 0, pivot.LookVector.Z)
					if vector3.Magnitude > 0.001 then position += vector3.Unit * data.ahead end
				end
				local clamp01_2 = clamp01(difference / data.life)
				local isPull = data.mode == "pull"
				local v2, product, product2

				if isPull then
					v2 = 1 - 0.78 * smooth(clamp01_2)
					product = data.turns * math.pi * 2 * (clamp01_2 + clamp01_2 * clamp01_2)
					local v3 = difference / 0.3
					local smoothed = smooth(v3)
					local v4 = (clamp01_2 - 0.8) / 0.2
					product2 = smoothed * (1 - smooth(v4))
				else
					v2 = 0.15 + 0.85 * (1 - (1 - clamp01_2) ^ 3)
					product = data.turns * math.pi * 2 * (1 - (1 - clamp01_2) ^ 2)
					local v3 = difference / 0.06
					local smoothed = smooth(v3)
					local v4 = (clamp01_2 - 0.45) / 0.55
					product2 = smoothed * (1 - smooth(v4))
				end
				for _, tile in ipairs(data.tiles) do
					local s = tile.s
					local product3 = data.R * (0.18 + 0.82 * s) * v2
					local angle = data.a0 + (tile.arm - 1) / data.nA * math.pi * 2 + product + (1 - s) * 2.2
					local y = data.R * 0.16 * s * v2
						- (if isPull then 0.15 * data.R * (1 - s) * smooth(clamp01_2) else 0)
					local position2 = position + Vector3.new(math.cos(angle) * product3, y, math.sin(angle) * product3)
					local vector3 = Vector3.new(-math.sin(angle), 0, math.cos(angle))
					local z = data.size * (0.7 + 0.9 * s) * (isPull and 1 or 1 + 0.6 * clamp01_2)
					tile.part.Size = Vector3.new(data.size * (0.45 + 0.35 * s), data.size * 0.28, z)
					tile.part.CFrame = CFrame.lookAt(position2, position2 + vector3)
						* CFrame.Angles(0, 0, math.rad(25 * s))
					tile.part.Transparency = 1
						- (tile.dark and 0.8 or 0.9) * product2 * (math.sin(difference * 11 + s * 6) * 0.15 + 0.85)
				end
				for _, spout in ipairs(data.spouts) do
					local difference2 = difference - spout.d
					local position2 = position
						+ Vector3.new(
							math.cos(spout.a) * data.R * spout.r * v2,
							0,
							math.sin(spout.a) * data.R * spout.r * v2
						)
					local v3 = difference2 / 0.18
					local smoothed = smooth(v3)
					local ratio = (difference2 - 0.35) / math.max(0.2, data.life - 0.5)
					local smoothed2 = smooth(ratio)
					local product3 = spout.h * smoothed * (1 - 0.85 * smoothed2)
					local sum = 0
					for j, seg in ipairs(spout.segs) do
						local v4 = product3 / 3
						local x = data.w * (1.15 - 0.3 * j)
						seg.Size = Vector3.new(x, math.max(0.05, v4), x)
						seg.CFrame = CFrame.new(position2 + Vector3.new(0, sum + v4 / 2, 0))
							* CFrame.Angles(0, spout.a + j * 0.4, 0)
						seg.Transparency = if difference2 <= 0 then 1 else 0.15 + 0.85 * smoothed2
						sum += v4
					end
					if not spout.sprayed and difference2 >= 0.16 then
						spout.sprayed = true
						local part = newPart(self.fx, {
							Name = "MaelSpray",
							CFrame = CFrame.new(position2 + Vector3.new(0, spout.h, 0)),
						})
						local particleEmitter = self:_emitter(part, {
							colors = { white, data.spray },
							size = 0.7,
							speed = { 5, 11 },
							life = { 0.4, 0.8 },
						}, {
							EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(45, 45),
							Acceleration = Vector3.new(0, -30, 0),
							Drag = 1,
						})

						particleEmitter:Emit(8)
						task.delay(1.2, function() part:Destroy() end)
					end
				end
			end
		elseif data.kind == "crescent" then
			if flag then
				for _, seg in ipairs(data.segs) do
					seg.back:Destroy()
					seg.core:Destroy()
				end
				data.host:Destroy()
			else
				local clamp01_2 = clamp01(difference / data.life)
				local product = data.travel * (1 - (1 - clamp01_2) ^ 2)
				local product2 = data.R * (1 + 0.25 * clamp01_2)
				local v2 = (clamp01_2 - 0.35) / 0.65
				local smoothed = smooth(v2)
				local len = #data.segs
				local product3 = 2 * product2 * math.sin(data.arc / (len * 2))
				local cframe = data.base * CFrame.new(0, 0, -product)
				for j, seg in ipairs(data.segs) do
					local ratio = (j - 0.5) / len
					local angle = -data.arc / 2 + data.arc * ratio
					local v3 = (difference - data.sweep * (j - 1) / len) / 0.05
					local smoothed2 = smooth(v3)
					local product4 = data.w * (math.sin(math.pi * ratio) ^ 0.8 * 0.82 + 0.18) * (1 - 0.4 * clamp01_2)

					local vector3 = Vector3.new(math.sin(angle), math.cos(angle), 0)
					local vector3_2 = Vector3.new(math.cos(angle), -math.sin(angle), 0)
					local position = vector3 * product2 - Vector3.new(0, product2 * 0.55, 0)
					local cframe2 = cframe * CFrame.fromMatrix(position, vector3_2, vector3)
					seg.core.Size = Vector3.new(product3 * 1.08, math.max(0.05, product4), math.max(0.05, 0.3 * data.w))
					seg.core.CFrame = cframe2
					seg.core.Transparency = 1 - smoothed2 * (1 - smoothed)
					seg.back.Size = Vector3.new(
						product3 * 1.12,
						math.max(0.05, product4 * 1.5),
						math.max(0.05, 0.22 * data.w)
					)
					seg.back.CFrame = cframe2 * CFrame.new(0, -0.3 * product4, 0.12 * data.w)
					seg.back.Transparency = 1 - 0.85 * smoothed2 * (1 - smoothed)
				end
			end
		elseif data.kind == "fire" then
			stepFire(data, difference)
			if flag then
				for _, instance in ipairs({ data.core, data.tongues, data.warm, data.tips, data.embers, data.light }) do
					instance:Destroy()
				end
			end
		end
		if flag then table.remove(self.active, i) end
	end
end

function CreatureReveal:Frame(p, vector: Vector3, value: number?, value2: number?, vector3: Vector3?, value3: number?)
	local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
	local unit = if vector3_2.Magnitude > 0.001 then vector3_2.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local vector_2 = self.unitSize * self.model:GetScale()
	local viewportSize = p.ViewportSize
	local fieldOfView = math.rad(p.FieldOfView)
	local v = math.atan(math.tan(fieldOfView / 2) * (viewportSize.X / math.max(viewportSize.Y, 1))) * 2
	local max = math.max(vector_2.X, vector_2.Z, value3 or 0)
	local y = vector_2.Y

	local frameScale = self.preset and self.preset.FrameScale or 1
	local v2 = (math.max(y * 0.62 / math.tan(fieldOfView / 2), max * 0.55 / math.tan(v / 2)) + max * 0.3) * frameScale
		+ (value or 0)
	local v3 = vector3 or self.model:GetPivot().Position

	y = math.max(y, (self.boxMaxS.Y - self.boxMinS.Y) * self.model:GetScale())
	local vector_3 = v3 + Vector3.yAxis * (y * (value2 or 0.42))

	local worldPoint, sum, sum2, sum3 = self:ViewExtents(unit, 0.19739555984988078)
	if not vector3 then vector_3 = Vector3.new(worldPoint.X, vector_3.Y, worldPoint.Z) end
	local sum4 = sum2 + math.abs(worldPoint.Y - vector_3.Y)
	local max2 = math.max(sum, (value3 or 0) / 2)
	local product = CreatureReveal.FRAME_MARGIN * (tonumber(self.model:GetAttribute("CameraFrameScale")) or 1)
	local sum5 = math.max(sum4 / math.tan(fieldOfView / 2), max2 / math.tan(v / 2)) * product + sum3 + (value or 0)
	v2 = math.max(v2, sum5)

	local vector_4 = vector_3 - unit * v2 + Vector3.yAxis * (v2 * 0.2) + unit2 * (v2 * 0.1)
	local head = self.bones.Head
	if head and self.faceK > 0.001 then
		local position = head.TransformedWorldCFrame.Position
		local product2 = v2 * (self.cue and self.cue.amount or 0.5)
		local position2 = position + Vector3.yAxis * (y * 0.02)
		local v4 = position2 - unit * product2 + Vector3.yAxis * (product2 * 0.14) + unit2 * (product2 * 0.12)
		local side = self.cue and self.cue.side
		if side then
			local vector_5 = self.model:GetPivot().LookVector
			vector_5 = Vector3.new(vector_5.X, 0, vector_5.Z).Unit
			local unit3 = vector_5:Cross(Vector3.yAxis).Unit
			if unit3:Dot(-unit) < 0 then unit3 = -unit3 end
			local angle = math.rad(side)
			local unit4 = (vector_5 * math.cos(angle) + unit3 * math.sin(angle)).Unit
			v4 = position2 + unit4 * product2 + Vector3.yAxis * (product2 * 0.16)
		end
		local faceK = self.faceK
		local alpha = smooth(faceK)
		vector_3 = vector_3:Lerp(position2, alpha)
		vector_4 = vector_4:Lerp(v4, alpha)
	end

	if vector_3.Z < 4 and math.abs(vector_3.X) < 60 and math.abs(vector_4.X) > 33 then
		local vector_5 = vector_4 - vector_3
		local vector3_3 = Vector3.new(vector_5.X, 0, vector_5.Z)
		local magnitude = vector3_3.Magnitude
		local x = math.clamp(vector_4.X, -33, 33)
		local x2 = x - vector_3.X
		local z = if vector_5.Z ~= 0 then math.sign(vector_5.Z) else 1
		vector_4 = Vector3.new(x, vector_4.Y, vector_3.Z + z * math.sqrt(math.max(magnitude * magnitude - x2 * x2, 0)))
	end
	return vector_4, vector_3
end

function CreatureReveal:EndHatchFx()
	self.endedFx = true
	for _, v in ipairs(self.active) do
		if v.kind == "emit" then
			v.emitter.Rate = 0
			v.life = 0
		end
	end
end

function CreatureReveal:Destroy(flag: boolean?)
	if self.destroyed then return end
	self.destroyed = true
	if self.anim then self.anim:Destroy() end
	if self.mouth then self.mouth:Destroy() end
	for _, list in pairs(self.preSounds or {}) do
		for _, instance in ipairs(list) do
			instance:Destroy()
		end
	end
	for _, sound in ipairs(self.sounds) do
		if flag and sound.Parent then
			TweenService:Create(sound, TweenInfo.new(0.3), { Volume = 0 }):Play()
			task.delay(0.35, function() sound:Destroy() end)
		end
	end
	self.fx:Destroy()
	table.clear(self.active)
	if self.soundHost then
		local soundHost = self.soundHost
		self.soundHost = nil
		task.delay(4, function() soundHost:Destroy() end)
	end
end

return CreatureReveal