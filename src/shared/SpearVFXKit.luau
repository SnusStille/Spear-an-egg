local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SpearVFXKit = {}

local MapConfig = require(script.Parent:WaitForChild("MapConfig"))
local v = math.atan(MapConfig.RisePerStud or 0)
function SpearVFXKit.slopeTilt(position: Vector3): number
	if position.Z < MapConfig.ThrowLineZ and math.abs(position.X) <= 70 then return v end
	return 0
end

function SpearVFXKit.groundCF(position: Vector3, value: number?): CFrame
	return CFrame.new(position) * CFrame.Angles(SpearVFXKit.slopeTilt(position), 0, 0) * CFrame.new(0, value or 0, 0)
end

SpearVFXKit.Mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
SpearVFXKit.RateScale = if SpearVFXKit.Mobile then 0.65 else 1
SpearVFXKit.TimeScale = 1

SpearVFXKit.Tex = {
	Star4 = "rbxassetid://124016390931885",
	Ring = "rbxassetid://101447873396964",
	BeamSoft = "rbxassetid://91931114522906",
	Chevron = "rbxassetid://134530798287479",
	Shard = "rbxassetid://124834298446817",
	Hex = "rbxassetid://73680798765879",
	Lightning = "rbxassetid://74257912527504",
	Smoke = "rbxasset://textures/particles/smoke_main.dds",
	Spark = "rbxasset://textures/particles/sparkles_main.dds",
	Fire = "rbxasset://textures/particles/fire_main.dds",
	Bubble = "rbxassetid://110692793623098",
	Crescent = "rbxassetid://96218050322309",
	FlameFlip = "rbxassetid://130558909326107",
	GlowSoft = "rbxassetid://112127736032554",
	RibbonEnergy = "rbxassetid://79600020375033",
	RibbonFoam = "rbxassetid://82704316164818",
	Runes4 = "rbxassetid://139296388584742",
	Streak = "rbxassetid://129403021329283",
}

SpearVFXKit.Atlas = {
	Bone = "rbxassetid://71250269892073",
	Iron = "rbxassetid://92829175385952",
	Crystal = "rbxassetid://139598776502772",
	Beast = "rbxassetid://100667745431462",
	Royal = "rbxassetid://111599734231295",
	Venom = "rbxassetid://90457411202912",
	Abyss = "rbxassetid://86543100345062",
	Clock = "rbxassetid://109873823479025",
	Meteor = "rbxassetid://120750267318143",
	Lunar = "rbxassetid://110951159029069",
}

SpearVFXKit.rgb = Color3.fromRGB

function SpearVFXKit.ns(...): NumberSequence
	local args = { ... }
	if #args == 1 then return NumberSequence.new(args[1]) end
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
function SpearVFXKit.cs(...): ColorSequence
	local args = { ... }
	if #args == 1 then return ColorSequence.new(args[1]) end
	local colorSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
function SpearVFXKit.n(a, b)
	return if SpearVFXKit.Mobile then b else a
end

function SpearVFXKit.seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
function SpearVFXKit.lerp(a, b, t)
	return a + (b - a) * t
end
function SpearVFXKit.outQuad(t)
	return 1 - (1 - t) * (1 - t)
end
function SpearVFXKit.outCubic(t)
	return 1 - (1 - t) ^ 3
end
function SpearVFXKit.inQuad(t)
	return t * t
end
function SpearVFXKit.outBack(t)
	return 1 + 2.70158 * (t - 1) ^ 3 + 1.70158 * (t - 1) ^ 2
end

function SpearVFXKit.effects()
	return Workspace:FindFirstChild("Effects") or Workspace
end

function SpearVFXKit.att(parent, name, position)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position or Vector3.zero
	attachment.Parent = parent
	return attachment
end

