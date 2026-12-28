local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local StrikeBanner = {}

local byId = { Double = 1.05, Triple = 1.3, Jackpot = 1.85, Perfect = 0.9 }
local byId2 = { Double = 70, Triple = 80, Jackpot = 92, Perfect = 76 }
local currentStrikeBanner

local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local function counterHidden(flag: boolean)
	local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	local throwHUD = playerGui and playerGui:FindFirstChild("ThrowHUD")
	local distanceCounter = throwHUD and throwHUD:FindFirstChild("DistanceCounter")
	if not distanceCounter or not distanceCounter:IsA("TextLabel") then return end

	local v = if flag then 1 else 0
	tween(distanceCounter, if flag then 0.12 else 0.3, { TextTransparency = v })
	for _, uiStroke in ipairs(distanceCounter:GetChildren()) do
		if uiStroke:IsA("UIStroke") then
			tween(uiStroke, if flag then 0.12 else 0.3, { Transparency = v })
		end
	end
end

function StrikeBanner.Clear()
	if currentStrikeBanner then
		currentStrikeBanner:Destroy()
		currentStrikeBanner = nil
		counterHidden(false)
	end
end

function StrikeBanner.Show(data, flag: boolean?)
	StrikeBanner.Clear()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	counterHidden(true)
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local clamped = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.5, 1.6)
	local isJackpot = data.Id == "Jackpot"
	local strikeBanner = Instance.new("ScreenGui")
	strikeBanner.Name = "StrikeBanner"
	strikeBanner.IgnoreGuiInset = true
	strikeBanner.ResetOnSpawn = false
	strikeBanner.DisplayOrder = 40
	strikeBanner.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	currentStrikeBanner = strikeBanner

	local root = Instance.new("CanvasGroup")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.22)
	root.Size = UDim2.fromScale(1, 0.3)
	root.BackgroundTransparency = 1
	root.Parent = strikeBanner
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = root

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(clamped * 520, clamped * 150)
	frame.BackgroundColor3 = data.Glow
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.35),
		NumberSequenceKeypoint.new(0.7, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient.Parent = frame
	frame.Parent = root

	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(0.5, 0.5)
	frame2.Size = UDim2.fromScale(1, 1)
	frame2.BackgroundTransparency = 1
	frame2.Parent = root
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, math.floor(clamped * 1))
	uiListLayout.Parent = frame2

	local textSize = math.floor((byId2[data.Id] or 72) * clamped)
	local color = data.Glow:Lerp(Color3.new(0, 0, 0), 0.62)
	local list = {}
	local title = data.Title
	for i = 1, #title do
		local text = title:sub(i, i)
		local frame3 = Instance.new("Frame")
		frame3.BackgroundTransparency = 1
		frame3.LayoutOrder = i
		frame3.Size = UDim2.fromOffset(
			if text == " " then textSize * 0.32 else textSize * (text == "!" and 0.36 or 0.66),
			textSize * 1.2
		)
		frame3.Parent = frame2
		if text ~= " " then
			local uiScale2 = Instance.new("UIScale")
			uiScale2.Scale = 0
			uiScale2.Parent = frame3
			local textLabel = Instance.new("TextLabel")
			textLabel.BackgroundTransparency = 1
			textLabel.Size = UDim2.fromScale(1, 1)
			textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			textLabel.Position = UDim2.fromScale(0.5, 0.5)
			textLabel.Font = Enum.Font.FredokaOne
			textLabel.Text = text
			textLabel.TextSize = textSize
			textLabel.TextColor3 = Color3.new(1, 1, 1)
			local uiGradient2 = Instance.new("UIGradient")
			uiGradient2.Rotation = 90
			uiGradient2.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, data.Secondary),
				ColorSequenceKeypoint.new(0.55, data.Primary),
				ColorSequenceKeypoint.new(1, data.Primary:Lerp(data.Glow, 0.6)),
			})
			uiGradient2.Parent = textLabel
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Thickness = math.max(2, clamped * 5)
			uiStroke.Color = color
			uiStroke.LineJoinMode = Enum.LineJoinMode.Round
			uiStroke.Parent = textLabel
			textLabel.Parent = frame3

			local textLabelClone = textLabel:Clone()
			textLabelClone:ClearAllChildren()
			textLabelClone.TextColor3 = Color3.new(1, 1, 1)
			textLabelClone.TextTransparency = 1
			textLabelClone.ZIndex = 2
			textLabelClone.Parent = frame3
			table.insert(list, { holder = frame3, s = uiScale2, shine = textLabelClone, label = textLabel })
		end
	end
	strikeBanner.Parent = playerGui
	local v = if isJackpot then 0.045 else 0.022

	for i, item in ipairs(list) do
		local duration = (i - 1) * v
		item.label.Position = UDim2.new(0.5, 0, 0.5, if isJackpot then clamped * -60 else clamped * -26)
		task.delay(duration, function()
			if not strikeBanner.Parent then return end
			tween(item.s, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
			tween(item.label, 0.32, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
		end)
	end
	local v2 = (#list - 1) * v + 0.32

	uiScale.Scale = 1.18
	tween(uiScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	frame.BackgroundTransparency = 0.2
	frame.Size = UDim2.fromOffset(clamped * 360, clamped * 110)
	tween(frame, 0.5, {
		BackgroundTransparency = if flag then 0.75 else 0.55,
		Size = UDim2.fromOffset(clamped * 640, clamped * 170),
	})

	if not flag then
		local startTime = os.clock()
		local random = Random.new()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local elapsed = os.clock() - startTime
			if elapsed > 0.35 or not strikeBanner.Parent then
				renderSteppedConnection:Disconnect()
				root.Position = UDim2.fromScale(0.5, 0.22)
				return
			end
			local max = clamped * 9 * (1 - elapsed / 0.35) * data.Intensity
			root.Position = UDim2.new(0.5, random:NextNumber(-max, max), 0.22, random:NextNumber(-max, max))
		end)
	end

	local function sweep(x: number)
		for i, item in ipairs(list) do
			task.delay(x + (i - 1) * 0.03, function()
				if not strikeBanner.Parent then return end
				item.shine.TextTransparency = 0.15
				tween(item.shine, 0.28, { TextTransparency = 1 })
			end)
		end
	end
	sweep(v2 * 0.6)
	if isJackpot then sweep(v2 + 0.55) end

	task.delay(byId[data.Id] or 1.2, function()
		if currentStrikeBanner ~= strikeBanner then return end
		tween(uiScale, 0.28, { Scale = 1.12 })
		tween(root, 0.28, { GroupTransparency = 1 })
		counterHidden(false)
		task.delay(0.3, function()
			if currentStrikeBanner == strikeBanner then
				StrikeBanner.Clear()
			else
				strikeBanner:Destroy()
			end
		end)
	end)
end

return StrikeBanner