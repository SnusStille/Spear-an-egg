local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
require(Shared:WaitForChild("EconomyConfig"))
require(Shared:WaitForChild("UIFeedback"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local TrainingStop = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingStop")

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(18, 18, 26)

local Abbreviate = NumberFormat.Abbreviate

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function corner(parent, offset: number)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function vgrad(parent, color: Color3, color2: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color2) }, parent)
end
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function label(frame, text: string, textSize: number, textColor: Color3, thickness: number, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = textColor,
		ZIndex = 6,
	}, frame)
	if thickness > 0 then
		new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end
	if items then
		for k, item in pairs(items) do
			textLabel[k] = item
		end
	end
	return textLabel
end
local function studs(parent, p: number, imageTransparency: number, zIndex: number, offset: number?)
	local imageLabel = new("ImageLabel", {
		Name = "Studs", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = "rbxassetid://91886208165707", ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(p, p), ImageTransparency = imageTransparency, ZIndex = zIndex,
	}, parent)
	if offset then
		corner(imageLabel, offset)
	end

	return imageLabel
end
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local PowerConfig = require(Shared:WaitForChild("PowerConfig"))
require(Shared:WaitForChild("NotificationQueue"))
local PowerCap = require(Shared:WaitForChild("PowerCap"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local flag = false
local startTime
local UserInputService = game:GetService("UserInputService")

local byId = {
	Meadow = 0,
	Forest = 1,
	Desert = 2,
	Volcano = 3,
	Savanna = 4,
	Jungle = 5,
	Lagoon = 6,
	Frostpeak = 7,
	Primeval = 8,
	Abyss = 9,
	JadeRuins = 10,
	Paradise = 11,
}

local byId2 = { Umbral = 0, Wasteland = 1, Celestial = 2 }

local images = {
	Meadow = "rbxassetid://86152611228447",
	Forest = "rbxassetid://91064425002958",
	Desert = "rbxassetid://109362808931049",
	Volcano = "rbxassetid://138975492725748",
	Savanna = "rbxassetid://138257409314287",
	Jungle = "rbxassetid://79342941630106",
	Lagoon = "rbxassetid://91359410460909",
	Frostpeak = "rbxassetid://114903077248312",
	Primeval = "rbxassetid://137455988126968",
	Abyss = "rbxassetid://104999671910309",
	JadeRuins = "rbxassetid://109524994219816",
	Paradise = "rbxassetid://73081103043298",
	Umbral = "rbxassetid://135822184130215",
	Wasteland = "rbxassetid://87493739216263",
	Celestial = "rbxassetid://101050507007803",
	ShatteredReality = "rbxassetid://128299551188516",
}

if Workspace:GetAttribute("Dimension") == "Corruption" then
	images = {
		Meadow = "rbxassetid://79843854020718",
		Forest = "rbxassetid://127278597258887",
		Desert = "rbxassetid://76265801371691",
		Volcano = "rbxassetid://134315578466674",
		Savanna = "rbxassetid://116359526910143",
		Jungle = "rbxassetid://121369442624425",
		Lagoon = "rbxassetid://140676872470195",
		Frostpeak = "rbxassetid://99310404029493",
		Primeval = "rbxassetid://129827645369278",
		Abyss = "rbxassetid://86674577299080",
		JadeRuins = "rbxassetid://100125283598845",
		Paradise = "rbxassetid://85495368298945",
		Umbral = "rbxassetid://78823321462384",
		Wasteland = "rbxassetid://121115597720270",
		Celestial = "rbxassetid://112956415241398",
		ShatteredReality = "rbxassetid://93230521320886",
	}
end

local function setBadgeArt(imageLabel, id: string): boolean
	local image = images[id]

	local entry = byId[id]
	local entry2 = byId2[id]
	if image then
		imageLabel.Image = image
		imageLabel.ImageRectSize = Vector2.zero
		imageLabel.ImageRectOffset = Vector2.zero
	elseif entry then
		imageLabel.Image = "rbxassetid://112185420990669"
		imageLabel.ImageRectSize = Vector2.new(256, 256)
		imageLabel.ImageRectOffset = Vector2.new(entry % 4 * 256, math.floor(entry / 4) * 256)
	elseif entry2 then
		imageLabel.Image = "rbxassetid://83511805073400"
		imageLabel.ImageRectSize = Vector2.new(256, 256)
		imageLabel.ImageRectOffset = Vector2.new(entry2 * 256, 0)
	end
	return image ~= nil or entry ~= nil or entry2 ~= nil
end
local color2 = Color3.fromRGB(255, 246, 170)
local color3 = Color3.fromRGB(255, 186, 36)

local v = 580
local v2 = 156

local screenGui = new(
	"ScreenGui",
	{ Name = "LevelHUD", ResetOnSpawn = false, DisplayOrder = 3, IgnoreGuiInset = true },
	LocalPlayer:WaitForChild("PlayerGui")
)

local function topY()
	local globalRankHUD = LocalPlayer.PlayerGui:FindFirstChild("GlobalRankHUD")
	local popupY = globalRankHUD and globalRankHUD:GetAttribute("PopupY")

	local y = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.Y or 720
	return (if type(popupY) == "number" then popupY else 44) + 2 + math.floor(math.clamp(y * 0.035, 10, 44))
end
local udim = UDim2.new(0.5, 0, 0, topY())
local canvasGroup = new("CanvasGroup", {
	Name = "Top",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = udim,
	Size = UDim2.fromOffset(580, 156),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
	Visible = false,
}, screenGui)
local uiScale = new("UIScale", {}, canvasGroup)

local imageLabel = new("ImageLabel", {
	Name = "Haze", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 140, 1, 80), BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	ImageColor3 = black,
	ImageTransparency = 0.28,
	ZIndex = 1,
}, canvasGroup)
local frame = new("Frame", { Name = "PowerCounter", BackgroundTransparency = 1, ZIndex = 4 }, canvasGroup)

local imageLabel2 = new("ImageLabel", {
	Name = "Icon", LayoutOrder = 1, BackgroundTransparency = 1, Image = HudAssets.Icons.Power,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 5,
}, frame)
local uiScale2 = new("UIScale", {}, imageLabel2)
local textLabel = label(frame, "0", 62, white, 4.5, { Name = "Value", ZIndex = 6 })
vgrad(textLabel, Color3.fromRGB(255, 246, 170), Color3.fromRGB(255, 186, 36))
local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
local uiScale3 = new("UIScale", {}, textLabel)
local textLabel2 = label(frame, "POWER", 30, white, 3, {
	Name = "Unit",
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 6,
})
local textLabelUiStroke = textLabel2:FindFirstChildOfClass("UIStroke")

new("UIListLayout", {
	Name = "Row", FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, frame)
imageLabel2.LayoutOrder = 1
textLabel.LayoutOrder = 2
textLabel2.LayoutOrder = 3
textLabel2.AutomaticSize = Enum.AutomaticSize.X
local textLabel3 = new("TextLabel", {
	Name = "PowerMeasure", BackgroundTransparency = 1, Font = FredokaOne, TextSize = 64, Text = "0", TextTransparency = 1,
	Position = UDim2.fromOffset(-4000, -4000), Size = UDim2.fromOffset(10, 10),
	ZIndex = 1,
}, screenGui)
local lastText = ""
local function fitNumberBox()
	local x = game:GetService("TextService"):GetTextSize(textLabel3.Text, 64, FredokaOne, Vector2.new(4000, 200)).X
	if x > 0 then textLabel.Size = UDim2.fromOffset(math.ceil(x) + 12, 72) end
end
textLabel3:GetPropertyChangedSignal("TextBounds"):Connect(fitNumberBox)
local function sizeNumberFor(text: string)
	local text2 = string.gsub(text, "%d", "8")
	if text2 == lastText then return end
	lastText = text2
	textLabel3.Text = text2
	fitNumberBox()
end

local frame2 = new("Frame", { Name = "Next", BackgroundTransparency = 1, ZIndex = 4 }, canvasGroup)
local frame3 = new("Frame", { Name = "Badge", BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 5 }, frame2)
local corner2 = corner(frame3, 16)
local vgrad2 = vgrad(frame3, Color3.fromRGB(150, 230, 170), Color3.fromRGB(40, 120, 80))
new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame3)
local textLabel4 = label(frame3, "?", 30, white, 2.6, { Name = "Initial", Size = UDim2.fromScale(1, 1), ZIndex = 6 })
local imageLabel3 = new("ImageLabel", {
	Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.1, 1.1), BackgroundTransparency = 1,
	Image = "rbxassetid://112185420990669",
	ImageRectSize = Vector2.new(256, 256), ScaleType = Enum.ScaleType.Fit,
	ZIndex = 7,
	Visible = false,
}, frame3)
local uiScale4 = new("UIScale", {}, frame3)
local textLabel5 = label(frame2, "NEXT: FOREST", 30, white, 3.2, {
	Name = "Name",
	RichText = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 6,
})
local uiStroke2 = textLabel5:FindFirstChildOfClass("UIStroke")
local frame4 = new("Frame", { Name = "LevelSlot", BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 4 }, frame2)
local corner3 = corner(frame4, 12)
local uiScale5 = new("UIScale", {}, frame4)
local frame5 = new("Frame", {
	Name = "Track",
	Position = UDim2.fromOffset(3, 3),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 4,
}, frame4)
local corner4 = corner(frame5, 10)
vgrad(frame5, Color3.fromRGB(30, 32, 44), Color3.fromRGB(56, 60, 80))
local frame6 = new("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, frame5)
local corner5 = corner(frame6, 10)
local vgrad3 = vgrad(frame6, Color3.fromRGB(150, 244, 120), Color3.fromRGB(58, 176, 60))

local frame7 = new("Frame", {
	Name = "Gloss",
	Position = UDim2.fromOffset(4, 3),
	Size = UDim2.new(1, -8, 0.42, 0),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	ZIndex = 6,
}, frame6)
corner(frame7, 7)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.15 }, { 1, 0.9 } }) }, frame7)

