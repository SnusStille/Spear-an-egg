local RarityAura = {}
RarityAura.__index = RarityAura

local function seq(a: number, b: number): NumberSequence
	return NumberSequence.new(a, b)
end
local function tseq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function RarityAura.new(parent, p: number, p2: number, level: number, color: Color3)
	if level <= 0 or not parent then return nil end
	local self = setmetatable({ level = level, emitters = {}, t0 = os.clock(), alpha = 0 }, RarityAura)
	local flag = level >= 6
	local v = if flag then Color3.fromRGB(255, 246, 214) else color:Lerp(Color3.new(1, 1, 1), 0.45)
	local color2 = if flag then Color3.fromRGB(255, 214, 92) else color
	local rarityAura = Instance.new("Folder")
	rarityAura.Name = "RarityAura"
	rarityAura.Parent = parent
	self.folder = rarityAura
	local auraCentre = Instance.new("Attachment")
	auraCentre.Name = "AuraCentre"
	auraCentre.Parent = parent
	auraCentre.WorldPosition = parent.Position
	self.att = { auraCentre }
	local function emitter(parent, items, rate: number)
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.LightInfluence = 0
		particleEmitter.Rate = 0
		for k, item in pairs(items) do
			particleEmitter[k] = item
		end
		particleEmitter.Parent = parent
		table.insert(self.emitters, { e = particleEmitter, rate = rate })
		return particleEmitter
	end

	emitter(parent, {
		Name = "AuraSparkle", Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Color = ColorSequence.new(v, color2), LightEmission = 0.8,
		Size = tseq({ { 0, 0 }, { 0.3, (level * 0.08 + 0.55) * math.min(1.6, p / 4.5) }, { 1, 0 } }), Transparency = seq(0.05, 0.5), Brightness = 1.6,
		Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.3, 0.9), Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90), Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		ZOffset = 0.5,
	}, ({ 2.5, 4, 6, 8, 10, 12 })[math.min(level, 6)])
	if level >= 2 then
		local product = p * 1.35 * (level >= 5 and 1.35 or level >= 3 and 1.15 or 1)
		local entry = ({ [2] = 0.8, [3] = 0.72, [4] = 0.64, [5] = 0.56, [6] = 0.5 })[math.min(level, 6)]
		emitter(auraCentre, {
			Name = "AuraHalo", Texture = "rbxasset://textures/particles/smoke_main.dds",
			Color = ColorSequence.new(color2), LightEmission = 1, Brightness = level * 0.25 + 1,
			Size = seq(product, product * 1.08), Transparency = tseq({
				{ 0, 1 },
				{ 0.3, entry },
				{ 0.7, entry },
				{ 1, 1 },
			}),
			Lifetime = NumberRange.new(1.6, 1.6), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-12, 12),
			ZOffset = -2,
			LockedToPart = true,
		}, 1.6)
	end
	if level >= 3 then
		local auraLow = Instance.new("Attachment")
		auraLow.Name = "AuraLow"
		auraLow.Parent = parent
		auraLow.WorldPosition = parent.Position - Vector3.new(0, p * 0.45, 0)
		table.insert(self.att, auraLow)
		local particleEmitter = emitter(auraLow, {
			Name = "AuraMotes", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(v, color2), LightEmission = 1,
			Size = tseq({ { 0, 0.1 }, { 0.5, 0.45 }, { 1, 0 } }), Transparency = seq(0.1, 0.85), Brightness = 2,
			Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(1.2, 2.4), SpreadAngle = Vector2.new(25, 25), Acceleration = Vector3.new(0, 0.6, 0),
			Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		}, (level - 3) * 3 + 5)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		auraLow.Axis = Vector3.yAxis
		auraLow.SecondaryAxis = Vector3.xAxis
	end
	if level >= 4 then
		emitter(auraCentre, {
			Name = "AuraSwirl", Texture = "rbxasset://textures/particles/fire_main.dds",
			Color = ColorSequence.new(color2, v), LightEmission = 1,
			Size = tseq({ { 0, p * 0.4 / 4.5 }, { 0.5, p * 1.1 / 4.5 }, { 1, 0 } }), Transparency = tseq({
				{ 0, 1 },
				{ 0.25, 0.45 },
				{ 1, 1 },
			}),
			Brightness = 1.5,
			Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(p2 * 1.2, p2 * 1.6), SpreadAngle = Vector2.new(180, 180), Drag = 3,
			RotSpeed = NumberRange.new(120, 200), Rotation = NumberRange.new(0, 360),
			ZOffset = 0.2,
			Acceleration = Vector3.new(0, 1.2, 0),
		}, (level - 4) * 3 + 7)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color2
		pointLight.Range = p * 1.8
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = auraCentre
		self.light = pointLight
		self.lightB = if flag then 2.2 else 1.3
	end
	if level >= 5 then
		local pillarA = Instance.new("Attachment")
		pillarA.Name = "PillarA"
		pillarA.Parent = parent
		pillarA.WorldPosition = parent.Position - Vector3.new(0, p * 0.5, 0)
		local pillarB = Instance.new("Attachment")
		pillarB.Name = "PillarB"
		pillarB.Parent = parent
		pillarB.WorldPosition = parent.Position + Vector3.new(0, p * 4.5, 0)
		table.insert(self.att, pillarA)
		table.insert(self.att, pillarB)
		local beam = Instance.new("Beam")
		beam.Attachment0 = pillarA
		beam.Attachment1 = pillarB
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Segments = 1
		beam.Width0, beam.Width1 = p2 * 1.5, p2 * 0.35
		beam.Color = ColorSequence.new(v, color2)
		beam.Transparency = seq(1, 1)
		beam.Parent = rarityAura
		self.beam = beam
	end
	if flag then
		emitter(auraCentre, {
			Name = "AuraGlint", Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(Color3.new(1, 1, 1), color2), LightEmission = 1,
			Size = tseq({ { 0, 0 }, { 0.15, p2 * 0.9 }, { 1, 0 } }), Transparency = seq(0, 0.4),
			Lifetime = NumberRange.new(0.35, 0.5), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(0, 90),
			RotSpeed = NumberRange.new(-40, 40), Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			ZOffset = 1,
		}, 1.4)
	end
	return self
end

function RarityAura:Update(_: number, alpha: number)
	if self.dead then return end
	self.alpha = alpha
	local v = 1
	if self.level >= 6 then v = math.sin((os.clock() - self.t0) * 3.1) * 0.2 + 0.8 end
	for _, emitter in ipairs(self.emitters) do
		emitter.e.Rate = emitter.rate * alpha
	end
	if self.light then self.light.Brightness = self.lightB * alpha * v end
	if self.beam then
		local value = 1 - (self.level >= 6 and 0.55 or 0.42) * alpha * v
		self.beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(0.6, 1 - (1 - value) * 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
end

function RarityAura:Destroy()
	if self.dead then return end
	self.dead = true
	for _, emitter in ipairs(self.emitters) do
		if emitter.e.Parent then emitter.e:Destroy() end
	end
	for _, instance in ipairs(self.att or {}) do
		if instance.Parent then instance:Destroy() end
	end
	if self.folder then self.folder:Destroy() end
end

return RarityAura