local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local UIFeedback = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UIFeedback"))

local Map = Workspace:WaitForChild("Map")
local LuckySpin = Map:WaitForChild("LuckySpin", 60)
if not LuckySpin then return end
local Wheel_Rotating = LuckySpin:WaitForChild("Wheel_Rotating")
local WheelPivot = Wheel_Rotating:WaitForChild("WheelPivot")
local SpinZone = LuckySpin:WaitForChild("SpinZone")

local parts = {}
local localCFrames = {}
local cframes = {}
local cframe = WheelPivot.CFrame
local function collect()
	table.clear(parts)
	table.clear(localCFrames)
	table.clear(cframes)
	cframe = WheelPivot.CFrame
	for _, part in ipairs(Wheel_Rotating:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			table.insert(localCFrames, cframe:ToObjectSpace(part.CFrame))
			table.insert(cframes, part.CFrame)
		end
	end
end

task.wait(0.5)
collect()

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local ShopFxAssets = require(Shared:WaitForChild("ShopFxAssets"))
local halfSegmentAngle = math.rad(LuckySpinConfig.SegmentAngle / 2)
local color = Color3.fromRGB(22, 10, 34)

local vector2 = Vector2.new(2.6, 2.6)

local function yAt(x: number): number
	return (3.85 - x) * 50
end
local function chordPx(x: number): number
	return x * 2 * math.sin(math.rad(LuckySpinConfig.SegmentAngle / 2)) * 50
end
local function gtext(parent, text: string, textSize: number, items)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextWrapped = false
	for k, item in items do
		textLabel[k] = item
	end
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 3
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end
local function gimg(parent, image: string, items)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	for k, item in items do
		imageLabel[k] = item
	end
	imageLabel.Parent = parent
	return imageLabel
end
local function buildCards()
	local sliceCards = Wheel_Rotating:FindFirstChild("SliceCards")
	if sliceCards then sliceCards:Destroy() end
	local sliceCards2 = Instance.new("Folder")
	sliceCards2.Name = "SliceCards"
	for _, slice in ipairs(LuckySpinConfig.Slices) do
		local part = Wheel_Rotating:FindFirstChild("Segment_" .. slice.Segment, true)
		if part and part:IsA("BasePart") then part.Color = slice.Color end
		local rz = math.rad((slice.Segment - 1) * LuckySpinConfig.SegmentAngle) + halfSegmentAngle
		local part2 = Instance.new("Part")
		part2.Name = "Card_" .. slice.Key
		part2.Size = Vector3.new(vector2.X, vector2.Y, 0.05)
		part2.Transparency = 1
		part2.Anchored = false
		part2.Massless = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.CFrame = WheelPivot.CFrame * CFrame.Angles(0, 0, rz) * CFrame.new(0, 2.55, -0.95)
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = WheelPivot
		weldConstraint.Part1 = part2
		weldConstraint.Parent = part2
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = Enum.NormalId.Front
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surfaceGui.PixelsPerStud = 50
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 1.25
		surfaceGui.MaxDistance = 220
		surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		surfaceGui.Parent = part2

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.new(0.5, 0, 0, yAt(3.1))
		frame.Size = UDim2.fromOffset(64, 64)
		frame.Parent = surfaceGui
		if slice.Icon == "PowerBig" then
			for i = 2, 3 do
				gimg(frame, LuckySpinConfig.Icons.Power, {
					Position = UDim2.new(0.5, i * 22 - 55, 0.5, 15 - i * 6),
					Size = UDim2.fromOffset(i * 3 + 44, i * 3 + 44),
					Rotation = i * 26 - 66,
					ZIndex = i,
				})
			end
		elseif slice.Kind == "Jackpot" then
			gimg(frame, ShopFxAssets.Glow, {
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(96, 96),
				ImageColor3 = Color3.fromRGB(255, 236, 150),
				ImageTransparency = 0.3,
				ZIndex = 1,
			})
			local frame2 = Instance.new("Frame")
			frame2.AnchorPoint = Vector2.new(0.5, 0.5)
			frame2.Position = UDim2.fromScale(0.5, 0.5)
			frame2.Size = UDim2.fromOffset(62, 62)
			frame2.BackgroundColor3 = Color3.new(1, 1, 1)
			frame2.ZIndex = 2
			frame2.Parent = frame
			local uiCorner = Instance.new("UICorner")
			uiCorner.CornerRadius = UDim.new(0.5, 0)
			uiCorner.Parent = frame2
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 90
			uiGradient.Color = ColorSequence.new(Color3.fromRGB(96, 40, 160), Color3.fromRGB(36, 10, 66))
			uiGradient.Parent = frame2
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Thickness = 3
			uiStroke.Color = Color3.fromRGB(255, 214, 90)
			uiStroke.Parent = frame2
			gimg(frame, LuckySpinConfig.Icons[slice.Icon], {
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(68, 68),
				ZIndex = 3,
			})
		else
			local v = if slice.Kind == "Cash" then 62 else 56
			gimg(frame, LuckySpinConfig.Icons[slice.Icon] or LuckySpinConfig.Icons.Power, {
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v, v),
				ZIndex = 2,
			})
		end
		local short = slice.Short
		local flag = #short > 6 and short:find(" ") ~= nil
		if flag then short = short:gsub(" ", "\n", 1) end

		local yOffset = if flag then 40 else 22
		local xOffset = math.floor(chordPx(2.05 - yOffset / 50 / 2) - 6)
		local textLabel = gtext(surfaceGui, short, 22, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, yAt(2.05)),
			Size = UDim2.fromOffset(xOffset, yOffset), LineHeight = 0.88, TextScaled = true, ZIndex = 4,
		})
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.MaxTextSize = 20
		uiTextSizeConstraint.MinTextSize = 8
		uiTextSizeConstraint.Parent = textLabel
		local uiStroke = textLabel:FindFirstChildOfClass("UIStroke")
		if uiStroke then uiStroke.Thickness = 2 end
		if slice.Kind == "Jackpot" then
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 90
			uiGradient.Color = ColorSequence.new(Color3.fromRGB(255, 244, 160), Color3.fromRGB(255, 150, 30))
			uiGradient.Parent = textLabel
			local textLabelUiStroke = textLabel:FindFirstChildOfClass("UIStroke")
			if textLabelUiStroke then textLabelUiStroke.Color = Color3.fromRGB(90, 30, 0) end
		end
		part2.Parent = sliceCards2
	end
	sliceCards2.Parent = Wheel_Rotating
