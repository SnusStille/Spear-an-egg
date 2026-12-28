local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local CineReveal = require(script.Parent:WaitForChild("CineReveal"))
local ThrowConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ThrowConfig"))

local Common = {}
Common.__index = Common

local Euler = AvatarActor.Euler
local identity = CFrame.identity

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
local function easeOut(p)
	p = clamp01(p)

	return 1 - (1 - p) * (1 - p)
end

local v = {
	tuck = {
		Waist = Euler(-14), Neck = Euler(-8), RightShoulder = Euler(70, 0, 25), LeftShoulder = Euler(70, 0, -25), RightElbow = Euler(55), LeftElbow = Euler(55),
		RightHip = Euler(78), LeftHip = Euler(62), RightKnee = Euler(-100), LeftKnee = Euler(-88), RightAnkle = Euler(-15), LeftAnkle = Euler(-15),
	},
	reachAir = {
		Waist = Euler(-6), Neck = Euler(-12), RightShoulder = Euler(35, 0, 72), LeftShoulder = Euler(35, 0, -72), RightElbow = Euler(18), LeftElbow = Euler(18),
		RightHip = Euler(26), LeftHip = Euler(10), RightKnee = Euler(-28), LeftKnee = Euler(-18), RightAnkle = Euler(-10), LeftAnkle = Euler(-10),
	},
	landCrouch = {
		Root = Euler(-8),
		Waist = Euler(-24),
		Neck = Euler(16),
		RightShoulder = Euler(18, 0, 40),
		LeftShoulder = Euler(10, 0, -44),
		RightElbow = Euler(32),
		LeftElbow = Euler(30),
	},
	ready = {
		Waist = Euler(-6),
		Neck = Euler(-4),
		RightShoulder = Euler(10, 0, 12),
		LeftShoulder = Euler(10, 0, -12),
		RightElbow = Euler(22),
		LeftElbow = Euler(22),
	},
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
	yank = { Root = Euler(4), Waist = Euler(12), Neck = Euler(10) },
	hold = {
		Waist = Euler(-4),
		Neck = Euler(-8),
		RightShoulder = Euler(46, 0, 18),
		RightElbow = Euler(80),
		LeftShoulder = Euler(16, 0, -16),
		LeftElbow = Euler(30),
	},
	guard = {
		Root = Euler(-6),
		Waist = Euler(-12),
		Neck = Euler(4),
		RightShoulder = Euler(54, 0, 26),
		RightElbow = Euler(86),
		LeftShoulder = Euler(34, 0, -26),
		LeftElbow = Euler(58),
	},
	exitCrouch = {
		Root = Euler(-10),
		Waist = Euler(-30),
		Neck = Euler(14),
		RightShoulder = Euler(-30, 0, 24),
		RightElbow = Euler(40),
		LeftShoulder = Euler(-34, 0, -22),
		LeftElbow = Euler(22),
	},
	flip = {
		Waist = Euler(-32), Neck = Euler(-22), RightShoulder = Euler(62, 0, 26), RightElbow = Euler(92), LeftShoulder = Euler(76, 0, -28), LeftElbow = Euler(86),
		RightHip = Euler(108), LeftHip = Euler(98), RightKnee = Euler(-126), LeftKnee = Euler(-120), RightAnkle = Euler(-20), LeftAnkle = Euler(-20),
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

function Common.new(ctx)
	local self = setmetatable({}, Common)
	self.ctx = ctx
	self.fired = {}
	local cfg = ctx.cfg
	local g, fwd, right = ctx.G, ctx.fwd, ctx.right
	self.gy = ctx.ground and ctx.ground.tile and ctx.ground.surfaceY or g.Y
	self.gcache = {}
	self.gy = self:_groundY(g, true)
	local h0 = if ctx.spear then ctx.spear:HandleCF() else CFrame.new(g + Vector3.new(0, 3, 0))
	self.H0 = h0
	local vector3 = Vector3.new(h0.Position.X, self.gy, h0.Position.Z)
	local faceIn = -right
	local sideR = faceIn:Cross(Vector3.yAxis)
	self.faceIn = faceIn
	self.sideR = sideR
	self.Pg = vector3 - faceIn * 1.3 - sideR * 0.4
	self.Pl = self.Pg - faceIn * 1.3 - fwd * 0.5
	self.Ps = self.Pl - faceIn * 9 + fwd * 1.5
	self.Pr = vector3 - faceIn * (cfg.RingHalf + 1) - sideR * 0.3
	self.away = (-faceIn * 0.85 - fwd * 0.3).Unit

	local outAxis = if ctx.spear then ctx.spear:OutAxis() else Vector3.yAxis
	local length = if ctx.spear then ctx.spear.length else 4
	local y = self.gy + 2.4 - h0.Position.Y
	local clamped = if outAxis.Y > 0.2 then math.clamp(y / outAxis.Y, 0, length * 0.35) else 0
	self.gripOff = outAxis * clamped
	self.outAxis = outAxis
	local y2 = h0.Position.Y + self.gripOff.Y - self.gy
	self.cg = math.clamp(2.9 - y2 * 0.6, 0.35, 1.6)
	self.mouth = if ctx.ground and ctx.ground.Mouth then ctx.ground:Mouth() else g
	self.bottom = if ctx.ground and ctx.ground.Bottom then ctx.ground:Bottom() else g - Vector3.new(0, 5, 0)
	local petSize = ctx.petSize or Vector3.new(4, 4, 4)
	self.stand = Vector3.new(self.mouth.X, self.gy, self.mouth.Z)
		- fwd * (cfg.RingHalf + 0.9 + math.max(petSize.X, petSize.Z) * 0.5)
	self.grip = ThrowConfig.HandOffset or CFrame.new(0, -0.16, 0)
	self.entryCam = nil
	return self
end

function Common:_groundY(vector: Vector3, flag: boolean?)
	local text = math.floor(vector.X * 2) .. "," .. math.floor(vector.Z * 2)
	local entry = self.gcache[text]
	if entry then return entry end
	local filterDescendantsInstances = { self.ctx.folder }
	for _, childName in ipairs({ "Effects", "Projectiles" }) do
		local child = workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local gy = self.gy
	local raycastResult = workspace:Raycast(
		Vector3.new(vector.X, gy + 8, vector.Z),
		Vector3.new(0, -24, 0),
		raycastParams
	)
	local v = if raycastResult then raycastResult.Position.Y else gy
	if not flag and math.abs(v - gy) > 2.5 then v = gy end
	if flag and math.abs(v - gy) > 6 then v = gy end
	self.gcache[text] = v
	return v
end

function Common:_once(key: string, flag: boolean, callback)
	if flag and not self.fired[key] then
		self.fired[key] = true
		callback()
	end
end

function Common:_rootAt(vector: Vector3, faceIn: Vector3, y: number): CFrame
	local actor = self.ctx.actor
	local vector3 = Vector3.new(vector.X, self:_groundY(vector) + actor.standOffset - y, vector.Z)
	return CFrame.lookAt(vector3, vector3 + faceIn)
end

function Common:_stance(vector3: Vector3, vector: Vector3, p: number, p2: number): (Vector3, Vector3)
	local cross = vector:Cross(Vector3.yAxis)
	local product = self.ctx.actor.hipWidth * p
	local vector_2 = vector3 - cross * product - vector * p2
	local vector_3 = vector3 + cross * product + vector * p2
	return
		Vector3.new(vector_2.X, self:_groundY(vector_2), vector_2.Z),
		Vector3.new(vector_3.X, self:_groundY(vector_3), vector_3.Z)
end

function Common:_feet(vector3: Vector3, vector3_2: Vector3, faceIn: Vector3, p: number)
	local actor = self.ctx.actor
	actor:LegIK("Left", vector3, faceIn, p)
	actor:LegIK("Right", vector3_2, faceIn, p)
end

function Common:_solveGrab(
	cframe: CFrame,
	p,
	stance: Vector3,
	vector3: Vector3,
	position: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	vector3_4: Vector3,
	p2: number,
	p3: number,
	lookStep: Vector3?
)
	local actor = self.ctx.actor
	local faceIn = self.faceIn
	local function solve(cframe: CFrame)
		actor:SetPose(cframe, p)
		if lookStep then actor:Look(lookStep, 1, 0.3) end
		self:_feet(stance, vector3, faceIn, 1)
		actor:ArmIK("Right", position, vector3_3, p2)
		actor:ArmIK("Left", vector3_2, vector3_4, p3)
	end
	solve(cframe)
	if p2 > 0.05 then
		for _ = 1, 2 do
			local difference = position - actor:GripPoint("Right")
			if difference.Magnitude < 0.04 then
				break
			end
			local product = math.min(difference.Magnitude, 1.1) * p2
			cframe += difference.Unit * product
			solve(cframe)
		end
	end
end

function Common:_lookStep(gaze: Vector3, gazeW: number, clamped: number)
	if not self.gaze then self.gaze = gaze end
	self.gaze = self.gaze:Lerp(gaze, 1 - math.exp(-clamped * 9))
	self.gazeW = gazeW
	return self.gaze
end

function Common:_look(gaze: Vector3, gazeW: number, clamped: number)
	local gaze2 = self:_lookStep(gaze, gazeW, clamped)
	self.ctx.actor:Look(gaze2, gazeW, 0.35)
end

local function stepFoot(vector3: Vector3, vector3_2: Vector3, value: number, dt: number)
	local alpha = smooth(value)
	return vector3:Lerp(vector3_2, alpha) + Vector3.yAxis * math.sin(math.pi * clamp01(value)) * dt
end

function Common:_dustAt(vector: Vector3, count: number, y: number)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(2, 0.2, 2)
	part.CFrame = CFrame.new(Vector3.new(vector.X, self.gy + 0.15, vector.Z))
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	local color
	if self.ctx.ground and self.ctx.ground.tile then
		color = self.ctx.ground.tile.Color
	else
		color = Color3.fromRGB(170, 150, 130)
	end
	particleEmitter.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.35))
	particleEmitter.LightInfluence = 0.7
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, y * 0.5),
		NumberSequenceKeypoint.new(1, y * 1.6),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.5, 0.9)
	particleEmitter.Speed = NumberRange.new(2, 4.5)
	particleEmitter.SpreadAngle = Vector2.new(80, 80)
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
	particleEmitter.Drag = 3
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	part.Parent = self.ctx.folder
	particleEmitter:Emit(count)
	task.delay(1.5, function() part:Destroy() end)
