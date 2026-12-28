local Common = require(script.Parent:WaitForChild("Common"))
local AvatarActor = require(script.Parent:WaitForChild("AvatarActor"))
local CineReveal = require(script.Parent:WaitForChild("CineReveal"))
local StrikeFx = require(script.Parent:WaitForChild("StrikeFx"))
local Bank = require(script.Parent:WaitForChild("CineSfx")).Bank
local ThrowConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ThrowConfig"))

local EggStrike = setmetatable({}, { __index = Common })
EggStrike.__index = EggStrike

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

	return 1 - (1 - p) ^ 3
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
		Root = Euler(-3),
		Waist = Euler(-9),
		Neck = Euler(-2),
		RightShoulder = Euler(55, 0, 8),
		LeftShoulder = Euler(50, 0, -8),
		RightElbow = Euler(15),
		LeftElbow = Euler(15),
	},

	pullLean = { Root = Euler(9), Waist = Euler(10), Neck = Euler(-10) },
	pullYank = { Root = Euler(15), Waist = Euler(18), Neck = Euler(4) },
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
	crouch = {
		Root = Euler(-10),
		Waist = Euler(-26),
		Neck = Euler(14),
		RightShoulder = Euler(-24, 0, 24),
		RightElbow = Euler(40),
		LeftShoulder = Euler(-28, 0, -22),
		LeftElbow = Euler(26),
	},
	hop = {
		Root = Euler(6), Waist = Euler(-10), Neck = Euler(10), RightShoulder = Euler(40, 0, 30), RightElbow = Euler(70), LeftShoulder = Euler(-10, 0, -40),
		LeftElbow = Euler(30),
		RightHip = Euler(58), LeftHip = Euler(44), RightKnee = Euler(-80), LeftKnee = Euler(-70), RightAnkle = Euler(-12), LeftAnkle = Euler(-12),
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

local function mirror(cframe: CFrame?): CFrame
	if not cframe then return identity end
	local rx, ry, rz = cframe:ToEulerAnglesXYZ()
	return CFrame.Angles(rx, -ry, -rz)
end
local function mirrorArms(data)
	local clone = table.clone(data)
	clone.RightShoulder, clone.LeftShoulder = mirror(data.LeftShoulder), mirror(data.RightShoulder)
	clone.RightElbow, clone.LeftElbow = mirror(data.LeftElbow), mirror(data.RightElbow)
	return clone
end

local function stepFoot(vector3: Vector3, vector3_2: Vector3, value: number, dt: number)
	return vector3:Lerp(vector3_2, smooth(value)) + Vector3.yAxis * math.sin(math.pi * clamp01(value)) * dt
end

function EggStrike.new(ctx)
	local self = setmetatable({}, EggStrike)
	self.ctx = ctx
	self.fired = {}
	self.gcache = {}
	local strike = ctx.strike
	self.E = strike
	self.gy = ctx.G.Y
	self.gy = self:_groundY(strike.pivot.Position + strike.side * (strike.Rs + 1.2), true)
	local dh, side = strike.dh, strike.side
	self.dh = dh
	self.side = side
	self.C = Vector3.new(strike.pivot.X, self.gy, strike.pivot.Z)
	self.eggMid = self.C + Vector3.yAxis * strike.Hs * 0.5
	self.k = math.clamp(strike.Hs / 3.8, 0.8, 2)
	self.fx = StrikeFx.new(ctx.folder)
	self.groundCol = strike:GroundColor()

	self.spearLocal = ctx.spearLocal
		or strike.pivot:Inverse() * (if ctx.spear then ctx.spear:HandleCF() else CFrame.new(strike.P - strike.d))
	local h0 = strike.pivot * self.spearLocal
	self.H0 = h0
	local d = strike.d

	local dot = (h0.Position - strike.P):Dot(-d)
	self.leftOff = if dot > 1 then d * 0.55 else -d * 0.55
	self.leftLocal = h0.Rotation:Inverse() * self.leftOff
	local position = h0.Position + self.leftOff * 0.5

	self.oneArm = strike.Hs < 2.7
	self.handName = self.oneArm and "LeftHand" or "RightHand"
	if ctx.spear and ctx.spear.model then
		local spear = ctx.spear
		local minValue = math.huge
		for _, part in ipairs(spear.model:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 1 then
				local difference = h0:PointToObjectSpace(part.Position):Dot(spear.tipAxis) - part.Size.Magnitude * 0.25
				minValue = math.min(minValue, difference)
			end
		end
		if minValue < math.huge then
			self.staffLocal = spear.tipAxis * (minValue + 2.3)

			self.battleLocal = spear.tipAxis * (minValue + spear.length * 0.42)
			local buttLocal = spear.tipAxis * math.min(minValue + 0.3, 0)
			if self.oneArm then
				self.buttLocal = buttLocal
				position = (h0 * CFrame.new(buttLocal)).Position
			else
				local y = ctx.G.Y
				local v = math.min(minValue + 0.3, 0)
				local sum = v + spear.length * 0.4
				while v < sum and (h0 * CFrame.new(spear.tipAxis * v)).Y > y + 2.45 do
					v += 0.1
				end
				self.rearLocal = spear.tipAxis * v
				self.frontLocal = spear.tipAxis * (v + 0.8)
				position = (h0 * CFrame.new(spear.tipAxis * (v + 0.4))).Position
			end
		end
	end
	self.M = position
	local vector = -side * 0.82 + dh * 0.45
	vector = Vector3.new(vector.X, 0, vector.Z).Unit
	self.face = vector
	self.faceIn = vector
	self.sideR = vector:Cross(Vector3.yAxis).Unit
	local vector3 = Vector3.new(position.X, self.gy, position.Z)
	if self.buttLocal then
		self.Pg = vector3 + side * 1.15 + dh * 0.45
	elseif self.rearLocal then
		self.Pg = vector3 + side * 1.45 + dh * 0.15
	else
		self.Pg = vector3 + side * 1.3 - dh * 0.3
	end
	self.Pl = self.Pg - dh * 0.8 + side * 0.7
	self.Ps = self.Pl + side * 8 - dh * 2.5
	self.Pf = self.Pg - dh * 0.75 + side * 0.45
	local petSize = ctx.petSize or Vector3.new(4, 4, 4)
	self.away = (side * 0.97 + dh * 0.15).Unit
	self.Pr = self.C + self.away * (strike.Rs + 2.4 + math.max(petSize.X, petSize.Z) * 0.35)

	self.stand = Vector3.new(0, self.C.Y, self.C.Z)

	local vector3_2 = Vector3.new(ctx.fwd.X, 0, ctx.fwd.Z)
	local unit = vector3_2.Unit
	local cross = unit:Cross(Vector3.yAxis)
	local crossUnit = cross.Unit
	local sign = if (self.Pr - self.stand):Dot(crossUnit) >= 0 then 1 else -1
	local max = math.max(petSize.X, petSize.Z)

	local intended = 1
	pcall(function()
		local CreatureScale = require(game:GetService("ReplicatedStorage").Shared:WaitForChild("CreatureScale"))
		intended = CreatureScale.Intended(CreatureScale.SizeOf(ctx.hatch)) or 1
	end)
	intended = math.max(intended, 1)
	self.wideBase = max / intended
	local function spot(x: number): Vector3
		local vector = self.stand + unit * (x * 0.3 + 1.8) + crossUnit * sign * (x * 0.6 + 3)
		return Vector3.new(vector.X, self.gy, vector.Z)
	end
	self.idleSpot = spot
	local pidle = spot(self.wideBase * math.min(intended, 3.5))
	self.Pidle = pidle
	local vector3_3 = Vector3.new(self.stand.X - pidle.X, 0, self.stand.Z - pidle.Z)
	local vector_2 = vector3_3.Unit * 0.7 - unit * 0.3
	self.idleFace = Vector3.new(vector_2.X, 0, vector_2.Z).Unit
	self.idleRight = self.idleFace:Cross(Vector3.yAxis).Unit
	self.walkDur = math.clamp((self.Pidle - Vector3.new(self.Pr.X, self.gy, self.Pr.Z)).Magnitude / 3.2, 0.7, 1.4)
	self.petH = petSize.Y

	local hh = position.Y - self.gy
	self.hh = hh

	self.cg = if self.oneArm then math.clamp(2.9 - hh * 0.6, 0.25, 0.35) else math.clamp(2.3 - hh * 0.75, 0.2, 1.1)
	self.grip = ThrowConfig.HandOffset or CFrame.new(0, -0.16, 0)
	self.pull = 0
	self.leakNext = 0
	return self
end

local function easeIn(p)
	p = clamp01(p)

	return p * p * (0.6 + 0.4 * p)
end
function EggStrike:_effort(p: number)
	local cfg = self.ctx.cfg
	local reset = cfg.Reset or cfg.Brace
	local heave = cfg.Heave or cfg.Brace
	local v
	if p < cfg.Brace then
		v = 0
	elseif reset > p then
		v = 0.7 * smooth(seg(p, cfg.Brace, reset - 0.06))
	elseif heave > p then
		v = 0.7 - 0.35 * smooth(seg(p, reset, heave))
	else
		v = 0.35 + 0.65 * smooth(seg(p, heave, cfg.Yank - 0.05))
	end
	local v2 = if cfg.Yank <= p then smooth(seg(p, cfg.Yank, cfg.Free)) else 0
	if self.oneArm then v *= 0.25 end
	return v, v2
end

function EggStrike:_pullAmount(p: number)
	local cfg = self.ctx.cfg
	local reset = cfg.Reset or cfg.Brace
	local heave = cfg.Heave or cfg.Brace
	local v = self.E.pen + 0.35
	local v2 = 0.12
	local clamped = math.min(0.32, v * 0.4)
	if p < cfg.Brace then return 0 end
	if heave > p then
		local result = seg(p, cfg.Brace + 0.18, reset)
		return v2 * smooth(result)
	end
	if p < cfg.Yank then
		return v2 + (clamped - 0.12) * smooth(seg(p, heave + 0.06, cfg.Yank))
	end
	if p < cfg.Free then
		return clamped + (v - clamped) * easeIn(seg(p, cfg.Yank, cfg.Free))
	end
	return v
end

function EggStrike:_egg(p: number, cam: number)
	local e = self.E
	local cfg = self.ctx.cfg
	local sfx = self.ctx.sfx
	local fx = self.fx
	if e.burst then
		e:Update(cam)
		return
	end
	local cross = Vector3.yAxis:Cross(-self.dh)
	local currentIdentity = identity
	if p >= cfg.Brace and p < cfg.Free then
		local effort = self:_effort(p)
		local sum = 0.05585053606381855 * effort + math.rad(0.5) * effort * math.sin(p * 41)
		currentIdentity = CFrame.fromAxisAngle(cross, sum)
	elseif cfg.Free <= p then
		local difference = p - cfg.Free
		local product = math.exp(-5 * difference) * 0.05585053606381855 * math.cos(12 * difference)
		currentIdentity = CFrame.fromAxisAngle(cross, product)
	end

	local v = 0
	if p >= cfg.ShakeStart and p < cfg.Hatch then
		local result = seg(p, cfg.ShakeStart, cfg.Hatch - 0.12)
		local v2 = math.rad(1 + 6 * result * result)
		local v3 = 15 + 14 * result
		local flag = p >= cfg.Hatch - 0.12
		if not flag then
			currentIdentity *= CFrame.Angles(v2 * math.sin(p * v3), 0, v2 * 0.8 * math.sin(p * v3 * 1.13 + 1.1))
			v = 0.16 * e.s * result * result * math.abs(math.sin(p * v3 * 0.5))
		end

		e.swell = if flag then 0.09 * e.s * smooth((p - (cfg.Hatch - 0.12)) / 0.1) else 0
	end

	e.tilt, e.lift = currentIdentity * (self.extraTilt or identity), v + (self.extraLift or 0)

	if cfg.CrackStart <= p then
		local result = seg(p, cfg.CrackStart, cfg.CrackEnd)
		local result2 = seg(p, cfg.ShakeStart, cfg.Hatch)
		local smoothed = smooth(result2)
		e:SetCrack(easeOut(result), e.s * (0.028 + 0.04 * smoothed))

		local product = easeOut(result) * (e.maxDist + 0.5)
		for i, seam in ipairs(e.seams) do
			if seam.dist < product - 0.25 * e.s then
				self:_once("leak" .. i, true, function()
					local seamWorld, v = e:SeamWorld(seam)
					fx:Leak(seamWorld, v, e.shellCol, self.k, 0.8)
				end)
			end
		end
		if p >= cfg.ShakeStart and p < cfg.Hatch - 0.12 and p >= self.leakNext and #e.seams > 0 then
			local t = seg(p, cfg.ShakeStart, cfg.Hatch)
			self.leakNext = p + lerp(0.2, 0.07, t)
			local seam = e.seams[math.random(1, #e.seams)]
			local seamWorld, v2 = e:SeamWorld(seam)
			fx:Leak(seamWorld, v2, e.shellCol, self.k, 0.7 + 0.7 * t)
		end
	end
	local cue = self:_hasCue("esCrack")
	self:_once("crackSnd", cfg.CrackStart - self:_lead("esCrack") <= p, function()
		if not self:_cue("esCrack") then sfx:Play("eggCrack1") end
	end)
	if not cue then
		self:_once("crackSnd2", p >= cfg.ShakeStart + 0.25, function() sfx:Play("eggCrack2") end)
		self:_once("crackSnd3", p >= cfg.ShakeStart + 0.62, function() sfx:Play("eggCrack3") end)
	end
	self:_once("shakeSnd", cfg.ShakeStart - self:_lead("esShake") <= p, function()
		self:_cue("esShake")
	end)
	self:_once("hatchSnd", cfg.Hatch - self:_lead("esHatch") <= p, function() self:_cue("esHatch") end)
	if cfg.Hatch <= p then
		self:_once("burst", true, function()
			e.tilt, e.lift, e.swell = identity, self.extraLift or 0, 0
			e:Update(0)
			e:Burst()
			fx:Burst(self.eggMid, self.C, e.Hs, e.shellCol, self.groundCol, self.k)
			self.ctx.cam:Shake(0.14, 0.32)
			self:_startReveal(false)
		end)
	end
	e:Update(cam)
end

function EggStrike:_spearCF()
	local product = self.E:EggCF() * self.spearLocal
	return product + -self.E.d * self.pull
end

function EggStrike:_actor(p: number, cam: number)
	local ctx = self.ctx
	local actor, _spear, cfg, sfx = ctx.actor, ctx.spear, ctx.cfg, ctx.sfx
	local face, sideR = self.face, self.sideR
	local difference = -face * 0.5 + sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local difference2 = -face * 0.5 - sideR * 0.85 - Vector3.new(0, 0.25, 0)
	local dh = self.dh
	local flag = false

	if cfg.Brace <= p then self.pull = self:_pullAmount(p) end
	local spearCF = self:_spearCF()
	local position = spearCF.Position
	local position2 = position + spearCF.Rotation * self.leftLocal
	if self.buttLocal then position2 = (spearCF * CFrame.new(self.buttLocal)).Position end
	if self.rearLocal then
		position = (spearCF * CFrame.new(self.frontLocal)).Position
		position2 = (spearCF * CFrame.new(self.rearLocal)).Position
	end
	if p < cfg.JumpStart then
		return spearCF
	elseif p < cfg.Land then
		if actor.hidden then actor:Show() end
		self:_once("jump", true, function() sfx:Play("jump") end)
		self:_once("cloth1", p >= cfg.JumpStart + 0.2, function() sfx:Play("cloth") end)
		local alpha = seg(p, cfg.JumpStart, cfg.Land)
		local position3 = self:_rootAt(self.Pl, face, 0).Position
		local vector3 = Vector3.new(self.Ps.X, position3.Y + 4, self.Ps.Z)
		local position4 = vector3:Lerp(position3, alpha) + Vector3.yAxis * (16.8 * alpha * (1 - alpha))
		actor:SetPose(
			CFrame.lookAt(position4, position4 + face) * CFrame.Angles(math.rad(-10 * (1 - alpha)), 0, 0),
			blend(v.tuck, v.reachAir, smooth((alpha - 0.4) / 0.55))
		)
		self:_look(position, 0.4 + 0.6 * smooth(alpha), cam)
	elseif p < cfg.RecoverEnd then
		local result = seg(p, cfg.Land, cfg.RecoverEnd)
		local v2
		if result < 0.3 then
			v2 = 0.9 * smooth(result / 0.3)
		else
			v2 = 0.9 - 0.7 * smooth((result - 0.3) / 0.7)
		end
		actor:SetPose(self:_rootAt(self.Pl, face, v2), blend(v.landCrouch, v.ready, smooth((result - 0.35) / 0.65)))
		self:_look(position, 1, cam)
		local stance, v3 = self:_stance(self.Pl, face, 1.35, 0.25)
		local v4 = (p - cfg.Land) / 0.05
		self:_feet(stance, v3, face, smooth(v4))
		self:_once("land", true, function()
			sfx:Play("land")
			sfx:Play("landThud")
			self.fx:Landing(self.Pl, self.groundCol, 1)
			ctx.cam:Shake(0.1, 0.28)
		end)
	elseif p < cfg.Brace then
		local result = seg(p, cfg.RecoverEnd, cfg.Grab)
		local lerped = self.Pl:Lerp(self.Pg, smooth(result))
		local lerped2 = lerp(0.2, self.cg, smooth(result))
		local stance, v2 = self:_stance(self.Pl, face, 1.35, 0.25)
		local stance2, v3 = self:_stance(self.Pg, face, 1.55, 0.5)
		local value = result * 2
		local result2 = stepFoot(stance, stance2, value, 0.32)
		local value2 = result * 2 - 1
		local result3 = stepFoot(v2, v3, value2, 0.32)
		local oneArmPose = self:_oneArmPose(blend(v.ready, v.reach, smooth(result)), smooth(result), 0)
		self:_solveGrab(
			self:_rootAt(lerped, face, lerped2),
			oneArmPose,
			result2,
			result3,
			position,
			position2,
			difference,
			difference2,
			if self.oneArm then 0 else smooth((result - 0.2) / 0.8),
			if self.oneArm then smooth((result - 0.25) / 0.75) else smooth((result - 0.35) / 0.65),
			self:_lookStep(
				if self.oneArm then self.eggMid + Vector3.new(0, 0.8, 0) else position:Lerp(self.eggMid + Vector3.new(0, 0.6, 0), 0.65),
				1,
				cam
			)
		)
		self:_once("step1", result > 0.2, function() sfx:Play("step") end)
		self:_once("step2", result > 0.6, function() sfx:Play("step") end)
	elseif p < cfg.Free then
		self:_once("resist", p >= cfg.Brace + 0.04, function()
			local esResist = Bank.esResist
			local v = cfg.Free - cfg.Brace - 0.04
			local object = self
			local v2

			if self.oneArm then
				v2 = { vol = 0.2, speed = 0.95, start = esResist and esResist.start, maxLen = v - 0.1 }
			else
				v2 = { speed = 0.95, start = esResist and esResist.start, maxLen = v - 0.1 }
			end

			object:_cue("esResist", v2)
		end)
		local alpha, alpha2 = self:_effort(p)
		local heave = cfg.Heave or cfg.Brace

		local pullK = cfg.PullK or 1
		local v2 = if self.oneArm then 0.06 * alpha + 0.16 * alpha2 else (0.26 * alpha + 0.42 * alpha2) * pullK
		local v3 = if self.oneArm then self.cg - 0.12 * alpha2 else self.cg + 0.14 * alpha * pullK - 0.28 * alpha2
		local result = blend(v.reach, v.pullLean, alpha)
		if alpha2 > 0 then result = blend(result, v.pullYank, alpha2) end

		local stance, v4 = self:_stance(self.Pg, face, 1.6, 0.55)
		local stance2 = self:_stance(self.Pg, face, 1.75, 0.85)
		local v5 = if self.oneArm then stance else stepFoot(stance, stance2, seg(p, heave - 0.06, heave + 0.18), 0.22)

		local v6 = if self.oneArm then 0 else alpha * (1 - alpha2) * ((cfg.Reset or 0) <= p and heave > p and 0.3 or 1)
		local product = Vector3.new(math.sin(p * 47), math.sin(p * 39) * 0.5, math.cos(p * 43)) * 0.018 * v6

		local v7
		if not self.oneArm and (cfg.Reset or 0) <= p and heave > p then
			v7 = math.sin(math.pi * seg(p, cfg.Reset, heave)) * 0.06
		else
			v7 = 0
		end
		result = self:_oneArmPose(result, 1, alpha)
		local v8
		if self.oneArm then
			v8 = self.eggMid + Vector3.new(0, 0.8, 0)
		else
			v8 = self.E.P:Lerp(self.eggMid, 0.6) + Vector3.new(0, 0.45, 0)
		end
		self:_solveGrab(
			self:_rootAt(self.Pg - dh * v2, face, v3 - v7) + product,
			result,
			v5,
			v4,
			position,
			position2,
			difference,
			difference2,
			if self.oneArm then 0 else 1,
			1,
			self:_lookStep(v8, 1, cam)
		)
		if not self.oneArm then
			self:_once("strain", p >= cfg.Brace + 0.06, function() ctx.cam:Shake(0.02, 0.45) end)
			self:_once("heaveStep", p >= heave + 0.12, function() sfx:Play("step") end)

			self:_once("strain2", p >= heave + 0.1, function() ctx.cam:Shake(0.035, 0.4) end)
		end
		self.contact = actor:PartCF(self.handName):Inverse() * spearCF
	elseif p < cfg.ShakeStart then
		flag = true
		local result = seg(p, cfg.Free, cfg.ShakeStart)
		local lerped = (self.Pg - dh * 0.68):Lerp(self.Pf, smooth(result))
		local difference3 = math.sin(math.pi * clamp01(result * 1.4)) * 0.18 + 0.35 - 0.15 * smooth(result)
		local result2 = blend(v.pullYank, v.hold, smooth(result / 0.7))
		actor:SetPose(self:_rootAt(lerped, face, difference3), if self.oneArm then mirrorArms(result2) else result2)
		self:_look(self.E.P, 1, cam)
		local stance, v2 = self:_stance(self.Pg, face, 1.75, 0.85)
		local stance2, v3 = self:_stance(self.Pf, face, 1.4, 0.3)
		local value = result * 2.2 - 0.2
		self:_feet(stepFoot(stance, stance2, value, 0.25), stepFoot(v2, v3, result * 2.2, 0.25), face, 1)
	elseif p < cfg.RetreatJump then
		flag = true
		local result = seg(p, cfg.ShakeStart, cfg.ShakeStart + 0.18)
		local result2 = seg(p, cfg.RetreatCrouch, cfg.RetreatJump)
		local y = math.sin(math.pi * result) * 0.12
		local result3 = blend(v.hold, v.guard, smooth(result))
		if result2 > 0 then
			result3 = blend(result3, v.crouch, smooth(result2))
		end

		actor:SetPose(
			self:_rootAt(self.Pf, face, 0.2 + 0.7 * smooth(result2)) * CFrame.new(0, y, 0.12 * smooth(result)),
			if self.oneArm then mirrorArms(result3) else result3
		)
		self:_look(self.eggMid, 1, cam)
		local stance, v2 = self:_stance(self.Pf, face, 1.4, 0.3)
		self:_feet(stance, v2, face, 1)
		self:_once("notice", true, function() sfx:Play("cloth") end)
	elseif p < cfg.RetreatLand then
		flag = true
		local result = seg(p, cfg.RetreatJump, cfg.RetreatLand)
		local position3 = self:_rootAt(self.Pf, face, 0.9).Position
		local position4 = self:_rootAt(self.Pr, face, 0.6).Position

		local sum = result * 0.85 + 0.15 * result
		local position5 = position3:Lerp(position4, smooth(sum))
			+ Vector3.yAxis * ((cfg.LeapHeight or 1.3) * 4 * result * (1 - result))
		local vector3 = Vector3.new(self.C.X - position5.X, 0, self.C.Z - position5.Z)
		local lerpedFace = face:Lerp(vector3.Unit, smooth(result))
		local unit = lerpedFace.Unit
		local result2 = blend(v.crouch, v.hop, smooth(result / 0.35))
		local product = (cfg.LeapFlip or 0) * smooth(seg(result, 0.12, 0.88))
		actor:SetPose(
			CFrame.lookAt(position5, position5 + unit)
				* CFrame.new(0, 0.9, 0)
				* CFrame.Angles(math.rad(math.sin(math.pi * result) * 8) + product, 0, 0)
				* CFrame.new(0, -0.9, 0),
			if self.oneArm then mirrorArms(result2) else result2
		)
		self:_look(self.eggMid, 1, cam)
		local v2 = result / 0.18
		local remaining = 1 - smooth(v2)
		if remaining > 0 then
			local stance, v3 = self:_stance(self.Pf, face, 1.4, 0.3)
			self:_feet(stance, v3, face, remaining)
		end
		self:_once("hop", true, function() sfx:Play("jump") end)
		self.retreatFace = unit
	else
		flag = true
		local retreatFace = self.retreatFace or face
		self.faceIn = retreatFace
		local result = seg(p, cfg.RetreatLand, cfg.RetreatLand + 0.35)
		local v2
		if result < 0.3 then
			v2 = 0.6 + 0.3 * smooth(result / 0.3)
		else
			v2 = 0.9 - 0.45 * smooth((result - 0.3) / 0.7)
		end
		local result2 = blend(v.crouch, v.guard, smooth(result))
		local creatureAt = self:_creatureAt(0.55)
		local v3 = cfg.Hatch + 0.45
		if v3 > p then
			if cfg.Hatch < p then
				local result3 = seg(p, cfg.Hatch, v3)
				result2 = blend(result2, v.landCrouch, math.sin(math.pi * result3) * 0.55)
				v2 = lerp(v2, 0.3, smooth(result3))
			end

			actor:SetPose(self:_rootAt(self.Pr, retreatFace, v2), if self.oneArm then mirrorArms(result2) else result2)
			self:_look(if self.reveal then creatureAt else self.eggMid, 1, cam)
			local stance, v4 = self:_stance(self.Pr, retreatFace, 1.45, 0.3)
			self:_feet(stance, v4, retreatFace, 1)
		else
			local result3 = seg(p, v3, v3 + self.walkDur)

			local battleSgn = if self.oneArm then -1 else 1
			local cframe = CFrame.fromAxisAngle(Vector3.yAxis, battleSgn * -0.62) * self.idleFace
			if self.oneArm then
				local vector3 = Vector3.new(self.stand.X - self.Pidle.X, 0, self.stand.Z - self.Pidle.Z)
				local v4 = if vector3.Magnitude > 0.1 then vector3.Unit else self.idleFace
				cframe = CFrame.fromAxisAngle(Vector3.yAxis, 0.7) * v4
			end
			self.battleSgn = battleSgn
			local clamped = math.min(1, result3 * 1.6)
			local unit = retreatFace:Lerp(cframe, smooth(clamped)).Unit
			self.faceIn = unit
			local pr, pidle = self.Pr, self.Pidle
			local alpha = 0.5 * smooth(seg(result3, 0, 0.25)) + 0.5 * smooth(seg(result3, 0.5, 0.75))
			local alpha2 = 0.5 * smooth(seg(result3, 0.25, 0.5)) + 0.5 * smooth(seg(result3, 0.75, 1))
			local sum = math.sin(math.pi * seg(result3, 0, 0.25)) + math.sin(math.pi * seg(result3, 0.5, 0.75))
			local sum2 = math.sin(math.pi * seg(result3, 0.25, 0.5)) + math.sin(math.pi * seg(result3, 0.75, 1))
			local lerped = pr:Lerp(pidle, (alpha + alpha2) / 2)

			local v4
			local seq = self:_backSeq(p, v3 + self.walkDur)
			if seq and seq.t0 <= p then
				local clamp01_2 = clamp01((p - seq.t0) / seq.dur)
				v4 = {
					seq = seq,
					uL = smooth(seg(clamp01_2, 0, 0.5)),
					uR = smooth(seg(clamp01_2, 0.5, 1)),
					lL = math.sin(math.pi * seg(clamp01_2, 0, 0.5)),
					lR = math.sin(math.pi * seg(clamp01_2, 0.5, 1)),
				}
				lerped = seq.from:Lerp(seq.to, (v4.uL + v4.uR) / 2)
				self:_once("backA" .. seq.id, clamp01_2 > 0.3, function() sfx:Play("step") end)
				self:_once("backB" .. seq.id, clamp01_2 > 0.8, function() sfx:Play("step") end)
			end
			local product = math.abs(math.sin(4 * math.pi * result3)) * 0.05 * (1 - result3)
			local clamp01_2 = clamp01((p - (v3 + self.walkDur)) / 0.6)
			self.idleK = smooth(result3)
			local battleT = p - v3
			self.battleT = battleT
			local sin = math.sin(battleT * 2.6)
			local sin2 = math.sin(battleT * 3.4)
			local sin3 = math.sin(battleT * 1.3)

			local eulers = {
				Root = Euler(-4, 0, sin3 * 1.5 * clamp01_2),
				Waist = Euler(-7 + sin * 1.5 * clamp01_2, 22 + sin3 * 3 * clamp01_2, 0),
				Neck = Euler(-3, 10, math.sin(battleT * 0.9) * 2 * clamp01_2),
				LeftShoulder = Euler(78, 0, -14), LeftElbow = Euler(14),
				RightShoulder = Euler(120, 0, 40), RightElbow = Euler(70),
			}
			local result4 = blend(blend(v.crouch, v.guard, 1), eulers, smooth(math.min(1, result3 * 1.8)))
			if battleSgn < 0 then
				result4 = table.clone(result4)
				result4.Waist = mirror(result4.Waist)
				result4.Neck = mirror(result4.Neck)
				result4.Root = mirror(result4.Root)
			end

			local v5 = lerp(0.3, 0.42, smooth(result3)) - product + (sin2 * 0.06 + sin * 0.02) * clamp01_2
			if v4 then v5 -= 0.05 * (v4.lL + v4.lR) end
			local rootAt = self:_rootAt(lerped + self.idleRight * 0.08 * sin3 * clamp01_2, unit, v5)
			actor:SetPose(rootAt, if self.oneArm then mirrorArms(result4) else result4)
			self:_look(creatureAt, 1, cam)
			local stance, v6 = self:_stance(pr, unit, 1.45, 0.3)
			local stance2, v7 = self:_stance(pidle, unit, 1.75, battleSgn * 0.5)
			local sum3 = stance:Lerp(stance2, alpha) + Vector3.new(0, 0.22, 0) * sum
			local sum4 = v6:Lerp(v7, alpha2) + Vector3.new(0, 0.22, 0) * sum2
			if v4 then
				local stance3, v8 = self:_stance(v4.seq.from, unit, 1.75, battleSgn * 0.5)
				local stance4, v9 = self:_stance(v4.seq.to, unit, 1.75, battleSgn * 0.5)
				sum3 = stance3:Lerp(stance4, v4.uL) + Vector3.new(0, 0.25, 0) * v4.lL
				sum4 = v8:Lerp(v9, v4.uR) + Vector3.new(0, 0.25, 0) * v4.lR
			end
			self:_feet(sum3, sum4, unit, 1)
			self:_once("backStep1", result3 > 0.2, function() sfx:Play("step") end)
			self:_once("backStep2", result3 > 0.7, function() sfx:Play("step") end)
		end
		self:_once("retreatLand", true, function()
			sfx:Play("landThud")
			self.fx:Landing(self.Pr, self.groundCol, 0.85)
		end)
	end

	local minValue = math.huge
	for _, v2 in ipairs({ "Left", "Right" }) do
		local entry = actor.cf[v2 .. "Foot"]
		local part = actor.parts[v2 .. "Foot"]
		if not entry or not part then
			continue
		end
		local halfSize = part.Size / 2
		local minY = math.huge
		for _, v3 in ipairs({ -1, 1 }) do
			for _, v4 in ipairs({ -1, 1 }) do
				minY = math.min(minY, (entry * Vector3.new(halfSize.X * v3, -halfSize.Y, halfSize.Z * v4)).Y)
			end
		end
		minValue = math.min(minValue, minY - self:_groundY(entry.Position))
	end

	if minValue < 0 and minValue > -4 then actor:Lift(-minValue) end

	local product
	if flag and (self.buttLocal or self.rearLocal) then
		local cframe = actor:PartCF("LowerTorso")
		if not self.rel0 then
			self.rel0 = cframe:Inverse() * spearCF
			self.rel1 = self:_carryRel(self.rel0, false)
			self.rel2 = self:_carryRel(self.rel0, true)
			self.relT = p
		end
		local lerped = self.rel0:Lerp(self.rel1, smooth((p - self.relT) / 0.55))
		if (self.idleK or 0) > 0 then
			local battleSgn = self.battleSgn or 1
			local _battleT = self.battleT

			local target = self:_creatureAt(0.5)
			local vector3 = Vector3.new(1 * battleSgn, 2.15, 0.05)
			local function solveHand()
				local currentVector3 = vector3
				local v = cframe * currentVector3
				local unit = ((target - v).Unit + Vector3.new(0, 0.16, 0)).Unit
				local success, result = pcall(function() return actor:PartCF("Head") end)
				local v2 = if success and result then result.Position else cframe * Vector3.new(0, 2.6, 0)
				local length = self.ctx.spear.length or 6
				for _ = 1, 8 do
					local vector = v2 - v
					local dot = math.clamp(vector:Dot(unit), -length * 0.5, length)
					local difference = vector - unit * dot
					local magnitude = difference.Magnitude
					if magnitude >= 1.45 then
						break
					end
					local v3 = if magnitude > 0.001 then -difference.Unit else cframe.RightVector * battleSgn
					v += v3 * (1.5 - magnitude)
					currentVector3 = cframe:PointToObjectSpace(v)
					unit = ((target - v).Unit + Vector3.new(0, 0.16, 0)).Unit
				end
				return currentVector3
			end
			local battleLock = self.battleLock
			if not battleLock or (battleLock.target - target).Magnitude > 1 then
				local want = solveHand()
				self.battleLock = { target = target, want = want, from = battleLock and battleLock.cur or want, t0 = p }
				battleLock = self.battleLock
			end
			battleLock.cur = battleLock.from:Lerp(battleLock.want, smooth((p - battleLock.t0) / 0.6))
			local cur = battleLock.cur
			local unit = ((target - cframe * cur).Unit + Vector3.new(0, 0.16, 0)).Unit
			local localVector = cframe:VectorToObjectSpace(unit)
			local tipAxis = self.ctx.spear.tipAxis
			local vector = self.rel0.Rotation * tipAxis
			local cross = vector:Cross(localVector)
			local product2 = (if cross.Magnitude > 0.0001 then CFrame.fromAxisAngle(
				cross.Unit,
				math.acos(math.clamp(vector:Dot(localVector), -1, 1))
			) else CFrame.identity)
				* self.rel0.Rotation
			local battleLocal = self.battleLocal or Vector3.zero
			local cframe2 = CFrame.new(cur - product2 * battleLocal) * product2
			lerped = lerped:Lerp(cframe2, self.idleK)
		end
		product = cframe * lerped
		local lookVector, rightVector = cframe.LookVector, cframe.RightVector
		local difference3 = -lookVector * 0.5 + rightVector * 0.85 - Vector3.new(0, 0.35, 0)
		local difference4 = -lookVector * 0.5 - rightVector * 0.85 - Vector3.new(0, 0.35, 0)

		local idleK = self.idleK or 0
		local difference5 = Vector3.new(0, 0.6, 0) - lookVector * 0.3
		if self.oneArm then
			local buttLocalPosition = self.buttLocal:Lerp(self.battleLocal or Vector3.zero, idleK)
			actor:ArmIK(
				"Left",
				(product * CFrame.new(buttLocalPosition)).Position,
				difference4:Lerp(-rightVector + difference5, idleK),
				1
			)
		else
			local frontLocalPosition = self.frontLocal:Lerp(self.battleLocal or Vector3.zero, idleK)
			actor:ArmIK(
				"Right",
				(product * CFrame.new(frontLocalPosition)).Position,
				difference3:Lerp(rightVector + difference5, idleK),
				1
			)
			if idleK < 0.98 then
				actor:ArmIK(
					"Left",
					(product * CFrame.new(self.rearLocal)).Position,
					difference4,
					1 - smooth(idleK * 1.4)
				)
			end
		end
	end
	actor:Commit()
	if product then return product end
	if flag then
		local cframe = actor:PartCF(self.handName)
		if not self.contact then self.contact = cframe:Inverse() * spearCF end
		return cframe * self.contact
	end
	return spearCF
end

function EggStrike:_carryRel(rel0: CFrame, flag: boolean): CFrame
	local tipAxis = self.ctx.spear.tipAxis
	local vector3, vector3_2, v

	if flag and self.staffLocal then
		vector3 = Vector3.new(if self.oneArm then -0.06 else 0.06, 1, -0.12)
		vector3_2 = Vector3.new(if self.oneArm then -1 else 1, 0.15, -0.3)
		v = self.staffLocal
	elseif self.oneArm then
		vector3 = Vector3.new(0.1, -0.7, -0.7)
		vector3_2 = Vector3.new(-0.85, -0.15, -0.7)
		v = self.buttLocal
	else
		vector3 = Vector3.new(0.12, 0.5, -0.86)
		vector3_2 = Vector3.new(0.7, 0.15, -0.6)
		v = (self.rearLocal + self.frontLocal) / 2
	end
	vector3 = vector3.Unit
	local vector = rel0.Rotation * tipAxis
	local cross = vector:Cross(vector3)
	local product = (if cross.Magnitude > 0.0001 then CFrame.fromAxisAngle(
		cross.Unit,
		math.acos(math.clamp(vector:Dot(vector3), -1, 1))
	) else CFrame.identity)
		* rel0.Rotation
	return CFrame.new(vector3_2 - product * v) * product
end

function EggStrike:_backSeq(p: number, p2: number)
	if not self.idleSpot or not self.wideBase then return nil end
	local beats = self.reveal and self.reveal.beats
	local grow = beats and beats.grow
	local to = grow and grow.to or 0
	if to > 3.6 and to > (self.backK or 3.5) + 0.01 then
		local from = if self.backCur then self.backCur.to else self.Pidle
		self.backK = to
		self.backId = (self.backId or 0) + 1
		self.backCur = {
			from = from,
			to = self.idleSpot(self.wideBase * to),
			t0 = math.max(p + 0.12, p2),
			dur = 1.2,
			id = self.backId,
		}
	end
	return self.backCur
end

function EggStrike:_creatureAt(p: number)
	local model = self.reveal and self.reveal.model
	if model and model.Parent then
		local success, boundingBox, v = pcall(model.GetBoundingBox, model)
		if success and boundingBox then
			local y = boundingBox.Position.Y - v.Y / 2
			return Vector3.new(boundingBox.Position.X, y + v.Y * p, boundingBox.Position.Z)
		end
	end
	return self.stand + Vector3.yAxis * (self.petH * p)
end

function EggStrike:_solveGrab(
	cframe: CFrame,
	p,
	vector3: Vector3,
	vector3_2: Vector3,
	position: Vector3,
	position2: Vector3,
	vector3_3: Vector3,
	vector3_4: Vector3,
	p2: number,
	p3: number,
	lookStep: Vector3?
)
	if not self.oneArm then
		return Common._solveGrab(
			self, cframe, p, vector3, vector3_2, position, position2, vector3_3, vector3_4, p2, p3, lookStep
		)
	end
	local actor = self.ctx.actor
	local faceIn = self.faceIn
	local function solve(cframe: CFrame)
		actor:SetPose(cframe, p)
		if lookStep then actor:Look(lookStep, 1, 0.15) end
		self:_feet(vector3, vector3_2, faceIn, 1)
		actor:ArmIK("Left", position2, vector3_4, p3)
	end
	solve(cframe)
	if p3 > 0.05 then
		local difference = position2 - actor:GripPoint("Left")
		if difference.Magnitude > 0.04 then
			local vector3_5 = Vector3.new(difference.X, difference.Y * 0.3, difference.Z)
			if vector3_5.Magnitude > 0.45 then vector3_5 = vector3_5.Unit * 0.45 end
			solve(cframe + vector3_5 * p3)
		end
	end
end

function EggStrike:_oneArmPose(p, alpha: number, p2: number)
	if not self.oneArm or alpha <= 0 then return p end
	local clone = table.clone(p)

	local clamped = math.clamp((2.2 - (self.hh or 1.5)) * 10, 0, 12)
	clone.Root = (clone.Root or identity):Lerp(Euler(-2), alpha)
	clone.Waist = (clone.Waist or identity):Lerp(Euler(-clamped), alpha)
	clone.Neck = (clone.Neck or identity):Lerp(Euler(2), alpha)

	clone.RightShoulder = (clone.RightShoulder or identity):Lerp(Euler(-6 - p2 * 6, 0, p2 * 10 + 18), alpha)
	clone.RightElbow = (clone.RightElbow or identity):Lerp(Euler(16), alpha)
	return clone
end

function EggStrike:_hasCue(key: string): boolean
	local entry = Bank[key]
	return entry ~= nil and entry.id ~= nil
end
function EggStrike:_lead(key: string)
	local entry = Bank[key]
	return entry and entry.id and entry.lead or 0
end
function EggStrike:_cue(key: string, options)
	if not self:_hasCue(key) then return nil end
	options = options or {}
	local eggScale = math.clamp(self.E.eggScale or self.E.Hs / 3.8, 0.5, 1.5)
	local entry = Bank[key]
	return self.ctx.sfx:Play(key, {
		vol = (options.vol or entry.vol or 0.5) * (eggScale * 0.28 + 0.72), speed = (options.speed or 1)
			* ((1 - eggScale) * 0.22 + 1),
		maxLen = options.maxLen, start = options.start,
	})
end

function EggStrike:_release(p: number)
	local e, cfg = self.E, self.ctx.cfg

	self:_once(
		"freeSnd",
		cfg.Free - self:_lead("esFree") <= p,
		function() self:_cue("esFree", { vol = if self.oneArm then 0.5 else nil }) end
	)
	self:_once("free", cfg.Free <= p, function()
		local v = -e.d
		e:ReleaseChip(v * 6.5 + Vector3.new(0, 3.5, 0) + self.side * 0.8)
		local position = self:_spearCF().Position
		self.fx:Extract(e.P, v, position, e.shellCol, self.k)

		self.ctx.cam:Shake(0.06, 0.25)
	end)
end

function EggStrike:_spearAlone(p: number)
	local spear = self.ctx.spear
	local cfg = self.ctx.cfg
	if not spear then return end
	if p < cfg.Yank then
		spear:SetHandle(self:_spearCF())
	elseif p < cfg.Free + 1.2 then
		self.pull = (self.E.pen + 0.35) * smooth(seg(p, cfg.Yank, cfg.Free))
		local clamp01_2 = clamp01((p - cfg.Free) / 1.2)
		spear:SetHandle(self:_spearCF() + (-self.E.d * 10 + Vector3.new(0, 12, 0)) * clamp01_2 * clamp01_2)
	else
		spear:SetVisible(false)
	end
end

function EggStrike:_startReveal(instant: boolean)
	if self.reveal then return end
	local ctx = self.ctx
	self.reveal = CineReveal.new({
		hatch = ctx.hatch, from = self.eggMid, stand = self.stand, fwd = ctx.fwd,
		folder = ctx.folder, gui = ctx.gui, sfx = ctx.sfx, style = ctx.style, instant = instant, uiScale = ctx.uiScale, noFlash = true, stationary = true,
		noBurst = self:_hasCue("esHatch"),
		preUnveil = self.preUnveil, onPreUnveil = self.onPreUnveil, onUnveil = self.onUnveil,
	})
end

function EggStrike:_shots(p: number)
	local ctx, cfg = self.ctx, self.ctx.cfg
	local dh, side, k = self.dh, self.side, self.k
	local actor = ctx.actor
	local v = actor and actor.cf and actor.cf.UpperTorso and not actor.hidden
	local v2 = if v then actor.cf.UpperTorso.Position else self.Pl + Vector3.new(0, 3, 0)
	local v3 =
		if v and actor.cf.RightHand then actor.cf.RightHand.Position:Lerp(actor.cf.LeftHand.Position, 0.5) else self.M
	local p2 = self.E.P
	local eggMid = self.eggMid
	local function at(vector3: Vector3, p: number, p3: number, p4: number)
		return vector3 + dh * p + side * p3 + Vector3.yAxis * p4
	end
	local function u(a, b)
		local result = seg(p, a, b)
		return smooth(result)
	end
	local list = {
		{
			at = 0,
			blend = 0.45,
			fn = function()
				local result = u(cfg.JumpStart, cfg.Land)
				local sum = p2:Lerp(eggMid, 0.35) + side * (1.4 * result)
				return at(p2, -6.8 * k - 0.8 * result, -4.4 * k - 1.2 * result, 1.8 * k + 0.5 * result), sum, 62
			end,
		},
		{
			at = cfg.Land - 0.1,
			blend = 0.45,
			fn = function()
				local lerped = v2:Lerp(p2, 0.5)
				return at(self.Pl:Lerp(p2, 0.5), -5.8 * k, -5.2 * k, 1.9 * k), lerped, 58
			end,
		},
		{
			at = cfg.Grab - 0.12,
			blend = 0.22,
			fn = function()
				local result = u(cfg.Yank, cfg.Free + 0.15)
				if self.oneArm then
					local lerped = self.M:Lerp(p2, 0.4)
					return
						lerped - side * (7.4 + 0.6 * result) - dh * (0.6 + 0.4 * result) + Vector3.new(0, 2.1, 0),
						lerped + Vector3.new(0, 0.7, 0),
						56
				end

				local lerped = v3:Lerp(p2, 0.45)
				return
					lerped - side * (6.6 * k + 0.6 * result) - dh * (0.5 + 0.4 * result) + Vector3.yAxis * (2.2 * k),
					lerped + Vector3.new(0, 0.85, 0),
					58 + 2 * result
			end,
		},
		{
			at = cfg.Free + 0.22,
			blend = 0.55,
			fn = function()
				local lerpedEggMid = eggMid:Lerp(v2, 0.18)
				return at(eggMid, -5.6 * k, -5 * k, 1.2 * k), lerpedEggMid, 58
			end,
		},
		{
			at = cfg.RetreatJump - 0.05,
			blend = 0.5,
			fn = function()
				local result = u(cfg.RetreatJump, cfg.Hatch)
				local lerpedEggMid = eggMid:Lerp(v2, 0.15 * (1 - result))
				return at(eggMid, -9.4 * k + 1.2 * result, -3 * k, 2 * k), lerpedEggMid, 60 - 3 * result
			end,
		},
	}
	local foundIndex = 1
	for i, item in ipairs(list) do
		if item.at <= p then foundIndex = i end
	end
	local item = list[foundIndex]
	local v4, v5, v6 = item.fn()
	local ratio = (p - item.at) / item.blend
	local alpha = smooth(ratio)
	if alpha < 1 then
		local v7, v8, v9

		if foundIndex > 1 then
			v7, v8, v9 = list[foundIndex - 1].fn()
		else
			v7 = self.entryPos
			v8 = self.entryLook
			v9 = self.entryFov
		end
		if v7 then
			v4 = v7:Lerp(v4, alpha)
			v5 = v8:Lerp(v5, alpha)
			v6 = lerp(v9, v6, alpha)
		end
	end
	return v4, v5, v6
end

function EggStrike:Step(p: number, cam: number)
	local ctx = self.ctx
	if not self.entryPos then
		local cframe = ctx.cam.cam.CFrame
		self.entryPos, self.entryLook, self.entryFov = cframe.Position, cframe.Position + cframe.LookVector * 10, ctx.cam.cam.FieldOfView
	end
	if self.skipped then
		if not self.reveal then return end
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v and v2 then ctx.cam:Apply(v, v2, nil, cam, 12, self.gy + 0.8) end
		return
	end
	self:_egg(p, cam)
	if ctx.actor then
		local handle = self:_actor(p, cam)
		if ctx.spear and handle then ctx.spear:SetHandle(handle) end
	else
		self:_spearAlone(p)
	end
	self:_release(p)
	if self.reveal then
		local v, v2 = self.reveal:Step(cam, ctx.cam.cam)
		if v then ctx.cam:Apply(v, v2, nil, cam, 5, self.gy + 0.8) end
		return
	end
	local shots, v, v2 = self:_shots(p)
	ctx.cam:Apply(shots, v, v2, cam, 9, self.gy + 0.6)
end

function EggStrike:Skip(flag: boolean?)
	if self.skipped then return end
	self.skipped = true
	local ctx = self.ctx
	if ctx.actor then ctx.actor:Hide() end
	if ctx.spear then ctx.spear:SetVisible(false) end
	if self.E and self.E.model then self.E.model.Parent = nil end
	ctx.sfx:StopAll(0.15)
	if self.reveal then
		self.reveal:Destroy()
		self.reveal = nil
	end
	self:_startReveal(flag ~= true)
	local v, v2 = self.reveal:Step(0, ctx.cam.cam)
	if v then ctx.cam:Snap(v, v2) end
end

function EggStrike:Busy()
	if self.reveal and self.reveal.Busy then return self.reveal:Busy() end
	return self.reveal == nil
end

function EggStrike:EndFx()
	if self.reveal then self.reveal:EndFx() end
end

function EggStrike:Destroy()
	if self.reveal then self.reveal:Destroy() end
	self.reveal = nil
	if self.fx then self.fx:Destroy() end
end

return EggStrike