local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(parent:WaitForChild("FxKit"))
local TitlePoses = require(parent:WaitForChild("TitlePoses"))
local TitleStances = require(parent:WaitForChild("TitleStances"))
local TitleWalks = require(parent:WaitForChild("TitleWalks"))
local TitleFaces = require(parent:WaitForChild("TitleFaces"))
local newVector3, newCFrame = Vector3.new, CFrame.new
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad, max, min, abs = math.rad, math.max, math.min, math.abs
local floor = math.floor
local function sm(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local random = Random.new()
local TitlePresence = { K = FxKit }
local class = {}
class.__index = class
local set = {}
local v
local function looks()
	v = v or require(parent:WaitForChild("TitleLooks"))
	return v
end
function TitlePresence.Has(key: string?): boolean
	return key ~= nil and looks()[key] ~= nil
end

local function yawOf(cframe: CFrame): CFrame
	local lookVector = cframe.LookVector
	return CFrame.Angles(0, math.atan2(-lookVector.X, -lookVector.Z), 0)
end

function TitlePresence.Shift(char)
	local humanoidRootPart = char:FindFirstChild("HumanoidRootPart")
	local lowerTorso = char:FindFirstChild("LowerTorso")
	if not humanoidRootPart or not lowerTorso then return Vector3.zero, nil end
	local offset = lowerTorso.Position - humanoidRootPart.Position
	local vector3 = newVector3(offset.X, 0, offset.Z)
	local magnitude = vector3.Magnitude
	if magnitude < 1.2 then return Vector3.zero, nil end
	local clamped = math.clamp((magnitude - 1.2) / 1.6, 0, 1)
	return vector3 * (clamped * clamped * (3 - clamped * 2)), lowerTorso
end
function TitlePresence.Character(char)
	local humanoidRootPart = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart or not humanoid or not char:FindFirstChild("UpperTorso") then
		return nil
	end
	local v = {
		char = char,
		hrp = humanoidRootPart,
		hum = humanoid,
		player = Players:GetPlayerFromCharacter(char),
		motors = {},
	}
	local byChildName = {}
	function v.cf(childName: string)
		local v = byChildName[childName]
		if not v or v.Parent ~= char then
			v = char:FindFirstChild(childName) or humanoidRootPart
			byChildName[childName] = v
		end
		return v.CFrame
	end
	function v.feet()
		local shift, lowerTorso = TitlePresence.Shift(char)
		return newCFrame(
			humanoidRootPart.Position + shift - newVector3(0, humanoidRootPart.Size.Y / 2 + humanoid.HipHeight, 0)
		)
			* yawOf(if lowerTorso then lowerTorso.CFrame else humanoidRootPart.CFrame)
	end
	local lastPosition
	local vector3 = Vector3.zero
	function v.step(dt: number)
		local _, lowerTorso = TitlePresence.Shift(char)
		if not lowerTorso then
			lastPosition, vector3 = nil, Vector3.zero
			return
		end
		local position = lowerTorso.Position
		if lastPosition and dt > 0 then
			local v = (position - lastPosition) / dt
			if v.Magnitude > 26 then v = v.Unit * 26 end
			vector3 = vector3:Lerp(v, (min(1, dt * 14)))
		end
		lastPosition = position
	end
	function v.vel()
		return if lastPosition then vector3 else humanoidRootPart.AssemblyLinearVelocity
	end
	function v.find()
		for childName, childName2 in pairs(TitlePoses.JOINTS) do
			local child = char:FindFirstChild(childName2)
			local child2 = child and child:FindFirstChild(childName)
			if child2 and (child2:IsA("Motor6D") or child2:IsA("AnimationConstraint")) then
				v.motors[childName] = child2
			end
		end
		local function len(childName: string, childName2: string, childName3: string, p: number)
			local child = char:FindFirstChild(childName)
			local child2 = child and child:FindFirstChild(childName2)
			local child3 = child and child:FindFirstChild(childName3)
			return if child2 and child3 then (child2.Position - child3.Position).Magnitude else p
		end
		v.legs = {
			len("RightUpperLeg", "RightHipRigAttachment", "RightKneeRigAttachment", 0.8),
			len("RightLowerLeg", "RightKneeRigAttachment", "RightAnkleRigAttachment", 0.9),
		}
	end
	v.find()
	return v
end
function TitlePresence.Actor(actor)
	local v = { actor = actor, motors = {}, scene = true }
	local lastPosition
	local vector3 = Vector3.zero
	function v.cf(key: string)
		return actor.cf[key] or actor.cf.HumanoidRootPart
	end
	function v.feet()
		local leftFoot = actor.cf.LeftFoot
		local rightFoot = actor.cf.RightFoot
		local lowerTorso = actor.cf.LowerTorso
		if not leftFoot then return lowerTorso end
		return newCFrame((leftFoot.Position + rightFoot.Position) / 2 - Vector3.new(0, 0.25, 0)) * yawOf(lowerTorso)
	end
	function v.step(dt: number)
		local position = actor.cf.LowerTorso.Position
		if lastPosition and dt > 0 then
			vector3 = vector3:Lerp((position - lastPosition) / dt, 0.4)
		end
		lastPosition = position
	end
	function v.vel()
		return if vector3.Magnitude > 400 then Vector3.zero else vector3
	end
	return v
end

function TitlePresence.Preview(actor, parent)
	local actor2 = TitlePresence.Actor(actor)
	actor2.scene = nil
	actor2.preview = true
	actor2.parent = parent
	actor2.step = nil
	function actor2.feet(): CFrame
		return CFrame.identity
	end
	function actor2.vel()
		return Vector3.zero
	end
	return actor2
end

local function store()
	local titleAuraFX = Workspace:FindFirstChild("TitleAuraFX")
	if not titleAuraFX then
		titleAuraFX = Instance.new("Folder")
		titleAuraFX.Name = "TitleAuraFX"
		titleAuraFX.Parent = Workspace
	end
	return titleAuraFX
end

local idSet = { OG = true, Owner = true, VIP = true, VIPStand = true, VIPShow = true, Hunter = true, Landlord = true }
function TitlePresence.new(src, id: string)
	local def = src and looks()[id]
	if not def then return nil end
	local self = setmetatable({
		id = id,
		src = src,
		def = def,
		c = def.c,
		l = def.l or def.c:Lerp(white, 0.5),
		stay = 0,
		stay2 = 0,
		t = 0,
		pt = 0,
		iw = 0,
		id0 = 0,
		w = 0,
		mv = 0,
		g = 1,
		gt = 1,
		hot = 0,
		vis = true,
		lift = 0,
		layers = {},
		flats = {},
		ticks = {},
		cycs = {},
		hosts = {},
		props = {},
		lights = {},
		stillT = 0,
		air = false,
		lod = 1,
	}, class)
	local m1 = def.m and def.m[1] or "mist"
	local ms = def.m and def.m[2] or 0.24
	self.m1 = m1
	self.ms = ms
	if self.m1 == "wisp" or self.m1 == "wispUp" then self.m1, self.ms = "mist", self.ms * 0.62 end
	self.folder = Instance.new("Folder")
	self.folder.Name = "Title_" .. id
	self.folder.Parent = src.parent or store()
	self.low = FxKit.Q() < 0.6
	if next(set) == nil then FxKit.Hold(true) end
	set[self] = true
	local success, result = pcall(def.build, self)
	if not success then
		warn("[TitlePresence]", id, result)
		self:Destroy()
		return nil
	end

	if not src.preview then
		local success2, result2 = pcall(function()
			require(parent:WaitForChild("TitleMotifs")).Build(self)
		end)
		if not success2 and RunService:IsStudio() then
			warn("[TitlePresence motifs]", id, result2)
		end
	end
	if def.trail ~= false then
		local trail = def.trail or { "mist", 0.16 }
		if trail[1] == "wisp" then trail = { "mist", trail[2] * 0.55 } end
		self:layer("move", "body", trail[1], 13, {
			s = trail[2],
			c = self.c,
			sp = 0.35,
			shape = "Box",
			spread = Vector2.new(30, 30),
			life = 1.1,
		})
	end
	return self
end

local dict = {
	feet = { Vector3.new(2, 0.2, 2), function(p) return p.feetCF end },
	floor = { Vector3.new(3.4, 0.1, 3.4), function(p) return p.feetCF * newCFrame(0, 0.12, 0) end },
	body = {
		Vector3.new(2.2, 4.4, 1.4),
		function(p)
			return newCFrame(p.src.cf("UpperTorso").Position - Vector3.new(0, 0.7, 0)) * p.feetCF.Rotation
		end,
	},
	chest = { Vector3.new(1.4, 1.2, 0.8), function(p) return p.src.cf("UpperTorso") end },
	head = { Vector3.one, function(p) return p.src.cf("Head") end },
	over = {
		Vector3.new(1.4, 0.2, 1.4),
		function(p)
			return newCFrame(p.src.cf("Head").Position + Vector3.new(0, 1.3, 0)) * p.feetCF.Rotation
		end,
	},
	RightHand = { Vector3.new(0.5, 0.5, 0.5), function(p) return p.src.cf("RightHand") end },
	LeftHand = { Vector3.new(0.5, 0.5, 0.5), function(p) return p.src.cf("LeftHand") end },
	above = {
		Vector3.new(4.2, 0.5, 4.2),
		function(p)
			return newCFrame(p.src.cf("UpperTorso").Position + Vector3.new(0, 2.9, 0)) * p.feetCF.Rotation
		end,
	},
	round = {
		Vector3.new(4.4, 4.2, 4.4),
		function(p)
			return newCFrame(p.src.cf("UpperTorso").Position - Vector3.new(0, 0.5, 0)) * p.feetCF.Rotation
		end,
	},
	floorw = { Vector3.new(4.2, 0.2, 4.2), function(p) return p.feetCF * newCFrame(0, 0.3, 0) end },
	back = { Vector3.new(1.6, 2, 0.2), function(p)
			return p.src.cf("UpperTorso") * newCFrame(0, 0.2, 0.9)
		end },
}
function class:host(key: string)
	local host = self.hosts[key]
	if not host then
		local entry = dict[key]
		host = { p = FxKit.Host(self.folder, self.src.cf("UpperTorso"), entry[1]), f = entry[2] }
		self.hosts[key] = host
	end
	return host.p
end

function class:layer(p: string, p2: string, p3: string, p4: number, options)
	options = options or {}
	options.c = options.c or self.c
	if self.low and options.second then return nil end
	options.second = nil
	local result = FxKit.Emit(self:host(p2), p3, options)
	table.insert(self.layers, { e = result, r = p4 * FxKit.Q(), k = p, last = -1, f = options.gate })
	return result
end
function class:raw(p: string, p2: string, p3: number, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Rate = 0
	particleEmitter.Parent = self:host(p2)
	table.insert(self.layers, { e = particleEmitter, r = p3 * FxKit.Q(), k = p, last = -1 })
	return particleEmitter
end

function class:flat(p: string, state, fn)
	state.cf = state.cf or self.src.feet()
	state.a = 0
	state.c = state.c or self.c
	local flat = { f = FxKit.Flat(self.folder, state), k = p, fn = fn, on = false, sz = tonumber(state.size) or 4 }
	table.insert(self.flats, flat)
	return flat
end
function class:tick(tick)
	table.insert(self.ticks, tick)
end

function class:cyc(p: number, p2: number, fn)
	table.insert(self.cycs, { p = p, a = p2, fn = fn, n = -1 })
end
function class:every(p: string, p2: number, p3: number, callback)
	local v = p2 * random:NextNumber()
	self:tick(function(object, _, p4)
		if object:W(p) < 0.35 then return end
		v -= p4
		if v <= 0 then
			v = p2 + p3 * random:NextNumber()
			callback(object)
		end
	end)
end
function class:light(p: string, p2: string, color: Color3, p3: number, range: number)
	if self.low then return end
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 0
	pointLight.Range = range
	pointLight.Shadows = false
	pointLight.Parent = self:host(p2)
	table.insert(self.lights, { l = pointLight, k = p, b = p3 })
	return pointLight
end

function class:box(size: Vector3, color: Color3, p, items)
	local titleProp = Instance.new("Part")
	titleProp.Name = "TitleProp"
	titleProp.Anchored = true
	titleProp.CanCollide = false
	titleProp.CanQuery = false
	titleProp.CanTouch = false
	titleProp.CastShadow = false
	titleProp.Massless = true
	local material = p or Enum.Material.SmoothPlastic
	titleProp.Size = size
	titleProp.Color = color
	titleProp.Material = material
	if items then
		for k, item in pairs(items) do
			titleProp[k] = item
		end
	end
	titleProp.CFrame = newCFrame(0, -500, 0)
	titleProp.LocalTransparencyModifier = 1
	titleProp.Parent = self.folder
	table.insert(self.props, titleProp)
	return titleProp
end
function class:alpha(props, value: number)
	local localTransparencyModifier = 1 - math.clamp(value, 0, 1)
	for _, item in ipairs(props) do
		if abs(item.LocalTransparencyModifier - localTransparencyModifier) > 0.01 then
			item.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end
function class:ball(p: number, color: Color3, p2, scale: Vector3?)
	local titleProp = self:box(newVector3(p, p, p), color, p2)
	if scale then
		local specialMesh = Instance.new("SpecialMesh")
		specialMesh.MeshType = Enum.MeshType.Sphere
		specialMesh.Scale = scale
		specialMesh.Parent = titleProp
	else
		titleProp.Shape = Enum.PartType.Ball
	end
	return titleProp
end

function class:spear(p: number, color: Color3, _: number?)
	local wedge, smoothPlastic = Enum.PartType.Wedge, Enum.Material.SmoothPlastic
	local color2 = Color3.fromRGB(226, 230, 244):Lerp(color, 0.25)
	local titleProp = self:box(
		newVector3(0.16, 0.16, p * 0.74),
		color:Lerp(Color3.fromRGB(196, 176, 168), 0.45),
		smoothPlastic
	)
	local titleProp2 = self:box(Vector3.new(0.34, 0.34, 0.26), color:Lerp(black, 0.12), Enum.Material.Metal)
	local z, z2 = p * 0.24, p * 0.08
	local titleProp3 = self:box(newVector3(0.12, 0.26, z), color2, smoothPlastic, { Shape = wedge, Reflectance = 0.12 })
	local titleProp4 = self:box(newVector3(0.12, 0.26, z), color2, smoothPlastic, { Shape = wedge, Reflectance = 0.12 })
	local titleProp5 = self:box(newVector3(0.12, 0.26, z2), color2, smoothPlastic, { Shape = wedge })
	local titleProp6 = self:box(newVector3(0.12, 0.26, z2), color2, smoothPlastic, { Shape = wedge })
	local titleProp7 = self:box(newVector3(0.16, 0.09, z * 0.72), color, Enum.Material.Neon)
	local v = -p * 0.26
	return {
		parts = { titleProp, titleProp2, titleProp3, titleProp4, titleProp5, titleProp6, titleProp7 },
		set = function(cframe: CFrame)
			titleProp.CFrame, titleProp2.CFrame = cframe * newCFrame(0, 0, p * 0.13), cframe * newCFrame(0, 0, v + z2)
			titleProp3.CFrame, titleProp4.CFrame = cframe * newCFrame(0, 0.13, v - z / 2), cframe * newCFrame(0, -0.13, v - z / 2) * CFrame.Angles(0, 0, math.pi)
			titleProp5.CFrame, titleProp6.CFrame = cframe * newCFrame(0, 0.13, v + z2 / 2) * CFrame.Angles(0, math.pi, 0), cframe * newCFrame(0, -0.13, v + z2 / 2) * CFrame.Angles(0, math.pi, math.pi)
			titleProp7.CFrame = cframe * newCFrame(0, 0, v - z * 0.3)
		end,
	}
end
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
function class:ground()
	if not self.gc then
		self.gc, self.gv = Color3.fromRGB(110, 104, 128), ""
		if self.src.preview then
			self.gc = self.gc:Lerp(self.c or self.gc, 0.35)
			return self.gc, self.gv
		end
		local filterDescendantsInstances = { store() }
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then table.insert(filterDescendantsInstances, player.Character) end
		end
		if self.src.char then table.insert(filterDescendantsInstances, self.src.char) end
		if Workspace:FindFirstChild("Effects") then
			table.insert(filterDescendantsInstances, Workspace.Effects)
		end
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = Workspace:Raycast(
			self.src.cf("LowerTorso").Position,
			Vector3.new(0, -30, 0),
			raycastParams
		)
		if raycastResult and raycastResult.Instance:IsA("BasePart") then
			self.gc, self.gv = raycastResult.Instance.Color, raycastResult.Instance.MaterialVariant
		end
	end
	return self.gc, self.gv
end

function class:stones(count: number, p: number, p2: number, p3: number, options)
	options = options or {}
	if self.low then count = math.ceil(count * 0.5) end
	local result = {}
	for i = 1, count do
		local size = newVector3(random:NextNumber(0.6, 1.2), random:NextNumber(0.5, 1), random:NextNumber(0.6, 1.2))
			* p3
		result[i] = {
			p = self:box(size, white, Enum.Material.Plastic),
			a = (i + random:NextNumber(-0.3, 0.3)) / count * 2 * math.pi,
			r = p * random:NextNumber(0.8, 1.2),
			h = random:NextNumber(0.4, 1) * p2,
			sp = random:NextNumber(0.5, 1.2) * (options.spin or 0.5),
			q = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6)),
			ph = random:NextNumber(0, 6),
		}
	end
	local dict = {}
	for i, v in ipairs(result) do
		dict[i] = v.p
	end
	local flag = false
	self:tick(function(object, p, _)
		local result2 = object:W("idle")
		if result2 < 0.01 then
			if flag then
				flag = false
				object:alpha(dict, 0)
			end
			return
		end
		if not flag then
			flag = true
			object.gc = nil
			local ground, materialVariant = object:ground()
			for i, v in ipairs(result) do
				local p4, p5 = v.p, v.p
				if options.c then
					p4.Color = ground:Lerp(options.c, 0.35)
				else
					p4.Color = ground:Lerp(white, if i % 2 == 0 then 0.14 else 0.32)
				end
				p5.MaterialVariant = materialVariant
			end
			object:alpha(dict, 1)
		end
		local position = object.feetCF.Position

		local position2
		if object.src.char and object.src.player and object.src.player == Players.LocalPlayer then
			position2 = Workspace.CurrentCamera.CFrame.Position
		end
		local maxDistance
		if position2 and Players.LocalPlayer:GetAttribute("ThrowMode") == "aiming" then
			maxDistance = (object.src.cf("UpperTorso").Position - position2).Magnitude + 0.4
		else
			maxDistance = 0
		end
		if position2 then
			for _, v in ipairs(result) do
				local distance = (v.p.Position - position2).Magnitude
				local localTransparencyModifier
				if distance < maxDistance then
					localTransparencyModifier = 1
				else
					localTransparencyModifier = 1 - math.clamp((distance - 4) / 2.5, 0, 1)
				end
				if abs(v.p.LocalTransparencyModifier - localTransparencyModifier) > 0.02 then
					v.p.LocalTransparencyModifier = localTransparencyModifier
				end
			end
		end
		for i, v in ipairs(result) do
			local product = (if options.u then options.u(object, object.pt, i) else 1) * result2
			local angle = v.a + p * v.sp
			local product2 = v.r * (if options.pull then 1 - 0.6 * options.pull(object, object.pt) else 1)
			v.p.CFrame = newCFrame(
				position
					+ newVector3(
						cos(angle) * product2,
						-0.35 + (0.35 + v.h) * product + sin(p * 1.7 + v.ph) * 0.16 * product,
						sin(angle) * product2
					)
			)
				* v.q
				* CFrame.Angles(p * v.sp * 0.7, p * v.sp, 0)
		end
	end)
	return result
