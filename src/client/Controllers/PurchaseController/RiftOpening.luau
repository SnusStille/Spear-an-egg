local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local UIKit = require(Shared:WaitForChild("UIKit"))
require(Shared:WaitForChild("NumberFormat"))
local success, result = pcall(function() return require(Shared:WaitForChild("ShopFxAssets")) end)
local result2 = if success then result else {}
local glow = result2.Glow or "rbxassetid://90975140206299"
local rays = result2.Rays or "rbxassetid://123060663233106"
local sparkle = result2.Sparkle or "rbxassetid://94725589269146"

local RiftOpening = {}

local FredokaOne = Enum.Font.FredokaOne
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(18, 18, 22)
local fromRGB = Color3.fromRGB
local result3 = fromRGB(9, 4, 20)
local result4 = fromRGB(150, 70, 255)
local color2 = fromRGB(236, 120, 255)

local soundIds = {
	Open = "rbxassetid://9125484367",
	Hum = "rbxassetid://9114343925",
	Charge = "rbxassetid://9114344093",
	Whoosh = "rbxassetid://9114374050",
	Crack1 = "rbxassetid://9113959343",
	Crack2 = "rbxassetid://9113959332",
	Crack3 = "rbxassetid://9113959071",
	Burst = "rbxassetid://9113958649",
	Hatch = "rbxassetid://9114604477",
	Mythic = "rbxassetid://1842854092",
	Secret = "rbxassetid://1846714535",
	Divine = "rbxassetid://1846631123",
	Choir = "rbxassetid://1842131508",
	Results = "rbxassetid://9125646918",
}

local chancesById = {}
local bonusesById = {}
for _, v in ipairs(ProductCatalog.RiftOdds()) do
	chancesById[v.Id] = v.Chance
	bonusesById[v.Id] = v.Bonus
end
local function chanceOf(key: string)
	return chancesById[key] or 100
end
local function oneInText(p: string): string
	local v = 100 / math.max(0.0001, chanceOf(p))
	local text = if v < 10 then string.format("%.1f", v) else string.format("%d", math.floor(v + 0.5))
	local text2 = text:gsub("%.0$", "")
	return "1 in " .. text2
end
local function pctText(p: string): string
	return string.format("%g", chanceOf(p)) .. "%"
end
local function rarityOf(p: string)
	local result = PetConfig.Get(p)
	local rarity = result and result.Rarity or "Mythic"
	local rarity2 = PetConfig.GetRarity(rarity)
	local color = rarity2 and rarity2.Color or result4
	if rarity == "Secret" then color = fromRGB(230, 230, 245) end
	return rarity, color
end
RiftOpening._chanceOf = chanceOf

