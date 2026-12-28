local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local Workspace = game:GetService("Workspace")

local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local rgb = SpearVFXKit.rgb
local ns = SpearVFXKit.ns
local cs = SpearVFXKit.cs
local seg = SpearVFXKit.seg
local lerp = SpearVFXKit.lerp
local newNumberRange = NumberRange.new

local color = rgb(26, 14, 20)
local rgb2 = rgb(75, 35, 64)
local color2 = rgb(255, 122, 26)
local color3 = rgb(255, 210, 122)
local Beast = SpearVFXKit.Atlas.Beast

local BeastPiercerSpear = {}

local function fang()
	local beastFang = Instance.new("WedgePart")
	beastFang.Name = "BeastFang"
	beastFang.Size = Vector3.new(0.08, 0.22, 0.55)
	beastFang.Color = color3
	beastFang.Material = Enum.Material.Neon
	beastFang.Anchored = true
	beastFang.CanCollide = false
	beastFang.CanQuery = false
	beastFang.CanTouch = false
	beastFang.CastShadow = false
	return beastFang
end

function BeastPiercerSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "BeastIdleCore", Vector3.new(0, 0, headZ + 0.3)))
	SpearVFXKit.emitter(att, {
		Name = "EmberCore",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color3, 1, color2), Locked = true,
		Size = ns(0, 0.9, 0.5, 1.3, 1, 0.8), Transparency = ns(0, 1, 0.3, 0.35, 1, 1), Lifetime = newNumberRange(0.4, 0.55),
		Rate = 8,
		Brightness = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "RisingEmbers",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color3, 1, color2),
		Size = ns(0, 0.14, 1, 0.04), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(1, 1.6), Speed = newNumberRange(0.6, 1.4),
		Spread = 180,
		Acceleration = Vector3.new(0, 3, 0),
		Drag = 1,
		Rate = 7,
		Brightness = 1.6,
	})

	SpearVFXKit.emitter(att, {
		Name = "BeastSmoke",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb2, 1, color),
		Size = ns(0, 0.3, 1, 1.1), Transparency = ns(0, 1, 0.25, 0.55, 1, 1), Lifetime = newNumberRange(1.2, 1.8),
		Speed = newNumberRange(0.3, 0.7), Spread = 180, Acceleration = Vector3.new(0, 1.2, 0), Rate = 3, LightEmission = 0, LightInfluence = 0.4,
		RotSpeed = newNumberRange(-30, 30),
	})
	local light = if not SpearVFXKit.Mobile then SpearVFXKit.light(att, color2, 8, 1.2) else nil

	local att2 = bag:add(SpearVFXKit.att(handle, "FlareL", Vector3.new(-1, 0, headZ + 0.3)))
	local att3 = bag:add(SpearVFXKit.att(handle, "FlareR", Vector3.new(1, 0, headZ + 0.3)))
	local beam = SpearVFXKit.beam(att2, att3, {
		Color = cs(0, color2, 0.5, color3, 1, color2), Width0 = 0.16, Width1 = 0.16,
		Transparency = ns(0, 1, 0.5, 0.1, 1, 1),
		Brightness = 2.5,
		Segments = 2,
	})
	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, color3, 0.35, color2, 1, color2), Width = 0.26, Radius = 1.05, Arc = 1.4,
		Z = headZ + 0.1,
		Speed = 3.6,
		ZWobble = 0.4,
		ZLag = 0.3,
		Brightness = 2.4,
	})

	local instance2 = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb2, 1, color), Width = 0.32, Radius = 1.25, Arc = 1.7, Phase = math.pi,
		Z = headZ + 0.4, Speed = 3.6, ZWobble = 0.4, ZLag = 0.3, Brightness = 1, Transparency = ns(0, 0.15, 0.6, 0.5, 1, 1),
	})
	instance2.beam.LightEmission = 0
	bag:add(function()
		instance:Destroy()
		instance2:Destroy()
	end)

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local part, glyph
	if groundFollower then
		part = SpearVFXKit.part("BeastPiercerPool", Vector3.new(0.04, 7.4, 7.4), CFrame.new(), effects)
		part.Shape = Enum.PartType.Cylinder
		part.Color = color
		part.Transparency = 0.35
		bag:add(part)
		glyph = SpearVFXKit.glyph(Beast, 0, 7, effects, {
			Brightness = 2,
			Color = rgb(255, 160, 80),
			Transparency = 0.15,
			ZOffset = 0.1,
		})
		glyph.part.Name = "BeastPiercerSigil"
		bag:add(glyph.part)
	end

	local startTime = os.clock()
	local parts = {}
	local list = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		instance2:Update(elapsed)
		local v = math.sin(elapsed * (2 * math.pi) / 1.8) * 0.5 + 0.5
		local v2 = math.sin(elapsed * 23) * 0.15 * math.sin(elapsed * 7) + 0.85
		beam.Width0 = v * 0.1 * v2 + 0.1
		beam.Width1 = beam.Width0
		if light then light.Brightness = (v * 0.9 + 0.7) * v2 end
		if part then
			local vector = groundFollower(now)
			part.LocalTransparencyModifier = if vector then 0 else 1
			glyph.gui.Enabled = vector ~= nil
			if vector then
				local cframe = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.clear(parts)
				table.clear(list)
				table.insert(parts, part)
				table.insert(list, cframe * CFrame.Angles(0, 0, math.rad(90)))
				table.insert(parts, glyph.part)
				table.insert(list, cframe + Vector3.new(0, 0.02, 0))
				Workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged)
				part.Transparency = (1 - v) * 0.15 + 0.3
				SpearVFXKit.setGlyph(glyph, v * 0.05 + 0.95, (1 - v) * 0.4 + 0.05, -elapsed * 6 % 360)
			end
		end
	end))

	return {
		Update = function() end,
		Destroy = function() bag:destroy() end,
	}
