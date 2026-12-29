local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrainingBubbleConfig = require(Shared:WaitForChild("TrainingBubbleConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local TrainingBubble = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("TrainingBubble")

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 26)

local Sparkle = ShopFxAssets.Sparkle
local Robux = ShopFxAssets.Robux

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
local function seq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function round(parent)
	return new("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
end
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function lowFx()
	local success, result = pcall(function()
		return UserSettings().GameSettings.SavedQualityLevel.Value
	end)
	return success and result ~= 0 and result < 4
end

local function hudScale(): number
	return math.clamp(Workspace.CurrentCamera.ViewportSize.Y / 1000, 0.6, 1.1)
end

local screenGui = new("ScreenGui", {
	Name = "TrainingBubbles", ResetOnSpawn = false, DisplayOrder = 7, IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))

local function floatRig(p: string)
	local root = new(
		"Frame",
		{ Name = p .. "Float", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0) },
		screenGui
	)
	local pv = new("Frame", {
		Name = "PivotY",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(-400, 0),
	}, root)
	local ph = new("Frame", {
		Name = "PivotX",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(400, 400),
	}, pv)
	return { root = root, pv = pv, ph = ph }
end

local function placeRig(data, frame, base: Vector2, p: number, p2: number, p3: number)
	local xOffset = math.floor(base.X + 0.5)
	local yOffset = math.floor(base.Y + 0.5)
	data.root.Position = UDim2.fromOffset(xOffset, yOffset)
	local rotation = math.asin(math.clamp((base.Y - yOffset + p2) / 400, -0.2, 0.2)) * (180 / math.pi)
	local rotation2 = math.asin(math.clamp((base.X - xOffset + p) / 400, -0.2, 0.2)) * (180 / math.pi)
	data.pv.Rotation = rotation
	data.ph.Rotation = rotation2
	frame.Rotation = p3 - rotation - rotation2
end

local data = floatRig("Bubble")
local frame = new("Frame", {
	Name = "Bubble",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, -400),
	Size = UDim2.fromOffset(86, 86),
	Visible = false,
}, data.ph)
local uiScale = new("UIScale", { Name = "Pop" }, frame)
local imageLabel = new("ImageLabel", {
	Name = "Glow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.75, 1.75),
	BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	ImageTransparency = 0.45,
	ZIndex = 1,
}, frame)
local frame2 = new("Frame", {
	Name = "Squash",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame)
local uiScale2 = new("UIScale", { Name = "Breath" }, frame2)
local frame3 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ZIndex = 2,
}, frame2)
round(frame3)
local uiGradient = new("UIGradient", { Rotation = 90 }, frame3)
local uiStroke = new(
	"UIStroke",
	{ Thickness = 2.4, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame3
)
local frame4 = new("Frame", {
	Name = "Shade",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 3,
}, frame3)
round(frame4)
new("UIGradient", { Rotation = 55, Transparency = seq({ { 0, 1 }, { 0.55, 1 }, { 1, 0.62 } }) }, frame4)

local frame5 = new("Frame", {
	Name = "InnerRim",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -5, 1, -5),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, frame3)
round(frame5)
local uiStroke2 = new("UIStroke", { Thickness = 1.6, Color = white, Transparency = 0.45 }, frame5)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.1 }, { 0.5, 0.85 }, { 1, 0.35 } }) }, uiStroke2)

local frame6 = new("Frame", {
	Name = "Bounce",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.9),
	Size = UDim2.fromScale(0.5, 0.18),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 4,
}, frame3)
round(frame6)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 1 }, { 1, 0.62 } }) }, frame6)

local frame7 = new("Frame", {
	Name = "Highlight", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.36, 0.25), Size = UDim2.fromScale(0.46, 0.22), Rotation = -32,
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, frame3)
round(frame7)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.08 }, { 1, 0.9 } }) }, frame7)
round(new("Frame", {
	Name = "Dot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.68, 0.2),
	Size = UDim2.fromScale(0.08, 0.08),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	ZIndex = 5,
}, frame3))

local frame8 = new("Frame", {
	Name = "Shine",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, frame3)
round(frame8)
local uiGradient2 = new("UIGradient", {
	Rotation = 35,
	Offset = Vector2.new(-1.2, 0),
	Transparency = seq({ { 0, 1 }, { 0.4, 1 }, { 0.48, 0.7 }, { 0.5, 0.62 }, { 0.52, 0.7 }, { 0.6, 1 }, { 1, 1 } }),
}, frame8)
local frame9 = new("Frame", {
	Name = "Rainbow",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 3,
	Visible = false,
}, frame3)
round(frame9)
local uiGradient3 = new("UIGradient", {
	Rotation = 35,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 120)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 176, 70)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 236, 100)), ColorSequenceKeypoint.new(
			0.6,
			Color3.fromRGB(110, 230, 140)
		),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(96, 170, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 120, 255)),
	}),
}, frame9)
local textLabel = new("TextLabel", {
	Name = "Mult", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43), Size = UDim2.fromScale(0.84, 0.48), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "×2", TextSize = 40, TextColor3 = white,
	ZIndex = 7,
}, frame3)
local uiStroke3 = new("UIStroke", { Thickness = 2.6, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
local textLabel2 = new("TextLabel", {
	Name = "XP", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.735), Size = UDim2.fromScale(0.8, 0.17), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "POWER", TextSize = 15, TextColor3 = white,
	ZIndex = 7,
}, frame3)
local uiStroke4 = new(
	"UIStroke",
	{ Thickness = 1.8, Color = color, LineJoinMode = Enum.LineJoinMode.Round },
	textLabel2
)
local frame10 = new("Frame", {
	Name = "RobuxTag",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.98),
	Size = UDim2.fromScale(0.42, 0.24),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 8,
	Visible = false,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame10)
new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(150, 245, 120), Color3.fromRGB(46, 170, 60)) },
	frame10
)
new("UIStroke", { Thickness = 2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame10)
new("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.7, 0.7), SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
	Image = Robux, ScaleType = Enum.ScaleType.Fit,
	ZIndex = 9,
}, frame10)
local imageLabels = {}
local list = { { 0.06, 0.18 }, { 0.94, 0.3 }, { 0.86, 0.9 }, { 0.12, 0.84 }, { 0.5, -0.06 }, { 1.04, 0.62 } }
for i = 1, 6 do
	local imageLabel2 = new("ImageLabel", {
		Name = "Sparkle" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(list[i][1], list[i][2]), Size = UDim2.fromScale(0.2, 0.2),
		BackgroundTransparency = 1,
		Image = Sparkle,
		ImageTransparency = 1,
		ZIndex = 9,
	}, frame)
	table.insert(imageLabels, imageLabel2)
end

local textButton = new("TextButton", {
	Name = "Hit",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.2, 1.2),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 10,
	Selectable = false,
}, frame)
round(textButton)

local frame11 = new("Frame", {
	Name = "PopRing",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 6,
}, screenGui)
round(frame11)
local uiStroke5 = new("UIStroke", { Thickness = 3, Color = white, Transparency = 0 }, frame11)
local frames = {}
for i = 1, 8 do
	local frame12 = new("Frame", {
		Name = "Drop" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 6,
	}, screenGui)
	round(frame12)
	table.insert(frames, frame12)
end

local frame12 = new("Frame", {
	Name = "Burst",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = white,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 6,
}, screenGui)
round(frame12)
local imageLabel2 = new("ImageLabel", {
	Name = "StreakHead",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	Visible = false,
	ZIndex = 12,
}, screenGui)
local frame13 = new("Frame", {
	Name = "Core",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.3, 0.3),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 13,
}, imageLabel2)
round(frame13)
local frames2 = {}
for i = 1, 7 do
	local frame14 = new("Frame", {
		Name = "Trail" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 11,
	}, screenGui)
	round(frame14)
	table.insert(frames2, frame14)
