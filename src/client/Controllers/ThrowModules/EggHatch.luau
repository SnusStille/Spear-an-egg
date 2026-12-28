local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local ThrowConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThrowConfig"))
local PetConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PetConfig"))
local HatchConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HatchConfig"))

local EggMesh = require(script.Parent:WaitForChild("EggMesh"))
local Assets = ReplicatedStorage:WaitForChild("Assets")

local EggHatch = {}
EggHatch.TimeScale = 1

local halfHeight = EggMesh.Height / 2
local v = {
	emergeEnd = 0.8,
	riseEnd = 1.5,
	hits = { 1.65, 2.15, 2.6 },
	charge = 2.95,
	glow = 3.12,
	burst = 3.35,
	reveal = 3.45,
	exit = 4.45,
	done = ThrowConfig.EggDuration,
}

local color = Color3.fromRGB(255, 214, 92)
local FredokaOne = Enum.Font.FredokaOne

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function easeInOutCubic(p: number)
	p = clamp01(p)

	return if p < 0.5 then p * 4 * p * p else 1 - (p * -2 + 2) ^ 3 / 2
end
local function easeOutCubic(p: number)
	p = clamp01(p)

	return 1 - (1 - p) ^ 3
end
local function easeOutBack(p: number)
	p = clamp01(p)

	return (p - 1) ^ 3 * 2.70158 + 1 + (p - 1) ^ 2 * 1.70158
end

local function playSound(childName: string, duration: number?)
	local sound = Assets.Sounds:FindFirstChild(childName)
	if not sound then return end
	local function go()
		local soundClone = sound:Clone()
		soundClone.Parent = SoundService
		soundClone:Play()
		Debris:AddItem(soundClone, soundClone.TimeLength / math.max(soundClone.PlaybackSpeed, 0.1) + 1)
	end
	if duration and duration > 0 then
		task.delay(duration, go)
		return
	end
	go()
end

function EggHatch.Preload()
	task.spawn(function()
		EggMesh.Build()
		pcall(function()
			local children = {}
			for _, child in ipairs(Assets.Sounds:GetChildren()) do
				if child.Name:sub(1, 4) ~= "Cine" then table.insert(children, child) end
			end
			game:GetService("ContentProvider"):PreloadAsync(children)
		end)
	end)
end

local function newFrame(parent, items)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	for k, item in pairs(items) do
		frame[k] = item
	end
	frame.Parent = parent
	return frame
end

local function corner(parent, value: number?)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(value or 0.5, 0)
	uiCorner.Parent = parent
end

local function textLabel(parent, text: string, textSize: number, textColor: Color3, color: Color3, thickness: number)
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.BackgroundTransparency = 1
	textLabel2.Font = FredokaOne
	textLabel2.Text = text
	textLabel2.TextSize = textSize
	textLabel2.TextColor3 = textColor
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel2
	textLabel2.Parent = parent
	return textLabel2
end

