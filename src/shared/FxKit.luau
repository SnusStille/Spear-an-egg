local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FxKit = {}
local function id(p: number): string
	return "rbxassetid://" .. p
end
FxKit.T = {
	wisp = id(106058573472552), spike = id(95648406997245), smoke = id(117529519768521), bolt = id(80476890490020), shard = id(89565054177267),
	flame = id(88512861600661),
	feather = id(78321118464738), slash = id(91229682209824), swirl = id(129488376476051), ring = id(73071001041722), rays = id(94149635663565),
	crack = id(104085686722511),
	crackglow = id(73242941236610), sigil = id(115797159592262), clock = id(113562090797265), flow = id(130528018740946), blade = id(129376528904699),
	smokey = id(113461036540680),
	glow = id(107464074882042), fine = id(128964028443463),

	hit = id(72803175611147), cut = id(88404638783244), dustring = id(122884177738352), puff = id(94772926349264), fire = id(136472095389369),
	aurafl = id(86358469496808),
	glass = id(114776884903829), fract = id(81034004607638), eye = id(126181336848992), galaxy = id(106389460275109), clover = id(100366733187406),
	glint = id(80427588181863), eyeglow = id(140687374100945), mandala = id(116749499261078),
}
FxKit.M = {
	petal = id(133047552486630), leaf = id(84488145649080), rosebloom = id(133344475055957), dahlia = id(121816165312667), coin = id(95868741985129),
	clockbits = id(135792599450422),
	chain = id(83839449639689), crowns = id(81238533979853), crystal = id(81435360080006), runes = id(92812134545172), paw = id(132010818809337),
	compass = id(106375425674030),
	constell = id(135455386199200), planets = id(101663535911313), codes = id(126442317651676), pixels = id(84010495409703), butterfly = id(116697997636867),
	splash = id(100143478431379),
	weapons = id(137569864312091), burst = id(104915009284974), deeds = id(113771422764554), medals = id(118678415423577), vein = id(111093371509269),
	tear = id(129162470225735),
	wing = id(71167238862079),
}
setmetatable(FxKit.T, { __index = FxKit.M })
local t = FxKit.T
local newVector3 = Vector3.new
local newCFrame = CFrame.new
local newNumberRange = NumberRange.new
local newNumberSequence = NumberSequence.new
local newNumberSequenceKeypoint = NumberSequenceKeypoint.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local Grid4x4 = Enum.ParticleFlipbookLayout.Grid4x4
local OneShot, Loop, Random = Enum.ParticleFlipbookMode.OneShot, Enum.ParticleFlipbookMode.Loop, Enum.ParticleFlipbookMode.Random
FxKit.Scale = 1

local success, result = pcall(function()
	return require(ReplicatedStorage.Shared:WaitForChild("GraphicsTier"))
end)
function FxKit.Q()
	if FxKit.Force then return FxKit.Force end
	if success and type(result) == "table" and result.Get then
		local success2, result2 = pcall(result.Get)
		if success2 and type(result2) == "table" and type(result2.particles) == "number" then
			return math.clamp(result2.particles, 0.25, 1)
		end
	end
	return 1
end
local function seq(...): NumberSequence
	local args = { ... }
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, newNumberSequenceKeypoint(args[i], args[i + 1]))
	end
	return newNumberSequence(numberSequenceKeypoints)
end
FxKit.seq = seq
local tr = seq(0, 0, 0.7, 0.15, 1, 1)

