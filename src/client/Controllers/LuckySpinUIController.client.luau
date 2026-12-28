local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local LuckySpin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("LuckySpin")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(22, 10, 34)
local color2 = Color3.fromRGB(255, 244, 160)
local color3 = Color3.fromRGB(246, 168, 18)
do
	local _ = {
		Wedge = "rbxassetid://75478147926156",
		Rays = "rbxassetid://100103109837172",
		Rim = "rbxassetid://83236942603963",
		Gem = "rbxassetid://90671030554233",
		Pointer = "rbxassetid://75267691021816",
		Ribbon = "rbxassetid://74206276296919",
		Crown = "rbxassetid://126541707285107",
		Pedestal = "rbxassetid://136861642174535",
		Crystal = "rbxassetid://90681630458405",
		Swirl = "rbxassetid://127169572471371",
	}
end

do
	local _ = {
		Tick = "rbxassetid://15675032796",
		Whoosh = "rbxassetid://9120711836",
		Stop = "rbxassetid://9116713055",
		Win = "rbxassetid://9116394876",
		Special = "rbxassetid://1846631123",
		Jackpot = "rbxassetid://1842131508",
		Sparkle = "rbxassetid://9125646918",
	}
end
local Abbreviate = NumberFormat.Abbreviate

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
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
local function corner(frame, offset: number)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, frame)
end
local function stroke(frame, thickness: number, color4: Color3?)
	return new(
		"UIStroke",
		{ Thickness = thickness, Color = color4 or color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
end
local function vgrad(frame, color: Color3, color4: Color3)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color, color4) }, frame)
end
local function text(parent, text2: string, textSize: number, options)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text2,
		TextSize = textSize,
		TextColor3 = white,
		Size = UDim2.fromScale(1, 1),
	}, parent)
	new(
		"UIStroke",
		{ Thickness = math.max(2, textSize / 9), Color = color, LineJoinMode = Enum.LineJoinMode.Round },
		textLabel
	)
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	return textLabel
end
local function img(parent, image: string, options)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = image,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, parent)
	for k, option in pairs(options or {}) do
		imageLabel[k] = option
	end
	return imageLabel
end
local function reduced()
	return GuiService.ReducedMotionEnabled
end
local function iconId(icon: string)
	if icon == "PowerBig" then return LuckySpinConfig.Icons.Power end
	return LuckySpinConfig.Icons[icon] or HudAssets.Icons.Cash
end
local function notice(p: string)
	local noticeBanner = Shared:FindFirstChild("NoticeBanner")
	if noticeBanner then pcall(function() require(noticeBanner).Show(p, nil, "info", 2.5) end) end
end

local folder = new("Folder", { Name = "LuckySpinUISfx" }, SoundService)
local UISounds = SoundService:FindFirstChild("UISounds")
local function snd(soundId: string, p: number)
	local sound = new("Sound", { SoundId = soundId, Volume = p, SoundGroup = UISounds }, folder)
	sound:SetAttribute("BaseVolume", p)
	return sound
end
local function play(instance, playbackSpeed: number?)
	local enabled = UIFeedback.Enabled ~= false
	local volume = tonumber(UIFeedback.Volume) or 1
	instance.Volume = instance:GetAttribute("BaseVolume") * (if enabled then volume else 0)
	instance.PlaybackSpeed = playbackSpeed or 1
	instance.TimePosition = 0
	instance:Play()
end
local entries = {}
for i = 1, 6 do
	entries[i] = snd("rbxassetid://15675032796", 0.34)
end
local sound = snd("rbxassetid://9120711836", 0.5)
local sound2 = snd("rbxassetid://9116713055", 0.42)
local sound3 = snd("rbxassetid://9116394876", 0.5)
local sound4 = snd("rbxassetid://1846631123", 0.55)
local sound5 = snd("rbxassetid://1842131508", 0.6)
local sound6 = snd("rbxassetid://9125646918", 0.4)

local gui = new("ScreenGui", {
	Name = "LuckySpinGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 8,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))
local textButton = new("TextButton", {
	Name = "Dim",
	Text = "",
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(12, 4, 24),
	BackgroundTransparency = 0.56,
	ZIndex = 1,
}, gui)
textButton:SetAttribute("NoUIFeedback", true)

img(textButton, ShopFxAssets.Glow, {
	ImageColor3 = Color3.fromRGB(150, 70, 255),
	ImageTransparency = 0.72,
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.1, 1.4),
	ScaleType = Enum.ScaleType.Stretch,
	ZIndex = 1,
})

local frame = new(
	"Frame",
	{ Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 },
	gui
)
local frame2 = new(
	"Frame",
	{ Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 },
	frame
)
local state = { full = 1000, compact = 834 }

local paidSales = LuckySpinConfig.PaidSales ~= false
if not paidSales then state.full = 920 end

local frame3 = new("Frame", {
	Name = "Column",
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(820, state.full),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame2)
local uiScale = new("UIScale", {}, frame3)
local frame4 = new("Frame", {
	Name = "Pop",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame3)
local uiScale2 = new("UIScale", {}, frame4)

local frame5 = new("Frame", {
	Name = "SideR",
	AnchorPoint = Vector2.new(1, 0),
	Size = UDim2.fromOffset(440, 236),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame2)
local uiScale3 = new("UIScale", {}, frame5)
local frame6 = new("Frame", {
	Name = "Pop",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame5)
local uiScale4 = new("UIScale", {}, frame6)
local frame7 = new("Frame", {
	Name = "SideL",
	AnchorPoint = Vector2.new(0, 0.5),
	Size = UDim2.fromOffset(420, if paidSales then 410 else 250),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 2,
}, frame2)
local uiScale5 = new("UIScale", {}, frame7)

local frame8 = new("Frame", {
	Name = "WheelGroup",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(410, 424),
	Size = UDim2.fromOffset(680, 680),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, frame4)
new("UIScale", {
	Scale = 300 / 255,
}, frame8)
local imageLabel = img(frame8, ShopFxAssets.Glow, {
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.55, 1.55),
	ImageColor3 = Color3.fromRGB(190, 110, 255),
	ImageTransparency = 0.5,
	ZIndex = 3,
})
local imageLabel2 = img(frame8, ShopFxAssets.Rays, {
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.5, 1.5),
	ImageColor3 = Color3.fromRGB(255, 220, 140),
	ImageTransparency = 0.86,
	ZIndex = 3,
})
local imageLabel3 = img(frame8, "rbxassetid://127169572471371", {
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.16, 1.16),
	ImageTransparency = 0.15,
	ZIndex = 3,
})
corner(new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 14),
	Size = UDim2.fromScale(0.93, 0.93),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.5,
	ZIndex = 3,
}, frame8), 999)

