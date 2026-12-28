local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local rgb = SpearVFXKit.rgb
local ns = SpearVFXKit.ns
local cs = SpearVFXKit.cs
local seg = SpearVFXKit.seg
local lerp = SpearVFXKit.lerp
local newNumberRange = NumberRange.new

local config = {
	Wisp = "rbxassetid://136320211898215",
	Tendril = "rbxassetid://123704345650097",
	Vortex = "rbxassetid://105259863655204",
	Ring = "rbxassetid://115140504724400",
	Crack = "rbxassetid://71402826450383",
}
local Grid4x4 = Enum.ParticleFlipbookLayout.Grid4x4
local rgb2 = rgb(0, 0, 0)
local color = rgb(7, 5, 12)
local color1 = rgb(18, 13, 28)
local rgb3 = rgb(44, 36, 64)
local color2 = rgb(104, 58, 186)
local color3 = rgb(232, 234, 245)
local color4 = rgb(24, 22, 30)

local VoidSpear = {}
local function bell(x): number
	return math.sin(math.pi * x)
end

local function well(p, p2, shape, p3)
	local part = SpearVFXKit.part(p, p2, CFrame.new(), p3)
	part.Shape = shape
	return part
end
local function inward(p, shape, p2)
	local emitter = SpearVFXKit.emitter(p, p2)
	emitter.Shape = shape
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	return emitter
end
local function darkBeam(state, p)
	state.LightEmission = 0
	state.LightInfluence = 0
	state.Texture = "rbxassetid://123704345650097"
	state.Color = cs(p or rgb2)
	return state
end

local function wispCard(p, p2, p3)
	local billboard = SpearVFXKit.billboard("rbxassetid://136320211898215", nil, p2, p, p3)
	billboard.img.ImageRectSize = Vector2.new(256, 256)
	return billboard
end
local function setFrame(billboard, frame)
	frame = math.floor(frame) % 16
	billboard.img.ImageRectOffset = Vector2.new(frame % 4 * 256, math.floor(frame / 4) * 256)
end
local function jag(vector3, vector3_2, count, max, random)
	local result = table.create(count)
	for i = 1, count do
		local alpha = (i - 1) / (count - 1)
		local vector3_3
		if i == 1 or i == count then
			vector3_3 = Vector3.zero
		else
			vector3_3 = Vector3.new(random:NextNumber(-max, max), random:NextNumber(-max, max), 0)
		end
		result[i] = vector3:Lerp(vector3_2, alpha) + vector3_3
	end
	return result
end