local dict = {
	wisp = {
		tex = t.smoke,
		fb = OneShot,
		life = { 0.4, 0.8 },
		sp = { 2, 9 },
		sz = { 0, 1.4, 0.3, 3.4, 1, 4.6 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0.45,
		LightInfluence = 0,
		Brightness = 1.6,
		rot = true,
		RotSpeed = newNumberRange(-50, 50),
		Drag = 3,
		tr = seq(0, 0.2, 0.5, 0.35, 1, 1),
	},
	wispUp = {
		tex = t.smoke,
		fb = OneShot,
		life = { 0.55, 1.05 },
		sp = { 2, 5 },
		sz = { 0, 0.7, 0.35, 2.3, 1, 3.2 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0.45,
		LightInfluence = 0,
		Brightness = 1.6,
		rot = true,
		RotSpeed = newNumberRange(-45, 45),
		Acceleration = Vector3.new(0, 7, 0),
		Drag = 1.5,
		tr = seq(0, 0.3, 0.5, 0.4, 1, 1),
	},
	flame = {
		tex = t.flame,
		fb = Loop,
		fps = 20,
		life = { 0.45, 0.8 },
		sp = { 3, 6 },
		sz = { 0, 1.2, 0.25, 2, 1, 0.5 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0.7,
		Brightness = 1.7,
		tr = seq(0, 0.8, 0.18, 0.3, 0.6, 0.45, 1, 1),
		Acceleration = Vector3.new(0, 9, 0),
		Drag = 2,
		sq = 0.3,
	},
	spike = {
		tex = t.spike,
		fb = Random,
		life = { 0.09, 0.16 },
		sp = { 0, 0 },
		sz = { 0, 2.6, 0.35, 6.4, 1, 7.2 },
		c1 = "w",
		c2 = "l",
		LightEmission = 1,
		Brightness = 3,
		rot = true,
		tr = seq(0, 0, 0.5, 0.1, 1, 1),
		ZOffset = 1,
	},
	smoke = {
		tex = t.smoke,
		fb = OneShot,
		life = { 0.8, 1.5 },
		sp = { 3, 11 },
		sz = { 0, 2, 0.4, 5, 1, 7 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0,
		LightInfluence = 0.75,
		Brightness = 1,
		rot = true,
		RotSpeed = newNumberRange(-25, 25),
		Drag = 3.5,
		tr = seq(0, 0.25, 0.6, 0.35, 1, 1),
		Acceleration = Vector3.new(0, 2, 0),
	},
	mist = {
		tex = t.smoke,
		fb = OneShot,
		life = { 0.6, 1.2 },
		sp = { 2, 7 },
		sz = { 0, 1.6, 0.4, 4.4, 1, 6 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0.85,
		LightInfluence = 0,
		Brightness = 1.6,
		rot = true,
		RotSpeed = newNumberRange(-30, 30),
		Drag = 3,
		tr = seq(0, 0.35, 0.5, 0.45, 1, 1),
		Acceleration = Vector3.new(0, 3, 0),
	},
	bolt = {
		tex = t.bolt,
		fb = Random,
		life = { 0.06, 0.14 },
		sp = { 0, 0 },
		sz = { 0, 3, 1, 3.4 },
		c1 = "w",
		c2 = "c",
		LightEmission = 1,
		Brightness = 6,
		rot = true,
		tr = seq(0, 0, 0.6, 0, 1, 1),
		ZOffset = 0.5,
	},
	shard = {
		tex = t.shard,
		fb = Random,
		life = { 0.5, 1 },
		sp = { 12, 34 },
		sz = { 0, 0.7, 0.7, 0.6, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.1,
		Brightness = 1.6,
		rot = true,
		RotSpeed = newNumberRange(-420, 420),
		Acceleration = Vector3.new(0, -62, 0),
		Drag = 0.6,
	},
	rock = {
		tex = t.shard,
		fb = Random,
		life = { 0.55, 1.1 },
		sp = { 12, 30 },
		sz = { 0, 0.8, 0.75, 0.75, 1, 0 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0,
		LightInfluence = 1,
		Brightness = 1,
		rot = true,
		RotSpeed = newNumberRange(-420, 420),
		Acceleration = Vector3.new(0, -75, 0),
		Drag = 0.4,
	},
	feather = {
		tex = t.feather,
		fb = Loop,
		fps = 14,
		life = { 2.2, 4 },
		sp = { 0.5, 2.5 },
		sz = { 0, 0, 0.12, 0.9, 0.85, 0.9, 1, 0 },
		c1 = "w",
		c2 = "l",
		LightEmission = 0.4,
		Brightness = 1.7,
		rot = true,
		RotSpeed = newNumberRange(-40, 40),
		Acceleration = Vector3.new(0, -1.6, 0),
		Drag = 1,
	},
	spark = {
		tex = t.glow,
		life = { 0.35, 0.8 },
		sp = { 8, 26 },
		sz = { 0, 0.42, 0.6, 0.24, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 1,
		Brightness = 3.2,
		Drag = 3,
		tr = tr,
	},
	mote = {
		tex = t.glow,
		life = { 1.4, 2.8 },
		sp = { 0.6, 2.4 },
		sz = { 0, 0, 0.2, 0.24, 0.8, 0.17, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 1,
		Brightness = 2.6,
		Drag = 0.4,
	},
	streak = {
		tex = t.fine,
		life = { 0.16, 0.34 },
		sp = { 40, 90 },
		sz = { 0, 0.5, 1, 0.1 },
		sq = 5,
		c1 = "w",
		c2 = "c",
		LightEmission = 1,
		Brightness = 4,
		Drag = 4,
		tr = tr,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
	},
	flash = {
		tex = t.glow,
		life = { 0.1, 0.16 },
		sp = { 0, 0 },
		sz = { 0, 3.4, 0.3, 6, 1, 7 },
		c1 = "l",
		c2 = "c",
		LightEmission = 1,
		Brightness = 1.5,
		tr = seq(0, 0.3, 0.4, 0.6, 1, 1),
	},
	halo = {
		tex = t.glow,
		life = { 0.5, 0.7 },
		sp = { 0, 0 },
		sz = { 0, 5, 1, 6 },
		c1 = "c",
		c2 = "c",
		LightEmission = 1,
		Brightness = 1.3,
		tr = seq(0, 1, 0.3, 0.72, 0.7, 0.75, 1, 1),
		ZOffset = -1.5,
	},
	swirl = {
		tex = t.swirl,
		life = { 0.5, 0.8 },
		sp = { 0.02, 0.02 },
		sz = { 0, 3, 1, 9 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.8,
		Brightness = 1.8,
		rot = true,
		RotSpeed = newNumberRange(280, 420),
		tr = seq(0, 1, 0.2, 0.2, 0.6, 0.45, 1, 1),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	},

	hit = {
		tex = t.hit,
		fb = OneShot,
		life = { 0.3, 0.36 },
		sp = { 0, 0 },
		sz = { 0, 6, 0.2, 9, 1, 10.5 },
		c1 = "w",
		c2 = "l",
		LightEmission = 0.25,
		Brightness = 2.6,
		rot = true,
		tr = seq(0, 0, 0.8, 0, 1, 0.4),
		ZOffset = 1.2,
	},
	cut = {
		tex = t.cut,
		fb = OneShot,
		life = { 0.26, 0.3 },
		sp = { 0.02, 0.02 },
		sz = { 0, 8, 1, 9 },
		c1 = "w",
		c2 = "c",
		LightEmission = 0.8,
		Brightness = 3,
		rot = true,
		tr = seq(0, 0, 0.85, 0, 1, 1),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	},
	dust = {
		spread = Vector2.zero,
		tex = t.dustring,
		fb = OneShot,
		life = { 0.42, 0.5 },
		sp = { 0.02, 0.02 },
		sz = { 0, 6, 1, 12 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0,
		LightInfluence = 0.7,
		Brightness = 1.2,
		rot = true,
		tr = seq(0, 0.2, 0.35, 0.5, 1, 1),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	},
	puff = {
		tex = t.puff,
		fb = OneShot,
		life = { 0.5, 0.95 },
		sp = { 4, 14 },
		sz = { 0, 1.2, 0.35, 3.4, 1, 4.2 },
		c1 = "c",
		c2 = "c",
		LightEmission = 0,
		LightInfluence = 0.7,
		Brightness = 1.15,
		rot = true,
		RotSpeed = newNumberRange(-35, 35),
		Drag = 4.5,
		tr = seq(0, 0.1, 0.5, 0.35, 1, 1),
		Acceleration = Vector3.new(0, 3, 0),
	},
	fire = {
		tex = t.fire,
		fb = Loop,
		fps = 22,
		life = { 0.5, 0.9 },
		sp = { 2, 5 },
		sz = { 0, 0.6, 0.2, 2.4, 0.7, 1.9, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.35,
		Brightness = 2,
		tr = seq(0, 0.3, 0.12, 0, 0.75, 0.1, 1, 1),
		Acceleration = Vector3.new(0, 8, 0),
		Drag = 2,
	},
	glass = {
		tex = t.glass,
		fb = Random,
		life = { 0.7, 1.3 },
		sp = { 8, 30 },
		sz = { 0, 1, 0.7, 0.9, 1, 0 },
		c1 = "w",
		c2 = "l",
		LightEmission = 0.6,
		Brightness = 2,
		rot = true,
		RotSpeed = newNumberRange(-260, 260),
		Acceleration = Vector3.new(0, -30, 0),
		Drag = 1.2,
	},
	glint = {
		tex = t.glint,
		fb = OneShot,
		life = { 0.4, 0.8 },
		sp = { 0, 0.4 },
		sz = { 0, 1.3, 1, 1.3 },
		c1 = "w",
		c2 = "l",
		LightEmission = 1,
		Brightness = 3.4,
		tr = seq(0, 0, 0.9, 0, 1, 1),
		ZOffset = 0.6,
	},

	motif = {
		tex = t.clover,
		fb = Random,
		life = { 1.6, 2.8 },
		sp = { 0.5, 1.6 },
		sz = { 0, 0, 0.14, 0.8, 0.8, 0.75, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.2,
		Brightness = 2,
		rot = false,
		RotSpeed = newNumberRange(-30, 30),
		Drag = 0.6,
		tr = seq(0, 0, 0.8, 0, 1, 0.6),
	},
	motifLoop = {
		tex = t.clover,
		fb = Loop,
		fps = 15,
		life = { 1.8, 3.2 },
		sp = { 0.5, 1.8 },
		sz = { 0, 0, 0.14, 0.8, 0.8, 0.75, 1, 0 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.2,
		Brightness = 2,
		rot = true,
		RotSpeed = newNumberRange(-40, 40),
		Drag = 0.6,
		tr = seq(0, 0, 0.8, 0, 1, 0.6),
	},
	motifOnce = {
		tex = t.clover,
		fb = OneShot,
		life = { 1.1, 1.5 },
		sp = { 0.02, 0.02 },
		sz = { 0, 2, 1, 2.3 },
		c1 = "l",
		c2 = "c",
		LightEmission = 0.2,
		Brightness = 2,
		rot = true,
		tr = seq(0, 0, 0.8, 0, 1, 0.7),
	},
	ring = {
		tex = t.ring,
		life = { 0.35, 0.5 },
		sp = { 0.02, 0.02 },
		sz = { 0, 1, 0.4, 7, 1, 10 },
		c1 = "w",
		c2 = "c",
		LightEmission = 1,
		Brightness = 2.4,
		rot = true,
		tr = seq(0, 0, 0.5, 0.3, 1, 1),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	},
}
FxKit.P = dict
local function pick(kind: string, c: Color3, l: Color3): Color3
	return if kind == "c" then c elseif kind == "l" then l elseif kind == "k" then black else white
end

function FxKit.Vivid(color: Color3, value: number?): Color3
	local hue, saturation, value2 = color:ToHSV()
	if saturation < 0.06 then
		return color
	end
	return Color3.fromHSV(hue, math.max(saturation, value or 0.6), math.max(value2, 0.85))
end
function FxKit.Light(color: Color3, value: number?): Color3
	return color:Lerp(white, value or 0.55)
end
function FxKit.Emit(parent, key: string, options)
	options = options or {}
	local entry = dict[key]
	local particleEmitter = Instance.new("ParticleEmitter")
	local s = options.s or 1
	local c = options.c or white
	local l = options.l or c:Lerp(white, 0.55)
	particleEmitter.Name = options.name or key
	particleEmitter.Texture = if options.tex then t[options.tex] or options.tex else entry.tex
	if entry.fb then
		particleEmitter.FlipbookLayout, particleEmitter.FlipbookMode = Grid4x4, entry.fb
		particleEmitter.FlipbookStartRandom = entry.fb ~= OneShot
		if entry.fps then
			particleEmitter.FlipbookFramerate = newNumberRange(entry.fps * 0.8, entry.fps * 1.2)
		elseif entry.fb == Random then
			particleEmitter.FlipbookFramerate = newNumberRange(1, 1)
		end
	end
	local life = options.life or 1
	particleEmitter.Lifetime = newNumberRange(entry.life[1] * life, entry.life[2] * life)
	local sp = options.sp or 1
	particleEmitter.Speed = newNumberRange(entry.sp[1] * sp, entry.sp[2] * sp)
	local numberSequenceKeypoints = {}
	local v = if options.jit == false then 0 else 0.22
	for i = 1, #entry.sz, 2 do
		table.insert(
			numberSequenceKeypoints,
			newNumberSequenceKeypoint(entry.sz[i], entry.sz[i + 1] * s, entry.sz[i + 1] * s * v)
		)
	end
	particleEmitter.Size = newNumberSequence(numberSequenceKeypoints)
	particleEmitter.Color = ColorSequence.new(pick(options.c1 or entry.c1, c, l), pick(options.c2 or entry.c2, c, l))
	particleEmitter.Transparency = entry.tr or tr
	particleEmitter.LightEmission, particleEmitter.LightInfluence, particleEmitter.Brightness = entry.LightEmission or 0, entry.LightInfluence or 0, (entry.Brightness or 1) * (options.b or 1)
	particleEmitter.Rotation = if entry.rot then newNumberRange(0, 360) else newNumberRange(0, 0)
	if entry.RotSpeed then particleEmitter.RotSpeed = entry.RotSpeed end
	if entry.Acceleration then
		particleEmitter.Acceleration = entry.Acceleration * (options.g or 1)
	end
	particleEmitter.Drag = entry.Drag or 0
	if entry.Orientation then particleEmitter.Orientation = entry.Orientation end
	if entry.sq then particleEmitter.Squash = newNumberSequence(entry.sq) end
	particleEmitter.ZOffset = entry.ZOffset or 0
	particleEmitter.SpreadAngle = options.spread or entry.spread or Vector2.new(180, 180)
	particleEmitter.Rate = (options.rate or 0) * FxKit.Q()
	particleEmitter.EmissionDirection = options.dir or Enum.NormalId.Top
	if options.shape then
		particleEmitter.Shape = Enum.ParticleEmitterShape[options.shape]
		if options.surface then
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		else
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		end
		if options.inward then
			particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		elseif options.outward then
			particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		end
	end
	if options.locked then particleEmitter.LockedToPart = true end
	if options.tr then particleEmitter.Transparency = options.tr end
	if options.set then
		for k, v2 in pairs(options.set) do
			particleEmitter[k] = v2
		end
	end
	particleEmitter.TimeScale = FxKit.Scale
	particleEmitter.Parent = parent
	return particleEmitter
end
function FxKit.Host(parent, cframe: CFrame, size: Vector3?)
	local fx = Instance.new("Part")
	fx.Name = "Fx"
	fx.Anchored = true
	fx.CanCollide = false
	fx.CanQuery = false
	fx.CanTouch = false
	fx.CastShadow = false
	fx.Transparency = 1
	fx.Size = size or Vector3.new(0.05, 0.05, 0.05)
	fx.CFrame = cframe
	fx.Parent = parent
	return fx
end

function FxKit.Burst(parent, cframe: CFrame, list, options)
	options = options or {}
	local fx = FxKit.Host(parent, cframe, options.size)
	local result = FxKit.Q()
	for _, item in ipairs(list) do
		local clone = table.clone(item[3] or {})
		local c = clone.c or options.c
		local l = clone.l or options.l
		clone.c = c
		clone.l = l
		clone.s = (clone.s or 1) * (options.s or 1)
		local particleEmitter = FxKit.Emit(fx, item[1], clone)
		local count = math.max(1, math.floor(item[2] * (if item[2] > 3 then result else 1) + 0.5))
		if item[4] then
			task.delay(item[4], function()
				if particleEmitter.Parent then particleEmitter:Emit(count) end
			end)
		else
			particleEmitter:Emit(count)
		end
	end
	task.delay(options.life or 4.5, function() fx:Destroy() end)
	return fx
end

local set = {}
local renderSteppedConnection
function FxKit.Run(p: number, fn, done)
	local v = { t = 0, d = p, fn = fn, done = done }
	set[v] = true
	fn(0, 0)
	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			dt *= FxKit.Scale
			for k in pairs(set) do
				k.t += dt
				local clamped = math.min(1, k.t / k.d)
				local success, result = pcall(k.fn, clamped, dt)
				if clamped >= 1 or not success or result == false then
					set[k] = nil
					if not success and RunService:IsStudio() then warn("[FxKit]", result) end
					if k.done then pcall(k.done) end
				end
			end
			if next(set) == nil and renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end)
	end
	return v
end
function FxKit.Stop(p)
	if p and set[p] then
		set[p] = nil
		if p.done then pcall(p.done) end
	end
end
local function outc(x)
	return 1 - (1 - x) ^ 3
end
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
FxKit.outc = outc
FxKit.smooth = smooth
function FxKit.seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end

local class = {}
class.__index = class
function FxKit.Flat(parent, options)
	local self = setmetatable({ size = options.size or 4, a = options.a or 1, spin = options.spin or 0 }, class)
	self.part = FxKit.Host(parent, options.cf)
	self.a0, self.a1 = Instance.new("Attachment"), Instance.new("Attachment")
	self.a0.Parent, self.a1.Parent = self.part, self.part
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = self.a0, self.a1
	beam.FaceCamera, beam.Segments = false, 1
	beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = options.tex, Enum.TextureMode.Stretch, 1, 0
	beam.LightEmission, beam.LightInfluence, beam.Brightness = options.le or 1, options.li or 0, options.b or 2
	beam.Color = ColorSequence.new(options.c or white)
	beam.ZOffset = options.z or 0
	beam.Parent = self.part
	self.beam = beam
	self:_apply()
	return self
end
function class:_apply()
	local x = self.size / 2
	local cframe = CFrame.Angles(0, self.spin, 0)

	self.a0.CFrame = CFrame.fromMatrix(cframe * newVector3(-x, 0, 0), cframe.XVector, cframe.ZVector)
	self.a1.CFrame = CFrame.fromMatrix(cframe * newVector3(x, 0, 0), cframe.XVector, cframe.ZVector)
	self.beam.Width0, self.beam.Width1 = self.size, self.size
	self.beam.Transparency = newNumberSequence(1 - math.clamp(self.a, 0, 1))
end
function class:Set(data)
	if data.cf then self.part.CFrame = data.cf end
	if data.size then self.size = data.size end
	if data.a then self.a = data.a end
	if data.spin then self.spin = data.spin end
	if data.c then self.beam.Color = ColorSequence.new(data.c) end
	if data.b then self.beam.Brightness = data.b end
	self:_apply()
end
function class:Destroy()
	self.part:Destroy()
end

function FxKit.Shock(parent, cf, options)
	local r0, r = options.r0 or 1, options.r or 10
	local instance = FxKit.Flat(parent, {
		cf = cf,
		tex = options.tex or t.ring,
		c = options.c,
		b = options.b or 2.6,
		le = options.le or 1,
		size = r0 * 2,
		a = options.a or 1,
		spin = math.random() * 6.28,
	})
	return FxKit.Run(options.dur or 0.45, function(p)
		if not instance.part.Parent then return false end
		instance:Set({
			size = 2 * (r0 + (r - r0) * outc(p)),
			a = (options.a or 1) * (1 - p ^ 1.6),
			spin = instance.spin + (options.turn or 0),
		})
	end, function() instance:Destroy() end)
end

function FxKit.Crack(parent, p, options)
	local v = (options.r or 7) * 2
	local spin = math.random() * 6.28
	local instance = FxKit.Flat(parent, {
		cf = p * newCFrame(0, 0.05, 0),
		tex = t.crack,
		c = options.dark or Color3.fromRGB(10, 8, 18),
		le = 0,
		b = 1,
		size = v * 0.5,
		spin = spin,
	})
	local instance2 = FxKit.Flat(parent, {
		cf = p * newCFrame(0, 0.08, 0),
		tex = t.crackglow,
		c = options.c,
		le = 1,
		b = options.b or 3,
		size = v * 0.5,
		spin = spin,
	})
	local hold, fade = options.hold or 1.6, options.fade or 0.8
	local sum = hold + fade
	return FxKit.Run(sum, function(x)
		if not instance.part.Parent then return false end
		local product = x * sum
		local size = v * (0.5 + 0.5 * outc(math.min(1, product / 0.12)))
		instance:Set({ size = size, a = 1 - smooth((product - hold) / fade) })
		instance2:Set({
			size = size,
			a = (if options.stay then math.exp(-product * 3) * 0.65 + 0.35 else math.exp(-product * (options.cool or 2.4)))
				* (1 - smooth((product - hold) / fade)),
		})
	end, function()
		instance:Destroy()
		instance2:Destroy()
	end)
end

function FxKit.Slash(parent, p, options)
	local r = options.r or 4
	local flats = {}
	for i = 1, if FxKit.Q() > 0.6 then 2 else 1 do
		table.insert(flats, FxKit.Flat(parent, {
			cf = p * newCFrame(0, (i - 1) * 0.12, 0),
			tex = t.slash,
			c = if i == 1 then options.l or white else options.c,
			le = 1,
			b = if i == 1 then 4 else 2.4,
			size = r * (i * 0.35 + 1.7),
			spin = options.from or 0,
			z = 0.2,
		}))
	end
	local sweep = options.sweep or 2.2
	return FxKit.Run(options.dur or 0.2, function(p)
		if not flats[1].part.Parent then return false end
		for i, flat in ipairs(flats) do
			flat:Set({
				spin = (options.from or 0) + sweep * outc(p) - 0.18 * (i - 1) * sweep,
				size = r * (1.7 + 0.35 * i) * (0.86 + 0.22 * p),
				a = 1 - p ^ 1.7,
			})
		end
	end, function()
		for _, flat in ipairs(flats) do
			flat:Destroy()
		end
	end)
end

function FxKit.Cut(parent, cframe, options)
	local fx = FxKit.Host(parent, cframe)
	local attachment = Instance.new("Attachment")
	attachment.Parent = fx

	for i = 1, if FxKit.Q() > 0.6 then 2 else 1 do
		local particleEmitter = FxKit.Emit(attachment, "cut", {
			c = if i == 1 then options.l or white else options.c,
			l = options.l,
			c1 = "c",
			c2 = "c",
			s = (options.r or 4) / 4 * ((i - 1) * 0.12 + 1.02),
			jit = false,
			life = options.life or 1,
			b = if i == 1 then 1.3 else 1,
			spread = Vector2.zero,
			set = { Rotation = newNumberRange(options.rot or 0), ZOffset = 0.4 - i * 0.2 },
		})
		if i == 1 then
			particleEmitter:Emit(1)
		else
			task.delay(0.02, function()
				if particleEmitter.Parent then particleEmitter:Emit(1) end
			end)
		end
	end
	task.delay(1, function() fx:Destroy() end)
end

function FxKit.Column(parent, position: Vector3, worldPosition: Vector3, options)
	local part = FxKit.Host(parent, newCFrame(position))
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = part
	attachment2.Parent = part
	attachment2.WorldPosition = worldPosition
	local list = {}
	for i, layer in ipairs(options.layers or {
		{ "smokey", 1, 1, 1.4, 0.55 },
		{ "flow", 0.62, 3, 3, 0.1 },
		{ "glow", 0.4, 0, 4, 0.2 },
	}) do
		if not (i > 1) or not (FxKit.Q() < 0.6) or i == 3 then
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.FaceCamera = true
			beam.Texture = if layer[1] == "glow" then t.fine else t[layer[1]]
			beam.TextureMode, beam.TextureLength, beam.TextureSpeed = Enum.TextureMode.Wrap, options.tile or 14, -layer[3]
			beam.LightEmission, beam.LightInfluence, beam.Brightness = 1, 0, layer[4] * (options.b or 1)
			beam.Color = ColorSequence.new(if layer[1] == "smokey" then options.c elseif layer[1] == "flow" then options.l or options.c:Lerp(white, 0.5) else white)
			beam.Segments = 1
			beam.Parent = part
			table.insert(list, { b = beam, w = layer[2], tr = layer[5] })
		end
	end
	local v = { part = part, a0 = attachment, a1 = attachment2 }
	function v.Set(w: number, value: number, value2: number?)
		for _, item in ipairs(list) do
			item.b.Width0, item.b.Width1 = w * item.w, w * item.w * (value2 or 1)
			local value3 = 1 - (1 - item.tr) * value
			item.b.Transparency = newNumberSequence({
				newNumberSequenceKeypoint(0, 1 - (1 - value3) * 0.9),
				newNumberSequenceKeypoint(0.12, value3),
				newNumberSequenceKeypoint(0.7, value3),
				newNumberSequenceKeypoint(1, 1),
			})
		end
	end
	function v.Destroy()
		part:Destroy()
	end
	v.Set(options.w or 4, 0)
	return v
end

function FxKit.Freeze(instance, p: number)
	FxKit.Scale = p
	for _, emitter in ipairs(instance:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then emitter.TimeScale = p end
	end
end
function FxKit.Pillar(parent, position: Vector3, options)
	local column = FxKit.Column(parent, position, position + Vector3.yAxis * (options.h or 60), options)
	local w = options.w or 5
	return FxKit.Run(options.dur or 0.7, function(x)
		column.Set(w * (if x < 0.12 then x / 0.12 else (1 - smooth((x - 0.12) / 0.88)) ^ 0.8), 1 - x ^ 3)
	end, column.Destroy)
end

function FxKit.Sigil(parent, p, options)
	local flat = FxKit.Flat(parent, {
		cf = p * newCFrame(0, 0.12, 0),
		tex = t[options.tex or "sigil"],
		c = options.c,
		b = options.b or 2.4,
		size = 0.1,
		a = 0,
	})
	local v = { flat = flat, r = options.r or 6 }
	function v.Set(value: number, spin: number?, value2: number?)
		flat:Set({
			size = v.r * 2 * (0.55 + 0.45 * outc(math.clamp(value, 0, 1))),
			a = math.clamp(value, 0, 1) * (value2 or 0.9),
			spin = spin,
		})
	end
	function v.Destroy()
		flat:Destroy()
	end
	return v
end

local debounce = false
local v = 0
local maxEndTime = 0
function FxKit.Hold(flag: boolean)
	v = math.max(0, v + (flag and 1 or -1))
	if flag then FxKit.Warm(1) end
end
function FxKit.Warm(seconds: number)
	maxEndTime = math.max(maxEndTime, os.clock() + seconds)
	if debounce then return end
	debounce = true
	local currentCamera = workspace.CurrentCamera
	local fxWarm = Instance.new("Folder")
	fxWarm.Name = "FxWarm"
	fxWarm.Parent = currentCamera
	local flats = {}
	for _, tex in pairs(t) do
		table.insert(flats, FxKit.Flat(fxWarm, { cf = newCFrame(), tex = tex, size = 0.3, a = 0.02, b = 0.2 }))
	end
	local fx = FxKit.Host(fxWarm, newCFrame(), Vector3.new(0.4, 0.4, 0.05))
	for k in pairs(dict) do
		FxKit.Emit(fx, k, { s = 0.03, sp = 0.02, rate = 6, shape = "Box" }).Transparency = newNumberSequence(0.98)
	end
	local startTime = os.clock()
	local renderStepped = false
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local cframe = currentCamera.CFrame

		local now = os.clock()
		if v > 0 and now > maxEndTime and now - startTime > 4 and now % 1.5 > 0.07 then
			if not renderStepped then
				renderStepped = true
				for _, flat in ipairs(flats) do
					flat.part.CFrame = cframe * newCFrame(0, 0, 60)
				end
				fx.CFrame = cframe * newCFrame(0, 0, 60)
			end
			return
		end
		renderStepped = false
		for i, flat in ipairs(flats) do
			flat.part.CFrame = cframe * newCFrame(-1.6 + 0.15 * i, -1.1, -4) * CFrame.Angles(math.rad(90), 0, 0)
		end
		fx.CFrame = cframe * newCFrame(0, -1.2, -4)
		if v == 0 and os.clock() > maxEndTime then
			renderSteppedConnection:Disconnect()
			fxWarm:Destroy()
			debounce = false
		end
	end)
end
local done = false
function FxKit.Preload()
	if done then return end
	done = true
	task.spawn(function()
		local decals = {}
		for _, texture in pairs(t) do
			local decal = Instance.new("Decal")
			decal.Texture = texture
			table.insert(decals, decal)
		end
		for _, key in ipairs({ "planets", "compass" }) do
			local decal = Instance.new("Decal")
			decal.Texture = FxKit.M[key]
			table.insert(decals, decal)
		end
		pcall(function() ContentProvider:PreloadAsync(decals) end)
		for _, decal in ipairs(decals) do
			decal:Destroy()
		end
		FxKit.Warm(3)
	end)
end
return FxKit