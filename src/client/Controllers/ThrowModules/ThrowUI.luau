local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local HudStyle = require(Shared:WaitForChild("HudStyle"))
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
require(Shared:WaitForChild("NumberFormat"))
local RarityRatingConfig = require(Shared:WaitForChild("RarityRatingConfig"))
local CounterTicks = require(script.Parent:WaitForChild("CounterTicks"))
local WorldAnnouncer = require(script.Parent:WaitForChild("WorldAnnouncer"))

local ThrowUI = {}

local throwHUD
local throwButton
local hint
local luckCounter
local guiObject
local uiScale
local glass
local uiStroke
local uiGradient
local text
local guiObject2

local FredokaOne = Enum.Font.FredokaOne

local function stroke(parent, thickness: number, color: Color3?)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color or Color3.fromRGB(35, 25, 15)
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	uiStroke.Parent = parent
	return uiStroke
end

local ramp = { Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 136, 36) }
local function rampFor(p)
	if not p or (p.Order or 1) <= 1 or not p.Accent then return ramp end
	local accent = p.Accent
	return { accent:Lerp(Color3.new(1, 1, 1), 0.62), accent:Lerp(Color3.new(1, 1, 1), 0.05) }
end
local entry = ramp[2]

function ThrowUI.Create(onActivated)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local playerGuiThrowHUD = playerGui:FindFirstChild("ThrowHUD")
	if playerGuiThrowHUD then playerGuiThrowHUD:Destroy() end
	throwHUD = Instance.new("ScreenGui")
	throwHUD.Name = "ThrowHUD"
	throwHUD.ResetOnSpawn = false
	throwHUD.IgnoreGuiInset = true
	throwHUD.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	throwHUD.DisplayOrder = 7

	throwButton = Instance.new("TextButton")
	throwButton.Name = "ThrowButton"
	throwButton.AnchorPoint = Vector2.new(0.5, 1)
	throwButton.Position = UDim2.new(0.5, 0, 1, -110)
	throwButton.Size = UDim2.fromOffset(170, 58)
	throwButton.BackgroundColor3 = Color3.fromRGB(88, 214, 96)
	throwButton.AutoButtonColor = true
	throwButton.Font = FredokaOne
	throwButton.Text = "Throw"
	throwButton.TextSize = 30
	throwButton.TextColor3 = Color3.new(1, 1, 1)
	throwButton.Visible = false
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 12)
	uiCorner.Parent = throwButton
	local uiStroke2 = stroke(throwButton, 3, Color3.fromRGB(30, 110, 40))
	uiStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke(throwButton, 2.5, Color3.fromRGB(30, 110, 40))
	throwButton.Activated:Connect(onActivated)
	throwButton.Parent = throwHUD

	hint = Instance.new("TextLabel")
	hint.Name = "Hint"
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.Position = UDim2.new(0.5, 0, 1, -120)
	hint.Size = UDim2.fromOffset(420, 30)
	hint.BackgroundTransparency = 1
	hint.Font = FredokaOne
	hint.TextSize = 22
	hint.TextColor3 = Color3.new(1, 1, 1)
	hint.Text = "Stand on the throw line to throw"
	hint.Visible = false
	stroke(hint, 2)
	hint.Parent = throwHUD

	luckCounter = Instance.new("Frame")
	luckCounter.Name = "LuckCounter"
	luckCounter.AnchorPoint = Vector2.new(0.5, 0)
	luckCounter.Position = UDim2.new(0.5, 0, 0, 40)
	luckCounter.Size = UDim2.fromOffset(330, 104)
	luckCounter.BackgroundTransparency = 1
	luckCounter.Visible = false
	local fit = Instance.new("UIScale")
	fit.Name = "Fit"
	fit.Parent = luckCounter
	pcall(function() HudStyle.BindScale(fit) end)
	local pop = Instance.new("Frame")
	pop.Name = "Pop"
	pop.BackgroundTransparency = 1
	pop.Size = UDim2.fromScale(1, 1)
	pop.Parent = luckCounter
	uiScale = Instance.new("UIScale")
	uiScale.Parent = pop
	glass = Instance.new("Frame")
	glass.Name = "Glass"
	glass.Size = UDim2.fromScale(1, 1)
	glass.BackgroundColor3 = Color3.fromRGB(235, 248, 255)
	glass.BackgroundTransparency = 0.78
	glass.ZIndex = 1
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 30)
	uiCorner2.Parent = glass
	uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.Transparency = 0.7
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = glass
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Rotation = 90
	uiGradient2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 0.55),
	})
	uiGradient2.Parent = glass
	glass.Parent = pop
	guiObject = HudStyle.Text(pop, {
		text = "x1", size = 66, ramp = ramp, strokeT = 5.5, shadow = 4,
		position = UDim2.fromOffset(0, 4), sizeU = UDim2.new(1, 0, 0, 70), name = "Value", z = 3,
	})
	uiGradient = guiObject:FindFirstChildOfClass("UIGradient")
	text = HudStyle.Text(pop, {
		text = "LUCK", size = 22, strokeT = 3, shadow = 2,
		position = UDim2.fromOffset(0, 72), sizeU = UDim2.new(1, 0, 0, 24),
		name = "LuckLabel",
		z = 3,
	})
	guiObject2 = HudStyle.Text(pop, {
		text = "+ ×100 VOID SPEAR LUCK", size = 18, strokeT = 3, shadow = 2,
		ramp = { Color3.fromRGB(255, 240, 150), Color3.fromRGB(246, 180, 40) },
		position = UDim2.fromOffset(0, 100), sizeU = UDim2.new(1, 0, 0, 20), name = "VoidTag", z = 3,
	})
	guiObject2.Visible = false
	luckCounter:GetPropertyChangedSignal("Visible"):Connect(function()
		if not luckCounter.Visible then return end
		local character = Players.LocalPlayer.Character
		guiObject2.Text = "+ ×100 VOID SPEAR LUCK"
		guiObject2.Visible = character ~= nil and character:GetAttribute("SpearId") == "Void_Spear"
	end)
	luckCounter.Parent = throwHUD

	WorldAnnouncer.Crossed.Event:Connect(function(p)
		local ramp = rampFor(p)
		entry = ramp[2]
		if uiGradient then uiGradient.Color = ColorSequence.new(ramp[1], ramp[2]) end
	end)

	throwHUD.Parent = playerGui
