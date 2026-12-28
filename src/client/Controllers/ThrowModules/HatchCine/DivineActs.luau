local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))
local DivineEgg = require(script.Parent:WaitForChild("DivineEgg"))

local DivineActs = {}

local _ = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local color = Color3.fromRGB(255, 250, 228)
local color2 = Color3.fromRGB(255, 244, 214)
local smooth, seg, lerp = DivineFx.smooth, DivineFx.seg, DivineFx.lerp
local nseq = DivineFx.nseq

function DivineActs:setup()
	local ctx = self.ctx
	local folder, rng, lite = ctx.folder, self.rng, self.lite
	local eggGround = self.eggGround
	local egg = self.egg
	local w = if egg then egg.w else 18

	local color3 = Color3.fromRGB(150, 132, 110)

	local filterDescendantsInstances = { folder }
	for _, childName in ipairs({ "Effects", "Projectiles" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(eggGround + Vector3.new(0, 6, 0), -Vector3.new(0, 14, 0), raycastParams)
	if raycastResult and raycastResult.Instance then color3 = raycastResult.Instance.Color end

	self.groundCol = color3
	self.dustCol = Color3.fromRGB(222, 208, 180):Lerp(color3, 0.22)

	self.waves = DivineFx.waves(folder, 5, { flat = true, glow = 2.2 })
	self.halos = DivineFx.waves(folder, 5, {})
	self.debris = DivineFx.debris(self.gy)

	self.peb = {}
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	for _ = 1, if lite then 8 else 14 do
		local yaw = rng:NextNumber(0, 2 * math.pi)
		local number = rng:NextNumber(1.2, 7.5)
		local x = rng:NextNumber(0.22, 0.5)
		local vector = vector3 + Vector3.new(math.cos(yaw) * number, 0, math.sin(yaw) * number)
		local vector3_2 = Vector3.new(vector.X, self:_groundY(vector) + x * 0.4, vector.Z)
		local part = DivineFx.part(folder, {
			Name = "DivinePebble", Material = Enum.Material.Slate, Color = color3:Lerp(black, rng:NextNumber(0.1, 0.35)),
			Size = Vector3.new(x, x * 0.8, x * rng:NextNumber(0.8, 1.3)), CFrame = CFrame.new(vector3_2)
				* CFrame.Angles(0, yaw, 0),
			Transparency = 1,
		})
		table.insert(self.peb, {
			part = part, base = vector3_2, yaw = yaw, h = rng:NextNumber(0.9, 3.4), ph = rng:NextNumber(0, 2 * math.pi),
			delay = rng:NextNumber(0, 0.9), spin = rng:NextNumber(-1.2, 1.2), pos = vector3_2,
			vis = -1,
		})
	end

	local part = DivineFx.part(folder, {
		Name = "DivineDust",
		Transparency = 1,
		Size = Vector3.new(16, 0.2, 16),
		CFrame = CFrame.new(vector3 + Vector3.new(0, 0.15, 0)),
	})
	self.dustE = DivineFx.emitter(part, {
		Texture = DivineFx.SMOKE, Color = ColorSequence.new(self.dustCol), LightInfluence = 0.8, Size = nseq({
			0, 0.25, 1, 0.6,
		}),
		Transparency = nseq({ 0, 1, 0.2, 0.55, 1, 1 }), Lifetime = NumberRange.new(2.2, 3.4), Speed = NumberRange.new(0.4, 1.4), Acceleration = Vector3.new(0, 2.6, 0),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20),
	})
	self.windE = DivineFx.emitter(part, {
		Texture = DivineFx.SPARK, Color = ColorSequence.new(Color3.fromRGB(255, 240, 200), self.gold), LightEmission = 0.8, LightInfluence = 0,
		Size = nseq({ 0, 0, 0.2, 0.3, 1, 0 }), Transparency = nseq({ 0, 0.3, 1, 1 }), Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(5, 11),
		Acceleration = Vector3.new(0, 9, 0),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(12, 12),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(1.6),
	})
	self.dustRate, self.windRate = 0, 0

	self.shadow = DivineFx.part(folder, {
		Name = "DivineShadow", Shape = Enum.PartType.Cylinder, Material = Enum.Material.SmoothPlastic, Color = black, Transparency = 1, Size = Vector3.new(0.05, 4, 4),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	self.lightHost = DivineFx.part(folder, {
		Name = "DivineGroundLight",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 3, 0)),
	})
	self.underLight = Instance.new("PointLight")
	self.underLight.Color = self.gold
	self.underLight.Range = 30
	self.underLight.Brightness = 0
	self.underLight.Shadows = false
	self.underLight.Parent = self.lightHost

	self.trails = {}
	if egg and egg.core then
		for i = 1, if lite then 2 else 4 do
			local angle = i / 4 * (2 * math.pi) + 0.4
			local v = w * 0.4
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(math.cos(angle) * v, 0, math.sin(angle) * v)
			attachment.Parent = egg.core
			local attachment2 = Instance.new("Attachment")
			attachment2.Position = Vector3.new(math.cos(angle + 0.36) * v, 0, math.sin(angle + 0.36) * v)
			attachment2.Parent = egg.core
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment
			trail.Attachment1 = attachment2
			trail.Lifetime = 0.5
			trail.FaceCamera = true
			trail.LightEmission = 1
			trail.LightInfluence = 0
			trail.Texture = DivineFx.SMOKE
			trail.TextureMode = Enum.TextureMode.Stretch
			trail.Color = ColorSequence.new(color, self.gold)
			trail.Transparency = nseq({ 0, 0.2, 1, 1 })
			trail.WidthScale = nseq({ 0, 1, 1, 0.15 })
			trail.Enabled = false
			trail.Parent = egg.core
			table.insert(self.trails, trail)
		end
		self.sparkE = DivineFx.emitter(egg.core, {
			Texture = DivineFx.SPARK, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(color, self.gold),
			Size = nseq({ 0, 1.1, 1, 0 }), Lifetime = NumberRange.new(0.45, 0.9), Speed = NumberRange.new(0, 4), SpreadAngle = Vector2.new(180, 180),
		})
	end
	self.sparkRate = 0

	self.gcracks = {}
	local count = if lite then 6 else 9
	for i = 1, count do
		local angle = i / count * (2 * math.pi) + rng:NextNumber(-0.25, 0.25)
		local v = w * 0.22
		local number = rng:NextNumber(9, 18)
		local v2 = math.cos(angle) * v
		local v3 = math.sin(angle) * v
		local angle2 = angle
		local count2 = if lite then 4 else 5
		for j = 1, count2 do
			angle2 += rng:NextNumber(-0.4, 0.4)
			local z = number / count2 * rng:NextNumber(0.75, 1.25)
			local sum = v2 + math.cos(angle2) * z
			local sum2 = v3 + math.sin(angle2) * z
			local product = (1 - (j - 1) * 0.7 / count2) * 0.95 * rng:NextNumber(0.8, 1.2)
			local vector = eggGround + Vector3.new((v2 + sum) / 2, 0, (v3 + sum2) / 2)
			local y = self:_groundY(vector) + 0.03
			local cframe = CFrame.lookAt(
				Vector3.new(vector.X, y, vector.Z),
				Vector3.new(eggGround.X + sum, y, eggGround.Z + sum2)
			)
			local gap = DivineFx.part(folder, {
				Name = "DivineGroundGap", Material = Enum.Material.Slate, Color = Color3.fromRGB(26, 20, 14), Transparency = 1,
				Size = Vector3.new(product + 0.18, 0.05, z + 0.1), CFrame = cframe,
			})
			local seam = DivineFx.part(folder, {
				Name = "DivineGroundSeam", Material = Enum.Material.Neon, Color = self.gold, Transparency = 1,
				Size = Vector3.new(product * 0.45, 0.07, z), CFrame = cframe,
			})
			table.insert(self.gcracks, {
				gap = gap,
				seam = seam,
				d = math.sqrt(((v2 + sum) / 2) ^ 2 + ((v3 + sum2) / 2) ^ 2),
				shown = false,
			})
			v2 = sum
			v3 = sum2
		end
	end
	self.seamHeat, self.seamLast, self.gapFade = 0, -1, nil

	self.rocks = {}
	for i = 1, if lite then 14 else 30 do
		local flag = i % 3 == 0
		local x = if flag then rng:NextNumber(0.3, 0.6) else rng:NextNumber(0.5, 1.6)
		table.insert(self.rocks, DivineFx.part(folder, {
			Name = "DivineRock", Material = if flag then Enum.Material.Neon else Enum.Material.Slate,
			Color = if flag then self.gold else color3:Lerp(black, rng:NextNumber(0.05, 0.3)), Transparency = 1,
			Size = Vector3.new(x, x * rng:NextNumber(0.6, 1), x * rng:NextNumber(0.7, 1.2)), CFrame = CFrame.new(eggGround - Vector3.new(0, 6, 0)),
		}))
	end

	self.orb = {}
	for i = 1, if lite then 8 else 16 do
		local flag = i > (if lite then 4 else 8)
		local x = if flag then rng:NextNumber(0.9, 1.6) else rng:NextNumber(0.45, 0.9)
		local part2 = DivineFx.part(folder, {
			Name = "DivineChip", Material = Enum.Material.SmoothPlastic, Color =
				if i % 3 == 0 then DivineEgg.Gold else DivineEgg.Ivory,
			Size = Vector3.new(x, x * 0.3, x * 0.8), Transparency = 1, CFrame = CFrame.new(eggGround - Vector3.new(0, 6, 0)),
		})
		table.insert(self.orb, {
			part = part2, wave = if flag then 2 else 1, th = rng:NextNumber(0, 2 * math.pi), h = rng:NextNumber(0.2, 0.85), r = rng:NextNumber(0.62, 0.95),
			y = rng:NextNumber(-0.25, 0.4), ph = rng:NextNumber(0, 2 * math.pi),
		})
	end
	self.orbAng, self.orbW, self.orbTarget = 0, 0, 0

	self.eggRings = {
		{ hoop = DivineFx.hoop(folder, {}), y = -0.2, r = 0.62, tilt = 0, sp = 0.5 },
		{ hoop = DivineFx.hoop(folder, {}), y = 0.05, r = 0.74, tilt = math.rad(34), sp = 0.8 },
		{ hoop = DivineFx.hoop(folder, {}), y = 0.12, r = 0.84, tilt = math.rad(-52), sp = -0.65 },
	}
	self.ringAng, self.ringW, self.ringTarget = 0, 1, 1
	self.boltHost = DivineFx.part(folder, {
		Name = "DivineBolts",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(eggGround),
	})
	self.eggBolts, self.strikes = {}, {}
	for i = 1, if lite then 1 else 3 do
		self.eggBolts[i] = DivineFx.bolt(self.boltHost, 6, 0.16, 0.8, color, self.gold)
	end
	self.strikes[1] = DivineFx.bolt(self.boltHost, 11, 0.9, 4.2, color, self.gold)
	self.strikes[2] = DivineFx.bolt(self.boltHost, 11, 0.9, 4.2, color, self.gold)
	self.nextArc, self.arcOn = 0, false
	self.bodyRings = { DivineFx.hoop(folder, {}), DivineFx.hoop(folder, {}) }
	self.heroRings = {
		{ hoop = DivineFx.hoop(folder, {}), r = 20, tilt = 0.5, sp = 0.22 },
		{ hoop = DivineFx.hoop(folder, {}), r = 27, tilt = -0.35, sp = -0.15 },
	}
	self.ribbons = {}
	self.loop = {}
	self.sched = {}
	self.eqK, self.eqLast = 0, -1
	self.hitCount, self.lastHit = 0, -1
end

function DivineActs:_at(t: number, fn)
	table.insert(self.sched, { t = t, fn = fn })
end
function DivineActs:_runSched(p: number)
	local sched = self.sched
	for i = #sched, 1, -1 do
		if sched[i].t <= p then
			local fn = sched[i].fn
			table.remove(sched, i)
			local success, result = pcall(fn)
			if not success then warn("[HatchCine.Divine] delayed cue failed:", result) end
		end
	end
end

function DivineActs:_cut(key: string)
	local instance = self.loop[key]
	self.loop[key] = nil
	if instance and instance.Parent then instance:Destroy() end
end

function DivineActs:_eggOff(p: number)
	local cfg = self.ctx.cfg
	local v, v2 = cfg.SkyHeight + 4, cfg.SkyHeight - 8
	if p <= cfg.EggReveal then return v end
	if p < cfg.EggAccel then
		local seg2 = seg(p, cfg.EggReveal, cfg.EggAccel)
		return v - (v - v2) * seg2 * seg2
	end
	local difference = cfg.Impact - cfg.EggAccel
	local ratio = 2 * (v - v2) / (cfg.EggAccel - cfg.EggReveal)
	local ratio2 = 2 * (v2 - ratio * difference) / (difference * difference)
	local difference2 = math.min(p, cfg.Impact) - cfg.EggAccel
	return math.max(0, v2 - ratio * difference2 - 0.5 * ratio2 * difference2 * difference2)
end

function DivineActs:actI(p: number, _: number)
	local ctx = self.ctx
	local cfg = self.ctx.cfg
	local lite = self.lite
	if p > cfg.Impact + 0.2 then return end
	for _, v in ipairs(self.peb) do
		if not v.flung then
			local smoothed = smooth(seg(p, 0.1, 0.5))
			local smoothed2 = smooth(seg(p, cfg.Levitate + v.delay, cfg.Levitate + v.delay + 1.8))
			local base = v.base
			local cframe = CFrame.Angles(0, v.yaw, 0)
			if cfg.Rumble <= p then
				local product = (0.012 + 0.05 * smooth(seg(p, cfg.Rumble, cfg.Levitate))) * (1 - smoothed2)
				base += Vector3.new(math.sin(p * 47 + v.ph), 0, math.cos(p * 53 + v.ph)) * product
					+ Vector3.yAxis * (math.abs(math.sin(p * 31 + v.ph)) * product * 1.5)
			end
			if smoothed2 > 0 then
				local v2 = 1 + 0.9 * smooth(seg(p, cfg.SkyOpen, cfg.EggAccel))
				base += Vector3.yAxis * (v.h * smoothed2 * v2 + math.sin(p * 1.7 + v.ph) * 0.14 * smoothed2)
				cframe = CFrame.Angles(p * v.spin * smoothed2, v.yaw + p * v.spin * 0.6 * smoothed2, 0)
			end
			v.part.CFrame = CFrame.new(base) * cframe
			v.pos = base
			if smoothed ~= v.vis then
				v.vis = smoothed
				v.part.Transparency = 1 - smoothed
			end
		end
	end
	local v = if p < cfg.Impact - 0.4 then 1 else 0
	local dustRate = math.floor((lite and 6 or 14) * smooth(seg(p, cfg.Levitate, cfg.Levitate + 1.2)) * v + 0.5)
	if dustRate ~= self.dustRate then
		self.dustRate = dustRate
		self.dustE.Rate = dustRate
	end
	local windRate = math.floor((lite and 5 or 12) * smooth(seg(p, cfg.Distort, cfg.SkyOpenEnd)) * v + 0.5)
	if windRate ~= self.windRate then
		self.windRate = windRate
		self.windE.Rate = windRate
	end

	self:_once("rumble", cfg.Rumble <= p, function()
		self.loop.rumble = self:_sfx("dvGround", { loop = true, vol = 0.02 })
		ctx.sfx:Ramp(self.loop.rumble, 0.32, 2.6)
		ctx.cam:Shake(0.02, 0.5)
	end)

	self:_once("wind", cfg.SkySwirl <= p, function()
		self.loop.wind = self:_sfx("dvStormWind", { loop = true, vol = 0.02 })
		ctx.sfx:Ramp(self.loop.wind, 0.42, 3.6)
		local dvStorm = self.Bank.dvStorm
		self.loop.stormBed = self:_sfx("dvStorm")
		if self.storm then
			for _, hit in ipairs(dvStorm.hits) do
				self:_at(p + (hit - dvStorm.start) - 0.03, function()
					self.storm:FarStrike(self.now, 0.9)
				end)
			end
		end
	end)
	self:_once("quake2", cfg.StepBack <= p, function() ctx.cam:Shake(0.03, 0.6) end)

	self:_once("heavens", cfg.SkyOpen <= p, function()
		self:_sfx("dvSkyBolt")
		if self.storm then self.storm:HeavenBolt(p) end
		self.loop.choir = self:_sfx("dvHeaven", { vol = 0.04 })
		ctx.sfx:Ramp(self.loop.choir, 0.45, 1.6)
		ctx.cam:Shake(0.05, 0.4)
	end)
	self:_once("skyPulse1", p >= cfg.SkyOpen + 0.5, function() self.sky:Pulse(p, 1) end)
	self:_once("skyPulse2", p >= cfg.SkyOpenEnd - 0.2, function() self.sky:Pulse(p, 1.2) end)
end

function DivineActs:fall(p: number, _: number)
	local ctx = self.ctx
	local cfg = self.ctx.cfg
	local egg = self.egg
	if self.impacted or not egg then return end

	local v = cfg.Impact - 0.22
	local dvFallRise = self.Bank.dvFallRise
	local dvFallStop = self.Bank.dvFallStop
	self:_once(
		"tension",
		p >= v - dvFallRise.peak,
		function()
			self.loop.tension = self:_sfx("dvFallRise", { start = math.max(0, p - (v - dvFallRise.peak)) })
		end
	)
	self:_once(
		"tension2",
		p >= v - dvFallStop.stop,
		function()
			self.loop.tension2 = self:_sfx("dvFallStop", { start = math.max(0, p - (v - dvFallStop.stop)) })
		end
	)
	self:_once("hush", v <= p, function()
		for _, v in ipairs({ "tension", "tension2", "wind", "choir", "rumble", "stormBed" }) do
			self:_cut(v)
		end
	end)
	if p < cfg.EggReveal - 0.05 then return end
	self:_once("eggShow", true, function()
		egg:SetVisible(true)
		self:_sfx("dvEggReveal")
		self.sky:Pulse(p, 1.4)
	end)
	local eggOff = self:_eggOff(p)
	local remaining = 1 - math.clamp(eggOff / (cfg.SkyHeight - 8), 0, 1)
	local eggCenter = self.eggRest + Vector3.yAxis * eggOff
	self.eggCenter = eggCenter
	local rx = math.sin(p * 2.3) * 0.05
	egg:Place(CFrame.new(eggCenter) * self.eggYaw * CFrame.Angles(rx, (p - cfg.EggReveal) * 0.45, rx * 0.7))
	egg:SetGlow(remaining * 2.5 + 1)
	egg:SetMarkGlow(remaining * 0.35 + 0.25)
	if p < cfg.EggAccel then return end
	local seg2 = seg(p, cfg.EggAccel, cfg.Impact)
	self:_once("fallFx", true, function()
		for _, trail in ipairs(self.trails) do
			trail.Enabled = true
		end

		if self.storm then
			for _, v in ipairs({ 0.65, 1.3, 1.92 }) do
				self:_at(p + v, function()
					if self.storm and not self.impacted then
						self.storm:EggStrike(self.now, self.eggCenter)
					end
				end)
			end
		end
	end)
	if self.sparkE then
		local lerped = math.floor(lerp(10, if self.lite then 30 else 60, seg2))
		if lerped ~= self.sparkRate then
			self.sparkRate = lerped
			self.sparkE.Rate = lerped
		end
	end
	if (self.nextAir or 0) <= p then
		self.nextAir = p + lerp(0.26, 0.1, seg2)
		self.halos:spawn(p, CFrame.new(eggCenter), egg.w * 0.5, egg.w * (1.1 + 0.5 * seg2), 0.5, 1.2, 0.3, 0.55)
	end
	local lerped = lerp(5, egg.w * 1.2, remaining ^ 1.6)
	self.shadow.Size = Vector3.new(0.05, lerped, lerped)
	self.shadow.Transparency = lerp(0.92, 0.4, remaining ^ 1.3)
	self.underLight.Brightness = remaining ^ 3 * 4.5

	self:_once("choirBend", cfg.Realize <= p, function()
		local choir = self.loop.choir
		if choir and choir.Parent then
			local distortionSoundEffect = Instance.new("DistortionSoundEffect")
			distortionSoundEffect.Level = 0
			distortionSoundEffect.Parent = choir
			local clamped = math.max(0.2, cfg.Impact - p)
			DivineFx.tween(
				distortionSoundEffect,
				clamped,
				{ Level = 0.72 },
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			)
			DivineFx.tween(choir, clamped, { PlaybackSpeed = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
	end)
	self:_once("quake3", p >= cfg.Impact - 0.9, function() ctx.cam:Shake(0.05, 0.9) end)

	self:_once("press1", p >= cfg.Impact - 0.5, function()
		self:_ringAt(self.eggGround, 18)
		self:_dustAt(self.eggGround, 14, 2.2)
		for _, v in ipairs(self.peb) do
			if not v.flung then
				v.flung = true
				local vector3 = Vector3.new(v.pos.X - self.eggGround.X, 0, v.pos.Z - self.eggGround.Z)
				local unit = if vector3.Magnitude > 0.1 then vector3.Unit else Vector3.xAxis
				self.debris:add(
					v.part,
					unit * self.rng:NextNumber(12, 22) + Vector3.yAxis * self.rng:NextNumber(4, 9),
					1.6
				)
			end
		end
	end)
	self:_once("press2", p >= cfg.Impact - 0.24, function() self:_ringAt(self.eggGround, 26) end)
end

function DivineActs:impact(p: number, _: number)
	local ctx = self.ctx
	local cfg = self.ctx.cfg
	local egg = self.egg
	if p < cfg.Impact then return end
	local eggGround, rng, lite = self.eggGround, self.rng, self.lite
	local w = if egg then egg.w else 18
	self:_once("impact", true, function()
		self.impacted = true
		self.impactT = p

		for _, trail in ipairs(self.trails) do
			trail.Enabled = false
		end
		if self.sparkE then self.sparkE.Rate = 0 end
		for _, v in ipairs({ "tension", "tension2", "wind", "choir", "rumble", "stormBed" }) do
			self:_cut(v)
		end

		self:_sfx("dvImpactHit")
		self:_sfx("dvImpactBoom")
		self:_sfx("dvImpactSub")
		self:_sfx("dvImpactSlam")
		self:_sfx("dvImpactDeep")
		self:_sfx("dvImpactLow")
		self:_sfx("dvImpactRuin")
		self:_sfx("dvImpactRumble")

		self:_at(p + 0.35, function() self.loop.skyCrack = self:_sfx("dvSkyCrack") end)
		if self.storm then
			self.storm:Impact(p)
			local dvSkyCrack = self.Bank.dvSkyCrack
			self:_at(p + 0.35 + (5.55 - dvSkyCrack.start), function()
				self.storm:FarStrike(self.now, 0.7)
			end)
			self:_at(p + 0.35 + (7.48 - dvSkyCrack.start), function()
				self.storm:FarStrike(self.now, 0.55)
			end)
			self:_at(p + 1.6 + (8.28 - self.Bank.dvDistant.start), function()
				self.storm:CloudFlash(0.45)
			end)
		end
		self:_at(p + 1.6, function() self.loop.distant = self:_sfx("dvDistant") end)
		self:_at(cfg.Peek + 0.6, function()
			ctx.sfx:Fade(self.loop.skyCrack, 1.6)
			self.loop.skyCrack = nil
		end)
		self:_at(cfg.Beats[1] - 0.4, function()
			ctx.sfx:Fade(self.loop.distant, 1.2)
			self.loop.distant = nil
		end)

		self.eqK = 0

		if self.ownFrames then
			pcall(self._landingFrame, self, p)
		else
			DivineFx.flash(ctx.gui, color2, if self.reduced then 0.12 else 0.3, 0.2)
		end
		local instance = DivineFx.part(ctx.folder, {
			Name = "DivineImpactFlash", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Color = color2, Transparency = 0.15,
			Size = Vector3.one * w * 0.9, CFrame = CFrame.new(eggGround + Vector3.new(0, 2, 0)),
		})
		DivineFx.tween(instance, 0.2, { Size = Vector3.one * w * 2.4, Transparency = 1 }, Enum.EasingStyle.Quart)
		task.delay(0.3, function() instance:Destroy() end)
		self.underLight.Brightness = 12
		self.underLight.Range = 34
		DivineFx.tween(self.underLight, 0.5, { Brightness = 0, Range = 60 })
		local cframe = CFrame.new(eggGround + Vector3.new(0, 0.25, 0))
		self.waves:spawn(p, cframe, w * 0.4, 36, 0.55, 2.6, 0.5, 1)
		self:_at(p + 0.07, function()
			self.waves:spawn(self.now, cframe, w * 0.4, 54, 0.9, 2, 0.4, 0.8)
		end)
		self:_at(p + 0.16, function()
			self.waves:spawn(self.now, cframe, w * 0.4, 74, 1.3, 1.4, 0.3, 0.55)
		end)
		self:_ringAt(eggGround, 30)
		self:_at(p + 0.1, function() self:_ringAt(eggGround, 46) end)

		local colorSequence = ColorSequence.new(self.dustCol, self.dustCol:Lerp(self.groundCol, 0.5))
		for _, emissionDirection in ipairs({
			Enum.NormalId.Front,
			Enum.NormalId.Back,
			Enum.NormalId.Left,
			Enum.NormalId.Right,
		}) do
			DivineFx.burst(
				ctx.folder,
				CFrame.new(eggGround + Vector3.new(0, 0.8, 0)),
				Vector3.new(w * 0.8, 1.2, w * 0.8),
				if lite then 5 else 11,
				{
					Texture = DivineFx.SMOKE, Color = colorSequence, LightInfluence = 1, Size = nseq({
						0, 5, 0.3, 10, 1, 15,
					}),
					Transparency = nseq({ 0, 0.15, 0.5, 0.4, 1, 1 }),
					Lifetime = NumberRange.new(1.5, 2.8), Speed = NumberRange.new(20, 40), Drag = 2.6, Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-30, 30), Acceleration = Vector3.new(0, 1.5, 0), EmissionDirection = emissionDirection, SpreadAngle = Vector2.new(48, 14),
				},
				3.4
			)
		end
		DivineFx.burst(
			ctx.folder,
			CFrame.new(eggGround + Vector3.new(0, 2, 0)),
			Vector3.new(w * 0.7, 2, w * 0.7),
			if lite then 14 else 32,
			{
				Texture = DivineFx.SMOKE, Color = colorSequence, LightInfluence = 1, Size = nseq({ 0, 8, 1, 20 }), Transparency = nseq({
					0, 0.12, 0.5, 0.38, 1, 1,
				}),
				Lifetime = NumberRange.new(1.9, 3.1), Speed = NumberRange.new(10, 24), SpreadAngle = Vector2.new(38, 38), EmissionDirection = Enum.NormalId.Top,
				Drag = 1.7,
				Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), Acceleration = ctx.fwd * 1.2,
			},
			3.6
		)
		DivineFx.burst(
			ctx.folder,
			CFrame.new(eggGround + Vector3.yAxis),
			Vector3.new(4, 1, 4),
			if lite then 16 else 36,
			{
				Texture = DivineFx.SPARK, Color = ColorSequence.new(color, self.gold), LightEmission = 1, LightInfluence = 0, Size = nseq({
					0, 0.9, 1, 0,
				}),
				Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(30, 70), SpreadAngle = Vector2.new(80, 80), EmissionDirection = Enum.NormalId.Top,
				Drag = 3, Acceleration = Vector3.new(0, -30, 0),
			},
			1.6
		)

		for _, rock in ipairs(self.rocks) do
			local angle = rng:NextNumber(0, 2 * math.pi)
			local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
			rock.CFrame = CFrame.new(eggGround + vector3 * rng:NextNumber(w * 0.25, w * 0.5) + Vector3.new(0, 0.5, 0))
			rock.Transparency = 0
			self.debris:add(
				rock,
				vector3 * rng:NextNumber(16, 38) + Vector3.yAxis * rng:NextNumber(14, 34),
				rng:NextNumber(2, 3)
			)
		end
		self.rocks = {}
		self.seamHeat = 1
		self.shadow.Size = Vector3.new(0.05, w * 1.05, w * 1.05)
		self.shadow.Transparency = 0.5
		ctx.cam:Shake(0.3, 1)
		self.kickT = p
	end)
	local difference = p - (self.impactT or p)

	if egg and not egg.broken and p < cfg.Beats[1] - 0.05 then
		local sum = (1 - math.exp(-14 * difference)) * 0.9
			+ math.exp(-6 * difference) * 0.22 * math.sin(24 * difference)
		local rx = math.exp(-3.2 * difference) * 0.04537856055185257 * math.sin(9 * difference)
		local product = Vector3.new(math.sin(p * 71), 0, math.cos(p * 67)) * 0.05 * math.exp(-2.2 * difference)
		self.eggCenter = self.eggRest - Vector3.yAxis * sum + product
		egg:Place(CFrame.new(self.eggCenter) * self.eggYaw * CFrame.Angles(rx, 0, rx * 0.6))
		egg:SetGlow(math.exp(-1.5 * difference) * 1.2 + 0.25)
		egg:SetMarkGlow(math.exp(-1.2 * difference) * 0.2)
	end

	if difference < 0.6 then
		for _, gcrack in ipairs(self.gcracks) do
			if not gcrack.shown and difference >= gcrack.d / 70 then
				gcrack.shown = true
				gcrack.gap.Transparency = 0
				gcrack.seam.Transparency = 0
			end
		end
	end

	if difference < 0.12 then
		self.eqK = 0
	elseif difference < 0.4 then
		self.eqK = smooth((difference - 0.12) / 0.28)
	elseif difference < 0.5 then
		self.eqK = 1
	else
		self.eqK = 1 - smooth((difference - 0.5) / 1.9)
	end
end

function DivineActs:seams(p: number, p2: number)
	if not self.impactT then return end
	self.seamHeat *= math.exp(-p2 * 1.5)
	local seamHeat = self.seamHeat
	if math.abs(seamHeat - self.seamLast) > 0.03 or seamHeat < 0.03 and self.seamLast >= 0.03 then
		self.seamLast = seamHeat
		local color = Color3.fromRGB(40, 28, 12):Lerp(self.gold, math.clamp(seamHeat * 1.3, 0, 1))
		local transparency = 1 - math.clamp(seamHeat * 2, 0, 1)
		for _, gcrack in ipairs(self.gcracks) do
			if gcrack.shown then
				gcrack.seam.Color = color
				gcrack.seam.Transparency = transparency
			end
		end
	end
	if self.gapFade and self.gapFade <= p and not self.gapGone then
		local transparency = (p - self.gapFade) / 0.9
		for _, gcrack in ipairs(self.gcracks) do
			if gcrack.shown then gcrack.gap.Transparency = math.clamp(transparency, 0, 1) end
		end
		if transparency >= 1 then
			self.gapGone = true
			for _, gcrack in ipairs(self.gcracks) do
				gcrack.gap:Destroy()
				gcrack.seam:Destroy()
			end
			self.gcracks = {}
		end
	end
end

function DivineActs:beat(p: number, t0: number)
	local ctx, egg, eggGround, rng = self.ctx, self.egg, self.eggGround, self.rng

	local silence = self.ctx.cfg.Silence
	self:_sfx("dvHeartLub", { vol = math.min(1, p * 0.07 + 0.55) })
	self:_sfx("dvHeartSub", { vol = p * 0.05 + 0.3 })
	self:_at(t0 + math.max(0.12, 0.2 - p * 0.012), function()
		if self.now < silence then
			self:_sfx("dvHeartDub", { vol = math.min(0.9, p * 0.06 + 0.42) })
		end
	end)
	if self.storm then self.storm:Beat(p, t0) end
	egg:Pulse(p * 0.09 + 0.45)
	ctx.cam:Shake(p * 0.012 + 0.02, 0.2)
	self.seamHeat = math.max(self.seamHeat, p * 0.06 + 0.3)
	self.waves:spawn(
		t0,
		CFrame.new(eggGround + Vector3.new(0, 0.2, 0)),
		egg.w * 0.45,
		egg.w * (p * 0.12 + 0.9),
		0.7,
		0.9,
		0.2,
		p * 0.05 + 0.35
	)
	if p == 1 then
		self.loop.harm = self:_sfx("dvMystery", { vol = 0.02 })
		ctx.sfx:Ramp(self.loop.harm, 0.3, 3)
	elseif p == 2 then
		self:_sfx("dvGrowl")
	elseif p == 3 then
		egg:CrackStage(1, self.crackDir)
		self:_sfx("dvShell1")
		self:_sfx("dvShell1G")
		self:_dustAt(eggGround, 12, 2.4)
	elseif p == 4 then
		egg:CrackStage(2, self.crackDir)
		self:_sfx("dvShell2")
		self:_sfx("dvShell2G")
		self:_sfx("dvSurge")
		for _, v in ipairs(self.orb) do
			if v.wave == 1 then v.t0 = t0 + rng:NextNumber(0, 0.25) end
		end
		self.eggRings[1].t0 = t0
		self.orbTarget = 0.7
	elseif p == 5 then
		egg:CrackStage(3, self.crackDir)
		self:_sfx("dvShell3")
		self:_sfx("dvShell3G")
		self.loop.arcs = self:_sfx("dvArcs")
		for _, v in ipairs(self.orb) do
			if v.wave == 2 then v.t0 = t0 + rng:NextNumber(0, 0.2) end
		end
		self.eggRings[2].t0 = t0
		self.eggRings[3].t0 = t0 + 0.12
		self.arcOn = true
		self.orbTarget = 1.6
		self.sky:Pulse(t0, 1.2)
	else
		if p == 6 then
			self:_sfx("dvShell4")
		elseif p == 7 then
			self:_sfx("dvShell5")
		end
		self.orbTarget = (p - 5) * 0.4 + 2.2
		self.sky:Pulse(t0, 0.8)
	end
end

function DivineActs:awaken(t0: number, p: number)
	local ctx = self.ctx
	local cfg = self.ctx.cfg
	local egg = self.egg
	if t0 < cfg.Beats[1] - 0.05 or t0 >= cfg.Hatch or not egg or egg.broken then return end
	local beats, rng = cfg.Beats, self.rng
	local flag = cfg.Silence <= t0
	if not flag then
		for i, beat in ipairs(beats) do
			self:_once("beat" .. i, beat <= t0, function() self:beat(i, t0) end)
		end

		local difference = cfg.Silence - self.Bank.dvToSilence.stop
		self:_once(
			"build",
			difference <= t0,
			function()
				self.loop.build = self:_sfx("dvToSilence", { start = math.max(0, t0 - difference) })
			end
		)
	end

	self:_once("silence", flag, function()
		for k in pairs(self.loop) do
			self:_cut(k)
		end
		ctx.sfx:StopAll(0.03)
		if self.storm then self.storm:Silence(t0) end
		self.orbTarget, self.ringTarget = 0.03, 0.05
		for _, eggBolt in ipairs(self.eggBolts) do
			eggBolt.untilT = 0
		end
	end)
	local maxValue = 0
	for i, beat in ipairs(beats) do
		if beat <= t0 then
			maxValue = math.max(maxValue, math.exp(-(t0 - beat) * 6) * (0.35 + 0.16 * i))
		end
	end
	local v = if flag then 0 else maxValue + 0.28 * smooth(seg(t0, beats[5], cfg.Silence))
	local eggCenter = self.eggRest - Vector3.new(0, 0.9, 0)
	self.eggCenter = eggCenter
	local product = Vector3.new(math.sin(t0 * 61), math.sin(t0 * 47) * 0.4, math.cos(t0 * 53)) * 0.12 * v
	egg:Place(
		CFrame.new(eggCenter + product)
			* self.eggYaw
			* CFrame.Angles(
				0.038397243543875255 * v * math.sin(t0 * 43),
				0,
				0.038397243543875255 * v * math.cos(t0 * 37)
			)
	)
	local smoothed = smooth(seg(t0, beats[3], cfg.Silence))
	egg:SetGlow(lerp(0.3, 4.5, smoothed))
	egg:SetMarkGlow(0.1 + 0.5 * smoothed)

	self.orbW += (self.orbTarget - self.orbW) * (1 - math.exp(-p * (flag and 16 or 2)))
	self.orbAng += self.orbW * p
	for _, v2 in ipairs(self.orb) do
		if v2.t0 and v2.t0 <= t0 then
			if not v2.shown then
				v2.shown = true
				v2.part.Transparency = 0
			end
			local smoothed2 = smooth(seg(t0, v2.t0, v2.t0 + 0.9))
			local surfacePoint = egg:SurfacePoint(v2.th, v2.h, 1.03)
			local sum = v2.th + self.orbAng * (math.sin(v2.ph) * 0.3 + 0.7)
			local product2 = egg.w * v2.r
			local sum2 = eggCenter
				+ Vector3.new(
					math.cos(sum) * product2,
					egg.h * v2.y + math.sin(self.orbAng * 0.8 + v2.ph) * 0.4,
					math.sin(sum) * product2
				)
			v2.part.CFrame = CFrame.new(surfacePoint:Lerp(sum2, smoothed2))
				* CFrame.Angles(self.orbAng * 1.3 + v2.ph, sum, v2.ph)
		end
	end

	self.ringW += (self.ringTarget - self.ringW) * (1 - math.exp(-p * (flag and 16 or 3)))
	self.ringAng += self.ringW * p
	for _, eggRing in ipairs(self.eggRings) do
		if eggRing.t0 and eggRing.t0 <= t0 then
			local smoothed2 = smooth(seg(t0, eggRing.t0, eggRing.t0 + 0.4))
			eggRing.hoop:set(
				CFrame.new(eggCenter + Vector3.yAxis * egg.h * eggRing.y)
					* CFrame.Angles(0, self.ringAng * eggRing.sp, 0)
					* CFrame.Angles(eggRing.tilt, 0, 0),
				egg.w * eggRing.r * (0.6 + 0.4 * smoothed2),
				0.38,
				0.85 * smoothed2
			)
		end
	end

	if self.arcOn and not flag and self.nextArc <= t0 then
		self.nextArc = t0 + lerp(0.34, 0.1, seg(t0, beats[5], cfg.Silence)) * rng:NextNumber(0.8, 1.3)
		for _, eggBolt in ipairs(self.eggBolts) do
			if eggBolt.untilT <= t0 then
				local p0 = egg:CrackPoint()
				local p1 = egg:CrackPoint()
				if not (p0 and p1 and (p1 - p0).Magnitude > 1.5) then
					break
				end
				local untilT = t0 + rng:NextNumber(0.08, 0.14)
				eggBolt.p0 = p0
				eggBolt.p1 = p1
				eggBolt.untilT = untilT
				eggBolt.nextJag = 0
				eggBolt.jag = 0.2

				return
			end
		end
	end
end

function DivineActs:bolts(p: number)
	for _, list in ipairs({ self.eggBolts, self.strikes }) do
		for _, item in ipairs(list) do
			if p < item.untilT and item.p0 then
				if item.nextJag <= p then
					item.nextJag = p + 0.04
					item:set(
						item.p0,
						item.p1,
						self.rng,
						item.jag or 0.15,
						math.clamp((item.untilT - p) / 0.14, 0, 1) * 0.5 + 0.5
					)
				end
			else
				item:hide()
			end
		end
	end
end

function DivineActs:hatch(hatchT: number)
	local ctx = self.ctx
	local egg = self.egg
	local eggGround = self.eggGround
	local rng = self.rng
	local lite = self.lite
	local w = if egg then egg.w else 18
	local h = if egg then egg.h else 22
	local position = self.eggRest - Vector3.new(0, 0.9, 0)
	self.hatchT = hatchT
	if egg then egg:Break(hatchT, CFrame.fromAxisAngle(Vector3.yAxis, -0.9) * -ctx.fwd) end
	for _, eggRing in ipairs(self.eggRings) do
		eggRing.hoop:hide()
		eggRing.t0 = nil
	end
	for _, eggBolt in ipairs(self.eggBolts) do
		eggBolt.untilT = 0
		eggBolt:hide()
	end
	for _, v in ipairs(self.orb) do
		if v.shown then
			local offset = v.part.Position - position
			local unit = if offset.Magnitude > 0.1 then offset.Unit else Vector3.yAxis
			self.debris:add(v.part, unit * rng:NextNumber(24, 44) + Vector3.yAxis * rng:NextNumber(4, 16), 2.2)
		else
			v.part:Destroy()
		end
	end
	self.orb = {}
	self.hitCount = 0
	self.shadow.Transparency = 1
	self.gapFade = hatchT + 0.4
	self.seamHeat = 1
	self.eqK = 0

	if self.ownFrames then
		pcall(self._hatchFrame, self, hatchT)
	else
		DivineFx.flash(ctx.gui, color2, if self.reduced then 0.18 else 0.45, 0.32)
	end
	local instance = DivineFx.part(ctx.folder, {
		Name = "DivineHatchFlash", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Color = color2, Transparency = 0.1,
		Size = Vector3.one * w * 0.7, CFrame = CFrame.new(position),
	})
	DivineFx.tween(instance, 0.36, { Size = Vector3.one * w * 2.6, Transparency = 1 }, Enum.EasingStyle.Quart)
	task.delay(0.45, function() instance:Destroy() end)
	self.lightHost.CFrame = CFrame.new(position)
	self.underLight.Brightness = 14
	self.underLight.Range = 40
	DivineFx.tween(self.underLight, 0.9, { Brightness = 2.2, Range = 60 })
	local cframe = CFrame.new(eggGround + Vector3.new(0, 0.25, 0))
	self.waves:spawn(hatchT, cframe, w * 0.3, 44, 0.6, 3, 0.5, 1)
	self:_at(hatchT + 0.08, function()
		self.waves:spawn(self.now, cframe, w * 0.3, 66, 1, 2.2, 0.4, 0.8)
	end)
	self:_at(hatchT + 0.18, function()
		self.waves:spawn(self.now, cframe, w * 0.3, 90, 1.5, 1.6, 0.3, 0.55)
	end)
	self.halos:spawn(hatchT, CFrame.new(position) * CFrame.Angles(math.rad(68), 0, 0), 6, 46, 0.8, 1.6, 0.3, 0.9)
	self:_at(
		hatchT + 0.12,
		function()
			self.halos:spawn(
				self.now,
				CFrame.new(position) * CFrame.Angles(math.rad(-62), 0.8, 0),
				6,
				58,
				1.1,
				1.2,
				0.3,
				0.7
			)
		end
	)
	DivineFx.burst(
		ctx.folder,
		CFrame.new(position - Vector3.yAxis * h * 0.2),
		Vector3.new(w * 0.8, h * 0.5, w * 0.8),
		if lite then 10 else 22,
		{
			Texture = DivineFx.SMOKE, Color = ColorSequence.new(
				Color3.fromRGB(255, 242, 208),
				Color3.fromRGB(255, 214, 130)
			),
			LightEmission = 0.55, LightInfluence = 0.2,
			Size = nseq({ 0, 7, 1, 16 }), Transparency = nseq({ 0, 0.4, 0.5, 0.68, 1, 1 }), Lifetime = NumberRange.new(1, 1.9), Speed = NumberRange.new(14, 30),
			SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Drag = 2.2, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25),
		},
		2.4
	)
	DivineFx.burst(ctx.folder, CFrame.new(position), Vector3.new(4, 4, 4), if lite then 20 else 46, {
		Texture = DivineFx.SPARK, Color = ColorSequence.new(color, self.gold), LightEmission = 1, LightInfluence = 0, Size = nseq({
			0, 1.2, 1, 0,
		}),
		Lifetime = NumberRange.new(0.6, 1.4), Speed = NumberRange.new(30, 80), SpreadAngle = Vector2.new(180, 180), Drag = 3,
	}, 1.8)
	local part = DivineFx.part(ctx.folder, {
		Name = "DivineCascade",
		Transparency = 1,
		Size = Vector3.new(44, 1, 44),
		CFrame = CFrame.new(eggGround + Vector3.new(0, 50, 0)),
	})
	self.cascade = DivineFx.emitter(part, {
		Texture = DivineFx.SPARK, Color = ColorSequence.new(color, self.gold), LightEmission = 1, LightInfluence = 0,
		Size = nseq({ 0, 0, 0.1, 0.9, 1, 0 }), Transparency = nseq({ 0, 0.1, 0.8, 0.3, 1, 1 }), Lifetime = NumberRange.new(3, 4.2), Speed = NumberRange.new(7, 13),
		EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(8, 8), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
	})
	self.cascade.Rate = if lite then 20 else 50
	self:_at(hatchT + 3, function()
		if self.cascade then self.cascade.Rate = if self.lite then 6 else 14 end
	end)
	for i = 1, if lite then 1 else 2 do
		local part2 = DivineFx.part(ctx.folder, {
			Name = "DivineRibbon",
			Transparency = 1,
			Size = Vector3.new(0.2, 0.2, 0.2),
			CFrame = CFrame.new(eggGround),
		})
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 1.1, 0)
		attachment.Parent = part2
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0, -1.1, 0)
		attachment2.Parent = part2
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Lifetime = 1.5
		trail.FaceCamera = true
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Texture = DivineFx.SMOKE
		trail.TextureMode = Enum.TextureMode.Stretch
		trail.Color = ColorSequence.new(color, self.gold)
		trail.Transparency = nseq({ 0, 0.25, 0.7, 0.6, 1, 1 })
		trail.WidthScale = nseq({ 0, 1, 1, 0 })
		trail.Parent = part2
		table.insert(self.ribbons, {
			part = part2,
			trail = trail,
			y = (i - 1) * 9 + 2,
			a = (i - 1) * math.pi,
			dir = if i == 1 then 1 else -1,
		})
	end
	local veilHost = DivineFx.part(ctx.folder, {
		Name = "DivineVeil",
		Transparency = 1,
		Size = Vector3.new(5, 3, 5),
		CFrame = CFrame.new(position),
	})
	self.veilHost = veilHost
	self.veil = DivineFx.emitter(veilHost, {
		Texture = DivineFx.SMOKE, Color = ColorSequence.new(
			Color3.fromRGB(255, 244, 214),
			Color3.fromRGB(255, 220, 150)
		),
		LightEmission = 0.35, LightInfluence = 0.3,
		Size = nseq({ 0, 4, 1, 8 }), Transparency = nseq({ 0, 1, 0.15, 0.22, 0.6, 0.4, 1, 1 }), Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(1, 3),
		SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20),
	})
	self.veilRate = 0
	ctx.cam:Shake(0.26, 0.9)

	self:_sfx("dvHatchStab")
	self:_sfx("dvHatchHit")
	self:_sfx("dvHatchBoom")
	self:_sfx("dvHatchGong")
	local dvHymn = self.Bank.dvHymn
	local cfg = ctx.cfg

	local start = dvHymn.drop - (cfg.Drop - cfg.Hatch) + math.max(0, hatchT - cfg.Hatch)
	local function music(start: number)
		local music2 = self:_sfx("dvHymn", { loop = true, start = start })
		if music2 then music2.Looped = false end
		self.loop.music = music2
		if music2 and self.onMusic then pcall(self.onMusic, self, music2) end
	end
	if start >= 0 then
		music(start)
	else
		self:_at(hatchT - start, function() music(math.max(0, self.now - (cfg.Drop - dvHymn.drop))) end)
	end
	self.loop.emerge = self:_sfx("dvEmerge")
	if self.storm then self.storm:Hatch(hatchT) end
