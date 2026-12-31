local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local DailyRewardConfig = require(Shared:WaitForChild("DailyRewardConfig"))
local SpearCatalog = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SpearCatalog"))
local LimitedBenefitView = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LimitedBenefitView")
)
local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local AttentionBadge = require(Shared:WaitForChild("AttentionBadge"))
local DailyReward = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DailyReward")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local new = UIKit.new
local INK = UIKit.INK
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(255, 214, 70)
local color2 = Color3.fromRGB(255, 244, 180)
local color3 = Color3.fromRGB(196, 118, 14)
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

local v = {
	Cash = ShopFxAssets.Cash3, CashBig = ShopFxAssets.Cash4, Void = "rbxassetid://117669271733962", Egg = HudAssets.Icons.Paw,
	Spear = HudAssets.Icons.Spear, Gift = ShopFxAssets.Gift, Rays = ShopFxAssets.Rays, Glow = ShopFxAssets.Glow, Sparkle = ShopFxAssets.Sparkle,
	Lock = HudAssets.Icons.Padlock, Halo = ShopFxAssets.CardGlow,
	PotionPower = "rbxassetid://91888380548629",
	PotionLuck = "rbxassetid://129999605379344",
	PotionMoney = "rbxassetid://125841856699565",
	Bundle = "rbxassetid://138139972239655",
	Star4 = "rbxassetid://124016390931885",
	Ring = "rbxassetid://101447873396964",
	Bolt = "rbxassetid://74257912527504",
	GlowSoft = "rbxassetid://112127736032554",
	Twins = "rbxassetid://138499031018058",
}

local rect = Rect.new(48, 48, 144, 144)

local v2 = {
	Money = {
		top = rgb(78, 222, 124),
		mid = rgb(22, 150, 84),
		bot = rgb(8, 72, 48),
		accent = rgb(255, 222, 110),
		glow = rgb(170, 255, 170),
		edge = rgb(6, 44, 30),
	},
	Power = {
		top = rgb(255, 204, 84),
		mid = rgb(242, 124, 22),
		bot = rgb(132, 46, 8),
		accent = rgb(255, 242, 170),
		glow = rgb(255, 196, 90),
		edge = rgb(70, 24, 6),
	},
	Luck = {
		top = rgb(132, 255, 178),
		mid = rgb(30, 204, 112),
		bot = rgb(6, 98, 62),
		accent = rgb(220, 255, 206),
		glow = rgb(170, 255, 196),
		edge = rgb(4, 50, 32),
	},
	Void = {
		top = rgb(134, 78, 230),
		mid = rgb(62, 24, 134),
		bot = rgb(16, 6, 36),
		accent = rgb(214, 170, 255),
		glow = rgb(172, 104, 255),
		edge = rgb(10, 4, 24),
	},
	Creature = {
		top = rgb(236, 92, 206),
		mid = rgb(134, 32, 164),
		bot = rgb(42, 10, 74),
		accent = rgb(255, 216, 128),
		glow = rgb(255, 130, 232),
		edge = rgb(26, 6, 44),
	},
	Bundle = {
		top = rgb(96, 226, 255),
		mid = rgb(30, 140, 214),
		bot = rgb(10, 52, 112),
		accent = rgb(255, 228, 130),
		glow = rgb(170, 240, 255),
		edge = rgb(6, 26, 62),
	},
	Hero = {
		top = rgb(40, 32, 108),
		mid = rgb(20, 16, 62),
		bot = rgb(8, 6, 28),
		accent = color,
		glow = rgb(255, 226, 150),
		edge = rgb(6, 4, 18),
	},
}
local function themeOf(day: number)
	local result = DailyRewardConfig.Get(day)
	if not result then return v2.Money end
	if result.Featured then return v2.Hero end
	if result.Theme == "Bundle" then return v2.Bundle end
	local kind = result.Items[1].Kind
	if kind == "Money" then
		return v2.Money
	elseif kind == "Boost" then
		local boost = result.Items[1].Boost
		return if boost == "Luck" then v2.Luck elseif boost == "Money" then v2.Money else v2.Power
	elseif kind == "VoidCharge" then
		return v2.Void
	elseif kind == "Creature" then
		return v2.Creature
	end
	return v2.Money
end

local function abbr(p: number)
	local success, result = pcall(NumberFormat.Abbreviate, p)
	return if success and type(result) == "string" then result else tostring(math.floor(p))
end
local function tw(instance, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function corner(p, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function round(p)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, p)
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function grad(p, color: Color3, color4: Color3, color5: Color3?, rotation: number?)
	local colorSequence
	if color5 then
		colorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color4),
			ColorSequenceKeypoint.new(1, color5),
		})
	else
		colorSequence = ColorSequence.new(color, color4)
	end
	return new("UIGradient", { Rotation = rotation or 90, Color = colorSequence }, p)
end
local function fade(p, p2: number, duration: number, rotation: number?)
	return new("UIGradient", { Rotation = rotation or 90, Transparency = NumberSequence.new(p2, duration) }, p)
end
local function img(p, image: string, items)
	local object = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = image,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, p)
	for k, item in pairs(items) do
		object[k] = item
	end
	return object
end

local lastClamped = 1
local guiObjects = {}
local function label(p, p2: string, p3: number, p4, thickness: number?)
	local label2, v = UIKit.Label(p, p2, p3, p4)
	v.Thickness = thickness or math.max(1.6, p3 / 13)
	if p3 <= 24 then table.insert(guiObjects, { label2, p3 }) end
	return label2
end

local TextService = game:GetService("TextService")
local function fitText(state, x: number, textSize: number, p: number)
	state.TextSize = textSize
	while
		p < state.TextSize
		and x < TextService:GetTextSize(state.Text, state.TextSize, state.Font, Vector2.new(4000, 400)).X
	do
		state.TextSize -= 1
	end
end
local function hms(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return ("%02d:%02d:%02d"):format(seconds // 3600, seconds % 3600 // 60, seconds % 60)
end

local TotalDays = DailyRewardConfig.TotalDays
local dict = {}
local function serverNow(): number
	return Workspace:GetServerTimeNow() + (tonumber(LocalPlayer:GetAttribute("DailyClockOffset")) or 0)
end
local function claimed(): number
	return math.clamp(
		tonumber(LocalPlayer:GetAttribute("DailyClaimed")) or 0,
		0,
		DailyRewardConfig.MaxClaimDays or TotalDays
	)
end
local function nextAt(): number
	return tonumber(LocalPlayer:GetAttribute("DailyNextAt")) or 0
end
local function finished(): boolean
	return claimed() >= DailyRewardConfig.LastDay()
end
local function timeLeft(): number
	return math.max(0, nextAt() - serverNow())
end
local function claimableNow()
	if
		LocalPlayer:GetAttribute("DataLoaded") ~= true
		or LocalPlayer:GetAttribute("DailyClaimed") == nil
		or finished()
	then
		return false
	end
	return DailyRewardConfig.IsReady(claimed() + 1) and timeLeft() <= 0
end
local function estimateMoney(key: number)
	if dict[key] then return dict[key] end
	local result = DailyRewardConfig.Get(key)
	local sum = 0
	if result then
		for _, item in ipairs(result.Items) do
			if item.Kind == "Money" then
				sum += DailyRewardConfig.MoneyFor(
					item.Minutes or 0,
					tonumber(LocalPlayer:GetAttribute("MoneyPerSecond")) or 0,
					tonumber(LocalPlayer:GetAttribute("Level")) or 1
				)
			end
		end
	end
	return sum
end

local list = {}
local function anim(fn)
	table.insert(list, fn)
end

local function sp(xScale: number, yScale: number, p: number, p2: number, p3: number, p4: number): UDim2
	return UDim2.fromScale(xScale + p / p3, yScale + p2 / p4)
end

local gui = new("ScreenGui", {
	Name = "DailyRewardsGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local instance = new("TextButton", {
	Name = "Swallow",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
}, gui)
instance:SetAttribute("NoUIFeedback", true)
local instance2 = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(1200, 770),
	BackgroundTransparency = 1,
}, gui)
local object = new("UIScale", { Name = "Fit" }, instance2)
local guiObject = new(
	"CanvasGroup",
	{
		Name = "Root",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 128, 1, 128),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
	},
	instance2
)
local instance3 = new("UIScale", { Name = "Pop" }, guiObject)
local object2 = new("Frame", {
	Name = "Inner",
	Position = UDim2.fromOffset(64, 64),
	Size = UDim2.new(1, -128, 1, -128),
	BackgroundTransparency = 1,
}, guiObject)
img(object2, v.Halo, {
	Name = "Aura", ScaleType = Enum.ScaleType.Slice, SliceCenter = rect, SliceScale = 0.9, Position = UDim2.new(0.5, 0, 0, 398),
	Size = UDim2.fromOffset(1270, 814), ImageColor3 = rgb(140, 96, 255),
	ImageTransparency = 0.6,
	ZIndex = 0,
})

local guiObject2 = new("Frame", {
	Name = "Window",
	Position = UDim2.fromOffset(0, 26),
	Size = UDim2.fromOffset(1200, 744),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 1,
}, object2)
corner(guiObject2, 26)
grad(guiObject2, rgb(42, 46, 112), rgb(32, 26, 90), rgb(20, 14, 56))
corner(UIKit.studs(guiObject2, 28, 0.94, 1), 26)
new("UIStroke", {
	Thickness = 3.5,
	Color = rgb(12, 10, 30),
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	LineJoinMode = Enum.LineJoinMode.Round,
}, guiObject2)

