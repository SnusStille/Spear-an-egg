local TitleConfig = {}

TitleConfig.Styles = {
	Common = { Rank = 1, Label = "Common" }, Rare = { Rank = 2, Label = "Rare" }, Epic = { Rank = 3, Label = "Epic" },
	Legendary = { Rank = 4, Label = "Legendary" }, Mythic = { Rank = 5, Label = "Mythic" },
	Secret = { Rank = 6, Label = "Secret" },
	Divine = { Rank = 7, Label = "Divine" }, Cosmic = { Rank = 8, Label = "Cosmic" },
	Owner = { Rank = 9, Label = "Owner" },
	VIP = { Rank = 8.5, Label = "VIP" },
}

TitleConfig.Titles = {
	Sunkeeper = { Text = "Sunkeeper", Style = "Divine" },
	OrchardScout = { Text = "Orchard Scout", Style = "Rare" },
	HarvestKing = { Text = "Harvest King", Style = "Mythic" },
	GentleGiant = { Text = "Gentle Giant", Style = "Legendary" },
	Thrower = { Text = "Thrower", Style = "Common" },
	Skilled = { Text = "Skilled", Style = "Rare" },
	Veteran = { Text = "Veteran", Style = "Epic" },
	SpearMaster = { Text = "Spear Master", Style = "Legendary" },
	Unstoppable = { Text = "Unstoppable", Style = "Mythic" },
	Limitless = { Text = "Limitless", Style = "Secret" },
	Collector = { Text = "Collector", Style = "Common" },
	Hunter = { Text = "Hunter", Style = "Rare" },
	BeastHunter = { Text = "Beast Hunter", Style = "Epic" },
	BeastMaster = { Text = "Beast Master", Style = "Legendary" },
	Lucky = { Text = "Lucky", Style = "Mythic" },
	TheChosen = { Text = "The Chosen", Style = "Secret" },
	Blessed = { Text = "Blessed", Style = "Divine" },
	Godlike = { Text = "Transcendent", Style = "Cosmic" },
	Perfectionist = { Text = "Perfectionist", Style = "Divine" },
	Explorer = { Text = "Explorer", Style = "Rare" },
	Adventurer = { Text = "Adventurer", Style = "Epic" },
	Conqueror = { Text = "Conqueror", Style = "Legendary" },
	Powerhouse = { Text = "Powerhouse", Style = "Epic" },
	Landlord = { Text = "Landlord", Style = "Rare" },
	Arsenal = { Text = "Arsenal", Style = "Legendary" },
	Celestial = { Text = "Celestial", Style = "Mythic" },

	RoseEmpress = { Text = "Rose Empress", Style = "Mythic" },
	BlackDahlia = { Text = "Black Dahlia", Style = "Mythic" },

	Riftwalker = { Text = "Riftwalker", Style = "Rare" },
	Corrupted = { Text = "Corrupted", Style = "Epic" },
	Sealbreaker = { Text = "Riftbreaker", Style = "Legendary" },
	Titanborn = { Text = "Titanborn", Style = "Legendary" },
	Stormcaller = { Text = "Stormcaller", Style = "Mythic" },
	Timeless = { Text = "Timeless", Style = "Mythic" },
	VoidSovereign = { Text = "Void Sovereign", Style = "Secret" },
	Worldeater = { Text = "Worldeater", Style = "Cosmic" },
	Lightbearer = { Text = "Lightbearer", Style = "Legendary" },
	Shadowbound = { Text = "Shadowbound", Style = "Mythic" }, Watcher = {
		Text = "The Last Watch",
		Style = "Secret",
	}, Eternal = { Text = "The Immortal", Style = "Cosmic" },
	EclipseHunter = { Text = "Eclipse Hunter", Style = "Epic" },
	EclipseMaster = { Text = "Eclipse Master", Style = "Legendary" },
	EclipseLord = { Text = "Eclipse Lord", Style = "Secret" }, BlackSun = {
		Text = "The King",
		Style = "Cosmic",
	}, Overlord = { Text = "The Overlord", Style = "Cosmic" },
	OG = { Text = "OG", Style = "Legendary" },
	Creator = { Text = "Content Creator", Style = "Mythic" },
	Tester = { Text = "Tester", Style = "Epic" },
	Developer = { Text = "Developer", Style = "Secret" },
	Admin = { Text = "Admin", Style = "Mythic" },
	Champion = { Text = "Champion", Style = "Cosmic" },
	Owner = { Text = "Owner", Style = "Owner" },
	VIP = { Text = "VIP", Style = "VIP" },

	Kindled = { Text = "Kindled", Style = "Rare" }, Windborne = {
		Text = "Windborne",
		Style = "Epic",
	}, Stoneheart = { Text = "Stoneheart", Style = "Epic" }, Moonsworn = { Text = "Moonsworn", Style = "Legendary" },
	Ashborn = { Text = "Ashborn", Style = "Mythic" }, Dragonsoul = {
		Text = "Dragonsoul",
		Style = "Mythic",
	}, Starforged = { Text = "Starforged", Style = "Secret" },
	LivingLegend = { Text = "Living Legend", Style = "Cosmic" },

	Prismatic = { Text = "Prismatic", Style = "Secret" }, Riftwrought = {
		Text = "Riftwrought",
		Style = "Secret",
	}, Primordial = { Text = "Primordial", Style = "Cosmic" },

	Egg1 = { Text = "Cracked", Style = "Rare" }, Egg2 = { Text = "Hardboiled", Style = "Legendary" },
	Egg3 = { Text = "Broodlord", Style = "Mythic" }, Egg4 = { Text = "Worldhatcher", Style = "Cosmic" },
}

