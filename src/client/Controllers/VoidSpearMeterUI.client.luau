local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local VoidSpearConfig = require(Shared:WaitForChild("VoidSpearConfig"))
local LivePrice = require(Shared:WaitForChild("LivePrice"))
local UIKit = require(Shared:WaitForChild("UIKit"))
local VoidCelebration = require(Shared:WaitForChild("VoidCelebration"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local VoidSpear = Remotes:WaitForChild("VoidSpear")
local VoidSpearFx = Remotes:WaitForChild("VoidSpearFx")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(10, 4, 20)
local color2 = Color3.fromRGB(255, 214, 92)
local color3 = Color3.fromRGB(220, 226, 245)
local color4 = Color3.fromRGB(190, 255, 150)
local color5 = Color3.fromRGB(70, 220, 90)
local colors = { Color3.fromRGB(160, 100, 255), Color3.fromRGB(78, 34, 160) }
local colors2 = { Color3.fromRGB(255, 228, 120), Color3.fromRGB(206, 142, 30) }
local Green = UIKit.C.Green
local colors3 = { Color3.fromRGB(96, 90, 116), Color3.fromRGB(48, 44, 62) }
local colors4 = { Color3.fromRGB(236, 74, 84), Color3.fromRGB(150, 22, 40) }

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
local function label(frame, text: string, textSize: number, items, thickness: number?)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = white,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	for k, item in pairs(items) do
		textLabel[k] = item
	end
	new(
		"UIStroke",
		{ Thickness = thickness or 2, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual },
		textLabel
	)
	return textLabel
end
local function sfx(soundId: string, volume: number, playbackSpeed: number, duration: number?)
	local function go()
		local sound = new("Sound", {
			SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX"),
			SoundId = soundId,
			Volume = volume,
			PlaybackSpeed = playbackSpeed,
		}, SoundService)
		sound:Play()
		sound.Ended:Once(function() sound:Destroy() end)
		task.delay(6, function()
			if sound.Parent then sound:Destroy() end
		end)
	end
	if duration and duration > 0 then
		task.delay(duration, go)
	else
		go()
	end
end

local screenGui = new("ScreenGui", {
	Name = "VoidSpearMeter", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 6, Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local frame = new("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0.13, 0),
	Size = UDim2.fromOffset(330, 196),
	BackgroundTransparency = 1,
}, screenGui)
local uiScale = new("UIScale", {}, frame)

local frame2 = new("Frame", {
	Name = "Card",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(165, 85),
	Size = UDim2.fromOffset(330, 170),
	BackgroundColor3 = white,
	ZIndex = 1,
}, frame)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, frame2)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 32, 84)), ColorSequenceKeypoint.new(0.42, Color3.fromRGB(20, 12, 34)), ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 4, 12)),
	}),
}, frame2)
local uiStroke = new(
	"UIStroke",
	{ Thickness = 3, Color = white, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame2
)
local uiGradient = new("UIGradient", {
	Rotation = 25,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(196, 150, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(104, 56, 214)), ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 150, 255)),
	}),
}, uiStroke)
local frame3 = new("Frame", {
	BackgroundColor3 = white,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(6, 5),
	Size = UDim2.new(1, -12, 0, 36),
	ZIndex = 1,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame3)
new("ImageLabel", {
	BackgroundTransparency = 1, Image = UIKit.STUD_TILE or "rbxassetid://91886208165707", ScaleType = Enum.ScaleType.Tile,
	TileSize = UDim2.fromOffset(22, 22), ImageTransparency = 1, Size = UDim2.fromScale(1, 1),
	ZIndex = 1,
}, frame2)
local frame4 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(56, 56),
	Size = UDim2.fromOffset(90, 90),
	BackgroundColor3 = white,
	ZIndex = 2,
}, frame2)
new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(104, 68, 160), Color3.fromRGB(34, 20, 58)) },
	frame4
)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame4)
new("UIStroke", { Thickness = 2.5, Color = Color3.fromRGB(150, 100, 235), Transparency = 0.25 }, frame4)
local imageLabel = new("ImageLabel", {
	Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(56, 56), Size = UDim2.fromOffset(94, 94), BackgroundTransparency = 1,
	Image = "rbxassetid://117669271733962",
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 4,
}, frame2)
label(frame2, "VOID SPEAR", 22, { Position = UDim2.fromOffset(112, 10), Size = UDim2.fromOffset(130, 24), ZIndex = 3 })

