local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local RobuxShopConfig = require(Shared:WaitForChild("RobuxShopConfig"))
local DailyRewardConfig = require(Shared:WaitForChild("DailyRewardConfig"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local success, result = pcall(function() return require(Shared:WaitForChild("NoticeBanner", 5)) end)

local LocalPlayer = Players.LocalPlayer
local new = UIKit.new
local white = Color3.new(1, 1, 1)
local INK = UIKit.INK
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
local StarterPack = RobuxShopConfig.StarterPack

local function onSale(): boolean
	if StarterPack.SaleEnabled == true then return true end
	return RunService:IsStudio() and ReplicatedStorage:GetAttribute("DebugStarterPack") == true
end
local function owned(): boolean
	return LocalPlayer:GetAttribute("StarterPackOwned") == true
end

local function artFor(it)
	if it.Kind == "Money" then
		local moneyPerSecond = tonumber(LocalPlayer:GetAttribute("MoneyPerSecond")) or 0
		local moneyFor = DailyRewardConfig.MoneyFor(
			it.Minutes or 0,
			moneyPerSecond,
			tonumber(LocalPlayer:GetAttribute("Level")) or 1
		)
		moneyFor = math.max(moneyFor, tonumber(it.MinAmount) or 0)
		return
			ShopFxAssets.Cash4,
			"$" .. NumberFormat.Abbreviate(moneyFor),
			tostring(it.Minutes or 0) .. " MIN OF INCOME",
			rgb(150, 228, 70),
			rgb(40, 120, 20)
	elseif it.Kind == "Boost" then
		local isLuck = it.Boost == "Luck" or it.Boost == "LuckP"
		local text = isLuck and "rbxassetid://129999605379344" or "rbxassetid://91888380548629"
		local text2 = isLuck and "x2 LUCK" or "x2 POWER"
		local text3 = tostring(it.Minutes or 0) .. " MINUTES"
		local v = if isLuck then rgb(64, 222, 178) else rgb(255, 190, 70)

		if isLuck then
			return text, text2, text3, v, (rgb(6, 112, 100))
		end

		return text, text2, text3, v, (rgb(196, 88, 12))
	elseif it.Kind == "VoidCharge" then
		local count = tonumber(it.Count) or 1
		return
			"rbxassetid://117669271733962",
			count .. (count > 1 and " VOID THROWS" or " VOID THROW"),
			"x100 LUCK EACH",
			rgb(160, 104, 255),
			rgb(52, 20, 120)
	end
	return ShopFxAssets.Gift, "REWARD", "", rgb(120, 140, 200), rgb(40, 50, 90)
end

local items = StarterPack.Items or {}

local xOffset = math.max(560, #items * 162 + (#items - 1) * 14 + 64)

local gui = new("ScreenGui", {
	Name = "StarterPackGui",
	ResetOnSpawn = false,
	DisplayOrder = 9,
	IgnoreGuiInset = true,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local instance = new("TextButton", {
	Name = "Swallow",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
}, gui)
instance:SetAttribute("NoUIFeedback", true)
local object = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(xOffset, 484),
	BackgroundTransparency = 1,
}, gui)
local object2 = new("UIScale", { Name = "Fit" }, object)
local function fit()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height
	local x = viewportSize.X - 24
	local y = math.max(120, viewportSize.Y - height - 12)
	object2.Scale = math.clamp(math.min(HudStyle.ScaleFactor(), x / xOffset, y / 484), 0.3, 1.15)
	object.Position = UDim2.new(0.5, 0, 0, height + 6 + y / 2)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local function rainbow(p: number, saturation: number, value: number?): ColorSequence
	local colorSequenceKeypoints = {}
	for i = 0, 6 do
		table.insert(
			colorSequenceKeypoints,
			ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6 + p) % 1, saturation, value or 1))
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function seq(color: Color3, color2: Color3, color3: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.55, color2),
		ColorSequenceKeypoint.new(1, color3),
	})
end

local guiObject = new("ImageLabel", {
	Name = "Aura", Image = ShopFxAssets.CardGlow, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(48, 48, 144, 144), SliceScale = 0.62, Position = UDim2.fromOffset(-34, -34), Size = UDim2.new(1, 68, 1, 68),
	ImageTransparency = 1,
	ZIndex = 0,
}, object)
local object3 = new("UIGradient", { Color = seq(rgb(255, 214, 96), rgb(255, 244, 196), rgb(255, 176, 48)) }, guiObject)

