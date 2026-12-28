local ReplicatedStorage = game:GetService("ReplicatedStorage")
local parent = script.Parent
local FxKit = require(parent:WaitForChild("FxKit"))
local TitlePoses = require(parent:WaitForChild("TitlePoses"))
local win, sm = TitlePoses.win, TitlePoses.sm
local newVector3, newCFrame, T = Vector3.new, CFrame.new, FxKit.T
local white = Color3.new(1, 1, 1)
local black = Color3.new()
local sin, cos = math.sin, math.cos
local rad, max, min, floor = math.rad, math.max, math.min, math.floor
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local newVector2 = Vector2.new
local random = Random.new()
local Neon, Glass, SmoothPlastic, ForceField = Enum.Material.Neon, Enum.Material.Glass, Enum.Material.SmoothPlastic, Enum.Material.ForceField
local TitleLooks = {}

local cframe = CFrame.Angles(math.rad(-90), 0, 0)
local function floorGlow(object, p, size, p2, value: number?)
	object:flat(
		p,
		{ tex = T.glow, size = size, c = p2 or object.c, b = 1.1 },
		function(p, p3)
			return { cf = p.feetCF * newCFrame(0, 0.12, 0), a = (value or 0.5) * (sin(p3 * 2.2) * 0.15 + 0.85) }
		end
	)
end
local function cracks(object, p, size, p2, callback)
	object:flat(
		p,
		{ tex = T.crack, size = size, c = C(8, 6, 14), le = 0, b = 1 },
		function(p) return { cf = p.feetCF * newCFrame(0, 0.1, 0), a = 0.9 } end
	)
	object:flat(
		p,
		{ tex = T.crackglow, size = size, c = p2 or object.c, b = 2.6 },
		function(p, p3)
			return { cf = p.feetCF * newCFrame(0, 0.13, 0), a = callback and callback(p3) or 0.6 }
		end
	)
end
local function floorSpin(object, p, tex, size, p2, p3, value: number?, p4: number?)
	object:flat(
		p,
		{ tex = tex, size = size, c = p2 or object.c, b = p4 or 1.7 },
		function(p, p5, _)
			return { cf = p.feetCF * newCFrame(0, 0.16, 0), spin = p5 * p3, a = value or 0.5 }
		end
	)
end
local function behind(object, p, tex, size, p2, p3, value: number?, p4: number?, value2: number?, value3: number?)
	object:flat(
		p,
		{ tex = tex, size = size, c = p2 or object.c, b = p4 or 1.8 },
		function(p, p5)
			return {
				cf = newCFrame(p.src.cf("UpperTorso").Position)
					* p.feetCF.Rotation
					* newCFrame(0, value3 or 0.5, value2 or 1.5)
					* cframe,
				spin = p5 * p3,
				a = value or 0.5,
			}
		end
	)
end
local function burst(data, p, list, options)
	options = options or {}
	for _, item in ipairs(list) do
		if item[1] == "wisp" or item[1] == "wispUp" then
			local entry = item[3]
			item[1] = entry.b and "smoke" or "mist"
			entry.s = (entry.s or 0.3) * 0.6
			entry.b = nil
		end
	end
	local c = options.c or data.c
	local l = options.l or data.l
	local life = options.life or 2
	options.c = c
	options.l = l
	options.life = life
	return FxKit.Burst(data.folder, p, list, options)
end
local function hand(p, value: string?)
	return p.src.cf(value or "LeftHand").Position
end
local function torso(p)
	return p.src.cf("UpperTorso").Position
end

local function mid(p, value: number?)
	return p.feetCF.Position + newVector3(0, (value or 2.7) + p.lift * 0.6, 0)
end
local function slash(data, options)
	FxKit.Slash(data.folder, options.cf, {
		r = options.r or 2.6,
		c = options.c or data.c,
		l = options.l or data.l,
		from = options.from or 0,
		sweep = options.sweep or 2.6,
		dur = options.dur or 0.22,
	})
end
local function shock(data, r, p, value: number?)
	FxKit.Shock(data.folder, data.feetCF * newCFrame(0, 0.18, 0), {
		r0 = 0.6,
		r = r,
		dur = 0.5,
		c = p or data.l,
		a = value or 0.55,
		b = 2,
	})
end
local function strand(object, width, p, value: string?, brightness)
	local host = FxKit.Host(object.folder, newCFrame(0, -500, 0))
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = host
	attachment2.Parent = host
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.FaceCamera = true
	beam.Segments = 12
	beam.Width0 = width
	beam.Width1 = width
	beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = T[value or "flow"], Enum.TextureMode.Wrap, 5, 0.8
	local colorSequence = ColorSequence.new(p or object.c)
	local numberSequence = NumberSequence.new(1)
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = brightness or 2
	beam.Color = colorSequence
	beam.Transparency = numberSequence
	beam.Parent = host
	local v = { b = beam }
	local lastValue = -1
	function v.set(
		worldPosition: Vector3,
		worldPosition2: Vector3,
		value: number,
		curveSize0: number?,
		curveSize1: number?
	)
		attachment.WorldPosition = worldPosition
		attachment2.WorldPosition = worldPosition2
		if curveSize0 then
			beam.CurveSize0 = curveSize0
			beam.CurveSize1 = curveSize1 or curveSize0
		end
		if math.abs(value - lastValue) > 0.02 then
			lastValue = value
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.15, 1 - value),
				NumberSequenceKeypoint.new(0.85, 1 - value),
				NumberSequenceKeypoint.new(1, 1),
			})
		end
	end
	return v
end

local function mist(object, p, p2, p3, p4, data)
	local hasB = data.b ~= nil
	return object:layer(p, p2, "smoke", p3, {
		s = p4 * 0.62,
		c = data.c,
		shape = data.shape,
		sp = (data.sp or 0.4) * 0.8,
		spread = data.spread,
		gate = data.gate,
		set = { LightEmission = if hasB then 0 else 0.85, LightInfluence = 0, Brightness = if hasB then 0.8 else 1.5 },
	})
end

local function crystal(object, p, p2, p3, transparency)
	local wedge = Enum.PartType.Wedge
	local parts = {}
	for i = 1, 4 do
		parts[i] = object:box(
			newVector3(p2 * 0.55, p2 / 2, p / 2),
			if i % 2 == 0 then p3 else p3:Lerp(white, 0.45),
			SmoothPlastic,
			{ Shape = wedge, Transparency = transparency or 0.12, Reflectance = 0.08 }
		)
	end
	parts[5] = object:box(newVector3(p2 * 0.2, p2 * 0.2, p * 0.62), p3, Neon)
	return {
		parts = parts,
		set = function(value)
			local cframe = value * CFrame.Angles(math.rad(90), 0, 0)
			parts[1].CFrame, parts[2].CFrame = cframe * newCFrame(0, p2 / 4, -p / 4), cframe * newCFrame(0, -p2 / 4, -p / 4) * CFrame.Angles(0, 0, math.pi)
			parts[3].CFrame, parts[4].CFrame = cframe * newCFrame(0, p2 / 4, p / 4) * CFrame.Angles(0, math.pi, 0), cframe * newCFrame(0, -p2 / 4, p / 4) * CFrame.Angles(0, math.pi, math.pi)
			parts[5].CFrame = cframe
		end,
	}
end
local function cloth(p, p2)
	local b = p.b
	b.Texture = ""
	b.LightEmission = 0
	b.LightInfluence = 0.35
	b.Brightness = 1.5
	b.Segments = 18
	return function(p, p3, p4)
		local colorSequenceKeypoints = {}
		for i = 0, 8 do
			local time = i / 8
			colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(
				time,
				p2:Lerp(black, 0.34 - sin(time * 11 - p * p4) * 0.34)
			)
		end
		b.Color, b.Transparency = ColorSequence.new(colorSequenceKeypoints), NumberSequence.new(1 - p3)
	end
end
local function def(key, p, p2, p3, build, titleLook)
	titleLook = titleLook or {}
	titleLook.c = p
	titleLook.l = p2
	titleLook.m = p3
	titleLook.build = build
	TitleLooks[key] = titleLook
end

def("Thrower", C(224, 212, 188), white, { "wispUp", 0.17 }, function(object)
	mist(object, "idle", "RightHand", 6, 0.13, { sp = 0.4 })
	object:layer("base", "feet", "smoke", 1.4, { s = 0.055, spread = newVector2(80, 80), sp = 0.3 })
	object:cyc(3.4, 2.13, function()
		slash(object, {
			cf = object.src.cf("UpperTorso") * CFrame.Angles(0.3, 0, -0.7),
			r = 2.3,
			from = 1.4,
			sweep = 2.4,
		})
		burst(object, newCFrame(hand(object, "RightHand")) * object.feetCF.Rotation * cframe, {
			{ "streak", 9, { s = 0.6, spread = newVector2(12, 12), sp = 0.7 } },
			{ "wisp", 3, { s = 0.2, spread = newVector2(20, 20), sp = 2 } },
		})
		burst(object, object.feetCF, { { "smoke", 4, { s = 0.08, spread = newVector2(84, 84) } } }, {
			c = object:ground():Lerp(white, 0.35),
		})
	end)
end, { trail = { "wisp", 0.18 } })

def("Skilled", C(84, 166, 255), C(206, 232, 255), { "wisp", 0.2 }, function(object)
	object:layer("base", "body", "mote", 7, { s = 0.8, shape = "Box", sp = 0.5, spread = newVector2(20, 20) })
	mist(object, "idle", "LeftHand", 5, 0.12, { sp = 0.3 })

	floorSpin(object, "idle", T.swirl, 3.9, object.c, 2.4, 0.4, 1.4)
	for i = 0, 1 do
		object:flat(
			"idle",
			{ tex = T.slash, size = 3.6, c = if i == 0 then object.l else object.c, b = 2 },
			function(p, p2)
				local remainder = (p2 * 0.5 + i * 0.5) % 1
				return {
					cf = p.feetCF * newCFrame(0, 0.6 + 3.4 * remainder, 0) * CFrame.Angles(0.06, 0, 0.12),
					spin = -p2 * 5 + i * math.pi,
					a = sin(math.pi * remainder) * 0.75,
				}
			end
		)
	end
	object:cyc(4.2, 2.5, function()
		slash(object, { cf = object.src.cf("UpperTorso") * newCFrame(0, 0, -1), r = 2.2, sweep = 3.4 })
		slash(object, {
			cf = object.src.cf("UpperTorso") * newCFrame(0, 0, -1) * CFrame.Angles(0, 0, 1.4),
			r = 2.2,
			sweep = -3.4,
		})
	end)
end)

def("Collector", C(255, 214, 122), C(255, 244, 208), { "mote", 0.8 }, function(object)
	object:layer("base", "body", "mote", 5, { s = 0.7, shape = "Box", sp = 0.4 })

	local ball = object:ball(0.62, C(255, 236, 190), Neon, Vector3.new(0.78, 1, 0.78))
	local balls = ({})
	for i = 1, 3 do
		balls[i] = object:ball(
			0.3,
			({ C(150, 226, 255), C(196, 150, 255), C(150, 240, 170) })[i],
			Neon,
			Vector3.new(0.78, 1, 0.78)
		)
	end
	object:layer("idle", "LeftHand", "mote", 9, { s = 0.8, sp = 0.6 })
	object:light("idle", "LeftHand", C(255, 220, 150), 1.4, 7)
	object:tick(function(object, ry)
		local result = object:W("idle")
		object:alpha({ ball }, result)
		object:alpha(balls, result)
		if result < 0.01 then return end
		ball.CFrame = newCFrame(hand(object) + newVector3(0, sin(ry * 2.4) * 0.07 + 0.62, 0))
			* CFrame.Angles(0.12, ry * 1.6, 0.1)
		ball.Color = Color3.fromHSV(ry * 0.05 % 1, 0.24, 1)
		for i, ball2 in ipairs(balls) do
			local angle = ry * 0.9 + i * 2.1
			ball2.CFrame = newCFrame(
				object.feetCF.Position
					+ newVector3(cos(angle) * 1.9, sin(ry * 1.4 + i * 2) * 0.35 + 0.75, sin(angle) * 1.9)
			)
				* CFrame.Angles(0.2, ry, 0)
		end
	end)
end, { trail = { "mote", 0.9 } })

def("Hunter", C(116, 222, 128), C(224, 255, 206), { "wispUp", 0.18 }, function(object)
	mist(object, "base", "feet", 3, 0.12, { shape = "Box", spread = newVector2(20, 20), sp = 0.4 })
	mist(object, "idle", "RightHand", 5, 0.12, { sp = 0.35 })

	local boxes = {}
	for i = 1, if object.low then 3 else 5 do
		local boxes2 = { object:box(Vector3.new(0.46, 0.05, 0.4), object.c, Neon, { Transparency = 0.25 }) }
		for j = -1, 1 do
			boxes2[j + 3] = object:box(Vector3.new(0.17, 0.05, 0.22), object.c, Neon, {
				Transparency = 0.25,
			})
		end
		boxes[i] = boxes2
	end
	object:tick(function(object, _)
		local result = object:W("idle")
		for i, box in ipairs(boxes) do
			local remainder = (object.pt * 0.42 - i * 0.17) % 1
			object:alpha(
				box,
				if result < 0.01 or object.pt < i * 0.4 then 0 else result * sm(remainder * 5) * (1 - sm((remainder - 0.55) * 2.4))
			)
			local cframe = object.feetCF
				* newCFrame((i % 2 == 0 and 0.42 or -0.42) + 0.16 * i, 0.08, -1.1 - i * 1.05)
				* CFrame.Angles(0, -0.12 * i, 0)
			box[1].CFrame = cframe
			for j = -1, 1 do
				box[j + 3].CFrame = cframe * newCFrame(j * 0.24, 0, math.abs(j) * 0.07 + -0.34)
			end
		end
	end)
	object:every(
		"idle",
		2.4,
		1.6,
		function()
			burst(object, newCFrame(hand(object, "RightHand")), {
				{ "wispUp", 3, { s = 0.2 } },
				{ "spark", 5, { s = 0.5, sp = 0.4 } },
			})
		end
	)
end)

