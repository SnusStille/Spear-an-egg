local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(70, 55, 120)
local rgb2 = rgb(185, 165, 255)
local color = rgb(215, 200, 255)
local hot = rgb(255, 250, 235)
local edgeColor = rgb(205, 215, 230)

return _Batch3Engine.Make({
	Name = "Requiem",
	Colors = { deep = deep, main = rgb2, hot = hot },
	Idle = {
		Blade = {
			SheathTex = SpearVFXKit.Tex.RibbonFoam, SheathAlpha = 0.35, SheathBright = 2, SheathW = 1.05, EdgeTex = SpearVFXKit.Tex.RibbonFoam,
			EdgeW = 0.26, EdgeBright = 2.4,
			EdgeColor = edgeColor,
			Flow = 0.7,
			CurrentAlpha = 0.5,
		},
		GlowSize = 2.4, GlowBright = 1.2, StarSize = 1.1, BreathPeriod = 3.2, LightRange = 8, StarSpin = 15, MobileRibbons = 2,
		Ribbons = {
			{
				Name = "SpiritA", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, hot, 0.5, color, 1, rgb2), Width = 0.3, Period = 2.8, Spin = 2.2,
				Arc = 1.8, Lag = 0.7,
				Radius = function(p, radius)
					return 0.16 + 0.36 * _Batch3Engine.bell(p) + math.sin(radius * 2 + p * 6) * 0.05
				end,
				Brightness = 2, TextureSpeed = 0.8,
			}, {
				Name = "SpiritB", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, edgeColor, 0.5, hot, 1, rgb2), Width = 0.24, Period = 3.3,
				Spin = 1.8, Arc = 1.6, Dir = -1, Phase = 0.35, Lag = 0.6,
				Radius = function(p, radius)
					return 0.16 + 0.32 * _Batch3Engine.bell(p) + math.cos(radius * 2.4 + p * 6) * 0.05
				end,
				Brightness = 1.9,
			}, {
				Name = "SpiritC", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, color, 1, deep), Width = 0.2, Period = 2.4, Spin = 2.6,
				Arc = 1.4, Phase = 0.7, Lag = 0.5,
				Radius = function(p) return 0.14 + 0.28 * _Batch3Engine.bell(p) end,
				Brightness = 1.8,
			},
		},
		Emitters = {
			{
				Name = "Souls", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.1, 0.3, 0.3, 1, 0), Transparency = ns(0, 0.3, 1, 1),
				Lifetime = newNumberRange(1.2, 1.8), Speed = newNumberRange(0.2, 0.5), Spread = 180, Acceleration = Vector3.new(0, 0.9, 0), Rate = 5,
				Brightness = 1.8,
			}, {
				Name = "Veil", Texture = SpearVFXKit.Tex.Smoke, Color = cs(color), Size = ns(0, 0.3, 1, 0.9), Transparency = ns(0, 0.8, 1, 1),
				Lifetime = newNumberRange(1, 1.5), Speed = newNumberRange(0.2, 0.4), Spread = 180, Acceleration = Vector3.new(0, 0.6, 0), Rate = 3,
				RotSpeed = newNumberRange(-40, 40),
				Brightness = 1.2,
				Mobile = false,
			},
		},
		Extra = function(p, p2)
			local g = p.g
			local list = {}
			for i = 0, 1 do
				table.insert(list, {
					Atlas = AtlasA, Quad = 3, Size = 1.3, Color = if i == 0 then hot else color, Bright = 1.8,
					CF = function(x)
						local remainder = (x / 3.4 + i * 0.5) % 1
						return CFrame.new(0, 0, SpearVFXKit.lerp(g.butt - 1.2, g.root - 0.3, remainder))
							* SpearVFXKit.FACE_AXIS
					end,
					Rot = function(x) return x * 25 * (i == 0 and 1 or -1) end,
					Trans = function(x)
						local remainder = (x / 3.4 + i * 0.5) % 1
						return 1 - 0.7 * _Batch3Engine.bell(remainder)
					end,
				})
			end
			p2.cards(p, list)
		end,
	},
	Flight = {
		StreamW = 2, BodyW = 1.1,
		BodyTex = SpearVFXKit.Tex.RibbonFoam, Length = 10, EdgeColor = edgeColor,
		Ribbons = {
			{
				Name = "FGhostA",
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Color = cs(0, hot, 1, rgb2),
				Width = 0.5,
				Period = 0.7,
				Spin = 6,
				Arc = 2.2,
				Radius = 0.75,
				Lag = 1.7,
				Brightness = 2.2,
			},
			{
				Name = "FGhostB",
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Color = cs(0, color, 1, deep),
				Width = 0.4,
				Period = 0.8,
				Spin = 5,
				Arc = 2,
				Radius = 0.6,
				Dir = -1,
				Phase = 0.5,
				Lag = 1.5,
				Brightness = 2,
			},
		},
		Emitters = {
			{
				Name = "Souls", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.4, 1, 0), Transparency = ns(0, 0.2, 1, 1),
				Lifetime = newNumberRange(0.5, 0.9),
				Speed = newNumberRange(0.5, 1.5),
				Spread = 180,
				Acceleration = Vector3.new(0, 2, 0),
				Rate = 20,
				Brightness = 2,
			},
		},
		Extra = function(p, p2)
			p2.afterimages(p, { Color = color, Every = 0.07, Life = 0.34, Alpha = 0.3, Max = 5 })
		end,
	},
	Impact = {
		Duration = 3, FlashSize = 7, StarSize = 5.5, Rings = 2, RingSize = 13,
		RingColors = { rgb2, hot }, LightPeak = 3.8,
		Sigils = {
			{
				Atlas = AtlasA,
				Quad = 3,
				Size = 11,
				Color = color,
				Spin = 18,
				Draw = 0.45,
				Alpha = 0.1,
				Hold = 1.6,
				Out = 2.8,
			},
		},
		Pillar = { Height = 16, Width = 1.8, Color = rgb2, Bright = 2 },
		Bursts = {
			{
				Name = "Fragments", Texture = SpearVFXKit.Tex.Shard, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.5, 1, 0), Transparency = ns(0, 0, 0.6, 0.2, 1, 1),
				Lifetime = newNumberRange(1, 1.6),
				Speed = newNumberRange(6, 12), Spread = 70, Burst = 20, Drag = 2.5, Acceleration = Vector3.new(0, 5, 0), RotSpeed = newNumberRange(-200, 200),
				Brightness = 2.2,
			}, {
				Name = "Souls", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, hot, 1, color), Size = ns(0, 0.6, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(1.2, 2),
				Speed = newNumberRange(2, 5),
				Spread = 60,
				Burst = 14,
				Acceleration = Vector3.new(0, 6, 0),
				Brightness = 2,
				Delay = 0.2,
			},
		},
		Extra = function(p, p2)
			p2.risers(p, {
				N = 3,
				Atlas = AtlasA,
				Quad = 3,
				Size = 7,
				Colors = { hot, color, rgb2 },
				Height = 7,
				T0 = 0.15,
				Gap = 0.18,
				Life = 1.3,
				Spin = 35,
			})
			p2.swirl(p, {
				N = 3, R0 = 2.5, R1 = 0.6, Y0 = 0.5, Y1 = 9, T0 = 0.3, T1 = 2, Spin = 4, Arc = 1.8, Width = 0.6, Color = cs(0, hot, 1, rgb2),
				Texture = SpearVFXKit.Tex.RibbonFoam, Bright = 2, Rise = 1.2, Ease = function(p)
					return p
				end,
			})
		end,
	},
})