local RunService = game:GetService("RunService")

local DivineCineConfig = {}

DivineCineConfig.StandIn = {
	Id = "StandIn", Driver = "StandIn", Ready = false, StandIn = true,

	Dimensions = { Length = 66, Girth = 5.2 },
	Emergence = {
		Start = 0.15, Duration = 4.1, Turns = 1.25, CoilRadius = { 3, 9.5 }, CoilHeight = 26, HeadAngle = 1.047,
		HeadOut = { 0.5, 11.5, 28.5, 0.95, 14.5, 30.5, 1.3, 18, 31.5 },
	},
	Ascension = { WaveAmp = { 0.25, 1.6 }, WaveLength = 22, WaveSpeed = 0.35, Bob = 0.6 },
	Ride = { At = 11, Offset = CFrame.new(), Crouch = 0.8, CrouchTall = 0.3, FootSpread = 0.95, FootStagger = 0.45 },
	Spear = { LowTip = Vector3.new(0.45, -0.3, -1), RaiseTip = Vector3.new(0.06, 1, -0.14) },
	RevealCam = {
		FrontDist = 22,
		FrontDrop = 4.5,
		PushDist = 15.5,
		OrbitYaw = 2.05,
		OrbitDist = 18,
		OrbitRise = 5.5,
		Pullback = 1.55,
	},
	Hero = { Yaw = 1.75, Pitch = 0.14, Fov = 56, MinDist = 26, MaxDist = 58, Margin = 0.9, Focus = 0.4 },
	Roar = { id = 9113980319, vol = 0.7, speed = 0.82, skip = 0 },
	Signature = "GoldCurrents",
}

DivineCineConfig.Creatures = {}

DivineCineConfig.Creatures.Abyss_6 = {
	Id = "Abyss_6", Driver = "Spine", Ready = true, Model = "Abyss_6", Scale = 0.5,

	Rig = require(script:WaitForChild("OceanSovereignRig")),
	Dimensions = { Length = 84.5, Girth = 5 },
	Emergence = {
		Start = 0.15, Duration = 4.1, Turns = 1.25, CoilRadius = { 5.4, 10 }, CoilHeight = 26, HeadAngle = 1.047,
		HeadOut = { 0.5, 11.5, 28.5, 0.95, 14.5, 30.5, 1.3, 18, 31.5 }, Below = { -9, -5 },
	},
	Ascension = {
		WaveAmp = { 0.2, 1.4 },
		WaveLength = 26,
		WaveSpeed = 0.35,
		Bob = 0.6,
		Bank = 0.6,
		BankFrom = { 16, 32 },
	},
	Head = { JawRest = 12, JawOpen = 14, LookMax = 0.5 },
	Eyes = {
		Parts = { "AbyssOceanSovereign_Eyes", "AbyssOceanSovereign_GW" },
		Glow = { "EyeGlow_L", "EyeGlow_R" },
		Light = "EyeGlow_Light",
	},
	Ride = {
		Attachment = "RideAttachment", Grip = "RideGrip", Offset = CFrame.new(), Crouch = 0.8, CrouchTall = 0.3, FootSpread = 0.95, FootStagger = 0.45,

		Fold = {
			Bones = { "seatfin3", "seattuftL3", "seattuftR3", "seatfin4", "seattuftL4", "seattuftR4" },
			Angle = 75,
			From = 2.5,
			To = 3.3,
		},
	},
	Spear = { LowTip = Vector3.new(0.45, -0.3, -1), RaiseTip = Vector3.new(0.06, 1, -0.14) },

	RevealCam = {
		HeadingFrom = "Seat",
		FrontDist = 22,
		FrontDrop = 4.5,
		PushDist = 15.5,
		OrbitYaw = 1.82,
		OrbitDist = 17.5,
		OrbitRise = 2,
		Pullback = 1.55,
	},
	Hero = { Yaw = 1.75, Pitch = 0.14, Fov = 56, MinDist = 26, MaxDist = 58, Margin = 0.92, Focus = 0.3 },

	Roar = {
		layers = {
			{ id = 9116296342, vol = 1, speed = 0.62, start = 0.9 },
			{ id = 9113626514, vol = 0.75, speed = 0.55, start = 0.38 },
			{ id = 9116296343, vol = 0.8, speed = 0.8, start = 0.44 },
		},
	},

	Trails = {
		{ "EyeGlow_L", "EyeGlow_R", c0 = Color3.fromRGB(200, 255, 250), c1 = Color3.fromRGB(99, 246, 238), life = 0.7 },
		{ "whisker_L", "whisker_R", c0 = Color3.fromRGB(255, 238, 176), c1 = Color3.fromRGB(255, 196, 70), life = 0.6 },
		{ "s54", "s56", c0 = Color3.fromRGB(255, 238, 176), c1 = Color3.fromRGB(255, 196, 70), life = 1 },
	},
	Signature = "GoldCurrents",
}

