return function(p)
	local v = {}

	v.beats = {
		{ 10, 0, k = 1.1 },
		{ 165, 180, k = 1 },
		{ 35, 15, k = 1, px = -0.5 },
		{ 80, 60, k = 1.3, px = 0.9 },
		{ 155, 170, k = 1 },
		{ -30, 5, k = 1.1, px = -0.9 },
		{ 185, 150, k = 1 },
		{ 95, 85, k = 1.7, px = -1.1 },
		{ 25, 45, k = 1 },
		{ 170, 190, k = 1.1, px = 0.8 },
		{ 15, -25, k = 1 },
		{ 135, 145, k = 1.2, px = 0.6 },
		{ 55, 20, k = 1 },
		{ 180, 200, k = 1.1, px = -0.7 },
		{ 0, 30, k = 1 },
		{ 85, 95, k = 1.7, px = 1.2 },
		{ 150, 165, k = 1 },
		{ -30, 0, k = 1.1, px = -0.8 },
		{ 160, 135, k = 1 },
		{ 45, 60, k = 1.3, px = -0.7 },
		{ 195, 180, k = 1 },
		{ 15, -20, k = 1.1, px = 0.9 },
		{ 145, 165, k = 1 },
		{ 90, 100, k = 1.8, px = -0.9 },
	}
	local list = { 38, 31, 42, 34, 30, 40, 35 }
	local list2 = { 0.05, 0.3, -0.2, 0.15, 0.35, -0.25, 0 }
	v.gap = 11.3

	local list3 = { -0.55, -0.98, 10, 0.6, 0.86, -40 }
	local list4 = { -0.6, -1.02, 10, 0.66, 0.9, -40 }

	local function reach(r, p, degrees)
		local minValue, sum, entry
		for _, v in ipairs({ { degrees, 1 }, { degrees + 180, -1 } }) do
			local v2 = (v[1] - r + 180) % 360 - 180
			local sum2 = math.abs(v2) + (v[2] ~= p and 45 or 0)
			if not minValue or sum2 < minValue then
				minValue = sum2
				sum = r + v2
				entry = v[2]
			end
		end
		return sum, entry
	end

	function v.build(count)
		local len = #v.beats
		local info = {}
		local compiles = ({})
		local push = 0
		for i = 1, count do
			local beat = v.beats[(i - 1) % len + 1]
			push = push * 0.6 + (beat.px or 0)
			info[i] = { k = beat.k or 1, push = push, both = (beat.k or 1) >= 1.6 }
		end
		for i = 1, 2 do
			local flag = i == 1
			local list5 = {}
			local r, lastValue, v2, v3 = 40, 1, 105, 0
			table.insert(list5, {
				t = 0,
				a = 105,
				r = 40,
				ev = 0,
				y = -0.5,
				st = if flag then list3 else list4,
				tl = { 2, 0 },
				x = 0,
				yw = if flag then 90 else -90,
				sp = 0,
				h = { 0, 0.05, 0.1 },
				sw = { -0.2, 0 },
				w = { 0, 0, 0 },
				g = 1,
				bf = 1,
				sy = 1,
				e = "soft",
			})
			for j = 1, count do
				local beat = v.beats[(j - 1) % len + 1]
				local k = info[j].k
				local degrees = if flag then beat[1] else beat[2]
				local r2, v4 = reach(r, lastValue, degrees)
				local flag2 = v4 ~= lastValue
				local cos = math.cos(math.rad(degrees))
				local sin = math.sin(math.rad(degrees))
				local product = (100 + 12 * k) * v4
				local product2 = (math.abs(cos) * -17 + (24 + 10 * k) * sin) * v4
				local ev = (list[j * 5 % #list + 1] + (flag and 0 or 8)) * math.abs(cos)
				local difference = list2[j * 3 % #list2 + 1] - math.max(0, sin) * 0.12 - (flag and 0 or 0.34)
				if j > 1 then
					table.insert(list5, {
						t = j - 0.9,
						a = v2 + (13 + 4 * k) * lastValue,
						r = r,
						h = { 0, v3 + 0.08, 0.02 },
						sw = { 0.02, 0 },
						e = "soft",
					})
				end

				table.insert(list5, { t = j - 0.62, ev = if flag2 then (if flag then 24 else -4) else 8 })
				table.insert(list5, {
					t = j - 0.48,
					a = product,
					r = r + (r2 - r) * 0.9,
					h = { 0, 0.12 - math.abs(cos) * 0.1, 0.3 },
					sw = { -0.42, cos * 0.12 },
					y = -0.24,
					tl = { -2 - 2 * k, 0 },
					w = { math.max(0, sin) * 5, cos * -8, 0 },
					e = "soft",
					E = { a = "stop" },
				})
				table.insert(list5, { t = j - 0.32, r = r2, ev = 2 })

				table.insert(list5, { t = j - 0.2, sw = { 0.24, 0 }, y = -0.36 })
				table.insert(list5, { t = j - 0.12, x = info[j].push })
				table.insert(list5, {
					t = j,
					a = product2,
					r = r2,
					ev = ev,
					h = { 0, difference, if flag then -0.3 else 0.08 },
					sw = { if flag then 0.36 + 0.08 * k else 0.2 + 0.06 * k, 0 },
					y = -0.42 - 0.07 * k,
					tl = { 9 + 2.5 * k, 0 },
					w = { math.max(0, sin) * -7 - 2, cos * 17, 0 },
					E = { a = { 1.9, 1.5 }, h = { 1.6, 1.2 }, sw = { 0.6, 1.2 } },
				})
				r = r2
				lastValue = v4
				v2 = product2
				v3 = difference
			end
			compiles[i] = p.compile(list5)
		end
		v.info = info
		return compiles[1], compiles[2]
	end

	function v.sample(p2, p3, y)
		local sample = p.sample(p2, p3, 2.2 + 0.25 * (y - v.BASE))
		local remaining = 1 - math.clamp((y - 3) / 3, 0, 1) * 0.16
		sample.a *= remaining
		sample.aH *= remaining
		sample.aC *= remaining
		return sample
	end

	function v.place(self, p, p2, p3)
		p3 = p3 or v.gap
		self.x += p2 + p3 * 0.47
		p.x += p2 - p3 * 0.53
	end

	local class = {}
	class.__index = class
	v.BASE, v.QUICK, v.TOP = 2.7, 3.5, 7.3

	local function biteAt(x): number
		local min = math.min(x, 1 - x)
		return 1 - math.exp(-(min / 0.055) ^ 2) * 0.72
	end
	local list5 = { [0] = 0 }
	for i = 1, 200 do
		list5[i] = list5[i - 1] + 0.005 / biteAt((i - 0.5) * 0.005)
	end
	local function cost(x)
		local rounded = math.floor(x)
		local v = (x - rounded) * 200
		local rounded2 = math.floor(v)
		return rounded * list5[200]
			+ list5[rounded2]
			+ ((list5[rounded2 + 1] or list5[200]) - list5[rounded2]) * (v - rounded2)
	end
	local function uncost(x)
		local rounded = math.floor(x / list5[200])
		local difference = x - rounded * list5[200]
		local v = 0
		local v2 = 200
		while v2 - v > 1 do
			local v3 = (v + v2) // 2
			if difference >= list5[v3] then
				v = v3
			else
				v2 = v3
			end
		end
		return rounded + (v + (difference - list5[v]) / (list5[v2] - list5[v])) / 200
	end
	function v.clock(dur)
		return setmetatable({
			t = 0,
			dur = dur,
			phi = 0.42,
			rate = v.BASE,
			base = v.BASE,
			taps = {},
			want = v.BASE,
			hits = 0,
			bank = 0,
			over = false,
			hold = 0,
		}, class)
	end
	function class:wake(flag)
		self.eager = true
		if flag then self.base, self.rate = v.QUICK, v.QUICK - 0.2 end
	end
	function class:tap(): boolean
		if self.over then return false end
		self.eager = true
		local tap = self.taps[#self.taps]
		if tap and self.t - tap < 1 / 14 then return false end
		table.insert(self.taps, self.t)
		if #self.taps > 8 then table.remove(self.taps, 1) end
		if self.bank >= 2 then return false end
		self.bank += 1
		return true
	end
	function class:step(dt)
		local count = 0
		for _, tap in ipairs(self.taps) do
			if self.t - tap < 0.7 then count += 1 end
		end

		self.base += ((if self.eager then v.QUICK else v.BASE) - self.base) * (1 - math.exp(-dt * 7))
		local v2 = math.min(v.TOP, self.base + count / 0.7 * 0.55)
		if self.bank > 0 then v2 = math.max(v2, math.min(v.TOP, self.base + 1 * self.bank)) end
		local difference = self.dur - self.t
		local cost2 = cost(self.phi)
		if difference < 1.3 then
			if difference > 0.5 or not self.last then
				self.last = math.max(
					math.floor(self.phi) + 1,
					uncost(cost2 + self.rate * 1.075 * difference) // 1
						+ (uncost(cost2 + self.rate * 1.075 * difference) % 1 > 0.5 and 1 or 0)
				)
			end

			local rate = math.clamp((cost(self.last) - cost2) / (math.max(difference, 0.001) * 1.075), 1.2, 8.4)
			self.rate += (rate - self.rate) * (1 - math.exp(-dt * (difference > 0.5 and 9 or 30)))
			if difference <= 0.35 then self.rate = rate end
		else
			self.rate += (v2 - self.rate) * (1 - math.exp(-dt * 9))
		end
		self.t += dt

		local phi = self.phi
		local hits = math.floor(phi) + 1
		self.phi = uncost(cost2 + dt * self.rate * 1.075)
		if difference < 1.3 and self.t >= self.dur - 1e-6 then
			self.phi = math.max(self.phi, self.last)
		end
		local v3
		if self.phi >= hits - 1e-6 then
			v3 = hits
			self.phi = math.max(self.phi, hits)
			self.hits = hits
			self.bank = math.max(0, self.bank - 1)
			if self.t >= self.dur - 1e-6 then self.over = true end
		end
		return v3
	end
	return v
end