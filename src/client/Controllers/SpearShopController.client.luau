local UIFeedback = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback"))
local MenuMotion = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MenuMotion"))
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local functions = {
	Active = function(): boolean
		return false
	end,
}
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local PurchaseBanner = require(Shared:WaitForChild("PurchaseBanner"))
local LimitedCard = require(Shared:WaitForChild("LimitedCard"))
require(Shared:WaitForChild("LimitedBenefitView"))
require(Shared:WaitForChild("SpearOwnershipBadge"))

local function purchaseError(reason: string?)
	local reason2 = tostring(reason or ""):lower()
	if reason2:find("money") or reason2:find("afford") then
		PurchaseBanner.Error("Not enough money!")
	elseif reason2:find("own") then
		PurchaseBanner.Error("You already own this spear!")
	elseif reason and reason ~= "" then
		PurchaseBanner.Error(tostring(reason))
	else
		PurchaseBanner.Error("Can't buy that right now!")
	end
end
local SpearShop = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SpearShop")
local WindowDoor = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("WindowDoor"))

local Players2 = game:GetService("Players")
local LocalPlayer = Players2.LocalPlayer
local startTime = os.clock()
WindowDoor.Wait(script, "SpearShopApi", function(): boolean
	if
		(tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0
		and LocalPlayer:GetAttribute("DataLoaded") == true
		and os.clock() - startTime > 8
	then
		return true
	end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return false end
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local spearShop = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SpearShop")
	local shopZone = spearShop and spearShop:FindFirstChild("ShopZone", true)
	return humanoidRootPart ~= nil
		and shopZone ~= nil
		and shopZone:IsA("BasePart")
		and (humanoidRootPart.Position - shopZone.Position).Magnitude < 34
end)

local AttentionBadge = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AttentionBadge"))

local localPlayer = Players.LocalPlayer
local PlayerGui = localPlayer:WaitForChild("PlayerGui")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)
local fromRGB = Color3.fromRGB
local Cash = HudAssets.Icons.Cash
local assetIds = {
	"rbxassetid://89549014873179",
	"rbxassetid://92406338742501",
	"rbxassetid://102144117365089",
	"rbxassetid://125540859091042",
}

local icons = {
	Master_Spear = "rbxassetid://95170868826580",
	Starpiercer_Spear = "rbxassetid://136739925670931",
	Starpiercer_Owner = "rbxassetid://136739925670931",
	Wooden_Spear = "rbxassetid://136887962859750",
	Bamboo_Lantern_Spear = "rbxassetid://98483618326548",
	Copper_Reed_Spear = "rbxassetid://71059808015227",
	Iron_Spear = "rbxassetid://136437102420543",
	Bone_Hunter_Spear = "rbxassetid://107498507392102",
	Galeweave_Spear = "rbxassetid://80423777132546",
	Iron_Sentinel_Spear = "rbxassetid://78639499483179",
	Viperstrike_Spear = "rbxassetid://77677350031719",
	Crystal_Fang_Spear = "rbxassetid://91052136436574",
	Jade_Emperor_Spear = "rbxassetid://115646793451048",
	Beast_Piercer_Spear = "rbxassetid://106541572841320",
	Aftershock_Spear = "rbxassetid://101630151894746",
	Royal_Lance_Spear = "rbxassetid://119282416656755",
	Nightmare_Spear = "rbxassetid://130827688885863",
	Venomthorn_Spear = "rbxassetid://125970533316255",
	Avalon_Spear = "rbxassetid://107970328035488",
	Abyssal_Trident_Spear = "rbxassetid://101258787458606",
	Requiem_Spear = "rbxassetid://128336285360734",
	Clockwork_Piercer_Spear = "rbxassetid://110375795500643",
	Meteor_Breaker_Spear = "rbxassetid://89215230598707",
	Supernova_Spear = "rbxassetid://135212211286047",
	Lunar_Eclipse_Celestial_Spear = "rbxassetid://86360325881435",
	Oblivion_Spear = "rbxassetid://132306031059196",
	Eternity_Spear = "rbxassetid://133027081637834",
	Celestial_Spear = "rbxassetid://78088963459050",
	Elemental_Twins = "rbxassetid://138499031018058",

	Jade_Dragon_Spear = "rbxassetid://90185706516594",
	Genesis_Twins = "rbxassetid://78248899312997",
	Godslayer_Spear = "rbxassetid://139841367598119",
	Hunter_ThunderFang = "rbxassetid://113342578147913",
	Hunter_FrostMonarch = "rbxassetid://123618798557150",
	Hunter_Phoenix = "rbxassetid://82142198974152",
	Hunter_Dreadwyrm = "rbxassetid://77726447640330",
	Supernova_Celestial = "rbxassetid://88937708140874",
	Eclipse_Devourer = "rbxassetid://134247249625761",
	Veyroth_Greatsword = "rbxassetid://111722957613264",
	VIP_Kingmaker = "rbxassetid://96436858391912",
}

local list = {
	fromRGB(255, 86, 86),
	fromRGB(255, 170, 60),
	fromRGB(255, 230, 80),
	fromRGB(110, 220, 90),
	fromRGB(70, 190, 255),
	fromRGB(150, 110, 255),
}
local top = fromRGB(170, 245, 70)
local bot = fromRGB(76, 196, 40)
local result = fromRGB(170, 170, 178)
local result2 = fromRGB(118, 118, 128)
local _ = { best = fromRGB(50, 130, 230), money = fromRGB(86, 196, 60) }

local v
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function corner(parent, offset)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function stroke(parent, thickness, color2, flag)
	return new("UIStroke", {
		Thickness = thickness, Color = color2 or color, LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if flag then Enum.ApplyStrokeMode.Border else Enum.ApplyStrokeMode.Contextual,
	}, parent)
end
local function vgrad(parent, p, p2)
	return new("UIGradient", { Color = ColorSequence.new(p, p2), Rotation = 90 }, parent)
end
local function tween(instance, duration, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end
local function text(parent, text2, textSize, textColor, thickness, options)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text2,
		TextSize = textSize,
		TextColor3 = textColor or white,
	}, parent)
	if thickness and thickness > 0 then stroke(textLabel, thickness, color) end
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	return textLabel
end
local function studTile(parent, p: number, imageTransparency, zIndex, imageColor)
	return new("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://91886208165707", ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(p, p), ImageTransparency = imageTransparency, ImageColor3 = imageColor or white, ZIndex = zIndex,
	}, parent)
