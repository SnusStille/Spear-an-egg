local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GiantEggConfig = require(Shared:WaitForChild("GiantEggConfig"))
local EggStrikeProfiles = require(Shared:WaitForChild("EggStrikeProfiles"))
local FxKit = require(Shared:WaitForChild("FxKit"))
local CombatFx = require(script.Parent.Parent:WaitForChild("ThrowModules"):WaitForChild("CombatFx"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local Egg = {}
Egg.__index = Egg
local function flat(pc)
	local vector3 = newVector3(pc.X, 0, pc.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
function Egg.new(world: string, parent, formId: string?)
	local prof = EggStrikeProfiles[world]
	local scale = GiantEggConfig.Height / prof.H
	local self = setmetatable({
		world = world,
		prof = prof,
		s = scale,
		share = 1,
		gap = 0,
		gapV = 0,
		tilt = Vector3.zero,
		vel = Vector3.zero,
		bob = 0,
		bobV = 0,
		flash = 0,
		t = 0,
		lift = 0,
		pieces = {},
		gone = 0,
		loose = {},
		awake = 1,
	}, Egg)
	local giantEgg = Instance.new("Folder")
	giantEgg.Name = "GiantEgg"
	giantEgg.Parent = parent
	self.folder = giantEgg
	local shell = ReplicatedStorage.EggStrikeAssets[world]:Clone()
	shell.Name = "Shell"
	local form = GiantEggConfig.Forms[formId or "Standard"] or GiantEggConfig.Forms.Standard
	shell.WorldPivot = CFrame.identity
	shell:ScaleTo(scale)
	self.base = newCFrame(GiantEggConfig.Center)
		* (CFrame.lookAt(Vector3.zero, Vector3.zAxis) * CFrame.lookAt(Vector3.zero, flat(prof.Pc)):Inverse()).Rotation
	local vector3 = newVector3(0, GiantEggConfig.Height * 0.45, 0)
	local rings = {}
	for _, part in ipairs(shell:GetChildren()) do
		if part:IsA("BasePart") then
			local cframe = part.CFrame
			local core = { p = part, loc = cframe, out = (cframe.Position - vector3).Unit, kids = {}, name = part.Name }
			for _, part2 in ipairs(part:GetDescendants()) do
				if part2:IsA("BasePart") then
					table.insert(core.kids, { p = part2, rel = cframe:ToObjectSpace(part2.CFrame) })
				end
			end
			for _, part2 in ipairs(part:GetDescendants()) do
				if part2:IsA("BasePart") then
					part2.Anchored = true
					part2.CanCollide = false
					part2.CanQuery = false
					part2.CanTouch = false
					part2.CastShadow = false
				end
			end
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = true
			part.CanTouch = false
			part.CastShadow = true
			if form.color then
				local ring = part.Name:sub(1, 4) == "Ring"
				part.Color = part.Color:Lerp(form.color, if ring then 0.85 else 0.32)
				if ring then part.Material = Enum.Material.Neon end
			end
			table.insert(self.pieces, core)
			if part.Name == "Core" then
				self.core = core
				self.core0 = part.Color
			elseif part.Name == "Chip" or part.Name:sub(1, 4) == "Ring" then
				table.insert(rings, core)
			end
		end
	end
	table.sort(
		rings,
		function(a, b)
			return (a.name == "Chip" and 0 or 1) * 100 + #a.name + a.loc.Position.Y * -0.01 < (b.name == "Chip" and 0 or 1) * 100 + #b.name + b.loc.Position.Y * -0.01
		end
	)
	self.rings = rings
	local piece = rings[2] or self.pieces[1]
	self.shell = EggStrikeProfiles.ColorAt(prof, prof.Pc)
	self.color = form.color or GiantEggConfig.Glow[world] or FxKit.Vivid(piece.p.Color, 0.62)
	self.light = FxKit.Light(self.color, 0.6)
	shell.Parent = giantEgg
	self.model = shell
	local highlight = Instance.new("Highlight")
	local light = self.light
	local occluded = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = white
	highlight.FillTransparency = 1
	highlight.OutlineColor = light
	highlight.OutlineTransparency = 1
	highlight.DepthMode = occluded
	highlight.Adornee = shell
	highlight.Parent = giantEgg
	self.hl = highlight

	local maxValue = 0
	for _, value in ipairs(prof.Prof) do
		maxValue = math.max(maxValue, value)
	end
	self.R = maxValue * scale
	local hull = Instance.new("Part")
	local cylinder = Enum.PartType.Cylinder
	hull.Name = "Hull"
	hull.Shape = cylinder
	hull.Anchored = true
	hull.Transparency = 1
	hull.CanQuery = false
	hull.CanTouch = false
	hull.Size = newVector3(GiantEggConfig.Height * 0.8, self.R * 1.72, self.R * 1.72)
	hull.CFrame = newCFrame(GiantEggConfig.Center + Vector3.yAxis * GiantEggConfig.Height * 0.4)
		* CFrame.Angles(0, 0, math.rad(90))
	hull.CanCollide = false
	hull.Parent = giantEgg
	self.hull = hull
	self.ray = RaycastParams.new()
	self.ray.FilterType = Enum.RaycastFilterType.Include
	self.ray.FilterDescendantsInstances = { shell }
	local light2 = Instance.new("Part")
	light2.Name = "Light"
	light2.Anchored = true
	light2.Transparency = 1
	light2.CanCollide = false
	light2.CanQuery = false
	light2.CanTouch = false
	light2.Size = Vector3.one
	light2.CFrame = newCFrame(GiantEggConfig.Center + Vector3.yAxis * GiantEggConfig.Height * 0.45)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = self.light
	pointLight.Range = 40
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = light2
	light2.Parent = giantEgg
	self.lamp = pointLight
	self:_place()
	return self
end

function Egg:Radius(y: number)
	local prof = self.prof.Prof
	local v = math.clamp(y / GiantEggConfig.Height, 0, 1) * (#prof - 1) + 1
	local rounded = math.floor(v)
	local index = math.min(#prof, rounded + 1)
	return (prof[rounded] + (prof[index] - prof[rounded]) * (v - rounded)) * self.s
end

function Egg:Surface(vector: Vector3, y: number, p: number)
	local center = GiantEggConfig.Center
	local cross = vector:Cross(Vector3.yAxis)
	local origin = newVector3(center.X, y, center.Z) + vector * (self.R + 8) + cross * p
	local raycastResult = Workspace:Raycast(origin, -vector * (self.R + 7), self.ray)
	if raycastResult then return raycastResult.Position, raycastResult.Normal end
	local radius = self:Radius(y - center.Y)
	return
		newVector3(center.X, y, center.Z) + vector * math.sqrt(math.max(1, radius * radius - p * p)) + cross * p,
		vector
end
function Egg:_place()
	local list = {}
	local list2 = {}
	local now = self.base
	if self.lift ~= 0 or self.spin then
		now = newCFrame(0, self.lift, 0) * now * CFrame.Angles(0, self.spin or 0, 0)
	end
	local magnitude = self.tilt.Magnitude
	if magnitude > 0.0001 then
		now = newCFrame(now.Position)
			* CFrame.fromAxisAngle(Vector3.yAxis:Cross(self.tilt).Unit, magnitude)
			* now.Rotation
	end
	now *= newCFrame(0, self.bob, 0)
	self.now = now
	for _, piece in ipairs(self.pieces) do
		if not piece.off then
			local product = now * (piece.loc + (if piece == self.core then Vector3.zero else piece.out * self.gap))
			table.insert(list, piece.p)
			table.insert(list2, product)
			for _, kid in ipairs(piece.kids) do
				table.insert(list, kid.p)
				table.insert(list2, product * kid.rel)
			end
		end
	end
	Workspace:BulkMoveTo(list, list2, Enum.BulkMoveMode.FireCFrameChanged)
end

function Egg:Hit(vector: Vector3, p: number, value: number?)
	self.vel += newVector3(-vector.X, 0, -vector.Z) * 0.42 * p
	if self.vel.Magnitude > 1.5 then self.vel = self.vel.Unit * 1.5 end
	self.bobV += p * 2.2
	self.flash = math.min(1, self.flash + (value or 0.3))
	self.awake = 1.2
end
function Egg:_fly(r, unit: Vector3, p: number, life: number)
	r.off = true
	r.p.CanQuery = false
	table.insert(self.loose, {
		r = r,
		cf = r.p.CFrame,
		v = unit * p + Vector3.yAxis * p * 0.55,
		w = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9,
		t = 0,
		life = life,
	})
end

function Egg:Chip()
	self.gone += 1
	local ring = self.rings[self.gone]
	if not ring or ring.off then return nil end
	local product = self.now * ring.loc
	local worldVector = self.now:VectorToWorldSpace(ring.out)
	local unit = (worldVector + Vector3.new(0, 0.15, 0)).Unit
	self:_fly(ring, unit, 26, 1.5)
	CombatFx.Shards(product.Position, unit, 14, {
		colors = { self.shell, self.shell:Lerp(white, 0.4), self.color },
		size = Vector3.new(1, 0.5, 0.8),
		speed = { 16, 40 },
		spread = 0.5,
		life = { 0.6, 1.1 },
		neon = 0.15,
		floor = GiantEggConfig.Center.Y + 0.1,
		jitter = 2,
	})
	FxKit.Burst(self.folder, newCFrame(product.Position + unit * 2), {
		{ "flash", 1, { s = 2.4 } },
		{ "spark", 16, { s = 2 } },
		{ "puff", 8, { s = 1.6, c = self.shell } },
	}, { c = self.color, l = self.light, life = 1.6 })
	return product.Position
end
function Egg:Update(amount: number, p: number)
	self.t += amount
	self.share += (p - self.share) * math.min(1, amount * 8)
	local remaining = 1 - self.share

	while self.gone < #self.rings and remaining > 0.1 + 0.78 * self.gone / math.max(1, #self.rings) do
		local position = self:Chip()
		if position and self.onChip then self.onChip(position) end
	end
	local sum = 0.05 + 0.5 * remaining + (self.pre or 0) * 0.8
	self.gapV += ((sum - self.gap) * 160 - self.gapV * 14) * amount
	self.gap += self.gapV * amount
	self.vel += (-self.tilt * 300 - self.vel * 9) * amount
	self.tilt += self.vel * amount
	self.bobV += (-self.bob * 340 - self.bobV * 13) * amount
	self.bob += self.bobV * amount
	local sum2 = (if remaining > 0.72 then (remaining - 0.72) * 0.035 else 0) + (self.pre or 0) * 0.03
	if sum2 > 0 then
		self.tilt += newVector3(math.sin(self.t * 61), 0, math.cos(self.t * 53)) * sum2 * 0.3
		self.awake = 0.5
	end
	self.awake -= amount
	if self.awake > 0 or math.abs(self.gapV) > 0.01 or self.lift ~= 0 then self:_place() end
	self.flash *= math.exp(-amount / 0.055)
	local v = math.sin(self.t * (3 + 9 * remaining)) * 0.5 + 0.5
	self.hl.FillTransparency = 1 - math.min(1, self.flash) * 0.72 - (self.pre or 0) * 0.55
	self.hl.FillColor = if self.pre then white:Lerp(self.color, 0.7) else white
	self.lamp.Brightness = 0.4 + 2.2 * remaining * (v * 0.4 + 0.6) + 2 * (self.pre or 0)
	if self.core then
		local alpha = smooth(remaining * 4)
		self.core.p.Material = if alpha > 0.08 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		self.core.p.Color = self.core0:Lerp(CombatFx.Toned(self.color, 0.2 + 0.3 * alpha * (v * 0.4 + 0.6)), alpha)
	end
	self:_loose(amount)
end
function Egg:_loose(amount: number)
	for i = #self.loose, 1, -1 do
		local entry = self.loose[i]
		entry.t += amount
		entry.v += Vector3.new(0, -78, 0) * amount
		local position = entry.cf.Position + entry.v * amount
		if position.Y < GiantEggConfig.Center.Y + 1 and entry.v.Y < 0 then
			position = newVector3(position.X, GiantEggConfig.Center.Y + 1, position.Z)
			entry.v = newVector3(entry.v.X * 0.45, -entry.v.Y * 0.28, entry.v.Z * 0.45)
			entry.w *= 0.4
		end
		entry.cf = newCFrame(position)
			* CFrame.Angles(entry.w.X * amount, entry.w.Y * amount, entry.w.Z * amount)
			* entry.cf.Rotation
		entry.r.p.CFrame = entry.cf
		local localTransparencyModifier = smooth((entry.t - entry.life + 0.4) / 0.4)
		entry.r.p.LocalTransparencyModifier = localTransparencyModifier
		for _, kid in ipairs(entry.r.kids) do
			kid.p.CFrame = entry.cf * kid.rel
			kid.p.LocalTransparencyModifier = localTransparencyModifier
		end
		if entry.t >= entry.life then
			table.remove(self.loose, i)
			entry.r.p:Destroy()
		end
	end
end

function Egg:Fall(p: number)
	self.lift = (1 - p ^ 1.55) * 250
	self.spin = (1 - p) * 2.4
	if not self.trail then
		local trail = FxKit.Host(self.folder, self.base, (newVector3(self.R * 1.5, 1, self.R * 1.5)))
		self.trail = trail
		FxKit.Emit(trail, "fire", {
			c = self.color,
			l = self.light,
			rate = 40,
			s = 5,
			shape = "Box",
			spread = Vector2.new(20, 20),
			sp = 2,
		})
		FxKit.Emit(trail, "smoke", {
			c = Color3.fromRGB(70, 64, 78),
			rate = 22,
			s = 3.4,
			shape = "Box",
			spread = Vector2.new(25, 25),
		})
		FxKit.Emit(trail, "streak", {
			c = self.color,
			l = self.light,
			rate = 30,
			s = 4,
			shape = "Box",
			spread = Vector2.new(6, 6),
		})
		self.mark = FxKit.Flat(self.folder, {
			cf = newCFrame(GiantEggConfig.Center + Vector3.new(0, 0.2, 0)),
			tex = FxKit.T.ring,
			c = self.light,
			b = 2.4,
			size = 4,
			a = 0,
		})
		self.shade = FxKit.Flat(self.folder, {
			cf = newCFrame(GiantEggConfig.Center + Vector3.new(0, 0.12, 0)),
			tex = FxKit.T.glow,
			c = Color3.new(0, 0, 0),
			le = 0,
			b = 0,
			size = 10,
			a = 0,
		})
	end
	self:_place()
	self.trail.CFrame = newCFrame(self.now.Position + Vector3.new(0, 4, 0))
	self.mark:Set({ size = self.R * (6 - p * 3.4), a = p * 0.75 + 0.25, spin = p * 3 })
	self.shade:Set({ size = self.R * (p * 1.8 + 1), a = p * 0.75 })
end
function Egg:Land()
	self.lift, self.spin = 0, nil
	if self.trail then
		for _, emitter in ipairs(self.trail:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then emitter.Enabled = false end
		end
		local trail = self.trail
		task.delay(1.6, function() trail:Destroy() end)
		self.trail = nil
		self.mark:Destroy()
		self.shade:Destroy()
	end
	self.hull.CanCollide = true
	self.bobV, self.awake = -9, 2
	self:_place()
end
function Egg:LandFx()
	local center = GiantEggConfig.Center
	local cframe = newCFrame(center + Vector3.new(0, 0.25, 0))
	FxKit.Shock(self.folder, cframe, { c = self.light, r0 = 6, r = 46, dur = 0.7, b = 3 })
	FxKit.Shock(self.folder, cframe, { c = white, r0 = 4, r = 30, dur = 0.45, b = 3 })
	FxKit.Crack(self.folder, cframe, { c = self.color, r = 20, hold = 7, fade = 2, b = 3 })
	FxKit.Burst(self.folder, cframe, {
		{ "puff", 46, { s = 5, sp = 3.2, c = Color3.fromRGB(196, 178, 150), spread = Vector2.new(80, 80) } },
		{ "rock", 26, { s = 2.6, sp = 1.8, c = Color3.fromRGB(132, 98, 70) } },
		{ "flash", 1, { s = 6 } },
	}, { c = self.color, l = self.light, size = newVector3(self.R * 2, 1, self.R * 2) })
	CombatFx.Shards(center + Vector3.new(0, 1.5, 0), Vector3.yAxis, 26, {
		colors = { Color3.fromRGB(116, 84, 58), Color3.fromRGB(92, 158, 66) },
		size = Vector3.new(1.3, 1, 1.3),
		speed = { 26, 60 },
		spread = 0.6,
		life = { 0.8, 1.5 },
		neon = 0,
		floor = center.Y + 0.1,
		jitter = self.R,
	})
end
function Egg:Burst()
	local position = self.now.Position + Vector3.yAxis * GiantEggConfig.Height * 0.45
	self.hull.CanCollide = false
	self.pre = 0
	for _, piece in ipairs(self.pieces) do
		if not piece.off then
			if piece == self.core then
				piece.off = true
				piece.p.Transparency = 1
				for _, kid in ipairs(piece.kids) do
					kid.p.Transparency = 1
				end
			else
				self:_fly(
					piece,
					(self.now:VectorToWorldSpace(piece.out) + Vector3.new(0, 0.12, 0)).Unit,
					34 + 22 * math.random(),
					1.7 + 0.5 * math.random()
				)
			end
		end
	end
	self.hl.Enabled = false
	local cframe = newCFrame(GiantEggConfig.Center + Vector3.new(0, 0.25, 0))

	FxKit.Pillar(self.folder, GiantEggConfig.Center, {
		c = self.color,
		l = self.color:Lerp(white, 0.25),
		h = 120,
		w = 20,
		dur = 1,
		b = 0.5,
		layers = { { "smokey", 1, 1, 1.4, 0.55 }, { "flow", 0.62, 3, 2, 0.3 } },
	})
	for i = 1, 3 do
		task.delay((i - 1) * 0.07, function()
			if self.folder.Parent then
				FxKit.Shock(self.folder, cframe + Vector3.yAxis * (i * 0.05), {
					c = if i == 2 then self.light else self.color,
					r0 = 5,
					r = i * 14 + 34,
					dur = i * 0.1 + 0.6,
					b = 1.7,
				})
			end
		end)
	end
	FxKit.Burst(self.folder, newCFrame(position), {
		{ "flash", 1, { s = 4.5, l = self.color, b = 0.6 } },
		{ "hit", 1, { s = 3.2, l = self.color, c1 = "l" } },
		{ "spark", 70, { s = 3.2, sp = 3 } },
		{ "shard", 46, { s = 3, sp = 2.2, c = self.shell } },
		{ "puff", 26, { s = 4.5, sp = 3, c = self.color:Lerp(self.shell, 0.4) } },
		{ "glint", 16, { s = 2.6, sp = 20 }, 0.15 },
	}, { c = self.color, l = self.light, size = Vector3.new(8, 12, 8), life = 5 })
	CombatFx.Shards(position, Vector3.yAxis, 44, {
		colors = { self.shell, self.shell:Lerp(white, 0.45), self.color, self.light },
		size = Vector3.new(1.5, 0.7, 1.2),
		speed = { 30, 80 },
		spread = 0.85,
		life = { 0.9, 1.7 },
		neon = 0.3,
		floor = GiantEggConfig.Center.Y + 0.1,
		jitter = 6,
	})
	self.lamp.Brightness = 4
	self.lamp.Color = self.color
	self.dead = 0
end

function Egg:Escape(amount: number, p: number, p2: number): boolean
	if self.dead then
		self:_loose(amount)
		return true
	end
	self.hull.CanCollide = false
	if p < 0.6 then
		local v = p / 0.6
		self.lift = math.sin(math.pi * v) * -1.5 * v
		self.tilt = newVector3(math.sin(p * 46), 0, math.cos(p * 39)) * 0.035 * (1 - v * 0.4)
		self.vel = Vector3.zero
		self:Update(amount, p2)
		return false
	end
	if not self.away then
		self.away = true
		self.tilt, self.vel = Vector3.zero, Vector3.zero
		local cframe = newCFrame(GiantEggConfig.Center + Vector3.new(0, 0.25, 0))
		FxKit.Shock(self.folder, cframe, { c = self.light, r0 = 5, r = 34, dur = 0.55, b = 2.6 })
		FxKit.Burst(self.folder, cframe, {
			{ "puff", 30, { s = 4, sp = 2.6, c = Color3.fromRGB(196, 178, 150), spread = Vector2.new(80, 80) } },
		}, { c = self.color, l = self.light })
		local trail = FxKit.Host(self.folder, self.base, (newVector3(self.R * 1.4, 1, self.R * 1.4)))
		self.trail = trail
		FxKit.Emit(trail, "streak", {
			c = self.color,
			l = self.light,
			rate = 34,
			s = 4,
			shape = "Box",
			spread = Vector2.new(6, 6),
		})
		FxKit.Emit(trail, "smoke", {
			c = Color3.fromRGB(150, 140, 156),
			rate = 20,
			s = 3,
			shape = "Box",
			spread = Vector2.new(25, 25),
		})
	end
	local v = (p - 0.6) / 1.15
	self.lift, self.spin = math.max(0, v) ^ 2.1 * 260, v * 4 * v
	self:_place()
	if self.trail then self.trail.CFrame = newCFrame(self.now.Position + Vector3.new(0, 2, 0)) end
	self:_loose(amount)
	if v >= 1 then
		self.dead = 0
		self.hl.Enabled = false
		self.lamp.Brightness = 0
		self.model:Destroy()
		for _, emitter in ipairs(self.trail:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then emitter.Enabled = false end
		end
	else
		self.lamp.Brightness *= math.exp(-amount * 3)
	end
	return self.dead ~= nil
end
function Egg:After(amount: number)
	self.dead += amount
	self.lamp.Brightness = math.exp(-self.dead * 3) * 4
	self:_loose(amount)
end
function Egg:SetHidden(hidden: boolean)
	if hidden == self.hidden then return end
	self.hidden = hidden
	self.folder.Parent = if hidden then nil else self.home or self.folder.Parent
end
function Egg:Destroy()
	self.folder:Destroy()
end
return Egg