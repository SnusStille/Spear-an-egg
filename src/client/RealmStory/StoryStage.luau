return function(data, data2, _)
	local class = {}
	class.__index = class
	local newVector3, newCFrame = Vector3.new, CFrame.new
	local clamp, exp = math.clamp, math.exp
	local rad = math.rad
	local cframe = newCFrame(0, -400, 0)
	local function headOf(p)
		return p.A.cf.Head and p.A.cf.Head.Position
	end
	local function chest(p)
		return p.A.cf.UpperTorso and p.A.cf.UpperTorso.Position
	end
	class.headOf = headOf
	class.chest = chest

	local class2 = {}
	class2.__index = class2
	local function lerp(a, b, t)
		return a + (b - a) * t
	end
	function class2.new(p)
		return setmetatable({ m = p, P = nil, E = nil, F = nil, kick = 0, t = 0, sh = 0 }, class2)
	end
	function class2:shake(p: number)
		self.sh = math.min(1.6, math.max(self.sh, p))
	end
	function class2:punch(kick)
		self.kick = kick
	end
	function class2:step(dt)
		local m = self.m
		self.t += dt
		local function follow(key, p, p2)
			if not p then return end
			local entry = self[key]
			if not entry or (entry - p).Magnitude > 40 then
				self[key] = p
			else
				self[key] = entry + (p - entry) * (1 - exp(-dt * p2))
			end
		end
		follow("P", chest(m.P), 14)
		follow("E", chest(m.E), 14)
		if m.vis.F then
			follow("F", chest(m.F), 14)
		end
		local shots = m.scene.shots
		local t = m.t
		local i = 1
		while shots[i + 1] and t >= shots[i + 1][1] do
			i += 1
		end
		local shot = shots[i]
		if i ~= self.i then
			self.from = if shot.blend and shot.blend > 0 then self.last else nil
			self.fu = 0
			self.i = i
			self.u0 = m.real
		end

		local difference = m.real - (self.u0 or m.real)
		local vector, v, v2, v3 = shot[2](t, difference, m, self)
		v3 = v3 or 0
		if self.from then
			self.fu += dt
			local smoothed = data.smooth(self.fu / shot.blend)
			local from = self.from
			if smoothed < 1 then
				vector = from[1]:Lerp(vector, smoothed)
				v = from[2]:Lerp(v, smoothed)
				v2 = lerp(from[3], v2, smoothed)
				v3 = lerp(from[4], v3, smoothed)
			else
				self.from = nil
			end
		end
		if not self.from then self.last = { vector, v, v2, v3 } end
		local aspect = m.aspect
		if shot.wide then
			v2 = math.max(v2, math.deg(math.atan(shot.wide / 2 / (v - vector).Magnitude / aspect) * 2))
		end
		if aspect < 1.3 then v2 = math.min(92, v2 * (1 + 0.45 * (1.3 - aspect))) end
		self.sh *= exp(-dt * 6.5)
		self.kick *= exp(-dt * 10)
		local t2, noise = self.t, math.noise
		local product = self.sh * (m.calm or 1)
		local sum = noise(t2 * 0.55, 1.7) * 0.16 + noise(t2 * 17, 9.1) * 0.62 * product
		local sum2 = noise(t2 * 0.5, 5.2) * 0.13 + noise(t2 * 19, 3.3) * 0.62 * product
		local sum3 = noise(t2 * 0.4, 8.8) * 0.7 + noise(t2 * 15, 6.6) * 5.2 * product
		local look = data.look(v - vector)
		local v4 = math.min(12, (v - vector).Magnitude) / 12
		vector = vector + look.RightVector * sum * (v4 * 0.6 + 0.4) + look.UpVector * sum2 * (v4 * 0.6 + 0.4)
		local y = m.stage.Position.Y + 0.55
		if y > vector.Y then vector = newVector3(vector.X, y, vector.Z) end
		local look2 = data.look(v - vector)
		return look2 * CFrame.Angles(0, 0, rad(v3 + sum3)) + vector, v2 - self.kick * v2
	end

	function class.new(data3)
		local scene = data3.scene
		local self = setmetatable({}, class)
		local stage = scene.stage or newCFrame(0, 8, 0)
		self.scene = scene
		self.stage = stage
		self.story = true
		self.E = data.fighter(data3.E, { k = scene.kE or 0.62, s = scene.sE or 1.27, name = "E" })
		self.F = data.fighter(data3.F, { k = scene.kF or 0.493, s = scene.sF or 1, name = "F" })
		self.P = data.fighter(data3.P, { k = 0.493, s = 1, name = "P" })
		self.E.back = { 1.3, 1.25, 0.95, 54 }
		self.F.back = { 1.25, 1.2, 0.86, 54 }
		self.P.back = { 1.25, 1.2, 0.86, 54 }
		self.tr = { E = data.compile(scene.E), P = data.compile(scene.P), F = scene.F and data.compile(scene.F) or nil }
		self.cP, self.cE = data2.build(56)
		self.clk = data2.clock(1)
		self.cue = data3.cue or function() end
		self.act, self.t, self.real, self.time = "S", 0, 0, 0
		self.aspect = data3.aspect or 16 / 9
		self.vis = { E = false, F = false, P = true, swE = false, swG = false }
		for k, v in pairs(scene.vis or {}) do
			self.vis[k] = v
		end
		self.gold = cframe
		self.fired = {}
		self.gi, self.gate = 1, nil
		self.marks = {}
		for _, hit in ipairs(scene.hits or {}) do
			table.insert(self.marks, hit.t)
		end
		for _, gate in ipairs(scene.gates or {}) do
			table.insert(self.marks, gate.t)
			if gate.t1 then table.insert(self.marks, gate.t1) end
		end
		self.cam = class2.new(self)
		self.cloth = { x = 0.1, v = 0, r = 0, rv = 0 }
		self.score = { perfect = 0, good = 0 }
		return self
	end

	function class:tap()
		local gate = self.gate
		if not gate then return false end
		if gate.kind == "tap" then return gate.clk:tap() end
		if gate.age > 0.1 then gate.tap = true end
		return true
	end
	function class:press(down)
		self.down = down
	end

	function class:wants()
		local gate = self.gate
		return gate and (gate.kind ~= "time" or gate.age > 0.4) and gate.age > 0.3
	end

	local function speed(warp, t)
		local v = 1
		for _, option in ipairs(warp or {}) do
			if not (t >= option[1] - 1e-6) then
				break
			end
			v = option[2]
		end
		return v
	end
	local function run(state, t, t2)
		for _, cue in ipairs(state.scene.cues) do
			if cue[1] > t - 1e-9 and cue[1] <= t2 and not state.fired[cue] then
				state.fired[cue] = true
				if cue[2] == "vis" then
					state.vis[cue[3]] = cue[4]
					state.cue("vis", cue[3], cue[4])
				else
					if cue[2] == "hit" then state.hitC = cue[3] end
					state.cue(cue[2], cue[3], cue[4], cue[5])
				end
			end
		end
	end
	function class:_open(def)
		local gate = { kind = def.kind, def = def, age = 0, f = 0, u = 0 }
		if def.kind == "tap" then
			gate.clk = data2.clock(def.dur)
			self.clk = gate.clk
			self.airN, self.stampN = nil, nil
			gate.clk:wake(false)
		end
		self.gate = gate
		self.cue("gate", def.kind, def)
	end
	function class:_close(p)
		local gate = self.gate
		self.gate = nil
		self.gi += 1
		self.cue("gateEnd", gate.kind, p, gate.def)
	end

	function class:step(dt)
		self.real += dt
		local scene, e, f, p = self.scene, self.E, self.F, self.P
		local gate = scene.gates and scene.gates[self.gi]
		if gate and not self.gate and self.t >= gate.t - 1e-6 then self:_open(gate) end
		local gate2 = self.gate
		local sample
		local meet, warp = 0, 1
		local isTap = gate2 and gate2.kind == "tap"
		if gate2 then gate2.age += dt end

		local sample2, sample3

		if isTap then
			local clk = gate2.clk
			local result = clk:step(dt)
			sample3 = data2.sample(self.cP, clk.phi, clk.rate)
			sample2 = data2.sample(self.cE, clk.phi, clk.rate)
			data2.place(sample3, sample2, gate2.def.mid or 0, gate2.def.gap)
			sample3.z, sample2.z = gate2.def.z or 0, gate2.def.z or 0
			if gate2.def.push then
				local product = gate2.def.push * data.smooth(clk.t / gate2.def.dur)
				sample3.x += product
				sample2.x += product
			end
			local ease = data.ease(clk.t, 0, 0.2)
			if ease < 1 then
				sample3 = data.mix(data.sample(self.tr.P, gate2.def.t), sample3, ease)
				sample2 = data.mix(data.sample(self.tr.E, gate2.def.t), sample2, ease)
			end
			local remainder = clk.phi % 1
			local v = math.floor(clk.phi) + 1
			if self.airN ~= v and clk.rate < 4.2 and (1 - remainder) / clk.rate < 0.2 then
				self.airN = v
				self.cue("air", v % 2 == 0 and "E" or "P", 1)
			end
			local min = math.min(remainder, 1 - remainder)
			meet = exp(-(min / 0.13) ^ 2) * ease
			local entry = data2.info[v]
			local ratio = (1 - remainder) / clk.rate
			if entry and entry.k >= 1.3 and ratio < 0.2 and self.stampN ~= v then
				self.stampN = v
				p:stamp("Left", ratio, 0.45)
				e:stamp("Left", ratio, 0.45)
			end
			self.lastP, self.lastE = table.clone(sample3), table.clone(sample2)
			if result then
				local entry2 = data2.info[result]
				self.hitNow = { n = result, k = entry2.k }
				if clk.over then
					self.t0 = gate2.def.t
					self.mixed = 0
					self:_close()
				end
			end
		else
			local t = self.t
			warp = speed(scene.warp, t)
			if gate2 then
				if gate2.kind == "hold" then
					local flag = not (self.down or gate2.tap)
					if gate2.tap then
						gate2.tap = nil
						gate2.f += 0.075
					end
					gate2.rest = if flag then (gate2.rest or 0) + dt else 0
					gate2.f = math.min(
						1,
						gate2.f
							+ dt * (if not flag then 1 / (gate2.def.need or 1.9) else gate2.rest > 2.2 and 0.6 or 0.07)
					)
					gate2.u = gate2.f
					local sum = gate2.def.t + (gate2.def.t1 - gate2.def.t) * gate2.f
					warp = clamp((sum - t) / math.max(dt, 0.0001), 0, 1.5)
				elseif gate2.kind == "time" then
					warp = gate2.def.slow or 0.45
					gate2.u = clamp((t - gate2.def.t) / (gate2.def.t1 - gate2.def.t), 0, 1)
					if gate2.tap and not gate2.q and gate2.u > 0.3 then
						gate2.q = gate2.u > 0.74 and "PERFECT!" or "GOOD!"
						local score = self.score
						local key = gate2.u > 0.74 and "perfect" or "good"
						score[key] += 1
						self.cue("judge", gate2.q)
					end
					gate2.tap = nil
				elseif gate2.kind == "throw" then
					warp = 0.05
					gate2.u = clamp(gate2.age / 2.8, 0, 1)
					if gate2.tap and gate2.age > 0.2 or gate2.age > 2.8 then
						self:_close(gate2.tap and "GOOD!" or nil)
						self.cue("throw", if gate2.tap then 1 else 0)
						gate2 = nil
						warp = 1
					end
				end
			end
			self.t += dt * warp
			for _, t2 in ipairs(self.marks) do
				if t < t2 - 1e-6 and t2 <= self.t then
					self.t = t2
					break
				end
			end

			if gate2 and gate2.def.t1 and self.t >= gate2.def.t1 - 1e-6 then
				self:_close(gate2.q)
			end
			if self.t == t and not self.gate then self.t += 0.0001 end
			local t2 = self.t
			run(self, if t == 0 then -1 else t, t2)
			sample2 = data.sample(self.tr.E, t2)
			sample3 = data.sample(self.tr.P, t2)
			if self.mixed and self.lastP then
				self.mixed += dt * warp
				local ease = data.ease(self.mixed, 0, 0.18)
				if ease < 1 then
					sample2 = data.mix(self.lastE, sample2, ease)
					sample3 = data.mix(self.lastP, sample3, ease)
					meet = 1 - ease
				else
					self.mixed = nil
				end
			end
			for _, hit in ipairs(scene.hits or {}) do
				if t2 < hit.t then
					meet = math.max(meet, (exp(-((hit.t - t2) / 0.055) ^ 2)))
				elseif t2 < hit.t + (hit.hold or 0) then
					meet = 1
				else
					meet = math.max(meet, (exp(-((t2 - hit.t - (hit.hold or 0)) / 0.05) ^ 2)))
				end
			end
		end
		if self.tr.F and self.vis.F then sample = data.sample(self.tr.F, self.t) end
		self.warp = warp
		self.meet = meet
		local product = dt * warp

		local max = math.max(product, if gate2 and gate2.kind ~= "tap" then dt * 0.35 else 0)
		local stage = self.stage
		local v = headOf(p)
		local v2 = headOf(e)
		if scene.look then
			local look, v3 = scene.look(self, self.t)
			v = look or v
			v2 = v3 or v2
		end
		local v3 = v or stage * Vector3.new(20, 5, 0)
		local v4 = v2 or stage * Vector3.new(-20, 5, 0)
		e.free = if scene.bareE then cframe else self.looseE
		e:body(stage, sample2, max, v3)
		if sample then
			f.free = cframe
			f:body(stage, sample, max, if scene.lookF then scene.lookF(self, self.t) else headOf(p))
			f:finish()
		end
		p.free = if self.vis.swG then self.gold else cframe
		p:body(stage, sample3, max, v4)
		self.point = nil
		if meet > 0.002 and not scene.bareE then
			local cross, gap = data.cross(p, e, meet, if isTap then 0.8 else 0)
			self.point = cross
			self.gap = gap
			if meet > 0.98 and not isTap and self.time - (self.lastPush or -9) > 0.045 then
				self.lastPush = self.time
				self.grind = cross
			end
		end
		e:finish()
		p:finish()
		self.gold = if scene.goldF then f.sword or cframe else p.sword
		if self.hitC then
			local hitC = self.hitC
			self.hitC = nil
			local offset = p.F.Position - e.F.Position
			offset = newVector3(offset.X, 0, offset.Z)
			local unit = if offset.Magnitude > 0.1 then offset.Unit else Vector3.xAxis
			local v5 = ({ 0.9, 0.55, 0.65, 0.75, 1.1, 0.7, 0.7, 0.7, 1.1, 0.8, 0.8, 1, 1.1, 0.7, 0.7, 0.7, 1.1 })[hitC]
				or 0.5
			p:hit(unit, v5 * 0.7)
			e:hit(-unit, v5)
		end
		if self.hitNow then
			local hitNow = self.hitNow
			self.hitNow = nil
			local offset = p.F.Position - e.F.Position
			offset = newVector3(offset.X, 0, offset.Z).Unit
			p:hit(offset, 0.55 * hitNow.k)
			e:hit(-offset, 0.5 * hitNow.k)
			self.cue("tap", hitNow.n, hitNow.k, self.point)
		end
		self:_cloth(max)
		for _, v5 in ipairs({ e, f, p }) do
			if #v5.events > 0 then
				for _, event in ipairs(v5.events) do
					if self.vis[v5.name] then self.cue("foot", v5.name, event) end
				end
				table.clear(v5.events)
			end
		end
		self.time += product
		self.camOut, self.fov = self.cam:step(dt)
		if self.t >= scene.dur and not self.finished then
			self.finished = true
			self.cue("done")
		end
	end
	class._cloth = nil
	return class
end