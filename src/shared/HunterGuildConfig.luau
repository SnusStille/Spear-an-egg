local HunterGuildConfig = {
	Version = 3,
	LiveEnabled = true,
	FlagKey = "HG",

	Currency = {
		Name = "Hunter Tokens",
		Short = "Tokens",
	},

	Order = { "Easy", "Medium", "Hard", "Challenge" },

	Diff = {
		Easy = {
			Order = 1, Label = "EASY", Reward = 10, MinMinutes = 8, MaxMinutes = 12, MinCount = 3,
			Top = Color3.fromRGB(150, 240, 90), Bot = Color3.fromRGB(54, 168, 40),
		},
		Medium = {
			Order = 2, Label = "MEDIUM", Reward = 20, MinMinutes = 25, MaxMinutes = 35, MinCount = 3,
			Top = Color3.fromRGB(110, 190, 255), Bot = Color3.fromRGB(34, 104, 220),
		},
		Hard = {
			Order = 3, Label = "HARD", Reward = 40, MinMinutes = 50, MaxMinutes = 75, MinCount = 3,
			Top = Color3.fromRGB(206, 140, 255), Bot = Color3.fromRGB(120, 50, 210),
		},
		Challenge = {
			Order = 4, Label = "CHALLENGE", Reward = 80, MinMinutes = 120, MaxMinutes = 180, MinCount = 3,
			Top = Color3.fromRGB(255, 214, 90), Bot = Color3.fromRGB(230, 120, 20),
		},
	},

	TargetPoint = 0,

	BracketLuck = { 1.25, 1.5, 1.8, 2.15, 2.6, 3.1, 3.7, 4.4, 5.3, 6.3, 7.5, 9, 10.8, 13, 16 },
	FirstEasyMinutes = 3,

	IntroScale = { Medium = 0.6, Hard = 0.6, Challenge = 0.75 },
	TimeTolerance = { 0.7, 1.35 },
	MaxCount = 600,

	Replace = { PerDay = 3 },

	Cycle = { Base = 12.5, PerWorld = 0.35, Cinematic = 9, Exclusive = 25 },
	DistanceLuck = 1.25,

	CountedSources = { hatch = true, strike = true, ["void:f"] = true, hunt = true },

	Templates = {
		{ Id = "Throws", Kind = "Throws", Late = 0.3, Diffs = { Easy = 3, Medium = 2, Hard = 2, Challenge = 2 } },

		{ Id = "World", Kind = "World", Diffs = { Easy = 3, Medium = 3, Hard = 1 } },
		{ Id = "Index", Kind = "Index", MinCount = 1, Diffs = { Easy = 3, Medium = 3, Hard = 3, Challenge = 2 } },
		{ Id = "Perfect", Kind = "Perfect", Group = "perfect", Late = 1.4, Diffs = { Easy = 2, Medium = 2, Hard = 1 } },
		{
			Id = "Streak",
			Kind = "Streak",
			Group = "perfect",
			MinCount = 2,
			Late = 1.6,
			Diffs = { Easy = 1, Medium = 2, Hard = 2, Challenge = 2 },
		},
		{ Id = "Giant", Kind = "Giant", MinCount = 1, Late = 1.4, Diffs = { Medium = 1, Hard = 2, Challenge = 3 } },
		{
			Id = "Fuse",
			Kind = "Fuse",
			MinCount = 1,
			Late = 1.4,
			Diffs = { Easy = 1, Medium = 2, Hard = 2, Challenge = 1 },
		},
		{ Id = "Biome", Kind = "Biome", MinCount = 1, Diffs = { Easy = 4, Medium = 4, Hard = 3, Challenge = 2 } },
		{ Id = "Tier", Kind = "Tier", Diffs = { Easy = 3, Medium = 3, Hard = 3, Challenge = 3 } },
		{ Id = "Visual", Kind = "Visual", Diffs = { Easy = 3, Medium = 3, Hard = 3, Challenge = 3 } },
		{ Id = "Size", Kind = "Size", Diffs = { Easy = 3, Medium = 3, Hard = 3, Challenge = 3 } },
		{
			Id = "Power",
			Kind = "Power",
			Group = "power",
			MinCount = 1,
			Diffs = { Easy = 2, Medium = 2, Hard = 2, Challenge = 1 },
		},
		{
			Id = "PowerGoal",
			Kind = "PowerGoal",
			Group = "power",
			MinCount = 1,
			Diffs = { Easy = 1, Medium = 2, Hard = 2, Challenge = 1 },
		},
	},

	Tiers = { "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" },
	Sizes = { "Big", "Huge", "Giant", "Colossal", "Titan" },
	Visuals = { "Golden", "Chrome", "Void", "Rainbow", "Astral" },

	Spears = {
		{
			Key = "I", Name = "Jade Dragon", Price = 200, SpearId = "Jade_Dragon_Spear",
			Top = Color3.fromRGB(110, 236, 150), Bot = Color3.fromRGB(22, 120, 70), Glow = Color3.fromRGB(120, 255, 170),
		}, {
			Key = "II", Name = "Genesis Twins", Price = 500, SpearId = "Genesis_Twins",
			Top = Color3.fromRGB(196, 150, 255), Bot = Color3.fromRGB(96, 42, 190), Glow = Color3.fromRGB(190, 140, 255),
		}, {
			Key = "III", Name = "Worldbreaker", Price = 1000, SpearId = "Godslayer_Spear",
			Top = Color3.fromRGB(255, 222, 120), Bot = Color3.fromRGB(214, 120, 20), Glow = Color3.fromRGB(255, 214, 110),
		},
	},
	NewSpears = {
		{
			Key = "N1", Name = "Thunder Fang", Price = 200, SpearId = "Hunter_ThunderFang",
			Top = Color3.fromRGB(120, 190, 255), Bot = Color3.fromRGB(30, 70, 220), Glow = Color3.fromRGB(110, 180, 255),
		}, {
			Key = "N2", Name = "Frost Monarch", Price = 500, SpearId = "Hunter_FrostMonarch",
			Top = Color3.fromRGB(190, 240, 255), Bot = Color3.fromRGB(40, 150, 220), Glow = Color3.fromRGB(170, 236, 255),
		}, {
			Key = "N3", Name = "Phoenix", Price = 1500, SpearId = "Hunter_Phoenix",
			Top = Color3.fromRGB(255, 206, 100), Bot = Color3.fromRGB(230, 60, 14), Glow = Color3.fromRGB(255, 160, 60),
		},
		{
			Key = "N4", Name = "Dreadwyrm", Price = 3000, SpearId = "Hunter_Dreadwyrm", Line = "A living dragon. It sleeps on your back and wakes up in your hand.",
			Top = Color3.fromRGB(255, 110, 70), Bot = Color3.fromRGB(150, 8, 12), Glow = Color3.fromRGB(255, 60, 30),
		},
	},
}

