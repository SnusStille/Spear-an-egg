local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local rgb, ns = SpearVFXKit.rgb, SpearVFXKit.ns
local newNumberRange = NumberRange.new
local function seq(...): ColorSequence
	local args = { ... }
	local colorSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local _ = {
	Body = "rbxassetid://134477214089076",
	Helix = "rbxassetid://81047488549595",
	Pulse = "rbxassetid://103410014969495",
	Sheet = "rbxassetid://100132556359064",
	Flip = "rbxassetid://132303838104917",
	Ring = "rbxassetid://101447873396964",
	Current = "rbxassetid://74311617553993",
}
local color = rgb(255, 246, 205)
local color2 = rgb(255, 222, 70)
local color3 = rgb(255, 184, 18)
local rgb2 = rgb(250, 120, 0)

local CelestialSpear = {}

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
	beam2.Transparency = options.Trans or ns(0, 1, 0.08, 0, 0.92, 0, 1, 1)
	beam2.LightEmission = 1
	beam2.LightInfluence = 0
	beam2.Brightness = options.Brightness or 2
	beam2.FaceCamera = true
	beam2.Segments = options.Segments or 12
	beam2.CurveSize0, beam2.CurveSize1 = options.C0 or 0, options.C1 or 0
	beam2.ZOffset = options.Z or 0
	beam2.Parent = attachment0
	return beam2
end

