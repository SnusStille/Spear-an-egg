local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local new = HudStyle.new
local LocalPlayer = Players.LocalPlayer
local Images = HudAssets.Images
local DESIGN_H = HudAssets.DESIGN_H

local instance = new("ScreenGui", {
	Name = "MainHUD",
	ResetOnSpawn = false,
	DisplayOrder = 3,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

instance.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets

local function strip(name: string, x: number, xOffset: number)
	local instance2 = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(x, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromOffset(xOffset, DESIGN_H),
		BackgroundTransparency = 1,
	}, instance)
	local object = new("UIScale", {}, instance2)

	local function fit()
		local isTouch = require(Shared:WaitForChild("TouchLayout")).IsTouch()
		local scale = math.max(HudAssets.Scale(instance.AbsoluteSize.Y), (isTouch and 54 or 48) / 86)
		if not UserInputService.TouchEnabled then scale *= 1.1 end
		object.Scale = math.clamp(scale, 0.4, 2.2)
		if name == "LeftRail" then
			local y = instance.AbsoluteSize.Y
			local scale2 = object.Scale

			local sum = y / 2 + (596 - DESIGN_H / 2) * scale2
			local v = if isTouch then math.max(0, sum - (y - 24 - y * 0.193)) else 0
			if isTouch or UserInputService.TouchEnabled and y < 520 then
				v += math.clamp(
					y / 2 + (314 - DESIGN_H / 2) * scale2 - v - (game:GetService("GuiService").TopbarInset.Height + 10),
					0,
					y * 0.085
				)
			end
			instance2.Position = UDim2.new(x, 0, 0.5, -math.floor(v))
			local starterPack = instance2:FindFirstChild("StarterPack")
			if starterPack then
				local sum2 = y / 2 - v + (216 - DESIGN_H / 2) * scale2
				local v2 = isTouch and sum2 < game:GetService("GuiService").TopbarInset.Height + 2

				local hasLiveEventAdmin = not isTouch
					and instance.Parent ~= nil
					and instance.Parent:FindFirstChild("LiveEventAdmin") ~= nil
				local udim
				if not isTouch then
					udim = UDim2.fromOffset(151, if hasLiveEventAdmin then 553 else 357)
				elseif v2 then
					udim = UDim2.fromOffset(151, 455)
				else
					udim = UDim2.fromOffset(53, 259)
				end
				starterPack.Position = udim
			end
		end
	end
	instance2.ChildAdded:Connect(function(child)
		if child.Name == "StarterPack" then task.defer(fit) end
	end)
	if name == "LeftRail" then
		game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui").ChildAdded:Connect(function(child)
			if child.Name == "LiveEventAdmin" then task.defer(fit) end
		end)

		pcall(function()
			if not require(Shared:WaitForChild("TouchLayout")).IsTouch() then
				game:GetService("TextChatService").ChatWindowConfiguration.HeightScale = 0.65
			end
		end)
	end
	game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	task.defer(fit)
	return instance2
end
local instance2 = strip("LeftRail", 0, 200)
local instance3 = strip("RightRail", 1, 140)

local color = Color3.fromRGB(16, 18, 28)

local vector2 = Vector2.new(124, 124)
local vector2_2 = Vector2.new(776, 770)
local color2 = Color3.fromRGB(32, 39, 54)
local color3 = Color3.fromRGB(23, 29, 43)

local function flatPaw(tile)
	local object = new("Frame", {
		Name = "Paw",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.62, 0.62),
		BackgroundTransparency = 1,
		Rotation = -8,
		ZIndex = 3,
	}, tile)
	local color = Color3.fromRGB(255, 176, 66)
	local color4 = Color3.fromRGB(246, 120, 32)
	local function pad(position: UDim2, size: UDim2, rotation: number)
		local object2 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = size,
			Rotation = rotation,
			BackgroundColor3 = HudStyle.WHITE,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, object)
		HudStyle.corner(object2)
		HudStyle.vgrad(object2, color, color4)
		new(
			"UIStroke",
			{ Thickness = 2.4, Color = Color3.fromRGB(58, 26, 12), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object2
		)
		local object3 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.36, 0.3),
			Size = UDim2.fromScale(0.28, 0.2),
			Rotation = -20,
			BackgroundColor3 = HudStyle.WHITE,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, object2)
		HudStyle.corner(object3)
	end
	pad(UDim2.fromScale(0.5, 0.7), UDim2.fromScale(0.56, 0.44), 0)
	pad(UDim2.fromScale(0.15, 0.42), UDim2.fromScale(0.2, 0.27), -24)
	pad(UDim2.fromScale(0.37, 0.19), UDim2.fromScale(0.21, 0.29), -8)
	pad(UDim2.fromScale(0.63, 0.19), UDim2.fromScale(0.21, 0.29), 8)
	pad(UDim2.fromScale(0.85, 0.42), UDim2.fromScale(0.2, 0.27), 24)
end

local function button(
	instance,
	xOffset: number,
	yOffset: number,
	name: string,
	image: string?,
	text: string?,
	ramp,
	color4: Color3,
	key: string?,
	value: number?
)
	local v = value or 92
	local flag = key ~= nil and HudAssets.Icons[key] ~= nil and HudAssets.Icons[key] ~= ""
	if flag then image = nil end
	local holder = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(v, v),
		BackgroundTransparency = 1,
	}, instance)
	local object = new("UIScale", {}, holder)

	local object2 = new("Frame", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, 4, 1, 4),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, holder)
	HudStyle.corner(object2, 22)

	local tile

	if image then
		tile = new("ImageLabel", {
			Name = "Tile",
			Image = image,
			ImageRectOffset = vector2,
			ImageRectSize = vector2_2,
			BackgroundColor3 = color3,
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Stretch,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, holder)
	else
		tile = new("Frame", {
			Name = "Tile",
			BackgroundColor3 = HudStyle.WHITE,
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			ZIndex = 1,
		}, holder)
		HudStyle.vgrad(tile, color2, color3)
	end
	HudStyle.corner(tile, 20)
	new(
		"UIStroke",
		{ Name = "Outline", Thickness = 3, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		tile
	)

	local object3 = new("Frame", {
		Name = "Accent",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, tile)
	HudStyle.corner(object3, 17)
	local object4 = new(
		"UIStroke",
		{ Thickness = 2, Color = color4, Transparency = 0.15, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object3
	)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color4:Lerp(HudStyle.WHITE, 0.45), color4) }, object4)
	local object5 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 0.38, 0),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, tile)
	HudStyle.corner(object5, 15)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }, object5)
	if flag then
		HudStyle.Icon(tile, key, {
			Position = UDim2.fromScale(0.5, if text then 0.41 else 0.5),
			Size = UDim2.fromScale(if text then 0.66 else 0.74, if text then 0.66 else 0.74),
			Rotation = -6,
			ZIndex = 3,
		})
	elseif not image then
		flatPaw(tile)
	end

	if text then
		local text2 = HudStyle.Text(holder, {
			text = text,
			size = 22,
			ramp = ramp,
			strokeT = 2.8,
			shadow = 2,
			anchor = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.82),
			sizeU = UDim2.new(1, 10, 0.3, 0),
			name = "Label",
			z = 5,
		})
		text2.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 9 }, text2)
		local labelShadow = holder:FindFirstChild("LabelShadow")
		if labelShadow then
			labelShadow.TextScaled = true
			new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 9 }, labelShadow)
		end
	end
	local button2 = new("TextButton", {
		Name = "Button",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AutoButtonColor = false,
		ZIndex = 8,
	}, holder)
	UIFeedback.Bind(button2, { scale = object })
	return { holder = holder, button = button2, pop = object, tile = tile }
end

local colors = { Color3.fromRGB(255, 250, 226), Color3.fromRGB(255, 198, 56) }
local function shade(color: Color3, alpha: number): Color3
	return color:Lerp(Color3.new(0, 0, 0), alpha)
