local HeroPedestal = {}
HeroPedestal.__index = HeroPedestal

local fromRGB = Color3.fromRGB

local legendaries = {
	Legendary = {
		stone = fromRGB(232, 222, 198), stone2 = fromRGB(206, 192, 160), base = fromRGB(150, 132, 104), mat = Enum.Material.Limestone,
		trim = fromRGB(255, 196, 72), trimMat = Enum.Material.Metal, inlay = fromRGB(255, 214, 120), inlayT = 0.35,
		glow = fromRGB(255, 206, 110), glow2 = fromRGB(255, 244, 210),
		frags = 8,
		assemble = 0.95,
		energy = 14,
	},
	Mythic = {
		stone = fromRGB(70, 64, 92), stone2 = fromRGB(52, 48, 72), base = fromRGB(36, 32, 52), mat = Enum.Material.Slate,
		trim = fromRGB(150, 90, 255), trimMat = Enum.Material.Neon, inlay = fromRGB(110, 236, 255), inlayT = 0.3,
		glow = fromRGB(150, 100, 255), glow2 = fromRGB(120, 240, 255),
		frags = 16,
		assemble = 1.25,
		energy = 26,
	},
}

local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function backOut(value)
	value = math.clamp(value, 0, 1)

	return 1 + 2.4 * (value - 1) ^ 3 + 1.4 * (value - 1) ^ 2
end

local function part(parent, items)
	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.TopSurface = Enum.SurfaceType.Smooth
	part2.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part2[k] = item
	end
	part2.Parent = parent
	return part2
end

local function disc(heroPedestal, position: Vector3, p: number, x: number, state)
	state.Shape = Enum.PartType.Cylinder
	state.Size = Vector3.new(x, p * 2, p * 2)
	local part2 = part(heroPedestal, state)
	return part2, CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
end

