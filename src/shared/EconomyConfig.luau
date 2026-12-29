local ZoneConfig = require(script.Parent:WaitForChild("ZoneConfig"))
local MapConfig = require(script.Parent:WaitForChild("MapConfig"))
local PlotConfig = require(script.Parent:WaitForChild("PlotConfig"))

local EconomyConfig = {}
EconomyConfig.Version = 2

local function roundSig(p: number, sigDigits: number): number
	if p <= 0 or p ~= p or p == math.huge then return p end
	local v = math.floor(math.log10(p)) - sigDigits + 1
	local v2 = 10 ^ v
	return math.floor(p / v2 + 0.5) * v2
end
EconomyConfig.RoundSig = roundSig

EconomyConfig.Leveling = {
	XPBase = 16, -- pacing pass 2026-12-28: player leveling ~2x slower (was 8)
	XPLevelExponent = 1.35,
	XPGrowth = 1.03,
	PowerBase = 3,
	PowerGrowth = 1.2,
}

function EconomyConfig.XPToNext(x: number): number
	local clamped = math.max(1, math.floor(x))
	local leveling = EconomyConfig.Leveling
	return math.max(
		1,
		math.floor(leveling.XPBase * clamped ^ leveling.XPLevelExponent * leveling.XPGrowth ^ (clamped - 1))
	)
end

function EconomyConfig.PowerForLevelUp(x: number): number
	local clamped = math.max(1, math.floor(x))
	local leveling = EconomyConfig.Leveling
	return math.floor(leveling.PowerBase * leveling.PowerGrowth ^ (clamped - 1) + clamped)
end

function EconomyConfig.PowerAtLevel(x: number)
	local sum = 0
	for i = 1, math.max(1, math.floor(x)) - 1 do
		sum += EconomyConfig.PowerForLevelUp(i)
	end
	return sum
end

local oldOf = { 1, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60 }
EconomyConfig.Machine = {
	MaxLevel = 18,
	OldMaxLevel = 60,
	FirstCost = 25,
	OldOf = oldOf,
	Interval = 0.78,

	ThrowInterval = if workspace:GetAttribute("Dimension") == "Corruption" then 0.4 else 0.5,
	RewardInterval = 0.6,
	XPBase = 1,
	XPGrowth = 1.6,
	CostBase = 60,
	CostGrowth = 3.1,
	CostAccel = 1.03,
	PriceSigDigits = 3,

	Names = {
		{ From = 1, Name = "Wooden Trainer" }, { From = 5, Name = "Reinforced Trainer" },
		{ From = 10, Name = "Iron Trainer" },
		{ From = 15, Name = "Steel Trainer" }, { From = 20, Name = "Gold Trainer" },
		{ From = 25, Name = "Diamond Trainer" },
		{ From = 30, Name = "Obsidian Trainer" }, { From = 35, Name = "Titan Trainer" },
		{ From = 40, Name = "Mythic Trainer" },
		{ From = 45, Name = "Celestial Trainer" }, { From = 50, Name = "Cosmic Trainer" },
		{ From = 55, Name = "Infinity Trainer" },
		{ From = 60, Name = "Singularity Trainer" }, { From = 65, Name = "Quantum Trainer" },
		{ From = 70, Name = "Eternity Trainer" },
		{ From = 75, Name = "Andromeda Trainer" }, { From = 80, Name = "Omniverse Trainer" },
		{ From = 85, Name = "Riftbreaker Trainer" },
	},
}
local function oldXP(x: number): number
	local machine = EconomyConfig.Machine
	return math.max(1, math.floor(machine.XPBase * machine.XPGrowth ^ (x - 1)))
end
local function oldCost(limit: number)
	local machine = EconomyConfig.Machine
	if limit <= 1 then return 0 end
	local costBase = machine.CostBase
	for i = 3, limit do
		costBase *= machine.CostGrowth * machine.CostAccel ^ (i - 3)
	end
	return roundSig(costBase, machine.PriceSigDigits)
end

EconomyConfig.MachineCostV2 = {
	25, 600, 8000, 220000, 3000000, 30000000, 400000000, 8000000000, 170000000000,
	220000000000000, 6e18, 2.2e22, 7e24, 6.500001e27, 3e31, 6e34, 1.8e35, 2.5e35,
}

EconomyConfig.MachineXPV2 = {
	6, 14, 35, 85, 200, 480, 1150, 2750, 6600,
	15_900, 38_000, 91_300, 219_000, 525_000, 1_260_000, 3_020_000, 7_250_000, 17_400_000,
}

function EconomyConfig.MachineXP(p: number)
	local machine = EconomyConfig.Machine
	local clamped = math.clamp(math.floor(tonumber(p) or 1), 1, machine.MaxLevel)
	return EconomyConfig.MachineXPV2[clamped]
end

EconomyConfig.ProposedEconomy = false
EconomyConfig.ProposedMachineCosts = {}

