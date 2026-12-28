local Legendary = require(script.Parent:WaitForChild("Legendary"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RarityReveal = require(script.Parent.Parent:WaitForChild("RarityReveal"))

local Mythic = setmetatable({}, { __index = Legendary })
Mythic.__index = Mythic

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local white = Color3.new(1, 1, 1)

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
local function lerp(a, b, t)
	return a + (b - a) * t
end

local v = {
	reach = {
		Root = Euler(-12),
		Waist = Euler(-36),
		Neck = Euler(-8),
		RightShoulder = Euler(60, 0, 8),
		LeftShoulder = Euler(55, 0, -8),
		RightElbow = Euler(15),
		LeftElbow = Euler(15),
	},
	brace = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-2) },
	tug = { Root = Euler(5), Waist = Euler(10), Neck = Euler(6) },
	recoil = { Root = Euler(-6), Waist = Euler(-16), Neck = Euler(-8) },
	listen = { Root = Euler(-8), Waist = Euler(-20), Neck = Euler(-32) },
	plant = { Root = Euler(-10), Waist = Euler(-22), Neck = Euler(-6) },
	heaveAll = { Root = Euler(18), Waist = Euler(32), Neck = Euler(28) },
	stumble = { Root = Euler(-16), Waist = Euler(-34), Neck = Euler(-14) },
	dragged = { Root = Euler(20), Waist = Euler(24), Neck = Euler(6) },
	strain = { Root = Euler(24), Waist = Euler(36), Neck = Euler(30) },
	stare = { Root = Euler(14), Waist = Euler(8), Neck = Euler(-30) },
	thrown = {
		Root = Euler(16),
		Waist = Euler(22),
		Neck = Euler(14),
		RightShoulder = Euler(120, 0, 30),
		RightElbow = Euler(30),
		LeftShoulder = Euler(40, 0, -50),
		LeftElbow = Euler(40),
	},
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
	leapCrouch = {
		Root = Euler(-12),
		Waist = Euler(-32),
		Neck = Euler(18),
		RightShoulder = Euler(-34, 0, 26),
		RightElbow = Euler(46),
		LeftShoulder = Euler(-38, 0, -24),
		LeftElbow = Euler(26),
	},
	leap = {
		Waist = Euler(8), Neck = Euler(10), RightShoulder = Euler(150, 0, 20), RightElbow = Euler(20), LeftShoulder = Euler(120, 0, -30), LeftElbow = Euler(30),
		RightHip = Euler(40), LeftHip = Euler(-10), RightKnee = Euler(-90), LeftKnee = Euler(-30), RightAnkle = Euler(-25), LeftAnkle = Euler(-10),
	},
}
local function blend(items, items2, alpha: number)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item:Lerp(items2[k] or identity, alpha)
	end
	for k, item in pairs(items2) do
		if not items[k] then result[k] = identity:Lerp(item, alpha) end
	end
	return result
end