local frame9 = new("Frame", {
	Name = "WheelRot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, frame8)
local step2 = 360 / LuckySpinConfig.SegmentCount

local list = {}
local uiGradient
for i, slice in ipairs(LuckySpinConfig.Slices) do
	local rotation = (slice.Segment - 1) * step2
	local wedge = img(frame9, "rbxassetid://75478147926156", {
		Name = "Wedge" .. i,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Rotation = rotation,
		ImageColor3 = slice.Color,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 4,
	})
	if slice.Kind == "Jackpot" then
		img(frame9, "rbxassetid://100103109837172", {
			Name = "JackpotRays",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Rotation = rotation,
			ImageColor3 = Color3.fromRGB(255, 250, 215),
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 5,
		})

		local imageLabel4 = img(frame9, "rbxassetid://75478147926156", {
			Name = "JackpotShine",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Rotation = rotation,
			ImageColor3 = Color3.fromRGB(255, 252, 230),
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 6,
		})
		uiGradient = new("UIGradient", {
			Rotation = 25,
			Offset = Vector2.new(-1, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.42, 1),
				NumberSequenceKeypoint.new(0.5, 0.5),
				NumberSequenceKeypoint.new(0.58, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, imageLabel4)
	end

	local flash = img(frame9, "rbxassetid://75478147926156", {
		Name = "Flash" .. i,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Rotation = rotation,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 6,
	})
	local angle = math.rad(rotation)
	local holder = new("Frame", {
		Name = "Slice" .. i, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 140),
		Position = UDim2.new(0.5, math.sin(angle) * 168.64, 0.5, -math.cos(angle) * 168.64), Rotation = rotation,
		ZIndex = 8,
	}, frame9)
	local frame10 = new("Frame", {
		Name = "IconBox",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, 44),
		Size = UDim2.fromOffset(92, 92),
		ZIndex = 8,
	}, holder)
	local iconScale = new("UIScale", {}, frame10)
	local icon

	if slice.Icon == "PowerBig" then
		img(frame10, iconId("Power"), {
			Position = UDim2.new(0.5, -17, 0.5, 4),
			Size = UDim2.fromOffset(74, 74),
			Rotation = -14,
			ZIndex = 8,
		})
		icon = img(frame10, iconId("Power"), {
			Position = UDim2.new(0.5, 17, 0.5, -4),
			Size = UDim2.fromOffset(78, 78),
			Rotation = 12,
			ZIndex = 9,
		})
	elseif slice.Kind == "Jackpot" then
		img(frame10, ShopFxAssets.Glow, {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(170, 170),
			ImageColor3 = Color3.fromRGB(255, 236, 150),
			ImageTransparency = 0.2,
			ZIndex = 8,
		})
		local frame11 = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(104, 104),
			BackgroundColor3 = white,
			ZIndex = 8,
		}, frame10)
		corner(frame11, 52)
		vgrad(frame11, Color3.fromRGB(96, 40, 160), Color3.fromRGB(36, 10, 66))
		new("UIStroke", { Thickness = 4, Color = Color3.fromRGB(255, 214, 90) }, frame11)
		icon = img(frame10, iconId(slice.Icon), {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(112, 112),
			ZIndex = 9,
		})
	else
		icon = img(frame10, iconId(slice.Icon), {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(if slice.Kind == "Cash" then 96 else 86, if slice.Kind == "Cash" then 96 else 86),
			ZIndex = 9,
		})
	end
	local short = slice.Short
	local flag = #short > 6 and short:find(" ") ~= nil
	if flag then short = short:gsub(" ", "\n", 1) end
	local textLabel = text(holder, short, if slice.Kind == "Jackpot" then 30 else 25, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 86),
		Size = UDim2.fromOffset(150, if flag then 52 else 30),
		LineHeight = 0.85,
		ZIndex = 10,
	})

	if slice.Kind == "Jackpot" then
		vgrad(textLabel, color2, Color3.fromRGB(255, 150, 30))

		textLabel:FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(90, 30, 0)
	end
	table.insert(list, { holder = holder, icon = icon, iconScale = iconScale, wedge = wedge, flash = flash })
end
img(frame9, "rbxassetid://83236942603963", {
	Name = "Rim",
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	ScaleType = Enum.ScaleType.Stretch,
	ZIndex = 7,
})

local guiObjects = {}
for i = 1, 8 do
	local angle = math.rad(i * 45 + 10)
	table.insert(guiObjects, img(frame9, ShopFxAssets.Sparkle, {
		Position = UDim2.new(0.5, math.sin(angle) * 680 * 0.41, 0.5, -math.cos(angle) * 680 * 0.41), Size = UDim2.fromOffset(46, 46),
		ImageColor3 = if i % 2 == 0 then Color3.fromRGB(140, 240, 255) else Color3.fromRGB(230, 170, 255),
		ImageTransparency = 1,
		ZIndex = 11,
	}))
end

local imageLabel4 = img(frame8, ShopFxAssets.Glow, {
	Name = "GemGlow",
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(270, 270),
	ImageColor3 = Color3.fromRGB(220, 130, 255),
	ImageTransparency = 0.55,
	ZIndex = 11,
})
do
	local imageLabel5 = img(frame8, "rbxassetid://90671030554233", {
		Name = "Gem",
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(176, 176),
		ZIndex = 12,
	})
	new("UIScale", {}, imageLabel5)
end
local imageLabel5 = img(frame8, "rbxassetid://75267691021816", {
	Name = "Pointer",
	AnchorPoint = Vector2.new(0.5, 0.1),
	Position = UDim2.new(0.5, 0, 0, -12),
	Size = UDim2.fromOffset(124, 136),
	ZIndex = 13,
})

local list2 = {}
for i = 1, 7 do
	local angle = math.rad(i * 51 + 20)
	local v = 680 * (i % 3 * 0.035 + 0.55)
	local imageLabel6 = img(frame8, ShopFxAssets.Sparkle, {
		Position = UDim2.new(0.5, math.sin(angle) * v, 0.5, -math.cos(angle) * v),
		Size = UDim2.fromOffset(34 + i % 3 * 10, 34 + i % 3 * 10),
		ImageColor3 = if i % 2 == 0 then color2 else Color3.fromRGB(230, 200, 255),
		ZIndex = 4,
	})
	table.insert(list2, { i = imageLabel6, ph = i * 1.7, sp = i % 3 * 0.5 + 1.4 })
end

local busy = false
local function fn() end
local button = UIKit.Button(frame4, {
	name = "SpinButton",
	size = UDim2.fromOffset(425, 83),
	position = UDim2.fromOffset(410, 754),
	anchor = Vector2.new(0.5, 0.5),
	colors = UIKit.C.Green,
	text = "SPIN!",
	textSize = 54,
	z = 14,
	click = false,
	onClick = function() fn() end,
})
local frame10 = new("Frame", {
	Name = "CountBadge",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -14, 0, 6),
	Size = UDim2.fromOffset(48, 48),
	BackgroundColor3 = white,
	ZIndex = 30,
}, button.holder)
corner(frame10, 24)
vgrad(frame10, color2, color3)
stroke(frame10, 3)
local textLabel = text(frame10, "1", 27, { ZIndex = 31 })
local result
do
	local success, result2 = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("AttentionBadge"))
	end)
	if success and result2 then
		result = result2.Attach(button.holder, { size = 46, position = frame10.Position, z = 33 })
	end
end
local colors = { Color3.fromRGB(138, 118, 172), Color3.fromRGB(84, 66, 118) }
local textLabel2 = text(frame4, "Coming soon — Exclusive Spear in development", 26, {
	Name = "LockLine",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(410, 812),
	Size = UDim2.fromOffset(760, 26),
	TextColor3 = Color3.fromRGB(255, 226, 150),
	Visible = false,
	ZIndex = 14,
})

local buttons = {}
local frames = {}
local colors2 = {
	Spin1 = { Color3.fromRGB(110, 214, 255), Color3.fromRGB(36, 112, 232) },
	Spin3 = { Color3.fromRGB(230, 130, 255), Color3.fromRGB(150, 36, 214) },
}
local debounce = false
local v
do
	local function makeBuy(product)
		local button = UIKit.Button(frame4, {
			name = "Buy" .. product.Key,
			size = UDim2.fromOffset(276, 64),
			anchor = Vector2.new(0.5, 0.5),
			colors = colors2[product.Key] or UIKit.C.Blue,
			text = "",
			z = 14,
			click = false,
			onClick = function()
				if debounce or not paidSales then return end
				UIFeedback.Play("Click")
				local v2 = v
				if not v2 or not v2.PaidEnabled then
					notice("Spin purchases are coming soon!")
					return
				end
				if not v2.PaidAllowed then
					notice("Spin purchases aren't available in your region")
					return
				end
				debounce = true
				local success, result = pcall(function()
					return LuckySpin:InvokeServer("Buy", product.Key)
				end)
				debounce = false
				if not success or type(result) ~= "table" or not result.ok then
					notice(if success and type(result) == "table" and result.reason then result.reason else "Try again")
				end
			end,
		})
		local frame = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -20, 1, 0),
			ZIndex = 20,
		}, button.face)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame)
		text(frame, ("%d SPIN%s"):format(product.Spins, product.Spins > 1 and "S" or ""), 30, {
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			ZIndex = 21,
		})

		img(frame, ShopFxAssets.Robux, {
			AnchorPoint = Vector2.zero,
			Size = UDim2.fromOffset(34, 34),
			LayoutOrder = 2,
			ZIndex = 21,
		})
		local textLabel = text(frame, tostring(product.Robux), 34, {
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 3,
			ZIndex = 21,
		})
		LivePrice.BindId(product.ProductId, false, product.Robux, function(text2): boolean
			if textLabel.Parent then
				textLabel.Text = tostring(text2)
				return true
			end
			return false
		end)
		vgrad(textLabel, Color3.fromRGB(214, 255, 170), Color3.fromRGB(120, 236, 80))
		if product.Spins >= 3 then
			local frame11 = new("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 8, 0, 0),
				Size = UDim2.fromOffset(118, 26),
				Rotation = 4,
				BackgroundColor3 = white,
				ZIndex = 32,
			}, button.holder)
			corner(frame11, 9)
			vgrad(frame11, color2, color3)
			stroke(frame11, 2.5)
			text(frame11, "BEST VALUE", 17, { ZIndex = 33 })
		end
		local frame11 = new("Frame", {
			Name = "Soon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 1, 2),
			Size = UDim2.fromOffset(160, 24),
			BackgroundColor3 = Color3.fromRGB(30, 14, 50),
			Visible = false,
			ZIndex = 32,
		}, button.holder)
		corner(frame11, 12)
		local stroke2 = stroke(frame11, 2, color3)
		stroke2.Transparency = 0.25
		text(frame11, "COMING SOON", 17, { TextColor3 = color2, ZIndex = 33 })
		buttons[product.Key] = button
		frames[product.Key] = frame11
	end
	for _, product in ipairs(LuckySpinConfig.Products) do
		makeBuy(product)
	end
