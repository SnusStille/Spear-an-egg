local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local rgb, ns = SpearVFXKit.rgb, SpearVFXKit.ns
local newNumberRange = NumberRange.new
local newVector2 = Vector2.new

local function seq(...): ColorSequence
	local args = { ... }
	local colorSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local _ = {
	FlameBody = "rbxassetid://120629113565938",
	FlameSheet = "rbxassetid://140443864957096",
	Current = "rbxassetid://115331282253382",
	FlameFlip = "rbxassetid://71276939737851",
	WaterRibbon = "rbxassetid://85720489138396",
	WaterSheet = "rbxassetid://97903667661019",
	Ember = "rbxassetid://105421136078343",
	Droplet = "rbxassetid://114099957758126",
	Ring = "rbxassetid://101447873396964",
}

local dict = {
	Fire = {
		bez = {
			outerA = {
				newVector2(0.24, -2.44),
				newVector2(0.559, -0.829),
				1.5,
				newVector2(1.583, -2.11),
				newVector2(0.595, 0.804),
				0.2,
			},
			outerB = {
				newVector2(1.447, -2.558),
				newVector2(0.412, 0.911),
				0.05,
				newVector2(0.86, -0.72),
				newVector2(-0.882, 0.471),
				1.1,
			},
			innerA = {
				newVector2(0.86, -0.72),
				newVector2(0.545, -0.838),
				0.1,
				newVector2(0.989, -1.982),
				newVector2(-0.583, -0.813),
				0.7,
			},
			innerB = {
				newVector2(1.149, -1.545),
				newVector2(-0.108, -0.994),
				0.35,
				newVector2(0.24, -2),
				newVector2(-0.698, 0.717),
				0.75,
			},
		},
		outer = {
			newVector2(0.24, -2.44),
			newVector2(0.333, -2.58),
			newVector2(0.433, -2.716),
			newVector2(0.559, -2.825),
			newVector2(0.71, -2.9),
			newVector2(0.873, -2.938),
			newVector2(1.038, -2.915),
			newVector2(1.163, -2.806),
			newVector2(1.24, -2.689),
			newVector2(1.343, -2.713),
			newVector2(1.438, -2.574),
			newVector2(1.496, -2.418),
			newVector2(1.485, -2.251),
			newVector2(1.475, -2.126),
			newVector2(1.584, -2.102),
			newVector2(1.589, -1.934),
			newVector2(1.566, -1.769),
			newVector2(1.484, -1.623),
			newVector2(1.479, -1.504),
			newVector2(1.47, -1.369),
			newVector2(1.395, -1.219),
			newVector2(1.275, -1.103),
			newVector2(1.216, -1.01),
			newVector2(1.148, -0.892),
			newVector2(1.009, -0.799),
			newVector2(0.86, -0.72),
		},
		inner = {
			newVector2(0.86, -0.72),
			newVector2(0.933, -0.831),
			newVector2(1.002, -0.944),
			newVector2(1.058, -1.064),
			newVector2(1.104, -1.189),
			newVector2(1.138, -1.317),
			newVector2(1.152, -1.449),
			newVector2(1.145, -1.581),
			newVector2(1.12, -1.712),
			newVector2(1.077, -1.837),
			newVector2(1.011, -1.952),
			newVector2(0.926, -2.054),
			newVector2(0.821, -2.134),
			newVector2(0.7, -2.189),
			newVector2(0.57, -2.203),
			newVector2(0.442, -2.17),
			newVector2(0.333, -2.095),
			newVector2(0.24, -2),
		},
	},
	Water = {
		bez = {
			outerA = {
				newVector2(0.24, -2.44),
				newVector2(0.583, -0.813),
				1.35,
				newVector2(1.612, -2.162),
				newVector2(0.165, 0.986),
				0.25,
			},
			outerB = {
				newVector2(1.422, -2.562),
				newVector2(0.557, 0.831),
				0.8,
				newVector2(0.905, -0.798),
				newVector2(-0.962, 0.274),
				0.45,
			},
			innerA = {
				newVector2(0.905, -0.798),
				newVector2(-0.94, -0.341),
				0.55,
				newVector2(0.967, -1.944),
				newVector2(-0.416, -0.91),
				1.35,
			},
			innerB = {
				newVector2(1.141, -1.535),
				newVector2(-0.225, -0.974),
				0.05,
				newVector2(0.24, -2),
				newVector2(-0.698, 0.716),
				0.9,
			},
		},
		outer = {
			newVector2(0.24, -2.44),
			newVector2(0.322, -2.558),
			newVector2(0.408, -2.672),
			newVector2(0.511, -2.772),
			newVector2(0.636, -2.841),
			newVector2(0.773, -2.884),
			newVector2(0.915, -2.9),
			newVector2(1.056, -2.877),
			newVector2(1.186, -2.819),
			newVector2(1.297, -2.728),
			newVector2(1.385, -2.615),
			newVector2(1.466, -2.496),
			newVector2(1.542, -2.375),
			newVector2(1.596, -2.243),
			newVector2(1.614, -2.101),
			newVector2(1.593, -1.959),
			newVector2(1.554, -1.821),
			newVector2(1.52, -1.682),
			newVector2(1.496, -1.54),
			newVector2(1.472, -1.399),
			newVector2(1.428, -1.263),
			newVector2(1.353, -1.141),
			newVector2(1.256, -1.035),
			newVector2(1.153, -0.935),
			newVector2(1.038, -0.85),
			newVector2(0.905, -0.798),
		},
		inner = {
			newVector2(0.905, -0.798),
			newVector2(0.808, -0.867),
			newVector2(0.911, -0.956),
			newVector2(1.015, -1.042),
			newVector2(1.09, -1.15),
			newVector2(1.126, -1.28),
			newVector2(1.148, -1.413),
			newVector2(1.138, -1.548),
			newVector2(1.097, -1.676),
			newVector2(1.038, -1.797),
			newVector2(0.978, -1.919),
			newVector2(0.918, -2.04),
			newVector2(0.83, -2.141),
			newVector2(0.71, -2.201),
			newVector2(0.576, -2.207),
			newVector2(0.446, -2.171),
			newVector2(0.335, -2.096),
			newVector2(0.24, -2),
		},
	},
}

