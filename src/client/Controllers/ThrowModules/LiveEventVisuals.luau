local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local success, result = pcall(function() return require(script.Parent:WaitForChild("SkyCycle")) end)
if not success then result = nil end
local LiveEventBeats = require(script.Parent:WaitForChild("LiveEventBeats"))
local isCorruption = Workspace:GetAttribute("Dimension") == "Corruption"

local LiveEventVisuals = {}
LiveEventVisuals.Current = nil

local fromRGB = Color3.fromRGB
local dict = {
	Aurora = "rbxassetid://92955620129543",
	AuroraGreen = "rbxassetid://73460774390447",
	AuroraTeal = "rbxassetid://77522637591701",
	AuroraRose = "rbxassetid://106308221662218",
	AuroraHaze = "rbxassetid://133405310746081",
	AuroraSoft1 = "rbxassetid://112648794631267",
	AuroraSoft2 = "rbxassetid://72893219498332",
	CurtainGreen = "rbxassetid://138209478204316",
	CurtainMix = "rbxassetid://101448560152328",
	AuroraVeil = "rbxassetid://108526502157272",
	BandA = "rbxassetid://97107298714525",
	BandB = "rbxassetid://104676912261560",
	BandC = "rbxassetid://87760610594161",
	EclipseCorona = "rbxassetid://84103995052999",
	EclipseDisc = "rbxassetid://121710017516870",
	EclipseHorizon = "rbxassetid://130047099517068",
	BHFlowA = "rbxassetid://75797646991422",
	BHFlowB = "rbxassetid://90371772932636",
	BHDust = "rbxassetid://111530917793825",
	BHBand = "rbxassetid://137765759280506",
	BHHalo2 = "rbxassetid://111176974714735",
	BHBand2 = "rbxassetid://88245483291213",
	NebulaA = "rbxassetid://80484405121071",
	NebulaB = "rbxassetid://91021264490777",
	Meteor = "rbxassetid://125957051537315",
	DivSun = "rbxassetid://102132329889706",
	DivRing = "rbxassetid://103345991355316",
	DivRay = "rbxassetid://92117841793313",
	DivCloud = "rbxassetid://91503902948844",
	Glow = "rbxassetid://112127736032554",
}

local function lowQuality()
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled or success and result > 0 and result <= 4
end
local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end
local function lerp(a, b, t: number)
	if typeof(a) == "Color3" then return a:Lerp(b, t) end
	return a + (b - a) * t
end
local function atmosphere(): Instance?
	return Lighting:FindFirstChildOfClass("Atmosphere")
end
local function grade(): Instance?
	local colorGrade = Lighting:FindFirstChild("ColorGrade")
	return if colorGrade and colorGrade:IsA("ColorCorrectionEffect") then colorGrade else nil
end
local function sky(): Instance?
	return Lighting:FindFirstChildOfClass("Sky")
end
local function clouds(): Instance?
	return Workspace.Terrain:FindFirstChildOfClass("Clouds")
end

local v = {
	L = {
		get = function() return Lighting end,
		props = {
			"Brightness",
			"ExposureCompensation",
			"Ambient",
			"OutdoorAmbient",
			"EnvironmentDiffuseScale",
			"EnvironmentSpecularScale",
			"GeographicLatitude",
			"ColorShift_Top",
			"ColorShift_Bottom",
			"ShadowSoftness",
		},
	},
	A = { get = atmosphere, props = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" } },
	S = { get = sky, props = { "StarCount", "MoonAngularSize", "SunAngularSize" } },
	G = { get = grade, props = { "TintColor", "Brightness", "Contrast", "Saturation" } },
	C = { get = clouds, props = { "Cover", "Density", "Color" } },
	R = {
		get = function(): Instance? return Lighting:FindFirstChildOfClass("SunRaysEffect") end,
		props = { "Intensity" },
	},
}
local function capture()
	local result = { clock = Lighting.ClockTime }
	for k, v2 in pairs(v) do
		local result2 = v2.get()
		if result2 then
			result[k] = {}
			for _, key in ipairs(v2.props) do
				result[k][key] = result2[key]
			end
		end
	end
	return result
end
local function write(p)
	if p.clock then Lighting.ClockTime = p.clock % 24 end
	for k, v2 in pairs(v) do
		local result = v2.get()
		local entry = p[k]
		if result and entry then
			for k2, v3 in pairs(entry) do
				pcall(function() result[k2] = v3 end)
			end
		end
	end
end

local function newBag()
	local liveEventSky = Instance.new("Folder")
	liveEventSky.Name = "LiveEventSky"
	liveEventSky.Parent = Workspace.CurrentCamera
	local skyAnchor = Instance.new("Part")
	skyAnchor.Name = "SkyAnchor"
	skyAnchor.Anchored = true
	skyAnchor.CanCollide = false
	skyAnchor.CanQuery = false
	skyAnchor.CanTouch = false
	skyAnchor.CastShadow = false
	skyAnchor.Transparency = 1
	skyAnchor.Size = Vector3.one
	skyAnchor.Parent = liveEventSky
	local liveEventWorld = Instance.new("Folder")
	liveEventWorld.Name = "LiveEventWorld"
	liveEventWorld.Parent = Workspace
	local bag = {
		folder = liveEventSky,
		anchor = skyAnchor,
		updates = {},
		curtains = {},
		alpha = 0,
		world = liveEventWorld,
		skyFade = 0,
	}
	function bag.show(flag: boolean)
		local currentCamera = if flag then Workspace.CurrentCamera else nil
		local Workspace2 = if flag then Workspace else nil

		if liveEventSky.Parent ~= currentCamera then liveEventSky.Parent = currentCamera end
		if liveEventWorld.Parent ~= Workspace2 then liveEventWorld.Parent = Workspace2 end
	end
	function bag.destroy()
		if bag.onEnd then
			local onEnd = bag.onEnd
			bag.onEnd = nil
			pcall(onEnd)
		end
		if bag.restoreWind then pcall(bag.restoreWind) end
		liveEventSky:Destroy()
		liveEventWorld:Destroy()
	end
	return bag
end

local function att(parent, position: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Position = position
	attachment.Parent = parent
	return attachment
end

local _ = { "AuroraGreen", "AuroraTeal", "AuroraRose", "AuroraGreen" }
local function curtainAt(data, data2)
	local radius = data2.radius
	local function pos(angle: number, y: number): Vector3
		return Vector3.new(math.sin(angle) * radius, y, -math.cos(angle) * radius)
	end
	local result = pos(data2.yaw0, data2.h0)
	local result2 = pos(data2.yaw1, data2.h1)
	local direction = (result2 - result).Unit
	local vector3 = Vector3.new(-direction.Z, 0, direction.X)
	local function mk(vector3_2: Vector3)
		local attachment = Instance.new("Attachment")
		attachment.CFrame = CFrame.fromMatrix(vector3_2, vector3, Vector3.yAxis)
		attachment.Parent = data.anchor
		return attachment
	end

	local attachment0 = mk(result)
	local attachment1 = mk(result2)
	local list = {}
	local function layer(
		tex: string,
		width: number,
		textureSpeed: number,
		bright: number,
		textureLength: number,
		value: number,
		zOffset: number
	)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = attachment0, attachment1
		beam.Texture = dict[tex]
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureLength = textureLength
		beam.TextureSpeed = textureSpeed
		beam.FaceCamera = false
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 0
		local width1 = width * (data2.taper or 0.8)
		beam.Width0 = width
		beam.Width1 = width1
		beam.Segments = 40
		beam.ZOffset = zOffset
		beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, value),
			NumberSequenceKeypoint.new(0.5, value * 0.7),
			NumberSequenceKeypoint.new(0.85, value),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.Parent = data.anchor
		table.insert(list, { beam = beam, bright = bright, width = width })
	end
	layer(data2.tex, data2.width, data2.speed, data2.bright, data2.texLen, 0.08, 0)
	if data2.shimmer then
		layer(data2.tex2, data2.width * 0.85, -data2.speed * 2.6, data2.bright * 0.55, data2.texLen * 0.6, 0.35, 1)
	end
	local seed, f1, f2 = data2.seed, data2.f1, data2.f2
	local sin = 0
	local curtain = { surgeAt = 0 }
	function curtain.surge()
		curtain.surgeAt = os.clock()
	end
	table.insert(data.curtains, curtain)
	table.insert(data.updates, function(p: number, p2: number)
		local curve = data2.curve
		local product = curve * (math.sin(p * f1 + seed) + math.sin(p * f2 * 2.3 + seed * 1.7) * 0.45)
		local product2 = curve * (math.sin(p * f2 + seed + 2.1) + math.sin(p * f1 * 1.9 + seed * 0.6) * 0.45)

		local v = math.sin(p * 0.05 + seed) * 18
		local v2 = math.sin(p * 0.043 + seed + 1) * 22
		local v3 = math.sin(p * 0.021 + seed) * 0.06
		attachment0.Position = pos(data2.yaw0 + v3, data2.h0 + v)
		attachment1.Position = pos(data2.yaw1 + v3, data2.h1 + v2)

		local elapsed = os.clock() - curtain.surgeAt
		sin = if elapsed < 4.5 then math.sin(math.clamp(elapsed / 4.5, 0, 1) * math.pi) else 0
		local v4 = math.sin(p * (0.17 + f1) + seed * 3) * 0.28 + 0.72
		for i, item in ipairs(list) do
			local beam = item.beam
			beam.CurveSize0, beam.CurveSize1 = product * (i == 2 and 1.08 or 1), product2 * (i == 2 and 0.94 or 1)
			beam.Brightness = item.bright * p2 * (v4 + sin * 1.4)
			beam.Width0 = item.width * (math.sin(p * 0.09 + seed + i) * 0.08 + 0.92) * (sin * 0.12 + 1)
			beam.Width1 = item.width * (data2.taper or 0.8) * (math.sin(p * 0.07 + seed * 2 + i) * 0.08 + 0.92)
		end
	end)
end

local function ribbon(p, data)
	local radius = data.radius
	local function pos(angle: number, y: number): Vector3
		return Vector3.new(math.sin(angle) * radius, y, -math.cos(angle) * radius)
	end
	local vector3 = Vector3.new(0, if data.flip then -1 else 1, 0)
	local function frame(vector3_2: Vector3, direction: Vector3): CFrame
		local unit = Vector3.new(-direction.Z, 0, direction.X).Unit
		if unit:Dot(-vector3_2.Unit) < 0 then unit = -unit end
		local unit2 = (vector3 * math.cos(data.tilt) + unit * math.sin(data.tilt)).Unit
		local direction2 = (unit * math.cos(data.tilt) - vector3 * math.sin(data.tilt)).Unit
		return CFrame.fromMatrix(vector3_2, direction2, unit2)
	end
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent, attachment2.Parent = p.anchor, p.anchor
	local list = {}
	for _, layer in ipairs(data.layers) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Texture = dict[layer[1]]
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureLength = layer[6]
		beam.TextureSpeed = layer[3]
		beam.FaceCamera = false
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 0
		beam.Segments = 40
		beam.ZOffset = layer[7] or 0
		beam.Color = data.color or ColorSequence.new(Color3.new(1, 1, 1))
		local value = layer[5]

		local function lerp2(t: number)
			return value + (1 - value) * t
		end
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, lerp2(0.97)), NumberSequenceKeypoint.new(0.17, lerp2(0.85)),
			NumberSequenceKeypoint.new(0.27, lerp2(0.55)), NumberSequenceKeypoint.new(0.37, lerp2(0.2)), NumberSequenceKeypoint.new(0.45, value),
			NumberSequenceKeypoint.new(0.55, value), NumberSequenceKeypoint.new(0.63, lerp2(0.2)), NumberSequenceKeypoint.new(0.73, lerp2(0.55)),
			NumberSequenceKeypoint.new(0.83, lerp2(0.85)), NumberSequenceKeypoint.new(0.92, lerp2(0.97)), NumberSequenceKeypoint.new(1, 1),
		})
		beam.Parent = p.anchor
		table.insert(list, { beam = beam, wMul = layer[2], bright = layer[4] })
	end
	local seed = data.seed
	table.insert(p.updates, function(p: number, p2: number)
		local y = data.h0 + math.sin(p * 0.045 + seed) * 10
		local y2 = data.h1 + math.sin(p * 0.038 + seed + 1.3) * 12
		local v = math.sin(p * 0.019 + seed) * 0.04
		local result = pos(data.yaw0 + v, y)
		local result2 = pos(data.yaw1 + v, y2)
		local direction = (result2 - result).Unit
		attachment.CFrame, attachment2.CFrame = frame(result, direction), frame(result2, direction)

		local curveSize0 = data.curve * (math.sin(p * data.f1 + seed) + math.sin(p * data.f1 * 2.6 + seed * 2) * 0.35)
		local curveSize1 = data.curve * (math.sin(p * data.f2 + seed + 2) + math.sin(p * data.f2 * 2.2 + seed) * 0.35)
		local v2 = math.sin(p * 0.09 + seed * 3) * 0.1 + 0.9
		for i, item in ipairs(list) do
			local beam = item.beam
			beam.CurveSize0 = curveSize0
			beam.CurveSize1 = curveSize1
			local width0 = data.width * item.wMul * (math.sin(p * 0.07 + seed + i) * 0.06 + 0.94)
			local width1 = width0 * data.taper
			beam.Width0 = width0
			beam.Width1 = width1
			beam.Brightness = item.bright * p2 * (if i == 1 then v2 else 1.8 - v2)
		end
	end)
