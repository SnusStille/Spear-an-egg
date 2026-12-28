local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local MeterSfx = require(script.Parent:WaitForChild("MeterSfx"))

local PowerMeter = {}

local list = { 560, 540, 128, 128 }
local list2 = { 480, 540, 64, 64 }

local FredokaOne = Enum.Font.FredokaOne
local color = Color3.fromRGB(24, 22, 30)
local white = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(110, 225, 255)
local color3 = Color3.fromRGB(20, 90, 255)

local function Y(value: number): number
	return 474 - math.clamp(value, 0, 1) * 422
end

local list3 = {
	{ 0, Color3.fromRGB(255, 18, 18) }, { 0.16, Color3.fromRGB(255, 118, 0) }, { 0.32, Color3.fromRGB(255, 228, 0) },
	{ 0.48, Color3.fromRGB(0, 226, 40) }, { 0.62, Color3.fromRGB(0, 214, 255) }, { 0.76, Color3.fromRGB(16, 76, 255) },
	{ 0.89, Color3.fromRGB(150, 24, 255) }, { 1, Color3.fromRGB(255, 30, 196) },
}
local function regionColor(value: number)
	value = math.clamp(value, 0, 1)
	for i = 1, #list3 - 1 do
		local item, item2 = list3[i], list3[i + 1]
		if value <= item2[1] then
			return item[2]:Lerp(item2[2], (value - item[1]) / (item2[1] - item[1]))
		end
	end
	return list3[#list3][2]
end

local function percentAt(value: number): number
	return math.clamp(math.floor(value * 100 + 0.5), 1, 100)
end

local parent
local uiScale
local guiObject
local instance
local parent2
local parent3
local uiGradient
local uiStroke
local guiObject2
local guiObject3
local guiObject4
local parent4
local guiObject5
local instance2
local uiStroke2
local guiObject6
local label2
local guiObject7
local instance3
local uiStroke3
local guiObject8
local uiStroke4
local instance4
local guiObject9
local guiObject10
local instance5
local parent5
local guiObjects = {}

local sum = 0
local v = false
local duration = 0
local flag = false
local lastForced = false
local flag2 = false
local flag3 = false
local lastTime = 0
local valueAtPosition = 0
local v2 = 0
local lastValue = -1
local renderSteppedConnection
local tween2
local count = 0

local function tween(instance, duration: number, goal, p, p2)
	local tween3 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween3:Play()
	return tween3
end

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end

local function frame(
	name: string,
	parent,
	xOffset: number,
	yOffset: number,
	xOffset2: number,
	yOffset2: number,
	backgroundColor: Color3,
	backgroundTransparency: number?
)
	return new("Frame", {
		Name = name, Position = UDim2.fromOffset(xOffset, yOffset), Size = UDim2.fromOffset(xOffset2, yOffset2), BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency or 0,
		BorderSizePixel = 0,
	}, parent)
end
local function sprite(name: string, parent, list, xOffset: number, yOffset: number, imageTransparency: number?)
	return new("ImageLabel", {
		Name = name, BackgroundTransparency = 1, Image = "rbxassetid://80391265579957", ImageRectOffset = Vector2.new(list[1], list[2]),
		ImageRectSize = Vector2.new(list[3], list[4]), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(xOffset, yOffset),
		ImageTransparency = imageTransparency or 0,
	}, parent)
end
local function label(
	name: string,
	parent,
	text: string,
	textSize: number,
	textColor: Color3,
	color: Color3,
	thickness: number
)
	local textLabel = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = textColor,
	}, parent)
	new("UIStroke", { Thickness = thickness, Color = color, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	return textLabel
end

local function updateBaseScale()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	uiScale.Scale = math.clamp(math.min(viewportSize.Y / 720, viewportSize.X / 900), 0.6, 1.8)
end

local function playSound(soundId: string, volume: number, playbackSpeed: number)
	local sound = new("Sound", {
		SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX"),
		SoundId = soundId,
		Volume = volume,
		PlaybackSpeed = playbackSpeed,
	}, parent)
	sound:Play()
	sound.Ended:Connect(function() sound:Destroy() end)
	task.delay(3, function()
		if sound.Parent then sound:Destroy() end
	end)
end

local function rainbowSequence(): ColorSequence
	local colorSequenceKeypoints = {}
	for i = #list3, 1, -1 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(1 - list3[i][1], list3[i][2]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local function rounded(parent)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent)
end

local function build()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local powerMeterGui = playerGui:FindFirstChild("PowerMeterGui")
	if powerMeterGui then powerMeterGui:Destroy() end
	parent = new("ScreenGui", {
		Name = "PowerMeterGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	guiObject9 = frame("Flash", parent, 0, 0, 0, 0, white, 1)
	guiObject9.Size = UDim2.fromScale(1, 1)

	local guiObject11 = frame("Anchor", parent, 0, 0, 380, 540, white, 1)
	guiObject11.AnchorPoint = Vector2.new(0.5, 0.5)
	guiObject11.Position = UDim2.fromScale(0.625, 0.47)
	uiScale = new("UIScale", {}, guiObject11)

	guiObject = new("CanvasGroup", {
		Name = "Meter",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = 1,
		Visible = false,
	}, guiObject11)
	instance = new("UIScale", {}, guiObject)

	guiObject2 = sprite("Halo", guiObject, list, 148, 492, 1)
	guiObject2.Position = UDim2.fromOffset(190, 263)
	guiObject2.ImageColor3 = color2
	local parent6 = frame("Shadow", guiObject, 165, 57, 58, 422, color, 0.7)
	rounded(parent6)

	parent2 = frame("Tube", guiObject, 161, 52, 58, 422, white, 0)
	rounded(parent2)
	new("UIGradient", { Rotation = 90, Color = rainbowSequence() }, parent2)
	local parent7 = frame("Dim", parent2, 0, 0, 0, 0, Color3.fromRGB(10, 8, 22), 0.42)
	parent7.Size = UDim2.fromScale(1, 1)
	rounded(parent7)
	parent3 = frame("FillClip", parent2, 0, 0, 0, 0, white, 1)
	parent3.AnchorPoint = Vector2.new(0, 1)
	parent3.Position = UDim2.fromScale(0, 1)
	parent3.Size = UDim2.new(1, 0, 0, 0)
	parent3.ClipsDescendants = true
	local guiObject12 = frame("Energy", parent3, 0, 0, 58, 422, white, 0)
	guiObject12.AnchorPoint = Vector2.new(0, 1)
	guiObject12.Position = UDim2.fromScale(0, 1)
	rounded(guiObject12)
	new("UIGradient", { Rotation = 90, Color = rainbowSequence() }, guiObject12)
	local guiObject13 = frame("Flow", parent3, 0, 0, 58, 422, white, 0)
	guiObject13.AnchorPoint = Vector2.new(0, 1)
	guiObject13.Position = UDim2.fromScale(0, 1)
	rounded(guiObject13)
	uiGradient = new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 1), NumberSequenceKeypoint.new(0.15, 0.62),
			NumberSequenceKeypoint.new(0.2, 1), NumberSequenceKeypoint.new(0.43, 1), NumberSequenceKeypoint.new(0.48, 0.66),
			NumberSequenceKeypoint.new(0.53, 1), NumberSequenceKeypoint.new(0.76, 1), NumberSequenceKeypoint.new(0.81, 0.62),
			NumberSequenceKeypoint.new(0.86, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, guiObject13)
	local parent8 = frame("Shade", parent2, 0, 0, 0, 0, Color3.new(0, 0, 0), 0)
	parent8.Size = UDim2.fromScale(1, 1)
	rounded(parent8)
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.25, 1),
			NumberSequenceKeypoint.new(0.68, 1), NumberSequenceKeypoint.new(1, 0.55),
		}),
	}, parent8)
	local parent9 = frame("Gloss", parent2, 0, 0, 0, 0, white, 0)
	parent9.Position = UDim2.new(0.17, 0, 0, 12)
	parent9.Size = UDim2.new(0, 7, 1, -24)
	rounded(parent9)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(1, 0.8),
		}),
	}, parent9)
	for i = 1, 6 do
		local guiObject14 = frame("Segment", parent2, 0, 0, 0, 3, color, 0.12)
		guiObject14.AnchorPoint = Vector2.new(0, 0.5)
		guiObject14.Position = UDim2.new(0, 2, i / 7, 0)
		guiObject14.Size = UDim2.new(1, -4, 0, 3)
	end
	uiStroke = new("UIStroke", { Thickness = 4, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent2)
	local result = Y(ThrowMath.PerfectPosition)
	guiObject4 = frame("PerfectGlow", guiObject, 153, result - 3.5, 74, 7, Color3.fromRGB(255, 240, 190), 0.55)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject4)
	guiObject3 = frame("PerfectZone", guiObject, 154, result - 1.5, 72, 3, white, 0.05)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject3)

	guiObject4.Visible = false
	guiObject3.Visible = false

	parent5 = frame("FX", guiObject, 0, 0, 380, 540, white, 1)
	for _ = 1, 14 do
		local guiObject14 = sprite("Spark", parent5, list2, 14, 14, 1)
		guiObject14.Visible = false
		table.insert(guiObjects, guiObject14)
	end
	guiObject10 = sprite("Burst", guiObject, list, 200, 200, 1)
	guiObject10.Position = UDim2.fromOffset(190, 62)
	guiObject10.ImageColor3 = Color3.fromRGB(205, 245, 255)
	instance5 = new("UIScale", {}, guiObject10)

	parent4 = frame("Indicator", guiObject, 190, Y(0), 0, 0, white, 1)
	guiObject6 = frame("Glow", parent4, 0, 0, 94, 24, white, 0.72)
	guiObject6.AnchorPoint = Vector2.new(0.5, 0.5)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject6)
	guiObject5 = frame("Bar", parent4, 0, 0, 80, 15, white)
	guiObject5.AnchorPoint = Vector2.new(0.5, 0.5)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, guiObject5)
	uiStroke2 = new(
		"UIStroke",
		{ Thickness = 2.5, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		guiObject5
	)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, Color3.fromRGB(214, 220, 236)) }, guiObject5)
	instance2 = new("UIScale", {}, guiObject5)
	label2 = label("Value", parent4, "1%", 30, white, color, 2.8)
	label2.AnchorPoint = Vector2.new(0, 0.5)
	label2.Position = UDim2.fromOffset(47, 0)
	label2.Size = UDim2.fromOffset(90, 34)
	label2.TextXAlignment = Enum.TextXAlignment.Left

	guiObject7 = label("Prompt", guiObject, "TAP TO THROW!", 32, white, color, 3)
	guiObject7.AnchorPoint = Vector2.new(0.5, 0)
	guiObject7.Position = UDim2.fromOffset(190, 495)
	guiObject7.Size = UDim2.fromOffset(380, 40)
	instance3 = new("UIScale", {}, guiObject7)
	uiStroke3 = guiObject7:FindFirstChildOfClass("UIStroke")

	guiObject8 = label("PerfectTag", guiObject, "PERFECT!", 32, white, Color3.fromRGB(8, 36, 90), 3)
	uiStroke4 = guiObject8:FindFirstChildOfClass("UIStroke")
	guiObject8.AnchorPoint = Vector2.new(0.5, 1)
	guiObject8.Position = UDim2.fromOffset(190, 46)
	guiObject8.Size = UDim2.fromOffset(380, 40)
	guiObject8.TextTransparency = 1
	uiStroke4.Transparency = 1
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(240, 253, 255), color2) }, guiObject8)
	instance4 = new("UIScale", {}, guiObject8)

	parent.Parent = playerGui
	updateBaseScale()
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateBaseScale)
end

