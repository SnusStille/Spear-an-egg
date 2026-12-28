local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local SpearVFX = require(Shared:WaitForChild("SpearVFX"))
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local FlightStages = require(Shared:WaitForChild("FlightStages"))
local Assets = ReplicatedStorage:WaitForChild("Assets")

local FlightEncounter = require(script.Parent:WaitForChild("FlightEncounter"))

local SpearFlight = {}
SpearFlight.__index = SpearFlight

local function buildRollTable(traj)
	local duration = traj and traj.Duration
	if type(duration) ~= "number" or duration ~= duration or duration <= 0.05 then return nil end
	local position = ThrowMath.CFrameAt(traj, 0).Position
	local function omega(p: number): number
		local position2 = ThrowMath.CFrameAt(traj, p).Position
		local magnitude = Vector2.new(position2.X - position.X, position2.Z - position.Z).Magnitude
		local v = (1 - math.exp(-magnitude / 700)) * 12.5 + 3.5
		local clamped = math.clamp((p - (duration - 0.22)) / 0.22, 0, 1)
		return v * (1 - clamped * 0.4 * clamped * (3 - clamped * 2))
	end
	local list = { 0 }
	local scaledDuration = duration / 95
	local v = omega(0)
	for i = 1, 95 do
		local omega2 = omega(i * scaledDuration)
		list[i + 1] = list[i] + (v + omega2) * 0.5 * scaledDuration
		v = omega2
	end
	local item = list[#list]
	if item <= 0 or item ~= item then return nil end

	local ratio = math.max(1, math.floor(item / (2 * math.pi) + 0.5)) * (2 * math.pi) / item
	for i = 1, #list do
		list[i] *= ratio
	end
	return { a = list, dur = duration }
end

local function effectsFolder()
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local white = Color3.fromRGB(255, 255, 255)
local color = Color3.fromRGB(170, 215, 255)

local function makeAura(parent, tipOffset: number)
	local function att(name: string, z: number, value: number?)
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.Position = Vector3.new(0, value or 0, z)
		attachment.Parent = parent
		return attachment
	end
	local attachment = att("AuraTip", -tipOffset * 0.85)
	local auraMid = Instance.new("Attachment")
	auraMid.Name = "AuraMid"
	auraMid.Position = Vector3.zero
	auraMid.Parent = parent

	local attachment2 = att("AuraBack", tipOffset * 0.8)
	local glows = {}
	for _, parent2 in ipairs({ attachment, auraMid, attachment2 }) do
		local auraGlow = Instance.new("ParticleEmitter")
		auraGlow.Name = "AuraGlow"
		auraGlow.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		auraGlow.Color = ColorSequence.new(white, color)
		auraGlow.LightEmission = 1
		auraGlow.LightInfluence = 0
		auraGlow.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(1, 0.1) })
		auraGlow.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		})
		auraGlow.Lifetime = NumberRange.new(0.1, 0.16)
		auraGlow.Speed = NumberRange.new(0)
		auraGlow.LockedToPart = true
		auraGlow.Rate = 40
		auraGlow.ZOffset = -0.5
		auraGlow.Parent = parent2
		table.insert(glows, auraGlow)
	end
	local auraSparks = Instance.new("ParticleEmitter")
	auraSparks.Name = "AuraSparks"
	auraSparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	auraSparks.Color = ColorSequence.new(white, color)
	auraSparks.LightEmission = 1
	auraSparks.LightInfluence = 0
	auraSparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) })
	auraSparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	auraSparks.Lifetime = NumberRange.new(0.12, 0.25)
	auraSparks.Speed = NumberRange.new(1, 3)
	auraSparks.SpreadAngle = Vector2.new(180, 180)
	auraSparks.Rate = 18
	auraSparks.Parent = auraMid

	local attachment0 = att("AuraStreak0", tipOffset * 0.8)
	local attachment3 = att("AuraStreak1", tipOffset * 0.8 + 3)
	local auraStreak = Instance.new("Beam")
	auraStreak.Name = "AuraStreak"
	auraStreak.Attachment0 = attachment0
	auraStreak.Attachment1 = attachment3
	auraStreak.Color = ColorSequence.new(white, color)
	auraStreak.LightEmission = 1
	auraStreak.LightInfluence = 0
	auraStreak.FaceCamera = true
	auraStreak.Width0 = 0.24
	auraStreak.Width1 = 0.02
	auraStreak.Segments = 1
	auraStreak.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	auraStreak.Parent = parent

	local auraAirStreaks = Instance.new("ParticleEmitter")
	auraAirStreaks.Name = "AuraAirStreaks"
	auraAirStreaks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	auraAirStreaks.Color = ColorSequence.new(white, color)
	auraAirStreaks.LightEmission = 0.8
	auraAirStreaks.LightInfluence = 0
	auraAirStreaks.Orientation = Enum.ParticleOrientation.VelocityParallel
	auraAirStreaks.Squash = NumberSequence.new(-2.6)
	auraAirStreaks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.05) })
	auraAirStreaks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	auraAirStreaks.Lifetime = NumberRange.new(0.12, 0.2)
	auraAirStreaks.Speed = NumberRange.new(14, 22)
	auraAirStreaks.EmissionDirection = Enum.NormalId.Back
	auraAirStreaks.SpreadAngle = Vector2.new(9, 9)
	auraAirStreaks.LockedToPart = true
	auraAirStreaks.Rate = 0
	auraAirStreaks.Parent = auraMid

	local auraBurst = Instance.new("ParticleEmitter")
	auraBurst.Name = "AuraBurst"
	auraBurst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	auraBurst.Color = ColorSequence.new(white, color)
	auraBurst.LightEmission = 1
	auraBurst.LightInfluence = 0
	auraBurst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
	auraBurst.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	auraBurst.Lifetime = NumberRange.new(0.18, 0.32)
	auraBurst.Speed = NumberRange.new(10, 16)
	auraBurst.SpreadAngle = Vector2.new(180, 180)
	auraBurst.LockedToPart = true
	auraBurst.Rate = 0
	auraBurst.Parent = auraMid
	local auraRim = Instance.new("Highlight")
	auraRim.Name = "AuraRim"
	auraRim.FillTransparency = 1
	auraRim.OutlineColor = Color3.fromRGB(235, 245, 255)
	auraRim.OutlineTransparency = 1
	auraRim.DepthMode = Enum.HighlightDepthMode.Occluded
	return {
		glows = glows, sparks = auraSparks, streak = auraStreak, streakEnd = attachment3, streakBase = tipOffset * 0.8, rim = auraRim,
		streaks = auraAirStreaks, burst = auraBurst,
		lastSn = 0,
		flash = 0,
	}
