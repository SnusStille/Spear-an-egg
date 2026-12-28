local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIFeedback = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback"))

local InfoTip = {}
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local v

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

function InfoTip.Close()
	if not v then return end
	local card = v.card
	v = nil
	local pop = card:FindFirstChild("Pop")
	if pop then
		TweenService:Create(pop, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.85,
		}):Play()
	end
	task.delay(0.1, function() card:Destroy() end)
end

local function show(owner, options)
	local screenGui = owner:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui then return end
	local absoluteSize = screenGui.AbsoluteSize
	local scale = math.clamp(absoluteSize.Y / 900, 0.7, 1.1)

	local card = new("Frame", {
		Name = "InfoTipCard",
		Size = UDim2.fromOffset(330, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(24, 26, 38),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ZIndex = 2000,
	}, screenGui)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
	new("UIStroke", { Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 196, 220)),
	}, card)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
	}, card)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	local uiScale = new("UIScale", { Name = "Pop", Scale = scale * 0.85 }, card)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = options.title or "", TextSize = 22, TextColor3 = Color3.fromRGB(255, 214, 90), TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 1,
		ZIndex = 2001,
	}, card)
	new("UIStroke", { Thickness = 2.2, Color = color }, textLabel)
	local success, result = pcall(options.body)
	local textLabel2 = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = if success then tostring(result) else "", RichText = true, TextWrapped = true, TextSize = 17,
		TextColor3 = Color3.fromRGB(236, 238, 250), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		ZIndex = 2001,
	}, card)
	new("UIStroke", { Thickness = 1.6, Color = color }, textLabel2)

	task.defer(function()
		if not card.Parent then return end
		local absolutePosition = owner.AbsolutePosition
		local ownerAbsoluteSize = owner.AbsoluteSize
		local v = scale * 330
		local product = card.AbsoluteSize.Y / uiScale.Scale * scale
		local xOffset = math.clamp(absolutePosition.X + ownerAbsoluteSize.X / 2 - v / 2, 8, absoluteSize.X - v - 8)
		local value = absolutePosition.Y - product - 10
		if value < 8 then value = absolutePosition.Y + ownerAbsoluteSize.Y + 10 end
		card.Position = UDim2.fromOffset(xOffset, math.clamp(value, 8, math.max(8, absoluteSize.Y - product - 8)))
		TweenService:Create(uiScale, TweenInfo.new(0.15, Enum.EasingStyle.Quint), { Scale = scale }):Play()
	end)
	v = { card = card, owner = owner }

	local enabledChangedConnection
	enabledChangedConnection = screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not screenGui.Enabled then
			enabledChangedConnection:Disconnect()
			if v and v.card == card then InfoTip.Close() end
		end
	end)

	local absolutePosition = owner.AbsolutePosition
	local absolutePositionChangedConnection = owner:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		if (owner.AbsolutePosition - absolutePosition).Magnitude > 6 and v and v.card == card then
			InfoTip.Close()
		end
	end)
	card.Destroying:Connect(function()
		if enabledChangedConnection.Connected then enabledChangedConnection:Disconnect() end
		absolutePositionChangedConnection:Disconnect()
	end)
end

function InfoTip.Attach(parent, options)
	local size = options.size or 26
	local textButton = new("TextButton", {
		Name = "InfoTip", AnchorPoint = options.anchor or Vector2.new(0, 0.5), Position = options.position
			or UDim2.new(),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255), Text = "", AutoButtonColor = false, ZIndex = options.z or 10,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, textButton)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(120, 200, 255), Color3.fromRGB(36, 108, 226)) },
		textButton
	)
	new("UIStroke", { Thickness = 2.4, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textButton)
	new("UIStroke", { Thickness = 1.6, Color = color }, new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = "i", TextScaled = true, TextColor3 = Color3.fromRGB(255, 255, 255), Size = UDim2.fromScale(1, 0.86),
		Position = UDim2.fromScale(0, 0.04), ZIndex = (options.z or 10) + 1,
	}, textButton))
	local uiScale = new("UIScale", {}, textButton)
	textButton.MouseEnter:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.1), { Scale = 1.12 }):Play()
	end)
	textButton.MouseLeave:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.1), { Scale = 1 }):Play()
	end)
	textButton.Activated:Connect(function()
		local v2 = v and v.owner == textButton
		InfoTip.Close()
		if not v2 then
			pcall(UIFeedback.Play, "Click")
			show(textButton, options)
		end
	end)
	textButton.AncestryChanged:Connect(function()
		if v and v.owner == textButton and not textButton:IsDescendantOf(game) then
			InfoTip.Close()
		end
	end)
	return textButton
end

UserInputService.InputBegan:Connect(function(input)
	if not v then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local owner = v.owner
	local position = input.Position
	local absolutePosition, absoluteSize = owner.AbsolutePosition, owner.AbsoluteSize
	if
		position.X >= absolutePosition.X
		and position.X <= absolutePosition.X + absoluteSize.X
		and position.Y >= absolutePosition.Y
		and position.Y <= absolutePosition.Y + absoluteSize.Y
	then
		return
	end
	local card = v.card
	task.defer(function()
		if v and v.card == card then InfoTip.Close() end
	end)
end)

return InfoTip