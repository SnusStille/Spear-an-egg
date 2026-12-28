local ZoneConfig = {}

ZoneConfig.Zones = {
	{
		Id = "Meadow",
		DisplayName = "Meadow",
		Order = 1,
		StartDistance = 0,
		EndDistance = 150,
		Accent = Color3.fromRGB(128, 96, 200),
	},
	{
		Id = "Forest",
		DisplayName = "Forest",
		Order = 2,
		StartDistance = 150,
		EndDistance = 350,
		Accent = Color3.fromRGB(56, 132, 52),
	},
	{
		Id = "Desert",
		DisplayName = "Desert",
		Order = 3,
		StartDistance = 350,
		EndDistance = 600,
		Accent = Color3.fromRGB(242, 190, 90),
	},
	{
		Id = "Volcano",
		DisplayName = "Volcano",
		Order = 4,
		StartDistance = 600,
		EndDistance = 925,
		Accent = Color3.fromRGB(255, 90, 31),
	},
	{
		Id = "Savanna",
		DisplayName = "Savanna",
		Order = 5,
		StartDistance = 925,
		EndDistance = 1325,
		Accent = Color3.fromRGB(245, 146, 48),
	},
	{
		Id = "Jungle",
		DisplayName = "Jungle",
		Order = 6,
		StartDistance = 1325,
		EndDistance = 1800,
		Accent = Color3.fromRGB(24, 178, 104),
	},
	{
		Id = "Lagoon",
		DisplayName = "Lagoon",
		Order = 7,
		StartDistance = 1800,
		EndDistance = 2350,
		Accent = Color3.fromRGB(38, 196, 226),
	},
	{
		Id = "Frostpeak",
		DisplayName = "Frostpeak",
		Order = 8,
		StartDistance = 2350,
		EndDistance = 2950,
		Accent = Color3.fromRGB(130, 196, 255),
	},
	{
		Id = "Primeval",
		DisplayName = "Primeval",
		Order = 9,
		StartDistance = 2950,
		EndDistance = 3600,
		Accent = Color3.fromRGB(140, 168, 54),
	},
	{
		Id = "Abyss",
		DisplayName = "Abyss",
		Order = 10,
		StartDistance = 3600,
		EndDistance = 4325,
		Accent = Color3.fromRGB(36, 84, 196),
	},
	{
		Id = "JadeRuins",
		DisplayName = "Jade Ruins",
		Order = 11,
		StartDistance = 4325,
		EndDistance = 5100,
		Accent = Color3.fromRGB(40, 184, 136),
	},
	{
		Id = "Paradise",
		DisplayName = "Paradise",
		Order = 12,
		StartDistance = 5100,
		EndDistance = 5925,
		Accent = Color3.fromRGB(255, 112, 196),
	},
	{
		Id = "Umbral",
		DisplayName = "Umbral",
		Order = 13,
		StartDistance = 5925,
		EndDistance = 6800,
		Accent = Color3.fromRGB(116, 58, 180),
	},
	{
		Id = "Wasteland",
		DisplayName = "Wasteland",
		Order = 14,
		StartDistance = 6800,
		EndDistance = 7725,
		Accent = Color3.fromRGB(122, 200, 36),
	},
	{
		Id = "Celestial",
		DisplayName = "Celestial",
		Order = 15,
		StartDistance = 7725,
		EndDistance = 8375,
		Accent = Color3.fromRGB(170, 120, 255),
	},
	{
		Id = "ShatteredReality",
		DisplayName = "Shattered Reality",
		Order = 16,
		StartDistance = 8375,
		EndDistance = 9100,
		Accent = Color3.fromRGB(255, 54, 96),
	},
}

function ZoneConfig.Get(id: string)
	for _, zone in ipairs(ZoneConfig.Zones) do
		if zone.Id == id then return zone end
	end
	return nil
end

function ZoneConfig.GetZoneAtDistance(x: number)
	for _, zone in ipairs(ZoneConfig.Zones) do
		if x >= zone.StartDistance and x < zone.EndDistance then
			return zone
		end
	end
	return nil
end

return ZoneConfig