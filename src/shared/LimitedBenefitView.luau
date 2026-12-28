local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpearCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearCatalog"))

local LimitedBenefitView = {}
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 18, 22)
local color2 = Color3.fromRGB(150, 255, 90)
local color3 = Color3.fromRGB(255, 236, 190)
local color4 = Color3.fromRGB(255, 210, 90)

local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function label(frame, text, p, textColor, thickness, options)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = p,
		TextColor3 = textColor,
		TextScaled = true,
		RichText = true,
	}, frame)
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	new("UITextSizeConstraint", { MaxTextSize = p, MinTextSize = math.floor(p * 0.5) }, textLabel)
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	return textLabel
end

local function x(result: number): string
	if result == math.floor(result) then return ("×%d"):format(result) end
	if result * 10 == math.floor(result * 10) then return ("×%.1f"):format(result) end
	return ("×%.2f"):format(result)
end
LimitedBenefitView.X = x

function LimitedBenefitView.LocalOwns()
	local localPlayer = Players.LocalPlayer
	return function(childName: string)
		local ownedSpears = localPlayer and localPlayer:FindFirstChild("OwnedSpears")
		if ownedSpears and ownedSpears:FindFirstChild(childName) then return true end
		return childName == SpearCatalog.Economy.StarterSpearId
			or localPlayer and localPlayer:GetAttribute("EquippedSpearId") == childName
	end
end

function LimitedBenefitView.Build(parent, options)
	options = options or {}
	local z = options.z or 14
	local frame = new("Frame", {
		Name = "LimitedBenefit", AnchorPoint = options.anchor or Vector2.new(0.5, 1), Position = options.position
			or UDim2.fromScale(0.5, 1),
		Size = options.size or UDim2.fromOffset(320, 112), BackgroundTransparency = 1, ZIndex = z,
	}, parent)
	local textLabel = label(frame, "+20% BONUS LUCK", 34, color2, 4, {
		Name = "Headline",
		Size = UDim2.new(1, -12, 0.36, 0),
		Position = UDim2.fromOffset(6, 2),
		ZIndex = z + 1,
	})
	local textLabel2 = label(frame, "Scales with your best standard spear", 19, color3, 2.4, {
		Name = "Sub",
		Size = UDim2.new(1, -16, 0.2, 0),
		Position = UDim2.new(0, 8, 0.36, 2),
		ZIndex = z + 1,
	})

	local function subFits()
		textLabel2.Visible = textLabel2.AbsoluteSize.Y >= 9 or textLabel2.AbsoluteSize.Y == 0
	end
	textLabel2:GetPropertyChangedSignal("AbsoluteSize"):Connect(subFits)
	task.defer(subFits)
	new("Frame", {
		Name = "Rule", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.6, 0), Size = UDim2.new(0.8, 0, 0, 2), BackgroundColor3 = color4,
		BackgroundTransparency = 0.55, BorderSizePixel = 0,
		ZIndex = z + 1,
	}, frame)
	local textLabel3 = label(frame, "", 30, Color3.new(1, 1, 1), 3.4, {
		Name = "Compare",
		Size = UDim2.new(1, -12, 0.34, 0),
		Position = UDim2.new(0, 6, 0.64, 0),
		ZIndex = z + 1,
	})

	local v = { frame = frame }
	function v.Update(data)
		local train = tonumber(data.train)
		if train and train > 0 then
			textLabel.TextWrapped = false
			local uiTextSizeConstraint = textLabel:FindFirstChildOfClass("UITextSizeConstraint")
			if uiTextSizeConstraint then
				uiTextSizeConstraint.MinTextSize = 10
				uiTextSizeConstraint.MaxTextSize = 30
			end
			textLabel.Text = ('+%d%% LUCK <font color="#ffb43c">+%d%% POWER</font>'):format(
				data.pct,
				math.floor(train * 100 + 0.5)
			)
			textLabel2.Text = "Luck scales with your best spear"
		else
			textLabel.Text = ("+%d%% BONUS LUCK"):format(data.pct)
			textLabel2.Text = "Scales with your best standard spear"
		end
		textLabel3.Text = ('%s <font color="#ffd25a">→</font> <font color="#96ff5a">%s</font> Luck'):format(
			x(data.base),
			x(data.result)
		)
	end
	return v
end

return LimitedBenefitView