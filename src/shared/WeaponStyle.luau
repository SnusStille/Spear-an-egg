local fromRGB = Color3.fromRGB

local WeaponStyle = {}

WeaponStyle.Weapons = {
	Jade_Dragon_Spear = {
		class = "single",
		trail = { fromRGB(205, 255, 236), fromRGB(24, 196, 150) },
		accent = fromRGB(60, 230, 180),
		audio = { speed = 1, volume = 1 },
	},
	Genesis_Twins = {
		class = "dual",
		trail = { fromRGB(255, 244, 214), fromRGB(214, 46, 40) },
		trailL = { fromRGB(226, 214, 255), fromRGB(112, 40, 190) },
		accent = fromRGB(255, 196, 92),
		audio = { speed = 1.06, volume = 0.95, high = 1.5, var = 0.02 },
		set = {
			R = "Genesis_Ivory_Spear", L = "Genesis_Obsidian_Spear",

			rHot = fromRGB(255, 196, 92), rDeep = fromRGB(214, 46, 40), rLight = fromRGB(255, 248, 230),
			lHot = fromRGB(178, 112, 255), lDeep = fromRGB(70, 22, 128), lLight = fromRGB(232, 228, 246),
			core = fromRGB(255, 246, 226), mistA = fromRGB(246, 232, 255), mistB = fromRGB(150, 120, 190), lGrav = -6, rGrav = 6, coreZ = 2.6,
			forcedPerfect = false,

			throwAudio = { speed = 1.05, high = 1.5 },
		},
	},
	Godslayer_Spear = {
		class = "heavy",
		trail = { fromRGB(255, 250, 230), fromRGB(255, 186, 40) },
		accent = fromRGB(255, 214, 110),
		audio = { speed = 0.86, volume = 1, low = 3, high = -1.5, var = 0.015 },
	},

	Starpiercer_Owner = {
		class = "heavy",
		trail = { fromRGB(255, 120, 200), fromRGB(120, 90, 255) },
		accent = fromRGB(255, 200, 120),
		audio = { speed = 0.86, volume = 1, low = 3, high = -1.5, var = 0.015 },
	},
	Starpiercer_Spear = {
		class = "heavy",
		trail = { fromRGB(248, 232, 255), fromRGB(140, 50, 255) },
		accent = fromRGB(215, 140, 255),
		audio = { speed = 0.86, volume = 1, low = 3, high = -1.5, var = 0.015 },
	},
	Elemental_Twins = {
		class = "dual",
		trail = { fromRGB(255, 250, 235), fromRGB(235, 52, 24) },
		trailL = { fromRGB(255, 255, 255), fromRGB(30, 140, 255) },
		accent = fromRGB(255, 150, 80),
		audio = { speed = 1.06, volume = 0.95, high = 1.5, var = 0.02 },
		set = {
			R = "Elemental_Fire_Spear", L = "Elemental_Water_Spear",

			rHot = fromRGB(255, 120, 40), rDeep = fromRGB(235, 52, 24), rLight = fromRGB(255, 250, 235),
			lHot = fromRGB(120, 225, 255), lDeep = fromRGB(30, 140, 255), lLight = fromRGB(255, 255, 255),
			core = fromRGB(255, 250, 235), mistA = fromRGB(245, 248, 255), mistB = fromRGB(200, 210, 222),
			lGrav = -30,
			rGrav = 8,
			coreZ = 1.9,
			forcedPerfect = true,
			throwAudio = nil,
		},
	},
	VIP_Kingmaker = {
		class = "single",
		trail = { fromRGB(255, 250, 214), fromRGB(255, 150, 10) },
		accent = fromRGB(255, 200, 60),
		audio = { speed = 1.02, volume = 1, high = 2 },
	},
	Hunter_ThunderFang = {
		class = "single",
		trail = { fromRGB(255, 250, 190), fromRGB(50, 120, 255) },
		accent = fromRGB(110, 180, 255),
		audio = { speed = 1.04, volume = 1, high = 1.5 },
	},
	Hunter_FrostMonarch = {
		class = "single",
		trail = { fromRGB(240, 252, 255), fromRGB(60, 170, 255) },
		accent = fromRGB(150, 226, 255),
		audio = { speed = 1, volume = 1, high = 1 },
	},
	Hunter_Phoenix = {
		class = "heavy",
		trail = { fromRGB(255, 236, 170), fromRGB(255, 70, 10) },
		accent = fromRGB(255, 150, 50),
		audio = { speed = 0.88, volume = 1, low = 2.5, high = -1, var = 0.015 },
	},
	Hunter_Dreadwyrm = {
		class = "heavy",
		moves = "wyrm",
		trail = { fromRGB(255, 214, 160), fromRGB(255, 34, 10) },
		accent = fromRGB(255, 80, 40),
		audio = { speed = 0.84, volume = 1, low = 3, high = -1, var = 0.015 },
	},
	Supernova_Celestial = {
		class = "single",
		trail = { fromRGB(255, 240, 255), fromRGB(190, 60, 240) },
		accent = fromRGB(240, 140, 255),
		audio = { speed = 0.98, volume = 1, low = 1, high = 1 },
	},
	Veyroth_Greatsword = {
		class = "heavy",
		trail = { fromRGB(255, 226, 140), fromRGB(130, 60, 220) },
		accent = fromRGB(255, 170, 50),
		audio = { speed = 0.86, volume = 1, low = 3, high = -1, var = 0.015 },
	},
	Eclipse_Devourer = {
		class = "heavy",
		trail = { fromRGB(255, 214, 120), fromRGB(210, 30, 0) },
		accent = fromRGB(255, 120, 30),
		audio = { speed = 0.84, volume = 1, low = 3.5, high = -1.5, var = 0.015 },
	},
}
WeaponStyle.Weapons.Genesis_Twins.autoPerfect = true
WeaponStyle.Weapons.Godslayer_Spear.autoPerfect = true
WeaponStyle.Weapons.Hunter_FrostMonarch.autoPerfect = true
WeaponStyle.Weapons.Hunter_Phoenix.autoPerfect = true
WeaponStyle.Weapons.Hunter_Dreadwyrm.autoPerfect = true
function WeaponStyle.AutoPerfect(value): boolean
	local weapon = type(value) == "string" and WeaponStyle.Weapons[value] or nil
	if not weapon then return false end
	return weapon.autoPerfect == true or weapon.set ~= nil and weapon.set.forcedPerfect == true