end

local function fn2() end
local button2 = UIKit.Button(frame4, {
	name = "OddsButton",
	size = UDim2.fromOffset(410, 54),
	anchor = Vector2.new(0.5, 0.5),
	colors = { Color3.fromRGB(96, 196, 255), Color3.fromRGB(30, 102, 222) },
	text = "",
	z = 14,
	onClick = function() fn2() end,
})
do
	local frame11 = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 20,
	}, button2.face)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame11)
	local frame12 = new(
		"Frame",
		{ Size = UDim2.fromOffset(32, 32), BackgroundColor3 = white, LayoutOrder = 1, ZIndex = 21 },
		frame11
	)
	corner(frame12, 16)
	stroke(frame12, 2.5)
	local textLabel3 = new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = FredokaOne,
		Text = "i",
		TextSize = 24,
		TextColor3 = Color3.fromRGB(30, 102, 222),
		ZIndex = 22,
	}, frame12)
	textLabel3.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	text(frame11, "ODDS & REWARDS", 27, {
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 21,
	})
end
local function fn3() end
UIKit.Close(frame6, {
	px = 66,
	position = UDim2.fromOffset(404, 36),
	anchor = Vector2.new(0.5, 0.5),
	z = 40,
	onClick = function() fn3() end,
})

local frame11 = new("Frame", {
	Name = "SpinsCard",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(420, 150),
	BackgroundColor3 = white,
	ZIndex = 5,
}, frame6)
corner(frame11, 20)
vgrad(frame11, Color3.fromRGB(122, 62, 206), Color3.fromRGB(64, 28, 128))
stroke(frame11, 4)
do
	local frame12 = new("Frame", {
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -10),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, frame11)
	corner(frame12, 16)
	local stroke2 = stroke(frame12, 2, Color3.fromRGB(210, 170, 255))
	stroke2.Transparency = 0.35
end
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = "rbxassetid://91886208165707",
	ScaleType = Enum.ScaleType.Tile,
	TileSize = UDim2.fromOffset(22, 22),
	ImageTransparency = 0.9,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 5,
}, frame11)

