local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local FxKit = require(ReplicatedStorage.Shared:WaitForChild("FxKit"))
local GreatswordAura = require(ReplicatedStorage.Shared:WaitForChild("GreatswordAura"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local fromRGB = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local state = {
	E = { c = fromRGB(142, 50, 255), l = fromRGB(214, 160, 255), d = fromRGB(62, 10, 150), k = fromRGB(12, 5, 24) },
	P = { c = fromRGB(255, 172, 32), l = fromRGB(255, 238, 186), d = fromRGB(214, 110, 8), k = fromRGB(48, 32, 5) },
}
state.F = state.P
local result = fromRGB(40, 37, 58)
local result2 = fromRGB(84, 80, 112)

local dict = { smoke = { 0.6, 0.8 }, hit = { 0, 0 }, dust = { 0, 0 } }

local result3 = fromRGB(30, 23, 50)
local function gloom(p, p2)
	local s = p2.s or 1
	local clone = table.clone(p2)
	local clone2 = table.clone(p2)
	clone.c, clone.s, clone.set = result3, s * 0.5, {
		Transparency = FxKit.seq(0, 0.72, 0.18, 0.42, 0.55, 0.62, 1, 1),
		Acceleration = Vector3.new(0, 1.2, 0),
	}
	clone2.c, clone2.l, clone2.s, clone2.set = fromRGB(74, 40, 140), fromRGB(74, 40, 140), s * 0.42, {
		Transparency = FxKit.seq(0, 0.9, 0.2, 0.78, 1, 1),
		LightEmission = 0.3,
		Brightness = 0.9,
	}
	return { "smoke", math.max(1, math.ceil(p * 0.42)), clone }, { "wisp", math.max(1, math.ceil(p * 0.16)), clone2 }
end
local function Burst(folder, p, list, p2)
	local list2 = table.create(#list)
	for _, item in ipairs(list) do
		local entry = dict[item[1]]
		if item[1] == "puff" then
			local v, v2 = gloom(item[2], item[3])
			table.insert(list2, v)
			table.insert(list2, v2)
		elseif not entry then
			table.insert(list2, item)
		elseif entry[1] > 0 then
			local clone = table.clone(item[3])
			clone.s = (clone.s or 1) * entry[1]
			table.insert(list2, { item[1], math.max(1, math.ceil(item[2] * entry[2])), clone, item[4] })
		end
	end
	if #list2 > 0 then return FxKit.Burst(folder, p, list2, p2) end
	return nil
end
local DuelFx = {}
DuelFx.__index = DuelFx
DuelFx.C = state

local function up(position): CFrame
	return newCFrame(position)
end
local function facing(p: Vector3, p2): CFrame
	local unit = p2.Unit
	local unit2 = unit:Cross(if math.abs(unit.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis).Unit
	return CFrame.fromMatrix(p, unit2, unit, unit2:Cross(unit))
end

function DuelFx.new(folder, p, view)
	local self = setmetatable({
		folder = folder,
		m = p,
		view = view,
		floor = p.stage.Position.Y,
		bits = {},
		ghosts = {},
		rib = {},
		live = true,
		q = FxKit.Q(),
		calm = p.calm or 1,
	}, DuelFx)
	self:_debris()
	self:_ribbons()
	self:_ghosts()
	local duelGrade = Instance.new("ColorCorrectionEffect")
	duelGrade.Name = "DuelGrade"
	duelGrade.Parent = Workspace.CurrentCamera
	self.cc = duelGrade
	self.grade = { b = 0, c = 0, s = 0 }

	self.keys = {}
	for k, colors in pairs({
		E = { fromRGB(206, 190, 255), 2.9, fromRGB(168, 84, 255), 5 },
		P = { fromRGB(255, 236, 214), 0.45, fromRGB(255, 196, 96), 1.8 },
		F = { fromRGB(255, 236, 214), 0.45, fromRGB(255, 196, 96), 1.8 },
	}) do
		local keys = {}
		for i = 1, 2 do
			local part = Instance.new("Part")
			part.Name = "Key" .. k .. i
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 1
			part.Size = Vector3.new(0.1, 0.1, 0.1)
			local pointLight = Instance.new("PointLight")
			pointLight.Shadows = false
			pointLight.Color = colors[i * 2 - 1]
			pointLight.Range = if i == 1 then 12 else 10
			pointLight.Brightness = 0
			pointLight.Parent = part
			part.Parent = folder
			local b = colors[i * 2]
			local rightUpperArm = k ~= "E" and self.m[k].A.parts.RightUpperArm
			if rightUpperArm then
				local color = rightUpperArm.Color
				b *= 1 - math.clamp((color.R * 0.3 + color.G * 0.59 + color.B * 0.11 - 0.6) / 0.35, 0, 1) * 0.6
			end
			keys[i] = { h = part, l = pointLight, b = b }
		end
		self.keys[k] = keys
	end
	return self
end

function DuelFx:_debris()
	local count = if self.q > 0.6 then 46 else 22
	self.pool = {}
	for i = 1, count do
		local chunk = Instance.new("Part")
		chunk.Name = "Chunk"
		chunk.Anchored = true
		chunk.CanCollide = false
		chunk.CanQuery = false
		chunk.CanTouch = false
		chunk.CastShadow = false
		chunk.Material = Enum.Material.SmoothPlastic
		chunk.TopSurface = Enum.SurfaceType.Smooth
		chunk.Transparency = 1
		chunk.CFrame = newCFrame(0, -200, 0)
		chunk.Parent = self.folder
		self.pool[i] = { p = chunk, t = -1 }
	end
	self.pi = 0
end

function DuelFx:chunks(p, options)
	local random = Random.new()
	for _ = 1, math.max(2, math.floor((options.n or 8) * (0.45 + 0.55 * self.q))) do
		self.pi = self.pi % #self.pool + 1
		local entry = self.pool[self.pi]
		local x = (options.size or 1) * random:NextNumber(0.45, 1.35)
		entry.p.Size = newVector3(x, x * random:NextNumber(0.6, 1), x * random:NextNumber(0.7, 1.2))
		entry.s = entry.p.Size
		entry.p.Color = (
			options.color
			or self.stone
			or (if self.roofed ~= false and self.floor > 20 then fromRGB(92, 40, 104) else result)
		):Lerp(
			Color3.new(),
			random:NextNumber(0, 0.35)
		)
		entry.p.Transparency = 0
		entry.x = p
			+ newVector3(random:NextNumber(-1, 1), random:NextNumber(0, 0.8), random:NextNumber(-1, 1))
				* (options.spread or 1)
		entry.v = (options.dir or Vector3.yAxis) * (options.speed or 40) * random:NextNumber(0.45, 1.1)
			+ newVector3(
				random:NextNumber(-1, 1),
				random:NextNumber(0.1, 1) * (options.up or 1),
				random:NextNumber(-1, 1)
			)
				* (options.speed or 40)
				* (options.wide or 0.45)
		entry.r = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		entry.w = newVector3(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9))
		entry.t, entry.life, entry.hit = 0, random:NextNumber(1.1, 1.9), 0
	end
end
function DuelFx:_stepDebris(dt)
	for _, v in ipairs(self.pool) do
		if v.t >= 0 then
			v.t += dt
			v.v += newVector3(0, -95 * dt, 0)
			v.x += v.v * dt
			local v2 = v.s.Y * 0.42
			if
				v.x.Y < self.floor + v2
				and v.v.Y < 0
				and (
					self.roofed == false
					or not (self.floor > 20 and (v.x.Z > 178 or v.x.X > 140.5 or v.x.X < 116.5))
				)
			then
				v.x = newVector3(v.x.X, self.floor + v2, v.x.Z)
				v.v = newVector3(v.v.X * 0.55, -v.v.Y * 0.32, v.v.Z * 0.55)
				v.w *= 0.5
				v.hit += 1
				if v.hit > 2 then
					v.v = Vector3.zero
					v.w = Vector3.zero
				end
			end
			v.r = CFrame.Angles(v.w.X * dt, v.w.Y * dt, v.w.Z * dt) * v.r
			local clamped = math.clamp((v.t - v.life) / 0.5, 0, 1)
			if clamped >= 1 then
				v.t = -1
				v.p.Transparency = 1
				v.p.CFrame = newCFrame(0, -200, 0)
			else
				v.p.Size = v.s * (1 - clamped * 0.9)
				v.p.CFrame = v.r + v.x
			end
		end
	end
end

function DuelFx:_ribbons()
	for _, kind in ipairs({ "E", "G" }) do
		local col = if kind == "E" then state.E else state.P
		local part = Instance.new("Part")
		part.Name = "Ribbon" .. kind
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(0.05, 0.05, 0.05)
		part.CFrame = newCFrame(self.m.stage.Position)
		part.Parent = self.folder
		local v = {
			at = {},
			beams = {},
			thin = {},
			hist = {},
			host = part,
			col = col,
			on = false,
			k = if kind == "E" then self.m.E.k else self.m.F.k,
		}
		for i = 1, 15 do
			local attachment = Instance.new("Attachment")
			attachment.Parent = part
			v.at[i] = attachment
		end
		for i = 1, 14 do
			for j = 1, 2 do
				local beam = Instance.new("Beam")
				beam.Attachment0, beam.Attachment1, beam.FaceCamera, beam.Segments = v.at[i], v.at[i + 1], false, 1
				beam.LightEmission = if j == 1 then 0.75 else 1
				beam.LightInfluence = 0
				beam.Brightness = if j == 1 then 1.5 else 3.2
				beam.Texture = ""
				beam.Color = ColorSequence.new(if j == 1 then col.c else col.l)
				beam.ZOffset = if j == 1 then 0 else 0.05
				beam.Enabled = false
				beam.Parent = part
				if j == 1 then
					v.beams[i] = beam
				else
					v.thin[i] = beam
				end
			end
		end
		self.rib[kind] = v
	end
end
function DuelFx:_stepRibbon(state, cf, t, dt)
	local hist = state.hist
	local entry = hist[1]
	if entry and (entry.cf.Position - cf.Position).Magnitude > 40 then
		table.clear(hist)
		entry = nil
	end
	if entry then
		local angle = math.acos(math.clamp(entry.cf.UpVector:Dot(cf.UpVector), -1, 1))
		local clamped = math.clamp(math.ceil(angle / 0.16), 1, 7)
		local t2 = entry.t
		for i = 1, clamped do
			table.insert(hist, 1, {
				cf = if i == clamped then cf else entry.cf:Lerp(cf, i / clamped),
				t = t2 + (t - t2) * i / clamped,
			})
		end
	else
		table.insert(hist, 1, { cf = cf, t = t })
	end
	while #hist > 60 do
		table.remove(hist)
	end
	local flag = self.m.act == "B"
	local v = if flag then 0.055 else 0.07
	while #hist > 2 and v < t - hist[#hist].t do
		table.remove(hist)
	end

	local k = state.k
	local v2 = 0
	if #hist > 3 then
		local entry2 = hist[1]
		local entry3 = hist[math.min(#hist, 5)]
		local clamped = math.max(0.001, entry2.t - entry3.t)
		v2 = (entry2.cf * newVector3(0, 11 * k, 0) - entry3.cf * newVector3(0, 11 * k, 0)).Magnitude / clamped
	end
	state.s = (state.s or 0) + (math.clamp((v2 - 45) / 90, 0, 1) - (state.s or 0)) * 0.5
	local product = state.s * dt
	if product < 0.03 or #hist < 3 then
		if state.on then
			state.on = false

			for i = 1, 14 do
				state.beams[i].Enabled = false
				state.thin[i].Enabled = false
			end
		end

		return
	end
	state.on = true
	local inverse = state.host.CFrame:Inverse()
	local product2 = (flag and 9.8 or 9.4) * k
	local y = 13.3 * k
	local list = table.create(15)
	for i = 0, 14 do
		local v3 = i / 14 * (#hist - 1) + 1
		local rounded = math.floor(v3)
		local alpha = v3 - rounded
		local entry2 = hist[rounded]
		local entry3 = hist[math.min(#hist, rounded + 1)]
		list[i + 1] = if alpha < 0.001 then entry2.cf else entry2.cf:Lerp(entry3.cf, alpha)
	end
	for i = 1, 15 do
		local item = list[i]
		local position = item * newVector3(0, y - (y - product2) * (1 - (i - 1) * 0.88 / 14) / 2, 0)
		local vector = list[math.min(15, i + 1)] * newVector3(0, y, 0) - list[math.max(1, i - 1)] * newVector3(0, y, 0)
		local upVector = item.UpVector
		local difference = vector - upVector * vector:Dot(upVector)
		local vector_2 = if difference.Magnitude > 0.0001 then difference.Unit else item.RightVector
		state.at[i].CFrame = inverse * CFrame.fromMatrix(position, vector_2, upVector, vector_2:Cross(upVector))
	end
	for i = 1, 14 do
		local v3, fraction = (i - 1) / 14, i / 14
		local product3 = product * (flag and 0.36 or 0.38)
		local remaining, remaining2 = 1 - product3 * (1 - v3) ^ 1.7, 1 - product3 * (1 - fraction) ^ 1.7
		local beam, beam2 = state.beams[i], state.thin[i]
		local width0 = (y - product2) * (1 - v3 * 0.88)
		local width1 = (y - product2) * (1 - fraction * 0.88)
		beam.Width0 = width0
		beam.Width1 = width1
		beam.Transparency = NumberSequence.new(remaining, remaining2)
		beam.Enabled = true

		if i <= 4 then
			beam2.Width0 = width0
			beam2.Width1 = width1
			beam2.Transparency = NumberSequence.new(
				1 - product * 0.34 * (1 - (i - 1) / 4),
				1 - product * 0.34 * (1 - i / 4)
			)
			beam2.Enabled = true
		else
			beam2.Enabled = false
		end
	end
end

function DuelFx:_ghosts()
	local count = if self.q > 0.6 then 4 else 2
	for _, v in ipairs({ "E", "P" }) do
		local entry = self.m[v]
		local set = {}
		for i = 1, count do
			local v2 = { parts = {}, a = 0 }
			for k, part in pairs(entry.A.parts) do
				if k ~= "HumanoidRootPart" then
					local ghost = part:Clone()
					for _, specialMesh in ipairs(ghost:GetChildren()) do
						if not specialMesh:IsA("SpecialMesh") then specialMesh:Destroy() end
					end
					if ghost:IsA("MeshPart") then ghost.TextureID = "" end
					ghost.Name = "Ghost"
					ghost.Material = Enum.Material.Neon
					ghost.Color = if v == "E" then state.E.c else state.P.c
					ghost.Anchored = true
					ghost.CanCollide = false
					ghost.CanQuery = false
					ghost.CanTouch = false
					ghost.CastShadow = false
					ghost.Size = part.Size * 0.97
					ghost.Transparency = 1
					ghost.LocalTransparencyModifier = 0
					ghost.CFrame = newCFrame(0, -200, 0)
					ghost.Parent = self.folder
					v2.parts[k] = ghost
				end
			end
			set[i] = v2
		end
		self.ghosts[v] = { set = set, i = 0, on = 0, next = 0 }
	end
end
function DuelFx:ghost(key, p: number)
	local ghost = self.ghosts[key]
	if ghost then ghost.on = math.max(ghost.on, p) end
end
function DuelFx:_stepGhosts(dt)
	for k, ghost in pairs(self.ghosts) do
		ghost.on -= dt
		ghost.next -= dt
		if ghost.on > 0 and ghost.next <= 0 then
			ghost.next = 0.055
			ghost.i = ghost.i % #ghost.set + 1
			local entry = ghost.set[ghost.i]
			entry.a = if k == "P" then 0.15 else 0.2
			for k2, part in pairs(entry.parts) do
				part.CFrame = self.m[k].A.cf[k2]
			end
		end
		for _, v in ipairs(ghost.set) do
			if v.a > 0 then
				v.a = math.max(0, v.a - dt * 1.5)
				local transparency = 1 - v.a
				for _, part in pairs(v.parts) do
					part.Transparency = transparency
				end
				if v.a <= 0 then
					for _, part in pairs(v.parts) do
						part.CFrame = newCFrame(0, -200, 0)
					end
				end
			end
		end
	end
end

function DuelFx:flash(p)
	self.grade.b = math.max(self.grade.b, p * 0.13 * self.calm)
end
function DuelFx:dim(dimTo, dimT)
	self.dimTo = dimTo
	self.dimT = dimT
end
function DuelFx:light(position, color, range, brightness, p)
	local instance = FxKit.Host(self.folder, newCFrame(position))
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = range
	pointLight.Brightness = brightness
	pointLight.Shadows = false
	pointLight.Parent = instance
	FxKit.Run(p, function(x) pointLight.Brightness = brightness * (1 - x) ^ 2 end, function()
		instance:Destroy()
	end)
end
function DuelFx:dust(position, value: number?, value2: number?, _)
	Burst(self.folder, newCFrame(position), { { "puff", value2 or 8, { spread = Vector2.new(180, 180), sp = 0.9 } } }, {
		c = result2,
		s = value or 1,
		size = newVector3(value * 1.4, 0.3, value * 1.4),
		life = 2,
	})
end

function DuelFx:sparks(position, p, flag)
	local m = self.m
	local cross = m.P.dir:Cross(m.E.dir)
	local unit = if cross.Magnitude > 0.05 then cross.Unit else Vector3.zAxis
	local cframe = Workspace.CurrentCamera.CFrame
	local v = 0.55 + 0.4 * p
	Burst(self.folder, facing(position, (Vector3.new(0, 0.8, 0) + unit * (math.random() < 0.5 and 1 or -1)).Unit), {
		{ "spike", 1, { s = 0.34 * v, c1 = "w", c2 = "l", l = state.P.l } },
		{ "flash", 1, { s = 0.42 * v, c = state.P.c, l = state.P.l, b = 0.8 } },
		{
			"streak",
			5 + 5 * p,
			{ c = state.P.c, l = state.P.l, s = 0.62 * v, sp = 0.55, spread = Vector2.new(70, 70) },
		},
		{
			"spark",
			7 + 8 * p,
			{
				c = state.P.c,
				l = state.P.l,
				s = 0.8,
				sp = 1.15,
				spread = Vector2.new(75, 75),
				set = { Acceleration = Vector3.new(0, -46, 0) },
			},
		},
		{
			"spark",
			4 + 4 * p,
			{
				c = state.E.c,
				l = state.E.l,
				s = 0.75,
				sp = 1,
				spread = Vector2.new(90, 90),
				set = { Acceleration = Vector3.new(0, -36, 0) },
			},
		},
	}, { life = 1.4 })

	local instance = FxKit.Host(self.folder, newCFrame(position))
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = instance
	attachment2.Parent = instance
	local v2 = 2.6 * v
	attachment.WorldPosition, attachment2.WorldPosition = position - cframe.RightVector * v2, position + cframe.RightVector * v2
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.FaceCamera = true
	beam.Segments = 12
	beam.Width0, beam.Width1 = 0.16 * v, 0.16 * v
	beam.LightEmission, beam.LightInfluence, beam.Brightness, beam.ZOffset = 1, 0, 3, 1
	beam.Color = ColorSequence.new(state.P.l)
	beam.Transparency = FxKit.seq(0, 1, 0.5, 0.1, 1, 1)
	beam.Parent = instance
	FxKit.Run(
		0.13,
		function(x) beam.Width0, beam.Width1 = 0.2 * v * (1 - x), 0.2 * v * (1 - x) end,
		function() instance:Destroy() end
	)
	if flag then self:light(position, state.P.l, 14 + 4 * p, 2.2, 0.22) end
end
function DuelFx:grind(position)
	Burst(self.folder, newCFrame(position), {
		{
			"spark",
			3,
			{ c = state.P.c, l = state.P.l, s = 0.6, sp = 0.8, set = { Acceleration = Vector3.new(0, -50, 0) } },
		},
		{
			"spark",
			2,
			{ c = state.E.c, l = state.E.l, s = 0.6, sp = 0.8, set = { Acceleration = Vector3.new(0, -40, 0) } },
		},
		{ "spike", 1, { s = 0.13, l = state.P.l } },
	}, { life = 1 })
end
function DuelFx:ringAir(position, p, r, c, dur, p2: number?)
	FxKit.Shock(self.folder, facing(position, p), { c = c, r0 = 0.6, r = r, dur = dur or 0.4, b = p2 or 2.4 })
end

function DuelFx:sword(kind: string, model)
	self["sw" .. kind] = {
		model = model,
		energy = model:FindFirstChild("Energy"),
		lit = if kind == "E" then fromRGB(150, 60, 255) else fromRGB(255, 196, 80),
		dark = if kind == "E" then fromRGB(20, 10, 34) else fromRGB(74, 60, 34),
		a = 0,
	}
	self:charge(kind, 0)
end
function DuelFx:charge(kind, alpha)
	local entry = self["sw" .. kind]
	entry.a = alpha
	if entry.energy then entry.energy.Color = entry.dark:Lerp(entry.lit, alpha) end
end

function DuelFx:run(kind: string, p)
	local entry = self["sw" .. kind]
	local v = if kind == "E" then state.E else state.P
	local k = if kind == "E" then self.m.E.k else self.m.F.k
	local handle = entry.model.Handle
	local attachment = Instance.new("Attachment")
	attachment.Parent = handle
	local result = FxKit.Emit(attachment, "spark", { c = v.c, l = v.l, s = 0.9, rate = 90, sp = 0.35 })
	local result4 = FxKit.Emit(attachment, "mist", { c = v.c, l = v.l, s = 0.32, rate = 34, sp = 0.5 })
	local pointLight = Instance.new("PointLight")
	pointLight.Color = v.c
	pointLight.Range = 10
	pointLight.Brightness = 3
	pointLight.Parent = attachment
	local instance = FxKit.Flat(self.folder, {
		cf = handle.CFrame,
		tex = FxKit.T.sigil,
		c = v.c,
		size = 0.1,
		a = 0,
		b = 3,
	})
	FxKit.Run(p, function(x)
		if not handle.Parent then return false end
		local smoothed = FxKit.smooth(math.clamp((x - 0.28) / 0.72, 0, 1))
		attachment.Position = newVector3(0, (2.2 + 11.2 * smoothed) * k, 0)
		self:charge(kind, math.clamp(x * 1.15, 0, 1))
		local cframe = handle.CFrame * newCFrame(0, 2.2 * k, 0)
		instance:Set({
			cf = CFrame.fromMatrix(cframe.Position, cframe.RightVector, cframe.LookVector),
			size = (1.2 + 6 * FxKit.outc(math.min(1, x * 1.6))) * k * 1.35,
			a = math.sin(math.pi * math.min(1, x * 1.05)) * 0.9,
			spin = x * 2.4,
		})
	end, function()
		result.Enabled, result4.Enabled = false, false
		pointLight:Destroy()
		instance:Destroy()
		task.delay(1.2, function() attachment:Destroy() end)
	end)
end
function DuelFx:aura(kind: string, flag)
	local entry = self["sw" .. kind]
	if flag and not entry.stop then
		if entry.energy then entry.energy.Color = entry.lit end
		entry.stop = GreatswordAura.Start(entry.model, kind == "E" and "Eternal" or "Stille")
	elseif not flag and entry.stop then
		entry.stop()
		entry.stop = nil
	end
end

local functions = {}
function functions:draw(key: string)
	local entry = self.m[key]
	local position = entry.sword and entry.sword * newVector3(0, 6 * entry.k, 0) or entry.grip
	Burst(self.folder, newCFrame(position), {
		{ "glint", 3, { s = 0.8, c = white } },
		{ "spark", 6, { s = 0.5, c = if key == "E" then state.E.l else state.P.l } },
	}, { size = Vector3.new(1, 4, 1) })
end
function functions:seal(kind: string)
	self:run(kind == "E" and "E" or "G", if kind == "E" then 0.85 else 0.75)
end
function functions:wake(key: string)
	local flag = key == "E"
	local entry = self.m[key]
	local v = if flag then state.E else state.P
	self:charge(flag and "E" or "G", 1)
	self:aura(flag and "E" or "G", true)
	local position = entry.F.Position
	local position2 = entry.sword * newVector3(0, 8 * entry.k, 0)
	self:flash(if flag then 0.5 else 0.8)
	self:light(position2, v.c, 26, 4, 0.6)
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), {
		c = v.c,
		r0 = 1,
		r = if flag then 13 else 22,
		dur = 0.55,
		b = 3,
	})
	Burst(self.folder, newCFrame(position + Vector3.new(0, 0.4, 0)), {
		{ "dust", 1, { s = 1.6, c = result2 } },
		{ "puff", 10, { c = result2, s = 0.9, sp = 1.1 } },
	}, { size = Vector3.new(4, 0.4, 4) })
	if flag then
		Burst(self.folder, newCFrame(position2), {
			{ "smoke", 16, { c = state.E.k, s = 0.9, sp = 1.2 } },
			{ "wisp", 12, { c = v.c, l = v.l, s = 0.7, sp = 1.3 } },
			{ "spark", 22, { c = v.c, l = v.l, sp = 1.2 } },
			{ "bolt", 4, { c = v.c, s = 0.9 }, 0.03 },
		}, { size = Vector3.new(3, 3, 3) })
		FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.05, 0)), { c = v.c, r = 6, hold = 1.4 })
	else
		Burst(self.folder, newCFrame(position2), {
			{ "spark", 34, { c = v.c, l = v.l, sp = 1.5 } },
			{ "wisp", 12, { c = v.c, l = v.l, s = 0.7, sp = 1.4 } },
			{ "glint", 7, { c = white, s = 0.8 } },
			{ "streak", 14, { c = v.c, l = v.l } },
		}, { size = Vector3.new(3, 3, 3) })
		FxKit.Shock(self.folder, facing(self.m.chest(entry) - Vector3.xAxis, -Vector3.xAxis), {
			c = v.l,
			r0 = 1,
			r = 12,
			dur = 0.45,
			b = 2.2,
		})
		FxKit.Pillar(self.folder, position, { c = v.c, l = v.l, h = 46, w = 6, dur = 0.8 })
	end
end
function functions:launch()
	local position = self.m.E.F.Position
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.1, 0)), { c = state.E.c, r0 = 1, r = 11, dur = 0.35 })
	self:chunks(position, {
		n = 12,
		dir = Vector3.new(-0.5, 0.7, -0.6).Unit,
		speed = 34,
		size = 1,
		color = fromRGB(84, 40, 96),
	})
	self:dust(position + Vector3.new(0, 0.4, 0), 2, 14)
	FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = state.E.c, r = 6 })
	self:ghost("E", 0.5)
