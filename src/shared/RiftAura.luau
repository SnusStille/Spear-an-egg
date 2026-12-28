local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local RiftAura = {}
RiftAura.TAG = "RiftAura"

local img = {
	GalaxyA = "rbxassetid://87087655917636",
	GalaxyB = "rbxassetid://119858552329211",
	StarDisc = "rbxassetid://131781945355806",
	Accretion = "rbxassetid://106317103342213",
	PhotonRing = "rbxassetid://118020679093614",
	Swirl = "rbxassetid://122663407975761",
	Runes = "rbxassetid://98804906797212",
	Smoke = "rbxassetid://117132315114586",
	Ribbon = "rbxassetid://109717235892243",
	Sparkle = "rbxassetid://130862686523219",
	Feather = "rbxassetid://85677842763706",
	Lightning = "rbxassetid://84782203079493",
	Crescent = "rbxassetid://74968013157719",
	Crack = "rbxassetid://139058153214684",
	Iris = "rbxassetid://95933827374882",
	Pupil = "rbxassetid://123932908333515",
	Shockwave = "rbxassetid://122311298198744",
	Constellation = "rbxassetid://127971352285638",
	Glow = "rbxassetid://112127736032554",
	Band = "rbxassetid://124091832044103",
	GalaxyBand = "rbxassetid://117050598473983",
	FrostFlame = "rbxassetid://93574053749706",
	IceShards = "rbxassetid://98901524474355",
	FrostMist = "rbxassetid://78143723986337",
	FrostWisp = "rbxassetid://128068547767512",
	FrostStar = "rbxassetid://113334954191285",
}

RiftAura.IMG = img
local fromRGB = Color3.fromRGB
local v = {
	GV = fromRGB(182, 123, 255), GM = fromRGB(255, 90, 217), GW = fromRGB(248, 240, 255), GS = fromRGB(230, 220, 255), GC = fromRGB(159, 182, 255),
	GP = fromRGB(217, 168, 255), DEEP = fromRGB(46, 24, 110), MIST = fromRGB(52, 26, 104), OBS = fromRGB(24, 19, 38), FT = fromRGB(141, 114, 212),
	BLACK = fromRGB(0, 0, 0), WHITE = fromRGB(255, 255, 255),
}

local byTag = {
	RiftHollowWitness = "mythic",
	RiftStarvedSeraph = "mythic",
	RiftHexboundExecutioner = "secret",
	RiftEclipseLeviathan = "secret",
	RiftAbyssalSovereign = "divine",
	RiftTheUnwritten = "divine",
}

local color = Color3.fromRGB(255, 200, 80)
local color2 = Color3.fromRGB(255, 234, 160)

local function PERF_MODE(): boolean
	local localPlayer = game:GetService("Players").LocalPlayer
	return localPlayer ~= nil and localPlayer:GetAttribute("PerformanceMode") == true
end

local v2
local function MOBILE_TIER(): boolean
	if not game:GetService("RunService"):IsClient() then return false end
	if v2 == nil then
		local success, result = pcall(function()
			return require((script.Parent:WaitForChild("GraphicsTier", 5)))
		end)
		v2 = success and result or false
	end
	return v2 ~= false and v2.Tier() == "mobile"
end

local function V(list): Vector3
	return Vector3.new(-list[1], list[3], list[2])
end
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function ramp(p, p2, p3)
	local ratio = (p - p2) / (p3 - p2)
	return smooth(ratio)
end
local function hold(p, p2, p3, p4, p5)
	return ramp(p, p2, p3) * (1 - ramp(p, p4, p5))
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function outBack(p)
	p = clamp01(p)

	return 1 + 2.70158 * (p - 1) ^ 3 + 1.70158 * (p - 1) ^ 2
end
local function NS(...): NumberSequence
	local numberSequenceKeypoints = {}
	local args = { ... }
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function CSQ(color, color3, color4): ColorSequence
	if color4 then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color3),
			ColorSequenceKeypoint.new(1, color4),
		})
	end
	return ColorSequence.new(color, color3 or color)
end
local function scaleNS(sequence, s): NumberSequence
	local numberSequenceKeypoints = {}
	for _, keypoint in ipairs(sequence.Keypoints) do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * s, keypoint.Envelope * s)
		)
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local function quality()
	local v = 1
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	if success and type(result) == "number" and result > 0 then
		v = if result <= 3 then 0.4 elseif result <= 6 then 0.7 else 1
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		v = math.min(v, 0.65)
	end
	return v
end

local currentRiftAuraFX
local function root()
	if currentRiftAuraFX and currentRiftAuraFX.Parent then return currentRiftAuraFX end
	local riftAuraFX = Workspace:FindFirstChild("RiftAuraFX")
	if not riftAuraFX then
		riftAuraFX = Instance.new("Folder")
		riftAuraFX.Name = "RiftAuraFX"
		riftAuraFX.Parent = Workspace
	end
	currentRiftAuraFX = riftAuraFX
	return riftAuraFX
end

local function fxPart(name: string, size: Vector3, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
	part.Transparency = 1
	part.Size = size
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local class = {}
class.__index = class

function class:rec(inst, kind, p, items)
	local rec = { inst = inst, kind = kind, sig = p == true, want = true }
	if items then
		for k, item in pairs(items) do
			rec[k] = item
		end
	end
	table.insert(self.recs, rec)
	return rec
end

function class:anchor(key: string)
	local anchor = self.anchors[key]
	if anchor then return anchor end
	local bone = self.bones[key]
	if not bone then
		warn("[RiftAura] " .. self.tag .. ": no bone " .. key)
		bone = self.bones.root or self.bones.body
	end
	local part = fxPart("A_" .. key, Vector3.new(0.2, 0.2, 0.2), self.folder)
	local v = { bone = bone, part = part, rest = bone.WorldCFrame, cf = bone.TransformedWorldCFrame }
	self.anchors[key] = v
	table.insert(self.anchorList, v)
	return v
end

function class:toLocal(anchor, cframe: CFrame)
	return anchor.rest:Inverse() * (self.pivot0 * (CFrame.new(cframe.Position * self.s) * cframe.Rotation))
end
function class:dirLocal(anchor, vector3: Vector3)
	return anchor.rest.Rotation:Inverse() * self.pivot0.Rotation * vector3
end

function class:att(anchor, cframe: CFrame, name: string?)
	local attachment = Instance.new("Attachment")
	attachment.Name = name or "Att"
	attachment.CFrame = self:toLocal(anchor, cframe)
	attachment.Parent = anchor.part
	return attachment
end

function class:mover(anchor, cframe: CFrame, part, sig: boolean?)
	local mover = { a = anchor, off = self:toLocal(anchor, cframe), part = part, dyn = CFrame.identity }
	table.insert(self.movers, mover)
	self:rec(part, "part", sig)
	return mover
end

function class:disc(data)
	local anchor = self:anchor(data.bone)
	local s = self.s
	local size = data.size
	local h = data.h or data.size
	local part = fxPart(
		data.name or "Disc",
		if data.flat then Vector3.new(size * s, 0.05, h * s) else Vector3.new(size * s, h * s, 0.05),
		self.folder
	)
	local faces = data.faces or (if data.flat then { "Top", "Bottom" } else { "Front" })
	local disc = {
		part = part, guis = {}, imgs = {}, spin = data.spin or 0, angle = data.angle or math.random() * 360, bright = data.bright
			or 2,
		alpha = data.alpha or 0, size = Vector3.new(part.Size.X, part.Size.Y, part.Size.Z), k = 1, b = 1, sig = data.sig,
	}
	for _, face in ipairs(faces) do
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Name = "G" .. face
		surfaceGui.Face = Enum.NormalId[face]
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = disc.bright
		surfaceGui.AlwaysOnTop = false
		surfaceGui.ZOffset = data.z or 0
		surfaceGui.CanvasSize = Vector2.new(256, math.floor(256 * h / size + 0.5))
		surfaceGui.ClipsDescendants = false
		surfaceGui.Adornee = part
		surfaceGui.Parent = part
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "I"
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = data.img or ""
		imageLabel.ImageColor3 = data.color or v.WHITE
		imageLabel.ImageTransparency = disc.alpha
		imageLabel.Rotation = disc.angle
		imageLabel.Parent = surfaceGui
		table.insert(disc.guis, surfaceGui)
		table.insert(disc.imgs, imageLabel)
		self:rec(surfaceGui, "en", data.sig)
	end
	disc.mover = self:mover(anchor, CFrame.new(V(data.at)) * (data.rot or CFrame.identity), part, data.sig)
	table.insert(self.discs, disc)
	return disc
end

function class:billboard(data)
	local anchor = self:anchor(data.bone)
	local attachment = self:att(anchor, CFrame.new(V(data.at)), "BB")
	local bb = Instance.new("BillboardGui")
	bb.Name = "BB"
	bb.Adornee = attachment
	bb.Size = UDim2.fromScale(data.size * self.s, data.size * self.s)
	bb.LightInfluence = 0
	bb.Brightness = data.bright or 2
	bb.AlwaysOnTop = false
	bb.MaxDistance = 1000
	bb.ResetOnSpawn = false
	bb.Parent = attachment
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Image = data.img
	imageLabel.ImageColor3 = data.color or v.WHITE
	imageLabel.ImageTransparency = data.alpha or 0
	imageLabel.Parent = bb
	local board = {
		gui = bb,
		img = imageLabel,
		att = attachment,
		size = data.size * self.s,
		bright = data.bright or 2,
		alpha = data.alpha or 0,
		spin = data.spin or 0,
		angle = 0,
		k = 1,
		b = 1,
	}
	table.insert(self.boards, board)
	self:rec(bb, "en", data.sig)
	return board
end

function class:light(options)
	local anchor = self:anchor(options.bone)
	local attachment = self:att(anchor, CFrame.new(V(options.at)), "L")
	local pointLight = Instance.new("PointLight")
	pointLight.Color = options.color or v.GV
	pointLight.Brightness = options.bright or 1
	pointLight.Range = math.min((options.range or 10) * self.s, 60)
	pointLight.Shadows = false
	pointLight.Parent = attachment
	local light = {
		light = pointLight,
		bright = options.bright or 1,
		pulse = options.pulse or 0,
		period = options.period or 3,
		phase = math.random() * (2 * math.pi),
		k = 1,
	}
	table.insert(self.lights, light)
	self:rec(pointLight, "en", options.sig, { farOff = true })
	return light
end

local functions = {
	mist = function(emitter)
		emitter.Texture = img.Smoke
		emitter.LightEmission = 0
		emitter.LightInfluence = 0
		emitter.Brightness = 1
		emitter.Transparency = NS(0, 1, 0.25, 0.6, 0.7, 0.75, 1, 1)
		emitter.RotSpeed = NumberRange.new(-12, 12)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Drag = 1
	end,
	smoke = function(emitter)
		emitter.Texture = img.Smoke
		emitter.LightEmission = 0.25
		emitter.LightInfluence = 0
		emitter.Brightness = 1.2
		emitter.Transparency = NS(0, 1, 0.2, 0.45, 0.7, 0.7, 1, 1)
		emitter.RotSpeed = NumberRange.new(-20, 20)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Drag = 0.6
	end,
	stars = function(state)
		state.Texture = img.Sparkle
		state.LightEmission = 1
		state.LightInfluence = 0
		state.Brightness = 3
		state.Transparency = NS(0, 1, 0.25, 0, 0.5, 0.35, 0.75, 0, 1, 1)
		state.Rotation = NumberRange.new(0, 360)
	end,

	petals = function(emitter)
		emitter.Texture = "rbxassetid://136731902956677"
		emitter.LightEmission = 0.15
		emitter.LightInfluence = 0.6
		emitter.Brightness = 1.4
		emitter.Transparency = NS(0, 1, 0.15, 0.05, 0.8, 0.15, 1, 1)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-70, 70)
		emitter.Drag = 0.8
	end,
	runes = function(emitter)
		emitter.Texture = img.Runes
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Brightness = 2.5
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.Random
		emitter.FlipbookFramerate = NumberRange.new(0.6, 1.2)
		emitter.Transparency = NS(0, 1, 0.3, 0.1, 0.7, 0.2, 1, 1)
	end,
	feathers = function(emitter)
		emitter.Texture = img.Feather
		emitter.LightEmission = 0.85
		emitter.LightInfluence = 0
		emitter.Brightness = 2.2
		emitter.Transparency = NS(0, 1, 0.08, 0.05, 0.6, 0.25, 1, 1)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-80, 80)
		emitter.Drag = 0.7
	end,
	glowmist = function(emitter)
		emitter.Texture = img.Smoke
		emitter.LightEmission = 0.85
		emitter.LightInfluence = 0
		emitter.Brightness = 2
		emitter.Transparency = NS(0, 1, 0.25, 0.6, 0.7, 0.72, 1, 1)
		emitter.RotSpeed = NumberRange.new(-15, 15)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Drag = 0.8
	end,
	sparks = function(emitter)
		emitter.Texture = img.Sparkle
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Brightness = 3
		emitter.Transparency = NS(0, 0, 0.7, 0.2, 1, 1)
		emitter.Drag = 2
	end,

	frostflame = function(emitter)
		emitter.Texture = img.FrostFlame
		emitter.LightEmission = 0.8
		emitter.LightInfluence = 0
		emitter.Brightness = 4
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		emitter.FlipbookFramerate = NumberRange.new(20, 26)
		emitter.FlipbookStartRandom = true
		emitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
		emitter.Transparency = NS(0, 1, 0.18, 0.15, 0.7, 0.35, 1, 1)
		emitter.Drag = 1.5
	end,
	frostmist = function(emitter)
		emitter.Texture = img.FrostMist
		emitter.LightEmission = 0.6
		emitter.LightInfluence = 0
		emitter.Brightness = 1.6
		emitter.Transparency = NS(0, 1, 0.25, 0.55, 0.7, 0.75, 1, 1)
		emitter.RotSpeed = NumberRange.new(-25, 25)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Drag = 1.2
	end,
	frostdark = function(state)
		state.Texture = img.FrostMist
		state.LightEmission = 0
		state.LightInfluence = 0
		state.Brightness = 0.05
		state.Transparency = NS(0, 1, 0.3, 0.45, 0.7, 0.55, 1, 1)
		state.Rotation = NumberRange.new(0, 360)
		state.RotSpeed = NumberRange.new(-8, 8)
	end,
	frostwisp = function(emitter)
		emitter.Texture = img.FrostFlame
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Brightness = 3
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		emitter.FlipbookFramerate = NumberRange.new(24, 30)
		emitter.FlipbookStartRandom = true
		emitter.Orientation = Enum.ParticleOrientation.VelocityParallel
		emitter.Transparency = NS(0, 1, 0.2, 0.25, 1, 1)
		emitter.Drag = 2
	end,
	frostshards = function(emitter)
		emitter.Texture = img.IceShards
		emitter.LightEmission = 0.5
		emitter.LightInfluence = 0.2
		emitter.Brightness = 2.5
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		emitter.Transparency = NS(0, 0, 1, 0)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Drag = 1
	end,
	constellation = function(state)
		state.Texture = img.Constellation
		state.LightEmission = 1
		state.LightInfluence = 0
		state.Brightness = 2.4
		state.Transparency = NS(0, 1, 0.3, 0.25, 0.7, 0.25, 1, 1)
		state.Rotation = NumberRange.new(0, 360)
	end,

	embers = function(emitter)
		emitter.Texture = img.Sparkle
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Brightness = 2.6
		emitter.Transparency = NS(0, 0.1, 0.6, 0.3, 1, 1)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-120, 120)
		emitter.Drag = 0.8
	end,
	ash = function(emitter)
		emitter.Texture = img.Smoke
		emitter.LightEmission = 0
		emitter.LightInfluence = 0.6
		emitter.Brightness = 0.8
		emitter.Transparency = NS(0, 1, 0.2, 0.55, 0.7, 0.75, 1, 1)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-15, 15)
		emitter.Drag = 0.8
	end,
	dust = function(emitter)
		emitter.Texture = img.Smoke
		emitter.LightEmission = 0
		emitter.LightInfluence = 0.9
		emitter.Brightness = 1
		emitter.Transparency = NS(0, 1, 0.3, 0.78, 0.7, 0.86, 1, 1)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-10, 10)
		emitter.Drag = 1
	end,
}

function class:emitter(data)
	local anchor = self:anchor(data.bone)
	local parent

	if data.box then
		local part = fxPart("Emit", data.box * self.s, self.folder)
		self:mover(anchor, CFrame.new(V(data.at)) * (data.rot or CFrame.identity), part, data.sig)
		parent = part
	else
		parent = self:att(anchor, CFrame.new(V(data.at)), "E")
	end
	local s = self.s
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = data.preset or "E"
	functions[data.preset or "stars"](particleEmitter)
	if typeof(data.color) == "ColorSequence" then
		particleEmitter.Color = data.color
	else
		particleEmitter.Color = CSQ(data.color or v.GS, data.color2)
	end
	local size = data.size or { 0.4, 0.9 }
	if typeof(size) == "NumberSequence" then
		particleEmitter.Size = scaleNS(size, s)
	else
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, size[1] * s, (size[2] - size[1]) * 0.5 * s),
			NumberSequenceKeypoint.new(1, size[1] * s, (size[2] - size[1]) * 0.5 * s),
		})
	end
	particleEmitter.Lifetime = NumberRange.new((data.life or { 1.5, 2.5 })[1], (data.life or { 1.5, 2.5 })[2])
	particleEmitter.Speed = NumberRange.new((data.speed or { 0, 0.5 })[1] * s, (data.speed or { 0, 0.5 })[2] * s)
	particleEmitter.SpreadAngle = Vector2.new(data.spread or 180, data.spread or 180)
	particleEmitter.Acceleration = (data.accel or Vector3.zero) * s
	particleEmitter.LockedToPart = data.locked == true
	if data.box then
		particleEmitter.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	end
	if data.zoff then particleEmitter.ZOffset = data.zoff end
	particleEmitter.Rate = 0
	particleEmitter.Parent = parent
	local em = { e = particleEmitter, rate = data.rate or 2, boost = data.boost or 1, cur = -1 }
	table.insert(self.emitters, em)
	self:rec(particleEmitter, "emit", data.sig, { em = em })
	return em
end

local function makeTrail(parent, attachment0, attachment1, data)
	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment0
	trail.Attachment1 = attachment1
	trail.Texture = data.texture or img.Ribbon
	trail.TextureMode = Enum.TextureMode.Stretch
	trail.LightEmission = data.lightEmission or 1
	trail.LightInfluence = 0
	trail.Brightness = data.bright or 2
	trail.Color = CSQ(data.color or v.GV, data.color2 or v.GM)
	trail.Transparency = data.transp or NS(0, 0.15, 0.5, 0.45, 1, 1)
	trail.Lifetime = data.life or 1
	trail.WidthScale = data.widthScale or NS(0, 1, 1, 0.25)
	trail.MinLength = 0.05
	trail.FaceCamera = false
	trail.Parent = parent
	return trail
end

function class:orbit(data)
	local anchor = self:anchor(data.bone)
	local unit = V(data.axis).Unit
	local unit2 = (if math.abs(unit.Y) < 0.9 then unit:Cross(Vector3.yAxis) else unit:Cross(Vector3.xAxis)).Unit
	local cross = unit:Cross(unit2)
	local orbit = {
		a = anchor, c = self:toLocal(anchor, CFrame.new(V(data.center))).Position, n = self:dirLocal(anchor, unit), u = self:dirLocal(anchor, unit2),
		w = self:dirLocal(anchor, cross), r = data.radius * self.s, width = data.width * self.s, speed = math.rad(data.speed), ang = math.random()
			* (2 * math.pi),
		wob = data.wob or 0.06, lift = (data.lift or 0.6) * self.s, coreW = (data.core and data.core.width or 0)
			* self.s,
		lf = data.lf or 3, bright = data.bright or 2, boostB = data.boostB or 0.8, curB = -1, list = {}, mul = 1,
	}
	for i = 1, data.count or 1 do
		local o0 = Instance.new("Attachment")
		o0.Name = "O0"
		o0.Parent = anchor.part
		local o1 = Instance.new("Attachment")
		o1.Name = "O1"
		o1.Parent = anchor.part
		local trail = makeTrail(anchor.part, o0, o1, data)
		local state = {
			a0 = o0,
			a1 = o1,
			ph = (data.phase or 0) + (i - 1) / (data.count or 1) * (2 * math.pi),
			tr = trail,
		}
		self:rec(trail, "trail", data.sig)
		if data.core then
			local c0 = Instance.new("Attachment")
			c0.Name = "C0"
			c0.Parent = anchor.part
			local c1 = Instance.new("Attachment")
			c1.Name = "C1"
			c1.Parent = anchor.part
			state.c0 = c0
			state.c1 = c1
			state.ctr = makeTrail(anchor.part, c0, c1, data.core)
			self:rec(state.ctr, "trail", data.sig)
		end
		table.insert(orbit.list, state)
	end
	table.insert(self.orbits, orbit)
	return orbit
end

function class:infall(data)
	local anchor = self:anchor(data.bone)
	local cframe = CFrame.new(V(data.center)) * (data.rot or CFrame.identity)
	local infall = {
		a = anchor, c = self:toLocal(anchor, CFrame.new(V(data.center))).Position, u = self:dirLocal(anchor, cframe.RightVector),
		w = self:dirLocal(anchor, cframe.LookVector), rmax = data.rmax * self.s, rmin = data.rmin * self.s, list = {}, mul = 1,
	}
	for _ = 1, data.count do
		local attachment = Instance.new("Attachment")
		attachment.Parent = anchor.part
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = anchor.part
		local trail = makeTrail(anchor.part, attachment, attachment2, {
			life = data.life or 0.35, color = data.color, color2 = data.color2, bright = 3,
			transp = NS(0, 0, 1, 1), widthScale = NS(0, 1, 1, 0),
		})
		table.insert(infall.list, {
			a0 = attachment,
			a1 = attachment2,
			tr = trail,
			k = math.random(),
			ph = math.random() * (2 * math.pi),
			per = data.period * (0.8 + 0.4 * math.random()),
			width = (data.width or 0.25) * self.s,
		})
		self:rec(trail, "trail", false)
	end
	table.insert(self.infalls, infall)
	return infall
end

function class:arcs(options)
	local list = {}
	for _, pair in ipairs(options.pairs) do
		local anchor = self:anchor(pair[1])
		local anchor2 = self:anchor(pair[3])
		local attachment0 = self:att(anchor, CFrame.new(V(pair[2])), "Arc0")
		local attachment1 = self:att(anchor2, CFrame.new(V(pair[4])), "Arc1")
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.Texture = img.Lightning
		beam.TextureMode = Enum.TextureMode.Stretch
		beam.TextureLength = 1
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 3
		beam.FaceCamera = true
		beam.Segments = 12
		beam.Color = CSQ(v.GW, v.GM)
		beam.Width0 = (options.width or 1) * self.s
		beam.Width1 = (options.width or 1) * self.s
		beam.Parent = attachment0
		local rec = self:rec(beam, "en", false)
		rec.want = false
		table.insert(list, { beam = beam, rec = rec, next = 0 })
	end
	local arc = {
		list = list,
		chance = options.chance or 0.3,
		curve = (options.curve or 2) * self.s,
		width = (options.width or 1) * self.s,
		mul = 1,
	}
	table.insert(self.arcsList, arc)
	return arc