end
local function railButton(
	p,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	name: string,
	color4: Color3,
	color5: Color3,
	p2: string,
	text: string?
)
	local holder = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(xOffset2, yOffset2),
		BackgroundTransparency = 1,
	}, p)
	local pop = new("UIScale", { Name = "Selected" }, holder)
	local instance = new("TextButton", {
		Name = "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = shade(color5, 0.3),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, holder)
	HudStyle.corner(instance, 6)
	new(
		"UIStroke",
		{ Name = "Outline", Thickness = 3.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		instance
	)
	local scale = new("UIScale", { Name = "Press" }, instance)

	local object = new("Frame", {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -5),
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance)
	HudStyle.corner(object, 6)
	local vgrad = HudStyle.vgrad(object, color4, color5)
	local object2 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 0.36, 0),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object)
	HudStyle.corner(object2, 4)
	local scaledYOffset = if text then yOffset2 * 0.8 else yOffset2 * 0.82
	local udim = if text then UDim2.new(0, scaledYOffset / 2 + 8, 0.5, -2) else UDim2.new(0.5, 0, 0.5, -2)
	local v = if text then 1.08 else 1
	HudStyle.Icon(instance, p2, {
		Position = udim,
		Size = UDim2.fromOffset(scaledYOffset * v, scaledYOffset * v),
		Rotation = if text then -4 else 0,
		ZIndex = 4,
	})

	if text then
		local text2 = HudStyle.Text(instance, {
			text = text, size = 29, ramp = HudStyle.Ramps.White, strokeT = 3.2, shadow = 2, align = Enum.TextXAlignment.Left,
			position = UDim2.new(0, scaledYOffset + 12, 0, 4), sizeU = UDim2.new(1, -(scaledYOffset + 16), 1, -12), name = "Label", z = 5,
		})
		text2.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 29, MinTextSize = 10 }, text2)
		local labelShadow = instance:FindFirstChild("LabelShadow")
		if labelShadow then
			labelShadow.TextScaled = true
			new("UITextSizeConstraint", { MaxTextSize = 29, MinTextSize = 10 }, labelShadow)
		end
	end
	instance:SetAttribute("NoPressShade", true)
	UIFeedback.Bind(instance, { scale = scale })

	local lastSelected = false
	local function tint()
		local alpha = if lastSelected then 0.22 else 0
		if alpha > 0 then
			vgrad.Color = ColorSequence.new(shade(color4, alpha), shade(color5, alpha))
		else
			vgrad.Color = ColorSequence.new(color4, color5)
		end
	end
	local object3 = new("Frame", {
		Name = "HoverShade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 14, 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, instance)
	HudStyle.corner(object3, 6)
	local object4 = new("CanvasGroup", {
		Name = "HoverTexture",
		Size = UDim2.new(1, 0, 1, -5),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		ZIndex = 3,
	}, instance)
	HudStyle.corner(object4, 6)
	for i = 10, xOffset2 - 4, 10 do
		new("Frame", {
			Position = UDim2.fromOffset(i, 0),
			Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = HudStyle.WHITE,
			BorderSizePixel = 0,
		}, object4)
	end
	for i = 10, yOffset2 - 9, 10 do
		new("Frame", {
			Position = UDim2.fromOffset(0, i),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = HudStyle.WHITE,
			BorderSizePixel = 0,
		}, object4)
	end
	local object5 = new("Frame", {
		Name = "HoverEdge",
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 0, 2),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, instance)
	HudStyle.corner(object5, 1)
	local function hoverLook(flag: boolean)
		local v = if flag then 0.08 else 0.12
		HudStyle.tween(object3, v, { BackgroundTransparency = if flag then 0.8 else 1 })
		HudStyle.tween(object4, v, { GroupTransparency = if flag then 0.86 else 1 })
		HudStyle.tween(object5, v, { BackgroundTransparency = if flag then 0.5 else 1 })
		HudStyle.tween(object2, v, { BackgroundTransparency = if flag then 0.95 else 0.78 })
	end
	instance.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			hoverLook(true)
		end
	end)
	instance.MouseLeave:Connect(function() hoverLook(false) end)
	local function setSelected(selected: boolean)
		if selected == lastSelected then return end
		lastSelected = selected
		HudStyle.tween(pop, 0.18, { Scale = if selected then 1.1 else 1 }, Enum.EasingStyle.Back)
		tint()
	end
	return { holder = holder, button = instance, pop = pop, tile = instance, setSelected = setSelected }
end

local function wideButton(
	p,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	name: string,
	list,
	p2: string,
	text: string,
	value: number?
)
	local holder = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(xOffset2, yOffset2),
		BackgroundTransparency = 1,
	}, p)
	local pop = new("UIScale", { Name = "Selected" }, holder)
	local instance = new("TextButton", {
		Name = "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, holder)
	local scale = new("UIScale", { Name = "Press" }, instance)

	local object = new("Frame", {
		Name = "SoftShadow",
		Position = UDim2.new(0, 2, 0, 6),
		Size = UDim2.new(1, -4, 1, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, instance)
	HudStyle.corner(object, 14)

	local object2 = new("Frame", {
		Name = "AmbientShadow",
		Position = UDim2.new(0, -1, 0, 8),
		Size = UDim2.new(1, 2, 1, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, instance)
	HudStyle.corner(object2, 16)
	local object3 = new("Frame", {
		Name = "DropShadow",
		Position = UDim2.new(0, 4, 0, 4),
		Size = UDim2.new(1, -8, 1, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, instance)
	HudStyle.corner(object3, 12)
	local instance4 = new(
		"Frame",
		{ Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 },
		instance
	)

	local object4 = new("Frame", {
		Name = "Frame",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(38, 32, 54),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance4)
	HudStyle.corner(object4, 12)
	new(
		"UIStroke",
		{
			Thickness = 1.2,
			Color = Color3.fromRGB(70, 70, 96),
			Transparency = 0.35,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		object4
	)

	local object5 = new("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance4)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(list[3]:Lerp(list[4], 0.3), list[4]:Lerp(list[3], 0.15)) },
		object5
	)
	HudStyle.corner(object5, 10)
	new("Frame", {
		Name = "LipShine",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -2),
		Size = UDim2.new(1, -12, 0, 1),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, object5)

	local shineParent = new("Frame", {
		Name = "Face",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -11),
		BackgroundColor3 = HudStyle.WHITE,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, instance4)
	HudStyle.corner(shineParent, 10)
	local function faceColors(alpha: number): ColorSequence
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, shade(list[1], alpha)),
			ColorSequenceKeypoint.new(0.5, shade(list[2], alpha)),
			ColorSequenceKeypoint.new(1, shade(list[3], alpha)),
		})
	end
	local object6 = new("UIGradient", { Rotation = 90, Color = faceColors(0) }, shineParent)
	new(
		"UIStroke",
		{
			Name = "InnerRim",
			Thickness = 1.4,
			Color = list[5],
			Transparency = 0.38,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		shineParent
	)

	local object7 = new("Frame", {
		Name = "Texture",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, 1, -4),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
	}, shineParent)
	new("ImageLabel", {
		Name = "Studs",
		BackgroundTransparency = 1,
		Image = "rbxassetid://91886208165707",
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(14, 14),
		ImageTransparency = 0.93,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
	}, object7)

	local object8 = new("Frame", {
		Name = "Streak",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = list[5],
		BorderSizePixel = 0,
		ZIndex = 3,
	}, object7)
	local function K(time: number, value: number): NumberSequenceKeypoint
		return NumberSequenceKeypoint.new(time, value)
	end
	new("UIGradient", {
		Rotation = 17.5,
		Transparency = NumberSequence.new({
			K(0, 1),
			K(0.32, 1),
			K(0.39, 0.9),
			K(0.46, 0.78),
			K(0.56, 0.67),
			K(0.66, 0.78),
			K(0.73, 0.9),
			K(0.8, 1),
			K(1, 1),
		}),
	}, object8)

	local object9 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, 0.48, 0),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.89,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)
	HudStyle.corner(object9, 8)

	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object9)
	new("Frame", {
		Name = "TopEdge",
		Position = UDim2.fromOffset(7, 2),
		Size = UDim2.new(1, -14, 0, 2),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)

	local object10 = new("Frame", {
		Name = "LowShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.62),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)
	HudStyle.corner(object10, 10)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.88),
			NumberSequenceKeypoint.new(1, 0.74),
		}),
	}, object10)
	new("Frame", {
		Name = "Reflect",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 9, 1, -4),
		Size = UDim2.new(1, -18, 0, 1),
		BackgroundColor3 = list[5],
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)

	new("Frame", {
		Name = "InnerShadow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, 0),
		Size = UDim2.new(1, -16, 0, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)
	local object11 = new("Frame", {
		Name = "Hover",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, shineParent)
	HudStyle.corner(object11, 10)

	local v = yOffset2 - 6 - 5
	local scaledYOffset = yOffset2 * 1.12
	local icon = HudStyle.Icon(instance4, p2, {
		Position = UDim2.new(0, scaledYOffset / 2 + 2, 0, v / 2 + 3),
		Size = UDim2.fromOffset(scaledYOffset, scaledYOffset),
		Rotation = -6,
		ZIndex = 6,
	})
	local text2 = HudStyle.Text(instance4, {
		text = text, size = 27, ramp = if name == "Shop" then colors else HudStyle.Ramps.White, strokeT = 3.4, shadow = 2, align = Enum.TextXAlignment.Left,
		position = UDim2.new(0, scaledYOffset + 11, 0, 5), sizeU = UDim2.new(1, -(scaledYOffset + 20), 0, v - 4), name = "Label", z = 7,
	})
	text2.TextScaled = true
	new("UITextSizeConstraint", { MaxTextSize = 27, MinTextSize = 10 }, text2)
	local labelShadow = instance4:FindFirstChild("LabelShadow")
	if labelShadow then
		labelShadow.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 27, MinTextSize = 10 }, labelShadow)
	end
	instance:SetAttribute("NoPressShade", true)
	UIFeedback.Bind(instance, { scale = scale })

	local function hoverLook(flag: boolean)
		HudStyle.tween(object11, if flag then 0.1 else 0.14, { BackgroundTransparency = if flag then 0.88 else 1 })
		HudStyle.tween(pop, 0.14, { Scale = (flag and 1.03 or 1) * (holder:GetAttribute("Selected") and 1.08 or 1) })
	end
	instance.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			hoverLook(true)
		end
	end)
	instance.MouseLeave:Connect(function() hoverLook(false) end)

	local lastDown = false
	local function setDown(down: boolean)
		if down == lastDown then return end
		lastDown = down
		if down then
			HudStyle.tween(instance4, 0.05, { Position = UDim2.fromOffset(0, 3) })
			HudStyle.tween(object3, 0.05, { Position = UDim2.new(0, 4, 0, 1) })
			HudStyle.tween(object, 0.05, { Position = UDim2.new(0, 2, 0, 2) })
		else
			HudStyle.tween(instance4, 0.16, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
			HudStyle.tween(object3, 0.16, { Position = UDim2.new(0, 4, 0, 4) }, Enum.EasingStyle.Back)
			HudStyle.tween(object, 0.16, { Position = UDim2.new(0, 2, 0, 6) }, Enum.EasingStyle.Back)
		end
	end
	instance.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			setDown(true)
		end
	end)
	instance.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			setDown(false)
		end
	end)
	instance.MouseLeave:Connect(function() setDown(false) end)

	if icon then
		local rotation = icon.Rotation
		local TweenService = game:GetService("TweenService")
		local GuiService = game:GetService("GuiService")
		local function attention(): boolean
			return (tonumber(holder:GetAttribute("Attention")) or 0) > 0
		end
		local function bounceBadges()
			for _, guiObject in ipairs(holder:GetChildren()) do
				if guiObject:GetAttribute("AttentionBadge") and guiObject:IsA("GuiObject") and guiObject.Visible then
					local bounce = guiObject:FindFirstChild("Bounce")
					if bounce then
						TweenService:Create(
							bounce,
							TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
							{ Scale = 1.22 }
						):Play()
						task.delay(
							0.12,
							function()
								TweenService:Create(
									bounce,
									TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
									{ Scale = 1 }
								):Play()
							end
						)
					end
				end
			end
		end
		task.spawn(function()
			task.wait(value or 3)
			local endTime = 0
			while icon.Parent and instance.Parent do
				local alwaysWiggle = holder:GetAttribute("AlwaysWiggle") == true

				local flag = (tonumber(game:GetService("Players").LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0

				if not alwaysWiggle and not attention() or flag then
					if not icon:GetAttribute("FxBusy") and icon.Rotation ~= rotation then
						TweenService:Create(icon, TweenInfo.new(0.15), { Rotation = rotation }):Play()
					end
					endTime = os.clock() + 0.4
					task.wait(0.2)
				elseif endTime > os.clock() then
					task.wait(0.1)
				else
					local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
					local reducedMotionEnabled = false
					pcall(function() reducedMotionEnabled = GuiService.ReducedMotionEnabled end)
					if
						screenGui
						and screenGui.Enabled
						and not holder:GetAttribute("Selected")
						and not reducedMotionEnabled
						and not icon:GetAttribute("FxBusy")
						and instance.AbsoluteSize.X > 0
					then
						if not alwaysWiggle then bounceBadges() end
						for _, v in ipairs({ { -8, 0.09 }, { 7, 0.13 }, { -4, 0.12 }, { 2, 0.1 }, { 0, 0.14 } }) do
							if
								not icon.Parent
								or icon:GetAttribute("FxBusy")
								or not alwaysWiggle and not attention()
							then
								break
							end
							TweenService:Create(
								icon,
								TweenInfo.new(v[2], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								{
									Rotation = rotation + v[1],
								}
							):Play()
							task.wait(v[2])
						end
						if icon.Parent and not icon:GetAttribute("FxBusy") then
							TweenService:Create(icon, TweenInfo.new(0.1), { Rotation = rotation }):Play()
						end
					end
					endTime = os.clock() + (if alwaysWiggle then 8 + math.random() * 4 else 2 + math.random())
				end
			end
		end)
	end
	local lastSelected = false
	local function setSelected(selected: boolean)
		if selected == lastSelected then return end
		lastSelected = selected
		holder:SetAttribute("Selected", selected)
		HudStyle.tween(pop, 0.18, { Scale = if selected then 1.08 else 1 }, Enum.EasingStyle.Back)
		object6.Color = faceColors(if selected then 0.18 else 0)
	end
	return {
		holder = holder,
		button = instance,
		pop = pop,
		tile = instance,
		shineParent = shineParent,
		icon = icon,
		setSelected = setSelected,
	}
end

local function reducedMotion()
	local reducedMotionEnabled = false
	pcall(function() reducedMotionEnabled = game:GetService("GuiService").ReducedMotionEnabled end)
	return reducedMotionEnabled
end

local success, result = pcall(function()
	return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("AttentionBadge"))
end)
local byGuiObject = {}
local function setBang(guiObject, flag: boolean, value: number)
	guiObject.Visible = false
	if not success then return end
	local v = byGuiObject[guiObject]
	if not v and guiObject.Parent then
		v = result.Attach(guiObject.Parent, {
			size = value - 2,
			position = guiObject.Position,
			z = math.max(guiObject.ZIndex, 9) + 3,
		})
		byGuiObject[guiObject] = v
	end
	if v then v.Set(flag) end
end
local function setBadge(guiObject, guiObject2, value: number, p: number)
	value = math.max(0, math.floor(value))
	guiObject2.Text = "!"
	setBang(guiObject, value > 0, p)
end
local options = { hoverT = 0.18, lift = 3, tilt = -6, squashX = 1.12, squashY = 0.86, drop = 2, popS = 1.1, popUp = 5 }
local options2 = { hoverT = 0.26, lift = 2, tilt = 5, squashX = 1.07, squashY = 0.92, drop = 1, popS = 1.05, popUp = 3 }
local options3 = {
	hoverT = 0.12,
	lift = 3,
	tilt = 7,
	hop = true,
	squashX = 1.15,
	squashY = 0.83,
	drop = 3,
	popS = 1.08,
	popUp = 8,
}
local function iconFx(button2, icon, data)
	local TweenService = game:GetService("TweenService")
	local position, rotation, size = icon.Position, icon.Rotation, icon.Size
	local tweens = {}
	local function tw(key: string, duration: number, goal, p)
		if tweens[key] then tweens[key]:Cancel() end
		local tween = TweenService:Create(
			icon,
			TweenInfo.new(duration, p or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			goal
		)
		tweens[key] = tween
		tween:Play()
	end
	local function at(yOffset: number)
		return position + UDim2.fromOffset(0, yOffset)
	end
	local debounce = false
	local count = 0
	button2.MouseEnter:Connect(function()
		if debounce or reducedMotion() then
			return
		end
		if not UserInputService.MouseEnabled or UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			return
		end
		debounce = true
		icon:SetAttribute("FxBusy", true)
		if data.hop then
			tw("pos", 0.1, { Position = at(-data.lift - 5) })
			tw("rot", 0.1, { Rotation = rotation + data.tilt })
			task.delay(0.1, function()
				if not debounce then return end
				tw("pos", 0.28, { Position = at(-data.lift) }, Enum.EasingStyle.Back)
				tw("rot", 0.28, { Rotation = rotation + data.tilt * 0.35 }, Enum.EasingStyle.Back)
			end)
		else
			tw("pos", data.hoverT, { Position = at(-data.lift) }, Enum.EasingStyle.Back)
			tw("rot", data.hoverT, { Rotation = rotation + data.tilt }, Enum.EasingStyle.Back)
		end
	end)
	button2.MouseLeave:Connect(function()
		if not debounce then return end
		debounce = false
		tw("pos", 0.16, { Position = position })
		tw("rot", 0.16, { Rotation = rotation })
		task.delay(0.2, function()
			if not debounce and tweens.size == nil then icon:SetAttribute("FxBusy", false) end
		end)
	end)
	button2.Activated:Connect(function()
		if reducedMotion() then
			return
		end
		count += 1
		local thisCount = count
		icon:SetAttribute("FxBusy", true)
		local offset = size.X.Offset
		local yOffset = size.Y.Offset
		tw("size", 0.06, { Size = UDim2.fromOffset(offset * data.squashX, yOffset * data.squashY) })
		tw("pos", 0.06, { Position = at(data.drop) })
		task.delay(0.06, function()
			if thisCount ~= count then return end
			tw("size", 0.1, { Size = UDim2.fromOffset(offset * data.popS, yOffset * data.popS) })
			tw("pos", 0.1, { Position = at(-data.popUp) })
			task.delay(0.1, function()
				if thisCount ~= count then return end
				tw("size", 0.24, { Size = size }, Enum.EasingStyle.Back)
				tw("pos", 0.24, { Position = if debounce then at(-data.lift) else position }, Enum.EasingStyle.Back)
				task.delay(0.26, function()
					if thisCount ~= count then return end
					tweens.size = nil
					icon.Size = size
					if not debounce then
						icon.Position = position
						icon:SetAttribute("FxBusy", false)
					end
				end)
			end)
		end)
	end)
end

local function eggButton(p, yOffset: number)
	local holder = new("Frame", {
		Name = "Animals",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(63, yOffset),
		Size = UDim2.fromOffset(110, 110),
		BackgroundTransparency = 1,
	}, p)
	local pop = new("UIScale", { Name = "Selected" }, holder)
	local instance = new("TextButton", {
		Name = "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, holder)
	local scale = new("UIScale", { Name = "Press" }, instance)
	local object = new("Frame", {
		Name = "Backing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromScale(0.82, 0.82),
		BackgroundColor3 = Color3.fromRGB(14, 10, 24),
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object)
	local object2 = new("UIStroke", {
		Thickness = 2,
		Color = Color3.fromRGB(255, 232, 196),
		Transparency = 0.78,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)

	local object3 = new("ImageLabel", {
		Name = "EggShadow", BackgroundTransparency = 1, Image = HudAssets.Icons.Paw or "", ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 3, 0.5, 5), Size = UDim2.fromOffset(123.20000000000002, 123.20000000000002),
		ZIndex = 3,
	}, instance)
	local icon = HudStyle.Icon(instance, "Paw", {
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(123.20000000000002, 123.20000000000002),
		ZIndex = 4,
	})
	if icon then
		icon:GetPropertyChangedSignal("Position")
			:Connect(function() object3.Position = icon.Position + UDim2.fromOffset(3, 5) end)
		icon:GetPropertyChangedSignal("Rotation"):Connect(function()
			object3.Rotation = icon.Rotation
		end)
		icon:GetPropertyChangedSignal("Size"):Connect(function() object3.Size = icon.Size end)
	end
	instance:SetAttribute("NoPressShade", true)
	UIFeedback.Bind(instance, { scale = scale })
	instance.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			HudStyle.tween(object, 0.12, { BackgroundTransparency = 0.5 })
			HudStyle.tween(object2, 0.12, { Transparency = 0.6 })
		end
	end)
	instance.MouseLeave:Connect(function()
		HudStyle.tween(object, 0.16, { BackgroundTransparency = 0.62 })
		HudStyle.tween(object2, 0.16, { Transparency = 0.78 })
	end)
	local lastSelected = false
	local function setSelected(selected: boolean)
		if selected == lastSelected then return end
		lastSelected = selected
		HudStyle.tween(pop, 0.18, { Scale = if selected then 1.08 else 1 }, Enum.EasingStyle.Back)
		HudStyle.tween(object, 0.15, { BackgroundTransparency = if selected then 0.42 else 0.62 })
	end
	return { holder = holder, button = instance, pop = pop, tile = instance, icon = icon, setSelected = setSelected }
end

local function topbarSettings()
	local GuiService = game:GetService("GuiService")
	local gui = new("ScreenGui", {
		Name = "SettingsTopbar", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10,
		ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	local guiObject = new(
		"Frame",
		{
			Name = "Bar",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 8, 1, -2),
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 5,
		},
		gui
	)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, guiObject)
	local holder = new("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -2),
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		ZIndex = 5,
		LayoutOrder = 3,
	}, guiObject)
	local pop = new("UIScale", { Name = "Selected" }, holder)
	local function fn(): number
		local success, result = pcall(function() return GuiService.PreferredTransparency end)

		return math.clamp(if success and type(result) == "number" then result else 1, 0, 1) * 0.08
	end
	local instance = new("TextButton", {
		Name = "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(18, 18, 21),
		BackgroundTransparency = fn(),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
	}, holder)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, instance)
	local object = new("Frame", {
		Name = "Highlighter",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
		Active = false,
	}, instance)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object)
	local scale = new("UIScale", { Name = "Press" }, instance)
	local guiObject2 = new("ImageLabel", {
		Name = "Gear", BackgroundTransparency = 1, Image = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab@2x.png", ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 28), ZIndex = 6,
	}, instance)
	task.spawn(function()
		local flag = true
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({
				"rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab@2x.png",
			}, function(_, assetFetchStatus)
				flag = assetFetchStatus == Enum.AssetFetchStatus.Success
			end)
		end)
		if not flag then
			guiObject2.Image = HudAssets.Icons.SettingsGear
			guiObject2.Size = UDim2.fromOffset(32, 32)
		end
	end)

	local extras = {}
	local function circle(name: string, layoutOrder: number)
		local object = new("Frame", {
			Name = name,
			Size = UDim2.fromOffset(44, 44),
			BackgroundTransparency = 1,
			ZIndex = 5,
			LayoutOrder = layoutOrder,
			ClipsDescendants = false,
		}, guiObject)
		local button2 = new("TextButton", {
			Name = "Button",
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = Color3.fromRGB(18, 18, 21),
			BackgroundTransparency = fn(),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 5,
		}, object)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, button2)
		local hl = new("Frame", {
			Name = "Highlighter",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 5,
			Active = false,
		}, button2)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, hl)
		local object2 = new("UIScale", { Name = "Press" }, button2)
		button2:SetAttribute("NoPressShade", true)
		UIFeedback.Bind(button2, { scale = object2 })
		local lastSelected = false
		button2.MouseEnter:Connect(function()
			if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
				HudStyle.tween(hl, 0.1, { BackgroundTransparency = 0.9 })
			end
		end)
		button2.MouseLeave:Connect(function()
			HudStyle.tween(hl, 0.14, { BackgroundTransparency = if lastSelected then 0.86 else 1 })
		end)
		local function setSelected(selected: boolean)
			if selected == lastSelected then return end
			lastSelected = selected
			HudStyle.tween(hl, 0.15, { BackgroundTransparency = if selected then 0.86 else 1 })
		end
		return { frame = object, button = button2, hl = hl, setSelected = setSelected, holder = object, pop = object2 }
	end

	local backpack = circle("Backpack", 2)
	new("ImageLabel", {
		Name = "Icon", BackgroundTransparency = 1, Image = "rbxasset://textures/ui/TopBar/inventoryOn.png", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26), ZIndex = 6,
	}, backpack.button)
	extras.backpack = backpack

	local daily = circle("Daily", 1)
	local gift = require(Shared:WaitForChild("ShopFxAssets")).Gift
	local object2 = new("ImageLabel", {
		Name = "Gift", BackgroundTransparency = 1, Image = gift, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 22, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 6,
	}, daily.button)
	local object3 = new("TextLabel", {
		Name = "Claim", BackgroundTransparency = 1, Font = HudStyle.FONT, Text = "DAILY", TextSize = 19, TextColor3 = HudStyle.WHITE,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 42, 0.5, 0), Size = UDim2.fromOffset(70, 24),
		ZIndex = 6,
	}, daily.button)
	local object4 = new("UIStroke", { Thickness = 1.6, Color = Color3.fromRGB(10, 10, 14), Transparency = 1 }, object3)
	local guiObject3 = new(
		"Frame",
		{
			Name = "Badge",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -3, 0, 3),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = Color3.fromRGB(236, 28, 40),
			Visible = false,
			ZIndex = 9,
		},
		daily.frame
	)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, guiObject3)
	new(
		"UIStroke",
		{ Thickness = 2, Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		guiObject3
	)
	local _ = new("UIScale", {}, guiObject3)
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = HudStyle.FONT,
		Text = "1",
		TextSize = 15,
		TextColor3 = HudStyle.WHITE,
		ZIndex = 10,
	}, guiObject3)
	local currentDailyClaimable
	local tween
	local function dailyState(yOffset: number)
		local dailyClaimable = LocalPlayer:GetAttribute("DailyClaimable") == true
		local xOffset = if dailyClaimable then yOffset + 74 else yOffset
		if tween then tween:Cancel() end
		if currentDailyClaimable == nil or reducedMotion() then
			daily.frame.Size = UDim2.fromOffset(xOffset, yOffset)
		else
			tween = game:GetService("TweenService")
				:Create(daily.frame, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(xOffset, yOffset),
				})
			tween:Play()
		end
		HudStyle.tween(object3, 0.2, { TextTransparency = if dailyClaimable then 0 else 1 })
		HudStyle.tween(object4, 0.2, { Transparency = if dailyClaimable then 0 else 1 })
		object2.Position = UDim2.new(0, yOffset / 2, 0.5, 0)
		object2.Size = UDim2.fromOffset(yOffset * 0.68, yOffset * 0.68)

		setBang(guiObject3, dailyClaimable, 22)

		currentDailyClaimable = dailyClaimable
	end
	extras.daily = daily
	extras.dailyState = dailyState

	local log = circle("UpdateLog", 4)
	log.frame.Visible = false
	local object5 = new("ImageLabel", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Image = HudAssets.Icons.UpdateLog,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		ZIndex = 6,
	}, log.button)
	local guiObject4 = new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -3, 0, 3),
		Size = UDim2.fromOffset(22, 22),
		Visible = false,
		ZIndex = 9,
	}, log.frame)
	local version = require(Shared:WaitForChild("UpdateLogConfig")).Version
	local v = false
	local flag = false
	local function logState()
		local updateLogSeen = tonumber(LocalPlayer:GetAttribute("UpdateLogSeen"))
		log.frame.Visible = updateLogSeen ~= nil and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
		flag = updateLogSeen ~= nil and updateLogSeen < version
		setBang(guiObject4, flag and not v, 22)
	end
	local logSetSelected = log.setSelected
	function log.setSelected(selected: boolean)
		v = selected
		logSetSelected(selected)
		logState()
	end
	LocalPlayer:GetAttributeChangedSignal("UpdateLogSeen"):Connect(logState)
	LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(logState)
	logState()
	extras.log = log
	task.spawn(function()
		while log.frame.Parent do
			task.wait(6)
			if flag and not v and log.frame.Visible and gui.Enabled and not reducedMotion() then
				for _, rotation in ipairs({ -13, 11, -7, 5, 0 }) do
					HudStyle.tween(object5, 0.09, { Rotation = rotation })
					task.wait(0.09)
				end
			end
		end
	end)

	task.spawn(function()
		while daily.frame.Parent do
			task.wait(2.5)
			if currentDailyClaimable and gui.Enabled and not reducedMotion() then
				for _, rotation in ipairs({ -14, 12, -8, 5, 0 }) do
					HudStyle.tween(object2, 0.08, { Rotation = rotation })
					task.wait(0.08)
				end
			end
		end
	end)
	local function place()
		local height = GuiService.TopbarInset.Height
		if height < 30 then
			gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
			guiObject.AnchorPoint = Vector2.new(0, 0)
			guiObject.Position = UDim2.fromOffset(12, 12)
			guiObject.Size = UDim2.fromOffset(0, 44)
			holder.Size = UDim2.fromOffset(44, 44)
			backpack.frame.Size = UDim2.fromOffset(44, 44)
			log.frame.Size = UDim2.fromOffset(44, 44)
			dailyState(44)
			return
		end
		gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
		local yOffset = math.min(44, height - 4)
		guiObject.AnchorPoint = Vector2.new(0, 1)
		guiObject.Size = UDim2.fromOffset(0, yOffset)
		guiObject.Position = UDim2.new(0, 8, 1, -2)
		holder.Size = UDim2.fromOffset(yOffset, yOffset)
		backpack.frame.Size = UDim2.fromOffset(yOffset, yOffset)
		log.frame.Size = UDim2.fromOffset(yOffset, yOffset)
		dailyState(yOffset)
		instance.BackgroundTransparency = fn()
		backpack.button.BackgroundTransparency = fn()
		daily.button.BackgroundTransparency = fn()
		log.button.BackgroundTransparency = fn()
	end
	LocalPlayer:GetAttributeChangedSignal("DailyClaimable"):Connect(function()
		local height = GuiService.TopbarInset.Height
		dailyState(if height < 30 then 44 else math.min(44, height - 4))
	end)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	pcall(function() GuiService:GetPropertyChangedSignal("PreferredTransparency"):Connect(place) end)
	place()
	instance:SetAttribute("NoPressShade", true)
	UIFeedback.Bind(instance, { scale = scale })
	local lastSelected = false
	local function restRot(): number
		return if lastSelected then 45 else 0
	end
	instance.MouseEnter:Connect(function()
		if not UserInputService.MouseEnabled or UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			return
		end
		HudStyle.tween(object, 0.1, { BackgroundTransparency = 0.9 })
		if guiObject2 and not reducedMotion() then
			HudStyle.tween(guiObject2, 0.25, { Rotation = restRot() + 30 }, Enum.EasingStyle.Back)
		end
	end)
	instance.MouseLeave:Connect(function()
		HudStyle.tween(object, 0.14, { BackgroundTransparency = if lastSelected then 0.86 else 1 })
		if guiObject2 then
			HudStyle.tween(guiObject2, 0.2, { Rotation = restRot() })
		end
	end)
	instance.Activated:Connect(function()
		if guiObject2 and not reducedMotion() then
			guiObject2.Rotation = restRot() + 90
			HudStyle.tween(guiObject2, 0.35, { Rotation = restRot() }, Enum.EasingStyle.Back)
		end
	end)
	local function setSelected(selected: boolean)
		if selected == lastSelected then return end
		lastSelected = selected
		HudStyle.tween(object, 0.15, { BackgroundTransparency = if selected then 0.86 else 1 })
		if guiObject2 then
			HudStyle.tween(guiObject2, 0.25, { Rotation = restRot() }, Enum.EasingStyle.Back)
		end
	end
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	return {
		holder = holder,
		button = instance,
		pop = pop,
		tile = instance,
		setSelected = setSelected,
		gui = gui,
		extras = extras,
	}
