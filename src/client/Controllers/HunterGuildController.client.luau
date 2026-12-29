local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local HunterGuildConfig = require(Shared:WaitForChild("HunterGuildConfig"))
local HunterGuildAssets = require(Shared:WaitForChild("HunterGuildAssets"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local HunterGuild = Remotes:WaitForChild("HunterGuild")
local HunterGuildUpdate = Remotes:WaitForChild("HunterGuildUpdate")

task.spawn(function()
	local list = {}
	for k, hunterGuildAsset in pairs(HunterGuildAssets) do
		if type(hunterGuildAsset) == "string" then
			local instance = Instance.new(k == "ClaimSound" and "Sound" or "ImageLabel")
			if instance:IsA("Sound") then
				instance.SoundId = hunterGuildAsset
			else
				instance.Image = hunterGuildAsset
			end
			table.insert(list, instance)
		end
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local new = UIKit.new
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(255, 208, 92)
local color2 = Color3.fromRGB(196, 160, 92)
local color3 = Color3.fromRGB(170, 166, 190)
local color4 = Color3.fromRGB(110, 226, 96)

local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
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
local function grad(p, color: Color3, color5: Color3, color6: Color3?, rotation: number?)
	local colorSequence
	if color6 then
		colorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color5),
			ColorSequenceKeypoint.new(1, color6),
		})
	else
		colorSequence = ColorSequence.new(color, color5)
	end
	return new("UIGradient", { Rotation = rotation or 90, Color = colorSequence }, p)
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function label(p, p2: string, p3: number, p4, thickness: number?)
	local label2, v = UIKit.Label(p, p2, p3, p4)
	v.Thickness = thickness or math.max(1.4, p3 / 14)
	return label2
end
local function fmt(n: number)
	return HunterGuildConfig.Big(math.max(0, tonumber(n) or 0))
end
local function token(p, p2: number, options)
	local object = new("ImageLabel", {
		Name = "Token",
		Size = UDim2.fromOffset(p2, p2),
		BackgroundTransparency = 1,
		Image = HunterGuildAssets.Token,
		ScaleType = Enum.ScaleType.Fit,
	}, p)
	for k, option in pairs(options or {}) do
		object[k] = option
	end
	return object
end
local function touchOnly()
	local success, result = pcall(function()
		return UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end)
	if success then return result end
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end
local function mouseLive()
	local success, result = pcall(function()
		return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	end)
	if success then return result end
	return UserInputService.MouseEnabled
end

local v
local timeLeft = 0
local flag = false
local debounce = false

local xOffset = 1000
local yOffset = 760

local object = new("ScreenGui", {
	Name = "HunterGuildDim", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 54, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.None,
}, PlayerGui)
local gui = new("ScreenGui", {
	Name = "HunterGuildGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 55, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local guiObject = new("TextButton", {
	Name = "Dim",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = rgb(4, 4, 8),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
}, object)

local instance = new("TextButton", {
	Name = "Swallow",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
}, gui)
instance:SetAttribute("NoUIFeedback", true)
guiObject:SetAttribute("NoUIFeedback", true)
local object2 = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(xOffset, yOffset),
	BackgroundTransparency = 1,
}, gui)
local object3 = new("UIScale", { Name = "Fit" }, object2)
local object4 = new("CanvasGroup", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, object2)
local object5 = new("UIScale", { Name = "Pop" }, object4)
local object6 = new("Frame", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
}, object4)
corner(object6, 22)
grad(object6, rgb(26, 24, 34), rgb(16, 15, 22), rgb(10, 10, 14))

new("ImageLabel", {
	Name = "Warmth", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.3, 0, 0, 20), Size = UDim2.fromOffset(760, 300), BackgroundTransparency = 1,
	Image = ShopFxAssets.Glow, ImageColor3 = rgb(255, 196, 90), ImageTransparency = 0.9,
}, object6)
local object7 = new("Frame", {
	Name = "Rim",
	Position = UDim2.fromOffset(2, 2),
	Size = UDim2.new(1, -4, 1, -4),
	BackgroundTransparency = 1,
	ZIndex = 40,
}, object4)
corner(object7, 20)

local object8 = new("UIStroke", { Thickness = 2, Color = white, Transparency = 0 }, object7)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(232, 190, 104)), ColorSequenceKeypoint.new(0.35, rgb(150, 116, 62)),
		ColorSequenceKeypoint.new(1, rgb(104, 82, 50)),
	}),
}, object8)

local instance2 = new(
	"Frame",
	{ Name = "Header", Size = UDim2.new(1, 0, 0, 86), BackgroundTransparency = 1, ZIndex = 3 },
	object6
)
local label2 = label(instance2, "HUNTER GUILD", 40, {
	Name = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(24, 12),
	Size = UDim2.fromOffset(440, 42),
	ZIndex = 5,
}, 3)
grad(label2, rgb(255, 244, 206), color)
label(instance2, "Earn what cannot be bought.", 18, {
	Name = "Motto", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(26, 54), Size = UDim2.fromOffset(440, 22),
	TextColor3 = rgb(198, 190, 214),
	ZIndex = 5,
})
local object9 = new("Frame", {
	Name = "Balance",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -96, 0.5, 0),
	Size = UDim2.fromOffset(280, 64),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, instance2)
local guiObject2 = new("ImageLabel", {
	Name = "Flash", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -110, 0.5, 0), Size = UDim2.fromOffset(300, 130), BackgroundTransparency = 1,
	Image = ShopFxAssets.Glow, ImageColor3 = rgb(255, 210, 100), ImageTransparency = 1, ZIndex = 4,
}, object9)
local guiObject3 = token(object9, 56, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 0, 0.5, 0),
	ZIndex = 7,
})
local instance3 = new("UIScale", {}, guiObject3)
local guiObject4 = label(object9, "0", 38, {
	Name = "Amount", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -66, 0, 2),
	Size = UDim2.new(1, -66, 0, 40),
	ZIndex = 7,
}, 3)
grad(guiObject4, white, rgb(255, 226, 140))
local instance4 = new("UIScale", {}, guiObject4)
label(object9, "HUNTER TOKENS", 17, {
	Name = "Caption", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -66, 0, 42),
	Size = UDim2.new(1, -66, 0, 18), TextColor3 = color2,
	ZIndex = 7,
}, 1.2)
local currentKind = "quests"
local fn
local button = UIKit.Button(instance2, {
	name = "Quests",
	size = UDim2.fromOffset(124, 48),
	anchor = Vector2.new(0, 0.5),
	position = UDim2.new(0, 352, 0.5, -3),
	colors = UIKit.C.Yellow,
	text = "QUESTS",
	textSize = 21,
	z = 8,
	plain = true,
	onClick = function() fn("quests") end,
})
local button2 = UIKit.Button(instance2, {
	name = "Story",
	size = UDim2.fromOffset(124, 48),
	anchor = Vector2.new(0, 0.5),
	position = UDim2.new(0, 486, 0.5, -3),
	colors = UIKit.C.Grey,
	text = "STORY",
	textSize = 21,
	z = 8,
	plain = true,
	onClick = function() fn("story") end,
})
local guiObject5 = new("Frame", {
	Name = "Ready",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -6, 0, 4),
	Size = UDim2.fromOffset(24, 24),
	BackgroundColor3 = rgb(244, 52, 60),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 12,
}, button2.holder)
round(guiObject5)
new("UIStroke", { Thickness = 2.5, Color = rgb(18, 18, 22) }, guiObject5)
label(guiObject5, "!", 18, { Size = UDim2.fromScale(1, 1), ZIndex = 13 }, 1.5)
local function paintStory()
	local storyOn = LocalPlayer:GetAttribute("StoryOn") == true
	button2.holder.Visible = storyOn
	button.holder.Visible = storyOn
	guiObject5.Visible = storyOn and LocalPlayer:GetAttribute("StoryReady") ~= nil
	button.setColors(if currentKind == "quests" then UIKit.C.Yellow else UIKit.C.Grey)
	button2.setColors(if currentKind == "story" then UIKit.C.Purple else UIKit.C.Grey)
end
LocalPlayer:GetAttributeChangedSignal("StoryOn"):Connect(function()
	if LocalPlayer:GetAttribute("StoryOn") ~= true and currentKind == "story" then fn("quests") end
	paintStory()
end)
LocalPlayer:GetAttributeChangedSignal("StoryReady"):Connect(paintStory)
local result = UIKit.Close(object6, {
	px = 48,
	anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -24, 0, 43),
	z = 30,
})
local object10 = new("Frame", {
	Name = "Hairline",
	Position = UDim2.fromOffset(24, 86),
	Size = UDim2.new(1, -48, 0, 2),
	BackgroundColor3 = rgb(226, 182, 96),
	BorderSizePixel = 0,
	ZIndex = 3,
}, object6)
new("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.35),
		NumberSequenceKeypoint.new(0.8, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, object10)

local scrollingFrame = new("ScrollingFrame", {
	Name = "Body", Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, -8, 1, -100), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6,
	ScrollBarImageColor3 = rgb(214, 172, 92), ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, VerticalScrollBarInset = Enum.ScrollBarInset.None, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	ZIndex = 3,
}, object6)
new("UIPadding", {
	PaddingLeft = UDim.new(0, 24),
	PaddingRight = UDim.new(0, 16),
	PaddingTop = UDim.new(0, 10),
	PaddingBottom = UDim.new(0, 14),
}, scrollingFrame)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, scrollingFrame)

