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
	Name = "Devourer",
	Colors = {
		deep = rgb(196, 22, 0),
		main = rgb(255, 90, 8),
		hot = rgb(255, 208, 104),
		white = rgb(255, 246, 214),
		sootA = rgb(16, 8, 10),
		sootB = rgb(2, 1, 3),
		sootC = rgb(54, 24, 20),
		bolt = rgb(255, 214, 130),
		le = 0.75,
	},
	Points = { Core = P(0, 3.55), Root = H(0, 1.0090000000000001, 0), Tip = P(0, 8.1) },
	Idle = {
		Heart = { Beat = 2.2 }, Shaft = { W = 1.05, To = 1.1 }, Light = { Range = 19, Bright = 2.1 },
		Glows = {
			{ Size = 8.4, Alpha = 0.38, Back = -0.7 },
			{ Size = 6.2, Alpha = 0.3, Color = rgb(255, 190, 90), Back = -0.6 },
			{
				At = H(0.7924896418890932, 3.8295608786210864, 0),
				G = "Beads",
				Size = 3.6,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.05,
				Color = rgb(255, 246, 220),
				Spin = 20,
				Back = 0.5,
			},
			{ Size = 12, Tex = _CorruptEngine2.SigB, Quad = 1, Alpha = 0.72, Spin = -9, Back = -1.7 },
		},
		Move = {
			{ G = "Corona", K = "spin", P = P(0, 3.55), Rate = 0.55, Beat = 0.22 },
			{ G = "Beads", K = "spin", P = P(0, 3.55), Rate = -0.35 },
			{ G = "Rock1", K = "float", P = P(1.25, 7.1), D = P(0.6, 1.3), Amp = 0.14, Snap = -0.24, Tilt = 0.4 },
			{ G = "Rock2", K = "float", P = P(-1.4, 6.8), D = P(-0.6, 1.3), Amp = 0.14, Snap = -0.24, Tilt = 0.4 },
			{ G = "Rock3", K = "float", P = P(2.2, 6.5), D = P(0.9, 1.2), Amp = 0.16, Snap = -0.3, Tilt = 0.4 },
			{ G = "Rock4", K = "float", P = P(-2.35, 6.25), D = P(-0.9, 1.2), Amp = 0.16, Snap = -0.3, Tilt = 0.4 },
			{ G = "Rock5", K = "float", P = P(3.3, 5.75), D = P(1, 1), Amp = 0.16, Snap = -0.34, Tilt = 0.4 },
			{ G = "Rock6", K = "float", P = P(-3.4, 5.5), D = P(-1, 1), Amp = 0.16, Snap = -0.34, Tilt = 0.4 },
		},
		Build = function(p, data)
			local rad = math.rad
			local function ARC(p, p2, p3, limit, out)
				local list = { Out = out }

				for i = 0, limit do
					local angle = rad(p2 + (p3 - p2) * i / limit)
					list[i + 1] = { p * math.sin(angle), 3.55 + p * math.cos(angle) }
				end

				return Q(list)
			end
			local result = ARC(1.5, -4, 184, 8, -1)
			local result2 = ARC(1.5, 176, 364, 8, -1)
			local result3 = ARC(2.5, 10, 350, 12, -1)
			data.burn(p, result, {
				Size = 2,
				Rate = 8,
				Soot = 6,
				Lean = 0.4,
				Step = 0.8,
				Taper = false,
			})
			data.burn(p, result2, { Size = 2, Rate = 8, Soot = 6, Lean = 0.4, Step = 0.8, Taper = false })
			data.flow(p, result, { W = 0.7, W1 = 0.7, Speed = 2.6 })
			data.flow(p, result2, { W = 0.7, W1 = 0.7, Speed = 2.6 })
			data.flow(p, result3, { W = 0.4, W1 = 0.4, Speed = 3, Glow = false })
			for i = 0, 2 do
				data.runner(p, result3, { Dur = 2.2, Ph = i / 3, W = 0.6, Len = 0.13, Glow = 1.3 })
			end
			for _, v in { 1, -1 } do
				local result4 = Q({
					{ v * 0.5, 1 },
					{ v * 1.75, 1.05 },
					{ v * 3, 1.95 },
					{ v * 3.65, 3.5 },
					{ v * 3.1, 4.95 },
					Out = -v,
				})
				data.burn(p, result4, { Size = 1.3, Rate = 6, Soot = 5, Lean = 0.6 })
				data.flow(p, result4, { W = 0.36, W1 = 0.2, Glow = false })
				data.runner(p, result4, { Dur = 1.6, Ph = if v == 1 then 0 else 0.5, W = 0.42 })
			end
			local result4 = Q({ { -0.5, 5.6 }, { -0.4, 6.6 }, { 0, 8.05 }, Out = 1 })
			local result5 = Q({ { 0.5, 5.6 }, { 0.4, 6.6 }, { 0, 8.05 }, Out = -1 })
			local result6 = Q({ { 0, 4.9 }, { 0.04, 6.2 }, { 0, 8.05 } })
			data.burn(p, result4, { Size = 1.1, Rate = 6, Soot = 4, Lean = 0.7 })
			data.burn(p, result5, { Size = 1.1, Rate = 6, Soot = 4, Lean = 0.7 })
			data.flow(p, result6, { W = 0.5, W1 = 0.22 })
			data.runner(p, result6, { Dur = 1, W = 0.5, Glow = 1.2 })
			data.ribbons(p, result6, 0.9, 1.1)
			data.orbit(p, P(0, 3.55), { N = 2, R = 2, Step = 0.2, W = 0.34, Tilt = 0.8, Speed = 1.8, Star = 1.1 })
			data.haze(p, { P(0, 5.2), P(2.6, 3.4000000000000004), P(-2.6, 3.4) }, { Size = 1.6, Rate = 6, Embers = 18 })
			data.bolts(p, {
				N = 2,
				Every = { 0.35, 1.1 },
				Jag = 0.18,
				Pick = function(object: Random)
					local angle = object:NextNumber(0, 6.283)
					return
						P(math.sin(angle) * 1.3, math.cos(angle) * 1.3 + 3.55),
						P(math.sin(angle + 0.25) * 2.9, math.cos(angle + 0.25) * 2.9 + 3.55)
				end,
			})
			data.toll(p, P(0, 3.55), {
				Atlas = data.SigB,
				Quad = 1,
				From = 2.4,
				To = 11,
				Period = 2.2,
				Life = 1.2,
				Alpha = 0.3,
			})
		end,
	},
	Flight = {
		StreamW = 2.6, BodyW = 1.35, Length = 11, EdgeColor = rgb(255, 40, 0),
		Ribbons = {
			{
				Name = "Sun",
				Color = cs(0, rgb(255, 250, 226), 0.35, rgb(255, 160, 40), 1, rgb(200, 16, 0)),
				Width = 0.55,
				Period = 0.55,
				Spin = 8,
				Arc = 2.1,
				Radius = 1,
				Lag = 1.5,
			},
			{
				Name = "Moon",
				Color = cs(0, rgb(255, 120, 30), 0.3, rgb(120, 14, 0), 1, rgb(20, 0, 0)),
				Width = 0.55,
				Period = 0.55,
				Spin = 8,
				Arc = 2.1,
				Radius = 1,
				Phase = 0.5,
				Lag = 1.5,
			},
		},
		Emitters = {
			{
				Name = "Embers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 236, 170), 0.5, rgb(255, 90, 10), 1, rgb(160, 10, 0)),
				Size = ns(0, 0.5, 1, 0),
				Lifetime = newNumberRange(0.5, 1),
				Speed = newNumberRange(2, 7),
				Direction = Back,
				Spread = 40,
				Rate = 32,
				Brightness = 3,
			},
			{
				Name = "Night",
				Mobile = false,
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(8, 4, 6)),
				Size = ns(0, 1.1, 1, 2.8),
				Transparency = ns(0, 0.35, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(0.5, 2),
				Direction = Back,
				Spread = 22,
				Rate = 16,
				RotSpeed = newNumberRange(-80, 80),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = SigB,
				Quad = 1,
				Size = 5,
				Color = rgb(255, 140, 30),
				Every = 0.14,
				Life = 0.5,
				Max = 6,
				Alpha = 0.15,
				Spin = 120,
			})
		end,
	},
	Impact = {
		Duration = 3.6, FlashSize = 9, StarSize = 7.4, Rings = 4, RingSize = 20,
		RingColors = { rgb(255, 246, 214), rgb(255, 90, 8), rgb(196, 22, 0), rgb(255, 208, 104) }, LightPeak = 6,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 1,
				Size = 18,
				Color = rgb(255, 130, 24),
				Spin = 14,
				Draw = 0.3,
				From = 1.6,
				To = 1,
				Alpha = 0.03,
				Hold = 2,
				Out = 3.2,
			},
			{
				Atlas = SigB,
				Quad = 0,
				Size = 9,
				Color = rgb(255, 60, 0),
				Spin = 0,
				Draw = 0.4,
				From = 0.2,
				Alpha = 0.15,
				Hold = 1.8,
				Out = 2.9,
			},
		},
		Pillar = { Height = 24, Width = 2.4, Color = rgb(255, 120, 24) },
		Bursts = {
			{
				Name = "Embers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 250, 216), 0.4, rgb(255, 120, 16), 1, rgb(170, 10, 0)),
				Size = ns(0, 0.75, 1, 0),
				Lifetime = newNumberRange(0.9, 1.7),
				Speed = newNumberRange(14, 28),
				Spread = 78,
				Burst = 38,
				Drag = 1,
				Acceleration = Vector3.new(0, -14, 0),
				Brightness = 3.5,
			},
			{
				Name = "Night",
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(8, 4, 6)),
				Size = ns(0, 2.6, 1, 8.5),
				Transparency = ns(0, 0.25, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(1.1, 1.9),
				Speed = newNumberRange(4, 8),
				Spread = 86,
				Burst = 11,
				Drag = 1.5,
				RotSpeed = newNumberRange(-50, 50),
				Delay = 0.05,
			},
		},
		Extra = function(p, data)
			data.spikes(p, {
				N = 9,
				R = { 2.4, 4 },
				H = { 2, 3.8 },
				W = 0.7,
				Colors = { rgb(30, 20, 24), rgb(255, 90, 10), rgb(44, 30, 34) },
				Material = Enum.Material.SmoothPlastic,
				Lean = 0.5,
				Rise = 0.14,
				Hold = 1.7,
				Sink = 2.9,
			})
			data.shell(p, { Color = rgb(20, 4, 0), R0 = 1, R1 = 8, T0 = 0.02, T1 = 0.55, Alpha = 0.2 })
			data.rays(p, { N = 12, Len = 10, Width = 0.7, Colors = { rgb(255, 208, 104), rgb(255, 60, 0) }, Tilt = 1 })
		end,
	},
})