end

function BeastPiercerSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.headZ + 0.8
	local z2 = spear.butt + (flag and 7 or 1.1)

	local beams = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local angle = i * (2 * math.pi) / 3
		local vector3 = Vector3.new(math.cos(angle) * 0.22, math.sin(angle) * 0.22, 0)
		local att = bag:add(SpearVFXKit.att(handle, "EmberStreakA" .. i, vector3 + Vector3.new(0, 0, z)))
		local att2 = bag:add(SpearVFXKit.att(handle, "EmberStreakB" .. i, vector3 * 2.4 + Vector3.new(0, 0, z2)))
		beams[i] = SpearVFXKit.beam(att, att2, {
			Color = cs(0, color3, 0.4, color2, 1, rgb(150, 40, 10)), Width0 = 0.12, Width1 = 0.02,
			Transparency = ns(0, 0, 0.7, 0.3, 1, 1),
			Brightness = 2.4,
			Segments = 2,
		})
	end
	local att = bag:add(SpearVFXKit.att(handle, "BeastFlightHead", Vector3.new(0, 0, spear.headZ + 0.3)))
	SpearVFXKit.emitter(att, {
		Name = "CoreGlow",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color3, 1, color2), Locked = true,
		Size = ns(0, 1.3, 1, 1.7), Transparency = ns(0, 0.45, 1, 1), Lifetime = newNumberRange(0.1, 0.16),
		Rate = 16,
	})
	SpearVFXKit.emitter(att, {
		Name = "SmokeWake",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb2, 1, color), Locked = true,
		Size = ns(0, 0.5, 1, 1.6), Transparency = ns(0, 0.3, 1, 1), Lifetime = newNumberRange(0.3, 0.45), Speed = newNumberRange(8, 12),
		Direction = Enum.NormalId.Back, Spread = 12, Rate = 18, LightEmission = 0, LightInfluence = 0.4,
		RotSpeed = newNumberRange(-90, 90),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, color2, 12, 2) end

	local list = { fang(), fang() }
	for _, item in list do
		item.Parent = effects
		bag:add(item)
	end

	local glyphs = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 3, effects, {
			Brightness = 2.4,
			Color = color2,
			Transparency = 1,
		})
		glyph.img.Size = UDim2.fromScale(1, 0.7)
		glyph.part.Name = "GrowlRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end

	local now = os.clock()
	local list2 = {}
	local cframes = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for i, beam in beams do
			beam.Width0 = math.abs(math.sin(timeLeft * 31 + i * 2)) * 0.08 + 0.08
		end
		local cframe = handle.CFrame
		table.clear(list2)
		table.clear(cframes)

		local product = SpearVFXKit.outCubic(seg(timeLeft % 0.32, 0, 0.1)) * (1 - seg(timeLeft % 0.32, 0.12, 0.3))
		local lerped = math.rad(lerp(32, 4, product))
		for k, item in list do
			local sign = if k == 1 then 1 else -1
			table.insert(list2, item)
			table.insert(
				cframes,
				cframe
					* CFrame.new(sign * 0.32, 0, -spear.tip + 0.45)
					* CFrame.Angles(0, sign * lerped, 0)
					* CFrame.Angles(0, 0, sign * math.pi / 2)
			)
		end

		for i, glyph in glyphs do
			local remainder = (timeLeft / 0.42 + (i - 1) / #glyphs) % 1
			table.insert(list2, glyph.part)
			table.insert(
				cframes,
				cframe * CFrame.new(0, 0, spear.headZ + remainder * 3) * CFrame.Angles(math.rad(90), 0, 0)
			)
			local result = SpearVFXKit.outCubic(math.min(1, remainder * 2.2))
			glyph.img.Size = UDim2.fromScale(lerp(0.2, 1, result), lerp(0.12, 0.7, result))
			glyph.img.ImageTransparency = lerp(0, 1, remainder ^ 1.4)
		end
		Workspace:BulkMoveTo(list2, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function BeastPiercerSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local beastPiercerImpact = Instance.new("Folder")
	beastPiercerImpact.Name = "BeastPiercerImpact"
	beastPiercerImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(beastPiercerImpact, 3.1 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0.3),
		beastPiercerImpact
	)
	local att = SpearVFXKit.att(part, "Origin")
	local light = SpearVFXKit.light(att, color2, 16, 0)

	local emitter = SpearVFXKit.emitter(att, {
		Name = "EmberFountain",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color3, 1, color2), Burst = 30, Rate = 24,
		Size = ns(0, 0.3, 1, 0.06), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(18, 30),
		Spread = 24,
		Acceleration = Vector3.new(0, -32, 0),
		Drag = 0.6,
		Brightness = 1.8,
	})

	SpearVFXKit.emitter(att, {
		Name = "ShadowSmoke",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb2, 1, color), Burst = 12,
		Size = ns(0, 1.6, 1, 4.5), Transparency = ns(0, 0.25, 1, 1), Lifetime = newNumberRange(1, 1.6), Speed = newNumberRange(7, 12), Spread = 80,
		Drag = 3, Acceleration = Vector3.new(0, 2, 0), LightEmission = 0, LightInfluence = 0.5,

		RotSpeed = newNumberRange(-30, 30),
	})

	local glyph = SpearVFXKit.glyph(Beast, 0, 11, beastPiercerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2,
		Color = rgb(255, 160, 80),
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Beast, 1, 12, beastPiercerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2.6,
		Transparency = 1,
		ZOffset = 0.2,
	})
	local part2 = SpearVFXKit.part("GlowDome", Vector3.one, SpearVFXKit.groundCF(vector, 0), beastPiercerImpact)
	part2.Shape = Enum.PartType.Ball
	part2.Material = Enum.Material.Neon
	part2.Color = color2
	part2.Transparency = 1
	local billboard = SpearVFXKit.billboard(Beast, 2, 8, part, {
		Aspect = 0.5,
		Offset = Vector3.new(0, 6.5, 0),
		Brightness = 2.4,
		Transparency = 1,
	})

	local parts = { part2 }
	local cframes = { SpearVFXKit.groundCF(vector, 0) }
	SpearVFXKit.run(3.1, function(p)
		if p > 0.7 then emitter.Enabled = false end
		local product = seg(p, 0, 0.05) * (1 - seg(p, 0.05, 0.9))
		local product2 = seg(p, 0.25, 0.32) * (1 - seg(p, 0.32, 0.5))
		light.Brightness = 3 * product + 1.6 * product2 + 0.8 * (1 - seg(p, 0.9, 2.8))

		local result = SpearVFXKit.outCubic(seg(p, 0, 0.14))
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(1.35, 1, result),
			if p < 0.01 then 1 else lerp(0, 1, seg(p, 2.1, 2.9)),
			number + 12 * (1 - result)
		)
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.7, 1, SpearVFXKit.outQuad(seg(p, 0.05, 0.5))),
			if p < 0.05 then 1 else lerp(0.1, 1, seg(p, 2.2, 3.05)),
			number + 40
		)

		local result2 = SpearVFXKit.outCubic(seg(p, 0, 0.35))
		part2.Size = Vector3.one * lerp(1, 9, result2)
		part2.Transparency = lerp(0.25, 1, seg(p, 0.05, 0.45))
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

		local result3 = SpearVFXKit.outBack(seg(p, 0.22, 0.4))
		local product3 = seg(p, 1.05, 1.12) * (1 - seg(p, 1.12, 1.22))
		billboard.img.Size = UDim2.fromScale(lerp(0.7, 1, result3), math.max(0.04, result3 * (1 - product3 * 0.9)))
		billboard.img.ImageTransparency = if p < 0.22 then 1 else lerp(0, 1, seg(p, 1.5, 2.1))
	end, function()
		beastPiercerImpact:Destroy()
	end)
	return 3.1
end

return BeastPiercerSpear