local guiObject6 = new("Frame", {
	Name = "StoryHome",
	Position = UDim2.new(0, 24, 0, 100),
	Size = UDim2.new(1, -48, 1, -118),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 3,
}, object6)
local storyJournal
local function fn2() end
fn = function(kind: string)
	if kind == "story" and LocalPlayer:GetAttribute("StoryOn") ~= true then kind = "quests" end
	currentKind = kind
	scrollingFrame.Visible = kind == "quests"
	guiObject6.Visible = kind == "story"
	if kind == "story" and not storyJournal then
		storyJournal = require(Shared:WaitForChild("StoryJournal")).New(guiObject6, 3, {
			replay = function(p: number)
				if LocalPlayer:GetAttribute("IsThrowing") or LocalPlayer:GetAttribute("InEncounter") then
					return
				end
				fn2()
				game:GetService("ReplicatedStorage")
					:WaitForChild("EternalEncounter")
					:WaitForChild("Story")
					:FireServer("replay", p)
			end,
		})
		storyJournal.Resize(yOffset < 560)
	end
	if storyJournal then storyJournal.Show(kind == "story") end
	paintStory()
end
paintStory()
local guiObject7 = new("TextButton", {
	Name = "StoryLine",
	Text = "",
	AutoButtonColor = false,
	LayoutOrder = 0,
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 3,
}, scrollingFrame)
corner(guiObject7, 14)
local grad2 = grad(guiObject7, rgb(92, 52, 158), rgb(40, 24, 74), nil, 0)
local object11 = new(
	"UIStroke",
	{ Thickness = 2, Color = rgb(170, 120, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	guiObject7
)
local guiObject8 = label(guiObject7, "", 15, {
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(18, 7),
	Size = UDim2.new(1, -190, 0, 18),
	ZIndex = 4,
})
local options = {
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(18, 25),
	Size = UDim2.new(1, -190, 0, 25),
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
}
local guiObject9 = label(guiObject7, "", 21, options, 2)
label(guiObject7, "SEE STORY  >", 19, {
	TextXAlignment = Enum.TextXAlignment.Right,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 0),
	Size = UDim2.new(0, 160, 1, 0),
	TextColor3 = rgb(226, 200, 255),
	ZIndex = 4,
}, 1.8)
guiObject7.Activated:Connect(function() fn("story") end)
local function paintStrip()
	local storyOn = LocalPlayer:GetAttribute("StoryOn") == true
	local chapter
	local storyReady = LocalPlayer:GetAttribute("StoryReady")
	local storyDone = LocalPlayer:GetAttribute("StoryDone") or 0
	if storyOn then
		local StoryConfig = require(Shared:WaitForChild("StoryConfig"))
		chapter = StoryConfig.Chapters[storyReady or storyDone + 1]
	end
	guiObject7.Visible = chapter ~= nil
	if not chapter then return end
	guiObject8.Text = "STORY  ·  CHAPTER " .. chapter.Numeral .. (storyReady and "  ·  READY!" or "")
	guiObject8.TextColor3 = if storyReady then rgb(255, 222, 120) else chapter.Color:Lerp(white, 0.3)
	guiObject9.Text = if storyReady then chapter.Ready else chapter.Goal
	grad2.Color = ColorSequence.new(chapter.Color:Lerp(rgb(70, 40, 130), 0.62), rgb(40, 24, 74))
	object11.Color = if storyReady then rgb(255, 214, 96) else chapter.Color:Lerp(rgb(90, 60, 150), 0.5)
end
for _, attributeName in { "StoryOn", "StoryReady", "StoryDone" } do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(paintStrip)
end
paintStrip()

local function section(p: string, layoutOrder: number)
	local object = new("Frame", {
		Name = "Section" .. layoutOrder,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, scrollingFrame)
	label(object, p, 20, {
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(0.5, 1),
		TextColor3 = rgb(236, 226, 200),
		ZIndex = 4,
	}, 1.6)
	return object, label(object, "", 17, {
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.62, 1),
		TextColor3 = color3,
		ZIndex = 4,
	}, 1.2)
end

local _, guiObject10 = section("GUILD ARMORY", 1)
guiObject10.Text = "Exclusive  ·  never sold for Robux"

local object12 = new("Frame", {
	Name = "Armory",
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	ZIndex = 3,
}, scrollingFrame)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14) }, object12)
local object13 = new("Frame", {
	Name = "Spears",
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 194),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, object12)
local guiObject11 = new("Frame", {
	Name = "Hero",
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 194),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 3,
}, object12)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 14),
}, object13)

local list = {}
local list2 = { "TIER I", "TIER II", "TIER III", "TIER IV  ·  NEW" }

local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local icons = require(Shared:WaitForChild("SpearHandlingConfig")).Icons or {}
local RewardShowcase = require(Shared:WaitForChild("RewardShowcase"))
local SpearOwnershipBadge = require(Shared:WaitForChild("SpearOwnershipBadge"))
local function benefitText(cfg): string
	local v = cfg.SpearId and SpearCatalog.Get(cfg.SpearId)
	if not v then return "" end
	local luckMultiplier = tonumber(v.LuckMultiplier) or 1
	local text
	if luckMultiplier == math.floor(luckMultiplier) then
		text = ("%d"):format(luckMultiplier)
	else
		text = (("%.2f"):format(luckMultiplier)):gsub("0$", "")
	end
	return ('<font color="#96ff5a">×%s Luck</font>\n<font color="#ffb43c">+%d%% Training%s</font>'):format(
		text,
		math.floor((tonumber(v.TrainingPowerBonus) or 0) * 100 + 0.5),
		UIKit.P(" Power", "")
	)