end
local function updateAura(aura, lastSn: number)
	local v = math.sqrt(lastSn)
	for _, glow in ipairs(aura.glows) do
		glow.Rate = v * 50 + 40
	end
	aura.sparks.Rate = v * 40 + 14

	aura.flash = math.max(0, (aura.flash or 0) - 0.06)
	local flash = aura.flash
	aura.streakEnd.Position = Vector3.new(0, 0, aura.streakBase + 2.5 + v * 4.5 + 2 * flash)
	aura.streak.Width0 = v * 0.12 + 0.18 + 0.15 * flash

	local clamped = math.clamp((lastSn - (aura.lastSn or 0)) * 60, 0, 1)
	aura.lastSn = lastSn
	if aura.streaks then aura.streaks.Rate = (clamped * 70 + 12) * v end
end

local function pulseAura(aura, color: Color3?, value: number?)
	if not aura or not aura.burst then return end
	local v = if color then color:Lerp(white, 0.55) else white
	aura.burst.Color = ColorSequence.new(white, v)
	aura.burst:Emit(math.ceil((value or 18) * 0.55))
	aura.flash = 1
end

local function stopAura(aura)
	for _, glow in ipairs(aura.glows) do
		glow.Enabled = false
	end
	aura.sparks.Enabled = false
	aura.streak.Enabled = false
	if aura.streaks then aura.streaks.Enabled = false end
	TweenService:Create(aura.rim, TweenInfo.new(0.35), { OutlineTransparency = 1 }):Play()
end

