local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local LocalPlayer = Players.LocalPlayer

local lucks = {
	Luck = { "rbxassetid://129999605379344", "x2 LUCK", Color3.fromRGB(120, 255, 120) },
	Money = { "rbxassetid://125841856699565", "x2 CASH", Color3.fromRGB(255, 214, 90) },
	Power = { "rbxassetid://91888380548629", "x2 POWER", Color3.fromRGB(120, 200, 255) },
}
local function codeRewardPopup(list)
	local clones = {}
	local clonesByBoost = {}
	for _, item in ipairs(list) do
		local clone = if item.Kind == "Boost" and item.Boost then clonesByBoost[item.Boost] else nil
		if clone then
			clone.Seconds = (tonumber(clone.Seconds) or 0) + (tonumber(item.Seconds) or 0)
		else
			local clone2 = table.clone(item)
			table.insert(clones, clone2)
			if item.Kind == "Boost" and item.Boost then clonesByBoost[item.Boost] = clone2 end
		end
	end
	list = clones
	local TweenService = game:GetService("TweenService")
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local playerGuiCodeRewardPopup = playerGui:FindFirstChild("CodeRewardPopup")
	if playerGuiCodeRewardPopup then playerGuiCodeRewardPopup:Destroy() end
	local codeRewardPopup2 = Instance.new("ScreenGui")
	codeRewardPopup2.Name = "CodeRewardPopup"
	codeRewardPopup2.IgnoreGuiInset = true
	codeRewardPopup2.ResetOnSpawn = false
	codeRewardPopup2.DisplayOrder = 60
	codeRewardPopup2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.BackgroundColor3 = Color3.new(0, 0, 0)
	textButton.BackgroundTransparency = 1
	textButton.Parent = codeRewardPopup2
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(#list * 170 + 120, 250)
	frame.BackgroundColor3 = Color3.fromRGB(46, 28, 92)
	frame.Parent = codeRewardPopup2
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = frame
	local function fit()
		local viewport = codeRewardPopup2.AbsoluteSize
		if viewport.X < 1 or viewport.Y < 1 then return 1 end
		return math.min(viewport.X * 0.9 / frame.Size.X.Offset, viewport.Y * 0.75 / 250, 1.2)
	end
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 18)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 4
	uiStroke.Color = Color3.fromRGB(18, 18, 22)
	uiStroke.Parent = frame
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.fromRGB(98, 58, 190), Color3.fromRGB(40, 22, 84))
	uiGradient.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, -20, 0, 44)
	textLabel.Position = UDim2.fromOffset(10, 10)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.Text = "CODE REDEEMED!"
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Parent = frame
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 3
	uiStroke2.Color = Color3.fromRGB(18, 18, 22)
	uiStroke2.Parent = textLabel
	local frame2 = Instance.new("Frame")
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.new(1, -40, 0, 170)
	frame2.Position = UDim2.fromOffset(20, 64)
	frame2.Parent = frame
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 20)
	uiListLayout.Parent = frame2
	local imageLabels = {}
	for _, item in ipairs(list) do
		local v

		if item.Kind == "Spins" then
			v = {
				ShopFxAssets.PassTicket or "",
				"+" .. tostring(item.Count or 1) .. (if (item.Count or 1) == 1 then " SPIN" else " SPINS"),
				Color3.fromRGB(255, 214, 90),
				"LUCKY SPIN",
			}
		elseif item.Kind == "VoidCharge" then
			v = {
				"rbxassetid://117669271733962",
				"+" .. tostring(item.Count or 1) .. " VOID",
				Color3.fromRGB(200, 140, 255),
				"x100 LUCK SPEARS",
			}
		else
			local luck = lucks[item.Boost] or lucks.Luck
			v = { luck[1], luck[2], luck[3], math.floor((tonumber(item.Seconds) or 0) / 60) .. " MIN" }
		end
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.fromOffset(150, 170)
		frame3.BackgroundColor3 = Color3.fromRGB(30, 18, 60)
		frame3.Parent = frame2
		local uiCorner2 = Instance.new("UICorner")
		uiCorner2.CornerRadius = UDim.new(0, 14)
		uiCorner2.Parent = frame3
		local uiStroke3 = Instance.new("UIStroke")
		uiStroke3.Thickness = 3
		uiStroke3.Color = v[3]
		uiStroke3.Transparency = 0.2
		uiStroke3.Parent = frame3
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromOffset(75, 62)
		imageLabel.Size = UDim2.fromOffset(150, 150)
		imageLabel.Image = ShopFxAssets.Rays or ""
		imageLabel.ImageColor3 = v[3]
		imageLabel.ImageTransparency = 0.45
		imageLabel.Parent = frame3
		table.insert(imageLabels, imageLabel)
		local imageLabel2 = Instance.new("ImageLabel")
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel2.Position = UDim2.fromOffset(75, 62)
		imageLabel2.Size = UDim2.fromOffset(96, 96)
		imageLabel2.Image = v[1]
		imageLabel2.ZIndex = 2
		imageLabel2.Parent = frame3
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.BackgroundTransparency = 1
		textLabel2.Size = UDim2.new(1, -12, 0, 30)
		textLabel2.Position = UDim2.fromOffset(6, 112)
		textLabel2.Font = Enum.Font.FredokaOne
		textLabel2.TextScaled = true
		textLabel2.Text = v[2]
		textLabel2.TextColor3 = v[3]
		textLabel2.ZIndex = 2
		textLabel2.Parent = frame3
		local uiStroke4 = Instance.new("UIStroke")
		uiStroke4.Thickness = 2.5
		uiStroke4.Color = Color3.fromRGB(18, 18, 22)
		uiStroke4.Parent = textLabel2
		local textLabel3 = Instance.new("TextLabel")
		textLabel3.BackgroundTransparency = 1
		textLabel3.Size = UDim2.new(1, -12, 0, 22)
		textLabel3.Position = UDim2.fromOffset(6, 142)
		textLabel3.Font = Enum.Font.FredokaOne
		textLabel3.TextScaled = true
		textLabel3.Text = v[4]
		textLabel3.TextColor3 = Color3.new(1, 1, 1)
		textLabel3.ZIndex = 2
		textLabel3.Parent = frame3
		local uiStroke5 = Instance.new("UIStroke")
		uiStroke5.Thickness = 2
		uiStroke5.Color = Color3.fromRGB(18, 18, 22)
		uiStroke5.Parent = textLabel3
	end
	codeRewardPopup2.Parent = playerGui
	pcall(function() UIFeedback.Play("Popup") end)
	local scale = fit()
	uiScale.Scale = scale * 0.6
	local intro = TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = scale,
	})
	intro:Play()
	TweenService:Create(textButton, TweenInfo.new(0.2), { BackgroundTransparency = 0.55 }):Play()
	local flag = true
	codeRewardPopup2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not flag then return end
		intro:Cancel()
		scale = fit()
		uiScale.Scale = scale
	end)
	local renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function(dt)
		for _, imageLabel in ipairs(imageLabels) do
			imageLabel.Rotation += dt * 30
		end
	end)
	-- Another code or a GUI reset can destroy the popup before the timer.
	codeRewardPopup2.Destroying:Once(function()
		flag = false
		renderSteppedConnection:Disconnect()
	end)
	local function close()
		if not flag then return end
		flag = false
		TweenService:Create(uiScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = scale * 0.7,
		}):Play()
		TweenService:Create(textButton, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
		task.delay(0.2, function()
			if codeRewardPopup2.Parent then codeRewardPopup2:Destroy() end
		end)
	end
	textButton.Activated:Connect(close)
	task.delay(3.5, close)
end

return { Show = codeRewardPopup }