local function buildUI(hatch, isModel: boolean?)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local eggHatchGui = Instance.new("ScreenGui")
	eggHatchGui.Name = "EggHatchGui"
	eggHatchGui.IgnoreGuiInset = true
	eggHatchGui.ResetOnSpawn = false
	eggHatchGui.DisplayOrder = 20
	eggHatchGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local scale = math.clamp(viewportSize.Y / 720, 0.55, 2)

	local vignette = {}
	for _, v in ipairs({
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(1, 0.32), rot = 90 },
		{ pos = UDim2.fromScale(0, 0.68), size = UDim2.fromScale(1, 0.32), rot = 270 },
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(0.26, 1), rot = 0 },
		{ pos = UDim2.fromScale(0.74, 0), size = UDim2.fromScale(0.26, 1), rot = 180 },
	}) do
		local frame = newFrame(eggHatchGui, {
			Position = v.pos,
			Size = v.size,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
		})
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = v.rot
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame
		table.insert(vignette, frame)
	end

	local raysRoot = newFrame(eggHatchGui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	local rays = {}
	local yOffset = math.max(viewportSize.X, viewportSize.Y) * 1.25
	for i = 0, 9 do
		local flag = i % 2 == 0
		local frame = newFrame(raysRoot, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.46),
			Size = UDim2.fromOffset((flag and 64 or 26) * scale, yOffset),
			BackgroundColor3 = if flag then Color3.new(1, 1, 1) else Color3.fromRGB(255, 236, 170),
			BackgroundTransparency = 1,
			Rotation = i * 18,
		})
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		if isModel then
			uiGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.6), NumberSequenceKeypoint.new(0.36, 0.85),
				NumberSequenceKeypoint.new(0.44, 1), NumberSequenceKeypoint.new(0.56, 1), NumberSequenceKeypoint.new(0.64, 0.85),
				NumberSequenceKeypoint.new(0.8, 0.6), NumberSequenceKeypoint.new(1, 1),
			})
		else
			uiGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.32, 0.55),
				NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(0.68, 0.55), NumberSequenceKeypoint.new(1, 1),
			})
		end
		uiGradient.Parent = frame
		frame:SetAttribute("BaseRotation", i * 18)
		table.insert(rays, frame)
	end

	local reveal = newFrame(eggHatchGui, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromOffset(440, 440),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = reveal
	local glow = newFrame(reveal, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(300, 300),
		BackgroundColor3 = Color3.fromRGB(255, 244, 200),
		BackgroundTransparency = 0.55,
	})
	corner(glow)
	glow.Name = "Glow"
	local frame = newFrame(reveal, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(196, 196),
		BackgroundColor3 = color,
	})
	corner(frame)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 170, 40))
	uiGradient.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 6
	uiStroke.Color = Color3.fromRGB(120, 70, 10)
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame
	corner(newFrame(frame, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.36, 0.3),
		Size = UDim2.fromScale(0.3, 0.18),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.35,
		Rotation = -30,
	}))

	local textLabel2 = textLabel(frame, "?", 132, Color3.new(1, 1, 1), Color3.fromRGB(120, 70, 10), 5)
	textLabel2.Size = UDim2.fromScale(1, 1)
	textLabel2.Position = UDim2.fromOffset(0, 4)
	local textLabel3 = textLabel(
		reveal,
		if hatch then hatch.Name else "Mystery Animal",
		54,
		Color3.new(1, 1, 1),
		Color3.fromRGB(30, 26, 36),
		4
	)
	textLabel3.AnchorPoint = Vector2.new(0.5, 0)
	textLabel3.Position = UDim2.new(0.5, 0, 0.42, 120)
	textLabel3.Size = UDim2.fromOffset(440, 58)
	local rarity = hatch and PetConfig.GetRarity(hatch.Rarity) or nil
	local textLabel4 = textLabel(
		reveal,
		if rarity then string.upper(rarity.Id) else "Animals coming soon!",
		30,
		if rarity then rarity.Color else Color3.fromRGB(126, 240, 88),
		if rarity then rarity.Dark else Color3.fromRGB(28, 72, 20),
		3
	)
	textLabel4.AnchorPoint = Vector2.new(0.5, 0)
	textLabel4.Position = UDim2.new(0.5, 0, 0.42, 176)
	textLabel4.Size = UDim2.fromOffset(440, 36)
	if isModel then
		glow.Visible = false
		frame.Visible = false
		textLabel3.Position = UDim2.new(0.5, 0, 0.5, -34)
		textLabel4.Position = UDim2.new(0.5, 0, 0.5, 24)
		local textLabelUiStroke = textLabel3:FindFirstChildOfClass("UIStroke")
		if textLabelUiStroke then textLabelUiStroke.Thickness = 5 end
	end

	local displayIncomeText = if hatch then PetConfig.GetDisplayIncomeText(hatch.PetId) else ""
	if displayIncomeText ~= "" then
		local income = textLabel(
			reveal, displayIncomeText, 50, Color3.fromRGB(120, 255, 90), Color3.fromRGB(16, 64, 12), 4.5
		)
		income.Name = "Income"
		income.AnchorPoint = Vector2.new(0.5, 0)
		income.Position = if isModel then UDim2.new(0.5, 0, 0.5, 62) else UDim2.new(0.5, 0, 0.42, 214)
		income.Size = UDim2.fromOffset(440, 56)
		local uiGradient2 = Instance.new("UIGradient")
		uiGradient2.Rotation = 90
		uiGradient2.Color = ColorSequence.new(Color3.fromRGB(190, 255, 150), Color3.fromRGB(70, 220, 60))
		uiGradient2.Parent = income
		local uiScale2 = Instance.new("UIScale")
		uiScale2.Scale = 0
		uiScale2.Parent = income
		reveal:GetPropertyChangedSignal("Visible"):Connect(function()
			if not reveal.Visible then return end
			task.delay(0.32, function()
				if not income.Parent then return end
				local TweenService = game:GetService("TweenService")
				uiScale2.Scale = 0.2
				TweenService:Create(uiScale2, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = 1,
				}):Play()
				income.Rotation = -8
				TweenService:Create(income, TweenInfo.new(0.6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
					Rotation = 0,
				}):Play()
				local sound = Instance.new("Sound")
				sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("SFX")
				sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
				sound.Volume = 0.45
				sound.PlaybackSpeed = 1.25
				sound.Parent = income
				sound:Play()
			end)
		end)
	end

	local confettiLayer = newFrame(eggHatchGui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	local flash = newFrame(eggHatchGui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
	})
	eggHatchGui.Parent = playerGui
	return {
		gui = eggHatchGui, scale = scale, vignette = vignette, flash = flash, rays = rays, raysRoot = raysRoot,
		reveal = reveal, revealScale = uiScale, confettiLayer = confettiLayer,
	}
