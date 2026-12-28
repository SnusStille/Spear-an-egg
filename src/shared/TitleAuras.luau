local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local TitleAuras = {}

local tex = {
	FlameWisp = "rbxassetid://92435166045760",
	FireGround = "rbxassetid://89053858632411",
	SmokeDark = "rbxassetid://94678041714919",
	Glint = "rbxassetid://128433187154364",
	Glow = "rbxassetid://112127736032554",
	Shard = "rbxassetid://127483608345690",
	Ring = "rbxassetid://83509734554028",
	Star = "rbxassetid://74510864437337",
	Pixel = "rbxassetid://126829075398082",
	Nebula = "rbxassetid://132579812102797",
	Beam = "rbxassetid://91620203345093",
	Flowers = "rbxassetid://102203021619446",
	Petals = "rbxassetid://124633109708027",
	Roses = "rbxassetid://112565035125573",
}

TitleAuras.TEX = tex
local function rgb(red: number, green: number, blue: number): Color3
	return Color3.fromRGB(red, green, blue)
end
local result = rgb(14, 1, 5)
local function cs(list): ColorSequence
	local colorSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item[1], item[2]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function ns(list): NumberSequence
	local numberSequenceKeypoints = {}
	for _, item in ipairs(list) do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2], item[3] or 0))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function rainbow(p: number, saturation: number, value: number, value2: number?): ColorSequence
	local colorSequenceKeypoints = {}
	for i = 0, p - 1 do
		table.insert(
			colorSequenceKeypoints,
			ColorSequenceKeypoint.new(
				i / (p - 1),
				Color3.fromHSV((i / (p - 1) * 0.85 + (value2 or 0)) % 1, saturation, value)
			)
		)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function quality()
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	return if success and type(result) == "number" and result > 0 then result else 10
end
local VelocityPerpendicular = Enum.ParticleOrientation.VelocityPerpendicular
local FacingCameraWorldUp = Enum.ParticleOrientation.FacingCameraWorldUp
local FacingCamera = Enum.ParticleOrientation.FacingCamera
local VelocityParallel = Enum.ParticleOrientation.VelocityParallel
local v = {
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookStartRandom = true,
}
local v2 = {
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.Random,
	FlipbookStartRandom = true,
}
local function with(node, items)
	local clone = table.clone(node)
	for k, item in pairs(items) do
		clone[k] = item
	end
	return clone
end

local class = {}
class.__index = class

local function newCtx(character, titleId: string, x: number)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	local upperTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not (humanoidRootPart and humanoid and head and upperTorso) then return nil end
	local object = setmetatable({
		emitters = {},
		rates = {},
		secondary = {},
		beams = {},
		lights = {},
		conns = {},
		parts = {},
		ticks = {},
		visible = true,
	}, class)
	local titleAuraFX = Workspace:FindFirstChild("TitleAuraFX") or Instance.new("Folder")
	titleAuraFX.Name = "TitleAuraFX"
	titleAuraFX.Parent = Workspace
	local part = Instance.new("Part")
	part.Name = titleId .. "Aura_" .. character.Name
	part.Size = Vector3.new(x, 0.1, x)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Archivable = false
	part.Parent = titleAuraFX
	table.insert(object.parts, part)
	local function floorCF(): CFrame
		local y = humanoidRootPart.Size.Y / 2 + humanoid.HipHeight - 0.12
		local _, ry = humanoidRootPart.CFrame:ToOrientation()
		return CFrame.new(
			humanoidRootPart.Position
				+ require(script.Parent:WaitForChild("TitlePresence")).Shift(character)
				- Vector3.new(0, y, 0)
		)
			* CFrame.Angles(0, ry, 0)
	end
	part.CFrame = floorCF()
	local startTime = os.clock()
	table.insert(object.conns, RunService.RenderStepped:Connect(function(dt)
		if not humanoidRootPart.Parent then return end
		part.CFrame = floorCF()
		if object.visible then
			local elapsed = os.clock() - startTime
			for _, tick in ipairs(object.ticks) do
				tick(elapsed, dt)
			end
		end
	end))
	local v = {
		aura = object,
		character = character,
		hrp = humanoidRootPart,
		hum = humanoid,
		head = head,
		torso = upperTorso,
		floor = part,
	}
	v.lowQ = quality() <= 3
	function v.att(parent, p: string, position: Vector3?)
		local attachment = Instance.new("Attachment")
		attachment.Name = "TitleAura_" .. p
		attachment.Position = position or Vector3.zero
		attachment.Archivable = false
		attachment.Parent = parent
		table.insert(object.parts, attachment)
		return attachment
	end
	v.center = v.att(part, "Center")
	function v.add(parent, name: string, rate: number, p)
		local secondary = p.Secondary
		p.Secondary = nil
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Name = name
		for k, v3 in pairs(p) do
			particleEmitter[k] = v3
		end
		particleEmitter.Rate = rate
		particleEmitter.Archivable = false
		particleEmitter.Parent = parent
		table.insert(object.emitters, particleEmitter)
		object.rates[particleEmitter] = rate
		if secondary and v.lowQ then
			particleEmitter.Enabled = false
			object.rates[particleEmitter] = 0
		end
		if v.lowQ and not secondary then
			particleEmitter.Rate = math.max(1, math.floor(rate * 0.65))
			object.rates[particleEmitter] = particleEmitter.Rate
		end
		return particleEmitter
	end
	function v.burst(parent, name: string, p)
		local particleEmitter = v.add(parent, name, 0, p)
		particleEmitter.Enabled = false
		object.rates[particleEmitter] = 0
		return particleEmitter
	end
	function v.tick(tick)
		table.insert(object.ticks, tick)
	end
	function v.light(color: Color3, brightness: number, range: number, parent)
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Brightness = brightness
		pointLight.Range = range
		pointLight.Shadows = false
		pointLight.Archivable = false
		pointLight.Parent = parent or v.center
		table.insert(object.lights, pointLight)
		return pointLight
	end
	function v.beam(attachment0, attachment1, items)
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.FaceCamera = true
		beam.Segments = 12
		beam.LightInfluence = 0
		for k, item in pairs(items) do
			beam[k] = item
		end
		beam.Archivable = false
		beam.Parent = v.floor
		table.insert(object.beams, beam)
		return beam
	end

	function v.orbit(count: number, p: number, p2: number, callback, value: number?)
		local atts = {}
		for i = 1, count do
			table.insert(atts, v.att(part, "Orbit" .. i))
		end
		v.tick(function(p3)
			for i, att in ipairs(atts) do
				local angle = p3 * p2 + (i - 1) * (2 * math.pi / count) + (value or 0)
				local y = if type(callback) == "function" then callback(p3, i) else callback
				att.Position = Vector3.new(math.cos(angle) * p, y, math.sin(angle) * p)
			end
		end)
		return atts
	end

	function v.every(seconds: number, p: number, callback)
		local v3 = os.clock() + seconds * 0.5
		v.tick(function()
			if os.clock() >= v3 then
				v3 = os.clock() + seconds + math.random() * p
				callback()
			end
		end)
	end
	return v
end

function class:SetVisible(visible: boolean)
	if self.visible == visible or self.dead then return end
	self.visible = visible
	for _, emitter in ipairs(self.emitters) do
		emitter.Enabled = visible and (self.rates[emitter] or 0) > 0
	end
	for _, beam in ipairs(self.beams) do
		beam.Enabled = visible
	end
	for _, light in ipairs(self.lights) do
		light.Enabled = visible
	end
end
function class:Destroy(flag: boolean?)
	if self.dead then return end
	self.dead = true
	for _, conn in ipairs(self.conns) do
		conn:Disconnect()
	end
	local function kill()
		for _, part in ipairs(self.parts) do
			if part.Parent then part:Destroy() end
		end
		for _, emitter in ipairs(self.emitters) do
			if emitter.Parent then emitter:Destroy() end
		end
		for _, beam in ipairs(self.beams) do
			if beam.Parent then beam:Destroy() end
		end
	end
	for _, beam in ipairs(self.beams) do
		beam.Enabled = false
	end
	if flag then
		for _, emitter in ipairs(self.emitters) do
			emitter.Enabled = false
		end
		for _, light in ipairs(self.lights) do
			light.Enabled = false
		end
		task.delay(1.8, kill)
	else
		kill()
	end
end

local function pool(p, color: Color3, p2: number, p3: number)
	p.add(p.center, "Pool", 3, {
		Texture = tex.Glow, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.001),
		Lifetime = NumberRange.new(1.6), Size = ns({ { 0, p2 * 0.9 }, { 1, p2 } }), Color = cs({
			{ 0, color },
			{ 1, color },
		}),
		LightEmission = 0.15, Brightness = 3, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.3, p3 * 0.7 }, { 0.7, p3 * 0.7 }, { 1, 1 } }),
		ZOffset = -0.1,
		LockedToPart = true,
	})