end
function functions:land()
	local position = self.m.E.F.Position
	FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = state.E.c, r = 9, hold = 2.6 })
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), { c = state.E.c, r0 = 1, r = 20, dur = 0.4 })
	Burst(self.folder, newCFrame(position + Vector3.new(0, 0.4, 0)), {
		{ "dust", 1, { s = 2.2, c = result2 } },
		{ "puff", 16, { c = result2, s = 1.3, sp = 1.4 } },
		{ "smoke", 8, { c = state.E.k, s = 0.8 } },
	}, { size = Vector3.new(4, 0.4, 4) })
	self:chunks(position, { n = 14, speed = 38, size = 1.1, dir = Vector3.yAxis })
	self:ghost("E", 0.45)
end
function functions:hero()
	local vector3 = newVector3(108, self.floor + 3, 66)
	local vector3_2 = newVector3(89.7, self.floor + 3, 48.9)
	for i = 0, 5 do
		local position = vector3:Lerp(vector3_2, i / 5)
		Burst(self.folder, newCFrame(position), {
			{ "streak", 5, { c = state.P.c, l = state.P.l, sp = 0.5 } },
			{ "spark", 4, { c = state.P.c, l = state.P.l, s = 0.8 } },
		}, { size = Vector3.new(1, 3, 1), life = 1.2 })
	end
	self:light(vector3_2 + Vector3.yAxis, state.P.c, 18, 3, 0.35)