local function startIdle(adornee, object)
	local spear = SpearVFXKit.spear(adornee)
	if not spear then return nil end
	local handle = spear.handle
	local scale = adornee:GetScale()
	local v, butt = -spear.tip, spear.butt
	local z = -1.31 * scale
	local parent = adornee.Parent
	local player = if parent then Players:GetPlayerFromCharacter(parent) else nil
	local effects = SpearVFXKit.effects()
	local random = Random.new()
	local head = spear.head

	local att = object:add(SpearVFXKit.att(handle, "VoidCore", Vector3.new(0, 0, z)))
	local att2 = object:add(SpearVFXKit.att(handle, "VoidTip", Vector3.new(0, 0, v - 0.15 * scale)))

	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 1.5 * scale, att, {
		Color = rgb2,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 1.2 * scale),
	})
	local billboard2 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 2.4 * scale, att, {
		Color = rgb2,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 1.1 * scale),
	})
	local billboard3 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 3 * scale, att, {
		Color = color,
		Transparency = 0.35,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, -0.3),
	})
	local billboard4 = SpearVFXKit.billboard(SpearVFXKit.Tex.Ring, nil, 2 * scale, att, {
		Color = color3,
		Transparency = 0.5,
		Brightness = 2.6,
		CamOffset = Vector3.new(0, 0, 1.3 * scale),
	})
	local v2 = 3.2 * scale
	local v3 = { Color = rgb2, Transparency = 0.4, Brightness = 1, CamOffset = Vector3.new(0, 0, -0.6) }
	local billboard5 = SpearVFXKit.billboard(config.Wisp, nil, v2, att, v3)
	billboard5.img.ImageRectSize = Vector2.new(256, 256)

	local billboard6 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 2.6 * scale, att, {
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
		CamOffset = Vector3.zAxis,
	})

	local billboard7 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 1.6 * scale, att2, {
		Color = rgb(255, 255, 255),
		Transparency = 0.15,
		Brightness = 3,
	})
	local billboard8 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 1.1 * scale, att2, {
		Color = color3,
		Transparency = 0.45,
		Brightness = 2.5,
	})

	local voidRim = Instance.new("Highlight")
	voidRim.Name = "VoidRim"
	voidRim.FillColor = rgb2
	voidRim.FillTransparency = 0.8
	voidRim.OutlineColor = rgb2
	voidRim.OutlineTransparency = 1
	voidRim.DepthMode = Enum.HighlightDepthMode.Occluded
	voidRim.Adornee = adornee
	voidRim.Parent = att
	object:add(voidRim)

	local v4 = {}
	if head then
		v4.blade = object:add(SpearVFXKit.emitter(head, {
			Name = "VoidBladeSmoke", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, FlipRate = newNumberRange(12, 18),
			Color = cs(0, color1, 0.5, rgb2, 1, rgb2), LightEmission = 0, Locked = true, Size = ns(0, 0.5 * scale, 0.4, 1.1 * scale, 1, 0.4 * scale),
			Transparency = ns(0, 1, 0.25, 0.35, 0.8, 0.5, 1, 1), Lifetime = newNumberRange(0.55, 0.85), Speed = newNumberRange(0.15, 0.5), Spread = 180,
			Drag = 3, Rate = 26,
			RotSpeed = newNumberRange(-90, 90),
		}))
		v4.bladeEdge = object:add(SpearVFXKit.emitter(head, {
			Name = "VoidBladeEdge", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4,
			Color = cs(0, rgb3, 1, color1), LightEmission = 0, Locked = true, Size = ns(0, 0.35 * scale, 1, 0.7 * scale), Transparency = ns(0, 1, 0.3, 0.55, 1, 1),
			Lifetime = newNumberRange(0.4, 0.6), Speed = newNumberRange(0.2, 0.6),
			Spread = 180,
			Drag = 4,
			Rate = 12,
		}))
	end

	local result = object:add(well("VoidCoreWell", Vector3.new(3, 3, 3) * scale, Enum.PartType.Ball, effects))
	v4.pull = inward(result, Enum.ParticleEmitterShape.Sphere, {
		Name = "PullWisps", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, FlipRate = newNumberRange(14, 20),
		Color = cs(0, rgb3, 0.5, color1, 1, rgb2), LightEmission = 0, Locked = true, Size = ns(0, 1 * scale, 1, 0.15 * scale), Transparency = ns(0, 1, 0.3, 0.3, 1, 0.5),
		Lifetime = newNumberRange(0.5, 0.6), Speed = newNumberRange(2.6 * scale, 3 * scale), Rate = 8, RotSpeed = newNumberRange(-150, 150),
	})
	v4.motes = inward(result, Enum.ParticleEmitterShape.Sphere, {
		Name = "PullMotes", Texture = SpearVFXKit.Tex.Spark, Color = cs(color3), Locked = true,
		Size = ns(0, 0.14 * scale, 1, 0.04), Transparency = ns(0, 1, 0.3, 0.1, 1, 0.6), Lifetime = newNumberRange(0.5, 0.6), Speed = newNumberRange(2.6 * scale, 3 * scale),
		Rate = 6, Brightness = 2.6,
	})
	local rates = {}
	for _, v5 in v4 do
		rates[v5] = v5.Rate
	end

	local list = {}
	for i = 1, 2 do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(10, 8), {
			Name = "VoidRibbon" .. i, Texture = "rbxassetid://123704345650097", TextureSpeed = 1.1, LightEmission = 0, Brightness = 1,
			Color0 = if i == 2 then rgb3 else rgb2, Color1 = color1, Width = function(p)
				return (0.15 + 0.45 * bell(p) ^ 0.7) * scale
			end,
			Trans = function(p)
				return 1 - 0.85 * bell(p) ^ 0.5
			end,
		})
		for _, beam in instance.beams do
			beam.LightInfluence = 0
		end
		list[i] = instance
		object:add(function() instance:Destroy() end)
	end
	local list2 = {}
	for i = 1, SpearVFXKit.n(2, 1) do
		local instance = SpearVFXKit.path(handle, 8, {
			Name = "VoidSpiral" .. i, Texture = "rbxassetid://123704345650097", TextureSpeed = 1.6, LightEmission = 0, Brightness = 1,
			Color0 = color, Color1 = rgb2, Width = function(x)
				return (0.1 + 0.4 * (1 - x) ^ 0.8) * scale
			end,
			Trans = function(x) return 0.15 + 0.85 * x ^ 3 end,
		})
		list2[i] = {
			p = instance,
			tilt = CFrame.Angles(random:NextNumber(-1, 1), random:NextNumber(-0.5, 0.5), 0),
			ph = i * math.pi,
			len = random:NextNumber(1.4, 1.9) * scale,
		}
		object:add(function() instance:Destroy() end)
	end

	local att3 = object:add(SpearVFXKit.att(handle, "VoidRear", Vector3.new(0, 0, butt)))
	local beam, v5 = SpearVFXKit.beam(att3, att, {
		Width0 = 0.3 * scale,
		Width1 = 0.6 * scale,
		TextureSpeed = 1.4,
		Segments = 4,
		Transparency = ns(0, 0.6, 0.5, 0.25, 1, 0.4),
	})

	beam.LightEmission = 0
	beam.LightInfluence = 0
	beam.Texture = config.Tendril
	beam.Color = cs(v5 or rgb2)

	object:add(beam)

	local comets = {}
	for k, v6 in { { 1.05, 1.6, 2.9919930034188504, 0, 0.45 }, { 1.35, 1.4, -2.3271056693257726, 2, 0.4 } } do
		local comet = SpearVFXKit.comet(handle, {
			Color = cs(rgb2), Width = v6[5] * scale, Radius = v6[1] * scale, Arc = v6[2], Z = z, Speed = v6[3], Phase = v6[4], ZWobble = 0.2
				* scale,
			ZLag = 0.15 * scale, Transparency = ns(0, 0.05, 0.6, 0.3, 1, 1),
		})
		local beam2 = comet.beam
		beam2.LightEmission = 0
		beam2.LightInfluence = 0
		beam2.Texture = config.Tendril
		beam2.Color = cs(rgb2)

		comets[k] = comet
	end
	table.insert(comets, SpearVFXKit.comet(handle, {
		Color = cs(0, rgb(255, 255, 255), 1, color3), Width = 0.04 * scale, Radius = 0.85 * scale, Arc = 1.1, Z = z, Speed = math.rad(-225), Phase = 3,
		ZWobble = 0.1,
		Transparency = ns(0, 0.1, 0.6, 0.55, 1, 1), Brightness = 2.5,
	}))
	object:add(function()
		for _, comet in comets do
			comet:Destroy()
		end
	end)

	local list3 = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		local att4 = object:add(SpearVFXKit.att(handle, "VoidFrag" .. i))
		local bb = SpearVFXKit.billboard(SpearVFXKit.Tex.Shard, nil, random:NextNumber(0.22, 0.38) * scale, att4, {
			Color = color4,
			Brightness = 1,
		})
		list3[i] = {
			a = att4, bb = bb, a0 = random:NextNumber(0, 2 * math.pi), period = random:NextNumber(1.8, 2.6), off = (
				i - 1
			)
				/ 4,
			r0 = random:NextNumber(1.3, 1.9) * scale, z = random:NextNumber(-0.8, 0.8) * scale, spin = random:NextNumber(-260, 260),
		}
	end
	local list4 = {}
	for i = 1, SpearVFXKit.n(3, 1) do
		local instance = SpearVFXKit.path(handle, 7, {
			Name = "VoidCrack" .. i, Straight = true, Texture = "rbxassetid://71402826450383", Color0 = rgb(255, 255, 255), Color1 = color3, Brightness = 3,
			Width = function() return 0.09 * scale end, Trans = function(): number return 0.05 end,
		})
		instance:Enable(false)
		list4[i] = { p = instance, nextAt = os.clock() + random:NextNumber(0.1, 0.8), offAt = 0 }
		object:add(function() instance:Destroy() end)
	end

	local startTime = os.clock()
	local sum = 0
	local v6 = startTime + 1.2
	local lastTime = -10
	local parts = { result }
	local cframes = ({})
	object:add(FxClock.Connect(function(x)
		local now = os.clock()
		local elapsed = now - startTime
		local spearInHand = player ~= nil
			and player:GetAttribute("IsThrowing") == true
			and parent:GetAttribute("SpearInHand") == true
		sum += ((spearInHand and 1 or 0) - sum) * math.min(1, x * (spearInHand and 2.2 or 4))
		local currentSum = sum
		for emitter, rate in rates do
			emitter.Rate = rate * (currentSum * 1.2 + 1)
		end
		cframes[1] = handle.CFrame * CFrame.new(0, 0, z)
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

		local v7 = currentSum * 2.2 + 1
		billboard2.img.Rotation = elapsed * 40 * v7 % 360
		billboard3.img.Rotation = -elapsed * 24 * v7 % 360
		billboard4.img.Rotation = elapsed * 110 * v7 % 360
		billboard4.img.ImageTransparency = 0.5 - currentSum * 0.2 - math.sin(elapsed * 5) * 0.08
		local sum2 = currentSum * 0.3 + 1 + math.sin(elapsed * 3) * 0.05
		billboard.img.Size = UDim2.fromScale(sum2, sum2)
		setFrame(billboard5, elapsed * 9)
		billboard5.img.Rotation = -elapsed * 20 * v7 % 360
		billboard7.img.Rotation = elapsed * 25 % 360
		local v8 = math.sin(elapsed * 4.2) * 0.5 + 0.5
		billboard7.img.ImageTransparency = 0.35 - v8 * 0.3 - currentSum * 0.1
		local sum3 = v8 * 0.25 + 0.8 + currentSum * 0.2
		billboard7.img.Size = UDim2.fromScale(sum3, sum3)
		billboard8.img.ImageTransparency = 0.55 - v8 * 0.2
		if v6 <= now then
			lastTime = now
			v6 = now + (currentSum > 0.5 and 0.9 or random:NextNumber(2.2, 3.2))
			v4.pull:Emit(SpearVFXKit.n(5, 3))
		end
		local progress = (now - lastTime) / 0.5
		if progress <= 1 then
			local lerped = lerp(0.4, 1.5, SpearVFXKit.outCubic(progress))
			billboard6.img.Size = UDim2.fromScale(lerped, lerped)
			billboard6.img.ImageTransparency = lerp(0.15, 1, progress)
		else
			billboard6.img.ImageTransparency = 1
		end
		for i, item in list do
			item:Set(SpearVFXKit.helixPts(
				item.n,
				z + 0.4 * scale,
				v + 0.5 * scale,
				function(p)
					return (0.16 + 0.3 * bell(p)) * scale * (1 - currentSum * 0.3)
				end,
				2.2,
				elapsed * (currentSum * 1.5 + 1.6) + i * math.pi,
				0.05 * scale
			))
		end
		for _, item in list2 do
			local vectors = table.create(item.p.n)
			for i = 1, item.p.n do
				local ratio = (i - 1) / (item.p.n - 1)
				local product = (0.2 * scale + item.len * ratio ^ 1.15) * (1 - currentSum * 0.35)
				local angle = item.ph - elapsed * (currentSum * 2 + 2.6) + ratio * 4
				local vector = item.tilt * Vector3.new(math.cos(angle) * product, math.sin(angle) * product, 0)
				vectors[i] = Vector3.new(vector.X, vector.Y, z + vector.Z * 0.5)
			end
			item.p:Set(vectors)
		end
		for _, comet in comets do
			comet:Update(elapsed * (currentSum * 1.2 + 1))
		end
		for _, item in list3 do
			local remainder = (elapsed * (currentSum + 1) / item.period + item.off) % 1
			local sum4 = item.r0 * (1 - remainder) ^ 1.3 + 0.1 * scale
			local angle = item.a0 + remainder * (2 * math.pi) * 1.5
			item.a.Position = Vector3.new(math.cos(angle) * sum4, math.sin(angle) * sum4, z + item.z * (1 - remainder))
			item.bb.img.Rotation = elapsed * item.spin
			item.bb.img.ImageTransparency = if remainder > 0.85 then (remainder - 0.85) / 0.15
				elseif remainder < 0.1 then 1 - remainder / 0.1
				else 0
		end
		for _, item in list4 do
			if now >= item.nextAt then
				local randomZ = random:NextNumber(v + 0.8 * scale, z - 1 * scale)
				local sign = if random:NextNumber() < 0.5 then -1 else 1
				local x2 = sign * random:NextNumber(0.05, 0.3) * scale
				item.p:Set(jag(
					Vector3.new(x2, random:NextNumber(-0.15, 0.15) * scale, randomZ),
					Vector3.new(
						x2 + sign * random:NextNumber(0, 0.25) * scale,
						random:NextNumber(-0.2, 0.2) * scale,
						randomZ + random:NextNumber(1, 2.2) * scale
					),
					7,
					0.12 * scale,
					random
				))
				item.p:Enable(true)
				item.offAt = now + random:NextNumber(0.06, 0.11)
				item.nextAt = now
					+ (if currentSum > 0.5 then random:NextNumber(0.08, 0.2) else random:NextNumber(0.25, 0.7))
			elseif item.offAt > 0 and now >= item.offAt then
				item.p:Enable(false)
				item.offAt = 0
			end
		end
	end))

	return { Update = function() end, Destroy = function() object:destroy() end }
