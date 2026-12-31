local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local success, result = pcall(function() return require(Shared:WaitForChild("NoticeBanner", 5)) end)

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Quests = Remotes:WaitForChild("Quests")
local QuestUpdate = Remotes:WaitForChild("QuestUpdate")

local LocalPlayer = Players.LocalPlayer
local new = UIKit.new
local white = Color3.new(1, 1, 1)
local INK = UIKit.INK
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end

local v = {
	Money = ShopFxAssets.Cash3,
	Power = "rbxassetid://91888380548629",
	Luck = "rbxassetid://129999605379344",
	MoneyBoost = "rbxassetid://125841856699565",
	Void = "rbxassetid://117669271733962",
}
local list = {
	{ top = rgb(120, 232, 120), bot = rgb(36, 150, 64), accent = rgb(170, 255, 160) },
	{ top = rgb(110, 190, 255), bot = rgb(34, 104, 220), accent = rgb(170, 220, 255) },
	{ top = rgb(200, 140, 255), bot = rgb(110, 46, 200), accent = rgb(226, 196, 255) },
}
local theme = { top = rgb(255, 226, 110), bot = rgb(214, 136, 20), accent = rgb(255, 230, 150) }

local gui = new("ScreenGui", {
	Name = "QuestsGui",
	ResetOnSpawn = false,
	DisplayOrder = 9,
	IgnoreGuiInset = true,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local instance = new("TextButton", {
	Name = "Swallow",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
}, gui)
instance:SetAttribute("NoUIFeedback", true)
local object = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(720, 638),
	BackgroundTransparency = 1,
}, gui)
local object2 = new("UIScale", { Name = "Fit" }, object)
local function fit()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height
	local x = viewportSize.X - 24
	local y = math.max(120, viewportSize.Y - height - 12)
	local scale = math.min(HudStyle.ScaleFactor(), x / 720, y / 638)
	scale = math.clamp(scale, 0.3, 1.15)
	object2.Scale = scale
	object.Position = UDim2.new(0.5, 0, 0, height + 6 + y / 2)
end
fit()
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)

local object3 = new(
	"CanvasGroup",
	{ Name = "Window", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 },
	object
)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, object3)
local object4 = new("UIScale", { Name = "Pop" }, object3)
local object5 = new("Frame", {
	Name = "Body",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
	Active = true,
}, object3)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, object5)
UIKit.grad(object5, rgb(40, 50, 62), rgb(20, 24, 33))
UIKit.studs(object5, 26, 0.94, 1)

local object6 = new("Frame", {
	Name = "BottomShade",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 160),
	BackgroundColor3 = Color3.new(),
	BorderSizePixel = 0,
	ZIndex = 1,
}, object5)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.55) }, object6)