local fromRGB = Color3.fromRGB
DivineCineConfig.Creatures.JadeRuins_6 = {
	Id = "JadeRuins_6", Driver = "Rigged", Choreo = "Beast", Ready = true, Model = "JadeRuins_6", Scale = 1,

	Placement = CFrame.Angles(0, math.rad(110), 0),
	Animations = { Emergence = 122484565230739, HeroLoop = 110956516752310 },
	Emergence = { Start = 0, Duration = 9 }, Head = "head",
	Eyes = { "JadeHeavenbreaker_Eyes" }, EyeGlow = { "EyeGlow_L", "EyeGlow_R" }, EyeColor = fromRGB(160, 250, 255),

	Glow = {
		Parts = { "JadeHeavenbreaker_GT" },
		Color = fromRGB(228, 255, 255),
		Lights = {
			{ bone = "chest", color = fromRGB(255, 214, 120), range = 16, bright = 1.6 },
			{ bone = "head", color = fromRGB(110, 240, 255), range = 12, bright = 1.3 },
		},
	},
	Travel = { { 6.733, 7.6, 10 } },
	Ride = {
		Attachment = "RideAttachment",
		Grip = "RideGrip",
		Offset = CFrame.new(),
		Crouch = 0.85,
		CrouchTall = 0.35,
		FootSpread = 1.25,
		FootStagger = 0.35,
	},
	Spear = { LowTip = Vector3.new(0.45, -0.3, -1), RaiseTip = Vector3.new(0.06, 1, -0.14) },
	RevealCam = {
		FrontDist = 32,
		FrontDrop = -1.5,
		PushDist = 30,
		OrbitYaw = 2.1,
		OrbitDist = 30,
		OrbitRise = 16,
		Pullback = 1.3,
		RiderDist = 13,
		RiderYaw = 1.45,
		RiderRise = 3,
		RiderFov = 50,
		RiderPull = 1.15,
	},

	Hero = { Yaw = 1.3, Pitch = 0.4, Fov = 50, MinDist = 36, MaxDist = 72, Margin = 0.95, Focus = 0.6 },

	Roar = {
		layers = {
			{ id = 9120047949, vol = 1, speed = 0.78, start = 0.48 },
			{ id = 9120048710, vol = 0.75, speed = 0.86, start = 0.22 },
			{ id = 9125470501, vol = 0.65, speed = 0.6, start = 0.05 },
		},
	},
	Beads = false,

	Trails = {
		{
			bone = "paw_L",
			w = 1.8,
			c0 = fromRGB(255, 238, 176),
			c1 = fromRGB(255, 196, 70),
			life = 0.35,
			from = 4,
			to = 6.75,
		},
		{
			bone = "paw_R",
			w = 1.8,
			c0 = fromRGB(255, 238, 176),
			c1 = fromRGB(255, 196, 70),
			life = 0.35,
			from = 4,
			to = 6.75,
		},
		{
			bone = "hpaw_L",
			w = 1.8,
			c0 = fromRGB(255, 238, 176),
			c1 = fromRGB(255, 196, 70),
			life = 0.35,
			from = 4,
			to = 6.75,
		},
		{
			bone = "hpaw_R",
			w = 1.8,
			c0 = fromRGB(255, 238, 176),
			c1 = fromRGB(255, 196, 70),
			life = 0.35,
			from = 4,
			to = 6.75,
		},
	},
	Beast = {
		Paw = 17 / 30, PawBone = "paw_R", Roar = 44 / 15,
		Reveal = { 0.9, 1.9 },
		FrontBones = { "paw_L", "paw_R" }, HindBones = { "hpaw_L", "hpaw_R" }, GallopFrom = 4, GallopTo = 6.6, StreamAhead = 34, StreamWidth = 46,
		StreamSpeed = 38, Leap = 101 / 15, Land = 113 / 15,

		Steps = {
			{ 67 / 15, "paw_R" }, { 68 / 15, "paw_L" }, { 4.8, "hpaw_R" }, { 73 / 15, "hpaw_L" }, { 77 / 15, "paw_R" },
			{ 5.2, "paw_L" },
			{ 82 / 15, "hpaw_R" }, { 83 / 15, "hpaw_L" }, { 5.8, "paw_R" }, { 88 / 15, "paw_L" }, { 92 / 15, "hpaw_R" },
			{ 6.2, "hpaw_L" },
			{ 97 / 15, "paw_R" }, { 98 / 15, "paw_L" },
		},
		Shots = {
			FaceFrom = 2,
			PawYaw = 0.62,
			PawDist = 34,
			FaceYaw = 0.45,
			FaceDist = 32,
			FaceRise = 1.5,
			BodyBone = "chest",
		},

		Sounds = {
			PawHit = { id = 9113513576, vol = 1, speed = 0.5, maxLen = 0.7, fade = 0.25 },
			PawBoom = { id = 9125404320, vol = 0.8, speed = 0.8 },
			PawRock = { id = 9118617342, vol = 0.55, speed = 0.8 },
			RoarBell = { id = 9125597663, vol = 0.4, speed = 0.9, start = 0.22, maxLen = 3, fade = 1.2 },
			StepA = { id = 9113513536, vol = 0.55, speed = 0.55, maxLen = 0.45, fade = 0.15 },
			StepB = { id = 9113513576, vol = 0.55, speed = 0.62, maxLen = 0.45, fade = 0.15 },
			Wind = { id = 9125742262, vol = 0.3, speed = 1.1 },
			LeapWhoosh = { id = 9120629501, vol = 0.7, speed = 0.7, maxLen = 1, fade = 0.3 },
			LeapGrowl = { id = 9120047974, vol = 0.6, speed = 0.85, start = 0.14, maxLen = 1, fade = 0.35 },
			LandBoom = { id = 9125484367, vol = 0.9, speed = 0.85 },
			LandHit = {
				id = 9125404320,
				vol = 0.6,
				speed = 0.65,
			},
		},
	},
}