end

local function shroud(p, list, p2: number, p3: number, lightEmission: number?)
	p2 = math.floor(p2 * 1.6 + 0.5)
	p3 *= 0.45
	lightEmission = (lightEmission or 0.2) * 0.5
	p.add(p.hrp, "Shroud", p2, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(14), Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(8, 8),
		Speed = NumberRange.new(1.4, 2.4), Drag = 0.8, Lifetime = NumberRange.new(0.8, 1.2), Size = ns({
			{ 0, 0.7, 0.2 },
			{ 0.4, 1.6, 0.3 },
			{ 1, 0.8 },
		}),
		Rotation = NumberRange.new(-12, 12), Color = cs({ { 0, list[1] }, { 0.5, list[2] }, { 1, list[3] } }), LightEmission = lightEmission
			or 0.2,
		Brightness = 3.5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.18, p3 }, { 0.65, p3 + (1 - p3) * 0.4 }, { 1, 1 } }),
		ZOffset = -0.2,
		TimeScale = 0.85,
		VelocityInheritance = 0.2,
		LockedToPart = false,
	}))
end

local byTitleId = {}

function byTitleId.OG(p)
	p.add(p.hrp, "GoldDust", 11, {
		Texture = tex.Glow, Orientation = FacingCamera, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Speed = NumberRange.new(0.6, 1.4), Acceleration = Vector3.new(0, 0.8, 0), Lifetime = NumberRange.new(1.4, 2.2),
		Size = ns({ { 0, 0.22, 0.06 }, { 1, 0.06 } }), Color = cs({
			{ 0, rgb(255, 230, 140) },
			{ 1, rgb(230, 150, 30) },
		}),
		LightEmission = 1, Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.2, 0.1 }, { 1, 1 } }),
		LockedToPart = false,
	})
	pool(p, rgb(255, 190, 60), 3.2, 0.7)
	shroud(p, { rgb(255, 236, 160), rgb(230, 160, 40), rgb(60, 30, 0) }, 3, 0.7, 0.2)
end

function byTitleId.SpearMaster(p)
	pool(p, rgb(255, 196, 70), 3, 0.72)
	shroud(p, { rgb(255, 246, 200), rgb(240, 180, 60), rgb(70, 40, 0) }, 3, 0.75, 0.3)

	local list = p.orbit(2, 1.35, 1.6, function(a, b) return math.sin(a * 1.3 + b * 3) * 0.25 + 2.1 end)
	for _, item in ipairs(list) do
		p.add(item, "Gleam", 22, {
			Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.35, 0.45),
			Size = ns({ { 0, 0.75 }, { 1, 0.08 } }), Rotation = NumberRange.new(0), Color = cs({
				{ 0, rgb(255, 240, 180) },
				{ 1, rgb(236, 150, 20) },
			}),
			LightEmission = 0.5, Brightness = 6, LightInfluence = 0,
			Transparency = ns({ { 0, 0 }, { 1, 1 } }),
			LockedToPart = false,
		})
	end
end

function byTitleId.Unstoppable(data)
	shroud(data, { rgb(255, 120, 50), rgb(220, 36, 30), result }, 10, 0.25, 0.15)
	data.add(data.hrp, "Rush", 26, {
		Texture = tex.Glint, Orientation = VelocityParallel, EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(90),
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, SpreadAngle = Vector2.new(4, 4),
		Speed = NumberRange.new(10, 15), Drag = 3, Lifetime = NumberRange.new(0.35, 0.5), Size = ns({
			{ 0, 0.3 },
			{ 0.3, 1.4 },
			{ 1, 0.5 },
		}),
		Color = cs({ { 0, rgb(255, 214, 130) }, { 0.3, rgb(255, 110, 40) }, { 1, rgb(190, 16, 24) } }), LightEmission = 0.6, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.12, 0.05 }, { 1, 1 } }),
		VelocityInheritance = 0.3,
		LockedToPart = false,
	})

	data.add(data.center, "HeatWisp", 14, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(24), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(3, 5), Drag = 1, Lifetime = NumberRange.new(0.3, 0.45), Size = ns({
			{ 0, 0.8 },
			{ 0.4, 1.5 },
			{ 1, 0.6 },
		}),
		SpreadAngle = Vector2.new(25, 25), Color = cs({
			{ 0, rgb(255, 150, 60) },
			{ 0.4, rgb(230, 50, 30) },
			{ 1, result },
		}),
		LightEmission = 0, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.12, 0.2 }, { 0.7, 0.5 }, { 1, 1 } }),
		LockedToPart = false,
	}))
	data.add(data.hrp, "Sparks", 10, {
		Texture = tex.Glow, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30), Speed = NumberRange.new(4, 8), Drag = 1.5, Acceleration = Vector3.new(0, 2, 0),
		Lifetime = NumberRange.new(0.6, 1), Size = ns({ { 0, 0.14 }, { 1, 0.03 } }), Color = cs({
			{ 0, rgb(255, 200, 110) },
			{ 1, rgb(255, 70, 30) },
		}),
		LightEmission = 1, Brightness = 6, LightInfluence = 0,
		Transparency = ns({ { 0, 0 }, { 1, 1 } }),
		Secondary = true,
		LockedToPart = false,
	})

	data.light(rgb(255, 90, 40), 0.9, 6)
end

function byTitleId.Lucky(data)
	local list = data.orbit(3, 1.25, 1.9, function(a, b)
		return math.sin(a * 1.1 + b * 2.1) * 0.6 + 2
	end)
	for _, item in ipairs(list) do
		data.add(item, "Ruby", 14, with(v2, {
			Texture = tex.Shard, FlipbookFramerate = NumberRange.new(0), Orientation = FacingCamera, Speed = NumberRange.new(0.001),
			Lifetime = NumberRange.new(0.6, 0.85), Size = ns({ { 0, 0.3 }, { 0.2, 1, 0.15 }, { 1, 0.15 } }), Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-40, 40),
			Color = cs({ { 0, rgb(236, 40, 70) }, { 0.4, rgb(200, 8, 40) }, { 1, rgb(110, 0, 22) } }), LightEmission = 0, Brightness = 2.6, LightInfluence = 0,
			Transparency = ns({ { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } }),
			LockedToPart = false,
		}))
	end
	local att = data.att(data.torso, "Heart", Vector3.zero)
	data.add(att, "HeartGlow", 2, {
		Texture = tex.Glow, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.4), Size = ns({
			{ 0, 3.6 },
			{ 1, 4 },
		}),
		Color = cs({ { 0, rgb(255, 40, 80) }, { 1, rgb(255, 40, 80) } }), LightEmission = 1, Brightness = 1.4, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, 0.62 }, { 0.6, 0.62 }, { 1, 1 } }),
		ZOffset = -1,
		LockedToPart = true,
	})

	shroud(data, { rgb(255, 70, 100), rgb(190, 10, 44), result }, 7, 0.4, 0.2)
	pool(data, rgb(230, 20, 60), 3.2, 0.68)
	data.add(data.hrp, "GoldGlint", 1.5, {
		Texture = tex.Star, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Box, Speed = NumberRange.new(0.001),
		Lifetime = NumberRange.new(0.5), Size = ns({ { 0, 0 }, { 0.3, 0.55 }, { 1, 0 } }), Color = cs({
			{ 0, rgb(255, 228, 140) },
			{ 1, rgb(255, 200, 80) },
		}),
		LightEmission = 1,
		Brightness = 6,
		LightInfluence = 0,
		ZOffset = 1,
		Secondary = true,
		LockedToPart = true,
	})
end

function byTitleId.Celestial(data)
	local att = data.att(data.head, "Halo", Vector3.new(0, 0.55, 0.55))
	data.add(att, "Halo", 1.6, {
		Texture = tex.Ring, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.5),
		Size = ns({ { 0, 2.2 }, { 1, 2.3 } }),

		Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 228, 150) }, { 1, rgb(255, 210, 110) } }), LightEmission = 1, Brightness = 3,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.3, 0.15 }, { 0.7, 0.15 }, { 1, 1 } }),
		ZOffset = -0.5,
		LockedToPart = true,
	})

	data.add(att, "HaloGlow", 1, {
		Texture = tex.Glow, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(2), Size = ns({
			{ 0, 3 },
			{ 1, 3.2 },
		}),
		Color = cs({ { 0, rgb(255, 214, 120) }, { 1, rgb(255, 214, 120) } }), LightEmission = 1, Brightness = 1, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, 0.75 }, { 0.6, 0.75 }, { 1, 1 } }),
		ZOffset = -0.6,
		LockedToPart = true,
	})

	data.add(data.hrp, "IvoryMotes", 7, {
		Texture = tex.Star, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.4, 1), Lifetime = NumberRange.new(1.6, 2.4), Size = ns({
			{ 0, 0 },
			{ 0.3, 0.5 },
			{ 1, 0 },
		}),
		Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 252, 236) }, { 1, rgb(255, 214, 130) } }), LightEmission = 1, Brightness = 4,
		LightInfluence = 0,
		Transparency = ns({ { 0, 0.2 }, { 1, 0.6 } }),
		LockedToPart = false,
	})
	pool(data, rgb(255, 214, 120), 3.4, 0.62)
	shroud(data, { rgb(255, 250, 230), rgb(255, 214, 120), rgb(150, 100, 30) }, 6, 0.45, 0.4)
