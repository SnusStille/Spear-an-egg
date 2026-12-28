local Assets = require(script.Parent:WaitForChild("Assets"))
local Config = {}
Config.Images = Assets.Images
Config.Sounds = Assets.Sounds

Config.Portals = {
	Corruption = {
		From = "DimensionI",
		Model = "CorruptionPortal",
		Look = "Violet",
		CamSide = 1,
		Ask = {
			title = "ENTER REALM II?",
			text = "Are you sure you want to leave Realm I?",
			yes = "ENTER",
		},
	},
	DimensionI = {
		From = "Corruption",
		Model = "DimensionIPortal",
		Look = "Blue",
		CamSide = 1,
		Ask = { title = "RETURN TO REALM I?", text = "Are you sure you want to leave Realm II?", yes = "RETURN" },
	},
}

Config.Arrival = {
	Corruption = {
		Model = "DimensionIPortal",
		Look = "Blue",
		Stand = 11,
		RiftDir = Vector3.new(0.111, 0.602, -0.791),
		Title = { "THE CORRUPTION", "REALM II" },
	},
	DimensionI = { Model = "CorruptionPortal", Look = "Violet", Stand = 11 },
}
Config.Looks = {
	Violet = {
		main = Color3.fromRGB(150, 92, 255),
		pale = Color3.fromRGB(228, 212, 255),
		accent = Color3.fromRGB(104, 142, 255),
		tint = Color3.fromRGB(255, 255, 255),
	},
	Blue = {
		main = Color3.fromRGB(86, 158, 255),
		pale = Color3.fromRGB(208, 230, 255),
		accent = Color3.fromRGB(120, 110, 255),
		tint = Color3.fromRGB(150, 205, 255),
	},
}

Config.T = {
	Pull = 2,
	Slide = 2.55,
	Fail = 3.75,
	Enter = 4.95,
	Void = 5,
	Close = 8,
	Forward = 9.2,
	Build = 10.4,
	Burst = 11.67,
	Card = 12.1,
}

Config.A = { Land = 1.3, Calm = 1.6, Turn = 2.4, Rift = 3.7, TitleIn = 3.9, TitleOut = 6.9, Handover = 6.9, End = 7.7 }
Config.Quick = { Depart = 1.05, Arrive = 0.75 }
Config.Trigger = { Depth = 8.5, HalfWidth = 5 }
Config.Void = { Origin = Vector3.new(0, 3200, 12000) }
Config.Preview = { CardHold = 2 }
Config.TicketLife = 60

Config.Places = {
	[10775920583] = { Open = true, DimensionI = 110001648522881, Corruption = 79212156924855 },
	[10792220563] = {
		Open = true,
		Test = true,
		Manual = true,
		DimensionI = 104905249578599,
		Corruption = 120891529214407,
	},
}
return Config