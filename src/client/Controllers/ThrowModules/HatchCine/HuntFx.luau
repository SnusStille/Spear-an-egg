local Workspace = game:GetService("Workspace")
local parent = script.Parent
local CombatFx = require(parent.Parent:WaitForChild("CombatFx"))
local StrikeFx = require(parent:WaitForChild("StrikeFx"))
local NS = StrikeFx.NS
local newVector3, newCFrame, newColor3 = Vector3.new, CFrame.new, Color3.new

local color3 = newColor3(1, 1, 1)
local color = Color3.fromRGB(255, 206, 110)
local TEX = CombatFx.TEX
local random = Random.new()
local clamp, sin, cos = math.clamp, math.sin, math.cos
local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function backOut(value)
	value = clamp(value, 0, 1)
	return 1 + 2.7 * (value - 1) ^ 3 + 1.7 * (value - 1) ^ 2
end

local class = {}
class.__index = class

local function part(parent, size, options)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	local surfaceTypeSmooth, smooth2 = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part2.TopSurface = surfaceTypeSmooth
	part2.BottomSurface = smooth2
	part2.Size = size
	for k, option in pairs(options or {}) do
		part2[k] = option
	end
	part2.Parent = parent
	return part2
end

function class.new(show)
	local self = setmetatable({}, class)
	self.show = show
	self.ctx = show.ctx
	self.folder = show.ctx.folder
	self.sf = StrikeFx.new(self.folder)
	self.col = Color3.fromRGB(255, 214, 130)
	self.high = CombatFx.High()
	self.live = {}
	CombatFx.Prewarm()

	local _actor = self.ctx.actor
	local function trail(name, p, lifetime, faceCamera, lightEmission)
		local part2 = part(self.folder, Vector3.new(0.1, 0.1, 0.1), { Transparency = 1, Name = name })
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		local position = newVector3(0, p / 2, 0)
		local position2 = newVector3(0, -p / 2, 0)
		attachment.Position = position
		attachment2.Position = position2
		attachment.Parent = part2
		attachment2.Parent = part2
		local trail2 = Instance.new("Trail")
		trail2.Attachment0 = attachment
		trail2.Attachment1 = attachment2
		trail2.FaceCamera = faceCamera
		trail2.LightEmission = lightEmission
		trail2.LightInfluence = 0
		trail2.Lifetime = lifetime
		trail2.MinLength = 0.05
		trail2.WidthScale = NumberSequence.new(1, 0)
		trail2.Transparency = NS({ { 0, 0.1 }, { 0.5, 0.45 }, { 1, 1 } })
		trail2.Enabled = false
		trail2.Parent = part2
		return { p = part2, t = trail2, a0 = attachment, a1 = attachment2 }
	end
	self.wakeCore = trail("WakeCore", 0.3, 0.3, true, 1)
	self.wake = trail("Wake", 1.7, 0.46, true, 0.35)
	self.wake.t.Texture, self.wake.t.TextureMode = TEX.Energy, Enum.TextureMode.Stretch
	self.blade = trail("Blade", 2.4, 0.2, false, 0.9)
	self.limb = { trail("Limb1", 0.7, 0.2, true, 0.4), trail("Limb2", 0.7, 0.2, true, 0.4) }

	local head = part(self.folder, Vector3.new(0.2, 0.2, 0.2), { Transparency = 1, Name = "Head" })
	self.head = head
	self.headLight = Instance.new("PointLight")
	self.headLight.Range, self.headLight.Brightness, self.headLight.Shadows, self.headLight.Color = 12, 0, false, self.col
	self.headLight.Parent = head
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = TEX.Glow
	particleEmitter.LightEmission = 0.6
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.LockedToPart = true
	particleEmitter.ZOffset = 0.4
	particleEmitter.Lifetime, particleEmitter.Speed, particleEmitter.Rotation = NumberRange.new(0.16, 0.22), NumberRange.new(0), NumberRange.new(0, 360)
	local size = NS({ { 0, 0.8 }, { 0.5, 1.7 }, { 1, 1.2 } })
	local transparency = NS({ { 0, 1 }, { 0.4, 0.55 }, { 1, 1 } })
	particleEmitter.Size = size
	particleEmitter.Transparency = transparency
	particleEmitter.Parent = head
	self.headGlow = particleEmitter

	local pullP = part(self.folder, Vector3.new(11, 11, 11), {
		Transparency = 1,
		Name = "Pull",
		Shape = Enum.PartType.Ball,
	})
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = TEX.Streak
	particleEmitter2.LightEmission = 0.7
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Rate = 46
	particleEmitter2.Enabled = false
	particleEmitter2.Shape, particleEmitter2.ShapeStyle, particleEmitter2.ShapeInOut = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeStyle.Surface, Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter2.Speed, particleEmitter2.Lifetime, particleEmitter2.Orientation = NumberRange.new(11, 15), NumberRange.new(0.36, 0.44), Enum.ParticleOrientation.VelocityParallel
	local size2 = NS({ { 0, 0.05 }, { 0.5, 0.55 }, { 1, 0.1 } })
	local transparency2 = NS({ { 0, 1 }, { 0.3, 0.3 }, { 1, 0 } })
	particleEmitter2.Size = size2
	particleEmitter2.Transparency = transparency2
	particleEmitter2.Parent = pullP
	self.pullP = pullP
	self.pull = particleEmitter2
	return self