end

function class:beam(data)
	local anchor = self:anchor(data.boneA)
	local anchor2 = self:anchor(data.boneB or data.boneA)
	local attachment = self:att(anchor, data.cfA or CFrame.new(V(data.atA)), "B0")
	local attachment2 = self:att(anchor2, data.cfB or CFrame.new(V(data.atB)), "B1")
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.Texture = data.texture or ""
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength = data.texLen or 1
	beam.TextureSpeed = data.texSpeed or 0
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = data.bright or 2
	beam.FaceCamera = data.faceCamera ~= false
	beam.Segments = data.segments or 10
	beam.Color = CSQ(data.color or v.GW, data.color2 or v.GP)
	beam.Transparency = data.transp or NS(0, 0.4, 1, 0.4)
	beam.Width0 = (data.w0 or 1) * self.s
	beam.Width1 = (data.w1 or data.w0 or 1) * self.s
	beam.CurveSize0 = (data.curve0 or 0) * self.s
	beam.CurveSize1 = (data.curve1 or 0) * self.s
	beam.Parent = attachment
	local beam2 = {
		beam = beam,
		a0 = attachment,
		a1 = attachment2,
		bright = data.bright or 2,
		w0 = beam.Width0,
		w1 = beam.Width1,
		ph = math.random() * (2 * math.pi),
	}
	table.insert(self.beams, beam2)
	self:rec(beam, "en", data.sig)
	return beam2
end

function class:aura(state)
	local color3 = state.color or v.GV
	local color2_2 = state.color2 or v.GM
	state.texture = state.texture or img.GalaxyBand
	state.color = v.WHITE:Lerp(color3, 0.25)
	state.color2 = color2_2
	state.transp = state.transp or NS(0, 0.3, 0.08, 0, 0.7, 0.15, 1, 1)
	state.widthScale = state.widthScale or NS(0, 0.55, 0.12, 1, 1, 0.45)
	state.lightEmission = state.lightEmission or 0.45
	state.bright = (state.bright or 2) * 0.85
	state.width *= 2
	state.life = (state.life or 1) * 2.2

	local flag = quality() < 0.8
	state.count = math.max(
		1,
		(state.count or 1) + (state.width > 2 and not flag and 1 or 0) - (flag and (state.count or 1) > 2 and 1 or 0)
	)
	state.wob = state.wob or 0.12
	if state.width > 1.2 and state.core ~= false and not flag then
		local isDivine = byTag[self.tag] == "divine"
		state.core = {
			width = state.width * (isDivine and 0.24 or 0.18), life = state.life * 0.8, texture = img.Band, color =
				if isDivine then color2 else v.WHITE,
			color2 = if isDivine then color else v.GM, bright = if isDivine then 3.4 else 3, lightEmission = 1,
			transp = NS(0, 0.2, 0.1, 0.05, 0.7, 0.4, 1, 1), widthScale = NS(0, 0.4, 0.15, 1, 1, 0.3),
		}
	else
		state.core = nil
	end
	return self:orbit(state)
end
local config = {
	RiftHollowWitness = {
		{ "haloA", { 7.8, 0.9, 37.2 } },
		{ "haloA", { 5.52, 0.9, 42.72 } },
		{ "haloA", { 0, 0.9, 45 } },
		{ "haloA", { -5.52, 0.9, 42.72 } },
		{ "haloA", { -7.8, 0.9, 37.2 } },
		{ "haloA", { -5.52, 0.9, 31.68 } },
		{ "haloA", { -0, 0.9, 29.4 } },
		{ "haloA", { 5.52, 0.9, 31.68 } },
		{ "haloB", { 7.6, -3.71, 38.12 } },
		{ "haloB", { -5.53, -5.71, 38.7 } },
		{ "haloB", { -7.6, 6.91, 35.08 } },
		{ "haloB", { 5.53, 8.91, 34.5 } },
		{ "body", { 3.16, -3.65, 29.72 } },
		{ "body", { 0, -3.65, 31.55 } },
		{ "body", { -3.16, -3.65, 29.72 } },
		{ "body", { -3.16, -3.65, 26.08 } },
		{ "body", { -0, -3.65, 24.25 } },
		{ "body", { 3.16, -3.65, 26.07 } },
	},
	RiftStarvedSeraph = {
		{ "halo", { 8.69, 1.1, 47.93 } },
		{ "halo", { 4.5, 1.1, 53.39 } },
		{ "halo", { -2.33, 1.1, 54.29 } },
		{ "halo", { -7.79, 1.1, 50.1 } },
		{ "halo", { -8.69, 1.1, 43.27 } },
		{ "halo", { -4.5, 1.1, 37.81 } },
		{ "halo", { 2.33, 1.1, 36.91 } },
		{ "halo", { 7.79, 1.1, 41.1 } },
		{ "wingT2_L", { 6, 3.2, 50.6 } },
		{ "wingT2_L", { 4.8, 2.8, 43.2 } },
		{ "wingT2_R", { -6, 3.2, 50.6 } },
		{ "wingT2_R", { -4.8, 2.8, 43.2 } },
		{ "wingM2_L", { 7.8, 3.4000000000000004, 36.8 } },
		{ "wingM2_L", { 5.8, 3, 35.4 } },
		{ "wingM2_R", { -7.8, 3.4000000000000004, 36.8 } },
		{ "wingM2_R", { -5.8, 3, 35.4 } },
		{ "wingB2_L", { 5, 2.8, 18.6 } },
		{ "wingB2_L", { 3.8, 2.5999999999999996, 24.2 } },
		{ "wingB2_R", { -5, 2.8, 18.6 } },
		{ "wingB2_R", { -3.8, 2.5999999999999996, 24.2 } },
	},
	RiftHexboundExecutioner = {
		{ "halo", { 7.6, 2.7, 54 } },
		{ "halo", { 3.8, 2.7, 60.58 } },
		{ "halo", { -3.8, 2.7, 60.58 } },
		{ "halo", { -7.6, 2.7, 54 } },
		{ "halo", { 3.8, 2.7, 47.42 } },
		{ "armUf_L", { 11.61, -4.8, 52.21 } },
		{ "armUf_L", { 11.77, -4.8, 61.47 } },
		{ "armUf_L", { 4.37, -4.8, 67.05 } },
		{ "armUf_R", { -11.61, -4.8, 52.21 } },
		{ "armUf_R", { -11.77, -4.8, 61.47 } },
		{ "armUf_R", { -4.37, -4.8, 67.05 } },
		{ "armMf_L", { 9.34, -5, 22.73 } },
		{ "armMf_L", { 13.2, -5, 31 } },
		{ "armMf_L", { 9.34, -5, 39.27 } },
		{ "armMf_R", { -9.34, -5, 22.73 } },
		{ "armMf_R", { -13.2, -5, 31 } },
		{ "armMf_R", { -9.34, -5, 39.27 } },
		{ "armLf_L", { 7.67, -5, 12.4 } },
		{ "armLf_L", { 11.48, -5, 15.53 } },
		{ "armLf_L", { 12.8, -5, 20.29 } },
		{ "armLf_R", { -7.67, -5, 12.4 } },
		{ "armLf_R", { -11.48, -5, 15.53 } },
		{ "armLf_R", { -12.8, -5, 20.29 } },
	},
	RiftEclipseLeviathan = {
		{ "body", { 4.6, -5.7, 36 } },
		{ "body", { 3.25, -5.7, 39.25 } },
		{ "body", { 0, -5.7, 40.6 } },
		{ "body", { -3.25, -5.7, 39.25 } },
		{ "body", { -4.6, -5.7, 36 } },
		{ "body", { -3.25, -5.7, 32.75 } },
		{ "body", { -0, -5.7, 31.4 } },
		{ "body", { 3.25, -5.7, 32.75 } },
		{ "wing_L", { 6.6, -0.4, 38 } },
		{ "wing_L", { 7.66, -0.4, 39.07 } },
		{ "wing_L", { 9.71, -0.4, 29.38 } },
		{ "wing_L", { 4.81, -0.4, 43.27 } },
		{ "wing_L", { 6.77, -0.4, 32.42 } },
		{ "wing_L", { 12.67, -0.4, 36.66 } },
		{ "wing_L", { 11.39, -0.4, 36.77 } },
		{ "wing_R", { -9.81, -0.4, 30.91 } },
		{ "wing_R", { -9.78, -0.4, 43.82 } },
		{ "wing_R", { -8.89, -0.4, 41.54 } },
		{ "wing_R", { -10.07, -0.4, 29.35 } },
		{ "wing_R", { -10.77, -0.4, 38.84 } },
		{ "wing_R", { -7.11, -0.4, 28.76 } },
		{ "wing_R", { -11.62, -0.4, 36.71 } },
	},
	RiftAbyssalSovereign = {
		{ "ring", { 11.92, 4.46, 62.59 } },
		{ "ring", { 12.03, -3.16, 64.19 } },
		{ "ring", { 7.54, -9.42, 65.33 } },
		{ "ring", { 0.17, -11.93, 65.59 } },
		{ "ring", { -7.26, -9.73, 64.85 } },
		{ "ring", { -11.92, -3.66, 63.41 } },
		{ "ring", { -12.03, 3.96, 61.81 } },
		{ "ring", { -7.54, 10.22, 60.67 } },
		{ "ring", { -0.17, 12.73, 60.41 } },
		{ "ring", { 7.26, 10.53, 61.15 } },
		{ "orbit", { 6.68, 2.02, 65.32 } },
		{ "orbit", { 5.67, -4.38, 68.44 } },
		{ "orbit", { -1, -6.81, 69.63 } },
		{ "orbit", { -6.68, -2.82, 67.68 } },
		{ "orbit", { -5.67, 3.58, 64.56 } },
		{ "orbit", { 1, 6.01, 63.37 } },
		{ "crown", { 4.46, -2.97, 70.4 } },
		{ "crown", { 0, -5.55, 70.4 } },
		{ "crown", { -4.46, -2.97, 70.4 } },
		{ "crown", { -4.46, 2.18, 70.4 } },
		{ "crown", { -0, 4.75, 70.4 } },
		{ "crown", { 4.46, 2.18, 70.4 } },
	},
	RiftTheUnwritten = {
		{ "haloA", { 11.46, 2.5, 71.19 } },
		{ "haloA", { 11.86, 2.5, 75.28 } },
		{ "haloA", { 10.76, 2.5, 79.25 } },
		{ "haloB", { 8.33, 2.1, 82.65 } },
		{ "haloB", { 6.02, 2.1, 84.49 } },
		{ "haloB", { 3.31, 2.1, 85.66 } },
		{ "haloA", { -3.41, 2.8, 85.76 } },
		{ "haloA", { -6.12, 2.8, 84.59 } },
		{ "haloA", { -8.43, 2.8, 82.75 } },
		{ "haloB", { -11.66, 2.5, 77.03 } },
		{ "haloB", { -12, 2.5, 74.1 } },
		{ "haloB", { -11.56, 2.5, 71.19 } },
		{ "haloA", { -8.35, 2.2, 65.37 } },
		{ "haloA", { -6.15, 2.2, 63.71 } },
		{ "haloA", { -3.61, 2.2, 62.64 } },
		{ "haloB", { 3.61, 2.7, 62.54 } },
		{ "haloB", { 6.15, 2.7, 63.61 } },
		{ "haloB", { 8.35, 2.7, 65.27 } },
		{ "haloC", { 7.4, 2.9, 74 } },
		{ "haloC", { 3.7, 2.9, 80.41 } },
		{ "haloC", { -3.7, 2.9, 80.41 } },
		{ "haloC", { -7.4, 2.9, 74 } },
		{ "haloC", { -3.7, 2.9, 67.59 } },
		{ "haloC", { 3.7, 2.9, 67.59 } },
		{ "body", { 4.14, -5.4, 49.93 } },
		{ "body", { 5.4, -5.4, 53.4 } },
		{ "body", { 4.14, -5.4, 56.87 } },
		{ "body", { -4.14, -5.4, 56.87 } },
		{ "body", { -5.4, -5.4, 53.4 } },
		{ "body", { -4.14, -5.4, 49.93 } },
	},
}

function class:glints(list, options)
	options = options or {}
	for _, item in ipairs(list) do
		local b = self:billboard({
			bone = item[1],
			at = item[2],
			size = options.size or 2.2,
			img = img.Sparkle,
			color = options.color or v.GW,
			bright = options.bright or 3,
			alpha = 1,
			sig = true,
		})
		self:recOf(b.gui).farOff = true
		table.insert(self.glintList, {
			b = b, ph = math.random() * (2 * math.pi), sp = (options.speed or 1.6) * (0.7 + 0.6 * math.random()), pow = options.pow
				or 6,
			unstable = options.unstable, spin = (math.random() - 0.5) * 60,
		})
	end
end

function class:ringLine(data)
	local v3 = 360 / math.abs(data.speed)
	return self:orbit({
		bone = data.bone, center = data.center, axis = data.axis, radius = data.radius, width = data.width or 0.22, speed = data.speed,
		count = data.count or 1, life = v3 * 1.02, lift = 0, wob = 0, texture = "", lightEmission = 1, bright = data.bright
			or 2.6,
		color = data.color or v.GW, color2 = data.color2 or v.GP, transp = data.transp or NS(0, 0, 0.8, 0.35, 1, 1), widthScale = NS(0, 1, 1, 0.5),
		sig = data.sig,
	})
end
function class:groundGlow(size: number, color: Color3, alpha: number?, bright: number?)
	return self:disc({
		bone = "root", at = { 0, 0, 0.35 }, flat = true, faces = { "Top" }, size = size, img = img.Glow, color = color,
		alpha = alpha or 0.2, bright = bright or 1.8,
		spin = 0,
		sig = true,
	})
end

function class:neon(p: string, period: number, depth: number, phase: number?)
	local part = self.model:FindFirstChild(self.tag .. "_" .. p)
	if part and part:IsA("BasePart") then
		table.insert(self.neons, {
			p = part,
			base = part.Color,
			period = period,
			depth = depth,
			phase = phase or math.random() * (2 * math.pi),
		})
	end
end

function class:spin(key: string, degrees: number, mul: number?)
	local b = self.bones[key]
	if not b then return end
	local v = {
		b = b,
		base = b.CFrame,
		speed = math.rad(degrees),
		mul = mul or 3,
		ang = math.random() * (2 * math.pi),
		align = nil,
	}
	table.insert(self.spins, v)
	self.spinByName[key] = v
	return v
end

function class:satellites(data)
	local anchor = self:anchor(data.bone)
	local unit = V(data.axis).Unit
	local unit2 = (if math.abs(unit.Y) < 0.9 then unit:Cross(Vector3.yAxis) else unit:Cross(Vector3.xAxis)).Unit
	local cross = unit:Cross(unit2)
	local sat = {
		a = anchor, c = self:toLocal(anchor, CFrame.new(V(data.center))).Position, n = self:dirLocal(anchor, unit), u = self:dirLocal(anchor, unit2),
		w = self:dirLocal(anchor, cross), list = {}, mul = 1,
	}
	for i = 1, data.count do
		local size = data.sizes and data.sizes[(i - 1) % #data.sizes + 1] or data.size
		local part = fxPart("Sat", size * self.s, self.folder)
		part.Transparency = 0
		part.Material = data.material or Enum.Material.Neon
		part.Color = data.colors and data.colors[(i - 1) % #data.colors + 1] or data.color or v.GV
		self:rec(part, "part", data.sig)
		table.insert(sat.list, {
			p = part, ph = (i - 1) / data.count * (2 * math.pi) + math.random() * 0.4, r = (
				data.radius
				+ (math.random() - 0.5) * (data.rjit or 2)
			)
				* self.s,
			sp = math.rad(data.speed * (0.75 + 0.5 * math.random())) * (data.both and i % 2 == 0 and -1 or 1), bob = (
				data.bob
				or 1
			)
				* self.s,
			tum = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2, h = (
				math.random()
				- 0.5
			)
				* (data.hjit or 0)
				* self.s,
		})
	end
	table.insert(self.sats, sat)
	return sat
end

function class:timed(dur: number, step, done)
	table.insert(self.oneshots, { t0 = os.clock(), dur = dur, step = step, done = done })
end

function class:shock(data)
	local disc = self:disc({
		bone = data.bone, at = data.at, rot = data.rot, flat = data.flat, size = data.from, img = data.img
			or img.Shockwave,
		color = data.color or v.GM, bright = data.bright or 3, alpha = 1, sig = true, faces = data.faces,
	})
	local size = disc.size
	self:timed(data.dur or 0.7, function(x)
		local t = 1 - (1 - x) ^ 3
		local lerped = lerp(1, data.to / data.from, t)
		disc.k = lerped
		disc.part.Size = if data.flat
			then Vector3.new(size.X * lerped, size.Y, size.Z * lerped)
			else Vector3.new(size.X * lerped, size.Y * lerped, size.Z)
		local imageTransparency = lerp(data.alpha or 0, 1, x ^ 1.4)
		for _, img in ipairs(disc.imgs) do
			img.ImageTransparency = imageTransparency
		end
	end, function() self:removeDisc(disc) end)
	return disc
end

function class:removeDisc(disc)
	for index, disc2 in ipairs(self.discs) do
		if disc2 == disc then
			table.remove(self.discs, index)
			break
		end
	end

	for index, mover in ipairs(self.movers) do
		if mover == disc.mover then
			table.remove(self.movers, index)
			break
		end
	end

	for i = #self.recs, 1, -1 do
		local rec = self.recs[i]
		if rec.inst == disc.part or rec.inst:IsDescendantOf(disc.part) then
			table.remove(self.recs, i)
		end
	end
	disc.part:Destroy()
end

function class:flash(options)
	local anchor = self:anchor(options.bone)
	local attachment = self:att(anchor, CFrame.new(V(options.at)), "Flash")
	local pointLight = Instance.new("PointLight")
	pointLight.Color = options.color or v.GW
	pointLight.Range = math.min((options.range or 20) * self.s, 60)
	pointLight.Shadows = false
	pointLight.Brightness = 0
	pointLight.Parent = attachment
	self:timed(options.dur or 0.6, function(x)
		pointLight.Brightness = (options.bright or 5) * (if x < 0.12 then x / 0.12 else (1 - x) / 0.88)
	end, function() attachment:Destroy() end)
end

function class:burst(options)
	if self.tier ~= "full" then return end
	local anchor = self:anchor(options.bone)
	local attachment = self:att(anchor, CFrame.new(V(options.at)), "Burst")
	local particleEmitter = Instance.new("ParticleEmitter")
	functions[options.preset or "sparks"](particleEmitter)
	particleEmitter.Color = CSQ(options.color or v.GW, options.color2 or v.GM)
	local size = options.size or { 0.5, 1.2 }
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size[2] * self.s),
		NumberSequenceKeypoint.new(1, size[1] * 0.2 * self.s),
	})
	particleEmitter.Lifetime = NumberRange.new((options.life or { 0.5, 1 })[1], (options.life or { 0.5, 1 })[2])
	particleEmitter.Speed = NumberRange.new(
		(options.speed or { 8, 18 })[1] * self.s,
		(options.speed or { 8, 18 })[2] * self.s
	)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Acceleration = (options.accel or Vector3.zero) * self.s
	particleEmitter.Rate = 0
	particleEmitter.Parent = attachment
	particleEmitter:Emit(math.floor((options.count or 30) * self.q + 0.5))
	task.delay((options.life or { 0.5, 1 })[2] + 0.2, function() attachment:Destroy() end)
end

function class:puff(options)
	if self.tier ~= "full" then return end
	local anchor = self:anchor(options.bone)
	local attachment = self:att(anchor, CFrame.new(V(options.at)), "Puff")
	local s = self.s
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = img.Smoke
	particleEmitter.LightEmission = options.le or 0
	particleEmitter.LightInfluence = options.li or 0.8
	particleEmitter.Brightness = options.bright or 1
	particleEmitter.Color = CSQ(options.color or v.WHITE, options.color2)
	local size = options.size or { 1, 2 }
	particleEmitter.Size = NS(0, size[1] * s, 1, size[2] * s)
	particleEmitter.Transparency = NS(0, 1, 0.15, options.alpha or 0.45, 1, 1)
	local life = options.life or { 0.7, 1.2 }
	particleEmitter.Lifetime = NumberRange.new(life[1], life[2])
	particleEmitter.Speed = NumberRange.new((options.speed or { 2, 5 })[1] * s, (options.speed or { 2, 5 })[2] * s)
	particleEmitter.SpreadAngle = Vector2.new(80, 80)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Acceleration = Vector3.new(0, (options.rise or -1) * s, 0)
	particleEmitter.Drag = 3
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.RotSpeed = NumberRange.new(-30, 30)
	particleEmitter.Rate = 0
	particleEmitter.Parent = attachment
	particleEmitter:Emit(math.max(1, math.floor((options.count or 6) * self.q + 0.5)))
	task.delay(life[2] + 0.2, function() attachment:Destroy() end)
end

function class:applyRec(rec)
	local tier = self.tier
	local isFull = rec.want
		and not self.hidden
		and (tier == "full" or (tier == "mid" or tier == "far") and rec.sig and not (tier == "far" and rec.farOff))
	local inst = rec.inst
	if rec.kind == "part" then
		local localTransparencyModifier = if isFull then 0 else 1
		if inst.LocalTransparencyModifier ~= localTransparencyModifier then
			inst.LocalTransparencyModifier = localTransparencyModifier
		end
	elseif rec.kind == "emit" then
		if inst.Enabled ~= isFull then inst.Enabled = isFull end
	elseif rec.kind == "trail" then
		if isFull and not inst.Enabled then inst:Clear() end
		if inst.Enabled ~= isFull then inst.Enabled = isFull end
	elseif inst.Enabled ~= isFull then
		inst.Enabled = isFull
	end
end

function class:setTier(tier: string)
	if tier == self.tier and not self.dirty then return end
	self.tier = tier
	self.dirty = false
	self.hidDirty = true
	for _, rec in ipairs(self.recs) do
		self:applyRec(rec)
	end
	for _, emitter in ipairs(self.emitters) do
		emitter.cur = -1
	end
end

function class:setWant(rec, want: boolean)
	if rec.want == want then return end
	rec.want = want
	self:applyRec(rec)
	self.hidDirty = true
end