end

function byTitleId.Creator(data)
	shroud(data, { rgb(255, 120, 200), rgb(200, 20, 120), rgb(40, 0, 30) }, 6, 0.45, 0.3)
	pool(data, rgb(236, 50, 160), 3.2, 0.7)

	local function y(a, b): number
		return (math.sin(a * 1.25 + b * math.pi) * 0.5 + 0.5) * 1.3 + 1.2
	end
	local attachments = data.orbit(2, 1.3, 2.4, y)
	for i, attachment0 in ipairs(attachments) do
		local attachment1 = data.att(data.floor, "RibbonTop" .. i)
		data.tick(function() attachment1.Position = attachment0.Position + Vector3.new(0, 0.32, 0) end)
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment0
		trail.Attachment1 = attachment1
		trail.Lifetime = 0.55
		trail.Texture = tex.Beam
		trail.TextureMode = Enum.TextureMode.Stretch
		trail.LightEmission = 1
		trail.Brightness = 3
		trail.LightInfluence = 0
		trail.FaceCamera = true
		trail.Color = cs({ { 0, rgb(255, 150, 220) }, { 0.5, rgb(236, 40, 150) }, { 1, rgb(120, 10, 80) } })
		trail.Transparency = ns({ { 0, 0.1 }, { 1, 1 } })
		trail.WidthScale = ns({ { 0, 1 }, { 1, 0.2 } })
		trail.Archivable = false
		trail.Parent = data.floor
		table.insert(data.aura.beams, trail)
		data.add(attachment0, "Spark", 6, {
			Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.3, 0.8), Lifetime = NumberRange.new(0.4, 0.6), Size = ns({
				{ 0, 0.3 },
				{ 1, 0 },
			}),
			Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 210, 240) }, { 1, rgb(240, 60, 160) } }),
			LightEmission = 1,
			Brightness = 4,
			LightInfluence = 0,
			Secondary = true,
			LockedToPart = false,
		})
	end
end

function byTitleId.Limitless(data)
	local atts = {}
	local list = {
		{ 1.5, 0.6, 0 },
		{ 1.2, 2.6, 1.1 },
		{ 1.6, 3.9, 2 },
		{ 1.4, 1.6, 3.2 },
		{ 1.7, 3.1, 4.3 },
		{ 1.3, 0.9, 5.3 },
	}
	for i, _ in ipairs(list) do
		atts[i] = data.att(data.floor, "Star" .. i)
	end
	data.tick(function(x)
		for i, item in ipairs(list) do
			local angle = item[3] + x * 0.35
			atts[i].Position = Vector3.new(
				math.cos(angle) * item[1],
				item[2] + math.sin(x * 0.9 + i) * 0.25,
				math.sin(angle) * item[1]
			)
		end
	end)
	for i, att in ipairs(atts) do
		data.add(att, "StarPoint", 2.2, {
			Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.9), Size = ns({
				{ 0, 0.8 },
				{ 0.5, 1.05 },
				{ 1, 0.8 },
			}),
			Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(220, 236, 255) }, { 1, rgb(150, 170, 255) } }), LightEmission = 0.7, Brightness = 6,
			LightInfluence = 0,
			Transparency = ns({ { 0, 1 }, { 0.25, 0 }, { 0.75, 0 }, { 1, 1 } }),
			LockedToPart = true,
		})
		local att2 = atts[i % #atts + 1]
		data.beam(att, att2, {
			Texture = "", Width0 = 0.07, Width1 = 0.07, LightEmission = 1, Brightness = 6,

			Color = cs({ { 0, rgb(170, 200, 255) }, { 1, rgb(130, 110, 255) } }), Transparency = ns({
				{ 0, 0.2 },
				{ 0.5, 0 },
				{ 1, 0.2 },
			}),
		})
	end
	pool(data, rgb(110, 110, 255), 3.6, 0.55)
	shroud(data, { rgb(170, 190, 255), rgb(90, 80, 220), rgb(10, 10, 40) }, 6, 0.5, 0.3)
	data.add(data.center, "Shimmer", 3, {
		Texture = tex.Glow, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.2),
		Size = ns({ { 0, 2 }, { 1, 3.4 } }), Color = cs({ { 0, rgb(210, 220, 255) }, { 1, rgb(120, 120, 255) } }), LightEmission = 1, Brightness = 2,
		LightInfluence = 0,
		Transparency = ns({ { 0, 0.5 }, { 1, 1 } }),
		Secondary = true,
		LockedToPart = true,
	})
end

function byTitleId.TheChosen(data)
	local att = data.att(data.torso, "Chest", Vector3.new(0, 0.2, -data.torso.Size.Z / 2 - 0.05))
	data.add(att, "Core", 2, {
		Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.1), Size = ns({
			{ 0, 0.6 },
			{ 0.5, 1.3 },
			{ 1, 0.6 },
		}),
		Rotation = NumberRange.new(0, 45), Color = cs({ { 0, rgb(255, 255, 255) }, { 1, rgb(220, 228, 255) } }), LightEmission = 1, Brightness = 5,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, 0 }, { 0.6, 0 }, { 1, 1 } }),
		ZOffset = 0.5,
		LockedToPart = true,
	})

	data.add(att, "Halo", 1.4, {
		Texture = tex.Glow, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.4), Size = ns({
			{ 0, 2 },
			{ 0.5, 2.8 },
			{ 1, 2 },
		}),
		Color = cs({ { 0, rgb(226, 232, 255) }, { 1, rgb(226, 232, 255) } }), LightEmission = 1, Brightness = 1.4, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.5, 0.55 }, { 1, 1 } }),
		ZOffset = 0.3,
		LockedToPart = true,
	})

	data.add(data.hrp, "PaleWisps", 14, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(12), Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(1, 1.8), Lifetime = NumberRange.new(1, 1.5),
		Size = ns({ { 0, 0.6 }, { 0.4, 1.4 }, { 1, 0.8 } }), Color = cs({
			{ 0, rgb(236, 240, 255) },
			{ 1, rgb(120, 130, 170) },
		}),
		LightEmission = 0.3, Brightness = 3, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.25, 0.35 }, { 1, 1 } }),
		TimeScale = 0.8,
		LockedToPart = false,
	}))
	data.add(data.center, "Veil", 1.5, with(v, {
		Texture = tex.SmokeDark, FlipbookFramerate = NumberRange.new(8), Orientation = FacingCamera, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.6, 1),
		Lifetime = NumberRange.new(2, 2.5), Size = ns({ { 0, 2 }, { 1, 3.4 } }), Color = cs({
			{ 0, rgb(30, 32, 48) },
			{ 1, rgb(8, 8, 14) },
		}),
		LightEmission = 0, Brightness = 1, LightInfluence = 0.3,
		Transparency = ns({ { 0, 1 }, { 0.3, 0.78 }, { 1, 1 } }),
		ZOffset = -1,
		Secondary = true,
		LockedToPart = false,
	}))
end

function byTitleId.Developer(data)
	data.add(data.hrp, "Pixels", 14, {
		Texture = tex.Pixel, Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.8, 1.8), Lifetime = NumberRange.new(0.8, 1.3),
		Size = ns({ { 0, 0.3, 0.08 }, { 0.5, 0.3, 0.08 }, { 1, 0 } }), Color = cs({
			{ 0, rgb(170, 255, 220) },
			{ 0.5, rgb(40, 220, 150) },
			{ 1, rgb(20, 120, 110) },
		}),
		LightEmission = 0.4, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 0.1 }, { 0.5, 0.1 }, { 0.51, 0.5 }, { 0.75, 0.5 }, { 0.76, 0.2 }, { 1, 1 } }),
		LockedToPart = false,
	})
	local att = data.att(data.floor, "Scan")
	local burst = data.burst(att, "ScanRing", {
		Texture = tex.Ring, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.25),
		Size = ns({ { 0, 2.6 }, { 1, 2.6 } }), Color = cs({ { 0, rgb(60, 240, 170) }, { 1, rgb(60, 240, 170) } }), LightEmission = 0.5, Brightness = 5,
		LightInfluence = 0,
		Transparency = ns({ { 0, 0.2 }, { 1, 1 } }),
		LockedToPart = true,
	})
	data.tick(function(x)
		local v = x % 2.6 / 1.1
		if v <= 1 then
			att.Position = Vector3.new(0, 0.1 + v * 5.2, 0)
			burst:Emit(1)
		end
	end)
	pool(data, rgb(30, 200, 140), 3.2, 0.62)
	shroud(data, { rgb(140, 255, 210), rgb(30, 180, 130), rgb(0, 30, 24) }, 5, 0.5, 0.3)
