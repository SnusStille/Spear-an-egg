local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local LiveEventConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveEventConfig"))
if not LiveEventConfig.AdminUserIds[LocalPlayer.UserId] then return end
local LiveEventAdmin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("LiveEventAdmin", 30)
if not LiveEventAdmin then return end
local success, result = pcall(function()
	return require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("LiveEventVisuals", 5))
end)
if not success then result = nil end
local CelestialAwakening = LiveEventConfig.Presets.CelestialAwakening

local fromRGB = Color3.fromRGB
local success2, result2 = pcall(function()
	return require(ReplicatedStorage.Shared:FindFirstChild("Realm2Progress"))
end)
if not success2 then result2 = nil end
local flag = result2 ~= nil and result2.Active() == true
require(ReplicatedStorage.Shared:WaitForChild("UIKit"))
local HudAssets = require(ReplicatedStorage.Shared:WaitForChild("HudAssets"))
local backgroundColor = fromRGB(38, 41, 58)
local backgroundColor2 = fromRGB(27, 29, 42)
local backgroundColor3 = fromRGB(54, 58, 80)
local backgroundColor4 = fromRGB(74, 79, 106)
local color = fromRGB(18, 18, 22)
local textColor = fromRGB(240, 242, 250)
local result3 = fromRGB(178, 184, 208)
local color2 = fromRGB(255, 255, 255)
if flag then
	backgroundColor = fromRGB(44, 34, 66)
	backgroundColor2 = fromRGB(30, 22, 47)
	backgroundColor3 = fromRGB(63, 50, 92)
	backgroundColor4 = fromRGB(86, 70, 124)
	result3 = fromRGB(196, 184, 220)
end
local textColor2 = if flag then fromRGB(214, 168, 255) else fromRGB(255, 206, 92)

local textColor3 = fromRGB(88, 204, 62)
local textColor4 = fromRGB(230, 66, 70)
local result4 = fromRGB(248, 176, 48)
local textColor5 = fromRGB(134, 72, 232)
local color3 = fromRGB(232, 44, 62)
local backgroundColor5 = fromRGB(58, 146, 246)
local result5 = fromRGB(255, 188, 44)
local textColors = { fromRGB(70, 210, 190), fromRGB(235, 170, 70), fromRGB(170, 100, 255), fromRGB(255, 220, 120) }
local font = Font.fromEnum(Enum.Font.FredokaOne)
local font2 = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local FredokaOne = Enum.Font.FredokaOne

local function new(className, options, parent)
	local instance = Instance.new(className)
	for k, option in pairs(options or {}) do
		instance[k] = option
	end
	if parent then instance.Parent = parent end
	return instance
end
local function corner(parent, value: number?)
	new("UICorner", { CornerRadius = UDim.new(0, value or 8) }, parent)
end
local function stroke(parent, color4, thickness)
	return new(
		"UIStroke",
		{ Color = color4 or color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		parent
	)
end
local function text(parent, text2, textSize, textColor6, options)
	textSize = math.max(textSize or 14, 13)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = font2, Text = text2, TextSize = textSize or 14, TextColor3 = textColor6
			or textColor,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Size = UDim2.new(1, 0, 0, (textSize or 14) + 6),
	}, parent)
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	return textLabel
end
local function pad(parent, value: number?, p, value2: number?, p2)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, value or 0),
		PaddingRight = UDim.new(0, p or value or 0),
		PaddingTop = UDim.new(0, value2 or 0),
		PaddingBottom = UDim.new(0, p2 or value2 or 0),
	}, parent)
end
local function list(frame, value: number?, flag)
	return new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, value or 8),
		FillDirection = if flag then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		VerticalAlignment = if flag then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	}, frame)
end
local layoutOrder = 0
local function ord()
	layoutOrder += 1
	return layoutOrder
end
local function box(parent, yOffset, options)
	local udim = UDim2.new(1, 0, 0, yOffset)
	layoutOrder += 1

	local frame = new("Frame", { BackgroundTransparency = 1, Size = udim, LayoutOrder = layoutOrder }, parent)
	for k, option in pairs(options or {}) do
		frame[k] = option
	end
	return frame
end
local function card(parent, size, options)
	local backgroundColor = backgroundColor3
	layoutOrder += 1

	local frame = new("Frame", { BackgroundColor3 = backgroundColor, Size = size, LayoutOrder = layoutOrder }, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 13) }, frame)
	new("UIStroke", { Color = color or color, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)

	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color2, fromRGB(206, 202, 216)) }, frame)
	for k, option in pairs(options or {}) do
		frame[k] = option
	end
	return frame
end
local function button(parent, text2, p, p2: UDim2?, onActivated, flag)
	local name = "Btn_" .. text2:gsub("[^%w%+%-<>]", "")
	local size = p2 or UDim2.new(1, 0, 0, 36)
	local backgroundColor6 = if flag then backgroundColor else p
	layoutOrder += 1

	local textButton = new("TextButton", {
		Name = name, Size = size, Text = text2, Font = FredokaOne, TextSize = 16, AutoButtonColor = true,
		TextColor3 = if flag then p else color2, BackgroundColor3 = backgroundColor6, LayoutOrder = layoutOrder,
	}, parent)

	new("UICorner", { CornerRadius = UDim.new(0, 11) }, textButton)
	local color4 = if flag then p else color
	local rim = new(
		"UIStroke",
		{ Color = color4 or color, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton
	)

	rim.Name = "Rim"
	if not flag then
		new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color2),
				ColorSequenceKeypoint.new(0.48, fromRGB(238, 238, 244)),
				ColorSequenceKeypoint.new(0.8, fromRGB(206, 206, 216)),
				ColorSequenceKeypoint.new(0.82, fromRGB(158, 158, 172)),
				ColorSequenceKeypoint.new(1, fromRGB(150, 150, 164)),
			}),
		}, textButton)
		new(
			"UIStroke",
			{ Color = color, Thickness = 1.7, Transparency = 0.1, LineJoinMode = Enum.LineJoinMode.Round },
			textButton
		)
	end

	local uiScale = new("UIScale", {}, textButton)
	local function to(scale, duration)
		TweenService:Create(uiScale, TweenInfo.new(duration, Enum.EasingStyle.Quad), { Scale = scale }):Play()
	end
	textButton.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled then to(1.03, 0.1) end
	end)
	textButton.MouseLeave:Connect(function() to(1, 0.1) end)
	textButton.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			to(0.96, 0.05)
		end
	end)
	textButton.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			to(1, 0.12)
		end
	end)

	if onActivated then textButton.Activated:Connect(onActivated) end
	return textButton
end
local function field(frame, placeholderText, text2, udim, text3)
	local size = udim or UDim2.new(1, 0, 0, 34)
	layoutOrder += 1

	local frame2 = new("Frame", { BackgroundTransparency = 1, Size = size, LayoutOrder = layoutOrder }, frame)
	local textBox = new("TextBox", {
		Size = UDim2.fromScale(1, 1), PlaceholderText = placeholderText, Text = text2 or "", FontFace = font2, TextSize = 15,
		TextColor3 = textColor, PlaceholderColor3 = result3, BackgroundColor3 = backgroundColor4, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
	}, frame2)

	new("UICorner", { CornerRadius = UDim.new(0, 8) }, textBox)

	pad(textBox, 10, if text3 then 34 else 10)
	if text3 then
		text(frame2, text3, 12, result3, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(30, 16),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end
	return textBox
end
local function mmss(seconds): string
	seconds = math.max(0, math.floor(seconds + 0.5))
	local hours = math.floor(seconds / 3600)
	if hours > 0 then
		return ("%d:%02d:%02d"):format(hours, math.floor(seconds / 60) % 60, seconds % 60)
	end
	return ("%02d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

local screenGui = new("ScreenGui", {
	Name = "LiveEventAdmin",
	ResetOnSpawn = false,
	DisplayOrder = 210,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, LocalPlayer:WaitForChild("PlayerGui"))
local textButton = new("TextButton", {
	Name = "Toggle", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0, 150), Size = UDim2.fromOffset(64, 26), Text = "ADMIN",
	Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = fromRGB(255, 230, 150), BackgroundColor3 = fromRGB(40, 20, 70), BackgroundTransparency = 0.2,
}, screenGui)

new("UICorner", { CornerRadius = UDim.new(0, 8) }, textButton)

task.spawn(function()
	local success, result = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MenuMotion"))
	end)
	while success and textButton.Parent do
		local visible = not result.AnyOpen()
		if textButton.Visible ~= visible then textButton.Visible = visible end
		task.wait(0.15)
	end
end)

task.spawn(function()
	task.wait()
	local mainHUD = LocalPlayer.PlayerGui:WaitForChild("MainHUD", 20)
	local leftRail = mainHUD and mainHUD:WaitForChild("LeftRail", 10)
	local shop = leftRail and leftRail:WaitForChild("Shop", 10)
	local shopButton = shop and shop:WaitForChild("Button", 10)
	if not shopButton then return end
	local buttonClone = shopButton:Clone()
	for _, luaSourceContainer in buttonClone:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then luaSourceContainer:Destroy() end
	end
	local adminLook = Instance.new("Frame")
	adminLook.Name = "AdminLook"
	adminLook.BackgroundTransparency = 1
	adminLook.Size = UDim2.fromScale(1, 1)
	adminLook.Active = false
	for _, uiScale in buttonClone:GetChildren() do
		if uiScale:IsA("UIScale") then
			uiScale:Destroy()
		else
			uiScale.Parent = adminLook
		end
	end
	buttonClone:Destroy()
	local body = adminLook:FindFirstChild("Body")
	local shopBasketIcon = body and body:FindFirstChild("ShopBasketIcon")
	if shopBasketIcon then shopBasketIcon:Destroy() end
	if body then
		new("ImageLabel", {
			Name = "AdminIcon", BackgroundTransparency = 1, Image = HudAssets.Icons.SettingsGear, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.6, 0.6), ZIndex = 6,
		}, body)
	end
	local function grad(instance, p, p2)
		local uiGradient = instance and instance:FindFirstChildOfClass("UIGradient")
		if uiGradient then uiGradient.Color = ColorSequence.new(p, p2) end
	end
	local face = body and body:FindFirstChild("Face")
	local lip = body and body:FindFirstChild("Lip")
	local result = fromRGB(196, 140, 255)
	local result6 = fromRGB(104, 40, 196)
	local uiGradient = face and face:FindFirstChildOfClass("UIGradient")
	if uiGradient then uiGradient.Color = ColorSequence.new(result, result6) end

	local result7 = fromRGB(82, 24, 150)
	local result8 = fromRGB(58, 14, 112)
	local lipUiGradient = lip and lip:FindFirstChildOfClass("UIGradient")
	if lipUiGradient then lipUiGradient.Color = ColorSequence.new(result7, result8) end

	if face then
		local innerRim = face:FindFirstChild("InnerRim")
		if innerRim then innerRim.Color = fromRGB(222, 196, 255) end
		local texture = face:FindFirstChild("Texture")
		local streak = texture and texture:FindFirstChild("Streak")
		if streak then streak.BackgroundColor3 = fromRGB(222, 196, 255) end
		local reflect = face:FindFirstChild("Reflect")
		if reflect then reflect.BackgroundColor3 = fromRGB(222, 196, 255) end
	end
	for _, childName in { "Label", "LabelShadow" } do
		local child = body and body:FindFirstChild(childName)
		local hasInnerRing = face and face:FindFirstChild("InnerRing") ~= nil
		if hasInnerRing and face and childName == "Label" then
			face.BackgroundColor3 = fromRGB(124, 58, 214)
			face.BackgroundTransparency = 0.35
		end
		if child then
			child.Text = "Admin"
			if not hasInnerRing then
				child.Position = UDim2.new(0, 10, 0, child.Position.Y.Offset)
				child.Size = UDim2.new(1, -20, 0, child.Size.Y.Offset)
				child.TextXAlignment = Enum.TextXAlignment.Center
			end
		end
	end
	local band = face and face:FindFirstChild("Shine") and face.Shine:FindFirstChild("Band")
	local uiScale = leftRail:FindFirstChildOfClass("UIScale")
	local size = shop.Size
	local function apply()
		local scale = uiScale and uiScale.Scale or 1
		local v = scale * 0.6
		local xOffset, yOffset = size.X.Offset * v, size.Y.Offset * v
		textButton.Size = UDim2.fromOffset(xOffset, yOffset)
		local offset = shop.AbsolutePosition + shop.AbsoluteSize / 2 - screenGui.AbsolutePosition
		local x = offset.X + size.X.Offset * scale / 2 + 8 * scale
		textButton.AnchorPoint = Vector2.new(0, 0.5)
		textButton.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(offset.Y + 0.5))
	end
	apply()
	if uiScale then uiScale:GetPropertyChangedSignal("Scale"):Connect(apply) end
	local lastOffset = Vector2.zero
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not textButton.Parent or not shop.Parent then
			renderSteppedConnection:Disconnect()
			return
		end
		local offset = shop.AbsolutePosition + shop.AbsoluteSize / 2 - screenGui.AbsolutePosition
		if (offset - lastOffset).Magnitude > 0.5 then
			lastOffset = offset
			apply()
		end
	end)
	textButton.Text = ""
	textButton.BackgroundTransparency = 1
	local uiCorner = textButton:FindFirstChildOfClass("UICorner")
	if uiCorner then uiCorner:Destroy() end
	-- Admin button kept discreet (owner request 2026-12-28): scaled to
	-- 60% beside Shop and face muted; visible to admins only (top gate).
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Scale = 0.6
	uiScale2.Parent = adminLook
	adminLook.AnchorPoint = Vector2.new(0.5, 0.5)
	adminLook.Position = UDim2.fromScale(0.5, 0.5)
	adminLook.Size = UDim2.fromScale(1.25, 1.25)
	adminLook.Parent = textButton
	local function inner2()
		uiScale2.Scale = 0.6 * (uiScale and uiScale.Scale or 1)
		adminLook.Size = UDim2.fromOffset(size.X.Offset, size.Y.Offset)
	end
	uiScale2.Scale = 0.6 * (uiScale and uiScale.Scale or 1)
	adminLook.Size = UDim2.fromOffset(size.X.Offset, size.Y.Offset)
	if uiScale then uiScale:GetPropertyChangedSignal("Scale"):Connect(inner2) end
	local uiScale3 = Instance.new("UIScale")
	uiScale3.Parent = textButton
	textButton.MouseButton1Down:Connect(function() uiScale3.Scale = 0.94 end)
	textButton.MouseButton1Up:Connect(function() uiScale3.Scale = 1 end)
	textButton.MouseLeave:Connect(function() uiScale3.Scale = 1 end)
	if band then
		task.spawn(function()
			while textButton.Parent do
				band.Position = UDim2.fromScale(-0.6, 0)
				TweenService:Create(band, TweenInfo.new(0.9, Enum.EasingStyle.Quad), {
					Position = UDim2.fromScale(1.4, 0),
				}):Play()
				task.wait(4)
			end
		end)
	end
end)

local frame = new("Frame", {
	Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 676),
	BackgroundColor3 = backgroundColor, Visible = false,
}, screenGui)
frame:SetAttribute("CorrDecorated", true)
new("UICorner", { CornerRadius = UDim.new(0, 20) }, frame)
new("UIStroke", { Color = color or color, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)

local uiScale = new("UIScale", {}, frame)

local frame2 = new(
	"Frame",
	{ Name = "Sidebar", BackgroundColor3 = backgroundColor2, Size = UDim2.new(0, 180, 1, 0) },
	frame
)
new("UICorner", { CornerRadius = UDim.new(0, 20) }, frame2)

new("Frame", {
	BackgroundColor3 = backgroundColor2,
	BorderSizePixel = 0,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.new(0, 22, 1, 0),
}, frame2)
new("Frame", {
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.new(0, 3, 1, 0),
}, frame2)
text(frame2, "MYTHVAIL", 27, color2, {
	Font = FredokaOne,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -24, 0, 30),
})
text(frame2, flag and "ADMIN  •  REALM II" or "ADMIN  •  REALM I", 15, textColor2, {
	FontFace = font,
	Position = UDim2.fromOffset(19, 43),
	Size = UDim2.new(1, -24, 0, 18),
})
local frame3 = new("Frame", {
	Name = "Nav",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 76),
	Size = UDim2.new(1, -24, 1, -110),
}, frame2)
local list2 = list(frame3, 8)
text(frame2, "F8 opens / closes", 12, result3, { Position = UDim2.new(0, 18, 1, -28), Size = UDim2.new(1, -24, 0, 16) })

local frame4 = new("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(200, 12),
	Size = UDim2.new(1, -214, 0, 42),
}, frame)
local textLabel = text(frame4, "Home", 26, color2, {
	Font = FredokaOne,
	Size = UDim2.new(1, -474, 1, 0),
	TextScaled = true,
})
new("UITextSizeConstraint", { MaxTextSize = 27, MinTextSize = 13 }, textLabel)
local textLabel2 = new("TextLabel", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -54, 0.5, 0), Size = UDim2.fromOffset(128, 28), BackgroundColor3 = fromRGB(24, 60, 38),
	Text = "ALL SERVERS",
	FontFace = font, TextSize = 12, TextColor3 = textColor3,
}, frame4)

new("UICorner", { CornerRadius = UDim.new(0, 14) }, textLabel2)
new("UIStroke", { Color = color or color, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textLabel2)

local textButton2 = new("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(42, 42), Text = "X", FontFace = font, TextSize = 22,
	TextColor3 = color2, BackgroundColor3 = fromRGB(236, 62, 74),
}, frame4)

new("UICorner", { CornerRadius = UDim.new(0, 12) }, textButton2)
new("UIStroke", { Color = color or color, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textButton2)

local scrollingFrame = new("ScrollingFrame", {
	Name = "Content", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(196, 60), Size = UDim2.new(1, -206, 1, -102),
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = textColor2, CanvasSize = UDim2.fromOffset(0, 538), ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
}, frame)
pad(scrollingFrame, 4, 6, 4, 4)
local frame5 = new("Frame", {
	Name = "Tabs",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(200, 60),
	Size = UDim2.new(1, -214, 0, 34),
	Visible = false,
}, frame)
list(frame5, 8, true)
local textButtons = {}
local function refit()
	local currentCamera = workspace.CurrentCamera
	local vector = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
	local flag = vector.Y < 560
	local yOffset = if flag then 450 else 676
	frame.Size = UDim2.fromOffset(900, yOffset)
	if flag then
		uiScale.Scale = math.clamp(math.min((vector.Y - 8) / yOffset, (vector.X - 60) / 900), 0.4, 1)
	else
		uiScale.Scale = math.clamp(math.min((vector.Y - 60) / yOffset, (vector.X - 40) / 900), 0.5, 1.1)
	end
	list2.Padding = UDim.new(0, if flag then 5 else 8)
	for _, textButton in ipairs(textButtons) do
		textButton.Size = UDim2.new(1, 0, 0, if flag then 42 else 54)
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
refit()

local frame6 = new("Frame", {
	BackgroundColor3 = backgroundColor2,
	Position = UDim2.new(0, 200, 1, -36),
	Size = UDim2.new(1, -214, 0, 27),
}, frame)
new("UICorner", { CornerRadius = UDim.new(0, 13) }, frame6)

local textLabel3 = text(frame6, "Ready", 13, result3, {
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.new(1, -20, 1, 0),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
do
	local function setStatus(text2, textColor)
		textLabel3.Text = text2
		textLabel3.TextColor3 = textColor or result3
	end
end

local function transient(reason: string): boolean
	return reason == "Slow down"
		or reason:find("no answer", 1, true) ~= nil
		or reason:find("could not be written", 1, true) ~= nil
		or reason == "Failed"
		or reason == "Server error"
		or reason:find("could not be filtered", 1, true) ~= nil
end

local guiObjects = {}
local frame7 = new(
	"Frame",
	{
		BackgroundColor3 = fromRGB(12, 12, 15),
		Position = UDim2.new(0, 200, 1, -232),
		Size = UDim2.new(1, -214, 0, 190),
		Visible = false,
		ZIndex = 20,
	},
	frame
)

new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame7)
new("UIStroke", { Color = color or color, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame7)

local textLabel4 = text(frame7, "SERVERS", 12, result3, {
	FontFace = font,
	Position = UDim2.fromOffset(12, 6),
	Size = UDim2.new(1, -24, 0, 16),
	ZIndex = 21,
})
for i = 1, 8 do
	guiObjects[i] = text(frame7, "", 12, textColor, {
		Position = UDim2.fromOffset(12, i * 21 + 6), Size = UDim2.new(1, -24, 0, 18), ZIndex = 21,
		TextTruncate = Enum.TextTruncate.AtEnd,
		RichText = true,
	})
end

local v
do
	local function ago(seconds)
		seconds = math.max(0, math.floor(seconds))
		if seconds < 90 then return seconds .. "s" end
		if seconds < 5400 then return math.floor(seconds / 60) .. "m" end
		return ("%dh%02dm"):format(math.floor(seconds / 3600), math.floor(seconds / 60) % 60)
	end
end
local function drawDiag()
	if not v then
		textLabel4.Text = "SERVERS  •  send a command first"
		for _, guiObject in ipairs(guiObjects) do
			guiObject.Text = ""
		end
		return
	end
	local v2 = v
	textLabel4.Text = ("SERVERS  •  %s  •  applied in %d/%d"):format(v2.label, v2.done, v2.live)
	local clone = table.clone(v2.servers)
	table.sort(clone, function(a, b) return (if a.ok then 1 else 0) < (if b.ok then 1 else 0) end)
	for i, guiObject in ipairs(guiObjects) do
		local result = clone[i]
		if not result then
			guiObject.Text = ""
		else
			local text2 = result.ok and '<font color="#46C86E">✓ applied</font>'
				or '<font color="#E24848">✗ not yet</font>'
			local text3
			if result.err and v2.now - (tonumber(result.errAt) or 0) < 1800 then
				text3 = ('  <font color="#F0BE46">%s</font>'):format(tostring(result.err):gsub("[<>&]", ""))
			else
				text3 = ""
			end
			local text4 = "%s  %s  v%s  up %s  synced %s ago  %s%s%s"
			local text5 = tostring(result.job or "?"):sub(1, 6)
			local pv = tostring(result.pv or "?")
			local text6

			if result.up then
				local seconds = result.up
				seconds = math.max(0, math.floor(seconds))
				if seconds < 90 then
					text6 = seconds .. "s"
				elseif seconds < 5400 then
					text6 = math.floor(seconds / 60) .. "m"
				else
					text6 = ("%dh%02dm"):format(math.floor(seconds / 3600), math.floor(seconds / 60) % 60)
				end
			else
				text6 = "?"
			end

			local text7

			if tonumber(result.sync) and result.sync > 0 then
				local seconds = v2.now - result.sync
				seconds = math.max(0, math.floor(seconds))
				if seconds < 90 then
					text7 = seconds .. "s"
				elseif seconds < 5400 then
					text7 = math.floor(seconds / 60) .. "m"
				else
					text7 = ("%dh%02dm"):format(math.floor(seconds / 3600), math.floor(seconds / 60) % 60)
				end
			else
				text7 = "?"
			end

			guiObject.Text = text4:format(
				text2,
				text5,
				pv,
				text6,
				text7,
				result.sub == false and "no-sub " or "",
				tostring(result.players or 0) .. "p",
				text3
			)
		end
	end
end
do
	local textButton3 = new("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
	}, frame6)
	textButton3.Activated:Connect(function()
		if not v then return end
		frame7.Visible = not frame7.Visible
		if frame7.Visible then drawDiag() end
	end)
end
local count = 0
local function confirmApplied(label, result, isAnnounce)
	count += 1
	local thisCount = count
	local v2 = tonumber(result.v)
	local text2 = isAnnounce and "reached" or "applied in"

	if not v2 then
		textLabel3.Text = "✓ " .. label .. " — saved to the global record"
		textLabel3.TextColor3 = textColor3 or result3

		return
	end

	textLabel3.Text = label .. " — saved, waiting for servers…"
	textLabel3.TextColor3 = result4 or result3

	local startTime = os.clock()
	local done = 0
	local live = 0
	while os.clock() - startTime < 25 do
		task.wait(1.5)
		if thisCount ~= count then return end
		local success, result6 = pcall(function()
			return LiveEventAdmin:InvokeServer("servers", { fresh = true })
		end)
		if success and type(result6) == "table" and result6.ok and type(result6.servers) == "table" then
			local now = tonumber(result6.now) or workspace:GetServerTimeNow()
			local servers = {}
			done = 0
			live = 0
			for _, server in ipairs(result6.servers) do
				if type(server) == "table" and now - (tonumber(server.at) or 0) < 50 then
					live += 1
					local ok = v2 <= (tonumber(server.v) or 0)
					if ok then done += 1 end
					local clone = table.clone(server)
					clone.ok = ok
					table.insert(servers, clone)
				end
			end
			v = { label = label, done = done, live = live, servers = servers, now = now }
			if frame7.Visible then drawDiag() end
			if live > 0 and done == live then
				local text3 = ("✓ %s — %s %d/%d servers%s"):format(
					label,
					text2,
					done,
					live,
					isAnnounce and " (handed to their players)" or ""
				)
				textLabel3.Text = text3
				textLabel3.TextColor3 = textColor3 or result3

				return
			end
			local text3 = ("%s — saved, %s %d/%d servers so far…"):format(label, text2, done, live)
			textLabel3.Text = text3
			textLabel3.TextColor3 = result4 or result3
		end
	end

	if done == 0 then
		local text3 = ("✗ %s — saved, but no server confirmed it in 25 s (tap for details)"):format(label)
		textLabel3.Text = text3
		textLabel3.TextColor3 = textColor4 or result3
	else
		local text3 = ("⚠ %s — partly: %s %d/%d servers (tap for details)"):format(label, text2, done, live)
		textLabel3.Text = text3
		textLabel3.TextColor3 = result4 or result3
	end
end
local function send(kind: string, options, p, p2)
	options = options or {}
	options.cmdId = options.cmdId or HttpService:GenerateGUID(false)
	options.issuedAt = options.issuedAt or workspace:GetServerTimeNow()
	p = p or kind
	textLabel3.Text = "Sending: " .. p .. " …"
	textLabel3.TextColor3 = result4 or result3

	task.spawn(function()
		local result
		for i = 1, 3 do
			local success, result6 = pcall(function()
				return LiveEventAdmin:InvokeServer(kind, options)
			end)
			if success and type(result6) == "table" then
				result = result6
			else
				result = { ok = false, reason = "no answer from the server" }
			end
			if result.ok then
				break
			end
			local reason = tostring(result.reason or "Failed")
			local v = if p2 == false then reason == "Slow down" else transient(reason)
			if not v or i == 3 then
				break
			end
			local text2 = ("Retrying: %s (%s) …"):format(p, reason)
			textLabel3.Text = text2
			textLabel3.TextColor3 = result4 or result3

			task.wait(i * 0.5)
		end
		if result.ok then
			confirmApplied(p, result, kind == "announce")
		else
			local text2 = "✗ " .. p .. " — " .. tostring(result.reason or "failed")
			textLabel3.Text = text2
			textLabel3.TextColor3 = textColor4 or result3
		end
	end)
end

local textButton3 = new("TextButton", {
	Text = "",
	AutoButtonColor = false,
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 0.45,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 30,
	Visible = false,
}, frame)

new("UICorner", { CornerRadius = UDim.new(0, 20) }, textButton3)

local frame8 = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(430, 200),
	BackgroundColor3 = backgroundColor3,
	ZIndex = 31,
}, textButton3)

new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame8)
new("UIStroke", { Color = color or color, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame8)

local textLabel5 = text(frame8, "", 18, color2, {
	FontFace = font,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	ZIndex = 32,
})
local textLabel6 = text(frame8, "", 14, result3, {
	Position = UDim2.fromOffset(18, 42),
	Size = UDim2.new(1, -36, 0, 92),
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 32,
})
local v2
local textButton4 = new("TextButton", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -14), Size = UDim2.fromOffset(192, 46), Font = FredokaOne, TextSize = 17,
	TextColor3 = color2, BackgroundColor3 = textColor4, Text = "Confirm", ZIndex = 32,
}, frame8)

new("UIStroke", { Color = color or color, Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textButton4)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, textButton4)

do
	local textButton5 = new("TextButton", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -14), Size = UDim2.fromOffset(192, 46), Font = FredokaOne, TextSize = 17,
		TextColor3 = textColor, BackgroundColor3 = backgroundColor4, Text = "Cancel", ZIndex = 32,
	}, frame8)

	new(
		"UIStroke",
		{ Color = color or color, Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton5
	)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, textButton5)

	local function confirm(text2, text3, text4, backgroundColor, p)
		textLabel5.Text = text2
		textLabel6.Text = text3
		textButton4.Text = text4
		textButton4.BackgroundColor3 = backgroundColor
		v2 = p
		textButton3.Visible = true
	end
	textButton4.Activated:Connect(function()
		textButton3.Visible = false
		local fn = v2
		v2 = nil
		if fn then fn() end
	end)
	textButton5.Activated:Connect(function()
		textButton3.Visible = false
		v2 = nil
	end)
end

local framesByName = {}
local textButtonsByName = {}
local functions = ({})