function class:actTime()
	local act = self.act
	if not act then return nil end
	local track = act.track
	if track.IsPlaying and track.Length > 0 then
		act.last = track.TimePosition
		act.endClock = nil
		return act.last, act.kind
	end

	act.endClock = act.endClock or os.clock()
	local sum = (act.last or 0) + (os.clock() - act.endClock)
	if sum > (act.last or 0) + 2.5 then
		self.act = nil
		return nil
	end
	return sum, act.kind
end

local function rotDiff(p: number, rotation: number): number
	return math.abs((p - rotation + 180) % 360 - 180)
end
function class:update(dt: number)
	local now = os.clock()
	local isFull = self.tier == "full"

	local hid
	if not isFull then
		if self.hidDirty or not self.hid then
			local hid2 = {}
			for _, rec in ipairs(self.recs) do
				local inst = rec.inst
				if rec.kind == "part" then
					if inst.LocalTransparencyModifier >= 1 then hid2[inst] = true end
				elseif not inst.Enabled then
					hid2[inst] = true
				end
			end
			self.hid = hid2
			self.hidDirty = false
		end
		hid = self.hid
	end

	local actTime, lastActKind = self:actTime()
	local b = 0
	if actTime then
		local difference = actTime - ((self.def.key[lastActKind] or 0) - self.def.key.Special)
		if self.def.events then
			local lastActT = self.lastActT or -1
			for _, event in ipairs(self.def.events) do
				if
					lastActT < event.at
					and difference >= event.at
					and (self.lastActKind == lastActKind or lastActT < 0)
				then
					local success, result = pcall(event.fn, self, lastActKind)
					if not success then warn("[RiftAura] event", result) end
				end
			end
		end
		self.lastActT = difference
		self.lastActKind = lastActKind
		b = self.def.boost(difference, lastActKind)
		self.tt = difference
	else
		self.lastActT = -1
		self.tt = nil
	end
	self.B = b
	if self.def.step then self.def.step(self, now, dt, self.tt) end

	for _, spin in ipairs(self.spins) do
		local v3 = 1 + (spin.mul - 1) * b
		spin.ang = (spin.ang + spin.speed * dt * v3) % (2 * math.pi)
		local ry = spin.ang
		if spin.align and spin.align > 0 then
			local v4 = 2 * math.pi / (spin.alignN or 4)
			local product = math.floor(spin.ang / v4 + 0.5) * v4
			ry = lerp(spin.ang, product, spin.align)
		end
		spin.b.CFrame = spin.base * CFrame.Angles(0, ry, 0)
	end

	local parts, cfs = self._parts, self._cfs
	table.clear(parts)
	table.clear(cfs)
	for _, anchor in ipairs(self.anchorList) do
		anchor.cf = anchor.bone.TransformedWorldCFrame
		table.insert(parts, anchor.part)
		table.insert(cfs, anchor.cf)
	end
	for _, mover in ipairs(self.movers) do
		if not hid or not hid[mover.part] then
			table.insert(parts, mover.part)
			table.insert(cfs, mover.a.cf * mover.off * mover.dyn)
		end
	end

	for _, sat in ipairs(self.sats) do
		for _, item in ipairs(sat.list) do
			local angle = item.ph + now * item.sp * sat.mul
			local position = sat.c
				+ (sat.u * math.cos(angle) + sat.w * math.sin(angle)) * item.r
				+ sat.n * (math.sin(now * 0.7 + item.ph * 3) * item.bob + item.h)
			if not hid or not hid[item.p] then
				table.insert(parts, item.p)
				table.insert(
					cfs,
					sat.a.cf
						* CFrame.new(position)
						* CFrame.Angles(now * item.tum.X, now * item.tum.Y, now * item.tum.Z)
				)
			end
		end
	end
	if #parts > 0 then Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end

	for _, disc in ipairs(self.discs) do
		if not hid or not hid[disc.part] then
			disc.angle = (disc.angle + disc.spin * dt * (disc.spinMul or 1)) % 360
			local brightness = disc.bright * disc.b
			for i, img in ipairs(disc.imgs) do
				if isFull or rotDiff(disc.angle, img.Rotation) >= 1.5 then
					img.Rotation = disc.angle
				end
				local entry = disc.guis[i]
				if math.abs(entry.Brightness - brightness) > 0.03 then
					entry.Brightness = brightness
				end
			end
		end
	end
	for _, board in ipairs(self.boards) do
		if not hid or not hid[board.gui] then
			board.angle = (board.angle + board.spin * dt) % 360
			if isFull or rotDiff(board.angle, board.img.Rotation) >= 1.5 then
				board.img.Rotation = board.angle
			end
			local brightness = board.bright * board.b
			if math.abs(board.gui.Brightness - brightness) > 0.03 then
				board.gui.Brightness = brightness
			end
			local product = board.size * board.k
			if math.abs(board.gui.Size.X.Scale - product) > 0.02 then
				board.gui.Size = UDim2.fromScale(product, product)
			end
		end
	end
	for _, glint in ipairs(self.glintList) do
		if not hid or not hid[glint.b.gui] then
			local v3 = math.max(0, math.sin(now * glint.sp + glint.ph)) ^ glint.pow
			if glint.unstable and math.random() < 0.08 then v3 = math.max(v3, math.random()) end
			v3 = math.min(1, v3 * (1 + 0.6 * (self.B or 0)))
			glint.b.k = 0.35 + 0.95 * v3
			local imageTransparency = 1 - (0.1 + 0.9 * v3)
			if isFull or math.abs(glint.b.img.ImageTransparency - imageTransparency) >= 0.04 then
				glint.b.img.ImageTransparency = imageTransparency
			end
			local rotation = now * glint.spin % 360
			if isFull or rotDiff(rotation, glint.b.img.Rotation) >= 1.5 then
				glint.b.img.Rotation = rotation
			end
		end
	end
	for _, light in ipairs(self.lights) do
		if not hid or not hid[light.light] then
			light.light.Brightness = light.bright
				* light.k
				* (1 + light.pulse * math.sin(now * (2 * math.pi) / light.period + light.phase))
		end
	end
	self.neonAcc = (self.neonAcc or 0) + dt
	if self.neonAcc > 1 / 15 then
		self.neonAcc = 0
		for _, neon in ipairs(self.neons) do
			local v3 = math.sin(now * (2 * math.pi) / neon.period + neon.phase) * 0.5 + 0.5
			local lerped = neon.base:Lerp(v.BLACK, 0.62)
			local color = lerped:Lerp(neon.base, 1 - neon.depth * (1 - v3) * (1 - b))
			if b > 0.01 then color = color:Lerp(v.WHITE, b * 0.25) end
			neon.p.Color = color
		end
	end
	if not isFull then return end

	for _, emitter in ipairs(self.emitters) do
		local product = emitter.rate * self.q * (1 + (emitter.boost - 1) * b) * (emitter.mul or 1)
		if math.abs(product - emitter.cur) > 0.05 then
			emitter.cur = product
			emitter.e.Rate = product
		end
	end

	for _, orbit in ipairs(self.orbits) do
		orbit.ang += orbit.speed * dt * orbit.mul * (b + 1)
		for _, item in ipairs(orbit.list) do
			local angle = orbit.ang + item.ph
			local product = orbit.r * (1 + orbit.wob * math.sin(angle * 2 + item.ph))
			local sum = orbit.c
				+ (orbit.u * math.cos(angle) + orbit.w * math.sin(angle)) * product
				+ orbit.n * (math.sin(angle * orbit.lf + item.ph) * orbit.lift)
			item.a0.Position = sum + orbit.n * (orbit.width * 0.5)
			item.a1.Position = sum - orbit.n * (orbit.width * 0.5)
			if item.c0 then
				local difference = sum - (orbit.u * math.cos(angle) + orbit.w * math.sin(angle)) * 0.15
				item.c0.Position = difference + orbit.n * (orbit.coreW * 0.5)
				item.c1.Position = difference - orbit.n * (orbit.coreW * 0.5)
			end
		end
		local product = orbit.bright * (1 + orbit.boostB * b)
		if math.abs(product - orbit.curB) > 0.05 then
			orbit.curB = product
			for _, item in ipairs(orbit.list) do
				item.tr.Brightness = product
				if item.ctr then item.ctr.Brightness = product * 1.4 end
			end
		end
	end

	for _, infall in ipairs(self.infalls) do
		for _, item in ipairs(infall.list) do
			local k = item.k
			item.k += dt / item.per * infall.mul
			if item.k >= 1 then
				item.k -= 1
				item.ph = math.random() * (2 * math.pi)
			end
			local k2 = item.k
			local lerped = lerp(infall.rmax, infall.rmin, k2 ^ 0.7)
			local angle = item.ph + k2 * 5.5
			local sum = infall.c + (infall.u * math.cos(angle) + infall.w * math.sin(angle)) * lerped
			local product = infall.u:Cross(infall.w).Unit * (item.width * 0.5)
			item.a0.Position = sum + product
			item.a1.Position = sum - product
			if k2 < k then item.tr:Clear() end
		end
	end

	for _, arc in ipairs(self.arcsList) do
		for _, item in ipairs(arc.list) do
			if now >= item.next then
				item.next = now + 0.05 + math.random() * 0.12
				local want = math.random() < math.min(0.97, arc.chance * arc.mul + b * 0.7)
				self:setWant(item.rec, want)
				if want then
					item.beam.CurveSize0 = (math.random() - 0.5) * 2 * arc.curve
					item.beam.CurveSize1 = (math.random() - 0.5) * 2 * arc.curve
					local width0 = arc.width * (0.6 + 0.8 * math.random())
					item.beam.Width0 = width0
					item.beam.Width1 = width0 * (0.5 + math.random())
				end
			end
		end
	end

	for _, beam in ipairs(self.beams) do
		local brightness = beam.bright * (math.sin(now * 1.7 + beam.ph) * 0.25 + 0.75) * (beam.k or 1) * (b * 1.2 + 1)
		if math.abs(beam.beam.Brightness - brightness) > 0.05 then
			beam.beam.Brightness = brightness
		end
	end
end

function class:stepOneshots()
	local now = os.clock()
	for i = #self.oneshots, 1, -1 do
		local oneshot = self.oneshots[i]
		local progress = (now - oneshot.t0) / oneshot.dur
		if progress >= 1 then
			table.remove(self.oneshots, i)
			if oneshot.done then pcall(oneshot.done) end
		else
			local success, result = pcall(oneshot.step, progress)
			if not success then
				warn("[RiftAura] oneshot", result)
				table.remove(self.oneshots, i)
				if oneshot.done then pcall(oneshot.done) end
			end
		end
	end
end

local def = {}
RiftAura.DEF = def

local function envelope(p, p2, p3, p4)
	return function(p5)
		return hold(p5, p, p2, p3, p4)
	end
end

local function witnessEye(object)
	local anchor = object:anchor("body")
	local s = object.s

	local adornee = fxPart("Eye", Vector3.new(2.5 * s, 5.4 * s, 0.05), object.folder)
	object:mover(anchor, CFrame.new(V({ 0, -3.62, 27.9 })), adornee, true)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 1.8
	surfaceGui.CanvasSize = Vector2.new(250, 540)
	surfaceGui.ClipsDescendants = true
	surfaceGui.Adornee = adornee
	surfaceGui.Parent = adornee
	object:rec(surfaceGui, "en", true)
	surfaceGui.Brightness = 2.2
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromOffset(246, 246)
	imageLabel.Image = img.Iris
	imageLabel.Parent = surfaceGui
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel2.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel2.Size = UDim2.fromScale(0.5, 0.94)
	imageLabel2.Image = img.Pupil
	imageLabel2.Parent = imageLabel
	local imageLabel3 = Instance.new("ImageLabel")
	imageLabel3.BackgroundTransparency = 1
	imageLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel3.Position = UDim2.fromScale(0.36, 0.3)
	imageLabel3.Size = UDim2.fromScale(0.22, 0.22)
	imageLabel3.Image = img.Glow
	imageLabel3.ImageColor3 = v.WHITE
	imageLabel3.ImageTransparency = 0.15
	imageLabel3.Parent = imageLabel
	local lids = {}
	for i, v3 in ipairs({ true, false }) do
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = true
		frame.BorderSizePixel = 0
		frame.AnchorPoint = Vector2.new(0.5, if v3 then 0 else 1)
		frame.Position = UDim2.fromScale(0.5, if v3 then 0 else 1)
		frame.Size = UDim2.fromScale(1, 0)
		frame.ZIndex = 3
		frame.Parent = surfaceGui
		local frame2 = Instance.new("Frame")
		frame2.BackgroundColor3 = fromRGB(34, 24, 54)
		frame2.BorderSizePixel = 0
		frame2.ZIndex = 3
		frame2.AnchorPoint = Vector2.new(0, if v3 then 0 else 1)
		frame2.Position = UDim2.fromScale(0, if v3 then 0 else 1)
		frame2.Size = UDim2.fromOffset(250, 540)
		frame2.Parent = frame
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame2
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = if v3 then 90 else -90
		uiGradient.Color = CSQ(fromRGB(20, 14, 34), fromRGB(60, 40, 96))
		uiGradient.Parent = frame2
		local frame3 = Instance.new("Frame")
		frame3.BorderSizePixel = 0
		frame3.BackgroundColor3 = v.GM
		frame3.ZIndex = 4
		frame3.AnchorPoint = Vector2.new(0.5, if v3 then 1 else 0)
		frame3.Position = UDim2.fromScale(0.5, if v3 then 1 else 0)
		frame3.Size = UDim2.new(1, 0, 0, 7)
		frame3.Parent = frame
		lids[i] = { clip = frame, line = frame3 }
	end
	object.eye = { gui = surfaceGui, iris = imageLabel, pupil = imageLabel2, lids = lids, open = 1, pw = 0.5 }
end

local function witnessEyeStep(data, p, p2: number?)
	local eye = data.eye
	if not eye then return end

	local remainder = (p + data.seed * 9) % 9
	local open = 1 - hold(remainder, 7.2, 7.6, 8.2, 8.8)

	local value = math.sin(p * 1.3) * 0.08 + 0.42
	local v = math.sin(p * 0.7 + data.seed) * 0.05
	local v3 = math.sin(p * 0.53 + 1 + data.seed) * 0.07
	if p2 then
		local hold2 = hold(p2, 0.15, 0.5, 0.98, 1.06)
		open = math.min(open, 1 - hold2)
		if p2 > 0.98 then open = 1 end
		value = lerp(value, 1.05, hold(p2, 1, 1.28, 2.6, 3.4))
		v *= 1 - ramp(p2, 0.9, 1)
		v3 *= 1 - ramp(p2, 0.9, 1)
	end
	eye.open = open
	local yScale = (1 - open) * 0.5
	for _, lid in ipairs(eye.lids) do
		lid.clip.Size = UDim2.fromScale(1, yScale)

		local v4 = math.cos(math.pi * (0.5 - yScale)) ^ 0.7
		lid.line.Size = UDim2.new(v4 * 0.9, 0, 0, 7)
		lid.line.Visible = yScale > 0.01
	end
	eye.iris.Position = UDim2.fromScale(v + 0.5, v3 + 0.5)
	eye.pupil.Size = UDim2.fromScale(math.clamp(value, 0.1, 1.1), 0.94)
	eye.gui.Brightness = 2.2 * (1 + 1.2 * (data.B or 0))
end

local function witnessRunes(object)
	local disc = object:disc({
		bone = "body",
		at = { 0, -4.45, 27.9 },
		size = 16.5,
		img = "",
		bright = 2.6,
		spin = 7,
		sig = false,
	})
	disc.imgs[1].ImageTransparency = 1
	local scrollingFrame = disc.guis[1]
	scrollingFrame.CanvasSize = Vector2.new(512, 512)
	local img2 = disc.imgs[1]
	img2.Size = UDim2.fromScale(1, 1)
	local glyphs = {}
	for i = 1, 12 do
		local v3 = (i - 1) / 12 * (2 * math.pi)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(math.cos(v3) * 0.44 + 0.5, math.sin(v3) * 0.44 + 0.5)
		imageLabel.Size = UDim2.fromScale(0.1, 0.1)
		imageLabel.Rotation = math.deg(v3) + 90
		imageLabel.Image = img.Runes
		imageLabel.ImageRectSize = Vector2.new(128, 128)
		imageLabel.ImageRectOffset = Vector2.new((i - 1) % 4 * 128, math.floor((i - 1) / 4) % 4 * 128)
		imageLabel.ImageColor3 = v.GP
		imageLabel.Parent = img2
		glyphs[i] = imageLabel
	end
	object.runeRing = { d = disc, glyphs = glyphs }
end

def.RiftHollowWitness = {
	key = { Special = 1.3, Hatch = 2 },
	boost = envelope(0.4, 1, 2.6, 3.6),
	build = function(object)
		object:spin("haloA", 14, 5)
		object:spin("haloB", -22, 5)
		object:spin("haloC", 34, 5)
		object:spin("shards", 9, 3)
		witnessEye(object)
		witnessRunes(object)
		object:light({
			bone = "body",
			at = { 0, -6.5, 27.9 },
			color = v.GM,
			bright = 1.1,
			range = 12,
			pulse = 0.25,
			period = 2.4,
			sig = true,
		})

		object:orbit({
			bone = "body",
			center = { 0, 1.4, 37.2 },
			axis = { 0, 1, 0.12 },
			radius = 9.6,
			width = 0.9,
			speed = 55,
			count = 2,
			life = 1.1,
			color = v.GV,
			color2 = v.GM,
			lift = 0.8,
		})
		for _, v3 in ipairs({
			{ "armU_L", { 9.1, -2, 35.6 } },
			{ "armU_R", { -9.1, -2, 35.6 } },
			{ "armL_L", { 9.3, -2.4, 23.8 } },
			{ "armL_R", { -9.3, -2.4, 23.8 } },
		}) do
			object:orbit({
				bone = v3[1],
				center = v3[2],
				axis = { 0.3, 0.2, 1 },
				radius = 2.1,
				width = 0.38,
				speed = 190,
				count = 1,
				life = 0.45,
				color = v.GP,
				color2 = v.GM,
				lift = 0.3,
			})
		end

		object:emitter({
			bone = "robe2", at = { 0, 0, 6 }, box = Vector3.new(8, 3, 7), preset = "smoke", color = CSQ(
				fromRGB(70, 40, 150),
				fromRGB(40, 22, 96),
				fromRGB(20, 12, 50)
			),
			size = NS(0, 2.5, 0.5, 5.5, 1, 8), life = { 3, 4.2 }, speed = { 0.2, 0.8 }, accel = Vector3.new(0, -1.4, 0), rate = 7, boost = 2,
		})
		object:emitter({
			bone = "robe2", at = { 0, 0, 7 }, box = Vector3.new(7, 4, 6), preset = "stars", color = v.GS, color2 = v.GP,
			size = { 0.3, 0.7 }, life = { 2, 3 }, speed = { 0.2, 0.6 },
			accel = Vector3.new(0, -0.9, 0),
			rate = 4,
			boost = 2,
		})

		object:emitter({
			bone = "body", at = { 0, 0, 24 }, box = Vector3.new(15, 20, 11), preset = "runes", color = v.GP, color2 = v.GM,
			size = { 1, 1.6 }, life = { 2.4, 3.2 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.35, 0), rate = 1.4, boost = 3,
		})
		object:neon("GV", 3.2, 0.45)
		object:neon("GP", 4.1, 0.5, 1)
		object:neon("GM", 2.4, 0.25, 2)
		object:neon("GW", 2.8, 0.2, 0.5)

		object:ringLine({
			bone = "body",
			center = { 0, -4.6, 27.9 },
			axis = { 0, 1, 0 },
			radius = 6.6,
			speed = 90,
			color = v.GW,
			color2 = v.GM,
			bright = 2.8,
			sig = true,
		})
		object:ringLine({
			bone = "body",
			center = { 0, -4.4, 27.9 },
			axis = { 0.45, 1, 0.2 },
			radius = 9,
			speed = -70,
			color = v.GP,
			color2 = v.GV,
		})
		object:ringLine({
			bone = "body",
			center = { 0, -4.2, 27.9 },
			axis = { -0.35, 1, -0.4 },
			radius = 11.2,
			speed = 55,
			width = 0.18,
			color = v.GM,
			color2 = v.GP,
		})
		object:billboard({
			bone = "body",
			at = { 0, -4.2, 27.9 },
			size = 12,
			img = img.Glow,
			color = v.GM,
			alpha = 0.55,
			bright = 1.6,
			sig = true,
		})
		object:emitter({
			bone = "body", at = { 0, -2, 28 }, box = Vector3.new(20, 20, 6), preset = "runes", color = v.GW, color2 = v.GM,
			size = { 1, 1.5 }, life = { 2.4, 3.4 }, speed = { 0.1, 0.3 }, accel = Vector3.new(0, 0.3, 0), rate = 1.6, boost = 3,
		})
		object:glints(config.RiftHollowWitness, {
			size = 3.2,
			color = Color3.fromRGB(240, 226, 255),
			speed = 1.4,
			bright = 3.5,
		})
		object:groundGlow(26, v.GV, 0.45, 1.3)
		object:emitter({
			bone = "robe2", at = { 0, 0, 6 }, box = Vector3.new(15, 6, 13), preset = "glowmist", color = CSQ(
				fromRGB(150, 80, 255),
				fromRGB(90, 40, 190),
				fromRGB(50, 20, 120)
			),
			size = NS(0, 3, 0.5, 7, 1, 10), life = { 2.8, 4 }, speed = { 0.3, 1 }, accel = Vector3.new(0, -0.5, 0), rate = 6, boost = 2,
		})
		object:aura({
			bone = "root",
			center = { 0, 0, 20 },
			axis = { 0.08, 0.1, 1 },
			radius = 12.5,
			width = 2.6,
			speed = 32,
			count = 3,
			life = 2.2,
			lift = 8,
			lf = 1,
			color = v.GV,
			color2 = v.GM,
			bright = 2.2,
		})
		object:aura({
			bone = "body",
			center = { 0, 1.4, 37.2 },
			axis = { 0.35, 1, 0.4 },
			radius = 12.5,
			width = 0.35,
			speed = -70,
			count = 2,
			life = 1.3,
			lift = 1.2,
			color = v.GP,
			color2 = v.GV,
			bright = 2.6,
		})
		object:aura({
			bone = "body",
			center = { 0, 0, 30 },
			axis = { -0.5, 0.2, 1 },
			radius = 13.5,
			width = 0.3,
			speed = 85,
			count = 2,
			life = 1,
			lift = 2,
			color = v.GM,
			color2 = v.GP,
			bright = 2.6,
		})
	end,
	step = function(data, p, _, p2)
		witnessEyeStep(data, p, p2)
		local runeRing = data.runeRing
		if runeRing then
			local b = data.B or 0
			runeRing.d.spinMul = 1 + 11 * b
			runeRing.d.b = 1 + 1.2 * b
			for i, glyph in ipairs(runeRing.glyphs) do
				local v = math.max(0, math.sin(p * 0.8 + i * 1.7)) ^ 2
				glyph.ImageTransparency = 1 - (math.max(v, b) * 0.7 + 0.3)
			end
		end
	end,
	events = {
		{
			at = 1,
			fn = function(object)
				object:burst({
					bone = "body",
					at = { 0, -4.2, 27.9 },
					count = 24,
					color = v.GW,
					color2 = v.GM,
					speed = { 4, 10 },
					size = { 0.3, 0.8 },
				})
				object:flash({ bone = "body", at = { 0, -6, 27.9 }, color = v.GM, bright = 4, range = 22, dur = 0.5 })
			end,
		},
		{
			at = 1.3,
			fn = function(object)
				object:shock({
					bone = "body",
					at = { 0, -4.3, 27.9 },
					from = 3,
					to = 46,
					dur = 0.8,
					color = v.GM,
					bright = 3.2,
				})
				object:shock({
					bone = "body",
					at = { 0, -4.5, 27.9 },
					from = 2,
					to = 30,
					dur = 0.6,
					color = v.GP,
					bright = 2.6,
					alpha = 0.2,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 1 },
					flat = true,
					from = 6,
					to = 40,
					dur = 0.9,
					color = v.GV,
					bright = 2.2,
					alpha = 0.3,
				})
				object:flash({ bone = "body", at = { 0, -7, 27.9 }, color = v.GM, bright = 6, range = 34, dur = 0.7 })
				object:burst({
					bone = "body",
					at = { 0, -4.2, 27.9 },
					count = 50,
					color = v.GW,
					color2 = v.GV,
					speed = { 10, 22 },
					size = { 0.4, 1.1 },
				})
			end,
		},
	},
}