end

function byTitleId.Blessed(data)
	local att = data.att(data.torso, "Chest", Vector3.new(0, 0.15, -data.torso.Size.Z / 2 - 0.05))
	data.add(att, "Radiance", 3, {
		Texture = tex.Glow, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.9), Size = ns({
			{ 0, 1.6 },
			{ 0.5, 2.2 },
			{ 1, 1.6 },
		}),
		Color = cs({ { 0, rgb(255, 250, 230) }, { 1, rgb(255, 230, 160) } }), LightEmission = 1, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, 0.05 }, { 0.6, 0.05 }, { 1, 1 } }),
		ZOffset = 0.5,
		LockedToPart = true,
	})

	data.add(att, "Flare", 2, {
		Texture = tex.Glint, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1), Size = ns({
			{ 0, 2.4 },
			{ 1, 2.8 },
		}),
		Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 236, 170) }, { 1, rgb(255, 214, 120) } }), LightEmission = 1, Brightness = 3,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, 0.2 }, { 0.6, 0.2 }, { 1, 1 } }),
		ZOffset = 0.6,
		LockedToPart = true,
	})

	local att2 = data.att(data.torso, "Halo", Vector3.new(0, 0.6, data.torso.Size.Z / 2 + 0.35))
	data.add(att2, "HaloRing", 1.4, {
		Texture = tex.Ring, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.8),
		Size = ns({ { 0, 3.6 }, { 1, 3.8 } }),

		Rotation = NumberRange.new(0), RotSpeed = NumberRange.new(0), Color = cs({
			{ 0, rgb(255, 226, 140) },
			{ 1, rgb(255, 206, 90) },
		}),
		LightEmission = 1, Brightness = 2.6, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.3, 0.2 }, { 0.7, 0.2 }, { 1, 1 } }),
		ZOffset = -1.2,
		LockedToPart = true,
	})

	data.add(data.hrp, "Motes", 6, {
		Texture = tex.Glow, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.5, 1.1), Lifetime = NumberRange.new(1.5, 2.2), Size = ns({
			{ 0, 0.16 },
			{ 1, 0.05 },
		}),
		Color = cs({ { 0, rgb(255, 248, 220) }, { 1, rgb(255, 200, 90) } }), LightEmission = 1, Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 0.3 }, { 1, 1 } }),
		Secondary = true,
		LockedToPart = false,
	})

	data.light(rgb(255, 226, 150), 1.1, 7, att)
	shroud(data, { rgb(255, 250, 230), rgb(255, 210, 110), rgb(120, 80, 20) }, 6, 0.45, 0.4)
	pool(data, rgb(255, 214, 120), 3.2, 0.6)
end

function byTitleId.Perfectionist(data)
	pool(data, rgb(200, 214, 240), 3, 0.7)
	shroud(data, { rgb(255, 255, 255), rgb(200, 214, 240), rgb(60, 70, 90) }, 5, 0.5, 0.4)
	data.add(data.hrp, "Sparkle", 12, {
		Texture = tex.Star, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.45, 0.7), Size = ns({
			{ 0, 0 },
			{ 0.35, 0.8 },
			{ 1, 0 },
		}),
		Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 255, 255) }, { 1, rgb(214, 226, 255) } }),
		LightEmission = 1,
		Brightness = 6,
		LightInfluence = 0,
		ZOffset = 0.6,
		LockedToPart = true,
	})

	local list = data.orbit(4, 1.2, 0.5, function(p, p2)
		return 1.2 + p2 * 0.8 + math.sin(p * 1.4 + p2) * 0.15
	end)
	for _, item in ipairs(list) do
		data.add(item, "Crystal", 1.6, with(v2, {
			Texture = tex.Shard, FlipbookFramerate = NumberRange.new(0), Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.2),
			Size = ns({ { 0, 0 }, { 0.2, 0.45 }, { 0.8, 0.45 }, { 1, 0 } }), Rotation = NumberRange.new(-20, 20), Color = cs({
				{ 0, rgb(240, 246, 255) },
				{ 1, rgb(200, 214, 240) },
			}),
			LightEmission = 0.4,
			Brightness = 4,
			LightInfluence = 0,
			LockedToPart = true,
		}))
	end

	data.add(data.center, "Rise", 4, {
		Texture = tex.Glow, Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Disc,
		Speed = NumberRange.new(1.5, 2.5),
		Lifetime = NumberRange.new(1, 1.4), Size = ns({ { 0, 0.5, 0.2 }, { 1, 0.1 } }), Squash = ns({
			{ 0, -1.5 },
			{ 1, -1.5 },
		}),
		Color = cs({ { 0, rgb(255, 255, 255) }, { 1, rgb(220, 230, 255) } }), LightEmission = 1, Brightness = 2, LightInfluence = 0,
		Transparency = ns({ { 0, 0.5 }, { 1, 1 } }),
		Secondary = true,
		LockedToPart = false,
	})
end

function byTitleId.Godlike(data)
	local result = data.add(data.center, "Nebula2", 3, with(v, {
		Texture = tex.Nebula, FlipbookFramerate = NumberRange.new(12), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.001),
		Lifetime = NumberRange.new(1.3, 1.6), Size = ns({ { 0, 2.6 }, { 1, 3.1 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-70, -50),
		Color = rainbow(7, 0.9, 1, 0.5), LightEmission = 0, Brightness = 1.8, LightInfluence = 0, Transparency = ns({
			{ 0, 1 },
			{ 0.3, 0.1 },
			{ 0.7, 0.25 },
			{ 1, 1 },
		}),
		ZOffset = 0.05,
		LockedToPart = true,
	}))
	local att = data.att(data.floor, "PrismRing", Vector3.new(0, 0.15, 0))
	local result2 = data.add(att, "PrismRing", 2.5, {
		Texture = tex.Ring, Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.2),
		Size = ns({ { 0, 3.2 }, { 1, 3.6 } }), Color = rainbow(7, 0.7, 1, 0.2), LightEmission = 0.6, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.3, 0.05 }, { 0.7, 0.05 }, { 1, 1 } }),
		LockedToPart = true,
	})
	local result3 = data.add(data.center, "Nebula", 4, with(v, {
		Texture = tex.Nebula, FlipbookFramerate = NumberRange.new(14), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.001),
		Lifetime = NumberRange.new(1.2, 1.5), Size = ns({ { 0, 3.6 }, { 1, 4.2 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(40, 60),
		Color = rainbow(7, 0.9, 1), LightEmission = 0, Brightness = 1.8, LightInfluence = 0, Transparency = ns({
			{ 0, 1 },
			{ 0.3, 0.05 },
			{ 0.7, 0.2 },
			{ 1, 1 },
		}),
		LockedToPart = true,
	}))
	local result4 = data.add(data.hrp, "PrismWisps", 12, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(16), Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(1.5, 2.6), Lifetime = NumberRange.new(0.8, 1.2),
		Size = ns({ { 0, 0.7 }, { 0.4, 1.6 }, { 1, 0.7 } }), Color = rainbow(6, 0.8, 1, 0.3), LightEmission = 0.2, Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.2, 0.15 }, { 1, 1 } }),
		LockedToPart = false,
	}))
	data.add(data.hrp, "Stardust", 6, {
		Texture = tex.Star, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Box, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.6),
		Size = ns({ { 0, 0 }, { 0.4, 0.35 }, { 1, 0 } }), Color = rainbow(5, 0.35, 1),
		LightEmission = 1,
		Brightness = 5,
		LightInfluence = 0,
		Secondary = true,
		LockedToPart = true,
	})

	local sum = 0
	data.tick(function(p, p2)
		sum += p2
		if sum < 0.25 then return end
		sum = 0
		result3.Color = rainbow(7, 0.85, 1, p * 0.08)
		result.Color = rainbow(7, 0.85, 1, 0.5 + p * 0.08)
		result2.Color = rainbow(7, 0.7, 1, 0.2 + p * 0.08)
		result4.Color = rainbow(6, 0.8, 1, 0.3 + p * 0.08)
	end)
