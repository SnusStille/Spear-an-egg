local EggStrikeTier = require(script.Parent:WaitForChild("EggStrikeTier"))
local EggStrike = require(script.Parent:WaitForChild("EggStrike"))
require(script.Parent:WaitForChild("EggStrikeSecret"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))
local AwakeningFx = require(script.Parent:WaitForChild("AwakeningFx"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local EggStrikeCosmic = setmetatable({}, { __index = EggStrikeTier })
EggStrikeCosmic.__index = EggStrikeCosmic

local identity = CFrame.identity
local Euler = AvatarActor.Euler
local NS = StrikeFx.NS
local Aim = StrikeFx.Aim
local Tex = StrikeFx.Tex
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function seg(p, p2, p3)
	return clamp01((p - p2) / (p3 - p2))
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function easeIn(p)
	p = clamp01(p)

	return p * p * p
end
local function easeOut(p)
	p = clamp01(p)

	return 1 - (1 - p) ^ 3
end
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
end

EggStrikeCosmic.Audio = {
	Blackout = {
		id = 94159799639750,
		vol = 0.65,
		speed = 0.9,
		highGain = -8,
		midGain = -1,
		reverb = true,
		endFade = 0.35,
	},

	Key = { id = 9116156872, vol = 1.4, speedMin = 0.9, speedMax = 1.12 },
}
EggStrikeCosmic.Text = "What have you done..."

local cosmicCinePreloads = {}
function EggStrikeCosmic.Preload()
	if cosmicCinePreloads.done then return end
	cosmicCinePreloads.done = true
	local cosmicCinePreloads2 = {}
	for k, v in pairs(EggStrikeCosmic.Audio) do
		local cosmicCinePreload = Instance.new("Sound")
		cosmicCinePreload.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
		cosmicCinePreload.Name = "CosmicCinePreload"
		cosmicCinePreload.SoundId = "rbxassetid://" .. tostring(v.id)
		cosmicCinePreload.Volume = 0
		cosmicCinePreload.Parent = SoundService
		cosmicCinePreloads[k] = cosmicCinePreload
		table.insert(cosmicCinePreloads2, cosmicCinePreload)
	end
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(cosmicCinePreloads2) end)
	end)
end

EggStrikeCosmic.THEMES = {
	extinction = {
		pal = {
			core = rgb(236, 255, 196),
			glow = rgb(140, 255, 60),
			deep = rgb(26, 64, 8),
			dust = rgb(104, 112, 64),
			light = rgb(150, 255, 70),
			le = 0.55,
		},
		void = {
			fog = rgb(8, 14, 4),
			tint = rgb(190, 235, 160),
			crack = rgb(150, 255, 60),
			eye = rgb(196, 255, 90),
			frag = rgb(38, 42, 30),
			energy = rgb(140, 255, 60),
		},
		env = {
			clock = 17.7, bright = 1.25,

			ambient = rgb(78, 94, 52), outdoor = rgb(104, 124, 68), exposure = -0.05,
			fog = rgb(52, 66, 30), fogStart = 30, fogEnd = 520,
			atmo = {
				Density = 0.52,
				Color = rgb(116, 146, 66),
				Decay = rgb(38, 52, 18),
				Glare = 0,
				Haze = 2.6,
				Offset = 0.15,
			},
			cc = { Brightness = -0.06, Contrast = 0.26, Saturation = -0.3, TintColor = rgb(205, 240, 168) },
			stars = nil,
			bolt = rgb(150, 255, 60), boltHot = rgb(236, 255, 196), weather = "toxic",
			rain = rgb(150, 205, 80), ash = rgb(84, 90, 56), ring = rgb(150, 255, 60),
		},
	},

	astral = {
		pal = {
			core = rgb(255, 248, 222),
			glow = rgb(255, 204, 92),
			deep = rgb(24, 44, 128),
			dust = rgb(130, 150, 232),
			light = rgb(255, 214, 120),
			le = 0.95,
		},
		void = {
			fog = rgb(4, 6, 22),
			tint = rgb(196, 210, 255),
			crack = rgb(255, 214, 110),
			eye = rgb(120, 190, 255),
			frag = rgb(26, 30, 56),
			energy = rgb(255, 206, 96),
		},
		env = {
			clock = 0.2, bright = 1.6,
			ambient = rgb(40, 52, 110), outdoor = rgb(70, 82, 150), exposure = 0.1,
			fog = rgb(16, 20, 64), fogStart = 260, fogEnd = 2600,
			atmo = {
				Density = 0.26,
				Color = rgb(70, 92, 190),
				Decay = rgb(150, 118, 60),
				Glare = 1.4,
				Haze = 1.1,
				Offset = 0.05,
			},
			cc = { Brightness = 0.02, Contrast = 0.2, Saturation = 0.18, TintColor = rgb(212, 222, 255) },
			stars = 6000,
			bolt = rgb(255, 206, 90), boltHot = rgb(255, 250, 226), weather = "astral",
			ring = rgb(255, 206, 96), ring2 = rgb(90, 140, 255), mote = rgb(255, 222, 140), mote2 = rgb(110, 160, 255),
		},
	},

	default = {
		pal = {
			core = rgb(250, 240, 255),
			glow = rgb(176, 120, 255),
			deep = rgb(40, 16, 96),
			dust = rgb(150, 130, 220),
			light = rgb(186, 140, 255),
			le = 0.9,
		},
		void = {
			fog = rgb(8, 4, 20),
			tint = rgb(220, 200, 255),
			crack = rgb(186, 140, 255),
			eye = rgb(220, 160, 255),
			frag = rgb(34, 26, 52),
			energy = rgb(176, 120, 255),
		},
		env = {
			clock = 0.5, bright = 1.3,
			ambient = rgb(50, 36, 96), outdoor = rgb(80, 60, 140), exposure = 0,
			fog = rgb(24, 14, 56), fogStart = 220, fogEnd = 2200,
			atmo = {
				Density = 0.3,
				Color = rgb(110, 80, 190),
				Decay = rgb(70, 40, 120),
				Glare = 0.8,
				Haze = 1.4,
				Offset = 0.05,
			},
			cc = { Brightness = 0, Contrast = 0.2, Saturation = 0.12, TintColor = rgb(226, 214, 255) },
			stars = 5000,
			bolt = rgb(186, 140, 255), boltHot = rgb(250, 240, 255), weather = "astral",
			ring = rgb(186, 140, 255), ring2 = rgb(110, 160, 255), mote = rgb(220, 190, 255), mote2 = rgb(140, 120, 255),
		},
	},
}
function EggStrikeCosmic.ThemeFor(hatch)
	local text = "default"
	if type(hatch) == "table" then
		local text2 = string.lower(
			tostring(hatch.Model or "") .. " " .. tostring(hatch.Name or "") .. " " .. tostring(hatch.PetId or "")
		)
		if text2:find("extinction") then
			text = "extinction"
		elseif text2:find("astral") then
			text = "astral"
		end
	end
	return EggStrikeCosmic.THEMES[text], text
end

local function part(parent, instance)
	local instance2 = Instance.new(instance.ClassName or "Part")
	instance.ClassName = nil
	instance2.Anchored = true
	instance2.CanCollide = false
	instance2.CanQuery = false
	instance2.CanTouch = false
	instance2.CastShadow = false
	instance2.TopSurface, instance2.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in pairs(instance) do
		instance2[k] = v
	end
	instance2.Parent = parent
	return instance2
end

function EggStrikeCosmic:_ownSound(id: number, volume: number, playbackSpeed: number, options, flag: boolean)
	local foundCosmicCinePreload
	for _, cosmicCinePreload in pairs(cosmicCinePreloads) do
		if typeof(cosmicCinePreload) == "Instance" and cosmicCinePreload.SoundId == "rbxassetid://" .. tostring(id) then
			foundCosmicCinePreload = cosmicCinePreload
		end
	end
	local cosmicCineSfx = if foundCosmicCinePreload then foundCosmicCinePreload:Clone() else Instance.new("Sound")
	cosmicCineSfx.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
	cosmicCineSfx.Name = "CosmicCineSfx"
	cosmicCineSfx.SoundId = "rbxassetid://" .. tostring(id)
	cosmicCineSfx.Volume = volume
	cosmicCineSfx.PlaybackSpeed = playbackSpeed
	if options then
		local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
		local high = options.high or 0
		local mid = options.mid or 0
		local low = options.low or 0
		equalizerSoundEffect.HighGain = high
		equalizerSoundEffect.MidGain = mid
		equalizerSoundEffect.LowGain = low
		equalizerSoundEffect.Parent = cosmicCineSfx
	end
	if flag then
		local reverbSoundEffect = Instance.new("ReverbSoundEffect")
		reverbSoundEffect.DecayTime = 2.6
		reverbSoundEffect.Density = 0.9
		reverbSoundEffect.Diffusion = 0.85
		reverbSoundEffect.DryLevel = -1
		reverbSoundEffect.WetLevel = -14
		reverbSoundEffect.Parent = cosmicCineSfx
	end
	cosmicCineSfx.Parent = SoundService
	table.insert(self.own, cosmicCineSfx)
	return cosmicCineSfx
end

function EggStrikeCosmic:_p(p: string, p2)
	if self.muted then return nil end
	return self.sfxReal:Play(p, p2)
end

function EggStrikeCosmic.new(state)
	EggStrikeCosmic.Preload()
	local cfg = state.cfg
	local base = cfg.Base
	state.cfg = base
	local eggStrikeTier = EggStrikeTier.new(state)
	setmetatable(eggStrikeTier, EggStrikeCosmic)

	eggStrikeTier.preUnveil = 1.5
	function eggStrikeTier.onPreUnveil()
		pcall(function()
			eggStrikeTier.ctx.sfx:Play("charge", { vol = 0.5, speed = 0.8, maxLen = eggStrikeTier.preUnveil + 0.05 })
		end)
	end
	function eggStrikeTier.onUnveil()
		pcall(function()
			local CineSfx = require(script.Parent:WaitForChild("CineSfx"))
			local secColor = CineSfx.Bank and CineSfx.Bank.secColor
			if secColor then
				eggStrikeTier.ctx.sfx:Play("secColor", { vol = secColor.vol or 0.65 })
			else
				eggStrikeTier.ctx.sfx:Play("ruptureBoom", { vol = 0.35, speed = 1.25 })
			end
		end)
	end
	eggStrikeTier.c = cfg
	eggStrikeTier.sfxReal = state.sfx
	eggStrikeTier.own = {}
	eggStrikeTier.once = {}
	eggStrikeTier.parts = {}
	local theme, themeKey = EggStrikeCosmic.ThemeFor(state.hatch)
	eggStrikeTier.theme = theme
	eggStrikeTier.themeKey = themeKey
	eggStrikeTier.pal = theme.pal
	local localPlayer = Players.LocalPlayer
	eggStrikeTier.lite = localPlayer and localPlayer:GetAttribute("PerformanceMode") == true
		or UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local e = eggStrikeTier.E

	eggStrikeTier.dirIn = e.d.Unit

	eggStrikeTier.Hsus = eggStrikeTier.H0 + -eggStrikeTier.dirIn * ((e.pen or 0.8) + 0.5)
	if state.spear then
		local hsus = state.spear:HandleCF()
		if (hsus.Position - eggStrikeTier.H0.Position).Magnitude > 1.5 then
			eggStrikeTier.Hsus = hsus
		end
		state.spear:SetHandle(eggStrikeTier.Hsus)
	end
	eggStrikeTier.fwd = flat(state.fwd)
	eggStrikeTier.right = eggStrikeTier.fwd:Cross(Vector3.yAxis).Unit

	eggStrikeTier.V = Vector3.new(eggStrikeTier.C.X, eggStrikeTier.gy + 2400, eggStrikeTier.C.Z)
	eggStrikeTier.saved = nil
	eggStrikeTier.gui = state.gui
	return eggStrikeTier
