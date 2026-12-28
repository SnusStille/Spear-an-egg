local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local Common = require(script.Parent:WaitForChild("Common"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local DivineEgg = require(script.Parent:WaitForChild("DivineEgg"))
local AwakeningFx = require(script.Parent:WaitForChild("AwakeningFx"))
local AwakeningUI = require(script.Parent:WaitForChild("AwakeningUI"))
local RewardCard = require(script.Parent.Parent:WaitForChild("RewardCard"))

local Awakening = setmetatable({}, { __index = Common })
Awakening.__index = Awakening

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local smooth, seg, lerp = DivineFx.smooth, DivineFx.seg, DivineFx.lerp
local Palette = AwakeningConfig.Palette

local bank = {
	aBed = { id = 1839997637, vol = 0.45, start = 0.6 },
	aGrow = { id = 9125807267, vol = 1.3, peak = 0.67 },
	aChime = { id = 17208380755, vol = 1.5 },
	aThunder = { id = 121414402205285, vol = 1.5, start = 0.17, maxLen = 2.4, fade = 0.45 },
	aTick = { id = 9119717523, vol = 0.8 },
	aSwell = { id = 9043336050, vol = 0.9, peak = 1.07 },
	aBoom = { id = 9125404320, vol = 2.5, start = 0.02 },
	aPad = { id = 1840984497, vol = 1 },

	aEggShow = { id = 9043340893, vol = 0.42, start = 0.12 },
	aShell1 = { id = 9120259134, vol = 2, start = 1.58, maxLen = 0.9, fade = 0.3 },
	aShell2 = { id = 9126241702, vol = 2.1, start = 0.66, maxLen = 1.3, fade = 0.35 },
	aShell3 = {
		id = 9120965080,
		vol = 1.45,
		start = 0.06,
	},
	dvGround = { id = 9118641124, vol = 0.2, start = 1 },
	dvStormWind = { id = 9125742262, vol = 0.26, speed = 0.9 },
	dvFallRise = { id = 9040281024, vol = 0.32, peak = 4.12 },
	dvImpactSlam = { id = 1841318075, vol = 0.62, start = 0.07 },
	dvImpactDeep = { id = 9125484526, vol = 0.72 },
	dvImpactLow = { id = 9113435763, vol = 0.68, start = 0.11 },
	dvImpactSub = { id = 9119661511, vol = 0.56, start = 0.12 },
	dvImpactRumble = { id = 9043339734, vol = 0.38, start = 0.09, speed = 0.82, maxLen = 4.5, fade = 1.6 },
	dvDebris = { id = 9125882559, vol = 0.3, start = 0.34, maxLen = 1.4, fade = 0.4 },
	dvHatchBoom = { id = 105960967482253, vol = 0.7, start = 0.07 },
	dvHatchGong = { id = 9046655778, vol = 0.42, start = 0.04, maxLen = 5, fade = 2 },
	dvSkyBolt = { id = 9116274980, vol = 0.4, start = 0.24 },
	dvSurge = { id = 9114340009, vol = 0.3, start = 1.75, maxLen = 2.4, fade = 0.6 },
	dvThrust = { id = 9126234246, vol = 0.38, peak = 0.68 },
	dvDropBoom = { id = 1841354529, vol = 0.45, start = 0.13 },
}
local success, result = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DivineCineConfig"))
end)
local paradise_6 = success and result and result.Creatures and result.Creatures.Paradise_6
local roar = paradise_6 and paradise_6.Roar
local roarLayers = 0
if roar and roar.layers then
	for i, layer in ipairs(roar.layers) do
		bank["aRoar" .. i] = {
			id = layer.id,
			vol = (layer.vol or 0.7) * 0.85,
			speed = layer.speed or 1,
			start = layer.start,
		}
		roarLayers = i
	end
end
bank.roarN = nil
Awakening.RoarLayers = roarLayers

Awakening.Bank = bank

local list = { 0, 2, 4, 7, 9 }
local color = Color3.fromRGB(10, 8, 18)
local white = Color3.new(1, 1, 1)
local function semi(x: number): number
	return 2 ^ (x / 12)
end

local v = {
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
	reachAir = {
		Waist = Euler(-6), Neck = Euler(-12), RightShoulder = Euler(35, 0, 72), LeftShoulder = Euler(35, 0, -72), RightElbow = Euler(18), LeftElbow = Euler(18),
		RightHip = Euler(26), LeftHip = Euler(10), RightKnee = Euler(-28), LeftKnee = Euler(-18), RightAnkle = Euler(-10), LeftAnkle = Euler(-10),
	},
	landCrouch = {
		Root = Euler(-8),
		Waist = Euler(-24),
		Neck = Euler(16),
		RightShoulder = Euler(18, 0, 40),
		LeftShoulder = Euler(10, 0, -44),
		RightElbow = Euler(32),
		LeftElbow = Euler(30),
	},
	reach = {
		Root = Euler(-12),
		Waist = Euler(-36),
		Neck = Euler(-8),
		RightShoulder = Euler(60, 0, 8),
		LeftShoulder = Euler(55, 0, -8),
		RightElbow = Euler(15),
		LeftElbow = Euler(15),
	},
	brace = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-2) },
	yank = { Root = Euler(4), Waist = Euler(12), Neck = Euler(10) },
	guard = {
		Root = Euler(-4),
		Waist = Euler(-6),
		Neck = Euler(6),
		RightShoulder = Euler(46, 0, 22),
		RightElbow = Euler(72),
		LeftShoulder = Euler(22, 0, -18),
		LeftElbow = Euler(40),
	},
	awe = {
		Root = Euler(3),
		Waist = Euler(10),
		Neck = Euler(22),
		RightShoulder = Euler(40, 0, 24),
		RightElbow = Euler(70),
		LeftShoulder = Euler(-6, 0, -26),
		LeftElbow = Euler(22),
	},
	shield = {
		Root = Euler(-10),
		Waist = Euler(-20),
		Neck = Euler(-6),
		RightShoulder = Euler(40, 0, 30),
		RightElbow = Euler(80),
		LeftShoulder = Euler(118, 0, -24),
		LeftElbow = Euler(118),
	},
	ready = {
		Root = Euler(-8), Waist = Euler(-12), Neck = Euler(14), RightShoulder = Euler(110, 0, 30), RightElbow = Euler(40), LeftShoulder = Euler(30, 0, -40),
		LeftElbow = Euler(50),
		RightHip = Euler(30), LeftHip = Euler(20), RightKnee = Euler(-40), LeftKnee = Euler(-34),
	},
	cheer = {
		Root = Euler(4),
		Waist = Euler(10),
		Neck = Euler(22),
		RightShoulder = Euler(168, 0, 22),
		RightElbow = Euler(12),
		LeftShoulder = Euler(160, 0, -30),
		LeftElbow = Euler(20),
	},
	pump = {
		Root = Euler(2),
		Waist = Euler(6),
		Neck = Euler(16),
		RightShoulder = Euler(150, 0, 14),
		RightElbow = Euler(40),
		LeftShoulder = Euler(30, 0, -44),
		LeftElbow = Euler(70),
	},
	kneel = {
		Root = Euler(-14), Waist = Euler(-22), Neck = Euler(14), RightShoulder = Euler(60, 0, 26), RightElbow = Euler(80), LeftShoulder = Euler(-10, 0, -40),
		LeftElbow = Euler(24),
		RightHip = Euler(96), LeftHip = Euler(10), RightKnee = Euler(-110), LeftKnee = Euler(-100),
	},
	hero = {
		Root = Euler(2),
		Waist = Euler(6),
		Neck = Euler(16),
		RightShoulder = Euler(168, 0, 14),
		RightElbow = Euler(6),
		LeftShoulder = Euler(10, 0, -24),
		LeftElbow = Euler(26),
	},

	tug = { Root = Euler(5), Waist = Euler(10), Neck = Euler(6) },
	recoil = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-8) },
	plant = { Root = Euler(-10), Waist = Euler(-22), Neck = Euler(-6) },
	heaveAll = { Root = Euler(18), Waist = Euler(32), Neck = Euler(28) },
	startle = {
		Root = Euler(4),
		Waist = Euler(10),
		Neck = Euler(-30),
		LeftShoulder = Euler(30, 0, -50),
		LeftElbow = Euler(40),
	},
	braceLow = { Root = Euler(-10), Waist = Euler(-24), Neck = Euler(-10) },
	heave = { Root = Euler(9), Waist = Euler(22), Neck = Euler(16) },
	stareUp = { Root = Euler(2), Waist = Euler(8), Neck = Euler(26) },
	alarm = {
		Root = Euler(6),
		Waist = Euler(12),
		Neck = Euler(12),
		RightShoulder = Euler(34, 0, 62),
		RightElbow = Euler(64),
		LeftShoulder = Euler(34, 0, -62),
		LeftElbow = Euler(64),
	},
	handsUp = {
		Root = Euler(8),
		Waist = Euler(16),
		Neck = Euler(10),
		RightShoulder = Euler(158, 0, 24),
		RightElbow = Euler(52),
		LeftShoulder = Euler(158, 0, -24),
		LeftElbow = Euler(52),
	},
	run = {
		Root = Euler(-20),
		Waist = Euler(-12),
		Neck = Euler(14),
		RightShoulder = Euler(-55, 0, 14),
		RightElbow = Euler(85),
		LeftShoulder = Euler(75, 0, -14),
		LeftElbow = Euler(88),
	},
	rideLow = {
		Root = Euler(-14),
		Waist = Euler(-26),
		Neck = Euler(22),
		RightShoulder = Euler(-28, 0, 30),
		RightElbow = Euler(48),
		LeftShoulder = Euler(50, 0, -10),
		LeftElbow = Euler(30),
	},
	rideTall = {
		Root = Euler(-3),
		Waist = Euler(-6),
		Neck = Euler(6),
		RightShoulder = Euler(18, 0, 26),
		RightElbow = Euler(38),
		LeftShoulder = Euler(40, 0, -12),
		LeftElbow = Euler(25),
	},
	rideWind = {
		Root = Euler(-10),
		Waist = Euler(-16),
		Neck = Euler(8),
		RightShoulder = Euler(-40, 0, 24),
		RightElbow = Euler(70),
		LeftShoulder = Euler(40, 0, -12),
		LeftElbow = Euler(25),
	},
	rideRaise = {
		Root = Euler(5),
		Waist = Euler(10),
		Neck = Euler(8),
		RightShoulder = Euler(176, 0, 10),
		RightElbow = Euler(6),
		LeftShoulder = Euler(40, 0, -12),
		LeftElbow = Euler(25),
	},

	calm = {
		Waist = Euler(-6),
		Neck = Euler(-4),
		RightShoulder = Euler(10, 0, 12),
		LeftShoulder = Euler(10, 0, -12),
		RightElbow = Euler(22),
		LeftElbow = Euler(22),
	},
	reachOne = {
		Root = Euler(-6),
		Waist = Euler(-14),
		Neck = Euler(-4),
		RightShoulder = Euler(72, 0, 6),
		RightElbow = Euler(14),
		LeftShoulder = Euler(-8, 0, -14),
		LeftElbow = Euler(18),
	},
	withdraw = {
		Waist = Euler(-2),
		RightShoulder = Euler(30, 0, 18),
		RightElbow = Euler(100),
		LeftShoulder = Euler(8, 0, -14),
		LeftElbow = Euler(34),
	},
	wary = {
		Root = Euler(3),
		Waist = Euler(8),
		Neck = Euler(8),
		RightShoulder = Euler(16, 0, 30),
		RightElbow = Euler(46),
		LeftShoulder = Euler(10, 0, -18),
		LeftElbow = Euler(40),
	},
	shade = {
		Root = Euler(5),
		Waist = Euler(12),
		Neck = Euler(10),
		RightShoulder = Euler(-6, 0, 30),
		RightElbow = Euler(20),
		LeftShoulder = Euler(128, 0, -30),
		LeftElbow = Euler(112),
	},
}

local function blend(items, items2, alpha: number)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item:Lerp(items2[k] or identity, alpha)
	end
	for k, item in pairs(items2) do
		if not items[k] then result[k] = identity:Lerp(item, alpha) end
	end
	return result
end

local function stepFoot(vector3: Vector3, vector3_2: Vector3, value: number, dt: number)
	value = math.clamp(value, 0, 1)
	return vector3:Lerp(vector3_2, smooth(value)) + Vector3.yAxis * (dt * math.sin(math.pi * value))
end