UIKit.PremiumHeader(object3, {
	colors = { rgb(110, 226, 150), rgb(40, 160, 96), rgb(20, 100, 62) }, height = 70, title = "Daily Quests", textSize = 44, titleX = 86,
	titleColors = { white, rgb(226, 255, 232) }, z = 3,
})
new("Frame", {
	Name = "HeaderLine",
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.fromOffset(0, 68),
	BackgroundColor3 = INK,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object3)
local _ = new("ImageLabel", {
	Name = "HeadIcon", Image = HudAssets.Icons.Quests or "", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(46, 35), Size = UDim2.fromOffset(66, 66), Rotation = -6, ZIndex = 6,
}, object3)
local fn
UIKit.Close(object3, {
	position = UDim2.new(1, -16, 0, 33),
	z = 8,
	px = 50,
	onClick = function() fn() end,
})

local object7 = new("Frame", {
	Name = "Outline",
	Position = UDim2.fromOffset(2, 2),
	Size = UDim2.new(1, -4, 1, -4),
	BackgroundTransparency = 1,
	ZIndex = 20,
}, object3)
new("UICorner", { CornerRadius = UDim.new(0, 16) }, object7)
UIKit.ink(object7, 4)

local object8 = new("Frame", {
	Name = "Reset",
	Position = UDim2.fromOffset(16, 86),
	Size = UDim2.fromOffset(300, 40),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 3,
}, object3)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, object8)
UIKit.grad(object8, rgb(52, 60, 80), rgb(30, 34, 48))
new("UIStroke", { Thickness = 2, Color = rgb(10, 11, 16), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object8)
local guiObject = UIKit.Label(object8, "NEW QUESTS IN --:--:--", 19, {
	Name = "Text",
	Size = UDim2.fromScale(1, 1),
	ZIndex = 4,
	TextColor3 = rgb(214, 226, 255),
})
local guiObject2 = new("Frame", {
	Name = "RewardsSoon",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 86),
	Size = UDim2.fromOffset(250, 40),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ZIndex = 3,
	Visible = false,
}, object3)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, guiObject2)
UIKit.grad(guiObject2, rgb(255, 214, 90), rgb(214, 136, 20))
new("UIStroke", { Thickness = 2, Color = rgb(80, 40, 6), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, guiObject2)
UIKit.Label(guiObject2, "REWARDS COMING SOON", 18, { Size = UDim2.fromScale(1, 1), ZIndex = 4 })

local rows = {}
local function fn2(_: number) end

local function fitLabel(state, x: number, p: number)
	while
		p < state.TextSize
		and x < TextService:GetTextSize(state.Text, state.TextSize, state.Font, Vector2.new(4000, 100)).X
	do
		state.TextSize -= 1
	end
end

local function makeRow(slot: number, theme, flag: boolean)
	local yOffset = (slot - 1) * 124 + 138
	local frame = new("Frame", {
		Name = flag and "Bonus" or "Quest" .. slot, Position = UDim2.fromOffset(16, yOffset), Size = UDim2.new(1, -32, 0, 112),
		BackgroundColor3 = white, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 2,
	}, object3)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame)
	if flag then
		UIKit.grad(frame, rgb(78, 62, 30), rgb(44, 34, 18))
	else
		UIKit.grad(frame, rgb(40, 46, 60), rgb(26, 28, 38))
	end
	new("UIStroke", {
		Thickness = if flag then 2.5 else 2,
		Color = if flag then rgb(120, 80, 10) else rgb(10, 11, 16),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame)

	local object = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, object)
	local object9 = new("UIStroke", {
		Thickness = 1.5,
		Color = if flag then theme.accent else white,
		Transparency = 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(0.45, 0.95),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, object9)

	local tile = new("Frame", {
		Name = "Tile",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(88, 88),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, tile)
	UIKit.grad(tile, theme.top, theme.bot)
	new("UIStroke", { Thickness = 3, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tile)
	UIKit.studs(tile, 14, 0.9, 3)
	local object10 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 0.42, 0),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, tile)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, object10)
	local icon = new("ImageLabel", {
		Name = "Icon", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), ZIndex = 5,
	}, tile)

	local tag = UIKit.Label(frame, "", 15, {
		Name = "Tag",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(114, 10),
		Size = UDim2.fromOffset(212, 18),
		ZIndex = 3,
		TextColor3 = theme.accent,
	})
	local title = UIKit.Label(frame, "", 24, {
		Name = "Title",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(114, 30),
		Size = UDim2.fromOffset(212, 30),
		ZIndex = 3,
	})

	local object11 = new("Frame", {
		Name = "Bar",
		Position = UDim2.fromOffset(114, 70),
		Size = UDim2.fromOffset(212, 24),
		BackgroundColor3 = rgb(12, 14, 22),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, frame)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object11)
	new("UIStroke", { Thickness = 2, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object11)
	local barFill = new("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, object11)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, barFill)
	UIKit.grad(barFill, theme.top, theme.bot)
	local object12 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(3, 2),
		Size = UDim2.new(1, -6, 0.42, 0),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, barFill)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object12)
	local barText = UIKit.Label(object11, "0 / 0", 16, { Name = "Count", Size = UDim2.fromScale(1, 1), ZIndex = 6 })

	local chips = new("Frame", {
		Name = "Chips",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -160, 0.5, 0),
		Size = UDim2.fromOffset(196, 88),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, frame)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, chips)

	local btn = UIKit.Button(frame, {
		name = "Claim", size = UDim2.fromOffset(128, 52), anchor = Vector2.new(1, 0.5), position = UDim2.new(1, -14, 0.5, -3),
		colors = UIKit.C.Green, text = "CLAIM", textSize = 26, z = 6, onClick = function()
			task.spawn(function() fn2(slot) end)
		end,
	})
	local done = new("Frame", {
		Name = "Claimed",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(128, 52),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Visible = false,
	}, frame)
	local object13 = new("Frame", {
		Name = "Check",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, done)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object13)
	UIKit.grad(object13, rgb(150, 250, 110), rgb(36, 164, 60))
	new("UIStroke", { Thickness = 2.5, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object13)

	local object14 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.38, 0, 0.58, 0),
		Size = UDim2.fromOffset(11, 5),
		Rotation = 45,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, object13)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object14)
	local object15 = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.57, 0, 0.47, 0),
		Size = UDim2.fromOffset(20, 5),
		Rotation = -50,
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, object13)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, object15)

	UIKit.Label(done, "CLAIMED", 21, {
		Name = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.new(1, -48, 1, 0),
		ZIndex = 7,
		TextColor3 = rgb(170, 255, 150),
	})
	local wait = UIKit.Label(frame, "IN PROGRESS", 18, {
		Name = "Wait", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(128, 40), ZIndex = 6,
		TextColor3 = rgb(176, 184, 206), Visible = false,
	})
	return {
		frame = frame,
		tile = tile,
		icon = icon,
		tag = tag,
		title = title,
		barFill = barFill,
		barText = barText,
		chips = chips,
		btn = btn,
		done = done,
		wait = wait,
		theme = theme,
		slot = slot,
		colW = 212,
	}
