local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local parent = script.Parent
local RobuxShopConfig = require(parent:WaitForChild("RobuxShopConfig"))
local LuckySpinConfig = require(parent:WaitForChild("LuckySpinConfig"))
local VoidSpearConfig = require(parent:WaitForChild("VoidSpearConfig"))
local OfflineIncomeConfig = require(parent:WaitForChild("OfflineIncomeConfig"))

local ProductCatalog = {}

ProductCatalog.PaidEnabled = ShopBindings.PassCheckout

ProductCatalog.ProductIds = {
	Cash1 = ShopBindings.Products.Cash1,
	Cash2 = ShopBindings.Products.Cash2,
	Cash3 = ShopBindings.Products.Cash3,
	Cash4 = ShopBindings.Products.Cash4,
	Power1 = ShopBindings.Products.Power1,
	Power2 = ShopBindings.Products.Power2,
	Power3 = ShopBindings.Products.Power3,
	RiftEgg1 = ShopBindings.Products.RiftEgg1,
	RiftEgg3 = ShopBindings.Products.RiftEgg3,
	RiftEgg10 = ShopBindings.Products.RiftEgg10,
	RiftEgg50 = ShopBindings.Products.RiftEgg50,
	MachineLevel = ShopBindings.Products.MachineLevel,
	TrainingPotion = ShopBindings.Products.TrainingPotion,
	LuckPotion = ShopBindings.Products.LuckPotion,
}

ProductCatalog.PassIds = { x2Cash = ShopBindings.Passes.x2Cash, x2Power = ShopBindings.Passes.x2Power, x2Luck = ShopBindings.Passes.x2Luck }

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
	Gift_x2Cash = ShopBindings.Products.Gift_x2Cash,
	Gift_x2Power = ShopBindings.Products.Gift_x2Power,
	Gift_x2Luck = ShopBindings.Products.Gift_x2Luck,
	Gift_Cash1 = ShopBindings.Products.Gift_Cash1,
	Gift_Cash2 = ShopBindings.Products.Gift_Cash2,
	Gift_Cash3 = ShopBindings.Products.Gift_Cash3,
	Gift_Cash4 = ShopBindings.Products.Gift_Cash4,
	Gift_Power1 = ShopBindings.Products.Gift_Power1,
	Gift_Power2 = ShopBindings.Products.Gift_Power2,
	Gift_Power3 = ShopBindings.Products.Gift_Power3,
	Gift_RiftEgg1 = ShopBindings.Products.Gift_RiftEgg1,
	Gift_RiftEgg3 = ShopBindings.Products.Gift_RiftEgg3,
	Gift_RiftEgg10 = ShopBindings.Products.Gift_RiftEgg10,
	Gift_RiftEgg50 = ShopBindings.Products.Gift_RiftEgg50,
	Gift_Spin1 = ShopBindings.Products.Gift_Spin1,
	Gift_Spin3 = ShopBindings.Products.Gift_Spin3,
	Gift_VIP = ShopBindings.Products.Gift_VIP,
	Gift_AutoSkip = ShopBindings.Products.Gift_AutoSkip,
	Gift_AutoTrain = ShopBindings.Products.Gift_AutoTrain,
	Gift_TrainingPotion = ShopBindings.Products.Gift_TrainingPotion,
	Gift_LuckPotion = ShopBindings.Products.Gift_LuckPotion,
	Gift_x2Speed = ShopBindings.Products.Gift_x2Speed,
	Gift_VoidBundle3 = ShopBindings.Products.Gift_VoidBundle3,
	Gift_VoidBundle8 = ShopBindings.Products.Gift_VoidBundle8,
	Gift_VoidBundle30 = ShopBindings.Products.Gift_VoidBundle30,
	Gift_VoidBundle50 = ShopBindings.Products.Gift_VoidBundle50,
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

ProductCatalog.AutoSkipPassId = ShopBindings.Passes.AutoSkip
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

ProductCatalog.AutoTrainPassId = ShopBindings.Passes.AutoTrain

ProductCatalog.AutoTrainProductId = ShopBindings.Products.AutoTrain
ProductCatalog.AutoTrainRobux = 199
add({
	Key = "AutoTrain",
	Kind = "Pass",
	Name = "Auto Train",
	Robux = ProductCatalog.AutoTrainRobux,
	Id = ProductCatalog.AutoTrainPassId,
	Pass = true,
	Random = false,
})

-- Only finish old receipts if an earlier product mapping has been retained.
if ProductCatalog.AutoTrainProductId > 0 then
	add({
		Key = "LegacyAutoTrain", Kind = "AutoTrain", Name = "Auto Train", Robux = ProductCatalog.AutoTrainRobux,
		Id = ProductCatalog.AutoTrainProductId, Pass = false, Retired = true,
	})
end

ProductCatalog.SpeedPassId = ShopBindings.Passes.x2Speed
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
-- One independent roll per egg. Integer weights in tenths of a percent
-- are also the source of the pre-purchase odds. Fixed species odds, independent base-size and visual rolls.
ProductCatalog.SantaPets = {
	{ Id = "SantaLobo", Name = "Lobo", Weight = 390 },
	{ Id = "SantaGolem", Name = "Christmas Golem", Weight = 240 },
	{ Id = "SantaTree", Name = "Christmas Tree", Weight = 180 },
	{ Id = "SantaCervoclop", Name = "Cervoclop", Weight = 120 },
	{ Id = "SantaKrampus", Name = "Krampus", Weight = 65 },
	{ Id = "SantaCrystalDragon", Name = "Crystal Dragon", Weight = 5 },
}
-- Match each pre-TEST 22 sealed slot to its seasonal replacement.
-- Apply this map only inside the paid egg queue, never to ordinary catches.
local legacySlots = { Frostpeak_1=1, Frostpeak_2=2, Frostpeak_3=3, Frostpeak_4=4, Frostpeak_5=5, Abyss_6=6 }
function ProductCatalog.SantaReward(id)
	local index = legacySlots[id]
	if index then return ProductCatalog.SantaPets[index].Id end
	for _, pet in ProductCatalog.SantaPets do
		if pet.Id == id then return id end
	end
	return nil
end
function ProductCatalog.SantaRoll(n)
	if n < 1 or n > 1000 or n % 1 ~= 0 then return nil end
	for _, pet in ProductCatalog.SantaPets do
		n -= pet.Weight
		if n <= 0 then return pet end
	end
	return nil
end
ProductCatalog.SantaPacks = {}
for _, offer in { { 1, 80 }, { 3, 200 }, { 10, 640 }, { 50, 2800 } } do
	local key = "SantaEgg" .. offer[1]
	local item = {
		Key = key, Kind = "SantaEgg", Name = "Santa Egg x" .. offer[1], Robux = offer[2],
		Id = ShopBindings.Products[key] or 0, Pass = false, Random = true, Count = offer[1],
	}
	add(item)
	table.insert(ProductCatalog.SantaPacks, item)
end

-- Deterministic rewards with a server grant path. Shared by the shop and checkout.
function ProductCatalog.Supported(item)
	if not item or item.Retired or item.Random then return false end
	if item.Pass then
		return item.Key == "x2Cash" or item.Key == "x2Power" or item.Key == "AutoSkip" or item.Key == "AutoTrain"
	end
	return item.Kind == "Cash" or item.Kind == "Power" or item.Kind == "Exclusive" or item.Key == "TrainingPotion"
end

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