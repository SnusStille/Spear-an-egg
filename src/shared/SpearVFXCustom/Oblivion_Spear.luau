local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(20, 0, 45)
local rgb2 = rgb(130, 50, 255)
local rgb3 = rgb(190, 110, 255)
local hot = rgb(235, 215, 255)
local rgb4 = rgb(12, 4, 22)

return _Batch3Engine.Make({
	Name = "Oblivion",
	Colors = { deep = deep, main = rgb2, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.28,
			SheathBright = 2.3,
			EdgeW = 0.24,
			EdgeBright = 2.8,
			EdgeColor = rgb3,
			Flow = 1,
			CurrentAlpha = 0.4,
		},
		GlowSize = 2.3, GlowBright = 1.4, StarSize = 1.2, BreathPeriod = 2, BreathSharp = 1.4, LightRange = 9, StarSpin = -45,

		Ribbons = {
			{
				Name = "WarpA", Color = cs(0, rgb2, 0.5, rgb3, 1, deep), Width = 0.3, Period = 2, Spin = 3.4, Arc = 1.7, Lag = 0.55,
				Radius = function(p, radius)
					return 0.22 + 0.38 * _Batch3Engine.bell(p) * (math.sin(radius * 7 + p * 11) * 0.25 + 1)
				end,
				Brightness = 2.4, TextureSpeed = 2.2,
			}, {
				Name = "Null", Color = cs(rgb4), LightEmission = 0, Transparency = ns(0, 0.25, 0.6, 0.4, 1, 1), Width = 0.3, Period = 2.5, Spin = 2.8,
				Arc = 1.6, Dir = -1, Phase = 0.5, Lag = 0.5,
				Radius = function(p, radius)
					return 0.2 + 0.34 * _Batch3Engine.bell(p) * (math.cos(radius * 6 + p * 9) * 0.25 + 1)
				end,
			},
		},
		Orbiters = {
			{
				N = 6,
				Texture = SpearVFXKit.Tex.Shard,
				Size = 0.5,
				Vary = 1,
				Colors = { rgb4, rgb(35, 10, 60) },
				Radius = 1.1,
				Period = 3.4,
				Tilt = CFrame.Angles(0.4, 0.2, 0),
				Bob = 0.15,
				SpinDeg = 140,
				Brightness = 1,
				Transparency = 0,
			},
		},

		Emitters = {
			{
				Name = "Motes", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.14, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(1.2, 2),
				Spread = 180,
				Drag = 3,
				Rate = 6,
				Brightness = 2.4,
			},
		},
		Extra = function(p, p2)
			local g = p.g
			local list = {}
			for i, v in { 1, -1 } do
				table.insert(list, {
					Atlas = AtlasB, Quad = 2, Size = 1.35, Color = rgb3, Bright = 2.4,
					CF = function(_): CFrame
						return CFrame.new(v * (g.hw + 0.4), 0, g.zc + v * 0.25) * CFrame.Angles(0, v * 0.3, 0)
					end,
					Rot = function(): number return 0 end,
					Trans = function(x): number
						local remainder = (x / 2.6 + (i - 1) * 0.5) % 1
						local bell = _Batch3Engine.bell(SpearVFXKit.seg(remainder, 0, 0.55))
						local v = math.sin(x * 37 + i) * 0.08
						return math.clamp(1 - 0.85 * bell + v, 0, 1)
					end,
				})
			end
			p2.cards(p, list)
		end,
	},
	Flight = {
		StreamW = 2.1, BodyW = 1.2, Length = 10,
		EdgeColor = rgb3, Flicker = 0.12,
		Ribbons = {
			{
				Name = "FVoid", Color = cs(0, hot, 0.3, rgb2, 1, deep), Width = 0.45, Period = 0.55, Spin = 8, Arc = 1.9, Lag = 1.5, Brightness = 2.5,
				Radius = function(a, b): number return (math.sin(b * 20 + a * 12) * 0.3 + 1) * 0.7 end,
			},
			{
				Name = "FNull",
				Color = cs(rgb4),
				LightEmission = 0,
				Transparency = ns(0, 0.25, 0.6, 0.45, 1, 1),
				Width = 0.5,
				Period = 0.65,
				Spin = 7,
				Arc = 1.9,
				Radius = 0.8,
				Dir = -1,
				Phase = 0.5,
				Lag = 1.6,
			},
		},
		Emitters = {
			{
				Name = "Shards", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb4), Size = ns(0, 0.4, 1, 0.1), Transparency = ns(0, 0, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.4, 0.7), Speed = newNumberRange(1, 3), Spread = 180, Rate = 20, RotSpeed = newNumberRange(-400, 400),
			}, {
				Name = "Motes", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.3, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.3, 0.6),
				Speed = newNumberRange(1, 4),
				Spread = 180,
				Rate = 24,
				Brightness = 2.4,
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = AtlasB,
				Quad = 2,
				Size = 2.2,
				Color = rgb3,
				Every = 0.13,
				Life = 0.4,
				Spin = 0,
				From = 0.6,
				Alpha = 0.2,
				Bright = 2.2,
			})
		end,
	},
	Impact = {
		Duration = 3, Delay = 0.38, PreLight = 1.5, FlashSize = 8, StarSize = 7, Rings = 3, RingSize = 16, RingGap = 0.1, RingTime = 0.65,

		RingColors = { rgb2, hot, rgb3 }, LightPeak = 5,
		Sigils = {
			{
				Atlas = AtlasB,
				Quad = 2,
				Size = 12,
				Color = rgb3,
				Spin = 0,
				Draw = 0.18,
				From = 0.2,
				Alpha = 0.05,
				Hold = 1.3,
				Out = 2.4,
			},
			{
				Atlas = AtlasA,
				Quad = 3,
				Size = 9,
				Color = rgb2,
				Spin = -40,
				Delay = 0.06,
				Draw = 0.3,
				Alpha = 0.2,
				Hold = 1.1,
				Out = 2.2,
			},
		},
		Bursts = {
			{
				Name = "Eruption", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb4), Size = ns(0, 0.7, 1, 0.2), Transparency = ns(0, 0, 1, 1),
				LightEmission = 0, Lifetime = newNumberRange(0.6, 1.1),
				Speed = newNumberRange(14, 24), Spread = 80, Burst = 22, Drag = 1.5, RotSpeed = newNumberRange(-400, 400),
			}, {
				Name = "Violet", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 0.5, rgb3, 1, rgb2), Size = ns(0, 0.6, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(16, 26),
				Spread = 85,
				Burst = 26,
				Drag = 1,
				Brightness = 2.6,
			},
		},
		Extra = function(p, data)
			data.swirl(p, {
				N = 4, R0 = 6, R1 = 0.3, Y0 = 1.2, Y1 = 0.5, T0 = 0, T1 = 0.38, Spin = -10, Arc = 1.8, Width = 0.8, Color = cs(0, hot, 1, rgb2),
				Bright = 2.4, Rise = 0,
				Ease = function(t) return t * t end,
			})
			data.shell(p, { Color = rgb2, R0 = 6, R1 = 0.4, T0 = 0, T1 = 0.38, Alpha = 0.35 })
			data.shell(p, { Color = rgb3, R0 = 0.5, R1 = 8, T0 = 0.38, T1 = 0.85, Alpha = 0.15 })
			data.swirl(p, {
				N = 4,
				R0 = 0.5,
				R1 = 6.5,
				Y0 = 0.4,
				Y1 = 3,
				T0 = 0.38,
				T1 = 1.5,
				Spin = 8,
				Arc = 2,
				Width = 0.9,
				Color = cs(0, hot, 1, rgb2),
				Bright = 2.4,
			})
			data.chunks(p, {
				N = 10,
				Size = 0.45,
				Colors = { rgb4, rgb(40, 12, 70) },
				Material = Enum.Material.Glass,
				Speed = { 8, 15 },
				Up = { 8, 16 },
				Gravity = 30,
				Life = 1.3,
				Delay = 0.38,
			})
		end,
	},
})