local function new(className: string, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	if parent then instance.Parent = parent end
	return instance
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
local function reduced()
	local success, result = pcall(function() return GuiService.ReducedMotionEnabled end)
	return success and result == true
end

local sounds = {}
local function sfx(key: string, volume: number?, playbackSpeed: number?)
	local soundId = soundIds[key]
	if not soundId then return end
	local sound = new("Sound", { SoundId = soundId, Volume = volume or 0.7, PlaybackSpeed = playbackSpeed or 1 })
	local soundServiceSfx = SoundService:FindFirstChild("SFX")
	if soundServiceSfx and soundServiceSfx:IsA("SoundGroup") then
		sound.SoundGroup = soundServiceSfx
	end
	sound.Parent = SoundService
	sound:Play()
	table.insert(sounds, sound)
	task.delay(8, function()
		if sound.Parent then sound:Destroy() end
	end)
end
local function stopSounds(duration: number?)
	for _, sound in ipairs(sounds) do
		if sound.Parent then
			if duration and duration > 0 then
				tween(sound, duration, { Volume = 0 })
				task.delay(duration, function() sound:Destroy() end)
			else
				sound:Destroy()
			end
		end
	end
	table.clear(sounds)
end

local nameSet = { RiftOpeningGui = true, RiftResultsGui = true, StudioPurchaseTestGui = true }
local screenGuis = {}
local function hideHud()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then return end
	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if screenGui:IsA("ScreenGui") and screenGui.Enabled and not nameSet[screenGui.Name] then
			screenGui.Enabled = false
			table.insert(screenGuis, screenGui)
		end
	end
end
local function restoreHud()
	for _, item in ipairs(screenGuis) do
		if item.Parent then item.Enabled = true end
	end
	table.clear(screenGuis)
end
local function controls(flag: boolean)
	local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
	if not playerModule or not playerModule:IsA("ModuleScript") then return end
	pcall(function()
		local module = require(playerModule)
		local moduleControls = module:GetControls()
		if flag then
			moduleControls:Enable()
		else
			moduleControls:Disable()
		end
	end)
end

local function part(state, items)
	local part2 = new("Part", {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	})
	for k, item in pairs(items) do
		part2[k] = item
	end
	part2.Parent = state.folder
	return part2
end

local function buildScene(state)
	local function wall(size: Vector3, vector: Vector3, color: Color3?)
		part(state, {
			Size = size,
			CFrame = CFrame.new(Vector3.new(0, 3600, 0) + vector),
			Material = Enum.Material.Neon,
			Color = color or result3,
		})
	end
	wall(Vector3.new(400, 2, 400), Vector3.new(0, -14, 0), fromRGB(6, 3, 14))
	wall(Vector3.new(400, 300, 2), Vector3.new(0, 40, -90))
	wall(Vector3.new(2, 300, 400), Vector3.new(-150, 40, 0))
	wall(Vector3.new(2, 300, 400), Vector3.new(150, 40, 0))
	wall(Vector3.new(400, 2, 400), Vector3.new(0, 140, 0))
	wall(Vector3.new(400, 300, 2), Vector3.new(0, 40, 160))

	local part2 = part(state, {
		Size = Vector3.new(120, 120, 0.2),
		CFrame = CFrame.new(Vector3.new(0, 3606, -88)),
		Transparency = 1,
	})
	local sg = new("SurfaceGui", {
		Face = Enum.NormalId.Front, LightInfluence = 0, Brightness = 2.2, PixelsPerStud = 8, AlwaysOnTop = false,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	}, part2)
	sg.Face = Enum.NormalId.Back
	local function img(image: string, value: number, imageColor: Color3, imageTransparency: number, zIndex: number)
		return new("ImageLabel", {
			BackgroundTransparency = 1, Image = image, ImageColor3 = imageColor, ImageTransparency = imageTransparency, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(value, value), ZIndex = zIndex,
		}, sg)
	end
	local glow2 = img(glow, 1.1, fromRGB(110, 40, 220), 0.15, 1)
	local rays1 = img(rays, 0.95, fromRGB(160, 80, 255), 0.35, 2)
	local rays2 = img(rays, 0.7, fromRGB(255, 140, 255), 0.55, 3)
	local core = img(glow, 0.42, fromRGB(6, 0, 16), 0, 4)
	local coreRim = img(glow, 0.5, fromRGB(200, 120, 255), 0.6, 3)

	local function ring(y: number, y2: number, count: number, color: Color3, transparency: number, z: number)
		local model = new("Model", { Name = "Ring" }, state.folder)
		local cframe = CFrame.new(Vector3.new(0, 3600, 0) + Vector3.new(0, 6, z))
		local x = 2 * math.pi * y / count * 1.08
		for i = 1, count do
			local rz = i / count * math.pi * 2
			local part3 = part(state, {
				Size = Vector3.new(x, y2, y2 * 0.5), Material = Enum.Material.Neon, Color =
					if i % 6 == 0 then color:Lerp(white, 0.5) else color,
				Transparency = transparency,
				CFrame = cframe * CFrame.Angles(0, 0, rz) * CFrame.new(0, y, 0),
			})
			part3.Parent = model
		end
		model.WorldPivot = cframe
		return model
	end
	local ring1 = ring(23, 1.3, 36, result4, 0.1, -86)
	local ringHole = ring(21.4, 0.35, 30, fromRGB(220, 160, 255), 0.35, -85.8)
	local ring2 = ring(15, 0.7, 28, color2, 0.3, -85)

	local part3 = part(state, { Size = Vector3.one, Transparency = 1, CFrame = CFrame.new(Vector3.new(0, 3606, -84)) })
	local attachment = new("Attachment", { Position = Vector3.zero }, part3)
	local pe = new("ParticleEmitter", {
		Texture = sparkle, Rate = 0, Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(4, 9),
		SpreadAngle = Vector2.new(180, 180), RotSpeed = NumberRange.new(-120, 120), LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(fromRGB(190, 110, 255), fromRGB(255, 150, 255)), Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.9),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0.2, 1),
		Acceleration = Vector3.new(0, 0, 3),
	}, attachment)
	local part4 = part(state, { Size = Vector3.one, Transparency = 1, CFrame = CFrame.new(Vector3.new(0, 3610, -30)) })
	local keyL = new(
		"PointLight",
		{ Color = fromRGB(170, 90, 255), Brightness = 0, Range = 60, Shadows = false },
		part4
	)
	local part5 = part(state, { Size = Vector3.one, Transparency = 1, CFrame = CFrame.new(Vector3.new(0, 3614, 34)) })
	new("PointLight", { Color = fromRGB(220, 210, 255), Brightness = 1.6, Range = 70, Shadows = false }, part5)
	state.portal = {
		glow = glow2,
		rays1 = rays1,
		rays2 = rays2,
		core = core,
		coreRim = coreRim,
		ring1 = ring1,
		ring2 = ring2,
		ringHole = ringHole,
		pe = pe,
		keyL = keyL,
		sg = sg,
	}

	local pivot = ring1:GetPivot()
	local ring2Pivot = ring2:GetPivot()
	local ringHolePivot = ringHole:GetPivot()
	local startTime = os.clock()
	table.insert(state.conns, RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime
		rays1.Rotation = elapsed * 22
		rays2.Rotation = -elapsed * 35
		ring1:PivotTo(pivot * CFrame.Angles(0, 0, elapsed * 0.5))
		ringHole:PivotTo(ringHolePivot * CFrame.Angles(0, 0, -elapsed * 0.3))
		ring2:PivotTo(ring2Pivot * CFrame.Angles(0, 0, -elapsed * 0.9))
		coreRim.ImageTransparency = math.sin(elapsed * 3) * 0.12 + 0.55

		local currentCamera = Workspace.CurrentCamera
		if currentCamera then
			local shake = state.shake
			state.shake = math.max(0, shake - 0.048)
			local vector3
			if shake > 0 and not reduced() then
				vector3 = Vector3.new(math.noise(elapsed * 23, 1) * shake, math.noise(elapsed * 23, 7) * shake, 0)
			else
				vector3 = Vector3.zero
			end
			currentCamera.CFrame = state.camCF * CFrame.new(vector3)
		end
	end))
	return state.portal
end

