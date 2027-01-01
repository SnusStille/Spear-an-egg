local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local WindowDoor = require(Shared:WaitForChild("WindowDoor"))
WindowDoor.Wait(script, "RobuxShopApi")
local v = {
	Active = function(): boolean
		return false
	end,
	Config = { Format = tostring },
}
local RobuxShopConfig = require(Shared:WaitForChild("RobuxShopConfig"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local Icons = HudAssets.Icons

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(22, 20, 32)
local fromRGB = Color3.fromRGB
local black = Color3.new(0, 0, 0)

local yOffset = UIKit.P(580, 500)

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, fromRGB(255, 80, 110)), ColorSequenceKeypoint.new(0.2, fromRGB(255, 170, 50)),
	ColorSequenceKeypoint.new(0.4, fromRGB(255, 235, 70)), ColorSequenceKeypoint.new(0.6, fromRGB(80, 225, 110)),
	ColorSequenceKeypoint.new(0.8, fromRGB(70, 170, 255)), ColorSequenceKeypoint.new(1, fromRGB(190, 100, 255)),
})

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function corner(parent, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function stroke(parent, thickness: number, color2: Color3?, flag: boolean?)
	return new("UIStroke", {
		Thickness = thickness,
		Color = color2 or color,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if flag then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	}, parent)
end
local function grad(parent, list, rotation: number?)
	local colorSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], item[2]))
	end

	return new("UIGradient", { Color = ColorSequence.new(colorSequenceKeypoints), Rotation = rotation or 90 }, parent)
end
local function vgrad(parent, color: Color3, color2: Color3, rotation: number?)
	return new("UIGradient", { Color = ColorSequence.new(color, color2), Rotation = rotation or 90 }, parent)
end
local function text(parent, text2: string, textSize: number, textColor: Color3?, thickness: number?, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text2,
		TextSize = textSize,
		TextColor3 = textColor or white,
	}, parent)
	if thickness and thickness > 0 then stroke(textLabel, thickness) end
	if items then
		for k, item in pairs(items) do
			textLabel[k] = item
		end
	end
	return textLabel
end
local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function img(parent, image: string, p, position: UDim2, items)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit,
		Size = if typeof(p) == "UDim2" then p else UDim2.fromOffset(p, p), Position = position, AnchorPoint = Vector2.new(0.5, 0.5),
	}, parent)
	if items then
		for k, item in pairs(items) do
			imageLabel[k] = item
		end
	end
	return imageLabel
end
local function icon(textButton, key: string, p: number, position: UDim2, items)
	return img(textButton, Icons[key] or "", p, position, items)
end

local list = {}
local guiObjects = {}
local guiObject
local function animate(fn)
	table.insert(list, fn)
	if guiObject then guiObjects[#list] = guiObject end
end

local function gloss(parent, offset: number, value: number?, zIndex: number?)
	local frame = new("Frame", {
		Name = "Gloss",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex or 2,
		Active = false,
	}, parent)
	corner(frame, offset)
	local value2 = value or 0.62
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value2), NumberSequenceKeypoint.new(0.42, math.min(1, value2 + 0.3)),
			NumberSequenceKeypoint.new(0.47, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame)
	return frame
end

local function rim(parent, p: number, transparency: number?, value: number?)
	local v = value or 3
	local frame = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(v, v),
		Size = UDim2.new(1, -v * 2, 1, -v * 2),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Active = false,
	}, parent)
	corner(frame, math.max(0, p - v))
	local stroke2 = stroke(frame, 2, white, true)
	stroke2.Transparency = transparency or 0.55
	return frame
end

local function shine(parent, offset: number, p: number, p2: number, value: number?)
	local frame = new("Frame", {
		Name = "Shine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 4,
		Active = false,
	}, parent)
	corner(frame, offset)
	local uiGradient = new("UIGradient", {
		Rotation = 20,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, value or 0.45),
			NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
		}),
		Offset = Vector2.new(-1, 0),
	}, frame)
	animate(function(x)
		local ratio = (x + p2) % p / p
		local x2 = math.clamp(ratio / 0.35, 0, 1) * 2 + -1
		uiGradient.Offset = Vector2.new(x2, 0)
	end)
	return frame
end

local function rays(parent, position: UDim2, p: number, p2: number, imageTransparency: number?, imageColor: Color3?)
	local imageLabel = img(parent, ShopFxAssets.Glow, p * 0.72, position, {
		ImageTransparency = math.max(0, (imageTransparency or 0.45) - 0.15),
		ImageColor3 = imageColor or white,
		ZIndex = 1,
	})
	local imageLabel2 = img(parent, ShopFxAssets.Rays, p, position, {
		ImageTransparency = imageTransparency or 0.45,
		ImageColor3 = imageColor or white,
		ZIndex = 1,
	})
	local v = math.random() * 360
	animate(function(x) imageLabel2.Rotation = v + x * p2 end)
	return imageLabel2, imageLabel
end

local function sparkle(parent, position: UDim2, p: number, imageColor: Color3?, p2: number?)
	local imageLabel = img(parent, ShopFxAssets.Sparkle, p, position, { ImageColor3 = imageColor or white, ZIndex = 6 })
	local v = p2 or math.random() * 6
	local uiScale = new("UIScale", {}, imageLabel)
	animate(function(x)
		local v2 = math.sin(x * 2.6 + v) * 0.5 + 0.5
		uiScale.Scale = v2 * 0.65 + 0.45
		imageLabel.ImageTransparency = 0.75 - v2 * 0.75
		imageLabel.Rotation = math.sin(x * 0.8 + v) * 18
	end)
	return imageLabel
end

local function smoothPos(p, vector: UDim2, xOffset: number, yOffset: number)
	local parent = p.Parent
	if parent and parent:IsA("GuiObject") then
		local size = parent.Size
		local offset = size.X.Offset
		local offset2 = size.Y.Offset
		if size.X.Scale == 0 and size.Y.Scale == 0 and offset > 0 and offset2 > 0 then
			return UDim2.fromScale(
				vector.X.Scale + (vector.X.Offset + xOffset) / offset,
				vector.Y.Scale + (vector.Y.Offset + yOffset) / offset2
			)
		end
	end
	return vector + UDim2.fromOffset(xOffset, yOffset)
end
local udim = UDim2.new()

local function wobble(state, p: number, p2: number, p3: number)
	local position = state.Position
	animate(function(x)
		state.Rotation = math.sin(x * 2.1 + p3) * p
		state.Position = smoothPos(state, position, 0, math.sin(x * 1.7 + p3) * p2)
	end)
end

local function studs(p, p2: number, p3: number, p4: number)
	local studs2 = UIKit.studs(p, p2, p3, p4)
	studs2.Active = false
	return studs2
end
local function mouseHover(): boolean
	if not UserInputService.MouseEnabled then return false end
	local lastInputType = UserInputService:GetLastInputType()
	return lastInputType ~= Enum.UserInputType.Touch and lastInputType.Name:find("Gamepad") == nil
end

local function bandSeq(value: number, p: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5 - p, 1), NumberSequenceKeypoint.new(
			0.5 - p * 0.4,
			math.min(1, value + 0.25)
		),
		NumberSequenceKeypoint.new(0.5, value), NumberSequenceKeypoint.new(p * 0.4 + 0.5, math.min(1, value + 0.25)), NumberSequenceKeypoint.new(p + 0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
end
local function sweep(
	parent,
	offset: number,
	p: number,
	p2: number,
	value: number,
	color,
	value2: number?,
	zIndex: number?
)
	local frame = new("Frame", {
		Name = "Sweep",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex or 4,
		Active = false,
	}, parent)
	if offset > 0 then
		corner(frame, offset)
	end

	local uiGradient = new("UIGradient", {
		Rotation = 22,
		Color = color or ColorSequence.new(white),
		Offset = Vector2.new(-1.2, 0),
		Transparency = bandSeq(value, value2 or 0.1),
	}, frame)
	animate(function(x)
		local ratio = (x + p2) % p / p
		uiGradient.Offset = Vector2.new(math.clamp(ratio / 0.3, 0, 1) * 2.4 + -1.2, 0)
	end)
	return frame
end
local colorSequence2 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, fromRGB(255, 214, 110)),
	ColorSequenceKeypoint.new(0.5, fromRGB(255, 250, 220)),
	ColorSequenceKeypoint.new(1, fromRGB(255, 214, 110)),
})

local function prismCS(x: number): ColorSequence
	local colorSequenceKeypoints = { ColorSequenceKeypoint.new(0, white) }
	for _, keypoint in ipairs(colorSequence.Keypoints) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(0.5 - x + keypoint.Time * 2 * x, keypoint.Value))
	end
	table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1, white))
	return ColorSequence.new(colorSequenceKeypoints)
end

local function glintRim(parent, p: number, color, p2: number, thickness: number, value: number, zIndex: number)
	local frame = new("Frame", {
		Name = "GlintRim",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Active = false,
	}, parent)
	corner(frame, math.max(0, p - 2))
	local parent2 = stroke(frame, thickness, white, true)
	local uiGradient = new("UIGradient", {
		Color = color,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value), NumberSequenceKeypoint.new(0.4, value),
			NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.6, value), NumberSequenceKeypoint.new(1, value),
		}),
	}, parent2)
	local v = math.random() * 360
	animate(function(x) uiGradient.Rotation = (v + x * p2) % 360 end)
	return parent2
end

local function driftGlow(
	canvasGroup,
	imageColor: Color3,
	p: number,
	xOffset: number,
	yOffset: number,
	p2: number,
	p3: number,
	p4: number,
	p5: number,
	imageTransparency: number
)
	local imageLabel = img(canvasGroup, ShopFxAssets.Glow, p, UDim2.fromOffset(xOffset, yOffset), {
		ImageColor3 = imageColor,
		ImageTransparency = imageTransparency,
		ZIndex = 1,
	})
	animate(function(x)
		imageLabel.Position = smoothPos(
			imageLabel,
			udim,
			xOffset + math.sin(x * p4 + p5) * p2,
			yOffset + math.cos(x * p4 * 0.8 + p5) * p3
		)
		imageLabel.ImageTransparency = imageTransparency + math.sin(x * 1.1 + p5) * 0.12
	end)
	return imageLabel
end

local function motes(parent, count: number, p: number, p2: number, imageColor: Color3, zIndex: number)
	for _ = 1, count do
		local imageLabel = img(parent, ShopFxAssets.Sparkle, math.random(8, 15), UDim2.fromOffset(0, 0), {
			ImageColor3 = imageColor,
			ZIndex = zIndex,
		})
		local product = math.random() * p
		local v = 12 + math.random() * 16
		local v2 = math.random() * 10
		animate(function(x)
			local yOffset = p2 - (x * v + v2 * 23) % (p2 + 20)
			imageLabel.Position = smoothPos(imageLabel, udim, product + math.sin(x * 1.3 + v2) * 8, yOffset)
			imageLabel.ImageTransparency = math.abs(yOffset / p2 - 0.5) * 0.8 * 2 + 0.2
			imageLabel.Rotation = x * 40 + v2 * 30
		end)
	end
end

local function hoverShine(instance, offset: number)
	if instance:FindFirstChild("HoverShine") then return end
	local frame = new("Frame", {
		Name = "HoverShine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 19,
		Active = false,
	}, instance)
	corner(frame, offset)
	local uiGradient = new(
		"UIGradient",
		{ Rotation = 22, Offset = Vector2.new(-1.2, 0), Transparency = bandSeq(0.62, 0.1) },
		frame
	)
	tween(uiGradient, 0.55, { Offset = Vector2.new(1.2, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	task.delay(0.6, function() frame:Destroy() end)
end

local list2 = {}
local function addReveal(root, scale, face, cg)
	table.insert(list2, { root = root, scale = scale, face = face, cg = cg, done = false })
end

local function artSlot(canvasGroup, backgroundImage: string?): boolean
	local visible = type(backgroundImage) == "string" and backgroundImage ~= ""
	new("ImageLabel", {
		Name = "BackgroundArt",
		BackgroundTransparency = 1,
		Image = if visible then backgroundImage else "",
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Visible = visible,
	}, canvasGroup)
	local frame = new("Frame", {
		Name = "ArtScrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 1,
		Visible = visible,
	}, canvasGroup)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.35, 0.95),
			NumberSequenceKeypoint.new(0.6, 0.9),
			NumberSequenceKeypoint.new(1, 0.45),
		}),
	}, frame)
	return visible
end

local closeShop
local function comingSoon()
	pcall(NoticeBanner.Show, "SHOP PREVIEW", "Sales are currently off for this item.", "info")
end

local function purchaseApi(): Instance?
	local purchaseController = script.Parent:FindFirstChild("PurchaseController")
	return purchaseController and purchaseController:FindFirstChild("PurchaseApi")
end

local currentPlayer

local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local function available(key)
	local item = ProductCatalog.Get(key)
	return ProductCatalog.Supported(item)
		and (RunService:IsStudio() or (ProductCatalog.PaidEnabled and item.Id > 0))
end
local object = setmetatable({}, { __mode = "k" })
local function shownPrice(p: string)
	local giftKey = if currentPlayer then ProductCatalog.GiftKey(p) else nil
	return LivePrice.Display(giftKey or p)
end
local function refreshPriceLabels()
	for instance, v in pairs(object) do
		if instance.Parent and v.amt.Parent and instance:GetAttribute("Owned") ~= true then
			local price = shownPrice(v.key)
			v.amt.Text = tostring(price)
			v.icon.Visible = type(price) == "number"
		end
	end
end
local module
local function giftUI()
	if not module then
		local purchaseController = script.Parent:FindFirstChild("PurchaseController")
		local purchaseControllerGiftUI = purchaseController and purchaseController:WaitForChild("GiftUI", 5)
		if purchaseControllerGiftUI then module = require(purchaseControllerGiftUI) end
	end
	return module
end
local function giftConfirm(p: string): boolean
	if not currentPlayer then return false end
	local module = giftUI()
	if module then task.spawn(module.Confirm, currentPlayer, p) end
	return true
end
local fn
local function purchase(p: string)
	if not LivePrice.Verified(p) then
		local state = LivePrice.Display(p)
		if state == "OFF" then
			comingSoon()
		else
			NoticeBanner.Show("CHECKING PRICE", "Wait for a Roblox price before buying.", "info")
		end
		return
	end
	if giftConfirm(p) then
		return
	end
	local purchaseApi2 = purchaseApi()
	if purchaseApi2 then
		task.spawn(function()
			local ok = pcall(function() purchaseApi2:Invoke("Buy", p) end)
			if not ok then NoticeBanner.Show("SHOP BUSY", "Try again in a moment.", "info") end
		end)
		return
	end
	NoticeBanner.Show("SHOP LOADING", "Try again in a moment.", "info")
end
local function showOdds(p: string)
	local purchaseApi2 = purchaseApi()
	if purchaseApi2 then
		task.spawn(function() pcall(function() purchaseApi2:Invoke("Odds", p) end) end)
	end
end

local states = {}
local function applyRegion(state)
	local flag = LocalPlayer:GetAttribute("SpinPaidAllowed") == false
	local text2 = if flag then (if type(state.r) == "function" then state.r() else state.r) else state.n or ""
	state.lbl.Text = text2
	state.base = state.base or state.lbl.TextColor3
	state.lbl.TextColor3 = if flag then fromRGB(255, 226, 140) else state.base
	local visible = text2 ~= ""
	state.lbl.Visible = visible
	if state.holder then state.holder.Visible = visible end
end
local function regionLabel(lbl, r, p: string?, holder)
	local state = { lbl = lbl, r = r, n = p, holder = holder }
	table.insert(states, state)
	applyRegion(state)
end
local function refreshRegion()
	for _, state in ipairs(states) do
		applyRegion(state)
	end
end
LocalPlayer:GetAttributeChangedSignal("SpinPaidAllowed"):Connect(refreshRegion)
LocalPlayer:GetAttributeChangedSignal("x2LuckPaused"):Connect(refreshRegion)
local instances = {}

local function glossyButton(
	parent,
	top: Color3,
	color2: Color3,
	color3: Color3,
	size: UDim2,
	position: UDim2,
	anchorPoint: Vector2?,
	value: number?,
	flag: boolean?,
	flag2: boolean?
)
	local r = value or 12
	local frame
	if flag then
		frame = new("Frame", {
			Name = "Lip",
			Size = size,
			Position = position + UDim2.fromOffset(0, 4),
			AnchorPoint = anchorPoint or Vector2.zero,
			BackgroundColor3 = color3:Lerp(color, 0.45),
			BorderSizePixel = 0,
			ZIndex = 4,
		}, parent)

		corner(frame, r)
		stroke(frame, 3, color, true)
	end
	local textButton = new("TextButton", {
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint or Vector2.zero,
		BackgroundColor3 = white,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, parent)
	corner(textButton, r)
	stroke(textButton, 3, color, true)
	local grad2 = grad(textButton, { { 0, top }, { 0.5, color2 }, { 1, color3 } })
	gloss(textButton, r, 0.6, 6)
	rim(textButton, r, 0.5, 2).ZIndex = 6
	if not flag2 then
		UIKit.Dress(textButton, { r = r, top = top, z = 6, corner = false, gloss = false, rim = false })
	end
	local frame2 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 7 }, textButton)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame2)
	local scale = new("UIScale", {}, textButton)
	if frame then
		local frame3 = frame
		local function press(flag: boolean)
			tween(textButton, if flag then 0.06 else 0.12, {
				Position = position + UDim2.fromOffset(0, if flag then 3 else 0),
			})
			tween(frame3, if flag then 0.06 else 0.12, {
				Position = position + UDim2.fromOffset(0, if flag then 3 else 4),
			})
		end
		textButton.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				press(true)
			end
		end)
		textButton.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				press(false)
			end
		end)
	end
	UIFeedback.BindPop(textButton, {
		scale = scale,
		sound = true,
		darken = function(kind: string?)
			local alpha, currentWhite = 0, white
			if kind == "press" then
				alpha = 0.16
				currentWhite = color
			elseif kind then
				alpha = 0.1
				currentWhite = white
			end
			grad2.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, top:Lerp(currentWhite, alpha)),
				ColorSequenceKeypoint.new(0.5, color2:Lerp(currentWhite, alpha)),
				ColorSequenceKeypoint.new(1, color3:Lerp(currentWhite, alpha)),
			})
		end,
	})
	return textButton, frame2
end

local top = fromRGB(150, 255, 96)
local result = fromRGB(84, 222, 58)
local result2 = fromRGB(40, 168, 44)

local function priceButton(parent, p: number, size: UDim2, position: UDim2, anchorPoint: Vector2?, productKey: string?)
	local price, frame = glossyButton(parent, top, result, result2, size, position, anchorPoint, 10, true)
	price.Name = "Price"
	local offset = size.Y.Offset
	new("ImageLabel", {
		Name = "RobuxIcon",
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Robux,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(math.floor(offset * 0.66), math.floor(offset * 0.66)),
		LayoutOrder = 1,
		ZIndex = 8,
	}, frame)
	local amount = text(frame, tostring(p), math.floor(offset * 0.6), white, 2.8, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, offset),
		LayoutOrder = 2,
		ZIndex = 8,
	})
	amount.Name = "Amount"
	if productKey and not available(productKey) then
		frame.RobuxIcon.Visible = false
		amount.Text = "OFF"
		amount.TextSize = math.floor(offset * 0.43)
		price.Activated:Connect(comingSoon)
		return price
	end
	if productKey then
		object[price] = { key = productKey, amt = amount, icon = frame.RobuxIcon }
		LivePrice.Bind(productKey, p, function(p: number): boolean
			if not amount.Parent then return false end
			if price:GetAttribute("Owned") ~= true then
				local live = shownPrice(productKey)
				amount.Text = tostring(live)
				frame.RobuxIcon.Visible = type(live) == "number"
			end
			return true
		end)
		local giftKey = ProductCatalog.GiftKey(productKey)
		if giftKey then
			LivePrice.Bind(giftKey, nil, function(_: number): boolean
				if not amount.Parent then return false end
				if currentPlayer and price:GetAttribute("Owned") ~= true then
					amount.Text = tostring(shownPrice(productKey))
				end
				return true
			end)
		end
		price:SetAttribute("ProductKey", productKey)
		price.Activated:Connect(function()
			if price:GetAttribute("Owned") == true and not currentPlayer then
				pcall(NoticeBanner.Show, "ALREADY OWNED", "This pass is active on your account", "info")
			else
				purchase(productKey)
			end
		end)
	else
		price.Activated:Connect(comingSoon)
	end
	return price
end

local goodValues = {
	["Good Value"] = { fromRGB(110, 200, 255), fromRGB(30, 110, 235) },
	["Great Value"] = { fromRGB(255, 214, 80), fromRGB(238, 128, 20) },
	["Better Value"] = { fromRGB(255, 130, 210), fromRGB(205, 40, 150) },
}
local function valueTag(parent, tag: string?)
	if not tag then return end
	local frame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.new(0.88, 0, 0, 26),
		BackgroundColor3 = white,
		ZIndex = 8,
	}, parent)
	corner(frame, 13)
	stroke(frame, 2.5, color, true)
	if tag == "Most Value" then
		local uiGradient = new("UIGradient", { Color = colorSequence, Rotation = 0 }, frame)
		animate(function(x) uiGradient.Offset = Vector2.new(math.sin(x * 0.9) * 0.25, 0) end)
		shine(frame, 13, 2.4, 0, 0.2).ZIndex = 9
	else
		local goodValue = goodValues[tag] or goodValues["Good Value"]
		vgrad(frame, goodValue[1], goodValue[2])
	end
	gloss(frame, 13, 0.55, 9)
	text(frame, tag, 16, white, 2.2, { Size = UDim2.fromScale(1, 1), ZIndex = 10 })
end

local gui = new("ScreenGui", {
	Name = "RobuxShopGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 9,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))
local textButton = new("TextButton", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = fromRGB(10, 8, 20),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
}, gui)
local frame = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(902, yOffset),
	BackgroundTransparency = 1,
}, gui)
local uiScale = new("UIScale", {}, frame)

local frame2 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, frame)
local uiScale2 = new("UIScale", {}, frame2)
local canvasGroup = new("CanvasGroup", {
	Size = UDim2.fromOffset(800, yOffset),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, frame2)
corner(canvasGroup, 22)
local frame3 = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.06,
	BorderSizePixel = 0,
	Active = true,
}, canvasGroup)
corner(frame3, 22)
grad(frame3, { { 0, fromRGB(50, 54, 66) }, { 1, fromRGB(26, 28, 36) } })
studs(frame3, 26, 0.9, 1)
for _, v2 in ipairs({ 0, 1 }) do
	local frame4 = new("Frame", {
		Name = "EdgeShade",
		AnchorPoint = Vector2.new(v2, 0),
		Position = UDim2.fromScale(v2, 0),
		Size = UDim2.new(0, 70, 1, 0),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 1,
		Active = false,
	}, frame3)
	new(
		"UIGradient",
		{ Transparency = NumberSequence.new(if v2 == 0 then 0.55 else 1, if v2 == 0 then 1 else 0.55) },
		frame4
	)
end
local frame4 = new("Frame", {
	Name = "BottomShade",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 120),
	BackgroundColor3 = black,
	BorderSizePixel = 0,
	ZIndex = 1,
	Active = false,
}, frame3)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.5) }, frame4)

local function outlineOverlay(canvasGroup, p: number, thickness: number, zIndex: number, transparency: number?)
	local v = thickness - 1.5
	local frame = new("Frame", {
		Name = "Outline",
		Position = UDim2.fromOffset(v, v),
		Size = UDim2.new(1, -v * 2, 1, -v * 2),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Active = false,
	}, canvasGroup)
	corner(frame, math.max(0, p - v))
	stroke(frame, thickness, color, true)
	if transparency then rim(frame, p - v, transparency, 2).ZIndex = zIndex end
	return frame
end

local frame5 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, canvasGroup)
grad(frame5, { { 0, fromRGB(255, 236, 128) }, { 0.5, fromRGB(250, 196, 48) }, { 1, fromRGB(222, 140, 18) } })
local frame6 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 22),
	Position = UDim2.new(0, 0, 1, -22),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
}, frame5)
grad(frame6, { { 0, fromRGB(234, 160, 28) }, { 1, fromRGB(214, 128, 16) } })
studs(frame5, 22, 0.86, 1)

local frame7 = new("Frame", {
	Name = "Reflections",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0.3, 0, 0.5, 0),
	Size = UDim2.fromOffset(420, 420),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 1,
}, frame5)
local function K(time, value: number): NumberSequenceKeypoint
	return NumberSequenceKeypoint.new(time, value)
end
new("UIGradient", {
	Rotation = 30,
	Transparency = NumberSequence.new({
		K(0, 1), K(0.3, 1), K(0.305, 0.74), K(0.36, 0.74), K(0.365, 1), K(0.42, 1), K(0.425, 0.8), K(0.45, 0.8), K(0.455, 1), K(0.52, 1), K(0.525, 0.7),
		K(0.585, 0.7), K(0.59, 1),
		K(1, 1),
	}),
}, frame7)
local frame8 = new("Frame", {
	Size = UDim2.new(1, 0, 0.5, 0),
	BackgroundColor3 = white,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 2,
}, frame5)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, frame8)
shine(frame5, 0, 6, 1.5, 0.55)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.fromOffset(0, 58),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 3,
}, canvasGroup)
wobble(icon(frame5, "ShopBasket", 52, UDim2.fromOffset(42, 30), { ZIndex = 5 }), 7, 1.5, 0)

local textLabel = text(frame5, "Shop", 38, white, 3.6, {
	Position = UDim2.fromOffset(74, 5),
	Size = UDim2.fromOffset(300, 48),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
})
grad(textLabel, { { 0, white }, { 1, fromRGB(255, 248, 214) } })

-- Do not advertise a gift flow without a supported delivery path.
local status = if RunService:IsStudio() then "STUDIO  •  TEST ONLY"
	elseif ProductCatalog.PaidEnabled then "STILLEDEV" else "PREVIEW  •  SALES OFF"
text(frame5, status, 19, white, 2, {
	Position = UDim2.new(1, -380, 0, 6), Size = UDim2.fromOffset(302, 46),
	TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
})