end

local options4 = { bg = Color3.fromRGB(8, 12, 18), bgT = 0.5, ring = Color3.new(1, 1, 1), ringT = 0.58 }
local options5 = {
	bg = Color3.fromRGB(255, 196, 54),
	bg2 = Color3.fromRGB(244, 136, 22),
	bgT = 0,
	ring = Color3.fromRGB(255, 236, 160),
	ringT = 0.1,
}
local function attentionWiggle(holder, instance, icon, value: number?)
	local rotation = icon.Rotation
	local TweenService = game:GetService("TweenService")
	local GuiService = game:GetService("GuiService")
	local function attention(): boolean
		return (tonumber(holder:GetAttribute("Attention")) or 0) > 0
	end
	local function bounceBadges()
		for _, guiObject in ipairs(holder:GetChildren()) do
			if guiObject:GetAttribute("AttentionBadge") and guiObject:IsA("GuiObject") and guiObject.Visible then
				local bounce = guiObject:FindFirstChild("Bounce")
				if bounce then
					TweenService:Create(bounce, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Scale = 1.22,
					}):Play()
					task.delay(
						0.12,
						function()
							TweenService:Create(
								bounce,
								TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
								{ Scale = 1 }
							):Play()
						end
					)
				end
			end
		end
	end
	task.spawn(function()
		task.wait(value or 3)
		local endTime = 0
		while icon.Parent and instance.Parent do
			local alwaysWiggle = holder:GetAttribute("AlwaysWiggle") == true
			local flag = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0

			if not alwaysWiggle and not attention() or flag then
				if not icon:GetAttribute("FxBusy") and icon.Rotation ~= rotation then
					TweenService:Create(icon, TweenInfo.new(0.15), { Rotation = rotation }):Play()
				end
				endTime = os.clock() + 0.4
				task.wait(0.2)
			elseif endTime > os.clock() then
				task.wait(0.1)
			else
				local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
				local reducedMotionEnabled = false
				pcall(function() reducedMotionEnabled = GuiService.ReducedMotionEnabled end)
				if
					screenGui
					and screenGui.Enabled
					and not holder:GetAttribute("Selected")
					and not reducedMotionEnabled
					and not icon:GetAttribute("FxBusy")
					and instance.AbsoluteSize.X > 0
				then
					if not alwaysWiggle then bounceBadges() end
					for _, v in ipairs({ { -8, 0.09 }, { 7, 0.13 }, { -4, 0.12 }, { 2, 0.1 }, { 0, 0.14 } }) do
						if not icon.Parent or icon:GetAttribute("FxBusy") or not alwaysWiggle and not attention() then
							break
						end
						TweenService:Create(
							icon,
							TweenInfo.new(v[2], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{
								Rotation = rotation + v[1],
							}
						):Play()
						task.wait(v[2])
					end
					if icon.Parent and not icon:GetAttribute("FxBusy") then
						TweenService:Create(icon, TweenInfo.new(0.1), { Rotation = rotation }):Play()
					end
				end
				endTime = os.clock() + (if alwaysWiggle then 8 + math.random() * 4 else 2 + math.random())
			end
		end
	end)
end
local function refTile(
	instance,
	xOffset: number,
	yOffset: number,
	p: number,
	name: string,
	p2: string,
	text: string?,
	data,
	value: number?
)
	local rounded = math.floor(p * 0.2)
	local holder = new("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(p, p),
		BackgroundTransparency = 1,
	}, instance)
	local pop = new("UIScale", { Name = "Selected" }, holder)
	local instance4 = new("TextButton", {
		Name = "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, holder)
	local scale = new("UIScale", { Name = "Press" }, instance4)
	local instance5 = new(
		"Frame",
		{ Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 },
		instance4
	)

	local object = new("Frame", {
		Name = "DropShadow",
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, instance5)
	HudStyle.corner(object, rounded)
	local shineParent = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = if data.bg2 then HudStyle.WHITE else data.bg,
		BackgroundTransparency = data.bgT,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, instance5)
	HudStyle.corner(shineParent, rounded)
	local object2
	if data.bg2 then
		object2 = new("UIGradient", { Rotation = 90, Color = ColorSequence.new(data.bg, data.bg2) }, shineParent)
	end
	new(
		"UIStroke",
		{ Name = "Outline", Thickness = 3.2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		shineParent
	)
	local object3 = new("Frame", {
		Name = "InnerRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, shineParent)
	HudStyle.corner(object3, rounded - 3)
	new(
		"UIStroke",
		{
			Name = "Rim",
			Thickness = 2.2,
			Color = data.ring,
			Transparency = data.ringT,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		object3
	)
	local object4 = new("Frame", {
		Name = "Hover",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = HudStyle.WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, shineParent)
	HudStyle.corner(object4, rounded)

	local v = if text then p * 0.94 else p * 0.86
	local icon = HudStyle.Icon(instance5, p2, {
		Position = UDim2.new(0.5, 0, if text then 0.4 else 0.5, 0),
		Size = UDim2.fromOffset(v, v),
		ZIndex = 6,
	})
	if text then
		local text2 = HudStyle.Text(instance5, {
			text = text, size = 24, ramp = HudStyle.Ramps.White, strokeT = 3.2, shadow = 1, anchor = Vector2.new(0.5, 0.5),
			position = UDim2.new(0.5, 0, 1, -p * 0.15), sizeU = UDim2.new(1, 8, 0, p * 0.32), name = "Label", z = 7,
		})
		text2.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 12 }, text2)
		local labelShadow = instance5:FindFirstChild("LabelShadow")
		if labelShadow then
			labelShadow.TextScaled = true
			new("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 12 }, labelShadow)
		end
	end
	instance4:SetAttribute("NoPressShade", true)
	UIFeedback.Bind(instance4, { scale = scale })
	local function hoverLook(flag: boolean)
		HudStyle.tween(object4, if flag then 0.1 else 0.14, { BackgroundTransparency = if flag then 0.86 else 1 })
		HudStyle.tween(pop, 0.14, { Scale = (flag and 1.04 or 1) * (holder:GetAttribute("Selected") and 1.08 or 1) })
	end
	instance4.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			hoverLook(true)
		end
	end)
	instance4.MouseLeave:Connect(function() hoverLook(false) end)
	if icon then attentionWiggle(holder, instance4, icon, value) end
	local lastSelected = false
	local function setSelected(selected: boolean)
		if selected == lastSelected then return end
		lastSelected = selected
		holder:SetAttribute("Selected", selected)
		HudStyle.tween(pop, 0.18, { Scale = if selected then 1.08 else 1 }, Enum.EasingStyle.Back)
		if object2 then
			local alpha = if selected then 0.18 else 0
			object2.Color = ColorSequence.new(data.bg:Lerp(color, alpha), data.bg2:Lerp(color, alpha))
		else
			HudStyle.tween(shineParent, 0.15, {
				BackgroundTransparency = if selected then data.bgT - 0.2 else data.bgT,
			})
		end
	end
	return {
		holder = holder,
		button = instance4,
		pop = pop,
		tile = instance4,
		shineParent = shineParent,
		icon = icon,
		setSelected = setSelected,
	}
end

local hasShopCart = HudAssets.Icons.ShopCart ~= nil
local v
local v2
local result2, result3, result4, result5

if hasShopCart then
	result3 = refTile(instance2, 53, 357, 86, "Shop", "ShopBasket", "Shop", options4, 3)
	result2 = refTile(instance2, 53, 455, 86, "Index", "IndexBook", "Index", options4, 8)

	local refTile2 = refTile(instance2, 53, 553, 86, "Quests", "Quests", "Quests", options4, 9)
	v = refTile2
	if refTile2.icon then iconFx(refTile2.button, refTile2.icon, options2) end
	local guiObject = new("Frame", {
		Name = "RewardBadge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Color3.fromRGB(236, 28, 40),
		Visible = false,
		ZIndex = 9,
	}, refTile2.holder)
	HudStyle.corner(guiObject)
	new("UIStroke", { Thickness = 2.6, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject)
	local guiObject2 = new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = HudStyle.FONT,
		TextSize = 18,
		TextColor3 = HudStyle.WHITE,
		Text = "1",
		ZIndex = 10,
	}, guiObject)
	new("UIStroke", { Thickness = 2, Color = color, LineJoinMode = Enum.LineJoinMode.Bevel }, guiObject2)
	local function sync()
		refTile2.holder.Visible = LocalPlayer:GetAttribute("QuestsOn") == true
		local questsClaimable = math.max(0, math.floor(tonumber(LocalPlayer:GetAttribute("QuestsClaimable")) or 0))
		setBadge(guiObject, guiObject2, questsClaimable, 26)
		refTile2.holder:SetAttribute("Attention", questsClaimable)
	end
	LocalPlayer:GetAttributeChangedSignal("QuestsOn"):Connect(sync)
	LocalPlayer:GetAttributeChangedSignal("QuestsClaimable"):Connect(sync)
	sync()
	refTile2.button.Activated:Connect(function()
		local questsController = script.Parent:FindFirstChild("QuestsController")
		local questsApi = questsController and questsController:FindFirstChild("QuestsApi")
		if questsApi and questsApi:IsA("BindableFunction") then
			task.spawn(function() questsApi:Invoke("Toggle") end)
		end
	end)

	local RunService = game:GetService("RunService")
	local RobuxShopConfig = require(Shared:WaitForChild("RobuxShopConfig"))
	local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))

	local options6 = { bg = Color3.fromRGB(10, 10, 22), bgT = 0.2, ring = Color3.new(1, 1, 1), ringT = 0.58 }
	local refTile3 = refTile(instance2, 53, 259, 86, "StarterPack", "Gift", "Starter Pack", options6, 10)
	v2 = refTile3
	local body = refTile3.holder:FindFirstChild("Body", true) or refTile3.holder
	if refTile3.icon then refTile3.icon.Visible = false end

	local object = new("Frame", {
		Name = "Bundle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(80.83999999999999, 80.83999999999999),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, body)
	local function rainbow(limit: number, p: number, value: number?, value2: number?): ColorSequence
		local colorSequenceKeypoints = {}
		for i = 0, limit do
			local time = i / limit
			table.insert(
				colorSequenceKeypoints,
				ColorSequenceKeypoint.new(time, Color3.fromHSV((time + p) % 1, value or 0.62, value2 or 1))
			)
		end
		return ColorSequence.new(colorSequenceKeypoints)
	end
	local object2 = new("ImageLabel", {
		Name = "Halo",
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Rays,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.08, 1.08),
		ImageTransparency = 0.45,
		ZIndex = 5,
	}, object)
	local object3 = new("UIGradient", { Color = rainbow(6, 0), Rotation = 0 }, object2)

	local list = {}
	local function img(image: string, position: UDim2, value: number, rotation: number, zIndex: number)
		local object4 = new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = UDim2.fromScale(value, value),
			Rotation = rotation,
			ZIndex = zIndex,
		}, object)
		table.insert(list, new("UIGradient", { Color = rainbow(6, #list * 0.17, 0.56), Rotation = 30 }, object4))
		return object4
	end

	local guiObject3 = new("ImageLabel", {
		Name = "SpearGlow",
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Glow,
		ImageColor3 = Color3.fromRGB(214, 186, 255),
		ImageTransparency = 0.18,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.52, 0.42),
		Size = UDim2.fromScale(0.95, 0.95),
		ZIndex = 5,
	}, object)
	img("rbxassetid://117669271733962", UDim2.fromScale(0.52, 0.42), 0.9, 28, 6)
	img(ShopFxAssets.Cash4, UDim2.fromScale(0.33, 0.66), 0.56, -8, 7)
	img("rbxassetid://129999605379344", UDim2.fromScale(0.64, 0.6), 0.42, 10, 7)
	img("rbxassetid://91888380548629", UDim2.fromScale(0.76, 0.7), 0.46, 14, 8)

	local innerRing = refTile3.holder:FindFirstChild("InnerRing", true)
	local rim = innerRing and innerRing:FindFirstChild("Rim")
	local object4
	if rim then
		rim.Color = Color3.new(1, 1, 1)
		rim.Transparency = 0
		rim.Thickness = 2.8
		object4 = new("UIGradient", { Color = rainbow(6, 0, 0.7), Rotation = 0 }, rim)
	end
	local label = body:FindFirstChild("Label")
	local uiGradient = if label then label:FindFirstChildOfClass("UIGradient") else nil
	if label and not uiGradient then uiGradient = new("UIGradient", {}, label) end

	local function onSale(): boolean
		return RobuxShopConfig.StarterPack.SaleEnabled == true
			or RunService:IsStudio() and ReplicatedStorage:GetAttribute("DebugStarterPack") == true
	end
	local lastVisible = false
	local renderSteppedConnection
	local object5 = new("UIScale", { Name = "Bounce" }, body)

	local startTime = os.clock()
	local done = false
	local function tip()
		if done or os.clock() - startTime < 25 or not LocalPlayer:GetAttribute("DataLoaded") then
			return
		end
		done = true
		local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
		local texts = {}
		for _, item in ipairs(RobuxShopConfig.StarterPack.Items or {}) do
			if item.Kind == "Creature" then
				table.insert(texts, "1 DRAGON")
			elseif item.Kind == "Essence" then
				table.insert(texts, NumberFormat.Abbreviate(tonumber(item.Amount) or 0) .. " ESSENCE")
			elseif item.Kind == "Money" then
				table.insert(texts, "$" .. NumberFormat.Abbreviate(tonumber(item.MinAmount) or 0) .. "+")
			elseif item.Kind == "Boost" then
				table.insert(texts, item.Boost == "Power" and "x2 POWER" or "x2 LUCK")
			elseif item.Kind == "VoidCharge" then
				table.insert(texts, tostring(item.Count) .. " VOID THROWS")
			end
		end
		local instance = new("Frame", {
			Name = "PackTip",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(1, 16, 0.5, 0),
			Size = UDim2.fromOffset(196, #texts * 20 + 24),
			BackgroundColor3 = Color3.fromRGB(18, 14, 32),
			BackgroundTransparency = 0.08,
			ZIndex = 20,
		}, refTile3.holder)
		new("UICorner", { CornerRadius = UDim.new(0, 14) }, instance)
		local object = new(
			"UIStroke",
			{ Thickness = 2.5, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			instance
		)
		new("UIGradient", { Color = rainbow(6, 0, 0.6) }, object)
		for i, text in ipairs(texts) do
			local object6 = new("TextLabel", {
				BackgroundTransparency = 1,
				Font = Enum.Font.FredokaOne,
				Text = text,
				TextSize = 18,
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(14, 12 + 20 * (i - 1)),
				Size = UDim2.new(1, -20, 0, 20),
				ZIndex = 21,
			}, instance)
			new("UIStroke", { Thickness = 2, Color = Color3.fromRGB(18, 18, 22) }, object6)
		end
		local instance4 = new("UIScale", { Scale = 0.01 }, instance)
		game:GetService("TweenService"):Create(instance4, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
			Scale = 1,
		}):Play()
		task.delay(9, function()
			if not instance.Parent then return end
			local tween = game:GetService("TweenService")
				:Create(instance4, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Scale = 0.01,
				})
			tween.Completed:Once(function() instance:Destroy() end)
			tween:Play()
		end)
	end
	local function sync2()
		local visible = onSale()
			and LocalPlayer:GetAttribute("StarterPackOwned") ~= true
			and LocalPlayer:GetAttribute("StarterPackEligible") == true
			and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0

		refTile3.holder.Visible = visible
		if visible == lastVisible then return end
		lastVisible = visible
		if visible then tip() end
		if visible and not renderSteppedConnection then
			local startTime = os.clock()
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local elapsed = os.clock() - startTime
				if object4 then object4.Rotation = elapsed * 90 % 360 end
				object3.Rotation = -(elapsed * 40) % 360
				object2.Rotation = elapsed * 14 % 360
				guiObject3.ImageTransparency = math.sin(elapsed * 2.4) * 0.12 + 0.18
				if uiGradient then uiGradient.Color = rainbow(6, elapsed * 0.22 % 1, 0.55) end
				for i, item in ipairs(list) do
					item.Rotation = (30 + elapsed * 70 + i * 50) % 360
				end

				local v = elapsed % 3 / 0.55
				if v < 1 then
					local sin = math.sin(math.pi * math.min(v / 0.7, 1))
					local sin2 = if v > 0.7 then math.sin(math.pi * (v - 0.7) / 0.3) else 0
					object5.Scale = sin * 0.09 + 1 - sin2 * 0.04
					object.Position = UDim2.fromScale(0.5, 0.4 - sin * 0.06)
				else
					object5.Scale = 1
					object.Position = UDim2.fromScale(0.5, 0.4)
				end
			end)
		elseif not visible and renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end
	LocalPlayer:GetAttributeChangedSignal("StarterPackOwned"):Connect(sync2)
	LocalPlayer:GetAttributeChangedSignal("StarterPackEligible"):Connect(sync2)
	LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(sync2)

	ReplicatedStorage:GetAttributeChangedSignal("DebugStarterPack"):Connect(sync2)
	sync2()
	refTile3.button.Activated:Connect(function()
		local starterPackController = script.Parent:FindFirstChild("StarterPackController")
		local starterPackApi = starterPackController and starterPackController:FindFirstChild("StarterPackApi")
		if starterPackApi and starterPackApi:IsA("BindableFunction") then
			task.spawn(function() starterPackApi:Invoke("Toggle") end)
		end
	end)

	result3.holder:SetAttribute("AlwaysWiggle", true)

	result4 = refTile(instance3, 87, 383, 86, "Animals", "Paw", nil, options5, 6)
	if result4.icon then result4.icon.Size = UDim2.fromOffset(77.4, 77.4) end

	local refTile4 = refTile(instance3, 87, 285, 86, "Trophy", "Trophy", nil, options4, 11)
	if refTile4.icon then iconFx(refTile4.button, refTile4.icon, options2) end
	local guiObject4 = new("Frame", {
		Name = "RewardBadge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Color3.fromRGB(236, 28, 40),
		Visible = false,
		ZIndex = 9,
	}, refTile4.holder)
	HudStyle.corner(guiObject4)
	new("UIStroke", { Thickness = 2.6, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject4)
	local guiObject5 = new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = HudStyle.FONT,
		TextSize = 18,
		TextColor3 = HudStyle.WHITE,
		Text = "1",
		ZIndex = 10,
	}, guiObject4)
	new("UIStroke", { Thickness = 2, Color = color, LineJoinMode = Enum.LineJoinMode.Bevel }, guiObject5)
	local function showBadge()
		local achievementsClaimable = math.max(
			0,
			math.floor(tonumber(LocalPlayer:GetAttribute("AchievementsClaimable")) or 0)
		)
		setBadge(guiObject4, guiObject5, achievementsClaimable, 26)
		refTile4.holder:SetAttribute("Attention", achievementsClaimable)
	end
	LocalPlayer:GetAttributeChangedSignal("AchievementsClaimable"):Connect(showBadge)
	showBadge()
	refTile4.button.Activated:Connect(function()
		local titlesController = script.Parent:FindFirstChild("TitlesController")
		local titlesApi = titlesController and titlesController:FindFirstChild("TitlesApi")
		if titlesApi then titlesApi:Invoke("Toggle") end
	end)

	result5 = topbarSettings()
	if result3.icon then iconFx(result3.button, result3.icon, options) end
	if result2.icon then iconFx(result2.button, result2.icon, options2) end
	if result4.icon then iconFx(result4.button, result4.icon, options3) end
else
	result2 = button(
		instance2, 62, 340, "Index", Images.IndexButton, "Index", HudStyle.Ramps.White, Color3.fromRGB(70, 160, 255),
		"Index"
	)
	result3 = button(
		instance2, 62, 454, "Shop", Images.ShopButton, "Shop", HudStyle.Ramps.Gold, Color3.fromRGB(255, 196, 52),
		"Shop"
	)
	result4 = button(
		instance3, 78, 386, "Animals", nil, "Animals", HudStyle.Ramps.Orange, Color3.fromRGB(255, 138, 40), "Paw"
	)
	result5 = button(
		instance3, 93, 293, "Settings", nil, nil, HudStyle.Ramps.White, Color3.fromRGB(150, 170, 210), "Settings", 62
	)
end

task.spawn(function()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	local extras = result5 and result5.extras or {}
	for _, childNames in ipairs({
		{ result2, "PetIndexGui" }, { result3, "RobuxShopGui" }, { result5, "SettingsPanel" },
		{ result4, "CreaturePanelGui" }, { nil, "SpearShopGui" },
		{ extras.backpack, "AnimalsGui" }, { extras.daily, "DailyRewardsGui" }, { extras.log, "UpdateLogGui" },
		{ v, "QuestsGui" }, { v2, "StarterPackGui" },
	}) do
		local childName, childName2 = childNames[1], childNames[2]
		if childName and childName.setSelected then
			task.spawn(function()
				local child = playerGui:WaitForChild(childName2, math.huge)
				if not child then return end
				local function sync()
					childName.setSelected(child.Enabled)
				end
				child:GetPropertyChangedSignal("Enabled"):Connect(sync)
				sync()
			end)
		end
	end
end)

local guiObject = new("Frame", {
	Name = "NewBadge",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -2, 0, 4),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = Color3.fromRGB(236, 28, 40),
	Visible = false,
	ZIndex = 9,
}, result2.holder)
HudStyle.corner(guiObject)
new("UIStroke", { Thickness = 2.6, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject)
local guiObject2 = new("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = HudStyle.FONT,
	TextSize = 19,
	TextColor3 = HudStyle.WHITE,
	Text = "1",
	ZIndex = 10,
}, guiObject)
new("UIStroke", { Thickness = 2, Color = color, LineJoinMode = Enum.LineJoinMode.Bevel }, guiObject2)

local guiObject3 = new("Frame", {
	Name = "NewDot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -4, 0, 6),
	Size = UDim2.fromOffset(18, 18),
	BackgroundColor3 = Color3.fromRGB(255, 206, 60),
	Visible = false,
	ZIndex = 9,
}, result2.holder)
HudStyle.corner(guiObject3)
new("UIStroke", { Thickness = 2.6, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject3)
guiObject3:SetAttribute("AttentionBadge", true)
new("UIScale", { Name = "Bounce" }, guiObject3)
local count = 0
local function show()
	local indexClaimable = math.max(0, math.floor(LocalPlayer:GetAttribute("IndexClaimable") or 0))
	setBadge(guiObject, guiObject2, indexClaimable + count, 28)
	guiObject3.Visible = false

	result2.holder:SetAttribute("Attention", indexClaimable + (if indexClaimable <= 0 then count else 0))
end
LocalPlayer:GetAttributeChangedSignal("IndexClaimable"):Connect(function() show() end)
show()
task.spawn(function()
	local discoveredPets = LocalPlayer:WaitForChild("DiscoveredPets", math.huge)

	local flag = false
	task.spawn(function()
		while LocalPlayer:GetAttribute("DataLoaded") ~= true do
			task.wait(0.5)
		end
		task.wait(3)
		flag = true
	end)
	discoveredPets.ChildAdded:Connect(function()
		if flag then
			count += 1
			show()
		end
	end)

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local function hookGui(screenGui)
		if screenGui.Name ~= "PetIndexGui" or not screenGui:IsA("ScreenGui") then return end
		screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if screenGui.Enabled then
				count = 0
				show()
			end
		end)
	end
	for _, child in ipairs(playerGui:GetChildren()) do
		hookGui(child)
	end
	playerGui.ChildAdded:Connect(hookGui)
end)

local parent = script.Parent
local function api(childName: string, childName2: string): Instance?
	local child = parent:FindFirstChild(childName)
	return child and child:FindFirstChild(childName2)
end

local function closeSettings()
	local settingsApi = api("SettingsController", "SettingsApi")
	if settingsApi then settingsApi:Invoke("Close") end
end
local function closeAnimals()
	local animalsApi = api("AnimalsInventoryController", "AnimalsApi")
	if animalsApi then animalsApi:Invoke("Close") end
	closeSettings()
end
result2.button.Activated:Connect(function()
	closeAnimals()
	for _, v in ipairs({ { "SpearShopController", "SpearShopApi" }, { "RobuxShopController", "RobuxShopApi" } }) do
		local result = api(v[1], v[2])
		if result then result:Invoke("Close") end
	end
	local petIndexApi = api("PetIndexController", "PetIndexApi")
	if petIndexApi then petIndexApi:Invoke("Toggle") end
end)
result3.button.Activated:Connect(function()
	local petIndexApi = api("PetIndexController", "PetIndexApi")
	if petIndexApi then petIndexApi:Invoke("Close") end
	closeAnimals()
	local spearShopApi = api("SpearShopController", "SpearShopApi")
	if spearShopApi then spearShopApi:Invoke("Close") end
	local robuxShopApi = api("RobuxShopController", "RobuxShopApi")
	if robuxShopApi then robuxShopApi:Invoke("Toggle") end
end)

local debounce = false
local function note(p, text: string)
	if debounce then return end
	debounce = true
	local instance = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, -6, 0.5, 0),
		Size = UDim2.fromOffset(190, 46),
		BackgroundColor3 = HudStyle.WHITE,
		ZIndex = 20,
	}, p.holder)
	HudStyle.corner(instance)
	HudStyle.vgrad(instance, Color3.fromRGB(46, 52, 74), Color3.fromRGB(24, 26, 40))
	HudStyle.stroke(instance, 3, HudStyle.INK, true)
	local object = new("UIScale", { Scale = 0.3 }, instance)
	HudStyle.Text(instance, { text = text, size = 24, ramp = HudStyle.Ramps.Orange, strokeT = 2.8, shadow = 2, z = 21 })
	HudStyle.tween(object, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(2.4, function()
		HudStyle.tween(object, 0.15, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.16, function()
			instance:Destroy()
			debounce = false
		end)
	end)
end

result4.button.Activated:Connect(function()
	closeSettings()
	local creaturePanelApi = api("CreaturePanelController", "CreaturePanelApi")
	if creaturePanelApi then
		creaturePanelApi:Invoke("Toggle")
	else
		note(result4, "Loading...")
	end
end)
if result5 and result5.extras then
	result5.extras.backpack.button.Activated:Connect(function()
		closeSettings()
		local animalsApi = api("AnimalsInventoryController", "AnimalsApi")
		if animalsApi then task.spawn(function() animalsApi:Invoke("Toggle") end) end
	end)
	result5.extras.log.button.Activated:Connect(function()
		closeSettings()
		local updateLogApi = api("UpdateLogController", "UpdateLogApi")
		if updateLogApi then task.spawn(function() updateLogApi:Invoke("Toggle") end) end
	end)
	result5.extras.daily.button.Activated:Connect(function()
		closeSettings()
		local dailyRewardsApi = api("DailyRewardsController", "DailyRewardsApi")
		if dailyRewardsApi then task.spawn(function() dailyRewardsApi:Invoke("Toggle") end) end
	end)
end
result5.button.Activated:Connect(function()
	local animalsApi = api("AnimalsInventoryController", "AnimalsApi")
	if animalsApi then animalsApi:Invoke("Close") end
	for _, v in ipairs({
		{ "PetIndexController", "PetIndexApi" },
		{ "SpearShopController", "SpearShopApi" },
		{ "RobuxShopController", "RobuxShopApi" },
	}) do
		local result = api(v[1], v[2])
		if result then result:Invoke("Close") end
	end
	local settingsApi = api("SettingsController", "SettingsApi")
	if settingsApi then
		settingsApi:Invoke("Toggle")
	else
		note(result5, "Loading...")
	end
end)

local list = {
	{ gui = "AnimalsGui", ctrl = "AnimalsInventoryController", api = "AnimalsApi" },
	{ gui = "PetIndexGui", ctrl = "PetIndexController", api = "PetIndexApi" },
	{ gui = "SpearShopGui", ctrl = "SpearShopController", api = "SpearShopApi" },
	{ gui = "RobuxShopGui", ctrl = "RobuxShopController", api = "RobuxShopApi" },
	{ gui = "SettingsPanel", ctrl = "SettingsController", api = "SettingsApi" },
	{ gui = "LuckySpinGui", ctrl = "LuckySpinUIController", api = "LuckySpinUIApi" },
	{ gui = "TitlesGui", ctrl = "TitlesController", api = "TitlesApi" },
	{ gui = "SellGui", ctrl = "SellController", api = "SellApi" },
	{ gui = "ThrowPowerGui", ctrl = "ThrowPowerController", api = "ThrowPowerApi" },
	{ gui = "CommunityChestGui", ctrl = "CommunityChestController", api = "CommunityChestApi" },

	{ gui = "DailyRewardsGui", ctrl = "DailyRewardsController", api = "DailyRewardsApi" },
	{ gui = "CreaturePanelGui", ctrl = "CreaturePanelController", api = "CreaturePanelApi", keepNav = true },
	{ gui = "HunterGuildGui", ctrl = "HunterGuildController", api = "HunterGuildApi" },
	{ gui = "QuestsGui", ctrl = "QuestsController", api = "QuestsApi" },
	{ gui = "UpdateLogGui", ctrl = "UpdateLogController", api = "UpdateLogApi" },

	{ gui = "OfflineCashGui", ctrl = "OfflineIncomeController", api = "", navOnly = true, fullHide = true },
}

local guiSet = { TitlesGui = true, SettingsPanel = true, ThrowPowerGui = true, CreaturePanelGui = true }
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local displayOrder = instance.DisplayOrder

local TweenService = game:GetService("TweenService")
local positionsByGuiObject = {}
local positionsByGuiObject2 = {}
local lastNavHidden = false
local count2 = 0

local function rightSlide(instance)
	local position = instance.Position
	local lastValue = false
	local currentTween
	return function(flag: boolean, flag2: boolean)
		if lastValue == flag then return end
		lastValue = flag
		if currentTween then
			currentTween:Cancel()
			currentTween = nil
		end
		local position2
		if flag then
			position2 = UDim2.new(1, math.max(360, instance.AbsoluteSize.X + 50), position.Y.Scale, position.Y.Offset)
		else
			position2 = position
		end
		if reducedMotion() then
			instance.Position = position2
		else
			local tweenInfo
			if flag2 then
				tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			else
				tweenInfo = TweenInfo.new(
					if flag then 0.15 else 0.18,
					Enum.EasingStyle.Quad,
					if flag then Enum.EasingDirection.In else Enum.EasingDirection.Out
				)
			end
			local tween = TweenService:Create(instance, tweenInfo, { Position = position2 })
			currentTween = tween
			tween:Play()
		end
	end
end

local fn = rightSlide(instance3)

local function drawerOpen(): boolean
	return PlayerGui:GetAttribute("CreaturePanelOpen") == true
end
PlayerGui:GetAttributeChangedSignal("CreaturePanelOpen"):Connect(function()
	fn(lastNavHidden or drawerOpen(), true)
end)
fn(drawerOpen(), true)

local function watchEggToggle(child)
	if child.Name ~= "EggHuntAdminPanel" then return end
	local eggHuntToggle = child:WaitForChild("EggHuntToggle", 10)
	if not eggHuntToggle or not eggHuntToggle:IsA("GuiObject") then return end
	local fn = rightSlide(eggHuntToggle)
	local creaturePanelOpenChangedConnection = PlayerGui:GetAttributeChangedSignal("CreaturePanelOpen")
		:Connect(function()
			fn(drawerOpen(), true)
		end)
	eggHuntToggle.Destroying:Once(function() creaturePanelOpenChangedConnection:Disconnect() end)
	fn(drawerOpen(), true)
end
PlayerGui.ChildAdded:Connect(watchEggToggle)
local EggHuntAdminPanel = PlayerGui:FindFirstChild("EggHuntAdminPanel")
if EggHuntAdminPanel then task.spawn(watchEggToggle, EggHuntAdminPanel) end
local function navItems()
	local guiObjects = {}
	for _, guiObject in ipairs(instance:GetChildren()) do
		if guiObject ~= instance3 and guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		end
	end

	return guiObjects
end
local positionsByGuiObject3 = {}
local lastAway = false
local count3 = 0
local function setHotbarHidden(away: boolean)
	if away == lastAway then return end
	lastAway = away
	count3 += 1
	local thisCount = count3
	local quickInventory = PlayerGui:FindFirstChild("QuickInventory")
	if not quickInventory then return end
	quickInventory:SetAttribute("Away", away)
	if away then
		for _, guiObject in ipairs(quickInventory:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				local position = positionsByGuiObject3[guiObject] or guiObject.Position
				positionsByGuiObject3[guiObject] = position
				TweenService:Create(guiObject, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = position + UDim2.fromOffset(0, guiObject.AbsoluteSize.Y + 60),
				}):Play()
			end
		end
	else
		for instance, position in pairs(positionsByGuiObject3) do
			if instance.Parent then
				TweenService:Create(instance, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = position,
				}):Play()
			end
		end
		task.delay(0.2, function()
			if count3 == thisCount and not lastAway then table.clear(positionsByGuiObject3) end
		end)
	end