end

local childNames = {
	"UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm",
	"LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg",
	"LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot",
}
function class:ghosts(p: number, p2: number, color: Color3, options)
	options = options or {}
	local char = self.src.char or self.src.actor and self.src.actor.model
	local list = {}
	for i = 1, if self.low then 1 else p do
		local v = { t = 9, parts = {} }
		for _, childName in ipairs(childNames) do
			local part = char and char:FindFirstChild(childName)
			if part and part:IsA("BasePart") then
				local titleGhost = part:Clone()
				for _, specialMesh in ipairs(titleGhost:GetChildren()) do
					if not specialMesh:IsA("SpecialMesh") then specialMesh:Destroy() end
				end
				titleGhost.Name = "TitleGhost"
				titleGhost.Anchored = true
				titleGhost.CanCollide = false
				titleGhost.CanQuery = false
				titleGhost.CanTouch = false
				titleGhost.CastShadow = false
				titleGhost.Archivable = false
				if titleGhost:IsA("MeshPart") then titleGhost.TextureID = "" end
				local forceField = Enum.Material.ForceField
				local cframe = newCFrame(0, -500, 0)
				titleGhost.Material = forceField
				titleGhost.Color = color
				titleGhost.Transparency = 0
				titleGhost.LocalTransparencyModifier = 1
				titleGhost.CFrame = cframe
				titleGhost.Size *= 0.965
				titleGhost.Parent = self.folder
				v.parts[childName] = titleGhost
			end
		end
		list[i] = v
	end
	local v = 0
	self:tick(function(p, _, amount)
		for _, item in ipairs(list) do
			if item.t < p2 then
				item.t += amount
				local product = max(0, 1 - item.t / p2) * p.g * (options.a or 1)
				for k, part in pairs(item.parts) do
					if item.v then part.CFrame += item.v * amount end
					part.LocalTransparencyModifier = 1
						- product * min(1, max(0, (part.Position - p.src.cf(k).Position).Magnitude - 0.16) * 2.6)
				end
				if item.t >= p2 then
					for _, part in pairs(item.parts) do
						part.CFrame = newCFrame(0, -500, 0)
					end
				end
			end
		end
	end)
	return function(vector3: Vector3?, color: Color3?, vector3_2: Vector3?)
		v = v % #list + 1
		local item = list[v]
		item.t = 0
		item.v = vector3_2
		for k, part in pairs(item.parts) do
			part.CFrame = self.src.cf(k) + (vector3 or Vector3.zero)
			if color then part.Color = color end
		end
	end
