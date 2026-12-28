local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local _Batch3Engine = require(script.Parent:WaitForChild("_Batch3Engine"))
local rgb, ns, cs = SpearVFXKit.rgb, SpearVFXKit.ns, SpearVFXKit.cs
local newNumberRange = NumberRange.new
local AtlasA, AtlasB = _Batch3Engine.AtlasA, _Batch3Engine.AtlasB

local deep = rgb(24, 60, 160)
local rgb2 = rgb(70, 140, 255)
local color = rgb(170, 210, 255)
local rgb3 = rgb(226, 232, 245)
local hot = rgb(255, 252, 240)
local rgb4 = rgb(255, 205, 90)

local function infinityStream(data, rgb, p, p2, p3)
	local g, handle = data.g, data.handle
	local att = data.bag:add(SpearVFXKit.att(handle, "InfA"))
	local att2 = data.bag:add(SpearVFXKit.att(handle, "InfB"))
	local beam = SpearVFXKit.beam(att, att2, {
		Texture = SpearVFXKit.Tex.RibbonEnergy, Color = cs(0, hot, 0.4, rgb, 1, rgb), Width0 = 0.26, Width1 = 0.04,
		Transparency = ns(0, 0.05, 0.7, 0.35, 1, 1), Brightness = 2.5, Segments = 14, TextureSpeed = 2,
	})
	local function pt(angle): Vector3
		local v = math.sin(angle) ^ 2 + 1
		return Vector3.new(p2 * math.cos(angle) / v, 0, g.zc + p2 * 1.25 * math.sin(angle) * math.cos(angle) / v)
	end
	local function tan(angle)
		local difference = pt(angle + 0.01) - pt(angle - 0.01)
		return if difference.Magnitude > 0.00001 then difference.Unit else Vector3.xAxis
	end
	table.insert(data.updates, function(x)
		local angle = x * p3 + p
		local angle2 = angle - 0.9
		local position = pt(angle)
		local position2 = pt(angle2)
		local v = -tan(angle)
		local v2 = -tan(angle2)

		att.CFrame = CFrame.fromMatrix(position, v, Vector3.yAxis)
		att2.CFrame = CFrame.fromMatrix(position2, v2, Vector3.yAxis)
		local curveSize = (position2 - position).Magnitude / 3
		beam.CurveSize0 = curveSize
		beam.CurveSize1 = curveSize
	end)
end

