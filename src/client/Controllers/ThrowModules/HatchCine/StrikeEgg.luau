local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local EggStrikeProfiles = require(Shared:WaitForChild("EggStrikeProfiles"))

local StrikeEgg = {}
StrikeEgg.__index = StrikeEgg

local function setLT(p, localTransparencyModifier: number)
	p.part.LocalTransparencyModifier = localTransparencyModifier
	if p.kids then
		for _, kid in ipairs(p.kids) do
			kid.part.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end
StrikeEgg.BASE_H = 3.8
StrikeEgg.AIM_PEN = 0.62

local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end
local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end

function StrikeEgg.Available(childName: string?): boolean
	if type(childName) ~= "string" then return false end
	local eggStrikeAssets = ReplicatedStorage:FindFirstChild("EggStrikeAssets")
	local worldEggsV3 = ReplicatedStorage:FindFirstChild("WorldEggsV3")
	return eggStrikeAssets ~= nil
		and eggStrikeAssets:FindFirstChild(childName) ~= nil
		and EggStrikeProfiles[childName] ~= nil
		and worldEggsV3 ~= nil
		and worldEggsV3:FindFirstChild(childName .. "_Egg") ~= nil
end

local function tipLength(data)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local spears = assets and assets:FindFirstChild("Spears")
	local spear = spears and (spears:FindFirstChild(data.SpearId or "") or spears:FindFirstChild("Master_Spear"))
	return (spear and spear:GetAttribute("TipOffset") or 2) * (spear and spear:GetAttribute("HeldScale") or 1)
end

local function finalDir(data, vector3: Vector3, tipL: number)
	local result = ThrowMath.Build(data.Start, vector3, data.Apex, data.Duration, tipL)
	return ThrowMath.FinalCFrame(result).LookVector
end

StrikeEgg.SizeScale = { Normal = 0.5, Big = 0.7, Huge = 0.9, Giant = 1.1, Colossal = 1.3, Titan = 1.5 }
StrikeEgg.HintOf_ = { Golden = "Glow", Chrome = "Glow", Void = "Awake", Rainbow = "Awake", Astral = "Awake" }
StrikeEgg.Hint = {
	Glow = {
		fill = Color3.fromRGB(255, 246, 228),
		rim = Color3.fromRGB(255, 240, 206),
		light = Color3.fromRGB(255, 238, 210),
		mote = Color3.fromRGB(255, 248, 232),
	},

	Awake = {
		fill = Color3.fromRGB(150, 80, 255), rim = Color3.fromRGB(206, 170, 255), light = Color3.fromRGB(150, 70, 255),
		mote = Color3.fromRGB(226, 196, 255), core = Color3.fromRGB(170, 110, 255), wisp = Color3.fromRGB(176, 104, 255),
		deep = Color3.fromRGB(58, 14, 128), mid = Color3.fromRGB(140, 60, 245), hot = Color3.fromRGB(214, 176, 255),
	},
}
local function mutationOf(p)
	local hatch = type(p) == "table" and p.Hatch
	local mutation = type(hatch) == "table" and hatch.Mutation
	return if type(mutation) == "table" then mutation else nil
end
function StrikeEgg.HintOf(data)
	local mutation = mutationOf(data)
	return mutation and StrikeEgg.HintOf_[mutation.Visual] or "None"
end

function StrikeEgg.ScaleFor(p)
	local mutation = mutationOf(p)
	local v = mutation and StrikeEgg.SizeScale[mutation.Size] or StrikeEgg.SizeScale.Normal
	local hatch = type(p) == "table" and p.Hatch
	local scale = StrikeEgg.WorldScale(v, type(hatch) == "table" and hatch.WorldId or nil)
	if RunService:IsStudio() then
		local debugEggScale = Players.LocalPlayer:GetAttribute("DebugEggScale")
		if type(debugEggScale) == "number" then scale = math.clamp(debugEggScale, 0.5, 2) end
	end
	return scale
end

StrikeEgg.WorldOrder = {
	Meadow = 1,
	Forest = 2,
	Desert = 3,
	Volcano = 4,
	Savanna = 5,
	Jungle = 6,
	Lagoon = 7,
	Frostpeak = 8,
	Primeval = 9,
	Abyss = 10,
	JadeRuins = 11,
	Paradise = 12,
	Umbral = 13,
	Wasteland = 14,
	Celestial = 15,
	ShatteredReality = 16,
}

function StrikeEgg.WorldScale(p: number, worldId: string?): number
	local v = worldId and StrikeEgg.WorldOrder[worldId] or 1
	if v < 3 then return p end
	local v2 = (math.min(v, 15) - 3) / 12
	local v3 = v2 * 0.4 + 0.75
	local v4 = 0.9 - v2 * 0.1
	return v3 + (p - 0.5) * v4
end