local function makeProgress(handle, tip: number)
	local progress = {
		handle = handle, tip = tip, arcs = {}, rings = {}, flows = {}, lastRoll = 0, lastColorS = -1,
		rng = Random.new(), burstAt = 0, flowT = -1, t0 = os.clock(),
	}
	local function att(position: Vector3)
		local stageFx = Instance.new("Attachment")
		stageFx.Name = "StageFx"
		stageFx.Position = position
		stageFx.Parent = handle
		return stageFx
	end
	local function beam(attachment0, attachment1, width: number, p: number, zOffset: number)
		local stageFx = Instance.new("Beam")
		stageFx.Name = "StageFx"
		stageFx.Attachment0 = attachment0
		stageFx.Attachment1 = attachment1
		stageFx.FaceCamera = true
		stageFx.Segments = 1
		stageFx.LightEmission = 1
		stageFx.LightInfluence = 0
		stageFx.Width0 = width
		stageFx.Width1 = width
		stageFx.Transparency = NumberSequence.new(p)
		stageFx.ZOffset = zOffset
		stageFx.Enabled = false
		stageFx.Parent = handle
		return stageFx
	end
	for i = 1, 3 do
		local arc = { atts = {}, core = {}, glow = {} }
		for j = 0, 5 do
			arc.atts[j] = att(Vector3.zero)
		end
		for j = 1, 5 do
			arc.glow[j] = beam(arc.atts[j - 1], arc.atts[j], 0.22, 0.5, -0.2)
			arc.core[j] = beam(arc.atts[j - 1], arc.atts[j], 0.06, 0.05, 0)
		end
		progress.arcs[i] = arc
	end
	for i = 1, 3 do
		local ring = { atts = {}, beams = {} }
		for j = 1, 10 do
			ring.atts[j] = att(Vector3.zero)
		end

		for j = 1, 10 do
			ring.beams[j] = beam(ring.atts[j], ring.atts[j % 10 + 1], 0.08, 0.6, -0.3)
		end
		progress.rings[i] = ring
	end
	for i = 1, 3 do
		local angle = (i - 1) * math.rad(120) + 0.5
		local vector3 = Vector3.new(math.cos(angle), math.sin(angle), 0)
		local stageFx = att(Vector3.new(0, 0, -tip - 0.4))
		local a1 = att(vector3 * 0.3 + Vector3.new(0, 0, tip + 4))
		stageFx.Axis = vector3
		stageFx.SecondaryAxis = Vector3.zAxis
		a1.Axis = vector3
		a1.SecondaryAxis = Vector3.zAxis
		local beam2 = beam(stageFx, a1, 0.07, 0.6, -0.4)
		beam2.Segments = 10
		beam2.FaceCamera = true
		beam2.Width1 = 0.015
		beam2.CurveSize0 = 1.2
		beam2.CurveSize1 = -0.9
		progress.flows[i] = { beam = beam2, a1 = a1, dir = vector3 }
	end
	local stageFx = Instance.new("PointLight")
	stageFx.Name = "StageFx"
	stageFx.Brightness = 0
	stageFx.Range = 6
	stageFx.Shadows = false
	stageFx.Parent = handle
	progress.light = stageFx
	local stageFx2 = Instance.new("ParticleEmitter")
	stageFx2.Name = "StageFx"
	stageFx2.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	stageFx2.LightEmission = 1
	stageFx2.LightInfluence = 0
	stageFx2.Rate = 0
	stageFx2.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0) })
	stageFx2.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 1) })
	stageFx2.Lifetime = NumberRange.new(0.08, 0.16)
	stageFx2.Speed = NumberRange.new(5, 11)
	stageFx2.SpreadAngle = Vector2.new(180, 180)
	stageFx2.LockedToPart = true
	stageFx2.Parent = handle
	progress.bursts = stageFx2
	return progress
end

