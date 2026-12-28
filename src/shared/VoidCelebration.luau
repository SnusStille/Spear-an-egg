local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(14, 4, 26)
local color2 = Color3.fromRGB(150, 70, 255)
local color3 = Color3.fromRGB(196, 140, 255)
local color4 = Color3.fromRGB(40, 6, 80)
local color5 = Color3.fromRGB(200, 255, 160)
local color6 = Color3.fromRGB(60, 215, 85)

local VoidCelebration = {}

local currentVoidCelebrationGui
local currentFrame
local count = 0
local v

local function screen()
	if currentVoidCelebrationGui and currentVoidCelebrationGui.Parent then
		return currentVoidCelebrationGui
	end
	local voidCelebrationGui = Instance.new("ScreenGui")
	voidCelebrationGui.Name = "VoidCelebrationGui"
	voidCelebrationGui.ResetOnSpawn = false
	voidCelebrationGui.IgnoreGuiInset = true
	voidCelebrationGui.DisplayOrder = 30
	voidCelebrationGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	voidCelebrationGui.Parent = PlayerGui
	currentVoidCelebrationGui = voidCelebrationGui
	return voidCelebrationGui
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
local function at(duration: number, callback)
	if duration <= 0 then
		callback()
	else
		task.delay(duration, callback)
	end
end
local function sprite(
	parent,
	image: string,
	vector: Vector2,
	p: number,
	imageColor: Color3,
	imageTransparency: number,
	zIndex: number
)
	return new("ImageLabel", {
		BackgroundTransparency = 1, Image = image, ImageColor3 = imageColor, ImageTransparency = imageTransparency, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y), Size = UDim2.fromOffset(p, p), ZIndex = zIndex,
	}, parent)
end
local function sound(soundId: string, volume: number)
	local sound2 = new("Sound", { SoundId = soundId, Volume = volume })
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound2.SoundGroup = sfx end
	sound2.Parent = SoundService
	sound2:Play()
	sound2.Ended:Once(function() sound2:Destroy() end)
	task.delay(4, function()
		if sound2.Parent then sound2:Destroy() end
	end)
end

local function begin()
	local guiObject = screen()
	if currentFrame then currentFrame:Destroy() end
	local frame = new("Frame", {
		Name = "Celebration",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
	}, guiObject)
	currentFrame = frame
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local clamped = math.clamp(math.min(vector.Y / 1080, vector.X / 1700), 0.55, 1.2)
	local difference = Vector2.new(vector.X / 2, vector.Y * 0.42) - guiObject.AbsolutePosition
	task.delay(1.35, function()
		if frame.Parent then frame:Destroy() end
		if currentFrame == frame then currentFrame = nil end
	end)
	return frame, difference, clamped, vector
end

local function edges(frame, backgroundColor: Color3, backgroundTransparency: number)
	local frames = {}
	for i, rotation in ipairs({ 0, 90, 180, 270 }) do
		local frame2 = new("Frame", {
			Name = "Edge" .. i,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = backgroundTransparency,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, frame)
		new("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.16, 0.7),
				NumberSequenceKeypoint.new(0.3, 1), NumberSequenceKeypoint.new(1, 1),
			}),
		}, frame2)
		frames[i] = frame2
	end
	return frames
end