end

function byTitleId.Champion(data)
	local list = data.orbit(8, 1.45, 0.9, function(a, b)
		return math.sin(a * 2 + b * math.rad(45) * 2) * 0.18 + 2.3
	end)
	for i, item in ipairs(list) do
		local item2 = list[i % 8 + 1]
		data.beam(item, item2, {
			Texture = "", Width0 = 0.2, Width1 = 0.2, LightEmission = 0.7, Brightness = 5,

			Color = cs({
				{ 0, Color3.fromHSV((0.1 + i / 8 * 0.9) % 1, 0.55, 1) },
				{ 1, Color3.fromHSV((0.1 + (i + 1) / 8 * 0.9) % 1, 0.55, 1) },
			}),
			Transparency = ns({ { 0, 0 }, { 1, 0 } }),
		})
	end
	data.add(data.hrp, "GoldRise", 10, {
		Texture = tex.Beam, Orientation = VelocityParallel, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(5, 5), Speed = NumberRange.new(6, 9), Drag = 2, Lifetime = NumberRange.new(0.4, 0.6),
		Size = ns({ { 0, 0.14 }, { 1, 0.04 } }), Squash = ns({ { 0, -2 }, { 1, -1 } }), Color = cs({
			{ 0, rgb(255, 246, 200) },
			{ 1, rgb(255, 180, 60) },
		}),
		LightEmission = 1, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.15, 0 }, { 1, 1 } }),
		LockedToPart = false,
	})
	pool(data, rgb(255, 200, 90), 3.2, 0.62)
	shroud(data, { rgb(255, 240, 180), rgb(255, 180, 60), rgb(60, 30, 0) }, 6, 0.45, 0.3)
end

function byTitleId.Owner(data)
	local result2 = rgb(255, 72, 94)
	local result3 = rgb(196, 18, 46)
	local result4 = rgb(92, 6, 24)
	local floor, center = data.floor, data.center
	data.add(floor, "SmokeBase", 8, with(v, {
		Texture = tex.SmokeDark, FlipbookFramerate = NumberRange.new(10), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.1, 1.6),
		Size = ns({ { 0, 3 }, { 1, 4.6 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-15, 15),
		Color = cs({ { 0, rgb(30, 2, 8) }, { 1, rgb(8, 0, 2) } }), LightEmission = 0, Brightness = 1, LightInfluence = 0.3,
		Transparency = ns({ { 0, 1 }, { 0.2, 0.18 }, { 0.7, 0.4 }, { 1, 1 } }),
		ZOffset = -0.3,
		TimeScale = 0.85,
		LockedToPart = false,
	}))
	data.add(floor, "GroundFire", 12, with(v, {
		Texture = tex.FireGround, FlipbookFramerate = NumberRange.new(18), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.6, 0.95),
		Size = ns({ { 0, 2.6, 0.4 }, { 0.5, 3.6, 0.5 }, { 1, 4.2, 0.5 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-45, 45),
		Color = cs({ { 0, rgb(226, 34, 62) }, { 0.3, rgb(176, 10, 38) }, { 0.7, rgb(86, 4, 22) }, { 1, result } }), LightEmission = 0.15, Brightness = 5,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.12, 0.15 }, { 0.6, 0.4 }, { 1, 1 } }),
		ZOffset = 0.1,
		LockedToPart = true,
	}))
	data.add(center, "GroundCore", 6, with(v, {
		Texture = tex.FireGround, FlipbookFramerate = NumberRange.new(22), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.001),
		Lifetime = NumberRange.new(0.45, 0.7), Size = ns({ { 0, 1.6 }, { 0.5, 2.5 }, { 1, 2.9 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		Color = cs({ { 0, rgb(255, 128, 146) }, { 0.3, rgb(226, 40, 66) }, { 1, rgb(150, 10, 36) } }), LightEmission = 0.45, Brightness = 3.2,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.15, 0.1 }, { 0.5, 0.35 }, { 1, 1 } }),
		ZOffset = 0.3,
		LockedToPart = true,
	}))
	data.add(center, "Tongues", 50, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(22), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapePartial = 0.55, SpreadAngle = Vector2.new(8, 8),
		Speed = NumberRange.new(4, 7), Acceleration = Vector3.new(0, 3, 0), Drag = 1, VelocityInheritance = 0.25,
		Lifetime = NumberRange.new(0.45, 0.75), Size = ns({ { 0, 1.2, 0.3 }, { 0.3, 2.6, 0.6 }, { 1, 1.7, 0.5 } }), Rotation = NumberRange.new(-8, 8),
		Color = cs({
			{ 0, rgb(236, 64, 86) },
			{ 0.15, rgb(210, 22, 50) },
			{ 0.45, rgb(160, 8, 34) },
			{ 0.8, rgb(72, 3, 18) },
			{ 1, result },
		}),
		LightEmission = 0, Brightness = 5, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.08, 0.05 }, { 0.6, 0.25 }, { 1, 1 } }),
		ZOffset = 0.2,
		LockedToPart = false,
	}))
	data.add(center, "TonguesDark", 16, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(18), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapePartial = 0.55, SpreadAngle = Vector2.new(10, 10),
		Speed = NumberRange.new(3.5, 6), Acceleration = Vector3.new(0, 2.5, 0), Drag = 1, VelocityInheritance = 0.25,
		Lifetime = NumberRange.new(0.55, 0.85), Size = ns({ { 0, 1.4, 0.3 }, { 0.3, 2.9, 0.6 }, { 1, 2, 0.5 } }), Rotation = NumberRange.new(-10, 10),
		Color = cs({ { 0, result4 }, { 1, result } }), LightEmission = 0, Brightness = 0.6, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.12, 0.25 }, { 0.65, 0.45 }, { 1, 1 } }),
		ZOffset = 0.15,
		Secondary = true,
		LockedToPart = false,
	}))

	data.add(center, "Embers", 9, {
		Texture = tex.Glow, Orientation = FacingCamera, EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Disc, SpreadAngle = Vector2.new(18, 18),
		Speed = NumberRange.new(3, 6), Acceleration = Vector3.new(0, 2.2, 0), Drag = 0.5, Lifetime = NumberRange.new(1.2, 1.8),
		Size = ns({ { 0, 0.18, 0.06 }, { 1, 0.06 } }), Color = cs({ { 0, result2 }, { 1, result3 } }), LightEmission = 1, Brightness = 6, LightInfluence = 0,
		Transparency = ns({ { 0, 0.2 }, { 0.8, 0.4 }, { 1, 1 } }),
		ZOffset = 0.4,
		Secondary = true,
		LockedToPart = false,
	})

	for _, childName in ipairs({ "LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm" }) do
		local part = data.character:FindFirstChild(childName)
		if part and part:IsA("BasePart") then
			local att = data.att(part, "Shoulder", Vector3.new(0, part.Size.Y / 2, 0))
			data.add(att, "Shoulder", 5, with(v, {
				Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(24), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(1, 2), Lifetime = NumberRange.new(0.3, 0.45), Size = ns({
					{ 0, 0.35 },
					{ 0.4, 0.65 },
					{ 1, 0.4 },
				}),
				Rotation = NumberRange.new(-10, 10),
				Color = cs({ { 0, result2 }, { 0.3, result3 }, { 0.75, result4 }, { 1, result } }), LightEmission = 0, Brightness = 4, LightInfluence = 0,
				Transparency = ns({ { 0, 1 }, { 0.15, 0.2 }, { 0.7, 0.4 }, { 1, 1 } }),
				Secondary = true,
				LockedToPart = false,
			}))
		end
	end

	local head = data.head
	local att = data.att(head, "Face", Vector3.new(head.Size.X * 0.2, head.Size.Y * 0.12, -head.Size.Z / 2 - 0.06))
	data.add(att, "FaceGlint", 2.5, {
		Texture = tex.Glint, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.2), Size = ns({
			{ 0, 1.1 },
			{ 1, 1.25 },
		}),
		Rotation = NumberRange.new(0), Color = cs({ { 0, rgb(255, 96, 116) }, { 1, rgb(255, 60, 84) } }), LightEmission = 1, Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.3, 0.2 }, { 0.7, 0.2 }, { 1, 1 } }),
		ZOffset = 0.6,
		LockedToPart = true,
	})

	data.add(data.hrp, "TorsoWisps", 13, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(16), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, SpreadAngle = Vector2.new(10, 10),
		Speed = NumberRange.new(1.6, 2.8), Acceleration = Vector3.new(0, 1.2, 0), Drag = 0.8, VelocityInheritance = 0.2,
		Lifetime = NumberRange.new(0.9, 1.4), Size = ns({ { 0, 0.8, 0.2 }, { 0.35, 1.8, 0.4 }, { 1, 1, 0.3 } }), Rotation = NumberRange.new(-12, 12),
		Color = cs({ { 0, rgb(244, 44, 72) }, { 0.45, rgb(176, 12, 40) }, { 1, rgb(20, 1, 6) } }), LightEmission = 0, Brightness = 3.6, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.15, 0.08 }, { 0.6, 0.3 }, { 1, 1 } }),
		ZOffset = -0.2,
		TimeScale = 0.8,
		LockedToPart = false,
	}))

	data.add(center, "Streaks", 7, {
		Texture = tex.Glint, Orientation = VelocityParallel, EmissionDirection = Enum.NormalId.Top, Shape = Enum.ParticleEmitterShape.Disc, SpreadAngle = Vector2.new(6, 6),
		Speed = NumberRange.new(9, 14), Drag = 2.5, Lifetime = NumberRange.new(0.35, 0.55), Rotation = NumberRange.new(90), Size = ns({
			{ 0, 0.2 },
			{ 0.3, 1.1 },
			{ 1, 0.4 },
		}),
		Color = cs({ { 0, rgb(255, 104, 124) }, { 0.5, rgb(214, 24, 54) }, { 1, rgb(110, 6, 28) } }), LightEmission = 1, Brightness = 3, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.15, 0.1 }, { 0.7, 0.4 }, { 1, 1 } }),
		ZOffset = 0.35,
		Secondary = true,
		LockedToPart = false,
	})

	data.add(center, "SmokeRise", 3, with(v, {
		Texture = tex.SmokeDark, FlipbookFramerate = NumberRange.new(8), Orientation = FacingCamera, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(1, 1.8), Drag = 0.5, Lifetime = NumberRange.new(1.8, 2.6), Size = ns({
			{ 0, 1.8 },
			{ 1, 3.4 },
		}),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-12, 12), Color = cs({
			{ 0, rgb(60, 4, 16) },
			{ 1, rgb(10, 0, 3) },
		}),
		LightEmission = 0, Brightness = 1, LightInfluence = 0.3,
		Transparency = ns({ { 0, 1 }, { 0.25, 0.65 }, { 0.7, 0.78 }, { 1, 1 } }),
		ZOffset = -0.6,
		TimeScale = 0.7,
		Secondary = true,
		LockedToPart = false,
	}))

	local list = data.orbit(2, 1.2, 2.2, function(a, b)
		return (math.sin(a * 0.9 + b * 2) * 0.5 + 0.5) * 1.3 + 0.4
	end)
	for _, item in ipairs(list) do
		data.add(item, "OrbitWisps", 11, with(v, {
			Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(18), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
			Speed = NumberRange.new(1.8, 2.6), Acceleration = Vector3.yAxis, Drag = 1, Lifetime = NumberRange.new(0.6, 0.9),
			Size = ns({ { 0, 0.7, 0.2 }, { 0.3, 1.5, 0.3 }, { 1, 0.7 } }), Rotation = NumberRange.new(-15, 15),
			Color = cs({ { 0, rgb(226, 40, 66) }, { 0.45, rgb(160, 10, 36) }, { 1, rgb(40, 2, 10) } }), LightEmission = 0, Brightness = 3.6, LightInfluence = 0,
			Transparency = ns({ { 0, 1 }, { 0.12, 0.12 }, { 0.7, 0.4 }, { 1, 1 } }),
			ZOffset = 0.25,
			Secondary = true,
			LockedToPart = false,
		}))
	end

	local burst = data.burst(center, "Pulse", with(v, {
		Texture = tex.FireGround, FlipbookFramerate = NumberRange.new(24), Orientation = VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.55), Size = ns({
			{ 0, 1.5, 0 },
			{ 0.35, 4.6, 0 },
			{ 1, 5.4, 0 },
		}),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
		Color = cs({ { 0, rgb(255, 110, 130) }, { 0.3, rgb(220, 26, 56) }, { 1, rgb(80, 4, 20) } }), LightEmission = 0.6, Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 0.15 }, { 0.4, 0.45 }, { 1, 1 } }),
		ZOffset = 0.05,
		LockedToPart = true,
	}))
	local light = data.light(rgb(255, 40, 70), 1.4, 7)
	data.every(2.1, 0.8, function()
		burst:Emit(1)
		light.Brightness = 2.6
		task.delay(0.12, function() light.Brightness = 1.4 end)
	end)
