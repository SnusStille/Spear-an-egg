local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(12, 36, 130)
local main = rgb(50, 120, 255)
local color = rgb(150, 200, 255)
local rgb2 = rgb(255, 200, 80)
local hot = rgb(255, 248, 225)

return _Batch3Engine.Make({
	Name = "Avalon",
	Colors = { deep = deep, main = main, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.25,
			SheathBright = 2.3,
			EdgeW = 0.3,
			EdgeBright = 3.1,
			EdgeColor = rgb2,
			Flow = 1.4,
			CurrentAlpha = 0.38,
			CurrentW = 0.5,
		},
		GlowSize = 2.5, GlowBright = 1.4, StarSize = 1.4, BreathPeriod = 2.4, LightRange = 9,

		Ribbons = {
			{
				Name = "Royal", Color = cs(0, main, 0.5, color, 1, deep), Width = 0.32, Period = 2.2, Spin = 3, Arc = 1.6, Lag = 0.5,
				Radius = function(p) return 0.22 + 0.4 * _Batch3Engine.bell(p) end, Brightness = 2.4,
			}, {
				Name = "Gilt", Color = cs(0, rgb2, 0.5, hot, 1, rgb2), Width = 0.22, Period = 2.2, Spin = 3, Arc = 1.4, Phase = 0.5, Lag = 0.45,
				Radius = function(p) return 0.22 + 0.4 * _Batch3Engine.bell(p) end,
				Brightness = 2.3,
			},
		},
		Orbiters = {
			{
				N = 4,
				Texture = SpearVFXKit.Tex.Star4,
				Size = 0.55,
				Vary = 1,
				Colors = { rgb2, hot },
				Radius = 0.95,
				Period = 3.6,
				Tilt = CFrame.Angles(0.2, 0, 0),
				Bob = 0.1,
				SpinDeg = 90,
				Brightness = 2.6,
				Transparency = 0.05,
				Twinkle = 3.2,
			},
		},

		Emitters = {
			{
				Name = "Glints", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0, 0.3, 0.22, 1, 0), Transparency = ns(0, 0.1, 1, 0.4),
				Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(0.1, 0.3), Spread = 180, Rate = 6, Brightness = 2.4, RotSpeed = newNumberRange(-90, 90),
			},
		},
		Extra = function(p, p2)
			local g = p.g
			p2.cards(p, {
				{
					Atlas = AtlasA, Quad = 2, Size = 2, Color = rgb2, Bright = 2,
					CF = function() return CFrame.new(0, 0, g.root + 0.15) * SpearVFXKit.FACE_AXIS end,
					Rot = function(x) return -x * 12 end, Trans = function(x): number
						return math.sin(x * 2) * 0.12 + 0.3
					end,
				},
			})
		end,
	},
	Flight = {
		StreamW = 2.1, BodyW = 1.15, Length = 10,
		EdgeColor = rgb2,
		Ribbons = {
			{
				Name = "FBlue",
				Color = cs(0, color, 0.4, main, 1, deep),
				Width = 0.45,
				Period = 0.6,
				Spin = 7,
				Arc = 2,
				Radius = 0.7,
				Lag = 1.6,
				Brightness = 2.5,
			},
			{
				Name = "FGold",
				Color = cs(0, hot, 0.4, rgb2, 1, rgb2),
				Width = 0.32,
				Period = 0.6,
				Spin = 7,
				Arc = 2,
				Radius = 0.7,
				Phase = 0.5,
				Lag = 1.6,
				Brightness = 2.5,
			},
		},
		Emitters = {
			{
				Name = "Sparkle", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.45, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.4, 0.7),
				Speed = newNumberRange(0.5, 2), Spread = 180, Rate = 26, Brightness = 2.4, RotSpeed = newNumberRange(-120, 120),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = AtlasA,
				Quad = 2,
				Size = 2.4,
				Color = rgb2,
				Every = 0.17,
				Life = 0.5,
				Spin = 50,
				Alpha = 0.3,
				Bright = 2,
			})
		end,
	},
	Impact = {
		Duration = 2.8, FlashSize = 7.5, StarSize = 6.5, Rings = 3, RingSize = 15,
		RingColors = { main, rgb2, color }, LightPeak = 4.5,
		Sigils = {
			{
				Atlas = AtlasA,
				Quad = 2,
				Size = 12,
				Color = rgb2,
				Spin = 12,
				Draw = 0.4,
				Alpha = 0.06,
				Hold = 1.5,
				Out = 2.6,
			},
			{
				Atlas = AtlasA,
				Quad = 2,
				Size = 6.5,
				Color = color,
				Spin = -26,
				Delay = 0.1,
				Draw = 0.35,
				Alpha = 0.15,
				Hold = 1.3,
				Out = 2.4,
			},
		},
		Bursts = {
			{
				Name = "Sapphire", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 0.4, color, 1, main), Size = ns(0, 0.6, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(14, 24), Spread = 80, Burst = 28, Drag = 1.5, Brightness = 2.4,
			}, {
				Name = "Glints", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.7, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.7, 1.2),
				Speed = newNumberRange(4, 10), Spread = 90, Burst = 16, Drag = 2, Acceleration = Vector3.new(0, 2, 0), RotSpeed = newNumberRange(-180, 180),
				Brightness = 2.6,
				Delay = 0.08,
			},
		},
		Extra = function(p, p2)
			p2.rays(p, { N = 10, Len = 9, Width = 0.7, Colors = { rgb2, color }, T0 = 0.02, T1 = 0.6, Tilt = 0.75 })
		end,
	},
})