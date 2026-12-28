local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DiscoStage = {}
local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(16, 14, 24)
local function hsv(p: number, saturation, value: number): Color3
	return Color3.fromHSV(p % 1, saturation, value)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function new(className, items, parent)
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function part(items, parent)
	local part2 = new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
		Material = Enum.Material.SmoothPlastic,
	})
	for k, item in pairs(items) do
		part2[k] = item
	end
	part2.Parent = parent
	return part2
end
local function ground(x, z, p)
	local raycastResult = Workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -60, 0))
	return if raycastResult and raycastResult.Position.Y < 14 then raycastResult.Position.Y else p
end

function DiscoStage.Places(self)
	self.AvatarScale = 10
	self.StageCenter, self.StageSize = Vector3.new(0, 23, -75), Vector2.new(58, 30)
	self.AvatarGround = Vector3.new(0, 24.62, -78.5)
	self.AvatarFace = Vector3.new(0, 23, 60)
	self.BallPos, self.BallRadius = Vector3.new(34, 57, -48), 7
	self.BeamCenter, self.BeamRadius = Vector3.new(0, 8.6, 30), 38
end
local mobiles = {
	full = { grid = 9, cell = 8, bars = 15, lasers = 6, jets = 4, rain = 34 },
	mobile = { grid = 7, cell = 10, bars = 9, lasers = 3, jets = 2, rain = 12 },
	perf = { grid = 5, cell = 14, bars = 0, lasers = 0, jets = 0, rain = 0 },
}