end

function Common:_ringAt(vector: Vector3, y: number)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Shape = Enum.PartType.Cylinder
	part.Material = Enum.Material.SmoothPlastic
	local color
	if self.ctx.ground and self.ctx.ground.tile then
		color = self.ctx.ground.tile.Color
	else
		color = Color3.fromRGB(170, 150, 130)
	end
	part.Color = color:Lerp(Color3.new(1, 1, 1), 0.5)
	part.Transparency = 0.45
	part.Size = Vector3.new(0.1, 1, 1)
	part.CFrame = CFrame.new(Vector3.new(vector.X, self:_groundY(vector) + 0.08, vector.Z))
		* CFrame.Angles(0, 0, math.rad(90))
	part.Parent = self.ctx.folder
	game:GetService("TweenService"):Create(part, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.1, y, y),
		Transparency = 1,
	}):Play()
	task.delay(0.5, function() part:Destroy() end)
end

function Common:_actor(p: number)
	local ctx = self.ctx
	local actor, spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	local faceIn, sideR = self.faceIn, self.sideR
	local difference = -faceIn * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local difference2 = -faceIn * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local v2 = if spear then spear:OutAxis() else Vector3.yAxis
	local h0 = self.H0
	local flag = false
	local flag2 = false

	local clamped = math.clamp(p - (self.lastT or p), 0, 0.1)
	self.lastT = p
	local position = self.H0.Position + self.gripOff

	if p < cfg.JumpStart then
		return
	elseif p < cfg.Land then
		if actor.hidden then actor:Show() end
		self:_once("jump", true, function() sfx:Play("jump") end)
		self:_once("cloth1", p >= cfg.JumpStart + 0.3, function() sfx:Play("cloth") end)
		local alpha = seg(p, cfg.JumpStart, cfg.Land)
		local position2 = self:_rootAt(self.Pl, faceIn, 0).Position
		local vector3 = Vector3.new(self.Ps.X, position2.Y + 5, self.Ps.Z)

		local position3 = vector3:Lerp(position2, alpha) + Vector3.yAxis * (19.2 * alpha * (1 - alpha))
		local result = blend(v.tuck, v.reachAir, smooth((alpha - 0.4) / 0.55))
		actor:SetPose(
			CFrame.lookAt(position3, position3 + faceIn) * CFrame.Angles(math.rad(-10 * (1 - alpha)), 0, 0),
			result
		)
		local gazeW = 0.4 + 0.6 * smooth(alpha)
		self:_look(position, gazeW, clamped)
	elseif p < cfg.StepStart then
		local result = seg(p, cfg.Land, cfg.RecoverEnd)
		local v3
		if result < 0.25 then
			v3 = 0.95 * smooth(result / 0.25)
		else
			v3 = 0.95 - 0.8 * smooth((result - 0.25) / 0.75)
		end
		local result2 = blend(v.landCrouch, v.ready, smooth((result - 0.3) / 0.7))
		actor:SetPose(self:_rootAt(self.Pl, faceIn, v3), result2)
		self:_look(position, 1, clamped)
		local stance, v4 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		local v5 = (p - cfg.Land) / 0.06
		self:_feet(stance, v4, faceIn, smooth(v5))
		self:_once("land", true, function()
			sfx:Play("land")
			sfx:Play("landThud")
			self:_dustAt(self.Pl, 16, 1.8)
			self:_ringAt(self.Pl, 6)
			ctx.cam:Shake(0.13, 0.3)
		end)
	elseif p < cfg.ReachStart then
		local result = seg(p, cfg.StepStart, cfg.StepEnd)
		local vector = self.Pl:Lerp(self.Pg, smooth(result))
		actor:SetPose(self:_rootAt(vector, faceIn, math.sin(2 * math.pi * result) * 0.05 + 0.15), v.ready)
		self:_look(position, 1, clamped)
		local stance, v3 = self:_stance(self.Pl, faceIn, 1.35, 0.25)
		local stance2, v4 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		local value = result * 2
		self:_feet(stepFoot(stance, stance2, value, 0.35), stepFoot(v3, v4, result * 2 - 1, 0.35), faceIn, 1)
		self:_once("step1", result > 0.2, function() sfx:Play("step") end)
		self:_once("step2", result > 0.7, function() sfx:Play("step") end)
	elseif p < cfg.Yank then
		local result = seg(p, cfg.ReachStart, cfg.Grab)
		local result2 = seg(p, cfg.Brace, cfg.Yank)
		local sum = lerp(0.15, self.cg, smooth(result)) + 0.12 * smooth(result2)
		local result3 = blend(v.ready, v.reach, smooth(result))
		if result2 > 0 then
			result3 = blend(result3, v.brace, smooth(result2) * 0.7)
		end
		local stance, v3 = self:_stance(self.Pg, faceIn, 1.5, 0.45)

		local v4
		if result2 > 0 then
			v4 = Vector3.new(math.sin(p * 61), math.sin(p * 53) * 0.5, math.cos(p * 57)) * 0.025 * smooth(result2 * 3)
		else
			v4 = Vector3.zero
		end
		h0 = self.H0 + v4
		local position2 = h0.Position + self.gripOff
		self:_solveGrab(
			self:_rootAt(self.Pg, faceIn, sum) * CFrame.new(0, 0, 0.14 * smooth(result2)),
			result3,
			stance,
			v3,
			position2,
			position2 - self.outAxis * 0.9,
			difference,
			difference2,
			smooth(result * 1.25),
			smooth((result - 0.15) / 0.85),
			self:_lookStep(position2, 1, clamped)
		)
		self:_once("cloth2", result > 0.1, function() sfx:Play("cloth") end)
		self:_once("grip", cfg.Grab <= p, function() sfx:Play("grip") end)
		self:_once("strain", p >= cfg.Brace + 0.05, function()
			sfx:Play("strain")
			ctx.cam:Shake(0.025, 0.4)
		end)
	elseif p < cfg.Free then
		local result = seg(p, cfg.Yank, cfg.Free)
		local v3 = 1.5 * smooth(result)
		h0 = self.H0 + v2 * v3
		local lerped = lerp(self.cg + 0.12, 0.3, smooth(result))
		local stance, v4 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		local position2 = h0.Position + self.gripOff
		self:_solveGrab(
			self:_rootAt(self.Pg, faceIn, lerped) * CFrame.new(0, 0, 0.14 + 0.1 * smooth(result)),
			blend(v.brace, v.yank, smooth(result)),
			stance,
			v4,
			position2,
			position2 - self.outAxis * 0.9,
			difference,
			difference2,
			1,
			1,
			self:_lookStep(position2 + self.outAxis * (0.6 + 1.2 * smooth(result)), 1, clamped)
		)
		self:_once("extract", p >= cfg.Yank + 0.06, function()
			sfx:Play("extract")
			self:_dustAt(self.ctx.G, 8, 1.1)
			ctx.cam:Shake(0.05, 0.25)
		end)
		self.freeCF = h0
		flag2 = true
	elseif p < cfg.ExitCrouch then
		flag = true
		local result = seg(p, cfg.Free, cfg.LiftEnd)
		local result2 = seg(p, cfg.RetreatStart, cfg.RetreatEnd)
		local vector = self.Pg:Lerp(self.Pr, smooth(result2))
		local sum = lerp(0.3, 0.12, smooth(result)) + math.sin(2 * math.pi * result2) * 0.04
		local result3 = blend(v.yank, v.hold, smooth(result))
		if result2 > 0 then
			result3 = blend(result3, v.guard, smooth(result2))
		end

		local v3 = (p - cfg.RetreatEnd) / 0.3
		local smoothed = smooth(v3)
		if smoothed > 0 then
			result3.Waist = (result3.Waist or identity) * Euler(math.sin(p * 3) * 2 * smoothed)
		end
		actor:SetPose(self:_rootAt(vector, faceIn, sum), result3)

		local position2 = (self.freeCF or self.H0).Position + self.gripOff + self.outAxis * 1.4
		local sum2 = self.mouth + Vector3.new(0, 0.3, 0)
		local v4 = (p - cfg.CrackStart) / 0.45
		self:_look(position2:Lerp(sum2, smooth(v4)), 1, clamped)

		local stance, v5 = self:_stance(self.Pg, faceIn, 1.5, 0.45)
		local stance2, v6 = self:_stance(self.Pr, faceIn, 1.4, 0.3)
		local value = result2 * 2 - 1
		self:_feet(stepFoot(stance, stance2, value, 0.3), stepFoot(v5, v6, result2 * 2, 0.3), faceIn, 1)

		local position3 = (self.freeCF or self.H0).Position + self.gripOff
		actor:ArmIK("Right", position3, difference, 1 - smooth(result / 0.9))
		actor:ArmIK("Left", position3 - self.outAxis * 0.9, difference2, 1 - smooth(result / 0.45))
		self:_once("backstep1", result2 > 0.25, function() sfx:Play("step") end)
		self:_once("backstep2", result2 > 0.75, function() sfx:Play("step") end)
	elseif p < cfg.ExitJump then
		flag = true
		local result = seg(p, cfg.ExitCrouch, cfg.ExitJump)
		actor:SetPose(
			self:_rootAt(self.Pr, faceIn, lerp(0.12, 0.95, smooth(result))),
			blend(v.guard, v.exitCrouch, smooth(result))
		)
		self:_look(self.mouth + Vector3.new(0, 0.3, 0), 1, clamped)
		local stance, v3 = self:_stance(self.Pr, faceIn, 1.4, 0.3)
		self:_feet(stance, v3, faceIn, 1)
	elseif self.exited then
		if not actor.hidden then actor:Hide() end
		if spear then spear:SetVisible(false) end
		return
	else
		flag = true
		local difference3 = cfg.ExitGone - cfg.ExitJump
		local ratio = (p - cfg.ExitJump) / difference3
		local rootAt = self:_rootAt(self.Pr, faceIn, 0.95)
		local position2 = rootAt.Position
		local v3 = if ratio <= 1 then 15 * ratio * (1 - 0.35 * ratio) else 9.75 + 8 * (ratio - 1)
		local position3 = position2 + self.away * (8 * ratio) + Vector3.yAxis * v3
		local sum = 2 * math.pi * smooth(ratio / 0.85) + (if ratio > 0.85 then math.rad(324) * (ratio - 0.85) else 0)
		local cframe = CFrame.lookAt(Vector3.zero, faceIn)
		local rotation = cframe.Rotation
		actor:SetPose(
			CFrame.new(position3) * CFrame.fromAxisAngle(sideR, sum) * rotation,
			blend(v.exitCrouch, v.flip, smooth(ratio / 0.3))
		)
		self:_look(self.mouth + Vector3.new(0, 0.3, 0), 1 - smooth(ratio / 0.25), clamped)
		local v4 = ratio / 0.2
		local remaining = 1 - smooth(v4)
		if remaining > 0 then
			local stance, v5 = self:_stance(self.Pr, faceIn, 1.4, 0.3)
			self:_feet(stance, v5, faceIn, remaining)
		end
		self:_once("flip", true, function()
			sfx:Play("flip")
			self:_dustAt(self.Pr, 8, 1.2)
		end)
		if ratio > 1 and (self:_offScreen() or p > cfg.ExitJump + 3) then
			self.exited = true
		end
	end

	local minValue = math.huge
	for _, v3 in ipairs({ "Left", "Right" }) do
		local entry = actor.cf[v3 .. "Foot"]
		local part = actor.parts[v3 .. "Foot"]
		if not entry or not part then
			continue
		end
		local halfSize = part.Size / 2
		local v4 = math.huge
		for _, v5 in ipairs({ -1, 1 }) do
			for _, v6 in ipairs({ -1, 1 }) do
				v4 = math.min(
					v4,
					(entry * Vector3.new(halfSize.X * v5, -halfSize.Y, halfSize.Z * v6)).Y,
					(entry * Vector3.new(halfSize.X * v5, halfSize.Y, halfSize.Z * v6)).Y
				)
			end
		end
		minValue = math.min(minValue, v4 - self:_groundY(entry.Position))
	end

	if minValue < 0 and minValue > -4 then actor:Lift(-minValue) end

	actor:Commit()
	if spear then
		if flag2 then
			self.contact = actor:PartCF("RightHand"):Inverse() * h0
		end

		if flag then
			local cframe = actor:PartCF("RightHand")
			if not self.contact then
				self.contact = cframe:Inverse() * (self.freeCF or spear:HandleCF())
			end
			if not self.contactT then self.contactT = p end
			local v3 = (p - (self.contactT or p)) / 0.35
			local alpha = smooth(v3)
			spear:SetHandle(cframe * self.contact:Lerp(self.grip, alpha))
		else
			spear:SetHandle(h0)
		end
	end