end

local imageLabel3 = new("ImageLabel", {
	Name = "Impact",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	ImageTransparency = 1,
	Visible = false,
	ZIndex = 12,
}, screenGui)
local sound = new("Sound", {
	Name = "BonusChime",
	SoundId = TrainingBubbleConfig.ChimeSound or "rbxassetid://9126073001",
	Volume = 0,
}, screenGui)
local UISounds = SoundService:FindFirstChild("UISounds")
if UISounds and UISounds:IsA("SoundGroup") then sound.SoundGroup = UISounds end

local function playChime(tier: string)
	local entry = TrainingBubbleConfig.Style[tier]
	local chime = entry and entry.Chime
	if not chime or not UIFeedback.Enabled or (UIFeedback.Volume or 0) <= 0 then return end
	sound:Stop()
	sound.Volume = chime.Vol * UIFeedback.Volume
	sound.PlaybackSpeed = chime.Pitch
	sound.TimePosition = 0
	sound:Play()
end

local function applyStyle(tier: string, mult: number, size: number)
	local x2 = TrainingBubbleConfig.Style[tier] or TrainingBubbleConfig.Style.X2
	local isRainbow = tier == "Rainbow"
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, x2.Top),
		ColorSequenceKeypoint.new(0.5, x2.Mid),
		ColorSequenceKeypoint.new(1, x2.Deep),
	})
	uiStroke.Color = x2.Rim
	imageLabel.ImageColor3 = x2.Glow
	frame9.Visible = isRainbow
	frame10.Visible = isRainbow
	textLabel.Text = "×" .. tostring(mult)
	uiStroke3.Color = if isRainbow then Color3.fromRGB(40, 20, 70) else x2.Rim:Lerp(color, 0.5)
	uiStroke3.Thickness = math.clamp(size * 0.028, 2, 3.4)
	uiStroke4.Thickness = math.clamp(size * 0.019, 1.4, 2.4)
	uiStroke.Thickness = math.clamp(size * 0.024, 2, 3)
	textLabel.TextSize = math.floor(size * 0.42 + 0.5)
	textLabel2.TextSize = math.floor(size * 0.17 + 0.5)
	uiStroke4.Color = uiStroke3.Color
	textLabel2.Visible = not isRainbow
	local sparkles = if lowFx() then math.min(2, x2.Sparkles) else x2.Sparkles
	for i, imageLabel4 in ipairs(imageLabels) do
		imageLabel4.Visible = i <= sparkles
		imageLabel4.ImageColor3 = if isRainbow then Color3.fromHSV(i * 0.17 % 1, 0.35, 1) else x2.Top:Lerp(white, 0.5)
	end
end

local function guiOrigin()
	return screenGui.AbsolutePosition
end
local function rectOf(guiObject, y: number, vector2: Vector2)
	if not guiObject or not guiObject:IsA("GuiObject") or not guiObject.Visible then return nil end
	local screenGui = guiObject:FindFirstAncestorOfClass("ScreenGui")
	if screenGui and not screenGui.Enabled then return nil end
	local vector = guiObject.AbsolutePosition - vector2
	local absoluteSize = guiObject.AbsoluteSize
	if absoluteSize.X < 2 or absoluteSize.Y < 2 then return nil end
	return { vector.X - y, vector.Y - y, vector.X + absoluteSize.X + y, vector.Y + absoluteSize.Y + y }