img(frame11, LuckySpinConfig.Icons.Ticket, {
	Position = UDim2.fromOffset(76, 82),
	Size = UDim2.fromOffset(118, 118),
	Rotation = -10,
	ZIndex = 7,
})
text(frame11, "YOUR SPINS", 28, {
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(148, 10),
	Size = UDim2.fromOffset(260, 32),
	TextColor3 = Color3.fromRGB(236, 220, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 7,
})
local textLabel3 = text(frame11, "0", 58, {
	Position = UDim2.fromOffset(148, 38),
	Size = UDim2.fromOffset(250, 60),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 7,
})
local uiScale6 = new("UIScale", {}, textLabel3)
local textLabel4 = text(frame11, "", 24, {
	Position = UDim2.fromOffset(148, 102),
	Size = UDim2.fromOffset(266, 30),
	TextXAlignment = Enum.TextXAlignment.Left,
	RichText = true,
	ZIndex = 7,
})

local layout = ""
local function place(key: string)
	if key == layout then return end
	layout = key
	local holder = buttons.Spin1.holder
	local spin3Holder = buttons.Spin3.holder
	frame3.Size = UDim2.fromOffset(820, state[key])
	if key == "full" then
		frame7.Visible = false
		frame11.Parent = frame6
		frame11.Position = UDim2.fromOffset(220, 158)
		for _, v in ipairs({ holder, spin3Holder }) do
			v.Parent = frame4
			v.Size = UDim2.fromOffset(276, 64)
		end
		holder.Position = UDim2.fromOffset(262, 880)
		spin3Holder.Position = UDim2.fromOffset(558, 880)
		button2.holder.Parent = frame4
		button2.holder.Position = UDim2.fromOffset(410, if paidSales then 958 else 880)
	else
		frame7.Visible = true
		frame11.Parent = frame7
		frame11.Position = UDim2.fromOffset(210, 85)
		for _, v in ipairs({ holder, spin3Holder }) do
			v.Parent = frame7
			v.Size = UDim2.fromOffset(400, 64)
		end
		holder.Position = UDim2.fromOffset(210, 210)
		spin3Holder.Position = UDim2.fromOffset(210, 292)
		button2.holder.Parent = frame7
		button2.holder.Position = UDim2.fromOffset(210, if paidSales then 372 else 212)
	end
	holder.Visible = paidSales
	spin3Holder.Visible = paidSales
end
local function sideScaleFor(y: number): number
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	return math.clamp(y / 1080 * 1.1, if v then 0.66 else 0.6, 1.15)
end

local function solve(kind: string, x: number, y: number, height: number, scale: number)
	local scaledHeight = height * 0.62
	local product = (kind == "full" and 440 or 80) * scale
	local product2 = (kind == "full" and 236 or 76) * scale
	local min, min2, max = x - 16 - product, height + 12, height + 12 + product2
	local v, v2 = 12, x - 12
	if kind == "compact" then v = scale * 420 + 16 + 12 end
	local midpoint = (v + v2) / 2
	local v3 = y - scaledHeight - 8
	local v4 = math.min(v3 / state[kind], (v2 - v) / 820)
	local currentScaledHeight = scaledHeight
	for _ = 1, 60 do
		currentScaledHeight = scaledHeight + math.max(0, (v3 - state[kind] * v4) * 0.35)
		local value = currentScaledHeight + v4 * 424
		local v5 = v4 * 406
		local clamped = math.clamp(midpoint, min, x - 16)
		local clamped2 = math.clamp(value, min2, max)
		if (clamped - midpoint) ^ 2 + (clamped2 - value) ^ 2 >= v5 * v5 then
			break
		end
		v4 *= 0.97
	end
	return v4, midpoint, currentScaledHeight
end
local function fit()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local viewportSize = currentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height
	frame.Position = UDim2.fromOffset(0, height)
	frame.Size = UDim2.new(1, 0, 1, -height)
	local x = viewportSize.X
	local scale = sideScaleFor(viewportSize.Y)
	local v, midpoint, currentScaledHeight = solve("full", x, viewportSize.Y, height, scale)
	local v2, midpoint2, currentScaledHeight2 = solve("compact", x, viewportSize.Y, height, scale)
	local text2, scale2, xOffset, currentScaledHeight3 = "full", v, midpoint, currentScaledHeight

	if v < v2 * (UserInputService.TouchEnabled and not UserInputService.MouseEnabled and 1 or 0.72) then
		text2 = "compact"
		scale2 = v2
		xOffset = midpoint2
		currentScaledHeight3 = currentScaledHeight2
	end
	place(text2)
	uiScale.Scale = scale2
	frame3.Position = UDim2.fromOffset(xOffset, currentScaledHeight3 - height)
	uiScale3.Scale = scale
	uiScale5.Scale = scale
	frame7.Position = UDim2.new(0, 16, 0.5, 0)
	if text2 == "full" then
		local v3 = scale2 * 406
		local sum = currentScaledHeight3 + scale2 * 424
		local v4, v5 = scale * 440, scale * 236
		local max = math.max(height + 12, currentScaledHeight3 + scale2 * 24 - scale * 30)
		local sum2 = max + v5
		local v6 = if sum >= max and sum <= sum2 then 0 else math.min(math.abs(sum - max), math.abs(sum - sum2))
		local v7 = math.sqrt(math.max(0, (v3 + 20) ^ 2 - v6 ^ 2))
		local xOffset2 = math.min(x - 16, xOffset + v7 - scale * 10 + v4)
		frame5.Position = UDim2.fromOffset(xOffset2, max - height)
	else
		frame5.Position = UDim2.new(1, -16, 0, 12)
	end
end

local function mps()
	return LocalPlayer:GetAttribute("MoneyPerSecond") or 0
end
local function lvl()
	return LocalPlayer:GetAttribute("Level") or 1
end
local function freeAt()
	return LocalPlayer:GetAttribute("SpinFreeAt") or 0
end
local function tickets()
	return LocalPlayer:GetAttribute("SpinTickets") or 0
end
local function now(): number
	return Workspace:GetServerTimeNow()
end
local function freeReady(): boolean
	return now() >= freeAt()
end
local function spinsOpen(): boolean
	return v ~= nil and v.SpinsEnabled == true
end
local function hms(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return ("%dh %02dm %02ds"):format(seconds // 3600, seconds % 3600 // 60, seconds % 60)
end
local function amountText(slice, p: number?)
	local v = p or LuckySpinConfig.AmountFor(slice, mps(), lvl(), LocalPlayer:GetAttribute("MachineLevel") or 1)
	if slice.Kind == "Cash" then
		return "+$" .. Abbreviate(v)
	elseif slice.Kind == "Power" then
		return "+" .. Abbreviate(v) .. " Power"
	elseif slice.Kind == "Spins" then
		return ("+%d Spin%s"):format(v, v > 1 and "s" or "")
	elseif slice.Kind == "Luck" then
		return ("x%d Luck - %d rolls"):format(LuckySpinConfig.LuckMultiplier, v)
	elseif slice.Kind == "Jackpot" then
		return "CELESTIAL SPEAR"
	end

	return ""
end
local lastText = -1
local function refresh()
	local freeReady2 = freeReady()
	local text2 = tickets() + (freeReady2 and 1 or 0)
	textLabel3.Text = tostring(text2)
	if lastText >= 0 and text2 ~= lastText and not reduced() then
		uiScale6.Scale = 1.25
		tween(uiScale6, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	lastText = text2
	textLabel4.Text = freeReady2 and '<font color="#8CFF6A">FREE SPIN READY!</font>'
		or ('Free spin in <font color="#FFE27A">%s</font>'):format(hms(freeAt() - now()))

	frame10.Visible = false
	textLabel.Text = "!"
	if result then
		result.Set(text2 > 0 and spinsOpen() and not busy)
	end
	textLabel2.Visible = v ~= nil and not spinsOpen()
	if not busy then
		if not spinsOpen() then
			button.setColors(colors)
			button.setText(v and "LOCKED" or "...")
		elseif text2 > 0 then
			button.setColors(UIKit.C.Green)
			button.setText(freeReady2 and tickets() == 0 and "FREE SPIN!" or "SPIN!")
		else
			button.setColors(UIKit.C.Grey)
			button.setText("NO SPINS")
		end
	end
	local paidAllowed = v and v.PaidEnabled and v.PaidAllowed
	for _, frame in pairs(frames) do
		frame.Visible = paidSales and not paidAllowed
		local frameTextLabel = frame:FindFirstChildOfClass("TextLabel")
		if frameTextLabel then
			frameTextLabel.Text = v and v.PaidEnabled and not v.PaidAllowed and "UNAVAILABLE" or "COMING SOON"
		end
	end
end
for _, attributeName in ipairs({ "SpinTickets", "SpinFreeAt", "MoneyPerSecond", "Level" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		if gui.Enabled then refresh() end
	end)
end
local function fetchState()
	task.spawn(function()
		local success, result = pcall(function() return LuckySpin:InvokeServer("State") end)
		if success and type(result) == "table" then
			v = result
			if gui.Enabled then refresh() end
		end
	end)
end
LocalPlayer:GetAttributeChangedSignal("SpinPaidAllowed"):Connect(fetchState)

local textButton2 = new("TextButton", {
	Name = "Odds",
	Text = "",
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(10, 4, 20),
	BackgroundTransparency = 0.3,
	Visible = false,
	ZIndex = 50,
}, gui)
textButton2:SetAttribute("NoUIFeedback", true)
local frame12 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(700, 640),
	BackgroundTransparency = 1,
	ZIndex = 51,
}, textButton2)
local uiScale7 = new("UIScale", {}, frame12)
local frame13 = new(
	"Frame",
	{ Name = "Panel", Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, ZIndex = 51 },
	frame12
)
local uiScale8 = new("UIScale", {}, frame13)
corner(frame13, 22)
vgrad(frame13, Color3.fromRGB(96, 46, 168), Color3.fromRGB(40, 16, 82))
stroke(frame13, 4.5)
do
	local frame14 = new("Frame", {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		BackgroundTransparency = 1,
		ZIndex = 51,
	}, frame13)
	corner(frame14, 18)
	local stroke2 = stroke(frame14, 2.5, color3)
	stroke2.Transparency = 0.2
end
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = "rbxassetid://91886208165707",
	ScaleType = Enum.ScaleType.Tile,
	TileSize = UDim2.fromOffset(24, 24),
	ImageTransparency = 0.92,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 51,
}, frame13)

vgrad(
	text(frame13, "ODDS & REWARDS", 42, {
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 50),
		ZIndex = 53,
	}),
	color2,
	color3
)

local frame14 = new("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(24, 72),
	Size = UDim2.new(1, -48, 0, 440),
	ZIndex = 52,
}, frame13)
new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, frame14)
local list3 = {}
do
	local list4 = {}
	for i in ipairs(LuckySpinConfig.Slices) do
		table.insert(list4, i)
	end
	table.sort(list4, function(a, b)
		return LuckySpinConfig.Slices[a].Weight > LuckySpinConfig.Slices[b].Weight
	end)
	for layoutOrder, item in ipairs(list4) do
		local slice = LuckySpinConfig.Slices[item]
		local isJackpot = slice.Kind == "Jackpot"
		local frame15 = new("Frame", {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 50),
			BackgroundColor3 = white,
			ZIndex = 52,
		}, frame14)
		corner(frame15, 12)
		if isJackpot then
			vgrad(frame15, Color3.fromRGB(236, 170, 40), Color3.fromRGB(160, 90, 10))
		else
			vgrad(frame15, Color3.fromRGB(92, 50, 160), Color3.fromRGB(70, 34, 128))
		end
		stroke(frame15, 2, if isJackpot then Color3.fromRGB(90, 40, 0) else color).Transparency = 0.3
		do
			local frame16 = new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(6, 3),
				Size = UDim2.fromOffset(44, 44),
				ZIndex = 53,
			}, frame15)
			if slice.Icon == "PowerBig" then
				img(frame16, iconId("Power"), {
					Position = UDim2.new(0.5, -7, 0.5, 2),
					Size = UDim2.fromOffset(34, 34),
					Rotation = -14,
					ZIndex = 53,
				})
				img(frame16, iconId("Power"), {
					Position = UDim2.new(0.5, 7, 0.5, -2),
					Size = UDim2.fromOffset(36, 36),
					Rotation = 12,
					ZIndex = 54,
				})
			else
				img(frame16, iconId(slice.Icon), {
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(44, 44),
					ZIndex = 53,
				})
			end
		end
		text(frame15, slice.Name, 23, {
			Position = UDim2.fromOffset(60, 2),
			Size = UDim2.fromOffset(440, 26),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 53,
		})
		local amt = text(frame15, "", 16, {
			Position = UDim2.fromOffset(60, 27),
			Size = UDim2.fromOffset(470, 20),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(232, 218, 255),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 53,
		})
		local v2 = math.floor(LuckySpinConfig.Chance(item) * 1000 + 0.5) / 10
		local textLabel5 = text(frame15, if v2 % 1 == 0 then ("%d%%"):format(v2) else ("%.1f%%"):format(v2), 30, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(100, 36),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 53,
		})
		vgrad(textLabel5, Color3.fromRGB(214, 255, 170), Color3.fromRGB(120, 236, 80))
		table.insert(list3, { amt = amt, slice = slice })
	end