end
local function makeCards()
	for layoutOrder, cfg in ipairs(HunterGuildConfig.Current()) do
		local flag = layoutOrder > 3
		if flag then guiObject11.Visible = true end
		local flag2 = layoutOrder >= 3
		local root = new("Frame", {
			Name = "Spear" .. cfg.Key,
			LayoutOrder = layoutOrder,
			Size = if flag then UDim2.fromScale(1, 1) else UDim2.new(1 / 3, -10, 1, 0),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, if flag then guiObject11 else object13)
		local pop = new("UIScale", {}, root)
		corner(root, 16)

		grad(
			root,
			cfg.Bot:Lerp(rgb(20, 19, 28), if flag then 0.35 elseif flag2 then 0.72 else 0.82),
			if flag then rgb(48, 12, 18) else rgb(18, 17, 25),
			rgb(13, 12, 18)
		)
		local object = new("UIStroke", {
			Thickness = if flag2 then 2 else 1.4,
			Color = if flag then white elseif flag2 then rgb(240, 196, 96) else cfg.Top,
			Transparency = if flag2 then 0.05 else 0.6,
		}, root)
		local sheen
		if flag2 then
			sheen = new("UIGradient", {
				Color = if flag
					then ColorSequence.new({
						ColorSequenceKeypoint.new(0, rgb(120, 10, 14)),
						ColorSequenceKeypoint.new(0.42, rgb(255, 60, 24)),
						ColorSequenceKeypoint.new(0.5, rgb(255, 224, 170)),
						ColorSequenceKeypoint.new(0.58, rgb(255, 60, 24)),
						ColorSequenceKeypoint.new(1, rgb(120, 10, 14)),
					})
					else ColorSequence.new({
						ColorSequenceKeypoint.new(0, rgb(150, 100, 30)), ColorSequenceKeypoint.new(0.45, rgb(255, 214, 120)),
						ColorSequenceKeypoint.new(0.5, rgb(255, 250, 220)), ColorSequenceKeypoint.new(0.55, rgb(255, 214, 120)), ColorSequenceKeypoint.new(1, rgb(150, 100, 30)),
					}),
			}, object)
		end
		local object14 = new("Frame", {
			Name = "Stage",
			Size = if flag then UDim2.new(0, 260, 1, 0) else UDim2.new(0.46, 0, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			ZIndex = 4,
		}, root)
		local glow = new("ImageLabel", {
			Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.52, 0.5), Size = UDim2.fromOffset(200, 200), BackgroundTransparency = 1,
			Image = ShopFxAssets.Glow, ImageColor3 = cfg.Glow, ImageTransparency = if flag2 then 0.62 else 0.74, ZIndex = 4,
		}, object14)
		local art = new("ImageLabel", {
			Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.52, 0.5), Size = UDim2.fromOffset(136, 136), BackgroundTransparency = 1,
			Image = icons[cfg.SpearId or ""] or HudAssets.Icons.Spear, ImageColor3 =
				if icons[cfg.SpearId or ""] then white else cfg.Top,
			ScaleType = Enum.ScaleType.Fit, ZIndex = 5,
		}, object14)

		if cfg.SpearId then
			SpearOwnershipBadge.Attach(root, cfg.SpearId, {
				anchor = Vector2.new(0.5, 1),
				position = UDim2.new(0.5, 0, 1, -7),
				fill = true,
				inset = 18,
				height = 22,
				textSize = 15,
				z = 7,
			})
		end

		local object15 = new("Frame", {
			Name = "Info",
			Position = if flag then UDim2.fromOffset(260, 0) else UDim2.fromScale(0.46, 0),
			Size = if flag then UDim2.new(1, -278, 1, 0) else UDim2.new(0.54, -12, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 5,
		}, root)
		label(object15, list2[layoutOrder] or "", 17, {
			Name = "Tier", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 18),
			TextColor3 = if flag2 then color else cfg.Top:Lerp(white, 0.2),
			ZIndex = 6,
		}, 1.2)
		local name = label(object15, cfg.Name, 26, {
			Name = "Name",
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(0, 34),
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 6,
		}, 2.2)
		new("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 12 }, name)
		name.TextScaled = true
		name.TextTruncate = Enum.TextTruncate.None

		local object16 = new("Frame", {
			Name = "Price",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 8),
			Size = UDim2.fromOffset(84, 24),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, object15)
		token(object16, 24, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), ZIndex = 7 })
		label(object16, fmt(cfg.Price), 21, {
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -28, 1, 0),
			TextColor3 = rgb(255, 222, 120),
			ZIndex = 7,
		}, 2)
		local ben = label(
			object15,
			if flag then benefitText(cfg):gsub("\n", "     ") .. (cfg.SpearId and require(Shared:WaitForChild("WeaponStyle")).AutoPerfect(cfg.SpearId) and '     <font color="#8fe9ff">Every throw PERFECT</font>' or "") .. "\n" .. (cfg.Line or "") else benefitText(cfg),
			16,
			{
				Name = "Benefit", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 38),
				ZIndex = 6,
			},
			1.3
		)
		ben.RichText = true
		ben.TextScaled = true
		new("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 11 }, ben)

		local status = new("Frame", {
			Name = "Status",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -40),
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, object15)
		local bar = new("Frame", {
			Name = "Bar",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -4),
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundColor3 = rgb(40, 38, 52),
			BorderSizePixel = 0,
			ZIndex = 7,
		}, status)
		round(bar)
		local fill = new("Frame", {
			Name = "Fill",
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, bar)
		round(fill)
		grad(fill, cfg.Top, cfg.Bot, nil, 0)
		local barText = label(status, "", 17, {
			Name = "Count",
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.new(1, 0, 0, 20),
			TextColor3 = rgb(214, 210, 230),
			ZIndex = 7,
		}, 1.2)
		local tag = label(status, "", 18, {
			Name = "Tag",
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.fromScale(1, 1),
			TextColor3 = color3,
			ZIndex = 7,
			Visible = false,
		})
		local btn = UIKit.Button(status, {
			name = "Buy",
			size = UDim2.new(1, 0, 0, 44),
			anchor = Vector2.new(0, 1),
			position = UDim2.new(0, 0, 1, 0),
			colors = UIKit.C.Green,
			text = "BUY",
			textSize = 22,
			z = 8,
		})
		btn.holder.Visible = false
		local equip = UIKit.Button(status, {
			name = "Equip",
			size = UDim2.new(1, 0, 0, 44),
			anchor = Vector2.new(0, 1),
			position = UDim2.new(0, 0, 1, 0),
			colors = UIKit.C.Blue,
			text = "EQUIP",
			textSize = 22,
			z = 8,
		})
		equip.holder.Visible = false
		table.insert(list, {
			cfg = cfg,
			root = root,
			pop = pop,
			art = art,
			glow = glow,
			name = name,
			status = status,
			bar = bar,
			fill = fill,
			barText = barText,
			tag = tag,
			btn = btn,
			stateTag = "",
			sheen = sheen,
			equip = equip,
			ben = ben,
		})
	end
end
makeCards()

local guiObject12 = new("Frame", {
	Name = "NewSpears",
	LayoutOrder = -1,
	Size = UDim2.new(1, 0, 0, 78),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = not SpearCatalog.GuildSwapped(),
	ZIndex = 3,
}, scrollingFrame)
if guiObject12.Visible then
	corner(guiObject12, 16)
	grad(guiObject12, rgb(120, 34, 18), rgb(66, 22, 60), rgb(20, 40, 110), 0)
	new(
		"UIStroke",
		{ Thickness = 2.5, Color = rgb(255, 196, 84), ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		guiObject12
	)
	for i, newSpear in ipairs(HunterGuildConfig.NewSpears) do
		if i > 3 then
			break
		end
		local xOffset2 = 46 + (i - 1) * 62
		new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, xOffset2, 0.5, 0),
			Size = UDim2.fromOffset(110, 110),
			BackgroundTransparency = 1,
			Image = ShopFxAssets.Glow,
			ImageColor3 = newSpear.Glow,
			ImageTransparency = 0.35,
			ZIndex = 4,
		}, guiObject12)
		new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, xOffset2, 0.5, 0),
			Size = UDim2.fromOffset(80, 74),
			Rotation = 6,
			BackgroundTransparency = 1,
			Image = icons[newSpear.SpearId or ""] or HudAssets.Icons.Spear,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 5,
		}, guiObject12)
	end
	label(guiObject12, "3 NEW SPEARS ARE COMING", 25, {
		Name = "Head",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(228, 13),
		Size = UDim2.new(1, -440, 0, 28),
		TextColor3 = rgb(255, 226, 140),
		ZIndex = 5,
	}, 2.2)
	label(guiObject12, "The old three leave for good. You keep yours, and all your tokens.", 17, {
		Name = "Sub",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(228, 43),
		Size = UDim2.new(1, -440, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	})
	local guiObject13 = label(guiObject12, "", 38, {
		Name = "Clock",
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.fromOffset(200, 46),
		ZIndex = 5,
	}, 3)
	task.spawn(function()
		while guiObject12.Parent and not SpearCatalog.GuildSwapped() do
			local seconds = math.max(0, math.ceil(SpearCatalog.GuildSwapAt - SpearCatalog.GuildNow()))
			if seconds >= 86400 then
				guiObject13.Text = ("%dd %02d:%02d"):format(
					seconds // 86400,
					seconds % 86400 // 3600,
					seconds % 3600 // 60
				)
			else
				guiObject13.Text = ("%02d:%02d:%02d"):format(seconds // 3600, seconds % 3600 // 60, seconds % 60)
			end
			guiObject13.TextColor3 = if seconds <= 600 and seconds % 2 == 0 then rgb(255, 120, 90) else white
			task.wait(0.25)
		end
		guiObject12.Visible = false
	end)
end

local _, guiObject13 = section("CONTRACTS", 3)

local states = {}
local function setRefreshLook(p, refreshLook: boolean)
	local flag = v ~= nil and (tonumber(v.rr) or 0) > 0
	p.refreshIcon.ImageColor3 = if not flag then rgb(110, 106, 126)
		elseif refreshLook then white
		else rgb(214, 208, 232)
	p.refresh.BackgroundColor3 = if refreshLook and flag then rgb(58, 56, 76) else rgb(36, 34, 48)
end
for i, v2 in ipairs(HunterGuildConfig.Order) do
	local entry = HunterGuildConfig.Diff[v2]
	local root = new("Frame", {
		Name = v2,
		LayoutOrder = 3 + i,
		Size = UDim2.new(1, 0, 0, 100),
		BackgroundColor3 = rgb(24, 23, 33),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, scrollingFrame)
	corner(root, 14)
	local pop = new("UIScale", {}, root)
	local stroke = new("UIStroke", { Thickness = 1.2, Color = rgb(70, 66, 90), Transparency = 0.35 }, root)

	local wash = new("Frame", {
		Name = "Wash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color4,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, root)
	corner(wash, 14)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 0.82),
		}),
	}, wash)
	local content = new("CanvasGroup", {
		Name = "Content",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, root)

	local object14 = new("Frame", {
		Name = "Left",
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -330, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, content)
	local object15 = new("Frame", {
		Name = "Dot",
		Position = UDim2.fromOffset(0, 17),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = entry.Top,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, object14)
	round(object15)

	label(object14, entry.Label, 17, {
		Name = "Difficulty",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.fromOffset(200, 20),
		TextColor3 = entry.Top,
		ZIndex = 5,
	}, 1.2)
	local text = label(object14, "", 26, {
		Name = "Objective",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 5,
	}, 2)
	new("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 17 }, text)
	text.TextScaled = true
	local bar = new("Frame", {
		Name = "Bar",
		Position = UDim2.fromOffset(0, 74),
		Size = UDim2.new(1, -120, 0, 10),
		BackgroundColor3 = rgb(44, 42, 58),
		BorderSizePixel = 0,
		ZIndex = 5,
	}, object14)
	round(bar)
	local fill = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, bar)
	round(fill)
	local fillGrad = grad(fill, entry.Top, entry.Bot, nil, 0)
	local count = label(object14, "0 / 0", 18, {
		Name = "Count", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 67),
		Size = UDim2.fromOffset(110, 22), TextColor3 = rgb(226, 222, 240), ZIndex = 5,
	})
	local check = new("ImageLabel", {
		Name = "Check", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0, 79), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
		Image = HunterGuildAssets.Check, ImageColor3 = color4, Visible = false, ZIndex = 6,
	}, object14)
	local object16 = new("Frame", {
		Name = "Reward",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -170, 0.5, 0),
		Size = UDim2.fromOffset(130, 52),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, content)
	local rewardIcon = token(object16, 44, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ZIndex = 6,
	})
	local rewardAmt = label(object16, "+" .. entry.Reward, 32, {
		Name = "Amount", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -52, 1, 0),
		TextColor3 = rgb(255, 222, 116),
		ZIndex = 6,
	}, 2.4)
	local claim = UIKit.Button(content, {
		name = "Claim",
		size = UDim2.fromOffset(140, 56),
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -18, 0.5, -3),
		colors = UIKit.C.Green,
		text = "CLAIM",
		textSize = 26,
		z = 8,
	})

	claim.holder.Visible = false
	local refresh = new("Frame", {
		Name = "Replace",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -60, 0.5, 0),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = rgb(36, 34, 48),
		BorderSizePixel = 0,
		ZIndex = 7,
	}, content)
	round(refresh)
	new("UIStroke", { Thickness = 1.2, Color = rgb(96, 92, 120), Transparency = 0.3 }, refresh)
	local refreshPop = new("UIScale", {}, refresh)
	local refreshIcon = new("ImageLabel", {
		Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.56, 0.56), BackgroundTransparency = 1,
		Image = HunterGuildAssets.Refresh, ImageColor3 = rgb(214, 208, 232), ZIndex = 8,
	}, refresh)
	local refreshHit = new("TextButton", {
		Name = "Hit",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(64, 64),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
	}, refresh)

	local tip = new("Frame", {
		Name = "Tip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, -10, 0.5, 0),
		Size = UDim2.fromOffset(170, 30),
		BackgroundColor3 = rgb(10, 10, 14),
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 20,
	}, refresh)
	corner(tip, 8)
	label(tip, "Replace Contract", 16, { Size = UDim2.fromScale(1, 1), ZIndex = 21 }, 1)

	local confirm = new("Frame", {
		Name = "Confirm",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(16, 15, 22),
		BackgroundTransparency = 0,
		Visible = false,
		ZIndex = 30,
	}, root)
	corner(confirm, 14)
	new("UIStroke", { Thickness = 1.4, Color = rgb(255, 170, 70), Transparency = 0.25 }, confirm)
	label(confirm, "Replace this contract?", 24, {
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(20, 16),
		Size = UDim2.new(1, -330, 0, 28),
		ZIndex = 31,
	}, 2)
	local confirmSub = label(confirm, "", 17, {
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, 50), Size = UDim2.new(1, -330, 0, 40), TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = rgb(255, 196, 120),
		ZIndex = 31,
	}, 1.2)
	local confirmYes = UIKit.Button(confirm, {
		name = "Yes",
		size = UDim2.fromOffset(150, 52),
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -140, 0.5, -3),
		colors = UIKit.C.Orange,
		text = "REPLACE",
		textSize = 22,
		z = 32,
	})

	local confirmNo = UIKit.Button(confirm, {
		name = "No",
		size = UDim2.fromOffset(110, 52),
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -18, 0.5, -3),
		colors = UIKit.C.Grey,
		text = "KEEP",
		textSize = 22,
		z = 32,
	})

	local state = {
		diff = v2, root = root, content = content, pop = pop, stroke = stroke, wash = wash, text = text, bar = bar, fill = fill,
		fillGrad = fillGrad, count = count, check = check, rewardAmt = rewardAmt, rewardIcon = rewardIcon, claim = claim, refresh = refresh, refreshHit = refreshHit,
		refreshIcon = refreshIcon, refreshPop = refreshPop, tip = tip, confirm = confirm, confirmSub = confirmSub, confirmYes = confirmYes, confirmNo = confirmNo,
		confirmUntil = 0,
		seq = nil,
		done = false,
		p = 0,
		n = 1,
		hold = false,
	}

	states[v2] = state

	confirm:GetPropertyChangedSignal("Visible"):Connect(function()
		content.Visible = not confirm.Visible
	end)
	refreshHit.MouseEnter:Connect(function()
		if not mouseLive() then
			return
		end
		tip.Visible = true
		setRefreshLook(state, true)
		if not reducedMotion() then
			tw(refreshPop, 0.12, { Scale = 1.08 })
		end
		pcall(UIFeedback.Play, "Hover")
	end)
	refreshHit.MouseLeave:Connect(function()
		tip.Visible = false
		setRefreshLook(state, false)
		tw(refreshPop, 0.12, { Scale = 1 })
	end)
	refreshHit.MouseButton1Down:Connect(function()
		if not reducedMotion() then
			tw(refreshPop, 0.06, { Scale = 0.92 })
		end
	end)
	refreshHit.MouseButton1Up:Connect(function()
		tw(refreshPop, 0.12, { Scale = 1 })
	end)