local function clovers(frame, vector: Vector2, clamped: number, count: number, p: number, zIndex: number)
	for i = 1, count do
		local angle = i / count * math.pi * 2 + (math.random() - 0.5) * 0.45
		local vector2 = Vector2.new(math.cos(angle), math.sin(angle) * 0.72)
		local product = (p * 0.55 + math.random() * p * 0.45) * clamped
		local vector_2 = vector + vector2 * product
		local product2 = (54 + math.random() * 40) * clamped
		local instance = sprite(
			frame,
			"rbxassetid://90975140206299",
			vector,
			product2 * 0.6,
			Color3.fromRGB(140, 255, 150),
			0.35,
			zIndex
		)
		local instance2 = sprite(frame, "rbxassetid://123943967318800", vector, product2 * 0.25, white, 0, zIndex + 1)
		instance2.Rotation = math.random(-40, 40)
		local duration = 0.22 + math.random() * 0.06
		tw(instance2, duration, {
			Position = UDim2.fromOffset(vector_2.X, vector_2.Y),
			Size = UDim2.fromOffset(product2, product2),
			Rotation = instance2.Rotation + math.random(-90, 90),
		}, Enum.EasingStyle.Quart)
		tw(instance, duration, {
			Position = UDim2.fromOffset(vector_2.X, vector_2.Y),
			Size = UDim2.fromOffset(product2 * 2, product2 * 2),
			ImageTransparency = 0.6,
		}, Enum.EasingStyle.Quart)
		at(duration + math.random() * 0.08, function()
			local vector = vector_2 + vector2 * 70 * clamped + Vector2.new(0, (60 + math.random() * 60) * clamped)
			local duration = 0.5 + math.random() * 0.12
			tw(instance2, duration, {
				Position = UDim2.fromOffset(vector.X, vector.Y), Size = UDim2.fromOffset(product2 * 0.7, product2 * 0.7), ImageTransparency = 1,
				Rotation = instance2.Rotation + math.random(-120, 120),
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tw(instance, duration * 0.8, { Position = UDim2.fromOffset(vector.X, vector.Y), ImageTransparency = 1 })
		end)
	end
end

local function title(frame, vector: Vector2, clamped: number, text: string, image: string, p: number)
	local canvasGroup = new("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(clamped * 900, p * 1.6 * clamped),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, frame)
	local uiScale = new("UIScale", { Scale = 0 }, canvasGroup)
	local frame2 = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20 }, canvasGroup)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, clamped * 12), SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame2)
	local frame3 = new("Frame", {
		Size = UDim2.fromOffset(p * 1.15 * clamped, p * 1.15 * clamped),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 20,
	}, frame2)
	new("ImageLabel", {
		BackgroundTransparency = 1, Image = "rbxassetid://90975140206299", ImageColor3 = Color3.fromRGB(150, 255, 160), ImageTransparency = 0.3,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 2),
		ZIndex = 20,
	}, frame3)
	new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = image,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 21,
	}, frame3)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1, Font = FredokaOne, Text = text, TextSize = p * clamped, TextColor3 = white,
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, p * 1.3 * clamped),
		LayoutOrder = 2,
		ZIndex = 21,
	}, frame2)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(color5, color6) }, textLabel)
	new("UIStroke", { Thickness = math.max(3, clamped * 7), Color = color }, textLabel)
	tw(uiScale, 0.1, { Scale = 1.28 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out).Completed:Once(function()
		tw(uiScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	return canvasGroup, uiScale
end

local function meterCentre(guiObject)
	local powerMeterGui = PlayerGui:FindFirstChild("PowerMeterGui")
	local anchor = powerMeterGui and powerMeterGui:FindFirstChild("Anchor")
	if not anchor or anchor.AbsoluteSize.Y <= 0 then return nil end
	return anchor.AbsolutePosition
		+ Vector2.new(anchor.AbsoluteSize.X / 2, anchor.AbsoluteSize.Y * 0.3)
		- guiObject.AbsolutePosition
end

local function cameraBeat()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	count += 1
	local thisCount = count
	v = v or currentCamera.FieldOfView
	local fieldOfView = v
	tw(currentCamera, 0.2, { FieldOfView = fieldOfView - 7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	at(0.2, function()
		if thisCount ~= count then return end
		tw(currentCamera, 0.08, { FieldOfView = fieldOfView + 4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		at(0.08, function()
			if thisCount ~= count then return end
			tw(currentCamera, 0.5, { FieldOfView = fieldOfView }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			at(0.52, function()
				if thisCount == count then
					currentCamera.FieldOfView = fieldOfView
					v = nil
				end
			end)
		end)
	end)
end

function VoidCelebration.Activate(callback)
	local frame, vector, clamped, vector_2 = begin()
	local guiObject = screen()
	local magnitude = vector_2.Magnitude
	sound("rbxassetid://78119458383213", 0.9)
	cameraBeat()
	local frames = edges(frame, color4, 1)
	for _, frame2 in ipairs(frames) do
		tw(frame2, 0.2, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	local instance = sprite(frame, "rbxassetid://106996825637261", vector, magnitude * 1.1, color3, 0.75, 3)
	tw(
		instance,
		0.2,
		{ Size = UDim2.fromOffset(160 * clamped, 160 * clamped), ImageTransparency = 0.15, Rotation = 50 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	local instance2 = sprite(frame, "rbxassetid://105259863655204", vector, 640 * clamped, color4, 0.4, 4)
	tw(
		instance2,
		0.2,
		{ Size = UDim2.fromOffset(110 * clamped, 110 * clamped), ImageTransparency = 0.05, Rotation = 260 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	local instance3 = sprite(frame, "rbxassetid://90975140206299", vector, 30 * clamped, color2, 0.3, 5)
	tw(
		instance3,
		0.2,
		{ Size = UDim2.fromOffset(190 * clamped, 190 * clamped), ImageTransparency = 0 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	for i = 1, 14 do
		local angle = i / 14 * math.pi * 2 + math.random() * 0.3
		local vector_3 = vector + Vector2.new(math.cos(angle), math.sin(angle)) * (420 + math.random() * 180) * clamped
		local instance4 = sprite(
			frame,
			"rbxassetid://90975140206299",
			vector_3,
			(26 + math.random() * 18) * clamped,
			color3,
			0.15,
			5
		)
		tw(instance4, 0.19, {
			Position = UDim2.fromOffset(vector.X, vector.Y),
			Size = UDim2.fromOffset(8 * clamped, 8 * clamped),
			ImageTransparency = 0.4,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	at(0.2, function()
		if not frame.Parent then return end
		if callback then task.spawn(callback) end
		instance:Destroy()
		for _, frame2 in ipairs(frames) do
			frame2.BackgroundColor3 = color2
			frame2.BackgroundTransparency = 0.1
			tw(frame2, 0.55, { BackgroundTransparency = 1 })
		end
		tw(instance2, 0.12, { Size = UDim2.fromOffset(40 * clamped, 40 * clamped), ImageTransparency = 1 })
		local instance4 = sprite(frame, "rbxassetid://90975140206299", vector, 200 * clamped, color2, 0.05, 4)
		tw(
			instance4,
			0.4,
			{ Size = UDim2.fromOffset(1100 * clamped, 1100 * clamped), ImageTransparency = 1 },
			Enum.EasingStyle.Quart
		)
		tw(
			instance3,
			0.35,
			{ Size = UDim2.fromOffset(420 * clamped, 420 * clamped), ImageTransparency = 1 },
			Enum.EasingStyle.Quart
		)
		local instance5 = sprite(frame, "rbxassetid://110743249793652", vector, 90 * clamped, color3, 0, 6)
		tw(
			instance5,
			0.45,
			{ Size = UDim2.fromOffset(magnitude * 1.15, magnitude * 1.15), ImageTransparency = 1 },
			Enum.EasingStyle.Quart
		)
		at(0.05, function()
			if not frame.Parent then return end
			tw(
				sprite(
					frame,
					"rbxassetid://110743249793652",
					vector,
					60 * clamped,
					Color3.fromRGB(235, 220, 255),
					0.1,
					6
				),
				0.4,
				{ Size = UDim2.fromOffset(magnitude * 0.75, magnitude * 0.75), ImageTransparency = 1 },
				Enum.EasingStyle.Quart
			)
		end)
		tw(sprite(frame, "rbxassetid://115140504724400", vector, 60 * clamped, color2, 0, 6), 0.3, {
			Size = UDim2.fromOffset(520 * clamped, 520 * clamped),
			ImageTransparency = 1,
			Rotation = 90,
		}, Enum.EasingStyle.Quart)
		local instance6 = sprite(frame, "rbxassetid://106996825637261", vector, 220 * clamped, color3, 0.05, 5)
		tw(instance6, 0.38, {
			Size = UDim2.fromOffset(magnitude * 0.95, magnitude * 0.95),
			ImageTransparency = 1,
			Rotation = -25,
		}, Enum.EasingStyle.Quart)
		clovers(frame, vector, clamped, 22, 620, 10)
		local canvasGroup = title(frame, vector, clamped, "×100 LUCK", "rbxassetid://123943967318800", 104)
		at(0.55, function()
			if not canvasGroup.Parent then return end
			local vector_3 = meterCentre(guiObject) or vector + Vector2.new(0, 120 * clamped)
			tw(canvasGroup, 0.25, {
				Position = UDim2.fromOffset(vector_3.X, vector_3.Y),
				GroupTransparency = 1,
				Size = UDim2.fromOffset(900 * clamped * 0.3, 166.4 * clamped * 0.3),
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			at(0.25, function()
				if not frame.Parent then return end
				tw(
					sprite(
						frame,
						"rbxassetid://115140504724400",
						vector_3,
						40 * clamped,
						Color3.fromRGB(150, 235, 255),
						0.05,
						7
					),
					0.3,
					{ Size = UDim2.fromOffset(280 * clamped, 280 * clamped), ImageTransparency = 1 },
					Enum.EasingStyle.Quart
				)
				tw(
					sprite(
						frame,
						"rbxassetid://90975140206299",
						vector_3,
						110 * clamped,
						Color3.fromRGB(170, 240, 255),
						0.25,
						7
					),
					0.3,
					{ Size = UDim2.fromOffset(240 * clamped, 240 * clamped), ImageTransparency = 1 }
				)
			end)
		end)
	end)
end

function VoidCelebration.Purchase(value: number?)
	local frame, vector, clamped, vector_2 = begin()
	local magnitude = vector_2.Magnitude
	sound("rbxassetid://107303400835121", 0.85)
	local frames = edges(frame, color2, 0.2)
	for _, frame2 in ipairs(frames) do
		tw(frame2, 0.5, { BackgroundTransparency = 1 })
	end
	local instance = sprite(frame, "rbxassetid://90975140206299", vector, 160 * clamped, color2, 0.1, 4)
	tw(
		instance,
		0.35,
		{ Size = UDim2.fromOffset(800 * clamped, 800 * clamped), ImageTransparency = 1 },
		Enum.EasingStyle.Quart
	)
	local instance2 = sprite(frame, "rbxassetid://110743249793652", vector, 70 * clamped, color3, 0, 6)
	tw(
		instance2,
		0.4,
		{ Size = UDim2.fromOffset(magnitude * 0.7, magnitude * 0.7), ImageTransparency = 1 },
		Enum.EasingStyle.Quart
	)
	local instance3 = sprite(frame, "rbxassetid://106996825637261", vector, 180 * clamped, color3, 0.1, 5)
	tw(
		instance3,
		0.35,
		{ Size = UDim2.fromOffset(magnitude * 0.6, magnitude * 0.6), ImageTransparency = 1, Rotation = 20 },
		Enum.EasingStyle.Quart
	)
	clovers(frame, vector, clamped, 12, 420, 10)
	local clamped2 = math.max(1, math.floor(value or 1))
	local canvasGroup = title(
		frame,
		vector,
		clamped,
		clamped2 == 1 and "+1 VOID SPEAR" or ("+%d VOID SPEARS"):format(clamped2),
		"rbxassetid://123943967318800",
		78
	)
	at(0.5, function()
		if not canvasGroup.Parent then return end
		tw(canvasGroup, 0.25, { GroupTransparency = 1, Position = UDim2.fromOffset(vector.X, vector.Y - 40 * clamped) })
	end)
end

return VoidCelebration