end

local function shootingStars(state, min: number, max: number)
	local random = Random.new()
	local endTime = os.clock() + random:NextNumber(2, 5)
	local v
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent, attachment2.Parent = state.anchor, state.anchor
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Segments = 1
	beam.Width0, beam.Width1 = 0.2, 2.2
	beam.Color = ColorSequence.new(fromRGB(170, 220, 255), fromRGB(255, 255, 255))
	beam.Transparency = NumberSequence.new(1, 0.1)
	beam.Brightness = 0
	beam.Parent = state.anchor
	table.insert(state.updates, function(_: number, p: number)
		local now = os.clock()
		if not v and now >= endTime and p > 0.6 then
			local angle = random:NextNumber(-1.4, 1.4)
			local number = random:NextNumber(450, 650)
			local vector3 = Vector3.new(
				math.sin(angle) * number,
				random:NextNumber(300, 420),
				-math.cos(angle) * number
			)
			local vector3_2 = Vector3.new(
				random:NextNumber(-1, 1),
				random:NextNumber(-0.55, -0.25),
				random:NextNumber(-0.3, 0.3)
			)
			local unit = vector3_2.Unit
			v = {
				t0 = now,
				dur = random:NextNumber(0.6, 1),
				start = vector3,
				dir = unit,
				len = random:NextNumber(140, 240),
			}
		end
		if v then
			local progress = (now - v.t0) / v.dur
			if progress >= 1 then
				v = nil
				beam.Brightness = 0
				endTime = now + random:NextNumber(min, max)
			else
				local position = v.start + v.dir * v.len * progress
				local position2 = position - v.dir * math.min(70, v.len * progress)
				attachment.Position = position2
				attachment2.Position = position
				beam.Brightness = math.sin(progress * math.pi) * 2.2
			end
		end
	end)
end