local object3 = new("Frame", {
	Name = "InnerRim",
	Position = UDim2.fromOffset(4, 4),
	Size = UDim2.new(1, -8, 1, -8),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, guiObject2)
corner(object3, 23)
local object4 = new(
	"UIStroke",
	{ Thickness = 1.5, Color = rgb(176, 160, 255), Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object3
)
new("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4, 0.8),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object4)
img(guiObject2, v.GlowSoft, {
	Name = "TopLight",
	Position = UDim2.new(0.5, 0, 0, 30),
	Size = UDim2.fromOffset(900, 220),
	ScaleType = Enum.ScaleType.Stretch,
	ImageColor3 = rgb(150, 130, 255),
	ImageTransparency = 0.84,
	ZIndex = 1,
})

local object5 = new("Frame", {
	Name = "Header",
	Position = UDim2.fromOffset(12, 10),
	Size = UDim2.new(1, -24, 0, 62),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 4,
}, guiObject2)
corner(object5, 16)
grad(object5, rgb(255, 236, 140), rgb(250, 186, 46), rgb(206, 112, 16))
new("UIStroke", { Thickness = 2.5, Color = rgb(96, 46, 6), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object5)
corner(UIKit.studs(object5, 20, 0.92, 4), 16)

local object6 = new("Frame", {
	Name = "Base",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0.34, 0),
	BackgroundColor3 = rgb(176, 88, 10),
	BorderSizePixel = 0,
	ZIndex = 4,
}, object5)
corner(object6, 16)
fade(object6, 1, 0.4)
local object7 = new("Frame", {
	Name = "Gloss",
	Size = UDim2.new(1, 0, 0.5, 0),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object5)
corner(object7, 16)
fade(object7, 0.6, 1)
local object8 = new("Frame", {
	Name = "Lip",
	Position = UDim2.fromOffset(12, 2),
	Size = UDim2.new(1, -24, 0, 2),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, object5)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object8)

local object9 = new("Frame", {
	Name = "Sheen",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, object5)
corner(object9, 16)
local object10 = new("UIGradient", {
	Rotation = 18,
	Offset = Vector2.new(-1.4, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.47, 0.62), NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(0.53, 0.62), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
	}),
}, object9)
anim(function(x)
	local v = x % 6 / 1.6
	object10.Offset = Vector2.new(if v < 1 then -1.4 + v * 2.8 else 1.4, 0)
end)

local object11 = new("Frame", {
	Name = "Gift",
	Size = UDim2.fromOffset(96, 96),
	Position = UDim2.fromOffset(-12, 2),
	BackgroundTransparency = 1,
	ZIndex = 30,
}, object2)
local result = img(object11, v.Rays, {
	Name = "Rays",
	Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.fromScale(1.5, 1.5),
	ImageColor3 = color2,
	ImageTransparency = 0.62,
	ZIndex = 29,
	ScaleType = Enum.ScaleType.Stretch,
})
img(object11, v.Glow, {
	Name = "Glow",
	Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.fromScale(1.15, 1.15),
	ImageColor3 = rgb(255, 230, 150),
	ImageTransparency = 0.5,
	ZIndex = 29,
})
local result2 = img(object11, v.Gift, {
	Name = "Icon",
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	ZIndex = 31,
})
anim(function(x)
	result.Rotation = x * 10 % 360
	if not reducedMotion() then
		local v = math.sin(x * 1.8) * 3
		local udim = UDim2.fromScale(0.5, v / 96 + 0.5)

		result2.Position = udim
		result2.Rotation = math.sin(x * 1.3) * 3 + -8
	end
end)

local label2 = label(object2, "DAILY REWARDS", 44, {
	Name = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(92, 36),
	Size = UDim2.fromOffset(480, 62),
	ZIndex = 30,
}, 4)
grad(label2, white, rgb(255, 238, 170))

local object12 = new("Frame", {
	Name = "Status",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -74, 0, 67),
	Size = UDim2.fromOffset(280, 40),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 30,
}, object2)
round(object12)
local grad2 = grad(object12, rgb(56, 50, 120), rgb(28, 22, 70))
local object13 = new(
	"UIStroke",
	{ Thickness = 2.5, Color = rgb(110, 60, 10), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object12
)
local guiObject3 = new("Frame", {
	Name = "Dot",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(14, 14),
	BackgroundColor3 = rgb(140, 255, 120),
	BorderSizePixel = 0,
	ZIndex = 32,
}, object12)
round(guiObject3)
new("UIStroke", { Thickness = 2, Color = rgb(10, 40, 20) }, guiObject3)
local guiObject4 = label(object12, "", 21, {
	Name = "Text",
	Position = UDim2.fromOffset(38, 0),
	Size = UDim2.new(1, -48, 1, 0),
	ZIndex = 32,
})
local result3 = UIKit.Close(object2, {
	px = 46,
	anchor = Vector2.new(0.5, 0.5),
	position = UDim2.fromOffset(1156, 65),
	z = 40,
	onClick = function() end,
})

local object14 = new("Frame", {
	Name = "Tray",
	Position = UDim2.fromOffset(16, 82),
	Size = UDim2.new(1, -32, 0, 534),
	BackgroundColor3 = rgb(16, 12, 48),
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
	ZIndex = 2,
}, guiObject2)
corner(object14, 20)
new(
	"UIStroke",
	{ Thickness = 1.5, Color = rgb(190, 176, 255), Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object14
)

local valuesByKey = {}

local function checkMark(p, p2: number, zIndex: number)
	local v = p2 / 40
	round(new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.38, 0, 0.58, 0),
		Size = UDim2.fromOffset(v * 13, v * 5.5),
		Rotation = 45,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, p))

	round(new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.57, 0, 0.47, 0),
		Size = UDim2.fromOffset(v * 23, v * 5.5),
		Rotation = -50,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, p))
end

local function amountText(p: number)
	local result = DailyRewardConfig.Get(p)
	if not result then return "", "" end
	local item = result.Items[1]
	if result.Theme == "Bundle" then
		return "x2 BUNDLE", "LUCK + CASH + POWER  -  " .. tostring(item.Minutes or 0) .. " MIN"
	end
	if #result.Items > 1 and item.Kind == "Money" then
		return "$" .. abbr(estimateMoney(p)), "+ x2 POWER  " .. tostring(result.Items[2].Minutes or 0) .. " MIN"
	end
	if item.Kind == "Money" then
		return "$" .. abbr(estimateMoney(p)), tostring(item.Minutes or 0) .. " MIN OF INCOME"
	elseif item.Kind == "Boost" then
		return
			item.Boost == "Power" and "x2 POWER" or item.Boost == "Money" and "x2 CASH" or "x2 LUCK",
			tostring(item.Minutes or 0) .. " MINUTES"
	elseif item.Kind == "VoidCharge" then
		local count = tonumber(item.Count) or 1
		return
			if count > 1 then count .. " VOID SPEARS" else "VOID SPEAR",
			(if count > 1 then count .. " CHARGES" else "1 CHARGE") .. "  -  x100 LUCK"
	elseif item.Kind == "Creature" then
		return "MYSTERY", DailyRewardConfig.IsReady(p) and "GUARANTEED MUTATION" or "REVEALED SOON"
	elseif item.Kind == "Spear" then
		local ownedSpears = LocalPlayer:FindFirstChild("OwnedSpears")
		if ownedSpears and ownedSpears:FindFirstChild(tostring(item.SpearId)) then
			return "ALREADY OWNED", "BONUS: 60 MIN CASH + 5 VOID SPEARS"
		end
		return "ELEMENTAL TWINS", ""
	end
	return string.upper(result.Title), ""
end
local function iconFor(item)
	if item.Kind == "Money" then
		return v.Cash
	elseif item.Kind == "Boost" then
		if item.Boost == "Luck" then
			return v.PotionLuck
		elseif item.Boost == "Money" then
			return v.PotionMoney
		end
		return v.PotionPower
	elseif item.Kind == "VoidCharge" then
		return v.Void
	elseif item.Kind == "Creature" then
		return v.Egg
	end
	return v.Gift
end

local function makeGlint(p, p2: number, zIndex: number)
	local object = new("Frame", {
		Name = "Glint",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Visible = false,
	}, p)
	corner(object, p2 + 3)
	local object15 = new("UIStroke", {
		Thickness = 3.5,
		Color = white,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, object)
	local object16 = new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, rgb(255, 255, 236)),
			ColorSequenceKeypoint.new(1, color),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.4, 0.35),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.6, 0.35),
			NumberSequenceKeypoint.new(1, 0.35),
		}),
	}, object15)
	return object, object16
end