end

local functions = {}
function functions.jump(object, _)
	local feetCF = object.feetCF
	FxKit.Burst(object.folder, feetCF * newCFrame(0, 0.2, 0), {
		{ object.m1, 8, { s = object.ms * 1.3, spread = Vector2.new(46, 46), sp = 1.3 } },
		{ "streak", 8, { s = 0.7, spread = Vector2.new(14, 14), sp = 0.5 } },
		{ "smoke", 3, { s = 0.09, spread = Vector2.new(80, 80), sp = 0.8, c = object:ground():Lerp(white, 0.3) } },
	}, { c = object.c, l = object.l, life = 2 })
end
function functions.land(object, p)
	local clamped = math.clamp((p and p.v or 40) / 60, 0.5, 1.6)
	local feetCF = object.feetCF
	FxKit.Burst(object.folder, feetCF * newCFrame(0, 0.2, 0), {
		{ object.m1, clamped * 10, { s = object.ms * (clamped * 0.5 + 0.9), spread = Vector2.new(86, 86), sp = 1.4 } },
		{
			"smoke",
			4,
			{ s = clamped * 0.1, spread = Vector2.new(86, 86), sp = 1.2, c = object:ground():Lerp(white, 0.3) },
		},
		{ "spark", 6, { s = 0.5, spread = Vector2.new(80, 80), sp = 0.6 } },
	}, { c = object.c, l = object.l, life = 2 })
	if clamped > 0.75 then
		FxKit.Shock(object.folder, feetCF * newCFrame(0, 0.15, 0), {
			r0 = 0.6,
			r = clamped * 4,
			dur = 0.4,
			c = object.l,
			a = 0.6,
			b = 2,
		})
	end
	if object.def.heavy and clamped > 0.6 then
		FxKit.Crack(object.folder, feetCF, { r = clamped * 2.4, c = object.c, hold = 1.2 })
	end
end
function functions.swing(data, _)
	local result = data.src.cf("UpperTorso")
	FxKit.Slash(
		data.folder,
		result * CFrame.Angles(random:NextNumber(-0.6, 0.6), random:NextNumber(0, 6.28), random:NextNumber(-0.5, 0.5)),
		{ r = 2.8, c = data.c, l = data.l, sweep = 2.6, dur = 0.18 }
	)
end
function functions.impact(data, p)
	local position = p and p.at or data.src.cf("RightHand").Position
	FxKit.Burst(data.folder, newCFrame(position), {
		{ data.m1, 6, { s = data.ms * 1.3, sp = 1.4 } },
		{ "spark", 8, { s = 0.6 } },
	}, { c = data.c, l = data.l, life = 2 })
end
function functions.prepare(object)
	FxKit.Burst(object.folder, object:host("body").CFrame, {
		{ "streak", 16, { s = 0.5, shape = "Sphere", surface = true, inward = true, sp = 0.12, life = 1.4 } },
	}, { c = object.c, size = Vector3.new(7, 7, 7), life = 2 })
end

function functions.ready(object)
	local feetCF = object.feetCF
	FxKit.Shock(object.folder, feetCF * newCFrame(0, 0.15, 0), {
		r0 = 0.6,
		r = 4.6,
		dur = 0.5,
		c = object.l,
		a = 0.6,
		b = 2,
	})
	FxKit.Burst(object.folder, feetCF * newCFrame(0, 0.2, 0), {
		{ object.m1, 9, { s = object.ms * 1.2, spread = Vector2.new(80, 80), sp = 1.5 } },
		{ "spark", 10, { s = 0.6, spread = Vector2.new(60, 60), sp = 0.8 } },
		{ "smoke", 3, { s = 0.1, spread = Vector2.new(86, 86), sp = 1, c = object:ground():Lerp(white, 0.3) } },
	}, { c = object.c, l = object.l, life = 2 })
	if object.def.heavy then
		FxKit.Crack(object.folder, feetCF, { r = 3, c = object.c, hold = 1.4 })
	end