function DiscoStage.Build(data, data2)
	local mobile = mobiles[data.tier] or mobiles.mobile
	local folder = data.folder
	local folder2 = new("Folder", { Name = "Stage2" }, folder)
	local functions = {}
	local raycastResult = Workspace:Raycast(Vector3.new(0, 40, 34), Vector3.new(0, -60, 0))
	local vector3 = Vector3.new(
		0,
		(if raycastResult and raycastResult.Position.Y < 14 then raycastResult.Position.Y else 8) + 0.05,
		34
	)
	local list = {}
	for i = 1, mobile.grid do
		for j = 1, mobile.grid do
			local x = (i - (mobile.grid + 1) / 2) * mobile.cell
			local product = (j - (mobile.grid + 1) / 2) * mobile.cell
			local part2 = part({
				Name = "Field",
				Size = Vector3.new(mobile.cell - 0.5, 0.1, mobile.cell - 0.5),
				Material = Enum.Material.Neon,
				Color = color,
				Transparency = 1,
				CFrame = CFrame.new(vector3 + Vector3.new(x, 0, product)),
			}, folder2)
			list[#list + 1] = {
				p = part2,
				r = math.sqrt(x * x + product * product) / mobile.cell,
				a = math.atan2(product, x) / (2 * math.pi),
				i = i,
				j = j,
			}
		end
	end

	local cframe = CFrame.lookAt(
		data2.StageCenter,
		Vector3.new(data2.AvatarFace.X, data2.StageCenter.Y, data2.AvatarFace.Z)
	)
	local list2 = {}

	for i, v in ipairs({ { 52, 25, 1.6 }, { 42, 18, 1.8 }, { 26, 10, 2 } }) do
		part({
			Name = "Hull",
			Size = Vector3.new(v[1], v[3], v[2]),
			Color = Color3.fromRGB(34 - i * 6, 30 - i * 5, 48 - i * 8),
			CFrame = cframe * CFrame.new(0, -0.3 - 1.7 * i, 0),
		}, folder2)
	end

	local part2 = part({
		Name = "KeyLight",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = cframe * CFrame.new(0, 30, -24),
	}, folder2)
	new("PointLight", { Range = 60, Brightness = 3.2, Color = Color3.fromRGB(255, 240, 224), Shadows = false }, part2)

	local list3 = {}
	for _, v in ipairs({
		{ 0, -15.2, 58.6, 0.5 },
		{ 0, 15.2, 58.6, 0.5 },
		{ -29.2, 0, 0.5, 30.6 },
		{ 29.2, 0, 0.5, 30.6 },
	}) do
		list3[#list3 + 1] = part({
			Name = "Rim",
			Size = Vector3.new(v[3], 1.1, v[4]),
			Material = Enum.Material.Neon,
			CFrame = cframe * CFrame.new(v[1], 0.7, v[2]),
		}, folder2)
	end
	local list4 = {}
	if data.tier ~= "perf" then
		for _, x in ipairs({ -19, 19 }) do
			local part3 = part({
				Name = "FallTop",
				Size = Vector3.new(0.2, 0.2, 0.2),
				Transparency = 1,
				CFrame = cframe * CFrame.new(x, -3, 0),
			}, folder2)
			local part4 = part({
				Name = "FallEnd",
				Size = Vector3.new(0.2, 0.2, 0.2),
				Transparency = 1,
				CFrame = cframe * CFrame.new(x, -15.5, 0),
			}, folder2)
			list4[#list4 + 1] = new("Beam", {
				Attachment0 = new("Attachment", {}, part3), Attachment1 = new("Attachment", {}, part4), Texture = "rbxassetid://112127736032554",
				TextureMode = Enum.TextureMode.Stretch, FaceCamera = true, Segments = 10, LightEmission = 1, LightInfluence = 0, Width0 = 7, Width1 = 15,
				Brightness = 1.6,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, part3)
		end
	end
	local cframe2 = cframe * CFrame.new(0, 1.62, -9)
	part({
		Name = "Desk",
		Size = Vector3.new(34, 17.4, 8),
		Color = Color3.fromRGB(24, 20, 36),
		CFrame = cframe2 * CFrame.new(0, 8.7, 0),
	}, folder2)
	part({
		Name = "DeskTop",
		Size = Vector3.new(36, 1.2, 10),
		Color = Color3.fromRGB(40, 36, 56),
		CFrame = cframe2 * CFrame.new(0, 18, 0),
	}, folder2)
	local part3 = part({
		Name = "DeskEdge",
		Size = Vector3.new(36.3, 0.5, 10.3),
		Material = Enum.Material.Neon,
		CFrame = cframe2 * CFrame.new(0, 17.2, 0),
	}, folder2)
	local part4 = part({
		Name = "Panel",
		Size = Vector3.new(31, 13.6, 0.3),
		Color = Color3.fromRGB(8, 6, 16),
		CFrame = cframe2 * CFrame.new(0, 8.6, -4.2),
	}, folder2)
	local surfaceGui = new("SurfaceGui", {
		Name = "Sign",
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 8,
		LightInfluence = 0,
		Brightness = 1.6,
		Active = false,
	}, part4)
	local textLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromScale(0.94, 0.7),
		Font = Enum.Font.FredokaOne,
		Text = "DJ STILLE",
		TextScaled = true,
		TextColor3 = white,
	}, surfaceGui)
	new("UIStroke", { Color = color, Thickness = 4, LineJoinMode = Enum.LineJoinMode.Round }, textLabel)
	local uiGradient = new("UIGradient", {}, textLabel)
	local uiScale = new("UIScale", {}, textLabel)
	local guiObjects = {}
	for i = 1, 21 do
		guiObjects[i] = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale((i - 0.5) * 0.94 / 21 + 0.03, 0.97),
			Size = UDim2.fromScale(0.034, 0.1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
		}, surfaceGui)
	end

	local list5 = {}
	for _, v in ipairs({ -1, 1 }) do
		local cframe3 = cframe2 * CFrame.new(9.5 * v, 18.9, 0) * CFrame.Angles(0, 0, math.rad(90))
		part({
			Name = "DeckRing",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.5, 8.8, 8.8),
			Material = Enum.Material.Neon,
			CFrame = cframe3,
		}, folder2).Name = "DeckRing" .. v
		local disc = part({
			Name = "Disc",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.75, 8, 8),
			Color = Color3.fromRGB(14, 12, 20),
			CFrame = cframe3,
		}, folder2)
		local label = part({
			Name = "DiscLabel",
			Size = Vector3.new(0.9, 3.6, 1),
			Material = Enum.Material.Neon,
			CFrame = cframe3,
		}, folder2)
		list5[#list5 + 1] = {
			c = cframe3,
			disc = disc,
			label = label,
			ring = folder2:FindFirstChild("DeckRing" .. v),
			s = v,
			a = 0,
		}
	end
	for i = -2, 2 do
		part({
			Name = "Knob",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.8, 1, 1),
			Material = Enum.Material.Neon,
			Color = hsv(i * 0.12 + 0.1, 0.7, 1),
			CFrame = cframe2 * CFrame.new(i * 1.7, 18.9, 0.8) * CFrame.Angles(0, 0, math.rad(90)),
		}, folder2)
	end
	if mobile.bars > 0 then
		part(
			{
				Name = "Rail",
				Size = Vector3.new(52, 1.4, 1.6),
				Color = color,
				CFrame = cframe * CFrame.new(0, 2.22, 13),
			},
			folder2
		)
		for i = 1, mobile.bars do
			local x = (i - (mobile.bars + 1) / 2) * (50 / mobile.bars)
			local part5 = part({
				Name = "Bar",
				Size = Vector3.new(50 / mobile.bars - 0.45, 1, 0.7),
				Material = Enum.Material.Neon,
				Color = hsv(i / mobile.bars, 0.8, 1),
				CFrame = cframe * CFrame.new(x, 2.5, 13),
			}, folder2)
			list2[i] = { p = part5, x = x, h = 1, k = math.abs(x) / 25 }
		end
	end
	local list6 = {}
	for _, v in ipairs({ -1, 1 }) do
		local cframe3 = cframe * CFrame.new(23.4 * v, 1.62, -4) * CFrame.Angles(0, -0.2 * v, 0)
		for i = 0, 1 do
			part({
				Name = "Speaker",
				Size = Vector3.new(9, 9.4, 7),
				Color = Color3.fromRGB(26, 24, 34),
				CFrame = cframe3 * CFrame.new(0, i * 9.6 + 4.7, 0),
			}, folder2)

			part({
				Name = "SpeakerEdge",
				Size = Vector3.new(9.2, 0.4, 7.2),
				Material = Enum.Material.Neon,
				Color = Color3.fromHSV(0.8, 0.7, 1),
				CFrame = cframe3 * CFrame.new(0, i * 9.6 + 9.5, 0),
			}, folder2)
			local cframe4 = cframe3 * CFrame.new(0, i * 9.6 + 4.7, -3.55) * CFrame.Angles(0, math.rad(90), 0)
			local ring = part({
				Name = "Ring",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.3, 7.8, 7.8),
				Material = Enum.Material.Neon,
				Color = white,
				CFrame = cframe4,
			}, folder2)
			local cone = part({
				Name = "Cone",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.5, 6.9, 6.9),
				Color = Color3.fromRGB(44, 42, 56),
				CFrame = cframe4 * CFrame.new(0, 0, 0),
			}, folder2)
			local cap = part({
				Name = "Cap",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.8, 2.7, 2.7),
				Color = Color3.fromRGB(20, 18, 28),
				CFrame = cframe4,
			}, folder2)
			list6[#list6 + 1] = { ring = ring, cone = cone, cap = cap, c0 = cframe4, out = cframe3.LookVector }
		end
	end

	local list7 = {}
	if mobile.lasers > 0 then
		for _, v in ipairs({ -1, 1 }) do
			local vector3_2 = Vector3.new(27 * v, 44, -60)
			local part5 = part({
				Name = "LaserHub",
				Size = Vector3.new(0.2, 0.2, 0.2),
				Transparency = 1,
				CFrame = CFrame.lookAt(vector3_2, Vector3.new(0, 30, 60)),
			}, folder2)
			local attachment0 = new("Attachment", {}, part5)
			local list8 = {}
			for i = 1, mobile.lasers do
				local attachment1 = new("Attachment", {}, part5)
				local b = new("Beam", {
					Attachment0 = attachment0, Attachment1 = attachment1, FaceCamera = true, Segments = 12, LightEmission = 1, LightInfluence = 0,
					Width0 = 0.3, Width1 = 0.55, Brightness = 3, Texture = "", Enabled = false,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.05),
						NumberSequenceKeypoint.new(0.75, 0.35),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}, part5)
				list8[i] = {
					a = attachment1,
					b = b,
					k = (i - (mobile.lasers + 1) / 2) / math.max(1, (mobile.lasers - 1) / 2),
				}
			end
			list7[#list7 + 1] = { list = list8, s = v }
		end
	end

	local list8 = {}
	for i = 1, mobile.jets do
		local x = (i - (mobile.jets + 1) / 2) * (50 / math.max(1, mobile.jets - 1))
		local part5 = part({
			Name = "Jet",
			Size = Vector3.new(0.4, 0.4, 0.4),
			Transparency = 1,
			CFrame = cframe * CFrame.new(x, 1.6, -14),
		}, folder2)
		list8[i] = new("ParticleEmitter", {
			Texture = "rbxassetid://134312287067037", Rate = 0, Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(56, 84), SpreadAngle = Vector2.new(5, 5),
			EmissionDirection = Enum.NormalId.Top, Drag = 2.6, LightEmission = 0.35, LightInfluence = 0, Brightness = 1.4,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 12) }), Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.35),
				NumberSequenceKeypoint.new(0.5, 0.65),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		}, part5)
	end
	local emitters = {}
	if mobile.rain > 0 then
		local part5 = part({
			Name = "PaperSky",
			Size = Vector3.new(96, 1, 80),
			Transparency = 1,
			CFrame = CFrame.new(0, 52, 22),
		}, folder2)
		for i = 1, 4 do
			emitters[i] = new("ParticleEmitter", {
				Texture = "rbxasset://textures/ui/GuiImagePlaceholder.png", Rate = 0, Lifetime = NumberRange.new(5, 7), Speed = NumberRange.new(3, 6),
				EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(30, 30), Acceleration = Vector3.new(0, -4, 0), Drag = 0.6,
				LightEmission = 0.3, LightInfluence = 0,
				Color = ColorSequence.new(hsv(i / 4 + 0.05, 0.75, 1)), Size = NumberSequence.new(0.42), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-260, 260),
				Squash = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.25, 2),
					NumberSequenceKeypoint.new(0.5, -1),
					NumberSequenceKeypoint.new(0.75, 2),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}, part5)
			emitters[i].Texture = "rbxassetid://126829075398082"
		end
	end

	local primaryPart
	local descendants = {}
	if data.tier ~= "perf" and data.ball and data.ball.Parent then
		local discoBall2 = data.ball.Parent:Clone()
		discoBall2.Name = "DiscoBall2"
		for _, descendant in ipairs(discoBall2:GetDescendants()) do
			if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Attachment") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") and descendant.Material == Enum.Material.Neon then
				descendants[#descendants + 1] = descendant
			end
		end
		discoBall2.Parent = folder2
		primaryPart = discoBall2.PrimaryPart or discoBall2:FindFirstChild("Core")
	end

	local parts = {}
	local lastValue = -1
	for _, part5 in ipairs(data.folder:GetDescendants()) do
		if
			part5:IsA("BasePart")
			and part5.Name ~= "Field"
			and part5.Transparency < 1
			and not part5:FindFirstAncestor("DiscoBall")
			and not part5:FindFirstAncestor("DiscoBall2")
		then
			parts[#parts + 1] = part5
		end
	end
	local clamped = 0
	function functions.Hidden()
		return clamped
	end
	function functions.Fade(p, value: number?)
		local localPlayer = game:GetService("Players").LocalPlayer
		local isThrowing = localPlayer:GetAttribute("IsThrowing") == true
			or localPlayer:GetAttribute("InThrowCinematic") == true
		clamped = math.clamp(clamped + (if isThrowing then value or 0.016 else -(value or 0.016)) * 4, 0, 1)
		p *= 1 - clamped
		if math.abs(p - lastValue) < 0.01 and (p == 1) == (lastValue == 1) and (p == 0) == (lastValue == 0) then
			return
		end
		lastValue = p
		for _, part5 in ipairs(parts) do
			part5.LocalTransparencyModifier = 1 - p
		end
		surfaceGui.Enabled = p > 0.6
		for _, item in ipairs(list4) do
			item.Enabled = p > 0.5
		end
	end

	local v
	local avatarScale = data2.AvatarScale
	local function rig(data): boolean
		local model = data.model
		local function motor(childName): Instance?
			local motor6D = model:FindFirstChild(childName, true)
			return if motor6D and motor6D:IsA("Motor6D") then motor6D else nil
		end
		local dict = {}
		for _, childName in ipairs({
			"Root", "Waist", "Neck", "RightShoulder", "RightElbow", "RightWrist", "LeftShoulder", "LeftElbow",
			"LeftWrist",
		}) do
			local joint = motor(childName)
			if not joint then return false end
			dict[childName] = { m = joint, c0 = joint.C0, c1 = joint.C1 }
		end

		for _, v2 in ipairs({ "Right", "Left" }) do
			local entry = dict[v2 .. "Shoulder"]
			local entry2 = dict[v2 .. "Elbow"]
			local entry3 = dict[v2 .. "Wrist"]
			entry.len = (entry2.c0.Position - entry.c1.Position).Magnitude
			entry2.len = (entry3.c0.Position - entry2.c1.Position).Magnitude + model[v2 .. "Hand"].Size.Y * 0.45
		end
		dict.model = model

		local head = model:FindFirstChild("Head")
		local min = math.min(head.Size.X, 1.25 * avatarScale)
		local hp = {}
		local function add(size, cf, neon, shape)
			local part5 = part({
				Name = "Headphones",
				Shape = shape or Enum.PartType.Block,
				Size = size,
				Color = Color3.fromRGB(24, 22, 32),
				Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			}, folder2)
			hp[#hp + 1] = { p = part5, cf = cf, neon = neon }
			parts[#parts + 1] = part5
			part5.LocalTransparencyModifier = 1
		end
		for _, v2 in ipairs({ -1, 1 }) do
			add(
				Vector3.new(0.2, 0.66, 0.66) * avatarScale,
				CFrame.new((min / 2 + 0.1 * avatarScale) * v2, 0, 0),
				false,
				Enum.PartType.Cylinder
			)
			add(
				Vector3.new(0.1, 0.5, 0.5) * avatarScale,
				CFrame.new((min / 2 + 0.2 * avatarScale) * v2, 0, 0),
				true,
				Enum.PartType.Cylinder
			)
			add(
				Vector3.new(0.12, 0.62, 0.2) * avatarScale,
				CFrame.new((min / 2 + 0.05 * avatarScale) * v2, 0.42 * avatarScale, 0) * CFrame.Angles(0, 0, 0.12 * v2),
				false
			)
		end
		for i = -2, 2 do
			local angle = i * 0.42
			add(
				Vector3.new(0.34, 0.13, 0.24) * avatarScale,
				CFrame.new(
					math.sin(angle) * (min / 2 + 0.03 * avatarScale),
					0.56 * avatarScale + math.cos(angle) * 0.24 * avatarScale,
					0
				)
					* CFrame.Angles(0, 0, -angle),
				false
			)
		end
		dict.hp = hp
		v = dict
		lastValue = -1
		return true
	end
	local function arm(p, cframe: CFrame, vector3: Vector3, vector: Vector3, value: number?)
		local entry = v[p .. "Shoulder"]
		local entry2 = v[p .. "Elbow"]
		local entry3 = v[p .. "Wrist"]
		local position = (cframe * entry.c0).Position
		local difference = vector3 - position
		local len, len2 = entry.len, entry2.len
		local magnitude = math.clamp(difference.Magnitude, math.abs(len - len2) + 0.3, (len + len2) * 0.995)
		local unit = difference.Unit
		local clamped = math.clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1)
		local direction = (vector - unit * vector:Dot(unit)).Unit
		local position2 = position + unit * (len * clamped) + direction * (len * math.sqrt(1 - clamped * clamped))
		local position3 = position + unit * magnitude
		local function along(position, position4): CFrame
			local direction2 = (position - position4).Unit
			local difference = direction - direction2 * direction:Dot(direction2)
			local v = if difference.Magnitude > 0.05 then difference.Unit else cframe.LookVector
			return CFrame.fromMatrix(Vector3.zero, direction2:Cross(v).Unit, direction2, v)
		end
		local cframe3 = along(position, position2)
		cframe3 += position - cframe3:VectorToWorldSpace(entry.c1.Position)
		local cframe4 = along(position2, position3)
		cframe4 += position2 - cframe4:VectorToWorldSpace(entry2.c1.Position)
		entry.m.C0 = CFrame.new(entry.c0.Position) * cframe:ToObjectSpace(cframe3).Rotation * entry.c1.Rotation
		entry2.m.C0 = CFrame.new(entry2.c0.Position) * cframe3:ToObjectSpace(cframe4).Rotation * entry2.c1.Rotation
		entry3.m.C0 = entry3.c0 * CFrame.Angles(value or 0, 0, 0)
	end
	local function mix(vector3: Vector3, vector3_2: Vector3, alpha: number): Vector3
		return vector3:Lerp(vector3_2, alpha)
	end

	function functions.DJ(data, cframe3: CFrame, p, p2, p3, p4, p5, _, flag, p6)
		if v == nil or v.model ~= data.model then
			if v == false then return end
			if not rig(data) then
				v = false
				warn("[Disco] the DJ has other joints")
				return
			end
		end
		if data.tracks then
			for _, track in pairs(data.tracks) do
				if track.track.IsPlaying then track.track:Stop(0) end
			end
		end

		local v2 = if flag then 0.4 else 1
		local product = math.exp(-p5 * 4) * v2
		local ratio = (p - p2) / (60 / data2.BPM)
		if p >= p3 then ratio = (p3 - p2) / (60 / data2.BPM) end

		local list = { "scratch", "sky", "decks", "pump" }
		local function moveAt(x)
			return x < 0 and "listen" or x < 8 and "sky" or list[math.floor((x - 8) / 16) % #list + 1]
		end
		local kind = p >= p3 and "sky" or moveAt(ratio)
		local v3 = if ratio < 0 then -99 elseif ratio < 8 then 0 else math.floor((ratio - 8) / 16) * 16 + 8
		local alpha = if p >= p3 then 1 else smooth((ratio - v3) / 1)
		local v4 = v3 <= 0 and "listen" or moveAt(v3 - 0.5)
		local product2 = math.sin(ratio * math.pi / 2) * v2

		local v5 = if ratio >= 0 and ratio < 1 then math.sin(ratio * math.pi) * 0.45 else 0
		local cframe4 = cframe3
			* CFrame.new(0.12 * avatarScale * product2, (product * -0.1 + v5) * avatarScale, 0)
			* CFrame.Angles(0, product2 * 0.13, 0)
		data.root.CFrame = cframe4
		local product3 = cframe4 * v.Root.c0 * v.Root.c1:Inverse()
		local lean = if kind == "listen" or kind == "scratch" or kind == "decks" then 0.2 else 0.02
		if v.lean == nil then v.lean = lean end
		v.lean += (lean - v.lean) * math.min(1, p6 * 6)
		local cframe5 = CFrame.Angles(-v.lean - product * 0.05, product2 * 0.1, product2 * 0.05)
		v.Waist.m.C0 = v.Waist.c0 * cframe5
		local cframe6 = product3 * v.Waist.c0 * cframe5 * v.Waist.c1:Inverse()
		local cframe7 = CFrame.Angles(
			(kind == "sky" and 0.16 or -0.1) - product * 0.2,
			product2 * -0.1,
			((kind == "scratch" or kind == "listen") and 0.12 or 0) - product2 * 0.06
		)
		v.Neck.m.C0 = v.Neck.c0 * cframe7
		local product4 = cframe6 * v.Neck.c0 * cframe7 * v.Neck.c1:Inverse()

		local list9 = {
			product4 * Vector3.new(0.95 * avatarScale, -0.1 * avatarScale, -0.1 * avatarScale),
			product4 * Vector3.new(-0.95 * avatarScale, -0.1 * avatarScale, -0.1 * avatarScale),
		}
		local item, item2 = list5[2], list5[1]

		local function deckAt(node, ry, y)
			return node.c.Position + (cframe * CFrame.Angles(0, ry, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, y * 0.5))
		end
		local position = (cframe6 * v.RightShoulder.c0).Position
		local position2 = (cframe6 * v.LeftShoulder.c0).Position
		local rightVector = cframe4.RightVector
		local lookVector = cframe4.LookVector
		local function hands(kind: string)
			if kind == "listen" then
				local ry = math.sin(p4 * math.pi / 2) * 0.5
				return
					item.c.Position + (cframe * CFrame.Angles(0, ry, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, 1)),
					list9[2]
			elseif kind == "scratch" then
				local ry = math.sin(p4 * math.pi * 2) * 0.9 * (p4 % 4 < 3 and 1 or 0.2)
				return
					item.c.Position + (cframe * CFrame.Angles(0, ry, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, 1.3)),
					list9[2]
			elseif kind == "decks" then
				local product5 = math.max(0, math.sin(p4 * math.pi)) * 4 * v2
				local flag = math.floor(p4) % 2 == 0
				local ry = product2 * 0.4
				local position3 = item.c.Position
					+ (cframe * CFrame.Angles(0, ry, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, 1))
					+ Vector3.yAxis * (if flag then product5 else 0)
				local ry2 = product2 * -0.4
				return
					position3,
					item2.c.Position + (cframe * CFrame.Angles(0, ry2, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, 1)) + Vector3.yAxis * (flag and 0 or product5)
			elseif kind == "pump" then
				local position3 = position + (rightVector * 5 + Vector3.yAxis * (product * 11 + 10) + lookVector * 5)
				local ry = math.sin(p4 * math.pi) * 0.6
				return
					position3,
					item2.c.Position + (cframe * CFrame.Angles(0, ry, 0)):VectorToWorldSpace(Vector3.new(0, 0.7, 1.1))
			end

			local v = product2 * 7
			return
				position + rightVector * (v + 5) + Vector3.yAxis * (product * 3 + 19) + lookVector * 3,
				position2 + rightVector * (v + -5) + Vector3.yAxis * (product * 3 + 19) + lookVector * 3
		end
		local v6, v7 = hands(kind)
		if alpha < 1 then
			local v8, v9 = hands(v4)
			v6 = mix(v8, v6, alpha)
			v7 = mix(v9, v7, alpha)
		end
		v.r = if v.r then v.r:Lerp(v6, math.min(1, p6 * 24)) else v6
		v.l = if v.l then v.l:Lerp(v7, math.min(1, p6 * 24)) else v7
		arm("Right", cframe6, v.r, rightVector * 1 - Vector3.new(0, 0.45, 0) - lookVector * 0.2)
		arm("Left", cframe6, v.l, rightVector * -1 - Vector3.new(0, 0.45, 0) - lookVector * 0.2)
		for _, v8 in ipairs(v.hp) do
			v8.p.CFrame = product4 * v8.cf
		end
		v.spin = if kind == "scratch" or kind == "listen" then math.sin(p4 * math.pi * 2) * 0.9 * 6 else nil
	end
	local OwnerShow
	pcall(function() OwnerShow = require(Shared:WaitForChild("OwnerShow", 5)) end)
	local lastValue2, lastValue3
	local flag = false

	local lastTime = 0

	function functions.Update(p, p2: number, _, p3: number, p4, p5: number, p6, p7, p8, flag2)
		local v2 = if flag2 then 0.3 else math.exp(-p4 * 4.2)
		local max = math.max(p6, p7 * 0.4)
		if os.clock() - lastTime > 0.045 then
			lastTime = os.clock()

			local remainder = math.floor(p3 / 16) % 3
			for _, item in ipairs(list) do
				local remainder2 = (p3 * 1 - item.r * 0.5) % 1
				local v3 = math.exp(-remainder2 * 3.2)
				local sum = p5
					+ (if remainder == 0 then item.r * 0.07 elseif remainder == 1 then item.a else (item.i + item.j) % 2 * 0.5 + item.r * 0.02)
				if flag2 then v3 = 0.5 end
				item.p.Color = hsv(sum, 0.78 - v3 * 0.3 * p6, v3 * 0.7 + 0.3)
				item.p.Transparency = 1 - max * (v3 * 0.34 + 0.42)
			end
			for i, item in ipairs(list6) do
				item.ring.Color = hsv(p5 + i * 0.13, 0.75, 1)
			end
			for i, item in ipairs(list3) do
				item.Color = hsv(p5 + i * 0.08, 0.8, 1)
			end
			part3.Color = hsv(p5 + 0.5, 0.7, 1)
			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, hsv(p5, 0.6, 1)),
				ColorSequenceKeypoint.new(0.5, hsv(p5 + 0.22, 0.5, 1)),
				ColorSequenceKeypoint.new(1, hsv(p5 + 0.44, 0.6, 1)),
			})
			for _, item in ipairs(list5) do
				item.ring.Color = hsv(p5 + 0.25 * item.s, 0.75, 1)
				item.label.Color = hsv(p5 + 0.5 + 0.2 * item.s, 0.55, 1)
			end
			for _, item in ipairs(list4) do
				item.Color = ColorSequence.new(hsv(p5 + 0.1, 0.7, 1))
			end
			if v then
				for _, v3 in ipairs(v.hp) do
					if v3.neon then
						v3.p.Color = hsv(p5 + 0.4, 0.8, 1)
					end
				end
			end
			for i, descendant in ipairs(descendants) do
				descendant.Color = hsv(p5 + 0.5 + i * 0.137, 0.75 * p6, 1)
			end
			for i, item in ipairs(list2) do
				item.p.Color = hsv(p5 + item.k * 0.35 + (i % 2 == 0 and 0.03 or 0), 0.8, 1)
			end
			for _, item in ipairs(list7) do
				for i, item2 in ipairs(item.list) do
					item2.b.Color = ColorSequence.new(hsv(p5 + (item.s < 0 and 0 or 0.5) + i * 0.04, 0.85, 1))
				end
			end
		end

		uiScale.Scale = 1 + v2 * 0.07 * p6
		for i, guiObject in ipairs(guiObjects) do
			local v3 = math.noise(i * 3.71, math.floor(p3 * 4) * 0.41) * 0.5 + 0.5
			guiObject.Size = UDim2.fromScale(0.034, 0.03 + 0.2 * v3 * (v2 * 0.65 + 0.35) * max)
			guiObject.BackgroundColor3 = hsv(p5 + i * 0.03, 0.75, 1)
		end
		for _, item in ipairs(list5) do
			item.a = p3 * math.pi / 2
			local rx = if item.s == 1 and v and v.spin then v.spin * 0.16 else item.a
			local cframe3 = item.c * CFrame.Angles(rx, 0, 0)
			item.label.CFrame = cframe3
		end
		if primaryPart and data.ball then
			local ballCFrame = data.ball.CFrame
			primaryPart.CFrame = CFrame.new(-ballCFrame.X, ballCFrame.Y, ballCFrame.Z)
				* CFrame.Angles(0, -p3 * math.pi / 8, 0)
		end

		local rounded = math.floor(p3 * 4)
		for i, item in ipairs(list2) do
			local v3 = math.noise(i * 7.13, rounded * 0.37) * 0.5 + 0.5
			local v4 = (13 + (p8 and 44 or 26) * (0.35 + 0.65 * v3) * (v2 * 0.6 + 0.4) * (1 - 0.35 * item.k)) * max
				+ 0.6
			item.h += (v4 - item.h) * (v4 > item.h and 0.55 or 0.14)
			item.p.Size = Vector3.new(item.p.Size.X, item.h, 0.7)
			item.p.CFrame = cframe * CFrame.new(item.x, 2.8200000000000003 + item.h / 2, 13)
		end

		local product = v2 * (p8 and 1 or 0.55) * p6
		for _, item in ipairs(list6) do
			local v3 = 1 + 0.1 * product
			item.cone.Size = Vector3.new(0.5, 6.9 * v3, 6.9 * v3)
			item.cone.CFrame = item.c0 + item.out * (0.12 + 0.42 * product)
			item.cap.CFrame = item.c0 + item.out * (0.4 + 0.66 * product)
		end

		local enabled = p6 > 0.05 and p8 and not flag2
		local remainder = math.floor(p3 / 8) % 3
		local smoothed = smooth(p3 % 8 / 1.2)
		for _, item in ipairs(list7) do
			for i, item2 in ipairs(item.list) do
				if item2.b.Enabled ~= enabled then item2.b.Enabled = enabled end
				if enabled then
					local v3
					if remainder == 0 then
						v3 = (math.sin(p3 * math.pi / 4) * 0.5 + 0.5) * 0.5 + 0.16
					elseif remainder == 1 then
						v3 = 0.62
					else
						v3 = 0.28
					end
					local ry = item2.k * v3 * smoothed
						+ (if remainder == 2 then math.sin(p3 * math.pi / 8) * 0.5 * item.s else 0)
					local rx
					if remainder == 1 then
						rx = math.sin(p3 * math.pi / 4 + i * 0.8) * 0.26
					else
						rx = math.sin(p3 * math.pi / 8 + item.s) * 0.1 + 0.12
					end
					item2.a.CFrame = CFrame.Angles(rx, ry, 0) * CFrame.new(0, 0, -130)
				end
			end
		end

		local rate = if p6 > 0.5 and p8 then mobile.rain / 4 else 0
		for _, emitter in ipairs(emitters) do
			if emitter.Rate ~= rate then emitter.Rate = rate end
		end

		if p >= p2 and p6 > 0.3 then
			if not flag then
				flag = true
				if p < p2 + 1.5 then
					for _, item in ipairs(list8) do
						item:Emit(26)
					end
					for _, emitter in ipairs(emitters) do
						emitter:Emit(if mobile.rain > 20 then 34 else 12)
					end
					if OwnerShow then
						pcall(OwnerShow.Fireworks, hsv(p5, 0.7, 1), 8)
					end
				end
			end
			local rounded2 = math.floor(p3 / 16)
			if rounded2 ~= lastValue3 then
				if lastValue3 ~= nil then
					for _, item in ipairs(list8) do
						item:Emit(18)
					end
				end
				lastValue3 = rounded2
			end
			local rounded3 = math.floor(p3 / 64)
			if rounded3 ~= lastValue2 then
				if lastValue2 ~= nil and OwnerShow then
					pcall(OwnerShow.Fireworks, hsv(p5, 0.7, 1), 5)
				end
				lastValue2 = rounded3
			end
		end
	end

	function functions.Count(p, p2, p3)
		local ratio = (p2 - p) / p3
		if ratio <= 0 or ratio > 6 then return nil, 0 end
		local rounded = math.ceil(ratio / 2)
		return tostring(rounded), 1 - ratio / 2 % 1
	end
	return functions
end
return DiscoStage