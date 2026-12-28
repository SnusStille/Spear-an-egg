local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local HudStyle = {}
local HudAssets = require(script.Parent:WaitForChild("HudAssets"))

HudStyle.FONT = Enum.Font.FredokaOne
HudStyle.WHITE = Color3.new(1, 1, 1)
HudStyle.INK = Color3.fromRGB(20, 18, 30)
HudStyle.SHADOW = Color3.fromRGB(10, 10, 18)

HudStyle.Ramps = {
	White = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(226, 232, 255) },
	Gold = { Color3.fromRGB(255, 236, 120), Color3.fromRGB(255, 160, 36) },
	Orange = { Color3.fromRGB(255, 206, 110), Color3.fromRGB(255, 120, 34) },
	Green = { Color3.fromRGB(200, 255, 130), Color3.fromRGB(74, 206, 64) },
	Blue = { Color3.fromRGB(160, 228, 255), Color3.fromRGB(64, 146, 255) },
	Luck = { Color3.fromRGB(196, 255, 150), Color3.fromRGB(70, 210, 110) },
}

function HudStyle.new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local new = HudStyle.new

function HudStyle.corner(p, offset: number?)
	return new("UICorner", { CornerRadius = if offset then UDim.new(0, offset) else UDim.new(1, 0) }, p)
end

function HudStyle.stroke(p, thickness: number, color: Color3?, flag: boolean?, transparency: number?)
	return new("UIStroke", {
		Thickness = thickness, Color = color or HudStyle.INK, Transparency = transparency or 0, LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if flag then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	}, p)
end

function HudStyle.vgrad(p, color: Color3, color2: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color2) }, p)
end

function HudStyle.tween(pop, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		pop,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end

HudStyle.SCALE_BASE = 1000
HudStyle.SCALE_MIN = 0.6
HudStyle.SCALE_MAX = 1.1
function HudStyle.ScaleFactor(): number
	return math.clamp(
		Workspace.CurrentCamera.ViewportSize.Y / HudStyle.SCALE_BASE,
		HudStyle.SCALE_MIN,
		HudStyle.SCALE_MAX
	)
end
function HudStyle.BindScale(p)
	local function fit()
		p.Scale = HudStyle.ScaleFactor()
	end
	fit()
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end

function HudStyle.Text(button, data)
	local ramp = data.ramp or HudStyle.Ramps.White
	local strokeT = data.strokeT or math.max(2, data.size / 11)
	local v = {
		BackgroundTransparency = 1,
		Font = HudStyle.FONT, Text = data.text or "", TextSize = data.size,
		TextXAlignment = data.align or Enum.TextXAlignment.Center, RichText = data.rich == true,
		Position = data.position or UDim2.new(), Size = data.sizeU or UDim2.fromScale(1, 1), AnchorPoint = data.anchor
			or Vector2.zero,
	}
	local shadow = data.shadow or math.max(2, math.floor(data.size / 12))
	local guiObject
	if shadow > 0 then
		guiObject = new("TextLabel", v, button)
		guiObject.Name = (data.name or "Text") .. "Shadow"
		guiObject.TextColor3 = HudStyle.SHADOW
		guiObject.Position = v.Position + UDim2.fromOffset(0, shadow)
		guiObject.ZIndex = data.z or 1
		HudStyle.stroke(guiObject, strokeT, HudStyle.SHADOW)
	end
	local guiObject2 = new("TextLabel", v, button)
	guiObject2.Name = data.name or "Text"
	guiObject2.TextColor3 = HudStyle.WHITE
	guiObject2.ZIndex = (data.z or 1) + 1
	HudStyle.vgrad(guiObject2, ramp[1], ramp[2])
	HudStyle.stroke(guiObject2, strokeT, HudStyle.INK)
	if guiObject then
		local guiObject3 = guiObject
		guiObject2:GetPropertyChangedSignal("Text"):Connect(function()
			guiObject3.Text = guiObject2.Text
		end)
		guiObject2:GetPropertyChangedSignal("Visible"):Connect(function()
			guiObject3.Visible = guiObject2.Visible
		end)
		guiObject2:GetPropertyChangedSignal("Position")
			:Connect(function()
				guiObject3.Position = guiObject2.Position + UDim2.fromOffset(0, shadow)
			end)

		for _, propertyName in ipairs({
			"TextXAlignment", "TextYAlignment", "TextScaled", "Size", "AnchorPoint", "TextSize", "RichText",
		}) do
			guiObject2:GetPropertyChangedSignal(propertyName)
				:Connect(function() guiObject3[propertyName] = guiObject2[propertyName] end)
		end
	end
	return guiObject2
end

function HudStyle.Icon(parent, key: string, items)
	local image = HudAssets.Icons[key]
	if type(image) ~= "string" or image == "" then return nil end
	local object = new("ImageLabel", {
		Name = key .. "Icon", Image = image, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
	})
	if items then
		for k, item in pairs(items) do
			object[k] = item
		end
	end
	object.Parent = parent
	return object
end

function HudStyle.CloseIcon(button): boolean
	local close = HudAssets.Icons.Close
	if type(close) ~= "string" or close == "" then return false end
	for _, child in ipairs(button:GetChildren()) do
		if child:IsA("UIStroke") or child:IsA("UIGradient") or child:IsA("UICorner") then
			child:Destroy()
		end
	end
	button.BackgroundTransparency = 1
	if button:IsA("TextButton") then button.Text = "" end
	new("ImageLabel", {
		Name = "CloseIcon", Image = close, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.1, 1.1), ZIndex = button.ZIndex + 1,
	}, button)
	return true