local function startIdle(instance, object)
	local spear = SpearVFXKit.spear(instance)
	if not spear then return nil end
	local handle = spear.handle
	local scale = instance:GetScale()
	local mobile = SpearVFXKit.Mobile
	local v, butt = -spear.tip, spear.butt
	local z, z2 = -1.25 * scale, -0.36 * scale
	local difference = butt - v
	local function A(name, x, z, x2, z3)
		return object:add(att(handle, name, Vector3.new(x, 0, z) * scale, if x2 then Vector3.new(x2, 0, z3) else nil))
	end

	local attachment0 = object:add(att(handle, "CelButt", Vector3.new(0, 0, butt + 0.12 * scale)))
	local attachment1 = object:add(att(handle, "CelTip", Vector3.new(0, 0, v - 0.2 * scale)))
	local attachment0_2 = object:add(att(handle, "CelRoot", Vector3.new(0, 0, z2)))
	local attachment = object:add(att(handle, "CelCore", Vector3.new(0, 0, z)))

	local beam2 = beam(attachment0, attachment, {
		Texture = SpearVFXKit.Tex.GlowSoft, W0 = 0.4 * scale, W1 = 1.55 * scale, Color = seq(0, rgb2, 1, color3), Brightness = 2.3, Z = -0.2,
		Segments = 16,
		Trans = ns(0, 1, 0.2, 0.25, 0.72, 0.2, 1, 1),
	})
	local beam3 = beam(attachment0, attachment, {
		Texture = "rbxassetid://134477214089076", Length = 1.9 * scale, Speed = 1.05, W0 = 0.22 * scale, W1 = 0.9 * scale,
		Color = seq(0, rgb2, 0.5, color3, 1, color2), Brightness = 2.6, Z = -0.1, Segments = 16, Trans = ns(0, 1, 0.18, 0.02, 0.74, 0.02, 1, 1),
	})
	beam(attachment0, attachment, {
		Texture = "rbxassetid://100132556359064", Length = 2.6 * scale, Speed = 1.6, W0 = 0.3 * scale, W1 = 1.15 * scale,
		Color = seq(0, rgb2, 0.6, color3, 1, color2), Brightness = 2.7, Z = 0, Segments = 16, Trans = ns(0, 1, 0.2, 0.05, 0.72, 0.08, 1, 1),
	})
	beam(attachment0, attachment, {
		Texture = "rbxassetid://74311617553993", Length = 1.7 * scale, Speed = 2.1, W0 = 0.26 * scale, W1 = 0.95 * scale,
		Color = seq(0, color3, 1, color2), Brightness = 2.7, Z = 0.06, Segments = 16, Trans = ns(0, 1, 0.17, 0.05, 0.76, 0.08, 1, 1),
	})
	beam(attachment0, attachment1, {
		Texture = "rbxassetid://74311617553993", Length = 1.4 * scale, Speed = 2.6, W0 = 0.16 * scale, W1 = 0.3 * scale,
		Color = seq(0, color3, 0.5, color2, 1, color3), Brightness = 3, Z = 0.12, Segments = 16, Trans = ns(0, 1, 0.14, 0.05, 0.88, 0.1, 1, 1),
	})
	beam(attachment0, attachment1, {
		Texture = "rbxassetid://103410014969495", Length = difference * 1.7, Speed = 0.72, W0 = 0.45 * scale, W1 = 0.4
			* scale,
		Color = seq(0, color2, 1, color), Brightness = 2.4, Z = 0.14, Segments = 16, Trans = ns(0, 1, 0.15, 0.3, 0.85, 0.35, 1, 1),
	})

	beam(attachment, attachment1, {
		Texture = "rbxassetid://100132556359064", Length = 1.1 * scale, Speed = 1.4, W0 = 1.1 * scale, W1 = 0.1 * scale,
		Color = seq(0, color3, 0.6, color2, 1, color), Brightness = 3, Z = 0.02, Segments = 16, Trans = ns(0, 1, 0.22, 0.05, 0.85, 0.12, 1, 0.8),
	})
	beam(attachment0_2, attachment, {
		Texture = "rbxassetid://134477214089076", Length = 0.9 * scale, Speed = 1.6, W0 = 0.75 * scale, W1 = 0.95 * scale,
		Color = seq(0, color3, 1, color2), Brightness = 2.4, Z = 0.01, Segments = 12, Trans = ns(0, 1, 0.3, 0.05, 0.75, 0.1, 1, 1),
	})
	local list = {}
	for _, v2 in { 1, -1 } do
		local attachment0_3 = A("CelWingO0", 0.18 * v2, -0.4, 0.85 * v2, -0.53)
		local attachment1_2 = A("CelWingO1", 0.14 * v2, -2.85, -0.42 * v2, -0.9)
		table.insert(list, beam(attachment0_3, attachment1_2, {
			Texture = "rbxassetid://100132556359064", Length = 1.25 * scale, Speed = 1.5, W0 = 0.7 * scale, W1 = 0.18
				* scale,
			C0 = 1.85 * scale, C1 = 1.65 * scale, Color = seq(0, rgb2, 0.35, color3, 1, color2), Brightness = 3.1, Segments = 20, Z = 0.03,
			Trans = ns(0, 0.9, 0.08, 0.05, 0.9, 0.1, 1, 1),
		}))
		beam(attachment0_3, attachment1_2, {
			Texture = "rbxassetid://74311617553993", Length = 1 * scale, Speed = 2.4, W0 = 0.34 * scale, W1 = 0.1
				* scale,
			C0 = 1.9 * scale, C1 = 1.7 * scale, Color = seq(0, color2, 1, color3), Brightness = 3, Segments = 20, Z = 0.09,
			Trans = ns(0, 1, 0.1, 0, 0.9, 0.05, 1, 1),
		})
		local attachment0_4 = A("CelWingI0", 0.12 * v2, -0.5, 0.6 * v2, -0.8)
		local attachment1_3 = A("CelWingI1", 0.08 * v2, -2.75, -0.3 * v2, -0.95)
		table.insert(list, beam(attachment0_4, attachment1_3, {
			Texture = "rbxassetid://134477214089076", Length = 0.9 * scale, Speed = 1.15, W0 = 0.55 * scale, W1 = 0.2
				* scale,
			C0 = 1.05 * scale, C1 = 1 * scale, Color = seq(0, color3, 1, color2), Brightness = 2.4, Segments = 18, Z = 0.04,
			Trans = ns(0, 0.9, 0.1, 0.05, 0.9, 0.1, 1, 1),
		}))
	end
	local list2 = {}
	object:add(att(handle, "CelHaloT", Vector3.new(0, 0, -1.99) * scale))
	object:add(att(handle, "CelHaloB", Vector3.new(0, 0, -0.51) * scale))

	for _, x in { 1, -1 } do
		local attachment0_3 = object:add(
			att(handle, "CelHaloT" .. x, Vector3.new(0, 0, -1.99) * scale, if x then Vector3.new(x, 0, 0) else nil)
		)
		local text = "CelHaloB" .. x
		local x2 = -x
		local attachment1_2 = object:add(att(
			handle,
			text,
			Vector3.new(0, 0, -0.51) * scale,
			if x2 then Vector3.new(x2, 0, 0) else nil
		))

		table.insert(list2, beam(attachment0_3, attachment1_2, {
			Texture = "rbxassetid://74311617553993", Length = 1.1 * scale, Speed = 1.3 * x, W0 = 0.5 * scale, W1 = 0.5
				* scale,
			C0 = 0.9866666666666666 * scale, C1 = 0.9866666666666666 * scale, Color = seq(0, color2, 0.5, color3, 1, color2), Brightness = 2.8,
			Segments = 20, Z = 0.05,
			Trans = ns(0, 0.1, 0.5, 0, 1, 0.1),
		}))
	end

	local list3 = {}
	local v2 = {
		{
			r = 0.34,
			rh = 0.62,
			w = 0.55,
			arc = 2.6,
			pitch = 0.9,
			spin = 2.1,
			dur = 2.4,
			ph = 0,
			z1 = -1.25,
			tex = "rbxassetid://74311617553993",
			c = seq(0, color2, 1, color3),
			b = 2.6,
		},
		{
			r = 0.4,
			rh = 0.4,
			w = 0.45,
			arc = 2.2,
			pitch = 0.7,
			spin = -1.7,
			dur = 2.9,
			ph = 0.35,
			z1 = -0.36,
			tex = "rbxassetid://74311617553993",
			c = seq(0, color3, 1, rgb2),
			b = 2.5,
		},
		{
			r = 0.3,
			rh = 0.3,
			w = 0.42,
			arc = 2.8,
			pitch = 1,
			spin = 2.6,
			dur = 2.1,
			ph = 0.7,
			z1 = -0.36,
			tex = "rbxassetid://74311617553993",
			c = seq(0, color2, 1, color3),
			b = 2.6,
		},
	}
	if mobile then v2 = { v2[1], v2[3] } end
	for k, sp in v2 do
		local a0 = object:add(att(handle, "CelRib" .. k .. "h", Vector3.zero))
		local a1 = object:add(att(handle, "CelRib" .. k .. "t", Vector3.zero))
		local b = beam(a0, a1, {
			Texture = sp.tex, Length = 0.8 * scale, Speed = 2, W0 = 0, W1 = 0, Color = sp.c, Brightness = sp.b, Segments = 16, Z = 0.08,
			Trans = ns(0, 1, 0.15, 0, 0.55, 0.15, 1, 1),
		})
		table.insert(list3, { a0 = a0, a1 = a1, b = b, sp = sp })
	end

	local list4 = {}
	for k, v3 in {
		{ Radius = 1.35, Arc = 2, Width = 0.24, Speed = 2, Phase = 0, Z = z, ZWobble = 0.4 },
		{ Radius = 1.6, Arc = 1.7, Width = 0.18, Speed = -1.6, Phase = 2.1, Z = z - 0.35 * scale, ZWobble = 0.45 },
	} do
		if not mobile or k ~= 2 then
			v3.Radius *= scale
			v3.Width *= scale * 1.5
			v3.ZWobble *= scale
			v3.Color = seq(0, color2, 1, color3)
			v3.Brightness = 2.4
			v3.Transparency = ns(0, 0.7, 0.12, 0.15, 0.5, 0.4, 1, 1)
			local instance2 = SpearVFXKit.comet(handle, v3)
			instance2.beam.Texture = "rbxassetid://74311617553993"
			instance2.beam.TextureMode = Enum.TextureMode.Wrap
			instance2.beam.TextureLength = 1.2 * scale
			instance2.beam.TextureSpeed = 1.6
			object:add(function() instance2:Destroy() end)
			table.insert(list4, instance2)
		end
	end

	local function bb(p, p2, p3, p4)
		local billboard = SpearVFXKit.billboard(p, nil, p2 * scale, p3, p4)
		object:add(billboard.gui)
		return billboard
	end

	local result = object:add(att(handle, "CelWingL", Vector3.new(0.95, 0, -1.2) * scale))
	local result2 = object:add(att(handle, "CelWingR", Vector3.new(-0.95, 0, -1.2) * scale))

	local billboard = bb(SpearVFXKit.Tex.GlowSoft, 3.3, attachment, {
		Color = color3,
		Transparency = 0.25,
		Brightness = 2,
		CamOffset = Vector3.new(0, 0, -0.4),
	})
	local billboard2 = bb(SpearVFXKit.Tex.GlowSoft, 1.15, attachment, {
		Color = color2,
		Transparency = 0.05,
		Brightness = 3,
		CamOffset = Vector3.new(0, 0, 0.6),
	})
	local billboard3 = bb(SpearVFXKit.Tex.Star4, 1.45, attachment, {
		Color = color,
		Transparency = 0.05,
		Brightness = 3.2,
		CamOffset = Vector3.new(0, 0, 0.8),
	})
	local billboard4 = bb("rbxassetid://101447873396964", 2, attachment, {
		Color = color2,
		Transparency = 1,
		Brightness = 2.8,
		CamOffset = Vector3.new(0, 0, 0.7),
	})
	local billboard5 = bb(SpearVFXKit.Tex.GlowSoft, 1.4, result, {
		Color = color3,
		Transparency = 0.45,
		Brightness = 2.4,
		CamOffset = Vector3.new(0, 0, 0.3),
	})
	local billboard6 = bb(SpearVFXKit.Tex.GlowSoft, 1.4, result2, {
		Color = color3,
		Transparency = 0.45,
		Brightness = 2.4,
		CamOffset = Vector3.new(0, 0, 0.3),
	})
	local star4 = SpearVFXKit.Tex.Star4
	local billboard7 = bb(star4, 1.1, attachment1, { Color = color, Transparency = 0.05, Brightness = 3.2 })
	bb(SpearVFXKit.Tex.GlowSoft, 0.9, attachment1, { Color = color2, Transparency = 0.2, Brightness = 2.6 })

	local light = object:add(SpearVFXKit.light(attachment, color3, 9 * scale, 1.5))

	local spear_Shaft = instance:FindFirstChild("Spear_Shaft", true)
	local head = spear.head
	local function flames(p, rate, p2, speed)
		return object:add(SpearVFXKit.emitter(p, {
			Name = "CelFlames", Texture = "rbxassetid://132303838104917", Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
			FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false,
			Color = seq(0, color2, 0.5, color3, 1, rgb2), Size = ns(0, p2 * 0.5, 0.5, p2, 1, p2 * 0.75), Transparency = ns(0, 0.15, 1, 0.55),
			Lifetime = newNumberRange(0.4, 0.65), Speed = speed, Direction = Enum.NormalId.Back, Spread = 14, Drag = 1.5,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = newNumberRange(0, 0), Locked = true,
			Rate = rate,
			Brightness = 2.4,
			LightEmission = 1,
			ZOffset = 0.25,
		}))
	end

	if spear_Shaft and spear_Shaft:IsA("BasePart") then
		flames(spear_Shaft, if mobile then 12 else 22, 0.85 * scale, newNumberRange(1.8, 3.2))
		object:add(SpearVFXKit.emitter(spear_Shaft, {
			Name = "CelStreaks", Texture = SpearVFXKit.Tex.Streak, Color = seq(0, color, 1, color3),
			Size = ns(0, 0.12 * scale, 1, 0), Squash = NumberSequence.new(-1.5), Lifetime = newNumberRange(0.3, 0.5), Speed = newNumberRange(5, 8),
			Direction = Enum.NormalId.Back, Spread = 8, Orientation = Enum.ParticleOrientation.VelocityParallel,
			Rate = if mobile then 6 else 12, Brightness = 3.2,
		}))
		object:add(SpearVFXKit.emitter(spear_Shaft, {
			Name = "CelSparks", Texture = SpearVFXKit.Tex.Star4, Color = seq(0, color, 1, color2),
			Size = ns(0, 0, 0.3, 0.2 * scale, 1, 0), Lifetime = newNumberRange(0.5, 0.9), Speed = newNumberRange(0.5, 1.3), Spread = 180, Drag = 2,
			RotSpeed = newNumberRange(-120, 120), Rate = if mobile then 6 else 11,
			Brightness = 3.2,
		}))
	end

	if head then
		flames(head, if mobile then 10 else 18, 1.15 * scale, newNumberRange(1, 2.2))
		object:add(SpearVFXKit.emitter(head, {
			Name = "CelHeadSparks", Texture = SpearVFXKit.Tex.Star4, Color = seq(0, color, 1, color2),
			Size = ns(0, 0, 0.3, 0.28 * scale, 1, 0), Lifetime = newNumberRange(0.5, 0.9), Speed = newNumberRange(0.8, 2), Spread = 180, Drag = 2,
			RotSpeed = newNumberRange(-120, 120), Rate = if mobile then 8 else 15,
			Brightness = 3.2,
		}))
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

		for _, item in list3 do
			local sp = item.sp
			local remainder = (elapsed / sp.dur + sp.ph) % 1
			local product = sp.z1 * scale
			local z = butt + (product - butt) * remainder
			local clamped = math.clamp((z2 - z) / (z2 - product + 0.001), 0, 1)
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
			item.b.Width0, item.b.Width1 = sp.w * scale * v, sp.w * scale * 0.2 * v
		end
		for _, item in list4 do
			item:Update(elapsed)
		end
		local sum = math.sin(elapsed * (2 * math.pi) / 3.1) * 0.1 + 1 + math.sin(elapsed * 4.7) * 0.04
		beam2.Width0, beam2.Width1 = 0.4 * scale * sum, 1.55 * scale * sum
		beam3.Brightness = math.sin(elapsed * (2 * math.pi) / 2.7 + 1) * 0.5 + 3

		local v = elapsed % 1.6 / 1.6
		local v3 = math.exp(-v * 4)
		billboard2.img.Size = UDim2.fromScale(v3 * 0.35 + 0.85, v3 * 0.35 + 0.85)
		billboard3.img.Rotation = elapsed * 25
		billboard3.img.Size = UDim2.fromScale(v3 * 0.35 + 0.85, v3 * 0.35 + 0.85)
		billboard4.img.Size = UDim2.fromScale(0.4 + 0.8 * v, 0.4 + 0.8 * v)
		billboard4.img.ImageTransparency = 0.2 + 0.8 * v
		billboard.img.ImageTransparency = 0.32 - v3 * 0.12
		light.Brightness = v3 * 0.8 + 1.2

		local v4 = math.sin(elapsed * (2 * math.pi) / 2.3) * 0.5 + 0.5
		for _, item in list2 do
			item.Brightness = v4 * 1.2 + 2.4
		end
		local v5 = math.sin(elapsed * (2 * math.pi) / 1.9) * 0.5 + 0.5
		billboard5.img.ImageTransparency = v5 * 0.35 + 0.3
		billboard6.img.ImageTransparency = (1 - v5) * 0.35 + 0.3
		for i, item in list do
			item.Brightness = (if i <= 2 then v5 else 1 - v5) * 0.8 + 2.8
		end
		billboard7.img.Rotation = -elapsed * 40
	end))

	return { Update = function() end, Destroy = function() object:destroy() end }
