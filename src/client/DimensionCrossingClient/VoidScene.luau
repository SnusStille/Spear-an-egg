local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local VoidScene = {}

local rad = math.rad

local colors = {
	Color3.fromRGB(96, 82, 160),
	Color3.fromRGB(116, 92, 186),
	Color3.fromRGB(82, 76, 150),
	Color3.fromRGB(134, 104, 204),
}
local colors2 = { Color3.fromRGB(150, 120, 255), Color3.fromRGB(110, 140, 255), Color3.fromRGB(190, 150, 255) }
local color = Color3.fromRGB(226, 214, 255)
local color2 = Color3.fromRGB(150, 124, 255)
local colors3 = {
	Color3.fromRGB(150, 90, 255),
	Color3.fromRGB(96, 110, 255),
	Color3.fromRGB(70, 150, 255),
	Color3.fromRGB(214, 200, 255),
	Color3.fromRGB(176, 96, 232),
}
local colors4 = {
	Color3.fromRGB(124, 72, 226),
	Color3.fromRGB(70, 62, 196),
	Color3.fromRGB(60, 112, 232),
	Color3.fromRGB(152, 62, 176),
	Color3.fromRGB(92, 84, 240),
}

local function seq(...): NumberSequence
	local numberSequenceKeypoints = {}
	for _, v in ipairs({ ... }) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v[1], v[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function VoidScene.build(data)
	local u, config, maid, low = data.U, data.Config, data.maid, data.low
	local images = config.Images
	local origin = config.Void.Origin
	local crossingVoid = Instance.new("Folder")
	crossingVoid.Name = "CrossingVoid"
	crossingVoid.Parent = Workspace.CurrentCamera
	maid:Add(crossingVoid)
	local random = Random.new(7)
	local kit = data.kit
	local v = { folder = crossingVoid, len = 1500, ready = false }
	local count = 0
	local function breathe()
		count += 1
		if count % 30 == 0 then task.wait() end
	end

	function v.pos(position)
		local v = position / 1500
		return origin + Vector3.new(math.sin(v * 2.2) * 90, 700 - 1500 * v, 300 * v)
	end
	function v.frame(x)
		local direction = (v.pos(x + 3) - v.pos(x - 3)).Unit
		local direction2 = (Vector3.xAxis - direction * direction.X).Unit
		return direction, direction2, direction:Cross(direction2)
	end
	local difference = config.T.Build - config.T.Void
	local difference2 = config.T.Burst - config.T.Build

	local ratio = (1500 - 150 * (difference + difference2)) * 2 / (difference2 * difference2)
	function v.dist(x)
		if x <= difference then return math.max(x, 0) * 150 end
		local min = math.min(x - difference, difference2 + 0.6)
		return 150 * difference + min * 150 + 0.5 * ratio * min * min
	end
	local direction, _, v2 = v.frame(1500)
	v.D = v.pos(1500) + direction * 90

	local function piece(childName, cframe, p, color, material, transparency)
		local part = kit and kit:FindFirstChild(childName)
		local part2

		if part and part:IsA("BasePart") then
			part2 = part:Clone()
			part2.Size = part.Size * p
		else
			part2 = Instance.new("Part")
			part2.Size = Vector3.new(3, 9, 3) * p
		end
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Color = color
		part2.Material = material
		part2.Transparency = transparency or 0
		part2.Reflectance = 0
		part2.CFrame = cframe
		part2.Parent = crossingVoid
		breathe()
		return part2
	end
	local function anchorAt(position)
		return u.fxPart(crossingVoid, CFrame.new(position))
	end
	local function card(position, value: number, image, imageColor, imageTransparency, brightness)
		local adornee = anchorAt(position)
		local billboardGui = u.new("BillboardGui", {
			Size = UDim2.fromScale(value, value), LightInfluence = 0, Brightness = brightness or 1.4, MaxDistance = math.huge, AlwaysOnTop = false,
			ClipsDescendants = false,
			Adornee = adornee,
		}, adornee)
		local imageLabel = u.new("ImageLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = image, ImageColor3 = imageColor,
			ImageTransparency = imageTransparency or 0,
		}, billboardGui)

		breathe()

		return imageLabel, adornee, billboardGui
	end
	local parent = anchorAt(origin)
	local function att(p: Vector3, p2, p3)
		local attachment = Instance.new("Attachment")
		attachment.Parent = parent
		local unit = p2.Unit
		local vector = p3 or Vector3.yAxis
		vector -= unit * vector:Dot(unit)
		if vector.Magnitude < 0.001 then vector = Vector3.zAxis - unit * unit.Z end
		attachment.WorldCFrame = CFrame.fromMatrix(p, unit, vector.Unit)
		return attachment
	end
	local function beam(attachment0, attachment1, items)
		local beam2 = Instance.new("Beam")
		beam2.Attachment0 = attachment0
		beam2.Attachment1 = attachment1
		beam2.FaceCamera = true
		beam2.LightEmission = 1
		beam2.LightInfluence = 0
		beam2.Segments = 30
		beam2.TextureMode = Enum.TextureMode.Wrap
		for k, item in pairs(items) do
			beam2[k] = item
		end
		beam2.Parent = parent
		breathe()
		return beam2
	end

	local list = {}
	local count2 = if low then 40 else 84

	local list2 = {
		"Void_Shard_A", "Void_Shard_B", "Void_Shard_C", "Void_Shard_D", "Void_Shard_A", "Void_Shard_C", "Void_Plate_A", "Void_Plate_B", "Void_Plate_C",
		"Void_Plate_D", "Void_Chunk_A", "Void_Chunk_B", "Void_Monolith_A", "Void_Monolith_B",
	}
	for _ = 1, count2 do
		local number = random:NextNumber(90, 1540)
		local angle = random:NextNumber(0, 2 * math.pi)
		local v3 = 62 + random:NextNumber() ^ 0.75 * 470
		local difference3 = math.abs((angle - -0.4366271598135413 + math.pi) % (2 * math.pi) - math.pi)
		if number < 600 and difference3 < math.rad(40) and v3 < 340 then angle += math.rad(95) end
		local _, direction2, v4 = v.frame(number)
		local pos = v.pos(number) + (direction2 * math.cos(angle) + v4 * math.sin(angle)) * v3
		local v5 = (2.2 + random:NextNumber() ^ 2 * 10) * (0.65 + v3 / 320)
		local number2 = random:NextNumber()
		local color3 = colors[random:NextInteger(1, #colors)]
		local material = Enum.Material.Slate
		local v6 = 0
		if number2 < 0.2 then
			color3 = colors2[random:NextInteger(1, #colors2)]
			material = Enum.Material.Glass
			v6 = 0.3
		elseif number2 < 0.3 then
			color3 = color2
			material = Enum.Material.Neon
			v6 = 0.3
			v5 *= 0.35
		end
		local cframe = CFrame.Angles(random:NextNumber(0, 6.28), random:NextNumber(0, 6.28), random:NextNumber(0, 6.28))
		local part = piece(list2[random:NextInteger(1, #list2)], CFrame.new(pos) * cframe, v5, color3, material, v6)
		if random:NextNumber() < (if low then 0.2 else 0.36) then
			table.insert(list, {
				p = part,
				pos = pos,
				rot = cframe,
				axis = random:NextUnitVector(),
				speed = rad((random:NextNumber(4, 15))) * (random:NextNumber() < 0.5 and -1 or 1),
			})
		end
	end

	local list3 = {}
	for i, v3 in ipairs({ { 430, 150, 4 }, { 800, 195, 5 }, { 1130, 128, 4 } }) do
		if not low or i ~= 2 then
			local entry, entry2, count3 = v3[1], v3[2], v3[3]
			local direction2, direction3 = v.frame(entry)
			local cframe = CFrame.fromMatrix(v.pos(entry), direction3, direction2)
				* CFrame.Angles(rad((random:NextNumber(-22, 22))), 0, rad((random:NextNumber(-16, 16))))
			local v4 = { cf = cframe, arcs = {}, speed = rad((random:NextNumber(5, 9))) * (i % 2 == 0 and -1 or 1) }
			for j = 1, count3 do
				if j ~= 2 or i == 2 then
					local flag = (j + i) % 3 == 0
					local v5 = entry2 / 14
					local cframe2 = CFrame.Angles(0, j / count3 * math.pi * 2, 0) * CFrame.new(-0.907 * entry2, 0, 0)
					local part = piece(
						"Void_Arc_A",
						cframe * cframe2,
						v5,
						if flag then color2 else colors[j % #colors + 1],
						if flag then Enum.Material.Neon else Enum.Material.Slate,
						if flag then 0.25 else 0
					)
					if flag then part.Size *= Vector3.new(1, 0.35, 1) end
					table.insert(v4.arcs, { p = part, lcf = cframe2 })
				end
			end
			table.insert(list3, v4)
		end
	end

	local function continent(p: Vector3, vector, p2, p3, flag)
		local v = if math.abs(vector.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		local unit = vector:Cross(v).Unit
		local cframe = CFrame.fromMatrix(p, unit, vector)
		local v3 = 8.3 * p3
		local limit = math.ceil(p2 / v3)
		for i = -limit, limit do
			for j = -limit, limit do
				local product = (i + j % 2 * 0.5) * v3
				local v4 = j * v3 * 0.88
				local ratio = math.sqrt(product * product + v4 * v4) / p2
				if ratio < 1 and random:NextNumber() > ratio ^ 3 * 0.5 then
					local v5 = 1 + ratio ^ 2 * 0.3
					local cframe2 = CFrame.new(
						product * v5 + random:NextNumber(-3, 3),
						random:NextNumber(-8, 8) * p3 * ratio,
						v4 * v5 + random:NextNumber(-3, 3)
					)
						* CFrame.Angles(
							rad(random:NextNumber(-7, 7) * (1 + ratio * 3)),
							random:NextNumber(0, 6.28),
							rad(random:NextNumber(-7, 7) * (1 + ratio * 3))
						)
					piece(
						({ "Void_Plate_A", "Void_Plate_B", "Void_Plate_C", "Void_Plate_D" })[random:NextInteger(1, 4)],
						cframe * cframe2,
						p3 * random:NextNumber(0.9, 1.12),
						colors[random:NextInteger(1, #colors)],
						Enum.Material.Slate,
						0
					)
				end
			end
		end

		local part = u.new("Part", {
			Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Material = Enum.Material.Neon, Color = Color3.fromRGB(92, 66, 226), Transparency = if flag then 0.5 else 0.3,
			Size = Vector3.new(2, p2 * 1.7, p2 * 1.7), CFrame = cframe
				* CFrame.new(0, -5 * p3, 0)
				* CFrame.Angles(0, 0, math.rad(90)),
		}, crossingVoid)
		if not flag then
			for _ = 1, if low then 3 else 7 do
				local angle = random:NextNumber(0, 6.28)
				local product = random:NextNumber(0.1, 0.75) * p2
				local position = (cframe * CFrame.new(math.cos(angle) * product, 0, math.sin(angle) * product)).Position
				local textureLength = random:NextNumber(160, 330)
				beam(att(position, vector), att(position + vector * textureLength, vector), {
					Texture = images.Mist, TextureLength = textureLength, TextureSpeed = 0.05, Width0 = random:NextNumber(26, 48), Width1 = random:NextNumber(60, 110),
					Color = ColorSequence.new(Color3.fromRGB(170, 140, 255)), Transparency = seq({ 0, 1 }, {
						0.12,
						0.55,
					}, { 0.6, 0.82 }, { 1, 1 }),
					Segments = 6,
				})
			end
		end

		return part
	end

	local direction2, direction3, v3 = v.frame(560)
	continent(
		v.pos(560) - direction3 * 330 + v3 * 150,
		(direction3 * 0.8 - direction2 * 0.5 - v3 * 0.2).Unit,
		330,
		9.5,
		false
	)
	if not low then
		local direction4, direction5, v4 = v.frame(1250)
		continent(
			v.pos(1250) + direction5 * 720 - v4 * 520,
			(-direction5 * 0.6 - direction4 * 0.7 + v4 * 0.3).Unit,
			620,
			21,
			true
		)
	end

	v.streams = {}
	for i = 1, if low then 5 else 10 do
		local number = random:NextNumber(0, 620)
		local angle = i / 10 * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		local direction4, direction5, v4 = v.frame(number)
		local vector = direction5 * math.cos(angle) + v4 * math.sin(angle)
		local difference3 = v.pos(number) + vector * random:NextNumber(170, 430) - direction4 * 260
		local distance = (v.D - difference3).Magnitude
		local cross = vector:Cross(direction4)
		local b = beam(att(difference3, (direction4 * 0.55 + cross * 0.85).Unit), att(v.D + vector * 26, direction), {
			Texture = if i % 3 == 0 then images.FlowFine else images.FlowWisp, TextureLength = 340, TextureSpeed = i
				% 4 * 0.25
				+ 0.9,
			CurveSize0 = distance * 0.42, CurveSize1 = distance * 0.3, Width0 = random:NextNumber(22, 46), Width1 = 9,
			Color = ColorSequence.new(colors3[i % #colors3 + 1], color), Transparency = seq({ 0, 1 }, { 0.14, 0.5 }, {
				0.8,
				0.3,
			}, { 1, 0.85 }),
			Segments = 40,
		})
		table.insert(v.streams, { b = b, base = 0.5 })
	end
	for i = 1, if low then 3 else 6 do
		local number = random:NextNumber(250, 1250)
		local direction4, direction5, v4 = v.frame(number)
		local angle = random:NextNumber(0, 6.28)
		local vector = direction5 * math.cos(angle) + v4 * math.sin(angle)
		local position = v.pos(number) + vector * random:NextNumber(120, 300)
		local position2 = position
			+ direction4 * random:NextNumber(380, 620)
			+ vector:Cross(direction4) * random:NextNumber(-260, 260)
		beam(att(position, vector:Cross(direction4)), att(position2, -vector), {
			Texture = images.FlowFine, TextureLength = 220, TextureSpeed = 1.4, CurveSize0 = 240, CurveSize1 = -200, Width0 = 6, Width1 = 16,
			Color = ColorSequence.new(colors3[(i + 2) % #colors3 + 1]), Transparency = seq({ 0, 1 }, { 0.2, 0.45 }, {
				0.8,
				0.45,
			}, { 1, 1 }),
			Segments = 34,
		})
	end
	local pos = v.pos(750)
	for i = 1, if low then 7 else 14 do
		local vector = random:NextUnitVector()
		vector = Vector3.new(vector.X, vector.Y * 0.8 - 0.22, math.abs(vector.Z) * 0.75 + vector.Z * 0.25).Unit
		local number = random:NextNumber(1700, 2900)
		card(
			pos + vector * random:NextNumber(2300, 3500),
			number,
			if i % 2 == 0 then images.NebulaA else images.NebulaB,
			colors4[i % #colors4 + 1],
			random:NextNumber(0.05, 0.32),
			2
		)
	end
	for _ = 1, if low then 2 else 5 do
		local vector = random:NextUnitVector()
		vector = Vector3.new(vector.X, vector.Y * 0.7, math.abs(vector.Z)).Unit
		card(
			pos + vector * random:NextNumber(2600, 3300),
			random:NextNumber(260, 520),
			images.Galaxy,
			Color3.fromRGB(226, 228, 255),
			0.1,
			2
		)
	end
	for i = 1, if low then 14 else 34 do
		local unitVector = random:NextUnitVector()
		card(
			pos + unitVector * random:NextNumber(1500, 3000),
			random:NextNumber(7, 22),
			images.Dot,
			if i % 3 == 0 then Color3.fromRGB(170, 190, 255) else color,
			random:NextNumber(0, 0.3),
			3
		)
	end
	for i = 1, if low then 2 else 4 do
		local angle = i / 4 * math.pi * 2 + 0.6
		local position = pos + Vector3.new(math.cos(angle) * 2300, -300, math.sin(angle) * 1700 + 900)
		local unit = Vector3.new(-math.sin(angle), 0.12, math.cos(angle)).Unit
		beam(att(position - unit * 1300, unit, Vector3.yAxis), att(position + unit * 1300, unit, Vector3.yAxis), {
			Texture = if i % 2 == 0 then images.AuroraViolet else images.AuroraBlue, TextureLength = 2600, TextureSpeed = 0.02, Width0 = 900,
			Width1 = 900, FaceCamera = false, CurveSize0 = 300, CurveSize1 = -300,

			Transparency = seq({ 0, 1 }, { 0.25, 0.42 }, { 0.75, 0.42 }, { 1, 1 }),
			Segments = 24,
		})
	end

	local part = u.new("Part", {
		Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(520, 520, 1),
		CFrame = CFrame.lookAt(v.D, v.D - direction, v2),
	}, crossingVoid)
	local surfaceGui = u.new("SurfaceGui", {
		Face = Enum.NormalId.Front, LightInfluence = 0, Brightness = 2.2, CanvasSize = Vector2.new(512, 512),
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, AlwaysOnTop = false,
	}, part)
	v.openImg = u.new(
		"ImageLabel",
		{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = images.Opening },
		surfaceGui
	)
	v.openGui = surfaceGui
	v.openCore = card(v.D - direction * 8, 240, images.CoreGlow, Color3.fromRGB(232, 226, 255), 0.05, 3)
	v.openHalo = card(v.D - direction * 4, 950, images.Mist, Color3.fromRGB(128, 96, 255), 0.6, 1.5)

	v.dustPart = u.fxPart(crossingVoid, CFrame.new(v.pos(0)), Vector3.new(170, 170, 70))
	v.dust = u.new("ParticleEmitter", {
		Texture = images.Dot, Rate = 0, Speed = NumberRange.new(0), Lifetime = NumberRange.new(0.9, 1.5),
		Size = seq({ 0, 0.5 }, { 0.5, 1.5 }, { 1, 0.5 }), Transparency = seq({ 0, 1 }, { 0.2, 0.25 }, { 0.8, 0.25 }, {
			1,
			1,
		}),
		LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(color), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, LockedToPart = false,
	}, v.dustPart)
	v.rig = u.fxPart(crossingVoid, CFrame.new(v.pos(0)))
	v.lines = {}
	for i = 1, if low then 8 else 16 do
		local angle = i / 16 * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local number = random:NextNumber(9, 22)
		local attachment = u.new("Attachment", {
			Position = Vector3.new(math.cos(angle) * number * 1.6, math.sin(angle) * number * 1.6, -150),
		}, v.rig)
		local attachment2 = u.new("Attachment", {
			Position = Vector3.new(math.cos(angle) * number, math.sin(angle) * number, 12),
		}, v.rig)
		table.insert(v.lines, u.new("Beam", {
			Attachment0 = attachment, Attachment1 = attachment2, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Texture = images.FlowFine,
			TextureLength = 60, TextureSpeed = 6, Width0 = 0.2,
			Width1 = random:NextNumber(0.5, 1.2), Segments = 4,
			Color = ColorSequence.new(colors3[i % #colors3 + 1], color), Transparency = NumberSequence.new(1),
		}, v.rig))
	end

	v.tag = u.fxPart(crossingVoid, CFrame.new(v.pos(0)))
	local attachment = u.new("Attachment", { Position = Vector3.new(-2.4, 0, 0) }, v.tag)
	local attachment2 = u.new("Attachment", { Position = Vector3.new(2.4, 0, 0) }, v.tag)
	v.trail = u.new("Trail", {
		Attachment0 = attachment, Attachment1 = attachment2, Lifetime = 0.55, LightEmission = 1, LightInfluence = 0, Texture = images.FlowWisp,
		TextureMode = Enum.TextureMode.Stretch, FaceCamera = true, WidthScale = seq({ 0, 1 }, { 1, 0.1 }),
		Color = ColorSequence.new(color, Color3.fromRGB(140, 96, 255)), Transparency = seq({ 0, 0.25 }, { 0.6, 0.6 }, {
			1,
			1,
		}),
	}, v.tag)
	v.tagGlow = u.new(
		"ImageLabel",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = images.CoreGlow,
			ImageColor3 = Color3.fromRGB(190, 170, 255),
			ImageTransparency = 1,
		},
		u.new("BillboardGui", {
			Size = UDim2.fromScale(26, 26),
			LightInfluence = 0,
			Brightness = 2.5,
			MaxDistance = math.huge,
			Adornee = v.tag,
		}, v.tag)
	)
	v.key = u.fxPart(crossingVoid, CFrame.new(v.pos(0)))
	u.new("PointLight", { Range = 30, Brightness = 2.2, Color = Color3.fromRGB(214, 200, 255), Shadows = false }, v.key)

	local state
	function v.lightsOn()
		if state then return end
		state = { props = {}, objs = {}, skies = {} }

		local v = {
			ClockTime = 14.6, GeographicLatitude = 24, Brightness = 3.2, Ambient = Color3.fromRGB(52, 44, 92), OutdoorAmbient = Color3.fromRGB(58, 50, 104),
			ColorShift_Top = Color3.fromRGB(196, 176, 255), ColorShift_Bottom = Color3.fromRGB(40, 30, 90),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.1,
			FogEnd = 1_000_000,
			FogStart = 900_000,
			GlobalShadows = false,
		}

		for k, v4 in pairs(v) do
			local success, result = pcall(function() return Lighting[k] end)
			if success then
				state.props[k] = result
				pcall(function() Lighting[k] = v4 end)
			end
		end
		local function keep(child, key, p)
			local success, result = pcall(function() return child[key] end)
			if success then
				table.insert(state.objs, { child, key, result })
				pcall(function() child[key] = p end)
			end
		end
		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("Atmosphere") then
				keep(child, "Density", 0)
				keep(child, "Haze", 0)
				keep(child, "Glare", 0)
			elseif child:IsA("Sky") then
				table.insert(state.skies, child)
				child.Parent = nil
			elseif child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect") then
				keep(child, "Enabled", false)
			end
		end
		local crossingVoidSky = Instance.new("Sky")
		crossingVoidSky.Name = "CrossingVoidSky"
		for _, key in ipairs({ "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }) do
			crossingVoidSky[key] = images.Sky
		end
		crossingVoidSky.SunAngularSize = 0
		crossingVoidSky.MoonAngularSize = 0
		crossingVoidSky.StarCount = 0
		crossingVoidSky.CelestialBodiesShown = false
		crossingVoidSky.Parent = Lighting
		state.sky = crossingVoidSky
	end
	function v.lightsOff()
		if not state then return end
		for k, v in pairs(state.props) do
			pcall(function() Lighting[k] = v end)
		end
		for _, obj in ipairs(state.objs) do
			pcall(function()
				if obj[1].Parent then obj[1][obj[2]] = obj[3] end
			end)
		end
		if state.sky then state.sky:Destroy() end
		for _, v in ipairs(state.skies) do
			pcall(function() v.Parent = Lighting end)
		end
		state = nil
	end
	maid:Add(v.lightsOff)

	local parts = {}
	local cframes = {}
	function v.update(p, _, position, p2, cframe, dt)
		local index = 0
		for _, item in ipairs(list) do
			index += 1
			parts[index] = item.p
			cframes[index] = CFrame.new(item.pos) * CFrame.fromAxisAngle(item.axis, item.speed * p) * item.rot
		end
		for _, item in ipairs(list3) do
			local cframe2 = item.cf * CFrame.Angles(0, item.speed * p, 0)
			for _, arc in ipairs(item.arcs) do
				index += 1
				parts[index] = arc.p
				cframes[index] = cframe2 * arc.lcf
			end
		end
		for i = index + 1, #parts do
			parts[i] = nil
			cframes[i] = nil
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

		v.tag.CFrame = CFrame.new(position)
		v.key.CFrame = CFrame.new(position + (cframe.Position - position).Unit * 8 + cframe.UpVector * 4)
		v.rig.CFrame = cframe
		v.dustPart.CFrame = CFrame.lookAt(cframe.Position + p2 * 150, cframe.Position + p2 * 300)
		v.dust.Rate = (low and 45 or 100) * (1 + dt * 1.5)
		v.openImg.Rotation = (p * 22 + dt * dt * 200) % 360
		v.openGui.Brightness = 2.2 + dt * 5
		v.openCore.Parent.Size = UDim2.fromScale(240 + dt * 520, 240 + dt * 520)
		v.openHalo.ImageTransparency = 0.6 - dt * 0.35
		local remaining = 1 - dt * 0.75
		for _, line in ipairs(v.lines) do
			line.Transparency = seq({ 0, 1 }, { 0.5, remaining }, { 1, 1 })
		end
		for _, stream in ipairs(v.streams) do
			stream.b.Width1 = 9 + dt * 26
			stream.b.Brightness = 1 + dt * 2.5
		end
	end

	v.ready = true
	return v
end

return VoidScene