local dict2 = {
	Fire = {
		white = rgb(255, 205, 160), hot = rgb(255, 112, 38), main = rgb(250, 62, 16), deep = rgb(215, 22, 12), dark = rgb(140, 10, 8), sheet = "rbxassetid://140443864957096",
		body = "rbxassetid://120629113565938", ribbon = "rbxassetid://120629113565938",
		light = rgb(255, 95, 40),
	},
	Water = {
		white = rgb(235, 252, 255), hot = rgb(150, 238, 255), main = rgb(40, 185, 255), deep = rgb(20, 110, 255), dark = rgb(12, 60, 200), sheet = "rbxassetid://97903667661019",
		body = "rbxassetid://85720489138396", ribbon = "rbxassetid://85720489138396",
		light = rgb(80, 190, 255),
	},
}

local function att(parent, name, position, p)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	if p then
		attachment.CFrame = CFrame.fromMatrix(position, p.Unit, Vector3.yAxis)
	else
		attachment.Position = position
	end
	attachment.Parent = parent
	return attachment
end
local function beam(attachment0, attachment1, options)
	local beam2 = Instance.new("Beam")
	beam2.Attachment0 = attachment0
	beam2.Attachment1 = attachment1
	beam2.Texture = options.Texture
	beam2.TextureMode = Enum.TextureMode.Wrap
	beam2.TextureLength = options.Length or 1
	beam2.TextureSpeed = options.Speed or 0
	beam2.Width0, beam2.Width1 = options.W0, options.W1
	beam2.Color = options.Color
	beam2.Transparency = options.Trans or ns(0, 1, 0.18, 0, 0.82, 0, 1, 1)
	beam2.LightEmission = options.LE or 1
	beam2.LightInfluence = 0
	beam2.Brightness = options.Brightness or 2.5
	beam2.FaceCamera = options.Face ~= false
	beam2.Segments = options.Segments or 16
	beam2.CurveSize0, beam2.CurveSize1 = options.C0 or 0, options.C1 or 0
	beam2.ZOffset = options.Z or 0
	beam2.Parent = attachment0
	return beam2
end

local ElementalEngine = {}