end

function EggStrikeCosmic:_once(key: string, flag: boolean, callback)
	if flag and not self.once[key] then
		self.once[key] = true
		local success, result = pcall(callback)
		if not success then warn("[Cosmic] " .. key .. ": " .. tostring(result)) end
	end
end

local list = {
	"ClockTime",
	"Brightness",
	"Ambient",
	"OutdoorAmbient",
	"FogColor",
	"FogStart",
	"FogEnd",
	"ExposureCompensation",
}
local list2 = { "Density", "Color", "Decay", "Glare", "Haze", "Offset" }

local list3 = {
	"SkyboxBk",
	"SkyboxDn",
	"SkyboxFt",
	"SkyboxLf",
	"SkyboxRt",
	"SkyboxUp",
	"StarCount",
	"CelestialBodiesShown",
}
local function lookRead()
	local state = { L = {}, A = {}, S = {}, G = nil }
	for _, item in ipairs(list) do
		state.L[item] = Lighting[item]
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		for _, item in ipairs(list2) do
			state.A[item] = atmosphere[item]
		end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		for _, item in ipairs(list3) do
			state.S[item] = sky[item]
		end
	end
	local colorGrade = Lighting:FindFirstChild("ColorGrade")
	if colorGrade and colorGrade:IsA("ColorCorrectionEffect") then
		state.G = colorGrade.TintColor
	end
	return state
end
local function lookWrite(data)
	for k, v in pairs(data.L) do
		pcall(function() Lighting[k] = v end)
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		for k, value in pairs(data.A) do
			pcall(function() atmosphere[k] = value end)
		end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		for k, v in pairs(data.S) do
			pcall(function() sky[k] = v end)
		end
	end
	local colorGrade = Lighting:FindFirstChild("ColorGrade")
	if data.G and colorGrade and colorGrade:IsA("ColorCorrectionEffect") then
		colorGrade.TintColor = data.G
	end
end

function EggStrikeCosmic:_save()
	if self.saved then return end

	local cur = lookRead()
	local restore
	pcall(function()
		local skyCycle = script.Parent.Parent:FindFirstChild("SkyCycle")
		if skyCycle then
			local module = require(skyCycle)
			if module.IsActive and module.IsActive() then
				module.Stop()
				restore = lookRead()
				lookWrite(cur)
			end
		end
	end)
	local saved = { L = {}, A = nil, S = nil, snd = {}, restore = restore or cur, cur = cur }
	for _, item in ipairs(list) do
		saved.L[item] = Lighting[item]
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		saved.A = { inst = atmosphere }
		for _, item in ipairs(list2) do
			saved.A[item] = atmosphere[item]
		end
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		saved.S = { inst = sky, StarCount = sky.StarCount, CelestialBodiesShown = sky.CelestialBodiesShown }
	end
	self.saved = saved
	self.cc = Instance.new("ColorCorrectionEffect")
	self.cc.Name = "CosmicCineGrade"
	self.cc.Parent = Lighting
	self.ccBase = { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = white }
end

function EggStrikeCosmic:_duckWorldSound()
	if not self.saved or self.saved.ducked then return end
	self.saved.ducked = true
	local folder = self.ctx.folder
	local localPlayer = Players.LocalPlayer
	local instances = { Workspace, SoundService }
	if localPlayer then
		table.insert(instances, localPlayer:FindFirstChildOfClass("PlayerGui"))
		table.insert(instances, localPlayer:FindFirstChild("PlayerScripts"))
	end
	for _, instance in ipairs(instances) do
		if instance then
			for _, sound in ipairs(instance:GetDescendants()) do
				if
					sound:IsA("Sound")
					and sound.IsPlaying
					and sound.Volume > 0
					and sound.Name ~= "HatchCineSfx"
					and sound.Name ~= "CosmicCineSfx"
					and not sound:IsDescendantOf(folder)
				then
					table.insert(self.saved.snd, { s = sound, v = sound.Volume })
					sound.Volume = 0
				end
			end
		end
	end

	self.saved.groups = {}
end

function EggStrikeCosmic:_restoreWorld(flag: boolean?)
	local saved = self.saved
	if not saved then return end
	if not saved.sndDone then
		saved.sndDone = true
		for _, v in ipairs(saved.snd) do
			if v.s and v.s.Parent then v.s.Volume = v.v end
		end
		for _, group in ipairs(saved.groups or {}) do
			if group.g and group.g.Parent then group.g.Volume = group.v end
		end
	end
	if self.cc then
		self.cc:Destroy()
		self.cc = nil
	end
	if flag then
		lookWrite(saved.cur)
		return
	end
	self.saved = nil
	lookWrite(saved.restore)
end

function EggStrikeCosmic:_light(data, alpha: number)
	local saved = self.saved
	if not saved then return end
	alpha = clamp01(alpha)
	local l = saved.L

	if data.clock then
		local v = (data.clock - l.ClockTime + 12) % 24 - 12
		Lighting.ClockTime = (l.ClockTime + v * alpha) % 24
	else
		Lighting.ClockTime = l.ClockTime
	end
	Lighting.Brightness = lerp(l.Brightness, data.bright or l.Brightness, alpha)
	Lighting.Ambient = l.Ambient:Lerp(data.ambient or l.Ambient, alpha)
	Lighting.OutdoorAmbient = l.OutdoorAmbient:Lerp(data.outdoor or l.OutdoorAmbient, alpha)
	Lighting.ExposureCompensation = lerp(l.ExposureCompensation, data.exposure or l.ExposureCompensation, alpha)
	Lighting.FogColor = l.FogColor:Lerp(data.fog or l.FogColor, alpha)
	Lighting.FogStart = lerp(l.FogStart, data.fogStart or l.FogStart, alpha)
	Lighting.FogEnd = lerp(l.FogEnd, data.fogEnd or l.FogEnd, alpha)
	if saved.A and saved.A.inst.Parent and data.atmo then
		local inst = saved.A.inst
		local atmo = data.atmo
		inst.Density = lerp(saved.A.Density, atmo.Density or saved.A.Density, alpha)
		inst.Color = saved.A.Color:Lerp(atmo.Color or saved.A.Color, alpha)
		inst.Decay = saved.A.Decay:Lerp(atmo.Decay or saved.A.Decay, alpha)
		inst.Glare = lerp(saved.A.Glare, atmo.Glare or saved.A.Glare, alpha)
		inst.Haze = lerp(saved.A.Haze, atmo.Haze or saved.A.Haze, alpha)
		inst.Offset = lerp(saved.A.Offset, atmo.Offset or saved.A.Offset, alpha)
	end
	if saved.S and saved.S.inst.Parent and data.stars then
		saved.S.inst.StarCount = math.floor(lerp(saved.S.StarCount, data.stars, alpha))
	end
end

function EggStrikeCosmic:_grade(options, alpha: number)
	if not self.cc then return end
	alpha = clamp01(alpha)
	local ccBase = self.ccBase
	self.cc.Brightness = lerp(ccBase.Brightness, options.Brightness or 0, alpha)
	self.cc.Contrast = lerp(ccBase.Contrast, options.Contrast or 0, alpha)
	self.cc.Saturation = lerp(ccBase.Saturation, options.Saturation or 0, alpha)
	self.cc.TintColor = ccBase.TintColor:Lerp(options.TintColor or white, alpha)
end

function EggStrikeCosmic:_buildBlack()
	if self.black or not self.gui then return end
	local cosmicBlack = Instance.new("Frame")
	cosmicBlack.Name = "CosmicBlack"
	cosmicBlack.BackgroundColor3 = black
	cosmicBlack.BackgroundTransparency = 1
	cosmicBlack.BorderSizePixel = 0
	cosmicBlack.Size = UDim2.fromScale(1, 1)
	cosmicBlack.ZIndex = 30
	cosmicBlack.Parent = self.gui
	local line = Instance.new("TextLabel")
	line.Name = "Line"
	line.BackgroundTransparency = 1
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromScale(0.5, 0.5)
	line.Size = UDim2.fromScale(0.9, 0.12)
	line.Font = Enum.Font.SpecialElite
	line.Text = ""
	line.TextColor3 = rgb(196, 196, 204)
	line.TextTransparency = 0.08
	line.TextSize = math.floor(34 * (self.ctx.uiScale or 1))
	line.ZIndex = 31
	line.Parent = cosmicBlack
	self.black = cosmicBlack
	self.line = line
end

function EggStrikeCosmic:_liftSkip()
	if self.skipLifted or not self.gui then return end
	local skip = self.gui:FindFirstChild("Skip")
	if skip and skip:IsA("GuiObject") then
		self.skipLifted = true
		skip.ZIndex += 33
		for _, guiObject in ipairs(skip:GetDescendants()) do
			if guiObject:IsA("GuiObject") then guiObject.ZIndex += 33 end
		end
	end
end

function EggStrikeCosmic:_blackout(ruptT0: number)
	local c = self.c
	self:_liftSkip()

	if ruptT0 >= c.Blackout and ruptT0 < c.Return then
		self:_light({ bright = 0, ambient = black, outdoor = black, exposure = -3 }, 1)
		self:_grade({ Brightness = -0.55, Contrast = 0.4, Saturation = -1, TintColor = rgb(160, 170, 190) }, 1)
		if self.black then self.black.BackgroundTransparency = 0 end
		if self.tears then self.tears.Visible = false end
	end

	if self.line and ruptT0 >= c.TextStart and ruptT0 < c.Return then
		local typed = 0
		for i, typeTime in ipairs(self.typeTimes) do
			if typeTime <= ruptT0 then typed = i end
		end
		if typed ~= self.typed then
			for i = (self.typed or 0) + 1, typed do
				local char = EggStrikeCosmic.Text:sub(i, i)
				if char ~= " " then self:_key() end
			end
			self.typed = typed
			self.line.Text = EggStrikeCosmic.Text:sub(1, typed)
		end

		self.line.TextTransparency = 0.08 + 0.92 * smooth(seg(ruptT0, c.Return - 0.45, c.Return - 0.1))
	end
end

function EggStrikeCosmic:_typeSchedule()
	local c = self.c
	local typeTimes = {}
	local textStart = c.TextStart
	local random = Random.new(7)
	for i = 1, #EggStrikeCosmic.Text do
		local char = EggStrikeCosmic.Text:sub(i, i)
		local text = EggStrikeCosmic.Text:sub(i - 1, i - 1)
		local v = 0.075 + random:NextNumber(-0.012, 0.02)
		if text == " " then v += 0.05 end
		if char == "." then v = 0.26 + random:NextNumber(0, 0.05) end
		textStart += i == 1 and 0 or v
		typeTimes[i] = textStart
	end
	self.typeTimes = typeTimes
end

function EggStrikeCosmic:_key()
	local key = EggStrikeCosmic.Audio.Key
	local cosmicCineSfx = self:_ownSound(
		key.id,
		key.vol * (0.85 + math.random() * 0.3),
		key.speedMin + math.random() * (key.speedMax - key.speedMin),
		nil,
		false
	)
	cosmicCineSfx:Play()
	cosmicCineSfx.Ended:Once(function()
		task.defer(function()
			if cosmicCineSfx.Parent then cosmicCineSfx:Destroy() end
		end)
	end)
	task.delay(1, function()
		if cosmicCineSfx.Parent then cosmicCineSfx:Destroy() end
	end)