end
function functions:stop()
	local m = self.m
	local position = m.F.A.cf.RightHand.Position + Vector3.new(0, 0.2, 0)
	local direction = (m.E.F.Position - m.F.F.Position).Unit
	self:flash(0.7)
	self:light(position, state.P.l, 24, 5, 0.35)
	Burst(self.folder, newCFrame(position), {
		{ "hit", 1, { s = 0.42, l = state.P.l } },
		{ "spike", 2, { s = 0.75, l = state.P.l } },
		{ "streak", 18, { c = state.P.c, l = state.P.l } },
		{ "spark", 24, { c = state.P.c, l = state.P.l, sp = 1.3, set = { Acceleration = Vector3.new(0, -40, 0) } } },
		{ "spark", 16, { c = state.E.c, l = state.E.l, sp = 1.2 } },
	})
	self:ringAir(position, direction, 11, state.P.l, 0.35, 2.6)

	local fPosition = m.F.F.Position
	FxKit.Shock(self.folder, up(fPosition + Vector3.new(0, 0.12, 0)), { c = state.E.c, r0 = 2, r = 30, dur = 0.5 })
	Burst(self.folder, newCFrame(fPosition + Vector3.new(0, 0.4, 0)), {
		{ "dust", 1, { s = 3, c = result2 } },
		{ "puff", 22, { c = result2, s = 1.5, sp = 2.2 } },
	}, { size = Vector3.new(5, 0.4, 5) })
	FxKit.Crack(self.folder, up(fPosition + Vector3.new(0, 0.06, 0)), { c = state.P.c, r = 8, hold = 2.2 })
	self:chunks(fPosition - direction * 3, {
		n = 12,
		dir = (-direction + Vector3.new(0, 0.5, 0)).Unit,
		speed = 44,
		size = 0.9,
	})
	self.hold = { t = 0, stop = 2.1 }
end
function functions:strain()
	local position = self.m.F.A.cf.RightHand.Position
	Burst(self.folder, newCFrame(position), {
		{ "wisp", 10, { c = state.E.c, l = state.E.l, s = 0.6 } },
		{ "smoke", 8, { c = state.E.k, s = 0.6 } },
		{ "bolt", 3, { c = state.E.c, s = 0.7 } },
	})
	FxKit.Shock(self.folder, up(self.m.E.F.Position + Vector3.new(0, 0.12, 0)), {
		c = state.E.c,
		r0 = 1,
		r = 12,
		dur = 0.4,
	})
end
function functions:palm()
	local palm = self.m.palm or self.m.chest(self.m.E)
	Burst(self.folder, newCFrame(palm), {
		{ "spark", 8, { c = state.P.c, l = state.P.l, s = 0.7, sp = 0.6 } },
		{ "flash", 1, { s = 0.35, c = state.P.c, l = state.P.l } },
	})
end
function functions:boom()
	local m = self.m
	local palm = m.palm or m.chest(m.E)
	self:flash(1)
	self:light(palm, state.P.c, 46, 7, 0.6)
	Burst(self.folder, newCFrame(palm), {
		{ "spike", 3, { s = 1.5, l = state.P.l } },
		{ "hit", 1, { s = 0.9, l = state.P.l } },
		{ "streak", 34, { c = state.P.c, l = state.P.l, s = 1.5, sp = 1.4 } },
		{ "spark", 46, { c = state.P.c, l = state.P.l, sp = 2 } },
		{ "wisp", 14, { c = state.P.c, l = state.P.l, sp = 2, s = 0.9 } },
	})
	local vector3 = newVector3(palm.X, self.floor, palm.Z)
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
		c = state.P.c,
		r0 = 2,
		r = 62,
		dur = 0.85,
		b = 3.2,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.2, 0)), {
		c = state.P.l,
		r0 = 1,
		r = 40,
		dur = 0.55,
		b = 2.6,
	})
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), { c = state.P.c, r = 13, hold = 3 })
	Burst(
		self.folder,
		newCFrame(vector3 + Vector3.new(0, 0.5, 0)),
		{ { "puff", 26, { c = result2, s = 1.8, sp = 3 } } },
		{ size = Vector3.new(6, 0.4, 6) }
	)
	local vector3_2 = newVector3(-108, self.floor + 8, 57)
	local direction = (vector3_2 - palm).Unit
	for i = 0, 4 do
		task.delay(i * 0.075, function()
			if self.live then
				self:ringAir(
					palm + direction * (i * 34 + 6),
					direction,
					i * 2.5 + 9,
					if i % 2 == 0 then state.P.c else state.P.l,
					0.42,
					2.6
				)
			end
		end)
	end
	self.fly = { p = palm, col = state.P }
	self:ghost("E", 0.7)