end
local function hudRects(absolutePosition: Vector2)
	local playerGui = LocalPlayer.PlayerGui
	local list = {}
	local function add(guiObject, p: number)
		local rect = rectOf(guiObject, p, absolutePosition)
		if rect then table.insert(list, rect) end
	end
	local levelHUD = playerGui:FindFirstChild("LevelHUD")

	local stopHolder = levelHUD and (levelHUD:FindFirstChild("StopHolder") or levelHUD:FindFirstChild("Holder"))
	add(stopHolder, 24)
	add(levelHUD and levelHUD:FindFirstChild("Top"), 16)

	local function hard(guiObject, p: number)
		local rect = rectOf(guiObject, p, absolutePosition)
		if rect then
			rect[5] = 1000
			table.insert(list, rect)
		end
	end
	hard(stopHolder and stopHolder:FindFirstChild("Stop", true), 10)
	hard(levelHUD and levelHUD:FindFirstChild("LevelSlot", true), 6)
	local levelUpPops = playerGui:FindFirstChild("LevelUpPops")
	if levelUpPops then
		for _, child in ipairs(levelUpPops:GetChildren()) do
			add(child, 12)
		end
	end
	local mainHUD = playerGui:FindFirstChild("MainHUD")
	if mainHUD then
		add(mainHUD:FindFirstChild("LeftRail", true), 14)
		add(mainHUD:FindFirstChild("RightRail", true), 14)
	end
	local currencyHUD = playerGui:FindFirstChild("CurrencyHUD")
	if currencyHUD then
		for _, guiObject in ipairs(currencyHUD:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				add(guiObject, 14)
			end
		end
	end
	local globalRankHUD = playerGui:FindFirstChild("GlobalRankHUD")
	if globalRankHUD then
		for _, guiObject in ipairs(globalRankHUD:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				add(guiObject, 10)
			end
		end
	end
	return list
end
local function trainingTarget()
	local petPlots = Workspace:FindFirstChild("PetPlots")
	local plotId = LocalPlayer:GetAttribute("PlotId")
	local petPlot = petPlots and plotId and petPlots:FindFirstChild("Plot" .. tostring(plotId))
	local trainingStation = petPlot and petPlot:FindFirstChild("TrainingStation", true)
	local targetFace = trainingStation and trainingStation:FindFirstChild("TargetFace", true)
	return if targetFace and targetFace:IsA("BasePart") then targetFace else nil
end

local function avatarOnScreen(absolutePosition: Vector2)
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local head = character and character:FindFirstChild("Head")
	if not humanoidRootPart or not head then return nil, nil, nil end
	local currentCamera = Workspace.CurrentCamera
	local rightVector = currentCamera.CFrame.RightVector

	local worldPoints = {
		head.Position + Vector3.yAxis * (head.Size.Y * 0.5 + 0.35), humanoidRootPart.Position - Vector3.new(0, 3.1, 0), humanoidRootPart.Position
			+ rightVector * 1.7,
		humanoidRootPart.Position - rightVector * 1.7,
		head.Position + rightVector * 1.1, head.Position - rightVector * 1.1,
	}
	local minDx, minDy, maxDx, maxDy = math.huge, math.huge, -math.huge, -math.huge
	for _, worldPoint in ipairs(worldPoints) do
		local screenPoint = currentCamera:WorldToScreenPoint(worldPoint)
		if screenPoint.Z <= 0 then return nil, nil, nil end
		minDx = math.min(minDx, screenPoint.X - absolutePosition.X)
		minDy = math.min(minDy, screenPoint.Y - absolutePosition.Y)
		maxDx = math.max(maxDx, screenPoint.X - absolutePosition.X)
		maxDy = math.max(maxDy, screenPoint.Y - absolutePosition.Y)
	end
	local screenPoint = currentCamera:WorldToScreenPoint(humanoidRootPart.Position)
	return
		{ minDx, minDy, maxDx, maxDy },
		Vector2.new(screenPoint.X - absolutePosition.X, screenPoint.Y - absolutePosition.Y),
		head
end
local function segDist(vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2): number
	local vector = vector2_3 - vector2_2
	local dot = vector:Dot(vector)
	if dot < 1e-6 then return (vector2 - vector2_2).Magnitude end
	local clamped = math.clamp((vector2 - vector2_2):Dot(vector) / dot, 0, 1)
	return (vector2 - (vector2_2 + vector * clamped)).Magnitude
end

local function edgeHalf(x: number): number
	return x * 0.86 + 8
end
local function clampToScreen(vector: Vector2, size: number): Vector2
	local absoluteSize = screenGui.AbsoluteSize
	local edgeHalf2 = edgeHalf(size)
	return Vector2.new(
		math.clamp(vector.X, edgeHalf2 + 4, math.max(edgeHalf2 + 4, absoluteSize.X - edgeHalf2 - 4)),
		math.clamp(vector.Y, edgeHalf2 + 4, math.max(edgeHalf2 + 4, absoluteSize.Y - edgeHalf2 - 4))
	)
end

local v
local function pickSpot(size: number, list)
	local absolutePosition = guiOrigin()
	local absoluteSize = screenGui.AbsoluteSize
	local hudScale2 = hudScale()
	local v2 = size * 0.62 + 6
	local list2 = hudRects(absolutePosition)
	if list then
		for _, item in ipairs(list) do
			table.insert(list2, item)
		end
	end
	local v3, v4, head = avatarOnScreen(absolutePosition)
	local currentCamera = Workspace.CurrentCamera

	local vector2
	local v5 = 0
	if head then
		local screenPoint = currentCamera:WorldToScreenPoint(head.Position + Vector3.yAxis * (head.Size.Y * 0.3))
		local currentCameraScreenPoint = currentCamera:WorldToScreenPoint(
			head.Position + currentCamera.CFrame.RightVector * (head.Size.X * 0.5)
		)
		vector2 = Vector2.new(screenPoint.X - absolutePosition.X, screenPoint.Y - absolutePosition.Y)
		v5 = math.max(hudScale2 * 16, math.abs(currentCameraScreenPoint.X - screenPoint.X) * 1.7) + 4
		local screenPoint2 = currentCamera:WorldToScreenPoint(head.Position + Vector3.new(0, 2.4, 0))
		table.insert(list2, {
			screenPoint2.X - absolutePosition.X - hudScale2 * 70,
			screenPoint2.Y - absolutePosition.Y - hudScale2 * 72,
			screenPoint2.X - absolutePosition.X + hudScale2 * 70,
			screenPoint2.Y - absolutePosition.Y + hudScale2 * 30,
		})
	end

	local list3
	local trainingTarget2 = trainingTarget()
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if trainingTarget2 and humanoidRootPart then
		local screenPoint = currentCamera:WorldToScreenPoint(humanoidRootPart.Position + Vector3.new(0, 1.4, 0))
		local currentCameraScreenPoint = currentCamera:WorldToScreenPoint(trainingTarget2.Position)

		if screenPoint.Z > 0 and currentCameraScreenPoint.Z > 0 then
			local vector2_2 = Vector2.new(screenPoint.X - absolutePosition.X, screenPoint.Y - absolutePosition.Y)
			local vector2_3 = Vector2.new(
				currentCameraScreenPoint.X - absolutePosition.X,
				currentCameraScreenPoint.Y - absolutePosition.Y
			)
			list3 = { vector2_2:Lerp(vector2_3, 0.35), vector2_3 }
		end

		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		for _, v6 in ipairs({ -0.5, 0.5 }) do
			for _, v7 in ipairs({ -0.5, 0.5 }) do
				for _, v8 in ipairs({ -0.5, 0.5 }) do
					local screenPoint2 = currentCamera:WorldToScreenPoint((
						trainingTarget2.CFrame
						* CFrame.new(
							trainingTarget2.Size.X * v6,
							trainingTarget2.Size.Y * v7,
							trainingTarget2.Size.Z * v8
						)
					).Position)
					minX = math.min(minX, screenPoint2.X)
					minY = math.min(minY, screenPoint2.Y)
					maxX = math.max(maxX, screenPoint2.X)
					maxY = math.max(maxY, screenPoint2.Y)
				end
			end
		end

		table.insert(list2, {
			minX - absolutePosition.X - 10,
			minY - absolutePosition.Y - 10,
			maxX - absolutePosition.X + 10,
			maxY - absolutePosition.Y + 10,
		})
	end
	local function cost(vector: Vector2)
		local sum = 0
		for _, item in ipairs(list2) do
			local difference = math.min(vector.X + v2, item[3]) - math.max(vector.X - v2, item[1])
			local difference2 = math.min(vector.Y + v2, item[4]) - math.max(vector.Y - v2, item[2])
			if difference > 0 and difference2 > 0 then
				sum += difference * difference2 * (item[5] or 1)
			end
		end
		if vector2 then
			local distance = (vector - vector2).Magnitude
			local maxDistance = size * 0.5 + v5
			if distance < maxDistance then sum += (maxDistance - distance) * size * 2 end
		end
		if list3 then
			local magnitude = segDist(vector, list3[1], list3[2])
			local v = v2 * 0.7
			if magnitude < v then sum += (v - magnitude) * size end
		end
		return sum
	end
	if not v3 or not v4 then
		local result = clampToScreen(Vector2.new(absoluteSize.X * 0.36, absoluteSize.Y * 0.42), size)
		v = result
		return result, nil
	end
	local difference, difference2 = v3[3] - v3[1], v3[4] - v3[2]
	local midpoint = (v3[1] + v3[3]) * 0.5
	local list4 = {}
	local foundVector
	local minSum = math.huge

	local scaledSize = math.max(8, size * 0.22)
	local difference3, sum = v3[1] - size * 1.2, v3[3] + size * 1.2
	local difference4, sum2 = v3[2] - size * 0.9, v3[4] + size * 0.5
	local sum3 = v3[2] + difference2 * 0.35
	local y = difference4
	while y <= sum2 do
		local x = difference3
		while x <= sum do
			local vector = clampToScreen(Vector2.new(x, y), size)
			if math.abs(vector.X - midpoint) >= difference * 0.3 + size * 0.15 then
				local sum4 = cost(vector)
				if sum4 < minSum then
					foundVector = vector
					minSum = sum4
				end
				if sum4 == 0 then
					local clamped = math.max(v3[1] - vector.X, 0, vector.X - v3[3])
					local clamped2 = math.max(v3[2] - vector.Y, 0, vector.Y - v3[4])
					local sum5 = math.sqrt(clamped * clamped + clamped2 * clamped2) + math.abs(vector.Y - sum3) * 0.25
					table.insert(list4, { vector, sum5 })
				end
			end
			x += scaledSize
		end
		y += scaledSize
	end
	table.sort(list4, function(a, b) return a[2] < b[2] end)
	local list5 = {}
	for _, item in ipairs(list4) do
		if not v or (item[1] - v).Magnitude > size * 0.6 then table.insert(list5, item[1]) end
		if #list5 >= 4 then
			break
		end
	end
	if #list5 == 0 and list4[1] then list5 = { list4[1][1] } end
	local item = list5[math.random(1, math.max(1, #list5))]
		or foundVector
		or clampToScreen(Vector2.new(v3[1] - size * 0.3, v3[2] + difference2 * 0.3), size)
	v = item
	return item, item - v4
end

local v2
local fn
local renderSteppedConnection
local function stopStep()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end
local function hideAll()
	stopStep()
	frame.Visible = false
	for _, imageLabel in ipairs(imageLabels) do
		imageLabel.ImageTransparency = 1
	end
	v2 = nil
end
local function anchorNow()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return nil end
	local screenPoint = Workspace.CurrentCamera:WorldToScreenPoint(humanoidRootPart.Position)
	if screenPoint.Z <= 0 then return nil end
	return Vector2.new(screenPoint.X, screenPoint.Y) - guiOrigin()
end
local function startStep()
	if renderSteppedConnection then return end
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		local v = v2
		if not v then
			stopStep()
			return
		end
		local elapsed = os.clock() - v.born
		local reduced2 = reduced()
		if v.offset then
			local anchorNow2 = anchorNow()
			if anchorNow2 then
				local base = clampToScreen(anchorNow2 + v.offset, v.size)
				local distance = (base - v.base).Magnitude
				if distance > 0.5 and (v.following or distance > 10) then
					v.following = true
					v.base = v.base:Lerp(base, math.min(1, dt * 14))
					if (base - v.base).Magnitude < 0.5 then
						v.base = base
						v.following = false
					end
				end
			end
		end

		local v3 = if reduced2 then 0 else math.sin(elapsed * 4.3) * 5
		local v4 = if reduced2 then 0 else math.sin(elapsed * 2.1 + 1.1) * 3
		placeRig(data, frame, v.base, v4, v3, if reduced2 then 0 else math.sin(elapsed * 2.7) * 3.5)
		uiScale2.Scale = if reduced2 then 1 else math.sin(elapsed * 2.5 + 0.6) * 0.03 + 1

		imageLabel.ImageTransparency = math.sin(elapsed * 3.1) * 0.1 + 0.42
		uiGradient2.Offset = Vector2.new(if reduced2 then -1.2 else -1.2 + elapsed * 1.5 % 3.2, 0)
		for i, imageLabel4 in ipairs(imageLabels) do
			if imageLabel4.Visible then
				local v5 = math.sin(elapsed * (i * 0.37 + 2.2) + i * 1.9) * 0.5 + 0.5
				imageLabel4.ImageTransparency = 1 - v5 * 0.75 * v5
				imageLabel4.Size = UDim2.fromScale(v5 * 0.1 + 0.12, v5 * 0.1 + 0.12)
				imageLabel4.Rotation = elapsed * 40 + i * 30
			end
		end
		if v.tier == "Rainbow" then uiGradient3.Rotation = elapsed * 60 % 360 end

		if not v.claimed and not v.preview then
			local timeLeft = v.expires - os.clock()
			if timeLeft < 1 and timeLeft > 0 then
				imageLabel.ImageTransparency = math.max(imageLabel.ImageTransparency, 0.42 + 0.3 * (1 - timeLeft))
			end
		end
	end)
end

local function sizePx(): number
	return math.clamp(
		TrainingBubbleConfig.Size * hudScale(),
		TrainingBubbleConfig.MinSize,
		TrainingBubbleConfig.MaxSize
	)
end

local function show(id: string, tier: string, mult: number, duration: number, flag: boolean?)
	hideAll()
	local entry = TrainingBubbleConfig.Style[tier]
	local size = sizePx() * (entry and entry.Scale or 1)
	applyStyle(tier, mult, size)
	frame.Size = UDim2.fromOffset(size, size)
	frame2.Size = UDim2.fromScale(1, 1)
	frame3.BackgroundTransparency = 0.04
	imageLabel.ImageTransparency = 0.45
	local base, offset = pickSpot(size, fn())
	base = Vector2.new(math.floor(base.X + 0.5), math.floor(base.Y + 0.5))
	placeRig(data, frame, base, 0, 0, 0)
	uiScale2.Scale = 1
	frame.Visible = true
	v2 = {
		id = id, tier = tier, mult = mult, born = os.clock(), expires = os.clock() + duration, base = base, offset = offset, size = size, claimed = false,
		preview = flag == true,
	}

	if reduced() then
		uiScale.Scale = 1
	else
		uiScale.Scale = 0.05
		imageLabel.ImageTransparency = 1
		tween(uiScale, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(imageLabel, 0.42, { ImageTransparency = 0.45 })
	end
	startStep()
	if not flag then
		local thisValue = v2
		task.delay(duration, function()
			if v2 ~= thisValue or thisValue.claimed then return end

			thisValue.claimed = true
			if reduced() then
				hideAll()
				return
			end

			tween(uiScale, 0.08, { Scale = 1.05 }, Enum.EasingStyle.Sine)
			task.delay(0.08, function()
				if v2 ~= thisValue then return end
				tween(uiScale, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				tween(imageLabel, 0.3, { ImageTransparency = 1 })
			end)
			task.delay(0.4, function()
				if v2 == thisValue then
					hideAll()
				end
			end)
		end)
	end
end

local function popFx(vector: Vector2, size: number, color: Color3, color2: Color3)
	if lowFx() or reduced() then
		return
	end
	frame12.Visible = true
	frame12.Position = UDim2.fromOffset(vector.X, vector.Y)
	frame12.Size = UDim2.fromOffset(size * 0.9, size * 0.9)
	frame12.BackgroundColor3 = color
	frame12.BackgroundTransparency = 0.15
	tween(frame12, 0.18, { Size = UDim2.fromOffset(size * 1.35, size * 1.35), BackgroundTransparency = 1 })
	task.delay(0.19, function() frame12.Visible = false end)
	frame11.Visible = true
	frame11.Position = UDim2.fromOffset(vector.X, vector.Y)
	frame11.Size = UDim2.fromOffset(size * 0.8, size * 0.8)
	uiStroke5.Color = color
	uiStroke5.Transparency = 0.1
	tween(frame11, 0.3, { Size = UDim2.fromOffset(size * 1.75, size * 1.75) })
	tween(uiStroke5, 0.3, { Transparency = 1 })
	task.delay(0.31, function() frame11.Visible = false end)
	for i, frame in ipairs(frames) do
		local angle = i / #frames * math.pi * 2 + math.random() * 0.4
		local product = size * (0.75 + math.random() * 0.35)
		frame.Visible = true
		frame.BackgroundColor3 = color2:Lerp(white, 0.35)
		frame.BackgroundTransparency = 0.05
		frame.Position = UDim2.fromOffset(vector.X, vector.Y)
		local scaledSize = math.max(5, size * 0.09)
		frame.Size = UDim2.fromOffset(scaledSize, scaledSize)
		tween(frame, 0.34, {
			Position = UDim2.fromOffset(vector.X + math.cos(angle) * product, vector.Y + math.sin(angle) * product),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(scaledSize * 0.4, scaledSize * 0.4),
		})
		task.delay(0.35, function() frame.Visible = false end)
	end
end

local function barPoint()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local levelHUD = playerGui and playerGui:FindFirstChild("LevelHUD")
	local top = levelHUD and (levelHUD:FindFirstChild("Top") or levelHUD:FindFirstChild("Holder"))
	if not top or not top.Visible then return nil end
	local levelSlot = top:FindFirstChild("LevelSlot", true)
	if not levelSlot then return nil end
	local fill = levelSlot:FindFirstChild("Fill", true)
	local y = levelSlot.AbsolutePosition.Y + levelSlot.AbsoluteSize.Y / 2
	local x = levelSlot.AbsolutePosition.X + levelSlot.AbsoluteSize.X * 0.12
	if fill and fill.Visible and fill.AbsoluteSize.X > 6 then
		x = fill.AbsolutePosition.X + fill.AbsoluteSize.X - 4
	end
	return Vector2.new(x, y) - guiOrigin()
end

local renderSteppedConnection2
local function stopFly()
	if renderSteppedConnection2 then
		renderSteppedConnection2:Disconnect()
		renderSteppedConnection2 = nil
	end
	imageLabel2.Visible = false
	for _, frame in ipairs(frames2) do
		frame.Visible = false
	end
end
local function impactAt(vector: Vector2, size: number, imageColor: Color3)
	imageLabel3.Visible = true
	imageLabel3.Position = UDim2.fromOffset(vector.X, vector.Y)
	imageLabel3.ImageColor3 = imageColor
	imageLabel3.Size = UDim2.fromOffset(size * 0.6, size * 0.6)
	imageLabel3.ImageTransparency = 0.1
	tween(imageLabel3, 0.26, { Size = UDim2.fromOffset(size * 1.3, size * 1.3), ImageTransparency = 1 })
	task.delay(0.27, function() imageLabel3.Visible = false end)
end

local function fly(at: Vector2, vector: Vector2, size: number, imageColor: Color3, mid: Color3, callback)
	stopFly()

	local vector2 = Vector2.new(at.X + (vector.X - at.X) * 0.25, math.min(at.Y, vector.Y) - size * 0.45)
	local halfSize = math.max(26, size * 0.5)
	imageLabel2.Size = UDim2.fromOffset(halfSize, halfSize)
	imageLabel2.ImageColor3 = imageColor
	imageLabel2.ImageTransparency = 0.05
	frame13.BackgroundColor3 = imageColor:Lerp(white, 0.6)
	imageLabel2.Position = UDim2.fromOffset(at.X, at.Y)
	imageLabel2.Visible = true
	local list = {}
	for i, frame in ipairs(frames2) do
		local product = halfSize * 0.34 * (1 - (i - 1) / 7 * 0.7)
		frame.Size = UDim2.fromOffset(product, product)
		frame.BackgroundColor3 = mid:Lerp(imageColor, 0.5)
		frame.BackgroundTransparency = (i - 1) * 0.6 / 7 + 0.25
		frame.Visible = false
	end
	local startTime = os.clock()
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function()
		local progress = math.min(1, (os.clock() - startTime) / 0.26)
		local alpha = progress * progress
		local lerped = at:Lerp(vector2, alpha):Lerp(vector2:Lerp(vector, alpha), alpha)
		imageLabel2.Position = UDim2.fromOffset(lerped.X, lerped.Y)
		table.insert(list, 1, lerped)
		if #list > 15 then table.remove(list) end
		for i, frame in ipairs(frames2) do
			local item = list[i * 2]
			if item then
				frame.Visible = true
				frame.Position = UDim2.fromOffset(item.X, item.Y)
			end
		end
		if progress >= 1 then
			stopFly()
			impactAt(vector, size, imageColor)
			callback()
		end
	end)
end

local function rewardText(vector: Vector2, xp: number, mult: number, textColor: Color3, duration: number?)
	local hudScale2 = hudScale()
	local frame = new("Frame", {
		Name = "BubbleReward",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(hudScale2 * 170, hudScale2 * 56),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, screenGui)
	local uiScale = new("UIScale", { Scale = 0.2 }, frame)

	new("ImageLabel", {
		Size = UDim2.fromOffset(hudScale2 * 36, hudScale2 * 36), Position = UDim2.fromOffset(hudScale2 * -1, 0), BackgroundTransparency = 1,
		Image = require(Shared:WaitForChild("HudAssets")).Icons.Power, ScaleType = Enum.ScaleType.Fit,
		ZIndex = 12,
	}, frame)
	local textLabel = new("TextLabel", {
		Position = UDim2.fromOffset(hudScale2 * 40, 0), Size = UDim2.fromOffset(hudScale2 * 130, hudScale2 * 30), BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = if duration then tostring(duration) .. "s" else "+" .. NumberFormat.Abbreviate(xp), TextSize = hudScale2 * 27, TextColor3 = Color3.fromRGB(255, 226, 120), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
	}, frame)
	new("UIStroke", { Thickness = hudScale2 * 2.6, Color = color }, textLabel)
	local textLabel3 = new("TextLabel", {
		Position = UDim2.fromOffset(hudScale2 * 42, hudScale2 * 28), Size = UDim2.fromOffset(hudScale2 * 120, hudScale2 * 20), BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = "×" .. tostring(mult) .. " BONUS", TextSize = hudScale2 * 17, TextColor3 = textColor, TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
	}, frame)
	new("UIStroke", { Thickness = hudScale2 * 2, Color = color }, textLabel3)
	tween(uiScale, 0.16, { Scale = 1.15 }, Enum.EasingStyle.Back)
	task.delay(0.16, function()
		tween(uiScale, 0.1, { Scale = 1 })
	end)
	tween(frame, 0.5, { Position = UDim2.fromOffset(vector.X, vector.Y - hudScale2 * 30) }, Enum.EasingStyle.Quad)
	task.delay(0.62, function()
		if not frame.Parent then return end
		tween(frame, 0.22, { Position = UDim2.fromOffset(vector.X, vector.Y - hudScale2 * 44) })
		tween(uiScale, 0.22, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.23, function() frame:Destroy() end)
	end)
end

local gain
task.spawn(function()
	local levelBarHUD = script.Parent:WaitForChild("LevelBarHUD", 10)
	gain = levelBarHUD and levelBarHUD:WaitForChild("Gain", 10)
end)

local function barColors(tier: string)
	local x2 = TrainingBubbleConfig.Style[tier] or TrainingBubbleConfig.Style.X2
	local bar = x2.Bar
	if bar then return bar.Light, bar.Mid, bar.Deep end
	return x2.Top, x2.Mid, x2.Deep
end

local currentState

local statesById = {}
local function deliver(state)
	if state.delivered or not state.payload or not state.arrived then return end
	state.delivered = true
	if currentState == state then currentState = nil end
	if statesById[state.id] == state then statesById[state.id] = nil end
	local payload = state.payload
	if LocalPlayer:GetAttribute("IsTraining") ~= true then return end
	local light, mid, deep = barColors(state.tier)

	if not state.combo then playChime(state.tier) end

	if gain and type(payload.Level) == "number" then
		gain:Fire({
			Level = payload.Level, XPNow = payload.XPNow, XPNext = payload.XPNext, Power = payload.Power, LevelsGained = payload.LevelsGained,
			PowerTotal = payload.PowerTotal,
			Bonus = {
				Tier = state.tier,
				Light = light,
				Mid = mid,
				Deep = deep,
				Strength = if state.tier == "X4" then 3 elseif state.tier == "X3" then 2 else 1,
			},
		})
	end
end
local function cancelClaimFx()
	stopFly()
	currentState = nil
	table.clear(statesById)
end

local function ctrlEvent(childName: string): Instance?
	local trainingController = script.Parent:FindFirstChild("TrainingController")
	local bindableEvent = trainingController and trainingController:FindFirstChild(childName)
	return if bindableEvent and bindableEvent:IsA("BindableEvent") then bindableEvent else nil
end
local function playActivate(kind: string)
	local v = if kind == "X4" then 0.92 elseif kind == "X3" then 1 else 1.1
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = assets and assets:FindFirstChild("Sounds")
	local trainFinal_Bubble = sounds and sounds:FindFirstChild("TrainFinal_Bubble")
	if trainFinal_Bubble and trainFinal_Bubble:IsA("Sound") and trainFinal_Bubble.SoundId ~= "" then
		local trainFinalBubbleClone = trainFinal_Bubble:Clone()
		trainFinalBubbleClone.PlaybackSpeed = trainFinal_Bubble.PlaybackSpeed
			* (kind == "Rainbow" and 0.9 or kind == "X4" and 0.95 or kind == "X3" and 0.98 or 1.02)

		trainFinalBubbleClone.Volume *= kind == "Rainbow" and 1.25 or kind == "X4" and 1.1 or kind == "X3" and 1 or 0.9
		if kind == "Rainbow" or kind == "X4" then
			local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
			equalizerSoundEffect.LowGain = if kind == "Rainbow" then 3 else 1.5
			equalizerSoundEffect.MidGain = 0
			equalizerSoundEffect.HighGain = 0
			equalizerSoundEffect.Parent = trainFinalBubbleClone
		end
		trainFinalBubbleClone.Parent = SoundService
		trainFinalBubbleClone:Play()

		local maxLen = tonumber(trainFinal_Bubble:GetAttribute("MaxLen"))
		if maxLen and maxLen > 0.08 then
			task.delay(math.max(0, maxLen / trainFinalBubbleClone.PlaybackSpeed - 0.04), function()
				if trainFinalBubbleClone.Parent then
					tween(trainFinalBubbleClone, 0.04, { Volume = 0 }, Enum.EasingStyle.Linear)
				end
				task.delay(0.045, function()
					if trainFinalBubbleClone.Parent then trainFinalBubbleClone:Stop() end
				end)
			end)
		end
		game:GetService("Debris"):AddItem(trainFinalBubbleClone, 2)
	else
		UIFeedback.Play("Popup", v)
	end
end
task.spawn(function()
	local trainingController = script.Parent:WaitForChild("TrainingController", 15)
	local comboHit = trainingController and trainingController:WaitForChild("ComboHit", 15)
	if not comboHit or not comboHit:IsA("BindableEvent") then return end
	comboHit.Event:Connect(function(key, p, _, _, kind)
		local state = statesById[key]
		if not state or state.delivered then return end
		if kind ~= "done" then
			state.combo = false
			if state.payload and (tonumber(p) or 0) == 0 then
				rewardText(
					state.at,
					tonumber(state.payload.XP) or 0,
					tonumber(state.payload.Mult) or 2,
					barColors(state.tier),
					state.payload.Duration
				)
			end
		end
		state.arrived = true
		deliver(state)
	end)
end)

local lastTime = 0
local function claimBubble()
	local thisValue = v2
	if not thisValue or thisValue.claimed then return end
	if os.clock() - lastTime < 0.15 then return end
	lastTime = os.clock()
	if thisValue.preview then
		return
	end
	thisValue.claimed = true
	local at = Vector2.new(
		frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2,
		frame.AbsolutePosition.Y + frame.AbsoluteSize.Y / 2
	)
		- guiOrigin()
	local imageColor, mid = barColors(thisValue.tier)

	playActivate(thisValue.tier)
	popFx(at, thisValue.size, imageColor, mid)
	local state = {
		id = thisValue.id,
		tier = thisValue.tier,
		at = at,
		arrived = false,
		payload = nil,
		delivered = false,
		combo = false,
	}
	currentState = state
	statesById[thisValue.id] = state
	-- Free bubbles grant a timed multiplier, not an instant XP combo.
	local v = if thisValue.tier == "Rainbow" then ctrlEvent("Combo") else nil
	if reduced() then
		frame.Visible = false
	else
		tween(uiScale, 0.07, { Scale = 1.16 }, Enum.EasingStyle.Quad)
		tween(imageLabel, 0.07, { ImageTransparency = 1 })
	end
	task.delay(0.07, function()
		if v2 == thisValue then
			hideAll()
		end
	end)
	local vector = barPoint()
	if v then
		state.combo = true
		local _, _, deep = barColors(thisValue.tier)
		v:Fire("start", thisValue.id, thisValue.mult, imageColor, deep, at)

		task.delay(3.5, function()
			if statesById[state.id] == state and not state.arrived then
				if state.combo and state.payload == nil then state.combo = false end
				state.arrived = true
				deliver(state)
			end
		end)
	elseif vector and not reduced() and not lowFx() then
		fly(at, vector, thisValue.size, imageColor, mid, function()
			state.arrived = true
			deliver(state)
		end)

		task.delay(0.6, function()
			if currentState == state and not state.arrived then
				state.arrived = true
				deliver(state)
			end
		end)
	else
		state.arrived = true
	end
	TrainingBubble:FireServer("claim", thisValue.id)
end
textButton.Activated:Connect(claimBubble)

local PadKit = require(Shared:WaitForChild("PadKit"))
PadKit.Action("bubble", function(): boolean
	if v2 and not v2.claimed then
		claimBubble()
		return true
	end
	return false
end)
PadKit.Action("bubbleReady", function() return v2 ~= nil and not v2.claimed end)

local Rainbow = TrainingBubbleConfig.Paid.Rainbow
local LivePrice = require(Shared:WaitForChild("LivePrice"))

local colors = {
	Color3.fromRGB(255, 70, 96), Color3.fromRGB(255, 146, 44), Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 222, 110),
	Color3.fromRGB(48, 204, 255), Color3.fromRGB(86, 116, 255), Color3.fromRGB(184, 84, 255), Color3.fromRGB(255, 84, 200),
}
local color2 = Color3.fromRGB(38, 40, 66)
local function iris(x: number)
	local len = #colors
	local product = x % 1 * len
	local rounded = math.floor(product)
	local alpha = product - rounded
	alpha = alpha * alpha * (3 - alpha * 2)
	return colors[rounded % len + 1]:Lerp(colors[(rounded + 1) % len + 1], alpha)
end
local data2 = floatRig("PaidBubble")
local frame14 = new("Frame", {
	Name = "PaidBubble",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, -400),
	Size = UDim2.fromOffset(150, 150),
	Visible = false,
}, data2.ph)
local uiScale3 = new("UIScale", { Name = "Pop" }, frame14)
local imageLabel4 = new("ImageLabel", {
	Name = "Glow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.7, 1.7),
	BackgroundTransparency = 1,
	Image = "rbxassetid://112127736032554",
	ImageTransparency = 0.5,
	ZIndex = 1,
}, frame14)
local frame15 = new("Frame", {
	Name = "Squash",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame14)
local uiScale4 = new("UIScale", { Name = "Breath" }, frame15)
local frame16 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 2,
}, frame15)
round(frame16)
local uiStroke6 = new(
	"UIStroke",
	{ Thickness = 3, Color = color2, Transparency = 0.05, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame16
)
local frame17 = new("Frame", {
	Name = "Iris",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 3,
}, frame16)
round(frame17)
local uiGradient4 = new("UIGradient", { Rotation = 35 }, frame17)

local frame18 = new("Frame", {
	Name = "Core",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 3,
}, frame16)
round(frame18)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.55 }, { 0.45, 0.72 }, { 1, 1 } }) }, frame18)

