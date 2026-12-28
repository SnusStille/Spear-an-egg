local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Divine = require(script.Parent:WaitForChild("Divine"))
local Common = require(script.Parent:WaitForChild("Common"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local MutationBeats = require(script.Parent:WaitForChild("MutationBeats"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HatchCineConfig = require(Shared:WaitForChild("HatchCineConfig"))
local AwakeningConfig = require(Shared:WaitForChild("AwakeningConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))

local DivineCelestial = setmetatable({}, { __index = Divine })
DivineCelestial.__index = DivineCelestial

local v = {}
local v2 = {
	dvGround = { id = 107360757891868, vol = 0.32 }, dvStormWind = v, dvStorm = v,
	dvSkyBolt = { id = 98651894418719, vol = 0.9 }, dvHeaven = v,
	dvEggReveal = v, dvFallRise = { id = 76604585821915, vol = 0.8, peak = 4.12 }, dvFallStop = v,
	dvImpactHit = { id = 129581006151381, vol = 1 }, dvImpactBoom = v, dvImpactSub = v, dvImpactSlam = v,
	dvImpactDeep = v, dvImpactLow = v, dvImpactRuin = v, dvImpactRumble = v,
	dvSkyCrack = { id = 71634199446338, vol = 0.4 }, dvDistant = v, dvDebris = v,
	dvHeartLub = { id = 74555693403693, vol = 0.8 }, dvHeartSub = v, dvHeartDub = v, dvMystery = v, dvGrowl = v,
	dvShell1 = { id = 70429444109857, vol = 1.8 }, dvShell1G = v,
	dvShell2 = { id = 73501374613961, vol = 1.8 }, dvShell2G = v, dvSurge = v,
	dvShell3 = { id = 97919341325912, vol = 1.8 }, dvShell3G = v, dvArcs = v,
	dvShell4 = { id = 73501374613961, vol = 2, speed = 1.1 },
	dvShell5 = { id = 97919341325912, vol = 2.2, speed = 1.16, maxLen = 0.6, fade = 0.12 },
	dvToSilence = v,
	dvHatchStab = { id = 136741362118199, vol = 1.7, start = 0.03 }, dvHatchHit = v, dvHatchBoom = v, dvHatchGong = v, dvEmerge = v,
	dvHymn = { id = 119492049009537, vol = 0.6, drop = 17.2, duck = 0.5, ride = 0.62, hero = 0.55 },

	dvCelFusion = { id = 71410154665973, vol = 0.8 },
	dvDropBoom = { id = 138920916223445, vol = 1 }, dvGoldThunder = v,
	dvRoar = { id = 94323947935919, vol = 0.85 },
	dvEyes = { id = 114963290548470, vol = 1.8 }, dvBreath = v, dvMarch = v,
	dvRaise = { id = 73214691705322, vol = 0.7 },
	dvThrust = { id = 98789992376315, vol = 0.8, peak = 0.2 },
	dvFinal = { id = 135322067401409, vol = 0.7 },

	dvCelScoreA = { id = 96719241107810, vol = 0.45 },
}
local Euler = AvatarActor.Euler
local identity = CFrame.identity

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local smooth, seg, lerp, nseq = DivineFx.smooth, DivineFx.seg, DivineFx.lerp, DivineFx.nseq
local Tex = StrikeFx.Tex
local fromRGB = Color3.fromRGB
local color = fromRGB(255, 236, 190)
local gold = fromRGB(255, 200, 96)
local cyan = fromRGB(140, 228, 255)
local violet = fromRGB(176, 140, 255)
local v3 = fromRGB(255, 250, 236)

local v4 = {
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
local function flat(vector: Vector3, vector3: Vector3?)
	local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3_2.Magnitude > 0.001 then vector3_2.Unit else vector3 or Vector3.new(0, 0, -1)
end

local key = {
	Clock = 18.7,
	Brightness = 3.4,
	Exposure = 0.45,
	Ambient = fromRGB(86, 76, 142),
	Outdoor = fromRGB(122, 104, 190),
	Shift = fromRGB(255, 196, 110),
}

local show = {
	Clock = 18.7,
	Brightness = 3.6,
	Exposure = 0.55,
	Ambient = fromRGB(118, 108, 168),
	Outdoor = fromRGB(156, 142, 208),
	Shift = fromRGB(255, 214, 150),
}

local DivineCineConfig = require(Shared:WaitForChild("DivineCineConfig"))
local v5 = { KEY = key, SHOW = show, GOLD_W = color, GOLD = gold, CYAN = cyan, VIOLET = violet, HOT = v3 }
local function applyTheme(theme)
	if type(theme) ~= "table" then theme = {} end
	local key2 = theme.Key or v5.KEY
	local themeShow = theme.Show or v5.SHOW
	key = key2
	show = themeShow
	local goldW = theme.GoldW or v5.GOLD_W
	local themeGold = theme.Gold or v5.GOLD
	local themeCyan = theme.Cyan or v5.CYAN
	color = goldW
	gold = themeGold
	cyan = themeCyan
	local themeViolet = theme.Violet or v5.VIOLET
	local hot = theme.Hot or v5.HOT
	violet = themeViolet
	v3 = hot
end

local list = {
	"Reveal", "RiderOn", "CloseUp", "Chosen", "Sweep", "SpearRaise",
	"Drop", "Thrust", "Pullback", "HeroStart", "SkipUntil", "BarsUntil",
}

function DivineCelestial.new(p)
	local common = Common.new(p)
	setmetatable(common, DivineCelestial)
	common.celestial, common.ownFrames = true, true

	local extra = 0
	pcall(function() extra = HatchCineConfig.BeatsExtra(p.hatch) end)
	common.extra = extra
	if extra > 0 then
		for _, item in ipairs(list) do
			if type(p.cfg[item]) == "number" then p.cfg[item] += extra end
		end
	end

	local success, result = pcall(DivineCineConfig.For, p.hatch)
	common.theme = if success and type(result) == "table" and type(result.Theme) == "table" then result.Theme else nil
	applyTheme(common.theme)
	local success2, result2 = pcall(function() common:_build() end)
	if not success2 then
		warn("[HatchCine.DivineCelestial] scene could not be built, using the plain reveal:", result2)
		common.failedBuild = true
	end
	return common
end

function DivineCelestial:_build()
	pcall(function()
		local wBase = lread()
		require(script.Parent.Parent:WaitForChild("SkyCycle")).Stop()
		self.wRestore = lread()
		self.wBase = wBase
		lwrite(wBase)
		atmWrite(wBase.atm)
	end)
	Divine._build(self)
	self:_celAudioInit()
	local ctx, cfg = self.ctx, self.ctx.cfg
	self.studio = RunService:IsStudio()

	self.cre = table.clone(self.cre)
	local hatch = ctx.hatch
	self.m = if type(hatch) == "table" and type(hatch.Mutation) == "table" then hatch.Mutation else nil
	self.gF = 1
	if self.m and self.m.Size then
		local success, size = pcall(MutationConfig.GetSize, self.m.Size)
		if success and size and size.Scale then self.gF = size.Scale end
	end
	if self.cre.Hero then
		local clone = table.clone(self.cre.Hero)
		clone.MinDist = (clone.MinDist or 30) * self.gF
		clone.MaxDist = (clone.MaxDist or 78) * self.gF
		self.cre.Hero = clone
	end
	self.tOff, self.stopFor, self.fclock = 0, 0, 0

	local hoop = { set = function() end, hide = function() end }
	for _, eggRing in ipairs(self.eggRings or {}) do
		pcall(function() eggRing.hoop:hide() end)
		eggRing.hoop = hoop
	end
	for i, bodyRing in ipairs(self.bodyRings or {}) do
		pcall(function() bodyRing:hide() end)
		self.bodyRings[i] = hoop
	end
	if self.waves then function self.waves.spawn() end end
	if self.halos then function self.halos.spawn() end end
	self:_worldBuild()
	pcall(self._biomeEgg, self)
	self:_descentBuild()
	self:_creatureLook()
	self:_mutationBuild()

	self.rk = 1
	self:_at(cfg.Rumble + 1, function()
		if not self.bigRider and not self.skipped then self:_riderBuild() end
	end)
end

local function lread()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	return {
		Clock = Lighting.ClockTime, Brightness = Lighting.Brightness, Exposure = Lighting.ExposureCompensation,
		Ambient = Lighting.Ambient, Outdoor = Lighting.OutdoorAmbient, Shift = Lighting.ColorShift_Top,
		atm = if atmosphere
			then {
				Color = atmosphere.Color,
				Decay = atmosphere.Decay,
				Density = atmosphere.Density,
				Haze = atmosphere.Haze,
				Glare = atmosphere.Glare,
			}
			else nil,
	}
end
local function atmWrite(data)
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere and data then
		local color = data.Color
		local decay = data.Decay
		local density = data.Density
		local haze = data.Haze
		local glare = data.Glare
		atmosphere.Color = color
		atmosphere.Decay = decay
		atmosphere.Density = density
		atmosphere.Haze = haze
		atmosphere.Glare = glare
	end
end
local function lwrite(data)
	Lighting.ClockTime = data.Clock % 24
	Lighting.Brightness = data.Brightness
	Lighting.ExposureCompensation = data.Exposure
	Lighting.Ambient, Lighting.OutdoorAmbient = data.Ambient, data.Outdoor
	Lighting.ColorShift_Top = data.Shift
end
local function llerp(data, data2, alpha: number)
	if alpha <= 0 then return data end
	local clock, clock2 = data.Clock, data2.Clock
	if clock2 < clock - 12 then
		clock2 += 24
	elseif clock2 > clock + 12 then
		clock2 -= 24
	end
	return {
		Clock = clock + (clock2 - clock) * alpha, Brightness = lerp(data.Brightness, data2.Brightness, alpha), Exposure = lerp(data.Exposure, data2.Exposure, alpha),
		Ambient = data.Ambient:Lerp(data2.Ambient, alpha), Outdoor = data.Outdoor:Lerp(data2.Outdoor, alpha), Shift = data.Shift:Lerp(data2.Shift, alpha),
	}
end
function DivineCelestial:_worldBuild()
	local ctx = self.ctx

	local folder = ctx.folder
	local eggGround = self.eggGround

	local keyHost = DivineFx.part(folder, {
		Name = "CelKeyLight",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 34, 0)),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = self.theme and self.theme.KeyLight or fromRGB(255, 206, 128)
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = keyHost
	self.keyHost = keyHost
	self.keyLight = pointLight

	local dustHost = DivineFx.part(folder, {
		Name = "CelDust",
		Transparency = 1,
		Size = Vector3.new(90, 50, 90),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 20, 0)),
	})
	self.dustHost = dustHost
	self.celDust = DivineFx.emitter(dustHost, {
		Texture = Tex.Glint, Color = ColorSequence.new(color, cyan), LightEmission = 1, LightInfluence = 0, Brightness = 1.6,
		Size = nseq({ 0, 0, 0.3, 0.16, 1, 0 }), Transparency = nseq({ 0, 0.2, 0.7, 0.4, 1, 1 }), Lifetime = NumberRange.new(4, 6.5),
		Speed = NumberRange.new(0.3, 1.2), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 0.25, 0), Rotation = NumberRange.new(0, 360),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
	local part = DivineFx.part(folder, {
		Name = "CelSparks",
		Transparency = 1,
		Size = Vector3.new(420, 30, 420),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 170, 0)),
	})
	self.skySparks = DivineFx.emitter(part, {
		Texture = Tex.Glint, Color = ColorSequence.new(v3, fromRGB(200, 220, 255)), LightEmission = 1, LightInfluence = 0, Brightness = 3,
		Size = nseq({ 0, 0, 0.5, 2.6, 1, 0 }), Transparency = nseq({ 0, 1, 0.3, 0.1, 0.7, 0.5, 1, 1 }), Lifetime = NumberRange.new(2.5, 4.5),
		Speed = NumberRange.new(0.01), Rotation = NumberRange.new(0, 360), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
	self.dustRateW, self.sparkRateW = -1, -1
end

function DivineCelestial:_world(now: number, _: number)
	local cfg = self.ctx.cfg
	local smoothed = if self.skipped then 1 else smooth(seg(now, cfg.Rumble, cfg.SkyOpen))
	local smoothed2 = if self.skipped then 1 else smooth(seg(now, cfg.Reveal, cfg.Reveal + 1.4))

	local beats = cfg.Beats
	local v
	if self.skipped then
		v = 0
	else
		v = 0.18 * smooth(seg(now, beats[3], cfg.Silence)) * (1 - smooth(seg(now, cfg.Silence, cfg.Silence + 0.1)))
			+ 0.12
				* smooth(seg(now, cfg.Hatch, cfg.Hatch + 0.2))
				* (1 - smooth(seg(now, cfg.Hatch + 0.6, cfg.Hatch + 2.4)))
	end
	if self.wBase then
		local llerp2 = llerp(llerp(self.wBase, key, smoothed), show, smoothed2)
		llerp2.Exposure += v
		local wLast = string.format(
			"%.3f|%.3f|%.3f|%.3f",
			llerp2.Clock,
			llerp2.Brightness,
			llerp2.Exposure,
			llerp2.Ambient.R + llerp2.Outdoor.B
		)
		if wLast ~= self.wLast then
			self.wLast = wLast
			pcall(lwrite, llerp2)
		end
	end

	local sum = 1.4 * smoothed + 0.6 * smoothed2 + 4 * v
	if math.abs(sum - (self.keyB or -1)) > 0.02 then
		self.keyB = sum
		self.keyLight.Brightness = sum
	end
	if self.hatchT and self.creature then
		local creBox = self:_creBox()
		self.keyHost.CFrame = CFrame.new(creBox.Position + Vector3.new(0, 10, 0))
	end

	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		self.dustHost.CFrame = CFrame.new(currentCamera.CFrame.Position + currentCamera.CFrame.LookVector * 30)
	end
	local dustRateW = math.floor((self.lite and 10 or 24) * smoothed + 0.5)
	if dustRateW ~= self.dustRateW then
		self.dustRateW = dustRateW
		self.celDust.Rate = dustRateW
	end
	local sparkRateW = math.floor((self.lite and 14 or 34) * smoothed + 0.5)
	if sparkRateW ~= self.sparkRateW then
		self.sparkRateW = sparkRateW
		self.skySparks.Rate = sparkRateW
	end
end

function DivineCelestial:_biomeEgg()
	local ctx = self.ctx
	local cfg = self.ctx.cfg
	local egg = self.egg
	if not egg then return end
	local hatch = ctx.hatch
	local childName
	pcall(function()
		local result = PetConfig.Get(hatch.PetId)
		childName = result and result.WorldId
	end)
	childName = childName or type(hatch) == "table" and hatch.WorldId or nil
	local eggStrikeAssets = ReplicatedStorage:FindFirstChild("EggStrikeAssets")
	local success, EggStrikeProfiles = pcall(require, Shared:WaitForChild("EggStrikeProfiles"))
	if
		not (
			childName
			and eggStrikeAssets
			and eggStrikeAssets:FindFirstChild(childName)
			and success
			and EggStrikeProfiles[childName]
		)
	then
		return
	end
	local eggStrikeProfile = EggStrikeProfiles[childName]
	local divineBiomeEgg = eggStrikeAssets[childName]:Clone()
	divineBiomeEgg.Name = "DivineBiomeEgg"
	divineBiomeEgg.WorldPivot = CFrame.identity
	local bScale = cfg.EggHeight / eggStrikeProfile.H
	divineBiomeEgg:ScaleTo(bScale)
	local product = eggStrikeProfile.Pc * bScale
	local vector3 = Vector3.new(0, cfg.EggHeight * 0.45, 0)
	local bPieces = {}
	local maxDist = 0
	for _, part in ipairs(divineBiomeEgg:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.LocalTransparencyModifier = 1
			local difference = part.Position - vector3
			local unit = if difference.Magnitude > 0.001 then difference.Unit else Vector3.yAxis
			local bCore = {
				part = part,
				loc = part.CFrame,
				out = unit,
				dist = (part.Position - product).Magnitude,
				gap = 0,
			}
			if part.Name == "Core" then
				self.bCore = bCore
			else
				table.insert(bPieces, bCore)
				maxDist = math.max(maxDist, bCore.dist)
			end
		end
	end
	for _, bPiece in ipairs(bPieces) do
		bPiece.w = 1 - bPiece.dist / math.max(maxDist, 0.001)
	end
	divineBiomeEgg.Parent = ctx.folder

	local target = flat(eggStrikeProfile.Pc)
	local localVector = self.eggYaw:VectorToObjectSpace(self.crackDir)
	self.bYaw = CFrame.lookAt(Vector3.zero, flat(localVector)) * CFrame.lookAt(Vector3.zero, target):Inverse()
	self.bEgg = divineBiomeEgg
	self.bPieces = bPieces
	self.bScale = bScale
	self.shellCol = EggStrikeProfiles.ColorAt(eggStrikeProfile, eggStrikeProfile.Pc)
	if self.bCore then
		local part = self.bCore.part
		part.Material = Enum.Material.Neon
		part.Color = fromRGB(40, 28, 16)
	end

	local DivineEgg = require(script.Parent:WaitForChild("DivineEgg"))
	DivineEgg.SetVisible(egg, false)
	for _, crack in ipairs(egg.cracks or {}) do
		crack.rayAt = nil
	end
	function egg:SetVisible(visible)
		self.visible = visible
	end
	local fn = egg.Break
	function egg.Break(p, p2, p3)
		fn(p, p2, p3)
		for _, v in ipairs(p.flying or {}) do
			if v.part then v.part.LocalTransparencyModifier = 1 end
		end
		if p.model then
			for _, part in ipairs(p.model:GetDescendants()) do
				if part:IsA("BasePart") then part.LocalTransparencyModifier = 1 end
			end
		end
	end

	for _, v in ipairs(self.orb or {}) do
		v.part.Color = self.shellCol:Lerp(black, 0.08 * (v.wave or 1))
		v.part.Material = Enum.Material.SmoothPlastic
	end
end

function DivineCelestial:_eggSkin(now: number, p: number)
	local egg, cfg = self.egg, self.ctx.cfg
	if not self.bEgg or self.bBroken then return end
	if not egg or egg.broken then return end
	local visible = egg.visible == true
	if visible ~= self.bVis then
		self.bVis = visible
		for _, bPiece in ipairs(self.bPieces) do
			bPiece.part.LocalTransparencyModifier = if visible then 0 else 1
		end
		if self.bCore then self.bCore.part.LocalTransparencyModifier = if visible then 0 else 1 end
	end
	if not visible then return end
	local product = egg.center * CFrame.new(0, -egg.h / 2, 0) * self.bYaw
	local beats = cfg.Beats

	local v = 0
	if beats[3] <= now then v = 0.35 end
	if beats[4] <= now then v = 0.65 end
	if beats[5] <= now then v = 1 + 0.35 * smooth(seg(now, beats[5], cfg.Silence)) end
	local v6
	if beats[5] <= now then
		v6 = 1.05
	elseif beats[4] <= now then
		v6 = 0.72
	elseif beats[3] <= now then
		v6 = 0.38
	else
		v6 = 0
	end
	local pulse = egg.pulse or 0
	local v7 = cfg.EggHeight / 22
	for _, bPiece in ipairs(self.bPieces) do
		local v8 = 0
		if bPiece.w >= 1 - v6 then v8 = v * (0.34 + 0.55 * bPiece.w) * v7 * (1 + 0.3 * pulse) end
		bPiece.gap += (v8 - bPiece.gap) * (1 - math.exp(-p * 14))
		bPiece.part.CFrame = product * CFrame.new(bPiece.out * bPiece.gap) * bPiece.loc
	end
	if self.bCore then
		local clamped = math.clamp(
			0.25 * smooth(seg(now, cfg.Impact, cfg.Impact + 0.4)) * math.exp(-math.max(0, now - cfg.Impact - 0.4) * 0.8)
				+ v * 0.85
				+ 0.4 * pulse,
			0,
			1
		)
		local color = fromRGB(40, 28, 16)
			:Lerp(gold, math.clamp(clamped * 1.6, 0, 1))
			:Lerp(v3, math.clamp(clamped * 1.4 - 0.5, 0, 1))
		self.bCore.part.Color = color
		self.bCore.part.CFrame = product * self.bCore.loc
	end
end

function DivineCelestial:_shellBurst(_: number)
	if not self.bEgg or self.bBroken then return end
	self.bBroken = true
	local egg = self.egg
	local v = if egg then egg.center.Position else self.eggRest
	local rng = self.rng
	for _, bPiece in ipairs(self.bPieces) do
		local part = bPiece.part
		local vector = part.Position - v
		local flat2 = flat(vector, Vector3.xAxis)
		local flag = vector.Y > 0
		self.debris:add(
			part,
			flat2 * rng:NextNumber(18, 36)
				+ Vector3.yAxis * (if flag then rng:NextNumber(22, 40) else rng:NextNumber(6, 14)),
			rng:NextNumber(2.4, 3.2)
		)
	end
	if self.bCore then
		self.bCore.part:Destroy()
		self.bCore = nil
	end
end

local function newStream(folder, color: Color3, color2: Color3, p: number, lifetime: number, _: boolean)
	local part = DivineFx.part(folder, { Name = "CelStream", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	local function att(y)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, y, 0)
		attachment.Parent = part
		return attachment
	end
	local attachment0 = att(p * 0.5)
	local attachment1 = att(-p * 0.5)
	local attachment0_2 = att(p * 2.4)
	local attachment1_2 = att(-p * 2.4)
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = attachment0, attachment1
	trail.FaceCamera = true
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Lifetime = lifetime
	trail.MinLength = 0.02
	trail.WidthScale = nseq({ 0, 1, 0.6, 0.45, 1, 0 })
	trail.Transparency = nseq({ 0, 0, 0.5, 0.35, 1, 1 })
	trail.Color = ColorSequence.new(color, color2)
	trail.Enabled = false
	trail.Parent = part
	local trail2 = Instance.new("Trail")
	trail2.Attachment0, trail2.Attachment1 = attachment0_2, attachment1_2
	trail2.FaceCamera = true
	trail2.LightEmission = 1
	trail2.LightInfluence = 0
	trail2.Lifetime = lifetime * 1.3
	trail2.MinLength = 0.02
	trail2.WidthScale = nseq({ 0, 1, 1, 0 })
	trail2.Transparency = nseq({ 0, 0.55, 1, 1 })
	trail2.Color = ColorSequence.new(color2)
	trail2.Enabled = false
	trail2.Parent = part
	return { p = part, core = trail, glow = trail2, on = false }
end

local function streamSet(folder, count: number, data)
	local random = Random.new()
	local streams = {}
	for i = 1, count do
		local col = data.cols[(i - 1) % #data.cols + 1]
		local stream = newStream(folder, col:Lerp(white, 0.6), col, data.w, data.life, false)
		stream.th0 = i / count * (2 * math.pi) + random:NextNumber(-0.3, 0.3)
		stream.spin = (i % 2 == 0 and -1 or 1) * random:NextNumber(0.8, 1.6)
		stream.r0 = data.r0 * random:NextNumber(0.75, 1.2)
		stream.y0 = data.y0 + random:NextNumber(-data.ys, data.ys)
		stream.yT = data.yT or 0
		stream.s0 = data.t0 + (i - 1) / count * data.stagger + random:NextNumber(0, 0.06)
		stream.dur = math.max(0.25, data.t1 - stream.s0 - random:NextNumber(0, 0.08))
		table.insert(streams, stream)
	end
	return streams
end
local function stepStreams(streams, now: number, vector: Vector3)
	if not streams then return end
	for _, stream in ipairs(streams) do
		local progress = (now - stream.s0) / stream.dur
		if progress >= 0 and progress <= 1 then
			local v = progress ^ 2.1
			local angle = stream.th0 + stream.spin * v
			local sum = stream.r0 * (1 - v) + 0.04 * stream.r0 * v
			local y = stream.y0 + (stream.yT - stream.y0) * smooth(v)
			stream.p.CFrame = CFrame.new(vector + Vector3.new(math.cos(angle) * sum, y, math.sin(angle) * sum))
			if not stream.on then
				stream.on = true
				stream.core:Clear()
				stream.glow:Clear()
				stream.core.Enabled, stream.glow.Enabled = true, true
			end
		elseif progress > 1 and stream.on and not stream.done then
			stream.done = true
			stream.core.Enabled, stream.glow.Enabled = false, false
		end
	end
end
local function killStreams(streams)
	for _, option in ipairs(streams or {}) do
		option.done = true
		option.core.Enabled = false
		option.glow.Enabled = false
	end
end

function DivineCelestial:_descentBuild()
	local _ctx = self.ctx
	local cfg = self.ctx.cfg
	local folder = self.ctx.folder
	local lite = self.lite
	local _egg = self.egg
	self.beaconP = self.eggRest + Vector3.yAxis * (cfg.SkyHeight + 4)

	local beacon = DivineFx.part(folder, {
		Name = "CelBeacon", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Color = v3, Transparency = 1, Size = Vector3.new(1.5, 1.5, 1.5),
		CFrame = CFrame.new(self.beaconP),
	})
	self.beacon = beacon
	self.beaconGlow = DivineFx.emitter(beacon, {
		Texture = Tex.Glint, Color = ColorSequence.new(v3, color), LightEmission = 1, LightInfluence = 0, Brightness = 4,
		Size = nseq({ 0, 14, 0.5, 18, 1, 12 }), Transparency = nseq({ 0, 0.2, 1, 1 }), Lifetime = NumberRange.new(0.12, 0.18), Speed = NumberRange.new(0.01),
		Rotation = NumberRange.new(0, 360), LockedToPart = true,
	})
	self.beaconHalo = DivineFx.emitter(beacon, {
		Texture = Tex.DustSoft, Color = ColorSequence.new(color, violet), LightEmission = 1, LightInfluence = 0, Brightness = 2,
		Size = nseq({ 0, 30, 1, 40 }), Transparency = nseq({ 0, 0.55, 1, 1 }), Lifetime = NumberRange.new(0.35, 0.5), Speed = NumberRange.new(0.01),
		Rotation = NumberRange.new(0, 360), LockedToPart = true,
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = beacon
	self.beaconLight = pointLight

	self.cStreams = streamSet(folder, if lite then 6 else 12, {
		cols = { color, cyan, violet }, w = 2.2, life = 0.7, r0 = 150, y0 = -10, ys = 50, yT = 0,
		t0 = cfg.SkyOpen - 0.2, t1 = cfg.EggReveal - 0.02,
		stagger = 0.6,
	})
	self.rib = {}
	local count = if lite then 3 else 6
	for i = 1, count do
		local v = if i % 2 == 0 then cyan else gold
		local stream = newStream(folder, v3, v, (i % 3 == 0 and 1.6 or 1.1) * (cfg.EggHeight / 22), 0.95, lite)
		stream.a = i / count * (2 * math.pi)
		stream.r = i * 37 % 10 * 0.12 / 10 + 0.44
		stream.y = i * 53 % 10 * 0.55 / 10 + -0.35
		stream.sp = if i % 2 == 0 then 1.9 else -1.6
		table.insert(self.rib, stream)
	end
	local wispHost = DivineFx.part(folder, {
		Name = "CelWisps",
		Transparency = 1,
		Size = Vector3.new(14, 18, 14),
		CFrame = CFrame.new(self.beaconP),
	})
	self.wispHost = wispHost
	self.wisps = DivineFx.emitter(wispHost, {
		Texture = Tex.DustSoft, Color = ColorSequence.new(fromRGB(236, 226, 255), fromRGB(160, 140, 230)), LightEmission = 0.35, LightInfluence = 0.4,
		Size = nseq({ 0, 6, 1, 18 }), Transparency = nseq({ 0, 1, 0.15, 0.55, 0.7, 0.75, 1, 1 }), Lifetime = NumberRange.new(1.2, 1.9), Speed = NumberRange.new(1, 4),
		SpreadAngle = Vector2.new(180, 180), Drag = 1.5, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25),
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
	})
	self.wispRate = -1

	local part = DivineFx.part(folder, {
		Name = "CelGroundStir",
		Transparency = 1,
		Size = Vector3.new(40, 0.4, 40),
		CFrame = CFrame.new(self.eggGround + Vector3.new(0, 0.3, 0)),
	})
	self.stir = DivineFx.emitter(part, {
		Texture = Tex.DustSoft, Color = ColorSequence.new(self.dustCol or fromRGB(220, 208, 186)), LightInfluence = 0.8, LightEmission = 0,
		Size = nseq({ 0, 2, 1, 6 }), Transparency = nseq({ 0, 1, 0.2, 0.6, 1, 1 }), Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(2, 6),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, 3, 0), Rotation = NumberRange.new(0, 360),
	})
	self.stirRate = -1

	local backHost = DivineFx.part(folder, {
		Name = "CelBacklight",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self.eggGround),
	})
	self.backHost = backHost
	self.backGlow = DivineFx.emitter(backHost, {
		Texture = Tex.DustSoft, Color = ColorSequence.new(color, fromRGB(200, 180, 255)), LightEmission = 1, LightInfluence = 0, Brightness = 1.4,
		Size = nseq({ 0, 1, 1, 1 }), Transparency = nseq({ 0, 0.6, 1, 1 }), Lifetime = NumberRange.new(0.5), Speed = NumberRange.new(0.01),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-8, 8), LockedToPart = true,
	})
	self.backGlow.Rate = 0
	local pointLight2 = Instance.new("PointLight")
	pointLight2.Color = color
	pointLight2.Range = 60
	pointLight2.Brightness = 0
	pointLight2.Shadows = false
	pointLight2.Parent = backHost
	self.backLight = pointLight2
end

function DivineCelestial:_descent(now: number, p: number)
	local cfg = self.ctx.cfg
	local egg = self.egg

	if not self.skipped and now >= cfg.SkyOpen - 0.6 and now < cfg.EggReveal + 0.8 then
		local smoothed = smooth(seg(now, cfg.SkyOpen - 0.6, cfg.EggReveal - 0.1))
		local seg2 = seg(now, cfg.EggReveal - 0.05, cfg.EggReveal + 0.6)
		local product = smoothed * (1 - smooth(seg2))
		local product2 = lerp(1.2, 7, smoothed) * (math.sin(math.pi * math.min(seg2 * 1.6, 1)) * 2.6 + 1)
		self.beacon.Size = Vector3.one * product2
		self.beacon.Transparency = 1 - math.clamp(product * 1.2, 0, 1)
		local beaconRate = math.floor(60 * product + 0.5)
		if beaconRate ~= self.beaconRate then
			self.beaconRate = beaconRate
			self.beaconGlow.Rate = beaconRate
			self.beaconHalo.Rate = math.floor(beaconRate * 0.4)
		end
		self.beaconLight.Brightness = 9 * product + math.sin(math.pi * math.min(seg2 * 1.6, 1)) * 14
		self:_once("beaconBloom", cfg.EggReveal <= now, function()
			self.beaconGlow:Emit(if self.lite then 6 else 12)
			DivineFx.burst(
				self.ctx.folder,
				CFrame.new(self.beaconP),
				Vector3.new(6, 6, 6),
				if self.lite then 16 else 36,
				{
					Texture = Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 1,
					LightInfluence = 0, Brightness = 3,
					Color = ColorSequence.new(v3, gold), Squash = nseq({ 0, -1.8, 1, -0.6 }),
					Size = nseq({ 0, 4, 1, 0.5 }), Transparency = nseq({ 0, 0, 1, 1 }), Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(60, 120),
					SpreadAngle = Vector2.new(180, 180), Drag = 3,
				},
				1.2
			)
		end)
	elseif self.beaconRate ~= 0 then
		self.beaconRate = 0
		self.beaconGlow.Rate, self.beaconHalo.Rate = 0, 0
		self.beaconLight.Brightness = 0
		self.beacon.Transparency = 1
	end
	if not self.skipped then stepStreams(self.cStreams, now, self.beaconP) end

	if egg and not self.impacted and not self.skipped and now >= cfg.EggReveal + 0.15 then
		local position = egg.center.Position
		local seg2 = seg(now, cfg.EggAccel, cfg.Impact)
		for _, v in ipairs(self.rib) do
			v.a += p * v.sp * (1 + 1.5 * seg2)
			local product = egg.w * v.r * (1 + 0.15 * seg2)
			v.p.CFrame = CFrame.new(
				position + Vector3.new(math.cos(v.a) * product, egg.h * v.y, math.sin(v.a) * product)
			)
			if not v.on then
				v.on = true
				v.core:Clear()
				v.glow:Clear()
				v.core.Enabled, v.glow.Enabled = true, true
			end
			v.core.Lifetime = lerp(0.45, 1.1, seg2)
			v.glow.Lifetime = lerp(0.6, 1.4, seg2)
		end
		self.wispHost.CFrame = CFrame.new(position)
		local wispRate = math.floor(lerp(4, if self.lite then 16 else 34, seg2) + 0.5)
		if wispRate ~= self.wispRate then
			self.wispRate = wispRate
			self.wisps.Rate = wispRate
		end
		local smoothed = smooth(seg(now, cfg.Impact - 1.6, cfg.Impact))
		local stirRate = math.floor((self.lite and 12 or 30) * smoothed * smoothed + 0.5)
		if stirRate ~= self.stirRate then
			self.stirRate = stirRate
			self.stir.Rate = stirRate
		end
	elseif self.wispRate ~= 0 then
		self.wispRate, self.stirRate = 0, 0
		self.wisps.Rate, self.stir.Rate = 0, 0
		for _, v in ipairs(self.rib) do
			v.core.Enabled, v.glow.Enabled = false, false
		end
	end
end

function DivineCelestial:_awakenFx(now: number)
	local cfg = self.ctx.cfg
	local beats = cfg.Beats
	if self.skipped then return end
	self:_once("awakeStreams", now >= beats[4] - 0.2, function()
		local egg = self.egg
		local w = if egg then egg.w else 18
		self.aStreams = streamSet(self.ctx.folder, if self.lite then 5 else 10, {
			cols = { color, cyan, gold }, w = 0.9, life = 0.55, r0 = w * 2.2,
			y0 = (if egg then egg.h else 22) * 0.6, ys = 9, yT = 0, t0 = beats[4] - 0.1, t1 = cfg.Silence - 0.05, stagger = (
				cfg.Silence - beats[4]
			)
				* 0.75,
		})
	end)
	if self.aStreams then
		if cfg.Silence <= now then
			killStreams(self.aStreams)
			self.aStreams = nil
			return
		end
		stepStreams(self.aStreams, now, self.eggRest - Vector3.new(0, 0.9, 0))
	end
end

function DivineCelestial:_strokes(worldPoint: Vector3, kind: string)
	local ctx = self.ctx
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or not ctx.gui then return nil end
	local viewportSize = currentCamera.ViewportSize
	local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
	local celImpactStrokes = Instance.new("Frame")
	celImpactStrokes.Name = "CelImpactStrokes"
	celImpactStrokes.BackgroundTransparency = 1
	celImpactStrokes.Size = UDim2.fromScale(1, 1)
	celImpactStrokes.ZIndex = 40
	celImpactStrokes.ClipsDescendants = true
	local random = Random.new()
	local product = (kind == "hatch" and 64 or 52) * (self.lite and 0.6 or 1)
	local xOffset = math.max(viewportSize.X, viewportSize.Y) * 1.4
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.14, 0),
		NumberSequenceKeypoint.new(0.75, 0),
		NumberSequenceKeypoint.new(1, 0.4),
	})
	local frames = {}
	for i = 1, math.floor(product) do
		local rotation
		if kind == "hatch" then
			rotation = if i % 4 == 0 then random:NextNumber(0, 360) else -90 + random:NextNumber(-62, 62)
		elseif i % 3 == 0 then
			rotation = random:NextNumber(0, 360)
		else
			rotation = (i % 2 == 0 and 0 or 180) + random:NextNumber(-34, 34)
		end

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
		frame.Size = UDim2.fromOffset(0, 0)
		frame.Rotation = rotation
		frame.ZIndex = 41
		local xOffset2 = math.min(viewportSize.X, viewportSize.Y)
			* random:NextNumber(if kind == "hatch" then 0.12 else 0.18, 0.34)
		local frame2 = Instance.new("Frame")
		frame2.BorderSizePixel = 0
		frame2.AnchorPoint = Vector2.new(0, 0.5)
		frame2.Position = UDim2.fromOffset(xOffset2, 0)
		frame2.Size = UDim2.fromOffset(
			xOffset,
			random:NextNumber(1.5, if i % 5 == 0 then 8 else 4.5) * (ctx.uiScale or 1)
		)
		frame2.ZIndex = 41
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = numberSequence
		uiGradient.Parent = frame2
		frame2.Parent = frame
		frame.Parent = celImpactStrokes
		table.insert(frames, frame2)
	end
	celImpactStrokes.Parent = ctx.gui
	return celImpactStrokes, frames
end

function DivineCelestial:_frameStart(kind: string, worldPoint: Vector3, adornees)
	self:_frameEnd()
	local ctx = self.ctx
	local hls = {}
	for _, adornee in ipairs(adornees) do
		if adornee and adornee.Parent then
			local celImpact = Instance.new("Highlight")
			celImpact.Name = "CelImpact"
			celImpact.DepthMode = Enum.HighlightDepthMode.Occluded
			celImpact.FillTransparency, celImpact.OutlineTransparency = 0, 1
			celImpact.FillColor = black
			celImpact.Adornee = adornee
			celImpact.Parent = ctx.folder
			table.insert(hls, celImpact)
		end
	end
	local celImpactFrame = Instance.new("ColorCorrectionEffect")
	celImpactFrame.Name = "CelImpactFrame"
	celImpactFrame.Parent = Lighting
	local gui
	local strokes = {}
	if kind ~= "reveal" then gui, strokes = self:_strokes(worldPoint, kind) end
	self.frame = { kind = kind, t0 = self.fclock, hls = hls, cc = celImpactFrame, gui = gui, strokes = strokes or {} }
	self:_frameStep()
end

function DivineCelestial:_frameStep()
	local frame = self.frame
	if not frame then return end
	local difference = self.fclock - frame.t0
	local reduced = self.reduced

	local cc = frame.cc
	local function set(brightness, contrast, saturation, tintColor, fillColor, backgroundColor)
		cc.Brightness = brightness
		cc.Contrast = contrast
		cc.Saturation = saturation
		cc.TintColor = tintColor
		for _, hl in ipairs(frame.hls) do
			hl.FillColor = fillColor
			hl.FillTransparency = 0
		end
		for _, stroke in ipairs(frame.strokes) do
			stroke.BackgroundColor3 = backgroundColor
		end
	end
	if frame.kind == "land" then
		if difference < 0.075 then
			set(if reduced then 0.25 else 0.62, 1, -1, color, black, black)
		elseif difference < 0.15 and not reduced then
			set(-0.62, 1, -1, fromRGB(255, 214, 150), color, color)
		elseif difference < 0.47 then
			local smoothed = smooth((difference - 0.15) / 0.32)
			set(
				lerp(0.18, 0, smoothed), lerp(0.5, 0, smoothed), lerp(-0.6, 0, smoothed), color:Lerp(white, smoothed),
				black, black
			)
			for _, hl in ipairs(frame.hls) do
				hl.FillTransparency = 1
			end
			for _, stroke in ipairs(frame.strokes) do
				stroke.BackgroundTransparency = smoothed
			end
		else
			return self:_frameEnd()
		end
	elseif frame.kind == "hatch" then
		if difference < 0.09 then
			set(if reduced then 0.3 else 0.7, 1, -1, fromRGB(255, 242, 214), black, black)
		elseif difference < 0.165 and not reduced then
			set(-0.55, 1, -1, fromRGB(200, 180, 255), v3, v3)
		elseif difference < 0.5650000000000001 then
			local smoothed = smooth((difference - 0.165) / 0.4)
			set(
				lerp(0.3, 0, smoothed), lerp(0.4, 0, smoothed), lerp(-0.4, 0, smoothed), color:Lerp(white, smoothed),
				black, v3
			)
			for _, hl in ipairs(frame.hls) do
				hl.FillTransparency = 1
			end
			for _, stroke in ipairs(frame.strokes) do
				stroke.BackgroundTransparency = smoothed
			end
		else
			return self:_frameEnd()
		end
	elseif difference < 0.075 and not reduced then
		set(-0.6, 0.9, -1, fromRGB(220, 210, 255), v3, v3)
	elseif difference < 0.975 then
		local smoothed = smooth((difference - 0.075) / 0.9)
		set(lerp(0.12, 0, smoothed), lerp(0.25, 0, smoothed), lerp(0.35, 0, smoothed), white, black, black)
		for _, hl in ipairs(frame.hls) do
			hl.FillTransparency = 1
		end
	else
		return self:_frameEnd()
	end
end

function DivineCelestial:_frameEnd()
	local frame = self.frame
	if not frame then return end
	self.frame = nil
	for _, hl in ipairs(frame.hls) do
		hl:Destroy()
	end
	if frame.cc then frame.cc:Destroy() end
	if frame.gui then frame.gui:Destroy() end
end

function DivineCelestial:_landingFrame(_: number)
	local list = { self.bEgg or self.egg and self.egg.model }
	self:_frameCam(2.4, 2.2, 0.45, 72)
	self:_frameStart("land", self.eggGround + Vector3.new(0, 1.5, 0), list)
	self.stopFor = if self.reduced then 0.05 else 0.11
end

function DivineCelestial:_hatchFrame(p: number)
	self:_shellBurst(p)

	if not self.cre.Beast then self.ghostTau = 1.6 end
	local models = { self.bEgg }
	if self.creature and self.creature.model then table.insert(models, self.creature.model) end
	local egg = self.egg
	self:_frameCam(3, 1.4, 1.3, 74)
	self:_frameStart("hatch", if egg then egg.center.Position else self.eggRest, models)
end

function DivineCelestial:_frameCam(p: number, p2: number, p3: number, fov: number)
	local currentCamera = Workspace.CurrentCamera
	local egg = self.egg
	local w = if egg then egg.w else 18
	local h = if egg then egg.h else 22
	local v
	if currentCamera then
		v = flat(currentCamera.CFrame.Position - self.eggGround, -self.ctx.fwd)
	else
		v = -self.ctx.fwd
	end
	local look = self.eggGround + Vector3.yAxis * h * p3

	local pos
	local maxDistance = -1
	for _, v6 in ipairs({ 0, 0.6, -0.6, 1.2, -1.2, math.pi }) do
		local cframe = CFrame.fromAxisAngle(Vector3.yAxis, v6) * v
		local sum = self.eggGround + cframe * w * p + Vector3.yAxis * p2
		local unblock = self:_unblock(sum, look)
		local distance = (unblock - look).Magnitude
		if (unblock - sum).Magnitude < 0.5 then
			pos = unblock
			break
		end

		if distance > maxDistance then
			pos = unblock
			maxDistance = distance
		end
	end
	self.fCam = { pos = pos, look = look, fov = fov, t0 = self.fclock, snapped = false }
end

function DivineCelestial:_creBox()
	local creature = self.creature
	if creature and creature.Bounds then return creature:Bounds() end
	if creature and creature.model then return creature.model:GetBoundingBox() end
	return CFrame.new(self.eggGround), Vector3.new(10, 10, 10)
end

function DivineCelestial:_grow(p: number)
	local creature = self.creature
	self.gNow = p
	if creature.SetGrow then
		creature:SetGrow(p)
		return
	end
	if creature.model then
		self.modelBase = self.modelBase or creature.model:GetScale()
		pcall(function() creature.model:ScaleTo(self.modelBase * p) end)
	end
end

function DivineCelestial:_creatureLook()
	local creature = self.creature

	if creature and creature.hl then
		creature.hl.OutlineColor = fromRGB(255, 230, 176)
		creature.hl.OutlineTransparency = 0.3
	end
end

function DivineCelestial:_mutationBuild()
	local ctx = self.ctx
	local hatch = ctx.hatch
	if not self.m or not AwakeningConfig.HasMutation(hatch) then return end
	local creature = self.creature
	local success, result = pcall(MutationBeats.new, {
		hatch = hatch, model = creature.model, gui = ctx.gui, folder = ctx.folder, sfx = ctx.sfx, uiScale = ctx.uiScale
			or 1,
		base = 1,
		silhouette = creature.hl, noRay = true, deferAnnounce = true,
		fusionColors = { fromRGB(255, 228, 160), fromRGB(150, 228, 255), fromRGB(255, 246, 226) },
		setScale = function(scale) self:_grow(scale) end,
		box = function() return self:_creBox() end,
	})
	if success and result then
		self.beats = result
	else
		warn("[HatchCine.DivineCelestial] mutation beats unavailable:", result)
	end
end

function DivineCelestial:_mutStep(now: number, p: number)
	local cfg = self.ctx.cfg
	local beats = self.beats
	if not beats or self.skipped then return end
	if cfg.MutStart <= now and not beats.started then
		local _, vector = self:_creBox()
		beats.H0, beats.W0, beats.R0 = vector.Y, math.max(vector.X, vector.Z), math.max(vector.X, vector.Z) * 0.5
		beats:Begin()
	end
	if beats.started then beats:Step(p) end
end

function DivineCelestial:_gather(now: number)
	local cfg = self.ctx.cfg
	if self.skipped or not self.hatchT then return end
	local difference = cfg.Reveal - cfg.Gather
	self:_once("gatherStreams", difference <= now, function()
		local _, vector = self:_creBox()
		local v = math.max(vector.X, vector.Z) * 0.5
		self.gStreams = streamSet(self.ctx.folder, if self.lite then 6 else 12, {
			cols = { color, cyan, violet, gold }, w = math.clamp(v * 0.06, 0.4, 3.5), life = 0.6,
			r0 = math.max(v, vector.Y * 0.5) * 2.4 + 6, y0 = 0, ys = vector.Y * 0.45, yT = 0, t0 = difference + 0.05, t1 = cfg.Reveal
				- 0.12,
			stagger = cfg.Gather * 0.6,
		})
		self:_sfx("dvCelFusion")
	end)
	if self.gStreams then
		if cfg.Reveal <= now then
			killStreams(self.gStreams)
			self.gStreams = nil
		else
			local creBox = self:_creBox()
			stepStreams(self.gStreams, now, creBox.Position)
		end
	end

	local creBox, vector = self:_creBox()
	local v = math.max(vector.X, vector.Y, vector.Z) * 0.5
	local currentCamera = Workspace.CurrentCamera
	local v6 = if currentCamera then flat(creBox.Position - currentCamera.CFrame.Position) else -self.ctx.fwd
	self.backHost.CFrame = CFrame.new(creBox.Position + v6 * v * 0.9 + Vector3.yAxis * v * 0.1)
	local product = smooth(seg(now, cfg.Hatch + 0.3, cfg.Hatch + 1.5))
		* (1 - smooth(seg(now, cfg.Reveal + 0.2, cfg.Reveal + 1.4)))
	local smoothed = smooth(seg(now, difference, cfg.Reveal))
	local product2 = product * (0.55 + 0.45 * smoothed)
	self.backGlow.Size = NumberSequence.new(v * (2 + 0.6 * smoothed))
	self.backGlow.Transparency = NumberSequence.new(1 - 0.42 * product2)
	local backRate = if product2 > 0.02 then 10 else 0
	if backRate ~= self.backRate then
		self.backRate = backRate
		self.backGlow.Rate = backRate
	end
	self.backLight.Brightness = 3 * product2
	self.backLight.Range = math.clamp(v * 2, 20, 60)
	local creature = self.creature
	if creature and creature.hl and now < cfg.Reveal then
		creature.hl.OutlineTransparency = lerp(0.3, 0, smoothed)
		creature.hl.OutlineColor = fromRGB(255, 230, 176):Lerp(v3, smoothed)
	end
end

function DivineCelestial:_reveal(revealT: number)
	local _ctx = self.ctx
	self.revealT = revealT
	killStreams(self.gStreams)
	self.gStreams = nil
	local beats = self.beats
	if beats then
		beats.sil, beats.hl = nil, nil
		pcall(beats.Announce, beats)
	end
	local storm = self.storm
	self.storm = nil
	pcall(self.drop, self, revealT)
	self.storm = storm
	if storm then pcall(storm.Release, storm, revealT, self:_creBox().Position) end
	local models = {}
	if self.creature and self.creature.model then table.insert(models, self.creature.model) end
	self:_frameStart("reveal", self:_creBox().Position, models)
	self:_at(revealT + 0.5, function() self:_sfx("dvEyes") end)
end

function DivineCelestial:_riderBuild()
	local ctx = self.ctx
	self.rk = 1
	if self.gF <= 1.01 then return end
	local gF = self.gF
	local success, result = pcall(function()
		local character = Players.LocalPlayer and Players.LocalPlayer.Character
		assert(character, "no character")
		local archivable = character.Archivable
		character.Archivable = true
		local characterClone = character:Clone()
		character.Archivable = archivable
		characterClone:ScaleTo(characterClone:GetScale() * gF)
		local avatarActor, err = AvatarActor.new(characterClone, ctx.folder)
		characterClone:Destroy()
		assert(avatarActor, err)
		avatarActor.model.Name = "HatchCineRider"
		avatarActor:Hide()
		local v
		if ctx.spear and ctx.spear.model then
			local CineSpear = require(script.Parent:WaitForChild("CineSpear"))
			local cineSpear = CineSpear.new(
				ctx.spear.model,
				ctx.spear.model:GetPivot().Position - Vector3.new(0, 10, 0),
				ctx.folder
			)
			if cineSpear then
				cineSpear.model:ScaleTo(cineSpear.model:GetScale() * gF)
				cineSpear.model.Name = "HatchCineRiderSpear"
				cineSpear.handleOff = cineSpear.handle.CFrame:ToObjectSpace(cineSpear.model:GetPivot())
				cineSpear.length = (cineSpear.length or 4) * gF
				cineSpear.tipAxis = ctx.spear.tipAxis
				cineSpear:SetVisible(false)
				v = cineSpear
			end
		end
		self.bigRider = { A = avatarActor, S = v }
		self.rk = gF
	end)
	if not success then
		warn("[HatchCine.DivineCelestial] big rider failed (the normal-size rider rides):", result)
	end
end

function DivineCelestial:_riderParts()
	if self.bigRider then return self.bigRider.A, self.bigRider.S, self.rk end
	return self.ctx.actor, self.ctx.spear, 1
end

function DivineCelestial:_rider2(punchT: number, _: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	if punchT < cfg.RiderOn then return end
	local riderA, v, v6 = self:_riderParts()
	if not riderA then return end
	local creature = self.creature
	local cframe = creature:SeatCF()
	local skipped = self.skipped
	local smoothed = if skipped then 1 else smooth(seg(punchT, cfg.RiderOn + 0.2, cfg.RiderOn + 0.8))
	local smoothed2 = if skipped then 0 else smooth(seg(punchT, cfg.SpearRaise, cfg.SpearRaise + 0.18))
	local seg2 = seg(punchT, cfg.SpearRaise + 0.12, cfg.Thrust)
	local alpha = if skipped then 1 else 1 - (1 - seg2) ^ 3
	local ride = self.cre.Ride or {}
	local product = (
		lerp(ride.Crouch or 0.8, ride.CrouchTall or 0.3, smoothed)
		+ 0.2 * smoothed2 * (1 - alpha)
		- 0.06 * alpha
	)
		* v6
	local result = blend(v4.rideLow, v4.rideTall, smoothed)
	if smoothed2 > 0 then result = blend(result, v4.rideWind, smoothed2 * (1 - alpha)) end
	if alpha > 0 then result = blend(result, v4.rideRaise, alpha) end
	result.Waist = (result.Waist or identity) * Euler(math.sin(punchT * 2.1) * 1.4)
	riderA:SetPose(cframe * CFrame.new(0, riderA.standOffset - product, 0), result)
	local headCF = creature:HeadCF()
	riderA:Look(headCF.Position + headCF.LookVector * 40 * v6 + Vector3.yAxis * (8 * alpha * v6), 1)
	local v7 = cframe.LookVector
	if math.abs(v7.Y) > 0.95 then v7 = ctx.fwd end
	riderA:LegIK("Left", creature:FootPoint("Left"), v7, 1)
	riderA:LegIK("Right", creature:FootPoint("Right"), v7, 1)
	riderA:ArmIK("Left", creature:GripPoint(), -cframe.RightVector * 0.8 - Vector3.new(0, 0.5, 0), 1)
	local spear = self.cre.Spear or {}
	local lerped = (spear.LowTip or Vector3.new(0.45, -0.3, -1)):Lerp(
		spear.RaiseTip or Vector3.new(0.06, 1, -0.14),
		alpha
	)
	local worldVector = cframe:VectorToWorldSpace(lerped.Unit)
	local cframe2
	if v and v.model then
		local tipAxis = v.tipAxis
		local cross = tipAxis:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = tipAxis:Cross(Vector3.xAxis) end
		cframe2 = CFrame.new(riderA:GripPoint("Right"))
			* DivineFx.align(tipAxis, worldVector, cross.Unit, cframe.RightVector)
		self.spearTip = cframe2.Position + worldVector * (v.length * 0.55)
	end
	if not self.riderShown then
		self.riderShown = true
		riderA:Show()
		if v then v:SetVisible(true) end
	end
	riderA:Commit()
	if v and cframe2 then v:SetHandle(cframe2) end
	self.riderA = riderA

	if not self.riderKey then
		local upperTorso = riderA.parts and (riderA.parts.UpperTorso or riderA.parts.Torso)
		if upperTorso then
			local celRiderKey = Instance.new("PointLight")
			celRiderKey.Name = "CelRiderKey"
			local color = fromRGB(255, 242, 224)
			local range = math.min(60, 10 * v6)
			celRiderKey.Color = color
			celRiderKey.Range = range
			celRiderKey.Brightness = 1.6
			celRiderKey.Shadows = false
			celRiderKey.Parent = upperTorso
			self.riderKey = celRiderKey
		end
		local celRiderOutline = Instance.new("Highlight")
		celRiderOutline.Name = "CelRiderOutline"
		celRiderOutline.FillTransparency = 1
		celRiderOutline.OutlineColor = fromRGB(34, 24, 12)
		celRiderOutline.OutlineTransparency = 0.5
		celRiderOutline.DepthMode = Enum.HighlightDepthMode.Occluded
		celRiderOutline.Parent = riderA.model
		self.riderOutline = celRiderOutline
	end
end

function DivineCelestial:ascend(punchT: number, p: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	if punchT < cfg.Hatch then return end
	self:_once("hatch", true, function() self:hatch(punchT) end)
	local difference = punchT - self.hatchT
	local creature = self.creature
	local cst = self.cst
	local beast = self.cre.Beast

	local v = difference
	local ghostTau = self.ghostTau
	if ghostTau and not beast then
		local emergence = self.cre.Emergence or { Start = 0.15, Duration = 4.1 }
		local sum = emergence.Start + emergence.Duration
		if difference < 0.15 then
			v = ghostTau
		else
			v = math.max(difference, ghostTau + (difference - 0.15) * (sum - ghostTau) / math.max(sum - 0.15, 0.1))
		end
	end
	local reveal = cfg.Reveal
	cst.shade = if self.skipped then 0 else 1 - smooth(seg(punchT, reveal, reveal + 0.32))
	cst.eyes = if self.skipped then 1 else smooth(seg(punchT, reveal + 0.02, reveal + 0.35))
	cst.look = ctx.cam.pos
	cst.lookW = smooth(seg(punchT, reveal - 1.3, reveal - 0.5))
		* (1 - smooth(seg(punchT, cfg.CloseUp, cfg.CloseUp + 0.6)))
	local v6
	if reveal <= punchT then
		v6 = smooth(seg(punchT, reveal, reveal + 0.18)) * (1 - smooth(seg(punchT, reveal + 1.1, reveal + 1.7)))
	else
		v6 = 0
	end
	cst.jaw = v6
	cst.lift = v6
	cst.energy = if punchT >= reveal and punchT < reveal + 1.1 then seg(punchT, reveal, reveal + 1.1) else nil
	cst.hero = cfg.HeroStart <= punchT
	creature:Step(v, p, cst)
	if beast then self:beast(punchT, v, p) end
	if self.cascade and cfg.CloseUp <= punchT and not self.cascadeOff then
		self.cascadeOff = true
		self.cascade.Rate = 0
	end

	for i, bodyRing in ipairs(self.bodyRings) do
		local v7 = if cst.energy then cst.energy - (i - 1) * 0.2 else -1
		if v7 > 0 and v7 < 1 and creature.PathFrame then
			bodyRing:set(
				creature:PathFrame(creature:Length() * (1 - v7)) * CFrame.Angles(math.rad(90), 0, 0),
				creature:Girth() * 0.95,
				0.4 * (self.gNow or 1),
				math.sin(math.pi * v7) * 0.95
			)
		else
			bodyRing:hide()
		end
	end

	for _, ribbon in ipairs(self.ribbons) do
		local enabled = punchT < cfg.CloseUp
		ribbon.y += p * 13
		ribbon.a += p * 4.2 * ribbon.dir
		if ribbon.y > 60 then
			ribbon.y = 2
			ribbon.trail.Enabled = false
			ribbon.skip = 2
		end
		if ribbon.skip then
			ribbon.skip -= 1
			if ribbon.skip <= 0 then
				ribbon.skip = nil
				ribbon.trail.Enabled = enabled
			end
		elseif ribbon.trail.Enabled ~= enabled then
			ribbon.trail.Enabled = enabled
		end
		local v7 = math.sin(ribbon.a * 0.7) * 1.8 + 11.5
		ribbon.part.CFrame = CFrame.new(
			self.eggGround + Vector3.new(math.cos(ribbon.a) * v7, ribbon.y, math.sin(ribbon.a) * v7)
		)
	end

	self:_once("breath", punchT >= reveal - 1 and punchT < reveal, function() self:_sfx("dvBreath") end)
	self:_once("raise", punchT >= cfg.SpearRaise and punchT < cfg.Thrust, function()
		self:_sfx("dvRaise")
		if self.storm then self.storm:Raise(punchT) end
	end)
	local dvThrust = self.Bank.dvThrust
	self:_once(
		"thrust",
		punchT >= cfg.Thrust - dvThrust.peak and punchT < cfg.Thrust,
		function()
			self:_sfx("dvThrust", { start = math.max(0, punchT - (cfg.Thrust - dvThrust.peak)) })
		end
	)
	self:_once("drop", reveal <= punchT, function() self:_reveal(punchT) end)
	self:_once("clearAnnounce", cfg.Pullback <= punchT, function()
		if self.beats then pcall(self.beats.ClearAnnounce, self.beats, 0.4) end
	end)
	self:_once("thrustHit", punchT >= cfg.Thrust and punchT < cfg.HeroStart, function()
		if self.storm and self.spearTip then self.storm:Release(punchT, self.spearTip) end
		self.sky:Pulse(punchT, 1.2)
		ctx.cam:Shake(0.08, 0.4)
		self.punchT = punchT
	end)
	self:_rider2(punchT, p)
end

function DivineCelestial:_fitDist(vector: Vector3, degrees: number, p: number): number
	local v = math.tan(math.rad(degrees) / 2)
	local currentCamera = Workspace.CurrentCamera
	local v6 = if currentCamera then currentCamera.ViewportSize.X / math.max(currentCamera.ViewportSize.Y, 1) else 1.7
	local max = math.max(vector.X, vector.Z)
	return math.max(vector.Y * 0.5 / v, max * 0.5 / (v * v6)) * p + max * 0.35
end

function DivineCelestial:_seatSide()
	if self.side then return self.side end
	local seatCF = self.creature:SeatCF()
	local currentCamera = Workspace.CurrentCamera
	local dot = if currentCamera then (currentCamera.CFrame.Position - seatCF.Position):Dot(seatCF.RightVector) else 1
	self.side = if dot >= 0 then 1 else -1
	return self.side
end

function DivineCelestial:_shotAt(kind: string, p: number)
	local cfg = self.ctx.cfg
	local creBox, vector = self:_creBox()
	local position = creBox.Position
	local gy = self.gy
	local currentCamera = Workspace.CurrentCamera

	if not self.wideDir then
		local vector_2 = if currentCamera then flat(currentCamera.CFrame.Position - position) else -self.ctx.fwd
		local flat2 = flat(-self.ctx.fwd)
		self.wideDir = (flat2 * 0.88 + (vector_2 - flat2 * vector_2:Dot(flat2)) * 0.4).Unit
	end
	local wideDir = self.wideDir
	local beats = self.beats
	if kind == "wide" or kind == "hold" then
		local zoomK = if beats and beats.started and not beats.finished then beats:ZoomK() else 1
		local lerped = if kind == "hold" then lerp(1, 0.9, smooth(seg(p, cfg.Reveal - cfg.Gather, cfg.Reveal))) else 1
		local product = self:_fitDist(vector, 60, 1.25) * zoomK * lerped
		local vector3 = Vector3.new(position.X, gy, position.Z)
		local v = vector3 + wideDir * product + Vector3.yAxis * math.max(3, vector.Y * 0.12)
		local position2 = position + Vector3.yAxis * vector.Y * 0.08
		if beats and beats.started then
			position2 += beats:LookOffset()
			v += beats:ShakeOffset(v)
		end
		return v, position2, 60
	end
	local _, _, v = self:_riderParts()
	local seatCF = self.creature:SeatCF()
	self:_seatSide()
	local position2 = seatCF.Position + Vector3.new(0, 2.2, 0) * v
	if kind == "reveal" then
		local fitDist = self:_fitDist(vector, 62, 1.15)
		local smoothed = smooth(seg(p, cfg.Reveal, cfg.CloseUp))
		local vector3 = Vector3.new(position.X, gy, position.Z)
		return
			vector3 + wideDir * fitDist * lerp(0.95, 0.9, smoothed) + Vector3.yAxis * lerp(vector.Y * 0.1, vector.Y * 0.18, smoothed),
			position + Vector3.yAxis * vector.Y * 0.12,
			62
	elseif kind == "close" then
		local smoothed = smooth(seg(p, cfg.CloseUp, cfg.Sweep))
		local result = self:_closeYaw(position2, v)
		local rel = self:_rel(position2, result, lerp(15, 12.5, smoothed) * v, lerp(-1.8, -0.7, smoothed) * v)
		return rel, position2 + Vector3.new(0, 0.9, 0) * v, lerp(60, 54, smoothed)
	elseif kind == "sweep" then
		local smoothed = smooth(seg(p, cfg.Sweep, cfg.Pullback))
		local sum = self:_closeYaw(position2, v) + lerp(0, 1.45, smoothed) * (self.sweepDir or 1)
		local rel = self:_rel(position2, sum, lerp(12.5, 24, smoothed) * v, lerp(-0.7, 5.5, smoothed) * v)
		local spearTip = self.spearTip or position2
		local lerpedPosition = position2:Lerp(spearTip, 0.25 * smooth(seg(p, cfg.SpearRaise, cfg.Thrust)))
		return rel, lerpedPosition, lerp(56, 54, smoothed)
	elseif kind == "pull" then
		local smoothed = smooth(seg(p, cfg.Pullback, cfg.HeroStart))
		local shotAt, v6, v7 = self:_shotAt("sweep", cfg.Pullback)
		local fitDist = self:_fitDist(vector, 64, 1.45)
		local unit = (flat(shotAt - position) * 0.3 + wideDir * 0.7).Unit
		local sum = Vector3.new(position.X, gy, position.Z) + unit * fitDist + Vector3.yAxis * vector.Y * 0.32
		local alpha = 1 - (1 - smoothed) ^ 2.2
		return shotAt:Lerp(sum, alpha), v6:Lerp(position + Vector3.yAxis * vector.Y * 0.1, alpha), lerp(v7, 64, alpha)
	end
	return currentCamera.CFrame.Position, position, 60
end

function DivineCelestial:_closeYaw(position: Vector3, p: number)
	if self.cYaw then return self.cYaw end
	local revealCam = self.cre.RevealCam or {}
	local seatYaw = self:_seatYaw(revealCam.RiderYaw or revealCam.OrbitYaw or 1.8, revealCam)
	local riderParts = self:_riderParts()
	local position2 =
		if riderParts and riderParts.cf and riderParts.cf.Head then riderParts.cf.Head.Position else position
	local creature = self.creature
	local function clear(p2: number): boolean
		if not creature.Occluded then return true end
		local rel = self:_rel(position, p2, p * 13, p * -1)
		return not creature:Occluded(rel, position2)
	end
	local cYaw = seatYaw
	for _, v in ipairs({ 0, 0.3, -0.3, 0.6, -0.6, 0.9, -0.9 }) do
		if clear(seatYaw + v) then
			cYaw = seatYaw + v
			break
		end
	end

	self.cYaw = cYaw
	self.sweepDir = if clear(cYaw + 0.8) then 1 elseif clear(cYaw - 0.8) then -1 else 1
	return cYaw
end

function DivineCelestial:showCard()
	if self.card or self.cardTried then return end
	self.cardTried = true
	local ctx = self.ctx
	local RewardCard = require(script.Parent.Parent:WaitForChild("RewardCard"))
	local success, result = pcall(RewardCard.Atmosphere, {
		gui = ctx.gui, folder = ctx.folder, model = self.creature and self.creature.model,
		rarity = ctx.hatch and ctx.hatch.Rarity, dof = false,
	})
	if success and result then self.atmo = result end
	local combined
	if self.m and AwakeningConfig.HasMutation(ctx.hatch) then
		local success2, result2 = pcall(AwakeningConfig.Odds, self.m, ctx.hatch)
		if success2 and result2 then combined = result2.combined end
	end
	local done = self.beats ~= nil and not self.skipped and self.beats.oc ~= nil and self.beats.oc.done == true
	local success2, result2 = pcall(RewardCard.New, ctx.gui, ctx.hatch, {
		uiScale = ctx.uiScale or 1, atmo = self.atmo, style2 = true,
		staticOdds = done and combined ~= nil and combined >= 2, oddsDelay = 0.45, overall = combined,
	})
	if not success2 or not result2 then
		warn("[HatchCine.DivineCelestial] reward card failed:", result2)
		return
	end
	self.card = result2
	pcall(function()
		local rarityTitle = result2.root:FindFirstChild("RarityTitle", true)
		local titleLabel
		local textSize = 0
		for _, label in ipairs(rarityTitle and rarityTitle:GetDescendants() or {}) do
			if label:IsA("TextLabel") and textSize < label.TextSize then
				titleLabel = label
				textSize = label.TextSize
			end
		end
		self.titleLabel = titleLabel
	end)
end

function DivineCelestial:_unblock(vector3: Vector3, origin: Vector3): Vector3
	if not self.unParams then
		local filterDescendantsInstances = { self.ctx.folder }
		for _, childName in ipairs({ "Effects", "Projectiles" }) do
			local child = Workspace:FindFirstChild(childName)
			if child then table.insert(filterDescendantsInstances, child) end
		end
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then table.insert(filterDescendantsInstances, player.Character) end
		end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		self.unParams = raycastParams
	end
	local direction = vector3 - origin
	if direction.Magnitude < 1 then return vector3 end
	local raycastResult = Workspace:Raycast(origin, direction, self.unParams)
	if raycastResult then
		local clamped = math.max((raycastResult.Position - origin).Magnitude - 3, 4)
		return origin + direction.Unit * clamped
	end
	return vector3
end

local list2 = {
	{ "wide", "MutStart", 0 },
	{ "hold", "Gather", 0.9 },
	{ "reveal", "Reveal", 0 },
	{ "close", "CloseUp", 0.9 },
	{ "sweep", "Sweep", 1 },
	{ "pull", "Pullback", 0 },
}

function DivineCelestial:_shot2(now: number)
	local cfg = self.ctx.cfg
	if now < cfg.MutStart then
		local shot, v, v6, v7 = self:shot(now)
		return shot, v, v6, v7, nil
	end
	if cfg.HeroStart <= now then
		local actor = self.ctx.actor
		local actor2 = self:_riderParts()
		self.ctx.actor = actor2
		local success, v, v6, v7 = pcall(self._heroFit, self)
		self.ctx.actor = actor
		if not success then v, v6, v7 = self:_shotAt("pull", cfg.HeroStart) end
		local smoothed = smooth(seg(now, cfg.HeroStart, cfg.HeroStart + 1.6))
		if smoothed < 1 then
			local shotAt, v8, v9 = self:_shotAt("pull", cfg.HeroStart)
			v = shotAt:Lerp(v, smoothed)
			v6 = v8:Lerp(v6, smoothed)
			v7 = lerp(v9, v7, smoothed)
		end
		return v, v6, v7, false, 4
	end
	local cutDone2 = 1
	for i, item in ipairs(list2) do
		local v = if item[2] == "Gather" then cfg.Reveal - cfg.Gather else cfg[item[2]]
		if v <= now then cutDone2 = i end
	end
	local item = list2[cutDone2]
	local v = if item[2] == "Gather" then cfg.Reveal - cfg.Gather else cfg[item[2]]
	local shotAt, v6, v7 = self:_shotAt(item[1], now)
	shotAt = self:_unblock(shotAt, v6)
	local flag = false
	if item[3] > 0 and cutDone2 > 1 then
		local progress = (now - v) / item[3]
		if progress < 1 then
			local shotAt2, origin, v8 = self:_shotAt(list2[cutDone2 - 1][1], now)
			shotAt2 = self:_unblock(shotAt2, origin)
			local smoothed = smooth(progress)
			shotAt = shotAt2:Lerp(shotAt, smoothed)
			v6 = origin:Lerp(v6, smoothed)
			v7 = lerp(v8, v7, smoothed)
		end
	elseif item[3] == 0 and self.cutDone2 ~= cutDone2 then
		self.cutDone2 = cutDone2
		flag = cutDone2 > 1 and item[1] ~= "pull"
	end

	if self.punchT then v7 += math.exp(-(now - self.punchT) * 4) * 8 end
	return shotAt, v6, v7, flag, if now >= cfg.Reveal - cfg.Gather then 5 else 4
end

function DivineCelestial:_look(vector3: Vector3, gazeW: number, p: number)
	local actor = self.ctx.actor
	local position = actor and actor.cf and actor.cf.Head and actor.cf.Head.Position
	if not position then return end
	local vector = vector3 - position
	local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
	local magnitude = vector3_2.Magnitude
	local v = if magnitude > 0.05 then vector3_2 / magnitude else self.faceIn or Vector3.new(0, 0, -1)
	local angle = math.atan2(vector.Y, math.max(magnitude, 0.05))
	angle = math.clamp(angle, math.rad(-55), math.rad(30))
	local unit = (v * math.cos(angle) + Vector3.yAxis * math.sin(angle)).Unit
	if not self.gazeDir then self.gazeDir = unit end
	local alpha = 1 - math.exp(-p * 4.2)
	local lerped = self.gazeDir:Lerp(unit, alpha)
	self.gazeDir = if lerped.Magnitude > 0.001 then lerped.Unit else unit
	self.gazeW = gazeW
	actor:Look(position + self.gazeDir * 12, gazeW, 0.3)
end

function DivineCelestial:Step(p: number, p2: number)
	local ctx = self.ctx
	local cfg = ctx.cfg
	if self.failedBuild then return Divine.Step(self, p, p2) end
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 12, ctx.cam.cam.FieldOfView
	end
	self.fclock += p2

	local v = p2
	if self.stopFor > 0 then
		local min = math.min(self.stopFor, p2)
		self.stopFor -= min
		self.tOff += min
		v = p2 - min
	end
	local now = p - self.tOff
	if self.frame then self:_frameStep() end
	if self.skipped then
		self:_world(now, p2)
		return self:_heroOnly(p2)
	end
	self.now = now
	self:_runSched(now)
	if ctx.actor then
		if now < cfg.Impact + 0.05 then self:_actor(now, v) end
	elseif ctx.spear and now >= cfg.Impact - 0.03 then
		self:_once("spearGone", true, function() ctx.spear:SetVisible(false) end)
	end
	self:actI(now, v)
	self:fall(now, v)
	self:impact(now, v)
	self:awaken(now, v)
	self:ascend(now, v)
	self:_common(now, v)
	self:_world(now, v)
	self:_eggSkin(now, v)
	self:_descent(now, v)
	self:_awakenFx(now)
	self:_mutStep(now, v)
	self:_gather(now)
	self:_celAudio(now)
	if now >= cfg.HeroStart then self:heroUI(now, v) end
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end
	if self.bigRider and self.bigRider.S and self.bigRider.S.StepVfx then
		pcall(self.bigRider.S.StepVfx, self.bigRider.S)
	end
	local v6, v7, v8, v9, v10 = self:_shot2(now)

	if now >= cfg.Realize + 0.72 and now < cfg.Impact and self.eggCenter then
		v7 = v7:Lerp(self.eggCenter, 0.42 * (1 - smooth(seg(now, cfg.Impact - 0.45, cfg.Impact))))
	end

	local fCam = self.fCam
	if fCam then
		local difference = self.fclock - fCam.t0
		if difference < 0.17 then
			v6 = fCam.pos
			v7 = fCam.look
			v8 = fCam.fov
			if not fCam.snapped then
				fCam.snapped = true
				v9 = true
			end
		elseif difference < 1.2 then
			local smoothed = smooth((difference - 0.17) / 1.03)
			v6 = fCam.pos:Lerp(v6, smoothed)
			v7 = fCam.look:Lerp(v7, smoothed)
			v8 = lerp(fCam.fov, v8, smoothed)
		else
			self.fCam = nil
		end
	end

	if now >= cfg.EggAccel and now < cfg.Impact then
		local seg2 = seg(now, cfg.EggAccel, cfg.Impact - 0.3)
		local smoothed = smooth(seg(now, cfg.Impact - 0.26, cfg.Impact - 0.02))
		v8 = (v8 + 12 * smooth(seg2)) * lerp(1, 0.76, smoothed)
	end
	if v9 then ctx.cam:Snap(v6, v7, v8) end
	local v11 = v10 or (if now >= cfg.Silence and now < cfg.Hatch then 3 else 9)
	ctx.cam:Apply(v6, v7, v8, p2, v11, self.gy + 0.9)
end

function DivineCelestial:_heroOnly(p: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	self.heroT += p
	local now = cfg.HeroStart + 2 + self.heroT
	self.now = now
	self:_runSched(now)
	self:ascend(now, p)
	self:_common(now, p)
	self:_gather(now)
	self:heroUI(now, p)
	if ctx.spear and ctx.spear.StepVfx then ctx.spear:StepVfx() end
	local actor = ctx.actor
	ctx.actor = self:_riderParts()
	local success, v, v6, v7 = pcall(self._heroFit, self)
	ctx.actor = actor
	if not success then
		local creBox, v8 = self:_creBox()
		v = creBox.Position + flat(-ctx.fwd) * v8.Magnitude
		v6 = creBox.Position
		v7 = 60
	end
	if not self.heroSnapped then
		self.heroSnapped = true
		ctx.cam:Snap(v, v6, v7)
	end
	ctx.cam:Apply(v, v6, v7, p, 4, self.gy + 0.9)
end

function DivineCelestial:_celAudioInit()
	local ctx = self.ctx
	if ctx.sfx and ctx.sfx.Extend then ctx.sfx:Extend(v2) end

	self.Bank = setmetatable({ dvFallRise = v2.dvFallRise, dvThrust = v2.dvThrust, dvHymn = v2.dvHymn }, {
		__index = Divine.Bank,
	})

	self.roarN = 0
end

function DivineCelestial:_celAudio(now: number)
	local cfg = self.ctx.cfg
	local sfx = self.ctx.sfx
	self:_once("celScoreA", now >= 2 and now < cfg.Silence, function()
		local celScoreA = self:_sfx("dvCelScoreA", { loop = true, start = math.max(0, now - 2) })
		if celScoreA then celScoreA.Looped = false end
		self.loop.celScoreA = celScoreA
	end)

	local v = cfg.Impact - 0.22
	self:_once("celScoreAHush", now >= v and now < cfg.Silence, function()
		sfx:Ramp(self.loop.celScoreA, 0, 0.12)
	end)
	self:_once(
		"celScoreABack",
		now >= cfg.Impact + 1.4 and now < cfg.Silence,
		function() sfx:Ramp(self.loop.celScoreA, v2.dvCelScoreA.vol * 0.7, 2.5) end
	)

	local music = self.loop.music
	local dvHymn = v2.dvHymn
	if music and music.Parent and now >= cfg.Hatch and now < cfg.Drop then
		local timePosition = dvHymn.drop - (cfg.Drop - now)
		local offset = music.TimePosition - timePosition
		if math.abs(offset) > 1.2 and now < cfg.Drop - cfg.Gather - 0.5 and timePosition > 0 then
			music.TimePosition = timePosition
			music.PlaybackSpeed = 1
		else
			music.PlaybackSpeed = math.clamp(1 - offset * 0.6, 0.92, 1.08)
		end
		self.musicSynced = true
	elseif self.musicSynced and music and music.Parent then
		music.PlaybackSpeed = 1
		self.musicSynced = false
	end
end

function DivineCelestial:Skip()
	if self.skipped then return end
	if self.failedBuild then return Divine.Skip(self) end
	self:_frameEnd()
	self.stopFor = 0
	killStreams(self.cStreams)
	killStreams(self.aStreams)
	killStreams(self.gStreams)
	self.aStreams, self.gStreams = nil, nil
	for _, v in ipairs(self.rib or {}) do
		v.core.Enabled, v.glow.Enabled = false, false
	end
	if self.wisps then self.wisps.Rate = 0 end
	if self.stir then self.stir.Rate = 0 end
	if self.beaconGlow then
		self.beaconGlow.Rate, self.beaconHalo.Rate = 0, 0
		self.beacon.Transparency = 1
		self.beaconLight.Brightness = 0
	end
	if self.backGlow then
		self.backGlow.Rate = 0
		self.backLight.Brightness = 0
	end
	if self.bEgg and not self.bBroken then
		self.bBroken = true
		self.bEgg:Destroy()
		self.bEgg = nil
		self.bCore = nil
	end

	if self.beats then
		self.beats.pendingAnnounce = false
		pcall(self.beats.Skip, self.beats)
		pcall(self.beats.ClearAnnounce, self.beats, 0.1)
		self.beats.sil, self.beats.hl = nil, nil
	end
	if not self.beats and self.gF ~= 1 then self:_grow(self.gF) end
	if self.creature and self.creature.hl then self.creature.hl.OutlineTransparency = 1 end
	for _, key in ipairs({
		"hatch", "drop", "breath", "raise", "thrust", "thrustHit", "gatherStreams", "awakeStreams", "beaconBloom",
	}) do
		self.fired[key] = true
	end
	if not self.bigRider and self.gF > 1.01 then self:_riderBuild() end
	Divine.Skip(self)

	local music = self.loop and self.loop.music
	if music then
		pcall(function() music.TimePosition = v2.dvHymn.drop + 1.5 end)
		self.ctx.sfx:Ramp(music, v2.dvHymn.hero, 1.2)
	end
	if self.ctx.actor then self.ctx.actor:Hide() end
	self.riderShown = false
end

function DivineCelestial:Destroy()
	self:_frameEnd()
	local wRestore = self.wRestore
	self.wRestore = nil
	if self.beats then
		pcall(self.beats.Destroy, self.beats)
		self.beats = nil
	end
	if self.bigRider then
		pcall(function() self.bigRider.A:Destroy() end)
		if self.bigRider.S then pcall(function() self.bigRider.S:Destroy() end) end
		self.bigRider = nil
	end
	if self.bEgg then
		self.bEgg:Destroy()
		self.bEgg = nil
	end
	Divine.Destroy(self)

	if wRestore then
		pcall(lwrite, wRestore)
		pcall(atmWrite, wRestore.atm)
	end
end

return DivineCelestial