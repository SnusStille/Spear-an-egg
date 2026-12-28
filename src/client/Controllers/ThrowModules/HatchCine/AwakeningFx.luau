local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local VisualMutation = require(Shared:WaitForChild("VisualMutation"))
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))

local AwakeningFx = {}

local SPARK, SMOKE = DivineFx.SPARK, DivineFx.SMOKE

AwakeningFx.SHAFT = "rbxassetid://112127736032554"

local Creature = {}
Creature.__index = Creature
AwakeningFx.Creature = Creature

function Creature.new(hatch, feet: CFrame, folder)
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	local model = pets and type(hatch.Model) == "string" and pets:FindFirstChild(hatch.Model)
	if not model or not model:IsA("Model") then return nil end
	local self = setmetatable({ hatch = hatch, folder = folder, f = -1, tracks = {} }, Creature)
	local clone = model:Clone()
	for _, part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	self.model = clone
	self.base = clone:GetScale()
	local _, size = clone:GetBoundingBox()
	self.h0, self.r0 = size.Y, math.max(size.X, size.Z) * 0.5
	local footprintRadius = clone:GetAttribute("FootprintRadius")
	if type(footprintRadius) == "number" and footprintRadius > 0 then
		self.r0 = math.min(self.r0, footprintRadius * 1.05)
	end
	self.feet = feet
	clone:PivotTo(feet)
	self:SetScale(0.02)
	self.shown = false
	clone.Parent = folder
	local animationController = clone:FindFirstChildOfClass("AnimationController")
	local animator = animationController and animationController:FindFirstChildOfClass("Animator")
	if animationController and not animator then
		animator = Instance.new("Animator")
		animator.Parent = animationController
	end
	local animations = clone:FindFirstChild("Animations")
	if animator and animations then
		for _, childName in ipairs({ "Idle", "Hatch", "Special" }) do
			local animation = animations:FindFirstChild(childName)
			if animation and animation:IsA("Animation") then
				local success, result = pcall(animator.LoadAnimation, animator, animation)
				if success and result then
					if childName == "Idle" then
						result.Priority = Enum.AnimationPriority.Idle
					else
						result.Priority = Enum.AnimationPriority.Action
					end
					result.Looped = childName == "Idle"
					self.tracks[childName] = result
				end
			end
		end
	end
	return self
end

function Creature:SetScale(scale: number)
	scale = math.max(scale, 0.01)
	if math.abs(scale - self.f) < 0.0005 then return end
	self.f = scale
	self.model:ScaleTo(self.base * scale)
end

function Creature:Show()
	if self.shown then return end
	self.shown = true
	local idle = self.tracks.Idle
	if idle then pcall(function() idle:Play(0.2) end) end
end

function Creature:Play(key: string, timePosition: number?, value: number?, value2: number?)
	local track = self.tracks[key]
	if not track then return end
	pcall(function()
		track:Play(value or 0.15, 1, value2 or 1)
		if timePosition and timePosition > 0 then
			track.TimePosition = math.min(timePosition, math.max(track.Length - 0.05, 0))
		end
	end)
end
function Creature:Stop(key: string, value: number?)
	local track = self.tracks[key]
	if track and track.IsPlaying then pcall(function() track:Stop(value or 0.3) end) end
end

function Creature:Bounds(): (CFrame, Vector3)
	return self.model:GetBoundingBox()
end
function Creature:Height()
	return self.h0 * self.f
end
function Creature:Radius()
	return self.r0 * self.f
end

function Creature:Point(p: number): Vector3
	local bounds, v = self:Bounds()
	local y = bounds.Position.Y - v.Y / 2
	return Vector3.new(bounds.Position.X, y + v.Y * p, bounds.Position.Z)
end
function Creature:Top()
	local bounds, v = self:Bounds()
	return bounds.Position + Vector3.yAxis * (v.Y * 0.42)
end

function Creature:Head()
	local foundPart
	local y = -math.huge
	if not self.headPart then
		for _, part in ipairs(self.model:GetDescendants()) do
			if part:IsA("BasePart") and part.Name:lower():find("head") then
				self.headPart = part
				break
			end
		end

		self.headPart = self.headPart or false
	end
	if self.headPart then return self.headPart.Position end
	for _, part in ipairs(self.model:GetChildren()) do
		if part:IsA("BasePart") and y < part.Position.Y then
			foundPart = part
			y = part.Position.Y
		end
	end
	return if foundPart then foundPart.Position else self:Point(0.9)
