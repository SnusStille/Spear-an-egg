local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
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

local v = {
	FlameBody = "rbxassetid://120629113565938", FlameSheet = "rbxassetid://140443864957096", Current = "rbxassetid://115331282253382", Ember = "rbxassetid://105421136078343",
	Ring = "rbxassetid://127723997863676", Flame3 = "rbxassetid://81578126038290", Wisp3 = "rbxassetid://97722481719629", Aura3 = "rbxassetid://100692561203711",
	Feather = "rbxassetid://127096620021573", Ribbon = "rbxassetid://102528908119650", Star = "rbxassetid://72390704396252",

	Glow = SpearVFXKit.Tex.GlowSoft, Star4 = SpearVFXKit.Tex.Star4,
}
local flag = false
task.spawn(function()
	local list = {}
	for _, v2 in v do
		table.insert(list, v2)
	end
	for _ = 1, 3 do
		local flag2 = true
		pcall(function()
			ContentProvider:PreloadAsync(list, function(_, assetFetchStatus)
				if assetFetchStatus ~= Enum.AssetFetchStatus.Success then flag2 = false end
			end)
		end)
		if flag2 then
			break
		end
		task.wait(4)
	end
	flag = true
end)

local byKind = {
	Jade = {
		white = rgb(225, 255, 240), hot = rgb(120, 255, 205), main = rgb(20, 210, 140), deep = rgb(8, 150, 105), dark = rgb(4, 70, 52),
		turq = rgb(70, 240, 225), silver = rgb(225, 245, 240), light = rgb(60, 230, 170),
	},
	Ivory = {
		white = rgb(255, 238, 205), hot = rgb(255, 190, 90), main = rgb(250, 120, 40), deep = rgb(220, 30, 28), dark = rgb(120, 8, 14),
		gold = rgb(255, 196, 70), light = rgb(255, 150, 70),
	},
	Obsidian = {
		white = rgb(240, 225, 255), hot = rgb(205, 140, 255), main = rgb(150, 60, 255), deep = rgb(100, 20, 220), dark = rgb(40, 6, 90),
		ink = rgb(14, 6, 24), silver = rgb(220, 225, 240), light = rgb(160, 80, 255),
	},
	Astral = {
		white = rgb(248, 232, 255), hot = rgb(215, 140, 255), main = rgb(140, 50, 255), deep = rgb(90, 20, 205), dark = rgb(38, 6, 88),
		ink = rgb(12, 4, 22), light = rgb(165, 80, 255), mag = rgb(255, 80, 215), heart = rgb(255, 92, 150),
	},
	Godslayer = {
		white = rgb(255, 248, 225), hot = rgb(255, 226, 140), main = rgb(255, 186, 30), deep = rgb(240, 130, 8), dark = rgb(150, 70, 0),
		ink = rgb(12, 10, 14), light = rgb(255, 205, 110),
	},
}
local function att(parent, name, position, p, p2)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	if p then
		attachment.CFrame = CFrame.fromMatrix(position, p.Unit, p2 or Vector3.yAxis)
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

local function pathOf(pts)
	local list = { 0 }
	local len = 0
	for i = 2, #pts do
		len += (pts[i] - pts[i - 1]).Magnitude
		list[i] = len
	end
	return { pts = pts, L = list, len = len }
end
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
local function mirror(vectors, p)
	local vectors2 = {}
	for k, vector in vectors do
		vectors2[k] = newVector2(vector.X * p, vector.Y)
	end
	return vectors2
end

local HunterGuildEngine = {}

local byKind2 = {
	Jade = { size = 1.5, rate = 2, wisp = 1.6 },
	Ivory = { size = 1.25, rate = 1.65, wisp = 1.4 },
	Obsidian = { size = 1.25, rate = 1.65, wisp = 1.4 },
	Godslayer = { size = 1.26, rate = 1.5, wisp = 1.4 },
	Astral = { size = 1.85, rate = 2.2, wisp = 1.6 },
}
local byRole = { flame = 0.8, front = 0.35, spark = 0.8, size = 0.9, speed = 0.75, bright = 0.92 }
local _ = { speed = 1.35, bright = 1.12 }