local names = {
	{ "Home", "🏠", { "Home" }, textColor5 },
	{ "Events", "✨", { "Events", "Giant Egg", "Blizzard", "Raid", "Awakening", "Egg Hunt", "Disco", "Dance" }, result5 },
	{ "Announce", "📢", { "Announce" }, color3 },
	{ "Realm II", "🔮", { "Realm II" }, fromRGB(150, 70, 230) }, { "Give", "🎁", { "Boosts", "Rewards" }, textColor3 },
	{ "People", "👥", { "Players", "Moderation", "Security" }, backgroundColor5 },
	{ "Inbox", "✉", { "Inbox" }, textColor5 },
}
local names2 = {}
for _, name in ipairs(names) do
	for _, key in ipairs(name[3]) do
		names2[key] = name
	end
	local props = {
		Name = 0,
		Size = 0,
		BackgroundColor3 = 0,
		AutoButtonColor = true,
		Text = "",
		LayoutOrder = 0,
	}
	props.Name = name[1]
	props.Size = UDim2.new(1, 0, 0, 52)
	props.BackgroundColor3 = backgroundColor2
	layoutOrder += 1

	props.LayoutOrder = layoutOrder
	local textButton5 = new("TextButton", props, frame3)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, textButton5)

	new(
		"UIStroke",
		{ Name = "Rim", Color = color, Thickness = 2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton5
	)
	text(textButton5, name[2], 22, color2, {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, 28, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		Name = "Icon",
	})
	text(textButton5, name[1], 20, result3, {
		FontFace = font,
		Position = UDim2.fromOffset(50, 0),
		Size = UDim2.new(1, -54, 1, 0),
		Name = "Label",
	})
	textButtonsByName[name[1]] = textButton5
	table.insert(textButtons, textButton5)
end
refit()
local function page(name, _)
	local frame = new(
		"Frame",
		{ Name = name, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 530), Visible = false },
		scrollingFrame
	)
	framesByName[name] = frame
	return frame
end
local currentKind
local currentWindow
local byKind = { Awakening = "Celestial Awakening", Raid = "Celestial Raid" }
local function fn(kind)
	if not framesByName[kind] then
		kind = (names2[kind] or {})[3] and names2[kind][3][1] or "Home"
	end
	local name = names2[kind]
	currentKind = kind
	for k, frame9 in pairs(framesByName) do
		frame9.Visible = k == kind
	end
	for k, textButton in pairs(textButtonsByName) do
		local flag = k == name[1]
		textButton.BackgroundColor3 = if flag then name[4] else backgroundColor2
		textButton.Rim.Transparency = if flag then 0 else 1
		textButton.Label.TextColor3 = if flag then color2 else result3
	end
	textLabel.Text = if name[1] == "Give" or name[1] == "People" then name[1] else byKind[kind] or kind

	for _, guiObject in ipairs(frame5:GetChildren()) do
		if guiObject:IsA("GuiObject") then guiObject:Destroy() end
	end
	local visible = #name[3] > 1 and kind ~= "Events"
	frame5.Visible = visible
	if visible and name[1] == "Events" then
		button(frame5, "◀  All events", backgroundColor4, UDim2.new(0, 150, 1, 0), function()
			fn("Events")
		end)
	elseif visible then
		for _, text2 in ipairs(name[3]) do
			button(
				frame5,
				text2,
				if text2 == kind then name[4] else backgroundColor4,
				UDim2.new(0, 150, 1, 0),
				function() fn(text2) end
			)
		end
	end
	scrollingFrame.Position = UDim2.fromOffset(196, if visible then 98 else 60)
	scrollingFrame.Size = UDim2.new(1, -206, 1, if visible then -140 else -102)
	scrollingFrame.CanvasPosition = Vector2.zero
	frame7.Visible = false
	if currentWindow then currentWindow.Visible = kind == "Egg Hunt" and frame.Visible end
	if functions[kind] then task.spawn(functions[kind]) end
end

local lastLiveEventState, result6
local function readState()
	local liveEventState = ReplicatedStorage:GetAttribute("LiveEventState")
	if liveEventState ~= lastLiveEventState then
		lastLiveEventState = liveEventState
		local success, result = pcall(function() return HttpService:JSONDecode(liveEventState) end)
		result6 = if success and type(result) == "table" then result else nil
	end
	return result6
end
local list3 = {
	{ key = "Luck", icon = "🍀", def = "4", cap = LiveEventConfig.Caps.Luck },
	{
		key = "Money",
		icon = flag and "🔮" or "💰",
		def = "2",
		cap = LiveEventConfig.Caps.Money,
		label = flag and "Essence" or nil,
	},
	{ key = "XP", icon = "💪", def = "2", cap = LiveEventConfig.Caps.XP, label = "Training" },
}
local list4 = {}
local success3, result7 = pcall(function() return require(ReplicatedStorage.Shared.NumberFormat) end)

local result8 = if success3 then result7 else nil

local function short(value)
	return if result8 and type(value) == "number" then result8.Abbreviate(value) else tostring(value)
end

local function parseQty(text2)
	text2 = tostring(text2 or ""):gsub("[%s,]", "")
	local match, match2 = text2:match("^(%d*%.?%d+)(%a*)$")
	if not match then return tonumber(text2) end
	if match2 == "" then return tonumber(match) end
	for i, v in ipairs(result8 and result8.Suffixes or {}) do
		if v ~= "" and v:lower() == match2:lower() then
			return tonumber(match) * 10 ^ ((i - 1) * 3)
		end
	end
	return tonumber(text2)
end
local fn2
local v3 = { rewards = {} }