local frame5 = new("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 9),
	Size = UDim2.fromOffset(78, 28),
	BackgroundColor3 = Color3.fromRGB(8, 5, 14),
	ZIndex = 3,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame5)
local uiStroke2 = new("UIStroke", { Thickness = 2, Color = color2 }, frame5)
local textLabel = label(frame5, "x0 LEFT", 16, {
	Size = UDim2.fromScale(1, 1),
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 4,
})
local uiScale2 = new("UIScale", {}, frame5)

local imageLabel2 = new("ImageLabel", {
	BackgroundTransparency = 1,
	Image = "rbxassetid://123943967318800",
	Position = UDim2.fromOffset(110, 38),
	Size = UDim2.fromOffset(42, 42),
	ZIndex = 3,
}, frame2)
local textLabel2 = label(frame2, "×100 LUCK", 38, {
	Position = UDim2.fromOffset(156, 36),
	Size = UDim2.fromOffset(170, 44),
	TextColor3 = white,
	ZIndex = 3,
}, 3)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color4, color5) }, textLabel2)
label(frame2, "ONE THROW • PERFECT GUARANTEED", 12, {
	Position = UDim2.fromOffset(113, 81),
	Size = UDim2.fromOffset(204, 15),
	TextColor3 = color3,
	ZIndex = 3,
}, 1.5)

local button = UIKit.Button(frame2, {
	name = "Action",
	size = UDim2.fromOffset(306, 50),
	position = UDim2.fromOffset(12, 104),
	colors = colors,
	text = "USE",
	textSize = 26,
	z = 5,
	click = false,
})

local frame6 = new("Frame", {
	Name = "Soon", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, 2), Size = UDim2.fromOffset(52, 20),
	BackgroundColor3 = Color3.fromRGB(30, 20, 46),
	ZIndex = 12,
	Visible = false,
}, button.holder)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame6)
new("UIStroke", { Thickness = 1.5, Color = color2 }, frame6)
label(frame6, "SOON", 12, {
	Size = UDim2.fromScale(1, 1),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextColor3 = color2,
	ZIndex = 13,
}, 1)

local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local guiObject
local clone

local foundLabel
for _, label2 in ipairs(button.holder:GetDescendants()) do
	if label2:IsA("TextLabel") and label2.Text == "USE" then
		foundLabel = label2
		break
	end
end

if foundLabel then
	local buyRow = Instance.new("Frame")
	buyRow.Name = "BuyRow"
	buyRow.BackgroundTransparency = 1
	buyRow.AnchorPoint = foundLabel.AnchorPoint
	buyRow.Position = foundLabel.Position
	buyRow.Size = foundLabel.Size
	buyRow.ZIndex = foundLabel.ZIndex
	buyRow.Visible = false
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 8)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = buyRow
	local function part(text: string, layoutOrder: number)
		local clone = foundLabel:Clone()
		for _, child in ipairs(clone:GetChildren()) do
			if child:IsA("UITextSizeConstraint") or child:IsA("UISizeConstraint") then
				child:Destroy()
			end
		end
		clone.Name = "Part" .. layoutOrder
		clone.Text = text
		clone.TextScaled = false
		clone.AutomaticSize = Enum.AutomaticSize.X
		clone.AnchorPoint = Vector2.zero
		clone.Position = UDim2.new()
		clone.Size = UDim2.new(0, 0, 1, 0)
		clone.LayoutOrder = layoutOrder
		clone.Parent = buyRow
		return clone
	end

	local rounded = math.floor(foundLabel.TextSize * 1.08 + 0.5)
	local robuxIcon = Instance.new("ImageLabel")
	robuxIcon.Name = "RobuxIcon"
	robuxIcon.BackgroundTransparency = 1
	robuxIcon.Image = ShopFxAssets.Robux
	robuxIcon.ScaleType = Enum.ScaleType.Fit
	robuxIcon.Size = UDim2.fromOffset(rounded, rounded)
	robuxIcon.LayoutOrder = 2
	robuxIcon.ZIndex = foundLabel.ZIndex
	robuxIcon.Parent = buyRow
	clone = part("0", 3)
	buyRow.Parent = foundLabel.Parent
	guiObject = buyRow
end