function HunterGuildEngine.Make(kind: string)
	local entry = byKind[kind]
	local entry2 = byKind2[kind]
	local functions = {}

	local function startIdle(instance, object)
		local spear = SpearVFXKit.spear(instance)
		if not spear then return nil end
		local handle = spear.handle
		local scale = instance:GetScale()
		local mobile = SpearVFXKit.Mobile
		local v2, butt = -spear.tip, spear.butt
		local function P3(x, z)
			return Vector3.new(x, 0, z) * scale
		end
		local function A(name, position, p, p2)
			return object:add(att(handle, name, position, p, p2))
		end
		local function bb(p, p2, p3, p4)
			local billboard = SpearVFXKit.billboard(p, nil, p2 * scale, p3, p4)
			object:add(billboard.gui)
			return billboard
		end
		local emitters = {}
		local list = {}
		local function emit(p, state)
			if state.Locked == nil then state.Locked = true end
			local emitter = object:add(SpearVFXKit.emitter(p, state))
			local name = emitter.Name
			local role = name == "HGFlameFront" and "front"
				or (name:find("Flame") or name == "HGWisp" or name == "HGBreath") and "flame"
				or "spark"
			table.insert(list, { e = emitter, role = role, rate = emitter.Rate, size = emitter.Size })
			if state.Gate then
				emitter:SetAttribute("Rate", emitter.Rate)
				if not flag then
					emitter.Enabled = false
					table.insert(emitters, emitter)
				end
			end
			return emitter
		end

		local function fxAt(text, x, z)
			return A(text, P3(x, z))
		end

		local function edgeAtts(p, list, p2)
			local item = list[1]
			local item2 = list[2]
			local item3 = list[#list - 1]
			local item4 = list[#list]
			local direction = (item2 - item).Unit
			local direction2 = (item4 - item3).Unit
			local distance = (item4 - item).Magnitude
			local result = A(p .. "0", P3(item.X * p2, item.Y), Vector3.new(direction.X * p2, 0, direction.Y))
			local result2 = A(p .. "1", P3(item4.X * p2, item4.Y), Vector3.new(direction2.X * p2, 0, direction2.Y))
			return result, result2, distance * 0.36 * scale, distance * 0.36 * scale
		end

		local list2 = {}
		local function edgeFlow(p, list, p2, p3, options)
			options = options or {}
			local attachment0, attachment1, c0, c1 = edgeAtts(p, list, p2)
			local w1 = options.w1 or p3 * 0.4
			if not options.noGlow then
				beam(attachment0, attachment1, {
					Texture = v.Glow, W0 = p3 * 1.7 * scale, W1 = w1 * 1.5 * scale, C0 = c0, C1 = c1, Color = seq(0, options.glow or entry.main, 1, entry.deep),
					LE = options.glowLE,
					Brightness = options.glowB or 2.1, Z = -0.05, Segments = 20, Trans = ns(0, 1, 0.2, 0.38, 0.8, 0.38, 1, 1),
				})
			end
			table.insert(list2, beam(attachment0, attachment1, {
				Texture = options.sheet or v.FlameSheet, Length = 1.1 * scale, Speed = -(options.speed or 2), W0 = p3
					* scale,
				W1 = w1 * scale,
				C0 = c0, C1 = c1, Color = options.sheetColor or seq(0, entry.hot, 0.5, entry.main, 1, entry.deep), LE = options.le, Brightness = options.sheetB
					or 3.1,
				Segments = 22, Z = 0.02,
				Trans = ns(0, 1, 0.15, 0.04, 0.85, 0.06, 1, 1),
			}))
			beam(attachment0, attachment1, {
				Texture = v.Current, Length = 0.9 * scale, Speed = -(options.speed or 2) * 1.4, W0 = p3 * 0.62 * scale, W1 = w1
					* 0.6 * scale,
				C0 = c0, C1 = c1,
				Color = options.curColor or seq(0, entry.white, 0.5, entry.hot, 1, entry.main), Brightness = options.curB
					or 3.5,
				Segments = 22, Z = 0.08, Trans = ns(0, 1, 0.15, 0, 0.85, 0.05, 1, 1),
			})
			return attachment0, attachment1
		end

		local function thinCurrent(p, list, p2, p3, color, brightness)
			local attachment0, attachment1, c0, c1 = edgeAtts(p, list, p2)
			return beam(attachment0, attachment1, {
				Texture = v.Current, Length = 0.7 * scale, Speed = -2.6, W0 = p3 * scale, W1 = p3 * 0.45 * scale, C0 = c0, C1 = c1,
				Color = color, Brightness = brightness or 3.2, Segments = 18, Z = 0.07, Trans = ns(0, 1, 0.2, 0.05, 0.8, 0.05, 1, 1),
			})
		end

		local list3 = {}
		local function runner(p, path, sx, rs)
			local a0 = A(p .. "h", Vector3.zero)
			local a1 = A(p .. "t", Vector3.zero)
			local b = beam(a0, a1, {
				Texture = v.Current, Length = 0.5 * scale, Speed = -4, W0 = rs.w * scale, W1 = 0.02 * scale,
				Color = seq(0, entry.white, 0.35, entry.hot, 1, entry.main), Brightness = rs.b or 3.8, Segments = 12, Z = 0.12, Trans = ns(0, 0, 0.6, 0.25, 1, 1),
			})
			local glow = bb(v.Glow, rs.glow or 0.8, a0, { Color = entry.hot, Transparency = 0.2, Brightness = 2.8 })
			table.insert(list3, { a0 = a0, a1 = a1, b = b, glow = glow, sx = sx, rs = rs, path = path })
			return a0
		end

		local list4 = {}
		local function ribbon(p, sp, texture, color)
			local a0 = A("HGRib" .. p .. "h", Vector3.zero)
			local a1 = A("HGRib" .. p .. "t", Vector3.zero)
			local b = beam(a0, a1, {
				Texture = texture or v.FlameBody, Length = 0.9 * scale, Speed = -2.2, W0 = 0, W1 = 0,
				Color = color or seq(0, entry.white, 0.3, entry.hot, 1, entry.main), Brightness = sp.b or 3, Z = 0.08, Trans = ns(0, 1, 0.12, 0, 0.6, 0.15, 1, 1),
			})
			table.insert(list4, { a0 = a0, a1 = a1, b = b, sp = sp })
		end

		local function shaftPackage(attachment1, attachment1_2, p, p2)
			local attachment0 = A("HGButt", Vector3.new(0, 0, butt + 0.15 * scale))
			local beam2 = beam(attachment0, attachment1, {
				Texture = v.Glow, W0 = p * 0.35 * scale, W1 = p * scale, Color = seq(0, entry.deep, 0.6, entry.main, 1, entry.hot), Brightness = 2.3,
				Z = -0.2,
				Trans = ns(0, 1, 0.2, 0.32, 0.75, 0.22, 1, 1),
			})
			local beam3 = beam(attachment0, attachment1, {
				Texture = v.FlameSheet, Length = 2.2 * scale, Speed = -1.7, W0 = p * 0.26 * scale, W1 = p * 0.78 * scale,
				Color = seq(0, entry.deep, 0.5, entry.main, 1, entry.hot), Brightness = 3, Trans = ns(0, 1, 0.18, 0.05, 0.78, 0.05, 1, 1),
			})
			beam(attachment0, attachment1, {
				Texture = v.Current, Length = 1.7 * scale, Speed = -2.4, W0 = p * 0.2 * scale, W1 = p * 0.62 * scale,
				Color = seq(0, entry.main, 1, entry.hot), Brightness = 3.2, Z = 0.06, Trans = ns(0, 1, 0.16, 0.05, 0.8, 0.05, 1, 1),
			})
			beam(attachment0, attachment1_2, {
				Texture = v.Current, Length = 1.3 * scale, Speed = -3, W0 = p2 * scale, W1 = p2 * 2 * scale,
				Color = seq(0, entry.hot, 0.5, entry.white, 1, entry.hot), Brightness = 3.6, Z = 0.14, Trans = ns(0, 1, 0.12, 0.05, 0.9, 0.05, 1, 1),
			})
			return attachment0, beam2, beam3
		end

		local function flames(p, p2, p3, options)
			options = options or {}
			local v3 = if mobile then 0.55 else 1
			p2 *= entry2.size
			p3 *= entry2.rate
			if options.dark then
				emit(p, {
					Name = "HGFlameDark", Texture = v.Flame3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
					Color = seq(0, options.dark, 1, options.dark), Size = ns(
						0,
						0.7 * p2 * scale,
						0.5,
						1.25 * p2 * scale,
						1,
						0.9 * p2 * scale
					),
					Transparency = ns(0, 0.35, 0.6, 0.5, 1, 1),
					Lifetime = newNumberRange(0.7, 1.1), Speed = newNumberRange(0.4, 1), Spread = 60, Acceleration = Vector3.new(0, 3.2 * scale, 0),
					Drag = 1, LightEmission = 0, Brightness = 1,
					Rotation = newNumberRange(-12, 12), Rate = 4 * p3 * v3,
					ZOffset = -0.6,
				})
			end

			emit(p, {
				Name = "HGFlameBody", Texture = v.Flame3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Color = options.body or seq(0, entry.hot, 0.45, entry.main, 1, entry.deep), Size = ns(
					0,
					0.55 * p2 * scale,
					0.5,
					1.05 * p2 * scale,
					1,
					0.75 * p2 * scale
				),
				Transparency = ns(0, 0.12, 0.7, 0.3, 1, 1), Lifetime = newNumberRange(0.55, 0.9), Speed = newNumberRange(0.5, 1.3), Spread = 50,
				Acceleration = Vector3.new(0, 4 * scale, 0), Drag = 1.2, LightEmission = 0.22,
				Brightness = options.bodyB or 1.6, Rotation = newNumberRange(-10, 10), Rate = (
					options.frontEq and 6.75
					or 9
				)
					* p3
					* v3,
				ZOffset = options.z or -0.25,
			})

			emit(p, {
				Name = "HGFlameFront", Texture = v.Flame3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Color = options.body or seq(0, entry.hot, 0.45, entry.main, 1, entry.deep), Size = ns(
					0,
					0.5 * p2 * scale,
					0.5,
					0.95 * p2 * scale,
					1,
					0.7 * p2 * scale
				),
				Transparency = if options.frontEq then ns(0, 0.12, 0.7, 0.3, 1, 1) else ns(0, 0.45, 0.7, 0.6, 1, 1), Lifetime = newNumberRange(0.5, 0.85),
				Speed = newNumberRange(0.5, 1.3), Spread = 50, Acceleration = Vector3.new(0, 4 * scale, 0), Drag = 1.2, LightEmission = 0.3,
				Brightness = options.bodyB or 1.6, Rotation = newNumberRange(-10, 10), Rate = (
					options.frontEq and 6.75
					or 4.5
				)
					* p3
					* v3,
				ZOffset = 0.35,
			})
			emit(p, {
				Name = "HGFlameCore", Texture = v.Flame3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Color = options.core or seq(0, entry.white, 0.5, entry.hot, 1, entry.main), Size = ns(
					0,
					0.3 * p2 * scale,
					0.5,
					0.6 * p2 * scale,
					1,
					0.35 * p2 * scale
				),
				Transparency = ns(0, 0.1, 0.7, 0.35, 1, 1), Lifetime = newNumberRange(0.4, 0.65), Speed = newNumberRange(0.4, 1), Spread = 40,
				Acceleration = Vector3.new(0, 4 * scale, 0), Drag = 1.2, LightEmission = 0.55,
				Brightness = options.coreB or 2, Rotation = newNumberRange(-8, 8), Rate = 6 * p3 * v3, ZOffset = (
					options.z
					or -0.25
				)
					+ 0.1,
			})
		end
		local function wisps(p, color, lightEmission, p2, p3)
			emit(p, {
				Name = "HGWisp", Texture = v.Wisp3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Color = color, Size = ns(0, 0.5 * p2 * scale, 0.5, 0.9 * p2 * scale, 1, 0.7 * p2 * scale), Transparency = ns(0, 0.2, 0.7, 0.4, 1, 1),
				Lifetime = newNumberRange(0.9, 1.4), Speed = newNumberRange(1.2, 2.2), Spread = 35, Acceleration = Vector3.new(0, 1.5 * scale, 0),
				Drag = 0.8,
				LightEmission = lightEmission, Brightness = 1.8, Rotation = newNumberRange(-15, 15), Rate = p3
					* entry2.wisp
					* (mobile and 0.5 or 1),
				ZOffset = -0.1,
			})
		end

		local v3 = {}
		local list5 = {}

		local light

		if kind == "Jade" then
			local attachment1 = A("HGCore", Vector3.new(0.05, 0, -1.95) * scale)
			local attachment1_2 = fxAt("HGTip", -0.26, v2 - 0.2 * scale)
			local hgMouth = A("HGMouth", Vector3.new(1, 0, -1.66) * scale, Vector3.zAxis, Vector3.new(1, 0.35, 0).Unit)
			local _, shaftGlow, shaftSheet = shaftPackage(attachment1, attachment1_2, 1.25, 0.13)
			v3.shaftGlow = shaftGlow
			v3.shaftSheet = shaftSheet
			for k, sp in if mobile then {
				{ r = 0.26, rh = 0.5, w = 0.42, arc = 2.4, pitch = 0.9, spin = 2.1, dur = 2.4, ph = 0, z1 = -1.6 },
			} else {
				{ r = 0.26, rh = 0.5, w = 0.42, arc = 2.4, pitch = 0.9, spin = 2.1, dur = 2.4, ph = 0, z1 = -1.6 },
				{ r = 0.32, rh = 0.42, w = 0.34, arc = 2, pitch = 0.8, spin = -1.7, dur = 2.9, ph = 0.5, z1 = -1.2 },
			} do
				ribbon(k, sp, v.FlameBody, seq(0, entry.white, 0.3, entry.hot, 1, entry.main))
			end

			local vectors = {
				newVector2(-0.5, -2.21),
				newVector2(-0.73, -2.92),
				newVector2(-0.61, -3.66),
				newVector2(-0.26, -4.26),
			}
			local vectors2 = {
				newVector2(0.12, -2.66),
				newVector2(0.02, -3.25),
				newVector2(-0.09, -3.78),
				newVector2(-0.26, -4.26),
			}
			local vectors3 = {
				newVector2(-0.33, -1.83),
				newVector2(-0.73, -1.95),
				newVector2(-0.97, -2.33),
				newVector2(-0.99, -2.82),
			}
			local vectors4 = {
				newVector2(-0.26, -1.2),
				newVector2(-0.61, -1.24),
				newVector2(-0.85, -1.57),
				newVector2(-0.9, -2),
			}
			edgeFlow("HGMainO", vectors, 1, 0.34)
			thinCurrent("HGMainI", vectors2, 1, 0.16, seq(0, entry.silver, 0.5, entry.white, 1, entry.hot), 3.2)
			edgeFlow("HGHookU", vectors3, 1, 0.28)
			edgeFlow("HGHookL", vectors4, 1, 0.24, { noGlow = mobile })
			for k, list6 in {
				{ newVector2(0.87, -2.42), newVector2(1.1, -2.65), newVector2(1.32, -2.9) },
				{ newVector2(0.59, -2.71), newVector2(0.8, -3.05), newVector2(0.97, -3.39) },
				{ newVector2(0.26, -2.9), newVector2(0.42, -3.3), newVector2(0.54, -3.7) },
			} do
				if not mobile or k == 2 then
					thinCurrent("HGHorn" .. k, list6, 1, 0.1, seq(0, entry.silver, 0.6, entry.white, 1, entry.turq), 3)
				end
			end
			runner("HGRunMain", pathOf(vectors), 1, { dur = 1.4, ph = 0, len = 0.22, w = 0.36, glow = 0.7 })
			runner("HGRunHook", pathOf(vectors3), 1, { dur = 1.7, ph = 0.45, len = 0.25, w = 0.3, glow = 0.6 })

			local mouthGlow = bb(v.Glow, 1.5, hgMouth, {
				Color = entry.main,
				Transparency = 0.25,
				Brightness = 2.4,
				CamOffset = Vector3.new(0, 0, 0.3),
			})
			local mouthHot = bb(v.Glow, 0.7, hgMouth, { Color = entry.hot, Transparency = 0.1, Brightness = 3 })
			v3.breath = emit(hgMouth, {
				Name = "HGBreath", Texture = v.Flame3, Gate = true, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.VelocityParallel,
				Color = seq(0, entry.white, 0.25, entry.turq, 0.6, entry.main, 1, entry.deep), Size = ns(0, 0.35 * scale, 0.45, 0.8 * scale, 1, 0.55 * scale),
				Transparency = ns(0, 0.15, 0.7, 0.35, 1, 1),
				Lifetime = newNumberRange(0.45, 0.7), Speed = newNumberRange(2.2, 3.4), Spread = 18, Drag = 2.2, Acceleration = Vector3.new(0, 2.5 * scale, 0),
				LightEmission = 0.4, Brightness = 2.2,
				Rotation = newNumberRange(0, 0), Rate = if mobile then 10 else 18, ZOffset = 0.1,
			})
			wisps(hgMouth, seq(0, entry.hot, 1, entry.main), 0.5, 0.7, 4)

			local options = {
				dark = rgb(2, 40, 28),
				body = seq(0, entry.turq, 0.35, entry.main, 0.8, entry.deep, 1, entry.dark),
				core = seq(0, entry.white, 0.5, entry.turq, 1, entry.main),
				z = -0.45,
				bodyB = 1.9,
			}

			flames(A("HGFireSkull", Vector3.new(0.15, 0, -3) * scale), 0.65, 0.7, options)
			flames(A("HGFireNeck", Vector3.new(-0.25, 0, -2.1) * scale), 0.75, 0.8, options)
			if not mobile then
				flames(A("HGFireBlade", Vector3.new(-0.45, 0, -3) * scale), 0.6, 0.6, options)
			end

			flames(A("HGFireCrest", Vector3.new(-0.55, 0, -3.45) * scale), 0.7, 0.7, options)
			flames(A("HGFireHook", Vector3.new(-0.8, 0, -2.3) * scale), 0.65, 0.6, options)
			if not mobile then
				flames(A("HGFireHorns", Vector3.new(0.7, 0, -2.85) * scale), 0.6, 0.55, options)
			end

			local hgEye = A("HGEye", Vector3.new(0.56, 0, -2.45) * scale + Vector3.new(0, 0.2 * scale, 0))
			v3.eye = bb(v.Glow, 0.55, hgEye, { Color = rgb(255, 200, 80), Transparency = 0.25, Brightness = 2.6 })
			for i, v4 in {
				{ 3.88, 0, 0.55 },
				{ 1.21, 0, 0.6 },
				{ -0.86, 0, 0.55 },
				{ -1.21, 0.01, 0.7 },
				{ -1.67, -0.05, 0.85 },
			} do
				local result = A("HGGem" .. i, Vector3.new(v4[2], 0, v4[1]) * scale)
				table.insert(list5, {
					g = bb(v.Glow, v4[3], result, {
						Color = entry.turq,
						Transparency = 0.5,
						Brightness = 2.6,
						CamOffset = Vector3.new(0, 0, 0.4),
					}),
					ph = i * 0.16,
				})
			end
			v3.core = bb(v.Glow, 2.4, attachment1, {
				Color = entry.main,
				Transparency = 0.45,
				Brightness = 2.2,
				CamOffset = Vector3.new(0, 0, -0.6),
			})
			v3.mouthGlow = mouthGlow
			v3.mouthHot = mouthHot
			light = object:add(SpearVFXKit.light(hgMouth, entry.light, 10 * scale, 1.6))
			local spear_Head = instance:FindFirstChild("Spear_Head", true)
			if spear_Head and spear_Head:IsA("BasePart") then
				emit(spear_Head, {
					Name = "HGSilverGlint", Texture = v.Star, Gate = true, Color = seq(0, entry.white, 1, entry.silver), Size = ns(0, 0, 0.3, 0.28 * scale, 1, 0),
					Lifetime = newNumberRange(0.35, 0.6), Speed = newNumberRange(0, 0.2), Spread = 180, RotSpeed = newNumberRange(-90, 90), Rate =
						if mobile then 2 else 4,
					Brightness = 3.2, Locked = true,
				})
				emit(spear_Head, {
					Name = "HGJadeMotes", Texture = v.Ember, Color = seq(0, entry.white, 0.4, entry.hot, 1, entry.main), Size = ns(0, 0.12 * scale, 1, 0),
					Lifetime = newNumberRange(0.9, 1.5), Speed = newNumberRange(0.3, 1), Spread = 180, Drag = 0.6, Acceleration = Vector3.new(0, 2.5, 0),
					Rate = if mobile then 6 else 12,
					Brightness = 3,
				})
			end
		elseif kind == "Ivory" or kind == "Obsidian" then
			local isIvory = kind == "Ivory"
			local attachment0 = A("HGCore", Vector3.new(0, 0, -2.04) * scale)
			local attachment1 = fxAt("HGTip", 0, v2 - 0.2 * scale)
			local _, shaftGlow, shaftSheet = shaftPackage(attachment0, attachment1, 1.5, 0.15)
			v3.shaftGlow = shaftGlow
			v3.shaftSheet = shaftSheet
			local sign = if isIvory then 1 else -1
			local v4 = {
				{ r = 0.3, rh = 0.62, w = 0.5, arc = 2.4, pitch = 0.9, spin = sign * 2.3, dur = 2.2, ph = 0, z1 = -2 },
				{
					r = 0.38,
					rh = 0.5,
					w = 0.42,
					arc = 2.1,
					pitch = 0.8,
					spin = -1.9 * sign,
					dur = 2.7,
					ph = 0.33,
					z1 = -1.4,
				},
				{
					r = 0.28,
					rh = 0.45,
					w = 0.38,
					arc = 2.6,
					pitch = 1,
					spin = 2.8 * sign,
					dur = 1.9,
					ph = 0.66,
					z1 = -2,
				},
			}
			if mobile then v4 = { v4[1], v4[3] } end
			for k, sp in v4 do
				ribbon(
					k,
					sp,
					if isIvory then v.FlameBody else v.Ribbon,
					if isIvory then seq(0, entry.white, 0.3, entry.gold, 0.7, entry.main, 1, entry.deep) else seq(0, entry.white, 0.3, entry.hot, 1, entry.main)
				)
			end

			v3.streaks = {}
			for i = 1, if mobile then 2 else 4 do
				local a0 = A("HGStreak" .. i .. "a", Vector3.zero)
				local a1 = A("HGStreak" .. i .. "b", Vector3.zero)
				local b = beam(a0, a1, {
					Texture = v.Current, Length = 1.1 * scale, Speed = -(i * 0.7 + 3), W0 = 0.08 * scale, W1 = 0.14
						* scale,
					Color = seq(0, entry.main, 0.5, entry.white, 1, entry.hot), Brightness = 3.3, Z = 0.1, Trans = ns(0, 1, 0.2, 0.1, 0.8, 0.1, 1, 1),
				})
				table.insert(v3.streaks, {
					a0 = a0,
					a1 = a1,
					b = b,
					ang = i * (2 * math.pi) / 4,
					r = (0.05 * (i % 2) + 0.24) * scale,
					spd = (i * 0.15 + 0.5) * sign,
				})
			end
			local vectors = {
				newVector2(0.36, -2.4),
				newVector2(0.94, -2.76),
				newVector2(1.39, -2.83),
				newVector2(1.73, -2.83),
			}
			local vectors2 = {
				newVector2(1.52, -2.7),
				newVector2(1.73, -2.83),
				newVector2(2.11, -2.42),
				newVector2(2.22, -1.82),
				newVector2(2.05, -1.12),
			}
			local vectors3 = {
				newVector2(0.36, -2.4),
				newVector2(0.94, -2.76),
				newVector2(1.39, -2.83),
				newVector2(1.51, -2.66),
				newVector2(1.73, -2.83),
				newVector2(2.11, -2.42),
				newVector2(2.22, -1.82),
				newVector2(2.05, -1.12),
			}
			local vectors4 = {
				newVector2(0.38, -1.74),
				newVector2(0.85, -1.96),
				newVector2(1.3, -2.06),
				newVector2(1.69, -1.87),
				newVector2(1.93, -1.53),
				newVector2(2.05, -1.12),
			}
			local vectors5 = {
				newVector2(0.34, -2.4),
				newVector2(0.7, -2.62),
				newVector2(1.05, -2.98),
				newVector2(1.22, -3.4),
				newVector2(1.3, -3.94),
			}
			local vectors6 = {
				newVector2(0.34, -1.8),
				newVector2(0.88, -1.58),
				newVector2(1.22, -1.25),
				newVector2(1.36, -0.85),
				newVector2(1.24, -0.4),
			}
			local vectors7 = {
				newVector2(0.22, -1.46),
				newVector2(0.62, -1.28),
				newVector2(0.92, -1.02),
				newVector2(1.04, -0.72),
				newVector2(1.24, -0.4),
			}
			local color
			if isIvory then
				color = seq(0, entry.white, 0.4, entry.gold, 1, entry.deep)
			else
				color = seq(0, entry.white, 0.4, entry.hot, 1, entry.main)
			end
			for _, sx in { 1, -1 } do
				local text = sx > 0 and "R" or "L"
				edgeFlow("HGGreatA" .. text, mirror(vectors, sx), 1, 0.42, { w1 = 0.3 })
				edgeFlow("HGGreatB" .. text, mirror(vectors2, sx), 1, 0.4, { w1 = 0.14, speed = 2.4 })
				thinCurrent("HGGreatIn" .. text, mirror(vectors4, sx), 1, 0.2, color, 3.4)
				edgeFlow("HGHorn" .. text, mirror(vectors5, sx), 1, 0.3, { w1 = 0.08, noGlow = mobile })
				edgeFlow("HGHook" .. text, mirror(vectors6, sx), 1, 0.3, { w1 = 0.08, noGlow = mobile })
				if not mobile then
					thinCurrent("HGHookIn" .. text, mirror(vectors7, sx), 1, 0.12, color, 3)
				end

				local ph = if isIvory then 0 else 0.5
				runner("HGRunGreat" .. text, pathOf(mirror(vectors3, sx)), sx, {
					dur = 1.3,
					ph = ph,
					len = 0.16,
					w = 0.5,
					glow = 0.8,
				})
				if not mobile then
					runner("HGRunGreat2" .. text, pathOf(mirror(vectors3, sx)), sx, {
						dur = 1.3,
						ph = ph + 0.5,
						len = 0.12,
						w = 0.38,
						glow = 0.6,
					})
					runner("HGRunHorn" .. text, pathOf(mirror(vectors5, sx)), sx, {
						dur = 1.1,
						ph = ph + 0.25,
						len = 0.25,
						w = 0.32,
						glow = 0.6,
					})
					runner("HGRunHook" .. text, pathOf(mirror(vectors6, sx)), sx, {
						dur = 1.2,
						ph = ph + 0.75,
						len = 0.25,
						w = 0.3,
						glow = 0.55,
					})
				end
				local result = fxAt("HGFireGreat" .. text, 1.35 * sx, -2.35)
				if isIvory then
					flames(result, 1, 1, {
						body = seq(0, entry.gold, 0.35, entry.main, 0.75, entry.deep, 1, entry.dark),
						core = seq(0, entry.white, 0.5, entry.gold, 1, entry.main),
						z = -0.35,
					})
				else
					flames(result, 1, 1, {
						dark = entry.ink,
						body = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep),
						core = seq(0, entry.white, 0.5, entry.hot, 1, entry.main),
						z = -0.35,
					})
				end
				if not mobile then
					local result2 = fxAt("HGFireHorn" .. text, 0.75 * sx, -2.8)
					if isIvory then
						flames(result2, 0.65, 0.6, {
							body = seq(0, entry.gold, 0.4, entry.main, 1, entry.deep),
							core = seq(0, entry.white, 1, entry.gold),
							z = -0.35,
						})
					else
						flames(result2, 0.65, 0.6, { dark = entry.ink, z = -0.35 })
					end
				end
				local result2 = fxAt("HGFireHook" .. text, 1.05 * sx, -1.25)
				local v5 = if mobile then nil else fxAt("HGFireTip" .. text, 1.95 * sx, -1.75)
				for _, v6 in { result2, v5 } do
					if isIvory then
						flames(v6, 0.7, 0.6, {
							body = seq(0, entry.gold, 0.4, entry.main, 1, entry.deep),
							core = seq(0, entry.white, 1, entry.gold),
							z = -0.35,
						})
					else
						flames(v6, 0.7, 0.6, { dark = entry.ink, z = -0.35 })
					end
				end
				if isIvory then
					emit(result, {
						Name = "HGFeathers", Texture = v.Feather, Gate = true, Color = seq(0, entry.white, 0.4, entry.gold, 1, entry.main),
						Size = ns(0, 0.25 * scale, 0.3, 0.55 * scale, 1, 0.3 * scale), Transparency = ns(0, 1, 0.15, 0.2, 0.75, 0.35, 1, 1), Lifetime = newNumberRange(1.1, 1.6),
						Speed = newNumberRange(0.8, 1.6), Spread = 70, Drag = 0.9, Acceleration = Vector3.new(0, 1.2, 0), RotSpeed = newNumberRange(-40, 40),
						LightEmission = 0.5, Brightness = 2.2,
						Rate = if mobile then 1.5 else 3,
					})
				else
					wisps(result, seq(0, entry.dark, 1, entry.ink), 0, 1, 2.5)
					wisps(result, seq(0, entry.hot, 1, entry.main), 0.55, 0.8, 2.5)
				end
			end

			v3.gCore = bb(v.Glow, 3.2, attachment0, {
				Color = entry.main,
				Transparency = 0.25,
				Brightness = 2.4,
				CamOffset = Vector3.new(0, 0, -0.5),
			})
			v3.hot = bb(v.Glow, 1.2, attachment0, {
				Color = entry.hot,
				Transparency = 0,
				Brightness = 3.2,
				CamOffset = Vector3.new(0, 0, 0.6),
			})
			v3.star = bb(v.Star4, 1.5, attachment0, {
				Color = entry.white,
				Transparency = 0,
				Brightness = 3.4,
				CamOffset = Vector3.new(0, 0, 0.8),
			})
			v3.flare = bb(v.Star4, 2.6, attachment0, {
				Color = entry.hot,
				Transparency = 0.45,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.7),
			})
			v3.ring = bb(v.Ring, 2.4, attachment0, {
				Color = entry.hot,
				Transparency = 1,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.7),
			})
			v3.tipStar = bb(v.Star4, 1, attachment1, { Color = entry.white, Transparency = 0, Brightness = 3.4 })
			bb(v.Glow, 1.1, attachment1, { Color = entry.hot, Transparency = 0.2, Brightness = 2.8 })

			beam(attachment0, attachment1, {
				Texture = v.FlameSheet, Length = 1 * scale, Speed = -2, W0 = 0.8 * scale, W1 = 0.06 * scale, Color = seq(0, entry.main, 0.5, entry.hot, 1, entry.white),
				Brightness = 3.2, Z = 0.02,
				Trans = ns(0, 1, 0.2, 0.05, 0.88, 0.1, 1, 0.8),
			})
			for i, v5 in { { 3.72, 0.55 }, { -1.28, 0.7 } } do
				local result = A("HGGem" .. i, Vector3.new(0, 0, v5[1]) * scale)
				table.insert(list5, {
					g = bb(v.Glow, v5[2], result, {
						Color = entry.hot,
						Transparency = 0.5,
						Brightness = 2.6,
						CamOffset = Vector3.new(0, 0, 0.4),
					}),
					ph = i * 0.25,
				})
			end
			light = object:add(SpearVFXKit.light(attachment0, entry.light, 12 * scale, 1.8))
			local spear_Head = instance:FindFirstChild("Spear_Head", true)
			if spear_Head and spear_Head:IsA("BasePart") then
				emit(spear_Head, {
					Name = "HGGlints", Texture = v.Star, Gate = true, Color = seq(
						0,
						entry.white,
						1,
						if isIvory then entry.gold else entry.silver
					),
					Size = ns(0, 0, 0.3, 0.3 * scale, 1, 0), Lifetime = newNumberRange(0.35, 0.6), Speed = newNumberRange(0, 0.3), Spread = 180,
					RotSpeed = newNumberRange(-90, 90),
					Rate = if mobile then 3 else 6, Brightness = 3.4, Locked = true,
				})
				emit(spear_Head, {
					Name = "HGEmbers", Texture = v.Ember, Color = seq(0, entry.white, 0.3, entry.hot, 1, entry.deep), Size = ns(0, 0.14 * scale, 1, 0),
					Lifetime = newNumberRange(0.8, 1.4), Speed = newNumberRange(0.5, 1.5), Spread = 180, Drag = 0.6, Acceleration = Vector3.new(0, 4, 0),
					Rate = if mobile then 8 else 16,
					Brightness = 3.1,
				})
			end

			v3.phase = if isIvory then 0 else math.pi
		elseif kind == "Astral" then
			local attachment1 = A("HGCore", Vector3.new(0, 0, -2.42) * scale)
			local attachment1_2 = fxAt("HGTip", 0, v2 - 0.2)
			local attachment0 = fxAt("HGButt", 0, butt + 0.05)
			v3.shaftGlow = beam(attachment0, attachment1, {
				Texture = v.Glow, W0 = 0.9 * scale, W1 = 2.3 * scale, LE = 0.35, Color = seq(0, entry.dark, 0.5, entry.deep, 1, entry.main), Brightness = 2.2,
				Z = -0.2, Segments = 24,
				Trans = ns(0, 1, 0.12, 0.3, 0.85, 0.2, 1, 0.6),
			})
			v3.shaftSheet = beam(attachment0, attachment1, {
				Texture = v.FlameBody, Length = 2.6 * scale, Speed = -2.4, W0 = 0.55 * scale, W1 = 1.5 * scale, LE = 0.3,
				Color = seq(0, entry.deep, 0.5, entry.main, 1, entry.mag), Brightness = 2.6, Segments = 24, Trans = ns(0, 1, 0.1, 0.12, 0.88, 0.05, 1, 0.5),
			})
			beam(attachment0, attachment1, {
				Texture = v.Current, Length = 1.8 * scale, Speed = -3.2, W0 = 0.35 * scale, W1 = 0.95 * scale, LE = 0.6, Color = seq(0, entry.main, 0.6, entry.mag, 1, entry.hot),
				Brightness = 3, Z = 0.06, Segments = 24,
				Trans = ns(0, 1, 0.1, 0.08, 0.9, 0.05, 1, 0.5),
			})
			beam(attachment0, attachment1_2, {
				Texture = v.Current, Length = 1.3 * scale, Speed = -4, W0 = 0.12 * scale, W1 = 0.2 * scale, LE = 0.8, Color = seq(0, entry.mag, 0.5, entry.hot, 1, entry.white),
				Brightness = 3.2, Z = 0.14, Segments = 28,
				Trans = ns(0, 1, 0.1, 0.15, 0.9, 0.1, 1, 1),
			})
			local vectors = {
				newVector2(0.8, -3.02),
				newVector2(0.86, -3.7),
				newVector2(0.66, -4.8),
				newVector2(0.26, -6.02),
			}
			local vectors2 = {
				newVector2(1.12, -2.94),
				newVector2(1.22, -3.6),
				newVector2(0.98, -4.7),
				newVector2(0.26, -6.02),
			}
			local vectors3 = {
				newVector2(1.46, -2.96),
				newVector2(1.52, -3.4),
				newVector2(1.26, -4.2),
				newVector2(0.7, -5.06),
			}
			local vectors4 = {
				newVector2(0.6, -3.02),
				newVector2(0.98, -2.98),
				newVector2(1.3, -2.66),
				newVector2(1.62, -2),
			}
			for _, v4 in { 1, -1 } do
				local text = v4 > 0 and "R" or "L"
				edgeFlow("HGLayer" .. text, mirror(vectors, v4), 1, 0.34, {
					w1 = 0.09,
					glow = entry.deep,
					glowB = 2.4,
					sheetColor = seq(0, entry.hot, 0.5, entry.main, 1, entry.deep),
				})
				edgeFlow("HGOuter" .. text, mirror(vectors2, v4), 1, 0.44, {
					w1 = 0.1,
					noGlow = mobile,
					glow = entry.deep,
					glowB = 2.4,
					sheetColor = seq(0, entry.hot, 0.5, entry.main, 1, entry.dark),
				})
				thinCurrent(
					"HGLayer2" .. text,
					mirror(vectors3, v4),
					1,
					0.18,
					seq(0, entry.white, 0.5, entry.hot, 1, entry.main),
					3.2
				)
				edgeFlow("HGWing" .. text, mirror(vectors4, v4), 1, 0.34, {
					w1 = 0.06,
					noGlow = mobile,
					glow = entry.deep,
					glowB = 2.4,
				})
			end

			local body = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep)
			local core = seq(0, entry.white, 0.5, entry.mag, 1, entry.main)
			local hgCoreFire = A("HGCoreFire", Vector3.new(0, 0, -2.72) * scale)

			flames(hgCoreFire, 1.7, 1, {
				dark = entry.ink,
				body = body,
				core = core,
				z = -0.55,
				bodyB = 1.8,
				frontEq = true,
			})
			wisps(hgCoreFire, seq(0, entry.ink, 1, entry.ink), 0, 1.2, 2)

			flames(A("HGBladeFire", Vector3.new(0, 0, -4.5) * scale), 1.45, 0.9, {
				dark = entry.ink,
				body = body,
				core = seq(0, entry.white, 1, entry.hot),
				z = -0.5,
				frontEq = true,
			})

			flames(A("HGTipFire", Vector3.new(0, 0, -6.1) * scale), 1.1, 0.7, {
				body = seq(0, entry.white, 0.3, entry.hot, 1, entry.main),
				core = seq(0, entry.white, 1, entry.hot),
				z = -0.45,
				frontEq = true,
			})
			local v4 = if mobile then { { 1.2, -3.4 } } else { { 1.45, -2.35 }, { 1.2, -3.4 }, { 0.9, -4.8 } }
			for _, v5 in { 1, -1 } do
				for i, v6 in v4 do
					local result = fxAt("HGEdgeFire" .. (v5 > 0 and "R" or "L") .. i, v6[1] * v5, v6[2])
					flames(result, 1.05, 0.6, {
						dark = if i % 2 == 1 then entry.ink else nil,
						body = body,
						core = core,
						z = -0.45,
						frontEq = true,
					})
					if not mobile and i == 2 then
						wisps(result, seq(0, entry.white, 0.4, entry.hot, 1, entry.main), 0.55, 0.9, 1.6)
					end
				end
			end

			local spear_Head = instance:FindFirstChild("Spear_Head", true)
			if spear_Head and spear_Head:IsA("BasePart") then
				local function surface(state)
					state.Shape = Enum.ParticleEmitterShape.Box
					state.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
					state.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
					return state
				end
				local spearVFXKitRgb = SpearVFXKit.rgb

				surface(emit(spear_Head, {
					Name = "HGFlameDahlia", Texture = "rbxassetid://92435166045760", Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipMode = Enum.ParticleFlipbookMode.Loop, FlipRate = newNumberRange(16), FlipRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
					Color = seq(0, entry.hot, 0.45, entry.main, 1, spearVFXKitRgb(34, 10, 64)), Size = ns(0, 1.1 * scale, 0.35, 2.6 * scale, 1, 1.4 * scale),
					Transparency = ns(0, 1, 0.15, 0.1, 0.65, 0.5, 1, 1), Lifetime = newNumberRange(0.8, 1.2), Speed = newNumberRange(0.7, 1.4),
					Spread = 12, Acceleration = Vector3.new(0, 1.2, 0), Drag = 0.8, LightEmission = 0.2, Brightness = 2.6,
					Rotation = newNumberRange(-14, 14),
					Rate = if mobile then 16 else 32,
					ZOffset = 0,
				}))
				surface(emit(spear_Head, {
					Name = "HGFlameDahliaSmoke", Texture = "rbxassetid://94678041714919", Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipMode = Enum.ParticleFlipbookMode.Loop, FlipRate = newNumberRange(8), FlipRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
					Color = seq(0, spearVFXKitRgb(30, 12, 48), 1, spearVFXKitRgb(6, 3, 10)), Size = ns(0, 1.8 * scale, 1, 3.8 * scale), Transparency = ns(0, 1, 0.25, 0.45, 0.7, 0.7, 1, 1),
					Lifetime = newNumberRange(1.4, 2), Speed = newNumberRange(0.5, 1), Drag = 0.5, LightEmission = 0, Brightness = 1, RotSpeed = newNumberRange(-14, 14),
					Rate = if mobile then 3 else 6,
					ZOffset = -0.8,
				}))
				surface(emit(spear_Head, {
					Name = "HGDahlia", Texture = "rbxassetid://102203021619446", Flipbook = Enum.ParticleFlipbookLayout.Grid2x2,
					FlipMode = Enum.ParticleFlipbookMode.Random, FlipRate = newNumberRange(0), FlipRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
					Color = seq(0, spearVFXKitRgb(150, 70, 225), 1, spearVFXKitRgb(70, 28, 120)), Size = ns(
						0,
						0.14 * scale,
						0.2,
						0.5 * scale,
						0.7,
						0.45 * scale,
						1,
						0.08 * scale
					),
					Transparency = ns(0, 1, 0.08, 0.3, 0.16, 0, 0.78, 0.05, 1, 1), Lifetime = newNumberRange(1.1, 1.6), Speed = newNumberRange(0.9, 1.7),
					Drag = 1.3, Acceleration = Vector3.new(0, 0.6, 0),
					RotSpeed = newNumberRange(-110, 110), LightEmission = 0, Brightness = 1.8,
					Rate = if mobile then 5 else 10,
					ZOffset = -0.2,
				}))
				surface(emit(spear_Head, {
					Name = "HGDahliaPetals", Texture = "rbxassetid://124633109708027", Flipbook = Enum.ParticleFlipbookLayout.Grid2x2,
					FlipMode = Enum.ParticleFlipbookMode.Random, FlipRate = newNumberRange(0), FlipRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
					Color = seq(0, spearVFXKitRgb(200, 130, 255), 1, spearVFXKitRgb(110, 50, 180)), Size = ns(0, 0.22 * scale, 0.2, 0.3 * scale, 1, 0.2 * scale),
					Transparency = ns(0, 1, 0.1, 0, 0.75, 0.1, 1, 1), Lifetime = newNumberRange(1.2, 1.8), Speed = newNumberRange(0.7, 1.4), Drag = 0.7,
					Acceleration = Vector3.new(0, -0.3, 0),
					RotSpeed = newNumberRange(-180, 180), LightEmission = 0, Brightness = 1.7,
					Rate = if mobile then 2 else 5, ZOffset = -0.1,
				}))
				emit(spear_Head, {
					Name = "HGEmbers", Texture = v.Ember, Color = seq(0, entry.white, 0.3, entry.hot, 1, entry.deep), Size = ns(0, 0.17 * scale, 1, 0),
					Lifetime = newNumberRange(0.9, 1.6), Speed = newNumberRange(0.6, 1.8), Spread = 180, Drag = 0.6, Acceleration = Vector3.new(0, 4, 0),
					Rate = if mobile then 8 else 16, Brightness = 3.2,
				})

				local parents = {
					A("HGFlowerCore", Vector3.new(0, 0, -3.02) * scale),
					A("HGFlowerMid", Vector3.new(0, 0, -4.2) * scale),
					A("HGFlowerTip", Vector3.new(0, 0, -5.8) * scale),
				}
				for _, childName in { "HGDahlia", "HGDahliaPetals" } do
					local emitter = spear_Head:FindFirstChild(childName)
					if emitter then
						emitter.Shape = Enum.ParticleEmitterShape.Sphere
						emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
						emitter.SpreadAngle = Vector2.new(180, 180)
						local rate = emitter.Rate
						for k, parent in parents do
							local emitter2 = if k == 1 then emitter else emitter:Clone()
							emitter2.Rate = rate * (k == 2 and 0.45 or 0.3)
							emitter2.Parent = parent
						end
					end
				end
			end

			v3.gCore = bb(v.Glow, 3.2, attachment1, {
				Color = entry.main,
				Transparency = 0.2,
				Brightness = 2.5,
				CamOffset = Vector3.new(0, 0, -0.5),
			})
			v3.hot = bb(v.Glow, 1.6, attachment1, {
				Color = entry.heart,
				Transparency = 0,
				Brightness = 3.2,
				CamOffset = Vector3.new(0, 0, 0.7),
			})
			v3.star = bb(v.Star4, 1.7, attachment1, {
				Color = entry.white,
				Transparency = 0,
				Brightness = 3.4,
				CamOffset = Vector3.new(0, 0, 0.9),
			})
			v3.flare = bb(v.Star4, 3.6, attachment1, {
				Color = entry.hot,
				Transparency = 0.5,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.8),
				Aspect = 0.35,
			})
			v3.ring = bb(v.Ring, 2.6, attachment1, {
				Color = entry.mag,
				Transparency = 1,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.8),
			})
			v3.tipStar = bb(v.Star4, 1.1, attachment1_2, { Color = entry.white, Transparency = 0, Brightness = 3.2 })
			table.insert(list5, {
				g = bb(v.Glow, 0.8, A("HGPommelGem", Vector3.new(0, 0, 6.12) * scale), {
					Color = entry.mag,
					Transparency = 0.5,
					Brightness = 2.6,
					CamOffset = Vector3.new(0, 0, 0.4),
				}),
				ph = 0.5,
			})
			light = object:add(SpearVFXKit.light(attachment1, entry.light, 17 * scale, 2.3))
			v3.phase = 0
		else
			local function ring(angle, p)
				return Vector3.new(math.cos(angle) * p, 0, -3.3 + math.sin(angle) * p) * scale
			end
			local function tang(angle): Vector3
				return Vector3.new(-math.sin(angle), 0, math.cos(angle))
			end

			local attachment1 = A("HGCore", Vector3.new(0, 0, -3.3) * scale)
			local attachment1_2 = fxAt("HGTip", 0, v2 - 0.25 * scale)
			local _, shaftGlow, shaftSheet = shaftPackage(attachment1, attachment1_2, 2.2, 0.2)
			v3.shaftGlow = shaftGlow
			v3.shaftSheet = shaftSheet

			local v4 = {
				{ r = 0.42, rh = 1, w = 0.7, arc = 2.6, pitch = 1.3, spin = 1.6, dur = 3, ph = 0, z1 = -3.3, b = 3.1 },
				{
					r = 0.5,
					rh = 0.8,
					w = 0.6,
					arc = 2.3,
					pitch = 1.2,
					spin = -1.4,
					dur = 3.4,
					ph = 0.33,
					z1 = -2.6999999999999997,
					b = 3,
				},
				{
					r = 0.38,
					rh = 0.9,
					w = 0.55,
					arc = 2.8,
					pitch = 1.4,
					spin = 2,
					dur = 2.6,
					ph = 0.66,
					z1 = -3.3,
					b = 3.1,
				},
			}
			if mobile then v4 = { v4[1], v4[3] } end
			for k, sp in v4 do
				ribbon(k, sp, v.Ribbon, seq(0, entry.white, 0.3, entry.hot, 0.7, entry.main, 1, entry.deep))
			end
			v3.streaks = {}
			for i = 1, if mobile then 2 else 4 do
				local a0 = A("HGStreak" .. i .. "a", Vector3.zero)
				local a1 = A("HGStreak" .. i .. "b", Vector3.zero)
				local b = beam(a0, a1, {
					Texture = v.Current, Length = 1.4 * scale, Speed = -(i * 0.7 + 3), W0 = 0.1 * scale, W1 = 0.18
						* scale,
					Color = seq(0, entry.main, 0.5, entry.white, 1, entry.hot), Brightness = 3.3, Z = 0.1, Trans = ns(0, 1, 0.2, 0.1, 0.8, 0.1, 1, 1),
				})
				table.insert(v3.streaks, {
					a0 = a0,
					a1 = a1,
					b = b,
					ang = i * (2 * math.pi) / 4,
					r = (0.06 * (i % 2) + 0.34) * scale,
					spd = i * 0.12 + 0.4,
				})
			end

			v3.crown = {}
			for i = 0, 3 do
				local angle = i * (2 * math.pi) / 4 - 0.18
				local angle2 = (i + 1) * (2 * math.pi) / 4 + 0.18
				local attachment0 = A("HGCrown" .. i .. "a", ring(angle, 2.2), tang(angle))
				local attachment1_3 = A("HGCrown" .. i .. "b", ring(angle2, 2.2), tang(angle2))
				local c = 4 / 3 * math.tan((angle2 - angle) / 4) * 2.2 * scale
				if not mobile then
					beam(attachment0, attachment1_3, {
						Texture = v.Glow, W0 = 0.9 * scale, W1 = 0.9 * scale, C0 = c, C1 = c, Color = seq(0, entry.main, 1, entry.deep), Brightness = 2,
						Z = -0.1, Segments = 24,
						Trans = ns(0, 1, 0.2, 0.45, 0.8, 0.45, 1, 1),
					})
				end
				table.insert(v3.crown, beam(attachment0, attachment1_3, {
					Texture = v.Current, Length = 1.6 * scale, Speed = 1.6, W0 = 0.52 * scale, W1 = 0.52 * scale, C0 = c, C1 = c,
					Color = seq(0, entry.hot, 0.5, entry.white, 1, entry.hot), Brightness = 3.2, Segments = 24, Z = 0.06, Trans = ns(0, 1, 0.15, 0.05, 0.85, 0.05, 1, 1),
				}))
			end
			v3.crownRunners = {}
			for i = 1, if mobile then 2 else 3 do
				local a0 = A("HGOrbit" .. i .. "h", Vector3.zero)
				local a1 = A("HGOrbit" .. i .. "t", Vector3.zero)
				local b = beam(a0, a1, {
					Texture = v.Current, Length = 0.6 * scale, Speed = -4, W0 = 0.55 * scale, W1 = 0.03 * scale, Color = seq(0, entry.white, 0.3, entry.hot, 1, entry.main),
					Brightness = 3.8, Segments = 14, Z = 0.14,
					Trans = ns(0, 0, 0.6, 0.25, 1, 1),
				})
				local g = bb(v.Glow, 1, a0, { Color = entry.hot, Transparency = 0.15, Brightness = 3 })
				local s4 = bb(v.Star4, 0.7, a0, { Color = entry.white, Transparency = 0.1, Brightness = 3.4 })
				table.insert(v3.crownRunners, { a0 = a0, a1 = a1, b = b, g = g, s4 = s4, ph = (i - 1) / 3, spd = 1.15 })
			end

			v3.finials = {}
			for k, v5 in { math.rad(68), math.rad(40), math.rad(12) } do
				local result = A("HGFinial" .. k, ring(-v5, 2.95))
				table.insert(
					v3.finials,
					bb(v.Star4, 1, result, { Color = entry.white, Transparency = 0.2, Brightness = 3.2 })
				)
			end

			local attachment0 = A("HGBladeRoot", Vector3.new(0, 0, -3) * scale)

			beam(attachment0, attachment1_2, {
				Texture = v.FlameSheet, Length = 1.4 * scale, Speed = -2, W0 = 1.4 * scale, W1 = 0.08 * scale, Color = seq(0, entry.main, 0.5, entry.hot, 1, entry.white),
				Brightness = 3.2, Z = 0.02,
				Trans = ns(0, 1, 0.18, 0.1, 0.88, 0.12, 1, 0.8),
			})
			beam(attachment0, attachment1_2, {
				Texture = v.Current, Length = 1.1 * scale, Speed = -3.2, W0 = 0.5 * scale, W1 = 0.05 * scale, Color = seq(0, entry.hot, 0.5, entry.white, 1, entry.white),
				Brightness = 3.5, Z = 0.08,
				Trans = ns(0, 1, 0.15, 0.05, 0.88, 0.1, 1, 0.8),
			})
			local vectors = {
				newVector2(0.8, -3.2),
				newVector2(0.74, -4.45),
				newVector2(0.4, -5.7),
				newVector2(0, -6.7),
			}
			for _, v5 in { 1, -1 } do
				thinCurrent(
					"HGBladeEdge" .. v5,
					mirror(vectors, v5),
					1,
					0.16,
					seq(0, entry.white, 0.5, entry.hot, 1, entry.main),
					3.2
				)
			end

			local pts = {
				{ newVector2(-0.4, -3.6), newVector2(-1, -4.4), newVector2(-1.6, -4.9), newVector2(-2.3, -5.15) },
				{ newVector2(0.4, -3.8), newVector2(0.95, -4.5), newVector2(1.6, -5), newVector2(2.3, -5.42) },
				{ newVector2(-0.4, -3.1), newVector2(-1, -2.85), newVector2(-1.5, -2.3), newVector2(-1.75, -1.5) },
				{ newVector2(0.4, -3.1), newVector2(1.05, -2.9), newVector2(1.7, -2.4), newVector2(1.95, -1.6) },
			}
			for i, pts2 in pts do
				edgeFlow("HGWing" .. i, pts2, 1, 0.3, {
					w1 = 0.06,
					noGlow = mobile,
					glow = entry.deep,
					sheetColor = seq(0, entry.hot, 0.5, entry.main, 1, entry.dark),
				})
				if not mobile or i <= 2 then
					runner("HGRunWing" .. i, pathOf(pts2), 1, {
						dur = 1.35,
						ph = i * 0.25,
						len = 0.2,
						w = 0.4,
						glow = 0.7,
					})
				end
			end

			local angles
			if mobile then
				angles = { math.rad(90), math.rad(210), math.rad(330) }
			else
				angles = { math.rad(70), math.rad(130), math.rad(190), math.rad(250), math.rad(310), math.rad(10) }
			end
			for i, angle in angles do
				local position = ring(angle, 2.2)
				local result = A("HGCrownFire" .. i, position)
				flames(result, 1.15, 0.8, {
					body = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep),
					core = seq(0, entry.white, 0.5, entry.hot, 1, entry.main),
					z = -0.5,
				})
				if i % 2 == 0 then
					wisps(result, seq(0, entry.ink, 1, entry.ink), 0, 1.2, 2)
				else
					wisps(result, seq(0, entry.white, 0.4, entry.hot, 1, entry.main), 0.55, 1, 2)
				end
			end

			local hgCoreFire = A("HGCoreFire", Vector3.new(0, 0, -3.6) * scale)

			flames(hgCoreFire, 1.4, 1, {
				body = seq(0, entry.white, 0.35, entry.hot, 1, entry.main),
				core = seq(0, entry.white, 1, entry.hot),
				z = -0.55,
				bodyB = 1.8,
			})
			flames(A("HGBladeFire", Vector3.new(0, 0, -4.6) * scale), 1, 0.8, {
				body = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep),
				core = seq(0, entry.white, 1, entry.hot),
				z = -0.5,
			})
			if not mobile then
				for k, x in { -1.35, 1.35 } do
					flames(fxAt("HGWingFire" .. k, x, -4.55), 0.9, 0.6, {
						body = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep),
						core = seq(0, entry.white, 1, entry.hot),
						z = -0.5,
					})
				end
			end

			v3.gCore = bb(v.Glow, 4.6, attachment1, {
				Color = entry.main,
				Transparency = 0.25,
				Brightness = 2.4,
				CamOffset = Vector3.new(0, 0, -0.6),
			})
			v3.hot = bb(v.Glow, 1.7, attachment1, {
				Color = entry.hot,
				Transparency = 0,
				Brightness = 3.3,
				CamOffset = Vector3.new(0, 0, 0.7),
			})
			v3.star = bb(v.Star4, 2.4, attachment1, {
				Color = entry.white,
				Transparency = 0,
				Brightness = 3.6,
				CamOffset = Vector3.new(0, 0, 0.9),
			})
			v3.flare = bb(v.Star4, 5.2, attachment1, {
				Color = entry.hot,
				Transparency = 0.5,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.8),
				Aspect = 0.35,
			})
			v3.flare2 = bb(v.Star4, 3.6, attachment1, {
				Color = entry.white,
				Transparency = 0.55,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.8),
			})
			v3.ring = bb(v.Ring, 3.4, attachment1, {
				Color = entry.hot,
				Transparency = 1,
				Brightness = 2.8,
				CamOffset = Vector3.new(0, 0, 0.8),
			})
			v3.tipStar = bb(v.Star4, 1.4, attachment1_2, { Color = entry.white, Transparency = 0, Brightness = 3.4 })
			bb(v.Glow, 1.5, attachment1_2, { Color = entry.hot, Transparency = 0.2, Brightness = 2.8 })
			local attachment0_2 = A("HGRear", Vector3.new(0, 0, 5.55) * scale)

			beam(attachment0_2, fxAt("HGButtTip", 0, butt + 0.1), {
				Texture = v.FlameSheet, Length = 0.8 * scale, Speed = 1.8, W0 = 0.8 * scale, W1 = 0.06 * scale,
				Color = seq(0, entry.main, 1, entry.white), Brightness = 3, Z = 0.03, Trans = ns(0, 1, 0.25, 0.05, 0.85, 0.1, 1, 0.7),
			})
			bb(v.Glow, 1.8, attachment0_2, { Color = entry.main, Transparency = 0.3, Brightness = 2.4 })
			if not mobile then flames(attachment0_2, 0.6, 0.5, { z = -0.3 }) end

			for k, angle in { math.rad(45), math.rad(165), math.rad(285) } do
				local result = A("HGCelestial" .. k, ring(angle, 1.2100000000000002))
				emit(result, {
					Name = "HGCelestial", Texture = v.Star, Gate = true, Color = seq(0, entry.white, 1, entry.hot), Size = ns(0, 0, 0.3, 0.32 * scale, 1, 0),
					Lifetime = newNumberRange(1.2, 2), Speed = newNumberRange(0.2, 0.6), Spread = 180, Drag = 0.5, RotSpeed = newNumberRange(-60, 60),
					Rate = if mobile then 2 else 4,
					Brightness = 3.2,
					LightEmission = 1,
				})
			end

			local spear_Head = instance:FindFirstChild("Spear_Head", true)
			if spear_Head and spear_Head:IsA("BasePart") then
				emit(spear_Head, {
					Name = "HGEmbers", Texture = v.Ember, Color = seq(0, entry.white, 0.3, entry.hot, 1, entry.deep), Size = ns(0, 0.18 * scale, 1, 0),
					Lifetime = newNumberRange(1, 1.7), Speed = newNumberRange(0.6, 1.8), Spread = 180, Drag = 0.6, Acceleration = Vector3.new(0, 4, 0),
					Rate = if mobile then 10 else 22,
					Brightness = 3.2,
				})
			end

			light = object:add(SpearVFXKit.light(attachment1, entry.light, 16 * scale, 2.2))
			v3.phase = 0
		end

		local list6 = {}
		for _, beam2 in handle:GetDescendants() do
			if beam2:IsA("Beam") and beam2.TextureSpeed ~= 0 then
				table.insert(list6, { b = beam2, s = beam2.TextureSpeed })
			end
		end

		local function wantFull(): boolean
			local parent = instance.Parent
			if not parent or not parent:FindFirstChildOfClass("Humanoid") then return true end
			if
				instance:GetAttribute("SpearFxBoost") == true
				or parent:GetAttribute("SpearFxBoost") == true
				or parent:GetAttribute("SpearInHand") == true
				or parent:GetAttribute("SpearDrawn") == true
			then
				return true
			end
			local player = Players:GetPlayerFromCharacter(parent)
			return player ~= nil and player:GetAttribute("IsThrowing") == true
		end
		local v4 = if wantFull() then 1 else 0
		local maxValue: any = v4
		local lastMaxValue = -1
		local endTime = 0
		local v5 = 1
		local result = 1
		local function applyLevel(flag)
			if not flag and math.abs(maxValue - lastMaxValue) < 0.025 then return end
			lastMaxValue = maxValue
			local currentMaxValue = maxValue
			local function lerp(t)
				return t + (1 - t) * currentMaxValue
			end
			local lerped = lerp(0.9)
			for _, item in list do
				item.e.Rate = item.rate * lerp(byRole[item.role])
				if item.role ~= "spark" then
					local numberSequenceKeypoints = {}
					for _, keypoint in item.size.Keypoints do
						table.insert(
							numberSequenceKeypoints,
							NumberSequenceKeypoint.new(
								keypoint.Time,
								keypoint.Value * lerped,
								keypoint.Envelope * lerped
							)
						)
					end
					item.e.Size = NumberSequence.new(numberSequenceKeypoints)
				end
			end
			local v = 0.75 + 0.6000000000000001 * currentMaxValue
			for _, item in list6 do
				item.b.TextureSpeed = item.s * v
			end
			v5 = 0.92 + 0.20000000000000007 * currentMaxValue
			result = lerp(0.8)
		end
		applyLevel(true)

		local count = 0
		local sum = 0
		local lastTime = os.clock()
		object:add(FxClock.Connect(function()
			count += 1
			local now = os.clock()
			local elapsed = math.min(now - lastTime, 0.1)
			lastTime = now
			if now >= endTime then
				endTime = now + 0.1
				v4 = if wantFull() then 1 else 0
			end
			if maxValue ~= v4 then
				local v = if v4 > maxValue then 0.22 else 0.9
				maxValue += (v4 - maxValue) * (1 - math.exp(-elapsed / v))
				if math.abs(v4 - maxValue) < 0.01 then maxValue = v4 end
				if count % 6 == 0 or maxValue == v4 then applyLevel(false) end
			end

			sum += elapsed * (maxValue * 0.6 + 1)
			if #emitters > 0 and flag then
				for _, emitter in emitters do
					emitter.Enabled = true
				end
				table.clear(emitters)
			end
			local currentCamera = workspace.CurrentCamera
			if
				currentCamera
				and FxClock.Skip3(count)
				and (currentCamera.CFrame.Position - handle.Position).Magnitude > 40
			then
				return
			end
			local currentSum = sum
			local now2 = os.clock()
			for _, item in list4 do
				local sp = item.sp
				local remainder = (currentSum / sp.dur + sp.ph) % 1
				local product = sp.z1 * scale
				local z = butt + (product - butt) * remainder
				local clamped = math.clamp((-0.6 * scale - z) / (-0.6 * scale - product + 0.001), 0, 1)
				local product2 = (sp.r + (sp.rh - sp.r) * clamped) * scale
				local angle = sp.spin * currentSum + sp.ph * 7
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
			for _, item in list3 do
				local rs = item.rs
				local value = (currentSum / rs.dur + rs.ph + (item.sx < 0 and 0.5 or 0)) % 1
				local v = math.sin(math.pi * value) ^ 0.6
				local vector, unit = sample(item.path, value)
				local vector_2, unit2 = sample(item.path, value - rs.len)
				local position = Vector3.new(vector.X, 0, vector.Y) * scale
				local position2 = Vector3.new(vector_2.X, 0, vector_2.Y) * scale
				item.a0.CFrame = CFrame.fromMatrix(position, Vector3.new(-unit.X, 0, -unit.Y), Vector3.yAxis)
				item.a1.CFrame = CFrame.fromMatrix(position2, Vector3.new(-unit2.X, 0, -unit2.Y), Vector3.yAxis)
				local curveSize = (position - position2).Magnitude / 3
				local b, b2 = item.b, item.b
				b.CurveSize0 = curveSize
				b2.CurveSize1 = curveSize
				item.b.Width0 = rs.w * scale * v
				item.glow.img.ImageTransparency = 1 - v * 0.85
			end
			if v3.streaks then
				local v = if kind == "Godslayer" then -1.7 else -1.15
				for i, streak in v3.streaks do
					local angle = streak.ang + currentSum * streak.spd
					local vector3 = Vector3.new(math.cos(angle) * streak.r, math.sin(angle) * streak.r, 0)
					local v6 = math.sin(currentSum * 2.1 + i) * 0.5 + 0.5
					streak.a0.Position = vector3 + Vector3.new(0, 0, butt - 0.3 * scale - v6 * 0.4 * scale)
					streak.a1.Position = vector3 * 0.7 + Vector3.new(0, 0, v * scale)
					streak.b.Brightness = (v6 * 0.8 + 3) * v5
				end
			end

			local sum2 = math.sin(currentSum * (2 * math.pi) / 3.1) * 0.12 + 1 + math.sin(currentSum * 5.3) * 0.05
			if v3.shaftGlow then
				local w0 = v3.shaftGlow:GetAttribute("W0")
				local w1 = v3.shaftGlow:GetAttribute("W1")
				if not w0 then
					v3.shaftGlow:SetAttribute("W0", v3.shaftGlow.Width0)
					v3.shaftGlow:SetAttribute("W1", v3.shaftGlow.Width1)
					w0 = v3.shaftGlow.Width0
					w1 = v3.shaftGlow.Width1
				end
				v3.shaftGlow.Width0, v3.shaftGlow.Width1 = w0 * sum2, w1 * sum2
				v3.shaftSheet.Brightness = (math.sin(currentSum * (2 * math.pi) / 2.6 + 1) * 0.6 + 3) * v5
			end

			local v = math.sin(now2 * (2 * math.pi) / 1.9 + (v3.phase or 0)) * 0.5 + 0.5
			for i, item in list2 do
				item.Brightness = ((if i % 2 == 0 then v else 1 - v) * 0.8 + 2.9) * v5
			end
			for _, item in list5 do
				local remainder = (currentSum / 2.2 - item.ph) % 1
				item.g.img.ImageTransparency = (1 - math.exp(-remainder * 4.5)) * 0.75 + 0.2
			end
			if kind == "Jade" then
				local v6 = currentSum % 2.8 / 2.8
				local v7 = math.sin(math.pi * math.clamp(v6 / 0.55, 0, 1)) ^ 1.5
				if v3.breath.Enabled then
					v3.breath.Rate = ((mobile and 6 or 10) + v7 * (mobile and 10 or 18)) * result
				end
				v3.mouthGlow.img.ImageTransparency = 0.45 - v7 * 0.3
				v3.mouthHot.img.Size = UDim2.fromScale(v7 * 0.45 + 0.75, v7 * 0.45 + 0.75)
				v3.eye.img.ImageTransparency = 0.35 - v7 * 0.15
				v3.core.img.ImageTransparency = 0.5 - v7 * 0.15
				if light then light.Brightness = (v7 * 1 + 1.2) * v5 end
			else
				local v6 = if kind == "Godslayer" then 1.6 else 1.4
				local ratio = (now2 + (v3.phase or 0) / (2 * math.pi) * v6) % v6 / v6
				local v7 = math.exp(-ratio * 4)
				v3.hot.img.Size = UDim2.fromScale(v7 * 0.4 + 0.85, v7 * 0.4 + 0.85)
				v3.star.img.Rotation = currentSum * 24
				v3.star.img.Size = UDim2.fromScale(v7 * 0.35 + 0.85, v7 * 0.35 + 0.85)
				v3.flare.img.Rotation = if kind == "Godslayer" then 0 else -currentSum * 12
				v3.flare.img.ImageTransparency = 0.68 - v7 * 0.25
				v3.ring.img.Size = UDim2.fromScale(0.35 + 0.9 * ratio, 0.35 + 0.9 * ratio)
				v3.ring.img.ImageTransparency = 0.2 + 0.8 * ratio
				v3.gCore.img.ImageTransparency = 0.32 - v7 * 0.15
				v3.tipStar.img.Rotation = -currentSum * 45
				if light then light.Brightness = (v7 * 1.2 + 1.4) * v5 end
				if v3.flare2 then
					v3.flare2.img.Rotation = currentSum * 8 + 45
					v3.flare2.img.ImageTransparency = 0.7 - v7 * 0.2
				end
			end
			if kind == "Godslayer" then
				local v6, v7 = -3.3 * scale, 2.2 * scale
				for _, crownRunner in v3.crownRunners do
					local angle = currentSum * crownRunner.spd + crownRunner.ph * (2 * math.pi)
					local angle2 = angle - 0.9
					local function P2(angle): Vector3
						return Vector3.new(math.cos(angle) * v7, 0, v6 + math.sin(angle) * v7)
					end
					crownRunner.a0.CFrame = CFrame.fromMatrix(
						P2(angle),
						Vector3.new(math.sin(angle), 0, -math.cos(angle)),
						Vector3.yAxis
					)
					crownRunner.a1.CFrame = CFrame.fromMatrix(
						P2(angle2),
						Vector3.new(math.sin(angle2), 0, -math.cos(angle2)),
						Vector3.yAxis
					)
					local curveSize = 0.30516716027701085 * v7
					local b, crownRunnerB = crownRunner.b, crownRunner.b
					b.CurveSize0 = curveSize
					crownRunnerB.CurveSize1 = curveSize
					crownRunner.s4.img.Rotation = currentSum * 90
				end
				local v8 = math.sin(currentSum * (2 * math.pi) / 2.3) * 0.5 + 0.5
				for i, v9 in v3.crown do
					v9.Brightness = ((if i % 2 == 0 then v8 else 1 - v8) * 1 + 2.7) * v5
				end
				for i, finial in v3.finials do
					local v9 = math.sin(currentSum * 2.7 + i * 2.1) * 0.5 + 0.5
					finial.img.ImageTransparency = 0.55 - v9 * 0.45
					finial.img.Rotation = currentSum * 30 * (i % 2 == 0 and 1 or -1)
				end
			end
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

	local byKind3 = {
		Jade = { L = 9, glowW = 2.4, bodyW = 1, curW = 0.38, star = 1.6, light = 2, core = -1.95 },
		Ivory = { L = 10, glowW = 2.7, bodyW = 1.15, curW = 0.42, star = 1.8, light = 2.2, core = -2.04 },
		Obsidian = { L = 10, glowW = 2.7, bodyW = 1.15, curW = 0.42, star = 1.8, light = 2.2, core = -2.04 },
		Godslayer = { L = 13, glowW = 4.2, bodyW = 1.9, curW = 0.7, star = 2.8, light = 3, core = -3.3 },
		Astral = { L = 15, glowW = 4.4, bodyW = 2, curW = 0.75, star = 2.8, light = 3, core = -2.42 },
	}
	local function startFlight(object, flag2, object2)
		local spear = SpearVFXKit.spear(object)
		if not spear then return nil end
		local entry3 = byKind3[kind]
		local handle = spear.handle
		local scale = object:GetScale()
		local v2, butt = -spear.tip, spear.butt
		local v3 = if flag2 then entry3.L else entry3.L * 0.42
		local v4 = if flag2 then 0 else 0.3
		local attachment0 = object2:add(att(handle, "HGFTip", Vector3.zero))
		local attachment0_2 = object2:add(att(handle, "HGFCore", Vector3.zero))
		local attachment1 = object2:add(att(handle, "HGFTail", Vector3.zero))
		local beam2 = beam(attachment0_2, attachment1, {
			Texture = v.Glow, W0 = entry3.glowW, W1 = 0.05, Color = seq(0, entry.hot, 0.4, entry.main, 1, entry.deep), Brightness = 2.8, Segments = 14,
			Z = -0.1,
			Trans = ns(0, 1, 0.08, v4 + 0.1, 0.55, v4 + 0.4, 1, 1),
		})
		local beam3 = beam(attachment0, attachment1, {
			Texture = v.FlameSheet, Length = 2.2, Speed = -3.2, W0 = entry3.bodyW, W1 = 0.02,
			Color = seq(0, entry.white, 0.3, entry.hot, 1, entry.main), Brightness = 3.2, Segments = 16, Trans = ns(0, 1, 0.07, v4 + 0.05, 0.7, v4 + 0.4, 1, 1),
		})
		local beam4 = beam(attachment0, attachment1, {
			Texture = v.Current, Length = 1.4, Speed = -4.5, W0 = entry3.curW, W1 = 0,
			Color = seq(0, entry.white, 1, entry.hot), Brightness = 3.4, Segments = 12, Z = 0.05, Trans = ns(0, 1, 0.08, 0, 0.8, 0.3, 1, 1),
		})
		local list = { { beam2, entry3.glowW, 0.05 }, { beam3, entry3.bodyW, 0.02 }, { beam4, entry3.curW, 0 } }

		if kind == "Obsidian" or kind == "Godslayer" or kind == "Astral" then
			local beam5 = beam(attachment0_2, attachment1, {
				Texture = v.FlameSheet, Length = 2, Speed = -2.6, W0 = entry3.bodyW * 1.3, W1 = 0.02, LE = 0,
				Color = seq(0, entry.ink, 1, entry.dark), Brightness = 1, Segments = 14, Z = -0.2, Trans = ns(0, 1, 0.1, v4 + 0.35, 0.6, v4 + 0.6, 1, 1),
			})
			table.insert(list, { beam5, entry3.bodyW * 1.3, 0.02 })
		end
		local list2 = {}
		if (kind == "Godslayer" or kind == "Astral") and flag2 then
			for i = 1, if SpearVFXKit.Mobile then 1 else 2 do
				local a0 = object2:add(att(handle, "HGFRib" .. i .. "a", Vector3.zero))
				local a1 = object2:add(att(handle, "HGFRib" .. i .. "b", Vector3.zero))
				local b = beam(a0, a1, {
					Texture = v.Ribbon, Length = 1.6, Speed = -3, W0 = 0.7, W1 = 0.05, Color = seq(0, entry.white, 0.4, entry.hot, 1, entry.main),
					Brightness = 3.2, Segments = 18, Z = 0.06,
					Trans = ns(0, 1, 0.15, 0.1, 0.8, 0.4, 1, 1),
				})
				table.insert(list2, { a0 = a0, a1 = a1, b = b, ph = i * math.pi })
			end
		end
		local billboard = SpearVFXKit.billboard(v.Glow, nil, entry3.glowW * 1.6, attachment0_2, {
			Color = entry.main,
			Transparency = v4 + 0.15,
			Brightness = 2.8,
		})
		object2:add(billboard.gui)
		local billboard2 = SpearVFXKit.billboard(v.Star4, nil, entry3.star, attachment0, {
			Color = entry.white,
			Transparency = 0.05,
			Brightness = 3.4,
		})
		object2:add(billboard2.gui)
		object2:add(SpearVFXKit.light(
			attachment0_2,
			entry.light,
			(kind == "Godslayer" and 1.4 or 1) * 12,
			if flag2 then entry3.light else entry3.light * 0.6
		))
		if spear.head then
			object2:add(SpearVFXKit.emitter(spear.head, {
				Name = "HGFWake", Texture = v.Ember, Color = seq(0, entry.white, 0.4, entry.hot, 1, entry.deep),
				Size = ns(0, (kind == "Godslayer" and 1.5 or 1) * 0.24, 1, 0), Lifetime = newNumberRange(0.3, 0.55), Speed = newNumberRange(0.3, 1.4),
				Spread = 180, Drag = 2,
				Rate = if SpearVFXKit.Mobile then 16 else 30, Brightness = 3.2,
			}))
			if flag2 and flag then
				object2:add(SpearVFXKit.emitter(spear.head, {
					Name = "HGFFlames", Texture = v.Flame3, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
					Color = if kind == "Obsidian"
						then seq(0, entry.hot, 0.5, entry.main, 1, entry.deep)
						else seq(0, entry.white, 0.4, entry.hot, 1, entry.main),
					Size = ns(0, 0.6, 0.5, 1.2, 1, 0.8), Transparency = ns(0, 0.2, 0.7, 0.4, 1, 1), Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(0.3, 1),
					Spread = 180, LightEmission = 0.35, Brightness = 2,
					Rate = if SpearVFXKit.Mobile then 10 else 20,
				}))
			end
		end
		local startTime = os.clock()
		local function place()
			local ratio = object:GetScale() / scale
			local elapsed = os.clock() - startTime
			attachment0.Position = Vector3.new(0, 0, (v2 - 0.15) * ratio)
			attachment0_2.Position = Vector3.new(0, 0, entry3.core * scale * ratio)
			attachment1.Position = Vector3.new(0, 0, (butt + v3) * ratio)
			for _, item in list do
				item[1].Width0, item[1].Width1 = item[2] * ratio, item[3] * ratio
			end
			billboard2.img.Rotation = elapsed * 160
			for _, item in list2 do
				local angle = elapsed * 5 + item.ph
				local v = 1.1 * ratio
				item.a0.Position = Vector3.new(math.cos(angle) * v, math.sin(angle) * v, entry3.core * ratio)
				item.a1.Position = Vector3.new(
					math.cos(angle - 2.2) * v * 0.3,
					math.sin(angle - 2.2) * v * 0.3,
					(butt + v3 * 0.8) * ratio
				)
			end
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

	local byKind4 = { Jade = 1, Ivory = 1.15, Obsidian = 1.15, Godslayer = 1.6, Astral = 1.5 }
	function functions.Impact(_, p, _): number
		local entry3 = byKind4[kind]
		local effects = SpearVFXKit.effects()
		local groundCF = SpearVFXKit.groundCF(p, 0.07)
		local instance = SpearVFXKit.part("HGImpact", Vector3.new(0.2, 0.2, 0.2), groundCF, effects)
		local att2 = SpearVFXKit.att(instance, "A", Vector3.new(0, 0.7, 0))
		local billboard = SpearVFXKit.billboard(v.Glow, nil, 7 * entry3, att2, {
			Color = entry.hot,
			Transparency = 0.1,
			Brightness = 3,
		})
		local billboard2 = SpearVFXKit.billboard(v.Star4, nil, 4.6 * entry3, att2, {
			Color = entry.white,
			Transparency = 0,
			Brightness = 3.4,
		})
		local instance2 = SpearVFXKit.part("HGImpactRing", Vector3.new(1, 0.05, 1), groundCF, effects)
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = Enum.NormalId.Top
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 2.6
		surfaceGui.CanvasSize = Vector2.new(256, 256)
		surfaceGui.Parent = instance2
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = v.Ring
		imageLabel.ImageColor3 = entry.hot
		imageLabel.Parent = surfaceGui
		SpearVFXKit.emitter(att2, {
			Name = "HGImpactSparks", Texture = v.Ember, Color = seq(0, entry.white, 0.4, entry.hot, 1, entry.deep), Size = ns(0, 0.34 * entry3, 1, 0),
			Lifetime = newNumberRange(0.5, 1), Speed = newNumberRange(9, 18), Spread = 65, Drag = 1.2, Acceleration = Vector3.new(0, -30, 0),
			Brightness = 3.2, Burst = math.floor(24 * entry3),
		})
		if flag then
			SpearVFXKit.emitter(att2, {
				Name = "HGImpactFlames", Texture = v.Flame3, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4, FlipMode = Enum.ParticleFlipbookMode.OneShot,
				FlipRandom = false,
				Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Color = seq(0, entry.white, 0.4, entry.hot, 1, entry.main),
				Size = ns(0, 1 * entry3, 0.5, 2 * entry3, 1, 1.4 * entry3), Transparency = ns(0, 0.15, 0.7, 0.35, 1, 1), Lifetime = newNumberRange(0.5, 0.8),
				Speed = newNumberRange(2, 5), Spread = 70, Acceleration = Vector3.new(0, 6, 0), Drag = 1.5, LightEmission = 0.35, Brightness = 2,
				Burst = math.floor(10 * entry3),
			})
		end
		local light = SpearVFXKit.light(att2, entry.light, 12, 3)
		SpearVFXKit.run(1.4, function(x)
			billboard.img.ImageTransparency = 0.1 + 0.9 * SpearVFXKit.outQuad(math.clamp(x / 0.4, 0, 1))
			billboard2.img.ImageTransparency = SpearVFXKit.outQuad(math.clamp(x / 0.35, 0, 1))
			billboard2.img.Rotation = 60 * x
			local clamped = math.clamp(x / 0.7, 0, 1)
			local x2 = 1 + 12 * entry3 * SpearVFXKit.outCubic(clamped)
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

return HunterGuildEngine