end

function CelestialSpear.StartIdle(p)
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
	local mobile = SpearVFXKit.Mobile
	local v, butt = -spear.tip, spear.butt
	local v2 = if flag then 10 else 4.2
	local v3 = if flag then 0 else 0.3
	local attachment0 = object2:add(att(handle, "CelFTip", Vector3.zero))
	local attachment0_2 = object2:add(att(handle, "CelFCore", Vector3.zero))
	local attachment1 = object2:add(att(handle, "CelFTail", Vector3.zero))
	local attachment1_2 = object2:add(att(handle, "CelFTail2", Vector3.zero))
	local beam2 = beam(attachment0_2, attachment1, {
		Texture = SpearVFXKit.Tex.GlowSoft, W0 = 2.1, W1 = 0.05, Color = seq(0, color2, 0.4, color3, 1, rgb2), Brightness = 2.8, Segments = 14,
		Z = -0.1,
		Trans = ns(0, 1, 0.08, v3 + 0.1, 0.55, v3 + 0.4, 1, 1),
	})
	local beam3 = beam(attachment0, attachment1, {
		Texture = "rbxassetid://74311617553993", Length = 2.2, Speed = -3.2, W0 = 0.9, W1 = 0.02,
		Color = seq(0, color, 0.3, color2, 1, color3), Brightness = 3, Segments = 16, Z = 0, Trans = ns(0, 1, 0.07, v3 + 0.05, 0.7, v3 + 0.4, 1, 1),
	})
	local beam4 = beam(attachment0, attachment1_2, {
		Texture = "rbxassetid://74311617553993", Length = 1.4, Speed = -4.5, W0 = 0.3, W1 = 0,
		Color = seq(0, color, 1, color2), Brightness = 3.2, Segments = 12, Z = 0.05, Trans = ns(0, 1, 0.08, 0, 0.8, 0.3, 1, 1),
	})
	local list = { { beam2, 2.1, 0.05 }, { beam3, 0.9, 0.02 }, { beam4, 0.3, 0 } }
	local list2 = {}
	for i = 1, if mobile then 2 else 3 do
		local a0 = object2:add(att(handle, "CelFS" .. i .. "a", Vector3.zero))
		local a1 = object2:add(att(handle, "CelFS" .. i .. "b", Vector3.zero))
		local b = beam(a0, a1, {
			Texture = SpearVFXKit.Tex.GlowSoft, W0 = 0.09, W1 = 0, Color = seq(0, color, 1, color3), Brightness = 3, Segments = 8, Z = 0.1,
			Trans = ns(0, 1, 0.12, 0.1, 1, 1),
		})
		table.insert(list2, {
			a0 = a0,
			a1 = a1,
			b = b,
			ang = (i - 1) * (2 * math.pi) / 3 + 0.4,
			len = i * 0.2 + 0.55,
			ph = i * 1.9,
		})
	end
	local result = object2:add(att(handle, "CelFHead", Vector3.zero))
	local function bb(p, p2, p3, p4)
		local billboard = SpearVFXKit.billboard(p, nil, p2, p3, p4)
		object2:add(billboard.gui)
		return billboard
	end
	bb(SpearVFXKit.Tex.GlowSoft, 3.8, result, { Color = color3, Transparency = v3 + 0.18, Brightness = 2.6 })
	local billboard = bb(SpearVFXKit.Tex.GlowSoft, 1.6, result, { Color = color2, Transparency = 0, Brightness = 3 })
	local billboard2 = bb(SpearVFXKit.Tex.Star4, 1.6, attachment0, {
		Color = color,
		Transparency = 0.1,
		Brightness = 3.2,
	})
	object2:add(SpearVFXKit.light(result, color3, 12, if flag then 2 else 1.2))
	if spear.head then
		object2:add(SpearVFXKit.emitter(spear.head, {
			Name = "CelFWake", Texture = SpearVFXKit.Tex.Star4, Color = seq(0, color, 1, color2),
			Size = ns(0, 0.22, 1, 0), Transparency = ns(0, 0.1, 1, 0.6), Lifetime = newNumberRange(0.25, 0.45), Speed = newNumberRange(0.3, 1.2),
			Spread = 180,
			RotSpeed = newNumberRange(-180, 180), Rate = if mobile then 14 else 26,
			Brightness = 3,
			Drag = 2,
		}))
	end

	local startTime = os.clock()
	local function place()
		local ratio = object:GetScale() / scale
		attachment0.Position = Vector3.new(0, 0, (v - 0.15) * ratio)
		attachment0_2.Position = Vector3.new(0, 0, -1.25 * scale * ratio)
		result.Position = attachment0_2.Position
		attachment1.Position = Vector3.new(0, 0, (butt + v2) * ratio)
		attachment1_2.Position = Vector3.new(0, 0, (butt + v2 * 0.55) * ratio)
		for _, item in list do
			item[1].Width0, item[1].Width1 = item[2] * ratio, item[3] * ratio
		end
		local elapsed = os.clock() - startTime
		for _, item in list2 do
			local v4 = math.sin(elapsed * 13 + item.ph) * 0.5 + 0.5
			local v5 = 0.32 * ratio
			local vector3 = Vector3.new(math.cos(item.ang + elapsed * 2) * v5, math.sin(item.ang + elapsed * 2) * v5, 0)
			item.a0.Position = vector3 + Vector3.new(0, 0, (-1.25 * scale + 0.3) * ratio)
			item.a1.Position = vector3 * 1.6 + Vector3.new(0, 0, (butt + v2 * item.len * (v4 * 0.25 + 0.75)) * ratio)
			item.b.Width0 = 0.14 * ratio * (v4 * 0.3 + 0.7)
		end
		local v4 = math.sin(elapsed * 9) * 0.15 + 0.85
		billboard.img.Size = UDim2.fromScale(v4, v4)
		billboard2.img.Rotation = elapsed * 160
	end
	place()
	return { Update = function() place() end, Stop = function() object2:destroy() end }
