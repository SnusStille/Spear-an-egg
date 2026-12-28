local parent = script.Parent
local FxKit = require(parent:WaitForChild("FxKit"))
local newVector3, newVector2, newCFrame, T = Vector3.new, Vector2.new, CFrame.new, FxKit.T
local white = Color3.new(1, 1, 1)
local sin, cos = math.sin, math.cos
local min = math.min
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local random = Random.new()
local Bottom, Top = Enum.NormalId.Bottom, Enum.NormalId.Top
local cframe = CFrame.Angles(math.rad(-90), 0, 0)
local functions = {}

local function cols(options, object)
	local c = options.c or object.c
	return c, (options.l or c:Lerp(white, 0.4)):Lerp(c, 0.42)
end
local function small(tex, p)
	return if tex == "glint" then p * 0.7 else p * 1.22
end

function functions.fall(object, tex, p, p2, options)
	options = options or {}
	local c, v = cols(options, object)
	return object:layer(options.k or "aura", "above", options.mode or "motifLoop", p, {
		tex = tex, s = small(tex, p2), c = c, l = v, b = 0.72, sp = 0.5, shape = "Box", dir = Bottom, spread = newVector2(24, 24), life = options.life
			or 1.15,
		second = options.second,
		set = { Acceleration = newVector3(0, -(options.g or 1.1), 0), Drag = 0.7, ZOffset = options.z or 0.2 },
	})
end
function functions.rise(object, tex, p, p2, options)
	options = options or {}
	local c, v = cols(options, object)
	return object:layer(options.k or "aura", options.host or "floorw", options.mode or "motif", p, {
		tex = tex, s = small(tex, p2), c = c, l = v, b = 0.72, sp = options.sp or 0.75, shape = "Box", dir = Top, spread = newVector2(10, 10),
		life = options.life or 1, second = options.second,
		set = {
			Acceleration = newVector3(0, options.g or 0.5, 0),
			Drag = 0.5,
			LightEmission = options.le or 0.25,
			ZOffset = options.z or 0.1,
			RotSpeed = NumberRange.new(-14, 14),
		},
	})
end
function functions.drift(object, tex, p, p2, options)
	options = options or {}
	local c, v = cols(options, object)
	return object:layer(options.k or "aura", "round", options.mode or "motif", p, {
		tex = tex, s = small(tex, p2), c = c, l = v, b = 0.72, sp = options.sp or 0.35, shape = "Box", spread = newVector2(180, 180), life = options.life
			or 1.1,
		second = options.second,
		set = {
			LightEmission = options.le or 0.3,
			Drag = 0.8,
			RotSpeed = NumberRange.new(-18, 18),
			Acceleration = newVector3(0, options.g or 0.15, 0),
		},
	})
end
function functions.bloom(object, tex, p, p2, options)
	options = options or {}
	local c, v = cols(options, object)
	object:every(options.k or "aura", p, p * 0.5, function(p)
		local angle = random:NextNumber(0, 2 * math.pi)
		local number = random:NextNumber(options.r0 or 1.5, options.r1 or 2.1)
		local position = p.feetCF.Position
			+ newVector3(
				cos(angle) * number,
				random:NextNumber(options.y0 or 0.4, options.y1 or 3.6),
				sin(angle) * number
			)
		FxKit.Burst(p.folder, newCFrame(position), {
			{
				"motifOnce",
				1,
				{
					tex = tex,
					s = p2,
					c = c,
					l = v,
					b = 0.75,
					set = {
						LightEmission = options.le or 0.2,
						Rotation = if options.up then NumberRange.new(-14, 14) else NumberRange.new(0, 360),
					},
				},
			},
			{ "spark", 4, { s = 0.35, c = c, sp = 0.25 } },
		}, { life = 2.4 })
	end)
end