function StrikeEgg.Solve(data, biome: string, eggScale: number)
	local prof = EggStrikeProfiles[biome]
	local ratio = StrikeEgg.BASE_H * eggScale / prof.H
	local ground = data.Ground
	local tipL = tipLength(data)
	local maxValue = 0
	for _, value in ipairs(prof.Prof) do
		maxValue = math.max(maxValue, value)
	end
	local rs = maxValue * ratio
	local pen = StrikeEgg.AIM_PEN * rs + 0.15
	local target = flat(prof.Pc)
	local result = finalDir(data, ground, tipL)

	local cframe, product, target2
	for _ = 1, 3 do
		local flat2 = flat(result)
		local cframe2 = CFrame.lookAt(Vector3.zero, -flat2) * CFrame.lookAt(Vector3.zero, target):Inverse()
		cframe = CFrame.new(ground.X, ground.Y - 0.06 * ratio, ground.Z) * cframe2.Rotation
		product = cframe * (prof.Pc * ratio)
		target2 = product + result * (pen - ThrowConfig.EmbedDepth)
		result = finalDir(data, target2, tipL)
	end
	local dh = flat(result)
	local unit = dh:Cross(Vector3.yAxis).Unit
	if math.abs(ground.X) > 4 and math.sign(unit.X) == math.sign(ground.X) then unit = -unit end
	return {
		biome = biome, prof = prof, s = ratio, eggScale = eggScale, pivot = cframe, P = product, d = result, dh = dh, side = unit,
		target = target2, tip = product + result * pen, pen = pen, Rs = rs, Hs = prof.H * ratio, tipL = tipL,
		normal = cframe:VectorToWorldSpace(EggStrikeProfiles.Normal(prof, prof.Pc)),
		shellCol = EggStrikeProfiles.ColorAt(prof, prof.Pc),
		hint = StrikeEgg.HintOf(data), flightDur = tonumber(data.Duration) or 2,
	}
end

