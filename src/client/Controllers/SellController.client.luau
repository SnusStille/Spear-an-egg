local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local PetInventory = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PetInventory")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(22, 20, 32)
local black = Color3.new(0, 0, 0)
local fromRGB = Color3.fromRGB

local xOffset = 860
local yOffset = 580
local lastValue = false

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
local function gloss(parent, offset: number, value: number?, zIndex: number?)
	local frame = new("Frame", {
		Name = "Gloss",
		Size = UDim2.fromScale(1, 1),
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
local function rim(parent, p: number, transparency: number?, zIndex: number?)
	local frame = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 3,
		Active = false,
	}, parent)
	corner(frame, math.max(0, p - 3))
	stroke(frame, 2, white, true).Transparency = transparency or 0.55
	return frame
end
local function money(p: number)
	return "$" .. NumberFormat.Abbreviate(p)
end

local byTextButton = {}
local function glossyButton(
	frame,
	top: Color3,
	color2: Color3,
	color3: Color3,
	size: UDim2,
	position: UDim2,
	anchorPoint: Vector2?,
	text2: string,
	textSize: number
)
	local textButton = new("TextButton", {
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint or Vector2.zero,
		BackgroundColor3 = white,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, frame)
	corner(textButton, 12)
	grad(textButton, { { 0, top }, { 0.5, color2 }, { 1, color3 } })
	stroke(textButton, 3, color, true)
	gloss(textButton, 12, 0.6, 6)
	rim(textButton, 12, 0.55, 6)

	local success, result = pcall(UIKit.Dress, textButton, {
		r = 12,
		top = top,
		z = 6,
		corner = false,
		gloss = false,
		rim = false,
	})
	if success then byTextButton[textButton] = result end
	local frame2 = new("Frame", {
		Name = "HoverLight",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
		Active = false,
	}, textButton)
	corner(frame2, 12)
	local textLabel = text(textButton, text2, textSize, white, 2.4, { Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local scale = new("UIScale", {}, textButton)
	pcall(UIFeedback.BindPop, textButton, {
		scale = scale,
		sound = true,
		darken = function(kind: string?)
			if kind == "press" then
				frame2.BackgroundColor3 = black
				frame2.BackgroundTransparency = 0.84
				return
			end
			if kind then
				frame2.BackgroundColor3 = white
				frame2.BackgroundTransparency = 0.9
				return
			end
			frame2.BackgroundTransparency = 1
		end,
	})
	return textButton, textLabel
end

local gui = new("ScreenGui", {
	Name = "SellGui",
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
	Size = UDim2.fromOffset(xOffset, yOffset),
	BackgroundTransparency = 1,
}, gui)
local uiScale = new("UIScale", {}, frame)
local frame2 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, frame)
local uiScale2 = new("UIScale", {}, frame2)
local canvasGroup = new("CanvasGroup", {
	Size = UDim2.fromOffset(xOffset, yOffset),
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
grad(frame3, { { 0, fromRGB(36, 38, 54) }, { 1, fromRGB(16, 17, 26) } })
pcall(function() UIKit.studs(frame3, 26, 0.9, 1) end)
local frame4 = new("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 120),
	BackgroundColor3 = black,
	BorderSizePixel = 0,
	ZIndex = 1,
	Active = false,
}, frame3)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.5) }, frame4)

local frame5 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, canvasGroup)
grad(frame5, { { 0, fromRGB(255, 104, 96) }, { 0.5, fromRGB(234, 44, 48) }, { 1, fromRGB(184, 20, 32) } })
local frame6 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 22),
	Position = UDim2.new(0, 0, 1, -22),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
}, frame5)
grad(frame6, { { 0, fromRGB(206, 32, 40) }, { 1, fromRGB(176, 16, 28) } })
pcall(function() UIKit.studs(frame5, 22, 0.86, 1) end)

local frame7 = new("Frame", {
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
local frame8 = new(
	"Frame",
	{ Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 2 },
	frame5
)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, frame8)

local items = {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 4,
	Active = false,
}
local frame9 = new("Frame", items, frame5)
local uiGradient = new("UIGradient", {
	Rotation = 20,
	Offset = Vector2.new(-1, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
	}),
}, frame9)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.fromOffset(0, 58),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 3,
}, canvasGroup)
local imageLabel = new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = ShopFxAssets.Rays,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(44, 30),
	Size = UDim2.fromOffset(74, 74),
	ImageTransparency = 0.45,
	ZIndex = 4,
}, frame5)
local imageLabel2 = new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Cash,
	ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(44, 30),
	Size = UDim2.fromOffset(50, 50),
	ZIndex = 5,
}, frame5)
local textLabel = text(frame5, "SELL", 36, white, 3.4, {
	Position = UDim2.fromOffset(78, 6),
	Size = UDim2.fromOffset(360, 48),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
})
grad(textLabel, { { 0, white }, { 1, fromRGB(255, 232, 228) } })

local result = UIKit.Close(frame5, {
	px = 46,
	position = UDim2.new(1, -12, 0.5, -2),
	anchor = Vector2.new(1, 0.5),
	z = 6,
})
local hit = result.hit

local frame10 = new("Frame", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -70, 0.5, 0),
	Size = UDim2.fromOffset(0, 38),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = fromRGB(20, 22, 32),
	BackgroundTransparency = 0.25,
	ZIndex = 5,
}, frame5)
corner(frame10, 12)
stroke(frame10, 2.5, color, true)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }, frame10)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
}, frame10)
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Cash,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromOffset(28, 28),
	ZIndex = 6,
	LayoutOrder = 1,
}, frame10)
local textLabel2 = text(frame10, "$0", 22, fromRGB(150, 255, 120), 2.2, {
	Size = UDim2.fromOffset(0, 38),
	AutomaticSize = Enum.AutomaticSize.X,
	ZIndex = 6,
	LayoutOrder = 2,
})

