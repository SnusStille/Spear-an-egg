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
local color = cs(0, rgb(255, 253, 232), 0.4, rgb(255, 206, 60), 1, rgb(226, 104, 0))
return _CorruptEngine2.Make({
	Name = "Kingmaker",
	Colors = {
		deep = rgb(224, 96, 0),
		main = rgb(255, 178, 22),
		hot = rgb(255, 234, 140),
		white = rgb(255, 253, 234),
		sootA = rgb(150, 70, 6),
		sootB = rgb(60, 22, 2),
		sootC = rgb(206, 116, 20),
		bolt = rgb(255, 238, 170),
		le = 0.8,
	},
	Points = { Core = P(0, 2.02), Root = H(0, 1.0090000000000001, 0), Tip = P(0, 7.45) },
	Idle = {
		Heart = { Beat = 1.9 }, Shaft = { W = 0.85, To = 1 }, Light = { Range = 16, Bright = 1.9 },
		Glows = {
			{ Size = 4.6, Alpha = 0.42 },
			{ Size = 2, Alpha = 0.1, Color = rgb(255, 248, 214), Back = 0.5 },
			{
				Size = 4.4,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.3,
				Color = rgb(255, 240, 170),
				Spin = 18,
				Back = 0.55,
			},
			{ At = P(0, 3.55), Size = 8.2, Alpha = 0.6, Color = rgb(255, 150, 10), Back = -1.2 },
			{
				At = P(0, 3.55),
				Size = 9.4,
				Tex = _CorruptEngine2.SigB,
				Quad = 2,
				Alpha = 0.74,
				Color = rgb(255, 196, 70),
				Spin = 9,
				Back = -1.4,
			},
			{
				At = P(0, 7.3),
				Size = 2.6,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.2,
				Color = rgb(255, 250, 220),
				Spin = -24,
				Back = 0.4,
			},
		},
		Move = {
			{ G = "Sun", K = "spin", P = P(0, 3.55), Rate = 0.4, Beat = 0.16 },
			{ G = "Crown", K = "float", D = P(0, 1.45), Amp = 0.09, Snap = 0.05, Tilt = 0.05 },
			{ G = "Star1", K = "float", P = P(1.75, 6.2), D = P(0.7, 1.4), Amp = 0.15, Snap = 0.24, Tilt = 0.5 },
			{ G = "Star2", K = "float", P = P(-1.62, 6.5), D = P(-0.7, 1.4), Amp = 0.15, Snap = 0.26, Tilt = 0.5 },
			{ G = "Star3", K = "float", P = P(3.1, 5.75), D = P(1, 1.2), Amp = 0.17, Snap = 0.3, Tilt = 0.5 },
			{ G = "Star4", K = "float", P = P(-3.05, 5.6), D = P(-1, 1.2), Amp = 0.17, Snap = 0.3, Tilt = 0.5 },
			{ G = "Star5", K = "float", P = P(0.95, 7.25), D = P(0.4, 1.5), Amp = 0.16, Snap = 0.3, Tilt = 0.5 },
			{ G = "Star6", K = "float", P = P(-0.98, 7.5), D = P(-0.4, 1.5), Amp = 0.16, Snap = 0.3, Tilt = 0.5 },
		},
		Build = function(data, data2)
			local result = Q({ { 0, 1.7 }, { 0.05, 3.4 }, { -0.04, 5.2 }, { 0, 7.4 } })
			for _, out in { 1, -1 } do
				local result2 = Q({
					{ out * 0.5, 2.5 },
					{ out * 0.98, 3.9 },
					{ out * 0.84, 4.9 },
					{ out * 0.48, 6 },
					{ 0, 7.4 },
					Out = -out,
				})
				local result3 = Q({
					{ out * 0.4, 1.8 },
					{ out * 1.3, 2.2 },
					{ out * 2.05, 3 },
					{ out * 2.3, 4 },
					{ out * 2.6, 4.9 },
					{ out * 3.1, 4.85 },
					{ out * 3.25, 4.2 },
					Out = -out,
				})
				local result4 = Q({
					{ out * 0.3, 1.8 },
					{ out * 1.02, 2.2 },
					{ out * 1.68, 2.95 },
					{ out * 1.98, 3.95 },
					{ out * 2.42, 4.7 },
					{ out * 2.95, 4.62 },
					Out = out,
				})
				data2.burn(data, result3, { Size = 1.15, Rate = 5.5, Soot = 2.5, Lean = 0.65 })
				data2.burn(data, result2, { Size = 1, Rate = 5, Soot = 2, Lean = 0.8 })
				data2.flow(data, result4, { W = 0.46, W1 = 0.26, Speed = 2.4 })
				data2.flow(data, result2, { W = 0.32, W1 = 0.18, Glow = false })
				data2.runner(data, result4, { Dur = 1.5, Ph = if out == 1 then 0 else 0.5, W = 0.5, Glow = 1.2 })
			end
			data2.flow(data, result, { W = 0.5, W1 = 0.25, Speed = 3 })
			data2.runner(data, result, { Dur = 1.1, W = 0.55, Glow = 1.35 })
			data2.ribbons(data, result, 1.05, 1.15)
			data2.corona(data, P(0, 2.02), { R = 0.55, N = 8, Size = 0.8, Rate = 4.5 })
			data2.flames(data, P(0, 6.7), { Size = 1, Rate = 0.8 })
			data2.orbit(data, P(0, 1), { N = 3, R = 1.55, Step = 0.16, W = 0.24, Tilt = 0.16, Speed = 1.5, Star = 0.8 })
			data2.haze(data, { P(0, 3.4000000000000004), P(2, 3.2), P(-2, 3.2) }, {
				Size = 1.25,
				Rate = 5,
				Embers = 16,
			})

			for _, v in {
				H(1.9779999999999998, 4.018999999999999, 0),
				H(-1.9779999999999998, 4.018999999999999, 0),
				P(0, 1.2),
			} do
				data.emit(data2.put(data, "KStar", CFrame.new(v * data.s)), "spark", {
					Name = "Stars",
					Texture = Kit.Tex.Star4,
					Color = cs(0, data.C.white, 0.5, rgb(255, 216, 96), 1, data.C.main),
					Size = ns(0, 0, 0.3, 0.44, 1, 0),
					Lifetime = newNumberRange(0.8, 1.5),
					Speed = newNumberRange(0.2, 1),
					Spread = 180,
					Rate = 6,
					Brightness = 4,
					RotSpeed = newNumberRange(-60, 60),
				})
			end
			data2.toll(data, P(0, 3.55), {
				Atlas = data2.SigB,
				Quad = 2,
				From = 1.6,
				To = 8.5,
				Period = 1.9,
				Life = 1.05,
				Alpha = 0.34,
				Turn = 22,
			})
		end,
	},
	Flight = {
		StreamW = 2, BodyW = 1.05, Length = 10, EdgeColor = rgb(255, 130, 0),
		Ribbons = {
			{ Name = "Gold", Color = color, Width = 0.46, Period = 0.5, Spin = 9, Arc = 2, Radius = 0.85, Lag = 1.4 },
			{
				Name = "Ivory",
				Color = cs(0, rgb(255, 255, 250), 0.4, rgb(255, 236, 170), 1, rgb(255, 150, 20)),
				Width = 0.46,
				Period = 0.5,
				Spin = 9,
				Arc = 2,
				Radius = 0.85,
				Phase = 0.5,
				Lag = 1.4,
			},
		},
		Emitters = {
			{
				Name = "Stars",
				Texture = Kit.Tex.Star4,
				Color = cs(0, rgb(255, 255, 250), 0.5, rgb(255, 214, 80), 1, rgb(255, 130, 0)),
				Size = ns(0, 0.6, 1, 0),
				Lifetime = newNumberRange(0.5, 1.1),
				Speed = newNumberRange(1, 5),
				Direction = Back,
				Spread = 45,
				Rate = 34,
				Brightness = 4,
				RotSpeed = newNumberRange(-90, 90),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = SigB,
				Quad = 2,
				Size = 4.2,
				Color = rgb(255, 196, 60),
				Every = 0.14,
				Life = 0.5,
				Max = 6,
				Alpha = 0.2,
				Spin = 130,
			})
		end,
	},
	Impact = {
		Duration = 3, FlashSize = 8, StarSize = 8, Rings = 4, RingSize = 16,
		RingColors = { rgb(255, 253, 234), rgb(255, 200, 50), rgb(255, 150, 16), rgb(255, 236, 160) }, LightPeak = 5.5,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 2,
				Size = 15,
				Color = rgb(255, 196, 50),
				Spin = 14,
				Draw = 0.26,
				From = 0.1,
				To = 1,
				Alpha = 0.03,
				Hold = 1.6,
				Out = 2.7,
			},
			{
				Atlas = SigB,
				Quad = 1,
				Size = 9.5,
				Color = rgb(255, 240, 180),
				Spin = -30,
				Draw = 0.36,
				From = 1.6,
				Alpha = 0.15,
				Hold = 1.4,
				Out = 2.4,
			},
		},
		Pillar = { Height = 24, Width = 2, Color = rgb(255, 206, 80) },
		Bursts = {
			{
				Name = "Coins",
				Texture = Kit.Tex.Star4,
				Color = cs(0, rgb(255, 255, 246), 0.4, rgb(255, 210, 70), 1, rgb(230, 110, 0)),
				Size = ns(0, 0.9, 1, 0),
				Lifetime = newNumberRange(0.8, 1.6),
				Speed = newNumberRange(14, 28),
				Spread = 80,
				Burst = 36,
				Drag = 1.8,
				Acceleration = Vector3.new(0, -8, 0),
				Brightness = 4,
				RotSpeed = newNumberRange(-90, 90),
			},
		},
		Extra = function(p, p2)
			p2.rays(p, {
				N = 14,
				Len = 10,
				Width = 0.6,
				Colors = { rgb(255, 236, 150), rgb(255, 190, 40), rgb(255, 253, 234) },
				Tilt = 1.1,
			})
			p2.chunks(p, {
				N = 8,
				Size = 0.5,
				Colors = { rgb(255, 206, 84), rgb(255, 247, 226) },
				Material = Enum.Material.SmoothPlastic,
				Speed = { 6, 12 },
				Up = { 12, 18 },
				Life = 1.2,
			})
		end,
	},
})