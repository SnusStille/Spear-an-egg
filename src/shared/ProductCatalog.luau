local parent = script.Parent
local RobuxShopConfig = require(parent:WaitForChild("RobuxShopConfig"))
local LuckySpinConfig = require(parent:WaitForChild("LuckySpinConfig"))
local VoidSpearConfig = require(parent:WaitForChild("VoidSpearConfig"))
local OfflineIncomeConfig = require(parent:WaitForChild("OfflineIncomeConfig"))

local ProductCatalog = {}

-- Paid sales stay OFF until every product/pass below has been recreated
-- under the Stilledev universe and its receipt handler is implemented
-- and tested (see ShopService.ProcessReceipt and docs/PUBLISHING.md).
-- Several kinds (cash/power packs, potions, rift eggs, machine, gifts)
-- still have no grant handler, and the IDs here belong to the previous
-- owner's universe.
ProductCatalog.PaidEnabled = false

ProductCatalog.ProductIds = {
	Cash1 = 3737034810,
	Cash2 = 3737034825,
	Cash3 = 3737034834,
	Cash4 = 3737034843,
	Power1 = 3737034854,
	Power2 = 3737034859,
	Power3 = 3737034873,
	RiftEgg1 = 3737034917,
	RiftEgg3 = 3737034929,
	RiftEgg10 = 3737034934,
	RiftEgg50 = 3737034951,
	MachineLevel = 3737034964,
	TrainingPotion = 3739620815,
	LuckPotion = 3739621092,
}

ProductCatalog.PassIds = { x2Cash = 2098507461, x2Power = 2098849424, x2Luck = 2099125523 }

ProductCatalog.MachineRobux = 49

ProductCatalog.MachineRobuxMaxLevel = 13

ProductCatalog.MachineMaxNote = "Robux upgrades go up to Lv. 13. If your machine is already Lv. 13 or higher when this completes, you get 15 minutes of your income in cash instead (minimum $2,500)."
function ProductCatalog.MachineMaxCash(p: number?): number
	local v = tonumber(p) or 0
	if v ~= v or v < 0 or v == math.huge then v = 0 end
	return math.max(2500, math.floor(v * 15 * 60))
end

local items = {}
local dict = {}
local function add(p)
	table.insert(items, p)
	dict[p.Key] = p
end

for _, pass in ipairs(RobuxShopConfig.Passes) do
	add({
		Key = pass.Id, Kind = "Pass", Name = pass.Name, Robux = pass.Robux, Id = ProductCatalog.PassIds[pass.Id] or 0, Pass = true,
		Random = pass.Id == "x2Luck",
	})
end
for _, cashPack in ipairs(RobuxShopConfig.CashPacks) do
	add({
		Key = cashPack.Id,
		Kind = "Cash",
		Name = "Cash Pack " .. cashPack.Id:sub(-1),
		Robux = cashPack.Robux,
		Id = ProductCatalog.ProductIds[cashPack.Id] or 0,
		Pass = false,
		Random = false,
		Pct = cashPack.Pct,
	})
end
for _, powerPack in ipairs(RobuxShopConfig.PowerPacks) do
	add({
		Key = powerPack.Id,
		Kind = "Power",
		Name = "Power Pack " .. powerPack.Id:sub(-1),
		Robux = powerPack.Robux,
		Id = ProductCatalog.ProductIds[powerPack.Id] or 0,
		Pass = false,
		Random = false,
		Pct = powerPack.Pct,
	})
end
for _, price in ipairs(RobuxShopConfig.RiftVault.Prices) do
	local key = "RiftEgg" .. price.Count
	add({
		Key = key, Kind = "RiftEgg", Name = ("Rift Egg x%d"):format(price.Count), Robux = price.Robux, Id = ProductCatalog.ProductIds[key]
			or 0,
		Pass = false, Random = true, Count = price.Count,
		Retired = RobuxShopConfig.RiftVault.Retired == true,
	})
end
local namesById = {}
for _, creature in ipairs(RobuxShopConfig.RiftVault.Creatures or {}) do
	namesById[creature.Id] = creature.Name
end
for _, creature in ipairs(RobuxShopConfig.Exclusives.Creatures) do
	add({
		Key = creature.Key, Kind = "Exclusive", Name = "Exclusive Creature: "
			.. (namesById[creature.PetId] or creature.PetId),
		Robux = creature.Robux, Id = creature.ProductId or 0, Pass = false, Random = false,
		PetId = creature.PetId, Bonus = creature.Bonus or RobuxShopConfig.Exclusives.Bonus,
	})