end
function functions:crash()
	self.fly = nil
	local _m = self.m
	local vector3 = newVector3(-109.9, self.floor + 8.4, 57)
	local facing2 = facing(vector3 + Vector3.new(0.12, 0, 0), Vector3.xAxis)
	self:flash(0.6)
	self:light(vector3 + Vector3.new(4, 0, 0), state.P.c, 34, 4, 0.5)
	FxKit.Crack(self.folder, facing2, { c = state.E.c, r = 15, hold = 11, fade = 2, cool = 0.5 })
	FxKit.Crack(self.folder, facing2 * newCFrame(0, 0.1, 0) * CFrame.Angles(0, 1.1, 0), {
		c = state.E.c,
		r = 10,
		hold = 11,
		fade = 2,
		cool = 0.6,
	})
	FxKit.Shock(self.folder, facing2 * newCFrame(0, 0.3, 0), { c = state.P.c, r0 = 2, r = 24, dur = 0.5 })
	Burst(self.folder, newCFrame(vector3 + Vector3.new(2, 0, 0)), {
		{ "puff", 34, { c = result2, s = 2.4, sp = 2.2, life = 1.8 } },
		{ "smoke", 18, { c = fromRGB(44, 40, 70), s = 1.7, sp = 1.6, life = 1.7 } },
		{ "spark", 30, { c = state.P.c, l = state.P.l, sp = 1.6 } },
		{ "rock", 24, { c = result, sp = 1.3 } },
	}, { size = Vector3.new(2, 7, 7), life = 6 })
	self:chunks(vector3 + Vector3.new(2, 0, 0), {
		n = 24,
		dir = Vector3.new(1, 0.25, 0).Unit,
		speed = 52,
		size = 1.7,
		spread = 4,
	})

	local random = Random.new(11)
	for i = 1, if self.q > 0.6 then 16 else 9 do
		local angle = i / 16 * 6.28 + random:NextNumber(-0.3, 0.3)
		local number = random:NextNumber(3.6, 7.6)
		local slab = Instance.new("Part")
		slab.Name = "Slab"
		slab.Anchored = true
		slab.CanCollide = false
		slab.CanQuery = false
		slab.CanTouch = false
		slab.CastShadow = false
		slab.Material = Enum.Material.SmoothPlastic
		slab.Color = result:Lerp(fromRGB(30, 26, 56), random:NextNumber(0, 0.7))
		slab.Size = newVector3(random:NextNumber(0.8, 1.7), random:NextNumber(1.8, 3.6), random:NextNumber(1.6, 3.2))
		local position = vector3 + newVector3(0.1, math.sin(angle) * number, math.cos(angle) * number)
		slab.CFrame = newCFrame(position)
			* CFrame.Angles(angle + random:NextNumber(-0.3, 0.3), 0, random:NextNumber(0.25, 0.7))
		slab.Parent = self.folder
		local cframe = slab.CFrame
		FxKit.Run(0.18, function(p)
			slab.CFrame = cframe - newVector3((1 - FxKit.outc(p)) * 2.4, 0, 0)
		end)
	end

	local hazeHost = FxKit.Host(self.folder, newCFrame(-104, self.floor + 2.5, 57), Vector3.new(8, 4, 14))
	self.haze = {
		FxKit.Emit(hazeHost, "smoke", {
			c = fromRGB(66, 60, 100),
			s = 0.95,
			rate = 13,
			sp = 0.35,
			life = 1.8,
			shape = "Box",
		}),
		FxKit.Emit(hazeHost, "smoke", { c = result3, s = 0.7, rate = 5, sp = 0.3, life = 1.8, shape = "Box" }),
	}
	self.hazeHost = hazeHost
end
function functions:fall()
	local position = self.m.E.F.Position
	self:dust(position + Vector3.new(0, 0.4, 0), 2.4, 16)
	self:chunks(position, { n = 6, speed = 20, size = 0.9 })
end
function functions:clang(position, p)
	Burst(self.folder, newCFrame(position), {
		{
			"spark",
			5 + 12 * p,
			{ c = state.P.c, l = state.P.l, s = 0.6, sp = 0.6 + p, set = { Acceleration = Vector3.new(0, -60, 0) } },
		},
		{ "puff", 3 + 4 * p, { c = result2, s = 0.45, sp = 0.6 } },
		{ "spike", 1, { s = 0.05 + 0.08 * p, l = state.P.l } },
	})
	if p > 0.5 then
		FxKit.Shock(self.folder, up(newVector3(position.X, self.floor + 0.1, position.Z)), {
			c = state.P.l,
			r0 = 0.4,
			r = 3.4,
			dur = 0.3,
			b = 1.1,
		})
	end
end
function functions:lift()
	Burst(self.folder, newCFrame(self.m.gold * newVector3(0, 10 * self.m.F.k, 0)), {
		{ "spark", 9, { c = state.P.c, l = state.P.l, s = 0.5, sp = 0.6 } },
		{ "puff", 4, { c = result2, s = 0.5 } },
	})
end
function functions:rise()
	if self.haze then
		task.delay(1.3, function()
			if self.haze then
				for _, v in ipairs(self.haze) do
					v.Enabled = false
				end
			end
		end)
	end
	Burst(self.folder, newCFrame(self.m.chest(self.m.E)), {
		{ "wisp", 8, { c = state.E.c, l = state.E.l, s = 0.8 } },
		{ "smoke", 8, { c = state.E.k, s = 1 } },
	}, { size = Vector3.new(4, 4, 4) })
end
function functions:lunge()
	for _, v in ipairs({ "E", "P" }) do
		local position = self.m[v].F.Position
		local entry = state[v]
		FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), { c = entry.c, r0 = 1, r = 16, dur = 0.35 })
		FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = entry.c, r = 7 })
		self:dust(position + Vector3.new(0, 0.4, 0), 2, 14)
		self:chunks(position, { n = 8, speed = 30, size = 0.9 })
		self:ghost(v, 0.62)
	end
	self.dash = { t = 0.62 }
end
function functions:lunge2()
	for _, v in ipairs({ "E", "P" }) do
		local position = self.m[v].F.Position
		FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), { c = state[v].c, r0 = 1, r = 9, dur = 0.3 })
		self:dust(position + Vector3.new(0, 0.4, 0), 1.4, 8)
		self:ghost(v, 0.3)
	end
end
function functions:dash()
	self:ghost("P", 0.32)
	self:dust(self.m.P.F.Position + Vector3.new(0, 0.4, 0), 1.6, 10)
	FxKit.Shock(self.folder, up(self.m.P.F.Position + Vector3.new(0, 0.12, 0)), {
		c = state.P.c,
		r0 = 1,
		r = 10,
		dur = 0.3,
	})
end
function functions:clash()
	local point = self.m.point or self.m.chest(self.m.P)
	self:flash(1)
	self:light(point, state.P.l, 40, 6, 0.5)
	self:sparks(point, 3, false)
	Burst(self.folder, newCFrame(point), {
		{ "hit", 1, { s = 0.7, l = state.P.l } },
		{ "streak", 26, { c = state.P.c, l = state.P.l, s = 1.3, sp = 1.3 } },
		{ "streak", 18, { c = state.E.c, l = state.E.l, s = 1.2, sp = 1.3 } },
		{ "wisp", 10, { c = state.E.c, l = state.E.l, sp = 2 } },
	})
	self:ringAir(point, Vector3.xAxis, 13, state.P.l, 0.4, 2.4)
	self:ringAir(point, Vector3.zAxis, 17, state.E.c, 0.5, 2.2)
	local vector3 = newVector3(point.X, self.floor, point.Z)
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), { c = state.P.c, r0 = 2, r = 56, dur = 0.8, b = 3 })
	task.delay(0.09, function()
		if self.live then
			FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.2, 0)), {
				c = state.E.c,
				r0 = 2,
				r = 44,
				dur = 0.75,
				b = 3,
			})
		end
	end)
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), {
		c = state.E.l,
		r = 11,
		hold = 7,
		fade = 1.5,
		cool = 0.9,
	})
	Burst(self.folder, newCFrame(vector3 + Vector3.new(0, 0.5, 0)), {
		{ "dust", 1, { s = 3.4, c = result2 } },
		{ "puff", 12, { c = result2, s = 1.2, sp = 3.4 } },
	}, { size = Vector3.new(7, 0.2, 7) })
	self:chunks(vector3, { n = 14, speed = 44, size = 0.75, wide = 0.7 })
end
function functions:release(p)
	for _, v in ipairs({ "E", "P" }) do
		local entry = self.m[v]
		local upperTorso = entry.A.cf.UpperTorso
		if upperTorso then
			self:ringAir(upperTorso.Position, Vector3.xAxis, 2.6 + p, if v == "E" then state.E.c else state.P.c, 0.3, 2)
		end
	end
end
function functions:tap(p: number, p2, vector)
	if not vector then return end
	self:sparks(vector, p2 * 0.75, p2 > 1.25)
	if p2 > 1.25 then
		self:ringAir(
			vector,
			if p % 2 == 0 then Vector3.new(0.5, 0.3, 0.8) else Vector3.new(-0.4, 0.9, 0.3),
			1.6 + 1.3 * p2,
			if p % 2 == 0 then state.P.c else state.E.c,
			0.28,
			2
		)
	end
	if p2 > 1.35 then
		local vector3 = newVector3(vector.X, self.floor, vector.Z)
		FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), {
			c = if p % 2 == 0 then state.P.c else state.E.c,
			r0 = 1,
			r = 13,
			dur = 0.35,
			b = 1.8,
		})
	end
