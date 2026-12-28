local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))

local DivineSky = {}
DivineSky.__index = DivineSky

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(244, 246, 252)
local color2 = Color3.fromRGB(255, 230, 164)
local color3 = Color3.fromRGB(255, 198, 76)
local color4 = Color3.fromRGB(255, 232, 170)
local color5 = Color3.fromRGB(255, 252, 236)
local color6 = Color3.fromRGB(222, 184, 120)
local color7 = Color3.fromRGB(150, 122, 84)
local color8 = Color3.fromRGB(58, 62, 80)
local color9 = Color3.fromRGB(62, 70, 96)
local color10 = Color3.fromRGB(36, 40, 56)

local list = {
	{ y = -5, r0 = 1.1, r1 = 1.75, n = 11, size = 14, speed = 0.22, tint = 0.6, base = 0 },
	{ y = 7, r0 = 1.55, r1 = 2.7, n = 14, size = 19, speed = 0.13, tint = 0.3, base = 0 },
	{ y = -15, r0 = 2.2, r1 = 3.6, n = 15, size = 24, speed = 0.08, tint = 0.1, base = 0.06 },
	{ y = 22, r0 = 0.82, r1 = 1.05, n = 9, size = 10, speed = 0.3, tint = 0.85, base = 0, tunnel = true },
	{ y = 44, r0 = 0.54, r1 = 0.74, n = 7, size = 8, speed = 0.4, tint = 1, base = 0, tunnel = true },
}

