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
	Name = "FrostMonarch",
	Colors = {
		deep = rgb(20, 96, 226),
		main = rgb(84, 200, 255),
		hot = rgb(204, 246, 255),
		white = rgb(255, 255, 255),
		sootA = rgb(120, 176, 226),
		sootB = rgb(60, 104, 170),
		sootC = rgb(190, 224, 250),
		bolt = rgb(214, 246, 255),
		le = 0.85,
	},
	Points = { Core = P(0, 3.05), Root = H(0, 1.0090000000000001, 0), Tip = P(0, 7.1) },
	Idle = {
		Heart = { Beat = 2.4 }, Shaft = { W = 0.8, To = 0.95 }, Light = { Range = 14, Bright = 1.5 },
		Glows = {
			{ Size = 5.4, Alpha = 0.5 },
			{ Size = 2.2, Alpha = 0.35, Color = rgb(230, 250, 255), Back = 0.5 },
			{
				At = P(0, 6.6),
				Size = 2.6,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.3,
				Color = rgb(236, 252, 255),
				Spin = 18,
				Back = 0.4,
			},
			{ Size = 8.6, Tex = _CorruptEngine2.SigB, Quad = 2, Alpha = 0.74, Spin = -8, Back = -1.3 },
		},
		Move = {
			{ G = "Flake", K = "spin", P = P(0, 3.05), Rate = 0.42, Beat = 0.16 },
			{ G = "Crown", K = "float", D = P(0, 1.45), Amp = 0.05, Snap = 0.05, Tilt = 0.03 },
			{ G = "Ice1", K = "float", P = P(1.5, 5), D = P(0.8, 1.2), Amp = 0.12, Snap = 0.16, Tilt = 0.25 },
			{ G = "Ice2", K = "float", P = P(-1.45, 5.3), D = P(-0.8, 1.2), Amp = 0.12, Snap = 0.16, Tilt = 0.25 },
			{ G = "Ice3", K = "float", P = P(2.35, 4.35), D = P(1, 0.9), Amp = 0.14, Snap = 0.2, Tilt = 0.3 },
			{ G = "Ice4", K = "float", P = P(-2.5, 4.5), D = P(-1, 0.9), Amp = 0.14, Snap = 0.2, Tilt = 0.3 },
			{ G = "Ice5", K = "float", P = P(0.95, 6.4), D = P(0.5, 1.3), Amp = 0.14, Snap = 0.22, Tilt = 0.3 },
			{ G = "Ice6", K = "float", P = P(-0.9, 6.75), D = P(-0.5, 1.3), Amp = 0.14, Snap = 0.22, Tilt = 0.3 },
		},
		Build = function(data, data2)
			local rad = math.rad
			local function ARC(p, p2, p3, limit, out)
				local list = { Out = out }

				for i = 0, limit do
					local angle = rad(p2 + (p3 - p2) * i / limit)
					list[i + 1] = { p * math.sin(angle), 3.05 + p * math.cos(angle) }
				end

				return Q(list)
			end
			local result = Q({ { -0.5, 2 }, { -0.56, 3.6 }, { -0.4, 5.3 }, { 0, 7.05 }, Out = 1 })
			local result2 = Q({ { 0.5, 2 }, { 0.56, 3.6 }, { 0.4, 5.3 }, { 0, 7.05 }, Out = -1 })
			local result3 = Q({ { 0, 1.5 }, { 0.05, 3.2 }, { -0.03, 5 }, { 0, 7 } })
			local result4 = ARC(2.1, -168, 168, 10, -1)
			local result5 = ARC(3.05, -150, 150, 10, -1)
			data2.burn(data, result, { Size = 1.05, Rate = 5, Soot = 3, Lean = 0.7 })
			data2.burn(data, result2, { Size = 1.05, Rate = 5, Soot = 3, Lean = 0.7 })
			data2.burn(data, result5, { Size = 1, Rate = 4.5, Soot = 3, Lean = 0.5, Step = 1, Taper = false })
			data2.flow(data, result, { W = 0.34, W1 = 0.18 })
			data2.flow(data, result2, { W = 0.34, W1 = 0.18 })
			data2.flow(data, result4, { W = 0.42, W1 = 0.42, Speed = 1.8 })
			data2.flow(data, result3, { W = 0.5, W1 = 0.25, Speed = 2 })
			data2.runner(data, result3, { Dur = 1.7, W = 0.5, Glow = 1.1 })

			for i = 0, 1 do
				data2.runner(data, result4, { Dur = 2.6, Ph = i / 2, W = 0.5, Len = 0.16, Glow = 1.2 })
			end
			data2.ribbons(data, result3, 0.95, 1.1)
			data2.corona(data, P(0, 3.05), { R = 0.6, N = 8, Size = 0.8, Rate = 4 })
			data2.flames(data, P(0, 6.2), { Size = 0.9, Rate = 0.7 })
			data2.orbit(data, P(0, 3.05), { N = 2, R = 1.25, Step = 0.12, W = 0.26, Tilt = 0.6, Speed = 1.8, Star = 1 })
			data2.haze(data, { P(0, 2.2), P(1.9, 3.4000000000000004), P(-1.9, 3.4) }, {
				Size = 1.35,
				Rate = 6,
				Embers = 6,
			})
			for _, v in { P(1.9, 2.4), P(-1.9, 2.4), P(0, 4.6) } do
				data.emit(data2.put(data, "GSnow", CFrame.new(v * data.s)), "spark", {
					Name = "Snow",
					Texture = Kit.Tex.Star4,
					Color = cs(0, data.C.white, 1, data.C.main),
					Size = ns(0, 0, 0.25, 0.3, 1, 0.05),
					Lifetime = newNumberRange(1.1, 1.9),
					Speed = newNumberRange(0.3, 1.1),
					Spread = 180,
					Acceleration = Vector3.new(0, -1.6, 0),
					RotSpeed = newNumberRange(-120, 120),
					Rate = 5,
					Brightness = 3,
					Free = true,
				})
			end
			data2.toll(data, P(0, 3.05), {
				Atlas = data2.SigB,
				Quad = 2,
				From = 1.5,
				To = 8,
				Period = 2.4,
				Life = 1.3,
				Alpha = 0.35,
			})
		end,
	},
	Flight = {
		StreamW = 2, BodyW = 1, Length = 8.5, EdgeColor = rgb(60, 150, 255),
		Ribbons = {
			{
				Name = "Aurora",
				Color = cs(0, rgb(255, 255, 255), 0.4, rgb(120, 224, 255), 1, rgb(20, 80, 220)),
				Width = 0.4,
				Period = 0.6,
				Spin = 7,
				Arc = 1.9,
				Radius = 0.75,
				Lag = 1.4,
			},
			{
				Name = "Dawn",
				Color = cs(0, rgb(255, 250, 226), 0.4, rgb(240, 214, 140), 1, rgb(60, 130, 230)),
				Width = 0.3,
				Period = 0.6,
				Spin = 7,
				Arc = 1.7,
				Radius = 0.6,
				Phase = 0.5,
				Lag = 1.4,
			},
		},
		Emitters = {
			{
				Name = "Snow",
				Texture = Kit.Tex.Star4,
				Color = cs(0, rgb(255, 255, 255), 1, rgb(110, 206, 255)),
				Size = ns(0, 0.5, 1, 0),
				Lifetime = newNumberRange(0.5, 1),
				Speed = newNumberRange(1, 5),
				Direction = Back,
				Spread = 40,
				Rate = 30,
				Brightness = 3,
				RotSpeed = newNumberRange(-160, 160),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = SigB,
				Quad = 2,
				Size = 4.4,
				Color = rgb(170, 230, 255),
				Every = 0.15,
				Life = 0.5,
				Max = 6,
				Alpha = 0.2,
				Spin = 90,
			})
		end,
	},
	Impact = {
		Duration = 3, FlashSize = 6.5, StarSize = 5.6, Rings = 3, RingSize = 15,
		RingColors = { rgb(204, 246, 255), rgb(84, 200, 255), rgb(240, 214, 140) }, LightPeak = 4.4,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 2,
				Size = 15,
				Color = rgb(150, 226, 255),
				Spin = 12,
				Draw = 0.3,
				From = 0.2,
				To = 1,
				Alpha = 0.05,
				Hold = 1.7,
				Out = 2.7,
			},
		},
		Bursts = {
			{
				Name = "Snow",
				Texture = Kit.Tex.Star4,
				Color = cs(0, rgb(255, 255, 255), 1, rgb(96, 200, 255)),
				Size = ns(0, 0.7, 1, 0),
				Lifetime = newNumberRange(0.9, 1.6),
				Speed = newNumberRange(9, 20),
				Spread = 80,
				Burst = 30,
				Drag = 1.8,
				Acceleration = Vector3.new(0, -7, 0),
				Brightness = 3,
				RotSpeed = newNumberRange(-160, 160),
			},
			{
				Name = "Mist",
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(196, 228, 250)),
				Size = ns(0, 2, 1, 7),
				Transparency = ns(0, 0.55, 1, 1),
				LightEmission = 0.2,
				Lifetime = newNumberRange(1, 1.7),
				Speed = newNumberRange(3, 7),
				Spread = 88,
				Burst = 8,
				Drag = 1.5,
				RotSpeed = newNumberRange(-40, 40),
				Delay = 0.05,
			},
		},
		Extra = function(p, p2)
			p2.spikes(p, {
				N = 11,
				R = { 1.8, 3.6 },
				H = { 2, 4.2 },
				W = 0.7,
				Colors = { rgb(150, 220, 255), rgb(226, 246, 255), rgb(90, 170, 240) },
				Material = Enum.Material.SmoothPlastic,
				Lean = 0.4,
				Rise = 0.16,
				Hold = 1.6,
				Sink = 2.5,
			})
		end,
	},
})