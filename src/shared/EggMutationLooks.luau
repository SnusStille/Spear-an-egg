local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local EncounterVfxAssets = require(script.Parent:WaitForChild("EncounterVfxAssets"))

local EggMutationLooks = {}

local v = false
task.spawn(function()
	local ContentProvider = game:GetService("ContentProvider")
	local decals = {}
	local flag = true
	for _, texture in pairs(EncounterVfxAssets) do
		local decal = Instance.new("Decal")
		decal.Texture = texture
		table.insert(decals, decal)
	end
	for _ = 1, 3 do
		flag = true
		pcall(function()
			ContentProvider:PreloadAsync(decals, function(_, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then flag = false end
			end)
		end)
		if flag then
			break
		end
		task.wait(2)
	end
	v = flag
	if not flag then
		warn("[EggMutationLooks] custom VFX textures failed to load: particle layers stay off")
	end
end)

local function NS(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function CS(list): ColorSequence
	local colorSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], item[2]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function rainbow(saturation: number, value: number, value2: number?)
	local list = {}
	for i = 0, 6 do
		table.insert(list, { i / 6, Color3.fromHSV((i / 6 + (value2 or 0)) % 1, saturation, value) })
	end
	return CS(list)
end
local fromRGB = Color3.fromRGB

EggMutationLooks.Defs = {
	Normal = { scale = 1 },
	Golden = {
		scale = 1.28,
		tint = { Shell = fromRGB(255, 200, 64), Trim = fromRGB(255, 238, 170), Decor = fromRGB(255, 178, 40) },
		material = Enum.Material.Metal, reflectance = 0.1,
		light = { color = fromRGB(255, 186, 80), brightness = 0.9, range = 9 },
		rim = fromRGB(255, 222, 130), fill = fromRGB(255, 196, 60), fillAlpha = 0.42, power = 1.05,
		surge = { 2.4, 3.6 }, dark = fromRGB(70, 30, 4),
		ground = { ring = fromRGB(255, 196, 80), glow = fromRGB(255, 150, 40), ringA = 0.75 },
		label = fromRGB(255, 214, 90),
	},
	Chrome = {
		scale = 1.28,
		tint = { Shell = fromRGB(214, 224, 238), Trim = fromRGB(246, 250, 255), Decor = fromRGB(170, 186, 210) },
		material = Enum.Material.Foil, reflectance = 0.35,
		light = { color = fromRGB(205, 225, 255), brightness = 0.7, range = 8 },
		rim = fromRGB(235, 244, 255), fill = fromRGB(225, 235, 250), fillAlpha = 0.38, power = 1,
		surge = { 2.2, 3.2 }, dark = fromRGB(28, 38, 62),
		ground = { ring = fromRGB(220, 232, 255), glow = fromRGB(180, 200, 230), ringA = 0.6 },
		label = fromRGB(220, 234, 255),
	},
	Void = {
		scale = 1.32,

		tint = { Shell = fromRGB(96, 60, 160), Trim = fromRGB(200, 130, 255), Decor = fromRGB(58, 30, 104) },
		material = Enum.Material.SmoothPlastic, reflectance = 0,
		light = { color = fromRGB(150, 70, 255), brightness = 1.1, range = 9 },
		rim = fromRGB(186, 110, 255), fill = fromRGB(70, 24, 140), fillAlpha = 0.5, power = 1.12,
		surge = { 1.8, 3 },
		ground = { ring = fromRGB(170, 80, 255), glow = fromRGB(90, 30, 170), ringA = 0.8, shadow = 0.62 },
		label = fromRGB(196, 130, 255),
	},
	Rainbow = {
		scale = 1.34,
		tint = { Shell = fromRGB(255, 255, 255), Trim = fromRGB(255, 255, 255), Decor = fromRGB(255, 255, 255) },
		material = Enum.Material.SmoothPlastic, reflectance = 0.05, hueCycle = 0.06,

		light = { color = fromRGB(255, 255, 255), brightness = 0.8, range = 9 },
		rim = fromRGB(255, 255, 255), fill = fromRGB(255, 255, 255), fillAlpha = 0.38, power = 1.1,
		surge = { 2.3, 3.4 }, dark = fromRGB(44, 18, 66),
		ground = { ring = fromRGB(255, 255, 255), glow = fromRGB(255, 255, 255), ringA = 0.75, rainbow = true },
		label = fromRGB(255, 160, 230),
	},
	Astral = {
		scale = 1.4,
		tint = { Shell = fromRGB(110, 130, 255), Trim = fromRGB(215, 232, 255), Decor = fromRGB(186, 120, 255) },
		material = Enum.Material.SmoothPlastic, reflectance = 0.06,
		light = { color = fromRGB(120, 160, 255), brightness = 1.3, range = 10 },
		rim = fromRGB(170, 210, 255), fill = fromRGB(70, 90, 230), fillAlpha = 0.52, power = 1.35,

		ground = {
			ring = fromRGB(150, 200, 255),
			glow = fromRGB(120, 80, 255),
			ringA = 0.85,
			second = fromRGB(200, 140, 255),
		},
		label = fromRGB(150, 200, 255),
	},
}
EggMutationLooks.Order = { "Normal", "Golden", "Chrome", "Void", "Rainbow", "Astral" }

EggMutationLooks.SizeScale = { Normal = 1, Big = 1.3, Huge = 1.6, Giant = 1.9, Colossal = 2.2, Titan = 2.6 }

function EggMutationLooks.ScaleOf(a: string?, b: string?)
	local normal = EggMutationLooks.Defs[a or "Normal"] or EggMutationLooks.Defs.Normal
	return normal.scale * (EggMutationLooks.SizeScale[b or "Normal"] or 1)
end

function EggMutationLooks.IsSpecial(key: string?): boolean
	return key ~= nil and key ~= "Normal" and EggMutationLooks.Defs[key] ~= nil
end

local result
function EggMutationLooks.DisplayName(p: string?, key: string?)
	local isSpecial = EggMutationLooks.IsSpecial(p)
	local flag = key ~= nil and key ~= "Normal" and EggMutationLooks.SizeScale[key] ~= nil
	if not isSpecial and not flag then return nil end
	if result == nil then
		local success, result2 = pcall(function()
			return require(game:GetService("ReplicatedStorage").Shared.MutationConfig)
		end)
		result = if success then result2 else false
	end
	local v
	if isSpecial then
		v = p
		if result and result.VisualName then
			local success, result2 = pcall(result.VisualName, p)
			if success and type(result2) == "string" then v = result2 end
		end
	end
	if flag and v then return key .. " " .. v end
	return v or key
end

function EggMutationLooks.LabelColor(value: string?)
	local def = EggMutationLooks.Defs[value or "Normal"]
	return def and def.label
end

local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.LightInfluence = 0
	particleEmitter.LockedToPart = false
	particleEmitter.Rate = 0
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

function EggMutationLooks.Apply(adornee, value: string?, value2: number, y: number)
	local normal = EggMutationLooks.Defs[value or "Normal"] or EggMutationLooks.Defs.Normal
	local v2 = { def = normal, parts = {}, rate = {}, ups = {}, t = math.random() * 10, lastT = {} }
	if not EggMutationLooks.IsSpecial(value) then
		function v2:Update() end
		function v2:Destroy() end
		return v2
	end

	local clamped = math.max(0.6, y / 4)
	local random = Random.new()
	for _, part in ipairs(adornee:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(v2.parts, part)
			local color = normal.tint and normal.tint[part.Name]
			if color then part.Color = color end
			if normal.material then part.Material = normal.material end
			part.Reflectance = normal.reflectance or 0
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "EggLookFx_" .. tostring(value)
	folder.Parent = Workspace:FindFirstChild("Effects") or Workspace
	v2.folder = folder
	local function part(name: string, size: Vector3)
		local part2 = Instance.new("Part")
		part2.Name = name
		part2.Size = size
		part2.Transparency = 1
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Parent = folder
		return part2
	end
	local part2 = part("Anchor", Vector3.new(0.2, 0.2, 0.2))
	part2.CFrame = CFrame.identity
	local function att()
		local attachment = Instance.new("Attachment")
		attachment.Parent = part2
		return attachment
	end
	local function beam(attachment0, attachment1, items)
		local beam2 = Instance.new("Beam")
		beam2.Attachment0 = attachment0
		beam2.Attachment1 = attachment1
		beam2.FaceCamera = true
		beam2.LightInfluence = 0
		beam2.Segments = 16
		beam2.TextureMode = Enum.TextureMode.Stretch
		beam2.TextureLength = 1
		for k, item in pairs(items) do
			beam2[k] = item
		end
		beam2.Parent = part2
		return beam2
	end

	local function setT(p, p2: number, value: number?)
		p2 = math.clamp(math.floor(p2 * 40 + 0.5) / 40, 0, 1)
		local sum = p2 + (value or 0) * 10
		if v2.lastT[p] == sum then return end
		v2.lastT[p] = sum
		if value == 1 then
			p.Transparency = NS({ { 0, 1 }, { 0.25, p2 }, { 1, p2 } })
		elseif value == 2 then
			p.Transparency = NS({ { 0, p2 }, { 0.75, p2 }, { 1, 1 } })
		elseif value == 3 then
			p.Transparency = NS({ { 0, 1 }, { 0.2, p2 }, { 0.8, p2 }, { 1, 1 } })
		else
			p.Transparency = NumberSequence.new(p2)
		end
	end

	local function ring(count: number, items)
		local list = {}
		local beams = {}
		for i = 1, count do
			list[i] = att()
		end

		for i = 1, count do
			beams[i] = beam(list[i], list[i % count + 1], items)
		end
		local v = math.tan(math.pi / (count * 2)) * (4 / 3)
		local v3 = { beams = beams }
		function v3.Set(worldPoint: Vector3, vector: Vector3, vector_2: Vector3, value: number)
			local cross = vector:Cross(vector_2)
			for i = 1, count do
				local angle = (i - 1) / count * (2 * math.pi)
				local cos = math.cos(angle)
				local sin = math.sin(angle)
				list[i].CFrame = CFrame.fromMatrix(
					worldPoint + (vector * cos + vector_2 * sin) * value,
					vector_2 * cos - vector * sin,
					cross
				)
			end
			for _, beam2 in ipairs(beams) do
				beam2.CurveSize0 = v * value
				beam2.CurveSize1 = v * value
			end
		end
		return v3
	end

	local pivot = adornee:GetPivot()
	local cframe, size = adornee:GetBoundingBox()
	local localPoint = pivot:PointToObjectSpace(
		pivot.Position + Vector3.yAxis * (cframe.Position.Y - size.Y / 2 - pivot.Position.Y)
	)
	localPoint = Vector3.new(0, localPoint.Y, 0)
	local list = {}

	local canQueries = {}
	for _, part3 in ipairs(v2.parts) do
		canQueries[part3] = part3.CanQuery
		part3.CanQuery = true
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = v2.parts
	for i = 0, 10 do
		local product = y * (i * 0.96 / 10 + 0.02)
		local worldPoint = pivot:PointToWorldSpace(localPoint + Vector3.yAxis * product)
		local sum, count = 0, 0
		for j = 0, 5 do
			local angle = j / 6 * (2 * math.pi)
			local worldVector = pivot:VectorToWorldSpace(Vector3.new(math.cos(angle), 0, math.sin(angle)))
			local origin = worldPoint + worldVector * (value2 * 3 + 2)
			local raycastResult = Workspace:Raycast(origin, worldPoint - origin, raycastParams)
			if raycastResult then
				sum += (
					Vector3.new(raycastResult.Position.X, 0, raycastResult.Position.Z)
					- Vector3.new(worldPoint.X, 0, worldPoint.Z)
				).Magnitude
				count += 1
			end
		end
		local v3 = product / y * 2 - 1
		list[i] = if count > 0 then sum / count else value2 * math.sqrt(math.max(0, 1 - v3 * v3))
	end
	for part3, canQuery in pairs(canQueries) do
		if part3.Parent then part3.CanQuery = canQuery end
	end

	local function rAt(x: number)
		local v = math.clamp((x / y - 0.02) / 0.96, 0, 1) * 10
		local rounded = math.floor(v)
		if rounded >= 10 then return list[10] end
		return list[rounded] + (list[rounded + 1] - list[rounded]) * (v - rounded)
	end
	v2.rAt = rAt

	local function surf(angle: number, p: number, value: number?)
		local product = y * p
		return localPoint
			+ Vector3.yAxis * product
			+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * (rAt(product) * (1 + (value or 0.02)))
	end

	local part3 = part("Core", Vector3.new(value2 * 2, y, value2 * 2))
	v2.core = part3
	if normal.light then
		local pointLight = Instance.new("PointLight")
		pointLight.Color = normal.light.color
		pointLight.Range = normal.light.range * math.max(1, y / 5)
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = part3
		v2.light = pointLight
	end
	if normal.rim then
		local highlight = Instance.new("Highlight")
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 1
		highlight.OutlineColor = normal.rim
		if normal.fill then highlight.FillColor = normal.fill end
		highlight.Adornee = adornee
		highlight.Parent = adornee
		v2.rim = highlight
	end

	local ground = normal.ground
	local worldPoint = pivot:PointToWorldSpace(localPoint)
	local vector3 = Vector3.yAxis

	local filterDescendantsInstances = { adornee, folder }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	local effects = Workspace:FindFirstChild("Effects")
	if effects then table.insert(filterDescendantsInstances, effects) end
	local projectiles = Workspace:FindFirstChild("Projectiles")
	if projectiles then table.insert(filterDescendantsInstances, projectiles) end
	local raycastParams2 = RaycastParams.new()
	raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams2.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams2.IgnoreWater = true
	local raycastResult = Workspace:Raycast(worldPoint + Vector3.new(0, 1.5, 0), Vector3.new(0, -5, 0), raycastParams2)
	if raycastResult then
		worldPoint = raycastResult.Position
		vector3 = raycastResult.Normal
	end

	local x = value2 * 4.4
	local adornee2 = part("Ground", Vector3.new(x, 0.05, x))

	local v3 = Vector3.xAxis - vector3 * vector3.X
	if v3.Magnitude < 0.001 then v3 = Vector3.zAxis end
	adornee2.CFrame = CFrame.fromMatrix(worldPoint + vector3 * 0.06, v3.Unit, vector3)

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 1.4
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 32
	surfaceGui.Adornee = adornee2
	surfaceGui.Parent = adornee2
	local function gimg(image: string, value: number, imageColor: Color3, zIndex: number)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = image
		imageLabel.ImageColor3 = imageColor
		imageLabel.ImageTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(value, value)
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = surfaceGui
		return imageLabel
	end
	local imageLabel = gimg(EncounterVfxAssets.Glow, 0.5, Color3.new(0, 0, 0), 1)
	local imageLabel2 = gimg(EncounterVfxAssets.Glow, 0.62, ground.glow, 2)
	local imageLabel3 = gimg(EncounterVfxAssets.Ring, 0.6, ground.ring, 3)
	local imageLabel4 = gimg(EncounterVfxAssets.Ring, 0.5, ground.ring, 4)
	local guiObject = if ground.second then gimg(EncounterVfxAssets.Ring, 0.72, ground.second, 3) else nil
	local list2
	if ground.rainbow then
		for _, parent in ipairs({ imageLabel3, imageLabel4 }) do
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Color = rainbow(0.55, 1)
			uiGradient.Parent = parent
			list2 = list2 or {}
			table.insert(list2, uiGradient)
		end
	end
	table.insert(v2.ups, function(p, _, p2)
		imageLabel.ImageTransparency = 1 - (ground.shadow or 0.5) * p2
		imageLabel2.ImageTransparency = 1 - 0.2 * p2 * (math.sin(p * 2.1) * 0.15 + 0.85)
		imageLabel3.ImageTransparency = 1 - ground.ringA * p2 * (math.sin(p * 2.6) * 0.18 + 0.82)
		local v = p % 1.7 / 1.7
		imageLabel4.Size = UDim2.fromScale(0.42 + 0.52 * v, 0.42 + 0.52 * v)
		imageLabel4.ImageTransparency = 1 - 0.5 * p2 * (1 - v) ^ 1.6
		if guiObject then
			local v4 = (p + 0.85) % 1.7 / 1.7
			guiObject.Size = UDim2.fromScale(0.5 + 0.42 * v4, 0.5 + 0.42 * v4)
			guiObject.ImageTransparency = 1 - 0.42 * p2 * (1 - v4) ^ 1.4
		end
		if list2 then
			for _, item in ipairs(list2) do
				item.Rotation = p * 40 % 360
			end
		end
	end)
	part("Base", Vector3.new(value2 * 1.7, 0.1, value2 * 1.7)).CFrame = CFrame.new(worldPoint + Vector3.new(0, 0.15, 0))

	local function sweep(p, width: number, max: number, p2: number, color)
		local ring2 = ring(4, {
			Texture = EncounterVfxAssets.Line, Width0 = width, Width1 = width, LightEmission = 1, Brightness = 2.2,
			Color = color or ColorSequence.new(p), Segments = 12, ZOffset = 0.2,
		})
		local number = random:NextNumber(0, max)
		table.insert(v2.ups, function(p, _, p3, cframe)
			local ratio = (p + number) % max / max
			local v = ratio / 0.55
			if v >= 1 then
				for _, beam2 in ipairs(ring2.beams) do
					setT(beam2, 1)
				end
				return
			end
			local v4 = 0.05 + 0.9 * v
			local product = y * v4
			ring2.Set(
				cframe:PointToWorldSpace(localPoint + Vector3.yAxis * product),
				cframe.RightVector,
				cframe.LookVector,
				rAt(product) * 1.03 + 0.03
			)
			local remaining = 1 - p2 * p3 * math.sin(math.pi * v) ^ 0.8
			for _, beam2 in ipairs(ring2.beams) do
				setT(beam2, remaining)
			end
		end)
	end

	local function ribbons(count: number, p, width: number, p2: number, p3: number, p4: number)
		local list = {}
		for i = 1, count do
			local attachment = att()
			local attachment2 = att()
			local attachment3 = att()
			local clone = table.clone(p)
			clone.Width0 = width * 0.15
			clone.Width1 = width
			local clone2 = table.clone(p)
			clone2.Width0 = width
			clone2.Width1 = width * 0.15
			local beam2 = beam(attachment, attachment2, clone)
			local beam3 = beam(attachment2, attachment3, clone2)
			table.insert(list, {
				atts = { attachment, attachment2, attachment3 },
				b = { beam2, beam3 },
				ph = (i - 1) / count * (2 * math.pi),
				y0 = random:NextNumber(0.02, 0.12),
				y1 = random:NextNumber(0.85, 1.05),
			})
		end
		table.insert(v2.ups, function(p, _, p5, p6)
			for _, item in ipairs(list) do
				local sum = item.ph + p * p3
				local list3 = { y * item.y0, y * (item.y0 + item.y1) / 2, y * item.y1 }
				for i = 1, 3 do
					local angle = sum + (i - 1) * math.pi
					local item2 = list3[i]
					local product = math.max(rAt(math.min(item2, y * 0.98)), value2 * 0.35) * p4
					local position = localPoint
						+ Vector3.yAxis * item2
						+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * product
					local vector = Vector3.new(-math.sin(angle), 0, math.cos(angle)) * (product * (4 / 3))
						+ Vector3.yAxis * ((list3[3] - list3[1]) / 6)
					local cross = vector:Cross(Vector3.yAxis)
					if cross.Magnitude < 0.001 then cross = Vector3.xAxis end
					item.atts[i].CFrame = p6 * CFrame.fromMatrix(position, vector.Unit, cross.Unit:Cross(vector.Unit))
					if i < 3 then item.b[i].CurveSize0 = vector.Magnitude end
					if i > 1 then item.b[i - 1].CurveSize1 = vector.Magnitude end
				end
				setT(item.b[1], 1 - p2 * p5, 1)
				setT(item.b[2], 1 - p2 * p5, 2)
			end
		end)
	end

	local power = normal.power or 1
	local v4 = y / 6
	v2.pulsers, v2.surgers = {}, {}
	local part4 = part("AuraCenter", Vector3.new(0.2, 0.2, 0.2))
	local part5 = part("FlameBelt", Vector3.new(value2 * 1.85, y * 0.3, value2 * 1.85))

	local part6 = part("FlankL", Vector3.new(value2 * 0.45, y * 0.34, value2 * 0.45))
	local part7 = part("FlankR", Vector3.new(value2 * 0.45, y * 0.34, value2 * 0.45))
	local part8 = part("BackC", Vector3.new(value2 * 0.9, y * 0.2, value2 * 0.5))

	local part9 = part("FrontC", Vector3.new(value2 * 1.5, y * 0.16, value2 * 0.3))
	v2.flanks = { { part6, -1 }, { part7, 1 }, { part8, 0 }, { part9, 2 } }
	local parent = part("FlameInner", Vector3.new(value2 * 1.3, y * 0.22, value2 * 1.3))
	local part10 = part("Crown", Vector3.new(value2 * 1, y * 0.22, value2 * 1))
	local part11 = part("GroundDisc", Vector3.new(value2 * 2.6, 0.1, value2 * 2.6))
	part11.CFrame = CFrame.new(worldPoint + Vector3.new(0, 0.12, 0))

	v2.anchors = { { part4, 0.5 }, { part5, 0.2 }, { parent, 0.16 }, { part10, 0.8 } }
	local items = {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	}
	local facingCameraWorldUp = Enum.ParticleOrientation.FacingCameraWorldUp
	local function fx(parent, items2, p, p2, p3)
		if items2.flip then
			items2.flip = nil
			for k, item in pairs(items) do
				items2[k] = item
			end
		end
		local particleEmitter = emitter(parent, items2)
		v2.rate[particleEmitter] = p
		if p2 then table.insert(v2.pulsers, { e = particleEmitter, b = p2 }) end
		if p3 then table.insert(v2.surgers, { e = particleEmitter, n = p3 }) end
		return particleEmitter
	end

	local function aura(state)
		state.rate = math.min(state.rate, 2.1 / state.life)
		if state.le ~= 0 then
			state.alpha = math.max(state.alpha, if state.tex == EncounterVfxAssets.Glow then 0.9 else 0.5)
			state.bright *= 0.75
			state.le = 0.4
		end
		local product = y * state.size * (0.9 + 0.1 * power)
		return fx(part4, {
			Texture = state.tex or EncounterVfxAssets.Aura3, LockedToPart = true, Speed = NumberRange.new(0), LightEmission = state.le
				or 1,
			Brightness = state.bright, Color = state.color, ZOffset = -value2 * state.z,
			Size = NS({ { 0, product * 0.9 }, { 1, product * 1.08 } }),
			Transparency = NS({
				{ 0, 1 },
				{ 0.3, state.alpha },
				{ 0.7, state.alpha + (1 - state.alpha) * 0.2 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(state.life * 0.85, state.life * 1.15), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-state.spin, state.spin),
			Shape = Enum.ParticleEmitterShape.Box,
		}, state.rate, if state.le ~= 0 then state.bright else nil)
	end
	local function flames(data)
		local v = y * data.size * math.sqrt(power) * 1.25
		local min = (data.life or 0.85) * 1.1
		local v5 = (data.speed or 2.8) * v4 * 1.1
		local flag = data.parent == parent

		local lightEmission = if data.le == 0 then 0 elseif flag then 0.55 else 0.18
		local brightness = (data.bright or 2.4) * (flag and 0.75 or 0.5)
		local alpha = math.min(0.8, data.alpha)
		local list

		if data.parent then
			list = { if flag then part8 else data.parent }
		else
			list = { part6, part7, part8, part9 }
		end
		local list3 = { 0.36, 0.36, 0.26, 0.34 }
		local v6
		for i, parent2 in ipairs(list) do
			local product = data.rate * 1.05 * (#list == 1 and 1 or list3[i])
			local particleEmitter = fx(parent2, {
				flip = true, Texture = EncounterVfxAssets.Flame3, Orientation = facingCameraWorldUp, LightEmission = lightEmission,
				Brightness = brightness, Color = data.color, ZOffset =
					if parent2 == part9 then 0.15 else -value2 * (data.z or 0.95) * (parent2 == part8 and 1 or 0.55),
				Size = NS({ { 0, v * 0.55 }, { 0.3, v }, { 1, v * 0.85 } }),
				Transparency = if parent2 == part9
					then NS({
						{ 0, 1 },
						{ 0.12, math.min(0.9, alpha + 0.22) },
						{ 0.6, math.min(0.95, alpha + 0.32) },
						{ 1, 1 },
					})
					else NS({ { 0, 1 }, { 0.1, alpha }, { 0.72, alpha + (1 - alpha) * 0.3 }, { 1, 1 } }),
				Lifetime = NumberRange.new(min, min * 1.35), Speed = NumberRange.new(v5 * 0.8, v5 * 1.25), SpreadAngle = Vector2.new(10, 10),
				Acceleration = Vector3.new(0, v4 * 2.2, 0), Drag = 0.7, Rotation = NumberRange.new(-9, 9), RotSpeed = NumberRange.new(-14, 14),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
			}, product * power, if data.le ~= 0 then brightness else nil, math.ceil(product * 0.3))
			v6 = v6 or particleEmitter
		end
		return v6
	end
	local function flamesOLD(data)
		local product = y * data.size * math.sqrt(power)
		local life = data.life or 0.85
		local product2 = (data.speed or 2.8) * v4
		return fx(data.parent or part5, {
			flip = true, Texture = EncounterVfxAssets.Flame3, Orientation = facingCameraWorldUp, LightEmission = data.le
				or 0.9,
			Brightness = data.bright or 2.4, Color = data.color, ZOffset = -value2 * (data.z or 0.95),
			Size = NS({ { 0, product * 0.55 }, { 0.3, product }, { 1, product * 0.85 } }),
			Transparency = NS({
				{ 0, 1 },
				{ 0.1, data.alpha },
				{ 0.72, data.alpha + (1 - data.alpha) * 0.3 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(life, life * 1.35), Speed = NumberRange.new(product2 * 0.8, product2 * 1.25), SpreadAngle = Vector2.new(14, 14),
			Acceleration = Vector3.new(0, v4 * 2.2, 0), Drag = 0.7, Rotation = NumberRange.new(-9, 9), RotSpeed = NumberRange.new(-14, 14),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
		}, data.rate * power, if data.le ~= 0 then data.bright or 2.4 else nil, math.ceil(data.rate * 0.3))
	end
	local function escaping(color, p)
		return fx(part10, {
			flip = true, Texture = EncounterVfxAssets.Wisp3, Orientation = facingCameraWorldUp, LightEmission = 1, Brightness = 2.6, Color = color,
			ZOffset = -value2 * 0.45, Size = NS({ { 0, y * 0.34 }, { 1, y * 0.55 } }), Transparency = NS({
				{ 0, 1 },
				{ 0.12, 0.12 },
				{ 0.7, 0.3 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(1.2, 1.7), Speed = NumberRange.new(v4 * 3.2, v4 * 5.4), SpreadAngle = Vector2.new(24, 24), Drag = 0.9,
			Rotation = NumberRange.new(-14, 14), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			EmissionDirection = Enum.NormalId.Top,
		}, p * power, 2.6, 2)
	end
	local function sparkles(color, p, p2)
		return fx(part5, {
			Texture = EncounterVfxAssets.Star, LightEmission = 1, Brightness = 3.2, Color = color, ZOffset = 0.2,
			Size = NS({ { 0, 0 }, { 0.2, y * p2 }, { 1, 0 } }), Transparency = NS({ { 0, 0 }, { 1, 0.4 } }),
			Lifetime = NumberRange.new(1, 1.7), Speed = NumberRange.new(v4 * 2.4, v4 * 4.6), SpreadAngle = Vector2.new(30, 30), Acceleration = Vector3.new(0, 0.8, 0),
			Drag = 0.6,
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
		}, p * power, nil, 10)
	end
	local function motes(color, p)
		return fx(part3, {
			Texture = EncounterVfxAssets.Glow, LightEmission = 1, Brightness = 2.4, Color = color,
			Size = NS({ { 0, 0 }, { 0.3, y * 0.045 }, { 1, 0 } }), Lifetime = NumberRange.new(1, 1.5), Speed = NumberRange.new(0.6, 1.4), Acceleration = Vector3.new(0, 1.2, 0),
			SpreadAngle = Vector2.new(180, 180), Shape = Enum.ParticleEmitterShape.Sphere,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		}, p)
	end
	local function groundFlames(color, radius)
		return fx(part11, {
			flip = true, Texture = EncounterVfxAssets.Flame3, Orientation = facingCameraWorldUp, LightEmission = 0.9, Brightness = 2.2, Color = color,
			ZOffset = -0.3,
			Size = NS({ { 0, y * 0.1 }, { 0.35, y * 0.2 }, { 1, y * 0.13 } }), Transparency = NS({
				{ 0, 1 },
				{ 0.15, 0.3 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(0.45, 0.7), Speed = NumberRange.new(v4 * 1.2, v4 * 2), Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top,
		}, radius, 2.2, 4)
	end
	local function glints(p, p2, p3)
		return fx(part3, {
			Texture = EncounterVfxAssets.Star, LightEmission = 1, Brightness = 3.6, Color = ColorSequence.new(p), ZOffset = 0.3,
			Size = NS({ { 0, 0 }, { 0.35, y * p3 }, { 1, 0 } }), Lifetime = NumberRange.new(0.28, 0.42), Rotation = NumberRange.new(-12, 12),
			Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Speed = NumberRange.new(0),
		}, p2, nil, 3)
	end

	if normal.dark then
		aura({
			le = 0,
			color = ColorSequence.new(normal.dark),
			size = 1.75,
			alpha = 0.4,
			bright = 1,
			z = 1.6,
			rate = 1,
			life = 2.2,
			spin = 8,
		})
	end
	if value == "Golden" then
		aura({
			color = CS({ { 0, fromRGB(255, 246, 200) }, { 1, fromRGB(255, 222, 130) } }),
			size = 1.5,
			alpha = 0.32,
			bright = 2.4,
			z = 1,
			rate = 3.5,
			life = 1.6,
			spin = 20,
		})
		aura({
			color = CS({ { 0, fromRGB(255, 196, 70) }, { 1, fromRGB(255, 140, 30) } }),
			size = 2.1,
			alpha = 0.58,
			bright = 1.6,
			z = 1.35,
			rate = 2,
			life = 2.2,
			spin = 12,
		})
		aura({
			tex = EncounterVfxAssets.Glow,
			color = ColorSequence.new(fromRGB(255, 160, 40)),
			size = 2.7,
			alpha = 0.82,
			bright = 1,
			z = 1.7,
			rate = 1,
			life = 3,
			spin = 0,
		})
		flames({
			color = CS({ { 0, fromRGB(255, 222, 110) }, { 0.45, fromRGB(255, 150, 30) }, { 1, fromRGB(200, 70, 10) } }),
			size = 0.62,
			rate = 24,
			alpha = 0.28,
			bright = 2.3,
			z = 0.95,
		})
		flames({
			parent = parent,
			color = CS({ { 0, fromRGB(255, 255, 240) }, { 0.5, fromRGB(255, 236, 150) }, { 1, fromRGB(255, 190, 60) } }),
			size = 0.4,
			rate = 18,
			alpha = 0.16,
			bright = 3.4,
			le = 1,
			z = 0.7,
			speed = 2.4,
			life = 0.7,
		})
		flames({
			color = CS({ { 0, fromRGB(255, 230, 140) }, { 1, fromRGB(255, 150, 40) } }),
			size = 0.3,
			rate = 6,
			alpha = 0.55,
			bright = 2,
			z = -0.1,
			life = 0.5,
			speed = 1.6,
		})
		escaping(CS({ { 0, fromRGB(255, 236, 160) }, { 1, fromRGB(255, 170, 50) } }), 2)
		sparkles(CS({ { 0, fromRGB(255, 252, 220) }, { 1, fromRGB(255, 200, 80) } }), 12, 0.075)
		motes(ColorSequence.new(fromRGB(255, 226, 150)), 12)
		glints(fromRGB(255, 248, 215), 4, 0.13)
		groundFlames(CS({ { 0, fromRGB(255, 220, 120) }, { 1, fromRGB(255, 140, 30) } }), 9)
		ribbons(2, {
			Texture = EncounterVfxAssets.Ribbon,
			TextureSpeed = 0.8,
			LightEmission = 0.9,
			Brightness = 2,
			Color = CS({ { 0, fromRGB(255, 245, 190) }, { 1, fromRGB(255, 170, 40) } }),
			ZOffset = 0.15,
		}, 0.13 * y, 0.55, 0.7, 1.3)
		sweep(fromRGB(255, 244, 200), 0.055 * y, 2.1, 0.95)
	elseif value == "Chrome" then
		aura({
			color = CS({ { 0, fromRGB(250, 252, 255) }, { 1, fromRGB(215, 230, 255) } }),
			size = 1.45,
			alpha = 0.36,
			bright = 2.2,
			z = 1,
			rate = 3.5,
			life = 1.5,
			spin = 24,
		})
		aura({
			color = CS({ { 0, fromRGB(190, 214, 255) }, { 1, fromRGB(150, 180, 230) } }),
			size = 2,
			alpha = 0.62,
			bright = 1.4,
			z = 1.35,
			rate = 2,
			life = 2.2,
			spin = 12,
		})
		aura({
			tex = EncounterVfxAssets.Glow,
			color = ColorSequence.new(fromRGB(170, 200, 240)),
			size = 2.5,
			alpha = 0.86,
			bright = 1,
			z = 1.7,
			rate = 1,
			life = 3,
			spin = 0,
		})
		flames({
			color = CS({
				{ 0, fromRGB(240, 248, 255) },
				{ 0.5, fromRGB(185, 208, 240) },
				{ 1, fromRGB(120, 150, 200) },
			}),
			size = 0.52,
			rate = 16,
			alpha = 0.4,
			bright = 2,
			z = 0.95,
		})
		flames({
			parent = parent,
			color = CS({ { 0, fromRGB(255, 255, 255) }, { 1, fromRGB(215, 232, 255) } }),
			size = 0.34,
			rate = 12,
			alpha = 0.24,
			bright = 3,
			le = 1,
			z = 0.7,
			speed = 2.4,
			life = 0.7,
		})
		escaping(CS({ { 0, fromRGB(250, 252, 255) }, { 1, fromRGB(170, 195, 235) } }), 3)
		glints(fromRGB(255, 255, 255), 5, 0.24)
		sparkles(CS({ { 0, fromRGB(255, 255, 255) }, { 1, fromRGB(200, 220, 255) } }), 10, 0.065)
		motes(ColorSequence.new(fromRGB(230, 240, 255)), 10)
		groundFlames(CS({ { 0, fromRGB(240, 248, 255) }, { 1, fromRGB(160, 190, 230) } }), 7)
		ribbons(3, {
			Texture = EncounterVfxAssets.Wisp,
			TextureSpeed = 0.9,
			LightEmission = 0.8,
			Brightness = 1.8,
			Color = CS({ { 0, fromRGB(255, 255, 255) }, { 1, fromRGB(185, 205, 235) } }),
			ZOffset = 0.12,
		}, 0.13 * y, 0.6, 0.85, 1.28)
		sweep(fromRGB(255, 255, 255), 0.045 * y, 1.4, 1)
	elseif value == "Void" then
		aura({
			le = 0,
			color = ColorSequence.new(fromRGB(14, 3, 26)),
			size = 2,
			alpha = 0.3,
			bright = 1,
			z = 1.65,
			rate = 2,
			life = 2.4,
			spin = 10,
		})
		aura({
			color = CS({ { 0, fromRGB(225, 160, 255) }, { 1, fromRGB(180, 90, 255) } }),
			size = 1.45,
			alpha = 0.34,
			bright = 2.6,
			z = 1,
			rate = 3.5,
			life = 1.4,
			spin = 28,
		})
		aura({
			color = CS({ { 0, fromRGB(130, 50, 240) }, { 1, fromRGB(80, 20, 180) } }),
			size = 2.05,
			alpha = 0.6,
			bright = 1.6,
			z = 1.35,
			rate = 2,
			life = 2.1,
			spin = 14,
		})
		flames({
			le = 0,
			color = CS({ { 0, fromRGB(40, 10, 72) }, { 0.5, fromRGB(22, 4, 42) }, { 1, fromRGB(8, 0, 16) } }),
			size = 0.7,
			rate = 16,
			alpha = 0.3,
			z = 1.1,
		})
		flames({
			color = CS({ { 0, fromRGB(225, 160, 255) }, { 0.45, fromRGB(165, 70, 255) }, { 1, fromRGB(80, 18, 180) } }),
			size = 0.56,
			rate = 22,
			alpha = 0.28,
			bright = 2.7,
			z = 0.92,
		})
		flames({
			parent = parent,
			color = CS({ { 0, fromRGB(255, 235, 255) }, { 1, fromRGB(210, 140, 255) } }),
			size = 0.36,
			rate = 14,
			alpha = 0.18,
			bright = 3.4,
			le = 1,
			z = 0.7,
			speed = 2.4,
			life = 0.7,
		})
		escaping(CS({ { 0, fromRGB(200, 120, 255) }, { 0.6, fromRGB(90, 30, 170) }, { 1, fromRGB(30, 8, 60) } }), 3)
		sparkles(CS({ { 0, fromRGB(240, 200, 255) }, { 1, fromRGB(160, 70, 255) } }), 8, 0.065)
		groundFlames(CS({ { 0, fromRGB(200, 120, 255) }, { 1, fromRGB(90, 30, 200) } }), 9)
		ribbons(2, {
			Texture = EncounterVfxAssets.Ribbon,
			TextureSpeed = 0.9,
			LightEmission = 0.1,
			Brightness = 1,
			Color = CS({ { 0, fromRGB(30, 6, 60) }, { 1, fromRGB(90, 30, 170) } }),
			ZOffset = 0.15,
		}, 0.15 * y, 0.6, -0.7, 1.32)
		ribbons(1, {
			Texture = EncounterVfxAssets.Wisp,
			TextureSpeed = -1.1,
			LightEmission = 1,
			Brightness = 2.2,
			Color = CS({ { 0, fromRGB(230, 170, 255) }, { 1, fromRGB(140, 60, 255) } }),
			ZOffset = 0.2,
		}, y * 0.1, 0.65, 0.9, 1.22)

		local canQueries2 = {}
		for _, part12 in ipairs(v2.parts) do
			canQueries2[part12] = part12.CanQuery
			part12.CanQuery = true
		end
		local raycastParams3 = RaycastParams.new()
		raycastParams3.FilterType = Enum.RaycastFilterType.Include
		raycastParams3.FilterDescendantsInstances = v2.parts
		local function onShell(angle: number, p: number)
			local sum = localPoint + Vector3.yAxis * (y * p)
			local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local worldPoint = pivot:PointToWorldSpace(sum + vector3 * (value2 * 3 + 2))
			local pivotWorldPoint = pivot:PointToWorldSpace(sum)
			local raycastResult = Workspace:Raycast(worldPoint, pivotWorldPoint - worldPoint, raycastParams3)
			if raycastResult then
				return pivot:PointToObjectSpace(raycastResult.Position + raycastResult.Normal * (value2 * 0.015 + 0.05))
			end
			return surf(angle, p, 0.06)
		end
		local list3 = {}
		for i = 1, 6 do
			local v5 = i / 6 * (2 * math.pi) + random:NextNumber(-0.3, 0.3)
			local number = random:NextNumber(0.45, 0.8)
			local pts = { onShell(v5, number) }
			for _ = 1, 3 do
				v5 += random:NextNumber(-0.3, 0.3)
				number -= random:NextNumber(0.07, 0.13)
				table.insert(pts, onShell(v5, math.max(0.08, number)))
			end
			local atts = {}
			for j = 1, #pts do
				atts[j] = att()
			end
			local bs = {}
			for j = 1, #pts - 1 do
				bs[j] = beam(atts[j], atts[j + 1], {
					Texture = EncounterVfxAssets.Line, LightEmission = 1, Brightness = 2.4, Color = ColorSequence.new(fromRGB(200, 120, 255)),
					Width0 = (0.2 - 0.045 * j) * clamped, Width1 = (0.2 - 0.045 * (j + 1)) * clamped,
					Segments = 2,
					ZOffset = 0.1,
				})
			end

			table.insert(list3, { pts = pts, atts = atts, bs = bs, ph = random:NextNumber(0, 2 * math.pi) })
		end
		for part12, canQuery in pairs(canQueries2) do
			if part12.Parent then part12.CanQuery = canQuery end
		end
		table.insert(v2.ups, function(p, _, p2, cframe)
			for _, item in ipairs(list3) do
				for i, pt in ipairs(item.pts) do
					item.atts[i].CFrame = CFrame.new(cframe:PointToWorldSpace(pt))
				end
				local remaining = 1 - p2 * ((math.sin(p * 2.4 + item.ph) * 0.5 + 0.5) * 0.4 + 0.55)
				for _, v in ipairs(item.bs) do
					setT(v, remaining)
				end
			end
		end)

		local list4 = {}
		for i = 1, 2 do
			local at = {
				[1] = att(), [2] = att(), [3] = att(), [4] = att(), [5] = att(), [6] = att(), [7] = att(),
			}
			local bs = {}
			for j = 1, 4 do
				bs[j] = beam(at[j], at[j + 1], {
					Texture = EncounterVfxAssets.Line, LightEmission = 1, Brightness = 3.2, Color = ColorSequence.new(fromRGB(214, 150, 255)),
					Width0 = (0.34 - 0.07 * j) * clamped, Width1 = (0.27 - 0.07 * j) * clamped,
					Segments = 2,
					ZOffset = 0.3,
				})
			end

			bs[5] = beam(at[6], at[7], {
				Texture = EncounterVfxAssets.Line, LightEmission = 1, Brightness = 3, Color = ColorSequence.new(fromRGB(214, 150, 255)),
				Width0 = 0.14 * clamped, Width1 = 0.02, Segments = 2, ZOffset = 0.3,
			})
			table.insert(list4, {
				at = at,
				bs = bs,
				pts = nil,
				t0 = -9,
				next = random:NextNumber(0.2, 1.2) + (i - 1) * 0.5,
			})
		end
		table.insert(v2.ups, function(t0, _, p, cframe)
			for _, item in ipairs(list4) do
				if item.next <= t0 then
					local nextNode = t0 + random:NextNumber(0.7, 1.5)
					item.t0 = t0
					item.next = nextNode
					local angle = random:NextNumber(0, 2 * math.pi)
					local pt = surf(angle, random:NextNumber(0.55, 0.85), 0.04)
					local unit = (
						Vector3.new(math.cos(angle), 0, math.sin(angle)) * 0.8
						+ Vector3.yAxis * random:NextNumber(0.3, 0.9)
					).Unit
					local pts = { pt }
					for _ = 1, 4 do
						local product = Vector3.new(
							random:NextNumber(-1, 1),
							random:NextNumber(-0.6, 0.6),
							random:NextNumber(-1, 1)
						)
							* (y * 0.18)
						pt = pt + unit * (y * 0.2) + product
						table.insert(pts, pt)
					end
					table.insert(pts, pts[3])
					table.insert(
						pts,
						pts[3]
							+ (unit + Vector3.new(random:NextNumber(-1, 1), -0.2, random:NextNumber(-1, 1))).Unit
								* (y * 0.3)
					)
					item.pts = pts
				end
				local difference = t0 - item.t0
				local v = if difference < 0.2 then (1 - difference / 0.2) * (0.6 + 0.4 * random:NextNumber()) else 0
				if item.pts then
					for i = 1, 7 do
						item.at[i].CFrame = CFrame.new(cframe:PointToWorldSpace(item.pts[i]))
					end
				end

				for _, v5 in ipairs(item.bs) do
					setT(v5, 1 - p * v)
				end
			end
		end)

		local aura2 = part("Aura", Vector3.one * value2 * 4.6)
		v2.aura = aura2
		v2.inward = emitter(aura2, {
			Texture = EncounterVfxAssets.Glow, LightEmission = 1, Brightness = 1.6, Color = CS({
				{ 0, fromRGB(190, 120, 255) },
				{ 1, fromRGB(90, 30, 200) },
			}),
			Size = NS({ { 0, clamped * 0.22 }, { 1, 0.05 } }), Transparency = NS({
				{ 0, 1 },
				{ 0.3, 0.25 },
				{ 1, 0.9 },
			}),
			Lifetime = NumberRange.new(0.9, 1.1),
			Speed = NumberRange.new(-2.2 * clamped, -1.6 * clamped), Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		})
		v2.rate[v2.inward] = 12
	elseif value == "Rainbow" then
		aura({
			color = rainbow(0.35, 1),
			size = 1.45,
			alpha = 0.34,
			bright = 2.2,
			z = 1,
			rate = 3.5,
			life = 1.8,
			spin = 22,
		})
		aura({
			color = rainbow(0.6, 1, 0.4),
			size = 2.05,
			alpha = 0.6,
			bright = 1.5,
			z = 1.35,
			rate = 2,
			life = 2.4,
			spin = 12,
		})
		aura({
			tex = EncounterVfxAssets.Glow,
			color = rainbow(0.45, 1, 0.7),
			size = 2.6,
			alpha = 0.84,
			bright = 1,
			z = 1.7,
			rate = 1,
			life = 3,
			spin = 0,
		})
		flames({ color = rainbow(0.62, 1), size = 0.6, rate = 24, alpha = 0.28, bright = 2.3, z = 0.95 })
		flames({
			parent = parent,
			color = rainbow(0.22, 1, 0.5),
			size = 0.38,
			rate = 16,
			alpha = 0.18,
			bright = 3.2,
			le = 1,
			z = 0.7,
			speed = 2.4,
			life = 0.7,
		})
		escaping(rainbow(0.5, 1, 0.2), 2.5)
		sparkles(rainbow(0.6, 1), 14, 0.075)
		motes(rainbow(0.4, 1), 10)
		groundFlames(rainbow(0.6, 1, 0.6), 9)
		ribbons(2, {
			Texture = EncounterVfxAssets.Ribbon,
			TextureSpeed = 0.7,
			LightEmission = 0.8,
			Brightness = 1.8,
			Color = rainbow(0.5, 1),
			ZOffset = 0.15,
		}, 0.13 * y, 0.55, 0.6, 1.3)
		sweep(nil, y * 0.06, 2, 0.9, rainbow(0.55, 1))
	elseif value == "Astral" then
		aura({
			le = 0,
			color = ColorSequence.new(fromRGB(8, 6, 34)),
			size = 2.25,
			alpha = 0.36,
			bright = 1,
			z = 1.7,
			rate = 2,
			life = 2.6,
			spin = 8,
		})
		aura({
			color = CS({ { 0, fromRGB(225, 240, 255) }, { 1, fromRGB(170, 200, 255) } }),
			size = 1.55,
			alpha = 0.3,
			bright = 2.8,
			z = 1,
			rate = 4,
			life = 1.5,
			spin = 26,
		})
		aura({
			color = CS({ { 0, fromRGB(130, 90, 255) }, { 1, fromRGB(60, 130, 255) } }),
			size = 2.3,
			alpha = 0.55,
			bright = 1.8,
			z = 1.35,
			rate = 2.2,
			life = 2.3,
			spin = 14,
		})
		aura({
			tex = EncounterVfxAssets.Nebula,
			color = CS({ { 0, fromRGB(230, 110, 220) }, { 0.5, fromRGB(130, 90, 255) }, { 1, fromRGB(70, 140, 255) } }),
			size = 3,
			alpha = 0.7,
			bright = 1.4,
			z = 1.8,
			rate = 1.3,
			life = 3.4,
			spin = 6,
		})
		flames({
			color = CS({ { 0, fromRGB(170, 110, 255) }, { 0.5, fromRGB(100, 70, 235) }, { 1, fromRGB(40, 30, 140) } }),
			size = 0.72,
			rate = 20,
			alpha = 0.3,
			bright = 2.2,
			z = 1.05,
		})
		flames({
			color = CS({ { 0, fromRGB(170, 215, 255) }, { 0.5, fromRGB(80, 140, 255) }, { 1, fromRGB(50, 60, 200) } }),
			size = 0.56,
			rate = 20,
			alpha = 0.26,
			bright = 2.7,
			z = 0.9,
		})
		flames({
			parent = parent,
			color = CS({ { 0, fromRGB(255, 255, 255) }, { 1, fromRGB(200, 240, 255) } }),
			size = 0.38,
			rate = 16,
			alpha = 0.16,
			bright = 3.6,
			le = 1,
			z = 0.7,
			speed = 2.4,
			life = 0.7,
		})
		escaping(
			CS({ { 0, fromRGB(210, 235, 255) }, { 0.5, fromRGB(160, 120, 255) }, { 1, fromRGB(230, 120, 230) } }),
			3.5
		)
		sparkles(CS({ { 0, fromRGB(255, 255, 255) }, { 1, fromRGB(160, 200, 255) } }), 14, 0.075)
		groundFlames(CS({ { 0, fromRGB(180, 220, 255) }, { 1, fromRGB(110, 80, 255) } }), 12)
		ribbons(2, {
			Texture = EncounterVfxAssets.Ribbon,
			TextureSpeed = 0.7,
			LightEmission = 0.9,
			Brightness = 2,
			Color = CS({ { 0, fromRGB(200, 140, 255) }, { 1, fromRGB(90, 170, 255) } }),
			ZOffset = 0.15,
		}, 0.13 * y, 0.55, 0.55, 1.34)
		v2.nebula = emitter(part3, {
			Texture = EncounterVfxAssets.Nebula, LightEmission = 1, Brightness = 1.3, ZOffset = -0.5,
			Color = CS({ { 0, fromRGB(120, 80, 255) }, { 0.5, fromRGB(70, 130, 255) }, { 1, fromRGB(230, 110, 220) } }),
			Size = NS({ { 0, clamped * 0.9 }, { 1, 1.9 * clamped } }), Transparency = NS({
				{ 0, 1 },
				{ 0.35, 0.74 },
				{ 0.7, 0.8 },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(2.2, 3), Speed = NumberRange.new(0.15, 0.4), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14),
			SpreadAngle = Vector2.new(180, 180), Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		})
		v2.rate[v2.nebula] = 2
		v2.motes = emitter(part3, {
			Texture = EncounterVfxAssets.Star, LightEmission = 1, Brightness = 2.2, Color = ColorSequence.new(fromRGB(225, 238, 255)),
			Size = NS({ { 0, 0 }, { 0.45, 0.24 * clamped }, { 1, 0 } }), Lifetime = NumberRange.new(0.9, 1.5), Speed = NumberRange.new(0.2, 0.6),
			SpreadAngle = Vector2.new(180, 180), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		})
		v2.rate[v2.motes] = 10
		v2.burst = emitter(part3, {
			Texture = EncounterVfxAssets.Star, LightEmission = 1, Brightness = 3, Color = CS({
				{ 0, fromRGB(255, 255, 255) },
				{ 1, fromRGB(160, 190, 255) },
			}),
			Size = NS({ { 0, clamped * 0.5 }, { 1, 0 } }), Lifetime = NumberRange.new(0.45, 0.7), Speed = NumberRange.new(clamped * 3, clamped * 5),
			Drag = 5,
			Rotation = NumberRange.new(0, 360), SpreadAngle = Vector2.new(180, 180), Shape = Enum.ParticleEmitterShape.Sphere,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		})
		local list3 = {}
		for i = 1, 2 do
			local rg = ring(6, {
				Texture = EncounterVfxAssets.Line, Width0 = y * 0.05, Width1 = y * 0.05, LightEmission = 1, Brightness = 2.5,
				Color = ColorSequence.new(if i == 1 then fromRGB(170, 210, 255) else fromRGB(215, 170, 255)), Segments = 10, ZOffset = 0.2,
			})
			local stars = {}
			for j = 1, 3 do
				local adornee3 = att()

				local billboardGui = Instance.new("BillboardGui")
				billboardGui.Size = UDim2.fromScale(0.19 * y, 0.19 * y)
				billboardGui.LightInfluence = 0
				billboardGui.Brightness = 3
				billboardGui.Adornee = adornee3
				local imageLabel5 = Instance.new("ImageLabel")
				imageLabel5.BackgroundTransparency = 1
				imageLabel5.Size = UDim2.fromScale(1, 1)
				imageLabel5.Image = EncounterVfxAssets.Star
				imageLabel5.ImageTransparency = 1
				imageLabel5.Parent = billboardGui
				billboardGui.Parent = adornee3
				table.insert(stars, { a = adornee3, im = imageLabel5, ph = (j - 1) * math.rad(120) + i })
			end
			table.insert(list3, {
				rg = rg, stars = stars, tilt = if i == 1 then math.rad(62) else math.rad(-48), yaw0 = i * 1.9,
				r = value2 * (i == 1 and 1.62 or 1.42), spin = if i == 1 then 0.9 else -1.15, prec =
					if i == 1 then 0.22 else -0.3,
			})
		end
		table.insert(v2.ups, function(p, _, p2, cframe)
			local worldPoint = cframe:PointToWorldSpace(localPoint + Vector3.yAxis * (y * 0.52))
			for _, item in ipairs(list3) do
				local cframe2 = CFrame.Angles(0, item.yaw0 + p * item.prec, 0) * CFrame.Angles(item.tilt, 0, 0)
				local worldVector = cframe:VectorToWorldSpace(cframe2.RightVector)
				local cframeWorldVector = cframe:VectorToWorldSpace(cframe2.LookVector)
				item.rg.Set(worldPoint, worldVector, cframeWorldVector, item.r)
				for _, beam2 in ipairs(item.rg.beams) do
					setT(beam2, 1 - 0.85 * p2)
				end
				for _, star in ipairs(item.stars) do
					local angle = star.ph + p * item.spin
					star.a.CFrame = CFrame.new(
						worldPoint + (worldVector * math.cos(angle) + cframeWorldVector * math.sin(angle)) * item.r
					)
					star.im.ImageTransparency = 1 - p2 * (math.sin(p * 5 + star.ph) * 0.25 + 0.75)
					star.im.Rotation = (p * 40 + star.ph * 30) % 360
				end
			end
		end)

		local billboardGui = Instance.new("BillboardGui")
		billboardGui.LightInfluence = 0
		billboardGui.Brightness = 2
		billboardGui.Adornee = part3
		billboardGui.Size = UDim2.fromScale(value2 * 2, value2 * 2)
		local imageLabel5 = Instance.new("ImageLabel")
		imageLabel5.BackgroundTransparency = 1
		imageLabel5.Size = UDim2.fromScale(1, 1)
		imageLabel5.Image = EncounterVfxAssets.Ring
		imageLabel5.ImageColor3 = fromRGB(190, 215, 255)
		imageLabel5.ImageTransparency = 1
		imageLabel5.Parent = billboardGui
		billboardGui.Parent = part3
		local v5 = random:NextNumber(0.8, 1.8)
		local lastSurgeAt = -9
		table.insert(v2.ups, function(surgeAt, _, p)
			if p > 0.6 and v5 <= surgeAt then
				v5 = surgeAt + random:NextNumber(1.9, 2.9)
				lastSurgeAt = surgeAt
				v2.burst:Emit(16)
				v2.surgeAt = surgeAt
			end
			local v = (surgeAt - lastSurgeAt) / 0.6
			if v < 1 then
				local product = value2 * (1.6 + 4 * (1 - (1 - v) ^ 2))
				billboardGui.Size = UDim2.fromScale(product, product)
				imageLabel5.ImageTransparency = 1 - 0.7 * p * (1 - v) ^ 1.5
			else
				imageLabel5.ImageTransparency = 1
			end
		end)
	end

	function v2:Update(p: number, value: number)
		if not adornee.Parent or not folder.Parent then return end
		self.t += p
		local t = self.t
		local pivot = adornee:GetPivot()
		self.core.CFrame = pivot * CFrame.new(localPoint + Vector3.yAxis * (y * 0.5))
		if self.aura then self.aura.CFrame = self.core.CFrame end
		if self.flanks then
			local currentCamera = Workspace.CurrentCamera
			local worldPoint = pivot:PointToWorldSpace(localPoint + Vector3.yAxis * (y * 0.5))
			local vector = if currentCamera then currentCamera.CFrame.Position - worldPoint else Vector3.new(0, 0, 10)
			local vector3 = Vector3.new(vector.X, 0, vector.Z)
			local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.zAxis
			local unit2 = Vector3.yAxis:Cross(unit).Unit
			for _, flank in ipairs(self.flanks) do
				local entry = flank[2]
				local v5 = if entry == 0 then y * 0.62 elseif entry == 2 then y * 0.1 else y * 0.18
				local result = rAt(v5)

				if entry == 2 then
					local position = pivot:PointToWorldSpace(localPoint + Vector3.yAxis * v5) + unit * (result * 1.02)
					flank[1].CFrame = CFrame.lookAt(position, position + unit)
				else
					local position = pivot:PointToWorldSpace(localPoint + Vector3.yAxis * v5)
						+ unit2 * (entry * result * 0.92)
						- unit * (if entry == 0 then result * 0.55 else result * 0.2)
					flank[1].CFrame = CFrame.new(position)
				end
			end
		end
		if self.anchors then
			for _, anchor in ipairs(self.anchors) do
				anchor[1].CFrame = CFrame.new(pivot:PointToWorldSpace(localPoint + Vector3.yAxis * (y * anchor[2])))
			end
		end

		if value > 0.6 and normal.surge and t >= (self.nextSurge or 1.2) then
			self.nextSurge = t + normal.surge[1] + math.random() * (normal.surge[2] - normal.surge[1])
			self.surgeAt = t
		end
		if self.surgeAt and self.surgeAt ~= self.surgeDone then
			self.surgeDone = self.surgeAt
			for _, surger in ipairs(self.surgers or {}) do
				if surger.e.Parent then surger.e:Emit(surger.n) end
			end
		end
		local v5 = if self.surgeAt then math.exp(-math.max(0, t - self.surgeAt) / 0.32) else 0
		self.lastPulse = (self.lastPulse or 0) + p
		if self.pulsers and self.lastPulse >= 1 / 15 then
			self.lastPulse = 0
			local sum = math.sin(t * 2.3) * 0.1 + 0.9 + v5 * 0.65
			for _, pulser in ipairs(self.pulsers) do
				pulser.e.Brightness = pulser.b * sum
			end
		end
		local v6 = math.sin(t * 2.2) * 0.15 + 0.85
		if self.light then
			self.light.Brightness = normal.light.brightness * value * (v6 + v5 * 0.6)
		end
		if self.rim then
			self.rim.OutlineTransparency = 1 - value * 0.6 * v6
			if normal.fill then
				self.rim.FillTransparency = 1 - (normal.fillAlpha or 0.4) * value * (v6 * 0.1 + 0.9)
			end
		end

		local value3 = if v then value else 0

		for emitter2, v7 in pairs(self.rate) do
			emitter2.Rate = v7 * value3
		end

		local fadeA = math.clamp(value, 0, 1)
		if
			math.abs(fadeA - (self.fadeA or 1)) > 0.02
			or fadeA >= 0.999 and (self.fadeA or 1) < 0.999
			or fadeA <= 0.001 and (self.fadeA or 1) > 0.001
		then
			self.fadeA = fadeA
			if not self.fadeOrig then
				self.fadeOrig = {}
				for _, descendant in ipairs(folder:GetDescendants()) do
					if descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
						self.fadeOrig[descendant] = descendant.Transparency
					elseif descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
						self.fadeOrig[descendant] = descendant.Enabled
					end
				end
			end
			local remaining = 1 - fadeA
			for k, transparency in pairs(self.fadeOrig) do
				if k.Parent then
					if typeof(transparency) == "NumberSequence" then
						if remaining <= 0.001 then
							k.Transparency = transparency
						else
							local numberSequenceKeypoints = {}
							for _, keypoint in ipairs(transparency.Keypoints) do
								local value4 = keypoint.Value + (1 - keypoint.Value) * remaining
								table.insert(
									numberSequenceKeypoints,
									NumberSequenceKeypoint.new(
										keypoint.Time,
										value4,
										math.min(keypoint.Envelope, value4, 1 - value4)
									)
								)
							end
							k.Transparency = NumberSequence.new(numberSequenceKeypoints)
						end
					else
						k.Enabled = transparency == true and fadeA > 0.12
					end
				end
			end
		end
		if normal.hueCycle then
			local hue = t * normal.hueCycle % 1
			for _, part12 in ipairs(self.parts) do
				local v7 = if part12.Name == "Decor" then 0.3 elseif part12.Name == "Trim" then 0.15 else 0
				part12.Color = Color3.fromHSV((hue + v7) % 1, if part12.Name == "Trim" then 0.25 else 0.42, 1)
			end
			if self.light then self.light.Color = Color3.fromHSV(hue, 0.35, 1) end
			if self.rim then self.rim.FillColor = Color3.fromHSV(hue, 0.45, 1) end
		end
		for _, up in ipairs(self.ups) do
			up(t, p, value, pivot)
		end
	end
	function v2:Destroy()
		if self.rim then
			self.rim:Destroy()
			self.rim = nil
		end
		if self.folder then
			self.folder:Destroy()
			self.folder = nil
		end
		self.ups = {}
		self.rate = {}
	end
	return v2
end

return EggMutationLooks