end
function functions:hit(key: number)
	local point = self.m.point
	if not point then return end
	local v = ({ 2.2, 1.3, 1.5, 1.8, 2.6, 2, 1.9, 1.9, 2.7, 2.1, 2.3, 2.4, 2.7, 2.3, 1.9, 1.9, 2.6 })[key] or 1.5
	self:sparks(point, v, true)
	self:ringAir(
		point,
		if key % 2 == 0 then Vector3.zAxis else Vector3.new(0.4, 0.8, 0.4),
		2.4 + 1.6 * v,
		if key == 5 or key == 1 then state.P.c else state.E.c,
		0.35,
		2.4
	)
	if v >= 2 and point.Y - self.floor > 9 then
		self:flash(0.4)
		self:ringAir(point, Vector3.xAxis, 11, state.E.c, 0.4, 2.2)
		self:ringAir(point, Vector3.yAxis, 9, state.P.l, 0.34, 2)
		Burst(self.folder, newCFrame(point), {
			{ "streak", 20, { c = state.P.c, l = state.P.l, s = 1.2, sp = 1.2 } },
			{ "streak", 12, { c = state.E.c, l = state.E.l, s = 1.1, sp = 1.2 } },
		})
	elseif v >= 2 then
		local vector3 = newVector3(point.X, self.floor, point.Z)
		self:flash(0.4)
		FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), {
			c = if key == 6 or key == 12 or key == 14 then state.E.c else state.P.c,
			r0 = 1,
			r = if self.floor > 20 then 14 else 20,
			dur = 0.45,
		})
		self:dust(vector3 + Vector3.new(0, 0.4, 0), 2, 12)
	end
	if key == 5 then
		Burst(self.folder, newCFrame(point), {
			{ "streak", 24, { c = state.P.c, l = state.P.l, s = 1.4, sp = 1.3, spread = Vector2.new(50, 50) } },
		})
		self:ghost("E", 0.4)
	end
end
function functions:hop()
	self:dust(self.m.P.F.Position + Vector3.new(0, 0.3, 0), 1.2, 8)
	self:ghost("P", 0.55)
end
function functions:sweep()
	local position = self.m.E.F.Position
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.6, 0)), { c = state.E.c, r0 = 5, r = 13, dur = 0.4, b = 2 })
	Burst(
		self.folder,
		newCFrame(position + Vector3.new(0, 0.4, 0)),
		{ { "puff", 16, { c = result2, s = 1, sp = 2 } } },
		{ size = Vector3.new(9, 0.3, 9) }
	)
end
function functions:leap()
	local position = self.m.E.F.Position
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), { c = state.E.c, r0 = 1, r = 14, dur = 0.35 })
	FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = state.E.c, r = 6 })
	self:dust(position + Vector3.new(0, 0.4, 0), 2, 14)
	self:chunks(position, { n = 8, speed = 32 })
	self:ghost("E", 0.85)
end
function functions:slam()
	local e = self.m.E
	local vector = e.sword * newVector3(0, 10 * e.k, 0)
	local vector3 = newVector3(vector.X, self.floor, vector.Z)
	self:flash(0.7)
	self:light(vector3 + Vector3.new(0, 3, 0), state.E.c, 36, 5, 0.6)
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), {
		c = state.E.c,
		r = 15,
		hold = 4.5,
		fade = 1.5,
		cool = 0.9,
	})
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(1, 0.1, 1)) * CFrame.Angles(0, 1.3, 0), {
		c = state.E.l,
		r = 9,
		hold = 4,
		fade = 1.4,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
		c = state.E.c,
		r0 = 2,
		r = 40,
		dur = 0.65,
		b = 3,
	})
	FxKit.Pillar(self.folder, vector3, { c = state.E.c, l = state.E.l, h = 34, w = 8, dur = 0.55 })
	Burst(self.folder, newCFrame(vector3 + Vector3.new(0, 0.6, 0)), {
		{ "dust", 1, { s = 3.4, c = result2 } },
		{ "puff", 28, { c = result2, s = 1.9, sp = 2.6 } },
		{ "smoke", 14, { c = state.E.k, s = 1.4, sp = 1.8 } },
		{ "rock", 22, { c = result, sp = 1.4 } },
		{ "wisp", 12, { c = state.E.c, l = state.E.l, sp = 2 } },
	}, { size = Vector3.new(5, 0.5, 5) })
	self:chunks(vector3, {
		n = 26,
		speed = 58,
		size = 1.8,
		dir = Vector3.new(0.35, 1, 0).Unit,
		wide = 0.6,
		spread = 2.4,
	})

	local random = Random.new(5)
	for i = 1, if self.q > 0.6 then 12 else 7 do
		local angle = i / 12 * 6.28 + random:NextNumber(-0.2, 0.2)
		local number = random:NextNumber(4, 7.4)
		local slab = Instance.new("Part")
		slab.Name = "Slab"
		slab.Anchored = true
		slab.CanCollide = false
		slab.CanQuery = false
		slab.CanTouch = false
		slab.CastShadow = false
		slab.Material = Enum.Material.SmoothPlastic
		slab.Color = result:Lerp(fromRGB(30, 26, 56), random:NextNumber(0, 0.7))
		slab.Size = newVector3(random:NextNumber(1.6, 3), random:NextNumber(1.4, 2.6), random:NextNumber(0.7, 1.2))
		local position = vector3 + newVector3(math.cos(angle) * number, 0.1, math.sin(angle) * number)
		local cframe = CFrame.lookAt(position, (newVector3(vector3.X, position.Y, vector3.Z)))
			* CFrame.Angles(math.rad(random:NextNumber(24, 48)), 0, random:NextNumber(-0.2, 0.2))
		slab.Parent = self.folder
		FxKit.Run(2.7, function(x)
			local v = x * 2.7
			local product = FxKit.outc(math.min(1, v / 0.12)) * (1 - FxKit.smooth((v - 1.9) / 0.7))
			slab.CFrame = cframe - newVector3(0, (1 - product) * 3.4, 0)
		end, function() slab:Destroy() end)
	end
end
function functions:charge()
	local e = self.m.E
	local instance = FxKit.Host(self.folder, newCFrame(self.m.chest(e)), Vector3.new(12, 9, 12))
	local result = FxKit.Emit(instance, "streak", {
		c = state.E.c,
		l = state.E.l,
		rate = 70,
		shape = "Sphere",
		inward = true,
		surface = true,
		sp = 0.45,
	})
	local result4 = FxKit.Emit(instance, "smoke", {
		c = state.E.k,
		rate = 26,
		shape = "Sphere",
		inward = true,
		surface = true,
		s = 0.8,
		sp = 1.2,
	})
	task.delay(0.62, function() result.Enabled, result4.Enabled = false, false end)
	task.delay(2.4, function() instance:Destroy() end)
	self:dim(0.09, 0.6)
end
function functions:blast()
	self:dim(0, 0.2)
	local position = self.m.chest(self.m.E)
	local vector3 = newVector3(position.X, self.floor, position.Z)
	self:flash(1)
	self:light(position, state.E.c, 48, 7, 0.7)
	Burst(self.folder, newCFrame(position), {
		{ "spike", 3, { s = 1.4, l = state.E.l } },
		{ "wisp", 26, { c = state.E.c, l = state.E.l, s = 1.3, sp = 2.4 } },
		{ "smoke", 26, { c = state.E.k, s = 1.5, sp = 2 } },
		{ "streak", 36, { c = state.E.c, l = state.E.l, s = 1.5, sp = 1.4 } },
		{ "bolt", 7, { c = state.E.c, s = 1.8 } },
		{ "bolt", 5, { c = state.E.l, s = 2.2 }, 0.09 },
		{ "spark", 40, { c = state.E.c, l = state.E.l, sp = 2 } },
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
		c = state.E.c,
		r0 = 2,
		r = 58,
		dur = 0.8,
		b = 3.2,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.3, 0)), {
		c = state.E.k,
		r0 = 2,
		r = 40,
		dur = 0.7,
		b = 1,
		le = 0,
	})
	self:ringAir(position, Vector3.xAxis, 20, state.E.c, 0.45, 3)
	self:ringAir(position, Vector3.zAxis, 16, state.E.l, 0.4, 2.4)
	FxKit.Pillar(self.folder, vector3, { c = state.E.c, l = state.E.l, h = 70, w = 11, dur = 0.8 })
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), {
		c = state.E.c,
		r = 14,
		hold = 5,
		fade = 1.5,
		cool = 0.7,
	})
	self:chunks(vector3, { n = 20, speed = 50, size = 1.3, wide = 0.8 })
	Burst(
		self.folder,
		newCFrame(vector3 + Vector3.new(0, 0.5, 0)),
		{ { "puff", 24, { c = result2, s = 1.7, sp = 3 } } },
		{ size = Vector3.new(6, 0.4, 6) }
	)
	self:ghost("P", 0.4)
end

function functions:dig()
	local p = self.m.P
	local host = FxKit.Host(self.folder, newCFrame(p.sword * newVector3(0, 12.6 * p.k, 0)))
	local result = FxKit.Emit(host, "spark", {
		c = state.P.c,
		l = state.P.l,
		rate = 220,
		s = 1.5,
		sp = 1.5,
		spread = Vector2.new(38, 38),
		set = { Acceleration = Vector3.new(0, -60, 0) },
	})
	local result4 = FxKit.Emit(host, "streak", {
		c = state.P.c,
		l = state.P.l,
		rate = 90,
		s = 1.3,
		sp = 0.9,
		spread = Vector2.new(30, 30),
	})
	local result5 = FxKit.Emit(host, "smoke", { c = result3, rate = 10, s = 0.26, sp = 0.7 })
	local pointLight = Instance.new("PointLight")
	pointLight.Color = state.P.c
	pointLight.Range = 14
	pointLight.Brightness = 3
	pointLight.Parent = host
	local base = FxKit.Host(self.folder, newCFrame(0, self.floor + 0.1, 0))
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = base
	attachment2.Parent = base
	local beams = {}
	for i, v in ipairs({
		{ 1.7, fromRGB(8, 6, 16), 0, 0.15, 0 },
		{ 0.95, state.P.c, 1, 0, 0.03 },
		{ 0.36, state.P.l, 1, 0, 0.06 },
	}) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = false
		beam.Segments = 1
		beam.Width0, beam.Width1 = v[1] * 0.5, v[1]
		beam.Color = ColorSequence.new(v[2])
		beam.LightEmission = v[3]
		beam.LightInfluence = 0
		beam.Brightness = if i == 1 then 1 else 3
		beam.Transparency = NumberSequence.new(v[4])
		beam.ZOffset = v[5]
		beam.Parent = base
		beams[i] = beam
	end
	local vector = p.sword * newVector3(0, 12.6 * p.k, 0)
	self.groove = {
		host = host,
		a0 = attachment,
		a1 = attachment2,
		s0 = newVector3(vector.X, self.floor + 0.1, vector.Z),
		e = { result, result4, result5 },
		l = pointLight,
		beams = beams,
		base = base,
		on = true,
	}