end

function Common:_offScreen(): boolean
	local actor = self.ctx.actor
	local spear = self.ctx.spear
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera.ViewportSize
	local function inside(worldPoint: Vector3)
		local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(worldPoint)
		return onScreen
			and viewportPoint.Z > 0
			and viewportPoint.X > -40
			and viewportPoint.X < viewportSize.X + 40
			and viewportPoint.Y > -40
			and viewportPoint.Y < viewportSize.Y + 40
	end
	for _, key in ipairs({ "Head", "UpperTorso", "LowerTorso", "LeftFoot", "RightFoot", "LeftHand", "RightHand" }) do
		local entry = actor.cf[key]
		if entry and inside(entry.Position) then
			return false
		end
	end
	if spear and spear.model then
		local cframe, size = spear.model:GetBoundingBox()
		local halfMagnitude = size.Magnitude * 0.5
		if
			inside(cframe.Position)
			or inside(cframe.Position + cframe.LookVector * halfMagnitude)
			or inside(cframe.Position - cframe.LookVector * halfMagnitude)
		then
			return false
		end
	end
	return true
end

function Common:_spearAlone(p: number)
	local spear = self.ctx.spear
	local cfg = self.ctx.cfg
	if not spear then return end
	if p < cfg.Yank then
		spear:SetHandle(self.H0)
	elseif p < cfg.ExitGone then
		local result = seg(p, cfg.Yank, cfg.ExitGone)
		self:_once("extract", true, function() self.ctx.sfx:Play("extract") end)

		spear:SetHandle(
			(
				self.H0
				+ spear:OutAxis() * 1.5 * smooth(result * 3)
				+ self.away * 14 * result * result
				+ Vector3.new(0, 18, 0) * result * result
			)
				* CFrame.Angles(0, 2 * math.pi * result, 0)
		)
	else
		spear:SetVisible(false)
	end