LivePrice.Bind("VoidIntro1", 9, function(text): boolean
	if clone and tonumber(clone.Text) and clone.Text ~= "0" then clone.Text = tostring(text) end
	return true
end)
local function setBuyPrice(price: number?)
	if guiObject and clone then
		guiObject.Visible = price ~= nil
		if price then
			clone.Text = tostring(price)
			button.setText("")
		end
	elseif price then
		button.setText(("R$ %d"):format(price))
	end
end

local frame7 = new("Frame", {
	Name = "CancelSlot",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.625, 0.88),
	Size = UDim2.fromOffset(220, 42),
	BackgroundTransparency = 1,
}, screenGui)
local uiScale3 = new("UIScale", {}, frame7)
local button2 = UIKit.Button(frame7, {
	name = "CancelThrow", size = UDim2.fromOffset(220, 42), position = UDim2.fromOffset(0, 0),
	colors = colors4, text = "CANCEL THROW", textSize = 21, z = 5, click = false,
})
local textLabel3 = label(frame, "", 14, {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 178), Size = UDim2.fromOffset(320, 18),
	TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = color3,
	Visible = false,
	ZIndex = 6,
})
local v
local activated = false
local kind = "use"

local function charges()
	return LocalPlayer:GetAttribute("LuckCharges") or 0
end
local function armed(): boolean
	return LocalPlayer:GetAttribute("VoidArmed") == true
end

local function nextPrice()
	local v2 = v
	local robux
	if v2 and (v2.Robux or 0) > 0 then robux = v2.Robux end
	local productFor = VoidSpearConfig.ProductFor(LocalPlayer:GetAttribute("VoidPaid") or 0)
	if not robux and productFor and (productFor.Robux or 0) > 0 then robux = productFor.Robux end
	if not robux then return nil end

	return LivePrice.Get("VoidIntro1")
end

local flag = false

local textButton = new("TextButton", {
	Name = "ViewOdds", Position = UDim2.fromOffset(0, 173), Size = UDim2.fromOffset(330, 20), BackgroundTransparency = 1, Text = "VIEW BOOSTED ODDS",
	Font = Enum.Font.FredokaOne, TextSize = 15, TextColor3 = Color3.fromRGB(200, 170, 255), TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 4,
}, frame)
new("UIStroke", { Thickness = 1.6, Color = Color3.fromRGB(10, 6, 18) }, textButton)
textButton.Activated:Connect(function()
	local purchaseController = script.Parent:FindFirstChild("PurchaseController")
	local purchaseApi = purchaseController and purchaseController:FindFirstChild("PurchaseApi")
	if purchaseApi then
		task.spawn(function() pcall(function() purchaseApi:Invoke("Odds", "LuckCharge") end) end)
	end
end)

local function render()
	local charges2 = charges()
	if not flag then textLabel.Text = ("x%d LEFT"):format(charges2) end
	uiStroke2.Color = color2
	frame5.Visible = charges2 > 0
	frame6.Visible = false
	setBuyPrice(nil)
	if armed() or charges2 > 0 and LocalPlayer:GetAttribute("VoidWanted") == true then
		kind = "armed"
		button.setText("ARMED — THROW!")
		button.setColors(colors2)
	elseif charges2 > 0 then
		kind = "use"
		button.setText("USE")
		button.setColors(colors)
	elseif LocalPlayer:GetAttribute("SpinPaidAllowed") == false then
		local luckChargesHeld = tonumber(LocalPlayer:GetAttribute("LuckChargesHeld"))
		kind = "off"
		button.setText(if luckChargesHeld and luckChargesHeld > 0 then ("%d SAVED"):format(luckChargesHeld) else "NOT IN YOUR REGION")
		button.setColors(colors3)
	else
		local price = nextPrice()
		if price and v and v.CanBuy then
			kind = "buy"
			setBuyPrice(price)
			button.setColors(Green)
		elseif price then
			kind = "soon"
			setBuyPrice(price)
			button.setColors(Green)
			frame6.Visible = true
		else
			kind = "off"
			button.setText("COMING SOON")
			button.setColors(colors3)
		end
	end
end

local function refreshServer()
	task.spawn(function()
		local success, result = pcall(function() return VoidSpear:InvokeServer("State") end)
		if success and type(result) == "table" then
			v = result
			render()
		end
	end)
end