end
for i = 1, 3 do
	rows[i] = makeRow(i, list[i], false)
end
local row = makeRow(4, theme, true)
row.icon.Image = HudAssets.Icons.Quests or ""

local function chip(chips, image: string, p: string, layoutOrder: number)
	local instance = new("Frame", {
		Name = "Chip" .. layoutOrder,
		Size = UDim2.fromOffset(196, 34),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 4,
		LayoutOrder = layoutOrder,
	}, chips)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, instance)
	UIKit.grad(instance, rgb(30, 34, 48), rgb(18, 20, 30))
	new(
		"UIStroke",
		{
			Thickness = 1.5,
			Color = rgb(150, 160, 190),
			Transparency = 0.6,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		},
		instance
	)
	new("ImageLabel", {
		Name = "Icon",
		Image = image,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		ZIndex = 5,
	}, instance)
	if image == v.Void then
		local object = new("Frame", {
			Name = "IconBack",
			BackgroundColor3 = rgb(226, 212, 255),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 20, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = 5,
		}, instance)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, object)
		new("UIStroke", { Thickness = 1.5, Color = rgb(170, 120, 255), Transparency = 0.1 }, object)
		local icon = instance:FindFirstChild("Icon")
		if icon then icon.ZIndex = 6 end
	end
	local state = UIKit.Label(instance, p, 18, {
		Name = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -46, 1, 0),
		ZIndex = 5,
	})
	fitLabel(state, 150, 12)