local hit = UIKit.Close(frame5, { px = 48, position = UDim2.new(1, -14, 0.5, -2), anchor = Vector2.new(1, 0.5), z = 6 }).hit

local frame10 = new("Frame", {
	Name = "Well",
	Position = UDim2.fromOffset(10, 68),
	Size = UDim2.new(1, -20, 1, -76),
	BackgroundColor3 = fromRGB(10, 11, 16),
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	ZIndex = 1,
}, canvasGroup)
corner(frame10, 18)
local frame11 = new("Frame", {
	Position = UDim2.fromOffset(3, 3),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	ZIndex = 1,
}, frame10)
corner(frame11, 15)
local parent = stroke(frame11, 4, black, true)
new("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.25, 0.9),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, parent)

local list3 = new("ScrollingFrame", {
	Position = UDim2.fromOffset(16, 70), Size = UDim2.new(1, -32, 1, -82), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
}, canvasGroup)
new(
	"UIListLayout",
	{
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	},
	list3
)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 12) }, list3)
outlineOverlay(canvasGroup, 22, 4, 30, 0.86)

local frame12 = new("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -7, 0, 74),
	Size = UDim2.new(0, 9, 1, -90),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.93,
	ZIndex = 25,
}, canvasGroup)
corner(frame12, 5)
local textButton3 = new("TextButton", {
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = fromRGB(225, 232, 236),
	BackgroundTransparency = 0.5,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 26,
}, frame12)
corner(textButton3, 5)
local function updateThumb()
	local y = list3.AbsoluteCanvasSize.Y
	local y2 = list3.AbsoluteWindowSize.Y
	local y3 = frame12.AbsoluteSize.Y
	if y <= y2 + 1 or y3 <= 0 then
		textButton3.Visible = false
		return
	end
	textButton3.Visible = true
	local v = yOffset - 74 - 16
	local yOffset2 = math.max(36, v * y2 / y)
	local clamped = math.clamp(list3.CanvasPosition.Y / (y - y2), 0, 1)
	textButton3.Size = UDim2.new(1, 0, 0, yOffset2)
	textButton3.Position = UDim2.fromOffset(0, (v - yOffset2) * clamped)
end
for _, propertyName in ipairs({ "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" }) do
	list3:GetPropertyChangedSignal(propertyName):Connect(updateThumb)
end
local flag = false
local dy = 0
textButton3.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		flag = true
		dy = input.Position.Y - textButton3.AbsolutePosition.Y
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		flag = false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not flag then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local dy2 = frame12.AbsoluteSize.Y - textButton3.AbsoluteSize.Y
	if dy2 <= 0 then return end
	local clamped = math.clamp((input.Position.Y - dy - frame12.AbsolutePosition.Y) / dy2, 0, 1)
	list3.CanvasPosition = Vector2.new(
		0,
		clamped * math.max(0, list3.AbsoluteCanvasSize.Y - list3.AbsoluteWindowSize.Y)
	)
end)
textButton3.MouseEnter:Connect(function()
	tween(textButton3, 0.12, { BackgroundTransparency = 0.25 })
end)
textButton3.MouseLeave:Connect(function()
	tween(textButton3, 0.12, { BackgroundTransparency = 0.5 })
end)

local count = 0
local function nextOrder()
	count += 1
	return count
end
local frames = {}

local TrainingConfig = require(Shared:WaitForChild("TrainingConfig"))
local list4 = {}
-- Mirror TrainingService.AwardHit. A rate is not a per-hit amount.
-- Apply the multiplier before flooring, including fractional spear bonuses.
local function perHit(): number
	return (tonumber(LocalPlayer:GetAttribute("TrainPerHit")) or 0)
		* (tonumber(LocalPlayer:GetAttribute("TrainPowerMult")) or 1)
end
local function nowThen(base: number, multiplier: number)
	local function format(value)
		return NumberFormat.Abbreviate(math.max(1, math.floor(value)))
	end
	return format(base), format(base * multiplier)
end
local function realmTag(parent, text2: string, position: UDim2, anchorPoint: Vector2, xOffset: number, zIndex: number)
	local flag = text2:find("BOTH", 1, true) ~= nil
	local frame = new("Frame", {
		Name = "RealmTag",
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(xOffset, 21),
		BackgroundColor3 = white,
		ZIndex = zIndex,
	}, parent)
	corner(frame, 10)
	stroke(frame, 2, color, true)
	grad(frame, if flag then { { 0, fromRGB(150, 236, 255) }, { 1, fromRGB(38, 132, 226) } } else {
		{ 0, fromRGB(206, 166, 255) },
		{ 1, fromRGB(112, 58, 206) },
	})
	text(frame, text2, 13.5, white, 1.8, { Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 1 })
	return frame
end
local function divider(text2: string, key: string, text3: string?)
	local frame = new(
		"Frame",
		{ LayoutOrder = nextOrder(), Size = UDim2.fromOffset(740, 36), BackgroundTransparency = 1 },
		list3
	)
	frames[key] = frame
	guiObject = frame
	for _, v in ipairs({ 0, 1 }) do
		local frame13 = new("Frame", {
			AnchorPoint = Vector2.new(v, 0.5),
			Position = UDim2.fromScale(v, 0.5),
			Size = UDim2.new(0.5, -112, 0, 3),
			BackgroundColor3 = fromRGB(120, 126, 150),
			BorderSizePixel = 0,
		}, frame)
		corner(frame13, 2)
		new(
			"UIGradient",
			{ Transparency = NumberSequence.new(if v == 0 then 0.9 else 0.2, if v == 0 then 0.2 else 0.9) },
			frame13
		)
	end
	local frame13 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(204, 34),
		BackgroundColor3 = white,
	}, frame)
	corner(frame13, 17)
	stroke(frame13, 2.5, color, true)
	grad(frame13, { { 0, fromRGB(70, 76, 100) }, { 1, fromRGB(42, 46, 64) } })
	gloss(frame13, 17, 0.75, 2)
	studs(frame13, 18, 0.9, 2)
	sweep(frame13, 17, 7, math.random() * 7, 0.6, nil, 0.12, 3)
	text(frame13, text2, 21, white, 2.2, { Size = UDim2.fromScale(1, 1), ZIndex = 4 })
	if text3 then
		realmTag(frame, text3, UDim2.new(1, -6, 0.5, 0), Vector2.new(1, 0.5), if #text3 > 12 then 150 else 110, 5)
	end
end

local function card(parent, size: UDim2, color2: Color3, color3: Color3, color4: Color3, flag: boolean?)
	local frame = new(
		"Frame",
		{ Name = "Card", LayoutOrder = nextOrder(), Size = size, BackgroundTransparency = 1 },
		parent
	)
	guiObject = frame
	local uiScale = new("UIScale", {}, frame)
	local frame13 = new("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, frame)
	corner(frame13, 16)
	local frame14 = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = flag == true,
		ZIndex = 1,
	}, frame)
	corner(frame14, 16)
	stroke(frame14, 3.5, color, true)
	grad(frame14, { { 0, color2 }, { 0.55, color3 }, { 1, color4 } }, 65)
	studs(frame14, 22, 0.88, 1)
	local frame15 = new("Frame", {
		Name = "InnerShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 1,
		Active = false,
	}, frame14)
	corner(frame15, 16)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.68) }, frame15)
	gloss(frame14, 16, 0.74, 2)
	local frame16 = rim(frame14, 16, 0.35, 3)
	local uiStroke = frame16:FindFirstChildOfClass("UIStroke")
	if uiStroke then
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.85) }, uiStroke)
	end
	local uiScale3 = new("UIScale", {}, frame14)
	local frame17 = new("Frame", {
		Name = "HoverShade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
		Active = false,
	}, frame14)
	corner(frame17, 16)
	frame14.MouseEnter:Connect(function()
		if not mouseHover() then
			return
		end
		tween(frame17, 0.12, { BackgroundTransparency = 0.9 })
		tween(frame14, 0.14, { Position = UDim2.fromOffset(0, -3) })
		tween(uiScale3, 0.14, { Scale = 1.02 })
		tween(frame13, 0.14, { Position = UDim2.fromOffset(0, 9), BackgroundTransparency = 0.42 })
		hoverShine(frame14, 16)
	end)
	frame14.MouseLeave:Connect(function()
		tween(frame17, 0.14, { BackgroundTransparency = 1 })
		tween(frame14, 0.16, { Position = UDim2.new() })
		tween(uiScale3, 0.16, { Scale = 1 })
		tween(frame13, 0.16, { Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 0.5 })
	end)
	addReveal(frame, uiScale, frame14)
	return frame14
end

local color2 = fromRGB(60, 240, 206)
local color3 = fromRGB(214, 30, 52)
local function maskedCard(yOffset: number, callback)
	local frame = new("Frame", {
		LayoutOrder = nextOrder(),
		Size = UDim2.fromOffset(740, yOffset),
		BackgroundTransparency = 1,
	}, list3)
	guiObject = frame
	local uiScale = new("UIScale", {}, frame)

	local imageLabel = new("ImageLabel", {
		Name = "Halo", BackgroundTransparency = 1, Image = ShopFxAssets.CardGlow, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 144, 144),
		SliceScale = 11 / 24,
		Position = UDim2.fromOffset(-22, -22), Size = UDim2.new(1, 44, 1, 44),
		ImageTransparency = 0.2,
		ZIndex = 0,
	}, frame)
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color2),
			ColorSequenceKeypoint.new(0.5, fromRGB(190, 110, 220)),
			ColorSequenceKeypoint.new(1, color3),
		}),
	}, imageLabel)
	local v = math.random() * 3
	animate(function(x) imageLabel.ImageTransparency = (math.sin(x * 1.8 + v) * 0.5 + 0.5) * 0.25 end)
	local canvasGroup = new(
		"CanvasGroup",
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 },
		frame
	)
	corner(canvasGroup, 16)
	local frame13 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, canvasGroup)
	callback(frame13)
	outlineOverlay(canvasGroup, 16, 3.5, 30, 0.55)
	addReveal(frame, uiScale, nil, canvasGroup)
	return canvasGroup, frame13, frame
end

local function bushes(canvasGroup, frame, xOffset: number, xOffset2: number)
	local imageLabel = img(
		frame,
		ShopFxAssets.Bush,
		UDim2.fromOffset(xOffset, xOffset * 0.725),
		UDim2.new(0, -10, 1, 12),
		{ AnchorPoint = Vector2.new(0, 1), ZIndex = 2 }
	)
	local imageLabel2 = img(
		canvasGroup,
		ShopFxAssets.BushSmall,
		UDim2.fromOffset(xOffset2, xOffset2 * 0.725),
		UDim2.new(1, 14, 1, xOffset2 * 0.12),
		{ AnchorPoint = Vector2.new(1, 1), ZIndex = 3 }
	)
	local position, imageLabelPosition = imageLabel.Position, imageLabel2.Position
	animate(function(x)
		imageLabel.Position = position + UDim2.fromOffset(0, math.sin(x * 1.3) * 1.5)
		imageLabel2.Position = imageLabelPosition + UDim2.fromOffset(0, math.sin(x * 1.3 + 1.7) * 1.5)
	end)
end

local backgroundColors = {
	{ "Common", fromRGB(176, 184, 196) }, { "Rare", fromRGB(70, 160, 255) }, { "Epic", fromRGB(176, 92, 255) },
	{ "Legendary", fromRGB(255, 184, 46) }, { "Mythic", fromRGB(255, 72, 120) }, { "Secret", fromRGB(255, 255, 255) },
}
local function eggPlaceholder(canvasGroup, p: number, udim: UDim2, imageColor: Color3, flag: boolean?)
	local imageLabel = img(canvasGroup, ShopFxAssets.Egg, p, udim, { ImageColor3 = imageColor, ZIndex = 4 })
	if flag then
		new("UIGradient", { Color = colorSequence, Rotation = -35 }, imageLabel)
	end
	text(imageLabel, "?", math.floor(p * 0.42), white, 3, {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, p * 0.04),
		ZIndex = 5,
		TextTransparency = 0.05,
	})
	wobble(imageLabel, 4, 3, math.random() * 3)
	return imageLabel
end

local function bindDisplayPrice(instance, text2: string)
	local result = ProductCatalog.Get(text2)
	if not result or result.Id == 0 then return end
	local amount = instance:FindFirstChild("Amount", true)
	LivePrice.Bind(text2, nil, function(p: number): boolean
		if not amount or not amount.Parent then return false end
		amount.Text = tostring(p)
		return true
	end)
end

local function featuredEgg(data)
	local canvasGroup, _, frame = maskedCard(
		222,
		function(parent)
			grad(
				parent,
				{ { 0, fromRGB(196, 120, 255) }, { 0.55, fromRGB(136, 60, 230) }, { 1, fromRGB(82, 26, 168) } },
				65
			)
		end
	)
	local visible = artSlot(canvasGroup, data.BackgroundImage)
	bushes(canvasGroup, frame, 142, 104)
	if not visible then
		for _, v in ipairs({
			{ 0.08, 1.02, 150 },
			{ 0.3, 1.1, 190 },
			{ 0.62, 1.06, 170 },
			{ 0.9, 1, 160 },
			{ 0.95, 0.12, 120 },
		}) do
			corner(new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v[1], v[2]),
				Size = UDim2.fromOffset(v[3], v[3] * 0.8),
				BackgroundColor3 = fromRGB(230, 200, 255),
				BackgroundTransparency = 0.86,
				ZIndex = 1,
			}, canvasGroup), v[3])
		end

		driftGlow(canvasGroup, fromRGB(255, 150, 235), 300, 420, 40, 160, 30, 0.22, 0, 0.5)
		driftGlow(canvasGroup, fromRGB(150, 130, 255), 340, 620, 190, 120, 40, 0.18, 2, 0.5)
	end
	motes(canvasGroup, 14, 740, 222, fromRGB(255, 226, 255), 3)
	local udim = UDim2.fromOffset(84, 118)
	local imageLabel = img(canvasGroup, ShopFxAssets.Glow, 210, udim, {
		ImageColor3 = fromRGB(225, 150, 255),
		ImageTransparency = 0.35,
		ZIndex = 1,
	})
	animate(function(x)
		imageLabel.ImageTransparency = math.sin(x * 2.2) * 0.16 + 0.12
		imageLabel.Size = UDim2.fromOffset(math.sin(x * 2.2) * 14 + 210, math.sin(x * 2.2) * 14 + 210)
	end)
	rays(canvasGroup, udim, 260, 14, 0.25, fromRGB(250, 236, 255))
	sweep(canvasGroup, 16, 5.5, 0.3, 0.66, nil, 0.08, 5)
	glintRim(canvasGroup, 16, ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromRGB(220, 150, 255)),
		ColorSequenceKeypoint.new(0.5, fromRGB(255, 210, 250)),
		ColorSequenceKeypoint.new(1, fromRGB(150, 110, 255)),
	}), 45, 3.5, 0.25, 29)
	eggPlaceholder(canvasGroup, 124, udim, fromRGB(196, 160, 255))
	for i, v in ipairs({
		{ 30, 70, 26, fromRGB(255, 170, 240) },
		{ 150, 80, 34, fromRGB(255, 226, 90) },
		{ 140, 182, 22, white },
		{ 330, 46, 22, white },
		{ 610, 40, 26, fromRGB(255, 226, 90) },
		{ 740, 74, 22, fromRGB(255, 170, 240) },
	}) do
		sparkle(canvasGroup, UDim2.fromOffset(v[1], v[2]), v[3], v[4], i)
	end

	local frame13 = new("Frame", {
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.fromOffset(480, 38),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame13)
	local textLabel = text(frame13, data.Name, 32, white, 3.2, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 38),
		LayoutOrder = 1,
		ZIndex = 6,
	})
	grad(textLabel, { { 0, fromRGB(255, 250, 150) }, { 1, fromRGB(255, 196, 40) } })
	local frame14 = new(
		"Frame",
		{ Size = UDim2.fromOffset(66, 26), BackgroundColor3 = white, LayoutOrder = 2, ZIndex = 6 },
		frame13
	)
	corner(frame14, 8)
	stroke(frame14, 2.5, color, true)
	local uiGradient = new("UIGradient", { Color = colorSequence }, frame14)
	animate(function(x) uiGradient.Offset = Vector2.new(math.sin(x * 1.2) * 0.3, 0) end)
	gloss(frame14, 8, 0.5, 7)
	text(frame14, "New!", 17, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local textButton = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.fromOffset(90, 32),
		BackgroundColor3 = fromRGB(30, 22, 48),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, canvasGroup)
	corner(textButton, 10)
	stroke(textButton, 2.5, color, true)
	gloss(textButton, 10, 0.85, 7)
	text(textButton, "ODDS", 18, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local scale = new("UIScale", {}, textButton)
	UIFeedback.BindPop(textButton, { scale = scale, sound = true })
	textButton.Activated:Connect(function()
		pcall(NoticeBanner.Show, "ODDS COMING SOON", "The new animals are on their way", "info")
	end)

	local frame15 = new("Frame", {
		Position = UDim2.fromOffset(170, 66),
		Size = UDim2.fromOffset(556, 84),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, frame15)
	for layoutOrder, backgroundColor in ipairs(backgroundColors) do
		local backgroundColor2 = backgroundColor[2]
		local frame16 = new("Frame", {
			Size = UDim2.fromOffset(84, 80),
			BackgroundColor3 = fromRGB(26, 14, 46),
			BackgroundTransparency = 0.25,
			LayoutOrder = layoutOrder,
			ZIndex = 4,
		}, frame15)
		corner(frame16, 12)
		local parent = stroke(frame16, 3, backgroundColor2, true)
		if layoutOrder == #backgroundColors then
			parent.Color = white
			local uiGradient2 = new("UIGradient", { Color = colorSequence, Rotation = 45 }, parent)
			animate(function(x) uiGradient2.Rotation = x * 120 % 360 end)
		end

		local frame17 = new(
			"Frame",
			{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = backgroundColor2, ZIndex = 4 },
			frame16
		)
		corner(frame17, 12)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.45, 0.92),
				NumberSequenceKeypoint.new(1, 0.45),
			}),
		}, frame17)

		local parent2 = icon(frame16, "Paw", 50, UDim2.new(0.5, 0, 0.44, 0), {
			ImageColor3 = fromRGB(10, 6, 20),
			ImageTransparency = 0.35,
			ZIndex = 5,
		})
		text(parent2, "?", 30, white, 2.4, { Size = UDim2.fromScale(1, 1), ZIndex = 6 })

		local odd = RobuxShopConfig.FeaturedEgg.Odds and RobuxShopConfig.FeaturedEgg.Odds[layoutOrder]
		if type(odd) == "number" then
			text(frame16, ("%g%%"):format(odd), 16, fromRGB(255, 236, 110), 2, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0, 2),
				Size = UDim2.fromOffset(60, 18),
				ZIndex = 7,
			})
		end

		local frame18 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.fromOffset(70, 20),
			BackgroundColor3 = fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			ZIndex = 6,
		}, frame16)
		corner(frame18, 10)
		icon(frame18, "Cash", 18, UDim2.fromOffset(12, 10), { ZIndex = 7 })
		text(frame18, "?x", 14, white, 1.6, {
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -22, 1, 0),
			ZIndex = 7,
		})
	end

	local sum = #data.Prices * 160 + (#data.Prices - 1) * 12
	for i, price in ipairs(data.Prices) do
		local xOffset = (556 - sum) / 2 + 170 + (i - 1) * 172
		text(canvasGroup, "Buy x" .. price.Count, 16, white, 2.2, {
			Position = UDim2.fromOffset(xOffset, 154),
			Size = UDim2.fromOffset(160, 18),
			ZIndex = 6,
		})
		bindDisplayPrice(
			priceButton(canvasGroup, price.Robux, UDim2.fromOffset(160, 44), UDim2.fromOffset(xOffset, 172)),
			"MysteryEgg" .. price.Count
		)
	end
end

local function limitedEgg(data)
	local uiGradient
	local canvasGroup, _, frame = maskedCard(
		170,
		function(parent)
			uiGradient = new("UIGradient", { Color = colorSequence, Rotation = 0 }, parent)
		end
	)
	animate(function(x) uiGradient.Offset = Vector2.new(math.sin(x * 0.6) * 0.22, 0) end)
	local visible = artSlot(canvasGroup, data.BackgroundImage)
	if not visible then
		local frame13 = new("Frame", {
			Name = "Chroma",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, canvasGroup)
		local uiGradient2 = new(
			"UIGradient",
			{ Color = colorSequence, Rotation = 40, Transparency = NumberSequence.new(0.55) },
			frame13
		)
		animate(function(x)
			uiGradient2.Offset = Vector2.new(math.cos(x * 0.45) * 0.3, math.sin(x * 0.35) * 0.15)
			uiGradient2.Rotation = math.sin(x * 0.3) * 12 + 40
		end)
	end

	local frame13 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, ZIndex = 1 }, canvasGroup)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7),
			NumberSequenceKeypoint.new(0.5, 0.92),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame13)
	bushes(canvasGroup, frame, 126, 88)
	local udim = UDim2.fromOffset(84, 84)
	rays(canvasGroup, udim, 300, -16, 0.35)
	eggPlaceholder(canvasGroup, 118, udim, white, true)
	sweep(canvasGroup, 16, 4.2, 0.8, 0.3, prismCS(0.16), 0.16, 5)
	glintRim(canvasGroup, 16, colorSequence, 60, 3.5, 0.2, 29)
	for i, v in ipairs({
		{ 170, 40, 24, white },
		{ 520, 150, 20, white },
		{ 700, 120, 24, white },
		{ 30, 30, 18, white },
		{ 610, 30, 16, fromRGB(255, 250, 200) },
		{ 380, 150, 14, white },
	}) do
		sparkle(canvasGroup, UDim2.fromOffset(v[1], v[2]), v[3], v[4], i * 1.3)
	end
	local frame14 = new("Frame", {
		Position = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(84, 26),
		BackgroundColor3 = fromRGB(26, 24, 36),
		ZIndex = 6,
	}, canvasGroup)
	corner(frame14, 8)
	stroke(frame14, 2, color, true)
	gloss(frame14, 8, 0.8, 7)
	text(frame14, "LIMITED", 15, white, nil, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	text(canvasGroup, data.Name, 32, white, 3.4, {
		Position = UDim2.fromOffset(176, 8),
		Size = UDim2.fromOffset(300, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	text(canvasGroup, "Hatches a random rainbow animal!", 21, white, 2.6, {
		Position = UDim2.fromOffset(176, 46),
		Size = UDim2.new(1, -190, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})

	local endsAt = data.EndsAt
	if type(endsAt) == "number" then
		local textLabel = text(canvasGroup, "", 17, white, 2.2, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -114, 0, 16),
			Size = UDim2.fromOffset(150, 22),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 6,
		})
		local function tick()
			local timeLeft = math.max(0, endsAt - Workspace:GetServerTimeNow())
			local days = math.floor(timeLeft / 86400)
			local hours = math.floor(timeLeft % 86400 / 3600)
			local minutes = math.floor(timeLeft % 3600 / 60)
			if timeLeft <= 0 then
				textLabel.Text = "Ended"
			elseif days > 0 then
				textLabel.Text = ("Ends in %dd %dh"):format(days, hours)
			else
				textLabel.Text = ("Ends in %dh %dm"):format(hours, minutes)
			end
		end
		tick()
		task.spawn(function()
			while textLabel.Parent do
				task.wait(30)
				tick()
			end
		end)
	end
	local textButton = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.fromOffset(90, 32),
		BackgroundColor3 = fromRGB(30, 22, 48),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	}, canvasGroup)
	corner(textButton, 10)
	stroke(textButton, 2.5, color, true)
	gloss(textButton, 10, 0.85, 7)
	text(textButton, "ODDS", 18, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local scale = new("UIScale", {}, textButton)
	UIFeedback.BindPop(textButton, { scale = scale, sound = true })
	textButton.Activated:Connect(function()
		pcall(NoticeBanner.Show, "ODDS COMING SOON", "The new animals are on their way", "info")
	end)

	local sum = #data.Prices * 220 + (#data.Prices - 1) * 14
	for i, price in ipairs(data.Prices) do
		local xOffset = (550 - sum) / 2 + 176 + (i - 1) * 234
		text(canvasGroup, "Buy x" .. price.Count, 16, white, 2.2, {
			Position = UDim2.fromOffset(xOffset, 92),
			Size = UDim2.fromOffset(220, 18),
			ZIndex = 6,
		})
		bindDisplayPrice(
			priceButton(canvasGroup, price.Robux, UDim2.fromOffset(220, 46), UDim2.fromOffset(xOffset, 110)),
			"RainbowEgg" .. price.Count
		)
	end
end

local fn2
local secrets = {
	Mythic = {
		top = fromRGB(120, 46, 150), mid = fromRGB(66, 22, 102), bot = fromRGB(28, 10, 52), edge = fromRGB(255, 130, 225), glow = fromRGB(255, 110, 220),
		label = fromRGB(255, 120, 200), cs = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(255, 150, 230)),
			ColorSequenceKeypoint.new(0.5, white),
			ColorSequenceKeypoint.new(1, fromRGB(220, 140, 255)),
		}),
		rimSpeed = 38,
		rimA = 0.55,
		sweepPeriod = 7,
		glowA = 0.62,
	},
	Secret = {
		top = fromRGB(54, 30, 96), mid = fromRGB(24, 12, 48), bot = fromRGB(8, 4, 20), edge = fromRGB(178, 110, 255), glow = fromRGB(150, 80, 255),
		label = fromRGB(235, 235, 245), cs = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(170, 90, 255)),
			ColorSequenceKeypoint.new(0.5, fromRGB(240, 225, 255)),
			ColorSequenceKeypoint.new(1, fromRGB(120, 60, 255)),
		}),
		rimSpeed = 70,
		rimA = 0.45,
		sweepPeriod = 6,
		glowA = 0.55,
	},
	Divine = {
		top = fromRGB(150, 120, 230), mid = fromRGB(72, 44, 150), bot = fromRGB(26, 12, 62), edge = fromRGB(250, 244, 255), glow = fromRGB(214, 180, 255),
		label = fromRGB(255, 228, 120), cs = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(220, 200, 255)),
			ColorSequenceKeypoint.new(0.45, white),
			ColorSequenceKeypoint.new(0.55, fromRGB(255, 246, 220)),
			ColorSequenceKeypoint.new(1, fromRGB(200, 170, 255)),
		}),
		rimSpeed = 55,
		rimA = 0.35,
		sweepPeriod = 5,
		glowA = 0.42,
	},
}