end
local textLabel5 = text(frame13, "", 19, {
	Position = UDim2.fromOffset(26, 522),
	Size = UDim2.new(1, -52, 0, 100),
	TextWrapped = true,
	LineHeight = 1.05,
	TextColor3 = Color3.fromRGB(222, 206, 250),
	ZIndex = 52,
})
UIKit.Close(frame13, {
	px = 56,
	position = UDim2.new(1, -8, 0, 8),
	anchor = Vector2.new(0.5, 0.5),
	z = 60,
	onClick = function() textButton2.Visible = false end,
})
do
	local textButton3 = new("TextButton", {
		Name = "LuckOdds", Position = UDim2.fromOffset(22, 22), Size = UDim2.fromOffset(190, 30), BackgroundTransparency = 1, Text = "VIEW x100 LUCK ODDS",
		Font = Enum.Font.FredokaOne, TextSize = 17, TextColor3 = Color3.fromRGB(150, 240, 255), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 58,
	}, frame13)
	new("UIStroke", { Thickness = 1.8, Color = Color3.fromRGB(18, 18, 22) }, textButton3)
	textButton3.Activated:Connect(function()
		local purchaseController = script.Parent:FindFirstChild("PurchaseController")
		local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
		if purchaseApi then
			task.spawn(function() pcall(function() purchaseApi:Invoke("Odds", "LuckCharge") end) end)
		end
	end)
end
do
	local textButton3 = new("TextButton", {
		Name = "CelestialOdds", Position = UDim2.fromOffset(22, 48), Size = UDim2.fromOffset(240, 26), BackgroundTransparency = 1, Text = "VIEW CELESTIAL SPEAR ODDS",
		Font = Enum.Font.FredokaOne, TextSize = 15, TextColor3 = Color3.fromRGB(255, 220, 120), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 58,
	}, frame13)
	new("UIStroke", { Thickness = 1.8, Color = Color3.fromRGB(18, 18, 22) }, textButton3)
	textButton3.Activated:Connect(function()
		local purchaseController = script.Parent:FindFirstChild("PurchaseController")
		local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
		if purchaseApi then
			task.spawn(function()
				pcall(function() purchaseApi:Invoke("Odds", "CelestialSpear") end)
			end)
		end
	end)
end

local LimitedBenefitView = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LimitedBenefitView")
)
local SpearCatalog = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SpearCatalog"))
local function celestialBenefit()
	return SpearCatalog.LimitedBenefit(SpearCatalog.Get("Celestial_Spear"), LimitedBenefitView.LocalOwns())
end
do
	local function describe(slice): string
		if slice.Kind == "Cash" then
			return ("%d min of your income - now %s"):format(math.floor(slice.Seconds / 60), amountText(slice))
		elseif slice.Kind == "Power" then
			if slice.TrainSeconds then
				local rounded = math.floor(slice.TrainSeconds / 60 + 0.5)
				return ("%d min of training Power - now %s"):format(rounded, amountText(slice))
			end
			return ("%d level-ups' worth of Power - now %s"):format(slice.LevelUps, amountText(slice))
		elseif slice.Kind == "Spins" then
			return "+1 Lucky Spin ticket"
		elseif slice.Kind == "Luck" then
			return ("x%d Luck on your next %d eligible creature rolls"):format(
				LuckySpinConfig.LuckMultiplier,
				slice.Count
			)
		elseif slice.Kind == "Jackpot" then
			local duplicateJackpot = LuckySpinConfig.DuplicateJackpot
			local celestialBenefit2 = celestialBenefit()

			return ("LIMITED Celestial Spear: +%d%% BONUS LUCK (you: %s → %s) • owned: +%d Spins"):format(
				celestialBenefit2.pct,
				LimitedBenefitView.X(celestialBenefit2.base),
				LimitedBenefitView.X(celestialBenefit2.result),
				duplicateJackpot.Spins
			)
		end
		return ""
	end
	fn2 = function()
		for _, item in ipairs(list3) do
			item.amt.Text = describe(item.slice)
		end

		local celestialBenefit2 = celestialBenefit()
		textLabel5.Text = "Cash & Power scale with your progression.\n"
			.. "×100 Luck lasts your next 3 eligible creature rolls.\n"
			.. ("Celestial Spear (LIMITED, permanent): +%d%% BONUS LUCK, scales with your best standard spear (yours: %s → %s). If you already own it you get +%d Spins & %d× x100 Luck instead.\n"):format(
				celestialBenefit2.pct,
				LimitedBenefitView.X(celestialBenefit2.base),
				LimitedBenefitView.X(celestialBenefit2.result),
				LuckySpinConfig.DuplicateJackpot.Spins,
				LuckySpinConfig.DuplicateJackpot.LuckCharges
			) .. "Free, earned and Robux spins all use these exact odds."
		local currentCamera = Workspace.CurrentCamera
		local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
		local vector2 = Vector2.new(vector.X - 20, vector.Y - GuiService.TopbarInset.Height - 20)
		uiScale7.Scale = math.clamp(math.min(vector2.X / 700, vector2.Y / 640), 0.4, 1.15)
		frame12.Position = UDim2.new(0.5, 0, 0.5, GuiService.TopbarInset.Height / 2)
		textButton2.Visible = true
		if not reduced() then
			uiScale8.Scale = 0.85
			tween(uiScale8, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
end

local endTime = 0
local instance
local textButton3 = new("TextButton", {
	Name = "Reveal",
	Text = "",
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(10, 4, 20),
	BackgroundTransparency = 0.35,
	Visible = false,
	ZIndex = 70,
}, gui)
textButton3:SetAttribute("NoUIFeedback", true)
local frame15 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(580, 460),
	BackgroundTransparency = 1,
	ZIndex = 71,
}, textButton3)
local uiScale9 = new("UIScale", {}, frame15)
local frame16 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, ZIndex = 71 }, frame15)
corner(frame16, 26)
local vgrad2 = vgrad(frame16, Color3.fromRGB(110, 52, 190), Color3.fromRGB(40, 16, 86))
local stroke2 = stroke(frame16, 5)

local frame17 = new("Frame", {
	Position = UDim2.fromOffset(7, 7),
	Size = UDim2.new(1, -14, 1, -14),
	BackgroundTransparency = 1,
	ZIndex = 71,
}, frame16)
corner(frame17, 20)
local stroke3 = stroke(frame17, 3, color3)
local uiScale10 = new("UIScale", {}, frame16)
local imageLabel6 = img(frame16, ShopFxAssets.Rays, {
	ImageColor3 = Color3.fromRGB(255, 222, 140),
	ImageTransparency = 0.5,
	Position = UDim2.fromOffset(290, 192),
	Size = UDim2.fromOffset(440, 440),
	ZIndex = 72,
})
local textLabel6 = text(frame16, "YOU WON!", 56, {
	Position = UDim2.fromOffset(0, 16),
	Size = UDim2.new(1, 0, 0, 62),
	ZIndex = 75,
})
vgrad(textLabel6, color2, color3)
local frame18 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(290, 192),
	Size = UDim2.fromOffset(170, 170),
	ZIndex = 74,
}, frame16)
local result2 = new("UIScale", {}, frame18)
local textLabel7 = text(frame16, "", 40, {
	Position = UDim2.fromOffset(0, 282),
	Size = UDim2.new(1, 0, 0, 46),
	ZIndex = 75,
})
local textLabel8 = text(frame16, "", 20, {
	Position = UDim2.fromOffset(30, 328),
	Size = UDim2.new(1, -60, 0, 48),
	TextWrapped = true,
	TextColor3 = Color3.fromRGB(232, 216, 255),
	ZIndex = 75,
})

