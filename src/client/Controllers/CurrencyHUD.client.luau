local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local new = HudStyle.new
local LocalPlayer = Players.LocalPlayer
local Rects, Images = HudAssets.Rects, HudAssets.Images

local guiObject = new("ScreenGui", {
	Name = "CurrencyHUD",
	ResetOnSpawn = false,
	DisplayOrder = 2,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local guiObject2 = new("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 12, 1, -8),
	Size = UDim2.fromOffset(600, 300),
	BackgroundTransparency = 1,
}, guiObject)
local object = new("UIScale", {}, guiObject2)

local guiObject3 = new("Frame", {
	Name = "RightRoot",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -8),
	Size = UDim2.fromOffset(300, 110),
	BackgroundTransparency = 1,
}, guiObject)
local object2 = new("UIScale", {}, guiObject3)

local TouchLayout = require(Shared:WaitForChild("TouchLayout"))
local function fit()
	local scaled = HudAssets.Scale(guiObject.AbsoluteSize.Y)
	local isTouch = TouchLayout.IsTouch()
	object.Scale = scaled * 0.72 * (isTouch and 1.15 or 1)
	guiObject2.Position = UDim2.new(0, 12, 1, if isTouch then -14 else -8)
	object2.Scale = scaled * 1.06
end
guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local function at(list, panel): (UDim2, UDim2)
	local item, item2 = 0, 510
	if panel then
		item = panel[1]
		item2 = panel[2]
	end
	return UDim2.fromOffset(list[1] - item, list[2] - item2), UDim2.fromOffset(list[3], list[4])
end

local function panel(name: string, panel2, image: string, list, ramp, p: number)
	local instance = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(panel2[1] - 0 + panel2[3] / 2, panel2[2] - 510 + panel2[4] / 2),
		Size = UDim2.fromOffset(panel2[3], panel2[4]),
		BackgroundTransparency = 1,
	}, guiObject2)
	local object = new("UIScale", {}, instance)
	new("ImageLabel", {
		Name = "Art",
		Image = image,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Stretch,
	}, instance)
	local position, sizeU = at(list, panel2)
	local text = HudStyle.Text(instance, {
		size = p,
		ramp = ramp,
		strokeT = 3.4,
		shadow = 3,
		align = Enum.TextXAlignment.Left,
		position = position,
		sizeU = sizeU,
		name = "Value",
		z = 3,
	})
	text.TextScaled = true
	new("UITextSizeConstraint", { MaxTextSize = p, MinTextSize = 10 }, text)
	local valueShadow = instance:FindFirstChild("ValueShadow")
	if valueShadow then
		valueShadow.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = p, MinTextSize = 10 }, valueShadow)
	end
	return instance, text, object
end

local entry, entry2 = Rects.LevelBadge[1], Rects.LevelBadge[2]
new("Frame", {
	Name = "LevelSlot",
	Position = UDim2.fromOffset(entry - 0, entry2 - 510),
	Size = UDim2.fromOffset(Rects.XPFrame[1] + Rects.XPFrame[3] - entry, Rects.LevelBadge[4]),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, guiObject2)

local _ = { x = 112, y = 116, s = 176 }
local color = Color3.fromRGB(28, 34, 48)
local object3 = new("Frame", {
	Name = "LuckChip",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(249, 57),
	Size = UDim2.fromOffset(66, 66),
	BackgroundTransparency = 1,
}, guiObject3)
local object4 = new("UIScale", {}, object3)
local guiObject4 = new("Frame", {
	Name = "Outline",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 6, 1, 6),
	BackgroundColor3 = Color3.fromRGB(14, 14, 20),
	BorderSizePixel = 0,
}, object3)
HudStyle.corner(guiObject4)
local guiObject5 = new("Frame", {
	Name = "Disc",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 2,
}, object3)
HudStyle.corner(guiObject5)
new(
	"UIStroke",
	{ Thickness = 3, Color = Color3.fromRGB(70, 200, 46), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	guiObject5
)
local guiObject6 = new("ImageLabel", {
	Name = "Art",
	Image = Images.LuckBadge,
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.72, 0.72),
	ImageRectOffset = Vector2.new(112, 116),
	ImageRectSize = Vector2.new(176, 176),
	ZIndex = 3,
}, object3)
HudStyle.corner(guiObject6)

if HudStyle.Icon(object3, "Luck", { Size = UDim2.fromScale(1.24, 1.24), Rotation = 6, ZIndex = 3 }) then
	guiObject4.Visible = false
	guiObject5.Visible = false
	guiObject6.Visible = false