local list = {
	{ "wingT", { 2, 2.8, 36 }, { 4.8, 3.6, 43.2 }, { 6, 4, 50.6 } },
	{ "wingM", { 2.4, 3, 33.4 }, { 5.8, 3.8, 35.4 }, { 7.8, 4.2, 36.8 } },
	{ "wingB", { 1.7, 2.6, 29 }, { 3.8, 3.4, 24.2 }, { 5, 3.6, 18.6 } },
}
def.RiftStarvedSeraph = {
	key = { Special = 1.45, Hatch = 2 },
	boost = envelope(0.7, 1.4, 2.4, 3.6),
	build = function(object)
		local spin = object:spin("halo", 16, 1)
		if spin then spin.alignN = 8 end
		for _, item in ipairs(list) do
			for _, v3 in ipairs({ { "L", 1 }, { "R", -1 } }) do
				local function m(list)
					return { list[1] * v3[2], list[2], list[3] }
				end
				local boneA, text = item[1] .. "_" .. v3[1], item[1] .. "2_" .. v3[1]
				object:beam({
					boneA = boneA, atA = m(item[2]), boneB = text, atB = m(item[3]), texture = img.Ribbon, texSpeed = 0.55, texLen = 1, w0 = 2.4,
					w1 = 1.8,
					color = v.GW, color2 = v.GP, bright = 1.6, transp = NS(0, 0.55, 1, 0.45),
				})
				object:beam({
					boneA = text, atA = m(item[3]), boneB = text, atB = m(item[4]), texture = img.Ribbon, texSpeed = 0.55, texLen = 1, w0 = 1.8,
					w1 = 0.3,
					color = v.GP, color2 = v.GW, bright = 1.6, transp = NS(0, 0.45, 1, 0.7),
				})
				object:emitter({
					bone = text, at = m(item[4]), preset = "feathers", color = v.GW, color2 = v.FT, size = { 1.2, 2 },
					life = { 3, 4.5 },
					speed = { 0.4, 1.4 },
					accel = Vector3.new(0, -1.1, 0),
					rate = 0.45,
					boost = 6,
				})
			end
		end

		object.rays = {}
		local anchor = object:anchor("body")
		local attachment0 = object:att(anchor, CFrame.new(V({ 0, 4.6, 41 })), "RayC")
		for i = 1, 22 do
			local rayE = Instance.new("Attachment")
			rayE.Name = "RayE"
			rayE.Parent = anchor.part
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment0
			beam.Attachment1 = rayE
			beam.FaceCamera = true
			beam.Segments = 1
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 1
			beam.Color = CSQ(v.GP, v.GW)
			beam.Transparency = NS(0, 1, 0.12, 0.6, 0.6, 0.8, 1, 1)
			beam.Width0 = 1.2 * object.s
			beam.Width1 = 0.12 * object.s
			beam.Parent = attachment0
			object:rec(beam, "en", false)
			table.insert(object.rays, {
				beam = beam,
				att = rayE,
				th = (i - 1) / 22 * (2 * math.pi),
				L = (i % 2 == 0 and 14 or 21) + math.random() * 4,
			})
		end
		object.rayC = object:toLocal(anchor, CFrame.new(V({ 0, 4.6, 41 }))).Position
		object.rayU = object:dirLocal(anchor, Vector3.xAxis)
		object.rayW = object:dirLocal(anchor, Vector3.yAxis)
		object:billboard({
			bone = "body",
			at = { 0, 5, 41 },
			size = 24,
			img = img.Glow,
			color = v.GV,
			alpha = 0.82,
			bright = 1,
			sig = true,
		})
		object:light({
			bone = "body",
			at = { 0, 1.6, 45.6 },
			color = v.GP,
			bright = 1,
			range = 16,
			pulse = 0.2,
			period = 3,
			sig = true,
		})
		object:neon("GM", 2.2, 0.55)
		object:neon("GW", 3, 0.3, 1)
		object:neon("GP", 3.8, 0.4, 2)
		object:neon("GV", 2.7, 0.35, 0.7)
		object:emitter({
			bone = "body", at = { 0, 0, 30 }, box = Vector3.new(16, 30, 8), preset = "stars", color = v.GW, color2 = v.GP,
			size = { 0.3, 0.7 },
			life = { 2, 3 }, speed = { 0.1, 0.4 },
			accel = Vector3.new(0, 0.3, 0),
			rate = 3,
			boost = 3,
		})

		object:emitter({
			bone = "body", at = { 0, 3, 36 }, box = Vector3.new(34, 34, 12), preset = "feathers", color = v.WHITE, color2 = v.GP,
			size = { 1.4, 2.4 }, life = { 5, 7 },
			speed = { 0.1, 0.4 }, accel = Vector3.new(0, -0.35, 0), rate = 2.4, boost = 3,
		})
		object:ringLine({
			bone = "halo",
			center = { 0, 1, 45.6 },
			axis = { 0, 1, 0 },
			radius = 10.4,
			speed = 40,
			width = 0.25,
			color = v.WHITE,
			color2 = v.GP,
			bright = 2.6,
			sig = true,
		})
		object:glints(config.RiftStarvedSeraph, { size = 3.4, color = v.WHITE, speed = 1.2, bright = 3.5 })
		object:groundGlow(24, v.GP, 0.4, 1.4)
		object:emitter({
			bone = "body", at = { 0, 2, 34 }, box = Vector3.new(28, 30, 10), preset = "feathers", color = v.GW, color2 = v.FT,
			size = { 1.2, 2 }, life = { 4, 6 },
			speed = { 0.1, 0.5 }, accel = Vector3.new(0, -0.5, 0), rate = 1.2, boost = 3,
		})
		object:emitter({
			bone = "lower2", at = { 0, 0, 6 }, box = Vector3.new(10, 5, 10), preset = "glowmist", color = CSQ(
				fromRGB(240, 225, 255),
				fromRGB(190, 150, 255),
				fromRGB(120, 80, 220)
			),
			size = NS(0, 2.5, 0.5, 6, 1, 9), life = { 2.5, 3.5 }, speed = { 0.3, 0.9 }, accel = Vector3.new(0, -0.4, 0), rate = 4, boost = 2,
		})
		object:billboard({
			bone = "body",
			at = { 0, 4, 40 },
			size = 40,
			img = img.Glow,
			color = v.GP,
			alpha = 0.86,
			bright = 0.9,
			sig = true,
		})
		for _, ray in ipairs(object.rays or {}) do
			ray.L *= 1.35
		end
	end,
	step = function(data, p, _, p2)
		local b = data.B or 0
		local halo = data.spinByName.halo
		if halo then
			halo.align = if p2 then hold(p2, 0.8, 1.35, 2.4, 3.2) else 0
		end
		if data.tier == "full" and data.rays then
			local v = p * math.rad(6)
			for i, ray in ipairs(data.rays) do
				local angle = ray.th + v
				local product = ray.L * (math.sin(p * 1.3 + i) * 0.12 + 1) * (1 + 0.8 * b) * data.s
				ray.att.Position = data.rayC + (data.rayU * math.cos(angle) + data.rayW * math.sin(angle)) * product
				ray.beam.Brightness = 1 * (1 + 1.6 * b)
			end
		end
	end,
	events = {
		{
			at = 0.9,
			fn = function(object)
				object:burst({
					bone = "body",
					at = { 0, 2, 40 },
					preset = "feathers",
					count = 18,
					color = v.GW,
					color2 = v.FT,
					speed = { 3, 8 },
					size = { 1.2, 2 },
					life = { 1.5, 2.5 },
					accel = Vector3.new(0, -2, 0),
				})
			end,
		},
		{
			at = 1.45,
			fn = function(object)
				object:shock({
					bone = "body",
					at = { 0, -3, 38 },
					from = 4,
					to = 54,
					dur = 0.85,
					color = v.GW,
					bright = 3,
				})
				object:shock({
					bone = "body",
					at = { 0, -3.2, 38 },
					from = 3,
					to = 36,
					dur = 0.65,
					color = v.GV,
					bright = 2.6,
					alpha = 0.15,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 1 },
					flat = true,
					from = 6,
					to = 42,
					dur = 0.9,
					color = v.GP,
					bright = 2,
					alpha = 0.3,
				})
				object:flash({ bone = "body", at = { 0, -6, 40 }, color = v.GW, bright = 7, range = 40, dur = 0.7 })
				object:burst({
					bone = "body",
					at = { 0, -2, 40 },
					count = 60,
					color = v.GW,
					color2 = v.GV,
					speed = { 12, 26 },
					size = { 0.5, 1.2 },
				})
				object:burst({
					bone = "body",
					at = { 0, 2, 40 },
					preset = "feathers",
					count = 26,
					color = v.GW,
					color2 = v.FT,
					speed = { 8, 16 },
					size = { 1.2, 2.2 },
					life = { 1.5, 2.6 },
					accel = Vector3.new(0, -3, 0),
				})
			end,
		},
	},
}

local list2 = {
	{ "armUf", { 2.6, -3.4, 57 }, 10.2, -32, 84 },
	{ "armMf", { 2.4, -3.6, 31 }, 10.8, -54, 54 },
	{ "armLf", { 4.6, -3.6, 20 }, 8.2, -72, 6 },
}
local function arcCF(list, p, p2: number, p3: number): CFrame
	local angle = math.rad(if p3 > 0 then p2 else 180 - p2)
	local position = V({ list[1] * p3 + p * math.cos(angle), list[2] - 1, list[3] + p * math.sin(angle) })
	local product = V({ -math.sin(angle), 0, math.cos(angle) }) * (p3 > 0 and 1 or -1)
	return CFrame.fromMatrix(position, product, Vector3.zAxis:Cross(product).Unit)
end
def.RiftHexboundExecutioner = {
	key = { Special = 2.4, Hatch = 2.45 },
	boost = envelope(0.6, 1.2, 2.5, 3.6),
	build = function(object)
		object:spin("halo", 10, 3)
		object:spin("core", 80, 6)
		object:disc({
			bone = "body",
			at = { 0, -4.9, 38.2 },
			size = 5.4,
			img = img.GalaxyB,
			bright = 2.2,
			spin = 70,
			alpha = 0.15,
			sig = true,
		})
		object:disc({
			bone = "body",
			at = { 0, -5, 38.2 },
			size = 5,
			img = img.Swirl,
			color = v.GM,
			bright = 2.6,
			spin = -130,
			sig = true,
		})
		object:light({
			bone = "body",
			at = { 0, -7.5, 38.2 },
			color = v.GM,
			bright = 1.2,
			range = 11,
			pulse = 0.3,
			period = 1.6,
			sig = true,
		})

		for _, item in ipairs(list2) do
			for _, v3 in ipairs({ { "L", 1 }, { "R", -1 } }) do
				local text = item[1] .. "_" .. v3[1]
				local entry, entry2 = item[4], item[5]
				local midpoint = (entry + entry2) / 2
				for _, v4 in ipairs({ { entry, midpoint }, { midpoint, entry2 } }) do
					local v5 = math.rad(math.abs(v4[2] - v4[1]))
					local curve = math.tan(v5 / 4) * (4 / 3) * item[3]
					local cfA = arcCF(item[2], item[3], v4[1], v3[2])
					local cfB = arcCF(item[2], item[3], v4[2], v3[2])
					object:beam({
						boneA = text, cfA = cfA, boneB = text, cfB = cfB, texture = img.Ribbon, texSpeed = 1.2, texLen = 2, w0 = 0.7, w1 = 0.7,
						curve0 = curve, curve1 = curve, faceCamera = true, segments = 14,
						color = v.GM, color2 = v.GW, bright = 2.4, transp = NS(0, 0.3, 1, 0.3),
					})
				end
				local position = arcCF(item[2], item[3], entry2, v3[2]).Position
				object:emitter({
					bone = text,
					at = { -position.X, position.Z, position.Y },
					preset = "sparks",
					color = v.GW,
					color2 = v.GM,
					size = { 0.25, 0.6 },
					life = { 0.4, 0.8 },
					speed = { 1, 3 },
					rate = 3,
					boost = 4,
				})
			end
		end

		object:arcs({
			width = 0.9,
			chance = 0.22,
			curve = 2.5,
			pairs = {
				{ "armU_L", { 7.4, -0.6, 44 }, "body", { 0, -4.6, 38.2 } },
				{ "armU_R", { -7.4, -0.6, 44 }, "body", { 0, -4.6, 38.2 } },
				{ "armU_L", { 7.6, -1, 44.6 }, "armU_R", { -7.6, -1, 44.6 } },
				{ "halo", { 6.8, 3.2, 54 }, "horn_L", { 4, 1.4, 57.6 } },
				{ "halo", { -6.8, 3.2, 54 }, "horn_R", { -4, 1.4, 57.6 } },
				{ "body", { 0, -4.6, 36 }, "hips", { 0, -2.4, 27 } },
			},
		})

		object:satellites({
			bone = "body", center = { 0, 0, 41 }, axis = { 0.15, 0.25, 1 }, radius = 11.5, rjit = 2, count = 8, speed = 32, both = true, bob = 1.2,
			hjit = 6,
			sizes = { Vector3.new(0.5, 1.3, 0.5), Vector3.new(0.4, 0.9, 0.4), Vector3.new(0.6, 1.6, 0.35) },
			colors = { v.GV, v.GM, v.GP },
		})
		object:emitter({
			bone = "body", at = { 0, 0, 38 }, box = Vector3.new(12, 30, 8), preset = "mist", color = CSQ(fromRGB(40, 20, 84), fromRGB(24, 12, 54)),
			size = NS(0, 4, 1, 9), life = { 3, 4 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.35, 0), rate = 2.4, boost = 2.5,
		})
		object:emitter({
			bone = "body", at = { 0, 0, 40 }, box = Vector3.new(16, 32, 10), preset = "stars", color = v.GM, color2 = v.GV,
			size = { 0.25, 0.6 },
			life = { 1.5, 2.5 }, speed = { 0.2, 0.5 }, rate = 2.5, boost = 3,
		})
		object:neon("GP", 1.8, 0.7)
		object:neon("GV", 3, 0.4, 1)
		object:neon("GM", 1.3, 0.35, 2)
		object:neon("GW", 2.2, 0.25, 0.4)

		object.crescents = {}
		for i = 1, 4 do
			local disc = object:disc({
				bone = "body",
				at = { 0, 0, 44 },
				size = 11,
				img = img.Crescent,
				color = v.GM,
				bright = 3,
				alpha = 1,
				sig = false,
				faces = { "Front", "Back" },
			})
			for _, rec in ipairs(object.recs) do
				if rec.inst == disc.part or rec.inst.Parent == disc.part then
					rec.want = false
					object:applyRec(rec)
				end
			end
			local attachment = Instance.new("Attachment")
			attachment.Parent = disc.part
			table.insert(object.crescents, { d = disc, att = attachment, ph = (i - 1) / 4 * (2 * math.pi) })
		end
		object.links = {}
		for i = 1, 4 do
			local att = object.crescents[i].att
			local att2 = object.crescents[i % 4 + 1].att
			local beam = Instance.new("Beam")
			beam.Attachment0 = att
			beam.Attachment1 = att2
			beam.Texture = img.Lightning
			beam.TextureMode = Enum.TextureMode.Stretch
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 3
			beam.FaceCamera = true
			beam.Segments = 12
			beam.Color = CSQ(v.GW, v.GM)
			beam.Width0 = 2.2 * object.s
			beam.Width1 = 2.2 * object.s
			beam.Parent = att
			local rec = object:rec(beam, "en", false)
			rec.want = false
			object:applyRec(rec)
			table.insert(object.links, { beam = beam, rec = rec, next = 0 })
		end

		for _, item in ipairs(list2) do
			for _, v3 in ipairs({ { "L", 1 }, { "R", -1 } }) do
				local text = item[1] .. "_" .. v3[1]
				local entry, entry2 = item[4], item[5]
				local midpoint = (entry + entry2) / 2
				for _, v4 in ipairs({ { entry, midpoint }, { midpoint, entry2 } }) do
					local v5 = math.rad(math.abs(v4[2] - v4[1]))
					local curve = math.tan(v5 / 4) * (4 / 3) * (item[3] + 0.6)
					object:beam({
						boneA = text, cfA = arcCF(item[2], item[3] + 0.6, v4[1], v3[2]) * CFrame.new(0, 0, -0.5), boneB = text, cfB = arcCF(item[2], item[3] + 0.6, v4[2], v3[2])
							* CFrame.new(0, 0, -0.5),
						texture = img.Band, texSpeed = 3, texLen = 1, w0 = 0.35, w1 = 0.35, curve0 = curve, curve1 = curve, segments = 14,
						color = v.WHITE, color2 = Color3.fromRGB(230, 200, 255), bright = 3.2, transp = NS(0, 0.1, 1, 0.1),
					})
				end
			end
		end
		object:emitter({
			bone = "body", at = { 0, 0, 40 }, box = Vector3.new(24, 30, 12), preset = "runes", color = v.GM, color2 = Color3.fromRGB(150, 40, 255),
			size = { 1, 1.8 }, life = { 1.2, 2 }, speed = { 0.3, 1 }, rate = 4, boost = 3,
		})
		object:disc({
			bone = "root",
			at = { 0, 0, 0.5 },
			flat = true,
			faces = { "Top" },
			size = 30,
			img = img.Crack,
			color = v.GM,
			alpha = 0.35,
			bright = 2.2,
			spin = 0,
			sig = true,
		})
		object:glints(config.RiftHexboundExecutioner, {
			size = 3.8,
			color = v.WHITE,
			speed = 2.6,
			pow = 10,
			unstable = true,
			bright = 4,
		})
		object:groundGlow(26, fromRGB(150, 40, 200), 0.45, 1.2)
		object:aura({
			bone = "body",
			center = { 0, 0, 38 },
			axis = { 0.06, 0.08, 1 },
			radius = 10,
			width = 1.2,
			speed = 70,
			count = 2,
			life = 1.2,
			lift = 10,
			lf = 1,
			color = fromRGB(120, 40, 220),
			color2 = fromRGB(40, 10, 90),
			bright = 1.8,
			core = false,
		})
		object:arcs({
			width = 1.6,
			chance = 0.48,
			curve = 3.5,
			pairs = {
				{ "armUf_L", { 3.7, -3.4, 66 }, "armUf_R", { -3.7, -3.4, 66 } },
				{ "armUf_L", { 11.3, -3.4, 52 }, "armMf_L", { 13.2, -3.6, 31 } },
				{ "armUf_R", { -11.3, -3.4, 52 }, "armMf_R", { -13.2, -3.6, 31 } },
				{ "armMf_L", { 8.7, -3.6, 22.3 }, "armLf_L", { 12.7, -3.6, 20.9 } },
				{ "armMf_R", { -8.7, -3.6, 22.3 }, "armLf_R", { -12.7, -3.6, 20.9 } },
			},
		})
		for _, v3 in ipairs({
			{ "armUf_L", { 3.7, -3.4, 67 } },
			{ "armUf_R", { -3.7, -3.4, 67 } },
			{ "armMf_L", { 13.2, -3.6, 31 } },
			{ "armMf_R", { -13.2, -3.6, 31 } },
		}) do
			local anchor = object:anchor(v3[1])
			local attachment0 = object:att(anchor, CFrame.new(V(v3[2]) + Vector3.new(0, 0.9, 0)), "BT0")
			local attachment1 = object:att(anchor, CFrame.new(V(v3[2]) - Vector3.new(0, 0.9, 0)), "BT1")
			local trail = makeTrail(anchor.part, attachment0, attachment1, {
				life = 0.7,
				color = v.GM,
				color2 = fromRGB(90, 30, 180),
				bright = 2.5,
			})
			object:rec(trail, "trail", false)
		end
		object:emitter({
			bone = "root", at = { 0, 0, 3 }, box = Vector3.new(14, 4, 12), preset = "glowmist", color = CSQ(
				fromRGB(120, 40, 200),
				fromRGB(60, 20, 120),
				fromRGB(30, 10, 60)
			),
			size = NS(0, 3, 0.5, 7, 1, 10), life = { 2.5, 3.5 }, speed = { 0.2, 0.7 },
			rate = 3.5,
			boost = 2,
		})
	end,
	step = function(object, p: number, p2, p3: number?)
		local was = p3 ~= nil and p3 > 0.65 and p3 < 2.75

		for i, crescent in ipairs(object.crescents or {}) do
			if crescent.was ~= was then
				crescent.was = was
				for _, rec in ipairs(object.recs) do
					if rec.inst == crescent.d.part or rec.inst.Parent == crescent.d.part then
						object:setWant(rec, was)
					end
				end
			end
			if was then
				local ramp2 = ramp(p3, 0.65, 1)
				local alpha = ramp(p3, 2.12, 2.36)
				local lerped = lerp(0.6, 7.5, ramp(p3, 0.9, 2.1))

				crescent.ang = (crescent.ang or crescent.ph) + lerped * p2
				local lerped2 = lerp(4, 12.5, ramp(p3, 0.65, 1.1))
				local vector3 = Vector3.new(
					math.cos(crescent.ang) * lerped2,
					math.sin(crescent.ang * 2 + i) * 2.5 + 44,
					math.sin(crescent.ang) * lerped2
				)
				local vector3_2 = Vector3.new(0, lerp(52, 30, ramp(p3, 2.2, 2.42)), -13)
				local position = vector3:Lerp(vector3_2, alpha)
				local cframe
				if alpha > 0.5 then
					cframe = CFrame.Angles(0, 0, math.rad(90 * (i - 2.5)))
				else
					cframe = CFrame.lookAt(Vector3.zero, Vector3.new(math.cos(crescent.ang), 0, math.sin(crescent.ang)))
				end
				crescent.d.mover.off = object:toLocal(object.anchors.body, CFrame.new(position) * cframe.Rotation)
				local product = ramp2 * (1 - ramp(p3, 2.42, 2.7))
				for _, img in ipairs(crescent.d.imgs) do
					img.ImageTransparency = 1 - product
				end
				crescent.d.b = 1 + alpha
			end
		end
		for _, link in ipairs(object.links or {}) do
			local v = was and p3 > 1.2 and p3 < 2.3 and math.random() < 0.8
			if link.next <= p then
				link.next = p + 0.06 + math.random() * 0.08
				object:setWant(link.rec, v)
				link.beam.CurveSize0 = (math.random() - 0.5) * 6 * object.s
				link.beam.CurveSize1 = (math.random() - 0.5) * 6 * object.s
			end
		end
	end,
	events = {
		{
			at = 0.7,
			fn = function(object)
				object:burst({
					bone = "body",
					at = { 0, -4.6, 38.2 },
					count = 30,
					color = v.GW,
					color2 = v.GM,
					speed = { 5, 12 },
				})
			end,
		},
		{
			at = 2.4,
			fn = function(object)
				object:shock({
					bone = "root",
					at = { 0, -10, 1 },
					flat = true,
					from = 4,
					to = 44,
					dur = 0.8,
					color = v.GM,
					bright = 3,
					alpha = 0.1,
				})
				object:shock({
					bone = "root",
					at = { 0, -12, 26 },
					from = 3,
					to = 34,
					dur = 0.55,
					color = v.GW,
					bright = 3,
					img = img.Crescent,
				})
				object:flash({ bone = "root", at = { 0, -12, 20 }, color = v.GM, bright = 7, range = 40, dur = 0.6 })
				object:burst({
					bone = "root",
					at = { 0, -12, 18 },
					count = 60,
					color = v.GW,
					color2 = v.GM,
					speed = { 12, 26 },
					size = { 0.5, 1.2 },
				})
			end,
		},
	},
}