local frame19 = new("Frame", {
	Name = "BenefitBox", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 330), Size = UDim2.fromOffset(430, 112),
	BackgroundColor3 = Color3.fromRGB(46, 22, 4), BackgroundTransparency = 0.2, Visible = false, ZIndex = 75,
}, frame16)
corner(frame19, 14)
stroke(frame19, 3, Color3.fromRGB(70, 30, 0))
local result3 = LimitedBenefitView.Build(frame19, {
	size = UDim2.new(1, -12, 1, -8),
	position = UDim2.new(0.5, 0, 1, -4),
	z = 76,
})
local function closeReveal()
	if not textButton3.Visible then return end
	tween(uiScale10, 0.12, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.12, function()
		textButton3.Visible = false
		endTime = os.clock() + 2
	end)
end
UIKit.Button(frame16, {
	name = "Collect",
	size = UDim2.fromOffset(260, 70),
	position = UDim2.new(0.5, 0, 1, -50),
	anchor = Vector2.new(0.5, 0.5),
	colors = UIKit.C.Green,
	text = "COLLECT",
	textSize = 34,
	z = 76,
	onClick = closeReveal,
})
local function confetti(count: number, isJackpot: boolean)
	if reduced() then
		return
	end
	local backgroundColors
	if isJackpot then
		backgroundColors = { color2, color3, Color3.fromRGB(255, 140, 40), white }
	else
		backgroundColors = {
			color3,
			Color3.fromRGB(200, 120, 255),
			Color3.fromRGB(110, 230, 255),
			Color3.fromRGB(140, 255, 120),
		}
	end
	for i = 1, count do
		local frame = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(290, 192),
			Size = UDim2.fromOffset(math.random(9, 15), math.random(5, 9)),
			BackgroundColor3 = backgroundColors[i % #backgroundColors + 1],
			BorderSizePixel = 0,
			Rotation = math.random(0, 360),
			ZIndex = 73,
		}, frame16)
		local angle = math.rad(math.random(0, 360))
		local randomValue = math.random(160, 340)
		tween(frame, 1.1, {
			Position = UDim2.fromOffset(
				290 + math.cos(angle) * randomValue,
				192 + math.sin(angle) * randomValue * 0.7 + 70
			),
			Rotation = frame.Rotation + math.random(-360, 360),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quart)
		task.delay(1.15, function() frame:Destroy() end)
	end
end
local function tierOf(slice): string
	if slice.Kind == "Jackpot" then return "jackpot" end
	if slice.Kind == "Luck" or slice.Kind == "Spins" or slice.Key == "CashL" or slice.Key == "PowerM" then
		return "special"
	end
	return "normal"
end
local function showReveal(data)
	local slice = LuckySpinConfig.Slices[data.Index]
	local tier = tierOf(slice)
	textLabel6.Text = tier == "jackpot" and "JACKPOT!!" or tier == "special" and "AWESOME!" or "YOU WON!"
	if instance then
		instance:Destroy()
		instance = nil
	end
	frame18:ClearAllChildren()
	result2 = new("UIScale", {}, frame18)
	if slice.Icon == "PowerBig" then
		img(frame18, iconId("Power"), {
			Position = UDim2.new(0.5, -30, 0.5, 8),
			Size = UDim2.fromOffset(130, 130),
			Rotation = -14,
			ZIndex = 74,
		})
		img(frame18, iconId("Power"), {
			Position = UDim2.new(0.5, 30, 0.5, -8),
			Size = UDim2.fromOffset(138, 138),
			Rotation = 12,
			ZIndex = 75,
		})
	elseif tier == "jackpot" then
		img(frame18, ShopFxAssets.Glow, {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.9, 1.9),
			ImageColor3 = Color3.fromRGB(255, 226, 120),
			ImageTransparency = 0.25,
			ZIndex = 73,
		})
		img(frame18, LuckySpinConfig.Icons.JackpotLarge or iconId(slice.Icon), {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.45, 1.45),
			ZIndex = 74,
		})
	else
		img(frame18, iconId(slice.Icon), {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 74,
		})
	end
	textLabel7.Text = amountText(slice, data.Amount)
	if tier == "jackpot" then
		instance = new("Frame", {
			Name = "CelestialFx",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 74,
		}, frame16)
		local frame = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(290, 98),
			Size = UDim2.fromOffset(250, 32),
			BackgroundColor3 = white,
			ZIndex = 76,
		}, instance)
		corner(frame, 17)
		stroke(frame, 3, Color3.fromRGB(70, 30, 0))
		local uiGradient = new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 52)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 246, 214)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 196, 52)),
			}),
		}, frame)
		text(frame, "LIMITED • 1% CHANCE", 22, {
			Size = UDim2.fromScale(1, 1),
			TextColor3 = Color3.fromRGB(92, 40, 0),
			ZIndex = 77,
		})
		local startTime = os.clock()
		local renderSteppedConnection
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not instance or not instance.Parent or not textButton3.Visible then
				renderSteppedConnection:Disconnect()
				return
			end
			local elapsed = os.clock() - startTime
			uiGradient.Offset = Vector2.new(elapsed / 2.4 % 2 - 1, 0)
			if not reduced() then
				imageLabel6.Rotation = elapsed * 12
			end
		end)
	end

	local visible = tier == "jackpot" and not data.TestOnly and not data.Duplicate
	frame19.Visible = visible
	if visible then result3.Update(celestialBenefit()) end
	frame15.Size = UDim2.fromOffset(580, if visible then 540 else 460)
	if visible then
		textLabel8.Text = ""
	elseif slice.Kind == "Luck" then
		textLabel8.Text = "+3 Void Spears! Press USE on the throw line: one throw with x100 Luck and a GUARANTEED Legendary or better."
	elseif slice.Kind == "Spins" then
		textLabel8.Text = "A spin ticket was added - spin again!"
	elseif tier == "jackpot" and data.TestOnly then
		textLabel8.Text = "STUDIO TEST: the exclusive spear isn't built yet - nothing was granted."
	elseif tier == "jackpot" and data.Duplicate then
		textLabel8.Text = ("You already own it - received +%d Spins & %d× x100 Luck instead!"):format(
			LuckySpinConfig.DuplicateJackpot.Spins,
			LuckySpinConfig.DuplicateJackpot.LuckCharges
		)
	else
		textLabel8.Text = tier == "jackpot" and "EXCLUSIVE ANIMATIONS • +20% BEST SPEAR LUCK"
			or slice.Kind == "Power" and "Power added to your total."
			or "Added to your Money."
	end
	if tier == "jackpot" then
		vgrad2.Color = ColorSequence.new(Color3.fromRGB(230, 150, 30), Color3.fromRGB(110, 40, 10))
		stroke2.Color = Color3.fromRGB(70, 30, 0)
		stroke3.Color = color2
		imageLabel6.ImageColor3 = Color3.fromRGB(255, 236, 160)
		imageLabel6.ImageTransparency = 0.25
	else
		vgrad2.Color = ColorSequence.new(Color3.fromRGB(110, 52, 190), Color3.fromRGB(40, 16, 86))
		stroke2.Color = color
		stroke3.Color = color3
		if tier == "special" then
			imageLabel6.ImageColor3 = Color3.fromRGB(150, 236, 255)
		else
			imageLabel6.ImageColor3 = Color3.fromRGB(255, 222, 140)
		end
		imageLabel6.ImageTransparency = 0.5
	end
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	uiScale9.Scale = math.clamp(
		math.min(
			(vector.X - 20) / 580,
			(vector.Y - GuiService.TopbarInset.Height - 20) / frame15.Size.Y.Offset,
			math.max(uiScale.Scale * 1.6, 0.5)
		),
		0.4,
		1.1
	)
	frame15.Position = UDim2.new(0.5, 0, 0.5, GuiService.TopbarInset.Height / 2)
	textButton3.Visible = true
	uiScale10.Scale = 0.4
	tween(uiScale10, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	result2.Scale = 0.2
	task.delay(0.1, function()
		tween(result2, 0.5, { Scale = 1 }, Enum.EasingStyle.Elastic)
	end)
	confetti(if tier == "jackpot" then 70 elseif tier == "special" then 40 else 26, tier == "jackpot")
	if tier == "jackpot" then
		play(sound5)
		task.delay(0.3, function()
			play(sound6, 0.9)
		end)
		return
	end
	if tier == "special" then
		play(sound4)
	else
		play(sound3)
	end
end

local rot = -3 * step2 * 2
local sum = 0

local idleVel = 0
local rotation = 0
local v2
local lastValue = math.floor((rot + step2 / 2) / step2)
local lastTime = 0
local renderSteppedConnection
local open2 = false
local startTime = os.clock()

local function physRoot(): Instance?
	local map = Workspace:FindFirstChild("Map")
	return map and map:FindFirstChild("LuckySpin")
end
local lastUiFollow = false
local function setFollow(uiFollow: boolean)
	if uiFollow == lastUiFollow then return end
	lastUiFollow = uiFollow
	local instance = physRoot()
	if instance then instance:SetAttribute("UiFollow", uiFollow) end
end
local function setRot(rot2: number)
	rot = rot2
	frame9.Rotation = rot2
	if lastUiFollow then
		local instance = physRoot()
		if instance then instance:SetAttribute("UiRot", rot2) end
	end
end

local childNames = {
	"GlobalRankHUD", "LevelHUD", "MainHUD", "CurrencyHUD", "QuickInventory", "MachineUpgrade", "TrainingPopups",
}
local screenGuis = {}
local function hideHud()
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	for _, childName in ipairs(childNames) do
		local screenGui = playerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled and not table.find(screenGuis, screenGui) then
			screenGui.Enabled = false
			table.insert(screenGuis, screenGui)
		end
	end
end
local function showHud()
	for _, item in ipairs(screenGuis) do
		if item.Parent and item.Enabled == false then item.Enabled = true end
	end
	table.clear(screenGuis)
end
setRot(rot)

local function tickNow(dt: number)
	local now2 = os.clock()
	if now2 - lastTime < 0.03 then return end
	lastTime = now2
	play(entries[math.floor(now2 * 1000) % #entries + 1], dt * 0.45 + 0.95 + (math.random() - 0.5) * 0.04)
	if not reduced() then
		rotation = -((1 - dt) * 9 + 7)
	end
end

local function landed(res)
	play(sound2)
	local item = list[res.Index]
	if item and not reduced() then
		item.flash.ImageTransparency = 0.15
		tween(item.flash, 0.6, { ImageTransparency = 1 })
	end
	if LuckySpinConfig.Slices[res.Index].Kind == "Jackpot" and not reduced() then
		imageLabel2.ImageColor3 = Color3.fromRGB(255, 220, 90)
		imageLabel2.ImageTransparency = 0.25
		imageLabel.ImageColor3 = Color3.fromRGB(255, 200, 80)
		imageLabel.ImageTransparency = 0.2
		task.delay(1.6, function()
			tween(imageLabel2, 0.8, { ImageTransparency = 0.86, ImageColor3 = Color3.fromRGB(255, 220, 140) })
			tween(imageLabel, 0.8, { ImageColor3 = Color3.fromRGB(190, 110, 255) })
		end)
	end
end

local function step(dt: number)
	dt = math.min(dt, 0.1)
	local elapsed = os.clock() - startTime
	local v = 0
	if v2 then
		local v3 = v2
		local elapsed2 = os.clock() - v3.t0
		local v4
		local sum2 = v3.v0 * v3.Ta + (v3.V - v3.v0) * v3.Ta / 2
		if elapsed2 < v3.Ta then
			v4 = v3.v0 * elapsed2 + (v3.V - v3.v0) * elapsed2 * elapsed2 / (2 * v3.Ta)
			v = v3.v0 + (v3.V - v3.v0) * elapsed2 / v3.Ta
		elseif elapsed2 < v3.Ta + v3.Tc then
			v4 = sum2 + v3.V * (elapsed2 - v3.Ta)
			v = v3.V
		elseif elapsed2 < v3.Ta + v3.Tc + v3.Td then
			local ratio = (elapsed2 - v3.Ta - v3.Tc) / v3.Td
			v4 = sum2 + v3.V * v3.Tc + v3.V * v3.Td / 3 * (1 - (1 - ratio) ^ 3)
			v = v3.V * (1 - ratio) ^ 2
		else
			v4 = v3.D
			v = 0
		end
		setRot(v3.start + math.min(v4, v3.D))
		local rounded = math.floor((rot + step2 / 2) / step2)
		if rounded ~= lastValue then
			lastValue = rounded
			tickNow(math.clamp(v / v3.V, 0, 1))
		end
		if v4 >= v3.D then
			v2 = nil
			idleVel = 0
			setRot(v3.target % 360)
			lastValue = math.floor((rot + step2 / 2) / step2)
			local res = v3.res
			landed(res)
			task.delay(0.45, function()
				busy = false
				if gui.Enabled and open2 then
					showReveal(res)
				else
					notice("LUCKY SPIN: " .. amountText(LuckySpinConfig.Slices[res.Index], res.Amount))
				end
				refresh()
			end)
		end
	else
		local v3 = if open2 and not busy and not textButton3.Visible and os.clock() > endTime then 12 else 0
		idleVel += (v3 - idleVel) * math.min(1, dt * 1.6)
		if idleVel > 0.01 then
			setRot((rot + idleVel * dt) % 360)
		end
	end
	local clamped = if v2 then math.clamp(v / 900, 0, 1) else 0
	sum += (clamped - sum) * math.min(1, dt * 6)
	setFollow(open2 or v2 ~= nil)
	if not open2 then return end

	rotation += (0 - rotation) * math.min(1, dt * 16)
	imageLabel5.Rotation = rotation
	imageLabel3.Rotation = (imageLabel3.Rotation + dt * (sum * 140 + 10)) % 360
	imageLabel2.Rotation = (imageLabel2.Rotation + dt * (sum * 40 + 6)) % 360
	if not v2 or LuckySpinConfig.Slices[v2.res.Index].Kind ~= "Jackpot" then
		imageLabel.ImageTransparency = 0.5 - sum * 0.3
	end
	imageLabel3.ImageTransparency = 0.15 - sum * 0.15
	for i, guiObject in ipairs(guiObjects) do
		local v3 = math.max(0, math.sin(elapsed * 1.3 + i * 1.9)) ^ 3 * 0.1
		guiObject.ImageTransparency = 1 - math.max(sum * 0.9, v3)
	end
	imageLabel4.ImageTransparency = 0.62 - (math.sin(elapsed * 2.2) * 0.5 + 0.5) * 0.14 - sum * 0.2
	if uiGradient then
		local v3 = elapsed % 3.4 / 3.4
		uiGradient.Offset = Vector2.new(if v3 < 0.4 then -1 + 2 * (v3 / 0.4) else 1, 0)
	end
	for _, item in ipairs(list2) do
		local v3 = math.sin(elapsed * item.sp + item.ph) * 0.5 + 0.5
		item.i.ImageTransparency = (1 - v3) * 0.7 + 0.25
		item.i.Rotation = elapsed * 30 + item.ph * 40
	end
	imageLabel6.Rotation = (imageLabel6.Rotation + dt * 30) % 360
end
local function ensureDriver()
	if renderSteppedConnection then return end
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		step(dt)
		if not open2 and not v2 and not busy then
			local connection = renderSteppedConnection
			renderSteppedConnection = nil
			if connection then connection:Disconnect() end
		end
	end)
end

fn = function()
	if busy then return end
	if not spinsOpen() then
		UIFeedback.Play("Click")
		notice(LuckySpinConfig.LockedText)
		return
	elseif tickets() + (freeReady() and 1 or 0) <= 0 then
		UIFeedback.Play("Click")
		if not reduced() then
			button.pop.Scale = 0.94
			tween(button.pop, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		notice("No spins left. Free spin in " .. hms(math.max(0, freeAt() - now())))
		return
	end
	busy = true
	frame10.Visible = false
	UIFeedback.Play("Click")
	button.setColors(UIKit.C.Grey)
	button.setText("SPINNING...")
	local success, result = pcall(function() return LuckySpin:InvokeServer("Spin") end)
	if
		not success
		or type(result) ~= "table"
		or not result.ok
		or type(result.Index) ~= "number"
		or not LuckySpinConfig.Slices[result.Index]
	then
		busy = false
		if success and type(result) == "table" and result.State then v = result.State end
		refresh()
		notice(if success and type(result) == "table" and result.reason then result.reason else "Try again")
		return
	end
	if result.State then v = result.State end
	play(sound)

	local sum = LuckySpinConfig.LandingRotation(result.Index) + (math.random() * 2 - 1) * (step2 * 0.32)
	local start = rot
	local v3 = if reduced() then 2 else 7
	local sum2 = (sum - start) % 360 + v3 * 360
	local ta, tc, td = 0.75, 1.15, 3.5
	if reduced() then
		ta = 0.3
		tc = 0.2
		td = 1.5
	end
	local v0 = idleVel
	local ratio = (sum2 - v0 * ta / 2) / (ta / 2 + tc + td / 3)
	lastValue = math.floor((rot + step2 / 2) / step2)
	v2 = {
		start = start,
		target = start + sum2,
		D = sum2,
		V = ratio,
		v0 = v0,
		Ta = ta,
		Tc = tc,
		Td = td,
		t0 = os.clock(),
		res = result,
	}
	ensureDriver()
end

local thread
local count = 0
local function open()
	if open2 or LocalPlayer:GetAttribute("IsThrowing") == true then return end
	open2 = true
	MenuMotion.Opened("LuckySpin")
	if not busy and not v2 then
		local instance = physRoot()
		local physRot = instance and instance:GetAttribute("PhysRot")
		if type(physRot) == "number" then
			setRot(physRot)
			lastValue = math.floor((rot + step2 / 2) / step2)
		end
	end
	setFollow(true)
	hideHud()
	fit()
	gui.Enabled = true
	textButton2.Visible = false
	if not busy then textButton3.Visible = false end
	UIFeedback.Open()
	pcall(function() UIFeedback.Focus(true) end)
	pcall(function() UIFeedback.PopText(gui, 0.36) end)
	local menuBlur = game:GetService("Lighting"):FindFirstChild("MenuBlur")
	if menuBlur then
		tween(menuBlur, 0.2, { Size = 6 })
	end
	MenuMotion.PlayOpen(uiScale2)
	MenuMotion.PlayOpen(uiScale4)
	textButton.BackgroundTransparency = 1
	tween(textButton, MenuMotion.BLUR_IN, { BackgroundTransparency = 0.56 })
	refresh()
	fetchState()
	ensureDriver()
	count += 1
	local thisCount = count
	thread = task.spawn(function()
		while open2 and count == thisCount do
			task.wait(1)
			if open2 and count == thisCount then refresh() end
		end
	end)
end
local function close(flag: boolean?)
	if not open2 or busy and not flag then return end
	open2 = false
	textButton2.Visible = false
	showHud()
	UIFeedback.Close()
	pcall(function() UIFeedback.Focus(false) end)
	MenuMotion.Closed("LuckySpin")
	MenuMotion.PlayClose(uiScale4)
	MenuMotion.PlayClose(uiScale2, nil, function()
		if not open2 then
			gui.Enabled = false
			textButton3.Visible = false
		end
	end)
	tween(textButton, MenuMotion.CLOSE_TIME, { BackgroundTransparency = 1 })
end
do
	local flag = false

	fn3 = function()
		flag = true
		close(true)
	end
	MenuMotion.Register("LuckySpin", {
		gui = gui,
		close = function() fn3() end,
		canDismiss = function(): boolean
			return not busy and not textButton3.Visible and not textButton2.Visible
		end,
	})
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if open2 then fit() end
	end)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
		if open2 then fit() end
	end)

	local endTime2 = 0
	local v3 = false
	local v4 = false
	RunService.Heartbeat:Connect(function()
		local now2 = os.clock()
		if now2 < endTime2 then return end
		endTime2 = now2 + 0.1
		local map = Workspace:FindFirstChild("Map")
		local luckySpin = map and map:FindFirstChild("LuckySpin")
		local spinZone = luckySpin and luckySpin:FindFirstChild("SpinZone")
		local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local flag2 = false
		if spinZone and humanoidRootPart then
			local localPoint = spinZone.CFrame:PointToObjectSpace(humanoidRootPart.Position)
			local halfSize = spinZone.Size / 2
			flag2 = math.abs(localPoint.X) <= halfSize.X
				and localPoint.Y >= -halfSize.Y
				and localPoint.Y <= halfSize.Y + 6
				and math.abs(localPoint.Z) <= halfSize.Z
		end
		if flag2 and not v3 and not flag then
			v4 = false
			open()
		elseif not flag2 and v3 then
			flag = false
			close()
			v4 = open2
		elseif not flag2 and v4 and open2 and not busy and not textButton3.Visible then
			v4 = false
			close()
		end

		v3 = flag2
	end)
end
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then close(true) end
end)