end
local instance = HudStyle.Text(guiObject3, {
	size = 40,
	ramp = HudStyle.Ramps.Luck,
	strokeT = 4.2,
	shadow = 3,
	align = Enum.TextXAlignment.Right,
	position = UDim2.fromOffset(0, 32),
	sizeU = UDim2.fromOffset(200, 50),
	name = "LuckValue",
	z = 3,
})
instance:FindFirstChildOfClass("UIStroke").Color = Color3.new(0, 0, 0)
instance.TextScaled = true

local object5 = new("TextLabel", {
	Name = "LuckCaption", BackgroundTransparency = 1, Font = HudStyle.FONT, Text = "LUCK", TextSize = 20, TextColor3 = Color3.fromRGB(190, 255, 150),
	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(0, 1), Position = instance.Position
		+ UDim2.fromOffset(0, 8),
	Size = UDim2.fromOffset(instance.Size.X.Offset, 20), ZIndex = instance.ZIndex,
}, guiObject3)
new("UIStroke", { Thickness = 2.4, Color = Color3.new(0, 0, 0), LineJoinMode = Enum.LineJoinMode.Round }, object5)

new("UITextSizeConstraint", { MaxTextSize = 40, MinTextSize = 10 }, instance)

local luckValueShadow = guiObject3:FindFirstChild("LuckValueShadow")
if luckValueShadow then
	luckValueShadow.TextScaled = true
	new("UITextSizeConstraint", { MaxTextSize = 40, MinTextSize = 10 }, luckValueShadow)
	local uiStroke = luckValueShadow:FindFirstChildOfClass("UIStroke")
	if uiStroke then uiStroke.Thickness = 4.2 end
end

local guiObject7, text, v = panel(
	"MoneyChip", Rects.MoneyPanel, Images.MoneyPanel, Rects.MoneyText, HudStyle.Ramps.Green, 46
)
local instance2, guiObject8, v2 = panel(
	"PowerChip", Rects.PowerPanel, Images.PowerPanel, Rects.PowerText, HudStyle.Ramps.Blue, 46
)

local uiGradient = guiObject8:FindFirstChildOfClass("UIGradient")
local uiGradientColor = uiGradient and uiGradient.Color
local colorSequence = ColorSequence.new(Color3.fromRGB(255, 160, 150), Color3.fromRGB(228, 48, 48))
local textColor3 = guiObject8.TextColor3
local function paint()
	local flag = (tonumber(LocalPlayer:GetAttribute("ThrowTarget")) or 0) > 0
	if uiGradient then
		uiGradient.Color = if flag then colorSequence else uiGradientColor
		return
	end
	guiObject8.TextColor3 = if flag then Color3.fromRGB(255, 92, 92) else textColor3
end
LocalPlayer:GetAttributeChangedSignal("ThrowTarget"):Connect(paint)
paint()

local _ = { x = 41, y = 12, w = 421, h = 370 }

local function showBadgeOnly(instance, panel2)
	local art = instance:FindFirstChild("Art")
	local v, v3 = panel2[3] / 1536, panel2[4] / 384
	art.ImageRectOffset = Vector2.new(41, 12) * (2 / 3)
	art.ImageRectSize = Vector2.new(421, 370) * (2 / 3)
	art.Position = UDim2.fromOffset(41 * v, 12 * v3)
	art.Size = UDim2.fromOffset(421 * v, 370 * v3)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, art)
	for _, childName in ipairs({ "Value", "ValueShadow" }) do
		local child = instance:FindFirstChild(childName)
		local uiStroke = child and child:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			uiStroke.Thickness = 3.4
			if childName == "Value" then uiStroke.Color = Color3.new(0, 0, 0) end
		end
	end
end
showBadgeOnly(guiObject7, Rects.MoneyPanel)
showBadgeOnly(instance2, Rects.PowerPanel)

local GothamBlack = Enum.Font.GothamBlack

local font = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

for _, instance3 in ipairs({ guiObject7, instance2 }) do
	for _, childName in ipairs({ "Value", "ValueShadow" }) do
		local child = instance3:FindFirstChild(childName)
		if child then child.FontFace = font end
	end
end
instance.FontFace = font

local luckValueShadow2 = guiObject3:FindFirstChild("LuckValueShadow")
if luckValueShadow2 then luckValueShadow2.FontFace = font end

