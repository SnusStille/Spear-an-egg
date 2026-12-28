local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpearVFXKit = require(Shared:WaitForChild("SpearVFXKit"))
local SpearVFX = require(Shared:WaitForChild("SpearVFX"))
local SpearVFXProfiles = require(Shared:WaitForChild("SpearVFXProfiles"))
local SpearVFXCustom = Shared:FindFirstChild("SpearVFXCustom")

local Fx2 = {}
Fx2.__index = Fx2

local color = Color3.fromRGB(255, 206, 110)
local color2 = Color3.fromRGB(255, 244, 214)
local color3 = Color3.fromRGB(104, 92, 120)
local color4 = Color3.fromRGB(14, 12, 24)
local color5 = Color3.fromRGB(236, 246, 255)
local color6 = Color3.fromRGB(255, 214, 130)
local color7 = Color3.fromRGB(214, 160, 74)
local color8 = Color3.fromRGB(238, 234, 248)
local color9 = Color3.fromRGB(130, 186, 255)
local color10 = Color3.fromRGB(255, 226, 160)
local _ = { Color3.fromRGB(244, 240, 252), Color3.fromRGB(214, 200, 244), Color3.fromRGB(236, 190, 84) }

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local ns, cs = SpearVFXKit.ns, SpearVFXKit.cs

local function surfaceFrame(vector3: Vector3, vector: Vector3): CFrame
	local cross = vector:Cross(Vector3.yAxis)
	if cross.Magnitude < 0.001 then cross = vector:Cross(Vector3.xAxis) end
	cross = cross.Unit
	return CFrame.fromMatrix(vector3, cross, vector, cross:Cross(vector))
end

local function customImpactFor(instance)
	local spearVFXProfile = instance:GetAttribute("SpearVFXProfile")
	local spearVFXProfile2 = type(spearVFXProfile) == "string" and SpearVFXProfiles[spearVFXProfile] or nil
	if not spearVFXProfile2 or not spearVFXProfile2.Module or not SpearVFXCustom then return nil end
	local child = SpearVFXCustom:FindFirstChild(spearVFXProfile2.Module)
	local success, result = pcall(function() return child and require(child) end)
	return if success and result and result.Impact then result else nil
end

function Fx2.new(folder)
	return setmetatable({ folder = folder, charges = {}, flights = {}, impacts = {}, waves = {}, chips = {} }, Fx2)
end

function Fx2:Charge(spear, t0: number, t1: number)
	local spear_Head = spear.model:FindFirstChild("Spear_Head", true) or spear.parts[1]
	local light
	if spear_Head then
		local att = SpearVFXKit.att(spear_Head, "AE_ChargeLight")
		light = SpearVFXKit.light(att, color, 6, 0)
	end
	table.insert(self.charges, { spear = spear, t0 = t0, t1 = t1, light = light, state = nil })
end

function Fx2:Flight(spear, tOn: number, tOff: number)
	table.insert(self.flights, { spear = spear, tOn = tOn, tOff = tOff, state = nil })
end

function Fx2:Release(t0: number, tips, dirs, ground: Vector3)
	local wave = { t0 = t0, tips = tips, dirs = dirs, ground = ground, rings = {} }
	for i, tip in ipairs(tips) do
		local ring = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 9, self.folder, {
			CFrame = surfaceFrame(tip, dirs[i]),
			Brightness = 2,
			Color = color2,
			Transparency = 1,
			DoubleSided = true,
		})
		table.insert(wave.rings, ring)
	end
	wave.groundRing = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 34, self.folder, {
		CFrame = CFrame.new(ground + Vector3.new(0, 0.08, 0)),
		Brightness = 1.6,
		Color = color,
		Transparency = 1,
	})
	local part = SpearVFXKit.part("AE_ReleaseHost", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -4000, 0), self.folder)
	wave.att = SpearVFXKit.att(part, "A")
	table.insert(self.waves, wave)
end

local function partOf(size: Vector3, cframe: CFrame, color: Color3, material, parent)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.Transparency = 1
	part.Size = size
	part.CFrame = cframe
	part.Parent = parent
	return part