end

local function serverNow()
	return os.time() + timeLeft
end
local function hm(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local hours, minutes = seconds // 3600, seconds % 3600 // 60
	if hours > 0 then return ("%dh %02dm"):format(hours, minutes) end
	return ("%dm %02ds"):format(minutes, seconds % 60)
end
local v2 = 0
local renderSteppedConnection
local function countTo(tokens: number, p: number)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	local v = v2
	v2 = tokens
	if reducedMotion() or p <= 0 or tokens == v then
		guiObject4.Text = fmt(tokens)
		return
	end
	local startTime = os.clock()
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local progress = math.clamp((os.clock() - startTime) / p, 0, 1)
		guiObject4.Text = fmt(math.floor(v + (tokens - v) * (1 - (1 - progress) ^ 3) + 0.5))
		if progress >= 1 and renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end)
end
local flag2 = false
local function paintBalance()
	if flag2 then return end
	local tokens = v and tonumber(v.tokens) or 0
	if renderSteppedConnection and tokens == v2 then return end
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	v2 = tokens
	guiObject4.Text = fmt(tokens)
end

local function paintSpears()
	local tokens = v and tonumber(v.tokens) or 0
	if flag2 then tokens = v2 end
	for i, item in ipairs(list) do
		local spear = v and v.spears and v.spears[i]
		local owned = spear and spear.owned == true
		local available = spear and spear.available == true
		if spear and spear.name then item.name.Text = spear.name end

		local stateTag = owned and "owned"
			or not available and "soon"
			or tokens >= item.cfg.Price and "buy"
			or "progress"
		item.stateTag = stateTag
		local xScale = math.clamp(tokens / item.cfg.Price, 0, 1)
		item.btn.holder.Visible = stateTag == "buy"
		item.bar.Visible = stateTag == "progress" or stateTag == "soon"
		item.barText.Visible = item.bar.Visible

		local v3 = owned and item.cfg.SpearId ~= nil and LocalPlayer:GetAttribute("EquippedSpearId") == item.cfg.SpearId
		item.tag.Visible = stateTag == "owned" and v3
		item.equip.holder.Visible = stateTag == "owned" and not v3
		if stateTag == "owned" then
			item.tag.Text = "EQUIPPED"
			item.tag.TextColor3 = color4
		end
		if stateTag == "soon" then
			item.barText.Text = xScale >= 1 and "Ready  ·  coming soon"
				or fmt(math.min(tokens, item.cfg.Price)) .. " / " .. fmt(item.cfg.Price) .. "  ·  soon"
		elseif stateTag == "progress" then
			item.barText.Text = fmt(tokens) .. " / " .. fmt(item.cfg.Price)
		end
		item.fill.Size = UDim2.fromScale(xScale, 1)
		item.fill.Visible = xScale > 0.001
		item.art.ImageTransparency = if stateTag == "soon" then 0.12 else 0
	end
end

local function contractOf(p: string)
	for _, v3 in ipairs(v and v.contracts or {}) do
		if v3.d == p then return v3 end
	end
	return nil
