local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(90, 40, 8)
local main = rgb(255, 150, 30)
local rgb2 = rgb(255, 110, 15)
local rgb3 = rgb(255, 228, 160)
local rgb4 = rgb(86, 76, 68)
local rgb5 = rgb(62, 55, 50)
local rgb6 = rgb(110, 98, 86)

return _Batch3Engine.Make({
	Name = "Aftershock",
	Colors = { deep = deep, main = main, hot = rgb3 },
	Idle = {
		Blade = {
			SheathAlpha = 0.38,
			SheathBright = 2,
			EdgeTex = SpearVFXKit.Tex.Lightning,
			EdgeW = 0.3,
			EdgeBright = 3,
			EdgeColor = rgb2,
			Flow = 0.9,
			CurrentAlpha = 0.4,
		},
		GlowSize = 2.5, GlowBright = 1.5, StarSize = 1.2, BreathPeriod = 1.25, BreathSharp = 2.2, LightRange = 9, StarSpin = 25,

		Ribbons = {
			{
				Name = "Magma", Color = cs(0, rgb2, 0.5, main, 1, deep), Width = 0.26, Period = 2.6, Spin = 2.4, Arc = 1.3, Lag = 0.45,
				Radius = function(p) return 0.2 + 0.3 * _Batch3Engine.bell(p) end,
				Brightness = 2.4,
			},
		},
		Emitters = {
			{
				Name = "Grit", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb6), Size = ns(0, 0.12, 1, 0.06), Transparency = ns(0, 0, 1, 1),
				LightEmission = 0, LightInfluence = 1,
				Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(0.2, 0.5), Spread = 180, Acceleration = Vector3.new(0, -4, 0), Rate = 4,
				RotSpeed = newNumberRange(-200, 200),
			}, {
				Name = "Embers", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb3, 1, rgb2), Size = ns(0, 0.12, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9), Speed = newNumberRange(0.4, 1),
				Spread = 180,
				Acceleration = Vector3.new(0, 1.5, 0),
				Rate = 5,
				Brightness = 2.2,
			},
		},
		Extra = function(p, p2)
			p2.rocks(p, {
				N = if SpearVFXKit.Mobile then 4 else 7, Z = p.g.root - 0.2, Radius = 1.05, Size = 0.26,
				Color = { rgb4, rgb5, rgb6 }, Period = 5.5, Bob = 0.18,
				Tilt = CFrame.Angles(0.25, 0, 0),
			})
		end,
	},
	Flight = {
		StreamW = 2, BodyW = 1.1, Length = 9,
		EdgeColor = rgb2,
		Ribbons = {
			{
				Name = "Lava",
				Color = cs(0, rgb3, 0.4, main, 1, deep),
				Width = 0.42,
				Period = 0.7,
				Spin = 7,
				Arc = 1.8,
				Radius = 0.6,
				Lag = 1.4,
				Brightness = 2.5,
			},
		},
		Emitters = {
			{
				Name = "Debris", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb4), Size = ns(0, 0.3, 1, 0.15), Transparency = ns(0, 0, 1, 1),
				LightEmission = 0, LightInfluence = 1,
				Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(1, 3), Spread = 180, Acceleration = Vector3.new(0, -20, 0), Rate = 18,
				RotSpeed = newNumberRange(-300, 300),
			}, {
				Name = "Embers", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb3, 1, rgb2), Size = ns(0, 0.3, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.3, 0.5),
				Speed = newNumberRange(1, 4), Spread = 180, Rate = 26, Brightness = 2.2,
			}, {
				Name = "Dust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(150, 120, 95)), Size = ns(0, 0.6, 1, 1.6), Transparency = ns(0, 0.75, 1, 1),
				LightEmission = 0, LightInfluence = 1,
				Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(0.5, 1.5), Direction = Enum.NormalId.Back,
				Spread = 40,
				Rate = 10,
				Mobile = false,
			},
		},
		Extra = function(p, p2)
			p2.arcs(p, { N = 2, Color = rgb3, Width = 0.4, Bright = 3, Duty = 0.5 })
		end,
	},
	Impact = {
		Duration = 2.8, FlashSize = 7, StarSize = 5, Rings = 3, RingSize = 16, RingGap = 0.09, RingTime = 0.55,
		RingColors = { main, rgb3, rgb2 }, LightPeak = 4.5,
		Sigils = {
			{
				Atlas = AtlasB,
				Quad = 0,
				Size = 13,
				Color = rgb2,
				Spin = 0,
				Draw = 0.28,
				From = 0.3,
				Alpha = 0.05,
				Hold = 1.5,
				Out = 2.6,
			},
		},
		Bursts = {
			{
				Name = "Sparks", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb3, 1, rgb2), Size = ns(0, 0.5, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(12, 22), Spread = 75, Burst = 24, Acceleration = Vector3.new(0, -30, 0), Brightness = 2.4,
			}, {
				Name = "Dust", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(160, 130, 105)), Size = ns(0, 3, 1, 8), Transparency = ns(0, 0.45, 1, 1),
				LightEmission = 0, LightInfluence = 1,
				Lifetime = newNumberRange(1.4, 2), Speed = newNumberRange(5, 10), Spread = 88, Burst = 12, Drag = 2, RotSpeed = newNumberRange(-40, 40),
				Acceleration = Vector3.yAxis,
			},
		},
		Extra = function(p, p2)
			p2.chunks(p, {
				N = 10,
				Size = 0.7,
				Colors = { rgb4, rgb5, rgb6 },
				Speed = { 6, 13 },
				Up = { 12, 22 },
				Gravity = 55,
				Life = 1.6,
			})
			p2.chunks(p, {
				N = 6,
				Size = 0.35,
				Colors = { rgb2, rgb3 },
				Material = Enum.Material.Neon,
				Speed = { 5, 11 },
				Up = { 10, 18 },
				Gravity = 50,
				Life = 1,
			})
			p2.spikes(p, {
				N = 6,
				R = { 2.2, 3.6 },
				H = { 1.4, 2.6 },
				W = 1.4,
				Colors = { rgb4, rgb5, rgb6 },
				Material = Enum.Material.Slate,
				Lean = 0.55,
				Rise = 0.12,
				Hold = 1.7,
				Sink = 2.5,
			})
		end,
	},
})