end

function Fx2:_buildCracks(
	egg,
	hit: Vector3,
	vector: Vector3,
	seed: number,
	count: number,
	p: number,
	p2: number,
	p3: number
)
	local random = Random.new(seed)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { egg:FindFirstChild("Shell", true) or egg }
	local cross = vector:Cross(Vector3.yAxis)
	if cross.Magnitude < 0.001 then cross = vector:Cross(Vector3.xAxis) end
	cross = cross.Unit
	local unit = cross:Cross(vector).Unit
	if unit.Y < 0 then unit = -unit end
	local cracks = {}
	local set = {}

	local x = p2 * 0.4
	local function link(p: number, p4: number, p5: number, p6: number, p7: number, seamK: number)
		local index = math.min(p, p5) * 1_000_000 + math.min(p4, p6) * 1000 + (p == p5 and 1 or 2)
		if set[index] then return end
		set[index] = true
		local flag = p == p5
		local sum = hit + (cross * ((p + p5) / 2) + unit * ((p4 + p6) / 2)) * p2
		local raycastResult = Workspace:Raycast(sum + vector * 3, -vector * 7, raycastParams)
		if not raycastResult then return end
		local normal = raycastResult.Normal
		local difference = cross - normal * cross:Dot(normal)
		local vector_2 = if difference.Magnitude > 0.001 then difference.Unit else cross
		local cframe = CFrame.fromMatrix(raycastResult.Position, vector_2, normal, vector_2:Cross(normal))

		local crack = { d = p7 }
		crack.gap = partOf(
			if flag then Vector3.new(x, 0.3, p2 + x) else Vector3.new(p2 + x, 0.3, x),
			cframe - normal * 0.13,
			color3,
			nil,
			self.folder
		)
		if seamK > 0 then
			local x2 = x * 0.38
			crack.seam = partOf(
				if flag then Vector3.new(x2, 0.3, p2 * 0.85) else Vector3.new(p2 * 0.85, 0.3, x2),
				cframe - normal * 0.12,
				color5,
				Enum.Material.Neon,
				self.folder
			)
			crack.seamK = seamK
		end
		table.insert(cracks, crack)
	end
	local function walk(p: number, p4: number, angle: number, count: number, p5: number, depth: number)
		local v, v2 = p + 0, p4 + 0
		local v3 = p5
		for i = 1, count do
			if random:NextNumber() < 0.28 then angle += math.rad(random:NextNumber(-30, 30)) end
			v += math.cos(angle)
			v2 += math.sin(angle)
			local rounded = math.floor(v + 0.5)
			local rounded2 = math.floor(v2 + 0.5)
			local remaining = 0
			if depth == 0 and i <= p3 then remaining = 1 - (i - 1) / math.max(1, p3) end

			local text = math.abs(math.cos(angle)) >= math.abs(math.sin(angle)) and "x" or "y"
			for _, v4 in ipairs(if text == "x" then { "x", "y" } else { "y", "x" }) do
				if v4 == "x" then
					while p ~= rounded do
						local sign = if p < rounded then 1 else -1
						v3 += p2
						link(p, p4, p + sign, p4, v3, remaining)
						p += sign
					end
				else
					while p4 ~= rounded2 do
						local sign = if p4 < rounded2 then 1 else -1
						v3 += p2
						link(p, p4, p, p4 + sign, v3, remaining)
						p4 += sign
					end
				end
			end
			if depth < 1 and i > 1 and i < count - 1 and random:NextNumber() < 0.16 then
				local sign = if random:NextNumber() < 0.5 then -1 else 1
				walk(
					p,
					p4,
					angle + math.rad(random:NextNumber(40, 65)) * sign,
					math.max(2, (count - i) // 2),
					v3,
					depth + 1
				)
			end
		end
	end
	for i = 1, count do
		local angle = i / count * math.pi * 2 + random:NextNumber(-0.5, 0.5)
		walk(0, 0, angle, p + random:NextInteger(-2, 1), 0, 0)
	end
	return cracks
end

function Fx2:_buildCrater(egg, hit: Vector3, normal: Vector3, p: number, flag: boolean)
	local random = Random.new(p + 77)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { egg }
	local crater = { pits = {}, plates = {} }
	local surfaceFrame2 = surfaceFrame(hit, normal)
	for _ = 1, if flag then 5 else 3 do
		local x = if flag then random:NextNumber(1.1, 1.9) else random:NextNumber(0.7, 1.15)
		local product = (
			surfaceFrame2.RightVector * random:NextNumber(-0.4, 0.4)
			+ surfaceFrame2.LookVector * random:NextNumber(-0.4, 0.4)
		)
			* x
		local cframe = CFrame.fromMatrix(
			hit + product,
			surfaceFrame2.RightVector,
			surfaceFrame2.UpVector,
			surfaceFrame2.LookVector
		)
		table.insert(
			crater.pits,
			partOf(Vector3.new(x, 0.5, x * random:NextNumber(0.6, 1)), cframe - normal * 0.23, color4, nil, self.folder)
		)
	end
	crater.core = partOf(
		Vector3.new(0.55, 0.5, 0.55) * (flag and 1.5 or 1),
		CFrame.fromMatrix(hit, surfaceFrame2.RightVector, surfaceFrame2.UpVector, surfaceFrame2.LookVector)
			- normal * 0.22,
		color5,
		Enum.Material.Neon,
		self.folder
	)
	for i = 1, if flag then 6 else 3 do
		local angle = i / (flag and 6 or 3) * math.pi * 2 + random:NextNumber(-0.4, 0.4)
		local vector = surfaceFrame2.RightVector * math.cos(angle) + surfaceFrame2.LookVector * math.sin(angle)
		local number = if flag then random:NextNumber(1.5, 2.3) else random:NextNumber(1, 1.5)
		local raycastResult = Workspace:Raycast(hit + vector * number + normal * 2.5, -normal * 6, raycastParams)
		if raycastResult then
			local raycastResultNormal = raycastResult.Normal
			local direction = (vector - raycastResultNormal * vector:Dot(raycastResultNormal)).Unit
			local cross = raycastResultNormal:Cross(direction)

			local cframe = CFrame.fromMatrix(raycastResult.Position, cross, raycastResultNormal, -direction)
				* CFrame.Angles(math.rad(-random:NextNumber(9, 16)), 0, 0)
			local x = random:NextNumber(0.8, 1.4) * (flag and 1.25 or 1)
			table.insert(
				crater.plates,
				partOf(
					Vector3.new(x, 0.22, x * random:NextNumber(0.6, 0.9)),
					cframe - raycastResultNormal * 0.06,
					color8,
					nil,
					self.folder
				)
			)
		end
	end
	return crater
end

function Fx2:Impact(t0: number, egg, _, hit: Vector3, normal: Vector3, seed: number, strength: number, small: boolean)
	local flag = strength > 1
	local segs = {}
	local crater
	if egg then
		local success, result = pcall(function()
			local v, v2, v3, v4 = 3, 6, 0.62, 2
			if flag then
				v = 5
				v2 = 9
				v3 = 0.72
				v4 = 4
			elseif small then
				v = 2
				v2 = 4
			end
			return self:_buildCracks(egg, hit, normal, seed * 131 + 9000, v, v2, v3, v4)
		end)
		if success then
			segs = result
		else
			warn("[AdminEvent] cracks:", result)
		end
		local success2, result2 = pcall(function()
			return self:_buildCrater(egg, hit, normal, seed * 131 + 9000, flag)
		end)
		if success2 then
			crater = result2
		else
			warn("[AdminEvent] crater:", result2)
		end
	end

	local random = Random.new(seed + 500)
	local chips = {}
	local vector = normal:Cross(Vector3.yAxis)
	if vector.Magnitude < 0.001 then vector = Vector3.xAxis end
	vector = vector.Unit
	local unit = vector:Cross(normal).Unit
	for i = 1, if flag then 16 elseif small then 3 else 5 do
		local x = random:NextNumber(0.25, if flag then (if i <= 4 then 1.3 else 0.8) else 0.55)
		local part = partOf(
			Vector3.new(x, x * random:NextNumber(0.35, 0.6), x * random:NextNumber(0.6, 1)),
			CFrame.new(0, -4000, 0),
			if random:NextNumber() < 0.75 then color8 else Color3.fromRGB(226, 196, 120),
			nil,
			self.folder
		)
		local angle = random:NextNumber(0, 2 * math.pi)
		local sum = normal * random:NextNumber(7, if flag then 17 else 13)
			+ (vector * math.cos(angle) + unit * math.sin(angle)) * random:NextNumber(3, 7)
		table.insert(chips, {
			part = part,
			v = sum,
			spin = Vector3.new(random:NextNumber(-10, 10), random:NextNumber(-10, 10), random:NextNumber(-10, 10)),
			life = random:NextNumber(0.5, 0.85),
		})
	end

	local part = SpearVFXKit.part(
		"AE_ImpactHost",
		Vector3.new(0.2, 0.2, 0.2),
		surfaceFrame(hit + normal * 0.35, normal),
		self.folder
	)
	local att = SpearVFXKit.att(part, "A")
	local light = SpearVFXKit.light(att, color5, 0, 0)
	local maxD = 0
	for _, seg in ipairs(segs) do
		maxD = math.max(maxD, seg.d)
	end
	table.insert(self.impacts, {
		maxD = maxD,
		t0 = t0,
		egg = egg,
		hit = hit,
		normal = normal,
		strength = strength,
		small = small,
		segs = segs,
		crater = crater,
		chips = chips,
		att = att,
		light = light,
		seed = seed,
	})
end

local function burst(impact)
	local flag = impact.strength > 1
	local v = impact.small and not flag
	local att = impact.att
	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(Color3.fromRGB(240, 246, 255)), Burst = 1, Size = ns(0, if flag then 10 else 5, 1, if flag then 15 else 7.5),
		Transparency = ns(0, 0, 1, 1), Lifetime = NumberRange.new(0.09, 0.12), Brightness = if flag then 7 else 5, ZOffset = 1,
	})
	if flag then
		SpearVFXKit.emitter(att, {
			Name = "Shock", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color10), Burst = 1, Size = ns(0, 12, 1, 30),
			Transparency = ns(0, 0.35, 1, 1), Lifetime = NumberRange.new(0.35, 0.4), Brightness = 2.2, ZOffset = -1,
		})
		SpearVFXKit.emitter(att, {
			Name = "FlashGold", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color6), Burst = 1, Size = ns(0, 7, 1, 13),
			Transparency = ns(0, 0.15, 1, 1), Lifetime = NumberRange.new(0.22, 0.28),
			Brightness = 3.5,
		})
	end

	SpearVFXKit.emitter(att, {
		Name = "Streaks", Texture = SpearVFXKit.Tex.Streak, Color = ColorSequence.new(Color3.fromRGB(245, 250, 255), color9), Burst = if flag
			then 56
			elseif v then 8
			else 16,
		Size = ns(0, if flag then 0.75 else 0.5, 1, 0), Transparency = ns(0, 0, 0.7, 0.2, 1, 1), Lifetime = NumberRange.new(0.14, if flag then 0.34 else 0.26),
		Speed = NumberRange.new(if flag then 60 else 45, if flag then 120 else 85), Spread = if flag then 34 else 26, Drag = 7, Brightness = 6,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = ns(0, -1.6, 1, -0.6),
	})
	SpearVFXKit.emitter(att, {
		Name = "Gold", Texture = SpearVFXKit.Tex.Spark, Color = cs(color6), Burst = if flag then 22
			elseif v then 5
			else 10,
		Size = ns(0, if flag then 0.45 else 0.32, 1, 0), Transparency = ns(0, 0, 0.8, 0.3, 1, 1), Lifetime = NumberRange.new(0.45, if flag then 0.95 else 0.75),
		Speed = NumberRange.new(16, if flag then 46 else 34), Spread = 62, Drag = 2.2, Acceleration = Vector3.new(0, -60, 0), Brightness = 4,
	})
	SpearVFXKit.emitter(att, {
		Name = "ShellDust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(Color3.fromRGB(232, 228, 242)), Burst = if flag
			then 12
			elseif v then 3
			else 6,
		Size = ns(0, if flag then 2.4 else 1.4, 1, if flag then 8 else 4.5), Transparency = ns(0, 0.5, 1, 1), Lifetime = NumberRange.new(0.6, if flag then 1.2 else 0.95),
		Speed = NumberRange.new(4, if flag then 12 else 9),
		Spread = 45,
		Drag = 4,
		Acceleration = Vector3.new(0, -2, 0),
		LightEmission = 0,
		LightInfluence = 1,
	})

	impact.leak = SpearVFXKit.emitter(att, {
		Name = "Leak", Texture = SpearVFXKit.Tex.GlowSoft, Color = ColorSequence.new(color10, Color3.fromRGB(255, 196, 110)), Rate = 0,
		Size = ns(0, if flag then 1.4 else 0.9, 1, if flag then 3.2 else 2.2), Transparency = ns(0, 0.78, 0.4, 0.82, 1, 1), Lifetime = NumberRange.new(0.9, 1.4),
		Speed = NumberRange.new(0.5, 1.4),
		Spread = 25,
		Brightness = 1.4,
		ZOffset = -0.5,
	})
