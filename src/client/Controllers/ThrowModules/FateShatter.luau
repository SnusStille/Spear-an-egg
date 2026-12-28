local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local SecretConfig = require(Shared:WaitForChild("SecretConfig"))

local FateShatter = {}
FateShatter.__index = FateShatter

local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = fromRGB(214, 236, 255)
local color2 = fromRGB(176, 226, 255)

local list = {
	{ frag = 2, burst = 12, rings = 1, light = 2, speed = 1 },
	{ frag = 3, burst = 20, rings = 1, light = 3, speed = 1.15 },
	{ frag = 3, burst = 30, rings = 2, light = 4, speed = 1.3 },
	{ frag = 4, burst = 44, rings = 2, light = 5, speed = 1.45 },
	{ frag = 5, burst = 60, rings = 3, light = 6, speed = 1.6 },
	{ frag = 5, burst = 56, rings = 3, light = 6, speed = 1.6 },
}

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end

local function part(parent, items)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.TopSurface = Enum.SurfaceType.Smooth
	part2.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part2[k] = item
	end
	part2.Parent = parent
	return part2
end

local function styleOf(kind: string?)
	if kind == SecretConfig.RarityId then return 6, white, black, true end
	local rarity = kind and PetConfig.GetRarity(kind)
	if not rarity then return 1, white, color, false end

	if kind == "Mythic" then return 5, fromRGB(170, 90, 255), fromRGB(120, 240, 255), false end
	return math.clamp(rarity.Order or 1, 1, 5), rarity.Color, rarity.Color:Lerp(white, 0.55), false
end
FateShatter.StyleOf = styleOf

function FateShatter.New(parent, unit: number, options)
	options = options or {}
	local self = setmetatable({}, FateShatter)
	local fateShatter = Instance.new("Folder")
	fateShatter.Name = "FateShatter"
	fateShatter.Parent = parent
	self.folder = fateShatter
	self.unit = unit
	self.radius = (options.radius or 1.85) * unit
	self.t = 0
	self.spin = 0
	self.build = 0
	self.flash = 0
	self.centre = Vector3.zero

	local core = part(fateShatter, { Name = "FateCore", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	self.core = core
	self.coreAtt = Instance.new("Attachment")
	self.coreAtt.Parent = core
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color2
	pointLight.Range = math.min(unit * 6, 60)
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = core
	self.light = pointLight
	local shell = part(fateShatter, {
		Name = "FateMotes",
		Transparency = 1,
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * self.radius * 2.4,
	})
	self.shell = shell
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Speed = NumberRange.new(self.radius * 0.9, self.radius * 1.4)
	particleEmitter.Lifetime = NumberRange.new(0.7, 0.95)
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, unit * 0.07),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Color = ColorSequence.new(white, color2)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Rate = 0
	particleEmitter.Parent = shell
	self.motes = particleEmitter

	self.shards = {}
	local count = options.count or 7
	local y = unit * 0.36
	local x = y * 0.34
	for i = 1, count do
		local part2 = part(fateShatter, {
			Name = "Shard",
			Size = Vector3.new(x, y, x),
			Material = Enum.Material.Glass,
			Color = color,
			Transparency = 1,
			Reflectance = 0.25,
		})
		local inner = part(fateShatter, {
			Name = "ShardCore",
			Size = Vector3.new(x * 0.45, y * 0.62, x * 0.45),
			Material = Enum.Material.Neon,
			Color = color2,
			Transparency = 1,
		})
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, y * 0.35, 0)
		attachment.Parent = part2
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0, -y * 0.35, 0)
		attachment2.Parent = part2
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Lifetime = 0.22
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Color = ColorSequence.new(white, color2)
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.FaceCamera = true
		trail.Enabled = false
		trail.Parent = part2
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment2
		beam.Attachment1 = self.coreAtt
		beam.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		beam.TextureSpeed = 2.5
		beam.TextureLength = unit * 0.5
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Width0 = unit * 0.05
		beam.Width1 = unit * 0.02
		beam.Color = ColorSequence.new(white, color2)
		beam.Transparency = NumberSequence.new(1)
		beam.Parent = part2
		table.insert(self.shards, {
			part = part2, inner = inner, trail = trail, beam = beam, a0 = attachment,
			phase = (i - 1) / count * math.pi * 2, dir = if i % 2 == 0 then -1 else 1,
			tilt = if i % 2 == 0 then math.rad(24) else math.rad(-18), roll =
				if i % 2 == 0 then math.rad(-12) else math.rad(16),
			rmul = if i % 2 == 0 then 1.08 else 0.94, self = i * 1.7 % 3 + 1,
		})
	end

	self.links = {}
	for i, shard in ipairs(self.shards) do
		local shard2 = self.shards[i % count + 1]
		local beam = Instance.new("Beam")
		beam.Attachment0 = shard.a0
		beam.Attachment1 = shard2.a0
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Width0 = unit * 0.025
		beam.Width1 = unit * 0.025
		beam.Color = ColorSequence.new(white)
		beam.Transparency = NumberSequence.new(1)
		beam.Parent = shard.part
		table.insert(self.links, beam)
	end
	self.linkK = 0
	return self