local instance2 = new("CanvasGroup", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 1,
}, object)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, instance2)
local object4 = new("UIScale", { Name = "Pop" }, instance2)
local object5 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.03,
	BorderSizePixel = 0,
	Active = true,
}, instance2)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, object5)
new("UIGradient", { Rotation = 90, Color = seq(rgb(62, 44, 118), rgb(36, 26, 78), rgb(18, 14, 42)) }, object5)
UIKit.studs(object5, 26, 0.95, 1)

local _ = new("ImageLabel", {
	Name = "RowGlow",
	Image = ShopFxAssets.Glow,
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 247),
	Size = UDim2.fromOffset(xOffset * 1.05, 377.4),
	ImageTransparency = 0.72,
	ImageColor3 = rgb(170, 130, 255),
	ZIndex = 2,
}, instance2)
local object6 = new("ImageLabel", {
	Name = "RowRays",
	Image = ShopFxAssets.Rays,
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 247),
	Size = UDim2.fromOffset(xOffset * 0.9, xOffset * 0.9),
	ImageTransparency = 0.93,
	ImageColor3 = rgb(255, 236, 170),
	ZIndex = 2,
}, instance2)
UIKit.PremiumHeader(instance2, {
	colors = { rgb(255, 236, 128), rgb(250, 196, 48), rgb(222, 140, 18) }, height = 70, title = "Starter Pack", textSize = 44, titleX = 22,
	titleColors = { rgb(255, 255, 255), rgb(255, 240, 200) }, z = 3,
})
new("Frame", {
	Name = "HeaderLine",
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.fromOffset(0, 68),
	BackgroundColor3 = INK,
	BorderSizePixel = 0,
	ZIndex = 4,
}, instance2)
local fn
UIKit.Close(instance2, {
	position = UDim2.new(1, -16, 0, 33),
	z = 8,
	px = 50,
	onClick = function() fn() end,
})

local object7 = new("Frame", {
	Name = "Outline",
	Position = UDim2.fromOffset(2, 2),
	Size = UDim2.new(1, -4, 1, -4),
	BackgroundTransparency = 1,
	ZIndex = 20,
}, instance2)
new("UICorner", { CornerRadius = UDim.new(0, 16) }, object7)
UIKit.ink(object7, 4)
local object8 = new("Frame", {
	Name = "Lip",
	Position = UDim2.fromOffset(5, 74),
	Size = UDim2.new(1, -10, 1, -79),
	BackgroundTransparency = 1,
	ZIndex = 19,
}, instance2)
new("UICorner", { CornerRadius = UDim.new(0, 13) }, object8)
local object9 = new(
	"UIStroke",
	{ Thickness = 1.6, Color = white, Transparency = 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object8
)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.7) }, object9)

local object10 = new("Frame", {
	Name = "Ribbon",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 83),
	Size = UDim2.fromOffset(212, 29),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, instance2)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, object10)
UIKit.grad(object10, rgb(255, 216, 96), rgb(224, 138, 22))
new("UIStroke", { Thickness = 2.5, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object10)
UIKit.Label(object10, tostring(StarterPack.Desc or "One time only!"):upper(), 18, {
	Size = UDim2.fromScale(1, 1),
	ZIndex = 7,
})

local object11 = new("Frame", {
	Name = "Gloss",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, object10)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, object11)
new("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.45, 0.85),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object11)

local object12 = new("Frame", {
	Name = "Shine",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 6,
}, object10)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, object12)
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.4, 1),
	NumberSequenceKeypoint.new(0.5, 0.45),
	NumberSequenceKeypoint.new(0.6, 1),
	NumberSequenceKeypoint.new(1, 1),
})
local object13 = new(
	"UIGradient",
	{ Rotation = 20, Offset = Vector2.new(-1, 0), Transparency = numberSequence },
	object12
)