local imageLabel4 = new("ImageLabel", {
	Name = "EdgeGlow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(70, 70), BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	ImageColor3 = Color3.fromRGB(210, 255, 170),
	ImageTransparency = 1,
	ZIndex = 6,
}, frame5)
local frame8 = new("Frame", {
	Name = "Flash",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 7,
}, frame5)
local corner6 = corner(frame8, 10)
local textLabel6 = label(frame5, "0 / 36", 22, white, 2.6, { Name = "Nums", Size = UDim2.fromScale(1, 1), ZIndex = 8 })
local uiStroke3 = textLabel6:FindFirstChildOfClass("UIStroke")

local udim_2 = UDim2.new(0.5, 0, 1, -10)
local canvasGroup2 = new("CanvasGroup", {
	Name = "StopHolder",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = udim_2,
	Size = UDim2.fromOffset(200, 66),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
	Visible = false,
}, screenGui)
local uiScale6 = new("UIScale", {}, canvasGroup2)
local lastTime = 0
local button = UIKit.Button(canvasGroup2, {
	name = "Stop", size = UDim2.fromOffset(188, 54), anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 2),
	colors = UIKit.C.Red, text = "STOP", textSize = 32, z = 6, tile = 18,
	onClick = function()
		if os.clock() - lastTime < 0.5 then return end
		lastTime = os.clock()
		TrainingStop:FireServer()
	end,
})
button.hit.Size = UDim2.new(1, 12, 1, 12)
button.hit.Position = UDim2.fromOffset(-6, -6)