end
local function rainbowGradient(parent, rotation, alpha)
	local colorSequenceKeypoints = {}
	for i, item in ipairs(list) do
		table.insert(
			colorSequenceKeypoints,
			ColorSequenceKeypoint.new((i - 1) / (#list - 1), if alpha then item:Lerp(white, alpha) else item)
		)
	end

	return new("UIGradient", { Color = ColorSequence.new(colorSequenceKeypoints), Rotation = rotation or 0 }, parent)
end

local function flatButton(frame, p, p2, xOffset, yOffset, top, bot, text2, options)
	options = options or {}
	local z = options.z or 5
	local holder = new("Frame", {
		Position = UDim2.fromOffset(p + xOffset / 2, p2 + yOffset / 2), Size = UDim2.fromOffset(xOffset, yOffset), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, frame)
	local scale = new("UIScale", {}, holder)
	local r = UIKit.Radius(yOffset)
	if not options.noLip then
		local frame2 = new("Frame", {
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = bot:Lerp(color, 0.45),
			BorderSizePixel = 0,
			ZIndex = z,
		}, holder)
		corner(frame2, r)
		stroke(frame2, 4, color, true)
	end
	local frame2 = new(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = z },
		holder
	)
	corner(frame2, r)
	local grad = vgrad(frame2, top, bot)
	stroke(frame2, options.edgeT or 4, options.edge or color, true)
	studTile(frame2, options.tile or 22, 0.82, z)
	UIKit.Dress(frame2, { r = r, top = top, z = z, corner = false })
	local label = text(frame2, text2, options.textSize or 34, white, options.textStroke or 3.5, {
		Size = UDim2.fromScale(1, 1),
		ZIndex = z + 2,
	})
	if options.icon then
		label.Size = UDim2.new(1, -(options.iconPx + 8), 1, 0)
		label.Position = UDim2.fromOffset(options.iconPx + 8, 0)
		new("ImageLabel", {
			BackgroundTransparency = 1, Image = options.icon, Size = UDim2.fromOffset(options.iconPx, options.iconPx), Position = UDim2.new(0, 12, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5), ZIndex = z + 2, ScaleType = Enum.ScaleType.Fit,
		}, frame2)
	end
	local hit = new("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = z + 3,
		AutoButtonColor = false,
	}, holder)
	local v = { holder = holder, hit = hit, label = label, grad = grad, top = top, bot = bot }
	UIFeedback.BindPop(hit, {
		scale = scale,
		click = options.click,
		darken = function(p) grad.Color = UIFeedback.PopColors(v.top, v.bot, p) end,
	})
	return v
end

local set = {}
local function money()
	return localPlayer:GetAttribute("Money") or 0
end
local function equippedId()
	return localPlayer:GetAttribute("EquippedSpearId") or SpearCatalog.Economy.StarterSpearId
end
local function stateOf(data): string
	if data.Id == equippedId() then
		return "equipped"
	end
	if set[data.Id] then return "owned" end
	if data.Limited then return "limited" end
	return money() >= data.Price and "buy" or "poor"
end
local function isRainbow(rarity): boolean
	return rarity.Name == "Divine" or rarity.Name == "Cosmic"
end
local function plateColor(rarity)
	if rarity.Name == "Secret" then return fromRGB(112, 116, 132) end
	return rarity.Color
end

local byName = {
	Divine = { fromRGB(255, 232, 120), fromRGB(255, 248, 205), fromRGB(236, 168, 52) },
	Cosmic = { fromRGB(80, 230, 255), fromRGB(196, 248, 255), fromRGB(132, 110, 240) },
	Secret = { fromRGB(150, 156, 176), fromRGB(236, 240, 250), fromRGB(108, 114, 134) },
	Limited = { fromRGB(255, 200, 56), fromRGB(255, 248, 222), fromRGB(255, 150, 40), fromRGB(255, 222, 128) },
}

local list2 = {}
local function paletteAt(pal, p: number)
	p %= 1
	local len = #pal
	local product = p * len
	local rounded = math.floor(product)
	local item = pal[rounded + 1]
	local item2 = pal[(rounded + 1) % len + 1]
	local alpha = product - rounded
	alpha = alpha * alpha * (3 - 2 * alpha)
	return item:Lerp(item2, alpha)
end
local function addGlide(label, pal, cell)
	label.TextColor3 = white
	local g = new("UIGradient", {}, label)
	table.insert(list2, { g = g, pal = pal, cell = cell, label = label })
end
local function stepGlides(elapsed)
	local absolutePosition = v and v.AbsolutePosition
	local absoluteWindowSize = v and v.AbsoluteWindowSize
	for _, item in ipairs(list2) do
		local cellAbsolutePosition = item.cell.AbsolutePosition
		local absoluteSize = item.cell.AbsoluteSize
		if
			not absolutePosition
			or cellAbsolutePosition.X + absoluteSize.X >= absolutePosition.X
				and cellAbsolutePosition.X <= absolutePosition.X + absoluteWindowSize.X
		then
			local colorSequenceKeypoints = {}
			local progress = elapsed / 2.6
			for i = 0, 8 do
				local time = i / 8
				table.insert(
					colorSequenceKeypoints,
					ColorSequenceKeypoint.new(time, paletteAt(item.pal, time * 0.9 - progress))
				)
			end
			item.g.Color = ColorSequence.new(colorSequenceKeypoints)
		end
	end
end

local gui = new("ScreenGui", {
	Name = "SpearShopGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 8, Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}, PlayerGui)
local frame = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(1180, 772),
	BackgroundTransparency = 1,
}, gui)
local uiScale = new("UIScale", {}, frame)
local frame2 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, frame)
local uiScale2 = new("UIScale", {}, frame2)

corner(new("Frame", {
	Name = "Shadow",
	Position = UDim2.fromOffset(4, 10),
	Size = UDim2.fromOffset(1180, 764),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 0.68,
	BorderSizePixel = 0,
	ZIndex = 0,
}, frame2), 24)

local frame3 = new("Frame", {
	Name = "ShadowSoft",
	Position = UDim2.fromOffset(-6, 8),
	Size = UDim2.fromOffset(1192, 778),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 0.86,
	BorderSizePixel = 0,
	ZIndex = 0,
}, frame2)
corner(frame3, 30)

local canvasGroup = new("CanvasGroup", {
	Size = UDim2.fromOffset(1180, 764),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
}, frame2)
corner(canvasGroup, 22)
local frame4 = new("Frame", {
	Name = "Bg",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 1,
}, canvasGroup)
corner(frame4, 22)
vgrad(frame4, fromRGB(56, 58, 68), fromRGB(32, 33, 40))
studTile(frame4, 30, 0.88, 1)

local frame5 = new("Frame", {
	Name = "Outline",
	Position = UDim2.fromOffset(2.5, 2.5),
	Size = UDim2.new(1, -5, 1, -5),
	BackgroundTransparency = 1,
	ZIndex = 60,
}, canvasGroup)
corner(frame5, 20)
stroke(frame5, 4, color, true)

local frame6 = new("Frame", {
	Size = UDim2.fromOffset(1180, 84),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
}, canvasGroup)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fromRGB(255, 206, 100)),
		ColorSequenceKeypoint.new(0.5, fromRGB(255, 150, 34)),
		ColorSequenceKeypoint.new(1, fromRGB(232, 102, 14)),
	}),
}, frame6)

local frame7 = new("Frame", {
	Size = UDim2.new(1, 0, 0, 26),
	Position = UDim2.new(0, 0, 1, -26),
	BackgroundColor3 = fromRGB(210, 90, 12),
	BorderSizePixel = 0,
	ZIndex = 2,
}, frame6)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.3) }, frame7)
studTile(frame6, 30, 0.9, 2)
local frame8 = new("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0.42, 0, 0.5, 0),
	Size = UDim2.fromOffset(560, 560),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 3,
}, frame6)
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
}, frame8)
local frame9 = new(
	"Frame",
	{ Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 3 },
	frame6
)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, frame9)

new("Frame", {
	Position = UDim2.fromOffset(0, 84),
	Size = UDim2.fromOffset(1180, 6),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 4,
}, canvasGroup)

new("Frame", {
	Name = "HeadBevel",
	Position = UDim2.fromOffset(0, 90),
	Size = UDim2.fromOffset(1180, 2),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 4,
}, canvasGroup)
text(frame6, "Spear Shop", 56, white, 5, {
	Position = UDim2.fromOffset(28, 4),
	Size = UDim2.fromOffset(560, 76),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
})

local frame10 = new("Frame", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromOffset(1052, 42),
	Size = UDim2.fromOffset(250, 58),
	BackgroundColor3 = fromRGB(40, 30, 22),
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ZIndex = 6,
}, canvasGroup)
corner(frame10, 10)
stroke(frame10, 4, color, true)
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = Cash,
	Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 8, 0.5, 0),
	AnchorPoint = Vector2.new(0, 0.5),
	ZIndex = 7,
	ScaleType = Enum.ScaleType.Fit,
}, frame10)
local textLabel = text(frame10, "$0", 34, fromRGB(150, 255, 90), 3.5, {
	Position = UDim2.fromOffset(58, 0),
	Size = UDim2.new(1, -66, 1, 0),
	ZIndex = 7,
})

local result3 = UIKit.Close(canvasGroup, {
	px = 64,
	anchor = Vector2.new(0.5, 0.5),
	position = UDim2.fromOffset(1128, 40),
	z = 6,
})
local hit = result3.hit

local scrollingFrame = new("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 178), Size = UDim2.fromOffset(1180, 492), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5,
	ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(), ElasticBehavior = Enum.ElasticBehavior.Always,
	ScrollBarThickness = 8,
	ScrollBarImageColor3 = fromRGB(200, 200, 210), ScrollBarImageTransparency = 0.2, HorizontalScrollBarInset = Enum.ScrollBarInset.None,
}, canvasGroup)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 16),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Top,
}, scrollingFrame)
new(
	"UIPadding",
	{ PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20), PaddingTop = UDim.new(0, 14) },
	scrollingFrame
)
v = scrollingFrame

local UserInputService = game:GetService("UserInputService")
local RunService2 = game:GetService("RunService")

local v2, renderSteppedConnection
local lastTime = 0
local function fn()
	return v2 ~= nil and v2.on or os.clock() - lastTime < 0.12
end
local function maxX(): number
	return math.max(0, scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.AbsoluteWindowSize.X)
end
local function put(value: number)
	scrollingFrame.CanvasPosition = Vector2.new(math.clamp(value, 0, maxX()), 0)
end
local function stopGlide()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

local function onRow(position: Vector3): boolean
	local absolutePosition = scrollingFrame.AbsolutePosition
	local absoluteSize = scrollingFrame.AbsoluteSize
	if
		position.X < absolutePosition.X
		or position.X > absolutePosition.X + absoluteSize.X
		or position.Y < absolutePosition.Y
		or position.Y > absolutePosition.Y + absoluteSize.Y - 16
	then
		return false
	end
	for _, button in ipairs(PlayerGui:GetGuiObjectsAtPosition(position.X, position.Y)) do
		if button == scrollingFrame or button:IsDescendantOf(scrollingFrame) then return true end
		if button.Active or button:IsA("GuiButton") then return false end
	end
	return false
end
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 or not gui.Enabled then return end
	stopGlide()
	if not onRow(input.Position) then return end
	v2 = {
		x = input.Position.X,
		from = scrollingFrame.CanvasPosition.X,
		on = false,
		v = 0,
		lx = input.Position.X,
		lt = os.clock(),
	}
