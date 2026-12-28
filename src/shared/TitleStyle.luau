local RunService = game:GetService("RunService")
local TitleConfig = require(script.Parent:WaitForChild("TitleConfig"))

local TitleStyle = {}
local FredokaOne = Enum.Font.FredokaOne
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

TitleStyle.Defs = {
	Common = {
		ink = rgb(30, 34, 46),
		static = { rgb(255, 255, 255), rgb(226, 231, 240), rgb(150, 160, 178) },
		gloss = 0.5,
		shade = 0.72,
	},
	Rare = {
		ink = rgb(6, 26, 74),
		static = { rgb(210, 242, 255), rgb(86, 176, 255), rgb(22, 86, 214) },
		gloss = 0.5,
		shade = 0.66,
	},
	Epic = {
		ink = rgb(34, 6, 66),
		static = { rgb(246, 222, 255), rgb(180, 98, 255), rgb(86, 26, 188) },
		gloss = 0.45,
		shade = 0.5,
	},
	Legendary = {
		ink = rgb(76, 36, 0), static = { rgb(255, 250, 206), rgb(255, 208, 64), rgb(206, 112, 8) }, gloss = 0.42, shade = 0.55,
		sheen = { color = rgb(255, 255, 238), peak = 0, width = 0.07, period = 3, glide = 1 },
	},
	Mythic = {
		ink = rgb(44, 0, 8),
		flow = { rgb(176, 16, 40), rgb(236, 34, 58), rgb(255, 128, 124), rgb(214, 22, 48), rgb(160, 10, 34) },
		speed = 0.11,
		span = 0.75,
		rot = 10,
		gloss = 0.55,
		shade = 0.6,
	},

	Secret = {
		ink = rgb(4, 6, 18), rim = rgb(150, 236, 255), rimK = 0.42,
		flow = {
			rgb(30, 24, 80),
			rgb(44, 86, 156),
			rgb(170, 255, 238),
			rgb(64, 48, 150),
			rgb(28, 28, 84),
			rgb(132, 206, 255),
		},
		speed = 0.085,
		span = 0.7,
		rot = 10,
		gloss = 0.62,
		shade = 0.62,
	},
	Divine = {
		ink = rgb(100, 64, 0), rim = rgb(255, 252, 236), rimK = 0.38,
		flow = { rgb(255, 255, 255), rgb(255, 232, 150), rgb(255, 250, 230), rgb(255, 210, 92) }, speed = 0.1, span = 0.7, rot = 10, gloss = 0.4,
		shade = 0.72,
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.08, period = 2.6, glide = 1.2 },
	},
	Cosmic = {
		ink = rgb(22, 8, 50),
		rainbow = true,
		sat = 0.6,
		speed = 0.12,
		span = 0.85,
		rot = 10,
		gloss = 0.48,
		shade = 0.62,
	},

	Admin = {
		font = Font.new("rbxasset://fonts/families/Sarpanch.json", Enum.FontWeight.Bold), outlineK = 0.75, ink = rgb(34, 2, 6),
		flow = { rgb(255, 84, 72), rgb(214, 16, 30), rgb(255, 128, 104), rgb(232, 28, 38), rgb(178, 8, 24) }, speed = 0.06, span = 0.9, rot = 10,
		gloss = 0.5, shade = 0.35,
		sheen = { color = rgb(255, 226, 220), peak = 0.4, width = 0.08, period = 3.6, glide = 1.4 },
	},
	Owner = {
		font = Font.fromName("Fondamento", Enum.FontWeight.Regular), noShadow = true, outlineK = 0.42, ink = rgb(28, 0, 8),
		rim = rgb(255, 96, 118), rimK = 0.2, rimPulse = 0.35,
		glow = { { k = 3.6, color = rgb(140, 6, 34), t = 0.84 }, { k = 2.1, color = rgb(196, 22, 54), t = 0.66 } }, glowPulse = 0.07,
		flow = { rgb(158, 20, 50), rgb(96, 6, 28), rgb(198, 40, 72), rgb(124, 12, 40), rgb(74, 4, 22) }, speed = 0.05, span = 0.9, rot = 8, gloss = 0.6,
		shade = 0.5,

		sheen = { color = rgb(255, 214, 220), peak = 0.12, width = 0.06, period = 3.2, glide = 3.2 },
		sheen2 = { color = rgb(255, 46, 78), peak = 0.3, width = 0.22, period = 4.4, glide = 4.4, phase = 0.45 },
	},
}

