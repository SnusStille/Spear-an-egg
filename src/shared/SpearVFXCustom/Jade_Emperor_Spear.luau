local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(0, 80, 70)
local rgb2 = rgb(30, 200, 150)
local rgb3 = rgb(70, 240, 215)
local rgb4 = rgb(255, 196, 70)
local hot = rgb(255, 240, 190)

return _Batch3Engine.Make({
	Name = "JadeEmperor",
	Colors = { deep = deep, main = rgb3, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.28,
			SheathBright = 2.2,
			EdgeW = 0.2,
			EdgeBright = 2.6,
			EdgeColor = rgb4,
			Flow = 1.2,
			CurrentAlpha = 0.4,
		},
		GlowSize = 2.4, GlowBright = 1.3, StarSize = 1.15, BreathPeriod = 2.8, LightRange = 9,

		Ribbons = {
			{
				Name = "Jade", Color = cs(0, rgb2, 0.5, rgb3, 1, deep), Width = 0.3, Period = 2.4, Spin = 2.8, Arc = 1.5, Lag = 0.5,
				Radius = function(p) return 0.2 + 0.38 * _Batch3Engine.bell(p) end, Brightness = 2.3,
			}, {
				Name = "Gold", Color = cs(0, rgb4, 0.5, hot, 1, rgb4), Width = 0.2, Period = 2.9, Spin = 2.4, Arc = 1.3, Dir = -1, Phase = 0.5,
				Lag = 0.45,
				Radius = function(p) return 0.2 + 0.34 * _Batch3Engine.bell(p) end,
				Brightness = 2.2,
			},
		},
		Orbiters = {
			{
				N = 5,
				Texture = SpearVFXKit.Tex.Shard,
				Size = 0.42,
				Vary = 1,
				Colors = { rgb2, rgb3, rgb4 },
				Radius = 1.05,
				Period = 4.2,
				Tilt = CFrame.Angles(0.35, 0, 0),
				Bob = 0.12,
				SpinDeg = 60,
				Brightness = 2.2,
				Transparency = 0.05,
			},
		},

		Emitters = {
			{
				Name = "Motes", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0.14, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.7, 1.1), Speed = newNumberRange(0.3, 0.8),
				Spread = 180,
				Rate = 5,
				Brightness = 2,
			},
		},
		Extra = function(p, p2)
			local g = p.g
			p2.cards(p, {
				{
					Atlas = AtlasA, Quad = 1, Size = 2.1, Color = rgb4, Bright = 2.2,
					CF = function() return CFrame.new(0, 0, g.root + 0.1) * SpearVFXKit.FACE_AXIS end,
					Rot = function(x) return x * 16 end, Trans = function(x): number
						return math.sin(x * 2.2) * 0.15 + 0.25
					end,
				}, {
					Atlas = AtlasA, Quad = 1, Size = 0.95, Color = rgb3, Bright = 2,
					CF = function(x): CFrame
						return CFrame.new(g.hw + 0.45, 0, g.zc + math.sin(x * 1.6) * 0.15)
					end,
					Rot = function(x) return -x * 30 end, Trans = function(x): number
						return math.sin(x * 2.6) * 0.2 + 0.3
					end,
				}, {
					Atlas = AtlasA, Quad = 1, Size = 0.95, Color = rgb3, Bright = 2,
					CF = function(x): CFrame
						return CFrame.new(-g.hw - 0.45, 0, g.zc + math.sin(x * 1.6 + 2) * 0.15)
					end,
					Rot = function(x) return x * 30 end, Trans = function(x): number
						return math.sin(x * 2.6 + 2) * 0.2 + 0.3
					end,
				},
			})
		end,
	},
	Flight = {
		StreamW = 2, BodyW = 1.1, Length = 9,
		EdgeColor = rgb4,
		Ribbons = {
			{
				Name = "FJade",
				Color = cs(0, rgb3, 1, deep),
				Width = 0.45,
				Period = 0.6,
				Spin = 8,
				Arc = 2,
				Radius = 0.7,
				Lag = 1.4,
				Brightness = 2.4,
			},
			{
				Name = "FGold",
				Color = cs(0, hot, 0.4, rgb4, 1, rgb4),
				Width = 0.32,
				Period = 0.6,
				Spin = 8,
				Arc = 2,
				Radius = 0.7,
				Phase = 0.5,
				Lag = 1.4,
				Brightness = 2.4,
			},
		},
		Emitters = {
			{
				Name = "Gold", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0.3, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.35, 0.6),
				Speed = newNumberRange(1, 3), Spread = 180, Rate = 30, Brightness = 2,
			}, {
				Name = "Shards", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb2), Size = ns(0, 0.3, 1, 0.1), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.4, 0.7),
				Speed = newNumberRange(1, 3), Spread = 180, Rate = 10, Brightness = 2, RotSpeed = newNumberRange(-300, 300),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = AtlasA,
				Quad = 1,
				Size = 2.2,
				Color = rgb4,
				Every = 0.16,
				Life = 0.5,
				Spin = 60,
				Alpha = 0.3,
				Bright = 2,
			})
		end,
	},
	Impact = {
		Duration = 2.7, FlashSize = 7, StarSize = 5.5, Rings = 3, RingSize = 14,
		RingColors = { rgb3, rgb4, rgb2 }, LightPeak = 4,
		Sigils = {
			{
				Atlas = AtlasA,
				Quad = 1,
				Size = 11,
				Color = rgb4,
				Spin = 14,
				Draw = 0.4,
				Alpha = 0.08,
				Hold = 1.3,
				Out = 2.5,
			},
			{
				Atlas = AtlasA,
				Quad = 1,
				Size = 6,
				Color = rgb3,
				Spin = -30,
				Delay = 0.12,
				Draw = 0.35,
				Alpha = 0.15,
				Hold = 1.2,
				Out = 2.3,
			},
		},
		Bursts = {
			{
				Name = "Shards", Texture = SpearVFXKit.Tex.Shard, Color = cs(0, rgb3, 1, rgb2), Size = ns(0, 0.6, 1, 0.2), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(12, 20), Spread = 70, Burst = 18, Acceleration = Vector3.new(0, -28, 0), RotSpeed = newNumberRange(-400, 400),
				Brightness = 2,
			}, {
				Name = "Gold", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0.5, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.6, 1.1),
				Speed = newNumberRange(6, 14),
				Spread = 90,
				Burst = 24,
				Drag = 2,
				Brightness = 2.4,
			},
		},
		Extra = function(p, p2)
			p2.spikes(p, {
				N = 8, R = { 1.2, 3.2 }, H = { 2.2, 4.2 }, W = 0.9,
				Colors = { rgb(40, 190, 150), rgb(20, 150, 120), rgb(80, 225, 190) },
				Material = Enum.Material.Glass,
				Transparency = 0.12,
				Lean = 0.4,
				Rise = 0.16,
				Hold = 1.5,
				Sink = 2.3,
			})
		end,
	},
})