end)
UserInputService.InputChanged:Connect(function(input)
	local v = v2
	if not v or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	if not gui.Enabled then
		v2 = nil
		return
	end
	local x = input.Position.X
	local now = os.clock()
	if not v.on then
		if math.abs(x - v.x) < 8 then return end
		local x2 = scrollingFrame.CanvasPosition.X
		v.on = true
		v.x = x
		v.from = x2
	end
	local elapsed = math.max(now - v.lt, 1 / 240)
	v.v += ((v.lx - x) / elapsed - v.v) * math.min(1, elapsed * 18)
	v.lx = x
	v.lt = now
	put(v.from + v.x - x)
end)
UserInputService.InputEnded:Connect(function(input)
	local v = v2
	if not v or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	v2 = nil
	if not v.on then return end
	lastTime = os.clock()
	local v3 = if lastTime - v.lt > 0.08 then 0 else math.clamp(v.v, -4500, 4500)
	if math.abs(v3) < 60 then return end
	stopGlide()
	renderSteppedConnection = RunService2.RenderStepped:Connect(function(dt: number)
		local x = scrollingFrame.CanvasPosition.X + v3 * dt
		put(x)
		v3 *= math.exp(dt * -4.2)
		if math.abs(v3) < 25 or x <= 0 or x >= maxX() or not gui.Enabled then
			stopGlide()
		end
	end)
end)
scrollingFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		stopGlide()
	end
end)

local frame11 = new("Frame", {
	Name = "Footer",
	Position = UDim2.fromOffset(0, 670),
	Size = UDim2.fromOffset(1180, 94),
	BackgroundColor3 = fromRGB(12, 10, 18),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 4,
}, canvasGroup)
new("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 5 }, frame11)

local flatButton2 = flatButton(frame2, 20, 684, 286, 62, fromRGB(255, 214, 92), fromRGB(236, 136, 20), "Equip Best", {
	textSize = 36,
	z = 10,
	click = false,
})
local flatButton3 = flatButton(frame2, 322, 684, 250, 62, fromRGB(96, 176, 255), fromRGB(34, 104, 220), "Buy Best", {
	textSize = 36,
	z = 10,
	click = false,
})

local frame12 = new("Frame", {
	Name = "YourLuck",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromOffset(725, 682),
	Size = UDim2.fromOffset(268, 68),
	BackgroundColor3 = fromRGB(24, 22, 32),
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ZIndex = 10,
}, frame2)
corner(frame12, 12)
stroke(frame12, 3, color, true)
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Luck,
	Size = UDim2.fromOffset(56, 56),
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 8, 0.5, 0),
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 11,
}, frame12)
text(frame12, "YOUR SPEAR", 23, fromRGB(206, 208, 224), 2.5, {
	Position = UDim2.fromOffset(70, 5),
	Size = UDim2.new(1, -78, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 11,
})
local textLabel2 = text(frame12, "", 34, fromRGB(98, 255, 60), 3.5, {
	Position = UDim2.fromOffset(70, 27),
	Size = UDim2.new(1, -78, 0, 38),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextScaled = true,
	ZIndex = 11,
})
new("UITextSizeConstraint", { MaxTextSize = 34 }, textLabel2)

local flatButton4 = flatButton(frame2, 878, 684, 282, 62, top, bot, "Get Money", {
	textSize = 34,
	z = 10,
	icon = Cash,
	iconPx = 48,
})
local textLabel3 = text(frame2, "", 25, white, 3, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(552, 42), Size = UDim2.fromOffset(500, 66),
	BackgroundColor3 = color, BackgroundTransparency = 1, TextTransparency = 1, TextWrapped = true, RichText = true, ZIndex = 50,
})
corner(textLabel3, 10)
local uiStroke = textLabel3:FindFirstChildOfClass("UIStroke")
uiStroke.Transparency = 1
local count = 0
local function showToast(text2, textColor)
	count += 1
	local thisCount = count
	textLabel3.Text = text2
	textLabel3.TextColor3 = textColor or white
	textLabel3.BackgroundTransparency = 0.15
	textLabel3.TextTransparency = 0
	uiStroke.Transparency = 0
	task.delay(2.2, function()
		if thisCount ~= count then return end
		tween(textLabel3, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 })
		tween(uiStroke, 0.3, { Transparency = 1 })
	end)
end

local frame13 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(590, 412),
	Size = UDim2.fromOffset(700, 380),
	BackgroundColor3 = fromRGB(48, 48, 54),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 100,
}, frame2)
stroke(frame13, 6, color, true)
studTile(frame13, 30, 0.86, 100)
local frame14 = new(
	"Frame",
	{ Size = UDim2.new(1, 0, 0, 72), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 101 },
	frame13
)
vgrad(frame14, fromRGB(130, 230, 70), fromRGB(70, 180, 40))
local uiScale3 = new("UIScale", {}, frame13)
text(frame14, "Money Packs", 48, white, 5, { Size = UDim2.fromScale(1, 1), ZIndex = 102 })
local frame15 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromOffset(350, 84),
	Size = UDim2.fromOffset(220, 34),
	BackgroundColor3 = fromRGB(255, 200, 60),
	BorderSizePixel = 0,
	ZIndex = 110,
}, frame13)
corner(frame15, 8)
stroke(frame15, 3, color, true)
text(frame15, "COMING SOON", 24, white, 3, { Size = UDim2.fromScale(1, 1), ZIndex = 111 })
for i, text2 in ipairs({ "Pouch", "Stack", "Pile", "Vault" }) do
	local frame16 = new("Frame", {
		Position = UDim2.fromOffset(26 + (i - 1) * 166, 132),
		Size = UDim2.fromOffset(150, 224),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 110,
	}, frame13)
	vgrad(frame16, fromRGB(190, 250, 120), fromRGB(80, 190, 50))
	corner(frame16, 10)
	stroke(frame16, 4, color, true)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = assetIds[i],
		Size = UDim2.fromOffset(120, 120),
		Position = UDim2.fromOffset(15, 12),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 111,
	}, frame16)
	text(frame16, text2, 30, white, 3.5, {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, 136),
		ZIndex = 111,
	})
	text(frame16, "R$ ---", 26, white, 3, {
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.fromOffset(0, 178),
		ZIndex = 111,
	})
end
local result4 = UIKit.Close(frame13, {
	px = 52,
	anchor = Vector2.new(0.5, 0.5),
	position = UDim2.fromOffset(660, 36),
	z = 115,
})
result4.hit.Activated:Connect(function()
	UIFeedback.Close()
	tween(uiScale3, 0.12, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.12, function() frame13.Visible = false end)
end)

local cards = {}
local cardsById = {}

local fn2
local function luckOf(p)
	if not p then return 1 end
	local function owns(key: string): boolean
		return set[key] == true or key == SpearCatalog.Economy.StarterSpearId or key == equippedId()
	end
	return SpearCatalog.LuckFor(p, owns)
end
local debounce = false