end
local byKind = { jump = 4, land = 7, impact = 5, prepare = 0, swing = 3, ready = 13, show = 18 }
local function motif(data, kind: string, p)
	local mot, v = data.mot, byKind[kind] or 0
	if not mot or v == 0 then return end
	if mot.mode == "motifOnce" then v = math.ceil(v * 0.4) end
	local v2
	if kind == "impact" and p and p.at then
		v2 = newCFrame(p.at)
	elseif kind == "swing" then
		v2 = data.src.cf("UpperTorso")
	else
		v2 = data.feetCF * newCFrame(0, 0.5, 0)
	end
	local isMotifOnce = mot.mode == "motifOnce"
	FxKit.Burst(data.folder, v2, {
		{
			mot.mode,
			v,
			{
				tex = mot.tex, s = mot.s * random:NextNumber(0.9, 1.15), c = mot.c, l = mot.l, b = 0.75, sp = if isMotifOnce
					then 1
					elseif kind == "ready" or kind == "show" then 4.4
					else 3,
				spread = Vector2.new(68, 68), life = if isMotifOnce then 1 else 0.8,
				set = {
					Acceleration = newVector3(0, if isMotifOnce then 0 else -(mot.g or 3), 0),
					LightEmission = mot.le or 0.25,
					Drag = 1.4,
				},
			},
		},
	}, { size = if isMotifOnce then Vector3.new(4, 2.6, 4) else Vector3.new(1.6, 0.6, 1.6), life = 4 })
end
local dict2 = { ready = 1, show = 1, prepare = 0.9, jump = 1, land = 0.7, swing = 0.6, impact = 0.8, air = 0.8 }

local volumes = {
	ready = { 108611771196011, 0.95, 1.61, 0.55 },
	on = { 130040579679191, 28.7, 29.75, 0.6 },
	stars = { 130040579679191, 30.05, 30.75, 0.4 },
}
local function say(key: string)
	local volume = volumes[key]
	local SoundService = game:GetService("SoundService")
	local sound = Instance.new("Sound")
	local name = "TitleSay_" .. key
	local soundId = "rbxassetid://" .. volume[1]
	local volume2 = volume[4]
	local numberRange = NumberRange.new(volume[2], volume[3])
	sound.Name = name
	sound.SoundId = soundId
	sound.Volume = volume2
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = numberRange
	local sfx = SoundService:FindFirstChild("SFX")
	if sfx and sfx:IsA("SoundGroup") then sound.SoundGroup = sfx end
	sound.Parent = SoundService
	sound.TimePosition = volume[2]
	sound:Play()
	task.delay(4, function() sound:Destroy() end)
end
if RunService:IsClient() and RunService:IsRunning() and Players.LocalPlayer then
	local localPlayer = Players.LocalPlayer
	local startTime = os.clock()
	local title = Players.LocalPlayer:GetAttribute("Title")
	localPlayer:GetAttributeChangedSignal("Title"):Connect(function()
		local localPlayerTitle = localPlayer:GetAttribute("Title")
		if
			(localPlayerTitle or "") ~= (title or "")
			and (localPlayerTitle or "") ~= ""
			and localPlayer:GetAttribute("DataLoaded")
			and os.clock() - startTime > 10
		then
			pcall(say, "on")
		end
		title = localPlayerTitle or ""
	end)
end
function class:Event(key: string, p)
	if self.dead or not self.vis or self.g < 0.05 then return end
	if
		key == "ready"
		and Players.LocalPlayer
		and self.src.char ~= nil
		and self.src.char == Players.LocalPlayer.Character
	then
		pcall(say, "ready")
		if self.id:find("Celestial") or self.id:find("Transcend") or self.id:find("Sovereign") then
			pcall(say, "stars")
		end
	end
	self.hot = max(self.hot, dict2[key] or 0.5)
	if not self.feetCF then return end
	local callback = self.def.on and self.def.on[key] or functions[key]
	if callback and self.lod > 0.5 then
		local success, result = pcall(callback, self, p)
		if not success and RunService:IsStudio() then
			warn("[TitlePresence]", self.id, key, result)
		end
	end
	if self.lod > 0.5 then pcall(motif, self, key, p) end
end

function class:Veil(position: Vector3, p: number, flag: boolean?)
	if self.src.char == nil or self.src.player == nil or self.src.player ~= Players.LocalPlayer then
		return 1
	end
	local cframePosition = Workspace.CurrentCamera.CFrame.Position
	local vector = position - cframePosition
	local vector_2 = self.src.cf("UpperTorso").Position - cframePosition
	if flag then
		vector = newVector3(vector.X, 0, vector.Z)
		vector_2 = newVector3(vector_2.X, 0, vector_2.Z)
	end

	local v = 0.1 + 0.9 * sm((vector.Magnitude - p * 0.6) / (p * 0.7))
	local dot = vector_2:Dot(vector_2)
	if dot < 0.01 then return v end
	local ratio = vector:Dot(vector_2) / dot
	if ratio < 0.97 and Players.LocalPlayer:GetAttribute("ThrowMode") == "aiming" then return 0 end
	if ratio <= 0 or ratio >= 1 then return v end

	local v2 = 0.1 + 0.9 * sm(((vector - vector_2 * ratio).Magnitude - p * 0.35) / (p * 0.65))
	return (min(v, 1 - (1 - v2) * sm((1 - ratio) / 0.18)))
end
function class:W(kind: string)
	if kind == "aura" then
		return self.g
			* (max(self.iw, self.stay2, 0.6 * (self.rw or 0), 0.95 * (self.dw or 0)) * 0.7 + 0.3)
			* (1 - 0.35 * self.mv)
	elseif kind == "aura2" then
		return self.g * max(self.iw, self.stay2, 0.85 * (self.rw or 0), 0.8 * (self.dw or 0))
	elseif kind == "idle" then
		return max(self.iw, self.stay) * self.g
	elseif kind == "seat" then
		return self.iw * self.g
	elseif kind == "move" then
		return self.mv * self.g
	elseif kind == "hot" then
		return self.hot * self.g
	end
	return self.g * (1 - 0.35 * self.mv)
end

local action = Enum.AnimationPriority.Action.Value
local function free(state)
	local src = state.src
	if src.preview then return true end
	if src.scene then return false end
	local hum, hrp, char, player = src.hum, src.hrp, src.char, src.player
	if player == Players.LocalPlayer and (player:GetAttribute("ThrowMode") or "idle") ~= "idle" then
		return false
	end
	if not hrp.Parent or hum.Health <= 0 or hum.Sit then return false end
	if
		player
		and (
			player:GetAttribute("IsThrowing") == true
			or player:GetAttribute("IsTraining") == true
			or player:GetAttribute("InThrowCinematic") == true
		)
	then
		return false
	end
	if char:GetAttribute("TrainSpecial") == true then return false end

	local spearDrawn = char:GetAttribute("SpearDrawn") == true
	if state.dr ~= spearDrawn then
		if state.dr ~= nil and player then state.drT = state.t + 1.45 end
		state.dr = spearDrawn
	end
	if state.drT and state.t < state.drT then return false end
	local assemblyLinearVelocity = hrp.AssemblyLinearVelocity
	if hum.MoveDirection.Magnitude > 0.05 then
		src.md = true
		return false
	end
	if
		hum.Jump
		or hum.PlatformStand
		or abs(assemblyLinearVelocity.Y) > 14
		or newVector3(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z).Magnitude > 45
	then
		return false
	end

	if not src.md and player ~= Players.LocalPlayer and (state.psp or 0) > min(9, hum.WalkSpeed * 0.6) then
		return false
	end
	if player and hum.FloorMaterial == Enum.Material.Air and state.t - (state.airT or 0) > 0.3 then
		return false
	end
	if state.acT and state.acT > state.t then return state.acR end

	state.acT, state.acR = state.t + 0.18, true
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
			if
				playingAnimationTrack.Priority.Value >= action
				and playingAnimationTrack.Priority ~= Enum.AnimationPriority.Core
				and playingAnimationTrack.WeightTarget > 0.1
				and playingAnimationTrack.Length > 0
			then
				state.acR = false
				break
			end
		end
	end

	return state.acR
end