def("Explorer", C(92, 214, 204), C(222, 255, 246), { "feather", 0.32 }, function(object)
	object:layer("base", "body", "streak", 3, {
		s = 0.28,
		shape = "Box",
		dir = Enum.NormalId.Right,
		spread = newVector2(4, 4),
		sp = 0.12,
		life = 2,
	})

	object:flat(
		"idle",
		{ tex = T.clock, size = 4.4, c = object.c, b = 1.5 },
		function(p, _) return { cf = p.feetCF * newCFrame(0, 0.14, 0), a = 0.62 } end
	)
	local box = object:box(Vector3.new(0.12, 0.06, 1.9), C(255, 96, 82), Neon)
	local box2 = object:box(Vector3.new(0.12, 0.06, 1.1), white, Neon)
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha({ box, box2 }, result)
		local ry = rad(sin(object.pt * 2 * math.pi / 7) * -34) + sin(p * 9) * 0.09 * math.exp(-(object.pt % 3.5) * 1.4)
		local cframe = object.feetCF * newCFrame(0, 0.2, 0) * CFrame.Angles(0, ry, 0)
		box.CFrame, box2.CFrame = cframe * newCFrame(0, 0, -0.95), cframe * newCFrame(0, 0, 0.55)
	end)
	object:layer("idle", "body", "feather", 3, {
		s = 0.32,
		c = C(150, 226, 120),
		l = C(206, 240, 150),
		c1 = "c",
		dir = Enum.NormalId.Right,
		spread = newVector2(20, 20),
		sp = 1.6,
		g = 0.5,
		shape = "Box",
	})
end, { trail = { "streak", 0.6 } })

def("Landlord", C(122, 196, 255), C(232, 246, 255), { "rock", 0.3 }, function(object)
	object:layer("base", "feet", "mote", 4, { s = 0.7, shape = "Box", sp = 0.4, spread = newVector2(12, 12) })

	local list = {
		C(236, 196, 150),
		C(226, 178, 130),
		C(236, 196, 150),
		C(226, 178, 130),
		C(240, 204, 160),
		C(230, 186, 140),
		C(214, 84, 72),
	}
	local list2 = {
		{ -0.55, 0.3, 0 },
		{ 0.55, 0.3, 0 },
		{ -0.55, 0.9, 0 },
		{ 0.55, 0.9, 0 },
		{ -0.55, 1.5, 0 },
		{ 0.55, 1.5, 0 },
		{ 0, 2.05, 0 },
	}
	local boxes = {}
	for i, _ in ipairs(list2) do
		boxes[i] = object:box(
			if i == 7 then Vector3.new(2.7, 0.5, 1.9) else Vector3.new(1.08, 0.58, 1.3),
			list[i],
			Enum.Material.Plastic,
			{ MaterialVariant = "EnvStud" }
		)
	end
	local box = object:box(Vector3.new(0.5, 0.5, 0.06), C(255, 226, 130), Neon)
	local set = {}
	object:tick(function(object, _)
		local result = object:W("idle")
		object:alpha(boxes, result)
		object:alpha({ box }, if object.pt > 3.1 then result else 0)
		if result < 0.01 then
			table.clear(set)
			return
		end
		local cframe = object.feetCF * newCFrame(-3.1, 0, -1.1) * CFrame.Angles(0, -0.5, 0)
		for i, item in ipairs(list2) do
			local result2 = sm((object.pt - 0.5 - i * 0.36) / 0.3)
			boxes[i].CFrame = cframe
				* newCFrame(item[1], item[2] + 3.2 * (1 - result2), item[3])
				* CFrame.Angles(0, (1 - result2) * 1.4, 0)
			if result2 >= 1 and not set[i] then
				set[i] = true
				burst(object, cframe * newCFrame(item[1], item[2] - 0.25, 0), {
					{ "smoke", 2, { s = 0.05, spread = newVector2(86, 86) } },
					{ "spark", if i == 7 then 14 else 3, { s = 0.4, sp = 0.4 } },
				}, { c = C(240, 226, 200) })
			end
			if result2 <= 0 then boxes[i].LocalTransparencyModifier = 1 end
		end
		box.CFrame = cframe * newCFrame(0, 1.1, -0.67)
	end)
end, { trail = { "mote", 0.9 } })

def("Riftwalker", C(104, 220, 255), C(214, 246, 255), { "shard", 0.35 }, function(object)
	mist(object, "base", "body", 4, 0.18, { c = C(128, 96, 255), shape = "Box", sp = 0.4 })
	for i = 1, 2 do
		object:flat(
			"idle",
			{ tex = T.crackglow, size = 2.6, c = if i == 1 then object.l else C(140, 96, 255), b = 3.4 },
			function(p, p2)
				local win2 = win(p2, 4.6, 1.2, 2, 3, 3.6)
				if win2 <= 0.01 then return nil end
				return {
					cf = newCFrame(hand(p)) * p.feetCF.Rotation * newCFrame(0, 0, -0.35 - i * 0.12) * cframe,
					size = (1.5 + 1.7 * win2) * (i * 0.16 + 1),
					spin = i * 1.9,
					a = win2,
				}
			end
		)
	end
	local ghosts = object:ghosts(2, 0.9, C(110, 190, 255), { a = 0.7 })
	object:cyc(4.6, 1.9, function()
		ghosts(object.feetCF.LookVector * -0.2, nil, object.feetCF.LookVector * 1.5)
		burst(object, newCFrame(hand(object)), {
			{ "shard", 9, { s = 0.4, sp = 0.4, g = 0.2, life = 1.4 } },
			{ "wisp", 4, { s = 0.24, c = C(140, 96, 255) } },
		})
	end)
	object:every("move", 0.34, 0, function() ghosts() end)
end, { trail = { "wisp", 0.26 } })

def("Veteran", C(255, 124, 62), C(255, 214, 160), { "flame", 0.2 }, function(object)
	object:layer("base", "body", "smoke", 2.4, {
		s = 0.1,
		c = C(34, 26, 30),
		shape = "Box",
		sp = 0.25,
		spread = newVector2(30, 30),
		set = { LightInfluence = 0.2 },
	})
	object:layer("base", "feet", "spark", 6, {
		s = 0.36,
		shape = "Box",
		spread = newVector2(18, 18),
		sp = 0.16,
		life = 3,
		set = { Drag = 0.4 },
	})
	cracks(object, "idle", 4.8, object.c, function(x)
		return sin(x * 2 * math.pi / 4.4) * 0.26 + 0.42
	end)
	object:layer("idle", "floor", "flame", 5, { s = 0.18, shape = "Box", spread = newVector2(8, 8), sp = 0.4 })
	object:light("idle", "feet", object.c, 1.1, 8)
	object:cyc(
		9,
		6.4,
		function()
			burst(object, object:host("body").CFrame, {
				{ "smoke", 5, { s = 0.14, c = C(60, 48, 50), spread = newVector2(80, 80) } },
				{ "spark", 14, { s = 0.5, sp = 0.5 } },
			})
		end
	)
end, { heavy = true, trail = { "spark", 0.7 } })

def("BeastHunter", C(255, 86, 58), C(255, 206, 150), { "wisp", 0.28 }, function(object)
	object:layer("base", "feet", "smoke", 3.5, {
		s = 0.1,
		c = C(24, 18, 26),
		spread = newVector2(80, 80),
		sp = 0.35,
		set = { LightInfluence = 0 },
	})
	mist(object, "idle", "LeftHand", 6, 0.14, { sp = 0.3 })
	mist(object, "idle", "RightHand", 6, 0.14, { sp = 0.3 })

	local ball = object:ball(0.5, C(255, 104, 30), Neon, Vector3.new(1.6, 0.4, 0.5))
	local ball2 = object:ball(0.5, C(255, 104, 30), Neon, Vector3.new(1.6, 0.4, 0.5))
	local host = FxKit.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(1.8, 1.6, 0.6))
	local emitter = FxKit.Emit(host, "smoke", {
		c = C(16, 10, 20),
		s = 0.34,
		shape = "Box",
		sp = 0.15,
		set = { LightInfluence = 0, ZOffset = -0.8, Transparency = FxKit.seq(0, 1, 0.2, 0.05, 0.6, 0.15, 1, 1) },
	})
	object:layer("idle", "back", "smoke", 10, {
		s = 0.2,
		c = C(14, 10, 18),
		shape = "Box",
		sp = 0.2,
		set = { LightInfluence = 0, ZOffset = -0.6 },
	})
	object:tick(function(object, p)
		local v = if p % 4.3 < 0.13 then 0 else 1
		object:alpha({ ball, ball2 }, object:W("idle") * v)
		emitter.Rate = 16 * object:W("idle") * FxKit.Q()
		host.CFrame = newCFrame(torso(object) + newVector3(0, sin(p * 1.85) * 0.14 + 3.1, 0))
			* object.feetCF.Rotation
			* newCFrame(sin(p * 1.85) * 0.25, 0, 2)
		local cframe = newCFrame(torso(object) + newVector3(0, sin(p * 1.85) * 0.14 + 3.5, 0))
			* object.feetCF.Rotation
			* newCFrame(sin(p * 1.85) * 0.25, 0, 1.7)
		ball.CFrame, ball2.CFrame = cframe * newCFrame(-0.62, 0, 0) * CFrame.Angles(0, 0, -0.42), cframe * newCFrame(0.62, 0, 0) * CFrame.Angles(0, 0, 0.42)
	end)
	object:cyc(6.8, 4.28, function()
		for i = -1, 1 do
			slash(object, {
				cf = object.src.cf("UpperTorso") * newCFrame(i * 0.5, i * 0.1, -1.6) * CFrame.Angles(0.2, 0, 1.05),
				r = 2.4,
				from = i * 0.14 + 0.4,
				sweep = 2.8,
				dur = 0.26,
			})
		end

		burst(object, object.feetCF * newCFrame(0, 0.2, -1.6), {
			{ "rock", 9, { s = 0.4, spread = newVector2(50, 50), sp = 0.5 } },
		}, { c = object:ground() })
	end)
end, {
	trail = { "wisp", 0.3 },
	on = {
		swing = function(data)
			for i = -1, 1 do
				slash(data, {
					cf = data.src.cf("UpperTorso") * newCFrame(i * 0.4, 0, -0.8) * CFrame.Angles(0, 0, 0.9),
					r = 2.5,
					from = i * 0.2,
					sweep = 2.8,
					dur = 0.18,
				})
			end
		end,
	},
})

def("Adventurer", C(255, 168, 74), C(255, 238, 200), { "feather", 0.34 }, function(object)
	local strand2 = strand(object, 0.5, object.c)
	local strand3 = strand(object, 0.42, C(255, 96, 60))
	local cloth2 = cloth(strand2, C(255, 156, 58))
	local cloth3 = cloth(strand3, C(226, 66, 50))
	local box = object:box(Vector3.new(1.5, 0.42, 1.36), C(255, 156, 58), SmoothPlastic)
	object:tick(function(object, p)
		local cframe = object.src.cf("UpperTorso") * newCFrame(0, 0.75, 0.35)
		local v = object.g * 0.95
		local mv = object.mv
		local v2 = -object.feetCF.LookVector
		for i, v3 in ipairs({ strand2, strand3 }) do
			local position = cframe.Position
				+ v2 * (2.1 + 0.9 * mv)
				+ Vector3.yAxis * (0.35 - 0.2 * mv + sin(p * (3 + 5 * mv) + i * 1.4) * 0.35)
				+ object.feetCF.RightVector * ((i - 1.5) * 0.7 + sin(p * (2.3 + 4 * mv) + i) * 0.35)
			v3.set(
				cframe.Position + object.feetCF.RightVector * (i - 1.5) * 0.3,
				position,
				v,
				sin(p * 3.4 + i) * 0.6,
				sin(p * 2.6 + i * 2) * 0.9
			)
			v3.b.Width1 = 0.62
			(if i == 1 then cloth2 else cloth3)(p, min(v, 1), 7 + 9 * mv)
		end
		object:alpha({ box }, if v > 0.5 then 1 else 0)
		box.CFrame = object.src.cf("UpperTorso") * newCFrame(0, 0.86, 0)
	end)
	object:layer("idle", "body", "streak", 7, {
		s = 0.34,
		shape = "Box",
		dir = Enum.NormalId.Front,
		spread = newVector2(5, 5),
		sp = 0.14,
		life = 2.4,
	})
	object:layer("idle", "body", "feather", 2.5, {
		s = 0.32,
		c = C(255, 150, 70),
		l = C(255, 216, 130),
		c1 = "c",
		dir = Enum.NormalId.Front,
		spread = newVector2(18, 18),
		sp = 2,
		g = 0.4,
		shape = "Box",
	})
	object:layer("idle", "floor", "smoke", 3, {
		s = 0.07,
		c = C(210, 190, 170),
		dir = Enum.NormalId.Front,
		spread = newVector2(10, 10),
		sp = 0.7,
	})
	object:every(
		"idle",
		3.4,
		2,
		function()
			burst(object, object.feetCF * newCFrame(0, 1.6, 2) * CFrame.Angles(math.rad(-90), 0, 0), {
				{ "wisp", 5, { s = 0.3, spread = newVector2(24, 24), sp = 2.2, c = object.l } },
				{ "streak", 12, { s = 0.5, spread = newVector2(8, 8), sp = 0.3, life = 1.4 } },
			})
		end
	)
end, { trail = { "streak", 0.8 } })

def("Powerhouse", C(255, 82, 62), C(255, 206, 170), { "spark", 0.7 }, function(object)
	local function gate(_, p)
		return win(p, 2.6, 0.2, 0.9, 1.6, 2.2)
	end
	mist(object, "base", "body", 4, 0.18, { shape = "Box", sp = 0.5 })
	object:stones(9, 2.1, 2.2, 0.36, { u = gate, spin = 0.2 })
	object:layer("idle", "chest", "smoke", 7, { s = 0.09, c = C(240, 220, 220), sp = 0.4, gate = gate })
	object:layer("idle", "body", "streak", 34, {
		s = 0.36,
		shape = "Box",
		dir = Enum.NormalId.Top,
		spread = newVector2(5, 5),
		sp = 0.16,
		life = 1.6,
		gate = gate,
	})
	floorGlow(object, "idle", 4.6, object.c, 0.45)
	object:cyc(2.6, 1.66, function()
		shock(object, 3.6)
		burst(object, object.feetCF * newCFrame(0, 0.2, 0), {
			{ "smoke", 5, { s = 0.09, spread = newVector2(88, 88), sp = 1.2 } },
			{ "spark", 10, { s = 0.5, spread = newVector2(80, 80), sp = 0.5 } },
		})
	end)
end, { heavy = true })

