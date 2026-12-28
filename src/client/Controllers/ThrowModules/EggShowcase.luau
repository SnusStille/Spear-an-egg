local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SplitConfig = require(Shared:WaitForChild("SplitConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local SecretConfig = require(Shared:WaitForChild("SecretConfig"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local EggMesh = require(script.Parent:WaitForChild("EggMesh"))
local CineAudio = require(script.Parent:WaitForChild("CineAudio"))
local ClaimPrompt = require(script.Parent:WaitForChild("ClaimPrompt"))
local SplitFX = require(script.Parent:WaitForChild("SplitFX"))
local CreatureReveal = require(script.Parent:WaitForChild("CreatureReveal"))
local RewardCard = require(script.Parent:WaitForChild("RewardCard"))
local PetShowcase = require(script.Parent:WaitForChild("PetShowcase"))
local RarityRatingConfig = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RarityRatingConfig")
)
local RarityReveal = require(script.Parent:WaitForChild("RarityReveal"))
local FateShatter = require(script.Parent:WaitForChild("FateShatter"))

local EggShowcase = {}

local Showcase = SplitConfig.Showcase
local halfHeight = EggMesh.Height / 2

local FredokaOne = Enum.Font.FredokaOne

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local _ = Color3.fromRGB(255, 196, 70)

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function easeOutCubic(p)
	p = clamp01(p)
	return 1 - (1 - p) ^ 3
end
local function easeInOutCubic(p)
	p = clamp01(p)

	return if p < 0.5 then 4 * p * p * p else 1 - (-2 * p + 2) ^ 3 / 2
end
local function easeOutBack(p)
	p = clamp01(p)

	return 1 + 2.6 * (p - 1) ^ 3 + 1.6 * (p - 1) ^ 2
end

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

local function rarityInfo(p: string?)
	if p == SecretConfig.RarityId then
		return { Id = "Secret", Order = 6, Color = white, Dark = black }
	end
	return if p then PetConfig.GetRarity(p) else nil
end
local function rarityOrder(p: string?)
	local rarityInfo2 = rarityInfo(p)
	return rarityInfo2 and rarityInfo2.Order or 0
end

local function makeGui()
	local eggShowcaseGui = Instance.new("ScreenGui")
	eggShowcaseGui.Name = "EggShowcaseGui"
	eggShowcaseGui.IgnoreGuiInset = true
	eggShowcaseGui.ResetOnSpawn = false
	eggShowcaseGui.DisplayOrder = 22
	eggShowcaseGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local function frame(items)
		local frame2 = Instance.new("Frame")
		frame2.BorderSizePixel = 0
		for k, item in pairs(items) do
			frame2[k] = item
		end
		frame2.Parent = eggShowcaseGui
		return frame2
	end
	local vignette = {}
	for _, v in ipairs({
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(1, 0.3), rot = 90 },
		{ pos = UDim2.fromScale(0, 0.7), size = UDim2.fromScale(1, 0.3), rot = 270 },
		{ pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(0.22, 1), rot = 0 },
		{ pos = UDim2.fromScale(0.78, 0), size = UDim2.fromScale(0.22, 1), rot = 180 },
	}) do
		local frame2 = frame({ Position = v.pos, Size = v.size, BackgroundColor3 = black, BackgroundTransparency = 1 })
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = v.rot
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame2
		table.insert(vignette, frame2)
	end
	local flash = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BackgroundTransparency = 1 })
	flash.ZIndex = 40
	local black2 = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = black, BackgroundTransparency = 1 })
	black2.ZIndex = 50
	eggShowcaseGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return { gui = eggShowcaseGui, vignette = vignette, flash = flash, black = black2 }
end

local function label(parent, text: string, textSize: number, textColor: Color3, color: Color3, thickness: number)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Font = FredokaOne
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = thickness
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.Parent = textLabel
	textLabel.Parent = parent
	return textLabel
end

local function screenRing(parent, vector: Vector2, p: number, thickness: number, duration: number, color: Color3)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(vector.X, vector.Y)
	frame.Size = UDim2.fromOffset(30, 30)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 30
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = thickness
	uiStroke.Transparency = 0.15
	uiStroke.Parent = frame
	frame.Parent = parent
	TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(p, p),
	}):Play()
	TweenService:Create(uiStroke, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
		Thickness = 1,
	}):Play()
	Debris:AddItem(frame, duration + 0.05)
end

local function caption(
	parent,
	hatch,
	clamped: number,
	position: UDim2,
	p: number,
	hero: boolean?,
	value: number?,
	noOdds: boolean?
)
	local caption2 = Instance.new("Frame")
	caption2.Name = "Caption"
	caption2.AnchorPoint = Vector2.new(0.5, 1)
	caption2.Position = position
	caption2.Size = UDim2.fromOffset(520, 160)
	caption2.BackgroundTransparency = 1
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0
	uiScale.Parent = caption2
	local isRarityId = hatch and hatch.Rarity == SecretConfig.RarityId
	local rarityInfo2 = rarityInfo(hatch and hatch.Rarity)
	label(
		caption2,
		if hatch then hatch.Name else "Mystery Animal",
		56,
		white,
		if isRarityId then black else Color3.fromRGB(28, 24, 36),
		if isRarityId then 6 else 5
	).Size = UDim2.new(1, 0, 0, 60)
	local yOffset = 60
	if not rarityInfo2 then
		local textLabel = label(
			caption2, "MORE ANIMALS COMING SOON!", 32, Color3.fromRGB(126, 240, 88), Color3.fromRGB(28, 72, 20), 3.5
		)
		textLabel.Position = UDim2.fromOffset(0, yOffset)
		textLabel.Size = UDim2.new(1, 0, 0, 38)
		yOffset += 42
	elseif not hero then
		RarityReveal.Title(caption2, hatch.Rarity, {
			position = UDim2.new(0.5, 0, 0, yOffset + 21),
			size = 36,
			scale = 1,
			impact = (value or 1) == 1,
			sound = (value or 1) == 1,
			delay = 0.05,
		})
		yOffset += 44
	end
	local odds

	local result = RarityRatingConfig.ForHatch(hatch)
	if rarityInfo2 and hatch and type(result) == "number" and not isRarityId and not noOdds then
		odds = RarityReveal.Odds(caption2, result, hatch.Rarity, {
			position = UDim2.new(0.5, 0, 0, yOffset + 27),
			size = 46,
			scale = 1,
			delay = 0.3 + ((value or 1) - 1) * 0.35,
			silent = (value or 1) > 1,
			caption = RarityRatingConfig.CaptionFor(hatch),
		})
		yOffset += 70
	end
	local displayIncomeText = ""
	local color = Color3.fromRGB(130, 255, 96)
	local color2 = Color3.fromRGB(16, 64, 12)
	if hatch and hatch.Prototype then
		displayIncomeText = "PROTOTYPE - TEST ONLY - NOT AWARDED"
		color = Color3.fromRGB(255, 96, 96)
		color2 = Color3.fromRGB(70, 0, 0)
	elseif hatch then
		displayIncomeText = PetConfig.GetDisplayIncomeText(hatch.PetId)
	end
	if displayIncomeText ~= "" then
		local textLabel = label(
			caption2,
			displayIncomeText,
			if hatch and hatch.Prototype then 26 else 46,
			color,
			color2,
			4.5
		)
		textLabel.Position = UDim2.fromOffset(0, yOffset)
		textLabel.Size = UDim2.new(1, 0, 0, 52)
		yOffset += 54
	end
	caption2.Size = UDim2.fromOffset(520, math.max(yOffset, 100))
	caption2.Parent = parent
	TweenService:Create(uiScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = clamped * p,
	}):Play()
	return caption2, odds
end

local function titleBanner(parent, banner: string, scale: number, text: string?)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.17)
	frame.Size = UDim2.fromOffset(1000, 130)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 35
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = scale * 2.2
	uiScale.Parent = frame
	local textLabel = label(frame, banner, 64, white, black, 7)
	textLabel.Size = UDim2.new(1, 0, 0, 80)
	textLabel.ZIndex = 35
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, white),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(215, 215, 222)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 150)),
	})
	uiGradient.Parent = textLabel
	local clone = textLabel:Clone()
	clone:ClearAllChildren()
	clone.TextTransparency = 1
	clone.ZIndex = 36
	clone.Parent = frame
	if text then
		local textLabel2 = label(frame, text, 28, Color3.fromRGB(255, 110, 110), Color3.fromRGB(60, 0, 0), 3)
		textLabel2.Position = UDim2.fromOffset(0, 84)
		textLabel2.Size = UDim2.new(1, 0, 0, 34)
		textLabel2.ZIndex = 35
	end
	frame.Parent = parent
	TweenService:Create(uiScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = scale,
	}):Play()
	task.delay(0.3, function()
		if not clone.Parent then return end
		clone.TextTransparency = 0.1
		TweenService:Create(clone, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
	end)
	return frame
end

local function eggFx(eggShowcase, vector: Vector3, data, worldId: string?, p: number, flag: boolean, value: number?)
	local v = value or 5.6
	local base = newPart(eggShowcase, {
		Name = "EggGlowDisc", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = data.Glow, Transparency = 1, Size = Vector3.new(0.08, 0.5, 0.5),
		CFrame = CFrame.new(vector + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	local pointLight
	if flag then
		pointLight = Instance.new("PointLight")
		pointLight.Color = data.Glow
		pointLight.Range = 12
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = base
	end
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0.3, 0, 0)
	attachment.Parent = base
	local aura = Instance.new("ParticleEmitter")
	aura.Name = "Aura"
	aura.Texture = (worldId == "Umbral" or worldId == "Abyss") and "rbxasset://textures/particles/smoke_main.dds"
		or "rbxasset://textures/particles/sparkles_main.dds"
	aura.Color = ColorSequence.new(data.Mist, data.Glow)
	aura.LightEmission = if worldId == "Umbral" then 0.4 else 0.9
	aura.LightInfluence = 0
	aura.Shape = Enum.ParticleEmitterShape.Disc
	aura.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	aura.EmissionDirection = Enum.NormalId.Right
	aura.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.5, if worldId == "Umbral" or worldId == "Abyss" then 1.4 else 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	aura.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	aura.Lifetime = NumberRange.new(0.9, 1.6)
	aura.Speed = NumberRange.new(0.8, 2.2)
	aura.SpreadAngle = Vector2.new(25, 25)
	aura.Rate = 0
	aura.Parent = attachment
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "Motes"
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(data.Spark)
	motes.LightEmission = 1
	motes.LightInfluence = 0
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if data.Embers then 0.22 else 0.3),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Lifetime = NumberRange.new(0.8, 1.4)
	motes.Speed = NumberRange.new(if data.Embers then 4 else 1.5, if data.Embers then 8 else 3)
	motes.SpreadAngle = Vector2.new(30, 30)
	motes.EmissionDirection = Enum.NormalId.Right
	motes.Rate = 0
	motes.Parent = attachment
	local function setLevel(level: number)
		aura.Rate = (level * 10 + 4) * p
		motes.Rate = (if data.Embers then level * 14 + 6 else level * 6 + 2) * p
	end
	local function open(transparency: number?)
		base.Transparency = 0.7
		TweenService:Create(base, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.08, v, v),
			Transparency = transparency or 0.55,
		}):Play()
		if pointLight then
			TweenService:Create(pointLight, TweenInfo.new(0.6), { Brightness = 1.4 }):Play()
		end
	end
	local function close()
		aura.Rate = 0
		motes.Rate = 0
		TweenService:Create(base, TweenInfo.new(0.35), { Transparency = 1, Size = Vector3.new(0.08, 0.5, 0.5) }):Play()
		if pointLight then
			TweenService:Create(pointLight, TweenInfo.new(0.35), { Brightness = 0 }):Play()
		end
	end
	return {
		base = base,
		light = pointLight,
		mist = aura,
		motes = motes,
		setLevel = setLevel,
		open = open,
		close = close,
	}