function class:step(amount: number)
	local src = self.src
	if src.hrp and not src.hrp.Parent then return end
	if src.step then src.step(amount) end
	self.t += amount
	self.feetCF = src.feet()
	local vel = src.vel()
	local magnitude = newVector3(vel.X, 0, vel.Z).Magnitude
	self.psp = (self.psp or 0) + (magnitude - (self.psp or 0)) * min(1, amount / 0.32)
	self.mv += ((self.w > 0.5 and self.stillT > 0.5 and 0 or math.clamp(magnitude / 15, 0, 1)) - self.mv)
		* min(1, amount * 7)
	self.hot = max(0, self.hot - amount * 1.4)
	self.g += (self.gt * (self.vis and 1 or 0) - self.g) * min(1, amount * (self.vis and 5 or 14))

	if src.hum and self.vis then
		local isAir = src.hum.FloorMaterial == Enum.Material.Air
		if isAir then self.airV = min(self.airV or 0, vel.Y) end
		if isAir ~= self.air then
			self.air = isAir
			if isAir then
				self.airT = self.t
				self.airV = 0
				if vel.Y > 18 then self:Event("jump") end
			elseif self.t - (self.airT or 0) > 0.28 then
				self:Event("land", { v = -(self.airV or 0) })
			end
		end
	end

	local v = self.vis and free(self)

	local flag = self.drT ~= nil and self.t < self.drT
	self.dw = (self.dw or 0)
		+ ((self.drT and self.t < self.drT + 1.1 and magnitude < 1.2 and 1 or 0) - (self.dw or 0)) * min(1, amount * 6)
	self.stillT = if v then self.stillT + amount elseif flag then 0.45 else 0
	local v2 = if self.stillT > 0.5 then 1 else 0
	if v2 == 1 then
		self.w = min(1, self.w + amount / 0.75)
	else
		self.w = max(0, self.w - amount / 0.2)
	end
	self.iw = sm(self.w)
	local flag2 = idSet[self.id] == true
	self.stay += (((flag2 or src.scene) and 0 or 1) - self.stay) * min(1, amount * 3)
	self.stay2 += (1 - self.stay2) * min(1, amount * 3)
	if self.w > 0 or not flag2 then
		self.pt += amount
	else
		self.pt = 0
	end
	self:_line(amount)
	self:_walk(amount, magnitude)
	if self.face == nil then
		local success, result = pcall(TitleFaces.new, self, FxKit)
		self.face = if success and result then result else false
	end
	if self.face then self.face:step(amount) end

	self.lift += (
		max(
			(TitlePoses.Float[self.id] or 0) * self.iw,
			(self.rf or 0) * (self.rw or 0),
			((TitleWalks[self.id] or {}).f or 0) * sm(self.ww or 0)
		)
		- self.lift
	)
		* min(1, amount * 12)
	if self.g < 0.02 and not self.vis then
		if not self.off then
			self.off = true
			for _, layer in ipairs(self.layers) do
				layer.e.Rate = 0
				layer.last = 0
			end
			for _, flat in ipairs(self.flats) do
				if flat.on then
					flat.on = false
					flat.f:Set({ a = 0 })
				end
			end
			for _, light in ipairs(self.lights) do
				light.l.Brightness = 0
			end
			self:alpha(self.props, 0)
		end
		return
	end
	self.off = false
	if src.preview then
		for _, host in pairs(self.hosts) do
			host.p.CFrame = host.f(self)
		end
		for _, tick in ipairs(self.ticks) do
			tick(self, self.t, amount)
		end
		return
	end
	for _, host in pairs(self.hosts) do
		host.p.CFrame = host.f(self)
	end
	local isLocalPlayer = src.char ~= nil and src.player ~= nil and src.player == Players.LocalPlayer
	local dict = {
		base = self:W("base"),
		seat = self:W("seat"),
		idle = self:W("idle"),
		move = self:W("move"),
		hot = self:W("hot"),
		aura = self:W("aura"),
		aura2 = self:W("aura2"),
	}
	for _, layer in ipairs(self.layers) do
		local v3 = layer.r * dict[layer.k] * self.lod
		if layer.f then v3 *= layer.f(self, self.pt) end
		if v3 < 0.25 then v3 = 0 end
		if abs(v3 - layer.last) > max(layer.last, 0.5) * 0.06 or v3 == 0 and layer.last ~= 0 then
			layer.last = v3
			layer.e.Rate = v3
		end
	end
	for _, flat in ipairs(self.flats) do
		local entry = dict[flat.k]
		if entry > 0.01 then
			local result = flat.fn(self, self.pt, flat.f)
			if result and isLocalPlayer and result.cf.UpVector.Y < 0.7 and result.cf.UpVector.Y > -0.7 then
				result.a = (result.a or 1) * self:Veil(result.cf.Position, (result.size or flat.sz) * 0.3)
			end
			if result then
				result.a = (result.a or 1) * entry
				flat.on = true
				flat.f:Set(result)
			elseif flat.on then
				flat.on = false
				flat.f:Set({ a = 0 })
			end
		elseif flat.on then
			flat.on = false
			flat.f:Set({ a = 0 })
		end
	end
	for _, light in ipairs(self.lights) do
		light.l.Brightness = light.b * dict[light.k]
	end
	for _, tick in ipairs(self.ticks) do
		tick(self, self.t, amount)
	end
	if self.iw > 0.6 then
		for _, cyc in ipairs(self.cycs) do
			local rounded = math.floor((self.pt - cyc.a) / cyc.p)
			if rounded ~= cyc.n then
				local flag3 = cyc.n == -1 and self.pt - cyc.a - rounded * cyc.p > 0.2
				cyc.n = rounded
				if rounded >= 0 and not flag3 then pcall(cyc.fn, self) end
			end
		end
	else
		for _, cyc in ipairs(self.cycs) do
			cyc.n = -1
		end
	end
end
function class:SetVisible(vis: boolean)
	self.vis = vis
end
function class:SetGain(gt: number)
	self.gt = gt
end
function class:Destroy(flag: boolean?)
	if self.dead then return end
	self.dead = true
	set[self] = nil
	if self.face then
		self.face:Destroy()
		self.face = false
	end
	if self.hush then
		self.hush.Volume = self.hushV
		self.hush = nil
	end
	if self.rode then
		for _, v in ipairs(self.rode) do
			if v.Parent then v.Transform = CFrame.identity end
		end
		self.rode = nil
	end
	if next(set) == nil then FxKit.Hold(false) end
	for _, layer in ipairs(self.layers) do
		layer.e.Rate = 0
	end
	self:alpha(self.props, 0)
	if flag then
		for _, flat in ipairs(self.flats) do
			flat.f:Destroy()
		end
		for _, light in ipairs(self.lights) do
			light.l:Destroy()
		end
		task.delay(1.6, function() self.folder:Destroy() end)
	else
		self.folder:Destroy()
	end
end

local GraphicsTier = require(script.Parent:WaitForChild("GraphicsTier"))
local function rest(instance)
	local src = instance.src
	if
		src.preview
		or src.scene
		or not src.char
		or src.player ~= nil and src.player == Players.LocalPlayer
		or not instance.feetCF
	then
		return 0
	end
	local cframe = Workspace.CurrentCamera.CFrame
	local offset = instance.feetCF.Position + Vector3.new(0, 3, 0) - cframe.Position
	local magnitude = offset.Magnitude
	if magnitude > 24 and offset:Dot(cframe.LookVector) < magnitude * 0.2 then return 1 / 6 end
	local titleGap = GraphicsTier.Get().titleGap or 1
	if magnitude < 40 then
		return if titleGap > 1 then 0.011 * titleGap else 0
	elseif magnitude < 80 then
		return 0.02 * titleGap
	end
	return 0.034 * titleGap
end
RunService.RenderStepped:Connect(function(dt)
	dt = min(dt, 0.1)
	for instance in pairs(set) do
		if instance.src.char and not instance.src.char:IsDescendantOf(Workspace) then
			instance:Destroy()
		else
			instance.owed = (instance.owed or 0) + dt
			if not (instance.owed < rest(instance) - 0.002) then
				local owed = min(instance.owed, 0.2)
				instance.owed = 0
				local success, result = pcall(instance.step, instance, owed)
				if not success and not instance.told then
					instance.told = true
					warn("[TitlePresence]", instance.id, result)
				end
			end
		end
	end
end)

local set2 = { RightShoulder = true, RightElbow = true, RightWrist = true }
local set3 = { LeftShoulder = true, LeftElbow = true, LeftWrist = true }
local function ends(motor6D)
	if motor6D:IsA("Motor6D") then return motor6D.C0, motor6D.C1 end
	local attachment0, attachment1 = motor6D.Attachment0, motor6D.Attachment1
	return
		if attachment0 then attachment0.CFrame else CFrame.identity,
		if attachment1 then attachment1.CFrame else CFrame.identity
end
local function rot(cframe: CFrame): CFrame
	return cframe - cframe.Position
end
local function between(vector: Vector3, vector3: Vector3): CFrame
	local dot = math.clamp(vector:Dot(vector3), -1, 1)
	if dot > 0.9999 then return CFrame.identity end
	local cross = vector:Cross(vector3)
	if dot < -0.9999 or cross.Magnitude < 0.0001 then
		local cross2 = vector:Cross(Vector3.xAxis)
		if cross2.Magnitude < 0.01 then cross2 = vector:Cross(Vector3.yAxis) end
		return CFrame.fromAxisAngle(cross2.Unit, math.pi)
	end
	return CFrame.fromAxisAngle(cross.Unit, math.acos(dot))
end

