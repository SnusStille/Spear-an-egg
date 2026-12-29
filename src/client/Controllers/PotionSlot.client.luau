-- Keep the standalone rotating 9 Robux offer off the HUD. The shop and
-- timers for already active boosts are independent of this shortcut.
local SHOW_POTION_SLOT = false
if not SHOW_POTION_SLOT then return end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local success, result = pcall(function() return require(Shared:WaitForChild("UIFeedback")) end)
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local color = Color3.fromRGB(16, 18, 28)
local config = {
	XP = {
		Key = "TrainingPotion", Boost = "Power", Title = "x2 POWER", Icon = "rbxassetid://91888380548629",
		Top = Color3.fromRGB(255, 128, 146), Bot = Color3.fromRGB(196, 36, 70), Rim = Color3.fromRGB(255, 196, 206),
	},
	LUCK = {
		Key = "LuckPotion", Boost = "Luck", Title = "x2 LUCK", Icon = "rbxassetid://129999605379344",
		Top = Color3.fromRGB(150, 246, 128), Bot = Color3.fromRGB(30, 150, 66), Rim = Color3.fromRGB(206, 255, 190),
	},
}
local dict = { TrainingPotion = 9, LuckPotion = 9 }

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local font = HudStyle.FONT or Enum.Font.FredokaOne

local MainHUD = PlayerGui:WaitForChild("MainHUD", 60)
local rightRail = MainHUD and MainHUD:WaitForChild("RightRail", 30)
if not rightRail then return end
local PurchaseController = script.Parent:WaitForChild("PurchaseController", 30)
local purchaseApi = PurchaseController and PurchaseController:WaitForChild("PurchaseApi", 30)
local success2, result2 = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local robux = if success2 and result2.Robux then result2.Robux else "rbxasset://textures/ui/common/robux@3x.png"

local frame = new("Frame", {
	Name = "PotionSlot",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(87, 481),
	Size = UDim2.fromOffset(86, 86),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, rightRail)
local uiScale = new("UIScale", { Name = "Selected" }, frame)
local frame2 = new("Frame", {
	Name = "Body",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 6, 1, 6),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, frame)
local scale = new("UIScale", { Name = "Press" }, frame2)
local frame3 = new("Frame", {
	Name = "Shadow",
	Position = UDim2.fromOffset(0, 3),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = color,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	ZIndex = 1,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(0, 17) }, frame3)
local canvasGroup = new("CanvasGroup", {
	Name = "Card",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = color,
	BorderSizePixel = 0,
	ZIndex = 2,
}, frame2)
new("UICorner", { CornerRadius = UDim.new(0, 17) }, canvasGroup)
local uiScale2 = new("UIScale", {}, canvasGroup)

local frame4 = new("Frame", {
	Name = "Lip",
	Position = UDim2.fromOffset(3, 3),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 2,
}, canvasGroup)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame4)
local frame5 = new("Frame", {
	Name = "Face",
	Position = UDim2.fromOffset(3, 3),
	Size = UDim2.new(1, -6, 1, -10),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	ZIndex = 3,
}, canvasGroup)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame5)
local uiGradient = new("UIGradient", { Rotation = 90 }, frame5)
local uiStroke = new(
	"UIStroke",
	{ Thickness = 2.2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
	frame5
)
local frame6 = new("Frame", {
	Name = "Hover",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 12,
}, frame5)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame6)
local frame7 = new("Frame", {
	Name = "Gloss",
	Position = UDim2.fromOffset(6, 4),
	Size = UDim2.new(1, -12, 0, 22),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.82,
	BorderSizePixel = 0,
	ZIndex = 4,
}, frame5)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame7)

local imageLabel = new("ImageLabel", {
	Name = "Potion",
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 20),
	Size = UDim2.fromOffset(57, 57),
	ZIndex = 6,
}, frame5)
local uiScale3 = new("UIScale", {}, imageLabel)