local function shell(
	day: number,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	theme,
	zIndex: number
)
	local object = new("Frame", {
		Name = "Day" .. day,
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(xOffset2, yOffset2),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, guiObject2)
	local object15 = new("UIScale", { Name = "Lift" }, object)
	local object16 = new("Frame", {
		Name = "Body",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
	}, object)
	local object17 = new("UIScale", { Name = "Pop" }, object16)
	local result = img(object16, v.Halo, {
		Name = "Halo", ScaleType = Enum.ScaleType.Slice, SliceCenter = rect, SliceScale = 0.95, Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 84, 1, 84), ImageColor3 = color, ImageTransparency = 1, ZIndex = zIndex,
	})
	corner(new("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme.edge,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, object16), 18)

	local object18 = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = zIndex,
	}, object16)
	corner(object18, 18)
	grad(object18, theme.top:Lerp(white,.16), theme.mid, theme.bot)
	local studs = new("ImageLabel", {
		Name = "Studs", BackgroundTransparency = 1, Image = UIKit.STUDS, ImageTransparency = .88,
		ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(20,20),
		Size = UDim2.fromScale(1,1), ZIndex = zIndex,
	},object18)
	corner(studs,18)
	img(object18, v.GlowSoft, {
		Name = "TopLight",
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(xOffset2 * 1.3, yOffset2 * 0.7),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = white,
		ImageTransparency = 0.86,
		ZIndex = zIndex + 1,
	})
	local object19 = new("Frame", {
		Name = "TextPlate",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 84),
		BackgroundColor3 = theme.bot,
		BorderSizePixel = 0,
		ZIndex = zIndex + 4,
	}, object18)
	corner(object19, 18)
	fade(object19, 1, 0.08)
	new("UIStroke", {
		Thickness = 2.5,
		Color = theme.edge,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, object18)
	local object20 = new("Frame", {
		Name = "Bevel",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = zIndex + 6,
	}, object18)
	corner(object20, 16)
	local object21 = new(
		"UIStroke",
		{ Thickness = 1.4, Color = theme.accent, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object20
	)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object21)
	local glint, v3 = makeGlint(object16, 18, zIndex + 12)
	return object, object18, object17, object15, result, glint, v3
end

local function makeBadge(face, zIndex: number, flag: boolean?)
	local v3 = if flag then 40 else 32
	local object = new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(v3, v3),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Visible = false,
	}, face)
	round(object)
	grad(object, rgb(64, 60, 120), rgb(28, 24, 66))
	new(
		"UIStroke",
		{ Thickness = 2, Color = rgb(200, 190, 255), Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object
	)
	local result = img(object, v.Lock, {
		Name = "Lock",
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.66, 0.66),
		ZIndex = zIndex + 1,
	})
	local object15 = new("Frame", {
		Name = "Check",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex + 1,
		Visible = false,
	}, object)
	round(object15)
	grad(object15, rgb(150, 250, 110), rgb(36, 164, 60))
	new(
		"UIStroke",
		{ Thickness = 2.5, Color = rgb(8, 60, 24), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object15
	)
	checkMark(object15, v3, zIndex + 2)
	local object16 = new("Frame", {
		Name = "Timer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.fromOffset(if flag then 150 else 122, 28),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Visible = false,
	}, face)
	round(object16)
	grad(object16, rgb(64, 60, 130), rgb(28, 22, 70))
	new(
		"UIStroke",
		{ Thickness = 1.8, Color = color, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object16
	)
	local label3 = label(object16, "", 18, {
		Name = "Text",
		Size = UDim2.fromScale(1, 1),
		ZIndex = zIndex + 1,
		TextColor3 = color2,
	})
	return object, result, object15, object16, label3
end

local function dayPill(face, day: number, zIndex: number, p, position: UDim2?)
	local object = new("Frame", {
		Name = "DayPill",
		Position = position or UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = p.bot,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, face)
	round(object)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	}, object)
	new(
		"UIStroke",
		{ Thickness = 1.5, Color = p.accent, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object
	)
	label(object, "DAY " .. day, 17, {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.XY,
		ZIndex = zIndex + 1,
	})
end

local function motif(face, kind: string, theme, w: number, h: number, p: number, yScale: number, p2: number)
	img(face, v.GlowSoft, {
		Name = "Ground",
		Position = UDim2.fromScale(0.5, yScale + p2 * 0.46 / h),
		Size = UDim2.fromOffset(p2 * 0.8, 22),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = theme.edge,
		ImageTransparency = 0.35,
		ZIndex = p + 2,
	})
	if kind == "Money" then
		img(face, v.GlowSoft, {
			Name = "CoinLight",
			Position = UDim2.fromScale(0.5, yScale - 0.06),
			Size = UDim2.fromOffset(p2 * 1.25, p2 * 1.05),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(255, 236, 150),
			ImageTransparency = 0.74,
			ZIndex = p + 1,
		})
		for i, v3 in ipairs({ { 0.17, 0.26 }, { 0.85, 0.2 }, { 0.82, 0.56 }, { 0.2, 0.58 } }) do
			local guiObject = img(face, v.Sparkle, {
				Position = UDim2.fromScale(v3[1], v3[2]),
				Size = UDim2.fromOffset(20, 20),
				ImageColor3 = theme.accent,
				ZIndex = p + 3,
			})
			local object = new("UIScale", {}, guiObject)
			anim(function(x)
				local v = math.sin(x * 1.9 + i * 2.3) * 0.5 + 0.5
				object.Scale = v * 0.8 + 0.4
				guiObject.ImageTransparency = (1 - v) * 0.7 + 0.25
				guiObject.Rotation = x * 30
			end)
		end
	elseif kind == "Power" then
		img(face, v.Glow, {
			Name = "Core",
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 1.05, p2 * 1.05),
			ImageColor3 = rgb(255, 214, 110),
			ImageTransparency = 0.55,
			ZIndex = p + 1,
		})
		local result = img(face, v.Rays, {
			Name = "Energy",
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 1.75, p2 * 1.75),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = theme.accent,
			ImageTransparency = 0.78,
			ZIndex = p + 1,
		})
		anim(function(x) result.Rotation = x * 14 % 360 end)
		for i, rotations in ipairs({ { 0.15, 0.3, -20 }, { 0.86, 0.46, 25 } }) do
			local guiObject = img(face, v.Bolt, {
				Position = UDim2.fromScale(rotations[1], rotations[2]),
				Size = UDim2.fromOffset(40, 40),
				ImageColor3 = theme.accent,
				Rotation = rotations[3],
				ZIndex = p + 2,
			})
			anim(function(x)
				local v = math.max(0, math.sin(x * 2.3 + i * 1.9)) ^ 6
				guiObject.ImageTransparency = 0.82 - v * 0.55
			end)
		end
	elseif kind == "Luck" then
		img(face, v.GlowSoft, {
			Name = "MintPool",
			Position = UDim2.fromScale(0.5, yScale + 0.04),
			Size = UDim2.fromOffset(p2 * 1.3, p2 * 1.1),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(206, 255, 214),
			ImageTransparency = 0.72,
			ZIndex = p + 1,
		})
		for i = 1, 7 do
			local guiObject = img(face, v.Star4, {
				Size = UDim2.fromOffset(i % 3 * 5 + 12, i % 3 * 5 + 12),
				ImageColor3 = if i % 2 == 0 then theme.accent else rgb(255, 250, 200),
				ZIndex = p + 3,
			})
			local v3, v4, v5 = i * 0.37 % 0.8 + 0.1, i % 3 * 0.014 + 0.045, i * 0.83
			anim(function(x)
				local yScale = 0.8 - (x * v4 + v5) % 1 * 0.72
				guiObject.Position = UDim2.fromScale(v3 + math.sin(x * 1.3 + i) * 0.03, yScale)
				local sin = math.sin(math.clamp((0.8 - yScale) / 0.72, 0, 1) * math.pi)
				guiObject.ImageTransparency = 1 - sin * 0.85
				guiObject.Rotation = x * 40 + i * 20
			end)
		end
	elseif kind == "Void" then
		local guiObject = img(face, v.GlowSoft, {
			Name = "Core",
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 1.45, p2 * 1.45),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(236, 214, 255),
			ImageTransparency = 0,
			ZIndex = p + 1,
		})

		local object = new("Frame", {
			Name = "Portal",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 0.92, p2 * 0.92),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = p + 2,
		}, face)
		round(object)
		grad(object, rgb(250, 240, 255), rgb(206, 170, 255), rgb(140, 84, 236))
		new(
			"UIStroke",
			{
				Thickness = 3,
				Color = rgb(244, 226, 255),
				Transparency = 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			},
			object
		)
		for i, imageTransparencies in ipairs({ { 1.4, 0.45, 26 }, { 1.05, 0.55, -38 } }) do
			local result = img(face, v.Ring, {
				Name = "Vortex" .. i,
				Position = UDim2.fromScale(0.5, yScale),
				Size = UDim2.fromOffset(p2 * (imageTransparencies[1] + 0.12), p2 * (imageTransparencies[1] + 0.12)),
				ImageColor3 = rgb(214, 176, 255),
				ImageTransparency = imageTransparencies[2],
				ZIndex = p + 1,
			})
			anim(function(x) result.Rotation = x * imageTransparencies[3] % 360 end)
		end
		anim(function(x) guiObject.ImageTransparency = math.sin(x * 1.3) * 0.06 + 0.06 end)
		for i = 1, 8 do
			local guiObject5 = img(face, v.Star4, {
				Size = UDim2.fromOffset(i % 3 * 4 + 10, i % 3 * 4 + 10),
				ImageColor3 = if i % 2 == 0 then rgb(240, 220, 255) else rgb(176, 120, 255),
				ZIndex = p + 3,
			})
			anim(function(x)
				local remainder = (x * 0.3 + i / 8) % 1
				local v = (1 - remainder) * p2 * 0.8
				local angle = i * 0.785 + x * 1.1 + remainder * 3
				guiObject5.Position = UDim2.fromScale(
					0.5 + math.cos(angle) * v / w,
					yScale + math.sin(angle) * v * 0.75 / h
				)
				guiObject5.ImageTransparency = 1 - math.sin(remainder * math.pi) * 0.85
				guiObject5.Rotation = x * 60
			end)
		end
	elseif kind == "Bundle" then
		local result = img(face, v.Rays, {
			Name = "Rays",
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 2, p2 * 2),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(255, 236, 170),
			ImageTransparency = 0.8,
			ZIndex = p + 1,
		})
		local guiObjects = {}
		for i, imageColors in ipairs({
			{ 0.24, rgb(110, 255, 150) },
			{ 0.5, rgb(255, 214, 90) },
			{ 0.76, rgb(255, 140, 50) },
		}) do
			guiObjects[i] = img(face, v.GlowSoft, {
				Name = "Light" .. i,
				Position = UDim2.fromScale(imageColors[1], yScale + 0.02),
				Size = UDim2.fromOffset(p2 * 0.95, p2 * 0.95),
				ScaleType = Enum.ScaleType.Stretch,
				ImageColor3 = imageColors[2],
				ImageTransparency = 0.62,
				ZIndex = p + 1,
			})
		end
		anim(function(x)
			result.Rotation = x * 8 % 360
			for i, guiObject in ipairs(guiObjects) do
				guiObject.ImageTransparency = math.sin(x * 1.6 + i * 2.1) * 0.12 + 0.58
			end
		end)
		for i, v3 in ipairs({ { 0.1, 0.22 }, { 0.9, 0.18 }, { 0.92, 0.6 }, { 0.08, 0.62 }, { 0.5, 0.1 } }) do
			local guiObject = img(face, v.Sparkle, {
				Position = UDim2.fromScale(v3[1], v3[2]),
				Size = UDim2.fromOffset(18, 18),
				ImageColor3 = theme.accent,
				ZIndex = p + 3,
			})
			local object = new("UIScale", {}, guiObject)
			anim(function(x)
				local v = math.sin(x * 2.1 + i * 1.7) * 0.5 + 0.5
				object.Scale = v * 0.8 + 0.4
				guiObject.ImageTransparency = (1 - v) * 0.75 + 0.2
				guiObject.Rotation = x * 35
			end)
		end
	elseif kind == "Creature" then
		local guiObject = img(face, v.GlowSoft, {
			Name = "Aura",
			Position = UDim2.fromScale(0.5, yScale + 0.02),
			Size = UDim2.fromOffset(p2 * 1.35, p2 * 1.35),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(255, 120, 230),
			ImageTransparency = 0.5,
			ZIndex = p + 1,
		})
		local result = img(face, v.Rays, {
			Name = "Rays",
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.fromOffset(p2 * 1.8, p2 * 1.8),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = rgb(255, 176, 240),
			ImageTransparency = 0.86,
			ZIndex = p + 1,
		})
		anim(function(x)
			result.Rotation = x * 5 % 360
			guiObject.ImageTransparency = math.sin(x * 1.1) * 0.1 + 0.5
		end)

		for i = 1, 7 do
			local v3 = i % 3 * 3 + 7
			local guiObject5 = new("Frame", {
				Name = "Wisp" .. i,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(v3, v3),
				BackgroundColor3 = if i % 3 == 0 then rgb(255, 232, 160) else rgb(255, 214, 250),
				BorderSizePixel = 0,
				ZIndex = p + 6,
			}, face)
			round(guiObject5)
			new("UIStroke", { Thickness = 2, Color = rgb(255, 150, 236), Transparency = 0.5 }, guiObject5)
			local difference = yScale - p2 * 0.3 / h
			local v4, v5 = i % 3 * 0.05 + 0.2, i / 6
			local sign = if i % 2 == 0 then 1 else -1
			anim(function(x)
				local remainder = (x * v4 + v5) % 1
				guiObject5.Position = UDim2.fromScale(
					0.5 + sign * (0.02 + 0.09 * remainder) * math.sin(remainder * 3 + i),
					difference - remainder * 0.3
				)
				local backgroundTransparency = 1 - math.sin(remainder * math.pi) * 0.9
				guiObject5.BackgroundTransparency = backgroundTransparency
				guiObject5:FindFirstChildOfClass("UIStroke").Transparency = backgroundTransparency * 0.6 + 0.4
			end)
		end
	end
end