local frame19 = new("Frame", {
	Name = "Shade",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(40, 30, 90),
	BorderSizePixel = 0,
	ZIndex = 4,
}, frame16)
round(frame19)
new("UIGradient", { Rotation = 55, Transparency = seq({ { 0, 1 }, { 0.55, 1 }, { 1, 0.7 } }) }, frame19)
local frame20 = new("Frame", {
	Name = "InnerRim",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, frame16)
round(frame20)
local uiStroke7 = new("UIStroke", { Thickness = 2, Color = white, Transparency = 0.35 }, frame20)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.05 }, { 0.5, 0.85 }, { 1, 0.3 } }) }, uiStroke7)
local frame21 = new("Frame", {
	Name = "Highlight", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.35, 0.24), Size = UDim2.fromScale(0.48, 0.22), Rotation = -32,
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 6,
}, frame16)
round(frame21)
new("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0.02 }, { 1, 0.88 } }) }, frame21)
round(new("Frame", {
	Name = "Dot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.69, 0.19),
	Size = UDim2.fromScale(0.075, 0.075),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
	ZIndex = 6,
}, frame16))

local textLabel3 = new("TextLabel", {
	Name = "Mult", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.9, 0.42), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "×50", TextSize = 56, TextColor3 = white,
	ZIndex = 8,
}, frame16)
local uiStroke8 = new(
	"UIStroke",
	{ Thickness = 3.4, Color = color2, LineJoinMode = Enum.LineJoinMode.Round },
	textLabel3
)
local textLabel4 = new("TextLabel", {
	Name = "Power", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.69), Size = UDim2.fromScale(0.8, 0.15), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "POWER", TextSize = 20, TextColor3 = white,
	ZIndex = 8,
}, frame16)
local uiStroke9 = new(
	"UIStroke",
	{ Thickness = 2.2, Color = color2, LineJoinMode = Enum.LineJoinMode.Round },
	textLabel4
)
local textLabel5 = new("TextLabel", {
	Name = "Gain", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromScale(0.8, 0.2), BackgroundTransparency = 1,
	Font = FredokaOne, Text = "", TextSize = 30, TextColor3 = Color3.fromRGB(255, 244, 150),
	ZIndex = 8,
	Visible = false,
}, frame16)
local uiStroke10 = new(
	"UIStroke",
	{ Thickness = 2.8, Color = color2, LineJoinMode = Enum.LineJoinMode.Round },
	textLabel5
)
local frame22 = new("Frame", {
	Name = "Price",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.97),
	Size = UDim2.fromScale(0.56, 0.2),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 9,
}, frame15)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame22)
new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(150, 245, 120), Color3.fromRGB(46, 170, 60)) },
	frame22
)
local uiStroke11 = new(
	"UIStroke",
	{ Thickness = 2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame22
)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0.04, 0), SortOrder = Enum.SortOrder.LayoutOrder,
}, frame22)
new("ImageLabel", {
	Name = "Robux", LayoutOrder = 1, Size = UDim2.fromScale(0.72, 0.72), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1,
	Image = Robux, ScaleType = Enum.ScaleType.Fit,
	ZIndex = 10,
}, frame22)
local textLabel6 = new("TextLabel", {
	Name = "Amount", LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 0.9), BackgroundTransparency = 1, Font = FredokaOne,
	Text = tostring(Rainbow.Robux or 9), TextSize = 20, TextColor3 = white,
	ZIndex = 10,
}, frame22)
local uiStroke12 = new("UIStroke", { Thickness = 2, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel6)
LivePrice.Bind("TrainX50", Rainbow.Robux or 9, function(p: number): boolean
	if not textLabel6.Parent then return false end
	textLabel6:SetAttribute("Price", NumberFormat.Abbreviate(p))
	if frame22:GetAttribute("Free") ~= true then textLabel6.Text = NumberFormat.Abbreviate(p) end
	return true
end)
local guiObjects = {}
local list2 = { { 0.04, 0.22 }, { 0.97, 0.34 }, { 0.88, 0.86 }, { 0.5, -0.07 } }
for i = 1, #list2 do
	table.insert(guiObjects, new("ImageLabel", {
		Name = "Sparkle" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(list2[i][1], list2[i][2]),
		Size = UDim2.fromScale(0.16, 0.16), BackgroundTransparency = 1, Image = Sparkle,
		ImageTransparency = 1,
		ZIndex = 9,
	}, frame14))
end

local textButton2 = new("TextButton", {
	Name = "Hit",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.15, 1.15),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 11,
	Selectable = false,
}, frame14)
round(textButton2)

