local GiantEggConfig = {}
GiantEggConfig.Ready = true
function GiantEggConfig.On()
	return GiantEggConfig.Ready or game:GetService("RunService"):IsStudio()
end
GiantEggConfig.Period = 300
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
		what = "Best of 2 hatches",
		c = Color3.fromRGB(64, 156, 255),
		g = { Color3.fromRGB(134, 222, 255), Color3.fromRGB(38, 112, 244) },
	},
	{
		id = "Purple",
		name = "GREAT ANIMAL",
		chance = 0.23,
		rolls = 4,
		what = "Best of 4 hatches",
		c = Color3.fromRGB(178, 84, 255),
		g = { Color3.fromRGB(255, 150, 244), Color3.fromRGB(186, 78, 255), Color3.fromRGB(94, 48, 236) },
	},
	{
		id = "Gold",
		name = "GOLD RESCUE",
		chance = 0.065,
		rolls = 12,
		what = "Best of 12 hatches",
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
-- Alternate shells are predictable and free. Gold here is a draw tier,
-- distinct from the Golden mutation. No paid boost modifies this schedule.
GiantEggConfig.Forms = {
	Standard = { title = "GIANT", seconds = 0, extra = 0 },
	Ember = { title = "EMBER", seconds = 0, extra = 2, color = Color3.fromRGB(255, 115, 44) },
	Aurora = { title = "AURORA", seconds = 10, extra = 0, color = Color3.fromRGB(83, 255, 219) },
}
function GiantEggConfig.FormOf(period)
	local slot = period % 10
	if slot == 9 then return "Aurora" end
	if slot == 2 or slot == 5 or slot == 8 then return "Ember" end
	return "Standard"
end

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
	return 68_000 + math.clamp(x - 1, 0, #GiantEggConfig.Slots - 1) * 29_000
end

-- A surge is a sequence following twelve server-accepted strikes. The start
-- message only spends charge. It cannot itself deal any damage.
function GiantEggConfig.Strike(member, input, now)
	if type(input) ~= "string" then return nil end
	if member.rushUntil and now > member.rushUntil then member.rushUntil = nil end
	if input == "rush" then
		if member.charge < GiantEggConfig.RushEvery or member.rushUntil then return nil end
		member.charge, member.rushUntil, member.steps = 0, now + 4, 0
		return nil
	end
	if input == "r" or input == "f" then
		if not member.rushUntil or now - member.last < 0.075 then return nil end
		if input == "f" then
			if member.steps < GiantEggConfig.RushHits - 1 then return nil end
			member.rushUntil, member.last = nil, now
			return "finish"
		end
		if member.steps >= GiantEggConfig.RushHits - 1 then return nil end
		member.last, member.steps = now, member.steps + 1
		return "rush"
	end
	if input ~= "hit" and input ~= "s" and input ~= "a" then return nil end
	if now - member.last < 0.16 then return nil end
	member.tokens = math.min(GiantEggConfig.Burst, member.tokens + (now - member.refill) * GiantEggConfig.Rate)
	member.refill = now
	if member.tokens < 1 then return nil end
	member.tokens -= 1
	member.last, member.rushUntil = now, nil
	member.charge = math.min(GiantEggConfig.RushEvery, member.charge + 1)
	if input == "a" and member.since >= GiantEggConfig.AccentGap then
		member.since = 0
		return "accent"
	end
	member.since += 1
	return "hit"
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
function GiantEggConfig.NameOf(key: string, form: string?): string
	return (GiantEggConfig.Forms[form or "Standard"] or GiantEggConfig.Forms.Standard).title .. " " .. string.upper(GiantEggConfig.Names[key] or key) .. " EGG"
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