end

function ThrowUI.SetReady(_: boolean, _: boolean)
	throwButton.Visible = false
	hint.Visible = false
end

function ThrowUI.HideControls()
	throwButton.Visible = false
	hint.Visible = false
end

function ThrowUI.FlashHint(text: string)
	pcall(function()
		require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UIFeedback")).Error()
	end)
	hint.Text = text
	hint.Visible = true
	task.delay(1.5, function()
		hint.Text = "Stand on the throw line to throw"
	end)
end

local list = { "", "K", "M", "B", "T", "Qd", "Qn" }
function ThrowUI.Format(value: number)
	local clamped = math.max(1, value)
	if clamped < 100 then return ("%.2fX"):format(math.floor(clamped * 100 + 1e-6) / 100) end
	if clamped < 1000 then return ("%.1fX"):format(math.floor(clamped * 10 + 1e-6) / 10) end
	local count = 0
	while count < #list - 1 and clamped >= 1000 ^ (count + 1) * 0.9999999 do
		count += 1
	end
	local ratio = clamped / 1000 ^ count

	local text
	if ratio < 10 then
		text = ("%.2f"):format(math.floor(ratio * 100 + 1e-6) / 100)
	elseif ratio < 100 then
		text = ("%.1f"):format(math.floor(ratio * 10 + 1e-6) / 10)
	else
		text = tostring(math.floor(ratio + 1e-6))
	end
	return text .. list[count + 1] .. "X"
end

local text2 = ""
local v = 1
local lastTime = 0
local tween
local function pop(scale: number, duration: number)
	if tween then tween:Cancel() end
	uiScale.Scale = scale
	tween = TweenService:Create(uiScale, TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	})
	tween:Play()
end

local function glow(x: number)
	uiStroke.Color = entry:Lerp(Color3.new(1, 1, 1), 0.35)
	uiStroke.Thickness = x * 3 + 2
	uiStroke.Transparency = 0.15
	TweenService:Create(
		uiStroke,
		TweenInfo.new(x * 0.3 + 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Transparency = 0.7, Thickness = 2, Color = Color3.new(1, 1, 1) }
	):Play()
