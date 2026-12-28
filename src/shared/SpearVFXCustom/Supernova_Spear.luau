local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(150, 30, 0)
local main = rgb(255, 120, 15)
local rgb2 = rgb(255, 175, 40)
local rgb3 = rgb(255, 214, 110)
local hot = rgb(255, 246, 215)

return _Batch3Engine.Make({
	Name = "Supernova",
	Colors = { deep = deep, main = main, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.22,
			SheathBright = 2.4,
			EdgeW = 0.26,
			EdgeBright = 2.9,
			EdgeColor = rgb2,
			Flow = 1.6,
			CurrentAlpha = 0.35,
			CurrentW = 0.5,
		},
		GlowSize = 2.4, GlowBright = 1.6, StarSize = 1.7, StarBright = 3, BreathPeriod = 1.5, BreathSharp = 1.5, LightRange = 10, StarSpin = 50,

		Ribbons = {
			{
				Name = "SolarA", Color = cs(0, rgb2, 0.5, rgb3, 1, main), Width = 0.34, Period = 1.9, Spin = 3.4, Arc = 1.7, Lag = 0.55,
				Radius = function(p) return 0.22 + 0.42 * _Batch3Engine.bell(p) end, Brightness = 2.5,
			}, {
				Name = "SolarB", Color = cs(0, main, 0.5, rgb2, 1, deep), Width = 0.26, Period = 2.3, Spin = 3, Arc = 1.5, Dir = -1, Phase = 0.5,
				Lag = 0.5,
				Radius = function(p) return 0.2 + 0.38 * _Batch3Engine.bell(p) end,
				Brightness = 2.4,
			},
		},
		Badges = {
			{
				Atlas = SpearVFXKit.Tex.Star4,
				Size = 2.8,
				Color = rgb2,
				Bright = 1.6,
				Alpha = 0.45,
				Spin = -14,
				Pulse = 0.14,
				PulsePeriod = 1.5,
				Back = -0.35,
			},
		},
		Orbiters = {
			{
				N = 4,
				Texture = SpearVFXKit.Tex.GlowSoft,
				Size = 0.4,
				Vary = 1,
				Colors = { rgb2, hot },
				Radius = 1.15,
				Period = 2.6,
				Tilt = CFrame.Angles(0.5, 0.3, 0),
				Brightness = 2.6,
				Transparency = 0,
			},
			{
				N = 3,
				Texture = SpearVFXKit.Tex.GlowSoft,
				Size = 0.32,
				Colors = { main, rgb3 },
				Radius = 0.95,
				Period = 3.2,
				Dir = -1,
				Tilt = CFrame.Angles(-0.6, -0.4, 0),
				Brightness = 2.4,
				Transparency = 0,
			},
		},
		Emitters = {
			{
				Name = "Flares", At = "root", Texture = SpearVFXKit.Tex.Fire, Color = cs(0, hot, 0.4, rgb2, 1, deep), Size = ns(0, 0.25, 0.4, 0.45, 1, 0),
				Transparency = ns(0, 0.4, 1, 1),
				Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(2, 3.5), Direction = Enum.NormalId.Front, Spread = 12, Rate = 14,
				Brightness = 2, RotSpeed = newNumberRange(-120, 120), Locked = true,
			}, {
				Name = "Embers", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, main), Size = ns(0, 0.14, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(0.5, 1.2),
				Spread = 180,
				Acceleration = Vector3.new(0, 1.5, 0),
				Rate = 7,
				Brightness = 2.4,
			},
		},
	},
	Flight = {
		StreamW = 2.8, BodyW = 1.5, ThreadW = 2, StreamBright = 2.1, Length = 11,
		EdgeColor = rgb2,
		Ribbons = {
			{
				Name = "FSolar",
				Color = cs(0, hot, 0.4, rgb2, 1, deep),
				Width = 0.45,
				Period = 0.5,
				Spin = 9,
				Arc = 2,
				Radius = 0.8,
				Lag = 1.6,
				Brightness = 2.6,
			},
			{
				Name = "FSolarB",
				Color = cs(0, rgb3, 1, main),
				Width = 0.35,
				Period = 0.55,
				Spin = 9,
				Arc = 2,
				Radius = 0.65,
				Dir = -1,
				Phase = 0.5,
				Lag = 1.5,
				Brightness = 2.4,
			},
		},
		Emitters = {
			{
				Name = "Fire", Texture = SpearVFXKit.Tex.Fire, Color = cs(0, hot, 0.3, rgb2, 1, deep), Size = ns(0, 1.3, 1, 0.2), Transparency = ns(0, 0.3, 1, 1),
				Lifetime = newNumberRange(0.35, 0.55),
				Speed = newNumberRange(1, 3), Direction = Enum.NormalId.Back, Spread = 25, Rate = 40, Brightness = 2.2, RotSpeed = newNumberRange(-180, 180),
			}, {
				Name = "Embers", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, main), Size = ns(0, 0.3, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.4, 0.8),
				Speed = newNumberRange(1, 4),
				Spread = 180,
				Rate = 30,
				Brightness = 2.4,
			},
		},
	},
	Impact = {
		Duration = 2.9, FlashSize = 10, StarSize = 9, Rings = 4, RingSize = 17, RingGap = 0.08, RingTime = 0.7,
		RingColors = { rgb2, hot, main, rgb3 }, LightPeak = 5, LightRange = 14,
		Sigils = {
			{
				Atlas = SpearVFXKit.Tex.Star4,
				Size = 13,
				Color = rgb2,
				Spin = 20,
				Draw = 0.25,
				From = 0.2,
				Alpha = 0.1,
				Hold = 0.9,
				Out = 1.9,
			},
		},
		Bursts = {
			{
				Name = "Nova", Texture = SpearVFXKit.Tex.Fire, Color = cs(0, hot, 0.3, rgb2, 1, deep), Size = ns(0, 3, 1, 6), Transparency = ns(0, 0.2, 1, 1),
				Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(8, 14), Spread = 85, Burst = 16, Drag = 3, RotSpeed = newNumberRange(-200, 200), Brightness = 2,
			}, {
				Name = "Sparks", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, main), Size = ns(0, 0.6, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.6, 1.1),
				Speed = newNumberRange(18, 30), Spread = 85, Burst = 30, Acceleration = Vector3.new(0, -20, 0), Drag = 1, Brightness = 2.6,
			}, {
				Name = "Smoke", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(70, 40, 30)), Size = ns(0, 3, 1, 7), Transparency = ns(0, 0.5, 1, 1),
				LightEmission = 0, LightInfluence = 1,
				Lifetime = newNumberRange(1.4, 2), Speed = newNumberRange(3, 6),
				Spread = 80,
				Burst = 8,
				Acceleration = Vector3.new(0, 2, 0),
				Delay = 0.15,
				Mobile = false,
			},
		},
		Extra = function(p, data)
			data.shell(p, { Color = rgb2, R0 = 0.5, R1 = 8, T0 = 0, T1 = 0.4, Alpha = 0.1 })
			data.rays(p, {
				N = 12,
				Len = 10,
				Width = 0.75,
				Colors = { rgb2, rgb3, main },
				T0 = 0,
				T1 = 0.5,
				Tilt = 0.95,
			})
			data.chunks(p, {
				N = 12,
				Size = 0.32,
				Colors = { hot, rgb2, main },
				Material = Enum.Material.Neon,
				Speed = { 8, 16 },
				Up = { 10, 20 },
				Gravity = 35,
				Life = 1.3,
			})
			data.chunks(p, {
				N = 6,
				Size = 0.6,
				Colors = { rgb(50, 35, 30), rgb(80, 50, 35) },
				Speed = { 6, 12 },
				Up = { 12, 18 },
				Gravity = 50,
				Life = 1.6,
			})
		end,
	},
})