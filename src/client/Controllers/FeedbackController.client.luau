local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIKit = require(Shared:WaitForChild("UIKit"))
local UIFeedback = require(Shared:WaitForChild("UIFeedback"))
local MenuMotion = require(Shared:WaitForChild("MenuMotion"))
local FeedbackConfig = require(Shared:WaitForChild("FeedbackConfig"))
local Feedback = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Feedback", 60)

local new = UIKit.new
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local result = fromRGB(18, 18, 22)
local textColor = fromRGB(168, 166, 186)
local textColor2 = fromRGB(214, 212, 228)
local FredokaOne = Enum.Font.FredokaOne

local function tw(instance, duration, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
local function corner(p, offset)
	return new("UICorner", { CornerRadius = UDim.new(0, offset) }, p)
end
local function label(p, p2, p3, p4, thickness)
	local label2, v = UIKit.Label(p, p2, p3, p4)
	v.Thickness = thickness or math.max(1.6, p3 / 12)
	return label2
end
local function reducedMotion()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end
local function comma(x: number): string
	local text = tostring(math.floor(x)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (text:gsub("^,", ""))
end

local object = new("ScreenGui", {
	Name = "FeedbackDim",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 54,
	Enabled = false,
	ScreenInsets = Enum.ScreenInsets.None,
}, PlayerGui)
local guiObject = new("TextButton", {
	Name = "Dim",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = fromRGB(4, 4, 8),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	Selectable = false,
}, object)
guiObject:SetAttribute("NoUIFeedback", true)
local gui = new("ScreenGui", {
	Name = "FeedbackGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 55, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)
local object2 = new("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(720, 700),
	BackgroundTransparency = 1,
}, gui)
local object3 = new("UIScale", { Name = "Fit" }, object2)

local object4 = new(
	"Frame",
	{ Name = "Depth", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0 },
	object2
)
local object5 = new("UIScale", {}, object4)
local success, result2 = pcall(function() return require(Shared:WaitForChild("ShopFxAssets", 5)) end)

local result3 = if success then result2 else nil
local instance = new("ImageLabel", {
	Name = "Aura", BackgroundTransparency = 1, Image = if result3 and result3.CardGlow then result3.CardGlow else "", ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(48, 48, 144, 144), SliceScale = 0.55, ImageColor3 = fromRGB(150, 92, 255), ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 64, 1, 64), ZIndex = 0,
}, object4)
local instance2 = new("Frame", {
	Name = "Shadow",
	BackgroundColor3 = fromRGB(0, 0, 0),
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 9),
	Size = UDim2.fromScale(1, 1),
	ZIndex = 0,
}, object4)
corner(instance2, 22)
local object6 = new("CanvasGroup", {
	Name = "Root",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	GroupTransparency = 1,
}, object2)
corner(object6, 22)

local instance3 = new("UIScale", { Name = "Pop" }, object6)
instance3:GetPropertyChangedSignal("Scale"):Connect(function() object5.Scale = instance3.Scale end)
local object7 = new(
	"Frame",
	{ Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0 },
	object6
)
corner(object7, 22)
UIKit.grad(object7, fromRGB(48, 46, 62), fromRGB(24, 23, 32))
UIKit.studs(object7, 28, 0.9, 1)

local object8 = new("Frame", {
	Name = "Outline",
	Position = UDim2.fromOffset(3.5, 3.5),
	Size = UDim2.new(1, -7, 1, -7),
	BackgroundTransparency = 1,
	ZIndex = 40,
}, object6)
corner(object8, 19)
new("UIStroke", { Thickness = 5, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object8)
local object9 = new("Frame", {
	Name = "Rim",
	Position = UDim2.fromOffset(7, 86),
	Size = UDim2.new(1, -14, 1, -93),
	BackgroundTransparency = 1,
	ZIndex = 39,
}, object6)
corner(object9, 15)
new(
	"UIStroke",
	{ Thickness = 2, Color = fromRGB(170, 156, 220), Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	object9
)
local object10 = new("Frame", {
	Name = "BevelL",
	Position = UDim2.fromOffset(0, 85),
	Size = UDim2.new(0, 26, 1, -85),
	BackgroundColor3 = fromRGB(176, 156, 236),
	BorderSizePixel = 0,
	ZIndex = 2,
}, object7)
new("UIGradient", { Transparency = NumberSequence.new(0.82, 1) }, object10)
local object11 = new("Frame", {
	Name = "BevelR",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 85),
	Size = UDim2.new(0, 26, 1, -85),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 2,
}, object7)
new("UIGradient", { Transparency = NumberSequence.new(1, 0.62) }, object11)
local object12 = new("Frame", {
	Name = "BevelB",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 2,
}, object7)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.55) }, object12)
local object13 = new("Frame", {
	Name = "BevelT",
	Position = UDim2.fromOffset(0, 85),
	Size = UDim2.new(1, 0, 0, 18),
	BackgroundColor3 = fromRGB(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 2,
}, object7)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 1) }, object13)