def("Tester", C(96, 255, 168), C(220, 255, 236), { "shard", 0.3 }, function(object)
	floorSpin(object, "idle", T.sigil, 3.6, object.c, 0, 0.32, 1.3)
	object:flat("idle", { tex = T.ring, size = 3.4, c = object.c, b = 2 }, function(p, p2)
		local remainder = p2 * 0.45 % 1
		return { cf = p.feetCF * newCFrame(0, 0.2 + 5 * remainder, 0), a = sin(math.pi * remainder) * 0.7 }
	end)
	object:raw("base", "body", 16, {
		Texture = "rbxassetid://126829075398082",
		Shape = Enum.ParticleEmitterShape.Box,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(0.3, 1.2),
		Size = NumberSequence.new(0.16),
		Color = ColorSequence.new(object.c),
		LightEmission = 0.6,
		LightInfluence = 0,
		Brightness = 3,
		Transparency = FxKit.seq(0, 0, 0.8, 0.1, 1, 1),
	})
	local ghosts = object:ghosts(3, 0.16, C(255, 60, 90), { a = 1 })
	local box = object:box(Vector3.new(1.9, 0.9, 0.05), C(18, 28, 24), SmoothPlastic, { Transparency = 0.25 })
	local surfaceGui = Instance.new("SurfaceGui")
	local front = Enum.NormalId.Front
	local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
	local canvasSize = newVector2(190, 90)
	surfaceGui.Face = front
	surfaceGui.SizingMode = fixedSize
	surfaceGui.CanvasSize = canvasSize
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 2
	surfaceGui.Parent = box
	local textLabel = Instance.new("TextLabel")
	local udim = UDim2.fromScale(1, 1)
	local code = Enum.Font.Code
	local textColor = C(110, 255, 170)
	textLabel.Size = udim
	textLabel.BackgroundTransparency = 1
	textLabel.Font = code
	textLabel.TextScaled = true
	textLabel.TextColor3 = textColor
	textLabel.Text = "FOUND ONE"
	textLabel.Parent = surfaceGui
	local texts = { "FOUND ONE", "NOT A BUG", "FEATURE?", "RETRY?", "IT WORKED\nYESTERDAY" }
	local v = 0
	local v2 = false
	object:tick(function(object, _)
		local v3 = object.glitch and object:W("idle") > 0.4
		if v3 then
			if random:NextNumber() < 0.5 then
				local product = object.feetCF.RightVector * random:NextNumber(-0.7, 0.7)
				ghosts(product, ({ C(255, 40, 90), C(60, 255, 150), C(70, 120, 255) })[random:NextInteger(1, 3)])
			end
			if not v2 then
				v = v % #texts + 1
				textLabel.Text = texts[v]
				burst(object, object:host("body").CFrame, {
					{ "shard", 10, { s = 0.3, sp = 0.4 } },
					{ "bolt", 2, { s = 0.5 } },
				})
			end
			box.CFrame = newCFrame(
				object.src.cf("Head").Position + newVector3(0, 2.1 + random:NextNumber(-0.05, 0.05), 0)
			)
				* object.feetCF.Rotation
				* newCFrame(random:NextNumber(-0.08, 0.08), 0, 0)
		end
		v2 = v3
		surfaceGui.Enabled = v3 == true
		object:alpha({ box }, if v3 then 1 else 0)
	end)
end)

def("Corrupted", C(186, 58, 255), C(240, 190, 255), { "wisp", 0.32 }, function(object)
	mist(object, "base", "body", 6, 0.2, { c = C(22, 6, 34), shape = "Box", sp = 0.5, b = 0.6 })
	mist(object, "base", "body", 5, 0.16, { shape = "Box", sp = 0.6 })
	for i = 1, 2 do
		object:flat("idle", {
			tex = if i == 1 then T.crack else T.crackglow,
			size = 3,
			c = if i == 1 then C(12, 2, 20) else object.c,
			le = if i == 1 then 0 else 1,
			b = if i == 1 then 1 else 2.6,
		}, function(p, p2)
			local size = (1 - math.exp(-p2 * 0.35)) * 4.2 + 2
			return {
				cf = p.feetCF * newCFrame(0, i * 0.04 + 0.08, 0),
				size = size,
				a = if i == 1 then 0.95 else sin(p2 * 5) * 0.2 + 0.5,
			}
		end)
	end
	mist(object, "idle", "floor", 9, 0.24, { shape = "Box", spread = newVector2(10, 10), sp = 0.8 })
	local ghosts = object:ghosts(2, 0.3, object.c)
	for _, v in ipairs({ 2.14, 2.44 }) do
		object:cyc(3.7, v, function()
			ghosts(object.feetCF.RightVector * random:NextNumber(-0.6, 0.6))
			burst(object, newCFrame(torso(object)), {
				{ "wisp", 5, { s = 0.36, c = C(30, 6, 46), b = 0.7 } },
				{ "spark", 8, { s = 0.5, sp = 0.5 } },
			})
		end)
	end
end, { heavy = true, trail = { "wisp", 0.34 } })

def("SpearMaster", C(255, 204, 92), C(255, 246, 206), { "spark", 0.8 }, function(object)
	local spears = {}
	for i = 1, 4 do
		spears[i] = object:spear(4.8, C(255, 172, 44))
	end
	local parts = {}
	for _, spear in ipairs(spears) do
		for _, part in ipairs(spear.parts) do
			table.insert(parts, part)
		end
	end
	object:tick(function(object, _)
		local result = object:W("idle")
		object:alpha(parts, result)
		if result < 0.01 then return end
		local win2 = win(object.pt, 5.2, 2.7, 3.2, 3.6, 4.6)
		for i, spear in ipairs(spears) do
			local result2 = sm((object.pt - 0.15 * i) / 0.4)
			local ry = i * math.pi / 2 + math.rad(45) + win2 * math.pi * 0.5
			spear.set(
				object.feetCF
					* CFrame.Angles(0, ry, 0)
					* newCFrame(0, 1.5 + 0.9 * win2 - 3.4 * (1 - result2), -2.5)
					* CFrame.Angles(0, 0, 0.14)
					* CFrame.Angles(-1.6907963267948967, 0, 0)
			)
		end
	end)
	object:layer("idle", "floor", "mote", 9, { s = 0.9, shape = "Box", spread = newVector2(8, 8), sp = 0.7 })
	for i = 1, 4 do
		object:cyc(
			100_000,
			i * 0.15 + 0.36,
			function()
				burst(
					object,
					object.feetCF * CFrame.Angles(0, i * math.pi / 2 + math.rad(45), 0) * newCFrame(0, 0.15, -2.5),
					{
						{ "rock", 5, { s = 0.34, spread = newVector2(40, 40), sp = 0.4 } },
						{ "spark", 6, { s = 0.5, sp = 0.4 } },
					}
				)
			end
		)
	end
	object:cyc(5.2, 3.2, function()
		slash(object, {
			cf = object.src.cf("UpperTorso") * CFrame.Angles(0.35, 0, 0.25),
			r = 3.6,
			sweep = 4.6,
			dur = 0.34,
		})
		slash(object, {
			cf = object.src.cf("UpperTorso") * CFrame.Angles(-0.4, 0, -0.5),
			r = 3.2,
			from = 2,
			sweep = 4,
			dur = 0.3,
		})
		shock(object, 4.4)
	end)
end, {
	heavy = true,
	on = {
		swing = function(data)
			slash(data, {
				cf = data.src.cf("UpperTorso")
					* CFrame.Angles(random:NextNumber(-0.5, 0.5), 0, random:NextNumber(-0.6, 0.6)),
				r = 3.6,
				from = random:NextNumber(0, 6),
				sweep = 3.6,
				dur = 0.22,
			})
		end,
	},
})

local function beastModel(): Instance?
	local pets = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Pets")
	if not pets then return nil end
	for _, childName in ipairs({ "Savanna_5", "Forest_4", "Savanna_1", "Meadow_3" }) do
		local pet = pets:FindFirstChild(childName)
		if pet then return pet end
	end
	return nil
end
def("BeastMaster", C(255, 172, 66), C(255, 236, 190), { "wispUp", 0.28 }, function(object)
	object:layer("base", "body", "mote", 6, { s = 0.9, shape = "Box", sp = 0.5 })

	local pet = beastModel()
	local descendants = {}
	local clone
	if pet and not object.low then
		clone = pet:Clone()
		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
				descendant.CastShadow = false
				if descendant.Transparency < 0.95 then
					if descendant:IsA("MeshPart") then descendant.TextureID = "" end
					descendant.Material, descendant.LocalTransparencyModifier = Neon, 1
					local color
					if descendant.Name:find("Eyes") then
						color = white
					elseif descendant.Name:find("_") then
						color = C(255, 190, 90)
					else
						color = C(186, 88, 12)
					end
					local transparency
					if descendant.Name:find("Eyes") then
						transparency = 0
					elseif descendant.Name:find("_") then
						transparency = 0.3
					else
						transparency = 0.68
					end
					descendant.Color = color
					descendant.Transparency = transparency
					table.insert(descendants, descendant)
					table.insert(object.props, descendant)
				end
			elseif
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Light")
				or descendant:IsA("Beam")
				or descendant:IsA("Trail")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("SurfaceAppearance")
				or descendant:IsA("LuaSourceContainer")
			then
				descendant:Destroy()
			end
		end
		local _, size = clone:GetBoundingBox()
		clone:ScaleTo(clone:GetScale() * 3.6 / max(1, size.Y))
		clone.Parent = object.folder
	end
	mist(object, "idle", "floor", 7, 0.2, { shape = "Box", spread = newVector2(14, 14), sp = 0.6 })
	object:tick(function(object, p)
		if not clone then return end
		local result = object:W("idle")
		object:alpha(descendants, result * (sin(p * 2.4) * 0.25 + 0.75))
		if result > 0.01 then
			clone:PivotTo(
				object.feetCF
					* newCFrame(-2.7, sin(p * 2.4) * 0.07 + 0.05, 0.5)
					* CFrame.Angles(0, rad(sin(p * 0.7) * 5 + -8), 0)
			)
		end
	end)
	object:cyc(
		5.2,
		0.5,
		function()
			burst(object, object.feetCF * newCFrame(-2.7, 1.4, 0), {
				{ "wispUp", 6, { s = 0.34 } },
				{ "spark", 8, { s = 0.5, sp = 0.4 } },
			})
		end
	)
	floorGlow(object, "idle", 5, object.c, 0.35)
end)

def("Conqueror", C(255, 186, 70), C(255, 238, 196), { "spark", 0.8 }, function(object)
	local boxes = {
		object:box(Vector3.new(1.7, 1.15, 1.5), white, Enum.Material.Plastic),
		object:box(Vector3.new(1, 0.8, 1.1), white, Enum.Material.Plastic),
		object:box(Vector3.new(0.8, 0.5, 0.8), white, Enum.Material.Plastic),
	}
	local spear = object:spear(8, C(255, 178, 60))
	local strand2 = strand(object, 2, C(214, 40, 48))
	local fn = cloth(strand2, C(222, 34, 46))
	strand2.b.FaceCamera = false
	local attachment0 = strand2.b.Attachment0
	local attachment1 = strand2.b.Attachment1
	local flag = false
	object:tick(function(object, p, _)
		local result = object:W("idle")
		local result2 = sm((object.pt - 0.1) / 0.45)
		if result > 0.01 and not flag then
			flag = true
			object.gc = nil
			local ground, materialVariant = object:ground()
			for i, box in ipairs(boxes) do
				box.Color = ground:Lerp(C(214, 190, 160), if i == 2 then 0.5 else 0.36)
				box.MaterialVariant = materialVariant
			end
			burst(object, object.feetCF * newCFrame(-0.45, 0.2, -0.9), {
				{ "rock", 9, { s = 0.5, spread = newVector2(50, 50), sp = 0.5 } },
				{ "smoke", 4, { s = 0.1, spread = newVector2(80, 80), c = ground:Lerp(white, 0.3) } },
			})
		elseif result <= 0.01 then
			flag = false
		end
		object:alpha(boxes, object:W("seat"))
		object:alpha(spear.parts, result)
		if result <= 0.01 then
			strand2.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
			return
		end
		local cframe = object.feetCF * newCFrame(-0.5, -1.2 + 1.35 * result2, -1.05)
		boxes[1].CFrame, boxes[2].CFrame, boxes[3].CFrame = cframe * CFrame.Angles(0.06, 0.3, -0.05), cframe * newCFrame(-1, -0.25, 0.2) * CFrame.Angles(0.3, 0.8, 0.2), cframe * newCFrame(0.95, -0.35, -0.2) * CFrame.Angles(-0.2, 0.4, 0.5)
		local cframe2 = object.feetCF * newCFrame(1.8, 3.6 - 6 * (1 - result2), 1.5) * CFrame.Angles(0.05, 0, -0.08)
		spear.set(cframe2 * CFrame.Angles(math.rad(90), 0, 0))
		local cframe3 = cframe2 * newCFrame(0, 0.7, 0)
		attachment0.WorldCFrame = CFrame.fromMatrix(cframe3.Position, object.feetCF.RightVector, Vector3.yAxis)
		attachment1.WorldCFrame = CFrame.fromMatrix(
			(cframe3 * newCFrame(3, sin(p * 2.2) * 0.22 + 0.1, sin(p * 1.7) * 0.5)).Position,
			object.feetCF.RightVector,
			Vector3.yAxis
		)
		strand2.b.CurveSize0, strand2.b.CurveSize1 = sin(p * 2.6) * 0.5 + 0.9, sin(p * 2.1 + 1) * 0.6 + 0.9
		fn(p, result, 5)
	end)
	object:layer("base", "body", "mote", 6, { s = 0.9, shape = "Box", sp = 0.6 })
	object:layer("idle", "floor", "spark", 8, {
		s = 0.4,
		shape = "Box",
		spread = newVector2(14, 14),
		sp = 0.15,
		life = 3,
	})
end, { heavy = true })

def("Arsenal", C(255, 204, 104), C(255, 246, 212), { "spark", 0.8 }, function(object)
	local count = if object.low then 4 else 6
	local spears = {}
	local parts = {}
	for i = 1, count do
		spears[i] = object:spear(3.9, ({
			C(255, 176, 50),
			C(90, 190, 255),
			C(255, 92, 70),
			C(180, 110, 255),
			C(96, 230, 150),
			C(255, 176, 50),
		})[i])
		for _, part in ipairs(spears[i].parts) do
			table.insert(parts, part)
		end
	end
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(parts, result)
		if result < 0.01 then return end
		local win2 = win(object.pt, 5.4, 2.4, 2.8, 3.8, 4.5)
		local cframe = newCFrame(torso(object) + Vector3.new(0, 0.3, 0)) * object.feetCF.Rotation
		for i, spear in ipairs(spears) do
			local ratio = (i - (count + 1) / 2) / ((count - 1) / 2)
			local result2 = sm((object.pt - math.abs(ratio) * 0.1 * 3) / 0.5)
			local product = ratio * 1.22 * result2
			spear.set(
				cframe
					* newCFrame(0, sin(p * 1.6 + i) * 0.12, 1.35 - 0.3 * win2)
					* CFrame.Angles(0, 0, -product)
					* CFrame.Angles(0, 0, 0)
					* newCFrame(0, 1.3 + 1.5 * result2 + 0.4 * win2, 0)
					* CFrame.Angles(math.pi / 2 - 0.95 * win2, 0, 0)
			)
		end
	end)
	object:layer("base", "back", "mote", 6, { s = 0.9, shape = "Box", sp = 0.4 })
	object:cyc(5.4, 2.7, function()
		burst(object, newCFrame(torso(object)) * object.feetCF.Rotation * newCFrame(0, 1.6, 1.2), {
			{ "spark", 18, { s = 0.7, sp = 0.6 } },
			{ "streak", 12, { s = 0.6, sp = 0.4 } },
		})
		shock(object, 4)
	end)
