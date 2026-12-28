local HudAssets = {}

HudAssets.Images = {
	IndexButton = "rbxassetid://84698979413599",
	ShopButton = "rbxassetid://98639149105471",
	AnimalsButton = "rbxassetid://77878792200776",
	XPFrame = "rbxassetid://83608494569029",
	XPFill = "rbxassetid://101185781497041",
	LevelBadge = "rbxassetid://104251795484983",
	LuckBadge = "rbxassetid://111564377893653",
	MoneyPanel = "rbxassetid://130191278967837",
	PowerPanel = "rbxassetid://115259316587157",
}

HudAssets.Icons = {
	CloverCharm = "rbxassetid://114366655385685",
	CloverCharmGray = "rbxassetid://124781878018267",
	Padlock = "rbxassetid://89143242323420",
	PadlockOpen = "rbxassetid://135414553816599",
	CloverCharmBright = "rbxassetid://73488492952156",
	Quests = "rbxassetid://104791784195359",
	UpgradeArrow = "rbxassetid://139891984185250",
	Cash = "rbxassetid://101517631961497",
	Power = "rbxassetid://98063391963069",
	Luck = "rbxassetid://117311692783342",
	Paw = "rbxassetid://85524473265060",
	ShopCart = "rbxassetid://74510255797474",
	ShopBasket = "rbxassetid://74510255797474",
	IndexBook = "rbxassetid://99569750936838",
	SettingsGear = "rbxassetid://120352940913609",
	Spear = "rbxassetid://86206835726589",
	Trophy = "rbxassetid://121433652532728",
	Gift = "rbxassetid://110957386238908",
	Speed = "rbxassetid://81150650615376",
	UpdateLog = "rbxassetid://132169704275952",
	Snowfall = "rbxassetid://74401077505339",
}

HudAssets.Rects = {
	IndexButton = { 12, 153, 180, 180 },
	ShopButton = { 12, 324, 180, 180 },
	AnimalsButton = { 1242, 267, 194, 194 },
	XPFrame = { 70, 530, 347, 87 },
	XPFill = { 125, 578, 265, 22 },
	LevelBadge = { 21, 521, 110, 110 },
	LuckBadge = { 402, 533, 173, 87 },
	MoneyPanel = { 7, 620, 387, 97 },
	PowerPanel = { 7, 706, 387, 97 },

	LevelText = { 36, 564, 80, 48 },
	XPText = { 132, 541, 263, 34 },
	LuckText = { 478, 550, 76, 52 },
	MoneyText = { 128, 640, 240, 58 },
	PowerText = { 128, 726, 240, 58 },

	XPFillVisible = { 103685 / 768, 578, 94075 / 384, 22 },
}

HudAssets.ButtonLabel = { x = 0.07, y = 0.665, w = 0.86, h = 0.27 }

HudAssets.TextStyle = { MaxSize = 46, Stroke = 3.4, Shadow = 3 }

HudAssets.DESIGN_H = 810
HudAssets.DESIGN_W = 1440

function HudAssets.Scale(x: number): number
	return math.clamp(x / HudAssets.DESIGN_H, 0.4, 2)
end

function HudAssets.List()
	local result = {}
	for _, image in pairs(HudAssets.Images) do
		table.insert(result, image)
	end
	for _, icon in pairs(HudAssets.Icons) do
		if icon ~= "" then table.insert(result, icon) end
	end
	return result
end

return HudAssets