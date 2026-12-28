local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local HatchConfig = require(Shared:WaitForChild("HatchConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local EggMesh = require(script.Parent:WaitForChild("EggMesh"))
local ClaimPrompt = require(script.Parent:WaitForChild("ClaimPrompt"))
local CreatureReveal = require(script.Parent:WaitForChild("CreatureReveal"))
local PetShowcase = require(script.Parent:WaitForChild("PetShowcase"))
local HeroPedestal = require(script.Parent:WaitForChild("HeroPedestal"))
local RarityReveal = require(script.Parent:WaitForChild("RarityReveal"))
local RarityRatingConfig = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RarityRatingConfig")
)
local FateShatter = require(script.Parent:WaitForChild("FateShatter"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Sounds = Assets:WaitForChild("Sounds")

local HatchCinematic = {}

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(16, 12, 26)

local font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local font2 = Font.new("rbxasset://fonts/families/FredokaOne.json")

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function easeOutCubic(clamped: number)
	clamped = clamp01(clamped)
	return 1 - (1 - clamped) ^ 3
end
local function easeInCubic(p: number)
	p = clamp01(p)

	return p * p * p
end
local function easeInOutCubic(p: number)
	p = clamp01(p)

	return if p < 0.5 then p * 4 * p * p else 1 - (p * -2 + 2) ^ 3 / 2
end
local function easeOutBack(clamped: number)
	clamped = clamp01(clamped)

	return (clamped - 1) ^ 3 * 2.70158 + 1 + (clamped - 1) ^ 2 * 1.70158
end

local NumberFormat = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NumberFormat"))
local function commas(p: number)
	return NumberFormat.Commas(p)
end

local function tween(instance, duration: number, goal, p, p2)
	local tween2 = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)
	tween2:Play()
	return tween2
end

local soundClones = {}
local function sfx(childName: string, p)
	local sound = Sounds:FindFirstChild(childName)
	if not sound then return nil end
	local soundClone = sound:Clone()
	if p then
		if p.vol then soundClone.Volume = sound.Volume * p.vol end
		if p.speed then soundClone.PlaybackSpeed = p.speed end
	end
	soundClone.Parent = SoundService
	soundClone:Play()
	table.insert(soundClones, soundClone)
	if not soundClone.Looped then
		Debris:AddItem(soundClone, soundClone.TimeLength / math.max(soundClone.PlaybackSpeed, 0.05) + 1)
	end
	return soundClone
end

function HatchCinematic.Preload()
	task.spawn(function()
		EggMesh.Build()
		local children = {}
		for _, child in ipairs(Sounds:GetChildren()) do
			if child.Name:sub(1, 4) == "Cine" or child.Name:sub(1, 3) == "Egg" then
				table.insert(children, child)
			end
		end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(children) end)
	end)
end

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
end
local function frame(parent, guiObject)
	guiObject.BorderSizePixel = 0
	return new("Frame", guiObject, parent)
end

local function corner(parent, value: number?)
	new("UICorner", { CornerRadius = UDim.new(value or 0.5, 0) }, parent)
end
local function shadowText(parent, fontFace, textSize: number, textColor: Color3, thickness: number)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = fontFace,
		TextSize = textSize,
		TextColor3 = black,
		TextTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(4, 5),
		Text = "",
	}, parent)
	local textLabel2 = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = fontFace,
		TextSize = textSize,
		TextColor3 = textColor,
		Size = UDim2.fromScale(1, 1),
		Text = "",
	}, parent)
	new("UIStroke", { Thickness = thickness, Color = color, Transparency = 0.15 }, textLabel2)
	return textLabel2, textLabel
end

local coreGuiTypes = {
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Health,
}
local function hideGameplayUI(screenGui)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local byScreenGui = {}
	if playerGui then
		for _, screenGui2 in ipairs(playerGui:GetChildren()) do
			if screenGui2:IsA("ScreenGui") and screenGui2 ~= screenGui then
				byScreenGui[screenGui2] = screenGui2.Enabled
				screenGui2.Enabled = false
			end
		end
	end
	local byCoreGuiType = {}
	for _, coreGuiType in ipairs(coreGuiTypes) do
		local success, result = pcall(function() return StarterGui:GetCoreGuiEnabled(coreGuiType) end)
		if success then
			byCoreGuiType[coreGuiType] = result
			pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, false) end)
		end
	end
	return function()
		for k, enabled in pairs(byScreenGui) do
			if k.Parent then k.Enabled = enabled end
		end
		for coreGuiType, enabled in pairs(byCoreGuiType) do
			pcall(function() StarterGui:SetCoreGuiEnabled(coreGuiType, enabled) end)
		end
	end
end

local functions

function HatchCinematic.IsPlaying(): boolean
	return functions ~= nil
end

function HatchCinematic.Cancel()
	if functions then functions.cancel() end
end