function SpearVFXKit.part(name, size, cframe, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe or CFrame.new()
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if parent then part.Parent = parent end
	return part
end

function SpearVFXKit.emitter(parent, data)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = data.Name or "FX"
	particleEmitter.Texture = data.Texture or SpearVFXKit.Tex.Spark
	particleEmitter.Color = data.Color or ColorSequence.new(Color3.new(1, 1, 1))
	particleEmitter.Size = data.Size or NumberSequence.new(0.5)
	particleEmitter.Transparency = data.Transparency or NumberSequence.new(0)
	particleEmitter.LightEmission = data.LightEmission or 1
	particleEmitter.LightInfluence = data.LightInfluence or 0
	particleEmitter.Brightness = data.Brightness or 1
	particleEmitter.Lifetime = data.Lifetime or NumberRange.new(0.5)
	particleEmitter.Speed = data.Speed or NumberRange.new(0)
	particleEmitter.Drag = data.Drag or 0
	particleEmitter.Acceleration = data.Acceleration or Vector3.zero
	particleEmitter.EmissionDirection = data.Direction or Enum.NormalId.Top
	particleEmitter.SpreadAngle = Vector2.new(data.Spread or 0, data.Spread or 0)
	particleEmitter.Rotation = data.Rotation or NumberRange.new(-180, 180)
	particleEmitter.RotSpeed = data.RotSpeed or NumberRange.new(0)
	particleEmitter.LockedToPart = data.Locked == true
	particleEmitter.ZOffset = data.ZOffset or 0
	if data.Orientation then particleEmitter.Orientation = data.Orientation end
	if data.Squash then particleEmitter.Squash = data.Squash end
	if data.Flipbook then
		particleEmitter.FlipbookLayout = data.Flipbook
		particleEmitter.FlipbookMode = data.FlipMode or Enum.ParticleFlipbookMode.Loop
		particleEmitter.FlipbookFramerate = data.FlipRate or NumberRange.new(18)
		particleEmitter.FlipbookStartRandom = data.FlipRandom ~= false
	end
	if data.VelocityInheritance then
		particleEmitter.VelocityInheritance = data.VelocityInheritance
	end
	particleEmitter.Rate = (data.Rate or 0) * SpearVFXKit.RateScale
	particleEmitter.Enabled = (data.Rate or 0) > 0
	particleEmitter.Parent = parent
	if data.Burst then
		particleEmitter:Emit(math.max(1, math.floor(data.Burst * SpearVFXKit.RateScale + 0.5)))
	end
	return particleEmitter
end

function SpearVFXKit.beam(attachment0, attachment1, instance)
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment0
	beam.Attachment1 = attachment1
	beam.Texture = instance.Texture or SpearVFXKit.Tex.BeamSoft
	beam.TextureMode = instance.TextureMode or Enum.TextureMode.Stretch
	beam.TextureLength = instance.TextureLength or 1
	beam.TextureSpeed = instance.TextureSpeed or 0
	beam.Color = instance.Color or ColorSequence.new(Color3.new(1, 1, 1))
	beam.Transparency = instance.Transparency or NumberSequence.new(0)
	beam.Width0 = instance.Width0 or 0.3
	beam.Width1 = instance.Width1 or beam.Width0
	beam.LightEmission = instance.LightEmission or 1
	beam.LightInfluence = 0
	beam.Brightness = instance.Brightness or 1
	beam.FaceCamera = instance.FaceCamera ~= false
	beam.Segments = instance.Segments or 10
	beam.CurveSize0 = instance.Curve0 or 0
	beam.CurveSize1 = instance.Curve1 or 0
	beam.ZOffset = instance.ZOffset or 0
	beam.Parent = instance.Parent or attachment0
	return beam
end

function SpearVFXKit.light(parent, color, range, brightness)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = range
	pointLight.Brightness = brightness
	pointLight.Shadows = false
	pointLight.Parent = parent
	return pointLight
end

function SpearVFXKit.glyph(image, p: number?, x, parent, options)
	options = options or {}
	local part = SpearVFXKit.part("Glyph", Vector3.new(x, 0.05, x), options.CFrame)
	local glyph = Instance.new("SurfaceGui")
	glyph.Name = "Glyph"
	glyph.Face = Enum.NormalId.Top
	glyph.LightInfluence = 0
	glyph.Brightness = options.Brightness or 1.6
	glyph.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	glyph.CanvasSize = Vector2.new(options.Canvas or 512, options.Canvas or 512)
	glyph.ClipsDescendants = true
	glyph.AlwaysOnTop = false
	glyph.ZOffset = options.ZOffset or 0
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(options.Scale or 1, options.Scale or 1)
	imageLabel.Image = image
	if p then
		imageLabel.ImageRectOffset = Vector2.new(p % 2 * 512, math.floor(p / 2) * 512)
		imageLabel.ImageRectSize = Vector2.new(512, 512)
	end
	imageLabel.ImageColor3 = options.Color or Color3.new(1, 1, 1)
	imageLabel.ImageTransparency = options.Transparency or 0
	imageLabel.Parent = glyph
	glyph.Parent = part
	local state = { part = part, gui = glyph, img = imageLabel }
	if options.DoubleSided then
		local glyphClone = glyph:Clone()
		glyphClone.Face = Enum.NormalId.Bottom
		glyphClone.Parent = part
		state.img2 = glyphClone:FindFirstChildWhichIsA("ImageLabel")
	end
	if parent then part.Parent = parent end
	return state
end

function SpearVFXKit.billboard(image, p: number?, xScale, adornee, options)
	options = options or {}
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Billboard"
	billboard.Size = UDim2.fromScale(xScale, xScale * (options.Aspect or 1))
	billboard.LightInfluence = 0
	billboard.Brightness = options.Brightness or 1.6
	billboard.AlwaysOnTop = false
	billboard.ClipsDescendants = false
	billboard.StudsOffsetWorldSpace = options.Offset or Vector3.zero
	billboard.StudsOffset = options.CamOffset or Vector3.zero
	billboard.MaxDistance = options.MaxDistance or 400
	billboard.Adornee = adornee
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(options.Scale or 1, options.Scale or 1)
	imageLabel.Image = image
	if p then
		imageLabel.ImageRectOffset = Vector2.new(p % 2 * 512, math.floor(p / 2) * 512)
		imageLabel.ImageRectSize = Vector2.new(512, 512)
	end
	imageLabel.ImageColor3 = options.Color or Color3.new(1, 1, 1)
	imageLabel.ImageTransparency = options.Transparency or 0
	imageLabel.Parent = billboard
	billboard.Parent = adornee
	return { gui = billboard, img = imageLabel }
end

function SpearVFXKit.cloneMesh(instance, p, flag)
	local clone = instance:Clone()
	for _, surfaceAppearance in clone:GetChildren() do
		if flag or not surfaceAppearance:IsA("SurfaceAppearance") then
			surfaceAppearance:Destroy()
		end
	end
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	clone.Massless = true
	clone.Transparency = 0
	clone.LocalTransparencyModifier = 0
	clone.Size = instance.Size * p
	return clone
end

function SpearVFXKit.setGlyph(p, value: number, imageTransparency, rotation)
	p.img.Size = UDim2.fromScale(value, value)
	p.img.ImageTransparency = imageTransparency
	if rotation then p.img.Rotation = rotation end
	if p.img2 then
		p.img2.Size = p.img.Size
		p.img2.ImageTransparency = imageTransparency
		if rotation then p.img2.Rotation = -rotation end
	end
end

function SpearVFXKit.spear(model)
	local spearHandle = model:FindFirstChild("SpearHandle")
	if not spearHandle or not spearHandle:IsA("BasePart") then return nil end
	local spear_Head = model:FindFirstChild("Spear_Head", true)
	local tip_Att = spearHandle:FindFirstChild("Tip_Att")
	local butt_Att = spearHandle:FindFirstChild("Butt_Att")
	local state = {
		model = model,
		handle = spearHandle,
		head = if spear_Head and spear_Head:IsA("BasePart") then spear_Head else nil,
	}
	state.tip = if tip_Att then -tip_Att.Position.Z else model:GetAttribute("TipOffset") or 2.8
	state.butt = if butt_Att then butt_Att.Position.Z else model:GetAttribute("ButtOffset") or 4.5
	state.headZ = if state.head then spearHandle.CFrame:PointToObjectSpace(state.head.Position).Z else -state.tip * 0.65
	return state
end

function SpearVFXKit.bag()
	local v = { items = {} }
	function v:add(item)
		table.insert(self.items, item)
		return item
	end
	function v:destroy()
		for _, item in self.items do
			if typeof(item) == "RBXScriptConnection" then
				item:Disconnect()
			elseif typeof(item) == "Instance" then
				item:Destroy()
			elseif type(item) == "function" then
				pcall(item)
			end
		end
		table.clear(self.items)
	end
	return v
end

function SpearVFXKit.run(p, callback, callback2)
	local _now = os.clock()
	local renderSteppedConnection
	local done = false
	local function stop()
		if done then return end
		done = true
		if renderSteppedConnection then renderSteppedConnection:Disconnect() end
		if callback2 then pcall(callback2) end
	end
	local sum = 0
	local lastTime = os.clock()
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		sum += (now - lastTime) * SpearVFXKit.TimeScale
		lastTime = now
		if sum >= p then
			stop()
			return
		end
		local success, result = pcall(callback, sum)
		if not success then
			warn("[SpearVFX] " .. tostring(result))
			stop()
		end
	end)
	return stop