end
local function paintRow(state, flag: boolean)
	local contract = contractOf(state.diff)
	local entry = HunterGuildConfig.Diff[state.diff]
	if contract then
		state.seq = contract.s
		state.text.Text = contract.text or ""
		state.n, state.p = math.max(1, tonumber(contract.n) or 1), math.max(0, tonumber(contract.p) or 0)
		state.rewardAmt.Text = "+" .. tostring(contract.r or entry.Reward)
	else
		state.seq = nil
		state.text.Text = "..."
		state.n, state.p = 1, 0
	end
	local xScale = math.clamp(state.p / state.n, 0, 1)
	local done = state.done
	state.done = contract ~= nil and state.p >= state.n
	if flag then
		tw(state.fill, 0.3, { Size = UDim2.fromScale(xScale, 1) })
	else
		state.fill.Size = UDim2.fromScale(xScale, 1)
	end
	state.fill.Visible = xScale > 0
	state.fillGrad.Color = if state.done
		then ColorSequence.new(rgb(170, 245, 110), rgb(70, 190, 60))
		else ColorSequence.new(entry.Top, entry.Bot)
	state.count.Text = if contract and contract.claimed then "CLAIMED" elseif state.done then "COMPLETE" else fmt(state.p) .. " / " .. fmt(state.n)
	state.count.TextColor3 = if state.done then color4 else rgb(226, 222, 240)
	state.count.Position = UDim2.new(1, if state.done then -26 else 0, 0, state.count.Position.Y.Offset)
	state.check.Visible = state.done
	state.claim.holder.Visible = state.done and not contract.claimed
	state.refresh.Visible = contract ~= nil and not state.done
	state.stroke.Color = if state.done then rgb(120, 220, 110) else rgb(70, 66, 90)
	state.stroke.Transparency = if state.done then 0.1 else 0.35
	state.wash.BackgroundTransparency = if state.done then 0 else 1
	if state.done then state.confirm.Visible = false end
	setRefreshLook(state, false)
	if state.done and not done and flag and not reducedMotion() then
		state.pop.Scale = 0.97
		tw(state.pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end
local function paintContracts(flag: boolean)
	for _, key in ipairs(HunterGuildConfig.Order) do
		if not states[key].hold then paintRow(states[key], flag) end
	end
end
local function paintReplace()
	if not v then
		guiObject13.Text = ""
		return
	end
	local rr = tonumber(v.rr) or 0
	local rrMax = tonumber(v.rrMax) or 3
	local text = ("Free replacements %d/%d"):format(rr, rrMax)
	if v.rrNext then
		text ..= ("  ·  refills in %s"):format(hm(v.rrNext - serverNow()))
	end
	guiObject13.Text = text
end
local function paint(flag: boolean?)
	paintBalance()
	paintSpears()
	paintContracts(flag == true)
	paintReplace()
end

local lastCompact
local function setCompact(compact: boolean)
	if compact == lastCompact then return end
	lastCompact = compact
	local yOffset = if compact then 64 else 86
	instance2.Size = UDim2.new(1, 0, 0, yOffset)
	label2.Position = UDim2.fromOffset(24, if compact then 14 else 12)
	local motto = instance2:FindFirstChild("Motto")
	if motto then motto.Visible = not compact end
	result.holder.Position = UDim2.new(1, -24, 0, yOffset / 2)
	object10.Position = UDim2.fromOffset(24, yOffset)
	guiObject6.Position = UDim2.new(0, 24, 0, yOffset + (compact and 8 or 14))
	guiObject6.Size = UDim2.new(1, -48, 1, -(yOffset + (compact and 20 or 32)))
	if storyJournal then storyJournal.Resize(compact) end
	scrollingFrame.Position = UDim2.fromOffset(0, yOffset + 2)
	scrollingFrame.Size = UDim2.new(1, -8, 1, -(yOffset + 8))
	local uiPadding = scrollingFrame:FindFirstChildOfClass("UIPadding")
	if uiPadding then
		uiPadding.PaddingTop = UDim.new(0, if compact then 6 else 10)
		uiPadding.PaddingBottom = UDim.new(0, if compact then 8 else 14)
	end
	local uiListLayout = scrollingFrame:FindFirstChildOfClass("UIListLayout")
	if uiListLayout then uiListLayout.Padding = UDim.new(0, if compact then 7 else 10) end

	local yOffset2 = if compact then 84 else 100

	for _, key in ipairs(HunterGuildConfig.Order) do
		local state = states[key]
		state.root.Size = UDim2.new(1, 0, 0, yOffset2)
		local left = state.content:FindFirstChild("Left")
		if left then
			local function at(childName: string, yOffset: number)
				local child = left:FindFirstChild(childName)
				if child then
					child.Position = UDim2.new(child.Position.X.Scale, child.Position.X.Offset, 0, yOffset)
				end
			end

			at("Dot", if compact then 13 else 17)
			at("Difficulty", if compact then 8 else 12)
			at("Objective", if compact then 27 else 34)
			at("Bar", if compact then 63 else 74)
			at("Count", if compact then 56 else 67)
			at("Check", if compact then 68 else 79)
		end
	end
	object13.Size = UDim2.new(1, 0, 0, if compact then 150 else 194)
	guiObject11.Size = UDim2.new(1, 0, 0, if compact then 152 else 192)
	for _, item in ipairs(list) do
		local flag = item.root.Parent == guiObject11
		item.art.Size = UDim2.fromOffset(
			if flag then (if compact then 162 else 206) elseif compact then 106 else 136,
			if flag then (if compact then 162 else 206) elseif compact then 106 else 136
		)
		item.art.Rotation = if flag then 38 else 0
		if flag then item.art.Position = UDim2.fromScale(0.5, 0.43) end
		item.glow.Size = UDim2.fromOffset(if compact then 160 else 200, if compact then 160 else 200)
		local info = item.root:FindFirstChild("Info")
		if info then
			local tier = info:FindFirstChild("Tier")
			local name = info:FindFirstChild("Name")
			local price = info:FindFirstChild("Price")
			local status = info:FindFirstChild("Status")
			if tier then tier.Position = UDim2.fromOffset(0, if compact then 8 else 14) end
			if name then name.Position = UDim2.fromOffset(0, if compact then 24 else 34) end

			if price then price.Position = UDim2.new(1, 0, 0, if compact then 4 else 8) end
			local benefit = info:FindFirstChild("Benefit")
			if benefit then
				benefit.Position = UDim2.fromOffset(0, if compact then 50 else 66)
				benefit.Size = UDim2.new(1, 0, 0, if compact then 28 else 38)
			end
			if status then status.Position = UDim2.new(0, 0, 1, if compact then -28 else -40) end
		end
	end
end
local function fit()
	local absoluteSize = gui.AbsoluteSize
	if absoluteSize.X < 2 or absoluteSize.Y < 2 then return end
	local v = touchOnly() or absoluteSize.Y < 500

	local scale = math.min(absoluteSize.Y / 700, absoluteSize.X / 1060)

	if v then scale = math.min(scale, absoluteSize.Y / 760, absoluteSize.X / 1120) end
	scale = math.clamp(scale, if v then 0.66 else 0.62, 1.15)
	object3.Scale = scale

	local ratio, ratio2 = absoluteSize.X / scale, absoluteSize.Y / scale

	xOffset = math.min(
		1000,
		math.floor(
			ratio * (if UIKit.OnPhone() then math.clamp(0.79, math.min(890 / ratio, 0.9), 0.9) else v and 0.9 or 0.92)
		)
	)
	yOffset = math.min(760, math.floor(ratio2 * (v and 0.95 or 1) - (v and 0 or 36)))
	object2.Size = UDim2.fromOffset(xOffset, yOffset)
	setCompact(yOffset < 560)
	local v3 = if v then 64 else 48
	result.holder.Size = UDim2.fromOffset(v3, v3)
	for _, key in ipairs(HunterGuildConfig.Order) do
		local state = states[key]
		state.claim.holder.Size = if v then UDim2.fromOffset(156, 64) else UDim2.fromOffset(140, 56)
		state.confirmYes.holder.Size = if v then UDim2.fromOffset(150, 64) else UDim2.fromOffset(150, 52)
		state.confirmNo.holder.Size = if v then UDim2.fromOffset(110, 64) else UDim2.fromOffset(110, 52)
		state.refreshHit.Size = UDim2.fromOffset(if v then 72 else 64, if v then 72 else 64)
	end
	for _, item in ipairs(list) do
		item.btn.holder.Size = UDim2.new(1, 0, 0, if v then 48 else 44)

		item.btn.hit.Position = UDim2.fromOffset(0, if v then -16 else 0)
		item.btn.hit.Size = UDim2.new(1, 0, 1, if v then 16 else 0)
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local function sceneBusy(): boolean
	if LocalPlayer:GetAttribute("IsThrowing") == true or LocalPlayer:GetAttribute("InThrowCinematic") == true then
		return true
	end
	local throwMode = LocalPlayer:GetAttribute("ThrowMode")
	return throwMode ~= nil and throwMode ~= "idle"
end
local function adopt(data)
	if type(data) == "table" and data.ok ~= false and type(data.contracts) == "table" then
		v = data
		if type(data.now) == "number" then timeLeft = data.now - os.time() end
	elseif type(data) == "table" and type(data.state) == "table" then
		v = data.state
		if type(data.state.now) == "number" then timeLeft = data.state.now - os.time() end
	end
end
local renderSteppedConnection2
local count = 0
local function closeConfirms()
	for _, key in ipairs(HunterGuildConfig.Order) do
		states[key].confirm.Visible = false
		states[key].confirmUntil = 0
	end
end
local function openMenu(p: string?): boolean
	if flag then
		if p then fn(p) end
		return true
	end
	if
		LocalPlayer:GetAttribute("HunterGuildOn") ~= true
		or LocalPlayer:GetAttribute("DataLoaded") ~= true
		or sceneBusy()
	then
		return false
	end
	flag = true
	MenuMotion.Opened("HunterGuild")
	count += 1
	UIFeedback.Open()
	pcall(function() UIFeedback.Focus(true) end)
	closeConfirms()
	paint(nil)
	fn(p or LocalPlayer:GetAttribute("StoryReady") and "story" or "quests")
	gui.Enabled = true
	object.Enabled = true
	fit()
	task.defer(fit)
	scrollingFrame.CanvasPosition = Vector2.zero
	reducedMotion()

	guiObject.BackgroundTransparency = 1
	tw(guiObject, MenuMotion.BLUR_IN, { BackgroundTransparency = 0.5 })

	for _, item in ipairs(list) do
		item.pop.Scale = 1
	end
	for _, key in ipairs(HunterGuildConfig.Order) do
		states[key].pop.Scale = 1
	end
	MenuMotion.PlayOpen(object5, object4)
	pcall(function()
		if require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
			GuiService.SelectedObject = result.hit
		end
	end)
	task.spawn(function()
		local success, result = pcall(function() return HunterGuild:InvokeServer("State") end)
		if success and type(result) == "table" and result.ok then
			adopt(result)
		elseif flag then
			NoticeBanner.Show("HUNTER GUILD", "Couldn't load the contracts. Please reopen the guild.", "warn", 3)
		end
		if flag then
			paint(nil)
		end
	end)

	local startTime = os.clock()
	local elapsed = 0
	if renderSteppedConnection2 then renderSteppedConnection2:Disconnect() end
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function(dt)
		local elapsed2 = os.clock() - startTime
		if not reducedMotion() then
			for i, item in ipairs(list) do
				item.art.Position = UDim2.fromScale(0.52, math.sin(elapsed2 * 1.5 + i * 1.7) * 0.02 + 0.5)
				item.art.Rotation = math.sin(elapsed2 * 1 + i * 2) * 2.5 + -6
				if item.sheen then item.sheen.Rotation = elapsed2 * 40 % 360 end
			end
		end
		elapsed += dt
		if elapsed >= 1 then
			elapsed = 0
			paintReplace()
			for _, key in ipairs(HunterGuildConfig.Order) do
				local state = states[key]
				if state.confirm.Visible and os.clock() > state.confirmUntil then
					state.confirm.Visible = false
				end
			end
		end
	end)
	pcall(function() UIFeedback.PopText(gui, 0.3) end)
	return true
