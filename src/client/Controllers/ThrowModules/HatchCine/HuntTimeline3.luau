local newVector3, newCFrame = Vector3.new, CFrame.new

local sin = math.sin
local cos = math.cos
local clamp = math.clamp
local max = math.max
local min = math.min
local rad = math.rad
local deg = math.deg
local function seg(p, p2, p3): number
	return clamp((p - p2) / (p3 - p2), 0, 1)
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
local function P(cframe: CFrame, x, y, z): Vector3
	return cframe * newVector3(x, y, z)
end

return function(state, data, data2)
	local new = state.new
	local go = state.go
	local startArrive = state._startArrive
	local fn = state._break
	local step = state.Step
	local strike = state.Strike
	local skipTo = state.SkipTo
	local leap = state._leap
	local stompPose = state._stompPose
	local burst = state._burst
	local aimCam = state._aimCam

	local list = {
		{ throw = 1, lane = 0.88, drop = 0.95, rush = 0.92, finish = 0.85 },
		{
			leap = 0.98,
			relay = 1.12,
			arrive = 1.22,
			dive = 0.92,
			vault = 1.18,
			stomp = 1.14,
			crack = 1.7,
			refuse = 1.15,
			crack2 = 1.4,
		},
		{ celestial = 0.94, comet = 1, arrive = 1.15, judge = 0.9, finish = 0.85 },
	}
	local byPhase = {
		throw = 0.9,
		leap = 0.92,
		arrive = 0.92,
		rush = 0.88,
		dive = 0.86,
		vault = 0.84,
		stomp = 0.84,
		judge = 0.88,
	}
	local byPhase2 = { rush = 1.08, dive = 1.08, vault = 1.1, stomp = 1.08 }
	function state.new(p)
		local object = new(p)
		if p.tier then
			object.phase, object.marks = "charge", { charge = 0 }
			if p.tier == 2 then object.slots = { 1, 3 } end
		end
		return object
	end
	function state:Step(dt: number)
		local v = self.ctx.tier and list[self.ctx.tier][self.phase] or 1
		if self.phase == "burst" and self.ctx.tier and self.ctx.stomps <= 1 then v = 1.1 end
		if self.phase == "leap" and self.ctx.tier and self.pt > 2.62 then v = 1.5 end
		if self.phase == "throw" and self.ctx.tier and self.pt > 2 then v = 1.95 end

		local class = self.ctx.class
		if class == "heavy" and byPhase[self.phase] then
			v *= byPhase[self.phase]
		elseif class == "dual" and byPhase2[self.phase] then
			v *= byPhase2[self.phase]
		end
		if self.hold > 0 then v = 1 end
		step(self, dt * v)
	end
	function state:go(kind: string)
		local tier = self.ctx.tier
		if tier then
			if kind == "relay" and tier == 1 then
				kind = "lane"
			elseif kind == "relay" and tier == 3 then
				kind = "comet"
			elseif kind == "aim" and self.ctx.sight and self.ctx.sight() and not self.sighted then
				self.sighted = true
				kind = "sight"
			end
		end
		go(self, kind)
	end

	function state:_charge(p: number)
		local a = self.A
		local s0 = self.ctx.S0
		local ctx = self.ctx
		local pt = self.pt
		local v = data2.Throw
		local pt2 = 0
		if ctx.tier == 3 then
			v = data2.Celestial
		elseif ctx.tier == 2 or ctx.perfect then
			v = data2.Leap
			pt2 = 0.2
		end
		local sample = data.sample(v, pt2)
		local smoothed = smooth(seg(pt, 0, 0.5))
		sample.root[2] += sin(pt * 3.2) * 0.07 - 0.05 * smoothed
		sample.W[1] += sin(pt * 3.2 + 0.6) * 2.2
		sample.RS[1] += sin(self.T * 57) * 0.35 * seg(pt, 0.35, 0.7)
		local charge = ctx.charge or 0.75
		if not ctx.noDice and charge > 1.5 then
			local v2 = if ctx.class == "dual" then 0.6 elseif ctx.class == "heavy" then 0.85 else 1
			local t = smooth(seg(pt, 0.02, 0.2)) * (1 - smooth(seg(pt, 0.2, 0.34))) * v2
			local t2 = outc(seg(pt, 0.2, 0.4)) * (1 - smooth(seg(pt, 1.42, 1.62))) * v2
			local t3 = smooth(seg(pt, 1.42, 1.66)) * (1 - smooth(seg(pt, 1.78, 2.06))) * v2
			local t4 = smooth(seg(pt, 1.76, 1.96)) * (1 - smooth(seg(pt, 2.36, 2.62))) * v2

			local t5
			if ctx.class == "dual" then
				t5 = 0
			else
				t5 = smooth(seg(pt, 2.4, 2.66)) * (1 - smooth(seg(pt, charge - 0.14, charge)))
			end
			local maxValue, maxValue2 = 0, 0
			for _, v3 in ipairs({ 0.86, 1.08, 1.3, 1.76 }) do
				if v3 < pt then maxValue = max(maxValue, math.exp(-(pt - v3) / 0.08)) end
			end
			for _, v3 in ipairs({ 2.8, 2.88, 2.96, 3 }) do
				if v3 < pt then maxValue2 = max(maxValue2, math.exp(-(pt - v3) / 0.07)) end
			end
			sample.LS = table.clone(sample.LS or { 0, 0, 0 })
			sample.LE = table.clone(sample.LE or { 0, 0, 0 })
			sample.N = table.clone(sample.N)
			local function arm(t, p, p2, p3, p4)
				for i, v in ipairs({ p, p2, p3 }) do
					sample.LS[i] = lerp(sample.LS[i], v, t)
				end
				sample.LE[1] = lerp(sample.LE[1], p4, t)
			end
			arm(t, -34, 0, -30, 74)
			arm(t2, maxValue * 8 + 104, 0, -26, 6)
			arm(t3, 46, 0, 4, 118)
			arm(t4, maxValue * 9 + 78, 0, -42, 26 - maxValue * 10)
			sample.W[2] += 17 * t - 13 * t2 + 9 * t3 - 4 * t4
			sample.W[1] += 6 * t - 7 * t2 + 8 * t3 + maxValue2 * 3
			sample.root[2] += -0.13 * t + 0.05 * t2 - maxValue * 0.05 - maxValue2 * 0.09
			local product = smooth(seg(pt, 0.2, 0.5)) * (1 - smooth(seg(pt, 2.35, 2.7)))
			sample.N[2] = lerp(sample.N[2], 20, product * 0.8)
			sample.N[1] += 13 * product
			if sample.sp then
				sample.sp = table.clone(sample.sp)
				sample.sp[4], sample.sp[5] = max(sample.sp[4] * (1 - max(t, t2, t4)), t5), lerp(sample.sp[5], 0.7, t5)
				sample.sp[2] += 7 * t5
			end

			sample.RS[1] += sin(self.T * 61) * 1.3 * smooth(seg(pt, 2.75, 3)) + maxValue2 * 4
		end
		self.out.shaft, self.out.free = data.pose(a, s0, sample, { len = self.L }), false
		self:once("charge", true)
		if not ctx.noDice and charge > 1.5 then
			local t = smooth(seg(pt, 0.12, 1.15))
			local result = seg(pt, 1.15, 2.45)
			local alpha = smoother(seg(pt, 2.46, charge))

			local result2 = P(s0, lerp(7.9, 7.2, t) - 0.2 * result, lerp(3, 2, t), lerp(-10.4, -9.4, t) + 0.24 * result)
			local v2 = if ctx.class == "dual" then 1.7 elseif ctx.class == "heavy" then 0.7 else 0
			local result3 = P(s0, lerp(0.4, -2.3 - v2 * 0.8, t), lerp(3.4, 4.7, t), lerp(-0.9, -3 - v2 * 0.57, t))
			self:frame(
				result2:Lerp(s0 * Vector3.new(7.4, 1.5, -5.9), alpha),
				result3:Lerp(s0 * Vector3.new(0, 4.6, -0.4), alpha),
				lerp(52, 47, t) + 5 * alpha,
				lerp(2.5, 0, t) - 2 * alpha,
				40,
				p
			)
		else
			local t = smooth(seg(pt, 0, 1.1))

			self:frame(
				P(s0, lerp(8.8, 7.6, t), lerp(2, 1.5, t), lerp(-6.9, -5.7, t)),
				P(s0, 0, lerp(4.9, 4.6, t), 0),
				lerp(56, 52, t),
				lerp(2, 0, t),
				30,
				p
			)
		end
		if pt >= (ctx.charge or 0.75) then
			if ctx.tier == 3 then
				self:go("celestial")
			elseif pt2 > 0 then
				self:go("leap")
				self.pt = pt2
			else
				ctx.open = "ground"
				self:go("throw")
			end
			self.cut = false
		end
	end

	function state:_leap(y: number)
		if self.ctx.perfect and not self.ascended and self.pt >= 0.76 then
			self.ascended = true
			self:go("ascend")
			self.cut = false
			return self:_ascend(y)
		end
		leap(self, y)
	end
	function state:_ascend(p: number)
		local a = self.A
		local s0 = self.ctx.S0
		local ascend = data2.Ascend
		local pt = self.pt
		self.out.shaft, self.out.free = data.pose(a, s0, data.sample(ascend, pt), { len = self.L }), false
		local position = a.cf.UpperTorso.Position
		self:once("ascend", true, function()
			self:cue("ascend", { at = s0 * Vector3.zero })
			self:kick(1.5, 0.6, Vector3.yAxis)
			self:stop(0.07)
		end)
		self:once("ascendTop", pt > 1)
		if pt < 0.34 then
			self:frame(
				s0 * Vector3.new(5.6, 0.8, -4.6),
				position + Vector3.new(0, 1.4, 0),
				lerp(48, 62, smooth(pt / 0.34)),
				-5,
				30,
				p
			)
		else
			if not self.shotA2 then
				self.shotA2 = true
				self.cut = true
			end

			local len = ascend.len
			local t = smoother(seg(pt, 0.34, len))

			local angle = rad(lerp(-196, -49.2, t))
			local lerped = lerp(9.5, 11.6, t)
			self:frame(
				P(s0, cos(angle) * lerped, s0:PointToObjectSpace(position).Y - lerp(4.4, 2.7, t), sin(angle) * lerped),
				position + Vector3.yAxis * lerp(1.6, 0.2, t),
				lerp(54, 50, t),
				lerp(-6, 6, t),
				34,
				p
			)
		end
		if pt >= ascend.len then
			self:go("leap")
			self.cut = false
			self.pt = 1.56
			self.shotB = true
			for _, key in ipairs({ "draw", "tension", "leap", "apex" }) do
				self.fired[key] = true
			end
		end
	end

	function state:_celestial(p: number)
		local a = self.A
		local s0 = self.ctx.S0
		local celestial = data2.Celestial
		if self.ctx.perfect and self.pt > celestial.lift and self.pt < celestial.top then
			self.pt -= p * 0.48
		end
		local pt = self.pt
		local sample = data.sample(celestial, pt)
		local flag = pt < celestial.release
		if pt > celestial.top and pt < celestial.release then
			local result = seg(pt, celestial.top, celestial.fold)
			sample.root[1] += sin(self.T * 71) * 0.03 * result
			sample.root[2] += sin(self.T * 63) * 0.03 * result
			sample.RS[1] += sin(self.T * 59) * 1.2 * result
		end
		local shaft = data.pose(a, s0, sample, { len = self.L, free = not flag })
		if not flag then
			if not self.flyFrom then
				self.flyFrom = data.pose(a, s0, data.sample(celestial, celestial.release - 0.001), { len = self.L })
				data.pose(a, s0, sample, { free = true })
			end
			local difference = pt - celestial.release
			shaft = newCFrame(Vector3.yAxis * (150 * difference + 300 * difference * difference))
				* self.flyFrom
				* CFrame.Angles(0, 0, difference * 8)
		end
		local out, out2 = self.out, self.out
		out.shaft = shaft
		out2.free = not flag
		local position = a.cf.UpperTorso.Position
		self:once("calm", true)
		self:once("lift1", pt > 0.55)
		self:once("hush", pt > celestial.bow - 0.2)
		self:once("liftoff", pt >= celestial.lift, function()
			self:cue("liftoff", { at = s0 * Vector3.zero, perfect = self.ctx.perfect })
			self:kick(0.8, 0.6, Vector3.yAxis)
		end)
		self:once("zenith", pt > celestial.top - 0.25)
		self:once("fold", pt > celestial.top + 0.03)
		self:once("release", not flag, function()
			self:cue("release", { shaft = self.flyFrom, dir = Vector3.yAxis, air = true, sky = true })
			self:kick(2, 0.7, Vector3.yAxis)
			self:stop(0.15)
		end)
		self:once("skyOpen", pt > celestial.release + 0.14)
		if pt < celestial.lift then
			local t = smooth(seg(pt, 0, celestial.lift))
			self:frame(
				P(s0, lerp(3.6, 1.6, t), lerp(1.9, 1.3, t), lerp(-10.2, -7.4, t)),
				P(s0, 0, lerp(3.7, 3.3, t), 0),
				lerp(44, 37, t),
				0,
				26,
				p
			)
		elseif pt < celestial.top then
			if not self.shotB then
				self.shotB = true
				self.cut = true
			end

			local t = smooth(seg(pt, celestial.lift, celestial.top))
			self:frame(
				P(s0, lerp(-11, -9, t), lerp(1.2, 4.5, t), lerp(17, 14, t)),
				position + Vector3.yAxis * lerp(0.5, 2, t),
				lerp(56, 50, t),
				lerp(3, -2, t),
				22,
				p
			)
		else
			if not self.shotC then
				self.shotC = true
				self.cut = true
			end
			local t = smooth(seg(pt, celestial.top, celestial.release))
			local alpha = smoother(seg(pt, celestial.release + 0.05, celestial.len - 0.06))
			self:frame(
				P(s0, lerp(5.6, 4.6, t), celestial.up - lerp(0.6, 2.2, t), lerp(-9, -7.2, t)),
				(position + Vector3.new(0, 0.4, 0)):Lerp(position + Vector3.new(0, 46, 0), alpha),
				lerp(46, 40, t) + 20 * seg(pt, celestial.release, celestial.release + 0.16),
				lerp(4, -4, t),
				34,
				p
			)
		end
		if pt >= celestial.len then
			self.k = 1
			self:go("relay")
		end
	end

	function state:_comet(p: number)
		local a, worlds = self.A, self.ctx.worlds
		local pt = self.pt
		local cometK = if pt < 0.82 then 1 elseif pt < 1.62 then 2 else 3
		local difference = pt - (cometK == 1 and 0 or cometK == 2 and 0.82 or 1.62)
		if self.cometK ~= cometK then
			self.cometK = cometK
			self.cut = true
			self:cue("world", { k = cometK, world = worlds[cometK], comet = true, wide = cometK == 1 })
		end
		local world = worlds[cometK]
		local v, v2

		if cometK == 1 then
			v = -90 + 250 * difference
			v2 = 30
		elseif cometK == 2 then
			v = -40 + 230 * difference
			v2 = 15
		else
			local value = seg(difference, 0.34, 0.5)
			self.cz = (difference <= p and -30 or self.cz or -30) + lerp(230, 7, smooth(value)) * p
			v = self.cz
			v2 = 14
		end
		local cframe = world.cf * newCFrame(0, v2 + (world.slope or 0) * v, -v)
		self.stage = cframe
		local sample = data.sample(data2.Arrow, 0)
		sample.root[6] = sin(self.T * 5) * 14
		data.pose(a, cframe, sample, { free = true })
		local v3 = if cometK == 3 then 2.4 + 34 * inc(seg(difference, 0.36, 0.9)) else 2.4
		self.out.shaft, self.out.free = cframe * newCFrame(
			sin(self.T * 21) * 0.12 + 1.7,
			cos(self.T * 17) * 0.12 + 3.4,
			-v3
		) * CFrame.Angles(0, 0, self.T * 11), true
		self:once(
			"cross" .. cometK,
			difference > (if cometK == 1 then 0.36 elseif cometK == 2 then 0.34 else 0.12),
			function()
				self:cue("cross", { k = cometK, world = world, at = cframe.Position + Vector3.new(0, 3, 0) })
			end
		)
		if cometK == 1 then
			local cf = world.cf
			self:frame(
				P(cf, 54, 92 + (world.slope or 0) * -60, 74 - 26 * difference),
				(cf * Vector3.new(0, 14, 10)):Lerp(cframe.Position, 0.55),
				46,
				-4,
				12,
				p
			)
		elseif cometK == 2 then
			local t = smooth(difference / 0.8)
			self:frame(
				P(cframe, lerp(9.4, 7, t), lerp(1, 2.6, t), lerp(-7.4, 2.2, t)),
				P(cframe, 0.4, 3.2, lerp(-1.4, -3.4, t)),
				self:w(60),
				lerp(6, -6, t),
				40,
				p
			)
		else
			self:once("stretch", difference > 0.36)
			self:once("tear", difference > 0.66)
			local t = smooth(seg(difference, 0, 0.9))

			self:frame(
				P(cframe, lerp(3.6, 2.4, t), lerp(4.8, 2.2, t), lerp(9.5, 7.6, t)),
				P(cframe, 0.9, lerp(3.4, 4.6, t), -20),
				self:w(lerp(70, 50, smooth(seg(difference, 0.3, 0.6)))),
				lerp(-3, 2, t),
				30,
				p
			)
		end
		if pt >= 2.5 then self:_startArrive() end
	end

	function state:_lane(p: number)
		local a, ctx = self.A, self.ctx
		local laneLen = ctx.laneLen or 1.3
		local pt = self.pt
		local clamped = clamp(pt / laneLen, 0, 1)
		local position = ctx.S0.Position
		local cfPosition = ctx.dest.cf.Position
		local function at(x: number)
			local alpha = 1 - (1 - x) ^ 3.4
			local lerpedPosition = position:Lerp(
				cfPosition + ctx.dest.cf:VectorToWorldSpace(Vector3.new(-2.6, 0, 18)),
				alpha
			)
			return lerpedPosition + Vector3.yAxis * (sin(math.pi * min(1, alpha)) * 24 + 7.5)
		end
		local at2 = at(clamped)
		local difference = at(min(1.02, clamped + 0.012)) - at2
		local vector = if difference.Magnitude > 0.001 then difference.Unit else ctx.S0.LookVector
		self.stage = CFrame.lookAt(at2, at2 + vector)
		self.out.shaft, self.out.free = self.stage * CFrame.Angles(0, 0, pt * 13), true
		data.pose(a, CFrame.lookAt(at2 - vector * 46 + Vector3.new(0, 8, 0), at2), data.sample(data2.Arrow, 0), {
			free = true,
		})
		local remaining = 1 - (1 - clamped) ^ 3.4
		for i, crossing in ipairs(ctx.crossings or {}) do
			self:once(
				"cr" .. i,
				remaining >= crossing.f,
				function()
					self:cue("cross", { k = i, world = crossing.world, at = at2, quick = true })
				end
			)
		end
		self:once("laneGo", true)
		local t = smooth(seg(clamped, 0.35, 1))
		local cross = vector:Cross(Vector3.yAxis)
		local unit = cross.Unit
		self:frame(
			at2 - vector * lerp(15, 9.5, t) + unit * lerp(4.2, 3, t) + Vector3.yAxis * lerp(3.4, 2.4, t),
			at2 + vector * lerp(16, 9, t) + Vector3.new(0, 0.4, 0),
			self:w(lerp(82, 58, t)),
			lerp(-5, 2, t),
			60,
			p
		)
		if laneLen <= pt then self:_startArrive() end
	end
	function state:_startArrive()
		if self.ctx.tier ~= 1 then return startArrive(self) end
		self.H = { -2.6, 0, 18 }
		self.catch = data.compile(data2.Drop(self.H))
		self:go("drop")
	end
	function state:_aimCam()
		local clamped = clamp((self.ctx.dest.tall or 6) - 7.5, 0, 14)
		if self.ctx.tier ~= 1 then
			local aimCam2, vector, v = aimCam(self)
			return aimCam2 + newVector3(0, clamped * 0.3, clamped * 1.05), vector + newVector3(0, clamped * 0.5, 0), v
		end
		local h = self.H
		local ratio = ((self.ctx.dest.half or 21) + 3) / (0.4663076581549986 * (self.ctx.aspect or 1.78))
		local clamped2 = clamp(ratio - 27, -6, 28)
		return
			newVector3(4.6, clamped2 * 0.42 + 7.4 + clamped * 0.3, h[3] + 8.8 + clamped2 * 0.8 + clamped * 1.05),
			newVector3(0.6, clamped * 0.5 + 3.4, 0),
			50
	end
	function state:_drop(p: number)
		local a = self.A
		local cf = self.ctx.dest.cf
		local catch = self.catch
		local pt = self.pt
		local sample = data.sample(catch, pt)
		local flag = pt >= catch.grab
		local shaft

		if flag then
			shaft = data.pose(a, cf, sample, { len = self.L })
		else
			self.stabbed = self.stabbed or data.pose(a, cf, data.sample(catch, catch.grab), { len = self.L })
			data.pose(a, cf, sample, { free = true })
			local stabbed = self.stabbed
			local v = pt - 0.1
			if v < 0 then
				shaft = newCFrame(stabbed.LookVector * (v / 0.1) * 44) * stabbed
			else
				shaft = stabbed
					* newCFrame(0, 0, -self.L / 2)
					* CFrame.Angles(sin(v * 58) * 0.07 * math.exp(-8 * v), sin(v * 47) * 0.05 * math.exp(-8 * v), 0)
					* newCFrame(0, 0, self.L / 2)
			end
		end
		local out, out2 = self.out, self.out
		out.shaft = shaft
		out2.free = not flag
		local h = self.H
		self:once(
			"arrive",
			true,
			function()
				self:cue("arrive", {
					ground = true,
					hold = P(cf, h[1], 3.2, h[3]),
					cam = P(cf, h[1] + 5.4, 1.5, h[3] - 8.6),
				})
			end
		)
		self:once("stab", pt >= 0.1, function()
			self:cue("stab", { at = data.shaftAt(shaft, self.L * 0.36), dir = shaft.LookVector })
			self:kick(1, 0.3, -Vector3.yAxis)
			self:stop(0.05)
		end)
		self:once("land", pt >= 0.36, function()
			self:cue("land", { at = P(cf, h[1], 0, h[3] + 1.6), to = P(cf, h[1], 0, h[3]) })
			self:kick(1.2, 0.35, -Vector3.yAxis)
		end)
		self:once("catch", flag, function() self:cue("catch", { at = a:GripPoint("Right") }) end)
		self:once("slow", pt > 1.2)
		local vector3 = newVector3(h[1] + 5.4, 1.5, h[3] - 8.6)
		local vector3_2 = newVector3(h[1], 2.7, h[3] + 0.6)
		local aimCam, v, v2 = self:_aimCam()
		if pt < 0.9 then
			local t = smooth(pt / 0.9)
			self:frame(
				P(cf, vector3.X - 0.6 * t, vector3.Y + 0.2 * t, vector3.Z + 0.5 * t),
				P(cf, vector3_2.X, vector3_2.Y + 4.6 * (1 - smooth(seg(pt, 0.08, 0.36))), vector3_2.Z),
				lerp(56, 48, t),
				lerp(-4, 2, t),
				30,
				p
			)
		else
			local t = smoother(seg(pt, 0.9, 1.6))
			local vector3_3 = newVector3(h[1], 3, h[3])
			local v3 = math.atan2(vector3.Z - vector3_3.Z, vector3.X - vector3_3.X)
			local v4 = math.atan2(aimCam.Z - vector3_3.Z, aimCam.X - vector3_3.X)
			local vector3_4 = newVector3(vector3.X - vector3_3.X, 0, vector3.Z - vector3_3.Z)
			local magnitude = vector3_4.Magnitude
			local magnitude2 = newVector3(aimCam.X - vector3_3.X, 0, aimCam.Z - vector3_3.Z).Magnitude
			local angle = lerp(v3, v4, t)
			local sum = lerp(magnitude, magnitude2, t) + sin(math.pi * t) * 2.6
			self:frame(
				P(
					cf,
					vector3_3.X + cos(angle) * sum,
					lerp(vector3.Y + 0.2, aimCam.Y, t),
					vector3_3.Z + sin(angle) * sum
				),
				cf * vector3_2:Lerp(v, smoother(seg(pt, 1.05, 1.66))),
				lerp(48, v2, t),
				lerp(2, 0, t),
				24,
				p
			)
		end
		if pt >= 1.68 then
			self.holdT = 1.68
			self.lastS = sample
			self:go("aim")
			self.cut = false
		end
	end

	function state:_sight(p: number)
		local cf = self.ctx.dest.cf
		local pt = self.pt
		local sight, at, h = self.ctx.sight()
		self.holdT += p * 0.35
		local sample = data.sample(self.catch, self.holdT)
		sample.N[2] *= 1 - 0.6 * smooth(seg(pt, 0.2, 0.5))
		self.lastS = sample
		self.out.shaft, self.out.free = data.pose(self.A, cf, sample, { len = self.L }), false
		local aimCam, v, v2 = self:_aimCam()
		self:once("sightDim", true, function() self:cue("sightDim", { i = sight }) end)

		local localPoint = cf:PointToObjectSpace(at)
		local sightLen = self.ctx.sightLen or 2.1
		self:once("sight", pt >= 0.5, function() self:cue("sight", { i = sight, at = at, H = h }) end)
		self:once("sightEnd", pt >= sightLen - 0.62)
		local product = smoother(seg(pt, 0.08, 1.02)) * (1 - smoother(seg(pt, sightLen - 0.72, sightLen)))
		local v3 = smooth(seg(pt, 0.9, sightLen - 0.6)) * 0.05
		self:frame(
			cf * aimCam:Lerp(localPoint, (0.27 + v3) * product),
			cf * v:Lerp(localPoint + newVector3(0, h * 0.04, 0), 0.82 * product),
			v2 - 8 * product,
			-1.6 * product,
			24,
			p
		)
		if pt >= sightLen then
			self:go("aim")
			self.cut = false
		end
	end

	function state:_fuse(p: number)
		local cf = self.ctx.dest.cf
		local pt, fuseLen = self.pt, self.ctx.fuseLen or 1.17
		local clone = table.clone(self.lastS)
		for _, key in ipairs({ "root", "RS", "W", "sp" }) do
			clone[key] = table.clone(self.lastS[key])
		end
		local smoothed = smooth(seg(pt, 0, fuseLen))
		clone.root[3] += 0.34 * smoothed
		clone.root[2] -= 0.3 * smoothed
		clone.RS[3] += 10 * smoothed
		clone.W[2] -= 9 * smoothed
		clone.RS[1] += sin(self.T * 61) * 1.1 * seg(pt, 0.4, fuseLen)
		self.out.shaft, self.out.free = data.pose(self.A, cf, clone, { len = self.L }), false
		local target = self.ctx.target()
		local aimCam, v, v2 = self:_aimCam()
		local product = cf * aimCam
		local v3 = target or cf * v
		self:frame(
			product:Lerp(v3, 0.34 * smoother(smoothed)),
			(cf * v):Lerp(v3, smooth(seg(pt, 0, 0.3))),
			lerp(v2, 40, smoothed),
			0,
			16,
			p
		)
		if pt >= fuseLen and not self.fusedOnce then
			self.fusedOnce = true
			self:cue("fused")
		end
	end

	function state:_strikeStage(egg)
		local cf = self.ctx.dest.cf
		local a = self.A
		self.egg = egg
		local lastS = self.lastS
		local product = cf * newVector3(lastS.root[1], lastS.root[2] + a.standOffset, lastS.root[3])
		local upVector = cf.UpVector
		local vector = egg.ground - product
		vector -= upVector * vector:Dot(upVector)
		local cframe = CFrame.fromMatrix(egg.ground, vector.Unit:Cross(upVector), upVector, -vector.Unit)
		self.SS = cframe
		self.landZ = -(egg.R + 4.2)
		self.endZ = self.landZ - 2.6
		return cframe, product
	end
	function state:Strike(egg)
		local tier = self.ctx.tier
		if tier ~= 1 and tier ~= 3 then return strike(self, egg) end
		local cframe, v = self:_strikeStage(egg)
		local localPoint = cframe:PointToObjectSpace(egg.center)
		if tier == 1 then
			local cframeLocalPoint = cframe:PointToObjectSpace(v)
			local compile = data.compile(data2.Rush({ 0, 0, 0 }, { 0, 0, 0 }))
			local shaftAt = data.shaftAt(data.pose(self.A, CFrame.identity, data.sample(compile, compile.contact), {
				len = self.L,
			}), self.L / 2)
			local vector3 = newVector3(0, localPoint.Y, egg.R * 0.82)
			local vector = vector3 - shaftAt
			self.to = { vector.X, max(-1.9, vector.Y), vector.Z }
			self.hitP, self.hitD, self.ang = cframe * vector3, cframe.LookVector, 0
			self.rush = data.compile(data2.Rush({ cframeLocalPoint.X, 0, cframeLocalPoint.Z }, self.to))
			self:go("rush")
		else
			local cfLocalPoint = self.ctx.dest.cf:PointToObjectSpace(egg.center)
			local v2 = deg(math.atan2(-(cfLocalPoint.X - self.H[1]), self.H[3] - cfLocalPoint.Z))
			self.judge = data.compile(data2.Judge(self.H, v2, -28))
			self.hitP, self.hitD, self.ang = cframe * newVector3(0, localPoint.Y + egg.H * 0.4, 0), -Vector3.yAxis, 90
			self:go("judge")
		end
		self:cue("commit", { egg = egg })
	end
	function state:_rush(p: number)
		local a, ss, rush, egg = self.A, self.SS, self.rush, self.egg
		local pt = self.pt
		self.out.shaft, self.out.free = data.pose(a, ss, data.sample(rush, min(pt, rush.contact)), { len = self.L }), false
		self:once("rushGo", pt >= rush.go, function()
			self:cue("rushGo", { at = a.cf.LowerTorso.Position, dir = ss.LookVector })
			self:kick(0.6, 0.25)
		end)
		local clamped = max(egg.H * 1.45, 8)
		local z = ss:PointToObjectSpace(a.cf.UpperTorso.Position).Z
		self:frame(
			P(ss, clamped + 4.5, egg.H * 0.3 + 1.2, z * 0.4 + 1.5),
			P(ss, 0, egg.H * 0.42 + 0.8, z * 0.45),
			lerp(58, 50, smooth(pt / rush.contact)),
			-3,
			26,
			p
		)
		if pt >= rush.contact then
			self:cue("impact", { at = self.hitP, dir = self.hitD, egg = egg })
			self:stop(0.1)
			self:kick(1.6, 0.4, self.hitD)
			self:go("combo")
			self.cut = false
		end
	end
	function state:_combo(p: number)
		local ss, egg = self.SS, self.egg
		local pt = self.pt
		if not self.C and pt > 0.06 then
			self.C = self.ctx.comboStart()
			self.out.shaft = nil
		end
		local c = self.C
		if c then
			self.crackU = 0.12 + 0.74 * (c.hits / max(1, c.n))
		else
			self.out.shaft = self.out.shaft
		end

		local t = if c and c.windT then smooth((self.T - c.windT) / 0.4) else 0
		if c and c.wind and not c.windT then
			c.windT = self.T
			c.windA = pt
		end
		local product = (max(egg.H * 1.5, 8.4) + 4.4) * (1 - 0.13 * t)

		local angle = rad(6 + 20 * (if c and c.windA then c.windA + (pt - c.windA) * 0.3 else pt) + 8 * t)
		self:frame(
			P(ss, cos(angle) * product, egg.H * lerp(0.32, 0.2, t) + 1.5, sin(angle) * product),
			P(ss, 0, egg.H * 0.46 + 0.5 + 1.2 * t, 2.6 * t),
			51 - 3 * t,
			lerp(-3, 3, seg(pt, 0, 2.2)) - 4 * t,
			12,
			p
		)
		if c and c.done or pt > 5.5 then self:_finishStart() end
	end
	function state:_finishStart()
		self.past = data.compile(data2.Past(self.endZ))
		self.pastT = 0
		self.turn = data.compile(data2.Turn(self.endZ, true))
		self:go("finish")
	end
	function state:_stompPose(p, p2: number)
		if self.past then
			self.out.shaft, self.out.free = data.pose(self.A, self.SS, data.sample(self.past, min(self.pastT, 1.6)), {
				len = self.L,
			}), false
			return
		end
		stompPose(self, p, p2)
	end

	function state:_finish(p: number)
		local pt = self.pt
		self.pastT = pt
		self:_stompPose()
		self:once("past", true, function()
			self:cue("past", { at = P(self.SS, 0, 0, self.endZ + 2) })
		end)

		if self.ctx.riteKind and self.ctx.riteKind() then
			self.crackU = 0.6 + 0.1 * smooth(seg(pt, 0.3, 0.8))
		else
			self.crackU = max(self.crackU or 0, 0.8) + 0.2 * smooth(seg(pt, 0.3, 0.8))
		end
		if not self.shotF then
			self.shotF = true
			self:cue("groundShot")
		end
		self:_groundCam(p, smooth(seg(pt, 0, 0.9)))
		self:once("breath", pt > 0.46)
		if pt >= (if self.ctx.tier == 3 then 1 else 0.82) then self:_break() end
	end

	function state:_judge(p: number)
		local a = self.A
		local cf = self.ctx.dest.cf
		local ss = self.SS
		local judge = self.judge
		local egg = self.egg
		local pt = self.pt
		self.out.shaft, self.out.free = data.pose(a, cf, data.sample(judge, pt), { len = self.L }), false
		local h = self.H
		local top = ss * Vector3.new(0, 58, 0)

		self:once("call", pt > 0.26, function()
			self:cue("call", { at = ss * Vector3.zero, top = top, egg = egg, tip = self.hitP })
		end)
		self:once("fall", pt >= judge.fall, function()
			self:cue("fall", { top = top, to = self.hitP })
		end)
		self:once("impact", pt >= judge.hit, function()
			self:cue("impact", { at = self.hitP, dir = -Vector3.yAxis, egg = egg, giant = true })
			self:stop(0.24)
			self:kick(2.8, 0.9, -Vector3.yAxis)
			self.crackU = 0.45
		end)
		if pt < 0.56 then
			local t = smooth(pt / 0.56)
			local y = cf:PointToObjectSpace(a.cf.UpperTorso.Position).Y
			self:frame(
				P(cf, h[1] + lerp(5.4, 4.6, t), y - lerp(3.4, 5, t), h[3] - lerp(8.6, 7.8, t)),
				P(cf, h[1], y + lerp(0.6, 2.4, t), h[3]),
				lerp(50, 46, t),
				lerp(-4, 3, t),
				34,
				p
			)
		elseif pt < judge.hit then
			if not self.shotE then
				self.shotE = true
				self.cut = true
			end
			local t = smooth(seg(pt, 0.56, judge.fall))
			local alpha = inc(seg(pt, judge.fall, judge.hit))
			self:frame(
				P(ss, 27, 2, lerp(27, 24, t)),
				P(ss, 0, lerp(37, 33, t), 0):Lerp(ss * Vector3.new(0, 10, 0), alpha),
				lerp(80, 74, t),
				lerp(-5, 2, t),
				50,
				p
			)
		else
			if not self.shotG then
				self.shotG = true
				self.cut = true
			end

			local t = outc(seg(pt, judge.hit, judge.hit + 0.8))
			self:frame(
				P(ss, lerp(21, 25, t), lerp(5, 7.5, t), lerp(15, 18, t)),
				P(ss, 0, lerp(7, 9, t), 0),
				56,
				lerp(-3, 1, t),
				30,
				p
			)
		end
		if pt >= judge.hit + 0.72 then self:_finishStart() end
	end

	function state:_break()
		local riteObj = self.ctx.rite and not self.riteObj and self.ctx.rite()
		if riteObj then
			self.riteObj = riteObj
			self:go("rite")
			return
		end
		fn(self)
	end
	function state:_rite(p: number)
		local v, v2, v3, v4, v5 = self.riteObj:Step(p)
		if v then self:frame(v, v2, v3, v4 or 0, v5 or 18, p) end
		if self.riteObj.ended and self.phase == "rite" then
			go(self, "burst")
			self.cut = false
			self.pt = 2.4
		end
	end
	function state:_burst(p: number)
		if self.riteObj and self.riteObj.story and self.riteObj.ended then return self:_rite(p) end

		local ss, planted = self.SS, self.planted

		local regard, v, v2, v3
		if self.ctx.tier and self.regard then regard, v, v2, v3 = self.regard() end
		if v3 then
			local result = seg(self.pt, 0.16, 0.66)
			local localVector = ss:VectorToObjectSpace(
				v3 - ss:PointToWorldSpace((newVector3(0.1, 0, self.endZ - 0.85)))
			)
			local worldVector = ss:VectorToWorldSpace(
				newVector3(localVector.X, 0, localVector.Z) * (1 - (1 - result) ^ 3)
			)
			self.SS = ss + worldVector
			if planted then self.planted = planted + worldVector end
		end

		local result = 0
		if regard then
			if self.knee == nil then
				self.knee = v2 < 4.6
				self.turn = data.compile(data2.Turn(self.endZ, true, self.knee))
			end
			result = smooth(seg(self.pt, 1.05, 1.75))
			local worldPoint = self.SS:PointToWorldSpace((newVector3(0.1, 0, self.endZ - 0.85)))
			local vector = regard - worldPoint
			local worldVector = self.SS:VectorToWorldSpace(Vector3.new(-0.27563736, 0, 0.9612617))
			if newVector3(vector.X, 0, vector.Z).Magnitude > 0.5 then
				local v4 = (math.atan2(-vector.X, -vector.Z) - math.atan2(-worldVector.X, -worldVector.Z) + math.pi)
					% (2 * math.pi)
					- math.pi
				self.SS = CFrame.new(worldPoint) * CFrame.Angles(0, v4 * result, 0) * CFrame.new(-worldPoint) * self.SS
			end
		end
		burst(self, p)
		self.planted = planted
		if v and result > 0 then self.A:Look(v, result, 0.3) end
		if self.past then
			local a = self.A

			local gripPoint = a:GripPoint("Right")
			local alpha = smooth(seg(self.pt, 0.3, 0.8))
			local lerped = Vector3.new(0.62, -0.3, -0.72):Lerp(Vector3.new(0.1, 1, 0.12), alpha)
			local unit = lerped.Unit
			local y = math.max(1.2, self.SS:PointToObjectSpace(gripPoint).Y)
			self.out.shaft, self.out.free = data.shaftFrom(
				gripPoint,
				self.SS:VectorToWorldSpace(unit),
				lerp(self.L * 0.06, y - self.L * 0.5, alpha),
				self.SS.LookVector
			), false
		end
		self.SS = ss
	end
	function state:SkipTo(kind: string)
		if kind == "burst" and self.ctx.tier and self.ctx.tier ~= 2 then
			self.hold = 0
			table.clear(self.shake)
			if not self.egg then return end
			self.past = self.past or data.compile(data2.Past(self.endZ))
			self.pastT = 1.6
			self.turn = data.compile(data2.Turn(self.endZ, true))
			self:_stompPose()
			self.shotH = true
			self:cue("burst", { big = false, skip = true })
			go(self, "burst")
			self.pt = 2.1
			self.cut = true
			return
		end
		skipTo(self, kind)
	end
	require(script.Parent:WaitForChild("HuntFlight")).Timeline(state, data, data2)
end