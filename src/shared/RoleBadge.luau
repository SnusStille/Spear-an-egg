-- Overhead Tags, UI by UIverse. Adapted for Spear an Egg!
-- Free for use in games. Do not resell or reupload the pack. Keep the UIverse credit.
-- Display only. The server assigns StilleRole through OwnerAuth.
local TweenService = game:GetService("TweenService")
local FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function textLabel(parent, text, props)
	local t = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		TextScaled = true,
		FontFace = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
	}, parent)
	for k, v in props or {} do
		t[k] = v
	end
	new("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, t)
	return t
end

-- text-only tag: emoji + gradient text with outline and a light sweep
local function plainBadge(parent, role, order)
	local holder =
		new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), LayoutOrder = order }, parent)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0.015, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	local emoji, word = role.Text:match("^(%S+)%s+(.+)$")
	if emoji then
		local icon = new(
			"TextLabel",
			{
				BackgroundTransparency = 1,
				Text = emoji,
				TextScaled = true,
				Size = UDim2.fromScale(0.13, 1),
				LayoutOrder = 1,
				ZIndex = 4,
			},
			holder
		)
		new("UIAspectRatioConstraint", { AspectRatio = 1 }, icon)
	end
	local width = math.min(0.86, 0.075 * utf8.len(word or role.Text))
	local box = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(width, 1), LayoutOrder = 2 }, holder)
	local text = textLabel(box, word or role.Text, {})
	text:FindFirstChildOfClass("UIStroke").Thickness = 2.5
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(role.Light, role.Color) }, text)
	-- shine copy on top
	local shineText = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text.Text,
		TextScaled = true,
		FontFace = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
	}, box)
	local g = new("UIGradient", {
		Rotation = 15,
		Offset = Vector2.new(-1.2, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.1),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, shineText)
	TweenService:Create(
		g,
		TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, 1.6),
		{ Offset = Vector2.new(1.2, 0) }
	):Play()
	return holder
end

local roles = {
	Owner = { Text = "👑 OWNER", Color = Color3.fromRGB(255, 170, 0), Light = Color3.fromRGB(255, 248, 170) },
	Admin = { Text = "🛡️ ADMIN", Color = Color3.fromRGB(255, 35, 35), Light = Color3.fromRGB(255, 170, 170) },
}
return function(parent, key)
	return if roles[key] then plainBadge(parent, roles[key], 1) else nil
end
