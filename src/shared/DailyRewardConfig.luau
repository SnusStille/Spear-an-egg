local DailyRewardConfig = {}

DailyRewardConfig.Version = 1
DailyRewardConfig.Cooldown = 86400
DailyRewardConfig.MinPlaytimeForAuto = 300

DailyRewardConfig.AfterComplete = "Finished"

DailyRewardConfig.Days = {
	{
		Day = 1,
		Title = "Cash",
		Sub = "15 min of your income",
		Rarity = "Common",
		Items = { { Kind = "Money", Minutes = 15 } },
	},
	{
		Day = 2,
		Title = "x2 Power",
		Sub = "Double training Power",
		Rarity = "Rare",
		Items = { { Kind = "Boost", Boost = "Power", Minutes = 15 } },
	},
	{
		Day = 3,
		Title = "x2 Luck",
		Sub = "15 minutes",
		Rarity = "Rare",
		Items = { { Kind = "Boost", Boost = "Luck", Minutes = 15 } },
	},
	{
		Day = 4,
		Title = "Cash + x2 Power",
		Sub = "25 min income + 20 min x2",
		Rarity = "Epic",
		Items = { { Kind = "Money", Minutes = 25 }, { Kind = "Boost", Boost = "Power", Minutes = 20 } },
	},

	{
		Day = 5,
		Title = "5 Void Spears",
		Sub = "5 charges  -  x100 Luck",
		Rarity = "Legendary",
		Theme = "Void",
		Items = { { Kind = "VoidCharge", Count = 5 } },
	},
	{
		Day = 6,
		Title = "x2 Luck",
		Sub = "30 minutes",
		Rarity = "Legendary",
		Items = { { Kind = "Boost", Boost = "Luck", Minutes = 30 } },
	},

	{
		Day = 7,
		Title = "x2 Bundle",
		Sub = "Luck + Money + Power  -  30 min",
		Rarity = "Mythic",
		Theme = "Bundle",
		Items = {
			{ Kind = "Boost", Boost = "Luck", Minutes = 30 }, {
				Kind = "Boost",
				Boost = "Money",
				Minutes = 30,
			}, { Kind = "Boost", Boost = "Power", Minutes = 30 },
		},
	},

	{
		Day = 8, Title = "Elemental Twins", Sub = "Exclusive animations & SFX", Perk = "+20% over your best standard spear", Rarity = "Divine",
		Featured = true,
		Items = { { Kind = "Spear", SpearId = "Elemental_Twins" } },
	},
}
DailyRewardConfig.TotalDays = #DailyRewardConfig.Days

DailyRewardConfig.Continuation = {
	Enabled = true,
	Repeat = true,
	Days = {
		{
			Day = 9,
			Title = "Cash",
			Sub = "20 min of your income",
			Rarity = "Common",
			Items = { { Kind = "Money", Minutes = 20 } },
		},
		{
			Day = 10,
			Title = "x2 Power",
			Sub = "20 minutes",
			Rarity = "Rare",
			Items = { { Kind = "Boost", Boost = "Power", Minutes = 20 } },
		},
		{
			Day = 11,
			Title = "x2 Luck",
			Sub = "20 minutes",
			Rarity = "Rare",
			Items = { { Kind = "Boost", Boost = "Luck", Minutes = 20 } },
		},
		{
			Day = 12,
			Title = "Cash + x2 Power",
			Sub = "30 min income + 20 min x2",
			Rarity = "Epic",
			Items = { { Kind = "Money", Minutes = 30 }, { Kind = "Boost", Boost = "Power", Minutes = 20 } },
		},
		{
			Day = 13,
			Title = "3 Void Spears",
			Sub = "3 charges  -  x100 Luck",
			Rarity = "Legendary",
			Theme = "Void",
			Items = { { Kind = "VoidCharge", Count = 3 } },
		},
		{
			Day = 14,
			Title = "x2 Cash",
			Sub = "30 minutes",
			Rarity = "Epic",
			Items = { { Kind = "Boost", Boost = "Money", Minutes = 30 } },
		},
		{
			Day = 15,
			Title = "x2 Luck",
			Sub = "30 minutes",
			Rarity = "Legendary",
			Items = { { Kind = "Boost", Boost = "Luck", Minutes = 30 } },
		},
		{
			Day = 16,
			Title = "x2 Bundle",
			Sub = "Luck + Money + Power  -  45 min",
			Rarity = "Mythic",
			Theme = "Bundle",
			Items = {
				{ Kind = "Boost", Boost = "Luck", Minutes = 45 }, {
					Kind = "Boost",
					Boost = "Money",
					Minutes = 45,
				}, { Kind = "Boost", Boost = "Power", Minutes = 45 },
			},
		},
	},
}
DailyRewardConfig.MaxClaimDays = 100_000

