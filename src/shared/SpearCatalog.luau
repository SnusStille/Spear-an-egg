local NumberFormat = require(script.Parent:WaitForChild("NumberFormat"))

local SpearCatalog = {}

SpearCatalog.Economy = {
	StarterSpearId = "Master_Spear",
	StartingMoney = 0,
	BasePrice = 250,
	PriceGrowth = 2.75,
	PriceSigDigits = 3,
	BaseLuck = 1,
	LuckGrowth = 1.1,
	ThrowRewardPerStud = 1,
	RequirePreviousOwned = false,
}

SpearCatalog.Rarities = {
	{
		Id = "Common",
		Name = "Common",
		Color = Color3.fromRGB(196, 202, 212),
		Dark = Color3.fromRGB(122, 130, 145),
		Text = Color3.fromRGB(235, 238, 244),
	},
	{
		Id = "Uncommon",
		Name = "Uncommon",
		Color = Color3.fromRGB(122, 222, 96),
		Dark = Color3.fromRGB(46, 138, 58),
		Text = Color3.fromRGB(196, 255, 170),
	},
	{
		Id = "Rare",
		Name = "Rare",
		Color = Color3.fromRGB(86, 176, 255),
		Dark = Color3.fromRGB(32, 92, 196),
		Text = Color3.fromRGB(170, 220, 255),
	},
	{
		Id = "Epic",
		Name = "Epic",
		Color = Color3.fromRGB(176, 110, 255),
		Dark = Color3.fromRGB(94, 44, 186),
		Text = Color3.fromRGB(222, 190, 255),
	},
	{
		Id = "Legendary",
		Name = "Legendary",
		Color = Color3.fromRGB(255, 172, 54),
		Dark = Color3.fromRGB(198, 92, 18),
		Text = Color3.fromRGB(255, 218, 140),
	},
	{
		Id = "Mythic",
		Name = "Mythic",
		Color = Color3.fromRGB(255, 84, 104),
		Dark = Color3.fromRGB(170, 26, 58),
		Text = Color3.fromRGB(255, 170, 180),
	},
	{
		Id = "Secret",
		Name = "Secret",
		Color = Color3.fromRGB(92, 96, 110),
		Dark = Color3.fromRGB(24, 26, 34),
		Text = Color3.fromRGB(220, 224, 236),
	},
	{
		Id = "Celestial",
		Name = "Celestial",
		Color = Color3.fromRGB(255, 148, 220),
		Dark = Color3.fromRGB(150, 70, 200),
		Text = Color3.fromRGB(255, 205, 240),
	},
	{
		Id = "Divine",
		Name = "Divine",
		Color = Color3.fromRGB(255, 232, 120),
		Dark = Color3.fromRGB(214, 140, 30),
		Text = Color3.fromRGB(255, 244, 190),
	},
	{
		Id = "Cosmic",
		Name = "Cosmic",
		Color = Color3.fromRGB(80, 230, 255),
		Dark = Color3.fromRGB(60, 34, 160),
		Text = Color3.fromRGB(180, 245, 255),
	},

	{
		Id = "Limited",
		Name = "Limited",
		Color = Color3.fromRGB(255, 200, 56),
		Dark = Color3.fromRGB(176, 96, 10),
		Text = Color3.fromRGB(255, 242, 196),
	},
}

local _ = {
	{ "Master_Spear", 1 }, { "Wooden_Spear", 1 }, { "Bamboo_Lantern_Spear", 1 }, { "Copper_Reed_Spear", 1 },
	{ "Iron_Spear", 1 },
	{ "Bone_Hunter_Spear", 2 }, { "Iron_Sentinel_Spear", 3 }, { "Crystal_Fang_Spear", 4 }, { "Beast_Piercer_Spear", 5 },
	{ "Royal_Lance_Spear", 6 },

	{ "Venomthorn_Spear", 7 }, { "Abyssal_Trident_Spear", 8 }, { "Clockwork_Piercer_Spear", 9 },
	{ "Meteor_Breaker_Spear", 9 }, { "Lunar_Eclipse_Celestial_Spear", 10 },
}