local frame11 = new("Frame", {
	Position = UDim2.fromOffset(2.5, 2.5),
	Size = UDim2.new(1, -5, 1, -5),
	BackgroundTransparency = 1,
	ZIndex = 50,
	Active = false,
}, canvasGroup)
corner(frame11, 20)
stroke(frame11, 4, color, true)

local kinds = { "VALUE" }

local frame12 = new("Frame", {
	Position = UDim2.fromOffset(12, 72),
	Size = UDim2.new(1, -24, 1, -156),
	BackgroundColor3 = fromRGB(8, 9, 14),
	BackgroundTransparency = 0.35,
	ZIndex = 2,
}, canvasGroup)
stroke(frame12, 2, fromRGB(60, 64, 86), true).Transparency = 0.3
corner(frame12, 16)
local scrollingFrame = new("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = fromRGB(200, 206, 230),
	ScrollBarImageTransparency = 0.35,
	CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 3,
}, frame12)
text(frame12, "", 22, fromRGB(200, 206, 228), 2, {
	Size = UDim2.fromScale(1, 1),
	TextWrapped = true,
	ZIndex = 4,
	Visible = false,
})

local xOffset2 = 0
local v = 1
local v2 = 0
local function recalcGrid()
	xOffset2 = xOffset - 24 - 12
	v = math.max(1, math.floor((xOffset2 + 10) / 156))
	v2 = math.floor((xOffset2 - (v * 146 + (v - 1) * 10)) / 2)
end

recalcGrid()

local list = {}
local valuesByKey = {}
local uidSet = {}
local count = 0
local sum = 0

local list2 = {}

local function mountThumb(parent, childName: string, childName2: string?)
	parent:ClearAllChildren()
	parent.CurrentCamera = nil
	local pets = Assets:FindFirstChild("Pets")
	local model = pets and pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return end

	local clone = require(Shared:WaitForChild("ViewportModelCache")).Clone(model)
	local _, size = clone:GetBoundingBox()
	local max = math.max(size.X, size.Y, size.Z)
	if max > 0 and max < 4 then
		pcall(function() clone:ScaleTo(clone:GetScale() * (6 / max)) end)
	end
	local cframe, size2 = clone:GetBoundingBox()
	clone:PivotTo(clone:GetPivot() - cframe.Position)
	clone.Parent = parent

	local petInventory = childName2 and Players.LocalPlayer:FindFirstChild("PetInventory")
	local child = petInventory and petInventory:FindFirstChild(childName2)
	require(Shared:WaitForChild("VisualMutation")).ApplyAsync(clone, childName, child and child:GetAttribute("Visual"))

	local currentCamera = new("Camera", { FieldOfView = 30 }, parent)
	parent.CurrentCamera = currentCamera
	local halfMagnitude = size2.Magnitude / 2
	local v = halfMagnitude / 0.2679491924311227 * 0.8
	local lookVector = (CFrame.Angles(0, math.rad(215), 0) * CFrame.Angles(math.rad(-12), 0, 0)).LookVector
	currentCamera.CFrame = CFrame.lookAt(-lookVector * v, Vector3.new(0, -size2.Y * 0.04, 0))
end