local function cardButton(card)
	local frame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -13),
		Size = UDim2.new(1, -28, 0, 66),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, card)
	corner(frame, 12)
	local grad = vgrad(frame, top, bot)
	stroke(frame, 4, color, true)
	studTile(frame, 22, 0.82, 14)
	local dress = UIKit.Dress(frame, { r = 12, top = top, z = 14, corner = false })
	local uiScale = new("UIScale", {}, frame)
	local cash = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Cash,
		Size = UDim2.fromOffset(46, 46),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		ZIndex = 16,
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
	}, frame)
	local label = text(frame, "", 46, white, 4.5, {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 16,
		TextScaled = true,
		TextWrapped = false,
	})
	local uiTextSizeConstraint = new("UITextSizeConstraint", { MaxTextSize = 46, MinTextSize = 6 }, label)
	label.TextWrapped = false
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, label)
	local hit = new("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 17,
		AutoButtonColor = false,
	}, frame)
	local v = {
		frame = frame,
		grad = grad,
		label = label,
		cash = cash,
		hit = hit,
		sc = uiScale,
		enabled = true,
		top = top,
		bot = bot,
		dark = false,
	}

	UIFeedback.BindPop(hit, {
		scale = uiScale,
		sound = true,
		click = false,
		darken = function(dark)
			if v.disabled then dark = false end
			v.dark = dark
			grad.Color = UIFeedback.PopColors(v.top, v.bot, dark)
		end,
	})
	hit.MouseEnter:Connect(function()
		if v.disabled then uiScale.Scale = 1 end
	end)
	function v.set(text2, kind: string?, kind2: string?, p, p2)
		v.disabled = p2 == true
		hit.AutoButtonColor = false
		label.TextTransparency = if v.disabled and kind ~= "dark" then 0.25 else 0
		label.Text = text2
		uiTextSizeConstraint.MaxTextSize = math.clamp(math.floor(520 / math.max(1, #text2)), 20, 40)

		if kind == "dark" then
			v.top, v.bot = Color3.fromRGB(40, 40, 50), Color3.fromRGB(14, 14, 18)
		else
			v.top = if kind then result else top
			v.bot = if kind then result2 else bot
		end
		grad.Transparency = NumberSequence.new(if kind == "dark" then 0.3 else 0)
		grad.Color = UIFeedback.PopColors(v.top, v.bot, v.dark)
		dress.setTint(v.top)
		cash.Visible = if kind2 then true else false
		cash.Image = if kind2 == "essence" then Cash elseif kind2 == "lock" then HudAssets.Icons.Padlock else Cash
		label.Position = if kind2 then UDim2.fromOffset(34, 0) else UDim2.new()
		label.Size = if kind2 then UDim2.new(1, -34, 1, 0) else UDim2.fromScale(1, 1)
		v.enabled = p ~= false
	end
	return v
end

local function buildCard(entry)
	local rarity = entry.Rarity
	local rainbow = isRainbow(rarity)
	local plateColor2 = plateColor(rarity)
	local cell = new("Frame", {
		Name = entry.Id,
		LayoutOrder = entry.Order,
		Size = UDim2.fromOffset(330, 458),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, scrollingFrame)
	local card = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, cell)
	local sc = new("UIScale", {}, card)

	if rainbow then
		local frame = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, card)
		rainbowGradient(frame, 35, 0.2)
		local frame16 = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, card)
		new("UIGradient", { Transparency = NumberSequence.new(0.45, 1), Rotation = 90 }, frame16)
	else
		vgrad(card, plateColor2:Lerp(white, 0.55), plateColor2)
	end
	new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.fromScale(1.5, 0.95), BackgroundTransparency = 1,
		Image = "rbxassetid://112127736032554",
		ImageColor3 = white,
		ImageTransparency = 0.25,
		ZIndex = 7,
	}, card)
	studTile(card, 18, 0.8, 7, plateColor2:Lerp(color, 0.5))

	local art = new("ImageLabel", {
		Name = "SpearArt", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(165, 212), Size = UDim2.fromOffset(300, 400), BackgroundTransparency = 1,
		Image = icons[entry.Id] or "", ScaleType = Enum.ScaleType.Fit,
		ZIndex = 9,
	}, card)
	local frame = new("Frame", {
		Name = "TopShade",
		Size = UDim2.new(1, 0, 0, 122),
		BackgroundColor3 = fromRGB(8, 6, 16),
		BorderSizePixel = 0,
		ZIndex = 10,
	}, card)
	corner(frame, 16)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.32),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame)

	local name = text(card, entry.DisplayName, 40, white, 4.5, {
		Position = UDim2.fromOffset(12, 9),
		Size = UDim2.new(1, -24, 0, 44),
		TextScaled = true,
		ZIndex = 12,
	})
	new("UITextSizeConstraint", { MaxTextSize = 40 }, name)
	local rarity2 = text(card, rarity.Name, 26, if rainbow then white else rarity.Color:Lerp(white, 0.3), 3.5, {
		Position = UDim2.fromOffset(8, 51),
		Size = UDim2.new(1, -16, 0, 30),
		ZIndex = 12,
	})
	if byName[rarity.Name] then
		addGlide(rarity2, byName[rarity.Name], cell)
	elseif rainbow then
		rainbowGradient(rarity2, 0)
	end

	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -89),
		Size = UDim2.new(1, -28, 0, 56),
		BackgroundColor3 = fromRGB(26, 26, 32),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, card)
	stroke(bar, 4, color, true)
	local stat = text(bar, "", 36, white, 4, { Size = UDim2.fromScale(1, 1), RichText = true, ZIndex = 14 })
	stat.Text = string.format('<font color="#62ff3c">%s</font> Luck', NumberFormat.Multiplier(entry.Luck))

	local textButton = new("TextButton", {
		Name = "ViewOdds", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 2), Size = UDim2.fromOffset(70, 16), BackgroundTransparency = 1,
		Text = "VIEW ODDS",
		Font = Enum.Font.FredokaOne, TextSize = 13, TextColor3 = Color3.fromRGB(190, 200, 220), TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 15,
	}, bar)
	if workspace.CurrentCamera.ViewportSize.Y < 560 then
		textButton.Text, textButton.AnchorPoint, textButton.Position, textButton.Size = "", Vector2.zero, UDim2.new(), UDim2.fromScale(1, 1)
		local frame16 = new("Frame", {
			AnchorPoint = if entry.Limited then Vector2.new(1, 1) else Vector2.new(1, 0.5),
			Position = if entry.Limited then UDim2.new(1, -8, 1, -9) else UDim2.new(1, -8, 0.5, 0),
			Size = if entry.Limited then UDim2.fromOffset(28, 28) else UDim2.fromOffset(34, 34),
			BackgroundColor3 = fromRGB(70, 140, 255),
			ZIndex = 15,
		}, bar)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame16)
		stroke(frame16, 3, color, true)
		text(frame16, "i", if entry.Limited then 21 else 26, white, 0, { Size = UDim2.fromScale(1, 1), ZIndex = 16 })
	end
	textButton.Activated:Connect(function()
		if fn() then return end
		local purchaseController = script.Parent:FindFirstChild("PurchaseController")
		local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
		if purchaseApi then
			task.spawn(function()
				pcall(function() purchaseApi:Invoke("Odds", "Spear:" .. entry.Id) end)
			end)
		end
	end)

	local btn = cardButton(card)
	local frame16 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20 }, card)
	local edge = stroke(frame16, 5, color, true)
	corner(card, 16)

	for _, guiObject in ipairs(card:GetChildren()) do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Size == UDim2.fromScale(1, 1)
			and not guiObject:FindFirstChildOfClass("UICorner")
		then
			corner(guiObject, 16)
		end
	end
	corner(bar, 10)

	corner(new("Frame", {
		Name = "CardShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.new(1, 2, 1, 0),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, cell), 18)

	corner(new("Frame", {
		Name = "CardShadowSoft",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 13),
		Size = UDim2.new(1, 12, 1, 4),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, cell), 22)

	local frame17 = new("Frame", {
		Name = "TopGloss",
		Size = UDim2.fromScale(1, 0.34),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, card)
	corner(frame17, 16)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) }, frame17)
	local frame18 = new("Frame", {
		Name = "LowShade",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.5),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 8,
	}, card)
	corner(frame18, 16)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.8) }, frame18)
	local frame19 = new("Frame", {
		Name = "InnerRim",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = 19,
	}, card)
	corner(frame19, 13)
	local parent = stroke(frame19, 2, white, true)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.4, 0.8),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, parent)

	local card2 = {
		entry = entry,
		card = card,
		sc = sc,
		btn = btn,
		edge = edge,
		art = art,
		stat = stat,
		bar = bar,
		name = name,
		cell = cell,
		rarity = rarity2,
	}

	local pill = new("Frame", {
		Name = "Pill",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 1, -149),
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = fromRGB(40, 150, 30),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 16,
	}, card)
	corner(pill, 14)
	stroke(pill, 3, color, true)
	new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, pill)
	local pillText = text(pill, "", 20, white, 2.5, {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 17,
	})
	card2.pill = pill
	card2.pillText = pillText
	card2.lock = new("ImageLabel", {
		Name = "Lock",
		BackgroundTransparency = 1,
		Image = HudAssets.Icons.Padlock,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(165, 226),
		Size = UDim2.fromOffset(80, 80),
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		ZIndex = 11,
	}, card)

	btn.hit.Activated:Connect(function()
		if fn() then return end
		if btn.disabled then
			btn.sc.Scale = 1
			return
		end
		UIFeedback.Play("Click")
		if stateOf(entry) == "limited" then
			if SpearCatalog.IsRetired(entry) then
				showToast(
					"This spear is <b>gone for good</b>. Only the hunters who have it will ever have it!",
					fromRGB(255, 220, 120)
				)
			elseif entry.Source == "Hunter Guild" then
				showToast(
					("Earn <b>%s Hunter Tokens</b> from contracts at <b>The Ascendant</b>!"):format(
						NumberFormat.Comma and NumberFormat.Comma(entry.TokenPrice or 0)
							or tostring(entry.TokenPrice or 0)
					),
					fromRGB(255, 220, 120)
				)
			elseif entry.Source == "Daily Rewards" then
				showToast("Claim it on <b>Day 8</b> of the Daily Rewards!", fromRGB(255, 220, 120))
			elseif entry.Source == "VIP" then
				showToast("Comes with the <b>VIP pass</b> in the Robux Shop!", fromRGB(255, 220, 120))
			elseif entry.Source == "Celestial Raid" then
				showToast("Exclusive <b>Celestial Raid</b> reward!", fromRGB(255, 220, 120))
			else
				showToast("Win it on the <b>Lucky Spin</b> - 1% jackpot!", fromRGB(255, 220, 120))
			end
			return
		end
		if not btn.enabled then
			if stateOf(entry) == "poor" then
				PurchaseBanner.Error("Not enough money!")
			end
			return
		end
		card2.doAction()
	end)
	return card2