local tiers = {
	{ "Master_Spear", 1 }, { "Wooden_Spear", 1 }, { "Bamboo_Lantern_Spear", 1 }, { "Copper_Reed_Spear", 1 },
	{ "Iron_Spear", 1 },
	{ "Bone_Hunter_Spear", 2 }, { "Galeweave_Spear", 2 },
	{ "Iron_Sentinel_Spear", 3 }, { "Viperstrike_Spear", 3 },
	{ "Crystal_Fang_Spear", 4 }, { "Jade_Emperor_Spear", 4 },
	{ "Beast_Piercer_Spear", 5 }, { "Aftershock_Spear", 5 },
	{ "Royal_Lance_Spear", 6 }, { "Nightmare_Spear", 6 },
	{ "Venomthorn_Spear", 7 }, { "Avalon_Spear", 7 },
	{ "Abyssal_Trident_Spear", 8 }, { "Requiem_Spear", 8 },
	{ "Clockwork_Piercer_Spear", 9 }, { "Meteor_Breaker_Spear", 9 }, { "Supernova_Spear", 9 },
	{ "Lunar_Eclipse_Celestial_Spear", 10 }, { "Oblivion_Spear", 10 }, { "Eternity_Spear", 10 },
}

local list = {
	{
		"Master_Spear",
		"Wooden_Spear",
		"Bamboo_Lantern_Spear",
		"Copper_Reed_Spear",
		"Iron_Spear",
		"Hunter_Spear",
		"Cairn_Spear",
		"Flintwake_Spear",
		"Saltglass_Spear",
		"Mariner_Spear",
		"Jackal_Spear",
	},
	{
		"Bronze_Sun_Spear",
		"Ammonite_Spear",
		"Ashfork_Spear",
		"Dune_Spiral_Spear",
		"Bastion_Spear",
		"Tundra_Fang_Spear",
		"Silkthorn_Spear",
		"Briar_Rot_Spear",
		"Coral_Bloom_Spear",
		"Frost_Spear",
	},
	{
		"Amber_Relic_Spear",
		"Malachite_Fan_Spear",
		"Garnet_Trellis_Spear",
		"Cinnabar_Vein_Spear",
		"Rose_Quartz_Spear",
		"Tidebreak_Spear",
		"Static_Fork_Spear",
		"Fumarole_Spear",
		"Orchid_Thorn_Spear",
		"Azure_Joust_Spear",
	},
	{
		"Emerald_Spear",
		"Venom_Bloom_Spear",
		"Cobalt_Lattice_Spear",
		"Glacier_Bell_Spear",
		"Cinderwheel_Spear",
		"Monsoon_Spear",
		"Quicksilver_Spear",
		"Iron_Librarian_Spear",
		"Antler_Crown_Spear",
		"Falcon's_Oath_Spear",
	},
	{
		"Shadow_Spear",
		"Thunder_Spear",
		"Golden_Spear",
		"Crystal_Spear",
		"Black_Opal_Spear",
		"Mother_of_Pearl_Spear",
		"Ivory_Koi_Spear",
		"Raven_Contract_Spear",
		"Lion's_Standard_Spear",
		"Crimson_Pennant_Spear",
	},
	{
		"Fulminate_Spear",
		"Runebreaker_Spear",
		"Siege_Saint_Spear",
		"Verdigris_Forge_Spear",
		"Glass_Guillotine_Spear",
		"Dragonfly_Marshal_Spear",
		"Manticore_Spur_Spear",
		"Harlequin_Pike_Spear",
		"Miasma_Bell_Spear",
		"Stag_of_Winter_Spear",
	},
	{
		"Inferno_Spear",
		"Phoenix_Quill_Spear",
		"Obsidian_Iris_Spear",
		"Hail_Crown_Spear",
		"Storm_Compass_Spear",
		"Moonstone_Loom_Spear",
		"Serpent_Gate_Spear",
		"Ivory_Labyrinth_Spear",
		"Pearl_Tribunal_Spear",
		"Crown_of_Brambles_Spear",
	},
	{
		"Tidal_Moon_Spear",
		"Lunar_Eclipse_Spear",
		"First_Light_Spear",
		"Mirror_Rain_Spear",
		"Aurora_Veil_Spear",
		"Comet_Shepherd_Spear",
		"Cathedral_Key_Spear",
		"Spellweaver_Spear",
		"Twin_Regents_Spear",
		"Drowned_Crown_Spear",
	},
	{
		"Celestial_Loom_Spear",
		"Astral_Orrery_Spear",
		"Saint_of_the_Deep_Spear",
		"Wyrm's_Testament_Spear",
		"Forge_of_Hours_Spear",
		"Ninefold_Dawn_Spear",
		"Halo_Fracture_Spear",
		"Divine_Parallax_Spear",
		"Storm_of_Glass_Spear",
		"Last_Monarch_Spear",
	},
	{
		"Cosmic_Bloom_Spear",
		"Rift_Cartographer_Spear",
		"Astral_Chrysalis_Spear",
		"Ash_Eclipse_Spear",
		"The_Sun_Below_Spear",
		"The_Firmament_Spear",
		"Void_Cathedral_Spear",
		"Gravity_Well_Spear",
		"Singularity_Needle_Spear",
		"Crown_of_the_Unmade_Spear",
	},
}