local function fn4(): boolean
	return false
end

do
	local bindableFunction = new("BindableFunction", { Name = "LuckySpinUIApi" }, script)
	function bindableFunction.OnInvoke(kind: string)
		local v

		if kind == "Open" then
			open()
		elseif kind == "Close" then
			close(true)
		elseif kind == "Toggle" then
			if open2 then
				close(true)
			else
				open()
			end
		elseif kind == "Spin" then
			fn()
		elseif kind == "Odds" then
			fn2()
		elseif kind == "CloseReveal" then
			closeReveal()
		elseif kind == "PreviewJackpot" and RunService:IsStudio() then
			for index, slice in ipairs(LuckySpinConfig.Slices) do
				if slice.Kind == "Jackpot" then
					showReveal({ Index = index })
					break
				end
			end
		elseif kind == "State" then
			v = {
				open = open2, busy = busy, spinning = v2 ~= nil, rot = rot, slice = LuckySpinConfig.SliceAtRotation(rot), count = textLabel3.Text,
				free = textLabel4.Text,
				button = button.label and button.label.Text, locked = not spinsOpen(), reveal = textButton3.Visible, title = textLabel6.Text,
				name = textLabel7.Text, layout = layout,
				scale = uiScale.Scale, pill = fn4(), driver = renderSteppedConnection ~= nil, idleVel = idleVel,
			}

			return v
		end
		v = open2
		return v
	end