end
local function closeMenu()
	if not flag then return end
	flag = false
	UIFeedback.Close()
	pcall(function() UIFeedback.Focus(false) end)
	pcall(function()
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
	end)
	count += 1
	local thisCount = count
	MenuMotion.Closed("HunterGuild")
	if storyJournal then
		storyJournal.Show(false)
		guiObject6.Visible = currentKind == "story"
	end
	tw(guiObject, MenuMotion.CLOSE_TIME, { BackgroundTransparency = 1 })
	MenuMotion.PlayClose(object5, object4, function()
		if count == thisCount and not flag then
			gui.Enabled = false
			object.Enabled = false
			if renderSteppedConnection2 then
				renderSteppedConnection2:Disconnect()
				renderSteppedConnection2 = nil
			end
		end
	end)
end
result.hit.Activated:Connect(function() closeMenu() end)
fn2 = closeMenu
MenuMotion.Register("HunterGuild", { gui = gui, close = function() closeMenu() end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then closeMenu() end
end)

local function request(p: string, p2, body)
	if debounce then return nil end
	debounce = true
	local success, result = pcall(function() return HunterGuild:InvokeServer(p, p2, body) end)
	debounce = false
	if not success then
		UIFeedback.Error()
		NoticeBanner.Show("HUNTER GUILD", "Couldn't reach the server, try again.", "warn", 3)
		return nil
	end
	if type(result) == "table" and result.ok == false and result.reason ~= "busy" then
		UIFeedback.Error()
		if result.msg and result.msg ~= "" then
			NoticeBanner.Show("HUNTER GUILD", tostring(result.msg), "warn", 3)
		end
	end
	return result
end

local guiObject14 = new(
	"Frame",
	{ Name = "Burst", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 },
	gui
)
local function centerOf(guiObject)
	return guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2 - guiObject14.AbsolutePosition
end
local function flashBalance()
	if reducedMotion() then
		return
	end
	guiObject2.ImageTransparency = 0.35
	tw(guiObject2, 0.55, { ImageTransparency = 1 })
	instance4.Scale = 1.14
	tw(instance4, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function tokenBurst(rewardIcon, reward: number, callback)
	local center = centerOf(rewardIcon)
	local center2 = centerOf(guiObject3)
	local clamped = math.max(22, guiObject3.AbsoluteSize.X * 0.62)
	local clamped2 = math.clamp(math.floor(reward / 10 + 4), 5, 12)
	local flag = true
	for i = 1, clamped2 do
		local duration = (i - 1) * 0.035
		task.delay(duration, function()
			local instance = new("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(clamped, clamped),
				BackgroundTransparency = 1,
				Image = HunterGuildAssets.Token,
				ZIndex = 51,
			}, guiObject14)
			local object = new("UIScale", { Scale = 0.4 }, instance)
			local scale = object3.Scale
			local distance = (center2 - center).Magnitude
			local vector2 = Vector2.new((math.random() - 0.5) * 90 * scale, (math.random() - 0.6) * 60 * scale)
			local sum = (center + center2) / 2
				+ Vector2.new((math.random() - 0.5) * 0.3 * distance, -(0.08 + math.random() * 0.12) * distance)
			local v = 0.42 + math.random() * 0.14
			local startTime = os.clock()
			local renderSteppedConnection
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local progress = math.clamp((os.clock() - startTime) / v, 0, 1)
				local product = progress * progress * (3 - progress * 2)
				local sum2 = center + vector2 * math.min(1, progress * 4)
				local vector = (1 - product) ^ 2 * sum2
					+ (1 - product) * 2 * product * sum
					+ product * product * center2
				local absoluteSize = guiObject14.AbsoluteSize
				instance.Position = UDim2.fromScale(
					vector.X / math.max(1, absoluteSize.X),
					vector.Y / math.max(1, absoluteSize.Y)
				)
				object.Scale = if progress < 0.2 then progress * 3.5 + 0.4 else 1.1 - product * 0.35
				instance.Rotation = (1 - product) * 40 * (i % 2 == 0 and 1 or -1)
				if progress >= 1 then
					renderSteppedConnection:Disconnect()
					instance:Destroy()
					if flag then
						flag = false
						callback()
					end
					if not reducedMotion() then
						instance3.Scale = 1.16
						tw(instance3, 0.16, { Scale = 1 })
					end
				end
			end)
		end)
	end
end

local function swapRow(state)
	if reducedMotion() then
		state.hold = false
		paintRow(state, false)
	else
		tw(
			state.content,
			0.14,
			{ GroupTransparency = 1, Position = UDim2.fromScale(-0.04, 0) },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)
		task.delay(0.15, function()
			state.hold = false
			paintRow(state, false)
			state.content.Position = UDim2.fromScale(0.05, 0)
			tw(state.content, 0.22, { GroupTransparency = 0, Position = UDim2.fromScale(0, 0) })
		end)
	end
end

local SoundService = game:GetService("SoundService")
local function playClaimSound()
	local claimSound = HunterGuildAssets.ClaimSound
	if type(claimSound) ~= "string" or claimSound == "" then return end
	if UIFeedback.Enabled == false or (tonumber(UIFeedback.Volume) or 1) <= 0 then return end
	local hunterTokenClaim = Instance.new("Sound")
	hunterTokenClaim.Name = "HunterTokenClaim"
	hunterTokenClaim.SoundId = claimSound
	hunterTokenClaim.PlaybackSpeed = 1
	hunterTokenClaim.Volume = (tonumber(HunterGuildAssets.ClaimVolume) or 0.7) * (tonumber(UIFeedback.Volume) or 1)
	local uiSounds = SoundService:FindFirstChild("UISounds")
	if uiSounds and uiSounds:IsA("SoundGroup") then hunterTokenClaim.SoundGroup = uiSounds end
	hunterTokenClaim.Parent = SoundService
	hunterTokenClaim.Ended:Once(function() hunterTokenClaim:Destroy() end)
	task.delay(8, function()
		if hunterTokenClaim.Parent then hunterTokenClaim:Destroy() end
	end)
	hunterTokenClaim:Play()
end

for _, v3 in ipairs(HunterGuildConfig.Order) do
	local state = states[v3]
	state.claim.hit.Activated:Connect(function()
		if not state.done or not state.seq or debounce then return end
		UIFeedback.Play("Click")
		task.spawn(function()
			local n = v2
			state.hold = true
			flag2 = true
			local result = request("Claim", v3, state.seq)
			adopt(result)
			if type(result) == "table" and result.ok then
				playClaimSound()
				local reward = tonumber(result.reward) or 0
				v2 = n
				guiObject4.Text = fmt(n)
				tokenBurst(state.rewardIcon, reward, function()
					flag2 = false
					countTo(tonumber(v and v.tokens) or n + reward, 0.75)
					flashBalance()
					paintSpears()
				end)
				task.delay(1.2, function()
					if flag2 then
						flag2 = false
						paintBalance()
						paintSpears()
					end
				end)
				swapRow(state)
				paintReplace()
			else
				flag2 = false
				state.hold = false
				paint(nil)
			end
		end)
	end)

	state.refreshHit.Activated:Connect(function()
		if state.done or not state.seq or not v then return end
		tw(state.refreshPop, 0.12, { Scale = 1 })
		state.tip.Visible = false
		if (tonumber(v.rr) or 0) < 1 then
			UIFeedback.Error()
			NoticeBanner.Show(
				"HUNTER GUILD",
				"No free replacements left today. They refill in " .. hm((v.rrNext or serverNow()) - serverNow()) .. ".",
				"warn",
				3
			)
			return
		end
		UIFeedback.Play("Click")
		closeConfirms()
		local v4 = (tonumber(v.rr) or 0) - 1
		local text = ("%d free replacement%s left today after this."):format(v4, v4 == 1 and "" or "s")
		state.confirmSub.Text = if state.p > 0
			then ("Your progress (%s / %s) will be lost. "):format(fmt(state.p), fmt(state.n)) .. text
			else "You'll get a different contract. " .. text
		state.confirm.Visible = true
		state.confirmUntil = os.clock() + 8
		pcall(function()
			if GuiService.SelectedObject then GuiService.SelectedObject = state.confirmNo.hit end
		end)
	end)
	state.confirmNo.hit.Activated:Connect(function()
		UIFeedback.Play("Click")
		state.confirm.Visible = false
	end)
	state.confirmYes.hit.Activated:Connect(function()
		if not state.confirm.Visible or debounce then return end
		UIFeedback.Play("Click")
		state.confirm.Visible = false
		task.spawn(function()
			state.hold = true
			local result = request("Replace", v3, state.seq)
			adopt(result)
			if type(result) == "table" and result.ok then
				swapRow(state)
			else
				state.hold = false
				paintRow(state, false)
			end
			paintReplace()
		end)
	end)