function StrikeEgg.new(p, folder)
	local self = setmetatable({}, StrikeEgg)
	for k, v in pairs(p) do
		self[k] = v
	end
	self.folder = folder

	self.kH = p.prof.H / 4.954
	local eggStrikeAsset = ReplicatedStorage.EggStrikeAssets[p.biome]
	local strikeEgg = eggStrikeAsset:Clone()
	strikeEgg.Name = "StrikeEgg"

	local clone = ReplicatedStorage.WorldEggsV3[p.biome .. "_Egg"]:Clone()
	clone:PivotTo(CFrame.identity)
	local outline = clone:FindFirstChild("Outline")
	if outline then outline.Parent = strikeEgg end
	clone:Destroy()
	strikeEgg.WorldPivot = CFrame.identity
	strikeEgg:ScaleTo(p.s)
	strikeEgg:PivotTo(p.pivot)
	self.model = strikeEgg
	self.pieces = {}
	local inverse = p.pivot:Inverse()
	local product = p.prof.Pc * p.s
	local vector3 = Vector3.new(0, p.Hs * 0.45, 0)
	for _, part in ipairs(strikeEgg:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			local cframe = inverse * part.CFrame
			local difference = cframe.Position - vector3
			local unit = if difference.Magnitude > 0.001 then difference.Unit else Vector3.yAxis
			local piece = {
				part = part,
				name = part.Name,
				loc = cframe,
				out = unit,
				dist = (cframe.Position - product).Magnitude,
				gap = 0,
				lt = 1,
				kids = {},
			}
			self.pieces[part.Name] = piece
			part.LocalTransparencyModifier = 1

			for _, part2 in ipairs(part:GetChildren()) do
				if part2:IsA("BasePart") then
					part2.Anchored = true
					part2.CanCollide = false
					part2.CanQuery = false
					part2.CanTouch = false
					part2.LocalTransparencyModifier = 1
					table.insert(piece.kids, { part = part2, rel = part.CFrame:ToObjectSpace(part2.CFrame) })
				end
			end
		end
	end
	self.core = self.pieces.Core
	self.chip = self.pieces.Chip
	self.outline = self.pieces.Outline
	local maxDist = 0
	for _, piece in pairs(self.pieces) do
		if piece.name ~= "Core" and piece.name ~= "Outline" then
			maxDist = math.max(maxDist, piece.dist)
		end
	end
	self.maxDist = maxDist

	self.seams = {}
	local pieces = {}
	for _, piece in pairs(self.pieces) do
		if piece.name ~= "Core" and piece.name ~= "Outline" then table.insert(pieces, piece) end
	end
	for i = 1, #pieces do
		for j = i + 1, #pieces do
			local piece, b = pieces[i], pieces[j]
			local midpoint = (piece.loc.Position + b.loc.Position) / 2
			if (piece.loc.Position - b.loc.Position).Magnitude < 2.3 * self.kH * p.s then
				local product2 = EggStrikeProfiles.Radius(p.prof, midpoint.Y / p.s) * p.s
				local vector3_2 = Vector3.new(midpoint.X, 0, midpoint.Z)
				if vector3_2.Magnitude > 0.001 then
					local loc = vector3_2.Unit * product2 + Vector3.new(0, midpoint.Y, 0)
					table.insert(self.seams, {
						loc = loc,
						n = EggStrikeProfiles.Normal(p.prof, loc / p.s),
						dist = (loc - product).Magnitude,
						a = piece,
						b = b,
					})
				end
			end
		end
	end
	table.sort(self.seams, function(a, b) return a.dist < b.dist end)
	strikeEgg.Parent = folder

	self.tilt = CFrame.identity
	self.lift = 0
	self.swell = 0
	self.crackU, self.crackOpen = 0, 0
	self.chipPush = 0
	self.impactAt = nil
	self.bodies = {}
	self.hidden = {}
	self.fadeIn = os.clock()
	self:HideDecor()
	if self.hint and self.hint ~= "None" then
		local success, result = pcall(self._buildHint, self)
		if not success then
			warn("[StrikeEgg] hint:", result)
			self.hint = "None"
		end
	end
	self:Update(0)
	return self
end

function StrikeEgg:_buildHint()
	local entry = StrikeEgg.Hint[self.hint]
	local isAwake = self.hint == "Awake"
	local tex = require(script.Parent:WaitForChild("StrikeFx")).Tex
	local function fn(list): NumberSequence
		local numberSequenceKeypoints = {}
		for _, item in ipairs(list) do
			table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(item[1], item[2]))
		end
		return NumberSequence.new(numberSequenceKeypoints)
	end
	local function part(name: string, size: Vector3)
		local part2 = Instance.new("Part")
		part2.Name = name
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Transparency = 1
		part2.Size = size
		part2.CFrame = self.pivot + Vector3.yAxis * self.Hs * 0.5
		part2.Parent = self.folder
		return part2
	end
	local hk = {}
	self.hk = hk
	hk.t0 = self.fadeIn + math.clamp(self.flightDur * 0.3, 0.15, 2)
	hk.ramp = math.clamp(self.flightDur * 0.45, 0.35, 1.6)

	local eggHint = Instance.new("Highlight")
	eggHint.Name = "EggHint"
	eggHint.DepthMode = Enum.HighlightDepthMode.Occluded
	eggHint.FillColor, eggHint.OutlineColor = entry.fill, entry.rim
	eggHint.FillTransparency, eggHint.OutlineTransparency = 1, 1
	eggHint.Adornee = self.model
	eggHint.Parent = self.folder
	hk.hl = eggHint
	local lp = part("EggHintLight", Vector3.new(0.2, 0.2, 0.2))
	local pointLight = Instance.new("PointLight")
	pointLight.Color = entry.light
	pointLight.Range = math.clamp(self.Hs * 3.2, 7, 18)
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = lp
	hk.lp = lp
	hk.light = pointLight

	local mp = part("EggHintMotes", Vector3.new(self.Rs * 2.1, self.Hs * 0.95, self.Rs * 2.1))
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = tex.Glint
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Brightness = if isAwake then 2.2 else 1.6
	particleEmitter.Color = ColorSequence.new(entry.mote)
	particleEmitter.Size = fn({ { 0, 0 }, { 0.25, math.clamp(self.Rs * 0.13, 0.1, 0.32) }, { 1, 0 } })
	particleEmitter.Transparency = fn({ { 0, 0.2 }, { 1, 1 } })
	particleEmitter.Lifetime = NumberRange.new(if isAwake then 1.2 else 1, if isAwake then 1.9 else 1.5)
	particleEmitter.Speed = NumberRange.new(0.2, 0.6)
	particleEmitter.Acceleration = Vector3.new(0, if isAwake then 1.1 else 0.8, 0)
	particleEmitter.Drag = 1
	particleEmitter.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Rotation = NumberRange.new(-20, 20)
	particleEmitter.Rate = 0
	particleEmitter.Parent = mp
	hk.mp = mp
	hk.motes = particleEmitter
	local hp = part("EggHintHalo", Vector3.new(0.2, 0.2, 0.2))
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = tex.DustSoft
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Brightness = if isAwake then 1.6 else 1.4
	particleEmitter2.Color = ColorSequence.new(entry.fill)
	particleEmitter2.LockedToPart = true
	particleEmitter2.ZOffset = -2
	particleEmitter2.Size = fn({ { 0, self.Hs * 0.95 }, { 1, self.Hs * 1.2 } })
	particleEmitter2.Transparency = fn({ { 0, 1 }, { 0.35, if isAwake then 0.8 else 0.82 }, { 0.7, 0.86 }, { 1, 1 } })
	particleEmitter2.Lifetime = NumberRange.new(1.2, 1.6)
	particleEmitter2.Speed = NumberRange.new(0.001)
	particleEmitter2.Rotation = NumberRange.new(0, 360)
	particleEmitter2.RotSpeed = NumberRange.new(-12, 12)
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = hp
	hk.hp = hp
	hk.halo = particleEmitter2
	if isAwake then
		local hz = part("EggHintHaze", Vector3.new(self.Rs * 2.6, 0.3, self.Rs * 2.6))
		local particleEmitter3 = Instance.new("ParticleEmitter")
		particleEmitter3.Texture = tex.DustSoft
		particleEmitter3.LightEmission = 0.5
		particleEmitter3.LightInfluence = 0.3
		particleEmitter3.Color = ColorSequence.new(entry.fill)
		particleEmitter3.Size = fn({ { 0, self.Rs * 0.8 }, { 1, self.Rs * 1.8 } })
		particleEmitter3.Transparency = fn({ { 0, 1 }, { 0.3, 0.86 }, { 1, 1 } })
		particleEmitter3.Lifetime = NumberRange.new(1.6, 2.2)
		particleEmitter3.Speed = NumberRange.new(0.2, 0.5)
		particleEmitter3.Rotation = NumberRange.new(0, 360)
		particleEmitter3.RotSpeed = NumberRange.new(-10, 10)
		particleEmitter3.Rate = 0
		particleEmitter3.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter3.Parent = hz
		hk.hz = hz
		hk.haze = particleEmitter3

		hk.wisps = {}
		for i = 1, 3 do
			local part2 = part("EggHintWisp", Vector3.new(0.2, 0.2, 0.2))
			local y = math.clamp(self.Rs * 0.12, 0.09, 0.3)
			local attachment = Instance.new("Attachment")
			attachment.Position = Vector3.new(0, y, 0)
			attachment.Parent = part2
			local attachment2 = Instance.new("Attachment")
			attachment2.Position = Vector3.new(0, -y, 0)
			attachment2.Parent = part2
			local trail = Instance.new("Trail")
			trail.Attachment0 = attachment
			trail.Attachment1 = attachment2
			trail.FaceCamera = true
			trail.LightEmission = 0.7
			trail.LightInfluence = 0
			trail.Lifetime = 0.8
			trail.MinLength = 0.02
			trail.Color = ColorSequence.new(entry.wisp, entry.fill)
			trail.WidthScale = fn({ { 0, 1 }, { 1, 0 } })
			trail.Transparency = fn({ { 0, 0.2 }, { 0.6, 0.6 }, { 1, 1 } })
			trail.Enabled = false
			trail.Parent = part2
			table.insert(hk.wisps, {
				p = part2,
				tr = trail,
				ph = (i - 1) * math.pi * 2 / 3,
				tilt = math.rad(i * 22 + 18),
				yaw = i * 2.1,
				sp = i * 0.35 + 1.7,
			})
		end

		local hs = self.Hs
		local function flames(
			name: string,
			p: number,
			p2: number,
			min: number,
			max: number,
			p3: number,
			zOffset: number
		)
			local part2 = part(name, Vector3.new(p * 2, 0.2, p * 2))
			local particleEmitter = Instance.new("ParticleEmitter")
			particleEmitter.Texture = "rbxassetid://92435166045760"
			particleEmitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
			particleEmitter.FlipbookStartRandom = true
			particleEmitter.FlipbookFramerate = NumberRange.new(13, 17)
			particleEmitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
			particleEmitter.Shape = Enum.ParticleEmitterShape.Cylinder
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			particleEmitter.EmissionDirection = Enum.NormalId.Top
			particleEmitter.SpreadAngle = Vector2.new(6, 6)
			particleEmitter.Size = fn({ { 0, hs * 0.22 * p2 }, { 0.3, hs * 0.42 * p2 }, { 1, hs * 0.16 * p2 } })
			particleEmitter.Speed = NumberRange.new(hs * 0.05, hs * 0.12)
			particleEmitter.Drag = 0.3
			particleEmitter.Acceleration = Vector3.new(0, hs * p3, 0)
			particleEmitter.Lifetime = NumberRange.new(min, max)
			particleEmitter.Rotation = NumberRange.new(-8, 8)
			particleEmitter.RotSpeed = NumberRange.new(-14, 14)
			particleEmitter.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, entry.deep),
				ColorSequenceKeypoint.new(0.35, entry.mid),
				ColorSequenceKeypoint.new(0.8, entry.hot),
				ColorSequenceKeypoint.new(1, entry.mid),
			})
			particleEmitter.LightEmission = 0.3
			particleEmitter.LightInfluence = 0
			particleEmitter.Brightness = 2
			particleEmitter.Transparency = fn({ { 0, 1 }, { 0.1, 0.18 }, { 0.6, 0.45 }, { 1, 1 } })
			particleEmitter.ZOffset = zOffset
			particleEmitter.TimeScale = 0.9
			particleEmitter.Rate = 0
			particleEmitter.Parent = part2
			return part2, particleEmitter
		end
		local fp, flames2 = flames("EggHintFlames", self.Rs * 1.12, 1.25, 0.9, 1.35, 1.2, -self.Rs * 0.3)
		hk.lp2, hk.licks = flames("EggHintLicks", self.Rs * 1.08, 0.8, 0.6, 0.95, 1, -self.Rs * 0.45)

		local particleEmitter4 = Instance.new("ParticleEmitter")
		particleEmitter4.Texture = tex.Glint
		particleEmitter4.Color = ColorSequence.new(entry.hot)
		particleEmitter4.LightEmission = 1
		particleEmitter4.LightInfluence = 0
		particleEmitter4.Brightness = 2
		particleEmitter4.Shape = Enum.ParticleEmitterShape.Cylinder
		particleEmitter4.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		particleEmitter4.Size = fn({ { 0, 0 }, { 0.2, math.clamp(hs * 0.04, 0.1, 0.3) }, { 1, 0 } })
		particleEmitter4.Speed = NumberRange.new(0.2, 0.5)
		particleEmitter4.Acceleration = Vector3.new(0, hs * 0.6, 0)
		particleEmitter4.Lifetime = NumberRange.new(1.2, 1.9)
		particleEmitter4.SpreadAngle = Vector2.new(25, 25)
		particleEmitter4.Rate = 0
		particleEmitter4.Parent = fp
		hk.embers = particleEmitter4
		hk.fp = fp
		hk.flames = flames2

		local particleEmitter5 = Instance.new("ParticleEmitter")
		particleEmitter5.Texture = "rbxassetid://94678041714919"
		particleEmitter5.Color = ColorSequence.new(entry.deep:Lerp(Color3.new(), 0.35))
		particleEmitter5.LightEmission = 0
		particleEmitter5.LightInfluence = 0.2
		particleEmitter5.Shape = Enum.ParticleEmitterShape.Cylinder
		particleEmitter5.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		particleEmitter5.EmissionDirection = Enum.NormalId.Top
		particleEmitter5.Size = fn({ { 0, hs * 0.25 }, { 1, hs * 0.5 } })
		particleEmitter5.Transparency = fn({ { 0, 1 }, { 0.25, 0.62 }, { 1, 1 } })
		particleEmitter5.Speed = NumberRange.new(hs * 0.03, hs * 0.08)
		particleEmitter5.Acceleration = Vector3.new(0, hs * 0.4, 0)
		particleEmitter5.Lifetime = NumberRange.new(0.9, 1.3)
		particleEmitter5.Rotation = NumberRange.new(0, 360)
		particleEmitter5.RotSpeed = NumberRange.new(-15, 15)
		particleEmitter5.ZOffset = -self.Rs * 1.1
		particleEmitter5.Rate = 0
		particleEmitter5.Parent = fp
		hk.smoke = particleEmitter5

		local tp = part("EggHintCrown", Vector3.new(self.Rs * 0.9, 0.2, self.Rs * 0.9))
		local particleEmitter6 = Instance.new("ParticleEmitter")
		particleEmitter6.Texture = tex.DustSoft
		particleEmitter6.Color = ColorSequence.new(entry.mid, entry.hot)
		particleEmitter6.LightEmission = 0.6
		particleEmitter6.LightInfluence = 0
		particleEmitter6.Brightness = 1.6
		particleEmitter6.Size = fn({ { 0, hs * 0.08 }, { 1, hs * 0.24 } })
		particleEmitter6.Transparency = fn({ { 0, 1 }, { 0.2, 0.8 }, { 1, 1 } })
		particleEmitter6.Speed = NumberRange.new(hs * 0.2, hs * 0.35)
		particleEmitter6.Lifetime = NumberRange.new(1, 1.5)
		particleEmitter6.SpreadAngle = Vector2.new(18, 18)
		particleEmitter6.Rotation = NumberRange.new(0, 360)
		particleEmitter6.RotSpeed = NumberRange.new(-20, 20)
		particleEmitter6.Drag = 0.8
		particleEmitter6.Rate = 0
		particleEmitter6.Parent = tp
		hk.tp = tp
		hk.crown = particleEmitter6
	end
