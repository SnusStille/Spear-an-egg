local RunService = game:GetService("RunService")
local GreatswordAura = {}
local _ = {
	Line = "rbxassetid://91620203345093",
	Flame = "rbxassetid://81578126038290",
	Wisp = "rbxassetid://97722481719629",
	Smoke = "rbxassetid://136320211898215",
	Glow = "rbxassetid://112127736032554",
	Ember = "rbxassetid://105421136078343",
	Star = "rbxassetid://74510864437337",
	Glint = "rbxassetid://128433187154364",
}

local fromRGB, newVector3 = Color3.fromRGB, Vector3.new

local list = {
	{ 3.338, 0.622 },
	{ 4.051, 0.48 },
	{ 4.875, 0.569 },
	{ 5.411, 0.748 },
	{ 5.593, 0.844 },
	{ 5.655, 0.88 },
	{ 5.706, 0.827 },
	{ 5.922, 0.729 },
	{ 6.369, 0.639 },
	{ 7.11, 0.58 },
	{ 10.1, 0.455 },
	{ 11.94, 0.343 },
	{ 12.86, 0.184 },
	{ 13.55, 0 },
}
local function half(x)
	if x <= list[1][1] then return list[1][2] end
	for i = 1, #list - 1 do
		local item, item2 = list[i], list[i + 1]
		if x <= item2[1] then
			return item[2] + (item2[2] - item[2]) * (x - item[1]) / (item2[1] - item[1])
		end
	end
	return 0