end, {
	on = {
		swing = function(data)
			for i = -1, 1, 2 do
				slash(data, {
					cf = data.src.cf("UpperTorso") * CFrame.Angles(i * 0.5, 0, i * 0.4),
					r = 3.4,
					from = i,
					sweep = i * 3,
					dur = 0.2,
				})
			end
		end,
	},
})

def("Sealbreaker", C(255, 140, 62), C(255, 224, 180), { "spark", 0.9 }, function(object)
	local list = ({})
	local boxes = ({})
	for i = 1, 2 do
		list[i] = strand(object, 0.34, object.c, "flow", 3)
		list[i].b.TextureLength, list[i].b.TextureSpeed = 0.8, 0
		boxes[i] = object:box(Vector3.new(1.1, 0.7, 1.1), C(70, 60, 74), Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		})
	end
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(boxes, result)
		local remainder = object.pt % 4.4
		local v
		if remainder > 2.06 and remainder < 3.5 then
			v = 0
		elseif remainder >= 3.5 then
			v = sm((remainder - 3.5) / 0.5)
		else
			v = 1
		end
		local win2 = win(object.pt, 4.4, 0.5, 2, 2.04, 2.08)
		for i, item in ipairs(list) do
			local sign = if i == 1 then 1 else -1
			local cframe = object.feetCF * newCFrame(sign * 3.1, 0.2, 0.7)
			boxes[i].CFrame = cframe * CFrame.Angles(0.1, sign * 0.4, sign * 0.12 + 0.05 * win2 * sin(p * 50))
			item.set(
				cframe.Position + Vector3.new(0, 0.3, 0),
				hand(object, i == 1 and "RightHand" or "LeftHand"),
				result * v,
				-0.7 * (1 - win2),
				-0.4 * (1 - win2)
			)
			item.b.Brightness = 2 + 4 * win2
		end
	end)
	object:cyc(4.4, 2.07, function()
		for i = 1, 2 do
			local sign = if i == 1 then 1 else -1
			burst(
				object,
				newCFrame(
					(
						hand(object, i == 1 and "RightHand" or "LeftHand")
						+ (object.feetCF * newCFrame(sign * 3.1, 0.4, 0.7)).Position
					)
						/ 2
				),
				{
					{ "shard", 10, { s = 0.5, sp = 0.6 } },
					{ "spark", 14, { s = 0.7, sp = 0.8 } },
					{ "spike", 1, { s = 0.14 } },
				}
			)
		end
		shock(object, 5, nil, 0.7)
	end)
	floorSpin(object, "idle", T.sigil, 5, object.c, 0.14, 0.34, 1.5)
	object:layer("base", "body", "mote", 6, { s = 0.9, shape = "Box", sp = 0.6 })
	object:layer("idle", "body", "spark", 10, {
		s = 0.4,
		shape = "Box",
		dir = Enum.NormalId.Top,
		spread = newVector2(10, 10),
		sp = 0.2,
		life = 2,
	})
end, { heavy = true })

def("Titanborn", C(222, 164, 108), C(255, 232, 200), { "rock", 0.5 }, function(object)
	local list = {}
	for ph, v in ipairs({
		{ "RightUpperArm", Vector3.new(0.5, 0.75, 0), Vector3.new(1.5, 0.8, 1.5) },
		{ "LeftUpperArm", Vector3.new(-0.5, 0.75, 0), Vector3.new(1.5, 0.8, 1.5) },
		{ "RightHand", Vector3.new(0, -0.1, 0), Vector3.new(1.25, 0.8, 1.25) },
		{ "LeftHand", Vector3.new(0, -0.1, 0), Vector3.new(1.25, 0.8, 1.25) },
	}) do
		list[ph] = { b = object:box(v[3], white, Enum.Material.Plastic), part = v[1], off = v[2], ph = ph }
	end
	local list2 = {}
	for i, item in ipairs(list) do
		list2[i] = item.b
	end
	local flag = false
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(list2, result)
		if result < 0.01 then
			flag = false
			return
		end
		if not flag then
			flag = true
			object.gc = nil
			local ground, materialVariant = object:ground()
			for _, item in ipairs(list2) do
				item.Color = ground:Lerp(C(224, 180, 134), 0.6)
				item.MaterialVariant = materialVariant
			end
		end
		for i, item in ipairs(list) do
			local alpha = sm((object.pt - 0.12 * i) / 0.6)
			local cframe = object.src.cf(item.part) * newCFrame(item.off)
			item.b.CFrame = (object.feetCF * newCFrame(item.off.X * 5, -0.4, 0)):Lerp(
				cframe * CFrame.Angles(sin(p * 2 + i) * 0.05, 0.2, 0.04),
				alpha
			)
		end
	end)
	object:stones(6, 2.6, 1.1, 0.4, { spin = 0.25 })
	object:layer("base", "feet", "smoke", 1.6, {
		s = 0.08,
		c = C(170, 150, 136),
		spread = newVector2(84, 84),
		sp = 0.4,
	})
	object:cyc(5, 3.06, function()
		local cframe = object.feetCF * newCFrame(-0.9, 0, -0.4)
		FxKit.Crack(object.folder, cframe, { r = 4.2, c = object.c, hold = 1.6 })
		burst(object, cframe * newCFrame(0, 0.2, 0), {
			{ "rock", 14, { s = 0.7, spread = newVector2(56, 56), sp = 0.7 } },
			{ "smoke", 7, { s = 0.14, spread = newVector2(88, 88), sp = 1.4 } },
		}, { c = object:ground():Lerp(C(190, 160, 130), 0.4) })
		shock(object, 6, nil, 0.7)
	end)
end, { heavy = true, trail = { "rock", 0.3 } })

def("OG", C(255, 206, 78), C(255, 244, 198), { "spark", 0.8 }, function(object)
	local boxes = {
		object:box(Vector3.new(3, 0.9, 2), C(255, 196, 52), Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		}),
		object:box(Vector3.new(3, 2.4, 0.5), C(236, 168, 30), Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		}),
		object:box(Vector3.new(0.5, 0.5, 1.7), C(255, 218, 110), Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		}),
		object:box(Vector3.new(0.5, 0.5, 1.7), C(255, 218, 110), Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		}),
	}
	object:tick(function(object, _)
		local result = object:W("idle")
		object:alpha(boxes, result)
		if result < 0.01 then return end
		local result2 = sm(object.pt / 0.45)
		local cframe = object.feetCF * newCFrame(0, -1.4 * (1 - result2), 0)
		boxes[1].CFrame, boxes[2].CFrame, boxes[3].CFrame, boxes[4].CFrame = cframe * newCFrame(0, 0.42, 0.75), cframe * newCFrame(0, 1.9, 1.75) * CFrame.Angles(-0.18, 0, 0), cframe * newCFrame(1.5, 1.1, 0.75), cframe * newCFrame(-1.5, 1.1, 0.75)
	end)
	object:cyc(
		100_000,
		0.42,
		function()
			burst(object, object.feetCF * newCFrame(0, 0.2, 0.7), {
				{ "smoke", 5, { s = 0.1, spread = newVector2(88, 88) } },
				{ "spark", 16, { s = 0.7, sp = 0.5 } },
			})
		end
	)
	object:every(
		"idle",
		1.5,
		1.2,
		function()
			burst(
				object,
				object.feetCF
					* newCFrame(random:NextNumber(-1.6, 1.6), random:NextNumber(0.6, 3), random:NextNumber(0, 1.8)),
				{ { "spike", 1, { s = 0.09, life = 2.4 } } }
			)
		end
	)
end)

def("Unstoppable", C(255, 92, 34), C(255, 214, 140), { "flame", 0.3 }, function(object)
	local function gate(_, p: number)
		local v = p % 3.1 / 3.1
		return sm(v / 0.5) * (1 - sm((v - 0.5) / 0.05))
	end
	object:layer("idle", "chest", "streak", 40, {
		s = 0.36,
		shape = "Sphere",
		surface = true,
		inward = true,
		sp = 0.1,
		life = 1.6,
		gate = gate,
	})
	cracks(object, "idle", 6, object.c, function(p)
		return 0.3 + 0.6 * gate(nil, p)
	end)
	object:cyc(3.1, 1.62, function()
		local product = object.src.cf("Head") * newCFrame(0, -0.25, -0.7) * cframe
		burst(object, product, {
			{ "flame", 16, { s = 0.42, spread = newVector2(16, 16), sp = 2.6 } },
			{ "smoke", 6, { s = 0.12, c = C(40, 26, 30), spread = newVector2(20, 20), sp = 1.2 } },
			{ "spark", 16, { s = 0.7, spread = newVector2(24, 24), sp = 0.7 } },
		})
		shock(object, 5, object.c, 0.6)
		burst(object, object.feetCF * newCFrame(0, 0.2, 0), {
			{ "flame", 12, { s = 0.4, spread = newVector2(86, 86), sp = 1.6 } },
		})
	end)
	object:light("idle", "chest", object.c, 1.6, 10)
end, {
	heavy = true,
	trail = { "flame", 0.42 },
	on = {
		land = function(data, _)
			shock(data, 5, data.c, 0.8)
			FxKit.Crack(data.folder, data.feetCF, { r = 4, c = data.c, hold = 1.4 })
			burst(data, data.feetCF * newCFrame(0, 0.2, 0), {
				{ "flame", 18, { s = 0.5, spread = newVector2(86, 86), sp = 1.8 } },
				{ "smoke", 5, { s = 0.14, c = C(40, 30, 34), spread = newVector2(86, 86) } },
			})
		end,
	},
})

def("Lucky", C(255, 206, 84), C(255, 246, 200), { "spark", 0.8 }, function(object)
	local box = object:box(Vector3.new(0.12, 0.85, 0.85), C(255, 206, 66), Enum.Material.Metal, {
		Shape = Enum.PartType.Cylinder,
		Reflectance = 0.25,
	})
	local count = 0
	object:layer("idle", "LeftHand", "mote", 6, { s = 0.7, sp = 0.4 })
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha({ box }, result)
		if result < 0.01 then return end
		local remainder = object.pt % 2.2
		local clamped = math.clamp((remainder - 0.36) / 1.14, 0, 1)
		local vector = hand(object) + Vector3.new(0, 0.42, 0)
		box.CFrame = newCFrame(vector + newVector3(0, clamped * 14.4 * (1 - clamped), 0))
			* CFrame.Angles(0, p * 0.8, 0)
			* CFrame.Angles(if clamped > 0 and clamped < 1 then clamped * 34 else 0, 0, math.rad(90))
	end)
	object:cyc(
		2.2,
		0.36,
		function()
			burst(object, newCFrame(hand(object) + Vector3.new(0, 0.5, 0)), { { "spark", 6, { s = 0.5, sp = 0.3 } } })
		end
	)
	object:cyc(2.2, 1.5, function()
		count += 1
		if count % 3 == 0 then
			burst(object, newCFrame(object.src.cf("Head").Position + Vector3.new(0, 3, 0)), {
				{
					"shard",
					22,
					{ s = 0.42, c = C(255, 190, 40), l = C(255, 236, 140), sp = 0.3, g = 0.35, life = 1.8 },
				},
				{ "spike", 1, { s = 0.24 } },
				{ "spark", 14, { s = 0.7, sp = 0.4 } },
			}, { size = Vector3.new(4, 0.4, 4), life = 3 })
			shock(object, 4)
		else
			burst(object, newCFrame(hand(object) + Vector3.new(0, 0.45, 0)), {
				{ "spike", 1, { s = 0.1, life = 1.6 } },
				{ "spark", 8, { s = 0.5, sp = 0.4 } },
			})
		end
	end)
	floorGlow(object, "idle", 4.4, object.c, 0.3)
end)

def("Celestial", C(255, 226, 150), C(255, 252, 232), { "mote", 1 }, function(object)
	for i, size in ipairs({ 4.2, 5.4, 6.4 }) do
		object:flat(
			"idle",
			{ tex = T.ring, size = size, c = object.c, b = 1.1 },
			function(p, p2)
				return { cf = newCFrame(mid(p)) * CFrame.Angles(0.2, 0, 0.16), spin = p2 * 0.2 * i, a = 0.24 }
			end
		)
	end
	object:layer("idle", "LeftHand", "mote", 16, { s = 0.9, sp = 0.2 })
	object:layer("idle", "RightHand", "mote", 16, { s = 0.9, sp = 0.2 })
	object:layer("idle", "floor", "mote", 10, { s = 0.9, shape = "Box", spread = newVector2(8, 8), sp = 0.9 })
end, { trail = { "mote", 1.1 } })

