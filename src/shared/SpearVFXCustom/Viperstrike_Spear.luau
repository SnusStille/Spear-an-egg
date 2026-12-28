local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(6, 60, 26)
local main = rgb(30, 220, 90)
local edgeColor = rgb(150, 255, 110)
local hot = rgb(215, 255, 170)

return _Batch3Engine.Make({
	Name = "Viperstrike",
	Colors = { deep = deep, main = main, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.3,
			SheathBright = 2.1,
			EdgeW = 0.24,
			EdgeBright = 2.8,
			EdgeBend = 1.25,
			EdgeColor = edgeColor,
			Flow = 1.1,
		},
		GlowSize = 2.3, GlowBright = 1.3, StarSize = 1, BreathPeriod = 1.9, BreathSharp = 1.6, LightRange = 8,

		Ribbons = {
			{
				Name = "SerpA", Color = cs(0, main, 0.5, edgeColor, 1, deep), Width = 0.3, Period = 2.1, Spin = 3.2, Arc = 1.6, Lag = 0.6,
				Radius = function(p, radius)
					return 0.24 + 0.22 * _Batch3Engine.bell(p) + math.sin(p * (2 * math.pi) * 2 + radius * 3) * 0.1
				end,
				Brightness = 2.4, TextureSpeed = 1.6,
			}, {
				Name = "SerpB", Color = cs(0, edgeColor, 0.5, main, 1, deep), Width = 0.24, Period = 2.6, Spin = 2.6, Arc = 1.4, Dir = -1, Phase = 0.45,
				Lag = 0.5,
				Radius = function(p, radius)
					return 0.22 + 0.2 * _Batch3Engine.bell(p) + math.sin(p * (2 * math.pi) * 2 - radius * 3) * 0.1
				end,
				Brightness = 2.2,
			},
		},
		Emitters = {
			{
				Name = "Drip", At = "tip", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, hot, 1, main), Size = ns(0, 0.16, 0.7, 0.12, 1, 0),
				Transparency = ns(0, 0.05, 1, 0.6),
				Lifetime = newNumberRange(0.6, 0.9), Speed = newNumberRange(0.1, 0.3), Spread = 40, Acceleration = Vector3.new(0, -7, 0), Rate = 3.5,
				Brightness = 2,
			}, {
				Name = "HeadDrip", Texture = SpearVFXKit.Tex.Bubble, Color = cs(edgeColor), Size = ns(0, 0.1, 1, 0.04), Transparency = ns(0, 0.15, 1, 1),
				Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(0.2, 0.5), Spread = 180, Acceleration = Vector3.new(0, -5, 0), Rate = 3,
				Brightness = 1.6,
			}, {
				Name = "Fume", Texture = SpearVFXKit.Tex.Smoke, Color = cs(main), Size = ns(0, 0.3, 1, 0.8), Transparency = ns(0, 0.78, 1, 1),
				Lifetime = newNumberRange(0.8, 1.2), Speed = newNumberRange(0.3, 0.6), Spread = 180, Acceleration = Vector3.new(0, 0.8, 0), Rate = 3,
				Brightness = 1.2, RotSpeed = newNumberRange(-60, 60),
				Mobile = false,
			},
		},
	},
	Flight = {
		StreamW = 1.8, BodyW = 1, Length = 9,

		Ribbons = {
			{
				Name = "FangA", Color = cs(0, edgeColor, 1, deep), Width = 0.4, Period = 0.55, Spin = 10, Arc = 1.8, Lag = 1.3, Brightness = 2.5,
				Radius = function(a, b): number
					return math.sin(a * (2 * math.pi) * 1.5 + b * 6) ^ 2 * 0.3 + 0.35
				end,
			}, {
				Name = "FangB", Color = cs(0, main, 1, deep), Width = 0.36, Period = 0.55, Spin = 10, Arc = 1.8, Dir = -1, Phase = 0.5, Lag = 1.3,
				Brightness = 2.3,
				Radius = function(a, b): number
					return math.cos(a * (2 * math.pi) * 1.5 + b * 6) ^ 2 * 0.3 + 0.35
				end,
			},
		},
		Emitters = {
			{
				Name = "Mist", Texture = SpearVFXKit.Tex.Smoke, Color = cs(main), Size = ns(0, 0.5, 1, 1.5), Transparency = ns(0, 0.72, 1, 1),
				Lifetime = newNumberRange(0.5, 0.8),
				Speed = newNumberRange(1, 2), Direction = Enum.NormalId.Back, Spread = 30, Rate = 16, Brightness = 1.2, RotSpeed = newNumberRange(-90, 90),
			}, {
				Name = "Drops", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(hot), Size = ns(0, 0.14, 1, 0.05), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.4, 0.6),
				Speed = newNumberRange(1, 3),
				Spread = 180,
				Acceleration = Vector3.new(0, -14, 0),
				Rate = 14,
				Brightness = 2,
			},
		},
	},
	Impact = {
		Duration = 2.5, FlashSize = 6.5, StarSize = 5, Rings = 2, RingSize = 12,
		RingColors = { main, edgeColor }, LightPeak = 4,
		Bursts = {
			{
				Name = "Venom", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, hot, 1, main), Size = ns(0, 0.35, 1, 0.1), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(14, 22), Spread = 70, Burst = 26, Acceleration = Vector3.new(0, -30, 0), Drag = 1.5, Brightness = 2.2,
			}, {
				Name = "Mist", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, main, 1, deep), Size = ns(0, 2.5, 1, 7), Transparency = ns(0, 0.55, 1, 1),
				Lifetime = newNumberRange(1.3, 1.8),
				Speed = newNumberRange(3, 6), Spread = 90, Burst = 10, RotSpeed = newNumberRange(-60, 60), Acceleration = Vector3.new(0, 1.2, 0),
				Brightness = 1.1, Delay = 0.05,
			}, {
				Name = "Bubbles", Texture = SpearVFXKit.Tex.Bubble, Color = cs(edgeColor), Size = ns(0, 0.3, 1, 0.1), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.8, 1.3),
				Speed = newNumberRange(2, 5),
				Spread = 70,
				Burst = 10,
				Acceleration = Vector3.new(0, 3, 0),
				Brightness = 1.6,
				Delay = 0.15,
				Mobile = false,
			},
		},
		Extra = function(p, p2)
			p2.slashes(p, {
				N = 6,
				Texture = SpearVFXKit.Tex.Crescent,
				Size = 3.4,
				Colors = { edgeColor, main },
				R0 = 0.6,
				R1 = 4.8,
				T0 = 0.02,
				Life = 0.5,
				Lift = 0.9,
				Bright = 2.6,
			})
		end,
	},
})