local v2 = {
	top = fromRGB(150, 98, 214), mid = fromRGB(72, 36, 140), bot = fromRGB(26, 10, 58), edge = fromRGB(255, 226, 120), glow = fromRGB(255, 188, 70),
	label = fromRGB(255, 214, 92), cs = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromRGB(255, 200, 90)),
		ColorSequenceKeypoint.new(0.45, white),
		ColorSequenceKeypoint.new(0.55, fromRGB(255, 246, 210)),
		ColorSequenceKeypoint.new(1, fromRGB(255, 176, 60)),
	}),
	rimSpeed = 48, rimA = 0.3, sweepPeriod = 4.2, glowA = 0.22,
	rays = fromRGB(255, 220, 140),
}
local v3 = {
	top = fromRGB(156, 126, 236), mid = fromRGB(76, 46, 156), bot = fromRGB(26, 12, 62), edge = fromRGB(240, 228, 255), glow = fromRGB(196, 150, 255),
	label = fromRGB(255, 228, 120), cs = secrets.Divine.cs, rimSpeed = 55, rimA = 0.32, sweepPeriod = 4.8, glowA = 0.32, rays = fromRGB(236, 222, 255),
}
local function riftLook(creature)
	if (creature.Chance or 100) <= 1 then return v2 end
	if (creature.Chance or 100) <= 4 then return v3 end
	return secrets[creature.Rarity] or secrets.Mythic
end

local function oneIn(chance: number)
	if chance <= 0 then return "-" end
	local v = 100 / chance
	if v < 10 then
		local text2 = string.format("%.1f", v)
		return "1 in " .. text2:gsub("%.0$", "")
	end
	return "1 in " .. NumberFormat.Abbreviate(math.floor(v + 0.5))
end

local InfoTip = require(Shared:WaitForChild("InfoTip"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))

local function bestOwnedMps()
	local riftRefIncome = tonumber(LocalPlayer:GetAttribute("RiftRefIncome"))
	if riftRefIncome and riftRefIncome == riftRefIncome and riftRefIncome > 0 and riftRefIncome < math.huge then
		return riftRefIncome
	end
	-- Match refreshExclusiveIncome during initial replication, including the empty bag baseline.
	local maxMoneyPerSecond = 4
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	if petInventory then
		for _, stringValue in ipairs(petInventory:GetChildren()) do
			if stringValue:IsA("StringValue") then
				local result = PetConfig.Get(stringValue.Value)
				local moneyPerSecond = result
					and not PetConfig.IsLimited(result)
					and tonumber(PetConfig.GetMoneyPerSecond(result))
					or 0
				if moneyPerSecond > maxMoneyPerSecond then maxMoneyPerSecond = moneyPerSecond end
			end
		end
	end
	return maxMoneyPerSecond
end
local function riftMult(bonus): number
	return 1 + (tonumber(bonus) or 0) / 100
end
local function riftVs(bonus, flag: boolean?): string
	return ("×%g %s"):format(riftMult(bonus), flag and "YOUR BEST" or "YOUR BEST ANIMAL")
end
local function riftInfo(creature): string
	local riftMult2 = riftMult(creature.Bonus)
	local bestOwnedMps2 = bestOwnedMps()
	local text2
	if bestOwnedMps2 > 0 then
		text2 = ("• Your best animal: $%s/s → %s: <b>$%s/s</b>"):format(
			NumberFormat.Abbreviate(bestOwnedMps2),
			creature.Name,
			NumberFormat.Abbreviate(bestOwnedMps2 * riftMult2)
		)
	else
		text2 = ("• e.g. best animal $100/s → %s: <b>$%s/s</b>"):format(
			creature.Name,
			NumberFormat.Abbreviate(riftMult2 * 100)
		)
	end

	return ("<b>Earns based on your BEST owned animal</b>\n+%s%% Income Bonus = <b>×%g</b> your best animal's Money/s\n<font color=\"#aab4cc\">%s\n• Not based on its rarity, and it doesn't boost your other animals\n• Preview: the Rift Egg isn't out yet</font>"):format(
		tostring(creature.Bonus),
		riftMult2,
		text2
	)
end