local function frameFor(state, vector: Vector3, p: number, p2: number, value: number?)
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local viewportSize = currentCamera.ViewportSize
	local clamped = math.max(0.3, viewportSize.X / math.max(1, viewportSize.Y))
	local angle = math.rad(currentCamera.FieldOfView) / 2
	local z = math.max(p2 / 2 / math.tan(angle), p / 2 / (math.tan(angle) * clamped)) * 1.18 * (value or 1)
	local position = vector + Vector3.new(0, p2 * 0.12, z)
	state.camCF = CFrame.lookAt(position, vector + Vector3.new(0, p2 * 0.04, 0))
end
local function glideCamera(state, cframe: CFrame, p: number)
	local camCF = state.camCF
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local alpha = math.clamp((os.clock() - startTime) / p, 0, 1)
		alpha = 1 - (1 - alpha) ^ 3
		state.camCF = camCF:Lerp(cframe, alpha)
		if alpha >= 1 then renderSteppedConnection:Disconnect() end
	end)
	table.insert(state.conns, renderSteppedConnection)
end

local ShopEggAssets = ReplicatedStorage:WaitForChild("ShopEggAssets", 10)
local function eggTemplate(): Instance?
	local rift_Egg = ShopEggAssets and ShopEggAssets:FindFirstChild("Rift_Egg")
	return if rift_Egg and rift_Egg:IsA("Model") then rift_Egg else nil
end
local function prep(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
		elseif descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("Sound") then
			descendant:Destroy()
		end
	end
end

local function fitHeight(instance, p: number)
	local _, size = instance:GetBoundingBox()
	if size.Y > 0 then instance:ScaleTo(instance:GetScale() * (p / size.Y)) end
	local _, size2 = instance:GetBoundingBox()
	return size2
end

local function placeCentre(instance, position: Vector3, ry: number)
	instance:PivotTo(CFrame.new(position) * CFrame.Angles(0, ry, 0))
	local boundingBox = instance:GetBoundingBox()
	instance:PivotTo(instance:GetPivot() + (position - boundingBox.Position))
end

local function makeEgg(state, h: number, flag: boolean)
	local instance = eggTemplate()
	if not instance then return nil end
	local clone = instance:Clone()
	prep(clone)
	clone.Parent = state.folder
	fitHeight(clone, h)
	local fissures = {}
	local base = {}
	for _, part2 in ipairs(clone:GetDescendants()) do
		if
			part2:IsA("BasePart")
			and (part2.Name:find("Fissures") or part2.Name:find("Runes") or part2.Name:find("Crystals"))
		then
			table.insert(fissures, part2)
			base[part2] = part2.Color
		end
	end
	local basePart = clone:FindFirstChildWhichIsA("BasePart", true)
	local light = new("PointLight", { Color = color2, Brightness = 0, Range = h * 2.2, Shadows = false }, basePart)
	local hl
	if flag then
		hl = new("Highlight", {
			FillTransparency = 1,
			OutlineColor = fromRGB(200, 120, 255),
			OutlineTransparency = 0.6,
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, clone)
	end
	return { model = clone, home = Vector3.zero, h = h, fissures = fissures, base = base, light = light, hl = hl }
end

local function crackLevel(data, index: number)
	local v
	if index >= 3 then
		v = fromRGB(255, 235, 255)
	elseif index >= 2 then
		v = fromRGB(255, 140, 255)
	else
		v = fromRGB(214, 110, 255)
	end
	for _, fissure in ipairs(data.fissures) do
		fissure.Color = (data.base[fissure] or result4):Lerp(v, math.clamp(index / 3, 0, 1))
	end
	data.light.Brightness = index * 1.3
	if data.hl then data.hl.OutlineTransparency = math.max(0, 0.6 - index * 0.2) end
end

local Pets = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Pets", 10)
local function makeCreature(state, childName: string, mon: number)
	local model = Pets and Pets:FindFirstChild(childName)
	if not model or not model:IsA("Model") then return nil end
	local clone = model:Clone()
	prep(clone)
	clone.Parent = state.folder
	fitHeight(clone, mon)
	return clone
end

local function infoBoard(state, adornee, id: string, xScale: number, compact: boolean)
	local result = PetConfig.Get(id)
	local rarity, textColor = rarityOf(id)
	local billboardGui = new("BillboardGui", {
		Size = UDim2.new(xScale, 0, xScale * (compact and 0.62 or 0.56), 0), StudsOffsetWorldSpace = Vector3.zero, AlwaysOnTop = true, LightInfluence = 0,
		ResetOnSpawn = false,
		Adornee = adornee,
	}, state.folder)
	local frame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, billboardGui)
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, frame)
	local function line(text: string, yScale: number, textColor: Color3, layoutOrder: number)
		local textLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Font = FredokaOne,
			Text = text,
			TextScaled = true,
			TextColor3 = textColor,
			Size = UDim2.fromScale(1, yScale),
			LayoutOrder = layoutOrder,
			TextTransparency = 1,
		}, frame)
		local uiStroke = new("UIStroke", { Color = color, Thickness = 2, Transparency = 1 }, textLabel)
		tween(textLabel, 0.25, { TextTransparency = 0 })
		tween(uiStroke, 0.25, { Transparency = 0 })
	end
	line(result and result.DisplayName or id, 0.3, white, 1)
	line(string.upper(rarity), 0.24, textColor, 2)
	if compact then
		line(("+%d%%  |  %s"):format(bonusesById[id] or 0, oneInText(id)), 0.22, fromRGB(150, 255, 140), 3)
	else
		line(("+%d%% INCOME BONUS"):format(bonusesById[id] or 0), 0.2, fromRGB(150, 255, 140), 3)
		line(("%s  (%s)"):format(oneInText(id), pctText(id)), 0.2, fromRGB(220, 205, 255), 4)
	end
	return billboardGui
