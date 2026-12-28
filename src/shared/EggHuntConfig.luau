local EggHuntConfig = {}

EggHuntConfig.Enabled = true

EggHuntConfig.MinInterval = 300
EggHuntConfig.MaxInterval = 480
EggHuntConfig.Lifetime = 120
EggHuntConfig.MaxActive = 1
EggHuntConfig.RecentAvoid = 2

EggHuntConfig.SelectSeconds = 12
EggHuntConfig.ReserveMargin = 8
EggHuntConfig.OneAttemptPerPlayer = true

function EggHuntConfig.WindowSeconds()
	return EggHuntConfig.SelectSeconds
end

EggHuntConfig.WorldGroups = {
	{ Name = "Early", MinOrder = 1, MaxOrder = 5, Weight = 30 },
	{ Name = "Middle", MinOrder = 6, MaxOrder = 10, Weight = 40 },
	{ Name = "Late", MinOrder = 11, MaxOrder = 15, Weight = 30 },
}
EggHuntConfig.Combos = {
	{ Size = "Huge", Visual = "Golden", Weight = 45 },
	{ Size = "Huge", Visual = "Chrome", Weight = 25 },
	{ Size = "Colossal", Visual = "Golden", Weight = 15 },
	{ Size = "Colossal", Visual = "Void", Weight = 8 },
	{ Size = "Titan", Visual = "Golden", Weight = 4 },
	{ Size = "Titan", Visual = "Rainbow", Weight = 2 },
	{ Size = "Titan", Visual = "Astral", Weight = 1 },
}
function EggHuntConfig.ComboChance(a: string, b: string)
	local sum, sum2 = 0, 0
	for _, combo in ipairs(EggHuntConfig.Combos) do
		sum += combo.Weight
		if combo.Size == a and combo.Visual == b then sum2 += combo.Weight end
	end
	return if sum > 0 then sum2 / sum else 0
end

EggHuntConfig.Rarity = {
	Early = { Secret = 0.1 },
	Middle = { Secret = 0.35 },
	Late = { Secret = 0.28, Divine = 0.12 },
	Cosmic = 0.01,
}

EggHuntConfig.RarityLuck = {
	Secret = { Exp = 0.18, Max = 0.45 },
	Divine = { Exp = 0.18, Max = 0.25 },
	Cosmic = { Exp = 0.18, Max = 0.03 },
}
EggHuntConfig.EligibleLabels = { Mythic = true, Secret = true, Divine = true, Cosmic = true }

EggHuntConfig.Announce = {
	Hold = 6.85,
	Drop = 0.6,

	Emoji = { Golden = "✨", Chrome = "💎", Void = "🌀", Rainbow = "🌈", Astral = "🌌" },
	DeferMax = 25,
}

EggHuntConfig.Sound = {
	id = "rbxassetid://93360393539898",
	volume = 0.95,
	speed = 1,
	highGain = -2.5,
	midGain = 0,
	lowGain = 0,
	hit = 0.04,
}

EggHuntConfig.TierSounds = {
	UltraRare = {
		id = "rbxassetid://89119513048174",
		volume = 1.06,
		speed = 1,
		highGain = 0,
		midGain = 0,
		lowGain = 0,
		hit = 0.9,
	},
	VeryRare = {
		id = "rbxassetid://99230084270828",
		volume = 1.27,
		speed = 1,
		highGain = 0,
		midGain = 0,
		lowGain = 0,
		hit = 0.56,
	},
}
EggHuntConfig.SoundTier = {
	["Titan:Rainbow"] = "UltraRare", ["Titan:Astral"] = "UltraRare",
	["Titan:Golden"] = "VeryRare", ["Colossal:Void"] = "VeryRare",
}
function EggHuntConfig.SoundFor(a: string?, b: string?)
	local key = EggHuntConfig.SoundTier[tostring(a) .. ":" .. tostring(b)]
	return key and EggHuntConfig.TierSounds[key] or EggHuntConfig.Sound
end

EggHuntConfig.Showcase = {
	BaseEggHeight = 3.7,

	Scale = { Huge = 3.4, Colossal = 4.2, Titan = 5 },
	Hover = 6,
	Side = 0,

	Along = { 0.62, 0.5, 0.72, 0.4 },
}

EggHuntConfig.Weather = {
	ShowDistance = 260,
	HideDistance = 330,
	FadeIn = 1.2,
	FadeOut = 1.6,
}

return EggHuntConfig