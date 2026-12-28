local newVector3, newCFrame = Vector3.new, CFrame.new

local sin, clamp = math.sin, math.clamp
local function seg(p, p2, p3): number
	return (clamp((p - p2) / (p3 - p2), 0, 1))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function smoother(value)
	value = clamp(value, 0, 1)
	return value * value * value * (value * (6 * value - 15) + 10)
end
local function outc(value: number): number
	return 1 - (1 - clamp(value, 0, 1)) ^ 3
end
local function inc(value: number)
	value = clamp(value, 0, 1)
	return value * value * value
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
local function P(s0: CFrame, x, y, z): Vector3
	return s0 * newVector3(x, y, z)
end

return function(state, data, data2)
	function state:_leap(y: number)
		local a = self.A
		local s0 = self.ctx.S0
		local leap = data2.Leap
		local pt = self.pt
		local sample = data.sample(leap, pt)
		local flag = pt < leap.release
		if flag and pt > 1.6 then
			local product = 0.9 * seg(pt, 1.6, 2.2) * (1 - seg(pt, 2.24, 2.34))
			sample.RS[1] += sin(self.T * 61) * product
			sample.W[3] += sin(self.T * 53 + 1) * 0.5 * product
			sample.root[2] += sin(self.T * 57) * 0.008 * product
		end
		local shaft = data.pose(a, s0, sample, { len = self.L, free = not flag })
		if flag then
			self.out.shaft = shaft
		else
			if not self.flyFrom then
				self.flyFrom = data.pose(a, s0, data.sample(leap, leap.release - 0.001), { len = self.L })
				data.pose(a, s0, sample, { free = true })
			end
			local difference = pt - leap.release
			self.out.shaft = newCFrame(
				s0:VectorToWorldSpace(data.dirOf(0, -9)) * (150 * difference + 220 * difference * difference)
			)
				* self.flyFrom
				* CFrame.Angles(0, 0, difference * 9)
		end
		self.out.free = not flag
		local hold = P(s0, 0, leap.up + 3.2, 0)
		local position = a.cf.UpperTorso.Position
		self:once("draw", pt > 0.3)
		self:once("tension", pt > 0.5)
		self:once("leap", pt >= leap.leap, function()
			self:cue("leap", { at = s0 * Vector3.zero })
			self:kick(1.4, 0.45, Vector3.yAxis)
			self:stop(0.05)
		end)
		self:once(
			"apex",
			pt > 1.1,
			function()
				self:cue("apex", { hold = hold, cam = P(s0, 7.6, leap.up - 0.6, -8.8) })
			end
		)
		self:once("bow", pt > 1.7)
		self:once("drive", pt > 2.26)
		self:once("release", not flag, function()
			self:cue("release", { shaft = self.flyFrom, dir = s0:VectorToWorldSpace(data.dirOf(0, -9)), air = true })
			self:kick(1.5, 0.55, s0.LookVector)
			self:stop(0.12)
		end)
		self:once("launch", pt >= leap.launch, function()
			self:cue("launch", { at = position - s0.LookVector * 2.4, dir = s0.LookVector, air = true })
			self:kick(1.3, 0.4, s0.LookVector)
		end)
		if pt < 1.1 then
			local t = smooth(seg(pt, 0, 0.8))
			local alpha = smooth(seg(pt, leap.leap - 0.04, 1.04))
			self:frame(
				P(s0, lerp(7.4, 5.8, t), lerp(2, 0.7, t), lerp(-5.4, -4.6, t)),
				P(s0, 0, lerp(2.9, 1.7, t), 0):Lerp(position + Vector3.new(0, 1.5, 0), alpha),
				lerp(52, 46, t) + 16 * alpha,
				lerp(3, -5, t),
				40,
				y
			)
		elseif pt < leap.release + 0.1 then
			if not self.shotB then
				self.shotB = true
				self.cut = true
			end

			local t = smooth(seg(pt, 1.1, 2.26))

			self:frame(
				P(s0, lerp(7.6, 6.6, t), leap.up - lerp(0.6, 0.1, t), lerp(-8.8, -7.7, t)),
				hold:Lerp(position, 0.6),
				lerp(52, 46, t) + 12 * seg(pt, 2.3, 2.44),
				lerp(7, -5, t),
				30,
				y
			)
		else
			if not self.shotC then
				self.shotC = true
				self.cut = true
				self:cue("laneShot")
			end

			local t = smooth(seg(pt, leap.release + 0.1, leap.launch))
			self:frame(
				P(s0, lerp(4.6, 3.4, t), leap.up + lerp(5.6, 4.4, t), lerp(9.5, 7.6, t)),
				P(s0, 0, leap.up - lerp(5, 3.6, t), -22),
				lerp(58, 62, t) + 16 * inc(seg(pt, leap.launch, leap.len)),
				lerp(-3, 0, t),
				18,
				y
			)
		end
		if pt >= leap.len then
			self.k = 1
			self:go("relay")
		end
	end

	function state:w(p: number): number
		return if (self.ctx.aspect or 1.78) > 2.05 then p * 0.88 else p
	end

	function state:_backCam(p: number)
		if not self.shotH then
			self.shotH = true
			self.cut = true
			self:cue("backShot")
		end
		self:_groundCam(p, 1.05)
	end
	function state:_break()
		local big = self.ctx.stomps > 1
		self:cue("burst", { big = big })
		self:go("burst")
		self.cut = false
		self:kick(if big then 3 else 2.2, if big then 1.1 else 0.8, self.SS.LookVector)
		self:stop(if big then 0.16 else 0.1)
	end

	function state:_burst(p: number)
		local a, ss = self.A, self.SS
		local pt = self.pt
		local hasS2 = self.s2 ~= nil
		local v = if hasS2 then 0.95 else 0.7

		if not self.turn then self.turn = data.compile(data2.Turn(self.endZ, hasS2)) end
		local difference = pt - (v - 0.1)
		if difference <= 0 then
			self:_stompPose(self.s2 or self.stomp, if hasS2 then 1.6 else 2.2)
		else
			data.pose(
				a,
				ss,
				data.breathe(
					data.sample(self.turn, difference),
					pt,
					smooth(seg(difference, self.turn.len - 0.25, self.turn.len + 0.7))
				),
				{ free = true }
			)
			local remaining = 1 - smooth(seg(difference, 0.02, 0.26))
			if remaining > 0 and self.planted then
				local localPoint = self.planted:PointToObjectSpace(a:GripPoint("Right"))
				a:ArmIK(
					"Right",
					data.shaftAt(self.planted, (clamp(-localPoint.Z, -self.L * 0.42, self.L * 0.42))),
					a.cf.UpperTorso.RightVector * 0.8 - Vector3.new(0, 0.4, 0),
					remaining
				)
			end
		end
		self.out.shaft, self.out.free = self.planted, false
		self:once("turn", difference > 0)
		local groundAt, v2, v3 = self:_groundAt(lerp(1, -0.7, outc(pt / v)))
		local alpha = smoother(seg(pt, v, v + 1.2))
		if alpha > 0 and self.hero then
			local hero, v4, v5 = self.hero()
			if hero then
				local cam = self.cam
				cam.pos, cam.look, cam.fov, cam.roll = groundAt:Lerp(hero, alpha), v2:Lerp(v4, alpha), lerp(self:fit(v3), v5, alpha), 0
				self:once("heroShot", alpha > 0.45)
				return
			end
		end
		self:frame(groundAt, v2, v3, 0, 16, p)
	end

	local step = state.Step
	function state:Step(dt: number)
		local isHeavy = self.ctx.class == "heavy"
		if isHeavy and self.phase == "throw" and not self.flyFrom and self.hold <= 0 then
			dt *= 0.86
		end
		step(self, dt)
		if self.ctx.twin and self.out.shaft then self:_twin(dt) end
	end
	local stop = state.stop
	function state:stop(p: number)
		stop(self, p * (self.ctx.class == "heavy" and 1.3 or 1))
	end
	function state:_twin(p: number)
		local a, out, twin = self.A, self.out, self.ctx.twin
		local shaft = out.shaft
		local twHeld = not out.free or self.heldNow == true
		self.twA = (self.twA or 0) + p * 15
		local cframe

		if twHeld then
			local gripPoint = a:GripPoint("Left")
			local localPoint = shaft:PointToObjectSpace(gripPoint)

			if
				math.sqrt(localPoint.X * localPoint.X + localPoint.Y * localPoint.Y) < 0.5
				and math.abs(localPoint.Z) < self.L * 0.5
			then
				gripPoint += shaft.RightVector * -0.5
			end
			cframe = data.shaftFrom(gripPoint, shaft.LookVector, twin * 0.02, shaft.UpVector)
		else
			cframe = CFrame.new((shaft * CFrame.new(math.cos(self.twA) * 0.62, sin(self.twA) * 0.62, 0)).Position)
				* shaft.Rotation
		end
		if twHeld ~= self.twHeld then
			if self.tw2 then self.twOff = cframe:ToObjectSpace(self.tw2) end
			if self.twOff and self.twOff.Position.Magnitude > 14 then self.twOff = nil end
			self.twHeld = twHeld
			self.twT = 0
		end
		self.twT = (self.twT or 1) + p
		local alpha = 1 - smooth(seg(self.twT, 0, 0.22))
		if self.twOff and alpha > 0 then cframe *= CFrame.identity:Lerp(self.twOff, alpha) end
		self.tw2 = cframe
		out.shaft2 = cframe
	end

	function state:SkipTo(kind: string)
		self.hold = 0
		table.clear(self.shake)
		if kind == "aim" then
			self:_startArrive()
			self.holdT = 2.5
			self:go("aim")
		elseif self.egg then
			self.landZ = self.landZ or -(self.egg.R + 4.2)
			self.endZ = self.endZ or self.landZ - 3.1
			if not self.planted then
				self.stomp = self.stomp or data.compile(data2.Stomp(self.endZ))
				self:_stompPose(self.stomp, self.stomp.stomp)
			end
			self.shotH = true
			self:cue("burst", { big = false, skip = true })
			self:go("burst")
			self.pt = 2.1
		end
		self.cut = true
	end
end