end

SpearVFXKit.GroundUnderHolder = false

function SpearVFXKit.groundFollower(instance)
	if not SpearVFXKit.GroundUnderHolder then return nil end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { instance }
	local effects = Workspace:FindFirstChild("Effects")
	if effects then table.insert(filterDescendantsInstances, effects) end
	local projectiles = Workspace:FindFirstChild("Projectiles")
	if projectiles then table.insert(filterDescendantsInstances, projectiles) end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.IgnoreWater = true
	raycastParams.RespectCanCollide = true
	local lastValue = -1
	local y
	return function(p): Vector3?
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then return nil end
		if p - lastValue > 0.1 then
			lastValue = p
			local raycastResult = Workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -14, 0), raycastParams)
			y = raycastResult and raycastResult.Position.Y or nil
		end
		if not y then return nil end
		return Vector3.new(humanoidRootPart.Position.X, y, humanoidRootPart.Position.Z)
	end
end

function SpearVFXKit.comet(parent, data)
	local attachment = SpearVFXKit.att(parent, "CometHead")
	local attachment2 = SpearVFXKit.att(parent, "CometTail")
	local beam = SpearVFXKit.beam(attachment, attachment2, {
		Color = data.Color, Width0 = data.Width, Width1 = data.Width * 0.1, Segments = 14,
		Transparency = data.Transparency or SpearVFXKit.ns(0, 0.05, 0.6, 0.45, 1, 1), LightEmission = 1, Brightness = data.Brightness
			or 1.6,
	})
	local curveSize = math.tan(data.Arc / 4) * (4 / 3) * data.Radius
	beam.CurveSize0 = curveSize
	beam.CurveSize1 = curveSize
	local v = { beam = beam, parts = { attachment, attachment2 } }
	function v:Update(dt)
		local angle = dt * data.Speed + (data.Phase or 0)
		local angle2 = angle - data.Arc * math.sign(data.Speed)
		local z = data.Z + math.sin(dt * 1.7 + (data.Phase or 0)) * (data.ZWobble or 0)
		local speed = math.sign(data.Speed)
		local radius = data.Radius
		attachment.CFrame = CFrame.fromMatrix(
			Vector3.new(math.cos(angle) * radius, math.sin(angle) * radius, z),
			Vector3.new(math.sin(angle), -math.cos(angle), 0) * speed,
			Vector3.zAxis
		)
		attachment2.CFrame = CFrame.fromMatrix(
			Vector3.new(math.cos(angle2) * radius, math.sin(angle2) * radius, z + (data.ZLag or 0)),
			Vector3.new(math.sin(angle2), -math.cos(angle2), 0) * speed,
			Vector3.zAxis
		)
	end
	function v:Destroy()
		attachment:Destroy()
		attachment2:Destroy()
	end
	v:Update(0)
	return v