local function makeCard(day: number, xOffset: number, yOffset: number, w: number, h: number)
	local result = DailyRewardConfig.Get(day)
	local theme = themeOf(day)
	local kind = result.Items[1].Kind
	local kind2
	if result.Theme == "Bundle" then
		kind2 = "Bundle"
	elseif kind == "Boost" then
		kind2 = result.Items[1].Boost == "Luck" and "Luck" or result.Items[1].Boost == "Money" and "Money" or "Power"
	else
		kind2 = kind == "VoidCharge" and "Void" or kind
	end

	local holder, face, pop, lift, halo, glint, glintG = shell(day, xOffset, yOffset, w, h, theme, 4)
	-- Compact claim ribbon leaves the existing artwork and value readable.
	local ribbon = new("Frame",{ Name="Today", Visible=false, Rotation=9, AnchorPoint=Vector2.new(.5,.5),
		Size=UDim2.fromOffset(82,25), Position=UDim2.new(.5,0,0,0), BackgroundColor3=white, BorderSizePixel=0, ZIndex=36 },holder)
	corner(ribbon,6)
	grad(ribbon,rgb(255,109,91),rgb(217,28,58))
	new("UIStroke",{Thickness=2,Color=rgb(31,15,37)},ribbon)
	label(ribbon,"TODAY!",17,{Size=UDim2.fromScale(1,1),ZIndex=37},1.6)
	local rail = new("Frame",{Name="ClaimRail",BackgroundColor3=rgb(26,20,42),BackgroundTransparency=.32,
		Size=UDim2.new(1,-12,0,62),Position=UDim2.new(0,6,1,-66),BorderSizePixel=0,ZIndex=12},face)
	corner(rail,11)

	local rounded = math.floor(math.min(w * 0.74, h * 0.54))
	motif(face, kind2, theme, w, h, 4, 0.41, rounded)
	dayPill(face, day, 12, theme)
	local icons = {}
	local object = new("Frame", {
		Name = "Icons",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.41),
		Size = UDim2.fromOffset(rounded, rounded),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, face)
	local scaledDay = day * 1.37
	local function addIcon(image: string, xScale: number, yScale: number, value: number, p: number)
		local icon = img(object, image, {
			Name = "Icon" .. #icons + 1,
			Position = UDim2.fromScale(xScale, yScale),
			Size = UDim2.fromScale(value, value),
			ZIndex = #icons + 9,
		})
		table.insert(icons, icon)
		anim(function(x)
			if reducedMotion() then
				return
			end
			icon.Position = sp(xScale, yScale, 0, math.sin(x * 1.5 + p) * 3.5, rounded, rounded)
			icon.Rotation = math.sin(x * 1.1 + p) * 2.5
		end)
		return icon
	end
	if kind2 == "Bundle" then
		local bundle = addIcon(v.Bundle, 0.5, 0.52, 1.6, scaledDay)
		bundle.Name = "Bundle"
		local object15 = new("Frame", {
			Name = "X2Seal",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(1.02, 0.18),
			Size = UDim2.fromOffset(42, 42),
			Rotation = -10,
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, object)
		round(object15)
		grad(object15, color2, color, color3)
		new(
			"UIStroke",
			{ Thickness = 2.5, Color = rgb(96, 46, 6), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object15
		)
		label(object15, "x2", 24, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -1), ZIndex = 14 }, 2)
		local object16 = new("UIScale", {}, object15)
		anim(function(x)
			if reducedMotion() then
				return
			end
			local remainder = (x + 0.7) % 3.2
			object16.Scale = if remainder < 0.4 then math.sin(remainder / 0.4 * math.pi) * 0.16 + 1 else 1
			object15.Rotation = math.sin(x * 1.2) * 4 + -10
		end)
	elseif #result.Items > 1 then
		addIcon(iconFor(result.Items[1]), 0.4, 0.42, 0.92, scaledDay)
		local object15 = new("Frame", {
			Name = "Bonus",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.8, 0.74),
			Size = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 11,
		}, object)
		round(object15)
		grad(object15, rgb(255, 214, 110), rgb(236, 118, 20), rgb(150, 52, 8))
		new(
			"UIStroke",
			{ Thickness = 2.5, Color = rgb(255, 240, 180), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object15
		)
		local icon = img(object15, iconFor(result.Items[2]), {
			Name = "Icon2",
			Position = UDim2.fromScale(0.5, 0.47),
			Size = UDim2.fromScale(0.9, 0.9),
			ZIndex = 12,
		})
		table.insert(icons, icon)
		local object16 = new("Frame", {
			Name = "Plus",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.1, 0.12),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, object15)
		round(object16)
		grad(object16, rgb(150, 250, 110), rgb(34, 160, 56))
		new(
			"UIStroke",
			{ Thickness = 2, Color = rgb(8, 60, 24), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object16
		)
		label(object16, "+", 22, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -1), ZIndex = 14 }, 1.8)
		anim(function(x)
			if reducedMotion() then
				return
			end
			object15.Position = sp(0.8, 0.74, 0, math.sin(x * 1.5 + scaledDay + 1.4) * 3, rounded, rounded)
		end)
	elseif kind2 == "Void" then
		addIcon(v.Void, 0.5, 0.5, 1.32, scaledDay)
	elseif kind2 == "Creature" then
		local icon = addIcon(v.Egg, 0.5, 0.52, 0.98, scaledDay)
		icon.ImageColor3 = rgb(92, 22, 120)
		icon:SetAttribute("Silhouette", true)
		local label3 = label(object, "?", math.floor(rounded * 0.5), {
			Name = "Mystery",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.56),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 11,
		}, 3)
		grad(label3, rgb(255, 246, 214), theme.accent)
		anim(function(x)
			if reducedMotion() then
				return
			end
			local remainder = (x + day) % 4.2
			local rotation = if remainder < 0.6 then math.sin(remainder * 26) * 6 * (1 - remainder / 0.6) else 0
			icon.Rotation = rotation
			label3.Rotation = rotation
		end)
	else
		addIcon(iconFor(result.Items[1]), 0.5, 0.5, 1, scaledDay)
	end
	local v3, v4 = amountText(day)
	local amount = label(face, v3, 30, {
		Name = "Amount",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30),
		Size = UDim2.new(1, -16, 0, 34),
		ZIndex = 13,
	}, 2.6)
	grad(amount, white, theme.accent:Lerp(white, 0.35))
	local sub = label(face, v4, 15, {
		Name = "Sub",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -14, 0, 19),
		ZIndex = 13,
		TextColor3 = theme.accent,
	}, 1.5)
	local badge, badgeLock, badgeCheck, timer, timerText = makeBadge(face, 14, false)
	if day == TotalDays - 1 or day == TotalDays * 2 - 1 then
		local object15 = new("Frame", {
			Name = "GoldRim",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 15,
		}, face)
		corner(object15, 18)
		local object16 = new(
			"UIStroke",
			{ Thickness = 2.5, Color = white, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			object15
		)
		local object17 = new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color3),
				ColorSequenceKeypoint.new(0.5, color2),
				ColorSequenceKeypoint.new(1, color3),
			}),
		}, object16)
		anim(function(x) object17.Rotation = x * 30 % 360 end)
	end
	return {
		day = day, holder = holder, face = face, pop = pop, lift = lift, theme = theme, halo = halo, glint = glint, glintG = glintG, badge = badge,
		badgeLock = badgeLock,
		badgeCheck = badgeCheck, timer = timer, timerText = timerText, icons = icons, amount = amount, sub = sub, w = w, h = h,
		state = "",
	}
end