end

function HudStyle.Sticker(p, key: string, p2: number, position: UDim2, value: number?, rotation: number?)
	local image = HudAssets.Icons[key]
	if type(image) ~= "string" or image == "" then return nil end
	local zIndex = value or 3
	local object = new("Frame", {
		Name = key .. "Sticker",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(p2, p2),
		Rotation = rotation or 0,
		ZIndex = zIndex,
	}, p)
	local clamped = math.max(1.5, p2 / 16)
	for _, v in ipairs({
		{ -clamped, 0 },
		{ clamped, 0 },
		{ 0, -clamped },
		{ 0, clamped },
		{ -clamped, -clamped },
		{ clamped, -clamped },
		{ -clamped, clamped },
		{ clamped, clamped },
		{ 0, clamped * 2 },
	}) do
		new("ImageLabel", {
			Name = "Ink", BackgroundTransparency = 1, Image = image, ImageColor3 = HudStyle.INK, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, v[1], 0.5, v[2]), Size = UDim2.fromScale(1, 1), ZIndex = zIndex,
		}, object)
	end
	new("ImageLabel", {
		Name = "Art", BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 1,
	}, object)
	return object
end

function HudStyle.IconBeforeText(props, p: string, p2: number, value: number?)
	local guiObject = HudStyle.Icon(props, p, {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(p2, p2),
		ZIndex = props.ZIndex + 1,
	})
	if not guiObject then return nil end
	local v = value or 6
	local function place()
		local x = props.TextBounds.X
		local textXAlignment = props.TextXAlignment
		if textXAlignment == Enum.TextXAlignment.Left then
			guiObject.Position = UDim2.new(0, -v, 0.5, 0)
		elseif textXAlignment == Enum.TextXAlignment.Right then
			guiObject.Position = UDim2.new(1, -x - v, 0.5, 0)
		else
			guiObject.Position = UDim2.new(0.5, -x / 2 - v, 0.5, 0)
		end
	end
	props:GetPropertyChangedSignal("TextBounds"):Connect(place)
	props:GetPropertyChangedSignal("TextTransparency")
		:Connect(function() guiObject.ImageTransparency = props.TextTransparency end)
	place()
	return guiObject
end

function HudStyle.Emoji(p, text: string, textSize: number, items)
	local object = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = HudStyle.FONT,
		Text = text,
		TextSize = textSize,
		TextScaled = false,
	}, p)
	if items then
		for k, item in pairs(items) do
			object[k] = item
		end
	end
	return object
end