end
local function magnitude(x: number): number
	return math.floor(math.log10(math.max(1, x)) / 3 + 1e-9)
end

local function setLuck(p: number, luck: number): boolean
	local formatted = ThrowUI.Format(p)
	if formatted == text2 then return false end
	local magnitude2 = magnitude(v)
	text2 = formatted
	v = p
	guiObject.Text = formatted
	local now = os.clock()

	if magnitude(p) > magnitude2 then
		pop(1.3, 0.42)
		glow(1)
		lastTime = now
	elseif now - lastTime > 0.09 then
		lastTime = now
		pop(math.min(5, magnitude(p)) * 0.03 + 1.04, 0.12)
	end
	CounterTicks.Tick(luck)
	return true
end

local function showWidget()
	if luckCounter.Visible then return end
	luckCounter.Visible = true
	for _, descendant in ipairs(luckCounter:GetDescendants()) do
		if descendant:IsA("UIStroke") then
			descendant.Transparency = if descendant.Parent == glass then 0.7 else 0
		elseif descendant:IsA("TextLabel") then
			descendant.TextTransparency = 0
		elseif descendant:IsA("ImageLabel") then
			descendant.ImageTransparency = 0
		end
	end
	glass.BackgroundTransparency = 0.78
end

local function zoneAt(x: number)
	local zones = ZoneConfig.Zones
	for _, zone in ipairs(zones) do
		if x < zone.EndDistance then return zone end
	end
	return zones[#zones]
end

local v2 = 1
function ThrowUI.ShowCounter(p: number, value: number?, value2: number?)
	if not luckCounter.Visible then
		CounterTicks.Reset()
		text2 = ""
		v = 1
		entry = ramp[2]
		if uiGradient then uiGradient.Color = ColorSequence.new(ramp[1], ramp[2]) end
		showWidget()
		guiObject.Text = ThrowUI.Format(1)
		text2 = guiObject.Text
		pop(0.6, 0.3)
	end
	local clamped = math.clamp(value or 0, 0, 1)
	if type(value2) == "number" and value2 == value2 and value2 >= 1 and value2 < math.huge then
		v2 = value2
	else
		local result = zoneAt(p)
		v2 = math.max(v, RarityRatingConfig.WorldLuckOf(result and result.Id) * ThrowMath.LuckForDistance(p))
		clamped = 1
	end
	local max = math.max(v, v2 ^ clamped ^ 1.3)
	setLuck(max, clamped)
end

function ThrowUI.HideCounter()
	luckCounter.Visible = false
	CounterTicks.Reset()
	WorldAnnouncer.Clear(0)
end

function ThrowUI.ShowResult(p: number, _: string, _: Color3?, value: number?, value2: number?, _: number?)
	showWidget()
	local v
	if type(value2) == "number" and value2 >= 1 then
		v = value2
	else
		v = RarityRatingConfig.WorldLuckOf((zoneAt(p) or {}).Id)
	end
	local product = v * (if type(value) == "number" and value >= 1 then value else ThrowMath.LuckForDistance(p))
	setLuck(product, 1)
	text2 = ThrowUI.Format(product)
	guiObject.Text = text2
	pop(1.25, 0.45)
	glow(0.6)
	CounterTicks.Final()
end

function ThrowUI.HideResult()
	WorldAnnouncer.Clear(0.3)
	if not luckCounter.Visible then return end
	local tweenInfo = TweenInfo.new(0.3)
	for _, descendant in ipairs(luckCounter:GetDescendants()) do
		if descendant:IsA("UIStroke") then
			TweenService:Create(descendant, tweenInfo, { Transparency = 1 }):Play()
		elseif descendant:IsA("TextLabel") then
			TweenService:Create(descendant, tweenInfo, { TextTransparency = 1 }):Play()
		elseif descendant:IsA("ImageLabel") then
			TweenService:Create(descendant, tweenInfo, { ImageTransparency = 1 }):Play()
		end
	end
	TweenService:Create(glass, tweenInfo, { BackgroundTransparency = 1 }):Play()
	task.delay(0.3, function() luckCounter.Visible = false end)
end

return ThrowUI