local function makeHero(day: number, xOffset: number, yOffset: number, w: number, h: number)
	local hero = v2.Hero

	local holder = new("Frame", {
		Name = "Day" .. day,
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, guiObject2)
	local lift = new("UIScale", { Name = "Lift" }, holder)
	local object = new("Frame", {
		Name = "Body",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, holder)
	local pop = new("UIScale", { Name = "Pop" }, object)
	local halo = img(object, v.Halo, {
		Name = "Halo", ScaleType = Enum.ScaleType.Slice, SliceCenter = rect, SliceScale = 0.95, Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 90, 1, 90), ImageColor3 = rgb(255, 206, 110), ImageTransparency = 0.55, ZIndex = 4,
	})
	corner(new("Frame", {
		Name = "Shadow",
		Position = UDim2.fromOffset(0, 7),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(10, 6, 30),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, object), 22)

	local face = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
	}, object)
	corner(face, 22)
	new("UIGradient", {
		Rotation = 115,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(18, 24, 84)),
			ColorSequenceKeypoint.new(0.55, rgb(42, 22, 108)),
			ColorSequenceKeypoint.new(1, rgb(14, 8, 44)),
		}),
	}, face)

	img(face, v.GlowSoft, {
		Position = UDim2.fromScale(0.18, 0.2),
		Size = UDim2.fromOffset(300, 300),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(120, 76, 255),
		ImageTransparency = 0.72,
		ZIndex = 5,
	})
	img(face, v.GlowSoft, {
		Position = UDim2.fromScale(0.86, 0.62),
		Size = UDim2.fromOffset(280, 300),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(56, 110, 255),
		ImageTransparency = 0.76,
		ZIndex = 5,
	})
	img(face, v.GlowSoft, {
		Position = UDim2.fromScale(0.3, 0.9),
		Size = UDim2.fromOffset(240, 160),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(214, 80, 220),
		ImageTransparency = 0.82,
		ZIndex = 5,
	})
	for i = 1, 16 do
		local guiObject = img(face, if i % 3 == 0 then v.Sparkle else v.Star4, {
			Size = UDim2.fromOffset(i % 4 * 3 + 5, i % 4 * 3 + 5),
			ImageColor3 = if i % 4 == 0 then color2 else rgb(210, 220, 255),
			ZIndex = 5,
		})
		local v3, v4 = i * 0.618 % 1 * 0.86 + 0.07, i * 0.377 % 1 * 0.8 + 0.06
		local v5, v6 = i % 5 * 0.002 + 0.004, i * 1.31
		anim(function(x)
			guiObject.Position = UDim2.fromScale(v3 + math.sin(x * 0.3 + v6) * 0.012, (v4 - x * v5) % 0.86 + 0.06)
			guiObject.ImageTransparency = (math.sin(x * 1.7 + v6) * 0.5 + 0.5) * 0.6 + 0.3
		end)
	end

	local object15 = new("Frame", {
		Name = "SpotPivot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, -0.04),
		Size = UDim2.fromOffset(w * 0.62, h * 1.5),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, face)
	local guiObject = img(object15, v.GlowSoft, {
		Name = "Shaft",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 0.5),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(255, 236, 196),
		ImageTransparency = 0.45,
		ZIndex = 6,
	})
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.7, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, guiObject)
	local guiObject5 = img(object15, v.GlowSoft, {
		Name = "Beam",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.42, 0.5),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(255, 248, 226),
		ImageTransparency = 0.55,
		ZIndex = 6,
	})
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.75, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, guiObject5)

	local object16 = new("CanvasGroup", {
		Name = "Cone",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.48),
		BackgroundTransparency = 1,
		GroupTransparency = 0.35,
		ZIndex = 6,
	}, object15)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.8, 0.6),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object16)
	local object17 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(255, 240, 206),
		BorderSizePixel = 0,
	}, object16)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.7),
			NumberSequenceKeypoint.new(0.5, 0.45),
			NumberSequenceKeypoint.new(0.7, 0.7),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object17)
	local guiObject6 = img(face, v.GlowSoft, {
		Name = "StageLight",
		Position = UDim2.fromScale(0.5, 0.71),
		Size = UDim2.fromOffset(w * 0.84, 56),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(255, 220, 140),
		ImageTransparency = 0.3,
		ZIndex = 6,
	})
	local guiObject7 = img(face, v.Ring, {
		Name = "StageRing",
		Position = UDim2.fromScale(0.5, 0.71),
		Size = UDim2.fromOffset(w * 0.66, 34),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = color2,
		ImageTransparency = 0.5,
		ZIndex = 7,
	})
	local guiObject8 = img(face, v.Glow, {
		Name = "Core",
		Position = UDim2.fromScale(0.5, 0.37),
		Size = UDim2.fromOffset(w * 0.6, w * 0.6),
		ImageColor3 = rgb(255, 244, 214),
		ImageTransparency = 0.66,
		ZIndex = 6,
	})
	anim(function(x)
		if not reducedMotion() then
			object15.Rotation = math.sin(x * 0.55) * 6
		end
		local v = math.sin(x * 1.2) * 0.5 + 0.5
		guiObject.ImageTransparency = 0.48 - v * 0.08
		guiObject5.ImageTransparency = 0.58 - v * 0.1
		guiObject6.ImageTransparency = 0.34 - v * 0.1
		guiObject7.ImageTransparency = 0.55 - v * 0.15
		guiObject8.ImageTransparency = 0.68 - v * 0.08
	end)

	for i = 1, 5 do
		local backgroundColor = if i % 2 == 0 then rgb(255, 222, 150) else rgb(176, 150, 255)

		local guiObject9 = new("Frame", {
			Name = "Wisp" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(i * 12 + 90, i % 2 * 2 + 4),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, face)
		round(guiObject9)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.55, 0),
				NumberSequenceKeypoint.new(0.8, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, guiObject9)

		local v3, v4 = i * 1.26, i * 0.05 + 0.3
		local v5, v6 = i % 2 * 0.06 + 0.36, i % 3 * 0.03 + 0.15
		anim(function(x)
			local angle = v3 + x * v4
			guiObject9.Position = UDim2.fromScale(math.cos(angle) * v5 + 0.5, math.sin(angle) * v6 + 0.43)
			guiObject9.Rotation = math.deg(math.atan2(math.cos(angle) * v6 * h, -math.sin(angle) * v5 * w))
			guiObject9.BackgroundTransparency = 0.75 - (math.sin(angle) * 0.5 + 0.5) * 0.55
		end)
	end

	local preview = new("ViewportFrame", {
		Name = "DualSpearPreview", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.37), Size = UDim2.fromOffset(w * 0.94, w * 0.94),
		BackgroundTransparency = 1,
		Ambient = rgb(170, 166, 200), LightColor = white, LightDirection = Vector3.new(-0.4, -1, -0.7), ZIndex = 8,
	}, face)
	preview:SetAttribute("Purpose", "Day 8 Dual Spear model preview (two crossing spears) - mount the real model here")
	local mystery = label(face, "?", 92, {
		Name = "Mystery",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.37),
		Size = UDim2.fromOffset(130, 130),
		ZIndex = 9,
		TextTransparency = 0.2,
		Visible = false,
	}, 3.5)
	grad(mystery, rgb(255, 250, 226), color)

	local v3 = w * 1.06
	local guiObject9 = img(face, v.GlowSoft, {
		Name = "FireGlow", Position = UDim2.fromScale(0.68, 0.31), Size = UDim2.fromOffset(v3 * 0.75, v3 * 0.75), ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(255, 70, 24), ImageTransparency = 0.55, ZIndex = 7,
	})
	local guiObject10 = img(face, v.GlowSoft, {
		Name = "WaterGlow", Position = UDim2.fromScale(0.32, 0.31), Size = UDim2.fromOffset(v3 * 0.75, v3 * 0.75), ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = rgb(50, 170, 255), ImageTransparency = 0.55, ZIndex = 7,
	})
	local result = img(face, v.Twins, {
		Name = "Twins",
		Position = UDim2.fromScale(0.5, 0.39),
		Size = UDim2.fromOffset(v3, v3),
		ZIndex = 8,
	})
	anim(function(x)
		local v = math.sin(x * 1.3) * 0.5 + 0.5
		guiObject9.ImageTransparency = v * 0.2 + 0.5
		guiObject10.ImageTransparency = (1 - v) * 0.2 + 0.5
		if reducedMotion() then
			return
		end
		result.Position = sp(0.5, 0.39, 0, math.sin(x * 1.2) * 6, w, h)
		result.Rotation = math.sin(x * 0.8) * 1.5
	end)

	local result4 = DailyRewardConfig.Get(day)
	local object18 = new("Frame", {
		Name = "Nameplate",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.new(1, -40, 0, 82),
		BackgroundColor3 = rgb(10, 8, 32),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, face)
	corner(object18, 12)
	for _, yScale in ipairs({ 0, 1 }) do
		local object19 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, yScale),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, object18)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, object19)
	end
	local amount = label(object18, "ELEMENTAL TWINS", 34, {
		Name = "Amount",
		Position = UDim2.fromOffset(0, 5),
		Size = UDim2.new(1, 0, 0, 42),
		ZIndex = 14,
	}, 3.2)
	grad(amount, rgb(255, 252, 232), color)
	label(object18, string.upper(tostring(result4 and result4.Sub or "Exclusive animations & SFX")), 17, {
		Name = "Tagline",
		Position = UDim2.fromOffset(0, 49),
		Size = UDim2.new(1, 0, 0, 24),
		ZIndex = 14,
		TextColor3 = rgb(206, 214, 255),
	})

	local object19 = new("Frame", {
		Name = "Perk",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -104),
		Size = UDim2.new(1, -40, 0, 96),
		BackgroundColor3 = rgb(46, 22, 4),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, face)
	corner(object19, 14)
	new("UIStroke", { Thickness = 3, Color = rgb(70, 30, 0), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object19)
	local result5 = LimitedBenefitView.Build(object19, {
		size = UDim2.new(1, -10, 1, -6),
		position = UDim2.new(0.5, 0, 1, -3),
		z = 14,
	})
	local result6 = SpearCatalog.Get(result4 and result4.SpearId or "Elemental_Twins")
	local function refreshBenefit()
		result5.Update(SpearCatalog.LimitedBenefit(result6, LimitedBenefitView.LocalOwns()))
	end
	refreshBenefit()

	local sub = label(face, "", 18, {
		Name = "Sub",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 40),
		Size = UDim2.new(1, -40, 0, 22),
		ZIndex = 13,
		TextColor3 = rgb(170, 255, 140),
		Visible = false,
	})
	dayPill(face, day, 13, hero, UDim2.fromOffset(22, 24))

	local object20 = new("Frame", {
		Name = "GoldFrame",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, object)
	corner(object20, 22)
	local object21 = new("UIStroke", {
		Thickness = 6,
		Color = white,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, object20)
	local object22 = new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(170, 96, 12)), ColorSequenceKeypoint.new(0.3, color), ColorSequenceKeypoint.new(0.47, rgb(255, 250, 226)),
			ColorSequenceKeypoint.new(0.53, rgb(255, 250, 226)), ColorSequenceKeypoint.new(0.7, color), ColorSequenceKeypoint.new(1, rgb(170, 96, 12)),
		}),
	}, object21)
	anim(function(x) object22.Rotation = x * 30 % 360 end)
	local object23 = new("Frame", {
		Name = "FrameInk",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, object)
	corner(object23, 27)
	new("UIStroke", { Thickness = 2, Color = rgb(64, 30, 4), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object23)
	local object24 = new("Frame", {
		Name = "InnerLine",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 1, -24),
		BackgroundTransparency = 1,
		ZIndex = 15,
	}, face)
	corner(object24, 14)
	new(
		"UIStroke",
		{ Thickness = 1.4, Color = color, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object24
	)

	local function gem(
		p,
		p2: number,
		xScale: number,
		yScale: number,
		xOffset: number,
		yOffset: number,
		color: Color3?,
		zIndex: number?
	)
		local object = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(xScale, xOffset, yScale, yOffset),
			Size = UDim2.fromOffset(p2, p2),
			Rotation = 45,
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = zIndex or 17,
		}, p)
		corner(object, math.max(2, p2 // 6))
		grad(object, color or color2, if color then color:Lerp(Color3.new(0, 0, 0), 0.45) else color3)
		new("UIStroke", { Thickness = 1.8, Color = rgb(70, 32, 4) }, object)
		return object
	end
	gem(object, 28, 0, 0, 3, 3)
	gem(object, 11, 0, 0, 3, 32)
	gem(object, 20, 1, 1, -3, -3)
	gem(object, 9, 1, 1, -28, -3)
	gem(object, 11, 1, 0, -3, 3)
	gem(object, 11, 0, 1, 3, -3)

	local object25 = new("Frame", {
		Name = "Crest",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.fromOffset(184, 40),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 18,
	}, object)
	corner(object25, 10)
	grad(object25, color2, color, color3)
	new(
		"UIStroke",
		{ Thickness = 2.5, Color = rgb(96, 46, 6), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object25
	)
	local object26 = new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 19,
	}, object25)
	corner(object26, 10)
	fade(object26, 0.55, 1)
	local object27 = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 19,
	}, object25)
	corner(object27, 10)
	local object28 = new("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1.3, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, object27)
	label(object25, "EXCLUSIVE", 24, { Size = UDim2.fromScale(1, 1), ZIndex = 20 }, 2.2)
	gem(object25, 14, 0, 0.5, -10, 0, rgb(255, 110, 210), 20)
	gem(object25, 14, 1, 0.5, 10, 0, rgb(255, 110, 210), 20)
	anim(function(x)
		local v = x % 5 / 1.2
		object28.Offset = Vector2.new(if v < 1 then -1.3 + v * 2.6 else 1.3, 0)
	end)
	local badge, badgeLock, badgeCheck, timer, timerText = makeBadge(face, 18, true)
	badge.Position = UDim2.new(1, -22, 0, 22)
	timer.Position = UDim2.new(0.5, 0, 0, 56)
	local glint, glintG = makeGlint(object, 22, 16)
	glint.Size = UDim2.new(1, 18, 1, 18)
	anim(function(x)
		if valuesByKey[day] and valuesByKey[day].state ~= "available" then
			halo.ImageTransparency = math.sin(x * 1.3) * 0.12 + 0.5
		end
	end)
	return {
		day = day, holder = holder, face = face, pop = pop, lift = lift, theme = hero, halo = halo, glint = glint, glintG = glintG, badge = badge,
		badgeLock = badgeLock,
		badgeCheck = badgeCheck, timer = timer, timerText = timerText, icons = {}, amount = amount, sub = sub, w = w, h = h, preview = preview,
		mystery = mystery, refreshBenefit = refreshBenefit,
		state = "",
	}
end

valuesByKey[1] = makeCard(1, 30, 94, 184.5, 248)
valuesByKey[2] = makeCard(2, 228.5, 94, 184.5, 248)
valuesByKey[3] = makeCard(3, 427, 94, 184.5, 248)
valuesByKey[4] = makeCard(4, 625.5, 94, 184.5, 248)

valuesByKey[5] = makeCard(5, 30, 356, 752 / 3, 248)
valuesByKey[6] = makeCard(6, 294.66666666666663, 356, 752 / 3, 248)
valuesByKey[7] = makeCard(7, 559.3333333333333, 356, 752 / 3, 248)
valuesByKey[TotalDays] = makeHero(TotalDays, 836, 94, 334, 510)

for i = 1, 3 do
	local guiObject5 = label(guiObject2, ">", 24, {
		Name = "Bridge" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(823, 456 + (i - 1) * 24),
		Size = UDim2.fromOffset(20, 24), ZIndex = 6, TextColor3 = color,
	}, 2)
	local uiStroke = guiObject5:FindFirstChildOfClass("UIStroke")
	anim(function(x)
		local v = (math.sin(x * 3.4 - i * 1.1) * 0.5 + 0.5) * 0.75 + 0.15
		guiObject5.TextTransparency = v
		if uiStroke then uiStroke.Transparency = v end
	end)
end

local continuationLength = DailyRewardConfig.ContinuationLength()
if continuationLength == 8 then
	valuesByKey[TotalDays + 1] = makeCard(TotalDays + 1, 30, 94, 184.5, 248)
	valuesByKey[TotalDays + 2] = makeCard(TotalDays + 2, 228.5, 94, 184.5, 248)
	valuesByKey[TotalDays + 3] = makeCard(TotalDays + 3, 427, 94, 184.5, 248)
	valuesByKey[TotalDays + 4] = makeCard(TotalDays + 4, 625.5, 94, 184.5, 248)

	valuesByKey[TotalDays + 5] = makeCard(TotalDays + 5, 30, 356, 752 / 3, 248)
	valuesByKey[TotalDays + 6] = makeCard(TotalDays + 6, 294.66666666666663, 356, 752 / 3, 248)
	valuesByKey[TotalDays + 7] = makeCard(TotalDays + 7, 559.3333333333333, 356, 752 / 3, 248)
	valuesByKey[TotalDays + 8] = makeCard(TotalDays + 8, 836, 94, 334, 510)
	for i = 1, 8 do
		valuesByKey[TotalDays + i].holder.Visible = false
	end
end
local function page()
	local claimed2 = claimed()
	if continuationLength ~= 8 or claimed2 < TotalDays or not DailyRewardConfig.ContinuationActive() then
		return false, math.min(claimed2, TotalDays), 0
	end
	local difference = claimed2 - TotalDays
	if DailyRewardConfig.Continuation.Repeat then
		local rounded = math.floor(difference / continuationLength)
		return true, difference - rounded * continuationLength, rounded
	end
	return true, math.min(difference, continuationLength), 0
end

local object15 = new("Frame", {
	Name = "Footer",
	Position = UDim2.fromOffset(16, 626),
	Size = UDim2.new(1, -32, 0, 106),
	BackgroundColor3 = rgb(16, 12, 48),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 2,
}, guiObject2)
corner(object15, 20)
new(
	"UIStroke",
	{ Thickness = 1.5, Color = rgb(190, 176, 255), Transparency = 0.78, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object15
)

local object16 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 1),
	Size = UDim2.new(1, -60, 0, 2),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 3,
}, object15)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object16)