end

function CelestialSpear.StartFlight(a, b)
	local bag = SpearVFXKit.bag()
	local success, result = pcall(startFlight, a, b, bag)
	if not success then
		bag:destroy()
		error(result, 0)
	end
	if not result then bag:destroy() end
	return result
end

local _ = { Burst = "rbxassetid://9116385087", Bell = "rbxassetid://9126073001" }
local function ringCard(p, x, p2, effects, image, imageColor)
	local part = SpearVFXKit.part(p, Vector3.new(x, 0.05, x), p2, effects)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 2.4
	surfaceGui.CanvasSize = Vector2.new(256, 256)
	surfaceGui.Parent = part
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Image = image
	imageLabel.ImageColor3 = imageColor
	imageLabel.Parent = surfaceGui
	return part, imageLabel
end
function CelestialSpear.Impact(_, p, _): number
	local effects = SpearVFXKit.effects()
	local groundCF = SpearVFXKit.groundCF(p, 0.07)
	local instance = SpearVFXKit.part("CelestialImpact", Vector3.new(0.2, 0.2, 0.2), groundCF, effects)
	local att2 = SpearVFXKit.att(instance, "A", Vector3.new(0, 0.7, 0))
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 6.5, att2, {
		Color = color2,
		Transparency = 0.1,
		Brightness = 3,
	})
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 4.2, att2, {
		Color = color,
		Transparency = 0,
		Brightness = 3.2,
	})
	local instance2, imageLabel = ringCard(
		"CelestialImpactRing", 1, groundCF, effects, "rbxassetid://101447873396964", color2
	)
	local instance3, imageLabel2 = ringCard(
		"CelestialImpactRing2",
		1,
		groundCF * CFrame.new(0, 0.01, 0),
		effects,
		"rbxassetid://101447873396964",
		color
	)
	local instance4, imageLabel3 = ringCard(
		"CelestialImpactGlow",
		5,
		groundCF * CFrame.new(0, 0.02, 0),
		effects,
		SpearVFXKit.Tex.GlowSoft,
		color3
	)
	SpearVFXKit.emitter(att2, {
		Name = "CelImpactSparks", Texture = SpearVFXKit.Tex.Star4, Color = seq(0, color, 1, color2), Size = ns(0, 0.32, 1, 0),
		Lifetime = newNumberRange(0.5, 0.9), Speed = newNumberRange(9, 18), Direction = Enum.NormalId.Top, Spread = 62, Drag = 1.2, Acceleration = Vector3.new(0, -34, 0),
		RotSpeed = newNumberRange(-240, 240), Brightness = 3.2, Burst = 24,
	})
	SpearVFXKit.emitter(att2, {
		Name = "CelImpactDust", Texture = SpearVFXKit.Tex.Smoke, Color = seq(0, rgb(255, 226, 150), 1, rgb(230, 170, 70)),
		Size = ns(0, 1.6, 1, 3.6), Transparency = ns(0, 0.55, 1, 1), Lifetime = newNumberRange(0.6, 0.9), Speed = newNumberRange(3, 6), Spread = 80,
		Direction = Enum.NormalId.Top, Drag = 3, LightEmission = 0.4, Brightness = 1.4, Burst = 7,
	})
	local light = SpearVFXKit.light(att2, color3, 12, 3)
	local sfx = game:GetService("SoundService"):FindFirstChild("SFX")
	for _, v in { { "rbxassetid://9116385087", 0.6, 0.82 }, { "rbxassetid://9126073001", 0.22, 0.95 } } do
		local celestialImpactSfx = Instance.new("Sound")
		celestialImpactSfx.Name = "CelestialImpactSfx"
		celestialImpactSfx.SoundId = v[1]
		celestialImpactSfx.Volume = v[2]
		celestialImpactSfx.PlaybackSpeed = v[3]
		celestialImpactSfx.RollOffMinDistance = 12
		celestialImpactSfx.RollOffMaxDistance = 260
		if sfx and sfx:IsA("SoundGroup") then celestialImpactSfx.SoundGroup = sfx end
		celestialImpactSfx.Parent = instance
		celestialImpactSfx:Play()
	end
	SpearVFXKit.run(1.4, function(x)
		local clamped = math.clamp(x / 0.7, 0, 1)
		billboard.img.ImageTransparency = 0.1 + 0.9 * SpearVFXKit.outQuad(math.clamp(x / 0.4, 0, 1))
		local v = 0.6 + 0.5 * SpearVFXKit.outQuad(math.clamp(x / 0.15, 0, 1))
		billboard.img.Size = UDim2.fromScale(v, v)
		billboard2.img.ImageTransparency = SpearVFXKit.outQuad(math.clamp(x / 0.3, 0, 1))
		billboard2.img.Rotation = 60 * x
		local x2 = 1 + 11 * SpearVFXKit.outCubic(clamped)
		instance2.Size = Vector3.new(x2, 0.05, x2)
		imageLabel.ImageTransparency = clamped * 0.9 + 0.1
		local clamped2 = math.clamp(x / 0.45, 0, 1)
		local x3 = 1 + 15 * SpearVFXKit.outCubic(clamped2)
		instance3.Size = Vector3.new(x3, 0.05, x3)
		imageLabel2.ImageTransparency = clamped2 * 0.65 + 0.35
		imageLabel3.ImageTransparency = math.clamp(x / 0.9, 0, 1) * 0.65 + 0.35
		light.Brightness = (1 - math.clamp(x / 0.5, 0, 1)) * 3
	end, function()
		instance:Destroy()
		instance2:Destroy()
		instance3:Destroy()
		instance4:Destroy()
	end)

	return 1.6
end
return CelestialSpear