function functions.card(object, key, item: number, imageColor: Color3, options)
	options = options or {}
	local adornee = FxKit.Host(object.folder, newCFrame(0, -500, 0))
	local billboardGui = Instance.new("BillboardGui")
	local udim = UDim2.fromScale(1, 1)
	local b = options.b or 1.25
	billboardGui.Adornee = adornee
	billboardGui.Size = udim
	billboardGui.LightInfluence = 0
	billboardGui.Brightness = b
	billboardGui.MaxDistance = 160
	billboardGui.ResetOnSpawn = false
	billboardGui.Enabled = false
	local imageLabel = Instance.new("ImageLabel")
	local udim_2 = UDim2.fromScale(1, 1)
	local image = T[key]
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = udim_2
	imageLabel.Image = image
	imageLabel.ImageColor3 = imageColor
	if item >= 0 then
		imageLabel.ImageRectSize, imageLabel.ImageRectOffset = newVector2(256, 256), newVector2(item % 4 * 256, math.floor(item / 4) * 256)
	end
	local folder = object.folder
	imageLabel.Parent = billboardGui
	billboardGui.Parent = folder
	local lastEnabled = false
	local lastValue = 0
	return function(position: Vector3?, value: number?, p: number, rotation: number?)
		local enabled = p > 0.02 and position ~= nil
		if enabled ~= lastEnabled then
			lastEnabled = enabled
			billboardGui.Enabled = enabled
		end
		if not enabled then return end
		adornee.CFrame = newCFrame(position)
		if math.abs(value - lastValue) > 0.01 then
			lastValue = value
			billboardGui.Size = UDim2.fromScale(value, value)
		end
		imageLabel.ImageTransparency, imageLabel.Rotation = 1 - min(p, 1), rotation or 0
	end
end