local object14 = new("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 80),
	BackgroundColor3 = white,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
}, object7)
UIKit.grad(object14, fromRGB(196, 140, 255), fromRGB(116, 54, 214))
UIKit.studs(object14, 22, 0.86, 2)
for i = 0, 6 do
	new("Frame", {
		Name = "Stripe", Size = UDim2.fromOffset(28, 192), Position = UDim2.new(0, i * 70 + 220, 0, -56), Rotation = 30,
		BackgroundColor3 = white, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 2,
	}, object14)
end
local object15 = new(
	"Frame",
	{ Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 3 },
	object14
)
new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.7, 1) }, object15)

new("Frame", {
	Name = "HeadBand",
	Position = UDim2.fromOffset(0, 69),
	Size = UDim2.new(1, 0, 0, 11),
	BackgroundColor3 = fromRGB(92, 36, 182),
	BackgroundTransparency = 0.35,
	BorderSizePixel = 0,
	ZIndex = 3,
}, object14)
new("Frame", {
	Name = "HeadLine",
	Position = UDim2.fromOffset(0, 80),
	Size = UDim2.new(1, 0, 0, 5),
	BackgroundColor3 = result,
	BorderSizePixel = 0,
	ZIndex = 4,
}, object7)
local object16 = new("ImageLabel", {
	Name = "Icon", Image = FeedbackConfig.Icons.Envelope, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 20, 0.5, 0), Size = UDim2.fromOffset(56, 56), ZIndex = 5,
}, object14)
local instance4 = new("UIScale", {}, object16)
local label2 = label(object14, "FEEDBACK", 46, {
	Position = UDim2.fromOffset(88, 0),
	Size = UDim2.new(0, 420, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
}, 4)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, fromRGB(255, 236, 196)) }, label2)
local result4 = UIKit.Close(object7, {
	px = 52,
	anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -16, 0, 39),
	z = 30,
})

local valuesByKey = {}
local lastKey
local function _() end
for i, v in ipairs(FeedbackConfig.Order) do
	local cat = FeedbackConfig.Categories[v]
	local lip = new("Frame", {
		Name = "Lip" .. v, Position = UDim2.fromOffset(24 + (i - 1) * (688 / 3), 108), Size = UDim2.fromOffset(640 / 3, 130),
		BackgroundColor3 = fromRGB(16, 16, 22), BorderSizePixel = 0, ZIndex = 4,
	}, object7)
	corner(lip, 16)
	local lipStroke = new(
		"UIStroke",
		{ Thickness = 3, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		lip
	)
	local frame = new("Frame", {
		Name = "Tile" .. v, Position = UDim2.fromOffset(24 + (i - 1) * (688 / 3), 102), Size = UDim2.fromOffset(640 / 3, 130),
		BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 5,
	}, object7)
	corner(frame, 16)

	local object17 = new("Frame", {
		Name = "Gloss",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 0.46, 0),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, frame)
	corner(object17, 13)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.86, 1) }, object17)
	local object18 = new("Frame", {
		Name = "Rim",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, frame)
	corner(object18, 13)
	new(
		"UIStroke",
		{ Thickness = 1.5, Color = white, Transparency = 0.86, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		object18
	)

	local grad = new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(52, 52, 68), fromRGB(34, 34, 46)) },
		frame
	)
	local stroke = new(
		"UIStroke",
		{ Thickness = 3, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		frame
	)
	local scale = new("UIScale", {}, frame)
	local glow = new("ImageLabel", {
		Name = "Glow", Image = "rbxassetid://112127736032554", BackgroundTransparency = 1, ImageColor3 = cat.Top, ImageTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.fromOffset(150, 110), ZIndex = 5,
	}, frame)
	local icon = new("ImageLabel", {
		Name = "Icon", Image = FeedbackConfig.Icons[v], BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(62, 62), ZIndex = 6,
	}, frame)
	local name = label(frame, cat.Label, 28, {
		Position = UDim2.fromOffset(0, 72),
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 7,
	}, 3)
	local hint = label(frame, cat.Hint, 15, {
		Position = UDim2.fromOffset(6, 102),
		Size = UDim2.new(1, -12, 0, 18),
		TextColor3 = textColor,
		ZIndex = 7,
		TextScaled = true,
	}, 1.4)
	new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 10 }, hint)
	local hit = new("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
	}, frame)
	UIFeedback.BindPop(hit, { scale = scale, sound = true, click = false })
	valuesByKey[v] = {
		frame = frame,
		lip = lip,
		lipStroke = lipStroke,
		grad = grad,
		stroke = stroke,
		glow = glow,
		name = name,
		hint = hint,
		hit = hit,
		icon = icon,
		cat = cat,
	}