end

local function passSuffix(): string
	return localPlayer:GetAttribute("Pass_x2Luck") == true and ' <font color="#FFD24A" size="30">x2</font>' or ""
end
local function refreshCard(card)
	local entry = card.entry
	local state = stateOf(entry)
	if entry.Limited then
		local function fn3(key): boolean
			return set[key] == true
		end
		card.stat.Text = string.format(
			'<font color="#62ff3c">%s</font> Luck',
			NumberFormat.Multiplier(SpearCatalog.LuckFor(entry, fn3))
		) .. passSuffix()
		if card.benefit then card.benefit.Update(SpearCatalog.LimitedBenefit(entry, fn3)) end
	else
		card.stat.Text = string.format('<font color="#62ff3c">%s</font> Luck', NumberFormat.Multiplier(entry.Luck))
			.. passSuffix()
	end
	if state == "limited" then
		card.btn.set(
			if SpearCatalog.IsRetired(entry) then "GONE FOR GOOD" elseif entry.Source == "Hunter Guild" then tostring(entry.TokenPrice or 0)
				:reverse()
				:gsub("(%d%d%d)", "%1,")
				:reverse()
				:gsub("^,", "") .. " Tokens" else entry.Source == "Daily Rewards" and "Day 8 Reward" or entry.Source == "Celestial Raid" and "Raid Reward" or entry.Source == "VIP" and "VIP Pass" or entry.Source == "Owner" and "Owner Only" or entry.Id == "Celestial_Spear" and functions.Active() and "Realm I Spin" or "Lucky Spin Only",
			true,
			false,
			true,
			false
		)
	elseif state == "equipped" then
		card.btn.set("EQUIPPED", "dark", false, false, true)
	elseif state == "owned" then
		card.btn.set("Equip", false, false, true)
	elseif state == "buy" then
		card.btn.set(NumberFormat.Money(entry.Price), false, true, true)
	else
		card.btn.set(NumberFormat.Money(entry.Price), true, true, false)
	end
	card.edge.Color = if state == "equipped" then fromRGB(255, 220, 70) else color
end

local function tidyCard(card)
	local entry = card.entry
	local state = stateOf(entry)
	local isSealed = state == "sealed" or state == "realm1"
	card.lock.Visible = isSealed
	card.art.ImageColor3 = if isSealed then fromRGB(146, 142, 166) else white
	if entry.Limited then
		card.pill.Visible = false
		return
	end
	local text2, backgroundColor
	if state == "owned" then
		text2 = "OWNED"
		backgroundColor = fromRGB(70, 74, 92)
	elseif not isSealed or state == "sealed" then
		local ratio = luckOf(entry) / math.max(1e-6, luckOf(SpearCatalog.Get(equippedId())))
		if state ~= "equipped" and ratio > 1.004 then
			if ratio >= 3 then
				text2 = ("%s MORE LUCK"):format(NumberFormat.Multiplier(ratio))
			else
				text2 = ("+%d%% LUCK"):format(math.floor((ratio - 1) * 100 + 0.5))
			end
			backgroundColor = if state == "sealed" then fromRGB(84, 66, 128) else fromRGB(44, 156, 34)
		end
	end
	card.pill.Visible = text2 ~= nil
	if text2 then
		card.pillText.Text = text2
		card.pill.BackgroundColor3 = backgroundColor
	end
end

local function refreshAll()
	local result = SpearCatalog.Get(equippedId())
	textLabel2.Text = if result then NumberFormat.Multiplier(luckOf(result)) .. " Luck" else ""
	textLabel.Text = NumberFormat.Money(money())
	for _, card in ipairs(cards) do
		refreshCard(card)
		tidyCard(card)
	end

	local list = {}
	for _, card in ipairs(cards) do
		if card.entry.Limited then
			table.insert(list, {
				c = card,
				l = luckOf(card.entry),
				t = SpearCatalog.TrainingPowerMult(card.entry.Id),
				o = card.entry.Order,
			})
		end
	end
	table.sort(list, function(a, b): boolean
		if math.abs(a.l - b.l) > 1e-6 then return a.l < b.l end
		if math.abs(a.t - b.t) > 1e-6 then return a.t < b.t end
		return a.o < b.o
	end)
	for layoutOrder, item in ipairs(list) do
		item.c.cell.LayoutOrder = layoutOrder
	end

	if fn2 then fn2() end
end
localPlayer:GetAttributeChangedSignal("Pass_x2Luck"):Connect(function() refreshAll() end)

local function celebrate(key)
	UIFeedback.Play("Purchase")
	local card = cardsById[key]
	if card then
		local frame = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 24,
		}, card.card)
		tween(frame, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.5, function() frame:Destroy() end)
		card.sc.Scale = 1.08
		tween(card.sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

local function invoke(a, b)
	if debounce then return nil end
	debounce = true
	local success, result = pcall(function() return SpearShop:InvokeServer(a, b) end)
	debounce = false
	if not success or type(result) ~= "table" then
		showToast("Shop unavailable, try again", fromRGB(255, 130, 130))
		return nil
	end
	return result
end

local flag = false
scrollingFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then flag = true end
end)
scrollingFrame.InputBegan:Connect(function(input)
	if
		input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.Thumbstick1
	then
		flag = true
	end
end)
local fn3
local function scrollTo(key, flag)
	local card = cardsById[key]
	if not card then return end
	if fn3 then fn3(card) end

	local parent = card.card.Parent
	local value = scrollingFrame.CanvasPosition.X
		+ (parent.AbsolutePosition.X - scrollingFrame.AbsolutePosition.X)
		- (scrollingFrame.AbsoluteWindowSize.X - parent.AbsoluteSize.X) / 2
	local dx = math.max(0, scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.AbsoluteWindowSize.X)
	local x = math.clamp(value, 0, dx)
	if flag then
		scrollingFrame.CanvasPosition = Vector2.new(x, 0)
	else
		tween(scrollingFrame, 0.35, { CanvasPosition = Vector2.new(x, 0) }, Enum.EasingStyle.Quint)
	end
end

local function bestLuckNow(): number
	local function owns(key: string): boolean
		return set[key] == true or key == SpearCatalog.Economy.StarterSpearId or key == equippedId()
	end
	return math.max(SpearCatalog.LuckFor(SpearCatalog.Get(equippedId()), owns), SpearCatalog.BestStandardLuck(owns))
end
local RewardShowcase = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RewardShowcase")
)
local function spearPop(key: string, _: number)
	local result = SpearCatalog.Get(key)
	if not result then return end

	local icon = icons[key]
	if icon and icon ~= "" then
		local rarity = result.Rarity
		RewardShowcase.Show({
			title = "NEW SPEAR!",
			items = {
				{
					icon = icon,
					text = string.upper(result.DisplayName),
					color = rarity and rarity.Color:Lerp(white, 0.2) or nil,
				},
			},
			glow = rarity and rarity.Color or nil,
			sound = false,
			hold = 0.7,
		})
	else
		PurchaseBanner.Success("spear", { name = result.DisplayName })
	end
end

local function doAction(data)
	local state = stateOf(data)
	if state == "equipped" or state == "poor" or state == "limited" then return end
	local bestLuckNow2 = bestLuckNow()
	local result = invoke(state == "owned" and "Equip" or "Buy", data.Id)
	if not result then return end
	if result.ok then
		if state == "buy" then
			set[data.Id] = true
			celebrate(data.Id)
			spearPop(data.Id, bestLuckNow2)
		else
			showToast("Equipped " .. data.DisplayName, fromRGB(150, 255, 120))
		end
	else
		purchaseError(result.reason)
	end
	refreshAll()
end

for _, entry in ipairs(SpearCatalog.List) do
	local card = buildCard(entry)
	function card.doAction()
		doAction(entry)
	end
	table.insert(cards, card)
	cardsById[entry.Id] = card
	WindowDoor.Breathe()
end