end

function FateShatter:Update(amount: number, centre: Vector3, build: number)
	if self.dead then return end
	self.t += amount
	self.build = build
	self.centre = centre
	self.spin += amount * (build * 4.4 * build + 0.55)
	self.flash = math.max(0, self.flash - amount * 3)
	self.linkK = math.max(0, self.linkK - amount / 0.9)
	local v = self.t / 0.7
	local smoothed = smooth(v)
	self.core.CFrame = CFrame.new(centre)
	self.shell.CFrame = CFrame.new(centre)
	self.motes.Rate = build * 40 * build
	local v2 = math.sin(self.t * (build * 10 + 4)) * 0.5 + 0.5
	self.light.Brightness = (build * 2.2 + 0.3) * smoothed * (v2 * 0.3 + 0.7) + self.flash * 3
	local product = self.radius * (1 - build * 0.2)
	local value = 1 - 0.75 * smooth((build - 0.3) / 0.45) * smoothed
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, value),
		NumberSequenceKeypoint.new(1, math.min(1, value + 0.25)),
	})
	local numberSequence2 = NumberSequence.new(1 - 0.8 * self.linkK)
	for i, shard in ipairs(self.shards) do
		local angle = shard.phase + self.spin * shard.dir
		local position = CFrame.Angles(shard.tilt, 0, shard.roll) * Vector3.new(math.cos(angle), 0, math.sin(angle))
		local y = math.sin(self.t * 1.6 + shard.phase) * self.unit * 0.08
		local position2 = centre + position * product * shard.rmul + Vector3.new(0, y, 0)

		local cframe = CFrame.lookAt(position2, centre)
			* CFrame.Angles(math.rad(-90), 0, 0)
			* CFrame.Angles(0, self.t * shard.self, 0)
		local lastSc = build * 0.15 * v2 + 1 + 0.35 * self.flash
		shard.part.CFrame = cframe
		shard.inner.CFrame = cframe
		shard.part.Transparency = 1 - 0.82 * smoothed
		shard.inner.Transparency = 1 - (build * 0.4 + 0.55) * smoothed
		shard.inner.Color = color2:Lerp(white, math.min(1, self.flash + build * 0.3))
		if lastSc ~= shard.lastSc then
			shard.lastSc = lastSc
			shard.inner.Size = Vector3.new(
				self.unit * 0.36 * 0.34 * 0.45,
				self.unit * 0.36 * 0.62,
				self.unit * 0.36 * 0.34 * 0.45
			)
				* lastSc
		end
		shard.trail.Enabled = build > 0.25 and smoothed > 0.9
		shard.beam.Transparency = numberSequence
		self.links[i].Transparency = numberSequence2
	end
end

function FateShatter:Pulse()
	if self.dead then return end
	self.flash = 1
	self.spin += 0.6
end

