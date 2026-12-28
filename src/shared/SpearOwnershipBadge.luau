local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpearOwnershipConfig = require(Shared:WaitForChild("SpearOwnershipConfig"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))

local SpearOwnershipBadge = {}
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local white = Color3.new(1, 1, 1)
local colors = { Color3.fromRGB(255, 214, 96), Color3.fromRGB(255, 248, 222), Color3.fromRGB(255, 170, 50) }
local color2 = Color3.fromRGB(255, 92, 82)

local states = {}
local connection

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

local function folder(): Instance?
	return ReplicatedStorage:FindFirstChild(SpearOwnershipConfig.FolderName)
end

function SpearOwnershipBadge.Value(attributeName: string)
	local instance = folder()
	if not instance then return nil end
	local attribute = instance:GetAttribute(attributeName)
	if type(attribute) ~= "number" then return nil end
	local attribute2 = instance:GetAttribute(attributeName .. "_cap")
	if type(attribute2) == "number" then return "supply", attribute, attribute2 end
	if
		SpearOwnershipConfig.KindOf(attributeName) == "owners"
		and SpearCatalog.IsRetired(SpearCatalog.Get(attributeName))
	then
		return "retired", attribute, attribute
	end
	if SpearOwnershipConfig.KindOf(attributeName) == "owners" then
		return "owners", attribute, nil
	end
	return nil
end

local function step()
	local now = os.clock()
	for i = #states, 1, -1 do
		local state = states[i]
		if not state.root.Parent then
			table.remove(states, i)
		elseif state.root.Visible and state.root.AbsoluteSize.X > 0 then
			local gui = state.gui or state.root:FindFirstAncestorOfClass("ScreenGui")
			state.gui = gui
			if gui ~= nil and gui.Enabled then
				local remainder = now / 2.8 % 1
				state.textGrad.Offset = Vector2.new(remainder * 2 - 1, 0)
				local v = now % 4 / 0.9
				state.shine.Visible = v < 1
				if v < 1 then state.shine.Position = UDim2.fromScale(-0.3 + v * 1.6, 0.5) end
			end
		end
	end
	if #states == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

function SpearOwnershipBadge.Attach(parent, attributeName: string, options)
	local options2 = options or {}
	local height = options2.height or 30
	local root = new("Frame", {
		Name = "OwnershipBadge", AnchorPoint = options2.anchor or Vector2.new(0.5, 0), Position = options2.position
			or UDim2.fromScale(0.5, 0),
		Size = if options2.fill
			then UDim2.new(1, -(options2.inset or 16), 0, height)
			else UDim2.fromOffset(options2.width or 260, height),
		BackgroundColor3 = Color3.fromRGB(34, 20, 6), BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
		ZIndex = options2.z or 13,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, root)
	local uiStroke = new(
		"UIStroke",
		{ Thickness = 3, Color = colors[1], ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		root
	)
	local frame = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = colors[3],
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = options2.z or 13,
	}, root)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	local frame2 = new("Frame", {
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = options2.z or 13,
	}, root)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame2)
	local shine = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 26, 2, 0), Rotation = 20, BackgroundColor3 = white, BackgroundTransparency = 0.6,
		BorderSizePixel = 0, Visible = false,
		ZIndex = (options2.z or 13) + 1,
	}, root)
	local label = new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), Font = FredokaOne, Text = "",
		TextColor3 = white, TextScaled = true, ZIndex = (options2.z or 13) + 2,
	}, root)
	new("UITextSizeConstraint", { MaxTextSize = options2.textSize or 21, MinTextSize = 10 }, label)
	new("UIStroke", { Thickness = 2.5, Color = color }, label)
	local colorSequenceKeypoints = {
		ColorSequenceKeypoint.new(0, colors[1]), ColorSequenceKeypoint.new(0.35, colors[2]), ColorSequenceKeypoint.new(0.5, colors[1]),
		ColorSequenceKeypoint.new(0.85, colors[2]), ColorSequenceKeypoint.new(1, colors[1]),
	}
	local textGrad = new("UIGradient", { Color = ColorSequence.new(colorSequenceKeypoints) }, label)
	local state = { root = root, label = label, textGrad = textGrad, shine = shine }
	local function update()
		local value, v, v2 = SpearOwnershipBadge.Value(attributeName)
		if not value or not v then
			root.Visible = false
			return
		end
		root.Visible = true
		label.Text = SpearOwnershipConfig.Text(value, v, v2)
		local flag = value == "supply" and v2 ~= nil and v >= v2
		frame.Size = UDim2.fromScale(
			if value == "retired" then 1 elseif value == "supply" and v2 and v2 > 0 then math.clamp(v / v2, 0, 1) else 0,
			1
		)
		frame.BackgroundColor3 = if flag then color2 else colors[3]
		uiStroke.Color = if flag then color2 else colors[1]
		textGrad.Enabled = not flag
		label.TextColor3 = if flag then Color3.fromRGB(255, 220, 214) else white
	end
	state.update = update
	task.spawn(function()
		local v = folder() or ReplicatedStorage:WaitForChild(SpearOwnershipConfig.FolderName, 120)
		if v and root.Parent then
			v:GetAttributeChangedSignal(attributeName):Connect(update)
			v:GetAttributeChangedSignal(attributeName .. "_cap"):Connect(update)
			update()
		end
	end)
	update()
	if SpearCatalog.Get(attributeName) and SpearCatalog.Get(attributeName).Until then
		SpearCatalog.OnGuildSwap(function()
			if root.Parent then update() end
		end)
	end
	table.insert(states, state)
	connection = connection or RunService.RenderStepped:Connect(step)
	return state
end

return SpearOwnershipBadge