end
local function paintTiles()
	for k, value in pairs(valuesByKey) do
		local flag = k == lastKey
		value.grad.Color = if flag
			then ColorSequence.new(
				value.cat.Top:Lerp(fromRGB(40, 40, 54), 0.55),
				value.cat.Bot:Lerp(fromRGB(24, 24, 34), 0.62)
			)
			else ColorSequence.new(fromRGB(52, 52, 68), fromRGB(34, 34, 46))
		value.stroke.Color = if flag then value.cat.Top else result
		value.stroke.Thickness = if flag then 4 else 3
		value.lip.BackgroundColor3 = if flag then value.cat.Bot:Lerp(result, 0.5) else fromRGB(16, 16, 22)
		value.lipStroke.Color = if flag then value.cat.Bot:Lerp(result, 0.3) else result
		value.glow.ImageTransparency = if flag then 0.55 else 1
		value.name.TextColor3 = if flag then white else textColor2
		value.icon.ImageTransparency = if flag or not lastKey then 0 else 0.25
	end
end

local guiObject2 = label(object7, "Choose a category", 24, {
	Position = UDim2.fromOffset(26, 250),
	Size = UDim2.new(1, -48, 0, 28),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
}, 2.4)
local instance5 = label(object7, "", 16, {
	Position = UDim2.fromOffset(26, 284), Size = UDim2.new(1, -48, 0, 44), TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = textColor,
	TextWrapped = true,
	ZIndex = 5,
}, 1.4)
local guiObject3 = new(
	"Frame",
	{
		Name = "UserRow",
		Position = UDim2.fromOffset(24, 284),
		Size = UDim2.new(1, -48, 0, 44),
		BackgroundColor3 = fromRGB(20, 20, 28),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
	},
	object7
)
corner(guiObject3, 12)
local object17 = new(
	"UIStroke",
	{ Thickness = 2.5, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	guiObject3
)
local function inset(guiObject, offset: number)
	local object = new("Frame", {
		Name = "InShade",
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundColor3 = fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = guiObject.ZIndex,
	}, guiObject)
	corner(object, offset)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 1) }, object)
	new("Frame", {
		Name = "InLight", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, offset * -2, 0, 2), BackgroundColor3 = white,
		BackgroundTransparency = 0.9, BorderSizePixel = 0,
		ZIndex = guiObject.ZIndex,
	}, guiObject)
