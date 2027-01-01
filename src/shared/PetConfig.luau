local ZoneConfig = require(script.Parent:WaitForChild("ZoneConfig"))
local EconomyConfig = require(script.Parent:WaitForChild("EconomyConfig"))
local NumberFormat = require(script.Parent:WaitForChild("NumberFormat"))

local PetConfig = {}

PetConfig.SLOTS_PER_WORLD = 6

PetConfig.PLACEHOLDER_MONEY_PER_SECOND = 30

PetConfig.RARITIES = {
	{
		Id = "Common",
		Order = 1,
		Color = Color3.fromRGB(176, 186, 198),
		Dark = Color3.fromRGB(104, 114, 130),
		Text = Color3.fromRGB(235, 240, 246),
	},
	{
		Id = "Rare",
		Order = 2,
		Color = Color3.fromRGB(70, 160, 255),
		Dark = Color3.fromRGB(34, 86, 196),
		Text = Color3.fromRGB(205, 232, 255),
	},
	{
		Id = "Epic",
		Order = 3,
		Color = Color3.fromRGB(176, 92, 255),
		Dark = Color3.fromRGB(104, 40, 196),
		Text = Color3.fromRGB(236, 212, 255),
	},
	{
		Id = "Legendary",
		Order = 4,
		Color = Color3.fromRGB(255, 176, 46),
		Dark = Color3.fromRGB(214, 98, 20),
		Text = Color3.fromRGB(255, 238, 190),
	},
	{
		Id = "Mythic",
		Order = 5,
		Color = Color3.fromRGB(255, 72, 128),
		Dark = Color3.fromRGB(176, 22, 92),
		Text = Color3.fromRGB(255, 214, 230),
	},
}