local v3
local renderSteppedConnection3
local currentVector
local function paidHide()
	if renderSteppedConnection3 then
		renderSteppedConnection3:Disconnect()
		renderSteppedConnection3 = nil
	end
	frame14.Visible = false
	for _, guiObject in ipairs(guiObjects) do
		guiObject.ImageTransparency = 1
	end
	v3 = nil
end
local function paintIris(x: number)
	local v = x / 5
	local colorSequenceKeypoints = {}
	for i = 0, 12 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(i / 12, iris(v + i / 12 * 0.85)))
	end
	uiGradient4.Color = ColorSequence.new(colorSequenceKeypoints)
	imageLabel4.ImageColor3 = iris(v + 0.35)
end
local function paidStep()
	if renderSteppedConnection3 then return end
	renderSteppedConnection3 = RunService.RenderStepped:Connect(function(dt: number)
		local v = v3
		if not v then
			paidHide()
			return
		end
		local elapsed = os.clock() - v.born
		local reduced2 = reduced()
		if v.offset then
			local anchorNow2 = anchorNow()
			if anchorNow2 then
				local base = clampToScreen(anchorNow2 + v.offset, v.size)
				local distance = (base - v.base).Magnitude
				if distance > 0.5 and (v.following or distance > 10) then
					v.following = true
					v.base = v.base:Lerp(base, math.min(1, dt * 14))
					if (base - v.base).Magnitude < 0.5 then
						v.base = base
						v.following = false
					end
				end
			end
		end

		local v4 = if reduced2 then 0 else math.sin(elapsed * 3.9 + 1.3) * 5
		local v5 = if reduced2 then 0 else math.sin(elapsed * 1.9 + 0.4) * 3
		placeRig(data2, frame14, v.base, v5, v4, if reduced2 then 0 else math.sin(elapsed * 2.3) * 3)
		uiScale4.Scale = if reduced2 then 1 else math.sin(elapsed * 2.2) * 0.025 + 1

		paintIris(elapsed)
		uiGradient4.Rotation = if reduced2 then 35 else (35 + elapsed * 22) % 360
		imageLabel4.ImageTransparency = math.sin(elapsed * 2.6) * 0.08 + 0.48
		for i, guiObject in ipairs(guiObjects) do
			local v6 = math.sin(elapsed * (i * 0.29 + 1.6) + i * 2.1) * 0.5 + 0.5
			guiObject.ImageTransparency = 1 - v6 * 0.6 * v6
			guiObject.Size = UDim2.fromScale(v6 * 0.08 + 0.1, v6 * 0.08 + 0.1)
			guiObject.Rotation = elapsed * 30 + i * 40
			guiObject.ImageColor3 = iris(elapsed / 5 + i * 0.21):Lerp(white, 0.4)
		end
	end)