function FateShatter:Constellation()
	if self.dead then return end
	self.linkK = 1
	local part2 = part(self.folder, {
		Name = "FateRing", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = color2, Transparency = 0.6,
		Size = Vector3.new(0.05, self.radius * 1.5, self.radius * 1.5), CFrame = CFrame.new(self.centre)
			* CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part2, TweenInfo.new(0.9, Enum.EasingStyle.Quart), {
		Size = Vector3.new(0.05, self.radius * 2.3, self.radius * 2.3),
		Transparency = 1,
	}):Play()
	Debris:AddItem(part2, 1)
end

function FateShatter:Shatter(p: string?)
	if self.dead then return end
	self.dead = true
	local key, v, v2, v3 = styleOf(p)
	local item = list[key]
	local centre = self.centre
	local unit = self.unit
	local list2 = {}
	local random = Random.new()
	for i, shard in ipairs(self.shards) do
		local position = shard.part.Position
		local difference = position - centre
		local unit2 = if difference.Magnitude > 0.001 then difference.Unit else Vector3.yAxis
		for j = 1, item.frag do
			local x = unit * random:NextNumber(0.06, 0.13)
			local color = if v3 then (if (i + j) % 2 == 0 then white else black) elseif j == 1 then v2 else v
			local part2 = part(self.folder, {
				Name = "Fragment", Size = Vector3.new(x, x * 1.8, x * 0.7), Material =
					if v3 and color == black then Enum.Material.SmoothPlastic else Enum.Material.Neon,
				Color = color,
				CFrame = CFrame.new(position)
					* CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6)),
			})
			local vel = (
				unit2
				+ Vector3.new(random:NextNumber(-0.5, 0.5), random:NextNumber(-0.3, 0.6), random:NextNumber(-0.5, 0.5))
			).Unit
				* unit
				* random:NextNumber(2.2, 3.6)
				* item.speed
			table.insert(list2, {
				part = part2,
				vel = vel,
				spin = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9)),
			})
		end
		shard.part:Destroy()
		shard.inner:Destroy()
	end

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	if v3 then
		particleEmitter.Color = ColorSequence.new(white, Color3.fromRGB(150, 150, 160))
	else
		particleEmitter.Color = ColorSequence.new(v2, v)
	end
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Speed = NumberRange.new(unit * 1.5, unit * 3.4 * item.speed)
	particleEmitter.Drag = 3
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Lifetime = NumberRange.new(0.6, 1.2)
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, unit * 0.16),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.RotSpeed = NumberRange.new(-200, 200)
	particleEmitter.Rate = 0
	particleEmitter.Parent = self.coreAtt
	particleEmitter:Emit(item.burst)

	for i = 1, item.rings do
		task.delay((i - 1) * 0.09, function()
			if not self.folder.Parent then return end
			local part2 = part(self.folder, {
				Name = "ShatterRing", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon,
				Color = if v3 then (if i % 2 == 0 then black else white) elseif i == 1 then v2 else v, Transparency = 0.15,
				Size = Vector3.new(0.08, self.radius * 0.8, self.radius * 0.8), CFrame = CFrame.new(centre)
					* CFrame.Angles(i * 0.35, 0, math.pi / 2 + i * 0.25),
			})
			TweenService:Create(part2, TweenInfo.new(i * 0.12 + 0.7, Enum.EasingStyle.Quart), {
				Size = Vector3.new(0.02, self.radius * (i + 3.2), self.radius * (i + 3.2)),
				Transparency = 1,
			}):Play()
			Debris:AddItem(part2, 1)
		end)
	end
	self.light.Color = if v3 then white else v
	self.light.Brightness = item.light
	TweenService:Create(self.light, TweenInfo.new(1.1), { Brightness = 0 }):Play()
	self.motes.Rate = 0
	for _, link in ipairs(self.links) do
		link:Destroy()
	end

	local startTime = os.clock()
	local heartbeatConnection
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local elapsed = os.clock() - startTime
		if elapsed > 1.3 or not self.folder.Parent then
			heartbeatConnection:Disconnect()
			if self.folder.Parent then self.folder:Destroy() end
			return
		end
		for _, item in ipairs(list2) do
			item.vel *= 1 - 2.2 * dt
			local position = item.part.Position + item.vel * dt
			item.part.CFrame = CFrame.new(position)
				* item.part.CFrame.Rotation
				* CFrame.Angles(item.spin.X * dt, item.spin.Y * dt, item.spin.Z * dt)
			local part2 = item.part
			local v = (elapsed - 0.45) / 0.8
			part2.Transparency = smooth(v)
		end
	end)
end

function FateShatter:Destroy()
	self.dead = true
	if self.folder.Parent then self.folder:Destroy() end
end

return FateShatter