end

local SpearShop = Remotes:WaitForChild("SpearShop")
local function wireEquip()
	for _, item in ipairs(list) do
		item.equip.hit.Activated:Connect(function()
			if item.stateTag ~= "owned" or not item.cfg.SpearId then return end
			UIFeedback.Play("Click")
			task.spawn(function()
				pcall(function() return SpearShop:InvokeServer("Equip", item.cfg.SpearId) end)
				paintSpears()
			end)
		end)
	end
end
wireEquip()
LocalPlayer:GetAttributeChangedSignal("EquippedSpearId"):Connect(function() paintSpears() end)
local function wireBuy()
	for _, item in ipairs(list) do
		item.btn.hit.Activated:Connect(function()
			if item.stateTag ~= "buy" then return end
			UIFeedback.Play("Click")
			task.spawn(function()
				local result = request("Buy", item.cfg.Key)
				adopt(result)
				if type(result) == "table" and result.ok then
					UIFeedback.Play("Purchase")
					if not reducedMotion() then
						item.pop.Scale = 1.06
						tw(item.pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
					end

					local spearId = item.cfg.SpearId
					local v = spearId and SpearCatalog.Get(spearId)
					if v and icons[spearId] then
						pcall(function()
							RewardShowcase.Show({
								title = "NEW SPEAR!",
								items = {
									{ icon = icons[spearId], text = string.upper(v.DisplayName), color = item.cfg.Glow },
								},
								glow = item.cfg.Glow,
								sound = false,
								displayOrder = 58,
							})
						end)
					end
				end
				paint(nil)
			end)
		end)
	end
end
wireBuy()
SpearCatalog.OnGuildSwap(function()
	for _, item in ipairs(list) do
		item.root:Destroy()
	end
	table.clear(list)
	if v then v.spears = nil end
	makeCards()
	wireEquip()
	wireBuy()
	lastCompact = nil
	fit()
	local success, result = pcall(function() return HunterGuild:InvokeServer("State") end)
	if success then adopt(result) end
	paint(nil)
	if flag then
		UIFeedback.Play("Purchase")
		for i, item in ipairs(list) do
			item.pop.Scale = 0.2
			task.delay(i * 0.12, function()
				tw(item.pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end
	end
end)

local NotificationQueue = require(Shared:WaitForChild("NotificationQueue"))
local guiObject15 = new("ScreenGui", {
	Name = "HunterGuildToast", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 60,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}, PlayerGui)
local set = {}
local debounce2 = false
local count2 = 0
local function readyList()
	local keys = {}
	for key in pairs(set) do
		local contract = contractOf(key)
		if contract and not contract.claimed and (tonumber(contract.p) or 0) >= (tonumber(contract.n) or 1) then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a, b)
		return HunterGuildConfig.Diff[a].Order < HunterGuildConfig.Diff[b].Order
	end)
	return keys
end

local function hexOf(color: Color3): string
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end
local function buildToast(list)
	local entry = HunterGuildConfig.Diff[list[#list]]
	local sum = 0
	local texts = {}
	for _, item in ipairs(list) do
		local contract = contractOf(item)
		sum += tonumber(contract and contract.r) or HunterGuildConfig.Diff[item].Reward
		local entry2 = HunterGuildConfig.Diff[item]
		table.insert(
			texts,
			('<font color="%s">%s</font>'):format(
				hexOf(entry2.Top),
				entry2.Label:sub(1, 1) .. entry2.Label:sub(2):lower()
			)
		)
	end
	local object = new("CanvasGroup", {
		Name = "HunterToast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -80), Size = UDim2.fromOffset(292, 64),
		BackgroundColor3 = white, BackgroundTransparency = 0.03, BorderSizePixel = 0, GroupTransparency = 1,
	}, guiObject15)
	new("UIScale", { Scale = if touchOnly() then 0.95 else 1 }, object)
	corner(object, 12)
	grad(object, rgb(30, 27, 38), rgb(18, 17, 25), rgb(12, 11, 17))
	local object14 = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, object)
	corner(object14, 11)
	local object15 = new("UIStroke", { Thickness = 1, Color = white, Transparency = 0 }, object14)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(236, 196, 110), rgb(120, 92, 50)) }, object15)

	local token2 = token(object, 40, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, -2),
		ZIndex = 2,
	})
	local object16 = new("ImageLabel", {
		Name = "Shine",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = HunterGuildAssets.Token,
		ImageColor3 = white,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 3,
	}, token2)
	local shine = new("UIGradient", {
		Rotation = 20, Offset = Vector2.new(-1.2, 0), Color = ColorSequence.new(rgb(255, 246, 210)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.15),
			NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, object16)
	local label3 = label(object, #list == 1 and "CONTRACT COMPLETE!" or #list .. " CONTRACTS COMPLETE!", 18, {
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(62, 6), Size = UDim2.new(1, -72, 0, 20),
		ZIndex = 2,
	}, 1.6)
	grad(label3, rgb(255, 236, 168), rgb(240, 186, 70))
	local guiObject = label(object, table.concat(texts, '<font color="#8C88A0"> · </font>'), 15, {
		TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
		Position = UDim2.fromOffset(62, 27), Size = UDim2.new(1, -72, 0, 17),
		ZIndex = 2,
	}, 1.2)
	guiObject.TextColor3 = white
	label(object, "+" .. sum .. " Tokens", 15, {
		TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(62, 27), Size = UDim2.new(1, -74, 0, 17),
		TextColor3 = rgb(255, 214, 92),
		ZIndex = 2,
	}, 1.2)
	label(object, "Visit The Ascendant to claim.", 13, {
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(62, 45), Size = UDim2.new(1, -72, 0, 13),
		TextColor3 = rgb(168, 162, 186),
		TextTransparency = 0.15,
		ZIndex = 2,
	}, 0.8)

	local object17 = new("Frame", {
		Name = "Timer", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -20, 0, 2),
		BackgroundColor3 = rgb(50, 46, 62), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 4,
	}, object)
	round(object17)
	local bar = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = entry.Top,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, object17)
	round(bar)
	return object, { shine = shine, bar = bar }
end

local MapConfig = require(Shared:WaitForChild("MapConfig"))
local function inSpawn(): boolean
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return false end
	local position = humanoidRootPart.Position
	return position.Y > MapConfig.LobbyY - 3 and position.Z > MapConfig.ThrowLineZ - 30
