return function(data, data2)
	local class = {}
	class.__index = class
	local newVector3 = Vector3.new
	local t, c = data2.T, data2.C
	local ease, _seg, smooth = data.ease, data.seg, data.smooth
	local sin, cos, rad = math.sin, math.cos, math.rad
	local exp = math.exp

	local function W(x, p, z): Vector3
		return newVector3(x, 8 + p, z)
	end
	local function lerp(a, b, t)
		return a + (b - a) * t
	end
	local function polar(vector, degrees, p, y)
		return vector + newVector3(sin((rad(degrees))) * p, y, cos((rad(degrees))) * p)
	end

	local list = {
		{
			0,
			function(_, p)
				return W(101.2 - 0.9 * p, 3.6 + 0.7 * p, 57.4 + 0.5 * p), W(62, 12 + 2.2 * p, 33), 62 - 2 * p, 0
			end,
		},
		{
			t.voice1 + 0.22,
			function(_, p, p2)
				local head = p2.headOf(p2.P)
				return W(85.2 + 0.5 * p, 2.6, 46.4 + 0.3 * p), head + Vector3.new(0.1, -0.35, 0), 40 - 3 * p, -3
			end,
		},
		{
			t.voice1 + 1.6,
			function(_, p, p2)
				local t = ease(p, 0.1, 0.34)
				local head = p2.headOf(p2.E)
				return
					Vector3.new(89.5, 13.4, 51),
					head + newVector3(0, -1.6 - 2.2 * (1 - t), 0),
					lerp(58, 17, t) - 1.6 * p,
					0
			end,
		},
		{
			t.reach - 0.88,
			function(_, p, p2)
				local chest = p2.chest(p2.E)
				return W(59.4 - 0.8 * p, 24.4 + 0.15 * p, 12.2 - 0.6 * p), chest + Vector3.new(0, 0.75, 0), 46, 0
			end,
		},
		{
			t.draw - 0.1,
			function(_, p, p2)
				local chest = p2.chest(p2.E)
				local degrees = 50 - 17 * p
				return
					polar(chest, degrees, 14.6 - 0.6 * p, -3.3),
					chest + newVector3(0, 1.5 + 1.8 * ease(p, 0.2, 0.9), 0),
					56,
					0
			end,
		},
		{
			t.slash - 0.22,
			function(_, p, p2)
				local chest = p2.chest(p2.E)
				return polar(chest, 8 + 8 * p, 12.8 + 1.2 * p, -2.6), chest + Vector3.new(0, -0.1, 0), 58, -2
			end,
		},
		{
			t.wake + 0.62,
			function(_, p, p2)
				local head = p2.E.A.cf.Head
				return
					head.Position + head.LookVector * (4.6 - 0.7 * p) + head.RightVector * 1.1 + Vector3.new(0, -0.35, 0),
					head.Position + head.RightVector * 0.12,
					30 - 3 * p,
					3
			end,
		},
		{
			t.launch - 0.06,
			function(_, _, p)
				local chest = p.chest(p.E)
				return Vector3.new(80.6, 9.5, 38.8), chest + Vector3.new(0, 0.6, 0), 66, 0
			end,
		},
		{
			t.land + 0.1,
			function(p, p2, p3)
				local chest = p3.chest(p3.E)
				return
					W(75.6 + 0.6 * p2, 2.4, 55.6),
					chest:Lerp(Vector3.new(89.6, 12.4, 49), if p > t.strike - 0.2 then 0.75 else 0.5),
					58,
					-3
			end,
		},
		{
			t.strike + 0.1,
			function(_, p, p2)
				local position = p2.F.A.cf.RightHand.Position
				local degrees = -46 + 9 * p
				return polar(position, degrees, 8.2 - 0.6 * p, -0.9), position + Vector3.new(0.2, -0.35, 0), 46, 0
			end,
		},
		{
			t.strike + 0.86,
			function(_, p, data)
				local position = data.F.A.cf.RightHand.Position
				local vector = data.chest(data.F):Lerp(data.chest(data.E), 0.42)
				return
					polar(vector, 9 - 13 * p, 11.2 - 1.1 * p, -1.3),
					vector:Lerp(position, 0.35) + Vector3.new(0, 0.55, 0),
					47,
					0
			end,
		},
		{
			t.shove - 0.3,
			function(p, p2, data)
				local chest = data.chest(data.F)
				return
					polar(chest, -26 + 6 * p2, 12.5, -1.6),
					chest:Lerp(data.chest(data.E), if p < t.boom then 0.45 else 0.15) + Vector3.new(0, 0.1, 0),
					50,
					0
			end,
		},
		{
			t.boom + 0.13,
			function(_, p, _, p2)
				local e = p2.E
				return W(20 - 26 * smooth(p / 0.6), 19, 88), e + Vector3.new(-6, 1, 0), 52, 4
			end,
		},
		{
			t.crash - 0.05,
			function(_, p, _)
				return W(-84 + 2 * p, 3.4, 70 - 1.5 * p), W(-108, 7.2 - 2.5 * ease(p, 0.5, 0.95), 57), 47, 0
			end,
		},
		{
			t.heroDraw + 0.02,
			function(_, p, p2)
				local chest = p2.chest(p2.F)
				return polar(chest, -118 + 13 * p, 9.6, -2.6), chest + Vector3.yAxis, 52, 0
			end,
		},
		{
			t.drop - 0.4,
			function(_, p, _)
				return W(85.4, 1.5, 60.4 - 0.4 * p), W(92.9, lerp(3.2, 2, ease(p, 0.4, 0.8)), 52.6), 52, 0
			end,
		},
		{
			t.jump - 0.3,
			function(_, p, p2, _)
				local chest = p2.chest(p2.F)
				local y = math.min(chest.Y, 23.5)
				return
					Vector3.new(102.9, 9.15, 52.7),
					newVector3(91.2, y - 0.9, 51.8 - 2 * ease(p, 0.4, 0.8)),
					54 + 8 * ease(p, 0.28, 0.6),
					-4 * ease(p, 0.3, 0.7)
			end,
		},

		{
			t.jump + 0.76,
			function(p, p2, p3)
				local chest = p3.chest(p3.P)
				local ease2 = ease(p, t.lift, t.lift + 0.62)
				return
					W(84.9 + 0.5 * p2, 1.3 + 0.2 * p2 + 0.5 * ease2, 57.6 - 0.3 * p2),
					Vector3.new(92.4, 9.4, 53):Lerp(chest, 0.55) + newVector3(0, 0.1 + 1.3 * ease2, 0),
					50 + 4 * ease2,
					0
			end,
		},
		{
			t.flow - 0.12,
			function(_, p, p2)
				local chest = p2.chest(p2.P)
				local degrees = -58 - 34 * p
				return
					polar(chest, degrees, 12.2 + 1.6 * ease(p, 0.6, 1), -2.5),
					chest + newVector3(0, 1.4 - 1.5 * ease(p, 0.45, 0.95), 0),
					56,
					0
			end,
		},
		{
			t.rise - 0.12,
			function(_, p, p2)
				return
					W(-85.5 + 0.9 * p, 2.3, 62.5),
					p2.headOf(p2.E):Lerp(Vector3.new(-105, 11.6, 57), 0.5),
					40 - 3 * p,
					0
			end,
		},
		{
			t.voice2 - 0.05,
			function(_, p, p2)
				local head = p2.headOf(p2.E)
				return
					head + newVector3(7.4 - 1.3 * p, -0.9, 3.2 - 0.3 * p),
					head + Vector3.new(0, -0.35, 0),
					34 - 1.5 * p,
					0
			end,
		},
		{
			t.ready + 0.02,
			function(_, p, p2)
				local chest = p2.chest(p2.P)
				return chest + newVector3(8.8 - 0.5 * p, 0.2, 3.5), chest + Vector3.new(-30, 0.9, -1.6), 48, 0
			end,
		},
		{
			t.ready + 0.6,
			function(_, p, p2)
				local chest = p2.chest(p2.E)
				return chest + newVector3(-10.5 + 0.6 * p, 0.6, -4.6), chest + Vector3.new(30, -0.2, 1.6), 48, 0
			end,
		},

		{
			t.lunge - 0.03,
			function(_, p, p2)
				local chest = p2.chest(p2.E)
				return chest + newVector3(5.4 + 7 * p, -2.1, 9.4), chest + Vector3.new(2.6, -0.1, 0), 62, -5
			end,
		},
		{
			t.lunge + 0.3,
			function(_, p, p2)
				local chest = p2.chest(p2.P)
				return chest + newVector3(-5.4 - 7 * p, -1.9, 9), chest + Vector3.new(-2.6, 0, 0), 62, 5
			end,
		},
		{
			t.clash - 0.085,
			function(p, _, p2)
				local ease2 = ease(p, t.clash, t.open)
				local inv = p2.inv
				local v = if inv then lerp(ease(inv.u, 0, 2.5), 1, inv.r) else 0
				return
					W(data2.MID.X + 0.4 - 3.4 * (1 - v), 1.5 + 0.4 * v + 0.7 * ease2, 77.6 - 2.1 * v - 7.4 * ease2),
					W(data2.MID.X, 4.6 - 1 * v + 0.4 * ease2, 54),
					50 - 6 * ease2,
					0
			end,
			wide = 15,
		},
	}

	local function clash(t, _, _, object)
		local midpoint = (object.P + object.E) / 2
		local degrees = sin(t * 0.52) * 15 + 2 - 2 * t
		local v = 17.4 - 3 * ease(t, 0.2, 4.8)
		return
			polar(newVector3(midpoint.X, 8, 54), degrees, v, 2.9 - 0.9 * ease(t, 1, 5)),
			newVector3(midpoint.X, 12, 54),
			45,
			sin(t * 0.8) * 2.4
	end
	local v, rx = 8 + data2.ROOF, data2.RX
	local function U(x, p, z): Vector3
		return newVector3(x, v + p, z)
	end
	local list2 = {
		{
			0,
			function(p, _, _, p2): (Vector3, Vector3, number, number)
				return
					newVector3((p2.P.X + p2.E.X) / 2, 10.6, 71.5 + 6 * ease(p, 0, 0.4)),
					newVector3((p2.P.X + p2.E.X) / 2, 11.4, 54),
					47,
					0
			end,
			blend = 0.18,
			wide = 24,
		},
		{
			0.52,
			function(_, p, _, p2)
				local midpoint = (p2.P + p2.E) / 2
				return
					polar(newVector3(midpoint.X, 8, midpoint.Z), 34 - 26 * p, 21 - 3 * p, 14.5 - 4 * p),
					newVector3(midpoint.X, 9.6, midpoint.Z),
					54,
					-5,
					0
			end,
		},
		{
			c.sweep - 0.3,
			function(_, p, _, p2)
				return W(-8.5 + 2 * p, 1.5, 66 - 1.5 * p), p2.P:Lerp(p2.E, 0.45) + Vector3.new(0, 0.3, 0), 54, 5
			end,
		},
		{
			c.counter - 0.16,
			function(_, p, _, _)
				return
					W(-19.5 + 1.5 * p, 2.6, 46 + 3 * p),
					newVector3(-1.5, 11.8, lerp(46.5, 50, ease(p, 0, 0.5))),
					52,
					0
			end,
		},
		{
			c.counter + 0.5,
			function(_, p, _, p2)
				local midpoint = (p2.P + p2.E) / 2
				return
					newVector3(midpoint.X + 17.5 - 2.5 * p, 11.2 - 0.6 * p, sin(p * 2) * 2.4 + 50.6),
					newVector3(midpoint.X, 11.5, 51),
					55,
					-4 + 5 * p
			end,
			blend = 0,
		},
		{
			c.leap - 0.06,
			function(_, p, _, p2)
				return Vector3.new(60.5, 9.3, 54.5), p2.E + Vector3.new(0, 0.6, 0), lerp(62, 37, ease(p, 0.08, 0.42)), 0
			end,
		},
		{
			c.slam - 0.13,
			function(_, p, _, _)
				return W(50.5 + 2 * p, 3.6, 71.5 - 2 * p), Vector3.new(50.5, 11.2, 47), 52, 0
			end,
		},
		{
			c.burstIn + 0.02,
			function(_, p, _, p2): (Vector3, Vector3, number, number)
				local midpoint = (p2.P + p2.E) / 2
				return newVector3(midpoint.X + 3 - 2 * p, 9.7, 64.5), newVector3(midpoint.X, 11.6, 47), 50, -3
			end,
			blend = 0.24,
		},
		{
			c.lock - 0.02,
			function(_, p, _, p2)
				local vector3 = newVector3((p2.P.X + p2.E.X) / 2, 12, 47)
				local degrees = -40 + 62 * smooth(p / 1.55)
				return
					polar(vector3, degrees, 9.6 - 1.4 * p, -0.6 + 0.9 * p),
					vector3 + Vector3.new(0, 0.35, 0),
					47 - 3 * p,
					3 - 4 * p
			end,
		},
		{
			c.blast + 0.03,
			function(_, p, _, p2)
				return
					newVector3(math.max(p2.P.X + 9.5, 58) + 1.5, 9.5 + 0.4 * p, 53.4),
					p2.P:Lerp(p2.E, 0.35) + Vector3.new(0, -0.3, 0),
					58,
					0
			end,
		},

		{
			c.jump - 0.3,
			function(_, p, _, p2)
				return
					W(67.5 + 3 * p, 1.3, 61.5),
					p2.P:Lerp(p2.E, 0.45) + newVector3(0, 0.2 + 3 * ease(p, 0.3, 0.6), 0),
					62,
					5
			end,
			wide = 13,
		},

		{
			c.air1 - 0.05,
			function(_, p, _, p2)
				local midpoint = (p2.P + p2.E) / 2
				return
					polar(
						newVector3(midpoint.X, midpoint.Y, midpoint.Z),
						28 - 74 * smooth(p / 0.95),
						15.5 - 2.5 * smooth(p / 0.5) + 5 * ease(p, 0.6, 0.95),
						-5.5 + 13 * smooth(p / 0.9)
					),
					midpoint + Vector3.new(0, 0.2, 0),
					56,
					9 - 16 * smooth(p / 0.9)
			end,
			wide = 14,
		},
		{
			c.air3 + 0.13,
			function(_, p, _, _)
				return U(150 - 3 * p, 3.6 - 0.8 * p, 74 + 4 * p), U(rx, 3.2 + 3.5 * (1 - ease(p, 0.1, 0.5)), 77), 58, 0
			end,
			wide = 60,
		},

		{
			c.pass1 - 0.3,
			function(_, p, _, p2)
				local alpha = ease(p, 0.32, 0.56)
				return
					U(136.5 - 1.4 * p, 1.3 + 0.8 * alpha, 62 + 3 * p),
					newVector3(rx, v + 3.2, lerp(76, 88, ease(p, 0.3, 0.62))):Lerp(p2.P + Vector3.new(0, 0.3, 0), alpha),
					lerp(66, 36, alpha),
					-6 + 6 * alpha
			end,
		},
		{
			c.pass2 - 0.22,
			function(_, p, _, p2)
				local alpha = ease(p, 0.42, 0.62)
				return
					U(119.6, 1.9, 87 - 3 * p),
					newVector3(rx, v + 3.6, lerp(81, 70, ease(p, 0.24, 0.6))):Lerp(p2.P + Vector3.new(0, 0.3, 0), alpha),
					lerp(62, 44, alpha),
					6 - 5 * alpha
			end,
		},

		{
			c.run - 0.02,
			function(_, p, _, p2): (Vector3, Vector3, number, number)
				local midpoint = (p2.P + p2.E) / 2
				return
					newVector3(rx + 17.2 - 1.8 * p, v + 2.6 + sin(p * 3) * 0.5, midpoint.Z + 2.6 - 3.2 * p),
					newVector3(rx, v + 3.5, midpoint.Z),
					50,
					sin(p * 2.2) * 4 + -3
			end,
			wide = 15,
		},
		{
			c.up - 0.16,
			function(_, p, _, p2)
				return
					U(139.5, 1.1, 118.5 - 2 * p),
					p2.P:Lerp(p2.E, 0.35 + 0.2 * ease(p, 0.15, 0.4)) + Vector3.new(0, 0.3, 0),
					lerp(58, 37, ease(p, 0.2, 0.55)),
					-4
			end,
		},
		{
			c.crater - 0.1,
			function(_, p, _, _)
				return U(141 - 2 * p, 2.6, 101 + 1.5 * p), U(rx, 3.4 + 2.5 * (1 - ease(p, 0, 0.35)), 108), 56, 0
			end,
			wide = 14,
		},
		{
			c.press + 0.06,
			function(_, p, _, p2)
				local vector3 = newVector3(rx, v + 3.7, (p2.P.Z + p2.E.Z) / 2)
				return
					polar(vector3, 66 + 40 * smooth(p / 0.9), 9.8 - 1.8 * p, -2.1 + 0.7 * p),
					vector3 + Vector3.new(0, 0.2, 0),
					50 - 5 * p,
					4 - 4 * p
			end,
		},
		{
			c.push + 0.03,
			function(_, p, _, p2)
				return
					newVector3(rx + 7.6 - 0.8 * p, v + 4.2 - 1.4 * ease(p, 0.1, 0.45), p2.P.Z - 9.6 + 1.2 * p),
					p2.P:Lerp(p2.E, 0.5) + Vector3.new(0, 0.4, 0),
					56,
					0
			end,
		},

		{
			c.s1 - 0.14,
			function(_, p, _, p2)
				local midpoint = (p2.P + p2.E) / 2
				return
					newVector3(rx + 15.6, v + 2.1, midpoint.Z + 5.5 - 3 * p),
					newVector3(rx, v + 3.5, midpoint.Z),
					54,
					4 - 5 * p
			end,
			wide = 14,
		},
		{
			c.s3 + 0.12,
			function(_, p, _, p2)
				return U(rx + 5.2 - 0.5 * p, 4.6 + 0.4 * p, 183.6), p2.E:Lerp(p2.P, 0.5) + Vector3.new(0, 0.6, 0), 50, 0
			end,
		},
		{
			c.wind + 0.1,
			function(_, p, _, p2)
				return
					U(rx - 5.5, 1.2, 156.2 + 0.8 * p),
					p2.P:Lerp(p2.E, 0.3) + newVector3(0, 2.4 - 2 * ease(p, 0.35, 0.6), 0),
					58,
					-4
			end,
		},

		{
			c.final - 0.07,
			function(_, p, _, p2)
				return
					U(rx + 17 + 5 * ease(p, 0.1, 0.6), 3.4, 170 + 9 * ease(p, 0.12, 0.6)),
					newVector3(rx, v + 3.4, 171.5):Lerp(p2.E:Lerp(p2.P, 0.4), ease(p, 0.08, 0.45)),
					57,
					0
			end,
			wide = 15,
		},
		{
			c.call - 0.16,
			function(_, p, _, p2)
				return
					p2.E + newVector3(-6.4 + 0.8 * p, -1.1 + 0.5 * p, -9.6 + 0.6 * p),
					p2.E + newVector3(1.2 - 0.9 * ease(p, 0.3, 0.7), 0.7, 0),
					50 - 4 * p,
					0
			end,
		},
		{
			c.rift - 0.02,
			function(_, p, _, _)
				return
					newVector3(rx + 5.4 - 0.5 * p, v + 5.1 + 0.3 * p, 158.4 + 1.4 * p),
					newVector3(rx - 0.4, v + 4.1, 197),
					45 - 9 * smooth(p / 1.6),
					0
			end,
		},
		{
			c.shut + 0.12,
			function(_, p, _, _)
				return
					newVector3(
						rx + 4.8 + 3 * smooth(p / 1.1),
						v + 5.5 + 3.6 * smooth(p / 1.1),
						160.4 - 12 * smooth(p / 1.1)
					),
					newVector3(rx - 0.4, v + 4.2, 197):Lerp(newVector3(rx, v + 2.6, 178), smooth(p / 1.1)),
					37 + 8 * smooth(p / 1.1),
					0
			end,
			blend = 0.25,
		},
		{
			c.cut,
			function(_, p, _, _)
				return
					W(81.5 - 0.5 * p, 4.6, 48.2),
					W(60, 4 + 5 * (1 - ease(p, 0, 0.3)), 47),
					60 + 6 * ease(p, 0.5, 1.8),
					0
			end,
		},
	}
	class.A = list
	class.C = list2

	function class.new(p)
		return setmetatable({ m = p, P = nil, E = nil, shakeV = 0, kick = 0, t = 0, sh = 0 }, class)
	end
	function class:shake(p: number)
		self.sh = math.min(1.6, math.max(self.sh, p))
	end
	function class:punch(kick)
		self.kick = kick
	end

	function class:_shot(list, t)
		local count = 1
		while list[count + 1] and list[count + 1][1] <= t do
			count += 1
		end
		return count
	end
	function class:step(dt)
		local m = self.m
		self.t += dt

		local function follow(key, chest, p)
			local entry = self[key]
			if not entry or (entry - chest).Magnitude > 60 then
				self[key] = chest
			else
				self[key] = entry + (chest - entry) * (1 - exp(-dt * p))
			end
		end
		follow("P", m.chest(m.P), 14)
		follow("E", m.chest(m.E), if m.act == "A" then 26 else 14)

		local function eval(dict, key, p)
			return dict[key][2](p, p - dict[key][1], m, self)
		end

		local vector, v, v2, v3, wide

		if m.act == "B" then
			vector, v, v2, v3 = clash(m.t, m.t, m, self)
			wide = 16
			if m.t < 0.35 then
				local v4, v5, v6, v7 = eval(list, #list, t.open)
				local alpha = ease(m.t, 0, 0.35)
				vector = v4:Lerp(vector, alpha)
				v = v5:Lerp(v, alpha)
				v2 = lerp(v6, v2, alpha)
				v3 = lerp(v7, v3, alpha)
			end
			self.last = { vector, v, v2, v3 }
		else
			local list3 = if m.act == "A" then list else list2
			local count = self:_shot(list3, m.t)
			vector, v, v2, v3 = eval(list3, count, m.t)
			wide = list3[count].wide
			local blend = list3[count].blend
			if count ~= self.i or list3 ~= self.list then
				self.from = if blend and blend > 0 then self.last else nil
				self.fu = 0
				self.i = count
				self.list = list3
			end
			if self.from and blend then
				self.fu += dt
				local smoothed = smooth(self.fu / blend)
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
		end

		local aspect = m.aspect
		if wide then
			local distance = (v - vector).Magnitude
			v2 = math.max(v2, math.deg(math.atan(wide / 2 / distance / aspect) * 2))
		end
		if aspect < 1.3 then v2 = math.min(92, v2 * (1 + 0.45 * (1.3 - aspect))) end

		self.sh *= exp(-dt * 6.5)
		self.kick *= exp(-dt * 10)
		local t2 = self.t
		local noise = math.noise
		local product = self.sh * (m.calm or 1)
		local sum = noise(t2 * 0.55, 1.7) * 0.16 + noise(t2 * 17, 9.1) * 0.62 * product
		local sum2 = noise(t2 * 0.5, 5.2) * 0.13 + noise(t2 * 19, 3.3) * 0.62 * product
		local sum3 = noise(t2 * 0.4, 8.8) * 0.7 + noise(t2 * 15, 6.6) * 5.2 * product
		local look = data.look(v - vector)
		local v4 = math.min(12, (v - vector).Magnitude) / 12
		vector = vector + look.RightVector * sum * (v4 * 0.6 + 0.4) + look.UpVector * sum2 * (v4 * 0.6 + 0.4)
		if vector.Y < 8.55 then vector = newVector3(vector.X, 8.55, vector.Z) end
		local look2 = data.look(v - vector)
		return look2 * CFrame.Angles(0, 0, (rad(v3 + sum3))) + vector, v2 - self.kick * v2
	end
	return class
end