local function isLite()
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local savedQualityLevel = 10
	pcall(function()
		savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return v or savedQualityLevel > 0 and savedQualityLevel <= 4
end

local function overshoot(value: number, p: number)
	value = math.clamp(value, 0, 1)
	local v = p * 1.70158
	local v2 = value - 1
	return (v + 1) * v2 * v2 * v2 + 1 + v * v2 * v2
end

local function rainbow(x: number): Color3
	return Color3.fromHSV(x * 0.35 % 1, 0.55, 1)
end

function Awakening.Prewarm()
	pcall(DivineEgg.Prebuild, AwakeningConfig.Layout.EggHeight)
end

function Awakening.new(p)
	local common = Common.new(p)
	setmetatable(common, Awakening)
	local success, result = pcall(function() common:_build() end)
	if not success then
		warn("[HatchCine.Awakening] scene could not be built, using the plain reveal:", result)
		common.failedBuild = true
	end
	return common
end

function Awakening:_pickDir(fwd: Vector3, right: Vector3, distance: number)
	local exclude = { self.ctx.folder }
	for _, childName in ipairs({ "Effects", "Projectiles" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(exclude, child) end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(exclude, player.Character) end
	end
	self.exclude = exclude
	local dir, maxSum = fwd, -1
	for i, v in ipairs({ fwd, -right, right, -fwd }) do
		local sum = 0
		for _, v2 in ipairs({ 0.6, 1, 1.5, 1.9 }) do
			local vector = self.ctx.G + v * distance * v2
			local ground_ = AwakeningFx.Ground_(Vector3.new(vector.X, self.gy, vector.Z), exclude, 160)
			if ground_ and math.abs(ground_.Y - self.gy) < 70 then sum += 1 end
		end
		sum -= (i - 1) * 0.1
		if sum > maxSum then
			dir = v
			maxSum = sum
		end
	end
	return dir
end

function Awakening:_build()
	local ctx = self.ctx
	local hatch = ctx.hatch
	local mutation = hatch.Mutation
	self.m = mutation
	self.T = AwakeningConfig.Timeline(mutation)
	self.odds = AwakeningConfig.Odds(mutation, hatch)
	self.lite = isLite()
	self.reduced = ctx.cam and ctx.cam.reduced == true
	self.rng = Random.new()
	local layout = AwakeningConfig.Layout

	self:_pickDir(ctx.fwd, ctx.right, layout.Distance)

	local faceIn = self.faceIn
	self.dir = faceIn
	self.sideR = faceIn:Cross(Vector3.yAxis).Unit
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	self.Pg = vector3 - faceIn * 1.3 - self.sideR * 0.4
	self.Ps = self.Pg - faceIn * 8 + self.sideR * 6
	self.Pb = self.Pg - faceIn * 1.7
	self.Pp = self.Pb - faceIn * 1.5 + ctx.fwd * 0.2
	self.turnSign = if (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(90)) * faceIn):Dot(-ctx.fwd) >= 0 then 1 else -1
	local _, v, v2 = AwakeningFx.Ground_(Vector3.new(vector3.X, self.gy + 40, vector3.Z), self.exclude, 200)
	self.C = vector3

	self.sigma = 1
	self.front = -ctx.fwd
	self.laneR = self.front:Cross(Vector3.yAxis).Unit
	local groundMat = v or Enum.Material.Plastic
	local groundCol = v2 or Color3.fromRGB(170, 150, 130)
	self.groundMat = groundMat
	self.groundCol = groundCol

	self.bank = bank
	if ctx.sfx and ctx.sfx.Extend then ctx.sfx:Extend(bank) end
	if ctx.sfx then ctx.sfx.remap = nil end
	local awakeningMix = Instance.new("SoundGroup")
	awakeningMix.Name = "AwakeningMix"
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.LowGain, equalizerSoundEffect.MidGain, equalizerSoundEffect.HighGain = -1, 1.5, 1
	equalizerSoundEffect.Priority = 10
	equalizerSoundEffect.Parent = awakeningMix
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = -3
	compressorSoundEffect.Ratio = 2
	compressorSoundEffect.Attack = 0.004
	compressorSoundEffect.Release = 0.2
	compressorSoundEffect.GainMakeup = 0
	compressorSoundEffect.Priority = 1
	compressorSoundEffect.Parent = awakeningMix
	awakeningMix.Volume = 1
	awakeningMix.Parent = SoundService
	self.group = awakeningMix
	equalizerSoundEffect.Enabled, compressorSoundEffect.Enabled = false, false

	local cframe = CFrame.lookAt(self.C, self.C - faceIn)
	self.creature = AwakeningFx.Creature.new(hatch, cframe, ctx.folder)
	assert(self.creature, "no creature model for " .. tostring(hatch.Model))
	self.egg = DivineEgg.new(ctx.folder, layout.EggHeight, { lite = self.lite })
	self.egg:PrepareCracks(Vector3.zAxis)
	self.eggRest = self.C + Vector3.yAxis * (self.egg.h * 0.36)
	self.sky = AwakeningFx.Sky.new(ctx.folder, self.C, {
		palette = Palette, lite = self.lite, reduced = self.reduced, riftHeight = layout.RiftHeight, axis = self.sideR, fwd = faceIn,
		clearAir = AwakeningConfig.ClearAir,
	})
	self.bolts = AwakeningFx.Bolts.new(ctx.folder, Palette, self.lite)
	self.ground = AwakeningFx.Ground.new(ctx.folder, self.C, Palette, {
		lite = self.lite,
		material = self.groundMat,
		color = self.groundCol,
	})
	self.layout = RewardCard.Layout()
	self.ui = AwakeningUI.new(ctx.gui, self.layout.ui, {})

	self.frame = AwakeningFx.ImpactFrame.new(ctx.folder, { ctx.actor and ctx.actor.model or nil })
	self.orbit = AwakeningFx.Orbit.new(ctx.folder, {
		{
			tilt = CFrame.Angles(math.rad(18), 0, math.rad(8)),
			speed = 0.9,
			color = Color3.fromRGB(255, 214, 80),
			n = if self.lite then 24 else 40,
			k = 1,
		},
		{
			tilt = CFrame.Angles(math.rad(-14), math.rad(40), math.rad(-20)),
			speed = -0.7,
			color = Color3.fromRGB(255, 120, 230),
			n = if self.lite then 20 else 34,
			k = 0.86,
		},
		{
			tilt = CFrame.Angles(math.rad(4), math.rad(80), math.rad(26)),
			speed = 0.55,
			color = Color3.fromRGB(110, 230, 255),
			n = if self.lite then 18 else 30,
			k = 1.12,
		},
	})
	local visual = AwakeningConfig.Visuals[mutation.Visual] or {}
	self.sunburst = AwakeningFx.Sunburst.new(ctx.folder, visual.Colors or { Palette.Gold, Palette.Pink, Palette.Cyan })

	self.tipPart = DivineFx.part(ctx.folder, {
		Name = "AwkTip",
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.Neon,
		Color = Palette.Hot,
		Transparency = 1,
	})
	self.tipPart.Size = Vector3.new(0.6, 0.6, 0.6)
	self.tipLight = Instance.new("PointLight")
	self.tipLight.Color, self.tipLight.Range, self.tipLight.Brightness, self.tipLight.Shadows = Palette.Gold, 14, 0, false
	self.tipLight.Parent = self.tipPart

	self.trailHost = DivineFx.part(ctx.folder, {
		Name = "AwkEggTrail",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
	})
	self.trailE = DivineFx.emitter(self.trailHost, {
		Texture = DivineFx.SMOKE, Color = ColorSequence.new(Palette.Hot, Palette.Gold), LightEmission = 1, LightInfluence = 0,
		Size = DivineFx.nseq({ 0, 10, 1, 26 }), Transparency = DivineFx.nseq({ 0, 0.2, 1, 1 }), Lifetime = NumberRange.new(0.5, 0.8),
		Speed = NumberRange.new(2, 6), Rotation = NumberRange.new(0, 360), Shape = Enum.ParticleEmitterShape.Sphere,
	})

	local attachment = Instance.new("Attachment")
	attachment.Parent = self.trailHost
	local attachment2 = Instance.new("Attachment")
	attachment2.Parent = self.trailHost
	self.tailA1 = attachment2
	self.tails = {}
	for _, v3 in ipairs({ { w = 1.15, c = Palette.Gold }, { w = 0.45, c = Palette.Hot } }) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.Segments = 16
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new(Palette.Hot, v3.c)
		beam.Transparency = DivineFx.nseq({ 0, 0.05, 0.5, 0.45, 1, 1 })
		beam.Width0, beam.Width1 = self.egg.w * v3.w, self.egg.w * v3.w * 0.15
		beam.Enabled = false
		beam.Parent = self.trailHost
		table.insert(self.tails, beam)
	end
	self.heatShell = DivineFx.part(ctx.folder, {
		Name = "AwkHeat",
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.Neon,
		Color = Palette.Gold,
		Transparency = 1,
	})
	self.heatShell.Size = Vector3.one * self.egg.w * 1.3

	self.sparkE = DivineFx.emitter(self.trailHost, {
		Texture = DivineFx.SPARK, Color = ColorSequence.new(Palette.Hot, Palette.Gold), LightEmission = 1, LightInfluence = 0,
		Size = DivineFx.nseq({ 0, 2.6, 1, 0 }), Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(10, 30), SpreadAngle = Vector2.new(180, 180),
	})

	self.hatchBeam = DivineFx.part(ctx.folder, {
		Name = "AwkHatchBeam",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self.C),
	})

	local attachment3 = Instance.new("Attachment")
	attachment3.Parent = self.hatchBeam
	local attachment4 = Instance.new("Attachment")
	attachment4.Position = Vector3.new(0, 700, 0)
	attachment4.Parent = self.hatchBeam
	self.hbeams = {}
	for _, v3 in ipairs({ { w = 80, c = Palette.Gold, soft = true }, { w = 26, c = Palette.Hot, soft = true } }) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment3
		beam.Attachment1 = attachment4
		beam.FaceCamera = true
		beam.Segments = 16
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new(v3.c)
		beam.Enabled = false
		beam.Texture, beam.TextureMode, beam.TextureLength = AwakeningFx.SHAFT, Enum.TextureMode.Stretch, 1
		beam.Width0, beam.Width1 = v3.w, v3.w * 0.5
		beam.Parent = self.hatchBeam
		table.insert(self.hbeams, { beam = beam, w = v3.w })
	end

	self.chargeHost = DivineFx.part(ctx.folder, {
		Name = "AwkCharge",
		Transparency = 1,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(4, 4, 4),
	})
	self.chargeE = DivineFx.emitter(self.chargeHost, {
		Texture = DivineFx.SPARK, Color = ColorSequence.new(Palette.Hot), LightEmission = 1, LightInfluence = 0, Brightness = 3,
		Size = DivineFx.nseq({ 0, 0, 0.3, 4, 1, 0 }), Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(20, 40),
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
	})

	self.pourHost = DivineFx.part(ctx.folder, { Name = "AwkPour", Transparency = 1, Shape = Enum.PartType.Ball })
	self.pourHost.Size = Vector3.new(600, 600, 600)
	self.pourLife = 0.9
	self.pourE = DivineFx.emitter(self.pourHost, {
		Texture = DivineFx.SPARK,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 230)), ColorSequenceKeypoint.new(
				0.5,
				Color3.fromRGB(130, 230, 255)
			),
			ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
		}),
		LightEmission = 1, LightInfluence = 0, Brightness = 4, Size = DivineFx.nseq({ 0, 6, 0.7, 10, 1, 3 }), Transparency = DivineFx.nseq({
			0, 1, 0.15, 0, 1, 0,
		}),
		Lifetime = NumberRange.new(self.pourLife), Speed = NumberRange.new(300 / self.pourLife),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.4),
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
	})
	self.novaHost = DivineFx.part(ctx.folder, { Name = "AwkNova", Transparency = 1, Size = Vector3.new(6, 6, 6) })
	self.novaE = DivineFx.emitter(self.novaHost, {
		Texture = DivineFx.SPARK,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(
				0.35,
				Color3.fromRGB(255, 220, 90)
			),
			ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 120, 230)), ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 220, 255)),
		}),
		LightEmission = 1, LightInfluence = 0, Brightness = 5,
		Size = DivineFx.nseq({ 0, 14, 1, 0 }), Transparency = DivineFx.nseq({ 0, 0, 0.7, 0.2, 1, 1 }),
		Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(260, 900), Drag = 2.2,
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
	})

	self.heart = DivineFx.part(ctx.folder, { Name = "AwkHeart", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	self.heartLight = Instance.new("PointLight")
	self.heartLight.Color, self.heartLight.Brightness, self.heartLight.Range, self.heartLight.Shadows = Palette.Cyan, 0, 60, false
	self.heartLight.Parent = self.heart
	self.highlight = Instance.new("Highlight")
	self.highlight.Name = "AwkWash"
	self.highlight.Adornee = self.creature.model
	self.highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	self.highlight.FillColor, self.highlight.OutlineColor = Palette.Hot, Palette.Hot
	self.highlight.FillTransparency, self.highlight.OutlineTransparency = 1, 1
	self.highlight.Parent = ctx.folder

	if ctx.spear and ctx.spear.StartIdleVfx then pcall(ctx.spear.StartIdleVfx, ctx.spear) end
	self:_buildStage()
	self.flash = 0
	self.studio = game:GetService("RunService"):IsStudio()
	self.shotSign = {}
	self.tauLast = 0
end

function Awakening:_sfx(key: string, options)
	if not self.bank or not self.bank[key] then return nil end
	options = options or {}
	local entry = self.bank[key]
	local start = options.start or entry.start
	if options.lead and entry.peak then start = math.max(0, entry.peak - options.lead) end
	local result = self.ctx.sfx:Play(key, {
		vol = options.vol,
		speed = options.speed,
		start = start,
		loop = options.loop,
		maxLen = options.maxLen,
	})
	if result and self.group then result.SoundGroup = self.group end
	return result
end

function Awakening:_note(p: number, value: number?, _: boolean?)
	return self:_sfx("aChime", { speed = semi(p), vol = (value or 0.4) * 3 })
end
function Awakening:_chord(p: number, value: number, _: number?)
	return self:_note(p, value)
end
function Awakening:_startPad()
	if self.padSnd or self.dead then return end
	self.padSnd = self:_sfx("aPad", { loop = true, vol = 1 })
end

function Awakening:_scaleOf(key: number)
	if key <= 0 then return 1 end
	local entry = self.T.Stage[key]
	return entry and MutationConfig.GetSize(entry.id).Scale or 1
end

function Awakening:_tau(p: number)
	local sum = 0
	for _, hitStop in ipairs(self.T.HitStops) do
		local sum2 = hitStop.at + sum
		if sum2 > p then
			break
		end
		if p < sum2 + hitStop.dur then return hitStop.at, hitStop end
		sum += hitStop.dur
	end
	return p - sum, nil
end

function Awakening:_holdSpear(vector3: Vector3, p: number)
	local actor = self.ctx.actor
	local spear = self.ctx.spear
	if not actor or not spear or not spear.model then return end
	local tipAxis = spear.tipAxis or Vector3.zAxis
	local cross = tipAxis:Cross(Vector3.yAxis)
	if cross.Magnitude < 0.1 then cross = tipAxis:Cross(Vector3.xAxis) end
	local position = actor:GripPoint("Right")
	local cframe = CFrame.new(position) * DivineFx.align(tipAxis, vector3.Unit, cross.Unit, self.sideR)
	if self.freeCF and p < 1 then cframe = self.freeCF:Lerp(cframe, smooth(p)) end
	spear:SetHandle(cframe)
	self.tip = cframe.Position + vector3.Unit * ((spear.length or 4) * 0.55)
end

function Awakening:_stuckSpear(p: number, degrees: number, p2: number, p3: number)
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local cross = Vector3.yAxis:Cross(self.away)
	local unit = Vector3.yAxis:Cross(cross).Unit
	local product = Vector3.new(math.sin(p2 * 63), math.sin(p2 * 51) * 0.4, math.cos(p2 * 57)) * p3
	local sum = math.rad(degrees) + p3 * 1.4 * math.sin(p2 * 58)
	local cframe = CFrame.new(vector3)
		* CFrame.fromAxisAngle(cross, sum)
		* CFrame.fromAxisAngle(unit, p3 * 1.1 * math.cos(p2 * 47))
		* CFrame.new(-vector3)
	return cframe * (self.H0 + self.outAxis * p + product)
end

function Awakening:_actor(p: number, p2: number)
	local ctx, t = self.ctx, self.T
	local actor, spear, sfx = ctx.actor, ctx.spear, ctx.sfx
	if self.crushed then return end
	if not actor then
		if spear then spear:SetHandle(self.spearNow or self.H0) end
		return
	end
	if p < t.JumpStart then return end
	if actor.hidden then actor:Show() end
	local dir, sideR = self.dir, self.sideR
	local position = self.H0.Position + self.gripOff
	local _ = -dir * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local _ = -dir * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	if not self.spearNow then local _h0 = self.H0 end
	local handle

	if p < t.Land then
		self:_once("jump", true, function() sfx:Play("jump") end)
		self:_once("cloth1", p >= t.JumpStart + 0.3, function() sfx:Play("cloth") end)
		local alpha = seg(p, t.JumpStart, t.Land)
		local position2 = self:_rootAt(self.Pg, dir, 0).Position
		local vector3_2 = Vector3.new(self.Ps.X, position2.Y + 5, self.Ps.Z)
		local position3 = vector3_2:Lerp(position2, alpha) + Vector3.yAxis * (19.2 * alpha * (1 - alpha))
		actor:SetPose(
			CFrame.lookAt(position3, position3 + dir) * CFrame.Angles(math.rad(-10 * (1 - alpha)), 0, 0),
			blend(v.tuck, v.reachAir, smooth((alpha - 0.4) / 0.55))
		)
		self:_look(position, 0.4 + 0.6 * smooth(alpha), p2)
		handle = self.H0
	elseif p < t.Realize then
		local pg = self.Pg
		local _calm = v.calm
		local currentPosition = position
		local v2 = 0
		local stance, v3 = self:_stance(self.Pg, dir, 1.5, 0.45)
		local eggPos = self.eggPos or self.sky.riftAt
		local result, v4

		if p < t.Reach then
			local seg2 = seg(p, t.Land, t.Reach)
			self:_once("land", true, function()
				sfx:Play("land")
				sfx:Play("landThud", { vol = 0.3 })
				self:_dustAt(self.Pg, 14, 1.6)
				self:_ringAt(self.Pg, 6)
				ctx.cam:Shake(0.1, 0.25)
			end)
			result = blend(v.landCrouch, v.calm, smooth(seg2))
			v4 = lerp(0.95, 0.2, smooth(seg2))
			self:_once("cloth2", seg2 > 0.4, function() sfx:Play("cloth", { vol = 0.35 }) end)
		elseif p < t.Rumble then
			local seg2 = seg(p, t.Reach, t.Rumble)
			result = blend(v.calm, v.reachOne, smooth(seg2))
			v4 = 0.2 + 0.25 * smooth(seg2)
			v2 = 0.85 * smooth(seg2)
		elseif p < t.Glance then
			local seg2 = seg(p, t.Rumble, t.Glance)
			local product = math.exp(-seg2 * 6) * math.sin(seg2 * 30)
			result = blend(v.reachOne, v.withdraw, smooth(math.min(1, seg2 * 1.6)))
			result.Root = (result.Root or identity) * Euler(product * 2.5)
			v4 = 0.45 - 0.2 * smooth(seg2)
			v2 = 0.85 * (1 - smooth(math.min(1, seg2 * 2)))
			currentPosition = vector3 + Vector3.new(0, 0.2, 0)
			self:_once("rumble", true, function()
				sfx:Play("clunk", { vol = 0.2, speed = 0.7 })
				self.groundSnd = self:_sfx("dvGround", { loop = true, vol = 0 })
				if self.groundSnd then sfx:Ramp(self.groundSnd, bank.dvGround.vol, 0.5) end
				self.windSnd = self:_sfx("dvStormWind", { loop = true, vol = 0 })
				if self.windSnd then sfx:Ramp(self.windSnd, bank.dvStormWind.vol, 2.5) end
				self:_dustAt(vector3, 6, 0.8)
				ctx.cam:Shake(0.05, 1.1)
			end)
		elseif p < t.LookUp then
			local seg2 = seg(p, t.Glance, t.LookUp)
			result = blend(v.withdraw, v.wary, smooth(math.min(1, seg2 * 2)))
			v4 = 0.25
			currentPosition = pg + Vector3.new(0, 4, 0) + dir * 10 + sideR * (math.sin(seg2 * math.pi * 2) * 16)
		elseif p < t.StepBack then
			local seg2 = seg(p, t.LookUp, t.StepBack)
			result = blend(v.wary, v.awe, smooth(seg2))
			v4 = 0.2
			currentPosition = eggPos
		else
			local smoothed = smooth(seg(p, t.StepBack, t.StepBack + 0.5))
			pg = self.Pg:Lerp(self.Pb, smoothed)
			result = blend(v.awe, v.shade, smooth(seg(p, t.StepBack, t.StepBack + 0.6)))
			v4 = 0.2
			currentPosition = eggPos
			local stance2, v5 = self:_stance(self.Pb, dir, 1.5, 0.45)
			stance = stepFoot(stance, stance2, seg(p, t.StepBack, t.StepBack + 0.3), 0.4)
			v3 = stepFoot(v3, v5, seg(p, t.StepBack + 0.2, t.StepBack + 0.5), 0.4)
			self:_once("stepBack", true, function() sfx:Play("step", { vol = 0.3 }) end)
		end
		local v5 = math.sin(p * 4.2) * 0.02
		actor:SetPose(self:_rootAt(pg, dir, v4 + v5), result)
		self:_look(currentPosition, 1, p2)
		if v2 > 0.01 then
			actor:ArmIK("Right", position - dir * 0.35, -dir * 0.3 + sideR * 0.8 - Vector3.new(0, 0.4, 0), v2)
		end
		self:_feet(stance, v3, dir, 1)
		handle = self.H0
	else
		local smoothed = smooth(seg(p, t.Realize, t.Realize + 0.2))
		local seg2 = seg(p, t.Realize + 0.12, t.HandsUp)
		local smoothed2 = smooth(seg(p, t.HandsUp, t.HandsUp + 0.22))
		local smoothed3 = smooth(seg(p, t.TurnRun, t.Impact))
		local result = blend(v.shade, v.alarm, smoothed)
		if seg2 > 0 and smoothed2 < 1 then
			local v2 = math.sin(math.pi * seg2) * 34
			result.RightShoulder = (result.RightShoulder or identity) * Euler(v2 * math.sin(p * 19), 0, 0)
			result.LeftShoulder = (result.LeftShoulder or identity) * Euler(-v2 * math.sin(p * 19), 0, 0)
		end
		result = blend(result, v.handsUp, smoothed2)
		result = blend(result, v.run, smoothed3)
		local lerped = self.Pb:Lerp(self.Pp, smooth(seg2))
		local unit = (CFrame.fromAxisAngle(Vector3.yAxis, self.turnSign * math.rad(115) * smoothed3) * dir).Unit
		lerped += unit * (0.9 * smoothed3)
		local product = Vector3.new(math.sin(p * 57), 0, math.cos(p * 49))
			* (0.012 + 0.03 * smoothed2 * (1 - smoothed3))
		local sum = 0.15 + 0.3 * smoothed * (1 - smoothed2) + 0.5 * smoothed2 + 0.2 * smoothed3
		actor:SetPose(self:_rootAt(lerped, unit, sum) + product, result)
		self:_look(self.eggPos or self.sky.riftAt, 1, p2)
		local stance, v2 = self:_stance(self.Pb, dir, 1.5, 0.45)
		local stance2, v3 = self:_stance(self.Pp, dir, 1.9, 0.5)
		local v4 = stance:Lerp(stance2, smooth(seg2))
		local result2 = stepFoot(v2, v3, seg2, 0.45)
		if smoothed3 > 0 then
			local stance3, v5 = self:_stance(lerped, unit, 1.5, 0.7)
			v4 = stepFoot(stance2, stance3, smoothed3 * 1.6, 0.5)
			result2 = stepFoot(v3, v5, smoothed3 * 1.6 - 0.5, 0.4)
		end
		self:_feet(v4, result2, unit, 1)
		self:_once("gasp", t.Realize <= p, function()
			sfx:Play("cloth", { vol = 0.3 })
			sfx:Play("clunk", { vol = 0.25, speed = 1.2 })
			ctx.cam:Shake(0.03, 0.25)
		end)
		self:_once("panicStep", seg2 > 0.55, function()
			sfx:Play("step", { vol = 0.3 })
			self:_dustAt(self.Pp, 5, 0.9)
		end)
		self:_once("runStep", smoothed3 > 0.45, function() sfx:Play("step", { vol = 0.34 }) end)
		handle = self.spearNow or self.H0

		local egg = self.egg
		local y = (self.eggPos or self.eggRest).Y - (if egg then egg.h / 2 else 13)
		local v5 = if actor.cf and actor.cf.Head then actor.cf.Head.Position.Y + 0.6 else self.gy + 5
		if y <= v5 - 1.2 or p >= t.Impact - 0.02 then
			self:_crush()
			return
		end
	end

	local minValue = math.huge
	for _, v2 in ipairs({ "Left", "Right" }) do
		local entry = actor.cf[v2 .. "Foot"]
		local part = actor.parts[v2 .. "Foot"]
		if not entry or not part then
			continue
		end
		local halfSize = part.Size / 2
		local v3 = math.huge
		for _, v4 in ipairs({ -1, 1 }) do
			for _, v5 in ipairs({ -1, 1 }) do
				v3 = math.min(
					v3,
					(entry * Vector3.new(halfSize.X * v4, -halfSize.Y, halfSize.Z * v5)).Y,
					(entry * Vector3.new(halfSize.X * v4, halfSize.Y, halfSize.Z * v5)).Y
				)
			end
		end
		minValue = math.min(minValue, v3 - self:_groundY(entry.Position))
	end

	if minValue < 0 and minValue > -4 then actor:Lift(-minValue) end

	actor:Commit()
	if spear then spear:SetHandle(handle) end
end

function Awakening:_crush()
	if self.crushed then return end
	self.crushed = true
	local actor = self.ctx.actor
	local spear = self.ctx.spear
	if actor then pcall(function() actor:Hide() end) end
	if spear then pcall(function() spear:SetVisible(false) end) end
end

function Awakening:_energy(_: number)
	if self.tipOn ~= false and self.tipPart then
		self.tipOn = false
		self.tipPart.Transparency, self.tipLight.Brightness, self.chargeE.Rate = 1, 0, 0
	end
end

function Awakening:_opening(now: number, p: number)
	local t, egg, ctx = self.T, self.egg, self.ctx
	if not egg then return end
	local sfx = ctx.sfx
	local riftAt = self.sky.riftAt

	self:_once("glint", t.EggShow <= now, function()
		self:_sfx("aEggShow")
		egg:SetVisible(true)
		egg:SetGlow(4)
	end)
	self:_once(
		"fallRise",
		now >= t.FallStart and now < t.Impact,
		function() self:_sfx("dvFallRise", { lead = t.Impact - now }) end
	)
	if now < t.Impact then
		local seg2 = seg(now, t.FallStart, t.Impact)
		local alpha = seg2 ^ 2.4
		local eggPos = riftAt:Lerp(self.eggRest + Vector3.yAxis * (egg.h * 0.1), alpha)
		if now < t.FallStart then eggPos = riftAt + Vector3.yAxis * (math.sin(now * 6) * 0.6) end
		self.eggPos = eggPos
		egg:Place(
			CFrame.new(eggPos)
				* CFrame.Angles(math.sin(now * 3) * math.rad(8), now * 1.6, math.cos(now * 2.3) * math.rad(6))
		)
		egg:SetGlow(4 + 6 * seg2)
		self.trailHost.CFrame = CFrame.new(eggPos)
		local enabled = t.FallStart <= now
		local v = if enabled then 2.4 * seg2 ^ 1.4 else 0
		self.tailA1.WorldPosition = eggPos + Vector3.yAxis * (egg.h * 0.5 + 30 + 260 * v)
		for _, tail in ipairs(self.tails) do
			tail.Enabled = enabled
		end
		self.heatShell.CFrame = CFrame.new(eggPos)
		self.heatShell.Transparency = if t.EggShow <= now then 0.82 - 0.3 * seg2 else 1
		self.trailE.Rate = if enabled then (self.lite and 30 or 60) * (0.3 + seg2) else 0
		self.sparkE.Rate = if enabled then 40 * seg2 else 0
	else
		self.trailE.Rate, self.sparkE.Rate = 0, 0
		self:_once("impact", true, function()
			for _, tail in ipairs(self.tails) do
				tail.Enabled = false
			end
			self.heatShell.Transparency = 1
			self:_crush()

			self:_sfx("dvImpactSlam")
			self:_sfx("dvImpactDeep")
			self:_sfx("dvImpactLow")
			self:_sfx("dvImpactSub")
			self:_sfx("dvImpactRumble")
			task.delay(0.3, function()
				if not self.dead and not self.skipped then
					self:_sfx("dvDebris")
					sfx:Play("debrisRoll", { vol = 0.5 })
				end
			end)
			if self.groundSnd then
				sfx:Fade(self.groundSnd, 0.6)
				self.groundSnd = nil
			end
			if self.windSnd then sfx:Ramp(self.windSnd, bank.dvStormWind.vol * 0.45, 1.2) end
			self.eggPos = self.eggRest
			egg:Place(CFrame.new(self.eggRest) * CFrame.Angles(0, now * 1.6, math.rad(4)))
			egg:SetGlow(6)
			self.ground:Hit(now, egg.w * 1.1, 3, Palette.Gold)
			ctx.cam:Shake(0.2, 0.55)
			self.flash = math.max(self.flash, 0.7)
			DivineFx.flash(ctx.gui, Palette.Hot, if self.reduced then 0.12 else 0.45, 0.35)
			self:_dustAt(self.eggRest, 26, 7)
		end)
		self:_once("occ", now >= t.Impact + 0.5, function() self:_buildOccluders() end)

		self:_once("luck", t.LuckChip <= now, function()
			self.ui:LuckChip(self.odds.luck)
			self:_note(7, 0.35)
		end)
		if now < t.Hatch then
			for i, beat in ipairs(t.Beats) do
				self:_once("beat" .. i, beat <= now, function()
					self:_sfx("aShell" .. i)
					egg:CrackStage(i, Workspace.CurrentCamera.CFrame.Position - self.eggRest)
					egg:Pulse(0.6 + 0.2 * i)
					egg:SetGlow(6 + 3 * i)
					self.ground:Ring(
						now,
						CFrame.new(self.C + Vector3.new(0, 0.6, 0)),
						egg.w * 0.6,
						egg.w * (2 + i),
						0.7,
						1.2,
						0.3,
						0.7,
						Palette.Gold
					)
					ctx.cam:Shake(0.03 + 0.02 * i, 0.25)
				end)
			end
			self:_once("inhale", now >= t.Hatch - 0.6, function()
				sfx:Play("charge", { vol = 0.5, speed = 1.1 })
			end)
			local seg2 = seg(now, t.Hatch - 0.28, t.Hatch)
			egg:Place(
				CFrame.new(self.eggRest + Vector3.new(math.sin(now * 70), 0, math.cos(now * 63)) * 0.25 * seg2)
					* CFrame.Angles(0, now * 0.2, math.rad(4))
			)
		end
	end
	egg:Step(now, p)

	if t.Hatch <= now then
		self:_once("hatch", true, function()
			pcall(egg.Break, egg, now, nil)

			self:_sfx("dvHatchBoom")
			self:_sfx("dvHatchGong")
			self:_sfx("aShell3", { vol = 1 })
			if self.windSnd then
				sfx:Fade(self.windSnd, 1.2)
				self.windSnd = nil
			end
			self.flash = math.max(self.flash, 0.9)
			DivineFx.flash(ctx.gui, Palette.Hot, if self.reduced then 0.2 else 0.6, 0.45)
			ctx.cam:Shake(0.1, 0.35)
			self.ground:Hit(now, self.creature.r0 * 0.8, 2, Palette.Gold)
			self.creature.model:PivotTo(self.feet2)
			self.creature:Show()
			self.creature:Play("Hatch", 0, 0.1)
		end)

		self:_once("hatchClipEnd", now >= t.Hatch + 3.3, function()
			self.creature:Stop("Hatch", 0.45)
		end)
		egg:StepShards(p, self.C.Y)
		local remaining = 1 - smooth(seg(now, t.Hatch + 0.15, t.Hatch + 1.3))
		for _, hbeam in ipairs(self.hbeams) do
			hbeam.beam.Enabled = remaining > 0.01
			if remaining > 0.01 then
				hbeam.beam.Width0, hbeam.beam.Width1 = hbeam.w * (0.4 + 0.6 * remaining), hbeam.w * 0.5 * remaining
				hbeam.beam.Transparency = DivineFx.nseq({ 0, 1 - 0.8 * remaining, 0.7, 1 - 0.45 * remaining, 1, 1 })
			end
		end
	end
end

function Awakening:_seatCF(): CFrame
	local creature = self.creature
	local model = creature.model
	if self.crown == nil then
		self.crown = model:FindFirstChild("mane_C", true) or model:FindFirstChild("head", true) or false
		self.eyeRef = model:FindFirstChild("EyeGlow_Light", true) or false
		self.gripAtt = false
	end
	local v = 28
	if self.studio and Players.LocalPlayer then
		local debugAwkSeatLift = Players.LocalPlayer:GetAttribute("DebugAwkSeatLift")
		if type(debugAwkSeatLift) == "number" then v = debugAwkSeatLift end
	end
	local function wpos(bone)
		if bone:IsA("Bone") then return bone.TransformedWorldCFrame.Position end
		return bone.WorldPosition
	end
	local position = (if self.crown then wpos(self.crown) else creature:Head()) + Vector3.yAxis * v
	local v2 = (if self.eyeRef then wpos(self.eyeRef) else position + self.front * 10) - position
	v2 = Vector3.new(v2.X, 0, v2.Z)
	if v2.Magnitude < 1 then v2 = self.front end
	return CFrame.lookAt(position, position + v2.Unit)
end

function Awakening:_riderActor()
	if self.bigRider ~= nil then
		if self.bigRider then return self.bigRider.A, self.bigRider.S, self.bigRider.k end
		return self.ctx.actor, self.ctx.spear, 1
	end
	self.bigRider = false
	local ctx = self.ctx
	local scaled = self:_scaleOf(#self.T.Stage)
	local success, result = pcall(function()
		local character = Players.LocalPlayer and Players.LocalPlayer.Character
		assert(character, "no character")
		local archivable = character.Archivable
		character.Archivable = true
		local characterClone = character:Clone()
		character.Archivable = archivable
		characterClone:ScaleTo(characterClone:GetScale() * scaled)
		local avatarActor, err = AvatarActor.new(characterClone, ctx.folder)
		characterClone:Destroy()
		assert(avatarActor, err)
		avatarActor.model.Name = "HatchCineRider"
		local v
		if ctx.spear and ctx.spear.model then
			local CineSpear = require(script.Parent:WaitForChild("CineSpear"))
			local cineSpear = CineSpear.new(
				ctx.spear.model,
				ctx.spear.model:GetPivot().Position - Vector3.new(0, 10, 0),
				ctx.folder
			)
			if cineSpear then
				cineSpear.model:ScaleTo(cineSpear.model:GetScale() * scaled)
				cineSpear.model.Name = "HatchCineRiderSpear"
				cineSpear.handleOff = cineSpear.handle.CFrame:ToObjectSpace(cineSpear.model:GetPivot())
				cineSpear.length = (cineSpear.length or 4) * scaled
				cineSpear.tipAxis = ctx.spear.tipAxis
				cineSpear:SetVisible(false)
				v = cineSpear
			end
		end
		self.bigRider = { A = avatarActor, S = v, k = scaled }
	end)
	if not success then
		warn("[HatchCine.Awakening] big rider failed (the normal-size rider rides):", result)
	end
	if self.bigRider then return self.bigRider.A, self.bigRider.S, self.bigRider.k end
	return ctx.actor, ctx.spear, 1
end

function Awakening:_rider(riderLightT: number, _: number)
	local ctx, t = self.ctx, self.T
	if not ctx.actor or not t.RiderOn then return end
	if riderLightT < t.RiderOn and not self.riderForce then return end
	local riderA, v2, riderK = self:_riderActor()
	if not riderA then return end
	local cframe = self:_seatCF()
	local skipped = self.riderForce and self.skipped
	local smoothed = if skipped then 1 else smooth(seg(riderLightT, t.RiderOn + 0.15, t.RiderOn + 0.7))
	local smoothed2 = if skipped then 0 else smooth(seg(riderLightT, t.SpearRaise, t.SpearRaise + 0.18))
	local seg2 = seg(riderLightT, t.SpearRaise + 0.12, t.Drop)
	local alpha = if skipped then 1 else 1 - (1 - seg2) ^ 3
	local product = (lerp(0.8, 0.3, smoothed) + 0.2 * smoothed2 * (1 - alpha) - 0.06 * alpha) * riderK
	local result = blend(v.rideLow, v.rideTall, smoothed)
	if smoothed2 > 0 then result = blend(result, v.rideWind, smoothed2 * (1 - alpha)) end
	if alpha > 0 then result = blend(result, v.rideRaise, alpha) end
	result.Waist = (result.Waist or identity) * Euler(math.sin(riderLightT * 2.1) * 1.4)
	riderA:SetPose(cframe * CFrame.new(0, riderA.standOffset - product, 0), result)
	local lookVector = cframe.LookVector
	riderA:Look(cframe.Position + lookVector * 40 * riderK + Vector3.yAxis * (8 * alpha * riderK), 1)
	riderA:LegIK("Left", cframe * (Vector3.new(-0.95, 0, -0.45) * riderK), lookVector, 1)
	riderA:LegIK("Right", cframe * (Vector3.new(0.95, 0, 0.45) * riderK), lookVector, 1)
	local worldPosition = if self.gripAtt then self.gripAtt.WorldPosition else nil
	if worldPosition and (worldPosition - cframe.Position).Magnitude < 3.5 * riderK then
		riderA:ArmIK("Left", worldPosition, -cframe.RightVector * 0.8 - Vector3.new(0, 0.5, 0), 1)
	end

	local lerped = Vector3.new(0.45, -0.3, -1):Lerp(Vector3.new(0.06, 1, -0.14), alpha)
	local worldVector = cframe:VectorToWorldSpace(lerped.Unit)
	local cframe2
	if v2 and v2.model then
		local tipAxis = v2.tipAxis
		local cross = tipAxis:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = tipAxis:Cross(Vector3.xAxis) end
		cframe2 = CFrame.new(riderA:GripPoint("Right"))
			* DivineFx.align(tipAxis, worldVector, cross.Unit, cframe.RightVector)
		self.spearTip = cframe2.Position + worldVector * (v2.length * 0.55)
	end
	if not self.riderShown then
		self.riderShown = true
		riderA:Show()
		if v2 then v2:SetVisible(true) end
	end
	riderA:Commit()
	if v2 and cframe2 then v2:SetHandle(cframe2) end
	self.riderA = riderA
	self.riderK = riderK
	self:_riderLight(riderLightT)
end

function Awakening:_riderLight(riderLightT: number)
	local riderA = self.riderA or self.ctx.actor
	if not riderA or not riderA.model or not self.riderShown then return end
	if not self.riderKey then
		local upperTorso = riderA.parts and (riderA.parts.UpperTorso or riderA.parts.Torso)
		if upperTorso then
			local awkRiderKey = Instance.new("PointLight")
			awkRiderKey.Name = "AwkRiderKey"
			local color = Color3.fromRGB(255, 242, 224)
			local range = math.min(60, 12 * (self.riderK or 1))
			awkRiderKey.Color = color
			awkRiderKey.Range = range
			awkRiderKey.Brightness = 0
			awkRiderKey.Shadows = false
			awkRiderKey.Parent = upperTorso
			self.riderKey = awkRiderKey
		end
		local awkRiderOutline = Instance.new("Highlight")
		awkRiderOutline.Name = "AwkRiderOutline"
		awkRiderOutline.FillTransparency = 1
		awkRiderOutline.OutlineColor = Color3.fromRGB(34, 24, 12)
		awkRiderOutline.OutlineTransparency = 1
		awkRiderOutline.DepthMode = Enum.HighlightDepthMode.Occluded
		awkRiderOutline.Parent = riderA.model
		self.riderOutline = awkRiderOutline
		self.riderLightT = riderLightT
	end
	local smoothed
	if self.skipped then
		smoothed = 1
	else
		smoothed = smooth(seg(riderLightT, self.riderLightT or riderLightT, (self.riderLightT or riderLightT) + 0.8))
	end
	if self.riderKey then self.riderKey.Brightness = 2.4 * smoothed end
	if self.riderOutline then self.riderOutline.OutlineTransparency = 1 - 0.5 * smoothed end
end

function Awakening:_drop(roarT: number)
	local ctx, creature = self.ctx, self.creature

	self:_sfx("dvDropBoom")
	self:_sfx("aChime", { speed = semi(12), vol = 1.8 })
	local spearTip = self.spearTip or self:_seatCF().Position + Vector3.new(0, 6, 0)
	if not self.reduced then
		self.bolts:Strike(
			roarT,
			"big",
			spearTip + Vector3.new(0, 260, 0) + self.laneR * 20,
			spearTip,
			0.5,
			0.12,
			Palette.Gold
		)
		self.bolts:Strike(
			roarT + 0.03,
			"mid",
			spearTip + Vector3.new(0, 220, 0) - self.laneR * 30,
			spearTip,
			0.45,
			0.11,
			white
		)
	end
	self.ground:Ring(
		roarT,
		CFrame.new(self.C + Vector3.yAxis),
		creature:Radius() * 0.8,
		creature:Radius() * 4,
		0.8,
		4,
		0.6,
		0.85,
		Palette.Gold
	)
	ctx.cam:Shake(0.12, 0.4)
	self.punchT, self.punchA = os.clock(), 7
	self.ui:Confetti(if self.lite then 30 else 70, "top")
	self.ui:Clovers(if self.lite then 6 else 12)
	if self.stage then self.stage.flash = if self.reduced then 0.15 else 0.45 end
end

function Awakening:_pickRiderCam(cframe: CFrame, origin: Vector3): CFrame
	local vectors = {
		Vector3.new(14, 5, -11), Vector3.new(-14, 5, -11), Vector3.new(17, 8, 2), Vector3.new(-17, 8, 2),
		Vector3.new(0, 12, -17), Vector3.new(11, 15, 12), Vector3.new(-11, 15, 12),
	}
	local model = self.creature.model
	local parts = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			part.CanQuery = true
		end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { model }
	local position, riderCamScore = vectors[1], -math.huge
	for i, vector in ipairs(vectors) do
		local worldPoint = cframe:PointToWorldSpace(vector)
		local v = -i * 0.01
		if not Workspace:Raycast(worldPoint, (origin - worldPoint) * 0.97, raycastParams) then
			v += 10
		end
		if not Workspace:Raycast(origin, (worldPoint - origin) * 0.97, raycastParams) then
			v += 5
		end
		if not Workspace:Raycast(worldPoint, Vector3.new(0, 60, 0), raycastParams) then v += 2 end
		if v > riderCamScore then
			position = vector
			riderCamScore = v
		end
	end
	for _, part in ipairs(parts) do
		part.CanQuery = false
	end
	self.riderCamScore = riderCamScore
	return CFrame.new(position)
end

local list2 = { 28, 15, 40, 0, 55, -15, -28, -40, 70, -55, -70 }
local list3 = { 0.72, 0.9, 1.1, 1.35 }
local list4 = { 0.05, 0.14, 0.26, 0.4 }
local list5 = { { 0.15, 0.6 }, { 0.4, 1 }, { 0.65, 1 }, { 0.9, 1 } }

function Awakening:_heroSearch()
	if self.heroSearchOn then return end
	self.heroSearchOn = true
	task.spawn(function()
		while not self.grid do
			if self.dead then return end
			task.wait()
		end
		local c = self.C
		local front = self.front
		local laneR = self.laneR
		local product = self.creature.h0 * self:_scaleOf(#self.T.Stage)
		local sum = 0
		for _, item in ipairs(list5) do
			sum += item[2] * 2
		end
		local heroLens
		local foundSum = -1
		local count = 0
		for _, item in ipairs(list3) do
			for _, item2 in ipairs(list4) do
				for _, item3 in ipairs(list2) do
					if self.dead then return end
					local sum2 = 0
					for _, v in ipairs({ -4, 4 }) do
						local angle = math.rad(item3 + v)
						local sum3 = c
							+ (front * math.cos(angle) + laneR * math.sin(angle)) * (product * item)
							+ Vector3.yAxis * (product * item2)
						for _, item4 in ipairs(list5) do
							if self:_clear(sum3, c + Vector3.yAxis * (product * item4[1])) >= 0.999 then
								sum2 += item4[2]
							end
						end
					end
					if sum2 > foundSum + 1e-6 then
						heroLens = { item3, item, item2 }
						foundSum = sum2
					end
					count += 1
					if foundSum >= sum - 1e-6 then
						break
					end
					if count % 3 == 0 then task.wait() end
				end
				if foundSum >= sum - 1e-6 then
					break
				end
			end
			if foundSum >= sum - 1e-6 then
				break
			end
		end
		self.heroLens = heroLens
		self.openLog = (self.openLog or "")
			.. string.format("heroLens:%.1f/%.1f %s n%d ", foundSum, sum, table.concat(heroLens, ","), count)
		if self.studio and Players.LocalPlayer then
			Players.LocalPlayer:SetAttribute("AwkOpenLog", self.openLog)
		end
	end)
end

function Awakening:_heroFrame(p: number)
	local t = self.T
	local creature = self.creature
	local c = self.C
	local front = self.front
	local laneR = self.laneR
	local product = creature.h0 * self:_scaleOf(#t.Stage)
	local difference = p - (t.Hero or p)
	local smoothed = smooth(math.clamp(difference / 10, 0, 1))

	local heroLens = self.heroLens
	local vector, x, v

	if heroLens then
		x = product * heroLens[2]
		v = product * heroLens[3]
		local angle = math.rad(heroLens[1] - 4 + 8 * smoothed)
		vector = c + (front * math.cos(angle) + laneR * math.sin(angle)) * x + Vector3.yAxis * v
	else
		local result = self:_open(
			"hero",
			product,
			0.6357222668584274,
			0.3380195252058414,
			product * 0.05,
			product * 0.6
		)
		local vector_2 = result - c
		local sign = if vector_2:Dot(laneR) >= 0 then 1 else -1
		x = Vector3.new(vector_2.X, 0, vector_2.Z).Magnitude
		v = vector_2.Y
		local angle = math.rad(22 + 12 * smoothed)
		vector = c + (front * math.cos(angle) + laneR * (sign * math.sin(angle))) * x + Vector3.yAxis * v
	end
	local max = math.max(creature:Point(1).Y - c.Y, product * 0.85)
	local v2 = math.atan2(max - v, x)
	local v3 = math.atan2(product * 0.02 - v, x)

	local v4 = (v2 - v3) / 1.4
	local angle = v2 - v4 * 0.4
	local vector3 = Vector3.new(c.X - vector.X, 0, c.Z - vector.Z)
	local unit = vector3.Unit
	local sum = vector + (unit * math.cos(angle) + Vector3.yAxis * math.sin(angle)) * 100
	return vector, sum, math.clamp(math.deg(v4 * 2), 30, 85)
end

function Awakening:_creatureScale(now: number)
	local t = self.T
	if now < t.Hatch then return 0.02 end
	local value = seg(now, t.Hatch, t.Hatch + t.Unfurl)
	value = math.clamp(value, 0, 1)

	local v = value - 1
	local v2 = (v * 2.3612640000000003 * v * v + 1 + v * 1.3612640000000003 * v) * 0.92 + 0.08

	local len = #t.Stage
	for i, v3 in ipairs(t.Stage) do
		local elapsed = now - v3.at
		if elapsed >= -0.42 then
			local scaled = self:_scaleOf(i - 1)
			local scaled2 = self:_scaleOf(i)
			if elapsed < 0 then
				local smoothed = smooth(seg(now, v3.at - 0.42, v3.at))
				v2 = scaled * (1 - 0.1 * smoothed) * (1 + 0.012 * smoothed * math.sin(now * 75))
			else
				v2 = scaled2
					+ (scaled * 0.9 - scaled2)
						* math.exp(-elapsed * (i == len and 5.5 or 7))
						* math.cos(elapsed * (i == len and 15 or 19))
			end
		end
	end
	if t.Reveal then
		local elapsed = now - t.Reveal
		if elapsed >= -0.5 and elapsed < 0 then
			v2 *= 1 - 0.07 * smooth(seg(now, t.Reveal - 0.5, t.Reveal))
		elseif elapsed >= 0 then
			v2 *= 1 - math.exp(-elapsed * 6) * 0.07 * math.cos(elapsed * 16)
		end
	end
	return v2
end

function Awakening:_screen(worldPoint: Vector3): Vector2?
	local currentCamera = Workspace.CurrentCamera
	local ignoreGuiInset = self.ctx.gui and self.ctx.gui:IsA("ScreenGui") and self.ctx.gui.IgnoreGuiInset
	local point
	if ignoreGuiInset then
		point = currentCamera:WorldToViewportPoint(worldPoint)
	else
		point = currentCamera:WorldToScreenPoint(worldPoint)
	end
	if point.Z <= 0 then return nil end
	return Vector2.new(point.X, point.Y)
end

local _ = Color3.fromRGB(255, 238, 150)
local _ = Color3.fromRGB(255, 142, 200)

function Awakening:_buildStage()
	self.C2 = self.C
	self.feet2 = CFrame.lookAt(self.C2, self.C2 + self.front)
	self.creature.model:PivotTo(CFrame.new(self.C2 - Vector3.new(0, 900, 0)))
	self.eggH, self.eggR = self.egg.h, self.egg.w * 0.5

	self.stage = {
		on = false,
		flash = 0,
		k = 0,
		kT = 0,
		rate = 8,
		top = white,
		bot = white,
		topT = white,
		botT = white,
	}
end

function Awakening:_stageColor(topT: Color3, botT: Color3, rate: number, kT: number)
	local stage = self.stage
	stage.topT = topT
	stage.botT = botT
	stage.rate = rate
	stage.kT = kT
end

function Awakening:_airOn()
	if self.airOn then return end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then return end
	local atmWorld = { Density = atmosphere.Density, Haze = atmosphere.Haze }
	self.airOn = true
	self.atm = atmosphere
	self.atmWorld = atmWorld
	RunService:BindToRenderStep("AwkClearAir", Enum.RenderPriority.Last.Value + 60, function()
		if atmosphere.Density > 0.001 then
			self.atmWorld.Density = atmosphere.Density
			atmosphere.Density = 0
		end
		if atmosphere.Haze > 0.001 then
			self.atmWorld.Haze = atmosphere.Haze
			atmosphere.Haze = 0
		end
	end)
end
function Awakening:_airOff()
	if not self.airOn then return end
	self.airOn = false
	pcall(function() RunService:UnbindFromRenderStep("AwkClearAir") end)
	pcall(function()
		self.atm.Density = self.atmWorld.Density
		self.atm.Haze = self.atmWorld.Haze
	end)
end

function Awakening:_stageIn(_: boolean)
	local stage = self.stage
	if not stage or stage.on then return end
	stage.on = true

	self:_weatherOn()
end
function Awakening:_stageActor() end
function Awakening:_stageOff()
	self:_airOff()
	self:_weatherOff()
end

local list6 = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
local function wxRead()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local colorCorrectionEffect = Lighting:FindFirstChild("ColorGrade")
	if not colorCorrectionEffect or not colorCorrectionEffect:IsA("ColorCorrectionEffect") then
		colorCorrectionEffect = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local state = {
		Clock = Lighting.ClockTime, Brightness = Lighting.Brightness, Exposure = Lighting.ExposureCompensation,
		Ambient = Lighting.Ambient, Outdoor = Lighting.OutdoorAmbient, sky = {},
	}
	if atmosphere then
		state.Atm, state.Decay, state.Density, state.Haze = atmosphere.Color, atmosphere.Decay, atmosphere.Density, atmosphere.Haze
	end
	if colorCorrectionEffect then state.Tint = colorCorrectionEffect.TintColor end
	if sky then
		for _, item in ipairs(list6) do
			state.sky[item] = sky[item]
		end
	end
	return state
end
local function wxWrite(data, items)
	Lighting.ClockTime = data.Clock % 24
	Lighting.Brightness = data.Brightness
	Lighting.ExposureCompensation = data.Exposure
	Lighting.Ambient, Lighting.OutdoorAmbient = data.Ambient, data.Outdoor
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere and data.Atm then
		atmosphere.Color, atmosphere.Decay, atmosphere.Density, atmosphere.Haze = data.Atm, data.Decay, data.Density, data.Haze
	end
	local colorCorrectionEffect = Lighting:FindFirstChild("ColorGrade")
	if not colorCorrectionEffect or not colorCorrectionEffect:IsA("ColorCorrectionEffect") then
		colorCorrectionEffect = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	end
	if colorCorrectionEffect and data.Tint then colorCorrectionEffect.TintColor = data.Tint end
	if items then
		local sky = Lighting:FindFirstChildOfClass("Sky")
		if sky then
			for k, item in pairs(items) do
				sky[k] = item
			end
		end
	end
end
local function wxLerp(data, data2, alpha: number)
	if alpha <= 0 then return data end
	local v = {}
	local function num(p, p2)
		return if p and p2 then p + (p2 - p) * alpha else p or p2
	end
	local function col(p, p2)
		return if p and p2 then p:Lerp(p2, alpha) else p or p2
	end

	local clock, clock2 = data.Clock, data2.Clock
	if clock2 < clock - 12 then
		clock2 += 24
	elseif clock2 > clock + 12 then
		clock2 -= 24
	end
	v.Clock = clock + (clock2 - clock) * alpha
	v.Brightness, v.Exposure = num(data.Brightness, data2.Brightness), num(data.Exposure, data2.Exposure)
	v.Ambient, v.Outdoor = col(data.Ambient, data2.Ambient), col(data.Outdoor, data2.Outdoor)
	v.Atm, v.Decay = col(data.Atm, data2.Atm), col(data.Decay, data2.Decay)
	v.Density, v.Haze = num(data.Density, data2.Density), num(data.Haze, data2.Haze)
	v.Tint = col(data.Tint, data2.Tint)
	v.CloudCover, v.CloudDensity, v.CloudColor = num(data.CloudCover, data2.CloudCover), num(data.CloudDensity, data2.CloudDensity), col(data.CloudColor, data2.CloudColor)
	return v
end
function Awakening:_weatherOn()
	if self.wx then return end
	local weather = AwakeningConfig.Weather
	if not weather then return end
	local success, result = pcall(function()
		local base = wxRead()
		pcall(function() require(script.Parent.Parent:WaitForChild("SkyCycle")).Stop() end)
		local restore = wxRead()

		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		local clouds = terrain and terrain:FindFirstChildOfClass("Clouds")
		local cloudsMade = false
		local clouds0
		if terrain and not clouds then
			clouds = Instance.new("Clouds")
			clouds.Cover = 0
			clouds.Density = 0
			clouds.Enabled = true
			clouds.Parent = terrain
			cloudsMade = true
		elseif clouds then
			clouds0 = { Cover = clouds.Cover, Density = clouds.Density, Color = clouds.Color, Enabled = clouds.Enabled }
			clouds.Enabled = true
		end
		base.CloudCover = if clouds0 then clouds0.Cover else 0
		base.CloudDensity = if clouds0 then clouds0.Density else 0
		base.CloudColor = if clouds0 then clouds0.Color else Color3.new(1, 1, 1)

		local v = if self.m and self.m.Visual == "Astral" then weather.Celestial else weather.Clear or weather.Celestial
		local clone = table.clone(weather.Storm)
		local clone2 = table.clone(v)
		for _, v2 in ipairs({ clone, clone2 }) do
			v2.Clock, v2.Outdoor = v2.Clock, v2.Outdoor
			v2.Atm = v2.Atm or base.Atm
			v2.Decay = v2.Decay or base.Decay
		end
		local items = {}
		for _, item in ipairs(list6) do
			items[item] = ""
		end
		self.wx = {
			base = base,
			restore = restore,
			clouds = clouds,
			cloudsMade = cloudsMade,
			clouds0 = clouds0,
			storm = clone,
			cel = clone2,
			ks = 0,
			kc = 0,
		}

		wxWrite(base, items)
		RunService:BindToRenderStep("AwkWeather", Enum.RenderPriority.Last.Value + 61, function()
			local wx = self.wx
			if not wx then return end
			local data = wxLerp(wxLerp(wx.base, wx.storm, wx.ks), wx.cel, wx.kc)
			wxWrite(data, nil)
			local clouds = wx.clouds
			if clouds and clouds.Parent then
				clouds.Cover = math.clamp(data.CloudCover or 0, 0, 1)
				clouds.Density = math.clamp(data.CloudDensity or 0, 0, 1)
				if data.CloudColor then clouds.Color = data.CloudColor end
			end
		end)
	end)
	if not success then
		warn("[HatchCine.Awakening] weather failed (scene keeps the world's lighting):", result)
	end
end

function Awakening:_weatherStep(dt: number)
	local wx = self.wx
	if not wx then return end
	local t = self.T
	if self.skipped then
		wx.ks, wx.kc = 1, 1
		return
	end
	wx.ks = smooth(seg(dt, t.Rumble, t.EggShow + 0.5))
	wx.kc = if t.Compress and t.Reveal then smooth(seg(dt, t.Compress + 0.25, t.Reveal - 0.05)) else 0
end
function Awakening:_weatherOff()
	local wx = self.wx
	if not wx then return end
	self.wx = nil
	pcall(function() RunService:UnbindFromRenderStep("AwkWeather") end)
	pcall(function() wxWrite(wx.restore, wx.restore.sky) end)
	pcall(function()
		if wx.cloudsMade then
			if wx.clouds then wx.clouds:Destroy() end
		elseif wx.clouds and wx.clouds0 then
			wx.clouds.Cover, wx.clouds.Density, wx.clouds.Color, wx.clouds.Enabled = wx.clouds0.Cover, wx.clouds0.Density, wx.clouds0.Color, wx.clouds0.Enabled
		end
	end)
end
function Awakening:_skipToStage()
	self:_stageIn(true)
	self:_stageActor()
	self.revealed = true
	self.highlight.FillTransparency, self.highlight.OutlineTransparency = 1, 1
	self:_stageColor(white, white, 1000, 0)
end

function Awakening:_stagePose(rx: number)
	self.creature.model:PivotTo(self.feet2 * CFrame.Angles(rx, 0, 0))
end

function Awakening:_stageStep(dt: number)
	local stage = self.stage
	if not stage or not stage.on then return end
	local cc = self.sky and self.sky.cc
	if not cc then return end
	local alpha = 1 - math.exp(-dt * stage.rate)
	stage.top, stage.bot = stage.top:Lerp(stage.topT, alpha), stage.bot:Lerp(stage.botT, alpha)
	stage.k += (stage.kT - stage.k) * alpha
	stage.flash *= math.exp(-dt * 13)
	local flash = if stage.flash > 0.02 then stage.flash else 0
	local lerped = stage.bot:Lerp(stage.top, 0.3)
	cc.TintColor = white:Lerp(lerped, 0.3 * stage.k)
	cc.Brightness = 0.05 * stage.k + 0.35 * flash
	cc.Contrast = 0.05 + 0.04 * stage.k
	cc.Saturation = 0.12
	if self.revealed and stage.k < 0.05 then cc.Saturation, cc.Contrast = 0.2, 0.09 end
end

function Awakening:_stages(now: number, p: number)
	local t, creature = self.T, self.creature
	if now < t.Hatch then return end
	local highlight = self.highlight
	if not self.revealed then
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillColor, highlight.FillTransparency, highlight.OutlineTransparency = color, 0, 0
	end
	local entry = t.Stage[1]
	local v = if entry then entry.at - entry.lead else (t.Compress or t.Hero) - 0.6
	if v <= now then self:_once("stageIn", true, function() self:_stageIn(false) end) end
	local smoothed = 0
	for i, v2 in ipairs(t.Stage) do
		local stage = AwakeningConfig.Stages[v2.id] or {}
		local at = v2.at
		local speed = 1 + 0.04 * (i - 1)
		self:_once("grow" .. i, now >= at - 0.67 / speed and now < at, function()
			self:_sfx("aGrow", { lead = (at - now) * speed, speed = speed, vol = 1 + 0.1 * i })
		end)
		if now >= at - 0.42 and now < at then smoothed = smooth(seg(now, at - 0.42, at)) end
		if at <= now then
			self:_once("hit" .. i, true, function() self:_hit(i, v2, stage, now) end)
		end
	end
	if p > 0 then
		local idle = creature.tracks.Idle
		if idle then pcall(function() idle:AdjustSpeed(smoothed * 2.4 + 1) end) end
	end
	self.bolts:Step(now)
	if not self.revealed then
		local v2 = math.sin(now * (smoothed * 18 + 10)) * 0.5 + 0.5
		highlight.OutlineColor = (self.outlineCol or white):Lerp(white, smoothed * v2)
	end
	creature:SetScale(self:_creatureScale(now) * self.sigma)
	if self.stage and self.stage.on then
		local v2 = smoothed * math.rad(-3)
		for i, v3 in ipairs(t.Stage) do
			local elapsed = now - v3.at
			if elapsed >= 0 and elapsed < 1.3 then
				v2 = math.rad(if i == #t.Stage then 8 else 5) * math.exp(-elapsed * 4.5) * math.sin(elapsed * 12)
			end
		end
		self:_stagePose(v2)
	end
end

function Awakening:_hit(p: number, p2, stage, t: number)
	local ctx, creature, rng = self.ctx, self.creature, self.rng
	local signature = stage.Signature == true
	local scaled = self:_scaleOf(p)
	local product = creature.h0 * scaled * self.sigma
	local product2 = creature.r0 * scaled * self.sigma

	local len = #self.T.Stage
	local v = if len > 1 then (p - 1) / (len - 1) else 1
	self:_sfx("dvSkyBolt", { vol = v * 0.2 + 0.32, speed = 1.12 - v * 0.22 })
	self:_sfx("aThunder", { vol = v * 0.7 + 1, speed = 1.12 - v * 0.24, maxLen = v * 1.7 + 1 })
	task.delay(0.09, function()
		if not self.dead then
			self:_sfx("aChime", { speed = semi(list[math.min(p, #list)]), vol = 2 })
		end
	end)
	if signature then self:_sfx("aBoom", { vol = 1.4 }) end
	self.lastStrike = { i = p, t = t }

	self:_stageColor(stage.Light or white, stage.Color or white, 30, 1)
	self.stage.flash = if self.reduced then 0.3 else 1
	self.outlineCol = stage.Light
	for i = 1, math.min(stage.Bolts or 1, 3) do
		local v2 = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * product * 0.35
		local text = i == 1 and (signature or p >= 3) and "big" or "mid"
		local found = 0.85
		local currentCamera = Workspace.CurrentCamera
		for _, v3 in ipairs({ 0.92, 0.8, 0.68, 0.56, 0.45, 0.35, 0.25 }) do
			local viewportPoint = currentCamera:WorldToViewportPoint(creature:Point(v3))
			local viewportSize = currentCamera.ViewportSize
			if
				viewportPoint.Z > 0
				and viewportPoint.Y > viewportSize.Y * 0.12
				and viewportPoint.Y < viewportSize.Y * 0.8
				and viewportPoint.X > viewportSize.X * 0.15
				and viewportPoint.X < viewportSize.X * 0.85
			then
				found = v3
				break
			end
		end
		local point = creature:Point(math.clamp(found - (i - 1) * 0.06, 0.15, 0.95))
		local v3 = currentCamera.CFrame.Position - point
		v3 = Vector3.new(v3.X, 0, v3.Z)
		local v4 = if v3.Magnitude > 1 then v3.Unit else self.front
		local product3 = (i % 2 == 1 and 1 or -1) * rng:NextNumber(0.25, 0.5)
		local sum = self.C2
			+ Vector3.yAxis * (product * 1.5 + 120)
			+ currentCamera.CFrame.RightVector * (product * product3)
			+ v4 * (product * 0.15)
		self.bolts:Strike(
			t + (i - 1) * 0.03,
			text,
			sum + v2 * 0.3,
			point + v4 * (creature:Radius() * 0.45),
			0.55,
			0.12,
			stage.Light or white
		)
	end
	if not self.reduced then DivineFx.flash(ctx.gui, stage.Light or white, 0.32, 0.16) end
	self.ground:Ring(
		t,
		CFrame.new(self.C2 + Vector3.new(0, 0.5, 0)),
		product2 * 0.6,
		product2 * (p * 0.3 + 2.6),
		0.55,
		2.4,
		0.4,
		0.85,
		white
	)
	ctx.cam:Shake(math.min(stage.Shake or 0.08, 0.14), p * 0.04 + 0.3)
	self.punchT, self.punchA = os.clock(), stage.Punch or 6
	self.ui:ChipPulse()
	if p >= 3 then self.ui:Clovers((self.lite and 4 or 8) + (p - 3) * 4) end
	if signature then
		self.ui:Confetti(if self.lite then 30 else 60, "top")
	end

	local size = MutationConfig.GetSize(p2.id)
	local to = self.odds.reach[p2.id]
	local from = if p > 1 then self.odds.reach[self.T.Stage[p - 1].id] else 1
	local lastTime = 0
	self.ui:Callout({
		word = stage.Callout or stage.Label, tag = (stage.Label or p2.id) .. "  ×" .. tostring(size.Scale),
		colors = { white, Color3.fromRGB(255, 246, 190) }, stroke = stage.Deep, rainbow = stage.Rainbow, i = p, reduced = self.reduced,
		size = p * 5 + 46, from = from or 1, to = to, countDur = 0.35, y = 0.22,
		hold = (stage.React or 0.7) + (signature and 0.2 or 0.15),
		onTick = function(dt)
			local now = os.clock()
			if now - lastTime < 0.05 then return end
			lastTime = now
			self:_sfx("aTick", { speed = semi(list[math.min(p, #list)] + math.floor(dt * 5)), vol = 0.45 })
		end,
	})
end

function Awakening:_universe(roarT: number, _: number)
	local t, ctx, creature = self.T, self.ctx, self.creature
	if not t.Reveal then return end
	local compress, reveal = t.Compress, t.Reveal
	if compress <= roarT then
		self:_once("blackout", true, function()
			if self.bedSnd then
				ctx.sfx:Fade(self.bedSnd, 0.45)
				self.bedSnd = nil
			end
			self.ui:ClearCallout(0.2)
			self:_stageColor(Color3.fromRGB(30, 24, 60), Color3.fromRGB(12, 9, 26), 5, 1)
			self.outlineCol = white

			if self.m.Visual and self.m.Visual ~= "Normal" then
				creature:ApplyVisual(self.m.Visual)
			end
		end)
	end
	self:_once("surge", roarT >= compress + 0.2 and roarT < reveal, function() self:_sfx("dvSurge") end)
	self:_once(
		"swell",
		roarT >= reveal - 1.07 and roarT < reveal,
		function() self:_sfx("aSwell", { lead = reveal - roarT }) end
	)
	if roarT >= compress + 0.35 and roarT < reveal then
		self:_once("iris", true, function()
			local screen = self:_screen(creature:Point(0.6))
			if screen then
				self.ui:Ring(screen, white, Workspace.CurrentCamera.ViewportSize.Y * 0.55, reveal - roarT, 3)
			end
		end)
	end
	if compress <= roarT then self:_heroSearch() end
	if roarT >= compress + 0.4 then
		self:_once("riderBuild", true, function() self:_riderActor() end)
	end
	if reveal <= roarT then self:_once("reveal", true, function() self:_reveal(roarT) end) end

	self:_once("roar", roarT >= reveal + AwakeningConfig.Visual.Roar, function()
		for i = 1, Awakening.RoarLayers or 0 do
			self:_sfx("aRoar" .. i)
		end
		if self.padSnd then
			ctx.sfx:Ramp(self.padSnd, 0.45, 0.15)
			task.delay(2.2, function()
				if self.padSnd then ctx.sfx:Ramp(self.padSnd, 1, 1.2) end
			end)
		end
		ctx.cam:Shake(0.08, 0.9)
		self.roarT = roarT
	end)
	if t.RiderOn then
		self:_once("riderBell", t.RiderOn <= roarT, function()
			self:_note(7, 0.45)
			self:_note(12, 0.3)
		end)
		self:_once(
			"thrust",
			roarT >= t.Drop - 0.68 and roarT < t.Drop,
			function() self:_sfx("dvThrust", { lead = t.Drop - roarT }) end
		)
		self:_once("drop", t.Drop <= roarT, function() self:_drop(roarT) end)
	end
end

function Awakening:_reveal(revealT: number)
	local ctx, creature = self.ctx, self.creature
	self.revealed = true
	self.revealT = revealT
	self.highlight.FillTransparency, self.highlight.OutlineTransparency = 1, 1

	self:_sfx("aBoom", { vol = 2.4 })
	self:_sfx("aChime", { speed = semi(12), vol = 1.6 })
	self:_startPad()

	self:_stageColor(white, white, 40, 0)
	self.stage.flash = if self.reduced then 0.3 else 1

	creature:Play("Special", math.max(0, 4.4 - AwakeningConfig.Visual.Roar), 0.1, 1)
	self.novaHost.CFrame = CFrame.new(creature:Point(0.55))
	self.novaE:Emit(if self.lite then 40 else 90)
	ctx.cam:Shake(0.16, 0.5)
	self.punchT, self.punchA = os.clock(), 10
	self.ui:ChipPulse()
	self.ui:Confetti(if self.lite then 50 else 110, "top")
	self.ui:Clovers(if self.lite then 8 else 18)
	local visual = AwakeningConfig.Visuals[self.m.Visual]
	local lastTime = 0

	local stage = AwakeningConfig.Stages[self.m.Size]
	local word = if visual then visual.Callout elseif stage then stage.Label .. "!!" else "AWAKENED!!"
	local tag = if visual then visual.Label .. " MUTATION" else "DIVINE AWAKENING"
	local colors
	if visual then
		colors = visual.Colors
	elseif stage then
		colors = { white, stage.Light, stage.Color }
	else
		colors = { Palette.Gold, Palette.Pink, Palette.Cyan }
	end
	self.ui:Callout({
		word = word, tag = tag,
		colors = colors, stroke = visual and visual.Deep or stage and stage.Deep or Palette.Ink, rainbow = visual == nil
			or visual.Rainbow == true,
		i = 6, reduced = self.reduced, size = 72, from = 1,
		to = if visual then self.odds.visual else self.odds.size, countDur = 0.5, y = 0.22, hold = 2.2,
		onTick = function(dt)
			local now = os.clock()
			if now - lastTime < 0.05 then return end
			lastTime = now
			self:_sfx("aTick", { speed = semi(math.floor(dt * 9)), vol = 0.5 })
		end,
	})
end

function Awakening:_halo(p: number)
	if not self.revealT then return end
	local creature = self.creature
	local smoothed = smooth(math.clamp((p - self.revealT) / 0.6, 0, 1))
	local radius = creature:Radius()
	self.orbit:Set(creature:Point(0.6), radius * 1.45, smoothed * 0.9, p, math.max(1.2, radius * 0.05))
	if self.T.Hero and self.T.Hero <= p then
		local smoothed2 = smooth(math.clamp((p - self.T.Hero) / 0.8, 0, 1))
		local point = creature:Point(0.6)
		local v = point - Workspace.CurrentCamera.CFrame.Position
		v = Vector3.new(v.X, 0, v.Z)
		local v2 = if v.Magnitude > 0.1 then v.Unit else -self.front
		self.sunburst:Set(point + v2 * (radius * 1.6), creature:Height() * 1.4, 0.45 * smoothed2, p * 10)
	end
end

function Awakening:_ray(origin: Vector3, vector3: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = self.exclude or { self.ctx.folder }
	local direction = vector3 - origin
	if direction.Magnitude < 0.1 then return 1 end
	local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
	if not raycastResult then return 1 end
	return (raycastResult.Position - origin).Magnitude / direction.Magnitude
end

function Awakening:_clearance(origin: Vector3, origin2: Vector3)
	local ray = self:_ray(origin2, origin)
	local vector = origin2 - origin
	if vector.Magnitude < 0.1 then return ray end
	vector = vector.Unit
	local cross = vector:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude < 0.1 then Vector3.xAxis else cross.Unit
	local sum = 0
	for _, v in ipairs({ -1, 1 }) do
		local unit2 = (vector + unit * 0.55 * v).Unit
		sum += self:_ray(origin, origin + unit2 * 40)
	end
	return ray * 0.6 + sum / 2 * 0.4
end

function Awakening:_unblock(shot: Vector3, origin: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = self.exclude or { self.ctx.folder }

	local ground_ = AwakeningFx.Ground_(shot, self.exclude or { self.ctx.folder }, 40)
	if ground_ and shot.Y < ground_.Y + 1.2 then
		shot = Vector3.new(shot.X, ground_.Y + 1.2, shot.Z)
	end
	local direction = shot - origin
	local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
	if raycastResult and (raycastResult.Position - origin).Magnitude > 6 then
		local found
		for _, v in ipairs({ 3, 8, 16, 30 }) do
			local sum = shot + Vector3.yAxis * v
			if not Workspace:Raycast(origin, sum - origin, raycastParams) then
				found = sum
				break
			end
		end

		shot = found or raycastResult.Position - direction.Unit * 2
	end

	local creature = self.creature
	if creature and creature.shown then
		local point = creature:Point(0)
		local creaturePoint = creature:Point(1)
		local y = creaturePoint.Y
		local vector3 = Vector3.new(shot.X - point.X, 0, shot.Z - point.Z)
		local maxDistance = creature:Radius() * 0.95
		if y > shot.Y and vector3.Magnitude < maxDistance then
			local v = if vector3.Magnitude > 0.1 then vector3.Unit else -self.dir
			shot = Vector3.new(point.X, shot.Y, point.Z) + v * maxDistance * 1.08
		end
	end
	return shot
end

function Awakening:_shotOpening(p: number)
	local t, ctx = self.T, self.ctx
	local actor = ctx.actor
	local dir, v = self.dir, -ctx.fwd
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local v2
	if actor and actor.cf and actor.cf.Head and not self.crushed then
		v2 = actor.cf.Head.Position
	else
		v2 = self.Pg + Vector3.new(0, 4.6, 0)
	end
	local position = self.H0.Position + self.gripOff
	local sum = (self.Pg + vector3) * 0.5 + Vector3.new(0, 2.4, 0)
	local lastShot, vector, v3, v4

	if p < t.Land + 0.3 then
		lastShot = "est"
		vector = sum + v * 15 - dir * 4 + Vector3.new(0, 1.6, 0)
		v3 = v2:Lerp(sum, 0.4)
		v4 = 58
	elseif p < t.Rumble then
		lastShot = "reach"
		local smoothed = smooth(seg(p, t.Land + 0.3, t.Rumble))
		vector = sum + dir * lerp(8, 6.8, smoothed) - self.sideR * 5.5 + Vector3.new(0, 0.6, 0)
		v3 = (position + v2) * 0.5
		v4 = 52
	elseif p < t.LookUp then
		lastShot = "rumble"
		local smoothed = smooth(seg(p, t.Rumble, t.LookUp))
		vector = vector3 + dir * 7.5 + self.sideR * 4.5 + Vector3.yAxis * lerp(0.9, 1.3, smoothed)
		v3 = v2:Lerp(vector3 + Vector3.new(0, 1.2, 0), 0.45)
		v4 = 58
	elseif p < t.Impact then
		local flag = t.Realize <= p
		lastShot = flag and "danger" or "look"
		local v5 = if flag then (v * 0.7 + dir * 0.7).Unit else (v * 0.55 - dir).Unit
		vector = self.Pg + v5 * 6.5 + Vector3.new(0, 0.4, 0)
		local unit = Vector3.new(self.Pg.X - vector.X, 0, self.Pg.Z - vector.Z).Unit
		local function elev(vector3: Vector3): number
			local vector_2 = vector3 - vector
			return math.atan2(vector_2.Y, Vector3.new(vector_2.X, 0, vector_2.Z).Magnitude)
		end

		v4 = if flag then 84 else 80
		local eggPos = self.eggPos or self.sky.riftAt
		local elev2 = elev(v2)
		local elev3 = elev(eggPos)
		local angle = math.min((elev2 + elev3) / 2, elev2 + math.rad(v4 / 2) - math.rad(12))
		v3 = vector + (unit * math.cos(angle) + Vector3.yAxis * math.sin(angle)) * 30
		self.preImpactH = unit
	elseif p < t.Hatch then
		local h = if self.egg then self.egg.h else 26
		local preImpactH = self.preImpactH
			or (Vector3.new(self.C.X, 0, self.C.Z) - Vector3.new(self.Pg.X, 0, self.Pg.Z)).Unit
		local unit = preImpactH:Cross(Vector3.yAxis).Unit
		if p < t.Beats[1] - 0.2 then
			lastShot = "impact"
			local smoothed = smooth(seg(p, t.Impact, t.Beats[1]))
			vector = self.eggRest
				- preImpactH * lerp(78, 62, smoothed)
				+ unit * lerp(10, 14, smoothed)
				+ Vector3.yAxis * lerp(16, 10, smoothed)
			v3 = self.eggRest + Vector3.yAxis * (h * lerp(0.15, 0.3, smoothed))
			v4 = 60
		else
			lastShot = "egg"
			local smoothed = smooth(seg(p, t.Beats[1], t.Hatch))
			vector = self.eggRest
				- preImpactH * lerp(46, 38, smoothed)
				+ unit * 9
				+ Vector3.yAxis * lerp(5, 3, smoothed)
			v3 = self.eggRest
			v4 = 56
		end
	else
		lastShot = "hatch"
		local h0 = self.creature.h0
		local smoothed = smooth(seg(p, t.Hatch, t.Hatch + t.Unfurl + 0.3))
		vector = self.C + self.front * (h0 * 0.62) + self.laneR * (h0 * 0.2) + Vector3.new(0, 3, 0)
		v3 = self.C + Vector3.yAxis * (h0 * lerp(0.12, 0.42, smoothed))
		v4 = 70
	end
	local flag = lastShot ~= self.lastShot
	self.lastShot = lastShot
	return vector, v3, v4, flag
end

local byId = { Big = "low", Huge = "wide", Giant = "climb", Colossal = "aerial", Titan = "titan" }

local function cellKey(p: number, p2: number, p3: number): string
	return p .. "," .. p2 .. "," .. p3
end
function Awakening:_buildOccluders()
	if self.occStarted then return end
	self.occStarted = true
	task.spawn(function()
		local grid = {}
		local count = 0
		local nameSet = { Effects = true, Camera = true, Terrain = true }
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then nameSet[player.Character.Name] = true end
		end
		for _, child in ipairs(Workspace:GetChildren()) do
			if self.dead then return end
			if not nameSet[child.Name] and not child:IsA("Terrain") and not child:IsA("Camera") then
				local descendants = if child:IsA("BasePart") then { child } else child:GetDescendants()
				for _, part in ipairs(descendants) do
					if part:IsA("BasePart") and part.Transparency < 0.6 then
						local size = part.Size
						if size.X + size.Y + size.Z > 24 then
							local list = { part.CFrame, size * 0.5, (size * 0.5).Magnitude }
							local position = list[1].Position
							local item = list[3]
							for i = math.floor((position.X - item) / 160), math.floor((position.X + item) / 160) do
								for j = math.floor((position.Y - item) / 160), math.floor((position.Y + item) / 160) do
									for k = math.floor((position.Z - item) / 160), math.floor((position.Z + item) / 160) do
										local key = cellKey(i, j, k)

										local list7 = grid[key]
										if not list7 then
											list7 = {}
											grid[key] = list7
										end
										table.insert(list7, list)
									end
								end
							end
						end
					end
					count += 1
					if count % 400 == 0 then task.wait() end
					if self.dead then return end
				end
			end
		end
		self.grid = grid
	end)
end

function Awakening:_clear(vector3: Vector3, vector3_2: Vector3)
	local grid = self.grid
	if not grid then return 1 end
	local difference = vector3_2 - vector3
	local magnitude = difference.Magnitude
	if magnitude < 0.1 then return 1 end
	local ratio = difference / magnitude
	local cframeSet = {}
	local cframes = {}
	local limit = math.ceil(magnitude / 80)
	for i = 0, limit do
		local vector = vector3 + ratio * (magnitude * i / limit)
		local rounded = math.floor(vector.X / 160)
		local rounded2 = math.floor(vector.Y / 160)
		local list = grid[cellKey(rounded, rounded2, math.floor(vector.Z / 160))]

		if list then
			for _, cframe in ipairs(list) do
				if not cframeSet[cframe] then
					cframeSet[cframe] = true
					table.insert(cframes, cframe)
				end
			end
		end
	end
	local minMaxValue = 1
	for _, cframe in ipairs(cframes) do
		local cframe2, cframe3, cframe4 = cframe[1], cframe[2], cframe[3]
		local position = cframe2.Position
		local dot = math.clamp((position - vector3):Dot(ratio), 0, magnitude)
		if (vector3 + ratio * dot - position).Magnitude <= cframe4 then
			local localPoint = cframe2:PointToObjectSpace(vector3)
			local localVector = cframe2:VectorToObjectSpace(difference)
			local maxValue, minValue, flag = 0, 1, true
			for i = 1, 3 do
				local v = if i == 1 then localPoint.X elseif i == 2 then localPoint.Y else localPoint.Z
				local v2 = if i == 1 then localVector.X elseif i == 2 then localVector.Y else localVector.Z
				local v3 = if i == 1 then cframe3.X elseif i == 2 then cframe3.Y else cframe3.Z
				if math.abs(v2) < 1e-6 then
					if v < -v3 or v > v3 then
						flag = false
						break
					end
				else
					local v4, v5 = (-v3 - v) / v2, (v3 - v) / v2
					if v4 > v5 then v4, v5 = v5, v4 end
					if v4 > maxValue then maxValue = v4 end
					if v5 < minValue then minValue = v5 end
					if maxValue > minValue then
						flag = false
						break
					end
				end
			end

			if flag and maxValue < minMaxValue then minMaxValue = maxValue end
		end
	end
	return minMaxValue
end

function Awakening:_open(key: string, p: number, p2: number, p3: number, p4: number, p5: number)
	self.openCache = self.openCache or {}
	local open = self.openCache[key]
	if not open and not self.grid then open = { 1, 0, 1 } end
	if not open then
		local c, front, laneR = self.C, self.front, self.laneR
		local sum = c + Vector3.yAxis * p5
		local maxValue = -1
		for _, v in ipairs({ 1, 0.82, 0.66, 0.5 }) do
			for _, v2 in ipairs({ 0, 0.12, 0.25 }) do
				for _, v3 in ipairs({ 1, -1, 0.5, -0.5, 0 }) do
					local sum2 = c + front * (p * p2 * v) + laneR * (p * p3 * v3 * v) + Vector3.yAxis * (p4 + p * v2)
					local result = self:_clear(sum, sum2)
					if result > maxValue then
						maxValue = result
						open = { v3, v2, v }
					end
					if result >= 0.999 then
						break
					end
				end
				if maxValue >= 0.999 then
					break
				end
			end
			if maxValue >= 0.999 then
				break
			end
		end
		self.openCache[key] = open
		self.openLog = (self.openLog or "") .. string.format("%s:%.2f/%s ", key, maxValue, table.concat(open, ","))
		if self.studio and Players.LocalPlayer then
			Players.LocalPlayer:SetAttribute("AwkOpenLog", self.openLog)
		end
	end
	return self.C
		+ self.front * (p * p2 * open[3])
		+ self.laneR * (p * p3 * open[1] * open[3])
		+ Vector3.yAxis * (p4 + p * open[2])
end

function Awakening:_shot(p: number)
	local t, creature = self.T, self.creature
	self.noUnblock = false
	local entry = t.Stage[1]
	local v = if entry then entry.at - entry.lead else t.Compress or t.Hero
	if not self.skipped and v > p then return self:_shotOpening(p) end
	local c, front, laneR = self.C, self.front, self.laneR
	local function at(p: number, p2: number, p3: number, p4: number)
		return c + front * (p * p2) + laneR * (p * p3) + Vector3.yAxis * p4
	end
	local product = creature.h0 * self:_scaleOf(#t.Stage)
	local lastShot, v2, v4, v5

	if self.skipped or t.Hero and t.Hero <= p then
		lastShot = "hero"
		v2, v4, v5 = self:_heroFrame(p)
	elseif t.RiderOn and t.RiderOn <= p then
		lastShot = "rider"
		self.noUnblock = true
		local seatCF = self:_seatCF()
		local riderA = self.riderA or self.ctx.actor
		local riderK = self.riderK or 1
		local position
		if riderA and riderA.cf and riderA.cf.Head then
			position = riderA.cf.Head.Position
		else
			position = seatCF.Position + Vector3.new(0, 3, 0) * riderK
		end

		local vector3 = Vector3.new(30, 6, 125)
		local vector3_2 = Vector3.new(0, -1.85 * riderK, 0)
		local v6 = if riderK > 2 then 34 else 13
		if self.studio then
			local function v3(attributeName): Vector3?
				local attribute = Players.LocalPlayer and Players.LocalPlayer:GetAttribute(attributeName)
				if type(attribute) ~= "string" then return nil end
				local match, match2, match3 = attribute:match("^([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)$")
				return if match then Vector3.new(tonumber(match), tonumber(match2), tonumber(match3)) else nil
			end

			vector3 = v3("DebugAwkRiderCam") or vector3
			local vector = v3("DebugAwkRiderLook")
			if vector then
				vector3_2 = Vector3.new(0, vector.X, vector.Y)
				v6 = vector.Z
			end
		end

		vector3 *= 1 - 0.06 * smooth(seg(p, t.RiderOn, t.Drop))
		v6 = lerp(v6, v6 * 1.55, smooth(seg(p, t.RiderOn + 1, t.Drop)))
		if not self.riderSide then
			self.riderSide = 1
			for _, riderSide in ipairs({ 1, -1 }) do
				local position2 = seatCF.Position
					+ seatCF.RightVector * (vector3.X * riderSide)
					+ Vector3.yAxis * vector3.Y
					+ seatCF.LookVector * vector3.Z
				if self:_clear(position, position2) >= 0.999 then
					self.riderSide = riderSide
					break
				end
			end
		end

		local position2 = seatCF.Position
			+ seatCF.RightVector * (vector3.X * self.riderSide)
			+ Vector3.yAxis * vector3.Y
			+ seatCF.LookVector * vector3.Z
		local position3 = position + seatCF.LookVector * vector3_2.Z + Vector3.yAxis * vector3_2.Y
		v2 = position2
		v4 = position3
		v5 = v6
		if p >= t.Drop + 0.2 then
			local smoothed = smooth(seg(p, t.Drop + 0.2, t.Hero))
			local smoothed2 = smooth(smoothed)

			local heroFrame, v7, v8 = self:_heroFrame(t.Hero)

			local vector3_3 = Vector3.new(position2.X - c.X, 0, position2.Z - c.Z)
			local v9 = if vector3_3.Magnitude > 1 then vector3_3.Unit else front
			v2 = position2:Lerp(heroFrame, smoothed2) + v9 * (math.sin(math.pi * smoothed2) * product * 0.45)
			v4 = position3:Lerp(v7, smooth(seg(p, t.Drop + 0.6, t.Hero)))
			v5 = lerp(v6, v8, smoothed2)
		end
	elseif t.Reveal and t.Reveal <= p then
		lastShot = "reveal"
		local difference = p - t.Reveal
		v2 = self:_open(
			"reveal",
			product,
			1.05 - 0.07 * smooth(math.min(difference / 2.3, 1)),
			0.42,
			product * 0.04 + 3,
			product * 0.46
		)

		local roar = AwakeningConfig.Visual.Roar
		local smoothed = smooth(seg(difference, 0.3, roar + 0.15))
		if not self.headBone then
			self.headBone = creature.model:FindFirstChild("head", true) or false
		end
		local v6
		if self.headBone and self.headBone:IsA("Bone") then
			v6 = self.headBone.TransformedWorldCFrame.Position
		else
			v6 = creature:Point(0.85)
		end
		v4 = (c + Vector3.yAxis * (product * 0.46)):Lerp(v6, smoothed)
		v5 = lerp(68, 42, smoothed)
	else
		local foundIndex = 1
		for i, v6 in ipairs(t.Stage) do
			if p >= v6.at - v6.lead then foundIndex = i end
		end
		local entry2 = t.Stage[foundIndex]
		local react = (AwakeningConfig.Stages[entry2.id] or {}).React or 0.75
		local kind = byId[entry2.id] or "wide"
		local product2 = creature.h0 * self:_scaleOf(foundIndex)
		local difference = p - entry2.at
		if kind == "titan" and difference > 1.5 then kind = "titanWide" end
		if t.Compress and t.Compress <= p then kind = "titanWide" end
		lastShot = entry2.id .. kind
		if kind == "low" then
			v5 = 72
			v4 = c + Vector3.yAxis * (math.tan(math.rad(v5 / 2 - 3)) * product2 * 0.58)
			v2 = self:_open(lastShot, product2, 0.58, 0.16, 3, (v4 - c).Y)
		elseif kind == "wide" then
			local difference2 = p - (entry2.at - entry2.lead)
			v2 = self:_open(lastShot, product2, 1.35, 0.3, product2 * 0.18, product2 * 0.47)
				+ laneR * (product2 * 0.015 * difference2)
			v4 = c + Vector3.yAxis * (product2 * 0.47)
			v5 = 54
		elseif kind == "climb" then
			local smoothed = smooth(seg(p, entry2.at - 0.05, entry2.at + react + 0.5))
			local lerped = lerp(4, product2 * 0.78, smoothed)
			v2 = self:_open(lastShot, product2, 0.55, 0.12, 4, product2 * 0.5) + Vector3.yAxis * (lerped - 4)
			v4 = c + Vector3.yAxis * math.min(lerped + product2 * 0.2, product2 * 0.95)
			v5 = 64
		elseif kind == "aerial" then
			local difference2 = p - (entry2.at - entry2.lead)
			v2 = self:_open(lastShot, product2, 1.3, -0.45, product2 * 0.6, product2 * 0.45)
				+ front * (-product2 * 0.01 * difference2)
			v4 = c + Vector3.yAxis * (product2 * 0.45)
			v5 = 56
		elseif kind == "titan" then
			local smoothed = smooth(seg(p, entry2.at - 0.15, entry2.at + 1.35))
			v2 = self:_open(lastShot, product2, 0.4, 0.1, 4, product2 * 0.5)
			v4 = c + Vector3.yAxis * lerp(product2 * 0.08, product2 * 0.92, smoothed)
			v5 = 76
		else
			local clamped = math.max(0, p - entry2.at - 1.5)
			v2 = self:_open(
				"titanWide",
				product2,
				1.45 - 0.04 * smooth(math.min(clamped / 4, 1)),
				0.3,
				product2 * 0.12,
				product2 * 0.46
			)
			v4 = c + Vector3.yAxis * (product2 * 0.46)
			v5 = 58
		end
	end
	local flag = lastShot ~= self.lastShot
	self.lastShot = lastShot
	return v2, v4, v5, flag
end

function Awakening:Step(p: number, p2: number)
	local ctx = self.ctx
	if self.failedBuild then
		if not self.skipped then Common.Skip(self) end
		return Common.Step(self, p, p2)
	end
	if self.skipped then return self:_heroOnly(p2) end
	local now, hitStop = self:_tau(p)
	local t = self.T

	if hitStop then
		if not self.stopOn then
			self.stopOn = true
			for _, track in pairs(self.creature.tracks) do
				pcall(function()
					if track.IsPlaying then track:AdjustSpeed(0) end
				end)
			end
		end
	elseif self.stopOn then
		self.stopOn = false
		for _, track in pairs(self.creature.tracks) do
			pcall(function()
				if track.IsPlaying then track:AdjustSpeed(1) end
			end)
		end
	end

	local debugAwkFrame = self.studio
		and Players.LocalPlayer
		and Players.LocalPlayer:GetAttribute("DebugAwkFrame") == true
	if self.frame.on and (not self.frameUntil or os.clock() >= self.frameUntil) and not debugAwkFrame then
		self.frame:Hide()
		self.highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		self.washSil = false
		DivineFx.flash(ctx.gui, Color3.new(1, 1, 1), 0.35, 0.18)
	end

	local v = if hitStop then 0 else p2

	if hitStop then
		self:_stages(now, 0)
		self:_universe(now, 0)
	else
		self.now = now
		self:_once("stageIn", true, function() self:_stageIn(false) end)
		self:_actor(now, v)
		self:_energy(now)
		self:_opening(now, v)
		self:_stages(now, v)
		self:_universe(now, v)
		self:_rider(now, v)
		self:_halo(now)
		self.ground:Step(now, v)
	end
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end

	self.flash *= math.exp(-p2 * 9)
	if self.tintT then local _ = math.max(0, 0.35 * (1 - (os.clock() - self.tintT) / 0.6)) end
	local rift = smooth(seg(now, t.Rift, t.Rift + 0.4)) * (1 - smooth(seg(now, t.Impact, t.Impact + 0.8)))
	self.sky:Step({
		rift = rift, rays = rift * smooth(seg(now, t.EggShow, t.FallStart + 0.3)), air = 0, vivid = 0,
		flash = (if self.reduced then self.flash * 0.3 else self.flash) * (self.stage and self.stage.on and 0 or 1), tintK = 0, white = 0,
	}, ctx.cam.cam)
	if t.Card and now >= t.Card then self:_card() end

	if hitStop then
		ctx.cam:Apply(ctx.cam.pos, ctx.cam.look, ctx.cam.fov, 0, 1, self.gy + 0.9)
	else
		local shot, origin, v2, v3 = self:_shot(now)
		if not self.noUnblock then shot = self:_unblock(shot, origin) end
		if v3 then
			ctx.cam:Snap(shot, origin, v2)
		end

		ctx.cam:Apply(
			shot,
			origin,
			v2,
			p2,
			if self.lastShot == "rider" then 24 elseif now >= t.Hero then 5 else 9,
			self.gy + 0.9
		)
	end

	if ctx.cam.fov < 30 then ctx.cam.cam.FieldOfView = math.max(1, ctx.cam.fov) end
	self:_weatherStep(now)
	self:_stageStep(p2)
	if self.frame.on then self.frame:Place(ctx.cam.cam) end
	if self.punchT and not self.reduced then
		local elapsed = os.clock() - self.punchT
		local v2 = if elapsed < 0.04 then elapsed / 0.04 else math.exp(-(elapsed - 0.04) * 7)
		ctx.cam.cam.FieldOfView = math.clamp(
			ctx.cam.cam.FieldOfView - self.punchA * v2 * math.min(1, ctx.cam.cam.FieldOfView / 40),
			1,
			100
		)
	end
end

function Awakening:_card()
	if self.cardTried then return end
	self.cardTried = true
	local ctx, hatch = self.ctx, self.ctx.hatch
	local m = self.m
	self.ui:ClearCallout(0.2)
	self.ui:HideChip()
	local stage = AwakeningConfig.Stages[m.Size]
	local visual = AwakeningConfig.Visuals[m.Visual]
	local size = MutationConfig.GetSize(m.Size)
	local success, result = pcall(PetConfig.Get, hatch.PetId)
	local name =
		if success and result and result.DisplayName then result.DisplayName else hatch.Name or "Mystery Animal"
	local incomeFinal = if type(m.Income) == "number"
		then "$" .. require(Shared:WaitForChild("NumberFormat")).Abbreviate(m.Income) .. "/s"
		else ""
	local v = stage and stage.Signature and visual ~= nil
	local lastTime = 0
	local v2
	local success2, result2 = pcall(function()
		return self.ui:Final({
			layout = RewardCard.Layout(),
			label = if v then AwakeningConfig.FinalLabel.Exceptional else AwakeningConfig.FinalLabel.Default,
			rarity = string.upper(tostring(hatch.Rarity or "")) .. "!!",
			rarityColors = { Color3.fromRGB(255, 255, 230), Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 150, 40) },
			stroke = Color3.fromRGB(80, 30, 0),
			odds = self.odds.combined,
			name = name,
			nameColors = { Color3.new(1, 1, 1), Color3.new(1, 1, 1), Color3.fromRGB(255, 230, 160) },
			nameStroke = Color3.fromRGB(60, 24, 0),
			sizeDef = if stage
				then {
					text = stage.Label .. "  ×" .. tostring(size.Scale),
					colors = { stage.Light, stage.Color },
					stroke = stage.Deep,
					new = m.NewSize == true,
				}
				else nil,
			visualDef = if visual
				then { text = visual.Label, colors = visual.Colors, stroke = visual.Deep, new = m.NewVisual == true }
				else nil,
			speciesNew = hatch.IsNew == true,
			incomeValue = m.Income, incomeFinal = incomeFinal, countText = RewardCard.CountText,
			preview = hatch.Preview == true,
			onLetter = function(p: number, _)
				local list = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19 }
				self:_sfx("aTick", { speed = 2 ^ (list[math.min(p, #list)] / 12), vol = 0.9 })
			end,
			onWord = function()
				self:_note(7, 0.5)

				local viewportSize = Workspace.CurrentCamera.ViewportSize
				self.ui:Confetti(
					if self.lite then 35 else 70,
					Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.165)
				)
				self.ui:EdgeTint(Color3.fromRGB(255, 214, 90), 0.4, 0.6)
				v2 = nil
			end,
			onTick = function(dt)
				if v2 and v2.Volume < 0.01 then ctx.sfx:Ramp(v2, 0.28, 0.1) end

				local now = os.clock()
				if now - lastTime >= 0.085 then
					lastTime = now
					self:_sfx("aTick", { speed = 2 ^ (math.floor(dt * 12) / 12), vol = 0.5 + 0.3 * dt })
				end
			end,
			onOdds = function()
				if v2 then
					ctx.sfx:Fade(v2, 0.08)
					v2 = nil
				end
				self:_sfx("aChime", { vol = 2.4 })

				local viewportSize = Workspace.CurrentCamera.ViewportSize
				self.ui:Confetti(
					if self.lite then 25 else 50,
					Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.268)
				)
			end,
			onIncome = function() self:_sfx("aTick", { vol = 0.6 }) end,
			onIncomeLand = function() self:_note(12, 0.4) end,
		})
	end)
	if success2 then
		self.card = result2
	else
		warn("[HatchCine.Awakening] final card failed:", result2)
	end
end

function Awakening:_heroOnly(p: number)
	local ctx, t = self.ctx, self.T
	self.heroT = (self.heroT or 0) + p
	local riderLightT = t.Hero + 1.5 + self.heroT
	self:_actor(riderLightT, p)
	self.creature:SetScale(self:_scaleOf(#t.Stage) * self.sigma)
	self.sky:Step({ rift = 0, rays = 0, air = 0, vivid = 0, flash = 0, white = 0 }, ctx.cam.cam)
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end
	self:_rider(riderLightT, p)
	self:_halo(riderLightT)
	self:_card()
	local shot, origin, v = self:_shot(riderLightT)
	if not self.noUnblock then shot = self:_unblock(shot, origin) end

	if not self.heroSnapped or self.heroLens and not self.heroSnapLens then
		self.heroSnapped, self.heroSnapLens = true, self.heroLens ~= nil
		ctx.cam:Snap(shot, origin, v)
	end
	ctx.cam:Apply(shot, origin, v, p, 5, self.gy + 0.9)
	self:_weatherStep(riderLightT)
	self:_stageStep(p)
end

function Awakening:Skip()
	if self.skipped then return end
	if self.failedBuild then return Common.Skip(self) end
	self.skipped = true
	self.crushed = true
	self.riderForce = true
	local ctx = self.ctx
	self:_energy(0)
	self:_buildOccluders()
	self:_heroSearch()
	self.creature.model:PivotTo(self.feet2)
	ctx.sfx:StopAll(0.15)
	if self.egg then
		pcall(self.egg.Destroy, self.egg)
		self.egg = nil
	end
	self.bolts:Clear()
	self.ground:Clear()
	self.frame:Hide()
	self.highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	self.washSil = false
	self.ui:ClearCallout(0.1)
	self.ui:EndCompress()
	self.trailE.Rate, self.sparkE.Rate, self.pourE.Rate, self.chargeE.Rate = 0, 0, 0, 0
	self.pourE:Clear()
	for _, hbeam in ipairs(self.hbeams) do
		hbeam.beam.Enabled = false
	end
	for _, track in pairs(self.creature.tracks) do
		pcall(function()
			if track.IsPlaying then track:AdjustSpeed(1) end
		end)
	end
	self.highlight.FillTransparency, self.highlight.OutlineTransparency = 1, 0.75
	self.heartLight.Brightness = 1
	self.white = 0
	self.creature:Show()
	self.creature:SetScale(self:_scaleOf(#self.T.Stage) * self.sigma)
	if self.m and self.m.Visual and self.m.Visual ~= "Normal" then
		self.creature:ApplyVisual(self.m.Visual)
	end
	self.revealT = self.revealT or self.T.Hero - 1

	self:_sfx("aBoom", { vol = 1.6 })
	self:_note(12, 0.5)
	self:_startPad()
	self:_skipToStage()

	self:_heroOnly(0)
end

function Awakening:Busy()
	if self.failedBuild then return Common.Busy(self) end
	if self.card then return self.card.Busy() end
	return not self.cardTried
end

function Awakening:EndFx()
	if self.failedBuild then return Common.EndFx(self) end
	if self.ui then self.ui:Shrink() end
end

function Awakening:Destroy()
	self.dead = true
	pcall(function() self:_stageOff() end)
	if self.ctx and self.ctx.sfx then self.ctx.sfx.remap = nil end
	if self.ui then pcall(function() self.ui:Destroy() end) end
	if self.frame then pcall(function() self.frame:Hide() end) end
	if self.bolts then pcall(function() self.bolts:Clear() end) end
	if self.ground then pcall(function() self.ground:Destroy() end) end
	if self.sky then pcall(function() self.sky:Destroy() end) end
	if self.egg then pcall(function() self.egg:Destroy() end) end
	if self.creature then pcall(function() self.creature:Destroy() end) end
	if self.group then pcall(function() self.group:Destroy() end) end
	if self.highlight then pcall(function() self.highlight:Destroy() end) end
	Common.Destroy(self)
end

return Awakening