local function fn() end
local lastUid
local function makeCard()
	local root = new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(146, 178),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
		Visible = false,
	}, scrollingFrame)
	local sc = new("UIScale", {}, root)
	corner(new("Frame", {
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BackgroundTransparency = 0.5,
		ZIndex = 4,
	}, root), 14)

	local ring = new("Frame", {
		Name = "SelRing",
		Position = UDim2.fromOffset(-4, -4),
		Size = UDim2.new(1, 8, 1, 8),
		BackgroundColor3 = fromRGB(255, 82, 70),
		ZIndex = 4,
		Visible = false,
	}, root)
	corner(ring, 18)
	local face = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, ZIndex = 5 }, root)
	corner(face, 14)
	local faceG = grad(face, { { 0, white }, { 1, black } })
	pcall(function() UIKit.studs(face, 18, 0.9, 5) end)
	local stroke2 = stroke(face, 3, color, true)
	local vp = new("ViewportFrame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(128, 92),
		Ambient = fromRGB(190, 190, 200), LightColor = fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.5, -1, -0.7),
		ZIndex = 6,
	}, face)
	local shade = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 74),
		BackgroundColor3 = black,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, face)
	corner(shade, 14)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.6),
			NumberSequenceKeypoint.new(1, 0.35),
		}),
	}, shade)
	gloss(face, 14, 0.82, 7)
	rim(face, 14, 0.6, 8)
	local rarPill = new("Frame", {
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = white,
		ZIndex = 9,
	}, face)
	corner(rarPill, 7)
	stroke(rarPill, 1.6, color, true)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, rarPill)
	local rar = text(rarPill, "", 14, white, 1.4, {
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 10,
	})
	local name = text(face, "", 16, white, 1.8, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -32),
		Size = UDim2.new(1, -10, 0, 36),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		ZIndex = 9,
	})
	new("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 11 }, name)
	name.TextScaled = true
	local price = text(face, "", 21, fromRGB(110, 255, 110), 2.4, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -8, 0, 24),
		ZIndex = 9,
	})
	local lock = new("Frame", {
		Name = "LockShade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BackgroundTransparency = 0.45,
		ZIndex = 10,
		Visible = false,
	}, face)
	corner(lock, 14)
	local tag = text(face, "ON PLOT", 16, white, 2, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(104, 28),
		BackgroundTransparency = 0,
		BackgroundColor3 = fromRGB(46, 160, 70),
		ZIndex = 11,
		Visible = false,
	})
	corner(tag, 9)

	local padlock = {
		Name = "Padlock", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 3), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1,
		Image = HudAssets.Icons.Padlock, ScaleType = Enum.ScaleType.Fit, Rotation = 8, ZIndex = 12, Visible = false,
	}
	local padlock2 = new("ImageLabel", padlock, face)
	new("UIStroke", { Thickness = 2.4, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tag)

	local card = {
		root = root,
		face = face,
		faceG = faceG,
		stroke = stroke2,
		ring = ring,
		vp = vp,
		name = name,
		rar = rar,
		rarPill = rarPill,
		price = price,
		tag = tag,
		shade = shade,
		sc = sc,
		lock = lock,
		padlock = padlock2,
	}
	root.Activated:Connect(function() fn(card) end)
	root.MouseButton1Down:Connect(function()
		tween(sc, 0.08, { Scale = 0.95 })
	end)
	root.MouseButton1Up:Connect(function()
		tween(sc, 0.15, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
	root.MouseLeave:Connect(function()
		tween(sc, 0.15, { Scale = 1 })
	end)
	return card
end

local function paint(state)
	local item = state.item
	if not item then
		state.root.Visible = false
	else
		state.root.Visible = true
		local visible = uidSet[item.uid] == true
		local alpha = if visible then 0.16 else 0
		state.faceG.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, item.color:Lerp(white, alpha + 0.18)),
			ColorSequenceKeypoint.new(0.45, item.color:Lerp(white, alpha)),
			ColorSequenceKeypoint.new(1, item.dark:Lerp(color, 0.4 - alpha)),
		})
		state.rarPill.BackgroundColor3 = item.dark
		state.rar.Text = string.upper(item.rarity)
		state.name.Text = item.name
		state.price.Text = money(item.price)
		local onPlot = item.onPlot or item.held or item.locked
		state.tag.Visible = onPlot
		state.tag.Text = item.held and "HELD" or item.onPlot and "ON PLOT" or "LOCKED"
		state.tag.BackgroundColor3 = if item.held then fromRGB(200, 140, 40)
			elseif item.onPlot then fromRGB(46, 160, 70)
			else fromRGB(214, 150, 24)
		state.padlock.Visible = item.locked
		state.lock.Visible = onPlot
		local v = item.locked and not item.onPlot and not item.held
		local v3 = v and lastUid == item.uid
		if v3 then
			state.tag.Text = "UNLOCK?"
			state.tag.BackgroundColor3 = fromRGB(46, 160, 70)
		end
		state.price.Text = v3 and "TAP AGAIN" or v and "TAP TO UNLOCK" or onPlot and "NOT FOR SALE" or money(item.price)
		state.price.ZIndex = if v then 12 else 9
		state.price.TextColor3 = if v then fromRGB(255, 226, 130)
			elseif onPlot then fromRGB(190, 194, 210)
			else fromRGB(110, 255, 110)
		state.price.TextSize = if onPlot then 15 else 21
		state.face.BackgroundTransparency = 0
		state.ring.Visible = visible
		state.stroke.Color = if visible then fromRGB(255, 214, 90) else color
		state.stroke.Thickness = 3
		state.vpT = if onPlot then 0.5 else 0

		local petInventory = Players.LocalPlayer:FindFirstChild("PetInventory")
		local child = petInventory and petInventory:FindFirstChild(item.uid)
		local visual = child and child:GetAttribute("Visual") or "Normal"
		if state.petId ~= item.id or (state.vmVis or "Normal") ~= visual then
			state.petId = item.id
			state.vmVis = visual
			state.want = item.uid
			state.vp.ImageTransparency = 1
		elseif not state.want then
			state.vp.ImageTransparency = state.vpT
		end
	end
end
local valuesByKey2 = {}
local list3 = {}

local function mountSome()
	local startTime = os.clock()
	repeat
		local foundValue
		for _, value in pairs(valuesByKey2) do
			if
				value.want
				and (
					not foundValue
					or value.root.Position.Y.Offset < foundValue.root.Position.Y.Offset
					or value.root.Position.Y.Offset == foundValue.root.Position.Y.Offset
						and value.root.Position.X.Offset < foundValue.root.Position.X.Offset
				)
			then
				foundValue = value
			end
		end
		if foundValue then
			local want = foundValue.want
			foundValue.want = nil
			local success, result = pcall(mountThumb, foundValue.vp, foundValue.petId, want)
			if not success then warn("[Sell] picture", foundValue.petId, result) end
			tween(foundValue.vp, 0.14, { ImageTransparency = foundValue.vpT or 0 })
		end
	until not foundValue or os.clock() - startTime > 0.003
end

local list4 = {}
local list5 = {}

local function makeHouse(frame)
	local house = new(
		"Frame",
		{ Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 7 },
		frame
	)
	local frame13 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(15, 12),
		Size = UDim2.fromOffset(17, 17),
		Rotation = 45,
		BackgroundColor3 = fromRGB(236, 238, 246),
		ZIndex = 7,
	}, house)
	corner(frame13, 3)
	stroke(frame13, 2, color, true)
	local frame14 = new("Frame", {
		Position = UDim2.fromOffset(6, 13),
		Size = UDim2.fromOffset(18, 15),
		BackgroundColor3 = white,
		ZIndex = 8,
	}, house)
	corner(frame14, 3)
	stroke(frame14, 2, color, true)
	corner(new("Frame", {
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(5, 9),
		BackgroundColor3 = fromRGB(70, 74, 92),
		BorderSizePixel = 0,
		ZIndex = 9,
	}, frame14), 2)

	return house