canvasGroup2.Size = UDim2.fromOffset(540, 66)

local ProductCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProductCatalog"))
local lastTime2 = 0
local button2
local function owned(): boolean
	return LocalPlayer:GetAttribute("Pass_AutoTrain") == true
		or game:GetService("RunService"):IsStudio() and LocalPlayer:GetAttribute("DebugAutoTrainPass") == true
end
local function sync()
	if not button2 then return end
	local paidEnabled = (
		(tonumber(ProductCatalog.AutoTrainProductId) or 0) ~= 0
		or (tonumber(ProductCatalog.AutoTrainPassId) or 0) ~= 0
	)
		and ProductCatalog.PaidEnabled == true
	local visible = owned()
	button2.holder.Visible = visible or paidEnabled or game:GetService("RunService"):IsStudio()
	if visible then
		local autoTrainOn = LocalPlayer:GetAttribute("AutoTrainOn") ~= false
		button2.setText(autoTrainOn and "AUTO ON" or "AUTO OFF")
		button2.setColors(if autoTrainOn then UIKit.C.Green else UIKit.C.Grey)
	else
		button2.setText("GET AUTO")
		button2.setColors(UIKit.C.Purple or UIKit.C.Blue)
	end
end
button2 = UIKit.Button(canvasGroup2, {
	name = "AutoTrain", size = UDim2.fromOffset(150, 46), anchor = Vector2.new(0, 0), position = UDim2.new(0.5, 104, 0, 6),
	colors = UIKit.C.Green, text = "AUTO ON", textSize = 22, z = 6, tile = 16,
	onClick = function()
		if os.clock() - lastTime2 < 0.35 then return end
		lastTime2 = os.clock()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		if owned() then
			local autoTrainOn = LocalPlayer:GetAttribute("AutoTrainOn") == false
			LocalPlayer:SetAttribute("AutoTrainOn", autoTrainOn)
			local setSetting = remotes and remotes:FindFirstChild("SetSetting")
			if setSetting and setSetting:IsA("RemoteEvent") then
				setSetting:FireServer("AutoTrain", if autoTrainOn then 1 else 0)
			end
			sync()

			if autoTrainOn and LocalPlayer:GetAttribute("IsTraining") == true then
				lastTime = os.clock()
				TrainingStop:FireServer()
				task.delay(0.35, function()
					local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					if humanoid and LocalPlayer:GetAttribute("IsTraining") ~= true then
						humanoid.Jump = true
					end
				end)
			end
		else
			local purchase = remotes and remotes:FindFirstChild("Purchase")
			if purchase and purchase:IsA("RemoteFunction") then
				task.spawn(function()
					local success, result = pcall(function()
						return purchase:InvokeServer("Buy", "AutoTrain")
					end)
					if success and type(result) == "table" and result.ok == false and result.reason then
						button2.setText(string.upper(tostring(result.reason)):sub(1, 12))
						task.delay(2, sync)
					end
				end)
			end
		end
	end,
})
button2.hit.Size = UDim2.new(1, 10, 1, 10)
button2.hit.Position = UDim2.fromOffset(-5, -5)
sync()
for _, attributeName in ipairs({ "Pass_AutoTrain", "DebugAutoTrainPass", "AutoTrainOn" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(sync)
end

LocalPlayer:GetAttributeChangedSignal("IsTraining"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true or not owned() then
		return
	end
	if LocalPlayer:GetAttribute("AutoTrainOn") == false then return end
	LocalPlayer:SetAttribute("AutoTrainOn", false)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local setSetting = remotes and remotes:FindFirstChild("SetSetting")
	if setSetting and setSetting:IsA("RemoteEvent") then setSetting:FireServer("AutoTrain", 0) end
	sync()
end)

local lastMobile
local function applyLayout(mobile: boolean)
	if lastMobile == mobile then return end
	lastMobile = mobile

	local _ = { 740, 86 }

	v, v2 = 580, 156
	canvasGroup.Size = UDim2.fromOffset(580, 156)
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 0)

	frame.Size = UDim2.fromOffset(580, 72)
	imageLabel2.Size = UDim2.fromOffset(64, 64)
	uiStroke.Thickness = 4.8
	textLabel.TextSize = 64
	textLabel.TextXAlignment = Enum.TextXAlignment.Center
	fitNumberBox()
	textLabel2.Size, textLabelUiStroke.Thickness = UDim2.fromOffset(0, 40), 3
	textLabel2.TextSize = 30
	frame2.AnchorPoint = Vector2.new(0.5, 0)
	frame2.Position = UDim2.new(0.5, 0, 0, 78)
	frame2.Size = UDim2.fromOffset(560, 76)
	frame3.Size = UDim2.fromOffset(72, 72)
	frame3.Position = UDim2.fromOffset(0, 2)
	corner2.CornerRadius = UDim.new(0, 16)

	textLabel5.Position = UDim2.fromOffset(84, 0)
	textLabel5.Size = UDim2.new(1, -84, 0, 32)
	textLabel5.TextSize, uiStroke2.Thickness = 28, 3
	frame4.Position = UDim2.fromOffset(84, 36)
	frame4.Size = UDim2.new(1, -84, 0, 36)
	textLabel6.TextSize, uiStroke3.Thickness = 22, 2.6

	local _ = { corner3, corner4, corner5, corner6, imageLabel }
end

local function isMobile()
	if game:GetService("RunService"):IsStudio() then
		local debugHudLayout = LocalPlayer:GetAttribute("DebugHudLayout")
		if debugHudLayout == "desktop" then
			return false
		elseif debugHudLayout == "mobile" then
			return true
		end
	end
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		or viewportSize.Y > 10 and viewportSize.Y < 560
end
local function fit()
	applyLayout(isMobile())
	local size = screenGui.AbsoluteSize
	if size.X < 10 then size = Workspace.CurrentCamera.ViewportSize end

	local v3 = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then 0.74 else 0.6
	local scale = math.min(
		math.max(HudAssets.Scale(Workspace.CurrentCamera.ViewportSize.Y) * 0.92, v3),
		(size.X - 16) / v
	)
	local scale2 = scale
	if lastMobile then
		scale2 = math.min(math.clamp(size.Y / 620, 0.6, 0.8), (size.X - 16) / v)
	end

	scale2 *= 0.92
	uiScale.Scale = scale2
	uiScale6.Scale = scale
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

LocalPlayer:GetAttributeChangedSignal("DebugHudLayout"):Connect(fit)

local function followLine()
	local yOffset = topY()
	if udim.Y.Offset == yOffset then return end
	udim = UDim2.new(0.5, 0, 0, yOffset)
	if canvasGroup.Visible then
		tween(canvasGroup, 0.3, { Position = udim }, Enum.EasingStyle.Quint)
	else
		canvasGroup.Position = udim
	end
end
task.spawn(function()
	local globalRankHUD = LocalPlayer.PlayerGui:WaitForChild("GlobalRankHUD", 20)
	if globalRankHUD then
		globalRankHUD:GetAttributeChangedSignal("PopupY"):Connect(followLine)
		followLine()
	end
end)

local numberValue = new("NumberValue", { Name = "ShownPower", Value = 0 }, script)
local v3 = -1
local tween2
local function drawPower()
	local text = Abbreviate(math.floor(numberValue.Value + 0.5))
	sizeNumberFor(text)
	textLabel.Text = text
end
numberValue.Changed:Connect(drawPower)
local function setPowerTarget(value: number, powerTarget: boolean)
	if value ~= value or value < 0 then return end
	v3 = value
	if tween2 then
		tween2:Cancel()
		tween2 = nil
	end
	if not powerTarget or reduced() or math.abs(value - numberValue.Value) < 1 then
		numberValue.Value = value
		drawPower()
	else
		tween2 = tween(numberValue, 0.32, { Value = value }, Enum.EasingStyle.Quad)
	end
end
local function pulseCounter(flag: boolean)
	if reduced() then
		return
	end
	uiScale2.Scale = if flag then 1.2 else 1.1
	tween(uiScale2, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	uiScale3.Scale = if flag then 1.1 else 1.05
	tween(uiScale3, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
end
local function attrPower(): number
	return tonumber(LocalPlayer:GetAttribute("Power")) or 0
end

local function hex(color: Color3): string
	return ("#%02X%02X%02X"):format(math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
end
local id = ""
local function mountBadge(data)
	if id == data.Id then return end
	id = data.Id
	local accent = data.Accent or Color3.fromRGB(120, 200, 140)
	vgrad2.Color = ColorSequence.new(accent:Lerp(white, 0.35), accent:Lerp(black, 0.35))
	textLabel4.Text = string.upper(string.sub(data.DisplayName or data.Id, 1, 1))
	imageLabel3.Visible = setBadgeArt(imageLabel3, data.Id)
end

local maxReachIndex = -1
local id2 = ""
local function refreshNext(p: number, flag2: boolean)
	local max = math.max(p, tonumber(LocalPlayer:GetAttribute("ReachFloor")) or 0)
	local world, v = PowerConfig.NextWorld(max)
	local playableWorlds = PowerConfig.PlayableWorlds()
	if world then
		mountBadge(world)
		local accent = world.Accent or Color3.fromRGB(120, 236, 160)
		textLabel5.Text = ('NEXT: <font color="%s">%s</font>'):format(
			hex(accent:Lerp(white, 0.4)),
			string.upper(world.DisplayName or world.Id)
		)
		textLabel6.Text = Abbreviate(math.floor(p)) .. " / " .. Abbreviate(v)
		vgrad3.Color = ColorSequence.new(Color3.fromRGB(150, 244, 120), Color3.fromRGB(58, 176, 60))
		local xScale = if v > 0 then math.clamp(p / v, 0, 1) else 1
		if flag2 and not reduced() then
			local scale = frame6.Size.X.Scale
			tween(frame6, 0.45, { Size = UDim2.fromScale(xScale, 1) }, Enum.EasingStyle.Quint)
			if xScale > scale + 0.0005 and canvasGroup.Visible then
				imageLabel4.Position = UDim2.fromScale(math.max(xScale, 0.02), 0.5)
				imageLabel4.ImageTransparency = 0.25
				imageLabel4.Size = UDim2.fromOffset(46, 46)
				tween(imageLabel4, 0.5, { ImageTransparency = 1, Size = UDim2.fromOffset(84, 84) })
			end
		else
			frame6.Size = UDim2.fromScale(xScale, 1)
		end
		frame6.Visible = xScale > 0.004
	else
		local playableWorld = playableWorlds[#playableWorlds]
		if playableWorld then mountBadge(playableWorld) end
		local max2 = PowerCap.Max()
		if PowerCap.IsCapped(p) then
			textLabel5.Text = "MAX POWER REACHED"
			textLabel6.Text = "MAX"
			vgrad3.Color = ColorSequence.new(color2, color3)
			frame6.Size = UDim2.fromScale(1, 1)
			frame6.Visible = true

			if not flag and startTime and os.clock() - startTime > 6 then
				flag = true
				pcall(
					NoticeBanner.Show,
					"MAX POWER REACHED",
					"Your throws reach the very end! Max Power rises with every new world.",
					"info",
					5
				)
			end
		else
			local v4 = playableWorld and playableWorld.Accent or color2
			if not startTime and LocalPlayer:GetAttribute("DataLoaded") == true then
				startTime = os.clock()
			end
			textLabel5.Text = ('MAX POWER: <font color="%s">%s END</font>'):format(
				hex(v4:Lerp(white, 0.4)),
				string.upper(if playableWorld then playableWorld.DisplayName or playableWorld.Id else "WORLD")
			)
			textLabel6.Text = Abbreviate(math.floor(p)) .. " / " .. Abbreviate(max2)
			vgrad3.Color = ColorSequence.new(color2, color3)
			local xScale = math.clamp(p / max2, 0, 1)
			frame6.Size = UDim2.fromScale(xScale, 1)
			frame6.Visible = xScale > 0.004
		end
	end

	local reachIndex = PowerConfig.ReachIndex(max)
	if
		maxReachIndex >= 1
		and reachIndex > maxReachIndex
		and playableWorlds[reachIndex]
		and canvasGroup.Visible
		and not reduced()
	then
		frame8.BackgroundColor3 = Color3.fromRGB(200, 255, 180)
		frame8.BackgroundTransparency = 0.2
		tween(frame8, 0.6, { BackgroundTransparency = 1 })
		uiScale4.Scale = 1.25
		tween(uiScale4, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	if reachIndex > maxReachIndex then maxReachIndex = reachIndex end
	id2 = if world then world.Id else "max"
end

local function c3(light, color: Color3)
	return if typeof(light) == "Color3" then light else color
end
local function bonusFx(bonus)
	if not canvasGroup.Visible then return end
	frame8.BackgroundColor3 = c3(bonus.Light, Color3.fromRGB(255, 246, 200))

	frame8.BackgroundTransparency = 0.15
	tween(frame8, 0.7, { BackgroundTransparency = 1 })
	if not reduced() then
		uiScale5.Scale = 1.06
		tween(uiScale5, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	pulseCounter(true)
end

local fieldOfView
local count = 0
local function fovPunch(clamped: number)
	if clamped <= 0 or reduced() then
		return
	end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or currentCamera.CameraType == Enum.CameraType.Custom then return end
	fieldOfView = fieldOfView or currentCamera.FieldOfView
	count += 1
	local thisCount = count
	tween(currentCamera, 0.07, { FieldOfView = fieldOfView - clamped }, Enum.EasingStyle.Quad)
	task.delay(0.08, function()
		if count ~= thisCount then return end
		tween(currentCamera, 0.35, { FieldOfView = fieldOfView }, Enum.EasingStyle.Back)
		task.delay(0.36, function()
			if count == thisCount then fieldOfView = nil end
		end)
	end)
end

local minSeq = 0
local lastTime3 = 0
local function showOnChip(shownPower: number)
	local currencyHUD = LocalPlayer.PlayerGui:FindFirstChild("CurrencyHUD")
	local powerChip = currencyHUD and currencyHUD:FindFirstChild("PowerChip", true)
	if powerChip then powerChip:SetAttribute("ShownPower", shownPower) end
end
local bindableEvent = new("BindableEvent", { Name = "Gain" }, script)
bindableEvent.Event:Connect(function(data)
	if type(data) ~= "table" then return end
	local seq2 = tonumber(data.Seq) or 0
	if seq2 > 0 and seq2 <= minSeq then return end
	if seq2 > 0 then minSeq = seq2 end
	local powerTotal = tonumber(data.PowerTotal)
	if powerTotal and powerTotal > v3 then
		lastTime3 = os.clock()
		setPowerTarget(powerTotal, true)
		refreshNext(powerTotal, true)
		pulseCounter(type(data.Bonus) == "table")

		local currencyHUD = LocalPlayer.PlayerGui:FindFirstChild("CurrencyHUD")
		local powerChip = currencyHUD and currencyHUD:FindFirstChild("PowerChip", true)
		if powerChip then powerChip:SetAttribute("ShownPower", powerTotal) end
	end
	if type(data.Bonus) == "table" then bonusFx(data.Bonus) end
end)
local bindableEvent2 = new("BindableEvent", { Name = "FovPunch" }, script)
bindableEvent2.Event:Connect(function(value)
	if type(value) == "number" then fovPunch(math.clamp(value, 0, 10)) end
end)

local screenGui2 = new("ScreenGui", {
	Name = "ComboHUD", ResetOnSpawn = false, DisplayOrder = 8, IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}, LocalPlayer.PlayerGui)

local frame9 = new("Frame", {
	Name = "MultPop",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(300, 74),
	BackgroundTransparency = 1,
	Visible = false,
}, screenGui2)
local uiScale7 = new("UIScale", {}, frame9)
local uiScale8 = new("UIScale", { Name = "Pop" }, frame9)
local textLabel7 = new("TextLabel", {
	Name = "Title", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "×2 POWER!", TextSize = 46, TextColor3 = white,
	Rotation = -4,
	ZIndex = 3,
}, frame9)
local uiStroke4 = new("UIStroke", { Thickness = 4, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel7)
local uiGradient = new("UIGradient", { Rotation = 90 }, textLabel7)
local count2 = 0
local renderSteppedConnection
local colors = {
	Color3.fromRGB(255, 120, 170),
	Color3.fromRGB(255, 196, 110),
	Color3.fromRGB(150, 236, 170),
	Color3.fromRGB(120, 200, 255),
	Color3.fromRGB(200, 150, 255),
}
local function stopRainbow()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end
local function placeCombo(p)
	local size = screenGui2.AbsoluteSize
	if size.X < 10 then size = Workspace.CurrentCamera.ViewportSize end
	local UserInputService = game:GetService("UserInputService")
	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local scale = math.clamp(HudAssets.Scale(size.Y) * 0.85, if v then 0.66 else 0.6, 1)
	uiScale7.Scale = scale
	local v4, v5 = scale * 300, scale * 74
	local vector = if typeof(p) == "Vector2" then p else Vector2.new(size.X * 0.3, size.Y * 0.4)

	local value = vector.X
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and typeof(p) == "Vector2" then
		local screenPoint = Workspace.CurrentCamera:WorldToScreenPoint(humanoidRootPart.Position)
		local dx = screenPoint.X - screenGui2.AbsolutePosition.X
		value = if dx > vector.X then vector.X + scale * 30 - v4 / 2 else vector.X - scale * 30 + v4 / 2
	end
	local v6 = size.Y - 8
	local dy = canvasGroup2.Visible and canvasGroup2.AbsolutePosition.Y - screenGui2.AbsolutePosition.Y or nil
	if dy and v5 < dy then v6 = dy - 10 end
	value = math.clamp(value, v4 / 2 + 6, math.max(v4 / 2 + 6, size.X - v4 / 2 - 6))
	local y = math.clamp(vector.Y, v5 / 2 + 6, math.max(v5 / 2 + 6, v6 - v5 / 2))
	frame9.Position = UDim2.fromOffset(math.floor(value + 0.5), math.floor(y + 0.5))
	return value, y
end
local bindableEvent3 = new("BindableEvent", { Name = "Combo" }, script)
bindableEvent3.Event:Connect(function(kind, p, p2, p3, p4)
	if kind ~= "start" then return end
	count2 += 1
	local thisCount = count2
	local clamped = math.max(2, math.floor(tonumber(p) or 2))
	local v = if typeof(p2) == "Color3" then p2 else Color3.fromRGB(255, 240, 140)
	local v4 = if typeof(p3) == "Color3" then p3 else Color3.fromRGB(255, 170, 30)
	textLabel7.Text = "×" .. clamped .. " POWER!"

	local v5
	if clamped >= 50 then
		v5 = 1.34
	elseif clamped >= 4 then
		v5 = 1.16
	elseif clamped >= 3 then
		v5 = 1.08
	else
		v5 = 1
	end
	textLabel7.TextSize = math.floor(v5 * 46 + 0.5)
	uiStroke4.Thickness = v5 * 4
	stopRainbow()
	if clamped >= 50 then
		local startTime = os.clock()
		local function paint()
			local remainder = (os.clock() - startTime) / 5 % 1
			local colorSequenceKeypoints = {}
			for i = 0, 4 do
				local remainder2 = (remainder + i / 5) % 1
				local color = colors[math.floor(remainder2 * #colors) % #colors + 1]
				local color4 = colors[(math.floor(remainder2 * #colors) + 1) % #colors + 1]
				table.insert(
					colorSequenceKeypoints,
					ColorSequenceKeypoint.new(i / 4, color:Lerp(color4, remainder2 * #colors % 1):Lerp(white, 0.25))
				)
			end
			uiGradient.Color = ColorSequence.new(colorSequenceKeypoints)
		end
		paint()
		if not reduced() then
			renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(paint)
		end
	else
		uiGradient.Color = ColorSequence.new(v:Lerp(white, 0.5), v:Lerp(v4, 0.35))
	end
	local value, y = placeCombo(p4)
	frame9.Visible = true
	textLabel7.TextTransparency = 0
	uiStroke4.Transparency = 0
	textLabel7.Rotation = -4
	if reduced() then
		uiScale8.Scale = 1
	else
		uiScale8.Scale = 0.3
		tween(uiScale8, 0.14, { Scale = 1.14 }, Enum.EasingStyle.Back)
		task.delay(0.14, function()
			if count2 == thisCount then
				tween(uiScale8, 0.1, { Scale = 1 }, Enum.EasingStyle.Quad)
			end
		end)
	end
	task.delay(0.46, function()
		if count2 ~= thisCount then return end
		tween(textLabel7, 0.22, { TextTransparency = 1 })
		tween(uiStroke4, 0.22, { Transparency = 1 })
		if not reduced() then
			tween(
				frame9,
				0.22,
				{ Position = UDim2.fromOffset(math.floor(value + 0.5), math.floor(y - 14 + 0.5)) },
				Enum.EasingStyle.Quad
			)
		end
	end)
	task.delay(0.7, function()
		if count2 ~= thisCount then return end
		frame9.Visible = false
		stopRainbow()
	end)
end)

local count3 = 0
LocalPlayer:GetAttributeChangedSignal("Power"):Connect(function()
	count3 += 1
	local thisCount = count3
	if not canvasGroup.Visible then
		local value = attrPower()
		setPowerTarget(value)
		refreshNext(value, false)
		return
	end
	if os.clock() - lastTime3 > 1.5 then
		local attrPower2 = attrPower()
		if attrPower2 > v3 then
			setPowerTarget(attrPower2, true)
			refreshNext(attrPower2, true)
			showOnChip(attrPower2)
		end

		return
	end
	task.delay(1.2, function()
		if count3 ~= thisCount then return end
		local value = attrPower()
		if value > v3 then
			setPowerTarget(value, true)
			refreshNext(value, true)
		end
	end)
end)

local value = attrPower()
setPowerTarget(value)

refreshNext(value, false)

local lastShown = false
local count4 = 0

local currentQuickInventory
local function hideHotbar(shown: boolean)
	if shown then
		local quickInventory = LocalPlayer.PlayerGui:FindFirstChild("QuickInventory")
		if quickInventory and quickInventory:IsA("ScreenGui") and quickInventory.Enabled then
			quickInventory.Enabled = false
			currentQuickInventory = quickInventory
		end
	elseif currentQuickInventory then
		currentQuickInventory.Enabled = true
		currentQuickInventory = nil
	end
end
local function setShown(shown: boolean)
	if shown == lastShown then return end
	lastShown = shown
	count4 += 1
	local thisCount = count4
	hideHotbar(shown)

	if shown then
		minSeq = 0
		fit()
		local value = attrPower()
		setPowerTarget(value)
		refreshNext(value, false)
		canvasGroup.Visible = true
		canvasGroup.Position = udim - UDim2.fromOffset(0, 40)
		tween(canvasGroup, 0.32, { Position = udim, GroupTransparency = 0 }, Enum.EasingStyle.Back)
		canvasGroup2.Visible = true
		canvasGroup2.Position = udim_2 + UDim2.fromOffset(0, 60)
		tween(canvasGroup2, 0.32, { Position = udim_2, GroupTransparency = 0 }, Enum.EasingStyle.Back)
		return
	end

	tween(
		canvasGroup,
		0.22,
		{ Position = udim - UDim2.fromOffset(0, 30), GroupTransparency = 1 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	tween(
		canvasGroup2,
		0.22,
		{ Position = udim_2 + UDim2.fromOffset(0, 46), GroupTransparency = 1 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	task.delay(0.23, function()
		if count4 ~= thisCount then return end
		canvasGroup.Visible = false
		canvasGroup2.Visible = false
		local value = attrPower()
		setPowerTarget(value)
		refreshNext(value, false)
	end)
end
local function refreshVis()
	local isTraining = LocalPlayer:GetAttribute("IsTraining") == true
	local isThrowing = LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
	if isTraining and not isThrowing then
		task.delay(0.45, function()
			if LocalPlayer:GetAttribute("IsTraining") == true then setShown(true) end
		end)
	else
		setShown(false)
	end
end
for _, attributeName in ipairs({ "IsTraining", "IsThrowing", "InThrowCinematic" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refreshVis)
end
refreshVis()