return _Batch3Engine.Make({
	Name = "Eternity",
	Colors = { deep = deep, main = rgb2, hot = hot },
	Idle = {
		Blade = {
			SheathAlpha = 0.22,
			SheathBright = 2.3,
			SheathW = 1.2,
			EdgeW = 0.26,
			EdgeBright = 2.9,
			EdgeColor = rgb4,
			Flow = 1.3,
			CurrentAlpha = 0.35,
			CurrentW = 0.5,
		},
		GlowSize = 2.6, GlowBright = 1.4, StarSize = 1.5, StarBright = 2.8, BreathPeriod = 2.8, LightRange = 10, StarSpin = 30, MobileRibbons = 2,

		Ribbons = {
			{
				Name = "Sapph", Color = cs(0, rgb2, 0.5, color, 1, deep), Width = 0.32, Period = 2.3, Spin = 3, Arc = 1.6, Lag = 0.5,
				Radius = function(p) return 0.22 + 0.42 * _Batch3Engine.bell(p) end, Brightness = 2.4,
			}, {
				Name = "Gold", Color = cs(0, rgb4, 0.5, hot, 1, rgb4), Width = 0.24, Period = 2.3, Spin = 3, Arc = 1.5, Phase = 0.5, Lag = 0.45,
				Radius = function(p) return 0.22 + 0.42 * _Batch3Engine.bell(p) end, Brightness = 2.3,
			}, {
				Name = "Plat", Texture = SpearVFXKit.Tex.RibbonFoam, Color = cs(0, hot, 1, rgb3), Width = 0.22, Period = 3, Spin = 2.4, Arc = 1.6,
				Dir = -1, Phase = 0.25, Lag = 0.5,
				Radius = function(p) return 0.18 + 0.36 * _Batch3Engine.bell(p) end,
				Brightness = 2,
			},
		},
		Orbiters = {
			{
				N = 5,
				Texture = SpearVFXKit.Tex.Star4,
				Size = 0.5,
				Vary = 1,
				Colors = { hot, rgb4, color },
				Radius = 1.3,
				Period = 5,
				Tilt = CFrame.Angles(0.3, 0, 0),
				Bob = 0.15,
				SpinDeg = 70,
				Brightness = 2.6,
				Transparency = 0.05,
				Twinkle = 2.6,
			},
		},

		Emitters = {
			{
				Name = "Stardust", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0, 0.3, 0.18, 1, 0), Transparency = ns(0, 0.1, 1, 0.5),
				Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(0.6, 1.2), Direction = Enum.NormalId.Front, Spread = 50, Rate = 7, Brightness = 2.4,
				RotSpeed = newNumberRange(-90, 90),
			}, {
				Name = "Motes", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 1, rgb2), Size = ns(0, 0.12, 1, 0), Transparency = ns(0, 0.1, 1, 1),
				Lifetime = newNumberRange(0.7, 1.1), Speed = newNumberRange(0.3, 0.7),
				Spread = 180,
				Rate = 5,
				Brightness = 2.2,
				Mobile = false,
			},
		},
		Extra = function(data, p)
			local g = data.g
			p.cards(data, {
				{
					Atlas = SpearVFXKit.Tex.Ring, Size = 2.5, Color = rgb4, Bright = 2,
					CF = function(x): CFrame
						return CFrame.new(0, 0, g.zc) * CFrame.Angles(x * 0.9, x * 0.6, 0)
					end,
					Trans = function(): number return 0.2 end,
				}, {
					Atlas = SpearVFXKit.Tex.Ring, Size = 2.1, Color = color, Bright = 2,
					CF = function(x): CFrame
						return CFrame.new(0, 0, g.zc) * CFrame.Angles(-x * 0.7 + 1.2, 0, x * 0.8)
					end,
					Trans = function(): number return 0.25 end,
				}, {
					Atlas = AtlasB, Quad = 3, Size = 2.2, Color = rgb4, Bright = 2.2,
					CF = function() return CFrame.new(0, 0, g.root + 0.15) * SpearVFXKit.FACE_AXIS end,
					Rot = function(x): number return math.sin(x * 0.8) * 12 end, Trans = function(x): number
						return math.sin(x * 2.1) * 0.12 + 0.25
					end,
				},
			})
			infinityStream(data, rgb4, 0, g.hw + 0.55, 2.2)
			if not SpearVFXKit.Mobile then infinityStream(data, rgb2, math.pi, g.hw + 0.55, 2.2) end
		end,
	},
	Flight = {
		StreamW = 2.4, BodyW = 1.3, Length = 11,
		EdgeColor = rgb4, MobileRibbons = 2,
		Ribbons = {
			{
				Name = "FSapph",
				Color = cs(0, color, 0.4, rgb2, 1, deep),
				Width = 0.5,
				Period = 0.6,
				Spin = 7,
				Arc = 2,
				Radius = 0.8,
				Lag = 1.7,
				Brightness = 2.5,
			},
			{
				Name = "FWhite",
				Texture = SpearVFXKit.Tex.RibbonFoam,
				Color = cs(0, hot, 1, rgb3),
				Width = 0.4,
				Period = 0.6,
				Spin = 7,
				Arc = 2,
				Radius = 0.8,
				Phase = 0.33,
				Lag = 1.7,
				Brightness = 2.3,
			},
			{
				Name = "FGold",
				Color = cs(0, hot, 0.3, rgb4, 1, rgb4),
				Width = 0.34,
				Period = 0.6,
				Spin = 7,
				Arc = 2,
				Radius = 0.8,
				Phase = 0.66,
				Lag = 1.7,
				Brightness = 2.4,
			},
		},
		Emitters = {
			{
				Name = "GoldStreaks", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0.4, 1, 0.05), Transparency = ns(0, 0.15, 1, 1),
				Lifetime = newNumberRange(0.25, 0.4),
				Speed = newNumberRange(6, 10), Direction = Enum.NormalId.Back, Spread = 20, Rate = 22, Brightness = 2.2, Orientation = Enum.ParticleOrientation.VelocityParallel,
				Rotation = newNumberRange(0, 0),
			}, {
				Name = "Stars", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, color), Size = ns(0, 0.5, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.5, 0.8),
				Speed = newNumberRange(0.5, 2), Spread = 180, Rate = 26, Brightness = 2.4, RotSpeed = newNumberRange(-120, 120),
			},
		},
		Extra = function(p, p2)
			p2.peel(p, {
				Atlas = AtlasB,
				Quad = 3,
				Size = 2.4,
				Color = rgb4,
				Every = 0.18,
				Life = 0.5,
				Spin = 30,
				Alpha = 0.3,
				Bright = 2,
			})
		end,
	},
	Impact = {
		Duration = 3.2, FlashSize = 9, StarSize = 8, Rings = 4, RingSize = 18, RingGap = 0.1, RingTime = 0.8,
		RingColors = { rgb2, hot, rgb4, color }, LightPeak = 4.5, LightRange = 14,
		Sigils = {
			{
				Atlas = AtlasB,
				Quad = 3,
				Size = 13,
				Color = rgb4,
				Spin = 10,
				Draw = 0.45,
				Alpha = 0.06,
				Hold = 1.8,
				Out = 3,
			},
			{
				Atlas = SpearVFXKit.Tex.Ring,
				Size = 9,
				Color = color,
				Spin = -30,
				Delay = 0.1,
				Draw = 0.4,
				From = 0.2,
				Alpha = 0.15,
				Hold = 1.5,
				Out = 2.7,
			},
		},
		Pillar = { Height = 18, Width = 1.7, Color = rgb2, Bright = 2.2 },
		Bursts = {
			{
				Name = "Light", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, hot, 0.4, color, 1, rgb2), Size = ns(0, 0.6, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.6, 1),
				Speed = newNumberRange(16, 26), Spread = 85, Burst = 28, Drag = 1.5, Brightness = 2.4,
			}, {
				Name = "Stars", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, hot, 1, rgb4), Size = ns(0, 0.8, 1, 0), Transparency = ns(0, 0, 1, 1),
				Lifetime = newNumberRange(0.8, 1.4),
				Speed = newNumberRange(4, 10), Spread = 90, Burst = 18, Drag = 2, Acceleration = Vector3.new(0, 2.5, 0), RotSpeed = newNumberRange(-180, 180),
				Brightness = 2.6,
				Delay = 0.1,
			},
		},
		Extra = function(p, data)
			data.risers(p, {
				N = 3,
				Atlas = SpearVFXKit.Tex.Ring,
				Size = 8,
				Colors = { rgb4, hot, rgb2 },
				Height = 8,
				T0 = 0.12,
				Gap = 0.15,
				Life = 1.4,
				Spin = 30,
			})
			data.rays(p, {
				N = 14,
				Len = 11,
				Width = 0.6,
				Colors = { hot, color, rgb4, rgb2 },
				T0 = 0.02,
				T1 = 0.7,
				Tilt = 0.8,
			})
			data.shell(p, { Color = color, R0 = 0.6, R1 = 7, T0 = 0, T1 = 0.45, Alpha = 0.2 })
		end,
	},
})