end

local function ring(ui, vector: Vector2, p: number, p2: number, duration: number)
	local frame = newFrame(ui.gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.55,
	})
	corner(frame)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.Thickness = p2 * ui.scale
	uiStroke.Parent = frame
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	TweenService:Create(frame, tweenInfo, {
		Size = UDim2.fromOffset(p * ui.scale, p * ui.scale),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(uiStroke, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
		Thickness = 2,
	}):Play()
	Debris:AddItem(frame, duration + 0.05)
end

local function confetti(ui, vector: Vector2, count: number)
	local colors = {
		Color3.fromRGB(140, 228, 62),
		Color3.fromRGB(255, 214, 92),
		Color3.fromRGB(80, 200, 255),
		Color3.fromRGB(255, 110, 150),
		Color3.fromRGB(255, 255, 255),
	}
	local random = Random.new()
	local list = {}
	for i = 1, count do
		local frame = newFrame(ui.confettiLayer, {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(
				random:NextNumber(9, 15) * ui.scale,
				random:NextNumber(14, 22) * ui.scale
			),
			BackgroundColor3 = colors[i % #colors + 1], Position = UDim2.fromOffset(vector.X, vector.Y),
		})
		corner(frame, 0.2)
		local angle = random:NextNumber(0, 2 * math.pi)
		local product = random:NextNumber(380, 900) * ui.scale
		table.insert(list, {
			f = frame,
			x = vector.X,
			y = vector.Y,
			vx = math.cos(angle) * product,
			vy = math.sin(angle) * product - ui.scale * 350,
			rot = random:NextNumber(0, 360),
			vr = random:NextNumber(-540, 540),
		})
	end
	local startTime = os.clock()
	local lastTime = startTime
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local elapsed = now - lastTime
		lastTime = now
		local elapsed2 = now - startTime
		for _, item in ipairs(list) do
			item.vy += ui.scale * 1500 * elapsed
			item.vx *= 1 - 2.2 * elapsed
			item.vy *= 1 - 1.2 * elapsed
			item.x += item.vx * elapsed
			item.y += item.vy * elapsed
			item.rot += item.vr * elapsed
			item.f.Position = UDim2.fromOffset(item.x, item.y)
			item.f.Rotation = item.rot
			item.f.BackgroundTransparency = clamp01((elapsed2 - 0.9) / 0.5)
		end
		if elapsed2 > 1.5 then
			renderSteppedConnection:Disconnect()
			for _, item in ipairs(list) do
				item.f:Destroy()
			end
		end
	end)
end

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function groundColorAt(vector: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { effectsFolder(), (Workspace:FindFirstChild("Projectiles")) }
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), raycastParams)
	return raycastResult and raycastResult.Instance.Color or Color3.fromRGB(110, 170, 70)
end