end

function StrikeEgg:_hintK(p: number)
	local hk = self.hk
	if not hk then return 0 end
	local ratio = (p - hk.t0) / hk.ramp
	return smooth(ratio)
end

function StrikeEgg:_stepHint(p: number, cframe: CFrame)
	local hk = self.hk
	if not hk or hk.dead then return end
	local hintK = self:_hintK(p)
	if self.suppressed then hintK = 0 end
	if self.burst then
		hk.dead = true
		for _, instance in ipairs({ hk.hl, hk.lp, hk.mp, hk.hz, hk.host, hk.hp, hk.fp, hk.tp, hk.lp2 }) do
			if instance then instance:Destroy() end
		end
		for _, wisp in ipairs(hk.wisps or {}) do
			wisp.p:Destroy()
		end
		return
	end
	local isAwake = self.hint == "Awake"
	local position = cframe * Vector3.new(0, self.Hs * 0.5, 0)
	local beat

	if isAwake then
		local remainder = (p - hk.t0) % 1.3
		beat = math.exp(-((remainder - 0.12) / 0.09) ^ 2) + math.exp(-((remainder - 0.42) / 0.1) ^ 2) * 0.65
		hk.beat = beat
	else
		beat = math.sin((p - hk.t0) * math.pi * 2 / 1.7) * 0.5 + 0.5
	end
	if hk.hl then
		hk.hl.FillTransparency = 1 - hintK * (if isAwake then 0.05 + 0.04 * beat else 0.24 + 0.12 * beat)
		hk.hl.OutlineTransparency = 1 - hintK * (if isAwake then 0.35 + 0.25 * beat else 0.75 + 0.25 * beat)
	end
	if hk.light then
		hk.lp.CFrame = CFrame.new(position)
		hk.light.Brightness = hintK * (if isAwake then 1.2 + 2 * beat else 1.4 + 0.8 * beat)
	end
	if hk.motes then
		hk.mp.CFrame = CFrame.new(position)
		hk.motes.Rate = hintK * (isAwake and 0 or 14)
	end
	if hk.halo then
		hk.hp.CFrame = CFrame.new(position)
		hk.halo.Rate = hintK * 5
	end
	if hk.haze then
		hk.hz.CFrame = CFrame.new(cframe.Position + Vector3.new(0, 0.15, 0))
		hk.haze.Rate = hintK * 2.2
	end
	if hk.flames then
		local difference = p - hk.t0
		local sum = math.sin(difference * 2.3) * 0.15 + 0.75 + math.sin(difference * 3.7 + 1.1) * 0.1 + 0.25 * beat
		hk.fp.CFrame = CFrame.new(cframe.Position + Vector3.yAxis * self.Hs * 0.05)
		hk.flames.Rate = hintK * 60 * sum
		hk.lp2.CFrame = CFrame.new(cframe.Position + Vector3.yAxis * self.Hs * 0.32)
		hk.licks.Rate = hintK * 26 * sum
		hk.embers.Rate = hintK * 10
		hk.smoke.Rate = hintK * 9
		hk.tp.CFrame = CFrame.new(cframe.Position + Vector3.yAxis * self.Hs * 0.92)
		hk.crown.Rate = hintK * 6 * sum
	end
	for _, wisp in ipairs(hk.wisps or {}) do
		local angle = (p - hk.t0) * wisp.sp + wisp.ph
		local position2

		if isAwake then
			local v = 1.9 + 0.25 * wisp.sp
			local ratio = (p - hk.t0 + wisp.ph) % v / v
			local y = (0.02 + 1.12 * ratio) * self.Hs
			local v2 = math.sin(math.clamp(y / self.Hs, 0.05, 0.98) * math.pi) ^ 0.6
			local product = self.Rs * (math.sin(angle * 1.3) * 0.1 + 1.08) * math.max(v2, 0.25)
			local angle2 = wisp.yaw + ratio * math.pi * 2.2
			position2 = cframe.Position + Vector3.new(math.cos(angle2) * product, y, math.sin(angle2) * product)
			if ratio < 0.04 then wisp.tr:Clear() end
		else
			local product = self.Rs * (math.sin(angle * 1.7) * 0.06 + 1.18)
			local cframe2 = CFrame.Angles(0, wisp.yaw, 0) * CFrame.Angles(wisp.tilt, 0, 0)
			position2 = position
				+ cframe2:VectorToWorldSpace(Vector3.new(math.cos(angle) * product, 0, math.sin(angle) * product * 1.1))
		end
		wisp.p.CFrame = CFrame.new(position2)
		local enabled = hintK > 0.05 and not isAwake
		if enabled ~= wisp.tr.Enabled then
			wisp.tr.Enabled = enabled
			if enabled then wisp.tr:Clear() end
		end
	end
	if hk.host then
		hk.host.CFrame = cframe
		local crackA = hintK * (0.55 + 0.45 * beat)
		if math.abs(crackA - (hk.crackA or -1)) > 0.02 then
			hk.crackA = crackA
			local numberSequence = NumberSequence.new(1 - crackA)
			local numberSequence2 = NumberSequence.new(1 - crackA * 0.45)
			for _, crack in ipairs(hk.cracks) do
				crack.b.Transparency = if crack.layer == 1 then numberSequence else numberSequence2
			end
		end
	end