end
local function setNavHidden(navHidden: boolean)
	if navHidden == lastNavHidden then return end
	lastNavHidden = navHidden
	fn(navHidden or drawerOpen(), false)
	count2 += 1
	local thisCount = count2
	instance:SetAttribute("NavHidden", navHidden)
	if navHidden then
		for _, guiObject in ipairs(navItems()) do
			local position = positionsByGuiObject[guiObject] or guiObject.Position
			positionsByGuiObject[guiObject] = position
			local screenGui = guiObject:FindFirstAncestorOfClass("ScreenGui")

			local udim
			if screenGui and screenGui.Name == "QuickInventory" then
				udim = UDim2.fromOffset(0, guiObject.AbsoluteSize.Y + 60)
			elseif guiObject.AnchorPoint.X >= 0.5 and position.X.Scale >= 0.5 then
				udim = UDim2.fromOffset(guiObject.AbsoluteSize.X + 40, 0)
			else
				udim = UDim2.fromOffset(-(guiObject.AbsoluteSize.X + 40), 0)
			end

			TweenService:Create(guiObject, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = position + udim,
			}):Play()
			positionsByGuiObject2[guiObject] = position + udim
		end
	else
		for instance4, position in pairs(positionsByGuiObject) do
			if instance4.Parent then
				TweenService:Create(instance4, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = position,
				}):Play()
			end
		end
		task.delay(0.2, function()
			if count2 == thisCount and not lastNavHidden then table.clear(positionsByGuiObject) end
		end)
	end
