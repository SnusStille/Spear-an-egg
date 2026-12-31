local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local NoticeBanner = require(Shared:WaitForChild("NoticeBanner"))
local HudAssets = require(Shared:WaitForChild("HudAssets"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local OfflineIncomeConfig = require(Shared:WaitForChild("OfflineIncomeConfig"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local function dblPrice(): string
	return tostring(LivePrice.Get("OfflineX2"))
end
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local OfflineIncome = Remotes:WaitForChild("OfflineIncome")
local OfflineIncomeEvent = Remotes:WaitForChild("OfflineIncomeEvent")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(16, 16, 22)
local Cash = HudAssets.Icons.Cash
local Robux = ShopFxAssets.Robux
local Glow = ShopFxAssets.Glow
local Rays = ShopFxAssets.Rays

local childNames = {
	"AnimalsGui", "PetIndexGui", "SpearShopGui", "RobuxShopGui", "SettingsPanel", "LuckySpinGui",
	"TitlesGui", "SellGui", "ThrowPowerGui", "DailyRewardsGui", "CreaturePanelGui", "HunterGuildGui",
}

local function money(p: number)
	local success, result = pcall(NumberFormat.Money, p)
	return if success and type(result) == "string" then result else "$" .. NumberFormat.Abbreviate(p)
end
local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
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
local function label(parent, text: string, textSize: number, textColor: Color3, thickness: number, items)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = textColor,
		ZIndex = 6,
	}, parent)
	if thickness > 0 then
		new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	end
	if items then
		for k, item in pairs(items) do
			textLabel[k] = item
		end
	end
	return textLabel
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local sound = new(
	"Sound",
	{ Name = "OfflineCashTick", SoundId = "rbxassetid://15675032796", Volume = 0.32 },
	SoundService
)

local sfx = SoundService:FindFirstChild("SFX")
if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end

local currentGui
local currentPending
local v
local kind = "idle"

local function fitScale(): number
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local height = GuiService.TopbarInset.Height

	local clamped = math.min(0.78, (viewportSize.X - 24) / 600, (viewportSize.Y - height - 24) / 440)
	return math.max(if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then 0.46 else 0.42, clamped)
end

local function corner(parent, offset: number)
	new("UICorner", { CornerRadius = UDim.new(0, offset) }, parent)
end
local function bstroke(frame, thickness: number, color2: Color3?, transparency: number?)
	return new("UIStroke", {
		Thickness = thickness,
		Color = color2 or color,
		Transparency = transparency or 0,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame)
end
local function grad3(parent, color: Color3, color2: Color3, color3: Color3)
	return new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color2),
			ColorSequenceKeypoint.new(1, color3),
		}),
	}, parent)
end
local function gloss(face, r: number, value: number, zIndex: number)
	local frame = new("Frame", {
		Name = "Gloss",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Active = false,
	}, face)
	corner(frame, r)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value), NumberSequenceKeypoint.new(0.42, math.min(1, value + 0.3)),
			NumberSequenceKeypoint.new(0.47, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame)
end
local function rim(parent, p: number, transparency: number, p2: number, zIndex: number)
	local frame = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(p2, p2),
		Size = UDim2.new(1, -p2 * 2, 1, -p2 * 2),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Active = false,
	}, parent)
	corner(frame, math.max(0, p - p2))
	bstroke(frame, 2, white, transparency)
end