local function hazeBank(p, angle: number, angle2: number, y: number, width: number, p2: number)
	local function mk(angle: number)
		local attachment = Instance.new("Attachment")
		local vector3 = Vector3.new(math.sin(angle) * 760, y, -math.cos(angle) * 760)
		attachment.CFrame = CFrame.fromMatrix(vector3, Vector3.zAxis, Vector3.yAxis)
		attachment.Parent = p.anchor
		return attachment
	end
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = mk(angle), mk(angle2)
	beam.Texture = "rbxassetid://133405310746081"
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.FaceCamera = false
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Width0 = width
	beam.Width1 = width
	beam.Segments = 24
	beam.ZOffset = -2
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.45),
		NumberSequenceKeypoint.new(0.75, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.Parent = p.anchor
	table.insert(
		p.updates,
		function(a: number, b: number)
			beam.Brightness = p2 * b * (math.sin(a * 0.13 + angle) * 0.15 + 0.85)
		end
	)
end

local function motes(state, options)
	local motes2 = Instance.new("Part")
	motes2.Name = "Motes"
	motes2.Anchored = true
	motes2.CanCollide = false
	motes2.CanQuery = false
	motes2.CanTouch = false
	motes2.CastShadow = false
	motes2.Transparency = 1
	motes2.Size = Vector3.new(140, 40, 140)
	motes2.Parent = state.folder
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxassetid://112127736032554"
	particleEmitter.Shape = Enum.ParticleEmitterShape.Box
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	particleEmitter.Rate = if lowQuality() then (options.rate or 16) * 0.45 else options.rate or 16
	particleEmitter.Lifetime = NumberRange.new(7, 12)
	particleEmitter.Speed = NumberRange.new(0.4, 1.4)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Acceleration = Vector3.new(0, options.rise or 0.25, 0)
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, options.size or 0.35),
		NumberSequenceKeypoint.new(0.8, options.size or 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.25),
		NumberSequenceKeypoint.new(0.75, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Color = options.color or ColorSequence.new(fromRGB(120, 255, 220), fromRGB(190, 140, 255))
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Parent = motes2
	state.motes = motes2
	table.insert(state.updates, function(_: number, p: number)
		particleEmitter.Enabled = p > 0.5
	end)
end

local currentLiveEventMusic
local liveEventMusicFade

local function musicTo(soundId: string?, vol: number?, playbackSpeed: number?, liveEventMusicFade2: number?)
	local previousLiveEventMusic = currentLiveEventMusic
	local v = liveEventMusicFade2 or liveEventMusicFade or 2.4
	currentLiveEventMusic = nil
	if previousLiveEventMusic then
		task.spawn(function()
			local volume = previousLiveEventMusic.Volume
			local count = math.max(1, math.floor(v / 0.05))
			for i = 1, count do
				previousLiveEventMusic.Volume = volume * (1 - i / count)
				task.wait(v / count)
			end
			previousLiveEventMusic:Destroy()
		end)
	end
	if not soundId then
		SoundService:SetAttribute("LiveEventMusicFade", liveEventMusicFade)
		SoundService:SetAttribute("LiveEventMusicOn", false)
		liveEventMusicFade = nil
		return
	end
	liveEventMusicFade = liveEventMusicFade2
	local liveEventMusic = Instance.new("Sound")
	liveEventMusic.Name = "LiveEventMusic"
	liveEventMusic.SoundId = soundId
	liveEventMusic.Looped = true
	liveEventMusic.PlaybackSpeed = playbackSpeed or 1
	liveEventMusic.Volume = 0

	local soundGroup = SoundService:FindFirstChild("Music")
	if not soundGroup or not soundGroup:IsA("SoundGroup") then
		local music = Instance.new("SoundGroup")
		music.Name = "Music"
		music.Parent = SoundService
		soundGroup = music
	end
	local soundGroup2 = soundGroup:FindFirstChild("MusicSetting")
	if not soundGroup2 or not soundGroup2:IsA("SoundGroup") then
		local musicSetting = Instance.new("SoundGroup")
		musicSetting.Name = "MusicSetting"
		musicSetting.Parent = soundGroup
		soundGroup2 = musicSetting
	end
	liveEventMusic.SoundGroup = soundGroup2
	liveEventMusic.Parent = SoundService
	currentLiveEventMusic = liveEventMusic
	task.spawn(function()
		local startTime = os.clock()
		while not liveEventMusic.IsLoaded and currentLiveEventMusic == liveEventMusic and os.clock() - startTime < 12 do
			task.wait(0.1)
		end
		if currentLiveEventMusic ~= liveEventMusic then return end
		if not liveEventMusic.IsLoaded then
			warn("[LiveEventVisuals] event music failed to load, keeping the normal soundtrack: " .. soundId)
			currentLiveEventMusic = nil
			liveEventMusic:Destroy()
			SoundService:SetAttribute("LiveEventMusicFade", liveEventMusicFade2)
			SoundService:SetAttribute("LiveEventMusicOn", false)
			return
		end
		SoundService:SetAttribute("LiveEventMusicFade", liveEventMusicFade2)
		SoundService:SetAttribute("LiveEventMusicOn", true)
		liveEventMusic:Play()
		if liveEventMusicFade2 then
			local count = math.max(1, math.floor(liveEventMusicFade2 / 0.05))
			for i = 1, count do
				if currentLiveEventMusic ~= liveEventMusic then return end
				liveEventMusic.Volume = (vol or 0.3) * i / count
				task.wait(liveEventMusicFade2 / count)
			end
		else
			task.wait(1)
			for i = 1, 40 do
				if currentLiveEventMusic ~= liveEventMusic then return end
				liveEventMusic.Volume = (vol or 0.3) * i / 40
				task.wait(0.08)
			end
		end
	end)
end

local byCurrent = {}

byCurrent.CelestialNight = {
	duration = 18,
	clockPath = { 18.3, 21.6 },

	target = {
		L = {
			Brightness = 1.8,
			ExposureCompensation = 0.4,
			Ambient = fromRGB(64, 108, 112),
			OutdoorAmbient = fromRGB(92, 160, 154),
			EnvironmentDiffuseScale = 0.45,
			EnvironmentSpecularScale = 0.35,
			GeographicLatitude = -20,
			ColorShift_Top = fromRGB(90, 210, 185),
			ColorShift_Bottom = fromRGB(30, 90, 110),
		},
		A = {
			Density = 0.07,
			Offset = 0.05,
			Color = fromRGB(70, 104, 140),
			Decay = fromRGB(34, 66, 100),
			Glare = 0,
			Haze = 0.25,
		},
		S = { StarCount = 5000, MoonAngularSize = 12, SunAngularSize = 14 },
		G = { TintColor = fromRGB(208, 250, 238), Brightness = 0.02, Contrast = 0.1, Saturation = 0.2 },
		C = { Cover = 0.3, Density = 0.32, Color = fromRGB(90, 110, 140) },
	},
	music = { id = "rbxassetid://124064284287798", vol = 0.32 },
	build = function(state)
		local flag = not lowQuality()
		local list = {
			{ -1, 1, 560, 390, 430, 0.7, 420, 150, "BandA", "BandB", 1.75, 0.03 },
			{ -0.75, 0.6, 780, 290, 320, 0.2, 380, 130, "BandC", "BandA", 1.6, -0.025 },
			{ -2.4, -0.3, 430, 450, 470, 1.05, 360, 110, "BandB", "BandA", 1.5, 0.022 },
			{ 2.5, 3.8, 660, 320, 350, 0.3, 360, 140, "BandA", "BandC", 1.5, -0.028 },
			{ 0.8, 1.9, 620, 330, 360, 0.4, 330, 120, "BandB", "BandC", 1.45, 0.026 },
		}
		local len = if flag then #list else 3
		local random = Random.new(5128)
		for i = 1, len do
			local item = list[i]
			local layers = { { item[9], 1, item[12], item[11], 0, random:NextNumber(800, 1000), 0 } }
			if flag then
				table.insert(layers, {
					item[10],
					0.85,
					-item[12] * 0.6,
					item[11] * 0.4,
					0.2,
					random:NextNumber(600, 750),
					-1,
				})
			end
			ribbon(state, {
				yaw0 = item[1], yaw1 = item[2], radius = item[3], h0 = item[4], h1 = item[5], tilt = item[6], width = item[7],
				curve = item[8], taper = random:NextNumber(0.8, 1.1), f1 = random:NextNumber(0.03, 0.055), f2 = random:NextNumber(0.025, 0.05),
				seed = random:NextNumber(0, 6.28), layers = layers,
			})
		end
		if flag then
			for i, v in ipairs({
				{ -0.45, 0.85, 700, 235, 262, 0.25, 300, 0.024 },
				{ 1.7, 2.9, 640, 300, 330, 0.35, 320, -0.026 },
			}) do
				ribbon(state, {
					yaw0 = v[1], yaw1 = v[2], radius = v[3], h0 = v[4], h1 = v[5], tilt = v[6], width = v[7], curve = 130, taper = 0.9, f1 = 0.04,
					f2 = 0.033, seed = i * 2.3, color = ColorSequence.new(
						fromRGB(236, 120, 255),
						fromRGB(130, 110, 255)
					),
					layers = {
						{ "BandC", 1, v[8], 1.9, 0.05, 900, 1 },
						{ "BandB", 0.8, -v[8] * 0.6, 0.8, 0.25, 680, 0 },
					},
				})
			end
		end
		for i = 0, 7 do
			local v = i / 8 * math.pi * 2
			ribbon(state, {
				yaw0 = v - 0.62, yaw1 = v + 0.62, radius = 740, h0 = 250, h1 = 250, tilt = 0, width = 700, curve = 0, taper = 1, f1 = 0.03, f2 = 0.03,
				seed = i * 1.7, color = ColorSequence.new(fromRGB(46, 110, 190)),
				layers = { { "EclipseHorizon", 1, (i % 2 == 0 and 1 or -1) * 0.002, 0.75, 0, 1400, -5 } },
			})
		end
		shootingStars(state, if flag then 4 else 7, if flag then 9 else 14)
		motes(state, {
			rate = 8,
			size = 0.28,
			color = ColorSequence.new(fromRGB(150, 240, 210), fromRGB(200, 160, 255)),
		})
		LiveEventBeats.CelestialNight(state)
	end,
}

local function hideCloudSea(p)
	local map = Workspace:FindFirstChild("Map")
	local skyAscension = map and map:FindFirstChild("SkyAscension")
	local cloudSea = skyAscension and skyAscension:FindFirstChild("CloudSea")
	if not cloudSea then return end
	local function set(localTransparencyModifier: number)
		for _, part in ipairs(cloudSea:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = localTransparencyModifier
			end
		end
	end
	set(1)
	local lastValue = 0
	table.insert(p.updates, function(p: number, _: number)
		if p - lastValue > 2 then
			lastValue = p
			set(1)
		end
	end)
	p.folder.Destroying:Connect(function() set(0) end)
end

local function ring(data, state)
	local n = state.n or 8
	local v = 2 * math.pi / n
	local v2 = math.tan(v / 4) * (4 / 3)
	local list = {}
	local list2 = {}
	for i = 0, n - 1 do
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent, attachment2.Parent = data.anchor, data.anchor
		list2[i] = { attachment, attachment2 }
		local sum = (state.phase or 0) + (i + 0.5) * v
		local qb = if state.brightAt then state.brightAt(sum) else 1
		for _, layer in ipairs(state.layers) do
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.Texture = if layer.tex then dict[layer.tex] else ""
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureSpeed = layer.speed or 0
			beam.FaceCamera = false
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 0
			beam.Segments = 16
			beam.ZOffset = layer.z or 0
			beam.Color = layer.color or ColorSequence.new(Color3.new(1, 1, 1))
			beam.Transparency = NumberSequence.new(layer.alpha or 0)
			beam.Parent = data.anchor
			table.insert(list, { beam = beam, q = i, L = layer, qb = qb })
		end
	end

	local s = state.s or 1
	local _unit = state.a:Cross(state.b).Unit
	local list3 = {}
	local function place(x: number)
		for i = 0, n - 1 do
			local angle = (state.phase or 0) + i * v
			local function cf(angle: number)
				local position = state.C + (state.a * math.cos(angle) + state.b * (s * math.sin(angle))) * x
				local product = (-state.a * math.sin(angle) + state.b * (s * math.cos(angle))) * x
				local unit = product.Unit
				local unit2 = unit:Cross(state.a:Cross(state.b).Unit).Unit
				if unit2:Dot(position - state.C) < 0 then unit2 = -unit2 end
				return CFrame.fromMatrix(position, unit, unit2), product.Magnitude
			end
			local cframe, magnitude = cf(angle)
			local cframe2, magnitude2 = cf(angle + v)
			local entry = list2[i][1]
			local entry2 = list2[i][2]
			entry.CFrame = cframe
			entry2.CFrame = cframe2
			list3[i] = { v2 * magnitude / x, v2 * magnitude2 / x, angle, angle + v }
		end
		for _, item in ipairs(list) do
			local beam = item.beam
			beam.CurveSize0, beam.CurveSize1 = list3[item.q][1] * x, list3[item.q][2] * x
			local product = state.width * (item.L.wMul or 1)
			local item2 = list3[item.q]
			beam.Width0 = product * (if state.widthAt then state.widthAt(item2[3]) else 1)
			beam.Width1 = product * (if state.widthAt then state.widthAt(item2[4]) else 1)
			beam.TextureLength = v * x / (item.L.tiles or 1)
		end
	end
	place(state.R)
	table.insert(data.updates, function(p: number, p2: number)
		local sin = 1
		if state.inflow then
			local ratio = (p + (state.inflowOffset or 0)) % state.inflow.period / state.inflow.period
			place(state.inflow.from + (state.inflow.to - state.inflow.from) * ratio)
			sin = math.sin(ratio * math.pi)
		end
		if state.precess then
			local cframe = CFrame.fromAxisAngle(state.precess.axis, p * state.precess.rate)
			state.a, state.b = cframe:VectorToWorldSpace(state.a0), cframe:VectorToWorldSpace(state.b0)
			place(state.R)
		end
		local v = if state.mul then state.mul() else 1
		for _, item in ipairs(list) do
			local v3 = math.sin(p * (0.6 + 0.11 * item.q) + item.q * 1.7) * 0.07 + 0.93
			item.beam.Brightness = item.L.bright * item.qb * p2 * sin * v3 * v
		end
	end)
end

local function blackHole(data, data2)
	local vector3 = Vector3.new(
		math.sin(data2.yaw) * math.cos(data2.elev),
		math.sin(data2.elev),
		-math.cos(data2.yaw) * math.cos(data2.elev)
	)
	local position = vector3 * data2.dist
	local v = -vector3
	local direction = (Vector3.yAxis - v * Vector3.yAxis:Dot(v)).Unit
	local unit = (-v):Cross(direction).Unit

	local roll = data2.roll or 0
	local vector = unit * math.cos(roll) + direction * math.sin(roll)
	local b = direction * math.cos(roll) - unit * math.sin(roll)
	local rs = data2.rs

	local attachment = Instance.new("Attachment")
	attachment.Position = position
	attachment.Parent = data.anchor
	local eventHorizon = Instance.new("BillboardGui")
	eventHorizon.Name = "EventHorizon"
	eventHorizon.Adornee = attachment
	eventHorizon.Size = UDim2.fromScale(rs * 2, rs * 2)
	eventHorizon.LightInfluence = 0
	eventHorizon.MaxDistance = math.huge
	eventHorizon.AlwaysOnTop = false
	eventHorizon.Parent = data.folder
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.BackgroundTransparency = 1
	frame.Parent = eventHorizon
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	table.insert(data.updates, function(_: number, p: number)
		frame.BackgroundTransparency = 1 - p
	end)
	local hi = data2.hi

	ring(data, {
		n = 12,
		C = position - v * rs * 0.15 + b * rs * 0.06, a = vector, b = b, R = rs * 1.66, width = rs * 1.2,
		phase = 0,
		widthAt = function(angle): number
			return if math.sin(angle) >= 0 then math.cos(angle) ^ 2 * 0.55 + 0.85 else math.cos(angle) ^ 2 * 0.75 + 0.45
		end,
		brightAt = function(angle): number
			local sin = math.sin(angle)
			return if sin >= 0 then sin * 0.3 + 0.85 else math.cos(angle) ^ 2 * 0.6 + 0.3
		end,
		layers = {
			{ tex = "BHHalo2", speed = 0.03, bright = 1.9, tiles = 1 },
			hi and { tex = "BHFlowA", speed = 0.05, bright = 0.5, tiles = 1, wMul = 0.7, z = 1 } or nil,
		},
	})

	ring(data, {
		n = 16,
		C = position - v * 1, a = vector, b = b, R = rs * 1.03, width = math.max(2, rs * 0.016), phase = 0,
		brightAt = function(angle): number
			return math.clamp(math.sin(angle) + 0.45, 0, 1) * 0.7 + 0.3
		end,
		layers = { { tex = nil, bright = 2, color = ColorSequence.new(fromRGB(255, 222, 160)) } },
	})

	local diskTilt = math.rad(data2.diskTilt or 3.5)
	local b2 = -v * math.cos(diskTilt) + b * math.sin(diskTilt)
	local unit2 = vector:Cross(b2).Unit
	local diskDepth = data2.diskDepth or 0.5
	local list = {
		{ 1.32, 0.56, 1.65, 0.05 }, { 1.9, 0.66, 1.5, 0.04 }, { 2.55, 0.78, 1.35, 0.032 }, { 3.25, 0.85, 1.1, 0.025 },
		{ 3.95, 0.9, 0.75, 0.02 },
	}
	local len = if hi then #list else 3
	local function fn(angle): number
		return 0.9 - math.sin(angle) * 0.25 - math.cos(angle) * 0.12
	end
	for i = 1, len do
		local item = list[i]
		local list2
		if hi and i <= 4 then
			list2 = {
				{ 0, 1, 1 },
				{ 0.085, 0.45, 0.9 },
				{ -0.085, 0.45, 0.9 },
				{ 0.17, 0.2, 0.8 },
				{ -0.17, 0.2, 0.8 },
			}
		elseif i <= 3 then
			list2 = { { 0, 1, 1 }, { 0.1, 0.5, 0.9 }, { -0.1, 0.5, 0.9 } }
		else
			list2 = { { 0, 1, 1 } }
		end
		for j, item2 in ipairs(list2) do
			local v2 = math.rad(({ 0, 1.4, -1.1, 2.4, -2 })[j] or 0)
			local b3 = -v * math.cos(diskTilt + v2) + b * math.sin(diskTilt + v2)
			local sum = i * 1.9 + j * 0.7
			ring(data, {
				n = 6,
				C = position + unit2 * rs * item2[1], a = vector, b = b3, s = diskDepth, R = rs
					* item[1]
					* (1 + 0.04 * (j - 1)),
				width = rs * item[2] * item2[3], phase = 0.3 * j,
				widthAt = function(x): number return math.sin(2 * x + sum) * 0.2 + 1 end,
				brightAt = function(angle)
					return fn(angle) * (math.sin(5 * angle + sum) * 0.18 + 1)
				end,
				layers = {
					{ tex = "BHBand", speed = item[4] * (1 + 0.15 * (j - 1)), bright = item[3] * item2[2], tiles = 1 },
				},
			})
		end
	end

	for i = 1, if hi then 2 else 1 do
		ring(data, {
			n = 6,
			C = position, a = vector, b = b2, s = diskDepth, R = rs * 5, width = rs * 1.2, phase = 0,
			inflow = { from = rs * 5.6, to = rs * 3.6, period = 40 }, inflowOffset = (i - 1) * 20,
			layers = { { tex = "BHDust", speed = 0.02, bright = 0.9, tiles = 1 } },
		})
	end
end

byCurrent.PartyNight = {
	duration = 3.2,
	clockPath = { 21.4 },
	target = {
		L = {
			Brightness = 2,
			ExposureCompensation = 0.4,
			Ambient = fromRGB(112, 106, 158),
			OutdoorAmbient = fromRGB(140, 134, 196),
			EnvironmentDiffuseScale = 0.35,
			EnvironmentSpecularScale = 0.3,
			GeographicLatitude = -20,
			ColorShift_Top = fromRGB(120, 110, 210),
		},
		A = {
			Density = 0.06,
			Offset = 0.05,
			Color = fromRGB(74, 70, 130),
			Decay = fromRGB(40, 34, 90),
			Glare = 0,
			Haze = 0.2,
		},
		S = { StarCount = 5000, MoonAngularSize = 12, SunAngularSize = 14 },
		G = { TintColor = fromRGB(226, 222, 255), Brightness = 0.01, Contrast = 0.08, Saturation = 0.16 },
	},
	build = function(_) end,
}

byCurrent.SolarEclipse = {
	duration = 16,
	clockPath = { 22.2 },
	target = {
		L = {
			Brightness = 1.5,
			ExposureCompensation = 0.2,
			Ambient = fromRGB(92, 66, 40),
			OutdoorAmbient = fromRGB(150, 106, 60),
			EnvironmentDiffuseScale = 0.45,
			EnvironmentSpecularScale = 0.35,
			GeographicLatitude = -20,
			ColorShift_Top = fromRGB(255, 168, 72),
			ColorShift_Bottom = fromRGB(60, 28, 10),
		},
		A = {
			Density = 0.26,
			Offset = 0.3,
			Color = fromRGB(30, 48, 100),
			Decay = fromRGB(46, 56, 98),
			Glare = 0,
			Haze = 0.9,
		},
		S = { StarCount = 3500, MoonAngularSize = 0, SunAngularSize = 0 },
		G = { TintColor = fromRGB(255, 222, 178), Brightness = 0, Contrast = 0.2, Saturation = 0.06 },
		C = { Cover = 0, Density = 0, Color = fromRGB(62, 70, 100) },
	},
	music = { id = "rbxassetid://126674861912878", vol = 0.33 },
	build = function(data)
		blackHole(data, {
			yaw = 0.05,
			elev = math.rad(28),
			dist = 500,
			rs = 125,
			roll = math.rad(-9),
			diskTilt = 5,
			diskDepth = 0.5,
			hi = not lowQuality(),
		})

		LiveEventBeats.BlackHole(data, {
			dir = Vector3.new(0.044128988, 0.46947157, -0.88184416),
			C = Vector3.new(22.064493, 234.7358, -440.9221),
			rs = 125,
		})

		for i = 0, 7 do
			local v = i / 8 * math.pi * 2
			ribbon(data, {
				yaw0 = v - 0.62, yaw1 = v + 0.62, radius = 620, h0 = 270, h1 = 270, tilt = 0, width = 760, curve = 0, taper = 1, f1 = 0.03, f2 = 0.03,
				seed = i * 1.7, color = ColorSequence.new(fromRGB(90, 130, 235)),
				layers = { { "EclipseHorizon", 1, (i % 2 == 0 and 1 or -1) * 0.002, 0.85, 0, 1400, -4 } },
			})
		end
		hideCloudSea(data)
	end,
}

local function meteorShower(data, data2)
	local random = Random.new()
	local unit = data2.radiant.Unit
	local currentCamera = Workspace.CurrentCamera
	local function sky2(angle: number, angle2: number)
		return Vector3.new(math.sin(angle) * math.cos(angle2), math.sin(angle2), -math.cos(angle) * math.cos(angle2))
			* data2.radius
	end
	local list = {
		fromRGB(255, 170, 90), fromRGB(110, 200, 255), fromRGB(190, 120, 255), fromRGB(255, 110, 200), fromRGB(120, 255, 220),
	}
	local function billboard(value: number, imageColor: Color3)
		local attachment = Instance.new("Attachment")
		attachment.Parent = data.anchor
		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Adornee = attachment
		billboardGui.Size = UDim2.fromScale(value, value)
		billboardGui.LightInfluence = 0
		billboardGui.MaxDistance = math.huge
		billboardGui.Parent = data.folder
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = "rbxassetid://112127736032554"
		imageLabel.ImageColor3 = imageColor
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.ImageTransparency = 1
		imageLabel.Parent = billboardGui
		return attachment, billboardGui, imageLabel
	end

	local list2 = {}
	for i = 1, data2.count do
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent, attachment2.Parent = data.anchor, data.anchor
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Texture = "rbxassetid://125957051537315"
		beam.TextureMode = Enum.TextureMode.Stretch
		beam.TextureLength = 1
		beam.Segments = 6
		beam.Brightness = 0
		beam.Parent = data.anchor
		local beamClone = beam:Clone()
		beamClone.Transparency = NumberSequence.new(0.55)
		beamClone.Parent = data.anchor
		list2[i] = { a0 = attachment, a1 = attachment2, core = beam, glow = beamClone, active = false }
	end

	local adornee, _, imageLabel = billboard(95, fromRGB(255, 170, 100))
	local _, billboardGui, imageLabel2 = billboard(34, fromRGB(255, 245, 225))
	billboardGui.Adornee = adornee

	local adornee2, billboardGui2, imageLabel3 = billboard(1, fromRGB(255, 180, 120))
	local _, billboardGui3, imageLabel4 = billboard(1, fromRGB(255, 240, 220))
	billboardGui3.Adornee = adornee2
	local lastTime = -100

	local liveEventStormLight = Instance.new("ColorCorrectionEffect")
	liveEventStormLight.Name = "LiveEventStormLight"
	liveEventStormLight.Parent = currentCamera
	data.folder.Destroying:Connect(function() liveEventStormLight:Destroy() end)
	local v = 0
	local endTime = os.clock() + random:NextNumber(2, 4)

	local function pickClass()
		local number = random:NextNumber()
		if number < 0.62 then
			return {
				w = random:NextNumber(5, 8),
				len = random:NextNumber(70, 140),
				sp = random:NextNumber(230, 320),
				b = random:NextNumber(1.8, 2.4),
				d = random:NextNumber(0.6, 1),
			}
		end
		if number < 0.92 then
			return {
				w = random:NextNumber(9, 13),
				len = random:NextNumber(150, 240),
				sp = random:NextNumber(170, 240),
				b = random:NextNumber(2.3, 2.9),
				d = random:NextNumber(0.9, 1.4),
			}
		end
		return {
			w = random:NextNumber(15, 20),
			len = random:NextNumber(260, 340),
			sp = random:NextNumber(120, 170),
			b = 3,
			d = random:NextNumber(1.3, 1.8),
		}
	end
	local endTime2 = os.clock() + 0.5
	local endTime3 = os.clock() + random:NextNumber(3, 5)
	local function launch(big: boolean)
		for _, item in ipairs(list2) do
			if not item.active then
				local number = random:NextNumber(-1, 1)
				local start = sky2(
					number,
					math.rad(if big then random:NextNumber(40, 52) else random:NextNumber(12, 48))
				)
				local class = if big then { w = 30, len = 420, b = 3.2, d = random:NextNumber(2, 2.4) } else pickClass()
				item.active = true
				item.big = big
				item.t0, item.dur = os.clock(), class.d
				if big then
					local impactAt = sky2(number + random:NextNumber(0.25, 0.5), math.rad(random:NextNumber(1, 3)))
					item.dir = (impactAt - start).Unit
					item.speed = (impactAt - start).Magnitude / class.d
					item.impactAt = impactAt
				else
					local difference = start.Unit - unit
					item.dir = (
						difference.Unit
						+ Vector3.new(
							random:NextNumber(-0.12, 0.12),
							random:NextNumber(-0.3, -0.12),
							random:NextNumber(-0.12, 0.12)
						)
					).Unit
					item.speed = class.sp
					item.impactAt = nil
				end
				local len, w, b = class.len, class.w, class.b
				item.start = start
				item.len = len
				item.w = w
				item.b = b
				local v = if big then fromRGB(255, 160, 80) else list[random:NextInteger(1, #list)]
				item.core.Color = ColorSequence.new(v, Color3.new(1, 1, 1))
				item.glow.Color = ColorSequence.new(v)
				return
			end
		end
	end
	table.insert(data.updates, function(_: number, p: number)
		local now = os.clock()
		liveEventStormLight.Enabled = data.folder.Parent ~= nil
		if p > 0.5 and endTime2 <= now then
			endTime2 = now + random:NextNumber(data2.gap[1], data2.gap[2])
			launch(false)
		end
		if p > 0.6 and endTime3 <= now then
			endTime3 = now + random:NextNumber(7, 12)
			launch(true)
		end
		local position
		local v2 = 0
		for _, item in ipairs(list2) do
			if item.active then
				local progress = (now - item.t0) / item.dur
				if progress >= 1 then
					item.active = false
					item.core.Brightness, item.glow.Brightness = 0, 0
					if item.big and item.impactAt then
						adornee2.Position = item.impactAt
						lastTime = now
					end
				else
					local position2 = item.start + item.dir * item.speed * (now - item.t0)
					local product = item.len * math.min(1, progress * 3.5)
					item.a1.Position = position2
					item.a0.Position = position2 - item.dir * product
					local product2 = math.min(1, progress * 6) * (1 - math.max(0, (progress - 0.8) / 0.2))
					item.core.Width0, item.core.Width1 = item.w, item.w
					item.glow.Width0, item.glow.Width1 = item.w * 2.6, item.w * 2.6
					item.core.Brightness = item.b * product2 * p
					item.glow.Brightness = item.b * 0.3 * product2 * p
					if item.big then
						position = position2
						v2 = product2
					end
				end
			end
		end
		if position then
			adornee.Position = position
			imageLabel.ImageTransparency = 1 - v2 * 0.8 * p
			imageLabel2.ImageTransparency = 1 - v2 * 0.95 * p
		else
			imageLabel.ImageTransparency, imageLabel2.ImageTransparency = 1, 1
		end

		local progress = (now - lastTime) / 2.2
		local v3 = 0
		if progress >= 0 and progress < 1 then
			local xScale = 80 + 420 * (1 - (1 - progress) ^ 3)
			billboardGui2.Size = UDim2.fromScale(xScale, xScale * 0.5)
			imageLabel3.ImageTransparency = 1 - p * 0.9 * (1 - progress) ^ 1.3
			local scaledProgress = math.min(1, progress * 4)
			billboardGui3.Size = UDim2.fromScale(scaledProgress * 60 + 60, scaledProgress * 60 + 60)
			imageLabel4.ImageTransparency = 1 - p * math.max(0, 1 - progress * 3)
			v3 = (1 - progress) ^ 2
		else
			imageLabel3.ImageTransparency, imageLabel4.ImageTransparency = 1, 1
		end

		if endTime <= now then
			endTime = now + random:NextNumber(2.5, 5)
			v = 1
		end
		v = math.max(0, v - 2 / 75)
		local v4 = math.sin(v * math.pi) * 0.5
		liveEventStormLight.Brightness = p * (v4 * 0.05 + v3 * 0.12)
		liveEventStormLight.TintColor = Color3.new(1, 1, 1)
			:Lerp(fromRGB(255, 215, 180), v3 * p)
			:Lerp(fromRGB(225, 200, 255), v4 * 0.6 * p)
	end)
end

local function nebula(data, data2)
	local vector3 = Vector3.new(
		math.sin(data2.yaw) * math.cos(data2.elev),
		math.sin(data2.elev),
		-math.cos(data2.yaw) * math.cos(data2.elev)
	)
	local attachment = Instance.new("Attachment")
	attachment.Position = vector3 * data2.dist
	attachment.Parent = data.anchor
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Adornee = attachment
	billboardGui.Size = UDim2.fromScale(data2.size, data2.size * (data2.aspect or 1))
	billboardGui.LightInfluence = 0
	billboardGui.Brightness = data2.bright or 1.3
	billboardGui.MaxDistance = math.huge
	billboardGui.Parent = data.folder
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = dict[data2.tex]
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Rotation = data2.rot or 0
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = billboardGui
	table.insert(data.updates, function(p: number, p2: number)
		imageLabel.ImageTransparency = 1
			- p2 * (data2.alpha or 0.85) * (math.sin(p * 0.2 + (data2.rot or 0)) * 0.1 + 0.9)
		imageLabel.Rotation = (data2.rot or 0) + math.sin(p * 0.03 + (data2.rot or 0)) * 2
	end)
end

byCurrent.AstralStorm = {
	duration = 12,
	clockPath = { 22.6 },
	target = {
		L = {
			Brightness = 1.8,
			ExposureCompensation = 0.38,
			Ambient = fromRGB(100, 86, 150),
			OutdoorAmbient = fromRGB(160, 132, 218),
			EnvironmentDiffuseScale = 0.45,
			EnvironmentSpecularScale = 0.35,
			GeographicLatitude = -20,
			ColorShift_Top = fromRGB(180, 140, 255),
			ColorShift_Bottom = fromRGB(70, 50, 150),
		},
		A = {
			Density = 0.24,
			Offset = 0.28,
			Color = fromRGB(46, 34, 96),
			Decay = fromRGB(70, 44, 110),
			Glare = 0,
			Haze = 0.9,
		},
		S = { StarCount = 4500, MoonAngularSize = 0, SunAngularSize = 0 },
		G = { TintColor = fromRGB(230, 218, 255), Brightness = 0.03, Contrast = 0.12, Saturation = 0.16 },
		C = { Cover = 0, Density = 0, Color = fromRGB(70, 60, 110) },
	},
	music = { id = "rbxassetid://93179406084921", vol = 0.28 },
	build = function(p)
		local flag = not lowQuality()
		nebula(p, {
			tex = "NebulaB",
			yaw = -0.75,
			elev = math.rad(42),
			dist = 470,
			size = 620,
			aspect = 0.8,
			rot = -18,
			alpha = 0.9,
			bright = 1.5,
		})
		nebula(p, {
			tex = "NebulaA",
			yaw = 0.7,
			elev = math.rad(30),
			dist = 480,
			size = 560,
			aspect = 0.75,
			rot = 12,
			alpha = 0.85,
			bright = 1.4,
		})
		nebula(p, {
			tex = "NebulaB",
			yaw = 0.02,
			elev = math.rad(24),
			dist = 490,
			size = 520,
			aspect = 0.62,
			rot = 6,
			alpha = 0.9,
			bright = 1.7,
		})
		if flag then
			nebula(p, {
				tex = "NebulaA",
				yaw = 2.6,
				elev = math.rad(35),
				dist = 480,
				size = 560,
				aspect = 0.8,
				rot = 40,
				alpha = 0.8,
				bright = 1.3,
			})
			nebula(p, {
				tex = "NebulaB",
				yaw = -2.4,
				elev = math.rad(28),
				dist = 480,
				size = 520,
				aspect = 0.8,
				rot = -35,
				alpha = 0.75,
				bright = 1.3,
			})
		end

		meteorShower(p, {
			radiant = Vector3.new(-0.6, 0.62, -0.5), radius = 430,

			count = if flag then 26 else 12, gap = if flag then { 0.08, 0.25 } else { 0.18, 0.45 },
		})
		hideCloudSea(p)

		for i = 0, 7 do
			local v = i / 8 * math.pi * 2
			ribbon(p, {
				yaw0 = v - 0.62, yaw1 = v + 0.62, radius = 620, h0 = 270, h1 = 270, tilt = 0, width = 760, curve = 0, taper = 1, f1 = 0.03, f2 = 0.03,
				seed = i * 1.7, color = ColorSequence.new(fromRGB(150, 100, 240)),
				layers = { { "EclipseHorizon", 1, (i % 2 == 0 and 1 or -1) * 0.002, 0.9, 0, 1400, -4 } },
			})
		end
		motes(p, {
			rate = if flag then 7 else 3,
			size = 0.26,
			color = ColorSequence.new(fromRGB(200, 170, 255), fromRGB(140, 200, 255)),
		})
		LiveEventBeats.AstralStorm(p)
	end,
}

byCurrent.DivineAwakening = {
	duration = 16,
	clockPath = { 5.7, 9.6 },
	target = {
		L = {
			Brightness = 2,
			ExposureCompensation = 0.05,
			Ambient = fromRGB(156, 124, 80),
			OutdoorAmbient = fromRGB(214, 172, 112),
			EnvironmentDiffuseScale = 0.55,
			EnvironmentSpecularScale = 0.45,
			GeographicLatitude = 23,
			ColorShift_Top = fromRGB(255, 208, 120),
			ColorShift_Bottom = fromRGB(120, 84, 40),
		},
		A = {
			Density = 0.32,
			Offset = 0.3,
			Color = fromRGB(255, 210, 140),
			Decay = fromRGB(255, 184, 110),
			Glare = 0.4,
			Haze = 1,
		},
		S = { StarCount = 0, MoonAngularSize = 0, SunAngularSize = 0 },
		G = { TintColor = fromRGB(255, 234, 196), Brightness = 0.02, Contrast = 0.1, Saturation = 0.18 },
		C = { Cover = 0.55, Density = 0.45, Color = fromRGB(255, 228, 180) },
	},
	music = { id = "rbxassetid://9046503137", vol = 0.34 },
	build = function(data)
		local flag = not lowQuality()
		local currentCamera = Workspace.CurrentCamera

		local direction = (
			Vector3.yAxis
			- Vector3.new(-0.04328323, -0.5, 0.8649431) * Vector3.yAxis:Dot(Vector3.new(-0.04328323, -0.5, 0.8649431))
		).Unit
		local unit = Vector3.new(0.04328323, 0.5, -0.8649431):Cross(direction).Unit
		local startTime = os.clock()

		local sum = 0.3
		table.insert(data.updates, function(_: number, _: number)
			local currentLiveEventMusic2 = currentLiveEventMusic
			local clamped
			if currentLiveEventMusic2 and currentLiveEventMusic2.IsPlaying then
				clamped = math.clamp(currentLiveEventMusic2.PlaybackLoudness / 260, 0, 1)
			else
				clamped = 0.3
			end
			sum += (clamped - sum) * 0.06
		end)
		local function mul()
			return sum * 0.35 + 0.8
		end

		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(20.343119, 235, -406.52325)
		attachment.Parent = data.anchor
		local function bb(value: number, key: string, imageColor: Color3, brightness: number?)
			local billboardGui = Instance.new("BillboardGui")
			billboardGui.Brightness = brightness or 1
			billboardGui.Adornee = attachment
			billboardGui.Size = UDim2.fromScale(value, value)
			billboardGui.LightInfluence = 0
			billboardGui.MaxDistance = math.huge
			billboardGui.Parent = data.folder
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = dict[key]
			imageLabel.ImageColor3 = imageColor
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			imageLabel.Position = UDim2.fromScale(0.5, 0.5)
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.ImageTransparency = 1
			imageLabel.Parent = billboardGui
			return billboardGui, imageLabel
		end
		local billboardGui, imageLabel = bb(900, "Glow", fromRGB(255, 200, 120), 1.8)
		local billboardGui2, imageLabel2 = bb(420, "DivSun", Color3.new(1, 1, 1), 3.2)
		local billboardGui3, imageLabel3 = bb(420, "DivSun", fromRGB(255, 236, 200), 2)

		local liveEventDivineLight = Instance.new("ColorCorrectionEffect")
		liveEventDivineLight.Name = "LiveEventDivineLight"
		liveEventDivineLight.Parent = currentCamera
		data.folder.Destroying:Connect(function() liveEventDivineLight:Destroy() end)
		table.insert(data.updates, function(p: number, p2: number)
			local elapsed = os.clock() - startTime
			local smoothed = smooth(math.clamp((elapsed - 2) / 7, 0, 1))
			local v = smoothed * 0.75 + 0.25
			billboardGui2.Size = UDim2.fromScale(v * 420, v * 420)
			billboardGui.Size = UDim2.fromScale(v * 900 * (sum * 0.05 + 1), v * 900 * (sum * 0.05 + 1))
			imageLabel2.ImageTransparency = 1 - p2 * 0.9 * math.min(1, smoothed * 1.5)
			imageLabel2.Rotation = p * 1.5
			imageLabel.ImageTransparency = 1 - p2 * (sum * 0.1 + 0.28) * smoothed

			local clamped = math.clamp((elapsed - 6) / 4, 0, 1)
			billboardGui3.Size = UDim2.fromScale(clamped * 2600 + 420, clamped * 2600 + 420)
			imageLabel3.ImageTransparency = if clamped > 0 and clamped < 1 then 1 - p2 * 0.7 * (1 - clamped) ^ 2 else 1
			imageLabel3.Rotation = -p * 2
			local product = math.clamp((elapsed - 6) / 2, 0, 1) * (1 - math.clamp((elapsed - 9) / 5, 0, 1))
			liveEventDivineLight.Enabled = data.folder.Parent ~= nil
			liveEventDivineLight.Brightness = p2 * 0.14 * product
			liveEventDivineLight.TintColor = Color3.new(1, 1, 1):Lerp(fromRGB(255, 228, 180), product * p2)
		end)

		local list = {
			{ R = 150, w = 30, tiltA = 0.25, axis = direction, rate = 0.05, speed = 0.03 },
			{ R = 205, w = 24, tiltA = -0.55, axis = (direction + unit * 0.4).Unit, rate = -0.035, speed = -0.025 },
			{ R = 265, w = 18, tiltA = 1.1, axis = (direction - unit * 0.3).Unit, rate = 0.025, speed = 0.02 },
		}
		for i = 1, if flag then 3 else 2 do
			local item = list[i]

			local unit2 = (
				direction * math.cos(item.tiltA)
				+ Vector3.new(-0.04328323, -0.5, 0.8649431) * math.sin(item.tiltA)
			).Unit
			local state = {
				n = 12, C = Vector3.new(20.343119, 235, -406.52325),
				a = unit, b = unit2, a0 = unit, b0 = unit2, R = item.R, width = item.w, phase = 0,
				precess = { axis = item.axis, rate = item.rate }, mul = function()
					return mul() * smooth(math.clamp((os.clock() - startTime - 5) / 4, 0, 1))
				end,
				layers = {
					{
						tex = "DivRing",
						speed = item.speed,
						bright = 1.8,
						tiles = 1,
						color = ColorSequence.new(fromRGB(255, 200, 110)),
					},
				},
			}
			ring(data, state)
		end

		local random = Random.new(4444)
		local count = if flag then 9 else 5
		for i = 1, count do
			local attachment2 = Instance.new("Attachment")
			local attachment3 = Instance.new("Attachment")
			attachment2.Parent, attachment3.Parent = data.anchor, data.anchor
			local angle = (i - (count + 1) / 2) / count * 2.2 + 0.05 + random:NextNumber(-0.1, 0.1)
			local number = random:NextNumber(140, 380)
			attachment2.Position = Vector3.new(20.343119, 235, -406.52325) + unit * random:NextNumber(-30, 30)
			attachment3.Position = Vector3.new(math.sin(angle) * number, -45, -math.cos(angle) * number)
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment2
			beam.Attachment1 = attachment3
			beam.Texture = "rbxassetid://92117841793313"
			beam.TextureMode = Enum.TextureMode.Stretch
			beam.TextureSpeed = 0
			beam.FaceCamera = true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Segments = 10
			beam.Width0, beam.Width1 = random:NextNumber(45, 75), random:NextNumber(240, 360)
			beam.Brightness = 0
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.6),
				NumberSequenceKeypoint.new(0.3, 0.3),
				NumberSequenceKeypoint.new(1, 0.45),
			})
			beam.Parent = data.anchor
			local number2 = random:NextNumber(0, 6.28)
			local number3 = random:NextNumber(0.8, 1.15)
			table.insert(data.updates, function(a: number, b: number)
				local smoothed = smooth(math.clamp((os.clock() - startTime - 6 - i * 0.25) / 3, 0, 1))
				beam.Brightness = b * smoothed * number3 * mul() * (math.sin(a * 0.35 + number2) * 0.25 + 0.75)
			end)
		end

		local count2 = if flag then 12 else 7
		for i = 1, count2 do
			local flag2 = i <= math.ceil(count2 * 2 / 3)
			local v = if flag2
				then (i - 0.5) * 3 / math.ceil(count2 * 2 / 3) + -1.5 + random:NextNumber(-0.12, 0.12)
				else math.pi + (i - count2 * 2 / 3 - 2) * 0.7
			local angle = math.rad(random:NextNumber(17, 30))
			local number = random:NextNumber(440, 500)
			local attachment2 = Instance.new("Attachment")
			attachment2.Parent = data.anchor
			local billboardGui4 = Instance.new("BillboardGui")
			billboardGui4.Adornee = attachment2
			local xScale = random:NextNumber(360, 520)
			billboardGui4.Size = UDim2.fromScale(xScale, xScale * 0.5)
			billboardGui4.LightInfluence = 0
			billboardGui4.Brightness = 1.15
			billboardGui4.MaxDistance = math.huge
			billboardGui4.Parent = data.folder
			local imageLabel4 = Instance.new("ImageLabel")
			imageLabel4.BackgroundTransparency = 1
			imageLabel4.Image = "rbxassetid://91503902948844"
			imageLabel4.Size = UDim2.fromScale(1, 1)
			imageLabel4.ImageTransparency = 1

			local cos = math.cos(v - 0.05)
			imageLabel4.ImageColor3 = Color3.new(1, 1, 1):Lerp(fromRGB(255, 226, 170), math.max(0, cos) * 0.7)
			imageLabel4.Parent = billboardGui4
			local number2 = random:NextNumber(-0.004, 0.004)
			table.insert(data.updates, function(a: number, b: number)
				local angle2 = v + number2 * a
				attachment2.Position = Vector3.new(
					math.sin(angle2) * math.cos(angle),
					math.sin(angle),
					-math.cos(angle2) * math.cos(angle)
				)
					* number
				imageLabel4.ImageTransparency = 1
					- b * 0.95 * smooth(math.clamp((os.clock() - startTime - 3) / 6, 0, 1))
			end)
		end

		local len = #data.anchor:GetChildren()
		for i = 0, 7 do
			local v = i / 8 * math.pi * 2
			ribbon(data, {
				yaw0 = v - 0.62, yaw1 = v + 0.62, radius = 620, h0 = 300, h1 = 300, tilt = 0, width = 900, curve = 0, taper = 1, f1 = 0.03, f2 = 0.03,
				seed = i * 1.3, color = ColorSequence.new(fromRGB(255, 226, 172)),
				layers = { { "EclipseHorizon", 1, 0, 1, 0.05, 1400, -5 } },
			})
		end
		for i, beam in ipairs(data.anchor:GetChildren()) do
			if i > len and beam:IsA("Beam") then beam.LightEmission = 0 end
		end

		motes(data, {
			rate = if flag then 10 else 4,
			size = 0.3,
			color = ColorSequence.new(fromRGB(255, 236, 170), fromRGB(255, 200, 110)),
		})
		LiveEventBeats.DivineAwakening(data, {
			C = Vector3.new(20.343119, 235, -406.52325),
			dir = Vector3.new(0.04328323, 0.5, -0.8649431),
		})
	end,
}

local r2Light = {
	CelestialNight = {
		L = {
			Brightness = 2.7,
			ExposureCompensation = 0.98,
			Ambient = fromRGB(112, 158, 168),
			OutdoorAmbient = fromRGB(150, 208, 210),
		},
		G = { Contrast = 0.06, Brightness = 0.03 },
	},
	SolarEclipse = {
		L = {
			Brightness = 3,
			ExposureCompensation = 1.15,
			Ambient = fromRGB(172, 138, 124),
			OutdoorAmbient = fromRGB(232, 188, 152),
		},
		G = { Contrast = 0.1, Brightness = 0.02 },
	},
	AstralStorm = {
		L = {
			Brightness = 2.7,
			ExposureCompensation = 0.98,
			Ambient = fromRGB(146, 130, 196),
			OutdoorAmbient = fromRGB(200, 178, 246),
		},
		G = { Contrast = 0.06 },
	},
	DivineAwakening = {
		L = {
			Brightness = 2.8,
			ExposureCompensation = 0.52,
			Ambient = fromRGB(180, 150, 110),
			OutdoorAmbient = fromRGB(234, 198, 140),
		},
	},
}
LiveEventVisuals.R2Light = r2Light

local byCurrent2 = {
	SolarEclipse = {
		L = {
			Brightness = 2,
			ExposureCompensation = 0.5,
			Ambient = fromRGB(118, 92, 72),
			OutdoorAmbient = fromRGB(180, 138, 96),
		},
		G = { Contrast = 0.14 },
	},
}
local function forRealm(current: string, items)
	local v = if isCorruption then r2Light[current] else byCurrent2[current]
	if not v then return items end
	local result = {}
	for k, item in pairs(items) do
		result[k] = if type(item) == "table" then table.clone(item) else item
	end
	for k, v2 in pairs(v) do
		result[k] = result[k] or {}
		for k2, v3 in pairs(v2) do
			result[k][k2] = v3
		end
	end
	return result
end

local blizzard = {
	Spawn = { x0 = -116, x1 = 119, z0 = 4, z1 = 125, fade = 8 },

	Full = {
		{
			box = 36,
			h = 26,
			up = 4,
			fwd = 27,
			rate = 34,
			s0 = 0.2,
			s1 = 0.32,
			tex = "rbxassetid://91103015693999",
			speed = NumberRange.new(11, 17),
			life = NumberRange.new(1.4, 2),
			tr = 0.06,
			drag = 1,
			acc = -9,
		},
		{
			box = 50,
			h = 28,
			up = 5,
			fwd = 32,
			rate = 135,
			s0 = 0.1,
			s1 = 0.17,
			speed = NumberRange.new(13, 20),
			life = NumberRange.new(1.2, 1.8),
			tr = 0.14,
			drag = 1.2,
			acc = -11,
			gusty = true,
		},
		{
			box = 100,
			h = 40,
			up = 12,
			fwd = 52,
			rate = 40,
			s0 = 0.2,
			s1 = 0.3,
			speed = NumberRange.new(9, 14),
			life = NumberRange.new(2.2, 3),
			tr = 0.16,
			drag = 0.9,
			acc = -8,
		},
		{
			box = 46,
			h = 24,
			up = 8,
			fwd = 24,
			rate = 42,
			s0 = 0.5,
			s1 = 0.56,
			speed = NumberRange.new(76, 92),
			life = NumberRange.new(0.32, 0.46),
			tr = 0.55,
			sleet = true,
		},
	},
	Flight = {
		{
			box = 32,
			h = 16,
			up = 4,
			fwd = 22,
			rate = 11,
			s0 = 0.16,
			s1 = 0.26,
			speed = NumberRange.new(11, 17),
			life = NumberRange.new(1, 1.4),
			tr = 0.14,
			drag = 1,
			acc = -9,
		},
		{
			box = 32,
			h = 14,
			up = 6,
			fwd = 22,
			rate = 7,
			s0 = 0.6,
			s1 = 0.7,
			speed = NumberRange.new(70, 84),
			life = NumberRange.new(0.3, 0.4),
			tr = 0.42,
			sleet = true,
		},
	},
	Cine = {
		{
			box = 38,
			h = 18,
			up = 6,
			fwd = 32,
			rate = 7,
			s0 = 0.16,
			s1 = 0.26,
			speed = NumberRange.new(11, 17),
			life = NumberRange.new(1.1, 1.5),
			tr = 0.18,
			drag = 1,
			acc = -9,
		},
		{
			box = 38,
			h = 14,
			up = 8,
			fwd = 32,
			rate = 3,
			s0 = 0.6,
			s1 = 0.7,
			speed = NumberRange.new(70, 84),
			life = NumberRange.new(0.3, 0.4),
			tr = 0.5,
			sleet = true,
		},
	},
	SuppressCine = { Secret = true, Divine = true, Cosmic = true },
	Wind = {
		base = Vector3.new(13, 0, 6.2),
		gust = Vector3.new(30, 0, 14),
		every = { 6, 10 },
		rise = 0.8,
		hold = 1.8,
		fall = 2,
	},
	DriftGrow = { time = 3.2, stagger = 2.4 }, DriftShrink = { time = 2.8, stagger = 1.2 },
}
LiveEventVisuals.Blizzard = blizzard
local function blizzEmitter(parent, data)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = data.tex or "rbxassetid://85830550770289"
	particleEmitter.Shape = Enum.ParticleEmitterShape.Box
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	particleEmitter.EmissionDirection = Enum.NormalId.Bottom
	particleEmitter.Speed = data.speed
	particleEmitter.Lifetime = data.life
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.Color = ColorSequence.new(fromRGB(255, 255, 255), fromRGB(226, 236, 248))
	particleEmitter.LightInfluence = 0.75
	particleEmitter.Rate = 0
	if data.sleet then
		particleEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel
		particleEmitter.Texture = "rbxassetid://85586989513148"
		particleEmitter.Squash = NumberSequence.new(-1.3)
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, data.s0),
			NumberSequenceKeypoint.new(1, data.s1 or data.s0),
		})
		particleEmitter.SpreadAngle = Vector2.new(6, 6)
		particleEmitter.Rotation = NumberRange.new(0, 0)
		particleEmitter.RotSpeed = NumberRange.new(0, 0)
		particleEmitter.Drag = 0
		particleEmitter.LightEmission = 0.05
		particleEmitter.Color = ColorSequence.new(fromRGB(232, 238, 246), fromRGB(200, 212, 226))
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, data.tr),
			NumberSequenceKeypoint.new(0.85, data.tr),
			NumberSequenceKeypoint.new(1, 1),
		})
	else
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, data.s0),
			NumberSequenceKeypoint.new(0.5, data.s1, (data.s1 - data.s0) * 0.5),
			NumberSequenceKeypoint.new(1, data.s0),
		})
		particleEmitter.SpreadAngle = Vector2.new(30, 30)
		particleEmitter.Acceleration = Vector3.new(0, data.acc or -1.6, 0)
		particleEmitter.Drag = data.drag or 0.8
		particleEmitter.WindAffectsDrag = true
		particleEmitter.RotSpeed = NumberRange.new(-110, 110)
		particleEmitter.LightEmission = 0.3
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.12, data.tr),
			NumberSequenceKeypoint.new(0.85, data.tr + 0.08),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	particleEmitter.Parent = parent
	return particleEmitter