end

local v3 = {
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookMode = Enum.ParticleFlipbookMode.Random,
	FlipbookStartRandom = true,
	FlipbookFramerate = NumberRange.new(0),
}

local list = {
	{ "UpperTorso", 6 }, { "LowerTorso", 4 }, { "Torso", 9 },
	{ "LeftUpperArm", 2.5 }, { "RightUpperArm", 2.5 }, { "LeftLowerArm", 2 }, { "RightLowerArm", 2 },
	{ "LeftUpperLeg", 2.5 }, { "RightUpperLeg", 2.5 }, { "LeftLowerLeg", 2 }, { "RightLowerLeg", 2 },
	{ "Left Arm", 4 }, { "Right Arm", 4 }, { "Left Leg", 4 }, { "Right Leg", 4 },
}
local function floral(data, data2)
	local hrp, character = data.hrp, data.character
	pool(data, data2.pool, 2.8, data2.poolT)

	data.add(hrp, "AuraGlow", 2, {
		Texture = tex.Glow, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(1.4), Size = ns({
			{ 0, 5.2 },
			{ 1, 5.6 },
		}),
		Color = cs({ { 0, data2.glow }, { 1, data2.glow } }), LightEmission = 1, Brightness = 1, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.4, data2.glowT }, { 0.6, data2.glowT }, { 1, 1 } }),
		ZOffset = -2,
		LockedToPart = true,
	})

	data.add(hrp, "AuraWisps", 34, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(16), Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(10, 10),
		Speed = NumberRange.new(1.4, 2.4), Drag = 0.8, Acceleration = Vector3.new(0, 0.8, 0), Lifetime = NumberRange.new(0.9, 1.4),
		Size = ns({ { 0, 1, 0.25 }, { 0.35, 2.2, 0.45 }, { 1, 1.2, 0.3 } }), Rotation = NumberRange.new(-14, 14),
		Color = cs({ { 0, data2.aura[1] }, { 0.45, data2.aura[2] }, { 1, data2.aura[3] } }), LightEmission = data2.auraLE, Brightness = data2.auraB,
		LightInfluence = 0,
		Transparency = ns({
			{ 0, 1 },
			{ 0.15, data2.auraT },
			{ 0.65, data2.auraT + (1 - data2.auraT) * 0.45 },
			{ 1, 1 },
		}),
		ZOffset = -0.3,
		TimeScale = 0.85,
		VelocityInheritance = 0.2,
		LockedToPart = false,
	}))
	data.add(data.center, "AuraBase", 16, with(v, {
		Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(18), Orientation = FacingCameraWorldUp, EmissionDirection = Enum.NormalId.Top,
		Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapePartial = 0.55, SpreadAngle = Vector2.new(8, 8),
		Speed = NumberRange.new(2.5, 4), Acceleration = Vector3.new(0, 1.5, 0), Drag = 1, Lifetime = NumberRange.new(0.5, 0.8),
		Size = ns({ { 0, 0.9, 0.2 }, { 0.3, 1.9, 0.4 }, { 1, 1.2, 0.3 } }), Rotation = NumberRange.new(-10, 10),
		Color = cs({ { 0, data2.aura[1] }, { 0.4, data2.aura[2] }, { 1, data2.aura[3] } }), LightEmission = data2.auraLE, Brightness = data2.auraB,
		LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.1, data2.auraT }, { 0.6, data2.auraT + (1 - data2.auraT) * 0.4 }, { 1, 1 } }),
		ZOffset = 0.1,
		VelocityInheritance = 0.25,
		LockedToPart = false,
	}))
	data.add(hrp, "AuraSmoke", 7, with(v, {
		Texture = tex.SmokeDark, FlipbookFramerate = NumberRange.new(8), Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.8, 1.4), Drag = 0.5,
		Lifetime = NumberRange.new(1.6, 2.2), Size = ns({ { 0, 1.6 }, { 1, 3.2 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14),
		Color = cs({ { 0, data2.smoke[1] }, { 1, data2.smoke[2] } }), LightEmission = 0, Brightness = 1, LightInfluence = 0.3,
		Transparency = ns({
			{ 0, 1 },
			{ 0.25, data2.smokeT },
			{ 0.7, data2.smokeT + (1 - data2.smokeT) * 0.4 },
			{ 1, 1 },
		}),
		ZOffset = -0.8,
		TimeScale = 0.75,
		LockedToPart = false,
	}))
	local count = 0
	for _, item in ipairs(list) do
		local part = character:FindFirstChild(item[1])
		if part and part:IsA("BasePart") then
			count += 1
			local v4 = if count % 2 == 0 then data2.roseA else data2.roseB
			local v5 = if count % 3 == 0 then data2.roseC else data2.roseA
			data.add(part, "Roses", item[2], with(v3, {
				Texture = tex.Flowers, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Speed = NumberRange.new(1.4, 2.4), Drag = 1.3, Acceleration = Vector3.new(0, 0.6, 0),
				Lifetime = NumberRange.new(1.2, 1.8), Size = ns({
					{ 0, 0.08 },
					{ 0.2, 0.3, 0.06 },
					{ 0.7, 0.27, 0.05 },
					{ 1, 0.05 },
				}),
				Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-110, 110), Color = cs({
					{ 0, v4 },
					{ 1, v5 },
				}),
				LightEmission = 0,
				Brightness = data2.bright, LightInfluence = 0, Transparency = ns({
					{ 0, 1 },
					{ 0.08, 0.4 },
					{ 0.16, 0 },
					{ 0.78, 0.02 },
					{ 1, 1 },
				}),
				ZOffset = -0.4,
				VelocityInheritance = 0.15,
				LockedToPart = false,
			}))
		end
	end
	local list2 = data.orbit(3, 1.35, 2.1, function(p, p2)
		return 0.3 + (p * 0.32 + p2 / 3) % 1 * 4.6
	end)
	for i, item in ipairs(list2) do
		data.add(item, "RoseCurrent", 7, with(v3, {
			Texture = tex.Flowers, Orientation = FacingCamera, Speed = NumberRange.new(0.4, 0.9), SpreadAngle = Vector2.new(60, 60), Drag = 0.6,
			Lifetime = NumberRange.new(0.9, 1.3), Size = ns({ { 0, 0.26 }, { 0.6, 0.22 }, { 1, 0.04 } }), Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-160, 160),
			Color = cs({ { 0, if i == 2 then data2.roseC else data2.roseA }, { 1, data2.roseB } }), LightEmission = 0, Brightness = data2.bright,
			LightInfluence = 0,
			Transparency = ns({ { 0, 0.05 }, { 0.7, 0.15 }, { 1, 1 } }),
			LockedToPart = false,
		}))
		data.add(item, "CurrentWisp", 6, with(v, {
			Texture = tex.FlameWisp, FlipbookFramerate = NumberRange.new(18), Orientation = FacingCameraWorldUp, Speed = NumberRange.new(0.6, 1.2),
			Lifetime = NumberRange.new(0.5, 0.75),
			Size = ns({ { 0, 0.5 }, { 0.4, 1 }, { 1, 0.4 } }), Color = cs({
				{ 0, data2.aura[1] },
				{ 1, data2.aura[3] },
			}),
			LightEmission = data2.auraLE, Brightness = data2.auraB, LightInfluence = 0,
			Transparency = ns({ { 0, 1 }, { 0.15, 0.35 }, { 1, 1 } }),
			Secondary = true,
			LockedToPart = false,
		}))
	end
	data.add(hrp, "Petals", 8, with(v3, {
		Texture = tex.Petals, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Speed = NumberRange.new(0.9, 1.8), Drag = 0.7, Acceleration = Vector3.new(0, -0.3, 0),
		Lifetime = NumberRange.new(1.3, 2), Size = ns({ { 0, 0.14 }, { 0.2, 0.2 }, { 1, 0.14 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-180, 180),
		Color = cs({ { 0, data2.roseB }, { 1, data2.roseA } }), LightEmission = 0, Brightness = data2.bright, LightInfluence = 0,
		Transparency = ns({ { 0, 1 }, { 0.1, 0 }, { 0.75, 0.1 }, { 1, 1 } }),
		Secondary = true,
		LockedToPart = false,
	}))
	data.add(hrp, "Glints", 2, {
		Texture = tex.Star, Orientation = FacingCamera, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.5, 0.7), Size = ns({
			{ 0, 0 },
			{ 0.4, 0.28 },
			{ 1, 0 },
		}),
		Rotation = NumberRange.new(0),
		Color = cs({ { 0, data2.spark }, { 1, data2.spark } }),
		LightEmission = 1,
		Brightness = 3,
		LightInfluence = 0,
		ZOffset = 0.5,
		Secondary = true,
		LockedToPart = true,
	})

	if data2.light then data.light(data2.light, 0.7, 6) end
end
function byTitleId.RoseEmpress(data)
	floral(data, {
		roseA = rgb(214, 18, 56), roseB = rgb(255, 104, 160), roseC = rgb(224, 36, 160),
		aura = { rgb(255, 110, 170), rgb(214, 24, 96), rgb(70, 0, 34) }, auraLE = 0.3, auraB = 3.6, auraT = 0.16, glow = rgb(255, 70, 150), glowT = 0.8,
		smoke = { rgb(110, 12, 50), rgb(30, 0, 14) }, smokeT = 0.62,
		spark = rgb(255, 190, 225), pool = rgb(236, 40, 120), poolT = 0.7, bright = 1.75, light = rgb(255, 70, 140),
	})
end
function byTitleId.BlackDahlia(data)
	floral(data, {
		roseA = rgb(62, 52, 76), roseB = rgb(44, 38, 56), roseC = rgb(112, 58, 160),
		aura = { rgb(110, 56, 160), rgb(34, 20, 50), rgb(4, 3, 8) }, auraLE = 0.05, auraB = 2.4, auraT = 0.08, glow = rgb(120, 40, 200), glowT = 0.78,
		smoke = { rgb(18, 12, 26), rgb(4, 3, 6) }, smokeT = 0.42,
		spark = rgb(190, 150, 255), pool = rgb(60, 24, 96),
		poolT = 0.68,
		bright = 1.7,
		light = nil,
	})
end

local function pulseRing(
	data,
	att,
	color: Color3,
	p: number,
	p2: number,
	p3: number,
	flag: boolean?,
	lightEmission: number?
)
	if data.lowQ then return end
	local burst = data.burst(att, "AccentPulse", {
		Texture = tex.Ring, Orientation = VelocityPerpendicular, EmissionDirection =
			if flag then Enum.NormalId.Top else Enum.NormalId.Front,
		Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.7),
		Size = ns({ { 0, p }, { 1, p2 } }), Color = cs({ { 0, color }, { 1, color } }), LightEmission = lightEmission
			or 0.6,
		Brightness = 4, LightInfluence = 0,
		Transparency = ns({ { 0, 0.25 }, { 1, 1 } }),
		LockedToPart = true,
	})
	data.every(p3, p3 * 0.3, function() burst:Emit(1) end)
