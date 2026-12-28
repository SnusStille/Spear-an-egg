local RunService = game:GetService("RunService")

local HuntEncounterConfig = {}

HuntEncounterConfig.Worlds = {
	Meadow = true,
	Forest = true,
	Desert = true,
	Volcano = true,
	Savanna = true,
	Jungle = true,
	Lagoon = true,
	Frostpeak = true,
	Primeval = true,
	Abyss = true,
	JadeRuins = true,
	Paradise = true,
	Umbral = true,
	Wasteland = true,
	Celestial = true,
	ShatteredReality = true,
}

function HuntEncounterConfig.Enabled(key: string?): boolean
	return key ~= nil and HuntEncounterConfig.Worlds[key] == true
end

HuntEncounterConfig.EggCount = 7

HuntEncounterConfig.BestRolls = 1

HuntEncounterConfig.SpecialChance = 0.0002

HuntEncounterConfig.SpecialCapToOwnChance = false

function HuntEncounterConfig.SpecialForced(instance): boolean
	if not RunService:IsStudio() then return false end
	if instance:GetAttribute("DebugHuntSpecial") == true then
		if RunService:IsServer() then instance:SetAttribute("DebugHuntSpecial", nil) end
		return true
	end
	return false
end

HuntEncounterConfig.Windows = { Identical = 3, Mixed = 3.6, Mutated = 4.2, Exceptional = 5, Special = 6 }

HuntEncounterConfig.Formation = {
	Spacing = 5.4,
	BackDepth = 6.5,
	JitterLat = 0.35,
	JitterDepth = 1.1,
	Yaw = 14,
	MaxHalfWidth = 22,
	ColumnGap = 1.6,
	ColumnSweep = 0.6,
	BackPerspective = 0.82,
}
HuntEncounterConfig.Float = {
	Min = 0.6, Max = 1.4, BackExtra = 1.3, BobAmp = 0.18,

	BobPeriod = { 2.4, 3.4 },
	Sway = 4,
	Spin = 10,
}

HuntEncounterConfig.Gather = { Lead = 1.6, Time = 1.25, Arc = 6 }

HuntEncounterConfig.Dodge = { Amp = 0.32, Period = 3.6, SecondBestChance = 0.35 }

HuntEncounterConfig.Fall = {
	Time = 0.34,
	Squash = 0.12,
}

HuntEncounterConfig.Targeting = { Glide = 0.12, Dwell = 0.05, LabelFade = 0.09 }

HuntEncounterConfig.Labels = {
	Size = 0.034,
	Min = 15,
	Max = 34,
	DimAlpha = 0.82,
	Gap = 4,
}

HuntEncounterConfig.AuraLevel = {
	Common = 0,
	Rare = 1,
	Epic = 2,
	Legendary = 3,
	Mythic = 4,
	Secret = 5,
	Divine = 5,
	Cosmic = 5,
}
HuntEncounterConfig.SpecialAuraLevel = 6

HuntEncounterConfig.MutationFx = {
	ByTier = {
		Common = 0.42,
		Rare = 0.52,
		Epic = 0.62,
		Legendary = 0.78,
		Mythic = 0.9,
		Secret = 1,
		Divine = 1,
		Cosmic = 1,
	},
	Default = 0.6,
	Targeted = 0.9,
}

HuntEncounterConfig.Ambient = {
	ShowDistance = 320,
	Rate = 30,
}

HuntEncounterConfig.EggScale = { TargetNormalH = 3.8, Max = 2 }

HuntEncounterConfig.Fusion = {
	Enabled = true,
	SizeChance = 0.14,
	SizeDecay = 0.85,
	VisualChance = 0.12,
	VisualDecay = 0.9,
	VisualJump = 0.3,
	Fly = 0.18,
	Gap = 0.17,
	FinalPause = 0.12,
	Time = 1.17,
	Sound = "",
	SoundVolume = 0.8,
	SoundFinalAt = 1.5,
	SoundHit = "rbxassetid://136560350773810",
	SoundFinal = "rbxassetid://72593177838323",

	HitSemitones = { 3, 5, 7, 8, 10 },
	HitVolume = { 0.55, 0.62, 0.69, 0.76, 0.83 },
	HitLead = 0.035,
	FinalVolume = 1,
	FinalSpeed = 1.12,
	FinalLead = 0.1,
	WaitMax = 0.6,
}

return HuntEncounterConfig