local list3 = { 0, -4.95, 36 }
def.RiftEclipseLeviathan = {
	key = { Special = 1.95, Hatch = 2 },
	boost = envelope(0.3, 1.3, 2.4, 3.8),
	build = function(object)
		object:spin("core", 30, 5)
		local anchor = object:anchor("body")
		local s = object.s
		local part = fxPart("Void", Vector3.new(8, 8, 8) * s, object.folder)
		part.Shape = Enum.PartType.Ball
		part.Material = Enum.Material.Neon
		part.Color = v.BLACK
		part.Transparency = 0
		object.void = { part = part, base = part.Size, mover = object:mover(anchor, CFrame.new(V(list3)), part, true) }
		local cframe = CFrame.Angles(math.rad(-22), 0, math.rad(9))
		object.accretion = object:disc({
			bone = "body",
			at = list3,
			rot = cframe,
			flat = true,
			size = 23,
			img = img.Accretion,
			bright = 3.2,
			spin = 34,
			sig = true,
		})
		object.photon = object:billboard({
			bone = "body",
			at = list3,
			size = 17.2,
			img = img.PhotonRing,
			bright = 2.2,
			spin = 3,
			sig = true,
		})
		object.swirl = object:disc({
			bone = "body",
			at = { 0, -9.05, 36 },
			size = 7.4,
			img = img.Swirl,
			color = v.GV,
			bright = 1.5,
			spin = -55,
			sig = true,
		})
		object.infallRec = object:infall({
			bone = "body",
			center = list3,
			rot = cframe,
			rmax = 15,
			rmin = 4.1,
			count = 14,
			period = 2.4,
			width = 0.28,
			life = 0.3,
			color = v.GW,
			color2 = v.GM,
		})
		object:light({
			bone = "body",
			at = { 0, -10, 36 },
			color = v.GM,
			bright = 1.2,
			range = 14,
			pulse = 0.25,
			period = 2.8,
			sig = true,
		})

		object.orbArcs = {}
		local position = object:toLocal(anchor, CFrame.new(V({ 0, -5.6, 36 }))).Position
		local orbU = object:dirLocal(anchor, Vector3.xAxis)
		local orbW = object:dirLocal(anchor, Vector3.yAxis)
		object.orbC = position
		object.orbU = orbU
		object.orbW = orbW
		for i = 1, 3 do
			local attachment = Instance.new("Attachment")
			attachment.Parent = anchor.part
			local attachment2 = Instance.new("Attachment")
			attachment2.Parent = anchor.part
			local beam = Instance.new("Beam")
			beam.Attachment0 = attachment
			beam.Attachment1 = attachment2
			beam.Texture = img.Lightning
			beam.TextureMode = Enum.TextureMode.Stretch
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 3
			beam.FaceCamera = true
			beam.Segments = 10
			beam.Color = CSQ(v.GW, v.GV)
			beam.Width0 = 0.7 * s
			beam.Width1 = 0.7 * s
			beam.Parent = attachment
			local rec = object:rec(beam, "en", false)
			rec.want = false
			object:applyRec(rec)
			table.insert(object.orbArcs, {
				a0 = attachment,
				a1 = attachment2,
				beam = beam,
				rec = rec,
				ph = (i - 1) / 3 * (2 * math.pi),
				next = 0,
			})
		end

		for _, v3 in ipairs({ { "L", 1 }, { "R", -1 } }) do
			local at = { 8.7 * v3[2], 0.6, 37.2 }
			object:emitter({
				bone = "wing_" .. v3[1], at = at, box = Vector3.new(9, 18, 0.6), preset = "stars", color = v.GS, color2 = v.GC,
				size = { 0.35, 0.8 },
				life = { 1.2, 2.6 }, speed = { 0, 0 }, locked = true, rate = 7, boost = 2,
			})
			object:emitter({
				bone = "wing_" .. v3[1], at = at, box = Vector3.new(8, 16, 0.6), preset = "constellation", color = v.GS, color2 = v.GP,
				size = { 3, 4.5 },
				life = { 2.5, 3.5 }, speed = { 0, 0 },
				locked = true,
				rate = 0.5,
				boost = 2,
			})
		end

		for i = 0, 4 do
			local bone = object.bones["tail" .. i .. "c"]
			if bone then
				local at = ({
					{ 9, -2.2, 3 },
					{ -8.6, -1.2, 2.6 },
					{ 1.6, 7.4, 2.4 },
					{ 4.6, -5.2, 3.6 },
					{ -7.4, 6.6, 5.4 },
				})[i + 1]
				local anchor2 = object:anchor("tail" .. i .. "c")
				local attachment0 = object:att(anchor2, CFrame.new(V(at) + Vector3.new(0, 0.35, 0)), "T0")
				local attachment1 = object:att(anchor2, CFrame.new(V(at) - Vector3.new(0, 0.35, 0)), "T1")
				local trail = makeTrail(anchor2.part, attachment0, attachment1, {
					life = 1.1,
					color = v.GV,
					color2 = v.GM,
					bright = 2,
				})
				object:rec(trail, "trail", false)
				object:emitter({
					bone = "tail" .. i .. "c", at = at, preset = "stars", color = v.GS, color2 = v.GP,
					size = { 0.3, 0.6 }, life = { 1.2, 2 },
					speed = { 0.2, 0.6 },
					accel = Vector3.new(0, -0.6, 0),
					rate = 1.6,
					boost = 2,
				})
			end
		end

		object:neon("GV", 3.4, 0.4)
		object:neon("GP", 2.6, 0.45, 1)
		object:neon("GS", 2, 0.5, 2)
		object:neon("GW", 3, 0.2, 0.3)
		object:neon("GM", 2.3, 0.3, 1.4)

		local upVector = CFrame.Angles(math.rad(-22), 0, math.rad(9)).UpVector
		object:ringLine({
			bone = "body",
			center = list3,
			axis = { -upVector.X, upVector.Z, upVector.Y },
			radius = 8,
			speed = 150,
			width = 0.3,
			color = v.WHITE,
			color2 = v.GM,
			bright = 3,
			sig = true,
		})
		object:ringLine({
			bone = "body",
			center = list3,
			axis = { 0.45, -0.3, 1 },
			radius = 10.5,
			speed = -110,
			width = 0.22,
			color = v.GW,
			color2 = v.GV,
		})
		object:ringLine({
			bone = "body",
			center = list3,
			axis = { -0.5, -0.25, 1 },
			radius = 13,
			speed = 80,
			width = 0.2,
			color = v.GP,
			color2 = v.GV,
		})
		object:ringLine({
			bone = "body",
			center = list3,
			axis = { 0, 1, 0 },
			radius = 6.2,
			speed = -200,
			width = 0.25,
			color = v.WHITE,
			color2 = v.GW,
			bright = 3.2,
			sig = true,
		})
		object:disc({
			bone = "root",
			at = { 0, 0, 0.5 },
			flat = true,
			faces = { "Top" },
			size = 28,
			img = img.Swirl,
			color = v.GV,
			alpha = 0.2,
			bright = 2,
			spin = -40,
			sig = true,
		})
		object:glints(config.RiftEclipseLeviathan, {
			size = 3.8,
			color = v.WHITE,
			speed = 2.2,
			pow = 12,
			unstable = true,
			bright = 4,
		})
		object:groundGlow(24, v.GV, 0.5, 1.2)
		local upVector2 = CFrame.Angles(math.rad(-22), 0, math.rad(9)).UpVector
		object:aura({
			bone = "body",
			center = list3,
			axis = { -upVector2.X, upVector2.Z, upVector2.Y },
			radius = 11.5,
			width = 1.6,
			speed = 95,
			count = 3,
			life = 0.9,
			lift = 0.6,
			color = v.GW,
			color2 = v.GV,
			bright = 2.8,
			boostB = 1.5,
		})
		object:disc({
			bone = "body",
			at = { 0, -5.4, 36 },
			size = 27,
			img = img.Shockwave,
			color = v.GV,
			alpha = 0.72,
			bright = 1.4,
			spin = -14,
			sig = true,
		})
		object:emitter({
			bone = "body", at = { 0, 0, 22 }, box = Vector3.new(16, 18, 10), preset = "glowmist", color = CSQ(
				fromRGB(130, 70, 255),
				fromRGB(80, 40, 180),
				fromRGB(40, 20, 100)
			),
			size = NS(0, 2.5, 0.5, 6, 1, 9), life = { 3, 4 }, speed = { 0.2, 0.6 }, accel = Vector3.new(0, -2, 0), rate = 4, boost = 2,
		})
		object:emitter({
			bone = "body", at = { 0, 0, 24 }, box = Vector3.new(18, 22, 10), preset = "stars", color = v.GS, color2 = v.GC,
			size = { 0.3, 0.7 }, life = { 2, 3 },
			speed = { 0.2, 0.5 },
			accel = Vector3.new(0, -2.5, 0),
			rate = 5,
			boost = 2,
		})
	end,
	step = function(object, p: number, _, p2: number?)
		local v, v3, mul = 1, 1, 1
		if p2 then
			local ramp2 = ramp(p2, 0.3, 1.4)
			local ramp3 = ramp(p2, 1.45, 1.78)
			if p2 < 1.95 then
				v = (1 + 0.55 * ramp2) * (1 - 0.72 * ramp3)
			else
				v = lerp(0.43, 1, outBack(ramp(p2, 1.95, 2.35)))
			end

			v3 = v
			mul = 1 + 5 * ramp2 * (1 - ramp(p2, 1.8, 2))
			if object.accretion then
				object.accretion.spinMul = 1 + 6 * ramp2 * (1 - ramp(p2, 1.95, 2.6))
				object.accretion.b = 1 + ramp2
			end
		elseif object.accretion then
			object.accretion.spinMul = 1
			object.accretion.b = 1
		end
		local void = object.void
		if void then
			local size = void.base * v
			if (void.part.Size - size).Magnitude > 0.01 then void.part.Size = size end
		end
		if object.accretion then
			local accretion = object.accretion
			local vector3 = Vector3.new(accretion.size.X * v3, accretion.size.Y, accretion.size.Z * v3)
			if (accretion.part.Size - vector3).Magnitude > 0.01 then
				accretion.part.Size = vector3
			end
		end
		if object.photon then
			object.photon.k = v
			object.photon.b = 1 + 0.8 * (object.B or 0) + math.sin(p * 3.1) * 0.12
		end
		if object.infallRec then object.infallRec.mul = mul end
		if object.tier == "full" then
			for _, orbArc in ipairs(object.orbArcs or {}) do
				local angle = orbArc.ph + p * math.rad(40) * (1 + 2 * (object.B or 0))
				local product = 6.2 * object.s * v
				local function at(angle)
					return object.orbC + (object.orbU * math.cos(angle) + object.orbW * math.sin(angle)) * product
				end
				orbArc.a0.Position = at(angle)
				orbArc.a1.Position = at(angle + math.rad(55))
				if orbArc.next <= p then
					orbArc.next = p + 0.05 + math.random() * 0.1
					object:setWant(orbArc.rec, math.random() < 0.45 + 0.5 * (object.B or 0))
					orbArc.beam.CurveSize0 = (math.random() - 0.2) * 3 * object.s
					orbArc.beam.CurveSize1 = -(math.random() - 0.2) * 3 * object.s
				end
			end
		end
	end,
	events = {
		{
			at = 1.78,
			fn = function(object)
				object:flash({ bone = "body", at = { 0, -9, 36 }, color = v.GW, bright = 5, range = 20, dur = 0.25 })
			end,
		},
		{
			at = 1.95,
			fn = function(object)
				object:shock({
					bone = "body",
					at = list3,
					flat = true,
					rot = CFrame.Angles(math.rad(-22), 0, 0),
					from = 6,
					to = 64,
					dur = 0.95,
					color = v.GV,
					bright = 2.6,
					alpha = 0.1,
				})
				object:shock({
					bone = "body",
					at = { 0, -9.5, 36 },
					from = 8,
					to = 56,
					dur = 0.8,
					color = v.GW,
					bright = 2.4,
					alpha = 0.35,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 1 },
					flat = true,
					from = 6,
					to = 44,
					dur = 0.9,
					color = v.GM,
					bright = 2,
					alpha = 0.3,
				})
				object:flash({ bone = "body", at = { 0, -10, 36 }, color = v.GW, bright = 8, range = 46, dur = 0.8 })
				object:burst({
					bone = "body",
					at = { 0, -6, 36 },
					count = 70,
					color = v.GW,
					color2 = v.GV,
					speed = { 12, 28 },
					size = { 0.5, 1.2 },
				})
			end,
		},
	},
}

def.RiftAbyssalSovereign = {
	key = { Special = 2.4, Hatch = 2.4 },
	boost = envelope(0.6, 2, 2.8, 4.2),
	build = function(object)
		local spin = object:spin("ring", 16, 1)
		if spin then spin.alignN = 1 end
		local spin2 = object:spin("orbit", -26, 1)
		if spin2 then spin2.alignN = 1 end
		object:spin("vortex", 28, 7)
		object.galaxy = {
			object:disc({
				bone = "head",
				at = { 0, -4.15, 66.5 },
				size = 11.2,
				img = img.StarDisc,
				bright = 1.8,
				spin = 5,
				sig = true,
			}),
			object:disc({
				bone = "head",
				at = { 0, -4.27, 66.5 },
				size = 10.2,
				img = img.GalaxyB,
				bright = 2.2,
				spin = -14,
				alpha = 0.1,
				sig = true,
			}),
			object:disc({
				bone = "head",
				at = { 0, -4.4, 66.5 },
				size = 9,
				img = img.GalaxyA,
				bright = 2.8,
				spin = 22,
				sig = true,
			}),
		}
		object.core = object:billboard({
			bone = "head",
			at = { 0, -4.8, 66.5 },
			size = 3,
			img = img.Glow,
			color = v.GW,
			alpha = 0.3,
			bright = 1.9,
			sig = true,
		})
		object:light({
			bone = "head",
			at = { 0, -6.5, 66.5 },
			color = v.GM,
			bright = 1.4,
			range = 15,
			pulse = 0.3,
			period = 3.2,
			sig = true,
		})
		object:orbit({
			bone = "body",
			center = { 0, 0, 46 },
			axis = { 0.15, 0.2, 1 },
			radius = 13.5,
			width = 1.1,
			speed = 40,
			count = 3,
			life = 1.25,
			color = v.GV,
			color2 = v.GM,
			lift = 1.2,
		})
		object:orbit({
			bone = "body",
			center = { 0, 0, 40 },
			axis = { -0.25, 0.1, 1 },
			radius = 12,
			width = 0.8,
			speed = -55,
			count = 2,
			life = 1,
			color = v.GP,
			color2 = v.GV,
			lift = 1.6,
		})
		object:satellites({
			bone = "body", center = { 0, 0, 55 }, axis = { 0, 0.15, 1 }, radius = 15, rjit = 2, count = 6, speed = 14, both = true, bob = 2, hjit = 14,
			sizes = { Vector3.new(0.8, 1.9, 0.8), Vector3.new(0.6, 1.4, 0.6) }, colors = { v.GP, v.GV, v.GC },
		})
		object:emitter({
			bone = "body", at = { 0, 0, 50 }, box = Vector3.new(30, 50, 24), preset = "stars", color = v.GS, color2 = v.GP,
			size = { 0.3, 0.8 },
			life = { 2, 3.2 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.2, 0), rate = 5, boost = 3,
		})
		object:emitter({
			bone = "root", at = { 0, 0, 3 }, box = Vector3.new(18, 2, 16), preset = "mist", color = CSQ(fromRGB(40, 20, 84), fromRGB(18, 10, 40)),
			size = NS(0, 5, 1, 12), life = { 3.5, 4.5 }, speed = { 0.2, 0.6 }, accel = Vector3.new(0, -0.15, 0), rate = 5, boost = 2,
		})
		object:neon("GV", 2.6, 0.5)
		object:neon("GP", 3.4, 0.5, 1.2)
		object:neon("GM", 2, 0.3, 2)
		object:neon("GW", 2.9, 0.2, 0.6)
		object:neon("GS", 1.7, 0.5, 2.5)

		object:disc({
			bone = "chest",
			at = { 0, 9, 60 },
			size = 56,
			img = img.GalaxyB,
			color = Color3.fromRGB(230, 200, 255),
			alpha = 0.05,
			bright = 1.9,
			spin = 5,
			sig = true,
		})
		object:disc({
			bone = "chest",
			at = { 0, 8.5, 60 },
			size = 40,
			img = img.StarDisc,
			alpha = 0,
			bright = 2.2,
			spin = -3,
			sig = true,
		})
		object:ringLine({
			bone = "crown",
			center = { 0, -0.4, 72 },
			axis = { 0, 0.1, 1 },
			radius = 9,
			speed = 45,
			width = 0.35,
			color = color2,
			color2 = color,
			bright = 3,
			sig = true,
		})
		object:ringLine({
			bone = "head",
			center = { 0, -0.4, 66.5 },
			axis = { 0.3, 0.2, 1 },
			radius = 13.5,
			speed = -30,
			width = 0.3,
			color = color2,
			color2 = v.GP,
			bright = 2.8,
		})
		object:disc({
			bone = "root",
			at = { 0, 0, 0.5 },
			flat = true,
			faces = { "Top" },
			size = 36,
			img = img.PhotonRing,
			color = color,
			alpha = 0.05,
			bright = 2.6,
			spin = 6,
			sig = true,
		})
		object:glints(config.RiftAbyssalSovereign, { size = 5.5, color = color2, speed = 1.3, bright = 4.2 })
		object:aura({
			bone = "root",
			center = { 0, 0, 44 },
			axis = { 0.08, 0.1, 1 },
			radius = 16,
			width = 2,
			speed = 16,
			count = 3,
			life = 3,
			lift = 30,
			lf = 1,
			color = v.GV,
			color2 = v.GM,
			bright = 2.5,
		})
		object:aura({
			bone = "head",
			center = { 0, -2, 66.5 },
			axis = { 0, 1, 0.15 },
			radius = 12,
			width = 1.4,
			speed = 70,
			count = 3,
			life = 1.4,
			lift = 1.5,
			color = v.GM,
			color2 = v.GV,
			bright = 2.8,
			boostB = 1.5,
		})
		object:groundGlow(30, v.GV, 0.45, 1.3)
		object:aura({
			bone = "body",
			center = { 0, 0, 60 },
			axis = { 0.12, 0.15, 1 },
			radius = 15,
			width = 2.8,
			speed = 22,
			count = 3,
			life = 2.6,
			lift = 7,
			lf = 1,
			color = v.GV,
			color2 = v.GM,
			bright = 2.3,
		})
		object:aura({
			bone = "head",
			center = { 0, -1, 66.5 },
			axis = { 0, 1, 0.1 },
			radius = 9,
			width = 1,
			speed = -60,
			count = 2,
			life = 1.3,
			lift = 1,
			color = v.GW,
			color2 = v.GM,
			bright = 2.6,
			boostB = 1.5,
		})
		object:disc({
			bone = "head",
			at = { 0, -4, 66.5 },
			size = 22,
			img = img.Glow,
			color = v.GM,
			alpha = 0.62,
			bright = 1.3,
			spin = 0,
			sig = true,
		})
		object:emitter({
			bone = "root", at = { 0, 0, 8 }, box = Vector3.new(24, 12, 20), preset = "glowmist", color = CSQ(
				fromRGB(140, 70, 255),
				fromRGB(80, 35, 170),
				fromRGB(35, 15, 80)
			),
			size = NS(0, 4, 0.5, 9, 1, 13), life = { 3.5, 4.5 }, speed = { 0.2, 0.6 }, rate = 5, boost = 2,
		})
		object:emitter({
			bone = "body", at = { 0, 0, 48 }, box = Vector3.new(32, 70, 26), preset = "stars", color = v.GM, color2 = v.GV,
			size = { 0.3, 0.8 },
			life = { 2, 3 }, speed = { 0.1, 0.4 },
			rate = 5,
			boost = 2,
		})
	end,
	step = function(data, p, _, p2)
		local _b = data.B
		local v = if p2 then hold(p2, 0.7, 2, 2.8, 4) else 0

		for i, v3 in ipairs(data.galaxy or {}) do
			v3.spinMul = 1 + 7 * v
			v3.b = (1 + 1.2 * v) * (math.sin(p * 1.1 + i) * 0.08 + 1)
		end
		if data.core then
			data.core.b = math.sin(p * 2.3) * 0.25 + 1 + v
			data.core.k = 1 + 0.6 * v
		end

		local align = if p2 then hold(p2, 1, 2.1, 2.8, 3.6) else 0

		if data.spinByName.ring then data.spinByName.ring.align = align end
		if data.spinByName.orbit then data.spinByName.orbit.align = align end
	end,
	events = {
		{
			at = 2.4,
			fn = function(object)
				local s = object.s
				local part = fxPart("Pulse", Vector3.new(6, 6, 6) * s, object.folder)
				part.Shape = Enum.PartType.Ball
				part.Material = Enum.Material.ForceField
				part.Color = v.GV
				part.Transparency = 0.2
				local anchor = object:anchor("body")
				local mover = object:mover(anchor, CFrame.new(V({ 0, 0, 48 })), part, true)
				object:timed(1.1, function(x)
					local t = 1 - (1 - x) ^ 3
					part.Size = Vector3.new(6, 6, 6) * s * lerp(1, 13, t)
					part.Transparency = lerp(0.2, 1, x ^ 1.2)
				end, function()
					for index, mover2 in ipairs(object.movers) do
						if mover2 == mover then
							table.remove(object.movers, index)
							break
						end
					end

					for i = #object.recs, 1, -1 do
						if object.recs[i].inst == part then table.remove(object.recs, i) end
					end
					part:Destroy()
				end)
				object:shock({
					bone = "head",
					at = { 0, -4.4, 66.5 },
					from = 9,
					to = 46,
					dur = 0.7,
					img = img.GalaxyA,
					color = v.WHITE,
					bright = 3,
					alpha = 0,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 2 },
					flat = true,
					from = 8,
					to = 78,
					dur = 1,
					color = v.GV,
					bright = 2.4,
					alpha = 0.1,
				})
				object:shock({
					bone = "body",
					at = { 0, 0, 48 },
					flat = true,
					from = 8,
					to = 60,
					dur = 0.9,
					color = v.GM,
					bright = 2.4,
					alpha = 0.3,
				})
				object:flash({ bone = "head", at = { 0, -8, 66.5 }, color = v.GP, bright = 9, range = 60, dur = 0.9 })
				object:burst({
					bone = "head",
					at = { 0, -5, 66.5 },
					count = 80,
					color = v.GW,
					color2 = v.GV,
					speed = { 14, 30 },
					size = { 0.5, 1.3 },
				})
			end,
		},
	},
}

