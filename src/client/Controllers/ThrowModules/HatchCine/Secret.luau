local Legendary = require(script.Parent:WaitForChild("Legendary"))
local Mythic = require(script.Parent:WaitForChild("Mythic"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RarityReveal = require(script.Parent.Parent:WaitForChild("RarityReveal"))
local CineAudio = require(script.Parent.Parent:WaitForChild("CineAudio"))

local Secret = setmetatable({}, { __index = Legendary })
Secret.__index = Secret

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(8, 8, 10)
local color2 = Color3.fromRGB(236, 240, 255)

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function seg(p, p2, p3)
	return clamp01((p - p2) / (p3 - p2))
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local v = {
	reach = {
		Root = Euler(-12),
		Waist = Euler(-36),
		Neck = Euler(-8),
		RightShoulder = Euler(60, 0, 8),
		LeftShoulder = Euler(55, 0, -8),
		RightElbow = Euler(15),
		LeftElbow = Euler(15),
	},
	tug = { Root = Euler(5), Waist = Euler(10), Neck = Euler(6) },

	confused = {
		Root = Euler(-4),
		Waist = Euler(-12),
		Neck = Euler(-8, 0, 16),
		LeftShoulder = Euler(30, 0, -38),
		LeftElbow = Euler(75),
	},
	lookDown = {
		Root = Euler(-8),
		Waist = Euler(-22),
		Neck = Euler(-34),
		LeftShoulder = Euler(10, 0, -18),
		LeftElbow = Euler(30),
	},
	plant = { Root = Euler(-10), Waist = Euler(-22), Neck = Euler(-6) },
	heaveAll = { Root = Euler(18), Waist = Euler(32), Neck = Euler(28) },
	dragged = { Root = Euler(22), Waist = Euler(26), Neck = Euler(8) },
	stare = { Root = Euler(12), Waist = Euler(4), Neck = Euler(-34) },
	thrown = {
		Root = Euler(16),
		Waist = Euler(22),
		Neck = Euler(14),
		RightShoulder = Euler(120, 0, 30),
		RightElbow = Euler(30),
		LeftShoulder = Euler(40, 0, -50),
		LeftElbow = Euler(40),
	},
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
	leapCrouch = {
		Root = Euler(-12),
		Waist = Euler(-32),
		Neck = Euler(18),
		RightShoulder = Euler(-34, 0, 26),
		RightElbow = Euler(46),
		LeftShoulder = Euler(-38, 0, -24),
		LeftElbow = Euler(26),
	},
	leap = {
		Waist = Euler(8), Neck = Euler(10), RightShoulder = Euler(150, 0, 20), RightElbow = Euler(20), LeftShoulder = Euler(120, 0, -30), LeftElbow = Euler(30),
		RightHip = Euler(40), LeftHip = Euler(-10), RightKnee = Euler(-90), LeftKnee = Euler(-30), RightAnkle = Euler(-25), LeftAnkle = Euler(-10),
	},
}
local function blend(items, items2, alpha: number)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item:Lerp(items2[k] or identity, alpha)
	end
	for k, item in pairs(items2) do
		if not items[k] then result[k] = identity:Lerp(item, alpha) end
	end
	return result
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

function Secret.new(data)
	local legendary = Legendary.new(data)
	setmetatable(legendary, Secret)
	local cfg = data.cfg
	legendary.gold, legendary.hot = color2, Color3.fromRGB(150, 156, 172)
	legendary.emitters = {}

	for _, glyph in ipairs(legendary.glyphs or {}) do
		if glyph.fade and glyph.obj and glyph.obj.Parent then
			for _, child in ipairs(glyph.obj:GetChildren()) do
				child.Parent = glyph.obj.Parent
			end
			glyph.obj:Destroy()
		end
	end
	legendary.glyphs, legendary.glyphAt, legendary.glyphDone = {}, nil, true
	legendary.spearFx = {}

	local function paint(p, flag: boolean, p2: number)
		for _, beam in ipairs(p.glow) do
			beam.Color = ColorSequence.new(white)
			beam.Width0, beam.Width1 = beam.Width0 * 0.3 * p2, beam.Width1 * 0.3 * p2
		end
		for _, beam in ipairs(p.core) do
			beam.Color = ColorSequence.new(if flag then color else white)
			beam.LightEmission = if flag then 0 else 1
			beam.Width0, beam.Width1 = beam.Width0 * 0.45 * p2, beam.Width1 * 0.45 * p2
		end
		for _, branch in ipairs(p.branches) do
			paint(branch, flag, p2)
		end
	end
	for i, bolt in ipairs(legendary.bolts) do
		paint(bolt.b, i % 2 == 0, 1)
	end
	for _, strike in ipairs(legendary.strikes) do
		paint(strike.b, false, 1.4)
	end
	if legendary.flashLight then legendary.flashLight.Color = color2 end
	for _, mote in ipairs(legendary.motes or {}) do
		mote.part.Color = white
		mote.part.Size *= 0.5
	end
	if legendary.moteLight then legendary.moteLight.Color = color2 end

	local ground = data.ground
	local holeHalf, cavityDepth = cfg.HoleHalf, cfg.CavityDepth
	if ground and ground.tile then
		local frame = ground.frame
		for _, part in ipairs(ground.folder:GetChildren()) do
			if part:IsA("BasePart") and (part.Name == "CavityWall" or part.Name == "CavityBottom") then
				part.Color = Color3.fromRGB(7, 7, 9)
			end
		end
		if ground.glowPlate then
			ground.glowPlate.Color = color
			ground.glowPlate.Transparency = 1
		end
		if ground.light then ground.light.Color = color2 end

		for _, chunk in ipairs(ground.chunks or {}) do
			if chunk.core then
				chunk.rise *= 1.35
				chunk.tilt *= 1.15
			end
			chunk.spin = Vector3.new(
				legendary.rng:NextNumber(-1, 1),
				legendary.rng:NextNumber(-1, 1),
				legendary.rng:NextNumber(-1, 1)
			)
		end

		local y = cavityDepth - 1.15
		local v = holeHalf + 0.12
		for _, v2 in ipairs({
			{ 0, -v, 2 * v, 0.25 },
			{ 0, v, 2 * v, 0.25 },
			{ -v, 0, 0.25, 2 * v },
			{ v, 0, 0.25, 2 * v },
		}) do
			newPart(ground.folder, {
				Name = "VoidShaft", Color = Color3.fromRGB(5, 5, 7), Material = Enum.Material.Slate,
				Size = Vector3.new(v2[3], y, v2[4]), CFrame = frame * CFrame.new(v2[1], -1.15 - y / 2, v2[2]),
			})
		end
		newPart(ground.folder, {
			Name = "VoidFloor", Color = black, Material = Enum.Material.SmoothPlastic,
			Size = Vector3.new(2 * v, 0.3, 2 * v), CFrame = frame * CFrame.new(0, -cavityDepth - 0.15, 0),
		})
		legendary.depthLines = {}
		for i, v2 in ipairs({ 1.8, 3.6, 6, 9 }) do
			local v3 = v - 0.14
			for _, v4 in ipairs({
				{ 0, -v3, 2 * v3, 0.05 },
				{ 0, v3, 2 * v3, 0.05 },
				{ -v3, 0, 0.05, 2 * v3 },
				{ v3, 0, 0.05, 2 * v3 },
			}) do
				table.insert(legendary.depthLines, {
					part = newPart(data.folder, {
						Name = "VoidDepthLine", Color = white, Material = Enum.Material.Neon, Transparency = 1,
						Size = Vector3.new(v4[3], 0.04, v4[4]), CFrame = frame * CFrame.new(v4[1], -v2, v4[2]),
					}),
					base = 0.72 + 0.06 * i,
				})
			end
		end
		for _, frag in ipairs(legendary.frags) do
			if frag.heat then
				frag.heat.Transparency = 1
				if frag.light then frag.light.Brightness = 0 end
			end
		end

		for _, seam in ipairs(legendary.seams or {}) do
			seam.gap.Color = Color3.fromRGB(6, 6, 8)
			seam.core.Color = white
			seam.lit = legendary.rng:NextNumber() < 0.5
		end

		if ground.gapDust then
			local gapDust = ground.gapDust
			gapDust.Color = ColorSequence.new(Color3.fromRGB(10, 10, 12))
			gapDust.LightInfluence = 0
			gapDust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 2.4) })
			gapDust.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.5),
				NumberSequenceKeypoint.new(1, 1),
			})
			gapDust.Lifetime = NumberRange.new(1.2, 2)
			gapDust.Speed = NumberRange.new(0.8, 2.2)
			table.insert(legendary.emitters, gapDust)
		end

		if legendary.embers then
			local embers = legendary.embers
			embers.Color = ColorSequence.new(white, Color3.fromRGB(150, 152, 160))
			embers.Speed = NumberRange.new(0.8, 2.2)
			embers.Drag = 0.8
			embers.Lifetime = NumberRange.new(1.6, 2.6)
			embers.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(1, 0) })
			table.insert(legendary.emitters, embers)
		end

		legendary.rim = {}

		local vectors = {}
		for i = 1, 18 do
			local angle = (i - 1) / 18 * (2 * math.pi)
			local product = holeHalf * 1.04 * (1 + legendary.rng:NextNumber(-0.07, 0.07))
			vectors[i] = Vector3.new(math.cos(angle) * product, 0, math.sin(angle) * product)
		end
		for i = 1, 18 do
			local vector, vector_2 = vectors[i], vectors[i % 18 + 1]
			local position = (frame * CFrame.new(vector)).Position
			local position2 = (frame * CFrame.new(vector_2)).Position
			local position3 = (position + position2) / 2 + Vector3.new(0, 0.42, 0)
			table.insert(legendary.rim, {
				part = newPart(data.folder, {
					Name = "VoidOutline", Color = white, Material = Enum.Material.Neon, Transparency = 1,
					Size = Vector3.new(0.06, 0.03, (position2 - position).Magnitude + 0.03), CFrame = CFrame.lookAt(
						position3,
						position2 + Vector3.new(0, 0.42, 0)
					),
				}),
				len = (position2 - position).Magnitude,
				a = position + Vector3.new(0, 0.42, 0),
				b = position2 + Vector3.new(0, 0.42, 0),
			})
		end
	end
	local gcfg = {}
	for k, v in pairs(cfg) do
		gcfg[k] = v
	end
	local pushStart, eggBurst = cfg.PushStart, cfg.EggBurst
	gcfg.EggPeek = pushStart
	gcfg.EggBurst = eggBurst
	legendary.gcfg = gcfg

	local part = newPart(data.folder, {
		Name = "VoidInward",
		Transparency = 1,
		Size = Vector3.new(26, 26, 26),
		CFrame = CFrame.new(legendary.mouth + Vector3.new(0, 1.5, 0)),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(6, 6, 8))
	particleEmitter.LightInfluence = 0
	particleEmitter.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 0.4) })
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.45),
		NumberSequenceKeypoint.new(1, 0.9),
	})
	particleEmitter.Lifetime = NumberRange.new(0.9, 1.3)
	particleEmitter.Speed = NumberRange.new(5, 8)
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	legendary.inward = particleEmitter
	table.insert(legendary.emitters, particleEmitter)
	local part2 = newPart(data.folder, {
		Name = "VoidInwardMotes",
		Transparency = 1,
		Size = Vector3.new(22, 22, 22),
		CFrame = CFrame.new(legendary.mouth + Vector3.yAxis),
	})
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter2.Color = ColorSequence.new(white)
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter2.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter2.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter2.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	particleEmitter2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.1),
		NumberSequenceKeypoint.new(1, 0.6),
	})
	particleEmitter2.Lifetime = NumberRange.new(0.6, 0.9)
	particleEmitter2.Speed = NumberRange.new(12, 18)
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = part2
	legendary.inMotes = particleEmitter2
	table.insert(legendary.emitters, particleEmitter2)

	if ground and ground.tile then
		local frame = ground.frame
		local x = math.max(cavityDepth - 1.6, 2)
		legendary.glowShaft = newPart(data.folder, {
			Name = "VoidGlowShaft", Shape = Enum.PartType.Cylinder, Color = white, Material = Enum.Material.Neon, Transparency = 1,
			Size = Vector3.new(x, holeHalf * 1.7, holeHalf * 1.7), CFrame = frame
				* CFrame.new(0, -1.3 - x / 2, 0)
				* CFrame.Angles(0, 0, math.rad(90)),
		})
		legendary.glowDeep = newPart(data.folder, {
			Name = "VoidGlowDeep", Color = white, Material = Enum.Material.Neon, Transparency = 1,
			Size = Vector3.new(2 * holeHalf, 0.1, 2 * holeHalf), CFrame = frame * CFrame.new(0, -cavityDepth + 0.1, 0),
		})
	end

	local egg = data.egg
	if egg and egg.model then
		for _, part3 in ipairs(egg.model:GetDescendants()) do
			if part3:IsA("BasePart") then
				if part3.Name:match("^Crack") then
					part3.Transparency = 1
				else
					local _, _, value = part3.Color:ToHSV()
					part3.Color = Color3.fromHSV(0, 0, 0.05 + value * 0.13)
					if part3.Material == Enum.Material.Neon then
						part3.Material = Enum.Material.SmoothPlastic
					end
				end
			end
		end
		local secretShell = Instance.new("Highlight")
		secretShell.Name = "SecretShell"
		secretShell.FillColor = color
		secretShell.FillTransparency = 0.12
		secretShell.OutlineColor = Color3.fromRGB(255, 190, 40)
		secretShell.OutlineTransparency = 1
		secretShell.DepthMode = Enum.HighlightDepthMode.Occluded
		secretShell.Parent = egg.model
		legendary.eggHL = secretShell
		if egg.light then egg.light.Color = color2 end
		if egg.trail then
			egg.trail.Color = ColorSequence.new(white, Color3.fromRGB(120, 122, 132))
		end
	end

	local odds = legendary.odds
	if odds then
		odds.numS.Color = black
		odds.capS.Color = black
		odds.cap.TextColor3 = Color3.fromRGB(205, 208, 216)
		odds.num.TextColor3 = white
		odds.baseCol = Color3.fromRGB(205, 208, 216)
	end

	local secretVignette = Instance.new("Frame")
	secretVignette.Name = "SecretVignette"
	secretVignette.BackgroundTransparency = 1
	secretVignette.Size = UDim2.fromScale(1, 1)
	secretVignette.ZIndex = 30
	secretVignette.Parent = data.gui
	legendary.vignette = secretVignette
	legendary.vEdges = {}
	local function edge(size: UDim2, position: UDim2, anchorPoint: Vector2, rotation: number)
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = black
		frame.BackgroundTransparency = 1
		frame.Size = size
		frame.Position = position
		frame.AnchorPoint = anchorPoint
		frame.ZIndex = 30
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = rotation
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame
		frame.Parent = secretVignette
		table.insert(legendary.vEdges, frame)
	end
	edge(UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90)
	edge(UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 1), Vector2.new(0, 1), 270)
	edge(UDim2.fromScale(0.22, 1), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0)
	edge(UDim2.fromScale(0.22, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)

	local actor = data.actor
	local upperTorso = actor and actor.parts and actor.parts.UpperTorso
	if upperTorso then
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 0.75, 0)
		attachment2.Position = Vector3.new(0, -0.75, 0)
		attachment.Parent = upperTorso
		attachment2.Parent = upperTorso
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Color = ColorSequence.new(white, Color3.fromRGB(14, 14, 18))
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
		trail.Lifetime = 0.3
		trail.LightEmission = 0.4
		trail.FaceCamera = true
		trail.Enabled = false
		trail.Parent = upperTorso
		legendary.trail = trail
	end

	if data.splitSpears and #data.splitSpears > 0 then
		legendary.swallowList = {}
		local splitSpears = data.splitSpears
		local len = #splitSpears
		for i, splitSpear in ipairs(splitSpears) do
			local _, size = splitSpear.model:GetBoundingBox()
			local at = lerp(cfg.Touch + 0.6, cfg.ShiftStart + 0.2, (i - 1) / math.max(len - 1, 1))
				+ legendary.rng:NextNumber(-0.12, 0.12)
			table.insert(legendary.swallowList, {
				model = splitSpear.model,
				cf = splitSpear.cf,
				len = size.Magnitude,
				at = at,
				ground = Vector3.new(splitSpear.cf.Position.X, legendary.gy, splitSpear.cf.Position.Z),
			})
		end
	end
	legendary.rocks = {}
	data.sfx.remap = {
		rattle = "voidStutter",
		extract = "voidTether",
		creak = "voidResist",
		grind = "voidStrain",
		slip = "voidResist",
	}
	return legendary