end

local function perp(vector)
	local v = if math.abs(vector.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
	return vector:Cross(v).Unit
end

function SpearVFXKit.path(parent, count, data)
	local atts = {}
	local beams = {}
	for i = 1, count do
		atts[i] = SpearVFXKit.att(parent, (data.Name or "Path") .. i)
	end
	local color0 = data.Color0 or Color3.new(1, 1, 1)
	local color1 = data.Color1 or color0
	for i = 1, count - 1 do
		local alpha, alpha2 = (i - 1) / (count - 1), i / (count - 1)
		beams[i] = SpearVFXKit.beam(atts[i], atts[i + 1], {
			Texture = data.Texture or SpearVFXKit.Tex.RibbonEnergy, TextureMode = data.TextureMode, TextureLength = data.TextureLength,
			TextureSpeed = data.TextureSpeed, LightEmission = data.LightEmission or 1, Brightness = data.Brightness or 2,
			Segments = if data.Straight then 1 else data.Segments or 6, FaceCamera = data.FaceCamera ~= false, ZOffset = data.ZOffset,
			Color = ColorSequence.new(color0:Lerp(color1, alpha), color0:Lerp(color1, alpha2)),
		})
	end
	local v = { atts = atts, beams = beams, n = count }
	local trans = data.Trans or function(): number return 0 end
	local width = data.Width or function(): number return 0.2 end
	function v:Style(value: number?, value2: number?)
		value = value or 1
		value2 = value2 or 1
		for i, beam in beams do
			local ratio, ratio2 = (i - 1) / (count - 1), i / (count - 1)
			beam.Transparency = NumberSequence.new(
				1 - (1 - math.clamp(trans(ratio), 0, 1)) * value,
				1 - (1 - math.clamp(trans(ratio2), 0, 1)) * value
			)
			beam.Width0 = width(ratio) * value2
			beam.Width1 = width(ratio2) * value2
		end
	end
	v:Style(1, 1)
	function v:Set(list)
		for i = 1, count do
			local difference = list[math.min(i + 1, count)] - list[math.max(i - 1, 1)]
			local unit = if difference.Magnitude > 0.0001 then difference.Unit else Vector3.zAxis
			atts[i].CFrame = CFrame.fromMatrix(list[i], unit, perp(unit))
		end
		if not data.Straight then
			for i, beam in beams do
				local curveSize = (list[i + 1] - list[i]).Magnitude / 3
				beam.CurveSize0 = curveSize
				beam.CurveSize1 = curveSize
			end
		end
	end
	function v:Enable(enabled)
		for _, beam in beams do
			beam.Enabled = enabled
		end
	end
	function v:Destroy()
		for _, att in atts do
			att:Destroy()
		end
	end
	return v
end

function SpearVFXKit.helixPts(count, p, p2, callback, p3, p4, p5)
	local vectors = table.create(count)
	for i = 1, count do
		local ratio = (i - 1) / (count - 1)
		local angle = p4 + p3 * 2 * math.pi * ratio
		local v = if type(callback) == "function" then callback(ratio) else callback
		if p5 then v += p5 * math.sin(angle * 2.3 + ratio * 7) end
		vectors[i] = Vector3.new(math.cos(angle) * v, math.sin(angle) * v, p + (p2 - p) * ratio)
	end
	return vectors
end

function SpearVFXKit.ringPts(count, p, p2, value: number?, value2: number?)
	local result = table.create(count)
	value2 = value2 or 2 * math.pi
	for i = 1, count do
		local angle = (value or 0) + value2 * (i - 1) / (count - 1)
		result[i] = p2 * Vector3.new(math.cos(angle) * p, math.sin(angle) * p, 0)
	end
	return result
end

function SpearVFXKit.jagPts(p, p2, count, p3, object: Random)
	local result = table.create(count)
	local difference = p2 - p
	local unit = perp(difference.Magnitude > 0.0001 and difference.Unit or Vector3.yAxis)
	local cross = difference.Magnitude > 0.0001 and difference.Unit:Cross(unit) or Vector3.xAxis
	for i = 1, count do
		local ratio = (i - 1) / (count - 1)
		local max = if i == 1 or i == count then 0 else p3
		result[i] = p
			+ difference * ratio
			+ unit * object:NextNumber(-max, max)
			+ cross * object:NextNumber(-max, max) * 0.5
	end
	return result
end

function SpearVFXKit.spike(p, y, color, material, parent)
	local v = { parts = {}, offs = {} }
	for i = 0, 3 do
		local spike = Instance.new("CornerWedgePart")
		spike.Name = "Spike"
		spike.Size = Vector3.new(p / 2, y, p / 2)
		spike.Color = color
		spike.Material = material or Enum.Material.Slate
		spike.Anchored = true
		spike.CanCollide = false
		spike.CanQuery = false
		spike.CanTouch = false
		spike.CastShadow = false
		spike.CFrame = CFrame.new(0, -10000, 0)
		spike.Parent = parent
		v.parts[i + 1] = spike
		v.offs[i + 1] = CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(-p / 4, 0, p / 4)
	end
	function v:Place(p, list, list2)
		for k, part in self.parts do
			table.insert(list, part)
			table.insert(list2, p * self.offs[k])
		end
	end
	function v:SetTransparency(transparency)
		for _, part in self.parts do
			part.Transparency = transparency
		end
	end
	return v
end

function SpearVFXKit.groundAnchor(name, parent)
	return SpearVFXKit.part(name, Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -10000, 0), parent)
end

SpearVFXKit.FACE_AXIS = CFrame.Angles(math.rad(90), 0, 0)

return SpearVFXKit