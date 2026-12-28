local SplitConfig = {}

SplitConfig.Enabled = false

SplitConfig.Tiers = {}

local tiersById = {}
for _, tier in ipairs(SplitConfig.Tiers) do
	tiersById[tier.Id] = tier
end

function SplitConfig.Get(key: string?)
	return if key then tiersById[key] else nil
end

function SplitConfig.Roll(object: Random, callback)
	if not SplitConfig.Enabled then return nil end
	local number = object:NextNumber()
	local sum = 0
	for i = #SplitConfig.Tiers, 1, -1 do
		local tier = SplitConfig.Tiers[i]
		sum += tier.Chance
		if sum > number then
			if callback and not callback(tier) then return nil end
			return tier
		end
	end
	return nil
end

function SplitConfig.SplitAt(x: number): number
	return math.clamp(x * 0.42, math.min(0.95, x * 0.3), math.max(0.4, x - 1.25))
end

function SplitConfig.FlightDelay(p)
	return p.Buildup * (1 - p.SlowRate) + 0.29250000000000004
end

SplitConfig.Showcase = {
	FadeIn = 0.14,
	BlackHold = 0.24,
	FadeOut = 0.42,
	Emerge = 0.5,
	RiseEnd = 1.45,

	Charge = { 1.65, 2.05, 2.42 },
	FirstBurst = 2.8,
	ClaimDelay = 1.05,
	CoverLead = 0.32,
}

SplitConfig.Fusion = {
	Double = {
		Emerge = 0.5,
		RiseEnd = 1.3,
		Link = 1.45,
		Pull = 1.9,
		Merge = 2.75,
		Grow = 3.15,
		Charge = { 3.45, 3.8, 4.15 },
		Burst = 4.55,
		Claim = 5.6,
		MergedScale = 1.55,
	},
	Triple = {
		Emerge = 0.5,
		RiseEnd = 1.35,
		Link = 1.5,
		Pull = 2.05,
		Merge = 3.15,
		Grow = 3.6,
		Charge = { 3.95, 4.4, 4.85 },
		Burst = 5.35,
		Claim = 7,
		MergedScale = 1.8,
		SecondReveal = 0.55,
	},
	Jackpot = {
		Emerge = 0.5,
		RiseEnd = 1.75,
		Hum = 1.75,
		Link = 2.35,
		Pull = 3,
		Merge = 4.75,
		Sphere = 4.75,
		Reveal = 5.55,
		Cracks = { 6.75, 7.2, 7.6 },
		Silence = 7.95,
		Burst = 8.4,
		Title = 8.55,
		Claim = 9.9,
		MergedScale = 2.5,
	},
}

SplitConfig.FastReveal = { Rarities = { Common = true }, Speed = 2.3, ClaimDelay = 0.45 }
function SplitConfig.IsFastReveal(key: string?): boolean
	return key ~= nil and SplitConfig.FastReveal.Rarities[key] == true
end

function SplitConfig.ClaimAt(key: string?, p: string?)
	local v = key and SplitConfig.Fusion[key]
	if v then return v.Claim end
	local showcase = SplitConfig.Showcase
	if SplitConfig.IsFastReveal(p) then
		local fastReveal = SplitConfig.FastReveal
		return showcase.Emerge + (showcase.FirstBurst - showcase.Emerge) / fastReveal.Speed + fastReveal.ClaimDelay
	end
	return showcase.FirstBurst + showcase.ClaimDelay
end

function SplitConfig.HoldTime(p: number, p2: string?, p3: string?)
	local v = p + SplitConfig.ClaimAt(p2, p3)
	local result = SplitConfig.Get(p2)
	if result then v += SplitConfig.FlightDelay(result) + 0.35 end
	return v
end