end

function Secret:_flash(backgroundColor: Color3, p: number, duration: number, flag: boolean?)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = backgroundColor
	frame.BackgroundTransparency = 1 - (if self.ctx.cam.reduced then p * 0.35 else p)
	frame.ZIndex = 40
	frame.Parent = self.ctx.gui
	if flag then
		task.delay(duration, function() frame:Destroy() end)
	else
		TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		}):Play()
		task.delay(duration + 0.05, function() frame:Destroy() end)
	end
end

function Secret:_screenFlash(p: number, duration: number)
	self:_flash(white, p, duration)
end

function Secret:_sparks(position: Vector3, count: number, max: number, value: number)
	local part = newPart(self.ctx.folder, {
		Name = "VoidSparks",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, Color3.fromRGB(170, 174, 186))
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, value), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.35, 0.8)
	particleEmitter.Speed = NumberRange.new(max * 0.5, max)
	particleEmitter.SpreadAngle = Vector2.new(70, 70)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Drag = 2.5
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	particleEmitter:Emit(count)
	task.delay(1.2, function() part:Destroy() end)
end

function Secret:_tear(p: number)
	local gui = self.ctx.gui
	local reduced = self.ctx.cam.reduced
	local count = if reduced then 1 else math.floor(p * 3 + 3)
	local voidTears = {}
	for i = 1, count do
		local voidTear = Instance.new("Frame")
		voidTear.Name = "VoidTear"
		voidTear.BorderSizePixel = 0
		voidTear.Size = UDim2.new(1.3, 0, self.rng:NextNumber(0.006, 0.03) * (reduced and 0.5 or 1), 0)
		voidTear.Position = UDim2.new(self.rng:NextNumber(-0.25, -0.05) * p, 0, self.rng:NextNumber(0.05, 0.95), 0)
		voidTear.BackgroundColor3 = if i % 2 == 0 then black else white
		voidTear.BackgroundTransparency = if reduced then 0.85 else self.rng:NextNumber(0.3, 0.65)
		voidTear.ZIndex = 41
		voidTear.Parent = gui
		table.insert(voidTears, voidTear)
	end
	if not reduced then self.tearT = os.clock() end
	task.delay(0.035, function()
		for _, voidTear in ipairs(voidTears) do
			if voidTear.Parent then
				voidTear.Position += UDim2.new(self.rng:NextNumber(-0.06, 0.06), 0, 0, 0)
			end
		end
	end)
	task.delay(if reduced then 0.05 else 0.09, function()
		for _, voidTear in ipairs(voidTears) do
			voidTear:Destroy()
		end
	end)
end

function Secret:_darkRing(mouth: Vector3, y: number, duration: number)
	local part = newPart(self.ctx.folder, {
		Name = "VoidRing", Shape = Enum.PartType.Cylinder, Color = color,
		Material = Enum.Material.SmoothPlastic, Transparency = 0.3, Size = Vector3.new(0.14, 1, 1),
		CFrame = CFrame.new(Vector3.new(mouth.X, self.gy + 0.08, mouth.Z)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.14, y, y),
		Transparency = 1,
	}):Play()
	task.delay(duration + 0.1, function() part:Destroy() end)
end

