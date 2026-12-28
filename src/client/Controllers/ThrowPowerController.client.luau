local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local ThrowTargeting = require(Shared:WaitForChild("ThrowTargeting"))
local PowerCap = require(Shared:WaitForChild("PowerCap"))
local SetSetting = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SetSetting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local new, INK, WHITE = UIKit.new, UIKit.INK, UIKit.WHITE
local fromRGB = Color3.fromRGB
local Abbreviate = NumberFormat.Abbreviate

local function realPower(): number
	return math.max(
		0,
		tonumber(LocalPlayer:GetAttribute("Power")) or 0,
		tonumber(LocalPlayer:GetAttribute("ReachFloor")) or 0
	)
end
local function targetAttr(): number
	return math.max(0, math.floor(tonumber(LocalPlayer:GetAttribute("ThrowTarget")) or 0))
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function readable(accent: Color3)
	local function lum(color: Color3)
		return 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
	end
	local currentAccent = accent
	for _ = 1, 10 do
		if lum(currentAccent) >= 0.55 then
			break
		end
		currentAccent = currentAccent:Lerp(WHITE, 0.12)
	end
	return currentAccent
end
local function zoneColor(key: number)
	local zone = ZoneConfig.Zones[key]
	return readable(zone and typeof(zone.Accent) == "Color3" and zone.Accent or fromRGB(255, 220, 120))
end
local function zoneName(key: number)
	local zone = ZoneConfig.Zones[key]
	return zone and string.upper(zone.Id) or "?"
end

local CurrencyHUD = PlayerGui:WaitForChild("CurrencyHUD")
local PowerChip = CurrencyHUD:WaitForChild("Root"):WaitForChild("PowerChip")
local value = PowerChip:WaitForChild("Value")
local button = UIKit.Button(PowerChip, {
	name = "ThrowPowerGear",
	size = UDim2.fromOffset(52, 50),
	anchor = Vector2.new(0, 0.5),
	colors = { fromRGB(120, 196, 255), fromRGB(40, 110, 220) },
	z = 6,
	edge = 3,
	tile = 14,
})

local object = new("ImageLabel", {
	Name = "Gear", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.74, 0.74), BackgroundTransparency = 1,
	Image = HudAssets.Icons.SettingsGear, ScaleType = Enum.ScaleType.Fit, ZIndex = 10,
}, button.face)
local function placeGear()
	local offset = PowerChip.Size.X.Offset
	local v = if offset > 0 and PowerChip.AbsoluteSize.X > 0 then PowerChip.AbsoluteSize.X / offset else 1
	local ratio = (value.AbsolutePosition.X - PowerChip.AbsolutePosition.X + value.TextBounds.X) / v
	local ratio2 = (value.AbsolutePosition.Y - PowerChip.AbsolutePosition.Y + value.AbsoluteSize.Y / 2) / v
	button.holder.Position = UDim2.fromOffset(math.floor(ratio + 14), math.floor(ratio2 - 2))
end
value:GetPropertyChangedSignal("TextBounds"):Connect(placeGear)
PowerChip:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeGear)
task.defer(placeGear)

local gui = new("ScreenGui", {
	Name = "ThrowPowerGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	DisplayOrder = 9,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local guiObject = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0, 1),
	Size = UDim2.fromOffset(466, 196),
	BackgroundTransparency = 1,
}, gui)
local object2 = new("UIScale", { Name = "Fit" }, guiObject)

local object3 = new("CanvasGroup", {
	Name = "Root",
	Position = UDim2.fromOffset(-18, -12),
	Size = UDim2.new(1, 30, 1, 24),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, guiObject)
local object4 = new("UIScale", { Name = "Pop" }, object3)

local object5 = new("Frame", {
	Name = "Shadow",
	Position = UDim2.fromOffset(20, 18),
	Size = UDim2.fromOffset(466, 178),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 1,
}, object3)
new("UICorner", { CornerRadius = UDim.new(0, 20) }, object5)
local object6 = new("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(18, 12),
	Size = UDim2.fromOffset(466, 178),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 2,
}, object3)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, object6)
UIKit.grad(object6, fromRGB(40, 42, 58), fromRGB(18, 19, 28))
UIKit.studs(object6, 20, 0.9, 2)