end
local function rectAround(frame, y: number)
	local vector = frame.AbsolutePosition - guiOrigin()
	local absoluteSize = frame.AbsoluteSize
	return { vector.X - y, vector.Y - y, vector.X + absoluteSize.X + y, vector.Y + absoluteSize.Y + y, 50 }
end

fn = function()
	if frame14.Visible then return { rectAround(frame14, 18) } end
	return nil
end
local function paidSize(): number
	local product = sizePx() * (TrainingBubbleConfig.Style.Rainbow and TrainingBubbleConfig.Style.Rainbow.Scale or 1.9)
	return math.min(product, screenGui.AbsoluteSize.Y * 0.42)
end
local function showPaid(id: string, duration: number, flag: boolean?, flag2: boolean?, p: number?)
	paidHide()
	textLabel5.Visible = p ~= nil
	if p then textLabel5.Text = "+" .. NumberFormat.Abbreviate(p) end
	textLabel3.Position = UDim2.fromScale(0.5, if p then 0.35 else 0.42)
	textLabel4.Position = UDim2.fromScale(0.5, if p then 0.76 else 0.69)

	frame22:SetAttribute("Free", flag2 == true)
	local robux = frame22:FindFirstChild("Robux")
	if robux then robux.Visible = flag2 ~= true end
	textLabel6.Text = flag2 and "FREE" or tostring(textLabel6:GetAttribute("Price") or Rainbow.Robux or 9)
	local size = paidSize()
	frame14.Size = UDim2.fromOffset(size, size)
	textLabel3.TextSize = math.floor(size * (p and 0.32 or 0.38) + 0.5)
	textLabel5.TextSize = math.floor(size * 0.2 + 0.5)
	uiStroke10.Thickness = math.clamp(size * 0.02, 2, 3.4)
	textLabel4.TextSize = math.floor(size * 0.13 + 0.5)
	textLabel6.TextSize = math.floor(size * 0.13 + 0.5)
	uiStroke8.Thickness = math.clamp(size * 0.024, 2.4, 4)
	uiStroke9.Thickness = math.clamp(size * 0.016, 1.6, 2.6)
	uiStroke12.Thickness = math.clamp(size * 0.014, 1.4, 2.2)
	uiStroke11.Thickness = math.clamp(size * 0.014, 1.6, 2.4)
	uiStroke6.Thickness = math.clamp(size * 0.02, 2.2, 3.4)
	local list = if frame.Visible then { rectAround(frame, 18) } else nil
	local base, offset = pickSpot(size, list)
	base = Vector2.new(math.floor(base.X + 0.5), math.floor(base.Y + 0.5))
	placeRig(data2, frame14, base, 0, 0, 0)
	uiScale4.Scale = 1
	paintIris(0)
	frame14.Visible = true
	v3 = {
		id = id,
		born = os.clock(),
		expires = os.clock() + duration,
		base = base,
		offset = offset,
		size = size,
		claimed = false,
		preview = flag == true,
	}
	if reduced() then
		uiScale3.Scale = 1
	else
		uiScale3.Scale = 0.05
		imageLabel4.ImageTransparency = 1
		tween(uiScale3, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	paidStep()
	if not flag then
		local thisValue = v3
		task.delay(duration, function()
			if v3 ~= thisValue or thisValue.claimed then return end
			thisValue.claimed = true
			if reduced() then
				paidHide()
				return
			end
			tween(uiScale3, 0.1, { Scale = 1.04 }, Enum.EasingStyle.Sine)
			task.delay(0.1, function()
				if v3 ~= thisValue then return end
				tween(uiScale3, 0.34, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				tween(imageLabel4, 0.34, { ImageTransparency = 1 })
			end)
			task.delay(0.46, function()
				if v3 == thisValue then
					paidHide()
				end
			end)
		end)
	end
end
local lastTime2 = 0
textButton2.Activated:Connect(function()
	local thisValue = v3
	if not thisValue or thisValue.claimed then return end
	if os.clock() - lastTime2 < 0.6 then return end
	lastTime2 = os.clock()
	if thisValue.preview then return end
	thisValue.claimed = true
	local vector = Vector2.new(
		frame14.AbsolutePosition.X + frame14.AbsoluteSize.X / 2,
		frame14.AbsolutePosition.Y + frame14.AbsoluteSize.Y / 2
	)
		- guiOrigin()
	currentVector = vector
	playActivate("Rainbow")
	popFx(vector, thisValue.size, Color3.fromRGB(255, 236, 250), Color3.fromRGB(200, 170, 255))
	if reduced() then
		frame14.Visible = false
	else
		tween(uiScale3, 0.08, { Scale = 1.14 }, Enum.EasingStyle.Quad)
		tween(imageLabel4, 0.08, { ImageTransparency = 1 })
	end
	task.delay(0.08, function()
		if v3 == thisValue then
			paidHide()
		end
	end)
	TrainingBubble:FireServer("buyPaid", thisValue.id)
end)

local function onPaidGranted(payload)
	local xp = tonumber(payload.XP) or 0
	local at = currentVector or Vector2.new(screenGui.AbsoluteSize.X * 0.36, screenGui.AbsoluteSize.Y * 0.42)
	local v, mid, deep = barColors("Rainbow")
	local v4 = if LocalPlayer:GetAttribute("IsTraining") == true then ctrlEvent("Combo") else nil
	local state = {
		id = tostring(payload.Id),
		tier = "Rainbow",
		at = at,
		arrived = false,
		payload = payload,
		delivered = false,
		combo = v4 ~= nil,
	}
	statesById[state.id] = state
	if v4 then
		v4:Fire("start", state.id, tonumber(payload.Mult) or 50, v, deep, at)
		v4:Fire("reward", state.id, xp)
		task.delay(3.5, function()
			if statesById[state.id] == state and not state.arrived then
				state.combo = false
				state.arrived = true
				deliver(state)
			end
		end)
	else
		rewardText(at, xp, tonumber(payload.Mult) or 50, mid)
		state.arrived = true
		deliver(state)
	end
end

TrainingBubble.OnClientEvent:Connect(function(kind, payload)
	if kind == "spawnPaid" and type(payload) == "table" and type(payload.Id) == "string" then
		showPaid(
			payload.Id,
			math.clamp(tonumber(payload.Lifetime) or 5, 1, 10),
			nil,
			payload.Free == true,
			tonumber(payload.Power)
		)
	elseif kind == "clearPaid" then
		paidHide()
	else
		if kind == "paidGranted" and type(payload) == "table" then
			onPaidGranted(payload)
			return
		elseif kind == "paidRejected" then
			return
		end
		if kind == "spawn" and type(payload) == "table" and type(payload.Id) == "string" then
			show(
				payload.Id,
				tostring(payload.Tier),
				tonumber(payload.Mult) or 2,
				math.clamp(tonumber(payload.Lifetime) or 3, 0.5, 10)
			)
		elseif kind == "clear" then
			hideAll()
			cancelClaimFx()
		elseif kind == "claimed" and type(payload) == "table" then
			if LocalPlayer:GetAttribute("IsTraining") ~= true then
				currentState = nil
			else
				local textColor = barColors(tostring(payload.Tier))
				local state = statesById[payload.Id]
					or (if currentState and currentState.id == payload.Id then currentState else nil)
				if state then
					state.payload = payload
					if state.combo then
						local combo = ctrlEvent("Combo")
						if combo then combo:Fire("reward", state.id, tonumber(payload.XP) or 0) end
					else
						rewardText(state.at, tonumber(payload.XP) or 0, tonumber(payload.Mult) or 2, textColor, payload.Duration)
					end
					deliver(state)
				else
					local absoluteSize = screenGui.AbsoluteSize
					rewardText(
						v or Vector2.new(absoluteSize.X * 0.36, absoluteSize.Y * 0.42),
						tonumber(payload.XP) or 0,
						tonumber(payload.Mult) or 2,
						textColor,
						payload.Duration
					)
					deliver({
						id = payload.Id,
						tier = tostring(payload.Tier),
						arrived = true,
						payload = payload,
						delivered = false,
					})
				end
			end
		elseif kind == "rejected" and type(payload) == "table" then
			if currentState and currentState.id == payload.Id then currentState = nil end
			local state = statesById[payload.Id]
			if state then
				statesById[payload.Id] = nil
				if state.combo then
					local combo = ctrlEvent("Combo")
					if combo then combo:Fire("cancel", state.id) end
				end
			end
		end
	end
end)

LocalPlayer:GetAttributeChangedSignal("IsTraining"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true then
		hideAll()
		paidHide()
		cancelClaimFx()
	end
end)
LocalPlayer.CharacterRemoving:Connect(function()
	hideAll()
	paidHide()
	cancelClaimFx()
end)

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("DebugBubblePreview"):Connect(function()
		local debugBubblePreview = LocalPlayer:GetAttribute("DebugBubblePreview")
		if type(debugBubblePreview) ~= "string" or debugBubblePreview == "" then
			hideAll()
			paidHide()
			return
		elseif debugBubblePreview == "Rainbow" then
			hideAll()
			showPaid("preview", 999, true)
			return
		end
		local freeTier = TrainingBubbleConfig.FreeTier(debugBubblePreview)
		if freeTier then
			paidHide()
			show("preview", debugBubblePreview, freeTier.Mult, 999, true)
		end
	end)
end