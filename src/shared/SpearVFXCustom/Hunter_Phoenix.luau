local _CorruptEngine2 = require(script.Parent:WaitForChild("_CorruptEngine2"))
local Kit, E, H = _CorruptEngine2.Kit, _CorruptEngine2.E, _CorruptEngine2.H
local rgb, ns, cs, newNumberRange = Kit.rgb, Kit.ns, Kit.cs, NumberRange.new
local SigA, SigB, Back, VelocityParallel = _CorruptEngine2.SigA, _CorruptEngine2.SigB, Enum.NormalId.Back, Enum.ParticleOrientation.VelocityParallel

local function P(p, p2, value: number?)
	return H(p * 0.86, 0.45 + (p2 - 0.45) * 0.86, (value or 0) * 0.86)
end
local function Q(list)
	for i, item in ipairs(list) do
		list[i] = { item[1] * 0.86, 0.45 + (item[2] - 0.45) * 0.86 }
	end
	return _CorruptEngine2.curve(list)
end

return _CorruptEngine2.Make({
	Name = "Phoenix",
	Colors = {
		deep = rgb(214, 18, 4),
		main = rgb(255, 96, 10),
		hot = rgb(255, 212, 92),
		white = rgb(255, 248, 220),
		sootA = rgb(60, 18, 12),
		sootB = rgb(20, 7, 7),
		sootC = rgb(120, 46, 26),
		bolt = rgb(255, 224, 130),
		le = 0.75,
	},
	Points = { Core = P(0, 1.82), Root = H(0, 1.0090000000000001, 0), Tip = P(0, 7.1) },
	Idle = {
		Heart = { Beat = 1.6 }, Shaft = { W = 1, To = 1.05 }, Light = { Range = 17, Bright = 2 },
		Glows = {
			{ Size = 5.6, Alpha = 0.4 },
			{ Size = 2.2, Alpha = 0.12, Color = rgb(255, 232, 150), Back = 0.6 },
			{
				Size = 3.8,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.5,
				Color = rgb(255, 226, 140),
				Spin = 26,
				Back = 0.65,
			},
			{ At = P(1.9, 3.8), G = "WingR", Size = 6, Alpha = 0.62, Color = rgb(255, 90, 20), Back = -0.7 },
			{ At = P(-1.9, 3.8), G = "WingL", Size = 6, Alpha = 0.62, Color = rgb(255, 90, 20), Back = -0.7 },
		},
		Move = {
			{ G = "WingR", K = "wing", P = P(0.32, 2.1), S = -1, Amp = 0.075, Sweep = 0.16 },
			{ G = "WingL", K = "wing", P = P(-0.32, 2.1), S = 1, Amp = 0.075, Sweep = 0.16 },
			{ G = "Tail", K = "swell", P = P(0, 1), Amp = 0.05 },
			{ G = "Fly1", K = "float", P = P(1.3, 6.6), D = P(0.4, 1.4), Amp = 0.16, Snap = 0.2, Tilt = 0.3 },
			{ G = "Fly2", K = "float", P = P(-1.25, 6.95), D = P(-0.4, 1.4), Amp = 0.16, Snap = 0.2, Tilt = 0.3 },
			{ G = "Fly3", K = "float", P = P(2.5, 6), D = P(0.6, 1.3), Amp = 0.18, Snap = 0.24, Tilt = 0.3 },
			{ G = "Fly4", K = "float", P = P(-2.6, 6.25), D = P(-0.6, 1.3), Amp = 0.18, Snap = 0.24, Tilt = 0.3 },
		},
		Build = function(p, data)
			local result = Q({ { 0, 1.3 }, { 0.06, 2.8 }, { -0.04, 4.4 }, { 0, 7 } })
			for _, out in { 1, -1 } do
				local g = out == 1 and "WingR" or "WingL"
				local result2 = Q({ { out * 0.7, 2.6 }, { out * 0.95, 4.6 }, { out * 1, 6.55 }, Out = out, G = g })
				local result3 = Q({
					{ out * 1.1, 6.5 },
					{ out * 2.2, 6.35 },
					{ out * 3.1, 5.6 },
					{ out * 3.7, 4.6 },
					{ out * 3.75, 3.5 },
					{ out * 3.3, 2.4 },
					{ out * 2.6, 1.6 },
					Out = -out,
					G = g,
				})
				local result4 = Q({
					{ out * 0.5, 2.2 },
					{ out * 1.4, 3.1 },
					{ out * 2.3, 3.9 },
					{ out * 3.2, 4.6 },
					G = g,
				})
				data.burn(p, result3, {
					Size = 1.7,
					Rate = 7.5,
					Soot = 5,
					Lean = 0.25,
					Step = 0.75,
					Taper = false,
				})
				data.burn(p, result2, { Size = 1.1, Rate = 5, Lean = 0.7 })
				data.flow(p, result4, { W = 0.6, W1 = 0.25, Speed = 3 })
				data.flow(p, result3, { W = 0.36, W1 = 0.22, Glow = false })
				data.runner(p, result4, { Dur = 1.3, Ph = if out == 1 then 0 else 0.5, W = 0.5, Glow = 1.2 })
				data.flames(p, P(out * 1.3, 3.4000000000000004), { Size = 1.3, Rate = 0.9 })
				local result5 = Q({
					{ out * 0.25, 1 },
					{ out * 0.95, 0.5 },
					{ out * 1.35, -0.35 },
					{ out * 1.2, -1.3 },
					Out = -out,
				})
				data.burn(p, result5, { Size = 0.85, Rate = 5, Soot = 3, Lean = 0.8, Step = 0.8 })
			end
			data.flow(p, result, { W = 0.5, W1 = 0.28 })
			data.runner(p, result, { Dur = 1.1, W = 0.5, Glow = 1.2 })
			data.ribbons(p, result, 0.8, 1.1)
			data.corona(p, P(0, 1.82), { R = 0.55, N = 9, Size = 1, Rate = 5.5 })
			data.flames(p, P(0, 4.9), { Size = 1.2 })
			data.breath(p, P(0, 6.9), {
				Dir = Vector3.new(0, 0, -1),
				Size = 1.5,
				Rate = 24,
				Speed = 7.5,
				Spread = 15,
				Every = 3.2,
				Life = newNumberRange(0.4, 0.7),
			})
			data.haze(p, { P(0, 3.4000000000000004), P(2, 4.2), P(-2, 4.2) }, { Size = 1.4, Rate = 6, Embers = 18 })
			data.bolts(p, {
				N = 1,
				Every = { 0.7, 1.7 },
				Jag = 0.14,
				Pick = function(object: Random)
					local sign = if object:NextNumber() < 0.5 then -1 else 1
					return P(0, 1.82), P(sign * object:NextNumber(1.4, 2.6), object:NextNumber(2.6, 4.6))
				end,
			})
			data.toll(p, P(0, 1.82), {
				Atlas = data.SigB,
				Quad = 1,
				From = 1.4,
				To = 9.5,
				Period = 1.6,
				Life = 1,
				Alpha = 0.4,
			})
		end,
	},
	Flight = {
		StreamW = 2.4, BodyW = 1.25, Length = 10, EdgeColor = rgb(255, 50, 10),
		Ribbons = {
			{
				Name = "WingA",
				Color = cs(0, rgb(255, 246, 210), 0.35, rgb(255, 170, 50), 1, rgb(200, 20, 4)),
				Width = 0.6,
				Period = 0.6,
				Spin = 7,
				Arc = 2.1,
				Radius = 1,
				Lag = 1.5,
			},
			{
				Name = "WingB",
				Color = cs(0, rgb(255, 246, 210), 0.35, rgb(255, 110, 24), 1, rgb(150, 10, 4)),
				Width = 0.6,
				Period = 0.6,
				Spin = 7,
				Arc = 2.1,
				Radius = 1,
				Phase = 0.5,
				Lag = 1.5,
			},
		},
		Emitters = {
			{
				Name = "Feathers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 230, 150), 0.5, rgb(255, 110, 20), 1, rgb(200, 20, 0)),
				Size = ns(0, 0.45, 1, 0),
				Lifetime = newNumberRange(0.5, 1),
				Speed = newNumberRange(2, 7),
				Direction = Back,
				Spread = 40,
				Rate = 34,
				Brightness = 3,
			},
			{
				Name = "Smoke",
				Mobile = false,
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(50, 20, 14)),
				Size = ns(0, 0.8, 1, 2.2),
				Transparency = ns(0, 0.55, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(0.5, 2),
				Direction = Back,
				Spread = 25,
				Rate = 12,
				RotSpeed = newNumberRange(-80, 80),
			},
		},
	},
	Impact = {
		Duration = 3.2, FlashSize = 8, StarSize = 6.6, Rings = 3, RingSize = 17,
		RingColors = { rgb(255, 212, 92), rgb(255, 96, 10), rgb(255, 248, 220) }, LightPeak = 5.4,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 1,
				Size = 16,
				Color = rgb(255, 150, 40),
				Spin = 14,
				Draw = 0.3,
				From = 1.4,
				To = 1,
				Alpha = 0.05,
				Hold = 1.8,
				Out = 2.9,
			},
		},
		Pillar = { Height = 20, Width = 2.2, Color = rgb(255, 150, 50) },
		Bursts = {
			{
				Name = "Embers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 246, 200), 0.4, rgb(255, 140, 30), 1, rgb(190, 16, 0)),
				Size = ns(0, 0.65, 1, 0),
				Lifetime = newNumberRange(0.8, 1.5),
				Speed = newNumberRange(12, 24),
				Spread = 75,
				Burst = 34,
				Drag = 1,
				Acceleration = Vector3.new(0, -12, 0),
				Brightness = 3.5,
			},
			{
				Name = "Smoke",
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(60, 26, 18)),
				Size = ns(0, 2.2, 1, 7),
				Transparency = ns(0, 0.45, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(1, 1.7),
				Speed = newNumberRange(3, 7),
				Spread = 85,
				Burst = 9,
				Drag = 1.5,
				RotSpeed = newNumberRange(-50, 50),
				Delay = 0.06,
			},
		},
		Extra = function(p, data)
			data.risers(p, {
				N = 3,
				Atlas = SigB,
				Quad = 1,
				Size = 8,
				Color = rgb(255, 150, 40),
				Height = 8,
				Gap = 0.2,
				Life = 1.2,
				Spin = 40,
			})
			data.rays(p, { N = 10, Len = 9, Width = 0.7, Colors = { rgb(255, 200, 80), rgb(255, 80, 10) }, Tilt = 0.9 })
			data.shell(p, { Color = rgb(255, 170, 70), R0 = 1, R1 = 7.5, T0 = 0.02, T1 = 0.5, Alpha = 0.35 })
		end,
	},
})