end

local function makeSection(text2: string, flag: boolean)
	local items = { Size = UDim2.fromOffset(xOffset2, 44), BackgroundTransparency = 1, ZIndex = 5 }
	local root = new("Frame", items, scrollingFrame)
	new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = fromRGB(150, 156, 176),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)

	local frame = new("Frame", { Size = UDim2.new(1, 0, 1, -4), BackgroundTransparency = 1, ZIndex = 6 }, root)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, frame)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame)
	if flag then
		makeHouse(frame).Size = UDim2.fromOffset(28, 28)
	else
		new("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/TopBar/inventoryOn.png",
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(30, 30),
			LayoutOrder = 1,
			ZIndex = 7,
		}, frame)
	end
	local label = text(frame, text2, 24, white, 2.4, {
		Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 7,
	})
	local count = text(frame, "(0)", 20, fromRGB(176, 182, 202), 2, {
		Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 3,
		ZIndex = 7,
	})
	local textLabel = text(root, "", 22, fromRGB(110, 255, 110), 2.2, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.new(0, 220, 1, -4),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 7,
	})
	local empty = text(scrollingFrame, "", 18, fromRGB(196, 202, 226), 1.8, {
		Size = UDim2.fromOffset(xOffset2, 56),
		TextWrapped = true,
		ZIndex = 4,
		Visible = false,
	})
	return { root = root, label = label, count = count, value = textLabel, empty = empty }
end
local section = makeSection("BACKPACK", false)

local parent = section.label.Parent
local frame13 = new("Frame", {
	Name = "LockedNote",
	Size = UDim2.fromOffset(0, 26),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = fromRGB(20, 22, 32),
	BackgroundTransparency = 0.25,
	LayoutOrder = 4,
	ZIndex = 7,
}, parent)
corner(frame13, 9)
stroke(frame13, 1.6, fromRGB(120, 96, 30), true).Transparency = 0.2
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 9) }, frame13)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, frame13)
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Padlock,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromOffset(20, 20),
	LayoutOrder = 1,
	ZIndex = 8,
}, frame13)
text(frame13, "Locked animals are protected: tap one to unlock", 15, fromRGB(255, 226, 130), 1.6, {
	Size = UDim2.fromOffset(0, 22),
	AutomaticSize = Enum.AutomaticSize.X,
	LayoutOrder = 2,
	ZIndex = 8,
})

local section2 = makeSection("ON PLOT", true)
local yOffsets = { bag = 0, plot = 0 }