local function blob(
	p,
	position: UDim2,
	size: UDim2,
	color: Color3,
	color2: Color3,
	thickness: number,
	rotation: number?
)
	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = size,
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
		Rotation = rotation or 0,
	}, p)
	HudStyle.corner(object)
	HudStyle.vgrad(object, color, color2)
	HudStyle.stroke(object, thickness, HudStyle.INK, true)
	return object
end

function HudStyle.PawIcon(p, p2: number)
	local object = new("Frame", { Size = UDim2.fromOffset(p2, p2), BackgroundTransparency = 1, Rotation = -10 }, p)
	local color = Color3.fromRGB(255, 186, 80)
	local color2 = Color3.fromRGB(242, 96, 34)
	local thickness = math.max(2, p2 / 22)
	blob(object, UDim2.fromScale(0.5, 0.68), UDim2.fromScale(0.54, 0.44), color, color2, thickness)
	blob(object, UDim2.fromScale(0.17, 0.42), UDim2.fromScale(0.2, 0.26), color, color2, thickness, -24)
	blob(object, UDim2.fromScale(0.37, 0.2), UDim2.fromScale(0.21, 0.28), color, color2, thickness, -8)
	blob(object, UDim2.fromScale(0.63, 0.2), UDim2.fromScale(0.21, 0.28), color, color2, thickness, 8)
	blob(object, UDim2.fromScale(0.83, 0.42), UDim2.fromScale(0.2, 0.26), color, color2, thickness, 24)
	return object
end

function HudStyle.BasketIcon(p, p2: number)
	local object = new("Frame", { Size = UDim2.fromOffset(p2, p2), BackgroundTransparency = 1, Rotation = -8 }, p)
	local thickness = math.max(2, p2 / 22)

	local object2 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.14),
		Size = UDim2.fromScale(0.78, 0.7),
		BackgroundTransparency = 1,
	}, object)
	HudStyle.corner(object2)
	HudStyle.stroke(object2, p2 / 15, Color3.fromRGB(206, 212, 228), true)
	local object3 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.14),
		Size = UDim2.fromScale(0.78, 0.7),
		BackgroundTransparency = 1,
		ZIndex = 0,
	}, object)
	HudStyle.corner(object3)
	HudStyle.stroke(object3, p2 / 15 + thickness * 2, HudStyle.INK, true)
	local object4 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.98, 0.15),
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object)
	HudStyle.corner(object4, p2 / 14)
	HudStyle.vgrad(object4, Color3.fromRGB(255, 110, 110), Color3.fromRGB(214, 40, 56))
	HudStyle.stroke(object4, thickness, HudStyle.INK, true)
	local object5 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.84, 0.4),
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object)
	HudStyle.corner(object5, p2 / 8)
	HudStyle.vgrad(object5, Color3.fromRGB(246, 76, 84), Color3.fromRGB(176, 22, 44))
	HudStyle.stroke(object5, thickness, HudStyle.INK, true)
	for i = 1, 3 do
		local object6 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(i * 0.15 + 0.2, 0.5),
			Size = UDim2.fromScale(0.07, 0.52),
			BackgroundColor3 = Color3.fromRGB(120, 10, 30),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, object5)
		HudStyle.corner(object6)
	end
	return object
end

