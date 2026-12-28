local fromRGB = Color3.fromRGB
local newNumberRange = NumberRange.new
local function curve(value: number, value2: number, value3: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, value),
		NumberSequenceKeypoint.new(0.3, value2),
		NumberSequenceKeypoint.new(1, value3),
	})
end

return {
	Emerald_Spear = {
		Idle = {
			Name = "EmeraldMotes", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(fromRGB(109, 227, 100), fromRGB(205, 255, 141)), Rate = 4,
			Lifetime = newNumberRange(0.42, 0.68), Speed = newNumberRange(0.25, 0.85), Size = curve(0.05, 0.15, 0.03),
			Transparency = curve(0.48, 0.17, 1),
			LightEmission = 0.6,
			Spread = 75,
		},
		FloatingLeaves = true,
		Flight = {
			Name = "EmeraldFlightMotes", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(fromRGB(171, 255, 97), fromRGB(65, 164, 85)), Rate = 8,
			Lifetime = newNumberRange(0.18, 0.34), Speed = newNumberRange(0.65, 2.4), Size = curve(0.23, 0.12, 0.02),
			Transparency = curve(0.18, 0.26, 1),
			LightEmission = 0.55,
			Spread = 55,
		},
		Trail = {
			Color = ColorSequence.new(fromRGB(178, 255, 105), fromRGB(37, 152, 94)),
			Lifetime = 0.22,
			Width = 0.3,
			LightEmission = 0.45,
		},
		Impact = {
			{
				Name = "NatureBloom", Texture = "rbxasset://textures/particles/smoke_main.dds",
				Color = ColorSequence.new(fromRGB(171, 236, 104), fromRGB(44, 150, 83)), Burst = 7,
				Lifetime = newNumberRange(0.26, 0.44), Speed = newNumberRange(3, 6.5), Size = curve(0.38, 0.85, 1.25),
				Transparency = curve(0.39, 0.52, 1),
				LightEmission = 0.19,
				Spread = 67,
				Drag = 6,
			}, {
				Name = "NatureSeeds", Texture = "rbxasset://textures/particles/sparkles_main.dds",
				Color = ColorSequence.new(fromRGB(224, 255, 125), fromRGB(70, 211, 121)), Burst = 10,
				Lifetime = newNumberRange(0.25, 0.53), Speed = newNumberRange(5, 11), Size = curve(0.3, 0.18, 0.03),
				Transparency = curve(0.06, 0.2, 1),
				LightEmission = 0.67,
				Spread = 69,
				Drag = 4,
				Acceleration = Vector3.new(0, -8, 0),
			},
		},
	},
	Shadow_Spear = {
		Idle = {
			Name = "ShadowSmoke", Texture = "rbxasset://textures/particles/smoke_main.dds",
			Color = ColorSequence.new(fromRGB(88, 45, 125), fromRGB(27, 18, 45)), Rate = 5,
			Lifetime = newNumberRange(0.38, 0.68), Speed = newNumberRange(0.35, 1.1), Size = curve(0.23, 0.45, 0.58),
			Transparency = curve(0.38, 0.26, 1),
			LightEmission = 0.02,
			Spread = 68,
			Drag = 3,
		},
		Flight = {
			Name = "ShadowWake", Texture = "rbxasset://textures/particles/smoke_main.dds",
			Color = ColorSequence.new(fromRGB(95, 47, 147), fromRGB(25, 14, 41)), Rate = 10,
			Lifetime = newNumberRange(0.19, 0.36), Speed = newNumberRange(0.7, 2.5), Size = curve(0.28, 0.57, 0.79),
			Transparency = curve(0.23, 0.4, 1),
			LightEmission = 0,
			Spread = 56,
			Drag = 5,
		},
		Trail = {
			Color = ColorSequence.new(fromRGB(158, 85, 219), fromRGB(27, 14, 49)),
			Lifetime = 0.23,
			Width = 0.43,
			LightEmission = 0.08,
		},
		Impact = {
			{
				Name = "VoidCloud", Texture = "rbxasset://textures/particles/smoke_main.dds",
				Color = ColorSequence.new(fromRGB(118, 59, 171), fromRGB(21, 11, 38)), Burst = 11,
				Lifetime = newNumberRange(0.25, 0.49), Speed = newNumberRange(4, 10), Size = curve(0.39, 1.12, 1.45),
				Transparency = curve(0.18, 0.27, 1),
				LightEmission = 0,
				Spread = 73,
				Drag = 7,
			}, {
				Name = "VoidCore", Texture = "rbxasset://textures/particles/sparkles_main.dds",
				Color = ColorSequence.new(fromRGB(201, 139, 255), fromRGB(87, 32, 171)), Burst = 3,
				Lifetime = newNumberRange(0.12, 0.22), Speed = newNumberRange(1, 2.8), Size = curve(0.86, 0.55, 0.05),
				Transparency = curve(0.14, 0.29, 1),
				LightEmission = 0.64,
				Spread = 45,
			},
		},
	},
	Thunder_Spear = {
		Idle = {
			Name = "BladeSparks", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(fromRGB(231, 246, 255), fromRGB(255, 203, 72)), Rate = 7,
			Lifetime = newNumberRange(0.12, 0.27), Speed = newNumberRange(1.1, 3.4), Size = curve(0.24, 0.14, 0.03),
			Transparency = curve(0.02, 0.12, 1),
			LightEmission = 0.9,
			Spread = 86,
			Drag = 4,
		},
		Arc = { Color = ColorSequence.new(fromRGB(90, 176, 255), fromRGB(255, 223, 95)), Width = 0.066 },
		Flight = {
			Name = "ChargedSparks", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(fromRGB(163, 218, 255), fromRGB(255, 215, 82)), Rate = 11,
			Lifetime = newNumberRange(0.11, 0.23), Speed = newNumberRange(2, 6), Size = curve(0.26, 0.17, 0.02),
			Transparency = curve(0.02, 0.12, 1),
			LightEmission = 0.89,
			Spread = 67,
			Drag = 3,
		},
		Trail = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, fromRGB(255, 234, 113)),
				ColorSequenceKeypoint.new(0.29, fromRGB(167, 223, 255)),
				ColorSequenceKeypoint.new(1, fromRGB(63, 112, 255)),
			}),
			Lifetime = 0.21,
			Width = 0.37,
			LightEmission = 0.82,
		},
		Impact = {
			{
				Name = "ElectricFlash", Texture = "rbxasset://textures/particles/sparkles_main.dds",
				Color = ColorSequence.new(fromRGB(255, 244, 177), fromRGB(117, 195, 255)), Burst = 2,
				Lifetime = newNumberRange(0.12, 0.17), Speed = newNumberRange(0.3, 1), Size = curve(1.35, 1.05, 0.12),
				Transparency = curve(0.02, 0.12, 1),
				LightEmission = 0.94,
				Spread = 30,
			}, {
				Name = "ElectricBurst", Texture = "rbxasset://textures/particles/sparkles_main.dds",
				Color = ColorSequence.new(fromRGB(254, 229, 118), fromRGB(73, 153, 255)), Burst = 13,
				Lifetime = newNumberRange(0.16, 0.32), Speed = newNumberRange(8, 17), Size = curve(0.32, 0.19, 0.025),
				Transparency = curve(0.05, 0.16, 1),
				LightEmission = 0.9,
				Spread = 75,
				Drag = 4,
			},
		},
	},
	Bone_Hunter_Spear = { Module = "Bone_Hunter_Spear" },
	Iron_Sentinel_Spear = { Module = "Iron_Sentinel_Spear" },
	Crystal_Fang_Spear = { Module = "Crystal_Fang_Spear" },
	Beast_Piercer_Spear = { Module = "Beast_Piercer_Spear" },
	Royal_Lance_Spear = { Module = "Royal_Lance_Spear" },

	Venomthorn_Spear = { Module = "Venomthorn_Spear" },
	Abyssal_Trident_Spear = { Module = "Abyssal_Trident_Spear" },
	Clockwork_Piercer_Spear = { Module = "Clockwork_Piercer_Spear" },
	Meteor_Breaker_Spear = { Module = "Meteor_Breaker_Spear" },
	Lunar_Eclipse_Celestial_Spear = { Module = "Lunar_Eclipse_Celestial_Spear" },

	Void_Spear = { Module = "Void_Spear" },

	Celestial_Spear = { Module = "Celestial_Spear" },

	Elemental_Fire_Spear = { Module = "Elemental_Fire_Spear" },
	Elemental_Water_Spear = { Module = "Elemental_Water_Spear" },

	Galeweave_Spear = { Module = "Galeweave_Spear" },
	Viperstrike_Spear = { Module = "Viperstrike_Spear" },
	Jade_Emperor_Spear = { Module = "Jade_Emperor_Spear" },
	Aftershock_Spear = { Module = "Aftershock_Spear" },
	Nightmare_Spear = { Module = "Nightmare_Spear" },
	Avalon_Spear = { Module = "Avalon_Spear" },
	Requiem_Spear = { Module = "Requiem_Spear" },
	Supernova_Spear = { Module = "Supernova_Spear" },
	Oblivion_Spear = { Module = "Oblivion_Spear" },
	Eternity_Spear = { Module = "Eternity_Spear" },

	Jade_Dragon_Spear = { Module = "Jade_Dragon_Spear" },
	Genesis_Ivory_Spear = { Module = "Genesis_Ivory_Spear" },
	Genesis_Obsidian_Spear = { Module = "Genesis_Obsidian_Spear" },
	Godslayer_Spear = { Module = "Godslayer_Spear" },
	Starpiercer_Spear = { Module = "Starpiercer_Spear" },

	Hunter_ThunderFang = { Module = "Hunter_ThunderFang" }, Hunter_FrostMonarch = {
		Module = "Hunter_FrostMonarch",
	}, Hunter_Phoenix = { Module = "Hunter_Phoenix" },
	Supernova_Celestial = { Module = "Supernova_Celestial" }, Hunter_Dreadwyrm = {
		Module = "Hunter_Dreadwyrm",
	}, Eclipse_Devourer = { Module = "Eclipse_Devourer" }, Veyroth_Greatsword = {
		Module = "Veyroth_Greatsword",
	}, VIP_Kingmaker = { Module = "VIP_Kingmaker" },
	Starpiercer_Owner = { Module = "Starpiercer_Owner" },
}