local lastText = ""
local function layoutPool(p)
	local yOffset = 4
	if p ~= true then
		for _, v3 in ipairs({
			{ s = section, list = list4, key = "bag" },
			{ s = section2, list = list5, key = "plot" },
		}) do
			v3.s.root.Size = UDim2.fromOffset(xOffset2, 44)
			v3.s.root.Position = UDim2.fromOffset(0, yOffset)
			yOffset += 54
			yOffsets[v3.key] = yOffset
			v3.s.empty.Size = UDim2.fromOffset(xOffset2, 56)
			v3.s.empty.Position = UDim2.fromOffset(0, yOffset)
			v3.s.empty.Visible = #v3.list == 0
			yOffset += #v3.list == 0 and 56 or math.ceil(#v3.list / v) * 188
			yOffset += 18
		end
		scrollingFrame.CanvasSize = UDim2.fromOffset(0, yOffset + 6)
	end
	local clamped = math.max(uiScale.Scale * uiScale2.Scale, 0.01)
	local v3 = scrollingFrame.CanvasPosition.Y / clamped - 188
	local v4 = scrollingFrame.CanvasPosition.Y / clamped
		+ math.max(scrollingFrame.AbsoluteWindowSize.Y / clamped, 300)
		+ 188
	local text2 = ""
	local list = {}
	local function place(list6, p: number)
		if #list6 == 0 then return end
		local start = math.max(0, math.floor((v3 - p) / 188))
		local limit = math.min(math.ceil(#list6 / v) - 1, math.floor((v4 - p) / 188))
		text2 ..= start .. ":" .. limit .. ";"
		for i = start, limit do
			for j = 0, v - 1 do
				local item = list6[i * v + j + 1]
				if item then
					list[#list + 1] = { item, UDim2.fromOffset(v2 + j * 156 + 73, p + i * 188 + 89) }
				end
			end
		end
	end
	place(list4, yOffsets.bag)
	place(list5, yOffsets.plot)
	if p == true and text2 == lastText then return end
	lastText = text2
	local uidSet = {}
	for _, item in ipairs(list) do
		uidSet[item[1].uid] = true
	end
	for k, value in pairs(valuesByKey2) do
		if not uidSet[k] then
			valuesByKey2[k] = nil
			value.item = nil
			value.root.Visible = false
			list3[#list3 + 1] = value
		end
	end
	for _, item in ipairs(list) do
		local item2, at = item[1], item[2]
		local v5 = valuesByKey2[item2.uid]
		local flag = v5 == nil
		if not v5 then
			for i = #list3, 1, -1 do
				if list3[i].petId == item2.id then
					v5 = table.remove(list3, i)
					break
				end
			end

			v5 = v5 or table.remove(list3)
			if not v5 then
				v5 = makeCard()
				list2[#list2 + 1] = v5
			end
			valuesByKey2[item2.uid] = v5
			v5.sc.Scale = 1
		end
		v5.item = item2
		if v5.at ~= at then
			v5.at = at
			if v5.tw then
				v5.tw:Cancel()
				v5.tw = nil
			end
			if flag or p == true or not gui.Enabled then
				v5.root.Position = at
			else
				v5.tw = tween(v5.root, 0.24, { Position = at })
			end
		end
		if flag or p ~= true then paint(v5) end
	end
end
scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function() layoutPool(true) end)

scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	for _, value in pairs(valuesByKey2) do
		if value.sc.Scale < 0.99 and not value.back then
			value.back = true
			tween(value.sc, 0.12, { Scale = 1 }).Completed:Once(function() value.back = nil end)
		end
	end
end)

local frame14 = new("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 16, 1, -12),
	Size = UDim2.new(1, -32, 0, 66),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, canvasGroup)
local list6 = { fromRGB(150, 255, 96), fromRGB(84, 222, 58), fromRGB(40, 168, 44) }
local list7 = { fromRGB(255, 112, 100), fromRGB(236, 46, 48), fromRGB(176, 18, 28) }
local list8 = { fromRGB(120, 122, 140), fromRGB(82, 84, 100), fromRGB(58, 60, 74) }
local textButton2, textLabel3 = glossyButton(
	frame14, list6[1], list6[2], list6[3], UDim2.fromOffset(460, 62), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5),
	"SELL ALL", 30
)
local textButtonUiScale = textButton2:FindFirstChildOfClass("UIScale")
local v3 = 0
local v4 = list6

local frame15 = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = black,
	BackgroundTransparency = 1,
	ZIndex = 60,
	Visible = false,
	Active = true,
}, canvasGroup)
local frame16 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(540, 236),
	BackgroundColor3 = white,
	ZIndex = 61,
}, frame15)
corner(frame16, 18)
grad(frame16, { { 0, fromRGB(58, 62, 78) }, { 1, fromRGB(30, 32, 42) } })
stroke(frame16, 4, color, true)
rim(frame16, 18, 0.7, 62)
local uiScale3 = new("UIScale", {}, frame16)
local frame17 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 50),
	BackgroundColor3 = white,
	ZIndex = 62,
	ClipsDescendants = true,
	Visible = false,
}, frame16)
corner(frame17, 18)
grad(frame17, { { 0, fromRGB(255, 104, 96) }, { 0.6, fromRGB(234, 44, 48) }, { 1, fromRGB(184, 20, 32) } })
new("Frame", {
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.new(0, 0, 1, -18),
	BackgroundColor3 = fromRGB(196, 26, 36),
	BorderSizePixel = 0,
	ZIndex = 62,
}, frame17)
local textLabel4 = text(frame17, "ARE YOU SURE?", 28, white, 3, { Size = UDim2.fromScale(1, 1), ZIndex = 63 })
local textLabel5 = text(frame16, "", 34, white, 3.2, {
	Position = UDim2.fromOffset(18, 22),
	Size = UDim2.new(1, -36, 0, 84),
	TextWrapped = true,
	RichText = true,
	ZIndex = 62,
})
local textLabel6 = text(frame16, "", 22, fromRGB(200, 206, 228), 2.2, {
	Position = UDim2.fromOffset(18, 108),
	Size = UDim2.new(1, -36, 0, 28),
	TextWrapped = true,
	ZIndex = 62,
})
local textButton3 = glossyButton(
	frame16, fromRGB(120, 124, 140), fromRGB(84, 88, 104), fromRGB(62, 64, 78), UDim2.fromOffset(236, 66),
	UDim2.new(0.5, 8, 1, -18), Vector2.new(0, 1), "CANCEL", 30
)
local textButton4, textLabel7 = glossyButton(
	frame16, fromRGB(150, 255, 96), fromRGB(84, 222, 58), fromRGB(40, 168, 44), UDim2.fromOffset(236, 66),
	UDim2.new(0.5, -8, 1, -18), Vector2.new(1, 1), "SELL", 30
)
for _, guiObject in ipairs({ textButton3, textButton4 }) do
	guiObject.ZIndex = 63
	for _, guiObject2 in ipairs(guiObject:GetDescendants()) do
		if guiObject2:IsA("GuiObject") then guiObject2.ZIndex = 64 end
	end
end

local function rebuildAll()
	table.clear(valuesByKey)
	local petInventory = LocalPlayer:FindFirstChild("PetInventory")
	local set = {}
	local placedPets = LocalPlayer:GetAttribute("PlacedPets")
	if type(placedPets) == "string" and placedPets ~= "" then
		for _, key in ipairs(string.split(placedPets, ",")) do
			set[key] = true
		end
	end
	local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	if not petInventory then return end
	for _, stringValue in ipairs(petInventory:GetChildren()) do
		if stringValue:IsA("StringValue") then
			local result = PetConfig.Get(stringValue.Value)
			if result then
				local rarity = PetConfig.GetRarity(result.Rarity) or {}
				valuesByKey[stringValue.Name] = {
					uid = stringValue.Name, id = stringValue.Value, name = result.Name or stringValue.Value, rarity = result.Rarity
						or "Common",
					order = rarity.Order or 1,
					color = rarity.Color or fromRGB(160, 160, 170), dark = rarity.Dark or fromRGB(90, 90, 100),

					price = EconomyConfig.SellPrice(if result.WorldId == "Rift" then PetConfig.GetMoneyPerSecond(result) else PetConfig.GetInstanceDisplayMoneyPerSecond(
						result,
						stringValue:GetAttribute("Size"),
						stringValue:GetAttribute("Visual")
					)),
					t = stringValue:GetAttribute("T") or 0,
					onPlot = set[stringValue.Name] == true, held = carriedPetUid == stringValue.Name
						and set[stringValue.Name] ~= true,
					locked = stringValue:GetAttribute("Locked") == true,
				}
			end
		end
	end

	for k in pairs(uidSet) do
		local value = valuesByKey[k]
		if not value or value.onPlot or value.held or value.locked then uidSet[k] = nil end
	end