local function emitSpark(
	imageColor: Color3,
	xOffset: number,
	yOffset: number,
	p: number,
	p2: number,
	duration: number,
	p3: number
)
	for _, guiObject in ipairs(guiObjects) do
		if not guiObject.Visible then
			guiObject.Visible = true
			guiObject.ImageColor3 = imageColor
			guiObject.Size = UDim2.fromOffset(p3, p3)
			guiObject.Position = UDim2.fromOffset(xOffset, yOffset)
			guiObject.ImageTransparency = 0
			guiObject.Rotation = math.random(0, 45)
			tween(guiObject, duration, {
				Position = UDim2.fromOffset(xOffset + p, yOffset + p2),
				ImageTransparency = 1,
				Rotation = guiObject.Rotation + 90,
			})
			task.delay(duration, function() guiObject.Visible = false end)
			return
		end
	end
end

local function setLevel(value: number)
	v2 = value
	parent4.Position = UDim2.fromOffset(190, Y(value))
	parent3.Size = UDim2.new(1, 0, 0, math.clamp(value, 0, 1) * 422)
	if sum < 0.5 then guiObject6.BackgroundColor3 = regionColor(value) end
	local result = percentAt(value)
	if result ~= lastValue then
		lastValue = result
		label2.Text = result .. "%"
	end
	valueAtPosition = ThrowMath.ValueAtPosition(value)
