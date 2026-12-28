local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SplitConfig = require(Shared:WaitForChild("SplitConfig"))
require(Shared:WaitForChild("ThrowMath"))
local Assets = ReplicatedStorage:WaitForChild("Assets")
local ThrowCamera = require(script.Parent:WaitForChild("ThrowCamera"))
local FlightAudio = require(script.Parent:WaitForChild("FlightAudio"))
local CineAudio = require(script.Parent:WaitForChild("CineAudio"))
local StrikeBanner = require(script.Parent:WaitForChild("StrikeBanner"))

local SplitFX = {}

local white = Color3.fromRGB(255, 255, 255)
local color = Color3.fromRGB(150, 215, 255)
local _ = Color3.fromRGB(70, 150, 255)

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function easeOutCubic(progress)
	progress = clamp01(progress)
	return 1 - (1 - progress) ^ 3
end
local function easeOutBack(p)
	p = clamp01(p)

	return 1 + 2.55 * (p - 1) ^ 3 + 1.55 * (p - 1) ^ 2
end

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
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

local lastTime = os.clock()
RunService:BindToRenderStep("SpearFlightFrameClock", Enum.RenderPriority.First.Value, function()
	lastTime = os.clock()
end)
function SplitFX.NewWarp(baseReal: number)
	local warp = { baseReal = baseReal, baseFlight = 0, rate = 1 }
	function warp:get()
		return self.baseFlight + math.max(0, lastTime - self.baseReal) * self.rate
	end
	function warp:setRate(rate: number)
		local now = os.clock()
		self.baseFlight += (now - self.baseReal) * self.rate
		self.baseReal = now
		self.rate = rate
	end
	return warp
end

local function newArc(folder, count: number, x: number)
	local arc = { parts = {} }
	for i = 1, count do
		arc.parts[i] = newPart(folder, {
			Name = "Arc",
			Material = Enum.Material.Neon,
			Color = white,
			Size = Vector3.new(x, x, 1),
			Transparency = 1,
		})
	end
	function arc:set(
		vector3: Vector3,
		vector3_2: Vector3,
		object: Random,
		p: number,
		color: Color3,
		transparency: number
	)
		local len = #self.parts
		local difference = vector3_2 - vector3
		local magnitude = difference.Magnitude
		if magnitude < 0.05 then
			for _, part in ipairs(self.parts) do
				part.Transparency = 1
			end
			return
		end
		local unit = difference.Unit
		local cross = unit:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = unit:Cross(Vector3.xAxis) end
		cross = cross.Unit
		local unit2 = unit:Cross(cross).Unit
		local currentVector3 = vector3
		for i = 1, len do
			local fraction = i / len
			local target = vector3 + difference * fraction
			if i < len then
				local max = p * magnitude * math.sin(math.pi * fraction)
				target += cross * object:NextNumber(-max, max) + unit2 * object:NextNumber(-max, max)
			end
			local part = self.parts[i]
			local distance = (target - currentVector3).Magnitude
			part.Size = Vector3.new(part.Size.X, part.Size.Y, math.max(distance, 0.05))
			part.CFrame = CFrame.lookAt((currentVector3 + target) / 2, target)
			part.Color = color
			part.Transparency = transparency
			currentVector3 = target
		end
	end
	function arc:hide()
		for _, part in ipairs(self.parts) do
			part.Transparency = 1
		end
	end
	return arc
end