local byId = {
	Master_Spear = { DisplayName = "Master Spear" },
	Bone_Hunter_Spear = { DisplayName = "Bone Hunter" },
	Iron_Sentinel_Spear = { DisplayName = "Iron Sentinel" },
	Crystal_Fang_Spear = { DisplayName = "Crystal Fang" },
	Beast_Piercer_Spear = { DisplayName = "Beast Piercer" },
	Royal_Lance_Spear = { DisplayName = "Royal Lance" },
	Venomthorn_Spear = { DisplayName = "Venomthorn" },
	Abyssal_Trident_Spear = { DisplayName = "Abyssal Trident" },
	Clockwork_Piercer_Spear = { DisplayName = "Clockwork Piercer" },
	Meteor_Breaker_Spear = { DisplayName = "Meteor Breaker" },
	Lunar_Eclipse_Celestial_Spear = { DisplayName = "Lunar Eclipse" },

	Galeweave_Spear = { DisplayName = "Galeweave" }, Viperstrike_Spear = { DisplayName = "Viperstrike" },
	Jade_Emperor_Spear = { DisplayName = "Jade Emperor" }, Aftershock_Spear = { DisplayName = "Aftershock" },
	Nightmare_Spear = { DisplayName = "Nightmare" }, Avalon_Spear = { DisplayName = "Avalon" },
	Requiem_Spear = { DisplayName = "Requiem" },
	Supernova_Spear = { DisplayName = "Supernova" }, Oblivion_Spear = { DisplayName = "Oblivion" },
	Eternity_Spear = { DisplayName = "Eternity" },
}

local _ = {
	{ 0, 1 }, { 150, 1.25 }, { 2700, 1.5 }, { 54000, 1.8 }, { 1_100_000, 2.15 }, { 5_900_000, 2.6 },
	{ 29_000_000, 3.1 },
	{ 400_000_000, 3.7 }, { 26_000_000_000, 4.4 }, { 1_600_000_000_000, 5.3 }, { 2100000000000000, 6.3 },
	{ 5.4e18, 7.5 }, { 6.5e22, 9 }, { 4.9e27, 10.8 },
	{ 2.7e32, 13 },
}

local economyV2 = {
	{ 0, 1 }, { 150, 1.25 }, { 2700, 1.5 }, { 54000, 1.8 }, { 1_100_000, 2.15 }, { 5_900_000, 2.6 },
	{ 120_000_000, 2.85 }, { 1_500_000_000, 3.1 }, { 41_000_000_000, 3.4 }, { 120_000_000_000, 3.7 },
	{ 2_000_000_000_000, 4 },
	{ 16_000_000_000_000, 4.4 }, { 1100000000000000, 4.85 }, { 2.2e16, 5.3 }, { 3.2e17, 5.8 }, { 8.2e18, 6.3 },
	{ 1.4e20, 6.9 }, { 2.1e22, 7.5 }, { 5.4e22, 8.2 }, { 4.5e23, 9 }, { 6.5e25, 10.8 },
	{ 3.000001e27, 11.8 }, { 3e29, 13 }, { 5e31, 14.4 }, { 5e34, 16 },
}
SpearCatalog.EconomyV2 = economyV2

local function displayName(id: string)
	local text = id:gsub("_Spear$", ""):gsub("_", " ")
	if not text:find(" ") then
		text ..= " Spear"
	end
	return text
end

local Economy = SpearCatalog.Economy
local function priceAt(p: number)
	if p == 1 then
		return 0
	end
	return (NumberFormat.RoundSig(Economy.BasePrice * Economy.PriceGrowth ^ (p - 2), Economy.PriceSigDigits))
end
local function luckAt(x: number)
	local product = Economy.BaseLuck * Economy.LuckGrowth ^ (x - 1)
	return if product < 100 then math.floor(product * 100 + 0.5) / 100 else NumberFormat.RoundSig(product, 3)
end