end
add({
	Key = "MachineLevel",
	Kind = "Machine",
	Name = "Machine Upgrade (next level)",
	Robux = ProductCatalog.MachineRobux,
	Id = ProductCatalog.ProductIds.MachineLevel,
	Pass = false,
	Random = false,
})

ProductCatalog.PotionSeconds = 900
add({
	Key = "TrainingPotion",
	Kind = "Potion",
	Name = "Training Potion",
	Robux = 9,
	Id = ProductCatalog.ProductIds.TrainingPotion,
	Pass = false,
	Random = false,
	Boost = "Power",
	Seconds = ProductCatalog.PotionSeconds,
})
add({
	Key = "LuckPotion",
	Kind = "Potion",
	Name = "Luck Potion",
	Robux = 9,
	Id = ProductCatalog.ProductIds.LuckPotion,
	Pass = false,
	Random = true,
	Boost = "LuckP",
	Seconds = ProductCatalog.PotionSeconds,
})
for _, product in ipairs(LuckySpinConfig.Products) do
	add({
		Key = product.Key, Kind = "Spin", Name = ("Lucky Spin x%d"):format(product.Spins), Robux = product.Robux, Id = product.ProductId, Pass = false,
		Random = true, Spins = product.Spins, Owner = "LuckySpin",
		Retired = LuckySpinConfig.PaidSales == false,
	})
end
for _, product in ipairs(VoidSpearConfig.Products) do
	if product.Robux > 0 then
		add({
			Key = "VoidIntro" .. product.Tier,
			Kind = "VoidIntro",
			Name = "Void Spear",
			Robux = product.Robux,
			Id = product.ProductId,
			Pass = false,
			Random = true,
			Count = 1,
			Owner = "VoidSpear",
		})
	end
end
for _, bundle in ipairs(VoidSpearConfig.Bundles) do
	add({
		Key = bundle.Id,
		Kind = "VoidBundle",
		Name = ("Void Spears x%d"):format(bundle.Count),
		Robux = bundle.Robux,
		Id = bundle.ProductId,
		Pass = false,
		Random = true,
		Count = bundle.Count,
		Owner = "VoidSpear",
	})
end
add({
	Key = "OfflineX2",
	Kind = "OfflineX2",
	Name = "x2 Offline Cash",
	Robux = OfflineIncomeConfig.DoublePriceRobux,
	Id = OfflineIncomeConfig.DoubleProductId,
	Pass = false,
	Random = false,
	Owner = "OfflineIncome",
})

for _, price in ipairs(RobuxShopConfig.FeaturedEgg.Prices) do
	add({
		Key = "MysteryEgg" .. price.Count,
		Kind = "Blocked",
		Name = ("Mystery Egg x%d"):format(price.Count),
		Robux = price.Robux,
		Id = 0,
		Pass = false,
		Random = true,
		Count = price.Count,
		Blocked = "Contents and odds not decided",
	})
end
for _, price in ipairs(RobuxShopConfig.LimitedEgg.Prices) do
	add({
		Key = "RainbowEgg" .. price.Count,
		Kind = "Blocked",
		Name = ("Rainbow Egg x%d"):format(price.Count),
		Robux = price.Robux,
		Id = 0,
		Pass = false,
		Random = true,
		Count = price.Count,
		Blocked = "Contents and odds not decided",
	})
end
add({
	Key = "StarterPack",
	Kind = "StarterPack",
	Name = "Starter Pack",
	Robux = RobuxShopConfig.StarterPack.Robux,
	Id = tonumber(RobuxShopConfig.StarterPack.ProductId) or 0,
	Pass = false,
	Random = true,
})