end
task.spawn(function()
	local decal = Instance.new("Decal")
	local decal2 = Instance.new("Decal")
	decal.Texture, decal2.Texture = "rbxassetid://85830550770289", "rbxassetid://85586989513148"
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ decal, decal2 }) end)
end)
local function blizzLayers(parent, list)
	local result = {}
	for _, item in ipairs(list) do
		local blizzardLayer = Instance.new("Part")
		blizzardLayer.Name = "BlizzardLayer"
		blizzardLayer.Anchored = true
		blizzardLayer.CanCollide = false
		blizzardLayer.CanQuery = false
		blizzardLayer.CanTouch = false
		blizzardLayer.CastShadow = false
		blizzardLayer.Transparency = 1
		blizzardLayer.Size = Vector3.new(item.box, item.h or 1, item.box)
		blizzardLayer.Parent = parent
		table.insert(result, { L = item, part = blizzardLayer, e = blizzEmitter(blizzardLayer, item) })
	end
	return result
end

local function spawnPresence(): number
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return 0 end
	local spawn = blizzard.Spawn
	local position = humanoidRootPart.Position
	local clamped = math.max(spawn.x0 - position.X, 0, position.X - spawn.x1)
	local clamped2 = math.max(spawn.z0 - position.Z, 0, position.Z - spawn.z1)
	if position.Y > 70 then return 0 end
	return math.clamp(1 - math.max(clamped, clamped2) / spawn.fade, 0, 1)