function ElementalEngine.Make(key: string)
	local entry, entry2 = dict[key], dict2[key]
	local isFire = key == "Fire"
	local functions = {}

	local function startIdle(instance, object)
		local spear = SpearVFXKit.spear(instance)
		if not spear then return nil end
		local handle = spear.handle
		local scale = instance:GetScale()
		local mobile = SpearVFXKit.Mobile
		local v, butt = -spear.tip, spear.butt
		local function P3(x, z)
			return Vector3.new(x, 0, z) * scale
		end
		local function A(text, position, p)
			return object:add(att(handle, text, position, p))
		end
		local attachment = A("ETButt", Vector3.new(0, 0, butt + 0.15 * scale))
		local attachment1 = A("ETTip", Vector3.new(0, 0, v - 0.25 * scale))
		local attachment2 = A("ETCore", Vector3.new(0, 0, -1.9) * scale)
		A("ETCollar", Vector3.new(0, 0, -1.15) * scale)
		local attachment0 = A("ETRoot", Vector3.new(0, 0, -0.6) * scale)

		local beam2 = beam(attachment, attachment2, {
			Texture = SpearVFXKit.Tex.GlowSoft, W0 = 0.5 * scale, W1 = 1.5 * scale, Color = seq(0, entry2.deep, 0.6, entry2.main, 1, entry2.hot),
			Brightness = 2.4, Z = -0.2,
			Trans = ns(0, 1, 0.2, 0.3, 0.75, 0.2, 1, 1),
		})
		local beam3 = beam(attachment, attachment2, {
			Texture = entry2.sheet, Length = 2.2 * scale, Speed = -1.7, W0 = 0.38 * scale, W1 = 1.15 * scale,
			Color = seq(0, entry2.deep, 0.5, entry2.main, 1, entry2.hot), Brightness = 3, Trans = ns(0, 1, 0.18, 0.05, 0.78, 0.05, 1, 1),
		})
		beam(attachment, attachment2, {
			Texture = "rbxassetid://115331282253382", Length = 1.7 * scale, Speed = -2.4, W0 = 0.3 * scale, W1 = 0.95
				* scale,
			Color = seq(0, entry2.main, 1, entry2.hot), Brightness = 3.2, Z = 0.06, Trans = ns(0, 1, 0.16, 0.05, 0.8, 0.05, 1, 1),
		})
		beam(attachment, attachment1, {
			Texture = "rbxassetid://115331282253382", Length = 1.3 * scale, Speed = -3, W0 = 0.16 * scale, W1 = 0.32
				* scale,
			Color = seq(0, entry2.hot, 0.5, entry2.white, 1, entry2.hot), Brightness = 3.6, Z = 0.14, Trans = ns(0, 1, 0.12, 0.05, 0.9, 0.05, 1, 1),
		})
		local list = {}
		for i = 1, if mobile then 2 else 4 do
			local a0 = A("ETStreak" .. i .. "a", Vector3.zero)
			local a1 = A("ETStreak" .. i .. "b", Vector3.zero)
			local b = beam(a0, a1, {
				Texture = "rbxassetid://115331282253382", Length = 1.1 * scale, Speed = -(i * 0.7 + 3), W0 = 0.08
					* scale,
				W1 = 0.14 * scale,
				Color = seq(0, entry2.main, 0.5, entry2.white, 1, entry2.hot), Brightness = 3.4, Z = 0.1, Trans = ns(0, 1, 0.2, 0.1, 0.8, 0.1, 1, 1),
			})
			table.insert(list, {
				a0 = a0,
				a1 = a1,
				b = b,
				ang = i * (2 * math.pi) / 4,
				r = (i % 2 * 0.05 + 0.26) * scale,
				spd = i * 0.15 + 0.5,
			})
		end

		local list2 = {}
		local v2
		if isFire then
			v2 = {
				{ r = 0.34, rh = 0.7, w = 0.55, arc = 2.4, pitch = 0.9, spin = 2.3, dur = 2.2, ph = 0, z1 = -1.9 },
				{ r = 0.42, rh = 0.5, w = 0.45, arc = 2.1, pitch = 0.8, spin = -1.9, dur = 2.7, ph = 0.33, z1 = -1.15 },
				{
					r = 0.3,
					rh = 0.45,
					w = 0.4,
					arc = 2.6,
					pitch = 1,
					spin = 2.8,
					dur = 1.9,
					ph = 0.66,
					z1 = -1.9,
				},
			}
		else
			v2 = {
				{ r = 0.4, rh = 0.75, w = 0.6, arc = 3.2, pitch = 1.4, spin = 1.6, dur = 2.8, ph = 0, z1 = -1.9 },
				{ r = 0.48, rh = 0.55, w = 0.5, arc = 2.8, pitch = 1.2, spin = -1.3, dur = 3.3, ph = 0.33, z1 = -1.15 },
				{
					r = 0.36,
					rh = 0.5,
					w = 0.42,
					arc = 3.4,
					pitch = 1.5,
					spin = 1.9,
					dur = 2.4,
					ph = 0.66,
					z1 = -1.9,
				},
			}
		end
		if mobile then v2 = { v2[1], v2[3] } end
		for k, sp in v2 do
			local a0 = A("ETRib" .. k .. "h", Vector3.zero)
			local a1 = A("ETRib" .. k .. "t", Vector3.zero)
			local b = beam(a0, a1, {
				Texture = entry2.ribbon, Length = 0.9 * scale, Speed = -2.2, W0 = 0, W1 = 0,
				Color = seq(0, entry2.white, 0.3, entry2.hot, 1, entry2.main), Brightness = 3, Z = 0.08, Trans = ns(0, 1, 0.12, 0, 0.6, 0.15, 1, 1),
			})
			table.insert(list2, { a0 = a0, a1 = a1, b = b, sp = sp })
		end

		local list3 = {}
		for _, v3 in { 1, -1 } do
			local function bezAtts(text, list)
				local item = list[1]
				local item2 = list[2]
				local item3 = list[3]
				local item4 = list[4]
				local item5 = list[5]
				local item6 = list[6]
				local result = A(text .. "0", P3(item.X * v3, item.Y), Vector3.new(item2.X * v3, 0, item2.Y))
				local result2 = A(text .. "1", P3(item4.X * v3, item4.Y), Vector3.new(item5.X * v3, 0, item5.Y))
				return result, result2, item3 * scale, item6 * scale
			end
			for _, v4 in { "outerA", "outerB" } do
				local attachment0_2, attachment1_2, c0, c1 = bezAtts("ET" .. v4 .. v3, entry.bez[v4])
				local isOuterA = v4 == "outerA"

				beam(attachment0_2, attachment1_2, {
					Texture = SpearVFXKit.Tex.GlowSoft, W0 = (isOuterA and 0.78 or 0.7) * scale, W1 = (
						isOuterA and 0.7
						or 0.3
					)
						* scale,
					C0 = c0, C1 = c1,
					Color = seq(0, entry2.main, 1, entry2.deep), Brightness = 2.2, Z = -0.05, Segments = 20, Trans = ns(0, 1, 0.2, 0.35, 0.8, 0.35, 1, 1),
				})
				table.insert(list3, beam(attachment0_2, attachment1_2, {
					Texture = entry2.sheet, Length = 1.1 * scale, Speed = -(1.8 + (isOuterA and 0 or 0.4)), W0 = (
						isOuterA and 0.48
						or 0.42
					)
						* scale,
					W1 = (isOuterA and 0.42 or 0.16) * scale, C0 = c0, C1 = c1, Color = seq(0, entry2.hot, 0.5, entry2.main, 1, entry2.deep),
					Brightness = 3.2, Segments = 22, Z = 0.02,
					Trans = ns(0, 1, 0.15, 0.03, 0.85, 0.05, 1, 1),
				}))
				beam(attachment0_2, attachment1_2, {
					Texture = "rbxassetid://115331282253382", Length = 0.9 * scale, Speed = -2.8, W0 = 0.3 * scale, W1 = (
						isOuterA and 0.26
						or 0.1
					)
						* scale,
					C0 = c0, C1 = c1,
					Color = seq(0, entry2.white, 0.5, entry2.hot, 1, entry2.main), Brightness = 3.6, Segments = 22, Z = 0.08, Trans = ns(0, 1, 0.15, 0, 0.85, 0.05, 1, 1),
				})
			end
			for _, v4 in { "innerA", "innerB" } do
				local attachment0_2, attachment1_2, c0, c1 = bezAtts("ET" .. v4 .. v3, entry.bez[v4])

				table.insert(list3, beam(attachment0_2, attachment1_2, {
					Texture = entry2.body, Length = 0.8 * scale, Speed = -1.6, W0 = 0.32 * scale, W1 = 0.42 * scale, C0 = c0, C1 = c1,
					Color = seq(0, entry2.main, 0.5, entry2.hot, 1, entry2.main), Brightness = 2.8, Segments = 20, Z = 0.03, Trans = ns(0, 1, 0.18, 0.08, 0.82, 0.08, 1, 1),
				}))
				beam(attachment0_2, attachment1_2, {
					Texture = "rbxassetid://115331282253382", Length = 0.7 * scale, Speed = -2.4, W0 = 0.14 * scale, W1 = 0.18
						* scale,
					C0 = c0, C1 = c1,
					Color = seq(0, entry2.white, 1, entry2.hot), Brightness = 3.4, Segments = 20, Z = 0.07, Trans = ns(0, 1, 0.2, 0.05, 0.8, 0.05, 1, 1),
				})
			end
		end

		local function pathOf(pts)
			local list = { 0 }
			local len = 0
			for i = 2, #pts do
				len += (pts[i] - pts[i - 1]).Magnitude
				list[i] = len
			end
			return { pts = pts, L = list, len = len }
		end
		local paths = { outer = pathOf(entry.outer), inner = pathOf(entry.inner) }
		local function sample(path, value: number)
			local product = math.clamp(value, 0, 1) * path.len
			local pts, l = path.pts, path.L
			for i = 2, #pts do
				if product <= l[i] then
					local alpha = (product - l[i - 1]) / math.max(1e-6, l[i] - l[i - 1])
					return pts[i - 1]:Lerp(pts[i], alpha), (pts[i] - pts[i - 1]).Unit
				end
			end

			return pts[#pts], (pts[#pts] - pts[#pts - 1]).Unit
		end
		local list4 = {}
		local v3 = {
			{ path = "outer", dur = 1.25, ph = 0, len = 0.2, w = 0.5 },
			{ path = "outer", dur = 1.25, ph = 0.5, len = 0.16, w = 0.4 },
			{ path = "inner", dur = 1.6, ph = 0.25, len = 0.22, w = 0.34 },
		}
		if mobile then v3 = { v3[1], v3[3] } end
		for _, sx in { 1, -1 } do
			for k, rs in v3 do
				local a0 = A("ETRun" .. k .. sx .. "h", Vector3.zero)
				local a1 = A("ETRun" .. k .. sx .. "t", Vector3.zero)
				local b = beam(a0, a1, {
					Texture = "rbxassetid://115331282253382", Length = 0.5 * scale, Speed = -4, W0 = rs.w * scale, W1 = 0.02
						* scale,
					Color = seq(0, entry2.white, 0.35, entry2.hot, 1, entry2.main), Brightness = 4, Segments = 12, Z = 0.12, Trans = ns(0, 0, 0.6, 0.25, 1, 1),
				})
				local glow = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 0.9 * scale, a0, {
					Color = entry2.hot,
					Transparency = 0.15,
					Brightness = 3,
				})
				object:add(glow.gui)
				if not mobile or k == 1 then
					object:add(SpearVFXKit.emitter(a0, if isFire then {
						Name = "ETRunEmbers", Texture = "rbxassetid://105421136078343", Color = seq(0, entry2.white, 0.4, entry2.hot, 1, entry2.deep),
						Size = ns(0, 0.16 * scale, 1, 0), Lifetime = newNumberRange(0.35, 0.7), Speed = newNumberRange(0.6, 1.6),
						Spread = 180,
						Drag = 1.5,
						Acceleration = Vector3.new(0, 3, 0),
						Rate = 26,
						Brightness = 3.2,
					} else {
						Name = "ETRunDrops", Texture = "rbxassetid://114099957758126", Color = seq(0, entry2.white, 1, entry2.hot), Size = ns(0, 0.14 * scale, 1, 0.05 * scale),
						Transparency = ns(0, 0, 1, 0.6), Lifetime = newNumberRange(0.45, 0.8), Speed = newNumberRange(0.4, 1.2),
						Spread = 180,
						Drag = 1.2,
						Acceleration = Vector3.new(0, -4, 0),
						Rate = 22,
						Brightness = 2.6,
						LightEmission = 0.7,
					}))
				end

				table.insert(list4, { a0 = a0, a1 = a1, b = b, glow = glow, sx = sx, rs = rs, path = paths[rs.path] })
			end
		end

		local list5 = {}
		for k, v4 in {
			{ z = -1.15, r = 0.62, w = 0.2, spd = 1.8 },
			{
				z = -1.47,
				r = 0.86,
				w = 0.14,
				spd = -1.4,
			},
		} do
			if not mobile or k ~= 2 then
				for _, y in { 1, -1 } do
					local product = v4.r * scale
					local attachment0_2 = A(
						"ETHalo" .. k .. y .. "a",
						Vector3.new(product * y, 0, v4.z * scale),
						Vector3.new(0, y, 0)
					)
					local attachment1_2 = A(
						"ETHalo" .. k .. y .. "b",
						Vector3.new(-product * y, 0, v4.z * scale),
						Vector3.new(0, -y, 0)
					)
					table.insert(list5, beam(attachment0_2, attachment1_2, {
						Texture = "rbxassetid://115331282253382", Length = 1.2 * scale, Speed = v4.spd, W0 = v4.w
							* scale,
						W1 = v4.w * scale,
						C0 = 4 / 3 * product, C1 = 4 / 3 * product, Color = seq(0, entry2.hot, 0.5, entry2.white, 1, entry2.hot), Brightness = 3,
						Segments = 20, Z = 0.05,
						Trans = ns(0, 0.15, 0.5, 0, 1, 0.15),
					}))
				end
			end
		end
		beam(attachment2, attachment1, {
			Texture = entry2.sheet, Length = 1 * scale, Speed = -2, W0 = 0.95 * scale, W1 = 0.08 * scale, Color = seq(0, entry2.main, 0.5, entry2.hot, 1, entry2.white),
			Brightness = 3.4, Z = 0.02,
			Trans = ns(0, 1, 0.2, 0.05, 0.88, 0.1, 1, 0.8),
		})
		beam(attachment0, attachment2, {
			Texture = entry2.body, Length = 0.9 * scale, Speed = -1.8, W0 = 0.55 * scale, W1 = 0.9 * scale, Color = seq(0, entry2.main, 1, entry2.hot),
			Brightness = 2.8, Z = 0.01, Segments = 12,
			Trans = ns(0, 1, 0.3, 0.05, 0.75, 0.1, 1, 1),
		})
		local attachment0_2 = A("ETPom0", Vector3.new(0, 0, 3.6 * scale))
		beam(attachment0_2, attachment, {
			Texture = entry2.sheet, Length = 0.6 * scale, Speed = 1.6, W0 = 0.5 * scale, W1 = 0.08 * scale, Color = seq(0, entry2.main, 1, entry2.white),
			Brightness = 3, Z = 0.03,
			Trans = ns(0, 1, 0.25, 0.05, 0.85, 0.1, 1, 0.7),
		})

		local function bb(p, p2, p3, p4)
			local billboard = SpearVFXKit.billboard(p, nil, p2 * scale, p3, p4)
			object:add(billboard.gui)
			return billboard
		end
		local billboard = bb(SpearVFXKit.Tex.GlowSoft, 3.8, attachment2, {
			Color = entry2.main,
			Transparency = 0.2,
			Brightness = 2.4,
			CamOffset = Vector3.new(0, 0, -0.5),
		})
		local billboard2 = bb(SpearVFXKit.Tex.GlowSoft, 1.3, attachment2, {
			Color = entry2.hot,
			Transparency = 0,
			Brightness = 3.4,
			CamOffset = Vector3.new(0, 0, 0.6),
		})
		local billboard3 = bb(SpearVFXKit.Tex.Star4, 1.4, attachment2, {
			Color = entry2.white,
			Transparency = 0,
			Brightness = 3.6,
			CamOffset = Vector3.new(0, 0, 0.8),
		})
		local billboard4 = bb(SpearVFXKit.Tex.Star4, 2.4, attachment2, {
			Color = entry2.hot,
			Transparency = 0.45,
			Brightness = 3,
			CamOffset = Vector3.new(0, 0, 0.7),
		})
		local billboard5 = bb("rbxassetid://101447873396964", 2.4, attachment2, {
			Color = entry2.hot,
			Transparency = 1,
			Brightness = 3,
			CamOffset = Vector3.new(0, 0, 0.7),
		})
		local billboard6 = bb(SpearVFXKit.Tex.Star4, 1, attachment1, {
			Color = entry2.white,
			Transparency = 0,
			Brightness = 3.6,
		})
		bb(SpearVFXKit.Tex.GlowSoft, 1.1, attachment1, { Color = entry2.hot, Transparency = 0.15, Brightness = 3 })
		local billboard7 = bb(SpearVFXKit.Tex.Star4, 0.9, attachment, {
			Color = entry2.white,
			Transparency = 0.1,
			Brightness = 3.2,
		})
		local list6 = {}
		for _, v4 in { 1, -1 } do
			local result = A("ETBladeTip" .. v4, P3(entry.outer[#entry.outer].X * v4, entry.outer[#entry.outer].Y))
			table.insert(list6, bb(SpearVFXKit.Tex.GlowSoft, 1.1, result, {
				Color = entry2.hot,
				Transparency = 0.3,
				Brightness = 3,
			}))
			local result2 = A("ETBladeTop" .. v4, P3(entry.outer[6].X * v4, entry.outer[6].Y))
			table.insert(list6, bb(SpearVFXKit.Tex.GlowSoft, 1, result2, {
				Color = entry2.main,
				Transparency = 0.45,
				Brightness = 2.6,
			}))
		end
		local light = object:add(SpearVFXKit.light(attachment2, entry2.light, 12 * scale, 2))

		local spear_Shaft = instance:FindFirstChild("Spear_Shaft", true)
		local spear_Blades = instance:FindFirstChild("Spear_Blades", true)
		if spear_Shaft and spear_Shaft:IsA("BasePart") then
			if isFire then
				object:add(SpearVFXKit.emitter(spear_Shaft, {
					Name = "ETFlames", Texture = "rbxassetid://71276939737851", Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Color = seq(0, entry2.hot, 0.5, entry2.main, 1, entry2.deep),
					Size = ns(0, 0.45 * scale, 0.5, 0.95 * scale, 1, 0.7 * scale), Transparency = ns(0, 0.1, 1, 0.5), Lifetime = newNumberRange(0.4, 0.65),
					Speed = newNumberRange(1.8, 3.4), Direction = Enum.NormalId.Front, Spread = 16, Drag = 1.4, Orientation = Enum.ParticleOrientation.VelocityParallel,
					Rotation = newNumberRange(0, 0), Locked = true, Rate = if mobile then 14 else 26, Brightness = 2.8, ZOffset = 0.25,
				}))
				object:add(SpearVFXKit.emitter(spear_Shaft, {
					Name = "ETEmbers", Texture = "rbxassetid://105421136078343", Color = seq(0, entry2.white, 0.3, entry2.hot, 1, entry2.deep),
					Size = ns(0, 0.14 * scale, 1, 0), Lifetime = newNumberRange(0.9, 1.6), Speed = newNumberRange(0.5, 1.6), Spread = 180, Drag = 0.6,
					Acceleration = Vector3.new(0, 4.5, 0),
					Rate = if mobile then 10 else 20,
					Brightness = 3.2,
				}))
			else
				object:add(SpearVFXKit.emitter(spear_Shaft, {
					Name = "ETMist", Texture = SpearVFXKit.Tex.Smoke, Color = seq(0, entry2.hot, 1, entry2.main),
					Size = ns(0, 0.8 * scale, 1, 2.2 * scale), Transparency = ns(0, 0.82, 0.4, 0.7, 1, 1), Lifetime = newNumberRange(1.2, 1.9),
					Speed = newNumberRange(0.2, 0.6), Spread = 180, Drag = 1, LightEmission = 0.6, Brightness = 1.6,
					Rate = if mobile then 3 else 6, RotSpeed = newNumberRange(-20, 20),
				}))
				object:add(SpearVFXKit.emitter(spear_Shaft, {
					Name = "ETDroplets", Texture = "rbxassetid://114099957758126", Color = seq(0, entry2.white, 1, entry2.hot),
					Size = ns(0, 0.1 * scale, 0.5, 0.16 * scale, 1, 0.06 * scale), Transparency = ns(0, 0.1, 1, 0.7), Lifetime = newNumberRange(1.2, 2.2),
					Speed = newNumberRange(0.15, 0.5), Spread = 180, Drag = 0.5, Acceleration = Vector3.new(0, 0.6, 0),
					Rate = if mobile then 8 else 16,
					Brightness = 2.4,
					LightEmission = 0.7,
				}))
			end
		end

		if spear_Blades and spear_Blades:IsA("BasePart") then
			object:add(SpearVFXKit.emitter(spear_Blades, {
				Name = "ETGlints", Texture = SpearVFXKit.Tex.Star4, Color = seq(0, entry2.white, 1, entry2.hot),
				Size = ns(0, 0, 0.25, 0.3 * scale, 1, 0), Lifetime = newNumberRange(0.35, 0.6), Speed = newNumberRange(0, 0.3), Spread = 180,
				RotSpeed = newNumberRange(-90, 90),
				Rate = if mobile then 3 else 6, Brightness = 3.6, Locked = true,
			}))
			if isFire then
				object:add(SpearVFXKit.emitter(spear_Blades, {
					Name = "ETHeadEmbers", Texture = "rbxassetid://105421136078343", Color = seq(0, entry2.white, 0.3, entry2.hot, 1, entry2.deep),
					Size = ns(0, 0.16 * scale, 1, 0), Lifetime = newNumberRange(0.8, 1.4), Speed = newNumberRange(0.5, 1.5), Spread = 180, Drag = 0.6,
					Acceleration = Vector3.new(0, 5, 0),
					Rate = if mobile then 12 else 24,
					Brightness = 3.2,
				}))
			else
				object:add(SpearVFXKit.emitter(spear_Blades, {
					Name = "ETHeadDrops", Texture = "rbxassetid://114099957758126", Color = seq(0, entry2.white, 1, entry2.hot),
					Size = ns(0, 0.12 * scale, 0.5, 0.18 * scale, 1, 0.06 * scale), Transparency = ns(0, 0.05, 1, 0.7), Lifetime = newNumberRange(1, 1.8),
					Speed = newNumberRange(0.2, 0.7), Spread = 180, Drag = 0.6, Acceleration = Vector3.new(0, -0.8, 0),
					Rate = if mobile then 10 else 20, Brightness = 2.4, LightEmission = 0.7,
				}))
				object:add(SpearVFXKit.emitter(spear_Blades, {
					Name = "ETHeadMist", Texture = SpearVFXKit.Tex.Smoke, Color = seq(0, entry2.hot, 1, entry2.main),
					Size = ns(0, 1 * scale, 1, 2.6 * scale), Transparency = ns(0, 0.85, 0.4, 0.74, 1, 1), Lifetime = newNumberRange(1.2, 2), Speed = newNumberRange(0.2, 0.5),
					Spread = 180, Drag = 1, LightEmission = 0.6, Brightness = 1.6,
					Rate = if mobile then 3 else 5, RotSpeed = newNumberRange(-20, 20),
				}))
			end
		end

		local startTime = os.clock()
		local count = 0
		object:add(FxClock.Connect(function()
			count += 1
			local currentCamera = workspace.CurrentCamera
			if
				currentCamera
				and FxClock.Skip3(count)
				and (currentCamera.CFrame.Position - handle.Position).Magnitude > 40
			then
				return
			end
			local elapsed = os.clock() - startTime
			for i, item in list do
				local angle = item.ang + elapsed * item.spd
				local vector3 = Vector3.new(math.cos(angle) * item.r, math.sin(angle) * item.r, 0)
				local v = math.sin(elapsed * 2.1 + i) * 0.5 + 0.5
				item.a0.Position = vector3 + Vector3.new(0, 0, butt - 0.3 * scale - v * 0.4 * scale)
				item.a1.Position = vector3 * 0.7 + Vector3.new(0, 0, -0.95 * scale)
				item.b.Brightness = v * 0.8 + 3
			end
			for _, item in list2 do
				local sp = item.sp
				local remainder = (elapsed / sp.dur + sp.ph) % 1
				local product = sp.z1 * scale
				local z = butt + (product - butt) * remainder
				local clamped = math.clamp((-0.6 * scale - z) / (-0.6 * scale - product + 0.001), 0, 1)
				local product2 = (sp.r + (sp.rh - sp.r) * clamped) * scale
				local angle = sp.spin * elapsed + sp.ph * 7
				local spin = math.sign(sp.spin)
				local angle2 = angle - sp.arc * spin
				local v = math.sin(math.pi * remainder) ^ 0.7
				item.a0.CFrame = CFrame.fromMatrix(
					Vector3.new(math.cos(angle) * product2, math.sin(angle) * product2, z),
					Vector3.new(math.sin(angle), -math.cos(angle), 0) * spin,
					Vector3.zAxis
				)
				item.a1.CFrame = CFrame.fromMatrix(
					Vector3.new(math.cos(angle2) * product2, math.sin(angle2) * product2, z + sp.pitch * scale),
					Vector3.new(math.sin(angle2), -math.cos(angle2), 0) * spin,
					Vector3.zAxis
				)
				local curveSize = math.tan(sp.arc / 4) * (4 / 3) * product2
				local b, b2 = item.b, item.b
				b.CurveSize0 = curveSize
				b2.CurveSize1 = curveSize
				item.b.Width0, item.b.Width1 = sp.w * scale * v, sp.w * scale * 0.25 * v
			end
			for _, item in list4 do
				local rs = item.rs
				local value = (elapsed / rs.dur + rs.ph + (item.sx < 0 and 0.5 or 0)) % 1
				local v = math.sin(math.pi * value) ^ 0.6
				local vector, unit = sample(item.path, value)
				local vector_2, unit2 = sample(item.path, value - rs.len)
				local position = Vector3.new(vector.X * item.sx, 0, vector.Y) * scale
				local position2 = Vector3.new(vector_2.X * item.sx, 0, vector_2.Y) * scale
				local vector3 = Vector3.new(-unit.X * item.sx, 0, -unit.Y)
				local vector3_2 = Vector3.new(-unit2.X * item.sx, 0, -unit2.Y)
				item.a0.CFrame = CFrame.fromMatrix(position, vector3, Vector3.yAxis)
				item.a1.CFrame = CFrame.fromMatrix(position2, vector3_2, Vector3.yAxis)
				local curveSize = (position - position2).Magnitude / 3
				local b, b2 = item.b, item.b
				b.CurveSize0 = curveSize
				b2.CurveSize1 = curveSize
				item.b.Width0 = rs.w * scale * v
				item.glow.img.ImageTransparency = 1 - v * 0.85
			end
			local sum = math.sin(elapsed * (2 * math.pi) / 3.1) * 0.12 + 1 + math.sin(elapsed * 5.3) * 0.05
			beam2.Width0, beam2.Width1 = 0.5 * scale * sum, 1.5 * scale * sum
			beam3.Brightness = math.sin(elapsed * (2 * math.pi) / 2.6 + 1) * 0.6 + 3
			local v = if isFire then 1.3 else 2
			local ratio = elapsed % v / v
			local v4 = if isFire then math.exp(-ratio * 5) else 0.5 - math.cos(ratio * (2 * math.pi)) * 0.5
			billboard2.img.Size = UDim2.fromScale(v4 * 0.4 + 0.85, v4 * 0.4 + 0.85)
			billboard3.img.Rotation = elapsed * (isFire and 30 or 18)
			billboard3.img.Size = UDim2.fromScale(v4 * 0.35 + 0.85, v4 * 0.35 + 0.85)
			billboard4.img.Rotation = -elapsed * 12
			billboard4.img.ImageTransparency = 0.68 - v4 * 0.22
			billboard5.img.Size = UDim2.fromScale(0.35 + 0.9 * ratio, 0.35 + 0.9 * ratio)
			billboard5.img.ImageTransparency = 0.15 + 0.85 * ratio
			billboard.img.ImageTransparency = 0.3 - v4 * 0.15
			light.Brightness = v4 * 1.2 + 1.6
			local v5 = math.sin(elapsed * (2 * math.pi) / 1.9) * 0.5 + 0.5
			for i, item in list3 do
				item.Brightness = (if i <= #list3 / 2 then v5 else 1 - v5) * 0.9 + 2.9
			end
			local v6 = math.sin(elapsed * (2 * math.pi) / 2.3) * 0.5 + 0.5
			for _, item in list5 do
				item.Brightness = v6 * 1.2 + 2.6
			end

			for i, item in list6 do
				item.img.ImageTransparency = (math.sin(elapsed * 3.1 + i * 1.7) * 0.5 + 0.5) * 0.35 + 0.2
			end
			billboard6.img.Rotation = -elapsed * 45
			billboard7.img.Rotation = elapsed * 35
		end))

		return { Update = function() end, Destroy = function() object:destroy() end }
	end

	function functions.StartIdle(p)
		local bag = SpearVFXKit.bag()
		local success, result = pcall(startIdle, p, bag)
		if not success then
			bag:destroy()
			error(result, 0)
		end
		if not result then bag:destroy() end
		return result
	end

	local function startFlight(object, flag, object2)
		local spear = SpearVFXKit.spear(object)
		if not spear then return nil end
		local handle = spear.handle
		local scale = object:GetScale()
		local v, butt = -spear.tip, spear.butt
		local v2 = if flag then 10 else 4.2
		local v3 = if flag then 0 else 0.3
		local attachment0 = object2:add(att(handle, "ETFTip", Vector3.zero))
		local attachment0_2 = object2:add(att(handle, "ETFCore", Vector3.zero))
		local attachment1 = object2:add(att(handle, "ETFTail", Vector3.zero))
		local beam2 = beam(attachment0_2, attachment1, {
			Texture = SpearVFXKit.Tex.GlowSoft, W0 = 2.6, W1 = 0.05, Color = seq(0, entry2.hot, 0.4, entry2.main, 1, entry2.deep), Brightness = 2.8,
			Segments = 14, Z = -0.1,
			Trans = ns(0, 1, 0.08, v3 + 0.1, 0.55, v3 + 0.4, 1, 1),
		})
		local beam3 = beam(attachment0, attachment1, {
			Texture = entry2.sheet, Length = 2.2, Speed = -3.2, W0 = 1.1, W1 = 0.02,
			Color = seq(0, entry2.white, 0.3, entry2.hot, 1, entry2.main), Brightness = 3.2, Segments = 16, Trans = ns(0, 1, 0.07, v3 + 0.05, 0.7, v3 + 0.4, 1, 1),
		})
		local beam4 = beam(attachment0, attachment1, {
			Texture = "rbxassetid://115331282253382", Length = 1.4, Speed = -4.5, W0 = 0.4, W1 = 0,
			Color = seq(0, entry2.white, 1, entry2.hot), Brightness = 3.4, Segments = 12, Z = 0.05, Trans = ns(0, 1, 0.08, 0, 0.8, 0.3, 1, 1),
		})
		local list = { { beam2, 2.6, 0.05 }, { beam3, 1.1, 0.02 }, { beam4, 0.4, 0 } }
		local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 4, attachment0_2, {
			Color = entry2.main,
			Transparency = v3 + 0.15,
			Brightness = 2.8,
		})
		object2:add(billboard.gui)
		local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 1.8, attachment0, {
			Color = entry2.white,
			Transparency = 0.05,
			Brightness = 3.4,
		})
		object2:add(billboard2.gui)
		object2:add(SpearVFXKit.light(attachment0_2, entry2.light, 12, if flag then 2.2 else 1.3))
		if spear.head then
			local emitter = SpearVFXKit.emitter
			local head = spear.head
			local v4

			if isFire then
				v4 = {
					Name = "ETFWake", Texture = "rbxassetid://105421136078343", Color = seq(0, entry2.white, 0.4, entry2.hot, 1, entry2.deep),
					Size = ns(0, 0.24, 1, 0), Lifetime = newNumberRange(0.3, 0.55), Speed = newNumberRange(0.3, 1.4), Spread = 180, Drag = 2,
					Rate = if SpearVFXKit.Mobile then 16 else 30,
					Brightness = 3.2,
				}
			else
				v4 = {
					Name = "ETFWake", Texture = "rbxassetid://114099957758126", Color = seq(0, entry2.white, 1, entry2.hot), Size = ns(0, 0.2, 1, 0.05),
					Transparency = ns(0, 0, 1, 0.6),
					Lifetime = newNumberRange(0.3, 0.6), Speed = newNumberRange(0.3, 1.2), Spread = 180, Drag = 2, Acceleration = Vector3.new(0, -6, 0),
					Rate = if SpearVFXKit.Mobile then 14 else 26,
					Brightness = 2.6,
					LightEmission = 0.7,
				}
			end

			object2:add(emitter(head, v4))
		end

		local startTime = os.clock()
		local function place()
			local ratio = object:GetScale() / scale
			attachment0.Position = Vector3.new(0, 0, (v - 0.15) * ratio)
			attachment0_2.Position = Vector3.new(0, 0, -1.9 * scale * ratio)
			attachment1.Position = Vector3.new(0, 0, (butt + v2) * ratio)
			for _, item in list do
				item[1].Width0, item[1].Width1 = item[2] * ratio, item[3] * ratio
			end
			billboard2.img.Rotation = (os.clock() - startTime) * 160
		end
		place()
		return { Update = function() place() end, Stop = function() object2:destroy() end }
	end
	function functions.StartFlight(a, b)
		local bag = SpearVFXKit.bag()
		local success, result = pcall(startFlight, a, b, bag)
		if not success then
			bag:destroy()
			error(result, 0)
		end
		if not result then bag:destroy() end
		return result
	end

	function functions.Impact(_, p, _): number
		local effects = SpearVFXKit.effects()
		local groundCF = SpearVFXKit.groundCF(p, 0.07)
		local instance = SpearVFXKit.part("ElementalImpact", Vector3.new(0.2, 0.2, 0.2), groundCF, effects)
		local att2 = SpearVFXKit.att(instance, "A", Vector3.new(0, 0.7, 0))
		local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 7, att2, {
			Color = entry2.hot,
			Transparency = 0.1,
			Brightness = 3,
		})
		local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 4.6, att2, {
			Color = entry2.white,
			Transparency = 0,
			Brightness = 3.4,
		})
		local instance2 = SpearVFXKit.part("ElementalImpactRing", Vector3.new(1, 0.05, 1), groundCF, effects)
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = Enum.NormalId.Top
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 2.6
		surfaceGui.CanvasSize = Vector2.new(256, 256)
		surfaceGui.Parent = instance2
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = "rbxassetid://101447873396964"
		imageLabel.ImageColor3 = entry2.hot
		imageLabel.Parent = surfaceGui
		if isFire then
			SpearVFXKit.emitter(att2, {
				Name = "ETImpactEmbers", Texture = "rbxassetid://105421136078343", Color = seq(0, entry2.white, 0.4, entry2.hot, 1, entry2.deep),
				Size = ns(0, 0.34, 1, 0),
				Lifetime = newNumberRange(0.5, 1), Speed = newNumberRange(9, 18),
				Spread = 65,
				Drag = 1.2,
				Acceleration = Vector3.new(0, -30, 0),
				Brightness = 3.2,
				Burst = 26,
			})
		else
			SpearVFXKit.emitter(att2, {
				Name = "ETImpactSplash", Texture = "rbxassetid://114099957758126", Color = seq(0, entry2.white, 1, entry2.hot), Size = ns(0, 0.3, 1, 0.08),
				Lifetime = newNumberRange(0.5, 1), Speed = newNumberRange(8, 16),
				Spread = 60,
				Drag = 1,
				Acceleration = Vector3.new(0, -36, 0),
				Brightness = 2.6,
				LightEmission = 0.7,
				Burst = 26,
			})
		end

		local light = SpearVFXKit.light(att2, entry2.light, 12, 3)
		SpearVFXKit.run(1.4, function(x)
			billboard.img.ImageTransparency = 0.1 + 0.9 * SpearVFXKit.outQuad(math.clamp(x / 0.4, 0, 1))
			billboard2.img.ImageTransparency = SpearVFXKit.outQuad(math.clamp(x / 0.3, 0, 1))
			billboard2.img.Rotation = 60 * x
			local clamped = math.clamp(x / 0.7, 0, 1)
			local x2 = 1 + 12 * SpearVFXKit.outCubic(clamped)
			instance2.Size = Vector3.new(x2, 0.05, x2)
			imageLabel.ImageTransparency = clamped * 0.9 + 0.1
			light.Brightness = (1 - math.clamp(x / 0.5, 0, 1)) * 3
		end, function()
			instance:Destroy()
			instance2:Destroy()
		end)

		return 1.6
	end

	return functions
end

return ElementalEngine