end

function StrikeEgg:HideDecor()
	local zones = Workspace:FindFirstChild("Zones")
	if not zones then return end
	local position = self.pivot.Position
	local v = self.Rs + 10
	local now = os.clock()
	for _, child in ipairs(zones:GetChildren()) do
		local instances = {
			child:FindFirstChild("DecorEggs"),
			child:FindFirstChild("Scenery") and child.Scenery:FindFirstChild("FloorDecor"),
		}
		for _, instance in ipairs(instances) do
			if instance then
				for _, part in ipairs(instance:GetDescendants()) do
					if
						part:IsA("BasePart")
						and not self.hidden[part]
						and part.Name ~= "FD_sectionLine"
						and part.Name ~= "FD_biomeLine"
					then
						local partPosition = part.Position
						if math.abs(partPosition.Z - position.Z) < v + 8 then
							local model = part:FindFirstAncestorWhichIsA("Model")
							local position2
							if model and model:GetAttribute("Role") then
								position2 = model:GetPivot().Position
							else
								position2 = partPosition
							end
							local dx, dz = position2.X - position.X, position2.Z - position.Z

							if dx * dx + dz * dz < v * v and (not model or model:GetAttribute("Role") ~= "Ambient") then
								self.hidden[part] = { t0 = now, from = part.LocalTransparencyModifier }
							end
						end
					end
				end
			end
		end
	end