local function fam(p: string, p2, flag: boolean?)
	return Font.new(
		"rbxasset://fonts/families/" .. p .. ".json",
		p2,
		if flag then Enum.FontStyle.Italic else Enum.FontStyle.Normal
	)
end
local Bold, Heavy, Regular = Enum.FontWeight.Bold, Enum.FontWeight.Heavy, Enum.FontWeight.Regular
local sheen = { color = rgb(255, 255, 240), peak = 0.05, width = 0.07, period = 3.2, glide = 1 }
TitleStyle.ById = {
	VIP = {
		font = fam("LuckiestGuy", Regular), ink = rgb(38, 20, 4), outlineK = 0.85, noShadow = true, rim = rgb(255, 244, 200), rimK = 0.22,
		flow = {
			rgb(255, 252, 224),
			rgb(255, 210, 72),
			rgb(226, 142, 16),
			rgb(255, 200, 52),
			rgb(255, 244, 184),
			rgb(240, 164, 30),
		},
		speed = 0.12, span = 0.8, rot = 16, gloss = 0.3, shade = 0.4,
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.07, period = 2.4, glide = 0.9 },
		sheen2 = { color = rgb(150, 226, 255), peak = 0.18, width = 0.2, period = 3.6, glide = 2.2, phase = 0.5 },
	},
	Thrower = {
		font = fam("GothamSSm", Heavy),
		ink = rgb(34, 38, 50),
		static = { rgb(255, 255, 255), rgb(220, 225, 234), rgb(146, 154, 170) },
		gloss = 0.55,
		shade = 0.75,
	},
	Collector = {
		font = Font.fromEnum(Enum.Font.FredokaOne),
		ink = rgb(44, 38, 32),
		static = { rgb(255, 253, 246), rgb(230, 224, 212), rgb(164, 154, 140) },
		gloss = 0.55,
		shade = 0.75,
	},

	Skilled = {
		font = fam("Montserrat", Heavy, true),
		ink = rgb(6, 24, 70),
		static = { rgb(206, 238, 255), rgb(70, 172, 255), rgb(18, 80, 210) },
		gloss = 0.5,
		shade = 0.66,
	},
	Hunter = {
		font = fam("Kalam", Bold),
		ink = rgb(4, 30, 48),
		static = { rgb(196, 248, 255), rgb(44, 176, 214), rgb(10, 92, 140) },
		gloss = 0.5,
		shade = 0.66,
	},
	Explorer = {
		font = fam("DenkOne", Regular),
		ink = rgb(6, 30, 78),
		static = { rgb(222, 250, 255), rgb(84, 204, 255), rgb(28, 112, 230) },
		gloss = 0.5,
		shade = 0.66,
	},
	Landlord = {
		font = fam("Ubuntu", Bold),
		ink = rgb(10, 18, 70),
		static = { rgb(218, 228, 255), rgb(96, 134, 255), rgb(34, 54, 192) },
		gloss = 0.5,
		shade = 0.62,
	},

	Veteran = {
		font = fam("Oswald", Bold),
		ink = rgb(30, 8, 60),
		static = { rgb(238, 216, 255), rgb(164, 98, 242), rgb(78, 28, 168) },
		gloss = 0.45,
		shade = 0.48,
	},
	BeastHunter = {
		font = fam("PermanentMarker", Regular),
		ink = rgb(38, 4, 50),
		static = { rgb(255, 206, 250), rgb(204, 72, 222), rgb(100, 18, 140) },
		gloss = 0.5,
		shade = 0.5,
	},
	Adventurer = {
		font = fam("Roboto", Heavy, true),
		ink = rgb(28, 10, 70),
		static = { rgb(232, 228, 255), rgb(152, 132, 255), rgb(70, 48, 192) },
		gloss = 0.45,
		shade = 0.5,
	},
	Powerhouse = {
		font = fam("Montserrat", Heavy),
		ink = rgb(34, 4, 60),
		static = { rgb(246, 204, 255), rgb(180, 62, 255), rgb(94, 10, 178) },
		gloss = 0.45,
		shade = 0.46,
	},
	Tester = {
		font = fam("Nunito", Heavy),
		ink = rgb(24, 10, 60),
		static = { rgb(224, 222, 255), rgb(132, 112, 242), rgb(60, 40, 160) },
		gloss = 0.45,
		shade = 0.5,
	},

	SpearMaster = {
		font = fam("Sarpanch", Heavy),
		ink = rgb(70, 34, 0),
		static = { rgb(255, 250, 212), rgb(255, 206, 70), rgb(196, 108, 8) },
		gloss = 0.42,
		shade = 0.55,
		sheen = sheen,
	},
	BeastMaster = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(62, 22, 0),
		static = { rgb(255, 238, 176), rgb(244, 162, 40), rgb(168, 76, 6) }, gloss = 0.45, shade = 0.5,
		sheen = { color = rgb(255, 244, 210), peak = 0.1, width = 0.08, period = 3.8, glide = 1.2 },
	},
	Conqueror = {
		font = fam("AccanthisADFStd", Bold), ink = rgb(54, 28, 4),
		static = { rgb(255, 246, 206), rgb(222, 172, 72), rgb(138, 88, 30) }, gloss = 0.4, shade = 0.55,
		sheen = { color = rgb(255, 250, 226), peak = 0.08, width = 0.06, period = 4.2, glide = 1.3 },
	},
	Arsenal = {
		font = fam("Sarpanch", Bold), ink = rgb(30, 22, 6), outlineK = 1,
		static = { rgb(255, 255, 246), rgb(236, 210, 130), rgb(150, 124, 70) }, gloss = 0.4, shade = 0.55,
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.05, period = 2.6, glide = 0.8 },
	},
	OG = {
		font = fam("Arimo", Bold, true), ink = rgb(22, 12, 0),
		static = { rgb(255, 244, 160), rgb(255, 192, 30), rgb(212, 118, 0) }, gloss = 0.4, shade = 0.5,
		sheen = { color = rgb(255, 255, 230), peak = 0, width = 0.08, period = 3, glide = 1 },
	},
	Unstoppable = {
		font = fam("TitilliumWeb", Heavy, true),
		ink = rgb(48, 4, 0),
		flow = { rgb(255, 112, 44), rgb(222, 30, 30), rgb(255, 164, 64), rgb(170, 10, 20) },
		speed = 0.17,
		span = 0.8,
		rot = 10,
		gloss = 0.5,
		shade = 0.55,
	},
	Lucky = {
		font = fam("LuckiestGuy", Regular), ink = rgb(44, 0, 10),
		flow = { rgb(255, 64, 92), rgb(176, 6, 40), rgb(255, 150, 170), rgb(138, 0, 30) }, speed = 0.1, span = 0.8, rot = 10, gloss = 0.5, shade = 0.55,
		sheen = { color = rgb(255, 230, 170), peak = 0.15, width = 0.06, period = 3.4, glide = 1 },
	},
	Celestial = {
		font = fam("JosefinSans", Bold), ink = rgb(76, 54, 8), outlineK = 0.6,
		flow = { rgb(255, 252, 238), rgb(255, 214, 120), rgb(255, 246, 214), rgb(232, 172, 60) }, speed = 0.08, span = 0.75, rot = 10, gloss = 0.45,
		shade = 0.65,
		glow = { { k = 3, color = rgb(255, 214, 120), t = 0.82 } },
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.07, period = 3, glide = 1.1 },
	},

	RoseEmpress = {
		font = fam("Merriweather", Bold, true), ink = rgb(92, 0, 40), outlineK = 0.75,
		flow = { rgb(255, 150, 196), rgb(236, 52, 124), rgb(255, 206, 226), rgb(204, 22, 96), rgb(255, 112, 170) }, speed = 0.09, span = 0.8,
		rot = 10, gloss = 0.5, shade = 0.58,
		glow = { { k = 3, color = rgb(255, 90, 160), t = 0.82 } },
		sheen = { color = rgb(255, 240, 248), peak = 0.05, width = 0.07, period = 3.2, glide = 1.1 },
	},
	BlackDahlia = {
		font = fam("AccanthisADFStd", Bold), ink = rgb(206, 178, 240), outlineK = 0.85, rim = rgb(168, 110, 230), rimK = 0.22,
		flow = { rgb(58, 50, 70), rgb(18, 16, 24), rgb(96, 78, 116), rgb(30, 26, 38), rgb(10, 9, 14) }, speed = 0.07, span = 0.8, rot = 10, gloss = 0.35,
		shade = 0.5,
		glow = { { k = 3, color = rgb(90, 40, 140), t = 0.8 } },
		sheen = { color = rgb(214, 186, 255), peak = 0.2, width = 0.06, period = 3.6, glide = 1.2 },
	},
	Creator = {
		font = fam("SpecialElite", Regular),
		ink = rgb(40, 0, 30),
		flow = { rgb(255, 84, 172), rgb(200, 20, 92), rgb(255, 154, 212), rgb(150, 10, 70) },
		speed = 0.1,
		span = 0.8,
		rot = 10,
		gloss = 0.5,
		shade = 0.55,
	},

	Limitless = {
		font = fam("Michroma", Regular), ink = rgb(4, 8, 30), outlineK = 0.6, rim = rgb(150, 236, 255), rimK = 0.3,
		flow = { rgb(110, 90, 240), rgb(110, 190, 255), rgb(210, 255, 252), rgb(160, 110, 255), rgb(80, 110, 230) }, speed = 0.09, span = 0.7,
		rot = 10, gloss = 0.55, shade = 0.62,
		glow = { { k = 3, color = rgb(100, 170, 255), t = 0.84 } },
	},
	TheChosen = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(10, 10, 22), outlineK = 0.6, rim = rgb(255, 255, 255), rimK = 0.26,
		flow = { rgb(228, 234, 255), rgb(140, 150, 196), rgb(255, 255, 255), rgb(104, 114, 166) }, speed = 0.06, span = 0.7, rot = 10, gloss = 0.5,
		shade = 0.6,
		glow = { { k = 3.2, color = rgb(220, 228, 255), t = 0.8 } },
	},
	Developer = {
		font = fam("RobotoMono", Bold), ink = rgb(0, 20, 16), outlineK = 0.7, rim = rgb(120, 255, 200), rimK = 0.26,
		flow = { rgb(18, 80, 60), rgb(60, 222, 160), rgb(200, 255, 230), rgb(30, 140, 120) }, speed = 0.12, span = 0.8, rot = 0, gloss = 0.6,
		shade = 0.6,
		glow = { { k = 3, color = rgb(60, 220, 160), t = 0.84 } },
	},
	Blessed = {
		font = fam("Merriweather", Bold, true), ink = rgb(100, 64, 0), outlineK = 0.6, rim = rgb(255, 252, 236), rimK = 0.3,
		flow = { rgb(255, 255, 255), rgb(255, 232, 150), rgb(255, 250, 230), rgb(255, 210, 92) }, speed = 0.1, span = 0.7, rot = 10, gloss = 0.4,
		shade = 0.72,
		glow = { { k = 3.4, color = rgb(255, 220, 120), t = 0.8 } },
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.08, period = 2.6, glide = 1.2 },
	},
	Perfectionist = {
		font = fam("JosefinSans", Regular), ink = rgb(60, 66, 84), outlineK = 0.55, rim = rgb(255, 255, 255), rimK = 0.3,
		flow = { rgb(255, 255, 255), rgb(212, 224, 240), rgb(255, 248, 226), rgb(186, 198, 220) }, speed = 0.07, span = 0.7, rot = 10, gloss = 0.4,
		shade = 0.7,
		glow = { { k = 3, color = rgb(230, 240, 255), t = 0.82 } },
		sheen = { color = rgb(255, 250, 220), peak = 0, width = 0.06, period = 2.8, glide = 1 },
	},
	Egg1 = {
		font = fam("LuckiestGuy", Regular),
		ink = rgb(30, 44, 10),
		static = { rgb(255, 252, 222), rgb(190, 236, 116), rgb(92, 170, 54) },
		gloss = 0.45,
		shade = 0.5,
	},
	Egg2 = {
		font = fam("LuckiestGuy", Regular), ink = rgb(54, 12, 0),
		flow = { rgb(255, 236, 130), rgb(255, 132, 30), rgb(214, 42, 10), rgb(255, 176, 60) }, speed = 0.12, span = 0.8, rot = 90, gloss = 0.45,
		shade = 0.55,
		glow = { { k = 3, color = rgb(255, 110, 30), t = 0.86 } },
	},
	Egg3 = {
		font = fam("LuckiestGuy", Regular), ink = rgb(26, 0, 48), outlineK = 0.8,
		flow = { rgb(250, 214, 255), rgb(196, 70, 255), rgb(96, 24, 210), rgb(236, 130, 255) }, speed = 0.12, span = 0.8, rot = 20, gloss = 0.45,
		shade = 0.55,
		glow = { { k = 3.2, color = rgb(190, 70, 255), t = 0.82 } },
		sheen = { color = rgb(255, 235, 255), peak = 0, width = 0.06, period = 3, glide = 1 },
	},
	Egg4 = {
		font = fam("LuckiestGuy", Regular), ink = rgb(60, 26, 0), outlineK = 0.8, rim = rgb(255, 250, 220), rimK = 0.28,
		flow = {
			rgb(255, 250, 190),
			rgb(255, 190, 40),
			rgb(255, 120, 170),
			rgb(120, 220, 255),
			rgb(190, 130, 255),
			rgb(255, 214, 80),
		},
		speed = 0.12, span = 0.9, rot = 10, gloss = 0.45, shade = 0.62,
		glow = { { k = 3.4, color = rgb(255, 200, 90), t = 0.8 } },
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.07, period = 2.6, glide = 1.1 },
	},
	Godlike = {
		font = fam("Bangers", Regular), ink = rgb(22, 8, 50), rainbow = true, sat = 0.62, speed = 0.13, span = 0.85, rot = 10, gloss = 0.48, shade = 0.62,
		glow = { { k = 3.2, color = rgb(200, 170, 255), t = 0.84 } },
	},
	Riftwalker = {
		font = fam("TitilliumWeb", Heavy, true),
		ink = rgb(6, 22, 62),
		static = { rgb(224, 252, 255), rgb(84, 214, 255), rgb(44, 92, 226) },
		gloss = 0.5,
		shade = 0.62,
	},
	Corrupted = {
		font = fam("GrenzeGotisch", Heavy),
		ink = rgb(26, 0, 44),
		static = { rgb(250, 212, 255), rgb(196, 70, 255), rgb(84, 10, 160) },
		gloss = 0.5,
		shade = 0.48,
	},

	Lightbearer = {
		font = fam("AccanthisADFStd", Bold),
		ink = rgb(84, 48, 4),
		static = { rgb(255, 254, 236), rgb(255, 224, 132), rgb(232, 158, 36) },
		gloss = 0.45,
		shade = 0.5,
		sheen = sheen,
	},
	Shadowbound = {
		font = fam("GrenzeGotisch", Heavy),
		ink = rgb(4, 8, 28),
		outlineK = 0.7,
		flow = { rgb(196, 230, 255), rgb(86, 140, 255), rgb(26, 44, 130), rgb(110, 170, 255) },
		speed = 0.06,
		span = 0.8,
		rot = 8,
		gloss = 0.5,
		shade = 0.55,
	},
	Watcher = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(26, 8, 40), outlineK = 0.65, rim = rgb(255, 196, 96), rimK = 0.3,
		flow = { rgb(255, 232, 170), rgb(255, 170, 60), rgb(150, 74, 220), rgb(255, 196, 110) }, speed = 0.06, span = 0.8, rot = 0, gloss = 0.5,
		shade = 0.5,
		glow = { { k = 3, color = rgb(255, 160, 70), t = 0.84 } },
	},
	Eternal = {
		font = fam("AccanthisADFStd", Bold), ink = rgb(44, 8, 58), outlineK = 0.65, rim = rgb(255, 214, 240), rimK = 0.3,
		flow = { rgb(255, 250, 230), rgb(255, 176, 222), rgb(176, 110, 255), rgb(255, 214, 140) }, speed = 0.08, span = 0.8, rot = 12, gloss = 0.5,
		shade = 0.55,
		glow = { { k = 3.4, color = rgb(214, 110, 255), t = 0.8 } },
	},
	EclipseHunter = {
		font = fam("Sarpanch", Heavy),
		ink = rgb(34, 14, 56),
		static = { rgb(255, 232, 176), rgb(236, 158, 66), rgb(134, 70, 206) },
		gloss = 0.42,
		shade = 0.5,
	},
	EclipseMaster = {
		font = fam("DenkOne", Regular),
		ink = rgb(28, 10, 46),
		outlineK = 0.7,
		static = { rgb(255, 240, 196), rgb(255, 184, 74), rgb(150, 80, 226) },
		gloss = 0.45,
		shade = 0.5,
		sheen = sheen,
	},
	EclipseLord = {
		font = fam("GrenzeGotisch", Heavy),
		ink = rgb(22, 6, 38),
		outlineK = 0.65,
		rim = rgb(255, 190, 90),
		rimK = 0.3,
		flow = { rgb(255, 238, 190), rgb(255, 176, 66), rgb(158, 84, 255), rgb(255, 204, 120) },
		speed = 0.06,
		span = 0.8,
		rot = 0,
		gloss = 0.5,
		shade = 0.5,
	},
	BlackSun = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(48, 8, 4), outlineK = 0.66, rim = rgb(255, 196, 84), rimK = 0.32,
		flow = { rgb(255, 244, 196), rgb(255, 178, 48), rgb(255, 84, 18), rgb(255, 206, 96) }, speed = 0.08, span = 0.85, rot = 6, gloss = 0.5,
		shade = 0.55,
		glow = { { k = 3.4, color = rgb(255, 110, 24), t = 0.78 } },
	},
	Overlord = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(60, 0, 8), outlineK = 0.7, rim = rgb(255, 40, 52), rimK = 0.34,
		flow = { rgb(255, 255, 255), rgb(255, 214, 208), rgb(255, 52, 60), rgb(255, 246, 244) }, speed = 0.09, span = 0.8, rot = 10, gloss = 0.5,
		shade = 0.6,
		glow = { { k = 3.8, color = rgb(255, 20, 36), t = 0.76 } },
	},
	Sealbreaker = {
		font = fam("Sarpanch", Heavy),
		ink = rgb(64, 20, 0),
		static = { rgb(255, 240, 206), rgb(255, 158, 62), rgb(196, 66, 12) },
		gloss = 0.42,
		shade = 0.5,
		sheen = sheen,
	},
	Titanborn = {
		font = fam("Roboto", Heavy), ink = rgb(44, 26, 14),
		static = { rgb(255, 242, 220), rgb(226, 172, 116), rgb(128, 80, 48) }, gloss = 0.45, shade = 0.46,
		sheen = { color = rgb(255, 246, 226), peak = 0.1, width = 0.08, period = 4.4, glide = 1.5 },
	},
	Stormcaller = {
		font = fam("Michroma", Regular), ink = rgb(2, 14, 54), outlineK = 0.7,
		flow = { rgb(96, 176, 255), rgb(34, 96, 236), rgb(232, 248, 255), rgb(60, 140, 255), rgb(20, 60, 190) }, speed = 0.2, span = 0.8, rot = 10,
		gloss = 0.5, shade = 0.58,
		glow = { { k = 3, color = rgb(70, 150, 255), t = 0.82 } },
	},
	Timeless = {
		font = fam("AccanthisADFStd", Bold), ink = rgb(64, 42, 10), outlineK = 0.7,
		flow = { rgb(255, 246, 220), rgb(222, 182, 104), rgb(255, 254, 242), rgb(178, 134, 68) }, speed = 0.05, span = 0.8, rot = 0, gloss = 0.45,
		shade = 0.6,
		glow = { { k = 3, color = rgb(236, 200, 122), t = 0.84 } },
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.05, period = 1, glide = 0.5 },
	},
	VoidSovereign = {
		font = fam("GrenzeGotisch", Heavy), ink = rgb(10, 4, 24), outlineK = 0.6, rim = rgb(196, 150, 255), rimK = 0.3,
		flow = { rgb(60, 26, 116), rgb(150, 84, 255), rgb(236, 220, 255), rgb(104, 50, 200), rgb(36, 14, 74) }, speed = 0.07, span = 0.75, rot = 10,
		gloss = 0.55, shade = 0.55,
		glow = { { k = 3.2, color = rgb(140, 80, 255), t = 0.8 } },
	},
	Worldeater = {
		font = fam("DenkOne", Regular), ink = rgb(8, 4, 24), outlineK = 0.7, rim = rgb(210, 190, 255), rimK = 0.26,
		flow = {
			rgb(126, 96, 255),
			rgb(255, 150, 226),
			rgb(52, 30, 120),
			rgb(130, 214, 255),
			rgb(246, 236, 255),
			rgb(70, 40, 160),
		},
		speed = 0.11, span = 0.85, rot = 10, gloss = 0.5, shade = 0.55,
		glow = { { k = 3.4, color = rgb(130, 100, 255), t = 0.8 } },
		sheen = { color = rgb(255, 255, 255), peak = 0.05, width = 0.06, period = 3, glide = 1 },
	},
	Champion = {
		font = fam("TitilliumWeb", Heavy), ink = rgb(50, 30, 0), outlineK = 0.8,
		flow = { rgb(255, 230, 120), rgb(255, 140, 200), rgb(140, 220, 255), rgb(255, 250, 200), rgb(255, 176, 60) }, speed = 0.1, span = 0.9,
		rot = 10, gloss = 0.45, shade = 0.6,
		glow = { { k = 3, color = rgb(255, 210, 120), t = 0.84 } },
		sheen = { color = rgb(255, 255, 255), peak = 0, width = 0.06, period = 3, glide = 1 },
	},
}
local function seq3(static): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, static[1]),
		ColorSequenceKeypoint.new(0.5, static[2]),
		ColorSequenceKeypoint.new(1, static[3]),
	})