end

function Fx2:Update(p: number)
	local now = os.clock()

	for _, charge in ipairs(self.charges) do
		local flag = p >= charge.t0 and p < charge.t1
		if flag and not charge.state and charge.spear.visible then
			pcall(function() charge.spear.model:SetAttribute("AE_FxBusy", true) end)
			local success, result = pcall(SpearVFX.StartIdle, charge.spear.model)
			charge.state = if success and result then result else false
		elseif not flag and charge.state then
			pcall(function() charge.state:Destroy() end)
			charge.state = nil
			pcall(function() charge.spear.model:SetAttribute("AE_FxBusy", nil) end)
		end
		if charge.state then pcall(function() charge.state:Update(now) end) end
		if charge.light then
			local v = if flag then smooth((p - charge.t0) / (charge.t1 - charge.t0)) else 0
			charge.light.Brightness = 2.6 * v
			charge.light.Range = 5 + 7 * v
		end
	end

	for _, flight in ipairs(self.flights) do
		local flag = p >= flight.tOn and p < flight.tOff
		if flag and flight.state == nil then
			pcall(function() flight.spear.model:SetAttribute("AE_FxBusy", true) end)
			local success, result = pcall(SpearVFX.StartFlight, flight.spear.model, true)
			flight.state = if success and result then result else false
		elseif not flag and flight.state then
			pcall(function() flight.state:Stop() end)
			flight.state = false
			pcall(function() flight.spear.model:SetAttribute("AE_FxBusy", nil) end)
		end
		if flight.state then pcall(function() flight.state:Update() end) end
		if not flag and p < flight.tOn and flight.state == false then flight.state = nil end
	end

	for _, wave in ipairs(self.waves) do
		local difference = p - wave.t0
		if difference >= 0 and difference < 0.3 and not wave.fired then
			wave.fired = true
			for _, worldPosition in ipairs(wave.tips) do
				wave.att.WorldPosition = worldPosition
				SpearVFXKit.emitter(wave.att, {
					Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color2), Burst = 1, Size = ns(0, 2.5, 1, 0.6),
					Transparency = ns(0, 0.1, 1, 1), Lifetime = NumberRange.new(0.16, 0.22),
					Brightness = 2,
				})
			end

			wave.att.WorldPosition = wave.ground + Vector3.new(0, 0.4, 0)
			SpearVFXKit.emitter(wave.att, {
				Name = "Dust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(Color3.fromRGB(226, 222, 206)), Burst = 10, Size = ns(0, 2, 1, 6),
				Transparency = ns(0, 0.55, 1, 1), Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(10, 16), Spread = 85, Drag = 4,
				LightEmission = 0, LightInfluence = 1,
				Direction = Enum.NormalId.Top,
			})
		end
		for _, ring in ipairs(wave.rings) do
			local clamp01_2 = clamp01(difference / 0.38)
			SpearVFXKit.setGlyph(
				ring,
				0.12 + 0.88 * SpearVFXKit.outCubic(clamp01_2),
				if difference < 0 or clamp01_2 >= 1 then 1 else 0.25 + 0.75 * clamp01_2
			)
		end
		local clamp01_2 = clamp01(difference / 0.7)
		SpearVFXKit.setGlyph(
			wave.groundRing,
			0.15 + 0.85 * SpearVFXKit.outCubic(clamp01_2),
			if difference < 0 or clamp01_2 >= 1 then 1 else 0.35 + 0.65 * clamp01_2
		)
	end

	local parts = {}
	local cframes = {}
	for _, impact in ipairs(self.impacts) do
		local difference = p - impact.t0
		local flag = impact.strength > 1
		if difference >= 0 and not impact.fired and difference < 0.4 then
			impact.fired = true
			burst(impact)
		elseif difference < 0 and impact.fired then
			impact.fired = false
		end

		if impact.light then
			if difference < 0 then
				impact.light.Brightness = 0
			else
				local v = math.exp(-difference * 14)
				local v2 = (difference - 0.1) / 0.5
				local product = smooth(v2) * (math.sin(p * 5.3 + impact.seed) * 0.25 * math.sin(p * 2.1) + 0.55)
				impact.light.Brightness = (flag and 12 or 7) * v + (flag and 1.1 or 0.6) * product
				impact.light.Range = (flag and 26 or 16) * v + (flag and 12 or 7) * (1 - v)
				impact.light.Color = color5:Lerp(color10, smooth(difference / 0.35))
			end
		end
		if impact.leak then
			impact.leak.Enabled = difference > 0.15
			impact.leak.Rate = (flag and 5 or impact.small and 0 or 2.5) * SpearVFXKit.RateScale
		end

		for _, chip in ipairs(impact.chips) do
			if difference >= 0 and difference < chip.life then
				local position = impact.hit
					+ impact.normal * 0.4
					+ chip.v * difference
					+ Vector3.new(0, -52, 0) * (difference * difference * 0.5)
				local part = chip.part
				local v = (difference - (chip.life - 0.2)) / 0.2
				part.Transparency = smooth(v)
				table.insert(parts, chip.part)
				table.insert(
					cframes,
					CFrame.new(position)
						* CFrame.Angles(chip.spin.X * difference, chip.spin.Y * difference, chip.spin.Z * difference)
				)
				chip.shown = true
			elseif chip.shown then
				chip.shown = false
				chip.part.Transparency = 1
			end
		end

		if difference >= 0 then
			impact.hidden = false
			local crater = impact.crater
			if crater and not impact.craterOn then
				impact.craterOn = true
				for _, pit in ipairs(crater.pits) do
					pit.Transparency = 0
				end
				for _, plate in ipairs(crater.plates) do
					plate.Transparency = 0
				end
			end
			if crater and crater.core then
				local alpha = math.exp(-difference * 3)
				crater.core.Transparency = 0.1
				crater.core.Color = color7:Lerp(if flag then color6:Lerp(color5, 0.5) else color5, alpha)
			end
			if not impact.done then
				local v = (impact.maxD + 0.6) * (1 - math.exp(-difference * (flag and 2.4 or 3.2))) / 0.95
				local flag2 = true
				for _, seg in ipairs(impact.segs) do
					local difference2 = v - seg.d
					if difference2 < 0 then
						flag2 = false
						seg.gap.Transparency = 1
						if seg.seam then seg.seam.Transparency = 1 end
					else
						seg.gap.Transparency = 0
						if seg.seam then
							local v2 = difference2 / 2.6
							local remaining = 1 - smooth(v2)
							local lerpedColor = color7:Lerp(Color3.fromRGB(10, 14, 30), 0.35 * (1 - seg.seamK))
							seg.seam.Transparency = 0.05 + 0.3 * (1 - remaining)
							seg.seam.Color = lerpedColor:Lerp(
								if flag then color6:Lerp(color5, 0.6) else color5,
								remaining * (0.55 + 0.45 * seg.seamK)
							)
							if remaining > 0 then flag2 = false end
						end
					end
				end
				if flag2 and difference > 1.2 then impact.done = true end
			end
		elseif not impact.hidden then
			impact.hidden = true
			impact.done = false
			impact.craterOn = false
			for _, seg in ipairs(impact.segs) do
				seg.gap.Transparency = 1
				if seg.seam then seg.seam.Transparency = 1 end
			end
			local crater = impact.crater
			if crater then
				for _, pit in ipairs(crater.pits) do
					pit.Transparency = 1
				end
				for _, plate in ipairs(crater.plates) do
					plate.Transparency = 1
				end
				if crater.core then crater.core.Transparency = 1 end
			end
		end
	end
	self:_eggLookUpdate(p)
	if #parts > 0 then
		pcall(function() Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end)
	end