local function updateProgress(progress, aura, lastColorS: number, speedFraction: number)
	local sample, color, v = FlightStages.Sample(lastColorS)
	local v2 = math.sqrt(speedFraction)
	local rng = progress.rng
	local now = os.clock()

	if math.abs(lastColorS - progress.lastColorS) > 0.015 then
		progress.lastColorS = lastColorS
		local colorSequence = ColorSequence.new(sample, color)
		if aura then
			for _, glow in ipairs(aura.glows) do
				glow.Color = colorSequence
			end
			aura.sparks.Color = colorSequence
			aura.streak.Color = colorSequence
			if aura.streaks then aura.streaks.Color = colorSequence end
			aura.rim.OutlineColor = sample:Lerp(color, math.min(1, lastColorS) * 0.45)
		end
		local colorSequence2 = ColorSequence.new(color)
		local colorSequence3 = ColorSequence.new(sample:Lerp(Color3.new(1, 1, 1), 0.5))
		for _, arc in ipairs(progress.arcs) do
			for i = 1, 5 do
				arc.glow[i].Color = colorSequence2
				arc.core[i].Color = colorSequence3
			end
		end
		local colorSequence4 = ColorSequence.new(sample:Lerp(color, math.min(1, lastColorS) * 0.5))
		for _, ring in ipairs(progress.rings) do
			for _, beam in ipairs(ring.beams) do
				beam.Color = colorSequence4
			end
		end
		local colorSequence5 = ColorSequence.new(Color3.new(1, 1, 1), sample:Lerp(color, math.min(1, lastColorS) * 0.5))
		for _, flow in ipairs(progress.flows) do
			flow.beam.Color = colorSequence5
		end
		progress.light.Color = color
		progress.bursts.Color = ColorSequence.new(sample, color)
	end

	if aura then
		aura.streakEnd.Position += Vector3.new(0, 0, 1.6 * v)
		aura.streak.Width0 += 0.12 * v
		if aura.streaks then aura.streaks.Rate = aura.streaks.Rate * (1 + 1.2 * v) + 8 * v * v2 end
	end
	progress.light.Brightness = (0.25 + 1.5 * v) * (v2 * 0.5 + 0.5)
	progress.light.Range = 5 + 5 * v

	local v3
	if lastColorS < 0.55 then
		v3 = 0
	elseif lastColorS < 1.6 then
		v3 = 1
	elseif lastColorS < 2.5 then
		v3 = 2
	else
		v3 = 3
	end
	if now - progress.lastRoll > 0.05 then
		progress.lastRoll = now
		local tip = progress.tip
		for i, arc in ipairs(progress.arcs) do
			if i <= v3 and rng:NextNumber() < 0.85 then
				local number = rng:NextNumber(-tip * 0.95, tip * 0.1)
				local product = tip * rng:NextNumber(0.6, 1.25)
				local number2 = rng:NextNumber(0, 2 * math.pi)
				local product2 = rng:NextNumber(1.5, 3.2) * (rng:NextNumber() < 0.5 and -1 or 1)
				local v4 = 0.22 + 0.16 * v
				for j = 0, 5 do
					local fraction = j / 5
					local angle = number2 + product2 * fraction
					local product3 = v4 * (0.7 + 0.6 * rng:NextNumber())
					arc.atts[j].Position = Vector3.new(
						math.cos(angle) * product3,
						math.sin(angle) * product3,
						number + product * fraction
					)
				end
				local numberSequence = NumberSequence.new(1 - (0.55 + 0.45 * v))
				for j = 1, 5 do
					arc.glow[j].Enabled = true
					arc.core[j].Enabled = true
					arc.glow[j].Width0 = 0.14 + 0.16 * v
					arc.glow[j].Width1 = arc.glow[j].Width0
					arc.core[j].Transparency = numberSequence
				end
			else
				for j = 1, 5 do
					arc.glow[j].Enabled = false
					arc.core[j].Enabled = false
				end
			end
		end
	end
	local v4 = 0.85 - 0.4 * v
	local elapsed = now - progress.t0
	for i, ring in ipairs(progress.rings) do
		local remainder = (elapsed / v4 + (i - 1) / 3) % 1
		local product = (1 - remainder) * (0.14 + 0.3 * v) * (v2 * 0.65 + 0.35)
		local enabled = product > 0.03
		local z = -progress.tip * 0.5 + remainder * (3 + 3 * v + v2 * 2)
		local v5 = 0.22 + remainder * (0.5 + 0.8 * v)
		local numberSequence = NumberSequence.new(1 - product)
		for j = 1, 10 do
			local angle = 2 * math.pi * j / 10
			ring.atts[j].Position = Vector3.new(math.cos(angle) * v5, math.sin(angle) * v5, z)
			local beam = ring.beams[j]
			beam.Enabled = enabled
			if enabled then
				beam.Transparency = numberSequence
				beam.Width0 = 0.04 + 0.05 * v
				beam.Width1 = beam.Width0
			end
		end
	end

	local flowT = math.floor((0.15 + 0.4 * v) * math.clamp((speedFraction - 0.1) * 2, 0, 1) * 40) / 40
	if flowT ~= progress.flowT then
		progress.flowT = flowT
		for _, flow in ipairs(progress.flows) do
			flow.beam.Enabled = flowT > 0.01
			flow.beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 1 - flowT),
				NumberSequenceKeypoint.new(1, 1),
			})
			flow.beam.Width0 = 0.05 + 0.07 * v
			flow.beam.CurveSize0 = 1 + 0.9 * v
			flow.a1.Position = flow.dir * 0.3 + Vector3.new(0, 0, progress.tip + 3 + 2.5 * v)
		end
	end

	if lastColorS >= 1.7 and now >= progress.burstAt then
		progress.burstAt = now + (0.65 - 0.3 * v) * (0.7 + 0.6 * rng:NextNumber())
		progress.bursts:Emit(math.floor(3 + 6 * v))
	end