end

function DivineActs:drop(punchT: number)
	local ctx, eggGround, rng = self.ctx, self.eggGround, self.rng

	self:_cut("march")
	self:_cut("arcs")
	self:_sfx("dvDropBoom")
	self:_sfx("dvGoldThunder")

	local music = self.loop.music
	local dvHymn = self.Bank.dvHymn
	if music then
		ctx.sfx:Ramp(music, dvHymn.duck, 0.1)
		self:_at(punchT + 1.5, function()
			if not self.finalDucked then ctx.sfx:Ramp(music, dvHymn.ride, 1.4) end
		end)
	end

	if not self.cre.Beast or not self.cre.Beast.Roar then
		if (self.roarN or 0) > 0 then
			for i = 1, self.roarN do
				self:_sfx("dvRoar" .. i)
			end
		else
			self:_sfx("dvRoar")
		end
		self.creature:Trigger("Roar")
	end
	if self.loop.ascend then
		ctx.sfx:Fade(self.loop.ascend, 1.8)
		self.loop.ascend = nil
	end
	if self.storm then
		self.storm:Release(punchT, self.spearTip or self.creature:SeatCF().Position + Vector3.new(0, 8, 0))
	end
	local position = self.creature:SeatCF().Position
	local creaturePosition = self.creature:BodyPoint(self.creature:Length() * 0.3)
	self.halos:spawn(
		punchT,
		CFrame.new(creaturePosition) * CFrame.Angles(math.rad(74), 0, 0),
		8,
		64,
		1.2,
		2.2,
		0.4,
		0.9
	)
	self:_at(
		punchT + 0.14,
		function()
			self.halos:spawn(
				self.now,
				CFrame.new(creaturePosition) * CFrame.Angles(math.rad(-60), 1.1, 0),
				8,
				84,
				1.6,
				1.6,
				0.3,
				0.7
			)
		end
	)
	self.sky:Pulse(punchT, 1.6)
	self.lightHost.CFrame = CFrame.new(position + Vector3.new(0, 5, 0))
	self.underLight.Brightness = 9
	self.underLight.Range = 46
	DivineFx.tween(self.underLight, 0.9, { Brightness = 1.6 })
	if self.cascade then self.cascade:Emit(if self.lite then 6 else 16) end

	local function strike(key: number, t: number)
		self:_at(t, function()
			local strike2 = self.strikes[key]
			local sign = if key == 1 then -1 else 1
			local vector = eggGround + ctx.fwd * rng:NextNumber(50, 78) + ctx.right * sign * rng:NextNumber(14, 42)
			strike2.p0 = self.sky:RimPoint(rng:NextNumber(0, 2 * math.pi), 1.02)
			strike2.p1 = Vector3.new(vector.X, self.gy, vector.Z)
			strike2.untilT, strike2.nextJag, strike2.jag = self.now + 0.3, 0, 0.07
		end)
	end
	strike(1, punchT)
	strike(2, punchT + 0.12)
	ctx.cam:Shake(0.2, 0.6)
	self.punchT = punchT