local function weapon(src, key: string)
	local child = src.char:FindFirstChild(key .. "Hand")
	local motor6D = child and child:FindFirstChild(key == "Right" and "SpearGrip" or "SpearGripL")
	if not motor6D or not motor6D:IsA("Motor6D") or motor6D.Part0 ~= child or not motor6D.Part1 then
		return nil
	end
	src.wp = src.wp or {}
	local v = src.wp[key]
	if not v or v.h ~= motor6D.Part1 then
		v = { h = motor6D.Part1, len = 0.5, tail = 0.5 }
		local model = motor6D.Part1:FindFirstAncestorOfClass("Model")
		for _, part in ipairs(model and model:GetDescendants() or {}) do
			if part:IsA("BasePart") and part.Transparency < 0.95 then
				local localCFrame = v.h.CFrame:ToObjectSpace(part.CFrame)
				local halfSize = part.Size / 2
				local _, _, _, _, _, _, _, _, _, r20, r21, r22 = localCFrame:GetComponents()
				local sum = abs(r20) * halfSize.X + abs(r21) * halfSize.Y + abs(r22) * halfSize.Z
				v.len, v.tail = max(v.len, sum - localCFrame.Z), max(v.tail, sum + localCFrame.Z)
			end
		end
		src.wp[key] = v
	end
	local total = v.len + v.tail
	v.g = motor6D
	v.total = total
	return v
end

local function sane(transform: CFrame): boolean
	local position = transform.Position + transform.XVector + transform.YVector
	return position.X == position.X
		and position.Y == position.Y
		and position.Z == position.Z
		and transform.Position.Magnitude < 60
end
local function setJ(state, state2, transform: CFrame)
	if sane(transform) then
		state2.Transform = transform
	elseif not state.told3 then
		state.told3 = true
		warn("[TitlePresence] bad joint", state.id, state2.Name)
	end
end

local function reach(
	src,
	cframe: CFrame,
	p: string,
	vector3: Vector3,
	unit: Vector3,
	position: Vector3,
	vector: Vector3,
	flag: boolean?,
	p2
)
	local motor = src.motors[p .. "Shoulder"]
	local motor2 = src.motors[p .. "Elbow"]
	local motor3 = src.motors[p .. "Wrist"]
	if not motor or not motor2 or not motor3 then return nil end
	local v, v2 = ends(motor)
	local v3, v4 = ends(motor2)
	local v5, v6 = ends(motor3)
	local position2 = (cframe * v).Position
	local distance = (v3.Position - v2.Position).Magnitude
	local distance2 = (v5.Position - v4.Position).Magnitude
	local currentVector3 = vector3
	local cframe2, cframe3, cframe4
	for _ = 1, 3 do
		local difference = currentVector3 - position2
		local magnitude = math.clamp(difference.Magnitude, 0.25, (distance + distance2) * 0.995)
		local unit2 = difference.Unit
		local difference2 = vector - unit2 * vector:Dot(unit2)
		local v7 = if difference2.Magnitude > 0.001 then difference2.Unit else cframe.LookVector * -1
		local clamped = math.clamp(
			(distance * distance + magnitude * magnitude - distance2 * distance2) / (2 * distance * magnitude),
			-1,
			1
		)
		local position3 = position2 + (unit2 * clamped + v7 * math.sqrt(1 - clamped * clamped)) * distance
		local direction = (position3 - position2).Unit
		local direction2 = (position2 + unit2 * magnitude - position3).Unit
		local difference3 = direction2 - direction * direction2:Dot(direction)
		local v8
		if difference3.Magnitude > 0.03 then
			v8 = difference3.Unit
		else
			v8 = (-v7 - direction * (-v7):Dot(direction)).Unit
		end
		local cross = direction:Cross(v8)
		cframe2 = CFrame.fromMatrix(Vector3.zero, cross, -direction, -v8)
		cframe3 = CFrame.fromMatrix(Vector3.zero, cross, -direction2, cross:Cross(-direction2))
		local worldVector = cframe3:VectorToWorldSpace(Vector3.new(0, 0, -1))
		local sg = 1
		if flag then
			local dot = worldVector:Dot(unit)
			sg = if p2 and p2.sg then (if dot * p2.sg < -0.45 then -p2.sg else p2.sg) elseif dot < 0 then -1 else 1
			if p2 then p2.sg = sg end
		end
		cframe4 = between(worldVector, unit * sg) * cframe3
		currentVector3 = vector3 - cframe4:VectorToWorldSpace(position - v6.Position)
	end
	return
		rot(v):Inverse() * rot(cframe):Inverse() * cframe2 * rot(v2),
		rot(v3):Inverse() * cframe2:Inverse() * cframe3 * rot(v4),
		rot(v5):Inverse() * cframe3:Inverse() * cframe4 * rot(v6)
end

local function calm(state, state2)
	local arms = state.arms
	if not arms or state.t - arms.t > 0.2 or state.t < arms.t then
		arms = { t = state.t, j = {} }
		state.arms = arms
	end
	local v = math.clamp(state.t - arms.t, 0, 0.05) * (6 * math.pi)
	arms.t = state.t
	for _, v2 in ipairs({ set2, set3 }) do
		for k in pairs(v2) do
			local cframe, v3 = arms.j[k], state2[k]
			if cframe and v3 then
				local _, angle = (cframe:Inverse() * v3):ToAxisAngle()
				angle = abs(angle)
				if angle > v and angle > 0.0001 then
					v3 = cframe:Lerp(v3, v / angle)
					state2[k] = v3
				end
			end
			arms.j[k] = v3
		end
	end
end

local function hold(state, state2, p)
	local src = state.src
	local motors = src.motors
	if not (motors.Root and motors.Waist and motors.RightShoulder and motors.LeftShoulder) then
		return nil
	end
	local v, cframe = ends(motors.Root)
	local v2, cframe2 = ends(motors.Waist)
	local cframe3 = src.hrp.CFrame * v * state2.Root * cframe:Inverse() * v2 * state2.Waist * cframe2:Inverse()
	local feetCF = state.feetCF
	local cframes = {}
	local right = weapon(src, "Right")
	local left = weapon(src, "Left")
	for _, v3 in ipairs({ { "Right", right or false, 1 }, { "Left", left or false, -1 } }) do
		local entry, entry2, entry3 = v3[1], v3[2], v3[3]
		if entry2 then
			local ends2 = ends(motors[entry .. "Shoulder"])
			local cframe4 = newCFrame((cframe3 * ends2).Position) * rot(cframe3)
			local product, unit

			if p.floor then
				product = feetCF * newVector3(p[1] * entry3, p[2], p[3])
				unit = feetCF:VectorToWorldSpace((newVector3(p[4] * entry3, p[5], p[6]))).Unit
			else
				product = cframe4 * newVector3(p[1] * entry3, p[2], p[3])
				unit = (if p.up then feetCF else cframe4):VectorToWorldSpace((newVector3(p[4] * entry3, p[5], p[6]))).Unit
			end
			local value = p.lead or 3.4
			if p.floor then
				value = entry2.total - (product.Y - feetCF.Position.Y) / max(0.3, unit.Y) + 0.04
			elseif entry2.total < 6.5 or entry2.total > 8.5 then
				value *= math.clamp(entry2.total / 7.14, 0.75, 1.35)
			end
			value = math.clamp(value, 0.5, entry2.total - 0.35)
			local pole = p.pole or { 0.6, -0.8, 0.35 }
			local worldVector = cframe3:VectorToWorldSpace((newVector3(pole[1] * entry3, pole[2], pole[3])))
			local c0 = entry2.g.C0
			state2[entry .. "Shoulder"], state2[entry .. "Elbow"], state2[entry .. "Wrist"] = reach(
				src, cframe3, entry, product, unit, c0.Position, worldVector
			)
			cframes[entry] = newCFrame(0, 0, -(value - entry2.len))
			if entry == "Right" and p.both and not left then
				local both = math.clamp(p.both, -(entry2.total - value) + 0.2, value - 0.8)
				state2.LeftShoulder, state2.LeftElbow, state2.LeftWrist = reach(
					src,
					cframe3,
					"Left",
					product + unit * both,
					unit,
					c0.Position,
					cframe3:VectorToWorldSpace((newVector3(-pole[1], pole[2], pole[3]))),
					true,
					state
				)
			end
		end
	end
	calm(state, state2)
	return cframes, right, left
end
local function classOf(src)
	local right = weapon(src, "Right")
	return weapon(src, "Left") and "dual" or right and right.total > 10 and "heavy" or "standard"
end
TitlePresence.Class = classOf

local animationId
local id
local function prepId()
	if id == nil then
		id = false
		pcall(function()
			id = require(Players.LocalPlayer.PlayerScripts.Controllers.ThrowModules.SpearAnimations).IdOf("SpearDrawFlourish")
				or false
		end)
	end
	return id
end
local function atLine(state)
	local src = state.src
	if src.scene or src.preview or not src.hum then return false end
	if src.char:GetAttribute("TitleReady") == true then return true end
	local player = src.player
	if not player or player:GetAttribute("IsThrowing") == true or player:GetAttribute("IsTraining") == true then
		return false
	end
	if player == Players.LocalPlayer then return player:GetAttribute("ThrowMode") == "aiming" end
	if state.lnT and state.lnT > state.t then return state.lnR end
	state.lnT, state.lnR = state.t + 0.2, false
	if animationId == nil then
		animationId = false
		pcall(function()
			animationId = require(Players.LocalPlayer.PlayerScripts.Controllers.ThrowModules.SpearAnimations).IdOf("SpearReady")
				or false
		end)
	end
	local animator = animationId and src.hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
			if playingAnimationTrack.Animation and playingAnimationTrack.Animation.AnimationId == prepId() then
				state.prepAt = state.t
			end
			if
				playingAnimationTrack.Animation
				and playingAnimationTrack.Animation.AnimationId == animationId
				and playingAnimationTrack.WeightTarget > 0.05
			then
				state.lnR = true
			end
		end
	end
	return state.lnR