end
local success, result = pcall(buildCards)
if not success then warn("[LuckySpin] slice cards:", result) end

local ReducedMotionEnabled = GuiService.ReducedMotionEnabled
local v = math.rad(if ReducedMotionEnabled then 8 else 16)
local v2 = math.rad(if ReducedMotionEnabled then 420 else 920)

local Decorative_Runes = LuckySpin:FindFirstChild("Decorative_Runes")
local RU_Glyphs = Decorative_Runes and Decorative_Runes:FindFirstChild("RU_Glyphs")
local RU_Lines = Decorative_Runes and Decorative_Runes:FindFirstChild("RU_Lines")
local color2 = if RU_Glyphs then RU_Glyphs.Color else Color3.new(0.3, 0.9, 1)
local color3 = if RU_Lines then RU_Lines.Color else Color3.new(0.1, 0.5, 0.75)
local color4 = Color3.fromRGB(210, 252, 255)
local GemLight = Wheel_Rotating:FindFirstChild("GemLight", true)
local WR_GemHalo = Wheel_Rotating:FindFirstChild("WR_GemHalo")
local color5 = if WR_GemHalo then WR_GemHalo.Color else Color3.new(0.85, 0.3, 1)
local descendants = {}
local descendants2 = {}
for _, descendant in ipairs(LuckySpin:GetDescendants()) do
	if descendant:IsA("PointLight") and descendant.Name == "CrystalLight" then
		table.insert(descendants, descendant)
	end
	if descendant:IsA("ParticleEmitter") and descendant.Name == "CrystalSparkles" then
		table.insert(descendants2, descendant)
	end