def("RoseEmpress", C(236, 40, 84), C(255, 190, 206), { "feather", 0.4 }, function(object)
	local v = {
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookMode = Enum.ParticleFlipbookMode.Random,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
	}
	local function mk(items)
		local clone = table.clone(v)
		for k, item in pairs(items) do
			clone[k] = item
		end
		return clone
	end
	object:raw("idle", "floor", 5, mk({
		Texture = "rbxassetid://112565035125573",
		Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		Speed = NumberRange.new(0.02),
		Lifetime = NumberRange.new(2.6, 3.6),
		Size = FxKit.seq(0, 0, 0.18, 1, 0.3, 0.86, 0.85, 0.9, 1, 0),
		Rotation = NumberRange.new(0, 360),
		Color = ColorSequence.new(object.c),
		LightEmission = 0.1,
		Brightness = 1.6,
		LightInfluence = 0.2,
	}))
	object:raw("idle", "LeftHand", 8, mk({
		Texture = "rbxassetid://124633109708027",
		Speed = NumberRange.new(0.6, 1.6),
		SpreadAngle = newVector2(180, 180),
		Lifetime = NumberRange.new(1.4, 2.4),
		Size = FxKit.seq(0, 0, 0.2, 0.36, 0.9, 0.32, 1, 0),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90),
		Acceleration = Vector3.new(0, -1.6, 0),
		Color = ColorSequence.new(object.c, C(150, 10, 44)),
		LightEmission = 0.1,
		Brightness = 1.8,
		LightInfluence = 0.2,
	}))
	object:raw("idle", "LeftHand", 2.2, mk({
		Texture = "rbxassetid://112565035125573",
		Speed = NumberRange.new(0.01),
		Lifetime = NumberRange.new(1),
		Size = FxKit.seq(0, 0.8, 1, 0.8),
		Color = ColorSequence.new(object.c),
		LightEmission = 0.1,
		Brightness = 2,
		LightInfluence = 0,
		LockedToPart = true,
		ZOffset = 0.5,
		Transparency = FxKit.seq(0, 1, 0.2, 0, 0.8, 0, 1, 1),
	}))
	object:flat(
		"idle",
		{ tex = T.swirl, size = 5, c = C(255, 90, 130), b = 1.1 },
		function(p, p2) return { cf = p.feetCF * newCFrame(0, 0.12, 0), spin = -p2 * 0.7, a = 0.3 } end
	)
	object:every(
		"idle",
		3.6,
		1.6,
		function()
			burst(object, object.feetCF * newCFrame(0, 0.4, 0), {
				{ "wisp", 5, { s = 0.26, spread = newVector2(80, 80), sp = 1.4, c = C(255, 110, 150) } },
			})
		end
	)
end)

def("BlackDahlia", C(150, 40, 96), C(255, 150, 196), { "wisp", 0.3 }, function(object)
	local list = { "LeftHand", "RightHand", "Head", "LowerTorso" }
	local list2 = {}
	for i = 1, 4 do
		list2[i] = strand(object, 0.09, C(255, 120, 170), "fine", 1.8)
		list2[i].b.Texture = ""
	end
	object:tick(function(object, p)
		local result = object:W("idle")
		local remainder = object.pt % 6.4
		local v = if remainder > 4 and remainder < 4.6 then sin(p * 70) * 0.12 else 0
		for i, item in ipairs(list2) do
			if result < 0.01 then
				item.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
			else
				local result2 = object.src.cf(list[i])
				local position = result2.Position
				item.set(
					position,
					newCFrame(torso(object)).Position
						+ object.feetCF:VectorToWorldSpace((newVector3((i - 2.5) * 0.5, 9.5, 0.2))),
					result * 0.55,
					v,
					-v
				)
			end
		end
	end)
	mist(object, "idle", "body", 6, 0.22, { c = C(26, 6, 18), b = 0.7, shape = "Box", sp = 0.5 })
	object:layer("idle", "body", "feather", 3, {
		s = 0.4,
		c = C(30, 8, 20),
		l = C(120, 26, 66),
		c1 = "c",
		shape = "Box",
		sp = 0.8,
	})
	object:cyc(
		6.4,
		4.06,
		function()
			burst(object, newCFrame(torso(object)), {
				{ "wisp", 6, { s = 0.4, c = C(30, 6, 20), b = 0.7 } },
				{ "spark", 8, { s = 0.5, sp = 0.4 } },
			})
		end
	)
	object:flat(
		"idle",
		{ tex = T.crack, size = 4.6, c = C(16, 2, 10), le = 0, b = 1 },
		function(p, _) return { cf = p.feetCF * newCFrame(0, 0.1, 0), a = 0.8 } end
	)
end)

def("Creator", C(255, 88, 190), C(255, 214, 244), { "spark", 0.7 }, function(object)
	local box = object:box(Vector3.new(3, 1.8, 0.04), white, Glass, { Transparency = 1 })
	local surfaceGui = Instance.new("SurfaceGui")
	local front = Enum.NormalId.Front
	local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
	local canvasSize = newVector2(300, 180)
	surfaceGui.Face = front
	surfaceGui.SizingMode = fixedSize
	surfaceGui.CanvasSize = canvasSize
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 2.4
	surfaceGui.Parent = box
	local surfaceGuiClone = surfaceGui:Clone()
	surfaceGuiClone.Face = Enum.NormalId.Back
	local function frame(parent)
		local canvasGroup = Instance.new("CanvasGroup")
		canvasGroup.Size = UDim2.fromScale(1, 1)
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.Parent = parent
		for _, v in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
			for i = 1, 2 do
				local frame2 = Instance.new("Frame")
				local anchorPoint = newVector2(v[1], v[2])
				local udim = UDim2.fromScale(v[1], v[2])
				local udim_2 = if i == 1 then UDim2.fromOffset(46, 8) else UDim2.fromOffset(8, 46)
				frame2.BorderSizePixel = 0
				frame2.BackgroundColor3 = white
				frame2.AnchorPoint = anchorPoint
				frame2.Position = udim
				frame2.Size = udim_2
				frame2.Parent = canvasGroup
			end
		end

		local dot = Instance.new("Frame")
		local udim = UDim2.fromOffset(20, 20)
		local udim_2 = UDim2.fromOffset(24, 24)
		local backgroundColor = C(255, 40, 60)
		dot.Size = udim
		dot.Position = udim_2
		dot.BackgroundColor3 = backgroundColor
		dot.BorderSizePixel = 0
		dot.Name = "Dot"
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		dot.Parent = canvasGroup
		local time = Instance.new("TextLabel")
		local gothamBold = Enum.Font.GothamBold
		local udim_3 = UDim2.fromOffset(120, 24)
		local udim_4 = UDim2.fromOffset(52, 22)
		local left = Enum.TextXAlignment.Left
		time.BackgroundTransparency = 1
		time.Font = gothamBold
		time.TextSize = 22
		time.TextColor3 = white
		time.Size = udim_3
		time.Position = udim_4
		time.TextXAlignment = left
		time.Name = "Time"
		time.Text = "REC"
		time.Parent = canvasGroup
		return canvasGroup
	end
	local canvasGroup = frame(surfaceGui)
	surfaceGuiClone.Parent = box
	local canvasGroup2 = frame(surfaceGuiClone)
	object:tick(function(object, p)
		local result = object:W("idle")
		canvasGroup.GroupTransparency, canvasGroup2.GroupTransparency = 1 - result, 1 - result
		if result < 0.01 then
			box.CFrame = newCFrame(0, -500, 0)
			return
		end
		box.CFrame = newCFrame((hand(object) + hand(object, "RightHand")) / 2 + Vector3.new(0, 0.5, 0))
			* object.src.cf("UpperTorso").Rotation
			* newCFrame(0, 0, -1.1)
		local visible = p % 1 < 0.6
		for _, v in ipairs({ canvasGroup, canvasGroup2 }) do
			v.Dot.Visible = visible
			v.Time.Text = ("REC %02d:%02d"):format(floor(object.pt / 60), (floor(object.pt % 60)))
		end
	end)
	object:layer("idle", "body", "spark", 6, { s = 0.4, shape = "Box", sp = 0.12, life = 2.4 })
	object:every("idle", 4, 1.5, function()
		burst(object, box.CFrame, {
			{ "flash", 1, { s = 0.5, c = white } },
			{ "spike", 1, { s = 0.2 } },
			{ "spark", 12, { s = 0.6, sp = 0.5 } },
		})
	end)
end)

def("Stormcaller", C(96, 176, 255), C(228, 246, 255), { "bolt", 0.42 }, function(object)
	object:layer("base", "body", "bolt", 5, { s = 0.36, shape = "Box" })
	object:layer("base", "body", "spark", 5, { s = 0.3, shape = "Box", sp = 0.2 })
	local function gate(_, p)
		return win(p, 5, 1.2, 1.4, 3, 3.6)
	end
	object:layer("idle", "LeftHand", "bolt", 26, { s = 0.5, gate = gate })
	object:layer("idle", "body", "bolt", 14, { s = 0.6, shape = "Box", gate = gate })
	object:stones(6, 2.2, 1.8, 0.32, { u = gate })
	local column = FxKit.Column(object.folder, Vector3.new(0, -500, 0), Vector3.new(0, -460, 0), {
		c = object.c,
		l = white,
		w = 0,
	})
	local sum = 9
	object:tick(function(p, p2, p3)
		sum += p3
		if sum < 0.34 then
			local position = hand(p)
			column.part.CFrame = newCFrame(position)
			column.a1.WorldPosition = position + newVector3(sin(p2 * 90) * 0.6, 46, cos(p2 * 70) * 0.6)
			column.Set((1 - sum / 0.34) * 2.4 + 0.3, 1)
		elseif column.on then
			column.Set(0, 0)
		end
		column.on = sum < 0.4
	end)
	object:cyc(5, 1.34, function()
		if object.low then return end
		sum = 0
		burst(object, newCFrame(hand(object)), {
			{ "spike", 1, { s = 0.34 } },
			{ "bolt", 5, { s = 0.9 } },
			{ "spark", 20, { s = 0.8 } },
		})
		FxKit.Crack(object.folder, object.feetCF * newCFrame(0, -0.05, 0), { r = 3.4, c = object.c, hold = 1.4 })
		shock(object, 5.4, object.l, 0.7)
	end)
	object:light("idle", "LeftHand", object.c, 2, 12)
end, {
	trail = { "bolt", 0.4 },
	on = {
		land = function(data)
			burst(data, data.feetCF * newCFrame(0, 0.4, 0), {
				{ "bolt", 5, { s = 0.7 } },
				{ "spark", 16, { s = 0.7, spread = newVector2(84, 84) } },
			})
			FxKit.Crack(data.folder, data.feetCF, { r = 2.8, c = data.c, hold = 0.9 })
		end,
		swing = function(data)
			slash(data, {
				cf = data.src.cf("UpperTorso") * CFrame.Angles(random:NextNumber(-0.6, 0.6), 0, 0.4),
				r = 3,
				from = random:NextNumber(0, 6),
			})
			burst(data, newCFrame(torso(data)), { { "bolt", 3, { s = 0.7 } } })
		end,
	},
})

def("Timeless", C(236, 200, 122), C(255, 244, 212), { "mote", 1 }, function(object)
	behind(object, "idle", T.clock, 6.4, object.c, 0, 0.62, 1.7, 1.7, 0.6)
	object:flat(
		"idle",
		{ tex = T.ring, size = 7, c = object.c, b = 1.2 },
		function(p, p2)
			return {
				cf = newCFrame(torso(p)) * p.feetCF.Rotation * newCFrame(0, 0.6, 1.72) * cframe,
				spin = floor(p2) * math.pi / 6,
				a = 0.4,
			}
		end
	)
	local ghosts = object:ghosts(3, 2.6, object.c, { a = 0.6 })
	object:cyc(1, 0.02, function() ghosts() end)
	object:every("move", 0.4, 0, function() ghosts() end)
	object:layer("base", "body", "mote", 7, { s = 0.8, shape = "Box", sp = 0.4 })
	object:layer("idle", "floor", "mote", 16, {
		s = 0.8,
		shape = "Box",
		spread = newVector2(4, 4),
		sp = 1.1,
		set = { Drag = 0 },
	})
end)

def("Limitless", C(126, 132, 255), C(230, 234, 255), { "mote", 1 }, function(object)
	local ghosts = object:ghosts(4, 1.5, C(130, 140, 255), { a = 0.75 })
	object:every("idle", 0.34, 0, function()
		ghosts(nil, Color3.fromHSV(sin(object.t * 0.5) * 0.09 + 0.68, 0.5, 1))
	end)
	object:every("move", 0.2, 0, function() ghosts() end)
	for i = 0, 1 do
		object:flat(
			"idle",
			{ tex = T.ring, size = i + 5.4, c = if i == 0 then object.c else C(196, 140, 255), b = 1.5 },
			function(p, spin)
				return {
					cf = newCFrame(mid(p))
						* CFrame.Angles(0, spin * (0.7 - i * 1.3) + i * 1.6, 0)
						* CFrame.Angles(i * 0.35 + 0.5, 0, 0),
					spin = spin,
					a = 0.42,
				}
			end
		)
	end
	object:layer("idle", "body", "streak", 12, {
		s = 0.3,
		shape = "Sphere",
		surface = true,
		inward = true,
		sp = 0.06,
		life = 3,
	})
end, { trail = { "mote", 1.1 } })

def("TheChosen", C(226, 234, 255), white, { "feather", 0.6 }, function(object)
	local column = FxKit.Column(object.folder, Vector3.new(0, -500, 0), Vector3.new(0, -460, 0), {
		c = C(206, 220, 255),
		l = white,
		w = 0,
		b = 0.7,
	})
	object:tick(function(object, p)
		local result = object:W("idle")
		if result < 0.01 then
			if column.on then
				column.on = false
				column.Set(0, 0)
			end
			return
		end
		column.on = true
		local position = object.feetCF.Position
		column.part.CFrame = newCFrame(position - Vector3.new(0, 0.3, 0))
		column.a1.WorldPosition = position + Vector3.new(0, 34, 0)
		column.Set(sin(p * 1.3) * 0.2 + 3.4, 0.5 * result, 1.6)
	end)
	floorGlow(object, "idle", 6.4, C(214, 226, 255), 0.55)
	object:layer("idle", "over", "feather", 3.2, { s = 0.6, shape = "Box", sp = 0.7, spread = newVector2(80, 80) })
	object:layer("idle", "floor", "mote", 14, {
		s = 1,
		shape = "Box",
		spread = newVector2(4, 4),
		sp = 1.2,
		set = { Drag = 0 },
	})
	object:flat("idle", { tex = T.ring, size = 2.4, c = white, b = 2.4 }, function(p, p2)
		local result = p.src.cf("Head")
		return {
			cf = newCFrame(result.Position + Vector3.new(0, 1.15, 0)) * p.feetCF.Rotation * CFrame.Angles(0.24, 0, 0),
			spin = p2 * 0.6,
			a = 0.85,
		}
	end)
end)