end

function StrikeEgg:TintAll(color: Color3, material)
	for _, piece in pairs(self.pieces) do
		if piece.name ~= "Core" and piece.name ~= "Outline" then
			piece.part.Color = color
			if material then piece.part.Material = material end
			for _, kid in ipairs(piece.kids or {}) do
				kid.part.Color = color
				if material then kid.part.Material = material end
			end
		end
	end
end

function StrikeEgg:SetLook(look: string?)
	if not look or look == "Normal" then return end
	local success, result = pcall(function()
		return require(ReplicatedStorage.Shared:WaitForChild("EggMutationLooks"))
	end)
	if not success then return end
	local def = if result.DefOf then result.DefOf(look) else result.Defs[look]
	if def and def.tint and def.tint.Shell then self:TintAll(def.tint.Shell, def.material) end
	self.lookFx = result.Apply(self.model, look, self.Rs, self.Hs)
end

function StrikeEgg:EggCF()
	return self.eggCF or self.pivot
end

function StrikeEgg:_recoil(): CFrame
	if not self.impactAt then return CFrame.identity end
	local elapsed = os.clock() - self.impactAt
	if elapsed > 1.6 then return CFrame.identity end
	local v = math.rad(9) * (1.35 - 0.45 * self.eggScale)
	local sum = v * math.exp(-4.2 * elapsed) * math.sin(13 * elapsed + 0.15) + v * 0.35 * math.exp(-14 * elapsed)
	local cross = Vector3.yAxis:Cross(self.dh)
	return CFrame.fromAxisAngle(cross, sum)
