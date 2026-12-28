local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local SkipButton = {}

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(14, 14, 20)

function SkipButton.Text(): string
	local lastInputType = UserInputService:GetLastInputType()
	local success, result = pcall(function() return require(script.Parent:WaitForChild("PadKit")) end)
	if success and result.On() then
		return ("PRESS %s TO SKIP"):format(result.Name(Enum.KeyCode.ButtonA))
	end
	if
		lastInputType == Enum.UserInputType.Touch
		or UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	then
		return "TAP ANYWHERE TO SKIP"
	end
	return "CLICK ANYWHERE TO SKIP"
end

local function bottomInset()
	local success, _, v = pcall(function() return GuiService:GetGuiInset() end)

	local y = 0
	if success and typeof(v) == "Vector2" then y = math.max(0, v.Y) end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		y = math.max(y, 18)
	end
	return y
end

function SkipButton.Style(parent, value: number?)
	local clamped = math.clamp(value or 1, 0.6, 1.4)
	local xOffset = math.max(300, math.floor(clamped * 360))
	local yOffset = math.max(44, math.floor(clamped * 50))
	parent.AnchorPoint = Vector2.new(0, 0)
	parent.Position = UDim2.fromScale(0, 0)
	parent.Size = UDim2.fromScale(1, 1)
	parent.BackgroundTransparency = 1
	parent.AutoButtonColor = false
	parent.Text = ""
	parent.ZIndex = 2
	parent.Selectable = false
	pcall(function() require(script.Parent:WaitForChild("PadKit")).AutoSelect(parent, "Skip") end)
	parent:SetAttribute("NoUIFeedback", true)
	parent:SetAttribute("HoverSound", false)
	for _, child in ipairs(parent:GetChildren()) do
		if
			child:IsA("UICorner")
			or child:IsA("UIStroke")
			or child.Name == "Label"
			or child.Name == "Pill"
			or child.Name == "UIFeedbackScale"
			or child.Name == "PressShade"
		then
			child:Destroy()
		end
	end
	local pill = Instance.new("Frame")
	pill.Name = "Pill"
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, -(math.floor(clamped * 26) + bottomInset()))
	pill.Size = UDim2.fromOffset(xOffset, yOffset)
	pill.BackgroundColor3 = color
	pill.BackgroundTransparency = 0.32
	pill.Active = false
	pill.ZIndex = 45
	pill.Parent = parent
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
	label.TextColor3 = white
	label.TextSize = math.max(20, math.floor(clamped * 24))
	label.Text = SkipButton.Text()
	label.ZIndex = 46
	label.Active = false
	label.Parent = pill
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 2
	uiStroke.Transparency = 0.2
	uiStroke.Parent = label
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = pill
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke2.Color = white
	uiStroke2.Transparency = 0.55
	uiStroke2.Thickness = 2
	uiStroke2.Parent = pill

	local lastInputTypeChangedConnection
	lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function()
		if not parent.Parent then
			if lastInputTypeChangedConnection then lastInputTypeChangedConnection:Disconnect() end
			return
		end
		label.Text = SkipButton.Text()
	end)
	parent.Destroying:Connect(function()
		if lastInputTypeChangedConnection then lastInputTypeChangedConnection:Disconnect() end
	end)
	return parent
end

return SkipButton