local byId = {
	Meadow = {
		{ Rarity = "Common", Tier = "Common", Name = "Bunny", Model = "Meadow/Bunny", Placeholder = false },
		{ Rarity = "Common", Tier = "Common", Name = "Chicken", Model = "Meadow/Chicken", Placeholder = false },
		{ Rarity = "Rare", Tier = "Rare", Name = "Squirrel", Model = "Meadow/Squirrel", Placeholder = false },
		{ Rarity = "Rare", Tier = "Epic", Name = "Fox", Model = "Meadow/Fox", Placeholder = false },
		{ Rarity = "Epic", Tier = "Legendary", Name = "Deer", Model = "Meadow/Deer", Placeholder = false },
		{ Rarity = "Epic", Tier = "Mythic", Name = "Bear", Model = "Meadow/Bear", Placeholder = false },
	},
	Forest = {
		{ Rarity = "Common", Tier = "Common", Name = "Duck", Model = "Forest/Duck", Placeholder = false },
		{ Rarity = "Common", Tier = "Common", Name = "Hedgehog", Model = "Forest/Hedgehog", Placeholder = false },
		{ Rarity = "Rare", Tier = "Rare", Name = "Owl", Model = "Forest/Owl", Placeholder = false },
		{ Rarity = "Rare", Tier = "Epic", Name = "Red Panda", Model = "Forest/Red_Panda", Placeholder = false },
		{ Rarity = "Epic", Tier = "Legendary", Name = "Moose", Model = "Forest/Moose", Placeholder = false },
		{ Rarity = "Legendary", Tier = "Mythic", Name = "Wolf", Model = "Forest/Wolf", Placeholder = false },
	},

	Desert = {
		{ Rarity = "Common", Tier = "Common", Name = "Gold Beetle", Model = "Desert/Gold_Beetle", Placeholder = false },
		{ Rarity = "Rare", Tier = "Rare", Name = "Sand Scorpion", Model = "Desert/Sand_Scorpion", Placeholder = false },
		{ Rarity = "Rare", Tier = "Epic", Name = "Desert Wolf", Model = "Desert/Desert_Wolf", Placeholder = false },
		{
			Rarity = "Epic",
			Tier = "Legendary",
			Name = "Purple Cobra",
			Model = "Desert/Purple_Cobra",
			Placeholder = false,
		},
		{ Rarity = "Epic", Tier = "Legendary", Name = "Sky Dragon", Model = "Desert/Sky_Dragon", Placeholder = false },
		{
			Rarity = "Legendary",
			Tier = "Mythic",
			Name = "Stone Spider",
			Model = "Desert/Stone_Spider",
			Placeholder = false,
		},
	},

	Volcano = {
		{ Rarity = "Rare", Tier = "Common", Name = "Lava Toad", Model = "Volcano/Lava_Toad", Placeholder = false },
		{ Rarity = "Epic", Tier = "Rare", Name = "Magmalotl", Model = "Volcano/Magmalotl", Placeholder = false },
		{
			Rarity = "Epic",
			Tier = "Epic",
			Name = "Cinder Hellhound",
			Model = "Volcano/Cinder_Hellhound",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Legendary",
			Name = "Obsidian Basilisk",
			Model = "Volcano/Obsidian_Basilisk",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Legendary",
			Name = "Inferno Phoenix",
			Model = "Volcano/Inferno_Phoenix",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Pyroclast Dragon",
			Model = "Volcano/Pyroclast_Dragon",
			Placeholder = false,
		},
	},
	Savanna = {
		{
			Rarity = "Rare",
			Tier = "Common",
			Name = "Sunjackal Scout",
			Model = "Savanna/Sunjackal_Scout",
			Placeholder = false,
		},
		{
			Rarity = "Rare",
			Tier = "Common",
			Name = "Duskstripe Zebra",
			Model = "Savanna/Duskstripe_Zebra",
			Placeholder = false,
		},
		{
			Rarity = "Epic",
			Tier = "Rare",
			Name = "Solarhorn Gazelle",
			Model = "Savanna/Solarhorn_Gazelle",
			Placeholder = false,
		},
		{
			Rarity = "Epic",
			Tier = "Epic",
			Name = "Ember-Tusk Boar",
			Model = "Savanna/Ember_Tusk_Boar",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Legendary",
			Name = "Sun-Mane Lion",
			Model = "Savanna/Sun_Mane_Lion",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Sun King Elephant",
			Model = "Savanna/Sun_King_Elephant",
			Placeholder = false,
		},
	},
	Jungle = {
		{
			Rarity = "Rare",
			Tier = "Common",
			Name = "Venomcrest Toad",
			Model = "Jungle/Venomcrest_Toad",
			Placeholder = false,
		},
		{
			Rarity = "Rare",
			Tier = "Common",
			Name = "Thornbeak Raptor",
			Model = "Jungle/Thornbeak_Raptor",
			Placeholder = false,
		},
		{
			Rarity = "Epic",
			Tier = "Rare",
			Name = "Vinebound Stalker",
			Model = "Jungle/Vinebound_Stalker",
			Placeholder = false,
		},
		{
			Rarity = "Epic",
			Tier = "Epic",
			Name = "Runefang Jaguar",
			Model = "Jungle/Runefang_Jaguar",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Legendary",
			Name = "Ancient Grove Titan",
			Model = "Jungle/Ancient_Grove_Titan",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Verdant World Serpent",
			Model = "Jungle/Verdant_World_Serpent",
			Placeholder = false,
		},
	},
	Lagoon = {
		{
			Rarity = "Epic",
			Tier = "Common",
			Name = "Coralshell Crusher",
			Model = "Lagoon/Coralshell_Crusher",
			Placeholder = false,
		},
		{
			Rarity = "Epic",
			Tier = "Common",
			Name = "Reefcrest Gecko",
			Model = "Lagoon/Reefcrest_Gecko",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Prismplume Heron",
			Model = "Lagoon/Prismplume_Heron",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Pearlfang Drake",
			Model = "Lagoon/Pearlfang_Drake",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Skyreef Octopus",
			Model = "Lagoon/Skyreef_Octopus",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Celestial Reef Wyvern",
			Model = "Lagoon/Celestial_Reef_Wyvern",
			Placeholder = false,
		},
	},

	Frostpeak = {
		{
			Rarity = "Epic",
			Tier = "Common",
			Name = "Frostfang Wolf",
			Model = "Frostpeak/Frostfang_Wolf",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Glacier Behemoth",
			Model = "Frostpeak/Glacier_Behemoth",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Cryofang Sabertooth",
			Model = "Frostpeak/Cryofang_Sabertooth",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Frozen Colossus",
			Model = "Frostpeak/Frozen_Colossus",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Avalanche Wyvern",
			Model = "Frostpeak/Avalanche_Wyvern",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Eternal Winter",
			Model = "Frostpeak/Eternal_Winter",
			Placeholder = false,
		},
	},
	Primeval = {
		{ Rarity = "Epic", Tier = "Common", Name = "Wild Raptor", Model = "Primeval/Wild_Raptor", Placeholder = false },
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Ankylosaurus",
			Model = "Primeval/Ankylosaurus",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Ancient Triceratops",
			Model = "Primeval/Ancient_Triceratops",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Bloodjaw Rex",
			Model = "Primeval/Bloodjaw_Rex",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Mythic",
			Name = "Primordial Spinosaurus",
			Model = "Primeval/Primordial_Spinosaurus",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Extinction Titan",
			Model = "Primeval/Extinction_Titan",
			Placeholder = false,
		},
	},
	Abyss = {
		{
			Rarity = "Epic",
			Tier = "Common",
			Name = "Dreadlight Angler",
			Model = "Abyss/Dreadlight_Angler",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Trenchbreaker",
			Model = "Abyss/Trenchbreaker",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Abyssal Reaper",
			Model = "Abyss/Abyssal_Reaper",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Dreadmaw Megalodon",
			Model = "Abyss/Dreadmaw_Megalodon",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Voidborn Kraken",
			Model = "Abyss/Voidborn_Kraken",
			Placeholder = false,
		},
		{
			Rarity = "Divine",
			Tier = "Divine",
			Name = "Ocean Sovereign",
			Model = "Abyss/Ocean_Sovereign",
			Placeholder = false,
		},
	},
	JadeRuins = {
		{
			Rarity = "Epic",
			Tier = "Common",
			Name = "Jade Sabertooth",
			Model = "JadeRuins/Jade_Sabertooth",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Emerald Basilisk",
			Model = "JadeRuins/Emerald_Basilisk",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Templecrusher",
			Model = "JadeRuins/Templecrusher",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Nine-Tailed Phantom",
			Model = "JadeRuins/Nine_Tailed_Phantom",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Imperial Qilin",
			Model = "JadeRuins/Imperial_Qilin",
			Placeholder = false,
		},
		{
			Rarity = "Divine",
			Tier = "Divine",
			Name = "Heavenbreaker",
			Model = "JadeRuins/Heavenbreaker",
			Placeholder = false,
		},
	},
	Paradise = {
		{ Rarity = "Epic", Tier = "Common", Name = "Prism Stag", Model = "Paradise/Prism_Stag", Placeholder = false },
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Rosewing Griffin",
			Model = "Paradise/Rosewing_Griffin",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Epic",
			Name = "Lotus Tortoise",
			Model = "Paradise/Lotus_Tortoise",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Dreamweaver Moth",
			Model = "Paradise/Dreamweaver_Moth",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Dawnfeather Phoenix",
			Model = "Paradise/Dawnfeather_Phoenix",
			Placeholder = false,
		},
		{
			Rarity = "Divine",
			Tier = "Divine",
			Name = "Paradise Sovereign",
			Model = "Paradise/Paradise_Sovereign",
			Placeholder = false,
		},
	},
	Umbral = {
		{
			Rarity = "Legendary",
			Tier = "Common",
			Name = "Obsidian Pangolin",
			Model = "Umbral/Obsidian_Pangolin",
			Placeholder = false,
		},
		{
			Rarity = "Legendary",
			Tier = "Rare",
			Name = "Dreadwing Owl",
			Model = "Umbral/Dreadwing_Owl",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Epic",
			Name = "Phantom Mantis",
			Model = "Umbral/Phantom_Mantis",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Legendary",
			Name = "Eclipse Moth",
			Model = "Umbral/Eclipse_Moth",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Nightmare Centipede",
			Model = "Umbral/Nightmare_Centipede",
			Placeholder = false,
		},
		{
			Rarity = "Divine",
			Tier = "Divine",
			Name = "The Hollow Monarch",
			Model = "Umbral/The_Hollow_Monarch",
			Placeholder = false,
		},
	},
	Wasteland = {
		{
			Rarity = "Legendary",
			Tier = "Common",
			Name = "Plaguefang Rat",
			Model = "Wasteland/Plaguefang_Rat",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Rare",
			Name = "Venomveil Axolotl",
			Model = "Wasteland/Venomveil_Axolotl",
			Placeholder = false,
		},
		{ Rarity = "Mythic", Tier = "Epic", Name = "Radscarab", Model = "Wasteland/Radscarab", Placeholder = false },
		{
			Rarity = "Secret",
			Tier = "Legendary",
			Name = "The Devouring Bloom",
			Model = "Wasteland/The_Devouring_Bloom",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Meltdown Colossus",
			Model = "Wasteland/Meltdown_Colossus",
			Placeholder = false,
		},
		{ Rarity = "Cosmic", Tier = "Cosmic", Name = "Extinction", Model = "Wasteland/Extinction", Placeholder = false },
	},
	Celestial = {
		{
			Rarity = "Mythic",
			Tier = "Common",
			Name = "Celestial Kirin",
			Model = "Celestial/Celestial_Kirin",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Rare",
			Name = "Empyrean Stallion",
			Model = "Celestial/Empyrean_Stallion",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Epic",
			Name = "Radiant Gryphon",
			Model = "Celestial/Radiant_Gryphon",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Legendary",
			Name = "The Golden Seraph",
			Model = "Celestial/The_Golden_Seraph",
			Placeholder = false,
		},
		{
			Rarity = "Divine",
			Tier = "Divine",
			Name = "Celestial Sovereign",
			Model = "Celestial/Celestial_Sovereign",
			Placeholder = false,
		},
		{
			Rarity = "Cosmic",
			Tier = "Cosmic",
			Name = "The Astral Emperor",
			Model = "Celestial/The_Astral_Emperor",
			Placeholder = false,
		},
	},

	ShatteredReality = {
		{
			Rarity = "Mythic",
			Tier = "Common",
			Name = "Sundermaw",
			Model = "ShatteredReality/Sundermaw",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Rare",
			Name = "Null Nautilus",
			Model = "ShatteredReality/Null_Nautilus",
			Placeholder = false,
		},
		{
			Rarity = "Mythic",
			Tier = "Epic",
			Name = "Graviton",
			Model = "ShatteredReality/Graviton",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Legendary",
			Name = "The Fractured King",
			Model = "ShatteredReality/The_Fractured_King",
			Placeholder = false,
		},
		{
			Rarity = "Secret",
			Tier = "Secret",
			Name = "Dimensional Devourer",
			Model = "ShatteredReality/Dimensional_Devourer",
			Placeholder = false,
		},
		{
			Rarity = "Cosmic",
			Tier = "Cosmic",
			Name = "Reality Incarnate",
			Model = "ShatteredReality/Reality_Incarnate",
			Placeholder = false,
		},
	},
}