local function riftVault(riftVault2)
	if type(riftVault2) ~= "table" or type(riftVault2.Art) ~= "table" then return end
	local art = riftVault2.Art

	local frame = new("Frame", {
		Name = "RiftVault",
		LayoutOrder = nextOrder(),
		Size = UDim2.fromOffset(740, 416),
		BackgroundTransparency = 1,
	}, list3)
	guiObject = frame
	local uiScale = new("UIScale", {}, frame)
	local canvasGroup = new("CanvasGroup", {
		Name = "Banner",
		Size = UDim2.fromOffset(740, 416),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, frame)
	local frame13 = new("Frame", {
		Name = "ArtWindow",
		Position = UDim2.fromOffset(16095 / 418, 37.61961722488038),
		Size = UDim2.fromOffset(662.9904306220095, 3700 / 11),
		BackgroundColor3 = fromRGB(12, 6, 26),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
	}, canvasGroup)
	local udim_2 = UDim2.new(0.5, 0, 0, -15.507587623909705)
	new("ImageLabel", {
		Name = "Background",
		BackgroundTransparency = 1,
		Image = art.Background,
		ScaleType = Enum.ScaleType.Stretch,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = udim_2,
		Size = UDim2.fromOffset(689.51004784689, 388.05559511000206),
		ZIndex = 1,
	}, frame13)

	img(frame13, ShopFxAssets.Glow, 230, UDim2.fromOffset(488.01399617224877, 1110 / 11), {
		Name = "PortalGlow",
		ImageColor3 = fromRGB(176, 96, 255),
		ImageTransparency = 0.62,
		ZIndex = 2,
	})
	img(frame13, ShopFxAssets.Glow, 260, UDim2.fromOffset(119.3382775119617, 444 / 11), {
		Name = "SkyGlow",
		ImageColor3 = fromRGB(120, 140, 255),
		ImageTransparency = 0.78,
		ZIndex = 2,
	})
	img(frame13, ShopFxAssets.Glow, 300, UDim2.fromOffset(488.01399617224877, 1330 / 11), {
		Name = "PortalLight",
		ImageColor3 = fromRGB(200, 140, 255),
		ImageTransparency = 0.8,
		ZIndex = 2,
	})
	motes(frame13, 10, 662.9904306220095, 3700 / 11, fromRGB(214, 170, 255), 3)
	local frame14 = new("Frame", {
		Name = "ScrimLeft",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(8, 2, 20),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame13)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.4, 0.85),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame14)
	local frame15 = new("Frame", {
		Name = "ScrimBottom",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(8, 2, 20),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame13)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(0.22, 1),
			NumberSequenceKeypoint.new(0.62, 1),
			NumberSequenceKeypoint.new(1, 0.3),
		}),
	}, frame15)

	local udim_3 = UDim2.fromOffset(194, 228)
	local imageLabel = img(canvasGroup, art.EggGlow, 600, udim_3, {
		Name = "EggGlow",
		ImageTransparency = 0.2,
		ZIndex = 4,
	})
	local uiScale3 = new("UIScale", {}, imageLabel)
	local imageLabel2 = img(canvasGroup, ShopFxAssets.Rays, 420, udim_3 + UDim2.fromOffset(0, 6), {
		Name = "EggRays",
		ImageColor3 = fromRGB(196, 140, 255),
		ImageTransparency = 0.82,
		ZIndex = 4,
	})
	local imageLabel3 = img(canvasGroup, ShopFxAssets.Glow, 300, udim_3 + UDim2.fromOffset(-44, -12), {
		Name = "EggBackLight",
		ImageColor3 = fromRGB(120, 130, 255),
		ImageTransparency = 0.5,
		ZIndex = 4,
	})
	local imageLabel4 = img(canvasGroup, ShopFxAssets.Glow, 200, udim_3 + UDim2.fromOffset(0, 18), {
		Name = "EggCore",
		ImageColor3 = fromRGB(236, 150, 255),
		ImageTransparency = 0.6,
		ZIndex = 4,
	})
	local imageLabel5 = img(canvasGroup, art.EggShadow, UDim2.fromOffset(196, 38), UDim2.fromOffset(194, 362), {
		Name = "EggShadow",
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = fromRGB(24, 6, 44),
		ImageTransparency = 0.2,
		ZIndex = 4,
	})
	local uiScale4 = new("UIScale", {}, imageLabel5)
	local imageLabel6 = img(canvasGroup, art.Egg, 300, udim_3, { Name = "RiftEgg", ZIndex = 5 })
	animate(function(x)
		local sin = math.sin(x * 1.5)
		imageLabel6.Position = smoothPos(imageLabel6, udim_3, 0, -sin * 6)
		imageLabel6.Rotation = math.sin(x * 0.9) * 1.4
		uiScale4.Scale = 1 - sin * 0.07
		imageLabel5.ImageTransparency = sin * 0.08 + 0.2
		local sin2 = math.sin(x * 1.1)
		imageLabel.ImageTransparency = sin2 * 0.08 + 0.2
		uiScale3.Scale = sin2 * 0.025 + 1
		imageLabel2.Rotation = x * 5
		imageLabel2.ImageTransparency = math.sin(x * 0.8) * 0.05 + 0.8
		imageLabel4.ImageTransparency = math.sin(x * 1.5 + 0.6) * 0.12 + 0.6
		imageLabel3.ImageTransparency = math.sin(x * 0.7 + 1) * 0.08 + 0.5
	end)

	local creatures = riftVault2.Creatures or {}
	local vector2 = Vector2.new(438, 214)
	local imageLabel7 = img(canvasGroup, ShopFxAssets.Glow, 360, UDim2.fromOffset(vector2.X, vector2.Y + 14), {
		Name = "SpotGlow",
		ImageColor3 = fromRGB(210, 150, 255),
		ImageTransparency = 0.28,
		ZIndex = 6,
	})
	local uiScale5 = new("UIScale", {}, imageLabel7)
	img(canvasGroup, ShopFxAssets.Glow, 190, UDim2.fromOffset(vector2.X, vector2.Y - 20), {
		Name = "SpotCore",
		ImageColor3 = fromRGB(245, 230, 255),
		ImageTransparency = 0.6,
		ZIndex = 6,
	})
	local imageLabel8 = img(canvasGroup, ShopFxAssets.Rays, 380, UDim2.fromOffset(vector2.X, vector2.Y - 10), {
		Name = "SpotRays",
		ImageColor3 = fromRGB(230, 210, 255),
		ImageTransparency = 1,
		ZIndex = 6,
	})
	local uiScale6 = new(
		"UIScale",
		{},
		img(canvasGroup, ShopFxAssets.Glow, UDim2.fromOffset(220, 38), UDim2.fromOffset(vector2.X, 362), {
			Name = "SpotFloor",
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = fromRGB(16, 4, 34),
			ImageTransparency = 0.25,
			ZIndex = 6,
		})
	)
	local guiObjects = {
		img(canvasGroup, "", UDim2.fromOffset(252, 316), UDim2.fromOffset(vector2.X, vector2.Y), {
			Name = "SpotArtA",
			ZIndex = 7,
		}),
		img(canvasGroup, "", UDim2.fromOffset(252, 316), UDim2.fromOffset(vector2.X, vector2.Y), {
			Name = "SpotArtB",
			ZIndex = 7,
			ImageTransparency = 1,
		}),
	}
	local list = { new("UIScale", {}, guiObjects[1]), new("UIScale", {}, guiObjects[2]) }
	local v = 1
	local udim_4 = UDim2.fromOffset(vector2.X, vector2.Y)
	animate(function(x)
		local sin = math.sin(x * 1.2 + 1)
		guiObjects[1].Position = smoothPos(guiObjects[1], udim_4, 0, sin * -4)
		guiObjects[2].Position = smoothPos(guiObjects[2], udim_4, 0, sin * -4)
		uiScale6.Scale = 1 - sin * 0.04
		imageLabel8.Rotation = x * 6
		uiScale5.Scale = math.sin(x * 0.9) * 0.03 + 0.86
	end)

	local frame16 = new("Frame", {
		Name = "SpotPlate",
		Position = UDim2.fromOffset(560, 178),
		Size = UDim2.fromOffset(132, 186),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.12,
		ZIndex = 14,
	}, canvasGroup)
	corner(frame16, 12)
	grad(frame16, { { 0, fromRGB(46, 22, 86) }, { 1, fromRGB(12, 6, 28) } })
	local stroke2 = stroke(frame16, 2, fromRGB(200, 150, 255), true)
	stroke2.Transparency = 0.2
	gloss(frame16, 12, 0.88, 14)
	local canvasGroup2 = new("CanvasGroup", {
		Name = "Info",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, frame16)
	local frame17 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(96, 22),
		BackgroundColor3 = white,
		ZIndex = 16,
	}, canvasGroup2)
	corner(frame17, 11)
	local vgrad2 = vgrad(frame17, fromRGB(255, 120, 220), fromRGB(170, 40, 160))
	stroke(frame17, 1.6, color, true)
	gloss(frame17, 11, 0.6, 17)
	local textLabel = text(frame17, "MYTHIC", 15, white, 1.8, { Size = UDim2.fromScale(1, 1), ZIndex = 18 })
	local textLabel2 = text(canvasGroup2, "", 19, white, 2.2, {
		Position = UDim2.fromOffset(4, 34),
		Size = UDim2.new(1, -8, 0, 44),
		TextWrapped = true,
		ZIndex = 16,
	})
	local textLabel3 = text(canvasGroup2, "", 32, white, 3, {
		Position = UDim2.fromOffset(0, 78),
		Size = UDim2.new(1, 0, 0, 34),
		ZIndex = 16,
	})
	local grad2 = grad(textLabel3, { { 0, white }, { 1, fromRGB(230, 200, 255) } })
	local textLabel4 = text(canvasGroup2, "", 15, fromRGB(214, 200, 240), 1.6, {
		Position = UDim2.fromOffset(0, 110),
		Size = UDim2.new(1, 0, 0, 16),
		ZIndex = 16,
	})
	new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 130),
		Size = UDim2.new(1, -24, 0, 2),
		BackgroundColor3 = fromRGB(200, 150, 255),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, canvasGroup2)
	local frame18 = new("Frame", {
		Position = UDim2.fromOffset(0, 135),
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, canvasGroup2)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame18)
	icon(frame18, "Cash", 26, UDim2.new(), { AnchorPoint = Vector2.zero, LayoutOrder = 1, ZIndex = 17 })
	local textLabel5 = text(frame18, "", 24, fromRGB(150, 255, 120), 2.4, {
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 17,
	})
	local textLabel6 = text(canvasGroup2, "", 11, fromRGB(200, 186, 230), 1.2, {
		Position = UDim2.fromOffset(0, 163),
		Size = UDim2.new(1, 0, 0, 14),
		ZIndex = 16,
	})

	local uiScale7 = new("UIScale", {}, frame16)

	local currentValue = #creatures
	local lastKey = 0
	InfoTip.Attach(frame16, {
		position = UDim2.new(1, 6, 0, -6), anchor = Vector2.new(1, 0), size = 22, z = 22, title = "INCOME BONUS",
		body = function() return riftInfo(creatures[lastKey] or creatures[#creatures]) end,
	})
	local function showSpot(key: number, flag: boolean?)
		local creature = creatures[key]
		if not creature or key == lastKey then return end
		lastKey = key
		local riftLook2 = riftLook(creature)
		local v4 = 3 - v
		local guiObject, guiObject2 = guiObjects[v], guiObjects[v4]
		guiObject2.Image = creature.Art
		if flag then
			guiObject.ImageTransparency = 1
			guiObject2.ImageTransparency = 0
			list[v4].Scale = 1
		else
			tween(guiObject, 0.18, { ImageTransparency = 1 })
			tween(list[v], 0.18, { Scale = 0.94 })
			guiObject2.ImageTransparency = 1
			list[v4].Scale = 1.06
			tween(guiObject2, 0.22, { ImageTransparency = 0 })
			tween(list[v4], 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			uiScale7.Scale = 0.96
			tween(uiScale7, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
			canvasGroup2.GroupTransparency = 0.6
			tween(canvasGroup2, 0.18, { GroupTransparency = 0 })
		end
		v = v4
		tween(imageLabel7, 0.25, { ImageColor3 = riftLook2.glow })
		tween(imageLabel8, 0.3, {
			ImageTransparency = if creature.Chance <= 1 then 0.45
				elseif creature.Rarity == "Divine" then 0.55
				elseif creature.Rarity == "Secret" then 0.8
				else 0.88,
			ImageColor3 = riftLook2.rays or fromRGB(230, 210, 255),
		})
		stroke2.Color = riftLook2.edge
		textLabel.Text = string.upper(creature.Rarity)
		vgrad2.Color = ColorSequence.new(riftLook2.label, riftLook2.label:Lerp(color, 0.45))
		textLabel.TextColor3 = if creature.Rarity == "Secret" then color else white
		textLabel2.Text = creature.Name
		textLabel3.Text = string.format("%g%%", creature.Chance)
		grad2.Color = ColorSequence.new(white, riftLook2.edge)
		textLabel4.Text = oneIn(creature.Chance)
		textLabel4.TextColor3 = if creature.Chance <= 1 then fromRGB(255, 226, 140) else fromRGB(214, 200, 240)
		textLabel5.Text = "+" .. tostring(creature.Bonus) .. "%"
		textLabel6.Text = riftVs(creature.Bonus, false)
	end

	local imageLabel9 = new("ImageLabel", {
		Name = "FrameAura", BackgroundTransparency = 1, Image = ShopFxAssets.CardGlow, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 144, 144),
		SliceScale = 0.6,
		Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(720, 396), ImageColor3 = fromRGB(170, 90, 255),
		ImageTransparency = 0.5,
		ZIndex = 0,
	}, frame)
	animate(function(x) imageLabel9.ImageTransparency = math.sin(x * 0.8) * 0.1 + 0.48 end)

	new("ImageLabel", {
		Name = "Frame",
		BackgroundTransparency = 1,
		Image = art.Frame,
		ScaleType = Enum.ScaleType.Stretch,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10,
	}, canvasGroup)
	local function maskLayer(name: string, imageColor: Color3)
		local imageLabel = new("ImageLabel", {
			Name = name,
			BackgroundTransparency = 1,
			Image = art.FrameMask,
			ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = imageColor,
			ZIndex = 11,
		}, canvasGroup)
		return
			imageLabel,
			new("UIGradient", { Offset = Vector2.new(-1.2, 0), Transparency = NumberSequence.new(1) }, imageLabel)
	end

	local _, v4 = maskLayer("FrameEnergy", fromRGB(196, 120, 255))
	v4.Transparency = bandSeq(0.38, 0.05)
	local _, v5 = maskLayer("FrameSheen", fromRGB(240, 232, 255))
	v5.Rotation = 24
	v5.Transparency = bandSeq(0.45, 0.07)
	local _, v6 = maskLayer("FrameReflection", fromRGB(170, 110, 255))
	v6.Rotation = 90
	v6.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.7),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.78),
	})
	v6.Offset = Vector2.new(0, 0)
	local imageLabel10 = maskLayer("FramePulse", fromRGB(190, 110, 255))
	imageLabel10.ImageTransparency = 1
	animate(function(x)
		local remainder = x % 10
		v4.Offset = Vector2.new(math.clamp(remainder / 2.4, 0, 1) * 2.4 + -1.2, 0)
		v5.Offset = Vector2.new(math.clamp((remainder - 5) / 2.6, 0, 1) * 2.4 + -1.2, 0)
		v6.Offset = Vector2.new(0, math.sin(x * 0.35) * 0.15)
	end)
	for i, v7 in ipairs({
		{ 105, 95, 66 },
		{ 1566, 97, 66 },
		{ 103, 837, 66 },
		{ 1568, 835, 66 },
		{ 838, 85, 42 },
		{ 837, 846, 42 },
		{ 95, 460, 32 },
		{ 1578, 461, 32 },
	}) do
		local imageLabel11 = img(
			canvasGroup,
			ShopFxAssets.Glow,
			v7[3],
			UDim2.fromOffset(v7[1] * (185 / 418), v7[2] * (185 / 418)),
			{ Name = "CrystalGlow", ImageColor3 = fromRGB(200, 126, 255), ImageTransparency = 0.5, ZIndex = 12 }
		)
		local v8 = i * 1.37
		local v9 = if i <= 4 then 0.32 else 0.42
		animate(function(x)
			imageLabel11.ImageTransparency = v9 + (math.sin(x * 0.9 + v8) * 0.5 + 0.5) * 0.24
		end)
	end
	for i, v7 in ipairs({ { 105, 95 }, { 1568, 835 }, { 1566, 97 }, { 838, 85 }, { 103, 837 } }) do
		sparkle(
			canvasGroup,
			UDim2.fromOffset(v7[1] * (185 / 418), v7[2] * (185 / 418)),
			16,
			fromRGB(240, 220, 255),
			i * 1.7
		).ZIndex = 13
	end

	for i = 1, 3 do
		local imageLabel11 = img(canvasGroup, ShopFxAssets.Sparkle, 14, UDim2.fromOffset(0, 0), {
			ImageColor3 = fromRGB(240, 225, 255),
			ZIndex = 13,
		})
		local yOffset = if i == 2 then 156325 / 418 else 37.61961722488038
		local v7 = i * 2.3
		animate(function(x)
			local remainder = (x * 0.07 + v7 * 0.21) % 1
			imageLabel11.Position = smoothPos(imageLabel11, udim, (180 + remainder * 1310) * (185 / 418), yOffset)
			imageLabel11.ImageTransparency = math.abs(remainder - 0.5) * 0.75 * 2 + 0.25
			imageLabel11.Rotation = x * 60
		end)
	end

	img(canvasGroup, ShopFxAssets.Glow, UDim2.fromOffset(440, 130), UDim2.fromOffset(220, 74), {
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = fromRGB(6, 0, 16),
		ImageTransparency = 0.35,
		ZIndex = 13,
	})
	local imageLabel11 = img(canvasGroup, ShopFxAssets.Glow, UDim2.fromOffset(380, 110), UDim2.fromOffset(210, 62), {
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = fromRGB(150, 70, 255),
		ImageTransparency = 0.72,
		ZIndex = 13,
	})
	animate(function(x) imageLabel11.ImageTransparency = math.sin(x * 0.8) * 0.08 + 0.7 end)
	local textLabel7 = text(canvasGroup, riftVault2.Title, 38, white, 3.6, {
		Position = UDim2.fromOffset(56, 36),
		Size = UDim2.fromOffset(0, 46),
		AutomaticSize = Enum.AutomaticSize.X,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
	})
	grad(textLabel7, { { 0, white }, { 0.55, fromRGB(232, 210, 255) }, { 1, fromRGB(196, 150, 255) } })
	local frame19 = new("Frame", {
		Position = UDim2.fromOffset(58, 83),
		Size = UDim2.fromOffset(400, 30),
		BackgroundTransparency = 1,
		ZIndex = 14,
	}, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame19)
	local frame20 = new("Frame", {
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = white,
		LayoutOrder = 1,
		ZIndex = 14,
	}, frame19)
	corner(frame20, 9)
	grad(frame20, { { 0, fromRGB(98, 50, 180) }, { 1, fromRGB(46, 16, 96) } })
	local stroke3 = stroke(frame20, 2, fromRGB(206, 150, 255), true)
	stroke3.Transparency = 0.25
	gloss(frame20, 9, 0.8, 15)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, frame20)
	text(frame20, riftVault2.Product, 21, white, 2.4, {
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 16,
	})
	local textButton = new("TextButton", {
		Name = "ComingSoon",
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = fromRGB(24, 16, 40),
		BackgroundTransparency = 0.15,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 2,
		ZIndex = 14,
	}, frame19)
	corner(textButton, 9)
	local stroke4 = stroke(textButton, 2, fromRGB(150, 120, 200), true)
	stroke4.Transparency = 0.35
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, textButton)

	regionLabel(text(textButton, "", 17, fromRGB(214, 204, 236), 1.8, {
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 16,
	}), "NOT AVAILABLE IN YOUR REGION", nil, textButton)
	local scale = new("UIScale", {}, textButton)
	UIFeedback.BindPop(textButton, { scale = scale, sound = true })
	textButton.Activated:Connect(function()
		pcall(NoticeBanner.Show, "THE RIFT VAULT", "Rift Eggs can't be bought in your region", "info")
	end)

	if riftVault2.Upcoming then
		local frame21 = new("Frame", {
			Name = "VoidSpear",
			Position = UDim2.fromOffset(48, 344),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = fromRGB(20, 10, 40),
			BackgroundTransparency = 0.15,
			ZIndex = 14,
		}, canvasGroup)
		corner(frame21, 8)
		local stroke5 = stroke(frame21, 1.6, fromRGB(160, 100, 255), true)
		stroke5.Transparency = 0.3
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, frame21)
		text(frame21, "+ " .. riftVault2.Upcoming .. " • SOON", 13, fromRGB(214, 196, 245), 1.4, {
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 15,
		})
	end
	local flag = false
	uiScale:GetPropertyChangedSignal("Scale"):Connect(function()
		if uiScale.Scale < 0.95 then
			flag = true
			return
		end
		if flag then
			flag = false
			imageLabel10.ImageTransparency = 0.45
			tween(imageLabel10, 0.9, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
		end
	end)

	local function obsidianPanel(name: string, yOffset: number, yOffset2: number)
		local frame21 = new("Frame", {
			Name = name,
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.fromOffset(740, yOffset2),
			BackgroundColor3 = white,
			ZIndex = 2,
			ClipsDescendants = false,
		}, frame)
		corner(frame21, 18)
		grad(frame21, { { 0, fromRGB(44, 22, 82) }, { 0.5, fromRGB(22, 10, 46) }, { 1, fromRGB(10, 4, 24) } })
		local imageLabel = new("ImageLabel", {
			Name = "Nebula",
			BackgroundTransparency = 1,
			Image = art.Background,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = 0.82,
			ZIndex = 2,
		}, frame21)
		corner(imageLabel, 18)
		corner(studs(frame21, 26, 0.93, 2), 18)
		local stroke5 = stroke(frame21, 3, fromRGB(12, 4, 26), true)
		stroke5.Transparency = 0
		local frame22 = new("Frame", {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, frame21)
		corner(frame22, 15)
		local parent = stroke(frame22, 2, fromRGB(190, 130, 255), true)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(0.5, 0.75),
				NumberSequenceKeypoint.new(1, 0.45),
			}),
		}, parent)
		glintRim(frame21, 18, ColorSequence.new(fromRGB(200, 150, 255)), 22, 2, 1, 3)
		return frame21
	end

	local frame21 = obsidianPanel("Showcase", 424, 228)
	local textLabel8 = text(frame21, "EXCLUSIVE CREATURES", 20, fromRGB(236, 220, 255), 2.2, {
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.fromOffset(300, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	})
	grad(textLabel8, { { 0, white }, { 1, fromRGB(210, 170, 255) } })

	local result = InfoTip.Attach(frame21, {
		position = UDim2.fromOffset(248, 20), size = 22, z = 8, title = "INCOME BONUS",
		body = function() return riftInfo(creatures[lastKey] or creatures[#creatures]) end,
	})
	local function placeTip()
		if textLabel8.TextBounds.X > 0 then
			result.Position = UDim2.fromOffset(
				18 + textLabel8.TextBounds.X / math.max(0.01, textLabel8.AbsoluteSize.X / 300) + 10,
				20
			)
		end
	end
	textLabel8:GetPropertyChangedSignal("TextBounds"):Connect(placeTip)
	task.defer(placeTip)

	text(frame21, "DROP CHANCE  •  INCOME BONUS vs YOUR BEST ANIMAL", 13, fromRGB(196, 180, 230), 1.4, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 12),
		Size = UDim2.fromOffset(470, 18),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 6,
	})
	local scrollingFrame = new("ScrollingFrame", {
		Name = "Cards", Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ScrollBarImageColor3 = fromRGB(200, 160, 255), CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ZIndex = 6,
		ClipsDescendants = true,
	}, frame21)
	local cards = {}
	local currentValue2
	local function setLifted(card2, lifted: boolean)
		tween(card2.lift, 0.14, { Scale = if lifted then 1.05 else 1 }, Enum.EasingStyle.Back)
		tween(card2.face, 0.14, { Position = UDim2.fromOffset(0, if lifted then -5 else 0) })
		tween(card2.glow, 0.18, { ImageTransparency = if lifted then math.max(0, card2.glowA - 0.35) else card2.glowA })
		card2.rim.Thickness = if lifted then 3 else 2
	end
	local function focus(p: number, flag: boolean)
		if flag and p ~= lastKey then UIFeedback.Play("Popup", 1.45) end
		showSpot(p)
	end
	local function buildCard(p: number, creature)
		local look = riftLook(creature)
		local isDivine = creature.Rarity == "Divine"
		local isSecret = creature.Rarity == "Secret"
		local flag = creature.Chance <= 1
		local flag2 = not flag and creature.Chance <= 4
		local w = if flag then 146 elseif flag2 then 128 else 98
		local h = if flag then 194 elseif flag2 then 174 else 146
		local v = if flag then 34 elseif flag2 then 26 else 18
		local slot = new("Frame", {
			Name = "Card" .. p,
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, scrollingFrame)
		local body = new(
			"Frame",
			{ Name = "Body", Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ZIndex = 6 },
			slot
		)
		new("UIScale", { Name = "ModeScale" }, body)

		local glow = new("ImageLabel", {
			Name = "Halo", BackgroundTransparency = 1, Image = ShopFxAssets.CardGlow, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 144, 144),
			SliceScale = if flag then 0.5 elseif flag2 then 0.42 else 0.35,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, v, 1, v), ImageColor3 = look.glow,
			ImageTransparency = look.glowA,
			ZIndex = 6,
		}, body)
		if isDivine then
			animate(function(x)
				if currentValue2 ~= p and currentValue ~= p then
					glow.ImageTransparency = look.glowA + math.sin(x * 1.6 + p) * 0.12
				end
			end)
		end
		if flag or flag2 then
			local frame = new("Frame", {
				Name = "TierFrame",
				Position = UDim2.fromOffset(-2, -2),
				Size = UDim2.new(1, 4, 1, 4),
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, body)
			corner(frame, 14)
			local parent = stroke(frame, if flag then 3.5 else 2.5, white, true)
			local uiGradient = new("UIGradient", {
				Color = if flag
					then ColorSequence.new({
						ColorSequenceKeypoint.new(0, fromRGB(255, 238, 150)), ColorSequenceKeypoint.new(0.35, fromRGB(232, 150, 30)),
						ColorSequenceKeypoint.new(0.5, fromRGB(255, 250, 220)), ColorSequenceKeypoint.new(0.65, fromRGB(232, 150, 30)), ColorSequenceKeypoint.new(1, fromRGB(255, 238, 150)),
					})
					else ColorSequence.new({
						ColorSequenceKeypoint.new(0, fromRGB(236, 226, 255)),
						ColorSequenceKeypoint.new(0.5, fromRGB(160, 120, 240)),
						ColorSequenceKeypoint.new(1, fromRGB(236, 226, 255)),
					}),
			}, parent)
			animate(function(x) uiGradient.Rotation = (x * (flag and 40 or 25) + p * 30) % 360 end)
		end
		corner(new("Frame", {
			Name = "Shadow",
			Position = UDim2.fromOffset(0, 5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = black,
			BackgroundTransparency = 0.45,
			ZIndex = 6,
		}, body), 12)

		local face = new("TextButton", {
			Name = "Face",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 7,
			ClipsDescendants = false,
		}, body)
		corner(face, 12)
		local lift = new("UIScale", { Name = "Lift" }, face)
		grad(face, { { 0, look.top }, { 0.45, look.mid }, { 1, look.bot } })
		corner(studs(face, 18, 0.9, 7), 12)
		if isSecret then
			local imageLabel = new("ImageLabel", {
				Name = "Cracks",
				BackgroundTransparency = 1,
				Image = "rbxassetid://139058153214684",
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = fromRGB(170, 90, 255),
				ImageTransparency = 0.7,
				ZIndex = 7,
			}, face)
			corner(imageLabel, 12)
			animate(function(x)
				imageLabel.ImageTransparency = math.abs(math.sin(x * 2.3 + p * 1.7)) * 0.2
					+ 0.62
					+ (math.random() < 0.02 and -0.25 or 0)
			end)
		end

		local frame = new("Frame", {
			Name = "Art",
			Position = UDim2.fromOffset(1, 18),
			Size = UDim2.new(1, -2, 1, -56),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, face)
		img(frame, ShopFxAssets.Glow, w * 1.15, UDim2.fromScale(0.5, 0.48), {
			ImageColor3 = look.glow,
			ImageTransparency = if isDivine then 0.25 else 0.4,
			ZIndex = 8,
		})
		if isDivine then
			local imageLabel = img(frame, ShopFxAssets.Rays, w * 1.3, UDim2.fromScale(0.5, 0.45), {
				ImageColor3 = look.rays or fromRGB(240, 225, 255),
				ImageTransparency = if flag then 0.42 else 0.55,
				ZIndex = 8,
			})
			animate(function(x) imageLabel.Rotation = x * (flag and 12 or 8) + p * 40 end)
		end
		img(frame, ShopFxAssets.Glow, UDim2.new(0.8, 0, 0, 12), UDim2.new(0.5, 0, 1, -4), {
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = black,
			ImageTransparency = 0.35,
			ZIndex = 8,
		})
		img(frame, creature.Art, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), { Name = "Render", ZIndex = 9 })

		local frame22 = new("Frame", {
			Name = "InnerShade",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = black,
			ZIndex = 10,
		}, face)
		corner(frame22, 12)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(0.18, 1),
				NumberSequenceKeypoint.new(0.62, 1),
				NumberSequenceKeypoint.new(1, 0.25),
			}),
		}, frame22)
		local yOffset = if flag then 28 elseif flag2 then 25 else 21
		local textLabel = text(face, string.format("%g%%", creature.Chance), yOffset, white, if flag then 3 else 2.4, {
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.new(1, 0, 0, yOffset),
			ZIndex = 12,
		})
		grad(textLabel, if flag then {
			{ 0, fromRGB(255, 250, 220) },
			{ 0.5, fromRGB(255, 218, 100) },
			{ 1, fromRGB(240, 160, 40) },
		} else { { 0, white }, { 1, look.edge } })
		text(
			face,
			oneIn(creature.Chance),
			if flag or flag2 then 13 else 12,
			if flag then fromRGB(255, 230, 150) else fromRGB(220, 206, 245),
			1.4,
			{ Position = UDim2.fromOffset(0, yOffset + 1), Size = UDim2.new(1, 0, 0, 14), ZIndex = 12 }
		)

		local textLabel9 = text(face, creature.Name, 12, white, 1.4, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -40),
			Size = UDim2.new(1, -6, 0, 24),
			TextScaled = true,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			LineHeight = 0.9,
			ZIndex = 12,
		})
		new("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 8 }, textLabel9)
		local frame23 = new("Frame", {
			Name = "Bonus",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -10, 0, 32),
			BackgroundColor3 = fromRGB(8, 4, 18),
			BackgroundTransparency = 0.3,
			ZIndex = 11,
		}, face)
		corner(frame23, 9)
		local stroke5 = stroke(frame23, 1.4, look.edge, true)
		stroke5.Transparency = 0.5
		local frame24 = new("Frame", {
			Position = UDim2.fromOffset(0, 1),
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			ZIndex = 12,
		}, frame23)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame24)
		icon(frame24, "Cash", 19, UDim2.new(), { AnchorPoint = Vector2.zero, LayoutOrder = 1, ZIndex = 13 })
		text(frame24, "+" .. tostring(creature.Bonus) .. "%", if isDivine then 19 else 18, fromRGB(150, 255, 120), 2, {
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 13,
		})
		text(frame23, riftVs(creature.Bonus, true), 10, fromRGB(200, 190, 225), 1, {
			Position = UDim2.fromOffset(0, 19),
			Size = UDim2.new(1, 0, 0, 11),
			ZIndex = 12,
		})

		local frame25 = new("Frame", {
			Name = "Rarity",
			Position = UDim2.fromOffset(-3, -9),
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = white,
			ZIndex = 21,
		}, face)
		corner(frame25, 6)
		vgrad(frame25, look.label, look.label:Lerp(color, 0.45))
		stroke(frame25, 1.4, color, true)
		new("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, frame25)
		text(
			frame25,
			string.upper(creature.Rarity),
			11,
			if isSecret then color else white,
			if isSecret then 0 else 1.2,
			{ Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 22 }
		)

		local stroke6 = stroke(face, 2.5, color, true)
		stroke6.Transparency = 0
		local frame26 = new("Frame", {
			Name = "Bevel",
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ZIndex = 16,
		}, face)
		corner(frame26, 10)
		local rim2 = stroke(frame26, 2, look.edge, true)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(0.5, 0.6),
				NumberSequenceKeypoint.new(1, 0.25),
			}),
		}, rim2)
		gloss(face, 12, if isDivine then 0.78 else 0.86, 16)

		local parent = glintRim(
			face,
			12,
			look.cs,
			look.rimSpeed,
			if flag then 3 elseif isDivine then 2.5 else 2,
			look.rimA,
			17
		)
		if isDivine then glintRim(face, 12, look.cs, -look.rimSpeed * 0.7, 1.5, 0.6, 17) end
		if isSecret then
			animate(function(_) parent.Transparency = if math.random() < 0.06 then 0.6 else 0 end)
		end

		sweep(
			face,
			12,
			look.sweepPeriod,
			p * 0.83,
			if flag then 0.35 elseif isDivine then 0.45 else 0.6,
			look.cs,
			0.12,
			18
		)

		sparkle(face, UDim2.new(1, -6, 0, 6), 13, white, p * 1.3).ZIndex = 19
		if creature.Rarity ~= "Mythic" then
			sparkle(face, UDim2.new(0, 8, 1, -8), 11, look.edge, p * 2.1).ZIndex = 19
		end
		if isDivine then
			sparkle(face, UDim2.new(0, 10, 0, 34), 15, fromRGB(255, 240, 200), p * 0.6).ZIndex = 19
		end
		if flag then
			sparkle(face, UDim2.new(1, -10, 0.55, 0), 17, fromRGB(255, 226, 140), p * 0.9).ZIndex = 19
			sparkle(face, UDim2.new(0.5, 0, 0, -2), 15, fromRGB(255, 246, 210), p * 1.9).ZIndex = 19

			local frame27 = new("Frame", {
				Name = "Chase",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 3, 0, -9),
				Size = UDim2.fromOffset(0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = white,
				ZIndex = 21,
			}, face)
			corner(frame27, 6)
			vgrad(frame27, fromRGB(255, 236, 140), fromRGB(226, 146, 24))
			stroke(frame27, 1.4, color, true)
			new("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, frame27)
			text(frame27, "CHASE", 11, white, 1.2, {
				Size = UDim2.fromOffset(0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				ZIndex = 22,
			})
		end
		local card2 = {
			slot = slot,
			body = body,
			face = face,
			lift = lift,
			glow = glow,
			glowA = look.glowA,
			rim = rim2,
			w = w,
			h = h,
			i = p,
			look = look,
		}

		face.MouseEnter:Connect(function()
			if not mouseHover() then
				return
			end
			currentValue2 = p
			setLifted(card2, true)
			hoverShine(face, 12)
			focus(p, true)
		end)
		face.MouseLeave:Connect(function()
			if currentValue2 == p then currentValue2 = nil end
			if currentValue ~= p then setLifted(card2, false) end
			task.delay(0.12, function()
				if currentValue2 == nil and gui.Enabled then showSpot(currentValue) end
			end)
		end)
		face.Activated:Connect(function()
			local card3 = cards[currentValue]
			currentValue = p
			if card3 and card3 ~= card2 then setLifted(card3, false) end
			setLifted(card2, true)
			hoverShine(face, 12)
			if p ~= lastKey then
				focus(p, true)
			else
				UIFeedback.Play("Popup", 1.45)
			end
		end)
		return card2
	end
	for i, creature in ipairs(creatures) do
		cards[i] = buildCard(i, creature)
	end

	local prices = riftVault2.Prices or {}

	local frame22 = obsidianPanel("Prices", 660, 112)
	local v7 = prices[1] and prices[1].Robux / math.max(1, prices[1].Count) or 0

	local list5 = {}

	local v8 = {
		std = { fromRGB(196, 140, 255), fromRGB(140, 74, 236), fromRGB(84, 30, 176) },
		green = { fromRGB(150, 255, 96), fromRGB(84, 222, 58), fromRGB(40, 168, 44) },
		best = { fromRGB(255, 170, 240), fromRGB(196, 80, 255), fromRGB(96, 34, 200) },
	}
	for i, price in ipairs(prices) do
		local imageColors
		if price.Tag == "BEST VALUE" then
			imageColors = v8.best
		elseif price.Tag == "POPULAR" then
			imageColors = v8.green
		else
			imageColors = v8.std
		end
		local slot = new("Frame", {
			Name = "Price" .. i,
			Size = UDim2.fromOffset(162, 72),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, frame22)
		local scale2 = new("UIScale", { Name = "ModeScale" }, slot)

		local imageLabel12 = new("ImageLabel", {
			Name = "HoverGlow", BackgroundTransparency = 1, Image = ShopFxAssets.CardGlow, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 144, 144),
			SliceScale = 0.3,
			Position = UDim2.fromOffset(-11, -1), Size = UDim2.fromOffset(184, 84), ImageColor3 = imageColors[2],
			ImageTransparency = 0.75,
			ZIndex = 4,
		}, slot)
		local price2, frame23 = glossyButton(
			slot, imageColors[1], imageColors[2], imageColors[3], UDim2.fromOffset(162, 62), UDim2.fromOffset(0, 6),
			nil, 12, true
		)
		price2.Name = "Price"
		frame23.Size = UDim2.new(1, 0, 0, 38)
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Robux,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(30, 30),
			LayoutOrder = 1,
			ZIndex = 8,
		}, frame23)
		local textLabel9 = text(frame23, tostring(price.Robux), 30, white, 2.8, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 38),
			LayoutOrder = 2,
			ZIndex = 8,
		})
		LivePrice.Bind("RiftEgg" .. price.Count, price.Robux, function(p: number): boolean
			if not textLabel9.Parent then return false end
			textLabel9.Text = tostring(p)
			return true
		end)

		local function qtyText(): string
			local price3 = prices[1]
			local v = if price3 then LivePrice.Get("RiftEgg" .. price3.Count) / math.max(1, price3.Count) else v7
			local result = LivePrice.Get("RiftEgg" .. price.Count)
			local v9 = if v > 0 and price.Count > 1 then math.floor((1 - result / (price.Count * v)) * 100 + 0.5) else 0
			return tostring(price.Count) .. (price.Count == 1 and " EGG" or " EGGS")
				.. (if v9 > 0 then "  •  SAVE " .. v9 .. "%" else "")
		end
		local textLabel10 = text(price2, qtyText(), 15, white, 1.8, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.new(1, -8, 0, 18),
			ZIndex = 8,
		})
		if price.Count > 1 then
			local function upd(): boolean
				if not textLabel10.Parent then return false end
				textLabel10.Text = qtyText()
				return true
			end
			LivePrice.Bind("RiftEgg" .. price.Count, price.Robux, function(_: number)
				return upd()
			end)
			if prices[1] then
				LivePrice.Bind("RiftEgg" .. prices[1].Count, prices[1].Robux, function(_: number)
					return upd()
				end)
			end
		end

		sweep(
			price2,
			12,
			6,
			i * 1.4,
			if price.Tag then 0.45 else 0.62,
			if price.Tag == "BEST VALUE" then prismCS(0.12) else nil,
			0.1,
			7
		)
		if price.Tag then
			local frame24 = new("Frame", {
				Name = "Ribbon",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.fromOffset(if price.Tag == "BEST VALUE" then 108 else 86, 18),
				BackgroundColor3 = white,
				ZIndex = 9,
			}, price2)
			corner(frame24, 9)
			stroke(frame24, 1.8, color, true)
			if price.Tag == "BEST VALUE" then
				local uiGradient = new("UIGradient", { Color = colorSequence }, frame24)
				animate(function(x) uiGradient.Offset = Vector2.new(math.sin(x * 0.9) * 0.25, 0) end)
			else
				vgrad(frame24, fromRGB(255, 226, 96), fromRGB(240, 150, 30))
			end
			gloss(frame24, 9, 0.55, 10)
			text(frame24, price.Tag, 13, white, 1.6, { Size = UDim2.fromScale(1, 1), ZIndex = 11 })
		end
		price2.MouseEnter:Connect(function()
			if mouseHover() then
				tween(imageLabel12, 0.15, { ImageTransparency = 0.25 })
			end
		end)
		price2.MouseLeave:Connect(function()
			tween(imageLabel12, 0.2, { ImageTransparency = 0.75 })
		end)
		price2.Activated:Connect(function()
			purchase("RiftEgg" .. price.Count)
		end)
		list5[i] = { slot = slot, scale = scale2 }
	end
	local textLabel9 = text(frame22, "", 13, fromRGB(196, 180, 230), 1.4, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -20, 0, 16),
		ZIndex = 6,
	})
	regionLabel(textLabel9, "NOT AVAILABLE IN YOUR REGION")

	local lastValue
	local function layout(flag: boolean)
		if lastValue == flag then return end
		lastValue = flag
		local scale = if flag then 1.38 else 1
		local v = if flag then 12 else 8
		local maxValue = 0
		for _, card2 in ipairs(cards) do
			maxValue = math.max(maxValue, card2.h * scale)
		end
		local sum = 0
		for _, card2 in ipairs(cards) do
			sum += card2.w * scale
		end
		sum += v * (#cards - 1)

		local v9 = if sum < 724 then (724 - sum) / 2 else 10
		local xOffset = v9

		for _, card2 in ipairs(cards) do
			local xOffset2, yOffset = card2.w * scale, card2.h * scale
			card2.slot.Size = UDim2.fromOffset(xOffset2, yOffset)
			card2.slot.Position = UDim2.fromOffset(xOffset, maxValue + 20 - yOffset)
			card2.body:FindFirstChild("ModeScale").Scale = scale
			xOffset += xOffset2 + v
		end
		scrollingFrame.CanvasSize = UDim2.fromOffset(math.max(724, xOffset - v + v9), 0)
		scrollingFrame.ScrollBarThickness = if sum > 724 then 6 else 0
		local yOffset = maxValue + 54 + 18 + (flag and 8 or 0)
		frame21.Size = UDim2.fromOffset(740, yOffset)

		local yOffset2 = yOffset + 424 + 8
		frame22.Position = UDim2.fromOffset(0, yOffset2)
		local scale2 = if flag then 1.6 else 1
		local len = if flag then 2 else #list5
		local xOffset2, yOffset3 = scale2 * 162, scale2 * 72
		local v10 = if flag then 22 else 16
		local sum2 = len * xOffset2 + (len - 1) * v10
		for i, item in ipairs(list5) do
			local remainder = (i - 1) % len
			local rounded = math.floor((i - 1) / len)
			item.scale.Scale = scale2
			item.slot.Size = UDim2.fromOffset(xOffset2, yOffset3)
			item.slot.Position = UDim2.fromOffset(
				(740 - sum2) / 2 + remainder * (xOffset2 + v10),
				rounded * (yOffset3 + 12) + 16
			)
		end
		local rounded = math.ceil(#list5 / len)
		local yOffset4 = rounded * yOffset3 + 16 + (rounded - 1) * 12 + 26
		frame22.Size = UDim2.fromOffset(740, yOffset4)
		textLabel9.TextSize = if flag then 18 else 13
		frame.Size = UDim2.fromOffset(740, yOffset2 + yOffset4)
	end
	fn2 = layout
	layout(false)
	showSpot(currentValue, true)
	setLifted(cards[currentValue], true)

	local flag2 = false
	uiScale:GetPropertyChangedSignal("Scale"):Connect(function()
		if uiScale.Scale < 0.95 then
			flag2 = true
			for _, card2 in ipairs(cards) do
				card2.face.Position = UDim2.fromOffset(0, 14)
				card2.lift.Scale = 0.85
			end
		elseif flag2 then
			flag2 = false
			for i, card2 in ipairs(cards) do
				task.delay(i * 0.05 + 0.05, function()
					tween(
						card2.face,
						0.28,
						{ Position = UDim2.fromOffset(0, if i == currentValue then -5 else 0) },
						Enum.EasingStyle.Back
					)
					tween(card2.lift, 0.28, { Scale = if i == currentValue then 1.05 else 1 }, Enum.EasingStyle.Back)
				end)
			end
		end
	end)
	addReveal(frame, uiScale, nil, canvasGroup)
end

local list5 = {}

local cashes = { ShopFxAssets.Cash1, ShopFxAssets.Cash2, ShopFxAssets.Cash3, ShopFxAssets.Cash4 }
local powers = { ShopFxAssets.Power2, ShopFxAssets.Power3, ShopFxAssets.Power5 }
local powers2 = { ShopFxAssets.Power1, ShopFxAssets.Power2, ShopFxAssets.Power3, ShopFxAssets.Power5 }

local VoidSpearConfig = require(Shared:WaitForChild("VoidSpearConfig"))

local imageColor = fromRGB(214, 220, 236)
local function voidCharges()
	return LocalPlayer:GetAttribute("LuckCharges") or 0
end

local function spearFan(frame, xOffset: number, yOffset: number, count: number, count2: number, zIndex: number)
	local frame13 = new("Frame", {
		Name = "Fan",
		Size = UDim2.fromOffset(xOffset, yOffset),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, frame)
	local sum = count + count2
	img(frame13, ShopFxAssets.Glow, xOffset * (sum * 0.04 + 0.95), UDim2.fromOffset(xOffset / 2, yOffset * 0.5), {
		Name = "FanGlow", ImageColor3 = imageColor,
		ImageTransparency = math.max(0.18, 0.5 - sum * 0.025), ZIndex = zIndex,
	})
	img(frame13, ShopFxAssets.Glow, xOffset * 0.55, UDim2.fromOffset(xOffset / 2, yOffset * 0.42), {
		Name = "FanCore",
		ImageColor3 = white,
		ImageTransparency = 0.55,
		ZIndex = zIndex,
	})
	local vector2 = Vector2.new(xOffset / 2, yOffset * 0.98)
	local function row(count: number, p: number, p2: number, imageColor: Color3, p3: number)
		local v = p * 0.62
		for i = 1, count do
			local difference = i - (count + 1) / 2
			local degrees = difference * p2
			local angle = math.rad(degrees)
			local vector = vector2 + Vector2.new(math.sin(angle), -math.cos(angle)) * v
			local imageLabel = img(frame13, "rbxassetid://117669271733962", p, UDim2.fromOffset(vector.X, vector.Y), {
				Name = "Spear", Rotation = degrees - 45, ImageColor3 = imageColor,
				ZIndex = p3 + (count - math.floor(math.abs(difference) * 2)),
			})
			imageLabel.ScaleType = Enum.ScaleType.Fit
		end
	end
	local scaledYOffset = yOffset * 0.8
	if count2 > 0 then
		row(count2, scaledYOffset * 0.88, 64 / math.max(count2, 2), fromRGB(150, 154, 170), zIndex + 2)
	end
	row(count, scaledYOffset, math.min(22, 96 / math.max(count, 2)), white, zIndex + 20)
	return frame13
end

local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local function luckX(p: number): string
	if p >= 100 then return ("×%s"):format(NumberFormat.Abbreviate(math.floor(p + 0.5))) end
	return ("×%s"):format((("%.2f"):format(p)):gsub("0+$", ""):gsub("%.$", ""))
end

local function voidInfo(): string
	local luck = tonumber(LocalPlayer:GetAttribute("Luck")) or 1
	local luckMultiplier, chargedLuckCap = LuckySpinConfig.LuckMultiplier or 100, LuckySpinConfig.ChargedLuckCap or 10000
	local min = math.min(luck * luckMultiplier, math.max(luck, chargedLuckCap))

	return ("<b>×%d Luck for ONE throw</b> (max %s)\n%s• Your Luck: %s → <b>%s</b>\n• Multiplies ALL your Luck (spear, Index, landing)\n• Temporary: 1 Void Spear used per throw\n• Meter locked at PERFECT (+100%% throw Power)\n• Rarer creatures more likely, never guaranteed</font>"):format(
		luckMultiplier,
		luckX(chargedLuckCap),
		'<font color="#aab4cc">',
		luckX(luck),
		luckX(min)
	)
end

local function voidSpears()
	local bundles = VoidSpearConfig.Bundles
	if type(bundles) ~= "table" or #bundles == 0 then return end

	local frame = new("Frame", {
		Name = "VoidSpears",
		LayoutOrder = nextOrder(),
		Size = UDim2.fromOffset(740, 470),
		BackgroundTransparency = 1,
	}, list3)
	local canvasGroup = new("CanvasGroup", {
		Name = "Panel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(6, 6, 10),
		BackgroundTransparency = 0,
		ZIndex = 1,
	}, frame)
	corner(canvasGroup, 18)
	new("ImageLabel", {
		Name = "Background",
		BackgroundTransparency = 1,
		Image = "rbxassetid://123841223153561",
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, canvasGroup)
	local imageLabel = img(canvasGroup, ShopFxAssets.Glow, 260, UDim2.fromOffset(532.8, 120), {
		Name = "PortalGlow",
		ImageColor3 = fromRGB(225, 230, 255),
		ImageTransparency = 0.78,
		ZIndex = 2,
	})
	motes(canvasGroup, 9, 740, 470, fromRGB(230, 235, 255), 3)
	local frame13 = new("Frame", {
		Name = "Scrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, canvasGroup)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.3, 0.75),
			NumberSequenceKeypoint.new(0.42, 0.6), NumberSequenceKeypoint.new(1, 0.2),
		}),
	}, frame13)
	local frame14 = new(
		"Frame",
		{ Name = "Rim", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 30 },
		canvasGroup
	)
	corner(frame14, 18)
	local stroke2 = stroke(frame14, 2, imageColor, true)
	stroke2.Transparency = 0.55
	sweep(frame14, 18, 7, 0.4, 0.82, nil, 0.08, 29)

	local textLabel = text(canvasGroup, "VOID SPEARS", 40, white, 3.4, {
		Position = UDim2.fromOffset(22, 14),
		Size = UDim2.fromOffset(360, 46),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 10,
	})
	grad(textLabel, { { 0, white }, { 1, fromRGB(190, 198, 220) } })

	local result3 = InfoTip.Attach(canvasGroup, {
		position = UDim2.fromOffset(272, 37),
		size = 28,
		z = 14,
		title = "VOID SPEAR",
		body = voidInfo,
	})
	local function placeTip()
		if textLabel.TextBounds.X > 0 then
			result3.Position = UDim2.fromOffset(
				22 + textLabel.TextBounds.X / math.max(0.01, textLabel.AbsoluteSize.X / 360) + 12,
				37
			)
		end
	end
	textLabel:GetPropertyChangedSignal("TextBounds"):Connect(placeTip)
	task.defer(placeTip)

	local frame15 = new("Frame", {
		Position = UDim2.fromOffset(22, 64),
		Size = UDim2.fromOffset(470, 34),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame15)
	local function chip(layoutOrder: number, text2: string, textColor: Color3, flag: boolean?)
		local frame = new("Frame", {
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = fromRGB(14, 14, 20),
			BackgroundTransparency = 0.15,
			LayoutOrder = layoutOrder,
			ZIndex = 10,
		}, frame15)
		corner(frame, 15)
		stroke(frame, 1.6, imageColor, true).Transparency = 0.45
		new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }, frame)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		if flag then
			new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = "rbxassetid://123943967318800",
				Size = UDim2.fromOffset(24, 24),
				LayoutOrder = 1,
				ZIndex = 11,
			}, frame)
		end
		text(frame, text2, 18, textColor, 2, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 30),
			LayoutOrder = 2,
			ZIndex = 11,
		})
	end
	chip(1, "×100 LUCK", fromRGB(150, 255, 120), true)
	chip(2, "ONE THROW", white)
	chip(3, "PERFECT GUARANTEED", fromRGB(200, 236, 255))
	text(
		canvasGroup,
		"Each Void Spear powers ONE throw: ×100 Luck, a GUARANTEED Legendary or better creature and a locked PERFECT meter.",
		14,
		imageColor,
		1.6,
		{
			Position = UDim2.fromOffset(24, 102),
			Size = UDim2.fromOffset(470, 34),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 10,
		}
	)
	local frame16 = new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.fromOffset(150, 34),
		BackgroundColor3 = fromRGB(10, 10, 16),
		BackgroundTransparency = 0.1,
		ZIndex = 12,
	}, canvasGroup)
	corner(frame16, 17)
	stroke(frame16, 2, imageColor, true).Transparency = 0.25
	local uiScale = new("UIScale", {}, frame16)
	local textLabel2 = text(frame16, "YOU HAVE x0", 18, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = 13 })
	local flag = false
	local function renderOwn()
		if not flag then
			textLabel2.Text = ("YOU HAVE x%d"):format(voidCharges())
		end
	end
	renderOwn()
	LocalPlayer:GetAttributeChangedSignal("LuckCharges"):Connect(renderOwn)
	local udim = UDim2.fromOffset(532.8, 112)
	local imageLabel2 = img(canvasGroup, ShopFxAssets.Glow, 260, udim, {
		Name = "HeroGlow",
		ImageColor3 = imageColor,
		ImageTransparency = 0.3,
		ZIndex = 8,
	})
	local imageLabel3 = img(canvasGroup, "rbxassetid://117669271733962", 190, udim, { Name = "Hero", ZIndex = 9 })
	animate(function(x)
		imageLabel3.Position = smoothPos(imageLabel3, udim, 0, math.sin(x * 1.3) * -5)
		imageLabel3.Rotation = math.sin(x * 0.8) * 2
		imageLabel2.ImageTransparency = math.sin(x * 1.1) * 0.08 + 0.3
		imageLabel.ImageTransparency = math.sin(x * 0.7) * 0.06 + 0.78
	end)

	local len = #bundles

	local xOffset = math.floor((704 - (len - 1) * 12) / len)

	local list = { { 2, 0 }, { 4, 0 }, { 5, 3 }, { 7, 6 } }
	for i, bundle in ipairs(bundles) do
		local frame17 = new("Frame", {
			Name = bundle.Id,
			Position = UDim2.fromOffset(18 + (i - 1) * (xOffset + 12), 158),
			Size = UDim2.fromOffset(xOffset, 282),
			BackgroundTransparency = 1,
			ZIndex = 12,
		}, canvasGroup)
		local frame18 = new("Frame", {
			Name = "Face",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.08,
			ZIndex = 12,
		}, frame17)
		corner(frame18, 16)
		grad(frame18, { { 0, fromRGB(58, 60, 72) }, { 0.45, fromRGB(24, 25, 32) }, { 1, fromRGB(8, 8, 12) } })
		stroke(frame18, 2.5, if i == len then fromRGB(240, 244, 255) else fromRGB(150, 156, 176), true)
		gloss(frame18, 16, 0.9, 13)
		valueTag(frame18, bundle.Tag)
		local item = list[i] or { 3, 0 }
		local frame19 = spearFan(frame18, xOffset - 16, 124, item[1], item[2], 14)
		frame19.Position = UDim2.fromOffset(8, 24)
		if i >= 3 then
			sparkle(frame18, UDim2.fromOffset(xOffset - 30, 40), 14, white, i * 0.7).ZIndex = 50
		end
		if i == len then
			sparkle(frame18, UDim2.fromOffset(26, 70), 12, imageColor, 1.9).ZIndex = 50
		end
		local frame20 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 152),
			Size = UDim2.new(1, -20, 0, 44),
			BackgroundColor3 = black,
			BackgroundTransparency = 0.45,
			ZIndex = 40,
		}, frame18)
		corner(frame20, 12)
		local frame21 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 41 }, frame20)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame21)
		local frame22 = new("Frame", {
			Size = UDim2.fromOffset(36, 36),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 42,
		}, frame21)
		img(frame22, ShopFxAssets.Glow, 46, UDim2.fromScale(0.5, 0.5), {
			ImageColor3 = imageColor,
			ImageTransparency = 0.35,
			ZIndex = 42,
		})
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://117669271733962",
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 43,
		}, frame22)
		text(frame21, "+" .. bundle.Count, 32, white, 2.8, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 40),
			LayoutOrder = 2,
			ZIndex = 42,
		})
		local textLabel3 = text(frame18, ("%.1f R$ each"):format(bundle.Robux / bundle.Count), 12, imageColor, 1.2, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 198),
			Size = UDim2.new(1, -10, 0, 14),
			ZIndex = 40,
		})
		LivePrice.Bind(bundle.Id, bundle.Robux, function(x: number): boolean
			if textLabel3.Parent then
				textLabel3.Text = ("%.1f R$ each"):format(x / bundle.Count)
				return true
			end
			return false
		end)
		local buy, frame23 = glossyButton(
			frame18, top, result, result2, UDim2.new(1, -20, 0, 48), UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1), 10,
			true
		)
		buy.Name = "Buy"
		buy.ZIndex = 44
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Robux,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(32, 32),
			LayoutOrder = 1,
			ZIndex = 46,
		}, frame23)
		local textLabel4 = text(frame23, tostring(bundle.Robux), 30, white, 2.8, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 48),
			LayoutOrder = 2,
			ZIndex = 46,
		})
		LivePrice.Bind(bundle.Id, bundle.Robux, function(p: number): boolean
			if not textLabel4.Parent then return false end
			textLabel4.Text = tostring(p)
			return true
		end)
		local uiScale3 = new("UIScale", {}, frame17)
		buy.MouseEnter:Connect(function()
			if mouseHover() then
				tween(uiScale3, 0.12, { Scale = 1.03 })
			end
		end)
		buy.MouseLeave:Connect(function()
			tween(uiScale3, 0.12, { Scale = 1 })
		end)
		buy.Activated:Connect(function()
			if giftConfirm(bundle.Id) then
				return
			end

			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local voidSpear = remotes and remotes:FindFirstChild("VoidSpear")
			local success = false
			local result
			if voidSpear then
				success, result = pcall(function()
					return voidSpear:InvokeServer("BuyBundle", bundle.Id)
				end)
			end
			if not success or type(result) ~= "table" or not result.ok then
				local reason
				if success and type(result) == "table" then
					reason = tostring(result.reason or "Try again")
				else
					reason = "Try again"
				end
				if reason == "Coming soon" then
					pcall(
						NoticeBanner.Show,
						"PREVIEW PRICE",
						string.format("+%d Void Spears for %d Robux: not for sale yet", bundle.Count, bundle.Robux),
						"info"
					)
				elseif reason ~= "Slow down" then
					pcall(NoticeBanner.Show, "VOID SPEARS", reason, "info")
				end
			end
		end)
	end
	regionLabel(text(
		canvasGroup,
		"CONSUMABLE: each Void Spear is used up by one throw",
		12,
		fromRGB(190, 196, 214),
		1.3,
		{
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.new(1, -24, 0, 16),
			ZIndex = 20,
		}
	), "CONSUMABLE: each Void Spear is used up by one throw  •  NOT AVAILABLE IN YOUR REGION", "CONSUMABLE: each Void Spear is used up by one throw")

	local textButton = new("TextButton", {
		Name = "ViewOdds", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -26), Size = UDim2.fromOffset(190, 20), BackgroundTransparency = 1,
		Text = "VIEW VOID SPEAR ODDS",
		Font = Enum.Font.FredokaOne, TextSize = 14, TextColor3 = white,
		ZIndex = 22,
	}, canvasGroup)
	new("UIStroke", { Thickness = 1.5, Color = color }, textButton)
	textButton.Activated:Connect(function()
		showOdds("VoidBundle3")
	end)

	task.spawn(function()
		local voidSpearFx = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("VoidSpearFx", 30)
		if voidSpearFx then
			voidSpearFx.OnClientEvent:Connect(function(kind: string, p)
				if kind ~= "Purchased" or not gui.Enabled then return end
				local value = tonumber(textLabel2.Text:match("x(%d+)")) or 0
				local value2 = if type(p) == "table" and type(p.Charges) == "number" then p.Charges else voidCharges()
				flag = true
				local numberValue = Instance.new("NumberValue")
				numberValue.Value = value
				numberValue.Changed:Connect(function(x)
					textLabel2.Text = ("YOU HAVE x%d"):format(math.floor(x + 0.5))
				end)
				tween(numberValue, math.clamp(0.25 + 0.02 * (value2 - value), 0.3, 1), { Value = value2 })
				task.delay(1.1, function()
					flag = false
					numberValue:Destroy()
					renderOwn()
				end)
				uiScale.Scale = 1.35
				tween(uiScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
				local udim = UDim2.new(1, -93, 0, 35)
				local imageLabel = img(canvasGroup, ShopFxAssets.Glow, 40, udim, {
					ImageColor3 = fromRGB(150, 80, 255),
					ImageTransparency = 0.1,
					ZIndex = 60,
				})
				tween(imageLabel, 0.5, { Size = UDim2.fromOffset(220, 220), ImageTransparency = 1 })
				for i = 1, 8 do
					local angle = i / 8 * math.pi * 2
					local imageLabel4 = img(canvasGroup, "rbxassetid://123943967318800", 16, udim, { ZIndex = 61 })
					tween(imageLabel4, 0.6, {
						Position = udim + UDim2.fromOffset(math.cos(angle) * 80, math.sin(angle) * 60 + 20),
						Size = UDim2.fromOffset(34, 34),
						ImageTransparency = 1,
						Rotation = math.random(-150, 150),
					}, Enum.EasingStyle.Quart)
					task.delay(0.65, function() imageLabel4:Destroy() end)
				end
				task.delay(0.6, function() imageLabel:Destroy() end)
				local sound = new("Sound", {
					SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX"),
					SoundId = "rbxassetid://124088692755885",
					Volume = 0.7,
				}, game:GetService("SoundService"))
				sound:Play()
				sound.Ended:Once(function() sound:Destroy() end)
			end)
		end
	end)
end

local function packRow(packs, kind: string)
	local frame = new(
		"Frame",
		{ LayoutOrder = nextOrder(), Size = UDim2.fromOffset(740, 222), BackgroundTransparency = 1 },
		list3
	)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame)
	new("UIPadding", { PaddingTop = UDim.new(0, 14) }, frame)
	local xOffset = if #packs == 4 then 176 else 200
	for layoutOrder, def in ipairs(packs) do
		local result

		if kind == "Cash" then
			result = card(
				frame,
				UDim2.fromOffset(xOffset, 204),
				fromRGB(130, 248, 140),
				fromRGB(40, 200, 98),
				fromRGB(10, 120, 66)
			)
			sweep(result, 16, 6.5, layoutOrder * 1.6, 0.6, nil, 0.1, 3)
		else
			result = card(
				frame,
				UDim2.fromOffset(xOffset, 204),
				fromRGB(255, 226, 110),
				fromRGB(255, 168, 40),
				fromRGB(222, 96, 14)
			)
			sweep(result, 16, 6.5, layoutOrder * 1.9, 0.62, colorSequence2, 0.1, 3)
			for i, rotations in ipairs({ { 22, 30, -16 }, { xOffset - 22, 112, 18 } }) do
				local guiObject = icon(result, "Power", 30, UDim2.fromOffset(rotations[1], rotations[2]), {
					Rotation = rotations[3],
					ImageTransparency = 0.7,
					ZIndex = 2,
				})
				animate(function(x)
					guiObject.ImageTransparency = math.abs(math.sin(x * 1.7 + layoutOrder + i * 1.3)) * 0.35 + 0.55
				end)
			end
		end
		result.Parent.LayoutOrder = layoutOrder
		if def.Tag == "Most Value" then glintRim(result, 16, colorSequence2, 55, 3, 0.35, 6) end
		local udim = UDim2.new(0.5, 0, 0, 78)

		local frame13 = new("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 1,
		}, result)
		rays(frame13, UDim2.new(0.5, 0, 0, 74), 190, if layoutOrder % 2 == 0 then 18 else -18, 0.42)

		local frame14 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = udim,
			Size = UDim2.fromOffset(130, 110),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, result)
		local image
		if kind == "Cash" then
			image = cashes[layoutOrder]
		else
			image = (if #packs >= 4 then powers2 else powers)[layoutOrder]
		end
		if image and image ~= "" then
			img(frame14, image, UDim2.fromOffset(122, 122), UDim2.fromScale(0.5, 0.5), { ZIndex = 4 })
		else
			local text2 = kind == "Cash" and "Cash" or "Power"
			local list = ({
				{ { -18, 6, 0 }, { 18, -2, 1 } },
				{ { -24, 10, 0 }, { 22, 8, 1 }, { 0, -16, 2 } },
				{ { -32, 14, 0 }, { 0, 16, 1 }, { 32, 14, 2 }, { -16, -14, 3 }, { 16, -16, 4 } },
			})[math.min(layoutOrder, 3)]
			if kind == "Cash" then list = { { -20, 8, 0 }, { 20, -2, 1 } } end
			for i, item in ipairs(list) do
				icon(frame14, text2, if #list <= 2 then 70 else 58, UDim2.new(0.5, item[1], 0.5, item[2]), {
					Rotation = if i % 2 == 0 then 12 else -12,
					ZIndex = 4 + item[3],
				})
			end
		end
		wobble(frame14, 6, 2.5, layoutOrder * 0.9)
		if def.Tag == "Most Value" then
			sparkle(result, UDim2.fromOffset(26, 44), 22, white, 0.5)
			sparkle(result, UDim2.fromOffset(xOffset - 24, 64), 18, white, 2.2)
			sparkle(result, UDim2.fromOffset(xOffset - 40, 30), 14, white, 3.7)
		end
		valueTag(result, ("+%d%%"):format(math.round(def.Pct * 100)))

		local frame15 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 132),
			Size = UDim2.new(1, -18, 0, 28),
			BackgroundColor3 = fromRGB(0, 0, 0),
			BackgroundTransparency = 0.62,
			ZIndex = 5,
		}, result)
		corner(frame15, 14)
		local frame16 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, frame15)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame16)
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Icons[kind == "Cash" and "Cash" or "Power"],
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(24, 24),
			LayoutOrder = 1,
			ZIndex = 7,
		}, frame16)
		local label = text(frame16, "", 20, white, 2.2, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 28),
			LayoutOrder = 2,
			ZIndex = 7,
		})
		table.insert(list5, { label = label, def = def, kind = kind })
		priceButton(result, def.Robux, UDim2.new(1, -18, 0, 38), UDim2.new(0.5, 0, 1, -8), Vector2.new(0.5, 1), def.Id)
	end