end

local function preparing(object): number?
	local animator = prepId() and object.src.hum and object.src.hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
			if
				playingAnimationTrack.Animation
				and playingAnimationTrack.Animation.AnimationId == prepId()
				and playingAnimationTrack.WeightTarget > 0.05
			then
				return (max(0, 1.5 - playingAnimationTrack.TimePosition))
			end
		end
	end
	return nil
end
function class:_line(amount: number)
	local entry = TitleStances.Ready[self.id]
	local v = entry ~= nil and self.vis and atLine(self)
	self.rw = self.rw or 0
	if v then
		local preparing2 = preparing(self)
		if not self.lineOn then
			self.lineOn = true
			self.rt = 0
			self.rdone = false
			self.lprep = self.prepAt ~= nil and self.t - self.prepAt < 0.7
		end
		if preparing2 then self.lprep = true end
		self.rf = entry.f or 0
		if preparing2 and preparing2 > 0.3 then
			self.rw = max(0, self.rw - amount / 0.09)
			return
		end
		self.rt += amount
		self.rw = min(1, self.rw + amount / (self.lprep and 0.32 or 0.18))
		if self.rt >= (if self.lprep then 0.3 else 0.9400000000000001) and not self.rdone then
			self.rdone = true
			self:Event("ready")
		end
	else
		self.lineOn = false
		self.rw = max(0, self.rw - amount / 0.09)
	end
end

local function mayWalk(state, titleWalk)
	local src = state.src
	local hum, hrp, char, player = src.hum, src.hrp, src.char, src.player
	if player and player:GetAttribute("TitleWalk") == false then return false end
	if not hrp.Parent or hum.Health <= 0 or hum.Sit or hum.PlatformStand then return false end
	if player == Players.LocalPlayer and (player:GetAttribute("ThrowMode") or "idle") ~= "idle" then
		return false
	end
	if
		player
		and (
			player:GetAttribute("IsThrowing") == true
			or player:GetAttribute("IsTraining") == true
			or player:GetAttribute("InThrowCinematic") == true
		)
	then
		return false
	end
	if char:GetAttribute("TrainSpecial") == true or state.drT and state.t < state.drT then
		return false
	end
	if hum.FloorMaterial == Enum.Material.Air and (titleWalk.ground or state.t - (state.airT or 0) > 2.5) then
		return false
	end
	if state.wcT and state.wcT > state.t then return state.wcR end
	state.wcT, state.wcR = state.t + 0.2, true
	local humState = hum:GetState()
	if humState == Enum.HumanoidStateType.Swimming or humState == Enum.HumanoidStateType.Climbing then
		state.wcR = false
		return false
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, playingAnimationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
			if
				playingAnimationTrack.Priority.Value >= action
				and playingAnimationTrack.Priority ~= Enum.AnimationPriority.Core
				and playingAnimationTrack.WeightTarget > 0.1
				and playingAnimationTrack.Length > 0
			then
				state.wcR = false
				break
			end
		end
	end

	return state.wcR
end
function class:_walk(amount: number, magnitude: number)
	local src, titleWalk = self.src, TitleWalks[self.id]
	if not titleWalk or not src.hum then return end
	local ww = self.ww or 0

	local v = self.vis and (magnitude > 2.2 or ww > 0.2 and self.iw < 0.97) and mayWalk(self, titleWalk)
	local ww2 = if v then min(1, ww + amount / 0.26) else max(0, ww - amount / 0.18)
	self.ww = ww2
	if ww2 <= 0 then
		self.wv, self.bank = 0, 0
		if self.hush then
			self.hush.Volume = self.hushV
			self.hush = nil
		end
		return
	end
	self.wv = (self.wv or 0) + (math.clamp(magnitude / 16, 0, 1.5) - (self.wv or 0)) * min(1, amount * 6)
	self.wph = (self.wph or 0) + magnitude * amount / (titleWalk.stride or 2.8) * math.pi
	local lookVector = self.feetCF.LookVector
	local wyaw = math.atan2(-lookVector.X, -lookVector.Z)
	local v2 = (wyaw - (self.wyaw or wyaw) + math.pi) % (2 * math.pi) - math.pi
	self.wyaw = wyaw
	self.bank = (self.bank or 0)
		+ (math.clamp(v2 / max(amount, 0.004) / 4.5, -1, 1) * min(1, self.wv) - (self.bank or 0)) * min(1, amount * 6)

	if not titleWalk.ground or titleWalk.high then
		local running = src.hrp:FindFirstChild("Running")
		if running and running:IsA("Sound") and self.hush ~= running then
			local volume = running.Volume
			self.hush = running
			self.hushV = volume
			running.Volume = 0
		end
	end
	if titleWalk.ground and (self.def.step or titleWalk.quake) then
		local wn = floor((self.wph - math.pi / 2) / math.pi)
		if wn ~= self.wn then
			self.wn = wn
			if ww2 > 0.7 and self.wv > 0.3 and self.lod > 0.5 then
				local position = src.cf(wn % 2 == 0 and "RightFoot" or "LeftFoot").Position
				local position2 = newVector3(position.X, self.feetCF.Position.Y + (titleWalk.f or 0) + 0.02, position.Z)
				if self.def.step then
					pcall(self.def.step, self, position2)
					return
				end
				FxKit.Shock(self.folder, newCFrame(position2), {
					r0 = 0.5,
					r = 2.8,
					dur = 0.42,
					c = self.l,
					a = 0.6,
					b = 2,
				})
				FxKit.Burst(self.folder, newCFrame(position2), {
					{ "smoke", 3, { s = 0.1, c = self:ground():Lerp(white, 0.3), spread = Vector2.new(86, 86) } },
					{ "rock", 3, { s = 0.3, c = self:ground(), spread = Vector2.new(60, 60), sp = 0.5 } },
				}, { life = 1.4 })
			end
		end
	end
end
local function back1(value: number)
	value = math.clamp(value, 0, 1)
	return (value - 1) ^ 3 * 2.5 + 1 + (value - 1) ^ 2 * 1.5
end
local function line(state)
	local src, entry = state.src, TitleStances.Ready[state.id]
	local alpha = sm(state.rw)
	local motors, t, rt = src.motors, state.t, state.rt or 9
	local class = classOf(src)
	local isStandard = class == "standard"

	local dict = {}
	for k, motor in pairs(motors) do
		dict[k] = motor
	end
	for _, v in ipairs({ "Right", "Left" }) do
		local weapon2 = weapon(src, v)
		if weapon2 then dict["Grip" .. v] = weapon2.g end
	end
	state.jo = state.jo or {}
	for k, v in pairs(dict) do
		local entry2 = state.jo[k]
		if entry2 and entry2.m == v and v.Transform == entry2.out then
			v.Transform = entry2.base
		else
			local v2 = entry2 or {}
			state.jo[k] = v2
			local transform = v.Transform
			v2.m = v
			v2.base = transform
		end
	end

	local function add(key: string, list)
		local motor = motors[key]
		if motor and list then
			motor.Transform *= CFrame.Angles(
				rad((list[1] or 0) * alpha),
				rad((list[2] or 0) * alpha),
				(rad((list[3] or 0) * alpha))
			)
		end
	end
	local sin2 = sin(t * 2 * math.pi / 3.2)
	add("Waist", {
		(entry.W and entry.W[1] or 0) + sin2 * 1.3,
		entry.W and entry.W[2] or 0,
		entry.W and entry.W[3] or 0,
	})
	add("Neck", entry.N)
	local joints = entry.RL and TitlePoses.Joints({ float = 0, RL = entry.RL, LL = entry.LL }, src.legs) or nil
	if joints then
		for _, key in ipairs({ "RightHip", "RightKnee", "RightAnkle", "LeftHip", "LeftKnee", "LeftAnkle" }) do
			if motors[key] then
				motors[key].Transform = motors[key].Transform:Lerp(joints[key], alpha)
			end
		end
	end
	if entry.LA and isStandard then
		local joints2 = TitlePoses.Joints({
			LA = { entry.LA[1] + sin2 * 2.5, entry.LA[2], entry.LA[3], entry.LA[4], entry.LA[5], entry.LA[6] },
		}, src.legs)
		for k in pairs(set3) do
			if motors[k] then motors[k].Transform = motors[k].Transform:Lerp(joints2[k], alpha) end
		end
	end
	if motors.Root then
		motors.Root.Transform = newCFrame(
			0,
			((entry.f or 0) * (sin(t * 2 * math.pi / 3.6) * 0.16 + 1) + (entry.y or 0)) * alpha,
			0
		)
			* motors.Root.Transform
	end

	if rt < 1.02 and not state.lprep then
		local item = TitlePoses.List[state.id]
		local clamped = math.clamp((rt - 0.36) / 0.66, 0, 1)
		local alpha2 = sm(rt / 0.16)
			* (
				1
				- (if entry.e == "stomp" then clamped ^ 3 elseif entry.e == "blink" then clamped > 0.35 and 1 or 0 else back1(clamped))
			)
		local armed, v = TitleStances.Armed(state.id, 1 + rt, item(1 + rt, true), class)
		armed.glitch = nil
		if entry.e == "stomp" then
			armed.root = armed.root or { 0, 0, 0 }
			armed.root[2] = (armed.root[2] or 0) + sin(math.pi * math.clamp(clamped * 1.02, 0, 1)) * 1.7
		elseif entry.e == "hop" then
			armed.root = armed.root or { 0, 0, 0 }
			armed.root[2] = (armed.root[2] or 0) + sin(math.pi * clamped) * 1.1
		end
		local state2 = TitlePoses.Joints(armed, src.legs)
		local cframes, right, left
		if v then cframes, right, left = hold(state, state2, v) end
		for k, motor in pairs(motors) do
			if state2[k] then
				setJ(state, motor, motor.Transform:Lerp(state2[k], alpha2))
			end
		end
		local v2 = if entry.e == "hop" then 1.1 elseif entry.e == "stomp" then 1.7 else 0
		if motors.Root then
			motors.Root.Transform = newCFrame(0, v2 * sin(math.pi * clamped) * (1 - alpha2), 0) * motors.Root.Transform
			if entry.e == "spin" then
				motors.Root.Transform *= CFrame.Angles(0, -2 * math.pi * sm(clamped), 0)
			end
		end
		local k = if class == "standard" then entry.k or 1 elseif class == "dual" then min(entry.k or 1, 1) else 0
		for k2, v3 in pairs({ Right = right or nil, Left = left or nil }) do
			if v3 and cframes and cframes[k2] then
				setJ(
					state,
					v3.g,
					v3.g.Transform:Lerp(cframes[k2], alpha2) * CFrame.Angles(-2 * math.pi * k * sm(clamped), 0, 0)
				)
			end
		end
	end
	for k, v in pairs(dict) do
		state.jo[k].out = v.Transform
	end
