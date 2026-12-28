local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local RobuxShopConfig = {}

RobuxShopConfig.MinCash = 2500
RobuxShopConfig.MinPower = 25

RobuxShopConfig.CashPacks = {
	{ Id = "Cash1", Robux = 25, Pct = 0.08, Tag = nil },
	{ Id = "Cash2", Robux = 55, Pct = 0.45, Tag = "Good Value" },
	{ Id = "Cash3", Robux = 69, Pct = 0.95, Tag = "Great Value" },
	{ Id = "Cash4", Robux = 169, Pct = 3, Tag = "Most Value" },
}
RobuxShopConfig.PowerPacks = {
	{ Id = "Power1", Robux = 35, Pct = 1.6, Tag = nil },
	{ Id = "Power2", Robux = 85, Pct = 4.8, Tag = "Good Value" },
	{ Id = "Power3", Robux = 155, Pct = 10, Tag = "Most Value" },
}

RobuxShopConfig.FeaturedEgg = {
	Name = "MYSTERY EGG",
	Prices = { { Count = 1, Robux = 69 }, { Count = 3, Robux = 169 }, { Count = 10, Robux = 555 } },
}
RobuxShopConfig.LimitedEgg = {
	Name = "RAINBOW EGG",
	Prices = { { Count = 1, Robux = 85 }, { Count = 3, Robux = 215 } },
}
RobuxShopConfig.RiftVault = {
	Title = "THE RIFT VAULT",
	Product = "RIFT EGG",
	CreatureSlots = 4,
	Upcoming = nil,

	Creatures = {
		{
			Id = "Rift_1",
			Name = "Hollow Witness",
			Rarity = "Mythic",
			Chance = 40,
			Bonus = 110,
			Art = "rbxassetid://105386220134018",
		},
		{
			Id = "Rift_2",
			Name = "Starved Seraph",
			Rarity = "Mythic",
			Chance = 27,
			Bonus = 175,
			Art = "rbxassetid://83323822443072",
		},
		{
			Id = "Rift_3",
			Name = "Hexbound Executioner",
			Rarity = "Secret",
			Chance = 18,
			Bonus = 250,
			Art = "rbxassetid://90038313769006",
		},
		{
			Id = "Rift_4",
			Name = "Eclipse Leviathan",
			Rarity = "Secret",
			Chance = 10,
			Bonus = 350,
			Art = "rbxassetid://93289097906932",
		},
		{
			Id = "Rift_5",
			Name = "Abyssal Sovereign",
			Rarity = "Divine",
			Chance = 4,
			Bonus = 550,
			Art = "rbxassetid://140325893233330",
		},
		{
			Id = "Rift_6",
			Name = "The Unwritten",
			Rarity = "Divine",
			Chance = 1,
			Bonus = 1200,
			Art = "rbxassetid://76939574417422",
		},
	},
	Prices = {
		{ Count = 1, Robux = 79 },
		{ Count = 3, Robux = 189 },
		{ Count = 10, Robux = 609, Tag = "POPULAR" },
		{ Count = 50, Robux = 2699, Tag = "BEST VALUE" },
	},
	ProductIds = {},
	Art = {
		Background = "rbxassetid://74307643721802",
		Frame = "rbxassetid://125820533934205",
		FrameMask = "rbxassetid://110380720941762",
		Egg = "rbxassetid://88678611332677",
		EggShadow = "rbxassetid://99780042855853",
		EggGlow = "rbxassetid://100640812905288",
	},
}

RobuxShopConfig.RiftVault.Retired = true

RobuxShopConfig.Exclusives = {
	Title = "EXCLUSIVE CREATURES",
	Tagline = "CHOOSE YOUR CREATURE — GUARANTEED!",
	Bonus = 1200,

	Creatures = {
		{ Key = "Exclusive_Rift_3", PetId = "Rift_3", Robux = 299, Bonus = 150, ProductId = ShopBindings.Products.Exclusive_Rift_3 },
		{ Key = "Exclusive_Rift_4", PetId = "Rift_4", Robux = 599, Bonus = 400, ProductId = ShopBindings.Products.Exclusive_Rift_4 },
		{ Key = "Exclusive_Rift_5", PetId = "Rift_5", Robux = 999, Bonus = 750, ProductId = ShopBindings.Products.Exclusive_Rift_5 },
		{
			Key = "Exclusive_Rift_6",
			PetId = "Rift_6",
			Robux = 1499,
			Bonus = 1200,
			ProductId = ShopBindings.Products.Exclusive_Rift_6,
			Featured = true,
			BestValue = true,
		},
	},
}
function RobuxShopConfig.ExclusiveByKey(p)
	for _, creature in ipairs(RobuxShopConfig.Exclusives.Creatures) do
		if creature.Key == p then return creature end
	end
	return nil
end

RobuxShopConfig.Passes = {
	{ Id = "x2Cash", Name = "x2 Cash", Desc = "Double money from every animal!", Robux = 85, Icon = "Cash" },
	{
		Id = "x2Power",
		Name = "x2 Power",
		Desc = "Double Power from training - every hit gives 2x Power!",
		Robux = 129,
		Icon = "Power",
	},
	{ Id = "x2Luck", Name = "x2 Luck", Desc = "Double Luck on every throw!", Robux = 199, Icon = "Luck" },
}
RobuxShopConfig.StarterPack = {
	Robux = 15,
	Desc = "One time only!",
	MaxWorld = 5,
	SaleEnabled = true,
	ProductId = ShopBindings.Products.StarterPack,

	Items = {
		{ Kind = "Money", Minutes = 30, MinAmount = 50000 },
		{ Kind = "Boost", Boost = "Power", Minutes = 15 },
		{ Kind = "Boost", Boost = "LuckP", Minutes = 15 },
		{
			Kind = "VoidCharge",
			Count = 3,
		},
	},
}

function RobuxShopConfig.CashBase(value: number, _: number?): number
	return math.max(value or 0, RobuxShopConfig.MinCash)
end
function RobuxShopConfig.PowerBase(value: number): number
	return math.max(value or 0, RobuxShopConfig.MinPower)
end

return RobuxShopConfig