end

local function hatchBurst(state, position: Vector3, egg: number, color: Color3, flag: boolean)
	local part2 = part(state, {
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * egg * 0.5,
		CFrame = CFrame.new(position),
		Material = Enum.Material.Neon,
		Color = color:Lerp(white, 0.75),
		Transparency = 0.15,
	})
	tween(part2, if flag then 0.32 else 0.22, { Size = Vector3.one * egg * (flag and 2.1 or 1.5), Transparency = 1 })
	local part3 = part(state, { Size = Vector3.one, Transparency = 1, CFrame = CFrame.new(position) })
	local pointLight = new("PointLight", {
		Color = color:Lerp(white, 0.3),
		Brightness = if flag then 8 else 4,
		Range = egg * 4,
		Shadows = false,
	}, part3)
	tween(pointLight, 0.6, { Brightness = 0 })
	task.delay(0.65, function() part3:Destroy() end)
	task.delay(0.6, function() part2:Destroy() end)
	local part4 = part(state, {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.15, egg * 0.6, egg * 0.6),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Neon,
		Color = color,
		Transparency = 0.1,
	})
	tween(part4, 0.5, { Size = Vector3.new(0.15, egg * 4, egg * 4), Transparency = 1 })
	task.delay(0.55, function() part4:Destroy() end)

	local count = if flag then 10 else 6
	for i = 1, count do
		local unit = Vector3.new(
			math.cos(i / count * math.pi * 2),
			0.6 + math.random() * 0.6,
			math.sin(i / count * math.pi * 2) * 0.5 + 0.4
		).Unit
		local part5 = part(state, {
			Size = Vector3.new(0.14, 0.32, 0.08) * egg, CFrame = CFrame.new(position)
				* CFrame.Angles(math.random() * 6, math.random() * 6, 0),
			Material = Enum.Material.Neon, Color = if i % 2 == 0 then result4 else fromRGB(30, 16, 54),
		})
		tween(part5, 0.6, {
			CFrame = CFrame.new(position + unit * egg * 1.6 - Vector3.new(0, egg * 0.5, 0))
				* CFrame.Angles(math.random() * 6, math.random() * 6, 0),
			Transparency = 1,
		})
		task.delay(0.65, function() part5:Destroy() end)
	end
	local part5 = part(state, { Size = Vector3.one, Transparency = 1, CFrame = CFrame.new(position) })
	local particleEmitter = new("ParticleEmitter", {
		Texture = sparkle, Rate = 0, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(egg * 1.5, egg * 3.2), SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(color:Lerp(white, 0.4), color), Drag = 3,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, egg * 0.25), NumberSequenceKeypoint.new(1, 0) }),
	}, part5)
	particleEmitter:Emit(if flag then 28 else 12)
	task.delay(1.3, function() part5:Destroy() end)
end