function functions.orbit(object, p, list, p2: number, p3: number, p4: number, options)
	options = options or {}
	local count = if object.low then math.ceil(#list / 2) else #list
	local cards = {}
	for i = 1, count do
		cards[i] = functions.card(
			object,
			p,
			list[i],
			if options.cs then options.cs[(i - 1) % #options.cs + 1] else options.c or object.l,
			options
		)
	end
	object:tick(function(object, p)
		local result = object:W(options.k or "aura2")
		for i, card in ipairs(cards) do
			if result < 0.02 then
				card(nil, 0, 0)
			else
				local angle = p * (options.sp or 0.8) + i * 2 * math.pi / count
				local product = p2 * (0.35 + 0.65 * FxKit.smooth(result))
				card(
					newCFrame(object.feetCF.Position)
						* (options.tilt or CFrame.identity)
						* newVector3(
							cos(angle) * product,
							p3 + object.lift * 0.6 + (options.wave or 0.22) * sin(p * 1.5 + i * 2),
							sin(angle) * product
						),
					p4 * (0.6 + 0.4 * result),
					result * (options.a or 0.95),
					if options.turn then p * options.turn + i * 40 else sin(p * 1.3 + i) * 7
				)
			end
		end
	end)
end

function functions.floor(object, key, size: number, p: number, p2: number, options)
	options = options or {}
	object:flat(
		options.k or "idle",
		{ tex = T[key], size = size, c = options.c or object.c, b = options.b or 1.5 },
		function(p3, p4)
			return {
				cf = p3.feetCF * newCFrame(0, options.y or 0.15, 0),
				spin = p4 * p,
				a = p2 * (sin(p4 * 2) * 0.12 + 0.88),
			}
		end
	)
end
function functions.behind(object, key, size: number, p: number, p2: number, options)
	options = options or {}
	object:flat(
		"idle",
		{ tex = T[key], size = size, c = options.c or object.c, b = options.b or 1.6 },
		function(data, p3)
			local outc = FxKit.outc(math.clamp(data.pt / 0.8, 0, 1))
			return {
				cf = newCFrame(data.src.cf(options.at or "UpperTorso").Position)
					* data.feetCF.Rotation
					* newCFrame(0, options.y or 0.4, options.z or 1.4)
					* cframe,
				size = size * (0.6 + 0.4 * outc),
				spin = p3 * p,
				a = p2 * outc,
			}
		end
	)
end

function functions.wings(object, size: number, color: Color3, p: number, options)
	options = options or {}
	for _, v in ipairs({ 1, -1 }) do
		object:flat(
			"idle",
			{ tex = T.wing, size = size, c = color, b = options.b or 1.5, le = options.le or 0.55 },
			function(data, p2)
				local outc = FxKit.outc(math.clamp((data.pt - 0.1) / 0.9, 0, 1))
				local sum = sin(p2 * 2 * math.pi / 4.2) * 0.12 + (1 - outc) * 1.1
				local cframe2 = newCFrame(data.src.cf("UpperTorso").Position)
					* data.feetCF.Rotation
					* newCFrame(0, 0.3, 0.75)
				if v == -1 then cframe2 *= CFrame.Angles(0, math.pi, 0) end

				return {
					cf = cframe2
						* CFrame.Angles(0, -v * (0.34 + sum), 0)
						* CFrame.Angles(0, 0, 0.7)
						* newCFrame(size * 0.42, -size * 0.1, 0)
						* CFrame.Angles(0, math.pi, 0)
						* cframe,
					a = p * outc,
				}
			end
		)
	end
end
local function mot(p, tex, mode, p2, options)
	options = options or {}
	p.mot = {
		tex = tex,
		mode = mode,
		s = p2,
		c = options.c,
		l = options.l and options.c and options.l:Lerp(options.c, 0.4) or options.l,
		g = options.g,
		le = options.le,
	}
end

local Has = {
	Thrower = function(p, p2)
		mot(p, "burst", "motif", 0.5, { c = C(255, 214, 140), l = C(255, 246, 214) })
		p2.drift(p, "glint", 1.6, 0.42, { mode = "motifOnce", c = C(255, 232, 190), k = "aura" })
		p2.rise(p, "weapons", 3, 0.55, { c = C(226, 206, 170), l = C(255, 250, 236), k = "idle" })
	end,
	Skilled = function(p, p2)
		mot(p, "petal", "motifLoop", 0.42, { c = C(120, 190, 255), l = C(224, 242, 255) })
		p2.fall(p, "petal", 8, 0.46, { c = C(110, 182, 255), l = C(226, 242, 255), g = 0.7 })
	end,
	Collector = function(p, p2)
		mot(p, "crowns", "motif", 0.5, { c = C(255, 206, 96), l = C(255, 246, 210) })
		p2.orbit(p, "crowns", { 2, 3, 6 }, 1.95, 2.6, 0.62, {
			cs = { C(120, 220, 255), C(255, 214, 96), C(198, 150, 255) },
			k = "idle",
			sp = 1,
		})
		p2.rise(p, "coin", 2, 0.42, { mode = "motifLoop", c = C(255, 196, 70), l = C(255, 238, 170) })
	end,
	Hunter = function(p, p2)
		mot(p, "leaf", "motifLoop", 0.5, { c = C(84, 190, 96), l = C(196, 240, 130) })
		p2.fall(p, "leaf", 8, 0.5, { c = C(84, 186, 92), l = C(190, 236, 124) })
		p2.rise(p, "paw", 3, 0.5, { c = C(120, 226, 130), l = C(226, 255, 210), k = "idle", second = true })
	end,
	Explorer = function(p, p2)
		mot(p, "leaf", "motifLoop", 0.46, { c = C(80, 196, 170), l = C(206, 250, 190) })
		p2.orbit(p, "compass", { 0, 2, 6 }, 2.1, 3, 0.95, { c = C(190, 250, 238), k = "idle", sp = 0.5, a = 0.85 })
		p2.fall(p, "leaf", 6, 0.46, { c = C(82, 200, 160), l = C(210, 250, 180) })
	end,
	Landlord = function(p, p2)
		mot(p, "deeds", "motif", 0.55, { c = C(150, 206, 255), l = white })
		p2.orbit(p, "deeds", { 0, 1, 3, 2 }, 2.05, 3.2, 0.72, {
			cs = { C(255, 214, 110), C(170, 216, 255), C(255, 244, 214), C(255, 206, 90) },
			k = "idle",
		})
		p2.rise(p, "coin", 1.8, 0.4, { mode = "motifLoop", c = C(255, 196, 70), l = C(255, 238, 170) })
	end,
	Riftwalker = function(p, p2)
		mot(p, "glass", "motif", 0.5, { c = C(120, 210, 255), l = C(222, 246, 255), le = 0.5 })
		p2.bloom(p, "tear", 1.1, 0.62, {
			c = C(120, 200, 255),
			l = C(210, 180, 255),
			up = true,
			le = 0.5,
			y0 = 1,
			y1 = 4,
		})
		p2.drift(p, "glass", 4, 0.34, { c = C(116, 206, 255), l = white, le = 0.5 })
	end,

	Veteran = function(p, p2)
		mot(p, "medals", "motif", 0.5, { c = C(255, 160, 80), l = C(255, 230, 180) })
		p2.rise(p, "medals", 4.5, 0.54, { c = C(255, 158, 78), l = C(255, 232, 186) })
		p2.rise(p, "fire", 3, 0.42, {
			mode = "motifLoop",
			c = C(255, 110, 44),
			l = C(255, 214, 120),
			k = "idle",
			le = 0.7,
			life = 0.55,
			second = true,
		})
	end,
	BeastHunter = function(p, p2)
		mot(p, "paw", "motif", 0.62, { c = C(255, 70, 44), l = C(255, 190, 130) })
		p2.drift(p, "paw", 5, 0.6, { c = C(255, 66, 40), l = C(255, 176, 120) })
		p2.fall(p, "leaf", 4, 0.44, { c = C(150, 48, 38), l = C(226, 96, 60), second = true })
	end,
	Adventurer = function(p, p2)
		mot(p, "leaf", "motifLoop", 0.5, { c = C(240, 128, 44), l = C(255, 216, 110) })
		p2.fall(p, "leaf", 8, 0.52, { c = C(238, 120, 40), l = C(255, 214, 104) })
		p2.orbit(p, "compass", { 0, 7 }, 2.2, 3.4, 0.9, { c = C(255, 232, 190), k = "idle", sp = 0.5, a = 0.85 })
	end,
	Powerhouse = function(p, p2)
		mot(p, "burst", "motif", 0.75, { c = C(255, 70, 50), l = C(255, 224, 120) })
		p2.drift(p, "burst", 4, 0.56, { c = C(255, 74, 52), l = C(255, 226, 130), life = 0.45 })
		p2.rise(p, "medals", 1.2, 0.46, { c = C(255, 180, 90), k = "idle", second = true })
	end,
	Tester = function(p, p2)
		mot(p, "pixels", "motif", 0.5, { c = C(80, 255, 160), l = C(220, 255, 236) })
		p2.rise(p, "pixels", 6, 0.5, { c = C(76, 250, 150), l = C(214, 255, 232) })
		p2.drift(p, "codes", 2, 0.4, { c = C(110, 255, 180), second = true })
	end,
	Corrupted = function(p, p2)
		mot(p, "vein", "motifOnce", 0.55, { c = C(150, 40, 230), l = C(236, 170, 255), le = 0.4 })
		p2.bloom(p, "vein", 0.62, 0.66, {
			c = C(156, 44, 236),
			l = C(232, 160, 255),
			up = true,
			y0 = 0.45,
			y1 = 0.7,
			r0 = 1.2,
			r1 = 2.4,
			le = 0.45,
		})
		p2.drift(p, "petal", 2.4, 0.34, { mode = "motifLoop", c = C(50, 14, 70), l = C(170, 70, 230), second = true })
	end,

	SpearMaster = function(p, p2)
		mot(p, "weapons", "motif", 0.62, { c = C(255, 190, 64), l = C(255, 246, 206) })
		p2.rise(p, "weapons", 3, 0.6, { c = C(255, 188, 62), l = C(255, 248, 214) })
		p2.drift(p, "glint", 2.2, 0.55, { mode = "motifOnce", c = C(255, 226, 140) })
	end,
	BeastMaster = function(p, p2)
		mot(p, "paw", "motif", 0.6, { c = C(255, 160, 50), l = C(255, 236, 180) })
		p2.rise(p, "paw", 5.5, 0.6, { c = C(255, 158, 48), l = C(255, 236, 184) })
		p2.fall(p, "leaf", 2.2, 0.42, { c = C(214, 140, 50), l = C(255, 226, 130), second = true })
	end,
	Conqueror = function(p, p2)
		mot(p, "crowns", "motif", 0.62, { c = C(255, 186, 60), l = C(255, 244, 206) })
		p2.rise(p, "crowns", 2.6, 0.58, { c = C(255, 182, 58), l = C(255, 244, 206) })
		p2.fall(p, "petal", 3.6, 0.38, { c = C(206, 28, 44), l = C(255, 130, 110) })
	end,
	Arsenal = function(p, p2)
		mot(p, "weapons", "motif", 0.66, { c = C(255, 200, 96), l = white })
		p2.orbit(p, "weapons", { 1, 2, 5, 6 }, 2.3, 1.2, 1.05, {
			cs = { C(110, 200, 255), C(255, 110, 86), C(190, 130, 255), C(120, 236, 160) },
			k = "idle",
			sp = 1.1,
		})
		p2.rise(p, "weapons", 2, 0.5, { c = C(255, 196, 90), l = C(255, 248, 220) })
	end,
	Sealbreaker = function(p, p2)
		mot(p, "chain", "motif", 0.62, { c = C(196, 130, 84), l = C(255, 226, 186), g = 5 })
		p2.drift(p, "chain", 2.8, 0.56, { c = C(206, 136, 86), l = C(255, 226, 190) })
		p2.rise(p, "runes", 3.4, 0.42, { c = C(255, 120, 44), l = C(255, 220, 160), le = 0.7 })
	end,
	Titanborn = function(p, p2)
		mot(p, "crystal", "motif", 0.7, { c = C(206, 146, 90), l = C(255, 234, 200), g = 4 })
		p2.rise(p, "crystal", 2.6, 0.6, { c = C(210, 150, 92), l = C(255, 232, 196) })
		p2.rise(p, "runes", 2, 0.46, { c = C(255, 190, 110), le = 0.6, k = "idle", second = true })
	end,
	OG = function(p, p2)
		mot(p, "pixels", "motif", 0.55, { c = C(255, 196, 60), l = C(255, 242, 190) })
		p2.orbit(p, "pixels", { 0, 1, 7, 2 }, 2.1, 3.2, 0.66, {
			cs = { C(255, 226, 120), C(255, 110, 120), C(255, 206, 80), C(140, 226, 255) },
			k = "idle",
			turn = 0,
		})
		p2.rise(p, "coin", 2.6, 0.44, { mode = "motifLoop", c = C(255, 190, 56), l = C(255, 240, 170) })
	end,
	Unstoppable = function(p, p2)
		mot(p, "fire", "motifLoop", 0.8, { c = C(255, 84, 24), l = C(255, 220, 120), g = -2, le = 0.7 })
		p2.rise(p, "fire", 6, 0.62, {
			mode = "motifLoop",
			c = C(255, 84, 24),
			l = C(255, 214, 110),
			le = 0.7,
			life = 0.5,
		})
		p2.drift(p, "burst", 1.4, 0.55, { c = C(255, 120, 40), l = C(255, 236, 150), life = 0.45, k = "idle" })
	end,

	Lucky = function(p, data)
		local result = C(66, 200, 70)
		local result2 = C(190, 255, 150)
		mot(p, "clover", "motifLoop", 0.6, { c = result, l = result2 })
		data.fall(p, "clover", 4.6, 0.52, { c = result, l = result2 })
		data.rise(p, "coin", 3, 0.48, { mode = "motifLoop", c = C(255, 190, 56), l = C(255, 240, 170) })
		data.orbit(p, "clover", { 0, 1, 2 }, 2.05, 3.5, 0.85, {
			cs = { C(110, 236, 100), C(150, 250, 130) },
			k = "idle",
		})
	end,
	Celestial = function(p, p2)
		mot(p, "constell", "motif", 0.8, { c = C(255, 222, 140), l = white, le = 0.8 })
		p2.drift(p, "constell", 3, 0.85, { c = C(255, 224, 150), l = white, le = 0.9 })
		p2.orbit(p, "planets", { 0, 1, 3 }, 2.7, 2.7, 0.85, {
			cs = { C(255, 216, 150), C(214, 226, 255), C(255, 190, 170) },
			k = "idle",
			tilt = CFrame.Angles(0.2, 0, 0.16),
			turn = 8,
			wave = 0,
		})
		p2.drift(p, "glint", 2, 0.5, { mode = "motifOnce", c = white, second = true })
	end,
	RoseEmpress = function(p, p2)
		local result = C(216, 20, 62)
		local result2 = C(255, 132, 150)
		mot(p, "petal", "motifLoop", 0.55, { c = result, l = result2 })
		p2.fall(p, "petal", 7, 0.48, { c = result, l = result2 })
		p2.bloom(p, "rosebloom", 0.75, 0.5, {
			c = result,
			l = C(255, 120, 140),
			y0 = 0.3,
			y1 = 0.9,
			r0 = 1.2,
			r1 = 2.3,
		})
		p2.fall(p, "leaf", 1.4, 0.36, { c = C(40, 120, 60), l = C(120, 200, 110), second = true })
	end,
	BlackDahlia = function(p, p2)
		local result = C(120, 18, 74)
		local result2 = C(255, 96, 164)
		mot(p, "dahlia", "motifOnce", 0.4, { c = result, l = result2 })
		p2.bloom(p, "dahlia", 0.55, 0.56, { c = C(140, 22, 84), l = result2, y0 = 0.5, y1 = 4.4, r0 = 1.4, r1 = 2.2 })
		p2.fall(p, "petal", 5, 0.42, { c = C(46, 8, 34), l = C(190, 40, 110) })
	end,
	Creator = function(p, p2)
		mot(p, "splash", "motif", 0.7, { c = C(255, 70, 180), l = C(120, 220, 255) })
		p2.drift(p, "splash", 2.2, 0.55, { c = C(255, 70, 176), l = C(255, 196, 90), life = 0.7 })
		p2.drift(p, "splash", 2.2, 0.5, { c = C(80, 190, 255), l = C(150, 255, 190), life = 0.7 })
		p2.rise(p, "butterfly", 3, 0.6, { mode = "motifLoop", c = C(255, 110, 210), l = C(150, 230, 255), sp = 1 })
	end,
	Stormcaller = function(p, data)
		mot(p, "runes", "motif", 0.6, { c = C(80, 170, 255), l = white, le = 0.9 })
		data.rise(p, "runes", 4, 0.5, { c = C(86, 176, 255), l = white, le = 0.9, sp = 1.3 })
		data.floor(p, "mandala", 6.4, 0.5, 0.5, { c = C(96, 180, 255) })
		data.drift(p, "glint", 3, 0.7, { mode = "motifOnce", c = C(200, 232, 255) })
	end,
	Timeless = function(p, p2)
		mot(p, "clockbits", "motif", 0.66, { c = C(226, 180, 90), l = C(255, 246, 214) })
		p2.orbit(p, "clockbits", { 0, 3, 4, 5 }, 2.25, 2.8, 0.9, {
			cs = { C(240, 196, 110), C(255, 236, 190) },
			k = "aura2",
			sp = 0.52,
			turn = 26,
		})
		p2.rise(p, "clockbits", 2.6, 0.46, { c = C(232, 188, 100), l = C(255, 246, 214) })
	end,
	Limitless = function(p, p2)
		mot(p, "butterfly", "motifLoop", 0.66, { c = C(120, 126, 255), l = C(226, 232, 255), g = -1, le = 0.5 })
		p2.rise(p, "butterfly", 4, 0.62, {
			mode = "motifLoop",
			c = C(116, 122, 255),
			l = C(230, 220, 255),
			sp = 0.9,
			le = 0.5,
		})
		p2.drift(p, "constell", 2, 0.7, { c = C(150, 156, 255), l = white, le = 0.9 })
	end,

	TheChosen = function(p, data)
		mot(p, "runes", "motif", 0.62, { c = C(196, 214, 255), l = white, le = 0.9 })
		data.behind(p, "mandala", 3.4, 0.22, 0.75, { at = "Head", y = 0.1, z = 0.9, c = C(226, 236, 255) })
		data.rise(p, "runes", 4.4, 0.46, { c = C(206, 220, 255), l = white, le = 0.9 })
		data.fall(p, "petal", 3, 0.36, { c = C(210, 222, 255), l = white, second = true })
	end,
	Developer = function(p, p2)
		mot(p, "codes", "motif", 0.6, { c = C(60, 255, 160), l = C(220, 255, 238), le = 0.8 })
		p2.rise(p, "codes", 7, 0.5, { c = C(60, 250, 156), l = C(214, 255, 236), le = 0.8, sp = 1.2 })
		p2.orbit(p, "codes", { 1, 0, 7, 11 }, 2.2, 3, 0.8, { c = C(130, 255, 200), k = "aura2", sp = 0.7, turn = 0 })
	end,
	VoidSovereign = function(object, p)
		mot(object, "crystal", "motif", 0.66, { c = C(110, 50, 220), l = C(226, 190, 255), le = 0.4 })
		p.rise(object, "crystal", 3, 0.56, { c = C(104, 46, 214), l = C(220, 184, 255), le = 0.4 })
		p.rise(object, "crowns", 1.6, 0.6, { c = C(150, 90, 255), l = white, k = "idle", second = true })

		object:flat("idle", { tex = T.eye, size = 5, c = C(190, 140, 255), b = 1.7 }, function(data, p)
			local product = FxKit.smooth((data.pt - 0.5) / 0.35) * (p % 5.3 < 0.16 and 0.25 or 1)
			return {
				cf = newCFrame(data.src.cf("Head").Position) * data.feetCF.Rotation * newCFrame(0, 1.9, 2.2) * cframe,
				size = 5.4 * (0.7 + 0.3 * product),
				a = 0.9 * product,
			}
		end)
	end,
	Blessed = function(p, data)
		mot(p, "feather", "feather", 0.7, { c = C(255, 224, 150), l = white })
		data.wings(p, 5.2, C(255, 240, 204), 0.95)
		data.rise(p, "runes", 2.4, 0.4, { c = C(255, 214, 120), l = white, le = 0.8, k = "idle" })
		data.drift(p, "glint", 2.6, 0.5, { mode = "motifOnce", c = C(255, 240, 200) })
	end,
	Perfectionist = function(p, data)
		mot(p, "crystal", "motif", 0.6, { c = C(170, 206, 255), l = white, le = 0.4 })
		data.orbit(p, "crowns", { 2, 6, 10, 14 }, 2.05, 2.9, 0.78, {
			cs = { C(214, 232, 255), white },
			k = "aura2",
			sp = 0.9,
			turn = 0,
		})
		data.drift(p, "glint", 4.4, 0.62, { mode = "motifOnce", c = white })
		data.rise(p, "crystal", 2, 0.44, { c = C(176, 210, 255), l = white, le = 0.4 })
	end,
	Godlike = function(p, p2)
		mot(p, "petal", "motifLoop", 0.6, { c = C(222, 130, 255), l = white, le = 0.4 })
		p2.behind(p, "mandala", 7, 0.16, 0.85, { c = C(228, 164, 255), y = 0.5, z = 1.8 })
		p2.behind(p, "mandala", 4, -0.3, 0.6, { c = C(255, 226, 170), y = 0.5, z = 1.6 })
		p2.rise(p, "petal", 6, 0.5, { mode = "motifLoop", c = C(218, 120, 255), l = C(255, 236, 255), le = 0.4 })
		p2.rise(p, "runes", 3, 0.44, { c = C(255, 220, 150), l = white, le = 0.9, second = true })
	end,
	Champion = function(p, data)
		mot(p, "crowns", "motif", 0.7, { c = C(255, 196, 60), l = C(255, 252, 226) })
		data.rise(p, "crowns", 3.4, 0.62, { c = C(255, 192, 56), l = C(255, 250, 220) })
		data.fall(p, "petal", 5, 0.36, { c = C(255, 190, 60), l = C(255, 250, 226) })
		data.drift(p, "glint", 2.4, 0.6, { mode = "motifOnce", c = C(255, 236, 170) })
	end,
	Worldeater = function(p, data)
		mot(p, "planets", "motif", 0.8, { c = C(150, 120, 255), l = C(255, 236, 226) })
		data.floor(p, "galaxy", 9, -0.7, 0.8, { c = C(190, 160, 255), b = 1.6, y = 0.3 })
		data.orbit(p, "planets", { 0, 1, 2, 3 }, 2.9, 3.4, 1.1, {
			cs = { C(255, 200, 150), C(170, 190, 255), C(255, 140, 150), C(150, 236, 220) },
			k = "aura2",
			sp = 0.9,
			tilt = CFrame.Angles(0.24, 0, -0.2),
			turn = 12,
			wave = 0.5,
		})
		data.drift(p, "constell", 2, 0.7, { c = C(180, 160, 255), l = white, le = 0.9, second = true })
	end,
	Owner = function(p, data)
		mot(p, "petal", "motifLoop", 0.62, { c = C(214, 14, 44), l = C(255, 140, 96), le = 0.4 })
		data.floor(p, "mandala", 7.2, 0.24, 0.6, { c = C(255, 60, 70) })
		data.rise(p, "runes", 4, 0.5, { c = C(236, 30, 56), l = C(255, 200, 150), le = 0.8 })
		data.rise(p, "petal", 4, 0.46, { mode = "motifLoop", c = C(206, 12, 42), l = C(255, 130, 90), le = 0.3 })
		data.orbit(p, "crowns", { 0, 4, 8 }, 4.6, 5.2, 0.85, {
			cs = { C(255, 190, 110), C(255, 120, 100) },
			k = "idle",
			sp = 0.6,
			turn = 0,
		})
	end,
	OwnerClassic = function(p, data)
		mot(p, "petal", "motifLoop", 0.62, { c = C(214, 14, 44), l = C(255, 140, 96), le = 0.4 })
		data.floor(p, "mandala", 7.2, 0.24, 0.6, { c = C(255, 60, 70) })
		data.rise(p, "runes", 4, 0.5, { c = C(236, 30, 56), l = C(255, 200, 150), le = 0.8 })
		data.rise(p, "petal", 4, 0.46, { mode = "motifLoop", c = C(206, 12, 42), l = C(255, 130, 90), le = 0.3 })
		data.orbit(p, "crowns", { 0, 4, 8 }, 2.3, 4.2, 0.85, {
			cs = { C(255, 190, 110), C(255, 120, 100) },
			k = "idle",
			sp = 0.6,
			turn = 0,
		})
	end,
}
require(script.Parent:WaitForChild("TitleVip")).Motifs(Has, mot, functions)
require(script.Parent:WaitForChild("TitleRealm2")).Motifs(Has, mot, functions)
require(script.Parent:WaitForChild("TitleDevotion")).Motifs(Has, mot, functions)
require(script.Parent:WaitForChild("TitleEggs")).Motifs(Has, mot, functions)
Has.Admin = Has.OwnerClassic
return {
	Build = function(p)
		local ha = Has[p.id]
		if ha then ha(p, functions) end
	end,
	Has = Has,
}