local function newPart(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

function Mythic.new(node)
	local legendary = Legendary.new(node)
	setmetatable(legendary, Mythic)
	local cfg = node.cfg
	legendary.crimson = cfg.Bolt
	legendary.blood = cfg.BoltHot
	legendary.ember = Color3.fromRGB(110, 0, 12)
	legendary.beatEnv, legendary.beatT, legendary.zoomEnv = 0, -10, 0

	for _, glyph in ipairs(legendary.glyphs or {}) do
		if glyph.fade and glyph.obj and glyph.obj.Parent then
			for _, child in ipairs(glyph.obj:GetChildren()) do
				child.Parent = glyph.obj.Parent
			end
			glyph.obj:Destroy()
		end
	end
	legendary.glyphs, legendary.glyphAt, legendary.glyphDone = {}, nil, true
	legendary.spearFx = {}
	legendary.lvl, legendary.beatsFired = 0, 0

	local colorSequence = ColorSequence.new(Color3.fromRGB(34, 0, 6))
	local function corrupt(p)
		for _, v in ipairs(p.core) do
			v.Color = colorSequence
			v.LightEmission = 0
		end
		for _, branch in ipairs(p.branches) do
			corrupt(branch)
		end
	end
	for _, list in ipairs({ legendary.bolts, legendary.strikes }) do
		for _, item in ipairs(list) do
			corrupt(item.b)
		end
	end

	for _, mote in ipairs(legendary.motes or {}) do
		mote.part.Size *= 0.55
	end

	local ground = node.ground
	if ground then
		if ground.glowPlate then ground.glowPlate.Color = Color3.fromRGB(90, 0, 10) end
		if ground.light then ground.light.Color = Color3.fromRGB(170, 0, 18) end
		local count = 0
		for _, frag in ipairs(legendary.frags) do
			if frag.heat then
				count += 1
				frag.heat.Color = if count % 3 == 0 then legendary.crimson else legendary.ember
				if frag.light then frag.light.Color = Color3.fromRGB(150, 0, 16) end
			end
		end
		if legendary.embers then
			legendary.embers.Color = ColorSequence.new(legendary.crimson, Color3.fromRGB(40, 0, 6))
		end
	end

	local odds = legendary.odds
	if odds then
		odds.numS.Color = Color3.fromRGB(22, 0, 4)
		odds.capS.Color = Color3.fromRGB(22, 0, 4)
		odds.cap.TextColor3 = Color3.fromRGB(255, 196, 196)
		odds.num.TextColor3 = legendary.crimson
		odds.baseCol = legendary.crimson
		odds.chars = {}
	end

	legendary.beats = {}
	local heartStart = cfg.HeartStart
	while heartStart < cfg.HeartStop - 0.05 do
		local ratio = (heartStart - cfg.HeartStart) / (cfg.HeartStop - cfg.HeartStart)
		local iv = lerp(cfg.HeartSlow or 1.3, cfg.HeartFast or 0.3, smooth(ratio) ^ 1.1)
		table.insert(legendary.beats, { t = heartStart, iv = iv, k = ratio })
		heartStart += iv
	end
	legendary.beatI = 1

	local function onBeat(p: number)
		local v, v2 = p, math.huge
		for _, beat in ipairs(legendary.beats) do
			if v2 > math.abs(beat.t - p) then
				v = beat.t
				v2 = math.abs(beat.t - p)
			end
		end
		return v
	end
	legendary.yankT = onBeat(cfg.Pull2Fail)
	legendary.pull3T = onBeat(cfg.Pull3)

	legendary.after = {}
	local lockAt = cfg.Hatch + (cfg.OddsLockDelay or 0.6)
	local currentLockAt = lockAt
	while currentLockAt > cfg.EggApex do
		table.insert(legendary.after, 1, currentLockAt)
		currentLockAt -= cfg.AfterBeat or 0.8
	end
	legendary.afterI = 1

	if odds and odds.plain then
		local list = {}
		for _, beat in ipairs(legendary.beats) do
			if beat.t >= cfg.OddsTease + 0.5 then table.insert(list, beat.t) end
		end
		for i = 1, #legendary.after - 1 do
			table.insert(list, legendary.after[i])
		end
		odds.revealBeats = {}
		local len = #odds.plain
		for i = 1, len - 1 do
			local clamped = math.clamp(math.floor(i * #list / len + 0.5), 1, #list)
			odds.revealBeats[i] = list[clamped]
		end
		odds.lockAt = lockAt
		for i = 1, len do
			odds.chars[i] = "?"
		end
	end

	local cframe = CFrame.fromAxisAngle(Vector3.yAxis, -0.3) * node.fwd
	cframe = Vector3.new(cframe.X, 0, cframe.Z).Unit

	local moonPos = node.G + cframe * 360 + Vector3.new(0, 78, 0) + node.right * 130
	legendary.moon = newPart(node.folder, {
		Name = "BloodMoon", Shape = Enum.PartType.Ball, Color = Color3.fromRGB(190, 16, 26), Material = Enum.Material.Neon, Transparency = 1,
		Size = Vector3.new(80, 80, 80),
		CFrame = CFrame.new(moonPos - Vector3.new(0, 18, 0)),
	})
	legendary.moonHalo = newPart(node.folder, {
		Name = "BloodMoonHalo", Shape = Enum.PartType.Ball, Color = Color3.fromRGB(120, 0, 14), Material = Enum.Material.Neon, Transparency = 1,
		Size = Vector3.new(124, 124, 124),
		CFrame = CFrame.new(moonPos - Vector3.new(0, 18, 0)),
	})
	legendary.moonPos = moonPos

	legendary.tendrils = {}
	for i = 1, 5 do
		local ang = i / 5 * (2 * math.pi) + legendary.rng:NextNumber(-0.3, 0.3)
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Parent, attachment2.Parent = legendary.boltHost, legendary.boltHost
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera = true
		beam.Segments = 14
		beam.LightEmission = 0.7
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new(Color3.fromRGB(20, 0, 4), legendary.crimson)
		beam.Width0, beam.Width1 = 0.26, 0.07
		beam.Transparency = NumberSequence.new(1)
		beam.Parent = legendary.boltHost
		table.insert(legendary.tendrils, {
			a0 = attachment,
			a1 = attachment2,
			beam = beam,
			ang = ang,
			r = legendary.rng:NextNumber(0.7, 1.3),
			h = legendary.rng:NextNumber(0.5, 1.6),
			ph = legendary.rng:NextNumber(0, 2 * math.pi),
		})
	end

	local mythicVignette = Instance.new("Frame")
	mythicVignette.Name = "MythicVignette"
	mythicVignette.BackgroundTransparency = 1
	mythicVignette.Size = UDim2.fromScale(1, 1)
	mythicVignette.ZIndex = 30
	mythicVignette.Parent = node.gui
	legendary.vignette = mythicVignette
	legendary.vEdges = {}
	local function edge(size: UDim2, position: UDim2, anchorPoint: Vector2, rotation: number)
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.fromRGB(64, 0, 10)
		frame.BackgroundTransparency = 1
		frame.Size = size
		frame.Position = position
		frame.AnchorPoint = anchorPoint
		frame.ZIndex = 30
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = rotation
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		uiGradient.Parent = frame
		frame.Parent = mythicVignette
		table.insert(legendary.vEdges, frame)
	end
	edge(UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90)
	edge(UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 1), Vector2.new(0, 1), 270)
	edge(UDim2.fromScale(0.22, 1), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0)
	edge(UDim2.fromScale(0.22, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)

	legendary.pulsePart = newPart(node.folder, {
		Name = "MythicSpearPulse",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(node.G),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(200, 0, 24)
	pointLight.Range = 6
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = legendary.pulsePart
	legendary.pulseLight = pointLight

	local unit = Vector3.new(legendary.faceIn.X, 0, legendary.faceIn.Z).Unit
	legendary.eyeC = legendary.mouth - Vector3.yAxis * (cfg.EyeDepth or 2.2) + unit * (cfg.HoleHalf * 0.35)
	legendary.eyes = {}
	for _ = 1, 2 do
		table.insert(legendary.eyes, newPart(node.folder, {
			Name = "MythicEye", Color = Color3.fromRGB(255, 34, 44), Material = Enum.Material.Neon, Transparency = 1, Size = Vector3.new(0.3, 0.01, 0.04),
			CFrame = CFrame.new(legendary.eyeC),
		}))
	end
	local pointLight2 = Instance.new("PointLight")
	pointLight2.Color = Color3.fromRGB(255, 20, 36)
	pointLight2.Range = 4.5
	pointLight2.Brightness = 0
	pointLight2.Shadows = false
	pointLight2.Parent = legendary.eyes[1]
	legendary.eyeLight = pointLight2

	local actor = node.actor
	local upperTorso = actor and actor.parts and actor.parts.UpperTorso
	if upperTorso then
		local attachment = Instance.new("Attachment")
		local attachment2 = Instance.new("Attachment")
		attachment.Position = Vector3.new(0, 0.75, 0)
		attachment2.Position = Vector3.new(0, -0.75, 0)
		attachment.Parent = upperTorso
		attachment2.Parent = upperTorso
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 60, 70), Color3.fromRGB(40, 0, 8))
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.Lifetime = 0.28
		trail.LightEmission = 0.6
		trail.FaceCamera = true
		trail.Enabled = false
		trail.Parent = upperTorso
		legendary.trail = trail
	end
	return legendary
end

function Mythic:_screenFlash(p: number, duration: number)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(255, 40, 52)
	frame.BackgroundTransparency = 1 - (if self.ctx.cam.reduced then p * 0.35 else p)
	frame.ZIndex = 40
	frame.Parent = self.ctx.gui
	TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	task.delay(duration + 0.05, function() frame:Destroy() end)
end

function Mythic:_darkRing(mouth: Vector3, y: number, duration: number)
	local part = newPart(self.ctx.folder, {
		Name = "MythicRing", Shape = Enum.PartType.Cylinder, Color = Color3.fromRGB(24, 2, 6),
		Material = Enum.Material.SmoothPlastic, Transparency = 0.35, Size = Vector3.new(0.14, 1, 1),
		CFrame = CFrame.new(Vector3.new(mouth.X, self.gy + 0.08, mouth.Z)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.14, y, y),
		Transparency = 1,
	}):Play()
	task.delay(duration + 0.1, function() part:Destroy() end)
end

function Mythic:_smoke(position: Vector3, count: number, max: number, value: number)
	local part = newPart(self.ctx.folder, {
		Name = "MythicSmoke",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = CFrame.new(position),
	})
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(40, 4, 8), Color3.fromRGB(14, 2, 4))
	particleEmitter.LightInfluence = 0.3
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, value),
		NumberSequenceKeypoint.new(1, value * 2.6),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.6, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.9, 1.6)
	particleEmitter.Speed = NumberRange.new(max * 0.4, max)
	particleEmitter.SpreadAngle = Vector2.new(60, 60)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Drag = 3
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	particleEmitter:Emit(count)
	task.delay(2, function() part:Destroy() end)
end