local object7 = new("Frame", {
	Name = "Stripes",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 2,
	ClipsDescendants = true,
}, object6)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, object7)
local numberSequenceKeypoints = { NumberSequenceKeypoint.new(0, 1) }
for i = 0, 3 do
	local time = i / 4 + 0.08
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1))
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time + 0.002, 0.955))
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time + 0.12, 0.955))
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time + 0.122, 1))
end
table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1))
new("UIGradient", { Rotation = -35, Transparency = NumberSequence.new(numberSequenceKeypoints) }, object7)

UIKit.ink(object6, 4)
new("Frame", {
	Name = "TopLight",
	Position = UDim2.fromOffset(16, 4),
	Size = UDim2.new(1, -32, 0, 2),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.75,
	BorderSizePixel = 0,
	ZIndex = 3,
}, object6)

local object8 = new("Frame", {
	Name = "Tail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(60, 176), Size = UDim2.fromOffset(24, 24), Rotation = 45,
	BackgroundColor3 = fromRGB(18, 19, 28), BorderSizePixel = 0, ZIndex = 1,
}, object3)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, object8)
UIKit.ink(object8, 4)
local guiObject2 = new(
	"Frame",
	{
		Name = "TailCover",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(60, 175),
		Size = UDim2.fromOffset(42, 10),
		BackgroundColor3 = fromRGB(18, 19, 28),
		BorderSizePixel = 0,
		ZIndex = 3,
	},
	object3
)

new("ImageLabel", {
	Name = "PowerIcon",
	Position = UDim2.fromOffset(14, 10),
	Size = UDim2.fromOffset(44, 44),
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Power,
	ScaleType = Enum.ScaleType.Fit,
	Rotation = -8,
	ZIndex = 5,
}, object6)
local object9 = new("Frame", {
	Name = "Head",
	Position = UDim2.fromOffset(64, 10),
	Size = UDim2.new(1, -128, 0, 44),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, object6)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, object9)
UIKit.Label(object9, "THROW POWER", 24, {
	Name = "Title",
	Size = UDim2.fromOffset(0, 38),
	AutomaticSize = Enum.AutomaticSize.X,
	LayoutOrder = 1,
	ZIndex = 6,
})
local guiObject3 = UIKit.Label(object9, "0", 26, {
	Name = "Value",
	Size = UDim2.fromOffset(0, 38),
	AutomaticSize = Enum.AutomaticSize.X,
	TextColor3 = fromRGB(110, 208, 255),
	LayoutOrder = 2,
	ZIndex = 6,
})
local guiObject4 = UIKit.Label(object9, "MAX", 22, {
	Name = "Max",
	Size = UDim2.fromOffset(0, 38),
	AutomaticSize = Enum.AutomaticSize.X,
	TextColor3 = fromRGB(150, 255, 80),
	LayoutOrder = 3,
	ZIndex = 6,
})
local result = UIKit.Close(object6, { px = 46, anchor = Vector2.new(1, 0), position = UDim2.new(1, -12, 0, 10), z = 8 })

local guiObject5 = new("Frame", {
	Name = "Track",
	Position = UDim2.fromOffset(26, 74),
	Size = UDim2.fromOffset(414, 24),
	BackgroundColor3 = fromRGB(10, 12, 20),
	BorderSizePixel = 0,
	ZIndex = 4,
}, object6)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, guiObject5)
UIKit.ink(guiObject5, 3)

local object10 = new("Frame", {
	Name = "Inset",
	Size = UDim2.new(1, 0, 0.5, 0),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 4,
}, guiObject5)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object10)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.5, 1) }, object10)

local guiObject6 = new("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 5,
}, guiObject5)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, guiObject6)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromRGB(130, 214, 255)),
		ColorSequenceKeypoint.new(0.5, fromRGB(60, 156, 255)),
		ColorSequenceKeypoint.new(1, fromRGB(26, 98, 222)),
	}),
}, guiObject6)

local object11 = new("Frame", {
	Name = "Gloss",
	Position = UDim2.fromOffset(6, 3),
	Size = UDim2.new(1, -12, 0.36, 0),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 6,
}, guiObject6)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object11)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 0.9) }, object11)