end
local RuneMotes = LuckySpin:FindFirstChild("RuneMotes")
local particleEmitter = RuneMotes and RuneMotes:FindFirstChildOfClass("ParticleEmitter")
local RuneLight = LuckySpin:FindFirstChild("RuneLight", true)
local SpinPad = LuckySpin:FindFirstChild("SpinPad")
local padGui = SpinPad and SpinPad:FindFirstChild("PadGui")
local fill = padGui and padGui:FindFirstChild("Fill")
local flow = padGui and padGui:FindFirstChild("Flow", true)
local pointLight = SpinPad and SpinPad:FindFirstChildOfClass("PointLight")
local brightness = if pointLight then pointLight.Brightness else 1
local backgroundTransparency = if fill then fill.BackgroundTransparency else 0.55

local luckySpinSfx = Instance.new("Folder")
luckySpinSfx.Name = "LuckySpinSfx"
luckySpinSfx.Parent = SoundService
local UISounds = SoundService:FindFirstChild("UISounds")
local function snd(soundId: string, p: number)
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = p
	sound.SoundGroup = UISounds
	sound:SetAttribute("BaseVolume", p)
	sound.Parent = luckySpinSfx
	return sound
end
local instances = {
	[1] = snd("rbxassetid://15675032796", 0.32), [2] = snd("rbxassetid://15675032796", 0.32), [3] = snd("rbxassetid://15675032796", 0.32), [4] = snd("rbxassetid://15675032796", 0.32),
}
local sound = snd("rbxassetid://9120711836", 0.55)
local sound2 = snd("rbxassetid://9126073001", 0.38)

local function vol(instance)
	local enabled = UIFeedback.Enabled ~= false
	local volume = tonumber(UIFeedback.Volume) or 1
	instance.Volume = instance:GetAttribute("BaseVolume") * (if enabled then volume else 0)
end
local v3 = 0
local lastTime = -1
local function tick(dt: number)
	local now = os.clock()
	if now - lastTime < 0.045 then return end
	lastTime = now
	v3 = v3 % #instances + 1
	local instance = instances[v3]
	vol(instance)
	instance.PlaybackSpeed = dt * 0.35 + 1.05 + (math.random() - 0.5) * 0.04
	instance.TimePosition = 0
	instance:Play()
end

local kind = "idle"
local angle = 0
local travel = 0
local elapsed = 0
local sum = 0
local lastScaledTravel = 0
LuckySpin:SetAttribute("SpinState", kind)

local function speedAt(sum: number): number
	if sum < 0.8 then
		local v4 = sum / 0.8
		return v + (v2 - v) * v4 * v4
	elseif sum < 2.2 then
		return v2
	elseif sum < 6 then
		local v4 = (sum - 0.8 - 1.4) / 3.8
		return v + (v2 - v) * (1 - v4) ^ 2.4
	end
	return v
end

local function startShow()
	if kind ~= "idle" then return end
	kind = "show"
	elapsed = 0
	LuckySpin:SetAttribute("SpinState", kind)
	vol(sound)
	sound.TimePosition = 0
	sound:Play()
	task.delay(0.15, function()
		vol(sound2)
		sound2.TimePosition = 0
		sound2:Play()
	end)
	for _, emitter in ipairs(descendants2) do
		emitter:Emit(10)
	end
	if particleEmitter then particleEmitter:Emit(16) end
end

