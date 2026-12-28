local _CorruptEngine2 = require(script.Parent:WaitForChild("_CorruptEngine2"))
local Kit, H = _CorruptEngine2.Kit, _CorruptEngine2.H
local rgb, ns, cs, newNumberRange = Kit.rgb, Kit.ns, Kit.cs, NumberRange.new
local SigA, SigB, Back = _CorruptEngine2.SigA, _CorruptEngine2.SigB, Enum.NormalId.Back
return _CorruptEngine2.Make({
	Name = "Veyroth",
	Colors = {
		deep = rgb(170, 74, 0),
		main = rgb(255, 160, 30),
		hot = rgb(255, 224, 130),
		white = rgb(255, 248, 224),
		sootA = rgb(22, 10, 32),
		sootB = rgb(5, 2, 9),
		sootC = rgb(58, 28, 78),
		bolt = rgb(255, 226, 150),
		le = 0.7,
	},
	Points = { Core = H(0, 1.95), Root = H(0, 1.2), Tip = H(0, 7.6) },
	Idle = {
		Heart = { Beat = 2.6 }, Shaft = { W = 0.9, To = 1.2 }, Light = { Range = 17, Bright = 1.9 },
		Glows = {
			{ Size = 4.6, Alpha = 0.36, Back = -0.6 },
			{ At = H(0, 4.7), Size = 6.6, Alpha = 0.34, Color = rgb(255, 176, 70), Back = -0.7 },
			{ Size = 7.4, Tex = _CorruptEngine2.SigA, Quad = 0, Alpha = 0.7, Spin = 9, Back = -1.5 },
		},
		Move = {},
		Build = function(p, data)
			local curve = data.curve({ { -0.55, 2.3 }, { -0.62, 4.2 }, { -0.46, 6.2 }, { 0, 7.7 }, Out = 1 })
			local curve2 = data.curve({ { 0.55, 2.3 }, { 0.62, 4.2 }, { 0.46, 6.2 }, { 0, 7.7 }, Out = -1 })
			local curve3 = data.curve({ { 0, 2.1 }, { 0.03, 4.8 }, { 0, 7.7 } })
			data.burn(p, curve, { Size = 1.35, Rate = 7, Soot = 5, Lean = 0.75 })
			data.burn(p, curve2, { Size = 1.35, Rate = 7, Soot = 5, Lean = 0.75 })
			data.flow(p, curve, { W = 0.4, W1 = 0.2 })
			data.flow(p, curve2, { W = 0.4, W1 = 0.2 })
			data.flow(p, curve3, { W = 0.6, W1 = 0.26, Speed = 2.4 })
			data.runner(p, curve, { Dur = 1.5, W = 0.46, Glow = 1.2 })
			data.runner(p, curve2, { Dur = 1.5, Ph = 0.5, W = 0.46, Glow = 1.2 })
			data.runner(p, curve3, { Dur = 1.1, Ph = 0.2, W = 0.55, Glow = 1.3 })
			data.ribbons(p, curve3, 0.95, 1.4)
			data.orbit(p, H(0, 1.95), { N = 2, R = 1.25, Step = 0.2, W = 0.28, Tilt = 0.5, Speed = 1.3, Star = 0.9 })
			data.haze(p, { H(0, 5.8), H(0.5, 3.6), H(-0.5, 3.6) }, { Size = 1.5, Rate = 6, Embers = 16 })
			data.bolts(p, {
				N = 2,
				Every = { 0.5, 1.4 },
				Jag = 0.16,
				Pick = function(object: Random)
					local number = object:NextNumber(2.4, 6.4)
					local sign = if object:NextNumber() < 0.5 then 1 else -1
					return
						H(sign * 0.5, number),
						H((0.9 + 0.5 * object:NextNumber()) * sign, number + object:NextNumber(0.4, 1))
				end,
			})
			data.toll(p, H(0, 1.95), {
				Atlas = data.SigA,
				Quad = 0,
				From = 1.6,
				To = 8,
				Period = 2.6,
				Life = 1.3,
				Alpha = 0.32,
			})
		end,
	},
	Flight = {
		StreamW = 2.3, BodyW = 1.2, Length = 12, EdgeColor = rgb(150, 70, 230),
		Ribbons = {
			{
				Name = "Day",
				Color = cs(0, rgb(255, 250, 226), 0.35, rgb(255, 180, 50), 1, rgb(200, 80, 0)),
				Width = 0.5,
				Period = 0.5,
				Spin = 7,
				Arc = 2.1,
				Radius = 0.95,
				Lag = 1.5,
			},
			{
				Name = "Watch",
				Color = cs(0, rgb(214, 160, 255), 0.3, rgb(110, 40, 190), 1, rgb(20, 4, 40)),
				Width = 0.5,
				Period = 0.5,
				Spin = 7,
				Arc = 2.1,
				Radius = 0.95,
				Phase = 0.5,
				Lag = 1.5,
			},
		},
		Emitters = {
			{
				Name = "Embers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 240, 180), 0.5, rgb(255, 150, 20), 1, rgb(180, 60, 0)),
				Size = ns(0, 0.48, 1, 0),
				Lifetime = newNumberRange(0.5, 1),
				Speed = newNumberRange(2, 7),
				Direction = Back,
				Spread = 38,
				Rate = 32,
				Brightness = 3,
			},
			{
				Name = "Night",
				Mobile = false,
				Texture = Kit.Tex.Smoke,
				Color = cs(rgb(18, 8, 28)),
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
				Atlas = SigA,
				Quad = 0,
				Size = 4.6,
				Color = rgb(255, 176, 60),
				Every = 0.15,
				Life = 0.5,
				Max = 6,
				Alpha = 0.15,
				Spin = 110,
			})
		end,
	},
	Impact = {
		Duration = 3.6, FlashSize = 9, StarSize = 7.6, Rings = 4, RingSize = 20,
		RingColors = { rgb(255, 248, 224), rgb(255, 160, 30), rgb(120, 50, 200), rgb(255, 214, 120) }, LightPeak = 6,
		Sigils = {
			{
				Atlas = SigA,
				Quad = 0,
				Size = 18,
				Color = rgb(255, 170, 50),
				Spin = 12,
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
				Color = rgb(160, 80, 255),
				Spin = 0,
				Draw = 0.4,
				From = 0.2,
				Alpha = 0.15,
				Hold = 1.8,
				Out = 2.9,
			},
		},
		Pillar = { Height = 26, Width = 2.2, Color = rgb(255, 170, 50) },
		Bursts = {
			{
				Name = "Embers",
				Texture = _CorruptEngine2.Tex.Ember,
				Color = cs(0, rgb(255, 250, 216), 0.4, rgb(255, 160, 30), 1, rgb(180, 60, 0)),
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
				Color = cs(rgb(18, 8, 28)),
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
		Extra = function(p, p2)
			p2.spikes(p, {
				N = 8,
				R = { 2.4, 4 },
				H = { 2, 3.8 },
				W = 0.7,
				Colors = { rgb(34, 24, 44), rgb(255, 160, 30), rgb(48, 34, 60) },
				Material = Enum.Material.SmoothPlastic,
				Lean = 0.5,
				Rise = 0.14,
				Hold = 1.7,
				Sink = 2.9,
			})
			p2.rays(p, { N = 12, Len = 10, Width = 0.7, Colors = { rgb(255, 214, 120), rgb(150, 70, 230) }, Tilt = 1 })
		end,
	},
})