local function visibleNow(): boolean
	if LocalPlayer:GetAttribute("InThrowCinematic") ~= true then return false end

	if LocalPlayer:GetAttribute("ThrowMeterActive") ~= true then return false end

	if LocalPlayer:GetAttribute("IsThrowing") == true then return false end
	if LocalPlayer:GetAttribute("IsTraining") == true then return false end
	local luckySpinGui = PlayerGui:FindFirstChild("LuckySpinGui")
	if luckySpinGui and luckySpinGui.Enabled then return false end
	return true
end

local v2
local function fitScale()
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)

	local success, result = pcall(function() return UserInputService.PreferredInput end)
	local v
	if success and result ~= nil then
		v = result == Enum.PreferredInput.Touch
	else
		v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	end
	local clamped = math.clamp(math.min(vector.Y / 1080, vector.X / 1500), if v then 0.72 else 0.62, 1.1)

	local scale = math.min(clamped, vector.Y * 0.62 / 236)
	if v then scale *= 0.8 end
	uiScale.Scale = scale
	if v then
		frame.Position = UDim2.new(1, -14, 0.07, 0)
	else
		frame.Position = UDim2.new(1, -18, 0.13, 0)
	end

	local hit = button.hit
	if hit then
		v2 = v2 or hit.Size
		local size = v2
		if v then
			local clamped2 = math.max(0, (44 / scale - 50) / 2)
			hit.Size = UDim2.new(size.X.Scale, size.X.Offset + 12, size.Y.Scale, size.Y.Offset + clamped2 * 2)
			hit.Position = UDim2.fromOffset(-6, -clamped2)
		else
			hit.Size = size
			hit.Position = UDim2.fromOffset(0, 0)
		end
	end
end

local function placeCancel()
	local powerMeterGui = PlayerGui:FindFirstChild("PowerMeterGui")
	local anchor = powerMeterGui and powerMeterGui:FindFirstChild("Anchor")
	if not anchor or anchor.AbsoluteSize.Y <= 0 then return end
	local scale = anchor.AbsoluteSize.Y / 540
	uiScale3.Scale = math.max(scale, 0.7)
	local offset = anchor.AbsolutePosition - screenGui.AbsolutePosition
	frame7.Position = UDim2.fromOffset(
		offset.X + anchor.AbsoluteSize.X / 2,
		offset.Y + anchor.AbsoluteSize.Y * (89 / 90) + 14 * scale
	)
end

local flag2 = false
local fn
local function refreshVisible()
	local enabled = visibleNow()
	if enabled and not screenGui.Enabled then
		fitScale()
		render()
		refreshServer()
		placeCancel()
	end
	screenGui.Enabled = enabled
	if enabled and flag2 then
		flag2 = false
		if armed() then
			task.delay(0.12, function()
				if screenGui.Enabled then fn() end
			end)
		end
	end

	frame.Visible = (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) <= 0
end