def.RiftTheUnwritten = {
	key = { Special = 3.15, Hatch = 2.4 },
	boost = envelope(0.4, 1.2, 3, 4.4),
	build = function(object)
		object:spin("haloA", 9, 5)
		object:spin("haloB", -15, 5)
		object:spin("haloC", 22, 5)
		object:spin("galaxy", 24, 4)
		object:spin("shards", 7, 3)
		object.galaxy = {
			object:disc({
				bone = "body",
				at = { 0, -5.35, 53.4 },
				size = 9.2,
				img = img.StarDisc,
				bright = 1.8,
				spin = 4,
				alpha = 0.1,
				sig = true,
			}),
			object:disc({
				bone = "body",
				at = { 0, -5.47, 53.4 },
				size = 8.6,
				img = img.GalaxyB,
				bright = 2.2,
				spin = -16,
				alpha = 0.12,
				sig = true,
			}),
			object:disc({
				bone = "body",
				at = { 0, -5.6, 53.4 },
				size = 7.6,
				img = img.GalaxyA,
				bright = 2.8,
				spin = 26,
				sig = true,
			}),
		}
		object.core = object:billboard({
			bone = "body",
			at = { 0, -5.9, 53.4 },
			size = 2.6,
			img = img.Glow,
			color = v.GW,
			alpha = 0.35,
			bright = 1.7,
			sig = true,
		})

		object.face = {
			object:disc({
				bone = "head",
				at = { 0, -3.46, 67.2 },
				size = 4.8,
				h = 5.6,
				img = img.StarDisc,
				bright = 1.6,
				spin = 3,
				alpha = 0.25,
				sig = true,
			}),
			object:disc({
				bone = "head",
				at = { 0, -3.47, 67 },
				size = 5,
				h = 6,
				img = img.Glow,
				color = v.GP,
				bright = 1.4,
				alpha = 0.45,
				sig = true,
			}),
		}
		object:light({
			bone = "body",
			at = { 0, -8, 53.4 },
			color = v.GV,
			bright = 1.4,
			range = 16,
			pulse = 0.3,
			period = 3.6,
			sig = true,
		})
		object:light({
			bone = "head",
			at = { 0, -5, 67 },
			color = v.GP,
			bright = 0.8,
			range = 8,
			pulse = 0.35,
			period = 4.4,
			sig = false,
		})

		object.bigHalo = object:disc({
			bone = "body",
			at = { 0, 3.6, 74 },
			size = 12,
			img = img.PhotonRing,
			color = v.GP,
			bright = 2.4,
			alpha = 1,
			sig = false,
			faces = { "Front", "Back" },
		})
		object.bigHaloBase = object.bigHalo.size
		object:orbit({
			bone = "body",
			center = { 0, 0, 50 },
			axis = { 0.1, 0.15, 1 },
			radius = 14,
			width = 1.3,
			speed = 30,
			count = 2,
			life = 1.6,
			color = v.GV,
			color2 = v.GM,
			lift = 2,
		})
		object:orbit({
			bone = "body",
			center = { 0, 0, 44 },
			axis = { -0.2, 0.05, 1 },
			radius = 12.5,
			width = 1,
			speed = -24,
			count = 2,
			life = 1.4,
			color = v.GC,
			color2 = v.GV,
			lift = 3,
		})
		object:orbit({
			bone = "body",
			center = { 0, 0, 58 },
			axis = { 1, 0.25, 0.35 },
			radius = 15.5,
			width = 0.8,
			speed = 18,
			count = 1,
			life = 1.8,
			color = v.GP,
			color2 = v.GW,
			lift = 1,
		})
		object:satellites({
			bone = "body", center = { 0, 0, 48 }, axis = { 0, 0.1, 1 }, radius = 15.8, rjit = 1.5, count = 8, speed = 9, both = true, bob = 2.5,
			hjit = 30,
			sizes = { Vector3.new(1.6, 2.2, 1.2), Vector3.new(1.1, 1.5, 0.9), Vector3.new(2, 1.2, 1.4) },
			colors = { v.OBS }, material = Enum.Material.Glass, sig = false,
		})
		object:satellites({
			bone = "body", center = { 0, 0, 52 }, axis = { 0.1, 0, 1 }, radius = 14.6, rjit = 2, count = 6, speed = 12, both = true, bob = 1.5,
			hjit = 36,
			sizes = { Vector3.new(0.35, 0.9, 0.35) }, colors = { v.GP, v.GC, v.GV },
		})
		object:emitter({
			bone = "body", at = { 0, 0, 48 }, box = Vector3.new(32, 80, 26), preset = "stars", color = v.GS, color2 = v.GC,
			size = { 0.3, 0.9 },
			life = { 2.2, 3.4 }, speed = { 0.05, 0.3 }, rate = 7, boost = 3,
		})
		object:emitter({
			bone = "root", at = { 0, 0, 3 }, box = Vector3.new(16, 2, 14), preset = "mist", color = CSQ(fromRGB(36, 18, 80), fromRGB(16, 8, 36)),
			size = NS(0, 4, 1, 10), life = { 3.5, 4.5 }, speed = { 0.2, 0.5 }, accel = Vector3.new(0, -0.1, 0), rate = 3, boost = 2,
		})
		object:neon("GC", 3, 0.5)
		object:neon("GV", 2.4, 0.45, 1)
		object:neon("GP", 4.2, 0.4, 2)
		object:neon("GM", 2, 0.3, 0.8)
		object:neon("GW", 3.3, 0.2, 1.7)
		object:neon("GS", 1.9, 0.5, 2.6)

		object.cracks = {}
		for i = 1, 8 do
			local crack = object:billboard({
				bone = "body",
				at = { 0, 0, 50 },
				size = 8,
				img = img.Crack,
				color = if i % 2 == 0 then v.GM else v.GP,
				bright = 2.4,
				alpha = 1,
				sig = false,
			})
			crack.free = true
			object:setWant(object:recOf(crack.gui), false)
			table.insert(object.cracks, crack)
		end
		object.nextCrack = os.clock() + 1
		object.bigCrack = object:disc({
			bone = "body",
			at = { 0, -9, 52 },
			size = 30,
			img = img.Crack,
			color = v.GW,
			bright = 3,
			alpha = 1,
			sig = false,
			faces = { "Front", "Back" },
		})

		object:disc({
			bone = "body",
			at = { 0, 9, 56 },
			size = 60,
			img = img.GalaxyA,
			color = Color3.fromRGB(235, 210, 255),
			alpha = 0.08,
			bright = 2,
			spin = 3,
			sig = true,
		})
		object:disc({
			bone = "body",
			at = { 0, 8.5, 56 },
			size = 48,
			img = img.StarDisc,
			alpha = 0,
			bright = 2.4,
			spin = -2,
			sig = true,
		})
		object:ringLine({
			bone = "body",
			center = { 0, -5.8, 53.4 },
			axis = { 0, 1, 0 },
			radius = 7.5,
			speed = 70,
			width = 0.3,
			color = color2,
			color2 = color,
			bright = 3.2,
			sig = true,
		})
		object:ringLine({
			bone = "body",
			center = { 0, 3.4, 74 },
			axis = { 0, 1, 0.1 },
			radius = 14.5,
			speed = -25,
			width = 0.35,
			color = color2,
			color2 = v.GP,
			bright = 3,
			sig = true,
		})
		object:ringLine({
			bone = "body",
			center = { 0, 0, 58 },
			axis = { 1, 0.2, 0.25 },
			radius = 16,
			speed = 22,
			width = 0.25,
			color = v.GW,
			color2 = color,
			bright = 2.6,
		})
		object:disc({
			bone = "root",
			at = { 0, 0, 0.5 },
			flat = true,
			faces = { "Top" },
			size = 38,
			img = img.PhotonRing,
			color = color,
			alpha = 0,
			bright = 2.8,
			spin = -5,
			sig = true,
		})
		object:glints(config.RiftTheUnwritten, { size = 6, color = color2, speed = 1.2, bright = 4.4 })
		object:aura({
			bone = "root",
			center = { 0, 0, 44 },
			axis = { -0.08, 0.15, 1 },
			radius = 16.5,
			width = 2.2,
			speed = -14,
			count = 3,
			life = 3.2,
			lift = 34,
			lf = 1,
			color = v.GC,
			color2 = v.GM,
			bright = 2.5,
		})
		object:aura({
			bone = "body",
			center = { 0, -4, 53.4 },
			axis = { 0, 1, 0.05 },
			radius = 9,
			width = 1.2,
			speed = 55,
			count = 2,
			life = 1.4,
			lift = 1.2,
			color = v.GW,
			color2 = v.GP,
			bright = 2.8,
			boostB = 1.5,
		})
		object:groundGlow(30, v.GP, 0.45, 1.3)
		object:aura({
			bone = "root",
			center = { 0, 0, 42 },
			axis = { 0.06, 0.12, 1 },
			radius = 15,
			width = 3,
			speed = 18,
			count = 3,
			life = 3,
			lift = 20,
			lf = 1,
			color = v.GW,
			color2 = v.GV,
			bright = 2.3,
		})
		object:aura({
			bone = "body",
			center = { 0, 1, 64 },
			axis = { 1, 0.3, 0.15 },
			radius = 13,
			width = 1.2,
			speed = -26,
			count = 2,
			life = 2,
			lift = 2,
			lf = 2,
			color = v.GP,
			color2 = v.GC,
			bright = 2.4,
		})
		for _, v3 in ipairs({ 1, -1 }) do
			object:beam({
				boneA = "body", atA = { 4 * v3, 3, 72 }, boneB = "body", atB = { 1.5 * v3, -5.3, 55.5 }, texture = img.Ribbon, texSpeed = -0.8,
				texLen = 1, w0 = 1, w1 = 1.6,
				curve0 = 4 * v3, curve1 = -3 * v3, color = v.GW, color2 = v.GP, bright = 2.4, transp = NS(0, 0.3, 1, 0.25),
			})
		end
		object:arcs({
			width = 0.8,
			chance = 0.25,
			curve = 3,
			pairs = {
				{ "body", { 9, 3.4, 74 }, "body", { 12, 0, 60 } },
				{ "body", { -9, 3.4, 74 }, "body", { -12, 0, 60 } },
				{ "body", { 0, -5.8, 53.4 }, "body", { 10, -2, 46 } },
				{ "body", { 0, -5.8, 53.4 }, "body", { -10, -2, 46 } },
			},
		})
		object:emitter({
			bone = "root", at = { 0, 0, 6 }, box = Vector3.new(20, 10, 16), preset = "glowmist", color = CSQ(
				fromRGB(200, 170, 255),
				fromRGB(110, 60, 220),
				fromRGB(40, 20, 100)
			),
			size = NS(0, 4, 0.5, 9, 1, 12), life = { 3.5, 4.5 }, speed = { 0.2, 0.6 },
			rate = 4.5,
			boost = 2,
		})
	end,
	step = function(object, born, _, p: number?)
		local b = object.B or 0
		local v = if p then hold(p, 1.2, 2.2, 3.15, 4.2) else 0

		for i, v3 in ipairs(object.galaxy or {}) do
			v3.b = (1 + 1.5 * v) * (math.sin(born * 0.9 + i * 1.3) * 0.12 + 1)
			v3.spinMul = 1 + 2 * v
		end
		if object.core then
			object.core.b = math.sin(born * 1.7) * 0.3 + 1 + 1.5 * v
			object.core.k = 1 + 0.8 * v
		end
		for i, v3 in ipairs(object.face or {}) do
			v3.b = math.sin(born * 0.6 + i) * 0.25 + 1 + 0.6 * b
		end

		local bigHalo = object.bigHalo
		if bigHalo then
			local v3 = if p then hold(p, 0.9, 1.3, 2.95, 3.15) else 0
			local v4 = if p then lerp(1, 2.3, ramp(p, 1, 2)) * (1 - 0.6 * ramp(p, 2.95, 3.15)) else 1
			local ry = if p then ramp(p, 1.2, 2.9) * math.pi * 3 else 0
			for _, img in ipairs(bigHalo.imgs) do
				img.ImageTransparency = 1 - v3
			end
			local vector3 = Vector3.new(object.bigHaloBase.X * v4, object.bigHaloBase.Y * v4, object.bigHaloBase.Z)
			if (bigHalo.part.Size - vector3).Magnitude > 0.01 then bigHalo.part.Size = vector3 end
			bigHalo.mover.dyn = CFrame.Angles(0, ry, 0)
			for _, rec in ipairs(object.recs) do
				if rec.inst == bigHalo.part or rec.inst.Parent == bigHalo.part then
					object:setWant(rec, v3 > 0.01)
				end
			end
		end

		if object.tier == "full" and object.cracks then
			local v3 = if p and p > 1.2 and p < 3.1 then 8 else 3
			local count = 0
			for _, crack in ipairs(object.cracks) do
				if not crack.free then count += 1 end
			end
			if object.nextCrack <= born and count < v3 then
				object.nextCrack = born + (v3 > 2 and 0.12 or 1.2 + math.random() * 1.4)
				for _, crack in ipairs(object.cracks) do
					if crack.free then
						crack.free = false
						local angle = math.random() * (2 * math.pi)
						local v4 = 10 + math.random() * 5
						local list = { math.cos(angle) * v4, math.sin(angle) * v4 * 0.7 - 2, 18 + math.random() * 66 }
						crack.att.CFrame = object:toLocal(object.anchors.body, CFrame.new(V(list)))
						crack.size = (5 + math.random() * 5) * object.s * (v3 > 2 and 1.3 or 1)
						crack.angle = math.random() * 360
						crack.born = born
						crack.life = 1.6 + math.random() * 0.6
						object:setWant(object:recOf(crack.gui), true)
						break
					end
				end
			end
			for _, crack in ipairs(object.cracks) do
				if not crack.free then
					local ratio = (born - crack.born) / crack.life
					if ratio >= 1 then
						crack.free = true
						crack.img.ImageTransparency = 1
						object:setWant(object:recOf(crack.gui), false)
					else
						crack.img.ImageTransparency = 1
							- (if ratio < 0.2 then ratio / 0.2 else (1 - ratio) / 0.8)
								* (math.sin(born * 40) * 0.1 + 0.9)
					end
				end
			end
		end
		local bigCrack = object.bigCrack
		if bigCrack then
			local v3 = if p then hold(p, 2.35, 2.5, 3.05, 3.16) else 0

			for _, img in ipairs(bigCrack.imgs) do
				img.ImageTransparency = 1 - v3 * (math.sin(born * 37) * 0.15 + 0.85)
			end
			for _, rec in ipairs(object.recs) do
				if rec.inst == bigCrack.part or rec.inst.Parent == bigCrack.part then
					object:setWant(rec, v3 > 0.01)
				end
			end
		end
	end,
	events = {
		{
			at = 1.2,
			fn = function(object)
				object:burst({
					bone = "body",
					at = { 0, -5.5, 53.4 },
					count = 30,
					color = v.GW,
					color2 = v.GC,
					speed = { 4, 10 },
				})
			end,
		},
		{
			at = 3.15,
			fn = function(object)
				object:shock({
					bone = "body",
					at = { 0, -6, 53.4 },
					from = 6,
					to = 60,
					dur = 0.9,
					color = v.GW,
					bright = 3,
					alpha = 0.1,
				})
				object:shock({
					bone = "body",
					at = { 0, -6.2, 53.4 },
					from = 4,
					to = 40,
					dur = 0.7,
					color = v.GC,
					bright = 2.6,
					alpha = 0.2,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 2 },
					flat = true,
					from = 8,
					to = 70,
					dur = 1,
					color = v.GV,
					bright = 2.4,
					alpha = 0.15,
				})
				object:flash({ bone = "body", at = { 0, -9, 53.4 }, color = v.GW, bright = 9, range = 60, dur = 0.9 })
				object:burst({
					bone = "body",
					at = { 0, -6, 53.4 },
					count = 80,
					color = v.GW,
					color2 = v.GV,
					speed = { 14, 30 },
					size = { 0.5, 1.3 },
				})
			end,
		},
	},
}

local config2 = { CAGE = { 0, -1, 15 }, CORE = { 0, -1.2, 16.2 }, SKULL = { 0, -6.8, 32.6 }, JAW = { 0, -9.4, 29.4 } }
local v3 = {
	TEAL = fromRGB(127, 245, 224),
	CYAN = fromRGB(63, 220, 255),
	HOT = fromRGB(234, 252, 255),
	DEEP = fromRGB(11, 42, 58),
	ICE = fromRGB(170, 235, 255),
}

def.FrostpeakEternalWinter = {
	key = { Special = 37 / 15, Hatch = 2.8 },
	boost = envelope(1.15, 37 / 15, 101 / 30, 137 / 30),
	build = function(object)
		object:emitter({
			bone = "chest", at = { 0, -0.6, 14.4 }, box = Vector3.new(6, 7, 4), preset = "frostdark", color = v3.DEEP,
			size = { 5, 7 },
			life = { 1.8, 2.6 }, speed = { 0, 0.2 }, locked = true, rate = 2.2, boost = 1, zoff = -1.2,
		})
		object:emitter({
			bone = "chest", at = { 0, -1, 12.4 }, box = Vector3.new(6.5, 7, 2), preset = "frostflame", color = v3.HOT, color2 = v3.TEAL,
			size = { 1.8, 2.8 }, life = { 0.7, 1 }, speed = { 1.4, 2.8 }, accel = Vector3.new(0, 2.5, 0), spread = 14, locked = true, rate = 6,
			boost = 3, sig = true,
		})
		object:emitter({
			bone = "chest", at = { 0, -1, 12.8 }, box = Vector3.new(7, 7.5, 2.5), preset = "frostflame", color = v3.TEAL, color2 = v3.CYAN,
			size = { 3.2, 4.2 }, life = { 0.8, 1.2 }, speed = { 1, 2.2 }, accel = Vector3.new(0, 2, 0), spread = 16, locked = true, rate = 4,
			boost = 2.5, zoff = -0.3,
		})
		object:emitter({
			bone = "chest", at = { 0, -1, 13.2 }, box = Vector3.new(7, 8, 3), preset = "frostflame", color = v3.CYAN, color2 = v3.DEEP,
			size = { 4.6, 5.8 }, life = { 1, 1.5 }, speed = { 0.8, 1.6 },
			accel = Vector3.new(0, 1.5, 0),
			spread = 18,
			locked = true,
			rate = 2.4,
			boost = 2,
			zoff = -0.6,
		})

		object.core = object:billboard({
			bone = "chest",
			at = config2.CORE,
			size = 4.6,
			img = img.Glow,
			color = v3.CYAN,
			bright = 1.8,
			alpha = 0.2,
			sig = true,
		})
		object.star = object:billboard({
			bone = "chest",
			at = config2.CORE,
			size = 2,
			img = img.FrostStar,
			color = v3.HOT,
			bright = 5,
			alpha = 0.15,
			spin = 9,
			sig = true,
		})
		object:light({
			bone = "chest",
			at = config2.CORE,
			color = v3.CYAN,
			bright = 1.1,
			range = 14,
			pulse = 0.3,
			period = 2.3,
			sig = true,
		})

		local list = {
			{ "hips", { 0, 7.5, 16 } }, { "chest", { 0, 1.5, 19 } }, { "chest", { 0, -4.4, 20.2 } },
			{ "neck1", { 0, -6.2, 23.2 } },
			{ "neck2", { 0, -7.4, 26.6 } }, { "neck3", { 0, -6.6, 30.2 } }, { "neck4", { 0, -4.8, 32.8 } },
			{ "head", { 0, -6.6, 32.8 } },
		}
		for i = 1, #list - 1 do
			local item, item2 = list[i], list[i + 1]
			object:beam({
				boneA = item[1], atA = item[2], boneB = item2[1], atB = item2[2], texture = img.FrostWisp, texSpeed = 0.6, texLen = 2.5, bright = 1.8,
				color = v3.TEAL, color2 = v3.CYAN, w0 = 1, w1 = 0.9, segments = 12, transp = NS(0, 0.45, 0.5, 0.2, 1, 0.45), sig = i >= 3,
			})
			if i >= 3 then
				object:beam({
					boneA = item[1], atA = item[2], boneB = item2[1], atB = item2[2], texture = img.FrostWisp, texSpeed = -0.9, texLen = 1.7,
					bright = 1.2,
					color = v3.CYAN, color2 = v3.HOT, w0 = 0.6, w1 = 0.55, segments = 12, transp = NS(0, 0.6, 0.5, 0.35, 1, 0.6),
				})
			end
		end
		object.skull = object:billboard({
			bone = "head",
			at = config2.SKULL,
			size = 3.4,
			img = img.Glow,
			color = v3.TEAL,
			bright = 1.3,
			alpha = 0.35,
		})
		for _, v in ipairs({ 1, -1 }) do
			object:emitter({
				bone = "head", at = { 1.5 * v, -7, 33.6 }, preset = "frostflame", color = v3.HOT, color2 = v3.TEAL,
				size = { 0.7, 1 },
				life = { 0.45, 0.7 }, speed = { 0.8, 1.6 },
				accel = Vector3.new(0, 2, 0),
				spread = 10,
				locked = true,
				rate = 5,
				boost = 2.5,
			})
		end

		object:emitter({
			bone = "chest", at = config2.CAGE, box = Vector3.new(13, 11, 9), preset = "frostwisp", color = v3.TEAL, color2 = v3.CYAN,
			size = { 0.35, 0.7 },
			life = { 0.8, 1.4 }, speed = { 2, 5 }, accel = Vector3.new(0, 2.5, 0), rate = 2.5, boost = 4,
		})
		object:emitter({
			bone = "jaw", at = config2.JAW, preset = "frostmist", color = v3.TEAL, color2 = v3.DEEP,
			size = { 0.9, 1.8 },
			life = { 0.8, 1.3 }, speed = { 0.4, 1.4 },
			accel = Vector3.new(0, 1.2, 0),
			rate = 1.6,
			boost = 5,
		})

		for _, v in ipairs({ { "L", 1 }, { "R", -1 } }) do
			object:emitter({
				bone = "wing2_" .. v[1], at = { 7.4 * v[2], 0.7, 36.7 }, box = Vector3.new(3, 4, 8), preset = "stars", color = v3.ICE, color2 = v3.TEAL,
				size = { 0.2, 0.45 }, life = { 1.5, 2.5 }, speed = { 0.1, 0.4 },
				accel = Vector3.new(0, -0.6, 0),
				rate = 1,
				boost = 3,
			})
		end
	end,
	step = function(data, p, _, _)
		local b = data.B or 0
		local v = math.sin(p * (2 * math.pi) / 2.3) * 0.5 + 0.5
		if data.core then
			data.core.b = (v * 0.3 + 0.85) * (1 + 1.6 * b)
			data.core.k = v * 0.15 + 0.9 + 0.45 * b
		end
		if data.star then
			data.star.b = (v * 0.4 + 0.8) * (1 + 1.2 * b)
			data.star.k = v * 0.2 + 0.85 + 0.6 * b
		end
		if data.skull then
			data.skull.b = (math.sin(p * (2 * math.pi) / 3.1) * 0.2 + 0.8) * (1 + 1.5 * b)
		end
	end,
	events = {
		{
			at = 182 / 75,
			fn = function(object)
				object:flash({ bone = "chest", at = config2.CORE, color = v3.CYAN, bright = 5, range = 28, dur = 0.7 })
				object:burst({
					bone = "chest", at = config2.CORE, count = 36, preset = "frostwisp", color = v3.HOT, color2 = v3.TEAL,
					speed = { 7, 15 },
					size = { 0.6, 1.4 }, life = { 0.5, 0.9 }, accel = Vector3.new(0, 6, 0),
				})
				object:shock({
					bone = "chest",
					at = config2.CORE,
					from = 3,
					to = 20,
					dur = 0.6,
					color = v3.TEAL,
					bright = 2.5,
					alpha = 0.25,
				})
				object:shock({
					bone = "root",
					at = { 0, 1, 0.4 },
					flat = true,
					from = 4,
					to = 30,
					dur = 0.9,
					color = v3.CYAN,
					bright = 2,
					alpha = 0.35,
				})
				object:burst({
					bone = "jaw", at = config2.JAW, count = 14, preset = "frostmist", color = v3.TEAL, color2 = v3.DEEP,
					speed = { 2, 6 },
					size = { 1.4, 2.6 }, life = { 0.8, 1.3 },
					accel = Vector3.new(0, 2, 0),
				})
			end,
		},
	},
}