function HatchCinematic.Play(data, data2)
	if functions then return end
	local treatment = HatchConfig.GetTreatment(data.Tier or data.Rarity)
	if data.Tier and data.Tier ~= data.Rarity then
		local rarity = PetConfig.GetRarity(data.Rarity)
		local white2 = Color3.new(1, 1, 1)
		treatment = table.clone(treatment)
		treatment.Title = string.upper(data.Rarity)
		if rarity then
			local rarityColor = rarity.Color
			local dark = rarity.Dark or rarity.Color:Lerp(Color3.new(), 0.6)
			treatment.Primary = rarityColor
			treatment.Dark = dark
			treatment.Secondary, treatment.Tint = rarity.Color:Lerp(white2, 0.55), rarity.Color:Lerp(white2, 0.7)
		end
	end
	local rarity = PetConfig.GetRarity(data.Rarity)

	local pet = Assets:FindFirstChild("Pets")
		and type(data.Model) == "string"
		and Assets.Pets:FindFirstChild(data.Model)
		or nil
	local color2 = treatment.Primary
	local color3 = treatment.Secondary

	local eggColors, v = CreatureReveal.EggColors(pet)
	if eggColors then
		color2 = eggColors
		color3 = v or eggColors
	end

	local localPlayer = Players.LocalPlayer
	local currentCamera = Workspace.CurrentCamera
	local random = Random.new()
	local viewportSize = currentCamera.ViewportSize
	local scale = math.clamp(viewportSize.Y / 720, 0.55, 1.8)
	local magnitude = viewportSize.Magnitude

	local impactAt = treatment.ImpactAt
	local difference = impactAt - (treatment.FakeOut and 0.35 or 0.45)
	local v2 = impactAt + 0.27
	local cracks = treatment.Cracks
	local v3 = cracks[#cracks] + 0.18
	local treatmentBurst, reveal = treatment.Burst, treatment.Reveal
	local outro = treatment.Outro
	local duration = treatment.Duration
	if data2.holdForClaim then
		outro = math.huge
		duration = math.huge
	end
	local result

	local rarities = {}
	for _, rarity2 in ipairs(PetConfig.RARITIES) do
		if rarity2.Order <= rarity.Order then table.insert(rarities, rarity2) end
	end

	local list = {}
	local v4 = if treatment.FakeOut then difference - 0.75 else difference
	local count = if treatment.FakeOut then #rarities - 1 else #rarities
	for i = 1, count do
		list[i] = 1.05 + (v4 - 1.05) * ((i - 1) / math.max(1, count - 1)) ^ 0.85
	end
	if treatment.FakeOut then list[#rarities] = difference end

	local ground = data2.ground
	local vector3 = Vector3.new(data2.forward.X, 0, data2.forward.Z)
	local unit = if vector3.Magnitude > 0.01 then vector3.Unit else Vector3.new(0, 0, -1)
	local vector = ground + Vector3.new(0, 650, 0)
	local folder = new("Folder", { Name = "RareHatchStage" }, Workspace)
	if not EggMesh.BuildForWorld then
		warn("[HatchCinematic] EggMesh.BuildForWorld is missing (EggMesh was reverted?) - world eggs disabled")
	end
	local instance = EggMesh.BuildForWorld and EggMesh.BuildForWorld(data2.worldId or data.WorldId) or EggMesh.Build()
	local clone = instance and instance:Clone() or nil
	local partSet = {}
	local y = 0
	local v5 = 0
	local parts = {}
	local offsets = {}
	local sizes = {}
	local parts2 = {}
	local instance2

	if clone then
		for _, part in ipairs(clone:GetChildren()) do
			if part:IsA("BasePart") and part.Name ~= "Root" then
				table.insert(parts, part)
				offsets[part] = part:GetAttribute("Offset")
				sizes[part] = part.Size
				part.CastShadow = false
				if part:GetAttribute("Section") == "Upper" then partSet[part] = true end
				local match = tonumber(part.Name:match("^Crack(%d)$"))
				if match then
					parts2[match] = part
					part.Transparency = 1
				end
			end
		end
		instance2 = clone:FindFirstChild("Root")
		clone.Parent = folder
	else
		instance2 = new("Part", {
			Name = "Root",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Size = Vector3.new(3.6, 5, 3.6),
			Shape = Enum.PartType.Ball,
			Color = EggMesh.Cream,
			Material = Enum.Material.SmoothPlastic,
		}, folder)
	end

	local pointLight = new(
		"PointLight",
		{ Color = color2:Lerp(white, 0.6), Range = 60, Brightness = 0, Shadows = false },
		instance2
	)
	local part = new("Part", {
		Name = "Halo",
		Shape = Enum.PartType.Ball,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Material = Enum.Material.Neon,
		Color = color2,
		Transparency = 1,
		Size = Vector3.new(31.920002, 31.920002, 31.920002),
	}, folder)
	local part2 = new("Part", {
		Name = "GatherShell",
		Shape = Enum.PartType.Ball,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(66.5, 66.5, 66.5),
		CFrame = CFrame.new(vector),
	}, folder)
	local particleEmitter = new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Speed = NumberRange.new(38, 60), Lifetime = NumberRange.new(0.75, 1), Rate = 0, LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.7, 2.2),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Color = ColorSequence.new(color3, color2), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.1),
			NumberSequenceKeypoint.new(1, 0.3),
		}),
	}, part2)
	local particleEmitter2 = new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Speed = NumberRange.new(1, 4), Lifetime = NumberRange.new(1.4, 2.2), Rate = 0, LightEmission = 0.8, LightInfluence = 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 8), NumberSequenceKeypoint.new(1, 22) }), RotSpeed = NumberRange.new(-30, 30),
		Rotation = NumberRange.new(0, 360),
		Color = ColorSequence.new(color2), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, part)
	local motes = {
		Name = "Motes",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(160, 120, 160),
		CFrame = CFrame.new(vector - Vector3.new(0, 40, 0)),
	}
	local part3 = new("Part", motes, folder)
	new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Speed = NumberRange.new(1, 3), Lifetime = NumberRange.new(2.5, 4),
		Rate = 14, LightEmission = 1, LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.9),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Color = ColorSequence.new(white, color3),
		Acceleration = Vector3.new(0, 1.5, 0),
	}, part3)
	local attachment = new("Attachment", {}, instance2)
	local particleEmitter3 = new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0,
		Speed = NumberRange.new(40, 95), SpreadAngle = Vector2.new(180, 180), Drag = 2.5, Lifetime = NumberRange.new(0.8, 1.5), LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3.2), NumberSequenceKeypoint.new(1, 0) }),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, white),
			ColorSequenceKeypoint.new(0.3, color3),
			ColorSequenceKeypoint.new(1, color2),
		}),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200),
	}, attachment)
	local list2 = {}
	for _ = 1, 10 do
		local angle = random:NextNumber(0, 2 * math.pi)
		local unit2 = Vector3.new(math.cos(angle), random:NextNumber(-0.6, 0.9), math.sin(angle)).Unit
		local part4 = new("Part", {
			Name = "CrackBeam",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Material = Enum.Material.Neon,
			Color = color3,
			Transparency = 1,
			Size = Vector3.new(0.8, 0.8, 1),
		}, folder)
		table.insert(list2, { part = part4, dir = unit2, len = 0 })
	end

	local colorCorrectionEffect = new(
		"ColorCorrectionEffect",
		{ Name = "RareHatchGrade", TintColor = white },
		currentCamera
	)
	local bloomEffect = new(
		"BloomEffect",
		{ Name = "RareHatchBloom", Intensity = 0.55, Size = 28, Threshold = 0.96 },
		currentCamera
	)
	local blurEffect = new("BlurEffect", { Name = "RareHatchBlur", Size = 0 }, currentCamera)

	local model
	local cframe
	local scale2 = 1
	local y2 = 1
	local v6 = -1
	local currentPart

	local creatureReveal
	local scale3 = 1
	local v7 = 1
	local vector_2
	local yaw = 0
	local view = Vector3.new(0, 0, -1)
	local result2
	local v8 = 4
	local clamped = 4
	local state = { pos = Vector3.zero, yaw = 0, target = 1, walkIn = 0 }
	local state2
	local petShowcase
	local odds
	local odds2
	local result3 = RarityRatingConfig.ForHatch(data)
	local fateShatter

	local pets = Assets:FindFirstChild("Pets")
	local petsModel = pets and type(data.Model) == "string" and pets:FindFirstChild(data.Model)
	if petsModel and petsModel:IsA("Model") then
		local modelClone = petsModel:Clone()
		for _, descendant in ipairs(modelClone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
			end
			if descendant:IsA("Script") or descendant:IsA("LocalScript") then
				descendant:Destroy()
			end
		end

		pcall(function()
			local VisualMutation = require(
				game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("VisualMutation")
			)
			local visual = VisualMutation.VisualOf(data)
			if visual ~= "Normal" then
				task.spawn(function()
					if VisualMutation.Apply(modelClone, data.PetId, visual) and modelClone.Parent then
						VisualMutation.SetHero(modelClone, data.PetId, true)
					end
				end)
			end
		end)
		if CreatureReveal.Supports(modelClone) then
			scale3 = modelClone:GetScale()
			creatureReveal = CreatureReveal.New(modelClone, { folder = folder, scale = scale3 })
			v7 = creatureReveal.unitSize.Y * scale3

			local footprintRadius = petsModel:GetAttribute("FootprintRadius")
			local _, size = modelClone:GetBoundingBox()
			if type(footprintRadius) == "number" and footprintRadius > 0 then
				v8 = footprintRadius
			else
				v8 = (0.65 * math.max(size.X, size.Z) + math.min(size.X, size.Z) * 0.35) * 0.5
			end
			clamped = math.clamp(v8 * 0.9, 4, 14)
		else
			local _, size = modelClone:GetBoundingBox()
			local max = math.max(size.X, size.Y, size.Z * 0.8)
			if max > 0 then
				pcall(function() modelClone:ScaleTo(modelClone:GetScale() * (1 / max)) end)
			end
			local _, size2 = modelClone:GetBoundingBox()
			scale2 = modelClone:GetScale()
			y2 = size2.Y
		end
		model = modelClone
	end

	local screenGui = new("ScreenGui", {
		Name = "RareHatchCinematic",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 60,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, localPlayer:WaitForChild("PlayerGui"))

	local guiObject = frame(screenGui, {
		Name = "SpeedLines",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local parents = {}
	for _ = 1, 34 do
		local parent = frame(guiObject, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = white,
			BackgroundTransparency = 0,
		})
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.35, 0.55),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, parent)
		table.insert(parents, parent)
	end

	local parent = frame(screenGui, {
		Name = "Letterbox",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	local frame2 = frame(parent, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromScale(1.7, 0.6),
		BackgroundColor3 = black,
	})
	local frame3 = frame(parent, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromScale(1.7, 0.6),
		BackgroundColor3 = black,
	})
	local guiObject2 = frame(screenGui, {
		Name = "Ladder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.84),
		Size = UDim2.fromOffset(900 * scale, 90 * scale),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local uiScale = new("UIScale", {}, guiObject2)
	local textLabel, textLabel2 = shadowText(guiObject2, font, 64 * scale, white, scale * 2.5)
	shadowText(frame(guiObject2, {
		Position = UDim2.new(0, 0, 1, -6 * scale),
		Size = UDim2.new(1, 0, 0, 34 * scale),
		BackgroundTransparency = 1,
	}), font, 30 * scale, white, 2 * scale)
	local parent2 = frame(guiObject2, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -2 * scale),
		Size = UDim2.fromOffset(#PetConfig.RARITIES * 30 * scale, 18 * scale),
		BackgroundTransparency = 1,
	})
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10 * scale),
	}, parent2)
	local parents2 = {}
	for layoutOrder, rarity2 in ipairs(PetConfig.RARITIES) do
		local parent3 = frame(parent2, {
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(scale * 14, scale * 14),
			BackgroundColor3 = rarity2.Color,
			BackgroundTransparency = 0.75,
			Rotation = 45,
		})
		new("UIStroke", { Thickness = 2, Color = color, Transparency = 0.3 }, parent3)
		table.insert(parents2, parent3)
	end

	local guiObject3 = frame(screenGui, {
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(1100 * scale, 150 * scale),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local uiScale2 = new("UIScale", {}, guiObject3)
	local parent3 = frame(guiObject3, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
	})
	for i = 0, 11 do
		local parent4 = frame(parent3, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset((i % 2 == 0 and 40 or 16) * scale, 900 * scale),
			BackgroundColor3 = treatment.Secondary,
			Rotation = i * 15,
			BackgroundTransparency = 0.55,
		})
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.45, 0.6),
				NumberSequenceKeypoint.new(0.5, 0.2),
				NumberSequenceKeypoint.new(0.55, 0.6),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, parent4)
	end
	local textLabel3, textLabel4 = shadowText(guiObject3, font, 118 * scale, white, 5 * scale)
	textLabel3.Text = treatment.Title
	textLabel4.Text = treatment.Title
	local uiGradient = new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, treatment.Secondary),
			ColorSequenceKeypoint.new(0.55, treatment.Primary),
			ColorSequenceKeypoint.new(1, treatment.Dark:Lerp(treatment.Primary, 0.4)),
		}),
	}, textLabel3)
	local uiStroke = textLabel3:FindFirstChildOfClass("UIStroke")
	uiStroke.Color = treatment.Dark
	local textLabel5 = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = font,
		TextSize = 30 * scale,
		TextColor3 = white,
		Text = "EXCEPTIONAL DROP",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -8 * scale),
		Size = UDim2.new(1, 0, 0, 36 * scale),
	}, guiObject3)
	new("UIStroke", { Thickness = scale * 2.5, Color = color }, textLabel5)
	textLabel5.Visible = false

	local guiObject4 = frame(screenGui, {
		Name = "Reward",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.56),
		Size = UDim2.fromOffset(620 * scale, 520 * scale),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local uiScale3 = new("UIScale", {}, guiObject4)
	local v9
	if not model then
		local parent4 = frame(guiObject4, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.36, 0),
			Size = UDim2.fromOffset(230 * scale, 230 * scale),
			BackgroundColor3 = white,
		})
		corner(parent4)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(treatment.Secondary, treatment.Primary) }, parent4)
		new(
			"UIStroke",
			{ Thickness = 7 * scale, Color = treatment.Dark, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
			parent4
		)
		corner(frame(parent4, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.34, 0.28),
			Size = UDim2.fromScale(0.32, 0.18),
			BackgroundColor3 = white,
			BackgroundTransparency = 0.35,
			Rotation = -30,
		}))

		local textLabel6 = new("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = font2,
			TextSize = 150 * scale,
			TextColor3 = white,
			Text = "?",
			Size = UDim2.fromScale(1, 1),
		}, parent4)
		new("UIStroke", { Thickness = 6 * scale, Color = treatment.Dark }, textLabel6)
		v9 = parent4
	end
	local textLabel6 = new("TextLabel", {
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(255, 70, 110),
		FontFace = font2,
		TextSize = 26 * scale,
		TextColor3 = white,
		Text = "NEW!",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.62, 0),
		Size = UDim2.fromOffset(110 * scale, 40 * scale),
		Rotation = -6,
	}, guiObject4)
	corner(textLabel6, 0.3)
	new("UIStroke", { Thickness = 3 * scale, Color = color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, textLabel6)
	local textLabel7, textLabel8 = shadowText(frame(guiObject4, {
		Position = UDim2.new(0, 0, 0.67, 0),
		Size = UDim2.new(1, 0, 0, 70 * scale),
		BackgroundTransparency = 1,
	}), font2, 62 * scale, white, 4 * scale)
	textLabel7.Text = data.Name or "???"
	textLabel8.Text = textLabel7.Text
	local textLabel9 = new("TextLabel", {
		BackgroundTransparency = 0,
		BackgroundColor3 = treatment.Primary,
		FontFace = font,
		TextSize = 30 * scale,
		TextColor3 = white,
		Text = treatment.Title,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.905, 0),
		Size = UDim2.fromOffset(300 * scale, 46 * scale),
	}, guiObject4)
	corner(textLabel9)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(treatment.Secondary, treatment.Primary) }, textLabel9)
	new(
		"UIStroke",
		{ Thickness = 3 * scale, Color = treatment.Dark, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textLabel9
	)
	new("UIStroke", { Thickness = scale * 2.5, Color = treatment.Dark }, textLabel9)
	local result4 = ZoneConfig.Get(data.WorldId or "")
	local textLabel10 = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = font2,
		TextSize = 22 * scale,
		TextColor3 = Color3.fromRGB(230, 226, 255),
		Text = data.Preview and "TEST PREVIEW  •  NOT AWARDED"
			or (result4 and result4.DisplayName or "") .. "  •  Added to your Animal Index",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1.01, 0),
		Size = UDim2.new(1, 0, 0, scale * 28),
	}, guiObject4)
	new("UIStroke", { Thickness = 2 * scale, Color = color }, textLabel10)
	if data.Preview then
		textLabel10.TextColor3 = Color3.fromRGB(255, 200, 90)
		textLabel6.Text = "TEST"
		textLabel6.BackgroundColor3 = Color3.fromRGB(255, 150, 40)
	else
		textLabel10.Visible = false
		textLabel6.Visible = data.IsNew == true
	end

	textLabel9.Visible = false

	local displayIncomeText = PetConfig.GetDisplayIncomeText(data.PetId)
	if displayIncomeText ~= "" then
		local textLabel11 = new("TextLabel", {
			Name = "Income",
			BackgroundTransparency = 1,
			FontFace = font2,
			TextSize = 52 * scale,
			TextColor3 = Color3.fromRGB(120, 255, 90),
			Text = displayIncomeText,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.8, 0),
			Size = UDim2.new(1, 0, 0, 56 * scale),
		}, guiObject4)
		new("UIStroke", { Thickness = 4.5 * scale, Color = Color3.fromRGB(16, 64, 12) }, textLabel11)
		new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(190, 255, 150), Color3.fromRGB(70, 220, 60)),
		}, textLabel11)
		local uiScale4 = new("UIScale", { Scale = 0 }, textLabel11)
		guiObject4:GetPropertyChangedSignal("Visible"):Connect(function()
			if not guiObject4.Visible then return end
			task.delay(0.4, function()
				if not textLabel11.Parent then return end
				uiScale4.Scale = 0.2
				tween(uiScale4, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end)
	end

	local textButton = new("TextButton", {
		Name = "Skip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24 * scale, 1, -24 * scale),
		Size = UDim2.fromOffset(150 * scale, 52 * scale),
		BackgroundColor3 = Color3.fromRGB(30, 26, 44),
		BackgroundTransparency = 0.25,
		FontFace = font2,
		TextSize = 26 * scale,
		TextColor3 = white,
		Text = "SKIP  ▸▸",
		AutoButtonColor = true,
		Visible = false,
	}, screenGui)
	corner(textButton, 0.3)
	new(
		"UIStroke",
		{ Thickness = scale * 2.5, Color = white, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
		textButton
	)

	pcall(function()
		require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SkipButton")).Style(
			textButton,
			scale
		)
	end)

	local guiObject5 = frame(screenGui, {
		Name = "ImpactFrame",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		Visible = false,
	})
	local viewportFrame = new("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = white,
		LightColor = black,
		ImageColor3 = white,
	}, guiObject5)
	local currentCamera2 = new("Camera", {}, viewportFrame)
	viewportFrame.CurrentCamera = currentCamera2
	local clones = {}
	for _, part4 in ipairs(parts) do
		if not part4.Name:find("Crack") then
			local partClone = part4:Clone()
			partClone.Color = white
			partClone.Material = Enum.Material.SmoothPlastic
			partClone.Parent = viewportFrame
			clones[part4] = partClone
		end
	end
	if #parts == 0 then
		local clone2 = instance2:Clone()
		clone2.Color = white
		clone2.Parent = viewportFrame
		clones[instance2] = clone2
	end
	local guiObject6 = frame(screenGui, {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BackgroundTransparency = 1,
	})
	local guiObject7 = frame(screenGui, {
		Name = "Blackout",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = black,
		BackgroundTransparency = 1,
	})
	local fn
	local done = false
	local flag = false
	local valuesByKey = {}
	local flag2 = false
	local v10 = 0
	local instance3
	local instance4
	local sum = 0
	local activated = false
	local walkSpeed
	local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if data2.standalone and humanoid then
		walkSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = 0
	end

	local flag3 = false
	local function cleanup()
		RunService:UnbindFromRenderStep("RareHatchCinematic")
		local duration = if done then 0.3 else 1.6

		for _, instance in ipairs(soundClones) do
			if instance.Parent then
				TweenService:Create(
					instance,
					TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Volume = 0 }
				):Play()
				Debris:AddItem(instance, duration + 0.1)
			end
		end
		table.clear(soundClones)
		if result then result.Destroy() end
		if odds then
			odds.Destroy()
			odds = nil
		end
		if odds2 then
			odds2.Destroy()
			odds2 = nil
		end
		if fn then
			fn()
			fn = nil
		end
		folder:Destroy()
		if creatureReveal then creatureReveal:Destroy(done) end
		if model then model:Destroy() end
		colorCorrectionEffect:Destroy()
		bloomEffect:Destroy()
		blurEffect:Destroy()
		screenGui:Destroy()
		currentCamera.FieldOfView = data2.baseFov
		if data2.standalone then
			local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				local vector3 = Vector3.new(
					humanoidRootPart.CFrame.LookVector.X,
					0,
					humanoidRootPart.CFrame.LookVector.Z
				)
				local unit = if vector3.Magnitude > 0.01 then vector3.Unit else Vector3.new(0, 0, -1)
				currentCamera.CFrame = CFrame.lookAt(
					humanoidRootPart.Position - unit * 12 + Vector3.new(0, 4.5, 0),
					humanoidRootPart.Position + Vector3.new(0, 1.5, 0)
				)
			end
			currentCamera.CameraType = Enum.CameraType.Custom
			local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				currentCamera.CameraSubject = humanoid
				if walkSpeed then humanoid.WalkSpeed = walkSpeed end
			end
		end
	end
	functions = {
		cancel = function()
			if flag then return end
			done = true
			flag = true
			cleanup()
			functions = nil
		end,
	}

	local function placeEgg(cframe: CFrame, p: number)
		instance2.CFrame = cframe
		y += (v5 - y) * 0.3
		for _, part in ipairs(parts) do
			if not valuesByKey[part] then
				part.Size = sizes[part] * p
				local offset = offsets[part]
				if partSet[part] then offset += Vector3.new(0, y, 0) end
				part.CFrame = cframe * CFrame.new(offset * p)
			end
		end
	end

	local function shockwave(color: Color3, y: number, duration: number)
		local part = new("Part", {
			Shape = Enum.PartType.Cylinder,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Material = Enum.Material.Neon,
			Color = color,
			Transparency = 0.1,
			Size = Vector3.new(0.6, 26.6, 26.6),
		}, folder)
		local direction = (currentCamera.CFrame.Position - instance2.Position).Unit
		part.CFrame = CFrame.lookAt(instance2.Position, instance2.Position + direction)
			* CFrame.Angles(0, math.rad(90), 0)
		tween(part, duration, { Size = Vector3.new(0.3, y, y), Transparency = 1 }, Enum.EasingStyle.Quart)
		Debris:AddItem(part, duration + 0.05)
	end

	local function lightning()
		local sum = vector
			+ Vector3.new(random:NextNumber(-60, 60), random:NextNumber(70, 110), random:NextNumber(-60, 60))
		local target = vector + (sum - vector).Unit * 13.299999999999999 * 0.9
		local targets = { sum }
		for i = 1, 6 do
			local target2 = sum:Lerp(target, i / 7)
				+ Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-4, 4), random:NextNumber(-7, 7))
			table.insert(targets, target2)
		end
		table.insert(targets, target)
		for i = 1, #targets - 1 do
			local target2, target3 = targets[i], targets[i + 1]
			local part = new("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Neon,
				Color = if i % 2 == 0 then treatment.Secondary else treatment.Primary,
				Size = Vector3.new(1.1, 1.1, (target3 - target2).Magnitude),
				CFrame = CFrame.lookAt((target2 + target3) / 2, target3),
			}, folder)
			tween(part, 0.22, { Transparency = 1, Size = Vector3.new(0.2, 0.2, (target3 - target2).Magnitude) })
			Debris:AddItem(part, 0.25)
		end
		guiObject6.BackgroundColor3 = treatment.Primary
		guiObject6.BackgroundTransparency = 0.55
		tween(guiObject6, 0.25, { BackgroundTransparency = 1 })
		sfx("CineExplosion", { vol = 0.35, speed = 1.6 })
	end

	local function setLadder(ladder: number)
		local rarity = rarities[ladder]
		if not rarity then return end
		guiObject2.Visible = true
		textLabel.Text = string.upper(rarity.Id)
		textLabel2.Text = textLabel.Text
		textLabel.TextColor3 = rarity.Color:Lerp(white, 0.35)
		for i, parent in ipairs(parents2) do
			parent.BackgroundTransparency = if i <= rarity.Order then 0 else 0.75
		end
		uiScale.Scale = 1.28
		tween(uiScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		sfx("CineTick", { speed = ladder * 0.12 + 0.8 })
	end

	local function crack(p: number)
		v10 = p
		if next(partSet) then v5 = EggMesh.LidLift[math.min(p, #EggMesh.LidLift)] end
		local part = parts2[math.min(p, 3)]
		if part then
			part.Transparency = 0
			part.Material = Enum.Material.Neon
			part.Color = white
			tween(part, 0.3, { Color = treatment.Secondary })
		end
		local count = math.floor(#list2 * p / #cracks)
		for i = 1, count do
			list2[i].len = (p * 0.6 + 1.4) * 13.299999999999999 * random:NextNumber(0.7, 1.2)
		end
		tween(pointLight, 0.2, { Brightness = p * 0.6 + 1 })
		shockwave(treatment.Secondary, (p + 4) * 13.299999999999999, 0.45)
		sfx("EggCrack" .. math.min(p, 3), { vol = 1.2, speed = 0.82 - p * 0.03 })
		if fateShatter then fateShatter:Pulse() end
	end

	local function burst()
		flag2 = true
		if fateShatter then
			fateShatter:Shatter(data.Rarity)
			fateShatter = nil
		end
		local position = instance2.Position
		for _, part4 in ipairs(parts) do
			if part4.Name:find("Crack") then
				part4.Transparency = 1
			else
				local offset = part4.Position - position
				local unit = if offset.Magnitude > 0.05 then offset.Unit else Vector3.yAxis
				valuesByKey[part4] = {
					pos = part4.Position,
					vel = unit * random:NextNumber(70, 110) + Vector3.new(0, 20, 0),
					rot = part4.CFrame.Rotation,
					spin = Vector3.new(random:NextNumber(-6, 6), random:NextNumber(-6, 6), random:NextNumber(-6, 6)),
				}
			end
		end
		for _, item in ipairs(list2) do
			item.len = 0
			item.part.Transparency = 1
		end
		particleEmitter3:Emit(if treatment.Lightning then 140 else 100)
		particleEmitter.Rate = 0
		part.Transparency = 0.2
		tween(part, 0.7, { Transparency = 1, Size = Vector3.new(79.8, 79.8, 79.8) }, Enum.EasingStyle.Quart)
		pointLight.Brightness = 8
		tween(pointLight, 1.2, { Brightness = 1 })
		guiObject6.BackgroundColor3 = white
		guiObject6.BackgroundTransparency = 0
		tween(guiObject6, 0.6, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		shockwave(white, 159.6, 0.7)
		shockwave(color2, 106.39999999999999, 0.5)
		sfx("EggBurst", { vol = 1.2 })
		sfx("CineHatch")
		sfx(treatment.Sounds.Impact or "CineExplosion", { vol = 0.8, speed = 1.1 })
		sfx("CineBlackoutBoom", { vol = 0.55, speed = 1.25 })
	end

	local y3 = vector.Y - 135
	local color4
	if data.Rarity == "Mythic" then
		color4 = Color3.fromRGB(206, 200, 236)
	elseif data.Rarity == "Legendary" then
		color4 = Color3.fromRGB(236, 228, 212)
	else
		color4 = Color3.fromRGB(224, 234, 246)
	end
	for i = -1, 1 do
		for j = -1, 1 do
			new("Part", {
				Name = "CloudSea", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
				Material = Enum.Material.SmoothPlastic, Color = color4, Size = Vector3.new(2048, 4, 2048),
				CFrame = CFrame.new(vector.X + i * 2040, y3, vector.Z + j * 2040),
			}, folder)
		end
	end
	local part4 = new("Part", {
		Name = "CloudBanks", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(900, 20, 900),
		CFrame = CFrame.new(vector.X, y3 + 18, vector.Z),
	}, folder)
	local particleEmitter4 = new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Speed = NumberRange.new(1, 4), Lifetime = NumberRange.new(10, 14), Rate = 14, LightEmission = 0.15, LightInfluence = 0.6,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 70), NumberSequenceKeypoint.new(1, 130) }), Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-4, 4),
		Color = ColorSequence.new(Color3.new(1, 1, 1), color4), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.35),
			NumberSequenceKeypoint.new(0.8, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, part4)
	particleEmitter4:Emit(60)

	local function prepareHeroStage()
		if not creatureReveal or result2 then return end
		local v = (EggMesh.Height or 5) * 7 * 0.5
		vector_2 = vector - Vector3.new(0, 14, 0) - Vector3.new(0, math.max(v7 * 0.45, v * 0.9), 0)
		result2 = HeroPedestal.Build(folder, vector_2 - Vector3.new(0, 0.05, 0), v8 + clamped + 2.5, data.Rarity)
		sfx("EggEmerge", { vol = 0.7, speed = 0.62 })
	end

	local function revealCard()
		guiObject4.Visible = true
		uiScale3.Scale = 0.2
		if creatureReveal then
			guiObject4.Position = UDim2.fromScale(0.5, 0.735)
			tween(uiScale3, 0.45, { Scale = 0.5 }, Enum.EasingStyle.Back)
		else
			tween(uiScale3, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		textLabel6.Rotation = -30
		tween(textLabel6, 0.5, { Rotation = -6 }, Enum.EasingStyle.Elastic)

		tween(guiObject3, 0.4, { Position = UDim2.fromScale(0.5, 0.11) })
		tween(uiScale2, 0.4, { Scale = 0.62 })
		if model then
			cframe = currentCamera.CFrame
			if creatureReveal then
				local offset = instance2.Position - currentCamera.CFrame.Position
				view = Vector3.new(offset.X, 0, offset.Z).Unit
				if not result2 then prepareHeroStage() end

				yaw = math.atan2(view.X, view.Z) + math.rad(28)
				state.pos, state.yaw = vector_2, yaw

				petShowcase = PetShowcase.New(creatureReveal, {
					from = instance2.Position, stand = vector_2, view = view, color = treatment.Primary,
					folder = folder, band = { 0.31, 0.78 },
					plate = { name = data.Name, income = PetConfig.GetDisplayIncomeText(data.PetId) },
				})
			end
			model.Parent = folder
			if petShowcase then
				petShowcase:Start()
			elseif creatureReveal then
				creatureReveal:Start()
			end

			local part = new(
				"Part",
				{
					Name = "PetKey",
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					Transparency = 1,
					Size = Vector3.new(0.2, 0.2, 0.2),
				},
				folder
			)
			new(
				"PointLight",
				{ Color = Color3.fromRGB(255, 250, 240), Range = 14, Brightness = 0.45, Shadows = false },
				part
			)

			tween(pointLight, 0.3, { Brightness = 0 })
			tween(bloomEffect, 0.4, { Intensity = 0.25 })
			currentPart = part
			particleEmitter3:Emit(24)
		end

		sfx("CineAmbience", { vol = 0.9, speed = 0.95 })
	end

	local function doSkip()
		if activated or flag then return end
		activated = true
		textButton.Visible = false
		if data2.onSkip then pcall(data2.onSkip) end
	end
	textButton.Activated:Connect(doSkip)

	local set = {}
	local function at(text: string, p: number, walkAt: number, callback)
		if not set[text] and p <= walkAt then
			set[text] = true
			callback()
		end
	end
	local currentCameraCFrame = currentCamera.CFrame
	local startTime = os.clock()
	local lastTime = startTime
	local lastTime2 = 0
	local rotation = 0
	local flag4 = false

	task.delay(0.09, function()
		if not done then sfx("CineBlackoutBoom", { vol = 1 }) end
	end)
	currentCamera.CameraType = Enum.CameraType.Scriptable

	RunService:BindToRenderStep("RareHatchCinematic", Enum.RenderPriority.Camera.Value + 2, function()
		if done then return end
		local now = os.clock()
		local elapsed = math.min(now - lastTime, 0.05)
		lastTime = now
		local walkAt = now - startTime + sum

		if activated and walkAt < reveal - 0.15 then
			sum += reveal - 0.15 - walkAt
			walkAt = reveal - 0.15
			for i = 1, #cracks do
				set["crack" .. i] = true
			end
			for i = 1, #rarities do
				set["step" .. i] = true
			end
			for i = 1, 4 do
				set["bolt" .. i] = true
			end
			set["bolt2" .. 1] = true
			set["bolt2" .. 2] = true
			set.black = true
			set.chimes = true
			set.whistle = true
			set.rumbleSwell = true
			flag4 = false
			set.charge = true
			set.title = true
			set.riser = true
			set.skipShow = true
			set.countStart = true
			set.countLand = true
			set.countOut = true
			if odds2 then
				odds2.Destroy()
				odds2 = nil
			end
			for _, key in ipairs({ "impact", "impact2", "impact3", "impactEnd", "lock", "lockSlam", "glitch" }) do
				set[key] = true
			end
			if instance3 then instance3:Stop() end
			if instance4 then instance4:Stop() end
			guiObject2.Visible = false
			guiObject5.Visible = false
			guiObject.Visible = false
			guiObject3.Visible = true
			uiScale2.Scale = 1
			if not flag2 then burst() end

			if not data2.holdForClaim then
				outro = math.min(outro, reveal + 1.05)
				duration = outro + 0.4
			end
		end

		if walkAt < 0.1 then
			local scaledWalkAt = walkAt / 0.1
			guiObject7.BackgroundTransparency = 1 - easeInCubic(scaledWalkAt)
			currentCamera.FieldOfView = data2.baseFov - easeInCubic(scaledWalkAt) * 14
			currentCamera.CFrame = currentCameraCFrame
				* CFrame.new(
					random:NextNumber(-0.15, 0.15) * scaledWalkAt,
					random:NextNumber(-0.15, 0.15) * scaledWalkAt,
					0
				)
			return
		end
		at("black", 0.1, walkAt, function()
			guiObject7.BackgroundTransparency = 0
			fn = hideGameplayUI(screenGui)
			instance4 = sfx("CineRumble", { vol = 0.0001 })
		end)

		at("whistle", 0.95, walkAt, function()
			instance3 = sfx("CineWhistleTone", { speed = 10 / 3 })
			if instance3 then
				instance3.Volume = 0
				tween(instance3, 0.25, { Volume = Sounds:FindFirstChild("CineWhistleTone").Volume })
				tween(instance3, impactAt - 0.95, { PlaybackSpeed = 2 }, Enum.EasingStyle.Linear)
			end
		end)
		at("rumbleSwell", 1.75, walkAt, function()
			if instance4 then
				tween(
					instance4,
					impactAt - 1.75,
					{ Volume = Sounds:FindFirstChild("CineRumble").Volume },
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				)
			end
		end)
		if walkAt >= 0.55 and walkAt < 1 then
			local v = (walkAt - 0.55) / 0.45
			guiObject7.BackgroundTransparency = smooth(v)
		elseif walkAt >= 1 and walkAt < outro then
			guiObject7.BackgroundTransparency = 1
		end

		at("fate", 0.95, walkAt, function()
			fateShatter = FateShatter.New(folder, 13.299999999999999, { count = 7, radius = 1.9 })
		end)
		at("constellation", v3, walkAt, function()
			if fateShatter then fateShatter:Constellation() end
		end)

		at("countStart", 0.6, walkAt, function()
			odds2 = RarityReveal.Odds(screenGui, result3, data.Rarity, {
				position = UDim2.fromScale(0.5, 0.205), size = 60, scale = scale,
				duration = math.max(0.8, impactAt - walkAt),
				zIndex = 20,
				finalSound = false,
			})
		end)

		at("countLand", treatmentBurst - 0.6, walkAt, function()
			if odds2 and not odds2.done then odds2.Finish() end
		end)
		at("countOut", math.min(impactAt + 1.05, treatmentBurst - 0.35), walkAt, function()
			if odds2 then
				odds2.Finish()
				local previousOdds = odds2
				odds2 = nil
				task.delay(if previousOdds.done then 0 else 0.12, function()
					previousOdds.FadeOut(0.25)
				end)
			end
		end)
		if odds2 and odds2.root then odds2.root.Rotation = rotation * 0.85 end

		local v = 0
		if walkAt >= 1.12 and walkAt < impactAt then
			v = -7
		elseif walkAt >= impactAt and walkAt < treatmentBurst then
			local v11 = (walkAt - impactAt) / 1.2
			v = smooth(v11) * 4 + -7
		elseif walkAt >= treatmentBurst then
			local v11 = (walkAt - treatmentBurst) / 0.6
			v = (1 - smooth(v11)) * -3
		end
		if math.abs(v - rotation) > 3 and walkAt < impactAt then
			rotation = v
		else
			rotation += (v - rotation) * math.min(1, elapsed * 6)
		end
		parent.Rotation = rotation
		guiObject2.Rotation = rotation * 0.6

		local v11
		if walkAt < 1.12 then
			v11 = 0
		elseif walkAt < outro then
			v11 = smooth((walkAt - 1.12) / 0.22)
		else
			v11 = 1 - smooth((walkAt - outro) / 0.3)
		end
		frame2.Position = UDim2.new(0.5, 0, 0, viewportSize.Y * 0.075 * v11)
		frame3.Position = UDim2.new(0.5, 0, 1, -viewportSize.Y * 0.06 * v11)
		local visible = walkAt >= 1.15 and walkAt < difference
		guiObject.Visible = visible
		if visible and now - lastTime2 > 1 / 24 then
			lastTime2 = now
			local halfViewportSize = viewportSize / 2
			for _, parent4 in ipairs(parents) do
				if random:NextNumber() < 0.82 then
					parent4.Visible = true
					local angle = random:NextNumber(0, 2 * math.pi)
					local xOffset = magnitude * random:NextNumber(0.16, 0.34)
					local product = magnitude * random:NextNumber(0.3, 0.46)
					parent4.Size = UDim2.fromOffset(xOffset, random:NextNumber(2, 9) * scale)
					parent4.Rotation = math.deg(angle)
					parent4.Position = UDim2.fromOffset(
						halfViewportSize.X + math.cos(angle) * (product + xOffset / 2),
						halfViewportSize.Y + math.sin(angle) * (product + xOffset / 2)
					)
					parent4.BackgroundColor3 = white:Lerp(treatment.Secondary, random:NextNumber(0, 0.4))
				else
					parent4.Visible = false
				end
			end
		end

		if treatment.Lightning then
			for i, v12 in ipairs({ 1.7, 2.2, 2.6, impactAt - 0.25 }) do
				at("bolt" .. i, v12, walkAt, lightning)
			end
			for i, v12 in ipairs({ cracks[2] + 0.2, cracks[4] or cracks[3] + 0.25 }) do
				at("bolt2" .. i, v12, walkAt, lightning)
			end
		end

		at("impact", impactAt, walkAt, function()
			if instance3 then instance3:Stop() end
			if instance4 then
				tween(instance4, 1.6, { Volume = 0 })
			end
			sfx(treatment.Sounds.Impact or "CineExplosion", { vol = 1 })
			sfx("CineBlackoutBoom", { vol = 0.8, speed = 1.15 })
			guiObject5.Visible = true
			guiObject5.BackgroundColor3 = black
			viewportFrame.ImageColor3 = white
		end)
		at("impact2", impactAt + 0.08, walkAt, function()
			guiObject5.BackgroundColor3 = white
			viewportFrame.ImageColor3 = black
		end)
		at("impact3", impactAt + 0.15, walkAt, function()
			guiObject5.BackgroundColor3 = black
			viewportFrame.ImageColor3 = white
		end)
		at("impactEnd", impactAt + 0.24, walkAt, function()
			guiObject5.Visible = false
			blurEffect.Size = 18
			tween(blurEffect, 0.35, { Size = 0 })
			shockwave(treatment.Primary, 133, 0.6)
			shockwave(white, 93.1, 0.45)
			guiObject2.Visible = false
		end)
		at("title", treatmentBurst + 0.08, walkAt, function()
			guiObject3.Visible = true
			uiScale2.Scale = 2.6
			tween(uiScale2, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
			sfx(treatment.Sounds.Sting or "CineStingLegendary", { vol = 1 })
			particleEmitter3:Emit(30)
			task.delay(0.3, function()
				if textLabel3.Parent then RarityReveal.Sweep(textLabel3, nil, 0.55) end
			end)
		end)
		at("skipShow", impactAt + HatchConfig.SkipAfterImpact, walkAt, function()
			textButton.Visible = true

			if RunService:IsStudio() and localPlayer:GetAttribute("DebugAutoSkip") then
				task.defer(doSkip)
			end
		end)
		if guiObject3.Visible then
			parent3.Rotation = walkAt * 25
			uiGradient.Offset = Vector2.new(0, math.sin(walkAt * 3) * 0.12)
		end

		at("riser", v2 + 0.1, walkAt, function()
			local cineRiser = Sounds:FindFirstChild("CineRiser")
			if cineRiser and cineRiser.TimeLength > 0 then
				local difference = treatmentBurst - (v2 + 0.1)
				sfx("CineRiser", { speed = math.clamp(cineRiser.TimeLength / difference, 0.6, 3) })
			end
		end)
		for i, crack2 in ipairs(cracks) do
			at("crack" .. i, crack2, walkAt, function() crack(i) end)
		end
		at("charge", v3, walkAt, function() particleEmitter.Rate = 120 end)
		if creatureReveal then
			at("heroStage", treatmentBurst - 0.9, walkAt, prepareHeroStage)
		end
		at("burst", treatmentBurst, walkAt, function()
			if not flag2 then burst() end
		end)

		at("odds", reveal + 0.3, walkAt, function()
			odds = RarityReveal.Odds(screenGui, result3, data.Rarity, {
				position = UDim2.fromScale(0.5, 0.205), size = 52, scale = scale, static = true,
				caption = RarityRatingConfig.CaptionFor(data),
				zIndex = 20,
			})
		end)
		at("reveal", reveal, walkAt, revealCard)

		if treatment.Lightning then
			at("risingChoir", math.max(1.2, impactAt - 1.7), walkAt, function()
				local soundClone = sfx("CineRisingChoir", { vol = 1 })
				if soundClone then
					local volume = soundClone.Volume
					soundClone.Volume = 0
					tween(soundClone, 1.5, { Volume = volume }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
				end
			end)
		end
		at("ambience", reveal + 0.8, walkAt, function()
			local soundClone = sfx("CineAmbience", { vol = if treatment.Lightning then 1 else 0.8 })
			if soundClone then
				local volume = soundClone.Volume
				soundClone.Volume = 0
				tween(soundClone, 2.5, { Volume = volume }, Enum.EasingStyle.Sine)
			end
		end)

		if
			data2.holdForClaim
			and (not creatureReveal or set.reveal and creatureReveal:HatchDone())
			and (not odds or odds.done)
		then
			at("claim", reveal + 1, walkAt, function()
				textButton.Visible = false

				tween(textLabel10, 0.3, { TextTransparency = 1 })
				for _, uiStroke in ipairs(textLabel10:GetChildren()) do
					if uiStroke:IsA("UIStroke") then
						tween(uiStroke, 0.3, { Transparency = 1 })
					end
				end
				result = ClaimPrompt.Show({ minDelay = 0.4 })
				task.spawn(function()
					local result5 = result.Wait()
					if not result5 or done or flag then return end
					sfx("CineClaim")
					particleEmitter3:Emit(30)
					tween(uiScale3, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
					local sum2 = os.clock() - startTime + sum
					outro = sum2 + 0.35
					duration = outro + 0.4
				end)
			end)
		end
		local clamp01_2 = clamp01((walkAt - 0.55) / (impactAt - 0.55))
		local position = vector - Vector3.new(0, easeInCubic(clamp01_2) * 14, 0)
		local ry = walkAt * (easeInCubic(clamp01_2) * 1.6 + 0.35)
		local rz, rx, v12 = 0, 0, 1
		if walkAt >= impactAt then
			local vector_3 = vector - Vector3.new(0, 14, 0)
			local difference2 = walkAt - impactAt
			ry = impactAt * 1.9500000000000002 + difference2 * 0.6
			v12 = math.exp(-difference2 * 9) * 0.12 * math.cos(difference2 * 30) + 1
			position = vector_3 + Vector3.new(0, math.sin(difference2 * 2.2) * 0.8, 0)
		end

		if v10 > 0 and not flag2 then
			local max = math.rad(v10 * 1.4 + 1)
			rz += random:NextNumber(-max, max)
			rx += random:NextNumber(-max, max)
		end
		if walkAt >= v3 and walkAt < treatmentBurst then
			local ratio = (walkAt - v3) / (treatmentBurst - v3)
			local v13 = math.rad(3 + 6 * ratio)
			rz += math.sin(walkAt * 95) * v13
			rx += math.cos(walkAt * 81) * v13 * 0.6
			v12 *= easeInOutCubic(ratio) * 0.16 + 1
			pointLight.Brightness = 3 + 4 * ratio
			part.Transparency = 0.94 - 0.22 * ratio
		end
		local cframe2 = CFrame.new(position) * CFrame.Angles(rx, ry, rz)
		if not flag2 then
			placeEgg(cframe2, v12 * 7)
			part.CFrame = CFrame.new(position)
		else
			local difference2 = walkAt - treatmentBurst
			for k, value in pairs(valuesByKey) do
				value.vel += Vector3.new(0, -60, 0) * elapsed
				value.vel *= 1 - elapsed * 1.2
				value.pos += value.vel * elapsed
				value.rot *= CFrame.Angles(value.spin.X * elapsed, value.spin.Y * elapsed, value.spin.Z * elapsed)
				k.CFrame = CFrame.new(value.pos) * value.rot
				k.Transparency = clamp01((difference2 - 0.35) / 0.5)
			end
			instance2.CFrame = CFrame.new(position)
		end
		part2.CFrame = CFrame.new(position)
		if fateShatter then
			local v13
			if walkAt < impactAt then
				v13 = easeInCubic(clamp01_2) * 0.55
			else
				v13 = clamp01((walkAt - impactAt) / math.max(0.1, treatmentBurst - impactAt)) * 0.45 + 0.55
			end
			fateShatter:Update(elapsed, position, v13)
		end

		if walkAt >= 1.15 and walkAt < impactAt then
			particleEmitter.Rate = clamp01_2 * 90 + 20
			particleEmitter2.Rate = clamp01_2 * 10 + 6
			pointLight.Brightness = clamp01_2 * 1.2 + 0.3
			part.Transparency = 1 - clamp01_2 * 0.06
		elseif walkAt >= impactAt and walkAt < v3 then
			particleEmitter.Rate = v10 * 15 + 45
		end

		for _, item in ipairs(list2) do
			if item.len > 0 and not flag2 then
				local position2 = position + item.dir * 13.299999999999999 * 0.55
				local v13 = math.sin(walkAt * 40 + item.dir.X * 10) * 0.3 + 0.7
				item.part.Size = Vector3.new(v13 * 0.9, v13 * 0.9, item.len)
				item.part.CFrame = CFrame.lookAt(position2 + item.dir * item.len / 2, position2 + item.dir * item.len)
				item.part.Transparency = (1 - v13) * 0.3 + 0.15
			end
		end

		if petShowcase and model and model.Parent and cframe then
			petShowcase:Step(elapsed)
			state.pos = petShowcase.pos
			if result2 then result2:Update(elapsed) end
			creatureReveal:Step()
			if currentPart then
				currentPart.CFrame = CFrame.new(state.pos + Vector3.new(0, v7 * 0.7, 0) - view * v7 * 0.6)
			end
		elseif creatureReveal and vector_2 and model and model.Parent and cframe then
			local difference2 = walkAt - reveal
			local clamped2 = math.clamp(difference2 / 0.55, 0, 1)
			local v13 = easeOutCubic(clamped2) * 0.75 + 0.25
			if math.abs(v13 - v6) > 0.004 then
				v6 = v13
				model:ScaleTo(scale3 * v13)
			end
			local anim = creatureReveal.anim
			local walk = anim and anim.tracks and anim.tracks.Walk
			if creatureReveal.walking and walk then
				local unit2 = (CFrame.Angles(0, math.rad(25), 0) * view:Cross(Vector3.yAxis)).Unit
				local sum2 = vector_2 + unit2 * clamped * state.target
				local v14 = sum2 - state.pos
				v14 = Vector3.new(v14.X, 0, v14.Z)
				if v14.Magnitude < 0.6 then
					state.target = -state.target
					local sum3 = vector_2 + unit2 * clamped * state.target
					v14 = sum3 - state.pos
					v14 = Vector3.new(v14.X, 0, v14.Z)
				end
				local v15 = math.atan2(-v14.X, -v14.Z)
				local v16 = (v15 - state.yaw + math.pi) % (2 * math.pi) - math.pi
				state.yaw += math.clamp(v16, elapsed * -2.1, elapsed * 2.1)
				local cos = math.cos(v16)
				local speed = math.clamp((cos + 0.2) / 1.2, 0.45, 1) * 0.85
				state.walkIn = math.min(1, state.walkIn + elapsed / 0.8)
				local product = anim:Gait() * speed * (cos > 0.5 and 1 or 0.3) * state.walkIn
				state.pos += Vector3.new(-math.sin(state.yaw), 0, -math.cos(state.yaw)) * product * elapsed
				local v17 = state.pos - vector_2
				v17 = Vector3.new(v17.X, 0, v17.Z)
				if v17.Magnitude > clamped + 1.2 then
					state.pos = vector_2 + v17.Unit * (clamped + 1.2)
				end
				walk:AdjustSpeed(speed)
			else
				state.pos = vector_2
				state.yaw = yaw + math.sin(math.max(0, difference2 - 0.8) * 0.5) * math.rad(10)
			end
			model:PivotTo(CFrame.new(state.pos) * CFrame.Angles(0, state.yaw, 0))
			if result2 then result2:Update(elapsed) end
			creatureReveal:Step()
			if currentPart then
				currentPart.CFrame = CFrame.new(state.pos + Vector3.new(0, v7 * 0.7, 0) - view * v7 * 0.6)
			end
		elseif model and model.Parent and cframe then
			local difference2 = walkAt - reveal
			local clamped2 = math.clamp(difference2 / 0.5, 0, 1)
			local v13 = easeOutBack(clamped2) * 0.8 + 0.2
			local cframe3 = currentCamera.CFrame
			local cframePosition = cframe3.Position
			local fieldOfView = math.rad(currentCamera.FieldOfView)
			local v14 = math.tan(fieldOfView / 2) * 52
			local v15 = v14 * 0.3

			if math.abs(v13 - v6) > 0.004 then
				v6 = v13
				model:ScaleTo(scale2 * v15 * math.max(v13, 0.02))
			end
			local upVector = cframe3.UpVector
			local position2 = cframePosition + cframe3.LookVector * 26 + upVector * (v14 * 0.13)
			local v16 = math.sin(math.pi * math.clamp(difference2 / 0.5, 0, 1)) * v14 * 0.05
			local v17 = difference2 - 1
			if v17 >= 0 and v17 < 0.4 then v16 += math.sin(math.pi * v17 / 0.4) * v14 * 0.025 end
			position2 += upVector * (v16 + math.sin(difference2 * 3) * v14 * 0.004)
			local clamped3 = math.clamp(difference2 / 0.6, 0, 1)
			local ry2 = (1 - easeOutCubic(clamped3)) * math.pi + math.sin(difference2 * 1.6) * math.rad(10)
			local cframe4 = CFrame.lookAt(position2, cframePosition, upVector) * CFrame.Angles(0, ry2, 0)
			local product = y2 * v15 * v13
			model:PivotTo(cframe4 * CFrame.new(0, -product / 2, 0))
			if currentPart then
				currentPart.CFrame = CFrame.new(position2 + (cframePosition - position2).Unit * 6 + upVector * 3)
			end
		end
		if v9 and guiObject4.Visible then
			v9.Rotation = math.sin(walkAt * 3) * 4
		end

		local alpha
		if walkAt < impactAt then
			alpha = easeInCubic(clamp01_2)
		elseif walkAt < treatmentBurst then
			alpha = 1
		else
			alpha = 1 - smooth((walkAt - treatmentBurst) / 0.8) * 0.6
		end
		colorCorrectionEffect.TintColor = white:Lerp(treatment.Tint, alpha)
		colorCorrectionEffect.Brightness = -treatment.SkyDarken * alpha * 0.6
			+ (if walkAt >= treatmentBurst and walkAt < treatmentBurst + 0.4 then 0.15 * (1 - (walkAt - treatmentBurst) / 0.4) else 0)
		colorCorrectionEffect.Saturation = alpha * 0.15
		colorCorrectionEffect.Contrast = alpha * 0.12

		local fieldOfView = data2.baseFov
		local cframe3

		if walkAt < 0.55 then
			cframe3 = CFrame.lookAt(vector + Vector3.new(0, -110, 52), vector)
		elseif walkAt < impactAt then
			local result5 = easeInCubic(clamp01_2)
			local unit2 = (CFrame.Angles(0, result5 * math.rad(18), 0) * Vector3.new(0, -110, 52)).Unit
			local v13 = 121 - result5 * 62
			cframe3 = CFrame.lookAt(position + unit2 * v13, position + Vector3.new(0, 4, 0))
			fieldOfView = 70 - result5 * 10
		else
			local difference2 = walkAt - impactAt
			local ratio = difference2 / (treatment.Duration - impactAt)
			local ry2 = smooth(ratio) * math.rad(26) + math.rad(18)
			local vector3 = Vector3.new(0, smooth(difference2 / 1.5) * 0.25 + -0.62, 1)
			local unit2 = (CFrame.Angles(0, ry2, 0) * vector3).Unit
			local v13 = difference2 / 2
			local sum2 = 44 - smooth(v13) * 4 + (if walkAt >= reveal then smooth((walkAt - reveal) / 0.8) * 6 else 0)
			cframe3 = CFrame.lookAt(
				position + unit2 * sum2,
				position + Vector3.new(0, if walkAt >= reveal then 2 else 0, 0)
			)
			fieldOfView = math.exp(-difference2 * 6) * 6 + 58
		end

		if petShowcase and cframe and walkAt >= reveal then
			local v13 = (walkAt - reveal) / 0.7
			local alpha2 = smooth(v13)
			local camera, v14 = petShowcase:Camera(currentCamera, elapsed)
			local cframePosition = cframe3.Position
			cframe3 = CFrame.lookAt(
				cframePosition:Lerp(camera, alpha2),
				(cframePosition + cframe3.LookVector * 40):Lerp(v14, alpha2)
			)
			fieldOfView += (62 - fieldOfView) * alpha2
		elseif creatureReveal and vector_2 and cframe and walkAt >= reveal then
			local v13 = (walkAt - reveal) / 1
			local alpha2 = smooth(v13)
			if creatureReveal.walking and not creatureReveal._walkAt then
				creatureReveal._walkAt = walkAt
			end
			local v14 = if creatureReveal._walkAt then smooth((walkAt - creatureReveal._walkAt) / 1.2) else 0

			local lerped = vector_2:Lerp(state.pos, 0.45)
			local v15 = if result2 then result2.radius * 2 * 0.9 * v14 else 0
			local pos, look = creatureReveal:Frame(
				currentCamera,
				view,
				((v7 or 0) * 0.3 + clamped * 0.4) * v14,
				v14 * 0.08 + 0.3,
				lerped,
				v15
			)
			if state2 then
				local alpha3 = 1 - math.exp(-elapsed * (v14 > 0 and 2.4 or 14))
				state2.pos = state2.pos:Lerp(pos, alpha3)
				state2.look = state2.look:Lerp(look, alpha3)
			else
				state2 = { pos = pos, look = look }
			end

			local cframePosition = cframe3.Position
			cframe3 = CFrame.lookAt(
				cframePosition:Lerp(state2.pos, alpha2),
				(cframePosition + cframe3.LookVector * 40):Lerp(state2.look, alpha2)
			)
			fieldOfView += (62 - fieldOfView) * alpha2
		end

		local max = 0
		if walkAt >= 1.15 and walkAt < impactAt then
			max = easeInCubic(clamp01_2) * 0.25
		end
		local difference2 = walkAt - impactAt
		if difference2 >= 0 and difference2 < 0.6 then
			max = math.max(max, 2.4 * (1 - difference2 / 0.6))
		end
		for _, crack2 in ipairs(cracks) do
			local difference3 = walkAt - crack2
			if difference3 >= 0 and difference3 < 0.3 then
				max = math.max(max, 0.9 * (1 - difference3 / 0.3))
			end
		end
		if walkAt >= v3 and walkAt < treatmentBurst then max = math.max(max, 0.5) end
		local difference3 = walkAt - treatmentBurst
		if difference3 >= 0 and difference3 < 0.6 then
			max = math.max(max, 2.8 * (1 - difference3 / 0.6))
		end
		if creatureReveal then max = math.max(max, creatureReveal.shake or 0) end
		cframe3 = cframe3
			* CFrame.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
			* CFrame.Angles(0, 0, math.rad(rotation))
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame = cframe3
		currentCamera.FieldOfView = fieldOfView

		if guiObject5.Visible then
			currentCamera2.CFrame = cframe3
			currentCamera2.FieldOfView = fieldOfView
			for k, clone in pairs(clones) do
				clone.Size = k.Size
				clone.CFrame = k.CFrame
			end
		end

		if outro <= walkAt then
			local v13 = (walkAt - outro) / 0.3
			if data2.coverOutro then
				if not flag3 then
					flag3 = true
					task.spawn(data2.coverOutro)
				end
			else
				guiObject7.BackgroundTransparency = 1 - smooth(v13)
			end

			if v13 >= 1 and not data2.standalone then
				local cross = unit:Cross(Vector3.yAxis)
				local crossUnit = cross.Unit
				local vector_3 = ground + unit * 3.2
				local target = vector_3 + Vector3.new(0, 5.3, 0) - unit * 1.6
				currentCamera.CFrame = CFrame.lookAt(
					target - unit * 5.5 + Vector3.new(0, 0.45, 0) + crossUnit * 0.15,
					target
				)
				currentCamera.FieldOfView = data2.baseFov
			end
		end
	end)

	while not done and duration > os.clock() - startTime + sum do
		task.wait()
	end
	if not done then
		flag = true

		RunService:UnbindFromRenderStep("RareHatchCinematic")
		if not data2.standalone then
			local unit2 = unit:Cross(Vector3.yAxis).Unit
			local vector_3 = ground + unit * 3.2
			local target = vector_3 + Vector3.new(0, 5.3, 0) - unit * 1.6
			currentCamera.CFrame = CFrame.lookAt(target - unit * 5.5 + Vector3.new(0, 0.45, 0) + unit2 * 0.15, target)
		end
		if data2.coverOutro then
			cleanup()
			functions = nil
		else
			local screenGui2 = new(
				"ScreenGui",
				{
					Name = "RareHatchFadeOut",
					IgnoreGuiInset = true,
					ResetOnSpawn = false,
					DisplayOrder = 61,
				},
				localPlayer:WaitForChild("PlayerGui")
			)
			local instance5 = frame(screenGui2, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = black })
			cleanup()
			functions = nil
			tween(instance5, 0.3, { BackgroundTransparency = 1 })
			Debris:AddItem(screenGui2, 0.35)
		end
	end
end

return HatchCinematic