end

function Common:_egg(p: number, _: number)
	local egg = self.ctx.egg
	local cfg = self.ctx.cfg
	local sfx = self.ctx.sfx
	if not egg or egg.broken then return self.eggPos end
	local h = egg.h
	local sum = self.bottom + Vector3.yAxis * (h / 2 + 0.1)
	local difference = self.mouth - Vector3.yAxis * h * 0.22
	local sum2 = self.mouth + Vector3.new(0, 11, 0)
	local sum3 = self.mouth + Vector3.new(0, 6.3, 0)
	local position, cframe

	if p < cfg.EggPeek then
		position = sum
		cframe = CFrame.identity
	elseif p < cfg.EggBurst then
		local result = seg(p, cfg.EggPeek, cfg.EggBurst)
		local v = result / 0.8
		position = sum:Lerp(difference, smooth(v)) - Vector3.new(0, 0.45, 0) * smooth((result - 0.78) / 0.22)
		cframe = CFrame.Angles(math.sin(p * 23) * math.rad(4) * result, 0, math.sin(p * 19) * math.rad(7) * result)
		local rounded = math.floor(result * 5)
		self:_once("rumble" .. rounded, true, function()
			self.ctx.cam:Shake(rounded * 0.025 + 0.02, 0.25)
		end)
	elseif p < cfg.EggApex then
		local result = seg(p, cfg.EggBurst, cfg.EggApex)
		local alpha = 1 - (1 - result) ^ 3
		position = difference:Lerp(sum2, alpha)
		cframe = CFrame.Angles(
			math.sin(math.pi * result) * math.rad(14),
			15.079644737231007 * alpha,
			math.sin(2 * math.pi * result) * math.rad(6)
		)
		self:_once("burst", true, function()
			sfx:Play("burst")
			sfx:Play("boom")
			sfx:Play("stones")
			self:_once("fly", true, function() sfx:Play("fly") end)
			if self.ctx.ground then self.ctx.ground:Burst(p) end
			self.ctx.cam:Shake(0.2, 0.45)
			self:_ringAt(self.mouth, 12)
			egg:SetTrail(40)
		end)
	elseif p < cfg.Hatch then
		local result = seg(p, cfg.EggApex, cfg.EggHover)
		local alpha = 1 + 2.2 * (result - 1) ^ 3 + 1.2 * (result - 1) ^ 2
		position = sum2:Lerp(sum3, alpha) + Vector3.new(0, 0.14, 0) * math.sin((p - cfg.EggApex) * 2.2) * smooth(result)
		local maxValue = 0
		for i, crack in ipairs(cfg.Cracks) do
			if crack <= p then
				maxValue = math.max(maxValue, math.exp(-(p - crack) * 7) * (0.6 + i * 0.25))
			end
			self:_once("crack" .. i, crack <= p, function()
				sfx:Play("eggCrack" .. i)
				egg:Crack(i, self.ctx.cam.cam.CFrame.Position)
				egg:SetGlow(3 + i)
			end)
		end
		cframe = CFrame.Angles(
			maxValue * math.rad(9) * math.sin(p * 40),
			15.079644737231007 + (p - cfg.EggApex) * 0.8,
			maxValue * math.rad(7) * math.cos(p * 37)
		)
		egg:SetTrail(if p < cfg.EggHover then 18 else 4)
	else
		self:_once("hatch", true, function()
			self.eggPos = egg.center and egg.center.Position or sum3

			if self.ctx.style ~= "classic" then
				sfx:Play("hatch")
				sfx:Play("hatchSweet")
			end
			egg:Break()
			self.ctx.cam:Shake(0.08, 0.3)
			self:_startReveal(false)
		end)
		return self.eggPos
	end

	local glow = 0.6 + 2.4 * smooth((p - cfg.GlowStart) / (cfg.EggBurst - cfg.GlowStart))
	if p < cfg.Cracks[1] then egg:SetGlow(glow) end
	egg:Place(CFrame.new(position) * cframe)
	self._once(self, "energy", cfg.GlowStart <= p, function() sfx:Play("energy") end)
	return position