end
local function orbitGlint(
	data,
	p: number,
	p2: number,
	p3: number,
	fn,
	color: Color3,
	color2: Color3,
	p4: number,
	value: number?,
	texture: string?
)
	if data.lowQ then return end
	for _, v in ipairs(data.orbit(p, p2, p3, fn)) do
		data.add(v, "AccentGlint", p4, {
			Texture = texture or tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.35, 0.5),
			Size = ns({ { 0, value or 0.4 }, { 1, 0 } }),
			Rotation = NumberRange.new(0), Color = cs({ { 0, color }, { 1, color2 } }),
			LightEmission = 1,
			Brightness = 5,
			LightInfluence = 0,
			Secondary = true,
			LockedToPart = false,
		})
	end
end
local function twinkle(data, color: Color3, p: number, count: number)
	if data.lowQ then return end
	local att = data.att(data.floor, "Twinkle")
	local burst = data.burst(att, "AccentTwinkle", {
		Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.2, 0.6), SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(0.45, 0.7),
		Size = ns({ { 0, 0 }, { 0.3, 0.6 }, { 1, 0 } }), Rotation = NumberRange.new(0), Color = cs({
			{ 0, color },
			{ 1, color },
		}),
		LightEmission = 1,
		Brightness = 6,
		LightInfluence = 0,
		LockedToPart = false,
	})

	data.every(p, p * 0.5, function()
		local angle = math.random() * 2 * math.pi
		att.Position = Vector3.new(math.cos(angle) * 1.2, 1 + math.random() * 3, math.sin(angle) * 1.2)
		burst:Emit(count)
	end)