function HeroPedestal.Build(parent, top: Vector3, radius: number, value: string?)
	local legendary = legendaries[value or ""] or legendaries.Legendary
	local isMythic = value == "Mythic"
	local self = setmetatable({}, HeroPedestal)
	local heroPedestal = Instance.new("Folder")
	heroPedestal.Name = "HeroPedestal"
	heroPedestal.Parent = parent
	self.folder = heroPedestal
	self.radius = radius
	self.top = top
	self.t = 0
	self.dur = legendary.assemble
	self.items = {}
	self.frags = {}

	local function add(part2, target: CFrame, delay: number, drop: number, transp: number?)
		part2.CFrame = target * CFrame.new(-drop, 0, 0)
		part2.Transparency = 1
		table.insert(self.items, { part = part2, target = target, delay = delay, drop = drop, transp = transp or 0 })
	end

	local y = top.Y
	local x = math.max(1.2, radius * 0.07)
	local part2, target = disc(heroPedestal, Vector3.new(top.X, y - x / 2, top.Z), radius, x, {
		Material = legendary.mat,
		Color = legendary.stone,
		CastShadow = false,
	})
	local x2 = x * 0.38
	local part3, target2 = disc(heroPedestal, Vector3.new(top.X, y - x - x2 / 2, top.Z), radius * 1.025, x2, {
		Material = legendary.trimMat,
		Color = legendary.trim,
		Reflectance = if isMythic then 0 else 0.12,
		CastShadow = false,
	})
	local x3 = x * 1.5
	local part4, target3 = disc(heroPedestal, Vector3.new(top.X, y - x - x2 - x3 / 2, top.Z), radius * 0.9, x3, {
		Material = legendary.mat,
		Color = legendary.stone2,
		CastShadow = false,
	})
	local x4 = x * 1.7
	local v = if isMythic then x * 1.6 else 0
	local part5, target4 = disc(
		heroPedestal,
		Vector3.new(top.X, y - x - x2 - x3 - v - x4 / 2, top.Z),
		radius * 0.7,
		x4,
		{ Material = legendary.mat, Color = legendary.base, CastShadow = false }
	)
	local part6, target5 = disc(
		heroPedestal,
		Vector3.new(top.X, y - x - x2 - x3 - v - x4 - x * 0.6, top.Z),
		radius * 0.46,
		x * 1.2,
		{ Material = legendary.mat, Color = legendary.base:Lerp(Color3.new(0, 0, 0), 0.2), CastShadow = false }
	)
	add(part6, target5, 0, radius * 0.5)
	add(part5, target4, 0.06, radius * 0.45)
	add(part4, target3, 0.14, radius * 0.4)
	add(part3, target2, 0.2, radius * 0.35)
	add(part2, target, 0.26, radius * 0.32)

	local clamped = math.clamp(math.floor(2 * math.pi * radius / 3.2), 14, 48)
	for i = 1, clamped do
		local angle = (i - 0.5) / clamped * math.pi * 2
		local flag = i % 2 == 0
		local y2 = if flag then x * 0.9 else x * 0.55
		local x5 = 2 * math.pi * radius / clamped * 0.62
		local vector3 = Vector3.new(
			top.X + math.cos(angle) * radius * 0.97,
			y + y2 / 2 - 0.05,
			top.Z + math.sin(angle) * radius * 0.97
		)
		local part7 = part(heroPedestal, {
			Size = Vector3.new(x5, y2, x * 0.7),
			Material = legendary.mat,
			Color = if flag then legendary.stone2 else legendary.stone,
			CastShadow = false,
			TopSurface = Enum.SurfaceType.Studs,
		})
		add(
			part7,
			CFrame.lookAt(vector3, Vector3.new(top.X, vector3.Y, top.Z)) * CFrame.Angles(0, math.rad(90), 0),
			i / clamped * 0.25 + 0.3,
			radius * 0.25
		)
	end

	local inlays = {}
	local count = math.clamp(math.floor(radius * 0.9), 10, 28)
	for i = 1, count do
		local angle = (i - 1) / count * math.pi * 2
		local v2 = if i % 3 == 0 then 1.6 else 0.9
		local vector3 = Vector3.new(
			top.X + math.cos(angle) * radius * 0.8,
			y + 0.02,
			top.Z + math.sin(angle) * radius * 0.8
		)
		local part7 = part(heroPedestal, {
			Size = Vector3.new(0.35, 0.06, v2 * math.max(1, radius / 12)),
			Material = Enum.Material.Neon,
			Color = legendary.inlay,
			CastShadow = false,
		})
		add(
			part7,
			CFrame.lookAt(vector3, Vector3.new(top.X, vector3.Y, top.Z)) * CFrame.Angles(0, math.rad(90), 0),
			i / count * 0.2 + 0.55,
			0.05,
			legendary.inlayT
		)
		table.insert(inlays, part7)
	end
	for i = 0, 3 do
		local angle = i * math.pi / 2 + math.rad(45)
		local vector3 = Vector3.new(
			top.X + math.cos(angle) * radius * 0.86,
			y + 0.02,
			top.Z + math.sin(angle) * radius * 0.86
		)
		local part7 = part(heroPedestal, {
			Size = Vector3.new(0.35, 0.06, radius * 0.18),
			Material = Enum.Material.Neon,
			Color = legendary.inlay,
			CastShadow = false,
		})
		add(part7, CFrame.lookAt(vector3, Vector3.new(top.X, vector3.Y, top.Z)), 0.6, 0.05, legendary.inlayT + 0.1)
		table.insert(inlays, part7)
	end
	self.inlays = inlays
	self.inlayT = legendary.inlayT

	local band, target6 = disc(heroPedestal, Vector3.new(top.X, y - x - x2 * 0.5, top.Z), radius * 1.04, x2 * 0.3, {
		Material = Enum.Material.Neon,
		Color = legendary.glow,
		CastShadow = false,
	})
	add(band, target6, 0.45, 0.2, 0.45)
	self.band = band

	local random = Random.new()
	for i = 1, legendary.frags do
		local sum = i / legendary.frags * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local r = radius * random:NextNumber(1.06, if isMythic then 1.32 else 1.18)
		local y2 = y - x * random:NextNumber(1.2, if isMythic then 5 else 3.4)
		local y3 = radius * random:NextNumber(0.035, 0.07)
		local part7 = part(heroPedestal, {
			Size = Vector3.new(y3 * 1.4, y3, y3 * 1.1),
			Material = legendary.mat,
			Color = if i % 3 == 0 then legendary.trim else legendary.stone2,
			CastShadow = false,
		})
		if isMythic and i % 2 == 0 then
			part7.Material = Enum.Material.Neon
			part7.Color = if i % 4 == 0 then legendary.glow2 else legendary.glow
		end
		part7.Transparency = 1
		table.insert(self.frags, {
			part = part7,
			a = sum,
			r = r,
			y = y2,
			spin = random:NextNumber(-0.6, 0.6),
			bob = random:NextNumber(0, 6),
			delay = 0.35 + 0.4 * (i / legendary.frags),
			rot = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6)),
			transp = if part7.Material == Enum.Material.Neon then 0.25 else 0,
		})
	end

	local part7 = part(heroPedestal, {
		Size = Vector3.new(radius * 1.2, 0.2, radius * 1.2),
		Transparency = 1,
		CFrame = CFrame.new(top - Vector3.new(0, x * (isMythic and 7 or 5), 0)),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = legendary.glow
	pointLight.Range = math.min(radius * 1.4, 60)
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = part7
	self.light = pointLight
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(legendary.glow2, legendary.glow)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4, radius * 0.03),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new(0.2)
	particleEmitter.Lifetime = NumberRange.new(1.4, 2.4)
	particleEmitter.Speed = NumberRange.new(radius * 0.06, radius * 0.14)
	particleEmitter.SpreadAngle = Vector2.new(25, 25)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Shape = Enum.ParticleEmitterShape.Box
	particleEmitter.Rate = 0
	particleEmitter.Parent = part7
	self.motes = particleEmitter
	self.energy = legendary.energy
	self.mythic = isMythic
	self:Update(0)
	return self
end

function HeroPedestal:Update(dt: number)
	self.t += dt
	local t = self.t
	local dur = self.dur
	for _, item in ipairs(self.items) do
		local clamped = math.clamp((t - item.delay * dur) / (dur * 0.55), 0, 1)
		if clamped < 1 or not item.settled then
			local backOut2 = backOut(clamped)
			item.part.CFrame = CFrame.new(0, -item.drop * (1 - backOut2), 0)
				* item.target
				* CFrame.Angles((1 - backOut2) * 0.25, 0, 0)
			item.part.Transparency = item.transp + (1 - item.transp) * (1 - smooth(clamped * 1.6))
			if clamped >= 1 then item.settled = true end
		end
	end
	local top = self.top
	for _, frag in ipairs(self.frags) do
		local smoothed = smooth((t - frag.delay * dur) / (dur * 0.6))
		local angle = frag.a + t * 0.12 * (self.mythic and 1.4 or 1)
		local product = frag.r * (1 + 1.4 * (1 - smoothed))
		local y = frag.y - (1 - smoothed) * self.radius * 0.4 + math.sin(t * 1.3 + frag.bob) * self.radius * 0.025
		frag.part.CFrame = CFrame.new(top.X + math.cos(angle) * product, y, top.Z + math.sin(angle) * product)
			* frag.rot
			* CFrame.Angles(t * frag.spin, t * frag.spin * 0.7, 0)
		frag.part.Transparency = frag.transp + (1 - frag.transp) * (1 - smoothed)
	end
	local smoothed = smooth((t - dur * 0.7) / 0.5)
	local v = math.sin(t * 1.8) * 0.5 + 0.5
	self.light.Brightness = smoothed * (v * 0.35 + 0.6) * (self.mythic and 1.2 or 0.9)
	self.motes.Rate = smoothed * self.energy
	if self.band.Parent and smoothed > 0 then self.band.Transparency = (1 - v) * 0.25 + 0.45 end
	if smoothed > 0 then
		for i, inlay in ipairs(self.inlays) do
			inlay.Transparency = self.inlayT + (math.sin(t * 2.2 + i * 0.6) * 0.5 + 0.5) * 0.25
		end
	end
end

function HeroPedestal:Destroy()
	self.folder:Destroy()
end

return HeroPedestal