end

function StrikeEgg:Impact()
	self.impactAt = os.clock()
	self.chipPush = 0.05 * self.s
end

function StrikeEgg:SetCrack(crackU: number, crackOpen: number)
	self.crackU = crackU
	self.crackOpen = crackOpen
end

function StrikeEgg:ReleaseChip(vel: Vector3)
	local chip = self.chip
	if not chip or chip.free then return end
	chip.free = true
	table.insert(self.bodies, {
		rec = chip, cf = chip.part.CFrame, vel = vel, ang = Vector3.new(
			math.random() - 0.5,
			math.random() - 0.5,
			math.random() - 0.5
		)
			* 18,
		size = 0.4 * self.s,
		life = 0,
		fadeAt = 1.4,
	})
end

function StrikeEgg:Burst()
	if self.burst then return end
	self.burst = true
	local cframe = self:EggCF()
	for _, rec in pairs(self.pieces) do
		if rec.name == "Core" or rec.name == "Outline" then
			setLT(rec, 1)
			rec.gone = true
		elseif not rec.free then
			rec.free = true
			local worldVector = cframe:VectorToWorldSpace(rec.out)
			local product = (7 + math.random() * 5) * (0.7 + 0.3 * self.s)
			local vel = worldVector * product + Vector3.yAxis * (5 + math.random() * 5) * (0.75 + 0.25 * self.s)
			table.insert(self.bodies, {
				rec = rec, cf = rec.part.CFrame, vel = vel,
				ang = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9, size = 0.9
					* self.s,
				life = 0, fadeAt = 1.05 + math.random() * 0.3,
			})
		end
	end
end

function StrikeEgg:_stepBodies(amount: number, y: number)
	local bodies = {}
	for _, body in ipairs(self.bodies) do
		body.life += amount
		body.vel += Vector3.new(0, -48, 0) * amount
		body.vel *= 1 - math.min(0.9, amount * 0.4)
		local position = body.cf.Position + body.vel * amount
		local y2 = y + body.size * 0.25
		if y2 > position.Y then
			position = Vector3.new(position.X, y2, position.Z)
			if body.vel.Y < -2 then
				body.vel = Vector3.new(body.vel.X * 0.55, -body.vel.Y * 0.28, body.vel.Z * 0.55)
				body.ang *= 0.6
			else
				body.vel = Vector3.new(
					body.vel.X * (1 - math.min(1, amount * 6)),
					0,
					body.vel.Z * (1 - math.min(1, amount * 6))
				)
				body.ang *= 1 - math.min(1, amount * 5)
			end
		end
		local vector = body.ang * amount
		body.cf = CFrame.new(position) * CFrame.Angles(vector.X, vector.Y, vector.Z) * body.cf.Rotation
		local lt = clamp01((body.life - body.fadeAt) / 0.45)
		setLT(body.rec, lt)
		body.rec.lt = lt
		if lt < 1 then
			table.insert(bodies, body)
		else
			body.rec.gone = true
		end
	end
	self.bodies = bodies