local list2 = {}
local byId2 = {}
for _, tier in ipairs(tiers) do
	local id, tier2 = tier[1], tier[2]
	local order = #list2 + 1
	local v = byId[id] or {}
	local v2 = {
		Id = id, DisplayName = v.DisplayName or displayName(id), Order = order, Rarity = SpearCatalog.Rarities[tier2], Tier = tier2,
		Price = v.Price or economyV2[order] and economyV2[order][1] or priceAt(order),
		Luck = v.Luck or economyV2[order] and economyV2[order][2] or luckAt(order),
	}
	assert(not byId2[id], "duplicate spear id in catalog: " .. id)
	table.insert(list2, v2)
	byId2[id] = v2
end

local count = 0
for tier, list3 in ipairs(list) do
	for _, id in ipairs(list3) do
		count += 1
		if not byId2[id] then
			local v = byId[id] or {}
			byId2[id] = {
				Id = id, DisplayName = v.DisplayName or displayName(id), Order = 1000 + count, Rarity = SpearCatalog.Rarities[tier], Tier = tier,
				Price = v.Price or priceAt(count), Luck = v.Luck or luckAt(count),
				Retired = true,
			}
		end
	end
end

SpearCatalog.LimitedLuckMultiplier = 1.2

SpearCatalog.GuildSwapAt = 1798290000
function SpearCatalog.GuildNow()
	local now = workspace:GetServerTimeNow()
	if game:GetService("RunService"):IsStudio() then
		now += tonumber(game:GetService("ReplicatedStorage"):GetAttribute("GuildClockTest")) or 0
	end
	return now
end
function SpearCatalog.GuildSwapped(): boolean
	return SpearCatalog.GuildNow() >= SpearCatalog.GuildSwapAt
end
function SpearCatalog.IsRetired(p): boolean
	return p ~= nil and p.Until ~= nil and SpearCatalog.GuildNow() >= p.Until
end
function SpearCatalog.Available(p): boolean
	return p ~= nil and (p.From == nil or SpearCatalog.GuildNow() >= p.From)
end
function SpearCatalog.OnGuildSwap(callback)
	if SpearCatalog.GuildSwapped() then return end
	task.spawn(function()
		while not SpearCatalog.GuildSwapped() do
			task.wait(math.clamp(SpearCatalog.GuildSwapAt - SpearCatalog.GuildNow(), 0.25, 5))
		end
		callback()
	end)
end
local limitedList = {
	{
		Id = "Celestial_Spear",
		DisplayName = "Celestial Spear",
		Order = 2000,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Lucky Spin",
	},

	{
		Id = "Elemental_Twins",
		DisplayName = "Elemental Twins",
		Order = 2001,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Daily Rewards",
		LuckMultiplier = 1.2,
		Dual = true,
	},

	{
		Id = "Jade_Dragon_Spear", DisplayName = "Jade Dragon", Order = 2002, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 1.25, TrainingPowerBonus = 0.15, TokenPrice = 200,
		Until = SpearCatalog.GuildSwapAt,
	}, {
		Id = "Genesis_Twins", DisplayName = "Genesis Twins", Order = 2003, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 1.5, TrainingPowerBonus = 0.3, TokenPrice = 500, Dual = true,
		Until = SpearCatalog.GuildSwapAt,
	}, {
		Id = "Godslayer_Spear", DisplayName = "Worldbreaker", Order = 2004, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 2, TrainingPowerBonus = 0.5, TokenPrice = 1000,
		Until = SpearCatalog.GuildSwapAt,
	},

	{
		Id = "Starpiercer_Spear",
		DisplayName = "Starpiercer",
		Order = 2005,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Celestial Raid",
		LuckMultiplier = 1.25,
		TrainingPowerBonus = 0.15,
		ShopHidden = true,
	},

	{
		Id = "Starpiercer_Owner",
		DisplayName = "Prismatic Starpiercer",
		Order = 2006,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Owner",
		LuckMultiplier = 2,
		TrainingPowerBonus = 0.45,
		ShopHidden = true,
	},

	{
		Id = "Hunter_ThunderFang", DisplayName = "Thunder Fang", Order = 2007, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 1.25, TrainingPowerBonus = 0.15, TokenPrice = 200,
		From = SpearCatalog.GuildSwapAt,
	}, {
		Id = "Hunter_FrostMonarch", DisplayName = "Frost Monarch", Order = 2008, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 1.5, TrainingPowerBonus = 0.3, TokenPrice = 500,
		From = SpearCatalog.GuildSwapAt,
	}, {
		Id = "Hunter_Phoenix", DisplayName = "Phoenix", Order = 2009, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1, Limited = true,
		Source = "Hunter Guild", LuckMultiplier = 2, TrainingPowerBonus = 0.5, TokenPrice = 1500,
		From = SpearCatalog.GuildSwapAt,
	},
	{
		Id = "Supernova_Celestial",
		DisplayName = "Celestial Nova",
		Order = 2010,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Lucky Spin",
		LuckMultiplier = 1.2,
		Realm2 = true,
	},

	{
		Id = "Veyroth_Greatsword",
		DisplayName = "Veyroth's Blade",
		Order = 2012,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Story",
		LuckMultiplier = 2,
		TrainingPowerBonus = 0.5,
		ShopHidden = true,
	},

	{
		Id = "Hunter_Dreadwyrm", DisplayName = "Dreadwyrm", Order = 2014, Rarity = SpearCatalog.Rarities[11], Tier = 11, Price = 0, Luck = 1,
		Limited = true, Source = "Hunter Guild", LuckMultiplier = 2.25, TrainingPowerBonus = 0.6, TokenPrice = 3000,
		From = SpearCatalog.GuildSwapAt,
	},
	{
		Id = "Eclipse_Devourer",
		DisplayName = "Eclipse Devourer",
		Order = 2011,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "Eclipse Collection",
		LuckMultiplier = 2,
		TrainingPowerBonus = 0.5,
		ShopHidden = true,
	},

	{
		Id = "VIP_Kingmaker",
		DisplayName = "Kingmaker",
		Order = 2013,
		Rarity = SpearCatalog.Rarities[11],
		Tier = 11,
		Price = 0,
		Luck = 1,
		Limited = true,
		Source = "VIP",
		LuckMultiplier = 1.25,
		TrainingPowerBonus = 0.15,
		PaidLuck = true,
	},
}