end

function VoidSpear.StartIdle(p)
	local bag = SpearVFXKit.bag()
	local success, result = pcall(startIdle, p, bag)
	if not success then
		bag:destroy()
		error(result, 0)
	end
	if not result then bag:destroy() end
	return result
end

local function startFlight(adornee, flag, object)
	local spear = SpearVFXKit.spear(adornee)
	if not spear then return nil end
	local handle = spear.handle
	local v, butt = -spear.tip, spear.butt
	local z = (-1.31 + v) * 0.5
	local effects = SpearVFXKit.effects()
	local z2 = butt + (flag and 22 or 6)
	local v2 = if flag then 1 else 0.55
	local att = object:add(SpearVFXKit.att(handle, "VoidFlightCore", Vector3.new(0, 0, -1.31)))
	local att2 = object:add(SpearVFXKit.att(handle, "VoidFlightMid", Vector3.new(0, 0, z)))
	local att3 = object:add(SpearVFXKit.att(handle, "VoidFlightRear", Vector3.new(0, 0, butt)))
	local att4 = object:add(SpearVFXKit.att(handle, "VoidFlightTail", Vector3.new(0, 0, z2)))

	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 2.2, att, {
		Color = rgb2,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 0.55),
	})
	local billboard2 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 4, att, {
		Color = rgb2,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 0.5),
	})
	local billboard3 = SpearVFXKit.billboard(SpearVFXKit.Tex.Ring, nil, 2.6, att, {
		Color = color3,
		Transparency = 0.75,
		Brightness = 2.2,
		CamOffset = Vector3.new(0, 0, 0.6),
	})
	local billboard4 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 4, att, {
		Color = rgb2,
		Transparency = 0.05,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, -0.5),
	})
	local v3 = { Color = rgb2, Transparency = 0.05, Brightness = 1, CamOffset = Vector3.new(0, 0, -0.8) }
	local billboard5 = SpearVFXKit.billboard(config.Wisp, nil, 6, att, v3)
	billboard5.img.ImageRectSize = Vector2.new(256, 256)

	local voidRim = Instance.new("Highlight")
	voidRim.Name = "VoidRim"
	voidRim.FillColor = rgb2
	voidRim.FillTransparency = 0.5
	voidRim.OutlineColor = rgb2
	voidRim.OutlineTransparency = 1
	voidRim.DepthMode = Enum.HighlightDepthMode.Occluded
	voidRim.Adornee = adornee
	voidRim.Parent = att
	object:add(voidRim)
	local rate = if flag then 30 else 5
	local v4 = if flag then 1 else 0.55

	for _, v5 in if flag then { att2, att, att3 } else { att2, att } do
		SpearVFXKit.emitter(v5, {
			Name = "VoidTrailSmoke", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, FlipRate = newNumberRange(10, 16), Color = cs(rgb2),
			LightEmission = 0,
			Size = ns(0, v4 * 1.8, 0.35, v4 * 3.6, 1, v4 * 5.5), Transparency = ns(0, 0.15, 0.4, if flag then 0.3 else 0.5, 1, 1), Lifetime = newNumberRange(0.7, 1.05),
			Speed = newNumberRange(0.5, 2.5), Spread = 180, Drag = 2,
			Rate = rate, RotSpeed = newNumberRange(-140, 140),
		})
	end
	SpearVFXKit.emitter(att, {
		Name = "VoidTrailInk", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, Color = cs(color1), LightEmission = 0, Size = ns(0, 1.2, 1, 3),
		Transparency = ns(0, 0.4, 1, 1), Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(1, 3), Spread = 180, Drag = 2, Rate = rate
			* 0.5,
	})
	SpearVFXKit.emitter(att2, {
		Name = "VoidTrailViolet", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, Color = cs(color2), Size = ns(0, 1, 1, 2.4),
		Transparency = ns(0, 0.78, 1, 1), Lifetime = newNumberRange(0.4, 0.6), Speed = newNumberRange(1, 2), Spread = 180, Drag = 2, Rate =
			if flag then 5 else 2,
		Brightness = 1.3,
	})
	SpearVFXKit.emitter(att, {
		Name = "VoidFragments", Texture = SpearVFXKit.Tex.Shard, Color = cs(color4), LightEmission = 0, Size = ns(0, 0.5, 0.7, 0.35, 1, 0),
		Lifetime = newNumberRange(0.5, 0.85), Speed = newNumberRange(3, 7), Spread = 70, Direction = Enum.NormalId.Back, Rate =
			if flag then 14 else 6,
		RotSpeed = newNumberRange(-420, 420), Drag = 1.5,
	})
	SpearVFXKit.emitter(att2, {
		Name = "VoidSilverCracks", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, rgb(255, 255, 255), 1, color3), Size = ns(0, 0.35, 1, 0.1),
		Transparency = ns(0, 0.1, 1, 1), Lifetime = newNumberRange(0.12, 0.2), Speed = newNumberRange(2, 5), Spread = 120, Rate =
			if flag then 10 else 4,
		Brightness = 2.5,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(1.6),
	})

	local list = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		local whip = i > 2
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(14, 10), {
			Name = "VoidWake" .. i, Texture = "rbxassetid://123704345650097", TextureSpeed = -3, LightEmission = 0, Brightness = 1,
			Color0 = rgb2, Color1 = color, Width = function(x)
				return (whip and 0.55 or 1.35) * (1 - x) ^ 0.8 * v2 + 0.12
			end,
			Trans = function(x) return 0.05 + 0.9 * x ^ 2 end,
		})
		for _, beam in instance.beams do
			beam.LightInfluence = 0
		end
		list[i] = { p = instance, whip = whip, ph = i * (2 * math.pi) / 4 }
		object:add(function() instance:Destroy() end)
	end
	local beam, v5 = SpearVFXKit.beam(att, att4, {
		Width0 = v2 * 3.2,
		Width1 = 0.6,
		TextureSpeed = -2,
		Segments = 2,
		Transparency = ns(0, 0.3, 0.6, 0.55, 1, 1),
	})

	beam.LightEmission = 0
	beam.LightInfluence = 0
	beam.Texture = config.Tendril
	beam.Color = cs(v5 or rgb2)

	object:add(beam)
	local instance = SpearVFXKit.path(handle, 7, {
		Name = "VoidFlightCrack", Straight = true, Texture = "rbxassetid://71402826450383", Color0 = rgb(255, 255, 255), Color1 = color3, Brightness = 3,
		Width = function(): number return 0.14 end, Trans = function(): number return 0.05 end,
	})
	object:add(function() instance:Destroy() end)

	local glyphs = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph("rbxassetid://105259863655204", nil, 6, effects, {
			Brightness = 1,
			Color = rgb2,
			Transparency = 1,
			Canvas = 256,
		})
		glyph.gui.LightInfluence = 0
		glyph.part.Name = "VoidVortexRing"
		object:add(glyph.part)
		glyphs[i] = glyph
	end

	local now = os.clock()
	local random = Random.new()
	local endTime = 0
	local endTime2 = now + 0.2
	local parts = {}
	local list2 = {}
	local vectors = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now

		local seg2 = seg(timeLeft, 0, 0.45)
		local lerped = lerp(0.3, 3.4, SpearVFXKit.outCubic(seg2))
		billboard4.img.Size = UDim2.fromScale(lerped, lerped)
		billboard4.img.ImageTransparency = lerp(0.05, 1, seg2)
		billboard5.img.Size = UDim2.fromScale(lerped * 0.8, lerped * 0.8)
		billboard5.img.ImageTransparency = lerp(0.05, 1, seg2 ^ 0.7)
		setFrame(billboard5, timeLeft * 18)
		billboard2.img.Rotation = timeLeft * 120 % 360
		billboard3.img.Rotation = -timeLeft * 260 % 360
		billboard.img.Size = UDim2.fromScale(math.sin(timeLeft * 9) * 0.1 + 1, math.sin(timeLeft * 9) * 0.1 + 1)
		for _, item in list do
			local p = item.p
			for i = 1, p.n do
				local ratio = (i - 1) / (p.n - 1)
				local product = (if item.whip then 0.6 + 2.4 * ratio ^ 1.2 else 0.45 + 1.5 * ratio ^ 0.8) * v2
				local v6 = if item.whip then math.sin(ratio * 5 - timeLeft * 11 + item.ph) * 0.8 * ratio * v2 else 0
				local angle = ratio * (item.whip and 3 or 7) - timeLeft * (item.whip and 6 or 9) + item.ph
				vectors[i] = Vector3.new(
					math.cos(angle) * product + v6,
					math.sin(angle) * product * 0.8,
					-0.91 + (z2 - -1.31 - 0.4) * ratio
				)
			end
			for i = p.n + 1, #vectors do
				vectors[i] = nil
			end
			p:Set(vectors)
		end
		if endTime2 <= now2 then
			local z = random:NextNumber(v + 1, -2.31)
			instance:Set(jag(
				Vector3.new(0.2, 0, z),
				Vector3.new(random:NextNumber(-1.6, 1.6), random:NextNumber(-1, 1), z + 3),
				7,
				0.3,
				random
			))
			instance:Enable(true)
			endTime = now2 + 0.06
			endTime2 = now2 + random:NextNumber(0.15, 0.45)
		elseif endTime > 0 and now2 >= endTime then
			instance:Enable(false)
			endTime = 0
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list2)
		local sum = butt + (flag and 7 or 2)
		for i, glyph in glyphs do
			local remainder = (timeLeft / 0.5 + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph.part)
			table.insert(list2, cframe * CFrame.new(0, 0, lerp(-1.31, sum, remainder)) * SpearVFXKit.FACE_AXIS)
			local sum2 = lerp(0.35, 1, SpearVFXKit.outQuad(remainder)) * v2 + (1 - v2) * 0.3
			glyph.img.Size = UDim2.fromScale(sum2, sum2)
			glyph.img.Rotation = (timeLeft * 300 + i * 120) % 360
			glyph.img.ImageTransparency = lerp(0.15, 1, remainder ^ 1.2)
		end
		Workspace:BulkMoveTo(parts, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		object:destroy()
	end
	class:Update(now)
	return class
end
function VoidSpear.StartFlight(a, b)
	local bag = SpearVFXKit.bag()
	local success, result = pcall(startFlight, a, b, bag)
	if not success then
		bag:destroy()
		error(result, 0)
	end
	if not result then bag:destroy() end
	return result
end

function VoidSpear.Impact(instance, p, seed): number
	local random = Random.new(seed)
	local voidCollapseImpact = Instance.new("Folder")
	voidCollapseImpact.Name = "VoidCollapseImpact"
	voidCollapseImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(voidCollapseImpact, 3 / SpearVFXKit.TimeScale + 0.6)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part("Anchor", Vector3.new(0.2, 0.2, 0.2), SpearVFXKit.groundCF(p, 0), voidCollapseImpact)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.8, 0))

	local part2 = well("Contract", Vector3.new(16, 16, 16), Enum.PartType.Ball, voidCollapseImpact)
	part2.CFrame = part.CFrame + Vector3.new(0, 0.8, 0)
	inward(part2, Enum.ParticleEmitterShape.Sphere, {
		Name = "ContractWisps", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, Color = cs(rgb2), LightEmission = 0,
		Size = ns(0, 3.5, 1, 0.4), Transparency = ns(0, 0.5, 0.3, 0.05, 1, 0.3), Lifetime = newNumberRange(0.26, 0.3), Speed = newNumberRange(26, 30),
		Burst = 30, RotSpeed = newNumberRange(-200, 200),
	})
	inward(part2, Enum.ParticleEmitterShape.Sphere, {
		Name = "ContractMotes", Texture = SpearVFXKit.Tex.Spark, Color = cs(color3), Size = ns(0, 0.2, 1, 0.05),
		Transparency = ns(0, 0.2, 1, 0.4), Lifetime = newNumberRange(0.26, 0.3), Speed = newNumberRange(26, 30), Burst = 24, Brightness = 2.5,
	})
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 14, att, {
		Color = rgb2,
		Transparency = 0.2,
		Brightness = 1,
	})
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 2.4, att, {
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 0.5),
	})
	local billboard3 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 4.5, att, {
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
		CamOffset = Vector3.new(0, 0, 0.4),
	})

	local billboard4 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 7, att, {
		Color = rgb(245, 246, 255),
		Transparency = 1,
		Brightness = 3,
		CamOffset = Vector3.new(0, 0, 0.8),
	})
	local billboard5 = SpearVFXKit.billboard(SpearVFXKit.Tex.Ring, nil, 5, att, {
		Color = color3,
		Transparency = 1,
		Brightness = 3,
		CamOffset = Vector3.new(0, 0, 0.7),
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color3, 16, 0)

	local glyph = SpearVFXKit.glyph("rbxassetid://115140504724400", nil, 30, voidCollapseImpact, {
		CFrame = SpearVFXKit.groundCF(p, 0.06),
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
	})
	local glyph2 = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 26, voidCollapseImpact, {
		CFrame = SpearVFXKit.groundCF(p, 0.08),
		Color = color2,
		Transparency = 1,
		Brightness = 1.6,
		ZOffset = 0.1,
	})
	local glyph3 = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 22, voidCollapseImpact, {
		CFrame = SpearVFXKit.groundCF(p, 0.1),
		Color = color3,
		Transparency = 1,
		Brightness = 2.4,
		ZOffset = 0.2,
	})
	glyph.gui.LightInfluence = 0
	local billboard6 = SpearVFXKit.billboard("rbxassetid://115140504724400", nil, 18, att, {
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
	})

	local glyph4 = SpearVFXKit.glyph("rbxassetid://105259863655204", nil, 22, voidCollapseImpact, {
		CFrame = SpearVFXKit.groundCF(p, 0.12),
		Color = rgb2,
		Transparency = 1,
		Brightness = 1,
		ZOffset = 0.3,
	})
	glyph4.gui.LightInfluence = 0
	local glyph5 = SpearVFXKit.glyph("rbxassetid://105259863655204", nil, 24, voidCollapseImpact, {
		CFrame = SpearVFXKit.groundCF(p, 0.11),
		Color = color2,
		Transparency = 1,
		Brightness = 1.4,
		ZOffset = 0.25,
	})
	local part3 = well("VortexWell", Vector3.new(16, 0.4, 16), Enum.PartType.Block, voidCollapseImpact)
	part3.CFrame = SpearVFXKit.groundCF(p, 0.6)
	local emitter = inward(part3, Enum.ParticleEmitterShape.Box, {
		Name = "VortexWisps", Texture = "rbxassetid://136320211898215", Flipbook = Grid4x4, Color = cs(rgb2), LightEmission = 0,
		Size = ns(0, 3, 1, 0.5), Transparency = ns(0, 1, 0.25, 0.2, 1, 0.6), Lifetime = newNumberRange(0.6, 0.8), Speed = newNumberRange(10, 13),
		RotSpeed = newNumberRange(-300, 300),
	})
	emitter.Enabled = false

	local list = {}
	local spear_Root = instance:FindFirstChild("Spear_Root")
	local parts = {}
	if spear_Root then
		for _, part4 in spear_Root:GetChildren() do
			if part4:IsA("MeshPart") and part4.Name:find("FloatingFragment") then
				table.insert(parts, part4)
			end
		end
	end
	if #parts > 0 then
		for i = 1, SpearVFXKit.n(12, 6) do
			local part4 = parts[(i - 1) % #parts + 1]
			local mesh = SpearVFXKit.cloneMesh(part4, random:NextNumber(1.8, 3.2), false)
			mesh.CFrame = part.CFrame + Vector3.new(0, 0.8, 0)
			mesh.Transparency = 1
			mesh.Parent = voidCollapseImpact
			local angle = i / SpearVFXKit.n(12, 6) * (2 * math.pi) + random:NextNumber(-0.3, 0.3)
			list[i] = {
				part = mesh, dir = Vector3.new(math.cos(angle), 0, math.sin(angle)), dist = random:NextNumber(4.5, 8), up = random:NextNumber(2, 5),
				rot = Vector3.new(random:NextNumber(-8, 8), random:NextNumber(-8, 8), random:NextNumber(-8, 8)),
			}
		end
	end
	local position = part.CFrame.Position + Vector3.new(0, 0.8, 0)
	local parts2 = {}
	local cframes = {}
	SpearVFXKit.run(3, function(p)
		local seg2 = seg(p, 0, 0.28)
		local lerped = lerp(1, 0.05, SpearVFXKit.inQuad(seg2))
		billboard.img.Size = UDim2.fromScale(lerped, lerped)
		billboard.img.ImageTransparency = if p < 0.28 then lerp(0.25, 0.02, seg2) else 1

		local seg3 = seg(p, 0.28, 0.5)
		billboard4.img.ImageTransparency = if p >= 0.28 then lerp(0, 1, seg3 ^ 0.6) else 1
		billboard4.img.Size = UDim2.fromScale(
			lerp(0.2, 1, SpearVFXKit.outCubic(seg3)),
			lerp(0.2, 1, SpearVFXKit.outCubic(seg3))
		)
		billboard5.img.ImageTransparency = if p >= 0.28 then lerp(0.1, 1, seg3) else 1
		billboard5.img.Size = UDim2.fromScale(
			lerp(0.3, 1.6, SpearVFXKit.outCubic(seg3)),
			lerp(0.3, 1.6, SpearVFXKit.outCubic(seg3))
		)
		if light then light.Brightness = 3.5 * (1 - seg3) * (p >= 0.28 and 1 or 0) end

		local product = seg(p, 0.25, 0.35) * (1 - seg(p, 2.3, 2.7))
		billboard2.img.ImageTransparency = 1 - product
		billboard3.img.ImageTransparency = 1 - product * 0.9
		billboard3.img.Rotation = p * 160
		local v = math.sin(p * 7) * 0.25 + 1
		billboard2.img.Size = UDim2.fromScale(v, v)

		local seg4 = seg(p, 0.3, 1.2)
		local seg5 = seg(p, 0.38, 1.3)
		local seg6 = seg(p, 0.3, 0.9)
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.08, 1, SpearVFXKit.outCubic(seg4)),
			if p < 0.3 then 1 else lerp(0.05, 1, seg4 ^ 1.4),
			number + p * 30
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.08, 1, SpearVFXKit.outCubic(seg5)),
			if p < 0.38 then 1 else lerp(0.55, 1, seg5),
			number - p * 20
		)
		SpearVFXKit.setGlyph(
			glyph3,
			lerp(0.1, 1, SpearVFXKit.outCubic(seg6)),
			if p < 0.3 then 1 else lerp(0.7, 1, seg6),
			0
		)
		billboard6.img.Size = UDim2.fromScale(
			lerp(0.1, 1, SpearVFXKit.outCubic(seg6)),
			lerp(0.1, 1, SpearVFXKit.outCubic(seg6))
		)
		billboard6.img.ImageTransparency = if p < 0.3 then 1 else lerp(0.15, 1, seg6)

		local result = SpearVFXKit.outCubic(seg(p, 0.45, 0.9))
		local result2 = SpearVFXKit.inQuad(seg(p, 1.3, 2.6))
		local product2 = lerp(0.3, 1, result) * (1 - result2)
		local sum = number + p * 140 + result2 * 900
		SpearVFXKit.setGlyph(
			glyph4,
			math.max(product2, 0.001),
			if p < 0.45 then 1 else lerp(0.1, 0.02, result) + result2 * 0.3,
			sum
		)
		SpearVFXKit.setGlyph(
			glyph5,
			math.max(product2 * 1.05, 0.001),
			if p < 0.45 then 1 else lerp(0.88, 1, result2),
			sum - 15
		)
		emitter.Enabled = p > 0.5 and p < 2.3
		emitter.Rate = SpearVFXKit.n(26, 12)

		table.clear(parts2)
		table.clear(cframes)
		for _, item in list do
			local result3 = SpearVFXKit.outCubic(seg(p, 0.3, 0.9))
			local result4 = SpearVFXKit.inQuad(seg(p, 1.3, 2.3))
			local product3 = item.dist * result3 * (1 - result4)
			local y = item.up * math.sin(math.pi * math.min(1, result3)) * (1 - result4) + 0.2
			local cframe = CFrame.Angles(0, result4 * 2.4, 0) * item.dir
			table.insert(parts2, item.part)
			table.insert(
				cframes,
				CFrame.new(position + cframe * product3 + Vector3.new(0, y, 0))
					* CFrame.Angles(item.rot.X * p, item.rot.Y * p, item.rot.Z * p)
			)
			item.part.Transparency = if p < 0.3 then 1 elseif p > 2.1 then seg(p, 2.1, 2.35) else 0
		end
		if #parts2 > 0 then
			Workspace:BulkMoveTo(parts2, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end, function()
		voidCollapseImpact:Destroy()
	end)
	return 3
end

return VoidSpear