local object17 = new("Frame", {
	Name = "Divider",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(776, 679),
	Size = UDim2.fromOffset(2, 80),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 3,
}, guiObject2)
new("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object17)

local guiObject5 = label(guiObject2, "", 18, {
	Name = "Progress",
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(52, 635),
	Size = UDim2.fromOffset(320, 22),
	ZIndex = 6,
	TextColor3 = rgb(214, 204, 255),
})
local object18 = new("Frame", {
	Name = "Path",
	Position = UDim2.fromOffset(72, 685),
	Size = UDim2.fromOffset(648, 12),
	BackgroundColor3 = rgb(12, 10, 38),
	BorderSizePixel = 0,
	ZIndex = 4,
}, guiObject2)
round(object18)
new(
	"UIStroke",
	{ Thickness = 1.5, Color = rgb(190, 176, 255), Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object18
)
local instance4 = new("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 5,
}, object18)
round(instance4)
new("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(120, 240, 100)),
		ColorSequenceKeypoint.new(0.7, rgb(200, 245, 90)),
		ColorSequenceKeypoint.new(1, color),
	}),
}, instance4)
local object19 = new(
	"Frame",
	{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 6 },
	instance4
)
round(object19)
local object20 = new("UIGradient", {
	Offset = Vector2.new(-1, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 1),
		NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1),
	}),
}, object19)
anim(function(x) object20.Offset = Vector2.new(x * 0.4 % 2.4 - 1.2, 0) end)

local list2 = {}
for i = 1, TotalDays do
	local flag = i == TotalDays
	local v3 = if flag then 50 else 34
	local xOffset = 72 + 648 * (i - 1) / (TotalDays - 1)
	local glow = img(guiObject2, v.Glow, {
		Name = "NodeGlow" .. i,
		Position = UDim2.fromOffset(xOffset, 691),
		Size = UDim2.fromOffset(v3 * 2.4, v3 * 2.4),
		ImageColor3 = color,
		ImageTransparency = 0.5,
		Visible = false,
		ZIndex = 5,
	})

	local frame = new("Frame", {
		Name = "Node" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(xOffset, 691),
		Size = UDim2.fromOffset(v3, v3),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, guiObject2)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, frame)
	local grad3 = grad(frame, rgb(88, 82, 150), rgb(42, 36, 94))
	local stroke = new(
		"UIStroke",
		{ Thickness = if flag then 3 else 2.5, Color = rgb(12, 10, 30), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
	local scale = new("UIScale", {}, frame)
	local num
	if flag then
		local result4 = img(guiObject2, v.Rays, {
			Name = "FinalRays",
			Position = UDim2.fromOffset(xOffset, 691),
			Size = UDim2.fromOffset(v3 * 2, v3 * 2),
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = color2,
			ImageTransparency = 0.6,
			ZIndex = 5,
		})
		anim(function(x) result4.Rotation = x * 16 % 360 end)
		img(frame, v.Gift, {
			Name = "Gift",
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromScale(0.86, 0.86),
			ZIndex = 9,
		})
		grad3.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color2),
			ColorSequenceKeypoint.new(0.5, color),
			ColorSequenceKeypoint.new(1, color3),
		})
	else
		num = label(frame, tostring(i), 18, { Name = "N", Size = UDim2.fromScale(1, 1), ZIndex = 9 }, 1.8)
	end
	local check = new("Frame", {
		Name = "Check",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Visible = false,
	}, frame)
	checkMark(check, v3, 10)
	list2[i] = { frame = frame, grad = grad3, stroke = stroke, num = num, check = check, scale = scale, glow = glow }
end

local colors = { rgb(160, 255, 110), rgb(34, 166, 58) }
local list3 = { rgb(104, 96, 190), rgb(46, 40, 112) }
local button = UIKit.Button(guiObject2, {
	name = "Claim", size = UDim2.fromOffset(372, 62), position = UDim2.fromOffset(980, 676), anchor = Vector2.new(0.5, 0.5),
	colors = colors, text = "CLAIM!", textSize = 34, z = 10, click = false,
})
button.label.RichText = true
local object21 = new("Frame", {
	Name = "Specular",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 11,
}, button.face)
corner(object21, 12)
local object22 = new("UIGradient", {
	Rotation = 22,
	Offset = Vector2.new(-1.3, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1),
		NumberSequenceKeypoint.new(0.48, 0.62), NumberSequenceKeypoint.new(0.5, 0.42), NumberSequenceKeypoint.new(0.52, 0.62), NumberSequenceKeypoint.new(0.58, 1),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object21)
local result4 = AttentionBadge.Attach(button.holder, { size = 40, position = UDim2.new(1, -6, 0, 2), z = 40 })
local guiObject6 = img(button.face, v.Lock, {
	Name = "Lock",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, -2),
	Size = UDim2.fromOffset(30, 30),
	ZIndex = 14,
	Visible = false,
})
local guiObject7 = new("Frame", {
	Name = "CoolBar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -7),
	Size = UDim2.new(1, -40, 0, 6),
	BackgroundColor3 = rgb(20, 16, 56),
	BorderSizePixel = 0,
	ZIndex = 14,
	Visible = false,
}, button.face)
round(guiObject7)
local object23 = new(
	"Frame",
	{ Size = UDim2.fromScale(0, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 15 },
	guiObject7
)
round(object23)
grad(object23, color2, color, nil, 0)

local debounce = false
local debounce2 = false
local lastKind = ""
local function setCardState(object, state: string)
	object.state = state
	local isLocked = state == "locked" or state == "soon"
	object.badge.Visible = isLocked or state == "claimed"
	object.badgeLock.Visible = isLocked
	object.badgeCheck.Visible = state == "claimed"
	object.timer.Visible = state == "next"
	object.glint.Visible = state == "available"
	object.sub.Visible = state ~= "next"
	local today = object.holder:FindFirstChild("Today")
	if today then
		today.Visible = state == "available"
		local rail = object.face.ClaimRail
		rail.BackgroundColor3 = if today.Visible then rgb(35,150,44) else rgb(26,20,42)
		rail.BackgroundTransparency = if today.Visible then .02 else .32
	end

	if state == "available" and not object.attn then
		local flag = object.day == TotalDays
		object.attn = AttentionBadge.Attach(object.face, {
			size = if flag then 46 else 38,
			position = if flag then UDim2.new(1, -24, 0, 24) else UDim2.new(1, -20, 0, 20),
			z = 80,
		})
	end
	if object.attn then object.attn.Set(state == "available") end
	for _, icon in ipairs(object.icons) do
		if not icon:GetAttribute("Silhouette") then icon.ImageTransparency = 0 end
	end
	if state ~= "available" and object.day ~= TotalDays then object.halo.ImageTransparency = 1 end

	local scale = if state == "available" then 1.04 else 1
	if object.state ~= object.holder:GetAttribute("Painted") and not debounce2 then
		object.holder:SetAttribute("Painted", object.state)
		tw(object.pop, 0.25, { Scale = scale }, Enum.EasingStyle.Back)
	end
end
local function paint()
	local claimed2 = claimed()
	local v = claimed2 + 1
	local seconds = timeLeft()
	local isReady = DailyRewardConfig.LastDay() >= v and DailyRewardConfig.IsReady(v)
	local v3, v4, v5 = page()
	local TotalDays2 = if v3 then TotalDays else 0
	local v6 = if v3 then TotalDays2 + v4 + 1 else v
	for i, value in pairs(valuesByKey) do
		local visible = (i > TotalDays) == v3
		if value.holder.Visible ~= visible then value.holder.Visible = visible end
		if visible then
			local difference = i - TotalDays2

			local state = difference <= v4 and "claimed"
				or difference == v4 + 1 and isReady and seconds <= 0 and "available"
				or difference == v4 + 1 and isReady and "next"
				or not DailyRewardConfig.IsReady(i) and "soon"
				or "locked"

			setCardState(value, state)
			if state == "next" then
				value.timerText.Text = hms(seconds)
			end
			if i ~= TotalDays then
				local text, v7 = amountText(i)
				value.amount.Text = text
				value.sub.Text = if state=="available" then "CLAIM!" elseif state=="claimed" then "CLAIMED" else v7
				value.sub.TextColor3 = if state=="available" then white elseif state == "claimed" then rgb(170, 255, 140) else value.theme.accent
				fitText(value.amount, value.w - 20, 30, 18)
				fitText(value.sub, value.w - 16, math.floor(lastClamped * 15), 10)
			else
				value.sub.Text = "CLAIMED"
				value.sub.Visible = state == "claimed"
				if value.refreshBenefit then value.refreshBenefit() end
			end
		end
	end
	if v3 then
		guiObject5.Text = (if v5 > 0 then "WEEK 2  -  ROUND " .. v5 + 1 else "WEEK 2") .. "   " .. v4 .. " / "
			.. continuationLength
	else
		if claimed2 >= TotalDays then
			guiObject5.Text = "ALL " .. TotalDays .. " REWARDS CLAIMED"
		else
			guiObject5.Text = "PROGRESS   " .. claimed2 .. " / " .. TotalDays
		end
	end

	local v7 = v4 + 1
	local xScale = if v4 <= 0 then 0 else math.clamp((v4 - 1) / (TotalDays - 1), 0, 1)
	if not debounce2 then instance4.Size = UDim2.fromScale(xScale, 1) end
	for i, item in ipairs(list2) do
		local flag = i == TotalDays
		item.check.Visible = i <= v4
		if item.num then
			item.num.Visible = i > v4
			local text = tostring(TotalDays2 + i)
			if item.num.Text ~= text then item.num.Text = text end
		end
		local gift = item.frame:FindFirstChild("Gift")
		if gift then gift.Visible = i > v4 end
		if i <= v4 then
			item.grad.Color = ColorSequence.new(rgb(150, 250, 110), rgb(36, 164, 60))
			item.stroke.Color = rgb(8, 60, 24)
			item.glow.Visible = false
		elseif i == v7 then
			item.grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color2),
				ColorSequenceKeypoint.new(0.5, color),
				ColorSequenceKeypoint.new(1, color3),
			})
			item.stroke.Color = rgb(96, 46, 6)
			item.glow.ImageColor3 = color
			item.glow.Visible = true
		elseif flag then
			item.grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color2),
				ColorSequenceKeypoint.new(0.5, color),
				ColorSequenceKeypoint.new(1, color3),
			})
			item.stroke.Color = rgb(96, 46, 6)
			item.glow.ImageColor3 = color
			item.glow.ImageTransparency = 0.65
			item.glow.Visible = true
		else
			item.grad.Color = ColorSequence.new(rgb(88, 82, 150), rgb(42, 36, 94))
			item.stroke.Color = rgb(12, 10, 30)
			item.glow.Visible = false
		end
		if item.num then item.num.TextTransparency = if i > v7 then 0.3 else 0 end
	end
	local kind

	if claimed() >= DailyRewardConfig.LastDay() then
		kind = "done"
		button.setText("ALL CLAIMED!")
		guiObject4.Text = "CALENDAR COMPLETE!"
	elseif not isReady then
		kind = "soon"
		button.setText("DAY " .. v6 .. " REVEALED SOON")
		guiObject4.Text = "DAY " .. v6 .. " REVEALED SOON"
	elseif seconds > 0 then
		kind = "wait"
		button.setText('<font size="18" color="#D8D0FF">NEXT IN</font>  ' .. hms(seconds))
		guiObject4.Text = "NEXT  " .. hms(seconds)

		object23.Size = UDim2.fromScale(math.clamp(1 - seconds / DailyRewardConfig.Cooldown, 0, 1), 1)
	else
		kind = "claim"
		button.setText("CLAIM DAY " .. v6 .. "!")
		guiObject4.Text = "REWARD READY!"
	end
	if kind ~= lastKind then
		lastKind = kind
		button.setColors(if kind == "claim" then colors else list3)
		button.holder:SetAttribute("Locked", kind ~= "claim")
		guiObject6.Visible = kind ~= "claim"
		guiObject7.Visible = kind == "wait"
		result4.Set(kind == "claim")
		button.label.Position = if kind == "claim" then UDim2.fromOffset(0, 0) else UDim2.fromOffset(22, -2)
		if kind == "claim" then
			grad2.Color = ColorSequence.new(rgb(150, 250, 110), rgb(34, 150, 56))
			object13.Color = rgb(8, 60, 24)
			guiObject3.BackgroundColor3 = white
		else
			grad2.Color = ColorSequence.new(rgb(70, 62, 140), rgb(30, 24, 74))
			object13.Color = rgb(110, 60, 10)
			guiObject3.BackgroundColor3 = if kind == "done" then rgb(140, 255, 120) else color
		end
	end