local v4 = {
	DUST = fromRGB(176, 146, 104), ASHC = fromRGB(84, 72, 68), BASALT = fromRGB(40, 32, 30),
	REX = fromRGB(255, 44, 30), REXH = fromRGB(255, 196, 170), REXD = fromRGB(120, 10, 8),
	RAP = fromRGB(255, 208, 48), RAPH = fromRGB(255, 246, 205),
	SPC = fromRGB(69, 240, 255), SPP = fromRGB(176, 92, 255), SPH = fromRGB(225, 255, 255),
	ANK = fromRGB(255, 184, 60),
	TRI = fromRGB(63, 240, 220), TRIH = fromRGB(222, 255, 250),
	LAVA = fromRGB(255, 106, 20), LAVA2 = fromRGB(255, 61, 10), LAVAH = fromRGB(255, 214, 140),
}

local function pvFeet(state, pvFeet2, pvFeetFn)
	state.pvFeet = pvFeet2
	state.pvFeetFn = pvFeetFn
end
local function pvFeetStep(state, pvScan)
	local pvFeet2 = state.pvFeet
	if not pvFeet2 or state.tier ~= "full" or not state.animator then return end
	local pvWalk = state.pvWalk
	if not pvWalk or not pvWalk.IsPlaying then
		state.pvWalk, state.pvU = nil, nil
		if pvScan - (state.pvScan or 0) < 0.4 then return end
		state.pvScan = pvScan
		local animWalk = tonumber(state.model:GetAttribute("AnimWalk"))
		if not animWalk then return end
		for _, pvWalk2 in ipairs(state.animator:GetPlayingAnimationTracks()) do
			local number = tonumber(
				string.match(pvWalk2.Animation and pvWalk2.Animation.AnimationId or "", "%d+$") or ""
			)
			if number == animWalk then
				state.pvWalk = pvWalk2
				pvWalk = pvWalk2
				break
			end
		end

		if not pvWalk then return end
	end
	if pvWalk.Length <= 0 then return end
	local pvU = pvWalk.TimePosition / pvWalk.Length % 1
	local pvU2 = state.pvU
	state.pvU = pvU
	if not pvU2 or pvWalk.WeightCurrent < 0.35 or math.abs(pvWalk.Speed) < 0.05 then return end
	for _, pvFoot in ipairs(pvFeet2) do
		local v = if pvU >= pvU2 then pvU2 < pvFoot[1] and pvU >= pvFoot[1] else pvU2 < pvFoot[1] or pvU >= pvFoot[1]
		if v then pcall(state.pvFeetFn, state, pvFoot) end
	end
end
local function pvBiped(p, p2)
	return { { 0, "foot_L", { p, p2, 0.3 } }, { 0.5, "foot_R", { -p, p2, 0.3 } } }
end
local function pvQuad(p, p2, p3, p4, p5, p6)
	return {
		{ 0, p4 .. "_L", { p5, p6, 0.3 } },
		{ 0.25, p .. "_R", { -p2, p3, 0.3 } },
		{ 0.5, p4 .. "_R", { -p5, p6, 0.3 } },
		{ 0.75, p .. "_L", { p2, p3, 0.3 } },
	}
end
local function pvDust(count, size, color)
	return function(object, list)
		object:puff({
			bone = list[2],
			at = list[3],
			count = count,
			color = color or v4.DUST,
			size = size,
			speed = { 2, 4.5 },
			life = { 0.7, 1.2 },
		})
	end
end

