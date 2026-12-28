local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local edgeColor = rgb(205, 222, 235)
local color = rgb(120, 225, 255)
local deep = rgb(40, 125, 160)
local rgb2 = rgb(245, 253, 255)

return _Batch3Engine.Make({
	Name = "Galeweave",
	Colors = { deep = deep, main = rgb(70, 195, 255), hot = rgb(185, 240, 255), white = rgb2 },
	Idle = {
		Blade = {
			SheathAlpha = 0.4,
			SheathBright = 1.9,
			EdgeW = 0.18,
			EdgeBright = 2.3,
			EdgeColor = edgeColor,
			Flow = 1.8,
			CurrentAlpha = 0.55,
		},
		GlowSize = 2.2, GlowBright = 1.2, StarSize = 1.1, BreathPeriod = 2.2, LightRange = 8,

		Ribbons = {
			{
				Name = "GaleA", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, edgeColor, 0.5, rgb2, 1, color), Width = 0.34, Period = 1.5,
				Spin = 5, Arc = 2.3, Lag = 0.55,
				Radius = function(p) return 0.22 + 0.5 * _Batch3Engine.bell(p) end, Brightness = 2.2, TextureSpeed = 2,
			}, {
				Name = "GaleB", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, color, 0.5, rgb2, 1, edgeColor), Width = 0.28, Period = 1.9,
				Spin = 4.2, Arc = 2, Dir = -1, Phase = 0.5, Lag = 0.5,
				Radius = function(p) return 0.2 + 0.42 * _Batch3Engine.bell(p) end,
				Brightness = 2,
			},
		},
		Badges = {
			{
				Atlas = AtlasA,
				Quad = 0,
				Size = 1.3,
				At = "tip",
				Color = rgb2,
				Bright = 1.6,
				Alpha = 0.45,
				Spin = -260,
				Back = 0.1,
			},
		},
		Emitters = {
			{
				Name = "Gusts", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, rgb2, 1, color), Size = ns(0, 0.05, 0.4, 0.22, 1, 0), Transparency = ns(0, 0.3, 1, 1),
				Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(3.5, 5.5), Direction = Enum.NormalId.Front, Spread = 28, Rate = 9,
				Brightness = 1.6,
				Orientation = Enum.ParticleOrientation.VelocityParallel, Locked = true, Rotation = newNumberRange(0, 0),
			}, {
				Name = "Wisps", Texture = SpearVFXKit.Tex.Smoke, Color = cs(edgeColor), Size = ns(0, 0.25, 1, 0.7), Transparency = ns(0, 0.75, 1, 1),
				Lifetime = newNumberRange(0.6, 0.9), Speed = newNumberRange(0.6, 1.2), Spread = 180, Rate = 4, Brightness = 1.2, RotSpeed = newNumberRange(-200, 200),
				Mobile = false,
			},
		},
	},
	Flight = {
		StreamW = 1.7, BodyW = 0.9,
		BodyTex = SpearVFXKit.Tex.RibbonFoam, Length = 8,
		Ribbons = {
			{
				Name = "AirA",
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Color = cs(0, rgb2, 1, color),
				Width = 0.42,
				Period = 0.45,
				Spin = 9,
				Arc = 2.4,
				Radius = 0.75,
				Lag = 1.4,
				Brightness = 2.2,
			},
			{
				Name = "AirB",
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Color = cs(0, edgeColor, 1, color),
				Width = 0.34,
				Period = 0.6,
				Spin = 8,
				Arc = 2.2,
				Radius = 0.6,
				Dir = -1,
				Phase = 0.5,
				Lag = 1.2,
				Brightness = 2,
			},
		},
		Emitters = {
			{
				Name = "Streams", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, rgb2, 1, color), Size = ns(0, 0.3, 1, 0.05), Transparency = ns(0, 0.25, 1, 1),
				Lifetime = newNumberRange(0.25, 0.4), Speed = newNumberRange(6, 10), Direction = Enum.NormalId.Back, Spread = 18, Rate = 28, Brightness = 1.8,
				Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = newNumberRange(0, 0),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = AtlasA,
				Quad = 0,
				Size = 2.4,
				Color = color,
				Every = 0.12,
				Life = 0.45,
				Spin = -300,
				Alpha = 0.35,
				Bright = 1.6,
			})
		end,
	},
	Impact = {
		Duration = 2.3, FlashSize = 6, StarSize = 5, Rings = 3, RingSize = 13, RingGap = 0.1, RingTime = 0.65,
		RingColors = { rgb2, color, edgeColor }, LightPeak = 3.5,
		Sigils = {
			{
				Atlas = AtlasA,
				Quad = 0,
				Size = 10,
				Color = color,
				Spin = -320,
				Draw = 0.3,
				Alpha = 0.15,
				Hold = 1,
				Out = 2,
			},
		},
		Bursts = {
			{
				Name = "Wisps", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, rgb2, 1, color), Size = ns(0, 0.5, 1, 0.1), Transparency = ns(0, 0.2, 1, 1),
				Lifetime = newNumberRange(0.4, 0.7),
				Speed = newNumberRange(16, 24), Drag = 4, Spread = 85, Burst = 22, Brightness = 1.8, Orientation = Enum.ParticleOrientation.VelocityParallel,
				Rotation = newNumberRange(0, 0),
			}, {
				Name = "Air", Texture = SpearVFXKit.Tex.Smoke, Color = cs(edgeColor), Size = ns(0, 2, 1, 5), Transparency = ns(0, 0.55, 1, 1),
				Lifetime = newNumberRange(1, 1.4),
				Speed = newNumberRange(4, 8), Spread = 90, Burst = 8, RotSpeed = newNumberRange(120, 260),
				Acceleration = Vector3.new(0, 3, 0),
				Brightness = 1,
				Mobile = false,
			},
		},
		Extra = function(p, p2)
			p2.swirl(p, {
				N = 4,
				R0 = 0.8,
				R1 = 4.5,
				Y0 = 0.4,
				Y1 = 5,
				T0 = 0,
				T1 = 1.3,
				Spin = 9,
				Arc = 2.2,
				Width = 0.9,
				Color = cs(0, rgb2, 1, color),
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Bright = 2.2,
			})
		end,
	},
})