local function pillar(state, home: Vector3, p: number, color: Color3)
	local part2 = part(state, {
		Shape = Enum.PartType.Cylinder, Size = Vector3.new(80, p * 0.2, p * 0.2), CFrame = CFrame.new(home + Vector3.new(0, 30, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Neon, Color = color, Transparency = 0.2,
	})
	tween(part2, 0.25, { Size = Vector3.new(80, p * 1.1, p * 1.1) })
	task.delay(0.35, function()
		if part2.Parent then
			tween(part2, 1.1, { Size = Vector3.new(80, p * 0.5, p * 0.5), Transparency = 0.75 })
		end
	end)
	return part2
end

local config = {
	x1 = {
		per = 1,
		egg = 5,
		mon = 8.5,
		sp = 0,
		board = 9,
		compact = false,
		intro = 0.7,
		emerge = 0.8,
		shake = 1.3,
		step = 0,
		show = 1.7,
	},
	x3 = {
		per = 3,
		egg = 4,
		mon = 6.5,
		sp = 8.5,
		board = 7.2,
		compact = false,
		intro = 0.7,
		emerge = 0.8,
		shake = 1.35,
		step = 0.2,
		show = 1.9,
	},
	w5 = {
		per = 5,
		egg = 3.2,
		mon = 5,
		sp = 6.6,
		board = 6.2,
		compact = false,
		intro = 0.6,
		emerge = 0.6,
		shake = 1.05,
		step = 0.1,
		show = 1.45,
	},
	w10 = {
		per = 10,
		egg = 2.6,
		mon = 4,
		sp = 5.8,
		board = 5.4,
		compact = true,
		intro = 0.5,
		emerge = 0.42,
		shake = 0.75,
		step = 0.04,
		show = 1,
	},
}
local function specFor(len: number)
	if len <= 1 then
		return config.x1
	elseif len <= 3 then
		return config.x3
	elseif len <= 10 then
		return config.w5
	end
	return config.w10
end
local function isChase(item: string): boolean
	return chanceOf(item) <= 4
end

local function wait(state, duration: number)
	local startTime = os.clock()
	while os.clock() - startTime < duration do
		if not state.alive then return false end
		task.wait()
	end
	return state.alive
end

local function runWave(state, list, data, p: number, len: number, p2): boolean
	local len2 = #list
	local v = if len2 > 5 then 2 else 1
	local rounded = math.ceil(len2 / v)
	local product = data.board * (data.compact and 0.62 or 0.56)
	local v2 = data.mon + product + 1.2

	local homes = {}
	for i = 1, len2 do
		local rounded2 = math.ceil(i / rounded)
		local difference = i - (rounded2 - 1) * rounded
		local min = math.min(rounded, len2 - (rounded2 - 1) * rounded)
		local x = (difference - (min + 1) / 2) * data.sp
		local y = if v == 2 then (if rounded2 == 1 then v2 / 2 else -v2 / 2) else 0
		homes[i] = Vector3.new(0, 3604, -10) + Vector3.new(x, y, 0)
	end
	local sum = (rounded - 1) * data.sp + data.mon * 1.5
	local sum2 = v * v2 + data.mon * 0.4
	frameFor(state, Vector3.new(0, 3604, -10) + Vector3.new(0, product * 0.35, 0), sum, sum2)
	local camCF = state.camCF
	frameFor(state, Vector3.new(0, 3604, -10) + Vector3.new(0, product * 0.35, 0), sum, sum2, 1.12)
	glideCamera(state, camCF, data.emerge + data.shake)
	if state.waveLabel then
		state.waveLabel.Text = if len > 1 then ("WAVE %d / %d"):format(p, len) else ""
	end

	local instances = {}
	local list2 = {}

	for i = 1, len2 do
		local egg = makeEgg(state, data.egg, len2 <= 10)
		if egg then
			egg.home = homes[i]
			placeCentre(egg.model, Vector3.new(0, 3606, -80), 0)
			table.insert(list2, egg)
			table.insert(instances, egg.model)
		else
			table.insert(list2, false)
		end
	end
	local portal = state.portal
	tween(portal.keyL, 0.4, { Brightness = 2.2 })
	portal.pe.Rate = if len2 >= 10 then 20 else 32
	sfx("Whoosh", 0.6, p * 0.03 + 0.95)

	local startTime = os.clock()
	local v3 = 0
	local flag = true
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not flag then return end
		local elapsed = os.clock() - startTime
		for i, item in ipairs(list2) do
			if item and item.model.Parent then
				local clamped = math.clamp((elapsed - (i - 1) * 0.035) / data.emerge, 0, 1)
				local alpha = 1 - (1 - clamped) ^ 3
				local sum = Vector3.new(0, 3606, -80):Lerp(item.home, alpha)
					+ Vector3.new(
						0,
						math.sin(elapsed * 2.2 + i) * 0.15 * data.egg + math.sin(alpha * math.pi) * data.egg * 0.8,
						0
					)
				local product = v3 * (0.6 + 0.4 * math.noise(i * 3.1, elapsed * 9))
				local cframe = CFrame.Angles(
					math.sin(elapsed * 37 + i) * product * 0.35,
					(1 - alpha) * 6 + math.sin(elapsed * 0.9 + i) * 0.25,
					math.cos(elapsed * 41 + i * 2) * product * 0.35
				)
				local vector3 = Vector3.new(math.noise(elapsed * 30, i) * product * 0.25 * data.egg, 0, 0)
				item.model:PivotTo(CFrame.new(sum + vector3) * cframe)
			end
		end
	end)
	table.insert(state.conns, renderSteppedConnection)
	if not wait(state, data.emerge) then return false end

	sfx("Charge", 0.55, 1)
	local list3 = { 0.3, 0.62, 0.9 }
	local startTime2 = os.clock()
	local index = 1
	while os.clock() - startTime2 < data.shake do
		if not state.alive then return false end
		local progress = (os.clock() - startTime2) / data.shake
		v3 = 0.15 + progress * progress * 0.85
		if index <= 3 and progress >= list3[index] then
			for _, item in ipairs(list2) do
				if item then crackLevel(item, index) end
			end
			sfx("Crack" .. index, 0.75, (index - 1) * 0.05 + 1)
			state.shake = math.max(state.shake, index * 0.08)
			index += 1
		end
		task.wait()
	end

	local list4 = {}
	for i = 1, len2 do
		list4[i] = i
	end
	table.sort(list4, function(a, b): boolean
		local chance = chanceOf(list[a])
		local chance2 = chanceOf(list[b])
		if chance ~= chance2 then return chance > chance2 end
		return a < b
	end)
	local v4 = isChase(list[list4[len2]]) and p2.n > 0
	if v4 then p2.n -= 1 end
	local list5 = {}
	for i, item in ipairs(list4) do
		if not state.alive then return false end
		local item2 = list2[item]
		local id = list[item]
		local rarity, color = rarityOf(id)
		local flag2 = i == len2
		local position = if item2 then item2.model:GetPivot().Position else homes[item]
		if item2 then item2.model:Destroy() end
		hatchBurst(state, position, data.egg, color, flag2 and (len2 <= 3 or v4))
		if len2 <= 3 or i % 2 == 1 or flag2 then
			sfx("Burst", if len2 <= 3 then 0.8 else 0.45, 0.9 + math.random() * 0.2)
		end
		local creature = makeCreature(state, id, data.mon)
		if creature then
			placeCentre(creature, homes[item] + Vector3.new(0, data.mon * 0.08, 0), math.pi)
			table.insert(instances, creature)
			local anchor = part(state, {
				Size = Vector3.new(0.2, 0.2, 0.2),
				Transparency = 1,
				CFrame = CFrame.new(homes[item] + Vector3.new(0, data.mon * 0.58 + product * 0.5, 0)),
			})
			table.insert(instances, anchor)
			table.insert(list5, { m = creature, id = id, anchor = anchor, base = creature:GetPivot() })
		end
		if flag2 then
			sfx("Hatch", 0.7, 1)
			if rarity == "Divine" then
				sfx("Divine", 0.8)
				sfx("Choir", 0.5)
				table.insert(instances, pillar(state, homes[item], data.mon, fromRGB(255, 220, 120)))
				state.shake = if v4 then 0.9 else 0.5
			elseif rarity == "Secret" then
				sfx("Secret", 0.7)
				if len2 <= 3 then
					table.insert(instances, pillar(state, homes[item], data.mon * 0.8, fromRGB(235, 235, 255)))
				end
				state.shake = 0.4
			else
				if len2 <= 3 then sfx("Mythic", 0.55) end
				state.shake = 0.3
			end
			if v4 then
				glideCamera(
					state,
					CFrame.lookAt(
						state.camCF.Position:Lerp(homes[item] + Vector3.new(0, data.mon * 0.4, 0), 0.35),
						homes[item] + Vector3.new(0, data.mon * 0.2, 0)
					),
					0.6
				)
			end
		else
			state.shake = math.max(state.shake, 0.12)
		end
		if data.step > 0 and not flag2 and not wait(state, data.step) then return false end
	end
	flag = false
	renderSteppedConnection:Disconnect()
	portal.pe.Rate = 8
	tween(portal.keyL, 0.6, { Brightness = 0.9 })

	for _, item in ipairs(list5) do
		table.insert(instances, infoBoard(state, item.anchor, item.id, data.board, data.compact))
	end
	local startTime3 = os.clock()
	local renderSteppedConnection2 = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - startTime3
		for i, item in ipairs(list5) do
			if item.m.Parent then
				item.m:PivotTo(
					item.base
						* CFrame.new(0, math.sin(elapsed * 1.6 + i) * 0.06 * data.mon, 0)
						* CFrame.Angles(0, math.sin(elapsed * 0.8 + i) * 0.35, 0)
				)
			end
		end
	end)
	table.insert(state.conns, renderSteppedConnection2)
	local duration = data.show + (if v4 then len2 <= 3 and 0.6 or 0.35 else 0)
	if not wait(state, duration) then return false end
	renderSteppedConnection2:Disconnect()
	if p < len then
		for _, instance in ipairs(instances) do
			if instance.Parent then instance:Destroy() end
		end
	end
	return true