local function shopButton(
	win,
	name: string,
	top: Color3,
	color2: Color3,
	color3: Color3,
	size: UDim2,
	position: UDim2,
	anchorPoint: Vector2,
	r: number
)
	local holder = new("Frame", {
		Name = name,
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint,
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, win)
	local pop = new("UIScale", { Name = "Pop" }, holder)
	local frame = new("Frame", {
		Name = "Lip",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, 5),
		BackgroundColor3 = color3:Lerp(color, 0.45),
		BorderSizePixel = 0,
		ZIndex = 8,
	}, holder)
	corner(frame, r)
	bstroke(frame, 3.5)
	local face = new("Frame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, holder)
	corner(face, r)
	bstroke(face, 3.5)
	local grad3_2 = grad3(face, top, color2, color3)
	UIKit.studs(face, 22, 0.88, 9)
	gloss(face, r, 0.6, 10)
	rim(face, r, 0.5, 2, 10)
	pcall(function()
		UIKit.Dress(face, { r = r, top = top, z = 10, corner = false, gloss = false, rim = false })
	end)
	local row = new(
		"Frame",
		{ Name = "Row", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 11 },
		face
	)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	local hit = new("TextButton", {
		Name = "Hit",
		Size = UDim2.new(1, 0, 1, 5),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 14,
	}, holder)
	local function colors(alpha: number, color: Color3)
		grad3_2.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, top:Lerp(color, alpha)),
			ColorSequenceKeypoint.new(0.5, color2:Lerp(color, alpha)),
			ColorSequenceKeypoint.new(1, color3:Lerp(color, alpha)),
		})
	end
	local flag = false
	hit.MouseEnter:Connect(function()
		if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then return end
		flag = true
		colors(0.1, white)
		tw(pop, 0.12, { Scale = 1.03 })
		UIFeedback.Play("Hover")
	end)
	hit.MouseLeave:Connect(function()
		flag = false
		colors(0, white)
		tw(pop, 0.12, { Scale = 1 })
		tw(face, 0.1, { Position = UDim2.new() })
	end)
	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			colors(0.16, color)
			tw(face, 0.06, { Position = UDim2.fromOffset(0, 4) })
		end
	end)
	hit.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			colors(if flag then 0.1 else 0, white)
			tw(face, 0.12, { Position = UDim2.new() })
		end
	end)
	local v = { holder = holder, hit = hit, face = face, row = row, pop = pop }
	function v.setText(text: string)
		if v.label then v.label.Text = text end
	end
	return v
end