end

function class:color(color: Color3)
	self.col = color
	self.headLight.Color = color
end
function class:floor(vector: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {
		self.folder,
		Workspace:FindFirstChild("Effects") or self.folder,
		game:GetService("Players").LocalPlayer.Character,
	}
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 4, 0), -Vector3.new(0, 14, 0), raycastParams)
	if raycastResult then
		return raycastResult.Position, raycastResult.Instance.Color, raycastResult.Instance.MaterialVariant
	end
	return vector, Color3.fromRGB(80, 80, 120), ""
end

function class:slabs(
	vector: Vector3,
	vector_2: Vector3,
	count: number,
	p: number,
	p2: number,
	p3: number,
	p4: number,
	value: number?,
	value2: number?
)
	local _, v, materialVariant = self:floor(vector)
	value = value or 1
	if not self.high then count = math.ceil(count * 0.6) end
	local vector_3 = if math.abs(vector_2:Dot(Vector3.xAxis)) > 0.9 then Vector3.zAxis else Vector3.xAxis
	local direction = (vector_3 - vector_2 * vector_3:Dot(vector_2)).Unit
	local cross = direction:Cross(vector_2)
	for i = 1, count do
		local angle = (i + random:NextNumber(-0.35, 0.35)) / count * math.pi * 2
		local number = random:NextNumber()
		local sum = p + (p2 - p) * number
		local target = direction * cos(angle) + cross * sin(angle)
		local size = newVector3(random:NextNumber(1.1, 2.3), random:NextNumber(0.7, 1.3), random:NextNumber(1, 2))
			* value
			* (1.15 - 0.4 * number)

		local position = Workspace.CurrentCamera.CFrame.Position
		local difference = vector + target * sum - position
		local offset = self.ctx.actor.cf.UpperTorso.Position - position
		if difference.Magnitude < size.Magnitude + 3.4 then
			continue
		end

		local found = false
		for j = 1, if self.noSlab then #self.noSlab else 0, 2 do
			local entry = self.noSlab[j]
			local entry2 = self.noSlab[j + 1]
			local sum2 = vector + target * sum
			local vector_4 = entry2 - entry
			local clamped = math.clamp((sum2 - entry):Dot(vector_4) / math.max(vector_4:Dot(vector_4), 0.001), 0, 0.9)
			if (entry + vector_4 * clamped - sum2).Magnitude < 4.6 + size.Magnitude * 0.4 then
				found = true
				break
			end
		end

		if
			not (
				found
				or offset.Magnitude < 40
					and difference.Magnitude < offset.Magnitude - 0.6
					and difference.Unit:Dot(offset.Unit) > 0.84
			)
		then
			local color = v:Lerp(if random:NextNumber() < 0.5 then newColor3() else color3, random:NextNumber(0, 0.14))
			local part2 = part(self.folder, size, {
				Color = color,
				Material = Enum.Material.Plastic,
				MaterialVariant = materialVariant,
				CastShadow = true,
			})
			local cframe = CFrame.lookAt(Vector3.zero, target, vector_2)
			local number2 = math.rad(random:NextNumber(18, 52))
			local product = p3 * (1.1 - 0.75 * number) * random:NextNumber(0.7, 1.2)
			local cframe2 = CFrame.Angles(0, random:NextNumber(-0.5, 0.5), random:NextNumber(-0.25, 0.25))
			CombatFx.Run(p4 + random:NextNumber(0, 0.25), function(a, b)
				local backOut2 = backOut(seg(a, 0, 0.15))

				local smoothed = smooth(seg(b, 0.55, 1))
				local cframe3 = cframe * CFrame.Angles(number2 * backOut2, 0, 0) * cframe2
					+ vector
					+ target * (sum + 0.4 * backOut2)
					+ vector_2
						* (-size.Y * 0.62 + (product + size.Y * 0.3) * backOut2 - (product + size.Y * 1.2) * smoothed)
				part2.CFrame = cframe3

				if (cframe3.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude < size.Magnitude * 0.55 + 3.6 then
					part2.LocalTransparencyModifier = 1
				else
					part2.LocalTransparencyModifier = 0
				end
			end, function() part2:Destroy() end, (value2 or 0) + number * 0.06)
		end
	end
end

function class:ring(
	position: Vector3,
	vector3: Vector3,
	r0: number,
	r1: number,
	life: number,
	color: Color3?,
	alpha: number?,
	delay: number?
)
	CombatFx.Ring({
		cf = CFrame.lookAt(
			position,
			position + vector3,
			if math.abs(vector3.Unit.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
		),
		color = color or color3,
		r0 = r0,
		r1 = r1,
		life = life,
		alpha = alpha or 0.9,
		delay = delay,
	})
end
function class:flash(position: Vector3, color: Color3, range: number, brightness: number, p: number)
	local part2 = part(self.folder, Vector3.new(0.1, 0.1, 0.1), { Transparency = 1, CFrame = newCFrame(position) })
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = range
	pointLight.Brightness = brightness
	pointLight.Shadows = false
	pointLight.Parent = part2
	CombatFx.Run(
		p,
		function(_, p) pointLight.Brightness = brightness * (1 - p) ^ 1.6 end,
		function() part2:Destroy() end
	)
end
function class:ghost(p: number, p2: number, color: Color3?)
	local currentCamera = Workspace.CurrentCamera
	local upperTorso = self.ctx.actor.cf and self.ctx.actor.cf.UpperTorso
	if
		currentCamera
		and upperTorso
		and 5.5 / (math.max(0.1, (upperTorso.Position - currentCamera.CFrame.Position).Magnitude) * 2 * math.tan(math.rad(currentCamera.FieldOfView) / 2)) > 0.62
	then
		return
	end
	CombatFx.BodyGhost(self.ctx.actor.model, color or self.col, p, p2, 0.07)
end
function class:ghosts(ghostT: number, ghostE: number)
	self.ghostT = ghostT
	self.ghostE = ghostE
	self.ghostN = 0
end
function class:limbs(limbT: number, p: string, p2: string?)
	self.limbT = limbT
	self.limbOf = { p, p2 }
end

function class:eclipse(hold: Vector3, target: Vector3, r: number, color: Color3, p: number)
	if self.ecl then
		self.ecl.p:Destroy()
		self.ecl = nil
	end
	local direction = (hold - target).Unit
	local position = hold + direction * p
	local v = r * 7
	local part2 = part(self.folder, newVector3(v, v, 0.2), {
		Transparency = 1,
		Name = "Eclipse",
		CFrame = CFrame.lookAt(position, target),
	})
	local surfaceGui = Instance.new("SurfaceGui")
	local front = Enum.NormalId.Front
	local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
	local vector2 = Vector2.new(1000, 1000)
	surfaceGui.Face = front
	surfaceGui.SizingMode = fixedSize
	surfaceGui.CanvasSize = vector2
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 1.5
	surfaceGui.MaxDistance = 2000
	surfaceGui.Parent = part2
	local function img(image, value: number, imageColor, imageTransparency, rotation)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = image
		imageLabel.ImageColor3 = imageColor
		imageLabel.ImageTransparency = imageTransparency
		imageLabel.AnchorPoint, imageLabel.Position, imageLabel.Size, imageLabel.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(value, value), rotation or 0
		imageLabel.Parent = surfaceGui
		return imageLabel
	end
	local ecl = { p = part2, sg = surfaceGui, t = 0, r = r, rays = {} }
	ecl.g1 = img(TEX.Glow, 1, color, 0.35)
	ecl.g2 = img(TEX.Glow, 0.66, color:Lerp(color3, 0.45), 0.1)
	for i = 1, 9 do
		local frame = Instance.new("Frame")
		frame.BorderSizePixel, frame.BackgroundColor3 = 0, color:Lerp(color3, 0.55)
		frame.AnchorPoint, frame.Position, frame.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), i * 20 + random:NextNumber(-7, 7)
		frame.Size = UDim2.fromScale(0.012 + random:NextNumber() * 0.012, random:NextNumber(0.5, 0.86))
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Transparency = NS({ { 0, 1 }, { 0.34, 0.62 }, { 0.5, 0.3 }, { 0.66, 0.62 }, { 1, 1 } })
		uiGradient.Parent = frame
		frame.Parent = surfaceGui
		ecl.rays[i] = frame
	end
	local frame = Instance.new("Frame")
	frame.BackgroundColor3, frame.BorderSizePixel = Color3.fromRGB(8, 5, 18), 0
	frame.AnchorPoint, frame.Position, frame.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(2 / 7, 2 / 7)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color:Lerp(color3, 0.75)
	uiStroke.Thickness = 7
	uiStroke.Parent = frame
	frame.Parent = surfaceGui
	ecl.disc = frame
	ecl.stroke = uiStroke
	ecl.star = img(TEX.Star, 0.2, color3, 0.05, 20)
	ecl.star.Position = UDim2.fromScale(0.6029599999999999, 0.39990000000000003)
	self.ecl = ecl
	return ecl
end

function class:draw()
	self.pull.Enabled = true
	self.pull.Color = ColorSequence.new(self.col, color3)
	self.pull.Rate = 20
end
function class:tension()
	self.pull.Rate = if self.high then 85 else 40

	local s0 = self.ctx.S0
	local floor, v, materialVariant = self:floor((s0 * newCFrame(0, 1, 1)).Position)
	self.float = {}
	for i = 1, if self.high then 11 else 6 do
		local angle = i / 11 * math.pi * 2 + random:NextNumber(-0.3, 0.3)
		local number = random:NextNumber(2.6, 5.4)
		local number2 = random:NextNumber(0.3, 0.75)
		local part2 = part(self.folder, newVector3(number2, number2 * 0.8, number2), {
			Color = v:Lerp(color3, random:NextNumber(0, 0.2)),
			Material = Enum.Material.Plastic,
			MaterialVariant = materialVariant,
		})
		self.float[i] = {
			p = part2,
			at = floor + newVector3(cos(angle) * number, 0, sin(angle) * number),
			v = random:NextNumber(1.6, 3.4),
			r = random:NextUnitVector(),
			w = random:NextNumber(1, 3),
			t = -random:NextNumber(0, 0.25),
		}
	end
	self:ring(floor + Vector3.new(0, 0.15, 0), Vector3.yAxis, 6.5, 1.2, 0.5, self.col, 0.7)
end
function class:dropFloat(dir: Vector3?)
	for _, v in ipairs(self.float or {}) do
		CombatFx.Shards(v.p.Position, dir or -Vector3.yAxis, 1, {
			size = v.p.Size,
			speed = { 10, 22 },
			spread = 0.5,
			colors = { v.p.Color },
			neon = 0,
			life = { 0.5, 0.8 },
		})
		v.p:Destroy()
	end
	self.float = nil
end
function class:plant(p)
	local floor = self:floor(p.at)
	self:slabs(floor, Vector3.yAxis, 7, 1.6, 3.2, 0.7, 0.9, 0.8)
	self:ring(floor + Vector3.new(0, 0.12, 0), Vector3.yAxis, 0.5, 6, 0.4, color3, 0.8)
	self.sf:Landing(floor, select(2, self:floor(p.at)), 1.2)
end
function class:release(p)
	self.pull.Enabled = false
	local dir = p.dir
	local pos = p.shaft.Position + p.dir * 3
	self:dropFloat(dir)
	self.wakeOn = true
	self:ring(pos + dir * 0, dir, 0.6, 4.4, 0.42, color3, 0.95, 0)
	self:ring(pos + dir * 7, dir, 0.6, 3.9000000000000004, 0.47, self.col, 0.83, 0.045)
	self:ring(pos + dir * 14, dir, 0.6, 3.4000000000000004, 0.52, color3, 0.71, 0.09)
	self:ring(pos + dir * 21, dir, 0.6, 2.9000000000000004, 0.5700000000000001, self.col, 0.59, 0.135)
	CombatFx.Impact({ pos = pos, out = dir, dir = -dir, color = self.col, light = color3, k = 2, class = "heavy" })
	self:flash(pos, self.col, 26, 5, 0.35)
	local floor, v = self:floor((self.ctx.S0 * newCFrame(0, 1, -4)).Position)
	self.sf:groundPuffs(floor, 1.2, 9, v:Lerp(color3, 0.4), 1.6, { v0 = 8, v1 = 13, s1 = 2.4 })
end
function class:launch(p)
	local floor, v = self:floor(p.at)
	self:slabs(floor, Vector3.yAxis, 14, 1.5, 5.2, 1.7, 1.2, 1.15)
	self:ring(floor + Vector3.new(0, 0.15, 0), Vector3.yAxis, 0.6, 10, 0.5, color3, 0.95)
	self:ring(floor + Vector3.new(0, 0.3, 0), Vector3.yAxis, 0.4, 6.5, 0.42, self.col, 0.9, 0.05)
	self.sf:Landing(floor, v, 2)
	self:flash(floor + Vector3.new(0, 2, 0), self.col, 24, 5, 0.35)
	self:ghosts(0.16, 0.03)
end

function class:world(world)
	local col = self.col
	self:color(world.world.color)
	local currentCamera = Workspace.CurrentCamera
	local cf = world.world.cf
	task.delay(0.02, function()
		if self.show.dead then return end
		local cframe = currentCamera.CFrame
		CombatFx.Shards(cframe.Position + cframe.LookVector * 11, -cf.LookVector, if self.high then 14 else 7, {
			size = Vector3.new(2.1, 2.7, 0.14), speed = { 34, 62 }, spread = 0.32, jitter = 5.5, spin = 9, g = -6,
			colors = { col, col:Lerp(color3, 0.5), world.world.color }, neon = 0.35, transparency = 0.2,
			life = { 0.35, 0.6 },
			stagger = 0.05,
		})
	end)
	self:ghosts(0.3, 0.05)
	self.wakeOn = true
	self.limbT = nil
	if world.k == 1 then
		self:limbs(9, "LeftFoot")
	elseif world.k == 3 then
		self:limbs(9, "RightFoot")
	else
		self.limbT = nil
	end
end
function class:grab(p)
	self.wakeOn = false
	self.bladeOn = true
	CombatFx.Impact({ pos = p.at, out = Vector3.yAxis, color = self.col, light = color3, k = 0.9 })
end
function class:whoosh1()
	self:spinRing(5)
end
function class:whoosh2()
	self:spinRing(7)
end
function class:spinRing(p: number)
	local position = self.ctx.actor.cf.LowerTorso.Position
	self:ring(position, Vector3.yAxis, 2, p + 2, 0.4, self.col, 0.75)
end
function class:smash(data)
	self.bladeOn = false
	self.wakeOn = true
	local dir, at, color = data.dir, data.at, data.world.color
	local v = 1.9 + 0.5 * data.k
	CombatFx.Impact({
		pos = at,
		out = -dir,
		dir = dir,
		color = color,
		light = color3,
		k = v,
		class = "heavy",
		chip = color3,
	})

	self:ring(at + dir * 0.6, dir, 1.2, 5.5 + data.k, 0.62, color3, 1)
	for i = 1, 4 do
		self:ring(
			at + dir * (i * 6.5 + 3),
			dir,
			0.8,
			5.2 - i * 0.5 + data.k * 0.6,
			0.45,
			if i % 2 == 0 then color3 else color,
			0.9,
			data.stop + i * 0.035
		)
	end
	local cross = dir:Cross(Vector3.yAxis)
	if cross.Magnitude > 0.1 then local _unit = cross.Unit end
	CombatFx.Crescent({
		at = at,
		dir = dir,
		side = Vector3.yAxis,
		roll = 14,
		radius = 4.4,
		span = 150,
		width = 1.5 + 0.3 * data.k,
		color = color,
		light = color3,
		dur = 0.06,
		fade = 0.3,
	})
	CombatFx.Crescent({
		at = at,
		dir = dir,
		side = Vector3.yAxis,
		roll = -52,
		radius = 3.6,
		span = 130,
		width = 1.1,
		color = color,
		light = color3,
		dur = 0.06,
		fade = 0.26,
		delay = 0.03,
	})
	CombatFx.Shards(at, dir, 10 + 3 * data.k, {
		size = Vector3.new(0.34, 0.34, 0.34),
		speed = { 16, 48 },
		spread = 0.55,
		colors = { color, color3, color:Lerp(color3, 0.4) },
		neon = 0.7,
		life = { 0.45, 0.9 },
	})
	self:flash(at, color, 30, 7, 0.45)
end

function class:arrive(p)
	self:color(color:Lerp(self.ctx.dest.color, 0.5))
	self.wakeOn = true
	self:eclipse(p.hold, p.cam, 15, self.ctx.dest.color, 78)
	self:ghosts(0.42, 0.055)
end
function class:catch(p)
	self.wakeOn = false
	self.bladeOn = true
	CombatFx.Impact({ pos = p.at, out = Vector3.yAxis, color = self.col, light = color3, k = 1.6 })
	self:ring(p.at, (Workspace.CurrentCamera.CFrame.Position - p.at).Unit, 0.6, 7.5, 0.6, self.col, 0.9)
	self:flash(p.at, self.col, 22, 4, 0.5)
	task.delay(0.7, function() self.bladeOn = false end)
end

function class:commit()
	self.bladeOn = false
	self.pull.Enabled = true
	self.pull.Rate = 90
	self.pull.Color = ColorSequence.new(self.col, color3)
end
function class:diveCam(p)
	self:eclipse(p.hold, p.cam, 17, self.ctx.dest.color, 78)
end
function class:diveGo(p)
	self.pull.Enabled = false
	self.wakeOn, self.wakeWide = true, true
	self:limbs(0.6, "LeftFoot", "RightFoot")
	self:ghosts(0.42, 0.035)
	local hitD = self.show.tl.hitD
	for i = 0, 2 do
		self:ring(p.at - hitD * (i * 2), hitD, 1, 8 - i, 0.45, if i == 1 then self.col else color3, 0.9, i * 0.04)
	end
	self:flash(p.at, self.col, 24, 5, 0.3)
end
function class:impact(p)
	local dir, at = p.dir, p.at
	self.wakeOn, self.wakeWide = false, false
	CombatFx.Impact({
		pos = at,
		out = -dir,
		dir = dir,
		color = self.col,
		light = color3,
		k = 3,
		class = "heavy",
		chip = color3,
	})
	self:ring(at - dir * 0.5, dir, 1.5, 11, 0.8, color3, 1)
	self:ring(at - dir * 3, dir, 0.8, 7, 0.7, self.col, 0.9, 0.05)
	CombatFx.Crescent({
		at = at,
		dir = dir,
		side = Vector3.yAxis,
		roll = 30,
		radius = 6,
		span = 160,
		width = 2.6,
		color = self.col,
		light = color3,
		dur = 0.07,
		fade = 0.4,
	})
	CombatFx.Crescent({
		at = at,
		dir = dir,
		side = Vector3.yAxis,
		roll = -34,
		radius = 5.4,
		span = 150,
		width = 2,
		color = self.col,
		light = color3,
		dur = 0.07,
		fade = 0.36,
		delay = 0.04,
	})
	CombatFx.Shards(at, -dir, 18, {
		size = Vector3.new(0.45, 0.45, 0.45),
		speed = { 16, 44 },
		spread = 0.7,
		colors = { self.col, color3 },
		neon = 0.6,
		life = { 0.5, 1 },
	})
	self:flash(at - dir * 2, color3, 40, 10, 0.55)
end

function class:slam(p)
	local ss = self.show.tl.SS
	local upVector = ss.UpVector
	local r = p.egg.R
	self:slabs(p.at, upVector, 20, r * 1.1, r * 2.9, 2.5, 1.9, 1.35)
	self:slabs(p.at, upVector, 12, r * 2.8, r * 4.4, 1.2, 1.4, 0.9, 0.06)
	self:ring(p.at + upVector * 0.2, upVector, r, r * 6, 0.7, color3, 1)
	self:ring(p.at + upVector * 0.35, upVector, r * 0.6, r * 4.2, 0.6, self.col, 0.95, 0.06)
	local _, v = self:floor(p.at)
	self.sf:Landing(p.at, v, 3)
	self.sf:groundPuffs(p.at, r * 1.4, 14, v:Lerp(color3, 0.35), 2.6, { v0 = 12, v1 = 19, s1 = 2.6 })
end
function class:rip(p)
	CombatFx.Impact({ pos = p.at, out = -p.dir, color = self.col, light = color3, k = 1.6 })
	CombatFx.Shards(p.at, Vector3.yAxis, 9, {
		size = Vector3.new(0.4, 0.4, 0.4),
		speed = { 10, 26 },
		spread = 0.5,
		colors = { self.col, color3 },
		neon = 0.5,
		life = { 0.5, 0.9 },
	})
	self.bladeOn = true
	self:limbs(0.55, "LeftFoot", "RightFoot")
end
function class:land(p)
	self.bladeOn = false
	local ss = self.show.tl.SS
	local _, col = self:floor(p.at)
	self:slabs(p.at, ss.UpVector, 8, 1.4, 3, 0.7, 0.9, 0.8)
	self:ring(p.at + ss.UpVector * 0.15, ss.UpVector, 0.6, 6.5, 0.42, color3, 0.8)
	self.sf:Landing(p.at, col, 1.8)
	self.slide = { t = 0, from = p.at, to = p.to, col = col }
end

function class:twirl()
	self.bladeOn = true
end
function class:stomp(p)
	self.bladeOn = false
	local ss = self.show.tl.SS
	local egg = self.show.tl.egg
	local upVector = ss.UpVector
	local v = if p.n > 1 then 1.7 else 1
	self:slabs(p.at, upVector, 9 + 3 * p.n, v * 0.9, v * 2.6, v * 0.9, 1.1, v * 0.75)
	self:ring(p.at + upVector * 0.15, upVector, 0.4, v * 6, 0.45, color3, 1)
	self:ring(p.at + upVector * 0.3, upVector, 0.3, v * 14, 0.75, self.col, 0.85, 0.05)
	self:flash(p.at + upVector * 1.5, self.col, v * 18, 5, 0.4)
	CombatFx.Column({
		from = p.at,
		to = p.at + upVector * 9 * v,
		color = self.col,
		light = color3,
		width = v * 1.6,
		life = 0.4,
	})

	local at = p.at
	local position = egg.ground - (egg.ground - p.at).Unit * egg.R * 0.8
	local cross = (position - at).Unit:Cross(upVector)
	local positions = { at }
	for i = 1, 6 do
		positions[i + 1] = at:Lerp(position, i / 7) + cross * random:NextNumber(-0.75, 0.75) * v
	end
	positions[8] = position
	for i = 1, 7 do
		local position2, target = positions[i], positions[i + 1]
		local distance = (target - position2).Magnitude
		local part2 = part(self.folder, newVector3(v * 0.34, 0.1, 0.1), {
			Material = Enum.Material.Neon,
			Color = CombatFx.Toned(self.col, 0.75),
			Transparency = 1,
		})
		local part3 = part(self.folder, newVector3(v * 0.8, 0.08, 0.1), {
			Material = Enum.Material.Slate,
			Color = Color3.fromRGB(16, 12, 26),
			Transparency = 1,
		})
		local cframe = CFrame.lookAt(position2, target, upVector)
		CombatFx.Run(1.5, function(a, b)
			local outc2 = outc(seg(a, (i - 1) * 0.028, (i - 1) * 0.028 + 0.05))
			local remaining = 1 - smooth(seg(b, 0.5, 1))
			local transparency = if outc2 > 0 then 0 else 1
			local transparency2 = if outc2 > 0 then 0 else 1
			part2.Transparency = transparency
			part3.Transparency = transparency2
			part2.Size = newVector3(v * 0.34 * remaining + 0.02, 0.1, math.max(0.05, distance * outc2))
			part3.Size = newVector3(v * 0.8 * remaining + 0.02, 0.08, math.max(0.05, distance * outc2 + 0.15))
			part2.CFrame = cframe * newCFrame(0, 0.07, -distance * outc2 / 2)
			part3.CFrame = cframe * newCFrame(0, 0.04, -distance * outc2 / 2)
		end, function()
			part2:Destroy()
			part3:Destroy()
		end)
	end
	self:slabs(egg.ground, upVector, 10, egg.R * 1, egg.R * 1.7, 0.7, 0.8, 0.62, 0.22)
end
function class:crackStart(p)
	local e = self.show.E
	if not e then return end
	self:stopShafts()
	self.shafts = {}
	local color = self.show:hint()
	local len = #e.seams
	local step = math.max(1, math.floor(len / (self.high and 26 or 12)))
	local shaftHost = part(self.folder, Vector3.new(0.1, 0.1, 0.1), { Transparency = 1, CFrame = newCFrame() })
	self.shaftHost = shaftHost
	for i = 1, len, step do
		local seam = e.seams[i]
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent = shaftHost
		attachment2.Parent = shaftHost
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 1.6
		beam.Segments = 2
		beam.Texture, beam.TextureMode = TEX.Taper, Enum.TextureMode.Stretch
		beam.Color = ColorSequence.new(color3:Lerp(color, 0.25), color)
		beam.Transparency = NS({ { 0, 0.15 }, { 0.35, 0.55 }, { 1, 1 } })
		beam.Width0 = 0
		beam.Width1 = 0
		beam.Parent = shaftHost
		table.insert(self.shafts, {
			s = seam,
			a0 = attachment,
			a1 = attachment2,
			b = beam,
			at = i / len,
			ph = random:NextNumber(0, 6),
			len = random:NextNumber(0.8, 1.35),
		})
	end
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 22
	pointLight.Brightness = 0
	pointLight.Shadows = false
	shaftHost.CFrame = newCFrame(e.pivot.Position + Vector3.yAxis * e.Hs * 0.5)
	pointLight.Parent = shaftHost
	self.coreLight = pointLight
	self.crackLast = p.last or not p.more
end
function class:stopShafts()
	if self.shaftHost then self.shaftHost:Destroy() end
	self.shaftHost, self.shafts, self.coreLight = nil, nil, nil
	self.breathT = nil
end
function class:breath()
	self.breathT = 0
end
function class:refuse()
	local egg = self.show.tl.egg
	local ss = self.show.tl.SS
	local beatCol = self.show:hint()
	self.beatCol = beatCol
	for i = 0, 1 do
		self:ring(egg.ground + ss.UpVector * 0.25, ss.UpVector, egg.R, egg.R * 6.5, 0.9, beatCol, 1, i * 0.62)
		task.delay(i * 0.62, function()
			if not self.show.dead then
				self:flash(egg.ground + Vector3.yAxis * egg.H * 0.5, beatCol, 34, 7, 0.5)
			end
		end)
	end
	self:color(beatCol)
end
function class:burst()
	local egg = self.show.tl.egg
	local ss = self.show.tl.SS
	local _e = self.show.E
	local upVector = ss.UpVector
	local color = self.show:hint()
	self:stopShafts()
	local position = egg.ground + upVector * egg.H * 0.5
	local v = if self.show.tl.ctx.stomps > 1 then 1.5 else 1

	pcall(function()
		self.sf:Burst(position, egg.ground, egg.H, color, select(2, self:floor(egg.ground)), v * 1.5)
	end)
	self:slabs(egg.ground, upVector, 18, egg.R * 0.9, egg.R * 2.8, v * 2.4, 1.8, v * 1.3)
	self:ring(
		position,
		(Workspace.CurrentCamera.CFrame.Position - position).Unit,
		egg.R,
		egg.H * 2.6 * v,
		0.6,
		color3,
		1
	)
	self:ring(egg.ground + upVector * 0.2, upVector, egg.R, egg.R * 8 * v, 0.8, color, 1, 0.04)
	CombatFx.Column({
		from = egg.ground,
		to = egg.ground + upVector * 60,
		color = color,
		light = color3,
		width = egg.R * 1.5 * v,
		life = 0.8,
	})
	CombatFx.Shards(position, Vector3.yAxis, 26, {
		size = Vector3.new(0.6, 0.6, 0.6),
		speed = { 18, 52 },
		spread = 0.85,
		colors = { color, color3, self.col },
		neon = 0.6,
		life = { 0.7, 1.4 },
		jitter = 1.5,
	})
	self:flash(position, color, 46, 11, 0.8)
end

function class:step(dt: number)
	local actor = self.ctx.actor
	local tl = self.show.tl
	local shaft = tl.out.shaft
	local l = tl.L
	if shaft then
		local worldPosition = shaft.Position + shaft.LookVector * l / 2
		local position = shaft.Position - shaft.LookVector * l / 2
		for _, v in ipairs({ self.wakeCore, self.wake }) do
			v.p.CFrame = CFrame.lookAt(position, position + shaft.LookVector)
		end
		self.wakeCore.t.Enabled, self.wake.t.Enabled = self.wakeOn == true, self.wakeOn == true
		local col = self.col
		self.wakeCore.t.Color = ColorSequence.new(color3, col)
		self.wake.t.Color = ColorSequence.new(col:Lerp(color3, 0.2), col)
		local v = if self.wakeWide then 2.2 else 1
		self.wake.a0.Position, self.wake.a1.Position = newVector3(0, v * 0.85, 0), newVector3(0, v * -0.85, 0)

		local a0 = self.blade.a0
		local a1 = self.blade.a1
		local worldPosition2 = worldPosition - shaft.LookVector * 3.8
		a0.WorldPosition = worldPosition
		a1.WorldPosition = worldPosition2
		self.blade.t.Enabled = self.bladeOn == true
		self.blade.t.Color = ColorSequence.new(color3:Lerp(col, 0.35), col)
		self.head.CFrame = newCFrame(worldPosition - shaft.LookVector * 0.5)
		self.pullP.CFrame = newCFrame(worldPosition - shaft.LookVector * 0.6)
		local phase = tl.phase
		local v2
		if self.pull.Enabled then
			v2 = 3.2
		elseif self.wakeOn then
			v2 = 4
		elseif phase == "aim" or phase == "stomp" then
			v2 = 1.4
		else
			v2 = 0.5
		end
		self.headLight.Brightness += (v2 - self.headLight.Brightness) * (1 - math.exp(dt * -8))
		self.headGlow.Color = ColorSequence.new(col)
		self.headGlow.Rate = if v2 > 1 then v2 * 14 else 0
	end
	if self.limbT then
		self.limbT -= dt
		if self.limbT <= 0 then self.limbT = nil end
	end
	for i, v in ipairs(self.limb) do
		local v2 = self.limbT and self.limbOf and self.limbOf[i]
		v.t.Enabled = v2 ~= nil
		if v2 then
			local entry = actor.cf[v2]
			v.p.CFrame = newCFrame(entry.Position)
			v.t.Color = ColorSequence.new(color3, self.col)
		end
	end
	if self.ghostT then
		self.ghostT -= dt
		self.ghostN -= dt
		if self.ghostN <= 0 then
			self.ghostN = self.ghostE

			if self.show.ctx.tier == 1 then
				self.ghostH = ((self.ghostH or 0.55) + 0.085) % 1
				self:ghost(0.3, 0.5, Color3.fromHSV(self.ghostH, 0.8, 1))
			else
				self:ghost(0.24, 0.32)
			end
		end
		if self.ghostT <= 0 then self.ghostT = nil end
	end
	for _, v in ipairs(self.float or {}) do
		v.t += dt
		if v.t > 0 then
			local product = outc(v.t / 0.9) * v.v
			v.p.CFrame = newCFrame(v.at + Vector3.yAxis * (product + sin(v.t * 5 + v.w) * 0.12))
				* CFrame.fromAxisAngle(v.r, v.t * v.w)
		end
	end
	local slide = self.slide
	if slide then
		slide.t += dt
		if slide.t < 0.5 then
			slide.n = (slide.n or 0) - dt
			if slide.n <= 0 then
				slide.n = 0.035
				for _, key in ipairs({ "LeftFoot", "RightFoot" }) do
					local position = actor.cf[key].Position
					self.sf:groundPuffs(position - Vector3.new(0, 0.2, 0), 0.2, 2, slide.col:Lerp(color3, 0.5), 1.1, {
						v0 = 3,
						v1 = 6,
						s1 = 1.5,
					})
				end
				CombatFx.Shards(actor.cf.RightFoot.Position, -tl.SS.LookVector, 2, {
					size = Vector3.new(0.14, 0.14, 0.14),
					speed = { 10, 22 },
					spread = 0.35,
					colors = { self.col, color3 },
					neon = 1,
					life = { 0.2, 0.4 },
				})
			end
		else
			self.slide = nil
		end
	end
	local ecl = self.ecl
	if ecl then
		ecl.t += dt
		local outc2 = outc(ecl.t / 0.7)
		local v = sin(ecl.t * 2.1) * 0.02 + 1
		ecl.disc.Size = UDim2.fromScale(2 / 7 * outc2, 2 / 7 * outc2)
		ecl.g1.Size = UDim2.fromScale(outc2 * v, outc2 * v)
		ecl.g2.Size = UDim2.fromScale(0.66 * outc2 * (2 - v), 0.66 * outc2 * (2 - v))
		ecl.stroke.Thickness = sin(ecl.t * 3) * 1.5 + 7
		ecl.star.Size = UDim2.fromScale(
			0.2 * outc2 * (sin(ecl.t * 5) * 0.1 + 1),
			0.2 * outc2 * (sin(ecl.t * 5) * 0.1 + 1)
		)
		for i, ray in ipairs(ecl.rays) do
			ray.Rotation += dt * (i % 2 == 0 and 3 or -2.2)
			ray.BackgroundTransparency = 1 - outc2 * (sin(ecl.t * 1.7 + i) * 0.25 + 0.75)
		end
	end
	if self.shafts and self.show.E then
		local e = self.show.E
		local crackU = tl.crackU or 0
		if self.breathT then self.breathT += dt end

		local remaining = if self.breathT then 1 - 0.94 * smooth(self.breathT / 0.16) else 1
		local cframe = e:EggCF()
		for _, shaft2 in ipairs(self.shafts) do
			local v = shaft2.at * 0.6
			local smoothed = smooth(seg(crackU, v, shaft2.at * 0.6 + 0.25))
			local product = cframe * shaft2.s.loc
			local worldVector = cframe:VectorToWorldSpace(shaft2.s.n)
			local v2 = sin(self.show.real * 21 + shaft2.ph) * 0.18 + 1
			local product2 = (0.08 + 0.3 * crackU) * smoothed * v2 * remaining * e.s
			shaft2.a0.WorldPosition = product - worldVector * 0.2
			shaft2.a1.WorldPosition = product
				+ worldVector * (1.5 + 7 * crackU) * shaft2.len * smoothed * (0.4 + 0.6 * remaining)
			shaft2.b.Width0, shaft2.b.Width1 = product2 * 0.5, product2 * 2.6
		end
		self.coreLight.Brightness = (1 + 7 * crackU) * remaining * (sin(self.show.real * 17) * 0.15 + 1)

		local product = 0.059341194567807204
			* crackU
			* crackU
			* (if self.breathT then math.max(0, 1 - self.breathT / 0.1) else 1)
		local real = self.show.real
		e.tilt = CFrame.Angles(sin(real * 47) * product, sin(real * 31) * product * 0.6, cos(real * 53) * product)
		e.swell = if self.breathT then -0.05 * smooth(self.breathT / 0.2) else 0.1 * crackU * crackU
		self.chipN = (self.chipN or 0) - dt
		if self.chipN <= 0 and crackU > 0.1 and not self.breathT then
			self.chipN = 0.16 - 0.1 * crackU
			local seam = e.seams[random:NextInteger(1, #e.seams)]
			local seamWorld, v = e:SeamWorld(seam)
			CombatFx.Shards(seamWorld, v, 2, {
				size = Vector3.new(0.3, 0.3, 0.3),
				speed = { 6, 16 },
				spread = 0.4,
				colors = { e.shellCol, color3 },
				neon = 0.2,
				life = { 0.4, 0.8 },
			})
			self.sf:Leak(seamWorld, v, e.shellCol, 1.4)
		end
	end
end
function class:destroy()
	if self.ecl then self.ecl.p:Destroy() end
	self:stopShafts()
	pcall(self.sf.Destroy, self.sf)
end

return require(parent:WaitForChild("HuntFx2"))(class)