local function emergeBurst(vector: Vector3)
	local result = groundColorAt(vector)
	local color = Color3.fromRGB(96, 64, 38)

	local eggHole = Instance.new("Part")
	eggHole.Name = "EggHole"
	eggHole.Shape = Enum.PartType.Cylinder
	eggHole.Anchored = true
	eggHole.CanCollide = false
	eggHole.CanQuery = false
	eggHole.CanTouch = false
	eggHole.Material = Enum.Material.SmoothPlastic
	eggHole.Color = color
	eggHole.Size = Vector3.new(0.12, 0.5, 0.5)
	eggHole.CFrame = CFrame.new(vector + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
	eggHole.Parent = effectsFolder()
	TweenService:Create(eggHole, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.12, 6.4, 6.4),
	}):Play()
	task.delay(2.2, function()
		if eggHole.Parent then
			TweenService:Create(eggHole, TweenInfo.new(0.8), { Transparency = 1 }):Play()
		end
	end)
	Debris:AddItem(eggHole, 3.2)

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 0.2, 1)
	part.CFrame = CFrame.new(vector + Vector3.new(0, 0.3, 0))
	part.Parent = effectsFolder()
	local impactDustClone = Assets.VFX:FindFirstChild("ImpactDust"):Clone()
	impactDustClone.Parent = part
	local lerped = result:Lerp(Color3.fromRGB(245, 240, 225), 0.7)
	for _, emitter in ipairs(impactDustClone:GetChildren()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Color = ColorSequence.new(lerped)
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.6),
				NumberSequenceKeypoint.new(0.4, 3.4),
				NumberSequenceKeypoint.new(1, 4.6),
			})
			emitter:Emit((emitter:GetAttribute("Burst") or 8) + 6)
		end
	end
	Debris:AddItem(part, 2.5)

	local random = Random.new()
	for i = 1, 12 do
		local soilChunk = Instance.new("Part")
		soilChunk.Name = "SoilChunk"
		soilChunk.Size = Vector3.one * random:NextNumber(0.3, 0.6)
		soilChunk.Color = (if i % 3 == 0 then result else color):Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.25))
		soilChunk.Material = Enum.Material.SmoothPlastic
		soilChunk.CanQuery = false
		soilChunk.CanTouch = false
		soilChunk.CollisionGroup = "Projectiles"
		local angle = i / 12 * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		soilChunk.CFrame = CFrame.new(vector + Vector3.new(math.cos(angle) * 1.4, 0.6, math.sin(angle) * 1.4))
			* CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		soilChunk.Parent = effectsFolder()
		soilChunk.AssemblyLinearVelocity = Vector3.new(
			math.cos(angle) * random:NextNumber(8, 14),
			random:NextNumber(22, 34),
			math.sin(angle) * random:NextNumber(8, 14)
		)
		soilChunk.AssemblyAngularVelocity = Vector3.new(
			random:NextNumber(-12, 12),
			random:NextNumber(-12, 12),
			random:NextNumber(-12, 12)
		)
		task.delay(1.1, function()
			if soilChunk.Parent then
				TweenService:Create(soilChunk, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(soilChunk, 1.6)
	end
end

local function sparkleEmitter(parent)
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "Sparkles"
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Rate = 0
	sparkles.Lifetime = NumberRange.new(0.45, 0.9)
	sparkles.Speed = NumberRange.new(6, 14)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Drag = 3
	sparkles.LightEmission = 1
	sparkles.LightInfluence = 0
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 236, 160))
	sparkles.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	sparkles.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.4) })
	sparkles.Rotation = NumberRange.new(0, 360)
	sparkles.RotSpeed = NumberRange.new(-200, 200)
	sparkles.Parent = parent
	return sparkles
end

local functions