end

local function animate(dt: number, elapsed: number)
	local v3 = lastForced or flag or not flag3 and v2 >= ThrowMath.PerfectPosition
	local v4 = if v3 then 1 else 0
	sum += (v4 - sum) * math.min(1, dt * (v4 > sum and 16 or 6))
	if sum < 0.005 then sum = 0 end
	if v3 and not v then
		instance4.Scale = 0.55
		tween(instance4, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	v = v3
	local alpha = sum
	uiGradient.Offset = Vector2.new(0, -(elapsed * 0.45 % 0.33))
	uiStroke.Color = color:Lerp(color3, alpha)
	uiStroke.Thickness = alpha * 0.5 + 4
	guiObject2.ImageTransparency = 1 - (math.sin(elapsed * 9) * 0.1 + 0.55) * alpha
	guiObject8.TextTransparency = 1 - alpha
	uiStroke4.Transparency = 1 - alpha
	uiStroke2.Color = color:Lerp(color3, alpha)
	label2.TextColor3 = white:Lerp(Color3.fromRGB(205, 248, 255), alpha)
	if alpha > 0.5 then guiObject6.BackgroundColor3 = color2 end

	guiObject4.BackgroundTransparency = 0.6 - alpha * 0.25 + math.sin(elapsed * 3) * 0.08
	if alpha > 0 then
		if v3 and math.abs(instance4.Scale - 1) < 0.01 then
			instance4.Scale = math.sin(elapsed * 6) * 0.04 + 1
		end
		if v3 and elapsed >= duration then
			duration = elapsed + 0.12
			local sign = if math.random() < 0.5 then -1 else 1
			emitSpark(
				if math.random() < 0.4 then white else color2,
				190 + sign * math.random(18, 30),
				52 + math.random(0, 40),
				sign * math.random(10, 24),
				-math.random(8, 22),
				0.4,
				math.random(7, 11)
			)
		end
	end
end

local function resetVisuals()
	guiObject5.BackgroundColor3 = white
	instance2.Scale = 1
	guiObject6.BackgroundTransparency = 0.72
	guiObject7.Text = "TAP TO THROW!"
	guiObject7.TextColor3 = white
	uiStroke3.Color = color
	instance3.Scale = 1
	label2.TextColor3 = white
	guiObject9.BackgroundTransparency = 1
	guiObject10.ImageTransparency = 1
	instance5.Scale = 1
	for _, guiObject in ipairs(guiObjects) do
		guiObject.Visible = false
	end
	flag = false
	sum = 0
	v = false
	lastValue = -1
end

local function throwVerb(): string
	local lastInputType = UserInputService:GetLastInputType()
	if require(game:GetService("ReplicatedStorage").Shared.PadKit).On() then
		return ("PRESS %s TO THROW!"):format(require(game:GetService("ReplicatedStorage").Shared.PadKit).Name(Enum.KeyCode.ButtonR2))
	end
	if
		lastInputType == Enum.UserInputType.Touch
		or UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	then
		return "TAP TO THROW!"
	end
	return "CLICK TO THROW!"
end
PowerMeter.ThrowVerb = throwVerb
local function applyForcedLook()
	if lastForced then
		guiObject7.Text = "PERFECT LOCKED!"
		guiObject7.TextColor3 = Color3.fromRGB(255, 226, 120)
	else
		guiObject7.Text = throwVerb()
		guiObject7.TextColor3 = white
	end
end

local v3 = {}
local function setTutorialHighlight(tutorialHighlight: boolean)
	if v3.conn then
		v3.conn:Disconnect()
		v3.conn = nil
	end
	if v3.arrow then
		v3.arrow:Destroy()
		v3.arrow = nil
	end
	if not guiObject3 then return end
	if not tutorialHighlight then
		guiObject3.BackgroundColor3 = white
		guiObject3.BackgroundTransparency = 0.05
		guiObject3.Visible = false
		return
	end
	guiObject3.Visible = true
	local success, result = pcall(function()
		return require(Shared:WaitForChild("TutorialGuideAssets"))
	end)
	if success and result and result.Arrow ~= "" then
		v3.arrow = new("ImageLabel", {
			Name = "TutorialPerfectArrow", BackgroundTransparency = 1, Image = result.Arrow, Rotation = -90,
			AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(46 * result.ArrowAspect, 46),
			ZIndex = 50,
		}, guiObject)
	end

	local startTime = os.clock()
	v3.conn = RunService.RenderStepped:Connect(function()
		if not guiObject3.Parent then return end
		local elapsed = os.clock() - startTime
		local alpha = math.cos(elapsed * 6) * 0.5 + 0.5
		guiObject3.BackgroundColor3 = white:Lerp(Color3.fromRGB(255, 214, 110), alpha)
		local arrow = v3.arrow
		if arrow then
			arrow.Position = UDim2.fromOffset(147 - math.abs(math.sin(elapsed * 5)) * 8, Y(ThrowMath.PerfectPosition))
		end
	end)
end
PowerMeter.SetTutorialHighlight = setTutorialHighlight

function PowerMeter.SetForced(forced: boolean)
	if lastForced == forced then return end
	lastForced = forced
	if not guiObject7 then return end
	if flag2 and not flag3 then
		if forced then
			setLevel(1)
		else
			lastTime = os.clock()
			setLevel(0)
		end
	end
	applyForcedLook()
end
function PowerMeter.IsForced()
	return lastForced
end

function PowerMeter.Init()
	build()
	MeterSfx.Init()
end

function PowerMeter.IsActive()
	return flag2 and not flag3
end

function PowerMeter.IsVisible()
	return guiObject.Visible
end

function PowerMeter.Value()
	return valueAtPosition
end

function PowerMeter.Show(flag: boolean?)
	count += 1
	flag2 = true
	flag3 = false
	valueAtPosition = -1
	resetVisuals()
	lastTime = os.clock()
	setLevel(0)
	MeterSfx.Start()
	guiObject.Visible = true
	guiObject.GroupTransparency = 1
	if flag then
		instance.Scale = 0.55
		tween(guiObject, 0.16, { GroupTransparency = 0 })
		tween(instance, 0.34, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	else
		instance.Scale = 0.94
		tween(guiObject, 0.1, { GroupTransparency = 0 })
		tween(instance, 0.12, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
	if renderSteppedConnection then renderSteppedConnection:Disconnect() end
	local startTime = os.clock()
	applyForcedLook()

	setTutorialHighlight((tonumber(Players.LocalPlayer:GetAttribute("TutorialStep")) or 0) == 1 and not lastForced)
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		if not flag3 then
			if lastForced then
				if v2 ~= 1 then setLevel(1) end
				MeterSfx.Step(1, 0, ThrowConfig.MeterHalfPeriod)
			else
				setLevel(ThrowMath.MeterPosition(os.clock() - lastTime))
				MeterSfx.Step(v2, os.clock() - lastTime, ThrowConfig.MeterHalfPeriod)
			end
		end
		animate(dt, os.clock() - startTime)
	end)
	if tween2 then tween2:Cancel() end
	tween2 = TweenService:Create(
		instance3,
		TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.05 }
	)
	tween2:Play()
end

function PowerMeter.Stop()
	if not flag2 or flag3 then return valueAtPosition end
	flag3 = true
	setTutorialHighlight(false)
	MeterSfx.Stop(0.12)
	if tween2 then
		tween2:Cancel()
		tween2 = nil
	end
	local meterPosition = if lastForced then 1 else ThrowMath.MeterPosition(os.clock() - lastTime)
	setLevel(meterPosition)
	local valueAtPosition2 = ThrowMath.ValueAtPosition(meterPosition)
	valueAtPosition = valueAtPosition2
	local meterRating = ThrowMath.MeterRating(valueAtPosition2)
	local flag4 = valueAtPosition2 >= ThrowConfig.MeterMax

	instance2.Scale = 1.35
	tween(instance2, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	guiObject6.BackgroundColor3 = meterRating.Color
	guiObject6.BackgroundTransparency = 0.2
	tween(guiObject6, 0.5, { BackgroundTransparency = 0.6 })
	if flag4 then
		flag = true
		guiObject10.ImageTransparency = 0.1
		instance5.Scale = 0.35
		tween(instance5, 0.5, { Scale = 1.5 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		tween(guiObject10, 0.55, { ImageTransparency = 1 })
		tween(guiObject5, 0.12, { BackgroundColor3 = Color3.fromRGB(225, 250, 255) })
		for i = 1, 10 do
			local angle = i / 10 * math.pi * 2
			emitSpark(
				if i % 3 == 0 then white else color2,
				190,
				Y(meterPosition),
				math.cos(angle) * 70,
				math.sin(angle) * 70,
				0.55,
				math.random(11, 16)
			)
		end
		instance.Scale = 1.08
		guiObject9.BackgroundColor3 = Color3.fromRGB(200, 240, 255)
		guiObject9.BackgroundTransparency = 0.86
	else
		for _ = 1, 5 do
			emitSpark(
				regionColor(meterPosition),
				190 + math.random(-24, 24),
				Y(meterPosition),
				math.random(-30, 30),
				-math.random(20, 45),
				0.5,
				math.random(9, 13)
			)
		end
		instance.Scale = 1.04
		guiObject9.BackgroundColor3 = meterRating.Color
		guiObject9.BackgroundTransparency = 0.92
	end
	tween(instance, 0.3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	tween(guiObject9, 0.35, { BackgroundTransparency = 1 })

	guiObject7.Text = meterRating.Text
	guiObject7.TextColor3 = meterRating.Color
	uiStroke3.Color = meterRating.Stroke
	instance3.Scale = 0.6
	tween(instance3, 0.3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	playSound(
		"rbxasset://sounds/electronicpingshort.wav",
		0.55,
		math.clamp(valueAtPosition2 / ThrowConfig.MeterMax, 0, 1) * 0.5 + 0.85
	)
	if flag4 then MeterSfx.PerfectConfirm() end
	return valueAtPosition2
end

function PowerMeter.Hide(value: number?)
	setTutorialHighlight(false)
	count += 1
	local thisCount = count
	flag2 = false
	MeterSfx.Stop(0.15)
	if tween2 then
		tween2:Cancel()
		tween2 = nil
	end
	if not guiObject.Visible then
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		return
	end
	local duration = value or 0.22
	if duration <= 0 then
		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
		guiObject.Visible = false
		guiObject.GroupTransparency = 1
		return
	end
	tween(guiObject, duration, { GroupTransparency = 1 })
	tween(instance, duration, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(duration, function()
		if thisCount == count then
			guiObject.Visible = false
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end
	end)
end

return PowerMeter