def("Developer", C(72, 255, 176), C(214, 255, 238), { "shard", 0.3 }, function(object)
	local list = {
		"local spear = Spear.new()",
		"spear:Throw(math.huge)",
		"if egg.Rarity == COSMIC then",
		"  scream()",
		"end",
		"-- TODO: sleep",
		"world:Break(1, 16)",
		"assert(luck > 0)",
		"return magic",
	}
	local list2 = {}
	for i = 1, if object.low then 1 else 3 do
		local b = object:box(Vector3.new(2.1, 1.3, 0.04), C(6, 26, 22), SmoothPlastic, { Transparency = 0.45 })
		local surfaceGui = Instance.new("SurfaceGui")
		local back = Enum.NormalId.Back
		local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
		local canvasSize = newVector2(260, 160)
		surfaceGui.Face = back
		surfaceGui.SizingMode = fixedSize
		surfaceGui.CanvasSize = canvasSize
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 2.2
		surfaceGui.Parent = b
		local textLabel = Instance.new("TextLabel")
		local udim = UDim2.new(1, -20, 1, -16)
		local udim_2 = UDim2.fromOffset(10, 8)
		local code = Enum.Font.Code
		local textColor = C(120, 255, 196)
		local left, bottom = Enum.TextXAlignment.Left, Enum.TextYAlignment.Bottom
		textLabel.Size = udim
		textLabel.Position = udim_2
		textLabel.BackgroundTransparency = 1
		textLabel.Font = code
		textLabel.TextSize = 15
		textLabel.TextColor3 = textColor
		textLabel.TextXAlignment = left
		textLabel.TextYAlignment = bottom
		textLabel.Text = ""
		textLabel.Parent = surfaceGui
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color, uiStroke.Thickness, uiStroke.ApplyStrokeMode = C(72, 255, 176), 3, Enum.ApplyStrokeMode.Border
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundTransparency = 1
		uiStroke.Parent = frame
		frame.Parent = surfaceGui
		local surfaceGuiClone = surfaceGui:Clone()
		surfaceGuiClone.Face = Enum.NormalId.Front
		surfaceGuiClone.Parent = b
		list2[i] = {
			b = b,
			t = textLabel,
			t2 = surfaceGuiClone:FindFirstChildOfClass("TextLabel"),
			g = surfaceGui,
			g2 = surfaceGuiClone,
			n = i * 2,
			c = 0,
			at = 0,
			lines = {},
		}
	end
	object:tick(function(object, p, amount)
		local result = object:W("idle")
		for i, item in ipairs(list2) do
			item.g.Enabled, item.g2.Enabled = result > 0.5, result > 0.5
			object:alpha({ item.b }, result)
			if result < 0.01 then
				continue
			end
			local difference = i - (#list2 + 1) / 2
			item.b.CFrame = newCFrame(torso(object) + newVector3(0, sin(p * 1.5 + i) * 0.06 + 0.7, 0))
				* object.feetCF.Rotation
				* CFrame.Angles(0, -difference * 0.78, 0)
				* newCFrame(0, 0, -2.7)
				* CFrame.Angles(-0.1, 0, 0)
			item.at -= amount
			if item.at <= 0 then
				item.at = 0.045
				local line = list[item.n % #list + 1]
				item.c += 1
				if item.c > #line + 6 then
					item.c = 0
					table.insert(item.lines, line)
					if #item.lines > 6 then table.remove(item.lines, 1) end
					item.n += 1
					line = ""
				end
				local text = table.concat(item.lines, "\n") .. "\n" .. line:sub(1, item.c) .. "_"
				local t, t2 = item.t, item.t2
				t.Text = text
				t2.Text = text
			end
		end
	end)
	object:layer("idle", "LeftHand", "spark", 9, { s = 0.26, sp = 0.2 })
	object:layer("idle", "RightHand", "spark", 9, { s = 0.26, sp = 0.2 })
	object:flat(
		"idle",
		{ tex = T.sigil, size = 3.6, c = object.c, b = 1.3 },
		function(p, p2)
			return { cf = p.feetCF * newCFrame(0, 0.15, 0), spin = floor(p2 * 4) * math.pi / 24, a = 0.4 }
		end
	)
end)

def("VoidSovereign", C(150, 84, 255), C(224, 200, 255), { "wisp", 0.36 }, function(object)
	local result = C(20, 16, 30)
	local list = {
		{ Vector3.new(3, 0.8, 2.6), newCFrame(0, 0, 0) },
		{ Vector3.new(3, 2.2, 0.6), newCFrame(0, 1.2, 1.3) * CFrame.Angles(0.08, 0, 0) },
		{ Vector3.new(0.6, 0.9, 2.4), newCFrame(1.5, 0.8, 0) },
		{ Vector3.new(0.6, 0.9, 2.4), newCFrame(-1.5, 0.8, 0) },
		{ Vector3.new(0.6, 5, 0.6), newCFrame(1.75, 2.3, 1.4) * CFrame.Angles(0.08, 0, -0.1) },
		{ Vector3.new(0.6, 5, 0.6), newCFrame(-1.75, 2.3, 1.4) * CFrame.Angles(0.08, 0, 0.1) },
	}
	local boxes = {}
	local boxes2 = ({})
	for i, item in ipairs(list) do
		boxes[i] = object:box(item[1], result, Enum.Material.Plastic, {
			MaterialVariant = "EnvStud",
		})
	end
	for i = 1, 4 do
		boxes2[i] = object:box(
			if i <= 2 then Vector3.new(0.1, 0.12, 2.5) else Vector3.new(0.12, 4.2, 0.08),
			object.c,
			Neon
		)
	end
	local ball = object:ball(3.1, black, Neon)
	ball.Color = Color3.new(0, 0, 0)

	local v
	object:tick(function(object, _)
		local result = object:W("idle")
		local result2 = object:W("seat")
		object:alpha(boxes, result2)
		object:alpha(boxes2, result2)
		if result < 0.01 then
			object:alpha({ ball }, 0)
			return
		end
		local result3 = sm(object.pt / 0.8)
		local dy = object.src.cf("LowerTorso").Position.Y - object.feetCF.Position.Y
		local cframe = object.feetCF * newCFrame(0, dy - 0.95 - 3.4 * (1 - result3), 0.55)
		for i, item in ipairs(list) do
			boxes[i].CFrame = cframe * item[2]
		end
		boxes2[1].CFrame, boxes2[2].CFrame = cframe * newCFrame(1.5, 1.28, 0), cframe * newCFrame(-1.5, 1.28, 0)
		boxes2[3].CFrame, boxes2[4].CFrame = cframe * newCFrame(1.75, 2.3, 1.08) * CFrame.Angles(0.08, 0, -0.1), cframe * newCFrame(-1.75, 2.3, 1.08) * CFrame.Angles(0.08, 0, 0.1)
		local product = object.feetCF * newVector3(0, dy + 3.05, 0.55)
		local scene = object.src.scene
			or object.src.player ~= nil and object.src.player == game:GetService("Players").LocalPlayer
		local v2 = if scene then -object.feetCF.LookVector * 20 else product - workspace.CurrentCamera.CFrame.Position
		v2 = newVector3(v2.X, 0, v2.Z)
		v = v or -object.feetCF.LookVector
		if v2.Magnitude > 1 then
			v = v:Lerp(v2.Unit, 0.14)
			v = if v.Magnitude > 0.15 then v.Unit else object.feetCF.RightVector
		end
		ball.CFrame = newCFrame(product + v * 2.1)
		object:alpha({ ball }, result * object:Veil(ball.Position, 2.2))
	end)
	for i, v2 in ipairs({ { T.ring, 5.2, 2.4 }, { T.swirl, 8.4, 1.6 } }) do
		object:flat(
			"idle",
			{ tex = v2[1], size = v2[2], c = if i == 1 then object.l else object.c, b = v2[3] },
			function(p, p2)
				return {
					cf = CFrame.lookAt(ball.Position, ball.Position - (v or -p.feetCF.LookVector))
						* newCFrame(0, 0, 0.2 * i)
						* cframe
						* CFrame.Angles(0.1, 0, 0),
					spin = p2 * (i == 1 and 0.4 or 1.1),
					a = 0.85,
				}
			end
		)
	end
	mist(object, "idle", "floor", 9, 0.32, {
		c = C(26, 10, 46),
		b = 0.7,
		shape = "Box",
		spread = newVector2(20, 20),
		sp = 0.7,
	})
	mist(object, "base", "body", 5, 0.2, { shape = "Box", sp = 0.5 })
	object:stones(7, 3.4, 2.6, 0.45, { spin = 0.35, c = object.c })
	object:light("idle", "over", object.c, 1.4, 12)
end, { heavy = true, tag = 0.9, trail = { "wisp", 0.36 } })

def("Lightbearer", C(255, 206, 108), C(255, 246, 214), { "mote", 1 }, function(object)
	behind(object, "idle", T.rays, 6.4, nil, 0.12, 0.42, 1.5, 1.5, 0.9)
	behind(object, "idle", T.ring, 3.7, C(255, 236, 178), -0.2, 0.6, 1.9, 1.45, 0.9)
	local ball = object:ball(0.62, C(255, 240, 196), Neon)
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha({ ball }, result)
		if result < 0.01 then return end
		ball.CFrame = newCFrame(object.src.cf("UpperTorso").Position)
			* object.feetCF.Rotation
			* newCFrame(sin(p * 0.9) * 0.12 + -1.9, sin(p * 1.6) * 0.14 + 1.55, 0.15)
	end)
	object:layer("base", "body", "mote", 8, { s = 0.85, shape = "Box", sp = 0.5, spread = newVector2(20, 20) })
	floorGlow(object, "idle", 6.5, nil, 0.4)
	object:light("idle", "over", object.c, 1.3, 11)
end, { trail = { "mote", 1 } })
def("Shadowbound", C(84, 128, 255), C(176, 214, 255), { "wisp", 0.32 }, function(object)
	mist(object, "idle", "floor", 11, 0.34, {
		c = C(10, 14, 34),
		b = 0.7,
		shape = "Box",
		spread = newVector2(24, 24),
		sp = 0.8,
	})
	mist(object, "base", "body", 4, 0.17, { c = C(30, 48, 120), shape = "Box", sp = 0.5 })
	object:flat(
		"idle",
		{ tex = T.ring, size = 2.1, c = C(168, 236, 255), b = 2.6 },
		function(p, p2)
			return {
				cf = newCFrame(p.src.cf("Head").Position)
					* p.feetCF.Rotation
					* newCFrame(0, sin(p2 * 1.5) * 0.06 + 1.35, 0.05)
					* CFrame.Angles(0.12, 0, 0.08),
				spin = p2 * 0.5,
				a = 0.9,
			}
		end
	)
	floorSpin(object, "idle", T.swirl, 7, C(40, 66, 170), 0.4, 0.5, 1.2)
	cracks(object, "idle", 5, C(96, 150, 255), function(x) return sin(x * 1.9) * 0.2 + 0.4 end)
	object:layer("idle", "body", "mote", 5, { s = 0.7, shape = "Box", c = C(150, 210, 255) })
end, { trail = { "wisp", 0.3 } })
def("Watcher", C(255, 178, 70), C(255, 236, 186), { "shard", 0.35 }, function(object)
	behind(object, "idle", T.glow, 9, C(98, 46, 190), 0, 0.5, 1, 1.7, 0.8)
	behind(object, "idle", T.mandala, 6.6, C(176, 104, 255), 0.1, 0.42, 1.5, 1.6, 0.8)
	object:flat(
		"idle",
		{ tex = "rbxassetid://78735097559927", size = 3.4, c = white, le = 0.25, b = 1.8 },
		function(p, p2)
			local win2 = win(p2, 5.2, 0, 0.12, 4.9, 5.1)
			return {
				cf = newCFrame(p.src.cf("UpperTorso").Position)
					* p.feetCF.Rotation
					* newCFrame(0, 2.75, 1.5)
					* CFrame.Angles(math.rad(90), 0, 0),
				a = 0.92 * win2,
			}
		end
	)
	object:stones(6, 3.1, 2.4, 0.4, { spin = -0.3, c = object.c })
	cracks(object, "idle", 6, object.c, function(x) return sin(x * 1.3) * 0.25 + 0.5 end)
	mist(object, "base", "body", 4, 0.17, { c = C(120, 66, 220), shape = "Box", sp = 0.5 })
	object:light("idle", "over", object.c, 1.3, 12)
end, { heavy = true, trail = { "spark", 0.8 } })

local function blackSun(object, p, flag)
	local ball = object:ball(1.5 * p, C(16, 9, 28), SmoothPlastic)
	local cframe2 = newCFrame()
	object:tick(function(object, p2)
		local result = object:W("idle")
		object:alpha({ ball }, result)
		local position = object.src.cf("UpperTorso").Position
			+ newVector3(0, (flag and 2.3 or 1.9) + sin(p2 * 1.2) * 0.1, 0)
			- object.feetCF.LookVector * 1.5
		local lookVector = object.feetCF.LookVector
		if not object.src.preview and (workspace.CurrentCamera.CFrame.Position - position):Dot(lookVector) < 0 then
			lookVector = -lookVector
		end
		cframe2 = CFrame.lookAt(position, position + lookVector)
		object:alpha({ ball }, result * object:Veil(position, 1.6 * p))
		if result < 0.01 then return end
		ball.CFrame = cframe2
	end)
	local function ring(tex, p2, p3, p4, p5, p6, z)
		object:flat(
			"idle",
			{ tex = tex, size = p2 * p, c = p3, b = p4 },
			function(_, p)
				return { cf = cframe2 * newCFrame(0, 0, z) * cframe, spin = p * p5, a = p6 }
			end
		)
	end
	ring(T.ring, 2.25, C(255, 186, 84), 3, 0.3, 0.95, -0.3)
	ring(T.rays, 4.6, C(255, 178, 80), 1.7, 0.14, 0.6, 0.35)
	if flag then
		ring(T.ring, 3.5, C(158, 84, 255), 2, -0.5, 0.6, 0.4)
		ring(T.swirl, 5.2, C(130, 60, 230), 1.3, -0.35, 0.45, 0.5)
	end
end
def("EclipseMaster", C(255, 186, 84), C(255, 236, 190), { "spark", 0.8 }, function(object)
	blackSun(object, 0.85)
	object:layer("idle", "body", "mote", 5, { s = 0.7, shape = "Box", c = C(255, 204, 120) })
	floorGlow(object, "idle", 5.4, C(150, 80, 240), 0.4)
end, { trail = { "mote", 0.9 } })
def("EclipseLord", C(255, 180, 76), C(255, 238, 196), { "shard", 0.35 }, function(object)
	blackSun(object, 1.05, true)
	object:stones(5, 3.1, 2.4, 0.38, { spin = 0.3, c = C(255, 196, 110) })
	mist(object, "base", "body", 4, 0.17, { c = C(130, 66, 230), shape = "Box", sp = 0.5 })
	floorGlow(object, "idle", 6.4, C(150, 80, 240), 0.45)
	object:light("idle", "over", object.c, 1.2, 11)
end, { trail = { "spark", 0.8 } })
def("BlackSun", C(255, 176, 70), C(255, 240, 200), { "shard", 0.4 }, function(object)
	blackSun(object, 1.35, true)
	floorSpin(object, "idle", T.sigil, 7.4, C(255, 180, 84), 0.25, 0.55, 1.7)
	floorGlow(object, "idle", 9, C(150, 76, 255), 0.45)
	object:stones(8, 3.5, 2.9, 0.42, { spin = -0.3, c = C(255, 200, 116) })
	object:layer("base", "body", "mote", 8, { s = 0.85, shape = "Box", sp = 0.5, c = C(255, 206, 130) })
	mist(object, "base", "body", 5, 0.2, { c = C(120, 56, 226), shape = "Box", sp = 0.5 })
	object:cyc(4.6, 1.6, function()
		shock(object, 7, C(255, 196, 104), 0.6)
		burst(object, newCFrame(torso(object)), {
			{ "spark", 12, { s = 0.9, spread = newVector2(180, 180) } },
			{ "shard", 7, { s = 0.5, spread = newVector2(180, 180) } },
		})
	end)
	object:light("idle", "over", object.c, 1.5, 13)
end, { heavy = true, tag = 0.9, trail = { "spark", 0.9 } })
def("Eternal", C(255, 140, 222), C(255, 240, 208), { "feather", 0.5 }, function(object)
	behind(object, "idle", T.galaxy, 8.6, C(196, 130, 255), 0.16, 0.8, 1.6, 1.9, 1.1)
	behind(object, "idle", T.rays, 10, C(255, 196, 120), -0.07, 0.34, 1.4, 2.1, 1.1)
	behind(object, "idle", T.ring, 6.2, C(255, 226, 170), 0.25, 0.75, 2, 1.8, 1.1)
	floorSpin(object, "idle", T.sigil, 8, C(255, 170, 232), 0.3, 0.6, 1.8)
	floorGlow(object, "idle", 10, C(180, 90, 255), 0.45)
	object:stones(9, 3.6, 3, 0.42, { spin = 0.32, c = C(255, 214, 140) })
	object:layer("base", "body", "mote", 10, { s = 0.9, shape = "Box", sp = 0.6, c = C(255, 214, 150) })
	mist(object, "base", "body", 5, 0.2, { c = C(190, 90, 255), shape = "Box", sp = 0.5 })
	object:cyc(4.2, 1.4, function()
		shock(object, 7, C(255, 206, 236), 0.6)
		burst(object, newCFrame(torso(object)), {
			{ "feather", 7, { s = 0.5, spread = newVector2(180, 180), sp = 0.7 } },
			{ "spark", 10, { s = 0.8, spread = newVector2(180, 180) } },
		})
	end)
	object:light("idle", "over", object.c, 1.6, 13)
end, { heavy = true, tag = 0.9, trail = { "feather", 0.5 } })

local function wing(object, c, l, p, p2, value: number?)
	local list = {}
	for i = 1, p * 2 do
		list[i] = strand(object, 0.62, if i % 2 == 0 then c else l, "blade", 2.2)
	end
	object:tick(function(object, p3)
		local result = object:W("idle")
		local v = sin(p3 * 1.5) * 0.12
		for i, item in ipairs(list) do
			if result < 0.01 then
				item.set(Vector3.new(0, -500, 0), Vector3.new(0, -499, 0), 0)
			else
				local sign = if i <= p then 1 else -1
				local ratio = (i - 1) % p / (p - 1)
				local result2 = sm((object.pt - 0.2) / 0.9)
				local angle = (0.95 - 1.55 * ratio) * result2 + v * (1 - 0.5 * ratio) - 0.5 * (1 - result2)
				local product = p2 * (1 - 0.42 * ratio) * (0.5 + 0.5 * result2)
				local cframe = object.src.cf("UpperTorso") * newCFrame(sign * 0.35, value or 0.4, 0.62)
				local product2 = cframe
					* newVector3(cos(angle) * product * sign, sin(angle) * product, 0.9 + 0.5 * ratio)
				item.set(cframe.Position, product2, result * (0.9 - 0.25 * ratio), sign * 0.8 * (1 - ratio), sign * 0.5)
				item.b.Width0, item.b.Width1 = 0.22, 0.74 - 0.2 * ratio
			end
		end
	end)
end
def("Blessed", C(255, 214, 120), C(255, 252, 230), { "feather", 0.6 }, function(object)
	wing(object, object.c, object.l, if object.low then 4 else 6, 3.6)
	object:layer("idle", "back", "feather", 3, { s = 0.55, shape = "Box", sp = 0.7 })
	object:layer("idle", "floor", "mote", 12, {
		s = 1,
		shape = "Box",
		spread = newVector2(4, 4),
		sp = 1,
		set = { Drag = 0 },
	})
	object:flat(
		"idle",
		{ tex = T.rays, size = 6.4, c = object.c, b = 1.2 },
		function(p, p2)
			return {
				cf = newCFrame(torso(p)) * p.feetCF.Rotation * newCFrame(0, 1, 1.4) * cframe,
				spin = p2 * 0.12,
				a = 0.34,
			}
		end
	)
	floorGlow(object, "idle", 5.4, object.c, 0.45)
end, {
	on = {
		jump = function(data)
			burst(data, newCFrame(torso(data)), {
				{ "feather", 14, { s = 0.7, sp = 2 } },
				{ "spark", 12, { s = 0.7 } },
			})
			shock(data, 5)
		end,
	},
})

def("Perfectionist", C(206, 224, 255), white, { "shard", 0.4 }, function(object)
	local count = if object.low then 4 else 6
	local list = {}
	local parts = {}
	for i = 1, count do
		list[i] = crystal(object, 1.7, 0.6, Color3.fromHSV(i * 0.05 / count + 0.55, 0.3, 1))
		for _, part in ipairs(list[i].parts) do
			table.insert(parts, part)
		end
	end
	local list2 = {}
	for i = 1, count do
		list2[i] = { random:NextNumber(-0.5, 0.5), random:NextNumber(-0.6, 0.6), random:NextNumber(-0.7, 0.7) }
	end
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(parts, result)
		if result < 0.01 then return end
		local remainder = object.pt % 5
		local v = if remainder < 3.42 then sm(remainder / 1.4) else 1 - sm((remainder - 3.42) / 0.12)
		for i, item in ipairs(list) do
			local sum = i / count * 2 * math.pi + 0.25 * p * (1 - v)
			item.set(
				newCFrame(object.feetCF.Position + newVector3(0, 2.1 + list2[i][2] * v, 0))
					* CFrame.Angles(0, sum + list2[i][1] * v, 0)
					* newCFrame(0, 0, -2.6)
					* CFrame.Angles(list2[i][3] * v, math.pi / 2 + p * 0.6 * v, list2[i][1] * v)
			)
		end
	end)
	object:cyc(5, 3.52, function()
		for i = 1, count do
			burst(
				object,
				newCFrame(object.feetCF.Position + Vector3.new(0, 2.1, 0))
					* CFrame.Angles(0, i / count * 2 * math.pi, 0)
					* newCFrame(0, 0, -2.5),
				{ { "spike", 1, { s = 0.1, life = 1.8 } } }
			)
		end
		FxKit.Shock(object.folder, newCFrame(object.feetCF.Position + Vector3.new(0, 2.1, 0)), {
			r0 = 2.3,
			r = 3.6,
			dur = 0.5,
			c = white,
			a = 0.9,
			b = 2.4,
		})
	end)
	object:layer("idle", "body", "spark", 7, { s = 0.34, shape = "Box", sp = 0.05, life = 3 })
	floorSpin(object, "idle", T.sigil, 5, object.c, 0, 0.4, 1.4)
end)

