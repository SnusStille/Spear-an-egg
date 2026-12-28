local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local rgb2 = rgb(8, 0, 10)
local rgb3 = rgb(225, 20, 55)
local deep = rgb(120, 0, 20)
local hot = rgb(255, 120, 150)
local edgeColor = rgb(130, 35, 190)

return _Batch3Engine.Make({
	Name = "Nightmare",
	Colors = { deep = deep, main = rgb3, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.3,
			SheathBright = 2.2,
			EdgeW = 0.22,
			EdgeBright = 2.8,
			EdgeColor = edgeColor,
			Flow = 0.8,
			CurrentAlpha = 0.4,
		},
		GlowSize = 2.2, GlowBright = 1.6, StarSize = 1.1, BreathPeriod = 1.1, BreathSharp = 3, LightRange = 8, StarSpin = -30, MobileRibbons = 2,

		Ribbons = {
			{
				Name = "ShadowA", Color = cs(rgb2), LightEmission = 0, Transparency = ns(0, 0.3, 0.6, 0.45, 1, 1), Width = 0.34, Period = 2.2,
				Spin = 2.2, Arc = 1.5, Lag = 0.6,
				Radius = function(p, radius)
					return 0.22 + 0.3 * _Batch3Engine.bell(p) + math.sin(radius * 4 + p * 9) * 0.08
				end,
				TextureSpeed = 0.8,
			}, {
				Name = "Blood", Color = cs(0, rgb3, 0.6, hot, 1, deep), Width = 0.24, Period = 1.7, Spin = 3, Arc = 1.4, Dir = -1, Phase = 0.4,
				Lag = 0.5,
				Radius = function(p) return 0.2 + 0.3 * _Batch3Engine.bell(p) end, Brightness = 2.5,
			}, {
				Name = "ShadowB", Color = cs(rgb(25, 0, 30)), LightEmission = 0, Transparency = ns(0, 0.35, 0.6, 0.5, 1, 1), Width = 0.28, Period = 2.7,
				Spin = 2, Arc = 1.4, Phase = 0.7, Lag = 0.55,
				Radius = function(p, radius)
					return 0.2 + 0.28 * _Batch3Engine.bell(p) + math.cos(radius * 3.5 + p * 8) * 0.08
				end,
			},
		},
		Badges = {
			{
				Atlas = AtlasB,
				Quad = 1,
				Size = 1.6,
				Color = rgb3,
				Bright = 1.8,
				Alpha = 0.5,
				Spin = 12,
				Pulse = 0.1,
				PulsePeriod = 1.1,
				Back = -0.4,
			},
		},
		Emitters = {
			{
				Name = "Shadow", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb2), Size = ns(0, 0.4, 1, 1.2), Transparency = ns(0, 0.45, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.8, 1.2), Speed = newNumberRange(0.3, 0.7), Direction = Enum.NormalId.Front, Spread = 60, Rate = 7,
				RotSpeed = newNumberRange(-80, 80),
			}, {
				Name = "Cinders", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 0.5, rgb3, 1, edgeColor), Size = ns(0, 0.14, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(0.3, 0.9),
				Spread = 180,
				Acceleration = Vector3.new(0, 1.2, 0),
				Rate = 5,
				Brightness = 2.2,
			},
		},
	},
	Flight = {
		StreamW = 2, BodyW = 1.1, Length = 9.5,
		EdgeColor = edgeColor,
		Ribbons = {
			{
				Name = "FBlood",
				Color = cs(0, hot, 0.3, rgb3, 1, deep),
				Width = 0.42,
				Period = 0.55,
				Spin = 8,
				Arc = 1.9,
				Radius = 0.65,
				Lag = 1.4,
				Brightness = 2.5,
			},
			{
				Name = "FShadow",
				Color = cs(rgb2),
				LightEmission = 0,
				Transparency = ns(0, 0.3, 0.6, 0.45, 1, 1),
				Width = 0.5,
				Period = 0.65,
				Spin = 7,
				Arc = 1.9,
				Radius = 0.75,
				Dir = -1,
				Phase = 0.5,
				Lag = 1.6,
			},
		},
		Emitters = {
			{
				Name = "Shadow", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb2), Size = ns(0, 0.8, 1, 2), Transparency = ns(0, 0.45, 1, 1),
				LightEmission = 0,
				Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(0.5, 1.5), Direction = Enum.NormalId.Back, Spread = 30, Rate = 22,
				RotSpeed = newNumberRange(-90, 90),
			}, {
				Name = "Streaks", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, hot, 1, rgb3), Size = ns(0, 0.35, 1, 0.05), Transparency = ns(0, 0.2, 1, 1),
				Lifetime = newNumberRange(0.25, 0.4),
				Speed = newNumberRange(5, 9), Direction = Enum.NormalId.Back, Spread = 22, Rate = 18, Brightness = 2, Orientation = Enum.ParticleOrientation.VelocityParallel,
				Rotation = newNumberRange(0, 0),
			},
		},
	},
	Impact = {
		Duration = 2.8, FlashSize = 6.5, StarSize = 5.5, Rings = 2, RingSize = 13,
		RingColors = { rgb3, edgeColor }, LightPeak = 4.5,
		Sigils = {
			{
				Atlas = AtlasB,
				Quad = 1,
				Size = 12,
				Color = rgb3,
				Spin = 8,
				Draw = 0.22,
				From = 0.25,
				Alpha = 0.05,
				Hold = 1.4,
				Out = 2.5,
			},
		},
		Bursts = {
			{
				Name = "Rupture", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 0.5, rgb3, 1, edgeColor), Size = ns(0, 0.55, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(14, 24), Spread = 70, Burst = 26, Acceleration = Vector3.new(0, -26, 0), Brightness = 2.4,
			}, {
				Name = "Dark", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb2), Size = ns(0, 3, 1, 9), Transparency = ns(0, 0.3, 1, 1), LightEmission = 0,
				Lifetime = newNumberRange(1.4, 2),
				Speed = newNumberRange(4, 8), Spread = 85, Burst = 12, Drag = 1.5, RotSpeed = newNumberRange(-50, 50),
				Acceleration = Vector3.new(0, 1.5, 0),
				Delay = 0.08,
			},
		},
		Extra = function(p, p2)
			p2.spikes(p, {
				N = 9,
				R = { 1, 3 },
				H = { 2.6, 4.6 },
				W = 0.45,
				Colors = { rgb(20, 4, 12), rgb(40, 6, 18), rgb(70, 10, 30) },
				Material = Enum.Material.SmoothPlastic,
				Lean = 0.6,
				Rise = 0.1,
				Hold = 1.3,
				Sink = 2.2,
			})

			p2.shell(p, { Color = rgb3, R0 = 1, R1 = 6, T0 = 0.02, T1 = 0.45, Alpha = 0.25 })
		end,
	},
})