local object12 = new(
	"Frame",
	{ Name = "Markers", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7 },
	guiObject5
)
local instance = new("Frame", {
	Name = "StopLabels",
	Position = UDim2.fromOffset(26, 105),
	Size = UDim2.fromOffset(414, 18),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, object6)
local object13 = new("Frame", {
	Name = "Knob",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(1, 0.5),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 9,
}, guiObject5)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object13)
new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 255, 255), fromRGB(206, 214, 232)) },
	object13
)
UIKit.ink(object13, 3.5)
local object14 = new("Frame", {
	Name = "Shadow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 4),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 8,
}, object13)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object14)
local object15 = new("Frame", {
	Name = "Dot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.42, 0.42),
	BackgroundColor3 = WHITE,
	BorderSizePixel = 0,
	ZIndex = 10,
}, object13)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object15)
local object16 = new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(fromRGB(90, 186, 255), fromRGB(26, 104, 226)) },
	object15
)
local object17 = new("UIScale", {}, object13)
local instance2 = new(
	"TextButton",
	{
		Name = "Hit",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0, 92),
		Size = UDim2.fromOffset(458, 66),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 12,
	},
	object6
)
instance2:SetAttribute("NoUIFeedback", true)
local guiObject7 = UIKit.Label(object6, "", 20, {
	Name = "LandsIn",
	Position = UDim2.fromOffset(20, 134),
	Size = UDim2.new(1, -40, 0, 30),
	TextXAlignment = Enum.TextXAlignment.Left,
	RichText = true,
	ZIndex = 5,
})

local stops = {}
local stop = 0
local currentXScale = 1
local function tOfIndex(x: number)
	return if #stops <= 1 then 1 else (x - 1) / (#stops - 1)
end
local function indexOf(stop: number)
	for i, stop2 in ipairs(stops) do
		if stop2 == stop then return i end
	end
	return #stops