def.PrimevalWildRaptor = {
	key = { Special = 11 / 15, Hatch = 1.4 },
	boost = envelope(0.4, 0.73, 1.7, 2.4),
	build = function(object)
		object:emitter({
			bone = "head", at = { 0, -9, 19.5 }, preset = "stars", color = v4.RAPH, color2 = v4.RAP,
			size = { 0.12, 0.28 }, life = { 1, 1.6 },
			speed = { 0.1, 0.4 }, accel = Vector3.new(0, -0.4, 0), rate = 0.35, boost = 6,
		})
		pvFeet(object, pvBiped(2.2, 0.5), pvDust(3, { 0.8, 1.8 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
	events = {
		{
			at = 0.73,
			fn = function(object)
				object:flash({
					bone = "head",
					at = { 0, -12, 16 },
					color = v4.RAP,
					bright = 2.5,
					range = 12,
					dur = 0.35,
				})
			end,
		},
		{
			at = 1.55,
			fn = function(object)
				object:shock({
					bone = "head",
					at = { 0, -12.5, 17.5 },
					from = 2,
					to = 12,
					dur = 0.5,
					color = v4.RAP,
					bright = 2,
					alpha = 0.45,
				})
			end,
		},
	},
}

def.PrimevalAnkylosaurus = {
	key = { Special = 28 / 15, Hatch = 2.6 },
	boost = envelope(1.6, 1.87, 2.1, 2.8),
	build = function(object)
		object:emitter({
			bone = "root", at = { 0, 0, 0.6 }, box = Vector3.new(22, 1, 24), preset = "dust", color = v4.DUST,
			size = { 1.5, 3 }, life = { 2, 3 },
			speed = { 0, 0.2 }, accel = Vector3.new(0, 0.3, 0), rate = 0.3, boost = 3,
		})
		pvFeet(object, pvQuad("pad", 6.8, -6.6, "hpad", 6.7, 6.4), pvDust(6, { 1.6, 3.4 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
	events = {
		{
			at = 1.87,
			fn = function(object)
				object:flash({
					bone = "club",
					at = { 8.8, 7.5, 11.4 },
					color = v4.ANK,
					bright = 3,
					range = 22,
					dur = 0.6,
				})
				object:shock({
					bone = "club",
					at = { 8.8, 7.5, 11.4 },
					flat = true,
					from = 3,
					to = 22,
					dur = 0.65,
					color = v4.ANK,
					bright = 2,
					alpha = 0.35,
				})
				object:puff({
					bone = "club",
					at = { 8.8, 7.5, 11.4 },
					count = 10,
					color = v4.DUST,
					size = { 2.5, 5 },
					speed = { 3, 7 },
					life = { 0.9, 1.4 },
				})
			end,
		},
	},
}

def.PrimevalAncientTriceratops = {
	key = { Special = 2.4, Hatch = 47 / 15 },
	boost = envelope(1.3, 2.3, 2.6, 3.4),
	build = function(object)
		object:neon("GC", 3, 0.4)
		for _, v in ipairs({ { "L", 1 }, { "R", -1 } }) do
			object:emitter({
				bone = "horn_" .. v[1], at = { 2.8 * v[2], -13.8, 23 }, preset = "stars", color = v4.TRIH, color2 = v4.TRI,
				size = { 0.15, 0.3 },
				life = { 0.4, 0.7 }, speed = { 0, 0.2 },
				rate = 0.3,
				boost = 30,
			})
		end

		object:light({
			bone = "frill",
			at = { 0, -4, 20 },
			color = v4.TRI,
			bright = 0.4,
			range = 10,
			pulse = 0.5,
			period = 3,
		})
		pvFeet(object, pvQuad("pad", 6.8, -5.8, "hpad", 6.7, 7.2), pvDust(5, { 1.5, 3.2 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
	events = {
		{
			at = 2.4,
			fn = function(object)
				object:flash({ bone = "head", at = { 0, -10, 14 }, color = v4.TRI, bright = 4, range = 24, dur = 0.6 })
				object:shock({
					bone = "root",
					at = { 0, -9, 0.4 },
					flat = true,
					from = 3,
					to = 22,
					dur = 0.65,
					color = v4.TRI,
					bright = 2,
					alpha = 0.4,
				})
			end,
		},
	},
}

def.PrimevalBloodjawRex = {
	key = { Special = 23 / 15, Hatch = 32 / 15 },
	boost = envelope(0.9, 1.5, 2.9, 3.6),
	build = function(object)
		object.pvGlow = object:billboard({
			bone = "body",
			at = { 0, -3, 17 },
			size = 13,
			img = img.Glow,
			color = v4.REX,
			bright = 0.7,
			alpha = 0.8,
		})
		object:light({
			bone = "body",
			at = { 0, -4, 17 },
			color = v4.REX,
			bright = 0.45,
			range = 12,
			pulse = 0.6,
			period = 3.4,
			sig = true,
		})
		object:emitter({
			bone = "jaw", at = { 0, -13, 18.5 }, preset = "glowmist", color = v4.REX, color2 = v4.REXD,
			size = { 0.7, 1.4 }, life = { 0.7, 1.1 },
			speed = { 0.2, 0.8 }, accel = Vector3.yAxis, rate = 0.5, boost = 10,
		})
		object:emitter({
			bone = "body", at = { 0, -3, 16 }, box = Vector3.new(9, 12, 9), preset = "embers", color = v4.REXH, color2 = v4.REX,
			size = { 0.2, 0.45 },
			life = { 0.6, 1 }, speed = { 1, 3 }, accel = Vector3.new(0, 5, 0), rate = 0.25, boost = 40,
		})
		pvFeet(object, pvBiped(4.6, 0), pvDust(5, { 1.3, 2.8 }))
	end,
	step = function(state, pvScan)
		pvFeetStep(state, pvScan)
		local b = state.B or 0
		local v = math.sin(pvScan * (2 * math.pi) / 3.4) * 0.5 + 0.5
		if state.pvGlow then
			state.pvGlow.b = (v * 0.35 + 0.5) * (1 + 3 * b)
			state.pvGlow.k = v * 0.1 + 0.9 + 0.5 * b
		end
	end,
	events = {
		{
			at = 1.5,
			fn = function(object)
				object:flash({ bone = "head", at = { 0, -13, 21 }, color = v4.REX, bright = 4, range = 26, dur = 0.7 })
				object:shock({
					bone = "head",
					at = { 0, -15.5, 20 },
					from = 3,
					to = 20,
					dur = 0.6,
					color = v4.REX,
					bright = 2.5,
					alpha = 0.25,
				})
			end,
		},
		{
			at = 1.8,
			fn = function(object)
				object:shock({
					bone = "head",
					at = { 0, -15.5, 20 },
					from = 4,
					to = 28,
					dur = 0.75,
					color = v4.REXH,
					bright = 2,
					alpha = 0.45,
				})
			end,
		},
		{
			at = 2.1,
			fn = function(object)
				object:shock({
					bone = "head",
					at = { 0, -15.5, 20 },
					from = 4,
					to = 34,
					dur = 0.85,
					color = v4.REX,
					bright = 1.8,
					alpha = 0.55,
				})
			end,
		},
		{
			at = 3.27,
			fn = function(object)
				object:shock({
					bone = "root",
					at = { 4.6, -1, 0.4 },
					flat = true,
					from = 2,
					to = 18,
					dur = 0.6,
					color = v4.REX,
					bright = 2,
					alpha = 0.4,
				})
				object:puff({
					bone = "foot_L",
					at = { 4.6, 0, 0.3 },
					count = 10,
					color = v4.DUST,
					size = { 2, 4 },
					speed = { 3, 6 },
				})
			end,
		},
		{
			at = 3.8,
			fn = function(object, kind: string)
				if kind == "Hatch" then return end
				object:shock({
					bone = "root",
					at = { -4.6, -1, 0.4 },
					flat = true,
					from = 2,
					to = 18,
					dur = 0.6,
					color = v4.REX,
					bright = 2,
					alpha = 0.4,
				})
				object:puff({
					bone = "foot_R",
					at = { -4.6, 0, 0.3 },
					count = 10,
					color = v4.DUST,
					size = { 2, 4 },
					speed = { 3, 6 },
				})
			end,
		},
	},
}

def.PrimevalPrimordialSpinosaurus = {
	key = { Special = 2.8, Hatch = 49 / 15 },
	boost = function(p)
		return hold(p, 0.5, 2.75, 2.95, 3.9)
	end,
	build = function(object)
		object:neon("GC", 2.8, 0.4)
		object.pvSail = object:billboard({
			bone = "sail",
			at = { 0, 1.5, 25 },
			size = 20,
			img = img.Glow,
			color = v4.SPC,
			bright = 0.6,
			alpha = 0.82,
		})
		object:emitter({
			bone = "sail", at = { 0, 1.5, 25 }, box = Vector3.new(0.8, 16, 22), preset = "stars", color = v4.SPH, color2 = v4.SPC,
			size = { 0.18, 0.4 },
			life = { 1.2, 2 }, speed = { 0.1, 0.5 }, accel = Vector3.new(0, 1.2, 0), rate = 1, boost = 16, sig = true,
		})
		object:emitter({
			bone = "sail", at = { 0, 1.5, 25 }, box = Vector3.new(0.8, 16, 22), preset = "glowmist", color = v4.SPP, color2 = v4.SPC,
			size = { 1.5, 3 },
			life = { 1, 1.6 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.8, 0), rate = 0.4, boost = 8,
		})
		local arcs = object:arcs({
			pairs = {
				{ "sail", { 0, -8, 20 }, "sail", { 0, -2, 31 } }, { "sail", { 0, 2, 32 }, "sail", { 0, 10, 21 } },
				{ "sail", { 0, -4, 26 }, "sail", { 0, 5, 27 } },
			},
			width = 0.5,
			chance = 0.02,
			curve = 1.2,
		})
		for _, item in ipairs(arcs.list) do
			item.beam.Color = CSQ(v4.SPH, v4.SPC)
		end
		object:light({
			bone = "sail",
			at = { 0, 1.5, 25 },
			color = v4.SPC,
			bright = 0.5,
			range = 14,
			pulse = 0.4,
			period = 2.8,
		})
		pvFeet(object, pvBiped(3.7, 1), pvDust(5, { 1.3, 2.8 }))
	end,
	step = function(state, pvScan)
		pvFeetStep(state, pvScan)
		local b = state.B or 0
		local v = math.sin(pvScan * (2 * math.pi) / 2.8) * 0.5 + 0.5
		if state.pvSail then
			state.pvSail.b = (v * 0.25 + 0.45) * (1 + 4 * b)
			state.pvSail.k = 0.9 + 0.6 * b
		end
	end,
	events = {
		{
			at = 2.8,
			fn = function(object)
				object:flash({ bone = "sail", at = { 0, 1.5, 25 }, color = v4.SPH, bright = 6, range = 34, dur = 0.8 })
				object:burst({
					bone = "sail",
					at = { 0, 1.5, 26 },
					count = 40,
					preset = "sparks",
					color = v4.SPH,
					color2 = v4.SPC,
					speed = { 8, 18 },
					size = { 0.4, 1 },
					life = { 0.5, 0.9 },
				})
				object:shock({
					bone = "sail",
					at = { 0, 1.5, 25 },
					rot = CFrame.Angles(0, math.rad(90), 0),
					from = 6,
					to = 34,
					dur = 0.7,
					color = v4.SPC,
					bright = 2.5,
					alpha = 0.3,
				})
				object:shock({
					bone = "root",
					at = { 0, 0, 0.5 },
					flat = true,
					from = 4,
					to = 30,
					dur = 0.8,
					color = v4.SPP,
					bright = 2,
					alpha = 0.4,
				})
			end,
		},
	},
}

def.PrimevalExtinctionTitan = {
	key = { Special = 2.8, Hatch = 4 },
	boost = envelope(0.3, 2.6, 3, 4.6),
	build = function(object)
		object:neon("GR", 2.4, 0.45)
		object:neon("GM", 3.1, 0.35, 1)
		object:emitter({
			bone = "body", at = { 0, -1, 47 }, box = Vector3.new(18, 6, 24), preset = "embers", color = v4.LAVAH, color2 = v4.LAVA,
			size = { 0.2, 0.45 },
			life = { 1.2, 2 }, speed = { 0.5, 1.5 }, accel = Vector3.new(0, 3, 0), rate = 2.2, boost = 5, sig = true,
		})
		object:emitter({
			bone = "body", at = { 0, -1, 44 }, box = Vector3.new(16, 8, 20), preset = "frostflame", color = v4.LAVAH, color2 = v4.LAVA2,
			size = { 0.8, 1.4 },
			life = { 0.4, 0.7 }, speed = { 0.5, 1.5 }, accel = Vector3.new(0, 2, 0), spread = 14, rate = 0.8, boost = 6,
		})
		object:emitter({
			bone = "body", at = { 0, -1, 51 }, box = Vector3.new(10, 2, 16), preset = "ash", color = v4.ASHC, color2 = v4.BASALT,
			size = { 3, 6 },
			life = { 2, 3 }, speed = { 1, 2 }, accel = Vector3.new(0, 2, 0), rate = 0.5, boost = 4,
		})
		object.pvThroat = object:billboard({
			bone = "jaw",
			at = { 0, -14, 21 },
			size = 7,
			img = img.Glow,
			color = v4.LAVA,
			bright = 0.8,
			alpha = 0.5,
		})
		object:light({
			bone = "body",
			at = { 0, -4, 36 },
			color = v4.LAVA,
			bright = 0.8,
			range = 20,
			pulse = 0.35,
			period = 2.4,
			sig = true,
		})
		object:groundGlow(26, v4.LAVA2, 0.78, 1)
		pvFeet(object, pvQuad("foot", 7.8, -8.6, "hfoot", 7.8, 10.5), function(object, list)
			object:puff({
				bone = list[2],
				at = list[3],
				count = 7,
				color = v4.ASHC,
				color2 = v4.BASALT,
				size = { 2.2, 4.5 },
				speed = { 2, 5 },
				life = { 0.9, 1.5 },
			})
			object:burst({
				bone = list[2],
				at = list[3],
				count = 8,
				preset = "embers",
				color = v4.LAVAH,
				color2 = v4.LAVA,
				speed = { 3, 7 },
				size = { 0.2, 0.5 },
				life = { 0.5, 0.9 },
				accel = Vector3.new(0, 4, 0),
			})
		end)
	end,
	step = function(state, pvScan)
		pvFeetStep(state, pvScan)
		local b = state.B or 0
		if state.pvThroat then
			state.pvThroat.b = (math.sin(pvScan * (2 * math.pi) / 2.4) * 0.3 + 0.7) * (1 + 2 * b)
		end
	end,
	events = {
		{
			at = 1.9,
			fn = function(object)
				object:flash({ bone = "jaw", at = { 0, -14, 21 }, color = v4.LAVA, bright = 4, range = 24, dur = 0.8 })
			end,
		},
		{
			at = 2.8,
			fn = function(object)
				object:flash({ bone = "root", at = { 0, -8, 6 }, color = v4.LAVAH, bright = 7, range = 50, dur = 1 })
				object:shock({
					bone = "root",
					at = { 0, -6, 0.5 },
					flat = true,
					from = 6,
					to = 34,
					dur = 0.9,
					color = v4.LAVA,
					bright = 2.4,
					alpha = 0.3,
				})
				object:shock({
					bone = "root",
					at = { 0, -6, 0.6 },
					flat = true,
					from = 4,
					to = 24,
					dur = 0.6,
					color = v4.LAVAH,
					bright = 2,
					alpha = 0.2,
				})
				object:burst({
					bone = "body", at = { 0, -4, 40 }, count = 50, preset = "embers", color = v4.LAVAH, color2 = v4.LAVA,
					speed = { 10, 22 }, size = { 0.3, 0.8 },
					life = { 0.6, 1.1 },
					accel = Vector3.new(0, -12, 0),
				})
			end,
		},
	},
}

local v5 = {
	DUST = fromRGB(168, 156, 128), MOSS = fromRGB(70, 96, 62), JADE = fromRGB(45, 255, 150), JADEH = fromRGB(214, 255, 232), GOLD = fromRGB(255, 204, 70),
	GOLDH = fromRGB(255, 240, 190), AMB = fromRGB(255, 176, 50), SPIRIT = fromRGB(120, 255, 190), SPIRITH = fromRGB(232, 255, 244), TURQ = fromRGB(80, 240, 255),
	TURQH = fromRGB(222, 255, 255),
}

def.JadeSabertooth = {
	key = { Special = 2.4, Hatch = 43 / 15 },
	boost = envelope(0.9, 1.4, 2.4, 3),
	build = function(object)
		object:emitter({
			bone = "head", at = { 0, -19.8, 14.2 }, preset = "stars", color = v5.JADEH, color2 = v5.AMB,
			size = { 0.1, 0.24 }, life = { 0.8, 1.3 },
			speed = { 0.1, 0.4 }, accel = Vector3.new(0, -0.3, 0), rate = 0.25, boost = 6,
		})
		pvFeet(object, pvQuad("paw", 4.9, -14.6, "hpaw", 4.8, 12.5), pvDust(3, { 0.9, 2 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.JadeEmeraldBasilisk = {
	key = { Special = 2.8, Hatch = 7 / 3 },
	boost = envelope(1.27, 1.6, 2.8, 3.3),
	build = function(object)
		object:emitter({
			bone = "body", at = { 0, 2, 19 }, box = Vector3.new(3, 2, 16), preset = "stars", color = v5.JADEH, color2 = v5.JADE,
			size = { 0.12, 0.3 },
			life = { 0.6, 1 }, speed = { 0.2, 0.8 }, accel = Vector3.new(0, 1.2, 0), rate = 0.2, boost = 30,
		})
		pvFeet(object, pvQuad("paw", 8.4, -9.5, "hpaw", 8, 12.1), pvDust(4, { 1.2, 2.6 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.JadeTemplecrusher = {
	key = { Special = 61 / 15, Hatch = 59 / 15 },
	boost = envelope(2.4, 3, 4.07, 4.6),
	build = function(object)
		object:emitter({
			bone = "chest", at = { 0, -4, 26 }, box = Vector3.new(16, 2, 8), preset = "dust", color = v5.MOSS, color2 = v5.DUST,
			size = { 0.2, 0.45 },
			life = { 1, 1.6 }, speed = { 0, 0.3 }, accel = Vector3.new(0, -2, 0), rate = 0.15,
		})
		for _, v in ipairs({ { "L", 1 }, { "R", -1 } }) do
			object:emitter({
				bone = "fist_" .. v[1], at = { 12.3 * v[2], -11.2, 6.4 }, preset = "stars", color = v5.JADEH, color2 = v5.JADE,
				size = { 0.15, 0.35 },
				life = { 0.5, 0.9 }, speed = { 0.4, 1.2 },
				accel = Vector3.new(0, 3, 0),
				rate = 0.12,
				boost = 40,
			})
		end

		pvFeet(object, pvQuad("fist", 12.3, -11.2, "foot", 6.8, 9.9), pvDust(5, { 1.4, 3.2 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

local list4 = {
	{ -10.9, 11.8, 22.3 }, { -10.1, 15.8, 26 }, { -8.1, 12.3, 29.8 }, { -4.4, 16.5, 32.5 }, { 0, 13.5, 34.4 },
	{ 4.4, 16.5, 32.5 }, { 8.1, 12.3, 29.8 }, { 10.1, 15.8, 26 }, { 10.9, 11.8, 22.3 },
}
def.JadeNineTailedPhantom = {
	key = { Special = 3.2, Hatch = 3 },
	boost = envelope(1.4, 2, 3.2, 3.8),
	build = function(object)
		for i, at in ipairs(list4) do
			object:emitter({
				bone = "t" .. i .. "_4", at = at, preset = "stars", color = v5.SPIRITH, color2 = v5.SPIRIT,
				size = { 0.15, 0.35 },
				life = { 0.8, 1.4 }, speed = { 0.1, 0.5 },
				accel = Vector3.new(0, 0.6, 0),
				rate = 0.22,
				boost = 14,
			})
		end

		pvFeet(object, pvQuad("paw", 3.3, -7.6, "hpaw", 3.4, 9.4), pvDust(2, { 0.7, 1.5 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.JadeImperialQilin = {
	key = { Special = 56 / 15, Hatch = 46 / 15 },
	boost = envelope(1.33, 2.2, 3.73, 4.3),
	build = function(object)
		object:emitter({
			bone = "head", at = { 0, -14, 42 }, box = Vector3.new(7, 4, 4), preset = "stars", color = v5.GOLDH, color2 = v5.GOLD,
			size = { 0.14, 0.32 },
			life = { 0.8, 1.3 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.5, 0), rate = 0.3, boost = 20,
		})
		object:light({
			bone = "body",
			at = { 0, 2.4, 22 },
			color = v5.JADE,
			bright = 0.35,
			range = 10,
			pulse = 0.5,
			period = 3.2,
		})
		pvFeet(object, pvQuad("foot", 4.5, -9.7, "hfoot", 4.5, 11.3), pvDust(4, { 1.1, 2.4 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.JadeHeavenbreaker = {
	key = { Special = 3.6, Hatch = 7 / 3 },
	boost = envelope(0.6, 2.27, 3.6, 4.3),
	build = function(object)
		object:emitter({
			bone = "mane", at = { 0, -15.1, 29.3 }, box = Vector3.new(8, 4, 5), preset = "stars", color = v5.TURQH, color2 = v5.TURQ,
			size = { 0.15, 0.34 },
			life = { 0.8, 1.3 }, speed = { 0.1, 0.5 }, accel = Vector3.new(0, 0.6, 0), rate = 0.3, boost = 18,
		})
		object:emitter({
			bone = "body", at = { 0, 2, 27 }, box = Vector3.new(10, 2, 20), preset = "embers", color = v5.GOLDH, color2 = v5.GOLD,
			size = { 0.15, 0.35 },
			life = { 0.7, 1.1 }, speed = { 0.5, 1.5 }, accel = Vector3.new(0, 3, 0), rate = 0.18, boost = 30,
		})
		object:light({
			bone = "chest",
			at = { 0, -12, 20 },
			color = v5.GOLD,
			bright = 0.4,
			range = 12,
			pulse = 0.5,
			period = 3.6,
		})
		pvFeet(object, pvQuad("paw", 8.1, -16.6, "hpaw", 8.7, 18), pvDust(5, { 1.5, 3.2 }))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

local v6 = {
	DUST = fromRGB(236, 214, 226), PINK = fromRGB(255, 120, 190), PINKH = fromRGB(255, 214, 236), WHITE = fromRGB(255, 250, 252), TURQ = fromRGB(84, 236, 226),
	TURQH = fromRGB(214, 255, 250), LAV = fromRGB(186, 146, 255), LAVH = fromRGB(236, 226, 255), DAWN = fromRGB(255, 200, 150), DAWNH = fromRGB(255, 238, 214),
}
local function petalDrift(object, bone, at, box, rate, boost)
	object:emitter({
		bone = bone, at = at, box = box, preset = "petals", color = v6.PINKH, color2 = v6.PINK, size = { 0.7, 1.1 },
		life = { 2.2, 3.2 }, speed = { 0.2, 0.8 }, accel = Vector3.new(0, -1.2, 0), rate = rate, boost = boost,
	})
end

def.ParadiseStag = {
	key = { Special = 2.2, Hatch = 41 / 15 },
	boost = envelope(0.47, 1, 2.2, 2.8),
	build = function(object)
		object:emitter({
			bone = "head", at = { 0, -19, 55 }, box = Vector3.new(18, 6, 6), preset = "stars", color = v6.TURQH, color2 = v6.TURQ,
			size = { 0.15, 0.35 },
			life = { 0.8, 1.3 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.5, 0), rate = 0.3, boost = 14,
		})
		petalDrift(object, "head", { 0, -19, 56 }, Vector3.new(20, 6, 6), 0.35, 8)
		pvFeet(object, pvQuad("foot", 4.8, -12, "hfoot", 4.9, 14.2), pvDust(4, { 1.4, 2.8 }, v6.DUST))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.ParadiseGriffin = {
	key = { Special = 46 / 15, Hatch = 43 / 15 },
	boost = envelope(0.53, 2, 3.07, 3.8),
	build = function(object)
		petalDrift(object, "wing2_L", { 16, 1, 45 }, Vector3.new(8, 4, 10), 0.3, 10)
		petalDrift(object, "wing2_R", { -16, 1, 45 }, Vector3.new(8, 4, 10), 0.3, 10)
		object:emitter({
			bone = "head", at = { 0, -16, 47 }, preset = "stars", color = v6.DAWNH, color2 = v6.PINK,
			size = { 0.12, 0.3 },
			life = { 0.8, 1.3 }, speed = { 0.1, 0.4 }, accel = Vector3.new(0, 0.4, 0), rate = 0.25, boost = 8,
		})
		pvFeet(object, pvQuad("fore", 5.4, -13.5, "hfoot", 5, 15), pvDust(4, { 1.4, 3 }, v6.DUST))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.ParadiseTortoise = {
	key = { Special = 2.8, Hatch = 46 / 15 },
	boost = envelope(0.67, 1.6, 2.8, 3.5),
	build = function(object)
		object:light({
			bone = "body",
			at = { 0, 0, 44 },
			color = v6.PINK,
			bright = 0.45,
			range = 16,
			pulse = 0.5,
			period = 4,
		})
		object:emitter({
			bone = "body", at = { 0, 2, 36 }, box = Vector3.new(30, 30, 6), preset = "stars", color = v6.TURQH, color2 = v6.TURQ,
			size = { 0.15, 0.35 },
			life = { 0.9, 1.5 }, speed = { 0.2, 0.6 }, accel = Vector3.yAxis, rate = 0.3, boost = 16,
		})
		petalDrift(object, "body", { 0, 0, 46 }, Vector3.new(16, 16, 4), 0.35, 12)
		pvFeet(object, {
			{ 0, "foot_L", { 14.4, -17.2, 0.3 } }, { 0.04, "hfoot_R", { -13.8, 19.6, 0.3 } },
			{ 0.5, "foot_R", { -14.4, -17.2, 0.3 } },
			{ 0.54, "hfoot_L", { 13.8, 19.6, 0.3 } },
		}, pvDust(6, { 1.8, 3.8 }, v6.DUST))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.ParadiseMoth = {
	key = { Special = 37 / 15, Hatch = 7 / 3 },
	boost = envelope(0.73, 1.6, 2.47, 3.3),
	build = function(object)
		for _, bones in ipairs({
			{ "wingF_L", 1, 4, 60 },
			{ "wingF_R", -1, 4, 60 },
			{ "wingH_L", 1, 6, 38 },
			{ "wingH_R", -1, 6, 38 },
		}) do
			object:emitter({
				bone = bones[1], at = { 20 * bones[2], bones[3], bones[4] }, box = Vector3.new(16, 2, 14), preset = "stars", color = v6.LAVH,
				color2 = v6.TURQ,
				size = { 0.15, 0.35 }, life = { 1, 1.6 }, speed = { 0.1, 0.5 },
				accel = Vector3.new(0, -0.6, 0),
				rate = 0.35,
				boost = 16,
			})
		end

		petalDrift(object, "body", { 0, 3, 50 }, Vector3.new(30, 4, 10), 0.25, 10)
		object:light({
			bone = "body",
			at = { 0, 2, 51 },
			color = v6.LAV,
			bright = 0.4,
			range = 14,
			pulse = 0.5,
			period = 3.4,
		})
	end,
}

def.ParadisePhoenix = {
	key = { Special = 46 / 15, Hatch = 2.8 },
	boost = envelope(0.53, 1.53, 3.07, 3.9),
	build = function(object)
		object:emitter({
			bone = "crest", at = { 0, -2, 54 }, box = Vector3.new(4, 4, 4), preset = "embers", color = v6.DAWNH, color2 = v6.PINK,
			size = { 0.15, 0.35 },
			life = { 0.7, 1.1 }, speed = { 0.5, 1.5 }, accel = Vector3.new(0, 3, 0), rate = 0.3, boost = 24,
		})
		petalDrift(object, "wing2_L", { 20, 5, 50 }, Vector3.new(10, 4, 10), 0.3, 12)
		petalDrift(object, "wing2_R", { -20, 5, 50 }, Vector3.new(10, 4, 10), 0.3, 12)
		object:light({
			bone = "body",
			at = { 0, -2, 30 },
			color = v6.DAWN,
			bright = 0.45,
			range = 14,
			pulse = 0.5,
			period = 3.2,
		})
		pvFeet(object, pvBiped(4, -0.5), pvDust(4, { 1.4, 2.8 }, v6.DUST))
	end,
	step = function(state, pvScan) pvFeetStep(state, pvScan) end,
}

def.ParadiseSovereign = {
	key = { Special = 5, Hatch = 13 / 3 },
	boost = envelope(1.33, 3.2, 5, 6.3),
	build = function(object)
		petalDrift(object, "head", { 0, 2, 88 }, Vector3.new(14, 8, 8), 0.45, 12)
		object:emitter({
			bone = "body", at = { 0, 8, 60 }, box = Vector3.new(12, 10, 20), preset = "stars", color = v6.TURQH, color2 = v6.TURQ,
			size = { 0.18, 0.4 },
			life = { 1, 1.6 }, speed = { 0.2, 0.6 }, accel = Vector3.new(0, 0.6, 0), rate = 0.35, boost = 20,
		})
		object:light({
			bone = "body",
			at = { 0, 6, 62 },
			color = v6.PINK,
			bright = 0.45,
			range = 16,
			pulse = 0.5,
			period = 3.8,
		})
	end,
}

function class:recOf(inst)
	for _, rec in ipairs(self.recs) do
		if rec.inst == inst then return rec end
	end
	return { inst = inst, kind = "en", sig = false, want = false }
end

local active = {}
RiftAura.Active = active

local function animIdOf(model, p: string)
	local attribute = model:GetAttribute("Anim" .. p)
	return if type(attribute) == "number" then attribute else tonumber(attribute)
end

function class:watchTrack(track)
	local number = tonumber(string.match(track.Animation and track.Animation.AnimationId or "", "%d+$") or "")
	if not number then return end
	local kind = number == animIdOf(self.model, "Special") and "Special"
		or number == animIdOf(self.model, "Hatch") and "Hatch"
		or nil
	if kind then
		self.act = { track = track, kind = kind }
		self.lastActT = -1
	end
end

function class:hookAnimator()
	local animationController = self.model:FindFirstChildOfClass("AnimationController")
	if not animationController then return end
	local function bind(animator)
		if self.animator == animator then return end
		self.animator = animator
		table.insert(
			self.conns,
			animator.AnimationPlayed:Connect(function(animationTrack)
				self:watchTrack(animationTrack)
			end)
		)
		for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
			self:watchTrack(playingAnimationTrack)
		end
	end
	local animator = animationController:FindFirstChildOfClass("Animator")
	if animator then bind(animator) end
	table.insert(self.conns, animationController.ChildAdded:Connect(function(animator)
		if animator:IsA("Animator") then bind(animator) end
	end))
end

function RiftAura.Attach(model)
	if active[model] then return active[model] end
	local riftAura = model:GetAttribute("RiftAura")
	local def2 = def[riftAura]
	if not def2 then return nil end
	local bones = {}
	for _, bone in ipairs(model:GetDescendants()) do
		if bone:IsA("Bone") and not bones[bone.Name] then bones[bone.Name] = bone end
	end
	if not bones.body and not bones.root then return nil end
	local self = setmetatable({
		model = model, tag = riftAura, def = def2, bones = bones, s = model:GetScale(), pivot0 = model:GetPivot(),
		folder = nil, anchors = {}, anchorList = {}, movers = {}, recs = {}, discs = {}, boards = {}, lights = {},
		emitters = {}, orbits = {}, infalls = {}, arcsList = {}, beams = {}, neons = {}, spins = {}, spinByName = {},
		sats = {}, oneshots = {}, conns = {}, glintList = {}, _parts = {}, _cfs = {}, tier = "off", hidden = model:GetAttribute("LocalHidden") == true,
		q = quality(), B = 0, seed = math.random() * 10, acc = math.random() * 0.05, dirty = true,
	}, class)
	local folder = Instance.new("Folder")
	folder.Name = model.Name .. "_" .. riftAura
	folder.Parent = root()
	self.folder = folder
	local success, result = pcall(def2.build, self)
	if not success then
		warn("[RiftAura] build failed for", riftAura, result)
	end

	local _, size = model:GetBoundingBox()
	self.radius = math.max(size.X, size.Y, size.Z) * 0.6 + 8
	self:hookAnimator()
	table.insert(self.conns, model:GetAttributeChangedSignal("LocalHidden"):Connect(function()
		self.hidden = model:GetAttribute("LocalHidden") == true
		self.dirty = true
	end))
	table.insert(self.conns, model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then RiftAura.Detach(model) end
	end))
	table.insert(self.conns, model.Destroying:Connect(function() RiftAura.Detach(model) end))
	active[model] = self
	self:setTier("full")
	return self
end

function RiftAura.Detach(key)
	local entry = active[key]
	if not entry then return end
	active[key] = nil
	for _, conn in ipairs(entry.conns) do
		conn:Disconnect()
	end
	for _, spin in ipairs(entry.spins) do
		pcall(function() spin.b.CFrame = spin.base end)
	end
	for _, neon in ipairs(entry.neons) do
		pcall(function() neon.p.Color = neon.base end)
	end
	if entry.folder then entry.folder:Destroy() end
end

local done = false
local elapsed = 0
function RiftAura.Start()
	if done then return end
	done = true

	local models = {}
	local modelSet = {}
	local function consider(model)
		if not model:IsA("Model") then return end

		if model:IsDescendantOf(Workspace) and not active[model] and not modelSet[model] then
			modelSet[model] = true
			table.insert(models, model)
		end
	end

	local function buildPending(position: Vector3)
		if #models == 0 then return end
		if #models > 1 then
			local distances = {}
			for _, model in ipairs(models) do
				distances[model] = if model.Parent then (model:GetPivot().Position - position).Magnitude else 0
			end
			table.sort(models, function(a, b) return distances[a] < distances[b] end)
		end
		local startTime = os.clock()
		repeat
			local instance = table.remove(models, 1)
			modelSet[instance] = nil
			if
				instance.Parent
				and instance:IsDescendantOf(Workspace)
				and not active[instance]
				and CollectionService:HasTag(instance, RiftAura.TAG)
			then
				RiftAura.Attach(instance)
			end
		until #models == 0 or os.clock() - startTime >= 0.004
	end
	for _, instance in ipairs(CollectionService:GetTagged(RiftAura.TAG)) do
		consider(instance)
	end
	CollectionService:GetInstanceAddedSignal(RiftAura.TAG):Connect(consider)
	CollectionService:GetInstanceRemovedSignal(RiftAura.TAG):Connect(function(model)
		if model:IsA("Model") then RiftAura.Detach(model) end
	end)

	Workspace.DescendantAdded:Connect(function(model)
		if
			model:IsA("Model")
			and model:GetAttribute("RiftAura")
			and CollectionService:HasTag(model, RiftAura.TAG)
			and not active[model]
		then
			consider(model)
		end
	end)

	local Lighting = game:GetService("Lighting")

	RunService.RenderStepped:Connect(function(dt)
		local currentCamera = Workspace.CurrentCamera
		if not currentCamera then return end
		local list = {}
		buildPending(currentCamera.CFrame.Position)
		local menuBlur = Lighting:FindFirstChild("MenuBlur")
		local v = menuBlur ~= nil and menuBlur:IsA("BlurEffect") and menuBlur.Enabled and menuBlur.Size > 2
		elapsed += dt
		local flag = elapsed > 3
		if flag then elapsed = 0 end
		local position = currentCamera.CFrame.Position
		local viewportSize = currentCamera.ViewportSize
		local v7 = math.tan(math.rad(currentCamera.FieldOfView) / 2)
		local list5 = {}
		local list6 = {}
		for instance, v8 in pairs(active) do
			if not instance.Parent then
				RiftAura.Detach(instance)
			elseif math.abs(instance:GetScale() - v8.s) > 0.01 then
				table.insert(list6, instance)
			else
				if flag then v8.q = quality() end
				local worldPoint = instance:GetPivot().Position + Vector3.new(0, v8.radius * 0.6, 0)
				local distance = (worldPoint - position).Magnitude
				local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
				local v9
				if viewportPoint.Z > 0.1 then
					v9 = v8.radius / (viewportPoint.Z * v7) * viewportSize.Y * 0.5
				else
					v9 = 1_000_000
				end
				local flag2 = viewportPoint.Z > -v8.radius
					and viewportPoint.X + v9 > 0
					and viewportPoint.X - v9 < viewportSize.X
					and viewportPoint.Y + v9 > 0
					and viewportPoint.Y - v9 < viewportSize.Y

				local want = (v8.hidden or not flag2 or distance > 430) and "off" or distance > 270 and "mid" or "full"

				v8._want = want
				v8._dist = distance
				table.insert(list5, v8)
			end
		end
		for _, model in ipairs(list6) do
			RiftAura.Detach(model)
			RiftAura.Attach(model)
		end
		table.sort(list5, function(a, b) return a._dist < b._dist end)
		local count = 0
		for _, item in ipairs(list5) do
			local want = item._want
			if want == "full" then
				count += 1
				if count > (if PERF_MODE() or v2 and v2.Tier() == "perf" then 2 elseif item.q < 0.8 or MOBILE_TIER() then 3 else 6) then
					want = "mid"
				end
			end

			if want == "mid" and item._dist > 110 then want = "far" end
			local isFull = item.tier == "full"
			item:setTier(want)
			if want == "full" then
				local v8 = if v then 0.05 elseif item._dist > 48 then 1 / 30 else 0.0125
				if v8 == 0 or not isFull then
					item.acc = 0
					local success, result = pcall(item.update, item, dt)
					if not success then warn("[RiftAura]", result) end
				else
					item.acc += dt
					if item.acc >= v8 - 0.001 then
						local success, result = pcall(item.update, item, item.acc)
						item.acc = 0
						if not success then warn("[RiftAura]", result) end
					end
				end
			elseif want == "mid" or want == "far" then
				item.acc += dt
				local flag2 = (item.q or 1) < 0.8
				local v8 = if want == "far" then (if flag2 then 0.2 else 0.1) elseif flag2 then 0.1 else 0.05

				if v8 <= item.acc then
					item._over = item.acc / v8
					table.insert(list, item)
				end
			end
			item:stepOneshots()
		end
		if #list > 10 then table.sort(list, function(a, b) return a._over > b._over end) end
		for i = 1, math.min(#list, 10) do
			local item = list[i]
			local success, result = pcall(item.update, item, math.min(item.acc, 0.5))
			item.acc = 0
			if not success then warn("[RiftAura]", result) end
		end
	end)
end

return RiftAura