function Mythic:_beat(p: number, t: number, beatIv: number, flag: boolean?)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local sfx = ctx.sfx
	self.beatT = p
	self.beatIv = beatIv
	self.beatK = if flag then 0.35 else t
	self.pulseT = p
	local maxLen = math.min(0.55, beatIv * 0.9)
	if flag then
		sfx:Play("heart", { vol = 0.45, maxLen = 0.55 })
		sfx:Play("heartSub", { vol = 0.12, speed = 0.55 })
	else
		self.beatsFired += 1
		sfx:Play("heart", { vol = t * 0.28 + 0.72, maxLen = maxLen, speed = t * 0.1 + 0.94 })
		sfx:Play("heartSub", { vol = t * 0.32 + 0.1, speed = t * 0.08 + 0.6 })
		ctx.cam:Shake(t * 0.05 + 0.018, 0.16)
		if cfg.CrackStart <= p then
			self:_ring(self.mouth, lerp(5, 11, t), self.crimson, (1 - t) * 0.2 + 0.4, true)
			if t > 0.45 then
				self:_darkRing(self.mouth, lerp(8, 14, t), 0.5)
			end
		end

		if cfg.CrackStart <= p and t > 0.2 then
			local angle = self.rng:NextNumber(0, 2 * math.pi)
			self:_dustAt(
				self.mouth + Vector3.new(math.cos(angle), 0, math.sin(angle)) * self.rng:NextNumber(1, cfg.RingHalf),
				math.floor(t * 6 + 4),
				t + 1
			)
		end
		for _, rock in ipairs(self.rocks) do
			rock.hop = p
		end

		if cfg.GlowStart <= p and t > 0.15 then
			self:_arc(p)
			if t > 0.6 then self:_arc(p) end
		end

		if p >= self.yankT and p < self.pull3T and self.dragP then
			self:_dustAt(self.dragP, 5, 0.9)
			sfx:Play("drag", { vol = t * 0.12 + 0.24 })
		end
	end

	local odds = self.odds
	if odds and odds.plain and not odds.locked and not odds.countUp and cfg.OddsTease <= p then
		local flag2 = false
		if
			odds.revealed < #odds.plain - 1
			and odds.revealBeats[odds.revealed + 1]
			and p >= odds.revealBeats[odds.revealed + 1] - 0.001
		then
			odds.revealed += 1
			flag2 = true
		end
		self:_reroll(nil)
		odds.pop = p
		local clamp01_2 = clamp01((p - cfg.OddsTease) / (odds.lockAt - cfg.OddsTease))
		if flag2 then
			RarityReveal.Sfx("CineTick", 0.6 + 0.15 * clamp01_2, 0.95 + 0.5 * clamp01_2)
		else
			RarityReveal.Sfx("CineTick", 0.3 + 0.18 * clamp01_2, 0.75 + 0.6 * clamp01_2)
		end
		odds.dubAt = p + math.clamp(beatIv * 0.22, 0.13, 0.2)
	end
end

local function pulse(p: number, p2: number, p3: number)
	if p < 0 then return 0 end
	if p < p2 then
		local ratio = p / p2
		return smooth(ratio)
	end

	return math.exp(-(p - p2) * p3)
end

function Mythic:_eyes(p: number)
	local cfg = self.ctx.cfg
	if not self.eyes then return end
	local eyesOn = cfg.EyesOn or cfg.HeartStop + 0.06
	local eyesOff = cfg.EyesOff or cfg.BreakFree - 0.06
	local v = (p - eyesOn) / 0.07
	local product = smooth(v) * (1 - smooth((p - (eyesOff - 0.05)) / 0.05))
	if eyesOn > p or eyesOff <= p or product <= 0.01 then
		for _, eye in ipairs(self.eyes) do
			eye.Transparency = 1
		end
		self.eyeLight.Brightness = 0
		return
	end
	self:_once("eyesSfx", true, function() self.ctx.sfx:Play("eyes") end)
	local position = workspace.CurrentCamera.CFrame.Position
	local cframe = CFrame.lookAt(self.eyeC, position)
	for i, eye in ipairs(self.eyes) do
		local sign = if i == 1 then -1 else 1
		local position2 = self.eyeC + cframe.RightVector * sign * 0.26
		eye.CFrame = CFrame.lookAt(position2, position) * CFrame.Angles(0, 0, -sign * math.rad(13))
		eye.Size = Vector3.new(0.3, 0.005 + 0.095 * product, 0.04)
		eye.Transparency = 0.04
	end
	self.eyeLight.Brightness = 2.2 * product
end

function Mythic:_tendrils(p: number)
	local spear = self.ctx.spear
	if not spear or not spear.model or not self.tendrils then return end
	local vector3 = Vector3.new(self.H0.Position.X, self.gy, self.H0.Position.Z)
	local spearNow = self.spearNow or self.H0
	local worldVector = (spearNow.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis)
	local vector3_2 = Vector3.new(spearNow.Position.X, self.gy, spearNow.Position.Z)
	if self.snapT then
		local difference = p - self.snapT
		if difference > 0.32 then
			for _, tendril in ipairs(self.tendrils) do
				tendril.beam.Transparency = NumberSequence.new(1)
			end
			self.tendrils = nil
			return
		end

		local v = difference / 0.25
		local smoothed = smooth(v)
		for _, tendril in ipairs(self.tendrils) do
			local vector3_3 = Vector3.new(math.cos(tendril.ang), 0, math.sin(tendril.ang))
			tendril.a1.WorldPosition = tendril.snapFrom + vector3_3 * 2.6 * smoothed + Vector3.new(0, 1.1, 0) * smoothed
			tendril.beam.CurveSize0, tendril.beam.CurveSize1 = 2.2 * (1 - smoothed), 1.6 * smoothed
			tendril.beam.Transparency = NumberSequence.new(0.1 + 0.9 * smoothed)
		end
		return
	end
	local result = seg(p, self.yankT - 0.05, self.yankT + 0.35)
	local smoothed = smooth(result)
	local beatEnv = self.beatEnv or 0
	for _, tendril in ipairs(self.tendrils) do
		tendril.a0.WorldPosition = vector3
			+ Vector3.new(math.cos(tendril.ang), 0, math.sin(tendril.ang)) * tendril.r
			- Vector3.new(0, 0.05, 0)
		tendril.a1.WorldPosition = vector3_2
			+ worldVector * (tendril.h * (0.6 + 0.4 * smoothed))
			+ Vector3.new(math.cos(tendril.ang), 0, math.sin(tendril.ang)) * 0.08
		local product = math.sin(p * 5 + tendril.ph) * (0.9 - 0.5 * beatEnv)
		tendril.beam.CurveSize0, tendril.beam.CurveSize1 = 1.2 * product, -0.8 * product
		tendril.beam.Transparency = NumberSequence.new(1 - smoothed * (0.72 + 0.28 * beatEnv))
		tendril.beam.Width0 = 0.26 + 0.1 * beatEnv
	end
end

