local PetConfig = require(script.Parent:WaitForChild("PetConfig"))
local ThrowConfig = require(script.Parent:WaitForChild("ThrowConfig"))

local HatchConfig = {}

HatchConfig.CinematicEnabled = true
HatchConfig.CinematicMinRarity = "Legendary"

HatchConfig.Treatments = {
	Legendary = {
		Title = "LEGENDARY",
		Primary = Color3.fromRGB(255, 196, 52),
		Secondary = Color3.fromRGB(255, 244, 180),
		Dark = Color3.fromRGB(140, 70, 0),
		Tint = Color3.fromRGB(255, 232, 190),
		SkyDarken = 0.05,
		Lightning = false,
		FakeOut = false,
		Duration = 6.9,
		ImpactAt = 3.2,
		Cracks = { 4.15, 4.55, 4.95 },
		Burst = 5.4,
		Reveal = 5.5,
		Outro = 6.55,
		Sounds = { Sting = "CineStingLegendary", Impact = "CineExplosion" },
	},
	Mythic = {
		Title = "MYTHIC",
		Primary = Color3.fromRGB(196, 60, 255),
		Secondary = Color3.fromRGB(255, 70, 120),
		Dark = Color3.fromRGB(60, 0, 90),
		Tint = Color3.fromRGB(226, 180, 255),
		SkyDarken = 0.32,
		Lightning = true,
		FakeOut = true,
		Duration = 8.9,
		ImpactAt = 3.6,
		Cracks = { 4.7, 5.15, 5.6, 6.05 },
		Burst = 6.55,
		Reveal = 6.65,
		Outro = 8.5,
		Sounds = { Sting = "CineMythicChoir", Impact = "CineExplosionHeavy" },
	},
}
HatchConfig.SkipAfterImpact = 0.35

local function order(id: string?)
	if not id then return 0 end
	for _, rarity in ipairs(PetConfig.RARITIES) do
		if rarity.Id == id then return rarity.Order end
	end
	return 0
end
HatchConfig.RarityOrder = order

function HatchConfig.UsesCinematic(id: string?)
	return HatchConfig.CinematicEnabled and order(id) >= order(HatchConfig.CinematicMinRarity) and order(id) > 0
end

function HatchConfig.GetTreatment(id: string)
	local treatment = HatchConfig.Treatments[id]
	if treatment then return treatment end

	local foundTreatment
	local maxOrder = -1
	local order2 = order(id)
	for k, treatment2 in pairs(HatchConfig.Treatments) do
		local order3 = order(k)
		if order3 <= order2 and order3 > maxOrder then
			foundTreatment = treatment2
			maxOrder = order3
		end
	end
	return foundTreatment or HatchConfig.Treatments.Legendary
end

HatchConfig.PetRevealExtra = 1.4

function HatchConfig.HoldTime(id: string?, flag: boolean?, flag2: boolean?)
	if flag and id then
		return ThrowConfig.ImpactBeat + HatchConfig.GetTreatment(id).Duration
	end
	if id and flag2 then
		return ThrowConfig.LandHoldTime + HatchConfig.PetRevealExtra
	end
	return ThrowConfig.LandHoldTime
end

return HatchConfig