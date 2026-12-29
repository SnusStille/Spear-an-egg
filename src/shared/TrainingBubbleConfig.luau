local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local TrainingBubbleConfig = {
	Enabled = true,

	SpawnMin = 4,
	SpawnMax = 6,
	FirstDelayMin = 4,
	FirstDelayMax = 6,
	Lifetime = 3,
	ClaimGrace = 0.35,
	ClaimCooldown = 0.12,

	Free = {
		{ Id = "X2", Mult = 2, Chance = 70 },
		{ Id = "X3", Mult = 3, Chance = 25 },
		{
			Id = "X4",
			Mult = 4,
			Chance = 5,
		},
	},
	Paid = {
		Rainbow = {
			Id = "Rainbow",
			Mult = 50,
			Enabled = false,
			ProductId = nil,
		},
	},
}
TrainingBubbleConfig.Paid.Rainbow = {
	Id = "Rainbow",
	Mult = 50,
	Enabled = false,
	ProductId = ShopBindings.Products.TrainX50,
	Robux = 9,
	Lifetime = 5,
	AloneGap = 1.2,
	IntervalMin = 60,
	IntervalMax = 90,
	StudioPreview = true,
}

TrainingBubbleConfig.Style = {
	X2 = {
		Top = Color3.fromRGB(150, 222, 255),
		Mid = Color3.fromRGB(64, 160, 255),
		Deep = Color3.fromRGB(22, 82, 200),
		Rim = Color3.fromRGB(14, 44, 120),
		Glow = Color3.fromRGB(90, 190, 255),
		Sparkles = 3,
	},
	X3 = {
		Top = Color3.fromRGB(226, 176, 255),
		Mid = Color3.fromRGB(162, 92, 255),
		Deep = Color3.fromRGB(88, 32, 196),
		Rim = Color3.fromRGB(46, 14, 110),
		Glow = Color3.fromRGB(186, 120, 255),
		Sparkles = 4,
	},
	X4 = {
		Top = Color3.fromRGB(255, 244, 170),
		Mid = Color3.fromRGB(255, 196, 52),
		Deep = Color3.fromRGB(214, 120, 10),
		Rim = Color3.fromRGB(110, 56, 4),
		Glow = Color3.fromRGB(255, 206, 90),
		Sparkles = 5,
	},
	Rainbow = {
		Top = Color3.fromRGB(255, 255, 255),
		Mid = Color3.fromRGB(255, 255, 255),
		Deep = Color3.fromRGB(200, 200, 220),
		Rim = Color3.fromRGB(40, 30, 70),
		Glow = Color3.fromRGB(255, 190, 240),
		Sparkles = 6,
	},
}

TrainingBubbleConfig.Style.X2.Scale = 1
TrainingBubbleConfig.Style.X3.Scale = 1.1
TrainingBubbleConfig.Style.X4.Scale = 1.2
TrainingBubbleConfig.Style.Rainbow.Scale = 1.9
TrainingBubbleConfig.Style.Rainbow.Bar = {
	Light = Color3.fromRGB(255, 236, 250),
	Mid = Color3.fromRGB(214, 150, 255),
	Deep = Color3.fromRGB(120, 170, 255),
}

TrainingBubbleConfig.Style.X2.Bar = {
	Light = Color3.fromRGB(165, 238, 255),
	Mid = Color3.fromRGB(36, 178, 255),
	Deep = Color3.fromRGB(16, 92, 236),
}
TrainingBubbleConfig.Style.X3.Bar = {
	Light = Color3.fromRGB(236, 196, 255),
	Mid = Color3.fromRGB(176, 98, 255),
	Deep = Color3.fromRGB(104, 40, 214),
}
TrainingBubbleConfig.Style.X4.Bar = {
	Light = Color3.fromRGB(255, 251, 214),
	Mid = Color3.fromRGB(255, 214, 64),
	Deep = Color3.fromRGB(242, 150, 14),
}
TrainingBubbleConfig.Style.X3.Chime = { Vol = 0.22, Pitch = 1.12 }
TrainingBubbleConfig.Style.X4.Chime = { Vol = 0.4, Pitch = 0.94 }
TrainingBubbleConfig.ChimeSound = "rbxassetid://9126073001"

TrainingBubbleConfig.Size = 108
TrainingBubbleConfig.MinSize = 82
TrainingBubbleConfig.MaxSize = 130

function TrainingBubbleConfig.RollFree(unit)
	local total = 0
	for _, tier in ipairs(TrainingBubbleConfig.Free) do total += tier.Chance end
	local roll = unit * total
	for _, tier in ipairs(TrainingBubbleConfig.Free) do
		roll -= tier.Chance
		if roll < 0 then return tier end
	end
	return TrainingBubbleConfig.Free[#TrainingBubbleConfig.Free]
end

function TrainingBubbleConfig.FreeTier(id: string?)
	for _, v in ipairs(TrainingBubbleConfig.Free) do
		if v.Id == id then return v end
	end
	return nil
end

return TrainingBubbleConfig