function EconomyConfig.MachineCost(x: number)
	local machine = EconomyConfig.Machine
	local v = math.floor(x)
	if v < 1 then return 0 end
	if v == 1 then return machine.FirstCost end
	v = math.min(v, machine.MaxLevel)

	if EconomyConfig.ProposedEconomy then return EconomyConfig.ProposedMachineCosts[v] end
	return EconomyConfig.MachineCostV2[v]
end

function EconomyConfig.MachineName(x: number)
	local clamped = math.clamp(math.floor(x), 1, #EconomyConfig.Machine.Names)
	return EconomyConfig.Machine.Names[clamped].Name
end

function EconomyConfig.MachineLevelFromOld(x: number)
	local foundIndex = 1
	for i, v in ipairs(oldOf) do
		if v <= x then foundIndex = i end
	end
	return foundIndex
end

EconomyConfig.Worlds = {
	BaseDistance = 60,
	FirstRequirement = 30,
	RequirementRatio = 4.2,
	RatioGrowth = 1.1,

	Overrides = {
		Forest = 36,
		Desert = 120,
		Volcano = 470,
		Savanna = 6700,
		Jungle = 3_000_000,
		Lagoon = 7_100_000_000,
		Frostpeak = 810_000_000_000,
		Primeval = 13_000_000_000_000,
		Abyss = 1800000000000000,
		JadeRuins = 2.6e16,
		Paradise = 6.1e18,
		Umbral = 3e22,
		Wasteland = 1.2e25,
		Celestial = 5e27,
		ShatteredReality = 5e30,
	},
	FieldEnd = 2e33,

	EndPower = { Paradise = 1.5e20 },
}
local list = {}

local Worlds = EconomyConfig.Worlds
local requirementRatio = Worlds.RequirementRatio
local firstRequirement = Worlds.FirstRequirement
list[1] = 0
for i = 2, #ZoneConfig.Zones do
	local id = ZoneConfig.Zones[i].Id
	list[i] = Worlds.Overrides[id] or roundSig(firstRequirement, 2)
	firstRequirement *= requirementRatio
	requirementRatio *= Worlds.RatioGrowth
end
local fieldEnd = Worlds.FieldEnd or roundSig(firstRequirement, 2)
function EconomyConfig.WorldPowerRequirement(id: string)
	for i, zone in ipairs(ZoneConfig.Zones) do
		if zone.Id == id then return list[i] end
	end
	return math.huge
end

function EconomyConfig.FieldEndPower()
	return fieldEnd
end

EconomyConfig.UnlockRating = "GOOD!"
local v
function EconomyConfig.UnlockFactor()
	if v then return v end
	local v2 = 4 / 3
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("ThrowConfig"))
	end)
	if success and type(result) == "table" and type(result.MeterRatings) == "table" then
		local powerBonusNormalize = tonumber(result.PowerBonusNormalize) or 2
		for _, meterRating in ipairs(result.MeterRatings) do
			if meterRating.Text == EconomyConfig.UnlockRating and tonumber(meterRating.Bonus) then
				v2 = math.max(1, powerBonusNormalize / (1 + meterRating.Bonus))
			end
		end
	end
	v = v2
	return v2
end
local function ceilSig(p: number, x: number)
	if p <= 0 or p ~= p or p == math.huge then return p end
	local v = 10 ^ (math.floor(math.log10(p)) - x + 1)
	local v2 = math.ceil(p * 0.999999999 / v) * v

	if v2 >= 1000000000000000 then v2 *= 1.000000001 end
	return v2
end
local byId = {}
function EconomyConfig.WorldUnlockPower(id: string)
	local entry = byId[id]
	if entry then return entry end
	local worldPowerRequirement = EconomyConfig.WorldPowerRequirement(id)
	local v
	if worldPowerRequirement <= 0 or worldPowerRequirement == math.huge then
		v = worldPowerRequirement
	else
		v = ceilSig(worldPowerRequirement * EconomyConfig.UnlockFactor(), 2)
	end
	byId[id] = v
	return v
end

function EconomyConfig.DistanceForPower(p: number)
	local clamped = math.max(0, if p == p then p else 0)
	local zones = ZoneConfig.Zones
	local baseDistance = EconomyConfig.Worlds.BaseDistance
	if #zones < 2 or clamped <= list[2] then
		local distance = if #zones >= 2 then zones[2].StartDistance else MapConfig.FieldEndDistance
		return baseDistance + (distance - baseDistance) * clamped / math.max(1, list[2] or 1)
	end
	for i = 2, #zones do
		local item = list[i]
		local item2 = list[i + 1] or fieldEnd
		local min = math.min(item2, (EconomyConfig.Worlds.EndPower or {})[zones[i].Id] or item2)
		local startDistance = zones[i].StartDistance
		local distance = if zones[i + 1] then zones[i + 1].StartDistance else MapConfig.FieldEndDistance
		if min > clamped then
			return startDistance + (distance - startDistance) * math.log(clamped / item) / math.log(min / item)
		end
		if item2 > clamped then return distance - 0.5 end
	end
	return MapConfig.FieldEndDistance