end
local function nearestIndex(x: number): number
	if #stops <= 1 then return 1 end
	return math.clamp(math.floor(x * (#stops - 1) + 0.5) + 1, 1, #stops)
end
local function rebuildStops()
	table.clear(stops)
	local count = ThrowTargeting.ReachOrder(realPower())
	for i = 1, count do
		table.insert(stops, i)
	end
	table.insert(stops, 0)
	object12:ClearAllChildren()
	instance:ClearAllChildren()
	local _ = if #stops > 1 then 414 / (#stops - 1) else 414

	for i, stop in ipairs(stops) do
		local xScale = tOfIndex(i)
		if stop > 0 then
			local object = new("Frame", {
				Name = zoneName(stop),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(xScale, 0.5),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = zoneColor(stop),
				BorderSizePixel = 0,
				ZIndex = 7,
			}, object12)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, object)
			new("UIStroke", { Thickness = 2, Color = INK, Transparency = 0.1 }, object)
		end

		local v = stop == 0 and "MAX" or zoneName(stop)

		local xOffset = math.clamp(xScale * 414, 37, 377)
		local instance3 = UIKit.Label(instance, v, 15, {
			Name = "L" .. i, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(xOffset, 0),
			Size = UDim2.fromOffset(110, 18), TextScaled = true, TextColor3 = fromRGB(176, 184, 204), Visible = false, ZIndex = 5,
		})
		instance3:SetAttribute("Stop", stop)
		new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, instance3)
	end
end
local function setKnob(xScale: number, knob: boolean)
	currentXScale = xScale
	if knob and not reducedMotion() then
		UIKit.tween(object13, 0.14, { Position = UDim2.fromScale(xScale, 0.5) }, Enum.EasingStyle.Quad)
		UIKit.tween(guiObject6, 0.14, { Size = UDim2.new(xScale, 0, 1, 0) }, Enum.EasingStyle.Quad)
	else
		object13.Position = UDim2.fromScale(xScale, 0.5)
		guiObject6.Size = UDim2.new(xScale, 0, 1, 0)
	end
	guiObject6.Visible = xScale > 0.005 or #stops <= 1
end
local lastStop
local function showLabels(p: number)
	local v = if lastStop ~= nil then lastStop else p
	for _, label in ipairs(instance:GetChildren()) do
		if label:IsA("TextLabel") then
			local stop = label:GetAttribute("Stop")
			label.Visible = stop == v
			label.TextColor3 = if stop == 0 then fromRGB(150, 255, 80) else zoneColor(stop)
		end
	end
end
local function paint(stop: number)
	guiObject3.Text = Abbreviate(ThrowTargeting.TargetPower(realPower(), stop))

	guiObject3.TextColor3 = if stop ~= 0 then fromRGB(255, 92, 92) else fromRGB(110, 208, 255)
	showLabels(stop)
	local preview = ThrowTargeting.Preview(realPower(), stop, LocalPlayer:GetAttribute("ThrowWorld"))

	if preview.mode == "world" then
		guiObject4.Text = "TARGET"
		guiObject4.TextColor3 = fromRGB(255, 204, 86)
		guiObject7.Text = ('Lands in: <font color="#%s">%s</font>  <font color="%s" size="15">any timing</font>'):format(
			zoneColor(preview.guaranteed):ToHex(),
			zoneName(preview.guaranteed),
			"#9ea8c0"
		)
		object16.Color = ColorSequence.new(
			zoneColor(preview.guaranteed),
			zoneColor(preview.guaranteed):Lerp(fromRGB(0, 0, 0), 0.25)
		)
	else
		local isCapped = PowerCap.IsCapped(realPower())
		guiObject4.Text = isCapped and "MAX POWER" or "MAX"
		guiObject4.TextColor3 = if isCapped then fromRGB(255, 214, 96) else fromRGB(150, 255, 80)
		if preview.guaranteed == preview.potential then
			guiObject7.Text = ('Lands in: <font color="#%s">%s</font>'):format(
				zoneColor(preview.guaranteed):ToHex(),
				zoneName(preview.guaranteed)
			)
		else
			guiObject7.Text = ('Lands in: <font color="#%s">%s</font>  <font color="%s" size="15">PERFECT:</font> <font color="#%s">%s</font>'):format(
				zoneColor(preview.guaranteed):ToHex(),
				zoneName(preview.guaranteed),
				"#9ea8c0",
				zoneColor(preview.potential):ToHex(),
				zoneName(preview.potential)
			)
		end
		object16.Color = ColorSequence.new(fromRGB(90, 186, 255), fromRGB(26, 104, 226))
	end
end
local function syncFromServer()
	rebuildStops()
	local stop2 = targetAttr()
	stop = if stop2 > 0 and table.find(stops, stop2) then stop2 else 0
	setKnob(tOfIndex(indexOf(stop)))
	paint(stop)
end

local flag = false
local lastStop2
local function send()
	if stop == lastStop2 then return end
	lastStop2 = stop
	LocalPlayer:SetAttribute("ThrowTarget", stop)
	SetSetting:FireServer("ThrowTarget", stop)
end
instance2.MouseMoved:Connect(function(x)
	if flag or #stops <= 1 then return end
	local x2 = guiObject5.AbsolutePosition.X
	local clamped = math.clamp((x - x2) / math.max(1, guiObject5.AbsoluteSize.X), 0, 1)
	local stop2 = stops[nearestIndex(clamped)]
	if stop2 ~= lastStop then
		lastStop = stop2
		showLabels(stop)
	end
end)
instance2.MouseLeave:Connect(function()
	lastStop = nil
	showLabels(stop)
end)
local function trackT(x: number): number
	local x2 = guiObject5.AbsolutePosition.X
	local x3 = math.max(1, guiObject5.AbsoluteSize.X)
	return math.clamp((x - x2) / x3, 0, 1)
end
local function dragTo(x: number)
	local xScale = trackT(x)
	setKnob(xScale)
	local stop2 = stops[nearestIndex(xScale)]
	if stop2 ~= stop then
		stop = stop2
		paint(stop)
		UIFeedback.Play("Hover")
	end
end
instance2.InputBegan:Connect(function(input)
	if #stops <= 1 then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		flag = true
		UIKit.tween(object17, 0.1, { Scale = 1.12 })
		dragTo(input.Position.X)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if
		flag
		and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		)
	then
		dragTo(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if
		flag
		and (
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		)
	then
		flag = false
		UIKit.tween(object17, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
		setKnob(tOfIndex(indexOf(stop)), true)
		if input.UserInputType == Enum.UserInputType.Touch then
			lastStop = nil
			showLabels(stop)
		end
		UIFeedback.Play("Click")
		send()
	end
end)

local PadKit = require(Shared:WaitForChild("PadKit"))
PadKit.Step(instance2, function(x: number)
	if #stops <= 1 then return end
	local clamped = math.clamp(indexOf(stop) + x, 1, #stops)
	if stops[clamped] == stop then return end
	stop = stops[clamped]
	paint(stop)
	setKnob(tOfIndex(clamped), true)
	showLabels(stop)
	UIFeedback.Play("Click")
	send()
end)

local open2 = false
local count = 0
local function scaleNow(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.clamp(math.min(viewportSize.Y / 1000, viewportSize.X * 0.9 / 466), if v then 0.7 else 0.56, 1.05)
end
local function rightEdgeOfText(label)
	if label and label:IsA("TextLabel") then
		return label.AbsolutePosition.X + math.min(label.AbsoluteSize.X, label.TextBounds.X)
	end
	return 0
end
local function place()
	local scale = scaleNow()
	object2.Scale = scale
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local absolutePosition = button.holder.AbsolutePosition
	local absoluteSize = button.holder.AbsoluteSize
	local x = absolutePosition.X + absoluteSize.X / 2

	local y = absolutePosition.Y - 3
	local difference = y - scale * 14

	local moneyChip = CurrencyHUD.Root:FindFirstChild("MoneyChip")
	local min = math.max(8, rightEdgeOfText(moneyChip and moneyChip:FindFirstChild("Value")) + 10)
	local clamped = math.clamp(x - scale * 46, min, math.max(min, viewportSize.X - scale * 466 - 8))
	local y2 = absolutePosition.Y + absoluteSize.Y / 2
	if x >= clamped + scale * 28 then
		local max = math.max(scale * 196 + 8, difference + scale * 18)
		guiObject.Position = UDim2.fromOffset(math.floor(clamped), math.floor(max))
		local clamped2 = math.clamp((x - clamped) / scale, 28, 438)
		object8.Rotation = 45
		object8.Position = UDim2.fromOffset(clamped2 + 18, 188)

		guiObject2.AnchorPoint = Vector2.new(0.5, 0.5)
		guiObject2.Size = UDim2.fromOffset(26, 9)
		guiObject2.Position = UDim2.fromOffset(clamped2 + 18, 190)
	else
		local sum = y2 + scale * 30
		local clamped2 = math.clamp(sum + scale * 18, scale * 196 + 8, viewportSize.Y - 4)
		clamped = math.max(clamped, absolutePosition.X + absoluteSize.X + scale * 20)
		guiObject.Position = UDim2.fromOffset(math.floor(clamped), math.floor(clamped2))
		object8.Rotation = 45
		object8.Position = UDim2.fromOffset(20, 160)
		guiObject2.AnchorPoint = Vector2.new(0.5, 0.5)
		guiObject2.Size = UDim2.fromOffset(9, 26)
		guiObject2.Position = UDim2.fromOffset(18, 160)
	end
end
local function open()
	if open2 or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	open2 = true
	MenuMotion.Opened("ThrowPower")
	count += 1
	syncFromServer()
	place()
	gui.Enabled = true
	UIFeedback.Open()
	MenuMotion.PlayOpen(object4, object3)
end
local function close()
	if not open2 then return end
	open2 = false
	flag = false
	UIFeedback.Close()
	count += 1
	local thisCount = count
	MenuMotion.Closed("ThrowPower")
	MenuMotion.PlayClose(object4, object3, function()
		if count == thisCount and not open2 then gui.Enabled = false end
	end)
end
result.hit.Activated:Connect(close)

MenuMotion.Register("ThrowPower", { gui = gui, close = function() close() end, dismissible = false })
button.hit.Activated:Connect(function()
	if open2 then
		close()
	else
		open()
	end
	if not reducedMotion() then
		object.Rotation = 0
		UIKit.tween(object, 0.4, { Rotation = 90 }, Enum.EasingStyle.Back)
	end
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then close() end
end)

LocalPlayer:GetAttributeChangedSignal("Power"):Connect(function()
	if open2 and not flag then syncFromServer() end
end)
LocalPlayer:GetAttributeChangedSignal("ThrowTarget"):Connect(function()
	if open2 and not flag then syncFromServer() end
end)
LocalPlayer:GetAttributeChangedSignal("ThrowWorld"):Connect(function()
	if open2 then paint(stop) end
end)
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	if open2 then place() end
end)

local object18 = new("BindableFunction", { Name = "ThrowPowerApi" }, script)
function object18.OnInvoke(kind: string, stop2)
	if kind == "Open" then
		open()
	elseif kind == "Close" then
		close()
	elseif kind == "Toggle" then
		if open2 then
			close()
		else
			open()
		end
	elseif kind == "Select" then
		if open2 and table.find(stops, stop2) then
			stop = stop2
			setKnob(tOfIndex(indexOf(stop)), true)
			paint(stop)
			send()
		end
	elseif kind == "State" then
		return {
			open = open2, stops = table.clone(stops), sel = stop, lands = guiObject7.Text, mode = guiObject4.Text, x = guiObject.AbsolutePosition.X,
			y = guiObject.AbsolutePosition.Y,
			w = guiObject.AbsoluteSize.X, h = guiObject.AbsoluteSize.Y, scale = object2.Scale,
		}
	end
	return open2
end