end

local function fn2(): boolean
	return false
end
local function refreshSelection()
	count, sum = 0, 0
	for k in pairs(uidSet) do
		local value = valuesByKey[k]
		if value then
			count += 1
			sum += value.price
		end
	end
	local list = if count > 0 then list7 elseif v3 > 0 then list6 else list8
	textLabel3.Text = if count > 0 then ("SELL %d"):format(count) else "SELL ALL"
	textButton2.Active = list ~= list8
	textLabel3.TextTransparency = if list == list8 then 0.35 else 0
	if list ~= v4 then
		v4 = list
		local uiGradient = textButton2:FindFirstChildOfClass("UIGradient")
		if uiGradient then
			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, list[1]),
				ColorSequenceKeypoint.new(0.5, list[2]),
				ColorSequenceKeypoint.new(1, list[3]),
			})
		end
		if byTextButton[textButton2] then byTextButton[textButton2].setTint(list[1]) end
		if textButtonUiScale and fn2() then
			textButtonUiScale.Scale = 0.94
			tween(textButtonUiScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
end

local function rebuildView()
	table.clear(list)
	table.clear(list4)
	table.clear(list5)

	local count, sum, count2, count3 = 0, 0, 0, 0
	for _, value in pairs(valuesByKey) do
		if value.onPlot then
			count3 += 1
		else
			count2 += 1
		end
		if not value.onPlot and not value.held and not value.locked then
			count += 1
			sum += value.price
		end

		table.insert(list, value)
		table.insert(if value.onPlot then list5 else list4, value)
	end

	local kind = kinds[1]
	local function cmp(a, b): boolean
		if kind == "VALUE" then
			if a.price ~= b.price then return a.price > b.price end
		elseif kind == "RARITY" then
			if a.order ~= b.order then return a.order > b.order end
			if a.price ~= b.price then return a.price > b.price end
		elseif a.t ~= b.t then
			return a.t > b.t
		end

		return a.uid < b.uid
	end
	table.sort(list4, cmp)
	table.sort(list5, cmp)

	v3 = count

	section.count.Text = ("(%d)"):format(#list4)
	section2.count.Text = ("(%d)"):format(#list5)
	section.value.Text = if count > 0 then money(sum) else ""
	section2.value.Text = ""
	section.empty.Text = count2 + count3 == 0 and "You don't have any animals yet. Throw your spear to hatch some!"
		or count2 == 0 and "Your backpack is empty. Pick animals up from your plot to sell them."
		or "No animals in your backpack."

	section2.empty.Text = count3 == 0 and "No animals on your plot." or "No animals on your plot."
	layoutPool()
	refreshSelection()
end

local debounce = false
local debounce2 = false
fn2 = function() return debounce2 end
local function queueRebuild()
	if debounce then return end
	debounce = true
	task.defer(function()
		debounce = false
		if debounce2 then
			rebuildAll()
			rebuildView()
		end
	end)
end

fn = function(state)
	local item = state.item
	if not item then return end
	if item.locked and not item.onPlot and not item.held then
		local uid = item.uid
		if lastUid ~= uid then
			lastUid = uid
			UIFeedback.Play("Click", 0.9)
			layoutPool()
			task.delay(4, function()
				if lastUid == uid then
					lastUid = nil
					layoutPool()
				end
			end)
			return
		end
		lastUid = nil
		UIFeedback.Play("Click", 1.15)
		task.spawn(function()
			local success, result
			for _ = 1, 4 do
				success, result = pcall(function()
					return PetInventory:InvokeServer("Lock", uid, false, true)
				end)
				if not success or type(result) ~= "table" or not result.busy then
					break
				end
				task.wait(0.15)
			end
			if success and type(result) == "table" and result.ok then
				NoticeBanner.Show("UNLOCKED", item.name .. " can be sold now.", "ok", 1.6)
			else
				NoticeBanner.Show(
					"COULDN'T UNLOCK",
					type(result) == "table" and result.msg or "Please try again.",
					"warn",
					2.5
				)
			end
			if debounce2 then
				rebuildAll()
				rebuildView()
			end
		end)
		return
	end
	if item.onPlot or item.held then
		UIFeedback.Play("Click", 0.8)
		NoticeBanner.Show(
			item.held and "IN YOUR HANDS" or "ON YOUR PLOT",
			item.held and "Put it away first to sell it."
				or "Animals on your plot are protected. Pick it up from your plot first to sell it.",
			"info",
			2.5
		)
		return
	end
	if uidSet[item.uid] then
		uidSet[item.uid] = nil
	else
		uidSet[item.uid] = true
	end
	UIFeedback.Play("Click", if uidSet[item.uid] then 1.15 else 0.9)
	state.sc.Scale = 0.92
	tween(state.sc, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	paint(state)
	refreshSelection()
end

local function moneyBurst(total: number, textButton)
	local position = textButton.AbsolutePosition + textButton.AbsoluteSize / 2
	local textLabel = text(gui, "+" .. money(total), 40, fromRGB(150, 255, 120), 3, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(400, 60),
		ZIndex = 100,
	})
	local uiScale = new("UIScale", { Scale = 0.4 }, textLabel)
	tween(uiScale, 0.3, { Scale = 1.15 }, Enum.EasingStyle.Back)
	tween(textLabel, 1.1, { Position = UDim2.fromOffset(position.X, position.Y - 140) }, Enum.EasingStyle.Quad)
	task.delay(0.6, function()
		tween(textLabel, 0.5, { TextTransparency = 1 })
		local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			tween(uiStroke, 0.5, { Transparency = 1 })
		end
	end)
	task.delay(1.2, function() textLabel:Destroy() end)

	imageLabel2.Size = UDim2.fromOffset(64, 64)
	tween(imageLabel2, 0.35, { Size = UDim2.fromOffset(50, 50) }, Enum.EasingStyle.Back)
end

local debounce3 = false
local v5

local function hideModal()
	v5 = nil
	tween(frame15, 0.12, { BackgroundTransparency = 1 })
	tween(uiScale3, 0.12, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.12, function()
		if not v5 then frame15.Visible = false end
	end)
end
local function showModal(kind: string, uids, count: number, total: number, _: number)
	v5 = { kind = kind, uids = uids, count = count }
	textLabel4.Text = kind == "all" and "SELL ALL?" or ("SELL %d?"):format(count)

	local uiGradient = textButton4:FindFirstChildOfClass("UIGradient")
	if uiGradient then
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, list6[1]),
			ColorSequenceKeypoint.new(0.5, list6[2]),
			ColorSequenceKeypoint.new(1, list6[3]),
		})
	end
	textLabel7.Text = "SELL"
	textLabel5.Text = ('Sell <font color="#FFD84A">%d</font> animal%s for <font color="#8CFF3C">%s</font>?'):format(
		count,
		count == 1 and "" or "s",
		money(total)
	)

	local count2 = 0
	local uidSet
	if uids then
		uidSet = {}
		for _, uid in ipairs(uids) do
			uidSet[uid] = true
		end
	end
	for k, value in pairs(valuesByKey) do
		if
			not value.onPlot
			and not value.held
			and not value.locked
			and (not uidSet or uidSet[k])
			and (value.rarity == "Secret" or value.rarity == "Divine" or value.rarity == "Cosmic")
		then
			count2 += 1
		end
	end
	if count2 > 0 then
		textLabel6.Text = ("Includes %d Secret or better!"):format(count2)
	else
		textLabel6.Text = "Animals on your plot and locked animals are kept."
	end
	textLabel6.TextColor3 = if count2 > 0 then fromRGB(255, 206, 84) else fromRGB(200, 206, 228)
	frame15.Visible = true
	frame15.BackgroundTransparency = 1
	tween(frame15, 0.15, { BackgroundTransparency = 0.45 })
	uiScale3.Scale = 0.7
	tween(uiScale3, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	UIFeedback.Play("Open")
end

local function request(kind: string, options, flag: boolean, p: number?)
	if debounce3 then return end
	debounce3 = true
	local success, result

	if kind == "all" then
		success, result = pcall(function() return PetInventory:InvokeServer("SellAll", flag, p) end)
	else
		success, result = pcall(function()
			return PetInventory:InvokeServer("SellMany", options, flag, p)
		end)
	end
	debounce3 = false
	if not success or type(result) ~= "table" then
		NoticeBanner.Show("SELL FAILED", "Please try again.", "warn", 2.5)
		return
	end
	if result.busy then return end
	if result.needConfirm then
		showModal(kind, options, result.count or 0, result.total or 0, result.protected or 0)
		return
	end
	if result.ok then
		hideModal()
		for _, option in ipairs(options or {}) do
			uidSet[option] = nil
		end
		if kind == "all" then table.clear(uidSet) end
		UIFeedback.Play("Purchase")
		moneyBurst(result.total or 0, textButton2)
		queueRebuild()
	else
		hideModal()
		NoticeBanner.Show("NOTHING TO SELL", result.msg or "No animals to sell.", "info", 3)
		queueRebuild()
	end
end

textButton2.Activated:Connect(function()
	if count == 0 then
		if v3 > 0 then request("all", nil, false) end
		return
	end
	local keys = {}
	for key in pairs(uidSet) do
		table.insert(keys, key)
	end
	if #keys > 500 then
		NoticeBanner.Show(
			"TOO MANY SELECTED",
			"Sell up to 500 at a time, or tap them again and use SELL ALL.",
			"warn",
			3
		)
		return
	end
	request("many", keys, false)
end)
textButton3.Activated:Connect(hideModal)
textButton4.Activated:Connect(function()
	local v = v5
	if not v then return end
	request(v.kind, v.uids, true, v.count)
end)

local function applyMode(flag: boolean)
	if flag == lastValue and frame.Size.X.Offset == xOffset then return end
	lastValue = flag
	xOffset = if flag then 660 else 860
	yOffset = if flag then 460 else 580
	frame.Size = UDim2.fromOffset(xOffset, yOffset)
	canvasGroup.Size = UDim2.fromOffset(xOffset, yOffset)
	textButton2.Size = UDim2.fromOffset(if flag then 400 else 460, 62)
	recalcGrid()
	if debounce2 then rebuildView() end
end
local function fit()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height
	local y = math.max(160, viewportSize.Y - height - 16)
	local sellUICompact = LocalPlayer:GetAttribute("SellUICompact")
	applyMode(if typeof(sellUICompact) == "boolean" then sellUICompact else math.min(y / 580, viewportSize.X * 0.96 / 860) < 0.78)
	local scale = math.max(
		0.4,
		math.min(y * (y < 520 and not UIKit.OnPhone() and 0.9 or 1) / yOffset, viewportSize.X * 0.96 / xOffset, 1.15)
	)
	uiScale.Scale = scale
	frame.Position = UDim2.new(0.5, 0, 0, height + 8 + math.max(y, yOffset * scale) / 2)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
LocalPlayer:GetAttributeChangedSignal("SellUICompact"):Connect(fit)

local function popCards()
	if MenuMotion.Reduced() then return end
	local list = {}
	for _, value in pairs(valuesByKey2) do
		table.insert(list, value)
	end
	table.sort(list, function(a, b): boolean
		local position = a.root.Position
		local rootPosition = b.root.Position
		if position.Y.Offset ~= rootPosition.Y.Offset then
			return position.Y.Offset < rootPosition.Y.Offset
		end
		return position.X.Offset < rootPosition.X.Offset
	end)
	local clamped = math.min(0.032, 0.34 / math.max(1, #list - 1))
	for i, item in ipairs(list) do
		item.sc.Scale = 0.001
		task.delay(0.04 + (i - 1) * clamped, function()
			item.sc.Scale = 0.42
			tween(item.sc, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
end
local renderSteppedConnection
local flag = false
local lastTime = 0
local function open()
	if
		debounce2
		or LocalPlayer:GetAttribute("IsThrowing") == true
		or LocalPlayer:GetAttribute("InThrowCinematic") == true
	then
		return
	end
	debounce2 = true
	MenuMotion.Opened("Sell")
	pcall(UIFeedback.Open)
	fit()
	rebuildAll()
	gui.Enabled = true
	rebuildView()
	popCards()
	textLabel2.Text = money(LocalPlayer:GetAttribute("Money") or 0)
	textButton.BackgroundTransparency = 1
	tween(textButton, MenuMotion.BLUR_IN, { BackgroundTransparency = 0.4 })
	MenuMotion.PlayOpen(uiScale2, canvasGroup)
	pcall(UIFeedback.Focus, true)
	frame5.Position = UDim2.new()
	task.delay(0.3, layoutPool)
	local startTime = os.clock()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		local v = elapsed % 6 / 6
		uiGradient.Offset = Vector2.new(math.clamp(v / 0.35, 0, 1) * 2 + -1, 0)
		imageLabel.Rotation = elapsed * 30
		imageLabel2.Rotation = math.sin(elapsed * 2.1) * 7
		if elapsed > 0.05 then mountSome() end
	end)
end
local function closeMenu()
	if not debounce2 then return end
	debounce2 = false
	lastTime = os.clock()
	v5 = nil
	frame15.Visible = false
	pcall(UIFeedback.Close)
	pcall(UIFeedback.Focus, false)
	tween(textButton, MenuMotion.CLOSE_TIME, { BackgroundTransparency = 1 })
	MenuMotion.Closed("Sell")
	MenuMotion.PlayClose(uiScale2, canvasGroup, function()
		if debounce2 then return end
		gui.Enabled = false
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		for _, item in ipairs(list2) do
			item.vp:ClearAllChildren()
			item.vp.CurrentCamera = nil
			item.petId = nil
			item.want = nil
		end
	end)
end
hit.Activated:Connect(function()
	flag = true
	closeMenu()
end)
MenuMotion.Register("Sell", {
	gui = gui,
	cascade = false,
	close = function()
		flag = true
		closeMenu()
	end,
	canDismiss = function(): boolean return not frame15.Visible end,
})

local function bindInv(instance)
	local function hook(child)
		child:GetAttributeChangedSignal("Locked"):Connect(queueRebuild)
	end
	for _, child in ipairs(instance:GetChildren()) do
		hook(child)
	end
	instance.ChildAdded:Connect(function(child)
		hook(child)
		queueRebuild()
	end)
	instance.ChildRemoved:Connect(queueRebuild)
end
local petInventory = LocalPlayer:FindFirstChild("PetInventory")
if petInventory then bindInv(petInventory) end
LocalPlayer.ChildAdded:Connect(function(child)
	if child.Name == "PetInventory" then
		bindInv(child)
		queueRebuild()
	end
end)
LocalPlayer:GetAttributeChangedSignal("PlacedPets"):Connect(queueRebuild)
LocalPlayer:GetAttributeChangedSignal("CarriedPetUid"):Connect(queueRebuild)
LocalPlayer:GetAttributeChangedSignal("Money")
	:Connect(function()
		textLabel2.Text = money(LocalPlayer:GetAttribute("Money") or 0)
	end)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then closeMenu() end
end)

local v6 = 8.1
local v7 = 8.8
local sellPad
local flag2 = false
task.spawn(function()
	while not sellPad do
		local map = Workspace:FindFirstChild("Map")
		local sellStall = map and map:FindFirstChild("SellStall")
		sellPad = sellStall and sellStall:FindFirstChild("SellPad")
		if not sellPad then task.wait(1) end
	end
	local currentSellPad = sellPad
	local edge = currentSellPad:FindFirstChild("PadGui") and currentSellPad.PadGui:FindFirstChild("Edge")
	local scale = if edge and edge:IsA("GuiObject") then edge.Size.X.Scale else 0.84
	v6 = math.min(currentSellPad.Size.X, currentSellPad.Size.Z) * scale / 2 + 1.1
	v7 = v6 + 0.7
end)
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.1 then return end
	elapsed = 0
	local currentSellPad = sellPad
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not currentSellPad or not currentSellPad.Parent or not humanoidRootPart then return end
	local offset = humanoidRootPart.Position - currentSellPad.Position
	local vector2 = Vector2.new(offset.X, offset.Z)
	local magnitude = vector2.Magnitude
	local flag3 = offset.Y > -2 and offset.Y < 8 and magnitude <= (if flag2 then v7 else v6)
	if flag3 then
		flag2 = true
		if not flag and not debounce2 then open() end
	elseif flag2 then
		flag2 = false
		flag = false
		closeMenu()
	end
end)

new("BindableFunction", { Name = "SellApi" }, script).OnInvoke = function(kind: string)
	if kind == "Open" then
		open()
	elseif kind == "Close" then
		closeMenu()
	end
	return debounce2
end