function Mythic:_warning(p: number, amount: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local sfx = ctx.sfx

	local difference = p - self.beatT
	local clamped = math.clamp((self.beatIv or 1) * 0.22, 0.13, 0.2)
	self.beatEnv = pulse(difference, 0.04, 8) + pulse(difference - clamped, 0.035, 10) * 0.5
	self.zoomEnv = pulse(difference, 0.07, 4.2) + pulse(difference - clamped, 0.06, 5) * 0.35
	if self.silent then self.beatEnv, self.zoomEnv = 0, 0 end

	while self.beats[self.beatI] and self.beats[self.beatI].t <= p do
		local beat = self.beats[self.beatI]
		self.beatI += 1
		if p - beat.t < 0.25 then self:_beat(beat.t, beat.k, beat.iv) end
	end

	while self.after[self.afterI] and self.after[self.afterI] <= p do
		local entry = self.after[self.afterI]
		self.afterI += 1
		if self.afterI <= #self.after then self:_beat(entry, 1, 0.8, true) end
	end
	self:_eyes(p)
	self:_tendrils(p)
	if p < cfg.HeartStart then return end

	if p >= cfg.HeartStop and p < cfg.BreakFree then
		if not self.silent then
			self.silent = true
			for _, v in ipairs({ self.drone, self.rumble, self.spearHum }) do
				sfx:Fade(v, 0.06)
			end
			self.drone, self.rumble, self.spearHum = nil, nil, nil
			for _, v in ipairs(sfx.live) do
				if v.Parent then sfx:Fade(v, 0.08) end
			end
		end
		return
	end
	if cfg.BreakFree <= p then
		self.silent = false
		return
	end

	local result = seg(p, cfg.HeartStart, cfg.HeartStop)
	self:_once("drone", true, function()
		self.drone = sfx:Play("drone", { loop = true, vol = 0.03 })
		sfx:Ramp(self.drone, 0.2, 5)
	end)
	self:_once(
		"rumble",
		cfg.CrackStart <= p,
		function() self.rumble = sfx:Play("rumble", { loop = true, vol = 0.08 }) end
	)
	if self.rumble then self.rumble.Volume = 0.08 + 0.3 * result end
	self:_once("charge", self.pull3T <= p, function()
		sfx:Play("charge", { speed = 0.75, vol = 0.32 })
	end)
	ctx.cam:Shake(0.005 + 0.022 * result * result, 0.2)
	local ground = ctx.ground
	if ground and ground.light then
		ground.light.Brightness = ground.light.Brightness * 0.45 * (1 + 1.4 * self.beatEnv) + 0.8 * result
		ground.light.Range = 12 + 6 * result
	end

	self:_once("rocks", self.yankT <= p, function() self:_spawnRocks() end)
	for _, rock in ipairs(self.rocks) do
		rock.t0 += amount
		local v = if rock.hop then math.exp(-(p - rock.hop) * 7) * 0.45 else 0
		local v2 = rock.t0 / 0.9
		local product = smooth(v2) * rock.h
		rock.part.CFrame = CFrame.new(rock.base + Vector3.yAxis * (product + v + math.sin(p * 3 + rock.ph) * 0.1))
			* CFrame.Angles(rock.spin.X * p, rock.spin.Y * p, rock.spin.Z * p)
	end
end

function Mythic:_lightGrab()
	if self.lit then return end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	self.lit = {
		amb = Lighting.OutdoorAmbient, ambI = Lighting.Ambient, atm = atmosphere,
		aColor = atmosphere and atmosphere.Color, aDecay = atmosphere and atmosphere.Decay, aDens = atmosphere
			and atmosphere.Density,
	}
end

function Mythic:_lightApply(alpha: number)
	local lit = self.lit
	if not lit then return end
	pcall(function()
		Lighting.OutdoorAmbient = lit.amb:Lerp(Color3.fromRGB(118, 26, 32), alpha * 0.6)
		Lighting.Ambient = lit.ambI:Lerp(Color3.fromRGB(70, 10, 14), alpha * 0.5)
		local last = { out = Lighting.OutdoorAmbient, amb = Lighting.Ambient }
		if lit.atm and lit.atm.Parent then
			lit.atm.Color = lit.aColor:Lerp(Color3.fromRGB(150, 40, 46), alpha * 0.65)
			lit.atm.Decay = lit.aDecay:Lerp(Color3.fromRGB(70, 8, 14), alpha * 0.65)
			lit.atm.Density = lit.aDens + alpha * 0.06
			last.ac, last.ad, last.ade = lit.atm.Color, lit.atm.Decay, lit.atm.Density
		end
		lit.last = last
	end)
end

function Mythic:_lightRestore()
	local lit = self.lit
	if not lit then return end
	self.lit = nil
	pcall(function()
		local last = lit.last
		if not last then return end
		if Lighting.OutdoorAmbient == last.out then Lighting.OutdoorAmbient = lit.amb end
		if Lighting.Ambient == last.amb then Lighting.Ambient = lit.ambI end
		if lit.atm and lit.atm.Parent and last.ac then
			if lit.atm.Color == last.ac then lit.atm.Color = lit.aColor end
			if lit.atm.Decay == last.ad then lit.atm.Decay = lit.aDecay end
			if math.abs(lit.atm.Density - last.ade) < 0.0001 then lit.atm.Density = lit.aDens end
		end
	end)
end

function Mythic:_atmosphere(atmT: number)
	local cfg = self.ctx.cfg
	local clamped = math.clamp(atmT - (self.atmT or atmT), 0, 0.1)
	self.atmT = atmT
	if cfg.HeartStart <= atmT and not self.cc then
		local mythicBloodMoon = Instance.new("ColorCorrectionEffect")
		mythicBloodMoon.Name = "MythicBloodMoon"
		mythicBloodMoon.Parent = Lighting
		self.cc = mythicBloodMoon
		self:_lightGrab()
	end

	local v = if #self.beats > 0 then self.beatsFired / #self.beats else 0
	self.lvl += (v - self.lvl) * (1 - math.exp(-clamped * 2.2))
	local result = seg(atmT, cfg.Hatch + 0.4, cfg.Hatch + 1.6)
	local smoothed = smooth(result)
	local alpha = self.lvl ^ 1.5 * (1 - smoothed)
	local product = (self.beatEnv or 0) * (1 - smoothed)
	if self.cc then
		self.cc.TintColor = white:Lerp(Color3.fromRGB(255, 150, 145), alpha)
		self.cc.Brightness = -0.17 * alpha - 0.035 * product * alpha
		self.cc.Contrast = 0.24 * alpha
		self.cc.Saturation = -0.28 * alpha
	end
	if self.lit then
		if smoothed >= 1 then
			self:_lightRestore()
		else
			self:_lightApply(alpha)
		end
	end
	if self.moon then
		local v2 = self.lvl * 1.1
		local product2 = smooth(v2) * (1 - smoothed)
		local position = self.moonPos - Vector3.new(0, 18, 0) * (1 - product2)
		self.moon.CFrame, self.moonHalo.CFrame = CFrame.new(position), CFrame.new(position)
		self.moon.Transparency = 1 - 0.95 * product2
		self.moonHalo.Transparency = 1 - (0.2 + 0.12 * product) * product2
	end

	if self.vEdges then
		local value
		if self.silent then
			value = 0.42 * self.lvl
		else
			value = (0.22 * alpha + product * (0.16 + 0.42 * self.lvl))
				* (1 - smooth(seg(atmT, cfg.EggBurst, cfg.EggApex)))
		end
		if self.ctx.cam.reduced then value *= 0.6 end
		for _, vEdge in ipairs(self.vEdges) do
			vEdge.BackgroundTransparency = 1 - math.clamp(value, 0, 0.85)
		end
	end
end

function Mythic:_glyphsToGold(_: number) end

function Mythic:_spearAwake(p: number, p2: number)
	Legendary._spearAwake(self, p, p2)
	local beatEnv = self.beatEnv or 0
	if self.moteLight and self.moteLight.Brightness > 0 then
		self.moteLight.Brightness = self.moteLight.Brightness * 0.6 + 3 * beatEnv
		self.moteLight.Range = 7 + 4 * beatEnv
	end
	if self.pulseLight then
		local cfg = self.ctx.cfg
		local flag = p >= cfg.HeartStart and p < cfg.BreakFree and not self.silent
		if flag then self.pulsePart.CFrame = CFrame.new(self:_spearTop()) end
		local result = seg(p, cfg.HeartStart, cfg.HeartStop)
		self.pulseLight.Brightness = if flag then (0.4 + 3.2 * result) * beatEnv else 0
		self.pulseLight.Range = 5 + 5 * result
	end
end

function Mythic:_ground(p: number, radius: number, p2: number?)
	Legendary._ground(self, p, radius, p2)
	local beatEnv = self.beatEnv or 0
	local result = seg(p, self.ctx.cfg.HeartStart, self.ctx.cfg.HeartStop)
	for _, frag in ipairs(self.frags) do
		if frag.light then frag.light.Brightness *= self.silent and 0.1 or 0.4 end
		if frag.heat and self.silent then
			frag.heat.Transparency = math.max(frag.heat.Transparency, 0.85)
		end
	end
	for _, seam in ipairs(self.seams or {}) do
		if seam.core.Transparency < 1 then
			local remaining = 1 - seam.core.Transparency
			local v = if self.silent then 0.22 else (0.3 + 0.7 * beatEnv) * (0.7 + 0.3 * result)
			seam.core.Transparency = 1 - math.clamp(remaining * v + 0.15 * beatEnv * result, 0, 1)
			seam.core.Color = self.crimson:Lerp(Color3.fromRGB(255, 120, 120), 0.6 * beatEnv)
		end
	end
end

function Mythic:_erupt(flashT: number)
	local ctx = self.ctx
	local mouth = self.mouth
	local sfx = ctx.sfx
	sfx:Play("rupture")
	sfx:Play("ruptureBoom")
	sfx:Play("thunder", { vol = 0.7 })
	sfx:Play("slam")
	sfx:Play("burst")
	sfx:Play("heartSub", { vol = 0.6, speed = 0.5 })
	task.delay(0.08, function()
		sfx:Play("rubble")
		sfx:Play("fly")
	end)
	if ctx.ground then ctx.ground:Burst(flashT) end
	ctx.cam:Shake(0.55, 0.9)

	for i, strike in ipairs(self.strikes) do
		local sign = if i == 1 then 1 else -1
		local vector = mouth + ctx.right * sign * self.rng:NextNumber(0.6, 1.4)
		strike.p0 = Vector3.new(vector.X, self.gy + 0.05, vector.Z)
		strike.p1 = vector
			+ Vector3.new(0, 60, 0)
			+ Vector3.new(self.rng:NextNumber(-10, 10), 0, self.rng:NextNumber(-10, 10))
		strike.untilT, strike.nextJag, strike.big = flashT + 0.32 + 0.06 * i, 0, true
	end
	self.flashPart.CFrame = CFrame.new(mouth + Vector3.new(0, 3, 0))
	self.flashT = flashT

	local part = newPart(ctx.folder, {
		Name = "MythicColumn", Shape = Enum.PartType.Cylinder, Color = self.crimson, Material = Enum.Material.Neon, Transparency = 0.15, Size = Vector3.new(44, 3.2, 3.2),
		CFrame = CFrame.new(mouth + Vector3.new(0, 22, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	local part2 = newPart(ctx.folder, {
		Name = "MythicColumnCore", Shape = Enum.PartType.Cylinder, Color = Color3.fromRGB(18, 0, 4), Material = Enum.Material.SmoothPlastic, Transparency = 0.05,
		Size = Vector3.new(44.2, 1.6, 1.6),
		CFrame = CFrame.new(mouth + Vector3.new(0, 22, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	})
	TweenService:Create(part, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(44, 9, 9),
		Transparency = 1,
	}):Play()
	TweenService:Create(part2, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(44.2, 0.2, 0.2),
		Transparency = 1,
	}):Play()
	task.delay(0.9, function()
		part:Destroy()
		part2:Destroy()
	end)

	self:_ring(mouth, 32, self.crimson, 0.6, true)
	task.delay(0.08, function()
		if self.boltHost.Parent then self:_darkRing(mouth, 44, 0.85) end
	end)
	task.delay(0.18, function()
		if self.boltHost.Parent then self:_ring(mouth, 54, self.blood, 0.9, true) end
	end)
	self:_smoke(mouth + Vector3.new(0, 0.5, 0), 34, 22, 3)
	self:_dustAt(mouth, 26, 3)
	self:_sparks(mouth + Vector3.new(0, 0.5, 0), 70, 28, 0.55)
	self:_screenFlash(0.55, 0.6)

	for _, rock in ipairs(self.rocks) do
		local product = (rock.part.Position - mouth) * Vector3.new(1, 0, 1)
		local unit = if product.Magnitude > 0.1 then product.Unit else Vector3.xAxis
		self:_fling(rock.part, unit * self.rng:NextNumber(10, 18) + Vector3.yAxis * self.rng:NextNumber(16, 26))
	end
	self.rocks = {}
	self.fragsThrown = true
	for _, frag in ipairs(self.frags) do
		if frag.part then
			local product = (frag.part.Position - mouth) * Vector3.new(1, 0, 1)
			local unit = if product.Magnitude > 0.1 then product.Unit else Vector3.zAxis
			self:_fling(frag.part, unit * self.rng:NextNumber(8, 16) + Vector3.yAxis * self.rng:NextNumber(18, 30))
		end
	end
	local color = if ctx.ground and ctx.ground.tile then ctx.ground.tile.Color else Color3.fromRGB(150, 130, 110)
	for _ = 1, 12 do
		local number = self.rng:NextNumber(0.4, 1)
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		local part3 = newPart(ctx.folder, {
			Name = "EruptRock", Color = color:Lerp(Color3.new(0, 0, 0), self.rng:NextNumber(0.1, 0.45)), Material = Enum.Material.Slate,
			Size = Vector3.new(number, number, number), CFrame = CFrame.new(
				mouth + Vector3.new(math.cos(angle), 0.5, math.sin(angle)) * 1.2
			),
		})
		self:_fling(
			part3,
			Vector3.new(math.cos(angle), 0, math.sin(angle)) * self.rng:NextNumber(6, 16)
				+ Vector3.yAxis * self.rng:NextNumber(24, 40)
		)
	end
end

function Mythic:_breakFree(p: number)
	local ctx = self.ctx
	local sfx = ctx.sfx
	self.silent = false
	sfx:Play("heartFinal")
	sfx:Play("heart", { vol = 1, speed = 0.85, maxLen = 0.6 })
	sfx:Play("heartSub", { vol = 0.55, speed = 0.55 })
	sfx:Play("extract")
	sfx:Play("crackBig", { speed = 1.1, vol = 0.45 })
	sfx:Play("zap", { speed = 0.55, vol = 0.4 })
	self.beatT = p
	self.beatIv = 1
	self.beatK = 1
	self.pulseT = p
	ctx.cam:Shake(0.3, 0.42)
	self:_ring(self.mouth, 16, self.crimson, 0.45, true)
	self:_darkRing(self.mouth, 20, 0.6)
	self:_sparks(self:_spearTop(), 34, 16, 0.38)
	self:_screenFlash(0.26, 0.3)
	if self.tendrils then
		self.snapT = p
		for _, tendril in ipairs(self.tendrils) do
			tendril.snapFrom = tendril.a1.WorldPosition
			self:_sparks(tendril.a1.WorldPosition, 6, 9, 0.25)
		end
	end
end

local list = { "?", "#", "@", "$", "%", "?", "#" }

function Mythic:_reroll(p: number?)
	local odds = self.odds
	for i = 1, #odds.plain do
		if i > odds.revealed and (p == nil or p == i) then
			if i < #odds.plain and self.rng:NextNumber() < 0.38 then
				odds.chars[i] = tostring(self.rng:NextInteger(if i == 1 then 1 else 0, 9))
			else
				odds.chars[i] = list[self.rng:NextInteger(1, #list)]
			end
		end
	end
	local texts = {}
	for i = 1, #odds.plain do
		if i <= odds.revealed then
			table.insert(texts, '<font color="' .. "#FF9A9A" .. '">' .. odds.plain:sub(i, i) .. "</font>")
		else
			table.insert(texts, '<font color="' .. "#D0283A" .. '">' .. odds.chars[i] .. "</font>")
		end
	end
	odds.num.Text = "1 IN " .. table.concat(texts)
end

function Mythic:_oddsTease(p: number)
	local cfg = self.ctx.cfg
	local odds = self.odds
	if not odds or not odds.root.Parent then return end
	if odds.locked then return Legendary._oddsTease(self, p) end
	if odds.countUp then return Legendary._countOdds(self, p) end
	local v = (p - cfg.OddsTease) / 0.3
	local smoothed = smooth(v)
	odds.num.TextTransparency, odds.numS.Transparency = 1 - smoothed, 1 - smoothed
	odds.cap.TextTransparency, odds.capS.Transparency = 1 - smoothed * 0.15, 1 - smoothed * 0.15
	if smoothed <= 0 then return end
	odds.cap.Text = "CALCULATING" .. string.rep(".", math.floor(p * 3) % 3 + 1)
	if not odds.plain then
		odds.num.Text = "1 IN ???"
		return
	end
	if odds.lockAt <= p then
		self:_lockOdds(p)
		return
	end
	if not odds.started then
		odds.started = true
		self:_reroll(nil)
	end

	if odds.dubAt and odds.dubAt <= p then
		odds.dubAt = nil
		self:_reroll(nil)
		RarityReveal.Sfx("CineTick", 0.2, 0.7)
	end

	if not self.silent and (odds.flickT or 0) <= p and odds.revealed < #odds.plain then
		odds.flickT = p + 0.16
		self:_reroll(self.rng:NextInteger(odds.revealed + 1, #odds.plain))
	end

	local beatEnv = self.beatEnv or 0
	odds.scale.Scale = (self.ctx.uiScale or 1) * (0.9 + 0.12 * beatEnv)
	odds.num.TextColor3 = self.crimson:Lerp(white, 0.4 * beatEnv)
end

function Mythic:_lockOdds(p: number)
	if self.odds and self.odds.locked then return end
	Legendary._lockOdds(self, p)
	self.ctx.sfx:Play("heartFinal", { vol = 0.6 })
	self.ctx.sfx:Play("heart", { vol = 0.7, maxLen = 0.55 })
end

function Mythic:_actor(p: number)
	local ctx = self.ctx
	local actor, spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	if p < cfg.Pull1 then return Legendary._actor(self, p) end
	local faceIn, sideR = self.faceIn, self.sideR
	local difference = -faceIn * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local difference2 = -faceIn * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local h0 = self.H0
	local flag, flag2 = false, false
	local clamped = math.clamp(p - (self.lastT or p), 0, 0.1)
	self.lastT = p
	local position = self.H0.Position + self.gripOff
	local sum = self.mouth + Vector3.new(0, 0.3, 0)
	local beatEnv = self.beatEnv or 0
	local unit = Vector3.new(faceIn.X, 0, faceIn.Z).Unit

	if p < cfg.BreakFree then
		local result, result2 = 1.5, 0.45
		local _reach = v.reach
		local result3
		local _cg = self.cg
		local v2
		local v3 = 0
		local v4 = 0
		local v5 = 0
		local remaining = 1
		local currentPosition = position
		local z
		local v6 = 0
		if p < cfg.Pull1Fail then
			local result4 = seg(p, cfg.Pull1, cfg.Pull1Peak)
			result3 = blend(v.reach, v.tug, smooth(result4))
			v2 = self.cg + 0.05 * smooth(result4)
			v3 = 0.07 * smooth(result4)
			v4 = 2 * smooth(result4)
			v5 = 0.01 * smooth(result4)
			z = 0.1 * smooth(result4)
			self:_once("creak1", true, function() sfx:Play("creak") end)
		elseif p < cfg.HeartStart then
			local result4 = seg(p, cfg.Pull1Fail, cfg.HeartStart)
			local product = math.exp(-result4 * 7) * math.sin(result4 * 26)
			result3 = blend(v.recoil, v.brace, smooth(result4))
			v2 = self.cg + 0.06
			v3 = 0.07 * (1 - smooth(result4 * 4)) + product * 0.02
			v4 = 2 * (1 - smooth(result4 * 3)) - product * 2
			z = math.exp(-result4 * 6) * -0.2
			self:_once("snap1", true, function()
				sfx:Play("snapBack")
				sfx:Play("clunk")
				self:_dustAt(ctx.G, 6, 0.9)
				ctx.cam:Shake(0.08, 0.22)
			end)
		elseif p < cfg.Pull2 then
			local result4 = seg(p, cfg.HeartStart, cfg.Pull2)
			result3 = blend(v.brace, v.listen, smooth(result4 * 1.6))
			v2 = self.cg + 0.08 * smooth(result4)
			v5 = 0.004
			z = 0.04
			currentPosition = if result4 < 0.2 then position else sum
		elseif p < self.yankT then
			local result4 = seg(p, cfg.Pull2, cfg.Pull2 + 0.22)
			local smoothed = smooth(result4)
			local result5 = seg(p, cfg.Pull2 + 0.15, cfg.Pull2Peak)
			result = lerp(1.5, 2.2, smoothed)
			result2 = lerp(0.45, 1, smoothed)
			result3 = blend(blend(v.brace, v.plant, smoothed), v.heaveAll, smooth(result5))
			local smoothed2 = smooth(result5)
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(p * 47) * 3.5 * smoothed2)
			result3.Root = (result3.Root or identity) * Euler(math.sin(p * 39) * 1.6 * smoothed2)
			v2 = self.cg + 0.12 * smoothed + 0.3 * smooth(result5) + math.sin(p * 31) * 0.04 * smoothed2
			v3 = 0.05 + math.abs(math.sin(p * 13)) * 0.05 * smoothed2
			v4 = 3 * smooth(result5)
			v5 = 0.012 + 0.09 * smoothed2 + 0.03 * beatEnv
			z = 0.32 * smooth(result5)
			self:_once("plant2", true, function()
				sfx:Play("stomp")
				self:_dustAt(self.Pg, 6, 1)
			end)
			self:_once("grind2", p >= cfg.Pull2 + 0.2, function()
				sfx:Play("grind", { speed = 0.55 })
			end)
			if smoothed2 > 0.3 and (self.nextRattle or 0) <= p then
				self.nextRattle = p + self.rng:NextNumber(0.09, 0.15)
				sfx:Play("rattle", { vol = 0.18 + 0.22 * smoothed2 })
			end
		elseif p < self.pull3T then
			local result4 = seg(p, self.yankT, self.pull3T)
			local v7 = math.exp(-(p - self.yankT) * 6)
			v3 = -0.22 - 0.55 * smooth(result4) - 0.1 * beatEnv - v7 * 0.18
			v6 = 0.12 + 0.5 * smooth(result4) + 0.07 * beatEnv
			result = 2
			result2 = 0.9
			result3 = blend(v.stumble, v.dragged, smooth(seg(p, self.yankT + 0.1, self.yankT + 0.55)))
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(p * 41) * 2.5)
			v2 = self.cg + 0.3 + 0.12 * smooth(result4)
			v5 = 0.025 + 0.03 * beatEnv
			local result5 = seg(p, self.yankT, self.yankT + 0.5)
			z = lerp(-0.3, 0.38, smooth(result5))

			remaining = 1 - v7 * 0.6
			currentPosition = if math.sin(p * 2.2) > 0.2 then sum else position
			self:_once("yank", true, function()
				sfx:Play("clunk", { speed = 0.5, vol = 0.6 })
				sfx:Play("shift")
				sfx:Play("blast", { speed = 0.55, vol = 0.35 })
				self:_dustAt(self.Pg, 10, 1.3)
				ctx.cam:Shake(0.16, 0.35)
			end)
		elseif p < cfg.HeartStop then
			local result4 = seg(p, self.pull3T, cfg.Pull3Peak)
			result = 2.2
			result2 = 1
			result3 = blend(v.dragged, v.strain, smooth(seg(p, self.pull3T, self.pull3T + 0.4)))
			local v7 = 0.6 + 0.4 * smooth(result4)
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(p * 53) * 3.5 * v7)
			result3.Neck = (result3.Neck or identity) * Euler(math.sin(p * 47) * 2.5 * v7)
			v3 = lerp(-0.77, -0.15, smooth(result4)) + math.sin(p * 37) * 0.03
			v6 = lerp(0.62, 0.28, smooth(result4))
			v2 = self.cg + 0.42 - 0.06 * smooth(result4)
			v5 = 0.05 + 0.06 * smooth(result4) + 0.03 * beatEnv
			z = 0.42
			self:_once("final", true, function()
				sfx:Play("stomp")
				sfx:Play("grind", { speed = 0.65, vol = 0.6 })
				self:_dustAt(self.Pg, 8, 1.1)
			end)
			if (self.nextRattle or 0) <= p then
				self.nextRattle = p + self.rng:NextNumber(0.07, 0.12)
				sfx:Play("rattle", { vol = 0.2 + 0.2 * smooth(result4) })
			end
		else
			local result4 = seg(p, (cfg.EyesOn or cfg.HeartStop) + 0.04, (cfg.EyesOn or cfg.HeartStop) + 0.2)
			local alpha = smooth(result4)
			result = 2.2
			result2 = 1
			result3 = blend(v.strain, v.stare, alpha)
			v3 = -0.15
			v6 = 0.28
			v5 = 0.006
			z = 0.42 + 0.12 * alpha
			v2 = self.cg + 0.36 - 0.06 * alpha
			currentPosition = if self.eyeC and alpha > 0 then self.eyeC else position
		end
		h0 = self:_stuckSpear(v3, v4, p, v5)
		self.spearNow = h0
		local dragP = self.Pg + unit * v6
		self.dragP = dragP
		local stance, v7 = self:_stance(dragP, faceIn, result, result2)
		local position2 = h0.Position
			+ h0.Rotation:VectorToWorldSpace(self.H0.Rotation:VectorToObjectSpace(self.gripOff))
		local difference3 = position2
			- (h0.Rotation * self.H0.Rotation:Inverse()):VectorToWorldSpace(self.outAxis) * 0.62
		self:_solveGrab(
			self:_rootAt(dragP, faceIn, v2) * CFrame.new(0, 0, z),
			result3,
			stance,
			v7,
			position2,
			difference3,
			difference,
			difference2,
			1,
			remaining,
			self:_lookStep(currentPosition, 1, clamped)
		)
		flag2 = true
	elseif p < cfg.KnockEnd then
		flag = true
		self.spearGone = true
		self:_once("breakFree", true, function() self:_breakFree(p) end)
		local result = seg(p, cfg.BreakFree, cfg.KnockEnd)
		local dragP = self.dragP or self.Pg
		local v2 = 1.9 * (1 - (1 - result) ^ 2)
		local sum2 = dragP + self.away * v2
		actor:SetPose(
			self:_rootAt(sum2, faceIn, lerp(0.42, 0.85, smooth(result)))
				* CFrame.new(0, 0, math.sin(math.pi * result) * 0.22),
			blend(v.strain, v.thrown, smooth(result * 2.2))
		)
		self:_look(self.mouth + Vector3.new(0, 1.2, 0), 1, clamped)
		local stance, v3 = self:_stance(dragP, faceIn, 2.2, 1)
		local stance2, v4 = self:_stance(dragP + self.away * 1.9, faceIn, 1.8, 0.8)
		self:_feet(
			self._stepFoot(stance, stance2, result * 1.8, 0.32),
			self._stepFoot(v3, v4, result * 1.8 - 0.6, 0.32),
			faceIn,
			1
		)
		self:_once("stumble1", result > 0.15, function()
			sfx:Play("step")
			sfx:Play("cloth")
		end)
		self:_once("stumble2", result > 0.6, function()
			sfx:Play("step")
			self:_dustAt(sum2, 6, 0.9)
		end)
	elseif self.exited then
		if not actor.hidden then actor:Hide() end
		if spear then spear:SetVisible(false) end
		return
	else
		flag = true
		local ratio = (p - cfg.LeapStart) / cfg.LeapDur
		local sum2 = (self.dragP or self.Pg) + self.away * 1.9
		local position2 = self:_rootAt(sum2, faceIn, 0.85).Position
		local v2 = ratio / 0.12
		local remaining = 1 - smooth(v2)
		local v3
		if ratio <= 1 then
			v3 = 15 * ratio * (1 - 0.25 * ratio)
		else
			v3 = 11.25 + 13 * (ratio - 1) + 9 * (ratio - 1) ^ 2
		end
		local position3 = position2 + self.away * (math.min(ratio, 1.6) * 9) + Vector3.yAxis * (v3 - 0.35 * remaining)
		local v4 = 2 * math.pi * smooth((ratio - 0.08) / 0.9)
		local cframe = CFrame.lookAt(Vector3.zero, faceIn)
		local rotation = cframe.Rotation
		local v5
		if ratio < 0.12 then
			v5 = blend(v.thrown, v.leapCrouch, smooth(ratio / 0.12))
		elseif ratio < 0.3 then
			v5 = blend(v.leapCrouch, v.tuck, smooth((ratio - 0.12) / 0.18))
		elseif ratio < 0.85 then
			v5 = v.tuck
		else
			v5 = blend(v.tuck, v.leap, smooth((ratio - 0.85) / 0.3))
		end
		actor:SetPose(CFrame.new(position3) * CFrame.fromAxisAngle(sideR, v4) * rotation, v5)
		local v6 = ratio / 0.16
		local remaining2 = 1 - smooth(v6)
		if remaining2 > 0 then
			local stance, v7 = self:_stance(sum2, faceIn, 1.8, 0.8)
			self:_feet(stance, v7, faceIn, remaining2)
		end
		self:_once("launch", ratio >= 0.1, function()
			sfx:Play("leap", { vol = 0.75 })
			sfx:Play("fly", { vol = 0.5 })
			sfx:Play("landThud", { speed = 0.8 })
			sfx:Play("flip")
			self:_dustAt(sum2, 16, 1.7)
			self:_ring(sum2, 7, self.crimson, 0.35, true)
			ctx.cam:Shake(0.08, 0.2)
			if self.trail then self.trail.Enabled = true end
		end)
		if ratio > 1 and (self:_offScreen() or p > cfg.LeapStart + 6) then
			self.exited = true
			if self.trail then self.trail.Enabled = false end
		end
	end

	self:_floorGuard()
	actor:Commit()
	if spear then
		if flag2 then
			self.contact = actor:PartCF("RightHand"):Inverse() * h0
			self.pullCF = h0
		end
		if flag then
			local cframe = actor:PartCF("RightHand")
			if not self.contact then
				self.contact = cframe:Inverse() * (self.pullCF or spear:HandleCF())
			end
			if not self.contactT then self.contactT = p end
			local v2 = (p - self.contactT) / 0.4
			local alpha = smooth(v2)
			spear:SetHandle(cframe * self.contact:Lerp(self.grip, alpha))
		else
			spear:SetHandle(h0)
		end
	end
end

function Mythic:_shots(p: number, vector3: Vector3?)
	local ctx = self.ctx
	local cfg, g, fwd, right = ctx.cfg, ctx.G, ctx.fwd, ctx.right
	local actor = ctx.actor
	local v = actor and actor.cf and actor.cf.UpperTorso and not actor.hidden
	local v2 = if v then actor.cf.UpperTorso.Position else Vector3.new(self.Pl.X, self.gy + 3, self.Pl.Z)
	local v3 = if v and actor.cf.RightHand
		then actor.cf.RightHand.Position:Lerp(actor.cf.LeftHand.Position, 0.5)
		else self.H0.Position
	local lerped = self.H0.Position:Lerp(g, 0.35)
	local v4 = vector3 or self.mouth + Vector3.new(0, 2, 0)
	local mouth = self.mouth
	local function around(vector3: Vector3, p: number, p2: number, p3: number)
		return vector3 + CFrame.fromAxisAngle(Vector3.yAxis, p) * -fwd * p2 + Vector3.yAxis * p3
	end
	local function u(a, b)
		local result = seg(p, a, b)
		return smooth(result)
	end
	local list = {
		{
			at = 0,
			blend = 0.5,
			fn = function()
				local t = u(0, cfg.JumpStart + 0.35)
				local lerped2 = lerped:Lerp(lerped + right * 2.5, t * 0.6)
				return around(lerped2, lerp(-0.45, -0.05, t), lerp(7.4, 6.2, t), lerp(2.4, 1.8, t)), lerped2, 62
			end,
		},
		{
			at = cfg.JumpStart + 0.1,
			blend = 0.4,
			fn = function()
				local t = u(cfg.JumpStart, cfg.StepStart)
				local lerped = Vector3.new(self.Pl.X, self.gy + 2.4, self.Pl.Z):Lerp(v2, 0.4)
				return around(lerped, lerp(-0.5, -0.38, t), lerp(13.5, 11, t), lerp(0.9, 1.3, t)), lerped, 62
			end,
		},
		{
			at = cfg.StepStart,
			blend = 0.55,
			fn = function()
				local t = u(cfg.StepStart, cfg.HeartStart)
				local lerped = v3:Lerp(v2, 0.35)
				return around(lerped, lerp(-0.32, -0.2, t), lerp(7.2, 6.5, t), lerp(0.75, 0.6, t)), lerped, 50
			end,
		},
		{
			at = cfg.HeartStart - 0.04,
			blend = 0.35,
			fn = function()
				local t = u(cfg.HeartStart, cfg.Pull2)
				local sum = v2:Lerp(v3, 0.45) + Vector3.new(0, 0.15, 0)
				local unit = (self.faceIn * 0.62 + self.sideR * 0.78).Unit
				return sum + unit * lerp(7, 6, t) - Vector3.new(0, 0.35, 0), sum, 48
			end,
		},
		{
			at = cfg.Pull2,
			blend = 0.45,
			fn = function()
				local t = u(cfg.Pull2, self.yankT)
				local difference = v2:Lerp(v3, 0.5) - Vector3.new(0, 0.3, 0)
				return around(difference, lerp(-0.2, -0.06, t), lerp(8.6, 7.8, t), lerp(0.2, 0.1, t)), difference, 52
			end,
		},
		{
			at = self.yankT - 0.03,
			blend = 0.3,
			fn = function()
				local t = u(self.yankT, self.pull3T)
				local lerpedMouth = mouth:Lerp(v2, 0.32)
				return around(lerpedMouth, lerp(-0.5, -0.26, t), lerp(10, 11.6, t), lerp(6, 7.4, t)), lerpedMouth, 58
			end,
		},
		{
			at = self.pull3T - 0.03,
			blend = 0.5,
			fn = function()
				local t = u(self.pull3T, cfg.BreakFree)
				local lerpedMouth = mouth:Lerp(v2, 0.5)
				local sum = v2:Lerp(mouth, 0.3) + Vector3.yAxis * (1.2 + 0.6 * t)
				local vector3 = Vector3.new(lerpedMouth.X, self.gy, lerpedMouth.Z)
				local lerped = lerp(-0.3, -0.22, t)
				local lerped2 = lerp(12.5, 9.8, t)
				return
					vector3 + CFrame.fromAxisAngle(Vector3.yAxis, lerped) * -fwd * lerped2 + Vector3.new(0, 0.7, 0),
					sum,
					lerp(60, 54, t)
			end,
		},

		{
			at = cfg.HeartStop - 0.02,
			blend = 0.32,
			fn = function()
				local t = u(cfg.HeartStop, cfg.BreakFree)
				local sum = (self.eyeC or mouth) + Vector3.new(0, 0.5, 0)
				return
					v2 - self.faceIn * lerp(1.9, 1.5, t) + self.sideR * 1.15 + Vector3.yAxis * lerp(1.9, 1.7, t),
					sum,
					50
			end,
		},
		{
			at = cfg.BreakFree - 0.02,
			blend = 0.3,
			fn = function()
				local t = u(cfg.BreakFree, cfg.EggHover)
				local result = seg(p, cfg.EggBurst, cfg.EggBurst + 0.35)
				local alpha = smooth(result)
				local alpha2 = if v then 0.3 * (1 - alpha) else 0
				local sum = (mouth + Vector3.new(0, 1.2, 0)):Lerp(v2, alpha2):Lerp(v4, alpha)
					+ Vector3.new(0, 0.6, 0) * t
				local sum2 = Vector3.new(mouth.X, self.gy, mouth.Z) + right * 1 + self.away * 1.4 * (1 - t)
				return around(sum2, lerp(-0.24, -0.1, t), lerp(17, 14, t), lerp(0.9, 2, t)), sum, 76 - 12 * t
			end,
		},
		{
			at = cfg.EggHover,
			blend = 0.8,
			fn = function()
				local t = u(cfg.EggHover, cfg.Hatch)
				return around(v4, lerp(-0.45, 0.35, t), lerp(10.5, 8, t), lerp(0.5, 1.2, t)), v4, 58
			end,
		},
	}
	local foundIndex = 1
	for i, item in ipairs(list) do
		if item.at <= p then foundIndex = i end
	end
	local item = list[foundIndex]
	local v5, v6, v7 = item.fn()
	local ratio = (p - item.at) / item.blend
	local alpha = smooth(ratio)
	if alpha < 1 then
		local v8, v9, v10

		if foundIndex > 1 then
			v8, v9, v10 = list[foundIndex - 1].fn()
		else
			v8 = self.entryPos
			v9 = self.entryLook
			v10 = self.entryFov
		end
		if v8 then
			v5 = v8:Lerp(v5, alpha)
			v6 = v9:Lerp(v6, alpha)
			v7 = lerp(v10, v7, alpha)
		end
	end

	if p < cfg.EggBurst then v7 -= (1 + 2.4 * (self.beatK or 0)) * (self.zoomEnv or 0) end
	return v5, v6, v7
end

function Mythic:Skip()
	if self.skipped then return end
	if self.moon then
		self.moon.Transparency, self.moonHalo.Transparency = 1, 1
		self.moon = nil
	end
	if self.tendrils then
		for _, tendril in ipairs(self.tendrils) do
			tendril.beam.Transparency = NumberSequence.new(1)
		end
		self.tendrils = nil
	end
	if self.eyes then
		for _, eye in ipairs(self.eyes) do
			eye.Transparency = 1
		end
		self.eyeLight.Brightness = 0
		self.eyes = nil
	end
	if self.vignette then self.vignette.Visible = false end
	if self.pulseLight then self.pulseLight.Brightness = 0 end
	if self.trail then self.trail.Enabled = false end
	self:_lightRestore()
	self.drone = nil
	Legendary.Skip(self)
end

function Mythic:Destroy()
	self:_lightRestore()
	if self.vignette then pcall(function() self.vignette:Destroy() end) end
	Legendary.Destroy(self)
end

return Mythic