local object14 = new("Frame", {
	Name = "Tiles",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 126),
	Size = UDim2.fromOffset(#items * 162 + (#items - 1) * 14, 222),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, instance2)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 14),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, object14)

local list = {}
for layoutOrder, it in ipairs(items) do
	local image, v, v2, imageColor, v3 = artFor(it)
	local object15 = new("Frame", {
		Name = "Item" .. layoutOrder,
		Size = UDim2.fromOffset(162, 222),
		BackgroundTransparency = 1,
		ZIndex = 3,
		LayoutOrder = layoutOrder,
	}, object14)

	new("ImageLabel", {
		Name = "Halo", Image = ShopFxAssets.CardGlow, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 144, 144),
		SliceScale = 0.35,
		ImageColor3 = imageColor, ImageTransparency = 0.7, Position = UDim2.fromOffset(-16, -16), Size = UDim2.new(1, 32, 1, 32), ZIndex = 2,
	}, object15)
	local object16 = new("CanvasGroup", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, object15)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, object16)
	local object17 = new("Frame", {
		Name = "Bg",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, object16)
	new("UIGradient", {
		Rotation = 90,
		Color = seq(imageColor:Lerp(v3, 0.35), v3:Lerp(rgb(10, 8, 22), 0.18), v3:Lerp(rgb(10, 8, 22), 0.62)),
	}, object17)
	UIKit.studs(object17, 16, 0.92, 2)
	local rays = new("ImageLabel", {
		Name = "Rays",
		Image = ShopFxAssets.Rays,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromOffset(300, 300),
		ImageColor3 = imageColor:Lerp(white, 0.4),
		ImageTransparency = 0.72,
		ZIndex = 3,
	}, object16)
	local glow = new("ImageLabel", {
		Name = "IconGlow",
		Image = ShopFxAssets.Glow,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromOffset(126, 126),
		ImageColor3 = if it.Kind == "VoidCharge" then white else imageColor:Lerp(white, 0.6),
		ImageTransparency = 0.2,
		ZIndex = 4,
	}, object16)
	local object18 = new("Frame", {
		Name = "LowerShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.46),
		BackgroundColor3 = rgb(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, object16)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.5) }, object18)
	local icon = new("ImageLabel", {
		Name = "Icon",
		Image = image,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromOffset(122, 122),
		ZIndex = 6,
	}, object16)
	local object19 = new("Frame", {
		Name = "Gloss",
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, object16)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.8, 0.94),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object19)
	local object20 = new("Frame", {
		Name = "Shine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, object16)
	local shine = new(
		"UIGradient",
		{ Rotation = 24, Offset = Vector2.new(-1, 0), Transparency = numberSequence },
		object20
	)

	local object21 = new("Frame", {
		Name = "Outline",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9,
	}, object15)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, object21)
	new("UIStroke", { Thickness = 3, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object21)
	local object22 = new("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 9,
	}, object15)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, object22)
	local object23 = new("UIStroke", {
		Thickness = 2.4,
		Color = imageColor:Lerp(white, 0.4),
		Transparency = 0.1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object22)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.85) }, object23)

	local object24 = new("Frame", {
		Name = "Plate",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -9),
		Size = UDim2.new(1, -18, 0, 56),
		BackgroundColor3 = rgb(12, 10, 24),
		BackgroundTransparency = 0.38,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, object15)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, object24)
	new(
		"UIStroke",
		{
			Thickness = 1.5,
			Color = imageColor:Lerp(white, 0.35),
			Transparency = 0.55,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		object24
	)

	local sparks = {}
	for i, v4 in ipairs({ { 0.2, 0.14, 18 }, { 0.84, 0.48, 14 } }) do
		local object25 = new("ImageLabel", {
			Name = "Sparkle",
			Image = ShopFxAssets.Sparkle,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v4[1], v4[2]),
			Size = UDim2.fromOffset(v4[3], v4[3]),
			ZIndex = 11,
		}, object15)
		table.insert(sparks, { s = object25, sc = new("UIScale", {}, object25), ph = layoutOrder * 1.3 + i * 2.1 })
	end
	local amount = UIKit.Label(object15, v, if #v > 10 then 20 else 25, {
		Name = "Amount",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30),
		Size = UDim2.new(1, -12, 0, 30),
		ZIndex = 10,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, rgb(255, 238, 196)) }, amount)
	UIKit.Label(object15, v2, 14, {
		Name = "Sub",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -11),
		Size = UDim2.new(1, -12, 0, 18),
		ZIndex = 10,
		TextColor3 = rgb(236, 240, 255),
	})
	table.insert(list, {
		amount = amount,
		rays = rays,
		icon = icon,
		glow = glow,
		shine = shine,
		it = it,
		sparks = sparks,
	})
end

local function fn2() end
local button = UIKit.Button(instance2, {
	name = "Buy", size = UDim2.fromOffset(300, 68), anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -22),
	colors = UIKit.C.Green, text = "", textSize = 36, z = 8, icon = ShopFxAssets.Robux, iconPx = 44, onClick = function()
		fn2()
	end,
})
local guiObject2 = UIKit.Label(instance2, "", 17, {
	Name = "Status",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -94),
	Size = UDim2.fromOffset(xOffset - 40, 22),
	ZIndex = 6,
	TextColor3 = rgb(214, 206, 255),
})
local robux = tonumber(StarterPack.Robux) or 0
pcall(function()
	LivePrice.Bind("StarterPack", robux, function(p: number): boolean
		robux = p
		return gui.Parent ~= nil
	end)
end)

local debounce = false