end

function EggStrikeCosmic:_glitch(ruptT0: number)
	local c = self.c
	if ruptT0 < c.Glitch or ruptT0 >= c.Blackout or not self.black then return end
	if not self.tears then
		local cosmicTears = Instance.new("Frame")
		cosmicTears.Name = "CosmicTears"
		cosmicTears.BackgroundTransparency = 1
		cosmicTears.Size = UDim2.fromScale(1, 1)
		cosmicTears.ZIndex = 29
		cosmicTears.Parent = self.gui
		self.tears = cosmicTears
		self.tearBars = {}
		for _ = 1, 5 do
			local frame = Instance.new("Frame")
			frame.BorderSizePixel = 0
			frame.ZIndex = 29
			frame.Parent = cosmicTears
			table.insert(self.tearBars, frame)
		end
	end

	if ruptT0 < (self.nextGlitch or 0) then return end
	local grng = self.grng or Random.new(3)
	self.grng = grng
	local flag = grng:NextNumber() < 0.3
	self.nextGlitch = ruptT0 + grng:NextNumber(0.035, 0.06)
	self.tears.Visible = not flag
	local _currentCamera = Workspace.CurrentCamera
	if flag then
		self.gFov = 0
		self:_grade({ Brightness = 0, Contrast = 0.1, Saturation = -0.2, TintColor = white }, 1)
		return
	end
	local tintColor = if grng:NextNumber() < 0.5 then rgb(140, 255, 255) else rgb(255, 120, 230)
	self:_grade({
		Brightness = grng:NextNumber(-0.25, 0.2),
		Contrast = grng:NextNumber(0.3, 0.9),
		Saturation = grng:NextNumber(-1, 0.4),
		TintColor = tintColor,
	}, 1)
	for _, tearBar in ipairs(self.tearBars) do
		tearBar.Visible = grng:NextNumber() < 0.7
		tearBar.Position = UDim2.new(grng:NextNumber(-0.15, 0.05), 0, grng:NextNumber(0, 0.95), 0)
		tearBar.Size = UDim2.new(grng:NextNumber(0.5, 1.2), 0, grng:NextNumber(0.006, 0.05), 0)
		tearBar.BackgroundColor3 = if grng:NextNumber() < 0.5 then black else tintColor
		tearBar.BackgroundTransparency = grng:NextNumber(0.1, 0.6)
	end
	self.gFov = grng:NextNumber(-6, 6)
	self.ctx.cam:Shake(0.05, 0.08)
end

function EggStrikeCosmic:_blackoutSound()
	local blackout = EggStrikeCosmic.Audio.Blackout
	local blackSnd = self:_ownSound(
		blackout.id,
		blackout.vol,
		blackout.speed,
		{ high = blackout.highGain, mid = blackout.midGain },
		blackout.reverb
	)
	self.blackSnd = blackSnd
	blackSnd:Play()

	task.spawn(function()
		local startTime = os.clock()
		while blackSnd.Parent and blackSnd.TimeLength <= 0 and os.clock() - startTime < 3 do
			task.wait(0.05)
		end
		if not blackSnd.Parent then return end
		local ratio = blackSnd.TimeLength / math.max(blackSnd.PlaybackSpeed, 0.01)
		if ratio <= 0 then return end
		local clamped = math.max(ratio - blackout.endFade, 0)
		task.delay(clamped - (os.clock() - startTime), function()
			if blackSnd.Parent then
				TweenService:Create(blackSnd, TweenInfo.new(blackout.endFade), { Volume = 0 }):Play()
			end
		end)
		blackSnd.Ended:Connect(function()
			task.defer(function()
				if blackSnd.Parent then blackSnd:Destroy() end
			end)
		end)
	end)
end

function EggStrikeCosmic:_subjects(...)
	local result = {}
	for i = 1, select("#", ...) do
		local result2 = select(i, ...)
		if result2 then table.insert(result, result2) end
	end
	return result
end

