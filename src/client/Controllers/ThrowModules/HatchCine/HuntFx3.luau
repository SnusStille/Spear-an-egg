local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local HuntFx = require(parent:WaitForChild("HuntFx"))
require(parent.Parent:WaitForChild("CombatFx"))
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local random = Random.new()
local sin, cos = math.sin, math.cos
local clamp, rad = math.clamp, math.rad
local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local color = Color3.fromRGB(255, 205, 104)
local kinds = {
	Meadow = "thorn",
	Forest = "thorn",
	Jungle = "thorn",
	Desert = "bone",
	Savanna = "bone",
	Primeval = "bone",
	JadeRuins = "bone",
	Volcano = "fire",
	Wasteland = "fire",
	Lagoon = "spout",
	Abyss = "spout",
	Frostpeak = "ice",
	Umbral = "ice",
	ShatteredReality = "ice",
	Paradise = "light",
	Celestial = "light",
}

local HuntFx3 = setmetatable({}, { __index = HuntFx })
HuntFx3.__index = HuntFx3

local function across(vector3: Vector3, vector3_2: Vector3): CFrame
	local unit = vector3_2.Unit
	local unit2 = unit:Cross(if math.abs(unit.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
	return CFrame.fromMatrix(vector3, unit2, unit)
end
HuntFx3.across = across
local function att(parent, y)
	local attachment = Instance.new("Attachment")
	attachment.Position = newVector3(0, y, 0)
	attachment.Parent = parent
	return attachment
end

function HuntFx3.new(p)
	local self = setmetatable(HuntFx.new(p), HuntFx3)
	local tier = p.ctx.tier or 2
	self.tier = tier

	local zoneId = p.ctx.data and p.ctx.data.ZoneId
	if tier == 3 then
		self.mode = (zoneId == "Umbral" or zoneId == "ShatteredReality") and "hole" or "sun"
	else
		self.mode = tier == 2 and "storm" or "soft"
	end
	if self.mode ~= "hole" and tier ~= 3 and self.hole then
		self.hole:Destroy()
		self.hole = nil
	end
	self.tint = p.ctx.tint or Color3.fromRGB(255, 206, 110)
	self.auK = if tier == 1 then 0.3 elseif tier == 2 then 0.85 else 1
	self:color(self.tint)
	local t = FxKit.T

	for _, v in ipairs({
		{ self.wake, t.blade, 2.6, 0.42 },
		{ self.wakeCore, t.flow, 0.9, 0.34 },
		{ self.blade, t.blade, 3.2, 0.16 },
	}) do
		local t2 = v[1].t
		t2.Texture, t2.TextureMode, t2.LightEmission, t2.Lifetime = v[2], Enum.TextureMode.Stretch, 1, v[4]
		v[1].a0.Position, v[1].a1.Position = newVector3(0, v[3] / 2, 0), newVector3(0, -v[3] / 2, 0)
	end
	for _, v in ipairs(self.helix) do
		v.t.Texture, v.t.TextureMode, v.t.Lifetime, v.t.Brightness = t.flow, Enum.TextureMode.Stretch, 0.3, 1.3
		v.t.Transparency = FxKit.seq(0, 0.35, 0.5, 0.6, 1, 1)
		v.t.Attachment0.Position, v.t.Attachment1.Position = Vector3.new(0, 0.34, 0), Vector3.new(0, -0.34, 0)
	end
	self.windE.Texture, self.windE.Size, self.windE.Squash = t.fine, FxKit.seq(0, 0.35, 0.5, 0.6, 1, 0.2), NumberSequence.new(6)
	self.headGlow.Texture = t.glow
	self.pull.Texture = t.fine
	self.pull.Squash = NumberSequence.new(4)

	local aura = FxKit.Host(self.folder, newCFrame(0, -500, 0), Vector3.new(2.2, 3.4, 1.8))
	aura.Name = "Aura"
	local vector2 = Vector2.new(16, 16)
	self.au = {
		p = aura,
		lv = 0,
		to = 0,
		t = 0,
		e = {
			{
				FxKit.Emit(aura, "smoke", {
					c = black,
					s = 0.5,
					shape = "Box",
					spread = vector2,
					sp = 0.9,
					name = "Dark",
					set = {
						ZOffset = -1,
						LightInfluence = 0,
						Transparency = FxKit.seq(0, 1, 0.2, 0.55, 0.6, 0.7, 1, 1),
					},
				}),
				13,
			},
			{
				FxKit.Emit(aura, "flame", {
					c = self.col,
					s = 1.15,
					shape = "Box",
					spread = vector2,
					name = "Flame",
					b = 0.8,
				}),
				24,
			},
			{
				FxKit.Emit(aura, "wispUp", {
					c = self.col,
					s = 0.8,
					shape = "Box",
					spread = vector2,
					name = "Wisp",
					b = 0.85,
				}),
				9,
				0.5,
			},
			{
				FxKit.Emit(aura, "mote", {
					c = self.col,
					s = 0.62,
					shape = "Box",
					spread = vector2,
					sp = 3,
					life = 0.5,
					name = "Mote",
				}),
				18,
			},
			{ FxKit.Emit(aura, "bolt", { c = self.col, s = 1.2, shape = "Box", name = "Arc", b = 0.7 }), 5, 1.2 },
		},
	}

	local tip = FxKit.Host(self.folder, newCFrame(0, -500, 0), Vector3.new(0.5, 0.5, 0.5))
	tip.Name = "Tip"
	self.tip = {
		p = tip,
		lv = 0,
		to = 0,
		e = {
			{ FxKit.Emit(tip, "wisp", { c = self.col, s = 0.34, sp = 0.5, life = 0.6, name = "TipWisp" }), 15 },
			{ FxKit.Emit(tip, "mote", { c = self.col, s = 1.2, sp = 1.4, life = 0.35, name = "TipMote" }), 22 },
		},
	}

	local comet = FxKit.Host(self.folder, newCFrame(0, -500, 0))
	comet.Name = "Comet"
	self.comet = { p = comet, t = {} }
	for i, textures in ipairs({ { t.smokey, 9, 0.62, 0.55 }, { t.flow, 5.4, 0.46, 0.8 }, { t.blade, 1.5, 0.26, 1.2 } }) do
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = att(comet, textures[2] / 2), att(comet, -textures[2] / 2)
		local texture, stretch = textures[1], Enum.TextureMode.Stretch
		local lifetime = textures[3]
		local brightness = textures[4]
		trail.Texture = texture
		trail.TextureMode = stretch
		trail.FaceCamera = true
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Lifetime = lifetime
		trail.Brightness = brightness
		trail.MinLength = 0.1
		trail.Enabled = false
		trail.WidthScale, trail.Transparency = FxKit.seq(0, 0.12, 0.06, 0.55, 0.3, 1, 1, 0.3), FxKit.seq(0, 0.5, 0.1, 0.35, 0.5, 0.65, 1, 1)
		trail.TextureMode = if i == 3 then Enum.TextureMode.Stretch else Enum.TextureMode.Wrap
		trail.TextureLength = if i == 1 then 46 else 30
		trail.Parent = comet
		self.comet.t[i] = { t = trail, w = textures[2] }
	end
	self.skyFx = {}
	FxKit.Hold(true)
	return self
end

function HuntFx3:aura(p: number, t: number?, auC: Color3?)
	local au = self.au
	au.to, au.t = p * (if (t or 0) > 0 and self.ctx.perfect and self.show.tl.phase ~= "aim" then math.max(self.auK, 0.8) else self.auK), t or 99
	if auC then self:auraColor(auC) end
end
function HuntFx3:auraColor(auC: Color3)
	if self.auC == auC then return end
	self.auC = auC
	local lerpedAuC = auC:Lerp(white, 0.5)
	for i, v in ipairs(self.au.e) do
		if i > 1 then
			v[1].Color = ColorSequence.new(if i <= 3 then auC:Lerp(white, 0.12) else lerpedAuC, auC)
		end
	end
	for _, v in ipairs(self.tip.e) do
		v[1].Color = ColorSequence.new(lerpedAuC, auC)
	end
end
function HuntFx3:color(auC: Color3)
	HuntFx.color(self, auC)
	if self.au then self:auraColor(auC) end
end
function HuntFx3:speed() end
function HuntFx3:spinRing() end
function HuntFx3:trench() end
function HuntFx3:erupt() end
function HuntFx3:pillar(p, _, p2, h, p3, dur, value: number?)
	task.delay(value or 0, function()
		if self.folder.Parent then
			FxKit.Pillar(self.folder, p, { c = p3, w = p2 * 1.4, h = h, dur = dur })
		end
	end)
end
function HuntFx3:ring(p, p2, r0, r, dur, p3, value: number?, value2: number?)
	local now = os.clock()
	if now - (self.ringAt or 0) < 0.09 then return end
	self.ringAt = now
	task.delay(value2 or 0, function()
		if self.folder.Parent then
			FxKit.Shock(self.folder, across(p, p2), {
				r0 = r0,
				r = r,
				dur = dur,
				c = (p3 or self.col):Lerp(white, 0.35),
				a = (value or 1) * 0.8,
				turn = 0.5,
			})
		end
	end)
end

function HuntFx3:bolt(worldPosition: Vector3, vector3: Vector3, options)
	options = options or {}
	local n = math.max(3, math.min(options.n or 6, 7))
	local distance = (vector3 - worldPosition).Magnitude
	local product = distance * (options.amp or 0.08)
	local v = (options.w or 0.2) * 3.2
	local col = options.col or self.col
	self.boltPool = self.boltPool or {}
	local v2 = table.remove(self.boltPool)
	if not v2 then
		local lightning = FxKit.Host(self.folder, newCFrame(0, 0, 0))
		lightning.Name = "Lightning"
		v2 = { p = lightning, a = {}, b = {} }
		for i = 1, 8 do
			v2.a[i] = Instance.new("Attachment")
			v2.a[i].Parent = lightning
		end
		for i = 1, 7 do
			local beam = Instance.new("Beam")
			local attachment0 = v2.a[i]
			local attachment1 = v2.a[i + 1]
			local glow = FxKit.T.glow
			local stretch = Enum.TextureMode.Stretch
			beam.Attachment0 = attachment0
			beam.Attachment1 = attachment1
			beam.FaceCamera = true
			beam.Segments = 1
			beam.Texture = glow
			beam.TextureMode = stretch
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 6
			beam.ZOffset = 0.4
			beam.Parent = lightning
			v2.b[i] = beam
		end
	end
	local function shape(x: number)
		v2.a[1].WorldPosition = worldPosition
		for i = 1, 7 do
			local enabled = i <= n
			v2.b[i].Enabled = enabled
			if enabled then
				v2.a[i + 1].WorldPosition = if i == n
					then vector3
					else worldPosition:Lerp(vector3, i / n) + random:NextUnitVector() * product * random:NextNumber(0.4, 1)
				v2.b[i].Width0, v2.b[i].Width1 = v * x * (1.1 - (i - 1) * 0.5 / n), v * x * (1.1 - i * 0.5 / n)
				v2.b[i].Color = ColorSequence.new(white, col)
			end
		end
	end
	local lastValue = -1
	local life = options.life or 0.2
	task.delay(options.delay or 0, function()
		if not self.folder.Parent then return end
		FxKit.Run(life, function(x)
			local rounded = math.floor(x * life / 0.05)
			if rounded ~= lastValue then
				lastValue = rounded
				shape((1 - 0.6 * x) * random:NextNumber(0.8, 1.25))
			end
		end, function()
			for _, v in ipairs(v2.b) do
				v.Enabled = false
			end
			table.insert(self.boltPool, v2)
		end)
	end)
end

function HuntFx3:hit(at: Vector3, vector3: Vector3, _: Vector3, color: Color3, p: number, flag: boolean?)
	local across2 = across(at, vector3)
	local lerped = color:Lerp(white, 0.55)
	local list = {
		{ "flash", 1, { s = p * 0.55 } },
		{ "spike", 1, { s = p * 0.85, c1 = "w" } },
		{ "streak", 10, { s = p * 1.1, spread = Vector2.new(34, 34) } },
		{ "spark", 10, { s = p ^ 0.5 * 0.9 } },
	}
	if not flag then
		table.insert(list, { "wisp", 6, { s = p * 0.5, spread = Vector2.new(60, 60), sp = 2.4 } })
		table.insert(list, { "shard", 9, { s = p ^ 0.6 * 1.1, spread = Vector2.new(60, 60) } })
		table.insert(list, { "smoke", 5, { s = p * 0.8, c = self:dust() } })
	end
	FxKit.Burst(self.folder, across2, list, { c = color, l = lerped })
	self:flash(at + vector3 * 1.5, color:Lerp(white, 0.3), p * 6 + 20, p * 1.6 + 3, 0.35)
end
function HuntFx3:dust()
	if not self.dustC or os.clock() - self.dustT > 0.5 then
		local _, v = self:floor(self.ctx.actor.cf.LowerTorso.Position)
		self.dustC, self.dustT = v:Lerp(Color3.fromRGB(150, 140, 165), 0.45), os.clock()
	end
	return self.dustC
end

function HuntFx3:groundHit(vector3: Vector3, radius: number, color2: Color3?, options)
	options = options or {}
	local up = options.up or Vector3.new(0, 1, 0.163).Unit
	local across2 = across(self:floor(vector3), up)

	FxKit.Burst(self.folder, across2 + up * 0.4, {
		{
			"smoke",
			(radius * 5 + 7) * (options.smoke or 1),
			{
				s = radius * 0.72 * (options.smoke or 1),
				spread = Vector2.new(86, 86),
				sp = radius * 0.7 + 1.7,
				life = 0.8,
				c = self:dust(),
				set = { Transparency = FxKit.seq(0, 0.45, 0.5, 0.62, 1, 1) },
			},
		},
		{
			"rock",
			radius * 7 + 7,
			{
				s = radius ^ 0.6 * 0.8,
				spread = Vector2.new(58, 58),
				sp = radius * 0.25 + 0.8,
				c = self:dust():Lerp(black, 0.35),
			},
		},
		{ "spark", if color2 then 12 else 0.01, { s = radius ^ 0.5, spread = Vector2.new(80, 80) } },
	}, { c = color2 or white, size = newVector3(radius * 1.6, 0.4, radius * 1.6) })
	FxKit.Shock(self.folder, across2 + up * 0.25, {
		r0 = radius * 1.2,
		r = radius * 8.5,
		dur = radius * 0.06 + 0.4,
		c = (color2 or self:dust()):Lerp(white, 0.4),
		a = options.ring or 0.75,
		b = 2,
	})
	if options.ripple then
		task.delay(0.24, function()
			if self.folder.Parent then
				FxKit.Shock(self.folder, across2 + up * 0.22, {
					r0 = radius * 3,
					r = radius * 14,
					dur = 0.7,
					c = (color2 or white):Lerp(white, 0.3),
					a = 0.32,
					b = 1.6,
				})
			end
		end)
	end
	if options.crack ~= false then
		FxKit.Crack(self.folder, across2, {
			r = radius * 3.6,
			c = (color2 or color):Lerp(white, 0.15),
			hold = options.hold or 1.6,
			stay = options.stay,
			cool = options.cool,
		})
	end
end

function HuntFx3:eclipse(vector3: Vector3, target: Vector3, r: number, col: Color3, p: number)
	local ecl

	if self.mode == "hole" or self.riftOn then
		ecl = HuntFx.eclipse(self, vector3, target, r, col, p)
		for _, ray in ipairs(ecl.rays) do
			ray:Destroy()
		end
		ecl.rays = {}
	else
		if self.ecl then self.ecl.p:Destroy() end
		local direction = (vector3 - target).Unit
		local v = r * 7
		local sky = FxKit.Host(self.folder, CFrame.lookAt(vector3 + direction * p, target), (newVector3(v, v, 0.2)))
		sky.Name = "Sky"
		local surfaceGui = Instance.new("SurfaceGui")
		local front = Enum.NormalId.Front
		local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
		local vector2 = Vector2.new(1000, 1000)
		surfaceGui.Face = front
		surfaceGui.SizingMode = fixedSize
		surfaceGui.CanvasSize = vector2
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 1.4
		surfaceGui.MaxDistance = 2000
		surfaceGui.Parent = sky
		local function img(image, value: number, imageColor, imageTransparency)
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = image
			imageLabel.ImageColor3 = imageColor
			imageLabel.ImageTransparency = imageTransparency
			imageLabel.AnchorPoint, imageLabel.Position, imageLabel.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(value, value)
			imageLabel.Parent = surfaceGui
			return imageLabel
		end
		ecl = { p = sky, sg = surfaceGui, t = 0, r = r, rays = {}, col = col, col0 = col, soft = true }
		ecl.g1, ecl.g2 = img(FxKit.T.glow, 1, col, 0.8), img(FxKit.T.glow, 0.6, col:Lerp(white, 0.45), 1)
		if self.mode == "sun" then
			ecl.g1.ImageTransparency, ecl.g2.ImageTransparency = 0.45, 0.25
			local imageLabel = img(FxKit.T.glow, 0.34, white, 0)
			imageLabel.ZIndex = 2
		end
		if self.mode == "storm" then
			ecl.sw1, ecl.sw2 = img(FxKit.T.swirl, 0.92, col, 1), img(FxKit.T.swirl, 0.56, col:Lerp(white, 0.45), 1)
		end
		local frame = Instance.new("Frame")
		local vector2_2 = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		local udim_2 = UDim2.fromScale(2 / 7, 2 / 7)
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = vector2_2
		frame.Position = udim
		frame.Size = udim_2
		frame.Parent = surfaceGui
		local uiStroke = Instance.new("UIStroke")
		ecl.disc = frame
		ecl.stroke = uiStroke
		ecl.stroke.Transparency = 1
		ecl.star = img(FxKit.T.glow, 0.01, white, 1)
		self.ecl = ecl
	end
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency, imageLabel.Image, imageLabel.ImageColor3, imageLabel.ImageTransparency = 1, FxKit.T.rays, col:Lerp(white, 0.4), 1
	imageLabel.AnchorPoint, imageLabel.Position, imageLabel.Size, imageLabel.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.95, 0.95), 0
	imageLabel.Parent = ecl.sg
	ecl.ray = imageLabel
	return ecl
end

function HuntFx3:void(back: number?, out: number?)
	if back then
		if self.vd then self.vd.p:Destroy() end
		local void = FxKit.Host(self.folder, newCFrame(0, -500, 0), Vector3.new(1400, 900, 1))
		void.Name, void.Transparency, void.Color, void.Material = "Void", 0, black, Enum.Material.Neon
		local emitter = FxKit.Emit(void, "mote", {
			c = self.col,
			l = white,
			s = back / 34,
			sp = 0.5,
			life = 6,
			dir = Enum.NormalId.Back,
			shape = "Box",
			name = "Stars",
		})
		self.vd = { p = void, back = back, s = emitter }
		self:_voidStep(0)
		void.Size = newVector3(back * 3.4, back * 2, 1)
		emitter:Emit(math.floor(170 * FxKit.Q()))
		emitter.Rate = 26 * FxKit.Q()
		void.Size = Vector3.new(1400, 900, 1)
	elseif self.vd then
		self.vd.out, self.vd.t = out or 0.3, 0
	end
end
function HuntFx3:_voidStep(amount: number)
	local vd = self.vd
	if not vd then return end
	local cframe = Workspace.CurrentCamera.CFrame
	vd.p.CFrame = cframe * newCFrame(0, 0, -vd.back)
	if vd.out then
		vd.t += amount
		vd.s.Rate = 0
		vd.p.Transparency = smooth(vd.t / vd.out)
		if vd.t >= vd.out then
			vd.p:Destroy()
			self.vd = nil
		end
	end
end
function HuntFx3:_skyStep(amount: number)
	self:_voidStep(amount)
	local ecl = self.ecl
	if not ecl then return end
	if ecl.soft then ecl.t += 0 end
	local lit = ecl.lit or 0
	local smoothed = smooth((ecl.t or 1) / 0.5)
	if ecl.ray then
		ecl.ray.Rotation += amount * 7
		ecl.ray.ImageColor3 = (ecl.col or self.col):Lerp(white, 0.35)
		ecl.ray.ImageTransparency = 1
			- (if ecl.soft then 0.12 * smoothed else 0)
			- 0.62 * lit * (1 - 0.35 * (ecl.dark or 0))
	end
	if ecl.sw1 then
		ecl.sw1.Rotation += amount * 62
		ecl.sw2.Rotation += amount * 118
		local imageColor = (ecl.col0 or self.col):Lerp(ecl.col or self.col, lit)
		local sw1 = ecl.sw1
		local sw2 = ecl.sw2
		local imageColor2 = imageColor:Lerp(white, 0.45)
		sw1.ImageColor3 = imageColor
		sw2.ImageColor3 = imageColor2
		ecl.sw1.ImageTransparency, ecl.sw2.ImageTransparency = 1 - smoothed * (0.62 - 0.3 * lit), 1 - smoothed * (0.5 - 0.3 * lit)
	end
end

function HuntFx3:charge()
	self:aura(0.22, 99, self.tint)
	self.tip.to = 0.5
	self:grade(white, 0.06, 0.08, -0.02, 4)
	local floor = self:floor(self.ctx.S0.Position)
	self.feet = FxKit.Host(self.folder, newCFrame(floor + Vector3.new(0, 0.3, 0)), Vector3.new(5, 0.4, 5))
	self.feetE = FxKit.Emit(self.feet, "mote", {
		c = self.tint,
		s = 0.55,
		shape = "Box",
		spread = Vector2.new(8, 8),
		sp = 1.6,
		life = 0.8,
	})
	self.feetE.Rate = 16
end

function HuntFx3:diceIn(p)
	local shaft = self.show.tl.out.shaft
	if not shaft then return end
	local position = shaft.Position + shaft.LookVector * self.show.tl.L * 0.36
	FxKit.Burst(self.folder, newCFrame(position), {
		{ "spike", 1, { s = 0.4 } },
		{ "wisp", 5, { s = 0.3 } },
		{ "spark", 18, { s = 0.8 } },
	}, { c = p.col or color })
	self:flash(position, p.col or color, 13, 1.4, 0.4)
	self.tip.to = 1.2
	self:aura(if self.tier == 1 then 0.5 else 0.7)
end
function HuntFx3:draw()
	self.headLight.Brightness = 1
end

function HuntFx3:tension()
	local floor = self:floor(self.ctx.S0.Position)
	self:aura(if self.tier == 1 then 0.55 else 0.9)
	self.tip.to = 1.2

	local instance = FxKit.Flat(self.folder, {
		cf = across(floor + Vector3.new(0, 0.25, 0), Vector3.yAxis),
		tex = FxKit.T.swirl,
		c = self.col:Lerp(white, 0.3),
		size = 1,
		a = 0,
		b = 1.8,
	})
	FxKit.Run(0.7, function(p, p2)
		if not instance.part.Parent then return false end
		instance:Set({
			size = 13 - 7 * p,
			a = math.sin(math.pi * math.min(1, p * 1.1)) * 0.75,
			spin = instance.spin + p2 * (6 + 14 * p),
		})
	end, function() instance:Destroy() end)
	if self.feetE then self.feetE.Rate = 60 end
	self:grade(white:Lerp(self.col, 0.08), 0.06, 0.13, -0.06, 4)
end
function HuntFx3:drive()
	self.bladeOn = true
	self:aura(if self.tier == 1 then 0.8 else 1.2)
end
function HuntFx3:plant(p)
	self:groundHit(p.at, 0.62, nil, { crack = false, ring = 0.4 })
end
function HuntFx3:crouch() end
function HuntFx3:leap(p)
	if self.feet then
		self.feet:Destroy()
		self.feet = nil
	end
	self:groundHit(p.at, 1.75, self.col, { ripple = true, hold = 2.2 })
	local unit = Vector3.new(0, 1, 0.163).Unit
	self:slabs(self:floor(p.at), unit, if self.high then 13 else 7, 2.2, 6.2, 2.6, 0.9, 1)
	FxKit.Burst(self.folder, newCFrame(p.at + Vector3.new(0, 1.4, 0)), {
		{ "wisp", 9, { s = 0.95, spread = Vector2.new(26, 26), sp = 3.4 } },
		{ "streak", 22, { s = 1.3, spread = Vector2.new(9, 9) } },
		{ "flash", 1, { s = 0.7 } },
	}, { c = self.col })
	self:aura(1.6, 1.7)
	self:wind3(1, 1.9, "body")
	self:flash(p.at + Vector3.new(0, 2, 0), self.col, 34, 5, 0.5)
	self:pop(0.07)
end
function HuntFx3:liftoff(p)
	if self.feet then
		self.feet:Destroy()
		self.feet = nil
	end
	self:groundHit(p.at, 1.3, self.col, { ripple = true, ring = 0.45, hold = 2.4 })
	self:aura(if p.perfect then 1.9 else 1.3, 2, if p.perfect then color else nil)
	self:wind3(1.1, 2.1, "body")
	if p.perfect then self:ascend(p) end
end

function HuntFx3:ascend(p)
	local floor = self:floor(p.at)
	self:color(color)
	self:aura(2, 2.4, color)
	self.tip.to = 1.6
	self:groundHit(floor, 1.5, color, { ripple = true, hold = 2.4 })
	FxKit.Pillar(self.folder, floor, {
		c = color,
		l = Color3.fromRGB(255, 244, 214),
		w = 8,
		h = 70,
		dur = 1.7,
		b = 0.7,
	})
	local sigil = FxKit.Sigil(self.folder, across(floor, Vector3.yAxis), { c = color, r = 9, b = 2.2 })
	FxKit.Run(2.1, function(p)
		if not sigil.flat.part.Parent then return false end

		sigil.Set(seg(p, 0, 0.16), p * 1.6, 1 - smooth(seg(p, 0.72, 1)))
	end, function() sigil.Destroy() end)
	local instance = FxKit.Host(self.folder, newCFrame(floor + Vector3.new(0, 0.6, 0)), Vector3.new(13, 1, 13))
	FxKit.Emit(instance, "rock", {
		c = self:dust(),
		s = 0.75,
		shape = "Box",
		spread = Vector2.new(6, 6),
		sp = 0.5,
		g = -0.22,
		life = 1.6,
	}):Emit(math.floor(18 * FxKit.Q()))
	FxKit.Emit(instance, "spark", {
		c = color,
		s = 0.9,
		shape = "Box",
		spread = Vector2.new(8, 8),
		sp = 1.2,
		life = 1.8,
	}):Emit(math.floor(30 * FxKit.Q()))
	task.delay(4, function() instance:Destroy() end)
	for i = 1, 2 do
		task.delay(i * 0.36, function()
			if not self.folder.Parent then return end
			local angle = i * 2.6
			local vector = floor + newVector3(cos(angle) * 8, 0, sin(angle) * 8)
			self:bolt(vector + Vector3.new(0, 74, 0) + newVector3(i * 6, 0, -8), vector, {
				col = color,
				w = 0.5,
				n = 7,
				amp = 0.05,
				life = 0.26,
			})
			FxKit.Burst(self.folder, across(vector + Vector3.new(0, 0.3, 0), Vector3.yAxis), {
				{ "spike", 1, { s = 0.7 } },
				{ "rock", 7, { c = self:dust() } },
				{ "smoke", 5, { s = 0.7, c = self:dust() } },
			}, { c = color })
			self:flash(vector + Vector3.new(0, 6, 0), color, 40, 6, 0.3)
			self:cueSound("thunder", i)
		end)
	end
	self:grade(Color3.fromRGB(255, 244, 222), 0.1, 0.14, -0.04, 5)
end
function HuntFx3:cueSound(key: string, p)
	if self.show.snd and self.show.snd[key] then pcall(self.show.snd[key], self.show.snd, p) end
end
function HuntFx3:ascendTop()
	local shaft = self.show.tl.out.shaft
	if shaft then
		FxKit.Burst(self.folder, newCFrame(shaft.Position + shaft.LookVector * self.show.tl.L * 0.4), {
			{ "spike", 1, { s = 0.7 } },
			{ "halo", 1, { s = 1.6 } },
			{ "wisp", 7, { s = 0.6 } },
		}, { c = color })
	end
	if self.tier == 2 then
		self:apex({ hold = self.ctx.S0 * Vector3.new(0, 25.2, 0), cam = self.ctx.S0 * Vector3.new(7.6, 21.4, -8.8) })
	end
end
function HuntFx3:apex(p)
	self:eclipse(p.hold, p.cam, 15, self.col, 62)
	self:gust(1.1, Vector3.yAxis)
	self:aura(1.35, 2.2)
	self:grade(white:Lerp(self.col, 0.1), 0.12, 0.15, -0.05, 5)
end
function HuntFx3:bow()
	self.arc = { t = 0.55, every = 0.1, kind = "floor" }
	self.tip.to = 1.8
	self.pull.Enabled = true
	self.pull.Rate = 60
	self.pull.Color = ColorSequence.new(self.col, white)
end

function HuntFx3:lift1()
	local floor = self:floor(self.ctx.S0.Position)
	local rise = FxKit.Host(self.folder, newCFrame(floor + Vector3.new(0, 0.4, 0)), Vector3.new(18, 0.6, 18))
	self.rise = rise
	FxKit.Emit(rise, "rock", {
		c = self:dust(),
		s = 0.6,
		shape = "Box",
		spread = Vector2.new(4, 4),
		sp = 0.16,
		g = -0.05,
		life = 2.6,
		rate = 26,
	})
	FxKit.Emit(rise, "mote", { c = self.tint, s = 1, shape = "Box", spread = Vector2.new(4, 4), sp = 1.4, rate = 22 })
	local sig = FxKit.Sigil(self.folder, across(floor, Vector3.yAxis), {
		c = self.tint:Lerp(white, 0.2),
		r = 8.5,
		b = 1.6,
	})
	self.sig = sig
	FxKit.Run(1.5, function(p)
		if not sig.flat.part.Parent then return false end

		sig.Set(seg(p, 0, 0.5), p * 0.9, 0.7 * (1 - smooth(seg(p, 0.7, 1))))
	end, function() sig.Destroy() end)
end
function HuntFx3:hush()
	if self.rise then
		for _, child in ipairs(self.rise:GetChildren()) do
			child.Enabled = false
			child.TimeScale = 0.08
		end
	end
	self.tip.to = 0
end
function HuntFx3:zenith()
	if self.rise then
		self.rise:Destroy()
		self.rise = nil
	end
end
function HuntFx3:fold()
	self.tip.to = 2
	self.pull.Enabled = true
	self.pull.Rate = 170
	self.pull.Color = ColorSequence.new(self.col, white)
	local actor = self.ctx.actor
	local instance = FxKit.Flat(self.folder, {
		cf = newCFrame(0, -400, 0),
		tex = FxKit.T.swirl,
		c = self.col:Lerp(white, 0.35),
		size = 26,
		a = 0,
		b = 2,
	})
	FxKit.Run(0.42, function(value, p)
		if not instance.part.Parent then return false end
		local position = actor.cf.UpperTorso.Position + Vector3.new(0, 1.4, 0)
		instance:Set({
			cf = across(position, Workspace.CurrentCamera.CFrame.Position - position),
			size = 26 * (1 - smooth(value)) + 1,
			a = math.min(1, value * 5) * 0.8,
			spin = instance.spin + p * (10 + 26 * value),
		})
	end, function() instance:Destroy() end)
	self:grade(Color3.fromRGB(190, 190, 226), -0.35, 0.26, -0.2, 14)
	self:aura(0.1)
end
function HuntFx3:skyOpen()
	local holeAt = self.show.tl:holeAt()
	self.riftOn = true
	self:eclipse(holeAt, Workspace.CurrentCamera.CFrame.Position, 46, self.col, 0)
	self.riftOn = nil
	self.ecl.t = 0
	local instance = FxKit.Flat(self.folder, {
		cf = across(holeAt - Vector3.new(0, 6, 0), -Vector3.yAxis),
		tex = FxKit.T.ring,
		c = self.col:Lerp(white, 0.6),
		size = 20,
		a = 1,
		b = 3,
	})
	FxKit.Run(0.6, function(p)
		if not instance.part.Parent then return false end
		instance:Set({ size = 20 + 260 * FxKit.outc(p), a = 1 - p })
	end, function() instance:Destroy() end)
end

function HuntFx3:release(p)
	self.arc, self.pull.Enabled, self.bladeOn, self.wakeOn = nil, false, false, true
	self.tip.to = 0
	local position = p.shaft.Position
	local v = if self.tier == 1 then 1 elseif self.tier == 2 then 1.35 else 1.7
	local across2 = across(position, p.dir)
	FxKit.Burst(self.folder, across2, {
		{ "spike", 1, { s = v * 0.62 } },
		{ "flash", 1, { s = v * 0.5 } },
		{ "streak", v * 18, { s = v * 1.4, spread = Vector2.new(14, 14), sp = 1.3 } },
		{
			"wisp",
			v * 4,
			{ s = v * 0.45, spread = Vector2.new(50, 50), sp = 2, set = { EmissionDirection = Enum.NormalId.Bottom } },
		},
		{ "spark", v * 12, { s = 1 } },
	}, { c = self.col })
	FxKit.Shock(self.folder, across2, {
		r0 = 1.4,
		r = v * 8,
		dur = 0.34,
		c = self.col:Lerp(white, 0.5),
		b = 3,
		turn = 0.8,
	})
	self:flash(position, self.col:Lerp(white, 0.2), 26, v * 2.6, 0.35)
	self:pop(v * 0.05)
	self:grade(white, 0.1, 0.1, 0, 8)
end
function HuntFx3:laneShot()
	self:gust(0.6, -Vector3.zAxis)
end
function HuntFx3:launch(p)
	if self.feet then
		self.feet:Destroy()
		self.feet = nil
	end
	local dir = p.dir or Vector3.new(0, 0.5, -1).Unit
	FxKit.Burst(self.folder, across(p.at, -dir), {
		{ "smoke", 9, { s = 0.7, spread = Vector2.new(40, 40), c = self:dust() } },
		{ "wisp", 6, { s = 0.7, spread = Vector2.new(24, 24), sp = 2.6 } },
		{ "spike", 1, { s = 0.5 } },
	}, { c = self.col })
	self:aura(1.4, 1.4)
end
function HuntFx3:laneGo()
	self.wakeOn = true
	self:gust(1.4, self.ctx.S0.LookVector)
	self:grade(white, 0.12, 0.1, 0, 5)
end
function HuntFx3:world(data)
	self:color(FxKit.Vivid(data.world.color, 0.5))
	self.wakeOn = not data.comet
	self:gust(1.2, -Vector3.zAxis)
	self:grade(white:Lerp(data.world.color, 0.12), 0.12, 0.12, 0, 5)
	if data.comet then
		self.cometOn = true
		self:aura(if data.wide then 0 else 1.5, 1)
		for _, v in ipairs(self.comet.t) do
			v.t:Clear()
			v.t.Attachment0.Position = newVector3(0, v.w * (data.wide and 0.9 or 0.3), 0)
			v.t.Attachment1.Position = -v.t.Attachment0.Position
			v.t.Color = ColorSequence.new(self.col, FxKit.Vivid(data.world.color, 0.75))
		end
	else
		self:aura(1.15, 1.6)
		self:wind3(0.9, 1.8, "body")
	end
end

function HuntFx3:cross(data)
	if data.quick then
		FxKit.Shock(self.folder, across(data.at, self.show.tl.stage.LookVector), {
			r0 = 4,
			r = 21,
			dur = 0.42,
			c = data.world.color:Lerp(white, 0.35),
			a = 0.7,
			b = 2,
		})
		self:color(FxKit.Vivid(data.world.color, 0.5))
	else
		if data.k == 1 then
			FxKit.Shock(self.folder, across(data.at, Vector3.zAxis), {
				r0 = 6,
				r = 58,
				dur = 0.55,
				c = data.world.color:Lerp(white, 0.2),
				a = 0.6,
				b = 1.6,
			})
		end
		FxKit.Burst(self.folder, newCFrame(data.at), {
			{ "spike", 1, { s = if data.k == 1 then 3 else 1 } },
			{ "streak", 16, { s = 2 } },
		}, { c = data.world.color })
	end
end
function HuntFx3:stretch()
	self.cometOn = false
	for _, v in ipairs(self.comet.t) do
		v.t.Enabled = false
	end
	FxKit.Freeze(self.folder, 0.18)
	self.windT = 0
	self:grade(Color3.fromRGB(206, 210, 240), -0.3, 0.18, -0.08, 9)
end
function HuntFx3:tear()
	FxKit.Freeze(self.folder, 1)
	local shaft = self.show.tl.out.shaft
	FxKit.Burst(self.folder, newCFrame(shaft.Position), { { "spike", 1, { s = 1.6 } }, { "flash", 1, { s = 1 } } }, {
		c = self.col,
	})
	self:pop(0.1)
end
function HuntFx3:grab(p)
	self.wakeOn = false
	self.bladeOn = true
	FxKit.Burst(self.folder, newCFrame(p.at), { { "spike", 1, { s = 0.35 } }, { "spark", 6 } }, { c = self.col })
end
function HuntFx3:whoosh1()
	FxKit.Slash(self.folder, across(self.ctx.actor.cf.UpperTorso.Position, Vector3.yAxis), {
		r = 4.4,
		c = self.col,
		from = 1,
		sweep = 4,
	})
end
function HuntFx3:whoosh2()
	FxKit.Slash(self.folder, across(self.ctx.actor.cf.UpperTorso.Position, Vector3.new(0.3, 1, 0)), {
		r = 5.4,
		c = self.col,
		from = 3,
		sweep = 4.6,
	})
end

function HuntFx3:smash(data)
	local color = data.world.color
	local kind = kinds[data.world.id or ""] or "light"
	local v = 1.15 + 0.25 * data.k
	self:hit(data.at, data.dir, data.dir, color, v)
	FxKit.Shock(self.folder, across(data.at, data.dir), {
		r0 = 1,
		r = 9 * v,
		dur = 0.4,
		c = color:Lerp(white, 0.45),
		b = 2.8,
		turn = 0.7,
	})
	local floor = self:floor(self.ctx.actor.cf.LowerTorso.Position)
	local v2
	if kind == "fire" then
		v2 = {
			{ "flame", 26, { s = 3, spread = Vector2.new(50, 12), sp = 4 } },
			{ "smoke", 8, { s = 1.6, c = Color3.fromRGB(44, 32, 40) } },
		}
	elseif kind == "ice" then
		v2 = {
			{ "shard", 26, { s = 2.4, spread = Vector2.new(50, 16), sp = 1.5 } },
			{ "wisp", 8, { s = 1.5, spread = Vector2.new(40, 20) } },
		}
	elseif kind == "spout" then
		v2 = {
			{ "wispUp", 20, { s = 3, spread = Vector2.new(24, 12), sp = 7 } },
			{ "spark", 24, { s = 2, spread = Vector2.new(40, 20), sp = 1.4 } },
		}
	elseif kind == "thorn" then
		v2 = {
			{ "shard", 16, { s = 1.7, spread = Vector2.new(50, 16), sp = 1.4, c = color:Lerp(black, 0.2) } },
			{ "wispUp", 14, { s = 2.2, spread = Vector2.new(40, 16), sp = 4 } },
		}
	elseif kind == "bone" then
		v2 = {
			{ "rock", 26, { s = 1.7, spread = Vector2.new(50, 16), sp = 1.4, c = color:Lerp(black, 0.25) } },
			{ "smoke", 8, { s = 1, c = color:Lerp(Color3.fromRGB(130, 112, 118), 0.65) } },
		}
	else
		v2 = {
			{ "wispUp", 14, { s = 1.9, spread = Vector2.new(30, 12), sp = 5 } },
			{ "mote", 30, { s = 2.4, spread = Vector2.new(60, 30), sp = 8, life = 0.5 } },
		}
	end
	FxKit.Burst(self.folder, across(floor + Vector3.new(0, 0.4, -3), Vector3.new(0, 1, -0.35)), v2, {
		c = color,
		size = Vector3.new(15, 0.6, 8),
	})
	self:slabs(
		floor + Vector3.new(0, 0, -4),
		Vector3.new(0, 1, 0.163).Unit,
		if self.high then 10 else 5,
		2,
		7,
		3.4,
		0.8,
		1
	)
	self:pop(0.08)
	if data.last then self:ink(data.at, 0.1, color) end
end

function HuntFx3:arrive(data)
	self.cometOn, self.wakeOn = false, true
	for _, v in ipairs(self.comet.t) do
		v.t.Enabled = false
	end
	FxKit.Freeze(self.folder, 1)
	self:color(self.ctx.dest.color:Lerp(white, 0.1))
	self:aura(if data.ground then 0.5 else 1.1, 1.8)
	if not data.ground then
		self:eclipse(data.hold, data.cam, if self.tier == 3 then 16 else 14, self.ctx.dest.color, 74)
	end
	self:grade(white:Lerp(self.ctx.dest.color, 0.06), 0.1, 0.1, 0, 5)
end
function HuntFx3:stab(p)
	self.wakeOn = false
	self:groundHit(p.at, 1.05, self.col, { hold = 3, stay = true })
	FxKit.Burst(self.folder, newCFrame(p.at + Vector3.new(0, 0.6, 0)), {
		{ "spike", 1, { s = 0.7 } },
		{ "streak", 12, { s = 1.2, spread = Vector2.new(50, 50) } },
	}, { c = self.col })
end
function HuntFx3:land(p)
	self:groundHit(p.at, 0.95, nil, { crack = false, ring = 0.5 })
	local floor = self:floor(p.at)
	local floor2 = self:floor(p.to)
	local difference = floor2 - floor
	FxKit.Burst(
		self.folder,
		CFrame.lookAt(floor:Lerp(floor2, 0.5) + Vector3.new(0, 0.4, 0), floor2 + Vector3.new(0, 0.4, 0))
			* CFrame.Angles(math.rad(-90), 0, 0),
		{ { "smoke", 5, { s = 0.5, spread = Vector2.new(26, 26), sp = 1.6, life = 0.7, c = self:dust() } } },
		{ size = newVector3(1.4, math.max(1, difference.Magnitude), 0.4) }
	)
end
function HuntFx3:catch(p)
	self.wakeOn = false
	FxKit.Burst(
		self.folder,
		newCFrame(p.at),
		{ { "spike", 1, { s = 0.5 } }, { "spark", 10 }, { "halo", 1, { s = 1 } } },
		{ c = self.col }
	)
	self.tip.to = 0.6
	self:flash(p.at, self.col, 18, 3, 0.35)
end
function HuntFx3:slow()
	self:grade(white, 0.1, 0.1, 0.01, 4)
	self:aura(0.35)
end
function HuntFx3:sightDim()
	self:grade(Color3.fromRGB(206, 206, 228), -0.2, 0.1, -0.09, 4)
	self:aura(0)
end

function HuntFx3:sight(data)
	local egg = self.show.scope.eggs[data.i]
	local tier = self.show:tierOf(egg)
	local h = data.H
	local color2 = egg.color
	if tier == "Divine" then color2 = color end
	self.sightD = { i = data.i, H = h, c = color2, tier = tier }
	self.skyT = 0
	local cframe = newCFrame(data.at)
	local mythics = {
		Mythic = { Color3.fromRGB(255, 220, 218), 0.04, 0.16, -0.08 },
		Secret = { Color3.fromRGB(216, 226, 236), -0.75, 0.2, -0.08 },
		Divine = { Color3.fromRGB(255, 240, 208), 0.02, 0.12, -0.03 },
		Cosmic = { Color3.fromRGB(204, 192, 255), 0.02, 0.22, -0.1 },
	}
	local mythic = mythics[tier] or mythics.Mythic
	self:grade(mythic[1], mythic[2], mythic[3], mythic[4], 5)
	FxKit.Burst(
		self.folder,
		cframe,
		{ { "glint", 5, { s = 0.9, sp = 10 } }, { "spark", 16, { s = 0.7, sp = 0.45 } } },
		{ c = color2, size = newVector3(h * 0.8, h * 0.9, h * 0.8) }
	)
	if tier == "Divine" then
		FxKit.Burst(self.folder, cframe + Vector3.yAxis * h * 0.5, { { "feather", 9, { s = 0.9, sp = 2 } } }, {
			c = color,
		})
	elseif tier == "Secret" then
		local instance = FxKit.Burst(
			self.folder,
			cframe,
			{ { "glass", 14, { s = 0.5, sp = 0.35, g = 0, life = 2 } } },
			{ c = Color3.fromRGB(214, 244, 255), life = 5 }
		)
		task.delay(0.16, function()
			for _, emitter in ipairs(instance:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then emitter.TimeScale = 0.02 end
			end
		end)
		task.delay(1.3, function()
			for _, emitter in ipairs(instance:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then emitter.TimeScale = 1 end
			end
		end)
	elseif tier == "Cosmic" then
		self.show:dark(0.5, 0.4)
		local instance = FxKit.Host(self.folder, cframe, Vector3.one * h * 2.6)
		local result = FxKit.Emit(instance, "mote", {
			c = color2,
			l = white,
			s = 1,
			shape = "Sphere",
			surface = true,
			inward = true,
			sp = 2,
			life = 0.7,
			rate = 50,
		})
		task.delay(1.2, function()
			result.Enabled = false
			task.delay(2, function() instance:Destroy() end)
		end)
	else
		for i = 0, 1 do
			task.delay(i * 0.34, function()
				if self.folder.Parent then
					FxKit.Burst(self.folder, cframe, {
						{
							"fire",
							7,
							{ s = h * 0.14, shape = "Cylinder", surface = true, spread = Vector2.new(10, 10) },
						},
					}, { c = color2, size = newVector3(h * 0.7, h * 0.8, h * 0.7) })
					self:cueSound("heartbeat", i)
				end
			end)
		end
	end
end
function HuntFx3:sightEnd()
	for _, v in ipairs(self.skyFx) do
		pcall(v.f.Destroy, v.f)
	end
	table.clear(self.skyFx)
	if self.ecl and self.tier < 3 then
		self.ecl.p:Destroy()
		self.ecl = nil
		if self.hole then
			self.hole:Destroy()
			self.hole = nil
		end
	end
	self:void(nil, 0.22)
	self.show:dark(1, 0.25)
	self:grade(white, 0.1, 0.1, 0.01, 7)
	self:aura(0.35)

	local sightD = self.sightD
	if not sightD then return end
	self.sightD = nil
	local currentCamera = Workspace.CurrentCamera
	local flat = FxKit.Flat(self.folder, {
		cf = newCFrame(0, -500, 0),
		tex = FxKit.T.rays,
		c = sightD.c,
		size = sightD.H * 3.4,
		a = 0,
		b = 1.7,
	})
	local flat2 = FxKit.Flat(self.folder, {
		cf = newCFrame(0, -500, 0),
		tex = FxKit.T.ring,
		c = sightD.c:Lerp(white, 0.3),
		size = sightD.H * 2,
		a = 0,
		b = 1.5,
	})
	local instance = FxKit.Host(
		self.folder,
		newCFrame(self.show.scope:Center(sightD.i)),
		(newVector3(sightD.H * 1.3, sightD.H * 0.8, sightD.H * 1.3))
	)
	FxKit.Emit(instance, sightD.tier == "Divine" and "feather" or "mote", {
		c = sightD.c,
		s = if sightD.tier == "Divine" then 0.6 else 0.9,
		shape = "Box",
		rate = if sightD.tier == "Divine" then 5 else 16,
		sp = 0.6,
	})
	local pointLight = Instance.new("PointLight")
	local c = sightD.c
	local range = math.clamp(sightD.H * 4, 14, 40)
	pointLight.Color = c
	pointLight.Range = range
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = instance
	local skyT = self.skyT or 0
	table.insert(self.skyFx, {
		f = flat,
		step = function(p, dt)
			local position = self.show.scope:Center(sightD.i)
			local direction = (position - currentCamera.CFrame.Position).Unit
			local smoothed = smooth((p - skyT) / 0.4)
			flat:Set({
				cf = across(position + direction * sightD.H * 0.9, -direction),
				a = (sin(p * 2.2) * 0.08 + 0.5) * smoothed,
				spin = flat.spin + dt * 0.25,
			})
			flat2:Set({
				cf = across(position + direction * sightD.H * 0.8, -direction),
				a = 0.5 * smoothed,
				size = sightD.H * (sin(p * 2.2) * 0.08 + 2),
				spin = flat2.spin - dt * 0.4,
			})
			instance.CFrame = newCFrame(position)
			pointLight.Brightness = 1.6 * smoothed
		end,
	})
	table.insert(self.skyFx, { f = flat2 })
	table.insert(self.skyFx, { f = { Destroy = function() instance:Destroy() end } })
end

function HuntFx3:fuseHit(data)
	local v = 0.5 + 0.09 * data.n
	FxKit.Burst(self.folder, newCFrame(data.at), {
		{ "spike", 1, { s = 0.5 * v * data.H / 4 } },
		{ "wisp", 4, { s = 0.5 * v } },
		{ "shard", 6, { s = 0.9 } },
		{ "spark", 8 },
	}, { c = data.col })
	if data.last then
		FxKit.Burst(self.folder, newCFrame(data.at), {
			{ "wisp", 9, { s = 0.9, sp = 2 } },
			{ "streak", 18, { s = 1.2 } },
			{ "spike", 1, { s = data.H * 0.17 } },
		}, { c = data.col })
		self:flash(data.at, data.col, 24, 5, 0.35)
	end
end
function HuntFx3:commit()
	for _, v in ipairs(self.skyFx) do
		pcall(v.f.Destroy, v.f)
	end
	table.clear(self.skyFx)
	self.bladeOn = true
	self.tip.to = 1.6
	self.pull.Enabled = true
	self.pull.Rate = if self.tier == 1 then 40 else 100
	self.pull.Color = ColorSequence.new(self.col, white)
	self:aura(if self.tier == 1 then 0.8 else 1.4)
	self:grade(white, 0.1, 0.13, -0.03, 8)
end

function HuntFx3:rushGo(p)
	self.pull.Enabled = false
	self:groundHit(p.at, 0.8, nil, { crack = false, ring = 0.4 })
	FxKit.Burst(self.folder, across(p.at, -p.dir), {
		{ "streak", 14, { s = 1.4, spread = Vector2.new(20, 20) } },
		{ "smoke", 6, { s = 0.6, c = self:dust(), spread = Vector2.new(30, 30) } },
	}, { c = self.col })
	self:aura(1.1, 0.8)
	self:wind3(0.4, 1.4, "spear")
end
function HuntFx3:diveCam(p)
	if self.mode ~= "soft" then
		self:eclipse(p.hold, p.cam, if self.tier == 3 then 17 else 15, self.ctx.dest.color, 78)
	end
end
function HuntFx3:diveGo(p)
	self.pull.Enabled = false
	self:aura(1.8, 0.8)
	self:wind3(0.7, 1.8, "body")
	FxKit.Burst(self.folder, across(p.at, -self.show.tl.hitD), {
		{ "streak", 22, { s = 1.5, spread = Vector2.new(30, 30) } },
		{ "wisp", 7, { s = 0.9, sp = 2.4, spread = Vector2.new(30, 30) } },
		{ "spike", 1, { s = 0.7 } },
	}, { c = self.col })
end
function HuntFx3:impact(data)
	self.pull.Enabled, self.tip.to = false, 0
	local hint = self.show:hint()
	if data.giant then return self:giantHit(data) end
	local v = if self.tier == 1 then 1 else 1.7
	self:hit(data.at, -data.dir, data.dir, hint, v)

	FxKit.Shock(self.folder, across(data.at, data.dir), {
		r0 = 1,
		r = v * 8,
		dur = 0.38,
		c = hint:Lerp(white, 0.5),
		b = 3,
		turn = 0.6,
	})
	local sum = data.egg.center + data.dir * data.egg.R
	FxKit.Burst(self.folder, across(sum, data.dir), {
		{ "streak", v * 18, { s = 1.6, spread = Vector2.new(24, 24) } },
		{ "smoke", v * 8, { s = v * 0.9, spread = Vector2.new(36, 36), sp = 2, c = self:dust() } },
	}, { c = hint })
	self:pop(0.1)
	if self.tier > 1 then self:ink(data.at, 0.11, hint) end
end
function HuntFx3:slam(p)
	self:groundHit(p.at, if self.tier == 1 then 1.05 elseif self.tier == 2 then 1.7 else 2.4, self.show:hint(), {
		ripple = self.tier > 1,
		hold = 6,
		stay = true,
		up = self.show.tl.SS.UpVector,
	})
	if self.tier > 1 then
		self:slabs(p.at, self.show.tl.SS.UpVector, if self.high then 14 else 7, p.egg.R + 1, p.egg.R + 5, 2.6, 1.1, 1)
	end
end

function HuntFx3:comboHit(data)
	local hint = self.show:hint()
	local ratio = data.i / data.n
	local tip = data.tip
	local vector = -data.dir
	FxKit.Burst(self.folder, across(tip, vector), {
		{ "hit", 1, { s = if data.final then 0.85 else 0.4 + 0.2 * ratio } },
		{ "flash", 1, { s = 0.25 + 0.2 * ratio } },
		{ "shard", if data.final then 16 else 5, { s = 1.1, spread = Vector2.new(60, 60), c = self:shell() } },
		{ "wisp", if data.final then 7 else 2, { s = 0.4 + 0.3 * ratio, spread = Vector2.new(50, 50), sp = 1.8 } },
		{ "streak", if data.final then 16 else 6, { s = 1.1, spread = Vector2.new(40, 40) } },
	}, { c = hint })
	local cross = vector:Cross(Vector3.yAxis)
	if cross.Magnitude < 0.05 then cross = Vector3.xAxis end
	FxKit.Cut(
		self.folder,
		CFrame.fromMatrix(tip + vector * 0.6, cross.Unit, cross.Unit:Cross(vector).Unit)
			* CFrame.Angles(0, 0, random:NextNumber(-0.7, 0.7)),
		{
			r = if data.final then 6.5 else 4,
			c = hint,
			rot = random:NextNumber(0, 360),
			life = if data.final then 1.15 else 0.8,
		}
	)

	if data.i == math.ceil(data.n / 2) or data.final then
		local egg = self.show.tl.egg
		self:groundHit(egg.ground, if data.final then 1.7 else 0.9, hint, {
			hold = 6,
			stay = true,
			up = self.show.tl.SS.UpVector,
			smoke = 0.35,
			ring = 0.5,
		})
		if data.final then
			FxKit.Burst(
				self.folder,
				newCFrame(tip),
				{ { "puff", 12, { s = 0.7, sp = 2.4, c = self:dust():Lerp(white, 0.2) } } },
				{}
			)
		end
	end
	self:flash(tip + vector, hint, 13 + 7 * ratio, 1 + 1.4 * ratio, 0.2)
	if data.final then self:pop(0.12) end
end

function HuntFx3:weapon(kind: string, data)
	local tl = self.show.tl
	local ctx = self.ctx
	local class = ctx.class or "standard"
	local egg = tl.egg
	local position = data.tip or data.at
	if kind == "stomp" or kind == "stab" then
		position = data.at
	elseif not position and egg then
		position = egg.center
	end
	if not position then return end
	local isRiteHit = kind == "riteHit" or kind == "impact" or kind == "comboHit" and data.final
	if kind == "comboHit" and not data.final and class ~= "dual" then return end
	local hint = self.show:hint()
	local cframe = Workspace.CurrentCamera.CFrame
	local direction = (cframe.Position - position).Unit
	local cross = direction:Cross(Vector3.yAxis)
	local unit = if cross.Magnitude > 0.05 then cross.Unit else Vector3.xAxis
	local cframe2 = CFrame.fromMatrix(position + direction * 1.2, unit, direction, unit:Cross(direction))
	local r = if isRiteHit then 8.5 else 4.4

	if class == "dual" then
		local v = if ctx.tint2 then ctx.tint2 else hint:Lerp(Color3.fromRGB(255, 150, 80), 0.55)
		if kind == "stomp" or kind == "stab" then r *= 0.8 end
		if kind ~= "comboHit" or data.final then
			FxKit.Cut(self.folder, cframe2, { r = r, c = hint, rot = 38, life = 0.9 })
		end
		task.delay(if isRiteHit then 0.1 else 0.06, function()
			if not self.folder.Parent then return end
			FxKit.Cut(self.folder, cframe2, { r = r * 1.06, c = v, rot = -44, life = 1 })
			FxKit.Burst(self.folder, newCFrame(position), {
				{ "hit", 1, { s = if isRiteHit then 0.55 else 0.3 } },
				{ "streak", if isRiteHit then 14 else 6, { s = 1.1 } },
				{ "spark", if isRiteHit then 12 else 5, { s = 0.8 } },
			}, { c = v })
			if isRiteHit then tl:kick(1.1, 0.25) end
		end)
	elseif class == "heavy" then
		local at = self:floor(if egg and kind ~= "stomp" and kind ~= "stab" then egg.ground else position)
		local upVector = tl.SS and tl.SS.UpVector or Vector3.yAxis
		FxKit.Cut(self.folder, cframe2, { r = r * 1.35, c = hint, rot = 78, life = 1.2 })
		FxKit.Burst(self.folder, across(at + upVector * 0.3, upVector), {
			{ "dust", 1, { s = if isRiteHit then 1.1 else 0.8, c = self:dust() } },
			{
				"smoke",
				if isRiteHit then 6 else 4,
				{ s = 0.5, sp = 1.4, c = self:dust(), spread = Vector2.new(88, 88) },
			},
		}, { c = hint })
		task.delay(0.17, function()
			if not self.folder.Parent then return end
			FxKit.Burst(self.folder, across(at + upVector * 0.3, upVector), {
				{
					"rock",
					if isRiteHit then 16 else 8,
					{ s = 0.7, sp = 1.1, c = self:dust():Lerp(white, 0.12), spread = Vector2.new(46, 46) },
				},
				{ "dust", 1, { s = if isRiteHit then 1.7 else 1.1, c = self:dust() } },
			}, { c = hint, size = Vector3.new(9, 0.4, 9) })
			FxKit.Shock(self.folder, across(at + upVector * 0.35, upVector), {
				r0 = 2,
				r = if isRiteHit then 24 else 13,
				dur = 0.6,
				c = hint:Lerp(white, 0.4),
				a = 0.7,
				b = 2,
			})
			tl:kick(if isRiteHit then 1.9 else 1.1, 0.45, -upVector)
			self.show:cue("aftershock", { at = at, big = isRiteHit })
		end)
	elseif kind == "impact" or kind == "riteHit" then
		FxKit.Cut(self.folder, cframe2, { r = r * 1.1, c = hint, rot = 12, life = 0.8 })
		FxKit.Burst(self.folder, newCFrame(position), { { "glint", 1, { s = 1.6 } } }, { c = hint })
	end
end

function HuntFx3:comboWind(_)
	local hint = self.show:hint()
	local egg = self.show.tl.egg
	self:grade(white:Lerp(hint, 0.12), 0.05, 0.2, -0.1, 9)
	FxKit.Burst(self.folder, newCFrame(egg.center), {
		{ "streak", 34, { s = 0.9, shape = "Sphere", surface = true, inward = true, sp = 0.22, life = 1.8 } },
		{ "wisp", 9, { s = 0.35, shape = "Sphere", surface = true, inward = true, sp = 1.4 } },
	}, { c = hint, size = Vector3.new(15, 15, 15) })
	task.delay(0.5, function()
		if self.folder.Parent then self:grade(white, 0.1, 0.12, 0, 9) end
	end)
end

function HuntFx3:luckFlow(p)
	local shaft = self.show.tl.out.shaft
	if not shaft then return end
	local position = shaft.Position + shaft.LookVector * self.show.tl.L * 0.4
	for i = 1, 5 do
		local instance = FxKit.Host(self.folder, newCFrame(position))
		local result = FxKit.Emit(instance, "spark", { c = color, s = 0.6, sp = 0.1, rate = 80 })
		local v = if i > 2
			then FxKit.Emit(instance, "motifLoop", {
				tex = "clover",
				c = Color3.fromRGB(98, 226, 92),
				l = Color3.fromRGB(196, 255, 170),
				s = 0.7,
				sp = 0.5,
				life = 0.3,
				rate = 12,
			})
			else FxKit.Emit(instance, "wisp", { c = color, s = 0.26, sp = 0.15, life = 0.5, rate = 60 })
		local v2 = random:NextUnitVector() * 3.4
		task.delay((i - 1) * 0.05, function()
			FxKit.Run(0.42, function(x)
				if not instance.Parent then return false end
				local v
				if self.show.scope and self.show.picked then
					v = self.show.scope:Center(self.show.picked)
				else
					v = p.egg.ground
				end
				instance.CFrame = newCFrame(position:Lerp(v, x * x * (3 - 2 * x)) + v2 * sin(math.pi * x))
			end, function()
				result.Enabled = false
				v.Enabled = false
				task.delay(1, function() instance:Destroy() end)
				if i == 5 and not self.show.dead then
					self.show:auraPulse(1)
					self.show:cue("luckIn", {})
				end
			end)
		end)
	end
end
function HuntFx3:shell()
	local egg = self.show.scope and self.show.picked and self.show.scope.eggs[self.show.picked]
	if egg and egg.shell and egg.shell:IsA("BasePart") then return egg.shell.Color end
	return Color3.fromRGB(190, 180, 210)
end
function HuntFx3:past(p)
	self.bladeOn = false
	self:aura(0.3)
	self:groundHit(p.at, 0.6, nil, { crack = false, ring = 0.3 })
end
function HuntFx3:call(data)
	self.tip.to = 2
	if self.ecl then
		self.ecl.p:Destroy()
		self.ecl = nil
	end
	self.arc = { t = 0.8, every = 0.09, kind = "floor" }
	self:grade(Color3.fromRGB(196, 196, 232), -0.2, 0.24, -0.16, 8)
	local lerped = self.ctx.dest.color:Lerp(white, 0.15)

	local instance = FxKit.Flat(self.folder, {
		cf = across(data.top + Vector3.new(0, 8, 0), Vector3.yAxis),
		tex = FxKit.T.sigil,
		c = lerped:Lerp(white, 0.3),
		size = 2,
		a = 0,
		b = 2.6,
	})
	local instance2 = FxKit.Flat(self.folder, {
		cf = across(data.top + Vector3.new(0, 10, 0), Vector3.yAxis),
		tex = FxKit.T.swirl,
		c = lerped,
		size = 2,
		a = 0,
		b = 1.6,
	})
	self.seal = { instance, instance2 }
	FxKit.Run(3, function(p, p2)
		if not instance.part.Parent then return false end
		local v = p * 3
		local outc = FxKit.outc(seg(v, 0, 0.5))
		local remaining = 1 - smooth(seg(v, 1.5, 2.6))
		instance:Set({ size = 78 * outc, a = 0.95 * remaining * seg(v, 0, 0.2), spin = instance.spin + p2 * 0.7 })
		instance2:Set({ size = 116 * outc, a = 0.6 * remaining * seg(v, 0, 0.3), spin = instance2.spin - p2 * 1.9 })
	end, function()
		instance:Destroy()
		instance2:Destroy()
	end)
	local floor = self:floor(data.at)
	local sigil = FxKit.Sigil(self.folder, across(floor, Vector3.yAxis), { c = lerped, r = data.egg.R + 5 })
	FxKit.Run(1.1, function(p)
		if not sigil.flat.part.Parent then return false end

		sigil.Set(seg(p, 0, 0.35), p * 1.2, 1 - smooth(seg(p, 0.85, 1)))
	end, function() sigil.Destroy() end)

	local isDual = self.ctx.class == "dual"
	local unit = self.show.tl.SS:VectorToWorldSpace(Vector3.new(0.67, 0, -0.74)).Unit
	for i = 1, if isDual then 2 else 1 do
		local giant = self.ctx.giant and self.ctx.giant(i == 2)
		if giant then
			self[i == 2 and "G2" or "G"] = giant
			local outlineColor
			if isDual then
				outlineColor = if i == 2 then self.ctx.tint2 or lerped else self.ctx.tint or lerped
			else
				outlineColor = lerped
			end
			local highlight = Instance.new("Highlight")
			local fillColor = outlineColor:Lerp(white, if isDual then 0.35 else 0.55)
			local occluded = Enum.HighlightDepthMode.Occluded
			local model = giant.model
			highlight.FillColor = fillColor
			highlight.OutlineColor = outlineColor
			highlight.FillTransparency = 0.3
			highlight.OutlineTransparency = 0
			highlight.DepthMode = occluded
			highlight.Adornee = model
			highlight.Parent = self.folder
			giant.hl = highlight
			giant.t = 0
			giant.k = 0
			giant.u = if isDual then (Vector3.yAxis + unit * (i == 2 and 0.36 or -0.36)).Unit else Vector3.yAxis
			giant.late = if i == 2 then 0.07 else 0
			giant.from, giant.to = data.tip + giant.u * (giant.L * 0.5 + 21), data.tip + giant.u * (giant.L * 0.5 - 2.4)
		end
	end
end
local function stepGiant(object, key: string, dt: number)
	local entry = object[key]
	if not entry then return end
	entry.t += dt
	local position

	if entry.fall then
		entry.fall += dt
		position = entry.from:Lerp(entry.to, math.clamp((entry.fall - (entry.late or 0)) / 0.18, 0, 1) ^ 2)
	else
		position = entry.from + entry.u * (18 * (1 - FxKit.outc(entry.t / 0.7)))
	end

	local v = if entry.gone then smooth(entry.gone / 0.5) else 1 - smooth(entry.t / 0.5)
	if entry.gone then
		entry.gone += dt
		position += entry.u * 6 * v
	end
	if v ~= entry.f then
		entry.f = v
		for _, part in ipairs(entry.parts) do
			part.LocalTransparencyModifier = v
		end
		local hl, hl2 = entry.hl, entry.hl
		hl.FillTransparency = 0.3 + 0.7 * v
		hl2.OutlineTransparency = v
	end
	entry.set(
		CFrame.lookAt(position, position - entry.u, Vector3.zAxis)
			* CFrame.Angles(0, 0, if entry.fall then 0 else entry.t * 0.9 * (key == "G2" and -1 or 1))
	)
	if entry.gone and entry.gone > 0.55 then
		entry.hl:Destroy()
		entry.destroy()
		object[key] = nil
	end
end
function HuntFx3:fall(p)
	for _, key in ipairs({ "G", "G2" }) do
		if self[key] then self[key].fall = 0 end
	end
	local lerped = self.ctx.dest.color:Lerp(white, 0.2)
	local column = FxKit.Column(self.folder, p.to, p.top + Vector3.new(0, 30, 0), { c = lerped })
	FxKit.Run(0.5, function(x)
		if not column.part.Parent then return false end
		column.Set(11 * (1 - 0.7 * x) * math.min(1, x * 8), 1 - x ^ 2)
	end, function() column.Destroy() end)
end
function HuntFx3:giantHit(data)
	local hint = self.show:hint()
	local floor = self:floor(data.egg.ground)
	local upVector = self.show.tl.SS.UpVector
	self:ink(data.at, 0.13, hint)
	FxKit.Burst(self.folder, across(data.at, Vector3.yAxis), {
		{ "flash", 1, { s = 2.4 } },
		{ "spike", 1, { s = 3 } },
		{ "streak", 40, { s = 3, spread = Vector2.new(70, 70), sp = 1.5 } },
		{ "wisp", 14, { s = 1.05, sp = 5, spread = Vector2.new(70, 70) } },
		{ "spark", 36, { s = 2, sp = 2 } },
	}, { c = hint })
	self:groundHit(data.egg.ground, 4.2, hint, { ripple = true, hold = 7, stay = true, up = upVector, smoke = 0.5 })

	local ss = self.show.tl.SS
	local endZ = self.show.tl.endZ or -9
	self.noSlab = {
		ss * Vector3.new(25, 1, 18),
		ss * Vector3.yAxis,
		ss * Vector3.new(21, 1, 15),
		ss * Vector3.yAxis,
		ss * newVector3(-6.4, 1, endZ - 7.6),
		ss * newVector3(-0.8, 1, endZ * 0.5),
		ss * newVector3(-6.4, 1, endZ - 7.6),
		ss * newVector3(0, 1, endZ),
	}

	FxKit.Shock(self.folder, across(floor + upVector * 0.5, upVector), {
		r0 = 4,
		r = 64,
		dur = 0.9,
		c = white,
		a = 0.6,
		b = 2.4,
	})
	self:slabs(floor, upVector, if self.high then 22 else 9, data.egg.R + 3, data.egg.R + 15, 5, 1.4, 1.7)
	self:slabs(floor, upVector, if self.high then 16 else 7, data.egg.R + 12, data.egg.R + 26, 3, 1.2, 1.3, 0.12)
	self.noSlab = nil
	FxKit.Pillar(self.folder, floor, { c = hint, w = 16, h = 120, dur = 0.9 })
	self:pop(0.16)
end
function HuntFx3:rip(p)
	FxKit.Burst(self.folder, across(p.at, -p.dir), { { "spark", 10 }, { "wisp", 4, { s = 0.6 } } }, {
		c = self.show:hint(),
	})
end
function HuntFx3:twirl()
	self.bladeOn = true
end
function HuntFx3:stomp(p)
	self.bladeOn = false
	self:groundHit(p.at, if p.n > 1 then 2.4 else 1.6, self.show:hint(), { ripple = true, hold = 5, stay = true })

	local egg = self.show.tl.egg
	local ss = self.show.tl.SS
	local clamped = math.max(egg.H * 1.62, 8.5)
	self.noSlab = { ss * newVector3(clamped * 0.55, egg.H * 0.2, -clamped * 0.82), ss * newVector3(0, egg.H * 0.2, 0) }

	self:slabs(self:floor(p.at), self.show.tl.SS.UpVector, if self.high then 14 else 7, 2, 8, 2.4, 0.7, 1)
	self.noSlab = nil
	self:flash(p.at + Vector3.new(0, 2, 0), self.show:hint(), 34, 6, 0.4)
	self:pop(if p.n > 1 then 0.14 else 0.09)
end

function HuntFx3:_eggHalo(color: Color3, p: number, value: number?)
	local _e = self.show.E
	local egg = self.show.tl.egg
	if self.eggHalo and self.ecl then return end
	self.eggHalo = true
	self:halo(
		function() return if self.show.E then self.show.E:EggCF().Position else egg.center end,
		math.max(egg.H * 1.05, 4.5) * p,
		color,
		value or 52
	)
end
function HuntFx3:groundShot()
	self.eggHalo = nil
	self:_eggHalo(self.ctx.dest.color, if self.mode == "hole" then 0.85 else 1.15)
	self:leaks()
end
function HuntFx3:backShot()
	self.eggHalo = nil
	self:_eggHalo(self.show:hint(), if self.mode == "hole" then 0.85 else 1.15)
end
function HuntFx3:contactShot() end

function HuntFx3:leaks()
	if self.leak or not self.show.E then return end
	local e = self.show.E
	local color = self.show:hint()
	local host = FxKit.Host(
		self.folder,
		newCFrame(e:EggCF().Position),
		Vector3.one * math.max(2, self.show.tl.egg.R * 1.7)
	)
	self.leak = {
		p = host,
		e = {
			{
				FxKit.Emit(host, "wispUp", {
					c = color,
					s = 0.8,
					shape = "Sphere",
					surface = true,
					outward = true,
					sp = 1.2,
				}),
				26,
			},
			{
				FxKit.Emit(host, "mote", {
					c = color,
					s = 1.2,
					shape = "Sphere",
					surface = true,
					outward = true,
					sp = 2,
					life = 0.6,
				}),
				40,
			},
		},
	}
	local mutationColor = self.show:mutationColor()
	if mutationColor then
		table.insert(self.leak.e, {
			FxKit.Emit(host, "flame", {
				c = mutationColor,
				s = 1.1,
				shape = "Sphere",
				surface = true,
				outward = true,
				rate = 0,
			}),
			26,
		})
	end
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 18
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = host
	self.leak.l = pointLight
end
function HuntFx3:crackStart(_)
	self:leaks()
	self.eggArc = { n = 0.1, every = 0.16 }
	self:grade(white:Lerp(self.show:hint(), 0.1), 0.1, 0.14, -0.07, 4)
end
function HuntFx3:breath()
	self.breathT, self.eggArc = 0, nil
	if self.leak then
		for _, v in ipairs(self.leak.e) do
			v[1].Rate = 0
			v[1].TimeScale = 0.15
		end
	end
	self:grade(white, -0.25, 0.2, -0.13, 12)
	self:aura(0)
end
function HuntFx3:refuse()
	self.eggArc = nil
	FxKit.Burst(self.folder, newCFrame(self.show.tl.egg.center), {
		{ "smoke", 10, { s = 0.9, c = self:dust() } },
		{ "halo", 1, { s = 2 } },
	}, { c = self.show:hint() })
	self:grade(white:Lerp(self.show:hint(), 0.18), 0.05, 0.18, -0.08, 6)
end
function HuntFx3:burst(p)
	self.breathT = nil
	FxKit.Freeze(self.folder, 1)
	local egg = self.show.tl.egg
	local col = self.show:hint()
	local position = if self.show.E then self.show.E:EggCF().Position else egg.center
	if self.leak then
		self.leak.p:Destroy()
		self.leak = nil
	end
	if not self.ecl or not self.ecl.track then
		self.eggHalo = nil
		self:_eggHalo(col, 1)
	end
	local ecl = self.ecl
	local litK = if p.big then 6 else 10
	ecl.col = col
	ecl.litTo = 1
	ecl.litK = litK
	if self.G and not self.G.gone then self.G.gone = 0 end
	local product = (p.big and 1.7 or 1.15) * math.clamp(egg.H / 5, 0.8, 1.6)
	FxKit.Burst(self.folder, newCFrame(position), {
		{ "flash", 1, { s = product * 1.1 } },
		{ "spike", 1, { s = product * 1.4 } },
		{ "shard", 26, { s = product * 1.7, c = self:shell(), sp = 1.2 } },
		{ "wisp", product * 9, { s = product * 0.42, sp = 3.4 } },
		{ "streak", 26, { s = product * 2, sp = 1.3 } },
		{ "spark", 26, { s = 1.5, sp = 1.4 } },
	}, { c = col })
	self:groundHit(egg.ground, product * 1.5, col, {
		ripple = p.big,
		hold = 8,
		stay = true,
		up = self.show.tl.SS.UpVector,
	})
	self:flash(position, col, 34, product + 2.4, 0.5)
	self:pop(if p.big then 0.16 else 0.11)
	self:grade(white:Lerp(col, 0.07), 0.12, 0.1, 0.01, 4)
end

function HuntFx3:crater(vector3: Vector3, p: number)
	local upVector = self.show.tl.SS.UpVector
	FxKit.Crack(self.folder, across(self:floor(vector3), upVector), {
		r = p * 0.62 + 5,
		c = (self.ecl and self.ecl.col or self.col):Lerp(white, 0.1),
		hold = 60,
		stay = true,
		b = 2.6,
	})
	local v = p * 0.62 + 2.5
	local count = if self.high then 16 else 9
	for i = 1, count do
		local angle = (i + random:NextNumber(-0.3, 0.3)) / count * math.pi * 2
		local target = newVector3(cos(angle), 0, (sin(angle)))
		target = (target - upVector * target:Dot(upVector)).Unit
		local product = v * random:NextNumber(0.86, 1.25)
		local position = self.ctx.actor.cf.LowerTorso.Position
		if (vector3 + target * product - newVector3(position.X, vector3.Y, position.Z)).Magnitude < 5 then
			continue
		end
		local dot = target:Dot(self.show.tl.SS.LookVector)
		if not (dot > 0.45 and p > 12) then
			local product2 = (p / 14) ^ 0.5 * 1.35 * (1 - math.max(0, dot) * 0.5)
			local product3 = newVector3(
				random:NextNumber(1.6, 3),
				random:NextNumber(0.9, 1.6),
				random:NextNumber(1.4, 2.6)
			)
				* product2
			local _, v2, materialVariant = self:floor(vector3 + target * product)
			local host = FxKit.Host(self.folder, newCFrame(0, -400, 0), product3)
			local color = v2:Lerp(if i % 2 == 0 then black else white, 0.08)
			local plastic = Enum.Material.Plastic
			host.Transparency = 0
			host.Color = color
			host.Material = plastic
			host.MaterialVariant = materialVariant
			host.CastShadow = true
			local cframe = CFrame.lookAt(Vector3.zero, target, upVector)
				* CFrame.Angles(
					rad((random:NextNumber(20, 46))),
					random:NextNumber(-0.3, 0.3),
					random:NextNumber(-0.2, 0.2)
				)
			FxKit.Run(
				0.42,
				function(x)
					host.CFrame = cframe
						+ vector3
						+ target * product
						+ upVector * (product3.Y * (-0.8 + (1 + 2.7 * (x - 1) ^ 3 + 1.7 * (x - 1) ^ 2)))
				end
			)
		end
	end
end
function HuntFx3:skip()
	FxKit.Freeze(self.folder, 1)
	for _, v in ipairs(self.skyFx) do
		pcall(v.f.Destroy, v.f)
	end
	table.clear(self.skyFx)
	self:void(nil, 0.05)
	local pull = self.pull
	self.arc = nil
	self.cometOn = false
	self.wakeOn = false
	self.bladeOn = false
	pull.Enabled = false
	if self.rise then
		self.rise:Destroy()
		self.rise = nil
	end
	if self.feet then
		self.feet:Destroy()
		self.feet = nil
	end
	self:grade(white, 0.08, 0.06, 0, 12)
	self:aura(0)
	self.show:dark(1, 0)
	if self.G then self.G.gone = self.G.gone or 0.5 end
end

function HuntFx3:step(dt: number)
	self.lineA = 0
	HuntFx.step(self, dt)
	self:_skyStep(dt)
	local actor = self.ctx.actor
	local tl = self.show.tl
	local result = FxKit.Q()

	local au = self.au
	au.t -= dt
	if au.t <= 0 then au.to = 0 end
	au.lv += (au.to - au.lv) * (1 - math.exp(-dt / 0.12))
	local last = actor.cf.UpperTorso.Position - Vector3.new(0, 0.4, 0)
	local v = (last - (au.last or last)) / math.max(dt, 0.001)
	au.last = last
	if v.Magnitude > 900 then v = newVector3() end
	au.v = (au.v or newVector3()):Lerp(v, 1 - math.exp(-dt / 0.06))
	local magnitude = au.v.Magnitude
	local lerped
	if magnitude > 8 then
		lerped = (-au.v.Unit):Lerp(Vector3.yAxis, math.clamp(1 - magnitude / 26, 0, 1))
	else
		lerped = Vector3.yAxis
	end
	au.p.CFrame = across(last, lerped)
	for _, v2 in ipairs(au.e) do
		v2[1].Rate = if au.lv > (v2[3] or 0.02) then v2[2] * au.lv * result else 0
	end
	local tip = self.tip
	tip.lv += (tip.to - tip.lv) * (1 - math.exp(-dt / 0.1))
	local shaft = tl.out.shaft
	if shaft then tip.p.CFrame = newCFrame(shaft.Position + shaft.LookVector * tl.L * 0.42) end
	for _, v2 in ipairs(tip.e) do
		v2[1].Rate = if shaft and tip.lv > 0.03 then v2[2] * tip.lv * result else 0
	end
	self.headLight.Brightness = math.max(self.headLight.Brightness * math.exp(dt * -4), if shaft then tip.lv * 2 else 0)

	if self.cometOn and tl.stage then
		self.comet.p.CFrame = tl.stage * newCFrame(0.8, 3.2, 0.5)
		for _, v2 in ipairs(self.comet.t) do
			v2.t.Enabled = true
		end
	end

	if #self.skyFx > 0 then
		self.skyT = (self.skyT or 0) + dt
		for _, v2 in ipairs(self.skyFx) do
			if v2.step then v2.step(self.skyT, dt) end
		end
	end

	local leak = self.leak
	if leak and not self.breathT then
		local crackU = tl.crackU or 0
		if self.show.E then leak.p.CFrame = newCFrame(self.show.E:EggCF().Position) end
		for _, v2 in ipairs(leak.e) do
			v2[1].Rate = v2[2] * crackU * result
		end
		leak.l.Brightness = 3.2 * crackU
	elseif not leak and self.show.E and (tl.crackU or 0) > 0.2 and not self.show.burstT then
		self:leaks()
	end

	if self.G2 and self.G and self.G.gone and not self.G2.gone then self.G2.gone = self.G.gone end
	if self.G2 and not self.G and not self.G2.gone then self.G2.gone = 0 end
	stepGiant(self, "G", dt)
	stepGiant(self, "G2", dt)
end
function HuntFx3:destroy()
	FxKit.Scale = 1
	if not self.unheld then
		self.unheld = true
		FxKit.Hold(false)
	end
	if self.G then
		pcall(self.G.destroy)
		self.G = nil
	end
	if self.G2 then
		pcall(self.G2.destroy)
		self.G2 = nil
	end
	HuntFx.destroy(self)
end
require(parent:WaitForChild("HuntFlight")).Fx(HuntFx3, FxKit)

local PadKit = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PadKit"))
for k, v in pairs({
	release = "hit",
	comboHit = "hit",
	land = "big",
	impact = "boom",
	slam = "boom",
	burst = "big",
	giantHit = "boom",
}) do
	local fn = HuntFx3[k]
	if type(fn) == "function" then
		HuntFx3[k] = function(...)
			PadKit.Rumble(v)
			return fn(...)
		end
	end
end

task.defer(FxKit.Preload)
return HuntFx3