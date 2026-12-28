local PlotConfig = {}

PlotConfig.PlotCount = 5
PlotConfig.InitialSlots = 10
PlotConfig.MaxSlots = 20

PlotConfig.Upgrades = {
	{ Level = 1, Cost = 0, Slots = 10, ExtraDepth = 0, Theme = "Wood", IncomeBonus = 0 },

	{ Level = 2, Cost = 170_000_000, Slots = 12, ExtraDepth = 4.06, Theme = "Iron", IncomeBonus = 0 },
	{ Level = 3, Cost = 180_000_000_000, Slots = 14, ExtraDepth = 8.12, Theme = "Gold", IncomeBonus = 0 },
	{ Level = 4, Cost = 6.4e16, Slots = 16, ExtraDepth = 12.18, Theme = "Diamond", IncomeBonus = 0 },
	{ Level = 5, Cost = 5.4e22, Slots = 18, ExtraDepth = 16.24, Theme = "Obsidian", IncomeBonus = 0 },
	{ Level = 6, Cost = 1.5e29, Slots = 20, ExtraDepth = 20.3, Theme = "Rainbow", IncomeBonus = 0 },
}

PlotConfig.BackpackCapacity = 50

function PlotConfig.MaxLevel()
	return #PlotConfig.Upgrades
end

PlotConfig.ReleasedMaxLevel = 6
function PlotConfig.ReleasedMax(): number
	return math.min(PlotConfig.ReleasedMaxLevel, #PlotConfig.Upgrades)
end

function PlotConfig.Tier(p: number?)
	local clamped = math.clamp(math.floor(tonumber(p) or 1), 1, #PlotConfig.Upgrades)
	return PlotConfig.Upgrades[clamped]
end

function PlotConfig.MaxExtraDepth()
	return PlotConfig.Upgrades[#PlotConfig.Upgrades].ExtraDepth
end

PlotConfig.PetPickupEnabled = true
return PlotConfig