function Secret:_arcPoint()
	local number = self.rng:NextNumber()
	if number < 0.3 and #self.rocks > 0 then
		local rock = self.rocks[self.rng:NextInteger(1, #self.rocks)]
		if rock.part.Parent and rock.part.Transparency < 0.5 then return rock.part.Position end
	end
	if number < 0.7 and self.seams and #self.seams > 0 then
		for _ = 1, 6 do
			local seam = self.seams[self.rng:NextInteger(1, #self.seams)]
			if seam.lit and seam.core.Transparency < 0.9 then
				return seam.core.Position + Vector3.new(0, 0.05, 0)
			end
		end
	end
	local angle = self.rng:NextNumber(0, 2 * math.pi)
	return self.mouth
		+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * self.ctx.cfg.HoleHalf * self.rng:NextNumber(0.9, 1.3)
		+ Vector3.new(0, 0.15, 0)
end

function Secret:_anchored(p: number, p2: number, degrees: number)
	if p2 > 0 then
		if (self.gNext or 0) <= p then
			self.gNext = p + self.rng:NextNumber(0.07, 0.16)
			local max = p2 * 0.05
			self.gOff = Vector3.new(
				self.rng:NextNumber(-max, max),
				self.rng:NextNumber(-max, max) * 0.4,
				self.rng:NextNumber(-max, max)
			)
			self.gRot = CFrame.Angles(self.rng:NextNumber(-1, 1) * 0.03 * p2, 0, self.rng:NextNumber(-1, 1) * 0.03 * p2)
			if p2 > 0.45 and self.rng:NextNumber() < 0.3 then
				self.ctx.sfx:Play("rattle", { vol = p2 * 0.1 + 0.1, speed = 0.7, start = self.rng:NextNumber(0, 1.2) })
			end
		end
	else
		self.gOff, self.gRot = Vector3.zero, CFrame.identity
	end
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local product = (self.mouth - vector3) * Vector3.new(1, 0, 1)
	local v = if product.Magnitude > 0.1 then Vector3.yAxis:Cross(product.Unit) else self.sideR
	local cframe = CFrame.new(vector3) * CFrame.fromAxisAngle(v, math.rad(degrees)) * CFrame.new(-vector3)
	return cframe * (self.H0 + (self.gOff or Vector3.zero)) * (self.gRot or CFrame.identity)
end

function Secret:_lightApply(alpha: number, p: number)
	local lit = self.lit
	if not lit then return end
	pcall(function()
		Lighting.OutdoorAmbient = lit.amb:Lerp(
			Color3.fromRGB(62, 66, 78):Lerp(Color3.fromRGB(64, 64, 68), alpha),
			alpha * 0.75 + p * 0.2
		)
		Lighting.Ambient = lit.ambI:Lerp(Color3.fromRGB(34, 34, 40), alpha * 0.65)
		local last = { out = Lighting.OutdoorAmbient, amb = Lighting.Ambient }
		if lit.atm and lit.atm.Parent then
			lit.atm.Color = lit.aColor:Lerp(Color3.fromRGB(150, 154, 166), alpha * 0.75)
			lit.atm.Decay = lit.aDecay:Lerp(Color3.fromRGB(36, 36, 42), alpha * 0.75)
			lit.atm.Density = lit.aDens + alpha * 0.07
			last.ac, last.ad, last.ade = lit.atm.Color, lit.atm.Decay, lit.atm.Density
		end
		lit.last = last
	end)
end

function Secret:_atmosphere(camGlitchT: number)
	local cfg = self.ctx.cfg
	if cfg.Touch <= camGlitchT and not self.cc then
		local secretVoid = Instance.new("ColorCorrectionEffect")
		secretVoid.Name = "SecretVoid"
		secretVoid.Parent = Lighting
		self.cc = secretVoid
		Mythic._lightGrab(self)

		pcall(CineAudio.DuckMusic, cfg.MusicDuck or 0.06, 2.5)
	end
	if not self.cc then return end

	local result = seg(camGlitchT, cfg.Touch, cfg.FreezeStart)
	local v = smooth(result) ^ 1.3
	local v2 = if cfg.FreezeEnd <= camGlitchT then 1 else v
	local result2 = seg(camGlitchT, cfg.Hatch + 0.4, cfg.Hatch + 2)
	local smoothed = smooth(result2)
	local alpha = v2 * (1 - smoothed)
	local product = math.sin(math.pi * clamp01(v * 1.15)) * (1 - smoothed)
	local v3 = if self.eruptT then math.exp(-(camGlitchT - self.eruptT) * 3.2) * (1 - smoothed) else 0

	local result3 = seg(camGlitchT, cfg.Pull1, cfg.Pull1 + 1.3)
	local product2 = smooth(result3) * (1 - smoothed)
	self.cc.Saturation = -0.85 * alpha
	self.cc.Contrast = 0.2 * alpha + 0.08 * product2 + 0.32 * v3
	self.cc.Brightness = -0.07 * alpha - 0.09 * product2 + 0.1 * v3
	self.cc.TintColor = white:Lerp(Color3.fromRGB(212, 222, 255), 0.45 * product)
		:Lerp(Color3.fromRGB(168, 186, 255), 0.7 * product2)
	if self.lit then
		if smoothed >= 1 then
			Mythic._lightRestore(self)
		else
			self:_lightApply(alpha, product)
		end
	end
	if self.vEdges then
		local v4 = 0.42 * alpha
		local result4 = seg(camGlitchT, cfg.EggBurst + 0.4, cfg.EggHover)
		local value = v4 * (1 - smooth(result4))
		if self.ctx.cam.reduced then value *= 0.6 end
		for _, vEdge in ipairs(self.vEdges) do
			vEdge.BackgroundTransparency = 1 - math.clamp(value, 0, 0.85)
		end
	end
end

function Secret:_audio(camGlitchT: number)
	local cfg = self.ctx.cfg
	local sfx = self.ctx.sfx
	self:_once("score", camGlitchT >= cfg.Touch + 0.1, function()
		self.score = sfx:Play("voidScore", { loop = true, start = cfg.ScoreStart or 13, vol = 0 })
	end)
	local score = self.score
	if score and score.Parent then
		local scoreVol = cfg.ScoreVol or 0.68
		local volume
		if camGlitchT < cfg.Inward then
			volume = scoreVol
				* (
					0.28 * smooth(seg(camGlitchT, cfg.Touch, cfg.Touch + 2.5))
					+ 0.42 * smooth(seg(camGlitchT, cfg.Touch + 2.5, cfg.Inward))
				)
		elseif camGlitchT < cfg.FreezeStart then
			volume = scoreVol * (0.7 + 0.3 * smooth(seg(camGlitchT, cfg.Inward, cfg.FreezeStart)))
		elseif camGlitchT < cfg.FreezeEnd then
			volume = 0
		elseif camGlitchT < cfg.Hatch + 1.2 then
			volume = scoreVol * (math.exp(-(camGlitchT - cfg.FreezeEnd) * 2) * 0.15 + 1)
		else
			volume = scoreVol * (1 - smooth(seg(camGlitchT, cfg.Hatch + 1.2, cfg.Hatch + 4)))
		end
		score.Volume = volume
		if camGlitchT >= cfg.Hatch + 4.05 then
			score:Destroy()
			self.score = nil
		end
	end

	local remaining = 1
		- 0.55
			* smooth(seg(camGlitchT, cfg.Inward - 0.3, cfg.Inward + 0.3))
			* (1 - smooth(seg(camGlitchT, cfg.Hatch + 0.5, cfg.Hatch + 2)))
	if self.vibe and self.vibe.Parent then self.vibe.Volume = (self.vibeVol or 0) * remaining end
	if self.hum and self.hum.Parent then
		local v
		if camGlitchT < cfg.EggBurst then
			v = 0.26 * smooth(seg(camGlitchT, cfg.Touch, cfg.Touch + 5))
		else
			v = 0.16
		end
		self.hum.Volume = v * remaining
	end
end

function Secret:_spearAwake(camGlitchT: number, cam: number)
	local cfg = self.ctx.cfg
	if not self.motes then return end
	local flag = camGlitchT >= cfg.Touch + 0.3 and camGlitchT < cfg.EggBurst
	local result = seg(camGlitchT, cfg.Touch, cfg.FreezeStart)
	local smoothed = smooth(result)
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local spearNow = self.spearNow or self.H0
	local worldVector = (spearNow.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis)
	for _, mote in ipairs(self.motes) do
		mote.ph = (mote.ph - cam * (0.45 + 1.3 * smoothed)) % 1
		local sum = vector3 + (spearNow.Position - self.H0.Position) + worldVector * ((self.shaftLen or 3) * mote.ph)
		mote.part.CFrame = CFrame.new(
			sum
				+ Vector3.new(math.sin(camGlitchT * 9 + mote.ph * 20), 0, math.cos(camGlitchT * 7 + mote.ph * 20))
					* 0.06
		)
		mote.part.Transparency = if flag then (1 - math.sin(math.pi * mote.ph)) * 0.75 + 0.2 else 1
	end
	if self.moteLight then self.moteLight.Brightness = if flag then 0.5 + 1.5 * smoothed else 0 end
end

function Secret:_spawnBlocks(t0: number)
	local ground = self.ctx.ground
	local tile = ground and ground.tile
	local color = if tile then tile.Color else Color3.fromRGB(150, 130, 110)
	local material = if tile then tile.Material else Enum.Material.Slate
	local cfg = self.ctx.cfg
	for i = 1, 11 do
		local yaw = i / 11 * (2 * math.pi) + self.rng:NextNumber(-0.25, 0.25)
		local number = self.rng:NextNumber(cfg.HoleHalf + 1, cfg.RingHalf * 1.3)
		local vector3 = Vector3.new(self.mouth.X + math.cos(yaw) * number, 0, self.mouth.Z + math.sin(yaw) * number)
		if (vector3 - Vector3.new(self.Pg.X, 0, self.Pg.Z)).Magnitude > 2.3 then
			local y = if self.rng:NextNumber() < 0.55 then 0.5 else 1
			local vector3_2 = Vector3.new(y * self.rng:NextInteger(1, 2), y, y * self.rng:NextInteger(1, 2))
			local groundY = self:_groundY(vector3)
			local vector3_3 = Vector3.new(vector3.X, groundY + vector3_2.Y / 2 - 0.02, vector3.Z)
			local part = newPart(self.ctx.folder, {
				Name = "VoidBlock", Color = color:Lerp(black, self.rng:NextNumber(0.05, 0.3)), Material = material,
				Size = vector3_2, CFrame = CFrame.new(vector3_3) * CFrame.Angles(0, yaw, 0),
			})
			if tile then part.TopSurface = tile.TopSurface end

			local socket = newPart(self.ctx.folder, {
				Name = "VoidSocket", Color = Color3.fromRGB(4, 4, 6), Material = Enum.Material.SmoothPlastic, Transparency = 1,
				Size = Vector3.new(vector3_2.X + 0.06, 0.03, vector3_2.Z + 0.06), CFrame = CFrame.new(Vector3.new(vector3.X, groundY + 0.02, vector3.Z))
					* CFrame.Angles(0, yaw, 0),
			})
			table.insert(self.rocks, {
				part = part, socket = socket, base = vector3_3, yaw = yaw, delay = self.rng:NextNumber(0, 2.2), h = self.rng:NextNumber(0.8, 3.2),
				spin = Vector3.new(
					self.rng:NextNumber(-0.5, 0.5),
					self.rng:NextNumber(-0.7, 0.7),
					self.rng:NextNumber(-0.5, 0.5)
				),
				hold = self.rng:NextNumber() < 0.45, ph = self.rng:NextNumber(0, 2 * math.pi), t0 = t0,
			})
		end
	end
end

function Secret:_blocks(camGlitchT: number)
	local cfg = self.ctx.cfg
	if self.erupted then return end
	local result = seg(camGlitchT, cfg.Inward, cfg.FreezeStart)
	local alpha = smooth(result) ^ 1.6
	for _, rock in ipairs(self.rocks) do
		if rock.part.Parent then
			local value = camGlitchT - rock.t0 - rock.delay
			local v = value / 4
			local product = smooth(v) * rock.h
			local v2 = if rock.hold then math.clamp(value, 0, 1.6) else math.max(value, 0)
			local sum = v2 + 6 * alpha * alpha
			local v3 = if rock.hold then 0 else math.sin(camGlitchT * 1.3 + rock.ph) * 0.06
			local position = rock.base + Vector3.yAxis * (math.max(product, 0) + v3 * smooth(value))
			local v4 = 0.02 + 0.12 * smooth(seg(camGlitchT, cfg.Notice, cfg.FreezeStart))
			position += Vector3.new(
				math.sin(camGlitchT * 41 + rock.ph),
				math.sin(camGlitchT * 37 + rock.ph * 2),
				math.cos(camGlitchT * 43 + rock.ph)
			)
				* v4
			position = position:Lerp(self.mouth - Vector3.new(0, 2, 0) + (position - self.mouth) * 0.45, alpha)
			rock.part.CFrame = CFrame.new(position)
				* CFrame.Angles(0, rock.yaw, 0)
				* CFrame.Angles(rock.spin.X * sum, rock.spin.Y * sum, rock.spin.Z * sum)
			rock.socket.Transparency = if value > 0 then 0.05 else 1
		end
	end
end

function Secret:_swallow(camGlitchT: number)
	local swallowList = self.swallowList
	if not swallowList then return end
	for _, swallow in ipairs(swallowList) do
		if swallow.model.Parent and swallow.at <= camGlitchT then
			local v = (camGlitchT - swallow.at) / 0.95
			if not swallow.started then
				swallow.started = true
				local gy = self:_groundY(swallow.ground)
				swallow.gy = gy
				swallow.disc = newPart(self.ctx.folder, {
					Name = "VoidSwallow", Shape = Enum.PartType.Cylinder, Color = black, Material = Enum.Material.SmoothPlastic, Size = Vector3.new(0.05, 0.1, 0.1),
					CFrame = CFrame.new(Vector3.new(swallow.ground.X, gy + 0.04, swallow.ground.Z))
						* CFrame.Angles(0, 0, math.rad(90)),
				})
				self.ctx.sfx:Play("voidSwallow", { speed = self.rng:NextNumber(0.65, 0.85) })
			end

			local v2 = v / 0.25
			local product = smooth(v2) * (1 - smooth((v - 0.85) / 0.15))
			swallow.disc.Size = Vector3.new(0.05, 1.8 * product + 0.05, 1.8 * product + 0.05)
			local v3 = (v - 0.2) / 0.65
			local smoothed = smooth(v3)
			local product2 = (1 - smoothed) * 0.04 * smooth(v / 0.2)
			swallow.model:PivotTo(
				swallow.cf * CFrame.new(math.sin(camGlitchT * 61) * product2, 0, math.cos(camGlitchT * 57) * product2)
					- Vector3.yAxis * swallow.len * 1.1 * smoothed
			)
			if v >= 1 then
				swallow.model:Destroy()
				swallow.disc:Destroy()
				self:_ring(swallow.ground, 2.4, white, 0.3, true, swallow.gy)
			end
		end
	end
end

function Secret:_warning(t0: number, _: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local sfx = ctx.sfx
	self:_once("erupt", cfg.EggBurst <= t0, function() self:_erupt(t0) end)
	if t0 < cfg.Touch then return end

	self:_once("touch", true, function()
		sfx:Play("voidTouch")
		self.hum = sfx:Play("voidHum", { loop = true, vol = 0 })
	end)

	self:_once("build", t0 >= cfg.FreezeStart - (cfg.BuildLen or 3.4), function()
		sfx:Play("voidBuild")
	end)
	if cfg.EggBurst <= t0 then
		self:_once("hum2", true, function()
			self.hum = sfx:Play("voidHum", { loop = true, vol = 0, speed = 0.4 })
		end)
		if self.hum and cfg.Hatch <= t0 then
			sfx:Fade(self.hum, 0.8)
			self.hum = nil
		end
		if self.inward then self.inward.Rate = 0 end
		if self.inMotes then self.inMotes.Rate = 0 end
		return
	end
	local t = seg(t0, cfg.CrackStart, cfg.FreezeStart)
	self:_once(
		"rumble",
		cfg.RumbleStart <= t0,
		function() self.rumble = sfx:Play("rumble", { loop = true, vol = 0.03 }) end
	)
	if self.rumble then
		self.rumble.Volume = (0.03 + 0.2 * t * t) * (cfg.Inward <= t0 and 0.5 or 1)
	end
	ctx.cam:Shake(
		0.004 + 0.02 * t * t + (if cfg.Inward <= t0 then 0.06 * seg(t0, cfg.Inward, cfg.FreezeStart) else 0),
		0.2
	)

	if t0 >= cfg.GlowStart + 0.3 and self.nextArc <= t0 then
		self.nextArc = t0 + lerp(1.1, 0.24, t) * self.rng:NextNumber(0.7, 1.3)
		self:_arc(t0)
	end
	self:_once("blocks", t0 >= cfg.ShiftStart - 0.4, function()
		self:_spawnBlocks(t0)
		sfx:Play("shift", { speed = 0.6, vol = 0.4 })
		sfx:Play("debrisRoll", { speed = 0.55, vol = 0.28 })
	end)
	self:_once("crackB", t0 >= cfg.CrackStart + 2.2, function()
		sfx:Play("crackBig", { speed = 0.6, vol = 0.35 })
	end)
	self:_once("glint", cfg.EggGlint <= t0, function() sfx:Play("voidGlint") end)

	self:_once("inward", cfg.Inward <= t0, function()
		sfx:Play("drag", { vol = 0.5, speed = 0.6 })
		sfx:Play("voidTension", { vol = 0.35 })
		sfx:Play("charge", { speed = 0.6, vol = 0.35 })
		ctx.cam:Shake(0.12, 0.5)
	end)
	if self.inward then
		self.inward.Rate = if cfg.Inward <= t0 then 40
			elseif cfg.VoidPull <= t0 then 4 + 10 * smooth(seg(t0, cfg.VoidPull, cfg.Inward))
			else 0
	end
	if self.inMotes then self.inMotes.Rate = if cfg.Inward <= t0 then 60 else 0 end
end

function Secret:_ground(camGlitchT: number, _: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local ground = ctx.ground
	if not ground or not ground.tile then return end
	if ground.glowPlate then ground.glowPlate.Transparency = 1 end

	local result = seg(camGlitchT, cfg.Notice - 0.2, cfg.Notice + 0.5)
	local smoothed = smooth(result)
	local result2 = seg(camGlitchT, cfg.Inward, cfg.Inward + 0.55)
	local v = smoothed * (1 - smooth(result2))
	if self.erupted then v = 0 end
	local result3 = seg(camGlitchT, cfg.GlowStart, cfg.Notice)
	local product = smooth(result3) * (if self.erupted then math.max(0, 1 - (camGlitchT - self.eruptT) / 0.8) else 1)
	if ground.light then
		ground.light.Brightness = 1.2 * product + 2.6 * v
		ground.light.Range = 10 + 4 * product + 10 * v
	end
	if self.glowShaft then
		self.glowShaft.Transparency = 1 - 0.32 * v
		self.glowDeep.Transparency = 1 - 0.9 * v
	end
	if ground.gapDust then
		ground.gapDust.Rate =
			if self.erupted then 0 else 3 + 12 * smooth(seg(camGlitchT, cfg.CrackStart + 1, cfg.FreezeStart))
	end

	if self.embers then
		self.embers.Rate = if self.erupted or cfg.Inward <= camGlitchT
			then 0
			else 10 * smooth(seg(camGlitchT, cfg.GlowStart, cfg.VoidPull))
		self.embers.TimeScale = if self.erupted or camGlitchT < cfg.VoidPull then 1
			elseif math.sin(camGlitchT * 2.7) > 0.55 then 0.02
			else math.abs(math.sin(camGlitchT * 1.3)) * 0.7 + 0.3
	end

	if self.depthLines then
		local result4 = seg(camGlitchT, cfg.ShiftStart, cfg.ShiftStart + 1.5)
		local product2 = smooth(result4) * (self.erupted and 0 or 1)
		for _, depthLine in ipairs(self.depthLines) do
			depthLine.part.Transparency = 1 - (1 - depthLine.base) * product2
		end
	end

	if self.rim and self.erupted then
		local result4 = seg(camGlitchT, cfg.EggPeek, cfg.EggPeek + 1.4)
		local smoothed2 = smooth(result4)
		for _, v2 in ipairs(self.rim) do
			if v2.shown then v2.part.Transparency = 0.05 + 0.95 * smoothed2 end
		end
	end

	if self.seams then
		local clamp01_2 = clamp01((camGlitchT - cfg.CrackStart) / (cfg.CrackEnd - cfg.CrackStart))
		local result4 = seg(camGlitchT, cfg.GlowStart, cfg.FreezeStart)
		local smoothed2 = smooth(result4)
		local v2 = 1 + 1.8 * smooth(seg(camGlitchT, cfg.Notice, cfg.FreezeStart))
		local remaining = if self.erupted then math.max(0, 1 - (camGlitchT - self.eruptT) / 1.5) else 1
		local frame = ground.frame
		for _, seam in ipairs(self.seams) do
			local ratio = (clamp01_2 - seam.delay) / (1 - seam.delay)
			local smoothed3 = smooth(ratio)
			local t = clamp01((smoothed3 - seam.a0) / math.max(seam.a1 - seam.a0, 0.001))
			local midpointX, midpointZ = (seam.x0 + seam.x1) / 2, (seam.z0 + seam.z1) / 2
			local flag = midpointX * midpointX + midpointZ * midpointZ < (cfg.HoleHalf * 0.9) ^ 2
				and camGlitchT >= cfg.ShiftStart + 0.4
				or math.max(math.abs(midpointX), math.abs(midpointZ)) < cfg.RingHalf + 0.1
					and camGlitchT >= cfg.VoidPull + 1.2
			if t <= 0.02 or flag or self.erupted then
				seam.gap.Transparency, seam.core.Transparency = 1, 1
			else
				local x = lerp(seam.x0, seam.x1, t)
				local z = lerp(seam.z0, seam.z1, t)
				local z2 = math.sqrt((x - seam.x0) ^ 2 + (z - seam.z0) ^ 2)
				local cframe = frame
					* CFrame.lookAt(
						Vector3.new((seam.x0 + x) / 2, 0.02, (seam.z0 + z) / 2),
						Vector3.new(x, 0.02, z) + Vector3.new(0, 0, 0.0001)
					)
				seam.gap.Size = Vector3.new((seam.w + 0.18 + 0.1 * smoothed2) * v2, 0.035, z2 + 0.08)
				seam.gap.CFrame = cframe
				seam.gap.Transparency = 0.02
				if seam.lit then
					seam.core.Size = Vector3.new(seam.w * (0.45 + 0.4 * smoothed2) * v2, 0.045, z2)
					seam.core.CFrame = cframe + frame.UpVector * 0.012
					local v3 = (t - 0.2) / 0.6
					local product2 = smooth(v3) * (0.25 + 0.75 * smoothed2) * remaining
					seam.core.Transparency = 1 - product2 * (math.sin(camGlitchT * 13 + seam.ph) * 0.15 + 0.85)
				else
					seam.core.Transparency = 1
				end
			end
		end
	end

	if not self.erupted then
		local result4 = seg(camGlitchT, cfg.Inward, cfg.FreezeStart)
		local alpha = smooth(result4) ^ 1.6
		for _, frag in ipairs(self.frags) do
			if frag.part then
				local part = frag.part
				local result5 = seg(camGlitchT, cfg.CrackStart, cfg.CrackStart + 0.6)
				part.Transparency = 1 - smooth(result5)
				local sum = 0.012 + 0.03 * smooth(seg(camGlitchT, cfg.CrackStart, cfg.FreezeStart)) + 0.08 * alpha
				local v2
				if frag.ph > math.pi then
					v2 = smooth(seg(camGlitchT, cfg.VoidPull, cfg.FreezeStart)) * (math.sin(frag.ph) * 0.5 + 0.4)
				else
					v2 = 0
				end
				local product2 = Vector3.new(
					math.sin(camGlitchT * 47 + frag.ph),
					math.abs(math.sin(camGlitchT * 39 + frag.ph * 2)),
					math.cos(camGlitchT * 43 + frag.ph)
				)
					* sum
				local position = frag.base + product2 + Vector3.yAxis * math.abs(v2)
				position = position:Lerp(self.mouth - Vector3.new(0, 1.5, 0) + (position - self.mouth) * 0.4, alpha)
				frag.part.CFrame = CFrame.new(position)
					* CFrame.Angles(
						math.sin(camGlitchT * 31 + frag.ph) * sum * 3 + v2 + 5 * alpha,
						frag.a,
						math.cos(camGlitchT * 29 + frag.ph) * sum * 3
					)
			end
		end

		self:_once("collapse", camGlitchT >= cfg.VoidPull + 0.9, function()
			ctx.sfx:Play("crackBig", { speed = 0.55, vol = 0.5 })
			ctx.sfx:Play("debrisRoll", { speed = 0.5, vol = 0.45 })
			ctx.sfx:Play("shift", { speed = 0.5, vol = 0.4 })
			ctx.cam:Shake(0.1, 0.6)
		end)
		for _, chunk in ipairs(ground.chunks or {}) do
			if chunk.core and not ground.burst then
				local result5 = seg(camGlitchT, cfg.ShiftStart, cfg.FreezeStart)
				local smoothed2 = smooth(result5)
				local v2 = chunk.phase / (2 * math.pi) * 0.6
				local result6 = seg(camGlitchT, cfg.VoidPull + 0.9 + v2, cfg.Notice + 0.2 + v2)
				result6 *= result6
				local sum = 0.04 * alpha + 0.015 * smooth(seg(camGlitchT, cfg.Notice, cfg.Inward))
				local product2 = (self.mouth - chunk.part.Position) * Vector3.new(1, 0, 1)
				chunk.part.CFrame = (
					chunk.part.CFrame
					+ product2 * (0.25 * result6 + 0.15 * alpha)
					- Vector3.yAxis * (11 * result6 + 3 * alpha)
					+ Vector3.new(math.sin(camGlitchT * 43 + chunk.phase), 0, math.cos(camGlitchT * 39 + chunk.phase))
						* sum
				)
					* CFrame.Angles(
						chunk.spin.X * (0.06 * smoothed2 + 1.6 * result6 + 0.3 * alpha),
						chunk.spin.Y * (0.1 * smoothed2 * math.sin(camGlitchT * 0.7 + chunk.phase) + 0.8 * result6),
						chunk.spin.Z * (0.06 * smoothed2 + 1.6 * result6 + 0.3 * alpha)
					)
			end
		end
	end

	if self.beam then
		local difference = camGlitchT - self.eruptT
		local v2 = difference / 1.4
		local lerped = lerp(2.4, 0.6, smooth(v2))

		local size = self.beam.Size
		self.beam.Size = Vector3.new(size.X, lerped, lerped)
		local beam = self.beam
		local v3 = difference / 1.6
		beam.Transparency = lerp(0.05, 0.5, smooth(v3))
			+ 0.5 * smooth(seg(camGlitchT, cfg.EggLaunch, cfg.EggHover + 0.3))
		if camGlitchT >= cfg.EggHover + 0.4 then
			self.beam:Destroy()
			self.beam = nil
		end
	end
end

function Secret:_erupt(t0: number)
	local ctx = self.ctx
	local cfg = ctx.cfg
	local mouth = self.mouth
	local sfx = ctx.sfx
	local holeHalf = cfg.HoleHalf
	self.erupted = true
	self.eruptT = t0
	if self.tone then
		sfx:Fade(self.tone, 0.05)
		self.tone = nil
	end
	if self.vibe then
		sfx:Fade(self.vibe, 0.08)
		self.vibe = nil
	end
	sfx:Play("voidSnap")
	sfx:Play("voidBoom")
	sfx:Play("voidBoom2")
	sfx:Play("ruptureBoom", { vol = 0.6 })
	sfx:Play("thunder", { speed = 0.7, vol = 0.5 })
	sfx:Play("zap", { speed = 0.55, vol = 0.42 })
	sfx:Play("crackle", { speed = 0.7, vol = 0.38 })
	sfx:Play("voidTether")
	ctx.cam:Shake(0.7, 1.1)
	self:_tear(1)

	self:_flash(black, 0.85, 0.07, true)
	task.delay(0.07, function()
		if self.ctx.gui.Parent then self:_flash(white, 0.62, 0.42) end
	end)

	local part = newPart(ctx.folder, {
		Name = "VoidColumn", Shape = Enum.PartType.Cylinder, Color = white, Material = Enum.Material.Neon, Transparency = 0.02,
		Size = Vector3.new(170, holeHalf * 2.05, holeHalf * 2.05), CFrame = CFrame.new(mouth + Vector3.new(0, 82, 0))
			* CFrame.Angles(0, 0, math.rad(90)),
	})
	task.delay(0.4, function()
		if part.Parent then
			TweenService:Create(part, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Size = Vector3.new(170, 2.4, 2.4),
				Transparency = 0.4,
			}):Play()
		end
	end)
	task.delay(1.45, function() part:Destroy() end)
	local part2 = newPart(ctx.folder, {
		Name = "VoidColumnHeart", Shape = Enum.PartType.Cylinder, Color = black, Material = Enum.Material.SmoothPlastic, Transparency = 0.05,
		Size = Vector3.new(170.4, holeHalf * 0.7, holeHalf * 0.7), CFrame = part.CFrame,
	})
	TweenService:Create(part2, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(170.4, 0.05, 0.05),
		Transparency = 1,
	}):Play()
	task.delay(0.35, function() part2:Destroy() end)
	local sum, bottom = mouth + Vector3.new(0, 70, 0), self.bottom
	self.beam = newPart(ctx.folder, {
		Name = "VoidBeam", Shape = Enum.PartType.Cylinder, Color = white, Material = Enum.Material.Neon, Transparency = 0.05,
		Size = Vector3.new((sum - bottom).Magnitude, 2.4, 2.4), CFrame = CFrame.new((sum + bottom) / 2)
			* CFrame.Angles(0, 0, math.rad(90)),
	})
	self:_ring(mouth, 95, white, 0.75, true)
	task.delay(0.04, function()
		if self.boltHost.Parent then self:_ring(mouth, 70, white, 0.6, true, self.gy + 3) end
	end)
	task.delay(0.08, function()
		if self.boltHost.Parent then self:_darkRing(mouth, 115, 0.95) end
	end)
	task.delay(0.2, function()
		if self.boltHost.Parent then
			self:_ring(mouth, 145, Color3.fromRGB(196, 200, 210), 1.15, false)
		end
	end)

	local part3 = newPart(ctx.folder, {
		Name = "VoidDistort", Shape = Enum.PartType.Ball, Color = white, Material = Enum.Material.Glass, Transparency = 0.45, Size = Vector3.new(4, 4, 4),
		CFrame = CFrame.new(mouth + Vector3.new(0, 2.5, 0)),
	})
	TweenService:Create(part3, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(75, 75, 75),
		Transparency = 1,
	}):Play()
	task.delay(0.8, function() part3:Destroy() end)

	for i, strike in ipairs(self.strikes) do
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		strike.p0 = mouth + Vector3.yAxis * self.rng:NextNumber(4, 12)
		strike.p1 = mouth
			+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * (cfg.RingHalf + self.rng:NextNumber(1, 4))
			+ Vector3.new(0, 0.2, 0)
		strike.untilT, strike.nextJag, strike.big = t0 + 0.45 + 0.1 * i, 0, true
	end
	for _, bolt in ipairs(self.bolts) do
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		bolt.p0 = mouth + Vector3.yAxis * self.rng:NextNumber(2, 20)
		bolt.p1 = bolt.p0
			+ Vector3.new(math.cos(angle), self.rng:NextNumber(-0.3, 0.6), math.sin(angle)).Unit
				* self.rng:NextNumber(5, 10)
		bolt.untilT, bolt.nextJag, bolt.big = t0 + self.rng:NextNumber(0.25, 0.5), 0, false
	end
	self.flashPart.CFrame = CFrame.new(mouth + Vector3.new(0, 3, 0))
	self.flashT = t0

	if ctx.ground then
		ctx.ground:Burst(t0)
		for _, v in ipairs(ctx.ground.debris or {}) do
			local y = math.max(self.gy - v.part.Position.Y, 0)
			v.v = Vector3.new(v.v.X * 2.6, math.max(v.v.Y * 1.5, math.sqrt((y + 9) * 110)), v.v.Z * 2.6)
		end
	end
	local function outward(position: Vector3)
		local product = (position - mouth) * Vector3.new(1, 0, 1)
		if product.Magnitude > 0.1 then
			return product.Unit
		end
		return Vector3.new(math.cos(position.X), 0, math.sin(position.X))
	end
	for _, rock in ipairs(self.rocks) do
		if rock.part.Parent then
			self:_fling(
				rock.part,
				outward(rock.part.Position) * self.rng:NextNumber(16, 28) + Vector3.yAxis * self.rng:NextNumber(22, 32)
			)
			if rock.socket then rock.socket.Transparency = 1 end
		end
	end
	self.rocks = {}
	for _, frag in ipairs(self.frags) do
		if frag.part then
			self:_fling(
				frag.part,
				outward(frag.part.Position) * self.rng:NextNumber(14, 26) + Vector3.yAxis * self.rng:NextNumber(22, 32)
			)
		end
	end
	local tile = ctx.ground and ctx.ground.tile
	local color = if tile then tile.Color else Color3.fromRGB(150, 130, 110)
	for _ = 1, 16 do
		local y = if self.rng:NextNumber() < 0.6 then 0.5 else 1
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		local part4 = newPart(ctx.folder, {
			Name = "VoidDebris", Color = color:Lerp(black, self.rng:NextNumber(0.1, 0.5)), Material =
				if tile then tile.Material else Enum.Material.Slate,
			Size = Vector3.new(y * self.rng:NextInteger(1, 2), y, y * self.rng:NextInteger(1, 2)), CFrame = CFrame.new(
				mouth + Vector3.new(math.cos(angle), 0, math.sin(angle)) * holeHalf * 0.6 + Vector3.yAxis
			),
		})
		self:_fling(
			part4,
			Vector3.new(math.cos(angle), 0, math.sin(angle)) * self.rng:NextNumber(18, 34)
				+ Vector3.yAxis * self.rng:NextNumber(20, 36)
		)
	end
	if self.inward then self.inward:Clear() end
	if self.inMotes then self.inMotes:Clear() end
	self:_sparks(mouth + Vector3.new(0, 0.8, 0), 60, 30, 0.55)
end

function Secret:_freeze(camGlitchT: number, cam: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local sfx = ctx.sfx
	if not self.frozen then
		self.frozen = true
		self:_tear(0.6)
		for _, emitter in ipairs(self.emitters) do
			if emitter.Parent then emitter.TimeScale = 0 end
		end
		for _, score in ipairs(sfx.live) do
			if score.Parent and score ~= self.score then sfx:Fade(score, 0.04) end
		end
		self.hum, self.rumble, self.vibe = nil, nil, nil

		if self.score and self.score.Parent then self.score:Pause() end
		self.tone = sfx:Play("voidTone", { loop = true, vol = 0 })
		sfx:Ramp(self.tone, 0.08, 0.15)
		self.fz = { pos = ctx.cam.pos, look = ctx.cam.look, fov = ctx.cam.fov }
		ctx.cam.shakeUntil = 0
		local odds = self.odds
		if odds and not odds.locked then
			odds.num.TextColor3 = color
			odds.numS.Color = white
		end
		if ctx.ground and ctx.ground.light then ctx.ground.light.Brightness = 0 end
		if self.glowShaft then self.glowShaft.Transparency, self.glowDeep.Transparency = 1, 1 end
		for _, seam in ipairs(self.seams or {}) do
			if seam.lit then seam.core.Transparency = math.max(seam.core.Transparency, 0.75) end
		end
		if self.eggHL then self.eggHL.OutlineTransparency = 1 end
		if self.cc then
			self.cc.Saturation, self.cc.Contrast, self.cc.Brightness = -0.97, 0.3, -0.12
		end
		if self.moteLight then self.moteLight.Brightness = 0 end
	end
	local result = seg(camGlitchT, cfg.FreezeStart, cfg.FreezeEnd)

	for _, depthLine in ipairs(self.depthLines or {}) do
		depthLine.part.Transparency = math.max(depthLine.part.Transparency, lerp(depthLine.base, 1, smooth(result * 3)))
	end

	if self.rim then
		local len = #self.rim
		local result2 = seg(camGlitchT, cfg.FreezeStart + 0.06, cfg.FreezeEnd - 0.06)
		local product = smooth(result2) * len
		for i, v in ipairs(self.rim) do
			local alpha = clamp01(product - (i - 1))
			if alpha > 0 then
				v.shown = true
				local lerped = v.a:Lerp(v.b, alpha)
				v.part.Size = Vector3.new(0.08, 0.04, math.max((lerped - v.a).Magnitude, 0.02))
				v.part.CFrame = CFrame.lookAt((v.a + lerped) / 2, v.b)
				v.part.Transparency = 0.05
			end
		end
	end

	local fz = self.fz
	local difference = fz.look - fz.pos
	local product = (if difference.Magnitude > 0.01 then difference.Unit else Vector3.zero) * 0.25 * smooth(result)
	ctx.cam:Apply(fz.pos + product, fz.look, fz.fov - 1.2 * smooth(result), cam, 30, self.gy + 0.9)
end

function Secret:_unfreeze()
	self.frozen = false
	for _, emitter in ipairs(self.emitters) do
		if emitter.Parent then emitter.TimeScale = 1 end
	end
	if self.score and self.score.Parent then self.score:Resume() end
	local odds = self.odds
	if odds and not odds.locked then
		odds.num.TextColor3 = white
		odds.numS.Color = black
	end
end

local list = { "?", "#", "@", "$", "%", "&", "?", "#" }

function Secret:_oddsString(): string
	local odds = self.odds
	local texts = {}
	for i = 1, #odds.plain do
		if i <= odds.revealed then
			table.insert(texts, '<font color="#FFFFFF">' .. odds.plain:sub(i, i) .. "</font>")
		else
			local v
			if i < #odds.plain and self.rng:NextNumber() < 0.38 then
				v = tostring(self.rng:NextInteger(if i == 1 then 1 else 0, 9))
			else
				v = list[self.rng:NextInteger(1, #list)]
			end
			local text = self.rng:NextNumber() < 0.5 and "#A2A4AE" or "#5C5E68"
			table.insert(texts, '<font color="' .. text .. '">' .. v .. "</font>")
		end
	end
	return table.concat(texts)
end

function Secret:_tickInterval(p: number)
	local cfg = self.ctx.cfg
	local odds = self.odds
	if p >= cfg.FreezeStart - 0.05 and p < cfg.FreezeEnd + 0.2 then return nil end
	if p < cfg.FreezeStart then
		return lerp(0.3, 0.065, seg(p, cfg.OddsTease, cfg.FreezeStart) ^ 1.3)
	end
	return lerp(0.08, 0.22, seg(p, cfg.FreezeEnd + 0.2, odds.lockAt) ^ 1.4)
end

function Secret:_tick(p: number, dt: number)
	RarityReveal.Sfx("CineTick", p, dt * 0.94)
	task.delay(0.028, function() RarityReveal.Sfx("CineTick", p * 0.45, dt * 0.5) end)
end

function Secret:_oddsTease(camGlitchT: number)
	local cfg = self.ctx.cfg
	local odds = self.odds
	if not odds or not odds.root.Parent then return end
	if odds.locked then return Legendary._oddsTease(self, camGlitchT) end
	if odds.countUp then return Legendary._countOdds(self, camGlitchT) end
	local v = (camGlitchT - cfg.OddsTease) / 0.3
	local smoothed = smooth(v)
	odds.num.TextTransparency, odds.numS.Transparency = 1 - smoothed, 1 - smoothed
	odds.cap.TextTransparency, odds.capS.Transparency = 1 - smoothed * 0.15, 1 - smoothed * 0.15
	if smoothed <= 0 then return end
	odds.cap.Text = "CALCULATING" .. string.rep(".", math.floor(camGlitchT * 3) % 3 + 1)
	if not odds.plain then
		odds.num.Text = "1 IN ???"
		return
	end
	if odds.lockAt <= camGlitchT then
		self:_lockOdds(camGlitchT)
		return
	end

	if not odds.glitchNext then odds.glitchNext = cfg.OddsTease + 1.4 end
	if camGlitchT >= odds.glitchNext and camGlitchT < cfg.FreezeStart - 0.4 then
		odds.glitchNext = camGlitchT + self.rng:NextNumber(1.3, 2.4)
		odds.holdUntil = camGlitchT + self.rng:NextNumber(0.16, 0.32)
		odds.inv = camGlitchT
	end
	local flag = odds.inv ~= nil and camGlitchT - odds.inv < 0.07
	odds.numS.Color = if flag then white else black
	if odds.holdUntil then
		if camGlitchT < odds.holdUntil then
			odds.num.TextColor3 = if flag then color else Color3.fromRGB(205, 208, 216)
			return
		end
		odds.holdUntil = nil
		odds.burst = 3
		odds.next = camGlitchT
	end
	local result = self:_tickInterval(camGlitchT)
	if result and odds.burst then result = 0.035 end
	if result and odds.next <= camGlitchT then
		odds.next = camGlitchT + result
		if odds.burst then
			odds.burst -= 1
			if odds.burst <= 0 then odds.burst = nil end
		end
		local flag2 = false
		if
			odds.revealed < #odds.plain - 1
			and odds.reveals[odds.revealed + 1]
			and odds.reveals[odds.revealed + 1] <= camGlitchT
		then
			odds.revealed += 1
			flag2 = true
			odds.pop = camGlitchT
		end
		odds.num.Text = "1 IN " .. self:_oddsString()
		local clamp01_2 = clamp01((camGlitchT - cfg.OddsTease) / (odds.lockAt - cfg.OddsTease))
		if flag2 then
			self:_tick(0.55 + 0.15 * clamp01_2, 1.1 + 0.5 * clamp01_2)
		elseif camGlitchT - (odds.lastTick or -1) >= 0.03 then
			self:_tick(0.28 + 0.14 * clamp01_2, 0.85 + 0.6 * clamp01_2)
		end
		odds.lastTick = camGlitchT
	end
	local alpha = math.exp(-(camGlitchT - odds.pop) * 9)
	odds.scale.Scale = (self.ctx.uiScale or 1) * (alpha * 0.12 + 0.9)
	odds.num.TextColor3 = if flag then color else Color3.fromRGB(205, 208, 216):Lerp(white, alpha)
end

function Secret:_lockOdds(p: number)
	if self.odds and self.odds.locked then return end
	Legendary._lockOdds(self, p)
	local odds = self.odds
	if odds then
		odds.num.TextColor3 = white
		odds.numS.Color = black
		odds.cap.TextColor3 = white
	end
	self.ctx.sfx:Play("voidReveal")
end

function Secret:_actor(camGlitchT: number)
	local ctx = self.ctx
	local actor, spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	if camGlitchT < cfg.Pull1 then return Legendary._actor(self, camGlitchT) end
	local faceIn, sideR = self.faceIn, self.sideR
	local difference = -faceIn * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local difference2 = -faceIn * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local h0 = self.H0
	local flag, flag2 = false, false
	local clamped = math.clamp(camGlitchT - (self.lastT or camGlitchT), 0, 0.1)
	self.lastT = camGlitchT
	local position = self.H0.Position + self.gripOff
	local sum = self.mouth + Vector3.new(0, 0.2, 0)
	local unit = Vector3.new(faceIn.X, 0, faceIn.Z).Unit
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)

	if camGlitchT < cfg.EggBurst then
		local result, result2 = 1.5, 0.45
		local _reach = v.reach
		local result3
		local _cg = self.cg
		local v2
		local v3 = 0
		local v4 = 0
		local v5 = 1
		local currentPosition = position
		local z
		local v6 = 0
		if camGlitchT < cfg.Pull1End then
			local result4 = seg(camGlitchT, cfg.Pull1, cfg.Pull1Peak)
			result3 = blend(v.reach, v.tug, smooth(result4))
			v2 = self.cg + 0.06 * smooth(result4)
			z = 0.16 * smooth(result4)
			local result5 = seg(camGlitchT, cfg.Pull1Peak - 0.2, cfg.Pull1Peak)
			v3 = 0.25 * smooth(result5)
			self:_once("creak1", camGlitchT >= cfg.Pull1 + 0.12, function()
				sfx:Play("voidResist", { vol = 0.4 })
			end)
			self:_once("vibe", true, function()
				self.vibe = sfx:Play("voidVibe", { loop = true, vol = 0 })
			end)
			self:_once("lock1", camGlitchT >= cfg.Pull1Peak - 0.15, function()
				sfx:Play("voidLock")
				ctx.cam:Shake(0.03, 0.3)
			end)
		elseif camGlitchT < cfg.LookDown then
			local result4 = seg(camGlitchT, cfg.Pull1End, cfg.LookDown)
			result3 = blend(v.tug, v.confused, smooth(result4 * 1.8))
			v2 = self.cg + 0.06 - 0.1 * smooth(result4)
			local v7 = result4 * 2
			z = lerp(0.16, -0.05, smooth(v7))

			local result5 = seg(camGlitchT, cfg.Pull1End + 0.05, cfg.Pull1End + 0.4)
			v5 = 1 - smooth(result5)
			if camGlitchT < cfg.Pull1End + 0.3 then
				currentPosition = self:_spearTop():Lerp(position, 0.5)
			else
				currentPosition = self.Pg - ctx.fwd * 40 + Vector3.new(0, 2.4, 0)
			end
			self:_once("cloth3", true, function() sfx:Play("cloth") end)
		elseif camGlitchT < cfg.Pull2 then
			local result4 = seg(camGlitchT, cfg.LookDown, cfg.Hesitate)
			result3 = blend(v.confused, v.lookDown, smooth(result4))
			v2 = self.cg - 0.04 + 0.08 * smooth(result4)
			z = -0.05 + 0.1 * smooth(result4)
			v5 = 0
			if camGlitchT < cfg.LookDown + 0.6 then
				currentPosition = self.Pg - ctx.fwd * 40 + Vector3.new(0, 2.4, 0)
			elseif camGlitchT < cfg.Hesitate + 0.1 then
				currentPosition = vector3
			else
				currentPosition = sum
			end
			if cfg.Hesitate <= camGlitchT then
				v2 += math.sin((camGlitchT - cfg.Hesitate) * 6) * 0.02
			end
		elseif camGlitchT < cfg.VoidPull then
			local result4 = seg(camGlitchT, cfg.Pull2, cfg.Pull2 + 0.25)
			local smoothed = smooth(result4)
			local result5 = seg(camGlitchT, cfg.Pull2 + 0.15, cfg.Pull2Peak)
			local alpha = smooth(result5)
			result = lerp(1.5, 2.2, smoothed)
			result2 = lerp(0.45, 1, smoothed)

			result3 = blend(blend(v.lookDown, v.plant, smoothed), v.heaveAll, alpha)
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(camGlitchT * 47) * 3.5 * alpha)
			result3.Root = (result3.Root or identity) * Euler(math.sin(camGlitchT * 39) * 1.6 * alpha)
			result3.Neck = (result3.Neck or identity) * Euler(math.sin(camGlitchT * 43) * 2 * alpha)
			v2 = self.cg + 0.12 * smoothed + 0.3 * alpha + math.sin(camGlitchT * 31) * 0.04 * alpha
			z = 0.34 * alpha
			local result6 = seg(camGlitchT, cfg.Pull2, cfg.Pull2 + 0.22)
			v5 = smooth(result6)

			v3 = 0.3 + 0.7 * alpha
			if camGlitchT < cfg.Pull2 + 0.3 then
				currentPosition = position
			elseif math.sin(camGlitchT * 2.4) > 0.5 then
				currentPosition = sum
			else
				currentPosition = position
			end
			self:_once("regrip", true, function() sfx:Play("grip", { vol = 0.4 }) end)
			self:_once("plant2", camGlitchT >= cfg.Pull2 + 0.12, function()
				sfx:Play("stomp")
				self:_dustAt(self.Pg, 6, 1)
			end)
			self:_once("grind2", camGlitchT >= cfg.Pull2 + 0.25, function()
				sfx:Play("voidStrain")
				sfx:Play("voidTension")
			end)
			self:_once("lock2", camGlitchT >= cfg.Pull2Peak - 0.3, function()
				sfx:Play("voidLock", { speed = 0.33, vol = 0.6 })
				ctx.cam:Shake(0.05, 0.35)
			end)
		elseif camGlitchT < cfg.Notice then
			local result4 = seg(camGlitchT, cfg.VoidPull, cfg.Notice)
			local result5 = seg(camGlitchT, cfg.VoidPull, cfg.VoidPull + 0.5)
			local smoothed = smooth(result5)
			v6 = 0.75 * smooth(result4) + math.sin(camGlitchT * 9) * 0.05 * smoothed
			result = 2.1
			result2 = 0.95
			result3 = blend(v.heaveAll, v.dragged, smoothed)
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(camGlitchT * 41) * 2.5)
			v2 = self.cg + 0.36
			z = lerp(0.34, 0.5, smoothed)
			v4 = 5 * smooth(result4)
			v3 = 0.5
			currentPosition = if math.sin(camGlitchT * 2) > 0.1 then sum else position
			self:_once("pull", true, function()
				sfx:Play("drag", { vol = 0.4, speed = 0.8 })
				sfx:Play("charge", { speed = 0.5, vol = 0.3 })
				ctx.cam:Shake(0.08, 0.4)
			end)
			if (self.nextSkid or 0) <= camGlitchT then
				self.nextSkid = camGlitchT + 0.45
				self:_dustAt(self.Pg + unit * v6, 4, 0.8)
			end
		elseif camGlitchT < cfg.Inward then
			local result4 = seg(camGlitchT, cfg.Notice, cfg.Notice + 0.35)
			local alpha = smooth(result4)
			result = 2.1
			result2 = 0.95
			v6 = 0.75
			result3 = blend(v.dragged, v.stare, alpha)
			v2 = self.cg + 0.36 - 0.08 * alpha
			z = 0.5 - 0.1 * alpha
			v4 = 5
			v3 = 0.15
			currentPosition = if ctx.egg then self.bottom + Vector3.yAxis * (ctx.egg.h * 0.6) else sum
		else
			local result4 = seg(camGlitchT, cfg.Inward, cfg.FreezeStart)
			local v7 = result4 * 3
			local alpha = smooth(v7)
			result = 2.3
			result2 = 1.05
			v6 = 0.75 + 0.3 * smooth(result4)
			result3 = blend(v.stare, v.dragged, alpha)
			result3.Root = (result3.Root or identity) * Euler(6 * alpha)
			result3.Waist = (result3.Waist or identity) * Euler(8 * alpha + math.sin(camGlitchT * 51) * 3 * alpha)
			result3.Neck = (result3.Neck or identity) * Euler(math.sin(camGlitchT * 47) * 2.5 * alpha)
			v2 = self.cg + 0.42
			z = 0.4 + 0.25 * alpha
			v4 = 5 + 9 * smooth(result4)
			v3 = 0.9
			currentPosition = sum
			if (self.nextSkid or 0) <= camGlitchT then
				self.nextSkid = camGlitchT + 0.22
				self:_dustAt(self.Pg + unit * v6, 5, 0.9)
			end
		end
		self.vibeVol = v3 * 0.32 + 0.04
		h0 = self:_anchored(camGlitchT, v3, v4)
		self.spearNow = h0
		local dragP = self.Pg + unit * v6
		self.dragP = dragP
		local stance, v7 = self:_stance(dragP, faceIn, result, result2)
		local position2 = h0.Position
			+ h0.Rotation:VectorToWorldSpace(self.H0.Rotation:VectorToObjectSpace(self.gripOff))
		local difference3 = position2
			- (h0.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis) * 0.62
		self:_solveGrab(
			self:_rootAt(dragP, faceIn, v2) * CFrame.new(0, 0, z),
			result3,
			stance,
			v7,
			position2,
			difference3,
			difference,
			difference2,
			1,
			v5,
			self:_lookStep(currentPosition, 1, clamped)
		)
		flag2 = true
	elseif camGlitchT < cfg.KnockEnd then
		flag = true
		self.spearGone = true
		local result = seg(camGlitchT, cfg.EggBurst, cfg.KnockEnd)
		local dragP = self.dragP or self.Pg
		local v2 = 2.2 * (1 - (1 - result) ^ 2)
		local sum2 = dragP + self.away * v2
		actor:SetPose(
			self:_rootAt(sum2, faceIn, lerp(0.42, 0.85, smooth(result)))
				* CFrame.new(0, 0, math.sin(math.pi * result) * 0.22),
			blend(v.dragged, v.thrown, smooth(result * 2.2))
		)
		self:_look(self.mouth + Vector3.new(0, 1.5, 0), 1, clamped)
		local stance, v3 = self:_stance(dragP, faceIn, 2.1, 0.95)
		local stance2, v4 = self:_stance(dragP + self.away * 2.2, faceIn, 1.8, 0.8)
		self:_feet(
			Legendary._stepFoot(stance, stance2, result * 1.8, 0.32),
			Legendary._stepFoot(v3, v4, result * 1.8 - 0.6, 0.32),
			faceIn,
			1
		)
		self:_once("stumble1", result > 0.15, function()
			sfx:Play("step")
			sfx:Play("cloth")
		end)
		self:_once("stumble2", result > 0.6, function()
			sfx:Play("step")
			self:_dustAt(sum2, 6, 0.9)
		end)
	elseif self.exited then
		if not actor.hidden then actor:Hide() end
		if spear then spear:SetVisible(false) end
		return
	else
		flag = true
		local ratio = (camGlitchT - cfg.LeapStart) / cfg.LeapDur
		local sum2 = (self.dragP or self.Pg) + self.away * 2.2
		local position2 = self:_rootAt(sum2, faceIn, 0.85).Position
		local v2 = ratio / 0.12
		local remaining = 1 - smooth(v2)
		local v3
		if ratio <= 1 then
			v3 = 15 * ratio * (1 - 0.25 * ratio)
		else
			v3 = 11.25 + 13 * (ratio - 1) + 9 * (ratio - 1) ^ 2
		end
		local position3 = position2 + self.away * (math.min(ratio, 1.6) * 9) + Vector3.yAxis * (v3 - 0.35 * remaining)
		local v4 = 2 * math.pi * smooth((ratio - 0.08) / 0.9)
		local cframe = CFrame.lookAt(Vector3.zero, faceIn)
		local rotation = cframe.Rotation
		local v5
		if ratio < 0.12 then
			v5 = blend(v.thrown, v.leapCrouch, smooth(ratio / 0.12))
		elseif ratio < 0.3 then
			v5 = blend(v.leapCrouch, v.tuck, smooth((ratio - 0.12) / 0.18))
		elseif ratio < 0.85 then
			v5 = v.tuck
		else
			v5 = blend(v.tuck, v.leap, smooth((ratio - 0.85) / 0.3))
		end
		actor:SetPose(CFrame.new(position3) * CFrame.fromAxisAngle(sideR, v4) * rotation, v5)
		local v6 = ratio / 0.16
		local remaining2 = 1 - smooth(v6)
		if remaining2 > 0 then
			local stance, v7 = self:_stance(sum2, faceIn, 1.8, 0.8)
			self:_feet(stance, v7, faceIn, remaining2)
		end
		self:_once("launch", ratio >= 0.1, function()
			sfx:Play("leap", { vol = 0.7 })
			sfx:Play("fly", { vol = 0.45 })
			sfx:Play("landThud", { speed = 0.8 })
			sfx:Play("flip")
			self:_dustAt(sum2, 14, 1.6)
			self:_ring(sum2, 7, white, 0.35, true)
			ctx.cam:Shake(0.07, 0.2)
			if self.trail then self.trail.Enabled = true end
		end)
		if ratio > 1 and (self:_offScreen() or camGlitchT > cfg.LeapStart + 6) then
			self.exited = true
			if self.trail then self.trail.Enabled = false end
		end
	end

	self:_floorGuard()
	actor:Commit()
	if spear then
		if flag2 then
			self.contact = actor:PartCF("RightHand"):Inverse() * h0
			self.pullCF = h0
		end
		if flag then
			local cframe = actor:PartCF("RightHand")
			if not self.contact then
				self.contact = cframe:Inverse() * (self.pullCF or spear:HandleCF())
			end
			if not self.contactT then self.contactT = camGlitchT end
			local v2 = (camGlitchT - self.contactT) / 0.4
			local alpha = smooth(v2)
			spear:SetHandle(cframe * self.contact:Lerp(self.grip, alpha))
		else
			spear:SetHandle(h0)
		end
	end
end

function Secret:_egg(camGlitchT: number, _: number)
	local ctx = self.ctx
	local egg, cfg, sfx = ctx.egg, ctx.cfg, ctx.sfx
	if not egg or egg.broken then return self.eggPos end
	local h = egg.h
	local sum = self.bottom + Vector3.yAxis * (h / 2 + 0.15)
	local sum2 = self.mouth + Vector3.yAxis * (h * 0.05)
	local sum3 = self.mouth + Vector3.yAxis * (h * 0.5 + 5.5)
	local eggHL = self.eggHL
	local ry = 0.35 * (cfg.EggHang - cfg.EggPeek)
	local position, cframe

	if camGlitchT < cfg.EggPeek then
		position = sum
		cframe = CFrame.identity

		local result = seg(camGlitchT, cfg.EggGlint, cfg.EggGlint + 0.4)
		local smoothed = smooth(result)
		if eggHL then
			eggHL.OutlineTransparency = if self.erupted then 0.45 else 1 - 0.3 * smoothed
		end
		egg:SetGlow(if self.erupted then 1 else 0.5 * smoothed)
	elseif camGlitchT < cfg.EggHang then
		local result = seg(camGlitchT, cfg.EggPeek, cfg.EggHang)
		position = sum:Lerp(sum2, smooth(result))
		cframe = CFrame.Angles(0, 0.35 * (camGlitchT - cfg.EggPeek), 0)
		if eggHL then
			eggHL.OutlineTransparency = 0.45 - 0.45 * smooth(result * 1.4)
		end
		egg:SetGlow(1 + 1.4 * result)
		self:_once("rise", true, function() sfx:Play("voidRise") end)
		if (self.nextEggArc or 0) <= camGlitchT and result > 0.4 then
			self.nextEggArc = camGlitchT + self.rng:NextNumber(0.35, 0.6)
			self:_eggArc(camGlitchT, position, 0.12)
		end
	elseif camGlitchT < cfg.EggLaunch then
		position = sum2
		cframe = CFrame.Angles(0, ry, 0)
		local difference = camGlitchT - (cfg.EggHang + 0.22)
		if difference > 0 and difference < 0.05 then position += ctx.right * 0.12 end
		if eggHL then eggHL.OutlineTransparency = 0 end
		self:_once("hang", true, function() self:_tick(0.45, 0.5) end)
	elseif camGlitchT < cfg.EggHover then
		local result = seg(camGlitchT, cfg.EggLaunch, cfg.EggHover)
		local v = result ^ 1.6
		local alpha = smooth(v)
		position = sum2:Lerp(sum3, alpha)
		cframe = CFrame.Angles(0, ry + math.rad(324) * alpha, 0)
		self:_once("eggLaunch", true, function()
			sfx:Play("fly", { vol = 0.5 })
			sfx:Play("energy")
			sfx:Play("zap", { speed = 0.7, vol = 0.3 })
			self:_ring(self.mouth, 30, white, 0.5, true)
			self:_sparks(self.mouth + Vector3.new(0, 0.5, 0), 36, 20, 0.45)
			sfx:Play("voidBoom2", { vol = 0.35, speed = 1.1 })
			ctx.cam:Shake(0.12, 0.3)
			egg:SetTrail(30)
		end)
		egg:SetGlow(2.4 + 1.6 * alpha)
	elseif camGlitchT < cfg.Hatch then
		local result = seg(camGlitchT, cfg.EggHover, cfg.EggHover + 0.5)
		position = sum3 + Vector3.new(0, 0.16, 0) * math.sin((camGlitchT - cfg.EggHover) * 2.2) * smooth(result)
		local maxValue = 0
		for i, crack in ipairs(cfg.Cracks) do
			if crack <= camGlitchT then
				maxValue = math.max(maxValue, math.exp(-(camGlitchT - crack) * 7) * (0.7 + i * 0.3))
			end
			self:_once("crack" .. i, crack <= camGlitchT, function()
				sfx:Play("eggCrack" .. i)
				sfx:Play("zap", { vol = 0.28, speed = 0.8 })
				egg:Crack(i, ctx.cam.cam.CFrame.Position)

				for _, crack in ipairs(egg.cracks or {}) do
					if not crack.secret then
						crack.secret = true
						crack.rel = CFrame.new(crack.rel.Position * 1.13) * crack.rel.Rotation
						crack.part.Size = Vector3.new(0.13, 0.13, crack.part.Size.Z + 0.05)
						crack.part.Color = white
					end
				end
				egg:SetGlow(4 + 1.5 * i)
				ctx.cam:Shake(0.05 + 0.03 * i, 0.25)
				self:_eggArc(camGlitchT, position, 0.18)
				self:_eggArc(camGlitchT, position, 0.18)
			end)
		end
		if (self.nextEggArc or 0) <= camGlitchT then
			self.nextEggArc = camGlitchT + self.rng:NextNumber(0.25, 0.5)
			self:_eggArc(camGlitchT, position, 0.12)
		end
		cframe = CFrame.Angles(
			maxValue * math.rad(10) * math.sin(camGlitchT * 40),
			ry + math.rad(324) + (camGlitchT - cfg.EggHover) * 0.8,
			maxValue * math.rad(8) * math.cos(camGlitchT * 37)
		)
		egg:SetTrail(4)

		self:_once("blackFlash", camGlitchT >= cfg.Hatch - 0.1, function()
			self:_flash(black, 0.8, 0.09, true)
		end)
	else
		self:_once("hatch", true, function()
			self.eggPos = egg.center and egg.center.Position or sum3
			egg:Break()
			ctx.cam:Shake(0.14, 0.4)
			sfx:Play("voidBoom2", { vol = 0.4, speed = 0.85 })
			self:_ring(self.eggPos, 34, white, 0.55, true, self.eggPos.Y - 0.1)
			self:_eggArc(camGlitchT, self.eggPos, 0.2)
			self:_eggArc(camGlitchT, self.eggPos, 0.2)
			self:_eggArc(camGlitchT, self.eggPos, 0.2)
			self:_startReveal(false)
		end)
		return self.eggPos
	end
	egg:Place(CFrame.new(position) * cframe)
	return position
end

function Secret:_shots(camGlitchT: number, egg: Vector3?)
	local ctx = self.ctx
	local cfg, g, fwd, right = ctx.cfg, ctx.G, ctx.fwd, ctx.right
	local actor = ctx.actor
	local v = actor and actor.cf and actor.cf.UpperTorso and not actor.hidden
	local v2 = if v then actor.cf.UpperTorso.Position else Vector3.new(self.Pl.X, self.gy + 3, self.Pl.Z)
	local v3 = if v and actor.cf.RightHand
		then actor.cf.RightHand.Position:Lerp(actor.cf.LeftHand.Position, 0.5)
		else self.H0.Position
	local lerped = self.H0.Position:Lerp(g, 0.35)
	local mouth = self.mouth
	local vector3 = Vector3.new(mouth.X, self.gy, mouth.Z)
	local vector3_2 = Vector3.new(self.Pg.X, self.gy, self.Pg.Z)
	local v4 = egg or self.bottom + Vector3.new(0, 2, 0)
	local faceIn, sideR = self.faceIn, self.sideR
	local function around(vector3: Vector3, p: number, p2: number, p3: number)
		return vector3 + CFrame.fromAxisAngle(Vector3.yAxis, p) * -fwd * p2 + Vector3.yAxis * p3
	end
	local function u(a, b)
		local result = seg(camGlitchT, a, b)
		return smooth(result)
	end
	local at = cfg.Touch + 1.2
	local at2 = cfg.Hesitate + 0.3
	local at3 = cfg.Pull2 + 0.9
	local list = {
		{
			at = 0,
			blend = 0.5,
			fn = function()
				local t = u(0, cfg.JumpStart + 0.35)
				local lerped2 = lerped:Lerp(lerped + right * 2.5, t * 0.6)
				return around(lerped2, lerp(-0.45, -0.05, t), lerp(7.4, 6.2, t), lerp(2.4, 1.8, t)), lerped2, 62
			end,
		},
		{
			at = cfg.JumpStart + 0.1,
			blend = 0.4,
			fn = function()
				local t = u(cfg.JumpStart, cfg.StepStart)
				local lerped = Vector3.new(self.Pl.X, self.gy + 2.4, self.Pl.Z):Lerp(v2, 0.4)
				return around(lerped, lerp(-0.5, -0.38, t), lerp(13.5, 11, t), lerp(0.9, 1.3, t)), lerped, 62
			end,
		},
		{
			at = cfg.StepStart,
			blend = 0.55,
			fn = function()
				local t = u(cfg.StepStart, cfg.Touch + 0.3)
				local lerped = v3:Lerp(v2, 0.35)
				return around(lerped, lerp(-0.32, -0.24, t), lerp(7.2, 6.7, t), lerp(0.75, 0.7, t)), lerped, 50
			end,
		},
		{
			at = cfg.Touch + 0.15,
			blend = 0.9,
			fn = function()
				local t = u(cfg.Touch, at)
				local sum = vector3_2:Lerp(vector3, 0.35) + Vector3.yAxis
				return around(sum, lerp(-0.6, -0.5, t), lerp(9.5, 9, t), lerp(17.5, 17, t)), sum, 50
			end,
		},
		{
			at = at,
			blend = 0.8,
			fn = function()
				local t = u(at, at2)
				local lerped = v2:Lerp(v3, 0.4)

				return
					around(lerped, lerp(2.85, 2.74, t), lerp(10.5, 9.6, t), lerp(1.3, 1.05, t)),
					lerped + faceIn * 0.6 + Vector3.new(0, 0.5, 0),
					56
			end,
		},
		{
			at = at2,
			blend = 1,
			fn = function()
				local t = u(at2, at3)
				local sum = vector3_2:Lerp(vector3, 0.3) + Vector3.new(0, 1.2, 0)
				return around(sum, lerp(2.75, 1.3, t), lerp(8.5, 8, t), lerp(4.5, 3.2, t)), sum, lerp(52, 54, t)
			end,
		},
		{
			at = at3,
			blend = 1.3,
			fn = function()
				local t = u(at3, cfg.VoidPull)
				local lerped = v2:Lerp(v3, 0.45)
				return
					lerped - sideR * lerp(6.6, 5.8, t) - faceIn * 1.8 - Vector3.new(0, 0.3, 0),
					lerped + faceIn * 1.2 + Vector3.new(0, 0.4, 0),
					50
			end,
		},
		{
			at = cfg.VoidPull,
			blend = 1.2,
			fn = function()
				local t = u(cfg.VoidPull, cfg.Notice)
				local sum = vector3_2:Lerp(vector3, 0.35) + Vector3.new(0, 1.6, 0)
				return
					sum - sideR * lerp(12, 10.5, t) - faceIn * lerp(2.5, 1, t) + Vector3.yAxis * lerp(2.2, 3, t),
					sum,
					54
			end,
		},
		{
			at = cfg.Notice,
			blend = 0.8,
			fn = function()
				local t = u(cfg.Notice, cfg.Inward)
				return
					vector3_2 - faceIn * lerp(4.8, 4.3, t) - sideR * 1.8 + Vector3.yAxis * lerp(3.8, 3.3, t),
					vector3 - Vector3.new(0, 3, 0),
					56
			end,
		},
		{
			at = cfg.Inward,
			blend = 0.45,
			fn = function()
				local t = u(cfg.Inward, cfg.FreezeStart)
				return
					vector3_2 - faceIn * 6.5 - sideR * 3.5 + Vector3.yAxis * lerp(6, 7, t),
					vector3_2:Lerp(vector3, 0.55) - Vector3.new(0, 0.5, 0),
					lerp(56, 47, t)
			end,
		},
		{
			at = cfg.EggBurst,
			blend = 0.55,
			fn = function()
				local t = u(cfg.EggBurst, cfg.EggPeek + 0.5)
				return
					around(vector3, lerp(-0.42, -0.34, t), lerp(36, 32, t), lerp(14, 11, t)),
					vector3 + Vector3.yAxis * lerp(8, 6, t),
					66
			end,
		},
		{
			at = cfg.EggPeek + 0.5,
			blend = 1.2,
			fn = function()
				local t = u(cfg.EggPeek, cfg.EggHang)
				return
					around(vector3, lerp(-0.34, -0.22, t), lerp(32, 25, t), lerp(11, 7.5, t)),
					v4:Lerp(vector3 + Vector3.new(0, 3, 0), 0.35),
					58
			end,
		},
		{
			at = cfg.EggLaunch,
			blend = 0.6,
			fn = function()
				local t = u(cfg.EggLaunch, cfg.EggHover)
				return around(v4, lerp(-0.22, -0.28, t), lerp(25, 21, t), lerp(-4, 1.5, t)), v4, 58
			end,
		},
		{
			at = cfg.EggHover,
			blend = 1,
			fn = function()
				local t = u(cfg.EggHover, cfg.Hatch)
				return around(v4, lerp(-0.4, 0.3, t), lerp(21, 17, t), lerp(1.5, 3, t)), v4, 56
			end,
		},
	}
	local foundIndex = 1
	for i, item in ipairs(list) do
		if item.at <= camGlitchT then foundIndex = i end
	end
	local item = list[foundIndex]
	local v5, v6, v7 = item.fn()
	local ratio = (camGlitchT - item.at) / item.blend
	local alpha = smooth(ratio)
	if alpha < 1 then
		local v8, v9, v10

		if foundIndex > 1 then
			v8, v9, v10 = list[foundIndex - 1].fn()
		else
			v8 = self.entryPos
			v9 = self.entryLook
			v10 = self.entryFov
		end
		if v8 then
			local lerped2 = v9:Lerp(v6, alpha)
			local vector, vector_2 = v8 - v9, v5 - v6
			local vector3_3 = Vector3.new(vector.X, 0, vector.Z)
			local vector3_4 = Vector3.new(vector_2.X, 0, vector_2.Z)
			if vector3_3.Magnitude > 0.5 and vector3_4.Magnitude > 0.5 then
				local v11 = math.atan2(vector3_3.X, vector3_3.Z)
				local v12 = math.atan2(vector3_4.X, vector3_4.Z)
				local angle = v11 + ((v12 - v11 + math.pi) % (2 * math.pi) - math.pi) * alpha
				local lerped3 = lerp(vector3_3.Magnitude, vector3_4.Magnitude, alpha)
				v5 = lerped2
					+ Vector3.new(
						math.sin(angle) * lerped3,
						lerp(vector.Y, vector_2.Y, alpha),
						math.cos(angle) * lerped3
					)
			else
				v5 = v8:Lerp(v5, alpha)
			end
			v6 = lerped2
			v7 = lerp(v10, v7, alpha)
		end
	end

	if camGlitchT >= cfg.Touch and camGlitchT < cfg.EggBurst then
		local result = u(cfg.Touch, cfg.FreezeStart)
		v7 += (math.sin(camGlitchT * 1.9) * 0.5 + math.sin(camGlitchT * 3.3) * 0.25) * result
		if cfg.VoidPull <= camGlitchT and (self.nextCamGlitch or 0) <= camGlitchT then
			self.nextCamGlitch = camGlitchT + self.rng:NextNumber(1.2, 2.2)
			self.camGlitchT = camGlitchT
		end
		if self.camGlitchT and camGlitchT - self.camGlitchT < 0.05 then
			v7 += 1.6
			v5 += right * 0.08
		end
	end

	if self.tearT and os.clock() - self.tearT < 0.09 then v5 += right * 0.15 end

	if self.eruptT then
		local difference = camGlitchT - self.eruptT
		if difference < 1.4 then
			v7 += math.exp(-difference * 4.5) * 12 * math.cos(difference * 20)
		end
	end
	return v5, v6, v7
end

function Secret:Step(camGlitchT: number, cam: number)
	local ctx = self.ctx
	local cfg = ctx.cfg
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 12, ctx.cam.cam.FieldOfView
	end

	if self.skipped then
		self:_audio(camGlitchT)
		self:_stepBolts(camGlitchT)
		self:_stepDebris(cam)
		if not self.reveal then return end
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v and v2 then ctx.cam:Apply(v, v2, nil, cam, 12, self.gy + 0.8) end
		return
	end

	if camGlitchT >= cfg.FreezeStart and camGlitchT < cfg.FreezeEnd then
		self:_freeze(camGlitchT, cam)
		return
	end
	if self.frozen then self:_unfreeze() end
	if ctx.actor then
		self:_actor(camGlitchT)
	else
		self:_spearAlone(camGlitchT)
	end
	self:_spearAwake(camGlitchT, cam)
	self:_atmosphere(camGlitchT)
	self:_audio(camGlitchT)
	if ctx.ground then
		ctx.ground:Update(camGlitchT, self.gcfg)
		for _, crack in ipairs(ctx.ground.cracks or {}) do
			crack.part.Transparency = 1
		end
		self:_once("crack", cfg.CrackStart <= camGlitchT, function()
			ctx.sfx:Play("crack", { speed = 0.7, vol = 0.4 })
			ctx.cam:Shake(0.03, 0.3)
		end)
	end
	self:_warning(camGlitchT, cam)
	self:_swallow(camGlitchT)
	self:_blocks(camGlitchT)
	self:_oddsTease(camGlitchT)
	local egg = self:_egg(camGlitchT, cam)
	self:_ground(camGlitchT, cam)
	self:_stepBolts(camGlitchT)
	self:_stepDebris(cam)
	if ctx.egg then ctx.egg:StepShards(cam, self.gy) end
	if self.reveal then
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v then ctx.cam:Apply(v, v2, nil, cam, 5, self.gy + 0.8) end
		return
	end
	local shots, v, v2 = self:_shots(camGlitchT, egg)

	local v3 = if self.eruptT and camGlitchT - self.eruptT < 0.3 then 11 else 6.5
	ctx.cam:Apply(shots, v, v2, cam, v3, self.gy + 0.9)
end

function Secret:Skip()
	if self.skipped then return end
	if self.frozen then self:_unfreeze() end
	if self.vignette then self.vignette.Visible = false end
	if self.trail then self.trail.Enabled = false end
	for _, v in ipairs(self.rim or {}) do
		v.part.Transparency = 1
	end
	for _, depthLine in ipairs(self.depthLines or {}) do
		depthLine.part.Transparency = 1
	end
	if self.glowShaft then self.glowShaft.Transparency = 1 end
	if self.glowDeep then self.glowDeep.Transparency = 1 end
	if self.beam then
		self.beam:Destroy()
		self.beam = nil
	end
	for _, emitter in ipairs(self.emitters or {}) do
		if emitter.Parent then
			emitter.Rate = 0
			emitter.TimeScale = 1
			emitter:Clear()
		end
	end
	for _, swallow in ipairs(self.swallowList or {}) do
		pcall(function() swallow.model:Destroy() end)
		if swallow.disc then pcall(function() swallow.disc:Destroy() end) end
	end
	self.swallowList = nil
	for _, rock in ipairs(self.rocks) do
		if rock.socket then pcall(function() rock.socket:Destroy() end) end
	end
	for _, v in ipairs(self.debris or {}) do
		pcall(function() v.part:Destroy() end)
	end
	self.debris = {}
	for _, child in ipairs(self.ctx.folder:GetChildren()) do
		if
			child.Name == "VoidColumn"
			or child.Name == "VoidColumnHeart"
			or child.Name == "VoidDistort"
			or child.Name == "VoidSocket"
		then
			child:Destroy()
		end
	end
	for _, child in ipairs(self.ctx.gui:GetChildren()) do
		if child.Name == "VoidTear" then child:Destroy() end
	end
	self.tearT = nil
	self.score = nil
	self.hum = nil
	self.tone = nil
	self.vibe = nil
	self.rumble = nil
	Mythic._lightRestore(self)
	Legendary.Skip(self)
end

function Secret:Destroy()
	Mythic._lightRestore(self)
	if self.vignette then pcall(function() self.vignette:Destroy() end) end
	Legendary.Destroy(self)
end

return Secret