end

local screenGui = new(
	"ScreenGui",
	{
		Name = "LuckChargesHUD",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 6,
		Enabled = false,
	},
	LocalPlayer:WaitForChild("PlayerGui")
)
local frame20 = new("Frame", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -18, 1, -120),
	Size = UDim2.fromOffset(268, 50),
	BackgroundColor3 = white,
}, screenGui)
corner(frame20, 25)
vgrad(frame20, Color3.fromRGB(120, 250, 200), Color3.fromRGB(24, 150, 130))
stroke(frame20, 3.5)
local uiScale11 = new("UIScale", {}, frame20)
new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = HudAssets.Icons.Luck,
	ScaleType = Enum.ScaleType.Fit,
	Position = UDim2.fromOffset(6, 3),
	Size = UDim2.fromOffset(44, 44),
	ZIndex = 2,
}, frame20)
local textLabel9 = text(frame20, "", 24, {
	Position = UDim2.fromOffset(54, 0),
	Size = UDim2.new(1, -60, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
})
local function pillRefresh()
	local luckCharges = LocalPlayer:GetAttribute("LuckCharges") or 0
	local _inThrowCinematic = LocalPlayer:GetAttribute("InThrowCinematic")
	local _isThrowing = LocalPlayer:GetAttribute("IsThrowing")

	screenGui.Enabled = false
	textLabel9.Text = ("x%d LUCK  ·  %d left"):format(LuckySpinConfig.LuckMultiplier, luckCharges)
	local currentCamera = Workspace.CurrentCamera
	local v = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	uiScale11.Scale = math.clamp(v.Y / 1080, 0.6, 1.1)
end
for _, attributeName in ipairs({ "LuckCharges", "InThrowCinematic", "IsThrowing", "IsTraining" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(pillRefresh)
end
gui:GetPropertyChangedSignal("Enabled"):Connect(pillRefresh)
fn4 = function() return screenGui.Enabled end
pillRefresh()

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