DivineCineConfig.Creatures.Paradise_6 = {
	Id = "Paradise_6", Driver = "Spine", Ready = true, Model = "Paradise_6", Scale = 0.575,

	Rig = require(script:WaitForChild("OceanSovereignRig")),
	Dimensions = { Length = 97.2, Girth = 5.75 },
	Emergence = {
		Start = 0.15, Duration = 4.1, Turns = 1.25, CoilRadius = { 6.2, 11.5 }, CoilHeight = 28, HeadAngle = 1.047,
		HeadOut = { 0.5, 12.5, 30.5, 0.95, 15.5, 32.5, 1.3, 19, 33.5 }, Below = { -10, -6 },
	},
	Ascension = {
		WaveAmp = { 0.2, 1.4 },
		WaveLength = 28,
		WaveSpeed = 0.35,
		Bob = 0.6,
		Bank = 0.6,
		BankFrom = { 16, 32 },
	},
	Head = { JawRest = 12, JawOpen = 14, LookMax = 0.5 },
	Eyes = {
		Parts = { "ParadiseSovereign_Eyes", "ParadiseSovereign_GW" },
		Glow = { "EyeGlow_L", "EyeGlow_R" },
		Light = "EyeGlow_Light",
	},
	Ride = {
		Attachment = "RideAttachment", Grip = "RideGrip", Offset = CFrame.new(), Crouch = 0.8, CrouchTall = 0.3, FootSpread = 0.95, FootStagger = 0.45,
		Fold = {
			Bones = { "seatfin3", "seattuftL3", "seattuftR3", "seatfin4", "seattuftL4", "seattuftR4" },
			Angle = 75,
			From = 2.5,
			To = 3.3,
		},
	},
	Spear = { LowTip = Vector3.new(0.45, -0.3, -1), RaiseTip = Vector3.new(0.06, 1, -0.14) },

	RevealCam = {
		HeadingFrom = "Seat",
		FrontDist = 24,
		FrontDrop = 4.5,
		PushDist = 17,
		OrbitYaw = 1.82,
		OrbitDist = 19.5,
		OrbitRise = 2.3,
		Pullback = 1.55,
	},
	Hero = { Yaw = 1.75, Pitch = 0.14, Fov = 56, MinDist = 30, MaxDist = 66, Margin = 0.92, Focus = 0.3 },

	Roar = {
		layers = {
			{ id = 9116296342, vol = 1, speed = 0.66, start = 0.9 },
			{ id = 9113626514, vol = 0.65, speed = 0.58, start = 0.38 },
			{ id = 9116296343, vol = 0.85, speed = 0.84, start = 0.44 },
			{ id = 9125597663, vol = 0.35, speed = 0.9, start = 0.22 },
		},
	},

	Trails = {
		{ "EyeGlow_L", "EyeGlow_R", c0 = fromRGB(214, 255, 250), c1 = fromRGB(84, 236, 226), life = 0.7 },
		{ "whisker_L", "whisker_R", c0 = fromRGB(255, 224, 240), c1 = fromRGB(255, 120, 190), life = 0.6 },
		{ "s54", "s56", c0 = fromRGB(255, 240, 248), c1 = fromRGB(255, 150, 205), life = 1 },
	},
	Signature = "GoldCurrents",
}