local function newRing(folder, color: Color3, width: number)
	local anchor = newPart(folder, { Name = "Ring", Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
	local atts = {}
	for i = 1, 20 do
		local attachment = Instance.new("Attachment")
		attachment.Parent = anchor
		atts[i] = attachment
	end
	local beams = {}
	for i = 1, 20 do
		local beam = Instance.new("Beam")
		beam.Attachment0 = atts[i]
		beam.Attachment1 = atts[i % 20 + 1]
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Segments = 1
		beam.Width0 = width
		beam.Width1 = width
		beam.Color = ColorSequence.new(color)
		beam.Transparency = NumberSequence.new(0)
		beam.Parent = anchor
		beams[i] = beam
	end
	local ring = { anchor = anchor, atts = atts, beams = beams }

	function ring:set(cframe: CFrame, value: number, value2: number, width: number?)
		self.anchor.CFrame = cframe
		for i = 1, 20 do
			local angle = (i - 1) / 20 * math.pi * 2
			self.atts[i].Position = Vector3.new(math.cos(angle) * value, math.sin(angle) * value, 0)
		end
		local numberSequence = NumberSequence.new(clamp01(value2))
		for _, beam in ipairs(self.beams) do
			beam.Transparency = numberSequence
			if width then
				beam.Width0 = width
				beam.Width1 = width
			end
		end
	end
	return ring
end

local function formation(count: number)
	local v = count - 1
	local vectors = {}
	if v == 1 then
		vectors[1] = Vector2.new(2.7, 0.55)
	elseif v == 2 then
		vectors[1] = Vector2.new(-2.8, -0.35)
		vectors[2] = Vector2.new(2.8, -0.35)
	elseif v == 4 then
		vectors[1] = Vector2.new(-2.7, -0.4)
		vectors[2] = Vector2.new(2.7, -0.4)
		vectors[3] = Vector2.new(-5.2, -1.6)
		vectors[4] = Vector2.new(5.2, -1.6)
	else
		local function arc(p: number, p2: number, degrees)
			for _, degrees2 in ipairs(degrees) do
				local angle = math.rad(degrees2)
				table.insert(vectors, Vector2.new(math.sin(angle) * p, (math.cos(angle) - 1) * p * 0.55 + p2))
			end
		end
		arc(6.4, 0, { -42, -21, 21, 42 })
		arc(9.2, -3, { -48, -24, 0, 24, 48 })
		while v < #vectors do
			table.remove(vectors)
		end
		while v > #vectors do
			table.insert(vectors, Vector2.new((#vectors % 2 == 0 and 1 or -1) * (#vectors + 3), -5))
		end
	end
	return vectors
end

local function landSpots(count: number)
	local count2 = count - 1
	local vectors = {}
	local v = count * 0.55 + 4.2
	for i = 1, count2 do
		local angle = (i - 0.5) / count2 * math.pi * 2 + 0.4
		local product = v * (i % 2 == 0 and 0.72 or 1)
		table.insert(vectors, Vector2.new(math.cos(angle) * product, math.sin(angle) * product * 0.8 + 1.2))
	end
	return vectors
end

local function makeCopy(parent, childName: string, p)
	local spear = Assets.Spears:FindFirstChild(childName) or Assets.Spears:FindFirstChild("Master_Spear")
	if not spear then return nil end
	local splitSpear = spear:Clone()
	splitSpear.Name = "SplitSpear"
	local spearHandle = splitSpear:FindFirstChild("SpearHandle")
	for _, descendant in ipairs(splitSpear:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
		elseif descendant:IsA("BaseScript") or descendant:IsA("Sound") then
			descendant:Destroy()
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
			descendant.Enabled = false
		end
	end
	local splitGlow = Instance.new("Highlight")
	splitGlow.Name = "SplitGlow"
	splitGlow.FillColor = color:Lerp(p.Primary, 0.35)
	splitGlow.FillTransparency = 0.5
	splitGlow.OutlineColor = p.Primary
	splitGlow.OutlineTransparency = 0.05
	splitGlow.DepthMode = Enum.HighlightDepthMode.Occluded
	splitGlow.Parent = splitSpear
	if spearHandle then
		local tipOffset = splitSpear:GetAttribute("TipOffset") or 2
		local s0 = Instance.new("Attachment")
		s0.Name = "S0"
		s0.Position = Vector3.new(0, 0, tipOffset * 0.8)
		s0.Parent = spearHandle
		local s1 = Instance.new("Attachment")
		s1.Name = "S1"
		s1.Position = Vector3.new(0, 0, tipOffset * 0.8 + 3)
		s1.Parent = spearHandle
		local splitStreak = Instance.new("Beam")
		splitStreak.Name = "SplitStreak"
		splitStreak.Attachment0 = s0
		splitStreak.Attachment1 = s1
		splitStreak.Color = ColorSequence.new(white, color:Lerp(p.Primary, 0.4))
		splitStreak.LightEmission = 1
		splitStreak.LightInfluence = 0
		splitStreak.FaceCamera = true
		splitStreak.Width0 = 0.45
		splitStreak.Width1 = 0.02
		splitStreak.Segments = 1
		splitStreak.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		splitStreak.Parent = spearHandle
		local splitSparks = Instance.new("ParticleEmitter")
		splitSparks.Name = "SplitSparks"
		splitSparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		splitSparks.Color = ColorSequence.new(white, color)
		splitSparks.LightEmission = 1
		splitSparks.LightInfluence = 0
		splitSparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		splitSparks.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		splitSparks.Lifetime = NumberRange.new(0.15, 0.3)
		splitSparks.Speed = NumberRange.new(1, 3)
		splitSparks.SpreadAngle = Vector2.new(180, 180)
		splitSparks.Rate = 10
		splitSparks.LockedToPart = true
		splitSparks.Parent = s0
	end
	splitSpear.Parent = parent
	return splitSpear
end

local function makeScreen()
	local splitScreenFX = Instance.new("ScreenGui")
	splitScreenFX.Name = "SplitScreenFX"
	splitScreenFX.IgnoreGuiInset = true
	splitScreenFX.ResetOnSpawn = false
	splitScreenFX.DisplayOrder = 35
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(225, 240, 255)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = splitScreenFX
	splitScreenFX.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return splitScreenFX, frame
end

local function screenRing(parent, vector: Vector2, p: number, thickness: number, duration: number, color: Color3)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(vector.X, vector.Y)
	frame.Size = UDim2.fromOffset(30, 30)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = thickness
	uiStroke.Transparency = 0.1
	uiStroke.Parent = frame
	frame.Parent = parent
	TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(p, p),
	}):Play()
	TweenService:Create(uiStroke, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
		Thickness = 1,
	}):Play()
	Debris:AddItem(frame, duration + 0.05)
end

local function groundImpact(folder, vector: Vector3, p: number, random, p2)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { effectsFolder(), (Workspace:FindFirstChild("Projectiles")) }
	local raycastResult = Workspace:Raycast(vector + Vector3.new(0, 4, 0), Vector3.new(0, -10, 0), raycastParams)
	local raycastResultVector = raycastResult and raycastResult.Position or vector
	local color = raycastResult and raycastResult.Instance.Color or Color3.fromRGB(120, 180, 80)
	local part = newPart(folder, {
		Name = "SplitImpact",
		Transparency = 1,
		Size = Vector3.new(1, 0.2, 1),
		CFrame = CFrame.new(raycastResultVector + Vector3.new(0, 0.2, 0)),
	})
	local impactDust = Assets.VFX:FindFirstChild("ImpactDust")
	if impactDust then
		local impactDustClone = impactDust:Clone()
		impactDustClone.Parent = part
		for _, emitter in ipairs(impactDustClone:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Color = ColorSequence.new(color:Lerp(Color3.fromRGB(245, 240, 225), 0.75))
				emitter:Emit(math.floor((emitter:GetAttribute("Burst") or 8) * p))
			end
		end
	end

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, p2.Primary:Lerp(white, 0.4))
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Lifetime = NumberRange.new(0.3, 0.6)
	particleEmitter.Speed = NumberRange.new(10, 22)
	particleEmitter.SpreadAngle = Vector2.new(70, 70)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Acceleration = Vector3.new(0, -30, 0)
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	particleEmitter:Emit(math.floor(p * 14))
	Debris:AddItem(part, 2.5)

	for _ = 1, math.floor(p * 2 + 3) do
		local part2 = newPart(folder, {
			Name = "SplitDebris", Anchored = false,
			Size = Vector3.one * random:NextNumber(0.3, 0.6),
			Color = color:Lerp(Color3.fromRGB(90, 60, 35), random:NextNumber(0.2, 0.6)), Material = Enum.Material.SmoothPlastic,
			CFrame = CFrame.new(raycastResultVector + Vector3.new(0, 0.5, 0))
				* CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0),
		})
		part2.CollisionGroup = "Projectiles"
		local angle = random:NextNumber(0, 2 * math.pi)
		part2.AssemblyLinearVelocity = Vector3.new(
			math.cos(angle) * random:NextNumber(5, 11),
			random:NextNumber(16, 28),
			math.sin(angle) * random:NextNumber(5, 11)
		)
		part2.AssemblyAngularVelocity = Vector3.new(
			random:NextNumber(-10, 10),
			random:NextNumber(-10, 10),
			random:NextNumber(-10, 10)
		)
		task.delay(1, function()
			if part2.Parent then
				TweenService:Create(part2, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(part2, 1.5)
	end
	return raycastResultVector
end

local currentState

function SplitFX.Start(object, data, object2)
	SplitFX.Cancel()
	local split = data.Split
	local v = split and SplitConfig.Get(split.Tier)
	if not v or not object or not object.traj then return nil end
	local count = math.clamp(split.Count or v.Count, 2, 10)
	local intensity = v.Intensity
	local reducedMotion = ThrowCamera.ReducedMotion()
	local duration = object.traj.Duration
	local splitAt = SplitConfig.SplitAt(duration)
	local clamped = math.max(0.15, splitAt - v.Buildup * v.SlowRate)
	local unit = Vector3.new(data.Facing.X, 0, data.Facing.Z).Unit

	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local random = Random.new(data.ThrowId or 1)

	local folder = Instance.new("Folder")
	folder.Name = "SplitFX_" .. tostring(data.ThrowId)
	folder.Parent = effectsFolder()
	local screen, frame = makeScreen()

	local state = { folder = folder, gui = screen, conns = {}, copies = {}, landed = false, done = false }
	currentState = state

	local handle = object.handle
	local splitGather = Instance.new("Attachment")
	splitGather.Name = "SplitGather"
	splitGather.Parent = handle
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.6, 0.45),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.15),
		NumberSequenceKeypoint.new(1, 0.6),
	})
	particleEmitter.Lifetime = NumberRange.new(0.35, 0.55)
	particleEmitter.Speed = NumberRange.new(5, 8)
	particleEmitter.LockedToPart = true
	particleEmitter.Rate = 0
	particleEmitter.Parent = splitGather
	local part = newPart(folder, {
		Name = "SplitHaze",
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.ForceField,
		Color = color,
		Transparency = 1,
		Size = Vector3.new(3, 3, 3),
	})
	local part2 = newPart(folder, {
		Name = "SplitCore",
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.Neon,
		Color = white,
		Transparency = 1,
		Size = Vector3.new(0.5, 0.5, 0.5),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 16
	pointLight.Brightness = 0
	pointLight.Shadows = false
	pointLight.Parent = part2
	local arcs = {}
	for i = 1, if count >= 3 then 4 else 3 do
		arcs[i] = newArc(folder, 6, 0.07)
	end
	local arcs2 = {}
	for i = 1, math.floor(4 + 4 * intensity) do
		arcs2[i] = newArc(folder, 7, 0.11)
	end
	local list = {}

	local attachment = Instance.new("Attachment")
	attachment.Parent = part2
	local particleEmitter2 = Instance.new("ParticleEmitter")
	particleEmitter2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter2.Color = ColorSequence.new(white, color:Lerp(v.Primary, 0.3))
	particleEmitter2.LightEmission = 1
	particleEmitter2.LightInfluence = 0
	particleEmitter2.Orientation = Enum.ParticleOrientation.VelocityParallel
	particleEmitter2.Squash = NumberSequence.new(-3)
	particleEmitter2.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.7),
		NumberSequenceKeypoint.new(1, 0.1),
	})
	particleEmitter2.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter2.Lifetime = NumberRange.new(0.25, 0.45)
	particleEmitter2.Speed = NumberRange.new(40, 80)
	particleEmitter2.SpreadAngle = Vector2.new(180, 180)
	particleEmitter2.Drag = 4
	particleEmitter2.Rate = 0
	particleEmitter2.Parent = attachment

	local rim = object.aura and object.aura.rim
	local kind = "cruise"
	local lastTime = 0
	local lastTime2 = 0
	local count2 = 0
	local lastTime3 = 0
	local vectors = formation(count)
	local vectors2 = landSpots(count)
	local sound, sound2, sound3
	local renderStepped = false
	local max = math.max(splitAt + 0.2, duration - math.min(0.75, (duration - splitAt) * 0.45))

	local function cam()
		return Workspace.CurrentCamera
	end
	local function screenPoint(worldPoint: Vector3): Vector2
		local viewportPoint = cam():WorldToViewportPoint(worldPoint)
		return Vector2.new(viewportPoint.X, viewportPoint.Y)
	end

	local function startBuildup()
		kind = "buildup"
		lastTime = os.clock()
		object2:setRate(v.SlowRate)
		ThrowCamera.SetFocus(0.55 + 0.35 * intensity)
		FlightAudio.SetDuck(0.3)
		CineAudio.DuckMusic(0.35)
		particleEmitter.Rate = 30 + 60 * intensity
		local buildup = v.Buildup
		sound = CineAudio.Play("EnergyHum", {
			vol = 0.75,
			speed = 0.8,
			fadeIn = 0.25,
			life = buildup + 0.1,
			fadeOut = 0.35,
		})
		CineAudio.Ramp(sound, { PlaybackSpeed = 1.3 }, buildup)
		sound2 = CineAudio.Play("Crackle", {
			vol = 0.35 + 0.25 * intensity,
			speed = 1.05,
			fadeIn = 0.2,
			life = buildup,
			fadeOut = 0.25,
		})

		CineAudio.Play("Riser", {
			vol = 0.45 + 0.25 * intensity,
			startAt = math.max(0, 4.05 - buildup),
			life = buildup + 0.05,
			fadeOut = 0.05,
		})
		if v.Choir then
			sound3 = CineAudio.Play("Choir", {
				vol = 0.55 + 0.25 * intensity,
				fadeIn = buildup * 0.8,
				life = buildup + 2.4,
				fadeOut = 1.6,
			})
		end
	end

	local function doSplit(cframe: CFrame)
		kind = "reveal"
		lastTime2 = os.clock()
		object2:setRate(0.35)
		particleEmitter.Rate = 0
		local position = cframe.Position

		CineAudio.Play("SplitBoom", { vol = 0.75 + 0.25 * intensity, life = 3.4, fadeOut = 1.2 })
		CineAudio.Play("SplitBlast", { vol = 0.5 + 0.3 * intensity, speed = 0.85, life = 2 })
		CineAudio.Play("Zap", {
			vol = 0.45,
			speed = 1.1,
			life = 1.4,
		})

		local v2 = if count >= 10 then 3 elseif count >= 3 then 2 else 1
		CineAudio.Play("Crackle", {
			vol = ({ 0.45, 0.55, 0.75 })[v2],
			speed = ({ 1.35, 1.25, 1.1 })[v2],
			life = 0.45,
			fadeOut = 0.2,
		})
		CineAudio.Play("ThunderRoll", {
			vol = ({ 0.3, 0.45, 0.7 })[v2],
			speed = ({ 1.1, 1, 0.88 })[v2],
			life = ({ 1, 1.5, 2 })[v2],
			fadeOut = ({ 0.5, 0.7, 0.9 })[v2],
		})
		if v2 >= 2 then
			CineAudio.Play("TransitionBoom", {
				vol = if v2 == 3 then 0.75 else 0.45,
				speed = if v2 == 3 then 0.88 else 1.05,
				life = if v2 == 3 then 1.8 else 1.3,
				fadeOut = 0.7,
			})
		end

		FlightAudio.SetDuck(1)

		local product = (reducedMotion and 0.22 or 0.5) * (0.55 + 0.45 * intensity)
		frame.BackgroundTransparency = 1 - product
		TweenService:Create(
			frame,
			TweenInfo.new(0.28 + 0.15 * intensity, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 }
		):Play()
		local vector = screenPoint(position)
		local viewportSize = cam().ViewportSize
		screenRing(
			screen,
			vector,
			math.max(viewportSize.X, viewportSize.Y) * (0.9 + 0.6 * intensity),
			10 + 8 * intensity,
			0.55,
			Color3.fromRGB(230, 245, 255)
		)
		if intensity > 0.7 then
			screenRing(screen, vector, math.max(viewportSize.X, viewportSize.Y) * 0.6, 6, 0.42, v.Primary)
		end

		ThrowCamera.Kick(5 + 9 * intensity, 0.18 + 0.32 * intensity, 5.5)
		ThrowCamera.SetFocus(-(0.25 + 0.45 * intensity))

		StrikeBanner.Show(v, reducedMotion)

		part2.CFrame = CFrame.new(position)
		part2.Transparency = 0
		part2.Size = Vector3.new(0.6, 0.6, 0.6)
		pointLight.Brightness = 8
		TweenService:Create(part2, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.one * (4 + 5 * intensity),
			Transparency = 1,
		}):Play()
		TweenService:Create(pointLight, TweenInfo.new(0.6), { Brightness = 0 }):Play()
		particleEmitter2:Emit(math.floor(24 + 40 * intensity))
		part.Transparency = 1
		local cframe2 = CFrame.lookAt(position, position + unit)
		for i = 1, if intensity > 0.7 then 3 else 2 do
			local ring = newRing(folder, if i == 2 then color:Lerp(v.Primary, 0.5) else white, 0.5)
			table.insert(list, {
				ring = ring,
				t0 = os.clock() + (i - 1) * 0.07,
				cf = cframe2 * CFrame.Angles(0, 0, i * 0.4),
				max = (7 + 9 * intensity) * ((i - 1) * 0.35 + 1),
				dur = i * 0.08 + 0.5,
				w = 0.55 + 0.25 * intensity,
			})
		end
		for _, arc in ipairs(arcs2) do
			local unit3 = (
				unit2 * random:NextNumber(-1, 1)
				+ Vector3.yAxis * random:NextNumber(-1, 1)
				+ unit * random:NextNumber(-0.4, 0.4)
			).Unit
			arc:set(
				position,
				position + unit3 * random:NextNumber(3, 6 + 4 * intensity),
				random,
				0.25,
				if random:NextNumber() < 0.5 then white else color,
				0
			)
		end
		task.delay(0.12, function()
			for _, arc in ipairs(arcs2) do
				arc:hide()
			end
		end)
		for _, arc in ipairs(arcs) do
			arc:hide()
		end
		if rim then
			rim.OutlineTransparency = 0
			rim.FillColor = color
			rim.FillTransparency = 0.45
		end

		for i = 1, count - 1 do
			local copy = makeCopy(folder, data.SpearId, v)
			if copy then
				if object.AddProgressTarget then object:AddProgressTarget(copy) end
				table.insert(state.copies, {
					model = copy,
					off = vectors[i] or Vector2.new(0, 0),
					spot = vectors2[i] or Vector2.new(0, 0),
					delay = (i - 1) * (count >= 10 and 0.025 or 0.04),
				})
			end
		end
	end

	local function startAccel()
		kind = "accel"

		local result = object2:get()
		local clamped = math.max(0.35, duration - (os.clock() - object2.releaseReal))
		local rate = math.clamp((duration - result) / clamped, 1, 2.4)
		object2:setRate(rate)
		ThrowCamera.SetFocus(-(0.15 + 0.25 * intensity))
		CineAudio.Play("Streak", { vol = 0.8, speed = 1.05, life = 2.6, fadeOut = 0.5 })
		if count >= 3 then
			CineAudio.Play("Streak2", {
				vol = 1.6,
				speed = 0.9,
				delay = 0.25,
				startAt = 0.2,
				life = 1.5,
			})
		end
		CineAudio.DuckMusic(0.55)
	end

	local function placeCopies(cframe: CFrame, p: number, now: number)
		local elapsed = now - lastTime2
		local ratio = (p - max) / math.max(0.05, duration - max)
		local alpha = smooth(ratio)
		local ground = data.Ground
		local sum, count = Vector3.zero, 1
		for _, copy in ipairs(state.copies) do
			local v = (elapsed - copy.delay) / 0.5
			local easeOutBack2 = easeOutBack(v)
			local sum2 = unit2 * (copy.off.X * easeOutBack2) + Vector3.yAxis * (copy.off.Y * easeOutBack2)
			local v2 = unit2 * copy.spot.X + unit * copy.spot.Y

			local sum3 = ground + v2
			if math.abs(sum3.X) > 46 then
				v2 = Vector3.new(math.sign(sum3.X) * 46 - ground.X, 0, v2.Z)
			end
			local lerped = sum2:Lerp(v2, alpha)

			local cframe2 = CFrame.Angles(0, -copy.off.X * 0.035 * easeOutBack2 * (1 - alpha), 0)
			copy.model:PivotTo((cframe + lerped) * cframe2)
			sum += lerped
			count += 1
		end

		ThrowCamera.SetFormationOffset(sum / count)
	end

	table.insert(state.conns, RunService.RenderStepped:Connect(function()
		if state.done then return end
		local now = os.clock()
		local result = object2:get()
		local v2 = if object.landed then object.finalCF or object.handle.CFrame else object:GetLiveCFrame()
		local position = v2.Position
		if kind == "cruise" then
			if result >= clamped then startBuildup() end
		elseif kind == "buildup" then
			local elapsed = now - lastTime
			local clamp01_2 = clamp01(elapsed / v.Buildup)
			local max = math.rad(0.6 + 3.2 * clamp01_2 * clamp01_2) * (reducedMotion and 0.4 or 1)
			object:SetJitter(CFrame.Angles(random:NextNumber(-max, max), random:NextNumber(-max, max), 0))

			part.CFrame = CFrame.new(position)
			part.Size = Vector3.one * (3.2 + 1.2 * clamp01_2)
			part.Transparency = 0.82 - 0.22 * clamp01_2
			part2.CFrame = CFrame.new(position)
			pointLight.Brightness = 1.5 * clamp01_2
			if rim then
				rim.OutlineTransparency = 0.4 * (1 - clamp01_2)
				rim.FillColor = color
				rim.FillTransparency = 1 - 0.45 * clamp01_2
			end

			if now - lastTime3 > 0.06 then
				lastTime3 = now
				local tipOffset = object.tipOffset or 2
				for _, arc in ipairs(arcs) do
					if random:NextNumber() < 0.35 + 0.55 * clamp01_2 then
						local position2 = (
							v2
							* CFrame.new(
								random:NextNumber(-0.4, 0.4),
								random:NextNumber(-0.4, 0.4),
								random:NextNumber(-tipOffset, tipOffset)
							)
						).Position
						local unit3 = (unit2 * random:NextNumber(-1, 1) + Vector3.yAxis * random:NextNumber(-1, 1)).Unit
						arc:set(
							position2,
							position2 + unit3 * random:NextNumber(1.2, 2.2 + 1.5 * clamp01_2),
							random,
							0.3,
							if random:NextNumber() < 0.6 then white else color,
							0.05
						)
					else
						arc:hide()
					end
				end
			end

			while count2 < #v.Hits and elapsed >= v.Buildup - v.Hits[count2 + 1] do
				count2 += 1
				local v3 = count2

				CineAudio.Play("TransitionBoom", {
					vol = v3 * 0.1 + 0.28 + 0.12 * intensity,
					speed = 1.45 - v3 * 0.1,
					life = 0.6,
					fadeOut = 0.35,
				})
				CineAudio.Play("Zap", { vol = v3 * 0.06 + 0.14, speed = v3 * 0.08 + 0.62, life = 0.4, fadeOut = 0.2 })
				ThrowCamera.Kick(v3 * 0.8 + 1.2, 0.04 + v3 * 0.03 * intensity, 9)
				if not reducedMotion then
					frame.BackgroundTransparency = 1 - v3 * 0.08 * intensity
					TweenService:Create(frame, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
				end
				particleEmitter:Emit(v3 * 6 + 10)
			end
			if elapsed >= v.Buildup then
				object:SetJitter(nil)
				doSplit(v2)
			end
		elseif kind == "reveal" or kind == "accel" then
			if kind == "reveal" and now - lastTime2 >= 0.45 then startAccel() end

			for i = #list, 1, -1 do
				local item = list[i]
				local progress = (now - item.t0) / item.dur
				if progress >= 1 then
					item.ring.anchor:Destroy()
					table.remove(list, i)
				elseif progress >= 0 then
					item.ring:set(
						item.cf,
						0.4 + item.max * easeOutCubic(progress),
						progress * progress,
						item.w * (1 - 0.6 * progress)
					)
				else
					item.ring:set(item.cf, 0.01, 1)
				end
			end

			if kind == "accel" and not renderStepped then
				local clamp01_2 = clamp01((now - lastTime2 - 0.45) / 0.6)
				for _, copy in ipairs(state.copies) do
					local spearHandle = copy.model:FindFirstChild("SpearHandle")
					local s1 = spearHandle and spearHandle:FindFirstChild("S1")
					if s1 then
						s1.Position = Vector3.new(0, 0, (object.tipOffset or 2) * 0.8 + 3 + 9 * clamp01_2)
					end
				end
				if clamp01_2 >= 1 then renderStepped = true end
			end
			if not object.landed then
				placeCopies(v2, result, now)
			elseif not state.landed then
				state.landed = true
				SplitFX._land(state, object, data, v, count, random, unit2, unit)
			end
		end
	end))

	object2.releaseReal = object2.baseReal
	return state
end

function SplitFX._land(state, object, data, p, count, random, unit, unit2)
	local finalCF = object.finalCF or object.handle.CFrame
	local ground = data.Ground
	local intensity = p.Intensity
	for i, copy in ipairs(state.copies) do
		local v = unit * copy.spot.X + unit2 * copy.spot.Y
		local sum = ground + v
		if math.abs(sum.X) > 46 then v = Vector3.new(math.sign(sum.X) * 46 - ground.X, 0, v.Z) end
		copy.model:PivotTo(finalCF + v)
		local spearHandle = copy.model:FindFirstChild("SpearHandle")
		local splitStreak = spearHandle and spearHandle:FindFirstChild("SplitStreak")
		if splitStreak then splitStreak.Enabled = false end
		local splitSparks = spearHandle
			and spearHandle:FindFirstChild("S0")
			and spearHandle.S0:FindFirstChild("SplitSparks")
		if splitSparks then splitSparks.Rate = 2 end

		task.delay(i % 4 * 0.035, function()
			if not state.folder.Parent then return end
			groundImpact(state.folder, ground + v, if count >= 10 then 0.55 else 0.8, random, p)
		end)
	end

	local _cframe = CFrame.new(ground + Vector3.new(0, 0.35, 0)) * CFrame.Angles(math.rad(90), 0, 0)
	local list = {}
	local count2 = if count >= 10 then 4 elseif count >= 3 then 3 else 2
	for i = 1, count2 do
		local vector
		if i == 1 then
			vector = ground
		else
			vector = ground
				+ unit * state.copies[math.min(i, #state.copies)].spot.X
				+ unit2 * state.copies[math.min(i, #state.copies)].spot.Y
		end
		local ring = newRing(
			state.folder,
			if i == 1 then p.Primary:Lerp(Color3.new(1, 1, 1), 0.45) else Color3.fromRGB(255, 240, 200),
			0.6
		)
		table.insert(list, {
			ring = ring,
			t0 = os.clock() + (i - 1) * 0.06,
			cf = CFrame.new(vector + Vector3.new(0, 0.35, 0)) * CFrame.Angles(math.rad(90), 0, 0),
			max = if i == 1 then 9 + 9 * intensity else 4 + 3 * intensity,
			dur = 0.55,
		})
	end
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local renderStepped = false
		for _, item in ipairs(list) do
			local progress = (now - item.t0) / item.dur
			if progress < 1 then
				renderStepped = true
				if progress >= 0 then
					item.ring:set(
						item.cf,
						0.5 + item.max * easeOutCubic(progress),
						progress ^ 1.5,
						0.7 * (1 - 0.6 * progress)
					)
				else
					item.ring:set(item.cf, 0.01, 1)
				end
			elseif item.ring.anchor.Parent then
				item.ring.anchor:Destroy()
			end
		end
		if not renderStepped then renderSteppedConnection:Disconnect() end
	end)
	table.insert(state.conns, renderSteppedConnection)

	CineAudio.Play("Slam", { vol = 0.7 + 0.25 * intensity, speed = 0.9, life = 1.8 })
	CineAudio.Play("Rubble", { vol = 0.55, delay = 0.08, life = 1.2 })
	CineAudio.Play("Debris", { vol = 0.5, delay = 0.18, life = 1.1 })
	if count >= 3 then
		CineAudio.Play("Slam", { vol = 0.45, speed = 1.08, delay = 0.09, life = 1.4 })
		CineAudio.Play("Slam", { vol = 0.35, speed = 0.82, delay = 0.17, life = 1.6 })
	end
	ThrowCamera.Kick(3 + 3 * intensity, 0.12 + 0.12 * intensity, 7)
	CineAudio.DuckMusic(0.4)
	state.done = false
end

function SplitFX.Cleanup(flag: boolean?)
	local previousState = currentState
	if not previousState then return end
	currentState = nil
	previousState.done = true
	for _, conn in ipairs(previousState.conns) do
		conn:Disconnect()
	end
	if previousState.folder then previousState.folder:Destroy() end
	if previousState.gui then previousState.gui:Destroy() end
	StrikeBanner.Clear()
	ThrowCamera.SetFocus(0)
	ThrowCamera.SetFormationOffset(Vector3.zero)
	FlightAudio.SetDuck(1)
	if flag then CineAudio.StopAll(0.3) end
end

function SplitFX.Cancel()
	SplitFX.Cleanup(true)
end

function SplitFX.CloneLanded()
	local currentState2 = currentState
	local landed = {}
	if not currentState2 then return landed end
	for _, copy in ipairs(currentState2.copies or {}) do
		if copy.model and copy.model.Parent then
			local success, result = pcall(function() return copy.model:Clone() end)
			if success and result then
				table.insert(landed, { model = result, cf = copy.model:GetPivot() })
			end
		end
	end
	return landed
end

function SplitFX.IsActive(): boolean
	return currentState ~= nil
end

SplitFX.NewArc = newArc
SplitFX.NewRing = newRing

return SplitFX