end

function Common:_startReveal(instant: boolean)
	if self.reveal then return end
	local ctx = self.ctx
	self.reveal = CineReveal.new({
		hatch = ctx.hatch, from = self.eggPos or self.mouth + Vector3.new(0, 6.3, 0), stand = self.stand, fwd = ctx.fwd,
		folder = ctx.folder, gui = ctx.gui, sfx = ctx.sfx, style = ctx.style, instant = instant, uiScale = ctx.uiScale,
	})
end

function Common:_shots(p: number, egg: Vector3?)
	local ctx = self.ctx
	local cfg, g, fwd, right = ctx.cfg, ctx.G, ctx.fwd, ctx.right
	local actor = ctx.actor
	local v = actor and actor.cf and actor.cf.UpperTorso and not actor.hidden
	local v2 = if v then actor.cf.UpperTorso.Position else Vector3.new(self.Pl.X, self.gy + 3, self.Pl.Z)
	local v3 = if v and actor.cf.RightHand
		then actor.cf.RightHand.Position:Lerp(actor.cf.LeftHand.Position, 0.5)
		else self.H0.Position
	local lerped = self.H0.Position:Lerp(g, 0.35)
	local v4 = egg or self.mouth + Vector3.new(0, 2, 0)

	local function around(vector3: Vector3, p: number, p2: number, p3: number)
		local cframe = CFrame.fromAxisAngle(Vector3.yAxis, p) * -fwd
		return vector3 + cframe * p2 + Vector3.yAxis * p3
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
				local vector3 = Vector3.new(self.Pl.X, self.gy + 2.4, self.Pl.Z)
				local lerpedVector3 = vector3:Lerp(v2, 0.4)
				return
					around(lerpedVector3, lerp(-0.5, -0.38, t), lerp(13.5, 11, t), lerp(0.9, 1.3, t)),
					lerpedVector3,
					62
			end,
		},
		{
			at = cfg.StepStart,
			blend = 0.55,
			fn = function()
				local t = u(cfg.StepStart, cfg.Free + 0.3)
				local position = self.H0.Position + self.gripOff
				local lerped = v3:Lerp(position, 0.5):Lerp(v2, 0.35)
				return around(lerped, lerp(-0.32, -0.16, t), lerp(7.2, 6.5, t), lerp(0.75, 0.5, t)), lerped, 50
			end,
		},
		{
			at = cfg.Free + 0.3,
			blend = 0.6,
			fn = function()
				local t = u(cfg.Free + 0.3, cfg.EggBurst)
				local difference = self.mouth - Vector3.yAxis * (1.2 * t)
				return around(difference, lerp(-0.3, 0, t), lerp(8.8, 9.6, t), lerp(6.4, 8.2, t)), difference, 60
			end,
		},
		{
			at = cfg.EggBurst - 0.15,
			blend = 0.35,
			fn = function()
				local t = u(cfg.EggBurst - 0.15, cfg.EggHover)
				local lerped = v4:Lerp(g + Vector3.new(0, 1.5, 0), 0.3 * (1 - t))
				local vector3 = Vector3.new(g.X, self.gy, g.Z)
				local v = 74 - 8 * t
				return around(vector3, lerp(-0.2, -0.05, t), lerp(11.5, 10.5, t), lerp(1.1, 1.9, t)), lerped, v
			end,
		},
		{
			at = cfg.EggHover,
			blend = 0.8,
			fn = function()
				local t = u(cfg.EggHover, cfg.Hatch)
				return around(v4, lerp(-0.4, 0.3, t), lerp(8.8, 6.8, t), lerp(0.4, 1, t)), v4, 58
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
	return v5, v6, v7
end

function Common:_flare(p: number, vector3: Vector3?)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local flare = cfg.Flare
	if not flare or not ctx.folder then return end
	local flare2 = self.flare
	if not flare2 then
		if p < cfg.GlowStart then return end
		flare2 = {}
		self.flare = flare2
		local rarityFlare = Instance.new("Part")
		rarityFlare.Name = "RarityFlare"
		rarityFlare.Anchored = true
		rarityFlare.CanCollide = false
		rarityFlare.CanQuery = false
		rarityFlare.CanTouch = false
		rarityFlare.CastShadow = false
		rarityFlare.Transparency = 1
		rarityFlare.Size = Vector3.new(0.2, 0.2, 0.2)
		rarityFlare.CFrame = CFrame.new(self.mouth - Vector3.new(0, 1.2, 0))
		local pointLight = Instance.new("PointLight")
		pointLight.Color = flare
		pointLight.Brightness = 0
		pointLight.Range = 13
		pointLight.Shadows = false
		pointLight.Parent = rarityFlare
		local attachment = Instance.new("Attachment")
		attachment.Parent = rarityFlare
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Rate = 0
		particleEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), flare)
		particleEmitter.LightEmission = 1
		particleEmitter.Lifetime = NumberRange.new(0.6, 1)
		particleEmitter.Speed = NumberRange.new(6, 10)
		particleEmitter.SpreadAngle = Vector2.new(18, 18)
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.65),
			NumberSequenceKeypoint.new(1, 0),
		})
		particleEmitter.Transparency = NumberSequence.new(0.15, 1)
		particleEmitter.Shape = Enum.ParticleEmitterShape.Disc
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		attachment.CFrame = CFrame.new()
		particleEmitter.Parent = attachment
		rarityFlare.Parent = ctx.folder
		flare2.part = rarityFlare
		flare2.light = pointLight
		flare2.emit = particleEmitter
	end
	if not flare2.part.Parent then return end

	local brightness
	if p < cfg.EggBurst then
		brightness = 2 * smooth((p - cfg.GlowStart) / (cfg.EggBurst - cfg.GlowStart))
	elseif p < cfg.Hatch then
		brightness = math.exp(-(p - cfg.EggBurst) * 3) * 1.6 + 1.1
	else
		brightness = math.exp(-(p - cfg.Hatch) * 4) * 3
	end

	flare2.light.Brightness = brightness
	flare2.emit.Rate = if p < cfg.EggBurst then 16 * smooth((p - cfg.GlowStart) / 0.6)
		elseif p < cfg.Hatch then 9
		else 0
	if vector3 and p >= cfg.EggBurst and p < cfg.Hatch then
		flare2.part.CFrame = CFrame.new((self.mouth - Vector3.new(0, 1.2, 0)):Lerp(
			vector3,
			smooth((p - cfg.EggBurst) / 0.5)
		))
	end
	local function pulse(position: Vector3, p: number, p2: number, transparency: number, duration: number)
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = flare
		part.Transparency = transparency
		part.Size = Vector3.one * p
		part.CFrame = CFrame.new(position)
		part.Parent = ctx.folder
		TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = Vector3.one * p2,
			Transparency = 1,
		}):Play()
		task.delay(duration + 0.05, function() part:Destroy() end)
	end
	self:_once("flareBurst", cfg.EggBurst <= p, function()
		pulse(self.mouth, 1.5, cfg.RingHalf * 2.4, 0.45, 0.45)
		flare2.emit:Emit(14)

		local cineWhistleTone = ReplicatedStorage:FindFirstChild("Assets")
			and ReplicatedStorage.Assets:FindFirstChild("Sounds")
			and ReplicatedStorage.Assets.Sounds:FindFirstChild("CineWhistleTone")
		if cineWhistleTone then
			local cineWhistleToneClone = cineWhistleTone:Clone()
			cineWhistleToneClone.Volume = 0.07
			cineWhistleToneClone.PlaybackSpeed = cfg.FlareSfxSpeed or 1.15
			cineWhistleToneClone.Parent = SoundService
			cineWhistleToneClone:Play()
			TweenService:Create(
				cineWhistleToneClone,
				TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Volume = 0 }
			):Play()
			Debris:AddItem(cineWhistleToneClone, 1.2)
		end
	end)
	self:_once("flareHatch", cfg.Hatch <= p, function()
		pulse(self.eggPos or vector3 or self.mouth + Vector3.new(0, 6.3, 0), 2, 9, 0.5, 0.35)
	end)
	if p > cfg.Hatch + 1.2 then flare2.part:Destroy() end