PetConfig.RARITY_RANGES = {
	Meadow = { "Common", "Epic" }, Forest = { "Common", "Legendary" }, Desert = { "Common", "Legendary" },
	Volcano = { "Rare", "Mythic" }, Savanna = { "Rare", "Mythic" }, Jungle = { "Rare", "Mythic" },
	Lagoon = { "Epic", "Mythic" }, Frostpeak = { "Epic", "Secret" }, Primeval = { "Epic", "Secret" },
	Abyss = { "Epic", "Divine" }, JadeRuins = { "Epic", "Divine" }, Paradise = { "Epic", "Divine" },
	Umbral = { "Legendary", "Divine" }, Wasteland = { "Legendary", "Cosmic" }, Celestial = { "Mythic", "Cosmic" },
	ShatteredReality = { "Mythic", "Cosmic" },
}

PetConfig.EXTRA_RARITIES = {
	{
		Id = "Secret",
		Order = 6,
		Color = Color3.fromRGB(255, 255, 255),
		Dark = Color3.fromRGB(12, 12, 16),
		Text = Color3.fromRGB(255, 255, 255),
	},
	{
		Id = "Divine",
		Order = 7,
		Color = Color3.fromRGB(255, 232, 120),
		Dark = Color3.fromRGB(214, 140, 30),
		Text = Color3.fromRGB(255, 244, 190),
	},

	{
		Id = "Cosmic",
		Order = 8,
		Color = Color3.fromRGB(110, 226, 255),
		Dark = Color3.fromRGB(46, 22, 128),
		Text = Color3.fromRGB(226, 248, 255),
	},
}
local list = {
	{ Rarity = "Mythic", Name = "Hollow Witness", Model = "Rift/Hollow_Witness" },
	{ Rarity = "Mythic", Name = "Starved Seraph", Model = "Rift/Starved_Seraph" },
	{ Rarity = "Secret", Name = "Hexbound Executioner", Model = "Rift/Hexbound_Executioner" },
	{ Rarity = "Secret", Name = "Eclipse Leviathan", Model = "Rift/Eclipse_Leviathan" },
	{ Rarity = "Divine", Name = "Abyssal Sovereign", Model = "Rift/Abyssal_Sovereign" },
	{ Rarity = "Divine", Name = "The Unwritten", Model = "Rift/The_Unwritten" },

	{
		Rarity = "Divine",
		Name = "Astral Regent",
		Model = "Rift/Astral_Regent",
	},
}
local raritiesById = {}
for _, rarity in ipairs(PetConfig.RARITIES) do
	raritiesById[rarity.Id] = rarity