function EggHatch.Play(data)
	if functions then functions.cancel() end
	local worldId = data.worldId or data.hatch and data.hatch.WorldId or nil
	if not EggMesh.BuildForWorld then
		warn("[EggHatch] EggMesh.BuildForWorld is missing (EggMesh was reverted?) - world eggs disabled")
	end
	local instance = EggMesh.BuildForWorld and EggMesh.BuildForWorld(worldId) or EggMesh.Build()
	if not instance then
		task.wait(v.done)
		return
	end
	local currentCamera = Workspace.CurrentCamera

	local pets = Assets:FindFirstChild("Pets")
	local model = data.hatch and type(data.hatch.Model) == "string" and pets and pets:FindFirstChild(data.hatch.Model)
		or nil
	local isModel = model ~= nil and model:IsA("Model")
	local clone = table.clone(v)
	if isModel then
		clone.exit += HatchConfig.PetRevealExtra
		clone.done += HatchConfig.PetRevealExtra
	end
	if data.onCover then clone.exit = clone.done + 100 end
	local unit = Vector3.new(data.forward.X, 0, data.forward.Z).Unit
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local vector = Vector3.new(data.ground.X, data.ground.Y, data.ground.Z) + unit * 3.2
	local vector_2 = vector + Vector3.new(0, 5.3, 0) - unit * 1.6
	local vector_3 = vector_2 - unit * 5.5 + Vector3.new(0, 0.45, 0) + unit2 * 0.15
	local cframe = currentCamera.CFrame
	local position = cframe.Position + cframe.LookVector * (cframe.Position - data.ground).Magnitude
	local unit3 = Vector3.new(vector_3.X - vector_2.X, 0, vector_3.Z - vector_2.Z).Unit

	local hatchEgg = instance:Clone()
	hatchEgg.Name = "HatchEgg"
	local parts = {}
	local offsets = {}
	local sizes = {}
	local parts2 = {}
	local partSet = {}
	local y = 0
	local v2 = 0
	for _, part in ipairs(hatchEgg:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			table.insert(parts, part)
			if part:GetAttribute("Section") == "Upper" then partSet[part] = true end
			offsets[part] = part:GetAttribute("Offset")
			sizes[part] = part.Size
			local match = tonumber(part.Name:match("^Crack(%d)$"))
			if match then
				parts2[match] = part
				part.Transparency = 1
			end
		end
	end
	local root = hatchEgg:FindFirstChild("Root")
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 14
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = root
	local sparkles = sparkleEmitter(root)
	hatchEgg.Parent = effectsFolder()

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Position = vector_2 - unit * 3.2 + Vector3.new(0, 2.6, 0) + unit2 * 2.4
	part.Parent = effectsFolder()
	local pointLight2 = Instance.new("PointLight")
	pointLight2.Color = Color3.fromRGB(255, 246, 232)
	pointLight2.Range = 16
	pointLight2.Brightness = 0
	pointLight2.Shadows = false
	pointLight2.Parent = part

	local depthOfFieldEffect = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	local v3
	if depthOfFieldEffect then
		v3 = {
			Enabled = depthOfFieldEffect.Enabled,
			FarIntensity = depthOfFieldEffect.FarIntensity,
			FocusDistance = depthOfFieldEffect.FocusDistance,
			InFocusRadius = depthOfFieldEffect.InFocusRadius,
			NearIntensity = depthOfFieldEffect.NearIntensity,
		}
	end
	local function setDof(dof: number)
		if not depthOfFieldEffect or not v3 then return end
		depthOfFieldEffect.Enabled = true
		local distance = (currentCamera.CFrame.Position - root.Position).Magnitude
		depthOfFieldEffect.FocusDistance = distance
		depthOfFieldEffect.InFocusRadius = (1 - dof) * 40 + 3.5
		depthOfFieldEffect.FarIntensity = v3.FarIntensity + (0.7 - v3.FarIntensity) * dof
		depthOfFieldEffect.NearIntensity = 0
	end
	local function restoreDof()
		if depthOfFieldEffect and v3 then
			for k, v in pairs(v3) do
				depthOfFieldEffect[k] = v
			end
		end
	end

	local ui = buildUI(data.hatch, isModel)
	local random = Random.new()

	local currentClone
	local scale = 1
	local v4 = 1
	local y2 = 2
	local currentPetRevealFx
	local emitter
	local lastValue = -1
	local function spawnPet()
		if not isModel or currentClone then return end
		local clone = model:Clone()
		for _, part in ipairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		scale = clone:GetScale()
		local _, size = clone:GetBoundingBox()

		v4 = math.min(1, 4.4 / size.Y, 4.8 / size.X, 4.6 / size.Z)
		if size.Y * v4 < 2 then v4 = math.min(2 / size.Y, 4.8 / size.X, 4.6 / size.Z) end
		y2 = size.Y * v4
		clone:ScaleTo(scale * v4 * 0.15)
		lastValue = 0.15
		clone:PivotTo(CFrame.new(vector_2))
		clone.Parent = effectsFolder()
		currentClone = clone

		local petRevealFx = Instance.new("Part")
		petRevealFx.Name = "PetRevealFx"
		petRevealFx.Anchored = true
		petRevealFx.CanCollide = false
		petRevealFx.CanQuery = false
		petRevealFx.CanTouch = false
		petRevealFx.Transparency = 1
		petRevealFx.Size = Vector3.new(2, y2, 2)
		petRevealFx.CFrame = CFrame.new(vector_2)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.fromRGB(255, 244, 220)
		pointLight.Range = 9
		pointLight.Brightness = 0.9
		pointLight.Shadows = false
		pointLight.Parent = petRevealFx
		emitter = sparkleEmitter(petRevealFx)
		emitter.Shape = Enum.ParticleEmitterShape.Box
		petRevealFx.Parent = effectsFolder()
		currentPetRevealFx = petRevealFx
		emitter:Emit(26)
		playSound("CineAmbience", 0.3)
	end

	local startTime = os.clock()
	local done = false
	local flag = false
	local currentIndex = 0
	local valuesByKey = {}
	local lastTime = startTime
	if data.onCover then
		local duration = math.max(0, clone.done - (data.coverLead or 0.3)) / math.max(EggHatch.TimeScale, 0.01)
		task.delay(duration, function()
			if not done then data.onCover() end
		end)
	end
	local cframe2 = CFrame.lookAt(
		vector - Vector3.new(0, halfHeight + 0.3, 0),
		vector - Vector3.new(0, halfHeight + 0.3, 0) + unit3
	)

	local function place(cframe: CFrame, p: number)
		root.CFrame = cframe
		y += (v2 - y) * 0.3
		for _, part in ipairs(parts) do
			if not valuesByKey[part] then
				part.Size = sizes[part] * p
				local offset = offsets[part]
				if partSet[part] then offset += Vector3.new(0, y, 0) end
				part.CFrame = cframe * CFrame.new(offset * p)
			end
		end
	end

	local function screenPoint(worldPoint: Vector3): Vector2
		local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
		return Vector2.new(viewportPoint.X, viewportPoint.Y)
	end

	local function hit(key: number)
		if next(partSet) then v2 = EggMesh.LidLift[math.min(key, #EggMesh.LidLift)] end
		local part = parts2[key]
		if part then
			part.Transparency = 0
			part.Color = Color3.new(1, 1, 1)
			TweenService:Create(part, TweenInfo.new(0.35), { Color = Color3.fromRGB(255, 176, 48) }):Play()
		end
		TweenService:Create(pointLight, TweenInfo.new(0.2), { Brightness = ({ 0.4, 0.8, 1.3 })[key] }):Play()
		sparkles:Emit(key * 4 + 6)
		ring(ui, screenPoint(root.Position), key * 120 + 360, 12, 0.45)
		playSound("EggCrack" .. key)
	end

	local function burst()
		flag = true
		for _, part in pairs(parts2) do
			part.Transparency = 1
		end
		local position = root.Position
		for _, part in ipairs(parts) do
			if not part.Name:find("Crack") then
				local offset = part.Position - position
				local unit4 = if offset.Magnitude > 0.05 then offset.Unit else Vector3.yAxis
				valuesByKey[part] = {
					pos = part.Position,
					vel = unit4 * random:NextNumber(18, 26) + Vector3.new(0, 7, 0) - unit * 2,
					rot = part.CFrame.Rotation,
					spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)),
				}
			end
		end
		sparkles.Speed = NumberRange.new(14, 30)
		sparkles:Emit(40)
		pointLight.Brightness = 10
		TweenService:Create(pointLight, TweenInfo.new(0.9), { Brightness = 0 }):Play()
		ui.flash.BackgroundTransparency = 0.05
		TweenService:Create(ui.flash, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
		ring(ui, screenPoint(position), 1500, 22, 0.6)
		confetti(ui, screenPoint(position), 30)
		playSound("EggBurst")
		playSound("EggReveal", 0.05)
	end

	local function cleanup()
		RunService:UnbindFromRenderStep("EggHatchCamera")
		restoreDof()
		if hatchEgg.Parent then hatchEgg:Destroy() end
		hatchEgg:Destroy()
		part:Destroy()
		if currentClone then
			currentClone:Destroy()
			currentClone = nil
		end
		if currentPetRevealFx then
			currentPetRevealFx:Destroy()
			currentPetRevealFx = nil
		end
		ui.gui:Destroy()
	end

	functions = {
		cancel = function()
			done = true
			cleanup()
			functions = nil
		end,
	}

	emergeBurst(vector)
	playSound("EggEmerge")
	playSound("EggSand", 0.1)
	playSound("EggWhoosh", clone.emergeEnd - 0.05)
	local set = {}
	local function once(text: string, p: number, p2: number, callback)
		if not set[text] and p <= p2 then
			set[text] = true
			callback()
		end
	end

	RunService:BindToRenderStep("EggHatchCamera", Enum.RenderPriority.Camera.Value + 1, function()
		if done then return end
		local now = os.clock()
		local product = math.min(now - lastTime, 0.05) * EggHatch.TimeScale
		lastTime = now
		local product2 = (now - startTime) * EggHatch.TimeScale

		local rz, rx, v = 0, 0, 1
		local y = vector.Y + halfHeight + 0.05
		local v5, ry

		if product2 < clone.emergeEnd then
			local v6 = product2 / 0.62
			local y3 = vector.Y - halfHeight - 0.3 + (y - (vector.Y - halfHeight - 0.3)) * easeOutBack(v6)
			v5 = Vector3.new(vector.X, y3, vector.Z)
			local ratio = product2 / clone.emergeEnd
			ry = (1 - easeOutCubic(ratio)) * math.rad(-150) + math.rad(-35)
			rz = math.sin(product2 * 18) * math.rad(8) * (1 - clamp01(product2 / clone.emergeEnd))
			v = easeOutBack(v6) * 0.15 + 0.85
		elseif product2 < clone.riseEnd then
			local ratio = (product2 - clone.emergeEnd) / (clone.riseEnd - clone.emergeEnd)
			local alpha = easeInOutCubic(ratio)
			local vector3 = Vector3.new(vector.X, y, vector.Z)
			v5 = vector3:Lerp(vector_2, alpha) + Vector3.new(0, math.sin(math.pi * alpha) * 0.8, 0)
			ry = (1 - alpha) * math.rad(-35) + alpha * (2 * math.pi)
			rx = math.sin(math.pi * alpha) * math.rad(-6)
		else
			v5 = vector_2 + Vector3.new(0, math.sin((product2 - clone.riseEnd) * 2.4) * 0.07, 0)
			ry = math.sin((product2 - clone.riseEnd) * 1.3) * math.rad(5) + 2 * math.pi
		end

		for i, hit2 in ipairs(clone.hits) do
			once("hit" .. i, hit2, product2, function()
				currentIndex = i
				hit(i)
			end)
			local difference = product2 - hit2
			if difference >= 0 and difference < 0.6 then
				local v6 = math.rad(10 + i * 4)
				rz += v6 * math.exp(-7 * difference) * math.sin(28 * difference)
				v *= math.exp(-10 * difference) * 0.09 * math.cos(26 * difference) + 1
			end
		end

		if product2 >= clone.hits[1] and product2 < clone.burst then
			local max = math.rad(currentIndex * 0.7 + 0.5)
			rz += random:NextNumber(-max, max)
			rx += random:NextNumber(-max, max)
		end

		if product2 >= clone.charge and product2 < clone.burst then
			local ratio = (product2 - clone.charge) / (clone.burst - clone.charge)
			local v6 = math.rad(2.5 + 4 * ratio)
			rz += math.sin(product2 * 90) * v6
			rx += math.cos(product2 * 77) * v6 * 0.6
			v *= easeInOutCubic(ratio) * 0.14 + 1
			pointLight.Brightness = 1.3 + 3 * ratio
		end
		once("charge", clone.charge, product2, function()
			sparkles.Rate = 30
			ring(ui, screenPoint(root.Position), 700, 16, 0.5)
		end)
		once("glow", clone.glow, product2, function()
			for _, part in ipairs(parts) do
				if not part.Name:find("Crack") then
					part.Material = Enum.Material.Neon
					part.Color = Color3.fromRGB(255, 250, 225)
				end
			end
		end)
		once("burst", clone.burst, product2, function()
			sparkles.Rate = 0
			burst()
			spawnPet()
		end)

		local cframe3 = CFrame.lookAt(v5, v5 + unit3) * CFrame.Angles(0, ry, 0)
		local cframe4 = CFrame.new(0, -halfHeight * v, 0)
		cframe2 = cframe3 * cframe4 * CFrame.Angles(rx, 0, rz) * cframe4:Inverse()
		place(cframe2, v)

		if flag then
			local difference = product2 - clone.burst
			for k, value in pairs(valuesByKey) do
				value.vel += Vector3.new(0, -55, 0) * product
				value.vel *= 1 - 1.5 * product
				value.pos += value.vel * product
				value.rot *= CFrame.Angles(value.spin.X * product, value.spin.Y * product, value.spin.Z * product)
				k.CFrame = CFrame.new(value.pos) * value.rot
				k.Transparency = clamp01((difference - 0.25) / 0.45)
			end
			if difference > 0.8 and hatchEgg.Parent then hatchEgg.Parent = nil end
		end

		local cframe5

		if product2 < clone.emergeEnd then
			local ratio = product2 / clone.emergeEnd
			local alpha = easeInOutCubic(ratio)
			local target = position:Lerp(v5, alpha)
			local position2 = cframe.Position:Lerp(cframe.Position + (v5 - cframe.Position) * 0.12, alpha)
			cframe5 = CFrame.lookAt(position2, target)
		elseif product2 < clone.riseEnd + 0.15 then
			local ratio = (product2 - clone.emergeEnd) / (clone.riseEnd + 0.15 - clone.emergeEnd)
			local alpha = easeInOutCubic(ratio)
			local position2 = cframe.Position + (Vector3.new(vector.X, y, vector.Z) - cframe.Position) * 0.12
			local position3 = position2:Lerp(vector_3, alpha) + Vector3.new(0, math.sin(math.pi * alpha) * 1.2, 0)
			cframe5 = CFrame.lookAt(position3, v5)
		else
			local v6 = (product2 - clone.riseEnd) * 0.12
			cframe5 = CFrame.lookAt(vector_3 - unit * math.min(v6, 0.25) * -1, vector_2)
		end

		local max = 0
		for _, hit2 in ipairs(clone.hits) do
			local difference = product2 - hit2
			if difference >= 0 and difference < 0.25 then
				max = math.max(max, 0.09 * (1 - difference / 0.25))
			end
		end
		local difference = product2 - clone.burst
		if difference >= 0 and difference < 0.35 then
			max = math.max(max, 0.22 * (1 - difference / 0.35))
		end
		if product2 >= clone.charge and product2 < clone.burst then max = math.max(max, 0.035) end
		if max > 0 then
			cframe5 *= CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
		end
		if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end
		currentCamera.CFrame = cframe5
		currentCamera.FieldOfView = data.baseFov

		local dof
		if product2 < clone.emergeEnd then
			dof = 0
		elseif product2 < clone.exit then
			dof = smooth((product2 - clone.emergeEnd) / 0.6)
		else
			dof = 1 - smooth((product2 - clone.exit) / 0.4)
		end
		setDof(dof)
		local v6 = (product2 - 0.6) / 0.6
		pointLight2.Brightness = smooth(v6) * 0.9 * (1 - smooth((product2 - clone.exit) / 0.4))
		for _, guiObject in ipairs(ui.vignette) do
			guiObject.BackgroundTransparency = 1 - dof * 0.9
		end

		local v7
		if product2 < clone.charge then
			v7 = 0
		elseif product2 < clone.burst then
			v7 = smooth((product2 - clone.charge) / (clone.burst - clone.charge)) * 0.35
		elseif product2 < clone.exit then
			v7 = smooth((product2 - clone.burst) / 0.15) * 0.65 + 0.35
		else
			v7 = 1 - smooth((product2 - clone.exit) / 0.4)
		end
		local v8 = product2 * 22
		for _, ray in ipairs(ui.rays) do
			ray.Rotation = ray:GetAttribute("BaseRotation") + v8
			ray.BackgroundTransparency = 1 - v7 * 0.85
		end

		if currentClone then
			local difference2 = product2 - clone.burst
			local clamp01_2 = clamp01(difference2 / 0.55)
			local v9 = easeOutBack(clamp01_2) * 0.85 + 0.15
			local vector_4 = vector_2 - Vector3.new(0, 1.55, 0)
			local difference3 = vector_2 - Vector3.new(0, y2 * 0.5 * 0.15, 0)
			local position2 = difference3:Lerp(vector_4, easeOutCubic(clamp01_2))
				+ Vector3.new(0, math.sin(math.pi * clamp01_2) * 0.9, 0)
			local clamp01_3 = clamp01(difference2 / 0.65)
			local ry2 = (1 - easeOutCubic(clamp01_3)) * math.rad(170)
			local v10 = 1
			if difference2 > 0.6 then
				ry2 += math.sin((difference2 - 0.6) * 1.8) * math.rad(9)
				position2 += Vector3.new(0, math.sin((difference2 - 0.6) * 4) * 0.06, 0)

				local v11 = difference2 - 1.15
				if v11 >= 0 and v11 < 0.4 then
					position2 += Vector3.new(0, math.sin(math.pi * v11 / 0.4) * 0.45, 0)
					v10 = math.sin(math.pi * v11 / 0.2) * 0.05 + 1
				end
			end
			if product2 >= clone.exit then
				local ratio = (product2 - clone.exit) / (clone.done - clone.exit - 0.05)
				local alpha = easeInOutCubic(ratio)
				v9 *= 1 - alpha * 0.85
				position2 = position2:Lerp(vector_4 - Vector3.new(0, 2.2, 0) - unit * 1.2, alpha)
				if emitter then emitter.Rate = 0 end
			end
			v9 *= v10
			if math.abs(v9 - lastValue) > 0.004 then
				lastValue = v9
				currentClone:ScaleTo(scale * v4 * math.max(v9, 0.02))
			end
			currentClone:PivotTo(CFrame.lookAt(position2, position2 + unit3) * CFrame.Angles(0, ry2, 0))
			if currentPetRevealFx then
				currentPetRevealFx.CFrame = CFrame.new(position2 + Vector3.new(0, y2 * 0.5 * v9, 0))
				if difference2 > 0.6 and emitter and emitter.Rate == 0 and product2 < clone.exit then
					emitter.Rate = 4
				end
			end
		end

		local v9 = if isModel then clone.reveal + 0.3 else clone.reveal
		once("reveal", v9, product2, function()
			ui.reveal.Visible = true
			ui.revealScale.Scale = 0
		end)
		if product2 >= v9 then
			local v10 = (product2 - v9) / 0.42
			local v11 = easeOutBack(v10) * ui.scale
			local udim = UDim2.fromScale(0.5, if isModel then 0.74 else 0.46)
			if product2 >= clone.exit then
				local ratio = (product2 - clone.exit) / (clone.done - clone.exit - 0.05)
				local result = easeInOutCubic(ratio)
				v11 *= 1 - result * 0.85
				udim = UDim2.fromScale(0.5, (isModel and 0.74 or 0.46) + result * 0.5)
			end

			ui.revealScale.Scale = v11 * (math.sin((product2 - v9) * 5) * 0.025 + 1)
			ui.reveal.Position = udim
			ui.reveal.Rotation = if isModel then 0 else math.sin((product2 - v9) * 3) * 3
		end
	end)

	while not done and (os.clock() - startTime) * EggHatch.TimeScale < clone.done do
		task.wait()
	end
	if not done then
		cleanup()
		functions = nil
	end
end

function EggHatch.Cancel()
	if functions then functions.cancel() end
end

return EggHatch