local function build()
	local gui = new("ScreenGui", {
		Name = "OfflineCashGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 20,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	}, PlayerGui)
	local dim = new("TextButton", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(10, 8, 20),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 1,
	}, gui)
	local holder = new("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, GuiService.TopbarInset.Height / 2),
		Size = UDim2.fromOffset(600, 448),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, gui)
	local fit = new("UIScale", { Name = "Fit" }, holder)
	local frame = new(
		"Frame",
		{ Name = "Pop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 },
		holder
	)
	local pop = new("UIScale", { Name = "PopScale" }, frame)

	local win = new("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromOffset(600, 440),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, frame)
	corner(win, 22)
	local frame2 = new("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 1,
	}, win)
	corner(frame2, 22)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(62, 70, 80), Color3.fromRGB(34, 38, 46)) },
		frame2
	)
	UIKit.studs(frame2, 26, 0.9, 1)
	for _, v2 in ipairs({ 0, 1 }) do
		local frame3 = new("Frame", {
			Name = "EdgeShade",
			AnchorPoint = Vector2.new(v2, 0),
			Position = UDim2.fromScale(v2, 0),
			Size = UDim2.new(0, 60, 1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 1,
		}, frame2)
		new(
			"UIGradient",
			{ Transparency = NumberSequence.new(if v2 == 0 then 0.7 else 1, if v2 == 0 then 1 else 0.7) },
			frame3
		)
	end

	local frame3 = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 70),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, win)
	grad3(frame3, Color3.fromRGB(226, 255, 92), Color3.fromRGB(140, 242, 36), Color3.fromRGB(70, 206, 24))
	local frame4 = new("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.new(0, 0, 1, -24),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, frame3)
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(80, 210, 28), Color3.fromRGB(58, 184, 22)) },
		frame4
	)
	UIKit.studs(frame3, 22, 0.86, 3)

	local frame5 = new("Frame", {
		Name = "Reflections",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.42, 0, 0.5, 0),
		Size = UDim2.fromOffset(420, 420),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, frame3)
	local function K(time, value: number): NumberSequenceKeypoint
		return NumberSequenceKeypoint.new(time, value)
	end
	new("UIGradient", {
		Rotation = 30,
		Transparency = NumberSequence.new({
			K(0, 1), K(0.3, 1), K(0.305, 0.74), K(0.36, 0.74), K(0.365, 1), K(0.42, 1), K(0.425, 0.8), K(0.45, 0.8), K(0.455, 1), K(0.52, 1),
			K(0.525, 0.7), K(0.585, 0.7), K(0.59, 1),
			K(1, 1),
		}),
	}, frame5)
	local frame6 = new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, frame3)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.66, 1) }, frame6)

	local frame7 = new("Frame", {
		Name = "Shine",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, frame3)
	local shine = new("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame7)
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.fromOffset(0, 68),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, win)
	local textLabel = label(frame3, "Welcome Back!", 50, white, 4.5, {
		Name = "Title",
		Size = UDim2.new(1, 0, 1, -4),
		ZIndex = 6,
	})
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, Color3.fromRGB(250, 255, 222)) }, textLabel)

	label(win, "You earned:", 46, white, 4.5, {
		Name = "Earned",
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, 0, 0, 52),
		ZIndex = 6,
	})

	local frame8 = new("Frame", {
		Name = "Well",
		Position = UDim2.fromOffset(24, 138),
		Size = UDim2.new(1, -48, 0, 150),
		BackgroundColor3 = Color3.fromRGB(10, 11, 16),
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, win)
	corner(frame8, 18)
	local frame9 = new("Frame", {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, frame8)
	corner(frame9, 15)
	local parent = bstroke(frame9, 4, Color3.new(0, 0, 0))
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.25, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, parent)

	local frame10 = new("Frame", {
		Name = "CashRow",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
	}, frame8)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame10)
	local frame11 = new("Frame", {
		Name = "IconBox",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(170, 150),
		LayoutOrder = 1,
		ZIndex = 5,
	}, frame10)
	local rays = new("ImageLabel", {
		Name = "Rays", BackgroundTransparency = 1, Image = Rays, ImageColor3 = Color3.fromRGB(190, 255, 90), ImageTransparency = 0.7,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(250, 250),
		ZIndex = 4,
	}, frame11)
	local glow = new("ImageLabel", {
		Name = "Glow", BackgroundTransparency = 1, Image = Glow, ImageColor3 = Color3.fromRGB(150, 255, 70), ImageTransparency = 0.4,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(210, 180),
		ZIndex = 4,
	}, frame11)
	local icon = new("ImageLabel", {
		Name = "Cash", BackgroundTransparency = 1, Image = Cash, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(178, 160),
		Rotation = -6,
		ZIndex = 6,
	}, frame11)
	local iconScale = new("UIScale", {}, icon)
	local frame12 = new("Frame", {
		Name = "AmountHolder",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 150),
		LayoutOrder = 2,
		ZIndex = 6,
	}, frame10)
	local amtScale = new("UIScale", {}, frame12)
	local amt = label(frame12, "$0", 92, white, 6, {
		Name = "Amount",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 150),
		ZIndex = 7,
	})
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(196, 255, 54), Color3.fromRGB(108, 232, 24)) },
		amt
	)

	local info = label(win, "", 22, Color3.fromRGB(226, 232, 226), 3, {
		Name = "Info",
		Position = UDim2.fromOffset(0, 296),
		Size = UDim2.new(1, 0, 0, 26),
	})

	local claim = shopButton(
		win, "Claim", Color3.fromRGB(180, 255, 80), Color3.fromRGB(100, 226, 46), Color3.fromRGB(46, 172, 40),
		UDim2.fromOffset(248, 74), UDim2.new(0.5, -12, 0, 418), Vector2.new(1, 1), 12
	)
	claim.label = label(claim.row, "CLAIM", 46, white, 4, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 74),
		LayoutOrder = 1,
		ZIndex = 12,
	})
	local dbl = shopButton(
		win, "Double", Color3.fromRGB(240, 120, 255), Color3.fromRGB(200, 64, 245), Color3.fromRGB(150, 30, 214),
		UDim2.fromOffset(248, 74), UDim2.new(0.5, 12, 0, 418), Vector2.new(0, 1), 12
	)
	new("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = Robux,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(46, 46),
		LayoutOrder = 1,
		ZIndex = 12,
	}, dbl.row)
	dbl.label = label(dbl.row, dblPrice(), 46, white, 4, {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 74),
		LayoutOrder = 2,
		ZIndex = 12,
	})
	local dblLabel = dbl.label
	LivePrice.Bind("OfflineX2", OfflineIncomeConfig.DoublePriceRobux, function(text): boolean
		if dblLabel.Parent then
			if tonumber(dblLabel.Text) then dblLabel.Text = tostring(text) end
			return true
		end
		return false
	end)

	local tag = label(frame, "2x", 48, Color3.fromRGB(255, 120, 255), 5, {
		Name = "TwoX", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 254, 0, 342),
		Size = UDim2.fromOffset(80, 52), Rotation = 14, ZIndex = 20,
	})
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 160, 255), Color3.fromRGB(210, 40, 255)) },
		tag
	)

	-- No sale until a dedicated product and receipt handler are configured.
	dbl.holder.Visible, tag.Visible = false, false
	claim.holder.AnchorPoint = Vector2.new(0.5, 1)
	claim.holder.Position = UDim2.new(0.5, 0, 0, 418)
	local frame13 = new("Frame", {
		Name = "Outline",
		Position = UDim2.fromOffset(2.5, 2.5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		ZIndex = 30,
	}, win)
	corner(frame13, 19.5)
	bstroke(frame13, 4)
	rim(frame13, 19.5, 0.86, 2, 30)

	v = {
		gui = gui, dim = dim, holder = holder, fit = fit, pop = pop, win = win, rays = rays, glow = glow, icon = icon, iconScale = iconScale,
		amt = amt, amtScale = amtScale, info = info, claim = claim, dbl = dbl, tag = tag, shine = shine,
	}
	local function refit()
		fit.Scale = fitScale()
		holder.Position = UDim2.new(0.5, 0, 0.5, GuiService.TopbarInset.Height / 2)
	end
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
	refit()
	currentGui = gui
	return v
end

local flag = false
local fn
local currentAmount = 0

local function setAmount(amount: number)
	currentAmount = amount
	local text = money(if amount >= 1000 then amount else math.floor(amount))
	v.amt.Text = text
	v.amt.TextSize = math.floor(math.min(1, 6.5 / math.max(1, #text)) * 92)
end

local function landing()
	v.amtScale.Scale = if reducedMotion() then 1 else 1.22
	tw(v.amtScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	v.glow.ImageTransparency = 0
	tw(v.glow, 0.7, { ImageTransparency = 0.4 })
	v.iconScale.Scale = 1.08
	tw(v.iconScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function countUp(p: number, amount: number, p2: number)
	flag = true
	local startTime = os.clock()
	local lastText = ""
	local lastTime = 0
	local renderSteppedConnection
	local function finish()
		if not flag then return end
		flag = false
		fn = nil
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		setAmount(amount)
		landing()
	end
	fn = finish
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not v then return end
		local progress = math.clamp((os.clock() - startTime) / p2, 0, 1)
		if progress >= 1 then
			finish()
			return
		end
		local remaining = 1 - (1 - progress) ^ 3
		setAmount(p + (amount - p) * remaining)
		local text = v.amt.Text
		if text ~= lastText and os.clock() - lastTime > 0.055 then
			local now = os.clock()
			lastText = text
			lastTime = now
			sound.PlaybackSpeed = progress * 0.7 + 0.95
			sound.TimePosition = 0
			sound:Play()
			v.amtScale.Scale = 1.04
			tw(v.amtScale, 0.05, { Scale = 1 })
		end
	end)
end

local renderSteppedConnection
local function startIdle()
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if not v or not currentGui or not currentGui.Enabled then return end
		local now = os.clock()
		v.rays.Rotation = (v.rays.Rotation + dt * 12) % 360
		if not flag then
			local v2 = math.sin(now * 2.2) * 0.5 + 0.5
			v.glow.Size = UDim2.fromOffset(v2 * 22 + 200, v2 * 18 + 172)
			v.shine.Offset = Vector2.new(math.clamp(now % 6 / 6 / 0.3, 0, 1) * 2 + -1, 0)
		end
	end)
end

local function setButtonsEnabled(active: boolean)
	for _, v2 in ipairs({ v.claim, v.dbl }) do
		v2.hit.Active = active
		v2.hit.AutoButtonColor = false
		v2.holder:SetAttribute("Locked", not active)
	end
end

local _ = 0
local function setHold(hold: boolean)
	hold = false
	if hold == (LocalPlayer:GetAttribute("WelcomeBackHold") == true) then return end
	LocalPlayer:SetAttribute("WelcomeBackHold", nil)
end

local function close(callback)
	if not currentGui or kind == "closing" then return end
	kind = "closing"
	if fn then fn() end
	tw(v.pop, 0.18, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tw(v.dim, 0.18, { BackgroundTransparency = 1 })
	task.delay(0.19, function()
		if currentGui then currentGui.Enabled = false end
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		kind = "idle"
		currentPending = nil
		setHold(false)
		LocalPlayer:SetAttribute("WelcomeBackBusy", nil)
		if callback then callback() end
	end)
end

local function flyCash()
	if reducedMotion() or not currentGui then
		return
	end
	local position = v.icon.AbsolutePosition + v.icon.AbsoluteSize / 2
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local vector2 = Vector2.new(70, viewportSize.Y - 140)
	for i = 1, 7 do
		local imageLabel = new("ImageLabel", {
			BackgroundTransparency = 1, Image = Cash, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(54, 42),
			Position = UDim2.fromOffset(position.X + math.random(-60, 60), position.Y + math.random(-30, 30)), ZIndex = 50, Rotation = math.random(-20, 20),
		}, currentGui)
		task.delay(i * 0.035, function()
			tw(imageLabel, 0.5, {
				Position = UDim2.fromOffset(vector2.X, vector2.Y),
				Size = UDim2.fromOffset(28, 22),
				Rotation = math.random(-60, 60),
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.5, function() imageLabel:Destroy() end)
		end)
	end
end

local function onClaimed(amount: number)
	if fn then fn() end
	if amount > currentAmount + 0.5 then
		setAmount(amount)
	end

	UIFeedback.Play("Purchase")
	flyCash()
	task.delay(0.35, function() close() end)
end

local function claim()
	if kind ~= "showing" or not currentPending then return end
	if fn then fn() end
	kind = "claiming"
	setButtonsEnabled(false)
	local success, result = pcall(function()
		return OfflineIncome:InvokeServer("Claim", currentPending.id)
	end)
	if success and type(result) == "table" and result.ok then
		onClaimed(tonumber(result.amount) or currentPending.amount)
		return
	end
	local reason = if success and type(result) == "table" then tostring(result.reason) else "error"
	if reason == "none" or reason == "stale" then
		close()
		return
	end
	kind = "showing"
	setButtonsEnabled(true)
	if reason ~= "busy" then
		NoticeBanner.Show("COULDN'T CLAIM", "Please try again in a moment", "warn")
	end
end

local lastTime = 0
local function buyDouble()
	if kind ~= "showing" or not currentPending then return end
	if not currentPending.doubleReady then
		NoticeBanner.Show("COMING SOON", "The 2x Offline Cash claim is coming soon", "info")
		return
	end
	if fn then fn() end
	kind = "buying"
	setButtonsEnabled(false)
	local success, result = pcall(function()
		return OfflineIncome:InvokeServer("Double", currentPending.id)
	end)
	if not success or type(result) ~= "table" or not result.ok then
		kind = "showing"
		setButtonsEnabled(true)
		local reason = if success and type(result) == "table" then tostring(result.reason) else "error"
		if reason == "stale" then
			close()
			return
		end
		if reason ~= "busy" then NoticeBanner.Show("CAN'T BUY RIGHT NOW", reason, "warn") end
		return
	end
	lastTime = os.clock()
	v.dbl.setText("...")
end

MarketplaceService.PromptProductPurchaseFinished:Connect(function(
	userId: number,
	productId: number,
	isPurchased: boolean
)
	if
		userId ~= LocalPlayer.UserId
		or productId ~= OfflineIncomeConfig.DoubleProductId
		or kind ~= "buying"
		or not v
	then
		return
	end
	if not isPurchased then
		kind = "showing"
		v.dbl.setText(dblPrice())
		setButtonsEnabled(true)
		return
	end

	local thisTime = lastTime
	task.delay(20, function()
		if kind == "buying" and lastTime == thisTime and v then
			kind = "showing"
			v.dbl.setText(dblPrice())
			setButtonsEnabled(true)
		end
	end)
end)

task.spawn(function()
	local purchaseResult = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PurchaseResult", 30)
	if not purchaseResult then return end
	purchaseResult.OnClientEvent:Connect(function(kind2: string, p)
		if kind2 == "Cancelled" and type(p) == "table" and p.Key == "OfflineX2" and kind == "buying" and v then
			kind = "showing"
			v.dbl.setText(dblPrice())
			setButtonsEnabled(true)
		end
	end)
end)

OfflineIncomeEvent.OnClientEvent:Connect(function(kind2: string, p: number)
	p = tonumber(p) or 0
	if kind2 == "double" and currentGui and currentGui.Enabled and kind ~= "closing" then
		kind = "claiming"
		setButtonsEnabled(false)
		v.info.Text = "2x CLAIMED!"
		countUp(currentAmount, p, 0.7)
		task.delay(1.1, function() onClaimed(p) end)
	elseif kind2 == "double" or kind2 == "bonus" then
		UIFeedback.Play("Purchase")
		NoticeBanner.Show("2x OFFLINE CASH!", "+" .. money(p) .. " added", "ok", 3, true)
	elseif kind2 == "credit" then
		NoticeBanner.Show("2x SAVED", "Your next Offline Cash reward will be doubled", "ok", 3, true)
	end
end)

local function show(pending)
	if not currentGui then build() end
	currentPending = pending
	kind = "showing"
	currentAmount = 0
	setAmount(0)
	v.dbl.setText(dblPrice())
	v.claim.setText(pending.credit and "CLAIM 2X" or "CLAIM")
	v.info.Text = if pending.saved then "Includes unclaimed earnings" else
		"Away for " .. OfflineIncomeConfig.FormatDuration(pending.away or pending.eligible or 0) .. "  •  4% for up to 48h"
	setButtonsEnabled(true)
	v.fit.Scale = fitScale()
	currentGui.Enabled = true
	v.dim.BackgroundTransparency = 1
	tw(v.dim, 0.25, { BackgroundTransparency = 0.55 })
	if reducedMotion() then
		v.pop.Scale = 1
	else
		v.pop.Scale = 0.55
		tw(v.pop, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	UIFeedback.Play("Popup")
	startIdle()
	task.delay(if reducedMotion() then 0.05 else 0.35, function()
		if currentPending == pending and kind == "showing" then countUp(0, pending.amount, 1.5) end
	end)
end

local function bind()
	v.claim.hit.Activated:Connect(function()
		if not v.claim.holder:GetAttribute("Locked") then
			UIFeedback.Play("Click")
			claim()
		end
	end)
	v.dbl.hit.Activated:Connect(function()
		if not v.dbl.holder:GetAttribute("Locked") then
			UIFeedback.Play("Click")
			buyDouble()
		end
	end)
	v.dim.Activated:Connect(function()
		if fn then fn() end
	end)
	v.win.InputBegan:Connect(function(input)
		if
			(
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
			and fn
		then
			fn()
		end
	end)
end

local lastTime2 = os.clock()
local function screenBusy(): boolean
	if os.clock() - lastTime2 < 3 then return true end
	if (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) > 0 then return true end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return true end
	for _, childName in ipairs(childNames) do
		local screenGui = PlayerGui:FindFirstChild(childName)
		if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then return true end
	end
	return false
end

local debounce = false
local function check()
	if debounce or kind ~= "idle" then return end
	if
		LocalPlayer:GetAttribute("DataLoaded") ~= true
		or type(LocalPlayer:GetAttribute("OfflinePending")) ~= "string"
	then
		return
	end
	debounce = true

	LocalPlayer:SetAttribute("WelcomeBackBusy", true)
	task.spawn(function()
		while screenBusy() and type(LocalPlayer:GetAttribute("OfflinePending")) == "string" do
			local flag = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
				and LocalPlayer:GetAttribute("IsThrowing") ~= true
			if flag then
				for _, childName in ipairs(childNames) do
					local screenGui = PlayerGui:FindFirstChild(childName)
					if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
						flag = false
					end
				end
			end
			setHold(flag)
			task.wait(0.1)
		end
		setHold(type(LocalPlayer:GetAttribute("OfflinePending")) == "string")
		local success, result = pcall(function() return OfflineIncome:InvokeServer("State") end)
		debounce = false
		if not success or type(result) ~= "table" or type(result.pending) ~= "table" then
			setHold(false)
			LocalPlayer:SetAttribute("WelcomeBackBusy", nil)
			return
		end
		local pending = result.pending

		if
			type(pending.amount) ~= "number"
			or pending.amount <= 0
			or kind ~= "idle"
			or type(pending.id) ~= "string"
		then
			if kind == "idle" then
				setHold(false)
				LocalPlayer:SetAttribute("WelcomeBackBusy", nil)
			end
			return
		end
		if not currentGui then
			build()
			bind()
		end
		show(pending)
	end)
end
LocalPlayer:GetAttributeChangedSignal("OfflinePending"):Connect(function()
	local offlinePending = LocalPlayer:GetAttribute("OfflinePending")
	if kind == "showing" and currentPending and offlinePending ~= currentPending.id then
		close(function() task.defer(check) end)
		return
	end
	if
		kind == "idle"
		and type(offlinePending) == "string"
		and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
		and LocalPlayer:GetAttribute("IsThrowing") ~= true
	then
		setHold(true)
	end
	if kind == "idle" and offlinePending == nil and not debounce then setHold(false) end
	check()
end)
LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
	lastTime2 = os.clock()
	check()
end)
check()

-- Functions the bytecode holds but nothing creates:
do
	local v2, v3, instance, v4 -- captured from code that is gone
	local function unused()
		if v2 == v3 and instance:GetAttribute("WelcomeBackHold") == true and (not v4 or not v4.Enabled) then
			instance:SetAttribute("WelcomeBackHold", nil)
		end
	end
end