TitleConfig.Categories = {
	"Throwing", "Collecting", "Progression", "Corruption", "Time Played", "Giant Egg", "Exclusive",
}

TitleConfig.Sections = {
	{
		Id = "Exclusive",
		Text = "EXCLUSIVE",
		Cats = { Exclusive = true },
		Color = { Color3.fromRGB(255, 206, 84), Color3.fromRGB(196, 124, 16) },
	},
	{
		Id = "Realm1",
		Text = "REALM I",
		Cats = { Throwing = true, Collecting = true, Progression = true },
		Color = { Color3.fromRGB(104, 206, 96), Color3.fromRGB(38, 128, 62) },
	},
	{
		Id = "Realm2",
		Text = "REALM II",
		Cats = { Corruption = true },
		Color = { Color3.fromRGB(186, 116, 255), Color3.fromRGB(96, 44, 190) },
	},
	{
		Id = "Devotion",
		Text = "TIME PLAYED",
		Cats = { ["Time Played"] = true },
		Color = { Color3.fromRGB(96, 196, 236), Color3.fromRGB(32, 92, 170) },
	},
	{
		Id = "GiantEgg",
		Text = "GIANT EGG",
		Cats = { ["Giant Egg"] = true },
		Color = { Color3.fromRGB(255, 150, 92), Color3.fromRGB(196, 72, 34) },
	},
}
function TitleConfig.SectionOf(p)
	for i, section in ipairs(TitleConfig.Sections) do
		if p and section.Cats[p.Cat] then return i end
	end
	return 2
end