end
local function sm(tail, p, p2): number
	local clamped = math.clamp((p2 - tail) / (p - tail), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end
local function ns(...): NumberSequence
	local numberSequenceKeypoints = {}
	for k, v in { ... } do
		numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(v[1], v[2], v[3] or 0)
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function cs(...): ColorSequence
	local colorSequenceKeypoints = {}
	for k, v in { ... } do
		colorSequenceKeypoints[k] = ColorSequenceKeypoint.new(v[1], v[2])
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

GreatswordAura.Palettes = {
	Eternal = {
		deep = fromRGB(78, 12, 190), main = fromRGB(142, 44, 255), hot = fromRGB(216, 164, 255), dark = fromRGB(10, 4, 18), sootA = fromRGB(26, 8, 48),
		sootB = fromRGB(26, 8, 46), sootC = fromRGB(52, 18, 96), sootD = fromRGB(20, 8, 36),
		bolt = fromRGB(190, 120, 255), low = fromRGB(116, 26, 240), high = fromRGB(196, 120, 255), le = 1, fire = 2.2, corona = 2.4,
	},
	Stille = {
		deep = fromRGB(255, 118, 2), main = fromRGB(255, 172, 32), hot = fromRGB(255, 244, 200), dark = fromRGB(18, 11, 2), sootA = fromRGB(58, 40, 6),
		sootB = fromRGB(48, 32, 5), sootC = fromRGB(104, 76, 14), sootD = fromRGB(44, 30, 5),
		bolt = fromRGB(255, 236, 176), low = fromRGB(255, 184, 60), high = fromRGB(255, 238, 190), le = 0.7, fire = 1.4, corona = 1.7, mass = 1.25,
		birth = fromRGB(255, 206, 84),
	},
}
function GreatswordAura.Start(instance, key)
	local handle = instance:WaitForChild("Handle", 10)
	if not handle then return function() end end
	local energy = instance:WaitForChild("Energy", 5)
	local scale = instance:GetScale()
	local instances = {}
	local random = Random.new()
	local color = energy and energy.Color
	local function new(className, items, parent)
		local instance = Instance.new(className)

		for k, item in items do
			instance[k] = item
		end
		instance.Archivable = false
		instance.Parent = parent or handle
		table.insert(instances, instance)
		return instance
	end
	local function att(cframe)
		return new("Attachment", { CFrame = cframe })
	end
	local function volume(cframe, vector3)
		local part1 = new("Part", {
			Size = vector3 * scale,
			Transparency = 1,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			Massless = true,
			CastShadow = false,
			CFrame = handle.CFrame * (cframe.Rotation + cframe.Position * scale),
		}, instance)
		new("WeldConstraint", { Part0 = handle, Part1 = part1 }, part1)
		return part1
	end
	local function billboard(p, p2, image, imageColor, imageTransparency, brightness, p3)
		local billboardGui = new("BillboardGui", {
			Adornee = att(CFrame.new(0, p * scale, 0)),
			Size = UDim2.fromScale(p2 * scale, p2 * scale),
			LightInfluence = 0,
			Brightness = brightness,
			StudsOffset = newVector3(0, 0, p3 * scale),
			MaxDistance = 160,
		})
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Image = image,
			ImageColor3 = imageColor,
			ImageTransparency = imageTransparency,
		}, billboardGui), billboardGui
	end
	local list = {}
	local particleEmitters = {}
	local eternal = GreatswordAura.Palettes[key] or GreatswordAura.Palettes.Eternal
	local function P(parent, state, flag)
		state.LightInfluence = 0
		if eternal.mass and state.Name ~= "Embers" then
			local numberSequenceKeypoints = {}
			for k, keypoint in state.Size.Keypoints do
				numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
					keypoint.Time,
					keypoint.Value * eternal.mass,
					keypoint.Envelope * eternal.mass
				)
			end
			state.Size = NumberSequence.new(numberSequenceKeypoints)
		end
		local particleEmitter = new("ParticleEmitter", state, parent)
		if flag then table.insert(particleEmitters, particleEmitter) end
		return particleEmitter
	end

	local function ribbon(data)
		local n = data.n
		local list = {}
		local list2 = {}
		for i = 0, n do
			list[i] = att(CFrame.new())
		end
		local function fade(p, p2: number)
			return 1 - (1 - p2) * sm(0, 0.16, p) * (1 - sm(data.tail or 0.72, 1, p))
		end
		local function col(x)
			return x < 0.5 and data.c[1]:Lerp(data.c[2], x * 2) or data.c[2]:Lerp(data.c[3], x * 2 - 1)
		end
		for i = 1, n do
			local children = (i - 1) / n
			local fraction = i / n
			local v = ({})
			local function beam(faceCamera, texture, brightness, lightEmission, p, zOffset)
				return new("Beam", {
					Attachment0 = list[i - 1],
					Attachment1 = list[i],
					FaceCamera = faceCamera,
					Segments = if faceCamera then 24 else 14,
					LightInfluence = 0,
					LightEmission = lightEmission,
					Brightness = brightness,
					Texture = texture,
					TextureMode = Enum.TextureMode.Stretch,
					TextureLength = 1,
					TextureSpeed = 0,
					ZOffset = zOffset or 0,
					Color = ColorSequence.new(col(children), col(fraction)),
					Transparency = NumberSequence.new(fade(children, p), fade(fraction, p)),
				})
			end
			if data.band then
				v.band = beam(false, "", data.br or 1.6, data.le or 1, data.band, data.z)
			end
			if data.glow then
				v.glow = beam(true, "rbxassetid://91620203345093", data.gbr or 2.4, 1, data.glow, data.z)
			end
			list2[i] = v
		end
		local vectors = {}
		return function(x)
			for i = 0, n do
				local fraction = i / n
				local y = data.y0 + (data.y1 - data.y0) * fraction
				local v = (half(y) * 0.96 + (data.gap or 0.2))
					* sm(-0.1, 0.16, fraction)
					* (1 - 0.75 * sm(0.8, 1, fraction))
				local angle = data.phase + data.turns * (2 * math.pi) * fraction - data.spin * x
				if data.wild then
					v *= 1 + data.wild * math.noise(fraction * 2.6 - x * 0.55, data.seed, x * 0.35) * 1.6
					angle += data.wild * 2.2 * math.noise(fraction * 1.9 + x * 0.4, data.seed + 7)
				end
				vectors[i] = newVector3(math.cos(angle) * v, y, math.sin(angle) * v * 0.72)
			end
			local v
			for i = 0, n do
				local fraction = i / n
				local direction = (vectors[math.min(n, i + 1)] - vectors[math.max(0, i - 1)]).Unit
				list[i].CFrame = CFrame.fromMatrix(
					vectors[i] * scale,
					direction,
					(Vector3.yAxis - direction * direction.Y).Unit
				)
				local product = data.w
					* scale
					* math.sin(math.pi * math.clamp(fraction * 0.94 + 0.04, 0, 1)) ^ 0.6
					* (1 + (data.swell or 0) * math.sin(fraction * 9 - x * (data.flow or 3)))
				if i > 0 then
					local curveSize = (vectors[i] - vectors[i - 1]).Magnitude * scale / 3
					for k, beam in list2[i] do
						local gw = if k == "glow" then data.gw or 3 else 1
						local width0, width1 = v * gw, product * gw
						beam.CurveSize0 = curveSize
						beam.CurveSize1 = curveSize
						beam.Width0 = width0
						beam.Width1 = width1
					end
				end
				v = product
			end
		end
	end

	local function edges(callback)
		for i = -1, 1, 2 do
			for _, v in { { 3.75, 5.55 }, { 5.95, 13.1 } } do
				local vector3 = newVector3(i * half(v[1]), v[1], 0)
				local vector3_2 = newVector3(i * half(v[2]), v[2], 0)
				local direction = (vector3_2 - vector3).Unit
				callback(
					volume(
						CFrame.fromMatrix(
							(vector3 + vector3_2) / 2,
							direction:Cross(Vector3.zAxis),
							direction,
							Vector3.zAxis
						),
						newVector3(0.1, (vector3_2 - vector3).Magnitude, 0.1)
					),
					(vector3_2 - vector3).Magnitude,
					i
				)
			end
		end
	end
	local numberRange = NumberRange.new(-98, -82)
	local grid4x4, oneShot, velocityParallel = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot, Enum.ParticleOrientation.VelocityParallel

	local deep, main, hot, dark = eternal.deep, eternal.main, eternal.hot, eternal.dark

	edges(function(parent, p)
		P(parent, {
			Name = "BlackSmoke",
			Texture = "rbxassetid://136320211898215",
			FlipbookLayout = grid4x4,
			FlipbookMode = oneShot,
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-60, 60),
			EmissionDirection = Enum.NormalId.Top,
			Rate = 1.5 * p,
			Lifetime = NumberRange.new(0.6, 0.95),
			Speed = NumberRange.new(1 * scale, 2.2 * scale),
			SpreadAngle = Vector2.new(20, 20),
			LightEmission = 0,
			ZOffset = -0.45,
			LockedToPart = true,
			Size = ns({ 0, 0.5 * scale }, { 0.5, 1.35 * scale, 0.35 * scale }, { 1, 1.7 * scale }),
			Color = cs({ 0, eternal.sootA }, { 1, dark }),
			Transparency = ns({ 0, 1 }, { 0.2, 0.25 }, { 0.65, 0.5 }, { 1, 1 }),
		}, true)
		P(parent, {
			Name = "Flame",
			Texture = "rbxassetid://81578126038290",
			FlipbookLayout = grid4x4,
			FlipbookMode = oneShot,
			Orientation = velocityParallel,
			EmissionDirection = Enum.NormalId.Top,
			Rate = 2.5 * p,
			Rotation = numberRange,
			Lifetime = NumberRange.new(0.4, 0.7),
			Speed = NumberRange.new(1.4 * scale, 3 * scale),
			SpreadAngle = Vector2.new(16, 16),
			LightEmission = eternal.le,
			Brightness = eternal.fire,
			ZOffset = -0.2,
			LockedToPart = true,
			Size = ns({ 0, 0.7 * scale }, { 0.4, 1.55 * scale, 0.35 * scale }, { 1, 0.8 * scale }),
			Color = cs({ 0, eternal.birth or hot }, { 0.3, main }, { 1, deep }),
			Transparency = ns({ 0, 0.35 }, { 0.25, 0.1 }, { 0.75, 0.3 }, { 1, 1 }),
		})
	end)

	for _, data in {
		{
			n = 6,
			y0 = 2.3,
			y1 = 13.9,
			turns = 1.55,
			phase = 0,
			spin = 1.5,
			w = 0.3,
			band = 0.3,
			glow = 0.25,
			gw = 3.4,
			c = { deep, main, hot },
			wild = 0.42,
			seed = 1.7,
			swell = 0.35,
			flow = 4,
		},
		{
			n = 6,
			y0 = 2.2,
			y1 = 13.4,
			turns = -1.3,
			phase = 2.4,
			spin = -1.15,
			w = 0.24,
			band = 0.38,
			glow = 0.3,
			gw = 3.4,
			c = { hot, main, deep },
			wild = 0.48,
			seed = 5.2,
			swell = 0.4,
			flow = 3.1,
		},
		{
			n = 7,
			y0 = 2.4,
			y1 = 14.1,
			turns = 2.05,
			phase = 4.2,
			spin = 2.3,
			w = 0.42,
			glow = 0.1,
			gw = 1,
			gbr = 2.8,
			c = { main, hot, hot },
			wild = 0.5,
			seed = 9.4,
			gap = 0.32,
		},
		{
			n = 6,
			y0 = 2.6,
			y1 = 13.7,
			turns = 1.5,
			phase = -0.65,
			spin = 1.42,
			w = 0.6,
			band = 0.22,
			le = 0,
			br = 1,
			z = -0.35,
			c = { dark, eternal.sootB, dark },
			wild = 0.5,
			seed = 2.6,
			swell = 0.45,
			flow = 2.4,
			gap = 0.3,
		},
	} do
		table.insert(list, ribbon(data))
	end
	local part1 = volume(CFrame.new(0, 7.8, 0), Vector3.new(1.2, 8.6, 0.4))
	local part1_2 = volume(CFrame.new(0, 2.2, 0) * CFrame.Angles(math.rad(90), 0, 0), Vector3.new(2.1, 0.1, 2.1))
	P(part1, {
		Name = "Smoke",
		Texture = "rbxassetid://136320211898215",
		FlipbookLayout = grid4x4,
		FlipbookMode = oneShot,
		Rate = 9,
		Lifetime = NumberRange.new(1.1, 1.9),
		Speed = NumberRange.new(0.2, 0.8),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0.2, 1.5, 0),
		Drag = 1,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-45, 45),
		LightEmission = 0,
		ZOffset = -0.9,
		Size = ns({ 0, 0.7 * scale }, { 0.5, 1.9 * scale, 0.5 * scale }, { 1, 2.8 * scale }),
		Color = cs({ 0, eternal.sootC }, { 0.35, eternal.sootD }, { 1, dark }),
		Transparency = ns({ 0, 1 }, { 0.2, 0.35 }, { 0.6, 0.6 }, { 1, 1 }),
	})
	P(part1_2, {
		Name = "Corona",
		Texture = "rbxassetid://81578126038290",
		FlipbookLayout = grid4x4,
		FlipbookMode = oneShot,
		Orientation = velocityParallel,
		Shape = Enum.ParticleEmitterShape.Disc,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Rate = 28,
		Rotation = numberRange,
		Lifetime = NumberRange.new(0.35, 0.65),
		Speed = NumberRange.new(1.6 * scale, 3.4 * scale),
		SpreadAngle = Vector2.new(10, 10),
		LightEmission = eternal.le,
		Brightness = eternal.corona,
		LockedToPart = true,
		ZOffset = -0.2,
		Size = ns({ 0, 0.7 * scale }, { 0.4, 1.7 * scale, 0.3 * scale }, { 1, 0.7 * scale }),
		Color = cs({ 0, eternal.birth or hot }, { 0.35, main }, { 1, deep }),
		Transparency = ns({ 0, 0.3 }, { 0.4, 0.1 }, { 1, 1 }),
	})
	P(part1, {
		Name = "Embers",
		Texture = "rbxassetid://105421136078343",
		Rate = 10,
		Lifetime = NumberRange.new(1, 2.1),
		Speed = NumberRange.new(0.4, 1.8),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0.3, 1.9, 0),
		Drag = 0.7,
		LightEmission = 1,
		Brightness = 4,
		Size = ns({ 0, 0.17 * scale, 0.06 * scale }, { 0.7, 0.11 * scale }, { 1, 0 }),
		Color = cs({ 0, hot }, { 0.5, main }, { 1, deep }),
		Transparency = ns({ 0, 0 }, { 0.7, 0.1 }, { 1, 1 }),
	}, true)
	local guiObject = billboard(2.2, 4.4, "rbxassetid://112127736032554", main, 0.35, 1.6, -0.6)
	local guiObject2 = billboard(2.2, 1.7, "rbxassetid://112127736032554", hot, 0.3, 2, -0.25)
	local pointLight = new(
		"PointLight",
		{ Color = main, Range = 9, Brightness = 1, Shadows = false },
		att(CFrame.new(0, 2.2 * scale, 0.8 * scale))
	)

	local list2 = {}
	for i = 1, 2 do
		local v = { on = 0, next = i * 0.4, pts = {}, seg = {} }
		for j = 1, 6 do
			v.pts[j] = att(CFrame.new())
		end

		for j = 1, 5 do
			v.seg[j] = new("Beam", {
				Attachment0 = v.pts[j],
				Attachment1 = v.pts[j + 1],
				FaceCamera = true,
				Segments = 1,
				Width0 = (0.11 - j * 0.012) * scale,
				Width1 = (0.098 - j * 0.012) * scale,
				LightEmission = 1,
				LightInfluence = 0,
				Brightness = 5,
				Color = ColorSequence.new(eternal.bolt),
				Transparency = NumberSequence.new(0),
				Enabled = false,
			})
		end
		list2[i] = v
	end
	local function shape(data)
		local vector3, vector3_2

		if data.seal then
			vector3 = newVector3(math.cos(data.q) * 0.35, math.sin(data.q) * 0.45 + 2.2, 0)
			vector3_2 = newVector3(math.cos(data.q + data.bend) * 1.9, math.sin(data.q + data.bend) * 1.9 + 2.2, 0.2)
		else
			vector3 = newVector3(data.side * half(data.y) * 0.9, data.y, 0)
			vector3_2 = newVector3(data.side * (half(data.y + data.reach) + 0.35), data.y + data.reach, 0.25)
		end

		for i = 1, 6 do
			local alpha = (i - 1) / 5
			local max = if i == 1 or i == 6 then 0 else 0.24
			data.pts[i].Position = (
				vector3:Lerp(vector3_2, alpha)
				+ newVector3(
					random:NextNumber(-max, max),
					random:NextNumber(-max, max),
					random:NextNumber(-max, max) * 0.6
				)
			)
				* scale
		end
	end
	table.insert(list, function(x)
		local v = 0
		for _, data in list2 do
			if data.next <= x then
				data.seal = random:NextNumber() < 0.4
				data.q = random:NextNumber(0, 2 * math.pi)
				data.side = if random:NextNumber() < 0.5 then -1 else 1
				data.y = random:NextNumber(3.8, 10)
				data.reach = random:NextNumber(1.7, 2.9)
				data.bend = random:NextNumber(-0.5, 0.5)
				data.on = x + random:NextNumber(0.13, 0.22)
				data.next = x + random:NextNumber(0.4, 1.2)
				data.re = 0
			end
			local enabled = x < data.on
			if enabled and data.re <= x then
				shape(data)
				data.re = x + 0.045
			end
			for _, v2 in data.seg do
				v2.Enabled = enabled
			end
			if enabled then v = 1 end
		end

		local v2 = x % 1.7 / 1.7
		local v3 = math.exp(-((v2 - 0.08) / 0.05) ^ 2) + math.exp(-((v2 - 0.27) / 0.06) ^ 2) * 0.6
		v3 = math.clamp(v3 + 0.18 * math.noise(x * 3.1, 2.2) + v * 0.3, 0, 1)
		guiObject.ImageTransparency = 0.46 - v3 * 0.28
		guiObject.Size = UDim2.fromScale(v3 * 0.2 + 0.82, v3 * 0.2 + 0.82)
		guiObject2.ImageTransparency = 0.45 - v3 * 0.3
		pointLight.Brightness = v3 * 1.1 + 0.8 + v * 0.5
		if energy then energy.Color = eternal.low:Lerp(eternal.high, v3 * 0.75) end
	end)

	local startTime = os.clock()
	local done = false
	local lastEnabled = true
	local lastValue = false
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local currentCamera = workspace.CurrentCamera
		local distance = currentCamera and (currentCamera.CFrame.Position - handle.Position).Magnitude or 0
		local enabled, flag = distance < 120, distance > 55
		if enabled ~= lastEnabled then
			lastEnabled = enabled

			for _, instance in instances do
				if instance:IsA("Beam") or instance:IsA("ParticleEmitter") or instance:IsA("BillboardGui") then
					instance.Enabled = enabled
				end
			end
		end

		if flag ~= lastValue then
			lastValue = flag

			for _, particleEmitter in particleEmitters do
				particleEmitter.Enabled = lastEnabled and not flag
			end
		end

		if not lastEnabled then return end
		local elapsed = os.clock() - startTime

		for _, item in list do
			item(elapsed)
		end
	end)
	return function()
		if done then return end
		done = true
		renderSteppedConnection:Disconnect()
		for i = #instances, 1, -1 do
			instances[i]:Destroy()
		end
		if energy then energy.Color = color end
	end
end
return GreatswordAura