local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local frame8 = new("Frame", {
	Name = "Sweep",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = white,
	BackgroundTransparency = 0.62,
	BorderSizePixel = 0,
	ZIndex = 2,
	Visible = false,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, frame8)
local uiGradient2 = new("UIGradient", {
	Rotation = 20,
	Offset = Vector2.new(-1.3, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, frame8)
local imageLabel3 = new("ImageLabel", {
	Name = "Halo",
	BackgroundTransparency = 1,
	Image = "rbxassetid://90975140206299",
	ImageColor3 = Color3.fromRGB(150, 84, 255),
	ImageTransparency = 0.6,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(165, 85),
	Size = UDim2.fromOffset(470, 300),
	ZIndex = 0,
}, frame)
local renderSteppedConnection
local fn2
local function stopMotion()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	frame2.Position = UDim2.fromOffset(165, 85)
	frame2.Rotation = 0
	imageLabel.Rotation = 0
	imageLabel2.Rotation = 0
	frame8.Visible = false
end
local function startMotion()
	stopMotion()
	local reducedMotionEnabled = GuiService.ReducedMotionEnabled
	local startTime = os.clock()
	local v = if reducedMotionEnabled then 0 else 400
	local v3 = 0
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		fn2()
		local elapsed = os.clock() - startTime

		dt = math.min(dt, 0.05)
		local v4 = math.exp(dt * -8.58)
		local cos = math.cos(dt * 6.883574652751286)
		local sin = math.sin(dt * 6.883574652751286)
		local v5 = (v3 + v * 8.58) / 6.883574652751286
		v, v3 = v4 * (v * cos + v5 * sin), v4 * (v3 * cos - (v5 * 8.58 + v * 6.883574652751286) * sin)
		if reducedMotionEnabled then return end
		frame2.Position = UDim2.fromOffset((math.abs(v) < 0.5 and 0 or v) + 165, 85)
		imageLabel3.Position = frame2.Position
		local remainder = (elapsed - 1.1) % 3.4
		local v6
		if elapsed < 1.1 or remainder > 1.3 then
			v6 = 0
		else
			v6 = math.sin(remainder * 2 * math.pi * 2.3) * math.exp(-remainder * 4)
		end
		frame2.Rotation = math.clamp(v3 * -0.0012, -3, 3) - v6 * 3.4
		imageLabel.Rotation = math.sin(elapsed * 1.5) * 4 - v6 * 9
		imageLabel2.Rotation = math.sin(elapsed * 1.9) * 9 + v6 * 16
		uiGradient.Rotation = elapsed * 60 % 360
		imageLabel3.ImageTransparency = 0.62 - math.sin(elapsed * 2.1) * 0.2 - math.abs(v6) * 0.2
		local v7 = (remainder - 0.25) / 0.8
		frame8.Visible = elapsed > 1.2 and v7 > 0 and v7 < 1
		if frame8.Visible then
			uiGradient2.Offset = Vector2.new(-1.3 + 2.6 * v7 * v7 * (3 - 2 * v7), 0)
		end
	end)
end
screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if screenGui.Enabled then
		startMotion()
	else
		stopMotion()
	end
end)
fn2 = placeCancel

local screenGui2 = new(
	"ScreenGui",
	{ Name = "VoidSpearFx", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 7 },
	PlayerGui
)

local function iconCenter()
	return imageLabel.AbsolutePosition + imageLabel.AbsoluteSize / 2 - screenGui2.AbsolutePosition
end
local function fxImg(
	image: string,
	vector: Vector2,
	p: number,
	imageColor: Color3,
	imageTransparency: number,
	zIndex: number?
)
	return new("ImageLabel", {
		BackgroundTransparency = 1, Image = image, ImageColor3 = imageColor, ImageTransparency = imageTransparency, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y), Size = UDim2.fromOffset(p, p), ZIndex = zIndex or 1,
	}, screenGui2)
end
local function useFx()
	imageLabel.Size = UDim2.fromOffset(94, 94)
	tw(imageLabel, 0.12, { Size = UDim2.fromOffset(112, 112) }, Enum.EasingStyle.Back).Completed:Once(function()
		tw(imageLabel, 0.35, { Size = UDim2.fromOffset(94, 94) }, Enum.EasingStyle.Quad)
	end)
end