end

local function dustBurst(eggShowcase, ground: Vector3, p: number, random)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { effectsFolder(), (Workspace:FindFirstChild("Projectiles")) }
	local raycastResult = Workspace:Raycast(ground + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), raycastParams)
	local color = raycastResult and raycastResult.Instance.Color or Color3.fromRGB(110, 170, 70)
	local part = newPart(eggShowcase, {
		Name = "EmergeDust",
		Transparency = 1,
		Size = Vector3.new(1, 0.2, 1),
		CFrame = CFrame.new(ground + Vector3.new(0, 0.3, 0)),
	})
	local impactDust = Assets.VFX:FindFirstChild("ImpactDust")
	if impactDust then
		local impactDustClone = impactDust:Clone()
		impactDustClone.Parent = part
		for _, emitter in ipairs(impactDustClone:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Color = ColorSequence.new(color:Lerp(Color3.fromRGB(245, 240, 225), 0.7))
				emitter:Emit(math.floor((emitter:GetAttribute("Burst") or 8) * p))
			end
		end
	end
	Debris:AddItem(part, 2.5)
	local color2 = Color3.fromRGB(96, 64, 38)
	for i = 1, math.floor(p * 6 + 3) do
		local part2 = newPart(eggShowcase, {
			Name = "Soil", Anchored = false, Size = Vector3.one * random:NextNumber(0.28, 0.55),
			Color = if i % 3 == 0 then color else color2, Material = Enum.Material.SmoothPlastic,
		})
		part2.CollisionGroup = "Projectiles"
		local angle = random:NextNumber(0, 2 * math.pi)
		part2.CFrame = CFrame.new(ground + Vector3.new(math.cos(angle) * 1.4, 0.6, math.sin(angle) * 1.4))
		part2.AssemblyLinearVelocity = Vector3.new(
			math.cos(angle) * random:NextNumber(6, 12),
			random:NextNumber(18, 28),
			math.sin(angle) * random:NextNumber(6, 12)
		)
		part2.AssemblyAngularVelocity = Vector3.new(
			random:NextNumber(-12, 12),
			random:NextNumber(-12, 12),
			random:NextNumber(-12, 12)
		)
		task.delay(1, function()
			if part2.Parent then
				TweenService:Create(part2, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(part2, 1.5)
	end
end

local function buildEgg(parent, instance, worldFx, options)
	options = options or {}
	local clone = instance:Clone()
	clone.Name = options.name or "ShowcaseEgg"
	local parts = {}
	local offsets = {}
	local sizes = {}
	local lid = {}
	local cracks = {}
	local seam
	for _, part in ipairs(clone:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			table.insert(parts, part)
			offsets[part] = part:GetAttribute("Offset")
			sizes[part] = part.Size
			if part:GetAttribute("Section") == "Upper" then lid[part] = true end
			if part.Name:match("^Crack") then
				part.Transparency = 1
				table.insert(cracks, part)
				if part.Name == "Crack1" then seam = part end
			elseif options.secret then
				local _, _, value = part.Color:ToHSV()
				part.Color = Color3.fromHSV(0, 0, 0.05 + value * 0.13)
				if part.Material == Enum.Material.Neon then
					part.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
	local root = clone:FindFirstChild("Root")
	local pointLight
	if options.light then
		pointLight = Instance.new("PointLight")
		pointLight.Color = options.glow or worldFx.Glow
		pointLight.Range = options.lightRange or 10
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = root
	end
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, options.glow or worldFx.Spark)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8 * (options.scale or 1)),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 0.5),
	})
	particleEmitter.Lifetime = NumberRange.new(0.4, 0.8)
	particleEmitter.Speed = NumberRange.new(6, 14)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Drag = 3
	particleEmitter.Rate = 0
	particleEmitter.Parent = root
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter2.Color = ColorSequence.new(options.glow or worldFx.Spark, options.glow or worldFx.Glow)
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter2.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter2.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter2.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.6, 0.35 * (options.scale or 1)),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter2.Lifetime = NumberRange.new(0.4, 0.6)
	particleEmitter2.Speed = NumberRange.new(5, 7)
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = root
	clone.Parent = parent
	local loose = {}
	if options.secret then
		for _, crack in ipairs(cracks) do
			crack.Parent = parent
			table.insert(loose, crack)
		end
		local secretShell = Instance.new("Highlight")
		secretShell.Name = "SecretShell"
		secretShell.FillColor = Color3.fromRGB(8, 8, 10)
		secretShell.FillTransparency = 0.08
		secretShell.OutlineColor = Color3.fromRGB(255, 190, 40)
		secretShell.OutlineTransparency = 0
		secretShell.DepthMode = Enum.HighlightDepthMode.Occluded
		secretShell.Parent = clone
	end
	return {
		loose = loose,
		model = clone, root = root, parts = parts, offsets = offsets, sizes = sizes, lid = lid, seam = seam, cracks = cracks,
		inner = pointLight, sparkles = particleEmitter, gather = particleEmitter2,
		lidY = 0,
		lidTarget = 0,
		shards = nil,
		gone = false,
	}
end

local function placeEgg(egg, position: Vector3, vector3: Vector3, ry: number, p: number, sum: number?, sum2: number?)
	if egg.gone or egg.shards then return end
	egg.lidY += (egg.lidTarget - egg.lidY) * 0.3
	local cframe = CFrame.lookAt(position, position + vector3) * CFrame.Angles(0, ry, 0)
	local cframe2 = CFrame.new(0, -halfHeight * p, 0)
	local cframe3 = cframe * cframe2 * CFrame.Angles(sum2 or 0, 0, sum or 0) * cframe2:Inverse()
	egg.root.CFrame = cframe3
	for _, part in ipairs(egg.parts) do
		part.Size = egg.sizes[part] * p
		local offset = egg.offsets[part]
		if egg.lid[part] then offset += Vector3.new(0, egg.lidY, 0) end
		part.CFrame = cframe3 * CFrame.new(offset * p)
	end
end

local function shatter(state, random, min: number, max: number, vector3: Vector3)
	local position = state.root.Position
	state.shards = {}

	local secretShell = state.model:FindFirstChild("SecretShell")
	if secretShell then
		TweenService:Create(secretShell, TweenInfo.new(0.7), {
			FillTransparency = 0.5,
			OutlineTransparency = 0.6,
		}):Play()
	end
	for _, part in ipairs(state.parts) do
		if part.Name:match("^Crack") then
			part.Transparency = 1
		else
			local offset = part.Position - position
			local unit = if offset.Magnitude > 0.05 then offset.Unit else Vector3.yAxis
			state.shards[part] = {
				pos = part.Position, vel = unit * random:NextNumber(min, max) + vector3, rot = part.CFrame.Rotation,
				spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)),
			}
		end
	end
	state.sparkles.Rate = 0
	state.gather.Rate = 0
end

local function stepShards(egg, p: number, p2: number)
	if not egg.shards then return end
	for k, shard in pairs(egg.shards) do
		shard.vel += Vector3.new(0, -55, 0) * p
		shard.vel *= 1 - p * 1.5
		shard.pos += shard.vel * p
		shard.rot *= CFrame.Angles(shard.spin.X * p, shard.spin.Y * p, shard.spin.Z * p)
		k.CFrame = CFrame.new(shard.pos) * shard.rot
		k.Transparency = clamp01((p2 - 0.25) / 0.45)
	end
	if p2 > 0.85 then
		egg.model:Destroy()
		for _, instance in ipairs(egg.loose or {}) do
			instance:Destroy()
		end
		egg.shards = nil
		egg.gone = true
	end
end

local function hideEgg(egg)
	if egg.gone then return end
	egg.gone = true
	egg.model:Destroy()
	for _, instance in ipairs(egg.loose or {}) do
		instance:Destroy()
	end
end

local Pets = Assets:FindFirstChild("Pets")

local function petWidth(hatch): number
	local model = hatch and type(hatch.Model) == "string" and Pets and Pets:FindFirstChild(hatch.Model)
	if not model or not model:IsA("Model") then return 4 end
	local _, size = model:GetBoundingBox()
	return math.max(size.X, size.Z)
end
local function spawnPet(folder, hatch, data)
	local model = hatch and type(hatch.Model) == "string" and Pets and Pets:FindFirstChild(hatch.Model)
	if not model or not model:IsA("Model") then return nil end
	local clone = model:Clone()
	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end

	pcall(function()
		local CreatureScale = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureScale"))
		CreatureScale.ApplySize(clone, CreatureScale.SizeOf(hatch), "Reveal")
	end)

	pcall(function()
		local VisualMutation = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VisualMutation"))
		VisualMutation.ApplyAsync(clone, hatch.PetId, hatch)
	end)
	local scale = clone:GetScale()
	local _, size = clone:GetBoundingBox()

	local fit = 1
	if data and data.maxH then
		fit = math.min(data.maxH / size.Y, data.maxW / math.max(size.X, size.Z))
		if size.Y * fit < data.minH then
			fit = math.min(data.minH / size.Y, data.maxW * 1.15 / math.max(size.X, size.Z))
		end
	end
	local creatureReveal
	if CreatureReveal.Supports(clone) then
		creatureReveal = CreatureReveal.New(clone, { folder = folder, scale = scale * fit })
	end
	clone:ScaleTo(scale * fit * 0.12)
	if hatch.Rarity == SecretConfig.RarityId then
		local highlight = Instance.new("Highlight")
		highlight.FillColor = white
		highlight.FillTransparency = if hatch.Prototype then 0.55 else 0.86
		highlight.OutlineColor = white
		highlight.OutlineTransparency = 1
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = clone
		if hatch.Prototype then
			for _, part in ipairs(clone:GetDescendants()) do
				if part:IsA("BasePart") then
					local _, _, value = part.Color:ToHSV()
					part.Color = Color3.fromHSV(0, 0, value)
				end
			end
		end
	end
	clone.Parent = folder
	return {
		model = clone,
		base = scale,
		fit = fit,
		h = size.Y * fit,
		w = math.max(size.X, size.Z) * fit,
		shown = 0.12,
		born = 0,
		reveal = creatureReveal,
	}