local function rigged(p, _, p2, list, data)
	local v = {
		Id = p, Driver = "Rigged", Ready = true, Model = p, Scale = 1, Placement = data.Placement
			or CFrame.Angles(0, math.rad(110), 0),
		Animations = { Emergence = data.Hatch, HeroLoop = data.Idle },
		Emergence = { Start = data.Start, Duration = data.Len },
		Head = data.Head or "head", Eyes = { p2 .. "_Eyes" }, EyeGlow = { "EyeGlow_L", "EyeGlow_R" }, EyeColor = data.EyeColor,
		Glow = { Parts = {}, Color = data.GlowColor, Lights = data.Lights },
		Ride = {
			Attachment = "RideAttachment",
			Grip = "RideGrip",
			Offset = CFrame.new(),
			Crouch = 0.85,
			CrouchTall = 0.35,
			FootSpread = 1.1,
			FootStagger = 0.4,
		},
		Spear = { LowTip = Vector3.new(0.45, -0.3, -1), RaiseTip = Vector3.new(0.06, 1, -0.14) },
		RevealCam = data.RevealCam, Hero = data.Hero, Roar = { layers = data.Roar }, Beads = false, Theme = data.Theme,
	}
	for _, item in ipairs(list) do
		table.insert(v.Glow.Parts, p2 .. "_" .. item)
	end
	return v
end
local revealCam = {
	FrontDist = 58,
	FrontDrop = -2,
	PushDist = 48,
	OrbitYaw = 2,
	OrbitDist = 54,
	OrbitRise = 22,
	Pullback = 1.35,
	RiderDist = 16,
	RiderYaw = 1.45,
	RiderRise = 3.5,
	RiderFov = 52,
	RiderPull = 1.2,
}

local hero = { Yaw = 1.3, Pitch = 0.32, Fov = 52, MinDist = 62, MaxDist = 150, Margin = 0.94, Focus = 0.55 }