function DivineSky.new(parent, base: Vector3, height: number, r: number, options)
	options = options or {}
	local self = setmetatable({}, DivineSky)
	local divineSky = Instance.new("Folder")
	divineSky.Name = "DivineSky"
	divineSky.Parent = parent
	self.folder = divineSky
	self.base = base
	self.height = height
	self.R = r
	self.center = base + Vector3.yAxis * height
	self.cf = CFrame.new(self.center)
	self.lite = options.lite == true
	local random = Random.new(77)
	self.rng = random
	self.spin, self.tick, self.nextArc = 0, 0, 0
	self.s = {
		swirl = 0,
		open = 0,
		glow = 0,
		gold = 0,
		rings = 0,
		motes = 0,
		rays = 0,
		arcs = 0,
		distort = 0,
		storm = 0,
		pillar = 0,
		dim = 0,
		dark = 0,
	}

	self.clouds, self.cparts, self.layerState = {}, {}, {}
	for i, item in ipairs(list) do
		self.layerState[i] = { alpha = -1, tint = -1, parts = {} }
		local count = if self.lite then math.ceil(item.n * 0.6) else item.n
		for j = 1, count do
			local cloud = {
				L = item,
				ang = j / count * (2 * math.pi) + random:NextNumber(-0.25, 0.25),
				rf = random:NextNumber(),
				dy = random:NextNumber(-3, 3),
				blocks = {},
			}
			for k = 1, if self.lite then 2 else 3 do
				local product = item.size * random:NextNumber(0.75, 1.2) * (k == 1 and 1 or 0.62)
				local part = DivineFx.part(divineSky, {
					Name = "Cloud", Material = Enum.Material.SmoothPlastic, Color = color, Transparency = 1,
					Size = Vector3.new(product * 1.5, product * 0.42, product * 0.85),
				})
				local cframe
				if k == 1 then
					cframe = CFrame.new()
				else
					cframe = CFrame.new(
						random:NextNumber(-0.6, 0.6) * item.size,
						random:NextNumber(-0.18, 0.22) * item.size,
						random:NextNumber(-0.5, 0.5) * item.size
					)
						* CFrame.Angles(0, random:NextNumber(-0.5, 0.5), 0)
				end
				table.insert(cloud.blocks, cframe)
				table.insert(self.cparts, part)
				table.insert(self.layerState[i].parts, part)
			end
			table.insert(self.clouds, cloud)
		end
	end
	self.ccfs = table.create(#self.cparts)

	local cframe = CFrame.Angles(0, 0, math.rad(90))
	self.disc = DivineFx.part(divineSky, {
		Name = "HeavenLight", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = color4, Transparency = 1, Size = Vector3.new(0.4, 1, 1),
		CFrame = self.cf * CFrame.new(0, 9, 0) * cframe,
	})
	self.far = DivineFx.part(divineSky, {
		Name = "HeavenCore", Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = color5, Transparency = 1, Size = Vector3.new(0.4, 1, 1),
		CFrame = self.cf * CFrame.new(0, 54, 0) * cframe,
	})
	self.discD, self.discT, self.farT = -1, -1, -1

	self.rayHost = DivineFx.part(divineSky, {
		Name = "HeavenRays",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = self.cf,
	})
	self.rayBeams, self.rayAlpha = {}, -1
	local count = if self.lite then 5 else 9
	for i = 1, count do
		local angle = i / count * (2 * math.pi) + random:NextNumber(-0.2, 0.2)
		local product = r * random:NextNumber(0.15, 0.7)
		local product2 = r * random:NextNumber(0.9, 2.3)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(math.cos(angle) * product, 2, math.sin(angle) * product)
		attachment.Parent = self.rayHost
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(
			math.cos(angle + 0.15) * product2,
			-height * random:NextNumber(0.82, 0.98),
			math.sin(angle + 0.15) * product2
		)
		attachment2.Parent = self.rayHost
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.Segments = 10
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0 = random:NextNumber(4, 8)
		beam.Width1 = random:NextNumber(18, 32)
		beam.Color = ColorSequence.new(color4, color3)
		beam.Transparency = NumberSequence.new(1)
		beam.Enabled = false
		beam.Parent = self.rayHost
		table.insert(self.rayBeams, beam)
	end

	self.rings = {
		{ hoop = DivineFx.hoop(divineSky, {}), rf = 1.04, w = 1.4, tilt = 0.05, sp = 0.4, a = 0.9 },
		{ hoop = DivineFx.hoop(divineSky, {}), rf = 1.32, w = 1, tilt = 0.09, sp = -0.3, a = 0.7 },
		{ hoop = DivineFx.hoop(divineSky, {}), rf = 1.68, w = 0.7, tilt = 0.13, sp = 0.22, a = 0.5 },
	}
	self.pre = DivineFx.hoop(divineSky, {})
	self.waves = DivineFx.waves(divineSky, 3, {})

	self.moteHost = DivineFx.part(divineSky, {
		Name = "HeavenMotes",
		Transparency = 1,
		Size = Vector3.new(r * 1.5, 1, r * 1.5),
		CFrame = self.cf * CFrame.new(0, -2, 0),
	})
	self.motes = DivineFx.emitter(self.moteHost, {
		Texture = DivineFx.SPARK, EmissionDirection = Enum.NormalId.Bottom, Speed = NumberRange.new(9, 17),
		Lifetime = NumberRange.new(5, 8), Size = DivineFx.nseq({ 0, 0, 0.08, 2.4, 0.8, 1.6, 1, 0 }), Transparency = DivineFx.nseq({
			0, 0.15, 0.8, 0.3, 1, 1,
		}),
		LightEmission = 1, LightInfluence = 0,
		Color = ColorSequence.new(color5, color3), SpreadAngle = Vector2.new(5, 5),
		RotSpeed = NumberRange.new(-40, 40), Rotation = NumberRange.new(0, 360),
	})
	self.moteRate = 0

	self.arcHost = DivineFx.part(divineSky, {
		Name = "HeavenArcs",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = self.cf,
	})
	self.bolts = {}
	for i = 1, if self.lite then 1 else 3 do
		self.bolts[i] = DivineFx.bolt(self.arcHost, 7, 0.45, 2, color5, color3)
	end

	self.pillarHost = DivineFx.part(divineSky, {
		Name = "AscensionPillar",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(base),
	})
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 0.5, 0)
	attachment.Parent = self.pillarHost
	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, height + 20, 0)
	attachment2.Parent = self.pillarHost
	self.pillarBeams = {}
	for _, v in ipairs({ { 20, 30, color3, 0.72 }, { 7, 11, color4, 0.42 } }) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.Segments = 12
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0 = v[1]
		beam.Width1 = v[2]
		beam.Color = ColorSequence.new(v[3])
		beam.Transparency = NumberSequence.new(1)
		beam.Enabled = false
		beam.Parent = self.pillarHost
		table.insert(self.pillarBeams, { b = beam, base = v[4] })
	end
	self.pillarAlpha = -1

	local divineAscensionGrade = Instance.new("ColorCorrectionEffect")
	divineAscensionGrade.Name = "DivineAscensionGrade"
	divineAscensionGrade.Parent = Lighting
	self.cc = divineAscensionGrade
	self.lit = { out = Lighting.OutdoorAmbient, amb = Lighting.Ambient }

	self.cel = options.celestial == true
	if self.cel then
		local success, StrikeFx = pcall(require, script.Parent:WaitForChild("StrikeFx"))
		local dustSoft = success and StrikeFx.Tex and StrikeFx.Tex.DustSoft or "rbxassetid://94678041714919"
		local texture = success and StrikeFx.Tex and StrikeFx.Tex.Glint or DivineFx.SPARK
		local function host(name, p, _, y)
			local part = DivineFx.part(divineSky, {
				Name = name,
				Transparency = 1,
				Size = Vector3.new(p * 2, 0.4, p * 2),
				CFrame = self.cf * CFrame.new(0, y, 0),
			})
			return part
		end
		local function em(parent, items, shapePartial)
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
			particleEmitter.ShapePartial = shapePartial
			particleEmitter.EmissionDirection = Enum.NormalId.Top
			particleEmitter.LockedToPart = true
			particleEmitter.Rate = 0
			particleEmitter.Rotation = NumberRange.new(0, 360)
			for k, item in pairs(items) do
				particleEmitter[k] = item
			end
			particleEmitter.Parent = parent
			return particleEmitter
		end
		local h = host("HeavenDust", r * 2.7, 0.42, -2)
		local h2 = host("HeavenDustInner", r * 1.45, 0.6, 6)
		local h3 = host("HeavenGlow", r * 0.6, 0, 10)
		self.dust = {
			outer = {
				h = h,
				sp = 0.05,
				e = em(h, {
					Texture = dustSoft, Color = ColorSequence.new(
						Color3.fromRGB(120, 96, 196),
						Color3.fromRGB(70, 52, 140)
					),
					LightEmission = 0.25, LightInfluence = 0.5, Brightness = 1.2,
					Size = DivineFx.nseq({ 0, r * 1.1, 1, r * 1.9 }), Transparency = DivineFx.nseq({
						0, 1, 0.3, 0.45, 0.75, 0.55, 1, 1,
					}),
					Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(0.2, 1.4), RotSpeed = NumberRange.new(-6, 6),
				}, 0.42),
				rate = if self.lite then 7 else 16,
			},
			inner = {
				h = h2,
				sp = -0.11,
				e = em(h2, {
					Texture = dustSoft, Color = ColorSequence.new(
						Color3.fromRGB(255, 232, 186),
						Color3.fromRGB(206, 176, 255)
					),
					LightEmission = 0.7, LightInfluence = 0.1, Brightness = 1.6,
					Size = DivineFx.nseq({ 0, r * 0.55, 1, r * 1 }), Transparency = DivineFx.nseq({
						0, 1, 0.3, 0.5, 0.75, 0.6, 1, 1,
					}),
					Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.2, 1.2), RotSpeed = NumberRange.new(-10, 10),
				}, 0.6),
				rate = if self.lite then 8 else 20,
			},
			sparks = {
				h = h2,
				sp = -0.11,
				e = em(h2, {
					Texture = texture, Color = ColorSequence.new(color5, Color3.fromRGB(160, 220, 255)), LightEmission = 1, LightInfluence = 0,
					Brightness = 3,
					Size = DivineFx.nseq({ 0, 0, 0.3, 1.4, 1, 0 }), Transparency = DivineFx.nseq({ 0, 0.1, 1, 1 }),
					Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(0.5, 3), SpreadAngle = Vector2.new(40, 40),
				}, 0.55),
				rate = if self.lite then 10 else 26,
			},
			glow = {
				h = h3,
				sp = 0.02,
				e = em(h3, {
					Texture = dustSoft, Color = ColorSequence.new(color5, color4), LightEmission = 1, LightInfluence = 0, Brightness = 2.2,
					Size = DivineFx.nseq({ 0, r * 1.4, 1, r * 1.9 }), Transparency = DivineFx.nseq({
						0, 1, 0.25, 0.35, 0.7, 0.45, 1, 1,
					}),
					Lifetime = NumberRange.new(0.9, 1.4), Speed = NumberRange.new(0.01), RotSpeed = NumberRange.new(-12, 12),
				}, 0),
				rate = if self.lite then 8 else 14,
			},
		}
		self.dustK = -1
	end
	self.lastLit = nil
	self.gradeG, self.gradeD = -1, -1
	return self