local function purchaseFx()
	local vector = iconCenter()
	local scale = uiScale.Scale
	local instance = fxImg("rbxassetid://105259863655204", vector, 40 * scale, Color3.new(0, 0, 0), 0.05, 2)
	tw(instance, 0.55, { Size = UDim2.fromOffset(260 * scale, 260 * scale), Rotation = 260 }, Enum.EasingStyle.Quart)
	local frame = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = Color3.new(0, 0, 0),
		ZIndex = 3,
	}, screenGui2)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, frame)
	new("UIStroke", { Thickness = 3, Color = color3, Transparency = 0.2 }, frame)
	tw(frame, 0.3, { Size = UDim2.fromOffset(70 * scale, 70 * scale) }, Enum.EasingStyle.Back)
	for i = 1, 4 do
		local guiObject = fxImg("rbxassetid://71402826450383", vector, 150 * scale, color3, 1, 4)
		guiObject.Rotation = i * 90 + math.random(-20, 20)
		task.delay(i * 0.05 + 0.12, function()
			guiObject.ImageTransparency = 0.05
			tw(guiObject, 0.55, { ImageTransparency = 1, Size = UDim2.fromOffset(210 * scale, 210 * scale) })
		end)
		task.delay(0.9, function() guiObject:Destroy() end)
	end
	task.delay(0.55, function()
		tw(instance, 0.35, { ImageTransparency = 1, Size = UDim2.fromOffset(40, 40), Rotation = 420 })
		tw(frame, 0.3, { Size = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.4, function()
			instance:Destroy()
			frame:Destroy()
		end)
	end)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = "+1 VOID SPEAR", TextSize = 30 * scale, TextColor3 = white, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(vector.X + 60 * scale, vector.Y - 40 * scale), Size = UDim2.fromOffset(260, 36),
		ZIndex = 6,
		TextTransparency = 1,
	}, screenGui2)
	local uiStroke = new(
		"UIStroke",
		{ Thickness = 3, Color = Color3.fromRGB(60, 20, 120), Transparency = 1 },
		textLabel
	)
	tw(
		textLabel,
		0.25,
		{ TextTransparency = 0, Position = UDim2.fromOffset(vector.X + 60 * scale, vector.Y - 70 * scale) },
		Enum.EasingStyle.Back
	)
	tw(uiStroke, 0.25, { Transparency = 0 })
	task.delay(1.3, function()
		tw(textLabel, 0.4, {
			TextTransparency = 1,
			Position = UDim2.fromOffset(vector.X + 60 * scale, vector.Y - 95 * scale),
		})
		tw(uiStroke, 0.4, { Transparency = 1 })
		task.delay(0.45, function() textLabel:Destroy() end)
	end)
	uiScale2.Scale = 1.5
	tw(uiScale2, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)

	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2 + math.random() * 0.4
		local vector_2 = vector + Vector2.new(math.cos(angle), math.sin(angle)) * (110 + math.random() * 50) * scale
		local instance2 = fxImg("rbxassetid://123943967318800", vector, 18 * scale, white, 0, 6)
		local instance3 = fxImg(
			"rbxassetid://90975140206299",
			vector,
			40 * scale,
			Color3.fromRGB(150, 255, 160),
			0.45,
			5
		)
		local duration = 0.55 + math.random() * 0.15
		tw(instance2, duration, {
			Position = UDim2.fromOffset(vector_2.X, vector_2.Y),
			Size = UDim2.fromOffset(40 * scale, 40 * scale),
			Rotation = math.random(-160, 160),
		}, Enum.EasingStyle.Quart)
		tw(
			instance3,
			duration,
			{ Position = UDim2.fromOffset(vector_2.X, vector_2.Y), ImageTransparency = 1 },
			Enum.EasingStyle.Quart
		)
		task.delay(duration * 0.5, function()
			tw(instance2, duration * 0.5, { ImageTransparency = 1 })
		end)
		task.delay(duration + 0.05, function()
			instance2:Destroy()
			instance3:Destroy()
		end)
	end
	sfx("rbxassetid://124088692755885", 0.7, 1)
end

local function avatarPulse()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	local effects = Workspace:FindFirstChild("Effects") or Workspace
	local cframe = humanoidRootPart.CFrame
	local function part(items)
		local part2 = new("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Material = Enum.Material.Neon, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
		})
		for k, item in pairs(items) do
			part2[k] = item
		end
		part2.Parent = effects
		Debris:AddItem(part2, 1.4)
		return part2
	end
	tw(part({
		Shape = Enum.PartType.Ball,
		Color = Color3.fromRGB(60, 12, 110),
		Transparency = 0.35,
		Size = Vector3.new(2, 2, 2),
		CFrame = cframe,
	}), 0.45, { Size = Vector3.new(13, 13, 13), Transparency = 1 }, Enum.EasingStyle.Quart)
	local position = cframe.Position - Vector3.new(0, 2.9, 0)
	tw(part({
		Shape = Enum.PartType.Cylinder, Color = Color3.fromRGB(150, 90, 255), Transparency = 0.2, Size = Vector3.new(0.12, 2, 2),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
	}), 0.55, { Size = Vector3.new(0.12, 24, 24), Transparency = 1 }, Enum.EasingStyle.Quart)
	tw(part({
		Shape = Enum.PartType.Cylinder, Color = Color3.fromRGB(20, 4, 36), Transparency = 0.1, Size = Vector3.new(0.1, 1, 1),
		CFrame = CFrame.new(position + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	}), 0.7, { Size = Vector3.new(0.1, 16, 16), Transparency = 1 }, Enum.EasingStyle.Quart)
	local attachment = new(
		"Attachment",
		{},
		part({ Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2), CFrame = cframe })
	)
	local particleEmitter = new("ParticleEmitter", {
		Texture = "rbxassetid://123943967318800", Rate = 0, LightEmission = 0.3, LightInfluence = 0, Lifetime = NumberRange.new(0.55, 0.8),
		Speed = NumberRange.new(10, 16), SpreadAngle = Vector2.new(180, 60), Drag = 4, Rotation = NumberRange.new(-40, 40), RotSpeed = NumberRange.new(-180, 180),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.3, 1.1),
			NumberSequenceKeypoint.new(1, 0.2),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.7, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, attachment)
	particleEmitter:Emit(16)