end
function functions:stopped()
	local groove = self.groove
	if not groove then return end
	groove.on = false
	for _, v in ipairs(groove.e) do
		v.Enabled = false
	end
	FxKit.Run(0.5, function(x) groove.l.Brightness = 3 * (1 - x) end)
	FxKit.Run(5, function(x)
		for i, beam in ipairs(groove.beams) do
			beam.Transparency = NumberSequence.new(if i == 1 then 0.15 + 0.85 * FxKit.smooth((x - 0.6) / 0.4) else math.min(1, 0.05 + x * 1.7))
		end
	end, function()
		groove.host:Destroy()
		groove.base:Destroy()
	end)
	self:dust(self.m.P.F.Position + Vector3.new(0, 0.4, 0), 1.4, 8)
end

function functions:rift()
	local _m = self.m
	local position = newVector3(self.riftAt.X, self.floor + 5.6, self.riftAt.Z)
	local cf = facing(position, if position.Z > 180 then -Vector3.zAxis else Vector3.xAxis)
	local function flat(tex, p, p2, le, value: number?)
		return FxKit.Flat(self.folder, {
			cf = cf * newCFrame(0, value or 0, 0),
			tex = tex,
			c = p,
			b = p2,
			le = le,
			size = 0.1,
			a = 0,
		})
	end
	local r = {
		cf = cf, c = position, t = 0, open = 0, gone = false,
		black = {
			flat(FxKit.T.glow, Color3.new(), 1, 0, 0),
			flat(FxKit.T.glow, Color3.new(), 1, 0, 0.05),
			flat(FxKit.T.swirl, state.E.k, 1, 0, 0.1),
		},
		glow = flat(FxKit.T.glow, state.E.c, 2.6, 1, -0.5), rim = flat(FxKit.T.ring, state.E.l, 3, 1, 0.16), rim2 = flat(FxKit.T.ring, state.E.c, 2.6, 1, 0.12),
		sw = flat(FxKit.T.swirl, state.E.c, 2.4, 1, 0.2), sw2 = flat(FxKit.T.swirl, state.E.d, 2.6, 0.9, 0.26), fr = flat(FxKit.T.fract, state.E.l, 2.6, 1, 0.3),
	}
	local host = FxKit.Host(self.folder, newCFrame(position), Vector3.new(1.5, 11, 9))
	r.host = host
	r.e = {
		FxKit.Emit(host, "smoke", { c = state.E.k, rate = 26, s = 1.1, sp = 0.6, shape = "Sphere" }), FxKit.Emit(host, "wisp", {
			c = state.E.c,
			l = state.E.l,
			rate = 18,
			s = 0.8,
			sp = 0.8,
			shape = "Sphere",
		}),
		FxKit.Emit(host, "bolt", { c = state.E.c, rate = 7, s = 1.5 }),
		FxKit.Emit(host, "streak", {
			c = state.E.c,
			l = state.E.l,
			rate = 26,
			shape = "Sphere",
			surface = true,
			inward = true,
			sp = 0.35,
		}),
		FxKit.Emit(host, "spark", { c = state.E.c, l = state.E.l, rate = 24, shape = "Sphere", sp = 0.5 }),
	}
	local pointLight = Instance.new("PointLight")
	pointLight.Color = state.E.c
	pointLight.Range = 40
	pointLight.Brightness = 0
	pointLight.Parent = host
	r.l = pointLight
	self.R = r
	Burst(self.folder, newCFrame(position), {
		{ "bolt", 5, { c = state.E.l, s = 1.4 } },
		{ "spike", 1, { s = 0.7, l = state.E.l } },
		{ "wisp", 10, { c = state.E.c, l = state.E.l } },
	})
	FxKit.Shock(self.folder, up(newVector3(position.X, self.floor + 0.12, position.Z)), {
		c = state.E.c,
		r0 = 1,
		r = 18,
		dur = 0.6,
	})
end
function DuelFx:_stepRift(dt)
	local r = self.R
	if not r then return end
	r.t += dt
	local t = r.t
	local noise = math.noise
	local v

	if r.shut then
		r.shut += dt
		local clamped = math.clamp(r.shut / 0.42, 0, 1)
		v = 1 - clamped ^ 2.2
		if clamped >= 1 then
			for _, key in ipairs({ "glow", "rim", "rim2", "sw", "sw2", "fr" }) do
				r[key]:Destroy()
			end
			for _, instance in ipairs(r.black) do
				instance:Destroy()
			end
			for _, v2 in ipairs(r.e) do
				v2.Enabled = false
			end
			r.l:Destroy()
			local host = r.host
			task.delay(1.6, function() host:Destroy() end)
			self.R = nil
			self:_riftBurst(r.c)
			return
		end
	else
		local _ = math.clamp(t / 1.25, 0, 1)
		v = 0.34 * FxKit.outc(math.clamp(t / 0.16, 0, 1))
			+ 0.26 * FxKit.outc(math.clamp((t - 0.46) / 0.18, 0, 1))
			+ 0.4 * FxKit.outc(math.clamp((t - 0.86) / 0.3, 0, 1))
	end
	local sum = 1 + noise(t * 3.1, 1) * 0.12 + noise(t * 9, 4) * 0.05
	local product = 13.5 * v * sum
	local cframe = r.cf * CFrame.Angles(0, noise(t * 1.3, 7) * 0.25, 0)
	for i, v2 in ipairs(r.black) do
		v2:Set({
			cf = cframe * newCFrame(0, 0.02 * i, 0),
			size = product * (i == 3 and 1.05 or 1.25),
			a = if i == 3 then 0.85 * v else math.min(1, v * 1.6),
			spin = -t * 1.1,
		})
	end
	r.glow:Set({ cf = cframe * newCFrame(0, -0.5, 0), size = product * 2.3, a = 0.55 * v })
	r.rim:Set({
		cf = cframe * newCFrame(0, 0.16, 0),
		size = product * (1.08 + 0.06 * noise(t * 6, 2)),
		a = 0.95 * v,
		spin = t * 1.9,
	})
	r.rim2:Set({
		cf = cframe * newCFrame(0, 0.12, 0),
		size = product * 1.24 * (1 + 0.1 * noise(t * 4, 3)),
		a = 0.7 * v,
		spin = -t * 2.6,
	})
	r.sw:Set({ cf = cframe * newCFrame(0, 0.2, 0), size = product * 1.16, a = 0.6 * v, spin = t * 3.2 })
	r.sw2:Set({ cf = cframe * newCFrame(0, 0.26, 0), size = product * 0.8, a = 0.65 * v, spin = t * 4.6 })
	r.fr:Set({
		cf = cframe * newCFrame(0, 0.3, 0),
		size = product * 1.5,
		a = (math.max(0, noise(t * 11, 6)) * 0.45 + 0.25) * v,
		spin = noise(t * 0.7, 9),
	})
	r.l.Brightness = 3.2 * v * (1 + 0.5 * noise(t * 12, 5))
end
function DuelFx:_riftBurst(position)
	self:flash(0.9)
	self:light(position, state.E.c, 46, 6, 0.6)
	Burst(self.folder, newCFrame(position), {
		{ "spike", 2, { s = 1.3, l = state.E.l } },
		{ "wisp", 22, { c = state.E.c, l = state.E.l, s = 1.2, sp = 2.4 } },
		{ "smoke", 18, { c = state.E.k, s = 1.2, sp = 2 } },
		{ "streak", 30, { c = state.E.c, l = state.E.l, s = 1.4, sp = 1.4 } },
		{ "bolt", 6, { c = state.E.c, s = 1.8 } },
	})
	self:ringAir(position, if position.Z > 180 then Vector3.zAxis else Vector3.xAxis, 24, state.E.c, 0.55, 3)
	FxKit.Shock(self.folder, up(newVector3(position.X, self.floor + 0.14, position.Z)), {
		c = state.E.c,
		r0 = 2,
		r = 46,
		dur = 0.75,
		b = 3,
	})
	if self.view and self.view.shake then self.view.shake(0.8) end
end

function functions:heroLeap()
	local position = self.m.F.F.Position
	position = newVector3(position.X, self.floor, position.Z)
	self:flash(0.5)
	self:light(position + Vector3.new(0, 2, 0), state.P.c, 34, 5, 0.5)
	FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = state.P.c, r = 9, hold = 3, fade = 1.4 })
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.14, 0)), {
		c = state.P.c,
		r0 = 1,
		r = 34,
		dur = 0.6,
		b = 2.8,
	})
	FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.2, 0)), {
		c = state.P.l,
		r0 = 1,
		r = 20,
		dur = 0.4,
		b = 2.2,
	})
	FxKit.Pillar(self.folder, position, { c = state.P.c, l = state.P.l, h = 60, w = 6, dur = 0.6 })
	Burst(self.folder, newCFrame(position + Vector3.new(0, 0.5, 0)), {
		{ "dust", 1, { s = 2.8, c = result2 } },
		{ "puff", 24, { c = result2, s = 1.5, sp = 2.6 } },
		{ "streak", 18, { c = state.P.c, l = state.P.l, s = 1.2, sp = 1.4 } },
	}, { size = Vector3.new(4, 0.4, 4) })
	self:chunks(position, { n = 16, speed = 42, size = 0.75, wide = 0.45, dir = Vector3.new(0.35, 0.8, -0.55).Unit })
	for i = 1, 5 do
		task.delay(i * 0.07, function()
			local position = self.live and self.m.vis.F and self.m.chest(self.m.F)
			if position then
				self:ringAir(position, Vector3.yAxis, i + 5, if i % 2 == 0 then state.P.c else state.P.l, 0.4, 2)
				Burst(self.folder, newCFrame(position), {
					{ "spark", 8, { c = state.P.c, l = state.P.l, s = 0.9, sp = 0.6 } },
					{ "wisp", 4, { c = state.P.c, l = state.P.l, s = 0.7 } },
				}, { life = 1.4 })
			end
		end)
	end
end
function functions:sprint(key)
	local entry = self.m[key]
	local vector3 = newVector3(entry.F.Position.X, self.floor, entry.F.Position.Z)
	if entry.F.Position.Y - self.floor < 3 then
		FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), {
			c = state[key].c,
			r0 = 1,
			r = 12,
			dur = 0.32,
		})
		self:dust(vector3 + Vector3.new(0, 0.4, 0), 1.7, 11)
		self:chunks(vector3, { n = 5, speed = 26, size = 0.8 })
	end
	self:ghost(key, 0.36)
end
function functions:leap2()
	for _, v in ipairs({ "E", "P" }) do
		local position = self.m[v].F.Position
		position = newVector3(position.X, self.floor, position.Z)
		FxKit.Shock(self.folder, up(position + Vector3.new(0, 0.12, 0)), {
			c = state[v].c,
			r0 = 1,
			r = 22,
			dur = 0.45,
			b = 2.4,
		})
		FxKit.Crack(self.folder, up(position + Vector3.new(0, 0.06, 0)), { c = state[v].c, r = 8, hold = 2 })
		self:dust(position + Vector3.new(0, 0.4, 0), 2.2, 16)
		self:chunks(position, { n = 10, speed = 40 })
		self:ghost(v, 1.1)
	end