end

local function grips(src)
	local motor6Ds = {}
	for i, childName in ipairs({ "SpearGrip", "SpearGripL" }) do
		local child = src.char:FindFirstChild(i == 1 and "RightHand" or "LeftHand")
		local motor6D = child and child:FindFirstChild(childName)
		if motor6D and motor6D:IsA("Motor6D") and motor6D.Part0 and motor6D.Part1 then
			table.insert(motor6Ds, motor6D)
		end
	end
	return motor6Ds
end
local function lengths(src, part1)
	src.wm = src.wm or setmetatable({}, { __mode = "k" })
	local v = src.wm[part1]
	if not v then
		v = { 0.5, 0.5 }
		local model = part1:FindFirstAncestorOfClass("Model")
		for _, part in ipairs(model and model:GetDescendants() or {}) do
			if part:IsA("BasePart") and part.Transparency < 0.95 then
				local localCFrame = part1.CFrame:ToObjectSpace(part.CFrame)
				local halfSize = part.Size / 2
				local _, _, _, _, _, _, _, _, _, r20, r21, r22 = localCFrame:GetComponents()
				local sum = abs(r20) * halfSize.X + abs(r21) * halfSize.Y + abs(r22) * halfSize.Z
				v[1], v[2] = max(v[1], sum - localCFrame.Z), max(v[2], sum + localCFrame.Z)
			end
		end
		src.wm[part1] = v
	end
	return v[1], v[2]
end
local function ride(state, titleWalk, alpha: number, degrees: number)
	local src = state.src
	local motors = src.motors
	if not motors.Root or not motors.Waist then return end
	local function on(cframe: CFrame, motor6D)
		local v, cframe2 = ends(motor6D)
		return cframe * v * motor6D.Transform * cframe2:Inverse()
	end
	local result = on(on(src.hrp.CFrame, motors.Root), motors.Waist)
	local cframe = src.hrp.CFrame
	local cframe2 = cframe * newCFrame(0, -(src.hrp.Size.Y / 2 + src.hum.HipHeight), 0)
	local cframe3 = cframe2
		* newCFrame(0, (titleWalk.f or 1) - 0.2, 0)
		* CFrame.Angles(0, 0, (rad(degrees)))
		* CFrame.Angles(rad(3 + 5 * (state.wv or 0)), 0, 0)
	local rode = grips(src)
	for i, joint in ipairs(rode) do
		local text = joint.Name == "SpearGripL" and "Left" or "Right"
		local v = result
		if joint.Part0.Name == text .. "Hand" then
			v = on(on(on(result, motors[text .. "Shoulder"]), motors[text .. "Elbow"]), motors[text .. "Wrist"])
		elseif joint.Part0.Name ~= "UpperTorso" then
			continue
		end
		local v2, v3 = lengths(src, joint.Part1)
		local x = if #rode > 1 then (if i == 1 then 0.42 else -0.42) else 0
		local cframe4 = cframe3 * newCFrame(x, 0, (v2 - v3) / 2 - 0.35)
		setJ(state, joint, CFrame.identity:Lerp((v * joint.C0):Inverse() * cframe4 * joint.C1, alpha))
	end
	state.rode = rode
end
local function walk(data)
	local src, titleWalk = data.src, TitleWalks[data.id]
	local alpha = sm(data.ww)
	local result = titleWalk.fn(data.t, data.wv or 0, data.bank or 0, data.wph or 0)
	local joints = TitlePoses.Joints(result, src.legs)
	if result.bank then joints.Root = CFrame.Angles(0, 0, (rad(result.bank))) * joints.Root end
	local flag = src.char:GetAttribute("SpearDrawn") == true and not titleWalk.board
	local hasCarriedPetId = src.char:GetAttribute("CarriedPetId") ~= nil
	local v = hasCarriedPetId or flag and weapon(src, "Left") ~= nil
	for k, motor in pairs(src.motors) do
		if not motor.Parent then
			src.find()
			break
		end

		if not ((flag or hasCarriedPetId) and set2[k] or v and set3[k]) then
			setJ(data, motor, motor.Transform:Lerp(joints[k], alpha))
		end
	end
	if titleWalk.board then ride(data, titleWalk, alpha, result.bank or 0) end
end
local function pose(state)
	local src = state.src
	if not src.hrp or state.lod < 0.3 or not state.feetCF then return end
	if (state.ww or 0) > 0.001 and src.hum and TitleWalks[state.id] then
		walk(state)
	elseif state.rode then
		for _, v in ipairs(state.rode) do
			if v.Parent then v.Transform = CFrame.identity end
		end
		state.rode = nil
	end
	if (state.rw or 0) > 0.001 and TitleStances.Ready[state.id] then line(state) end
	if state.iw == nil or state.iw <= 0.001 then return end
	local spearDrawn = src.char:GetAttribute("SpearDrawn") == true
	local hasCarriedPetId = src.char:GetAttribute("CarriedPetId") ~= nil
	local item = TitlePoses.List[state.id]
	if not item then return end
	local v = item(state.pt, spearDrawn)
	local v2
	if spearDrawn and not hasCarriedPetId and weapon(src, "Right") then
		v, v2 = TitleStances.Armed(state.id, state.pt, v, classOf(src))
	end
	local state2 = TitlePoses.Joints(v, src.legs)
	state.glitch = v.glitch
	local cframes, v3, v4
	if v2 then cframes, v3, v4 = hold(state, state2, v2) end
	if cframes then
		if v3 and cframes.Right then
			setJ(state, v3.g, v3.g.Transform:Lerp(cframes.Right, state.iw))
		end
		if v4 and cframes.Left then
			setJ(state, v4.g, v4.g.Transform:Lerp(cframes.Left, state.iw))
		end
	end
	for k, motor in pairs(src.motors) do
		if not motor.Parent then
			src.find()
			return
		end
		if not ((hasCarriedPetId or spearDrawn and not cframes) and set2[k] or hasCarriedPetId and set3[k]) then
			local iw = state.iw
			if k == "Neck" then iw *= 0.92 end
			setJ(state, motor, motor.Transform:Lerp(state2[k], iw))
		end
	end
end
RunService.Stepped:Connect(function()
	for k in pairs(set) do
		if not k.src.scene then
			local success, result = pcall(pose, k)
			if not success and not k.told2 then
				k.told2 = true
				warn("[TitlePresence pose]", k.id, result)
			end
		end
	end
end)

function TitlePresence.Fire(char, Value: string, p)
	for k in pairs(set) do
		if k.src.char == char then k:Event(Value, p) end
	end
end
function TitlePresence.Count()
	local count = 0
	for _ in pairs(set) do
		count += 1
	end
	return count
end
return TitlePresence