end

local function meterCentre()
	local powerMeterGui = PlayerGui:FindFirstChild("PowerMeterGui")
	local anchor = powerMeterGui and powerMeterGui:FindFirstChild("Anchor")
	if not anchor or anchor.AbsoluteSize.Y <= 0 then return nil end
	return anchor.AbsolutePosition
		+ Vector2.new(anchor.AbsoluteSize.X / 2, anchor.AbsoluteSize.Y * 0.3)
		- screenGui2.AbsolutePosition
end
local function announce(vector: Vector2, p: number)
	local canvasGroup = new("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(p * 700, p * 150),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, screenGui2)
	local uiScale = new("UIScale", { Scale = 0.3 }, canvasGroup)
	local frame = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 8 }, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, p * 10), SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame)
	local frame9 = new("Frame", {
		Size = UDim2.fromOffset(p * 116, p * 116),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 8,
	}, frame)
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = "rbxassetid://90975140206299", ImageColor3 = Color3.fromRGB(150, 255, 160), ImageTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.9, 1.9),
		ZIndex = 8,
	}, frame9)
	local imageLabel = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://123943967318800",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
	}, frame9)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = "×100 LUCK", TextSize = p * 100, TextColor3 = white,
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, p * 130),
		LayoutOrder = 2,
		ZIndex = 9,
	}, frame)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color4, color5) }, textLabel)
	new("UIStroke", { Thickness = p * 6, Color = color }, textLabel)
	tw(uiScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	imageLabel.Rotation = -25
	tw(imageLabel, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back)
	task.delay(0.55, function()
		local vector_2 = meterCentre() or vector + Vector2.new(0, p * 80)
		tw(
			canvasGroup,
			0.3,
			{ Position = UDim2.fromOffset(vector_2.X, vector_2.Y), GroupTransparency = 1 },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)
		tw(uiScale, 0.3, { Scale = 0.25 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.3, function()
			local instance = fxImg(
				"rbxassetid://115140504724400",
				vector_2,
				p * 40,
				Color3.fromRGB(150, 235, 255),
				0.05,
				6
			)
			tw(
				instance,
				0.35,
				{ Size = UDim2.fromOffset(p * 300, p * 300), ImageTransparency = 1 },
				Enum.EasingStyle.Quart
			)
			local instance2 = fxImg(
				"rbxassetid://90975140206299",
				vector_2,
				p * 120,
				Color3.fromRGB(170, 240, 255),
				0.3,
				5
			)
			tw(instance2, 0.35, { Size = UDim2.fromOffset(p * 260, p * 260), ImageTransparency = 1 })
			task.delay(0.4, function()
				instance:Destroy()
				instance2:Destroy()
				canvasGroup:Destroy()
			end)
		end)
	end)
end

local function edgeBurst()
	for i, rotation in ipairs({ 0, 90, 180, 270 }) do
		local frame = new("Frame", {
			Name = "EdgeBurst" .. i,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(130, 50, 235),
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, screenGui2)
		new("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.18, 0.85),
				NumberSequenceKeypoint.new(0.3, 1), NumberSequenceKeypoint.new(1, 1),
			}),
		}, frame)
		tw(frame, 0.6, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.65, function() frame:Destroy() end)
	end
end

local function activationFx()
	VoidCelebration.Activate(function() pcall(avatarPulse) end)
end

fn = activationFx

local function flashHint(text: string)
	textLabel3.Text = text
	textLabel3.Visible = true
	task.delay(1.8, function()
		if textLabel3.Text == text then textLabel3.Visible = false end
	end)
end

local function pressAction()
	if activated then return end
	if kind == "use" then
		LocalPlayer:SetAttribute("VoidWanted", true)
		render()
		useFx()
	elseif kind == "buy" then
		activated = true
		local success, result = pcall(function() return VoidSpear:InvokeServer("Buy") end)
		activated = false
		if not success or type(result) ~= "table" or not result.ok then
			pcall(function() require(Shared:WaitForChild("UIFeedback")).Error() end)
			flashHint(success and type(result) == "table" and tostring(result.reason or "Try again") or "Try again")
		end
	elseif kind == "soon" then
		flashHint("Robux purchases open soon — win Void Spears on the Lucky Spin")
	elseif kind == "off" then
		flashHint(
			(tonumber(LocalPlayer:GetAttribute("LuckChargesHeld")) or 0) > 0
				and "Bought Void Spears can't be used in your country (Roblox rule). They stay saved"
				or "Void Spears can't be bought in your country (Roblox rule)"
		)
	elseif kind == "armed" then
		flashHint("Armed! Throw now — or CANCEL THROW to keep it")
	end