end

EconomyConfig.Income = {
	Base = 4,
	WorldMultiplier = 19,

	RarityMultiplier = {
		Common = 1,
		Rare = 2,
		Epic = 4,
		Legendary = 8,
		Mythic = 18,
		Secret = 40,
		Divine = 90,
		Cosmic = 200,
	},
	WorldBase = {
		4, 100, 800, 4000, 100000, 4000000, 400000000, 40000000000,
		4000000000000, 1000000000000000, 3e17, 3e20, 3e23, 3e26, 1e30, 1e33,
	},
	SameRarityBonus = 1.35,
	SigDigits = 3,
	TickSeconds = 1,
}

local function worldIndex(id: string)
	for i, zone in ipairs(ZoneConfig.Zones) do
		if zone.Id == id then return i end
	end
	return 1
end

function EconomyConfig.PetIncome(id: string, p: number, key: string, list)
	local income = EconomyConfig.Income
	local worldIndex2 = worldIndex(id)
	local v
	if income.WorldBase and income.WorldBase[worldIndex2] then
		v = income.WorldBase[worldIndex2]
	else
		v = income.Base * income.WorldMultiplier ^ (worldIndex2 - 1)
	end
	local v2 = v * (income.RarityMultiplier[key] or 1)
	if list and p > 1 and list[p - 1] == key then v2 *= income.SameRarityBonus end
	-- Pacing pass 2026-12-28: pet money income halved (grind goal).
	return roundSig(v2 * 0.5, income.SigDigits)
end

function EconomyConfig.PlotIncomeMultiplier(p: number?)
	local incomeBonus = tonumber(PlotConfig.Tier(p).IncomeBonus) or 0
	if incomeBonus ~= incomeBonus or incomeBonus < 0 or incomeBonus == math.huge then
		incomeBonus = 0
	end
	return 1 + incomeBonus
end

function EconomyConfig.IncomeRate(list, p: number?)
	local list2 = {}
	for _, item in ipairs(list) do
		if type(item) == "number" and item == item and item > 0 and item < math.huge then
			table.insert(list2, item)
		end
	end
	table.sort(list2, function(a, b) return a > b end)
	local sum = 0
	for i = 1, math.min(#list2, PlotConfig.Tier(p).Slots) do
		sum += list2[i]
	end
	return sum * EconomyConfig.PlotIncomeMultiplier(p)
end

EconomyConfig.Sell = {
	IncomeSeconds = 60,
	Min = 10,
	ConfirmRarities = { Legendary = true, Mythic = true, Secret = true, Divine = true, Cosmic = true },
}
function EconomyConfig.SellPrice(value: number)
	local sell = EconomyConfig.Sell
	return roundSig(math.max(sell.Min, (value or 0) * sell.IncomeSeconds), 3)
end

EconomyConfig.Rarity = {
	BaseChance = {
		Common = 65,
		Rare = 24,
		Epic = 8.7,
		Legendary = 2,
		Mythic = 0.3,
		Secret = 0.02,
		Divine = 0.004,
		Cosmic = 0.001,
	},
	Order = {
		Common = 1,
		Rare = 2,
		Epic = 3,
		Legendary = 4,
		Mythic = 5,
		Secret = 6,
		Divine = 7,
		Cosmic = 8,
	},
	MaxOrder = 5,

	Exclusive = {
		Secret = { Exp = 0.8, Max = 0.05 },
		Divine = { Exp = 0.8, Max = 0.015 },
		Cosmic = {
			Exp = 0.8,
			Max = 0.003,
		},
	},
	LuckExponent = {},

	WorldLuck = {
		Meadow = 1,
		Forest = 10,
		Desert = 100,
		Volcano = 1000,
		Savanna = 10000,
		Jungle = 100_000,
		Lagoon = 1_000_000,
		Frostpeak = 10_000_000,
		Primeval = 100_000_000,
		Abyss = 1_000_000_000,
		JadeRuins = 10_000_000_000,
		Paradise = 100_000_000_000,
		Umbral = 1_000_000_000_000,
		Wasteland = 10_000_000_000_000,
		Celestial = 100_000_000_000_000,
		ShatteredReality = 1000000000000000,
	},

	WorldLuckExponent = {
		Common = 0,
		Rare = 0.25,
		Epic = 0.5,
		Legendary = 0.75,
		Mythic = 1,
		Secret = 1,
		Divine = 1,
		Cosmic = 1,
	},
}
function EconomyConfig.LuckWeightMultiplier(p: number, p2: number, p3: number): number
	if p <= 1 or p3 <= 1 then return 1 end
	return p ^ ((p2 - 1) / (p3 - 1))
end

return EconomyConfig