end
local v4 = {
	OG = function(data)
		twinkle(data, rgb(255, 226, 130), 1.5, 2)
	end,
	SpearMaster = function(data)
		pulseRing(data, data.att(data.floor, "Waist", Vector3.new(0, 2.1, 0)), rgb(255, 210, 90), 1.6, 3.4, 2.6, true)
	end,
	Unstoppable = function(data)
		pulseRing(
			data, data.att(data.floor, "Feet", Vector3.new(0, 0.15, 0)), rgb(255, 110, 40), 1.4, 3.6, 1.9, true, 0.4
		)
		orbitGlint(
			data,
			2,
			1.25,
			3.2,
			function(a, b) return 0.6 + (a * 0.9 + b * 0.5) % 1 * 3.6 end,
			rgb(255, 210, 130),
			rgb(255, 70, 30),
			12,
			0.3,
			tex.Glow
		)
	end,
	Lucky = function(data)
		twinkle(data, rgb(255, 222, 120), 1.3, 3)
	end,
	Celestial = function(data)
		orbitGlint(data, 2, 0.75, 1.4, function(_, _) return 0 end, rgb(255, 250, 220), rgb(255, 200, 90), 10, 0.3)
	end,
	Creator = function(data)
		twinkle(data, rgb(255, 160, 230), 1.2, 3)
	end,
	Limitless = function(data)
		if data.lowQ then return end
		local att = data.att(data.floor, "ShootingStar")
		local burst = data.burst(att, "AccentShootingStar", {
			Texture = tex.Glint, Orientation = VelocityParallel, Speed = NumberRange.new(9, 11), SpreadAngle = Vector2.new(0, 0), Lifetime = NumberRange.new(0.35),
			Size = ns({ { 0, 0.2 }, { 0.3, 0.9 }, { 1, 0.1 } }), Rotation = NumberRange.new(90), Color = cs({
				{ 0, rgb(230, 240, 255) },
				{ 1, rgb(120, 120, 255) },
			}),
			LightEmission = 1,
			Brightness = 6,
			LightInfluence = 0,
			LockedToPart = false,
		})

		data.every(2.4, 1.2, function()
			local angle = math.random() * 2 * math.pi
			local vector3 = Vector3.new(math.cos(angle) * 1.8, 4.2, math.sin(angle) * 1.8)
			local unit = Vector3.new(-math.sin(angle), -0.55, math.cos(angle)).Unit
			att.CFrame = CFrame.lookAt(vector3, vector3 + unit)
			burst.EmissionDirection = Enum.NormalId.Front
			burst:Emit(1)
		end)
	end,
	TheChosen = function(data)
		pulseRing(
			data,
			data.att(data.torso, "ChestPulse", Vector3.new(0, 0.2, -data.torso.Size.Z / 2 - 0.1)),
			rgb(230, 236, 255),
			0.6,
			3.2,
			2.8,
			false,
			1
		)
	end,
	Developer = function(data)
		if data.lowQ then return end
		local att = data.att(data.floor, "Glitch")
		local burst = data.burst(att, "AccentGlitch", {
			Texture = tex.Pixel, Orientation = FacingCameraWorldUp, Shape = Enum.ParticleEmitterShape.Box, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.12, 0.25),
			Size = ns({ { 0, 0.22 }, { 1, 0.22 } }), Color = cs({ { 0, rgb(170, 255, 220) }, { 1, rgb(40, 220, 150) } }),
			LightEmission = 0.5,
			Brightness = 6,
			LightInfluence = 0,
			LockedToPart = true,
		})

		data.every(1.6, 0.8, function()
			att.Position = Vector3.new(
				(math.random() - 0.5) * 1.6,
				0.8 + math.random() * 3.6,
				(math.random() - 0.5) * 1.6
			)
			burst:Emit(6)
		end)
	end,
	Blessed = function(data)
		orbitGlint(
			data,
			3,
			1.05,
			1.1,
			function(a, b) return math.sin(a * 1.5 + b * 2) * 0.2 + 3 end,
			rgb(255, 250, 220),
			rgb(255, 210, 100),
			8,
			0.32
		)
	end,
	Perfectionist = function(data)
		pulseRing(
			data, data.att(data.floor, "Crystal", Vector3.new(0, 0.12, 0)), rgb(220, 232, 255), 1.2, 3.4, 2.4, true, 1
		)
	end,
	Godlike = function(data)
		if data.lowQ then return end
		for i, v in ipairs(data.orbit(
			2,
			1.5,
			1.3,
			function(a, b) return math.sin(a * 0.9 + b * math.pi) * 1.2 + 1.6 end
		)) do
			data.add(v, "AccentPrism", 10, {
				Texture = tex.Star, Orientation = FacingCamera, Speed = NumberRange.new(0.001), Lifetime = NumberRange.new(0.4, 0.6), Size = ns({
					{ 0, 0.4 },
					{ 1, 0 },
				}),
				Rotation = NumberRange.new(0), Color = rainbow(6, 0.55, 1, i * 0.5),
				LightEmission = 1,
				Brightness = 5,
				LightInfluence = 0,
				Secondary = true,
				LockedToPart = false,
			})
		end
	end,
	Champion = function(data)
		orbitGlint(
			data,
			1,
			1.45,
			2.6,
			function(x) return math.sin(x * 2) * 0.18 + 2.3 end,
			rgb(255, 255, 230),
			rgb(255, 190, 70),
			18,
			0.5
		)
	end,
	Owner = function(data)
		orbitGlint(
			data,
			1,
			1,
			2.4,
			function(x) return 0.4 + x * 0.45 % 1 * 4.2 end,
			rgb(255, 110, 130),
			rgb(180, 10, 40),
			14,
			0.22,
			tex.Glow
		)
	end,
}

local state = { Owner = 3.2, OwnerClassic = 3.2 }
byTitleId.OwnerClassic, v4.OwnerClassic = byTitleId.Owner, v4.Owner
state.Admin, byTitleId.Admin, v4.Admin = 3.2, byTitleId.Owner, v4.Owner

local result2
local function presence()
	if result2 == nil then
		local success, result = pcall(function()
			return require(script.Parent:WaitForChild("TitlePresence"))
		end)
		if not success then warn("[TitleAuras] presence", result) end
		result2 = if success then result else false
	end
	if result2 and game:GetService("ReplicatedStorage"):GetAttribute("TitlePresenceOff") ~= true then
		return result2
	end
	return nil
end
function TitleAuras.Has(titleId: string?)
	if titleId == nil then return false end
	if byTitleId[titleId] ~= nil then return true end
	local presence2 = presence()
	return presence2 ~= nil and presence2.Has(titleId)
end
function TitleAuras.List()
	local keys = {}
	for key in pairs(byTitleId) do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end
local function attachOld(character, titleId: string?)
	local callback = titleId and byTitleId[titleId]
	if not callback then return nil end
	local ctx = newCtx(character, titleId, state[titleId] or 2.4)
	if not ctx then return nil end
	local success, result = pcall(callback, ctx)
	if success and v4[titleId] then success, result = pcall(v4[titleId], ctx) end
	if not success then
		warn("[TitleAuras]", titleId, result)
		ctx.aura:Destroy(false)
		return nil
	end
	return ctx.aura
end

function TitleAuras.Attach(character, titleId: string?, p)
	local old = attachOld(character, titleId)
	local presence2 = presence()
	local pres
	if presence2 and titleId and presence2.Has(titleId) then
		local v = if p and p.actor then presence2.Actor(p.actor) else presence2.Character(character)
		pres = v and presence2.new(v, titleId)
	end
	if not old and not pres then return nil end
	local v = { titleId = titleId, old = old, pres = pres, dead = false }
	if old and p and p.actor then
		for emitter, rate in pairs(old.rates) do
			if rate > 0 then
				old.rates[emitter] = rate * 0.35
				emitter.Rate = rate * 0.35
			end
		end
		for _, light in ipairs(old.lights) do
			light.Brightness *= 0.4
		end
	end
	function v:SetVisible(visible: boolean)
		if old then old:SetVisible(visible) end
		if pres then pres:SetVisible(visible) end
	end
	function v:SetLod(lod: number)
		if pres then pres.lod = lod end
	end
	function v:SetGain(gain: number)
		if old then old:SetVisible(gain > 0.3) end
		if pres then pres:SetGain(gain) end
	end
	function v:Event(p: string, p2)
		if pres then pres:Event(p, p2) end
	end
	function v:Lift()
		if not pres then return 0 end
		local tag = pres.def.tag
		return pres.lift
			+ (tonumber(pres.def.tagAll) or 0) * pres.g
			+ (if tag then (if type(tag) == "function" then tag(pres) else tag) * pres:W("idle") else 0)
	end
	function v:Destroy(flag: boolean?)
		if v.dead then return end
		v.dead = true
		if old then old:Destroy(flag) end
		if pres then pres:Destroy(flag) end
	end
	return v
end

return TitleAuras