end

local function label(parent, text: string, textSize: number, options)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FredokaOne,
		Text = text,
		TextSize = textSize,
		TextColor3 = white,
		TextWrapped = true,
	})
	new("UIStroke", { Thickness = math.max(1.2, textSize / 11), Color = color }, textLabel)
	for k, option in pairs(options or {}) do
		textLabel[k] = option
	end
	textLabel.Parent = parent
	return textLabel
end

local flag = false
local function showResults(list, text: string, callback)
	flag = true
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local riftResultsGui = playerGui:FindFirstChild("RiftResultsGui")
	if riftResultsGui then riftResultsGui:Destroy() end
	local screenGui = new("ScreenGui", {
		Name = "RiftResultsGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 62,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = fromRGB(6, 2, 14),
		BackgroundTransparency = 0.25,
	}, screenGui)

	local byChildName = {}
	local childNames = {}
	for _, childName in ipairs(list) do
		if not byChildName[childName] then
			byChildName[childName] = 0
			table.insert(childNames, childName)
		end
		byChildName[childName] += 1
	end
	table.sort(childNames, function(a, b): boolean
		local chance = chanceOf(a)
		local chance2 = chanceOf(b)
		if chance ~= chance2 then return chance < chance2 end
		return a < b
	end)
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local min = math.min(#childNames, if vector.X < vector.Y then 2 else 3)
	local rounded = math.ceil(#childNames / math.max(1, min))

	local xOffset = math.max(560, min * 210 + (min - 1) * 14 + 48)
	local yOffset = rounded * 262 + 118 + (rounded - 1) * 14 + 104
	local frame = new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(xOffset, yOffset),
		BackgroundColor3 = white,
	}, screenGui)
	new("UICorner", { CornerRadius = UDim.new(0, 18) }, frame)
	new("UIStroke", { Thickness = 4.5, Color = color }, frame)
	local items = { Rotation = 90, Color = ColorSequence.new(fromRGB(62, 30, 112), fromRGB(20, 8, 40)) }
	new("UIGradient", items, frame)
	new("UIScale", {
		Scale = math.clamp(
			math.min((vector.X - 16) / xOffset, (vector.Y - GuiService.TopbarInset.Height - 16) / yOffset),
			0.35,
			1.15
		),
	}, frame)
	local uiScale = new("UIScale", { Scale = if reduced() then 1 else 0.82 }, new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, frame))
	tween(uiScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	local parent = uiScale.Parent
	local textLabel = label(parent, "RIFT EGG RESULTS", 40, {
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 46),
	})
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 236, 150), fromRGB(255, 176, 40)) },
		textLabel
	)
	label(parent, text, 18, {
		Position = UDim2.fromOffset(20, 62),
		Size = UDim2.new(1, -40, 0, 22),
		TextColor3 = fromRGB(220, 205, 255),
	})
	label(parent, "Every creature is in your backpack and LOCKED (it can't be sold by accident).", 15, {
		Position = UDim2.fromOffset(20, 86),
		Size = UDim2.new(1, -40, 0, 20),
		TextColor3 = fromRGB(190, 176, 226),
	})
	local frame2 = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 118),
		Size = UDim2.new(1, -48, 0, rounded * 262 + (rounded - 1) * 14),
	}, parent)
	new("UIGridLayout", {
		CellSize = UDim2.fromOffset(210, 262),
		CellPadding = UDim2.fromOffset(14, 14),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, frame2)
	for layoutOrder, childName in ipairs(childNames) do
		local result = PetConfig.Get(childName)
		local rarity, textColor = rarityOf(childName)
		local flag2 = layoutOrder == 1
		local frame3 = new("Frame", { BackgroundColor3 = white, LayoutOrder = layoutOrder }, frame2)
		new("UICorner", { CornerRadius = UDim.new(0, 14) }, frame3)
		new(
			"UIStroke",
			{ Thickness = if flag2 then 4 else 3, Color = if flag2 then fromRGB(255, 214, 90) else color },
			frame3
		)
		new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(textColor:Lerp(white, 0.1):Lerp(fromRGB(40, 20, 70), 0.35), fromRGB(22, 10, 42)),
		}, frame3)
		if flag2 then
			local imageLabel = new("ImageLabel", {
				BackgroundTransparency = 1, Image = rays, ImageColor3 = fromRGB(255, 220, 120), ImageTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0, 92), Size = UDim2.fromOffset(240, 240),
				ZIndex = 1,
			}, frame3)
			task.spawn(function()
				while imageLabel.Parent do
					imageLabel.Rotation += 0.6
					task.wait()
				end
			end)
			local frame4 = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.fromOffset(104, 26),
				BackgroundColor3 = white,
				ZIndex = 6,
			}, frame3)
			new("UICorner", { CornerRadius = UDim.new(0, 13) }, frame4)
			new("UIStroke", { Thickness = 2.4, Color = color }, frame4)
			new(
				"UIGradient",
				{ Rotation = 90, Color = ColorSequence.new(fromRGB(255, 236, 120), fromRGB(240, 150, 30)) },
				frame4
			)
			label(frame4, "RAREST!", 16, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
		end

		local viewportFrame = new("ViewportFrame", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 10), Size = UDim2.new(1, -16, 0, 150), ZIndex = 2,
			Ambient = fromRGB(150, 140, 175), LightColor = fromRGB(255, 240, 255),
			LightDirection = Vector3.new(-0.4, -1, -0.6),
		}, frame3)
		local model = Pets and Pets:FindFirstChild(childName)
		if model and model:IsA("Model") then
			local clone = model:Clone()
			for _, descendant in ipairs(clone:GetDescendants()) do
				if
					descendant:IsA("Script")
					or descendant:IsA("LocalScript")
					or descendant:IsA("Sound")
					or descendant:IsA("ParticleEmitter")
					or descendant:IsA("BillboardGui")
				then
					descendant:Destroy()
				end
			end
			clone:PivotTo(CFrame.Angles(0, math.rad(200), 0))
			clone.Parent = viewportFrame
			local cframe, size = clone:GetBoundingBox()
			local currentCamera2 = new("Camera", { FieldOfView = 30 }, viewportFrame)
			viewportFrame.CurrentCamera = currentCamera2
			local v = math.max(size.X, size.Z) * 0.5
			local v2 = size.Y * 0.53 / 0.2679491924311227
			currentCamera2.CFrame = CFrame.lookAt(
				cframe.Position + Vector3.new(0, size.Y * 0.04, v2 + v * 0.5),
				cframe.Position
			)
		end

		if byChildName[childName] > 1 then
			local frame4 = new("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 8),
				Size = UDim2.fromOffset(58, 32),
				BackgroundColor3 = white,
				ZIndex = 6,
			}, frame3)
			new("UICorner", { CornerRadius = UDim.new(0, 10) }, frame4)
			new("UIStroke", { Thickness = 2.4, Color = color }, frame4)
			new(
				"UIGradient",
				{ Rotation = 90, Color = ColorSequence.new(fromRGB(150, 255, 96), fromRGB(40, 168, 44)) },
				frame4
			)
			label(frame4, "x" .. byChildName[childName], 22, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
		end
		label(frame3, result and result.DisplayName or childName, 20, {
			Position = UDim2.fromOffset(6, 160),
			Size = UDim2.new(1, -12, 0, 24),
			ZIndex = 3,
			TextScaled = true,
		})
		label(frame3, string.upper(rarity), 17, {
			Position = UDim2.fromOffset(6, 184),
			Size = UDim2.new(1, -12, 0, 20),
			TextColor3 = textColor,
			ZIndex = 3,
		})
		label(frame3, ("+%d%% INCOME BONUS"):format(bonusesById[childName] or 0), 16, {
			Position = UDim2.fromOffset(6, 206),
			Size = UDim2.new(1, -12, 0, 20),
			TextColor3 = fromRGB(150, 255, 140),
			ZIndex = 3,
		})
		label(frame3, ("%s  (%s)"):format(oneInText(childName), pctText(childName)), 15, {
			Position = UDim2.fromOffset(6, 228),
			Size = UDim2.new(1, -12, 0, 20),
			TextColor3 = fromRGB(214, 200, 250),
			ZIndex = 3,
		})
	end
	local done = false
	local function close()
		if done then return end
		done = true
		flag = false
		screenGui:Destroy()
		callback()
	end
	UIKit.Button(parent, {
		name = "Continue", text = "CONTINUE", colors = UIKit.C.Green, size = UDim2.fromOffset(260, 62), anchor = Vector2.new(0.5, 1),
		position = UDim2.new(0.5, 0, 1, -18), z = 5, onClick = close,
	})
	screenGui.Parent = playerGui
	sfx("Results", 0.6)
end

local isBusy = false
local list = {}
local token = 0
local v

local function cleanup(state)
	state.alive = false
	for _, conn in ipairs(state.conns) do
		conn:Disconnect()
	end
	table.clear(state.conns)
	if state.folder then state.folder:Destroy() end
	if state.gui then state.gui:Destroy() end
	stopSounds(0.4)

	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		if v then
			currentCamera.FieldOfView = v.fov
			currentCamera.CFrame = v.cf
		end
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then currentCamera.CameraSubject = humanoid end
		currentCamera.CameraType = Enum.CameraType.Custom
	end
	v = nil
end

local function sequence(state, list)
	local data = specFor(#list)
	local list2 = {}
	if #list <= 3 then
		list2[1] = list
	else
		for i = 1, #list, data.per do
			local list3 = {}
			for j = i, math.min(#list, i + data.per - 1) do
				table.insert(list3, list[j])
			end
			table.insert(list2, list3)
		end
	end
	local scene = buildScene(state)
	frameFor(state, Vector3.new(0, 3606, -40), 70, 50)

	sfx("Open", 0.75)
	sfx("Hum", 0.4)
	scene.glow.ImageTransparency = 1
	scene.rays1.ImageTransparency = 1
	scene.rays2.ImageTransparency = 1
	tween(scene.glow, data.intro, { ImageTransparency = 0.15 })
	tween(scene.rays1, data.intro, { ImageTransparency = 0.35 })
	tween(scene.rays2, data.intro, { ImageTransparency = 0.55 })
	state.shake = 0.35
	if not wait(state, data.intro) then return end
	local v = { n = if #list >= 50 then 2 else 99 }
	for i, item in ipairs(list2) do
		if not runWave(state, item, data, i, #list2, v) then return end
	end
end

local function openingGui(state, p: number)
	local gui = new("ScreenGui", {
		Name = "RiftOpeningGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 61,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1280, 720)
	local scale = math.clamp(math.min(vector.X / 1280, vector.Y / 720), 0.6, 1.2)
	local frame = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, GuiService.TopbarInset.Height + 6),
		Size = UDim2.fromOffset(600, 80),
	}, gui)
	new("UIScale", { Scale = scale }, frame)
	state.titleLabel = label(frame, ("RIFT EGG x%d"):format(p), 40, { Size = UDim2.new(1, 0, 0, 46) })
	new(
		"UIGradient",
		{ Rotation = 90, Color = ColorSequence.new(fromRGB(236, 200, 255), fromRGB(170, 90, 255)) },
		state.titleLabel
	)
	state.waveLabel = label(frame, "", 22, {
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 0, 28),
		TextColor3 = fromRGB(220, 205, 255),
	})
	local frame2 = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(190, 64),
	}, gui)
	new("UIScale", { Scale = math.max(0.8, scale) }, frame2)
	UIKit.Button(frame2, {
		name = "Skip",
		text = "SKIP",
		colors = UIKit.C.Purple,
		size = UDim2.fromOffset(180, 56),
		z = 5,
		onClick = function() state.alive = false end,
	})
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	state.gui = gui
end

local function runOne(data)
	isBusy = true
	hideHud()
	controls(false)
	if not data.resultsOnly and #data.ids > 0 then
		token += 1
		local folder = new("Folder", { Name = "RiftOpeningScene" }, Workspace)
		local state = {
			folder = folder,
			alive = true,
			token = token,
			conns = {},
			center = Vector3.new(0, 3600, 0),
			camCF = CFrame.new(Vector3.new(0, 3606, 60)),
			shake = 0,
			portal = {},
		}
		local currentCamera = Workspace.CurrentCamera
		if currentCamera then
			v = {
				typ = currentCamera.CameraType,
				cf = currentCamera.CFrame,
				fov = currentCamera.FieldOfView,
				subject = currentCamera.CameraSubject,
			}
			currentCamera.CameraType = Enum.CameraType.Scriptable
			currentCamera.FieldOfView = 50
		end
		local success, result = pcall(openingGui, state, #data.ids)
		if not success then warn("[RiftOpening] gui", result) end
		local success2, result5 = pcall(sequence, state, data.ids)
		if not success2 then warn("[RiftOpening] opening failed, showing results", result5) end
		cleanup(state)
	end

	local done = false
	local success, result = pcall(showResults, data.ids, data.title, function() done = true end)
	if success and data.onResults then pcall(data.onResults) end
	if not success then
		warn("[RiftOpening] results failed", result)
		done = true
	end
	while not done do
		task.wait(0.1)
	end
	controls(true)
	restoreHud()
	isBusy = false
	pcall(data.onDone)
	local v2 = table.remove(list, 1)
	if v2 then task.spawn(runOne, v2) end
end

function RiftOpening.Play(ids, title: string?, onDone, onResults)
	local v = {
		ids = ids,
		title = title or ("%d Rift Egg%s opened"):format(#ids, #ids == 1 and "" or "s"),
		onDone = onDone or function() end,
		resultsOnly = false,
		onResults = onResults,
	}
	if isBusy then
		table.insert(list, v)
	else
		task.spawn(runOne, v)
	end
end

function RiftOpening.ShowResults(ids, title: string?, onDone)
	local v = {
		ids = ids,
		title = title or "Your unseen Rift Egg rewards",
		onDone = onDone or function() end,
		resultsOnly = true,
	}
	if isBusy then
		table.insert(list, v)
	else
		task.spawn(runOne, v)
	end
end
function RiftOpening.IsBusy()
	return isBusy
end

return RiftOpening