end
local function screenClear(): boolean
	if GuiService.MenuIsOpen then return false end
	local communityChestGui = PlayerGui:FindFirstChild("CommunityChestGui")
	if communityChestGui and communityChestGui:IsA("ScreenGui") and communityChestGui.Enabled then
		return false
	end
	local noticeBanner = PlayerGui:FindFirstChild("NoticeBanner")
	local noticeBannerFrame = noticeBanner and noticeBanner:FindFirstChildOfClass("Frame")
	if noticeBannerFrame and noticeBannerFrame.Visible then return false end
	local rareHatchBanner = PlayerGui:FindFirstChild("RareHatchBanner")
	if rareHatchBanner and rareHatchBanner:IsA("ScreenGui") and rareHatchBanner.Enabled then
		return false
	end
	local purchaseBanners = PlayerGui:FindFirstChild("PurchaseBanners")
	if purchaseBanners then
		for _, guiObject in ipairs(purchaseBanners:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then return false end
		end
	end
	local levelUpPops = PlayerGui:FindFirstChild("LevelUpPops")
	local levelUpPopsFrame = levelUpPops and levelUpPops:FindFirstChildOfClass("Frame")
	local levelUp = levelUpPopsFrame and levelUpPopsFrame:FindFirstChild("LevelUp")
	if levelUp and levelUp:IsA("GuiObject") and levelUp.Visible then return false end
	return true
end
local function queueReadyNotice()
	if debounce2 or next(set) == nil then return end
	debounce2 = true
	count2 += 1
	local flag = false
	NotificationQueue.Push({
		key = "hgready:" .. count2,
		isValid = function()
			local isValid = flag or #readyList() > 0
			if not isValid then
				debounce2 = false
				table.clear(set)
			end
			return isValid
		end,
		canShow = function()
			return inSpawn() and screenClear()
		end,
		show = function(callback)
			debounce2 = false
			local result = readyList()
			table.clear(set)
			if #result == 0 then
				callback(false)
				return { Hide = function() end }
			end
			flag = true
			local toast, v = buildToast(result)
			local done = false

			local renderSteppedConnection
			local function setY(y: number)
				toast.Position = UDim2.new(0.5, 0, y / math.max(1, guiObject15.AbsoluteSize.Y), 0)
			end
			local function run(p: number, callback, callback2)
				if renderSteppedConnection then renderSteppedConnection:Disconnect() end
				local startTime = os.clock()
				renderSteppedConnection = RunService.RenderStepped:Connect(function()
					local progress = math.clamp((os.clock() - startTime) / p, 0, 1)
					callback(progress)
					if progress >= 1 then
						if renderSteppedConnection then
							renderSteppedConnection:Disconnect()
							renderSteppedConnection = nil
						end
						if callback2 then callback2() end
					end
				end)
			end
			local function finish(flag3: boolean?)
				if done then return end
				done = true
				if flag3 or reducedMotion() then
					if renderSteppedConnection then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					toast:Destroy()
					flag = false
					callback(false)
				else
					run(0.34, function(x)
						local groupTransparency = x * x
						setY(6 + -12 * groupTransparency)
						toast.GroupTransparency = groupTransparency
					end, function()
						toast:Destroy()
						flag = false
						callback(false)
					end)
				end
			end

			TweenService:Create(v.bar, TweenInfo.new(3.7, Enum.EasingStyle.Linear), {
				Size = UDim2.fromScale(0, 1),
			}):Play()
			if not reducedMotion() then
				task.delay(0.34, function()
					if toast.Parent then
						TweenService:Create(
							v.shine,
							TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{ Offset = Vector2.new(1.2, 0) }
						):Play()
					end
				end)
			end

			if reducedMotion() then
				setY(6)

				toast.GroupTransparency = 0
			else
				setY(-78)

				run(0.42, function(x)
					local sum = 1 + 2.9 * (x - 1) ^ 3 + 1.9 * (x - 1) ^ 2
					setY(-78 + 84 * sum)
					toast.GroupTransparency = 1 - math.clamp(x / 0.45, 0, 1)
				end)
			end
			pcall(function() UIFeedback.Play("Upgrade") end)
			task.delay(3.6, function() finish(false) end)
			return {
				Hide = function(flag: boolean?) finish(flag) end,
				SetVisible = function(visible: boolean)
					if not done then toast.Visible = visible end
				end,
			}
		end,
	})
end

HunterGuildUpdate.OnClientEvent:Connect(function(data, list)
	adopt(data)
	if flag then
		paintSpears()
		paintContracts(true)
		paintReplace()
		paintBalance()
	end
	if type(list) == "table" then
		for _, item in ipairs(list) do
			if HunterGuildConfig.Diff[item] then set[item] = true end
		end
		queueReadyNotice()
	end
end)

if RunService:IsStudio() then
	LocalPlayer:GetAttributeChangedSignal("HGToastTest"):Connect(function()
		local hgToastTest = LocalPlayer:GetAttribute("HGToastTest")
		if type(hgToastTest) ~= "string" or hgToastTest == "" then return end
		LocalPlayer:SetAttribute("HGToastTest", nil)
		for match in hgToastTest:gmatch("%a+") do
			if HunterGuildConfig.Diff[match] then set[match] = true end
		end
		queueReadyNotice()
	end)
end

local currentHunterGuildPrompt
local promptConnection
local billboardGui
local heartbeatConnection
local function npcModel(): Instance?
	local map = Workspace:FindFirstChild("Map")
	local lobby = map and map:FindFirstChild("Lobby")
	return lobby and lobby:FindFirstChild("HunterGuild")
end

local function runMarker(enabled: boolean)
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	local currentBillboardGui = billboardGui
	if not enabled or not currentBillboardGui then return end
	local bang = currentBillboardGui:FindFirstChild("Bang")
	local startTime = os.clock()

	heartbeatConnection = RunService.Heartbeat:Connect(function()
		if reducedMotion() then
			bang.Position = UDim2.fromScale(0.5, 0.5)
			bang.Size = UDim2.fromScale(1, 1)
		else
			local remainder = (os.clock() - startTime) % 2
			local v, xScale, yScale = 0, 1, 1
			if remainder < 0.36 then
				local v3 = remainder / 0.36
				v = math.sin(v3 * math.pi) * 0.22
				yScale = math.sin(v3 * math.pi) * 0.06 + 1
				xScale = 1 / yScale
			elseif remainder < 0.56 then
				local v3 = (remainder - 0.36) / 0.2
				v = math.sin(v3 * math.pi) * 0.07
			elseif remainder < 0.66 then
				local v3 = (remainder - 0.56) / 0.1
				yScale = 1 - math.sin(v3 * math.pi) * 0.08
				xScale = math.sin(v3 * math.pi) * 0.06 + 1
			end
			bang.Size = UDim2.fromScale(xScale, yScale)
			bang.Position = UDim2.fromScale(0.5, 0.5 - v)
		end
	end)
end
local function refreshPrompt()
	local hunterGuildOn = LocalPlayer:GetAttribute("HunterGuildOn") == true

	if currentHunterGuildPrompt and not currentHunterGuildPrompt:IsDescendantOf(Workspace) then
		if promptConnection then promptConnection:Disconnect() end
		currentHunterGuildPrompt = nil
	end
	if billboardGui and (not billboardGui.Adornee or not billboardGui.Adornee:IsDescendantOf(Workspace)) then
		billboardGui:Destroy()
		billboardGui = nil
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end
	local instance = npcModel()
	local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and not currentHunterGuildPrompt then
		-- The exported lobby already has a prompt here. A second E prompt
		-- can win focus while the visible original has no Triggered listener.
		local hunterGuildPrompt = humanoidRootPart:FindFirstChild("HunterGuildPrompt")
		if not hunterGuildPrompt then hunterGuildPrompt = Instance.new("ProximityPrompt") end
		hunterGuildPrompt.Name = "HunterGuildPrompt"
		hunterGuildPrompt.ActionText = "Hunter Guild"
		hunterGuildPrompt.ObjectText = "The Ascendant"
		hunterGuildPrompt.KeyboardKeyCode = Enum.KeyCode.E
		hunterGuildPrompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		hunterGuildPrompt.HoldDuration = 0
		hunterGuildPrompt.MaxActivationDistance = 12
		hunterGuildPrompt.RequiresLineOfSight = false
		hunterGuildPrompt.Style = Enum.ProximityPromptStyle.Default
		hunterGuildPrompt.ClickablePrompt = true
		promptConnection = hunterGuildPrompt.Triggered:Connect(function()
			if not openMenu("quests") then
				NoticeBanner.Show("HUNTER GUILD", "Wait for loading or your current throw to finish.", "info", 2)
			end
		end)
		hunterGuildPrompt.Parent = humanoidRootPart
		currentHunterGuildPrompt = hunterGuildPrompt
	end
	if currentHunterGuildPrompt then
		currentHunterGuildPrompt.Enabled = hunterGuildOn and LocalPlayer:GetAttribute("DataLoaded") == true and not sceneBusy()
	end
	local head = instance and instance:FindFirstChild("Head")
	if hunterGuildOn and head and not billboardGui then
		local object = new(
			"BillboardGui",
			{
				Name = "HunterGuildReady",
				Adornee = head,
				Size = UDim2.fromScale(2.1, 2.1),
				StudsOffsetWorldSpace = Vector3.new(0, 5.8, 0),
				AlwaysOnTop = false,
				LightInfluence = 0,
				MaxDistance = 90,
				Enabled = false,
				ResetOnSpawn = false,
				ClipsDescendants = false,
			},
			PlayerGui
		)
		new("ImageLabel", {
			Name = "Bang", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			Image = HunterGuildAssets.Alert, ScaleType = Enum.ScaleType.Fit,
		}, object)
		billboardGui = object
	end
	if billboardGui then
		local enabled = hunterGuildOn and (tonumber(LocalPlayer:GetAttribute("HunterGuildClaimable")) or 0) > 0
		if billboardGui.Enabled ~= enabled or enabled and not heartbeatConnection then
			billboardGui.Enabled = enabled
			runMarker(enabled)
		end
	end
end
task.spawn(function()
	while true do
		task.wait(1)
		if
			LocalPlayer:GetAttribute("HunterGuildOn") == true
			and (
				not currentHunterGuildPrompt
				or not currentHunterGuildPrompt:IsDescendantOf(Workspace)
				or not billboardGui
			)
		then
			pcall(refreshPrompt)
		end
	end
end)
for _, attributeName in ipairs({
	"HunterGuildOn",
	"DataLoaded",
	"HunterGuildClaimable",
	"IsThrowing",
	"InThrowCinematic",
	"ThrowMode",
}) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refreshPrompt)
end
task.spawn(function()
	for _ = 1, 30 do
		refreshPrompt()
		if currentHunterGuildPrompt and billboardGui or LocalPlayer:GetAttribute("HunterGuildOn") ~= true then
			break
		end
		task.wait(2)
	end
end)

local object14 = new("BindableFunction", { Name = "HunterGuildApi" }, script)
function object14.OnInvoke(kind: string, value: string?)
	if kind == "Toggle" then
		if flag then
			closeMenu()
		else
			openMenu()
		end
	elseif kind == "Open" then
		openMenu(if type(value) == "string" then value else nil)
	elseif kind == "Close" then
		closeMenu()
	end
	return flag
end