end

function DivineSky:RimPoint(angle: number, value: number?)
	local product = self.R * (value or 1) * math.max(self.s.open, 0.3)
	return self.center + Vector3.new(math.cos(angle) * product, 0, math.sin(angle) * product)
end

function DivineSky:Pulse(p: number, value: number?)
	local v = value or 1
	if self.cel then
		local glow = self.dust and self.dust.glow
		if glow then glow.e:Emit(math.floor(4 * v + 0.5)) end
		local sparks = self.dust and self.dust.sparks
		if sparks then sparks.e:Emit(math.floor(14 * v + 0.5)) end
		return
	end
	self.waves:spawn(p, self.cf, self.R * 0.95, self.R * (1.9 + 0.8 * v), 1.7, 2.2 * v, 0.4, 0.8)
end

function DivineSky:_grade(gradeG: number, gradeD: number)
	local dark = self.s.dark or 0
	if
		math.abs(gradeG - self.gradeG) < 0.005
		and math.abs(gradeD - self.gradeD) < 0.005
		and math.abs(dark - (self.gradeK or 0)) < 0.005
	then
		return
	end
	self.gradeG = gradeG
	self.gradeD = gradeD
	self.gradeK = dark
	local cc = self.cc
	cc.TintColor = white:Lerp(Color3.fromRGB(255, 236, 196), gradeG * 0.85)
	cc.Brightness = gradeG * 0.04 - gradeD * 0.07
	cc.Contrast = gradeG * 0.07 + gradeD * 0.04
	cc.Saturation = gradeG * 0.1 - gradeD * 0.15

	if self.cel then return end
	local lit = self.lit
	if self.lastLit then
		if Lighting.OutdoorAmbient ~= self.lastLit.out then lit.out = Lighting.OutdoorAmbient end
		if Lighting.Ambient ~= self.lastLit.amb then lit.amb = Lighting.Ambient end
	end
	Lighting.OutdoorAmbient = lit.out:Lerp(color6, gradeG * 0.4 * (1 - 0.6 * dark)):Lerp(color9, 0.6 * dark)
	Lighting.Ambient = lit.amb:Lerp(color7, gradeG * 0.3 * (1 - 0.6 * dark)):Lerp(color10, 0.5 * dark)
	self.lastLit = { out = Lighting.OutdoorAmbient, amb = Lighting.Ambient }