end

local function refreshPacks()
	for _, item in ipairs(list4) do
		item()
	end
	local money = LocalPlayer:GetAttribute("Money") or 0
	local power = LocalPlayer:GetAttribute("Power") or 0
	for _, item in ipairs(list5) do
		if item.kind == "Cash" then
			item.label.Text = "+" .. NumberFormat.Money(RobuxShopConfig.CashBase(money) * item.def.Pct)
		else
			item.label.Text = "+"
				.. NumberFormat.Abbreviate(math.floor(RobuxShopConfig.PowerBase(power) * item.def.Pct)) .. " Power"
		end
	end
end

local function potionRow()
	local frame = new(
		"Frame",
		{ LayoutOrder = nextOrder(), Size = UDim2.fromOffset(740, 196), BackgroundTransparency = 1 },
		list3
	)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 14),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame)
	new("UIPadding", { PaddingTop = UDim.new(0, 14) }, frame)
	local list = {
		{
			Key = "TrainingPotion",
			Title = "x2 TRAINING POWER",
			Art = "rbxassetid://91888380548629",
			Look = { fromRGB(255, 150, 166), fromRGB(232, 66, 96), fromRGB(150, 20, 52) },
		},

	}
	for layoutOrder, item in ipairs(list) do
		local frame13 = card(frame, UDim2.fromOffset(262, 178), item.Look[1], item.Look[2], item.Look[3])
		frame13.Parent.LayoutOrder = layoutOrder
		sweep(frame13, 16, 7, layoutOrder * 1.7, 0.6, nil, 0.1, 3)
		local frame14 = new("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 1,
		}, frame13)
		rays(frame14, UDim2.fromOffset(58, 62), 150, if layoutOrder == 1 then 16 else -16, 0.45)
		local imageLabel = img(frame13, item.Art, UDim2.fromOffset(96, 96), UDim2.fromOffset(58, 64), { ZIndex = 4 })
		wobble(imageLabel, 6, 2.5, layoutOrder * 1.3)
		text(frame13, item.Title, 24, white, 2.8, {
			Position = UDim2.fromOffset(108, 14),
			Size = UDim2.fromOffset(146, 30),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextScaled = true,
			ZIndex = 5,
		})
		text(frame13, "15 MINUTES", 18, white, 2.2, {
			Position = UDim2.fromOffset(108, 46),
			Size = UDim2.fromOffset(146, 22),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
		})
		text(frame13, "Buying again adds 15 min", 14, fromRGB(240, 240, 250), 1.6, {
			Position = UDim2.fromOffset(108, 70),
			Size = UDim2.fromOffset(146, 18),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
		})
		priceButton(frame13, 9, UDim2.new(1, -18, 0, 40), UDim2.new(0.5, 0, 1, -8), Vector2.new(0.5, 1), item.Key)
		if item.Key == "LuckPotion" then
			regionLabel(text(frame13, "", 13, fromRGB(255, 226, 140), 1.6, {
				Position = UDim2.fromOffset(108, 90),
				Size = UDim2.fromOffset(150, 34),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			}), function() return "NOT AVAILABLE IN YOUR REGION" end)
			local textButton = new("TextButton", {
				Name = "ViewOdds", Position = UDim2.fromOffset(108, 104), Size = UDim2.fromOffset(146, 20), BackgroundTransparency = 1, Text = "VIEW ODDS CHANGE",
				Font = Enum.Font.FredokaOne, TextSize = 15, TextColor3 = white, TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 8,
			}, frame13)
			new("UIStroke", { Thickness = 1.6, Color = color }, textButton)
			textButton.Activated:Connect(function()
				showOdds("LuckPotion")
			end)
		else
			local textLabel = text(frame13, "", 17, fromRGB(255, 236, 140), 2, {
				Position = UDim2.fromOffset(108, 92),
				Size = UDim2.fromOffset(148, 24),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5,
				TextScaled = true,
			})
			table.insert(list4, function()
				local perHit2 = perHit()
				local flag = (tonumber(LocalPlayer:GetAttribute("BoostPowerLeft")) or 0) > 0
				textLabel.Text = perHit2 <= 0 and "Training gives 2x Power"
					or ("+%s → +%s a hit"):format(nowThen(if flag then perHit2 / 2 else perHit2, 2))
			end)
		end
	end
end

local function iconDisc(frame, position: UDim2, offset: number, p: number)
	local frame13 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(offset, offset),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.72,
		ZIndex = 3,
	}, frame)
	corner(frame13, offset)
	local stroke2 = stroke(frame13, 3, white, true)
	stroke2.Transparency = 0.55
	local frame14 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, frame13)
	rays(frame14, UDim2.fromScale(0.5, 0.5), offset * 1.25, p, 0.5)
	return frame13
end