function EggStrikeCosmic:_impact(kind: string, worldPoint: Vector3, vector3: Vector3?, adornees)
	local ctx = self.ctx
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or not ctx.gui then return end
	local energy = self.theme.void.energy
	local cosmicImpacts = {}
	for _, adornee in ipairs(adornees) do
		if adornee and adornee.Parent then
			local cosmicImpact = Instance.new("Highlight")
			cosmicImpact.Name = "CosmicImpact"
			cosmicImpact.DepthMode = Enum.HighlightDepthMode.Occluded
			cosmicImpact.FillTransparency = 0
			cosmicImpact.OutlineTransparency = 1
			cosmicImpact.Adornee = adornee
			cosmicImpact.Parent = ctx.folder
			table.insert(cosmicImpacts, cosmicImpact)
		end
	end
	local cosmicImpactFrame = Instance.new("ColorCorrectionEffect")
	cosmicImpactFrame.Name = "CosmicImpactFrame"
	cosmicImpactFrame.Parent = Lighting
	local viewportSize = currentCamera.ViewportSize
	local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
	local cosmicImpactLines = Instance.new("Frame")
	cosmicImpactLines.Name = "CosmicImpactLines"
	cosmicImpactLines.BackgroundTransparency = 1
	cosmicImpactLines.Size = UDim2.fromScale(1, 1)
	cosmicImpactLines.ZIndex = 40
	cosmicImpactLines.ClipsDescendants = true
	cosmicImpactLines.Parent = ctx.gui
	local v = 0
	if vector3 then
		local viewportPoint2 = currentCamera:WorldToViewportPoint(worldPoint + vector3.Unit * 4)
		v = math.deg(math.atan2(viewportPoint2.Y - viewportPoint.Y, viewportPoint2.X - viewportPoint.X))
	end
	local random = Random.new()
	local count = if kind == "hit1" then 30 elseif kind == "hit3" then 64 else 46
	if self.lite then count = math.floor(count * 0.6) end
	local xOffset = math.max(viewportSize.X, viewportSize.Y) * 1.3
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0),
		NumberSequenceKeypoint.new(1, 0),
	})
	local frames = {}
	for i = 1, count do
		local rotation
		if kind == "hit1" then
			rotation = v + 180 + random:NextNumber(-40, 40)
		else
			rotation = i / count * 360 + random:NextNumber(-3, 3)
		end
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
		frame.Size = UDim2.fromOffset(0, 0)
		frame.Rotation = rotation
		frame.ZIndex = 41
		local frame2 = Instance.new("Frame")
		frame2.BorderSizePixel = 0
		frame2.AnchorPoint = Vector2.new(0, 0.5)
		frame2.Position = UDim2.fromOffset(math.min(viewportSize.X, viewportSize.Y) * random:NextNumber(0.12, 0.34), 0)
		frame2.Size = UDim2.fromOffset(
			xOffset,
			random:NextNumber(2, if kind == "hit3" then 11 elseif kind == "hit2" then 3 else 6)
		)
		frame2.ZIndex = 41
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = numberSequence
		uiGradient.Parent = frame2
		frame2.Parent = frame
		frame.Parent = cosmicImpactLines
		table.insert(frames, frame2)
	end

	local function frame(kind: string, color: Color3)
		if not cosmicImpactFrame.Parent then return end
		if kind == "white" then
			cosmicImpactFrame.Brightness, cosmicImpactFrame.Contrast, cosmicImpactFrame.Saturation, cosmicImpactFrame.TintColor = 0.8, 1, -1, white
		elseif kind == "black" then
			cosmicImpactFrame.Brightness, cosmicImpactFrame.Contrast, cosmicImpactFrame.Saturation, cosmicImpactFrame.TintColor = -0.82, 1, -1, rgb(200, 205, 220)
		else
			cosmicImpactFrame.Brightness, cosmicImpactFrame.Contrast, cosmicImpactFrame.Saturation, cosmicImpactFrame.TintColor = 0.35, 1, 1, energy
		end
		for _, cosmicImpact in ipairs(cosmicImpacts) do
			cosmicImpact.FillColor = color
		end
		for _, frame2 in ipairs(frames) do
			frame2.BackgroundColor3 = color
		end
	end

	local list
	if kind == "contact" then
		list = { { "black", energy }, { "white", black } }
	elseif kind == "hit1" then
		list = { { "white", black }, { "black", white } }
	elseif kind == "hit2" then
		list = { { "color", black }, { "white", black } }
	else
		list = { { "black", white }, { "white", black }, { "color", black } }
	end

	for i, item in ipairs(list) do
		task.delay((i - 1) * 0.07, function() frame(item[1], item[2]) end)
	end
	task.delay(#list * 0.07, function()
		for _, cosmicImpact in ipairs(cosmicImpacts) do
			cosmicImpact:Destroy()
		end
		if cosmicImpactFrame.Parent then cosmicImpactFrame:Destroy() end
		for _, instance in ipairs(frames) do
			TweenService:Create(instance, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play()
		end
		task.delay(0.12, function() cosmicImpactLines:Destroy() end)
	end)
end

function EggStrikeCosmic:_buildRupture()
	local theme, folder = self.theme, self.ctx.folder
	self.bolts = AwakeningFx.Bolts.new(folder, { Hot = theme.env.boltHot, Gold = theme.env.bolt }, self.lite)
	self.ring = AwakeningFx.Orbit.new(folder, {
		{
			tilt = CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, 0, math.rad(8)),
			speed = 2.4,
			color = theme.void.energy,
			n = if self.lite then 26 else 44,
		},
		{
			tilt = CFrame.Angles(math.rad(78), math.rad(30), 0),
			speed = -1.7,
			color = theme.void.tint,
			n = if self.lite then 18 else 30,
			k = 0.78,
		},
	})

	self.debris = {}
	local random = Random.new(11)
	local count = if self.lite then 8 else 16
	local groundCol = self.groundCol or rgb(90, 90, 90)
	for _ = 1, count do
		local angle = random:NextNumber(0, 2 * math.pi)
		local sum = self.E.Rs + random:NextNumber(2, 9) * self.k
		local p0 = self.C + Vector3.new(math.cos(angle) * sum, 0.3, math.sin(angle) * sum)
		local size = Vector3.new(random:NextNumber(0.4, 1.3), random:NextNumber(0.3, 0.9), random:NextNumber(0.4, 1.2))
			* self.k
		local instance = part(folder, {
			Name = "CosmicDebris",
			Size = size,
			Material = Enum.Material.Slate,
			Color = groundCol:Lerp(black, random:NextNumber(0.1, 0.4)),
			CFrame = CFrame.new(p0),
		})
		table.insert(self.debris, {
			p = instance,
			p0 = p0,
			rise = random:NextNumber(2.5, 7) * self.k,
			delay = random:NextNumber(0, 0.9),
			spin = Vector3.new(random:NextNumber(-2, 2), random:NextNumber(-2, 2), random:NextNumber(-2, 2)),
			rot = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0),
		})
	end
	local instance = part(folder, {
		Name = "CosmicRuptureLight",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(self.eggMid),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = theme.void.energy
	pointLight.Range = 26 * self.k
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = instance
	self.ruptLight = pointLight
end

function EggStrikeCosmic:_rupture(ruptT0: number, p: number, p2: number)
	if not self.ring then return end
	local _c = self.c
	local eggMid = self.eggMid
	local difference = ruptT0 - p
	local product = self.E.Rs * (1.3 + 0.9 * smooth(difference / 1.4)) * (p2 * 0.4 + 0.6)
	self.ring:Set(eggMid, product, p2 * 0.95, ruptT0, 0.32 * self.k)
	if self.ruptLight then self.ruptLight.Brightness = (math.sin(ruptT0 * 17) * 1.5 + 3) * p2 end

	local list = {}
	local cframes = {}
	for _, v in ipairs(self.debris or {}) do
		local v2 = (difference - v.delay) / 2.2
		local smoothed = smooth(v2)
		local v3 = math.sin(ruptT0 * 2 + v.delay * 9) * 0.3
		local position = v.p0 + Vector3.yAxis * (v.rise * smoothed + v3 * smoothed)
		position = position:Lerp(eggMid, 0.08 * smoothed)
		local cframe = v.rot * CFrame.Angles(v.spin.X * difference, v.spin.Y * difference, v.spin.Z * difference)
		table.insert(list, v.p)
		table.insert(cframes, CFrame.new(position) * cframe)
		v.p.Transparency = 1 - p2
	end
	if #list > 0 then Workspace:BulkMoveTo(list, cframes, Enum.BulkMoveMode.FireCFrameChanged) end

	if p2 > 0.2 and (self.nextIn or 0) <= ruptT0 then
		self.nextIn = ruptT0 + (self.lite and 0.32 or 0.18)
		pcall(self._inward, self, eggMid, self.E.Rs * 3.2, self.theme.void.energy, self.k, "mote")
	end
	if p2 > 0.3 and self.bolts and (self.nextBolt or 0) <= ruptT0 then
		self.nextBolt = ruptT0 + 0.28 + math.random() * 0.35
		local angle = math.random() * math.pi * 2
		local sum = eggMid + Vector3.new(math.cos(angle), 0.4, math.sin(angle)) * self.E.Rs * 2.6
		self.bolts:Strike(os.clock(), "mid", sum, eggMid, 0.22, 0.14, self.theme.env.bolt)
		self:_p("zap", { vol = 0.25 })
	end
end

function EggStrikeCosmic:_buildVoid()
	if self.void then return end
	local theme = self.theme
	local folder = self.ctx.folder
	local e = self.E
	local v, fwd, _right = self.V, self.fwd, self.right
	local void = { frags = {} }
	self.void = void

	void.slab = part(folder, {
		Name = "CosmicSlab",
		Size = Vector3.new(16, 4, 16),
		Material = Enum.Material.Slate,
		Color = theme.void.frag,
		CFrame = CFrame.new(v - Vector3.new(0, 2, 0)),
	})
	void.slabTop = v.Y

	void.eggC = v + fwd * 62 + Vector3.new(0, 26, 0)

	local success, result = pcall(function() return e.model:Clone() end)
	if success and result then
		for _, descendant in ipairs(result:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.CastShadow = false
			elseif descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("Sound") then
				descendant:Destroy()
			end
		end
		result.Parent = folder
		local success2 = pcall(function()
			result:ScaleTo(result:GetScale() * (46 / math.max(e.Hs, 0.5)))
		end)
		local _, size = result:GetBoundingBox()
		local offset = result:GetPivot().Position - result:GetBoundingBox().Position
		result:PivotTo(CFrame.new(void.eggC + offset) * CFrame.Angles(0, math.rad(20), 0))
		void.egg = result
		void.eggPivot = result:GetPivot()
		void.eggSize = size
		local highlight = Instance.new("Highlight")
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillTransparency, highlight.OutlineTransparency = 1, 1
		highlight.OutlineColor = theme.void.crack
		highlight.Adornee = result
		highlight.Parent = folder
		void.eggHL = highlight
		if not success2 then void.eggSize = Vector3.new(36.8, 46, 36.8) end
	end
	local instance = part(folder, {
		Name = "CosmicEggLight",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(void.eggC),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = theme.void.crack
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = instance
	void.eggLight = pointLight

	void.eyes = {}
	local vector = flat(v - void.eggC)
	local sum = void.eggC + Vector3.new(0, 6, 0) + vector * 13.799999999999999
	local unit = vector:Cross(Vector3.yAxis).Unit
	for _, v2 in ipairs({ -1, 1 }) do
		local instance2 = part(folder, {
			Name = "CosmicEye",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2.2, 2.2, 2.2),
			Material = Enum.Material.Neon,
			Color = theme.void.eye,
			Transparency = 1,
			CFrame = CFrame.new(sum + unit * v2 * 3.4),
		})
		table.insert(void.eyes, instance2)
	end

	local success2, result2 = pcall(
		AwakeningFx.Creature.new,
		self.ctx.hatch,
		CFrame.new(
			void.eggC - vector * 30 - Vector3.new(0, 30, 0),
			void.eggC - vector * 30 - Vector3.new(0, 30, 0) + vector
		),
		folder
	)
	if success2 and result2 then
		pcall(function()
			local scale = 70 / math.max(result2.h0, 1)
			result2:SetScale(scale)
			local highlight = Instance.new("Highlight")
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.FillColor, highlight.OutlineColor = black, theme.void.energy
			highlight.FillTransparency, highlight.OutlineTransparency = 1, 1
			highlight.Adornee = result2.model
			highlight.Parent = folder
			for _, part2 in ipairs(result2.model:GetDescendants()) do
				if part2:IsA("BasePart") then part2.LocalTransparencyModifier = 1 end
			end
			void.sil = result2
			void.silHL = highlight
		end)
	end

	local random = Random.new(23)
	local count = if self.lite then 16 else 38
	for _ = 1, count do
		local angle = random:NextNumber(0, 2 * math.pi)
		local number = random:NextNumber(26, 170)
		local p0 = v + Vector3.new(math.cos(angle) * number, random:NextNumber(-60, 230), math.sin(angle) * number)
		local x = random:NextNumber(1.5, 9)
		local instance2 = part(folder, {
			Name = "CosmicFrag",
			Size = Vector3.new(x, x * random:NextNumber(0.4, 0.9), x * random:NextNumber(0.6, 1.1)),
			Material = Enum.Material.Slate,
			Color = theme.void.frag:Lerp(theme.void.energy, random:NextNumber(0, 0.08)),
			CFrame = CFrame.new(p0),
		})
		table.insert(void.frags, {
			p = instance2,
			p0 = p0,
			spin = Vector3.new(random:NextNumber(-0.4, 0.4), random:NextNumber(-0.4, 0.4), random:NextNumber(-0.4, 0.4)),
			drift = random:NextNumber(-1.5, 1.5),
		})
	end

	void.anchor = part(folder, {
		Name = "CosmicVoidAnchor",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(v),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = Tex.Glint
	particleEmitter.LightEmission, particleEmitter.LightInfluence = 1, 0
	particleEmitter.Color = ColorSequence.new(theme.void.energy, theme.void.tint)
	particleEmitter.Size = NS({ { 0, 0 }, { 0.3, 0.5 }, { 1, 0 } })
	particleEmitter.Transparency = NS({ { 0, 1 }, { 0.3, 0.3 }, { 1, 1 } })
	particleEmitter.Lifetime = NumberRange.new(4, 7)
	particleEmitter.Rate = if self.lite then 10 else 26
	particleEmitter.Speed = NumberRange.new(0.5, 2)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Parent = void.anchor
	local attachment = Instance.new("Attachment")
	attachment.Parent = void.anchor
	void.streakHost = part(folder, {
		Name = "CosmicFallStreaks",
		Size = Vector3.new(30, 1, 30),
		Transparency = 1,
		CFrame = CFrame.new(v + Vector3.new(0, 100, 0)),
	})
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = Tex.Streak
	particleEmitter2.LightEmission, particleEmitter2.LightInfluence = 1, 0
	particleEmitter2.Color = ColorSequence.new(theme.void.tint)
	particleEmitter2.Orientation = Enum.ParticleOrientation.VelocityParallel
	particleEmitter2.Size = NS({ { 0, 0.15 }, { 1, 0.05 } })
	particleEmitter2.Squash = NS({ { 0, 6 }, { 1, 6 } })
	particleEmitter2.Transparency = NS({ { 0, 1 }, { 0.2, 0.4 }, { 1, 1 } })
	particleEmitter2.Lifetime = NumberRange.new(0.35, 0.6)
	particleEmitter2.Speed = NumberRange.new(90, 130)
	particleEmitter2.EmissionDirection = Enum.NormalId.Top
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = void.streakHost
	void.streaks = particleEmitter2

	void.leak = Instance.new("ParticleEmitter")
	void.leak.Texture = Tex.Streak
	void.leak.LightEmission, void.leak.LightInfluence = 1, 0
	void.leak.Color = ColorSequence.new(theme.void.crack)
	void.leak.Orientation = Enum.ParticleOrientation.VelocityParallel
	void.leak.Size = NS({ { 0, 0.6 }, { 1, 0 } })
	void.leak.Squash = NS({ { 0, 3 }, { 1, 3 } })
	void.leak.Transparency = NS({ { 0, 0.2 }, { 1, 1 } })
	void.leak.Lifetime = NumberRange.new(0.6, 1.2)
	void.leak.Speed = NumberRange.new(14, 30)
	void.leak.SpreadAngle = Vector2.new(70, 70)
	void.leak.Rate = 0
	void.leak.Parent = instance
	void.chargeHost = part(folder, {
		Name = "CosmicCharge",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(v),
	})
	local pointLight2 = Instance.new("PointLight")
	pointLight2.Color = theme.void.energy
	pointLight2.Range = 16
	pointLight2.Brightness = 0
	pointLight2.Shadows = false
	pointLight2.Parent = void.chargeHost
	void.chargeLight = pointLight2

	void.key = part(folder, {
		Name = "CosmicKey",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(v + Vector3.new(0, 4, 0)),
	})
	local pointLight3 = Instance.new("PointLight")
	pointLight3.Color = theme.void.tint
	pointLight3.Range = 16
	pointLight3.Brightness = 1.6
	pointLight3.Shadows = false
	pointLight3.Parent = void.key
	void.keyLight = pointLight3
end

function EggStrikeCosmic:_hideVoid()
	local void = self.void
	if not void then return end
	for _, part2 in ipairs(self.ctx.folder:GetChildren()) do
		if
			part2.Name:sub(1, 6) == "Cosmic"
			and part2:IsA("BasePart")
			and (part2.Name == "CosmicSlab" or part2.Name == "CosmicFrag" or part2.Name == "CosmicEye")
		then
			part2.Transparency = 1
		end
	end
	if void.egg then void.egg.Parent = nil end
	if void.eggHL then void.eggHL.Enabled = false end
	if void.keyLight then void.keyLight.Enabled = false end
	if void.streaks then void.streaks.Enabled = false end
	if void.leak then void.leak.Enabled = false end
	if void.eggLight then void.eggLight.Brightness = 0 end
	if void.chargeLight then void.chargeLight.Brightness = 0 end
	if void.anchor then
		for _, emitter in ipairs(void.anchor:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then emitter.Enabled = false end
		end
	end
	if void.sil then pcall(function() void.sil.model.Parent = nil end) end
end

function EggStrikeCosmic:_voidLight(alpha: number)
	local void = self.theme.void

	self:_light({
		clock = 0, bright = 1, ambient = void.tint:Lerp(void.fog, 0.55), outdoor = void.tint:Lerp(void.fog, 0.45), exposure = 0.25, fog = void.fog,
		fogStart = 60, fogEnd = 520,
		atmo = { Density = 0.62, Color = void.fog, Decay = void.fog, Glare = 0, Haze = 0, Offset = 0 },
	}, alpha)
	self:_grade({ Brightness = 0, Contrast = 0.22, Saturation = -0.1, TintColor = void.tint }, alpha)
end

function EggStrikeCosmic:_stepFrags(ruptT0: number)
	local void = self.void
	if not void then return end
	local list = {}
	local cframes = {}
	for _, frag in ipairs(void.frags) do
		local position = frag.p0
			+ Vector3.new(
				math.sin(ruptT0 * 0.3 + frag.drift) * 2,
				frag.drift * ruptT0,
				math.cos(ruptT0 * 0.27 + frag.drift) * 2
			)
		table.insert(list, frag.p)
		table.insert(
			cframes,
			CFrame.new(position) * CFrame.Angles(frag.spin.X * ruptT0, frag.spin.Y * ruptT0, frag.spin.Z * ruptT0)
		)
	end
	if #list > 0 then Workspace:BulkMoveTo(list, cframes, Enum.BulkMoveMode.FireCFrameChanged) end
end

local v = {
	fall = {
		Waist = Euler(10, 0, 6), Neck = Euler(14), RightShoulder = Euler(118, 0, 62), LeftShoulder = Euler(126, 0, -58), RightElbow = Euler(26),
		LeftElbow = Euler(34),
		RightHip = Euler(34), LeftHip = Euler(-8), RightKnee = Euler(-56), LeftKnee = Euler(-22), RightAnkle = Euler(-12), LeftAnkle = Euler(-6),
	},
	dragged = {
		Waist = Euler(-18), Neck = Euler(-10), RightShoulder = Euler(150, 0, 30), LeftShoulder = Euler(140, 0, -36), RightElbow = Euler(10), LeftElbow = Euler(16),
		RightHip = Euler(-24), LeftHip = Euler(-34), RightKnee = Euler(-30), LeftKnee = Euler(-44),
	},
	stand = {
		Waist = Euler(-4), Neck = Euler(-6), RightShoulder = Euler(8, 0, 12), LeftShoulder = Euler(6, 0, -12), RightElbow = Euler(14), LeftElbow = Euler(12),
		RightHip = Euler(6), LeftHip = Euler(-4), RightKnee = Euler(-10), LeftKnee = Euler(-6),
	},
	summon = {
		Waist = Euler(6, 0, -4), Neck = Euler(22), RightShoulder = Euler(168, 0, 14), LeftShoulder = Euler(18, 0, -26), RightElbow = Euler(8),
		LeftElbow = Euler(20),
		RightHip = Euler(8), LeftHip = Euler(-6), RightKnee = Euler(-12), LeftKnee = Euler(-8),
	},
	charge = {
		Root = Euler(0, 24), Waist = Euler(-12, -18), Neck = Euler(-4, 16), RightShoulder = Euler(70, 0, 60), LeftShoulder = Euler(66, 0, -30),
		RightElbow = Euler(86), LeftElbow = Euler(52),
		RightHip = Euler(30), LeftHip = Euler(-22), RightKnee = Euler(-46), LeftKnee = Euler(-18),
	},
	lunge = {
		Root = Euler(-10), Waist = Euler(-26, 10), Neck = Euler(16), RightShoulder = Euler(96, 0, 8), LeftShoulder = Euler(30, 0, -60), RightElbow = Euler(6),
		LeftElbow = Euler(30),
		RightHip = Euler(-50), LeftHip = Euler(60), RightKnee = Euler(-20), LeftKnee = Euler(-70),
	},
	landCrouch = {
		Root = Euler(-10),
		Waist = Euler(-26),
		Neck = Euler(18),
		RightShoulder = Euler(40, 0, 30),
		LeftShoulder = Euler(10, 0, -46),
		RightElbow = Euler(34),
		LeftElbow = Euler(30),
	},
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
}
local function blendPose(items, items2, alpha: number)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item
	end
	for k, item in pairs(items2) do
		result[k] = (items[k] or identity):Lerp(item, alpha)
	end
	for k, item in pairs(items) do
		if items2[k] == nil then result[k] = item:Lerp(identity, alpha) end
	end
	return result
end

function EggStrikeCosmic:_spearInHand(vector3: Vector3)
	local actor = self.ctx.actor
	local spear = self.ctx.spear
	if not (actor and spear and actor.cf and actor.cf.RightHand) then return end
	local product = actor:PartCF("RightHand") * (self.grip or CFrame.new(0, -0.16, 0))
	local tipAxis = spear.tipAxis or Vector3.new(0, 0, -1)
	local cframe = CFrame.lookAt(product.Position, product.Position + vector3.Unit)
	local cframe2 = CFrame.fromRotationBetweenVectors(tipAxis, Vector3.new(0, 0, -1))

	local v = if typeof(self.battleLocal) == "Vector3" then self.battleLocal else tipAxis * ((spear.length or 6) * 0.3)
	spear:SetHandle(cframe * cframe2 * CFrame.new(-v))
end

function EggStrikeCosmic:_pose(cframe: CFrame, p, vector3: Vector3?, vector3_2: Vector3?)
	local actor = self.ctx.actor
	if not actor then return end
	if actor.hidden then actor:Show() end
	actor:SetPose(cframe, p)
	if vector3 then
		local vector = vector3_2 or cframe.LookVector
		local unit = flat(vector):Cross(Vector3.yAxis).Unit
		local v = (actor.hipWidth or 0.5) * 1.1
		actor:LegIK("Right", vector3 + unit * v + flat(vector) * 0.25, vector, 1)
		actor:LegIK("Left", vector3 - unit * v - flat(vector) * 0.25, vector, 1)
	end
	actor:Commit()
end

function EggStrikeCosmic:_buildTakeover()
	if self.take then return end
	local _theme = self.theme
	local folder = self.ctx.folder
	local env = self.theme.env
	local take = {}
	self.take = take

	take.host = part(folder, {
		Name = "CosmicWeather",
		Size = Vector3.new(90, 2, 90),
		Transparency = 1,
		CFrame = CFrame.new(self.C + Vector3.new(0, 40, 0)),
	})
	local lite = self.lite
	if env.weather == "toxic" then
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = Tex.Streak
		particleEmitter.LightEmission, particleEmitter.LightInfluence = 0.6, 0.2
		particleEmitter.Color = ColorSequence.new(env.rain)
		particleEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel
		particleEmitter.Size = NS({ { 0, 0.08 }, { 1, 0.08 } })
		particleEmitter.Squash = NS({ { 0, 5 }, { 1, 5 } })
		particleEmitter.Transparency = NS({ { 0, 1 }, { 0.15, 0.45 }, { 1, 0.6 } })
		particleEmitter.Lifetime = NumberRange.new(0.7, 1)
		particleEmitter.Speed = NumberRange.new(70, 90)
		particleEmitter.EmissionDirection = Enum.NormalId.Bottom
		particleEmitter.Acceleration = Vector3.new(14, 0, 6)
		particleEmitter.Rate = 0
		particleEmitter.Parent = take.host
		take.rain = particleEmitter
		local particleEmitter2 = Instance.new("ParticleEmitter")
		particleEmitter2.Texture = Tex.DustSoft
		particleEmitter2.LightEmission, particleEmitter2.LightInfluence = 0.1, 0.8
		particleEmitter2.Color = ColorSequence.new(env.ash)
		particleEmitter2.Size = NS({ { 0, 2 }, { 1, 6 } })
		particleEmitter2.Transparency = NS({ { 0, 1 }, { 0.3, 0.55 }, { 1, 1 } })
		particleEmitter2.Lifetime = NumberRange.new(3, 5)
		particleEmitter2.Speed = NumberRange.new(6, 14)
		particleEmitter2.SpreadAngle = Vector2.new(60, 60)
		particleEmitter2.Acceleration = Vector3.new(10, -1, 4)
		particleEmitter2.Rate = 0
		particleEmitter2.Parent = take.host
		take.ash = particleEmitter2

		take.cracks = {}
		local random = Random.new(5)
		local count = if lite then 6 else 10
		for i = 1, count do
			local angle = i / count * math.pi * 2 + random:NextNumber(-0.25, 0.25)
			local len = random:NextNumber(14, 30) * self.k
			local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local instance = part(folder, {
				Name = "CosmicFracture",
				Size = Vector3.new(0.35, 0.08, 0.1),
				Material = Enum.Material.Neon,
				Color = env.bolt,
				Transparency = 0.1,
			})
			table.insert(take.cracks, {
				p = instance,
				d = vector3,
				len = len,
				from = self.C + vector3 * self.E.Rs * 0.9,
				delay = random:NextNumber(0, 0.6),
			})
		end
	else
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = Tex.Glint
		particleEmitter.LightEmission, particleEmitter.LightInfluence = 1, 0
		particleEmitter.Color = ColorSequence.new(env.mote, env.mote2)
		particleEmitter.Size = NS({ { 0, 0 }, { 0.3, 0.6 }, { 1, 0 } })
		particleEmitter.Transparency = NS({ { 0, 1 }, { 0.3, 0.1 }, { 1, 1 } })
		particleEmitter.Lifetime = NumberRange.new(3, 5)
		particleEmitter.Speed = NumberRange.new(1, 4)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Acceleration = Vector3.new(0, 2, 0)
		particleEmitter.Rate = 0
		particleEmitter.Parent = take.host
		take.motes = particleEmitter
		take.rings = AwakeningFx.Orbit.new(folder, {
			{ tilt = CFrame.Angles(math.rad(12), 0, 0), speed = 0.35, color = env.ring, n = if lite then 40 else 72 },
			{
				tilt = CFrame.Angles(math.rad(-24), math.rad(40), 0),
				speed = -0.25,
				color = env.ring2,
				n = if lite then 30 else 56,
				k = 1.28,
			},
			{
				tilt = CFrame.Angles(math.rad(70), math.rad(-20), 0),
				speed = 0.5,
				color = env.ring,
				n = if lite then 24 else 44,
				k = 0.72,
			},
		})
		take.stones = {}
		local random = Random.new(9)
		for _ = 1, if lite then 8 else 16 do
			local number = random:NextNumber(0, 2 * math.pi)
			local r = random:NextNumber(8, 22) * self.k
			local x = random:NextNumber(0.6, 2.2) * self.k
			local instance = part(folder, {
				Name = "CosmicStone",
				Size = Vector3.new(x, x * 0.7, x),
				Material = Enum.Material.Slate,
				Color = (self.groundCol or rgb(90, 90, 90)):Lerp(black, 0.3),
			})
			table.insert(take.stones, {
				p = instance,
				a = number,
				r = r,
				h = random:NextNumber(3, 14) * self.k,
				w = random:NextNumber(0.15, 0.4),
				delay = random:NextNumber(0, 1.2),
			})
		end
	end
	take.bolts = self.bolts or AwakeningFx.Bolts.new(folder, { Hot = env.boltHot, Gold = env.bolt }, lite)
	self.bolts = take.bolts
end

function EggStrikeCosmic:_takeover(ruptT0: number, _: number)
	local c = self.c
	local env = self.theme.env
	local take = self.take
	if not take then return end
	local result = seg(ruptT0, c.Takeover, c.Takeover + 3.2)
	local alpha = smooth(result)
	self:_light(env, alpha)
	self:_grade(env.cc, alpha)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		take.host.CFrame = CFrame.new(currentCamera.CFrame.Position + Vector3.new(0, 26, 0))
	end
	local t = self.specialT and clamp01(1 - (os.clock() - self.specialT) / 3) or 0
	if env.weather == "toxic" then
		if take.rain then take.rain.Rate = (self.lite and 160 or 420) * alpha end
		if take.ash then take.ash.Rate = (self.lite and 6 or 14) * alpha end
		local list = {}
		local cframes = {}
		for _, crack in ipairs(take.cracks) do
			local v = (ruptT0 - c.Takeover - 0.4 - crack.delay) / 1.6
			local smoothed = smooth(v)
			local z = math.max(crack.len * smoothed, 0.05)
			local position = crack.from + crack.d * (z * 0.5) + Vector3.new(0, 0.06, 0)
			crack.p.Size = Vector3.new(0.35 + 0.25 * t, 0.08, z)
			crack.p.Transparency =
				if smoothed <= 0 then 1 else (math.sin(ruptT0 * 9 + crack.delay * 20) * 0.5 + 0.5) * 0.3 + 0.05
			table.insert(list, crack.p)
			table.insert(cframes, CFrame.lookAt(position, position + crack.d))
		end
		if #list > 0 then
			Workspace:BulkMoveTo(list, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end

		if alpha > 0.3 and (self.nextStorm or 0) <= ruptT0 then
			self.nextStorm = ruptT0 + lerp(1.1, 0.35, t) + math.random() * 0.5
			local angle = math.random() * math.pi * 2
			local vector = self.C + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (8 + math.random() * 26) * self.k
			take.bolts:Strike(
				os.clock(),
				"big",
				vector + Vector3.new(0, 140, 0) + self.right * (math.random() - 0.5) * 40,
				vector,
				0.32,
				0.14,
				env.bolt
			)
			self:_flashAt(vector + Vector3.new(0, 4, 0), env.bolt, 0.25)
			if math.random() < 0.6 then
				self:_p("thunder", { vol = 0.28 + 0.2 * t, speed = 0.85 + math.random() * 0.2 })
			end
		end
	else
		if take.motes then take.motes.Rate = (self.lite and 10 or 30) * alpha end
		local position = self.reveal
			and self.reveal.model
			and self.reveal.model.Parent
			and self.reveal.model:GetBoundingBox().Position
			or self.eggMid + Vector3.new(0, 2, 0)
		local v = (self.E.Rs * 5 + 10) * self.k * (1 + 0.35 * t) * (0.4 + 0.6 * alpha)
		if self.revealR then v = math.max(v, self.revealR * 1.25) end
		take.rings:Set(position, v, 0.85 * alpha, ruptT0, (0.4 + 0.25 * t) * self.k)
		local list = {}
		local cframes = {}
		for _, stone in ipairs(take.stones) do
			local v2 = (ruptT0 - c.Takeover - stone.delay) / 2.4
			local smoothed = smooth(v2)
			local angle = stone.a + ruptT0 * stone.w
			local position2 = self.C
				+ Vector3.new(
					math.cos(angle) * stone.r,
					0.4 + stone.h * smoothed + math.sin(ruptT0 * 1.3 + stone.a) * 0.4,
					math.sin(angle) * stone.r
				)
			stone.p.Transparency = if smoothed <= 0 then 1 else 0
			table.insert(list, stone.p)
			table.insert(cframes, CFrame.new(position2) * CFrame.Angles(ruptT0 * 0.6 + stone.a, ruptT0 * 0.4, 0))
		end
		if #list > 0 then
			Workspace:BulkMoveTo(list, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end

		if currentCamera and alpha > 0 then
			currentCamera.FieldOfView = math.clamp(
				currentCamera.FieldOfView
					+ math.sin(ruptT0 * 1.7) * 1.2 * alpha
					+ 6 * t * math.exp(-(os.clock() - (self.specialT or -99)) * 2),
				1,
				100
			)
		end
		if alpha > 0.4 and t > 0.2 and (self.nextStorm or 0) <= ruptT0 then
			self.nextStorm = ruptT0 + 0.5 + math.random() * 0.4
			local angle = math.random() * math.pi * 2
			take.bolts:Strike(
				os.clock(),
				"mid",
				position + Vector3.new(math.cos(angle), 0.3, math.sin(angle)) * v,
				position,
				0.3,
				0.1,
				env.bolt
			)
		end
	end
	take.bolts:Step(os.clock())
end

function EggStrikeCosmic:_flashAt(position: Vector3, color: Color3, duration: number)
	local instance = part(self.ctx.folder, {
		Name = "CosmicFlash",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(position),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 60
	pointLight.Brightness = 6
	pointLight.Shadows = false
	pointLight.Parent = instance
	TweenService:Create(pointLight, TweenInfo.new(duration), { Brightness = 0 }):Play()
	task.delay(duration + 0.05, function() instance:Destroy() end)
end

function EggStrikeCosmic:_special()
	local reveal = self.reveal
	local model = reveal and reveal.model
	if self.specialDone or not model or not model.Parent then return end
	self.seenModelAt = self.seenModelAt or os.clock()
	if os.clock() - self.seenModelAt < 0.45 then return end
	self.specialDone = true
	local animationController = model:FindFirstChildOfClass("AnimationController")
		or model:FindFirstChildOfClass("Humanoid")
	local animator = animationController and animationController:FindFirstChildOfClass("Animator")
	local animations = model:FindFirstChild("Animations")
	local special = animations and animations:FindFirstChild("Special")
	if animator and special and special:IsA("Animation") then
		local success, result = pcall(animator.LoadAnimation, animator, special)
		if success and result then
			result.Priority = Enum.AnimationPriority.Action4
			result.Looped = false
			result:Play(0.2, 1, 1)
			self.specialTrack = result
		end
	end
	pcall(function()
		local _, size = model:GetBoundingBox()
		self.revealR = math.max(size.X, size.Z) * 0.6
	end)
	self.specialT = os.clock()

	self:_p("ruptureBoom", { vol = 0.6 })
	self:_p("thunder", { vol = 0.6 })
	self.ctx.cam:Shake(0.22, 1.1)
	local position = model:GetBoundingBox().Position
	if self.bolts then
		self.bolts:Strike(
			os.clock(),
			"big",
			position + Vector3.new(0, 160, 0) + self.right * 30,
			position,
			0.45,
			0.14,
			self.theme.env.bolt
		)
		self.bolts:Strike(
			os.clock() + 0.04,
			"big",
			position + Vector3.new(0, 150, 0) - self.right * 40,
			position,
			0.4,
			0.12,
			self.theme.env.boltHot
		)
	end
	self:_flashAt(position + Vector3.new(0, 6, 0), self.theme.env.bolt, 0.5)
end

local sfx = {
	Play = function() return nil end,
	Ramp = function() end,
	Fade = function() end,
	StopAll = function() end,
	Extend = function() end,
	Destroy = function() end,
}
function EggStrikeCosmic:_base(lastB: number, p: number)
	self.lastB = lastB
	EggStrikeTier.Step(self, lastB, p)
end

function EggStrikeCosmic:_fastForward(p: number, lastB: number)
	local ctx = self.ctx
	local ctxSfx = ctx.sfx
	ctx.sfx = sfx
	self.muted = true
	local v = p
	while v < lastB do
		v = math.min(v + 1 / 30, lastB)
		pcall(EggStrikeTier.Step, self, v, 1 / 30)
	end
	ctx.sfx = ctxSfx
	self.muted = false
	self.lastB = lastB
end

function EggStrikeCosmic:Step(ruptT0: number, p: number)
	local ctx = self.ctx
	local c = self.c
	local base = self.c.Base
	local e = self.E
	if self.skipped then
		EggStrikeTier.Step(self, self.lastB or base.Hatch, p)
		self:_special()
		if self.take then self:_takeover(ruptT0, p) end
		return
	end
	if not self.started then
		self.started = true
		self:_save()
		self:_buildBlack()
		self:_typeSchedule()
		self:_buildRupture()
		local cframe = ctx.cam.cam.CFrame
		self.openPos, self.openLook = cframe.Position, cframe.Position + cframe.LookVector * 10
		if ctx.actor then ctx.actor:Hide() end
	end
	local actor, spear = ctx.actor, ctx.spear
	local position = self.Hsus.Position + self.dirIn * ((spear and spear.length or 6) * 0.5)

	if ruptT0 < c.Return then
		self:_once("still", true, function()
			self:_p("voidLock", { vol = 0.35 })
			ctx.cam:Shake(0.02, 0.3)
		end)
		self:_once("glitchSfx", c.Glitch <= ruptT0, function()
			self:_p("voidStutter", { vol = 0.22, speed = 1.3 })
		end)
		self:_glitch(ruptT0)
		self:_once("blackout", c.Blackout <= ruptT0, function()
			self:_duckWorldSound()
			self.sfxReal:StopAll(0)
			self:_blackoutSound()
		end)
		self:_blackout(ruptT0)

		if spear then
			local product = math.sin(ruptT0 * 61) * 0.015 * smooth(seg(ruptT0, 0, 0.4))
			spear:SetHandle(self.Hsus + self.dirIn:Cross(Vector3.yAxis).Unit * product)
		end
		local right = self.right

		local openPos = self.openPos
		local sum = position - self.dirIn * 7 + right * 3.2 + Vector3.new(0, 1.6, 0)
		local result = seg(ruptT0, 0, c.Return)
		local alpha = easeOut(result) * 0.85
		ctx.cam:Apply(
			openPos:Lerp(sum, alpha),
			self.openLook:Lerp(position, smooth(seg(ruptT0, 0, 0.8))),
			46,
			p,
			6,
			self.gy + 0.6
		)

		if ruptT0 >= c.Glitch and ruptT0 < c.Blackout and self.gFov and self.gFov ~= 0 then
			local currentCamera = Workspace.CurrentCamera
			if currentCamera then
				currentCamera.FieldOfView = math.clamp(currentCamera.FieldOfView + self.gFov, 20, 100)
			end
		end
		return
	end

	self:_once("return", true, function()
		if self.black then
			TweenService:Create(self.black, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
		end
		self:_light({}, 0)
		self:_grade({ Brightness = -0.05, Contrast = 0.18, Saturation = -0.25, TintColor = self.theme.void.tint }, 1)
		self:_p("voidSwallow", { vol = 0.22, speed = 1.6 })
	end)
	if ruptT0 < c.BaseStart then
		local result = seg(ruptT0, c.Return + 0.12, c.Contact)
		local alpha = easeIn(result)
		if spear then spear:SetHandle(self.Hsus:Lerp(self.H0, alpha)) end
		self:_once("contact", c.Contact <= ruptT0, function()
			pcall(function() e:Impact() end)
			local k = self.k
			self.fx:Impact(e.P, -e.d, e.normal, e.shellCol, e.pivot.Position, k)
			self:_p("esImpact", { vol = 0.8 })
			self:_p("secRupture", { vol = 0.75 })
			self:_p("voidBoom", { vol = 0.7 })
			self:_p("thunder", { vol = 0.45, speed = 0.8 })
			self:_impact("contact", e.P, self.dirIn, self:_subjects(spear and spear.model, e.model))
			ctx.cam:Shake(0.18, 0.7)
			self.ruptT0 = ruptT0
			self.humSnd = self:_p("voidHum", { loop = true, vol = 0 })
			if self.humSnd then self.sfxReal:Ramp(self.humSnd, 0.3, 0.8) end
			self:_p("voidRise", { vol = 0.3 })
			self:_p("debrisRoll", { vol = 0.35 })
		end)
		if self.ruptT0 then
			self:_rupture(ruptT0, self.ruptT0, smooth(seg(ruptT0, self.ruptT0, self.ruptT0 + 0.5)))
		end
		self.bolts:Step(os.clock())
		local v2 = e.P
		local v3 = e.P - self.dirIn * 9 + self.right * 4 + Vector3.new(0, 2.2, 0)
		if c.Contact <= ruptT0 then
			local result2 = seg(ruptT0, c.Contact, c.BaseStart)
			local alpha2 = smooth(result2)
			v3 = (e.P - self.dirIn * 6 + self.right * 2.6 + Vector3.new(0, 1.4, 0)):Lerp(
				self.eggMid - self.fwd * (e.Rs * 4 + 9) + self.right * 5 + Vector3.new(0, 4, 0),
				alpha2
			)
			v2 = e.P:Lerp(self.eggMid, alpha2)
		end
		ctx.cam:Apply(v3, v2, if ruptT0 < c.Contact then 40 else 58, p, 14, self.gy + 0.6)
		return
	end

	self:_once("baseEntry", true, function()
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 10, ctx.cam.cam.FieldOfView
	end)
	if ruptT0 < c.PullIn then
		self:_base(ruptT0 - c.BaseStart, p)
		self:_rupture(ruptT0, self.ruptT0 or c.Contact, 1)
		self.bolts:Step(os.clock())
		return
	elseif ruptT0 < c.VoidCut then
		self:_once("pull", true, function()
			self:_p("voidTether", { vol = 0.7 })
			self:_p("voidSwallow", { vol = 0.35 })
			self:_p("drag", { vol = 0.45 })
			ctx.cam:Shake(0.1, 0.9)
			if actor and actor.root then self.pull0 = actor.root end
		end)
		local result = seg(ruptT0, c.PullIn, c.VoidCut)
		local pull0 = self.pull0
			or CFrame.new(self.Pg + Vector3.new(0, 3, 0), self.Pg + Vector3.new(0, 3, 0) + self.face)
		local eggMid = self.eggMid
		local sum = pull0.Position:Lerp(eggMid, easeIn(result)) + Vector3.yAxis * math.sin(result * math.pi) * 1.2
		local cframe = CFrame.Angles(-result * 1.4, result * 2.2, result * 0.8)
		self:_pose(CFrame.new(sum, sum + self.face) * cframe, blendPose(v.stand, v.dragged, smooth(result * 2.5)))
		if actor then
			actor:Look(e.P, 0.8, 0.3)
			actor:Commit()
		end
		if spear then spear:SetHandle(self.H0) end
		self:_rupture(ruptT0, self.ruptT0 or c.Contact, 1 + result)
		self.bolts:Step(os.clock())
		local v2 = 1 + 0.6 * result
		if self.ruptLight then self.ruptLight.Brightness = 6 * v2 end
		if self.cc then
			self.cc.Brightness = 0.6 * easeIn(seg(ruptT0, c.VoidCut - 0.3, c.VoidCut))
		end
		local sum2 = self.eggMid - self.face * (e.Rs * 2.6 + 6) + self.sideR * 3 + Vector3.new(0, 2.5, 0)
		ctx.cam:Apply(sum2, sum:Lerp(eggMid, 0.4), 60 + 14 * result, p, 10, self.gy + 0.6)
		return
	end

	local v2 = self.V
	if ruptT0 < c.Back then
		self:_once("void", true, function()
			self:_buildVoid()
			if self.humSnd then
				self.sfxReal:Fade(self.humSnd, 0.3)
				self.humSnd = nil
			end
			self.sfxReal:StopAll(0.25)
			self:_p("voidReveal", { vol = 0.35, speed = 0.7 })
			self.droneSnd = self:_p("drone", { loop = true, vol = 0 })
			if self.droneSnd then self.sfxReal:Ramp(self.droneSnd, 0.3, 1.5) end
			if self.ring then self.ring:Hide() end
			for _, v in ipairs(self.debris or {}) do
				v.p.Transparency = 1
			end
			if self.ruptLight then self.ruptLight.Brightness = 0 end
			self.void.streaks.Rate = if self.lite then 30 else 80
			if e.model then e.model.Parent = nil end
			self.worldEggParent = true
		end)
		local void = self.void
		self:_voidLight(1)
		if self.cc and ruptT0 < c.VoidCut + 0.5 then
			self.cc.Brightness = 0.6 * (1 - seg(ruptT0, c.VoidCut, c.VoidCut + 0.5))
		end
		self:_stepFrags(ruptT0)
		local _fwd, right = self.fwd, self.right
		local vector = v2 + Vector3.yAxis * (actor and actor.standOffset or 3)
		local flat2 = flat(void.eggC - v2)
		if void.key and actor and actor.root then
			void.key.CFrame = CFrame.new(actor.root.Position + Vector3.new(0, 3, 0) - flat2 * 4 + self.right * 2)
		end

		if ruptT0 < c.FallEnd then
			local result = seg(ruptT0, c.VoidCut, c.FallEnd)
			local v3 = 170 * (1 - easeOut(result))
			local vector_2 = vector + Vector3.yAxis * v3 + right * 6 * math.sin(result * 3) * (1 - result)
			local cframe = CFrame.Angles(
				math.rad(260) * (1 - easeOut(result)),
				math.rad(120) * result,
				math.sin(result * 6) * math.rad(30) * (1 - result)
			)
			local blendedPose = blendPose(v.fall, v.landCrouch, smooth(seg(result, 0.86, 1)))
			self:_pose(
				CFrame.new(vector_2, vector_2 + flat2) * cframe:Lerp(identity, smooth(seg(result, 0.6, 0.95))),
				blendedPose
			)
			void.streakHost.CFrame = CFrame.new(vector_2 - Vector3.new(0, 40, 0))
			void.streaks.Rate = (self.lite and 30 or 80) * (1 - smooth(seg(result, 0.6, 0.95)))
			if spear then spear:SetVisible(false) end
			self:_once("fallWind", true, function()
				self:_p("voidRise", { vol = 0.22, speed = 0.6 })
			end)
			self:_once("touch", result >= 0.999, function()
				self:_p("land", { vol = 0.5, speed = 0.8 })
				self:_p("slam", { vol = 0.25, speed = 0.7 })
				ctx.cam:Shake(0.08, 0.4)
				self.fx:Landing(v2, self.theme.void.frag, 1)
			end)

			local angle = result * 2.2
			local difference = vector_2 + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 16 - Vector3.new(0, 7, 0)
			ctx.cam:Apply(difference, vector_2, 70 - 10 * result, p, 10, -1_000_000)
			return
		end

		local _ = ruptT0 - c.FallEnd
		if void.egg then
			local sum = 0.25 * smooth(seg(ruptT0, c.FallEnd + 0.4, c.Summon)) + (c.EyesAt <= ruptT0 and 0.25 or 0)
			void.egg:PivotTo(
				void.eggPivot
					* CFrame.new(
						math.sin(ruptT0 * 37) * sum,
						math.sin(ruptT0 * 29) * sum * 0.5,
						math.cos(ruptT0 * 41) * sum
					)
					* CFrame.Angles(0, 0, math.sin(ruptT0 * 23) * 0.010471975511965976 * sum)
			)
			if void.eggHL then
				void.eggHL.OutlineTransparency = 1
					- 0.75 * smooth(seg(ruptT0, c.FallEnd + 0.3, c.EyesAt)) * (math.sin(ruptT0 * 7) * 0.25 + 0.75)
			end

			void.eggLight.Brightness = (0.9 + 2.2 * smooth(seg(ruptT0, c.FallEnd + 0.3, c.EyesAt)))
				* (math.sin(ruptT0 * 9) * 0.3 + 0.7)
			void.leak.Rate = (self.lite and 6 or 16) * smooth(seg(ruptT0, c.FallEnd + 0.6, c.EyesAt))
		end
		self:_once("tremble", ruptT0 >= c.FallEnd + 0.5, function()
			self:_p("esShake", { vol = 0.3, speed = 0.55 })
			self:_p("heartSub", { vol = 0.35 })
		end)
		self:_once("crack1", ruptT0 >= c.FallEnd + 1.2, function()
			self:_p("esCrack", { vol = 0.35, speed = 0.6 })
		end)
		self:_once("eyes", c.EyesAt <= ruptT0, function()
			for _, instance in ipairs(void.eyes) do
				TweenService:Create(instance, TweenInfo.new(0.35), { Transparency = 0 }):Play()
			end
			self:_p("eyes", { vol = 0.6 })
			self:_p("heartFinal", { vol = 0.35, speed = 0.5 })
			ctx.cam:Shake(0.05, 0.6)
		end)
		if c.EyesAt <= ruptT0 and void.eyes[1] then
			local remainder = (ruptT0 - c.EyesAt) % 2.3
			local transparency = if remainder > 2.12 then 1 else 0
			for _, eye in ipairs(void.eyes) do
				if eye.Transparency < 0.95 or transparency == 0 then
					eye.Transparency = transparency
				end
			end
		end
		self:_once("sil", c.SilAt <= ruptT0, function()
			if void.silHL then
				void.silHL.FillTransparency, void.silHL.OutlineTransparency = 0, 0.1
				for _, part2 in ipairs(void.sil.model:GetDescendants()) do
					if part2:IsA("BasePart") then part2.LocalTransparencyModifier = 0 end
				end
			end
			if self.bolts then
				self.bolts:Strike(
					os.clock(),
					"big",
					void.eggC + Vector3.new(0, 120, 0) + right * 60,
					void.eggC + Vector3.new(0, 8, 0),
					0.3,
					0.14,
					self.theme.void.energy
				)
			end
			self:_flashAt(void.eggC + Vector3.new(0, 30, 0) - flat2 * 40, self.theme.void.energy, 0.35)
			self:_p("thunder", { vol = 0.5, speed = 0.6 })
			self:_p("voidStutter", { vol = 0.2 })
			task.delay(0.32, function()
				if void.silHL then
					void.silHL.FillTransparency, void.silHL.OutlineTransparency = 1, 1
				end
				if void.sil then
					for _, part2 in ipairs(void.sil.model:GetDescendants()) do
						if part2:IsA("BasePart") then part2.LocalTransparencyModifier = 1 end
					end
				end
			end)
		end)
		if self.bolts then self.bolts:Step(os.clock()) end

		local cframe = CFrame.new(vector, vector + flat2)
		local worldPoint = void.eggC - flat2 * (void.eggSize and void.eggSize.X * 0.4 or 16) + Vector3.new(0, 2, 0)
		if ruptT0 < c.Summon then
			self:_pose(cframe, v.stand, v2, flat2)
			if actor then
				actor:Look(void.eggC, 0.9, 0.3)
				actor:Commit()
			end

			local sum = v2 - flat2 * 30 + right * 14 + Vector3.new(0, 6, 0)
			local alpha = if c.EyesAt <= ruptT0 then smooth(seg(ruptT0, c.EyesAt, c.Summon)) else 0
			ctx.cam:Apply(
				sum:Lerp(v2 - flat2 * 16 + right * 6 + Vector3.new(0, 3.5, 0), alpha),
				void.eggC + Vector3.new(0, 2, 0) - Vector3.new(0, 10, 0) * (1 - alpha),
				62 - 8 * alpha,
				p,
				6,
				-1_000_000
			)
			return
		end

		self:_once("summon", true, function()
			if spear then spear:SetVisible(true) end
			self:_p("voidGlint", { vol = 0.4 })
			self.spearHum = self:_p("spearHum", { loop = true, vol = 0 })
			if self.spearHum then self.sfxReal:Ramp(self.spearHum, 0.3, 1.2) end
		end)
		if ruptT0 < c.Catch then
			local result = seg(ruptT0, c.Summon, c.Catch)
			self:_pose(cframe, blendPose(v.stand, v.summon, smooth(result * 2)), v2, flat2)
			if actor then
				actor:Look(vector + Vector3.new(0, 8, 0) - flat2 * 4, 0.8, 0.2)
				actor:Commit()
			end
			if spear and actor then
				local position2 = actor:PartCF("RightHand").Position
				local sum = position2 + Vector3.new(0, 60, 0) - flat2 * 40 + right * 20
				local position3 = sum:Lerp(position2, easeIn(result))
				local direction = (position2 - sum).Unit
				local tipAxis = spear.tipAxis or Vector3.new(0, 0, -1)
				spear:SetHandle(
					CFrame.lookAt(position3, position3 + direction)
						* CFrame.fromRotationBetweenVectors(tipAxis, Vector3.new(0, 0, -1))
				)
			end
			local position2 = actor and actor:PartCF("Head").Position or vector + Vector3.new(0, 2, 0)
			ctx.cam:Apply(
				position2 + flat2 * 5 + right * 2.4 - Vector3.new(0, 0.6, 0),
				position2 + Vector3.new(0, 2.5, 0),
				52,
				p,
				8,
				-1_000_000
			)
			return
		end
		self:_once("catch", true, function()
			self:_p("voidSnap", { vol = 0.6 })
			self:_p("slam", { vol = 0.3, speed = 1.2 })
			ctx.cam:Shake(0.06, 0.3)
			self.chargeSnd = self:_p("charge", { vol = 0.5 })
			self:_p("voidBuild", { vol = 0.3 })
		end)
		if ruptT0 < c.Lunge then
			local result = seg(ruptT0, c.Catch, c.Hush)
			local blendedPose = blendPose(v.summon, v.charge, smooth(result * 1.6))
			self:_pose(cframe, blendedPose, v2, flat2)
			if actor then
				actor:Look(worldPoint, 0.9, 0.35)
				actor:Commit()
			end
			self:_spearInHand((worldPoint - vector).Unit * 0.7 + Vector3.new(0, 0.3, 0))
			local position2 = spear
				and (
					spear:HandleCF()
					* CFrame.new((spear.tipAxis or Vector3.new(0, 0, -1)) * (spear.length or 6) * 0.6)
				).Position
				or vector
			void.chargeHost.CFrame = CFrame.new(position2)
			void.chargeLight.Brightness = 5 * smooth(result) * (c.Hush <= ruptT0 and 0.5 or 1)
			if ruptT0 < c.Hush and ruptT0 >= (self.nextCharge or 0) then
				self.nextCharge = ruptT0 + (self.lite and 0.16 or 0.08)
				pcall(self._inward, self, position2, 6, self.theme.void.energy, 0.6, "mote")
			end
			self:_once("hush", c.Hush <= ruptT0, function()
				self.sfxReal:StopAll(0.12)
				if self.droneSnd then self.droneSnd = nil end
				self.spearHum = nil
			end)
			local position3 = actor and actor:PartCF("Head").Position or vector + Vector3.new(0, 2, 0)
			local angle = 0.9 - 0.5 * smooth(result)
			local sum = flat2 * math.cos(angle) + right * math.sin(angle)
			ctx.cam:Apply(
				position3 + sum * (4.2 - 1.2 * smooth(result)) - Vector3.new(0, 0.4, 0),
				position3:Lerp(position2, 0.35),
				50 - 10 * smooth(result),
				p,
				7,
				-1_000_000
			)
			return
		end

		local result = seg(ruptT0, c.Lunge, c.Hit1)
		local difference = worldPoint - flat2 * 3 - Vector3.yAxis * (actor and actor.standOffset or 3) * 0.2
		local vector_2 = vector:Lerp(difference, easeIn(result)) + Vector3.yAxis * math.sin(result * math.pi) * 3
		if ruptT0 < c.Shatter then
			self:_pose(CFrame.new(vector_2, vector_2 + flat2), blendPose(v.charge, v.lunge, smooth(result * 2)))
			self:_spearInHand(flat2)
		end
		local result2 = self:_subjects(actor and actor.model, spear and spear.model, void.egg)
		self:_once("lunge", true, function()
			self:_p("leap", { vol = 0.6 })
			self:_p("blast", { vol = 0.25, speed = 1.4 })
		end)
		self:_once("hit1", c.Hit1 <= ruptT0, function()
			self:_impact("hit1", worldPoint, flat2, result2)
			self:_p("secExtract", { vol = 0.8 })
			self:_p("blast", { vol = 0.5 })
			ctx.cam:Shake(0.2, 0.35)
		end)
		self:_once("hit2", c.Hit2 <= ruptT0, function()
			self:_impact("hit2", worldPoint, flat2, result2)
			self:_p("voidBoom2", { vol = 0.6 })
			self:_p("slam", { vol = 0.6 })
			ctx.cam:Shake(0.25, 0.3)
		end)
		self:_once("hush2", c.Hush2 <= ruptT0, function() self.sfxReal:StopAll(0.04) end)
		self:_once("hit3", c.Hit3 <= ruptT0, function()
			self:_impact("hit3", worldPoint, nil, result2)
			self:_p("secRupture", { vol = 0.9 })
			self:_p("voidBoom", { vol = 0.9 })
			self:_p("ruptureBoom", { vol = 0.7 })
			self:_p("heartFinal", { vol = 0.6 })
			ctx.cam:Shake(0.45, 0.9)
			if self.bolts then
				for i = 1, if self.lite then 3 else 6 do
					local angle = i * 1.1
					self.bolts:Strike(
						os.clock() + i * 0.02,
						"big",
						worldPoint + Vector3.new(math.cos(angle), math.sin(angle), 0) * 60,
						worldPoint,
						0.4,
						0.14,
						self.theme.void.energy
					)
				end
			end
		end)
		self:_once("shatter", c.Shatter <= ruptT0, function()
			self:_p("crackBig", { vol = 0.7 })
			self:_p("rubble", { vol = 0.5 })
			if self.cc then
				TweenService:Create(self.cc, TweenInfo.new(0.3), { Brightness = 0.85 }):Play()
			end
		end)
		if void.egg and c.Hit3 <= ruptT0 then
			local result3 = seg(ruptT0, c.Hit3, c.Back)
			local smoothed = smooth(result3)
			void.egg:PivotTo(
				void.eggPivot * CFrame.new(0, -smoothed * 6, 0) * CFrame.Angles(0, 0, math.rad(4) * smoothed)
			)
			void.eggLight.Brightness = 6 * (1 - smoothed * 0.5)
			void.leak.Rate = 60
		end

		local v3, v4, v5

		if ruptT0 < c.Hit1 then
			v3 = vector_2 + right * 7 + Vector3.new(0, 1.2, 0) - flat2 * 1.5
			v4 = vector_2 + flat2 * 4
			v5 = 62
		elseif ruptT0 < c.Hit2 then
			v3 = vector_2 - Vector3.new(0, 2, 0) + right * 4 - flat2 * 3
			v4 = worldPoint
			v5 = 72
		else
			v3 = vector_2 - flat2 * 14 + right * 9 + Vector3.new(0, 4, 0)
			v4 = worldPoint
			v5 = 64
		end
		ctx.cam:Apply(v3, v4, v5, p, if ruptT0 < c.Hit3 then 30 else 6, -1_000_000)
		return
	end

	self:_once("back", true, function()
		self:_hideVoid()
		self.sfxReal:StopAll(0.1)
		if self.worldEggParent and e.model then e.model.Parent = ctx.folder end

		self:_fastForward(base.Grab + 0.25, base.RetreatLand)
		self:_light({}, 0)
		self:_grade({}, 0)
		if self.cc then
			self.cc.Brightness = 0.85
			TweenService:Create(self.cc, TweenInfo.new(0.5), { Brightness = 0 }):Play()
		end
		self:_p("voidReveal", { vol = 0.5 })
		self:_buildTakeover()
		local vector3 = Vector3.new(self.Pr.X, self.gy, self.Pr.Z)
		local flat2 = flat(self.C - vector3)
		ctx.cam:Snap(
			vector3 - flat2 * 11 + self.right * 7 + Vector3.new(0, 3, 0),
			self.eggMid + Vector3.yAxis * (e.Hs * 0.8),
			64
		)
	end)
	if ruptT0 < c.Land then
		local alpha = seg(ruptT0, c.Back, c.Land)
		local sum = self.eggMid + Vector3.yAxis * (e.Hs * 1.4 + 7)
		local vector3 = Vector3.new(self.Pr.X, self.gy + (actor and actor.standOffset or 3), self.Pr.Z)
		local sum2 = sum:Lerp(vector3, alpha) + Vector3.yAxis * math.sin(alpha * math.pi) * 4
		local flat2 = flat(self.C - vector3)
		local cframe = CFrame.Angles(-2 * math.pi * easeOut(alpha), 0, 0)
		self:_pose(
			CFrame.new(sum2, sum2 + flat2) * cframe:Lerp(identity, smooth(seg(alpha, 0.75, 1))),
			blendPose(v.tuck, v.landCrouch, smooth(seg(alpha, 0.55, 1)))
		)
		self:_spearInHand(-Vector3.new(0, 0.8, 0) + flat2 * 0.4)
		self:_rupture(ruptT0, c.Back - 1.5, 1 - seg(ruptT0, c.Back + 0.3, c.Land + 0.4))
		self.bolts:Step(os.clock())
		local sum3 = vector3 + flat2 * -11 + self.right * 7 + Vector3.new(0, 3, 0)
		ctx.cam:Apply(sum3, sum2:Lerp(self.eggMid, 0.3), 64, p, 8, self.gy + 0.6)
		return
	end
	self:_once("land", true, function()
		self:_p("land", { vol = 0.6 })
		self:_p("slam", { vol = 0.55 })
		self.fx:Landing(self.Pr, self.groundCol, self.k)
		ctx.cam:Shake(0.16, 0.5)
		if self.ring then self.ring:Hide() end
		for _, v in ipairs(self.debris or {}) do
			v.p.Transparency = 1
		end
		if self.ruptLight then self.ruptLight.Brightness = 0 end
	end)
	self:_once("takeover", c.Takeover <= ruptT0, function()
		self:_p("thunder", { vol = 0.6, speed = 0.75 })
		self:_p("voidTension", { vol = 0.35 })
		self:_p("secLevBuild", { vol = 0.5 })
	end)
	self:_base(base.RetreatLand + (ruptT0 - c.Land), p)
	self:_takeover(ruptT0, p)
	self:_special()
end

function EggStrikeCosmic:_cleanupScene()
	if self.black then
		self.black:Destroy()
		self.black = nil
		self.line = nil
	end
	if self.tears then
		self.tears:Destroy()
		self.tears = nil
	end
	self:_hideVoid()
	if self.ring then self.ring:Hide() end
	for _, v in ipairs(self.debris or {}) do
		if v.p then v.p.Transparency = 1 end
	end
	if self.ruptLight then self.ruptLight.Brightness = 0 end
	if self.worldEggParent and self.E and self.E.model and not self.skipped then
		self.E.model.Parent = self.ctx.folder
	end
end

function EggStrikeCosmic:Skip(flag: boolean?)
	if self.skipped then return end
	self:_cleanupScene()
	for _, instance in ipairs(self.own) do
		if instance.Parent then instance:Destroy() end
	end

	if not self.take then self:_restoreWorld(true) end
	if not self.lastB then self.lastB = self.c.Base.Hatch end
	EggStrikeTier.Skip(self, flag)
end

function EggStrikeCosmic:EndFx()
	EggStrike.EndFx(self)
	if self.specialTrack then pcall(function() self.specialTrack:Stop(0.3) end) end
end

function EggStrikeCosmic:Destroy()
	pcall(function() self:_cleanupScene() end)
	for _, instance in ipairs(self.own or {}) do
		if instance.Parent then instance:Destroy() end
	end
	pcall(function() self:_restoreWorld() end)
	if self.specialTrack then pcall(function() self.specialTrack:Stop(0) end) end
	EggStrikeTier.Destroy(self)
end

return EggStrikeCosmic