end
button.hit.Activated:Connect(pressAction)
button.hit.InputBegan:Connect(function(input)
	local userInputType = input.UserInputType
	if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
		LocalPlayer:SetAttribute("ThrowUiPressAt", os.clock())
	end
end)

local cancelAim
task.spawn(function()
	local throwController = script.Parent and script.Parent:WaitForChild("ThrowController", 30)
	cancelAim = throwController and throwController:WaitForChild("CancelAim", 30)
end)

local lastTime = -1
local function doCancel()
	if activated then return end
	if os.clock() - lastTime < 0.5 then return end
	lastTime = os.clock()
	local success, result = false, false
	if cancelAim then success, result = pcall(function() return cancelAim:Invoke() end) end
	if not success or not result then
		pcall(function() require(Shared:WaitForChild("UIFeedback")).Error() end)
		flashHint("Too late to cancel this throw")
	end
end
button2.hit.InputBegan:Connect(function(input)
	local userInputType = input.UserInputType
	if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
		LocalPlayer:SetAttribute("ThrowUiPressAt", os.clock())
		doCancel()
	end
end)
button2.hit.Activated:Connect(doCancel)

local PadKit = require(Shared:WaitForChild("PadKit"))
PadKit.Action("cancelThrow", function(): boolean
	if screenGui.Enabled then
		doCancel()
		return true
	end
	return false
end)
PadKit.Action("voidUse", function(): boolean
	if not screenGui.Enabled or kind ~= "use" then return false end
	pressAction()
	return true
end)
PadKit.Action("voidReady", function() return screenGui.Enabled and kind == "use" end)

VoidSpearFx.OnClientEvent:Connect(function(kind: string, p)
	if kind == "Purchased" then
		local value = tonumber(textLabel.Text:match("x(%d+)")) or 0
		if type(p) == "table" then v = p end
		local value2 = if type(p) == "table" and type(p.Charges) == "number" then p.Charges else charges()
		if screenGui.Enabled and value < value2 then
			flag = true
			local numberValue = Instance.new("NumberValue")
			numberValue.Value = value
			numberValue.Changed:Connect(function(x)
				textLabel.Text = ("x%d LEFT"):format(math.floor(x + 0.5))
			end)
			tw(
				numberValue,
				math.clamp(0.25 + 0.03 * (value2 - value), 0.3, 0.9),
				{ Value = value2 },
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out
			)
			task.delay(1, function()
				flag = false
				numberValue:Destroy()
				render()
			end)
		end
		render()
		VoidCelebration.Purchase(if type(p) == "table" and type(p.Added) == "number" then p.Added else 1)
		if screenGui.Enabled then
			uiScale2.Scale = 1.5
			tw(uiScale2, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
end)

for _, attributeName in ipairs({ "InThrowCinematic", "IsThrowing", "IsTraining", "TutorialStep", "ThrowMeterActive" }) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(refreshVisible)
end
local v3 = armed()
LocalPlayer:GetAttributeChangedSignal("VoidArmed"):Connect(function()
	local armed2 = armed()
	if armed2 and not v3 then
		if screenGui.Enabled then
			activationFx()
		else
			flag2 = true
		end
	elseif not armed2 then
		flag2 = false
	end
	v3 = armed2
end)
for _, attributeName in ipairs({
	"LuckCharges", "VoidArmed", "VoidWanted", "VoidPaid", "SpinPaidAllowed", "LuckChargesHeld",
}) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		render()
		if attributeName == "VoidPaid" then
			refreshServer()
		end
	end)
end
task.spawn(function()
	local luckySpinGui = PlayerGui:WaitForChild("LuckySpinGui", 30)
	if luckySpinGui then
		luckySpinGui:GetPropertyChangedSignal("Enabled"):Connect(refreshVisible)
	end
end)
local function hookCam()
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
	end
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCam)
hookCam()
fitScale()
render()
refreshVisible()