end

function DivineSky:Step(p: number, dt: number)
	local s, r = self.s, self.R
	self.tick += 1
	self.spin += dt * (1 + 1.6 * s.storm)
	local smoothed = DivineFx.smooth(s.open)

	if self.cel then
		local max = math.max(s.swirl, s.open)
		for k, v in pairs(self.dust) do
			v.h.CFrame = self.cf
				* CFrame.new(0, v.h.Position.Y - self.cf.Position.Y, 0)
				* CFrame.Angles(0, self.spin * v.sp * 6, 0)
			local v2
			if k == "glow" then
				v2 = s.glow * smoothed
			elseif k == "outer" then
				v2 = max * (1 - 0.4 * smoothed)
			else
				v2 = max * (0.4 + 0.6 * smoothed)
			end
			local lastRate = math.floor(v.rate * v2 + 0.5)
			if lastRate ~= v.lastRate then
				if (v.lastRate or 0) == 0 and lastRate > 0 and k ~= "glow" and k ~= "sparks" then
					v.e:Emit(math.floor(v.rate * 1.5))
				end
				v.lastRate = lastRate
				v.e.Rate = lastRate
			end
		end
	end

	if not self.cel and (s.swirl > 0.002 or self.layerState[1].alpha > 0) then
		for i, item in ipairs(list) do
			local entry = self.layerState[i]
			local alpha = if item.tunnel then s.swirl * DivineFx.smooth((s.open - 0.35) / 0.5) else s.swirl
			if math.abs(alpha - entry.alpha) > 0.01 or alpha == 0 and entry.alpha ~= 0 then
				entry.alpha = alpha
				local transparency = 1 - alpha * (1 - item.base)
				for _, part in ipairs(entry.parts) do
					part.Transparency = transparency
				end
			end
			local tint = item.tint * s.glow

			local dk = (s.dark or 0) * (1 - math.clamp(item.tint * 1.6, 0, 1) * math.min(1, s.glow * 1.5))
			if math.abs(tint - entry.tint) > 0.02 or math.abs(dk - (entry.dk or 0)) > 0.02 then
				entry.tint = tint
				entry.dk = dk
				local color11 = color:Lerp(color2, tint):Lerp(color8, dk)
				for _, part in ipairs(entry.parts) do
					part.Color = color11
				end
			end
		end
		if self.tick % 2 == 0 then
			local ccfs, i = self.ccfs, 0
			for _, cloud in ipairs(self.clouds) do
				local l = cloud.L
				local product = r * (l.r0 + (l.r1 - l.r0) * cloud.rf) * (l.tunnel and 1 or 0.32 + 0.68 * smoothed)
				local angle = cloud.ang + l.speed * self.spin
				local cframe = self.cf
					* CFrame.new(math.cos(angle) * product, l.y + cloud.dy, math.sin(angle) * product)
					* CFrame.Angles(0, -angle - math.pi / 2, 0)
				for _, block in ipairs(cloud.blocks) do
					i += 1
					ccfs[i] = cframe * block
				end
			end
			Workspace:BulkMoveTo(self.cparts, ccfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	local discD = 2 * r * math.max(smoothed * 1.02, s.distort * 0.4)
	if math.abs(discD - self.discD) > 0.05 then
		self.discD = discD
		self.disc.Size = Vector3.new(0.4, math.max(discD, 0.1), math.max(discD, 0.1))
		self.far.Size = Vector3.new(0.4, math.max(discD * 0.46, 0.1), math.max(discD * 0.46, 0.1))
	end
	local remaining = if self.cel then 1 else 1 - math.max(0.3 * s.glow * smoothed, 0.1 * s.distort)
	if math.abs(remaining - self.discT) > 0.005 then
		self.discT = remaining
		self.disc.Transparency = remaining
	end
	local remaining2 = if self.cel then 1 else 1 - 0.7 * s.glow * smoothed
	if math.abs(remaining2 - self.farT) > 0.005 then
		self.farT = remaining2
		self.far.Transparency = remaining2
	end

	local rayAlpha = s.rays * smoothed
	if math.abs(rayAlpha - self.rayAlpha) > 0.01 then
		self.rayAlpha = rayAlpha
		local enabled = rayAlpha > 0.01
		local transparency = DivineFx.nseq({ 0, 1, 0.06, 1 - 0.24 * rayAlpha, 0.5, 1 - 0.12 * rayAlpha, 1, 1 })
		for _, rayBeam in ipairs(self.rayBeams) do
			rayBeam.Enabled = enabled
			if enabled then rayBeam.Transparency = transparency end
		end
	end
	if rayAlpha > 0.01 then
		self.rayHost.CFrame = self.cf * CFrame.Angles(0, self.spin * 0.05, 0)
	end

	for _, ring in ipairs(self.rings) do
		local v = if self.cel then 0 else s.rings * ring.a
		if v > 0.01 then
			local angle = self.spin * ring.sp
			ring.hoop:set(
				self.cf * CFrame.Angles(ring.tilt * math.sin(angle), angle * 0.5, ring.tilt * math.cos(angle)),
				r * ring.rf * (0.25 + 0.75 * smoothed),
				ring.w,
				v
			)
		else
			ring.hoop:hide()
		end
	end
	local v = if self.cel then 0 else s.distort * (1 - smoothed) * 0.4
	if v > 0.01 then
		self.pre:set(
			self.cf * CFrame.Angles(math.sin(p * 1.3) * 0.06, p * 0.4, math.cos(p * 1.1) * 0.06),
			r * 0.4 * (math.sin(p * 2.1) * 0.07 + 1),
			0.9,
			v
		)
	else
		self.pre:hide()
	end
	self.waves:step(p)

	local moteRate = math.floor((self.lite and 14 or 36) * s.motes * smoothed + 0.5)
	if moteRate ~= self.moteRate then
		self.moteRate = moteRate
		self.motes.Rate = moteRate
	end

	if s.arcs > 0.02 and smoothed > 0.2 and self.nextArc <= p then
		self.nextArc = p + self.rng:NextNumber(0.18, 0.6) / (0.4 + s.arcs)
		for _, bolt in ipairs(self.bolts) do
			if bolt.untilT <= p then
				local number = self.rng:NextNumber(0, 2 * math.pi)
				bolt.p0 = self:RimPoint(number, self.rng:NextNumber(0.96, 1.08))
					+ Vector3.yAxis * self.rng:NextNumber(-2, 3)
				bolt.p1 = self:RimPoint(
					number + self.rng:NextNumber(0.25, 0.6) * (self.rng:NextNumber() < 0.5 and -1 or 1),
					self.rng:NextNumber(0.96, 1.12)
				)
					+ Vector3.yAxis * self.rng:NextNumber(-3, 4)
				bolt.untilT, bolt.nextJag = p + self.rng:NextNumber(0.09, 0.16), 0
				break
			end
		end
	end
	for _, bolt in ipairs(self.bolts) do
		if p < bolt.untilT and bolt.p0 then
			if bolt.nextJag <= p then
				bolt.nextJag = p + 0.04
				bolt:set(bolt.p0, bolt.p1, self.rng, 0.13, math.clamp((bolt.untilT - p) / 0.12, 0, 1) * 0.5 + 0.5)
			end
		else
			bolt:hide()
		end
	end

	local pillar = s.pillar

	local currentCamera = workspace.CurrentCamera
	if currentCamera and pillar > 0.01 then
		local position = currentCamera.CFrame.Position
		local pillarHostPosition = self.pillarHost.Position
		local magnitude = Vector3.new(position.X - pillarHostPosition.X, 0, position.Z - pillarHostPosition.Z).Magnitude
		local clamped = math.clamp((magnitude - 16) / 22, 0, 1)
		pillar *= clamped * clamped * (3 - clamped * 2)
	end

	if math.abs(pillar - self.pillarAlpha) > 0.01 then
		self.pillarAlpha = pillar
		local enabled = pillar > 0.01
		for _, pillarBeam in ipairs(self.pillarBeams) do
			pillarBeam.b.Enabled = enabled
			if enabled then
				local product = pillar * (1 - pillarBeam.base)
				pillarBeam.b.Transparency = DivineFx.nseq({
					0,
					1 - product * 0.7,
					0.1,
					1 - product,
					0.8,
					1 - product * 0.75,
					1,
					1,
				})
			end
		end
	end

	self:_grade(s.gold, s.dim)
end

function DivineSky:Destroy()
	if self.dead then return end
	self.dead = true

	if self.lastLit then
		if Lighting.OutdoorAmbient == self.lastLit.out then
			Lighting.OutdoorAmbient = self.lit.out
		end
		if Lighting.Ambient == self.lastLit.amb then Lighting.Ambient = self.lit.amb end
	end
	if self.cc then self.cc:Destroy() end
	if self.waves then self.waves:destroy() end
	if self.folder then self.folder:Destroy() end
end

return DivineSky