end

function WeaponStyle.DualSet(value)
	local weapon = type(value) == "string" and WeaponStyle.Weapons[value] or nil
	return weapon and weapon.set or nil
end

WeaponStyle.Default = {
	class = "single",
	trail = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 220, 230) },
	accent = nil,
	audio = nil,
}

function WeaponStyle.Get(value)
	return type(value) == "string" and WeaponStyle.Weapons[value] or WeaponStyle.Default
end

function WeaponStyle.OfChar(instance)
	return WeaponStyle.Get(instance and instance:GetAttribute("SpearId"))
end

function WeaponStyle.Has(value): boolean
	return type(value) == "string" and WeaponStyle.Weapons[value] ~= nil
end

function WeaponStyle.Trail(value, kind: string?): ColorSequence
	local result = WeaponStyle.Get(value)
	local v = kind == "L" and result.trailL or result.trail
	return ColorSequence.new(v[1], v[2])
end

local random = Random.new()
function WeaponStyle.ApplyAudio(value, parent, options)
	local result = WeaponStyle.Get(value)
	local audio = result.audio
	if not audio and not options then return end
	local audio2 = audio or {}
	local options2 = options or {}
	local value2 = (options2.speed or 1) * (audio2.speed or 1)
	local var = options2.var or audio2.var or 0
	if var > 0 then value2 *= 1 + random:NextNumber(-var, var) end
	parent.PlaybackSpeed *= math.clamp(value2, 0.78, 1.2)
	parent.Volume *= math.min((options2.volume or 1) * (audio2.volume or 1), 1.15)
	if audio2.low or audio2.mid or audio2.high then
		local weaponStyleEQ = Instance.new("EqualizerSoundEffect")
		weaponStyleEQ.Name = "WeaponStyleEQ"
		weaponStyleEQ.LowGain, weaponStyleEQ.MidGain, weaponStyleEQ.HighGain = audio2.low or 0, audio2.mid or 0, audio2.high or 0
		weaponStyleEQ.Priority = 5
		weaponStyleEQ.Parent = parent
	end
end

return WeaponStyle