end
local function cineSuppressed(): boolean
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("HatchCine"))
	end)
	if not success or not result then return false end
	local playingRarity = result.PlayingRarity
	return type(playingRarity) == "string" and blizzard.SuppressCine[playingRarity] == true
end
local state = { folder = nil, list = {}, tweens = {} }
local TweenService = game:GetService("TweenService")
local function driftsIn()
	local blizzardSnow = game:GetService("ReplicatedStorage"):FindFirstChild("BlizzardSnow")
	local drifts = blizzardSnow and blizzardSnow:FindFirstChild("Drifts")
	if not drifts or state.folder then return end
	local blizzardDrifts = Instance.new("Folder")
	blizzardDrifts.Name = "BlizzardDrifts"
	blizzardDrifts.Parent = Workspace
	state.folder = blizzardDrifts
	local random = Random.new()
	for _, part in ipairs(drifts:GetChildren()) do
		if part:IsA("BasePart") then
			local clone = part:Clone()
			local size, cframe = clone.Size, clone.CFrame
			local base = cframe.Position - Vector3.yAxis * (size.Y / 2)
			local vector3 = Vector3.new(size.X * 0.35, 0.05, size.Z * 0.35)
			clone.Size = vector3
			clone.CFrame = CFrame.new(base + Vector3.new(0, 0.025, 0)) * cframe.Rotation
			clone.Parent = blizzardDrifts
			table.insert(state.list, { p = clone, size = size, cf = cframe, base = base })
			local tween = TweenService:Create(
				clone,
				TweenInfo.new(
					blizzard.DriftGrow.time, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false,
					random:NextNumber(0, blizzard.DriftGrow.stagger)
				),
				{ Size = size, CFrame = cframe }
			)
			tween:Play()
			table.insert(state.tweens, tween)
		end
	end
