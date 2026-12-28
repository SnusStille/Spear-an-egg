local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpearOwnershipBadge = require(Shared:WaitForChild("SpearOwnershipBadge"))
local LimitedBenefitView = require(Shared:WaitForChild("LimitedBenefitView"))
local LimitedCard = {}
local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(18, 16, 22)
local white = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(222, 186, 110)
local _ = Color3.fromRGB(212, 218, 230)
local color3 = Color3.fromRGB(240, 232, 214)

LimitedCard.LIFT = 28
LimitedCard.NOTE = "Luck scales with your best spear"

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function line(
	bar,
	name: string,
	yOffset: number,
	yOffset2: number,
	maxTextSize: number,
	textColor: Color3,
	thickness: number
)
	local textLabel = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = "",
		TextColor3 = textColor,
		TextScaled = true,
		RichText = true,
		Position = UDim2.fromOffset(10, yOffset),
		Size = UDim2.new(1, -20, 0, yOffset2),
		ZIndex = 15,
	}, bar)
	new("UITextSizeConstraint", { MaxTextSize = maxTextSize, MinTextSize = 6 }, textLabel)
	if thickness > 0 then
		new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end
	return textLabel
end
local function commas(x: number): string
	local text = tostring(math.floor(x)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text:gsub("^,", ""))
end
local function sourceText(p): string
	local source = tostring(p.Source or "Lucky Spin")
	if source == "Hunter Guild" or source == "Story" or source == "Eclipse Collection" then
		return source .. " Reward"
	end
	return source .. " Exclusive"
end
local function ownersText(id: string)
	local value, v, v2 = SpearOwnershipBadge.Value(id)
	if not value or type(v) ~= "number" then return nil end
	if v2 then
		return commas(v) .. " / " .. commas(v2) .. " obtained"
	end
	return commas(v) .. (v == 1 and " owner worldwide" or " owners worldwide")
end

function LimitedCard.Build(data, p, guiObject)
	local flag = workspace.CurrentCamera.ViewportSize.Y < 560 or workspace:GetAttribute("PhoneCards") == true
	local function P(a, b)
		return if flag then b else a
	end
	data.card.Size, data.card.Position = UDim2.new(1, 0, 1, -LimitedCard.LIFT), UDim2.new(0.5, 0, 0.5, LimitedCard.LIFT / 2)
	for _, childName in ipairs({ "CardShadow", "CardShadowSoft" }) do
		local child = data.cell:FindFirstChild(childName)
		if child then
			child.Size -= UDim2.fromOffset(0, LimitedCard.LIFT)
			child.Position += UDim2.fromOffset(0, LimitedCard.LIFT / 2)
		end
	end

	if guiObject then guiObject.Visible = false end
	local frame = new("Frame", {
		Name = "LimitedBadge",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 53),
		Size = UDim2.fromOffset(92, 21),
		BackgroundColor3 = Color3.fromRGB(48, 30, 8),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, data.card)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame)
	new(
		"UIStroke",
		{ Thickness = 1.5, Color = Color3.fromRGB(255, 212, 104), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = "LIMITED",
		TextSize = 15,
		TextColor3 = Color3.fromRGB(255, 226, 142),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 14,
	}, frame)

	data.art.AnchorPoint, data.art.Position, data.art.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 62), UDim2.fromOffset(310, 226)

	local bar = data.bar
	bar.Size = UDim2.new(1, -28, 0, P(126, 150))
	bar.BackgroundColor3, bar.BackgroundTransparency = Color3.fromRGB(30, 24, 28), 0.36
	local uiStroke = bar:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Thickness = 2.5 end
	data.stat.Visible = false
	local textLabel = line(bar, "From", 5, P(20, 25), P(18, 24), Color3.fromRGB(255, 222, 150), 1.7)
	local textLabel2 = line(bar, "Owners", P(25, 30), P(20, 24), P(18.5, 23), Color3.fromRGB(238, 242, 250), 2)
	local textLabel3 = line(bar, "Special", P(45, 54), P(15, 18), P(13.5, 17), color3, 1.5)
	textLabel.Text = sourceText(p)
	textLabel3.Text = p.Dual and "Exclusive animations & SFX" or "Exclusive animations & VFX"
	textLabel3.TextTransparency = 0.1
	new("Frame", {
		Name = "Rule",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, P(62, 74)),
		Size = UDim2.new(1, -36, 0, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 15,
	}, bar)
	local textLabel4 = line(bar, "Bonus", P(64, 76), P(25, 30), P(22, 27), white, 2.4)
	local textLabel5 = line(bar, "Compare", P(90, 108), P(32, 38), P(29, 32), white, 2.8)

	local viewOdds = bar:FindFirstChild("ViewOdds")
	if viewOdds then viewOdds:Destroy() end
	for _, frame2 in ipairs(bar:GetChildren()) do
		if frame2:IsA("Frame") and frame2.Name == "Frame" then frame2:Destroy() end
	end
	local functions = {}
	local function who()
		local text = ownersText(p.Id)
		textLabel2.Text = text or ""
		textLabel.Position = if text then UDim2.fromOffset(10, 5) else UDim2.fromOffset(10, P(14, 17))
	end
	function functions.Update(data)
		local train = tonumber(data.train)
		textLabel4.Text = ('<font color="%s">+%d%% Luck</font>'):format("#8cff5a", data.pct)
			.. (if train and train > 0 then ('   <font color="%s">+%d%% Power</font>'):format(
				"#ffb43c",
				math.floor(train * 100 + 0.5)
			) else "")
		textLabel5.Text = ('%s <font color="#d8c08a">→</font> <font color="%s">%s</font> Luck'):format(
			LimitedBenefitView.X(data.base),
			"#8cff5a",
			LimitedBenefitView.X(data.result)
		)
		who()
	end
	local spearOwnership = ReplicatedStorage:FindFirstChild("SpearOwnership")
	if spearOwnership then spearOwnership:GetAttributeChangedSignal(p.Id):Connect(who) end
	who()
	return functions
end
return LimitedCard