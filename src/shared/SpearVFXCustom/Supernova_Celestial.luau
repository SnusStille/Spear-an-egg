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
	Name = "Supernova",
	Colors = {
		deep = rgb(104, 34, 224),
		main = rgb(226, 84, 240),
		hot = rgb(255, 214, 250),
		white = rgb(255, 254, 240),
		sootA = rgb(70, 30, 130),
		sootB = rgb(22, 10, 60),
		sootC = rgb(130, 60, 190),
		bolt = rgb(255, 214, 255),
		le = 0.9,
	},
	Points = { Core = P(0, 3.25), Root = H(0, 1.0090000000000001, 0), Tip = P(0, 7.2) },
	Idle = {
		Heart = { Beat = 2 }, Shaft = { W = 0.85, To = 1 }, Light = { Range = 17, Bright = 2 },
		Glows = {
			{ Size = 6, Alpha = 0.42 },
			{ Size = 2.6, Alpha = 0.05, Color = rgb(255, 246, 226), Back = 0.7 },
			{
				Size = 5.6,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.3,
				Color = rgb(255, 230, 250),
				Spin = 16,
				Back = 0.75,
			},
			{
				Size = 3.6,
				Tex = _CorruptEngine2.Tex.Star,
				Alpha = 0.35,
				Color = rgb(130, 214, 255),
				Spin = -28,
				Back = 0.8,
			},
			{ Size = 10, Tex = _CorruptEngine2.SigB, Quad = 2, Alpha = 0.76, Spin = 7, Back = -1.5 },
		},
		Move = {
			{ G = "Star", K = "spin", P = P(0, 3.25), Rate = -0.7, Beat = 0.35 },
			{ G = "Orbit1", K = "disc", P = P(0, 3.25), Axis = Vector3.new(0.139, -0.94, -0.312), Rate = 1.5 },
			{ G = "Orbit2", K = "disc", P = P(0, 3.25), Axis = Vector3.new(-0.135, -0.951, -0.278), Rate = -1.05 },
			{
				G = "Bit1",
				K = "float",
				P = P(0.95, 6.099999999999999),
				D = P(0.6, 1.4),
				Amp = 0.14,
				Snap = 0.24,
				Tilt = 0.4,
			}, { G = "Bit2", K = "float", P = P(-1.05, 6.4), D = P(-0.6, 1.4), Amp = 0.14, Snap = 0.24, Tilt = 0.4 },
			{ G = "Bit3", K = "float", P = P(1.75, 6), D = P(0.9, 1.3), Amp = 0.16, Snap = 0.3, Tilt = 0.4 },
			{ G = "Bit4", K = "float", P = P(-1.9, 5.85), D = P(-0.9, 1.3), Amp = 0.16, Snap = 0.3, Tilt = 0.4 },
			{ G = "Bit5", K = "float", P = P(0.55, 7.2), D = P(0.3, 1.5), Amp = 0.16, Snap = 0.3, Tilt = 0.4 },
			{ G = "Bit6", K = "float", P = P(-0.5, 7.5), D = P(-0.3, 1.5), Amp = 0.16, Snap = 0.3, Tilt = 0.4 },
		},
		Build = function(data, data2)
			local result = Q({ { 0, 1.5 }, { 0.05, 3.2 }, { -0.04, 5 }, { 0, 7.15 } })
			for _, out in { 1, -1 } do
				local result2 = Q({
					{ out * 0.4, 1 },
					{ out * 1.45, 1.1 },
					{ out * 2.45, 1.95 },
					{ out * 2.95, 3.2 },
					{ out * 2.5, 4.55 },
					{ out * 1.5, 5.35 },
					Out = -out,
				})
				local result3 = Q({
					{ out * 0.4, 1.35 },
					{ out * 1.2, 1.55 },
					{ out * 1.9, 2.3 },
					{ out * 2.05, 3.3 },
					{ out * 1.75, 4.4 },
					{ out * 1.42, 5.2 },
					Out = out,
				})
				data2.burn(data, result2, { Size = 1.35, Rate = 6.5, Soot = 4, Lean = 0.5 })
				data2.burn(data, result3, { Size = 0.75, Rate = 4.5, Lean = 0.4, Step = 0.85 })
				data2.flow(data, result3, { W = 0.48, W1 = 0.26, Speed = 2.6 })
				data2.flow(data, result2, { W = 0.36, W1 = 0.2, Glow = false })
				data2.runner(data, result2, { Dur = 1.7, Ph = if out == 1 then 0 else 0.5, W = 0.5, Glow = 1.2 })
			end
			data2.flow(data, result, { W = 0.55, W1 = 0.25 })
			data2.runner(data, result, { Dur = 1.2, W = 0.55, Glow = 1.3 })
			data2.ribbons(data, result, 1, 1.15)
			data2.corona(data, P(0, 3.25), { R = 0.7, N = 10, Size = 1.1, Rate = 5.5 })
			data2.orbit(data, P(0, 3.25), {
				N = 3,
				R = 1.7,
				Step = 0.16,
				W = 0.3,
				Tilt = 0.75,
				Speed = 2,
				Star = 1.1,
			})
			data2.flames(data, P(0, 6.3), { Size = 1, Rate = 0.8 })
			data2.haze(data, { P(0, 3.2), P(2.2, 3), P(-2.2, 3) }, { Size = 1.4, Rate = 6, Embers = 12 })
			for _, v in { P(1.6, 5), P(-1.6, 5), P(0, 2) } do
				data.emit(data2.put(data, "GStar", CFrame.new(v * data.s)), "spark", {
					Name = "Stars",
					Texture = Kit.Tex.Star4,
					Color = cs(0, data.C.white, 0.5, rgb(130, 214, 255), 1, data.C.main),
					Size = ns(0, 0, 0.3, 0.42, 1, 0),
					Lifetime = newNumberRange(0.8, 1.5),
					Speed = newNumberRange(0.2, 1),
					Spread = 180,
					Rate = 6,
					Brightness = 4,
					RotSpeed = newNumberRange(-60, 60),
				})
			end
			data2.toll(data, P(0, 3.25), {
				Atlas = data2.SigB,
				Quad = 2,
				From = 1.2,
				To = 9,
				Period = 2,
				Life = 1.1,
				Alpha = 0.3,
			})
			data2.bolts(data, {
				N = 2,
				Every = { 0.4, 1.2 },
				Jag = 0.16,
				Pick = function(object: Random)
					local angle = object:NextNumber(0, 6.283)
					return P(0, 3.25), P(math.sin(angle) * 1.9, math.cos(angle) * 1.9 + 3.25)
				end,
			})
		end,
	},
	Flight = {
		StreamW = 2.3, BodyW = 1.2, Length = 10.5, EdgeColor = rgb(120, 60, 255),
		Ribbons = {
			{
				Name = "Nova",
				Color = cs(0, rgb(255, 254, 240), 0.4, rgb(240, 110, 240), 1, rgb(90, 20, 200)),
				Width = 0.48,
				Period = 0.55,
				Spin = 8,
				Arc = 2,
				Radius = 0.85,
				Lag = 1.4,
			},
			{
				Name = "Sky",
				Color = cs(0, rgb(240, 252, 255), 0.4, rgb(110, 200, 255), 1, rgb(30, 40, 190)),
				Width = 0.48,
				Period = 0.55,
				Spin = 8,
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
				Color = cs(0, rgb(255, 255, 255), 0.5, rgb(255, 180, 250), 1, rgb(120, 60, 255)),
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
				Size = 4.6,
				Color = rgb(240, 150, 255),
				Every = 0.14,
				Life = 0.5,
				Max = 6,
				Alpha = 0.15,
				Spin = 130,
			})
		end,
	},
	Impact = {
		Duration = 3.4, FlashSize = 9, StarSize = 8, Rings = 4, RingSize = 18,
		RingColors = { rgb(255, 254, 240), rgb(226, 84, 240), rgb(120, 206, 255), rgb(104, 34, 224) }, LightPeak = 6,
		Sigils = {
			{
				Atlas = SigB,
				Quad = 2,
				Size = 17,
				Color = rgb(240, 140, 255),
				Spin = 12,
				Draw = 0.3,
				From = 0.1,
				To = 1,
				Alpha = 0.03,
				Hold = 1.9,
				Out = 3,
			},
			{
				Atlas = SigB,
				Quad = 1,
				Size = 11,
				Color = rgb(130, 214, 255),
				Spin = -30,
				Draw = 0.4,
				From = 1.6,
				Alpha = 0.15,
				Hold = 1.6,
				Out = 2.7,
			},
		},
		Pillar = { Height = 22, Width = 2.2, Color = rgb(240, 150, 255) },
		Bursts = {
			{
				Name = "Stars",
				Texture = Kit.Tex.Star4,
				Color = cs(0, rgb(255, 255, 255), 0.4, rgb(255, 160, 250), 1, rgb(90, 60, 255)),
				Size = ns(0, 0.9, 1, 0),
				Lifetime = newNumberRange(0.8, 1.6),
				Speed = newNumberRange(14, 28),
				Spread = 80,
				Burst = 36,
				Drag = 1.8,
				Acceleration = Vector3.new(0, -6, 0),
				Brightness = 4,
				RotSpeed = newNumberRange(-90, 90),
			},
		},
		Extra = function(p, p2)
			p2.rays(p, {
				N = 14,
				Len = 10,
				Width = 0.6,
				Colors = { rgb(255, 214, 250), rgb(120, 206, 255), rgb(170, 90, 255) },
				Tilt = 1.1,
			})
			p2.shell(p, { Color = rgb(236, 130, 255), R0 = 1, R1 = 9, T0 = 0.02, T1 = 0.6, Alpha = 0.3 })
		end,
	},
})