end

function Creature:ApplyVisual(p: string)
	if self.visTried then return end
	self.visTried = true
	self.vis = "loading"
	task.spawn(function()
		local success, result = pcall(VisualMutation.Apply, self.model, self.hatch.PetId, p)
		if self.dead then return end
		if success and result then
			self.vis = "static"
			local success2, result2 = pcall(VisualMutation.SetHero, self.model, self.hatch.PetId, true)
			if success2 and result2 and not self.dead then self.vis = "hero" end
		else
			self.vis = "fallback"
		end
	end)
end

function Creature:Destroy()
	self.dead = true
	for _, track in pairs(self.tracks) do
		pcall(function() track:Stop(0) end)
	end
	if self.model then
		pcall(function() VisualMutation.Remove(self.model) end)
		self.model:Destroy()
	end
end

local Sky = {}
Sky.__index = Sky
AwakeningFx.Sky = Sky

function Sky.new(folder, position: Vector3, options)
	options = options or {}
	local palette = options.palette
	local self = setmetatable(
		{ folder = folder, C = position, lite = options.lite, P = palette, reduced = options.reduced },
		Sky
	)
	local awakeningGrade = Instance.new("ColorCorrectionEffect")
	awakeningGrade.Name = "AwakeningGrade"
	awakeningGrade.Parent = Workspace.CurrentCamera
	self.cc = awakeningGrade

	local clearAir = options.clearAir
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if clearAir and clearAir.Enabled and atmosphere then
		self.atm = atmosphere
		self.atm0 = { Density = atmosphere.Density, Haze = atmosphere.Haze, Glare = atmosphere.Glare }
		self.atm1 = {
			Density = atmosphere.Density * clearAir.Density,
			Haze = atmosphere.Haze * clearAir.Haze,
			Glare = atmosphere.Glare * clearAir.Glare,
		}
	end
	self.air = 0

	local riftHeight = options.riftHeight or 640
	self.riftAt = position + Vector3.yAxis * riftHeight
	local axis = options.axis or Vector3.xAxis
	local fwd = options.fwd or Vector3.zAxis
	local riftHost = DivineFx.part(folder, {
		Name = "AwkRift",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(self.riftAt),
	})
	self.riftHost = riftHost
	local attachments = {}
	local random = Random.new(7)
	for i = 0, 8 do
		local attachment = Instance.new("Attachment")
		local sin = math.sin(math.pi * i / 8)
		attachment.Position = axis * (i * 70 + -280)
			+ fwd * (random:NextNumber(-34, 34) * sin)
			+ Vector3.yAxis * (random:NextNumber(-14, 14) * sin)
		attachment.Parent = riftHost
		attachments[i] = attachment
	end
	local part = DivineFx.part(folder, { Name = "AwkRiftGlow", Transparency = 1, Size = Vector3.new(420, 8, 110) })
	part.CFrame = CFrame.fromMatrix(self.riftAt + Vector3.new(0, 14, 0), axis, Vector3.yAxis)
	self.riftGlowE = DivineFx.emitter(part, {
		Texture = SMOKE, Color = ColorSequence.new(palette.Hot, palette.Gold), LightEmission = 1, LightInfluence = 0, Brightness = 1.6,
		Size = DivineFx.nseq({ 0, 70, 1, 130 }), Transparency = DivineFx.nseq({ 0, 1, 0.3, 0.62, 0.7, 0.7, 1, 1 }),
		Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(0, 4), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-10, 10),
		LockedToPart = true,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
	self.rift = {}
	for i = 1, 8 do
		local v = math.sin(math.pi * (i - 0.5) / 8) * 0.55 + 0.45
		for _, v2 in ipairs({ { w = v * 70, c = palette.Gold, z = 0 }, { w = v * 18, c = palette.Hot, z = 0.1 } }) do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = attachments[i - 1], attachments[i]
			beam.FaceCamera = true
			beam.Segments = 12
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Color = ColorSequence.new(v2.c)
			beam.ZOffset = v2.z
			beam.Transparency = NumberSequence.new(1)
			local w, w2 = v2.w, v2.w
			beam.Width0 = w
			beam.Width1 = w2
			beam.Parent = riftHost
			table.insert(self.rift, { beam = beam, w = v2.w })
		end
	end
	self.rays = {}
	local part2 = DivineFx.part(folder, {
		Name = "AwkRayBase",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	for _ = 1, if options.lite then 4 else 7 do
		local attachment = Instance.new("Attachment")
		attachment.Position = axis * random:NextNumber(-200, 200) - Vector3.new(0, 10, 0)
		attachment.Parent = riftHost
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(random:NextNumber(-90, 90), 0, random:NextNumber(-90, 90))
		attachment2.Parent = part2
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.Segments = 16
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new(palette.Hot, palette.Gold)
		beam.Transparency = NumberSequence.new(1)
		beam.Texture, beam.TextureMode, beam.TextureLength = "rbxassetid://112127736032554", Enum.TextureMode.Stretch, 1
		beam.Width0 = 20
		beam.Width1 = 110
		beam.Parent = riftHost
		table.insert(self.rays, beam)
	end
	return self
end

function Sky:Step(options, _)
	local cc = self.cc
	local flash, vivid, white = options.flash or 0, options.vivid or 0, options.white or 0
	cc.Brightness = 0.02 * vivid + 0.2 * flash + 0.35 * white
	cc.Contrast = 0.08 * vivid + 0.06 * flash - 0.2 * white
	cc.Saturation = 0.22 * vivid - 0.5 * white
	local tintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 246, 236), vivid)
	if options.tint and (options.tintK or 0) > 0 then
		tintColor = tintColor:Lerp(options.tint, options.tintK)
	end
	cc.TintColor = tintColor

	local air = options.air or 0
	if self.atm and math.abs(air - self.air) > 0.002 then
		self.air = air
		for k, v in pairs(self.atm0) do
			pcall(function() self.atm[k] = v + (self.atm1[k] - v) * air end)
		end
	end
	local rift = options.rift or 0
	if rift ~= self.lastRift then
		self.lastRift = rift
		for _, v in ipairs(self.rift) do
			v.beam.Enabled = rift > 0.01
			v.beam.Transparency = NumberSequence.new(1 - rift * 0.92)
			v.beam.Width0, v.beam.Width1 = v.w * (0.25 + 0.75 * rift), v.w * (0.25 + 0.75 * rift)
		end
	end
	if rift > 0.05 and not self.riftGlowOn then
		self.riftGlowOn = true
		self.riftGlowE:Emit(if self.lite then 6 else 12)
	end
	self.riftGlowE.Rate = if rift > 0.05 then (self.lite and 5 or 10) * rift else 0
	local rays = options.rays or 0
	if rays ~= self.lastRays then
		self.lastRays = rays
		for _, ray in ipairs(self.rays) do
			ray.Enabled = rays > 0.01
			ray.Transparency = DivineFx.nseq({ 0, 1 - 0.55 * rays, 0.6, 1 - 0.25 * rays, 1, 1 })
		end
	end
end

function Sky:Destroy()
	if self.cc then
		self.cc:Destroy()
		self.cc = nil
	end
	if self.atm and self.atm0 then
		for k, v in pairs(self.atm0) do
			pcall(function() self.atm[k] = v end)
		end
		self.atm = nil
	end
end

local Bolts = {}
Bolts.__index = Bolts
AwakeningFx.Bolts = Bolts

function Bolts.new(p, p2, flag: boolean)
	local self = setmetatable({ list = {}, rng = Random.new(), P = p2 }, Bolts)
	local host = DivineFx.part(p, { Name = "AwkBolts", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	self.host = host
	local function pool(kind: string, count: number, p: number, p3: number)
		for _ = 1, count do
			local b = DivineFx.bolt(host, 14, p, p3, p2.Hot, p2.Gold)
			local base = {}
			for i = 1, b.segs do
				base[i] = { b.coreB[i].Width0, b.coreB[i].Width1, b.glowB[i].Width0, b.glowB[i].Width1 }
			end
			table.insert(self.list, {
				kind = kind,
				b = b,
				base = base,
				t0 = -1,
				dur = 0,
				p0 = Vector3.zero,
				p1 = Vector3.zero,
				jag = 0.08,
				last = -1,
			})
		end
	end
	pool("small", 3, 0.45, 2.4)
	pool("mid", if flag then 5 else 8, 3, 12)
	pool("big", if flag then 3 else 4, 7, 26)
	return self
end

function Bolts:Strike(t0: number, kind: string, p0: Vector3, p1: Vector3, dur: number, jag: number?, color: Color3?)
	for _, item in ipairs(self.list) do
		if item.kind == kind and t0 >= item.t0 + item.dur then
			item.t0 = t0
			item.dur = dur
			item.p0 = p0
			item.p1 = p1
			item.jag = jag or 0.08
			item.last = -1
			local colorSequence = ColorSequence.new(color or self.P.Gold)
			for i = 1, item.b.segs do
				item.b.glowB[i].Color = colorSequence
			end
			return item
		end
	end
	return nil
end

local mids = { small = { 0.006, 0.025 }, mid = { 0.011, 0.045 }, big = { 0.017, 0.07 } }
local function fitToCamera(item, position: Vector3)
	local b = item.b
	local mid = mids[item.kind] or mids.mid
	for i = 1, b.segs do
		local distance = (b.atts[i - 1].WorldPosition - position).Magnitude
		local distance2 = (b.atts[i].WorldPosition - position).Magnitude
		local remaining = 1 - (i - 1) * 0.35 / math.max(1, b.segs - 1)
		b.coreB[i].Width0, b.coreB[i].Width1 = distance * mid[1] * remaining, distance2 * mid[1] * remaining
		b.glowB[i].Width0, b.glowB[i].Width1 = distance * mid[2] * remaining, distance2 * mid[2] * remaining
	end
end

function Bolts:Step(dt: number)
	local currentCamera = Workspace.CurrentCamera
	local position = if currentCamera then currentCamera.CFrame.Position else Vector3.zero
	for _, item in ipairs(self.list) do
		local difference = dt - item.t0
		if difference >= 0 and difference < item.dur then
			local last = math.floor(difference / math.max(0.09, item.dur / 3))
			local v
			if difference < 0.05 then
				v = 1
			else
				v = math.clamp(1 - (difference - 0.05) / (item.dur - 0.05), 0, 1) ^ 0.7
			end
			if last ~= item.last then
				item.last = last
				item.b:set(item.p0, item.p1, self.rng, item.jag, v)
			elseif item.b.on then
				local numberSequence = NumberSequence.new(1 - v)
				local numberSequence2 = NumberSequence.new(1 - v * 0.6)
				for i = 1, item.b.segs do
					item.b.coreB[i].Transparency = numberSequence
					item.b.glowB[i].Transparency = numberSequence2
				end
			end
			if item.b.on then fitToCamera(item, position) end
		elseif item.b.on then
			item.b:hide()
		end
	end
end

function Bolts:Clear()
	for _, item in ipairs(self.list) do
		item.t0 = -100
		item.b:hide()
	end
end

local Ground = {}
Ground.__index = Ground
AwakeningFx.Ground = Ground

function Ground.new(folder, position: Vector3, p, options)
	options = options or {}
	local self = setmetatable(
		{ folder = folder, C = position, P = p, lite = options.lite, rng = Random.new(), rings = {} },
		Ground
	)
	local material = options.material or Enum.Material.Plastic
	local color = options.color or Color3.fromRGB(170, 150, 130)
	self.material = material
	self.color = color
	for _ = 1, if options.lite then 6 else 10 do
		local h = DivineFx.hoop(folder, {
			name = "AwkWave",
			flat = true,
			color = p.Gold,
			core = p.Hot,
			glow = 3.2,
			segments = 24,
		})
		table.insert(self.rings, { h = h, t0 = -100, dur = 0 })
	end
	self.debris = DivineFx.debris(position.Y)
	self.dustHost = DivineFx.part(folder, {
		Name = "AwkDust",
		Transparency = 1,
		Size = Vector3.new(4, 2, 4),
		CFrame = CFrame.new(position),
	})
	self.dust = DivineFx.emitter(self.dustHost, {
		Texture = SMOKE, Color = ColorSequence.new(self.color:Lerp(Color3.new(1, 1, 1), 0.55)), LightEmission = 0, LightInfluence = 0.9,

		Size = DivineFx.nseq({ 0, 6, 1, 20 }), Transparency = DivineFx.nseq({ 0, 0.4, 0.6, 0.65, 1, 1 }),
		Lifetime = NumberRange.new(1, 1.8), Speed = NumberRange.new(30, 60), Drag = 2.6,
		RotSpeed = NumberRange.new(-30, 30), Rotation = NumberRange.new(0, 360),
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
	})

	self.sparkHost = DivineFx.part(folder, {
		Name = "AwkFeetSparks",
		Transparency = 1,
		Size = Vector3.new(4, 2, 4),
		CFrame = CFrame.new(position),
	})
	self.sparks = DivineFx.emitter(self.sparkHost, {
		Texture = SPARK, Color = ColorSequence.new(p.Hot), LightEmission = 1, LightInfluence = 0, Brightness = 3,
		Size = DivineFx.nseq({ 0, 3, 0.6, 2, 1, 0 }), Lifetime = NumberRange.new(0.8, 1.5), Speed = NumberRange.new(40, 110), Drag = 1.4, Acceleration = Vector3.new(0, -60, 0),
		SpreadAngle = Vector2.new(35, 35),
		Shape = Enum.ParticleEmitterShape.Cylinder, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
	})
	return self
end

function Ground:Ring(
	t0: number,
	cf: CFrame,
	r0: number,
	r1: number,
	dur: number,
	w0: number,
	w1: number,
	p: number,
	color: Color3
)
	for _, ring in ipairs(self.rings) do
		if t0 >= ring.t0 + ring.dur then
			ring.t0 = t0
			ring.dur = dur
			ring.cf = cf
			ring.r0 = r0
			ring.r1 = r1
			ring.w0 = w0
			ring.w1 = w1
			ring.a = p
			if ring.color ~= color then
				ring.color = color
				local colorSequence = ColorSequence.new(color)
				for _, beam in ipairs(ring.h.layers[1].beams) do
					beam.Color = colorSequence
				end
			end
			return
		end
	end
end

function Ground:Hit(t0: number, p: number, p2: number, color: Color3)
	local cframe = CFrame.new(self.C + Vector3.new(0, 0.6, 0))
	self:Ring(t0, cframe, p * 0.9, p * (p2 * 0.25 + 2.2), p2 * 0.08 + 0.75, p2 * 0.9 + 1.5, 0.4, 0.95, color)
	self:Ring(
		t0 + 0.07,
		cframe,
		p * 0.7,
		p * (p2 * 0.35 + 3.2),
		p2 * 0.1 + 1.1,
		p2 * 0.5 + 0.8,
		0.2,
		0.7,
		color:Lerp(Color3.new(1, 1, 1), 0.4)
	)
	self.dustHost.Size = Vector3.new(p * 2, 2, p * 2)
	self.dustHost.CFrame = CFrame.new(self.C + Vector3.yAxis)
	self.dust.Size = DivineFx.nseq({ 0, p * 0.1 + 3, 1, p * 0.35 + 8 })
	self.dust.Speed = NumberRange.new(p * 0.6 + 14, p * 1.1 + 28)
	self.dust:Emit(math.floor((self.lite and 8 or 16) + p2 * 3))
	self.sparkHost.Size = Vector3.new(p * 1.6, 2, p * 1.6)
	self.sparkHost.CFrame = CFrame.new(self.C + Vector3.yAxis)
	self.sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	self.sparks.Size = DivineFx.nseq({ 0, p * 0.03 + 2, 0.6, p * 0.02 + 1.5, 1, 0 })
	self.sparks.Speed = NumberRange.new(p * 0.4 + 30, p * 0.9 + 80)
	self.sparks:Emit(if self.lite then 14 else 30)
	local count = (self.lite and 3 or 6) + p2
	for _ = 1, count do
		local rng = self.rng
		local angle = rng:NextNumber(0, 2 * math.pi)
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local x = rng:NextNumber(0.6, 1.4) * (p2 * 0.7 + 1.2)
		local part = DivineFx.part(self.folder, {
			Name = "AwkDebris", Size = Vector3.new(x, x * rng:NextNumber(0.5, 1), x), Material = self.material, Color = self.color,
			CFrame = CFrame.new(self.C + vector3 * p * rng:NextNumber(0.9, 1.15) + Vector3.yAxis * x),
		})
		self.debris:add(
			part,
			vector3 * rng:NextNumber(20, 45) * (p2 * 0.25 + 0.7)
				+ Vector3.yAxis * rng:NextNumber(30, 60) * (p2 * 0.2 + 0.7),
			2.2,
			60
		)
	end
end

function Ground:Step(p: number, p2: number)
	for _, ring in ipairs(self.rings) do
		local difference = p - ring.t0
		if difference >= 0 and difference < ring.dur then
			local ratio = difference / ring.dur
			local remaining = 1 - (1 - ratio) ^ 3
			ring.h:set(
				ring.cf,
				ring.r0 + (ring.r1 - ring.r0) * remaining,
				ring.w0 + (ring.w1 - ring.w0) * ratio,
				ring.a * (1 - ratio) ^ 1.2
			)
		elseif ring.h.alpha > 0 then
			ring.h:hide()
		end
	end
	self.debris:step(p2)
end

function Ground:Clear()
	for _, ring in ipairs(self.rings) do
		ring.t0 = -100
		ring.h:hide()
	end
	self.debris:destroy()
	self.dust:Clear()
	self.sparks:Clear()
end

function Ground:Destroy()
	self:Clear()
	for _, ring in ipairs(self.rings) do
		ring.h:destroy()
	end
end

local ImpactFrame = {}
ImpactFrame.__index = ImpactFrame
AwakeningFx.ImpactFrame = ImpactFrame

function ImpactFrame.new(parent, adornees)
	local self = setmetatable({ hl = {}, on = false }, ImpactFrame)
	local card = DivineFx.part(parent, { Name = "AwkImpactCard", Transparency = 1, Size = Vector3.new(40, 40, 0.05) })
	local colour = Instance.new("SurfaceGui")
	colour.Name = "Colour"
	colour.Face = Enum.NormalId.Back
	colour.LightInfluence = 0
	colour.Brightness = 1
	colour.CanvasSize = Vector2.new(64, 64)
	colour.Enabled = false
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Parent = frame
	frame.Parent = colour
	colour.Parent = card
	self.card = card
	self.sg = colour
	self.fill = frame
	self.grad = uiGradient
	for _, adornee in ipairs(adornees) do
		if adornee then
			local awkSilhouette = Instance.new("Highlight")
			awkSilhouette.Name = "AwkSilhouette"
			awkSilhouette.Adornee = adornee
			awkSilhouette.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			awkSilhouette.FillColor = Color3.fromRGB(8, 6, 14)
			awkSilhouette.OutlineColor = Color3.fromRGB(255, 190, 40)
			awkSilhouette.FillTransparency, awkSilhouette.OutlineTransparency = 0, 0
			awkSilhouette.Enabled = false
			awkSilhouette.Parent = parent
			table.insert(self.hl, awkSilhouette)
		end
	end
	return self
end

function ImpactFrame:Place(camera)
	local cframe = camera.CFrame

	local y = math.tan(math.rad(camera.FieldOfView) / 2) * 1.2 * 1.2
	local viewportSize = camera.ViewportSize
	local x = y * (viewportSize.X / math.max(viewportSize.Y, 1)) * 1.1
	self.card.Size = Vector3.new(x, y, 0.02)
	self.card.CFrame = cframe * CFrame.new(0, 0, -0.6)
end

function ImpactFrame:Show(data, color: Color3, color2: Color3)
	self:Place(data)
	self.grad.Color = ColorSequence.new(color, color2)
	self.sg.Enabled = true
	for _, v in ipairs(self.hl) do
		v.Enabled = true
	end
	self.on = true
end

function ImpactFrame:Hide()
	if not self.on then return end
	self.on = false
	self.sg.Enabled = false
	for _, v in ipairs(self.hl) do
		v.Enabled = false
	end
end

local Orbit = {}
Orbit.__index = Orbit
AwakeningFx.Orbit = Orbit

function Orbit.new(p, list)
	local self = setmetatable({ rings = {} }, Orbit)
	for _, item in ipairs(list) do
		local ring = {
			tilt = item.tilt,
			speed = item.speed,
			beads = {},
			color = item.color,
			n = item.n or 36,
			k = item.k or 1,
		}
		for _ = 1, ring.n do
			local bead = DivineFx.part(p, {
				Name = "AwkBead",
				Shape = Enum.PartType.Ball,
				Material = Enum.Material.Neon,
				Color = item.color,
				Transparency = 1,
			})
			bead.CastShadow = false
			table.insert(ring.beads, bead)
		end
		table.insert(self.rings, ring)
	end
	return self
end

function Orbit:Set(position: Vector3, value: number, value2: number, dt: number, p: number)
	local beads = {}
	local cframes = {}
	for _, ring in ipairs(self.rings) do
		local cframe = CFrame.new(position) * ring.tilt
		for i, bead in ipairs(ring.beads) do
			local angle = i / ring.n * math.pi * 2 + dt * ring.speed
			local position2 = cframe
				* Vector3.new(math.cos(angle) * value * ring.k, 0, math.sin(angle) * value * ring.k)
			table.insert(beads, bead)
			table.insert(cframes, CFrame.new(position2))
			local product = p * (math.sin(angle * 3 + dt * 4) * 0.3 + 0.7)
			bead.Size = Vector3.one * product
			bead.Transparency = 1 - value2
		end
	end
	Workspace:BulkMoveTo(beads, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function Orbit:Hide()
	for _, ring in ipairs(self.rings) do
		for _, bead in ipairs(ring.beads) do
			bead.Transparency = 1
		end
	end
end

local Sunburst = {}
Sunburst.__index = Sunburst
AwakeningFx.Sunburst = Sunburst

function Sunburst.new(p, backgroundColors)
	local self = setmetatable({}, Sunburst)
	local host = DivineFx.part(p, { Name = "AwkSunburst", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	local rays = Instance.new("BillboardGui")
	rays.Name = "Rays"
	rays.AlwaysOnTop = false
	rays.LightInfluence = 0
	rays.Brightness = 2
	rays.Size = UDim2.fromScale(100, 100)
	rays.Enabled = false
	rays.Parent = host
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Parent = rays

	for i = 1, 16 do
		local frame2 = Instance.new("Frame")
		frame2.AnchorPoint = Vector2.new(0.5, 1)
		frame2.Position = UDim2.fromScale(0.5, 0.5)
		frame2.Size = UDim2.fromScale(i % 2 * 0.02 + 0.045, 0.5)
		frame2.BorderSizePixel = 0
		frame2.BackgroundColor3 = backgroundColors[(i - 1) % #backgroundColors + 1]
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 0.15),
		})
		uiGradient.Parent = frame2

		local frame3 = Instance.new("Frame")
		frame3.AnchorPoint = Vector2.new(0.5, 0.5)
		frame3.Position = UDim2.fromScale(0.5, 0.5)
		frame3.Size = UDim2.fromScale(1, 1)
		frame3.BackgroundTransparency = 1
		frame3.Rotation = (i - 1) * 22.5
		frame2.Parent = frame3
		frame3.Parent = frame
	end
	self.host = host
	self.bb = rays
	self.spin = frame
	return self
end

function Sunburst:Set(position: Vector3, value: number, value2: number, rotation: number)
	self.bb.Enabled = value2 > 0.01
	if value2 <= 0.01 then return end
	self.host.CFrame = CFrame.new(position)
	self.bb.Size = UDim2.new(value, 0, value, 0)
	self.spin.Rotation = rotation
	for _, child in ipairs(self.spin:GetChildren()) do
		local frame = child:FindFirstChildOfClass("Frame")
		if frame then frame.BackgroundTransparency = 1 - value2 end
	end
end

function AwakeningFx.Ground_(vector3: Vector3, filterDescendantsInstances, value: number?)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(
		vector3 + Vector3.yAxis * (value or 120),
		Vector3.new(0, -(value or 120) * 2, 0),
		raycastParams
	)
	if raycastResult then
		return raycastResult.Position, raycastResult.Material, raycastResult.Instance.Color
	end
	return nil, nil, nil
end

return AwakeningFx