local function statusCard(frame, size)
	local frame9 = card(frame, size)
	local textLabel = text(frame9, "INACTIVE", 12, result3, {
		FontFace = font,
		Position = UDim2.fromOffset(0, 10),
		Size = UDim2.new(1, 0, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	text(frame9, CelestialAwakening.Name, 16, color2, {
		FontFace = font,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local textLabel7 = text(frame9, "--:--", 34, color2, {
		Font = FredokaOne,
		Position = UDim2.fromOffset(0, 50),
		Size = UDim2.new(1, 0, 0, 38),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local textLabel8 = text(frame9, "No event running", 13, result3, {
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	table.insert(list4, function(data, p)
		local v = data
			and data.startAt
			and data.endAt
			and not (data.stoppedAt and data.stoppedAt >= data.startAt)
			and p < data.endAt
		if not v then
			textLabel.Text, textLabel.TextColor3, textLabel7.Text, textLabel8.Text = "INACTIVE", result3, "--:--", "No event running"
			return
		end
		if p < data.startAt then
			textLabel.Text, textLabel.TextColor3, textLabel7.Text, textLabel8.Text = "SCHEDULED", result4, mmss(data.startAt - p), "Starts in"
			return
		end
		textLabel.Text, textLabel.TextColor3, textLabel7.Text, textLabel8.Text = "EVENT ACTIVE", textColor3, mmss(data.endAt - p), "Event time remaining"
	end)
	return frame9
end
local function snowCard(frame, size)
	local frame9 = card(frame, size)
	text(frame9, "❄  BLIZZARD", 12, result3, {
		FontFace = font,
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 16),
	})
	local textLabel = text(frame9, "--", 20, color2, {
		FontFace = font,
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.new(1, -28, 0, 24),
	})
	local textLabel7 = text(frame9, "", 13, result3, {
		Position = UDim2.fromOffset(14, 56),
		Size = UDim2.new(1, -28, 0, 18),
		TextWrapped = true,
	})
	local texts = {
		off = "Gate closed (not approved for live servers)",
		disabled = "Cycle disabled",
		manual = "Paused: your manual event has priority",
		snow = "Snowing • x2 server Luck",
		cooldown = "Cooldown • next snowfall soon",
	}

	table.insert(list4, function(a, b)
		local success, result = pcall(LiveEventConfig.SnowAt, a, b)
		if not success or type(result) ~= "table" then return end
		textLabel.Text = (
			result.active and "SNOWING"
			or result.reason == "cooldown" and "COOLDOWN"
			or result.reason == "manual" and "PAUSED"
			or "OFF"
		) .. (if result.left then "  " .. mmss(result.left) else "")
		if result.active then
			textLabel.TextColor3 = textColor3
		elseif result.reason == "cooldown" then
			textLabel.TextColor3 = result4
		else
			textLabel.TextColor3 = color2
		end
		textLabel7.Text = texts[result.reason] or tostring(result.reason)
	end)
	return frame9
end
local function boostChips(frame, yOffset)
	local frame9 = box(frame, yOffset)
	list(frame9, 8, true)
	local result = {}
	for _, item in ipairs(list3) do
		local backgroundColor = backgroundColor3
		local udim = UDim2.new(1 / 3, -6, 1, 0)
		layoutOrder += 1

		local card2 = new(
			"Frame",
			{ BackgroundColor3 = backgroundColor, Size = udim, LayoutOrder = layoutOrder },
			frame9
		)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, card2)

		text(card2, item.icon .. "  " .. (item.label or item.key), 13, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -24, 0, 16),
		})
		local cur = text(card2, "x1", 22, color2, {
			Font = FredokaOne,
			Position = UDim2.fromOffset(12, 22),
			Size = UDim2.new(0.5, 0, 0, 26),
		})
		local left = text(card2, "off", 12, result3, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 28),
			Size = UDim2.new(0.5, -12, 0, 16),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		result[item.key] = { cur = cur, left = left, card = card2 }
	end
	table.insert(list4, function(p, p2)
		local success, result9 = pcall(LiveEventConfig.BoostsAt, p, p2)
		local untilAt = p and p.boosts and p.boosts.untilAt
		for _, item in ipairs(list3) do
			local v = success and type(result9) == "table" and result9[item.key] or 1
			result[item.key].cur.Text = ("x%s"):format(tostring(v))
			result[item.key].cur.TextColor3 = if v > 1 then textColor3 else result3
			result[item.key].left.Text = if v > 1 and untilAt then mmss(untilAt - p2) .. " left" else "off"
		end
	end)
	return result
end
local function openRaidControl()
	local adminEventPanel = LocalPlayer.PlayerGui:FindFirstChild("AdminEventPanel")
	local window = adminEventPanel and adminEventPanel:FindFirstChild("Window")
	if window then
		window.Visible = true
		frame.Visible = false
		if currentWindow then currentWindow.Visible = false end
	else
		textLabel3.Text = "Celestial Raid Control isn't available here"
		textLabel3.TextColor3 = result4 or result3
	end
end

local success4, result9 = pcall(function()
	return require(ReplicatedStorage.Shared:WaitForChild("GiantEggConfig", 10))
end)

local result10 = if success4 then result9 else nil
local lastGiantEgg, result11

local function eggState(p, p2)
	if not result10 then return "NOT HERE", result3, "" end
	local giantEgg = ReplicatedStorage:GetAttribute("GiantEgg")
	if giantEgg ~= lastGiantEgg then
		lastGiantEgg = giantEgg
		local success, result = pcall(function() return HttpService:JSONDecode(giantEgg) end)
		result11 = if success and type(result) == "table" then result else nil
	end
	local count = 0
	if result11 then
		for _, player in ipairs(Players:GetPlayers()) do
			if player:GetAttribute("GiantEggFight") == result11.id then count += 1 end
		end
		local ratio = (tonumber(ReplicatedStorage:GetAttribute("GiantEggHP")) or 0) / math.max(1, result11.max or 1)
		if result11.phase == "fall" then
			return "LANDING", result4, result10.NameOf(result11.world)
		end
		if result11.phase == "fight" then
			return ("LIVE  %d%%"):format(math.ceil(ratio * 100)), textColor3, ("%d fighting here"):format(count)
		end
		if result11.phase == "gone" then
			return "GOT AWAY", textColor4, "Time ran out: nobody gets an animal"
		end
		return "BROKEN", textColor3, "Everyone gets his animal"
	end
	local egg = p and type(p.egg) == "table" and p.egg or {}
	if tonumber(egg.at) and p2 < egg.at then
		return "IN " .. mmss(egg.at - p2), result4, "You dropped it"
	end
	if egg.off then return "OFF", textColor4, "None comes by itself" end
	if not result10.On() then return "NOT LIVE YET", result4, "Switched off in the game" end
	local seconds, v = result10.Next(p2)
	return
		"NEXT " .. mmss(seconds),
		color2,
		result10.NameOf(result10.WorldOf(v)):gsub("GIANT ", ""):gsub(" EGG", " egg")
end
local function dropEgg()
	textLabel5.Text = "Drop a giant egg now?"
	textLabel6.Text = "One lands in ALL servers in about 6 seconds. Everyone who hits it gets one animal when it breaks. If the time runs out first, nobody does."
	textButton4.Text = "Drop it"
	textButton4.BackgroundColor3 = result5
	v2 = function() send("egg", { op = "start" }, "Giant egg", true) end

	textButton3.Visible = true
end
local function startSnow()
	textLabel5.Text = "Start the Blizzard now?"
	textLabel6.Text = "Starts a 20 min snowfall with x2 Luck in ALL servers right now."
	textButton4.Text = "Start"
	textButton4.BackgroundColor3 = backgroundColor5
	v2 = function() send("snow", { op = "start" }, "Start Blizzard", true) end

	textButton3.Visible = true
end
do
	local function liveCard(frame, size, p, p2, callback, onActivated)
		local frame9 = card(frame, size)
		text(frame9, p .. "  " .. p2, 15, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(14, 9),
			Size = UDim2.new(1, -24, 0, 18),
		})
		local textLabel = text(frame9, "--", 23, color2, {
			FontFace = font,
			Position = UDim2.fromOffset(14, 30),
			Size = UDim2.new(1, -24, 0, 26),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local textLabel7 = text(frame9, "", 14, result3, {
			Position = UDim2.fromOffset(14, 57),
			Size = UDim2.new(1, -24, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		table.insert(list4, function(a, b)
			local text2, textColor, text3 = callback(a, b)
			textLabel.Text = text2
			textLabel.TextColor3 = textColor
			textLabel7.Text = text3
		end)
		if onActivated then
			local textButton = new("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 3,
			}, frame9)
			textButton.Activated:Connect(onActivated)
		end
		return frame9
	end
	local function snowState(a, b)
		local success, result = pcall(LiveEventConfig.SnowAt, a, b)
		if not success or type(result) ~= "table" then return "--", result3, "" end
		local text2 = if result.left then "  " .. mmss(result.left) else ""
		if result.active then return "SNOWING" .. text2, textColor3, "x2 server Luck" end
		if result.reason == "cooldown" then
			return "NEXT" .. text2:sub(2), color2, "20 min, x2 server Luck"
		elseif result.reason == "manual" then
			return "PAUSED", result4, "Your event has priority"
		end
		return "OFF", textColor4, "None comes by itself"
	end
	local function raidState(p, p2: number)
		local raid = p and type(p.raid) == "table" and p.raid or nil
		local stage = raid and raid.stage or "idle"
		if stage == "prep" then
			return
				"PREPARING",
				result4,
				if type(raid.deadline) == "number" then "Starts in " .. mmss(raid.deadline - p2) else ""
		end
		if stage == "raid" and p2 < (tonumber(raid.startAt) or 0) + 240 then
			return "RUNNING", textColor3, "In every server"
		end
		if stage == "stopped" then return "STOPPED", textColor4, "" end
		return "READY", color2, "The big admin event"
	end
	local function awakeState(data, p)
		local v = data
			and data.startAt
			and data.endAt
			and not (data.stoppedAt and data.stoppedAt >= data.startAt)
			and p < data.endAt
		if not v then return "READY", color2, "Sky event in four phases" end
		if p < data.startAt then return "IN " .. mmss(data.startAt - p), result4, "Scheduled" end
		return "LIVE  " .. mmss(data.endAt - p), textColor3, "Sky event in four phases"
	end

	do
		local list5 = {}
		local success5, result12 = pcall(function()
			return require(ReplicatedStorage.Shared:WaitForChild("RarityRatingConfig", 5))
		end)

		local result13 = if success5 then result12 else nil

		do
			local success6, result14 = pcall(function()
				return require(ReplicatedStorage.Shared:WaitForChild("ZoneConfig", 5))
			end)

			local result15 = if success6 then result14 else nil

			function v3.log(id, qty)
				table.insert(list5, { id = id, n = qty or 1, t = os.clock() })
			end
			function v3.lately(id)
				local sum = 0
				for _, item in ipairs(list5) do
					if item.id == id and os.clock() - item.t < 3600 then sum += item.n end
				end
				return sum
			end

			local dict = {}
			local function best(key: number)
				key = math.max(1, math.floor(key))
				if dict[key] then return dict[key] end
				local sum
				pcall(function()
					local id = result15.Zones[math.min(12, #result15.Zones)].Id
					local chances = result13.Chances(id, key)
					sum = (chances[id .. "_5"] or 0) + (chances[id .. "_6"] or 0)
				end)
				dict[key] = sum or math.min(0.06, key ^ 0.82 * 0.0002)
				return dict[key]
			end
			local function hours(p: number): string
				if p < 0.95 then
					return (("%d min"):format(math.max(1, math.floor(p * 60 + 0.5))))
				elseif p < 48 then
					return (("%s h"):format((("%.1f"):format(p)):gsub("%.0$", "")))
				end
				return (("%d days"):format(math.floor(p / 24 + 0.5)))
			end

			function v3.luckAdvice(luck: number, p: number)
				if luck <= 1 then return 0, "Pick a luck and how long it runs" end
				local clamped = math.max(1, math.floor(p / 20 + 0.3))
				local ratio = best(luck * 40) / math.max(1e-9, best(40))
				local product = clamped * 20 / 3600 * (ratio - 1)
				local v = if product <= 0.75 then 1 elseif product <= 3 then 2 else 3
				local text2 = ("about %d throw%s each = %s of normal playing for free"):format(
					clamped,
					clamped == 1 and "" or "s",
					hours(product)
				)
				local found
				if v > 1 then
					for _, v4 in ipairs({ 1800, 900, 300, 60, 30, 10 }) do
						if v4 < p and math.max(1, math.floor(v4 / 20 + 0.3)) * 20 / 3600 * (ratio - 1) <= 0.75 then
							found = v4
							break
						end
					end
				end

				return v, (v == 1 and "Fine: " or v == 2 and "Big: " or "Too much: ") .. text2, found
			end
			local function median(attributeName: string)
				local attributes = {}
				for _, player in ipairs(Players:GetPlayers()) do
					local attribute = tonumber(player:GetAttribute(attributeName))
					if player ~= LocalPlayer and attribute and attribute > 0 then
						table.insert(attributes, attribute)
					end
				end
				if #attributes == 0 then return nil end
				table.sort(attributes)
				return attributes[math.ceil(#attributes / 2)]
			end

			function v3.advice(data, p, kind: string)
				p = tonumber(p) or 1
				local kind2, flag = data.Kind, kind ~= "player"
				local sum = v3.lately(data.Id)
				local sum2 = p + (if flag then sum else 0)

				local text2
				if flag and sum > 0 then
					text2 = ("  (you gave %s in the last hour)"):format(if result8 and type(sum) == "number" then result8.Abbreviate(sum) else tostring(sum))
				else
					text2 = ""
				end
				if kind2 == "Charges" then
					if not flag then
						return
							if p <= 5 then 1 else 2,
							p <= 5 and "Fine for one player" or "A lot for one player: he will not need his own ones for a while",
							if p > 5 then 3 else nil
					end
					if sum2 <= 2 then
						return 1, "Fine: one x100 throw each is already a WOW" .. text2
					end
					return
						if sum2 <= 5 then 2 else 3,
						(sum2 <= 5 and "Big: " or "Too much: ") .. "you SELL Void Spears, with this many free ones nobody buys them" .. text2,
						if p > 1 then 1 else nil
				elseif kind2 == "Tickets" then
					if sum2 <= (if flag then 3 else 10) then return 1, "Fine" .. text2 end
					return
						if sum2 <= (if flag then 10 else 30) then 2 else 3,
						"Spins can give Void Spears and the rare spear, keep them special" .. text2,
						3
				elseif kind2 == "RiftEgg" then
					if not flag then
						return
							if p <= 2 then 1 else 2,
							p <= 2 and "Fine for one player" or "A lot of paid eggs for one player",
							if p > 2 then 1 else nil
					end
					return
						if sum2 <= 1 then 2 else 3,
						(sum2 <= 1 and "Big: " or "Too much: ") .. "this is a paid egg, everybody gets its animal for free" .. text2,
						if p > 1 then 1 else nil
				elseif kind2 == "Essence" or kind2 == "Cash" then
					local median2 = median(kind2 == "Essence" and "EssencePerSecond" or "MoneyPerSecond")
					if not median2 then
						return 0, "Nobody else is here to compare with, start small"
					end
					local hours2 = p / median2 / 3600
					local v = if hours2 <= 2 then 1 elseif hours2 <= 8 then 2 else 3
					local v4 = median2 * 3600
					v4 = 10 ^ math.floor(math.log10(math.max(1, v4)))
						* math.floor(v4 / 10 ^ math.floor(math.log10(math.max(1, v4))))
					return
						v,
						(v == 1 and "Fine: " or v == 2 and "Big: " or "Too much: ") .. ("%s of income for a normal player here"):format(hours(hours2)) .. (v == 3 and ", he can skip whole worlds" or "") .. text2,
						if v > 1 then v4 else nil
				elseif kind2 == "Power" or kind2 == "HeldPower" then
					local power = median("Power")
					if not power then
						return 0, "Nobody else is here to compare with, start small"
					end
					local ratio = p / power
					local v = if ratio <= 0.25 then 1 elseif ratio <= 1 then 2 else 3
					local text3

					if ratio >= 1 then
						local v4 = math.floor(ratio * 10) / 10
						text3 = ("Too much: %s times all the Power a normal player here has"):format(if result8 and type(v4) == "number" then result8.Abbreviate(v4) else tostring(v4))
					else
						text3 = ("%s%d %% of the Power a normal player here has"):format(
							v == 1 and "Fine: " or "Big: ",
							math.max(1, math.floor(ratio * 100))
						)
					end
					return v, text3, if v > 1 then math.floor(power * 0.2) else nil
				elseif kind2 == "Machine" or kind2 == "R2Progress" then
					return
						if flag then 3 else 2,
						flag and "Too much: everybody skips a part of the game" or "Big: he skips a part of the game",
						if p > 1 then 1 else nil
				elseif kind2 == "Pets" then
					local match = data.Name:match("%((%a+)%)") or ""
					local v
					if match == "Common" or match == "Rare" then
						v = 1
					elseif match == "Epic" or match == "Legendary" then
						v = 2
					else
						v = 3
					end
					if not flag then v = math.max(1, v - 1) end
					return
						v,
						(if v == 1 then "Fine" elseif v == 2 then "Big: a " .. match .. " is something people work for" else "Too much: when everybody has a " .. match .. " nobody hunts it any more") .. text2,
						if p > 1 then 1 else nil
				elseif kind2 == "Spear" then
					local flag2 = data.Name:find("Limited", 1, true) ~= nil
					local v = if flag then (if flag2 then 3 else 2) elseif flag2 then 2 else 1
					return
						v,
						if v == 1 then "Fine for one player" elseif flag2 then (flag and "Too much: " or "Big: ") .. "a limited spear is only special while few people have it" else "Big: this spear is something people save for"
				elseif kind2 == "PassGift" then
					return
						if flag then 3 else 1,
						flag and "Too much: you sell this pass, everybody would have it for ever" or "Fine for one player (it stays for ever)"
				end
				return 1, "Fine"
			end
		end
	end

	v3.LEVEL = {
		[0] = fromRGB(84, 76, 116),
		[1] = fromRGB(38, 128, 66),
		[2] = fromRGB(190, 122, 16),
		[3] = fromRGB(196, 38, 56),
	}

	function v3.strip(parent, size, zIndex)
		local backgroundColor = v3.LEVEL[0]
		layoutOrder += 1

		local frame = new("Frame", {
			Name = "Advice",
			BackgroundColor3 = backgroundColor,
			Size = size,
			LayoutOrder = layoutOrder,
			ZIndex = zIndex or 2,
		}, parent)

		new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)

		local textLabel = text(frame, "", 16, color2, {
			Position = UDim2.fromOffset(9, 0),
			Size = UDim2.new(0, 22, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = (zIndex or 2) + 1,
		})
		local textLabel7 = text(frame, "", 14, color2, {
			FontFace = font,
			Position = UDim2.fromOffset(36, 0),
			Size = UDim2.new(1, -46, 1, 0),
			TextWrapped = true,
			ZIndex = (zIndex or 2) + 1,
		})
		local fn3
		local textButton = button(frame, "", result5, UDim2.new(0, 118, 1, -8), function()
			if fn3 then fn3() end
		end)
		textButton.AnchorPoint, textButton.Position, textButton.ZIndex, textButton.TextSize = Vector2.new(1, 0.5), UDim2.new(1, -5, 0.5, 0), (zIndex or 2) + 2, 14
		return function(key, text2, text3, p)
			frame.BackgroundColor3 = v3.LEVEL[key]
			textLabel.Text = key == 0 and "💡" or key == 1 and "✅" or key == 2 and "⚠" or "🛑"
			textLabel7.Text = text2
			fn3 = p
			textButton.Visible = p ~= nil
			textButton.Text = text3 or ""
			textLabel7.Size = UDim2.new(1, if p then -166 else -46, 1, 0)
		end
	end

	do
		local frame9 = page("Home")
		list(frame9, 9)
		do
			local list5 = { 2, 3, 4, 5, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 14000 }
			local frame10 = card(frame9, UDim2.new(1, 0, 0, 200))
			new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = "rbxassetid://129999605379344",
				ScaleType = Enum.ScaleType.Fit,
				Position = UDim2.fromOffset(12, 8),
				Size = UDim2.fromOffset(74, 74),
			}, frame10)
			local textLabel7 = text(frame10, "x1", 40, color2, {
				Font = FredokaOne,
				Position = UDim2.fromOffset(94, 6),
				Size = UDim2.fromOffset(150, 44),
			})
			new("UIStroke", { Color = color, Thickness = 2.6, LineJoinMode = Enum.LineJoinMode.Round }, textLabel7)
			local textLabel8 = text(frame10, "luck is off", 14, result3, {
				FontFace = font,
				Position = UDim2.fromOffset(95, 50),
				Size = UDim2.fromOffset(170, 18),
			})

			local list6 = {
				{ 10, "10 s" },
				{ 30, "30 s" },
				{ 60, "1 min" },
				{ 300, "5 min" },
				{ 900, "15 min" },
				{ 1800, "30 min" },
				{ 3600, "1 h" },
			}
			local v4 = 1800
			do
				local function durText(p: number)
					if p < 60 then
						return p .. " s"
					elseif p < 3600 then
						return math.floor(p / 6 + 0.5) / 10 .. " min"
					end
					return math.floor(p / 360 + 0.5) / 10 .. " h"
				end
			end
			local currentLuck
			local lastTime = 0

			do
				local count2 = 0
				local function nowBoost()
					local state = readState()
					local now = workspace:GetServerTimeNow()
					local boosts = state and state.boosts
					local flag = type(boosts) == "table"
						and now < (tonumber(boosts.untilAt) or 0)
						and math.max(tonumber(boosts.Luck) or 1, tonumber(boosts.Money) or 1, tonumber(boosts.XP) or 1) > 1
					return
						flag and tonumber(boosts.Luck) or 1,
						if flag then boosts.untilAt - now else 0,
						if flag then boosts else nil
				end
				do
					local function base()
						local nowBoost2 = nowBoost()
						return if currentLuck and os.clock() - lastTime < 4 then currentLuck else nowBoost2
					end
				end
				local lastTime2 = 0

				local function setLuck(luck, p, value)
					luck = math.clamp(math.floor(luck + 0.5), 1, LiveEventConfig.Caps.Luck)
					local _, v = nowBoost()
					local v5 = if v > 20 and v4 > 60 and not p then v else v4
					local luckAdvice, v6, v7 = v3.luckAdvice(luck, v5)
					if luckAdvice == 3 and not value and os.clock() - lastTime2 > 300 then
						local luck2 = luck
						local v8
						if result8 and type(luck2) == "number" then
							v8 = result8.Abbreviate(luck2)
						else
							v8 = tostring(luck2)
						end

						local rounded = math.floor(v5 + 0.5)
						local text2 = "x" .. v8 .. " luck for "
							.. (if rounded < 60 then rounded .. " s" elseif rounded < 3600 then math.floor(rounded / 6 + 0.5) / 10 .. " min" else math.floor(rounded / 360 + 0.5) / 10 .. " h")
							.. "?"
						local text3

						if v7 then
							local luck3 = luck
							text3 = "x"
								.. (if result8 and type(luck3) == "number" then result8.Abbreviate(luck3) else tostring(luck3))
								.. " for "
								.. (if v7 < 60 then v7 .. " s" elseif v7 < 3600 then math.floor(v7 / 6 + 0.5) / 10 .. " min" else math.floor(v7 / 360 + 0.5) / 10 .. " h")
						else
							text3 = "a shorter time"
						end
						local text4 = v6 .. ". Tip: " .. text3 .. " is a hype without the damage."
						textLabel5.Text = text2
						textLabel6.Text = text4
						textButton4.Text = "Do it anyway"
						textButton4.BackgroundColor3 = textColor4
						v2 = function()
							lastTime2 = os.clock()
							setLuck(luck, p, true)
						end

						textButton3.Visible = true

						return
					end
					local now = os.clock()
					currentLuck = luck
					lastTime = now
					local luck2 = luck
					local text2 = "x"
						.. (if result8 and type(luck2) == "number" then result8.Abbreviate(luck2) else tostring(luck2))

					textLabel7.Text = text2
					textLabel7.TextColor3 = result4
					count2 += 1
					local thisCount = count2
					task.delay(0.45, function()
						if thisCount ~= count2 then return end
						local _, v, v8 = nowBoost()
						local seconds = if v > 20 and v4 > 60 and not p then v else v4
						local options = {
							luck = luck,
							money = v8 and v8.Money or 1,
							xp = v8 and v8.XP or 1,
							minutes = math.max(1, seconds / 60),
							seconds = seconds,
						}
						local currentLuck = luck
						local v9
						if result8 and type(currentLuck) == "number" then
							v9 = result8.Abbreviate(currentLuck)
						else
							v9 = tostring(currentLuck)
						end

						local rounded = math.floor(seconds + 0.5)
						send(
							"boosts",
							options,
							"x" .. v9 .. " Luck, "
								.. (if rounded < 60 then rounded .. " s" elseif rounded < 3600 then math.floor(rounded / 6 + 0.5) / 10 .. " min" else math.floor(rounded / 360 + 0.5) / 10 .. " h"),
							true
						)
					end)
				end
				local frame11 = new("Frame", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -12, 0, 12),
					Size = UDim2.new(1, -290, 0, 74),
				}, frame10)
				list(frame11, 8, true)
				button(frame11, "+1", textColor3, UDim2.new(0.27, -6, 1, 0), function()
					local setLuck2 = setLuck
					local nowBoost2 = nowBoost()
					setLuck2((if currentLuck and os.clock() - lastTime < 4 then currentLuck else nowBoost2) + 1)
				end).TextSize = 32
				local textButton5 = button(frame11, "DOUBLE", result5, UDim2.new(0.38, -6, 1, 0), function()
					local setLuck2 = setLuck
					local nowBoost2 = nowBoost()
					setLuck2(math.max(
						2,
						(if currentLuck and os.clock() - lastTime < 4 then currentLuck else nowBoost2) * 2
					))
				end)
				textButton5.TextSize = 27
				local textButton6 = button(frame11, "NEXT", textColor5, UDim2.new(0.35, -4, 1, 0), function()
					for _, luck in ipairs(list5) do
						local nowBoost2 = nowBoost()
						if luck > (if currentLuck and os.clock() - lastTime < 4 then currentLuck else nowBoost2) then
							setLuck(luck)
							return
						end
					end

					setLuck(LiveEventConfig.Caps.Luck)
				end)
				textButton6.TextSize = 25
				v3.setLuck = setLuck
				do
					local frame12 = new("Frame", {
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(12, 98),
						Size = UDim2.new(1, -24, 0, 26),
					}, frame10)
					list(frame12, 4, true)
					local textButtons2 = {}
					for _, item in ipairs(list5) do
						local textButton7 = new("TextButton", {
							Name = "Luck" .. item,
							Size = UDim2.new(1 / (#list5 + 1), -4, 1, 0),
							Text = "x" .. short(item),
							FontFace = font,
							TextSize = 13,
							TextColor3 = textColor,
							BackgroundColor3 = backgroundColor4,
							LayoutOrder = ord(),
						}, frame12)
						corner(textButton7, 8)
						textButton7.Activated:Connect(function() setLuck(item) end)
						textButtons2[item] = textButton7
					end
					do
						local textButton7 = new("TextButton", {
							Name = "LuckOff",
							Size = UDim2.new(1 / (#list5 + 1), -4, 1, 0),
							Text = "OFF",
							FontFace = font,
							TextSize = 13,
							TextColor3 = color2,
							BackgroundColor3 = textColor4,
							LayoutOrder = ord(),
						}, frame12)
						corner(textButton7, 8)
						textButton7.Activated:Connect(function()
							currentLuck = nil
							send("boosts", {
								luck = 1,
								money = 1,
								xp = 1,
								minutes = 1 / 60,
							}, "End boosts", true)
						end)
					end
					text(frame10, "FOR", 13, result3, {
						FontFace = font,
						Position = UDim2.fromOffset(14, 132),
						Size = UDim2.fromOffset(34, 26),
					})
					do
						local frame13 = new("Frame", {
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(50, 132),
							Size = UDim2.new(1, -62, 0, 26),
						}, frame10)
						list(frame13, 4, true)
						local textButtons3 = {}
						local textBox
						local function setDur(value: number)
							v4 = math.clamp(value, 5, LiveEventConfig.MaxBoostMinutes * 60)
							local luck, v = nowBoost()
							if luck > 1 and v > 3 then setLuck(luck, true) end
						end
						for _, texts in ipairs(list6) do
							local textButton7 = new("TextButton", {
								Name = "For" .. texts[1],
								Size = UDim2.new(0.105, -4, 1, 0),
								Text = texts[2],
								FontFace = font,
								TextSize = 13,
								TextColor3 = textColor,
								BackgroundColor3 = backgroundColor4,
								LayoutOrder = ord(),
							}, frame13)
							corner(textButton7, 8)
							textButton7.Activated:Connect(function()
								textBox.Text = ""
								local text2 = texts[1]
								v4 = math.clamp(text2, 5, LiveEventConfig.MaxBoostMinutes * 60)
								local luck, v = nowBoost()
								if luck > 1 and v > 3 then setLuck(luck, true) end
							end)
							textButtons3[texts[1]] = textButton7
						end
						textBox = new("TextBox", {
							Size = UDim2.new(0.265, -2, 1, 0),
							Text = "",
							PlaceholderText = "or type: 20s, 3m",
							PlaceholderColor3 = result3,
							FontFace = font,
							TextSize = 13,
							TextColor3 = color2,
							BackgroundColor3 = backgroundColor4,
							ClearTextOnFocus = true,
							LayoutOrder = ord(),
						}, frame13)
						corner(textBox, 8)
						textBox.FocusLost:Connect(function()
							local match, match2 = textBox.Text:lower():match("^%s*(%d*%.?%d+)%s*(%a*)")
							match = tonumber(match)
							if match then
								local value = match
									* (match2:sub(1, 1) == "s" and 1 or match2:sub(1, 1) == "h" and 3600 or 60)
								v4 = math.clamp(value, 5, LiveEventConfig.MaxBoostMinutes * 60)
								local luck, v = nowBoost()
								if luck > 1 and v > 3 then setLuck(luck, true) end
							end
						end)
						local strip = v3.strip(frame10, UDim2.new(1, -24, 0, 30))
						frame10.Advice.Position = UDim2.new(0, 12, 0, 163)
						table.insert(list4, function()
							local v, seconds = nowBoost()
							for k, textButton in pairs(textButtons3) do
								textButton.BackgroundColor3 = if k == v4 then backgroundColor5 else backgroundColor4
							end
							local luck = currentLuck or v
							local luckAdvice, v5, v6 = v3.luckAdvice(
								if luck > 1 then luck else 2,
								if v > 1 and v4 > 60 and not currentLuck then seconds else v4
							)
							if luck <= 1 then
								luckAdvice = 0
								v5 = "10 s = one throw. Short and crazy (x14K for 10 s) is a hype, long and crazy ruins the hunt."
								v6 = nil
							end
							local text2

							if v6 then
								local v7 = v6
								text2 = "MAKE IT "
									.. (if v7 < 60 then v7 .. " s" elseif v7 < 3600 then math.floor(v7 / 6 + 0.5) / 10 .. " min" else math.floor(v7 / 360 + 0.5) / 10 .. " h")
							else
								text2 = nil
							end
							strip(luckAdvice, v5, text2, if v6 then function()
								textBox.Text = ""
								v4 = v6
								setLuck(luck, true)
							end else nil)
							if currentLuck and (v == currentLuck or os.clock() - lastTime > 6) then
								currentLuck = nil
							end
							if not currentLuck then
								local text3 = "x"
									.. (if result8 and type(v) == "number" then result8.Abbreviate(v) else tostring(v))

								textLabel7.Text = text3
								textLabel7.TextColor3 = if v > 1 then textColor3 else result3
							end
							local state = readState()
							local boosts = state and state.boosts
							local timeLeft = type(boosts) == "table"
								and (tonumber(boosts.fromAt) or 0) - workspace:GetServerTimeNow()
								or 0
							if timeLeft > 0 and timeLeft < 30 and (tonumber(boosts.Luck) or 1) > 1 then
								textLabel8.Text = ("starts in %d"):format(math.ceil(timeLeft))
							elseif v > 1 then
								textLabel8.Text = mmss(seconds) .. " left"
							else
								textLabel8.Text = "luck is off"
							end
							local v7 = currentLuck or v
							textButton5.Text = "DOUBLE"
							local luck2 = LiveEventConfig.Caps.Luck
							for _, item in ipairs(list5) do
								if item > v7 then
									luck2 = item
									break
								end
							end

							textButton6.Text = v7 >= LiveEventConfig.Caps.Luck and "MAX"
								or "NEXT: x"
									.. (if result8 and type(luck2) == "number" then result8.Abbreviate(luck2) else tostring(luck2))
							for k, textButton in pairs(textButtons2) do
								textButton.BackgroundColor3 = if k == v7 then textColor3 else backgroundColor4
							end
						end)
					end
				end
			end
		end

		text(frame9, "GIFT EVERYONE  •  they see it full screen", 13, result3, {
			FontFace = font,
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 15),
		})
		do
			local frame10 = box(frame9, 92)
			list(frame10, 9, true)
			local icons = HudAssets.Icons
			local ShopFxAssets = require(ReplicatedStorage.Shared:WaitForChild("ShopFxAssets"))
			local list5 = {
				{ "void", "Void Spear", "rbxassetid://117669271733962", fromRGB(120, 62, 210) },
				{ "spins", "Lucky Spins", ShopFxAssets.PassTicket, fromRGB(66, 160, 60) },
				{
					flag and "essence" or "money",
					flag and "Essence" or "Money",
					flag and "essence" or icons.Cash,
					if flag then fromRGB(96, 80, 200) else fromRGB(48, 140, 70),
				},
				{ "riftegg", "Rift Egg", icons.Paw, fromRGB(196, 62, 160) },
				{ nil, "Animal", icons.IndexBook, fromRGB(214, 130, 40), "Creatures" },
				{ nil, "More…", icons.Gift, backgroundColor4, "All" },
			}
			for _, images in ipairs(list5) do
				local textButton5 = button(frame10, "", images[4], UDim2.new(1 / #list5, -8, 1, 0), function()
					if images[1] then
						v3.gift(images[1], "global")
					else
						v3.scope("global")
						v3.open(if flag then 2 else 1, images[5])
					end
				end)
				textButton5.Name = "Gift_" .. images[2]
				if images[3] == "essence" then
					pcall(function()
						require(ReplicatedStorage.Shared:WaitForChild("EssenceUI", 2)).Icon(textButton5, {
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.new(0.5, 0, 0, 7),
							Size = UDim2.fromOffset(52, 52),
							ZIndex = 3,
						})
					end)
				elseif images[1] == "void" then
					new("ImageLabel", {
						BackgroundTransparency = 1,
						Image = ShopFxAssets.Glow,
						ImageColor3 = fromRGB(214, 170, 255),
						ImageTransparency = 0.15,
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0, 34),
						Size = UDim2.fromOffset(104, 84),
						ZIndex = 2,
					}, textButton5)
					for _, vector in ipairs({
						Vector2.new(-1.5, 0),
						Vector2.new(1.5, 0),
						Vector2.new(0, -1.5),
						Vector2.new(0, 1.5),
					}) do
						new("ImageLabel", {
							BackgroundTransparency = 1,
							Image = images[3],
							ImageColor3 = fromRGB(255, 255, 255),
							ImageTransparency = 0.2,
							ScaleType = Enum.ScaleType.Fit,
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.new(0.5, vector.X, 0, 5 + vector.Y),
							Size = UDim2.fromOffset(62, 58),
							ZIndex = 3,
						}, textButton5)
					end
					new("ImageLabel", {
						BackgroundTransparency = 1,
						Image = images[3],
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, 5),
						Size = UDim2.fromOffset(62, 58),
						ZIndex = 4,
					}, textButton5)
				else
					new("ImageLabel", {
						BackgroundTransparency = 1,
						Image = images[3],
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, 7),
						Size = UDim2.fromOffset(52, 52),
						ZIndex = 3,
					}, textButton5)
				end
				local textLabel7 = text(textButton5, images[2], 16, color2, {
					Font = FredokaOne,
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, -6),
					Size = UDim2.new(1, 0, 0, 20),
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 3,
				})
				new("UIStroke", { Color = color, Thickness = 1.8 }, textLabel7)
			end
		end
		text(frame9, "EVENTS  •  start or switch, they end by themselves", 13, result3, {
			FontFace = font,
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 15),
		})
		do
			local frame10 = box(frame9, 46)
			list(frame10, 7, true)
			local guiObject
			local function skyEvent(phase)
				local state = readState()
				local now = workspace:GetServerTimeNow()
				local v = state
					and state.startAt
					and state.endAt
					and not (state.stoppedAt and state.stoppedAt >= state.startAt)
					and now < state.endAt
					and now >= state.startAt
				local name = CelestialAwakening.Phases[phase].Name
				if v then
					send("phase", { index = phase }, name, true)
				else
					send("start", {
						preset = "CelestialAwakening",
						minutes = math.clamp(tonumber(guiObject.Text) or 15, 1, LiveEventConfig.MaxEventMinutes),
						delayMinutes = 0,
						phase = phase,
					}, name, false)
				end
			end
			v3.skyEvent = skyEvent
			local list5 = {}
			for i, text2 in ipairs({ "Night", "Black Hole", "Storm", "Divine" }) do
				list5[i] = button(frame10, text2, ({
					fromRGB(28, 150, 130),
					fromRGB(214, 116, 30),
					fromRGB(120, 66, 220),
					fromRGB(214, 160, 30),
				})[i], UDim2.new(0.135, -6, 1, 0), function() skyEvent(i) end)
			end
			button(frame10, "Egg", result5, UDim2.new(0.1, -6, 1, 0), dropEgg)
			button(frame10, "Blizzard", backgroundColor5, UDim2.new(0.135, -6, 1, 0), startSnow)
			guiObject = field(frame10, "15", "15", UDim2.new(0.105, -6, 1, 0), "min")
			button(frame10, "STOP", textColor4, UDim2.new(0.12, -6, 1, 0), function()
				textLabel5.Text = "Stop the event?"
				textLabel6.Text = "Ends the event, its phases and all boosts in ALL servers right now. Everyone returns to the normal world."
				textButton4.Text = "Stop event"
				textButton4.BackgroundColor3 = textColor4
				v2 = function() send("stop", {}, "Stop event", true) end

				textButton3.Visible = true
			end)

			local frame11 = box(frame9, 60)
			list(frame11, 9, true)
			local function mini(p, p2, callback, p3)
				local frame = card(frame11, UDim2.new(0.25, -7, 1, 0))
				text(frame, p .. " " .. p2, 13, result3, {
					FontFace = font,
					Position = UDim2.fromOffset(11, 7),
					Size = UDim2.new(1, -16, 0, 17),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				local textLabel = text(frame, "--", 18, color2, {
					FontFace = font,
					Position = UDim2.fromOffset(11, 28),
					Size = UDim2.new(1, -16, 0, 22),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				table.insert(list4, function(a, b)
					local text2, textColor = callback(a, b)
					textLabel.Text = text2
					textLabel.TextColor3 = textColor
				end)
				new(
					"TextButton",
					{ Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 },
					frame
				).Activated:Connect(function() fn(p3) end)
			end
			mini("✨", "SKY EVENT", function(data, p)
				local v, v4 = awakeState(data, p)
				local phaseAt = if data then LiveEventConfig.PhaseAt(data, p) else nil
				for i, item in ipairs(list5) do
					item.Rim.Color = if i == phaseAt then color2 else color
					item.Rim.Thickness = if i == phaseAt then 3.5 else 2
				end
				return v, v4
			end, "Awakening")
			mini("🥚", "GIANT EGG", eggState, "Giant Egg")
			mini("❄", "BLIZZARD", snowState, "Blizzard")
			mini("☄", "RAID", raidState, "Raid")
		end
		do
			local frame10 = box(frame9, 44)
			list(frame10, 8, true)
			local textBox = field(
				frame10,
				"Say something to everyone…  (long ones stay longer)",
				"",
				UDim2.new(1, -128, 1, 0)
			)
			local function say()
				if textBox.Text:gsub("%s", "") == "" then
					textLabel3.Text = "Type a message first"
					textLabel3.TextColor3 = result4 or result3

					return
				end
				send("announce", { text = textBox.Text }, "Announcement", true)
				textBox.Text = ""
			end
			textBox.FocusLost:Connect(function(enterPressed)
				if enterPressed then say() end
			end)
			button(frame10, "Send", textColor5, UDim2.new(0, 120, 1, 0), say).TextSize = 19
		end
	end

	do
		local frame9 = page("Realm II")
		list(frame9, 10)
		do
			local realmLaunchAdmin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RealmLaunchAdmin", 20)
			local frame10 = card(frame9, UDim2.new(1, 0, 0, 88))
			local textLabel7 = text(frame10, "...", 30, color2, {
				Font = FredokaOne,
				Position = UDim2.fromOffset(16, 10),
				Size = UDim2.new(1, -32, 0, 34),
			})
			local textLabel8 = text(frame10, "", 16, result3, {
				Position = UDim2.fromOffset(16, 50),
				Size = UDim2.new(1, -32, 0, 24),
			})
			local frame11 = box(frame9, 78)
			list(frame11, 10, true)
			local function tile(text2)
				local frame = card(frame11, UDim2.new(1 / 3, -7, 1, 0))
				text(frame, text2, 14, result3, {
					FontFace = font,
					Position = UDim2.fromOffset(14, 9),
					Size = UDim2.new(1, -24, 0, 18),
				})
				return text(frame, "--", 23, color2, {
					FontFace = font,
					Position = UDim2.fromOffset(14, 34),
					Size = UDim2.new(1, -24, 0, 28),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			end
			local guiObject = tile("SERVERS READY")
			local guiObject2 = tile("STILL ON THE OLD VERSION")
			local guiObject3 = tile("REALM II PLACE")
			local frame12 = box(frame9, 50)
			list(frame12, 10, true)
			local guiObject4, guiObject5
			local s, list5
			local ping
			local function ask(a, b)
				if not realmLaunchAdmin then
					return { ok = false, reason = "This server has no launch system" }
				end
				local success, result = pcall(function() return realmLaunchAdmin:InvokeServer(a, b) end)
				if not success or type(result) ~= "table" then
					result = { ok = false, reason = "No answer from the server" }
				end
				if result.s then s = result.s end
				return result
			end
			do
				local function counts()
					local count = 0
					local count2 = 0
					local count3 = 0
					local count4 = 0
					local sum = 0
					for _, v in ipairs(list5 and list5.new or {}) do
						if v.realm == 1 then
							count += 1
							sum += tonumber(v.players) or 0
							if v.open then count2 += 1 end
							if ping and v.ping == ping then
								count3 += 1
								if v.via == "message" or v.via == "own" then count4 += 1 end
							end
						end
					end
					return count, count2, count3, count4, sum
				end
				local function draw()
					if not s then return end
					local count, count2, _, _, sum = counts()
					local seconds = (s.countdown or 0) - (s.now or 0)
					local _state = s.state
					if s.paused then
						textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "PAUSED", result4, "Nobody new can enter. Players inside keep playing."
					elseif s.released then
						textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "REALM II IS OPEN", textColor3, ("Open in %d of %d servers"):format(count2, count)
					elseif seconds > 0 then
						textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "LOCKED", color2, "Countdown ends in " .. mmss(seconds) .. ". Only your button opens it."
					else
						textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "WAITING FOR YOU", result5, "The countdown is at zero. Press LAUNCH when you are ready."
					end
					if s.err then textLabel8.Text = "Global save: " .. s.err end
					local text2 = if list5 then ("%d   (%d players)"):format(count, sum) else "counting..."
					local textColor = if count > 0 then textColor3 else result3
					guiObject.Text = text2
					guiObject.TextColor3 = textColor
					local text3
					if list5 then
						text3 = if list5.old > 0 then ("%d   RESTART THEM"):format(list5.old) else "0"
					else
						text3 = "--"
					end
					local textColor6 = if list5 and list5.old > 0 then textColor4 else textColor3
					guiObject2.Text = text3
					guiObject2.TextColor3 = textColor6
					local text4 = (s.place or 0) > 0 and "CONNECTED" or "NOT SET YET"
					local textColor7 = if (s.place or 0) > 0 then textColor3 else textColor4
					guiObject3.Text = text4
					guiObject3.TextColor3 = textColor7
					local label = guiObject4:FindFirstChild("Label")
					if label then
						label.Text = s.released and "REALM II IS LAUNCHED" or "LAUNCH REALM II, GLOBAL"
					end
					guiObject4.BackgroundColor3 = if s.released then backgroundColor4 else fromRGB(150, 60, 255)
					guiObject5.Text = s.paused and "OPEN IT AGAIN" or "PAUSE REALM II"
					if s.studio then
						textLabel8.Text ..= "  [Studio: " .. tostring(s.store) .. "]"
					end
				end
				button(frame12, "CHECK SERVERS", backgroundColor5, UDim2.new(1 / 3, -7, 1, 0), function()
					textLabel3.Text = "Asking every server..."
					textLabel3.TextColor3 = result4 or result3

					local result = ask("check")
					if not result.ok then
						textLabel3.Text = "✗ " .. tostring(result.reason)
						textLabel3.TextColor3 = textColor4 or result3

						return
					end
					ping = result.ping
					local startTime = os.clock()
					while os.clock() - startTime < 45 and ping == result.ping do
						local result12 = ask("servers")
						if result12.ok then list5 = result12.list end
						draw()
						local count, _, count2, count3 = counts()
						local text2 = ("%d of %d servers answered (%d at once by message)"):format(
							count2,
							count,
							count3
						)
							.. (if list5 and list5.old > 0 then ("   %d old servers cannot answer"):format(list5.old) else "")
						local textColor = if count > 0 and count2 == count then textColor3 else result4
						textLabel3.Text = text2
						textLabel3.TextColor3 = textColor or result3

						if count > 0 and count2 == count and os.clock() - startTime > 4 then
							return
						end
						task.wait(1.6)
					end
				end)
				button(frame12, "TRY THE TRIP (ONLY ME)", backgroundColor4, UDim2.new(1 / 3, -7, 1, 0), function()
					textLabel5.Text = "Go to Realm II now?"
					textLabel6.Text = "Only you travel. It is the real trip, so you can check it before anybody else can enter."
					textButton4.Text = "Take me there"
					textButton4.BackgroundColor3 = backgroundColor5
					v2 = function()
						textLabel3.Text = "Travelling..."
						textLabel3.TextColor3 = result4 or result3

						local result = ask("trip")
						if not result.ok then
							textLabel3.Text = "✗ " .. tostring(result.reason)
							textLabel3.TextColor3 = textColor4 or result3
						end
					end

					textButton3.Visible = true
				end)
				guiObject5 = button(frame12, "PAUSE REALM II", result4, UDim2.new(1 / 3, -6, 1, 0), function()
					local on = not (s and s.paused)
					local text2 = on and "Pause Realm II?" or "Open Realm II again?"
					local text3 = on and "Nobody new can enter. Players who are inside keep playing."
						or "Players with all 16 worlds can enter again."
					local text4 = on and "Pause it" or "Open it"
					local backgroundColor = if on then result4 else textColor3
					textLabel5.Text = text2
					textLabel6.Text = text3
					textButton4.Text = text4
					textButton4.BackgroundColor3 = backgroundColor
					v2 = function()
						local result = ask("pause", { on = on })
						local text5
						if result.ok then
							text5 = on and "✓ Paused in all servers" or "✓ Open again in all servers"
						else
							text5 = "✗ " .. tostring(result.reason)
						end
						local textColor = if result.ok then textColor3 else textColor4
						textLabel3.Text = text5
						textLabel3.TextColor3 = textColor or result3

						draw()
					end

					textButton3.Visible = true
				end, true)
				do
					local frame13 = box(frame9, 50)
					list(frame13, 10, true)
					local function mine(what, text2)
						return function()
							local result = ask("preview", { what = what })
							if not result.ok then
								textLabel3.Text = "✗ " .. tostring(result.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end

							textLabel3.Text = text2
							textLabel3.TextColor3 = textColor3 or result3

							task.wait(0.35)
							frame.Visible = false
						end
					end
					button(
						frame13,
						"TEASER (ONLY ME)",
						backgroundColor4,
						UDim2.new(1 / 3, -7, 1, 0),
						mine("teaser", "Only you see this")
					)
					button(
						frame13,
						"WATCH THE LAUNCH (ONLY ME)",
						backgroundColor4,
						UDim2.new(1 / 3, -7, 1, 0),
						mine("show", "Only you see this. Nothing opens")
					)
					button(frame13, "TEASER FOR EVERYONE", fromRGB(150, 60, 255), UDim2.new(1 / 3, -6, 1, 0), function()
						local backgroundColor = fromRGB(150, 60, 255)
						textLabel5.Text = "Play the teaser for everyone?"
						textLabel6.Text = "Every server shows the short scene at the gate (6 seconds) at the same time. Nothing opens."
						textButton4.Text = "Play the teaser"
						textButton4.BackgroundColor3 = backgroundColor
						v2 = function()
							textLabel3.Text = "Sending the teaser to every server..."
							textLabel3.TextColor3 = result4 or result3

							local result = ask("teaser")
							local text2 = result.ok and "✓ The teaser plays in every server in a few seconds"
								or "✗ " .. tostring(result.reason)
							local textColor = if result.ok then textColor3 else textColor4
							textLabel3.Text = text2
							textLabel3.TextColor3 = textColor or result3

							if result.ok then
								task.wait(1.2)
								frame.Visible = false
							end
						end

						textButton3.Visible = true
					end)
				end
				guiObject4 = button(
					frame9,
					"LAUNCH REALM II, GLOBAL",
					fromRGB(150, 60, 255),
					UDim2.new(1, 0, 0, 82),
					function()
						if s and s.released then
							textLabel3.Text = "Realm II is already open"
							textLabel3.TextColor3 = textColor3 or result3

							return
						end

						textLabel3.Text = "Checking everything..."
						textLabel3.TextColor3 = result4 or result3

						local result = ask("arm")
						if not result.ok then
							textLabel3.Text = "✗ " .. tostring(result.reason)
							textLabel3.TextColor3 = textColor4 or result3

							return
						end
						local result12 = ask("servers")
						if result12.ok then list5 = result12.list end
						local count, _, _, _, sum = counts()
						local text2 = ("%d servers, %d players. It starts everywhere at the same second and cannot be undone."):format(
							count,
							sum
						)
							.. (if list5 and list5.old > 0 then (" %d servers still run the old version and will miss it!"):format(list5.old) else "")
						local backgroundColor = fromRGB(150, 60, 255)
						textLabel5.Text = "Open Realm II for everyone?"
						textLabel6.Text = text2
						textButton4.Text = "OPEN REALM II"
						textButton4.BackgroundColor3 = backgroundColor
						v2 = function()
							textLabel3.Text = "Launching..."
							textLabel3.TextColor3 = result4 or result3

							local result13 = ask("launch", { token = result.token })
							draw()
							if not result13.ok then
								textLabel3.Text = "✗ " .. tostring(result13.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end

							textLabel3.Text = "✓ LAUNCHED. It starts in a few seconds!"
							textLabel3.TextColor3 = textColor3 or result3

							task.spawn(function()
								task.wait(2.2)
								frame.Visible = false
								for _ = 1, 24 do
									local result = ask("servers")
									if result.ok then
										list5 = result.list
										draw()
										local count, count2 = counts()
										local text3 = ("✓ Open in %d of %d servers"):format(count2, count)
										local textColor = if count2 == count then textColor3 else result4
										textLabel3.Text = text3
										textLabel3.TextColor3 = textColor or result3

										if count2 == count and count > 0 then
											break
										end
									end
									task.wait(2)
								end
							end)
						end

						textButton3.Visible = true

						textButton4.Interactable, textButton4.BackgroundTransparency = false, 0.6
						task.delay(
							2,
							function()
								textButton4.Interactable, textButton4.BackgroundTransparency = true, 0
							end
						)
					end
				)
				do
					local uiGradient = guiObject4:FindFirstChildOfClass("UIGradient")
					if uiGradient then uiGradient:Destroy() end
				end
				guiObject4.Text = ""
				do
					local frame13 = new("Frame", {
						Name = "Face",
						BackgroundColor3 = color2,
						BorderSizePixel = 0,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 1,
					}, guiObject4)
					corner(frame13, 11)
					new("UIGradient", {
						Name = "Hot",
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, fromRGB(124, 40, 236)),
							ColorSequenceKeypoint.new(0.55, fromRGB(206, 60, 236)),
							ColorSequenceKeypoint.new(1, fromRGB(255, 150, 60)),
						}),
					}, frame13)
				end

				do
					local textLabel9 = new("TextLabel", {
						Name = "Label",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Text = "LAUNCH REALM II, GLOBAL",
						Font = FredokaOne,
						TextSize = 32,
						TextColor3 = color2,
						ZIndex = 2,
					}, guiObject4)
					new("UIStroke", { Color = fromRGB(24, 12, 40), Thickness = 3 }, textLabel9)
				end
				do
					local textButton5 = button(
						frame9,
						"TEST GAME: LOCK IT AGAIN",
						result4,
						UDim2.new(1, 0, 0, 40),
						function()
							local result = ask("relock")
							draw()
							local text2 = result.ok and "✓ Locked again. You can test the launch once more"
								or "✗ " .. tostring(result.reason)
							local textColor = if result.ok then textColor3 else textColor4
							textLabel3.Text = text2
							textLabel3.TextColor3 = textColor or result3
						end,
						true
					)
					textButton5.Visible = false
					text(
						frame9,
						"Players stay where they are. Only players with all 16 worlds can walk in.",
						15,
						result3,
						{
							LayoutOrder = ord(),
							Size = UDim2.new(1, 0, 0, 20),
							TextXAlignment = Enum.TextXAlignment.Center,
						}
					)
					local count2 = 0
					functions["Realm II"] = function()
						count2 += 1
						local thisCount = count2
						local count = 0
						while thisCount == count2 and frame.Visible and currentKind == "Realm II" do
							if count % 4 == 0 then
								local result = ask("servers")
								if result.ok then list5 = result.list end
							else
								ask("status")
							end
							count += 1
							draw()
							textButton5.Visible = s ~= nil and s.test == true and s.released == true
							task.wait(1)
						end
					end
				end
			end
		end
	end
	do
		local frame9 = page("Events")
		new("UIGridLayout", {
			CellPadding = UDim2.fromOffset(11, 11),
			CellSize = UDim2.new(1 / 3, -8, 0, 126),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, frame9)
		local function eventCard(text2, text3, p, p2, callback, onActivated, value: string?)
			local frame = card(frame9, UDim2.fromOffset(100, 100))
			text(frame, text2, 30, color2, {
				Position = UDim2.fromOffset(12, 10),
				Size = UDim2.fromOffset(36, 36),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			text(frame, text3, 18, color2, {
				FontFace = font,
				Position = UDim2.fromOffset(56, 9),
				Size = UDim2.new(1, -62, 0, 21),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local textLabel = text(frame, "", 15, result3, {
				FontFace = font,
				Position = UDim2.fromOffset(56, 31),
				Size = UDim2.new(1, -62, 0, 18),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local textLabel7 = text(frame, "", 13, result3, {
				Position = UDim2.fromOffset(14, 53),
				Size = UDim2.new(1, -24, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			if callback then
				table.insert(list4, function(a, b)
					local text4, textColor, text5 = callback(a, b)
					textLabel.Text = text4
					textLabel.TextColor3 = textColor
					textLabel7.Text = text5
				end)
			end
			local frame10 = new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 11, 1, -49),
				Size = UDim2.new(1, -22, 0, 38),
			}, frame)
			if onActivated then
				button(frame10, value or "START", p2, UDim2.new(0.64, -5, 1, 0), onActivated).TextSize = 17
				local textButton = button(
					frame10,
					"More",
					backgroundColor4,
					UDim2.new(0.36, -3, 1, 0),
					function() fn(p) end
				)
				textButton.AnchorPoint, textButton.Position, textButton.TextSize = Vector2.new(1, 0), UDim2.fromScale(1, 0), 15
			else
				button(frame10, "OPEN", p2, UDim2.fromScale(1, 1), function() fn(p) end).TextSize = 17
			end
		end
		eventCard("🥚", "Giant Egg", "Giant Egg", result5, eggState, dropEgg, "DROP NOW")
		eventCard("❄", "Blizzard", "Blizzard", backgroundColor5, snowState, startSnow, "START")
		eventCard("☄", "Celestial Raid", "Raid", color3, raidState, openRaidControl, "CONTROL")
		eventCard("✨", "Awakening", "Awakening", textColor5, awakeState)
		eventCard(
			"🐣",
			"Egg Hunt",
			"Egg Hunt",
			textColor3,
			function() return "World Egg Hunt", result3, "Hide eggs in the worlds" end
		)
		eventCard("🕺", "Disco", "Disco", fromRGB(236, 72, 170), function(a, b)
			local success, result, _, seconds = pcall(LiveEventConfig.DiscoAt, a, b)
			if success and result then
				return "PARTY ON  " .. mmss(seconds), textColor3, "Giant Stille, everyone dances"
			end
			return "OFF", color2, "Giant Stille, everyone dances"
		end)
		eventCard(
			"💃",
			"Dance",
			"Dance",
			fromRGB(240, 120, 50),
			function() return "Any emote", result3, "Make one player or all dance" end
		)
	end

	do
		local frame9 = page("Giant Egg")
		list(frame9, 11)
		liveCard(frame9, UDim2.new(1, 0, 0, 84), "🥚", "GIANT EGG  •  this server", eggState)
		local frame10 = box(frame9, 58)
		list(frame10, 10, true)
		button(frame10, "DROP ONE NOW", result5, UDim2.new(0.5, -5, 1, 0), dropEgg).TextSize = 21
		button(
			frame10,
			"Every 20 min: ON",
			textColor3,
			UDim2.new(0.25, -8, 1, 0),
			function() send("egg", { op = "enable" }, "Giant egg on", true) end
		).TextSize = 15
		button(frame10, "Turn OFF", textColor4, UDim2.new(0.25, -7, 1, 0), function()
			textLabel5.Text = "Turn the giant egg off?"
			textLabel6.Text = "None comes by itself any more, in ALL servers. One that is already there is still broken and paid. Drop one now still works."
			textButton4.Text = "Turn off"
			textButton4.BackgroundColor3 = textColor4
			v2 = function() send("egg", { op = "disable" }, "Giant egg off", true) end

			textButton3.Visible = true
		end, true).TextSize = 15

		local frame11 = card(frame9, UDim2.new(1, 0, 0, 196))
		pad(frame11, 16, 16, 12, 12)
		list(frame11, 7)
		local textColor6 = result3
		layoutOrder += 1

		text(frame11, "WHAT PLAYERS GET  •  one animal from their own best biome", 14, textColor6, {
			FontFace = font,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 18),
		})
		for _, v4 in ipairs(result10 and result10.Drops or {}) do
			local frame12 = box(frame11, 27)
			local frame13 = new("Frame", { BackgroundColor3 = color2, Size = UDim2.fromOffset(74, 25) }, frame12)
			new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame13)
			new(
				"UIStroke",
				{ Color = color or color, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
				frame13
			)

			new("UIGradient", { Color = result10.Colors(v4), Rotation = if v4.top then 0 else 90 }, frame13)
			local textLabel7 = text(frame13, result10.Percent(v4), 16, color2, {
				FontFace = font,
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			new("UIStroke", { Color = color, Thickness = 2 }, textLabel7)
			text(
				frame12,
				v4.what .. (if v4.rolls then ("  (best of %d of his own hatches)"):format(v4.rolls) else ""),
				16,
				textColor,
				{ Position = UDim2.fromOffset(88, 0), Size = UDim2.new(1, -90, 1, 0) }
			)
		end
		local text2 = (
			"A top animal is sure at the latest on every %dth egg. No " .. (flag and "Essence" or "money")
			.. ", no Power, no Luck."
		):format(
			result10 and result10.GoldEvery or 10
		)
		local textColor7 = result3
		layoutOrder += 1

		text(frame11, text2, 14, textColor7, { LayoutOrder = layoutOrder, Size = UDim2.new(1, 0, 0, 18) })
	end
end
do
	local list5 = {}

	local frame9 = page("Announce", "📢")
	list(frame9, 10)
	do
		local backgroundColor6 = fromRGB(6, 4, 8)
		local udim = UDim2.new(1, 0, 0, 64)
		layoutOrder += 1

		local frame10 = new(
			"Frame",
			{ BackgroundColor3 = backgroundColor6, Size = udim, LayoutOrder = layoutOrder },
			frame9
		)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame10)

		text(frame10, "PREVIEW", 10, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(10, 4),
			Size = UDim2.fromOffset(80, 12),
		})
		do
			local imageLabel = new("ImageLabel", {
				BackgroundColor3 = fromRGB(34, 10, 16),
				Position = UDim2.fromOffset(14, 16),
				Size = UDim2.fromOffset(40, 40),
			}, frame10)
			new("UICorner", { CornerRadius = UDim.new(0, 20) }, imageLabel)
			new(
				"UIStroke",
				{ Color = color3 or color, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
				imageLabel
			)

			task.spawn(function()
				local success, result = pcall(function()
					return Players:GetUserThumbnailAsync(
						LocalPlayer.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size100x100
					)
				end)
				if success then imageLabel.Image = result end
			end)
		end

		do
			local textLabel7 = text(frame10, "[OWNER] Stille:", 20, color2, {
				Font = FredokaOne,
				Position = UDim2.fromOffset(64, 16),
				Size = UDim2.fromOffset(132, 40),
			})
			new("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, fromRGB(150, 12, 34)),
					ColorSequenceKeypoint.new(0.5, fromRGB(232, 36, 52)),
					ColorSequenceKeypoint.new(1, fromRGB(255, 196, 82)),
				}),
			}, textLabel7)
			new("UIStroke", { Color = fromRGB(0, 0, 0), Thickness = 1.4, Transparency = 0.2 }, textLabel7)
		end
		local textLabel7 = text(frame10, "Your message appears here", 18, color2, {
			Font = FredokaOne, Position = UDim2.fromOffset(200, 12), Size = UDim2.new(1, -212, 0, 46), TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		new("UIStroke", { Color = fromRGB(0, 0, 0), Thickness = 1.4, Transparency = 0.2 }, textLabel7)
		do
			local udim_2 = UDim2.new(1, 0, 0, 76)
			layoutOrder += 1

			local frame11 = new(
				"Frame",
				{ BackgroundTransparency = 1, Size = udim_2, LayoutOrder = layoutOrder },
				frame9
			)
			local textBox = new("TextBox", {
				Size = UDim2.fromScale(1, 1), PlaceholderText = "Type your announcement…", Text = "", FontFace = font2, TextSize = 16,
				TextColor3 = textColor, PlaceholderColor3 = result3, BackgroundColor3 = backgroundColor4, ClearTextOnFocus = false, TextWrapped = true,
				MultiLine = false,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			}, frame11)

			new("UICorner", { CornerRadius = UDim.new(0, 10) }, textBox)

			pad(textBox, 12, 12, 10, 10)
			local textLabel8 = text(frame11, "0 / " .. tostring(LiveEventConfig.AnnounceMaxLen), 12, result3, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -10, 1, -4),
				Size = UDim2.fromOffset(80, 14),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			textBox:GetPropertyChangedSignal("Text"):Connect(function()
				if #textBox.Text > LiveEventConfig.AnnounceMaxLen then
					textBox.Text = textBox.Text:sub(1, LiveEventConfig.AnnounceMaxLen)
				end
				textLabel8.Text = ("%d / %d"):format(#textBox.Text, LiveEventConfig.AnnounceMaxLen)
				textLabel7.Text = textBox.Text == "" and "Your message appears here" or textBox.Text
			end)
			local frame12 = box(frame9, 42)
			list(frame12, 8, true)
			button(frame12, "Send to every server", textColor5, UDim2.new(1, -128, 1, 0), function()
				if textBox.Text:gsub("%s", "") == "" then
					textLabel3.Text = "Type a message first"
					textLabel3.TextColor3 = result4 or result3

					return
				end
				send("announce", { text = textBox.Text }, "Announcement", true)
				textBox.Text = ""
			end)
			button(frame12, "Clear", backgroundColor4, UDim2.new(0, 120, 1, 0), function()
				textBox.Text = ""
			end)
		end
	end

	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame9, "RECENT  •  filtered by Roblox, shown in every server within a few seconds", 12, textColor6, {
			FontFace = font,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
	end
	for i = 1, 3 do
		local frame10 = card(frame9, UDim2.new(1, 0, 0, 26))
		list5[i] = text(frame10, "—", 13, result3, {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
	table.insert(list4, function(p, p2)
		local announces = p
			and (if type(p.announces) == "table" then p.announces elseif p.announce then { p.announce } else nil)
			or {}
		for i = 1, 3 do
			local announce = announces[#announces - i + 1]
			list5[i].Text = if type(announce) == "table"
				then ("%s ago  •  %s"):format(mmss(p2 - (announce.at or p2)), tostring(announce.text))
				else "—"
			list5[i].TextColor3 = if type(announce) == "table" then textColor else result3
		end
	end)
end

do
	local frame9 = page("Awakening", "✨")
	local frame10 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.44, -6, 1, 0) }, frame9)
	list(frame10, 10)
	local frame11 = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.56, -6, 1, 0),
	}, frame9)
	list(frame11, 6)
	statusCard(frame10, UDim2.new(1, 0, 0, 128))
	do
		local frame12 = box(frame10, 36)
		list(frame12, 8, true)
		local textBox = field(frame12, "60", "60", UDim2.new(0.5, -4, 1, 0), "min")
		local textBox2 = field(frame12, "0", "0", UDim2.new(0.5, -4, 1, 0), "in")
		local textColor6 = result3
		layoutOrder += 1

		text(frame10, "Length in minutes, start delay (0 = now)", 12, textColor6, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
		button(frame10, "Start event", textColor3, UDim2.new(1, 0, 0, 40), function()
			local text2 = "Start " .. CelestialAwakening.Name .. "?"
			local text3 = ("Runs for %s min in ALL servers%s."):format(
				textBox.Text,
				if (tonumber(textBox2.Text) or 0) > 0 then " starting in " .. textBox2.Text .. " min" else ", starting now"
			)
			textLabel5.Text = text2
			textLabel6.Text = text3
			textButton4.Text = "Start"
			textButton4.BackgroundColor3 = textColor3
			v2 = function()
				send("start", {
					preset = "CelestialAwakening",
					minutes = tonumber(textBox.Text),
					delayMinutes = tonumber(textBox2.Text),
				}, "Start event", false)
			end

			textButton3.Visible = true
		end)
	end
	button(frame10, "STOP EVENT", textColor4, UDim2.new(1, 0, 0, 40), function()
		textLabel5.Text = "Stop the event?"
		textLabel6.Text = "Ends the event, its phases and all boosts in ALL servers right now."
		textButton4.Text = "Stop event"
		textButton4.BackgroundColor3 = textColor4
		v2 = function() send("stop", {}, "Stop event", true) end

		textButton3.Visible = true
	end, true)
	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame11, "VISUAL PHASES  •  switch for all servers", 12, textColor6, {
			FontFace = font,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
	end

	do
		local list5 = {}
		for index, phase in ipairs(CelestialAwakening.Phases) do
			local frame12 = card(frame11, UDim2.new(1, 0, 0, 52))
			do
				local frame13 = new("Frame", {
					BackgroundColor3 = textColors[index] or textColor,
					Position = UDim2.fromOffset(12, 22),
					Size = UDim2.fromOffset(9, 9),
				}, frame12)
				new("UICorner", { CornerRadius = UDim.new(0, 5) }, frame13)
			end

			text(frame12, phase.Name, 15, color2, {
				FontFace = font,
				Position = UDim2.fromOffset(30, 6),
				Size = UDim2.new(1, -120, 0, 20),
			})
			local st = text(frame12, "—", 12, result3, {
				Position = UDim2.fromOffset(30, 26),
				Size = UDim2.new(1, -120, 0, 18),
			})
			local go = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(84, 32), Text = "Switch", FontFace = font,
				TextSize = 14,
				TextColor3 = textColor, BackgroundColor3 = backgroundColor4,
			}, frame12)

			new("UICorner", { CornerRadius = UDim.new(0, 8) }, go)

			go.Activated:Connect(function()
				send("phase", { index = index }, "Phase: " .. phase.Name, true)
			end)
			list5[index] = { st = st, go = go }
		end
		button(
			frame11,
			"Auto cycle phases",
			textColor5,
			UDim2.new(1, 0, 0, 36),
			function() send("phase", { index = 0 }, "Auto cycle", true) end
		)
		table.insert(list4, function(data, p)
			local v = data
				and data.startAt
				and data.endAt
				and not (data.stoppedAt and data.stoppedAt >= data.startAt)
				and p < data.endAt
				and p >= data.startAt
			local v4
			local v5 = 0
			local v6 = 0
			if v then
				local success, result, _, v7, v8 = pcall(LiveEventConfig.PhaseAt, data, p)
				if success then
					v4 = result
					v5 = v7 or 0
					v6 = v8 or 0
				end
			end
			local flag = v6 == math.huge
			for i, item in ipairs(list5) do
				if not v4 then
					local st, st2 = item.st, item.st
					local textColor6 = result3
					st.Text = v and "Upcoming" or "—"
					st2.TextColor3 = textColor6
				elseif i < v4 and not flag then
					item.st.Text, item.st.TextColor3 = "Completed", result3
				elseif i == v4 then
					local st = item.st
					local st2 = item.st
					local text2 = flag and "Active • held by you" or ("Active • %s left"):format(mmss(v6 - v5))
					local textColor6 = textColors[i]
					st.Text = text2
					st2.TextColor3 = textColor6
				else
					local st, st2 = item.st, item.st
					local textColor6 = result3
					st.Text = flag and "—" or "Upcoming"
					st2.TextColor3 = textColor6
				end
				item.go.BackgroundColor3 = if i == v4 then textColors[i] else backgroundColor4
				item.go.TextColor3 = if i == v4 then fromRGB(20, 20, 24) else textColor
			end
		end)
	end
end

do
	local disco = LiveEventConfig.Disco
	do
		local frame9 = page("Disco", "🕺")
		local frame10 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -6, 1, 0) }, frame9)
		list(frame10, 8)
		local frame11 = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.5, -6, 1, 0),
		}, frame9)
		list(frame11, 6)
		local frame12 = card(frame10, UDim2.new(1, 0, 0, 104))
		text(frame12, "🦀  STILLE'S DISCO PARTY  •  all servers", 12, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.new(1, -28, 0, 16),
		})
		local textLabel7 = text(frame12, "OFF", 26, color2, {
			Font = FredokaOne,
			Position = UDim2.fromOffset(14, 32),
			Size = UDim2.new(1, -28, 0, 32),
		})
		local textLabel8 = text(frame12, "Crab Rave • giant Stille • " .. #disco.Dances .. " dances", 13, result3, {
			Position = UDim2.fromOffset(14, 70),
			Size = UDim2.new(1, -28, 0, 18),
		})
		local frame13 = box(frame10, 34)
		list(frame13, 8, true)
		local textBox = field(
			frame13,
			tostring(disco.DefaultSeconds),
			tostring(disco.DefaultSeconds),
			UDim2.new(0.34, -4, 1, 0),
			"sec"
		)

		for _, v4 in ipairs({ { "30s", 30 }, { "1m", 60 }, { "2m", 120 }, { "5m", 300 } }) do
			button(
				frame13,
				v4[1],
				backgroundColor4,
				UDim2.new(0.165, -6, 1, 0),
				function() textBox.Text = tostring(v4[2]) end
			)
		end
		do
			local function seconds(): number
				return math.clamp(
					math.floor(tonumber(textBox.Text) or disco.DefaultSeconds),
					disco.MinSeconds,
					disco.MaxSeconds
				)
			end
		end
		local textButton5 = button(frame10, "🕺  DISCO!", color2, UDim2.new(1, 0, 0, 52), function()
			local seconds = math.clamp(
				math.floor(tonumber(textBox.Text) or disco.DefaultSeconds),
				disco.MinSeconds,
				disco.MaxSeconds
			)

			local text2 = ("Runs for %d s in ALL servers, starting %d s after you confirm. Stop ends it everywhere at once."):format(
				seconds,
				disco.Lead
			)
			textLabel5.Text = "Start STILLE'S DISCO PARTY?"
			textLabel6.Text = text2
			textButton4.Text = "DISCO!"
			textButton4.BackgroundColor3 = textColor5
			v2 = function() send("disco_start", { seconds = seconds }, "Disco party", true) end

			textButton3.Visible = true
		end)
		textButton5.Text = ""
		local uiGradient = new("UIGradient", { Rotation = 0 }, textButton5)
		do
			local textLabel9 = text(textButton5, "🕺  DISCO!", 24, color2, {
				Font = FredokaOne,
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			new(
				"UIStroke",
				{ Color = fromRGB(18, 18, 22), Thickness = 2.5, LineJoinMode = Enum.LineJoinMode.Round },
				textLabel9
			)
		end
		button(
			frame10,
			"STOP DISCO",
			textColor4,
			UDim2.new(1, 0, 0, 40),
			function() send("disco_stop", {}, "Stop disco", true) end
		)

		text(frame11, "PRIVATE PREVIEW  •  only you see / hear it", 12, result3, {
			FontFace = font,
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 16),
		})
		do
			local isStudio = RunService:IsStudio() or game.PlaceId == disco.PreviewPlaceId
			local frame14 = box(frame11, 36)
			list(frame14, 8, true)
			local function setPreview(value)
				LocalPlayer:SetAttribute("DiscoPreview", if value then HttpService:JSONEncode(value) else nil)
			end
			button(
				frame14,
				"Preview",
				if isStudio then textColor3 else backgroundColor4,
				UDim2.new(0.5, -4, 1, 0),
				function()
					if not isStudio then
						textLabel3.Text = "Preview only works in EVENT TEST / Studio"
						textLabel3.TextColor3 = result4 or result3

						return
					end

					local number = math.clamp(
						math.floor(tonumber(textBox.Text) or disco.DefaultSeconds),
						disco.MinSeconds,
						disco.MaxSeconds
					)

					task.spawn(function()
						pcall(function() LiveEventAdmin:InvokeServer("disco_prep", {}) end)
					end)
					local startAt = workspace:GetServerTimeNow() + 1.5
					local value = {
						id = "preview-" .. HttpService:GenerateGUID(false):sub(1, 8),
						startAt = startAt,
						endAt = startAt + number,
					}
					LocalPlayer:SetAttribute("DiscoPreview", if value then HttpService:JSONEncode(value) else nil)

					local text2 = ("✓ Private preview: %d s, only on this client"):format(number)
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor3 or result3
				end
			)
			button(frame14, "Stop preview", textColor4, UDim2.new(0.5, -4, 1, 0), function()
				local discoPreview = LocalPlayer:GetAttribute("DiscoPreview")
				local success, result = pcall(function()
					return HttpService:JSONDecode(discoPreview)
				end)
				if success and type(result) == "table" then
					result.stoppedAt = workspace:GetServerTimeNow()
					LocalPlayer:SetAttribute("DiscoPreview", if result then HttpService:JSONEncode(result) else nil)
				end

				local textColor = result3
				textLabel3.Text = "Preview stopped"
				textLabel3.TextColor3 = textColor or result3
			end, true)
		end
		text(frame11, "DANCES  •  Marketplace emotes, 16 beats each", 12, result3, {
			FontFace = font,
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 16),
		})
		do
			local guiObjects2 = {}
			local frame14 = box(frame11, math.ceil(#disco.Dances / 2) * 38)
			new("UIGridLayout", {
				CellSize = UDim2.new(0.5, -4, 0, 32),
				CellPadding = UDim2.fromOffset(6, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, frame14)
			for i, dance in ipairs(disco.Dances) do
				local frame15 = card(frame14, UDim2.new(1, 0, 0, 30))
				text(frame15, dance.Name, 13, color2, {
					FontFace = font,
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -34, 1, 0),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				guiObjects2[i] = text(frame15, "…", 14, result3, {
					FontFace = font,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 0),
					Size = UDim2.new(0, 20, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Right,
				})
			end
			local function drawCheck()
				local discoEmoteCheck = LocalPlayer:GetAttribute("DiscoEmoteCheck")
				local success, result = pcall(function()
					return HttpService:JSONDecode(discoEmoteCheck)
				end)
				if not success or type(result) ~= "table" then return end
				for i, guiObject in ipairs(guiObjects2) do
					local result12 = result[i]
					if type(result12) == "table" then
						guiObject.Text = result12.ok and "✓" or "✗"
						guiObject.TextColor3 = if result12.ok then textColor3 else textColor4
					end
				end
			end
			LocalPlayer:GetAttributeChangedSignal("DiscoEmoteCheck"):Connect(drawCheck)
			drawCheck()
		end

		do
			local v4 = 0
			table.insert(list4, function(p, p2)
				v4 = p2 / 8 % 1
				local colorSequenceKeypoints = {}
				for i = 0, 4 do
					table.insert(
						colorSequenceKeypoints,
						ColorSequenceKeypoint.new(i / 4, Color3.fromHSV((v4 + i * 0.2) % 1, 0.7, 1))
					)
				end
				uiGradient.Color = ColorSequence.new(colorSequenceKeypoints)
				local discoAt, seconds, seconds2, v = LiveEventConfig.DiscoAt(p, p2)
				if v and v.stoppedAt then
					textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "STOPPED", textColor4, "Stopped in every server"
				elseif discoAt then
					textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "PARTY ON  " .. mmss(seconds2), textColor3, ("Running %s of %ds"):format(mmss(seconds), v.seconds or 0)
				elseif v and p2 < (v.startAt or 0) then
					textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "STARTING  " .. mmss(v.startAt - p2), result4, "Every server is getting ready"
				else
					textLabel7.Text, textLabel7.TextColor3, textLabel8.Text = "OFF", color2, "Crab Rave • giant Stille • " .. #disco.Dances .. " dances"
				end
			end)
		end
	end
end

do
	local disco = LiveEventConfig.Disco
	local frame9 = page("Dance", "💃")
	list(frame9, 8)
	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame9, "MAKE ANYONE DANCE  •  every server, even while hatching", 12, textColor6, {
			FontFace = font,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
	end

	do
		local frame10 = box(frame9, 34)
		list(frame10, 8, true)
		local textBox = field(frame10, "Player name, or all", "all", UDim2.new(0.5, -6, 1, 0))
		local textBox2 = field(
			frame10,
			tostring(disco.ForceDefaultSeconds),
			tostring(disco.ForceDefaultSeconds),
			UDim2.new(0.25, -5, 1, 0),
			"sec"
		)
		do
			local v4 = 0
			button(frame10, "Next player", backgroundColor4, UDim2.new(0.25, -5, 1, 0), function()
				local players = Players:GetPlayers()
				if #players == 0 then return end
				v4 = v4 % #players + 1
				textBox.Text = players[v4].Name
			end)
		end

		do
			local textColor6 = result3
			layoutOrder += 1

			text(frame9, "EMOTE  •  any Marketplace emote id (from its catalog link), or tap one", 12, textColor6, {
				FontFace = font,
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 0, 16),
			})
		end

		do
			local textBox3 = field(
				frame9,
				"Emote id, e.g. " .. disco.Dances[1].EmoteId,
				tostring(disco.Dances[1].EmoteId),
				UDim2.new(1, 0, 0, 34)
			)
			local frame11 = box(frame9, 140)
			new("UIGridLayout", {
				CellSize = UDim2.new(0.25, -6, 0, 29),
				CellPadding = UDim2.fromOffset(8, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, frame11)

			for _, dance in ipairs(disco.Dances) do
				local textButton5 = button(frame11, dance.Name, backgroundColor4, nil, function()
					textBox3.Text = tostring(dance.EmoteId)
					send(
						"force_dance",
						{ target = textBox.Text, emote = dance.EmoteId, seconds = tonumber(textBox2.Text) },
						dance.Name .. ": " .. textBox.Text,
						true
					)
				end)
				textButton5.TextSize = 13
			end
			local frame12 = box(frame9, 46)
			list(frame12, 8, true)
			button(frame12, "💃  MAKE THEM DANCE", textColor5, UDim2.new(0.42, -6, 1, 0), function()
				send(
					"force_dance",
					{ target = textBox.Text, emote = tonumber(textBox3.Text), seconds = tonumber(textBox2.Text) },
					"Dance: " .. textBox.Text,
					true
				)
			end)

			local textButton5 = button(
				frame12,
				("🔁  LOOP ALL (%ds)"):format(disco.ForceLoopStep),
				color2,
				UDim2.new(0.33, -5, 1, 0),
				function()
					send(
						"force_dance",
						{ target = textBox.Text, loop = true, seconds = tonumber(textBox2.Text) },
						"Loop all dances: " .. textBox.Text,
						true
					)
				end
			)
			textButton5.TextColor3 = fromRGB(20, 20, 24)
			new("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, fromRGB(255, 120, 200)), ColorSequenceKeypoint.new(0.5, fromRGB(140, 220, 255)),
					ColorSequenceKeypoint.new(1, fromRGB(190, 255, 150)),
				}),
			}, textButton5)
			button(
				frame12,
				"STOP",
				textColor4,
				UDim2.new(0.25, -5, 1, 0),
				function() send("force_stop", {}, "Stop forced dance", true) end,
				true
			)
		end
	end

	do
		local textColor6 = result3
		layoutOrder += 1

		local textLabel7 = text(frame9, "", 13, textColor6, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		table.insert(list4, function(options, p)
			local force = options and type(options.force) == "table" and options.force or nil
			if force and not force.stop and p < (tonumber(force.untilAt) or 0) then
				local name = tostring(force.name)
				if type(force.loop) == "table" and #force.loop > 0 then
					local step = tonumber(force.step) or 5
					local v = math.floor(math.max(0, p - (force.at or p)) / step) % #force.loop + 1
					name = ("%s (loop %d/%d)"):format(
						tostring(disco.Dances[v] and disco.Dances[v].Name or "?"),
						v,
						#force.loop
					)
				end
				textLabel7.Text = ("● %s dancing %s  •  %s left"):format(
					force.uid == "all" and "Everyone" or tostring(force.who),
					name,
					mmss(force.untilAt - p)
				)
				textLabel7.TextColor3 = textColor3
			else
				textLabel7.Text, textLabel7.TextColor3 = "Nobody is being made to dance", result3
			end
		end)
	end
end

do
	local function hideHudButton(props)
		if not props then return end
		props.Visible = false
		props:GetPropertyChangedSignal("Visible"):Connect(function()
			if props.Visible then props.Visible = false end
		end)
	end
end
do
	local frame9 = page("Raid", "☄")
	list(frame9, 10)
	local frame10 = card(frame9, UDim2.new(1, 0, 0, 150))
	text(frame10, "☄  CELESTIAL RAID  •  all servers", 12, result3, {
		FontFace = font,
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 16),
	})
	local textLabel7 = text(frame10, "IDLE", 26, color2, {
		Font = FredokaOne,
		Position = UDim2.fromOffset(14, 32),
		Size = UDim2.new(1, -28, 0, 32),
	})
	text(
		frame10,
		"Prepare, countdown, start, stop, acknowledgements and server health live in Raid Control. During the cinematic it steps aside and a small RAID CONTROL button stays at the top right.",
		13,
		result3,
		{
			Position = UDim2.fromOffset(14, 70),
			Size = UDim2.new(1, -28, 0, 70),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		}
	)
	button(frame9, "Open Raid Control", color3, UDim2.new(1, 0, 0, 46), openRaidControl)
	local textColors2 = {
		prep = { "PREPARING", result4 },
		raid = { "RUNNING", textColor3 },
		done = { "COMPLETED", result3 },
		stopped = { "STOPPED", textColor4 },
		idle = { "IDLE", color2 },
	}
	table.insert(list4, function(p, p2)
		local raid = p and type(p.raid) == "table" and p.raid or nil
		local stage = raid and raid.stage or "idle"
		if stage == "raid" and p2 >= (tonumber(raid.startAt) or 0) + 240 then stage = "done" end
		local textColors = textColors2[stage] or { tostring(raid and raid.stage), color2 }
		local text2 = ""
		if raid and raid.stage == "prep" and type(raid.deadline) == "number" then
			text2 = "  •  starts in " .. mmss(raid.deadline - p2)
		end
		textLabel7.Text, textLabel7.TextColor3 = textColors[1] .. text2, textColors[2]
	end)
end
task.spawn(function()
	local adminEventPanel = LocalPlayer.PlayerGui:WaitForChild("AdminEventPanel", 60)
	local adminEventToggle = adminEventPanel and adminEventPanel:WaitForChild("AdminEventToggle", 20)
	if not adminEventToggle then return end
	adminEventToggle.Visible = false
	adminEventToggle:GetPropertyChangedSignal("Visible"):Connect(function()
		if adminEventToggle.Visible then adminEventToggle.Visible = false end
	end)
end)

do
	local frame9 = page("Egg Hunt", "🥚")
	local textLabel7 = text(frame9, "Loading the Egg Hunt tools…", 14, result3)
	task.spawn(function()
		local eggHuntAdminPanel = LocalPlayer.PlayerGui:WaitForChild("EggHuntAdminPanel", 60)
		local window = eggHuntAdminPanel and eggHuntAdminPanel:WaitForChild("Window", 20)
		if not window then
			textLabel7.Text = "The Egg Hunt tools aren't available here"
			return
		end
		textLabel7:Destroy()
		local eggHuntToggle = eggHuntAdminPanel:WaitForChild("EggHuntToggle", 10)
		if eggHuntToggle then
			eggHuntToggle.Visible = false
			eggHuntToggle:GetPropertyChangedSignal("Visible"):Connect(function()
				if eggHuntToggle.Visible then eggHuntToggle.Visible = false end
			end)
		end

		local close = window:FindFirstChild("Close")
		if close then
			close.Visible = false
			close:GetPropertyChangedSignal("Visible"):Connect(function()
				if close.Visible then close.Visible = false end
			end)
		end

		window.AnchorPoint = Vector2.new(0.5, 0)
		window.Position = UDim2.new(0.5, 0, 0, 0)
		new("UIScale", { Scale = math.min(1, 530 / math.max(1, window.Size.Y.Offset)) }, window)
		window.Parent = frame9
		currentWindow = window
		window.Visible = currentKind == "Egg Hunt" and frame.Visible
	end)
end

do
	local frame9 = page("Boosts", "⚡")
	list(frame9, 10)
	boostChips(frame9, 62)
	do
		local guiObjects2 = {}
		local frame10 = box(frame9, 70)
		list(frame10, 8, true)
		for _, item in ipairs(list3) do
			local props = { BackgroundColor3 = 0, Size = 0, LayoutOrder = 0 }
			props.BackgroundColor3 = backgroundColor3
			props.Size = UDim2.new(1 / 3, -6, 1, 0)
			layoutOrder += 1

			props.LayoutOrder = layoutOrder
			local frame11 = new("Frame", props, frame10)
			new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame11)

			text(frame11, ("New %s  (max x%d)"):format(item.label or item.key, item.cap), 12, result3, {
				Position = UDim2.fromOffset(12, 6),
				Size = UDim2.new(1, -24, 0, 16),
			})
			local guiObject
			for i, v4 in ipairs({
				{ "+1", function(x) return x + 1 end },
				{ "x2", function(x) return x * 2 end },
			}) do
				local textButton5 = button(
					frame11,
					v4[1],
					if i == 1 then textColor3 else result5,
					UDim2.fromOffset(44, 32),
					function()
						guiObject.Text = tostring(math.clamp(v4[2](tonumber(guiObject.Text) or 1), 1, item.cap))
					end
				)
				textButton5.AnchorPoint, textButton5.Position = Vector2.new(1, 0), UDim2.new(1, -12 - (2 - i) * 50, 0, 28)
			end
			guiObject = new("TextBox", {
				Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -126, 0, 32), Text = item.def, PlaceholderText = "x", FontFace = font,
				TextSize = 18,
				TextColor3 = color2, BackgroundColor3 = backgroundColor4, ClearTextOnFocus = false,
			}, frame11)
			local guiObject2 = guiObject
			new("UICorner", { CornerRadius = UDim.new(0, 8) }, guiObject2)

			guiObjects2[item.key] = guiObject
		end
		local frame11 = box(frame9, 40)
		list(frame11, 8, true)
		local textBox = field(frame11, "30", "30", UDim2.new(0.25, -6, 1, 0), "min")
		button(frame11, "Apply boosts to every server", textColor3, UDim2.new(0.5, -6, 1, 0), function()
			send("boosts", {
				luck = tonumber(guiObjects2.Luck.Text),
				money = tonumber(guiObjects2.Money.Text),
				xp = tonumber(guiObjects2.XP.Text),
				minutes = tonumber(textBox.Text),
			}, "Apply boosts", true)
		end)
		button(frame11, "End boosts", textColor4, UDim2.new(0.25, -4, 1, 0), function()
			send("boosts", {
				luck = 1,
				money = 1,
				xp = 1,
				minutes = 1 / 60,
			}, "End boosts", true)
		end, true)
	end

	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame9, "All three share one timer. Server limits always apply.", 12, textColor6, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
	end

	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame9, "MY SPEARS", 13, textColor6, {
			FontFace = font,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 16),
		})
	end

	do
		local frame10 = box(frame9, 42)
		list(frame10, 8, true)
		button(
			frame10,
			"Equip Starpiercer",
			backgroundColor4,
			UDim2.new(0.5, -4, 1, 0),
			function() send("myspear", { id = "Starpiercer_Spear" }, "Equip Starpiercer", true) end
		)
		button(
			frame10,
			"Equip My Rainbow Starpiercer",
			backgroundColor4,
			UDim2.new(0.5, -4, 1, 0),
			function() send("myspear", { id = "Starpiercer_Owner" }, "Equip my Starpiercer", true) end
		)
	end
end

do
	local frame9 = page("Blizzard", "❄")
	list(frame9, 10)
	snowCard(frame9, UDim2.new(1, 0, 0, 92))
	local textColor6 = result3
	layoutOrder += 1

	text(frame9, "20 min of snow with x2 server Luck, then 20 min without, repeating while enabled.", 13, textColor6, {
		LayoutOrder = layoutOrder,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 34),
	})
	local frame10 = box(frame9, 42)
	list(frame10, 8, true)
	button(frame10, "Start now", textColor3, UDim2.new(1 / 3, -6, 1, 0), function()
		textLabel5.Text = "Start the Blizzard now?"
		textLabel6.Text = "Starts a 20 min snowfall with x2 Luck in ALL servers right now."
		textButton4.Text = "Start"
		textButton4.BackgroundColor3 = textColor3
		v2 = function() send("snow", { op = "start" }, "Start Blizzard", true) end

		textButton3.Visible = true
	end)
	button(
		frame10,
		"Enable cycle",
		textColor5,
		UDim2.new(1 / 3, -6, 1, 0),
		function() send("snow", { op = "enable" }, "Enable Blizzard", true) end
	)
	button(frame10, "Disable", textColor4, UDim2.new(1 / 3, -4, 1, 0), function()
		textLabel5.Text = "Disable the Blizzard?"
		textLabel6.Text = "Stops the snowfall cycle and its x2 Luck in ALL servers right now."
		textButton4.Text = "Disable"
		textButton4.BackgroundColor3 = textColor4
		v2 = function() send("snow", { op = "disable" }, "Disable Blizzard", true) end

		textButton3.Visible = true
	end, true)
	if RunService:IsStudio() and result then
		do
			local textColor7 = result3
			layoutOrder += 1

			text(frame9, "STUDIO PREVIEW (this client only)", 12, textColor7, {
				FontFace = font,
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 0, 16),
			})
		end
		local frame11 = box(frame9, 34)
		list(frame11, 6, true)
		button(frame11, "Off", backgroundColor4, UDim2.fromOffset(60, 34), function()
			pcall(result.SetPhase, nil)
		end)
		for i, phase in ipairs(CelestialAwakening.Phases) do
			button(
				frame11,
				tostring(i),
				backgroundColor4,
				UDim2.fromOffset(44, 34),
				function() pcall(result.SetPhase, phase.Id) end
			)
		end
		button(
			frame11,
			"Snow",
			backgroundColor4,
			UDim2.fromOffset(70, 34),
			function() pcall(result.SetPhase, "LuckySnowfall") end
		)
	end
end

do
	local frame9 = page("Rewards", "🎁")
	list(frame9, 10)
	do
		local frame10 = card(frame9, UDim2.new(1, 0, 0, 84))
		text(frame10, "🎁  Gift EVERYONE online in every server", 16, color2, {
			FontFace = font,
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.new(1, -28, 0, 20),
		})
		text(frame10, "Each player online during the window receives it once (saved, never twice).", 13, result3, {
			Position = UDim2.fromOffset(14, 36),
			Size = UDim2.new(1, -28, 0, 36),
			TextWrapped = true,
		})
	end

	do
		local frame10 = box(frame9, 40)
		list(frame10, 8, true)
		local textBox = field(frame10, "0", "0", UDim2.new(1 / 3, -6, 1, 0), "spins")
		local textBox2 = field(frame10, "0", "0", UDim2.new(1 / 3, -6, 1, 0), "void")
		local textBox3 = field(frame10, "60", "60", UDim2.new(1 / 3, -4, 1, 0), "min")
		button(frame9, "Grant to everyone…", result4, UDim2.new(1, 0, 0, 42), function()
			local spins = tonumber(textBox.Text) or 0
			local charges = tonumber(textBox2.Text) or 0
			local minutes = tonumber(textBox3.Text) or 60
			if spins <= 0 and charges <= 0 then
				textLabel3.Text = "Enter spins and/or Void Spears first"
				textLabel3.TextColor3 = result4 or result3

				return
			end
			local text2 = ("+%d Lucky Spins and +%d Void Spears to every player in ALL servers during the next %d min. This can't be undone."):format(
				spins,
				charges,
				minutes
			)
			textLabel5.Text = "Grant rewards to EVERYONE?"
			textLabel6.Text = text2
			textButton4.Text = "Grant"
			textButton4.BackgroundColor3 = result4
			v2 = function()
				send("reward", { spins = spins, charges = charges, minutes = minutes }, "Global reward", false)
			end

			textButton3.Visible = true
		end)
	end

	do
		local textColor6 = result3
		layoutOrder += 1

		text(frame9, "To gift one player (or one server) a specific item, use the Players page.", 13, textColor6, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 18),
		})
	end
end

local OwnerAdmin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("OwnerAdmin", 30)
local function ask(kind: string, p)
	if not OwnerAdmin then return { ok = false, reason = "Admin service not available" } end
	local result
	for i = 1, 4 do
		local success, result12 = pcall(function() return OwnerAdmin:InvokeServer(kind, p) end)
		result = if success and type(result12) == "table" then result12 else { ok = false, reason = "No answer" }
		if result.ok then
			break
		end
		if result.reason == "Slow down" then
			task.wait(0.35)
		elseif result.reason == "No answer" and kind ~= "grant" and kind ~= "r2set" and not (i >= 2) then
			task.wait(0.5)
		else
			break
		end
	end

	return result
end
local function report(data, value)
	if data.ok then
		local text2 = (data.queued and "⏳ " or "✓ ") .. (value or "") .. tostring(data.result or "Done")
		local textColor = if data.queued then result4 else textColor3
		textLabel3.Text = text2
		textLabel3.TextColor3 = textColor or result3
	else
		local text2 = "✗ " .. (value or "") .. tostring(data.reason or "Failed")
		textLabel3.Text = text2
		textLabel3.TextColor3 = textColor4 or result3
	end
end
local state = { scope = "player", userId = nil, name = nil }
local list5 = {}
do
	local function drawTarget()
		for _, item in ipairs(list5) do
			item()
		end
	end
end
local function targetCard(frame)
	local frame9 = card(frame, UDim2.new(1, 0, 0, 66))
	local imageLabel = new("ImageLabel", {
		BackgroundColor3 = backgroundColor4,
		Position = UDim2.fromOffset(10, 11),
		Size = UDim2.fromOffset(44, 44),
	}, frame9)
	new("UICorner", { CornerRadius = UDim.new(0, 22) }, imageLabel)

	local textLabel = text(frame9, "No player selected", 15, color2, {
		FontFace = font,
		Position = UDim2.fromOffset(64, 8),
		Size = UDim2.new(1, -72, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local textLabel7 = text(frame9, "Pick from the list or look one up", 13, result3, {
		Position = UDim2.fromOffset(64, 28),
		Size = UDim2.new(1, -72, 0, 34),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	table.insert(list5, function()
		if state.scope == "server" then
			textLabel.Text, textLabel7.Text, imageLabel.Image = "Everyone in this server", ("%d players"):format(#Players:GetPlayers()), ""
		elseif state.scope == "global" then
			textLabel.Text, textLabel7.Text, imageLabel.Image = "Everyone online (all servers)", "Each player online right now receives it once", ""
		elseif state.userId then
			textLabel.Text = ("%s  •  %d"):format(state.name or "?", state.userId)
			textLabel7.Text = state.statsText or ""
			local userId = state.userId
			task.spawn(function()
				local success, result = pcall(function()
					return Players:GetUserThumbnailAsync(
						userId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size100x100
					)
				end)
				if success and state.userId == userId then imageLabel.Image = result end
			end)
		else
			textLabel.Text, textLabel7.Text, imageLabel.Image = "No player selected", "Pick from the list or look one up", ""
		end
	end)
end
local function selectUser(query)
	local user = ask("lookup", { query = query })
	if not user.ok then return user end
	state.scope, state.userId, state.name = "player", user.UserId, user.Name
	if user.here and user.stats then
		local stats = user.stats
		local state2 = state
		local statsText

		if stats.Realm == 2 and result2 then
			local essence = stats.Essence or 0
			local v = if result8 and type(essence) == "number" then result8.Abbreviate(essence) else tostring(essence)

			local essencePerSecond = stats.EssencePerSecond or 0
			local v4
			if result8 and type(essencePerSecond) == "number" then
				v4 = result8.Abbreviate(essencePerSecond)
			else
				v4 = tostring(essencePerSecond)
			end

			local power = stats.Power or 0
			statsText = ("Realm II  •  ◆%s (+%s/s) • Power %s\nWorld %d/%d • Trainer Lv %d • %s creatures"):format(
				v,
				v4,
				if result8 and type(power) == "number" then result8.Abbreviate(power) else tostring(power),
				stats.R2Seals or 1,
				result2.Seals,
				stats.CorruptedLevel or 0,
				tostring(stats.Pets or 0)
			)
		else
			local money = stats.Money or 0
			local v = if result8 and type(money) == "number" then result8.Abbreviate(money) else tostring(money)

			local moneyPerSecond = stats.MoneyPerSecond or 0
			local v4
			if result8 and type(moneyPerSecond) == "number" then
				v4 = result8.Abbreviate(moneyPerSecond)
			else
				v4 = tostring(moneyPerSecond)
			end

			local power = stats.Power or 0
			statsText = ("Realm I • $%s (+$%s/s) • Power %s\nMachine Lv %s • %s animals"):format(
				v,
				v4,
				if result8 and type(power) == "number" then result8.Abbreviate(power) else tostring(power),
				tostring(stats.MachineLevel or 0),
				tostring(stats.Pets or 0)
			)
		end

		state2.statsText = statsText
	else
		state.statsText = "Not in this server • gifts are delivered on their next join"
	end

	for _, item in ipairs(list5) do
		item()
	end

	return user
end
local function scrollList(frame, yOffset)
	local udim = UDim2.new(1, 0, 0, yOffset)
	local backgroundColor = backgroundColor3
	local udim_2 = UDim2.new()
	local y = Enum.AutomaticSize.Y
	layoutOrder += 1

	local scrollingFrame = new("ScrollingFrame", {
		Size = udim, BackgroundColor3 = backgroundColor, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = color,
		CanvasSize = udim_2, AutomaticCanvasSize = y, LayoutOrder = layoutOrder,
	}, frame)

	new("UICorner", { CornerRadius = UDim.new(0, 10) }, scrollingFrame)

	pad(scrollingFrame, 4, 8, 4, 4)
	list(scrollingFrame, 2)
	return scrollingFrame
end

local namesById = {}

local frame9 = page("Players", "👥")
local frame10 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.46, -6, 1, 0) }, frame9)
list(frame10, 8)
local frame11 = new("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.new(0.54, -6, 1, 0),
}, frame9)
list(frame11, 8)
do
	local frame12 = box(frame10, 34)
	list(frame12, 6, true)
	local guiObjects2 = {
		player = button(frame12, "Player", backgroundColor4, UDim2.new(1 / 3, -4, 1, 0), function()
			state.scope = "player"

			for _, item in ipairs(list5) do
				item()
			end
		end),
		server = button(frame12, "Server", backgroundColor4, UDim2.new(1 / 3, -4, 1, 0), function()
			state.scope = "server"

			for _, item in ipairs(list5) do
				item()
			end
		end),
		global = button(frame12, "Everyone", backgroundColor4, UDim2.new(1 / 3, -4, 1, 0), function()
			state.scope = "global"

			for _, item in ipairs(list5) do
				item()
			end
		end),
	}
	table.insert(list5, function()
		for scope, guiObject in pairs(guiObjects2) do
			guiObject.BackgroundColor3 = if state.scope == scope then textColor5 else backgroundColor4
		end
	end)
end

do
	local frame12 = box(frame10, 34)
	list(frame12, 6, true)
	local textBox = field(frame12, "Username / UserId (offline OK)", "", UDim2.new(1, -86, 1, 0))
	button(frame12, "Find", textColor5, UDim2.new(0, 80, 1, 0), function()
		local user = selectUser(textBox.Text)
		if not user.ok then
			if user.ok then
				local text2 = (user.queued and "⏳ " or "✓ ") .. "Look up: " .. tostring(user.result or "Done")
				local textColor = if user.queued then result4 else textColor3
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor or result3
			else
				local text2 = "✗ " .. "Look up: " .. tostring(user.reason or "Failed")
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor4 or result3
			end
		end
	end)
end

do
	local textBox = field(frame10, "Filter players in this server…", "", UDim2.new(1, 0, 0, 30))
	local scrollingFrame2 = scrollList(frame10, 408)
	local function onPlayerAdded()
		for _, button2 in ipairs(scrollingFrame2:GetChildren()) do
			if button2:IsA("TextButton") then button2:Destroy() end
		end
		local text2 = textBox.Text:lower()
		for _, player in ipairs(Players:GetPlayers()) do
			if
				text2 == ""
				or player.Name:lower():find(text2, 1, true)
				or player.DisplayName:lower():find(text2, 1, true)
			then
				local textButton = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, FontFace = font2, TextSize = 14, TextColor3 = textColor,
					TextXAlignment = Enum.TextXAlignment.Left, Text = ("  %s  (@%s)"):format(player.DisplayName, player.Name),
				}, scrollingFrame2)
				textButton.Activated:Connect(function() selectUser(tostring(player.UserId)) end)
			end
		end
	end
	textBox:GetPropertyChangedSignal("Text"):Connect(onPlayerAdded)
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function() task.defer(onPlayerAdded) end)
	function functions.Players()
		onPlayerAdded()

		for _, item in ipairs(list5) do
			item()
		end
	end
end

targetCard(frame11)
local rewards = {}
local currentReward
local v4 = if flag then 2 else 1
local v5 = "All"
local dict = { Money = "Currency", Creatures = "Animals", Spears = "Spears", Progress = "Progress", Titles = "Titles" }
local guiObjects2 = {}
local textButtons2 = {}

local fn3
local function drawTabs()
	for k, guiObject in pairs(guiObjects2) do
		guiObject.BackgroundColor3 = if v4 == k then textColor5 else backgroundColor4
	end
	for k, textButton in pairs(textButtons2) do
		textButton.BackgroundColor3 = if v5 == k then textColor2 else backgroundColor4
		textButton.TextColor3 = if v5 == k then color else textColor
	end
end
do
	local frame12 = box(frame11, 32)
	list(frame12, 6, true)
	for _, texts in ipairs(if flag then { { 2, "Realm II" }, { 1, "Realm I" }, { 0, "Both realms" } } else {
		{ 1, "Realm I" },
		{ 2, "Realm II" },
		{ 0, "Both realms" },
	}) do
		local text2, text3 = texts[1], texts[2]
		guiObjects2[text2] = button(frame12, text3, backgroundColor4, UDim2.new(1 / 3, -4, 1, 0), function()
			v4 = text2
			drawTabs()
			fn3()
		end)
	end
end

do
	local frame12 = box(frame11, 26)
	list(frame12, 4, true)
	for _, texts in ipairs({
		{ "All", 34 },
		{ "Money", 54 },
		{ "Creatures", 76 },
		{ "Spears", 58 },
		{ "Progress", 68 },
		{ "Titles", 50 },
	}) do
		local text2 = texts[1]
		local textButton5 = new("TextButton", {
			Size = UDim2.new(texts[2] / 340, -4, 1, 0),
			Text = text2,
			FontFace = font,
			TextSize = 13,
			TextColor3 = textColor,
			BackgroundColor3 = backgroundColor4,
			LayoutOrder = ord(),
		}, frame12)
		corner(textButton5, 13)
		textButton5.Activated:Connect(function()
			v5 = text2
			drawTabs()
			fn3()
		end)
		textButtons2[text2] = textButton5
	end
end
local textBox = field(frame11, "Search every reward (name or kind)…", "", UDim2.new(1, 0, 0, 30))
local scrollingFrame2 = scrollList(frame11, 206)
local textLabel7 = text(frame11, "No reward selected", 15, color2, {
	FontFace = font,
	LayoutOrder = ord(),
	Size = UDim2.new(1, 0, 0, 18),
	TextTruncate = Enum.TextTruncate.AtEnd,
})
local frame12 = box(frame11, 34)
list(frame12, 6, true)
local textBox2 = field(frame12, "1", "1", UDim2.new(0.36, -4, 1, 0), "qty")
local textBox3 = field(frame12, "Reason (optional)", "", UDim2.new(0.64, -2, 1, 0))
do
	local function matches(reward, text2): boolean
		if text2 ~= "" then
			return reward.Name:lower():find(text2, 1, true) ~= nil or reward.Group:lower():find(text2, 1, true) ~= nil
		end
		if (reward.Realm or 0) ~= v4 then return false end
		return v5 == "All" or reward.Group == dict[v5]
	end
	fn3 = function()
		for _, guiObject in ipairs(scrollingFrame2:GetChildren()) do
			if guiObject:IsA("TextButton") or guiObject:IsA("TextLabel") then
				guiObject:Destroy()
			end
		end
		local text2 = textBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
		local layoutOrder = 0
		for _, reward in ipairs(rewards) do
			if matches(reward, text2) then
				layoutOrder += 1
				if layoutOrder <= 150 then
					local flag = currentReward == reward
					local textButton = new("TextButton", {
						Size = UDim2.new(1, 0, 0, 27),
						BackgroundTransparency = if flag then 0.25 else 1,
						BackgroundColor3 = textColor5,
						Text = "",
						LayoutOrder = layoutOrder,
					}, scrollingFrame2)

					new("UICorner", { CornerRadius = UDim.new(0, 7) }, textButton)

					local success, result = pcall(Color3.fromHex, reward.Color or "D2D6DE")
					local frame = new("Frame", {
						BackgroundColor3 = if success then result else textColor,
						Position = UDim2.new(0, 8, 0.5, -5),
						Size = UDim2.fromOffset(10, 10),
					}, textButton)
					new("UICorner", { CornerRadius = UDim.new(0, 5) }, frame)

					text(textButton, reward.Name, 14, if flag then color2 else textColor, {
						FontFace = if flag then font else font2,
						Position = UDim2.fromOffset(26, 0),
						Size = UDim2.new(1, -34, 1, 0),
						TextTruncate = Enum.TextTruncate.AtEnd,
					})
					textButton.Activated:Connect(function()
						currentReward = reward
						local textLabel = textLabel7
						local name = reward.Name
						local text3

						if reward.Qty then
							local entry = reward.Qty[1]
							local v
							if result8 and type(entry) == "number" then
								v = result8.Abbreviate(entry)
							else
								v = tostring(entry)
							end

							local entry2 = reward.Qty[2]
							text3 = ("  (%s to %s)"):format(
								v,
								if result8 and type(entry2) == "number" then result8.Abbreviate(entry2) else tostring(entry2)
							)
						else
							text3 = "  (one time)"
						end
						textLabel.Text = name .. text3
						local textBox = textBox2
						local text4

						if reward.Qty then
							local v = reward.Qty[3] or reward.Qty[1]
							text4 = if result8 and type(v) == "number" then result8.Abbreviate(v) else tostring(v)
						else
							text4 = "1"
						end
						textBox.Text = text4
						textBox2.TextEditable = reward.Qty ~= nil
						fn3()
					end)
				end
			end
		end
		if layoutOrder == 0 then
			text(scrollingFrame2, #rewards == 0 and "  Loading…" or "  Nothing here", 14, result3, {
				LayoutOrder = 1,
			})
			return
		end
		if layoutOrder > 150 then
			text(scrollingFrame2, ("  + %d more, search to find them"):format(layoutOrder - 150), 13, result3, {
				LayoutOrder = 151,
			})
		end
	end
end
textBox:GetPropertyChangedSignal("Text"):Connect(fn3)
drawTabs()
fn3()

local function fn4(a, b)
	v4 = a
	v5 = b
	textBox.Text = ""
	drawTabs()
	fn3()
	fn2("Players")
end
task.spawn(function()
	local result = ask("catalog", {})
	if result.ok then
		rewards = result.rewards
		v3.rewards = rewards
		for _, reward in ipairs(rewards) do
			namesById[reward.Id] = reward.Name
		end
		fn3()
	elseif result.ok then
		local text2 = (result.queued and "⏳ " or "✓ ") .. "Rewards: " .. tostring(result.result or "Done")
		local textColor = if result.queued then result4 else textColor3
		textLabel3.Text = text2
		textLabel3.TextColor3 = textColor or result3
	else
		local text2 = "✗ " .. "Rewards: " .. tostring(result.reason or "Failed")
		textLabel3.Text = text2
		textLabel3.TextColor3 = textColor4 or result3
	end
end)
button(frame11, "Grant reward…", textColor3, UDim2.new(1, 0, 0, 38), function()
	if not currentReward then
		textLabel3.Text = "Pick a reward first"
		textLabel3.TextColor3 = result4 or result3

		return
	elseif state.scope == "player" and not state.userId then
		textLabel3.Text = "Pick a player first"
		textLabel3.TextColor3 = result4 or result3

		return
	end
	local qty = parseQty(textBox2.Text)
	if not qty then
		textLabel3.Text = "Type an amount like 500, 2.5M or 1Oc"
		textLabel3.TextColor3 = result4 or result3

		return
	end
	local v = state.scope == "server" and "EVERYONE in this server"
		or state.scope == "global" and "EVERYONE online in ALL servers"
		or state.name
	local function go()
		textLabel3.Text = "Granting …"
		textLabel3.TextColor3 = result4 or result3

		task.spawn(function()
			local result = ask("grant", {
				scope = state.scope,
				userId = state.userId,
				reward = currentReward.Id,
				qty = qty,
				reason = textBox3.Text,
			})
			if result.ok and state.scope ~= "player" then v3.log(currentReward.Id, qty) end

			if result.ok then
				local text2 = (result.queued and "⏳ " or "✓ ") .. "Grant: " .. tostring(result.result or "Done")
				local textColor = if result.queued then result4 else textColor3
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor or result3
			else
				local text2 = "✗ " .. "Grant: " .. tostring(result.reason or "Failed")
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor4 or result3
			end

			if state.scope == "player" and state.userId then selectUser(tostring(state.userId)) end
		end)
	end
	if currentReward.Confirm or state.scope ~= "player" or qty >= 100 then
		local advice, v6 = v3.advice(currentReward, qty, state.scope)
		local text2 = ("%s%s → %s\n%s"):format(
			if currentReward.Qty then (if result8 and type(qty) == "number" then result8.Abbreviate(qty) else tostring(qty)) .. " x " else "",
			currentReward.Name,
			v,
			v6
		)
		local text3 = advice == 3 and "Give anyway" or "Grant"
		local backgroundColor = if advice == 3 then textColor4 elseif advice == 2 then result4 else textColor3
		textLabel5.Text = "Confirm grant"
		textLabel6.Text = text2
		textButton4.Text = text3
		textButton4.BackgroundColor3 = backgroundColor
		v2 = go
		textButton3.Visible = true
	else
		textLabel3.Text = "Granting …"
		textLabel3.TextColor3 = result4 or result3

		task.spawn(function()
			local result = ask("grant", {
				scope = state.scope,
				userId = state.userId,
				reward = currentReward.Id,
				qty = qty,
				reason = textBox3.Text,
			})
			if result.ok and state.scope ~= "player" then v3.log(currentReward.Id, qty) end

			if result.ok then
				local text2 = (result.queued and "⏳ " or "✓ ") .. "Grant: " .. tostring(result.result or "Done")
				local textColor = if result.queued then result4 else textColor3
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor or result3
			else
				local text2 = "✗ " .. "Grant: " .. tostring(result.reason or "Failed")
				textLabel3.Text = text2
				textLabel3.TextColor3 = textColor4 or result3
			end

			if state.scope == "player" and state.userId then selectUser(tostring(state.userId)) end
		end)
	end
end)

if result2 then
	local result12 = result2
	local ZoneConfig = require(ReplicatedStorage.Shared:WaitForChild("ZoneConfig"))
	-- Realm2Catalog is not present in this build; fall back to the plain
	-- Realm I world names instead of yielding forever on WaitForChild.
	local Realm2Catalog = { WorldName = function(_id, _realm, fallback)
		return fallback
	end }
	do
		local okCatalog, catalog = pcall(function()
			return require(ReplicatedStorage.Shared:WaitForChild("Realm2Catalog", 2))
		end)
		if okCatalog and type(catalog) == "table" and type(catalog.WorldName) == "function" then
			Realm2Catalog = catalog
		end
	end
	local SpearCatalog = require(ReplicatedStorage.Shared:WaitForChild("SpearCatalog"))
	do
		local function worldName(key)
			local zone = ZoneConfig.Zones[key]
			return if zone then Realm2Catalog.WorldName(zone.Id, 2, zone.DisplayName or zone.Id) else "World " .. key
		end
	end
	local frame13 = page("Realm II", "🔮")
	list(frame13, 10)
	do
		local function live(): Player?
			return if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil
		end
	end

	do
		local function val(attributeName, p)
			local player
			if state.scope == "player" and state.userId then
				player = Players:GetPlayerByUserId(state.userId)
			end
			return if player then tonumber(player:GetAttribute(attributeName)) or p else nil
		end
	end

	do
		local function needOne(): boolean
			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Pick one player first"
				textLabel3.TextColor3 = result4 or result3

				return false
			end
			return true
		end
	end

	do
		local function needHere(): boolean
			local flag

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Pick one player first"
				textLabel3.TextColor3 = result4 or result3

				flag = false
			else
				flag = true
			end
			if not flag then
				return false
			elseif not (if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil) then
				textLabel3.Text = "That player isn't in this server"
				textLabel3.TextColor3 = result4 or result3

				return false
			end

			return true
		end
	end

	do
		local function refreshCard()
			if if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
				selectUser(tostring(state.userId))
			end
		end
	end
	local function give(reward, qty, p)
		local flag2

		if state.scope ~= "player" or not state.userId then
			textLabel3.Text = "Pick one player first"
			textLabel3.TextColor3 = result4 or result3

			flag2 = false
		else
			flag2 = true
		end
		if not flag2 then
			return
		end

		textLabel3.Text = "Giving " .. p .. " …"
		textLabel3.TextColor3 = result4 or result3

		local data = ask("grant", { scope = "player", userId = state.userId, reward = reward, qty = qty })
		report(data, p .. ": ")

		if flag and reward == "power" and type(data) == "table" and data.ok then
			local player
			if state.scope == "player" and state.userId then
				player = Players:GetPlayerByUserId(state.userId)
			end
			local r2Seals = math.max(
				1,
				tonumber(if player then tonumber(player:GetAttribute("R2Seals")) or 1 else nil) or 1
			)
			if r2Seals < result12.Seals then
				local text2 = ("%s given. Throws still stop at world %d until world %d opens: use OPEN WORLDS below."):format(
					p,
					r2Seals,
					r2Seals + 1
				)
				textLabel3.Text = text2
				textLabel3.TextColor3 = result4 or result3
			end
		end

		if if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
			selectUser(tostring(state.userId))
		end
	end
	do
		local frame14 = box(frame13, 66)
		list(frame14, 10, true)
		local frame15 = new(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.new(1, -250, 1, 0), LayoutOrder = ord() },
			frame14
		)
		targetCard(frame15)
		local frame16 = new(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.new(0, 240, 1, 0), LayoutOrder = ord() },
			frame14
		)
		list(frame16, 6)
		local textBox4 = field(frame16, "Username / UserId", "", UDim2.new(1, 0, 0, 30))
		local frame17 = box(frame16, 30)
		list(frame17, 6, true)
		button(frame17, "Find", textColor5, UDim2.new(0.5, -3, 1, 0), function()
			local user = selectUser(textBox4.Text)
			if not user.ok then
				if user.ok then
					local text2 = (user.queued and "⏳ " or "✓ ") .. "Look up: " .. tostring(user.result or "Done")
					local textColor = if user.queued then result4 else textColor3
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor or result3
				else
					local text2 = "✗ " .. "Look up: " .. tostring(user.reason or "Failed")
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor4 or result3
				end
			end
		end)
		button(
			frame17,
			"Me",
			backgroundColor4,
			UDim2.new(0.5, -3, 1, 0),
			function() selectUser(tostring(LocalPlayer.UserId)) end
		)
	end
	local frame14 = box(frame13, 62)
	list(frame14, 8, true)
	local function tile(text2)
		local backgroundColor = backgroundColor3
		local udim = UDim2.new(0.25, -6, 1, 0)
		layoutOrder += 1

		local frame = new(
			"Frame",
			{ BackgroundColor3 = backgroundColor, Size = udim, LayoutOrder = layoutOrder },
			frame14
		)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)

		text(frame, text2, 13, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -18, 0, 16),
		})
		local textLabel = text(frame, "-", 20, color2, {
			Font = FredokaOne,
			Position = UDim2.fromOffset(12, 24),
			Size = UDim2.new(1, -18, 0, 28),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		return textLabel
	end
	local textLabel8 = tile("VOID ESSENCE")
	local textLabel9 = tile("POWER")
	local textLabel10 = tile("OPEN WORLDS")
	local textLabel11 = tile("CORRUPTED TRAINER")
	do
		local frame15 = box(frame13, 122)
		list(frame15, 10, true)
		local function stepper(text2, what, min, max, p, callback)
			local backgroundColor = backgroundColor3
			local udim = UDim2.new(0.5, -5, 1, 0)
			layoutOrder += 1

			local frame = new(
				"Frame",
				{ BackgroundColor3 = backgroundColor, Size = udim, LayoutOrder = layoutOrder },
				frame15
			)
			new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)

			text(frame, text2, 13, textColor2, {
				FontFace = font,
				Position = UDim2.fromOffset(14, 8),
				Size = UDim2.new(1, -28, 0, 16),
			})
			local value = min
			local textLabel = text(frame, "", 20, color2, {
				Font = FredokaOne,
				Position = UDim2.fromOffset(14, 28),
				Size = UDim2.new(1, -28, 0, 28),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local frame16 = new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 14, 1, -52),
				Size = UDim2.new(1, -28, 0, 40),
			}, frame)
			list(frame16, 6, true)
			local function draw()
				textLabel.Text = callback(value)
			end
			local function bump(x)
				value = math.clamp(value + x, min, max)
				textLabel.Text = callback(value)
			end
			button(frame16, "-", backgroundColor4, UDim2.new(0, 44, 1, 0), function()
				value = math.clamp(value + -1, min, max)
				textLabel.Text = callback(value)
			end)
			button(frame16, "+", backgroundColor4, UDim2.new(0, 44, 1, 0), function()
				value = math.clamp(value + 1, min, max)
				textLabel.Text = callback(value)
			end)
			button(frame16, "Max", backgroundColor4, UDim2.new(0, 52, 1, 0), function()
				value = math.clamp(value + max, min, max)
				textLabel.Text = callback(value)
			end)
			button(frame16, "Set", textColor3, UDim2.new(1, -158, 1, 0), function()
				local flag

				if state.scope ~= "player" or not state.userId then
					textLabel3.Text = "Pick one player first"
					textLabel3.TextColor3 = result4 or result3

					flag = false
				else
					flag = true
				end

				local flag2

				if not flag then
					flag2 = false
				elseif if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
					flag2 = true
				else
					textLabel3.Text = "That player isn't in this server"
					textLabel3.TextColor3 = result4 or result3

					flag2 = false
				end

				if not flag2 then
					return
				end
				local text3 = ("Set %s?"):format(text2:lower())
				local name = tostring(state.name)
				local attributeName, min2 = p, min

				local player
				if state.scope == "player" and state.userId then
					player = Players:GetPlayerByUserId(state.userId)
				end
				local text4 = ("%s: %s becomes %s. Nothing is charged, and lowering it takes progress away."):format(
					name,
					tostring(if player then tonumber(player:GetAttribute(attributeName)) or min2 else nil),
					tostring(value)
				)
				textLabel5.Text = text3
				textLabel6.Text = text4
				textButton4.Text = "Set"
				textButton4.BackgroundColor3 = textColor3
				v2 = function()
					task.spawn(function()
						textLabel3.Text = "Setting …"
						textLabel3.TextColor3 = result4 or result3

						local result = ask("r2set", { userId = state.userId, what = what, value = value })
						if result.ok then
							local text5 = (result.queued and "⏳ " or "✓ ") .. "" .. tostring(result.result or "Done")
							local textColor = if result.queued then result4 else textColor3
							textLabel3.Text = text5
							textLabel3.TextColor3 = textColor or result3
						else
							local text5 = "✗ " .. "" .. tostring(result.reason or "Failed")
							textLabel3.Text = text5
							textLabel3.TextColor3 = textColor4 or result3
						end

						if if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
							selectUser(tostring(state.userId))
						end
					end)
				end

				textButton3.Visible = true
			end)

			textLabel.Text = callback(value)

			table.insert(list5, function()
				local attributeName, min2 = p, min

				local player
				if state.scope == "player" and state.userId then
					player = Players:GetPlayerByUserId(state.userId)
				end
				local attribute = if player then tonumber(player:GetAttribute(attributeName)) or min2 else nil

				if attribute then
					value = math.clamp(attribute, min, max)
					textLabel.Text = callback(value)
				end
			end)
		end
		stepper("OPEN WORLDS", "Seals", 1, result12.Seals, "R2Seals", function(key): string
			local zone = ZoneConfig.Zones[key]
			return ("%d  •  up to %s"):format(
				key,
				if zone then Realm2Catalog.WorldName(zone.Id, 2, zone.DisplayName or zone.Id) else "World " .. key
			)
		end)
		stepper(
			"CORRUPTED TRAINER",
			"Trainer",
			0,
			#result12.Trainers,
			"CorruptedLevel",
			function(p)
				return p == 0 and "0  •  none yet" or ("%d  •  %s"):format(p, tostring(result12.TrainerName(p)))
			end
		)
	end
	do
		local frame15 = card(frame13, UDim2.new(1, 0, 0, 78))
		text(frame15, "GIVE VOID ESSENCE", 13, textColor2, {
			FontFace = font,
			Position = UDim2.fromOffset(14, 8),
			Size = UDim2.new(0.5, 0, 0, 16),
		})
		local frame16 = new("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 30),
			Size = UDim2.new(1, -28, 0, 38),
		}, frame15)
		list(frame16, 6, true)
		for _, value in ipairs({ 10_000, 1_000_000, 1_000_000_000, 1_000_000_000_000 }) do
			button(frame16, "+" .. short(value), backgroundColor4, UDim2.new(0, 72, 1, 0), function()
				task.spawn(
					give,
					"essence",
					value,
					(if result8 and type(value) == "number" then result8.Abbreviate(value) else tostring(value))
						.. " Void Essence"
				)
			end)
		end
		local textBox4 = field(frame16, "Amount, e.g. 2.5M", "", UDim2.new(1, -470, 1, 0))
		button(frame16, "Give", textColor3, UDim2.new(0, 60, 1, 0), function()
			local qty = parseQty(textBox4.Text)
			if not qty or qty < 1 then
				textLabel3.Text = "Type an amount like 500, 2.5M or 1Oc"
				textLabel3.TextColor3 = result4 or result3

				return
			end

			task.spawn(
				give,
				"essence",
				qty,
				(if result8 and type(qty) == "number" then result8.Abbreviate(qty) else tostring(qty))
					.. " Void Essence"
			)
		end)
		button(frame16, "Next world", textColor5, UDim2.new(0, 98, 1, 0), function()
			local flag

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Pick one player first"
				textLabel3.TextColor3 = result4 or result3

				flag = false
			else
				flag = true
			end

			local flag2

			if not flag then
				flag2 = false
			elseif if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
				flag2 = true
			else
				textLabel3.Text = "That player isn't in this server"
				textLabel3.TextColor3 = result4 or result3

				flag2 = false
			end

			if not flag2 then
				return
			end

			local player
			if state.scope == "player" and state.userId then
				player = Players:GetPlayerByUserId(state.userId)
			end
			local value = ((if player then tonumber(player:GetAttribute("R2Seals")) or 1 else nil) or 1) + 1

			if value > result12.Seals then
				textLabel3.Text = "Every world is already open"
				textLabel3.TextColor3 = result4 or result3

				return
			end
			local text2 = ("Open world %d?"):format(value)
			local name = tostring(state.name)
			local zone = ZoneConfig.Zones[value]
			local text3 = ("%s gets %s right away, without the Power and Void Essence it needs."):format(
				name,
				if zone then Realm2Catalog.WorldName(zone.Id, 2, zone.DisplayName or zone.Id) else "World " .. value
			)
			textLabel5.Text = text2
			textLabel6.Text = text3
			textButton4.Text = "Open"
			textButton4.BackgroundColor3 = textColor5
			v2 = function()
				task.spawn(function()
					textLabel3.Text = "Setting …"
					textLabel3.TextColor3 = result4 or result3

					local result = ask("r2set", { userId = state.userId, what = "Seals", value = value })
					if result.ok then
						local text4 = (result.queued and "⏳ " or "✓ ") .. "" .. tostring(result.result or "Done")
						local textColor = if result.queued then result4 else textColor3
						textLabel3.Text = text4
						textLabel3.TextColor3 = textColor or result3
					else
						local text4 = "✗ " .. "" .. tostring(result.reason or "Failed")
						textLabel3.Text = text4
						textLabel3.TextColor3 = textColor4 or result3
					end

					if if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil then
						selectUser(tostring(state.userId))
					end
				end)
			end

			textButton3.Visible = true
		end)
	end
	local frame15 = card(frame13, UDim2.new(1, 0, 0, 78))
	text(frame15, "CORRUPTED SPEARS AND CREATURES", 13, textColor2, {
		FontFace = font,
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 16),
	})
	local frame16 = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 30),
		Size = UDim2.new(1, -28, 0, 38),
	}, frame15)
	list(frame16, 6, true)
	local corruptedList = SpearCatalog.CorruptedList or {}
	local v6 = 1
	local guiObject
	local function drawSpear()
		local corrupted = corruptedList[v6]
		guiObject.Text = if corrupted then corrupted.DisplayName or corrupted.Id else "No corrupted spears"
	end
	button(frame16, "<", backgroundColor4, UDim2.new(0, 38, 1, 0), function()
		v6 = (v6 - 2) % math.max(1, #corruptedList) + 1
		local corrupted = corruptedList[v6]
		guiObject.Text = if corrupted then corrupted.DisplayName or corrupted.Id else "No corrupted spears"
	end)
	guiObject = new("TextLabel", {
		Size = UDim2.new(1, -404, 1, 0),
		BackgroundColor3 = backgroundColor4,
		Text = "",
		Font = FredokaOne,
		TextSize = 17,
		TextColor3 = color2,
		LayoutOrder = ord(),
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, frame16)
	corner(guiObject, 9)
	button(frame16, ">", backgroundColor4, UDim2.new(0, 38, 1, 0), function()
		v6 = v6 % math.max(1, #corruptedList) + 1
		local corrupted = corruptedList[v6]
		guiObject.Text = if corrupted then corrupted.DisplayName or corrupted.Id else "No corrupted spears"
	end)
	button(frame16, "Give spear", textColor3, UDim2.new(0, 120, 1, 0), function()
		local flag = false
		local corrupted = corruptedList[v6]
		if corrupted then
			local flag2

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Pick one player first"
				textLabel3.TextColor3 = result4 or result3

				flag2 = false
			else
				flag2 = true
			end
			if flag2 then
				flag = true
			end
		end

		if not flag then
			return
		end
		local text2 = "Give " .. (corrupted.DisplayName or corrupted.Id) .. "?"
		local text3 = ("%s keeps it for good, without paying Void Essence or needing world %s."):format(
			tostring(state.name),
			tostring(corrupted.Seal or "?")
		)
		textLabel5.Text = text2
		textLabel6.Text = text3
		textButton4.Text = "Give"
		textButton4.BackgroundColor3 = textColor3
		v2 = function()
			task.spawn(give, "spear:" .. corrupted.Id, 1, corrupted.DisplayName or corrupted.Id)
		end

		textButton3.Visible = true
	end)
	button(frame16, "Give a creature…", textColor5, UDim2.new(0, 178, 1, 0), function()
		fn4(2, "Creatures")
	end)
	drawSpear()
	table.insert(list4, function()
		local player = if state.scope == "player" and state.userId then Players:GetPlayerByUserId(state.userId) else nil

		local textLabel = textLabel8
		local text2

		if player then
			local player2
			if state.scope == "player" and state.userId then
				player2 = Players:GetPlayerByUserId(state.userId)
			end
			local essence = if player2 then tonumber(player2:GetAttribute("Essence")) or 0 else nil
			text2 = "◆"
				.. (if result8 and type(essence) == "number" then result8.Abbreviate(essence) else tostring(essence))
		else
			text2 = "-"
		end
		textLabel.Text = text2
		local textLabel12 = textLabel9
		local text3

		if player then
			local player2
			if state.scope == "player" and state.userId then
				player2 = Players:GetPlayerByUserId(state.userId)
			end
			local power = if player2 then tonumber(player2:GetAttribute("Power")) or 0 else nil
			text3 = if result8 and type(power) == "number" then result8.Abbreviate(power) else tostring(power)
		else
			text3 = "-"
		end
		textLabel12.Text = text3
		local textLabel13 = textLabel10
		local text4

		if player then
			local player2
			if state.scope == "player" and state.userId then
				player2 = Players:GetPlayerByUserId(state.userId)
			end
			text4 = ("%d / %d"):format(
				if player2 then tonumber(player2:GetAttribute("R2Seals")) or 1 else nil,
				result12.Seals
			)
		else
			text4 = "-"
		end
		textLabel13.Text = text4
		local textLabel14 = textLabel11
		local text5

		if player then
			local player2
			if state.scope == "player" and state.userId then
				player2 = Players:GetPlayerByUserId(state.userId)
			end
			text5 = ("Lv %d / %d"):format(
				if player2 then tonumber(player2:GetAttribute("CorruptedLevel")) or 0 else nil,
				#result12.Trainers
			)
		else
			text5 = "-"
		end
		textLabel14.Text = text5
	end)

	functions["Realm II"] = function()
		if state.scope == "player" and not state.userId then
			selectUser(tostring(LocalPlayer.UserId))
			return
		end

		for _, item in ipairs(list5) do
			item()
		end
	end
end

do
	local fn5

	local frame13 = page("Moderation", "🛡")
	local frame14 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -6, 1, 0) }, frame13)
	list(frame14, 8)
	local frame15 = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.5, -6, 1, 0),
	}, frame13)
	list(frame15, 6)
	do
		local frame16 = box(frame14, 34)
		list(frame16, 6, true)
		local textBox4 = field(frame16, "Username / UserId", "", UDim2.new(1, -86, 1, 0))
		button(frame16, "Find", textColor5, UDim2.new(0, 80, 1, 0), function()
			local user = selectUser(textBox4.Text)
			if not user.ok then
				if user.ok then
					local text2 = (user.queued and "⏳ " or "✓ ") .. "Look up: " .. tostring(user.result or "Done")
					local textColor = if user.queued then result4 else textColor3
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor or result3
				else
					local text2 = "✗ " .. "Look up: " .. tostring(user.reason or "Failed")
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor4 or result3
				end
			end
		end)
	end
	targetCard(frame14)
	do
		local textBox4 = field(frame14, "Reason (shown to the player)", "", UDim2.new(1, 0, 0, 34))
		local textBox5 = field(frame14, "60", "60", UDim2.new(1, 0, 0, 34), "min")
		text(frame14, "Ban length in minutes. 0 = permanent.", 12, result3, {
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 16),
		})
		local function need(): boolean
			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Select one player first"
				textLabel3.TextColor3 = result4 or result3

				return false
			end
			return true
		end
		local frame16 = box(frame14, 38)
		list(frame16, 6, true)
		button(frame16, "Kick", result4, UDim2.new(1 / 3, -4, 1, 0), function()
			local flag

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Select one player first"
				textLabel3.TextColor3 = result4 or result3

				flag = false
			else
				flag = true
			end
			if not flag then
				return
			end
			task.spawn(function()
				local result = ask("kick", { userId = state.userId, reason = textBox4.Text })
				if result.ok then
					local text2 = (result.queued and "⏳ " or "✓ ") .. "Kick: " .. tostring(result.result or "Done")
					local textColor = if result.queued then result4 else textColor3
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor or result3
				else
					local text2 = "✗ " .. "Kick: " .. tostring(result.reason or "Failed")
					textLabel3.Text = text2
					textLabel3.TextColor3 = textColor4 or result3
				end
			end)
		end, true)
		button(frame16, "Ban…", textColor4, UDim2.new(1 / 3, -4, 1, 0), function()
			local flag

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Select one player first"
				textLabel3.TextColor3 = result4 or result3

				flag = false
			else
				flag = true
			end
			if not flag then
				return
			end
			local minutes = tonumber(textBox5.Text) or 0
			local text2 = "Ban " .. tostring(state.name) .. "?"
			local text3 = (minutes <= 0 and "PERMANENT ban" or ("Ban for %d minutes"):format(minutes))
				.. " from every server. Reason: " .. (if textBox4.Text ~= "" then textBox4.Text else "(none)")
			textLabel5.Text = text2
			textLabel6.Text = text3
			textButton4.Text = "Ban"
			textButton4.BackgroundColor3 = textColor4
			v2 = function()
				task.spawn(function()
					local result = ask("ban", { userId = state.userId, minutes = minutes, reason = textBox4.Text })
					if result.ok then
						local text4 = (result.queued and "⏳ " or "✓ ") .. "Ban: " .. tostring(result.result or "Done")
						local textColor = if result.queued then result4 else textColor3
						textLabel3.Text = text4
						textLabel3.TextColor3 = textColor or result3
					else
						local text4 = "✗ " .. "Ban: " .. tostring(result.reason or "Failed")
						textLabel3.Text = text4
						textLabel3.TextColor3 = textColor4 or result3
					end

					fn5()
				end)
			end

			textButton3.Visible = true
		end)
		button(frame16, "Unban…", textColor3, UDim2.new(1 / 3, -4, 1, 0), function()
			local flag

			if state.scope ~= "player" or not state.userId then
				textLabel3.Text = "Select one player first"
				textLabel3.TextColor3 = result4 or result3

				flag = false
			else
				flag = true
			end
			if not flag then
				return
			end

			textLabel5.Text = "Unban " .. tostring(state.name) .. "?"
			textLabel6.Text = "Lifts their ban in every server."
			textButton4.Text = "Unban"
			textButton4.BackgroundColor3 = textColor3
			v2 = function()
				task.spawn(function()
					local result = ask("unban", { userId = state.userId })
					if result.ok then
						local text2 = (result.queued and "⏳ " or "✓ ") .. "Unban: " .. tostring(result.result or "Done")
						local textColor = if result.queued then result4 else textColor3
						textLabel3.Text = text2
						textLabel3.TextColor3 = textColor or result3
					else
						local text2 = "✗ " .. "Unban: " .. tostring(result.reason or "Failed")
						textLabel3.Text = text2
						textLabel3.TextColor3 = textColor4 or result3
					end

					fn5()
				end)
			end

			textButton3.Visible = true
		end, true)
	end
	text(frame15, "ACTIVE BANS", 12, result3, { FontFace = font, LayoutOrder = ord(), Size = UDim2.new(1, 0, 0, 16) })
	do
		local scrollingFrame3 = scrollList(frame15, 170)
		text(frame15, "HISTORY  •  newest first", 12, result3, {
			FontFace = font,
			LayoutOrder = ord(),
			Size = UDim2.new(1, 0, 0, 16),
		})
		local scrollingFrame4 = scrollList(frame15, 304)
		fn5 = function()
			for _, guiObject in ipairs(scrollingFrame3:GetChildren()) do
				if guiObject:IsA("Frame") or guiObject:IsA("TextLabel") then guiObject:Destroy() end
			end
			local result = ask("bans", {})
			if not result.ok then
				text(scrollingFrame3, "Couldn't load bans: " .. tostring(result.reason), 13, textColor4)
				return
			end
			if #result.bans == 0 then
				text(scrollingFrame3, "  No active bans", 13, result3)
				return
			end
			for layoutOrder, ban in ipairs(result.bans) do
				local frame = new("Frame", {
					BackgroundColor3 = backgroundColor4,
					Size = UDim2.new(1, 0, 0, 40),
					LayoutOrder = layoutOrder,
				}, scrollingFrame3)
				new("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)

				local v = ban.Until == 0 and "permanent" or os.date("until %d %b %H:%M", ban.Until)
				text(frame, ("%s • %s"):format(tostring(ban.Name), v), 13, textColor, {
					FontFace = font,
					Position = UDim2.fromOffset(8, 3),
					Size = UDim2.new(1, -86, 0, 18),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				text(frame, tostring(ban.Reason or ""), 11, result3, {
					Position = UDim2.fromOffset(8, 21),
					Size = UDim2.new(1, -86, 0, 14),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				local textButton = new("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(70, 28), Text = "Unban", FontFace = font,
					TextSize = 13,
					TextColor3 = textColor3, BackgroundColor3 = backgroundColor,
				}, frame)

				new("UICorner", { CornerRadius = UDim.new(0, 6) }, textButton)

				textButton.Activated:Connect(function()
					textLabel5.Text = "Unban " .. tostring(ban.Name) .. "?"
					textLabel6.Text = "Lifts their ban in every server."
					textButton4.Text = "Unban"
					textButton4.BackgroundColor3 = textColor3
					v2 = function()
						task.spawn(function()
							local result = ask("unban", { userId = ban.UserId })
							if result.ok then
								local text2 = (result.queued and "⏳ " or "✓ ") .. "Unban: "
									.. tostring(result.result or "Done")
								local textColor = if result.queued then result4 else textColor3
								textLabel3.Text = text2
								textLabel3.TextColor3 = textColor or result3
							else
								local text2 = "✗ " .. "Unban: " .. tostring(result.reason or "Failed")
								textLabel3.Text = text2
								textLabel3.TextColor3 = textColor4 or result3
							end

							fn5()
						end)
					end

					textButton3.Visible = true
				end)
			end
		end
		local byAct = { r2set = "set", grant = "gift", deliver = "delivered" }
		local function plain(options)
			local match, match2 = tostring(options.d or ""):match("^(%S+) x(.+)$")
			local name = match and namesById[match]
			local v

			if name then
				local text2

				if tonumber(match2) and tonumber(match2) ~= 1 then
					local number = tonumber(match2)
					text2 = "  x"
						.. (if result8 and type(number) == "number" then result8.Abbreviate(number) else tostring(number))
				else
					text2 = ""
				end
				v = name .. text2
			else
				v = tostring(options.d or "")
			end
			return v
		end
		local function fn6()
			for _, label in ipairs(scrollingFrame4:GetChildren()) do
				if label:IsA("TextLabel") then label:Destroy() end
			end
			local history = ask("history", {})
			local log = history.log or {}
			if #log == 0 then
				text(scrollingFrame4, "  No actions yet", 13, result3)
				return
			end
			for layoutOrder, options in ipairs(log) do
				if layoutOrder > 40 then
					break
				end
				local text2 = ("%s  %s  %s%s  → %s"):format(
					os.date("%d %b %H:%M", options.at or 0),
					byAct[options.act] or tostring(options.act),
					tostring(options.tn or options.t or ""),
					if options.d then " • " .. plain(options) else "",
					tostring(options.res)
				)
				text(scrollingFrame4, text2, 12, if tostring(options.res):find("fail") then textColor4 else result3, {
					LayoutOrder = layoutOrder,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 30),
				})
			end
		end
		function functions.Moderation()
			for _, item in ipairs(list5) do
				item()
			end

			fn5()
			fn6()
		end
	end
end

do
	local frame13 = page("Security", "🔎")
	text(frame13, "WHAT THE GAME NOTICED  •  newest first", 12, result3, {
		FontFace = font,
		Size = UDim2.new(1, -220, 0, 16),
	})
	text(
		frame13,
		"One line alone can be lag. Several different ones, or a high number, are worth a look.",
		12,
		result3,
		{ Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, -120, 0, 16) }
	)
	local frame14 = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 1, -42),
	}, frame13)
	local scrollingFrame3 = scrollList(frame14, 484)
	local dict2 = {
		decoy = "Tried a hidden cheat trap",
		flood = "Spammed the server",
		copy = "Copied animal",
		meter = "PERFECT every time",
		power = "Power too fast",
		speed = "Runs too fast",
		teleport = "Teleports",
	}
	local dict3 = {
		decoy = textColor4,
		flood = textColor4,
		copy = textColor4,
		meter = result4,
		power = result4,
		speed = result4,
		teleport = result4,
	}

	local function callback(clear, name)
		local result = ask("guard", { clear = clear, name = name })
		for _, guiObject in ipairs(scrollingFrame3:GetChildren()) do
			if guiObject:IsA("Frame") or guiObject:IsA("TextLabel") then guiObject:Destroy() end
		end
		if not result.ok then
			text(scrollingFrame3, "Couldn't load the list: " .. tostring(result.reason), 13, textColor4)
			return
		end
		if #(result.list or {}) == 0 then
			text(scrollingFrame3, "  Nobody so far", 14, result3, { Size = UDim2.new(1, 0, 0, 30) })
			return
		end
		for layoutOrder, item in ipairs(result.list) do
			if layoutOrder > 60 then
				break
			end
			local frame = new("Frame", {
				BackgroundColor3 = backgroundColor4,
				Size = UDim2.new(1, 0, 0, 58),
				LayoutOrder = layoutOrder,
			}, scrollingFrame3)
			new("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)

			local score = tonumber(item.Score) or 0
			local frame15 = new("Frame", {
				BackgroundColor3 = if score >= 12 then textColor4 elseif score >= 5 then result4 else result3,
				Position = UDim2.fromOffset(8, 9),
				Size = UDim2.fromOffset(6, 40),
				BorderSizePixel = 0,
			}, frame)
			new("UICorner", { CornerRadius = UDim.new(0, 3) }, frame15)

			text(frame, tostring(item.Name or item.UserId), 15, textColor, {
				FontFace = font,
				Position = UDim2.fromOffset(24, 5),
				Size = UDim2.new(0.5, -24, 0, 20),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			text(
				frame,
				os.date("%d %b %H:%M", item.At or 0) .. "  •  Realm " .. (item.Realm == 2 and "II" or "I"),
				12,
				result3,
				{
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -170, 0, 6),
					Size = UDim2.fromOffset(150, 18),
					TextXAlignment = Enum.TextXAlignment.Right,
				}
			)
			local list6 = {}
			for k, kind in pairs(item.Kinds or {}) do
				table.insert(list6, { k, kind })
			end
			table.sort(
				list6,
				function(a, b)
					return dict3[a[1]] == textColor4 and dict3[b[1]] ~= textColor4
						or dict3[a[1]] == dict3[b[1]] and a[1] < b[1]
				end
			)
			local texts = {}
			for _, item2 in ipairs(list6) do
				table.insert(
					texts,
					('<font color="#%s">%s%s</font>'):format(
						(dict3[item2[1]] or result3):ToHex(),
						dict2[item2[1]] or item2[1],
						if (tonumber(item2[2]) or 1) > 1 then " x" .. item2[2] else ""
					)
				)
			end
			text(
				frame,
				table.concat(texts, "  •  ") .. (if item.Detail then "  (" .. tostring(item.Detail) .. ")" else ""),
				12,
				result3,
				{
					RichText = true,
					Position = UDim2.fromOffset(24, 27),
					Size = UDim2.new(1, -190, 0, 26),
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top,
				}
			)
			local function b(text2, xOffset, textColor, onActivated)
				local textButton = new("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, xOffset, 0.5, 0),
					Size = UDim2.fromOffset(72, 34),
					Text = text2,
					FontFace = font,
					TextSize = 13,
					TextColor3 = textColor,
					BackgroundColor3 = backgroundColor,
				}, frame)

				new("UICorner", { CornerRadius = UDim.new(0, 6) }, textButton)

				textButton.Activated:Connect(onActivated)
			end
			b("Look", -84, textColor5, function()
				task.spawn(function()
					local user = selectUser(tostring(item.UserId))
					if user.ok then
						fn("Moderation")
					elseif user.ok then
						local text2 = (user.queued and "⏳ " or "✓ ") .. "Look up: " .. tostring(user.result or "Done")
						local textColor = if user.queued then result4 else textColor3
						textLabel3.Text = text2
						textLabel3.TextColor3 = textColor or result3
					else
						local text2 = "✗ " .. "Look up: " .. tostring(user.reason or "Failed")
						textLabel3.Text = text2
						textLabel3.TextColor3 = textColor4 or result3
					end
				end)
			end)
			b("It's fine", -6, textColor3, function() task.spawn(callback, item.UserId, item.Name) end)
		end
	end
	function functions.Security()
		callback()
	end
end

do
	local feedbackAdmin = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FeedbackAdmin", 30)
	local backgroundColors = {
		Bugs = fromRGB(240, 96, 84),
		Reports = fromRGB(246, 176, 56),
		Feedback = fromRGB(104, 206, 84),
	}
	local texts = { Bugs = "BUG", Reports = "REPORT", Feedback = "IDEA" }
	local backgroundColors2 = { new = textColor5, read = fromRGB(104, 110, 140), resolved = textColor3 }
	local texts2 = { new = "NEW", read = "READ", resolved = "DONE" }
	local backgroundColor6 = fromRGB(112, 118, 146)
	local result12 = fromRGB(150, 70, 230)
	local bySp = {
		mash = "Keyboard smashing", ["repeat"] = "The same letters over and over", symbols = "No words in it", empty = "Empty", censored = "Roblox's text filter hid all of it",
		ad = "Looks like an advert",
		again = "The same message again", marked = "You put it here",
	}
	local frame13 = page("Inbox", "✉")
	local function fask(a, b)
		if not feedbackAdmin then return { ok = false, reason = "Feedback system not loaded" } end
		for _ = 1, 3 do
			local success, result = pcall(function() return feedbackAdmin:InvokeServer(a, b) end)
			if not success or type(result) ~= "table" then
				return { ok = false, reason = "No answer from the server" }
			end
			if result.ok or result.reason ~= "Slow down" then return result end
			task.wait(0.15)
		end
		return { ok = false, reason = "Slow down" }
	end
	local state2 = { tab = "all", cat = nil, st = "new", q = "" }
	local list6 = {}
	local v6
	local v7 = 0
	local counts
	local valuesByKey = {}
	local count2 = 0
	local v8 = false
	local fn5, fn6
	local v9

	local frame14 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40) }, frame13)
	list(frame14, 8, true)
	local list7 = {
		{ "all", "All", textColor5 },
		{ "r1", "Realm I", fromRGB(66, 168, 60) },
		{ "r2", "Realm II", result12 },
		{ "comp", "Replies", fromRGB(222, 66, 128) },
		{ "spam", "Filtered", backgroundColor6 },
	}
	local dict2 = {}
	for layoutOrder2, item in ipairs(list7) do
		local b = button(frame14, item[2], backgroundColor4, UDim2.new(0.2, -7, 1, 0), nil)
		b.TextSize = 15
		b.LayoutOrder = layoutOrder2
		local badge = new("TextLabel", {
			Name = "New", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(30, 20), BackgroundColor3 = textColor4,
			Text = "", FontFace = font, TextSize = 13,
			TextColor3 = color2, Visible = false, ZIndex = 5,
		}, b)
		corner(badge, 10)
		stroke(badge, color, 2)
		dict2[item[1]] = { b = b, badge = badge, color = item[3], name = item[2] }
	end

	local frame15 = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 50),
		Size = UDim2.new(1, 0, 0, 34),
	}, frame13)
	local textBox4 = field(frame15, "🔍  Search words or a name", "", UDim2.new(0.44, -6, 1, 0))
	do
		local frame16 = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.56, -6, 1, 0),
		}, frame15)
		list(frame16, 6, true)
		local textButtons3 = {}
		for layoutOrder2, v10 in ipairs({
			{ "", "All" },
			{ "Bugs", "Bugs" },
			{ "Reports", "Reports" },
			{ "Feedback", "Ideas" },
		}) do
			local textButton5 = button(frame16, v10[2], backgroundColor4, UDim2.new(0.25, -5, 1, 0), nil)
			textButton5.TextSize = 14
			textButton5.LayoutOrder = layoutOrder2
			textButtons3[v10[1]] = textButton5
		end

		local frame17 = new("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 94),
			Size = UDim2.new(0.44, -6, 1, -94),
		}, frame13)
		list(frame17, 8)
		local frame18 = new(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 1 },
			frame17
		)
		list(frame18, 5, true)
		local textButtons4 = {}
		for layoutOrder2, v10 in ipairs({ { "new", "New" }, { "", "All" }, { "resolved", "Done" } }) do
			local textButton5 = button(frame18, v10[2], backgroundColor4, UDim2.new(0.22, -3, 1, 0), nil)
			textButton5.TextSize = 14
			textButton5.LayoutOrder = layoutOrder2
			textButtons4[v10[1]] = textButton5
		end
		local textButton5 = button(frame18, "Read all", result3, UDim2.new(0.34, -6, 1, 0), nil, true)
		textButton5.TextSize = 14
		textButton5.LayoutOrder = 9
		local scrollingFrame3 = scrollList(frame17, 400)
		scrollingFrame3.LayoutOrder = 2

		local frame19 = new("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 94),
			Size = UDim2.new(0.56, -6, 1, -94),
			BackgroundColor3 = backgroundColor3,
		}, frame13)
		corner(frame19, 12)
		stroke(frame19, color, 2)
		pad(frame19, 14, 14, 12, 12)
		local textLabel8 = text(frame19, "Pick a message", 20, color2, {
			FontFace = font,
			Size = UDim2.new(1, -60, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		do
			local function pill(xOffset, xOffset2)
				local textLabel = text(frame19, "", 13, color2, {
					FontFace = font,
					TextXAlignment = Enum.TextXAlignment.Center,
					BackgroundTransparency = 0,
					Size = UDim2.fromOffset(xOffset, 20),
					Position = UDim2.fromOffset(xOffset2, 32),
					Visible = false,
				})

				new("UICorner", { CornerRadius = UDim.new(0, 6) }, textLabel)

				return textLabel
			end
			local textLabel9 = pill(70, 0)
			local textLabel10 = pill(78, 76)
			local textLabel11 = pill(150, 160)
			local textLabel12 = pill(56, 0)
			textLabel12.AnchorPoint = Vector2.new(1, 0)
			textLabel12.Position = UDim2.new(1, 0, 0, 2)
			local textLabel13 = text(frame19, "", 13, result3, {
				Position = UDim2.fromOffset(0, 60),
				Size = UDim2.new(1, 0, 0, 54),
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				RichText = true,
			})
			local scrollingFrame4 = new("ScrollingFrame", {
				Position = UDim2.fromOffset(0, 118), Size = UDim2.new(1, 0, 1, -170), BackgroundColor3 = backgroundColor4, BorderSizePixel = 0,
				ScrollBarThickness = 5,
				ScrollBarImageColor3 = color, CanvasSize = UDim2.new(),
			}, frame19)
			corner(scrollingFrame4, 8)
			pad(scrollingFrame4, 10, 12, 8, 8)

			local textBox5 = new("TextBox", {
				BackgroundTransparency = 1, FontFace = font2, Text = "", TextSize = 18, TextColor3 = textColor, TextEditable = false, ClearTextOnFocus = false,
				MultiLine = true, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -10, 0, 20),
			}, scrollingFrame4)

			do
				local function fitMsg()
					local scale = math.max(0.05, uiScale.Scale)
					local xOffset = math.max(60, scrollingFrame4.AbsoluteSize.X / scale - 22 - 10 - 8)
					local getTextBoundsParams = Instance.new("GetTextBoundsParams")
					getTextBoundsParams.Text, getTextBoundsParams.Font, getTextBoundsParams.Size, getTextBoundsParams.Width = textBox5.Text, textBox5.FontFace, textBox5.TextSize, xOffset * 0.94
					local success, result = pcall(function()
						return game:GetService("TextService"):GetTextBoundsAsync(getTextBoundsParams)
					end)
					local v = if success then result.Y else #textBox5.Text / 24 * 22
					textBox5.Size = UDim2.fromOffset(xOffset, v * 1.08 + 10)
					scrollingFrame4.CanvasSize = UDim2.fromOffset(0, v * 1.08 + 34)
					scrollingFrame4.CanvasPosition = Vector2.zero
				end
				textBox5:GetPropertyChangedSignal("Text"):Connect(function() task.defer(fitMsg) end)
				scrollingFrame4:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					task.defer(fitMsg)
				end)
			end
			scrollingFrame4.VerticalScrollBarInset = Enum.ScrollBarInset.Always
			local frame20 = new("Frame", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 40),
				Visible = false,
			}, frame19)
			list(frame20, 7, true)
			local textButton6 = button(frame20, "Done", textColor3, UDim2.new(0.4, -5, 1, 0), nil)
			local textButton7 = button(frame20, "Unread", backgroundColor4, UDim2.new(0.28, -5, 1, 0), nil)
			local textButton8 = button(frame20, "Spam", backgroundColor6, UDim2.new(0.32, -5, 1, 0), nil)

			do
				local function fitPage()
					local yOffset = math.clamp(
						scrollingFrame.AbsoluteSize.Y / math.max(0.05, uiScale.Scale) - 10,
						300,
						530
					)
					local flag = yOffset < 470
					frame13.Size = UDim2.new(1, 0, 0, yOffset)
					scrollingFrame3.Size = UDim2.new(1, 0, 0, yOffset - 94 - 36)
					textLabel13.Visible = not flag
					scrollingFrame4.Position = UDim2.fromOffset(0, if flag then 58 else 118)
					scrollingFrame4.Size = UDim2.new(1, 0, 1, if flag then -106 else -170)
				end
				scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					task.defer(fitPage)
				end)
				frame13:GetPropertyChangedSignal("Visible"):Connect(function()
					scrollingFrame.ScrollingEnabled = not frame13.Visible
					fitPage()
				end)
				fitPage()
			end
			do
				local function ago(time)
					local elapsed = math.max(0, os.time() - (tonumber(time) or 0))
					if elapsed < 60 then
						return "now"
					elseif elapsed < 3600 then
						return (("%d min"):format(elapsed // 60))
					elseif elapsed < 86400 then
						return (("%d h"):format(elapsed // 3600))
					elseif elapsed < 604800 then
						return (("%d d"):format(elapsed // 86400))
					end
					return os.date("!%d %b", time)
				end
				local function setTops()
					for tab, v in pairs(dict2) do
						local count = counts and counts[tab]
						v.b.BackgroundColor3 = if state2.tab == tab then v.color else backgroundColor4
						local v10 = if count then count[1] else 0
						v.badge.Visible = v10 > 0 and tab ~= "spam"
						v.badge.Text = v10 > 999 and "999+" or tostring(v10)
						v.badge.Size = UDim2.fromOffset(if v10 > 99 then 40 else 30, 20)
						v.b.Text = if tab == "spam" and count and count[2] > 0
							then ("%s (%d)"):format(v.name, count[2])
							else v.name
					end
					for k, textButton in pairs(textButtons3) do
						if (state2.cat or "") == k then
							textButton.BackgroundColor3 = backgroundColors[k] or textColor5
						else
							textButton.BackgroundColor3 = backgroundColor4
						end
					end
					for k, textButton in pairs(textButtons4) do
						textButton.BackgroundColor3 = if (state2.st or "") == k then textColor5 else backgroundColor4
					end
					local v = if counts then counts.all[1] else 0
					local inbox = textButtonsByName.Inbox
					if inbox then
						inbox.Label.Text = if v > 0 then ("Inbox  (%d)"):format(v) else "Inbox"
					end
				end
				local function fn7()
					local v = v6
					frame20.Visible = v ~= nil
					for _, guiObject in ipairs({ textLabel9, textLabel10, textLabel12 }) do
						guiObject.Visible = v ~= nil
					end
					textLabel11.Visible = v ~= nil and (v.sp ~= nil or v.lang ~= nil)
					if not v and state2.tab == "comp" then
						local list8 = v9 and v9.list or {}
						textLabel8.Text = not v9 and "Loading …"
							or #list8 == 0 and "Nobody has pressed THANK YOU yet"
							or ("Got it: %d%s player%s"):format(
								#list8,
								v9.more and "+" or "",
								#list8 == 1 and "" or "s"
							)
						textLabel13.Text = #list8 > 0
							and "Everybody who pressed THANK YOU on a compensation card, newest first.\nPick a message on the left to read it."
							or ""
						local texts3 = {}
						for _, item in ipairs(list8) do
							table.insert(texts3, ("%s   (%s)"):format(item.n, ago(item.t)))
						end
						textBox5.Text = table.concat(texts3, "\n")
						return
					end
					if not v then
						textLabel8.Text = "Pick a message"
						textLabel13.Text = ""
						textBox5.Text = ""
						return
					end
					textLabel8.Text = tostring(v.n or "?")
					local text2 = texts[v.cat] or "?"
					local backgroundColor = backgroundColors[v.cat] or backgroundColor4
					textLabel9.Text = text2
					textLabel9.BackgroundColor3 = backgroundColor
					if v.re then
						textLabel9.Text, textLabel9.BackgroundColor3 = "REPLY", dict2.comp.color
					end
					textLabel10.Text = v.r == 1 and "REALM I" or v.r == 2 and "REALM II" or "REALM ?"
					if v.r == 1 then
						textLabel10.BackgroundColor3 = dict2.r1.color
					elseif v.r == 2 then
						textLabel10.BackgroundColor3 = result12
					else
						textLabel10.BackgroundColor3 = backgroundColor6
					end
					local text3 = texts2[v.st] or ""
					local backgroundColor7 = backgroundColors2[v.st] or backgroundColor4
					textLabel12.Text = text3
					textLabel12.BackgroundColor3 = backgroundColor7
					if v.sp then
						textLabel11.Text, textLabel11.BackgroundColor3 = "FILTERED", textColor4
						textLabel11.Size = UDim2.fromOffset(84, 20)
					elseif v.lang then
						textLabel11.Text = v.lang == "Other" and "NOT ENGLISH" or v.lang:upper()
						textLabel11.BackgroundColor3 = backgroundColor6
						textLabel11.Size = UDim2.fromOffset(108, 20)
					end
					local texts3 = {
						("%s  •  %s UTC  •  UserId %s"):format(
							if os.time() - (v.t or 0) < 60 then "just now" elseif os.time() - (v.t or 0) < 604800 then ago(v.t) .. " ago" else os.date("!%Y", v.t),
							os.date("!%d %b %H:%M", v.t or 0),
							tostring(v.u)
						),
						("World %s%s  •  version %s  •  server %s"):format(
							tostring(v.w or "?"),
							if v.wn then " (" .. v.wn .. ")" else "",
							tostring(v.pv or "?"),
							tostring(v.job or "?")
						),
					}
					if v.sp then
						table.insert(
							texts3,
							('<font color="#FF9A9A">Filtered: %s</font>'):format(bySp[v.sp] or tostring(v.sp))
						)
					elseif v.cat == "Reports" then
						table.insert(
							texts3,
							if type(v.rt) == "table" then ("Reported player: <b>%s</b> (UserId %s)"):format(
								tostring(v.rt.n),
								tostring(v.rt.u)
							) else "No player named"
						)
					end
					if v.re then
						table.insert(
							texts3,
							('<font color="#FF9CC8">Got his compensation: <b>%s</b></font>'):format((tostring(v.re.t or ""):gsub("[<>&]", "")))
						)
					end
					textLabel13.Text = table.concat(texts3, "\n")
					textBox5.Text = (if not textLabel13.Visible and v.re then "Compensation: " .. tostring(v.re.t) .. "\n\n" else "")
						.. (if not textLabel13.Visible and v.cat == "Reports" and type(v.rt) == "table" then "Reported player: " .. tostring(v.rt.n) .. "\n\n" else "")
						.. tostring(v.msg or "")
					textButton6.Text = v.st == "resolved" and "Open again" or "Done"
					textButton6.BackgroundColor3 = if v.st == "resolved" then result4 else textColor3
					textButton7.Visible = v.st ~= "new"
					textButton8.Text = v.sp and "Not spam" or "Spam"
					textButton8.BackgroundColor3 = if v.sp then textColor3 else backgroundColor6
				end
				local function patchItem(item)
					if not item then return end
					for i, item2 in ipairs(list6) do
						if item2.id == item.id then list6[i] = item end
					end
					if v6 and v6.id == item.id then v6 = item end
					if valuesByKey[item.id] then valuesByKey[item.id] = item end
				end
				do
					local function send2(kind: string, p, text2)
						task.spawn(function()
							local v = v6
							local result = fask(kind, p)
							if not result.ok then
								textLabel3.Text = "Inbox: " .. tostring(result.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end
							counts = result.counts or counts
							patchItem(result.item)
							if kind == "SetSpam" and v then
								for index, item in ipairs(list6) do
									if item.id == v.id then
										table.remove(list6, index)
										v7 = math.max(0, v7 - 1)
										break
									end
								end

								valuesByKey[v.id] = nil
								if v6 and v6.id == v.id then v6 = nil end
							end
							if text2 then
								textLabel3.Text = text2
								textLabel3.TextColor3 = textColor3 or result3
							end

							setTops()
							fn5()
							fn7()
						end)
					end
				end

				do
					local function open(data)
						v6 = data
						fn5()
						fn7()
						if data.st == "new" and not data.sp then
							task.delay(0.8, function()
								if v6 and v6.id == data.id and v6.st == "new" and frame.Visible then
									valuesByKey[data.id] = v6
									local v = { id = data.id, st = "read" }
									local text2 = "SetState"
									local text3
									task.spawn(function()
										local v10 = v6
										local result = fask(text2, v)
										if not result.ok then
											textLabel3.Text = "Inbox: " .. tostring(result.reason)
											textLabel3.TextColor3 = textColor4 or result3

											return
										end
										counts = result.counts or counts
										patchItem(result.item)
										if text2 == "SetSpam" and v10 then
											for index, item in ipairs(list6) do
												if item.id == v10.id then
													table.remove(list6, index)
													v7 = math.max(0, v7 - 1)
													break
												end
											end

											valuesByKey[v10.id] = nil
											if v6 and v6.id == v10.id then v6 = nil end
										end
										if text3 then
											textLabel3.Text = text3
											textLabel3.TextColor3 = textColor3 or result3
										end

										setTops()
										fn5()
										fn7()
									end)
								end
							end)
						end
					end
					fn5 = function()
						local canvasPosition = scrollingFrame3.CanvasPosition
						for _, guiObject in ipairs(scrollingFrame3:GetChildren()) do
							if guiObject:IsA("GuiObject") then guiObject:Destroy() end
						end
						for layoutOrder, item in ipairs(list6) do
							local flag = v6 ~= nil and v6.id == item.id
							local textButton = new("TextButton", {
								Size = UDim2.new(1, 0, 0, 58),
								BackgroundColor3 = if flag then backgroundColor4 else backgroundColor3,
								AutoButtonColor = true,
								Text = "",
								LayoutOrder = layoutOrder,
							}, scrollingFrame3)

							new("UICorner", { CornerRadius = UDim.new(0, 8) }, textButton)

							if flag then
								new(
									"UIStroke",
									{
										Color = textColor5 or color,
										Thickness = 2,
										ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
									},
									textButton
								)
							end

							local frame = new("Frame", {
								Size = UDim2.new(0, 5, 1, -14),
								Position = UDim2.fromOffset(5, 7),
								BackgroundColor3 =
									if item.re then dict2.comp.color else backgroundColors[item.cat] or result3,
								BorderSizePixel = 0,
							}, textButton)
							new("UICorner", { CornerRadius = UDim.new(0, 3) }, frame)

							local isNew = item.st == "new"
							text(textButton, tostring(item.n or "?"), 14, if isNew then color2 else result3, {
								FontFace = if isNew then font else font2,
								Position = UDim2.fromOffset(17, 4),
								Size = UDim2.new(1, -112, 0, 18),
								TextTruncate = Enum.TextTruncate.AtEnd,
							})
							text(
								textButton,
								(item.r == 2 and "II  " or item.r == 1 and "I  " or "") .. ago(item.t),
								13,
								result3,
								{
									AnchorPoint = Vector2.new(1, 0),
									Position = UDim2.new(1, -24, 0, 4),
									Size = UDim2.fromOffset(84, 18),
									TextXAlignment = Enum.TextXAlignment.Right,
								}
							)
							local frame21 = new("Frame", {
								AnchorPoint = Vector2.new(1, 0),
								Position = UDim2.new(1, -8, 0, 8),
								Size = UDim2.fromOffset(9, 9),
								BackgroundColor3 = backgroundColors2[item.st] or result3,
								BorderSizePixel = 0,
								Visible = item.st ~= "read",
							}, textButton)

							new("UICorner", { CornerRadius = UDim.new(0, 5) }, frame21)

							text(
								textButton,
								tostring(item.msg or ""):gsub("%s+", " "),
								13,
								if isNew then textColor else result3,
								{
									Position = UDim2.fromOffset(17, 22), Size = UDim2.new(1, -26, 0, 32), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
									TextTruncate = Enum.TextTruncate.AtEnd,
								}
							)
							textButton.Activated:Connect(function() open(item) end)
						end
						if #list6 == 0 then
							text(
								scrollingFrame3,
								not v8 and "  Loading …"
									or state2.q ~= "" and "  Nothing found"
									or state2.st == "new" and "  Nothing new here ✔"
									or "  Nothing here",
								14,
								result3,
								{ LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 34) }
							)
						end
						local difference = v7 - #list6
						if difference > 0 then
							local textButton = button(
								scrollingFrame3,
								("Show more (%d)"):format(difference),
								backgroundColor4,
								UDim2.new(1, 0, 0, 34),
								nil
							)
							textButton.LayoutOrder = 100_000
							textButton.Activated:Connect(function() fn6(#list6 + 30) end)
						end
						scrollingFrame3.CanvasPosition = canvasPosition
					end
				end

				do
					local function sayStatus(data)
						if not data.loaded then
							local text2 = ("Reading messages … %d of %d"):format(
								data.done or 0,
								math.max(data.total or 0, data.done or 0)
							)
							textLabel3.Text = text2
							textLabel3.TextColor3 = result4 or result3
						elseif data.err then
							textLabel3.Text = "Inbox: " .. data.err
							textLabel3.TextColor3 = result4 or result3
						else
							local text2 = ("Inbox: %d messages%s"):format(
								(data.counts.all[2] or 0) + (data.counts.spam[2] or 0),
								if (data.counts.none or 0) > 0 then (", %d from an unknown realm"):format(data.counts.none) else ""
							)
							textLabel3.Text = text2
							textLabel3.TextColor3 = textColor3 or result3
						end
					end
					fn6 = function(value, p)
						count2 += 1
						local thisCount = count2
						task.spawn(function()
							local data = fask("View", {
								tab = state2.tab,
								cat = state2.cat,
								st = state2.st,
								q = state2.q,
								from = 0,
								n = math.clamp(value or 30, 30, 60),
								fresh = p == true,
							})
							if thisCount ~= count2 then return end
							if not data.ok then
								textLabel3.Text = "Inbox: " .. tostring(data.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end
							local items = data.items
							local v = value or 30
							while #items >= 60 and v > #items and #items < data.found do
								local result = fask("View", {
									tab = state2.tab,
									cat = state2.cat,
									st = state2.st,
									q = state2.q,
									from = #items,
									n = 60,
								})
								if thisCount ~= count2 then return end
								if not result.ok or #result.items == 0 then
									break
								end
								for _, item in ipairs(result.items) do
									table.insert(items, item)
								end
							end
							local idSet = {}
							for _, item in ipairs(items) do
								idSet[item.id] = true
							end
							local count = 0
							for k, item in pairs(valuesByKey) do
								if not idSet[k] then
									table.insert(items, item)
									count += 1
								end
							end
							if count > 0 then
								table.sort(items, function(a, b) return (a.t or 0) > (b.t or 0) end)
							end
							local text2
							if p then
								text2 = #list6 .. ":" .. (if list6[1] then list6[1].id else "") .. ":" .. v7
							else
								text2 = ""
							end
							local sum = data.found + count
							local counts2 = data.counts
							local loaded = data.loaded
							list6 = items
							v7 = sum
							counts = counts2
							v8 = loaded
							sayStatus(data)
							setTops()
							if state2.tab == "comp" and not v6 then
								task.spawn(function()
									local result = fask("Received")
									if result.ok then
										v9 = result
										if state2.tab == "comp" and not v6 then fn7() end
									end
								end)
							end
							if
								not p
								or text2 ~= #list6 .. ":" .. (if list6[1] then list6[1].id else "") .. ":" .. v7
							then
								fn5()
							end
							if not data.loaded or data.loading then
								task.delay(1.2, function()
									if thisCount == count2 and frame.Visible and frame13.Visible then
										fn6(#list6, true)
									end
								end)
							end
						end)
					end
				end

				do
					local function change()
						v6 = nil
						valuesByKey = {}
						list6 = {}
						v7 = 0
						scrollingFrame3.CanvasPosition = Vector2.zero
						setTops()
						fn7()
						fn6(30)
					end
					for tab, v10 in pairs(dict2) do
						v10.b.Activated:Connect(function()
							state2.tab = tab
							if tab == "spam" then
								state2.st = nil
							elseif state2.st == nil then
								state2.st = "new"
							end
							change()
						end)
					end
					for k, textButton9 in pairs(textButtons3) do
						textButton9.Activated:Connect(function()
							state2.cat = if k ~= "" then k else nil
							change()
						end)
					end
					for k, textButton9 in pairs(textButtons4) do
						textButton9.Activated:Connect(function()
							state2.st = if k ~= "" then k else nil
							change()
						end)
					end
					local count3 = 0
					textBox4:GetPropertyChangedSignal("Text"):Connect(function()
						count3 += 1
						local thisCount = count3
						task.delay(0.35, function()
							if thisCount ~= count3 then return end
							local match = textBox4.Text:match("^%s*(.-)%s*$") or ""
							if match == state2.q then return end
							state2.q = match
							if match ~= "" then state2.st = nil end
							change()
						end)
					end)
					textButton5.Activated:Connect(function()
						local count = counts and counts[state2.tab]
						if not count or count[1] == 0 then
							local textColor = result3
							textLabel3.Text = "Nothing new in here"
							textLabel3.TextColor3 = textColor or result3

							return
						end
						local text2 = ('Everything new in "%s"%s becomes read. Nothing is deleted.'):format(
							state2.tab == "all" and "All feedback" or dict2[state2.tab].name,
							if state2.cat then " • " .. textButtons3[state2.cat].Text else ""
						)
						textLabel5.Text = "Mark as read?"
						textLabel6.Text = text2
						textButton4.Text = "Mark as read"
						textButton4.BackgroundColor3 = textColor5
						v2 = function()
							task.spawn(function()
								local result = fask("ReadAll", { tab = state2.tab, cat = state2.cat, q = state2.q })
								if not result.ok then
									textLabel3.Text = "Inbox: " .. tostring(result.reason)
									textLabel3.TextColor3 = textColor4 or result3

									return
								end
								counts = result.counts
								local text3 = ("%d messages are read"):format(result.n or 0)
								textLabel3.Text = text3
								textLabel3.TextColor3 = textColor3 or result3

								change()
							end)
						end

						textButton3.Visible = true
					end)
				end
				textButton6.Activated:Connect(function()
					local v = v6
					if not v then return end
					valuesByKey[v.id] = v
					local v10 = { id = v.id, st = v.st == "resolved" and "read" or "resolved" }
					local text2 = v.st == "resolved" and "Open again" or "Done"
					local text3 = "SetState"
					task.spawn(function()
						local v = v6
						local result = fask(text3, v10)
						if not result.ok then
							textLabel3.Text = "Inbox: " .. tostring(result.reason)
							textLabel3.TextColor3 = textColor4 or result3

							return
						end
						counts = result.counts or counts
						patchItem(result.item)
						if text3 == "SetSpam" and v then
							for index, item in ipairs(list6) do
								if item.id == v.id then
									table.remove(list6, index)
									v7 = math.max(0, v7 - 1)
									break
								end
							end

							valuesByKey[v.id] = nil
							if v6 and v6.id == v.id then v6 = nil end
						end
						if text2 then
							textLabel3.Text = text2
							textLabel3.TextColor3 = textColor3 or result3
						end

						setTops()
						fn5()
						fn7()
					end)
				end)
				textButton7.Activated:Connect(function()
					local v = v6
					if v then
						v6 = nil
						valuesByKey[v.id] = nil
						fn7()
						local v10 = { id = v.id, st = "new" }
						local text2 = "SetState"
						local text3 = "Unread again"
						task.spawn(function()
							local v = v6
							local result = fask(text2, v10)
							if not result.ok then
								textLabel3.Text = "Inbox: " .. tostring(result.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end
							counts = result.counts or counts
							patchItem(result.item)
							if text2 == "SetSpam" and v then
								for index, item in ipairs(list6) do
									if item.id == v.id then
										table.remove(list6, index)
										v7 = math.max(0, v7 - 1)
										break
									end
								end

								valuesByKey[v.id] = nil
								if v6 and v6.id == v.id then v6 = nil end
							end
							if text3 then
								textLabel3.Text = text3
								textLabel3.TextColor3 = textColor3 or result3
							end

							setTops()
							fn5()
							fn7()
						end)
					end
				end)
				textButton8.Activated:Connect(function()
					local v = v6
					if v then
						local v10 = { id = v.id, spam = v.sp == nil }
						local text2 = v.sp and "Moved back to the inbox" or "Moved to Filtered"
						local text3 = "SetSpam"
						task.spawn(function()
							local v = v6
							local result = fask(text3, v10)
							if not result.ok then
								textLabel3.Text = "Inbox: " .. tostring(result.reason)
								textLabel3.TextColor3 = textColor4 or result3

								return
							end
							counts = result.counts or counts
							patchItem(result.item)
							if text3 == "SetSpam" and v then
								for index, item in ipairs(list6) do
									if item.id == v.id then
										table.remove(list6, index)
										v7 = math.max(0, v7 - 1)
										break
									end
								end

								valuesByKey[v.id] = nil
								if v6 and v6.id == v.id then v6 = nil end
							end
							if text2 then
								textLabel3.Text = text2
								textLabel3.TextColor3 = textColor3 or result3
							end

							setTops()
							fn5()
							fn7()
						end)
					end
				end)
				function functions.Inbox()
					if #list6 == 0 then fn5() end
					fn6(math.max(30, #list6))
				end

				task.spawn(function()
					task.wait(4)
					for _ = 1, 40 do
						if frame.Visible and frame13.Visible then
							break
						end
						local result = fask("View", { n = 0 })
						if result.ok then
							counts = result.counts
							setTops()
							if result.loaded then
								break
							end
						end
						task.wait(3)
					end
					while frame13.Parent do
						task.wait(15)
						if frame.Visible and frame13.Visible then
							fn6(math.max(30, #list6), true)
						end
					end
				end)
				setTops()
			end
		end
	end
end
local function update()
	local now = workspace:GetServerTimeNow()
	local state = readState()
	for _, callback in ipairs(list4) do
		pcall(callback, state, now)
	end
	local productionEnabled = LiveEventConfig.ProductionEnabled or RunService:IsStudio()
	textLabel2.Text = productionEnabled and "ALL SERVERS" or "LIVE GATE CLOSED"
	textLabel2.TextColor3 = if productionEnabled then textColor3 else result4
	textLabel2.BackgroundColor3 = if productionEnabled then fromRGB(24, 60, 38) else fromRGB(70, 52, 18)
end
task.spawn(function()
	while true do
		if frame.Visible then pcall(update) end
		task.wait(0.25)
	end
end)

do
	local textButton5 = new("TextButton", {
		Name = "GiveShade",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 26,
		Visible = false,
	}, frame)

	new("UICorner", { CornerRadius = UDim.new(0, 20) }, textButton5)

	local textButton6 = new("TextButton", {
		Name = "Give",
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(500, 440),
		BackgroundColor3 = backgroundColor3,
		ZIndex = 27,
	}, textButton5)
	corner(textButton6, 18)
	stroke(textButton6, color, 3.5)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color2, fromRGB(204, 200, 216)) }, textButton6)
	local textLabel8 = text(textButton6, "", 26, color2, {
		Font = FredokaOne,
		Position = UDim2.fromOffset(22, 14),
		Size = UDim2.new(1, -90, 0, 32),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 28,
	})
	new("UIStroke", { Color = color, Thickness = 2.2 }, textLabel8)
	do
		local textButton7 = button(
			textButton6,
			"X",
			fromRGB(236, 62, 74),
			UDim2.fromOffset(40, 40),
			function() textButton5.Visible = false end
		)
		textButton7.AnchorPoint, textButton7.Position, textButton7.ZIndex, textButton7.TextSize = Vector2.new(1, 0), UDim2.new(1, -14, 0, 12), 28, 20
	end
	textButton5.Activated:Connect(function() textButton5.Visible = false end)
	do
		local function row(yOffset, yOffset2)
			local frame = new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(22, yOffset),
				Size = UDim2.new(1, -44, 0, yOffset2),
				ZIndex = 28,
			}, textButton6)
			list(frame, 8, true)
			return frame
		end
		text(textButton6, "HOW MANY", 13, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(22, 58),
			Size = UDim2.fromOffset(200, 16),
			ZIndex = 28,
		})
		local frame13 = row(78, 46)
		text(textButton6, "TO WHOM", 13, result3, {
			FontFace = font,
			Position = UDim2.fromOffset(22, 138),
			Size = UDim2.fromOffset(200, 16),
			ZIndex = 28,
		})
		local frame14 = row(158, 46)
		local frame15 = row(214, 40)
		local currentFoundReward, v6
		local kind = "global"
		local guiObject

		do
			local guiObject2, guiObject3
			local textButtons3 = {}
			local textButtons4 = {}
			do
				local strip = v3.strip(textButton6, UDim2.new(1, -44, 0, 74), 28)
				textButton6.Advice.Position = UDim2.fromOffset(22, 266)
				local currentAdvice = 0
				local lastTime = 0

				local function fn5()
					if currentFoundReward then
						local advice, v, v7 = v3.advice(
							currentFoundReward,
							if currentFoundReward.Qty then v6 else 1,
							kind
						)
						currentAdvice = advice
						lastTime = 0
						strip(
							advice,
							v,
							if v7 then "MAKE IT " .. (if result8 and type(v7) == "number" then result8.Abbreviate(v7) else tostring(v7)) else nil,
							if v7 then function()
								v6 = v7
								if guiObject then
									local currentGuiObject = guiObject

									local text2
									if result8 and type(v7) == "number" then
										text2 = result8.Abbreviate(v7)
									else
										text2 = tostring(v7)
									end

									currentGuiObject.Text = text2
								end
								fn5()
							end else nil
						)
						if advice == 3 then
							guiObject3.BackgroundColor3 = textColor4
						elseif advice == 2 then
							guiObject3.BackgroundColor3 = result4
						else
							guiObject3.BackgroundColor3 = textColor3
						end
					end
					for k, textButton in pairs(textButtons3) do
						textButton.BackgroundColor3 = if v6 == k then result5 else backgroundColor4
					end
					for k, textButton in pairs(textButtons4) do
						textButton.BackgroundColor3 = if kind == k then textColor3 else backgroundColor4
					end
					frame15.Visible = kind == "player"
					local currentGuiObject = guiObject3
					local text2

					if currentFoundReward and currentFoundReward.Qty and v6 then
						local v = v6
						text2 = " " .. (if result8 and type(v) == "number" then result8.Abbreviate(v) else tostring(v))
					else
						text2 = ""
					end
					currentGuiObject.Text = "GIVE" .. text2 .. " TO "
						.. (if kind == "global" then "EVERYONE" elseif kind == "server" then "THIS SERVER" elseif guiObject2.Text ~= "" then guiObject2.Text:upper() else "…")
				end
				for _, v7 in ipairs({
					{ "global", "Everyone" },
					{ "server", "This server" },
					{ "player", "One player" },
				}) do
					local textButton7 = button(frame14, v7[2], backgroundColor4, UDim2.new(1 / 3, -6, 1, 0), function()
						kind = v7[1]
						fn5()
					end)
					textButton7.ZIndex, textButton7.TextSize = 28, 18
					textButtons4[v7[1]] = textButton7
				end
				guiObject2 = field(frame15, "Username (offline is OK)", "", UDim2.new(1, 0, 1, 0))
				guiObject2.ZIndex = 28
				guiObject2.Parent.ZIndex = 28
				guiObject2:GetPropertyChangedSignal("Text"):Connect(fn5)
				guiObject3 = button(textButton6, "GIVE", textColor3, UDim2.new(1, -44, 0, 62), function()
					if not currentFoundReward then return end
					local qty = if currentFoundReward.Qty then v6 else 1
					if not qty then
						textLabel3.Text = "Type an amount like 500, 2.5M or 1Oc"
						textLabel3.TextColor3 = result4 or result3

						return
					elseif kind == "player" and guiObject2.Text:gsub("%s", "") == "" then
						textLabel3.Text = "Type a username first"
						textLabel3.TextColor3 = result4 or result3

						return
					end
					if currentAdvice == 3 and os.clock() - lastTime > 6 then
						lastTime = os.clock()
						guiObject3.Text = "SURE?  TAP AGAIN"
						return
					end
					textButton5.Visible = false
					textLabel3.Text = "Giving " .. currentFoundReward.Name .. " …"
					textLabel3.TextColor3 = result4 or result3

					local scope = kind
					local text2 = guiObject2.Text
					local currentFoundReward2 = currentFoundReward
					task.spawn(function()
						local userId
						if scope == "player" then
							local user = selectUser(text2)
							if not user.ok then
								if user.ok then
									local text3 = (user.queued and "⏳ " or "✓ ") .. "Look up: "
										.. tostring(user.result or "Done")
									local textColor = if user.queued then result4 else textColor3
									textLabel3.Text = text3
									textLabel3.TextColor3 = textColor or result3
								else
									local text3 = "✗ " .. "Look up: " .. tostring(user.reason or "Failed")
									textLabel3.Text = text3
									textLabel3.TextColor3 = textColor4 or result3
								end

								return
							end
							userId = user.UserId
						end
						local data = ask("grant", {
							scope = scope,
							userId = userId,
							reward = currentFoundReward2.Id,
							qty = qty,
						})
						if data.ok and scope ~= "player" then
							v3.log(currentFoundReward2.Id, qty)
						end
						report(data, currentFoundReward2.Name .. ": ")
					end)
				end)
				guiObject3.AnchorPoint, guiObject3.Position, guiObject3.ZIndex, guiObject3.TextSize = Vector2.new(0, 1), UDim2.new(0, 22, 1, -20), 28, 25
				function v3.gift(id, p)
					local foundReward
					for _, reward in ipairs(v3.rewards) do
						if reward.Id == id then
							foundReward = reward
							break
						end
					end

					if not foundReward then
						textLabel3.Text = "The list of gifts is still loading, try again in a second"
						textLabel3.TextColor3 = result4 or result3

						return
					end
					currentFoundReward = foundReward
					kind = p or kind
					textLabel8.Text = currentFoundReward.Name
					for _, textButton in pairs(textButtons3) do
						textButton:Destroy()
					end
					table.clear(textButtons3)
					if guiObject then
						guiObject.Parent:Destroy()
						guiObject = nil
					end
					if currentFoundReward.Qty then
						local v = currentFoundReward.Qty[3] or 1
						local list6
						if currentFoundReward.Qty[2] <= 1000 then
							list6 = { 1, 2, 3, 5, 10 }
						else
							list6 = { v, v * 10, v * 100, v * 1000 }
						end
						v6 = list6[1]
						for _, item in ipairs(list6) do
							if item >= currentFoundReward.Qty[1] and item <= currentFoundReward.Qty[2] then
								local textButton = button(
									frame13,
									if result8 and type(item) == "number" then result8.Abbreviate(item) else tostring(item),
									backgroundColor4,
									UDim2.new(if #list6 == 5 then 0.14 else 0.18, -8, 1, 0),
									function()
										v6 = item
										local currentGuiObject = guiObject

										local text2
										if result8 and type(item) == "number" then
											text2 = result8.Abbreviate(item)
										else
											text2 = tostring(item)
										end

										currentGuiObject.Text = text2
										fn5()
									end
								)
								textButton.ZIndex, textButton.TextSize = 28, 19
								textButtons3[item] = textButton
							end
						end
						local v7 = v6
						guiObject = field(
							frame13,
							"or type",
							if result8 and type(v7) == "number" then result8.Abbreviate(v7) else tostring(v7),
							UDim2.new(0.28, 0, 1, 0)
						)
						guiObject.ZIndex = 28
						guiObject.Parent.ZIndex = 28
						local thisGuiObject = guiObject
						thisGuiObject:GetPropertyChangedSignal("Text"):Connect(function()
							if guiObject == thisGuiObject then
								v6 = parseQty(thisGuiObject.Text)
								fn5()
							end
						end)
					else
						v6 = nil
						local once = button(
							frame13,
							"It can be given once",
							backgroundColor4,
							UDim2.new(1, 0, 1, 0),
							nil
						)
						once.ZIndex = 28
						textButtons3.once = once
					end
					fn5()
					textButton5.Visible = true
				end
			end
			function v3.scope(scope)
				state.scope = scope

				for _, item in ipairs(list5) do
					item()
				end
			end
			function v3.open(p, image)
				fn4(p, image)
			end
			function v3.to(text2)
				kind = "player"
				guiObject2.Text = text2
			end
		end
	end
end
do
	local frame13 = new("Frame", {
		Name = "Search",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -190, 0.5, 0),
		Size = UDim2.fromOffset(276, 38),
		BackgroundColor3 = backgroundColor4,
		ZIndex = 20,
	}, frame4)
	corner(frame13, 19)
	local stroke2 = stroke(frame13, color, 2.5)
	text(frame13, "🔍", 17, textColor, {
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.fromOffset(24, 38),
		ZIndex = 21,
	})
	local textBox4 = new("TextBox", {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -48, 1, 0),
		BackgroundTransparency = 1,
		PlaceholderText = "Search anything…",
		PlaceholderColor3 = result3,
		Text = "",
		FontFace = font,
		TextSize = 16,
		TextColor3 = color2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = true,
		ZIndex = 21,
		ClipsDescendants = true,
	}, frame13)
	local scrollingFrame3 = new("ScrollingFrame", {
		Name = "Results",
		Visible = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -110, 0, 58),
		Size = UDim2.fromOffset(460, 300),
		BackgroundColor3 = backgroundColor2,
		BorderSizePixel = 0,
		ZIndex = 40,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = textColor2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, frame)
	corner(scrollingFrame3, 14)
	stroke(scrollingFrame3, color, 3.5)
	pad(scrollingFrame3, 6, 10, 6, 6)
	list(scrollingFrame3, 4)
	do
		local function say(text2)
			return function()
				fn("Announce")
				local textColor = result3
				textLabel3.Text = text2 or ""
				textLabel3.TextColor3 = textColor or result3
			end
		end

		local list6 = {
			{
				"🍀",
				"Luck: DOUBLE it",
				"luck double x2 boost potion multiplier",
				function()
					fn("Home")
					local setLuck = v3.setLuck
					local state = readState()
					local boosts = state and state.boosts
					setLuck(math.max(
						2,
						(
							type(boosts) == "table"
							and (tonumber(boosts.untilAt) or 0) > workspace:GetServerTimeNow()
							and tonumber(boosts.Luck)
							or 1
						)
							* 2
					))
				end,
			},
			{
				"🍀",
				"Luck, Money and Training boosts",
				"luck money cash training power xp boost multiplier potion timer minutes",
				function() fn("Boosts") end,
			},
			{
				"⏹",
				"End all boosts",
				"end stop luck boost off",
				function()
					send("boosts", {
						luck = 1,
						money = 1,
						xp = 1,
						minutes = 1 / 60,
					}, "End boosts", true)
				end,
			},
			{
				"🌌",
				"Start Celestial Night",
				"event aurora stars night sky awakening",
				function() v3.skyEvent(1) end,
			},
			{
				"🕳",
				"Start Black Hole",
				"event black hole eclipse sky awakening",
				function() v3.skyEvent(2) end,
			},
			{
				"☄",
				"Start Astral Storm",
				"event meteor lightning storm sky awakening",
				function() v3.skyEvent(3) end,
			},
			{
				"🌅",
				"Start Divine Awakening",
				"event sun gold wings sky awakening",
				function() v3.skyEvent(4) end,
			},
			{
				"⏹",
				"Stop the event",
				"stop end event normal reset default",
				function()
					textLabel5.Text = "Stop the event?"
					textLabel6.Text = "Ends the event, its phases and all boosts in ALL servers right now. Everyone returns to the normal world."
					textButton4.Text = "Stop event"
					textButton4.BackgroundColor3 = textColor4
					v2 = function() send("stop", {}, "Stop event", true) end

					textButton3.Visible = true
				end,
			},
			{
				"✨",
				"Sky event: length, plan it for later, phases",
				"awakening schedule plan later minutes phase",
				function() fn("Awakening") end,
			},
			{ "🥚", "Drop a Giant Egg", "giant egg drop event", dropEgg },
			{
				"🥚",
				"Giant Egg: on, off, what players get",
				"giant egg settings every 20 min",
				function() fn("Giant Egg") end,
			},
			{ "❄", "Start the Blizzard", "blizzard snow winter event luck", startSnow },
			{
				"❄",
				"Blizzard: on, off",
				"blizzard snow cycle disable enable",
				function() fn("Blizzard") end,
			},
			{ "☄", "Raid control", "raid boss celestial admin event", openRaidControl },
			{ "🐣", "World Egg Hunt", "egg hunt hide eggs worlds", function() fn("Egg Hunt") end },
			{ "🕺", "Disco party", "disco party music dance giant stille fyo", function() fn("Disco") end },
			{
				"💃",
				"Make somebody dance",
				"dance emote force everyone player",
				function() fn("Dance") end,
			},
			{ "📢", "Message to everyone", "announce message say broadcast text owner", say("Type it, then Send") },
			{
				"🎁",
				"Give something (whole list)",
				"gift give reward grant item list",
				function() fn("Players") end,
			},
			{
				"🎁",
				"Gift with a time window (spins and Void Spears)",
				"reward window online later void spins",
				function() fn("Rewards") end,
			},
			{
				"👥",
				"Players",
				"player people list look up find user stats",
				function() fn("Players") end,
			},
			{
				"🛡",
				"Kick or ban",
				"kick ban unban moderation mute history",
				function() fn("Moderation") end,
			},
			{
				"🔎",
				"Security: who might be cheating",
				"security cheat cheater hack hacker exploit suspicious anti",
				function() fn("Security") end,
			},
			{
				"✉",
				"Feedback inbox",
				"feedback inbox messages bugs ideas mail reports",
				function() fn("Inbox") end,
			},
			{
				"🔱",
				"Equip Starpiercer",
				"spear starpiercer equip mine",
				function() send("myspear", { id = "Starpiercer_Spear" }, "Equip Starpiercer", true) end,
			},
			{
				"🌈",
				"Equip my Rainbow Starpiercer",
				"spear starpiercer rainbow equip mine owner",
				function()
					send("myspear", { id = "Starpiercer_Owner" }, "Equip my Starpiercer", true)
				end,
			},
		}
		for _, dance in ipairs((LiveEventConfig.Disco or {}).Dances or {}) do
			table.insert(list6, {
				"💃",
				"Everybody dances: " .. dance.Name,
				"dance emote force " .. dance.Name:lower(),
				function()
					send(
						"force_dance",
						{ target = "all", emote = dance.EmoteId, seconds = 20 },
						dance.Name .. ": all",
						true
					)
				end,
			})
		end
		if framesByName["Realm II"] then
			table.insert(list6, {
				"🔮",
				"Realm II: LAUNCH, check servers, pause, teaser",
				"realm 2 ii corruption launch portal lock seal world trainer essence",
				function() fn("Realm II") end,
			})
		end
		local byKind2 = {
			Charges = "🔱",
			Tickets = "🎟",
			Pets = "🐾",
			RiftEgg = "🥚",
			Spear = "🔱",
			Title = "🏆",
			Cash = "💰",
			Essence = "🔮",
			Power = "💪",
			PassGift = "⭐",
		}
		local instances = {}

		do
			local foundRun
			local function close2()
				scrollingFrame3.Visible = false
				textBox4.Text = ""
				textBox4:ReleaseFocus()
			end
			local function score(text2: string, p: string, list7)
				local text3 = text2:lower()
				local text4, sum = text3 .. " " .. p, 0
				for _, item in ipairs(list7) do
					local result = text4:find(item, 1, true)
					if not result then return nil end
					sum += text3:sub(1, #item) == item and 6
						or text3:find(" " .. item, 1, true) and 4
						or text3:find(item, 1, true) and 3
						or (" " .. p):find(" " .. item, 1, true) and 2
						or 1
				end
				return sum
			end
			local function draw()
				for _, instance in ipairs(instances) do
					instance:Destroy()
				end
				table.clear(instances)
				foundRun = nil
				local text2 = textBox4.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
				stroke2.Color = if text2 ~= "" then textColor2 else color
				if text2 == "" then
					scrollingFrame3.Visible = false
					return
				end
				local list7 = {}
				for match in text2:gmatch("%S+") do
					if match ~= "give" and match ~= "gift" or #text2 <= 4 then
						table.insert(list7, match)
					end
				end
				local list8 = {}
				for i, item in ipairs(list6) do
					local sum = score(item[2], item[3], list7)
					if sum then
						table.insert(list8, {
							s = sum + 1.5 - i * 0.001,
							i = item[1],
							n = item[2],
							sub = "",
							f = item[4],
						})
					end
				end
				for _, player in ipairs(Players:GetPlayers()) do
					local sum = score(player.DisplayName .. " @" .. player.Name, "player", list7)
					if sum then
						table.insert(list8, {
							s = sum + 1,
							i = "👤",
							n = player.DisplayName .. "  @" .. player.Name,
							sub = "player here",
							f = function()
								fn("Players")
								v3.to(player.Name)
								selectUser(tostring(player.UserId))
							end,
						})
					end
				end
				for i, reward in ipairs(v3.rewards) do
					local result = score(
						reward.Name,
						"gift give " .. reward.Group:lower() .. " " .. (reward.Rarity or ""):lower()
							.. (reward.Realm == 2 and " realm 2 ii" or reward.Realm == 1 and " realm 1" or ""),
						list7
					)
					if result then
						if reward.Realm and reward.Realm ~= (if flag then 2 else 1) then
							result -= 0.6
						end
						table.insert(list8, {
							s = result - i * 0.0005,
							i = byKind2[reward.Kind] or "🎁",
							n = "Give  " .. reward.Name,
							sub = reward.Realm == 2 and "Realm II" or reward.Realm == 1 and "Realm I" or "both realms",
							f = function() v3.gift(reward.Id) end,
							c = reward.Color,
						})
					end
				end
				table.sort(list8, function(a, b) return a.s > b.s end)
				for i = 1, math.min(#list8, 40) do
					local item = list8[i]
					local function run()
						scrollingFrame3.Visible = false
						textBox4.Text = ""
						textBox4:ReleaseFocus()

						item.f()
					end
					local textButton = new("TextButton", {
						Name = "Hit",
						Size = UDim2.new(1, 0, 0, 38),
						Text = "",
						BackgroundColor3 = if i == 1 then backgroundColor4 else backgroundColor3,
						LayoutOrder = i,
						ZIndex = 41,
					}, scrollingFrame3)

					new("UICorner", { CornerRadius = UDim.new(0, 10) }, textButton)

					text(textButton, item.i, 19, color2, {
						Position = UDim2.fromOffset(8, 0),
						Size = UDim2.new(0, 28, 1, 0),
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 42,
					})
					local success, result = pcall(Color3.fromHex, item.c or "FFFFFF")
					text(textButton, item.n, 16, if success then result:Lerp(color2, 0.35) else color2, {
						FontFace = font,
						Position = UDim2.fromOffset(44, 0),
						Size = UDim2.new(1, if item.sub ~= "" then -140 else -54, 1, 0),
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 42,
					})
					if item.sub ~= "" then
						text(textButton, item.sub, 13, result3, {
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -10, 0, 0),
							Size = UDim2.new(0, 90, 1, 0),
							TextXAlignment = Enum.TextXAlignment.Right,
							ZIndex = 42,
						})
					end
					textButton.Activated:Connect(run)
					table.insert(instances, textButton)
					if i == 1 then foundRun = run end
				end
				if #list8 == 0 then
					local textLabel = text(
						scrollingFrame3,
						"Nothing found. Try: luck, void, dance, ban, a player name…",
						15,
						result3,
						{
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 34),
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 42,
						}
					)
					table.insert(instances, textLabel)
				end
				scrollingFrame3.Size = UDim2.fromOffset(460, math.min(math.max(1, #instances) * 42 + 12, 348))
				scrollingFrame3.CanvasPosition = Vector2.zero
				scrollingFrame3.Visible = true
			end
			textBox4:GetPropertyChangedSignal("Text"):Connect(draw)
			textBox4.FocusLost:Connect(function(enterPressed)
				if enterPressed and foundRun then
					foundRun()
					return
				end
				task.delay(0.25, function()
					if not textBox4:IsFocused() then
						scrollingFrame3.Visible = false
						stroke2.Color = color
					end
				end)
			end)
			textBox4.Focused:Connect(function()
				stroke2.Color = textColor2
				if textBox4.Text ~= "" then draw() end
			end)
		end
	end

	function v3.focus()
		textBox4:CaptureFocus()
	end
end
UserInputService.InputBegan:Connect(function(input)
	if
		frame.Visible
		and input.KeyCode == Enum.KeyCode.F
		and (
			UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		)
	then
		task.defer(v3.focus)
	end
end)

fn2 = fn
fn("Home")

for _, item in ipairs(list5) do
	item()
end

do
	local function flip()
		frame.Visible = not frame.Visible
		if currentWindow then
			currentWindow.Visible = frame.Visible and currentKind == "Egg Hunt"
		end
		if frame.Visible then
			refit()
			pcall(update)
			if currentKind and functions[currentKind] then task.spawn(functions[currentKind]) end
		end
	end
	textButton.Activated:Connect(flip)
	textButton2.Activated:Connect(flip)
end
do
	local chatWindowConfiguration = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
	local enabled
	local function chat()
		if not chatWindowConfiguration then return end
		if frame.Visible then
			if enabled == nil then enabled = chatWindowConfiguration.Enabled end
			chatWindowConfiguration.Enabled = false
		elseif enabled ~= nil then
			chatWindowConfiguration.Enabled = enabled
			enabled = nil
		end
	end
	frame:GetPropertyChangedSignal("Visible"):Connect(chat)
end
for _, name in ipairs(names) do
	textButtonsByName[name[1]].Activated:Connect(function() fn(name[3][1]) end)
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.F8 then
		frame.Visible = not frame.Visible
		if currentWindow then
			currentWindow.Visible = frame.Visible and currentKind == "Egg Hunt"
		end
		if frame.Visible then
			refit()
			pcall(update)
			if currentKind and functions[currentKind] then task.spawn(functions[currentKind]) end
		end
	end
end)