end

local count4 = 0
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	count4 += 1
	local thisCount = count4
	task.wait(0.4)
	if thisCount ~= count4 or not lastNavHidden then return end
	for _, v in ipairs(navItems()) do
		if positionsByGuiObject2[v] and v.Position ~= positionsByGuiObject2[v] then
			positionsByGuiObject[v] = nil
		elseif positionsByGuiObject[v] then
			v.Position = positionsByGuiObject[v]
		end
	end
	lastNavHidden = false
	setNavHidden(true)
end)

local function updateNav()
	local flag = false
	for _, item in ipairs(list) do
		local screenGui = not item.fullHide and not item.keepNav and PlayerGui:FindFirstChild(item.gui)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then flag = true end
	end
	setNavHidden(flag)
	local animalsGui = PlayerGui:FindFirstChild("AnimalsGui")
	setHotbarHidden(flag and not (animalsGui and animalsGui:IsA("ScreenGui") and animalsGui.Enabled))
end

local nameSet = {
	MainHUD = true,
	SettingsTopbar = true,
	CurrencyHUD = true,
	QuickInventory = true,
	GlobalRankHUD = true,
	LevelHUD = true,
	LuckChargesHUD = true,
	MachineUpgrade = true,
	TrainingPopups = true,
}

local screenGuis = {}
local flag = false
local function hideOne(screenGui)
	if flag and nameSet[screenGui.Name] and screenGui:IsA("ScreenGui") and screenGui.Enabled then
		screenGui.Enabled = false
		if not table.find(screenGuis, screenGui) then table.insert(screenGuis, screenGui) end
	end