end

function DivineActs:ascend(p: number, p2: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	if p < cfg.Hatch then return end
	self:_once("hatch", true, function() self:hatch(p) end)
	local difference = p - self.hatchT
	local creature = self.creature

	local cst = self.cst
	local beast = self.cre.Beast
	if beast then
		local reveal = beast.Reveal or { 0.9, 1.9 }
		cst.shade = 1 - smooth(seg(difference, reveal[1], reveal[2]))
		cst.eyes = smooth(seg(difference, 0.12, 0.45))
		cst.look = nil
		cst.lookW = 0
		cst.jaw = 0
		cst.lift = 0
		cst.energy = nil
		local roar = beast.Roar or 3
		cst.glow = math.max(
			smooth(seg(difference, roar - 0.12, roar + 0.2))
				* (1 - 0.55 * smooth(seg(difference, roar + 0.9, roar + 1.8))),
			0.25 * smooth(seg(difference, 1.2, 2.2))
		)
		cst.hero = cfg.HeroStart <= p
		creature:Step(difference, p2, cst)
		self:beast(p, difference, p2)
	else
		cst.shade = 1 - smooth(seg(difference, 0.9, 2.3))
		cst.eyes = smooth(seg(p, cfg.Sovereign + 0.75, cfg.Sovereign + 1.1))
		cst.look = ctx.cam.pos
		cst.lookW = smooth(seg(p, cfg.Sovereign + 0.95, cfg.Sovereign + 1.5))
			* (1 - smooth(seg(p, cfg.Chosen - 0.1, cfg.Chosen + 0.5)))
		local v
		if cfg.Drop <= p then
			v = smooth(seg(p, cfg.Drop, cfg.Drop + 0.18)) * (1 - smooth(seg(p, cfg.Drop + 1.1, cfg.Drop + 1.7)))
		else
			v = 0
		end
		cst.jaw = v
		cst.lift = v
		cst.energy = if p >= cfg.Drop and p < cfg.Drop + 1.1 then seg(p, cfg.Drop, cfg.Drop + 1.1) else nil
		cst.hero = cfg.HeroStart <= p
		creature:Step(difference, p2, cst)
	end

	if self.cascade and p >= cfg.Chosen + 0.3 and not self.cascadeOff then
		self.cascadeOff = true
		self.cascade.Rate = 0
	end

	for i, bodyRing in ipairs(self.bodyRings) do
		local v = if cst.energy then cst.energy - (i - 1) * 0.2 else -1
		if v > 0 and v < 1 then
			bodyRing:set(
				creature:PathFrame(creature:Length() * (1 - v)) * CFrame.Angles(math.rad(90), 0, 0),
				creature:Girth() * 0.95,
				0.4,
				math.sin(math.pi * v) * 0.95
			)
		else
			bodyRing:hide()
		end
	end

	for _, ribbon in ipairs(self.ribbons) do
		local enabled = p < cfg.Chosen + 0.3
		local v = if cfg.HeroStart <= p then 0.45 else 1
		ribbon.y += p2 * 13 * v
		ribbon.a += p2 * 4.2 * v * ribbon.dir
		if ribbon.y > 60 then
			ribbon.y = 2
			ribbon.trail.Enabled = false
			ribbon.skip = 2
		end
		if ribbon.skip then
			ribbon.skip -= 1
			if ribbon.skip <= 0 then
				ribbon.skip = nil
				ribbon.trail.Enabled = enabled
			end
		elseif ribbon.trail.Enabled ~= enabled then
			ribbon.trail.Enabled = enabled
		end
		local v2 = math.sin(ribbon.a * 0.7) * 1.8 + 11.5
		ribbon.part.CFrame = CFrame.new(
			self.eggGround + Vector3.new(math.cos(ribbon.a) * v2, ribbon.y, math.sin(ribbon.a) * v2)
		)
	end

	local smoothed = smooth(seg(p, cfg.Drop + 0.5, cfg.HeroStart + 0.8))
	if smoothed > 0.01 then
		local position = creature:BodyPoint(creature:Length() * 0.3)
		for _, heroRing in ipairs(self.heroRings) do
			heroRing.hoop:set(
				CFrame.new(position) * CFrame.Angles(heroRing.tilt, p * heroRing.sp, heroRing.tilt * 0.5),
				heroRing.r,
				0.5,
				0.28 * smoothed
			)
		end
	end

	self:_once("march", p >= cfg.RiderOn and p < cfg.Drop - 0.5, function()
		self.loop.march = self:_sfx("dvMarch")
	end)
	self:_once(
		"eyes",
		if beast then difference >= 0.15 and difference < 1.5 else p >= cfg.Sovereign + 0.75,
		function() self:_sfx("dvEyes") end
	)

	local v
	if beast then
		v = difference >= (beast.Roar or 3) - 0.85 and difference < (beast.Roar or 3)
	else
		v = p >= cfg.Sovereign + 0.95 and p < cfg.Chosen
	end
	self:_once("breath", v, function() self:_sfx("dvBreath") end)
	self:_once("raise", p >= cfg.SpearRaise and p < cfg.Drop, function()
		self:_sfx("dvRaise")
		if self.storm then self.storm:Raise(p) end
	end)
	local dvThrust = self.Bank.dvThrust
	self:_once(
		"thrust",
		p >= cfg.Drop - dvThrust.peak and p < cfg.Drop,
		function() self:_sfx("dvThrust", { start = math.max(0, p - (cfg.Drop - dvThrust.peak)) }) end
	)
	if ctx.actor then self:_rider(p, p2) end
	self:_once("drop", cfg.Drop <= p, function() self:drop(p) end)
end

local color3 = Color3.fromRGB(246, 240, 226)
local color4 = Color3.fromRGB(255, 222, 150)

function DivineActs:_bxGround(p: string): Vector3?
	local bonePoint = self.creature.BonePoint and self.creature:BonePoint(p)
	if not bonePoint then return nil end
	return Vector3.new(bonePoint.X, self.gy + 0.25, bonePoint.Z)
end

function DivineActs:_bxPuff(vector: Vector3, p: number, max: number, p2: number)
	if self.lite then p = math.max(2, math.floor(p * 0.45)) end
	DivineFx.burst(
		self.ctx.folder,
		CFrame.new(vector + Vector3.new(0, 0.6, 0)),
		Vector3.new(p2 * 0.6, 0.5, p2 * 0.6),
		p,
		{
			Texture = DivineFx.SMOKE, Color = ColorSequence.new(color3, color4), LightEmission = 0.2, LightInfluence = 0.55,
			Size = nseq({ 0, p2 * 0.35, 1, p2 }), Transparency = nseq({ 0, 0.35, 0.6, 0.6, 1, 1 }), Lifetime = NumberRange.new(0.7, 1.3),
			Speed = NumberRange.new(max * 0.6, max), SpreadAngle = Vector2.new(82, 82), EmissionDirection = Enum.NormalId.Top, Drag = 3.2, Acceleration = Vector3.new(0, -2, 0),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
		},
		1.6
	)
end

function DivineActs:beast(_: number, p: number, _: number)
	local ctx = self.ctx
	local beast = self.cre.Beast
	local creature = self.creature
	local v = if self.reduced then 0.4 else 1

	self:_once("bxPaw", beast.Paw and beast.Paw <= p, function()
		local position = self:_bxGround(beast.PawBone or "paw_R") or self.eggGround
		self:_sfx("bxPawHit")
		self:_sfx("bxPawBoom")
		self:_sfx("bxPawRock")
		local cframe = CFrame.new(position)
		self.waves:spawn(self.now, cframe, 1.5, 30, 0.55, 2.2, 0.5, 1)
		self:_at(self.now + 0.07, function()
			self.waves:spawn(self.now, cframe, 1.5, 46, 0.85, 1.4, 0.35, 0.6)
		end)
		self:_bxPuff(position, 22, 34, 9)
		ctx.cam:Shake(v * 0.22, 0.5)
	end)

	self:_once("bxRoar", beast.Roar and beast.Roar <= p, function()
		if (self.roarN or 0) > 0 then
			for i = 1, self.roarN do
				self:_sfx("dvRoar" .. i)
			end
		else
			self:_sfx("dvRoar")
		end
		self:_sfx("bxRoarBell")
		local position = creature:HeadCF().Position
		local v2 = if creature.Heading then creature:Heading() else -ctx.fwd
		local cframe = CFrame.lookAt(position, position + v2) * CFrame.Angles(math.rad(-90), 0, 0)
		self.halos:spawn(self.now, cframe * CFrame.new(0, 3, 0), 3, 30, 0.7, 1.2, 0.35, 0.8)
		self:_at(
			self.now + 0.16,
			function()
				self.halos:spawn(self.now, cframe * CFrame.new(0, 6, 0), 3, 44, 0.9, 0.9, 0.25, 0.55)
			end
		)
		self.lightHost.CFrame = CFrame.new(position)
		self.underLight.Brightness = 5
		self.underLight.Range = 34
		DivineFx.tween(self.underLight, 1.1, { Brightness = 1.4 })
		ctx.cam:Shake(v * 0.16, 0.9)
	end)

	local gallopFrom, gallopTo = beast.GallopFrom or 4.1, beast.GallopTo or 6.6
	if not self.bxStream and p >= gallopFrom - 0.3 and p < gallopTo then
		local bxStreamHost = DivineFx.part(ctx.folder, {
			Name = "DivineCloudStream",
			Transparency = 1,
			Size = Vector3.new(beast.StreamWidth or 46, 5, 2),
			CFrame = CFrame.new(self.eggGround),
		})
		self.bxStreamHost = bxStreamHost
		self.bxStream = DivineFx.emitter(bxStreamHost, {
			Texture = DivineFx.SMOKE, Color = ColorSequence.new(color3, color4), LightEmission = 0.15, LightInfluence = 0.6,
			Size = nseq({ 0, 4, 0.5, 7, 1, 9 }), Transparency = nseq({ 0, 1, 0.15, 0.55, 0.8, 0.6, 1, 1 }), Lifetime = NumberRange.new(1.6, 2.1),
			Speed = NumberRange.new((beast.StreamSpeed or 38) * 0.9, (beast.StreamSpeed or 38) * 1.1), EmissionDirection = Enum.NormalId.Front,
			SpreadAngle = Vector2.new(4, 4),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-12, 12),
		})
		self.bxStream.Rate = 0
		self.loop.bxWind = self:_sfx("bxWind", { loop = true })
	end
	if self.bxStream then
		local flag = p >= gallopFrom - 0.3 and p < gallopTo + 0.2 and not self.skipped
		local bxStreamRate = if flag then (if self.lite then 14 else 36) else 0
		if bxStreamRate ~= self.bxStreamRate then
			self.bxStreamRate = bxStreamRate
			self.bxStream.Rate = bxStreamRate
		end
		if flag then
			local v2 = if creature.Heading then creature:Heading() else -ctx.fwd
			local vector = creature.model and creature.model:GetPivot().Position or self.eggGround
			local position = Vector3.new(vector.X, self.gy + 2.2, vector.Z) + v2 * (beast.StreamAhead or 34)
			self.bxStreamHost.CFrame = CFrame.lookAt(position, position - v2)
		end
		if not flag and self.loop.bxWind and p >= gallopTo + 0.2 then
			ctx.sfx:Fade(self.loop.bxWind, 0.8)
			self.loop.bxWind = nil
		end
	end
	self.bxStep = self.bxStep or 1
	local steps = beast.Steps or {}
	while self.bxStep <= #steps and steps[self.bxStep][1] <= p do
		local step = steps[self.bxStep]
		local bxStep = self.bxStep
		self.bxStep += 1
		if p - step[1] < 0.2 then
			local position = self:_bxGround(step[2])
			if position then
				local flag = string.sub(step[2], 1, 1) ~= "h"
				self:_bxPuff(position, if flag then 6 else 5, 16, 5)
				self.waves:spawn(self.now, CFrame.new(position), 0.8, 9, 0.32, 0.8, 0.4, 0.7)
				self:_sfx(bxStep % 2 == 0 and "bxStepA" or "bxStepB", {
					vol = if flag then nil else 0.75 * ((beast.Sounds.StepA or {}).vol or 0.6),
				})
			end
		end
	end

	self:_once("bxLeap", beast.Leap and p >= beast.Leap - 0.05, function()
		self:_sfx("bxLeapWhoosh")
		self:_sfx("bxLeapGrowl")
		for _, hindBone in ipairs(beast.HindBones or { "hpaw_L", "hpaw_R" }) do
			local bxGround = self:_bxGround(hindBone)
			if bxGround then self:_bxPuff(bxGround, 8, 20, 6) end
		end
	end)
	self:_once("bxLand", beast.Land and beast.Land <= p, function()
		self:_sfx("bxLandBoom")
		self:_sfx("bxLandHit")
		local bxGround = self:_bxGround((beast.FrontBones or { "paw_L", "paw_R" })[1])
		local bxGround2 = self:_bxGround((beast.FrontBones or { "paw_L", "paw_R" })[2])
		local position
		if bxGround and bxGround2 then
			position = bxGround:Lerp(bxGround2, 0.5)
		else
			position = bxGround or bxGround2 or self.eggGround
		end
		self.waves:spawn(self.now, CFrame.new(position), 2, 40, 0.7, 2, 0.45, 0.9)
		self:_bxPuff(position, 20, 30, 9)
		ctx.cam:Shake(v * 0.2, 0.5)
	end)
end

return DivineActs