for _, limited in ipairs(limitedList) do
	assert(not byId2[limited.Id], "duplicate spear id in catalog: " .. limited.Id)
	byId2[limited.Id] = limited
end
SpearCatalog.LimitedList = limitedList

SpearCatalog.List = list2
SpearCatalog.ById = byId2
SpearCatalog.Count = #list2

SpearCatalog.LaunchMaxOrder = 25

function SpearCatalog.GiveVip(self): boolean
	if type(self) ~= "table" or self.VIP_Kingmaker then return false end
	self.VIP_Kingmaker = true
	return true
end

function SpearCatalog.BestStandardLuck(callback)
	local luck = 1
	for k, v in pairs(byId2) do
		if not v.Limited and luck < v.Luck and callback(k) then luck = v.Luck end
	end
	return luck
end

function SpearCatalog.LuckFor(data, callback, flag: boolean?)
	if not data then return 1 end
	if flag == false and data.PaidLuck then return SpearCatalog.BestStandardLuck(callback) end
	if data.Limited then
		local luckMultiplier = tonumber(data.LuckMultiplier) or SpearCatalog.LimitedLuckMultiplier
		return math.floor(SpearCatalog.BestStandardLuck(callback) * luckMultiplier * 100 + 0.5) / 100
	end
	return data.Luck
end

function SpearCatalog.LimitedBenefit(data, callback)
	local luckMultiplier
	if data then
		luckMultiplier = tonumber(data.LuckMultiplier) or SpearCatalog.LimitedLuckMultiplier
	else
		luckMultiplier = SpearCatalog.LimitedLuckMultiplier
	end
	return {
		pct = math.floor((luckMultiplier - 1) * 100 + 0.5), base = SpearCatalog.BestStandardLuck(callback), result = SpearCatalog.LuckFor(data, callback),
		train = if data then tonumber(data.TrainingPowerBonus) else nil,
	}
end

function SpearCatalog.TrainingPowerMult(value: string?): number
	local v = if type(value) == "string" then byId2[value] else nil
	local trainingPowerBonus = if v then tonumber(v.TrainingPowerBonus) else nil
	if trainingPowerBonus and trainingPowerBonus > 0 and trainingPowerBonus == trainingPowerBonus then
		return 1 + trainingPowerBonus
	end
	return 1
end

function SpearCatalog.Get(value: string?)
	return if type(value) == "string" then byId2[value] else nil
end

function SpearCatalog.Previous(key: string)
	local entry = byId2[key]
	return entry and list2[entry.Order - 1] or nil
end

return SpearCatalog