end
function functions:roof()
	self.floor = self.m.stage.Position.Y + 35
end
function functions:cut()
	self.floor = self.m.stage.Position.Y
	for _, ghost in pairs(self.ghosts) do
		ghost.on = 0
	end
end
function functions:thud(key, p)
	local entry = self.m[key]
	local vector3 = newVector3(entry.F.Position.X, self.floor, entry.F.Position.Z)
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), { c = state[key].c, r = 6.5 * p, hold = 2.2 })
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), { c = state[key].c, r0 = 1, r = 14 * p, dur = 0.4 })
	self:dust(vector3 + Vector3.new(0, 0.4, 0), 2.2 * p, 14)
	self:chunks(vector3, { n = 10, speed = 34, size = 1 * p })
end
function functions:zip()
	for _, v in ipairs({ "E", "P" }) do
		local vector3 = newVector3(self.m[v].F.Position.X, self.floor, self.m[v].F.Position.Z)
		FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), { c = state[v].c, r0 = 1, r = 11, dur = 0.3 })
		self:chunks(vector3, { n = 4, speed = 28, size = 0.5 })
		self:ghost(v, 0.4)
	end
	self.dash = { t = 0.36 }
end
function functions:run()
	self:ghost("P", 0.3)
	self.dash = { t = 1.75 }
end

function functions:crater()
	local p = self.m.P
	local vector3 = newVector3(p.F.Position.X, self.floor, p.F.Position.Z)
	self:flash(0.6)
	self:light(vector3 + Vector3.new(0, 3, 0), state.E.c, 32, 5, 0.5)
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0, 0.06, 0)), {
		c = state.E.c,
		r = 10.5,
		hold = 5,
		fade = 1.5,
		cool = 0.9,
	})
	FxKit.Crack(self.folder, up(vector3 + Vector3.new(0.4, 0.1, 0.6)) * CFrame.Angles(0, 1.3, 0), {
		c = state.E.l,
		r = 7,
		hold = 4.5,
		fade = 1.4,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), { c = state.E.c, r0 = 2, r = 24, dur = 0.5, b = 3 })
	Burst(self.folder, newCFrame(vector3 + Vector3.new(0, 0.6, 0)), {
		{ "dust", 1, { s = 3, c = result2 } },
		{ "puff", 22, { c = result2, s = 1.6, sp = 2.6 } },
		{ "smoke", 10, { c = state.E.k, s = 1.2, sp = 1.8 } },
		{ "rock", 18, { c = result, sp = 1.4 } },
	}, { size = Vector3.new(4, 0.5, 4) })
	self:chunks(vector3, { n = 24, speed = 52, size = 1.6, wide = 0.7, spread = 2.2 })
	local random = Random.new(8)
	for i = 1, if self.q > 0.6 then 11 else 6 do
		local angle = i / 11 * 6.28 + random:NextNumber(-0.2, 0.2)
		local number = random:NextNumber(3.6, 6.2)
		local slab = Instance.new("Part")
		slab.Name = "Slab"
		slab.Anchored = true
		slab.CanCollide = false
		slab.CanQuery = false
		slab.CanTouch = false
		slab.CastShadow = false
		slab.Material = Enum.Material.SmoothPlastic
		slab.Color = fromRGB(84, 34, 92):Lerp(fromRGB(40, 22, 60), random:NextNumber(0, 0.8))
		slab.Size = newVector3(random:NextNumber(1.4, 2.6), random:NextNumber(1.2, 2.2), random:NextNumber(0.7, 1.1))
		local position = vector3 + newVector3(math.cos(angle) * number, 0.1, math.sin(angle) * number)
		local cframe = CFrame.lookAt(position, (newVector3(vector3.X, position.Y, vector3.Z)))
			* CFrame.Angles(math.rad(random:NextNumber(24, 48)), 0, random:NextNumber(-0.2, 0.2))
		slab.Parent = self.folder
		FxKit.Run(1.2, function(x)
			local v = x * 1.2
			local product = FxKit.outc(math.min(1, v / 0.12)) * (1 - FxKit.smooth((v - 0.85) / 0.35))
			slab.CFrame = cframe - newVector3(0, (1 - product) * 3.2, 0)
		end, function() slab:Destroy() end)
	end
end

function functions:gather2()
	local p = self.m.P
	local instance = FxKit.Host(self.folder, newCFrame(self.m.chest(p)), Vector3.new(11, 8, 11))
	local result = FxKit.Emit(instance, "streak", {
		c = state.P.c,
		l = state.P.l,
		rate = 80,
		shape = "Sphere",
		inward = true,
		surface = true,
		sp = 0.45,
	})
	local result4 = FxKit.Emit(instance, "wisp", {
		c = state.P.c,
		l = state.P.l,
		rate = 20,
		shape = "Sphere",
		inward = true,
		surface = true,
		s = 0.8,
		sp = 0.7,
	})
	task.delay(0.5, function() result.Enabled, result4.Enabled = false, false end)
	task.delay(2.2, function() instance:Destroy() end)
	self:dim(0.07, 0.4)
end
function functions:burst()
	self:dim(0, 0.15)
	local position = self.m.chest(self.m.P)
	local vector3 = newVector3(position.X, self.floor, position.Z)
	self:flash(1)
	self:light(position, state.P.c, 46, 7, 0.6)
	Burst(self.folder, newCFrame(position), {
		{ "spike", 3, { s = 1.3, l = state.P.l } },
		{ "streak", 34, { c = state.P.c, l = state.P.l, s = 1.5, sp = 1.4 } },
		{ "spark", 40, { c = state.P.c, l = state.P.l, sp = 1.8 } },
		{ "wisp", 16, { c = state.P.c, l = state.P.l, s = 1.1, sp = 2.2 } },
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
		c = state.P.c,
		r0 = 2,
		r = 32,
		dur = 0.6,
		b = 3.2,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.24, 0)), {
		c = state.P.l,
		r0 = 1,
		r = 20,
		dur = 0.42,
		b = 2.6,
	})
	self:ringAir(position, Vector3.zAxis, 17, state.P.c, 0.45, 3)
	self:ringAir(position, Vector3.xAxis, 13, state.P.l, 0.4, 2.4)
	FxKit.Pillar(self.folder, vector3, { c = state.P.c, l = state.P.l, h = 60, w = 9, dur = 0.7 })
	self:chunks(vector3, { n = 16, speed = 50, size = 1, dir = Vector3.new(0, 0.75, 0.65).Unit, wide = 0.55 })
	self:ghost("E", 0.5)
end
function functions:wind()
	local m = self.m
	local instance = FxKit.Host(self.folder, newCFrame(m.chest(m.P) + Vector3.new(0, 3, 0)), Vector3.new(9, 12, 9))
	local result = FxKit.Emit(instance, "streak", {
		c = state.P.c,
		l = state.P.l,
		rate = 95,
		shape = "Sphere",
		inward = true,
		surface = true,
		sp = 0.5,
	})
	local result4 = FxKit.Emit(instance, "mote", {
		c = state.P.c,
		l = state.P.l,
		rate = 40,
		shape = "Box",
		s = 1.1,
		life = 0.8,
	})
	task.delay(0.8, function() result.Enabled, result4.Enabled = false, false end)
	task.delay(2.4, function() instance:Destroy() end)
	local vector3 = newVector3(m.P.F.Position.X, self.floor, m.P.F.Position.Z)
	for i = 0, 3 do
		task.delay(i * 0.2, function()
			if self.live then
				FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.12, 0)), {
					c = if i % 2 == 0 then state.P.c else state.P.l,
					r0 = 1,
					r = i * 2 + 9,
					dur = 0.4,
					b = 2,
				})
			end
		end)
	end
	FxKit.Pillar(self.folder, vector3, { c = state.P.c, l = state.P.l, h = 80, w = 5, dur = 1.1 })
	self:light(m.chest(m.P) + Vector3.new(0, 5, 0), state.P.c, 30, 3.5, 1.2)
	self:dim(0.08, 0.5)
end

function functions:final()
	self:dim(0, 0.12)
	local m = self.m
	local point = m.point or m.chest(m.E)
	local vector3 = newVector3(point.X, self.floor, point.Z)
	self:flash(1)
	self:light(point, state.P.l, 52, 8, 0.7)
	self:sparks(point, 3, false)
	Burst(self.folder, newCFrame(point), {
		{ "hit", 1, { s = 0.9, l = state.P.l } },
		{ "spike", 3, { s = 1.5, l = state.P.l } },
		{ "streak", 40, { c = state.P.c, l = state.P.l, s = 1.6, sp = 1.6 } },
		{ "spark", 50, { c = state.P.c, l = state.P.l, sp = 2 } },
		{ "wisp", 16, { c = state.E.c, l = state.E.l, sp = 2.2 } },
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.14, 0)), {
		c = state.P.c,
		r0 = 2,
		r = 46,
		dur = 0.75,
		b = 3.2,
	})
	FxKit.Shock(self.folder, up(vector3 + Vector3.new(0, 0.24, 0)), {
		c = state.P.l,
		r0 = 1,
		r = 28,
		dur = 0.5,
		b = 2.8,
	})
	FxKit.Crack(self.folder, up(vector3 - Vector3.new(0, -0.06, 5)), { c = state.P.c, r = 7, hold = 5, fade = 1.5 })
	for i = 0, 5 do
		task.delay(i * 0.07, function()
			if self.live then
				self:ringAir(
					point + newVector3(0, i * 0.6, i * 8 + 5),
					Vector3.zAxis,
					i * 3 + 10,
					if i % 2 == 0 then state.P.c else state.P.l,
					0.45,
					3
				)
			end
		end)
	end
	self:chunks(vector3, { n = 26, dir = Vector3.new(0, 0.45, 1).Unit, speed = 62, size = 1.4 })
	Burst(self.folder, newCFrame(vector3 + Vector3.new(0, 0.5, 0)), {
		{ "dust", 1, { s = 3, c = result2 } },
		{ "puff", 20, { c = result2, s = 1.6, sp = 3 } },
	}, { size = Vector3.new(6, 0.4, 4) })
	self.fly = { p = m.chest(m.E), col = state.P }
	self:ghost("E", 0.6)