end
local function driftsOut()
	local folder = state.folder
	if not folder then return end
	state.folder = nil
	for _, tween in ipairs(state.tweens) do
		tween:Cancel()
	end
	table.clear(state.tweens)
	local random = Random.new()
	local maxDelayTime = 0
	for _, item in ipairs(state.list) do
		if item.p.Parent then
			local delayTime = random:NextNumber(0, blizzard.DriftShrink.stagger)
			maxDelayTime = math.max(maxDelayTime, delayTime)
			TweenService:Create(
				item.p,
				TweenInfo.new(
					blizzard.DriftShrink.time, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, delayTime
				),
				{
					Size = Vector3.new(item.size.X * 0.3, 0.05, item.size.Z * 0.3),
					CFrame = CFrame.new(item.base + Vector3.new(0, 0.025, 0)) * item.cf.Rotation,
					Transparency = 0.6,
				}
			):Play()
		end
	end
	table.clear(state.list)
	task.delay(blizzard.DriftShrink.time + maxDelayTime + 0.2, function() folder:Destroy() end)
end
function LiveEventVisuals.DriftState()
	return { live = state.folder ~= nil and #state.folder:GetChildren() or 0 }
end

byCurrent.LuckySnowfall = {
	duration = 5,
	clockPath = if isCorruption then nil else { 17.15 },

	targetFn = function(options)
		local l = options.L or {}
		local g = options.G or {}
		if isCorruption then
			return {
				L = {
					Brightness = (l.Brightness or 2) * 0.85,
					ExposureCompensation = (l.ExposureCompensation or 0) + 0.04,
					EnvironmentSpecularScale = 0,
				},
				A = {
					Density = 0.24,
					Haze = 0.9,
					Glare = 0,
					Offset = 0.05,
					Color = fromRGB(120, 150, 236),
					Decay = fromRGB(120, 70, 190),
				},
				C = { Cover = 0.42, Density = 0.3, Color = fromRGB(170, 190, 255) },
				R = { Intensity = 0 },
			}
		end

		return {
			L = {
				Brightness = (l.Brightness or 2) * 0.78, ExposureCompensation = (l.ExposureCompensation or 0) + 0.12, Ambient = fromRGB(150, 150, 184),
				OutdoorAmbient = fromRGB(190, 188, 222), EnvironmentSpecularScale = 0,
				ShadowSoftness = math.min(1, (l.ShadowSoftness or 0.5) + 0.35),
			},
			A = {
				Density = 0.31,
				Offset = 0.05,
				Haze = 2,
				Glare = 0.5,
				Color = fromRGB(206, 216, 255),
				Decay = fromRGB(255, 152, 205),
			},
			G = {
				Saturation = g.Saturation or 0,
				Contrast = (g.Contrast or 0) - 0.02,
				TintColor = fromRGB(244, 245, 255),
			},
			C = { Cover = 0.58, Density = 0.36, Color = fromRGB(255, 230, 247) },
			R = { Intensity = 0 },
		}
	end,

	music = { id = "rbxassetid://1838667168", vol = 0.2, speed = 0.82, fade = 3 },
	busyOk = true,
	build = function(state)
		local flag = not lowQuality()
		local v = if flag then 1 else 0.45
		local result = blizzLayers(state.folder, blizzard.Full)
		local result2 = blizzLayers(state.folder, blizzard.Flight)
		local result3 = blizzLayers(state.folder, blizzard.Cine)

		local v2 = { full = 0, flight = 0, cine = 0 }
		local globalWind = Workspace.GlobalWind
		local v3 = os.clock() + 6
		local lastTime = -100
		driftsIn()
		state.skyFade = if isCorruption then 0.2 else 0.6

		local list
		if isCorruption then
			list = {
				{
					-1,
					1,
					560,
					350,
					392,
					0.7,
					380,
					150,
					"BandB",
					"BandA",
					1.75,
					0.03,
					fromRGB(150, 230, 255),
					fromRGB(196, 150, 255),
				},
				{
					-0.75,
					0.6,
					780,
					262,
					292,
					0.2,
					350,
					130,
					"BandC",
					"BandB",
					1.6,
					-0.025,
					fromRGB(110, 214, 255),
					fromRGB(140, 150, 255),
				},
				{
					2.5,
					3.8,
					660,
					310,
					340,
					0.3,
					350,
					140,
					"BandB",
					"BandC",
					1.5,
					-0.028,
					fromRGB(190, 150, 255),
					fromRGB(120, 226, 255),
				},
			}
		else
			list = {
				{
					-1,
					1,
					560,
					330,
					370,
					0.7,
					360,
					150,
					"BandB",
					"BandA",
					1.25,
					0.03,
					fromRGB(200, 236, 255),
					fromRGB(255, 200, 240),
				},
			}
		end
		for i, item in ipairs(list) do
			if flag or i <= (if isCorruption then 2 else 0) then
				local layers = { { item[9], 1, item[12], item[11], 0, 900, 0 } }
				if flag then
					table.insert(layers, { item[10], 0.85, -item[12] * 0.6, item[11] * 0.4, 0.2, 680, -1 })
				end
				ribbon(state, {
					yaw0 = item[1],
					yaw1 = item[2],
					radius = item[3],
					h0 = item[4],
					h1 = item[5],
					tilt = item[6],
					width = item[7],
					curve = item[8],
					taper = 0.95,
					f1 = 0.04,
					f2 = 0.035,
					seed = i * 2.1,
					layers = layers,
					color = ColorSequence.new(item[13], item[14]),
				})
			end
		end
		local sum = 0
		local mist = LiveEventBeats.Mist(state)
		local base = blizzard.Wind.base
		local currentAlpha = 0
		local function place(list, p: number, position: Vector3, unit: Vector3, flag: boolean)
			local vector3 = Vector3.new(base.X, 0, base.Z)
			local v4 = if vector3.Magnitude > 0.01 then -vector3.Unit else Vector3.zero
			local cross = if vector3.Magnitude > 0.01 then vector3.Unit:Cross(Vector3.yAxis) else Vector3.xAxis
			local cframe = CFrame.fromAxisAngle(cross, math.rad(currentAlpha * 6 + 8))
			for _, item in ipairs(list) do
				local l = item.L

				local position2 = position + Vector3.new(0, l.up, 0) + unit * l.fwd + v4 * (l.box * 0.22)
				if flag then
					local spawn = blizzard.Spawn
					local halfBox = l.box / 2
					local x
					if spawn.x1 - spawn.x0 > l.box then
						x = math.clamp(position2.X, spawn.x0 + halfBox, spawn.x1 - halfBox)
					else
						x = (spawn.x0 + spawn.x1) / 2
					end
					local z
					if spawn.z1 - spawn.z0 > l.box then
						z = math.clamp(position2.Z, spawn.z0 + halfBox, spawn.z1 - halfBox)
					else
						z = (spawn.z0 + spawn.z1) / 2
					end
					position2 = Vector3.new(x, position2.Y, z)
				end
				if l.sleet then
					item.part.CFrame = CFrame.new(position2) * cframe
				else
					item.part.CFrame = CFrame.new(position2)
				end

				local cinemaWeather = tonumber(game:GetService("Players").LocalPlayer:GetAttribute("CinemaWeather"))
					or 1
				item.e.Rate = l.rate
					* v
					* p
					* LiveEventVisuals.SnowScale
					* cinemaWeather
					* (if l.gusty then currentAlpha * 0.4 + 1 else 1)
			end
		end
		function state.weatherStep(p: number, kind: string, p2: number)
			local currentCamera = Workspace.CurrentCamera
			if not currentCamera then return end
			if #state.updates > 0 then
				sum += ((kind == "spawn" and 1 or 0) - sum) * (1 - math.exp(-p * (kind == "spawn" and 1.2 or 7)))
				for _, update in ipairs(state.updates) do
					update(os.clock(), p2 * sum)
				end
			end

			local v = {
				full = if kind == "spawn" then spawnPresence() else 0, flight = if kind == "flight" then 1 else 0,
				cine = if kind == "cine" and not cineSuppressed() then 1 else 0,
			}
			local remaining = 1 - math.exp(-p * 2.2)
			for k, v4 in pairs(v) do
				v2[k] += (v4 - v2[k]) * remaining
			end
			local lookVector = currentCamera.CFrame.LookVector
			local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
			local unit = if vector3.Magnitude > 0.01 then vector3.Unit else Vector3.zero
			local position = currentCamera.CFrame.Position

			local now = os.clock()
			if v3 <= now then
				lastTime = now
				v3 = now + blizzard.Wind.every[1] + math.random() * (blizzard.Wind.every[2] - blizzard.Wind.every[1])
			end

			if mist then
				mist.part.CFrame = CFrame.new(
					math.clamp(position.X + unit.X * 34, -60, 60),
					9.6,
					math.clamp(position.Z + unit.Z * 34, 40, 96)
				)
				mist.e.Rate = mist.rate * v2.full * p2 * (currentAlpha * 1.2 + 1) * LiveEventVisuals.SnowScale
			end
			local wind = blizzard.Wind
			local elapsed = now - lastTime
			local alpha
			if elapsed < wind.rise then
				alpha = smooth(elapsed / wind.rise)
			elseif elapsed < wind.rise + wind.hold then
				alpha = 1
			elseif elapsed < wind.rise + wind.hold + wind.fall then
				alpha = 1 - smooth((elapsed - wind.rise - wind.hold) / wind.fall)
			else
				alpha = 0
			end
			local sum2 = wind.base:Lerp(wind.gust, alpha)
				+ Vector3.new(math.sin(now * 0.37) * 2.6 + math.sin(now * 1.3) * 1.1, 0, math.sin(now * 0.23 + 1) * 1.8)
			base = sum2
			currentAlpha = alpha
			Workspace.GlobalWind = sum2:Lerp(globalWind, 1 - p2)
			place(result, v2.full * p2, position, unit, true)
			place(result2, v2.flight * p2, position, unit, false)
			place(result3, v2.cine * p2, position, unit, false)
			for _, list in ipairs({ result, result2, result3 }) do
				for _, item in ipairs(list) do
					if item.L.sleet then item.e.Acceleration = Vector3.zero end
				end
			end
		end
		function state.onEnd()
			driftsOut()
		end
		function state.restoreWind()
			Workspace.GlobalWind = globalWind
		end
	end,
}

LiveEventVisuals.SnowScale = 1
local sum = 1 / 60

local state2 = {
	on = false,
	orig = {},
	list = {},
	queue = {},
	restoreQ = {},
	conns = {},
	culled = {},
	fx = {},
	wind0 = nil,
}
local index = 1
local result2 = fromRGB(222, 236, 250)

local childNames = {}
local function inEgg(p): boolean
	local parent = p.Parent
	while parent and parent ~= Workspace do
		if string.find(string.lower(parent.Name), "egg", 1, true) then return true end
		parent = parent.Parent
	end
	return false
end
local function frostable(part): boolean
	if not part:IsA("BasePart") then return false end
	local material = part.Material
	if material == Enum.Material.Neon or material == Enum.Material.Glass or material == Enum.Material.ForceField then
		return false
	end
	local hue, saturation, value = part.Color:ToHSV()
	if not (hue > 0.17 and hue < 0.47 and saturation > 0.25 and value > 0.2) then return false end
	return not inEgg(part)
end
local function winterItem(instance)
	if instance:IsA("BasePart") then
		if state2.orig[instance] == nil and frostable(instance) then
			state2.orig[instance] = instance.Color
			table.insert(state2.list, instance)
			instance.Color = instance.Color:Lerp(result2, 0.7)
		end
	elseif (instance:IsA("ParticleEmitter") or instance:IsA("Light")) and not inEgg(instance) then
		table.insert(state2.fx, instance)
	end
end
local function winterStart()
	if state2.on then return end
	state2.on = true

	for _, colors in ipairs(state2.restoreQ) do
		if colors[1].Parent then colors[1].Color = colors[2] end
	end
	table.clear(state2.restoreQ)
	for _, childName in ipairs(childNames) do
		local child = Workspace:FindFirstChild(childName)
		if child then
			table.insert(state2.queue, child)
			table.insert(state2.conns, child.DescendantAdded:Connect(function(descendant)
				if state2.on then table.insert(state2.queue, descendant) end
			end))
		end
	end
end
local function winterStop()
	if not state2.on then return end
	state2.on = false
	for _, conn in ipairs(state2.conns) do
		conn:Disconnect()
	end
	table.clear(state2.conns)
	table.clear(state2.queue)
	for k, v in pairs(state2.orig) do
		table.insert(state2.restoreQ, { k, v })
	end
	table.clear(state2.orig)
	table.clear(state2.list)
	index = 1
	for k in pairs(state2.culled) do
		pcall(function() k.Enabled = true end)
	end
	table.clear(state2.culled)
	table.clear(state2.fx)
	if state2.wind0 then
		Workspace.GlobalWind = state2.wind0
		state2.wind0 = nil
	end
end
function LiveEventVisuals.WinterState()
	local frosted = 0
	for _ in pairs(state2.orig) do
		frosted += 1
	end
	local culled = 0
	for _ in pairs(state2.culled) do
		culled += 1
	end
	return { on = state2.on, frosted = frosted, culled = culled, queued = #state2.queue, restoring = #state2.restoreQ }
end
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	local startTime = os.clock()

	while #state2.restoreQ > 0 and os.clock() - startTime < 0.003 do
		local colors = table.remove(state2.restoreQ)
		local color = colors[1]
		if color.Parent then color.Color = colors[2] end
	end
	if not state2.on then return end

	while #state2.queue > 0 and os.clock() - startTime < 0.0015 do
		local instance = table.remove(state2.queue)
		if instance.Parent then
			if instance:IsA("BasePart") or instance:IsA("ParticleEmitter") or instance:IsA("Light") then
				winterItem(instance)
			end
			for _, child in ipairs(instance:GetChildren()) do
				table.insert(state2.queue, child)
			end
		end
	end

	elapsed += dt
	if elapsed >= 0.5 then
		elapsed = 0

		local list = state2.list
		for _ = 1, 300 do
			if #list == 0 then
				break
			end
			if index > #list then index = 1 end
			local item = list[index]
			if item.Parent == nil then
				state2.orig[item] = nil
				list[index] = list[#list]
				list[#list] = nil
			else
				index += 1
			end
		end
		local currentCamera = Workspace.CurrentCamera
		if currentCamera then
			local position = currentCamera.CFrame.Position
			local isThrowing = LocalPlayer:GetAttribute("IsThrowing") == true
			local i = 1
			while i <= #state2.fx do
				local entry = state2.fx[i]
				if not entry.Parent then
					table.remove(state2.fx, i)
				else
					local parent = entry.Parent
					local position2
					if parent:IsA("BasePart") then
						position2 = parent.Position
					elseif parent:IsA("Attachment") then
						position2 = parent.WorldPosition
					end
					if position2 then
						local flag = not isThrowing and (position2 - position).Magnitude > 650
						if flag and entry.Enabled then
							entry.Enabled = false
							state2.culled[entry] = true
						elseif not flag and state2.culled[entry] then
							entry.Enabled = true
							state2.culled[entry] = nil
						end
					end
					i += 1
				end
			end
		end
	end
end)
local v2
local bag
local result3, v3
local clampedDuration = 0
local now = 0
local clockTime = 0
local list
local flag = false
local sum2 = 0
local renderStepped = false

local v4 = false
local v5, v6
local function encounter(): boolean
	if
		LocalPlayer:GetAttribute("InEncounter")
		or LocalPlayer:GetAttribute("EncounterFirst")
		or LocalPlayer:GetAttribute("CrossingArrival") == "first"
	then
		return true
	end
	return false
end

local function busy()
	return LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
		or result ~= nil and result.IsActive()
end

local function valuesAt(clampedProgress: number)
	local result = {}
	for k, v in pairs(v3) do
		if k ~= "clock" and result3[k] then
			result[k] = {}
			for k2, v7 in pairs(v) do
				local entry = result3[k][k2]
				if entry ~= nil then
					result[k][k2] = lerp(entry, v7, smooth(clampedProgress))
				end
			end
		end
	end

	if list then
		local list2 = { clockTime }
		for _, item in ipairs(list) do
			local item2 = list2[#list2]
			local v = item
			while v < item2 - 8 do
				v += 24
			end
			table.insert(list2, v)
		end
		local max = #list2 - 1
		local product = smooth(clampedProgress) * max
		local clamped = math.clamp(math.floor(product) + 1, 1, max)
		result.clock = lerp(list2[clamped], list2[clamped + 1], product - (clamped - 1))
	end
	return result
end

local function startBlend(p, duration: number, p2)
	result3 = capture()
	v3 = p
	v5 = p
	v6 = p2
	clockTime = Lighting.ClockTime
	list = p2
	clampedDuration = math.max(0.1, duration)
	now = os.clock()
end

LiveEventVisuals.MusicKey = nil
function LiveEventVisuals.SetPhase(current: string?, phase)
	local music = phase and phase.music
	if current == LiveEventVisuals.Current then
		local v = current and byCurrent[current]
		local v7 = music or v and v.music
		local id = v7 and v7.id
		if current and id ~= LiveEventVisuals.MusicKey then
			LiveEventVisuals.MusicKey = id
			musicTo(id, v7 and v7.vol, v7 and v7.speed, v7 and v7.fade)
		end
		return
	end
	LiveEventVisuals.Current = current

	if current == "LuckySnowfall" and not encounter() then
		winterStart()
	else
		winterStop()
	end

	if bag and bag.onEnd then
		local onEnd = bag.onEnd
		bag.onEnd = nil
		pcall(onEnd)
	end
	local v = current and byCurrent[current]
	if not v then
		if v2 then
			flag = true
			startBlend(v2, 5, { v2.clock })
		end
		musicTo()
		LiveEventVisuals.MusicKey = nil
		return
	end
	v2 = v2 or (if busy() and LiveEventVisuals.Idle then LiveEventVisuals.Idle else capture())
	flag = false
	if bag then
		local currentBag = bag
		task.delay(3, function() currentBag.destroy() end)
		bag = nil
	end
	bag = newBag()
	bag.busyOk = v.busyOk
	sum2 = 0
	v.build(bag)

	local items = if v.targetFn then v.targetFn(v2) else v.target
	startBlend(forRealm(current, items), v.duration or 8, v.clockPath)
	local v7 = music or v.music
	LiveEventVisuals.MusicKey = v7 and v7.id
	if v7 then
		musicTo(v7.id, v7.vol, v7.speed, v7.fade)
		return
	end
	musicTo()
end

local function step(flag2: boolean)
	v4 = flag2
	if flag2 then
		winterStop()
		if v2 then write(v2) end
		if bag and bag.restoreWind then pcall(bag.restoreWind) end
		return
	end
	if LiveEventVisuals.Current == "LuckySnowfall" then winterStart() end
	if bag and not flag then
		bag.show(true)
		sum2 = 0
	end
	if state.folder then state.folder.Parent = Workspace end
	if currentLiveEventMusic and currentLiveEventMusic.IsLoaded and not currentLiveEventMusic.IsPlaying then
		currentLiveEventMusic:Resume()
	end
	if v5 and (v3 or bag) then
		startBlend(v5, 4, if v6 then { v6[#v6] } else nil)
	end
end
RunService.RenderStepped:Connect(function(dt)
	local encounter2 = encounter()
	if encounter2 ~= v4 then step(encounter2) end

	if
		not v2
		and not v3
		and not bag
		and not encounter2
		and not busy()
		and os.clock() - (LiveEventVisuals.IdleAt or 0) > 1
	then
		LiveEventVisuals.IdleAt = os.clock()
		LiveEventVisuals.Idle = capture()
	end
	local v = if bag and not encounter2 and not busy() then math.floor(bag.skyFade * sum2 * 50 + 0.5) / 50 else 0
	if LiveEventVisuals.SkyFadeNow ~= v then
		LiveEventVisuals.SkyFadeNow = v
		Workspace:SetAttribute("EventSkyFade", v)
	end

	if encounter2 then
		if bag then bag.show(false) end
		if state.folder then state.folder.Parent = nil end
		if currentLiveEventMusic and currentLiveEventMusic.IsPlaying then
			currentLiveEventMusic:Pause()
		end
		return
	end
	if not v3 and not bag then return end
	local busy2 = busy()
	if bag and bag.weatherStep then
		local v7 = if flag then 0 else 1
		sum2 += (v7 - sum2) * (1 - math.exp(-dt * 0.6))

		local text = not busy2 and "spawn" or LocalPlayer:GetAttribute("IsThrowing") == true and "flight" or "none"
		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("HatchCine"))
		end)
		if success and result and result.IsPlaying and result.IsPlaying() then text = "cine" end
		pcall(bag.weatherStep, dt, text, sum2)
	end
	if busy2 then
		renderStepped = true
		if bag and not bag.busyOk then bag.show(false) end
		return
	end
	if renderStepped then
		renderStepped = false
		if bag then bag.show(true) end

		now -= 0
	end

	if v3 then
		local progress = (os.clock() - now) / clampedDuration
		write(valuesAt(math.min(progress, 1)))
		if progress >= 1 then
			v3 = nil
			if flag then
				flag = false
				v2 = nil
				if bag then
					bag.destroy()
					bag = nil
				end
			end
		end
	end

	if bag then
		sum += (math.min(dt, 0.2) - sum) * 0.05
		if sum > 1 / 30 then
			LiveEventVisuals.SnowScale = math.max(0.6, LiveEventVisuals.SnowScale - dt * 0.25)
		elseif sum < 0.025 then
			LiveEventVisuals.SnowScale = math.min(1, LiveEventVisuals.SnowScale + dt * 0.1)
		end
		local currentCamera = Workspace.CurrentCamera
		local v7 = if flag then 0 else 1

		if not bag.weatherStep then sum2 += (v7 - sum2) * (1 - math.exp(-dt * 0.6)) end
		bag.anchor.CFrame = CFrame.new(currentCamera.CFrame.Position)
		if bag.motes then bag.motes.CFrame = CFrame.new(currentCamera.CFrame.Position) end
		local now2 = os.clock()
		if not bag.weatherStep then
			for _, update in ipairs(bag.updates) do
				update(now2, sum2)
			end
		end
	end
end)

return LiveEventVisuals