local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))

local LocalPlayer = Players.LocalPlayer
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 26)
local color2 = Color3.fromRGB(200, 255, 96)
local color3 = Color3.fromRGB(112, 226, 44)
local color4 = Color3.fromRGB(118, 222, 255)

local UpgradeNotice = {}
UpgradeNotice.W, UpgradeNotice.H = 520, 132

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
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function text(parent, text2: string, textSize: number, textColor: Color3, thickness: number, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = text2, TextSize = textSize, TextColor3 = textColor, ZIndex = 4,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	for k, item in pairs(items) do
		textLabel[k] = item
	end
	return textLabel
end

local parent
local parent2
local uiScale
local function levelUpBlock(): Instance?
	local levelUpPops = LocalPlayer.PlayerGui:FindFirstChild("LevelUpPops")
	local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
	local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")
	return if levelUp and levelUp:IsA("GuiObject") then levelUp else nil
end
local function scaleNow(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.min(
		math.max(HudAssets.Scale(viewportSize.Y) * 0.95, if v then 0.8 else 0.74),
		1.1,
		viewportSize.X * 0.92 / 520
	)
end
local function targetY()
	local globalRankHUD = LocalPlayer.PlayerGui:FindFirstChild("GlobalRankHUD")
	local v = (globalRankHUD and tonumber(globalRankHUD:GetAttribute("PopupY")) or 44) + scaleNow() * 6
	local guiObject = levelUpBlock()
	if guiObject and guiObject.Visible then v += guiObject.AbsoluteSize.Y + 4 end
	return v
end
local function ensureGui()
	if parent and parent.Parent then return end
	parent = new("ScreenGui", {
		Name = "UpgradeNotice",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 9,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, LocalPlayer.PlayerGui)
	parent2 = new("Frame", {
		Name = "Area",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, targetY()),
		Size = UDim2.fromOffset(520, 132),
		BackgroundTransparency = 1,
	}, parent)
	uiScale = new("UIScale", {}, parent2)
	uiScale.Scale = scaleNow()
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if uiScale then
			uiScale.Scale = scaleNow()
		end
	end)
end

function UpgradeNotice.Show(data)
	ensureGui()
	local duration = data.duration or 5
	local reduced2 = reduced()
	local frame = new("Frame", {
		Name = "Notice",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, if reduced2 then 0 else -16),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, parent2)
	local uiScale = new("UIScale", { Scale = if reduced2 then 1 else 0.6 }, frame)
	local canvasGroup = new("CanvasGroup", {
		Name = "Card",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
	}, frame)
	local frame2 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0 },
		canvasGroup
	)
	new("UICorner", { CornerRadius = UDim.new(0, 18) }, frame2)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(54, 68, 104), Color3.fromRGB(32, 40, 66)) },
		frame2
	)
	local frame3 = new("Frame", {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, canvasGroup)
	new("UICorner", { CornerRadius = UDim.new(0, 15) }, frame3)
	new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame3)
	local frame4 = new("Frame", {
		Position = UDim2.fromOffset(4.5, 4.5),
		Size = UDim2.new(1, -9, 1, -9),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, canvasGroup)
	new("UICorner", { CornerRadius = UDim.new(0, 13.5) }, frame4)
	new(
		"UIStroke",
		{ Thickness = 1.5, Color = white, Transparency = 0.86, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame4
	)

	local frame5 = new("Frame", {
		Name = "Picture", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, -3), Size = UDim2.fromOffset(90, 90),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, canvasGroup)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame5)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(92, 136, 206), Color3.fromRGB(46, 76, 140)) },
		frame5
	)
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame5)
	if data.picture then pcall(data.picture, frame5) end

	local textLabel = text(canvasGroup, data.heading or "UPGRADE AVAILABLE!", 33, white, 3.4, {
		Name = "Heading", Position = UDim2.fromOffset(114, 13), Size = UDim2.fromOffset(300, 38),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	new("UITextSizeConstraint", { MaxTextSize = 33, MinTextSize = 18 }, textLabel)
	textLabel.TextScaled = true
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color2, color3) }, textLabel)
	text(canvasGroup, data.text, 25, white, 2.6, {
		Name = "Text",
		Position = UDim2.fromOffset(114, 53),
		Size = UDim2.fromOffset(300, 29),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	if data.stat and data.stat ~= "" then
		text(canvasGroup, data.stat, 23, data.statColor or color4, 2.4, {
			Name = "Stat", Position = UDim2.fromOffset(114, 84), Size = UDim2.fromOffset(300, 27), RichText = true,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end

	local frame6 = new("Frame", {
		Name = "UpgradeBadge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(466, 83),
		Size = UDim2.fromOffset(80, 62), BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, canvasGroup)
	frame6.Rotation = 0.01
	local uiScale2 = new("UIScale", { Scale = if reduced2 then 1 else 0.3 }, frame6)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame6)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(46, 112, 52), Color3.fromRGB(24, 70, 32)) },
		frame6
	)
	new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame6)
	local frame7 = new("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, frame6)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame7)
	local uiStroke = new("UIStroke", {
		Thickness = 1.5,
		Color = Color3.fromRGB(176, 255, 110),
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame7)
	local imageLabel = new("ImageLabel", {
		Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1,
		Image = HudAssets.Icons.UpgradeArrow or "", ScaleType = Enum.ScaleType.Fit,
		ZIndex = 6,
		Rotation = 0.01,
	}, frame6)
	text(frame6, "UPGRADE", 16, white, 2.4, {
		Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})
	local frame8 = new("Frame", {
		Name = "Countdown", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -9), Size = UDim2.new(1, -40, 0, 5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, canvasGroup)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame8)
	local frame9 = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(150, 236, 70),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, frame8)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame9)

	local done2 = false
	local functions = {}
	local result = UIKit.Close(canvasGroup, {
		px = 30,
		z = 10,
		anchor = Vector2.new(0.5, 0),
		position = UDim2.new(1, -54, 0, 10),
		name = "Close",
	})
	result.hit.Size = UDim2.fromOffset(56, 56)
	result.hit.AnchorPoint = Vector2.new(0.5, 0.5)
	result.hit.Position = UDim2.fromScale(0.5, 0.5)

	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if parent2 then
			local targetY2 = targetY()
			local offset = parent2.Position.Y.Offset
			parent2.Position = UDim2.new(0.5, 0, 0, offset + (targetY2 - offset) * math.min(1, dt * 14))
		end
		if not reduced2 then
			local elapsed = os.clock() - startTime
			imageLabel.Position = UDim2.new(0.5, 0, 0, 4 - math.abs(math.sin(elapsed * 2.6)) * 4)
			if elapsed > 0.5 then
				local v = math.sin(elapsed * 3.4) * 0.5 + 0.5
				uiScale2.Scale = v * 0.045 + 1
				uiStroke.Transparency = 0.6 - v * 0.4
			end
		end
	end)
	if parent2 then parent2.Position = UDim2.new(0.5, 0, 0, targetY()) end

	local function done(flag: boolean)
		renderSteppedConnection:Disconnect()
		frame:Destroy()
		if data.onDone then task.spawn(data.onDone, flag) end
	end
	function functions.Hide(flag: boolean?, flag2: boolean?)
		if done2 then return end
		done2 = true
		if (flag or reduced2) and flag then
			done(flag2 == true)
			return
		end
		tween(canvasGroup, 0.22, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(frame, 0.22, { Position = UDim2.new(0.5, 0, 0, -12) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(uiScale, 0.22, { Scale = 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.24, function()
			done(flag2 == true)
		end)
	end
	result.hit.Activated:Connect(function()
		UIFeedback.Play("Click")
		functions.Hide(false, true)
	end)

	if data.onAction then
		local textButton = new("TextButton", {
			Name = "Hit",
			Size = UDim2.new(1, 12, 1, 12),
			Position = UDim2.fromOffset(-6, -6),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 9,
		}, frame6)
		textButton.MouseButton1Down:Connect(function()
			if not done2 then frame6.Size = UDim2.fromOffset(76, 58) end
		end)
		textButton.InputEnded:Connect(function() frame6.Size = UDim2.fromOffset(80, 62) end)
		textButton.Activated:Connect(function()
			if done2 or os.clock() - startTime < 0.8 then return end
			UIFeedback.Play("Click")
			functions.Hide(not data.smoothExit, true)
			task.spawn(data.onAction)
		end)
	end

	tween(canvasGroup, 0.12, { GroupTransparency = 0 })
	if not reduced2 then
		tween(frame, 0.26, { Position = UDim2.new(0.5, 0, 0, 0) }, Enum.EasingStyle.Back)
		tween(uiScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.1, function()
			tween(uiScale2, 0.38, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
	pcall(UIFeedback.Play, "Popup")
	tween(frame9, duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
	task.delay(duration, function() functions.Hide(false, false) end)
	return functions
end

return UpgradeNotice