end
function functions:save()
	self.fly = nil
	local position = self.m.chest(self.m.E)
	local position2 = position - Vector3.new(0, 3.6, 0)
	self:light(position, state.E.c, 34, 5, 0.6)
	FxKit.Shock(self.folder, up(position2), { c = state.E.c, r0 = 1, r = 22, dur = 0.5, b = 3 })
	FxKit.Shock(self.folder, up(position2 + Vector3.new(0, 0.2, 0)), {
		c = state.E.l,
		r0 = 1,
		r = 12,
		dur = 0.36,
		b = 2.4,
	})
	Burst(self.folder, newCFrame(position), {
		{ "wisp", 20, { c = state.E.c, l = state.E.l, s = 1.1, sp = 1.8 } },
		{ "smoke", 16, { c = state.E.k, s = 1.2, sp = 1.3 } },
		{ "bolt", 5, { c = state.E.c, s = 1.4 } },
		{ "streak", 18, { c = state.E.c, l = state.E.l, s = 1.1 } },
	})

	local host = FxKit.Host(self.folder, newCFrame(position2), Vector3.new(4, 0.6, 4))
	self.carry = {
		host = host,
		e = {
			FxKit.Emit(host, "smoke", { c = state.E.k, rate = 16, s = 0.9, sp = 0.5, shape = "Box" }),
			FxKit.Emit(host, "wisp", { c = state.E.c, l = state.E.l, rate = 12, s = 0.7, sp = 0.6, shape = "Box" }),
		},
	}
end
function functions:back()
	local rightHand = self.m.E.A.cf.RightHand
	if not rightHand then return end
	self:ringAir(rightHand.Position, Vector3.zAxis, 5, state.E.c, 0.3, 2.4)
	Burst(self.folder, newCFrame(rightHand.Position), {
		{ "spark", 14, { c = state.E.c, l = state.E.l, s = 0.8, sp = 0.9 } },
		{ "streak", 8, { c = state.E.c, l = state.E.l, s = 0.8 } },
	})
end

function functions:retreat()
	for _, billboardGui in ipairs(self.m.E.A.guis or {}) do
		if billboardGui:IsA("BillboardGui") then
			local size, brightness = billboardGui.Size, billboardGui.Brightness
			FxKit.Run(1.3, function(p)
				local v = 1 + 1.7 * FxKit.smooth(p)
				billboardGui.Size = UDim2.new(size.X.Scale * v, size.X.Offset, size.Y.Scale * v, size.Y.Offset)
				billboardGui.Brightness = brightness * (1 + 1.2 * p)
			end)
		end
	end
end
function functions.shut(self)
	if self.R then self.R.shut = 0 end
end

function functions:fade()
	local swG = self.swG
	if not swG then return end
	self:aura("G", false)
	local m = self.m
	FxKit.Run(0.95, function(p)
		if not swG.model.Parent then return false end
		for _, part in ipairs(swG.model:GetChildren()) do
			if part:IsA("BasePart") and part.Name ~= "Handle" then
				part.LocalTransparencyModifier = FxKit.smooth(p)
			end
		end
		if math.random() < 0.7 then
			Burst(self.folder, newCFrame(m.gold * newVector3(0, (1 + 12 * math.random()) * m.F.k, 0)), {
				{ "mote", 2, { c = state.P.c, l = state.P.l, s = 1.2, life = 0.6 } },
				{
					"spark",
					2,
					{ c = state.P.c, l = state.P.l, s = 0.6, sp = 0.4, set = { Acceleration = Vector3.new(0, 12, 0) } },
				},
			}, { life = 2.4 })
		end
	end)
end
function functions:foot(kind: string, list)
	local _ = self.m[kind]
	local item = list[4] or 0
	if list[1] == "plant" and self.m.real > 1 or list[5] then
		Burst(self.folder, newCFrame(list[3] + Vector3.new(0, 0.15, 0)), {
			{ "puff", if list[5] then 4 else 7, { c = result2, s = 0.7, sp = 0.8 } },
		}, { size = Vector3.new(1.2, 0.1, 1.2), life = 1.6 })
		if list[5] then
			FxKit.Shock(self.folder, up(list[3] + Vector3.new(0, 0.1, 0)), {
				c = if kind == "E" then state.E.c else state.P.c,
				r0 = 0.5,
				r = 4.5,
				dur = 0.24,
				b = 1.3,
			})
		end
	elseif list[1] == "step" and (item > 7 or kind == "E" and self.m.act == "A") then
		Burst(self.folder, newCFrame(list[3] + Vector3.new(0, 0.2, 0)), {
			{ "puff", if item > 14 then 4 else 2, { c = result2, s = math.min(0.5, item * 0.015) + 0.4, sp = 0.5 } },
		}, { life = 1.4 })
	end
end
function DuelFx:cue(key, p, p2, p3)
	local callback = functions[key]
	if callback and self.live then
		local success, result = pcall(callback, self, p, p2, p3)
		if not success then warn("[Eternal] fx " .. key .. ": " .. tostring(result)) end
	end
end

function DuelFx:step(p, dt)
	local m = self.m
	FxKit.Scale = math.clamp(m.warp, 0.12, 1)
	self:_stepDebris(dt)
	self:_stepGhosts(dt)
	local a = self.swE.a
	local swGA = self.swG.a
	if m.vis.E then
		self:_stepRibbon(self.rib.E, m.E.sword, m.time, if m.E.S.bk > 0.5 then 0 else 0.35 + 0.65 * a)
	end
	self:_stepRibbon(self.rib.G, m.gold, m.time, if m.F.S and m.act == "A" and m.t < 14 then 0 else 0.3 + 0.7 * swGA)
	if m.grind then
		self:grind(m.grind)
		m.grind = nil
	end
	if self.hold then
		self.hold.t += dt
		if self.hold.t < self.hold.stop then
			self.hold.n = (self.hold.n or 0) - dt
			if self.hold.n <= 0 then
				self.hold.n = 0.05
				local position = m.F.A.cf.RightHand.Position + Vector3.new(0, 0.25, 0)
				Burst(self.folder, newCFrame(position), {
					{
						"spark",
						3,
						{
							c = state.P.c,
							l = state.P.l,
							s = 0.6,
							sp = 0.8,
							set = { Acceleration = Vector3.new(0, -40, 0) },
						},
					},
					{ "spark", 3, { c = state.E.c, l = state.E.l, s = 0.6, sp = 0.9 } },
					{ "spike", 1, { s = 0.09, l = state.P.l } },
				}, { life = 1 })
			end
		else
			self.hold = nil
		end
	end
	if self.fly then
		local chest = m.chest(m.E)
		local difference = chest - self.fly.p
		if difference.Magnitude > 1 then
			local clamped = math.clamp(math.floor(difference.Magnitude / 3.4), 1, 8)
			for i = 1, clamped do
				local position = self.fly.p:Lerp(chest, i / clamped)
				Burst(self.folder, newCFrame(position), {
					{ "spark", 2, { c = state.P.c, l = state.P.l, s = 1.1, sp = 0.5 } },
					{ "mist", 1, { c = state.P.c, l = state.P.l, s = 0.7, sp = 0.4 } },
					{ "wisp", 1, { c = state.E.c, l = state.E.l, s = 0.6, sp = 0.4 } },
				}, { life = 1.5 })
			end
			if m.act == "A" then
				Burst(self.folder, newCFrame((newVector3(chest.X, self.floor + 0.4, chest.Z))), {
					{ "puff", 3, { c = result2, s = 1.2, sp = 1.2 } },
				}, { size = Vector3.new(4, 0.2, 2), life = 2 })
			end
			self.fly.p = chest
		end
	end
	if self.dash then
		self.dash.t -= dt
		for _, key in ipairs({ "E", "P" }) do
			local position = m[key].F.Position
			Burst(self.folder, newCFrame(position + Vector3.new(0, 0.4, 0)), {
				{ "puff", 2, { c = result2, s = 0.9, sp = 0.9 } },
				{ "streak", 3, { c = state[key].c, l = state[key].l, s = 1, sp = 0.25 } },
			}, { size = Vector3.new(3, 2, 2), life = 1.6 })
		end
		if self.dash.t <= 0 then self.dash = nil end
	end
	local groove = self.groove
	if groove and groove.on then
		local p2 = m.P
		local vector = p2.sword * newVector3(0, 12.6 * p2.k, 0)
		local vector3 = newVector3(vector.X, self.floor + 0.1, vector.Z)
		groove.host.CFrame = CFrame.lookAt(vector3 + Vector3.new(0, 0.1, 0), vector3 + Vector3.new(-1, 0.55, 0))
			* CFrame.Angles(math.rad(-90), 0, 0)
		local difference = vector3 - groove.s0
		if difference.Magnitude > 0.2 then
			local unit = difference.Unit
			local unit2 = unit:Cross(Vector3.yAxis).Unit
			groove.a0.WorldCFrame = CFrame.fromMatrix(groove.s0, unit, unit2)
			groove.a1.WorldCFrame = CFrame.fromMatrix(vector3, unit, unit2)
		end
	end
	if self.carry then
		local chest = m.chest(m.E)
		if m.vis.E and chest then
			self.carry.host.CFrame = newCFrame(chest - Vector3.new(0, 3.8, 0))
		else
			for _, v in ipairs(self.carry.e) do
				v.Enabled = false
			end
			local host = self.carry.host
			self.carry = nil
			task.delay(2, function() host:Destroy() end)
		end
	end
	self:_stepRift(dt)
	local cframe = Workspace.CurrentCamera.CFrame
	for k, list in pairs(self.keys) do
		local entry, entry2 = m[k], m.vis[k]
		local chest = entry2 and m.chest(entry)
		if chest then
			local v = cframe.Position - chest
			v = newVector3(v.X, 0, v.Z)
			local unit = if v.Magnitude > 0.1 then v.Unit else Vector3.zAxis
			local cross = unit:Cross(Vector3.yAxis)
			list[1].h.CFrame = newCFrame(chest + unit * 4.6 + cross * 2.4 + Vector3.new(0, 2.6, 0))
			list[2].h.CFrame = newCFrame(chest - unit * 3.6 - cross * 2.6 + Vector3.new(0, 3.6, 0))
		end
		for _, item in ipairs(list) do
			item.l.Brightness = if chest then item.b else 0
		end
	end

	local grade = self.grade
	grade.b *= math.exp(-p * 13)
	self.dimV = (self.dimV or 0)
		+ ((self.dimTo or 0) - (self.dimV or 0)) * (1 - math.exp(-p / math.max(0.05, (self.dimT or 0.3) * 0.5)))
	self.cc.Brightness = grade.b - self.dimV
	self.cc.Contrast = 0.06 + grade.b * 0.5 + self.dimV * 0.8
	self.cc.Saturation = -self.dimV * 1.5
end
function DuelFx:destroy()
	if not self.live then return end
	self.live = false
	FxKit.Scale = 1
	self:aura("E", false)
	self:aura("G", false)
	self.cc:Destroy()
end
return DuelFx