end
for _, extraRarity in ipairs(PetConfig.EXTRA_RARITIES) do
	raritiesById[extraRarity.Id] = extraRarity
end

PetConfig.Worlds = {}
PetConfig.List = {}
local dict = {}

for _, zone in ipairs(ZoneConfig.Zones) do
	local v = byId[zone.Id]
	if not v then
		warn("[PetConfig] world", zone.Id, "has no pets listed - showing 6 placeholders")
		v = {}
	end
	if #v ~= PetConfig.SLOTS_PER_WORLD then
		warn("[PetConfig] world", zone.Id, "must have exactly", PetConfig.SLOTS_PER_WORLD, "pets (has", #v, ")")
	end

	local tiers = {}
	for i = 1, PetConfig.SLOTS_PER_WORLD do
		local v2 = v[i] or {}
		local v3 = if type(v2.Tier) == "string" then v2.Tier else v2.Rarity
		tiers[i] = if type(v3) == "string" and raritiesById[v3] then v3 else "Common"
	end
	local rarityRange = PetConfig.RARITY_RANGES[zone.Id]
	local rarity = rarityRange and raritiesById[rarityRange[1]]
	local rarity2 = rarityRange and raritiesById[rarityRange[2]]
	local order = if rarity then rarity.Order else 1
	local order2 = if rarity2 then rarity2.Order else 99
	local pets = {}
	for i = 1, PetConfig.SLOTS_PER_WORLD do
		local v2 = v[i] or {}
		local rarity3 = type(v2.Rarity) == "string" and raritiesById[v2.Rarity] and v2.Rarity or "Common"
		if v2.Rarity and not raritiesById[v2.Rarity] then
			warn("[PetConfig] unknown rarity", v2.Rarity, "for", zone.Id, i)
		end
		local order3 = raritiesById[rarity3].Order
		if order3 < order or order3 > order2 then
			warn("[PetConfig]", zone.Id, i, "label", rarity3, "is outside the world's range")
		end

		local placeholder = v2.Placeholder ~= false
		local v3 = {
			Id = zone.Id .. "_" .. i,
			WorldId = zone.Id,
			Slot = i,
			Name = v2.Name,
			DisplayName = not placeholder and type(v2.Name) == "string" and v2.Name or "Placeholder " .. i,
			Rarity = rarity3,
			Tier = tiers[i],
			Model = v2.Model,
			MoneyPerSecond = v2.MoneyPerSecond,
			HatchChance = v2.HatchChance,
			Income = EconomyConfig.PetIncome(zone.Id, i, tiers[i], tiers),
			Placeholder = placeholder,
		}
		table.insert(pets, v3)
		table.insert(PetConfig.List, v3)
		dict[v3.Id] = v3
	end
	table.insert(PetConfig.Worlds, { WorldId = zone.Id, Pets = pets })
end
for k in pairs(byId) do
	if not ZoneConfig.Get(k) then warn("[PetConfig] pets listed for unknown world", k) end
end

PetConfig.Count = #PetConfig.List

PetConfig.RiftList = {}
for slot, item in ipairs(list) do
	local v = {
		Id = "Rift_" .. slot, WorldId = "Rift", Slot = slot, Name = item.Name, DisplayName = item.Name,
		Rarity = item.Rarity, Tier = item.Rarity, Model = item.Model,
		Income = 0,
		Placeholder = false,
		Unreleased = true,
		Limited = true,
	}

	table.insert(PetConfig.RiftList, v)
	dict[v.Id] = v
end

-- Rescue milestones are outside the six discovery slots for each biome.
PetConfig.Rescues = {}
for i, spec in ipairs({
	{ "CinderKite", "Cinder Kite", 3, 12, "Rare" },
	{ "AuroraFawn", "Aurora Fawn", 8, 24, "Epic" },
}) do
	local pet = {
		Id = spec[1], Model = spec[1], DisplayName = spec[2], Name = spec[2], Goal = spec[3],
		Income = spec[4], MoneyPerSecond = spec[4], Rarity = spec[5], Tier = spec[5],
		WorldId = "Meadow", Slot = i, Limited = true, Placeholder = false,
	}
	dict[pet.Id] = pet
	table.insert(PetConfig.Rescues, pet)
end

-- Preserve the income and rarity of each original Santa roll. The six
-- seasonal IDs never occupy slots in the regular biome collection.
PetConfig.WinterPets = {}
for slot, spec in {
	{ "SantaLobo", "Lobo", "Frostpeak_1" },
	{ "SantaGolem", "Christmas Golem", "Frostpeak_2" },
	{ "SantaTree", "Christmas Tree", "Frostpeak_3" },
	{ "SantaCervoclop", "Cervoclop", "Frostpeak_4" },
	{ "SantaKrampus", "Krampus", "Frostpeak_5" },
	{ "SantaCrystalDragon", "Crystal Dragon", "Abyss_6" },
} do
	local pet = table.clone(dict[spec[3]])
	pet.Id, pet.Model = spec[1], spec[1]
	pet.Name, pet.DisplayName = spec[2], spec[2]
	pet.WorldId, pet.Slot, pet.Limited = "Winter", slot, true
	if pet.Id == "SantaCrystalDragon" then pet.Rarity, pet.Tier = "Divine", "Divine" end
	dict[pet.Id] = pet
	table.insert(PetConfig.WinterPets, pet)
end

-- Separate collection IDs keep forest rewards outside the biome index.
PetConfig.ForestPets = {}
PetConfig.VoidCollection = {}
PetConfig.BossPets = {}
PetConfig.VoidOdds = { 45, 28, 16, 8, 3 }
PetConfig.DragonGoal = 30
PetConfig.PickaxePrice = 3e36

-- Stable IDs preserve ownership and old index entries when a pet moves to the egg.
local function forestPet(id, name, model, rarity, income, tint, goal)
	local pet = table.clone(dict.ShatteredReality_6)
	pet.Id, pet.Name, pet.DisplayName, pet.Model = id, name, name, id
	pet.WorldId, pet.SourceId, pet.Limited = "VoidedForest", model, true
	pet.Tier, pet.Rarity, pet.Tint, pet.Goal = rarity, rarity, tint, goal
	pet.Income, pet.MoneyPerSecond = income, income
	local pool = if goal then PetConfig.BossPets else PetConfig.ForestPets
	table.insert(pool, pet)
	pet.Slot = #pool
	dict[id] = pet
	table.insert(PetConfig.VoidCollection, pet)
	return pet
end

local base = dict.ShatteredReality_1.Income
forestPet("Duskmaw", "Dusk Watcher", "Rift_1", "Mythic", 2 * base, Color3.fromRGB(180, 126, 255))
forestPet("PrismNautilus", "Prism Seraph", "Rift_2", "Mythic", 5 * base, Color3.fromRGB(72, 235, 246))
forestPet("CrownedRift", "The Crowned Rift", "Rift_7", "Secret", 16 * base, Color3.fromRGB(255, 176, 75))
forestPet("GlacierWing", "Frost Eclipse", "Rift_4", "Secret", 70 * base, Color3.fromRGB(112, 175, 255))
forestPet("JadeRex", "Jade Oracle", "Rift_6", "Divine", 150 * base, Color3.fromRGB(92, 248, 179))

local cap = dict.ShatteredReality_6.Income
local ember = forestPet("EmberFang", "Ember Reaper", "Rift_3", "Divine", cap * 1.05, Color3.fromRGB(255, 115, 49), 1)
local warden =
	forestPet("EclipseFox", "Twilight Warden", "Rift_5", "Divine", cap * 1.125, Color3.fromRGB(213, 148, 255), 10)
PetConfig.VoidDragon = forestPet("VoidDragon", "Void Dragon", nil, "Cosmic", cap * 1.2, Color3.fromRGB(252, 98, 222), PetConfig.DragonGoal)
-- Keep TEST 20 reward keys, independent of the displayed threshold.
local function heartPrize(goal, key)
	return {
		Id = key,
		Goal = goal,
		Hearts = 1,
		DisplayName = "Starheart",
		Rarity = "Mutation",
		Tint = Color3.fromRGB(255, 105, 159),
	}
end
PetConfig.DragonRewards = {ember, heartPrize(5, "Heart2"), warden, heartPrize(20, "Heart4"), PetConfig.VoidDragon}

function PetConfig.Get(key: string)
	return dict[key]
end

function PetConfig.IsLimited(value): boolean
	local v = if type(value) == "string" then dict[value] else value
	return type(v) == "table" and (v.Limited == true or v.WorldId == "Rift")
end

function PetConfig.GetRarity(key: string)
	return raritiesById[key] or PetConfig.RARITIES[1]
end

function PetConfig.TierOf(value)
	if type(value) == "string" then
		local entry = dict[value]
		return if entry then entry.Tier or entry.Rarity else value
	end
	if type(value) == "table" then
		if type(value.Tier) == "string" and raritiesById[value.Tier] then return value.Tier end
		local v = if type(value.PetId) == "string" then dict[value.PetId] else nil
		if v then return v.Tier or v.Rarity end
		if type(value.Rarity) == "string" then return value.Rarity end
	end
	return "Common"
end

function PetConfig.GetWorldPets(worldId: string)
	for _, world in ipairs(PetConfig.Worlds) do
		if world.WorldId == worldId then return world.Pets end
	end
	return {}
end

function PetConfig.IsReal(p): boolean
	return p ~= nil and not p.Placeholder and not p.Unreleased
end

function PetConfig.HasModel(worldPet): boolean
	return worldPet ~= nil and not worldPet.Placeholder and type(worldPet.Model) == "string"
end

function PetConfig.WorldHasRealPets(worldId: string): boolean
	local worldPets = PetConfig.GetWorldPets(worldId)
	if #worldPets == 0 then return false end
	for _, worldPet in ipairs(worldPets) do
		if not PetConfig.HasModel(worldPet) then return false end
	end
	return true
end

function PetConfig.GetConfiguredMoneyPerSecond(data)
	if not data then return 0 end
	local moneyPerSecond = data.MoneyPerSecond
	if
		type(moneyPerSecond) == "number"
		and moneyPerSecond == moneyPerSecond
		and moneyPerSecond > 0
		and moneyPerSecond < math.huge
	then
		return moneyPerSecond
	end
	return data.Income or 0
end

function PetConfig.GetMoneyPerSecond(props)
	if not props or props.Placeholder or props.Unreleased then return 0 end
	return PetConfig.GetConfiguredMoneyPerSecond(props)
end

local v
function PetConfig.IsRift(value): boolean
	local v = if type(value) == "string" then dict[value] else value
	return type(v) == "table" and v.WorldId == "Rift"
end
function PetConfig.RiftBonusPct(id: string)
	if not v then
		local dict = {}
		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("RobuxShopConfig"))
		end)
		if success and type(result) == "table" and result.RiftVault then
			for _, creature in ipairs(result.RiftVault.Creatures) do
				if type(creature.Bonus) == "number" and creature.Bonus == creature.Bonus and creature.Bonus >= 0 then
					dict[creature.Id] = creature.Bonus
				end
			end
		end

		local success2, result2 = pcall(function()
			return require(script.Parent:WaitForChild("EventRewardConfig"))
		end)
		if
			success2
			and type(result2) == "table"
			and result2.Creature
			and type(result2.Creature.OwnBonusPct) == "number"
			and dict[result2.Creature.PetId] == nil
		then
			dict[result2.Creature.PetId] = math.clamp(result2.Creature.OwnBonusPct, 0, 5000)
		end
		v = dict
	end
	return v[id] or 0