end

function StrikeEgg:Update(p: number)
	local now = os.clock()

	local progress = (now - self.fadeIn) / 0.45
	local smoothed = smooth(progress)
	for k, v in pairs(self.hidden) do
		if k.Parent then
			local progress2 = (now - v.t0) / 0.45
			local smoothed2 = smooth(progress2)
			k.LocalTransparencyModifier = v.from + (1 - v.from) * smoothed2
		end
	end
	local eggCF = self.pivot * self:_recoil() * self.tilt + Vector3.yAxis * self.lift
	self.eggCF = eggCF
	local parts = {}
	local list = {}

	local crackU, crackOpen = self.crackU, self.crackOpen
	local flag = false

	local product = crackU * (self.maxDist + 0.5)
	local localVector = self.pivot:VectorToObjectSpace(self.d)
	for _, piece in pairs(self.pieces) do
		if not piece.free and not piece.gone then
			local position = Vector3.zero
			if piece.name == "Chip" then
				position = localVector * self.chipPush
			elseif piece.name ~= "Core" and piece.name ~= "Outline" then
				local ratio = (product - piece.dist) / (1.2 * self.kH * self.s + 0.01)
				local gap = crackOpen * smooth(ratio)
				piece.gap = gap
				position = piece.out * (gap + self.swell)
			end
			local product2 = eggCF * CFrame.new(position) * piece.loc
			table.insert(parts, piece.part)
			table.insert(list, product2)
			for _, kid in ipairs(piece.kids or {}) do
				table.insert(parts, kid.part)
				table.insert(list, product2 * kid.rel)
			end

			local lt = 1 - smoothed
			if self.suppressed then lt = 1 end
			if piece.name == "Core" and not (self.crackU > 0 or self.chipPush > 0 or flag) then
				lt = 1
			end
			if piece.name == "Outline" then
				local v = self.crackU * 3
				lt = math.max(lt, smooth(v))
			end
			if math.abs((piece.lt or 1) - lt) > 0.001 then
				setLT(piece, lt)
				piece.lt = lt
			end
		end
	end
	self:_stepBodies(math.min(p, 0.05), self.pivot.Y)
	for _, body in ipairs(self.bodies) do
		table.insert(parts, body.rec.part)
		table.insert(list, body.cf)
		for _, kid in ipairs(body.rec.kids or {}) do
			table.insert(parts, kid.part)
			table.insert(list, body.cf * kid.rel)
		end
	end
	if #parts > 0 then Workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged) end
	if self.lookFx then
		if self.burst then
			self.lookOutAt = self.lookOutAt or now
			local progress2 = (now - self.lookOutAt) / 0.5
			local smoothed2 = smooth(progress2)
			pcall(self.lookFx.Update, self.lookFx, p, 1 - smoothed2)
			if now - self.lookOutAt > 0.75 then
				pcall(self.lookFx.Destroy, self.lookFx)
				self.lookFx = nil
			end
		else
			pcall(self.lookFx.Update, self.lookFx, p, if self.suppressed then 0 else smoothed)
		end
	end
	if self.hk then
		local success, result = pcall(self._stepHint, self, now, eggCF)
		if not success then
			warn("[StrikeEgg] hint step:", result)
			self.hk = nil
		end
	end
end

function StrikeEgg:SeamWorld(world)
	local cframe = self:EggCF()
	return cframe * world.loc, cframe:VectorToWorldSpace(world.n)
end

function StrikeEgg:GroundColor()
	if self.groundCol then return self.groundCol end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { self.folder }
	for _, childName in ipairs({ "Effects", "Projectiles" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(
		self.pivot.Position + Vector3.new(0, 3, 0) + self.side * (self.Rs + 1.5),
		Vector3.new(0, -8, 0),
		raycastParams
	)
	self.groundCol = if raycastResult then raycastResult.Instance.Color else Color3.fromRGB(120, 180, 80)
	return self.groundCol
end

function StrikeEgg:Destroy()
	if self.lookFx then
		pcall(self.lookFx.Destroy, self.lookFx)
		self.lookFx = nil
	end
	for k, v in pairs(self.hidden) do
		if k.Parent then k.LocalTransparencyModifier = v.from end
	end
	self.hidden = {}
	if self.model then self.model:Destroy() end
	self.model = nil
end

StrikeEgg.Profiles = EggStrikeProfiles

return StrikeEgg