def("Godlike", C(206, 130, 255), C(255, 226, 255), { "wisp", 0.36 }, function(object)
	object:stones(12, 2.9, 3.4, 0.5, { spin = 0.5, c = C(200, 140, 255) })
	object:flat(
		"idle",
		{ tex = T.swirl, size = 7.4, c = C(120, 150, 255), b = 1.7 },
		function(p, p2) return { cf = p.feetCF * newCFrame(0, 0.5, 0), spin = p2 * 0.9, a = 0.6 } end
	)
	object:flat(
		"idle",
		{ tex = T.swirl, size = 5, c = C(255, 140, 230), b = 1.7 },
		function(p, p2)
			return { cf = p.feetCF * newCFrame(0, 0.75, 0), spin = p2 * 1.5 + 1, a = 0.6 }
		end
	)
	for i = 0, 1 do
		object:flat(
			"idle",
			{ tex = T.ring, size = i + 6.6, c = object.l, b = 1.4 },
			function(p, p2)
				return {
					cf = newCFrame(mid(p)) * CFrame.Angles(0.16, 0, 0.5 - i),
					spin = p2 * (0.5 - i),
					a = 0.34,
					c = Color3.fromHSV((p2 * 0.06 + i * 0.4) % 1, 0.4, 1),
				}
			end
		)
	end
	object:layer("idle", "floor", "streak", 20, {
		s = 0.4,
		shape = "Box",
		dir = Enum.NormalId.Top,
		spread = newVector2(3, 3),
		sp = 0.1,
		life = 3,
	})
	object:layer("idle", "body", "mote", 14, { s = 1.1, shape = "Box", sp = 0.7 })
	object:light("idle", "floor", object.c, 1.6, 12)
end, { heavy = true })

def("Champion", C(255, 204, 72), C(255, 250, 216), { "spark", 1 }, function(object)
	local titleProps = ({})
	local cframe2 = newCFrame()

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local vipThrone = assets and assets:FindFirstChild("VipThrone")
	local crown = vipThrone and vipThrone:FindFirstChild("Crown")
	if crown then
		local titleProp = crown:Clone()
		local color = C(246, 178, 48)
		titleProp.Name = "TitleProp"
		titleProp.LocalTransparencyModifier = 1
		titleProp.Archivable = false
		titleProp.TextureID = ""
		titleProp.Color = color
		task.spawn(function()
			for i = 1, 6 do
				local isSuccess = false
				local decal = Instance.new("Decal")
				decal.Texture = "rbxassetid://88372637386903"
				pcall(function()
					game:GetService("ContentProvider"):PreloadAsync({
						decal,
					}, function(_, assetFetchStatus)
						isSuccess = assetFetchStatus == Enum.AssetFetchStatus.Success
					end)
				end)
				if isSuccess then
					if titleProp.Parent then
						titleProp.TextureID, titleProp.Color = "rbxassetid://88372637386903", Color3.new(1, 1, 1)
					end
					return
				end
				task.wait(i * 5)
			end
		end)
		titleProp.Size *= 1.04
		titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), object.folder
		table.insert(object.props, titleProp)
		cframe2 = newCFrame((crown:GetAttribute("C") or newVector3()) * 1.04)
		titleProps[1] = titleProp
	end

	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(titleProps, result)
		if result < 0.01 or not titleProps[1] then return end
		titleProps[1].CFrame = newCFrame(object.src.cf("Head").Position + newVector3(0, sin(p * 1.8) * 0.1 + 1.5, 0))
			* CFrame.Angles(sin(p * 1.1) * 0.1, p * 0.7, 0.08)
			* cframe2
	end)
	local list = { C(255, 80, 110), C(80, 180, 255), C(255, 220, 80), C(130, 255, 150), C(220, 130, 255) }
	object:cyc(5.6, 0.62, function()
		for i, item in ipairs(list) do
			burst(
				object,
				object.feetCF
					* CFrame.Angles(0, i / 5 * 2 * math.pi, 0)
					* newCFrame(0, 0.3, -2.2)
					* CFrame.Angles(-0.2, 0, 0),
				{
					{
						"shard",
						8,
						{
							s = 0.42,
							c = item,
							l = item,
							c1 = "c",
							spread = newVector2(16, 16),
							sp = 1,
							g = 0.5,
							life = 2,
						},
					},
				},
				{ life = 3 }
			)
		end
		shock(object, 6, object.l, 0.8)
	end)
	object:layer("idle", "over", "shard", 5, { s = 0.3, c = object.c, sp = 0.1, g = 0.12, life = 2.4 })
	object:flat(
		"idle",
		{ tex = T.rays, size = 7.4, c = object.c, b = 1.3 },
		function(p, p2)
			return {
				cf = newCFrame(torso(p)) * p.feetCF.Rotation * newCFrame(0, 1, 1.6) * cframe,
				spin = p2 * 0.22,
				a = 0.42,
			}
		end
	)
	floorGlow(object, "idle", 6, object.c, 0.5)
end, { tag = 1.5 })

def("Worldeater", C(126, 96, 255), C(230, 216, 255), { "wisp", 0.4 }, function(object)
	local function fn(_, p)
		return win(p, 6.4, 2.2, 3.1, 4.4, 5.2)
	end
	local ball = object:ball(1, black, Neon)
	ball.Color = Color3.new(0, 0, 0)
	local position = newVector3()
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha({ ball }, result)
		if result < 0.01 then return end
		local result2 = fn(nil, object.pt)
		position = newCFrame(torso(object))
			* object.feetCF.Rotation
			* newVector3(0, 0.1 + 3.6 * result2, -1.5 + 1.7 * result2)
		local product = (0.95 + 1.5 * result2) * (sin(p * 9) * 0.05 + 1)
		ball.Size = newVector3(product, product, product)
		ball.CFrame = newCFrame(position)
	end)
	local function sz(p)
		return 0.95 + 1.5 * fn(nil, p.pt)
	end
	object:flat("idle", { tex = T.ring, size = 2, c = object.l, b = 3 }, function(p, spin)
		local result = sz(p)
		return {
			cf = newCFrame(position) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, 0, 0),
			size = result * 1.75,
			spin = spin,
			a = 0.9,
		}
	end)
	object:flat("idle", { tex = T.swirl, size = 4, c = object.c, b = 2.2 }, function(p, p2)
		local result = sz(p)
		return {
			cf = newCFrame(position) * CFrame.Angles(0.36, 0, 0.22),
			size = result * 4.2,
			spin = p2 * 2.6,
			a = 0.9,
		}
	end)
	object:stones(14, 3.6, 4, 0.5, { spin = 0.9, c = object.c, pull = fn })
	object:layer("idle", "over", "streak", 30, {
		s = 0.42,
		shape = "Sphere",
		surface = true,
		inward = true,
		sp = 0.12,
		life = 2,
		gate = fn,
	})
	mist(object, "base", "body", 6, 0.22, { shape = "Box", sp = 0.5 })
	cracks(object, "idle", 7, object.c, function(p)
		return 0.3 + 0.5 * fn(nil, p)
	end)
	object:cyc(6.4, 4.6, function()
		FxKit.Shock(object.folder, newCFrame(position), { r0 = 1, r = 8, dur = 0.6, c = object.l, a = 0.8, b = 2.6 })
		burst(object, newCFrame(position), { { "wisp", 10, { s = 0.6, sp = 1.6 } }, { "spark", 22, { s = 0.9 } } })
	end)
	object:light("idle", "over", object.c, 1.8, 14)
