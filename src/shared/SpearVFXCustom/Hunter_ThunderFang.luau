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
	Name = "ThunderFang",
	Colors = {
		deep = rgb(24, 60, 230),
		main = rgb(66, 150, 255),
		hot = rgb(255, 238, 120),
		white = rgb(255, 255, 236),
		sootA = rgb(34, 42, 86),
		sootB = rgb(10, 12, 30),
		sootC = rgb(70, 86, 150),
		bolt = rgb(255, 246, 160),
		le = 0.85,
	},
	Points = { Core = P(0, 1.72), Root = H(0, 1.0090000000000001, 0), Tip = P(0.06, 7.05) },
	Idle = {
		Heart = { Beat = 1.35 }, Shaft = { W = 0.8, To = 0.95 }, Light = { Range = 13, Bright = 1.7 },
		Glows = {
			{ Size = 4.4, Alpha = 0.4 },
			{ Size = 1.8, Alpha = 0.15, Color = rgb(255, 246, 180), Back = 0.35 },
			{
				Size = 3.4,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.5,
				Color = rgb(255, 240, 150),
				Spin = 40,
				Back = 0.45,
			},
			{ At = P(0.1, 4.4), Size = 5.2, Alpha = 0.55, Color = rgb(70, 130, 255), Back = -0.8 },
		},
		Move = {
			{ G = "Drums", K = "swell", P = H(0, 2.256, 0), Amp = 0.07 },
			{ G = "Spark1", K = "float", P = P(1.12, 5.55), D = P(0.7, 1.2), Amp = 0.1, Snap = 0.22, Tilt = 0.3 },
			{ G = "Spark2", K = "float", P = P(-1.18, 5.25), D = P(-0.7, 1.2), Amp = 0.1, Snap = 0.26, Tilt = 0.3 },
			{ G = "Spark3", K = "float", P = P(0.95, 6.75), D = P(0.5, 1.3), Amp = 0.12, Snap = 0.3, Tilt = 0.4 },
			{ G = "Spark4", K = "float", P = P(-0.82, 6.55), D = P(-0.5, 1.3), Amp = 0.12, Snap = 0.3, Tilt = 0.4 },
		},
		Build = function(p, data)
			local result = Q({ { -0.05, 1.9 }, { 0.2, 3 }, { 0.1, 4 }, { 0.3, 5 }, { 0.06, 7 } })
			local result2 = Q({ { -0.5, 2.45 }, { -0.45, 3.7 }, { -0.25, 4.95 }, { 0, 6.9 }, Out = 1 })
			local result3 = Q({ { 0.6, 2.75 }, { 0.78, 4.05 }, { 0.58, 5.15 }, { 0.1, 6.9 }, Out = -1 })
			local result4 = Q({ { 1, 1.25 }, { 1.85, 1.95 }, { 2.3, 2.95 }, { 2.32, 3.8 }, { 2.14, 5.5 }, Out = -1 })
			local result5 = Q({ { -1, 1.25 }, { -1.85, 1.95 }, { -2.3, 2.95 }, { -2.32, 3.8 }, { -2.14, 5.5 }, Out = 1 })
			data.burn(p, result2, { Size = 1.05, Rate = 6, Soot = 3, Lean = 0.75 })
			data.burn(p, result3, { Size = 1.05, Rate = 6, Soot = 3, Lean = 0.75 })
			data.burn(p, result4, { Size = 1.1, Rate = 6, Soot = 4, Lean = 0.7 })
			data.burn(p, result5, { Size = 1.1, Rate = 6, Soot = 4, Lean = 0.7 })
			data.flow(p, result, { W = 0.5, W1 = 0.3, Speed = 4 })
			data.flow(p, result4, { W = 0.36, W1 = 0.2, Speed = 3.4 })
			data.flow(p, result5, { W = 0.36, W1 = 0.2, Speed = 3.4 })
			data.runner(p, result, { Dur = 0.7, W = 0.55, Glow = 1.3 })
			data.runner(p, result4, { Dur = 0.8, Ph = 0.4, W = 0.42, Glow = 1 })
			data.runner(p, result5, { Dur = 0.8, Ph = 0.9, W = 0.42, Glow = 1 })
			data.ribbons(p, result, 0.8, 1.05)
			data.corona(p, P(0, 1.72), { R = 0.5, N = 8, Size = 0.85, Rate = 5 })
			data.flames(p, P(0, 2), { Size = 1, Rate = 0.8 })
			data.haze(p, { P(0, 3.2), P(1.5, 2.6), P(-1.5, 2.6) }, { Size = 1.2, Rate = 6, Embers = 14 })
			data.bolts(p, {
				N = 3,
				Every = { 0.22, 0.9 },
				Jag = 0.2,
				Width = 0.13,
				Pick = function(object: Random)
					local sign = if object:NextNumber() < 0.5 then -1 else 1
					local number = object:NextNumber(3, 5.2)
					return P(0.1, number + object:NextNumber(0, 1.2)), P(sign * 2.15, number)
				end,
			})
			data.bolts(p, {
				N = 2,
				Every = { 0.35, 1.1 },
				Jag = 0.16,
				Width = 0.09,
				Seed = 11,
				Pick = function(object: Random)
					local sign = if object:NextNumber() < 0.5 then -1 else 1
					local angle = math.rad(sign * (44 + 30 * object:NextInteger(0, 1)))
					local angle2 = angle + math.rad(sign * 30)
					return
						P(math.sin(angle) * 2.62, math.cos(angle) * 2.62 + 2.55),
						P(math.sin(angle2) * 2.62, math.cos(angle2) * 2.62 + 2.55)
				end,
			})

			data.toll(p, H(0, 2.256, 0), {
				Atlas = data.SigB,
				Quad = 1,
				From = 1.4,
				To = 7.5,
				Period = 1.35,
				Life = 0.8,
				Alpha = 0.35,
				Turn = 30,
			})
		end,
	},
	Flight = {
		StreamW = 1.7, BodyW = 0.9, Length = 9, EdgeColor = rgb(60, 110, 255),
		Ribbons = {
			{
				Name = "Storm",
				Color = cs(0, rgb(255, 255, 230), 0.4, rgb(255, 224, 90), 1, rgb(40, 80, 255)),
				Width = 0.36,
				Period = 0.4,
				Spin = 11,
				Arc = 1.9,
				Radius = 0.7,
				Lag = 1.3,
			},
			{
				Name = "Rain",
				Color = cs(0, rgb(230, 244, 255), 0.4, rgb(80, 160, 255), 1, rgb(14, 30, 160)),
				Width = 0.36,
				Period = 0.4,
				Spin = 11,
				Arc = 1.9,
				Radius = 0.7,
				Phase = 0.5,
				Lag = 1.3,
			},
		},
		Extra = function(p, p2)
			p2.arcs(p, { N = 3, Color = rgb(255, 246, 170), Width = 0.4, Duty = 0.7 })
		end,
	},
	Impact = {
		Duration = 2.6, FlashSize = 7, StarSize = 6, Rings = 3, RingSize = 14,
		RingColors = { rgb(255, 238, 120), rgb(66, 150, 255), rgb(255, 255, 236) }, LightPeak = 5,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 1,
				Size = 13,
				Color = rgb(255, 232, 120),
				Spin = 40,
				Draw = 0.16,
				From = 1.4,
				To = 1,
				Alpha = 0.05,
				Hold = 1.1,
				Out = 2.2,
			},
		},
		Pillar = { Height = 24, Width = 1.6, Color = rgb(150, 200, 255) },
		Bursts = {
			{
				Name = "Volts",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 255, 236), 0.4, rgb(255, 232, 110), 1, rgb(40, 90, 255)),
				Size = ns(0, 0.5, 1, 0),
				Lifetime = newNumberRange(0.4, 0.9),
				Speed = newNumberRange(16, 30),
				Spread = 75,
				Burst = 30,
				Acceleration = Vector3.new(0, -30, 0),
				Brightness = 4,
			},
			{
				Name = "Cloud",
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(46, 56, 100)),
				Size = ns(0, 2, 1, 6.5),
				Transparency = ns(0, 0.45, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.9, 1.5),
				Speed = newNumberRange(3, 7),
				Spread = 88,
				Burst = 8,
				Drag = 1.6,
				RotSpeed = newNumberRange(-50, 50),
				Delay = 0.05,
			},
		},
		Extra = function(p, p2)
			p2.rays(p, { N = 9, Len = 9, Width = 0.5, Colors = { rgb(255, 238, 120), rgb(90, 160, 255) }, Tilt = 0.9 })
			p2.chunks(p, {
				N = 8,
				Size = 0.55,
				Colors = { rgb(40, 46, 80), rgb(255, 224, 100) },
				Material = Enum.Material.SmoothPlastic,
				Speed = { 6, 12 },
				Up = { 12, 18 },
				Life = 1.2,
			})
		end,
	},
})