end
inset(guiObject3, 12)
label(guiObject3, "@", 22, {
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.fromOffset(20, 44),
	TextColor3 = fromRGB(255, 206, 96),
	ZIndex = 6,
}, 2)
local textBox = new("TextBox", {
	Name = "Username", Position = UDim2.fromOffset(38, 0), Size = UDim2.new(0.55, -38, 1, 0), BackgroundTransparency = 1, Font = FredokaOne, TextSize = 20,
	TextColor3 = white, PlaceholderText = "Player username (optional)", PlaceholderColor3 = fromRGB(130, 128, 150), Text = "", ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
}, guiObject3)
local instance6 = label(guiObject3, "Use Roblox's Report button too", 14, {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0.45, -12, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = textColor,
	TextScaled = true,
	ZIndex = 6,
}, 1.2)
new("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 9 }, instance6)

local guiObject4 = new(
	"Frame",
	{
		Name = "MessageBox",
		Position = UDim2.fromOffset(24, 340),
		Size = UDim2.new(1, -48, 0, 196),
		BackgroundColor3 = fromRGB(18, 18, 26),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 5,
	},
	object7
)
corner(guiObject4, 14)
local object18 = new(
	"UIStroke",
	{ Thickness = 2.5, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	guiObject4
)
inset(guiObject4, 14)
local textBox2 = new("TextBox", {
	Name = "Message", Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 1, -24), BackgroundTransparency = 1, Font = FredokaOne, TextSize = 20,
	TextColor3 = white, PlaceholderText = "Pick a category first...", PlaceholderColor3 = fromRGB(130, 128, 150), Text = "", ClearTextOnFocus = false,
	MultiLine = true, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6,
}, guiObject4)
local object19 = new("Frame", {
	Name = "CounterPill", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 542), Size = UDim2.fromOffset(118, 24),
	BackgroundColor3 = fromRGB(16, 16, 22), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 5,
}, object7)
corner(object19, 12)
new("UIStroke", { Thickness = 2, Color = result, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object19)
local guiObject5 = label(object19, "0 / " .. comma(FeedbackConfig.MaxChars), 16, {
	Size = UDim2.fromScale(1, 1),
	TextColor3 = textColor,
	ZIndex = 6,
}, 1.4)
local guiObject6 = label(object7, "", 17, {
	Position = UDim2.fromOffset(26, 542), Size = UDim2.new(1, -178, 0, 22), TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = fromRGB(255, 120, 110), TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 5,
}, 1.4)
local position = guiObject6.Position

local button = UIKit.Button(object7, {
	name = "Submit",
	size = UDim2.new(1, -48, 0, 62),
	position = UDim2.fromOffset(24, 578),
	colors = UIKit.C.Green,
	text = "SUBMIT",
	textSize = 32,
	z = 8,
})

local instance7 = label(object7, "Private: only the Spear an Egg! team can read your message.", 15, {
	Position = UDim2.fromOffset(24, 652),
	Size = UDim2.new(1, -48, 0, 20), TextColor3 = textColor,
	ZIndex = 5,
}, 1.2)
local guiObject7 = new(
	"Frame",
	{
		Name = "Result",
		Position = UDim2.fromOffset(0, 85),
		Size = UDim2.new(1, 0, 1, -85),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 50,
	},
	object7
)
UIKit.grad(guiObject7, fromRGB(44, 44, 58), fromRGB(22, 22, 30))
local guiObject8 = new("ImageLabel", {
	Image = "rbxassetid://112127736032554", BackgroundTransparency = 1, ImageColor3 = fromRGB(120, 230, 100), ImageTransparency = 0.5,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.fromOffset(330, 240), ZIndex = 51,
}, guiObject7)
local guiObject9 = new("ImageLabel", {
	BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 130),
	Size = UDim2.fromOffset(132, 132), ZIndex = 52,
}, guiObject7)
local instance8 = new("UIScale", {}, guiObject9)
local label3 = label(guiObject7, "THANK YOU!", 52, {
	Position = UDim2.fromOffset(0, 214),
	Size = UDim2.new(1, 0, 0, 60),
	ZIndex = 52,
}, 4.5)
local object20 = new(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new(fromRGB(206, 255, 150), fromRGB(96, 214, 70)) },
	label3
)
local guiObject10 = label(guiObject7, "", 22, {
	Position = UDim2.fromOffset(24, 280),
	Size = UDim2.new(1, -48, 0, 56),
	TextColor3 = textColor2,
	TextWrapped = true,
	ZIndex = 52,
}, 2)
local guiObject11 = label(guiObject7, "", 16, {
	Position = UDim2.fromOffset(24, 340),
	Size = UDim2.new(1, -48, 0, 20),
	TextColor3 = textColor,
	ZIndex = 52,
}, 1.2)
local button2 = UIKit.Button(guiObject7, {
	name = "Again",
	size = UDim2.new(0.5, -32, 0, 60),
	position = UDim2.new(0, 24, 1, -88),
	colors = UIKit.C.Blue,
	text = "SEND ANOTHER",
	textSize = 26,
	z = 55,
})
local button3 = UIKit.Button(guiObject7, {
	name = "Done",
	size = UDim2.new(0.5, -32, 0, 60),
	anchor = Vector2.new(1, 0),
	position = UDim2.new(1, -24, 1, -88),
	colors = UIKit.C.Green,
	text = "CLOSE",
	textSize = 26,
	z = 55,
})

local open2 = false
local flag = false
local endTime = 0
local err = ""
local function trimmedLen(text: string)
	return utf8.len(text:match("^%s*(.-)%s*$") or "") or #text