end
local function updateFull()
	local _offlineCashGui = PlayerGui:FindFirstChild("OfflineCashGui")

	if flag == false then return end
	flag = false

	for _, item in ipairs(screenGuis) do
		if
			item.Parent
			and not item.Enabled
			and (
				item ~= instance
				or LocalPlayer:GetAttribute("IsThrowing") ~= true
					and LocalPlayer:GetAttribute("InThrowCinematic") ~= true
			)
		then
			item.Enabled = true
		end
	end
	table.clear(screenGuis)
end
local function watchFull(screenGui)
	if not nameSet[screenGui.Name] or not screenGui:IsA("ScreenGui") then return end
	hideOne(screenGui)
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		hideOne(screenGui)
	end)
end
for _, child in ipairs(PlayerGui:GetChildren()) do
	watchFull(child)
end
PlayerGui.ChildAdded:Connect(function(screenGui)
	watchFull(screenGui)
	if screenGui.Name == "OfflineCashGui" and screenGui:IsA("ScreenGui") then
		screenGui:GetPropertyChangedSignal("Enabled"):Connect(updateFull)
		updateFull()
	end
end)

local OfflineCashGui = PlayerGui:FindFirstChild("OfflineCashGui")
if OfflineCashGui and OfflineCashGui:IsA("ScreenGui") then
	OfflineCashGui:GetPropertyChangedSignal("Enabled"):Connect(updateFull)