local byIcon = {
	Cash = { fromRGB(130, 248, 140), fromRGB(40, 200, 98), fromRGB(10, 120, 66) },
	Power = { fromRGB(255, 226, 110), fromRGB(255, 168, 40), fromRGB(222, 96, 14) },
	Luck = { fromRGB(150, 255, 214), fromRGB(40, 214, 160), fromRGB(10, 128, 104) },
	Speed = { fromRGB(255, 176, 150), fromRGB(250, 92, 84), fromRGB(176, 22, 66) },
}
local function passCard(data)
	local v4 = byIcon[data.Icon] or { fromRGB(130, 214, 255), fromRGB(66, 156, 250), fromRGB(30, 98, 216) }
	local frame = card(list3, UDim2.fromOffset(740, 116), v4[1], v4[2], v4[3])
	glintRim(frame, 16, colorSequence2, 40, 3, 0.45, 6)
	if data.Icon == "Luck" then
		for i, v5 in ipairs({ { 100, 18 }, { 24, 96 }, { 108, 92 } }) do
			sparkle(frame, UDim2.fromOffset(v5[1], v5[2]), 16, fromRGB(200, 255, 220), i * 1.7)
		end
	end
	local frame13 = iconDisc(frame, UDim2.fromOffset(62, 58), 92, 16)
	wobble(
		icon(frame13, data.IconKey or data.Icon, 70, UDim2.fromScale(0.5, 0.5), { ZIndex = 5 }),
		8,
		2,
		math.random() * 3
	)
	local frame14 = new("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 8, 1, 4),
		Size = UDim2.fromOffset(if data.Badge then 62 else 42, 26),
		BackgroundColor3 = white,
		ZIndex = 6,
	}, frame13)
	corner(frame14, 13)
	stroke(frame14, 2.5, color, true)
	grad(frame14, { { 0, fromRGB(60, 64, 86) }, { 1, fromRGB(24, 26, 40) } })
	text(frame14, data.Badge or "x2", 17, white, nil, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
	text(frame, data.Name, 32, white, 3.2, {
		Position = UDim2.fromOffset(124, 12),
		Size = UDim2.fromOffset(380, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	local isX2Power = data.Id == "x2Power" or data.Id == "x2Cash" or data.Id == "x2Speed"
	text(
		frame,
		data.Id == "x2Cash" and v.Active() and "Double Essence and money from every animal!" or data.Desc,
		if isX2Power then 18 else 20,
		white,
		2.4,
		{
			Position = UDim2.fromOffset(124, if isX2Power then 48 else 54),
			Size = UDim2.fromOffset(400, if isX2Power then 24 else 44),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = 5,
		}
	)
	if isX2Power then
		local textLabel = text(frame, "", 23, fromRGB(255, 238, 150), 2.6, {
			Name = "Exact",
			Position = UDim2.fromOffset(124, 74),
			Size = UDim2.fromOffset(400, 28),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
		})
		table.insert(list4, function()
			local flag = LocalPlayer:GetAttribute("Pass_" .. data.Id) == true
			if data.Id == "x2Speed" then
				local success, machine = pcall(
					TrainingConfig.GetMachine,
					math.max(1, tonumber(LocalPlayer:GetAttribute("MachineLevel")) or 1)
				)
				local throwInterval = if success and machine then machine.ThrowInterval or machine.Interval else 0.5
				local ratio = perHit() / math.max(0.1, throwInterval)
				textLabel.Text = ratio <= 0 and ""
					or ((flag and "You own it: " or "") .. "+%s → +%s Power a second"):format(nowThen(ratio, 2))
			elseif data.Id == "x2Power" then
				local perHit2 = perHit()
				textLabel.Text = perHit2 <= 0 and ""
					or ((flag and "You own it: " or "") .. "+%s → +%s Power a hit"):format(nowThen(if flag then perHit2 / 2 else perHit2, 2))
			else
				local active = v.Active()
				local moneyPerSecond = tonumber(LocalPlayer:GetAttribute("MoneyPerSecond")) or 0
				local function m(p: number)
					if active then
						return v.Config.Format(p) .. " Essence/s"
					end
					return "$" .. NumberFormat.Abbreviate(p) .. "/s"
				end
				if flag then moneyPerSecond /= 2 end
				textLabel.Text = moneyPerSecond <= 0 and ""
					or ((flag and "You own it: " or "") .. "%s → %s"):format(
						"$" .. NumberFormat.Abbreviate(moneyPerSecond),
						m(moneyPerSecond * 2)
					)
			end
		end)
	end
	sweep(frame, 16, 6, math.random() * 6, 0.55, colorSequence2, 0.09, 4)
	instances[data.Id] = priceButton(
		frame, data.Robux, UDim2.fromOffset(156, 50), UDim2.new(1, -14, 0.5, -2), Vector2.new(1, 0.5), data.Id
	)
	if data.Id == "x2Luck" then
		regionLabel(text(frame, "", 15, fromRGB(255, 226, 140), 1.8, {
			Position = UDim2.fromOffset(124, 94),
			Size = UDim2.fromOffset(380, 18),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		}), function()
			return LocalPlayer:GetAttribute("Pass_x2Luck") == true
				and "PAUSED IN YOUR REGION: your pass is kept and resumes if allowed"
				or "NOT AVAILABLE IN YOUR REGION"
		end)

		local textButton = new("TextButton", {
			Name = "ViewOdds", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0.5, 26), Size = UDim2.fromOffset(156, 22), BackgroundTransparency = 1,
			Text = "VIEW ODDS CHANGE",
			Font = Enum.Font.FredokaOne, TextSize = 15, TextColor3 = white,
			ZIndex = 8,
		}, frame)
		new("UIStroke", { Thickness = 1.6, Color = color }, textButton)
		textButton.Activated:Connect(function()
			showOdds("x2Luck")
		end)
	end
end

local function refreshPassOwned()
	for k, instance in pairs(instances) do
		local owned = LocalPlayer:GetAttribute("Pass_" .. k) == true
		instance:SetAttribute("Owned", owned)
		local amount = instance:FindFirstChild("Amount", true)
		local robuxIcon = instance:FindFirstChild("RobuxIcon", true)
		local v = owned and not currentPlayer
		if not available(k) and not v then continue end
		if amount then
			amount.Text = v and "OWNED" or tostring(shownPrice(k))
		end
		if robuxIcon then robuxIcon.Visible = not v and LivePrice.Verified(k) ~= nil end
	end
end
for _, v4 in ipairs({ "x2Cash", "x2Power", "x2Luck", "x2Speed", "AutoTrain", "AutoSkip", "VIP" }) do
	LocalPlayer:GetAttributeChangedSignal("Pass_" .. v4):Connect(refreshPassOwned)
end

local function starterPack()
	local frame = card(
		list3,
		UDim2.fromOffset(740, 128),
		fromRGB(96, 240, 216),
		fromRGB(40, 190, 176),
		fromRGB(14, 116, 112)
	)
	sweep(frame, 16, 4.5, 0.3, 0.45, colorSequence2, 0.1, 4)
	glintRim(frame, 16, colorSequence2, 60, 3.5, 0.3, 6)
	for i, v in ipairs({ { 330, 20 }, { 470, 104 }, { 20, 110 } }) do
		sparkle(frame, UDim2.fromOffset(v[1], v[2]), 18, fromRGB(255, 246, 200), i * 1.4)
	end
	local textLabel = text(frame, "STARTER PACK", 32, white, 3.2, {
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.fromOffset(300, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	grad(textLabel, { { 0, fromRGB(255, 250, 150) }, { 1, fromRGB(255, 196, 40) } })
	text(frame, RobuxShopConfig.StarterPack.Desc, 17, white, 2, {
		Position = UDim2.fromOffset(18, 42),
		Size = UDim2.fromOffset(300, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	local frame13 = new("Frame", {
		Position = UDim2.fromOffset(18, 66),
		Size = UDim2.fromOffset(450, 52),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, frame)
	new(
		"UIListLayout",
		{
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10),
			VerticalAlignment = Enum.VerticalAlignment.Center,
		},
		frame13
	)

	local contents = RobuxShopConfig.StarterPack.Contents
	if not contents then
		contents = {}
		for _, item in ipairs(RobuxShopConfig.StarterPack.Items or {}) do
			if item.Kind == "Money" then
				table.insert(contents, { "Cash", "$" .. NumberFormat.Abbreviate(tonumber(item.MinAmount) or 0) .. "+" })
			elseif item.Kind == "Boost" then
				table.insert(contents, {
					item.Boost == "Power" and "Power" or "Luck",
					"x2 " .. tostring(item.Minutes) .. "m",
				})
			elseif item.Kind == "VoidCharge" then
				table.insert(contents, { "", tostring(item.Count) .. " Void", "rbxassetid://117669271733962" })
			end
		end
	end
	for i, content in ipairs(contents) do
		local frame14 = new("Frame", {
			Size = UDim2.fromOffset(104, 48),
			BackgroundColor3 = fromRGB(0, 0, 0),
			BackgroundTransparency = 0.6,
			ZIndex = 5,
		}, frame13)
		corner(frame14, 12)
		local state
		if content[3] then
			state = img(frame14, content[3], 36, UDim2.fromOffset(24, 24), { ZIndex = 6 })
		else
			state = icon(frame14, content[1], 36, UDim2.fromOffset(24, 24), { ZIndex = 6 })
		end
		wobble(state, 8, 1.5, i)
		text(frame14, content[2], 17, white, 2, {
			Position = UDim2.fromOffset(44, 0),
			Size = UDim2.new(1, -48, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
		})
	end

	local worthRobux = RobuxShopConfig.StarterPack.WorthRobux
	if type(worthRobux) == "number" and worthRobux > RobuxShopConfig.StarterPack.Robux then
		local frame14 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -90, 0, 30),
			Size = UDim2.fromOffset(150, 32),
			BackgroundColor3 = white,
			Rotation = 4,
			ZIndex = 6,
		}, frame)
		corner(frame14, 10)
		stroke(frame14, 2.5, color, true)
		grad(frame14, { { 0, fromRGB(255, 120, 130) }, { 1, fromRGB(220, 30, 60) } })
		gloss(frame14, 10, 0.55, 7)
		text(
			frame14,
			("%d%% OFF!"):format(math.floor((1 - RobuxShopConfig.StarterPack.Robux / worthRobux) * 100)),
			21,
			white,
			2.2,
			{ Size = UDim2.fromScale(1, 1), ZIndex = 8 }
		)
		local uiScale = new("UIScale", {}, frame14)
		animate(function(x)
			uiScale.Scale = math.sin(x * 4) * 0.06 + 1
			frame14.Rotation = math.sin(x * 2) * 3 + 4
		end)
	end

	local price = priceButton(
		frame, RobuxShopConfig.StarterPack.Robux, UDim2.fromOffset(156, 50), UDim2.new(1, -14, 1, -16),
		Vector2.new(1, 1), "StarterPack"
	)
	local function syncOwned()
		local starterPackOwned = LocalPlayer:GetAttribute("StarterPackOwned") == true
		price:SetAttribute("Owned", starterPackOwned)
		local amount = price:FindFirstChild("Amount", true)
		local robuxIcon = price:FindFirstChild("RobuxIcon", true)
		if amount then
			amount.Text = starterPackOwned and "OWNED" or tostring(shownPrice("StarterPack"))
		end
		if robuxIcon then robuxIcon.Visible = not starterPackOwned end
	end
	syncOwned()
	LocalPlayer:GetAttributeChangedSignal("StarterPackOwned"):Connect(syncOwned)

	local function syncShown()
		(frame.Parent or frame).Visible = LocalPlayer:GetAttribute("StarterPackEligible") == true
			and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
	end
	syncShown()
	LocalPlayer:GetAttributeChangedSignal("StarterPackEligible"):Connect(syncShown)
	LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(syncShown)
end

local Show = require(Shared:WaitForChild("CodeReward")).Show

local function freeItem()
	local codes = card(
		list3,
		UDim2.fromOffset(740, 134),
		fromRGB(130, 214, 255),
		fromRGB(66, 156, 250),
		fromRGB(30, 98, 216)
	)
	codes.Name = "Codes"
	text(codes, "Codes", 32, white, 3.2, {
		Position = UDim2.fromOffset(22, 12),
		Size = UDim2.fromOffset(300, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	text(codes, "Enter a code for free rewards!", 19, white, 2.2, {
		Position = UDim2.fromOffset(22, 48),
		Size = UDim2.fromOffset(420, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	shine(codes, 16, 5, 2, 0.6)
	local frame = new("Frame", {
		Name = "CodeBox",
		Position = UDim2.fromOffset(22, 80),
		Size = UDim2.new(1, -204, 0, 42),
		BackgroundColor3 = fromRGB(16, 30, 70),
		BackgroundTransparency = 0.15,
		ZIndex = 5,
	}, codes)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
	new(
		"UIStroke",
		{ Color = fromRGB(10, 18, 44), Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
	local textBox = new("TextBox", {
		Name = "Input", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), Font = Enum.Font.FredokaOne,
		TextSize = 24,
		TextColor3 = white, PlaceholderText = "Enter code...", PlaceholderColor3 = fromRGB(150, 170, 215), Text = "", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
	}, frame)
	local redeem, frame13 = glossyButton(
		codes, top, result, result2, UDim2.fromOffset(156, 50), UDim2.new(1, -14, 0, 101), Vector2.new(1, 0.5), 10,
		true
	)
	redeem.Name = "Redeem"
	local textLabel = text(frame13, "REDEEM", 27, white, 2.8, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 50),
		ZIndex = 8,
	})
	local activated = false
	local function submit()
		if activated then return end
		local text2 = textBox.Text
		if text2:gsub("%s+", "") == "" then
			pcall(NoticeBanner.Show, "ENTER A CODE", "Type a code in the box first", "info")
		else
			activated = true
			textLabel.Text = "..."
			local redeemCode = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RedeemCode", 10)
			local success = false
			local result
			if redeemCode then
				success, result = pcall(function() return redeemCode:InvokeServer(text2) end)
			end
			activated = false
			textLabel.Text = "REDEEM"
			if success and type(result) == "table" and result.ok then
				local shown = type(result.items) == "table" and #result.items > 0 and pcall(Show, result.items)
				if not shown then
					pcall(NoticeBanner.Show, "CODE REDEEMED!", tostring(result.msg or "Rewards added"), "ok", 4)
				end
				textBox.Text = ""
			elseif success and type(result) == "table" and result.code == "Already" then
				pcall(NoticeBanner.Show, "ALREADY REDEEMED", "You already used this code", "warn")
			elseif success and type(result) == "table" and result.code == "Expired" then
				pcall(NoticeBanner.Show, "CODE EXPIRED", "This code has expired", "warn")
			elseif success and type(result) == "table" and result.code == "Invalid" then
				pcall(NoticeBanner.Show, "INVALID CODE", "That code doesn't exist", "warn")
			else
				pcall(
					NoticeBanner.Show,
					"TRY AGAIN",
					tostring(success and type(result) == "table" and result.msg or "The shop didn't answer"),
					"info"
				)
			end
		end
	end
	redeem.Activated:Connect(submit)
	textBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then submit() end
	end)
end

local function bestName(): string?
	local riftRefPet = LocalPlayer:GetAttribute("RiftRefPet")
	local v = if type(riftRefPet) == "string" then PetConfig.Get(riftRefPet) else nil
	if not v or (tonumber(LocalPlayer:GetAttribute("RiftRefIncome")) or 0) <= 0 then return nil end
	return (LocalPlayer:GetAttribute("RiftRefEclipse") == true and "Eclipse " or "") .. tostring(v.Name)
end
local function exclusiveInfo(name: string, p: number): string
	local v = p / 100 + 1
	local riftRefIncome = tonumber(LocalPlayer:GetAttribute("RiftRefIncome")) or 0
	local text2
	if riftRefIncome > 0 then
		text2 = ("• Your best animal: $%s/s → %s: <b>$%s/s</b>"):format(
			NumberFormat.Abbreviate(riftRefIncome),
			name,
			NumberFormat.Abbreviate(riftRefIncome * v)
		)
	else
		text2 = ("• e.g. best animal $100/s → %s: <b>$%s/s</b>"):format(name, NumberFormat.Abbreviate(v * 100))
	end
	return ("<b>+%d%% Income = ×%g your best animal's Money/s</b>\n<font color=\"#aab4cc\">%s\n• Measured against your best regular animal (its mutation and other exclusive creatures don't count)\n• Guaranteed: you get exactly this creature</font>"):format(
		p,
		v,
		text2
	)
end
local function exclusiveCreatures(exclusives)
	if type(exclusives) ~= "table" or type(exclusives.Creatures) ~= "table" then return end
	local creaturesById = {}
	for _, creature in ipairs(RobuxShopConfig.RiftVault.Creatures or {}) do
		creaturesById[creature.Id] = creature
	end
	local foundCreature
	local creatures = {}
	for _, creature in ipairs(exclusives.Creatures) do
		if creaturesById[creature.PetId] then
			if creature.Featured then
				foundCreature = creature
			else
				table.insert(creatures, creature)
			end
		end
	end
	local bonus = tonumber(exclusives.Bonus) or 1200

	local frame = new("Frame", {
		Name = "ExclusiveCreatures",
		LayoutOrder = nextOrder(),
		Size = UDim2.fromOffset(740, 682),
		BackgroundTransparency = 1,
	}, list3)
	guiObject = frame
	local canvasGroup = new("CanvasGroup", {
		Name = "Panel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		ZIndex = 1,
	}, frame)
	corner(canvasGroup, 18)
	grad(new("Frame", {
		Name = "Bg",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, canvasGroup), { { 0, fromRGB(46, 20, 92) }, { 0.5, fromRGB(22, 8, 50) }, { 1, fromRGB(8, 2, 20) } })
	local art = RobuxShopConfig.RiftVault.Art
	if type(art) == "table" and art.Background then
		new("ImageLabel", {
			Name = "Background",
			BackgroundTransparency = 1,
			Image = art.Background,
			ImageTransparency = 0.55,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
		}, canvasGroup)
	end
	local frame13 = new("Frame", {
		Name = "Scrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(8, 2, 20),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, canvasGroup)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.3, 0.6),
			NumberSequenceKeypoint.new(1, 0.15),
		}),
	}, frame13)
	img(canvasGroup, ShopFxAssets.Glow, 420, UDim2.fromOffset(370, 60), {
		Name = "TopGlow",
		ImageColor3 = fromRGB(176, 96, 255),
		ImageTransparency = 0.72,
		ZIndex = 2,
	})
	motes(canvasGroup, 10, 740, 682, fromRGB(214, 170, 255), 3)
	local frame14 = new(
		"Frame",
		{ Name = "Rim", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60 },
		canvasGroup
	)
	corner(frame14, 18)
	stroke(frame14, 2.5, fromRGB(200, 150, 255), true).Transparency = 0.3

	local textLabel = text(canvasGroup, exclusives.Title or "EXCLUSIVE CREATURES", 42, white, 3.6, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.new(1, -40, 0, 48),
		ZIndex = 10,
	})
	grad(textLabel, { { 0, white }, { 1, fromRGB(214, 180, 255) } })
	local textLabel2 = text(
		canvasGroup,
		exclusives.Tagline or "CHOOSE YOUR CREATURE — GUARANTEED!",
		22,
		fromRGB(255, 224, 120),
		2.4,
		{
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 58),
			Size = UDim2.new(1, -40, 0, 26),
			ZIndex = 10,
		}
	)
	grad(textLabel2, { { 0, fromRGB(255, 240, 170) }, { 1, fromRGB(255, 196, 70) } })
	if v.Active() then
		realmTag(canvasGroup, "FOR REALM I", UDim2.new(1, -16, 0, 14), Vector2.new(1, 0), 110, 30)
	end

	fromRGB(196, 120, 255)
	fromRGB(150, 70, 240)
	fromRGB(104, 36, 196)
	local function buyExclusive(data)
		if currentPlayer then
			pcall(NoticeBanner.Show, "CAN'T GIFT THIS", "Exclusive creatures can only be bought for yourself", "info")
			return
		end
		purchase(data.Key)
	end
	local function buyButton(frame, creature, size: UDim2, position: UDim2, anchorPoint: Vector2?)
		local offset = size.Y.Offset
		local buy, frame15 = glossyButton(frame, top, result, result2, size, position, anchorPoint, 10, true)
		buy.Name = "Buy"
		buy.ZIndex = 44
		buy:SetAttribute("ProductKey", creature.Key)
		buy:SetAttribute("PetId", creature.PetId)
		new("ImageLabel", {
			Name = "RobuxIcon",
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Robux,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(math.floor(offset * 0.66), math.floor(offset * 0.66)),
			LayoutOrder = 1,
			ZIndex = 46,
		}, frame15)
		local textLabel = text(frame15, tostring(creature.Robux), math.floor(offset * 0.6), white, 2.8, {
			Name = "Amount",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, offset),
			LayoutOrder = 2,
			ZIndex = 46,
		})
		if not available(creature.Key) then
			frame15.RobuxIcon.Visible = false
			textLabel.Text = "OFF"
			textLabel.TextSize = math.floor(offset * 0.45)
			buy.Activated:Connect(comingSoon)
			return buy
		end
		LivePrice.Bind(creature.Key, creature.Robux, function(p: number): boolean
			if not textLabel.Parent then return false end
			local live = LivePrice.Display(creature.Key)
			textLabel.Text = tostring(live)
			frame15.RobuxIcon.Visible = type(live) == "number"
			return true
		end)
		object[buy] = { key = creature.Key, amt = textLabel, icon = frame15.RobuxIcon }
		buy.Activated:Connect(function() buyExclusive(creature) end)
		return buy
	end
	local function rarityBadge(frame, rarity: string, position: UDim2, xOffset: number, zIndex: number)
		local frame15 = new("Frame", {
			Name = "Rarity",
			Position = position,
			Size = UDim2.fromOffset(xOffset, 24),
			BackgroundColor3 = white,
			ZIndex = zIndex,
		}, frame)
		corner(frame15, 12)
		if rarity == "Divine" then
			vgrad(frame15, fromRGB(255, 236, 128), fromRGB(222, 140, 18))
		else
			vgrad(frame15, fromRGB(96, 52, 170), fromRGB(28, 12, 60))
		end
		stroke(frame15, 2, color, true)
		gloss(frame15, 12, 0.6, zIndex + 1)
		text(frame15, string.upper(rarity), 16, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 2 })
		return frame15
	end
	local function guaranteedChip(frame, position: UDim2, anchorPoint: Vector2?, zIndex: number)
		local frame15 = new("Frame", {
			Name = "Guaranteed",
			AnchorPoint = anchorPoint or Vector2.zero,
			Position = position,
			Size = UDim2.fromOffset(122, 24),
			BackgroundColor3 = white,
			ZIndex = zIndex,
		}, frame)
		corner(frame15, 12)
		vgrad(frame15, fromRGB(130, 236, 110), fromRGB(40, 160, 60))
		stroke(frame15, 2, color, true)
		gloss(frame15, 12, 0.6, zIndex + 1)
		text(frame15, "✔ GUARANTEED", 15, white, 2, { Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 2 })
		frame15.Visible = false
		return frame15
	end
	local function incomeRow(frame, position: UDim2, textSize: number, zIndex: number, name: string, bonus2)
		local v = tonumber(bonus2) or bonus
		local frame15 = new("Frame", {
			Name = "Income",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = position,
			Size = UDim2.fromOffset(10, textSize + 6),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = zIndex,
		}, frame)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame15)
		icon(frame15, "Cash", textSize + 4, UDim2.new(), {
			AnchorPoint = Vector2.zero,
			LayoutOrder = 1,
			ZIndex = zIndex + 1,
		})
		local textLabel = text(frame15, "", textSize, white, textSize * 0.11, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, textSize + 6),
			LayoutOrder = 2,
			ZIndex = zIndex + 1,
		})
		local function put()
			local riftRefIncome = tonumber(LocalPlayer:GetAttribute("RiftRefIncome")) or 0
			if riftRefIncome > 0 then
				textLabel.Text = "$" .. NumberFormat.Abbreviate(riftRefIncome * (1 + v / 100)) .. "/s"
			else
				textLabel.Text = ("+%d%% INCOME"):format(v)
			end
		end
		put()
		LocalPlayer:GetAttributeChangedSignal("RiftRefIncome"):Connect(put)
		grad(textLabel, { { 0, fromRGB(200, 255, 150) }, { 1, fromRGB(110, 232, 70) } })
		local frame16 = new("Frame", {
			Size = UDim2.fromOffset(textSize, textSize),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			ZIndex = zIndex + 1,
		}, frame15)
		InfoTip.Attach(frame16, {
			position = UDim2.fromScale(0.5, 0.5),
			anchor = Vector2.new(0.5, 0.5),
			size = textSize - 2,
			z = zIndex + 2,
			title = "INCOME BONUS",
			body = function() return exclusiveInfo(name, v) end,
		})
		return frame15
	end
	local function creatureArt(
		frame,
		art: string,
		udim: UDim2,
		xOffset: number,
		yOffset: number,
		data,
		zIndex: number,
		p: number
	)
		img(frame, ShopFxAssets.Glow, xOffset * 1.5, udim, {
			Name = "ArtGlow",
			ImageColor3 = data.glow,
			ImageTransparency = 0.45,
			ZIndex = zIndex,
		})
		local imageLabel = img(frame, ShopFxAssets.Rays, xOffset * 1.6, udim, {
			Name = "ArtRays",
			ImageColor3 = data.rays or data.edge,
			ImageTransparency = 0.78,
			ZIndex = zIndex,
		})
		local imageLabel2 = img(
			frame,
			ShopFxAssets.Glow,
			UDim2.fromOffset(xOffset * 0.8, 22),
			udim + UDim2.fromOffset(0, yOffset * 0.47),
			{
				Name = "ArtShadow",
				ScaleType = Enum.ScaleType.Stretch,
				ImageColor3 = fromRGB(10, 2, 24),
				ImageTransparency = 0.3,
				ZIndex = zIndex,
			}
		)
		local imageLabel3 = img(frame, art, UDim2.fromOffset(xOffset, yOffset), udim, {
			Name = "Art",
			ZIndex = zIndex + 1,
		})
		for _, spec in RobuxShopConfig.RiftVault.Creatures do
			if spec.Art == art then
				local inspect = new("ImageButton", {
					Name = "InspectRift", Image = "", BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1), ZIndex = zIndex + 2,
				}, imageLabel3)
				inspect.Activated:Connect(function()
					require(Shared:WaitForChild("CreatureViewer")).Open({
						preview = true, petId = spec.Id, name = spec.Name, rarity = spec.Rarity,
						nowTitle = "COLLECTION", now = "Rift Vault", withTitle = "INCOME",
						with = PetConfig.GetDisplayIncomeText(PetConfig.Get(spec.Id)),
						note = "Drag to rotate. Scroll or pinch to zoom.",
					})
				end)
				break
			end
		end
		-- A missing promotional render should not leave a blank offer.
		task.delay(1.5, function()
			if imageLabel3.IsLoaded or not imageLabel3.Parent then return end
			for _, spec in RobuxShopConfig.RiftVault.Creatures do
				if spec.Art == art then
					local source = ReplicatedStorage.Assets.Pets:WaitForChild(spec.Id, 8)
					if not source or not imageLabel3.Parent or imageLabel3.IsLoaded then return end
					local frame3D = new("ViewportFrame", {
						BackgroundTransparency=1, Size=UDim2.fromScale(1,1), ZIndex=zIndex+1,
						Ambient=fromRGB(202,204,238), LightColor=white,
					}, imageLabel3)
					local model = require(Shared.ViewportModelCache).Clone(source)
					model.Parent = frame3D
					local cf, dims = model:GetBoundingBox()
					local cam = new("Camera",{FieldOfView=34},frame3D)
					cam.CFrame = CFrame.lookAt(cf.Position+Vector3.new(-0.45,0.2,-1).Unit*dims.Magnitude*1.52,cf.Position)
					frame3D.CurrentCamera = cam
					imageLabel3:GetPropertyChangedSignal("IsLoaded"):Connect(function()
						frame3D.Visible = not imageLabel3.IsLoaded
					end)
					break
				end
			end
		end)
		local uiScale = new("UIScale", {}, imageLabel2)
		animate(function(x)
			local sin = math.sin(x * 1.4 + p)
			imageLabel3.Position = smoothPos(imageLabel3, udim, 0, sin * -4)
			uiScale.Scale = 1 - sin * 0.05
			imageLabel.Rotation = x * 6 + p * 40
		end)
		return imageLabel3
	end

	local function view3D(
		frame,
		creature,
		creature2,
		look,
		size: UDim2,
		position: UDim2,
		anchorPoint: Vector2,
		textSize: number
	)
		local function open()
			local v4 = 1 + (tonumber(creature.Bonus) or bonus) / 100
			local riftRefIncome = tonumber(LocalPlayer:GetAttribute("RiftRefIncome")) or 0
			local riftRefIncome2 = if riftRefIncome > 0 then riftRefIncome else 100
			local success, result = pcall(function()
				require(Shared:WaitForChild("CreatureViewer")).Open({
					petId = creature.PetId, name = creature2.Name, rarity = creature2.Rarity, look = look, price = creature.Key, robux = creature.Robux,
					badge = ("×%g"):format(v4),
					nowTitle = riftRefIncome > 0 and "BEST REGULAR BASE" or "FOR EXAMPLE, AN ANIMAL WITH", now = "$"
						.. NumberFormat.Abbreviate(riftRefIncome2) .. "/s",
					withTitle = "THIS CREATURE EARNS", with = "$" .. NumberFormat.Abbreviate(riftRefIncome2 * v4)
						.. "/s",
					note = ("×%g base income of your best regular pet. Mutations excluded."):format(v4)
						.. (v.Active() and " It joins your Realm I animals." or ""),
					onBuy = function() buyExclusive(creature) end,
				})
			end)
			if not success then warn("[RobuxShop] viewer", result) end
		end
		local view3D2, frame15 = glossyButton(
			frame, fromRGB(214, 160, 255), fromRGB(150, 84, 240), fromRGB(92, 40, 184), size, position, anchorPoint, 10,
			true
		)
		view3D2.Name = "View3D"
		view3D2.ZIndex = 44
		text(frame15, "VIEW IN 3D", textSize, white, textSize * 0.12, {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, size.Y.Offset),
			LayoutOrder = 1,
			ZIndex = 46,
		})
		view3D2.Activated:Connect(open)
		return open
	end
	local function lift(frame, buy)
		local uiScale = new("UIScale", {}, frame)
		buy.MouseEnter:Connect(function()
			if mouseHover() then
				tween(uiScale, 0.12, { Scale = 1.02 })
			end
		end)
		buy.MouseLeave:Connect(function()
			tween(uiScale, 0.12, { Scale = 1 })
		end)
	end

	if foundCreature then
		local creature = creaturesById[foundCreature.PetId]

		local frame15 = new("Frame", {
			Name = foundCreature.Key,
			Position = UDim2.fromOffset(18, 94),
			Size = UDim2.fromOffset(704, 236),
			BackgroundTransparency = 1,
			ZIndex = 12,
		}, canvasGroup)
		local frame16 = new("Frame", {
			Name = "Face",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.05,
			ZIndex = 12,
		}, frame15)
		corner(frame16, 16)
		grad(frame16, { { 0, v2.top }, { 0.5, v2.mid }, { 1, v2.bot } })
		stroke(frame16, 3, v2.edge, true)
		gloss(frame16, 16, 0.9, 13)
		sweep(frame16, 16, v2.sweepPeriod, 0.3, 0.8, colorSequence2, 0.08, 13)
		creatureArt(frame16, creature.Art, UDim2.fromOffset(150, 118), 214, 240, v2, 14, 0.4)
		sparkle(frame16, UDim2.fromOffset(60, 40), 16, fromRGB(255, 226, 140), 0.3).ZIndex = 30
		sparkle(frame16, UDim2.fromOffset(252, 60), 13, white, 1.7).ZIndex = 30
		sparkle(frame16, UDim2.fromOffset(664, 40), 15, fromRGB(255, 226, 140), 2.6).ZIndex = 30
		local frame17 = new("Frame", {
			Name = "Featured",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 12),
			Size = UDim2.fromOffset(140, 26),
			BackgroundColor3 = white,
			Rotation = 3,
			ZIndex = 30,
		}, frame16)
		corner(frame17, 13)
		vgrad(frame17, fromRGB(255, 236, 128), fromRGB(234, 150, 24))
		stroke(frame17, 2.2, color, true)
		gloss(frame17, 13, 0.55, 31)
		shine(frame17, 13, 3, 0.5, 0.25).ZIndex = 31

		text(frame17, "GUARANTEED", 17, white, 2.2, {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 32,
		})

		rarityBadge(frame16, creature.Rarity, UDim2.fromOffset(300, 22), 92, 20)
		guaranteedChip(frame16, UDim2.fromOffset(400, 22), nil, 20)
		local textLabel3 = text(frame16, string.upper(creature.Name), 38, white, 3.4, {
			Position = UDim2.fromOffset(300, 52),
			Size = UDim2.fromOffset(386, 44),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 20,
		})
		grad(textLabel3, { { 0, fromRGB(255, 250, 225) }, { 1, fromRGB(255, 208, 96) } })
		local frame18 = incomeRow(frame16, UDim2.fromOffset(300, 98), 32, 20, creature.Name, foundCreature.Bonus)
		frame18.AnchorPoint = Vector2.zero
		local uiListLayout = frame18:FindFirstChildOfClass("UIListLayout")
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		local textLabel4 = text(
			frame16,
			((v.Active() and "Realm I: earns" or "Earns") .. " ×%g of your best animal, always"):format(
				1 + (tonumber(foundCreature.Bonus) or bonus) / 100
			),
			17,
			fromRGB(226, 210, 255),
			1.8,
			{
				Position = UDim2.fromOffset(300, 135),
				Size = UDim2.fromOffset(386, 20),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 20,
			}
		)
		if not v.Active() then
			local function putNote()
				local bestName2 = bestName()
				local riftRefIncome = tonumber(LocalPlayer:GetAttribute("RiftRefIncome")) or 0
				if bestName2 then
					textLabel4.Text = ("×%g of your best: %s (%s)"):format(
						1 + (tonumber(foundCreature.Bonus) or bonus) / 100,
						bestName2,
						if v.Active() then v.RateText(riftRefIncome) else "$" .. NumberFormat.Abbreviate(riftRefIncome) .. "/s"
					)
				end
			end
			putNote()
			for _, attributeName in ipairs({ "RiftRefIncome", "RiftRefPet", "RiftRefEclipse" }) do
				LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(putNote)
			end
			textLabel4.TextScaled = true
			new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 9 }, textLabel4)
		end
		local buy = buyButton(
			frame16,
			foundCreature,
			UDim2.fromOffset(214, 56),
			UDim2.fromOffset(300, 218),
			Vector2.new(0, 1)
		)
		view3D(
			frame16, foundCreature, creature, v2, UDim2.fromOffset(160, 56), UDim2.fromOffset(526, 218),
			Vector2.new(0, 1), 23
		)
		lift(frame15, buy)
	end

	local len = #creatures
	if len > 0 then
		local xOffset = math.floor((704 - (len - 1) * 12) / len)

		for i, creature in ipairs(creatures) do
			local creature2 = creaturesById[creature.PetId]
			local secret = secrets[creature2.Rarity] or secrets.Secret
			local frame15 = new("Frame", {
				Name = creature.Key,
				Position = UDim2.fromOffset((i - 1) * (xOffset + 12) + 18, 342),
				Size = UDim2.fromOffset(xOffset, 312),
				BackgroundTransparency = 1,
				ZIndex = 12,
			}, canvasGroup)
			local frame16 = new("Frame", {
				Name = "Face",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = white,
				BackgroundTransparency = 0.05,
				ZIndex = 12,
			}, frame15)
			corner(frame16, 16)
			grad(frame16, { { 0, secret.top }, { 0.5, secret.mid }, { 1, secret.bot } })
			stroke(frame16, 2.5, secret.edge, true)
			gloss(frame16, 16, 0.9, 13)
			sweep(frame16, 16, secret.sweepPeriod + i * 0.6, i * 1.3, 0.85, secret.cs, 0.08, 13)
			rarityBadge(frame16, creature2.Rarity, UDim2.fromOffset(10, 10), 84, 20)
			guaranteedChip(frame16, UDim2.new(1, -10, 0, 10), Vector2.new(1, 0), 20)
			creatureArt(frame16, creature2.Art, UDim2.fromOffset(xOffset / 2, 110), 136, 150, secret, 14, i * 1.1)
			sparkle(frame16, UDim2.fromOffset(xOffset - 26, 56), 12, secret.edge, i * 0.9).ZIndex = 30
			local textLabel3 = text(frame16, string.upper(creature2.Name), 20, white, 2.4, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 183),
				Size = UDim2.new(1, -12, 0, 24),
				TextScaled = false,
				ZIndex = 20,
			})
			view3D(
				frame16, creature, creature2, secret, UDim2.fromOffset(98, 28), UDim2.new(1, -8, 0, 8),
				Vector2.new(1, 0), 15
			)
			textLabel3.TextColor3 = if creature2.Rarity == "Divine" then fromRGB(255, 238, 180) else white
			incomeRow(frame16, UDim2.new(0.5, 0, 0, 205), 23, 20, creature2.Name, creature.Bonus)
			text(
				frame16,
				("×%g of your best animal"):format(1 + (tonumber(creature.Bonus) or bonus) / 100),
				14,
				fromRGB(226, 210, 255),
				1.6,
				{
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 233),
					Size = UDim2.new(1, -12, 0, 17),
					ZIndex = 20,
				}
			)
			local buy = buyButton(
				frame16,
				creature,
				UDim2.new(1, -20, 0, 46),
				UDim2.new(0.5, 0, 1, -12),
				Vector2.new(0.5, 1)
			)
			lift(frame15, buy)
		end
	end
	text(
		canvasGroup,
		"Each purchase gives the creature shown. No eggs, no random rewards.",
		14,
		fromRGB(200, 186, 230),
		1.4,
		{
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -24, 0, 16),
			ZIndex = 20,
		}
	)
	guiObject = nil