local textLabel = new("TextLabel", {
	Name = "Title", BackgroundTransparency = 1, Font = font, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.new(1, -4, 0, 15),
	TextScaled = true,
	ZIndex = 8,
	Text = "",
}, frame5)
new("UITextSizeConstraint", { MaxTextSize = 16 }, textLabel)
new("UIStroke", { Thickness = 1.6, Color = color }, textLabel)

local frame8 = new("Frame", {
	Name = "Price",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -2),
	Size = UDim2.new(1, -6, 0, 23),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 7,
}, frame5)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, frame8)
local frame9 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 }, frame8)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 4),
}, frame9)
new("ImageLabel", {
	Name = "Robux",
	BackgroundTransparency = 1,
	Image = robux,
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromOffset(19, 19),
	LayoutOrder = 1,
	ZIndex = 9,
}, frame9)
local textLabel2 = new("TextLabel", {
	BackgroundTransparency = 1,
	Font = font,
	TextSize = 24,
	TextColor3 = Color3.new(1, 1, 1),
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 23),
	LayoutOrder = 2,
	ZIndex = 9,
	Text = "",
}, frame9)
new("UIStroke", { Thickness = 1.6, Color = color }, textLabel2)

new("UIStroke", { Thickness = 2, Color = color }, new("TextLabel", {
	Name = "Duration", BackgroundTransparency = 1, Font = font, TextSize = 17, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, 7), Size = UDim2.new(1, 10, 0, 18),
	ZIndex = 3,
	Text = "15 MIN",
}, frame))
local _ = { Visible = false }
local textButton = new("TextButton", {
	Name = "Button",
	Text = "",
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 10,
}, frame)
local textButton2 = new("TextButton", {
	Name = "Odds", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Color3.fromRGB(250, 250, 255),
	Text = "%",
	Font = font, TextSize = 17, TextColor3 = color,
	AutoButtonColor = false,
	Visible = false,
	ZIndex = 14,
}, frame)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, textButton2)
new("UIStroke", { Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textButton2)

local function luckOk(): boolean
	return LocalPlayer:GetAttribute("SpinPaidAllowed") ~= false
end
local function bought(p): boolean
	return LocalPlayer:GetAttribute("PotionBought_" .. p.Key) == true
end
local function list()
	local list2 = {}
	if not bought(config.XP) then
		table.insert(list2, config.XP)
	end
	if luckOk() and not bought(config.LUCK) then
		table.insert(list2, config.LUCK)
	end
	return list2
end

local v
local function paint(data)
	uiGradient.Color = ColorSequence.new(data.Top, data.Bot)
	uiStroke.Color = data.Rim
	frame4.BackgroundColor3 = data.Bot:Lerp(Color3.new(0, 0, 0), 0.45)
	imageLabel.Image = data.Icon
	textButton2.Visible = false
	frame8.BackgroundColor3 = data.Bot:Lerp(Color3.new(0, 0, 0), 0.45)
	textLabel.Text = data.Title
	textLabel2.Text = tostring(dict[data.Key] or 9)
end
local flag = false
local function swapTo(data, flag2: boolean)
	if not flag2 or not v then
		v = data
		paint(data)
		return
	end
	flag = true
	local tweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(canvasGroup, tweenInfo, { GroupTransparency = 1 }):Play()
	TweenService:Create(uiScale2, tweenInfo, { Scale = 0.9 }):Play()
	TweenService:Create(uiScale3, tweenInfo, { Scale = 0.6 }):Play()
	task.wait(0.17)
	v = data
	paint(data)
	local tweenInfo2 = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(canvasGroup, tweenInfo2, { GroupTransparency = 0 }):Play()
	TweenService:Create(uiScale2, tweenInfo2, { Scale = 1 }):Play()
	TweenService:Create(uiScale3, tweenInfo2, { Scale = 1 }):Play()
	task.wait(0.25)
	flag = false
end
local key = 0
local function refresh(flag: boolean)
	local list2 = list()

	frame.Visible = #list2 > 0 and (tonumber(LocalPlayer:GetAttribute("TutorialStep")) or 0) == 0
	if #list2 == 0 then
		v = nil
		return
	end
	local index = if v then table.find(list2, v) else nil
	if not index then
		key = 1
		task.spawn(swapTo, list2[1], v ~= nil)
		return
	end
	if flag and #list2 > 1 then
		key = index % #list2 + 1
		task.spawn(swapTo, list2[key], true)
	end
end

local LivePrice = require(Shared:WaitForChild("LivePrice"))
for k in pairs(dict) do
	LivePrice.Bind(k, nil, function(p: number): boolean
		if not frame.Parent then return false end
		dict[k] = p
		if v and not flag then paint(v) end
		return true
	end)
end

local result3 = false
local endTime = 0

textButton:SetAttribute("NoPressShade", true)
if success then pcall(function() result.Bind(textButton, { scale = scale }) end) end
local function hoverLook(flag: boolean)
	TweenService:Create(frame6, TweenInfo.new(if flag then 0.1 else 0.14), {
		BackgroundTransparency = if flag then 0.86 else 1,
	}):Play()
	TweenService:Create(uiScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
		Scale = if flag then 1.04 else 1,
	}):Play()
