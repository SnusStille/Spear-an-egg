return function(p)
	local self = setmetatable({}, { __index = p })
	self.__index = self

	function self.new(p2)
		local self2 = setmetatable(p.new(41.8 - (p2.from or 0)), self)
		self2.o = p2
		return self2
	end
	local function to(state, to2, p: number)
		state.to = to2
		state.rate = math.abs(to2 - state.v) / math.max(p, 0.001)
	end
	function self:begin()
		self.on = true
		if (self.o.from or 0) < 0 then
			self.wait = -self.o.from
		else
			self.a.s.TimePosition = self.o.from or 0
			self.a.s:Play()
		end
		local a, level = self.a, self.o.level or 0.46
		a.to = level
		a.rate = math.abs(level - a.v) / 0.8
	end
	function self:step(dt, p2)
		if self.wait and self.wait <= p2 then
			self.a.s.TimePosition = p2 - self.wait
			self.a.s:Play()
			self.wait = nil
		end
		return p.step(self, dt, p2)
	end

	function self:say(p)
		self.duckT = 0.42
		self.soft = true
		self.duckEnd = (self.now or 0) + p + 0.15
	end
	local functions = {
		clash = function(state)
			state.at = state.now
			state.a.v, state.a.to = 0, 0
			state.a.s:Stop()
			state.b.s.TimePosition = 64.6
			if not state.b.s.IsPlaying then state.b.s:Play() end
			state.bOn = true
			state.b.v = 1.1
			local b = state.b
			b.to = 1
			b.rate = math.abs(1 - b.v) / 1.2
		end,
	}
	function functions.lunge(p)
		local a = p.a
		a.to = 0.52
		a.rate = math.abs(0.52 - a.v) / 0.3
	end

	function functions.calm(self)
		self.bDarkT = 0.62
		local b = self.b
		b.to = 0.5
		b.rate = math.abs(0.5 - b.v) / 1.2
	end
	function functions.shut(self)
		self.bDarkT = 0.95
		local b = self.b
		b.to = 0
		b.rate = math.abs(0 - b.v) / 1.4
	end

	function functions.quiet(self)
		self.a.s:Stop()
		self.a.s.TimePosition = 0
		self.a.v = 0
		self.a.s:Play()
		self.lost = true
		local a = self.a
		a.to = 0.6
		a.rate = math.abs(0.6 - a.v) / 1.5
	end
	function functions.wall(self, value: number?)
		self.a.s:Stop()
		self.a.s.TimePosition = 20.8
		self.a.v = value or 0.5
		self.a.s:Play()
		self.lost = true
		local a, to2 = self.a, value or 0.5
		a.to = to2
		a.rate = math.abs(to2 - a.v) / 0.3
	end
	function functions.lower(p, value: number?)
		local a, to2 = p.a, value or 0.3
		a.to = to2
		a.rate = math.abs(to2 - a.v) / 1.6
	end
	function functions.blast(data)
		if data.o.loud and data.a.s.IsPlaying then
			local a, loud = data.a, data.o.loud
			a.to = loud
			a.rate = math.abs(loud - a.v) / 0.25
		end

		if data.bOn then
			data.b.v = 1.12
			to(data.b, 1, 1)
		end
	end
	function functions.still(p, value: number?)
		to(p.a, 0, value or 1)
		to(p.b, 0, value or 1)
	end
	function self:cue(key, p, p2)
		local fn = functions[key]
		if fn and self.on then fn(self, p, p2) end
	end
	function self:hold() end
	return self
end