end

divider("Featured", "Featured")
-- Santa Shop lives in Featured, using the same scaled canvas and checkout.
-- Keep it self-contained so a missing portrait cannot break the other tabs.
do
	local function mountSanta()
		local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Purchase")
		local cache = require(Shared:WaitForChild("ViewportModelCache"))
		local art = require(Shared:WaitForChild("IndexArt"))
		local studio = RunService:IsStudio()
		local pos = UDim2.fromOffset
		local gold, mint = fromRGB(255, 221, 100), fromRGB(162, 255, 218)
		local mutations = require(Shared:WaitForChild("MutationConfig"))
		local panel = card(list3, pos(740,361), fromRGB(114,240,255), fromRGB(35,128,233), fromRGB(34,24,106))
		panel.Name = "SantaShop"
		local showcase =
			new("Frame", { Position = pos(0, 0), Size = pos(740, 230), BackgroundTransparency = 1, ZIndex = 5 }, panel)
  sweep(panel,16,4.5,0.3,0.45,colorSequence2,0.1,4)
  glintRim(panel,16,colorSequence2,60,3.5,0.3,6)
		sparkle(showcase, pos(131, 63), 18, fromRGB(255, 246, 200), 1.4)
		new("ImageLabel", {Name="EggRays", Image=ShopFxAssets.Rays, Position=pos(0,53), Size=pos(144,154),
			BackgroundTransparency=1, ImageColor3=gold, ImageTransparency=.42, ZIndex=5}, showcase)
		sparkle(showcase, pos(18, 108), 24, white, 2.7)
		sparkle(showcase, pos(121, 175), 21, gold, 0.3)
		sparkle(showcase, pos(26, 184), 15, gold, 2.1)
		-- Keep the FX associated with this card, so scrolling it away pauses them.
        local function tile(parent, class, x, y, w, h, bg, radius)
			local part = new(class, {
				Position = pos(x, y), Size = pos(w, h), BackgroundColor3 = bg, BorderSizePixel = 0, ZIndex = 5,
			}, parent)
			if class == "TextButton" then part.Text = "" end
			corner(part, radius)
			return part
		end
		local function caption(parent, words, x, y, w, h, size, tint)
			local label = text(parent, words, size, tint, if size >= 23 then 2.5 else 1.6, {
				Position = pos(x, y), Size = pos(w, h), TextScaled = true, TextWrapped = true, ZIndex = 10,
			})
			new("UITextSizeConstraint", { MaxTextSize = size }, label)
			return label
		end
		local function scene(parent, x, y, w, h)
			local frame = new("ViewportFrame", {
				BackgroundTransparency = 1, Position = pos(x, y), Size = pos(w, h),
				Ambient = fromRGB(199, 205, 226), LightColor = fromRGB(255, 241, 209),
				LightDirection = Vector3.new(-0.65, -1, -0.5), ZIndex = 6,
			}, parent)
			frame.CurrentCamera = new("Camera", { FieldOfView = 36 }, frame)
			return frame
		end

		-- A velvet ribbon above the display and a separate checkout shelf.
		local ribbon = tile(panel, "Frame", 6, 5, 728, 43, white, 12)
		ribbon.ZIndex = 3
		ribbon.ClipsDescendants = true
		for i = 0, 16 do
			local slash = tile(ribbon, "Frame", 2 + i * 46, -10, 16, 64, white, 3)
			slash.Rotation = 24
			slash.BackgroundTransparency = 0.89
		end
		grad(ribbon, {{0,fromRGB(24,113,214)}, {0.52,fromRGB(41,63,174)}, {1,fromRGB(70,23,134)}}, 10)
		stroke(ribbon, 1.5, gold, true)
		local shelf = tile(panel, "Frame", 7, 222, 726, 132, fromRGB(10, 26, 47), 12)
		shelf.ZIndex = 3
		shelf.BackgroundTransparency = 0.22
		stroke(shelf, 1.5, fromRGB(107, 196, 255), true)
		for i = 1, 3 do
			tile(shelf, "Frame", 180 * i + 2, 9, 2, 58, fromRGB(51, 99, 108), 1)
		end
		local aurora = tile(showcase,"Frame",4,51,732,168,white,12)
		aurora.ZIndex = 2
		aurora.ClipsDescendants = true
		grad(aurora,{{0,fromRGB(52,214,254)},{0.5,fromRGB(25,112,212)},{1,fromRGB(52,29,133)}},10)
		UIKit.studs(aurora, 18, 0.9, 2)
		for i = 0, 5 do
			local ball = tile(showcase, "Frame", 37 + 14 * i, 193 + math.abs(i - 2) * 1.5, 12, 12, white, 6)
			vgrad(ball, white, fromRGB(115, 204, 238))
		end
		local snow = tile(showcase, "Frame", 16, 201, 119, 8, white, 5)
		vgrad(snow, white, fromRGB(95, 180, 238))
		sparkle(showcase, pos(121, 193), 16, white, 1.9)
		local present = new(
			"ImageLabel",
			{
				Image = ShopFxAssets.Gift,
				Position = pos(10, 5),
				Size = pos(42, 42),
				Rotation = -11,
				BackgroundTransparency = 1,
				ZIndex = 8,
			},
			panel
		)
		local heading = caption(panel, "SANTA SHOP", 56, 7, 195, 38, 29, white)
		-- Falling ice follows the two edges of the pedestal, never the prices.
		local flakes = {}
		for i = 1, 12 do
			local px = if i % 3 == 0 then 8 else 4
			local flake = tile(showcase, "Frame", 8, 58, px, px, if i % 3 == 0 then gold else white, 2)
			flake.BackgroundTransparency = 1
			flake.ZIndex = 7
			table.insert(flakes, flake)
		end
		local eggView, wrapping, presentModel
		animate(function(t)
			if not showcase.Visible then
				return
			end
			present.Rotation = -9 + 5 * math.sin(t * 1.9)
			if eggView then
				eggView.Position = pos(0, 49 + math.sin(t * 2.2) * 3)
				if wrapping then
					wrapping.Position = pos(-1, 50 + math.sin(t * 2.2) * 3)
					wrapping.Rotation = 4 * math.sin(t * 1.65)
				end
				eggView.CurrentCamera.CFrame =
					CFrame.lookAt(Vector3.new(1.35 + math.sin(t * 1.5) * 1.75, 1.35, 10.05), Vector3.new(0, 0.29, 0))
			end
			for i, flake in flakes do
				local u = (t * (0.22 + 0.04 * (i % 3)) + i * 0.381) % 1
				local x = if i % 2 == 0 then 16 else 125
				flake.Position = pos(x + 10 * math.sin(i + t * 2.4), 55 + u * 144)
				flake.Rotation = 45 + u * 90
				flake.BackgroundTransparency = 1 - 0.86 * math.sin(math.pi * u)
			end
		end)
  heading.TextXAlignment=Enum.TextXAlignment.Left
  grad(heading,{{0,fromRGB(255,250,150)},{1,fromRGB(255,196,40)}})
		caption(
			panel,
			if studio then "SANTA EGG   •   STUDIO TEST" else "CHRISTMAS EGG",
			235,
			13,
			332,
			29,
			25,
			white
		)
		local details = glossyButton(
			panel,
			fromRGB(182, 140, 246),
			fromRGB(141, 90, 222),
			fromRGB(88, 47, 158),
			pos(144, 33),
			pos(579, 11),
			nil,
			10,
			true
		)
		details.Name = "SantaOdds"
		local oddsTitle = caption(details, "VIEW ODDS", 2, 0, 140, 32, 18, white)

		-- Faceted red enamel, a scalloped fur collar, raised gold buckle and a
		-- little offset pom-pom. All pieces are local to the shop viewport.
		local function buildEgg()
			local frame = scene(showcase, 0, 51, 152, 167)
			eggView = frame
			presentModel = new("Model", { Name = "RibbonEgg" }, frame)
			local asset = ReplicatedStorage:GetAttribute("WinterEggArt") or "rbxassetid://129024652356014"
			if asset then
				local art = new("ImageLabel", {
					Name = "ChristmasEgg", Image = asset, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
					Position = pos(-1, 50), Size = pos(150, 158), ZIndex = 6,
				}, showcase)
				wrapping = art
				local function update() frame.Visible = not art.IsLoaded end
				art:GetPropertyChangedSignal("IsLoaded"):Connect(update)
				update()
			end
			local red, dark = fromRGB(252,29,71), fromRGB(178,13,44)
			local ice = fromRGB(26,144,255)
			local amber = fromRGB(255, 166, 25)
			local function piece(cf, size, tint, ball)
				new("Part", {
					CFrame = cf, Size = size, Anchored = true, CanCollide = false, CastShadow = false,
					Shape = if ball then Enum.PartType.Ball else Enum.PartType.Block,
					Material = if tint==gold or tint==amber then Enum.Material.Metal else Enum.Material.SmoothPlastic,
					Color = tint,
				}, presentModel)
			end
			local function block(x,y,z,w,h,d,tint)
				piece(CFrame.new(x,y,z), Vector3.new(w,h,d), tint)
			end
			for i, w in { 2.45, 3.32, 3.88, 4.12, 4.12, 3.95, 3.62, 3.24, 2.85, 2.24, 1.55, 0.94 } do
				local y = (i - 6)*0.43
				local belt = i == 4 or i == 5
				local tint = if belt then red elseif i == 9 then white elseif i > 9 then dark else ice:Lerp(mint,i/15)
				for j = 0, 3 do
					piece(CFrame.new(0,y,0)*CFrame.Angles(0,j*math.pi/4,0), Vector3.new(w*0.42,0.44,w), tint)
				end
				if i < 9 and not belt then block(0,y,w/2,0.54,0.445,0.065,red) end
			end
			for j=0,13 do
				local a = j * math.pi/7
				piece(CFrame.new(1.38*math.sin(a),1.25,1.38*math.cos(a)), Vector3.one*0.72, white, true)
			end
			-- Gold circlet with ruby points and an icy star above the pom-pom.
			for i=0,9 do
				local ring = CFrame.Angles(0, i*math.pi/5, 0)
				piece(ring*CFrame.new(0,1.87,1.03), Vector3.new(.73,.18,.18), amber)
				local h = if i%2==0 then .51 else .35
				piece(ring*CFrame.new(0,2.04,1.04)*CFrame.Angles(0,0,math.pi/4),Vector3.new(h,h,.16),gold)
				piece(ring*CFrame.new(0,2.06,1.16),Vector3.one*.19,red,true)
				piece(ring*CFrame.new(0,-1.25,1.96), Vector3.new(1.34,.095,.13),gold)
			end
			for _, side in {-1,1} do
				local bow=CFrame.new(0,2.14,1.04)*CFrame.Angles(0,0,side*0.34)
				piece(bow*CFrame.new(side*0.78,0,0),Vector3.new(1.7,0.89,0.64),red,true)
				piece(bow*CFrame.new(side*0.91,0,0.22),Vector3.new(0.91,0.35,0.29),dark,true)
				piece(bow*CFrame.new(side*0.32,-0.43,0),Vector3.new(0.44,1.18,0.17),red)
			end
			piece(CFrame.new(0,2.21,1.45)*CFrame.Angles(0,0,math.pi/4),Vector3.new(.73,.73,.32),gold)
			piece(CFrame.new(.14,2.69,0),Vector3.one*.85,white,true)
			for i=0,3 do
				piece(CFrame.new(.14,2.86,.45)*CFrame.Angles(0,0,i*math.pi/4), Vector3.new(.115,if i%2==0 then .86 else .58,.1),gold)
			end
			block(0,-0.65,2.1,1.53,1.29,0.29,fromRGB(239,135,19))
			block(0,-0.59,2.21,1.45,1.21,0.21,gold)
			block(0,-0.59,2.33,0.98,0.72,0.07,dark)
			piece(CFrame.new(0,-.59,2.42)*CFrame.Angles(0,0,math.pi/4),Vector3.new(.56,.56,.14),gold)
			piece(CFrame.new(0,-.59,2.51)*CFrame.Angles(0,0,math.pi/4),Vector3.new(.35,.35,.17),mint)
			for _,side in {-1,1} do
				block(side*1.04,-0.64,1.91,0.17,0.17,0.19,gold)
				for _,tilt in {0, math.pi/3, -math.pi/3} do
					piece(CFrame.new(side*0.96,0.48,1.62)*CFrame.Angles(0,side*0.6,tilt),
						Vector3.new(0.11,0.55,0.18),white)
				end
			end
			frame.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(2.12,1.35,9.96),Vector3.new(0,0.29,0))
		end

		local cards, offers = {}, {}
		local tones = { mint, fromRGB(122, 224, 255), fromRGB(204, 169, 255), fromRGB(255, 168, 102), fromRGB(255, 135, 174), gold }
		for i, pet in ProductCatalog.SantaPets do
			local rarity = PetConfig.Get(pet.Id).Rarity
			local divine = rarity == "Divine"
			-- Rising plinths share one baseline. Odds use the live catalog weights.
			local rise = (i-1)*5
			local card = tile(showcase, "Frame", 150 + (i-1)*97, 78-rise, 90, 137+rise, white, 10)
			card.Name = pet.Id
			vgrad(
				card,
				if divine then fromRGB(255, 139, 43) else tones[i]:Lerp(fromRGB(44, 30, 103), 0.33),
				fromRGB(32, 16, 56)
			)
			stroke(card, if divine then 3 else 1.5, tones[i], true)
			new(
				"ImageLabel",
				{
					Image = ShopFxAssets.Rays,
					ImageColor3 = tones[i],
					ImageTransparency = 0.62,
					Position = pos(1, 9),
					Size = pos(88, 98),
					ZIndex = 5,
					BackgroundTransparency = 1,
				},
				card
			)
			-- Stage each pet above its own pool of light.
			local shadow = tile(card, "Frame", 16, 88+rise, 58, 7, tones[i], 4)
			shadow.BackgroundTransparency = 0.42
			new(
				"ImageLabel",
				{
					Image = ShopFxAssets.Glow,
					ImageColor3 = tones[i],
					BackgroundTransparency = 1,
					ImageTransparency = 0.32,
					Position = pos(1, 63),
					Size = pos(88, 55),
					ZIndex = 5,
				},
				card
			)
			local tier = tile(card, "Frame", 3, 4, 84, 20, fromRGB(23, 16, 45), 8)
			stroke(tier, 1.2, tones[i], true)
			caption(tier, string.upper(rarity), 1, 0, 82, 20, 14, tones[i])
			if divine then
				glintRim(card, 10, colorSequence2, 46, 2.4, 0.34, 7)
				sparkle(card, pos(5, 24), 15, gold, 1.32)
				sparkle(card, pos(71, 86), 17, white, 2.1)
			end
			local stripe = tile(card, "Frame", 4, 95+rise, 82, 38, fromRGB(15, 15, 52), 8)
			caption(stripe, pet.Name, 3, 0, 76, 38, 14, if divine then gold else white)
			local preview = new("ImageButton", {
				Name = "Preview", Image = "", BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1), ZIndex = 12,
			}, card)
			preview.Activated:Connect(function()
				local spec = PetConfig.Get(pet.Id)
				require(Shared:WaitForChild("CreatureViewer")).Open({
					preview = true, petId = pet.Id, name = pet.Name, rarity = rarity,
					look = { edge = tones[i] }, nowTitle = "CHANCE PER EGG",
					now = tostring(pet.Weight / 10) .. "%", withTitle = "BASE INCOME",
					with = PetConfig.GetDisplayIncomeText(spec), note = "Drag to rotate. Scroll or pinch to zoom.",
				})
			end)
			cards[i] = card
        end
		local lastPick = {}
		for i, display in cards do
			local star = new(
				"ImageLabel",
				{
					Image = ShopFxAssets.Sparkle,
					ImageColor3 = white,
					Position = pos(61, 74),
					Size = pos(26, 26),
					BackgroundTransparency = 1,
					ZIndex = 8,
					Visible = false,
				},
				display
			)
			lastPick[i] = star
		end
		local function portrait(i, pet, pets)
			local source = pets:FindFirstChild(pet.Id) or pets:WaitForChild(pet.Id, 12)
			if not source or not source:IsA("Model") or cards[i]:FindFirstChild("PetArt") then return end
			-- The native crown is one of the last parts to arrive on a slow join.
			if pet.Id == "SantaCrystalDragon" and typeof(source) == "Instance" and not source:FindFirstChild("Star") then
				source:WaitForChild("Star", 4)
				if not cards[i].Parent or cards[i]:FindFirstChild("PetArt") then return end
			end
			local clone = cache.Clone(source)
			local bounds, size = clone:GetBoundingBox()
			clone:PivotTo(clone:GetPivot() - bounds.Position)
			if size.Magnitude <= 0 then clone:Destroy() return end
			local frame = scene(cards[i], 1, 24, 88, 71+(i-1)*5)
			frame.Name = "PetArt"
			clone.Parent = frame
			frame.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(-0.45, 0.2, -1).Unit * size.Magnitude * 1.55, Vector3.zero)
			pcall(art.Fit, frame, clone, pet, true)
			cache.BindPortrait(frame, source)
		end
		-- Disclose both independent rolls before any purchase. Derive the
		-- numbers directly from the same tables used for receipt fulfillment.
		local odds = tile(panel, "Frame", 14, 54, 712, 162, fromRGB(35, 17, 53), 12)
		odds.Visible = false
		stroke(odds, 1.5, gold, true)
		caption(odds, "PET", 4, 8, 80, 40, 16, gold)
		for i, pet in ProductCatalog.SantaPets do
			caption(odds, pet.Name, 84 + 104 * (i - 1), 3, 101, 36, 14, white)
			caption(odds, tostring(pet.Weight / 10) .. "%", 84 + 104 * (i - 1), 39, 102, 22, 18, tones[i])
		end
		details.Activated:Connect(function()
			odds.Visible = not odds.Visible
			oddsTitle.Text = if odds.Visible then "SHOW PETS" else "VIEW ODDS"
			showcase.Visible = not odds.Visible
		end)
		local function oddsRow(title, options, rates, y, tint)
			caption(odds, title, 4, y, 80, 28, 16, tint)
			for i, option in options do
				local pct = ("%.5f"):format(rates[option.Id]*100):gsub("0+$",""):gsub("%.$","")
				caption(odds, (option.Name or option.Id) .. " " .. pct .. "%", 84 + 104*(i-1), y, 102, 28, 16, white)
			end
		end
		oddsRow("SIZE", mutations.Sizes, mutations.SizeChances(1), 65, mint)
		oddsRow("FINISH", mutations.Visuals, mutations.VisualChances(1), 95, gold)
		caption(odds, "Each egg rolls a pet, size and finish independently.", 7, 129, 698, 25, 15, white)
		local status = caption(panel, "Checking availability…", 14, 305, 459, 44, 17, mint)
		local open = glossyButton(panel, fromRGB(255,236,96), fromRGB(255,193,51), fromRGB(230,126,24),
			pos(241,40), pos(483,306), nil, 11, true)
		open.Name = "OpenSanta"
		local openText = caption(open, "NO EGGS", 6, 0, 229, 40, 20, white)
		local allowed, busy = false, false
		local function updateCount()
			local n = LocalPlayer:GetAttribute("SantaEggs") or 0
			openText.Text = if busy then "OPENING…" elseif n > 0 then "OPEN EGG  •  " .. n .. " LEFT" else "NO EGGS YET"
			openText.TextTransparency = if n > 0 then 0 else 0.32
			open.Active = allowed and not busy and n > 0
		end
		LocalPlayer:GetAttributeChangedSignal("SantaEggs"):Connect(updateCount)
		updateCount()
		local function openOwnedEgg()
			if not gui.Enabled or busy or not allowed or (LocalPlayer:GetAttribute("SantaEggs") or 0) <= 0 then return end
			busy = true
			updateCount()
			local ok, reply = pcall(function() return remote:InvokeServer("OpenSanta") end)
			busy = false
			updateCount()
			if not ok or not reply or not reply.ok then
				status.Text = if ok and reply and reply.reason then reply.reason else "Check your pets and try again."
				return
			end
			for i, pet in ProductCatalog.SantaPets do
				if pet.Id == reply.id then
					local full = mutations.FullName(pet.Name, reply.size, reply.visual)
					for j, star in lastPick do
						star.Visible = i == j
					end
					odds.Visible, showcase.Visible, oddsTitle.Text = false, true, "VIEW ODDS"
					status.Text = string.upper(PetConfig.Get(pet.Id).Rarity) .. "!   " .. full
					if eggView and not game:GetService("GuiService").ReducedMotionEnabled then
						local winner = if wrapping and wrapping.IsLoaded then wrapping else eggView
						winner.Rotation = -9
						tween(winner, 0.42, { Rotation = 0 }, Enum.EasingStyle.Back)
					end
					status.TextColor3 = tones[i]
					local ring = cards[i]:FindFirstChildOfClass("UIStroke")
					ring.Thickness = 5
					tween(ring, 0.75, { Thickness = if i == 6 then 3 else 1.5 })
					local played, shown = pcall(function()
						local reel = require(script.Parent.GiantEggClient.Reward)
						return reel.Shop(
							"Santa", reply.id, reply.size, reply.visual, reply.income, reply.first,
							reply.remaining, openOwnedEgg, presentModel
						)
					end)
					if not played or not shown then
						NoticeBanner.Show(string.upper(PetConfig.Get(pet.Id).Rarity) .. "!", full .. " added to Inventory", "ok", 3)
					end
					return
				end
			end
			-- Pre-update sealed rewards retain their original biome IDs.
			local original = PetConfig.Get(reply.id)
			if original then
				for _, star in lastPick do star.Visible = false end
				local full = mutations.FullName(original.DisplayName, reply.size, reply.visual)
				status.Text = string.upper(original.Rarity) .. "!   " .. full
				NoticeBanner.Show("SANTA SHOP", full .. " added to Inventory", "ok", 3)
			end
		end
		open.Activated:Connect(openOwnedEgg)
		for i, item in ProductCatalog.SantaPacks do
			local x = 16 + (i-1)*180
			caption(panel, item.Count .. (if item.Count == 1 then " EGG" else " EGGS"), x, 225,166,22,18,if i==4 then gold else white)
			local buy, row = glossyButton(panel, top, result, result2, pos(166, 44), pos(x, 252), nil, 10, true)
			buy.Name = item.Key
			if i == 4 then glintRim(buy,10,colorSequence2,56,3,0.25,7) end
			local icon = new("ImageLabel", {
				Name = "RobuxIcon", Image = ShopFxAssets.Robux, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
				Size = pos(26,26), LayoutOrder = 1, ZIndex = 8, Visible = false,
			}, row)
			local amount = text(row, "…", 24, white, 2.8, {
				AutomaticSize = Enum.AutomaticSize.X, Size = pos(0,40), LayoutOrder = 2, ZIndex = 8,
			})
			buy.Active = false
			buy.Activated:Connect(function()
				if not allowed or not buy.Active then return end
				if currentPlayer then
					NoticeBanner.Show("SANTA SHOP", "Santa eggs cannot be gifted.", "info")
					return
				end
				purchase(item.Key)
			end)
			offers[i] = function()
				local price = if allowed then LivePrice.Verified(item.Key) else nil
				local ready = price ~= nil
				buy.Active = ready
				buy.BackgroundColor3 = if ready then white else fromRGB(137, 151, 158)
				icon.Visible = ready
				amount.TextSize = if ready then 24 else 17
				amount.Text = if ready then tostring(price) else "OFF SALE"
				return ready
			end
		end

		local mounted, generation = false, 0
		local function refresh()
			generation += 1
			odds.Visible, showcase.Visible, oddsTitle.Text = false, true, "VIEW ODDS"
			local token = generation
			if not gui.Enabled then return end
			allowed = false
			updateCount()
			for _, offer in offers do offer() end
			status.TextColor3 = mint
			status.Text = "Checking availability…"
			if not mounted then
				mounted = true
				task.spawn(buildEgg)
			end
			-- A slow initial replication must not leave the shop blank for
			-- the rest of the session. Reopening also retries empty slots.
			task.spawn(function()
				local assets = ReplicatedStorage:WaitForChild("Assets", 8)
				local pets = assets and assets:WaitForChild("Pets", 8)
				if not pets then return end
				for i, pet in ProductCatalog.SantaPets do
					if cards[i]:FindFirstChild("PetArt") then continue end
					task.spawn(function()
						local ok, err = pcall(portrait, i, pet, pets)
						if not ok then warn("[SantaShop] Portrait unavailable", pet.Id, err) end
					end)
				end
			end)
			local ok, reply = pcall(function() return remote:InvokeServer("SantaAccess") end)
			if generation ~= token then return end
			allowed = ok and reply ~= nil and reply.ok == true
			updateCount()
			if not allowed then
				status.Text = "Paid random eggs are unavailable for this account."
				return
			end
			local initial = true
			while gui.Enabled and generation == token do
				local ready = false
				for _, offer in offers do if offer() then ready = true end end
				if initial or status.Text == "Sales are currently closed." then
					status.Text = if ready then "Tap a pet for 3D   •   Duplicates possible" else "Sales are currently closed."
					initial = false
				end
				task.wait(2)
			end
		end
		gui:GetPropertyChangedSignal("Enabled"):Connect(refresh)
	end
	local ok, err = pcall(mountSanta)
	guiObject = nil
	if not ok then warn("[SantaShop] Cannot mount", err) end