end

local function posePet(
	pet,
	p: number,
	from: Vector3,
	stand: Vector3,
	vector3: Vector3,
	unit: Vector3,
	p2: number,
	p3: number
)
	local clamp01_2 = clamp01(p / 0.55)
	local shown = (0.12 + 0.88 * easeOutBack(clamp01_2)) * (p3 + 1)
	if pet.reveal then
		shown = (0.12 + 0.88 * easeOutCubic(clamp01_2)) * (p3 * 0.3 + 1)
	end
	if math.abs(shown - pet.shown) > 0.004 then
		pet.shown = shown
		pet.model:ScaleTo(pet.base * pet.fit * math.max(shown, 0.02))
	end
	local position = from:Lerp(stand, easeOutCubic(clamp01_2)) + Vector3.yAxis * math.sin(math.pi * clamp01_2) * p2
	local product = (vector3 - position) * Vector3.new(1, 0, 1)
	local v = if product.Magnitude > 0.1 then product.Unit else -unit
	local v2 = math.rad(200) * (1 - easeOutCubic(clamp01(p / 0.7)))
	local v3 = math.cos(math.max(0, p - 0.7) * 0.55) * math.rad(35)
	pet.model:PivotTo(CFrame.lookAt(position, position + v) * CFrame.Angles(0, v3 + v2, 0))
end

local function petAura(eggShowcase, position: Vector3, pet, rarity: string?)
	local rarityInfo2 = rarityInfo(rarity)
	local isRarityId = rarity == SecretConfig.RarityId
	local part = newPart(eggShowcase, {
		Name = "PetAura",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	local attachment = Instance.new("Attachment")
	attachment.Parent = part
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, if rarityInfo2 then rarityInfo2.Color else white)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Shape = Enum.ParticleEmitterShape.Cylinder
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.32),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Lifetime = NumberRange.new(1.2, 2)
	particleEmitter.Speed = NumberRange.new(0.6, 1.4)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Rate = if rarityOrder(rarity) >= 4 then 14 else 6
	attachment.Position = Vector3.new(0, pet.h * 0.3, 0)
	particleEmitter.Parent = attachment
	part.Size = Vector3.new(pet.w * 0.9 + 1, pet.h * 0.6, pet.w * 0.9 + 1)
	if isRarityId then
		local particleEmitter2 = Instance.new("ParticleEmitter")
		particleEmitter2.Texture = "rbxasset://textures/particles/smoke_main.dds"
		particleEmitter2.Color = ColorSequence.new(black)
		particleEmitter2.LightEmission = 0
		particleEmitter2.LightInfluence = 0
		particleEmitter2.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.2),
			NumberSequenceKeypoint.new(1, 3.5),
		})
		particleEmitter2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter2.Lifetime = NumberRange.new(1.4, 2.2)
		particleEmitter2.Speed = NumberRange.new(0.5, 1.5)
		particleEmitter2.Rate = 10
		particleEmitter2.Shape = Enum.ParticleEmitterShape.Disc
		particleEmitter2.EmissionDirection = Enum.NormalId.Top
		particleEmitter2.Parent = attachment
	end
	return part
end

local currentValue