end

local function stopProgress(progress)
	if not progress then return end
	for _, arc in ipairs(progress.arcs) do
		for i = 1, 5 do
			arc.glow[i].Enabled = false
			arc.core[i].Enabled = false
		end
	end

	for _, ring in ipairs(progress.rings) do
		for _, beam in ipairs(ring.beams) do
			beam.Enabled = false
		end
	end
	for _, flow in ipairs(progress.flows) do
		flow.beam.Enabled = false
	end
	progress.light.Enabled = false
end

function SpearFlight:AddProgressTarget(instance)
	local spearHandle = instance:FindFirstChild("SpearHandle")
	if not spearHandle then return end
	local tipOffset = instance:GetAttribute("TipOffset") or self.tipOffset
	local stageFx = Instance.new("Attachment")
	stageFx.Name = "StageFx"
	stageFx.Position = Vector3.new(0, 0, tipOffset * 0.8)
	stageFx.Parent = spearHandle
	local stageFx2 = Instance.new("Attachment")
	stageFx2.Name = "StageFx"
	stageFx2.Position = Vector3.new(0, 0, tipOffset * 0.8 + 3.5)
	stageFx2.Parent = spearHandle
	local stageFx3 = Instance.new("Beam")
	stageFx3.Name = "StageFx"
	stageFx3.Attachment0 = stageFx
	stageFx3.Attachment1 = stageFx2
	stageFx3.FaceCamera = true
	stageFx3.Segments = 1
	stageFx3.LightEmission = 1
	stageFx3.LightInfluence = 0
	stageFx3.Width0 = 0.26
	stageFx3.Width1 = 0.02
	stageFx3.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
	stageFx3.Parent = spearHandle
	self.progressTargets = self.progressTargets or {}
	table.insert(self.progressTargets, { beam = stageFx3, a1 = stageFx2, tip = tipOffset })
end