end

LocalPlayer:GetAttributeChangedSignal("WelcomeBackHold"):Connect(updateFull)
task.defer(updateFull)
local function raise()
	local flag = false
	for _, item in ipairs(list) do
		local screenGui = PlayerGui:FindFirstChild(item.gui)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled and not guiSet[item.gui] then
			flag = true
		end
	end
	instance.DisplayOrder = if flag then 10 else displayOrder

	local currencyHUD = PlayerGui:FindFirstChild("CurrencyHUD")
	if currencyHUD and currencyHUD:IsA("ScreenGui") then
		if currencyHUD:GetAttribute("BaseOrder") == nil then
			currencyHUD:SetAttribute("BaseOrder", currencyHUD.DisplayOrder)
		end

		local viewportSize = workspace.CurrentCamera.ViewportSize
		local flag2 = viewportSize.Y < 520 or viewportSize.X < viewportSize.Y * 1.5
		currencyHUD.DisplayOrder = if flag and not flag2 then 10 else currencyHUD:GetAttribute("BaseOrder")
	end
end
local function watch(item)
	task.spawn(function()
		local child = PlayerGui:WaitForChild(item.gui, math.huge)
		child:GetPropertyChangedSignal("Enabled"):Connect(function()
			raise()
			updateNav()
			if not child.Enabled or item.navOnly then return end
			for _, item2 in ipairs(list) do
				local playerGuiChild = item2 ~= item and not item2.navOnly and PlayerGui:FindFirstChild(item2.gui)
				if playerGuiChild and playerGuiChild.Enabled then
					local result = api(item2.ctrl, item2.api)
					if result then
						task.spawn(function() pcall(function() result:Invoke("Close") end) end)
					end
				end
			end
		end)
	end)