end
textButton.MouseEnter:Connect(function()
	result3 = true
	if UserInputService.MouseEnabled and UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
		hoverLook(true)
	end
end)
textButton.MouseLeave:Connect(function()
	result3 = false
	hoverLook(false)
end)
textButton.MouseButton1Down:Connect(function() endTime = os.clock() + 3 end)
textButton2.MouseEnter:Connect(function() result3 = true end)
textButton2.MouseLeave:Connect(function() result3 = false end)
textButton2.Activated:Connect(function()
	if not purchaseApi or not v or v.Key ~= "LuckPotion" then return end
	endTime = os.clock() + 20
	if success then pcall(function() result.Play("Click") end) end
end)
local activated = false
textButton.Activated:Connect(function()
	if activated or not v or not purchaseApi or flag then return end
	activated = true
	endTime = os.clock() + 6
	local key = v.Key

	if key == "LuckPotion" then
		local robuxShopController = script.Parent:FindFirstChild("RobuxShopController")
		local robuxShopApi = robuxShopController and robuxShopController:FindFirstChild("RobuxShopApi")
		if robuxShopApi then
			pcall(function() robuxShopApi:Invoke("Open") end)
			task.wait(0.45)
			pcall(function() robuxShopApi:Invoke("Jump", "Potions") end)
		end
	else
		pcall(function() purchaseApi:Invoke("Buy", key) end)
	end
	task.wait(1)
	activated = false
end)

for _, attributeName in ipairs({
	"PotionBought_TrainingPotion",
	"PotionBought_LuckPotion",
	"SpinPaidAllowed",
	"TutorialStep",
}) do
	LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
		if not flag then refresh(false) end
	end)
end
refresh(false)

local UserInputService2 = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local function pointerOver(): boolean
	if not UserInputService2.MouseEnabled or UserInputService2:GetLastInputType() == Enum.UserInputType.Touch then
		return false
	end
	local mouseLocation = UserInputService2:GetMouseLocation()

	local absolutePosition = frame.AbsolutePosition
	local absoluteSize = frame.AbsoluteSize
	return mouseLocation.X >= absolutePosition.X
		and mouseLocation.X <= absolutePosition.X + absoluteSize.X
		and mouseLocation.Y >= absolutePosition.Y
		and mouseLocation.Y <= absolutePosition.Y + absoluteSize.Y
end

local lastTime = os.clock()
while frame.Parent do
	task.wait(0.5)
	result3 = pointerOver()
	if result3 or os.clock() < endTime or flag then
		lastTime = os.clock()
	elseif os.clock() - lastTime >= 10 then
		lastTime = os.clock()
		refresh(true)
	end
	if os.clock() % 2 < 0.5 then
		TweenService:Create(imageLabel, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Rotation = if imageLabel.Rotation > 0 then -6 else 6,
		}):Play()
	end
end