end
local function canSubmit(): boolean
	return lastKey ~= nil
		and not flag
		and os.clock() >= endTime
		and trimmedLen(textBox2.Text) >= FeedbackConfig.MinChars
end
local function setError(text: string, textColor: Color3?)
	err = text
	guiObject6.Text = text
	guiObject6.TextColor3 = textColor or fromRGB(255, 120, 110)
	if text ~= "" and not reducedMotion() then
		for i = 1, 3 do
			task.delay(
				(i - 1) * 0.05,
				function()
					guiObject6.Position = position + UDim2.fromOffset(if i % 2 == 1 then 6 else -6, 0)
				end
			)
		end
		task.delay(0.16, function() guiObject6.Position = position end)
	end
end
local function fn()
	paintTiles()
	local category = lastKey and FeedbackConfig.Categories[lastKey]
	guiObject2.Text = if category then category.Prompt else "Choose a category"
	textBox2.PlaceholderText = if category then category.Placeholder else "Pick a category first..."
	textBox2.TextEditable = category ~= nil
	guiObject3.Visible = lastKey == "Reports"
	instance5.Visible = lastKey ~= "Reports"
	instance5.Text = lastKey == "Bugs"
		and "Tip: say which world you were in and what you were doing, so we can find it fast."
		or lastKey == "Feedback" and "Ideas, improvements, things you love or don't: we read everything!"
		or "Bugs and glitches, player reports, or your ideas: pick what fits best."

	object18.Color = if category then category.Bot:Lerp(result, 0.35) else result
	local v = utf8.len(textBox2.Text) or #textBox2.Text
	guiObject5.Text = comma(v) .. " / " .. comma(FeedbackConfig.MaxChars)
	if v >= FeedbackConfig.MaxChars then
		guiObject5.TextColor3 = fromRGB(255, 110, 100)
	elseif v > FeedbackConfig.MaxChars * 0.9 then
		guiObject5.TextColor3 = fromRGB(255, 200, 90)
	else
		guiObject5.TextColor3 = textColor
	end
	local timeLeft = math.ceil(endTime - os.clock())
	if flag then
		button.setText("SENDING...")
	elseif timeLeft > 0 then
		button.setText(("WAIT %ds"):format(timeLeft))
	else
		button.setText("SUBMIT")
	end
	button.setColors(if canSubmit() then UIKit.C.Green else UIKit.C.Grey)
