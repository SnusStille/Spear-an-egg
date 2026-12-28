return function(data, data2, data3, p)
	local class = {}
	class.__index = class
	local newVector3, newCFrame = Vector3.new, CFrame.new
	local clamp, exp, sin = math.clamp, math.exp, math.sin
	local t, c = data3.T, data3.C

	local list = {
		{ 0, 1 }, { t.wake, 0.08 }, { t.wake + 0.005, 1 }, { t.strike - 0.1, 0.34 }, { t.strike - 0.012, 0.34 },
		{ t.strike, 0.05 }, { t.strike + 0.006, 1 }, { t.boom, 0.07 }, { t.boom + 0.006, 1 }, { t.crash, 0.07 },
		{ t.crash + 0.006, 1 },
		{ t.clash, 0.05 }, { t.clash + 0.006, 1 },
	}
	local list2 = {
		{ 0, 0.06 }, { 0.006, 1 }, { c.sweep - 0.1, 0.42 }, { c.sweep + 0.12, 0.42 }, { c.sweep + 0.14, 1 },
		{ c.counter, 0.06 }, { c.counter + 0.005, 1 }, { c.leap + 0.34, 0.55 }, { c.leap + 0.5, 1 },
		{ c.slam, 0.06 }, { c.slam + 0.007, 1 }, { c.rising, 0.06 }, { c.rising + 0.006, 1 }, { c.lock, 0.08 },
		{ c.lock + 0.005, 1 }, { c.blast, 0.06 }, { c.blast + 0.007, 1 },
		{ c.air3, 0.06 }, { c.air3 + 0.005, 1 }, { c.pass2 - 0.045, 0.3 }, { c.pass2 + 0.05, 1 }, { c.up, 0.06 },
		{ c.up + 0.004, 1 }, { c.smash, 0.06 }, { c.smash + 0.005, 1 }, { c.press, 0.06 }, { c.press + 0.005, 1 },
		{ c.push, 0.06 }, { c.push + 0.005, 1 },
		{ c.s3, 0.06 }, { c.s3 + 0.004, 1 }, { c.final - 0.4, 0.6 }, { c.final - 0.22, 1 }, { c.final, 0.06 },
		{ c.final + 0.009, 1 }, { c.final + 0.06, 0.4 }, { c.final + 0.16, 1 },
	}
	local list3 = {
		c.counter,
		c.slam,
		c.rising,
		c.lock,
		c.blast,
		c.air1,
		c.air2,
		c.air3,
		c.pass1,
		c.pass2,
		c.s1,
		c.s2,
		c.up,
		c.smash,
		c.press,
		c.push,
		c.s3,
		c.final,
	}
	local function speed(list, t)
		local v = 1
		for _, item in ipairs(list) do
			if not (t >= item[1] - 1e-6) then
				break
			end
			v = item[2]
		end
		return v
	end

	local t2 = t.clash - 0.06
	local list4 = { 82, -64, -44, -34, 0, 0 }
	local list5 = { 74, -78, -34, -46, 0, 0 }
	function class:tap()
		if self.act == "B" then return self.clk:tap() end
		if self.clk2 and not self.clk2.over then return self.clk2:tap() end
		local inv = self.inv
		if inv and not inv.go and inv.u > 0.12 then
			inv.tap = true
			return true
		end
		return false
	end
	function class:_hang(lastSP, lastSE)
		local inv = self.inv
		local clamped = clamp(inv.u / 2.5, 0, 1)
		local v = inv.r ^ 1.7
		local sum = 19.5 - clamped * 5 + exp(-9 * inv.u) * 31.2
		local x = data3.MID.X + exp(-6 * inv.u) * 1.05
		local product = data.ease(inv.u, 0, 0.16) * (1 - data.ease(inv.r, 0.45, 0.95))
		for i, v2 in ipairs({ lastSP, lastSE }) do
			local sign = if i == 1 then 1 else -1
			v2.x = (x + sign * sum * 0.5) * (1 - v) + (data3.MID.X + sign * 3.35) * v
			v2.a += clamped * 7 * (1 - v)
			v2.ar = if product > 0.02 then math.max(0.001, product) else 0
			if product > 0.5 then v2.gl = 0 end
			v2.fy += (sin(inv.u * 2.1 + i * 1.7) * 0.12 + 0.85) * product
			v2.y += 0.45 * product
			v2.al = if i == 1 then list4 else list5
			v2.tl = { v2.tl[1] + (30 - v2.tl[1]) * product, v2.tl[2] }
		end
	end

	function class.new(options)
		local self = setmetatable({}, class)
		self.stage = options.stage or newCFrame(0, 8, 0)
		self.E = data.fighter(options.E, { k = options.kE or 0.62, s = options.sE or 1.27, name = "E" })
		self.F = data.fighter(options.F, { k = options.kF or 0.493, s = options.sF or 1, name = "F" })
		self.P = data.fighter(options.P, { k = options.kP or 0.493, s = options.sP or 1, name = "P" })
		self.E.back = { 1.3, 1.25, 0.95, 54 }
		self.F.back = { 1.25, 1.2, 0.86, 54 }
		self.tr = data3.build()
		self.cP, self.cE = data2.build(56)
		self.cue = options.cue or function() end
		self.act, self.t, self.real = "A", 0, 0
		self.time = 0
		self.aspect = options.aspect or 16 / 9
		self.vis = { E = false, F = false, P = true }
		self.gold = newCFrame()
		self.fired = {}
		self.mid = data3.MID.X
		self.cam = p.new(self)
		self.clk = data2.clock(options.clashTime or 6)
		self.cloth = { x = 0.1, v = 0, r = 0, rv = 0 }
		self.blend = 0
		self:_cues()
		return self
	end

	function class:_cues()
		self.cuesA = {
			{ t.voice1, "voice", 1 }, { t.reach + 0.38, "grab", "E" }, { t.draw + 0.02, "draw", "E" },
			{ t.seal, "seal", "E" }, { t.slash - 0.02, "swing", "E", 1.6 }, { t.wake, "wake", "E" },
			{ t.wake + 1, "hush" }, { t.launch, "launch" }, { t.land, "land" }, { t.strike - 0.12, "hero" },
			{ t.strike, "stop" }, { t.strike + 1.5, "strain" }, { t.shove, "palm" }, { t.boom, "boom" },
			{ t.crash, "crash" },
			{ t.crash + 0.92, "fall" }, { t.heroDraw + 0.34, "grab", "F" }, { t.heroDraw + 0.52, "draw", "F" },
			{ t.heroDraw + 0.94, "air", "F", 1 }, { t.drop, "drop" }, { t.jump, "heroLeap" },
			{ t.pick + 0.28, "grab", "P" }, { t.lift, "lift" }, { t.lift + 0.06, "drag" }, { t.flow, "seal", "P" },
			{ t.burst - 0.2, "swing", "P", 1.6 }, { t.burst, "wake", "P" },
			{ t.rise, "rise" }, { t.voice2, "voice", 2 }, { t.ready, "ready" }, { t.ready + 0.6, "hush" },
			{ t.lunge, "lunge" }, { t.lunge + 0.29, "lungeP" }, { t.clash - 0.05, "air", "E", 2 }, { t.clash, "clash" },
			{ t.open - 0.1, "part" },
		}
		self.cuesC = {
			{ 0, "part" }, { c.sweep - 0.18, "swing", "E", 2 }, { 1.31, "hop" }, { c.sweep, "sweep" },
			{ c.counter - 0.1, "swing", "P", 1.5 }, { c.counter - 0.3, "air", "P", 2 }, { c.counter, "hit", 1 },
			{ c.counter + 0.03, "skid" }, { c.r1 - 0.2, "air", "E", 1 }, { c.r1, "hit", 2 },
			{ c.r2 - 0.2, "air", "P", 1 }, { c.r2, "hit", 3 }, { c.r3 - 0.2, "air", "E", 1 }, { c.r3, "hit", 4 },
			{ c.leap, "leap" }, { c.slam - 0.34, "air", "E", 2 }, { c.slam - 0.1, "swing", "E", 2 }, { c.slam, "slam" },
			{ c.burstIn + 0.1, "dash" }, { c.rising - 0.3, "air", "P", 2 }, { c.rising, "hit", 5 },
			{ c.lock - 0.3, "lunge2" }, { c.lock - 0.28, "air", "P", 2 }, { c.lock, "hit", 6 },
			{ c.blast - 1.02, "gather" }, { c.blast - 0.7, "charge" }, { c.blast, "blast" },
			{ c.blast + 0.36, "dig" }, { c.stop, "stopped" }, { c.jump - 0.32, "sprint", "E" }, { c.jump, "leap2" },
			{ c.air1 - 0.2, "air", "E", 1 }, { c.air1, "hit", 7 }, { c.air2 - 0.24, "air", "E", 2 },
			{ c.air2, "hit", 8 }, { c.air3 - 0.3, "air", "E", 2 }, { c.air3 - 0.1, "swing", "E", 2 },
			{ c.air3, "hit", 9 },
			{ c.air3 + 0.05, "roof" }, { c.landP, "thud", "P", 1 }, { c.landE, "thud", "E", 1.2 },
			{ c.pass1 - 0.3, "zip" }, { c.pass1 - 0.16, "air", "P", 2 }, { c.pass1, "hit", 10 },
			{ c.pass2 - 0.2, "zip" }, { c.pass2 - 0.14, "air", "E", 2 }, { c.pass2, "hit", 11 },
			{ c.up - 0.22, "air", "E", 2 }, { c.up, "hit", 12 }, { c.up + 0.14, "sprint", "E" },
			{ c.smash - 0.26, "air", "E", 2 }, { c.smash, "hit", 13 }, { c.crater, "crater" },
			{ c.press - 0.24, "air", "E", 2 }, { c.press, "hit", 14 }, { c.press + 0.08, "gather2" },
			{ c.push, "burst" },
			{ c.dash, "sprint", "P" }, { c.dash + 0.08, "skid" }, { c.s1 - 0.16, "air", "P", 1 }, { c.s1, "hit", 15 },
			{ c.s2 - 0.16, "air", "P", 2 }, { c.s2, "hit", 16 }, { c.s3 - 0.18, "air", "P", 2 }, { c.s3, "hit", 17 },
			{ c.wind - 0.1, "wind" }, { c.final - 0.3, "swing", "P", 1.6 }, { c.final - 0.28, "sprint", "P" },
			{ c.final - 0.2, "air", "P", 2 }, { c.final, "final" },
			{ c.save, "save" }, { c.back - 0.2, "air", "E", 1 }, { c.back, "back" }, { c.voice3, "voice", 3 },
			{ c.rift, "rift" }, { c.shut - 2.17, "retreat" }, { c.sheathe, "sheathe" }, { c.sheathe + 0.52, "click" },
			{ c.gone, "gone" }, { c.shut, "shut" }, { c.cut, "cut" }, { c.home, "home" }, { c.home, "thud", "P", 0.8 },
			{ c.home + 0.55, "fade" }, { c.done, "done" },
		}
	end
	local function run(state, list, t, t3)
		for _, hitCs in ipairs(list) do
			if hitCs[1] > t - 1e-9 and hitCs[1] <= t3 and not state.fired[hitCs] then
				state.fired[hitCs] = true
				if hitCs[2] == "hit" then state.hitC = hitCs[3] end
				state.cue(hitCs[2], hitCs[3], hitCs[4])
			end
		end
	end

	function class:_drop(amount)
		local rod = self.rod
		if not rod then
			local gold = self.gold
			local upVector = gold.UpVector
			local head = math.atan2(upVector.X, upVector.Z)
			local tip = self.F.tip
			rod = {
				p = gold.Position,
				th = math.asin(clamp(upVector.Y, -1, 1)),
				w = -0.9,
				v = Vector3.new(0, 0.4, 0),
				head = head,
				hw = 0.35,
				L = tip,
				roll = 0,
				g0 = gold,
				u = 0,
				land = false,
				n = 0,
			}
			rod.goal = self.stage * newVector3(data3.GRIP.X, 0.1, data3.GRIP.Z)

			self.rod = rod
		end
		rod.u += amount
		local count = math.max(1, math.ceil(amount * 240))
		local ratio = amount / count
		local y = self.stage.Position.Y + 0.09
		for _ = 1, count do
			rod.v += newVector3(0, -78 * ratio, 0)
			rod.p += rod.v * ratio
			rod.th += rod.w * ratio
			rod.w *= 1 - 0.35 * ratio

			for _, v in ipairs({ { rod.L, 1 }, { -0.7, 0.9 } }) do
				local y2 = rod.p.Y + math.sin(rod.th) * v[1]
				if y2 < y then
					local difference = y - y2
					local difference2 = v[1] - rod.L * 0.42
					local y3 = rod.v.Y + rod.w * math.cos(rod.th) * difference2
					rod.p += newVector3(0, difference * 0.8, 0)
					if y3 < 0 then
						local v2 = 1 + difference2 * difference2 / (rod.L * rod.L * 0.1)
						local y4 = -y3 * 1.34 / v2
						rod.v += newVector3(0, y4, 0)
						rod.w += y4 * difference2 / (rod.L * rod.L * 0.1)
						if -y3 > 4 then
							rod.n += 1
							self.cue("clang", self:_rodCF(rod) * newVector3(0, v[1], 0), (clamp(-y3 / 30, 0.12, 1)))
						end
					end
				end
			end
		end
		if rod.n > 0 then
			rod.head += rod.hw * amount
			rod.hw *= exp(-amount * 5)
			rod.w *= exp(-amount * 3.2)
		end

		local alpha = data.ease(rod.u, 0, 0.36)
		local lerped = rod.g0.Position:Lerp(rod.goal, alpha)
		rod.p = newVector3(lerped.X, rod.p.Y, lerped.Z)
		return self:_rodCF(rod)
	end
	function class:_rodCF(rod): CFrame
		local cos = math.cos(rod.th)
		local vector3 = newVector3(math.sin(rod.head) * cos, math.sin(rod.th), math.cos(rod.head) * cos)
		local alpha = data.ease(rod.u, 0.05, 0.5)
		local rightVector = rod.g0.RightVector
		local vector3_2 = newVector3(math.cos(rod.head), 0, -math.sin(rod.head))
		local vector = rightVector:Lerp(vector3_2, alpha)
		vector -= vector3 * vector:Dot(vector3)
		local vector_2 = if vector.Magnitude > 0.001 then vector.Unit else vector3_2
		return CFrame.fromMatrix(rod.p, vector_2, vector3, vector_2:Cross(vector3))
	end

	local function headOf(p)
		return p.A.cf.Head and p.A.cf.Head.Position
	end

	class.headOf = headOf

	function class.chest(p)
		return p.A.cf.UpperTorso and p.A.cf.UpperTorso.Position
	end

	function class:step(dt)
		self.real += dt
		local sample
		local meet = 0
		local e, f, p = self.E, self.F, self.P
		local warp = 1
		self.meetT = nil
		local lastSE, lastSP

		if self.act == "A" then
			warp = speed(list, self.t)
			local t3 = self.t
			self.t += dt * warp
			if not self.inv and self.t >= t2 and t3 < t.clash then
				self.inv = { u = 0, r = 0 }
				self.t = t2
				run(self, self.cuesA, t3, t2)
				t3 = t2
				self.cue("invite")
			end
			local inv = self.inv
			if inv and not inv.done then
				inv.u += dt
				if not inv.go and (inv.tap or inv.u >= 2.5) then
					inv.go = true
					inv.len = if inv.tap then 0.115 else 0.16
					if inv.tap then self.clk:wake(true) end
					self.cue("release", if inv.tap then 1 else 0, inv.len)
				end
				if inv.go then
					inv.r = math.min(1, inv.r + dt / inv.len)
					warp = 0.5
					self.t = t2 + (t.clash - t2) * math.min(inv.r, 0.999)
					if inv.r >= 1 then
						inv.done = true
						self.t = t.clash
					end
				else
					warp = 0.12
					self.t = t2
				end
			end
			if self.t >= t.clash and t3 < t.clash then self.t = t.clash + 0.0001 end
			if inv and inv.tap and t3 > t.clash + 0.04 then self.t += dt * warp * 0.9 end
			local t4 = self.t
			run(self, self.cuesA, if t3 == 0 then -1 else t3, t4)
			lastSE = data.sample(self.tr.E, t4)
			lastSP = data.sample(self.tr.P, t4)
			sample = data.sample(self.tr.F, t4)
			if self.inv and not self.inv.done then self:_hang(lastSP, lastSE) end
			self.vis.E = t4 > t.voice1 + 0.2
			self.vis.F = t4 > t.strike - 0.15 and t4 < t.jump + 1.1
			for _, value in ipairs(data3.hitsA) do
				if t4 < value.t then
					meet = math.max(meet, (exp(-((value.t - t4) / 0.05) ^ 2)))
				elseif t4 < value.t + (value.hold or 0) then
					meet = 1
				else
					meet = math.max(meet, (exp(-((t4 - value.t - (value.hold or 0)) / 0.06) ^ 2)))
				end
			end
			if t4 > t.clash then self.lockT = (self.lockT or 0) + dt end

			if t4 >= t.open then
				self.act, self.t = "B", 0
				self.clk.dur += math.max(0, 1 - (self.lockT or 1))
				self.cue("fight")
			end
		elseif self.act == "B" then
			local result = self.clk:step(dt)
			self.t = self.clk.t
			lastSP = data2.sample(self.cP, self.clk.phi, self.clk.rate)
			lastSE = data2.sample(self.cE, self.clk.phi, self.clk.rate)
			data2.place(lastSP, lastSE, self.mid)
			lastSP.z, lastSE.z = 54, 54
			local ease = data.ease(self.t, 0, 0.2)
			if ease < 1 then
				lastSP = data.mix(data.sample(self.tr.P, t.open), lastSP, ease)
				lastSE = data.mix(data.sample(self.tr.E, t.open), lastSE, ease)
			end
			local remainder = self.clk.phi % 1
			local v = math.floor(self.clk.phi) + 1
			if self.airN ~= v and self.clk.rate < 4.2 and (1 - remainder) / self.clk.rate < 0.2 then
				self.airN = v
				self.cue("air", v % 2 == 0 and "E" or "P", 1)
			end
			local min = math.min(remainder, 1 - remainder)
			meet = exp(-(min / 0.13) ^ 2) * ease

			local entry = data2.info[v]
			local ratio = (1 - remainder) / self.clk.rate
			if entry and entry.k >= 1.3 and ratio < 0.2 and self.stampN ~= v then
				self.stampN = v
				p:stamp("Left", ratio, 0.45)
				e:stamp("Left", ratio, 0.45)
			end
			self.lastSP, self.lastSE = table.clone(lastSP), table.clone(lastSE)
			if result then
				local entry2 = data2.info[result]
				self.hitNow = { n = result, k = entry2.k, both = entry2.both }
				if self.clk.over then
					self.act, self.t, self.cT0 = "C", 0, true
					self.hitNow.last = true
				end
			end
		else
			warp = speed(list2, self.t)
			local t3 = self.t
			self.t += dt * warp
			for _, item in ipairs(list3) do
				if item > t3 and item <= self.t then self.t = item + 0.0001 end
			end
			local t4 = self.t
			run(self, self.cuesC, if t3 == 0 then -1 else t3, t4)
			lastSE = data.sample(self.tr.CE, t4)
			lastSP = data.sample(self.tr.CP, t4)
			local ease = data.ease(t4, 0, 0.16)
			if ease < 1 and self.lastSE then
				lastSE = data.mix(self.lastSE, lastSE, ease)
				lastSP = data.mix(self.lastSP, lastSP, ease)
				meet = 1 - ease
			end
			if t4 >= c.run and t3 < c.runEnd then
				meet = math.max(meet, self:_run(lastSP, lastSE, dt, t4))
				lastSP = table.clone(self.runP)
				lastSE = table.clone(self.runE)
			elseif self.runP and t4 < c.runEnd + 0.14 then
				local ease2 = data.ease(t4, c.runEnd, c.runEnd + 0.14)
				lastSP = data.mix(self.runP, lastSP, ease2)
				lastSE = data.mix(self.runE, lastSE, ease2)
				meet = 1 - ease2
			end
			for _, child in ipairs(data3.hitsC) do
				if t4 < child.t then
					meet = math.max(meet, (exp(-((child.t - t4) / 0.055) ^ 2)))
				elseif t4 < child.t + (child.hold or 0) then
					meet = 1
				else
					meet = math.max(meet, (exp(-((t4 - child.t - (child.hold or 0)) / 0.05) ^ 2)))
				end
			end
			self.vis.F, self.vis.E = false, t4 < c.gone + 0.42

			self.flP = if t4 >= c.air2 and t4 < c.cut then data3.ROOF else 0
			self.flE = if t4 < c.air2 then 0 elseif t4 < c.final + 0.1 then data3.ROOF else -80
			self:_thrown(t4)
		end
		self.warp = warp
		self.meet = meet
		local amount = dt * warp
		local stage = self.stage
		local v = headOf(p)
		local v2 = headOf(e)
		if self.act == "A" then
			if self.t > t.strike and self.t < t.boom + 0.3 then
				v = headOf(f) or v
			end

			if self.t > t.drop - 0.2 and self.t < t.lift then v2 = self.gold.Position end
			if self.t > t.boom + 1.2 and self.t < t.drop - 0.2 or self.t > t.drop + 0.5 and self.t < t.jump + 0.75 then
				v2 = headOf(f) or v2
			end
		end

		v = v or stage * (data3.P0 + Vector3.new(0, 4.5, 0))
		v2 = v2 or stage * (data3.E0 + Vector3.new(0, 5, 0))

		local currentStage, currentStage2 = stage, stage
		if self.act == "C" and self.flE then
			currentStage = stage * newCFrame(0, self.flE, 0)
			currentStage2 = stage * newCFrame(0, self.flP, 0)
			lastSE.fy -= self.flE
			lastSP.fy -= self.flP
		end
		e:body(currentStage, lastSE, amount, v)

		if sample then
			local v3 = headOf(e)
			if self.t > t.heroDraw + 0.6 then
				v3 = headOf(p) or v3
			end

			f.reach = nil
			if self.t > t.strike - 0.2 and self.t < t.boom + 0.4 then
				local vector = e.grip + e.dir * (e.throat + 1.35)
				local w = data.ease(self.t, t.strike - 0.1, t.strike - 0.02)
					* (1 - data.ease(self.t, t.shove - 0.12, t.shove + 0.1))
				local upperTorso = e.A.cf.UpperTorso
				local w2 = data.ease(self.t, t.shove - 0.12, t.shove - 0.01)
					* (1 - data.ease(self.t, t.boom + 0.04, t.boom + 0.34))
				f.reach = {
					Right = { p = vector - Vector3.new(0, 0.12, 0), w = w },
					Left = {
						p = if self.t > t.boom
							then self.palm or vector
							else upperTorso.Position + upperTorso.LookVector * 0.72,
						w = w2,
					},
				}
				if self.t <= t.boom then self.palm = f.reach.Left.p end
			end
			f:body(stage, sample, amount, v3)
			f:finish()
			if self.t < t.drop then
				self.gold = f.sword
			elseif self.t < t.lift + 0.3 then
				self.gold = self:_drop(amount)
			end
		end
		p.free = self.gold
		p:body(currentStage2, lastSP, amount, v2)

		self.point = nil
		if meet > 0.002 then
			local cross, gap = data.cross(p, e, meet, if self.act == "B" then 0.8 else 0)
			self.point = cross
			self.gap = gap
			if meet > 0.98 and self.act ~= "B" and self.t - (self.lastPush or -9) > 0.045 and warp > 0.5 then
				self.lastPush = self.t
				self.grind = cross
			end
		end
		e:finish()
		p:finish()
		if self.act ~= "A" or self.t > t.lift - 0.06 then self.gold = p.sword end
		if self.hitC then
			local hitC = self.hitC
			self.hitC = nil
			local offset = p.F.Position - e.F.Position
			offset = newVector3(offset.X, 0, offset.Z).Unit
			local v3 = ({ 0.9, 0.55, 0.65, 0.75, 1.1, 0.7, 0.7, 0.7, 1.1, 0.8, 0.8, 1, 1.1, 0.7, 0.7, 0.7, 1.1 })[hitC]
				or 0.5
			p:hit(offset, v3 * ((hitC == 5 or hitC == 1 or hitC >= 15) and 0.4 or 1))
			e:hit(-offset, v3)
		end
		if self.hitNow then
			local hitNow = self.hitNow
			self.hitNow = nil
			p:hit(Vector3.xAxis, 0.55 * hitNow.k)
			e:hit(Vector3.new(-1, 0, 0), 0.5 * hitNow.k)
			self.cue("tap", hitNow.n, hitNow.k, self.point)
		end
		self:_cloth(amount)
		for _, v3 in ipairs({ e, f, p }) do
			if #v3.events > 0 then
				for _, event in ipairs(v3.events) do
					if self.vis[v3.name] then self.cue("foot", v3.name, event) end
				end
				table.clear(v3.events)
			end
		end
		self.time += amount
		self.camOut, self.fov = self.cam:step(dt)
	end

	function class:_run(fromP, fromE, p, t)
		local clk2 = self.clk2
		if not clk2 then
			clk2 = data2.clock(c.runEnd - c.run)
			clk2.eager, clk2.base, clk2.rate = true, 6.4, 6.4
			clk2.over = false
			self.clk2 = clk2
			self.cue("run")
			self.fromP = fromP
			self.fromE = fromE
		end
		if clk2.over then return 1 end
		clk2.base = math.max(clk2.base, 6.4)
		local result = clk2:step(p)
		local v = 40 + clk2.phi
		local sample = data2.sample(self.cP, v, clk2.rate)
		local sample2 = data2.sample(self.cE, v, clk2.rate)
		data2.place(sample, sample2, 0)
		local clamped = clamp((t - c.run) / (c.runEnd - c.run), 0, 1)
		local sum = data3.RUN0
			+ (data3.RUN1 - data3.RUN0) * (clamped * clamped * (3 - clamped * 2) * 0.5 + clamped * 0.5)
		for _, v2 in ipairs({ sample, sample2 }) do
			v2.z = sum - v2.x
			v2.x = data3.RX
			v2.yw += 90
			v2.fy = data3.ROOF
		end
		sample2.gl = 1

		local angle = (t - c.run) * 2.3 * 2 * math.pi
		local ar = 1 - data.ease(t, c.runEnd - 0.1, c.runEnd)
		local function leg(angle): (number, number)
			local sin2 = sin(angle)
			return sin2 * 48 + 14, -26 - math.max(0, math.cos(angle + 0.35)) * 52 - math.max(0, sin2) * 10
		end
		local v2, v3 = leg(angle)
		local v4, v5 = leg(angle + math.pi)
		sample.ar = ar
		sample.al = { v2, v3, v4, v5, 0, 0 }
		sample.y = math.abs(sin(angle)) * 0.12 + -0.34
		sample.tl = { sample.tl[1] + 8, sample.tl[2] }

		local ease = data.ease(t, c.run, c.run + 0.16)
		local runP = if ease < 1 then data.mix(self.fromP, sample, ease) else sample
		local runE = if ease < 1 then data.mix(self.fromE, sample2, ease) else sample2
		self.runP = runP
		self.runE = runE
		if result then
			local entry = data2.info[(40 + result - 1) % #data2.info + 1]
			self.hitNow = { n = 40 + result, k = entry.k * 1.1, both = entry.both }
		end
		local remainder = clk2.phi % 1
		if clk2.over then self.cue("runEnd") end
		return exp(-(math.min(remainder, 1 - remainder) / 0.13) ^ 2) * ease
	end

	function class:_thrown(t)
		if t < c.final + 0.02 or t > c.back + 0.1 then
			self.E.free = nil
			self.loose = nil
		else
			local e = self.E
			local loose = self.loose
			if not loose then
				loose = { cf = e.sword }
				self.loose = loose
			end
			local position = loose.cf.Position + Vector3.new(9, 11, 46)
			local cframe = CFrame.fromAxisAngle(Vector3.new(1, 0.25, 0).Unit, 13 * (t - c.final - 0.02))
			if t < c.call then
				local clamped = clamp((t - c.final - 0.02) / (c.call - c.final - 0.02), 0, 1)
				local alpha = 1 - (1 - clamped) ^ 2.2
				e.free = cframe * loose.cf.Rotation
					+ (loose.cf.Position:Lerp(position, alpha) + newVector3(0, sin(clamped * math.pi) * 5, 0))
			else
				local clamped = clamp((t - c.call) / (c.back - c.call), 0, 1)
				local v = e.A.cf.RightHand and e.A:GripPoint("Right") or e.grip
				local cframe2 = CFrame.fromMatrix(Vector3.zero, Vector3.xAxis, Vector3.yAxis)
				e.free = (cframe * loose.cf.Rotation):Lerp(cframe2, clamped ^ 3)
					+ (position:Lerp(v, clamped ^ 2.1) + newVector3(0, sin(clamped * math.pi) * 3, 0))
			end
		end
	end
	function class:push(key, value, p)
		self[key]:hit(value, p)
	end

	function class:_cloth(amount)
		local cloth, e = self.cloth, self.E
		local upperTorso = e.A.cf.UpperTorso
		local lastV = e.lastV or Vector3.zero
		local localVector = upperTorso:VectorToObjectSpace(lastV)
		local utY = self.utY or upperTorso.LookVector
		local v = if amount > 0 then utY:Cross(upperTorso.LookVector).Y / amount else 0
		self.utY = upperTorso.LookVector
		local upperTorsoLocalVector = upperTorso:VectorToObjectSpace(Vector3.yAxis)

		local v2 = math.atan2(-upperTorsoLocalVector.Z, upperTorsoLocalVector.Y)

		local v3
		if self.meet and self.meet > 0.98 and self.act ~= "B" then
			v3 = sin(self.time * 9) * 0.1 + 0.34 + sin(self.time * 23) * 0.06
		else
			v3 = 0
		end
		local clamped = clamp(
			math.max(v2, -0.12)
				+ 0.08
				+ v3
				+ clamp(-localVector.Z, 0, 80) * 0.028
				+ math.abs(v) * 0.05
				+ sin(self.time * 2.1) * 0.03,
			-0.05,
			1.75
		)
		local x = clamp(
			math.atan2(upperTorsoLocalVector.X, upperTorsoLocalVector.Y) * 0.8
				- localVector.X * 0.02
				- v * 0.045
				+ sin(self.time * 1.3) * 0.03,
			-0.7,
			0.7
		)
		local count = math.max(1, math.ceil(amount * 120))
		local ratio = amount / count
		for _ = 1, count do
			cloth.v += (clamped - cloth.x) * 110 * ratio - cloth.v * 9 * ratio
			cloth.x += cloth.v * ratio
			cloth.rv += (x - cloth.r) * 90 * ratio - cloth.rv * 8 * ratio
			cloth.r += cloth.rv * ratio
		end
		if cloth.x < -0.04 then cloth.x, cloth.v = -0.04, math.max(0, cloth.v) end
	end
	return class
end