local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpearCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearCatalog"))

local SpearHandlingConfig = {
	SpeedMultiplier = 0.935,
	HoldSlideK = 1,

	HoldButtReach = 3.1,
	DualButtReach = 1,
	HeavyButtReach = 1.4,
	HeavyHeadDrop = 1.7,
	HeavyDragRange = 70,
	RunFrom = 11,
	RunFull = 16,
	WalkRefSpeed = 7,
	RunRefSpeed = 20,
	MinFlipInterval = 1,
	AnimRange = 170,
	TrailRange = 90,
	SoundRange = 70,

	Grip = {},

	Extensions = {
		Celestial_Spear = { floats = true },

		Jade_Dragon_Spear = {},

		Elemental_Twins = { dual = true },
		Genesis_Twins = { dual = true },
		Godslayer_Spear = { heavy = true, speed = 0.94 },

		Starpiercer_Spear = { heavy = true, speed = 0.94 },
		Starpiercer_Owner = { heavy = true, speed = 0.94 },

		Hunter_ThunderFang = {}, Hunter_FrostMonarch = {}, Supernova_Celestial = {}, VIP_Kingmaker = {},
		Hunter_Dreadwyrm = { heavy = true, wyrm = true, speed = 0.94 },
		Hunter_Phoenix = { heavy = true, speed = 0.94 }, Eclipse_Devourer = {
			heavy = true,
			speed = 0.94,
		}, Veyroth_Greatsword = { heavy = true, speed = 0.94 },
	},
	Sounds = {
		Equip = { name = "SpearEquip", clip = "draw", at = 0 },
		Flourish = { name = "SpearFlourish", clip = "draw", at = 0.48 },
		Holster = { name = "SpearHolster", clip = "holster", at = 0.3 },

		FlourishL = {
			name = "SpearFlourish",
			key = "SpearFlourishL",
			clip = "draw",
			after = 0.07,
			style = { speed = 1.07, volume = 0.62 },
		},

		WyrmWake = {
			id = "rbxassetid://511715134",
			key = "WyrmWake",
			volume = 0.3,
			style = { speed = 1.18, volume = 1 },
		},
		Impact = {
			id = "rbxassetid://113018903742596",
			key = "HeavyImpact",
			volume = 0.6,
			style = { speed = 0.84, volume = 1 },
			at = -0.03,
		},
	},

	FovDraw = 1.6,
	FovCatch = -0.6,

	Icons = {
		Master_Spear = "rbxassetid://95170868826580",
		Wooden_Spear = "rbxassetid://136887962859750",
		Bamboo_Lantern_Spear = "rbxassetid://98483618326548",
		Copper_Reed_Spear = "rbxassetid://71059808015227",
		Iron_Spear = "rbxassetid://136437102420543",
		Bone_Hunter_Spear = "rbxassetid://107498507392102",
		Galeweave_Spear = "rbxassetid://80423777132546",
		Iron_Sentinel_Spear = "rbxassetid://78639499483179",
		Viperstrike_Spear = "rbxassetid://77677350031719",
		Crystal_Fang_Spear = "rbxassetid://91052136436574",
		Jade_Emperor_Spear = "rbxassetid://115646793451048",
		Beast_Piercer_Spear = "rbxassetid://106541572841320",
		Aftershock_Spear = "rbxassetid://101630151894746",
		Royal_Lance_Spear = "rbxassetid://119282416656755",
		Nightmare_Spear = "rbxassetid://130827688885863",
		Venomthorn_Spear = "rbxassetid://125970533316255",
		Avalon_Spear = "rbxassetid://107970328035488",
		Starpiercer_Spear = "rbxassetid://136739925670931",
		Starpiercer_Owner = "rbxassetid://136739925670931",
		Abyssal_Trident_Spear = "rbxassetid://101258787458606",
		Requiem_Spear = "rbxassetid://128336285360734",
		Clockwork_Piercer_Spear = "rbxassetid://110375795500643",
		Meteor_Breaker_Spear = "rbxassetid://89215230598707",
		Supernova_Spear = "rbxassetid://135212211286047",
		Lunar_Eclipse_Celestial_Spear = "rbxassetid://86360325881435",
		Oblivion_Spear = "rbxassetid://132306031059196",
		Eternity_Spear = "rbxassetid://133027081637834",
		Celestial_Spear = "rbxassetid://78088963459050",
		Elemental_Twins = "rbxassetid://138499031018058",

		Jade_Dragon_Spear = "rbxassetid://90185706516594",
		Genesis_Twins = "rbxassetid://78248899312997",
		Godslayer_Spear = "rbxassetid://139841367598119",
		Hunter_ThunderFang = "rbxassetid://113342578147913",
		Hunter_FrostMonarch = "rbxassetid://123618798557150",
		Hunter_Phoenix = "rbxassetid://82142198974152",
		Hunter_Dreadwyrm = "rbxassetid://77726447640330",
		Supernova_Celestial = "rbxassetid://88937708140874",
		Eclipse_Devourer = "rbxassetid://134247249625761",
		Veyroth_Greatsword = "rbxassetid://111722957613264",
		VIP_Kingmaker = "rbxassetid://96436858391912",
	},
}
local idSet = {}
for _, item in ipairs(SpearCatalog.List or {}) do
	idSet[item.Id] = true
end
for _, limited in ipairs(SpearCatalog.LimitedList or {}) do
	idSet[limited.Id] = nil
end

function SpearHandlingConfig.IsRegular(value): boolean
	return type(value) == "string" and idSet[value] == true
end

function SpearHandlingConfig.Supported(value): boolean
	if type(value) ~= "string" then return false end
	if idSet[value] then return true end
	local extension = SpearHandlingConfig.Extensions[value]
	return extension ~= nil
end

function SpearHandlingConfig.IsHeavy(value): boolean
	local extension = type(value) == "string" and SpearHandlingConfig.Extensions[value] or nil
	return extension ~= nil and extension.heavy == true
end

function SpearHandlingConfig.IsWyrm(value): boolean
	local extension = type(value) == "string" and SpearHandlingConfig.Extensions[value] or nil
	return extension ~= nil and extension.wyrm == true
end

function SpearHandlingConfig.SpeedFor(value)
	local extension = type(value) == "string" and SpearHandlingConfig.Extensions[value] or nil
	return SpearHandlingConfig.SpeedMultiplier * (extension and extension.speed or 1)
end

function SpearHandlingConfig.IsDual(value): boolean
	local extension = type(value) == "string" and SpearHandlingConfig.Extensions[value] or nil
	return extension ~= nil and extension.dual == true
end

return SpearHandlingConfig