end
local function select(key: string)
	if not FeedbackConfig.Categories[key] or flag then return end
	if lastKey ~= key then UIFeedback.Play("Click") end
	lastKey = key
	if err ~= "" then
		setError("")
	end

	local value = valuesByKey[key]
	if value and not reducedMotion() then
		local uiScale = value.frame:FindFirstChildOfClass("UIScale")
		if uiScale then
			uiScale.Scale = 1.06
			tw(uiScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	fn()
end
for k, value in pairs(valuesByKey) do
	value.hit.Activated:Connect(function() select(k) end)
end

local debounce = false
textBox2:GetPropertyChangedSignal("Text"):Connect(function()
	if debounce then return end
	local result = utf8.len(textBox2.Text)
	if result and result > FeedbackConfig.MaxChars then
		debounce = true
		textBox2.Text = textBox2.Text:sub(1, utf8.offset(textBox2.Text, FeedbackConfig.MaxChars + 1) - 1)
		debounce = false
	elseif not result then
		debounce = true
		textBox2.Text = textBox2.Text:gsub("[\128-\255]+$", "")
		debounce = false
	end
	if err ~= "" and lastKey and trimmedLen(textBox2.Text) >= FeedbackConfig.MinChars then
		setError("")
	end

	fn()
end)
textBox:GetPropertyChangedSignal("Text"):Connect(function()
	local text = textBox.Text:gsub("[^%w_@]", "")
	if #text > 21 then text = text:sub(1, 21) end
	if text ~= textBox.Text then textBox.Text = text end
end)
textBox2.Focused:Connect(function()
	if lastKey then object18.Color = FeedbackConfig.Categories[lastKey].Top end
end)
textBox2.FocusLost:Connect(function() fn() end)
textBox.Focused:Connect(function() object17.Color = fromRGB(255, 206, 96) end)
textBox.FocusLost:Connect(function() object17.Color = result end)

local function showResult(id: string)
	local category = FeedbackConfig.Categories[lastKey or "Feedback"]
	guiObject9.Image = FeedbackConfig.Icons[lastKey or "Feedback"]
	guiObject8.ImageColor3 = category.Top
	guiObject10.Text = lastKey == "Bugs" and "Your bug report was saved. Thanks for helping us fix it!"
		or lastKey == "Reports" and "Your report was saved for our team to review."
		or "Your feedback was saved. Thanks for helping us improve the game!"

	guiObject11.Text = "Reference: " .. id
	object20.Color = ColorSequence.new(fromRGB(206, 255, 150), fromRGB(96, 214, 70))
	guiObject7.Visible = true
	UIFeedback.Play("Popup")
	if not reducedMotion() then
		instance8.Scale = 0.3
		tw(instance8, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		instance4.Scale = 1.25
		tw(instance4, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	pcall(function()
		if GuiService.SelectedObject then GuiService.SelectedObject = button3.hit end
	end)
end

local function doSubmit()
	if not canSubmit() then
		if not lastKey then
			setError("Pick a category first.", fromRGB(255, 200, 90))
		elseif trimmedLen(textBox2.Text) < FeedbackConfig.MinChars then
			setError(FeedbackConfig.Reasons.short, fromRGB(255, 200, 90))
		elseif os.clock() < endTime then
			setError(
				("Thanks! You can send another in %ds."):format(math.ceil(endTime - os.clock())),
				fromRGB(255, 200, 90)
			)
		end
		UIFeedback.Error()
		return
	end
	flag = true
	setError("")
	fn()
	local v = { cat = lastKey, msg = textBox2.Text, target = if lastKey == "Reports" then textBox.Text else nil }
	local success, result = pcall(function() return Feedback:InvokeServer("Submit", v) end)
	flag = false
	if success and type(result) == "table" and result.ok == true and type(result.id) == "string" then
		endTime = os.clock() + FeedbackConfig.Cooldown
		textBox2.Text = ""
		textBox.Text = ""
		fn()
		showResult(result.id)
		return
	end
	local reason = if success and type(result) == "table" then result.reason else "save"
	if reason == "cooldown" and type(result.wait) == "number" then
		endTime = os.clock() + result.wait
	end
	UIFeedback.Error()
	setError(FeedbackConfig.Reasons[reason] or FeedbackConfig.Reasons.bad)
	fn()
end
button.hit.Activated:Connect(function()
	UIFeedback.Play("Click")
	task.spawn(doSubmit)
end)
button2.hit.Activated:Connect(function()
	UIFeedback.Play("Click")
	guiObject7.Visible = false
	fn()
	pcall(function()
		if GuiService.SelectedObject then
			GuiService.SelectedObject = valuesByKey[lastKey or "Bugs"].hit
		end
	end)
end)

local currentText

local lastTextScaled
local function phoneText(textScaled: boolean)
	if lastTextScaled == textScaled then return end
	lastTextScaled = textScaled
	for _, value in pairs(valuesByKey) do
		value.hint.Visible = not textScaled
	end
	instance5.TextSize = 16
	instance5.TextScaled = textScaled
	local uiTextSizeConstraint = instance5:FindFirstChildOfClass("UITextSizeConstraint")
		or new("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 9 }, instance5)
	uiTextSizeConstraint.MaxTextSize = if textScaled then 23 else 16
	guiObject5.TextSize = if textScaled then 21 else 16
	guiObject6.TextSize = if textScaled then 23 else 17
	textBox2.TextSize = if textScaled then 26 else 20
	textBox.TextSize = if textScaled then 26 else 20
	local uiTextSizeConstraint2 = instance6:FindFirstChildOfClass("UITextSizeConstraint")
	if uiTextSizeConstraint2 then
		uiTextSizeConstraint2.MaxTextSize = if textScaled then 22 else 14
	end
	instance7.TextScaled = textScaled
	instance7.Size = UDim2.new(1, -48, 0, if textScaled then 26 else 20)
	local uiTextSizeConstraint3 = instance7:FindFirstChildOfClass("UITextSizeConstraint")
		or new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, instance7)
	uiTextSizeConstraint3.MaxTextSize = if textScaled then 24 else 15
end
local function fit()
	local vector = currentText or gui.AbsoluteSize
	if vector.X < 2 or vector.Y < 2 then return end
	local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled or vector.Y < 500
	local scale = math.min(vector.X * 0.94 / 720, vector.Y * (v and 0.97 or 0.9) / 700)
	object3.Scale = math.clamp(scale, 0.4, 1.1)
	phoneText(v and object3.Scale < 0.72)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

local heartbeatConnection
local fn2
local function open(): boolean
	if open2 then return true end
	if LocalPlayer:GetAttribute("IsThrowing") == true then return false end
	open2 = true
	MenuMotion.Opened("Feedback")
	UIFeedback.Open()
	pcall(function() UIFeedback.Focus(true) end)
	guiObject7.Visible = false
	if err ~= "" then
		setError("")
	end

	gui.Enabled = true
	object.Enabled = true
	fit()
	guiObject.BackgroundTransparency = 1
	tw(guiObject, MenuMotion.BLUR_IN or 0.2, { BackgroundTransparency = 0.5 })
	tw(instance, 0.3, { ImageTransparency = 0.58 })
	tw(instance2, 0.25, { BackgroundTransparency = 0.45 })
	MenuMotion.PlayOpen(instance3, object6)
	fn()
	task.spawn(function()
		local success, result = pcall(function() return Feedback:InvokeServer("Status") end)
		if success and type(result) == "table" and type(result.wait) == "number" and result.wait > 0 then
			endTime = math.max(endTime, os.clock() + result.wait)
		end
		if open2 then fn() end
	end)
	if heartbeatConnection then heartbeatConnection:Disconnect() end
	local elapsed = 0
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed >= 0.5 then
			elapsed = 0
			if os.clock() < endTime + 1 then fn() end
		end
	end)
	ContextActionService:BindActionAtPriority(
		"FeedbackClose",
		function(_, userInputState)
			if userInputState == Enum.UserInputState.Begin then fn2() end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.ButtonB
	)
	pcall(function()
		if require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
			GuiService.SelectedObject = valuesByKey[lastKey or "Bugs"].hit
		end
	end)
	return true
end
fn2 = function()
	if not open2 then return end
	open2 = false
	textBox2:ReleaseFocus()
	textBox:ReleaseFocus()
	UIFeedback.Close()
	pcall(function() UIFeedback.Focus(false) end)
	pcall(function() ContextActionService:UnbindAction("FeedbackClose") end)
	pcall(function()
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
			GuiService.SelectedObject = nil
		end
	end)
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	MenuMotion.Closed("Feedback")
	tw(guiObject, MenuMotion.CLOSE_TIME or 0.18, { BackgroundTransparency = 1 })
	tw(instance, MenuMotion.CLOSE_TIME or 0.18, { ImageTransparency = 1 })
	tw(instance2, MenuMotion.CLOSE_TIME or 0.18, { BackgroundTransparency = 1 })
	MenuMotion.PlayClose(instance3, object6, function()
		if not open2 then
			gui.Enabled = false
			object.Enabled = false
		end
	end)
end
result4.hit.Activated:Connect(function() fn2() end)
button3.hit.Activated:Connect(function()
	UIFeedback.Play("Click")
	fn2()
end)
MenuMotion.Register("Feedback", { gui = gui, close = function() fn2() end })
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(function()
	if LocalPlayer:GetAttribute("IsThrowing") == true then fn2() end
end)
fn()

local object21 = new("BindableFunction", { Name = "FeedbackApi" }, script)
function object21.OnInvoke(kind: string, text)
	if kind == "Open" then return open() end
	if kind == "Close" then
		fn2()
		return true
	end
	if kind == "Toggle" then
		if open2 then
			fn2()
		else
			open()
		end
		return open2
	end
	if RunService:IsStudio() then
		if kind == "Select" then
			select(text)
			return lastKey
		elseif kind == "SetText" then
			textBox2.Text = tostring(text)
			return guiObject5.Text
		elseif kind == "SetTarget" then
			textBox.Text = tostring(text)
			return textBox.Text
		elseif kind == "Submit" then
			doSubmit()
			return { result = guiObject7.Visible, error = err, id = guiObject11.Text }
		elseif kind == "Fit" then
			currentText = text
			fit()
			return object3.Scale
		elseif kind == "State" then
			return {
				open = open2, selected = lastKey, counter = guiObject5.Text, submit = canSubmit(), error = err, result = guiObject7.Visible,
				userRow = guiObject3.Visible, prompt = guiObject2.Text, scale = object3.Scale, len = utf8.len(textBox2.Text),
			}
		end
	end
	return nil
end