end

local renderSteppedConnection
local lastTime = os.clock()
local lastValue = -1
local function step(dt: number)
	local elapsed = os.clock() - lastTime
	for _, item in ipairs(list) do
		item(elapsed, dt)
	end
	local reducedMotion2 = reducedMotion()
	for _, value in pairs(valuesByKey) do
		if value.state == "available" then
			local v = math.sin(elapsed * 2.4) * 0.5 + 0.5
			value.halo.ImageTransparency = (1 - v) * 0.35 + 0.25
			value.glintG.Rotation = elapsed * 100 % 360
		end
	end
	local _, v = page()
	local v3 = v + 1
	local item = list2[v3]
	if item and v3 <= TotalDays then
		item.glow.ImageTransparency = (0.5 - math.sin(elapsed * 2.8) * 0.5) * 0.45 + 0.25
	end
	guiObject3.BackgroundTransparency = if reducedMotion2 then 0 else (math.sin(elapsed * 3.6) * 0.5 + 0.5) * 0.35
	if lastKind == "claim" then
		local v4 = elapsed % 3.2 / 1.1
		object22.Offset = Vector2.new(if v4 < 1 then -1.3 + v4 * 2.6 else 1.3, 0)
	else
		object22.Offset = Vector2.new(1.3, 0)
	end
	local rounded = math.floor(serverNow())
	if rounded ~= lastValue then
		lastValue = rounded
		paint()
	end
end

local function fit()
	local absoluteSize = gui.AbsoluteSize
	if absoluteSize.X < 2 or absoluteSize.Y < 2 then return end

	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled or absoluteSize.Y < 520

	local scale = math.min(
		absoluteSize.X * 0.97 / 1240,
		absoluteSize.Y * MenuMotion.DesktopFrac(absoluteSize.Y, 0.68, 0.98) / 780
	)
	object.Scale = math.clamp(scale, if v then 0.34 else 0.45, 1.15)

	local clamped = math.clamp(10.5 / (16 * object.Scale), 1, 1.45)
	if math.abs(clamped - lastClamped) > 0.01 then
		lastClamped = clamped
		for _, guiObject in ipairs(guiObjects) do
			local guiObject8 = guiObject[1]
			if guiObject8.Parent then
				guiObject8.TextSize = math.floor(guiObject[2] * lastClamped + 0.5)
			end
		end
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local function sceneBusy(): boolean
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	if throwMode ~= nil and throwMode ~= "idle" then return true end
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("InThrowCinematic") == true then
		return true
	end
	local success, result = pcall(NotificationQueue.Free, { ignoreTutorial = true, ignoreCatch = true })
	if success and not result then
		for _, childName in ipairs(NotificationQueue.MENUS) do
			local screenGui = PlayerGui:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return false end
		end
		return LocalPlayer:GetAttribute("DataLoaded") == true
	end
	return false
end

local count = 0
local function refreshState()
	task.spawn(function()
		local success, result = pcall(function() return DailyReward:InvokeServer("State") end)
		if success and type(result) == "table" and result.ok and type(result.money) == "table" then
			for k, v in pairs(result.money) do
				if tonumber(k) and type(v) == "number" then dict[tonumber(k)] = v end
			end
			if debounce then paint() end
		end
	end)
end

local fn
local function openMenu(): boolean
	if debounce then return true end
	if LocalPlayer:GetAttribute("DataLoaded") ~= true or sceneBusy() then return false end
	if fn then fn() end
	debounce = true
	MenuMotion.Opened("Daily")
	count += 1
	table.clear(dict)
	refreshState()
	UIFeedback.Open()
	pcall(function() UIFeedback.Focus(true) end)
	lastKind = ""
	paint()
	gui.Enabled = true
	fit()
	task.defer(fit)
	reducedMotion()
	MenuMotion.PlayOpen(instance3, guiObject)

	for _, value in pairs(valuesByKey) do
		value.pop.Scale = if value.state == "available" then 1.04 else 1
	end
	for _, item in ipairs(list2) do
		item.scale.Scale = 1
	end
	lastTime = os.clock()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	renderSteppedConnection = RunService.RenderStepped:Connect(step)
	pcall(function() UIFeedback.PopText(gui, 0.36) end)
	return true
end
local function closeMenu()
	if not debounce then return end
	debounce = false
	MenuMotion.Closed("Daily")
	UIFeedback.Close()
	pcall(function() UIFeedback.Focus(false) end)
	count += 1
	local thisCount = count
	MenuMotion.PlayClose(instance3, guiObject, function()
		if count == thisCount and not debounce then
			gui.Enabled = false
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end
	end)
end

local function flyHome()
	if not debounce then return end
	local foundGuiObject
	for _, guiObject8 in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetDescendants()) do
		if
			guiObject8.Name == "Daily"
			and guiObject8:IsA("GuiObject")
			and not guiObject8:IsDescendantOf(gui)
			and guiObject8.AbsoluteSize.X > 20
			and guiObject8.AbsolutePosition.Y < 80
		then
			foundGuiObject = guiObject8
			break
		end
	end

	if reducedMotion() or not foundGuiObject then
		closeMenu()
	else
		debounce = false
		MenuMotion.Closed("Daily")
		pcall(function() UIFeedback.Focus(false) end)
		count += 1
		local thisCount = count
		local tweens = {}
		local udim = UDim2.fromScale(0.5, 0.5)
		local function rest()
			fn = nil
			for _, tween in ipairs(tweens) do
				tween:Cancel()
			end
			instance2.Position, instance2.Rotation, guiObject.GroupTransparency, instance3.Scale = udim, 0, 0, 1
		end
		fn = rest
		local function go(instance, duration: number, goal, easingStyle, p)
			local tween = game:GetService("TweenService")
				:Create(instance, TweenInfo.new(duration, easingStyle, p or Enum.EasingDirection.Out), goal)
			table.insert(tweens, tween)
			tween:Play()
		end
		go(instance3, 0.14, { Scale = 1.045 }, Enum.EasingStyle.Quad)
		task.wait(0.14)
		if count ~= thisCount then return end
		UIFeedback.Close()
		local offset = foundGuiObject.AbsolutePosition + foundGuiObject.AbsoluteSize / 2 - gui.AbsolutePosition
		go(
			instance2,
			0.46,
			{ Position = UDim2.fromOffset(offset.X, offset.Y), Rotation = -7 },
			Enum.EasingStyle.Cubic,
			Enum.EasingDirection.In
		)
		go(instance3, 0.46, { Scale = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.3)
		if count ~= thisCount then return end
		go(guiObject, 0.16, { GroupTransparency = 1 }, Enum.EasingStyle.Linear)
		task.wait(0.17)
		if count ~= thisCount then return end
		gui.Enabled = false
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		rest()

		local instance = foundGuiObject:FindFirstChildOfClass("UIScale")
		local flag = instance == nil
		instance = instance or new("UIScale", { Scale = 1 }, foundGuiObject)
		local scale = if flag then 1 else instance.Scale
		instance.Scale = scale * 1.22
		tw(instance, 0.42, { Scale = scale }, Enum.EasingStyle.Back)
		if flag then task.delay(0.5, function() instance:Destroy() end) end
		local guiObject8 = new(
			"ScreenGui",
			{ Name = "DailyCatch", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60 },
			LocalPlayer.PlayerGui
		)
		local offset2 = foundGuiObject.AbsolutePosition + foundGuiObject.AbsoluteSize / 2 - guiObject8.AbsolutePosition
		for i = 1, 9 do
			local angle = i / 9 * math.pi * 2
			local instance5 = img(guiObject8, v.Sparkle, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(offset2.X, offset2.Y),
				Size = UDim2.fromOffset(26, 26),
				ImageColor3 = if i % 2 == 0 then color else white,
				ZIndex = 5,
			})
			tw(instance5, 0.5, {
				Position = UDim2.fromOffset(offset2.X + math.cos(angle) * 58, offset2.Y + math.sin(angle) * 40),
				Size = UDim2.fromOffset(6, 6),
				ImageTransparency = 1,
				Rotation = 160,
			}, Enum.EasingStyle.Quad)
		end
		task.delay(0.55, function() guiObject8:Destroy() end)
	end
end

result3.hit.Activated:Connect(function() closeMenu() end)
MenuMotion.Register("Daily", {
	gui = gui,
	close = function() closeMenu() end,
	canDismiss = function(): boolean return not debounce2 end,
})
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then closeMenu() end
end)
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(function()
	if LocalPlayer:GetAttribute("InThrowCinematic") == true then closeMenu() end
end)

local function itemLine(data)
	if data.Kind == "Money" then
		return v.CashBig, "+$" .. abbr(tonumber(data.Amount) or 0)
	elseif data.Kind == "Boost" then
		local rounded = math.floor((tonumber(data.Seconds) or 0) / 60)
		local v3
		if data.Boost == "Luck" then
			v3 = v.PotionLuck
		elseif data.Boost == "Money" then
			v3 = v.PotionMoney
		else
			v3 = v.PotionPower
		end
		local text = data.Boost == "Luck" and "x2 LUCK" or data.Boost == "Money" and "x2 CASH" or "x2 POWER"
		return v3, text .. "  " .. rounded .. " MIN"
	elseif data.Kind == "VoidCharge" then
		local count = tonumber(data.Count) or 1
		return v.Void, "+" .. count .. (count > 1 and " VOID SPEARS" or " VOID SPEAR")
	elseif data.Kind == "Creature" then
		return v.Egg, "EXCLUSIVE CREATURE!"
	elseif data.Kind == "Spear" then
		return v.Twins, "ELEMENTAL TWINS!"
	end
	return v.Gift, "REWARD!"
end

