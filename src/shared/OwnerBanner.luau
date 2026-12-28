local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OwnerBanner = {}
local font = Font.new("rbxasset://fonts/families/FredokaOne.json")
local color = Color3.fromRGB(18, 8, 12)
local success, result = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback", 10))
end)

local currentOwnerBanner
local frame, uiScale
local list = {}

local function label(parent, text: string, textSize: number, textColor: Color3, layoutOrder: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = font
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.RichText = true
	textLabel.AutomaticSize = Enum.AutomaticSize.XY
	textLabel.Size = UDim2.new()
	textLabel.LayoutOrder = layoutOrder
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = math.max(2, textSize / 12)
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end
local function maroon(parent, maroon2: string, size: number, layoutOrder: number)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.Size = UDim2.new()
	frame.LayoutOrder = layoutOrder
	frame.Parent = parent
	local textLabel = label(frame, maroon2, size, Color3.new(1, 1, 1), 0)
	textLabel.RichText = false
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 18, 44)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(222, 52, 88)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 18, 44)),
	})
	uiGradient.Parent = textLabel
	local textLabel2 = label(frame, maroon2, size, Color3.fromRGB(255, 196, 210), 1)
	textLabel2.RichText = false
	textLabel2:FindFirstChildOfClass("UIStroke").Transparency = 1
	textLabel2.ZIndex = 2
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Rotation = 18
	uiGradient2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, 0.15),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	uiGradient2.Offset = Vector2.new(-1, 0)
	uiGradient2.Parent = textLabel2
	table.insert(list, { fill = uiGradient, sheen = uiGradient2 })
end

local function fitScale(): number
	local currentCamera = workspace.CurrentCamera
	return math.clamp((if currentCamera then currentCamera.ViewportSize.Y else 800) / 900, 0.55, 1.1)
end
local lastTime = os.clock()
local function ensure()
	if currentOwnerBanner and currentOwnerBanner.Parent then return end
	local ownerBanner = Instance.new("ScreenGui")
	ownerBanner.Name = "OwnerBanner"
	ownerBanner.ResetOnSpawn = false
	ownerBanner.IgnoreGuiInset = true
	ownerBanner.DisplayOrder = 60
	ownerBanner.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	currentOwnerBanner = ownerBanner
	frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.fromScale(0.5, 0.1)
	frame.Size = UDim2.new()
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.BackgroundTransparency = 1
	frame.Visible = false
	frame.Parent = ownerBanner
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 6)
	uiListLayout.Parent = frame
	uiScale = Instance.new("UIScale")
	uiScale.Parent = frame
	RunService.RenderStepped:Connect(function()
		if not frame.Visible then return end
		local elapsed = os.clock() - lastTime
		for _, item in list do
			item.fill.Offset = Vector2.new(math.sin(elapsed * 0.9) * 0.35, 0)
			local v = elapsed % 2.6 / 1.6
			item.sheen.Offset = Vector2.new(if v <= 1 then -1 + 2 * v else 1, 0)
		end
	end)
end
local function setAlpha(alpha: number)
	for _, descendant in frame:GetDescendants() do
		if descendant:IsA("TextLabel") then
			descendant.TextTransparency = alpha
		elseif descendant:IsA("UIStroke") and descendant.Parent and descendant.Parent.ZIndex ~= 2 then
			descendant.Transparency = alpha
		end
	end
end

local list2 = {}
local debounce = false
local function pump()
	if debounce then return end
	debounce = true
	while #list2 > 0 do
		local v = table.remove(list2, 1)
		ensure()
		for _, guiObject in frame:GetChildren() do
			if guiObject:IsA("GuiObject") then guiObject:Destroy() end
		end
		table.clear(list)
		if v.plain or v.maroon then
			local frame2 = Instance.new("Frame")
			frame2.BackgroundTransparency = 1
			frame2.AutomaticSize = Enum.AutomaticSize.XY
			frame2.Size = UDim2.new()
			frame2.LayoutOrder = 1
			frame2.Parent = frame
			local uiListLayout = Instance.new("UIListLayout")
			uiListLayout.FillDirection = Enum.FillDirection.Horizontal
			uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			uiListLayout.Padding = UDim.new(0, 10)
			uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			uiListLayout.Parent = frame2
			if v.plain then
				label(frame2, v.plain, v.size or 42, Color3.fromRGB(255, 250, 240), 1).RichText = false
			end
			if v.maroon then maroon(frame2, v.maroon, v.size or 42, 2) end

			if v.verified == true then
				local verified = Instance.new("TextLabel")
				verified.Name = "Verified"
				verified.BackgroundTransparency = 1
				verified.FontFace = font
				verified.Text = utf8.char(57344)
				verified.TextSize = math.floor((v.size or 42) * 0.9)
				verified.TextColor3 = Color3.new(1, 1, 1)
				verified.RichText = false
				verified.AutomaticSize = Enum.AutomaticSize.XY
				verified.Size = UDim2.new()
				verified.LayoutOrder = 3
				verified.Parent = frame2
			end
		end
		if v.sub and v.sub ~= "" then
			local textLabel = label(frame, v.sub, v.subSize or 26, Color3.new(1, 1, 1), 2)
			textLabel.TextWrapped = true
			textLabel.AutomaticSize = Enum.AutomaticSize.XY
			local uiSizeConstraint = Instance.new("UISizeConstraint")
			uiSizeConstraint.MaxSize = Vector2.new(900, math.huge)
			uiSizeConstraint.Parent = textLabel
		end
		lastTime = os.clock()
		if v.sound and success and result then pcall(function() result.Play(v.sound) end) end
		local scale = fitScale()
		setAlpha(1)
		frame.Visible = true
		uiScale.Scale = scale * 0.85
		TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = scale }):Play()
		for i = 1, 10 do
			setAlpha(1 - i / 10)
			task.wait(0.025)
		end
		task.wait(v.life or 7)
		for i = 1, 12 do
			setAlpha(i / 12)
			task.wait(0.03)
		end
		frame.Visible = false
		task.wait(0.3)
	end
	debounce = false
end

function OwnerBanner.Show(p)
	table.insert(list2, p)
	task.spawn(pump)
end
function OwnerBanner.Escape(text: string): string
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end
return OwnerBanner