end
local function chipFor(option)
	if option.Kind == "Money" then
		return v.Money, "$" .. NumberFormat.Abbreviate(tonumber(option.Amount) or 0)
	end
	if option.Kind == "Boost" then
		local v2 = if option.Boost == "Luck" then v.Luck elseif option.Boost == "Money" then v.MoneyBoost else v.Power
		local text = option.Boost == "Luck" and "x2 LUCK" or option.Boost == "Money" and "x2 CASH" or "x2 POWER"
		return v2, text .. " " .. tostring(option.Minutes or 0) .. "m"
	end
	if option.Kind == "VoidCharge" then
		local count = tonumber(option.Count) or 1
		return v.Void, "+" .. count .. (count > 1 and " VOID SPEARS" or " VOID SPEAR")
	end
	return v.Money, "REWARD"
end

local v2
local debounce = false
local function serverNow(): number
	return Workspace:GetServerTimeNow()
end
local function hms(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end

local function setChips(row, reward)
	for _, frame in ipairs(row.chips:GetChildren()) do
		if frame:IsA("Frame") then frame:Destroy() end
	end
	for i, option in ipairs(reward or {}) do
		local image, v = chipFor(option)
		chip(row.chips, image, v, i)
	end
end

local function paintRow(row, data)
	row.tag.Text = data.tag
	row.title.Text = data.text
	row.title.TextSize = 24
	fitLabel(row.title, row.colW, 15)
	local progress = data.progress
	local need = math.max(1, data.need)
	row.barFill.Size = UDim2.fromScale(math.clamp(progress / need, 0, 1), 1)
	row.barFill.Visible = progress > 0
	row.barText.Text = NumberFormat.Abbreviate(math.min(progress, need)) .. " / " .. NumberFormat.Abbreviate(need)
	local flag = progress >= need
	local rewardsOn = flag and not data.claimed and data.rewardsOn
	row.btn.holder.Visible = rewardsOn
	row.done.Visible = data.claimed
	row.wait.Visible = not rewardsOn and not data.claimed
	row.wait.Text = if flag then data.rewardsOn and "" or "REWARDS SOON" else "IN PROGRESS"
	row.wait.TextColor3 = if flag then rgb(255, 214, 90) else rgb(176, 184, 206)
	row.frame.BackgroundTransparency = if data.claimed then 0.35 else 0.1
end

local function paint()
	if not v2 or not v2.on then return end
	guiObject2.Visible = v2.rewardsOn ~= true
	for i, row2 in ipairs(rows) do
		local quest = v2.quests and v2.quests[i]
		row2.frame.Visible = quest ~= nil
		if quest then
			row2.icon.Image = HudAssets.Icons[quest.icon] or HudAssets.Icons.Quests or ""
			setChips(row2, quest.reward)
			paintRow(row2, {
				tag = quest.tier .. "  -  QUEST " .. i,
				text = quest.text,
				progress = quest.progress,
				need = quest.need,
				claimed = quest.claimed,
				rewardsOn = v2.rewardsOn,
			})
		end
	end
	local progress = 0
	for _, quest in ipairs(v2.quests or {}) do
		if quest.progress >= quest.need then progress += 1 end
	end
	local len = #(v2.quests or {})
	setChips(row, v2.bonus and v2.bonus.reward or {})
	paintRow(row, {
		tag = "BONUS", text = "Complete all " .. len .. " quests", progress = progress, need = math.max(1, len),
		claimed = v2.bonus and v2.bonus.claimed == true, rewardsOn = v2.rewardsOn,
	})
end

local function tickReset()
	if v2 and v2.resetAt then
		guiObject.Text = "NEW QUESTS IN  " .. hms(v2.resetAt - serverNow())
	end
end

local function refresh()
	local success, result = pcall(function() return Quests:InvokeServer("State") end)
	if success and type(result) == "table" and result.ok then
		v2 = result
		if debounce then
			paint()
			tickReset()
		end
	end
end

QuestUpdate.OnClientEvent:Connect(function(result)
	if type(result) ~= "table" or not result.ok then return end
	v2 = result
	if debounce then
		paint()
		tickReset()
	end
end)

local debounce2 = false
local function celebrate(row, options)
	UIFeedback.Play("Purchase")
	local instance = new("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 30,
	}, row.frame)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, instance)
	TweenService:Create(instance, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	task.delay(0.5, function() instance:Destroy() end)
	local uiScale = row.tile:FindFirstChildOfClass("UIScale") or new("UIScale", {}, row.tile)
	uiScale.Scale = 1.25
	TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if success and result then
		local list = {}
		for _, option in ipairs(options or {}) do
			local _, v = chipFor(option)
			table.insert(list, v)
		end
		pcall(result.Show, "QUEST REWARD", table.concat(list, "  +  "), "good", 2.5)
	end
end
local function doClaim(key: number?)
	if debounce2 or not v2 then return end
	debounce2 = true
	local success2, result2

	if key then
		success2, result2 = pcall(function() return Quests:InvokeServer("Claim", key, v2.day) end)
	else
		success2, result2 = pcall(function() return Quests:InvokeServer("ClaimBonus", v2.day) end)
	end
	if success2 and type(result2) == "table" and result2.ok then
		if type(result2.state) == "table" then v2 = result2.state end
		paint()
		celebrate(if key then rows[key] else row, type(result2.items) == "table" and result2.items or {})
	else
		UIFeedback.Error()
		local msg
		if success2 and type(result2) == "table" and result2.msg then
			msg = tostring(result2.msg)
		else
			msg = "Couldn't reach the server, try again."
		end
		if (not success2 or type(result2) ~= "table" or result2.reason ~= "busy") and success and result then
			pcall(result.Show, "QUESTS", msg, "warn", 3)
		end
		if success2 and type(result2) == "table" and type(result2.state) == "table" then
			v2 = result2.state
			paint()
		end
	end
	debounce2 = false
end

fn2 = function(p: number)
	if p == 4 then
		doClaim(nil)
	else
		doClaim(p)
	end
end

local heartbeatConnection
local function open()
	if debounce then return end
	if LocalPlayer:GetAttribute("QuestsOn") ~= true then return end
	debounce = true
	MenuMotion.Opened("Quests")
	gui.Enabled = true
	fit()
	paint()
	tickReset()
	MenuMotion.PlayOpen(object4, object3)
	pcall(function() UIFeedback.Open() end)
	pcall(function() UIFeedback.Focus(true) end)
	task.spawn(refresh)
	if heartbeatConnection then heartbeatConnection:Disconnect() end
	local elapsed = 0
	heartbeatConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed >= 1 then
			elapsed = 0
			tickReset()
		end
	end)