end

function Common:Step(p: number, cam: number)
	local ctx = self.ctx
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 12, ctx.cam.cam.FieldOfView
	end
	if self.skipped then
		if not self.reveal then return end
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v and v2 then ctx.cam:Apply(v, v2, nil, cam, 12, self.gy + 0.8) end
		return
	end
	local cfg = ctx.cfg
	if ctx.actor then
		self:_actor(p)
	else
		self:_spearAlone(p)
	end
	if ctx.ground then
		ctx.ground:Update(p, cfg)
		self:_once("crack", cfg.CrackStart <= p, function()
			ctx.sfx:Play("crack")
			ctx.cam:Shake(0.04, 0.35)
		end)
		self:_once("shift", cfg.ShiftStart <= p, function() ctx.sfx:Play("shift") end)
	end
	local egg = self:_egg(p, cam)
	if ctx.egg then ctx.egg:StepShards(cam, self.gy) end
	if ctx.cfg.Flare then pcall(self._flare, self, p, egg) end
	if self.reveal then
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v then ctx.cam:Apply(v, v2, nil, cam, 5, self.gy + 0.8) end
		return
	end
	local shots, v, v2 = self:_shots(p, egg)
	ctx.cam:Apply(shots, v, v2, cam, 9, self.gy + 0.9)
end

function Common:Skip(flag: boolean?)
	if self.skipped then return end
	self.skipped = true
	local ctx = self.ctx
	if ctx.actor then ctx.actor:Hide() end
	if ctx.spear then ctx.spear:SetVisible(false) end
	if ctx.egg then
		ctx.egg:Destroy()
		ctx.egg = nil
	end
	if ctx.ground then
		ctx.ground:Destroy()
		ctx.ground = nil
	end
	if self.flare and self.flare.part then self.flare.part:Destroy() end
	ctx.sfx:StopAll(0.15)
	if self.reveal then
		self.reveal:Destroy()
		self.reveal = nil
	end
	self:_startReveal(flag ~= true)
	local v, v2 = self.reveal:Step(0, ctx.cam.cam)
	if v then ctx.cam:Snap(v, v2) end
end

function Common:Busy()
	if self.reveal and self.reveal.Busy then return self.reveal:Busy() end
	return self.reveal == nil
end

function Common:EndFx()
	if self.reveal then self.reveal:EndFx() end
end

function Common:Destroy()
	if self.reveal then self.reveal:Destroy() end
	self.reveal = nil
end

return Common