function HunterGuildConfig.Current()
	if require(script.Parent:WaitForChild("SpearCatalog")).GuildSwapped() then
		return HunterGuildConfig.NewSpears
	end
	return HunterGuildConfig.Spears
end
function HunterGuildConfig.GetSpear(p)
	for _, v in ipairs(HunterGuildConfig.Current()) do
		if v.Key == p then return v end
	end
	return nil
end

local byVis = { Astral = "Universe" }
local function vis(vis2: string)
	return byVis[vis2] or vis2
end
local NumberFormat = require(script.Parent:WaitForChild("NumberFormat"))
local function big(n: number)
	if n < 1_000_000 then
		local text = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
		return (text:gsub("^,", ""))
	end
	return NumberFormat.Abbreviate(n)
end
HunterGuildConfig.Big = big
function HunterGuildConfig.Describe(data, value: string?, value2: string?): string
	local a = data.a or {}
	local n = tonumber(data.n) or 0
	local k = data.k
	local tier = a.tier
	local text = if tier == "Divine" then "Divine" elseif tier then tier .. "+" else ""
	if k == "Throws" then
		return ("Complete %d throws"):format(n)
	elseif k == "Index" then
		return "Hatch a creature that is new in your Index"
	elseif k == "Perfect" then
		return ("Land %d PERFECT throws"):format(n)
	elseif k == "Streak" then
		return ("Land %d PERFECT throws in a row"):format(n)
	elseif k == "Giant" then
		return n == 1 and "Help break a giant egg" or ("Help break %d giant eggs"):format(n)
	elseif k == "Fuse" then
		return n == 1 and "Fuse a creature" or ("Fuse %d creatures"):format(n)
	elseif k == "Biome" then
		return ("Reach %s for the first time"):format(value2 or "?")
	elseif k == "Power" then
		return ("Gain %s Power by training"):format(big(n))
	elseif k == "PowerGoal" then
		return ("Reach %s Power by training"):format(big(n))
	elseif k == "Visual" then
		return ("Hatch %d %s+ creatures"):format(n, vis(a.vis or "?"))
	elseif k == "Any" then
		return ("Hatch %d creatures"):format(n)
	elseif k == "World" then
		return ("Hatch %d creatures in %s"):format(n, value2 or "?")
	elseif k == "Species" then
		return ("Hatch %d %s"):format(n, value or "?")
	elseif k == "Tier" then
		return ("Hatch %d %s creatures"):format(n, text)
	elseif k == "Size" then
		return ("Hatch %d %s+ creatures"):format(n, a.size or "?")
	elseif k == "Visual" then
		return ("Hatch %d %s+ mutated creatures"):format(n, vis(a.vis or "?"))
	elseif k == "WorldTier" then
		return ("Hatch %d %s creatures in %s"):format(n, text, value2 or "?")
	elseif k == "TierSize" then
		return ("Hatch %d %s+ %s creatures"):format(n, a.size or "?", text)
	elseif k == "TierVisual" then
		return ("Hatch %d %s+ %s creatures"):format(n, vis(a.vis or "?"), text)
	end

	return "Hatch creatures"
end

return HunterGuildConfig