DivineCineConfig.Creatures.Umbral_6 = rigged("Umbral_6", "Umbral/The_Hollow_Monarch", "UmbralHollowMonarch", {
	"GS", "GV", "GL", "GW",
}, {
	Hatch = 129120694933703, Idle = 93829369685371, Start = 1.77, Len = 7, Head = "eye",
	EyeColor = fromRGB(214, 176, 255), GlowColor = fromRGB(236, 222, 255),
	Lights = {
		{ bone = "core", color = fromRGB(150, 80, 230), range = 20, bright = 1.8 },
		{ bone = "crown", color = fromRGB(214, 176, 255), range = 14, bright = 1.4 },
	},
	RevealCam = revealCam, Hero = hero,
	Roar = {
		{ id = 9114878852, vol = 0.9, speed = 0.8, start = 0.1 },
		{ id = 9112795295, vol = 0.7, speed = 0.85, start = 0 },
		{ id = 9114630421, vol = 0.55, speed = 0.7, start = 0 },
	},
	Theme = {
		Key = {
			Clock = 20.5,
			Brightness = 2.2,
			Exposure = 0.15,
			Ambient = fromRGB(46, 30, 78),
			Outdoor = fromRGB(70, 44, 118),
			Shift = fromRGB(190, 140, 255),
		},
		Show = {
			Clock = 20.5,
			Brightness = 2.9,
			Exposure = 0.38,
			Ambient = fromRGB(96, 82, 136),
			Outdoor = fromRGB(124, 104, 174),
			Shift = fromRGB(214, 176, 255),
		},
		Gold = fromRGB(200, 150, 255), GoldW = fromRGB(232, 214, 255), Cyan = fromRGB(150, 110, 255), Violet = fromRGB(110, 54, 190), Hot = fromRGB(246, 236, 255),
		KeyLight = fromRGB(190, 150, 255),
	},
})

local Creatures = DivineCineConfig.Creatures
local eyeColor = fromRGB(150, 255, 190)
local glowColor = fromRGB(255, 244, 200)
local lights = {
	{ bone = "chest", color = fromRGB(255, 210, 110), range = 18, bright = 1.8 },
	{ bone = "gemR", color = fromRGB(255, 90, 110), range = 10, bright = 1.4 },
}

local clone = table.clone(hero)
clone.CardMargin = 1.55

Creatures.Celestial_5 = rigged("Celestial_5", "Celestial/Celestial_Sovereign", "CelestialSovereign", { "GL", "GW" }, {
	Hatch = 91995961606717, Idle = 138498022504658, Start = 0.17, Len = 9,
	EyeColor = eyeColor, GlowColor = glowColor,
	Lights = lights,
	RevealCam = revealCam, Hero = clone,
	Roar = {
		{ id = 9116296342, vol = 0.95, speed = 0.78, start = 0.9 },
		{ id = 9125597663, vol = 0.55, speed = 0.9, start = 0.22 },
		{ id = 9114630421, vol = 0.45, speed = 0.85, start = 0 },
	},
	Theme = {
		Key = {
			Clock = 18.2,
			Brightness = 3.6,
			Exposure = 0.5,
			Ambient = fromRGB(120, 104, 80),
			Outdoor = fromRGB(168, 148, 110),
			Shift = fromRGB(255, 210, 120),
		},
		Show = {
			Clock = 18.2,
			Brightness = 3.8,
			Exposure = 0.6,
			Ambient = fromRGB(138, 126, 104),
			Outdoor = fromRGB(184, 170, 136),
			Shift = fromRGB(255, 226, 160),
		},
		Cyan = fromRGB(120, 255, 170), Violet = fromRGB(255, 214, 120), KeyLight = fromRGB(255, 214, 140),
	},
})

function DivineCineConfig.For(p)
	local petId = p and (p.PetId or p.Model)
	local creature = if type(petId) == "string" then DivineCineConfig.Creatures[petId] else nil
	if creature == nil and p and type(p.Model) == "string" then
		creature = DivineCineConfig.Creatures[p.Model]
	end
	if creature and creature.Driver ~= "StandIn" then return creature, false end
	return DivineCineConfig.StandIn, true
end

function DivineCineConfig.Allowed(p): boolean
	if type(p) ~= "table" then return false end
	local result = DivineCineConfig.For(p)
	if result and result.Ready == true and result.Driver ~= "StandIn" then return true end
	return RunService:IsStudio() and p.Preview == true
end

return DivineCineConfig