function SpearFlight.new(payload, opts)
	local self = setmetatable({}, SpearFlight)
	self.payload = payload
	self.opts = opts
	local spear = Assets.Spears:FindFirstChild(payload.SpearId) or Assets.Spears:FindFirstChild("Master_Spear")
	local spearClone = spear:Clone()
	spearClone.Name = "FlyingSpear_" .. tostring(payload.ThrowId)
	if payload.EggStrike then spearClone:SetAttribute("EggStrike", true) end
	local spearHandle = spearClone:FindFirstChild("SpearHandle")
	for _, part in ipairs(spearClone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = part == spearHandle
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	local tipOffset = spearClone:GetAttribute("TipOffset") or 2

	local heldScale = spearClone:GetAttribute("HeldScale") or 1
	self.held = heldScale

	self.traj = ThrowMath.Build(
		payload.Start,
		payload.ClientTarget or payload.Ground,
		payload.Apex,
		payload.Duration,
		tipOffset * heldScale
	)

	if opts.encounter then
		local success, result = pcall(FlightEncounter.Build, self.traj, payload, tipOffset * heldScale)
		if success then
			self.enc = result
		else
			warn("[SpearFlight] flight encounter off for this throw:", result)
		end
		if self.enc then
			self.enc.getTime = opts.getTime

			function self.enc.getTip(x: number)
				return self:_cframeAt(math.max(0, x)), self.tipOffset * (self.vizScale or 1)
			end
		end
	end

	self.rollSpeed = 3.5
	self.rollTable = buildRollTable(self.traj)
	self.model = spearClone
	self.handle = spearHandle
	self.tipOffset = tipOffset
	self.landed = false
	self.vizScale = 1
	self.baseScale = spearClone:GetScale()

	local isSupported = SpearVFX.IsSupported(spearClone)
	if not isSupported then
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(-0.09, 0, 0.6)
		attachment.Parent = spearHandle
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(0.09, 0, 0.6)
		attachment2.Parent = spearHandle
		local flightTrailClone = Assets.VFX:FindFirstChild("FlightTrail"):Clone()
		flightTrailClone.Attachment0 = attachment
		flightTrailClone.Attachment1 = attachment2
		flightTrailClone.Enabled = false
		flightTrailClone.Parent = spearHandle
		self.trail = flightTrailClone
	end

	spearClone:PivotTo(self:_cframeAt(0))
	self.aura = makeAura(spearHandle, tipOffset)
	self.progress = makeProgress(spearHandle, tipOffset)
	self.stage = 0
	self.aura.rim.Adornee = spearClone
	self.aura.rim.Parent = spearClone
	spearClone.Parent = effectsFolder()
	if not opts.hideUntil then
		pulseAura(self.aura, nil, 26)
	end
	if isSupported then
		self.variantVFX = SpearVFX.StartFlight(spearClone, opts.showTrail ~= false)
	elseif self.trail then
		self.trail.Enabled = opts.showTrail ~= false
	end

	if not self.variantVFX then spearClone:SetAttribute("IdleInFlight", true) end
	if heldScale ~= 1 then
		spearClone:ScaleTo(self.baseScale * heldScale)
		self.vizScale = heldScale
	end
	if opts.hideUntil then
		self.hiddenUntil = opts.hideUntil
		self:_setHidden(true)
	end
	self.conn = RunService.RenderStepped:Connect(function() self:_step() end)
	return self
end

function SpearFlight:_setHidden(hidden: boolean)
	if hidden then
		if self.hiddenState then return end
		local hiddenState = {}
		for _, descendant in ipairs(self.model:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.LocalTransparencyModifier = 1
			elseif
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Beam")
				or descendant:IsA("Trail")
				or descendant:IsA("Light")
				or descendant:IsA("Highlight")
				or descendant:IsA("BillboardGui")
			then
				hiddenState[descendant] = descendant.Enabled
				descendant.Enabled = false
			end
		end
		self.hiddenState = hiddenState
	else
		local hiddenState = self.hiddenState
		if not hiddenState then return end
		self.hiddenState = nil
		self.hiddenUntil = nil
		for _, part in ipairs(self.model:GetDescendants()) do
			if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end
		end
		for k, enabled in pairs(hiddenState) do
			if k.Parent then k.Enabled = enabled end
		end
		if self.aura then
			pulseAura(self.aura, nil, 26)
		end
	end
end

function SpearFlight:Reveal()
	self:_setHidden(false)
end

function SpearFlight:IsHidden(): boolean
	return self.hiddenState ~= nil
end

function SpearFlight:SetJitter(jitter: CFrame?)
	self.jitter = jitter
end

function SpearFlight:_rollAt(p: number)
	local rollTable = self.rollTable
	if not rollTable then return p * (self.rollSpeed or 3.5) end
	local len = #rollTable.a
	local product = math.clamp(p / rollTable.dur, 0, 1) * (len - 1)
	local rounded = math.floor(product)
	if rounded >= len - 1 then return rollTable.a[len] end
	return rollTable.a[rounded + 1] + (rollTable.a[rounded + 2] - rollTable.a[rounded + 1]) * (product - rounded)
end

function SpearFlight:_u(time: number)
	if self.enc then return (self.enc:U(time)) end
	return time
end

function SpearFlight:_isDone(time: number)
	if self.enc then return self.enc:Done(time) end
	return self.traj.Duration <= time
end

function SpearFlight:_cframeAt(p: number)
	local cframe

	if self.enc then
		local result = self.enc:U(p)
		cframe = self.enc:GripCF(p) * CFrame.Angles(0, 0, self:_rollAt(result))
	else
		cframe = ThrowMath.CFrameAt(self.traj, p) * CFrame.Angles(0, 0, self:_rollAt(p))
	end
	if self.jitter then cframe *= self.jitter end

	local cosmicAir = tonumber(self.payload.CosmicAir)
	if cosmicAir and cosmicAir > 0 then
		if self.frozenCF then return self.frozenCF end
		local trajFinal = self.enc and self.enc.finalCF or self.trajFinal
		if not trajFinal then
			trajFinal = ThrowMath.FinalCFrame(self.traj)
			self.trajFinal = trajFinal
		end
		local position = trajFinal.Position - trajFinal.LookVector * cosmicAir
		if (cframe.Position - position):Dot(trajFinal.LookVector) >= 0 then
			self.frozenCF = CFrame.new(position) * cframe.Rotation
			return self.frozenCF
		end
	end
	local heldCFrame = self.opts.heldCFrame
	if heldCFrame and p < 0.12 then
		cframe = heldCFrame:Lerp(cframe, smooth(p / 0.12))
	end
	return cframe
end

function SpearFlight:Pulse(color: Color3?)
	if not self.landed and not self.hiddenState then
		pulseAura(self.aura, color)
	end
end

function SpearFlight:GetCFrame()
	return self.handle.CFrame
end

function SpearFlight:GetTipPosition()
	return (
		self.handle.CFrame
		* CFrame.new(0, 0, -self.tipOffset * (if self.held ~= 1 then self.vizScale else 1))
	).Position
end

function SpearFlight:GetLiveCFrame()
	if self.landed or not self.handle.Parent then return self.handle.CFrame end
	local time = self.opts.getTime()
	if self:_isDone(time) then return self.handle.CFrame end
	return self:_cframeAt(math.max(0, time))
end

function SpearFlight:GetFlightTime(): number
	return math.clamp(self:_u(self.opts.getTime()), 0, self.traj.Duration)
end

function SpearFlight:GetVelocity()
	if self.enc then
		return self.enc:Velocity(math.max(0, self.opts.getTime()))
	end
	return ThrowMath.Velocity(self.traj, self:GetFlightTime())
end

function SpearFlight:GetSpeedFraction(): number
	if self.landed then return 0 end
	local velocity = self:GetVelocity()
	return math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / 2300, 0, 1)
end

function SpearFlight:_step()
	local time = self.opts.getTime()
	local duration = self.traj.Duration
	if self.enc then
		local success, result = pcall(self.enc.Update, self.enc, math.max(0, time))
		if not success and not self.encWarned then
			self.encWarned = true
			warn("[SpearFlight] encounter update:", result)
		end
	end
	if not self:_isDone(time) then
		local clamped = math.max(0, self:_u(time))
		local held = self.held or 1
		local vizScale = held + (1.4 - held) * smooth(clamped / 0.35) * smooth((duration - clamped) / 0.3)
		if math.abs(vizScale - self.vizScale) > 0.004 then
			self.model:ScaleTo(self.baseScale * vizScale)
			self.vizScale = vizScale
			if self.progress then self.progress.tip = self.tipOffset * vizScale end
			if self.aura then self.aura.streakBase = self.tipOffset * 0.8 * vizScale end
		end
		self.handle.CFrame = self:_cframeAt(math.max(0, time))
		if self.hiddenState then
			if self.hiddenUntil and clamped >= self.hiddenUntil then
				self:_setHidden(false)
			else
				return
			end
		end
		if self.variantVFX then self.variantVFX:Update() end
		local speedFraction = self:GetSpeedFraction()
		if self.aura then updateAura(self.aura, speedFraction) end
		if self.progress then
			local now = os.clock()
			local elapsed = math.min(now - (self.lastStep or now), 0.1)
			self.lastStep = now
			local stageAt = FlightStages.StageAt(MapConfig.ZToDistance(self:GetTipPosition().Z))
			self.stage += (stageAt - self.stage) * (1 - math.exp(-elapsed * 4))
			updateProgress(self.progress, self.aura, self.stage, speedFraction)
			if self.progressTargets then
				local sample, v, v2 = FlightStages.Sample(self.stage)
				local colorSequence = ColorSequence.new(sample, v)
				for _, progressTarget in ipairs(self.progressTargets) do
					if progressTarget.beam.Parent then
						progressTarget.beam.Color = colorSequence
						progressTarget.beam.Width0 = 0.22 + 0.16 * v2
						progressTarget.a1.Position = Vector3.new(0, 0, progressTarget.tip * 0.8 + 3 + 3 * v2)
					end
				end
			end
		end
		return
	end
	if not self.landed then
		if self.hiddenState then self:_setHidden(false) end
		self.landed = true
		if self.enc then pcall(self.enc.OnLanded, self.enc) end
		self.model:SetAttribute("SpearLanded", true)
		self.model:SetAttribute("IdleInFlight", nil)
		if self.aura then stopAura(self.aura) end
		stopProgress(self.progress)
		if self.progressTargets then
			for _, progressTarget in ipairs(self.progressTargets) do
				progressTarget.beam.Enabled = false
			end
		end
		self.landClock = os.clock()
		if self.trail then self.trail.Enabled = false end
		if self.variantVFX then self.variantVFX:Stop() end
		local held = self.held or 1
		if self.vizScale ~= held then
			self.model:ScaleTo(self.baseScale * held)
			self.vizScale = held
		end
		self.finalCF = (self.enc and self.enc.finalCF or ThrowMath.FinalCFrame(self.traj))
			* CFrame.Angles(0, 0, self:_rollAt(duration))
		if self.frozenCF or tonumber(self.payload.CosmicAir) then
			self.finalCF = self.frozenCF
				or self.finalCF - self.finalCF.LookVector * (tonumber(self.payload.CosmicAir) or 0)
		end
		self.handle.CFrame = self.finalCF
		if self.payload.EggStrike then
			if self.opts.onLanded then task.spawn(self.opts.onLanded, self) end
			self.conn:Disconnect()
			task.delay(1.5, function() self:_handOff() end)
			return
		end
		self:_impact()
		if self.opts.onLanded then task.spawn(self.opts.onLanded, self) end
	end

	local elapsed = os.clock() - self.landClock
	if elapsed < 0.55 then
		local rx = math.exp(-7 * elapsed) * math.rad(7) * math.sin(38 * elapsed)
		local z = self.tipOffset * (self.held or 1)
		local cframe = self.finalCF * CFrame.new(0, 0, -z)
		self.handle.CFrame = cframe * CFrame.Angles(rx, 0, 0) * CFrame.new(0, 0, z)
	else
		self.handle.CFrame = self.finalCF
		self.conn:Disconnect()
		if self.enc and self.enc.offCenter then
			task.delay(10, function() self:Destroy() end)
		else
			self:_handOff()
		end
	end
end

function SpearFlight:_impact()
	local ground = self.traj.Ground
	if SpearVFX.Impact(self.model, ground, self.payload.ThrowId) then return end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { effectsFolder(), (Workspace:FindFirstChild("Projectiles")) }
	local raycastResult = Workspace:Raycast(ground + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), raycastParams)
	local color = raycastResult and raycastResult.Instance.Color or Color3.fromRGB(120, 180, 80)
	local lerpedColor = color:Lerp(Color3.fromRGB(245, 240, 225), 0.78)

	local impactFX = Instance.new("Part")
	impactFX.Name = "ImpactFX"
	impactFX.Anchored = true
	impactFX.CanCollide = false
	impactFX.CanQuery = false
	impactFX.CanTouch = false
	impactFX.Transparency = 1
	impactFX.Size = Vector3.new(1, 0.2, 1)
	impactFX.CFrame = CFrame.new(ground + Vector3.new(0, 0.15, 0))
	impactFX.Parent = effectsFolder()
	local impactDustClone = Assets.VFX:FindFirstChild("ImpactDust"):Clone()
	impactDustClone.Parent = impactFX
	for _, emitter in ipairs(impactDustClone:GetChildren()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Color = ColorSequence.new(lerpedColor)
			emitter:Emit(emitter:GetAttribute("Burst") or 8)
		end
	end
	Debris:AddItem(impactFX, 2)

	local random = Random.new(self.payload.ThrowId)
	for i = 1, 5 do
		local dirtChunk = Instance.new("Part")
		dirtChunk.Name = "DirtChunk"
		dirtChunk.Size = Vector3.one * random:NextNumber(0.22, 0.4)
		dirtChunk.Color = color:Lerp(Color3.fromRGB(90, 60, 35), random:NextNumber(0.3, 0.7))
		dirtChunk.Material = Enum.Material.SmoothPlastic
		dirtChunk.CanQuery = false
		dirtChunk.CanTouch = false
		dirtChunk.CollisionGroup = "Projectiles"
		dirtChunk.CFrame = CFrame.new(ground + Vector3.new(0, 0.4, 0))
			* CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		dirtChunk.Parent = effectsFolder()
		local angle = i / 5 * math.pi * 2 + random:NextNumber(-0.4, 0.4)
		dirtChunk.AssemblyLinearVelocity = Vector3.new(
			math.cos(angle) * random:NextNumber(5, 9),
			random:NextNumber(14, 22),
			math.sin(angle) * random:NextNumber(5, 9)
		)
		dirtChunk.AssemblyAngularVelocity = Vector3.new(
			random:NextNumber(-10, 10),
			random:NextNumber(-10, 10),
			random:NextNumber(-10, 10)
		)
		task.delay(0.9, function()
			if dirtChunk.Parent then
				TweenService:Create(dirtChunk, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(dirtChunk, 1.4)
	end
end

function SpearFlight:_handOff()
	local projectiles = Workspace:FindFirstChild("Projectiles")
	local throwId = self.payload.ThrowId
	local function find()
		if not projectiles then return nil end
		for _, child in ipairs(projectiles:GetChildren()) do
			if child:GetAttribute("ThrowId") == throwId then return child end
		end
		return nil
	end
	local endTime = os.clock() + 3
	task.spawn(function()
		while not find() and os.clock() < endTime do
			task.wait(0.05)
		end
		self:Destroy()
	end)
end

function SpearFlight:Destroy()
	if self.conn then self.conn:Disconnect() end
	if self.enc then
		pcall(self.enc.Destroy, self.enc)
		self.enc = nil
	end
	if self.variantVFX then self.variantVFX:Stop() end
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
end

return SpearFlight