end


exclusiveCreatures(RobuxShopConfig.Exclusives)
divider("Cash Packs", "Cash", "AT DELIVERY  •  $2,500 MIN BASE")
packRow(RobuxShopConfig.CashPacks, "Cash")
divider("Power Packs", "Power", "AT DELIVERY  •  25 MIN BASE")
packRow(RobuxShopConfig.PowerPacks, "Power")
divider("Training Boost", "Potions", "15 MINUTES")
potionRow()
divider("Gamepasses", "Passes", "PERMANENT")
for _, pass in ipairs(RobuxShopConfig.Passes) do
	if ProductCatalog.Supported(ProductCatalog.Get(pass.Id)) then passCard(pass) end
end
passCard({
	Id = "AutoTrain", Name = "Auto Train", Desc = "Requires a training machine. Enable in Settings.",
	Robux = ProductCatalog.AutoTrainRobux, Icon = "Auto", IconKey = "Power", Badge = "AUTO",
})
passCard({
	Id = "AutoSkip", Name = "Quick Hatch", Desc = "Skip hatch animations. Turn it on in Settings.",
	Robux = ProductCatalog.AutoSkipRobux, Icon = "Speed", IconKey = "Speed", Badge = "SKIP",
})

refreshPassOwned()
divider("Codes", "Free")
freeItem()
refreshPacks()
for _, attributeName in ipairs({
	"Money", "Power", "EssencePerSecond", "MoneyPerSecond", "TrainPerHit", "TrainPowerMult",
	"MachineLevel", "BoostEnd_Power", "Pass_x2Power", "Pass_x2Cash", "Pass_x2Speed", "Pass_VIP",
}) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refreshPacks)
end

guiObject = nil
local textButtons = {}
local frame13 = new("Frame", {
	Name = "Tabs",
	Position = UDim2.fromOffset(810, 70),
	Size = UDim2.fromOffset(92, yOffset - 90),
	BackgroundTransparency = 1,
}, frame2)
new("UIListLayout", { Padding = UDim.new(0, UIKit.P(8, 6)), SortOrder = Enum.SortOrder.LayoutOrder }, frame13)
local tween2
local function jump(key: string)
	local frame = frames[key]
	if not frame then return end
	RunService.RenderStepped:Wait()

	local value = frame.AbsolutePosition.Y - list3.AbsolutePosition.Y + list3.CanvasPosition.Y - 4
	local dy = math.max(0, list3.AbsoluteCanvasSize.Y - list3.AbsoluteWindowSize.Y)
	if tween2 then tween2:Cancel() end
	tween2 = tween(list3, 0.4, { CanvasPosition = Vector2.new(0, math.clamp(value, 0, dy)) }, Enum.EasingStyle.Quint)
end
for layoutOrder, keys in ipairs({
	{ "Featured", "Luck", "Featured", fromRGB(206, 140, 255), fromRGB(150, 70, 240), fromRGB(96, 30, 190) },
	{ "Cash", "Cash", "Cash", fromRGB(150, 250, 110), fromRGB(76, 214, 70), fromRGB(30, 150, 46) },
	{ "Power", "Power", "Power", fromRGB(255, 222, 96), fromRGB(255, 170, 40), fromRGB(230, 112, 16) },
	{ "Potions", "TrainingPotion", "Boost", fromRGB(255, 167, 185), fromRGB(235, 82, 124), fromRGB(153, 26, 79) },
	{ "Passes", "PassTicket", "Passes", fromRGB(130, 214, 255), fromRGB(66, 156, 250), fromRGB(30, 98, 216) },
	{ "Free", "Paw", "Codes", fromRGB(255, 150, 190), fromRGB(240, 80, 140), fromRGB(200, 30, 96) },
}) do
	local textButton4 = glossyButton(
		frame13,
		keys[4],
		keys[5],
		keys[6],
		UDim2.fromOffset(92, UIKit.P(72, 62)),
		UDim2.new(),
		nil,
		16,
		nil,
		true
	)
	textButton4.LayoutOrder = layoutOrder
	if layoutOrder == 1 then textButton4:SetAttribute("PadFirst", true) end
	local state
	if keys[2] == "PassTicket" or keys[2] == "TrainingPotion" then
		local art = if keys[2] == "PassTicket" then ShopFxAssets.PassTicket else "rbxassetid://91888380548629"
		state = img(textButton4, art, UIKit.P(44, 36), UDim2.new(0.5, 0, 0, UIKit.P(25, 21)), {
			ZIndex = 8,
		})
	else
		state = icon(textButton4, keys[2], UIKit.P(42, 34), UDim2.new(0.5, 0, 0, UIKit.P(25, 21)), {
			ZIndex = 8,
		})
	end
	wobble(state, 6, 1.5, layoutOrder * 1.1)
	text(textButton4, keys[3], 18, white, 2.4, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.new(1, -6, 0, 20),
		ZIndex = 8,
	})
	textButton4.Activated:Connect(function() jump(keys[1]) end)
	local key = keys[1]
	textButtons[key] = textButton4
end

local lastActiveTab
local function setActiveTab(activeTab: string)
	if lastActiveTab == activeTab then return end
	lastActiveTab = activeTab
	for k, textButton in pairs(textButtons) do
		local flag = k == activeTab
		textButton.BackgroundColor3 = if flag then white else fromRGB(178, 178, 190)
		local uiStroke = textButton:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			uiStroke.Color = if flag then fromRGB(255, 214, 90) else color
			uiStroke.Thickness = if flag then 3.5 else 3
		end
	end
end
local function updateActiveTab()
	local y = list3.AbsolutePosition.Y + list3.AbsoluteWindowSize.Y * 0.25
	local v = "Featured"
	for _, v4 in ipairs({ "Featured", "Cash", "Power", "Potions", "Passes", "Free" }) do
		local frame = frames[v4]
		if frame and y >= frame.AbsolutePosition.Y then v = v4 end
	end
	if list3.CanvasPosition.Y >= list3.AbsoluteCanvasSize.Y - list3.AbsoluteWindowSize.Y - 4 then
		v = "Free"
	end
	setActiveTab(v)
end
list3:GetPropertyChangedSignal("CanvasPosition"):Connect(updateActiveTab)
setActiveTab("Featured")

local frame14 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 }, frame2)
local function burst()
	for i = 1, 14 do
		local angle = i / 14 * math.pi * 2 + math.random() * 0.3
		local v = 260 + math.random() * 220
		local imageLabel = img(frame14, ShopFxAssets.Sparkle, math.random(18, 34), UDim2.fromScale(0.45, 0.5), {
			ZIndex = 50,
			ImageColor3 = if i % 3 == 0 then fromRGB(255, 230, 90)
				elseif i % 3 == 1 then white
				else fromRGB(170, 255, 120),
		})
		local udim = UDim2.new(0.45, math.cos(angle) * v, 0.5, math.sin(angle) * v * 0.62)
		tween(imageLabel, 0.55, { Position = udim, Rotation = math.random(-90, 90) }, Enum.EasingStyle.Quint)
		tween(imageLabel, 0.55, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.6, function() imageLabel:Destroy() end)
	end
end

local currentFrame
local position, size = list3.Position, list3.Size

local function exitGiftMode()
	currentPlayer = nil
	refreshPriceLabels()
	refreshPassOwned()
	if currentFrame then
		currentFrame:Destroy()
		currentFrame = nil
	end
	list3.Position, list3.Size = position, size
end
local function enterGiftMode(player)
	exitGiftMode()
	currentPlayer = player
	refreshPriceLabels()
	refreshPassOwned()
	list3.Position = position + UDim2.fromOffset(0, 52)
	list3.Size = size - UDim2.fromOffset(0, 52)
	local frame = new("Frame", {
		Name = "GiftModeBar",
		Position = UDim2.fromOffset(16, 70),
		Size = UDim2.new(1, -46, 0, 48),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, canvasGroup)
	corner(frame, 12)
	vgrad(frame, fromRGB(96, 190, 255), fromRGB(30, 104, 230))
	stroke(frame, 3, color, true)
	gloss(frame, 12, 0.6, 20)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = ShopFxAssets.Gift,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(38, 38),
		Position = UDim2.fromOffset(8, 5),
		ZIndex = 23,
	}, frame)
	local startTime = os.clock()
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		imageLabel.Rotation = math.sin((os.clock() - startTime) * 3) * 8
	end)
	frame.Destroying:Connect(function() renderSteppedConnection:Disconnect() end)
	local imageLabel2 = new("ImageLabel", {
		BackgroundColor3 = white,
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.fromOffset(150, 7),
		ZIndex = 23,
		Image = "",
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, imageLabel2)
	vgrad(imageLabel2, fromRGB(146, 118, 255), fromRGB(84, 56, 196))
	stroke(imageLabel2, 2.5, fromRGB(255, 214, 90), true)
	task.spawn(function()
		local success, result = false, ""
		if player.UserId > 0 then
			success, result = pcall(function()
				return Players:GetUserThumbnailAsync(
					player.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
		end
		if success and imageLabel2.Parent then
			imageLabel2.Image = result
			return
		end
		if imageLabel2.Parent then
			text(imageLabel2, string.upper(string.sub(tostring(player.Display), 1, 1)), 18, white, 2, {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 24,
			})
		end
	end)
	text(frame, "GIFTING TO", 18, fromRGB(220, 240, 255), 2, {
		Position = UDim2.fromOffset(52, 0),
		Size = UDim2.fromOffset(96, 48),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 23,
	})
	text(frame, tostring(player.Display), 24, white, 2.6, {
		Position = UDim2.fromOffset(192, 0),
		Size = UDim2.new(1, -520, 0, 48),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
	})
	local function small(name: string, text2: string, colors, xOffset: number, xOffset2: number, onClick)
		UIKit.Button(frame, {
			name = name,
			text = text2,
			textSize = 17,
			colors = colors,
			size = UDim2.fromOffset(xOffset, 34),
			anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, xOffset2, 0.5, -2),
			z = 24,
			onClick = onClick,
		})
	end

	if require(ReplicatedStorage.Shared.LuckySpinConfig).PaidSales ~= false then
		small("GiftSpins", "LUCKY SPINS", UIKit.C.Purple, 122, -186, function()
			local module = giftUI()
			if module and currentPlayer then module.PickSpins(currentPlayer) end
		end)
	end
	if ProductCatalog.GiftKey("AutoSkip") then
		small("GiftQuickHatch", "QUICK HATCH", UIKit.C.Purple, 122, -186, function()
			giftConfirm("AutoSkip")
		end)
	end
	small("GiftChange", "CHANGE", UIKit.C.Yellow, 86, -94, function()
		if fn then fn() end
	end)
	small("GiftStop", "STOP", UIKit.C.Red, 76, -10, function()
		exitGiftMode()
	end)
	currentFrame = frame
	UIFeedback.Play("Click")
	pcall(NoticeBanner.Show, "GIFT MODE", "Tap any price to gift it to " .. tostring(player.Display), "info")
end
fn = function()
	local module = giftUI()
	if module then
		module.PickRecipient(enterGiftMode)
		return
	end
	comingSoon()
end
Players.PlayerRemoving:Connect(function(player)
	if currentPlayer and player.UserId == currentPlayer.UserId then
		exitGiftMode()
		pcall(NoticeBanner.Show, "GIFT MODE ENDED", player.DisplayName .. " left the server", "info")
	end
end)

local debounce = false
local renderSteppedConnection
local count2 = 0

local function revealOne(state, duration: number, count: number)
	state.done = true
	task.delay(duration, function()
		if count ~= count2 then return end
		tween(state.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		if state.face then
			tween(state.face, 0.26, { Position = UDim2.new() })
		end
		if state.cg then
			tween(state.cg, 0.22, { GroupTransparency = 0 })
		end
		task.delay(0.24, function()
			if count ~= count2 then return end
			for _, button in ipairs(state.root:GetDescendants()) do
				if button.Name == "Price" and button:IsA("GuiButton") then
					local uiScale = button:FindFirstChildOfClass("UIScale")
					if uiScale then
						local tween3 = tween(uiScale, 0.08, { Scale = 1.07 })
						tween3.Completed:Once(function()
							tween(uiScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
						end)
					end
				end
			end
		end)
	end)
end

local function prepReveal(state)
	state.done = true
	state.scale.Scale = 1
	if state.face then state.face.Position = UDim2.new() end
	if state.cg then state.cg.GroupTransparency = 0 end
end
local function inView(root): boolean
	local y = list3.AbsolutePosition.Y
	local y2 = y + list3.AbsoluteWindowSize.Y
	local y3 = root.AbsolutePosition.Y
	return y3 < y2 and y < y3 + root.AbsoluteSize.Y
end

list3:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	if not debounce then return end
	local count = 0
	for _, state in ipairs(list2) do
		if not state.done and inView(state.root) then
			count += 1
			revealOne(state, (count - 1) * 0.04, count2)
		end
	end
end)

local function fit()
	local viewportSize = gui.AbsoluteSize
	if viewportSize.X < 1 or viewportSize.Y < 1 then return end
	local height = game:GetService("GuiService").TopbarInset.Height
	local y = math.max(160, viewportSize.Y - height - 16)

	local clamped = math.clamp((760 - y) / 760 * 0.4 + 0.86, 0.86, 1)
	clamped = math.min(clamped, if y < 520 and not UIKit.OnPhone() then 0.9 else 1)
	clamped = math.min(clamped, MenuMotion.DesktopFrac(y, 0.72))
	local scale = math.min(y * clamped / yOffset, viewportSize.X * 0.94 / 902)
	uiScale.Scale = scale
	if fn2 then fn2(scale < 0.65) end
	local parent = uiScale.Parent
	parent.Position = UDim2.new(0.5, 0, 0, height + 8 + math.max(y, parent.Size.Y.Offset * scale) / 2)
end
fit()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(fit)
local function openShop()
	if debounce or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	debounce = true
	MenuMotion.Opened("RobuxShop")
	UIFeedback.Open("ShopOpen")
	fit()
	refreshPriceLabels()
	refreshPassOwned()
	refreshPacks()
	gui.Enabled = true
	task.defer(updateThumb)
	textButton.BackgroundTransparency = 1
	tween(textButton, MenuMotion.BLUR_IN, { BackgroundTransparency = 0.4 })
	MenuMotion.PlayOpen(uiScale2, canvasGroup)
	UIFeedback.Focus(true)
	UIFeedback.PopText(gui, 0.36)
	local quiet = LocalPlayer:GetAttribute("PerformanceMode") or game:GetService("GuiService").ReducedMotionEnabled
	if not quiet then burst() end

	count2 += 1
	local thisCount = count2
	frame5.Position = UDim2.new()
	for _, state in ipairs(list2) do
		prepReveal(state)
	end
	task.defer(function()
		if thisCount ~= count2 then return end
		local count = 0
		for _, state in ipairs(list2) do
			if not state.done and inView(state.root) then
				count += 1
				revealOne(state, (count - 1) * 0.06 + 0.08, thisCount)
			end
		end
	end)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	if quiet then return end
	local startTime = os.clock()
	local byGuiObject = {}
	local previous = -1
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		if elapsed - previous < (if UserInputService.TouchEnabled then 1/30 else 1/60) then return end
		previous = elapsed

		local y = list3.AbsolutePosition.Y - 40
		local y2 = list3.AbsolutePosition.Y + list3.AbsoluteWindowSize.Y + 40
		table.clear(byGuiObject)
		for i, item in ipairs(list) do
			local guiObject = guiObjects[i]
			if guiObject then
				local v = byGuiObject[guiObject]
				if v == nil then
					local y3 = guiObject.AbsolutePosition.Y
					v = y3 < y2 and y < y3 + guiObject.AbsoluteSize.Y
					byGuiObject[guiObject] = v
				end
				if v then item(elapsed) end
			else
				item(elapsed)
			end
		end
	end)
end
function closeShop()
	if not debounce then return end
	debounce = false
	exitGiftMode()
	count2 += 1
	UIFeedback.Close()
	UIFeedback.Focus(false)
	MenuMotion.Closed("RobuxShop")
	tween(textButton, MenuMotion.CLOSE_TIME, { BackgroundTransparency = 1 })
	MenuMotion.PlayClose(uiScale2, canvasGroup, function()
		if not debounce then
			gui.Enabled = false
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end
	end)
end
hit.Activated:Connect(closeShop)

MenuMotion.Register("RobuxShop", { gui = gui, close = function() closeShop() end })

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if
		debounce
		and not require(Shared:WaitForChild("PadKit")).OwnBusy()
		and (input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape and not gameProcessed)
	then
		closeShop()
	end
end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then closeShop() end
end)

local bindableFunction = new("BindableFunction", { Name = "RobuxShopApi" }, script)
function bindableFunction.OnInvoke(kind: string, p)
	if kind == "Toggle" then
		if debounce then
			closeShop()
		else
			openShop()
		end
	elseif kind == "Open" then
		openShop()
	elseif kind == "Close" then
		closeShop()
	elseif kind == "Jump" then
		jump(p)
	end
	return debounce
end

task.defer(function()
	local ShopFxAssets = require(
		game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ShopFxAssets")
	)
	local function fix(image)
		if image:IsA("ImageLabel") and image.Image == ShopFxAssets.Robux and image.Parent then
			local uiListLayout = image.Parent:FindFirstChildOfClass("UIListLayout")
			if uiListLayout and uiListLayout.Padding.Scale == 0 and uiListLayout.Padding.Offset == 6 then
				uiListLayout.Padding = UDim.new(0, 8)
			end
		end
	end
	for _, descendant in ipairs(gui:GetDescendants()) do
		fix(descendant)
	end
	gui.DescendantAdded:Connect(function(descendant) task.defer(fix, descendant) end)
end)