local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = require(script.Parent:WaitForChild("Common"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local DivineEgg = require(script.Parent:WaitForChild("DivineEgg"))
local DivineSky = require(script.Parent:WaitForChild("DivineSky"))
local DivineCreature = require(script.Parent:WaitForChild("DivineCreature"))
local DivineStorm = require(script.Parent:WaitForChild("DivineStorm"))
local DivineActs = require(script.Parent:WaitForChild("DivineActs"))
local DivineShots = require(script.Parent:WaitForChild("DivineShots"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DivineCineConfig = require(Shared:WaitForChild("DivineCineConfig"))
local HatchCineConfig = require(Shared:WaitForChild("HatchCineConfig"))

local Divine = setmetatable({}, { __index = Common })
Divine.__index = Divine
for k, divineAct in pairs(DivineActs) do
	Divine[k] = divineAct
end
for k, divineShot in pairs(DivineShots) do
	Divine[k] = divineShot
end

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local smooth, seg, lerp = DivineFx.smooth, DivineFx.seg, DivineFx.lerp

local bank = {
	dvGround = { id = 9118641124, vol = 0.32, start = 1 },
	dvStormWind = { id = 9125742262, vol = 0.42, speed = 0.9 },
	dvStorm = { id = 9120015808, vol = 0.55, start = 6.9, hits = { 7.49, 8.13, 9.13 } },
	dvSkyBolt = { id = 9116274980, vol = 0.5, start = 0.24 },
	dvHeaven = { id = 9114791989, vol = 0.45 },
	dvEggReveal = { id = 9043340893, vol = 0.42, start = 0.12 },
	dvFallRise = { id = 9040281024, vol = 0.45, peak = 4.12 },
	dvFallStop = { id = 1837834264, vol = 0.42, stop = 3.92 },

	dvImpactHit = { id = 9039276121, vol = 0.85, start = 0.08 },
	dvImpactBoom = { id = 1841354531, vol = 0.85, start = 0.32 },
	dvImpactSub = { id = 9119661511, vol = 0.9, start = 0.12 },
	dvImpactSlam = { id = 1841318075, vol = 1, start = 0.07 },
	dvImpactDeep = { id = 9125484526, vol = 1.15 },
	dvImpactLow = { id = 9113435763, vol = 1.1, start = 0.11 },
	dvImpactRuin = { id = 1843519644, vol = 0.9, start = 0.37 },
	dvImpactRumble = { id = 9043339734, vol = 0.6, start = 0.09, speed = 0.82, maxLen = 4.5, fade = 1.6 },
	dvSkyCrack = { id = 9120021237, vol = 0.55, start = 5.4 },
	dvDistant = { id = 9039690945, vol = 0.34, start = 7.9 },
	dvDebris = { id = 9125882559, vol = 0.3, start = 0.34, jitter = 0.25, maxLen = 1.1, fade = 0.3 },

	dvHeartLub = { id = 9119872797, vol = 0.8, start = 0.03, speed = 0.9 },
	dvHeartDub = { id = 9119872772, vol = 0.62, start = 0.03, speed = 0.82 },
	dvHeartSub = { id = 9119874551, vol = 0.5, start = 0.03, speed = 0.6 },
	dvMystery = { id = 9114791988, vol = 0.3 },
	dvGrowl = { id = 9113971531, vol = 0.8, start = 0.05, speed = 0.7 },

	dvShell1 = { id = 9120801590, vol = 0.95, start = 0.05, maxLen = 1.1, fade = 0.3 },
	dvShell1G = { id = 9118762653, vol = 3, start = 2.26, maxLen = 0.9, fade = 0.3 },
	dvShell2 = { id = 9120259134, vol = 2, start = 1.58, maxLen = 0.9, fade = 0.3 },
	dvShell2G = { id = 9125611312, vol = 0.9, start = 0.8, maxLen = 1.6, fade = 0.4 },
	dvShell3 = { id = 9126241702, vol = 2.1, start = 0.66, maxLen = 1.3, fade = 0.35 },
	dvShell3G = { id = 9118763679, vol = 2.3, start = 2.07, maxLen = 0.95, fade = 0.3 },
	dvShell4 = { id = 9120965080, vol = 1.45, start = 0.06 },
	dvShell5 = { id = 9120799987, vol = 2.5, start = 2.26, maxLen = 0.6, fade = 0.15 },
	dvSurge = { id = 9114340009, vol = 0.36, start = 1.75, maxLen = 2.4, fade = 0.6 },
	dvArcs = { id = 9114343926, vol = 0.6, start = 1.7 },
	dvToSilence = { id = 1837834342, vol = 0.45, stop = 3.72 },

	dvHatchStab = { id = 9040287229, vol = 1.5, start = 0.7, maxLen = 1.8, fade = 0.7 },
	dvHatchHit = { id = 1846902250, vol = 1.3, start = 0.05 },
	dvHatchBoom = { id = 105960967482253, vol = 1.1, start = 0.07 },
	dvHatchGong = { id = 9046655778, vol = 0.9, start = 0.04, maxLen = 7, fade = 2.5 },
	dvEmerge = { id = 9119608746, vol = 0.55, start = 1.5 },
	dvEyes = { id = 9114369623, vol = 0.5, start = 0.2 },
	dvBreath = { id = 9120044133, vol = 0.42, start = 0.3, speed = 0.72 },
	dvMarch = { id = 1841354553, vol = 0.45, start = 0.3, maxLen = 1.9, fade = 0.2 },
	dvRaise = { id = 9042217497, vol = 1, start = 0.08 },
	dvThrust = {
		id = 9126234246,
		vol = 0.45,
		peak = 0.68,
	},
	dvHymn = { id = 1848113588, vol = 1.7, drop = 7.55, duck = 1.15, ride = 1.45, hero = 0.95 },
	dvDropBoom = { id = 1841354529, vol = 0.5, start = 0.13 },
	dvGoldThunder = { id = 9120021259, vol = 0.45, start = 3.38 },
	dvFinal = { id = 9120750794, vol = 0.6, start = 1.42 },
}
Divine.Bank = bank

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
	ready = {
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
	tense = {
		Root = Euler(-2),
		Waist = Euler(-6),
		Neck = Euler(2),
		RightShoulder = Euler(58, 0, 16),
		RightElbow = Euler(40),
		LeftShoulder = Euler(6, 0, -30),
		LeftElbow = Euler(42),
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
	awe = {
		Root = Euler(5),
		Waist = Euler(12),
		Neck = Euler(10),
		RightShoulder = Euler(-6, 0, 30),
		RightElbow = Euler(20),
		LeftShoulder = Euler(-6, 0, -30),
		LeftElbow = Euler(20),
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
	return vector3:Lerp(vector3_2, smooth(value)) + Vector3.yAxis * math.sin(math.pi * math.clamp(value, 0, 1)) * dt
end

local function env(lastHit: number, env2)
	if lastHit <= env2[1] then return env2[2] end
	for i = 3, #env2, 2 do
		if lastHit <= env2[i] then
			local v = (lastHit - env2[i - 2]) / (env2[i] - env2[i - 2])
			v = v * v * (3 - v * 2)
			return env2[i - 1] + (env2[i + 1] - env2[i - 1]) * v
		end
	end
	return env2[#env2]
end

local function isLite()
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local savedQualityLevel = 10
	pcall(function()
		savedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return v or savedQualityLevel > 0 and savedQualityLevel <= 4
end

function Divine.Prewarm()
	local divine = HatchCineConfig.Divine
	if divine then pcall(DivineEgg.Prebuild, divine.EggHeight) end
end

function Divine.new(p)
	local common = Common.new(p)
	setmetatable(common, Divine)
	local success, result = pcall(function() common:_build() end)
	if not success then
		warn("[HatchCine.Divine] scene could not be built, using the plain reveal:", result)
		common.failedBuild = true
	end
	return common
end

function Divine:_build()
	local ctx = self.ctx
	local cfg = ctx.cfg
	local faceIn, fwd = self.faceIn, ctx.fwd
	self.rng = Random.new()
	self.gold = cfg.Gold or Color3.fromRGB(255, 200, 80)
	self.lite = isLite() or ctx.forceLite == true
	self.reduced = ctx.cam ~= nil and ctx.cam.reduced == true
	self.cre, self.creStandIn = DivineCineConfig.For(ctx.hatch)
	self.now = 0

	self.Pb = self.Pg - faceIn * 1.7
	self.Pp = self.Pb - faceIn * 1.5 + fwd * 0.2
	local vector = self.Pp + faceIn * 1.4
	self.eggGround = Vector3.new(vector.X, self:_groundY(vector), vector.Z)
	self.skyTop = self.eggGround + Vector3.yAxis * cfg.SkyHeight
	self.eggYaw = CFrame.lookAt(Vector3.zero, -fwd)
	self.turnSign = if (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(90)) * faceIn):Dot(-fwd) >= 0 then 1 else -1
	self.crackDir = CFrame.fromAxisAngle(Vector3.yAxis, -1.35) * -fwd

	local clone = table.clone(bank)
	local roar = self.cre.Roar
	self.roarN = 0
	if roar and type(roar.layers) == "table" then
		for roarN, layer in ipairs(roar.layers) do
			clone["dvRoar" .. roarN] = {
				id = layer.id,
				vol = layer.vol or 0.7,
				speed = layer.speed or 1,
				start = layer.start,
			}
			self.roarN = roarN
		end
	elseif roar and roar.id then
		clone.dvRoar = {
			id = roar.id,
			vol = roar.vol or 0.7,
			speed = roar.speed or 1,
			start = if (roar.skip or 0) > 0 then roar.skip else nil,
		}
	end

	local beast = self.cre.Beast
	if beast and type(beast.Sounds) == "table" then
		for k, sound in pairs(beast.Sounds) do
			clone["bx" .. k] = {
				id = sound.id,
				vol = sound.vol or 0.6,
				speed = sound.speed or 1,
				start = sound.start,
				maxLen = sound.maxLen,
				fade = sound.fade,
			}
		end
	end
	if ctx.sfx and ctx.sfx.Extend then ctx.sfx:Extend(clone) end
	local divineCineGroup = Instance.new("SoundGroup")
	divineCineGroup.Name = "DivineCineGroup"
	divineCineGroup.Parent = SoundService
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.HighGain, equalizerSoundEffect.MidGain, equalizerSoundEffect.LowGain = 0, 0, 0
	equalizerSoundEffect.Priority = 10
	equalizerSoundEffect.Parent = divineCineGroup

	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Threshold = -7
	compressorSoundEffect.Ratio = 5
	compressorSoundEffect.Attack = 0.003
	compressorSoundEffect.Release = 0.2
	compressorSoundEffect.GainMakeup = 0
	compressorSoundEffect.Priority = 1
	compressorSoundEffect.Parent = divineCineGroup
	self.group = divineCineGroup
	self.eq = equalizerSoundEffect

	self.egg = DivineEgg.new(ctx.folder, cfg.EggHeight, { lite = self.lite })
	self.egg:PrepareCracks(self.eggYaw:VectorToObjectSpace(self.crackDir))
	self.eggRest = self.eggGround + Vector3.yAxis * (self.egg.h / 2)
	self.eggCenter = self.eggRest + Vector3.yAxis * (cfg.SkyHeight + 4)
	self.sky = DivineSky.new(ctx.folder, self.eggGround, cfg.SkyHeight, cfg.PortalRadius, {
		lite = self.lite,
		celestial = self.celestial,
	})
	self.creature = DivineCreature.new(self.cre, {
		parent = ctx.folder,
		origin = self.eggGround,
		toCam = -fwd,
		hatch = ctx.hatch,
		lite = self.lite,
	})
	self.cst = {}
	self:setup()
	self:build()

	local success, result = pcall(DivineStorm.new, self)
	if success then
		self.storm = result
	else
		warn("[HatchCine.Divine] storm layer unavailable:", result)
	end

	local beats = cfg.Beats
	self.envs = {
		swirl = { cfg.SkySwirl, 0, cfg.SkySwirl + 2.4, 1 },
		distort = { cfg.Distort, 0, cfg.Distort + 0.8, 1 },
		open = { cfg.SkyOpen, 0, cfg.SkyOpenEnd, 1 },

		glow = {
			cfg.SkyOpen,
			0,
			cfg.SkyOpenEnd,
			1,
			cfg.Impact,
			1,
			cfg.Impact + 1.5,
			0.35,
			beats[5],
			0.4,
			cfg.Silence,
			0.85,
			cfg.Hatch,
			0.9,
			cfg.Hatch + 0.2,
			1,
			cfg.Drop + 0.3,
			1,
			cfg.HeroStart + 1.2,
			0.55,
		},
		gold = {
			cfg.SkyGold,
			0,
			cfg.SkyOpenEnd,
			0.75,
			cfg.Impact,
			0.9,
			cfg.Impact + 1.2,
			0.3,
			beats[3],
			0.3,
			cfg.Silence,
			0.6,
			cfg.Hatch,
			0.6,
			cfg.Hatch + 0.3,
			1,
			cfg.Drop + 0.3,
			1,
			cfg.HeroStart + 1.2,
			0.45,
		},
		rays = {
			cfg.SkyOpen + 0.4,
			0,
			cfg.SkyOpenEnd + 0.3,
			1,
			cfg.Impact,
			1,
			cfg.Impact + 1.5,
			0.25,
			beats[5],
			0.3,
			cfg.Silence,
			0.6,
			cfg.Hatch,
			0.6,
			cfg.Hatch + 0.3,
			1,
			cfg.Drop + 0.3,
			1,
			cfg.HeroStart + 1.2,
			0.3,
		},
		rings = {
			cfg.SkyOpen + 0.6,
			0,
			cfg.SkyOpenEnd,
			1,
			cfg.Impact,
			1,
			cfg.Impact + 1.5,
			0.3,
			beats[4],
			0.3,
			cfg.Silence,
			0.8,
			cfg.Hatch + 0.3,
			1,
			cfg.Drop + 0.3,
			1,
			cfg.HeroStart + 1.2,
			0.3,
		},
		motes = {
			cfg.SkyOpen + 0.8,
			0,
			cfg.SkyOpenEnd + 0.4,
			1,
			cfg.Impact,
			1,
			cfg.Impact + 1.5,
			0.4,
			cfg.Hatch,
			0.5,
			cfg.Hatch + 0.5,
			1,
		},
		arcs = {
			cfg.SkyOpen + 0.3,
			0,
			cfg.SkyOpenEnd,
			0.6,
			cfg.Realize,
			1,
			cfg.Impact,
			1,
			cfg.Impact + 0.3,
			0,
			beats[5],
			0,
			cfg.Silence - 0.1,
			0.7,
			cfg.Silence,
			0,
			cfg.Hatch,
			0,
			cfg.Hatch + 0.2,
			0.8,
			cfg.Drop,
			0.6,
			cfg.Drop + 0.1,
			1,
			cfg.HeroStart + 1,
			0.15,
		},
		storm = {
			cfg.SkySwirl,
			0.15,
			cfg.SkyOpenEnd,
			0.5,
			cfg.Realize,
			0.6,
			cfg.Impact,
			1,
			cfg.Impact + 1,
			0.1,
			beats[3],
			0.2,
			cfg.Silence - 0.05,
			0.9,
			cfg.Silence,
			0.02,
			cfg.Hatch,
			0.02,
			cfg.Hatch + 0.15,
			1,
			cfg.HeroStart + 1,
			0.25,
		},
		pillar = {
			cfg.Hatch,
			0,
			cfg.Hatch + 0.12,
			1,
			cfg.Hatch + 1.2,
			0.8,
			cfg.Drop + 0.3,
			0.7,
			cfg.HeroStart + 1.2,
			0.2,
		},
		dim = {
			cfg.Impact,
			0,
			cfg.Impact + 0.4,
			0.5,
			beats[1],
			0.3,
			beats[3],
			0.1,
			cfg.Silence - 0.1,
			0,
			cfg.Silence + 0.1,
			0.35,
			cfg.Hatch,
			0.35,
			cfg.Hatch + 0.1,
			0,
		},

		dark = { cfg.SkySwirl - 0.2, 0, cfg.SkyOpen, 1, cfg.Hatch, 1, cfg.Hatch + 1.5, 0 },
	}

	if ctx.spear and ctx.spear.StartIdleVfx then pcall(ctx.spear.StartIdleVfx, ctx.spear) end
end

function Divine:_riderLight(riderLightT: number)
	local actor = self.ctx.actor
	local _cfg = self.ctx.cfg
	if not actor or not actor.model or not self.riderShown then return end
	if not self.riderKey then
		local upperTorso = actor.parts and (actor.parts.UpperTorso or actor.parts.Torso)
		if upperTorso then
			local divineRiderKey = Instance.new("PointLight")
			divineRiderKey.Name = "DivineRiderKey"
			divineRiderKey.Color = Color3.fromRGB(255, 242, 224)
			divineRiderKey.Range = 9
			divineRiderKey.Brightness = 0
			divineRiderKey.Shadows = false
			divineRiderKey.Parent = upperTorso
			self.riderKey = divineRiderKey
		end
		local divineRiderOutline = Instance.new("Highlight")
		divineRiderOutline.Name = "DivineRiderOutline"
		divineRiderOutline.FillTransparency = 1
		divineRiderOutline.OutlineColor = Color3.fromRGB(34, 24, 12)
		divineRiderOutline.OutlineTransparency = 1
		divineRiderOutline.DepthMode = Enum.HighlightDepthMode.Occluded
		divineRiderOutline.Parent = actor.model
		self.riderOutline = divineRiderOutline
		self.riderLightT = riderLightT
	end
	local smoothed
	if self.skipped then
		smoothed = 1
	else
		smoothed = smooth(seg(riderLightT, self.riderLightT or riderLightT, (self.riderLightT or riderLightT) + 0.8))
	end
	if self.riderKey then self.riderKey.Brightness = 1.4 * smoothed end
	if self.riderOutline then self.riderOutline.OutlineTransparency = 1 - 0.5 * smoothed end
end

function Divine:_sfx(p: string, p2)
	local result = self.ctx.sfx:Play(p, p2)
	if result and self.group then result.SoundGroup = self.group end
	return result
end

function Divine:_actor(now: number, p: number)
	local ctx = self.ctx
	local actor, spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	if self.crushed or now < cfg.JumpStart then return end
	local faceIn, sideR = self.faceIn, self.sideR
	local position = self.H0.Position + self.gripOff
	if actor.hidden then actor:Show() end
	if now < cfg.Land then
		self:_once("jump", true, function() sfx:Play("jump") end)
		self:_once("cloth1", now >= cfg.JumpStart + 0.3, function() sfx:Play("cloth") end)
		local alpha = seg(now, cfg.JumpStart, cfg.Land)
		local position2 = self:_rootAt(self.Pl, faceIn, 0).Position
		local vector3 = Vector3.new(self.Ps.X, position2.Y + 5, self.Ps.Z)
		local position3 = vector3:Lerp(position2, alpha) + Vector3.yAxis * (19.2 * alpha * (1 - alpha))
		actor:SetPose(
			CFrame.lookAt(position3, position3 + faceIn) * CFrame.Angles(math.rad(-10 * (1 - alpha)), 0, 0),
			blend(v.tuck, v.reachAir, smooth((alpha - 0.4) / 0.55))
		)
		self:_look(position, 0.4 + 0.6 * smooth(alpha), p)
	elseif now < cfg.StepStart then
		local seg2 = seg(now, cfg.Land, cfg.RecoverEnd)
		local v2 = if seg2 < 0.25 then 0.95 * smooth(seg2 / 0.25) else 0.95 - 0.8 * smooth((seg2 - 0.25) / 0.75)
		actor:SetPose(self:_rootAt(self.Pl, faceIn, v2), blend(v.landCrouch, v.ready, smooth((seg2 - 0.3) / 0.7)))
		self:_look(position, 1, p)
		local stance, v3 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		self:_feet(stance, v3, faceIn, smooth((now - cfg.Land) / 0.06))
		self:_once("land", true, function()
			sfx:Play("land")
			sfx:Play("landThud")
			self:_dustAt(self.Pl, 16, 1.8)
			self:_ringAt(self.Pl, 6)
			ctx.cam:Shake(0.13, 0.3)
		end)
	elseif now < cfg.ReachStart then
		local seg2 = seg(now, cfg.StepStart, cfg.StepEnd)
		local lerped = self.Pl:Lerp(self.Pg, smooth(seg2))
		actor:SetPose(self:_rootAt(lerped, faceIn, math.sin(2 * math.pi * seg2) * 0.05 + 0.15), v.ready)
		self:_look(position, 1, p)
		local stance, v2 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		local stance2, v3 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		self:_feet(stepFoot(stance, stance2, seg2 * 2, 0.35), stepFoot(v2, v3, seg2 * 2 - 1, 0.35), faceIn, 1)
		self:_once("step1", seg2 > 0.2, function() sfx:Play("step") end)
		self:_once("step2", seg2 > 0.7, function() sfx:Play("step") end)
	elseif now < cfg.StepBack then
		local smoothed = smooth(seg(now, cfg.ReachStart, cfg.Rumble + 0.1))
		local smoothed2 = smooth(seg(now, cfg.Rumble, cfg.Rumble + 0.18))
		local smoothed3 = smooth(seg(now, cfg.Withdraw, cfg.WithdrawEnd))
		local smoothed4 = smooth(seg(now, cfg.LookUp, cfg.LookUp + 0.6))
		local result = blend(v.ready, v.reachOne, smoothed * 0.9)
		result = blend(result, v.tense, smoothed2)
		result = blend(result, v.withdraw, smoothed3)
		result = blend(result, v.wary, smoothed4)
		local sum = 0.15 + 0.22 * smoothed * (1 - smoothed3) + 0.1 * smoothed2 * (1 - smoothed3)
		local v2
		if cfg.Rumble <= now then
			v2 = Vector3.new(math.sin(now * 43), 0, math.cos(now * 39)) * 0.012
		else
			v2 = Vector3.zero
		end
		actor:SetPose(self:_rootAt(self.Pg, faceIn, sum) + v2, result)

		local v3
		if now < cfg.Rumble then
			v3 = position
		elseif now < cfg.Withdraw then
			v3 = self.Pg + faceIn * 3 - sideR * 2.6 + Vector3.yAxis
		elseif now < cfg.GlanceLeft then
			v3 = Vector3.new(ctx.G.X, self.gy + 0.4, ctx.G.Z) + faceIn * 3 - sideR * 1.2
		elseif now < cfg.GlanceSpear then
			v3 = self.Pg - sideR * 9 + faceIn * 2 + Vector3.new(0, 4.2, 0)
		elseif now < cfg.LookUp then
			v3 = position
		else
			v3 = self.skyTop
		end
		self:_look(v3, 1, p)
		local stance, v4 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		self:_feet(stance, v4, faceIn, 1)
		local product = smoothed * 0.9 * (1 - smoothed2 * 0.25) * (1 - smoothed3)
		if product > 0.01 then
			actor:ArmIK(
				"Right",
				position - faceIn * 0.42,
				-faceIn * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0),
				product
			)
		end
		self:_once("cloth2", now >= cfg.ReachStart + 0.1, function() sfx:Play("cloth") end)
	elseif now < cfg.Realize then
		local seg2 = seg(now, cfg.StepBack, cfg.StepBackEnd)
		local lerped = self.Pg:Lerp(self.Pb, smooth(seg2))
		local result = blend(v.wary, v.awe, smooth(seg(now, cfg.SkyOpen, cfg.SkyOpen + 0.8)))
		result = blend(result, v.shade, smooth(seg(now, cfg.EggReveal - 0.25, cfg.EggReveal + 0.35)))
		result.Waist = (result.Waist or identity) * Euler(math.sin(now * 2.6) * 1.6)
		actor:SetPose(
			self:_rootAt(lerped, faceIn, math.sin(2 * math.pi * seg2) * 0.04 + 0.12)
				+ Vector3.new(math.sin(now * 43), 0, math.cos(now * 39)) * 0.012,
			result
		)
		self:_look(if cfg.EggReveal <= now then self.eggCenter else self.skyTop, 1, p)
		local stance, v2 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		local stance2, v3 = self:_stance(self.Pb, faceIn, 1.4, 0.2)
		self:_feet(stepFoot(stance, stance2, seg2 * 2 - 1, 0.3), stepFoot(v2, v3, seg2 * 2, 0.3), faceIn, 1)
		self:_once("back1", seg2 > 0.25, function() sfx:Play("step") end)
		self:_once("back2", seg2 > 0.75, function() sfx:Play("step") end)
	else
		local smoothed = smooth(seg(now, cfg.Realize, cfg.Realize + 0.2))
		local seg2 = seg(now, cfg.PanicStep, cfg.HandsUp)
		local smoothed2 = smooth(seg(now, cfg.HandsUp, cfg.HandsUp + 0.22))
		local smoothed3 = smooth(seg(now, cfg.TurnRun, cfg.Impact))
		local result = blend(v.shade, v.alarm, smoothed)
		if seg2 > 0 and smoothed2 < 1 then
			local v2 = math.sin(math.pi * seg2) * 34
			result.RightShoulder = (result.RightShoulder or identity) * Euler(v2 * math.sin(now * 19), 0, 0)
			result.LeftShoulder = (result.LeftShoulder or identity) * Euler(-v2 * math.sin(now * 19), 0, 0)
		end
		result = blend(result, v.handsUp, smoothed2)
		result = blend(result, v.run, smoothed3)
		local lerped = self.Pb:Lerp(self.Pp, smooth(seg2))
		local unit = (CFrame.fromAxisAngle(Vector3.yAxis, self.turnSign * math.rad(115) * smoothed3) * faceIn).Unit
		lerped += unit * (0.9 * smoothed3)
		local product = Vector3.new(math.sin(now * 57), 0, math.cos(now * 49))
			* (0.012 + 0.03 * smoothed2 * (1 - smoothed3))
		local sum = 0.15 + 0.3 * smoothed * (1 - smoothed2) + 0.5 * smoothed2 + 0.2 * smoothed3
		actor:SetPose(self:_rootAt(lerped, unit, sum) + product, result)
		local eggCenter = self.eggCenter
		if now >= cfg.LookEscape and now < cfg.PanicStep then
			eggCenter = self.Pp - faceIn * 8 + Vector3.new(0, 1.5, 0)
		end
		self:_look(eggCenter, 1, p)
		local stance, v2 = self:_stance(self.Pb, faceIn, 1.4, 0.2)
		local stance2, v3 = self:_stance(self.Pp, faceIn, 1.9, 0.5)
		local v4 = stance:Lerp(stance2, smooth(seg2))
		local result2 = stepFoot(v2, v3, seg2, 0.45)
		if smoothed3 > 0 then
			local stance3, v5 = self:_stance(lerped, unit, 1.5, 0.7)
			v4 = stepFoot(stance2, stance3, smoothed3 * 1.6, 0.5)
			result2 = stepFoot(v3, v5, smoothed3 * 1.6 - 0.5, 0.4)
		end
		self:_feet(v4, result2, unit, 1)
		self:_once("gasp", cfg.Realize <= now, function()
			sfx:Play("cloth", { vol = 0.3 })
			ctx.cam:Shake(0.03, 0.25)
		end)
		self:_once("panicStep", seg2 > 0.55, function()
			sfx:Play("step", { vol = 0.3 })
			self:_dustAt(self.Pp, 5, 0.9)
		end)
		self:_once("runStep", smoothed3 > 0.45, function() sfx:Play("step", { vol = 0.34 }) end)

		local egg = self.egg
		local y = self.eggCenter.Y - (if egg then egg.h / 2 else 11)
		local v5 = if actor.cf and actor.cf.Head then actor.cf.Head.Position.Y + 0.6 else self.gy + 5
		if y <= v5 - 1.2 or now >= cfg.Impact - 0.02 then
			self.crushed = true
			actor:Hide()
			if spear then spear:SetVisible(false) end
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
	if spear then spear:SetHandle(self.H0) end
end

function Divine:_rider(riderLightT: number, p: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local actor, spear, creature = ctx.actor, ctx.spear, self.creature
	if not actor or riderLightT < cfg.RiderOn and not self.riderForce then return end
	local ride = self.cre.Ride or {}
	local cframe = creature:SeatCF()
	local smoothed = smooth(seg(riderLightT, cfg.Chosen + 0.25, cfg.Chosen + 0.85))
	local smoothed2 = smooth(seg(riderLightT, cfg.SpearRaise, cfg.SpearRaise + 0.16))
	local seg2 = seg(riderLightT, cfg.SpearRaise + 0.12, cfg.Drop)
	local alpha = 1 - (1 - seg2) ^ 3
	local difference = lerp(ride.Crouch or 0.8, ride.CrouchTall or 0.3, smoothed)
		+ 0.2 * smoothed2 * (1 - alpha)
		- 0.06 * alpha
	local result = blend(v.rideLow, v.rideTall, smoothed)
	if smoothed2 > 0 then result = blend(result, v.rideWind, smoothed2 * (1 - alpha)) end
	if alpha > 0 then result = blend(result, v.rideRaise, alpha) end
	result.Waist = (result.Waist or identity) * Euler(math.sin(riderLightT * 2.1) * 1.4)
	actor:SetPose(cframe * CFrame.new(0, actor.standOffset - difference, 0), result)
	local headCF = creature:HeadCF()
	self:_look(headCF.Position + headCF.LookVector * 40 + Vector3.yAxis * (8 * alpha), 1, p)
	local v2 = cframe.LookVector
	if math.abs(v2.Y) > 0.95 then v2 = ctx.fwd end
	actor:LegIK("Left", creature:FootPoint("Left"), v2, 1)
	actor:LegIK("Right", creature:FootPoint("Right"), v2, 1)
	actor:ArmIK("Left", creature:GripPoint(), -cframe.RightVector * 0.8 - Vector3.new(0, 0.5, 0), 1)

	local creSpear = self.cre.Spear or {}
	local lerped = (creSpear.LowTip or Vector3.new(0.45, -0.3, -1)):Lerp(
		creSpear.RaiseTip or Vector3.new(0.06, 1, -0.14),
		alpha
	)
	local worldVector = cframe:VectorToWorldSpace(lerped.Unit)
	local cframe2
	if spear and spear.model then
		local tipAxis = spear.tipAxis
		local cross = tipAxis:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = tipAxis:Cross(Vector3.xAxis) end
		cframe2 = CFrame.new(actor:GripPoint("Right"))
			* DivineFx.align(tipAxis, worldVector, cross.Unit, cframe.RightVector)
		self.spearTip = cframe2.Position + worldVector * (spear.length * 0.55)
	end
	if not self.riderShown then
		local pos = ctx.cam.pos
		local riderHiddenEntry = true
		for _, key in ipairs({ "Head", "UpperTorso", "LowerTorso", "RightHand", "LeftFoot", "RightFoot" }) do
			local entry = actor.cf[key]
			if entry and not creature:Occluded(pos, entry.Position) then
				riderHiddenEntry = false
				break
			end
		end

		if riderHiddenEntry or self.riderForce or riderLightT >= cfg.Chosen + 0.12 then
			self.riderShown = true
			self.riderHiddenEntry = riderHiddenEntry
			actor:Show()
			if spear then spear:SetVisible(true) end
		end
	end
	if self.riderShown then
		actor:Commit()
		if spear and cframe2 then spear:SetHandle(cframe2) end
		self:_riderLight(riderLightT)
	end

	if self.veil then
		self.veilHost.CFrame = CFrame.new(cframe.Position + Vector3.new(0, 2.5, 0))
		local veilRate
		if riderLightT >= cfg.Sovereign - 0.1 and riderLightT < cfg.Chosen + 0.25 and not self.riderForce then
			veilRate = if self.lite then 12 else 26
		else
			veilRate = 0
		end
		if veilRate ~= self.veilRate then
			self.veilRate = veilRate
			self.veil.Rate = veilRate
		end
	end
end

function Divine:_skyState(lastHit: number)
	local s = self.sky.s
	for k, env2 in pairs(self.envs) do
		s[k] = env(lastHit, env2)
	end
end

function Divine:_common(lastHit: number, p: number)
	self:_skyState(lastHit)
	self.sky:Step(lastHit, p)
	if self.storm then self.storm:Step(lastHit, p) end
	local result = self.debris:step(p)
	if self.egg then
		self.egg:Step(lastHit, p)
		result += self.egg:StepShards(p, self.gy)
	end

	if result > 0 and self.impactT and self.hitCount < 6 and lastHit - self.lastHit > 0.13 then
		self.hitCount += 1
		self.lastHit = lastHit
		self:_sfx("dvDebris", { vol = if self.hatchT then 0.18 else 0.3 - 0.03 * self.hitCount })
	end
	self.waves:step(lastHit)
	self.halos:step(lastHit)
	self:seams(lastHit, p)
	self:bolts(lastHit)
	self:track(p)
	if math.abs(self.eqK - self.eqLast) > 0.02 or self.eqK == 0 and self.eqLast ~= 0 then
		self.eqLast = self.eqK
		self.eq.HighGain, self.eq.MidGain, self.eq.LowGain = -38 * self.eqK, -16 * self.eqK, 2 * self.eqK
	end
end

function Divine:Step(now: number, p: number)
	local ctx = self.ctx
	local cfg = ctx.cfg
	if self.failedBuild then
		if not self.skipped then Common.Skip(self) end
		return Common.Step(self, now, p)
	end
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 12, ctx.cam.cam.FieldOfView
	end
	if self.skipped then return self:_heroOnly(p) end
	self.now = now
	self:_runSched(now)
	if ctx.actor then
		if now < cfg.Impact + 0.05 then self:_actor(now, p) end
	elseif ctx.spear and now >= cfg.Impact - 0.03 then
		self:_once("spearGone", true, function() ctx.spear:SetVisible(false) end)
	end
	self:actI(now, p)
	self:fall(now, p)
	self:impact(now, p)
	self:awaken(now, p)
	self:ascend(now, p)
	self:_common(now, p)
	if cfg.HeroStart <= now then self:heroUI(now, p) end
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end
	local shot, v, v2, v3 = self:shot(now)
	if v3 then ctx.cam:Snap(shot, v, v2) end
	ctx.cam:Apply(
		shot,
		v,
		v2,
		p,
		if cfg.HeroStart <= now then 4 elseif now >= cfg.Silence and now < cfg.Hatch then 3 else 9,
		self.gy + 0.9
	)
end

function Divine:_heroOnly(p: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	self.heroT += p
	local now = cfg.HeroStart + 2 + self.heroT
	self.now = now
	self:_runSched(now)
	self:ascend(now, p)
	self:_common(now, p)
	self:heroUI(now, p)
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end
	local heroFit, v, v2 = self:_heroFit()
	if not self.heroSnapped then
		self.heroSnapped = true
		ctx.cam:Snap(heroFit, v, v2)
	end
	ctx.cam:Apply(heroFit, v, v2, p, 4, self.gy + 0.9)
end

function Divine:Skip()
	if self.skipped then return end
	if self.failedBuild then return Common.Skip(self) end
	self.skipped = true
	local ctx, cfg = self.ctx, self.ctx.cfg
	ctx.sfx:StopAll(0.15)
	self.loop, self.sched = {}, {}
	self.eqK = 0
	if self.egg then
		self.egg:Destroy()
		self.egg = nil
	end
	for _, v in ipairs(self.peb) do
		v.part:Destroy()
	end
	for _, gcrack in ipairs(self.gcracks) do
		gcrack.gap:Destroy()
		gcrack.seam:Destroy()
	end
	for _, rock in ipairs(self.rocks) do
		rock:Destroy()
	end
	for _, v in ipairs(self.orb) do
		v.part:Destroy()
	end
	self.peb, self.gcracks, self.rocks, self.orb = {}, {}, {}, {}
	for _, eggRing in ipairs(self.eggRings) do
		eggRing.hoop:hide()
		eggRing.t0 = nil
	end
	for _, list in ipairs({ self.eggBolts, self.strikes }) do
		for _, item in ipairs(list) do
			item.untilT = 0
			item:hide()
		end
	end
	self.waves:clear()
	self.halos:clear()
	self.debris:destroy()
	self.dustE.Rate, self.windE.Rate = 0, 0
	self.shadow.Transparency = 1
	self.underLight.Brightness = 0
	if self.veil then self.veil.Rate = 0 end
	if ctx.actor then ctx.actor:Hide() end
	if ctx.spear then ctx.spear:SetVisible(false) end
	self.crushed = true
	self.riderShown = false
	self.riderForce = true
	for _, key in ipairs({
		"hatch", "eyes", "breath", "drop", "rise2", "march", "raise",
		"thrust", "bxPaw", "bxRoar", "bxInhale", "bxLeap", "bxLand", "bxGlow",
	}) do
		self.fired[key] = true
	end
	self.bxStep = math.huge
	if self.bxStream then self.bxStream.Rate = 0 end
	if self.storm then self.storm:Skip() end
	self.heroT = 0
	self.hatchT = cfg.HeroStart + 2 - 9
	self.gaze = nil

	local music = self:_sfx("dvHymn", { loop = true, start = 9, vol = 0.15 })
	if music then
		music.Looped = false
		ctx.sfx:Ramp(music, bank.dvHymn.hero, 1.2)
	end
	self.loop.music = music
	self.finalDucked = true
	self:_heroOnly(0)
end

function Divine:Busy()
	if self.failedBuild then return Common.Busy(self) end
	if self.card then return self.card.Busy() end
	return not self.cardTried
end

function Divine:EndFx()
	if self.failedBuild then return Common.EndFx(self) end
end

function Divine:Destroy()
	if self.storm then pcall(function() self.storm:Destroy() end) end
	if self.sky then pcall(function() self.sky:Destroy() end) end
	if self.egg then pcall(function() self.egg:Destroy() end) end
	if self.creature then pcall(function() self.creature:Destroy() end) end
	if self.debris then pcall(function() self.debris:destroy() end) end
	if self.atmo then pcall(self.atmo.Destroy) end
	if self.card then pcall(self.card.Destroy) end
	if self.halo then self.halo:Destroy() end
	if self.group then self.group:Destroy() end
	self.sky = nil
	self.egg = nil
	self.creature = nil
	self.atmo = nil
	self.card = nil
	self.storm = nil
	Common.Destroy(self)
end

return Divine