end
local function samplePalette(flow, p: number)
	local len = #flow
	local product = p % 1 * len
	local rounded = math.floor(product)
	local alpha = product - rounded
	alpha = alpha * alpha * (3 - alpha * 2)
	return flow[rounded % len + 1]:Lerp(flow[(rounded + 1) % len + 1], alpha)
end

local function flowSeq(def, p: number): ColorSequence
	local colorSequenceKeypoints = table.create(9)
	for i = 0, 8 do
		local time = i / 8
		local difference = time * (def.span or 0.8) - p * (def.speed or 0.1)
		colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(
			time,
			if def.rainbow then Color3.fromHSV(difference % 1, def.sat or 0.6, 1) else samplePalette(def.flow, difference)
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function sheenSeq(peak: number, width: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5 - width * 1.8, 1), NumberSequenceKeypoint.new(
			0.5 - width * 0.5,
			peak + (1 - peak) * 0.4
		),
		NumberSequenceKeypoint.new(0.5, peak), NumberSequenceKeypoint.new(width * 0.5 + 0.5, peak + (1 - peak) * 0.4), NumberSequenceKeypoint.new(width * 1.8 + 0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local set = {}
local done = false
local elapsed = 0
local function step(dt: number)
	elapsed += dt
	if elapsed < 1 / 30 then return end
	elapsed = 0
	local now = os.clock()
	for k in pairs(set) do
		if k.active and k.root.Parent then
			local def = k.def
			if def.flow or def.rainbow then k.grad.Color = flowSeq(def, now + k.phase) end
			if k.sheenGrad then
				local sheen = def.sheen
				local ratio = (now + k.phase) % sheen.period / sheen.glide
				k.sheenGrad.Offset = Vector2.new(if ratio <= 1 then -1.2 + 2.4 * ratio else 1.2, 0)
			end
			if k.sheenGrad2 then
				local sheen2 = def.sheen2
				local ratio = (now + k.phase + sheen2.period * (sheen2.phase or 0)) % sheen2.period / sheen2.glide
				k.sheenGrad2.Offset = Vector2.new(if ratio <= 1 then -1.2 + 2.4 * ratio else 1.2, 0)
			end
			if def.rimPulse and k.rimStroke then
				k.rimStroke.Transparency = def.rimPulse * (math.sin((now + k.phase) * 2.3) * 0.5 + 0.5)
			end
			if def.glowPulse and k.glows then
				local product = math.sin((now + k.phase) * 1.7) * def.glowPulse
				for _, glow in ipairs(k.glows) do
					glow.s.Transparency = math.clamp(glow.t + product, 0, 1)
				end
			end
		end
	end
end
local function ensureLoop()
	if done or not RunService:IsClient() then return end
	done = true
	RunService.Heartbeat:Connect(step)
end

local class = {}
class.__index = class

local function layer(data, name: string, textColor: Color3, zIndex: number)
	local o = data.o
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	if data.def and data.def.font then
		textLabel.FontFace = data.def.font
	else
		textLabel.Font = FredokaOne
	end
	textLabel.Text = data.text
	textLabel.TextScaled = true
	textLabel.TextColor3 = textColor
	textLabel.TextXAlignment = o.align or Enum.TextXAlignment.Center
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.ZIndex = zIndex
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = o.textSize or 24
	uiTextSizeConstraint.MinTextSize = 1
	uiTextSizeConstraint.Parent = textLabel
	textLabel.Parent = data.root
	return textLabel
end
local function addStroke(object, parent, color: Color3, p: number, transparency: number?)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Transparency = transparency or 0
	uiStroke.Parent = parent
	table.insert(object.strokes, { s = uiStroke, k = p })
end

function TitleStyle.Build(parent, title: string?, options)
	options = options or {}
	local z = options.z or 2
	local titleText = Instance.new("Frame")
	titleText.Name = "TitleText"
	titleText.BackgroundTransparency = 1
	titleText.Size = options.size or UDim2.fromScale(1, 1)
	titleText.Position = options.position or UDim2.new()
	titleText.AnchorPoint = options.anchor or Vector2.zero
	titleText.ZIndex = z
	titleText.Parent = parent
	local self = setmetatable({
		root = titleText,
		o = options,
		z = z,
		phase = math.random() * 10,
		active = true,
		strokes = {},
		px = options.stroke or 2.5,
	}, class)
	self:SetTitle(title)
	return self
end

function class:SetTitle(titleId: string?)
	for _, child in ipairs(self.root:GetChildren()) do
		child:Destroy()
	end
	set[self] = nil
	self.grad = nil
	self.sheenGrad = nil
	self.shadow = nil
	self.sheenGrad2 = nil
	self.glows = nil
	self.rimStroke = nil
	self.strokes = {}
	self.titleId = titleId
	local title = TitleConfig.Title(titleId)
	if not title then return end
	local def = TitleStyle.ById[titleId] or TitleStyle.Defs[title.Style] or TitleStyle.Defs.Common
	self.def = def

	self.text = if self.o.brackets then "[" .. title.Text .. "]" else title.Text
	local z = self.z

	self.glows = {}
	for i, v in ipairs(def.glow or {}) do
		local textLabel = layer(self, "Glow" .. i, v.color, z)
		addStroke(self, textLabel, v.color, v.k, v.t)
		table.insert(self.glows, { s = self.strokes[#self.strokes].s, t = v.t })
	end

	if not def.noShadow then
		local shadow = layer(self, "Shadow", def.ink, z)
		shadow.TextTransparency = 0.45
		addStroke(self, shadow, def.ink, 1, 0.45)
		self.shadow = shadow
	end

	local textLabel = layer(self, "Outline", def.ink, z + 1)
	addStroke(self, textLabel, def.ink, def.outlineK or 1)

	if def.rim then
		local textLabel2 = layer(self, "Rim", def.rim, z + 2)
		addStroke(self, textLabel2, def.rim, def.rimK or 0.4)
		self.rimStroke = self.strokes[#self.strokes].s
	end

	local textLabel2 = layer(self, "Letters", Color3.new(1, 1, 1), z + 3)
	local uiGradient = Instance.new("UIGradient")
	if def.static then
		uiGradient.Rotation = 90
		uiGradient.Color = seq3(def.static)
	else
		uiGradient.Rotation = def.rot or 0
		uiGradient.Color = flowSeq(def, self.phase)
	end
	uiGradient.Parent = textLabel2
	self.grad = uiGradient

	if def.shade and def.shade < 1 then
		local textLabel3 = layer(self, "Shade", Color3.new(0, 0, 0), z + 4)
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 90
		uiGradient2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.56, 1),
			NumberSequenceKeypoint.new(1, def.shade),
		})
		uiGradient2.Parent = textLabel3
	end
	if def.gloss and def.gloss < 1 then
		local textLabel3 = layer(self, "Gloss", Color3.new(1, 1, 1), z + 5)
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 90
		uiGradient2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, def.gloss),
			NumberSequenceKeypoint.new(0.36, def.gloss + (1 - def.gloss) * 0.55),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient2.Parent = textLabel3
	end
	if def.sheen then
		local textLabel3 = layer(self, "Sheen", def.sheen.color, z + 6)
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 20
		uiGradient2.Transparency = sheenSeq(def.sheen.peak, def.sheen.width)
		uiGradient2.Offset = Vector2.new(-1.2, 0)
		uiGradient2.Parent = textLabel3
		self.sheenGrad = uiGradient2
	end
	if def.sheen2 then
		local textLabel3 = layer(self, "Sheen2", def.sheen2.color, z + 6)
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 14
		uiGradient2.Transparency = sheenSeq(def.sheen2.peak, def.sheen2.width)
		uiGradient2.Offset = Vector2.new(-1.2, 0)
		uiGradient2.Parent = textLabel3
		self.sheenGrad2 = uiGradient2
	end
	self:SetStroke(self.px)
	if def.flow or def.rainbow or def.sheen or def.glowPulse then
		set[self] = true
		ensureLoop()
	end
end

function class:SetStroke(px: number)
	self.px = px
	for _, stroke in ipairs(self.strokes) do
		stroke.s.Thickness = math.max(0.6, px * stroke.k)
	end
	if self.shadow then
		local yOffset = math.max(1, math.floor(px * 0.8 + 0.5))
		self.shadow.Position = UDim2.fromOffset(0, yOffset)
	end
end
function class:SetActive(active: boolean)
	self.active = active
end
function class:Destroy()
	set[self] = nil
	self.root:Destroy()
end

function TitleStyle.ActiveCount()
	local count = 0
	for k in pairs(set) do
		if k.active and k.root.Parent then count += 1 end
	end
	return count
end

require(script.Parent:WaitForChild("TitleDevotion")).Style(TitleStyle.ById, fam, {
	Re = Regular,
	Bo = Bold,
	He = Heavy,
})
return TitleStyle