ProductCatalog.GiftIds = {
	Gift_x2Cash = 3737035186,
	Gift_x2Power = 3737035197,
	Gift_x2Luck = 3737035207,
	Gift_Cash1 = 3737035218,
	Gift_Cash2 = 3737035226,
	Gift_Cash3 = 3737035233,
	Gift_Cash4 = 3737035241,
	Gift_Power1 = 3737035320,
	Gift_Power2 = 3737035325,
	Gift_Power3 = 3737035341,
	Gift_RiftEgg1 = 3737035349,
	Gift_RiftEgg3 = 3737035363,
	Gift_RiftEgg10 = 3737035379,
	Gift_RiftEgg50 = 3737035396,
	Gift_Spin1 = 3737035475,
	Gift_Spin3 = 3737035484,
	Gift_VIP = 3752904754,
	Gift_AutoSkip = 3752904773,
	Gift_AutoTrain = 3752904797,
	Gift_TrainingPotion = 3752904814,
	Gift_LuckPotion = 3752904831,
	Gift_x2Speed = 3753797466,
	Gift_VoidBundle3 = 3737035493,
	Gift_VoidBundle8 = 3737035505,
	Gift_VoidBundle30 = 3737035511,
	Gift_VoidBundle50 = 3737035517,
}

local kindSet = {
	Pass = true,
	Cash = true,
	Power = true,
	RiftEgg = true,
	Spin = true,
	VoidBundle = true,
	Potion = true,
	AutoTrain = true,
}

function ProductCatalog.GiftKey(value)
	if type(value) ~= "string" then return nil end
	local text = "Gift_" .. value
	return if dict[text] then text else nil
end

ProductCatalog.AutoSkipPassId = 2109563035
ProductCatalog.AutoSkipRobux = 199
add({
	Key = "AutoSkip",
	Kind = "Pass",
	Name = "Quick Hatch",
	Robux = ProductCatalog.AutoSkipRobux,
	Id = ProductCatalog.AutoSkipPassId,
	Pass = true,
	Random = false,
})

local VipConfig = require(parent:WaitForChild("VipConfig"))
add({
	Key = "VIP",
	Kind = "Pass",
	Name = "VIP",
	Robux = VipConfig.Fallback(),
	Id = VipConfig.PassId,
	Pass = true,
	Random = false,
})

ProductCatalog.AutoTrainPassId = 0

ProductCatalog.AutoTrainProductId = 3747138413
ProductCatalog.AutoTrainRobux = 199
add({
	Key = "AutoTrain",
	Kind = "AutoTrain",
	Name = "Auto Train",
	Robux = ProductCatalog.AutoTrainRobux,
	Id = ProductCatalog.AutoTrainProductId,
	Pass = false,
	Random = false,
})

ProductCatalog.SpeedPassId = 2134049130
ProductCatalog.SpeedRobux = 249
add({
	Key = "x2Speed",
	Kind = "Pass",
	Name = "x2 Training Speed",
	Robux = ProductCatalog.SpeedRobux,
	Id = ProductCatalog.SpeedPassId,
	Pass = true,
	Random = false,
})

for _, v in ipairs(table.clone(items)) do
	if kindSet[v.Kind] then
		local key = "Gift_" .. v.Key
		add({
			Key = key, Kind = "Gift", Name = "Gift: " .. v.Name, Robux = v.Robux, Id = ProductCatalog.GiftIds[key] or 0, Pass = false,
			Random = v.Random, Base = v.Key, Count = v.Count, Spins = v.Spins, Pct = v.Pct, Retired = v.Retired,
		})
	end
end

local rainbow = require(script.Parent:WaitForChild("TrainingBubbleConfig")).Paid.Rainbow
add({
	Key = "TrainX50", Kind = "TrainBubble", Name = "x50 Training Power", Robux = rainbow.Robux or 9, Id = tonumber(rainbow.ProductId)
		or 0,
	Pass = false, Random = false,
	Count = rainbow.Mult or 50,
})
ProductCatalog.Items = items
function ProductCatalog.Get(value)
	return if type(value) == "string" then dict[value] else nil
end
function ProductCatalog.ByProductId(id: number)
	if type(id) ~= "number" or id == 0 then return nil end
	for _, item in ipairs(items) do
		if not item.Pass and item.Id == id then return item end
	end
	return nil
end
function ProductCatalog.ByPassId(id: number)
	if type(id) ~= "number" or id == 0 then return nil end
	for _, item in ipairs(items) do
		if item.Pass and item.Id == id then return item end
	end
	return nil
end

function ProductCatalog.RiftOdds()
	local result = {}
	for _, creature in ipairs(RobuxShopConfig.RiftVault.Creatures) do
		table.insert(result, { Id = creature.Id, Chance = creature.Chance, Bonus = creature.Bonus })
	end
	return result
end

return ProductCatalog