function SplitConfig.Report(): string
	local texts = {}
	local sum = 0
	for _, tier in ipairs(SplitConfig.Tiers) do
		sum += tier.Chance
		table.insert(
			texts,
			string.format(
				"%-7s %.4f%% (1 in %d) -> %d x %s",
				tier.Id,
				tier.Chance * 100,
				math.floor(1 / tier.Chance + 0.5),
				tier.Reward.Count,
				tier.Reward.Rarity
			)
		)
	end
	table.insert(texts, string.format("any strike: %.3f%% of eligible throws", sum * 100))
	return table.concat(texts, "\n")
end

SplitConfig.WorldFx = {
	Meadow = {
		Glow = Color3.fromRGB(170, 255, 120),
		Spark = Color3.fromRGB(255, 236, 140),
		Mist = Color3.fromRGB(210, 255, 190),
	},
	Forest = {
		Glow = Color3.fromRGB(120, 230, 120),
		Spark = Color3.fromRGB(200, 255, 170),
		Mist = Color3.fromRGB(170, 230, 170),
	},
	Desert = {
		Glow = Color3.fromRGB(255, 210, 120),
		Spark = Color3.fromRGB(255, 240, 190),
		Mist = Color3.fromRGB(255, 225, 170),
	},
	Volcano = {
		Glow = Color3.fromRGB(255, 120, 40),
		Spark = Color3.fromRGB(255, 170, 70),
		Mist = Color3.fromRGB(255, 140, 90),
		Embers = true,
	},
	Savanna = {
		Glow = Color3.fromRGB(255, 190, 90),
		Spark = Color3.fromRGB(255, 230, 150),
		Mist = Color3.fromRGB(255, 215, 160),
	},
	Jungle = {
		Glow = Color3.fromRGB(110, 240, 140),
		Spark = Color3.fromRGB(220, 255, 140),
		Mist = Color3.fromRGB(160, 240, 170),
	},
	Lagoon = {
		Glow = Color3.fromRGB(90, 220, 255),
		Spark = Color3.fromRGB(200, 250, 255),
		Mist = Color3.fromRGB(170, 235, 255),
	},
	Frostpeak = {
		Glow = Color3.fromRGB(150, 220, 255),
		Spark = Color3.fromRGB(235, 250, 255),
		Mist = Color3.fromRGB(210, 240, 255),
	},
	Primeval = {
		Glow = Color3.fromRGB(255, 180, 70),
		Spark = Color3.fromRGB(255, 220, 140),
		Mist = Color3.fromRGB(220, 200, 150),
	},
	Abyss = {
		Glow = Color3.fromRGB(40, 200, 255),
		Spark = Color3.fromRGB(150, 240, 255),
		Mist = Color3.fromRGB(60, 130, 220),
	},
	JadeRuins = {
		Glow = Color3.fromRGB(90, 255, 180),
		Spark = Color3.fromRGB(255, 225, 120),
		Mist = Color3.fromRGB(150, 235, 200),
	},
	Paradise = {
		Glow = Color3.fromRGB(255, 150, 210),
		Spark = Color3.fromRGB(255, 240, 160),
		Mist = Color3.fromRGB(255, 200, 230),
	},
	Umbral = {
		Glow = Color3.fromRGB(180, 90, 255),
		Spark = Color3.fromRGB(225, 180, 255),
		Mist = Color3.fromRGB(120, 70, 190),
	},
	Wasteland = {
		Glow = Color3.fromRGB(170, 255, 60),
		Spark = Color3.fromRGB(230, 255, 140),
		Mist = Color3.fromRGB(170, 200, 110),
	},
	Celestial = {
		Glow = Color3.fromRGB(255, 236, 170),
		Spark = Color3.fromRGB(255, 255, 235),
		Mist = Color3.fromRGB(255, 245, 210),
	},
	ShatteredReality = {
		Glow = Color3.fromRGB(255, 54, 96),
		Spark = Color3.fromRGB(150, 246, 255),
		Mist = Color3.fromRGB(120, 80, 150),
	},
}

function SplitConfig.GetWorldFx(key: string?)
	return key and SplitConfig.WorldFx[key] or SplitConfig.WorldFx.Meadow
end

return SplitConfig