local list3 = {}
for _, limited in ipairs(SpearCatalog.LimitedList or {}) do
	local card = buildCard(limited)
	function card.doAction()
		doAction(limited)
	end
	table.insert(cards, card)
	cardsById[limited.Id] = card
	WindowDoor.Breathe()
	if card.cell then
		local function vis()
			local ownedSpears = localPlayer:FindFirstChild("OwnedSpears")
			card.ownedOk = ownedSpears ~= nil and ownedSpears:FindFirstChild(limited.Id) ~= nil
				or equippedId() == limited.Id
			card.cell.Visible = card.ownedOk and card.tabShowing == true
		end
		vis()
		card.vis = vis
		task.spawn(function()
			local ownedSpears = localPlayer:WaitForChild("OwnedSpears", math.huge)
			ownedSpears.ChildAdded:Connect(vis)
			ownedSpears.ChildRemoved:Connect(vis)
			vis()
		end)
	end
	card.benefit = LimitedCard.Build(card, limited, card.rarity)

	local g = new("UIGradient", {
		Color = ColorSequence.new(fromRGB(255, 214, 90), fromRGB(255, 250, 225)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	local frame16 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 21 }, card.card)
	corner(frame16, 16)
	local parent = stroke(frame16, 5, white, true)
	g.Parent = parent
	parent.Transparency = 1
	table.insert(list3, { g = g, s = parent, cell = card.cell })

	card.newBadge = AttentionBadge.Attach(card.cell, { size = 46, position = UDim2.new(1, -24, 0.31, 0), z = 40 })
end
local function newSet()
	local set = {}
	local newSpears = localPlayer:GetAttribute("NewSpears")
	if type(newSpears) == "string" then
		for match in newSpears:gmatch("[^,]+") do
			set[match] = true
		end
	end
	return set
end

local tab = "Standard"
local fn4

local dict = {
	Standard = { fromRGB(96, 176, 255), fromRGB(34, 104, 220) },
	Limited = { fromRGB(255, 216, 96), fromRGB(228, 142, 18) },
	Corrupted = { fromRGB(200, 140, 255), fromRGB(110, 50, 210) },
}
local images = { Standard = HudAssets.Icons.Spear, Limited = HudAssets.Icons.Trophy, Corrupted = Cash }
local texts = { "Standard", "Limited" }

local xOffset = math.floor((1140 - 10 * (#texts - 1)) / #texts)
local frame16 = new("Frame", {
	Name = "TabBar",
	Position = UDim2.fromOffset(20, 98),
	Size = UDim2.fromOffset(1140, 68),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, canvasGroup)
local frame17 = new("Frame", {
	Name = "TabLine",
	Position = UDim2.fromOffset(0, 166),
	Size = UDim2.fromOffset(1180, 12),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 7,
}, canvasGroup)
local frame18 = new("Frame", {
	Position = UDim2.fromOffset(0, 3),
	Size = UDim2.new(1, 0, 0, 6),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 8,
}, frame17)
local dict2 = {}
local frames = {}
for i, text2 in ipairs(texts) do
	local frame19 = new("Frame", {
		Name = text2 .. "Tab",
		Position = UDim2.fromOffset((i - 1) * (xOffset + 10), 0),
		Size = UDim2.fromOffset(xOffset, 68),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 6,
	}, frame16)
	frames[text2] = frame19
	local face = new("Frame", {
		Name = "Face",
		Position = UDim2.fromOffset(4, 14),
		Size = UDim2.new(1, -8, 1, 24),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, frame19)
	corner(face, 16)
	stroke(face, 4, color, true)
	local grad = vgrad(face, white, white)
	studTile(face, 22, 0.86, 6)
	local gloss = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(5, 4),
		Size = UDim2.new(1, -10, 0, 26),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, face)
	corner(gloss, 12)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 1) }, gloss)
	local frame20 = new("Frame", {
		Name = "Row",
		Position = UDim2.fromOffset(0, 5),
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, face)
	local scale = new("UIScale", {}, frame20)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame20)
	local icon = new("ImageLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Image = images[text2],
		Size = UDim2.fromOffset(46, 46),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 9,
	}, frame20)
	local label = text(frame20, string.upper(text2), 34, white, 4, {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 50),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 9,
	})
	local frame21 = new("Frame", {
		LayoutOrder = 3,
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = fromRGB(16, 12, 24),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, frame20)
	corner(frame21, 16)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, frame21)
	local num = text(frame21, "", 25, white, 3, {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 10,
	})
	dict2[text2] = {
		face = face,
		grad = grad,
		gloss = gloss,
		icon = icon,
		label = label,
		num = num,
		line = label:FindFirstChildOfClass("UIStroke"),
	}
	local textButton = new("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 11,
	}, frame19)
	UIFeedback.BindPop(textButton, { scale = scale, sound = true, click = false })
	textButton.Activated:Connect(function()
		if tab == text2 then return end
		UIFeedback.Play("Click")
		fn4(text2)
	end)
end
local function look(kind: string, tab: boolean?)
	frame18.BackgroundColor3 = dict[kind][1]
	for k, v in pairs(dict2) do
		local visible = k == kind
		local entry, entry2 = dict[k][1], dict[k][2]
		local result = fromRGB(26, 22, 36)
		v.grad.Color = if visible
			then ColorSequence.new(entry, entry2)
			else ColorSequence.new(entry2:Lerp(result, 0.55), entry2:Lerp(result, 0.78))
		v.gloss.Visible = visible
		local udim = UDim2.fromOffset(4, if visible then 4 else 14)
		if tab then
			v.face.Position = udim
		else
			tween(v.face, 0.16, { Position = udim }, Enum.EasingStyle.Back)
		end

		local v3 = if visible then 0 else 0.35
		local label, num, icon = v.label, v.num, v.icon
		label.TextTransparency = v3
		num.TextTransparency = v3
		icon.ImageTransparency = v3
		if v.line then v.line.Transparency = if visible then 0 else 0.3 end
	end
end
local _uiListLayout = scrollingFrame:FindFirstChildOfClass("UIListLayout")
local uiPadding = scrollingFrame:FindFirstChildOfClass("UIPadding")
local function tabOf(p)
	return p.entry.Limited and "Limited" or "Standard"
end
local textLabel4 = text(
	canvasGroup,
	LimitedCard.NOTE,
	if workspace.CurrentCamera.ViewportSize.Y < 560 then 27 else 21,
	fromRGB(236, 228, 208),
	2.6,
	{
		Name = "LimitedNote",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(590, scrollingFrame.Position.Y.Offset + 6),
		Size = UDim2.fromOffset(620, 24),
		ZIndex = 9,
		Visible = false,
	}
)
local textLabel5 = text(
	canvasGroup,
	"No Limited spears yet. Look at the Hunter Guild, the Daily Rewards and the Lucky Spin!",
	28,
	fromRGB(232, 226, 244),
	3.4,
	{
		Name = "LimitedNone", AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(590, scrollingFrame.Position.Y.Offset + 220), Size = UDim2.fromOffset(760, 90),
		TextWrapped = true,
		ZIndex = 9,
		Visible = false,
	}
)
fn2 = function()
	local counts = {}
	local counts2 = {}
	for _, card in ipairs(cards) do
		if card.ownedOk ~= false then
			local key = tabOf(card)
			counts2[key] = (counts2[key] or 0) + 1
			local state = stateOf(card.entry)
			if state == "owned" or state == "equipped" then counts[key] = (counts[key] or 0) + 1 end
		end
	end
	for k, v in pairs(dict2) do
		v.num.Text =
			if k == "Limited" then tostring(counts[k] or 0) else ("%d / %d"):format(counts[k] or 0, counts2[k] or 0)
	end