end
for _, item in ipairs(list) do
	watch(item)
end
task.defer(updateNav)

task.spawn(function()
	local discoveredPets = LocalPlayer:WaitForChild("DiscoveredPets", math.huge)
	discoveredPets.ChildAdded:Connect(function()
		result2.pop.Scale = 1.15
		HudStyle.tween(result2.pop, 0.4, { Scale = 1 }, Enum.EasingStyle.Elastic)
	end)
end)

local function refreshVisible()
	instance.Enabled = LocalPlayer:GetAttribute("IsThrowing") ~= true
		and LocalPlayer:GetAttribute("InThrowCinematic") ~= true
	if result5 and result5.gui then result5.gui.Enabled = instance.Enabled end
end
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(refreshVisible)
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(refreshVisible)

instance.Parent = LocalPlayer:WaitForChild("PlayerGui")
task.spawn(function()
	game:GetService("ContentProvider"):PreloadAsync({ instance })
end)

-- Functions the bytecode holds but nothing creates:
do
	local v3, fn2 -- captured from code that is gone
	local function unused()
		if not v3 then fn2() end
	end

	local function unused2()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("AttentionBadge"))
	end

	local instance4, v4 -- captured from code that is gone
	local function syncNew()
		local newSpears = instance4:GetAttribute("NewSpears")
		local flag = type(newSpears) == "string" and newSpears ~= ""
		v4.Set(flag);
		(nil).holder:SetAttribute("Attention", if flag then 1 else 0)
	end

	local guiObject4, v5, v6 -- captured from code that is gone
	local function unused3()
		task.wait(2.5)
		while guiObject4.Parent do
			local screenGui = guiObject4:FindFirstAncestorWhichIsA("ScreenGui")
			if screenGui and screenGui.Enabled and guiObject4.AbsoluteSize.X > 0 then
				v5.Position = UDim2.new(-0.4, 0, 0, 0)
				v6.tween(
					v5,
					0.75,
					{ Position = UDim2.new(1.4, 0, 0, 0) },
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				)
			end
			task.wait(4.8)
		end
	end

	local instance5 -- captured from code that is gone
	local function unused4()
		local petIndexController = instance5:FindFirstChild("PetIndexController")
		local petIndexApi = petIndexController and petIndexController:FindFirstChild("PetIndexApi")

		if petIndexApi then petIndexApi:Invoke("Close") end

		local animalsInventoryController = instance5:FindFirstChild("AnimalsInventoryController")
		local animalsApi = animalsInventoryController and animalsInventoryController:FindFirstChild("AnimalsApi")

		if animalsApi then animalsApi:Invoke("Close") end

		local settingsController = instance5:FindFirstChild("SettingsController")
		local settingsApi = settingsController and settingsController:FindFirstChild("SettingsApi")

		if settingsApi then settingsApi:Invoke("Close") end

		local robuxShopController = instance5:FindFirstChild("RobuxShopController")
		local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")

		if robuxShopApi then robuxShopApi:Invoke("Close") end

		local spearShopController = instance5:FindFirstChild("SpearShopController")
		local spearShopApi = spearShopController and spearShopController:FindFirstChild("SpearShopApi")

		if spearShopApi then spearShopApi:Invoke("Toggle") end
	end
end