local buy = instance2:FindFirstChild("Buy")
local function setPriced(visible: boolean)
	local icon = buy and buy:FindFirstChild("Icon", true)
	local label = buy and buy:FindFirstChild("Label", true)
	if icon and icon:IsA("ImageLabel") then icon.Visible = visible end
	if label and label:IsA("TextLabel") then
		label.Position = if visible then UDim2.fromOffset(50, 0) else UDim2.new()
		label.Size = if visible then UDim2.new(1, -50, 1, 0) else UDim2.fromScale(1, 1)
	end
end
local function paint()
	for _, item in ipairs(list) do
		local _, text = artFor(item.it)
		item.amount.Text = text
	end
	setPriced(not owned() and onSale())
	if owned() then
		button.setText("OWNED")
		button.setColors(UIKit.C.Grey)
		guiObject2.Text = "You already have the Starter Pack!"
	elseif onSale() then
		button.setText(tostring(robux))
		button.setColors(UIKit.C.Green)
		guiObject2.Text = "Delivered at once. Void throws: press USE at the throw line."
	else
		button.setText("COMING SOON")
		button.setColors(UIKit.C.Grey)
		guiObject2.Text = "Available soon"
	end
end

fn2 = function()
	if owned() then
		UIFeedback.Error()
	elseif not onSale() then
		UIFeedback.Error()
		if success and result then
			pcall(result.Show, "COMING SOON!", "The Starter Pack unlocks soon", "info")
		end
	else
		local purchaseController = script.Parent:FindFirstChild("PurchaseController")
		local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
		if purchaseApi and purchaseApi:IsA("BindableFunction") then
			task.spawn(function() pcall(function() purchaseApi:Invoke("Buy", "StarterPack") end) end)
		end
	end
end

local renderSteppedConnection
local function open()
	if debounce then return end
	debounce = true
	MenuMotion.Opened("StarterPack")
	gui.Enabled = true
	fit()
	paint()
	MenuMotion.PlayOpen(object4, instance2)
	pcall(function() UIFeedback.Open() end)
	pcall(function() UIFeedback.Focus(true) end)
	local startTime = os.clock()
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		for i, item in ipairs(list) do
			item.rays.Rotation = (elapsed * 18 + i * 40) % 360
			item.icon.Position = UDim2.fromScale(0.5, math.sin(elapsed * 1.6 + i) * 0.016 + 0.38)
			item.glow.ImageTransparency = (item.it.Kind == "VoidCharge" and 0.02 or 0.2)
				+ math.sin(elapsed * 2.2 + i * 1.7) * 0.12
			local v = (elapsed + i * 0.55) % 4 / 4
			item.shine.Offset = Vector2.new(math.clamp(v / 0.3, 0, 1) * 2 + -1, 0)
			item.icon.Rotation = math.sin(elapsed * 1.1 + i) * 4
			for _, spark in ipairs(item.sparks) do
				local v2 = math.sin(elapsed * 2.6 + spark.ph) * 0.5 + 0.5
				spark.sc.Scale = v2 * 0.65 + 0.45
				spark.s.ImageTransparency = 0.75 - v2 * 0.75
				spark.s.Rotation = math.sin(elapsed * 0.8 + spark.ph) * 18
			end
		end
		guiObject.ImageTransparency = 1
			- (0.5800000000000001 - math.sin(elapsed * 1.8) * 0.08) * math.clamp(elapsed / 0.3, 0, 1)
		object3.Rotation = elapsed * 40 % 360
		object6.Rotation = elapsed * 6 % 360
		local v = elapsed % 4.5 / 4.5
		object13.Offset = Vector2.new(math.clamp(v / 0.3, 0, 1) * 2 + -1, 0)
	end)
end
fn = function()
	if not debounce then return end
	debounce = false
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	guiObject.ImageTransparency = 1
	pcall(function() UIFeedback.Close() end)
	pcall(function() UIFeedback.Focus(false) end)
	MenuMotion.Closed("StarterPack")
	MenuMotion.PlayClose(object4, instance2, function()
		if not debounce then gui.Enabled = false end
	end)
end
MenuMotion.Register("StarterPack", { gui = gui, close = function() fn() end })
LocalPlayer:GetAttributeChangedSignal("StarterPackOwned"):Connect(function()
	if debounce then paint() end
	if owned() and debounce then
		UIFeedback.Play("Purchase")
		task.delay(1.6, function() fn() end)
	end
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then fn() end
end)

local object15 = new("BindableFunction", { Name = "StarterPackApi" }, script)
function object15.OnInvoke(kind: string)
	if kind == "Open" then
		open()
	elseif kind == "Close" or debounce then
		fn()
	else
		open()
	end
	return debounce
end

gui.Parent = LocalPlayer:WaitForChild("PlayerGui")