TitleConfig.Achievements = {
	{ Id = "Throws100", Cat = "Throwing", Name = "Throw 100 spears", Kind = "throws", Goal = 100, Title = "Thrower" },
	{ Id = "Throws1K", Cat = "Throwing", Name = "Throw 1,000 spears", Kind = "throws", Goal = 1000, Title = "Skilled" },

	{
		Id = "Perfect25",
		Cat = "Throwing",
		Name = "Land 25 PERFECT throws (Void throws don't count)",
		Kind = "perfects",
		Goal = 25,
		Title = "BlackDahlia",
	},
	{ Id = "Throws5K", Cat = "Throwing", Name = "Throw 5,000 spears", Kind = "throws", Goal = 5000, Title = "Veteran" },
	{
		Id = "Throws10K",
		Cat = "Throwing",
		Name = "Throw 10,000 spears",
		Kind = "throws",
		Goal = 10000,
		Title = "SpearMaster",
	},
	{
		Id = "Throws50K",
		Cat = "Throwing",
		Name = "Throw 50,000 spears",
		Kind = "throws",
		Goal = 50000,
		Title = "Unstoppable",
	},
	{
		Id = "Throws100K",
		Cat = "Throwing",
		Name = "Throw 100,000 spears",
		Kind = "throws",
		Goal = 100_000,
		Title = "Limitless",
	},
	{ Id = "MasterAll", Cat = "Progression", Name = "Master all 29 groves", Kind = "mastered", Goal = 29, Title = "Sunkeeper" },
	{ Id = "Farm5", Cat = "Progression", Name = "Reach Bramble Woods in Farm", Kind = "groves", Goal = 5, Title = "OrchardScout" },
	{ Id = "Farm29", Cat = "Progression", Name = "Unlock all 29 groves", Kind = "groves", Goal = 29, Title = "HarvestKing" },
	{ Id = "Growth8K", Cat = "Collecting", Name = "Grow one pet to 8,000 XP", Kind = "growth", Goal = 8000, Title = "GentleGiant" },
	{ Id = "Hatch10", Cat = "Collecting", Name = "Hatch 10 animals", Kind = "hatches", Goal = 10, Title = "Collector" },
	{
		Id = "Hatch50",
		Cat = "Collecting",
		Name = "Hatch 50 animals",
		Kind = "hatches",
		Goal = 50,
		Title = "RoseEmpress",
	},
	{ Id = "Hatch100", Cat = "Collecting", Name = "Hatch 100 animals", Kind = "hatches", Goal = 100, Title = "Hunter" },
	{
		Id = "Hatch1K",
		Cat = "Collecting",
		Name = "Hatch 1,000 animals",
		Kind = "hatches",
		Goal = 1000,
		Title = "BeastHunter",
	},
	{
		Id = "Hatch10K",
		Cat = "Collecting",
		Name = "Hatch 10,000 animals",
		Kind = "hatches",
		Goal = 10000,
		Title = "BeastMaster",
	},
	{
		Id = "FirstMythic",
		Cat = "Collecting",
		Name = "Hatch your first Mythic",
		Kind = "firstTier",
		Arg = "Mythic",
		Goal = 1,
		Title = "Lucky",
	},
	{
		Id = "FirstSecret",
		Cat = "Collecting",
		Name = "Hatch your first Secret",
		Kind = "firstTier",
		Arg = "Secret",
		Goal = 1,
		Title = "TheChosen",
	},
	{
		Id = "FirstDivine",
		Cat = "Collecting",
		Name = "Hatch your first Divine",
		Kind = "firstTier",
		Arg = "Divine",
		Goal = 1,
		Title = "Blessed",
	},

	{
		Id = "FirstCosmic",
		Cat = "Collecting",
		Name = "Hatch your first Cosmic",
		Kind = "firstTier",
		Arg = "Cosmic",
		Goal = 1,
		Title = "Godlike",
		HideUntilAvailable = true,
	},
	{
		Id = "FullIndex",
		Cat = "Collecting",
		Name = "Complete the full Animal Index",
		Kind = "index",
		Title = "Perfectionist",
	},
	{
		Id = "World5",
		Cat = "Progression",
		Name = "Reach World 5",
		Kind = "world",
		Arg = 5,
		Goal = 5,
		Title = "Explorer",
	},
	{
		Id = "World10",
		Cat = "Progression",
		Name = "Reach World 10",
		Kind = "world",
		Arg = 10,
		Goal = 10,
		Title = "Adventurer",
	},

	{
		Id = "World15",
		Cat = "Progression",
		Name = "Reach World 12",
		Kind = "world",
		Arg = 12,
		Goal = 12,
		Title = "Conqueror",
	},
	{ Id = "MaxTrainer", Cat = "Progression", Name = "Max out your trainer", Kind = "machine", Title = "Powerhouse" },
	{ Id = "MaxPlot", Cat = "Progression", Name = "Max out your plot", Kind = "plot", Title = "Landlord" },
	{ Id = "AllSpears", Cat = "Progression", Name = "Own every standard spear", Kind = "spears", Title = "Arsenal" },
	{
		Id = "CelestialSpear",
		Cat = "Progression",
		Name = "Own the Celestial Spear",
		Kind = "spear",
		Arg = "Celestial_Spear",
		Goal = 1,
		Title = "Celestial",
	},
	{
		Id = "GiantEgg1",
		Cat = "Giant Egg",
		Name = "Help break a giant egg",
		Kind = "giantEggs",
		Goal = 1,
		Title = "Egg1",
	},
	{
		Id = "GiantEgg10",
		Cat = "Giant Egg",
		Name = "Help break 10 giant eggs",
		Kind = "giantEggs",
		Goal = 10,
		Title = "Egg2",
	},
	{
		Id = "GiantEgg35",
		Cat = "Giant Egg",
		Name = "Help break 35 giant eggs",
		Kind = "giantEggs",
		Goal = 35,
		Title = "Egg3",
	},
	{
		Id = "GiantEgg100",
		Cat = "Giant Egg",
		Name = "Help break 100 giant eggs",
		Kind = "giantEggs",
		Goal = 100,
		Title = "Egg4",
	},

	{
		Id = "Perfect250",
		Cat = "Throwing",
		Name = "Land 250 PERFECT throws (Void throws don't count)",
		Kind = "perfects",
		Goal = 250,
		Title = "Stormcaller",
	},
	{
		Id = "Throws25K",
		Cat = "Throwing",
		Name = "Throw 25,000 spears",
		Kind = "throws",
		Goal = 25000,
		Title = "Timeless",
	},
	{
		Id = "R2Hatch1",
		Cat = "Corruption",
		Name = "Hatch your first Corrupted animal",
		Kind = "r2hatch",
		Goal = 1,
		Title = "Riftwalker",
		HideUntilAvailable = true,
	},
	{
		Id = "R2Hatch25",
		Cat = "Corruption",
		Name = "Hatch 25 different Corrupted animals",
		Kind = "r2hatch",
		Goal = 25,
		Title = "Corrupted",
		HideUntilAvailable = true,
	},
	{
		Id = "R2Seals8",
		Cat = "Corruption",
		Name = "Open 8 Realm II worlds",
		Kind = "seals",
		Goal = 8,
		Title = "Sealbreaker",
		HideUntilAvailable = true,
	},
	{
		Id = "R2Trainer",
		Cat = "Corruption",
		Name = "Max out your Corrupted Trainer",
		Kind = "r2machine",
		Title = "Titanborn",
		HideUntilAvailable = true,
	},
	{
		Id = "R2SealsAll",
		Cat = "Corruption",
		Name = "Open every Realm II world",
		Kind = "seals",
		Title = "VoidSovereign",
		HideUntilAvailable = true,
	},
	{
		Id = "R2Index",
		Cat = "Corruption",
		Name = "Complete the Corrupted Index",
		Kind = "r2index",
		Title = "Worldeater",
		HideUntilAvailable = true,
	},

	{
		Id = "Story2",
		Cat = "Corruption",
		Name = "Free the First Eternal",
		Kind = "story",
		Arg = 2,
		Goal = 1,
		Title = "Lightbearer",
		HideUntilAvailable = true,
	},
	{
		Id = "Story3",
		Cat = "Corruption",
		Name = "Face Veyroth and meet the Second Eternal",
		Kind = "story",
		Arg = 3,
		Goal = 1,
		Title = "Shadowbound",
		HideUntilAvailable = true,
	},
	{
		Id = "Story4",
		Cat = "Corruption",
		Name = "Finish the Watch",
		Kind = "story",
		Arg = 4,
		Goal = 1,
		Title = "Watcher",
		HideUntilAvailable = true,
	},
	{
		Id = "Story5",
		Cat = "Corruption",
		Name = "Wake the Third Eternal",
		Kind = "story",
		Arg = 5,
		Goal = 1,
		Title = "Eternal",
		HideUntilAvailable = true,
	},

	{
		Id = "Eclipse10",
		Cat = "Corruption",
		Name = "Make 10 different Eclipse animals",
		Kind = "eclipse",
		Goal = 10,
		Title = "EclipseHunter",
		HideUntilAvailable = true,
	},
	{
		Id = "Eclipse35",
		Cat = "Corruption",
		Name = "Make 35 different Eclipse animals",
		Kind = "eclipse",
		Goal = 35,
		Title = "EclipseMaster",
		HideUntilAvailable = true,
	},
	{
		Id = "EclipseSig",
		Cat = "Corruption",
		Name = "Make all 16 signature Eclipse animals",
		Kind = "eclipseSig",
		Goal = 16,
		Title = "EclipseLord",
		HideUntilAvailable = true,
	},
	{
		Id = "Eclipse96",
		Cat = "Corruption",
		Name = "Make every Eclipse animal",
		Kind = "eclipse",
		Goal = 96,
		Title = "BlackSun",
		HideUntilAvailable = true,
	},
	{
		Id = "Overlord",
		Cat = "Corruption",
		Name = "Fuse a Titan + Riftglitch ECLIPSE (Secret or rarer)",
		Kind = "overlord",
		Goal = 1,
		Title = "Overlord",
		HideUntilAvailable = true,
	},

	{
		Id = "MutIndex1",
		Cat = "Collecting",
		Name = "Complete the Realm I Mutation Index",
		Kind = "mutIndex",
		Arg = 1,
		Title = "Prismatic",
	},
	{
		Id = "MutIndex2",
		Cat = "Corruption",
		Name = "Complete the Realm II Mutation Index",
		Kind = "mutIndex",
		Arg = 2,
		Title = "Riftwrought",
		HideUntilAvailable = true,
	},
	{
		Id = "MutIndexAll",
		Cat = "Corruption",
		Name = "Complete the Mutation Index of both realms",
		Kind = "mutIndex",
		Arg = 0,
		Title = "Primordial",
		HideUntilAvailable = true,
	},
	{ Id = "Play1", Cat = "Time Played", Name = "Play for 1 hour", Kind = "playtime", Goal = 1, Title = "Kindled" },
	{ Id = "Play5", Cat = "Time Played", Name = "Play for 5 hours", Kind = "playtime", Goal = 5, Title = "Windborne" },
	{
		Id = "Play10",
		Cat = "Time Played",
		Name = "Play for 10 hours",
		Kind = "playtime",
		Goal = 10,
		Title = "Stoneheart",
	},
	{
		Id = "Play25",
		Cat = "Time Played",
		Name = "Play for 25 hours",
		Kind = "playtime",
		Goal = 25,
		Title = "Moonsworn",
	},
	{ Id = "Play50", Cat = "Time Played", Name = "Play for 50 hours", Kind = "playtime", Goal = 50, Title = "Ashborn" },
	{
		Id = "Play100",
		Cat = "Time Played",
		Name = "Play for 100 hours",
		Kind = "playtime",
		Goal = 100,
		Title = "Dragonsoul",
	},
	{
		Id = "Play250",
		Cat = "Time Played",
		Name = "Play for 250 hours",
		Kind = "playtime",
		Goal = 250,
		Title = "Starforged",
	},
	{
		Id = "Play500",
		Cat = "Time Played",
		Name = "Play for 500 hours",
		Kind = "playtime",
		Goal = 500,
		Title = "LivingLegend",
	},
	{
		Id = "VIP",
		Cat = "Exclusive",
		Name = "Own the VIP pass",
		Kind = "vip",
		Goal = 1,
		Title = "VIP",
		HideUntilAvailable = true,
	},
	{ Id = "OG", Cat = "Exclusive", Name = "Played before Titles launched", Kind = "og", Goal = 1, Title = "OG" },
	{
		Id = "Creator",
		Cat = "Exclusive",
		Name = "Verified content creator",
		Kind = "role",
		Arg = "Creator",
		Goal = 1,
		Title = "Creator",
	},
	{
		Id = "Tester",
		Cat = "Exclusive",
		Name = "Official tester",
		Kind = "role",
		Arg = "Tester",
		Goal = 1,
		Title = "Tester",
	},
	{
		Id = "Developer",
		Cat = "Exclusive",
		Name = "Spear an Egg! development team",
		Kind = "role",
		Arg = "Developer",
		Goal = 1,
		Title = "Developer",
	},
	{
		Id = "Champion",
		Cat = "Exclusive",
		Name = "Reach #1 on a global leaderboard",
		Kind = "champion",
		Goal = 1,
		Title = "Champion",
	},
	{
		Id = "Admin",
		Cat = "Exclusive",
		Name = "Game administrator",
		Kind = "role",
		Arg = "Admin",
		Goal = 1,
		Title = "Admin",
	},
	{ Id = "Owner", Cat = "Exclusive", Name = "Game creator", Kind = "role", Arg = "OWNER", Goal = 1, Title = "Owner" },
}

local achievementsById = {}
local achievementsByTitle = {}
for order, achievement in ipairs(TitleConfig.Achievements) do
	achievement.Order = order
	achievementsById[achievement.Id] = achievement
	achievementsByTitle[achievement.Title] = achievement
end

TitleConfig.ExclusiveKinds = { og = true, role = true }
function TitleConfig.IsExclusive(p): boolean
	return p ~= nil and TitleConfig.ExclusiveKinds[p.Kind] == true
end
function TitleConfig.Get(key: string)
	return achievementsById[key]
end
function TitleConfig.ForTitle(key: string)
	return achievementsByTitle[key]
end
function TitleConfig.Title(key: string?)
	return key and TitleConfig.Titles[key] or nil
end

function TitleConfig.LookOf(instance, kind: string?): string?
	if kind == "Owner" and instance and instance:GetAttribute("TitleLook") == "Classic" then
		return "OwnerClassic"
	end
	if kind == "VIP" and instance and instance:GetAttribute("TitleLook") == "Classic" then
		return "VIPStand"
	end
	return kind
end

return TitleConfig