function HudStyle.BookIcon(p, p2: number)
	local object = new("Frame", { Size = UDim2.fromOffset(p2, p2), BackgroundTransparency = 1, Rotation = -10 }, p)
	local thickness = math.max(2, p2 / 22)
	local object2 = new("Frame", {
		Size = UDim2.fromScale(0.72, 0.16),
		Position = UDim2.fromScale(0.2, 0.78),
		BackgroundColor3 = Color3.fromRGB(244, 244, 250),
		BorderSizePixel = 0,
	}, object)
	HudStyle.corner(object2, 3)
	HudStyle.stroke(object2, thickness * 0.8, HudStyle.INK, true)
	local object3 = new("Frame", {
		Size = UDim2.fromScale(0.76, 0.82),
		Position = UDim2.fromScale(0.14, 0.04),
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
	}, object)
	HudStyle.corner(object3, p2 / 10)
	HudStyle.stroke(object3, thickness, HudStyle.INK, true)
	HudStyle.vgrad(object3, Color3.fromRGB(110, 190, 255), Color3.fromRGB(40, 104, 232))
	local object4 = new("Frame", {
		Size = UDim2.fromScale(0.2, 1),
		BackgroundColor3 = Color3.fromRGB(30, 80, 196),
		BorderSizePixel = 0,
	}, object3)
	HudStyle.corner(object4, p2 / 10)
	local object5 = new("Frame", {
		Size = UDim2.fromScale(0.5, 0.12),
		Position = UDim2.fromScale(0.34, 0.26),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, object3)
	HudStyle.corner(object5, 3)
	local object6 = new("Frame", {
		Size = UDim2.fromScale(0.13, 0.32),
		Position = UDim2.fromScale(0.64, 0.72),
		BackgroundColor3 = Color3.fromRGB(236, 60, 76),
		BorderSizePixel = 0,
	}, object)
	HudStyle.stroke(object6, thickness * 0.8, HudStyle.INK, true)
	return object
end

HudStyle.BUTTON = 94

function HudStyle.SideButton(p, data)
	local button = HudStyle.BUTTON
	local holder = new("Frame", {
		Name = data.name,
		Size = UDim2.fromOffset(button + 12, button + 20),
		BackgroundTransparency = 1,
		LayoutOrder = data.order or 0,
	}, p)
	local button2 = new("TextButton", {
		Name = "Button",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.fromOffset(button, button),
		BackgroundColor3 = HudStyle.WHITE,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, holder)
	HudStyle.corner(button2, 22)
	HudStyle.vgrad(button2, Color3.fromRGB(78, 84, 108), Color3.fromRGB(36, 38, 54))
	HudStyle.stroke(button2, 3.5, HudStyle.INK, true)
	local pop = new("UIScale", {}, button2)

	local object = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundTransparency = 1,
	}, button2)
	HudStyle.corner(object, 16)
	HudStyle.stroke(object, 2, Color3.fromRGB(150, 160, 196), true, 0.45)
	local object2 = new("Frame", {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 0.42, 0),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
	}, button2)
	HudStyle.corner(object2, 14)

	local object3 = new("Frame", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromOffset(button * 0.74, button * 0.74),
		BackgroundTransparency = 1,
	}, button2)
	data.icon(object3, button * 0.74)

	local label = HudStyle.Text(button2, {
		text = data.text,
		size = 29,
		ramp = data.ramp,
		strokeT = 3.6,
		shadow = 3,
		anchor = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 1, -8),
		sizeU = UDim2.fromOffset(button + 40, 34),
		z = 6,
		name = "Label",
	})

	button2.MouseEnter:Connect(function() HudStyle.tween(pop, 0.12, { Scale = 1.06 }) end)
	button2.MouseLeave:Connect(function() HudStyle.tween(pop, 0.12, { Scale = 1 }) end)
	button2.MouseButton1Down:Connect(function() HudStyle.tween(pop, 0.08, { Scale = 0.92 }) end)
	button2.Activated:Connect(function()
		pop.Scale = 0.9
		HudStyle.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
	local v
	local function badge(text: string?, backgroundColor: Color3?)
		if not v then
			local object = new("TextLabel", {
				Name = "Badge",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 10, 0, 4),
				Size = UDim2.fromOffset(46, 22),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = backgroundColor or Color3.fromRGB(236, 60, 120),
				Font = HudStyle.FONT,
				TextSize = 15,
				TextColor3 = HudStyle.WHITE,
				ZIndex = 8,
				Rotation = 8,
			}, button2)
			HudStyle.corner(object)
			HudStyle.stroke(object, 2.5, HudStyle.INK, true)
			HudStyle.stroke(object, 1.6, HudStyle.INK)
			HudStyle.vgrad(object, HudStyle.WHITE, Color3.fromRGB(200, 200, 210))
			new("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, object)
			v = object
		end
		local guiObject = v
		if text then guiObject.Text = text end
		if backgroundColor then guiObject.BackgroundColor3 = backgroundColor end
		return guiObject
	end
	return { holder = holder, button = button2, pop = pop, label = label, badge = badge }
end

return HudStyle