local function artImage(MoneyIconArt)
	local dict = {}
	for i = 1, 64 do
		dict[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)] = i - 1
	end
	local data = MoneyIconArt.Data
	local size = MoneyIconArt.W * MoneyIconArt.H * 4
	local buf = buffer.create(size)
	local offset = 0
	for i = 1, #data, 4 do
		local byte, byte2, byte3, byte4 = string.byte(data, i, i + 3)
		local sum = dict[byte] * 262144 + dict[byte2] * 4096 + (dict[byte3] or 0) * 64 + (dict[byte4] or 0)
		if offset < size then buffer.writeu8(buf, offset, sum // 65536 % 256) end
		if size > offset + 1 then buffer.writeu8(buf, offset + 1, sum // 256 % 256) end
		if size > offset + 2 then buffer.writeu8(buf, offset + 2, sum % 256) end
		offset += 3
	end
	local editableImage = game:GetService("AssetService"):CreateEditableImage({
		Size = Vector2.new(MoneyIconArt.W, MoneyIconArt.H),
	})
	editableImage:WritePixelsBuffer(Vector2.zero, Vector2.new(MoneyIconArt.W, MoneyIconArt.H), buf)
	return editableImage, MoneyIconArt.W, MoneyIconArt.H
end

local function useSetIcon(p: string, instance, panel2, rotation: number): boolean
	local v = panel2[3] / 1536
	local xOffset, yOffset, v3 = v * 217, v * 189, v * 166
	local icon = HudStyle.Icon(instance, p, {
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(v3 * 2.2, v3 * 2.2),
		Rotation = rotation,
		ZIndex = 3,
	})
	if not icon then return false end
	instance:FindFirstChild("Art").Visible = false
	return true
end

if not useSetIcon("Cash", guiObject7, Rects.MoneyPanel, -4) then
	local success, result = pcall(function()
		local editableImage, w, h = artImage(require(Shared:WaitForChild("MoneyIconArt")))
		local v = Rects.MoneyPanel[3] / 1536
		local xOffset, yOffset = 217 * v, 189 * v
		local xOffset2 = 166 * v * 2 * 1.02
		new("ImageLabel", {
			Name = "CashIcon", ImageContent = Content.fromObject(editableImage), BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(xOffset, yOffset), Size = UDim2.fromOffset(xOffset2, xOffset2 * h / w), ZIndex = 3,
		}, guiObject7)
		local art = guiObject7:FindFirstChild("Art")
		art.Visible = false
	end)
	if not success then warn("[CurrencyHUD] money icon fallback (badge kept):", result) end
end

if not useSetIcon("Power", instance2, Rects.PowerPanel, 0) and not pcall(function()
	local PowerBoltArt = require(Shared:WaitForChild("PowerBoltArt"))

	local dict = {}
	for i = 1, 64 do
		dict[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)] = i - 1
	end
	local data = PowerBoltArt.Data
	local size = PowerBoltArt.W * PowerBoltArt.H * 4
	local buf = buffer.create(size)
	local offset = 0
	for i = 1, #data, 4 do
		local byte, byte2, byte3, byte4 = string.byte(data, i, i + 3)
		local sum = dict[byte] * 262144 + dict[byte2] * 4096 + (dict[byte3] or 0) * 64 + (dict[byte4] or 0)
		if offset < size then buffer.writeu8(buf, offset, sum // 65536 % 256) end
		if size > offset + 1 then buffer.writeu8(buf, offset + 1, sum // 256 % 256) end
		if size > offset + 2 then buffer.writeu8(buf, offset + 2, sum % 256) end
		offset += 3
	end
	local editableImage = game:GetService("AssetService"):CreateEditableImage({
		Size = Vector2.new(PowerBoltArt.W, PowerBoltArt.H),
	})
	editableImage:WritePixelsBuffer(Vector2.zero, Vector2.new(PowerBoltArt.W, PowerBoltArt.H), buf)

	local v = Rects.PowerPanel[3] / 1536
	local xOffset, yOffset, v3 = 217 * v, 189 * v, 166 * v

	local object = new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(v3 * 2, v3 * 2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance2)
	local yOffset2 = v3 * 2 * 0.98
	new("ImageLabel", {
		Name = "Bolt",
		ImageContent = Content.fromObject(editableImage),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(yOffset2 * PowerBoltArt.W / PowerBoltArt.H, yOffset2),
		Rotation = 14,
		ZIndex = 3,
	}, object)
	local art = instance2:FindFirstChild("Art")
	art.Visible = false
end) then
	warn("[CurrencyHUD] power bolt badge fallback (EditableImage unavailable)")
end

local function popIt(name, scale: number)
	name.Scale = scale
	HudStyle.tween(name, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

local ThrowTargeting = require(Shared:WaitForChild("ThrowTargeting"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))

local result = at(Rects.PowerText, Rects.PowerPanel)
local guiObject9 = HudStyle.Text(instance2, {
	size = 20, ramp = HudStyle.Ramps.Orange, strokeT = 2.6, shadow = 2, align = Enum.TextXAlignment.Left, position = result
		+ UDim2.fromOffset(4, -21),
	sizeU = UDim2.fromOffset(Rects.PowerText[3], 22), name = "TargetTag", z = 3,
})
guiObject9.Text = ""
guiObject9.Visible = false
local targetTagShadow = instance2:FindFirstChild("TargetTagShadow")
if targetTagShadow then targetTagShadow.Visible = false end

local currentPower = 0
local function setPower(power: number)
	currentPower = power
	local throwTarget = math.max(0, math.floor(tonumber(LocalPlayer:GetAttribute("ThrowTarget")) or 0))
	local max = math.max(power, tonumber(LocalPlayer:GetAttribute("ReachFloor")) or 0)
	local isValidTarget = throwTarget > 0 and ThrowTargeting.IsValidTarget(max, throwTarget)
	guiObject8.Text = NumberFormat.Abbreviate(if isValidTarget then ThrowTargeting.TargetPower(max, throwTarget) else power)
	local zone = if isValidTarget then ZoneConfig.Zones[throwTarget] else nil
	guiObject9.Text = if zone then "TARGET: " .. string.upper(zone.DisplayName or zone.Id) else ""
	guiObject9.Visible = false
	local targetTagShadow = instance2:FindFirstChild("TargetTagShadow")
	if targetTagShadow then
		targetTagShadow.Text = guiObject9.Text
		targetTagShadow.Visible = guiObject9.Visible
	end
end

LocalPlayer:GetAttributeChangedSignal("ThrowTarget"):Connect(function() setPower(currentPower) end)
LocalPlayer:GetAttributeChangedSignal("ReachFloor"):Connect(function() setPower(currentPower) end)

local v3, vector = at(Rects.MoneyText, Rects.MoneyPanel)
local guiObject10 = HudStyle.Text(guiObject7, {
	size = 24,
	ramp = HudStyle.Ramps.Green,
	strokeT = 3,
	shadow = 2,
	align = Enum.TextXAlignment.Left,
	position = v3 + UDim2.fromOffset(4, vector.Y.Offset - 6),
	sizeU = UDim2.fromOffset(vector.X.Offset, 28),
	name = "Income",
	z = 3,
})
guiObject10.Visible = false

local function updateIncome()
	guiObject10.Visible = false
end

local sum = 0
local lastTime = 0
local currentInstance
local function moneyTextEnd()
	local position = text.Position
	return position.X.Offset + math.min(text.TextBounds.X / math.max(object.Scale, 0.01), text.Size.X.Offset) + 12
end
local function showIncome(sum: number)
	local position = text.Position
	local xOffset = moneyTextEnd()

	local offset = position.Y.Offset
	local yOffset = text.Size.Y.Offset
	if currentInstance then
		local currentInstance2 = currentInstance
		HudStyle.tween(currentInstance2, 0.5, {
			Position = currentInstance2.Position - UDim2.fromOffset(0, yOffset * 0.75),
			TextTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local uiStroke = currentInstance2:FindFirstChildOfClass("UIStroke")
		if uiStroke then HudStyle.tween(uiStroke, 0.5, { Transparency = 1 }) end
		task.delay(0.55, function() currentInstance2:Destroy() end)
	end
	local instance = new("TextLabel", {
		Name = "IncomePop", BackgroundTransparency = 1, FontFace = font, Text = "+$" .. NumberFormat.Abbreviate(sum),
		TextSize = 42,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1,
		Position = UDim2.fromOffset(xOffset + 26, offset + yOffset * 0.18), Size = UDim2.fromOffset(320, yOffset), ZIndex = 5,
	}, guiObject7)
	HudStyle.vgrad(instance, Color3.fromRGB(200, 255, 130), Color3.fromRGB(74, 206, 64))

	local object = new(
		"UIStroke",
		{ Thickness = 3.4, Color = Color3.new(0, 0, 0), Transparency = 1, LineJoinMode = Enum.LineJoinMode.Round },
		instance
	)
	local object6 = new("UIScale", { Scale = 0.7 }, instance)
	HudStyle.tween(
		instance,
		0.22,
		{ Position = UDim2.fromOffset(xOffset, offset), TextTransparency = 0 },
		Enum.EasingStyle.Back
	)
	HudStyle.tween(object, 0.22, { Transparency = 0 })
	HudStyle.tween(object6, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
	currentInstance = instance

	task.delay(2.2, function()
		if currentInstance == instance and instance.Parent then
			currentInstance = nil
			HudStyle.tween(instance, 0.5, {
				Position = instance.Position - UDim2.fromOffset(0, yOffset * 0.6),
				TextTransparency = 1,
			})
			HudStyle.tween(object, 0.5, { Transparency = 1 })
			task.delay(0.55, function() instance:Destroy() end)
		end
	end)
end
local function queueIncome(p: number)
	sum += p
	if os.clock() - lastTime >= 0.9 then
		lastTime = os.clock()
		local previousSum = sum
		sum = 0
		if guiObject7.Visible and guiObject.Enabled then showIncome(previousSum) end
	end
end
task.spawn(function()
	while true do
		task.wait(0.3)
		if sum > 0 and os.clock() - lastTime >= 0.9 then
			queueIncome(0)
		end
	end
end)
local lastMoney

local dataLoaded = LocalPlayer:GetAttribute("DataLoaded") == true
local function updateMoney(flag: boolean)
	local money = LocalPlayer:GetAttribute("Money") or 0
	text.Text = "$" .. NumberFormat.Abbreviate(money)
	if not dataLoaded then flag = false end

	local moneyPerSecond = LocalPlayer:GetAttribute("MoneyPerSecond") or 0
	local v4 = if lastMoney then money - lastMoney else 0
	lastMoney = money
	if flag and v4 > moneyPerSecond * 1.5 then
		popIt(v, 1.06)
	end
	if flag and v4 > 0 then
		queueIncome(v4)
	end
end
local function updateLuck(flag: boolean)
	instance.Text = NumberFormat.Multiplier(LocalPlayer:GetAttribute("Luck") or 1)
	if flag then
		popIt(object4, 1.1)
	end
end
local function updatePower(flag: boolean)
	setPower(LocalPlayer:GetAttribute("Power") or 0)
	if flag then
		popIt(v2, 1.06)
	end
end

LocalPlayer:GetAttributeChangedSignal("Power"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true then
		updatePower(true)
	end
end)
LocalPlayer:GetAttributeChangedSignal("IsTraining"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true then task.delay(1.2, updatePower, false) end
end)

instance2:GetAttributeChangedSignal("ShownPower"):Connect(function()
	local shownPower = instance2:GetAttribute("ShownPower")
	if type(shownPower) == "number" then setPower(shownPower) end
end)
LocalPlayer:GetAttributeChangedSignal("Money"):Connect(function() updateMoney(true) end)
LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
	if LocalPlayer:GetAttribute("DataLoaded") == true and not dataLoaded then
		updateMoney(false)
		dataLoaded = true
	elseif LocalPlayer:GetAttribute("DataLoaded") ~= true then
		dataLoaded = false
	end
end)
LocalPlayer:GetAttributeChangedSignal("MoneyPerSecond"):Connect(updateIncome)
updateIncome()

local NoticeBanner = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NoticeBanner"))
local UIFeedback = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback"))

local rateNow2
local lastTime2 = -100
local count = 0
local function rateNow()
	return LocalPlayer:GetAttribute("MoneyPerSecond") or 0
end
local function settle(count2: number)
	task.delay(0.9, function()
		if count ~= count2 or rateNow2 == nil then return end
		if os.clock() - lastTime2 < 0.9 then
			settle(count2)
			return
		end
		local previousRateNow = rateNow2
		local rateNow3 = rateNow()
		rateNow2 = nil
		if previousRateNow >= rateNow3 then return end
		if LocalPlayer:GetAttribute("InThrowCinematic") == true or LocalPlayer:GetAttribute("IsThrowing") == true then
			return
		end
		local abbreviate = NumberFormat.Abbreviate
		NoticeBanner.Show(
			"INCOME INCREASED!",
			('<font color="#9BFF6A">+$%s/sec</font>   <font color="#C9CEDD">%s/sec →</font> <font color="#FFFFFF">%s/sec</font>'):format(
				abbreviate(rateNow3 - previousRateNow),
				abbreviate(previousRateNow),
				abbreviate(rateNow3)
			),
			"income",
			2.6,
			true
		)
		UIFeedback.Play("Upgrade")
	end)
end
LocalPlayer:GetAttributeChangedSignal("PlacedPets"):Connect(function()
	if not dataLoaded then return end
	if rateNow2 == nil or os.clock() - lastTime2 > 3 then
		rateNow2 = rateNow()
	end
	lastTime2 = os.clock()
	count += 1
	settle(count)
end)
LocalPlayer:GetAttributeChangedSignal("MoneyPerSecond"):Connect(function()
	if rateNow2 ~= nil and os.clock() - lastTime2 <= 3 then
		count += 1
		settle(count)
	end
end)

LocalPlayer:GetAttributeChangedSignal("Luck"):Connect(function()
	updateLuck(true)
end)
updatePower(false)
updateMoney(false)
updateLuck(false)

local function refreshCinematic()
	local inThrowCinematic = LocalPlayer:GetAttribute("InThrowCinematic") == true
	for _, guiObject in ipairs(guiObject2:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject ~= instance2 then
			guiObject.Visible = not inThrowCinematic
		end
	end
	guiObject3.Visible = false
	HudStyle.tween(guiObject2, 0.3, { Position = UDim2.fromScale(0, if inThrowCinematic then 1 else 1) })
end
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(refreshCinematic)

local function passBadge(p, p2: string, vector: Vector2, yOffset: number)
	local guiObject = new("Frame", {
		Name = "PassBadge_" .. p2, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(math.floor(yOffset * 1.75), yOffset), BackgroundColor3 = Color3.fromRGB(28, 22, 12), ZIndex = 6, Visible = false,
	}, p)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject)
	new(
		"UIStroke",
		{ Thickness = 2, Color = Color3.fromRGB(255, 196, 60), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		guiObject
	)
	local object = new("TextLabel", {
		BackgroundTransparency = 1, Font = HudStyle.FONT, Text = "x2", TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.new(1, -6, 1, -4), Position = UDim2.fromOffset(3, 2), ZIndex = 7,
	}, guiObject)
	HudStyle.vgrad(object, Color3.fromRGB(255, 246, 150), Color3.fromRGB(255, 176, 40))
	new("UIStroke", { Thickness = 1.6, Color = Color3.new(0, 0, 0), LineJoinMode = Enum.LineJoinMode.Round }, object)
	local object6 = new("UIScale", {}, guiObject)
	local function sync(flag: boolean)
		local visible = LocalPlayer:GetAttribute("Pass_" .. p2) == true
		guiObject.Visible = visible
		if visible and flag then
			object6.Scale = 1.6
			HudStyle.tween(object6, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	LocalPlayer:GetAttributeChangedSignal("Pass_" .. p2):Connect(function() sync(true) end)
	sync(false)
end

local v4 = Rects.MoneyPanel[3] / 1536

local v5 = if game:GetService("UserInputService").TouchEnabled then 150 else 125
passBadge(guiObject7, "x2Cash", Vector2.new(217 * v4 + 150 * v4, 189 * v4 + 135 * v4), math.floor(v5 * v4))
local v6 = Rects.PowerPanel[3] / 1536
passBadge(instance2, "x2Power", Vector2.new(217 * v6 + 150 * v6, 189 * v6 + 135 * v6), math.floor(v5 * v6))

passBadge(object3, "x2Luck", Vector2.new(4, 64), 22)

guiObject3.Visible = false

local UserInputService = game:GetService("UserInputService")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local function sync()
	local animalsGui = PlayerGui:FindFirstChild("AnimalsGui")
	guiObject2.Visible = not (UserInputService.TouchEnabled and not UserInputService.MouseEnabled and animalsGui ~= nil and animalsGui:IsA("ScreenGui") and animalsGui.Enabled)
end
local function hook(screenGui)
	if screenGui.Name == "AnimalsGui" and screenGui:IsA("ScreenGui") then
		screenGui:GetPropertyChangedSignal("Enabled"):Connect(sync)
		sync()
	end
end
for _, child in ipairs(PlayerGui:GetChildren()) do
	hook(child)
end
PlayerGui.ChildAdded:Connect(hook)

guiObject.Parent = LocalPlayer:WaitForChild("PlayerGui")
fit()
task.spawn(function()
	game:GetService("ContentProvider"):PreloadAsync({ guiObject2 })
end)