end, { heavy = true, tag = function(p) return 2.6 * win(p.pt, 6.4, 1.9, 3.1, 4.4, 5.4) end, trail = { "wisp", 0.4 } })

local function throneY(pt): number
	return sin(pt * 2 * math.pi / 5.2) * 0.12 + 1.62
end
def("Owner", C(226, 24, 56), C(255, 176, 150), { "flame", 0.5 }, function(object)
	C(20, 12, 20)
	local result = C(255, 26, 34)

	local ownerThrone = ReplicatedStorage.Assets:WaitForChild("OwnerThrone", 10)
	local function piece(key, value: number?)
		local titleProp = ownerThrone[key]:Clone()
		titleProp.Name, titleProp.LocalTransparencyModifier = "TitleProp", 1
		if value then titleProp.Size *= value end
		titleProp.CFrame, titleProp.Parent = newCFrame(0, -500, 0), object.folder
		table.insert(object.props, titleProp)
		return titleProp, newCFrame(ownerThrone[key]:GetAttribute("C") * (value or 1)) * CFrame.Angles(0, math.pi, 0)
	end
	local list = {}
	local list2 = {}
	local list3 = {}
	for _, v in ipairs({ "Throne", "Glow" }) do
		local titleProp, v2 = piece(v)
		table.insert(list, titleProp)
		table.insert(list2, { titleProp, v2 })
	end
	for i = -1, 1, 2 do
		for j = 1, if object.low then 3 else 4 do
			local value = 0.92 - j * 0.075
			local titleProp, at = piece("Blade", value)
			local b, bt = piece("BladeGlow", value)
			list3[#list3 + 1] = { s = i, k = j, len = value * 3.6, a = titleProp, b = b, at = at, bt = bt }
			table.insert(list, titleProp)
			table.insert(list, b)
		end
	end
	local function fn(_, pt)
		return win(pt, 6, 3.1, 3.4, 4.6, 5.4)
	end
	object:tick(function(object, p)
		local result = object:W("idle")
		object:alpha(list, result)
		if result < 0.01 then return end
		local result2 = sm(object.pt / 0.55)
		local cframe = object.feetCF * newCFrame(0, throneY(object.pt) - 4 * (1 - result2), 0)
		for _, item in ipairs(list2) do
			item[1].CFrame = cframe * item[2]
		end
		local result3 = sm((object.pt - 0.35) / 0.6)
		local result4 = fn(nil, object.pt)
		for _, item in ipairs(list3) do
			local v = rad(14 + (6 + 22 * item.k) * result3 + sin(p * 1.3 + item.k) * 2 + 4 * result4)
			local cframe2 = cframe
				* newCFrame(0.55 * item.s, 3, 1.72 + 0.1 * item.k)
				* CFrame.Angles(0, 0, -v * item.s)
				* newCFrame(0, 0.75, 0)
			item.a.CFrame, item.b.CFrame = cframe2 * item.at, cframe2 * item.bt
		end
	end)
	for i = 1, 5 do
		local host = FxKit.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(0.8, 0.2, 0.8))
		local emitter = FxKit.Emit(host, "flame", {
			c = C(255, 18, 28),
			s = 1.25,
			shape = "Box",
			spread = newVector2(6, 6),
			sp = 1.6,
			set = { LightEmission = 0, Brightness = 2.3 },
		})
		local emitter2 = FxKit.Emit(host, "flame", {
			c = C(255, 110, 40),
			s = 0.7,
			shape = "Box",
			spread = newVector2(5, 5),
			sp = 1.2,
			set = { LightEmission = 0.2, Brightness = 2.4, ZOffset = 0.4 },
		})
		local emitter3 = FxKit.Emit(host, "smoke", {
			c = C(26, 8, 12),
			s = 0.14,
			shape = "Box",
			spread = newVector2(12, 12),
			sp = 0.8,
			set = { ZOffset = -0.5, LightInfluence = 0 },
		})
		object:tick(function(object, p)
			local product = object:W("idle") * fn(nil, object.pt)
			host.CFrame = object.feetCF
				* CFrame.Angles(0, rad(i * 60) + sin(p * 0.7 + i) * 0.1, 0)
				* newCFrame(0, 0.1, -4.3)
			emitter.Rate, emitter3.Rate, emitter2.Rate = 32 * product * FxKit.Q(), 6 * product * FxKit.Q(), 15 * product * FxKit.Q()
		end)
	end

	local host = FxKit.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(3.4, 0.3, 2.8))
	local emitter = FxKit.Emit(host, "flame", {
		c = C(255, 24, 26),
		s = 1.1,
		shape = "Box",
		dir = Enum.NormalId.Bottom,
		spread = newVector2(16, 16),
		sp = 0.8,
		set = { LightEmission = 0.05, Brightness = 2.4 },
	})
	local emitter2 = FxKit.Emit(host, "spark", {
		c = result,
		l = C(255, 200, 120),
		s = 0.9,
		shape = "Box",
		spread = newVector2(60, 60),
		sp = 0.7,
		life = 2.4,
	})
	local host2 = FxKit.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(6.4, 3, 1.2))
	local emitter3 = FxKit.Emit(host2, "flame", {
		c = C(255, 14, 30),
		s = 1.65,
		shape = "Box",
		spread = newVector2(10, 10),
		sp = 1.5,
		life = 1,
		set = { LightEmission = 0, Brightness = 2.2, ZOffset = -1.5 },
	})
	local emitter4 = FxKit.Emit(host2, "smoke", {
		c = C(20, 4, 12),
		s = 0.5,
		shape = "Box",
		spread = newVector2(16, 16),
		sp = 0.7,
		set = { ZOffset = -2, LightInfluence = 0 },
	})
	object:tick(function(object, _)
		local product = object:W("idle") * sm((object.pt - 0.3) / 0.6) * FxKit.Q()
		local cframe = object.feetCF * newCFrame(0, throneY(object.pt), 0)
		host.CFrame, host2.CFrame = cframe * newCFrame(0, -1.35, 0.1), cframe * newCFrame(0, 2.2, 2.9)
		emitter.Rate, emitter2.Rate, emitter3.Rate, emitter4.Rate = 30 * product, 12 * product, 12 * product * fn(nil, object.pt), 0
	end)

	object:flat(
		"idle",
		{ tex = T.sigil, size = 10, c = C(255, 16, 36), b = 3, le = 0 },
		function(p, p2)
			return { cf = p.feetCF * newCFrame(0, 0.16, 0), spin = -p2 * 0.3, a = 0.4 + 0.55 * fn(nil, p.pt) }
		end
	)
	cracks(object, "idle", 8.4, C(255, 60, 40), function(_)
		return 0.4 + 0.5 * fn(nil, object.pt)
	end)
	local list4 = ({})

	for i = 1, 4 do
		local number = random:NextNumber(0.6, 0.95)
		list4[i] = {
			k = crystal(object, 1.5 * number, 0.62 * number, if i % 3 == 0 then result else C(120, 6, 26), 0),
			y = random:NextNumber(0.6, 5.4),
			r = random:NextNumber(3.7, 4.5),
			ph = rad((i - 1) * 236 / 3 + 62),
			q = CFrame.Angles(random:NextNumber(-0.4, 0.4), 0, random:NextNumber(-0.4, 0.4)),
		}
	end
	object:tick(function(object, p)
		local product = object:W("idle") * sm((object.pt - 0.2) / 0.8)
		for _, item in ipairs(list4) do
			object:alpha(item.k.parts, product)
			if product > 0.01 then
				item.k.set(
					object.feetCF
						* CFrame.Angles(0, item.ph + sin(p * 0.5 + item.ph * 2) * 0.12, 0)
						* newCFrame(0, item.y * product + sin(p * 1.6 + item.ph * 3) * 0.2, -item.r)
						* CFrame.Angles(0, p * 0.8 + item.ph, 0)
						* item.q
				)
			end
		end
	end)

	object:every("idle", 4.2, 2.4, function()
		local integer = random:NextInteger(1, #list3)
		local item = list3[integer]
		burst(object, item.a.CFrame * newCFrame(0, item.len * random:NextNumber(0, 0.5), 0), {
			{ "bolt", 3, { s = 0.7, c = result } },
			{ "spark", 8, { s = 0.7 } },
		})
	end)
	object:cyc(100_000, 0.42, function()
		shock(object, 9, object.l, 0.9)
		burst(object, object.feetCF * newCFrame(0, 0.3, 0.6), {
			{ "flame", 26, { s = 0.7, spread = newVector2(88, 88), sp = 2.4 } },
			{ "spark", 26, { s = 1 } },
		})
		FxKit.Crack(object.folder, object.feetCF, { r = 6, c = object.c, hold = 1.6 })
	end)
	object:cyc(6, 3.34, function()
		shock(object, 12, object.l, 0.9)
		shock(object, 8, object.c, 0.8)
		burst(object, newCFrame(hand(object)), {
			{ "spike", 1, { s = 0.3 } },
			{ "flame", 10, { s = 0.4 } },
			{ "spark", 18, { s = 0.8 } },
		})
		burst(object, object.feetCF * newCFrame(0, 0.3, 0), {
			{ "flame", 26, { s = 0.7, spread = newVector2(88, 88), sp = 2.8 } },
		})
	end)
	object:light("idle", "floor", C(255, 84, 60), 1.5, 18)
end, {
	tag = 3.55,
	heavy = true,
	trail = { "flame", 0.55 },
	on = {
		land = function(data)
			shock(data, 6, data.l, 0.9)
			FxKit.Crack(data.folder, data.feetCF, { r = 4.6, c = data.c, hold = 1.6 })
			burst(data, data.feetCF * newCFrame(0, 0.2, 0), {
				{ "flame", 24, { s = 0.6, spread = newVector2(88, 88), sp = 2 } },
				{ "smoke", 5, { s = 0.16, c = C(30, 10, 14), spread = newVector2(86, 86) } },
			})
		end,
	},
})

def("OwnerClassic", C(226, 24, 56), C(255, 176, 150), { "flame", 0.5 }, function(object)
	local function fn(_, p)
		return win(p, 6, 3.1, 3.4, 4.6, 5.4)
	end
	for i = 1, 5 do
		local host = FxKit.Host(object.folder, newCFrame(0, -500, 0), Vector3.new(0.7, 0.2, 0.7))
		local emitter = FxKit.Emit(host, "flame", {
			c = C(206, 14, 26),
			s = 0.8,
			shape = "Box",
			spread = newVector2(6, 6),
			sp = 1.5,
			set = { LightEmission = 0.3, Brightness = 1.25 },
		})
		local emitter2 = FxKit.Emit(host, "flame", {
			c = C(255, 120, 60),
			s = 0.36,
			shape = "Box",
			spread = newVector2(5, 5),
			sp = 1.1,
			set = { LightEmission = 0.5, Brightness = 1.6, ZOffset = 0.4 },
		})
		local emitter3 = FxKit.Emit(host, "smoke", {
			c = C(26, 8, 12),
			s = 0.12,
			shape = "Box",
			spread = newVector2(12, 12),
			sp = 0.8,
			set = { ZOffset = -0.5, LightInfluence = 0 },
		})
		object:tick(function(object, p)
			local product = object:W("idle") * fn(nil, object.pt)
			host.CFrame = object.feetCF * CFrame.Angles(0, i / 5 * 2 * math.pi + 0.3 * p, 0) * newCFrame(0, 0.1, -3)
			emitter.Rate, emitter3.Rate, emitter2.Rate = 30 * product * FxKit.Q(), 6 * product * FxKit.Q(), 14 * product * FxKit.Q()
		end)
	end
	object:flat(
		"idle",
		{ tex = T.sigil, size = 7.4, c = object.c, b = 2 },
		function(p, p2)
			return { cf = p.feetCF * newCFrame(0, 0.16, 0), spin = -p2 * 0.3, a = 0.3 + 0.6 * fn(nil, p2) }
		end
	)
	cracks(object, "idle", 6.4, C(255, 60, 40), function(p)
		return 0.35 + 0.5 * fn(nil, p)
	end)
	object:stones(7, 2.8, 1.8, 0.42, { spin = 0.3, c = C(120, 20, 30) })
	object:cyc(6, 3.34, function()
		shock(object, 7.5, object.l, 0.9)
		burst(object, newCFrame(hand(object)), {
			{ "spike", 1, { s = 0.24 } },
			{ "flame", 10, { s = 0.4 } },
			{ "spark", 18, { s = 0.8 } },
		})
		burst(object, object.feetCF * newCFrame(0, 0.3, 0), {
			{ "flame", 22, { s = 0.6, spread = newVector2(88, 88), sp = 2.4 } },
		})
	end)
	object:light("idle", "floor", C(255, 84, 60), 0.9, 12)
end, {
	heavy = true,
	trail = { "flame", 0.55 },
	on = {
		land = function(data)
			shock(data, 6, data.l, 0.9)
			FxKit.Crack(data.folder, data.feetCF, { r = 4.6, c = data.c, hold = 1.6 })
			burst(data, data.feetCF * newCFrame(0, 0.2, 0), {
				{ "flame", 24, { s = 0.6, spread = newVector2(88, 88), sp = 2 } },
				{ "smoke", 5, { s = 0.16, c = C(30, 10, 14), spread = newVector2(86, 86) } },
			})
		end,
	},
})
TitleLooks.Admin = TitleLooks.OwnerClassic
require(parent:WaitForChild("TitleVip")).Looks(TitleLooks, def, {
	K = FxKit,
	FACE = cframe,
	burst = burst,
	shock = shock,
})
require(parent:WaitForChild("TitleRealm2")).Looks(TitleLooks, def, {
	K = FxKit,
	FACE = cframe,
	burst = burst,
	shock = shock,
	cracks = cracks,
	floorGlow = floorGlow,
	floorSpin = floorSpin,
	behind = behind,
	mist = mist,
	slash = slash,
	strand = strand,
	cloth = cloth,
})
require(parent:WaitForChild("TitleDevotion")).Looks(TitleLooks, def, {
	K = FxKit,
	FACE = cframe,
	burst = burst,
	shock = shock,
	cracks = cracks,
	floorGlow = floorGlow,
	floorSpin = floorSpin,
	behind = behind,
	mist = mist,
	slash = slash,
	strand = strand,
	cloth = cloth,
})
require(parent:WaitForChild("TitleEggs")).Looks(TitleLooks, def, {
	K = FxKit,
	FACE = cframe,
	burst = burst,
	shock = shock,
	cracks = cracks,
	floorGlow = floorGlow,
})
return TitleLooks