local startTime = os.clock()
local elapsed2 = 0
local duration = 0
RunService.RenderStepped:Connect(function(dt: number)
	dt = math.min(dt, 0.1)
	local v4 = v
	if kind == "show" then
		elapsed += dt
		v4 = speedAt(elapsed)
		if elapsed >= 6 then
			kind = "idle"
			LuckySpin:SetAttribute("SpinState", kind)
		end
	end
	local v5 = v4 * dt

	local uiFollow = LuckySpin:GetAttribute("UiFollow") == true
	if uiFollow then
		local uiRot = LuckySpin:GetAttribute("UiRot")
		if type(uiRot) == "number" then angle = math.rad(uiRot) % (2 * math.pi) end
		v5 = 0
	else
		angle = (angle + v5 * 1) % (2 * math.pi)
	end
	travel += v5

	elapsed2 += dt
	if elapsed2 > 0.1 then
		elapsed2 = 0
		LuckySpin:SetAttribute("PhysRot", math.deg(angle))
	end

	local scaledTravel = math.floor(travel / math.rad(45))
	if scaledTravel ~= lastScaledTravel then
		lastScaledTravel = scaledTravel
		if kind == "show" then tick(math.clamp((v4 - v) / (v2 - v), 0, 1)) end
	end

	local clamped = if kind == "show" then math.clamp((v4 - v) / (v2 - v) * 1.4, 0, 1) else 0
	sum += (clamped - sum) * math.min(1, dt * 6)

	local currentCamera = Workspace.CurrentCamera
	if not currentCamera or (currentCamera.CFrame.Position - cframe.Position).Magnitude > 320 then
		return
	end
	if #parts == 0 or not WheelPivot.Parent then return end

	local offset = cframe.Position - currentCamera.CFrame.Position
	if kind ~= "show" and offset.Magnitude > 34 and offset.Unit:Dot(currentCamera.CFrame.LookVector) < 0.2 then
		return
	end

	WheelPivot.CFrame = cframe * CFrame.Angles(0, 0, angle - halfSegmentAngle)

	local elapsed3 = os.clock() - startTime
	if kind ~= "show" and sum < 0.01 then
		if elapsed3 < duration then return end
		duration = elapsed3 + 0.04
	end
	local v6 = math.sin(elapsed3 * 1.7) * 0.5 + 0.5
	if RU_Glyphs then RU_Glyphs.Color = color2:Lerp(color4, v6 * 0.14 + 0.08 + sum * 0.55) end
	if RU_Lines then RU_Lines.Color = color3:Lerp(color4, v6 * 0.12 + 0.05 + sum * 0.5) end
	if RuneLight then RuneLight.Brightness = v6 * 0.25 + 0.55 + sum * 1.4 end
	local v7 = math.sin(elapsed3 * 2.3) * 0.5 + 0.5
	if GemLight then GemLight.Brightness = v7 * 0.6 + 0.9 + sum * 2 end
	if WR_GemHalo then
		WR_GemHalo.Color = color5:Lerp(Color3.new(1, 0.85, 1), v7 * 0.25 + sum * 0.4)
	end
	for i, descendant in ipairs(descendants) do
		descendant.Brightness = (math.sin(elapsed3 * 1.3 + i * 2.1) * 0.5 + 0.5) * 0.6 + 1 + sum * 1.6
	end
	for _, emitter in ipairs(descendants2) do
		emitter.Rate = sum * 5 + 1.5
	end
	if particleEmitter then particleEmitter.Rate = sum * 16 + 4 end

	if fill then
		fill.BackgroundTransparency = backgroundTransparency + math.sin(elapsed3 * 2) * 0.08 - sum * 0.15
	end
	if flow then flow.Rotation = elapsed3 * 40 % 360 end
	if pointLight then pointLight.Brightness = brightness * (v6 * 0.15 + 0.85 + sum * 0.8) end
end)

local luckySpinApi = Instance.new("BindableFunction")
luckySpinApi.Name = "LuckySpinApi"
function luckySpinApi.OnInvoke(kind2: string)
	if kind2 == "Show" then
		startShow()
		return kind
	end
	if kind2 == "State" then
		return { state = kind, angle = angle, travel = travel, parts = #parts }
	end

	return nil
end
luckySpinApi.Parent = script