end

function PetConfig.RiftIncome(id: string, riftRefIncome: number, value)
	if
		type(riftRefIncome) ~= "number"
		or riftRefIncome ~= riftRefIncome
		or riftRefIncome <= 0
		or riftRefIncome == math.huge
	then
		return 0
	end
	local bonus = if type(value) == "number" and value > 0 and value <= 5000 then value else PetConfig.RiftBonusPct(id)
	return riftRefIncome * (1 + bonus / 100)
end

function PetConfig.GetDisplayMoneyPerSecond(props, p, value)
	if props and props.WorldId == "Rift" then
		local instance = p
		if not instance then
			local Players = game:GetService("Players")
			instance = Players.LocalPlayer
		end
		local riftRefIncome = if instance then tonumber(instance:GetAttribute("RiftRefIncome")) else nil
		return PetConfig.RiftIncome(props.Id, riftRefIncome or 0, value)
	end
	if not props or props.Placeholder or props.Unreleased then return 0 end
	local moneyPerSecond = PetConfig.GetMoneyPerSecond(props)
	return if moneyPerSecond > 0 then moneyPerSecond else PetConfig.PLACEHOLDER_MONEY_PER_SECOND
end

function PetConfig.GetInstanceDisplayMoneyPerSecond(data, value, value2, p, value3)
	local displayMoneyPerSecond = PetConfig.GetDisplayMoneyPerSecond(data, p, value3)
	if not data or data.WorldId == "Rift" then return displayMoneyPerSecond end
	local success, result = pcall(function()
		return require(script.Parent:WaitForChild("MutationConfig"))
	end)
	if not success then return displayMoneyPerSecond end
	return result.Apply(
		displayMoneyPerSecond,
		if type(value) == "string" then value else nil,
		if type(value2) == "string" then value2 else nil
	)
end

function PetConfig.GetDisplayIncomeText(value)
	local data = if type(value) == "string" then PetConfig.Get(value) else value
	local displayMoneyPerSecond = PetConfig.GetDisplayMoneyPerSecond(data)
	if displayMoneyPerSecond <= 0 then return "" end
	return "$" .. NumberFormat.Abbreviate(displayMoneyPerSecond) .. "/s"
end

return PetConfig