local function celebrate(day: number, list)
	day = DailyRewardConfig.TemplateDay(day)
	local value = valuesByKey[day]
	if not value then return end
	local v3 = if day > TotalDays then day - TotalDays else day
	local reducedMotion2 = reducedMotion()
	local theme = value.theme
	UIFeedback.Play("Popup")
	local instance = new("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 40,
	}, value.face)
	corner(instance, 20)
	tw(instance, 0.5, { BackgroundTransparency = 1 })
	task.delay(0.55, function() instance:Destroy() end)
	if not reducedMotion2 then
		value.pop.Scale = 1.16
		tw(value.pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		value.holder:SetAttribute("Painted", "claimed")
	end

	local vector = (value.holder.AbsolutePosition - guiObject2.AbsolutePosition + value.holder.AbsoluteSize / 2)
		/ math.max(object.Scale * instance3.Scale, 0.01)
	if not reducedMotion2 then
		for i = 1, 18 do
			local instance5 = img(guiObject2, v.Sparkle, {
				Position = UDim2.fromScale(vector.X / 1200, vector.Y / 744),
				Size = UDim2.fromOffset(44, 44),
				ImageColor3 = if i % 3 == 0 then color else theme.glow,
				ZIndex = 60,
				Rotation = math.random(0, 90),
			})
			local angle = i / 18 * math.pi * 2 + math.random() * 0.3
			local v4 = 130 + math.random() * 120
			tw(instance5, 0.7, {
				Position = UDim2.fromScale(
					(vector.X + math.cos(angle) * v4) / 1200,
					(vector.Y + math.sin(angle) * v4) / 744
				),
				Size = UDim2.fromOffset(8, 8),
				ImageTransparency = 1,
				Rotation = instance5.Rotation + 200,
			}, Enum.EasingStyle.Quad)
			task.delay(0.75, function() instance5:Destroy() end)
		end
	end

	local xScale = math.clamp((v3 - 1) / (TotalDays - 1), 0, 1)
	tw(instance4, if reducedMotion2 then 0.05 else 0.6, { Size = UDim2.fromScale(xScale, 1) }, Enum.EasingStyle.Quint)
	local item = list2[v3]
	if item and not reducedMotion2 then
		task.delay(0.45, function()
			item.scale.Scale = 1.5
			tw(item.scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end

	local instance5 = new(
		"Frame",
		{
			Name = "Showcase",
			Position = UDim2.fromOffset(8, 78),
			Size = UDim2.new(1, -16, 1, -86),
			BackgroundColor3 = rgb(28, 20, 76),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 50,
			Active = true,
		},
		guiObject2
	)
	corner(instance5, 22)
	grad(instance5, rgb(60, 44, 140), rgb(30, 20, 84), rgb(16, 10, 50))
	tw(instance5, 0.22, { BackgroundTransparency = 0.04 })
	local object24 = new("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromOffset(620, 460),
		BackgroundTransparency = 1,
		ZIndex = 51,
	}, instance5)
	local instance6 = new("UIScale", { Scale = 0.2 }, object24)
	local result = img(object24, v.Rays, {
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(680, 680),
		ScaleType = Enum.ScaleType.Stretch,
		ImageColor3 = theme.glow,
		ImageTransparency = 0.4,
		ZIndex = 51,
	})
	img(object24, v.Glow, {
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(460, 460),
		ImageColor3 = theme.top,
		ImageTransparency = 0.2,
		ZIndex = 52,
	})
	local len = math.max(1, #list)
	for i, item2 in ipairs(list) do
		local image, text = itemLine(item2)
		if len >= 3 then
			local xScale2 = (i - (len + 1) / 2) * (0.66 / (len - 1)) + 0.5
			local match, match2 = string.match(text, "^(.-)%s%s(.+)$")
			local result5 = img(object24, image, {
				Position = UDim2.fromScale(xScale2, 0.42),
				Size = UDim2.fromOffset(180, 180),
				ZIndex = 54,
			})
			if not reducedMotion2 then
				local instance7 = new("UIScale", { Scale = 0 }, result5)
				task.delay(
					(i - 1) * 0.12 + 0.12,
					function()
						tw(instance7, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
					end
				)
			end
			local label3 = label(object24, match or text, 34, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(xScale2, 0, 0.66, 0),
				Size = UDim2.fromOffset(196, 42),
				ZIndex = 55,
			}, 3.2)
			grad(
				label3,
				white,
				if item2.Boost == "Luck" then rgb(150, 255, 160) elseif item2.Boost == "Money" then rgb(255, 226, 110) else rgb(255, 184, 90)
			)
			if match2 then
				label(object24, match2, 22, {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(xScale2, 0, 0.66, 44),
					Size = UDim2.fromOffset(196, 26),
					ZIndex = 55,
					TextColor3 = rgb(226, 220, 255),
				}, 2)
			end
		else
			local xScale2 = if len > 1 then (if i == 1 then 0.3 else 0.7) else 0.5
			img(object24, image, {
				Position = UDim2.fromScale(xScale2, 0.4),
				Size = UDim2.fromOffset(if len > 1 then 210 else 260, if len > 1 then 210 else 260),
				ZIndex = 54,
			})
			local label3 = label(object24, text, if len > 1 then 36 else 50, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(xScale2, 0, 0.74, 0),
				Size = UDim2.fromOffset(if len > 1 then 300 else 560, 56),
				ZIndex = 55,
			}, 3.4)
			grad(label3, white, if item2.Kind == "Money" then rgb(150, 255, 110) else color)
		end
	end
	if len >= 3 then
		local label3 = label(object24, "x2 BUNDLE", 30, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 30),
			Size = UDim2.fromOffset(300, 36),
			ZIndex = 55,
		}, 2.6)
		grad(label3, rgb(220, 250, 255), rgb(120, 220, 255))
	end
	local label3 = label(object24, "DAY " .. day .. " CLAIMED!", 46, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -28),
		Size = UDim2.fromOffset(560, 52),
		ZIndex = 55,
	}, 3.4)
	grad(label3, rgb(255, 255, 230), color)
	tw(instance6, if reducedMotion2 then 0.05 else 0.48, { Scale = 1 }, Enum.EasingStyle.Back)
	local flag = false
	for _, item2 in ipairs(list) do
		if item2.Kind == "Money" or item2.Kind == "VoidCharge" then flag = true end
	end
	task.delay(0.25, function() UIFeedback.Play(flag and "Purchase" or "Upgrade") end)
	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		result.Rotation += dt * 36
	end)
	task.wait(0.95)
	tw(instance6, 0.26, { Scale = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw(instance5, 0.26, { BackgroundTransparency = 1 })
	task.wait(0.27)
	renderSteppedConnection:Disconnect()
	instance5:Destroy()
	paint()
	if not reducedMotion2 then
		local uiScale = value.badge:FindFirstChildOfClass("UIScale") or new("UIScale", {}, value.badge)
		uiScale.Scale = 2.4
		tw(uiScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	UIFeedback.Play("Click")
end

local function claim()
	if debounce2 or not debounce then return end
	if not claimableNow() then
		UIFeedback.Error()
		return
	end
	debounce2 = true
	local v = claimed() + 1
	local success, result = pcall(function() return DailyReward:InvokeServer("Claim", v) end)
	if success and type(result) == "table" and result.ok then
		UIFeedback.Play("Click")
		local startTime = os.clock()
		while claimed() < (tonumber(result.day) or v) and os.clock() - startTime < 2 do
			task.wait()
		end
		celebrate(tonumber(result.day) or v, type(result.items) == "table" and result.items or {})
		local thisCount = count
		task.delay(0.22, function()
			if debounce and count == thisCount and not debounce2 then flyHome() end
		end)
	else
		local msg
		if success and type(result) == "table" and result.msg then
			msg = tostring(result.msg)
		else
			msg = "Couldn't reach the server, try again."
		end
		if not success or type(result) ~= "table" or result.reason ~= "busy" then
			UIFeedback.Error()
			NoticeBanner.Show("DAILY REWARD", msg, "warn", 3)
		end
		paint()
	end
	debounce2 = false
end
button.hit.Activated:Connect(function()
	if button.holder:GetAttribute("Locked") then
		UIFeedback.Error()
		return
	end
	task.spawn(claim)
end)
for _, value in pairs(valuesByKey) do
	local guiObject8 = new("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 45,
	}, value.holder)
	guiObject8:SetAttribute("NoUIFeedback", true)
	guiObject8.Activated:Connect(function()
		if value.state == "available" then task.spawn(claim) end
	end)
end

local function publishClaimable()
	local dailyClaimable = claimableNow()
	if LocalPlayer:GetAttribute("DailyClaimable") ~= dailyClaimable then
		LocalPlayer:SetAttribute("DailyClaimable", dailyClaimable)
	end
end
task.spawn(function()
	while true do
		publishClaimable()

		task.wait(1)
	end
end)
for _, attributeName in ipairs({ "DailyClaimed", "DailyNextAt", "DataLoaded", "DailyClockOffset" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		publishClaimable()
		if debounce then paint() end
	end)
end

local object24 = new("BindableFunction", { Name = "DailyRewardsApi" }, script)
function object24.OnInvoke(kind: string, p, p2)
	if kind == "PreviewCelebrate" and RunService:IsStudio() then
		task.spawn(celebrate, p, p2)
		return true
	end
	if kind == "Toggle" then
		if debounce then
			closeMenu()
		else
			openMenu()
		end
	elseif kind == "Open" then
		openMenu()
	elseif kind == "Close" then
		closeMenu()
	end
	return debounce
end

local lastTime2
local flag = false
local startTime
local startTime2
local lastTime3 = os.clock()
local lastTutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
local dailyAutoSeenSet = {}
local v3

LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
	if LocalPlayer:GetAttribute("DataLoaded") == true then lastTime2 = os.clock() end
end)
if LocalPlayer:GetAttribute("DataLoaded") == true then lastTime2 = os.clock() end
LocalPlayer:GetAttributeChangedSignal("WelcomeBackBusy"):Connect(function()
	if LocalPlayer:GetAttribute("WelcomeBackBusy") == true then
		flag = true
	else
		startTime = os.clock()
	end
end)
LocalPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(function()
	local tutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0
	if tutorialStep ~= lastTutorialStep then
		if tutorialStep <= 0 and lastTutorialStep > 0 then startTime2 = os.clock() end
		lastTutorialStep = tutorialStep
		lastTime3 = os.clock()
	end
end)

local function tutorialSafe(): boolean
	local tutorialStep = tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0

	if tutorialStep <= 0 then
		return startTime2 == nil or os.clock() - startTime2 > 7.5 and not NotificationQueue.PostTutorialQuiet()
	end
	if tutorialStep == 1 or tutorialStep == 2 then return false end
	if os.clock() - lastTime3 < 120 then return false end
	return true
end

local function safeNow(): boolean
	if LocalPlayer:GetAttribute("DataLoaded") ~= true or not lastTime2 then return false end
	if os.clock() - lastTime2 < 5 then return false end
	if LocalPlayer:GetAttribute("WelcomeBackBusy") == true then return false end
	if type(LocalPlayer:GetAttribute("OfflinePending")) == "string" and not flag and os.clock() - lastTime2 < 25 then
		return false
	end
	if startTime and os.clock() - startTime < 2 then return false end
	local offlineCashGui = PlayerGui:FindFirstChild("OfflineCashGui")
	if offlineCashGui and offlineCashGui:IsA("ScreenGui") and offlineCashGui.Enabled then
		return false
	end
	local success, result = pcall(NotificationQueue.Free, { ignoreTutorial = true })
	if not success or not result then return false end
	if NotificationQueue.Current() ~= nil then return false end
	if LocalPlayer:GetAttribute("IsTraining") == true then return false end
	local carriedPetUid = LocalPlayer:GetAttribute("CarriedPetUid")
	if type(carriedPetUid) == "string" and carriedPetUid ~= "" then return false end
	local creaturePanelGui = PlayerGui:FindFirstChild("CreaturePanelGui")
	if creaturePanelGui and creaturePanelGui:IsA("ScreenGui") and creaturePanelGui.Enabled then
		return false
	end
	if not tutorialSafe() then return false end
	return true
end

task.spawn(function()
	while true do
		task.wait(0.25)
		local dailyAutoSeen = claimed()
		local v = (LocalPlayer:GetAttribute("DailyAutoOK") == true or startTime2 ~= nil)
			and claimableNow()
			and not debounce
			and LocalPlayer:GetAttribute("DailyAutoSeen") ~= dailyAutoSeen
			and not dailyAutoSeenSet[dailyAutoSeen]
		if not v then
			v3 = nil
		elseif safeNow() then
			v3 = v3 or os.clock()
			local v4 = if startTime2 and os.clock() - startTime2 < 20 then 0.6 else 1.5
			if not (os.clock() - v3 < v4) then
				dailyAutoSeenSet[dailyAutoSeen] = true
				if openMenu() then
					task.spawn(function()
						pcall(function() DailyReward:InvokeServer("AutoSeen", dailyAutoSeen) end)
					end)
				else
					dailyAutoSeenSet[dailyAutoSeen] = nil
				end
				v3 = nil
			end
		else
			v3 = nil
		end
	end
end)