end

function Fx2:EggLook(instance, tOn: number, tFinal: number)
	if not instance then return end
	local _, size = instance:GetBoundingBox()
	local pivot = instance:GetPivot()
	local unit = Vector3.new(pivot.LookVector.X, 0, pivot.LookVector.Z).Unit
	local target = pivot.Position + Vector3.yAxis * (size.Y * 0.47)
	local folder = self.folder
	local function spot(position: Vector3, color: Color3, angle: number)
		local part = SpearVFXKit.part(
			"AE_EggLight",
			Vector3.new(0.2, 0.2, 0.2),
			CFrame.lookAt(position, target),
			folder
		)
		local spotLight = Instance.new("SpotLight")
		spotLight.Face = Enum.NormalId.Front
		spotLight.Color = color
		spotLight.Range = 60
		spotLight.Angle = angle
		spotLight.Brightness = 0
		spotLight.Shadows = false
		spotLight.Parent = part
		return spotLight
	end
	local adminEventEggGrade = Instance.new("ColorCorrectionEffect")
	adminEventEggGrade.Name = "AdminEventEggGrade"
	adminEventEggGrade.Parent = Workspace.CurrentCamera
	self.eggLook = {
		tOn = tOn, tFinal = tFinal, cc = adminEventEggGrade,
		key = spot(target + unit * 34 - Vector3.yAxis * (size.Y * 0.38), Color3.fromRGB(255, 222, 170), 80),
		rim = spot(target - unit * 26 + Vector3.yAxis * (size.Y * 0.62), Color3.fromRGB(196, 222, 255), 70),
	}
end

function Fx2:_eggLookUpdate(p: number)
	local eggLook = self.eggLook
	if not eggLook then return end
	local v = (p - eggLook.tOn) / 1.2
	local alpha = smooth(v)
	local v2 = 0
	if eggLook.tFinal <= p then v2 = math.exp(-(p - eggLook.tFinal) * 11) end
	eggLook.cc.Contrast = 0.16 * alpha
	eggLook.cc.Saturation = 0.08 * alpha
	eggLook.cc.Brightness = -0.05 * alpha + v2 * 0.32
	eggLook.cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 246, 232), alpha)
	eggLook.key.Brightness = 2.4 * alpha + v2 * 4
	eggLook.rim.Brightness = 1.6 * alpha
end

function Fx2:Destroy()
	if self.eggLook and self.eggLook.cc then self.eggLook.cc:Destroy() end
	self.eggLook = nil
	for _, charge in ipairs(self.charges) do
		if charge.state then pcall(function() charge.state:Destroy() end) end
	end
	for _, flight in ipairs(self.flights) do
		if flight.state then pcall(function() flight.state:Stop() end) end
	end
end

return Fx2