function EggShowcase.Play(data)
	EggShowcase.Cancel()
	local hatches = data.hatches or {}
	local result = SplitConfig.Get(data.tierId)
	local v = result and SplitConfig.Fusion[result.Id] or nil
	local flag = v ~= nil
	local isJackpot = flag and result.Id == "Jackpot"

	local isRarityId = isJackpot and hatches[1] ~= nil and hatches[1].Rarity == SecretConfig.RarityId
	local isTriple = flag and result.Id == "Triple"
	local worldId = data.worldId or hatches[1] and hatches[1].WorldId or nil
	local worldFx = SplitConfig.GetWorldFx(worldId)
	local instance = EggMesh.BuildForWorld and EggMesh.BuildForWorld(worldId) or EggMesh.Build()
	if not instance then return end
	local currentCamera = Workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local clamped = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 720), 0.55, 1.5)
	local reducedMotion = false
	pcall(function() reducedMotion = UserSettings():GetService("UserGameSettings").ReducedMotion end)
	local random = Random.new()
	local unit = Vector3.new(data.forward.X, 0, data.forward.Z).Unit
	local unit2 = unit:Cross(Vector3.yAxis).Unit

	local ground = data.ground

	local rarity = hatches[1] and hatches[1].Rarity or nil
	local tier = hatches[1] and (hatches[1].Tier or hatches[1].Rarity) or nil
	local rarityInfo2 = rarityInfo(rarity)
	local v2 = if isJackpot then white elseif rarityInfo2 then rarityInfo2.Color else worldFx.Glow

	local hatch = hatches[1]
	local pet = not isJackpot and hatch and type(hatch.Model) == "string" and Pets and Pets:FindFirstChild(hatch.Model)
	local eggColors = pet and CreatureReveal.EggColors(pet)
	if eggColors then v2 = eggColors end

	local v3 = 0
	local v4 = 0
	local v5 = 0
	local angles = {}
	local count = if flag then result.Count else 1
	if flag then
		if result.Id == "Double" then
			v3 = 3.4
			v4 = 1.2
			v5 = math.rad(135)
			angles = { 0, math.pi }
		elseif isTriple then
			v3 = 4.8
			v4 = 2.6
			v5 = 3.455751918948773
			angles = { math.rad(90), 3.665191429188092, math.rad(330) }
		else
			v3 = 11.5
			v4 = 6.5
			v5 = 7.225663103256523
			for i = 1, count do
				angles[i] = math.pi / 2 + (i - 1) / count * math.pi * 2
			end
		end
	end
	local vector = ground + unit * (isJackpot and 12 or flag and 7 or 3.2)
	local v6 = v3 + 3
	vector = Vector3.new(math.clamp(vector.X, v6 + -44, 44 - v6), ground.Y, vector.Z)
	local mergedScale = if flag then v.MergedScale else 1
	local position = vector + Vector3.yAxis * (halfHeight * mergedScale + 0.6)

	local eggShowcase = Instance.new("Folder")
	eggShowcase.Name = "EggShowcase"
	eggShowcase.Parent = effectsFolder()
	local gui = makeGui()
	local done = false
	local v7 = { folder = eggShowcase, ui = gui }
	currentValue = v7

	local eggs = {}
	local v8 = 1 / math.sqrt(count)
	for i = 1, count do
		local v9 = if flag then unit2 * math.cos(angles[i]) * v3 + unit * math.sin(angles[i]) * v4 else Vector3.zero
		local ground2 = vector + v9
		local egg = buildEgg(eggShowcase, instance, worldFx, { light = not flag, scale = 1 })
		egg.ground = ground2
		egg.angle0 = angles[i] or 0
		egg.emergeAt = (if flag then v.Emerge else Showcase.Emerge)
			+ (if flag then (i - 1) * (isJackpot and 0.07 or 0.12) else 0)
		egg.fx = eggFx(eggShowcase, ground2, worldFx, worldId, v8, count == 1)
		eggs[i] = egg
	end

	local egg
	local part
	local pointLight
	local part2
	local beams = {}
	local arcs = {}
	local secretGrade
	local states = {}
	local v9
	local instances = {}
	local lastTime = -math.huge
	local list = {}
	local v10
	local list2 = {}
	local fateShatter
	local lastSum = 0
	local lastSum2 = 0
	local lastTime2 = 0

	local vector_2 = vector + Vector3.yAxis * (halfHeight + 3) - unit * 1.4
	local sum, v11
	local v12 = 0
	local v13 = 0
	if flag then
		v12 = if isJackpot then 27 elseif isTriple then 13.5 else 11
		v13 = if isJackpot then 10 elseif isTriple then 4.4 else 3.4
		v11 = vector + Vector3.yAxis * (halfHeight * 0.9 + (isJackpot and 1 or 0))
		sum = v11 - unit * v12 + Vector3.yAxis * v13
	else
		sum = vector_2 - unit * 6.6 + Vector3.new(0, 0.55, 0) + unit2 * 0.6
		v11 = vector_2
	end

	local showcaseFocus = Instance.new("DepthOfFieldEffect")
	showcaseFocus.Name = "ShowcaseFocus"
	showcaseFocus.NearIntensity = 0
	showcaseFocus.FarIntensity = 0
	showcaseFocus.InFocusRadius = if flag then v12 * 0.6 else 4
	showcaseFocus.FocusDistance = (v11 - sum).Magnitude
	showcaseFocus.Parent = currentCamera

	local function screenPoint(worldPoint: Vector3): Vector2
		local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
		return Vector2.new(viewportPoint.X, viewportPoint.Y)
	end

	local sum2 = 0
	local v14 = 1
	local set = {}
	local function once(text: string, p: number, callback)
		if not set[text] and p <= sum2 then
			set[text] = true
			callback()
		end
	end
	local sound, sound2, sound3, sound4
	local burst = if flag then v.Burst else Showcase.FirstBurst
	local v15 = if flag then v.Claim else Showcase.FirstBurst + Showcase.ClaimDelay

	local isFastReveal = not flag and SplitConfig.IsFastReveal and SplitConfig.IsFastReveal(tier)
	if isFastReveal then v15 = burst + SplitConfig.FastReveal.ClaimDelay end
	local v16 = isTriple or isJackpot or rarityOrder(tier) >= 4

	local guiObject
	local function fastForward()
		if v14 > 1 or done or sum2 >= burst - 0.5 then return end
		v14 = 3.2
		if guiObject then guiObject.Visible = false end
		if data.onSkip then pcall(data.onSkip) end
	end
	if flag then
		local skip = Instance.new("TextButton")
		skip.Name = "Skip"
		skip.AnchorPoint = Vector2.new(1, 1)
		skip.Position = UDim2.new(1, -24, 1, -24)
		skip.Size = UDim2.fromOffset(clamped * 150, clamped * 52)
		skip.BackgroundColor3 = Color3.fromRGB(30, 32, 48)
		skip.BackgroundTransparency = 0.2
		skip.Font = FredokaOne
		skip.Text = "SKIP  >>"
		skip.TextColor3 = white
		skip.TextSize = clamped * 26
		skip.Visible = false
		skip.ZIndex = 45
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 14)
		uiCorner.Parent = skip
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = white
		uiStroke.Transparency = 0.5
		uiStroke.Thickness = 2
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Parent = skip
		skip.Parent = gui.gui

		pcall(function()
			require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SkipButton")).Style(
				skip,
				clamped
			)
		end)
		skip.Activated:Connect(fastForward)
		guiObject = skip
	end

	local result2
	local odds
	local odds2
	local musicHold
	local function cleanup(flag: boolean?)
		RunService:UnbindFromRenderStep("EggShowcaseCamera")
		if odds then
			odds.Destroy()
			odds = nil
		end
		if odds2 then
			odds2.Destroy()
			odds2 = nil
		end
		if showcaseFocus.Parent then showcaseFocus:Destroy() end
		if secretGrade and secretGrade.Parent then secretGrade:Destroy() end
		for _, state in ipairs(states) do
			if state.pet and state.pet.reveal then state.pet.reveal:Destroy(flag) end
			if state.odds then state.odds.Destroy() end
		end
		eggShowcase:Destroy()
		gui.gui:Destroy()
		if result2 then result2.Destroy() end
		if flag then
			CineAudio.StopAll(0.3)
		else
			if sound then CineAudio.FadeOut(sound, 1.2) end
			if sound2 then CineAudio.FadeOut(sound2, 0.4) end
			if sound3 then CineAudio.FadeOut(sound3, 0.6) end
			if sound4 then CineAudio.FadeOut(sound4, 1.6) end
		end

		CineAudio.MusicRelease(musicHold, 2)
		musicHold = nil
	end
	function v7.cancel()
		if done then return end
		done = true
		cleanup(true)
	end

	musicHold = CineAudio.MusicHold(0.5)
	TweenService:Create(gui.black, TweenInfo.new(Showcase.FadeIn, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 0,
	}):Play()
	task.delay(Showcase.FadeIn * 0.6, function()
		if done then return end
		CineAudio.Play("TransitionBoom", { vol = 1, life = 3.4, fadeOut = 1.8 })
		sound = CineAudio.Play("Atmosphere", {
			vol = if v16 then 0.5 else 0.38,
			delay = 0.25,
			fadeIn = 0.9,
			loop = true,
		})
		if isTriple or isJackpot then
			sound4 = CineAudio.Play("Choir", {
				vol = 0.3,
				delay = 0.35,
				fadeIn = 1.2,
				life = 3.6,
				fadeOut = 1.8,
			})
		end
	end)
	task.delay(Showcase.FadeIn + 0.02, function()
		if done then return end
		if data.onCovered then pcall(data.onCovered) end
		task.delay(Showcase.BlackHold, function()
			if done then return end
			TweenService:Create(
				gui.black,
				TweenInfo.new(Showcase.FadeOut, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			):Play()
		end)
	end)

	local function revealPet(hatch, value: number, from: Vector3, stand: Vector3, data, position: UDim2, p: number)
		local pet = spawnPet(eggShowcase, hatch, data)
		local state = { pet = pet, hatch = hatch, born = sum2, from = from, stand = stand }

		local v = data
			and data.hero
			and not data.noTitle
			and not data.noOdds
			and not isJackpot
			and hatch
			and rarityInfo(hatch.Rarity) ~= nil
			and hatch.Rarity ~= SecretConfig.RarityId
		if pet and pet.reveal then
			local rarityInfo3 = rarityInfo(hatch and hatch.Rarity)
			state.show = PetShowcase.New(pet.reveal, {
				from = from, stand = stand, view = unit, color = if rarityInfo3 then rarityInfo3.Color else v2,
				roam = data and data.roam, folder = eggShowcase, band = if v then RewardCard.Band() else nil,
				plate = if hatch and not isJackpot and not v
					then { name = hatch.Name, income = PetConfig.GetDisplayIncomeText(hatch.PetId) }
					else nil,
			})
			state.show:Start()
		end
		table.insert(states, state)
		local hero = data and data.hero
		task.delay(0.35, function()
			if done then return end
			if v then
				local success, result = pcall(RewardCard.New, gui.gui, hatch, { uiScale = clamped })
				if success and result then
					state.card = result
					state.odds = result.odds
					for _, child in ipairs(result.root:GetChildren()) do
						table.insert(instances, child)
					end
					if pet then
						state.aura = petAura(eggShowcase, stand, pet, hatch and hatch.Rarity)
					end
					if pet and pet.reveal then
						state.atmo = RewardCard.Atmosphere({
							folder = eggShowcase,
							model = pet.reveal.model,
							rarity = hatch.Rarity,
							vignette = false,
							dof = false,
							autoStep = true,
						})
						result.atmo = state.atmo
					end
					return
				end
				warn("[EggShowcase] reward card failed, using the old caption:", result)
			end
			if hero and hatch and not data.noTitle then
				table.insert(instances, RarityReveal.Title(gui.gui, hatch.Rarity, {
					position = UDim2.fromScale(0.5, 0.072),
					size = 54,
					scale = clamped,
				}).root)
			end
			local caption2, odds = caption(gui.gui, hatch, clamped, position, p, hero, value, data.noOdds)
			state.odds = odds
			table.insert(instances, caption2)
			if pet then state.aura = petAura(eggShowcase, stand, pet, hatch and hatch.Rarity) end
		end)
		return state
	end

	local function rarityCue(tier: string?, flag: boolean)
		local rarityOrder2 = rarityOrder(tier)
		if tier == SecretConfig.RarityId then
			return
		elseif tier == "Mythic" then
			CineAudio.Play("MythicChoir", { vol = 0.6, life = 6, fadeOut = 2.4 })
		elseif tier == "Legendary" then
			CineAudio.Play("Legendary", { vol = 0.55, life = 4.2, fadeOut = 1.8 })
		elseif rarityOrder2 == 3 then
			CineAudio.Play("RevealFinal", { vol = 1.2, delay = 0.18, startAt = 0.06 })
		elseif flag then
			CineAudio.Play("RevealFinal", { vol = 1.4, delay = 0.2, startAt = 0.06 })
		end
	end

	local function flashScreen(p: number, duration: number, backgroundColor: Color3?)
		if reducedMotion then p *= 0.4 end
		gui.flash.BackgroundColor3 = backgroundColor or white
		gui.flash.BackgroundTransparency = 1 - p
		TweenService:Create(gui.flash, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
	end

	local function spawnRing(cf: CFrame, color: Color3, max: number, dur: number, w: number)
		local ring = SplitFX.NewRing(eggShowcase, color, w)
		table.insert(list2, { ring = ring, cf = cf, t0 = os.clock(), max = max, dur = dur, w = w })
	end

	local function burstEgg(egg, p: number)
		if egg.seam then egg.seam.Transparency = 1 end
		shatter(egg, random, p * 10, p * 16, Vector3.new(0, 7, 0) + unit * 5)
		egg.sparkles:Emit(math.floor(p * 46))
		if egg.inner then
			egg.inner.Brightness = 9
			TweenService:Create(egg.inner, TweenInfo.new(0.9), { Brightness = 0.6 }):Play()
		end
		egg.burstT = sum2
	end

	local function startLinks()
		if isJackpot then
			for i = 1, count do
				arcs[i] = SplitFX.NewArc(eggShowcase, 7, 0.1)
			end
		else
			for i = 1, count do
				local attachment = Instance.new("Attachment")
				attachment.Parent = eggs[i].root
				local egg = eggs[i % count + 1]
				local attachment2 = Instance.new("Attachment")
				attachment2.Parent = egg.root
				if count > 2 or i == 1 then
					local beam = Instance.new("Beam")
					beam.Attachment0 = attachment
					beam.Attachment1 = attachment2
					beam.FaceCamera = true
					beam.LightEmission = 1
					beam.LightInfluence = 0
					beam.Width0 = 0.18
					beam.Width1 = 0.18
					beam.Segments = 12
					beam.CurveSize0 = 1.5
					beam.CurveSize1 = -1.5
					beam.Color = ColorSequence.new(white, v2)
					beam.Transparency = NumberSequence.new(0.2)
					beam.Texture = "rbxasset://textures/particles/sparkles_main.dds"
					beam.TextureSpeed = 2
					beam.TextureLength = 2
					beam.Parent = eggs[i].root
					table.insert(beams, beam)
				end
			end
		end

		part = newPart(eggShowcase, {
			Name = "MergeCore", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Color = white, Transparency = 0.7,
			Size = Vector3.one * (isJackpot and 1 or 0.5), CFrame = CFrame.new(position),
		})
		pointLight = Instance.new("PointLight")
		pointLight.Color = v2
		pointLight.Range = if isJackpot then 30 else 14
		pointLight.Brightness = 0.5
		pointLight.Shadows = false
		pointLight.Parent = part
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		local swirl = Instance.new("ParticleEmitter")
		swirl.Name = "Swirl"
		swirl.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		swirl.Color = ColorSequence.new(white, v2)
		swirl.LightEmission = 1
		swirl.LightInfluence = 0
		swirl.Shape = Enum.ParticleEmitterShape.Sphere
		swirl.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		swirl.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		swirl.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.6, if isJackpot then 0.6 else 0.35),
			NumberSequenceKeypoint.new(1, 0),
		})
		swirl.Lifetime = NumberRange.new(0.5, 0.9)
		swirl.Speed = NumberRange.new(if isJackpot then 9 else 5, if isJackpot then 14 else 8)
		swirl.RotSpeed = NumberRange.new(-200, 200)
		swirl.Rate = if isJackpot then 60 else 25
		swirl.Parent = attachment
		v7.swirl = swirl
		CineAudio.Play("Zap", { vol = 0.35, speed = 1.2, life = 1 })
	end

	local function startPull()
		for _, egg in ipairs(eggs) do
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(0, 1.3, 0)
			attachment.Parent = egg.root
			local attachment2 = Instance.new("Attachment")
			attachment2.Position = Vector3.new(0, -1.3, 0)
			attachment2.Parent = egg.root
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment
			trail.Attachment1 = attachment2
			trail.Lifetime = if isJackpot then 0.45 else 0.3
			trail.LightEmission = 1
			trail.LightInfluence = 0
			trail.Color = ColorSequence.new(white, v2)
			trail.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})
			trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
			trail.FaceCamera = true
			trail.Parent = egg.root
			egg.gather.Rate = v8 * 18
		end
		local difference = v.Merge - v.Pull
		sound2 = CineAudio.Play("EggCharge", {
			vol = if isJackpot then 0.6 else 0.45,
			speed = 0.8,
			fadeIn = 0.3,
			loop = true,
		})
		CineAudio.Ramp(sound2, { PlaybackSpeed = 1.45 }, difference)
		CineAudio.Play("Riser", {
			vol = if isJackpot then 0.7 else 0.5,
			startAt = math.max(0, 4.13 - difference),
			life = difference + 0.05,
			fadeOut = 0.05,
		})
		if isJackpot then
			CineAudio.Play("Choir", { vol = 0.5, fadeIn = difference * 0.8, life = difference + 2.4, fadeOut = 1.6 })
		end
		if isJackpot and sound3 then
			CineAudio.Ramp(sound3, { Volume = 0.85, PlaybackSpeed = 1.25 }, difference)
		end
	end

	local function doMerge()
		for _, egg2 in ipairs(eggs) do
			egg2.fx.close()
			hideEgg(egg2)
		end
		for _, beam in ipairs(beams) do
			beam:Destroy()
		end
		table.clear(beams)
		for _, arc in ipairs(arcs) do
			arc:hide()
		end
		if v7.swirl then v7.swirl.Rate = 0 end
		if sound2 then
			CineAudio.FadeOut(sound2, 0.15)
			sound2 = nil
		end
		if sound3 then
			CineAudio.FadeOut(sound3, 0.4)
			sound3 = nil
		end

		if isJackpot then
			CineAudio.Play("SplitBoom", { vol = 1, life = 3.6, fadeOut = 1.4 })
			CineAudio.Play("TransitionBoom", { vol = 0.9, life = 3.6, fadeOut = 1.8 })
			CineAudio.Play("SplitBlast", { vol = 0.7, speed = 0.8, life = 2.2 })
			CineAudio.Play("Slam", { vol = 0.6, speed = 0.75, delay = 0.05, life = 1.8 })
		elseif isTriple then
			CineAudio.Play("SplitBoom", { vol = 0.8, life = 3, fadeOut = 1.2 })
			CineAudio.Play("Zap", { vol = 0.5, life = 1.2 })
		else
			CineAudio.Play("SplitBlast", { vol = 0.65, speed = 1.05, life = 2 })
			CineAudio.Play("Zap", { vol = 0.4, speed = 1.1, life = 1.2 })
		end
		flashScreen(if isJackpot then 1 elseif isTriple then 0.75 else 0.55, if isJackpot then 0.9 else 0.5)
		screenRing(
			gui.gui,
			screenPoint(position),
			(isJackpot and 2200 or 1400) * clamped,
			if isJackpot then 26 else 16,
			0.6,
			white
		)
		local cframe = CFrame.new(position) * CFrame.Angles(math.rad(90), 0, 0)
		local cframe2 = CFrame.lookAt(position, position - unit)
		spawnRing(cframe, white, if isJackpot then 34 else 12 + 4 * mergedScale, 0.75, if isJackpot then 1.4 else 0.7)
		spawnRing(cframe2, v2:Lerp(white, 0.4), if isJackpot then 22 else 9, 0.6, if isJackpot then 1 else 0.5)
		if isJackpot then
			spawnRing(
				CFrame.new(vector + Vector3.new(0, 0.3, 0)) * CFrame.Angles(math.rad(90), 0, 0),
				white,
				40,
				1,
				1.6
			)
		end

		if part then part.Transparency = 1 end
		part2 = newPart(eggShowcase, {
			Name = "MergeSphere", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Color = white, Transparency = 0.05,
			Size = Vector3.one * (isJackpot and 4 or 2), CFrame = CFrame.new(position),
		})
		TweenService:Create(
			part2,
			TweenInfo.new(if isJackpot then 0.35 else 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{
				Size = Vector3.one * (isJackpot and 17 or halfHeight * mergedScale * 2.2),
			}
		):Play()
		if pointLight then
			pointLight.Brightness = 10
			TweenService:Create(pointLight, TweenInfo.new(1), { Brightness = 2 }):Play()
		end
		v7.mergeShake = sum2
		if not isJackpot then
			egg = buildEgg(eggShowcase, instance, worldFx, {
				name = "MergedEgg",
				light = true,
				glow = v2,
				lightRange = 16,
				scale = mergedScale,
			})
			egg.born = sum2
			egg.fx = eggFx(
				eggShowcase,
				vector,
				{ Glow = v2, Spark = white, Mist = v2:Lerp(white, 0.4) },
				worldId,
				1.3,
				false,
				5.6 * mergedScale
			)
			egg.fx.open(0.45)
			egg.fx.setLevel(0.8)
			egg.inner.Brightness = 3
			egg.sparkles:Emit(30)
			TweenService:Create(part2, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = Vector3.new(0.5, 0.5, 0.5),
				Transparency = 1,
			}):Play()
		end
	end

	local function revealSecretEgg()
		egg = buildEgg(eggShowcase, instance, worldFx, {
			name = "SecretEgg",
			light = true,
			glow = white,
			lightRange = 26,
			scale = mergedScale,
			secret = true,
		})
		egg.born = sum2
		egg.inner.Brightness = 2
		for _, crack in ipairs(egg.cracks) do
			crack.Material = Enum.Material.Neon
			crack.Color = white
			crack.Transparency = 0.65
		end
		if part2 then
			TweenService:Create(part2, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = Vector3.new(0.5, 0.5, 0.5),
				Transparency = 1,
			}):Play()
		end
		flashScreen(0.6, 0.7)
		CineAudio.Play("TransitionBoom", { vol = 0.7, speed = 0.85, life = 4, fadeOut = 2.2 })
		sound3 = CineAudio.Play("EnergyHum", { vol = 0.55, speed = 0.7, fadeIn = 0.6, loop = true })

		if not secretGrade then
			secretGrade = Instance.new("ColorCorrectionEffect")
			secretGrade.Name = "SecretGrade"
			secretGrade.Parent = Lighting
		end
		TweenService:Create(secretGrade, TweenInfo.new(0.8), {
			Saturation = -0.92,
			Contrast = 0.28,
			Brightness = -0.08,
		}):Play()

		local base = newPart(eggShowcase, {
			Name = "SecretBase",
			Transparency = 1,
			Size = Vector3.new(halfHeight * mergedScale * 1.6, 0.2, halfHeight * mergedScale * 1.6),
			CFrame = CFrame.new(vector + Vector3.new(0, 0.4, 0)),
		})
		local attachment = Instance.new("Attachment")
		attachment.Parent = base
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		particleEmitter.Color = ColorSequence.new(black)
		particleEmitter.LightEmission = 0
		particleEmitter.LightInfluence = 0
		particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6) })
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		particleEmitter.Lifetime = NumberRange.new(1.6, 2.6)
		particleEmitter.Speed = NumberRange.new(1, 3)
		particleEmitter.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Rate = 16
		particleEmitter.Parent = attachment
		local particleEmitter2 = Instance.new("ParticleEmitter")
		particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter2.Color = ColorSequence.new(white)
		particleEmitter2.LightEmission = 1
		particleEmitter2.LightInfluence = 0
		particleEmitter2.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter2.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.4),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter2.Lifetime = NumberRange.new(1.4, 2.4)
		particleEmitter2.Speed = NumberRange.new(1, 3.5)
		particleEmitter2.Rate = 20
		particleEmitter2.Parent = attachment
		for i = 1, 14 do
			local part = newPart(eggShowcase, {
				Name = "Orbiter",
				Shape = Enum.PartType.Ball,
				Material = Enum.Material.Neon,
				Color = white,
				Size = Vector3.one * random:NextNumber(0.18, 0.38),
			})
			table.insert(list, {
				part = part, r = halfHeight * mergedScale * random:NextNumber(1.05, 1.5), speed = random:NextNumber(0.8, 1.8)
					* (i % 2 == 0 and 1 or -1),
				phase = random:NextNumber(0, 2 * math.pi), tilt = random:NextNumber(-0.7, 0.7), y = random:NextNumber(-0.6, 0.6),
			})
		end
		local crawl = {}
		for i = 1, 5 do
			crawl[i] = SplitFX.NewArc(eggShowcase, 5, 0.09)
		end
		v10 = { base = base, smoke = particleEmitter, motes = particleEmitter2, crawl = crawl }
		v7.mergeShake = sum2
	end

	local function crackMerged(p: number, len: number)
		if not egg then return end
		egg.lidTarget = EggMesh.LidLift and EggMesh.LidLift[math.min(p, #EggMesh.LidLift)] or 0
		local rounded = math.floor(#egg.cracks * p / len + 0.5)
		for i, crack in ipairs(egg.cracks) do
			if i <= math.max(1, rounded) then
				crack.Transparency = math.max(0, 0.3 - p * 0.12)
				crack.Material = Enum.Material.Neon
				crack.Color = if isJackpot then white else v2:Lerp(white, 0.35)
			end
		end
		if egg.inner then
			TweenService:Create(egg.inner, TweenInfo.new(0.2), {
				Brightness = p * (isJackpot and 2.2 or 1.2) + 1.5,
			}):Play()
		end
		egg.sparkles:Emit(p * 6 + 8)
		egg.gather.Rate = p * 18 + 20
		egg.pulse = sum2
		CineAudio.Play("Crack" .. math.min(p, 3), {
			vol = p * 0.05 + 0.85,
			speed = if isJackpot then 0.8 else 0.95,
			life = 1.4,
		})
		screenRing(
			gui.gui,
			screenPoint(position),
			(p * 180 + 500) * clamped,
			12,
			0.5,
			if isJackpot then white else v2:Lerp(white, 0.5)
		)
		if isJackpot then
			spawnRing(
				CFrame.lookAt(position, position - unit),
				if p % 2 == 0 then black else white,
				halfHeight * mergedScale * 3.5,
				0.6,
				0.5
			)
		end
	end

	local lastTime3 = os.clock()
	local done2 = false

	RunService:BindToRenderStep("EggShowcaseCamera", Enum.RenderPriority.Camera.Value + 2, function()
		if done then return end
		local now = os.clock()
		local elapsed = math.min(now - lastTime3, 0.5)
		local clampedElapsed = math.min(elapsed, 0.05)
		lastTime3 = now
		local speed
		if isFastReveal and sum2 >= Showcase.Emerge and sum2 < burst then
			speed = SplitConfig.FastReveal.Speed
		else
			speed = 1
		end
		sum2 += elapsed * v14 * speed
		if v14 > 1 and sum2 >= burst - 0.25 then v14 = 1 end

		for i, egg2 in ipairs(eggs) do
			once("emerge" .. i, egg2.emergeAt, function()
				dustBurst(eggShowcase, egg2.ground, if count == 1 then 1 elseif isJackpot then 0.3 else 0.6, random)
				egg2.fx.setLevel(0.4)
				egg2.fx.open()
			end)
		end
		if not flag then
			once("fate", Showcase.Emerge + 0.25, function()
				fateShatter = FateShatter.New(eggShowcase, halfHeight * 0.8, {
					count = 6,
					radius = 1.95,
				})
			end)
			if fateShatter and eggs[1] then
				local clamp01_2 = clamp01((sum2 - Showcase.Emerge) / math.max(0.1, burst - Showcase.Emerge))
				fateShatter:Update(clampedElapsed, eggs[1].root.Position, clamp01_2 ^ 1.4)
			end
		end
		once("emergeSfx", if flag then v.Emerge else Showcase.Emerge, function()
			CineAudio.Play("Emerge", { vol = 0.7, life = 1.2 })
			CineAudio.Play("EmergeSand", { vol = 0.45, delay = 0.08, life = 1.8, fadeOut = 0.6 })
			if count >= 3 then
				CineAudio.Play("Emerge", { vol = 0.5, speed = 0.85, delay = 0.16, life = 1 })
			end
		end)
		if flag then
			once("skipBtn", v.RiseEnd, function()
				if guiObject then guiObject.Visible = true end
			end)
			once("skipHide", v.Burst - 0.5, function()
				if guiObject then guiObject.Visible = false end
			end)
			if isJackpot then
				once("hum", v.Hum, function()
					sound3 = CineAudio.Play("EnergyHum", { vol = 0.55, speed = 0.75, fadeIn = 0.6, loop = true })
					for _, egg in ipairs(eggs) do
						egg.gather.Rate = 10
						egg.fx.setLevel(0.8)
					end
					secretGrade = Instance.new("ColorCorrectionEffect")
					secretGrade.Name = "SecretGrade"
					secretGrade.Parent = Lighting
					TweenService:Create(secretGrade, TweenInfo.new(2.5), {
						Saturation = -0.2,
						Brightness = -0.05,
					}):Play()
				end)
			end
			once("link", v.Link, startLinks)
			once("pull", v.Pull, startPull)
			once("merge", v.Merge, doMerge)
			if isJackpot then
				once("reveal", v.Reveal, revealSecretEgg)
				for i, crack in ipairs(v.Cracks) do
					once("crack" .. i, crack, function()
						crackMerged(i, #v.Cracks)
						if i == 1 then
							sound4 = CineAudio.Play("SecretChoir", {
								vol = 0.75,
								fadeIn = 0.8,
								keep = true,
							})
						end
					end)
				end
				once("silence", v.Silence, function()
					if sound3 then CineAudio.Ramp(sound3, { Volume = 0.05 }, 0.25) end
					if sound4 then CineAudio.Ramp(sound4, { Volume = 0.08 }, 0.3) end
					if sound then CineAudio.Ramp(sound, { Volume = 0.03 }, 0.3) end
					CineAudio.Play("Slam", { vol = 0.35, speed = 0.45, life = 1.2 })
				end)
			else
				once("grow", v.Grow, function()
					if egg then
						sound2 = CineAudio.Play("EggCharge", { vol = 0.4, speed = 0.9, fadeIn = 0.3, loop = true })
						CineAudio.Ramp(sound2, { PlaybackSpeed = 1.3 }, v.Burst - v.Grow)
					end
				end)
				for i, v17 in ipairs(v.Charge) do
					once("crack" .. i, v17, function() crackMerged(i, #v.Charge) end)
				end
			end
		else
			for i, v17 in ipairs(Showcase.Charge) do
				once("charge" .. i, v17, function()
					if i == 1 then
						sound2 = CineAudio.Play("EggCharge", { vol = 0.45, speed = 0.85, fadeIn = 0.3, loop = true })
						CineAudio.Ramp(sound2, { PlaybackSpeed = 1.25 }, Showcase.FirstBurst - v17)
					end
					CineAudio.Play("Crack" .. i, { vol = 0.75 + 0.05 * i, life = 1.2 })
					local egg = eggs[1]
					egg.lidTarget = EggMesh.LidLift and EggMesh.LidLift[math.min(i, #EggMesh.LidLift)] or 0
					if egg.seam then
						egg.seam.Transparency = 0.15 - i * 0.05
						egg.seam.Material = Enum.Material.Neon
						egg.seam.Color = worldFx.Glow:Lerp(white, 0.3)
					end
					if egg.inner then
						TweenService:Create(egg.inner, TweenInfo.new(0.2), { Brightness = 0.5 + i * 0.6 }):Play()
					end
					egg.sparkles:Emit(6 + i * 4)
					egg.gather.Rate = 8 + i * 10
					egg.fx.setLevel(0.4 + i * 0.2)
					egg.pulse = sum2
					if fateShatter then
						fateShatter:Pulse()
						if i == #Showcase.Charge then fateShatter:Constellation() end
					end
					screenRing(
						gui.gui,
						screenPoint(egg.root.Position),
						(380 + i * 140) * clamped,
						12,
						0.45,
						worldFx.Glow:Lerp(white, 0.5)
					)
				end)
			end
		end

		once("burst", burst, function()
			if sound2 then
				CineAudio.FadeOut(sound2, 0.2)
				sound2 = nil
			end
			local egg2 = if flag then egg else eggs[1]
			if not egg2 then return end

			local v = if isJackpot then 2.2 elseif flag then 1.5 else 1
			burstEgg(egg2, v)
			if fateShatter then
				fateShatter:Shatter(rarity)
				fateShatter = nil
			end
			local position = egg2.root.Position
			if isJackpot then
				gui.flash.BackgroundColor3 = white
				gui.flash.BackgroundTransparency = 0
				task.delay(0.07, function()
					if not done then gui.black.BackgroundTransparency = 0 end
				end)
				task.delay(0.14, function()
					if not done then gui.black.BackgroundTransparency = 1 end
				end)
				task.delay(0.2, function()
					if done then return end
					TweenService:Create(gui.flash, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						BackgroundTransparency = 1,
					}):Play()
				end)
				CineAudio.Play("SplitBoom", { vol = 1, life = 3.6, fadeOut = 1.6 })
				CineAudio.Play("TransitionBoom", { vol = 0.8, speed = 0.9, life = 4, fadeOut = 2.4 })
				CineAudio.Play("Burst", { vol = 0.9, speed = 0.8, life = 1.6 })
				CineAudio.Play("Hatch", { vol = 0.75, speed = 0.9 })
				if sound4 then CineAudio.Ramp(sound4, { Volume = 0.8 }, 0.4) end
				if sound3 then
					CineAudio.FadeOut(sound3, 0.5)
					sound3 = nil
				end
				if sound then CineAudio.Ramp(sound, { Volume = 0.25 }, 1.5) end
				spawnRing(CFrame.lookAt(position, position - unit), white, 30, 0.9, 1.6)
				spawnRing(CFrame.lookAt(position, position - unit) * CFrame.Angles(0, 0, 0.5), black, 22, 0.8, 1.2)
				spawnRing(
					CFrame.new(vector + Vector3.new(0, 0.3, 0)) * CFrame.Angles(math.rad(90), 0, 0),
					white,
					36,
					1.1,
					1.4
				)

				local prototype = hatches[1] and hatches[1].Prototype
				if secretGrade then
					TweenService:Create(secretGrade, TweenInfo.new(1.2), {
						Saturation = if prototype then -1 elseif isRarityId then -0.3 else 0,
						Contrast = 0.15,
						Brightness = -0.03,
					}):Play()
				end
				if v10 then
					v10.smoke.Rate = 6
					for _, v17 in ipairs(v10.crawl) do
						v17:hide()
					end
				end

				for _, item in ipairs(list) do
					item.r *= 2.2
					TweenService:Create(item.part, TweenInfo.new(0.9), {
						Transparency = 1,
						Size = Vector3.new(0.05, 0.05, 0.05),
					}):Play()
				end
			else
				flashScreen(
					if flag or count == 1 then 0.62 else 0.4,
					0.55,
					if rarityOrder(tier) >= 4 then v2:Lerp(white, 0.55) else white
				)
				screenRing(gui.gui, screenPoint(position), clamped * 1300, 18, 0.55, v2:Lerp(white, 0.4))
				CineAudio.Play("Burst", { vol = 0.95, life = 1.6 })
				CineAudio.Play("Hatch", { vol = 0.75 })
				if flag then
					CineAudio.Play("SplitBlast", { vol = 0.45, speed = 1.15, life = 1.6 })
					spawnRing(CFrame.lookAt(position, position - unit), v2:Lerp(white, 0.3), 14, 0.6, 0.7)
				end
			end
			if egg2.fx then egg2.fx.close() end
			if eggs[1] and eggs[1].fx and not flag then eggs[1].fx.setLevel(0.3) end

			local vector3 = Vector3.new(vector.X, ground.Y + 0.15, vector.Z)
			if #hatches >= 2 then
				local hatch, hatch2 = hatches[1], hatches[2]

				local v17 = (petWidth(hatch) + petWidth(hatch2)) * 0.25 + 1.1 + 0.8
				local options = { roam = 1.1, hero = true, noTitle = true, noOdds = true }
				local state = revealPet(
					hatch,
					1,
					position,
					vector3 - unit2 * v17,
					options,
					UDim2.fromScale(0.3, 0.93),
					0.72
				)
				revealPet(hatch2, 2, position, vector3 + unit2 * v17, options, UDim2.fromScale(0.7, 0.93), 0.72)
				rarityCue(hatch and (hatch.Tier or hatch.Rarity), false)
				local hatch3 = if rarityOrder(hatch2.Rarity) > rarityOrder(hatch.Rarity) then hatch2 else hatch
				local maxValue = 0
				for _, hatch4 in ipairs(hatches) do
					local result = RarityRatingConfig.ForHatch(hatch4)
					if type(result) == "number" then maxValue = math.max(maxValue, result) end
				end
				task.delay(0.35, function()
					if done then return end
					table.insert(instances, RarityReveal.Title(gui.gui, hatch3.Rarity, {
						position = UDim2.fromScale(0.5, 0.072),
						size = 54,
						scale = clamped,
					}).root)
				end)
				if maxValue > 0 and hatch3.Rarity ~= SecretConfig.RarityId then
					task.delay(0.65, function()
						if done then return end
						state.odds = RarityReveal.Odds(gui.gui, maxValue, hatch3.Rarity, {
							position = UDim2.new(0.5, 0, 0.072, clamped * 76),
							size = 46,
							scale = clamped,
							caption = RarityRatingConfig.CaptionFor(hatch3),
						})
					end)
				end

				return
			end

			local hatch = hatches[1]

			local data = if isJackpot then { maxH = 7.4, maxW = 8.4, minH = 4 } else { hero = true }

			local vector3_2 = if flag then vector3 else Vector3.new(vector_2.X, ground.Y + 0.15, vector_2.Z)
			revealPet(hatch, 1, position, vector3_2, data, UDim2.fromScale(0.5, 0.93), 1)
			rarityCue(hatch and (hatch.Tier or hatch.Rarity), not isJackpot)
		end)
		if isRarityId then
			once("title", v.Title, function()
				titleBanner(
					gui.gui,
					SecretConfig.Style.Banner,
					clamped,
					hatches[1] and hatches[1].Prototype and "PROTOTYPE - TEST ONLY - NOT AWARDED" or nil
				)
			end)

			local result = RarityRatingConfig.ForHatch(hatches[1])
			local udim = UDim2.new(0.5, 0, 0.17, (hatches[1] and hatches[1].Prototype and 112 or 84) * clamped)
			once("countStart", v.Merge, function()
				odds = RarityReveal.Odds(gui.gui, result, SecretConfig.RarityId, {
					position = UDim2.new(0.5, 0, 0.17, clamped * 84), size = 60, scale = clamped,
					duration = math.max(0.8, v.Silence - 0.15 - sum2),
					zIndex = 40,
				})
			end)
			once("countLand", burst - 0.45, function()
				if odds and not odds.done then odds.Finish() end
			end)
			once("countOut", burst - 0.2, function()
				if odds then
					local previousOdds = odds
					odds = nil
					task.delay(if previousOdds.done then 0 else 0.12, function()
						previousOdds.FadeOut(0.22)
					end)
				end
			end)
			once("oddsFinal", v.Title + 0.3, function()
				odds2 = RarityReveal.Odds(gui.gui, result, SecretConfig.RarityId, {
					position = udim,
					size = 52,
					scale = clamped,
					static = true,
					caption = RarityRatingConfig.CaptionFor(hatches[1]),
					zIndex = 40,
				})
			end)
		end

		once("settle", burst + 1.2, function()
			if sound then CineAudio.Ramp(sound, { Volume = 0.14 }, 2.5) end
		end)

		local flag2 = false
		for _, state in ipairs(states) do
			if state.pet and state.pet.reveal and not state.pet.reveal:HatchDone() then
				flag2 = true
			end
			if state.odds and not state.odds.done then flag2 = true end
			if state.card and state.card.Busy() then flag2 = true end
			if not state.odds and not state.card and sum2 - state.born < 0.5 then flag2 = true end
		end

		local flag3 = false
		for _, state in ipairs(states) do
			local card = state.card
			if card and type(card.countStartAt) == "number" and os.clock() - card.countStartAt >= 0.2 then
				flag3 = true
			end
		end
		if not done2 and (sum2 >= v15 and not flag2 or flag3) then
			done2 = true
			result2 = ClaimPrompt.Show({ color = if isJackpot then white else nil, minDelay = 0.4 })
		end

		local v17 = if flag then clamp01((sum2 - v.Pull) / (v.Merge - v.Pull)) else 0
		local v18 = v17 ^ 2.4
		for i, egg2 in ipairs(eggs) do
			if not egg2.gone and not egg2.shards then
				local y = egg2.ground.Y + halfHeight + (isJackpot and 0.9 or flag and 0.45 or 0.05)
				local difference = sum2 - egg2.emergeAt
				local v19
				local v20, sum3, sum4 = 0, 0, 0
				local v21

				if difference < 0 then
					v19 = Vector3.new(egg2.ground.X, egg2.ground.Y - halfHeight - 1, egg2.ground.Z)
					v21 = 0.01
				else
					local v22 = difference / 0.65
					local y2 = egg2.ground.Y
						- halfHeight
						- 0.4
						+ (y - (egg2.ground.Y - halfHeight - 0.4)) * easeOutBack(v22)
					v19 = Vector3.new(egg2.ground.X, y2, egg2.ground.Z)
					v20 = math.rad(-160) * (1 - easeOutCubic(difference / 0.85)) + math.rad(18)
					v21 = 0.82 + 0.18 * easeOutBack(v22)
					if not flag and sum2 > Showcase.Emerge + 0.75 then
						local ratio = (sum2 - Showcase.Emerge - 0.75) / (Showcase.RiseEnd - Showcase.Emerge - 0.55)
						local alpha = easeInOutCubic(ratio)
						v19 = Vector3.new(egg2.ground.X, y, egg2.ground.Z):Lerp(vector_2, alpha)
							+ Vector3.yAxis * math.sin(math.pi * alpha) * 0.6
						v20 += 2 * math.pi * alpha
					end

					v19 += Vector3.yAxis * math.sin((sum2 + i) * 2.2) * 0.06 * clamp01(difference - 0.8)
				end
				if egg2.pulse then
					local difference2 = sum2 - egg2.pulse
					if difference2 < 0.6 then
						sum3 += math.exp(-7 * difference2) * math.rad(9) * math.sin(28 * difference2)
						v21 *= math.exp(-10 * difference2) * 0.08 * math.cos(26 * difference2) + 1
					end
				end
				if flag then
					if sum2 >= v.Link then
						local clamp01_2 = clamp01((sum2 - v.Link) / math.max(0.3, v.Merge - v.Link))
						local product = math.rad(0.8 + 4.5 * clamp01_2 * clamp01_2) * (reducedMotion and 0.4 or 1)
						sum3 += math.sin(sum2 * 70 + i * 1.7) * product
						sum4 += math.cos(sum2 * 61 + i) * product * 0.6
					end
					if v17 > 0 then
						local angle = egg2.angle0 + v5 * v17 ^ 1.8
						local remaining = 1 - v18
						local y2 = y + (position.Y - y) * smooth(v17)
						v19 = Vector3.new(vector.X, y2, vector.Z)
							+ unit2 * math.cos(angle) * v3 * remaining
							+ unit * math.sin(angle) * v4 * remaining
						v21 *= 1 - 0.3 * v18
						v20 += v5 * 1.5 * v17
					end
				else
					local clamp01_2 = clamp01(
						(sum2 - Showcase.Charge[1]) / math.max(0.3, Showcase.FirstBurst - Showcase.Charge[1])
					)
					if sum2 >= Showcase.Charge[1] then
						local product = math.rad(0.6 + 3.2 * clamp01_2) * (reducedMotion and 0.4 or 1)
						sum3 += math.sin(sum2 * 70 + i) * product
						sum4 += math.cos(sum2 * 61 + i) * product * 0.6
						v21 *= 1 + 0.06 * clamp01_2
					end
				end
				local product = (sum - v19) * Vector3.new(1, 0, 1)
				local v22 = if product.Magnitude > 0.1 then product.Unit else -unit
				placeEgg(egg2, v19, v22, v20, v21, sum3, sum4)
			elseif egg2.shards then
				stepShards(egg2, clampedElapsed * v14, sum2 - (egg2.burstT or sum2))
			end
		end

		if isJackpot and #arcs > 0 and not set.merge and now - lastTime2 > 0.05 then
			lastTime2 = now
			for i, arc in ipairs(arcs) do
				local egg2 = eggs[i]
				if egg2 and not egg2.gone and random:NextNumber() < 0.55 + 0.4 * v17 then
					arc:set(
						egg2.root.Position,
						position,
						random,
						0.18,
						if random:NextNumber() < 0.7 then white else Color3.fromRGB(205, 230, 255),
						0.05
					)
				else
					arc:hide()
				end
			end
		end
		for _, beam in ipairs(beams) do
			beam.Transparency = NumberSequence.new(math.abs(math.sin(sum2 * 17 + beam.Width0)) * 0.35 + 0.1)
			beam.Width0 = 0.14 + 0.18 * v17
			beam.Width1 = beam.Width0
		end
		if part and not set.merge then
			local clamp01_2 = clamp01((sum2 - v.Link) / (v.Merge - v.Link))
			local product = (if isJackpot then 1 + 5 * clamp01_2 * clamp01_2 else 0.5 + 2 * clamp01_2 * clamp01_2)
				* (math.sin(sum2 * 30) * 0.08 + 1)
			part.Size = Vector3.one * product
			part.Transparency = 0.65 - 0.45 * clamp01_2
			if pointLight then pointLight.Brightness = 0.5 + 4 * clamp01_2 end
		end

		if egg and not egg.gone and not egg.shards then
			local difference = sum2 - (egg.born or sum2)
			local v19
			if isJackpot then
				v19 = mergedScale * (0.92 + 0.08 * easeOutBack(difference / 0.6))
			else
				v19 = mergedScale * (0.3 + 0.7 * easeOutBack(difference / math.max(0.2, v.Grow - v.Merge)))
			end
			local sum3, sum4 = 0, 0
			if egg.pulse then
				local difference2 = sum2 - egg.pulse
				if difference2 < 0.6 then
					sum3 += math.exp(-7 * difference2) * math.rad(7) * math.sin(28 * difference2)
					v19 *= math.exp(-10 * difference2) * 0.06 * math.cos(26 * difference2) + 1
				end
			end
			local v20 = if isJackpot then v.Cracks[1] else v.Charge[1]
			if v20 <= sum2 then
				local result = clamp01((sum2 - v20) / math.max(0.3, burst - v20))
				if isJackpot and sum2 >= v.Silence then result = 1.4 end
				local product = math.rad(0.6 + 3 * result) * (reducedMotion and 0.4 or 1)
				sum3 += math.sin(sum2 * 66) * product
				sum4 += math.cos(sum2 * 57) * product * 0.6
			end
			local position2 = position + Vector3.yAxis * math.sin(sum2 * 1.8) * 0.12
			local product = (sum - position2) * Vector3.new(1, 0, 1)
			local v21 = if product.Magnitude > 0.1 then product.Unit else -unit
			placeEgg(egg, position2, v21, math.rad(18) + difference * (isJackpot and 0.25 or 0.4), v19, sum3, sum4)
		elseif egg and egg.shards then
			stepShards(egg, clampedElapsed * v14, sum2 - (egg.burstT or sum2))
		end

		if isJackpot and egg and set.reveal then
			local v19, v20 = halfHeight * mergedScale * 0.75, halfHeight * mergedScale * 0.95
			for _, item in ipairs(list) do
				local angle = item.phase + sum2 * item.speed
				local position2 = position
					+ (unit2 * math.cos(angle) + unit * math.sin(angle)) * item.r
					+ Vector3.yAxis * (item.y * v20 + math.sin(angle) * item.tilt * item.r * 0.4)
				item.part.CFrame = CFrame.new(position2)
			end
			if v10 and not egg.shards and not egg.gone then
				if now - lastTime2 > 0.07 then
					lastTime2 = now
					for _, v21 in ipairs(v10.crawl) do
						if random:NextNumber() < 0.6 then
							local function surf()
								local vector3 = Vector3.new(
									random:NextNumber(-1, 1),
									random:NextNumber(-1, 1),
									random:NextNumber(-1, 1)
								)
								local unit = if vector3.Magnitude > 0.01 then vector3.Unit else Vector3.yAxis
								return position + Vector3.new(unit.X * v19, unit.Y * v20, unit.Z * v19) * 1.03
							end
							local surf2 = surf()
							v21:set(surf2, surf2:Lerp(surf(), 0.45), random, 0.25, white, 0)
						else
							v21:hide()
						end
					end
				end
				if sum2 - lastSum > 0.6 then
					lastSum = sum2
					spawnRing(
						CFrame.lookAt(position, position - unit),
						if math.floor(sum2 / 0.6) % 2 == 0 then white else black,
						halfHeight * mergedScale * 3,
						0.9,
						0.35
					)
				end
				if sum2 - lastSum2 > 1.15 then
					lastSum2 = sum2
					if egg.inner then
						egg.inner.Brightness = 14
						TweenService:Create(egg.inner, TweenInfo.new(0.5), { Brightness = 3 }):Play()
					end
					flashScreen(0.14, 0.25)
				end
			end
		end

		for i = #list2, 1, -1 do
			local item = list2[i]
			local progress = (now - item.t0) / item.dur
			if progress >= 1 then
				item.ring.anchor:Destroy()
				table.remove(list2, i)
			else
				item.ring:set(
					item.cf,
					0.4 + item.max * easeOutCubic(progress),
					progress * progress,
					item.w * (1 - 0.6 * progress)
				)
			end
		end
		if part2 and isJackpot and set.merge and not set.reveal then
			part2.Size = Vector3.one * (math.sin(sum2 * 9) * 0.8 + 17)
			part2.Transparency = math.abs(math.sin(sum2 * 13)) * 0.1 + 0.05
		end

		local v19 = 0
		local elapsed2 = now - lastTime
		if elapsed2 >= 0 and elapsed2 < 0.4 then v19 = math.sin(math.pi * elapsed2 / 0.4) * 0.12 end
		local maxH, maxValue = 0, 0
		for _, state in ipairs(states) do
			if state.pet then
				if state.show then
					state.show:Step(clampedElapsed)
				else
					posePet(
						state.pet,
						sum2 - state.born,
						state.from,
						state.stand,
						sum,
						unit,
						if flag then 1.6 else 1,
						v19
					)
				end
				if state.pet.reveal then state.pet.reveal:Step() end
				maxH = math.max(maxH, state.pet.h)
				maxValue = math.max(
					maxValue,
					(state.stand - Vector3.new(vector.X, state.stand.Y, vector.Z)).Magnitude
						+ state.pet.w * 0.5
						+ (if state.show then state.show.roamR else 0)
				)
			end
		end

		local position2, target = sum, v11
		if flag then
			local ratio = (sum2 - v.Link) / math.max(0.5, v.Merge - v.Link)
			local smoothed = smooth(ratio)
			local product = v12 * (1 - (isJackpot and 0.3 or 0.16) * smoothed)
			target = v11:Lerp(position, smooth((sum2 - v.Pull) / (v.Merge - v.Pull)) * 0.6)
			position2 = target
				- unit * product
				+ Vector3.yAxis * v13 * (1 - 0.25 * smoothed)
				+ unit2 * math.sin(sum2 * 0.35) * (isJackpot and 1.2 or 0.5)
			if set.merge then
				local v20 = (sum2 - v.Merge - 0.05) / 0.7
				local alpha = smooth(v20)
				local product2 = halfHeight * mergedScale

				local v21
				if isJackpot then
					v21 = smooth((sum2 - v.Cracks[1]) / (v.Burst - v.Cracks[1])) * 0.28
				else
					v21 = smooth((sum2 - v.Grow) / (v.Burst - v.Grow)) * 0.15
				end
				local product3 = (product2 * 2.6 + 4) * (1 - v21)
				local sum3 = position
					- unit * product3
					+ Vector3.yAxis * (product2 * 0.3)
					+ unit2 * (math.sin(sum2 * 0.4) * 0.6 + 1)
				position2 = position2:Lerp(sum3, alpha)
				target = target:Lerp(position, alpha)
			end
		else
			local v20 = (sum2 - Showcase.RiseEnd) / 1.6
			local v21 = smooth(v20) * 0.9
			position2 += (target - position2).Unit * v21
			local ratio = (sum2 - Showcase.Emerge - 0.4) / (Showcase.RiseEnd - Showcase.Emerge)
			local alpha = easeInOutCubic(ratio)
			local sum3 = eggs[1].ground - unit * 9 + Vector3.new(0, 3.2, 0) + unit2 * 1.6
			local sum4 = eggs[1].ground + Vector3.yAxis * halfHeight
			position2 = sum3:Lerp(position2, alpha)
			target = sum4:Lerp(target, alpha)
		end

		local reveal = not isJackpot
			and #states == 1
			and states[1].pet
			and states[1].pet.reveal
			and states[1].pet.reveal.model.Parent
			and states[1].pet.reveal
		if reveal and states[1].show then
			local v20 = (sum2 - burst - 0.05) / 0.6
			local alpha = smooth(v20)
			local camera, v21 = states[1].show:Camera(currentCamera, clampedElapsed)
			position2 = position2:Lerp(camera, alpha)
			target = target:Lerp(v21, alpha)
		elseif maxH > 0 then
			local v20 = (sum2 - burst - 0.05) / 0.75
			local alpha = smooth(v20)
			local vector3 = Vector3.new(vector.X, ground.Y + 0.15, vector.Z)
			if not flag then vector3 = Vector3.new(vector_2.X, ground.Y + 0.15, vector_2.Z) end
			if isJackpot then
				local look = vector3 + Vector3.yAxis * (maxH * 0.36)
				local pos = look
					- unit * (maxH * 1.12 + 2.9 + maxValue * 0.85)
					+ Vector3.yAxis * (maxH * 0.16 + 0.6)
					+ unit2 * (math.sin(sum2 * 0.3) * 0.35 + 0.8)
				v9 = { pos = pos, look = look }
			end
			local minValue, maxValue2, maxValue3, maxHalfW = math.huge, -math.huge, 0, 0
			for _, state in ipairs(states) do
				if state.pet then
					local sum3 = state.pet.w * 0.5 + (if state.show then state.show.roamR else 0)
					local dot = (state.stand - vector3):Dot(unit2)
					minValue = math.min(minValue, dot - sum3)
					maxValue2 = math.max(maxValue2, dot + sum3)
					maxValue3 = math.max(maxValue3, state.pet.h + 1.4)
					maxHalfW = math.max(maxHalfW, state.pet.w * 0.5)
				end
			end
			local viewportSize = currentCamera.ViewportSize
			local fieldOfView = math.rad(currentCamera.FieldOfView)
			local v21 = math.atan(math.tan(fieldOfView / 2) * (viewportSize.X / math.max(viewportSize.Y, 1))) * 2

			local sum3 = math.max(
				maxValue3 / 0.5 * 1.08 * 0.5 / math.tan(fieldOfView / 2),
				(maxValue2 - minValue) * 1.15 * 0.5 / math.tan(v21 / 2)
			)
				+ maxHalfW
			local product = sum3 * 2 * math.tan(fieldOfView / 2)
			local look = vector3
				+ unit2 * ((minValue + maxValue2) / 2)
				+ Vector3.yAxis * (maxValue3 * 0.5 + product * 0)
			local pos = look - unit * sum3 + Vector3.yAxis * (sum3 * 0.22) + unit2 * (sum3 * 0.06)
			if not isJackpot then
				if v9 then
					local alpha2 = 1 - math.exp(-clampedElapsed * 3)
					v9.pos = v9.pos:Lerp(pos, alpha2)
					v9.look = v9.look:Lerp(look, alpha2)
				else
					v9 = { pos = pos, look = look }
				end
			end

			position2 = position2:Lerp(v9.pos, alpha)
			target = target:Lerp(v9.look, alpha)
		end
		local max = 0
		local difference = sum2 - burst
		if difference >= 0 and difference < 0.35 then
			max = (isJackpot and 0.45 or flag and 0.25 or 0.2) * (1 - difference / 0.35)
		end
		if v7.mergeShake then
			local difference2 = sum2 - v7.mergeShake
			if difference2 >= 0 and difference2 < 0.5 then
				max = math.max(max, (isJackpot and 0.6 or 0.25) * (1 - difference2 / 0.5))
			end
		end
		if isJackpot and flag and sum2 >= v.Link and not set.merge then
			max = math.max(max, 0.03 + 0.08 * v17)
		end
		if reveal then max = math.max(max, reveal.shake or 0) end
		if reducedMotion then max *= 0.3 end
		local cframe = CFrame.lookAt(position2, target)
		if max > 0 then
			cframe *= CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
		end
		if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end
		currentCamera.CFrame = cframe
		currentCamera.FieldOfView = data.baseFov or 70
		local v20 = (sum2 - Showcase.Emerge) / 0.8
		local smoothed = smooth(v20)
		showcaseFocus.FocusDistance = (target - cframe.Position).Magnitude
		if reveal then
			showcaseFocus.InFocusRadius = math.max(4, (reveal.unitSize * reveal.model:GetScale()).Magnitude * 0.6)
		end
		showcaseFocus.FarIntensity = 0.35 * smoothed
		for _, guiObject2 in ipairs(gui.vignette) do
			guiObject2.BackgroundTransparency = 1 - (isJackpot and 0.95 or 0.85) * smoothed
		end
	end)

	while not done and not done2 do
		task.wait()
	end
	if done then return end
	local result3 = result2.Wait()
	if done then return end

	lastTime = os.clock()
	CineAudio.Play("Claim", { vol = 1.3 })
	for _, state in ipairs(states) do
		if state.pet and state.pet.reveal then state.pet.reveal:EndHatchFx() end
	end
	for _, state in ipairs(states) do
		if state.pet then
			local position2 = state.stand + Vector3.yAxis * state.pet.h * 0.5
			screenRing(gui.gui, screenPoint(position2), clamped * 520, 10, 0.45, white)
			local part3 = newPart(eggShowcase, {
				Name = "ClaimBurst",
				Transparency = 1,
				Size = Vector3.new(0.2, 0.2, 0.2),
				CFrame = CFrame.new(position2),
			})
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			particleEmitter.Color = ColorSequence.new(
				white,
				rarityInfo(state.hatch and state.hatch.Rarity) and rarityInfo(state.hatch.Rarity).Color or white
			)
			particleEmitter.LightEmission = 1
			particleEmitter.LightInfluence = 0
			particleEmitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(1, 0),
			})
			particleEmitter.Lifetime = NumberRange.new(0.4, 0.7)
			particleEmitter.Speed = NumberRange.new(8, 14)
			particleEmitter.SpreadAngle = Vector2.new(180, 180)
			particleEmitter.Drag = 4
			particleEmitter.Rate = 0
			particleEmitter.Parent = part3
			particleEmitter:Emit(30)
		end
	end
	for _, instance2 in ipairs(instances) do
		local uiScale = instance2:FindFirstChildOfClass("UIScale")
		if uiScale then
			TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0,
			}):Play()
		end
	end
	task.wait(0.3)
	if done then return end

	if data.onCover then task.spawn(data.onCover) end
	task.wait((data.coverLead or Showcase.CoverLead) + 0.05)
	if done then return end

	cleanup(false)
	if currentValue == v7 then currentValue = nil end
	return result3
end

function EggShowcase.Cancel()
	if currentValue and currentValue.cancel then currentValue.cancel() end
	currentValue = nil
end

function EggShowcase.IsPlaying(): boolean
	return currentValue ~= nil
end

return EggShowcase