end
local count2 = 0
function fn4(kind: string, tab2: boolean?)
	if kind ~= "Standard" and kind ~= "Limited" then return end
	local flag = kind ~= tab
	tab = kind
	local count = 0
	for _, card in ipairs(cards) do
		card.tabShowing = tabOf(card) == kind
		local ownedOk = card.tabShowing and card.ownedOk ~= false
		card.cell.Visible = ownedOk
		if ownedOk then count += 1 end
	end

	local sum = count * 330 + math.max(0, count - 1) * 16
	if uiPadding then
		uiPadding.PaddingLeft = UDim.new(0, math.max(20, math.floor((1180 - sum) / 2)))
	end
	textLabel4.Visible = kind == "Limited" and count > 0
	textLabel5.Visible = kind == "Limited" and count == 0

	look(kind, tab2)
	if flag and not tab2 then
		count2 += 1
		scrollingFrame.CanvasPosition = Vector2.new(0, 0)
		local count3 = 0
		for _, card in ipairs(cards) do
			if card.cell.Visible then
				count3 += 1
				if count3 <= 5 then
					card.sc.Scale = 0.92
					task.delay(
						(count3 - 1) * 0.02,
						function()
							tween(card.sc, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
						end
					)
				else
					card.sc.Scale = 1
				end
			end
		end
	end
end
fn3 = function(card)
	local result = tabOf(card)
	if result ~= tab then fn4(result, true) end
end
fn4("Standard", true)
task.spawn(function()
	local counts = {}
	local counts2 = {}
	while true do
		task.wait(1)
		if gui.Enabled then
			for _, card in ipairs(cards) do
				local cell = card.cell
				local spearArt = cell:FindFirstChild("SpearArt", true)
				local dx = cell.AbsolutePosition.X - scrollingFrame.AbsolutePosition.X
				if
					spearArt
					and spearArt.Image ~= ""
					and cell.Visible
					and dx > -0.9 * cell.AbsoluteSize.X
					and dx < scrollingFrame.AbsoluteSize.X - 0.1 * cell.AbsoluteSize.X
				then
					if spearArt.IsLoaded then
						counts[card] = nil
					else
						counts[card] = (counts[card] or 0) + 1
						if counts[card] >= 3 then
							counts[card], counts2[card] = nil, (counts2[card] or 0) + 1
							local icon = icons[card.entry.Id] or ""
							spearArt.Image = ""
							task.wait()
							if counts2[card] % 3 == 0 then
								spearArt.Image = ("rbxthumb://type=Asset&id=%s&w=420&h=420"):format(
									icon:match("%d+") or "0"
								)
							else
								spearArt.Image = icon
							end
						end
					end
				end
			end
		end
	end
end)
SpearCatalog.OnGuildSwap(function()
	for _, card in ipairs(cards) do
		if card.vis then card.vis() end
	end
	fn4(tab, true)
	pcall(refreshAll)
end)

local result5 = AttentionBadge.Attach(frames.Limited, { size = 38, position = UDim2.new(1, -30, 0, 34), z = 30 })
local function syncNew()
	local set = newSet()
	local hasKey = next(set) ~= nil
	result5.Set(hasKey)
	for _, card in ipairs(cards) do
		if card.newBadge then card.newBadge.Set(set[card.entry.Id] == true) end
	end
end
localPlayer:GetAttributeChangedSignal("NewSpears"):Connect(syncNew)
syncNew()
local count3 = 0
local function maybeSeen()
	count3 += 1
	local thisCount = count3
	if tab ~= "Limited" or not gui.Enabled then return end
	task.delay(1.6, function()
		if thisCount ~= count3 or tab ~= "Limited" or not gui.Enabled then return end
		for k in pairs(newSet()) do
			task.spawn(function() pcall(function() SpearShop:InvokeServer("Seen", k) end) end)
		end
	end)
end
local fn5 = fn4
fn4 = function(p: string, flag: boolean?)
	fn5(p, flag)
	maybeSeen()
end
gui:GetPropertyChangedSignal("Enabled"):Connect(maybeSeen)
localPlayer:GetAttributeChangedSignal("NewSpears"):Connect(maybeSeen)

local function buyBest()
	local bestLuckNow2 = bestLuckNow()
	local result = invoke("BuyBest")
	if not result then return end
	if result.ok and result.equipped then
		set[result.equipped] = true
		celebrate(result.equipped)
		scrollTo(result.equipped)
		spearPop(result.equipped, bestLuckNow2)
	elseif result.need then
		PurchaseBanner.Error("Not enough money!")
	else
		PurchaseBanner.Error(if result.reason then tostring(result.reason) else "No better spear to buy!")
	end
	refreshAll()
end
flatButton3.hit.Activated:Connect(buyBest)

local function openPacks()
	UIFeedback.Open()
	frame13.Visible = true
	uiScale3.Scale = 0.7
	tween(uiScale3, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end

local fn6
local fn7
flatButton4.hit.Activated:Connect(function()
	local robuxShopController = script.Parent:FindFirstChild("RobuxShopController")
	local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")
	if robuxShopApi then
		if fn7 then fn7() end
		if fn6 then fn6() end
		task.spawn(function()
			robuxShopApi:Invoke("Open")
			task.wait(0.32)
			robuxShopApi:Invoke("Jump", "Cash")
		end)
	else
		showToast("Shop is loading...", fromRGB(255, 230, 150))
	end
end)

local open = false
local flag2 = false
local function fitFor(x, y): number
	return math.clamp(math.min(x * 0.96 / 1180, y * 0.94 / 772), 0.3, 1.25)
end

local function updateFit()
	local absoluteSize = gui.AbsoluteSize
	if absoluteSize.X < 10 then return end

	local y = math.max(160, absoluteSize.Y - 0 - 16)

	local clamped = math.clamp((760 - y) / 760 * 0.4 + 0.86, 0.86, 1)

	local v = if y < 520 and not UIKit.OnPhone() then 0.9 else 1
	clamped = math.min(clamped, v)
	clamped = math.min(clamped, MenuMotion.DesktopFrac(y, 0.7))
	local clamped2 = math.max(0.4, math.min(y * clamped / 580, absoluteSize.X * 0.94 / 902))
	local scale = math.clamp(
		math.min(clamped2 * 580 / 764, absoluteSize.X * 0.96 / 1180, y * 0.98 * v / 772),
		0.25,
		1.25
	)
	uiScale.Scale = scale
	local parent = uiScale.Parent
	parent.Position = UDim2.new(0.5, 0, 0, math.max(y, parent.Size.Y.Offset * scale) / 2 + 8)
end
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(function()
	updateFit()
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateFit)
updateFit()

local renderSteppedConnection2
local function startFx()
	if renderSteppedConnection2 then return end
	local startTime = os.clock()
	local elapsed = 0
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function(dt)
		if not open then
			renderSteppedConnection2:Disconnect()
			renderSteppedConnection2 = nil
			return
		end
		elapsed += dt
		if elapsed < 1 / 30 then return end
		elapsed = 0
		local elapsed2 = os.clock() - startTime
		stepGlides(elapsed2)
		for _, item in ipairs(list3) do
			local v = elapsed2 % 4 / 1.6
			item.s.Transparency = if v < 1 then 0 else 1
			item.g.Rotation = v * 360
		end
	end)
end
local v3
local function openShop()
	if open then return end
	open = true
	MenuMotion.Opened("SpearShop")
	startFx()
	UIFeedback.Open()
	PlayerGui:SetAttribute("SpearShopOpen", true)
	gui.Enabled = true
	updateFit()
	frame13.Visible = false
	refreshAll()

	uiScale2.Scale = 1
	task.defer(function()
		scrollTo(v3 or equippedId(), true)

		flag = false
		task.delay(0.3, function()
			if open and not flag then
				scrollTo(v3 or equippedId(), false)
			end
		end)
		if open then MenuMotion.PlayOpen(uiScale2) end
	end)
	UIFeedback.Focus(true)
	UIFeedback.PopText(gui, 0.34)
	for i, card in ipairs(cards) do
		card.sc.Scale = 0.9
		task.delay(0.02 * i, function()
			tween(card.sc, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
end

local function highlightCard(key: string)
	local card = cardsById[key]
	if not card then return end
	local recommendHighlight = card.card:FindFirstChild("RecommendHighlight")
	if recommendHighlight then recommendHighlight:Destroy() end
	local frame = new("Frame", {
		Name = "RecommendHighlight",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 21,
	}, card.card)
	corner(frame, 16)
	local uiStroke = new("UIStroke", {
		Thickness = 6,
		Color = fromRGB(176, 255, 110),
		Transparency = 0.1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame)
	TweenService:Create(uiStroke, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), {
		Thickness = 10,
		Transparency = 0.45,
	}):Play()
	card.sc.Scale = 1.06
	tween(card.sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(2.4, function()
		if frame.Parent then
			tween(uiStroke, 0.3, { Transparency = 1 })
			task.delay(0.32, function() frame:Destroy() end)
		end
	end)
end

local activated = false
local function equipBest()
	if activated then return end
	activated = true
	local foundEntry
	local lastLuck = -1
	local lastTrainingPowerMult = -1
	local id = equippedId()
	for _, card in ipairs(cards) do
		local entry = card.entry
		if set[entry.Id] or entry.Id == id or entry.Id == SpearCatalog.Economy.StarterSpearId then
			local luck = luckOf(entry)
			local trainingPowerMult = SpearCatalog.TrainingPowerMult(entry.Id)
			if
				luck > lastLuck + 1e-6
				or math.abs(luck - lastLuck) <= 1e-6
					and (
						trainingPowerMult > lastTrainingPowerMult + 1e-6
						or math.abs(trainingPowerMult - lastTrainingPowerMult) <= 1e-6 and entry.Id == id
					)
			then
				foundEntry = entry
				lastLuck = luck
				lastTrainingPowerMult = trainingPowerMult
			end
		end
	end
	if foundEntry then
		local ok, flag = true, foundEntry.Id == id
		if not flag then
			local result = invoke("Equip", foundEntry.Id)
			ok = result ~= nil and result.ok == true
			if result and not result.ok then purchaseError(result.reason) end
		end
		if ok then
			UIFeedback.Play("Click")
			if fn3 then fn3(cardsById[foundEntry.Id]) end
			refreshAll()
			task.wait()
			task.wait()
			scrollTo(foundEntry.Id, false)
			highlightCard(foundEntry.Id)
			showToast(
				if flag then ("<b>%s</b> is already your best spear!"):format(foundEntry.DisplayName) else ("Equipped <b>%s</b>, your best spear!"):format(foundEntry.DisplayName),
				fromRGB(150, 255, 120)
			)
		end
	end
	activated = false
end
flatButton2.hit.Activated:Connect(equipBest)

local function openAt(p: string)
	if localPlayer:GetAttribute("IsThrowing") == true then return end
	if open then
		scrollTo(p, false)
	else
		v3 = p
		openShop()
	end
	task.delay(0.42, function()
		if open then highlightCard(p) end
	end)
end

local flag3 = false
local function closeShop()
	flag3 = false
	v3 = nil
	if not open then return end
	open = false
	MenuMotion.Closed("SpearShop")
	UIFeedback.Close("ShopClose")
	UIFeedback.Focus(false)
	PlayerGui:SetAttribute("SpearShopOpen", false)
	MenuMotion.PlayClose(uiScale2, nil, function()
		if not open then gui.Enabled = false end
	end)
end
MenuMotion.Register("SpearShop", {
	gui = gui,
	close = function()
		flag2 = true
		closeShop()
	end,
})
hit.Activated:Connect(function()
	flag2 = true
	closeShop()
end)
fn6 = closeShop
fn7 = function() flag2 = true end

local function zonePart(): Instance?
	local spearShop = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SpearShop")
	local shopZone = spearShop and spearShop:FindFirstChild("ShopZone", true)
	return if shopZone and shopZone:IsA("BasePart") then shopZone else nil
end
local endTime = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now < endTime then return end
	endTime = now + 0.1
	local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local flag = false
	local instance = zonePart()
	if humanoidRootPart and instance then
		local localPoint = instance.CFrame:PointToObjectSpace(humanoidRootPart.Position)
		local halfSize = instance.Size / 2
		if instance:GetAttribute("Round") == true then
			flag = localPoint.Y >= -halfSize.Y
				and localPoint.Y <= halfSize.Y + 6
				and Vector2.new(localPoint.X, localPoint.Z).Magnitude <= halfSize.X
		else
			flag = math.abs(localPoint.X) <= halfSize.X
				and localPoint.Y >= -halfSize.Y
				and localPoint.Y <= halfSize.Y + 6
				and math.abs(localPoint.Z) <= halfSize.Z
		end
	end
	if flag and not flag2 and localPlayer:GetAttribute("IsThrowing") ~= true then
		openShop()
	elseif not flag then
		flag2 = false
		if not flag3 then closeShop() end
	end
end)
localPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if localPlayer:GetAttribute("IsThrowing") == true then closeShop() end
end)

local function syncOwned()
	table.clear(set)
	local ownedSpears = localPlayer:FindFirstChild("OwnedSpears")
	if ownedSpears then
		for _, child in ipairs(ownedSpears:GetChildren()) do
			set[child.Name] = true
		end
	end
	if open then refreshAll() end
end
task.spawn(function()
	local ownedSpears = localPlayer:WaitForChild("OwnedSpears", math.huge)
	ownedSpears.ChildAdded:Connect(syncOwned)
	ownedSpears.ChildRemoved:Connect(syncOwned)
	syncOwned()
end)
for _, attributeName in ipairs({ "Money", "EquippedSpearId" }) do
	localPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		if open then refreshAll() end
	end)
end

new("BindableFunction", { Name = "SpearShopApi" }, script).OnInvoke = function(kind: string, vector)
	if kind == "Toggle" then
		if open then
			flag2 = true
			closeShop()
		elseif localPlayer:GetAttribute("IsThrowing") ~= true then
			openShop()
			flag3 = true
		end
		return open
	elseif kind == "Open" then
		openShop()
		flag3 = true
	elseif kind == "Close" then
		closeShop()
	elseif kind == "Scroll" then
		scrollTo(vector, true)
	elseif kind == "OpenAt" then
		openAt(vector)
		flag3 = true
	elseif kind == "Action" then
		local data = SpearCatalog.Get(vector)
		if data then doAction(data) end
	elseif kind == "BuyBest" then
		buyBest()
	elseif kind == "EquipBest" then
		equipBest()
	elseif kind == "Packs" then
		openPacks()
	elseif kind == "Tab" then
		fn4(vector)
		return tab
	elseif kind == "Locate" then
		local card = cardsById[vector]
		if not card then return nil end
		if vector ~= nil and open then scrollTo(vector, false) end
		return { card = card.card, button = card.btn and (card.btn.frame or card.btn.hit) or nil }
	elseif kind == "Fit" then
		if vector then
			uiScale.Scale = fitFor(vector.X, vector.Y)
		else
			updateFit()
		end
		return uiScale.Scale
	elseif kind == "State" then
		local missingArt = 0
		for _, card in ipairs(cards) do
			if card.art.Image == "" then missingArt += 1 end
		end
		local shown = {}
		for _, card in ipairs(cards) do
			if card.cell.Visible then table.insert(shown, card.entry.Id) end
		end
		return { cards = #cards, missingArt = missingArt, open = open, fit = uiScale.Scale, tab = tab, shown = shown }
	end
	return true
end

local UpgradeNotice = require(Shared:WaitForChild("UpgradeNotice"))
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local statColor = fromRGB(98, 255, 60)
local idSet = {}
local v4

local function owns(id: string): boolean
	return set[id] == true or id == SpearCatalog.Economy.StarterSpearId or id == equippedId()
end
local function currentLuck(): number
	return math.max(SpearCatalog.LuckFor(SpearCatalog.Get(equippedId()), owns), SpearCatalog.BestStandardLuck(owns))
end

local function candidates()
	local currentLuck2 = currentLuck()
	local result = {}
	for _, item in ipairs(SpearCatalog.List) do
		if
			not item.Limited
			and not item.Robux
			and not item.RobuxOnly
			and type(item.Price) == "number"
			and item.Price > 0
			and not owns(item.Id)
			and money() >= item.Price
			and (item.Luck or 0) > currentLuck2 + 1e-6
		then
			table.insert(result, item)
		end
	end
	table.sort(result, function(a, b) return a.Luck > b.Luck end)
	return result
end
local function recommended()
	return candidates()[1]
end

local function queueNotice(data)
	local currentLuck2 = currentLuck()
	NotificationQueue.Push({
		key = "spear:" .. data.Id,

		isValid = function(): boolean
			local recommended2 = recommended()
			return recommended2 ~= nil and recommended2.Id == data.Id and localPlayer:GetAttribute("IsTraining") ~= true
		end,
		show = function(onDone)
			return UpgradeNotice.Show({
				text = "Buy " .. data.DisplayName .. "!",
				stat = ("%s → %s Luck"):format(
					NumberFormat.Multiplier(math.max(currentLuck2, currentLuck())),
					NumberFormat.Multiplier(data.Luck)
				),
				statColor = statColor,
				picture = function(parent)
					new("ImageLabel", {
						Name = "Spear", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96),
						BackgroundTransparency = 1,
						Image = icons[data.Id] or "", ScaleType = Enum.ScaleType.Fit,
						ZIndex = 4,
					}, parent)
				end,
				duration = 5,
				onDone = onDone,
				onAction = function()
					openAt(data.Id)
					flag3 = true
				end,
			})
		end,
	})
end

local function check()
	if localPlayer:GetAttribute("DataLoaded") ~= true then return end
	v4 = v4 or os.clock()
	local result = candidates()
	if #result == 0 then return end
	local flag = os.clock() - v4 < 4
	local item = result[1]
	local flag4 = not flag and not idSet[item.Id]

	for _, item2 in ipairs(result) do
		idSet[item2.Id] = true
	end
	if flag4 then queueNotice(item) end
end
localPlayer:GetAttributeChangedSignal("Money"):Connect(check)
localPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(check)
localPlayer:GetAttributeChangedSignal("EquippedSpearId"):Connect(check)
task.spawn(function()
	local ownedSpears = localPlayer:WaitForChild("OwnedSpears", math.huge)
	ownedSpears.ChildAdded:Connect(function() task.defer(check) end)
end)
check()

if game:GetService("RunService"):IsStudio() then
	local count4 = 0
	localPlayer:GetAttributeChangedSignal("DebugSpearNotice"):Connect(function()
		local debugSpearNotice = localPlayer:GetAttribute("DebugSpearNotice")
		if type(debugSpearNotice) ~= "string" or debugSpearNotice == "" then return end
		localPlayer:SetAttribute("DebugSpearNotice", nil)
		local v = if debugSpearNotice == "best" then recommended() else SpearCatalog.Get(debugSpearNotice)
		if not v then return end
		count4 += 1
		local currentLuck2 = currentLuck()
		NotificationQueue.Push({
			key = "spearpreview:" .. count4,
			isValid = function(): boolean return true end,
			show = function(onDone)
				return UpgradeNotice.Show({
					text = "Buy " .. v.DisplayName .. "!",
					stat = ("%s → %s Luck"):format(
						NumberFormat.Multiplier(currentLuck2),
						NumberFormat.Multiplier(v.Luck)
					),
					statColor = statColor,
					picture = function(parent)
						new("ImageLabel", {
							Name = "Spear", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96),
							BackgroundTransparency = 1,
							Image = icons[v.Id] or "", ScaleType = Enum.ScaleType.Fit,
							ZIndex = 4,
						}, parent)
					end,
					duration = 5,
					onDone = onDone, onAction = function()
						openAt(v.Id)
						flag3 = true
					end,
				})
			end,
		})
	end)
end