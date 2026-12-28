local EggStrike = require(script.Parent:WaitForChild("EggStrike"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local EggStrikeTier = setmetatable({}, { __index = EggStrike })
EggStrikeTier.__index = EggStrikeTier

local identity = CFrame.identity
local NS = StrikeFx.NS
local Aim = StrikeFx.Aim
local Tex = StrikeFx.Tex
local function rgb(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function seg(p, p2, p3)
	return clamp01((p - p2) / (p3 - p2))
end

local pals = {
	Legendary = {
		core = rgb(255, 246, 214),
		glow = rgb(255, 200, 84),
		deep = rgb(222, 140, 30),
		dust = rgb(255, 222, 150),
		light = rgb(255, 214, 120),
		le = 0.9,
	},
	Mythic = {
		core = rgb(255, 214, 204),
		glow = rgb(232, 36, 54),
		deep = rgb(118, 8, 22),
		dust = rgb(120, 34, 40),
		light = rgb(255, 8, 36),
		le = 0.12,
	},
}

function EggStrikeTier.new(p)
	local eggStrike = EggStrike.new(p)
	setmetatable(eggStrike, EggStrikeTier)
	local cfg = p.cfg
	eggStrike.tier = cfg.Tier or "Legendary"
	eggStrike.pal = pals[eggStrike.tier] or pals.Legendary
	eggStrike.nextA, eggStrike.nextB = 0, 0
	eggStrike.trails = {}
	if eggStrike.tier == "Mythic" and cfg.LeapExtra then
		eggStrike.Pr += eggStrike.away * cfg.LeapExtra
		eggStrike.walkDur = math.clamp(
			(eggStrike.Pidle - Vector3.new(eggStrike.Pr.X, eggStrike.gy, eggStrike.Pr.Z)).Magnitude / 3.2,
			0.7,
			1.6
		)
	end
	return eggStrike
end

function EggStrikeTier:_punct()
	local e = self.E
	local cframe = e:EggCF()
	local product = cframe * (e.pivot:Inverse() * e.P)
	local worldVector = cframe:VectorToWorldSpace(e.pivot:VectorToObjectSpace(e.normal))
	return product, worldVector
end

function EggStrikeTier:_mote(
	vector3: Vector3,
	unit: Vector3,
	color: Color3,
	p: number,
	max: number,
	max2: number,
	value: number?
)
	self.fx:emit(Aim(vector3, unit), {
		Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 2.2, Color = ColorSequence.new(color),
		Size = NS({ { 0, 0 }, { 0.2, p }, { 1, 0 } }), Transparency = NS({ { 0, 0.15 }, { 0.7, 0.35 }, { 1, 1 } }),
		Lifetime = NumberRange.new(max2 * 0.8, max2), Speed = NumberRange.new(max * 0.7, max), SpreadAngle = Vector2.new(28, 28), Drag = 1.5,
		Rotation = NumberRange.new(-30, 30), RotSpeed = NumberRange.new(-40, 40),
		ZOffset = 1,
	}, value or 1)
end
function EggStrikeTier:_wisp(
	vector3: Vector3,
	vector3_2: Vector3,
	glow: Color3,
	p: number,
	max: number,
	max2: number,
	value: number?
)
	self.fx:emit(Aim(vector3, vector3_2), {
		Texture = Tex.DustSoft, LightEmission = self.pal.le or 0.9, LightInfluence = 0.05, Brightness = 2.4, Color = ColorSequence.new(glow),
		Size = NS({ { 0, p * 0.4 }, { 1, p * 1.4 } }), Transparency = NS({
			{ 0, 1 },
			{ 0.15, 0.4 },
			{ 0.6, 0.62 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(max2 * 0.8, max2), Speed = NumberRange.new(max * 0.6, max), SpreadAngle = Vector2.new(20, 20), Drag = 2.5,
		Acceleration = Vector3.new(0, 1.2, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25),
		ZOffset = 0.5,
	}, value or 1)
end

function EggStrikeTier:_smoke(
	vector3: Vector3,
	vector3_2: Vector3,
	color: Color3,
	p: number,
	max: number,
	max2: number,
	value: number?
)
	self.fx:emit(Aim(vector3, vector3_2), {
		Texture = Tex.DustSoft, LightEmission = 0, LightInfluence = 0.25, Brightness = 1, Color = ColorSequence.new(color),
		Size = NS({ { 0, p * 0.5 }, { 1, p * 1.6 } }), Transparency = NS({
			{ 0, 1 },
			{ 0.12, 0.35 },
			{ 0.6, 0.6 },
			{ 1, 1 },
		}),
		Lifetime = NumberRange.new(max2 * 0.8, max2), Speed = NumberRange.new(max * 0.6, max), SpreadAngle = Vector2.new(22, 22), Drag = 2.2,
		Acceleration = Vector3.new(0, 1.6, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20),
		ZOffset = 0,
	}, value or 1)
end
function EggStrikeTier:_streaks(
	vector3: Vector3,
	vector3_2: Vector3,
	color: Color3,
	p: number,
	max: number,
	p2: number,
	value: number?
)
	self.fx:emit(Aim(vector3, vector3_2), {
		Texture = Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 0.8, LightInfluence = 0.1,
		Brightness = 2.4,
		Color = ColorSequence.new(color),
		Size = NS({ { 0, p * 0.3 }, { 1, p * 0.06 } }), Squash = NS({ { 0, -1.8 }, { 1, -0.6 } }),
		Transparency = NS({ { 0, 0.1 }, { 1, 1 } }), Lifetime = NumberRange.new(0.18, 0.3), Speed = NumberRange.new(max * 0.65, max),
		SpreadAngle = Vector2.new(value or 14, value or 14),
		Drag = 6,
		ZOffset = 1,
	}, p2)
end
function EggStrikeTier:_dust(vector3: Vector3, vector3_2: Vector3, color: Color3, p: number, p2: number, options)
	options = options or {}
	self.fx:emit(Aim(vector3, vector3_2), {
		Texture = Tex.DustPuff, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Color = ColorSequence.new(color), LightInfluence = options.li or 0.5, LightEmission = options.le or 0.15, Brightness = options.br
			or 1.3,
		Size = NS({
			{ 0, (options.s0 or 0.7) * p },
			{ 0.35, (options.s1 or 2.4) * p * 0.85 },
			{ 1, (options.s1 or 2.4) * p },
		}),
		Transparency = NS({ { 0, 0.3 }, { 0.12, 0.1 }, { 0.6, 0.45 }, { 1, 1 } }),
		Lifetime = NumberRange.new(options.l0 or 0.9, options.l1 or 1.3), Speed = NumberRange.new(options.v0 or 7, options.v1 or 14),
		SpreadAngle = Vector2.new(options.spread or 180, options.spread or 180), Drag = options.drag or 4.2, Acceleration = options.acc
			or Vector3.new(0, 1.4, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), ZOffset = options.z or 0.5,
		TimeScale = 0.9,
	}, p2, options.delay)
end
function EggStrikeTier:_inward(vector3: Vector3, p: number, color: Color3, p2: number, kind: string)
	local angle = math.random() * math.pi * 2
	local y = (math.random() - 0.25) * 0.9
	local unit = Vector3.new(math.cos(angle), y, math.sin(angle)).Unit
	local sum = vector3 + unit * p

	local min = p / 0.55
	if kind == "dust" then
		self.fx:emit(Aim(sum, -unit), {
			Texture = Tex.DustSoft, LightEmission = 0.2, LightInfluence = 0.6, Brightness = 1.2, Color = ColorSequence.new(color),
			Size = NS({ { 0, p2 * 1.4 }, { 1, p2 * 0.3 } }), Transparency = NS({ { 0, 1 }, { 0.3, 0.55 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.55), Speed = NumberRange.new(min), Drag = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		}, 1)
	elseif kind == "mote" then
		self.fx:emit(Aim(sum, -unit), {
			Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 2, Color = ColorSequence.new(color),
			Size = NS({ { 0, 0 }, { 0.4, p2 * 0.22 }, { 1, p2 * 0.05 } }), Transparency = NS({ { 0, 0.4 }, { 1, 0.9 } }),
			Lifetime = NumberRange.new(0.55), Speed = NumberRange.new(min),
			Drag = 0,
		}, 1)
	else
		self.fx:emit(Aim(sum, -unit), {
			Texture = Tex.Streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90), LightEmission = 0.9,
			LightInfluence = 0, Brightness = 2.6,
			Color = ColorSequence.new(color),
			Size = NS({ { 0, p2 * 0.08 }, { 0.5, p2 * 0.26 }, { 1, p2 * 0.05 } }), Squash = NS({ { 0, -2 }, { 1, -1 } }),
			Transparency = NS({ { 0, 1 }, { 0.25, 0.2 }, { 1, 0.9 } }), Lifetime = NumberRange.new(0.55), Speed = NumberRange.new(min),
		}, 1)
	end
end
function EggStrikeTier:_flash(position: Vector3, color: Color3, range: number, brightness: number, duration: number)
	local attachment = Instance.new("Attachment")
	attachment.WorldCFrame = CFrame.new(position)
	attachment.Parent = self.fx.anchor
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = range
	pointLight.Brightness = brightness
	pointLight.Shadows = false
	pointLight.Parent = attachment
	TweenService:Create(pointLight, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Brightness = 0,
	}):Play()
	task.delay(duration + 0.05, function() attachment:Destroy() end)
end
function EggStrikeTier:_glowLight()
	if self.glowL then return self.glowL end
	local attachment = Instance.new("Attachment")
	attachment.Parent = self.fx.anchor
	local pointLight = Instance.new("PointLight")
	pointLight.Color = self.pal.light
	pointLight.Brightness = 0
	pointLight.Range = 8 * self.k
	pointLight.Shadows = false
	pointLight.Parent = attachment
	self.glowA = attachment
	self.glowL = pointLight
	return pointLight
end
function EggStrikeTier:_flows(p0: Vector3, glow: Color3, count: number, p: number, p2: number)
	for i = 1, count do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = 1
		part.Size = Vector3.new(0.2, 0.2, 0.2)
		part.CFrame = CFrame.new(p0)
		local y = 0.3 * self.k
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, y, 0)
		attachment.Parent = part
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0, -y, 0)
		attachment2.Parent = part
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.FaceCamera = true
		trail.LightEmission = 0.8
		trail.LightInfluence = 0
		trail.Lifetime = 0.55
		trail.MinLength = 0.02
		trail.Color = ColorSequence.new(self.pal.core, glow)
		trail.WidthScale = NS({ { 0, 1 }, { 1, 0 } })
		trail.Transparency = NS({ { 0, 0.15 }, { 0.5, 0.5 }, { 1, 1 } })
		trail.Parent = part
		part.Parent = self.ctx.folder
		table.insert(self.trails, {
			part = part, tr = trail, p0 = p0, t0 = os.clock(), dur = p2 * (0.8 + 0.4 * math.random()),
			a0 = i / count * math.pi * 2 + math.random() * 0.6, spin = (i % 2 == 0 and 1 or -1) * (2.2 + math.random()),
			h = p * (0.7 + 0.5 * math.random()), r = (0.6 + 0.8 * math.random()) * self.E.Rs,
		})
	end
end
function EggStrikeTier:_stepFlows()
	local now = os.clock()
	for i = #self.trails, 1, -1 do
		local trail = self.trails[i]
		local progress = (now - trail.t0) / trail.dur
		if progress >= 1 or not trail.part.Parent then
			trail.tr.Enabled = false
			local part = trail.part
			task.delay(0.6, function() part:Destroy() end)
			table.remove(self.trails, i)
		else
			local remaining = 1 - (1 - progress) ^ 2
			local angle = trail.a0 + trail.spin * remaining
			local product = trail.r * (0.4 + 1.3 * remaining)
			trail.part.CFrame = CFrame.new(
				trail.p0 + Vector3.new(math.cos(angle) * product, trail.h * remaining, math.sin(angle) * product)
			)
		end
	end
end
function EggStrikeTier:_impactFrame()
	local eggStrikeImpactFrame = Instance.new("ColorCorrectionEffect")
	eggStrikeImpactFrame.Name = "EggStrikeImpactFrame"
	eggStrikeImpactFrame.Brightness, eggStrikeImpactFrame.Contrast, eggStrikeImpactFrame.Saturation, eggStrikeImpactFrame.TintColor = 0.08, 0.95, -0.85, rgb(255, 196, 196)
	eggStrikeImpactFrame.Parent = Lighting
	self.impactCC = eggStrikeImpactFrame
	task.delay(0.075, function()
		if eggStrikeImpactFrame.Parent then
			eggStrikeImpactFrame.Brightness, eggStrikeImpactFrame.Contrast, eggStrikeImpactFrame.Saturation = 0, 0.2, -0.2
			TweenService:Create(eggStrikeImpactFrame, TweenInfo.new(0.22), {
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1),
			}):Play()
			task.delay(0.25, function() eggStrikeImpactFrame:Destroy() end)
		end
	end)
end

function EggStrikeTier:_legendary(p: number, _: number)
	local cfg = self.ctx.cfg
	local e = self.E
	local k = self.k
	local pal = self.pal
	local sfx = self.ctx.sfx
	local glowLight = self:_glowLight()
	local punct, worldVector = self:_punct()
	if self.glowA then self.glowA.WorldCFrame = CFrame.new(punct + worldVector * 0.4) end
	if p >= cfg.Grab and p < cfg.Free then
		local result = seg(p, cfg.Grab, cfg.Yank)
		glowLight.Brightness = 0.4 + 2.2 * result * result
		glowLight.Range = (6 + 4 * result) * k
		if self.nextA <= p then
			self.nextA = p + (0.12 - 0.08 * result)
			self:_mote(
				punct + worldVector * 0.15,
				(worldVector + Vector3.new(0, 0.6, 0)).Unit,
				pal.glow:Lerp(pal.core, math.random() * 0.5),
				(0.26 + 0.16 * result) * k,
				1.2 + 1.8 * result,
				1
			)
			self:_wisp(
				punct + worldVector * 0.1,
				(worldVector + Vector3.new(0, 0.4, 0)).Unit,
				pal.glow,
				(0.7 + 0.5 * result) * k,
				0.8 + result,
				1
			)
		end
		local heave = cfg.Heave or cfg.Brace
		if heave <= p then
			local result2 = seg(p, heave, cfg.Yank)
			if self.nextB <= p then
				self.nextB = p + (0.11 - 0.06 * result2)
				self:_inward(punct - e.d * 0.6, (2 + 0.6 * result2) * k, pal.glow:Lerp(pal.core, 0.35), k, "streak")
				if math.random() < 0.5 then
					self:_inward(punct - e.d * 0.4, 1.6 * k, pal.glow, k, "mote")
				end
				if math.random() < 0.35 then
					self.fx:groundPuffs(self.Pg, 0.5, 2, self.groundCol:Lerp(rgb(236, 226, 204), 0.6), k * 0.8, {
						s0 = 0.4,
						s1 = 1.2,
						v0 = 1.5,
						v1 = 3,
						tm = 0.45,
					})
				end
			end
			self:_once(
				"lgCharge",
				true,
				function()
					sfx:Play("charge", { vol = 0.34, speed = 1.15, maxLen = cfg.Free - heave + 0.1 })
				end
			)
		end
	end
	self:_once("lgFree", cfg.Free <= p, function()
		local v = -e.d
		glowLight.Brightness = 0.6
		self:_flash(punct + v * 0.6, pal.light, 14 * k, 4.5, 0.45)
		self.fx:emit(Aim(punct + v * 0.3, v), {
			Texture = Tex.Glint, LightEmission = 1, LightInfluence = 0, Brightness = 5, Color = ColorSequence.new(pal.core),
			Size = NS({ { 0, 0.8 * k }, { 0.3, 3.4 * k }, { 1, 0.5 * k } }), Transparency = NS({ { 0, 0 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.12), Speed = NumberRange.new(0.001), Rotation = NumberRange.new(-10, 10),
			ZOffset = 3,
		}, 1)
		self:_streaks(punct + v * 0.2, v, pal.glow:Lerp(pal.core, 0.4), k, 38, 12, 16)
		self:_streaks(punct + v * 0.2, v, pal.glow, k, 24, 8, 30)
		self:_dust(punct + v * 0.3, v, pal.dust, k, 10, {
			s0 = 0.6,
			s1 = 2.6,
			v0 = 9,
			v1 = 16,
			spread = 24,
			le = 0.6,
			br = 1.7,
			drag = 5,
			l0 = 0.8,
			l1 = 1.15,
		})
		self:_wisp(punct + v * 0.4, v, pal.glow, 1.4 * k, 8, 0.7, 4)
		for _ = 1, 6 do
			self:_mote(
				punct,
				(v + Vector3.new(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 0.6).Unit,
				pal.core,
				0.3 * k,
				10 + 6 * math.random(),
				0.7
			)
		end
		self.fx:groundPuffs(self.Pg, 0.6, 6, self.groundCol:Lerp(rgb(236, 226, 204), 0.6), k, {
			s0 = 0.5,
			s1 = 1.8,
			v0 = 5,
			v1 = 9,
			tm = 0.25,
		})
		self.ctx.cam:Shake(0.16, 0.3)
		sfx:Play("blast", { vol = 0.38, speed = 1.1 })
	end)
	if p >= cfg.Free and p < cfg.Hatch then
		local result = seg(p, cfg.CrackStart, cfg.Hatch)
		glowLight.Brightness = 0.6 + 2.6 * result
		local product = (1 - (1 - seg(p, cfg.CrackStart, cfg.CrackEnd)) ^ 3) * (e.maxDist + 0.5)
		if self.nextA <= p and #e.seams > 0 then
			self.nextA = p + (0.12 - 0.08 * result)
			local seam = e.seams[math.random(1, #e.seams)]
			if product > seam.dist then
				local seamWorld, vector = e:SeamWorld(seam)
				self:_wisp(
					seamWorld + vector * 0.05,
					vector,
					pal.glow,
					(0.4 + 0.4 * result) * k,
					0.8 + 1.2 * result,
					0.75
				)
				if math.random() < 0.6 then
					self:_mote(
						seamWorld,
						(vector + Vector3.new(0, 0.5, 0)).Unit,
						pal.core,
						0.22 * k,
						1.5 + 2 * result,
						0.8
					)
				end
			end
		end
		if e.core and e.core.part then
			local part = e.core.part
			if not self.coreLit then
				self.coreLit = true
				part.Material = Enum.Material.Neon
			end
			part.Color = pal.deep:Lerp(pal.glow, 0.35 + 0.45 * result)
		end
	end
	self:_once("lgBurst", cfg.Hatch <= p, function()
		local eggMid = self.eggMid
		local c = self.C

		local max = math.max(k, (workspace.CurrentCamera.CFrame.Position - eggMid).Magnitude / 15)
		glowLight.Brightness = 0
		self:_flash(eggMid, pal.light, 14 * self.k, 4, 0.7)
		self:_dust(eggMid, Vector3.yAxis, pal.dust, max * 1.15, 16, {
			s0 = 0.9,
			s1 = 4,
			v0 = 8,
			v1 = 15,
			le = 0.55,
			br = 1.8,
			l0 = 1.3,
			l1 = 1.9,
			delay = 0.02,
		})
		self:_wisp(eggMid, Vector3.yAxis, pal.glow, max * 2.2, 6, 1.4, 6)
		self:_streaks(eggMid, Vector3.yAxis, pal.glow:Lerp(pal.core, 0.3), max, 30, 14, 180)
		for i = 1, 16 do
			local unit = Vector3.new(math.random() - 0.5, 0.35 + math.random() * 0.6, math.random() - 0.5).Unit
			self:_mote(eggMid, unit, if i % 2 == 0 then pal.core else pal.glow, max * 0.45, 5 + 5 * math.random(), 1.8)
		end
		self:_flows(eggMid - Vector3.yAxis * e.Hs * 0.2, pal.glow, 6, e.Hs * 2.4, 1.6)
		self.fx:groundPuffs(c, max * 1.2, 8, pal.dust:Lerp(self.groundCol, 0.4), max, {
			s0 = 0.8,
			s1 = 2.4,
			v0 = 7,
			v1 = 11,
			tm = 0.25,
		})
		sfx:Play("rupture", { vol = 0.4, speed = 1.12 })
	end)
end

function EggStrikeTier:_mythic(p: number, _: number)
	local cfg = self.ctx.cfg
	local e = self.E
	local k = self.k
	local pal = self.pal
	local sfx = self.ctx.sfx
	local glowLight = self:_glowLight()
	if self.glowA then self.glowA.WorldCFrame = CFrame.new(self.eggMid) end
	local flag = cfg.Hatch <= p
	local extraTilt = identity
	if not flag and cfg.ShakeStart <= p then
		local v
		if p < cfg.Free then
			v = math.rad(1.2 + 3.2 * seg(p, cfg.ShakeStart, cfg.Free))
		elseif p < (cfg.InhaleStart or cfg.Hatch) then
			v = math.rad(1 + 2.4 * seg(p, cfg.Free + 0.6, cfg.InhaleStart or cfg.Hatch))
		else
			v = math.rad(0.6 * (1 - seg(p, cfg.InhaleStart, cfg.Hatch - 0.1)))
		end
		extraTilt = CFrame.Angles(v * math.sin(p * 31), 0, v * 0.8 * math.sin(p * 27 + 0.7))
	end
	self.extraTilt = extraTilt
	if not flag and cfg.CrackStart <= p then
		local result = seg(p, cfg.CrackStart, cfg.Hatch)
		local v = 0
		if p >= cfg.RetreatLand and p < (cfg.InhaleStart or cfg.Hatch) then
			local remainder = (p - cfg.RetreatLand) % 0.9
			v = math.exp(-((remainder - 0.08) / 0.06) ^ 2) + math.exp(-((remainder - 0.3) / 0.07) ^ 2) * 0.6
		end
		glowLight.Brightness = 1 + 2.4 * result + v * 2.6
		glowLight.Range = (5 + 4 * result) * k
		if e.core and e.core.part then
			local part = e.core.part
			if not self.coreLit then
				self.coreLit = true
				part.Material = Enum.Material.Neon
			end
			part.Color = pal.deep:Lerp(pal.glow, 0.25 + 0.45 * result + v * 0.3)
		end
		local product = (1 - (1 - seg(p, cfg.CrackStart, cfg.CrackEnd)) ^ 3) * (e.maxDist + 0.5)
		if self.nextA <= p and #e.seams > 0 and p < (cfg.InhaleStart or cfg.Hatch) then
			self.nextA = p + (0.11 - 0.06 * result)
			local seam = e.seams[math.random(1, #e.seams)]
			if product > seam.dist then
				local seamWorld, vector = e:SeamWorld(seam)
				self:_smoke(
					seamWorld + vector * 0.02,
					vector,
					pal.deep:Lerp(Color3.new(), 0.45),
					(0.6 + 0.6 * result) * k,
					0.8 + 1.2 * result,
					0.9
				)
				self:_wisp(
					seamWorld + vector * 0.08,
					vector,
					pal.glow,
					(0.55 + 0.6 * result) * k,
					1 + 1.6 * result,
					0.75
				)
				self:_mote(
					seamWorld,
					(vector + Vector3.new(0, 0.3, 0)).Unit,
					if math.random() < 0.5 then pal.core else pal.glow,
					0.3 * k,
					2 + 2.5 * result,
					0.65
				)
			end
		end
		if cfg.RetreatLand <= p then
			self:_once(
				"myBeat" .. math.floor((p - cfg.RetreatLand) / 0.9),
				v > 0.9,
				function() sfx:Play("heartSub", { vol = 0.36 }) end
			)
		end
	end
	self:_once("myRumble", cfg.ShakeStart <= p, function() sfx:Play("rumble", { vol = 0.4 }) end)
	self:_once("myWave", cfg.Free <= p, function()
		local c = self.C
		local eggMid = self.eggMid
		self:_flash(eggMid, pal.light, 16 * k, 3.5, 0.5)
		self.fx:groundPuffs(c, 1 * k, 12, self.groundCol:Lerp(pal.dust, 0.35), k, {
			s0 = 0.8,
			s1 = 2.6,
			v0 = 10,
			v1 = 16,
			l0 = 0.8,
			l1 = 1.2,
			tm = 0.2,
		})
		for i = 0, 5 do
			local angle = i / 6 * math.pi * 2
			local vector3 = Vector3.new(math.cos(angle), 0.05, math.sin(angle))
			self.fx:emit(Aim(eggMid + vector3 * e.Rs, vector3), {
				Texture = Tex.AirArc, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, LightEmission = 0.3, LightInfluence = 0.4,
				Brightness = 1.8,
				Color = ColorSequence.new(pal.core),
				Size = NS({ { 0, 1.4 * k }, { 1, 4.2 * k } }), Transparency = NS({
					{ 0, 0.4 },
					{ 0.3, 0.35 },
					{ 1, 1 },
				}),
				Lifetime = NumberRange.new(0.3, 0.36), Speed = NumberRange.new(14, 18), Drag = 5, Rotation = NumberRange.new(-20, 20),
			}, 1, i * 0.02)
		end
		self:_streaks(eggMid, (-e.d + Vector3.new(0, 0.2, 0)).Unit, pal.glow:Lerp(pal.core, 0.3), k, 30, 10, 50)
		self.ctx.cam:Shake(0.24, 0.42)
		sfx:Play("slam", { vol = 0.42, speed = 1.15 })
		sfx:Play("blast", { vol = 0.4, speed = 0.9 })
	end)
	self:_once("myLeap", cfg.RetreatJump <= p, function() sfx:Play("leap", { vol = 0.5 }) end)
	local inhaleStart = cfg.InhaleStart or cfg.Hatch - 1
	if inhaleStart <= p and not flag then
		local result = seg(p, inhaleStart, cfg.Hatch)
		if self.nextB <= p then
			self.nextB = p + (0.07 - 0.045 * result)
			self:_inward(self.eggMid, (5 + 3 * math.random()) * k, self.groundCol:Lerp(pal.dust, 0.4), k, "dust")
			self:_inward(self.eggMid, (3.5 + 2.5 * math.random()) * k, pal.glow:Lerp(pal.core, 0.3), k, "streak")
			if math.random() < 0.5 then self:_inward(self.eggMid, 3 * k, pal.glow, k, "mote") end
		end
		glowLight.Brightness = (glowLight.Brightness or 0) * (1 - 0.6 * result)
		self:_once("mySuck", true, function()
			sfx:Play("charge", { vol = 0.4, speed = 0.8, maxLen = cfg.Hatch - inhaleStart + 0.05 })
			sfx:Play("drag", { vol = 0.34, speed = 0.7 })
		end)
	end
	self:_once("myBurst", flag, function()
		local eggMid = self.eggMid
		local c = self.C

		local max = math.max(k, (workspace.CurrentCamera.CFrame.Position - eggMid).Magnitude / 15)
		glowLight.Brightness = 0
		self:_impactFrame()
		self:_flash(eggMid, pal.light, 12 * self.k, 4, 0.6)
		self:_smoke(eggMid, Vector3.yAxis, pal.deep:Lerp(Color3.new(), 0.5), max * 2.4, 14, 1.6, 12)
		self:_dust(eggMid, Vector3.yAxis, pal.dust, max * 1.2, 14, {
			s0 = 0.9,
			s1 = 3.8,
			v0 = 10,
			v1 = 18,
			le = 0.25,
			l0 = 1.1,
			l1 = 1.6,
		})
		self:_wisp(eggMid, Vector3.yAxis, pal.glow, max * 2.4, 8, 1.3, 8)
		self:_dust(eggMid, Vector3.yAxis, pal.glow, max, 6, {
			s0 = 0.6,
			s1 = 2.6,
			v0 = 6,
			v1 = 12,
			le = 0.6,
			br = 1.6,
			l0 = 0.7,
			l1 = 1,
			delay = 0.03,
		})
		self:_streaks(eggMid, Vector3.yAxis, pal.glow:Lerp(pal.core, 0.25), max * 1.1, 40, 18, 180)
		self.fx:emit(Aim(eggMid, Vector3.yAxis), {
			Texture = Tex.DustSoft, LightEmission = 0.7, LightInfluence = 0.15, Brightness = 1.8, Color = ColorSequence.new(pal.glow),
			Size = NS({ { 0, max * 1.2 }, { 1, max * 3.2 } }), Transparency = NS({ { 0, 0.4 }, { 0.5, 0.7 }, { 1, 1 } }),
			Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(9, 15), SpreadAngle = Vector2.new(14, 14), Drag = 2.5,
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		}, 7)
		self:_flows(eggMid - Vector3.yAxis * e.Hs * 0.2, pal.glow, 6, e.Hs * 2.2, 1.35)
		self.fx:groundPuffs(c, max * 1.3, 12, self.groundCol:Lerp(pal.dust, 0.3), max * 1.1, {
			s0 = 0.9,
			s1 = 3,
			v0 = 10,
			v1 = 15,
			tm = 0.2,
		})
		self.ctx.cam:Shake(0.3, 0.5)
		sfx:Play("ruptureBoom", { vol = 0.55 })
		sfx:Play("rupture", { vol = 0.5, speed = 0.95 })
	end)
end

function EggStrikeTier:_shots(p: number)
	local v, v2, v3 = EggStrike._shots(self, p)
	local cfg = self.ctx.cfg
	local k = self.k
	if self.tier == "Legendary" then
		local heave = cfg.Heave or cfg.Brace
		local alpha = (cfg.PushIn or 0.2)
			* smooth(seg(p, heave, cfg.Yank))
			* (1 - smooth(seg(p, cfg.Free + 0.05, cfg.Free + 0.55)))
		v = v:Lerp(v2, alpha)
		if p >= cfg.Free and p < cfg.Free + 0.32 then
			v3 -= math.sin(math.pi * seg(p, cfg.Free, cfg.Free + 0.32))
				* 7
				* (1 - seg(p, cfg.Free + 0.1, cfg.Free + 0.32) * 0.3)
		end
	else
		local result = seg(p, cfg.Heave or cfg.Brace, cfg.Free)
		local alpha = 0.14 * smooth(result)
		local result2 = seg(p, cfg.Free + 0.04, cfg.RetreatLand + 0.35)
		local smoothed = smooth(result2)
		local result3 = seg(p, cfg.InhaleStart or cfg.Hatch - 1, cfg.Hatch)
		local smoothed2 = smooth(result3)
		if smoothed > 0 then
			v = v2 + (v - v2) * (1 + 0.9 * smoothed - 0.22 * smoothed2) + Vector3.yAxis * (1.4 * k * smoothed)
			alpha *= 1 - smoothed
		end
		v = v:Lerp(v2, alpha)
		v3 += 4 * smoothed - 3 * smoothed2
	end
	return v, v2, v3
end

function EggStrikeTier:Step(p: number, p2: number)
	if not self.skipped then
		local success, result = pcall(if self.tier == "Mythic" then self._mythic else self._legendary, self, p, p2)
		if not success then
			warn("[EggStrikeTier]", result)
			self.extraTilt = nil
		end
		self:_stepFlows()
	end
	EggStrike.Step(self, p, p2)
end

function EggStrikeTier:Skip(flag: boolean?)
	self.extraTilt = nil
	if self.impactCC then self.impactCC:Destroy() end
	EggStrike.Skip(self, flag)
end

function EggStrikeTier:Destroy()
	if self.impactCC then self.impactCC:Destroy() end
	for _, trail in ipairs(self.trails) do
		trail.part:Destroy()
	end
	self.trails = {}
	EggStrike.Destroy(self)
end

return EggStrikeTier