end
fn = function()
	if not debounce then return end
	debounce = false
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	pcall(function() UIFeedback.Close() end)
	pcall(function() UIFeedback.Focus(false) end)
	MenuMotion.Closed("Quests")
	MenuMotion.PlayClose(object4, object3, function()
		if not debounce then gui.Enabled = false end
	end)
end
MenuMotion.Register("Quests", { gui = gui, close = function() fn() end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then fn() end
end)
LocalPlayer:GetAttributeChangedSignal("QuestsOn"):Connect(function()
	if LocalPlayer:GetAttribute("QuestsOn") ~= true then
		fn()
	else
		task.spawn(refresh)
	end
end)

local object9 = new("BindableFunction", { Name = "QuestsApi" }, script)
function object9.OnInvoke(kind: string)
	if kind == "Preview" then
		if not v2 or not v2.on then return nil end
		local first
		for _, q in ipairs(v2.quests or {}) do
			if not q.claimed then
				first = first or q
				if q.progress >= q.need and v2.rewardsOn then return q end
			end
		end
		return first or {text = "Daily quests complete", progress = 1, need = 1}
	end
	if kind == "Open" then
		open()
	elseif kind == "Close" or debounce then
		fn()
	else
		open()
	end
	return debounce
end

gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
if LocalPlayer:GetAttribute("QuestsOn") == true then task.spawn(refresh) end