function DailyRewardConfig.ContinuationLength()
	local continuation = DailyRewardConfig.Continuation
	return if type(continuation) == "table" and type(continuation.Days) == "table" then #continuation.Days else 0
end

function DailyRewardConfig.ContinuationActive(): boolean
	local continuation = DailyRewardConfig.Continuation
	if DailyRewardConfig.ContinuationLength() == 0 then return false end
	if continuation.Enabled == true then return true end
	return game:GetService("RunService"):IsStudio()
		and game:GetService("ReplicatedStorage"):GetAttribute("DebugDailyContinuation") == true
end

function DailyRewardConfig.TemplateDay(key: number)
	local totalDays = DailyRewardConfig.TotalDays
	local continuationLength = DailyRewardConfig.ContinuationLength()
	if totalDays >= key or continuationLength == 0 or not DailyRewardConfig.Continuation.Repeat then
		return key
	end
	return totalDays + (key - totalDays - 1) % continuationLength + 1
end

function DailyRewardConfig.LastDay()
	if not DailyRewardConfig.ContinuationActive() then return DailyRewardConfig.TotalDays end
	if DailyRewardConfig.Continuation.Repeat then return DailyRewardConfig.MaxClaimDays end
	return DailyRewardConfig.TotalDays + DailyRewardConfig.ContinuationLength()
end

DailyRewardConfig.OwnedSpearSubstitute = { { Kind = "Money", Minutes = 60 }, { Kind = "VoidCharge", Count = 5 } }

function DailyRewardConfig.Get(key: number)
	if key <= DailyRewardConfig.TotalDays then return DailyRewardConfig.Days[key] end
	if DailyRewardConfig.ContinuationLength() == 0 then return nil end
	return DailyRewardConfig.Continuation.Days[DailyRewardConfig.TemplateDay(key) - DailyRewardConfig.TotalDays]
end

function DailyRewardConfig.IsReady(p: number): boolean
	if DailyRewardConfig.TotalDays < p and not DailyRewardConfig.ContinuationActive() then
		return false
	end
	local result = DailyRewardConfig.Get(p)
	if not result then return false end
	local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
	for _, item in ipairs(result.Items) do
		if item.Kind == "Creature" then
			if type(item.PetId) ~= "string" or type(item.Visual) ~= "string" then return false end
			local PetConfig = require(Shared:WaitForChild("PetConfig"))
			local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
			if not PetConfig.Get(item.PetId) or not MutationConfig.IsVisual(item.Visual) or item.Visual == "Normal" then
				return false
			end
		elseif item.Kind == "Spear" then
			if type(item.SpearId) ~= "string" then return false end
			local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
			if not SpearCatalog.Get(item.SpearId) then return false end
		elseif item.Kind ~= "Money" and item.Kind ~= "Boost" and item.Kind ~= "VoidCharge" then
			return false
		end
	end
	return true
end

function DailyRewardConfig.MoneyFor(p: number, p2: number, p3: number)
	local LuckySpinConfig = require(
		game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LuckySpinConfig")
	)
	return LuckySpinConfig.CashFor(p * 60, p2, p3)
end

DailyRewardConfig.BoostMult = { Power = 2, Luck = 2, Money = 2 }
DailyRewardConfig.MaxBoostSeconds = 86400

return DailyRewardConfig