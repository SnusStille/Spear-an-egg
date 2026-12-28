local GiantEggConfig = {}
GiantEggConfig.Ready = true
function GiantEggConfig.On()
	return GiantEggConfig.Ready or game:GetService("RunService"):IsStudio()
end
GiantEggConfig.Period = 1200
GiantEggConfig.Fall = 2.8
GiantEggConfig.Fight = 45
GiantEggConfig.After = 6
GiantEggConfig.Late = 0.5
GiantEggConfig.Gone = 4
GiantEggConfig.Center = Vector3.new(0, 5.9, -38)
GiantEggConfig.Height = 25
GiantEggConfig.Ring = 13.4
GiantEggConfig.Slots = { 0, 27, -27, 54, -54, 81, -81, 108, -108, 135, -135 }
GiantEggConfig.MaxDistance = 46

GiantEggConfig.Drops = {
	{
		id = "Blue",
		name = "GOOD ANIMAL",
		chance = 0.7,
		rolls = 2,
		what = "A good animal",
		c = Color3.fromRGB(64, 156, 255),
		g = { Color3.fromRGB(134, 222, 255), Color3.fromRGB(38, 112, 244) },
	},
	{
		id = "Purple",
		name = "GREAT ANIMAL",
		chance = 0.23,
		rolls = 4,
		what = "A great animal",
		c = Color3.fromRGB(178, 84, 255),
		g = { Color3.fromRGB(255, 150, 244), Color3.fromRGB(186, 78, 255), Color3.fromRGB(94, 48, 236) },
	},
	{
		id = "Gold",
		name = "TOP ANIMAL",
		chance = 0.065,
		rolls = 12,
		what = "A top animal",
		c = Color3.fromRGB(255, 186, 36),
		g = { Color3.fromRGB(255, 252, 176), Color3.fromRGB(255, 208, 58), Color3.fromRGB(255, 126, 24) },
	},
	{
		id = "Magic",
		name = "BEST OF YOUR BIOME",
		chance = 0.005,
		top = 5,
		what = "The BEST of your biome",
		c = Color3.fromRGB(255, 92, 214),
		g = {
			Color3.fromRGB(255, 116, 160),
			Color3.fromRGB(255, 190, 92),
			Color3.fromRGB(126, 255, 176),
			Color3.fromRGB(84, 214, 255),
			Color3.fromRGB(196, 116, 255),
			Color3.fromRGB(255, 116, 160),
		},
	},
}
GiantEggConfig.GoldEvery = 10
function GiantEggConfig.Roll(p: number, p2: number)
	local foundIndex = #GiantEggConfig.Drops
	for i, drop in ipairs(GiantEggConfig.Drops) do
		p -= drop.chance
		if p < 0 then
			foundIndex = i
			break
		end
	end

	return if foundIndex < 3 and p2 + 1 >= GiantEggConfig.GoldEvery then 3 else foundIndex
end
function GiantEggConfig.Colors(p): ColorSequence
	local colorSequenceKeypoints = {}
	for i, color in ipairs(p.g) do
		colorSequenceKeypoints[i] = ColorSequenceKeypoint.new((i - 1) / (#p.g - 1), color)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
function GiantEggConfig.Percent(value): string
	return string.format("%.1f", value.chance * 100):gsub("%.0$", "") .. "%"
end

GiantEggConfig.Base = 1000
GiantEggConfig.Vary = 0.16
GiantEggConfig.K = { hit = 1, accent = 2.2, rush = 1.15, finish = 4 }
GiantEggConfig.CritChance, GiantEggConfig.CritK = 0.13, 2
GiantEggConfig.Throw, GiantEggConfig.Perfect = 6000, 12500
GiantEggConfig.AccentGap = 2
GiantEggConfig.RushEvery = 12
GiantEggConfig.RushHits = 6
GiantEggConfig.Rate, GiantEggConfig.Burst = 3.1, 5
function GiantEggConfig.MaxHP(x: number): number
	return math.max(0, x - 1) * 60000 + 120_000
end

GiantEggConfig.Worlds = {
	"Meadow", "Volcano", "Frostpeak", "Celestial", "Jungle", "Umbral", "Desert", "Abyss",
	"Savanna", "ShatteredReality", "Lagoon", "Paradise", "Forest", "JadeRuins", "Primeval", "Wasteland",
}
GiantEggConfig.Names = { JadeRuins = "Jade", ShatteredReality = "Shattered", Frostpeak = "Frost" }

GiantEggConfig.Glow = {
	Meadow = Color3.fromRGB(132, 236, 84), Forest = Color3.fromRGB(255, 170, 60), Desert = Color3.fromRGB(255, 190, 70), Volcano = Color3.fromRGB(255, 104, 28),
	Savanna = Color3.fromRGB(255, 166, 50), Jungle = Color3.fromRGB(90, 240, 110),
	Lagoon = Color3.fromRGB(80, 230, 255), Frostpeak = Color3.fromRGB(110, 206, 255), Primeval = Color3.fromRGB(176, 240, 80), Abyss = Color3.fromRGB(60, 150, 255),
	JadeRuins = Color3.fromRGB(70, 240, 150), Paradise = Color3.fromRGB(255, 130, 226),
	Umbral = Color3.fromRGB(206, 70, 255), Wasteland = Color3.fromRGB(156, 255, 60), Celestial = Color3.fromRGB(255, 206, 96), ShatteredReality = Color3.fromRGB(190, 84, 255),
}
function GiantEggConfig.WorldOf(x: number)
	return GiantEggConfig.Worlds[x % #GiantEggConfig.Worlds + 1]
end
function GiantEggConfig.NameOf(key: string): string
	return "GIANT " .. string.upper(GiantEggConfig.Names[key] or key) .. " EGG"
end

function GiantEggConfig.Damage(value: number, amount: number, p: number, kind: string)
	if kind == "throw" then
		return GiantEggConfig.Throw, false
	elseif kind == "perfect" then
		return GiantEggConfig.Perfect, true
	end
	local random = Random.new(math.abs(value) % 1000003 * 7 + amount % 100003 * 131 + p * 977)
	random:NextNumber()
	local product = GiantEggConfig.Base
		* (GiantEggConfig.K[kind] or 1)
		* (1 + GiantEggConfig.Vary * (random:NextNumber() * 2 - 1))
	local flag = kind ~= "finish" and random:NextNumber() < GiantEggConfig.CritChance
	return math.floor(product * (if flag then GiantEggConfig.CritK else 1) + 0.5), flag
end

function GiantEggConfig.Next(x: number)
	local v = math.floor(x / GiantEggConfig.Period) + 1
	return v * GiantEggConfig.Period - x, v
end

GiantEggConfig.Icon = "rbxassetid://91375038674340"
function GiantEggConfig.Coming(p, p2: number)
	local egg = type(p) == "table" and type(p.egg) == "table" and p.egg or {}
	local at = tonumber(egg.at)
	if at and at > p2 and at - p2 < 30 then return at - p2, math.floor(at) end
	if egg.off == true or not GiantEggConfig.On() then return nil, 0 end
	return GiantEggConfig.Next(p2)
end
return GiantEggConfig