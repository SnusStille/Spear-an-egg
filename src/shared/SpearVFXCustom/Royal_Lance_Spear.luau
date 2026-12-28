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

local rgb2 = rgb(255, 246, 222)
local rgb3 = rgb(255, 211, 107)
local rgb4 = rgb(154, 123, 255)
local rgb5 = rgb(30, 22, 56)
local Royal = SpearVFXKit.Atlas.Royal

local RoyalLanceSpear = {}

function RoyalLanceSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "RoyalIdleCore", Vector3.new(0, 0, headZ + 0.2)))
	SpearVFXKit.emitter(att, {
		Name = "RoyalGlow",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb2, 1, rgb3), Locked = true,
		Size = ns(0, 1, 0.5, 1.4, 1, 0.9), Transparency = ns(0, 1, 0.3, 0.45, 1, 1), Lifetime = newNumberRange(0.5, 0.7),
		Rate = 7,
	})
	SpearVFXKit.emitter(att, {
		Name = "GoldFlakes",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb3), Size = ns(0, 0.14, 1, 0.1),
		Transparency = ns(0, 1, 0.2, 0, 0.8, 0.1, 1, 1), Lifetime = newNumberRange(1.6, 2.4), Speed = newNumberRange(0.4, 1), Spread = 180, Acceleration = Vector3.new(0, -0.9, 0),
		Drag = 1, Rate = 5,
		RotSpeed = newNumberRange(-200, 200),
		LightEmission = 0.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "Twinkles",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb2, 1, rgb3), Locked = true,
		Size = ns(0, 0, 0.5, 0.7, 1, 0), Transparency = ns(0, 0, 1, 0.1), Lifetime = newNumberRange(0.35, 0.5),
		Speed = newNumberRange(0.7, 1.4), Spread = 180, Drag = 3, Rate = 4, Rotation = newNumberRange(0, 0),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, rgb3, 8, 1.2) end

	local glyph = SpearVFXKit.glyph(Royal, 2, 1.9, effects, { Brightness = 2.4, Transparency = 0.1 })
	glyph.part.Name = "RoyalHalo"
	bag:add(glyph.part)
	local billboard = SpearVFXKit.billboard(Royal, 1, 3.6, att, { Brightness = 1.6, Transparency = 0.45 })
	billboard.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	bag:add(billboard.gui)

	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb2, 0.35, rgb3, 1, rgb3), Width = 0.24, Radius = 1.15, Arc = 1.3,
		Z = headZ + 0.3,
		Speed = 2.6,
		ZWobble = 0.35,
		ZLag = 0.25,
		Brightness = 2.4,
	})

	local instance2 = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb(220, 205, 255), 0.35, rgb4, 1, rgb4), Width = 0.2, Radius = 1.35, Arc = 1.3,
		Z = headZ + 0.6,
		Speed = -2.6,
		Phase = math.pi,
		ZWobble = 0.35,
		ZLag = 0.25,
		Brightness = 2.2,
	})

	bag:add(function()
		instance:Destroy()
		instance2:Destroy()
	end)

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph2, glyph3
	if groundFollower then
		glyph2 = SpearVFXKit.glyph(Royal, 0, 7.5, effects, { Brightness = 1.8, Transparency = 0.15 })
		glyph2.part.Name = "RoyalLanceSigil"
		bag:add(glyph2.part)
		if not SpearVFXKit.Mobile then
			glyph3 = SpearVFXKit.glyph(Royal, 3, 7.5, effects, {
				Scale = 1,
				Brightness = 1.5,
				Transparency = 0.45,
				ZOffset = 0.1,
			})
			glyph3.part.Name = "RoyalLanceSigilRing"
			bag:add(glyph3.part)
		end
	end

	local startTime = os.clock()
	local parts = {}
	local list = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		instance2:Update(elapsed)
		local v = math.sin(elapsed * 2.2) * 0.5 + 0.5
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list)
		table.insert(parts, glyph.part)
		table.insert(list, cframe * CFrame.new(0, 0, headZ + 0.55) * CFrame.Angles(math.rad(90), 0, 0))
		SpearVFXKit.setGlyph(glyph, v * 0.08 + 0.92, (1 - v) * 0.2 + 0.1, elapsed * 25 % 360)
		billboard.img.Rotation = elapsed * 10 % 360
		billboard.img.ImageTransparency = (1 - v) * 0.25 + 0.35
		if glyph2 then
			local vector = groundFollower(now)
			glyph2.gui.Enabled = vector ~= nil
			if glyph3 then glyph3.gui.Enabled = vector ~= nil end
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(parts, glyph2.part)
				table.insert(list, cframe2)
				SpearVFXKit.setGlyph(glyph2, 1, (1 - v) * 0.2 + 0.1, elapsed * 6 % 360)
				if glyph3 then
					table.insert(parts, glyph3.part)
					table.insert(list, cframe2 + Vector3.new(0, 0.02, 0))
					SpearVFXKit.setGlyph(glyph3, 1, v * 0.3 + 0.35, -elapsed * 10 % 360)
				end
			end
		end
		Workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged)
	end))

	return {
		Update = function() end,
		Destroy = function() bag:destroy() end,
	}
end

function RoyalLanceSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.headZ + 0.7
	local z2 = spear.butt + (flag and 8 or 1.2)

	local att = bag:add(SpearVFXKit.att(handle, "RoyalRibbonFront", Vector3.new(0, 0, z)))
	local att2 = bag:add(SpearVFXKit.att(handle, "RoyalRibbonBack", Vector3.new(0, 0, z2)))
	SpearVFXKit.beam(att, att2, {
		Color = cs(0, rgb2, 0.25, rgb3, 0.7, rgb4, 1, rgb5), Width0 = 0.5, Width1 = 0.08,
		Transparency = ns(0, 0, 0.65, 0.3, 1, 1),
		Brightness = 2.2,
		Segments = 2,
	})
	local list = {}
	for i = 1, 2 do
		local att3 = bag:add(SpearVFXKit.att(handle, "RoyalHelix" .. i, Vector3.new(0, 0, spear.headZ + 1)))
		SpearVFXKit.emitter(att3, {
			Name = "HelixSparkles",
			Texture = SpearVFXKit.Tex.Star4, Color = cs(if i == 1 then rgb3 else rgb4), Locked = true,
			Size = ns(0, 0.45, 1, 0.05), Transparency = ns(0, 0, 1, 0.3), Lifetime = newNumberRange(0.3, 0.4), Speed = newNumberRange(9, 10),
			Direction = Enum.NormalId.Back, Spread = 0, Rate = 26, Rotation = newNumberRange(0, 45),
		})
		list[i] = { att = att3, phase = (i - 1) * math.pi }
	end
	local att3 = bag:add(SpearVFXKit.att(handle, "RoyalFlightTip", Vector3.new(0, 0, -spear.tip + 0.2)))
	SpearVFXKit.emitter(att3, {
		Name = "CometHead",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(rgb2), Locked = true,
		Size = ns(0, 1.8, 1, 1.2), Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(0.08, 0.12),
		Rate = 22,
		Brightness = 2,
	})

	SpearVFXKit.emitter(att3, {
		Name = "TipStar",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb2), Locked = true,
		Size = ns(0, 1.2, 1, 0.4), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.07, 0.1), Rate = 18, Rotation = newNumberRange(0, 0),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att3, rgb3, 12, 2) end

	local glyphs = {}
	local sum = spear.butt + (flag and 3.5 or 0.8)
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph(Royal, 2, 2.4, effects, { Brightness = 2.6, Transparency = 1 })
		glyph.part.Name = "HaloGate"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end

	local now = os.clock()
	local parts = {}
	local cframes = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for _, item in list do
			local angle = timeLeft * 14 + item.phase
			item.att.Position = Vector3.new(math.cos(angle) * 0.45, math.sin(angle) * 0.45, spear.headZ + 1)
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(cframes)
		for i, glyph in glyphs do
			local remainder = (timeLeft * 1.8 + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph.part)
			table.insert(
				cframes,
				cframe * CFrame.new(0, 0, lerp(-spear.tip - 2.2, sum, remainder)) * CFrame.Angles(math.rad(90), 0, 0)
			)
			local max = math.max(1 - seg(remainder, 0, 0.12), seg(remainder, 0.7, 1))
			SpearVFXKit.setGlyph(glyph, 1, lerp(0.05, 1, max), i * 30 % 360)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function RoyalLanceSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local royalLanceImpact = Instance.new("Folder")
	royalLanceImpact.Name = "RoyalLanceImpact"
	royalLanceImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(royalLanceImpact, 3.3 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0.3),
		royalLanceImpact
	)
	local att = SpearVFXKit.att(part, "Origin")
	local light = SpearVFXKit.light(att, rgb3, 26, 0)

	SpearVFXKit.emitter(att, {
		Name = "Starburst",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb2), Burst = 2,
		Size = ns(0, 9, 1, 2), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.22, 0.3), Rotation = newNumberRange(0, 45),
	})
	SpearVFXKit.emitter(att, {
		Name = "GoldConfetti",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(0, rgb3, 1, rgb(255, 236, 170)), Burst = 30,
		Size = ns(0, 0.3, 1, 0.22), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(1.4, 2.2),
		Speed = newNumberRange(14, 24), Spread = 35, Acceleration = Vector3.new(0, -16, 0), Drag = 1.2,
		RotSpeed = newNumberRange(-400, 400),
		LightEmission = 0.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "StarSparkles",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb2, 0.5, rgb3, 1, rgb4), Burst = 16,
		Size = ns(0, 0, 0.3, 0.9, 1, 0), Transparency = ns(0, 0, 1, 0.2), Lifetime = newNumberRange(0.8, 1.4), Speed = newNumberRange(5, 11),
		Spread = 70, Drag = 2,
		Rotation = newNumberRange(0, 0),
	})

	local glyph = SpearVFXKit.glyph(Royal, 0, 14, royalLanceImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2.3,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Royal, 3, 17, royalLanceImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2,
		Transparency = 1,
		ZOffset = 0.2,
	})
	local glyph3 = SpearVFXKit.glyph(Royal, 2, 5, royalLanceImpact, { Brightness = 2.6, Transparency = 1 })
	local billboard = SpearVFXKit.billboard(Royal, 1, 13, part, {
		Offset = Vector3.new(0, 3, 0),
		Brightness = 2,
		Transparency = 1,
	})

	local att2 = SpearVFXKit.att(part, "PillarTop", Vector3.new(0, 45, 0))
	local att3 = SpearVFXKit.att(part, "PillarBottom", Vector3.new(0, -0.3, 0))
	local beam = SpearVFXKit.beam(att3, att2, {
		Color = cs(0, rgb2, 0.3, rgb3, 1, rgb3), Width0 = 0, Width1 = 0, Segments = 2,
		Transparency = ns(0, 0, 0.6, 0.3, 1, 1),
		Brightness = 2,
		LightEmission = 0.8,
		TextureSpeed = -2,
	})

	local beam2 = SpearVFXKit.beam(att3, att2, {
		Color = cs(rgb2), Width0 = 0, Width1 = 0, Segments = 2,
		Transparency = ns(0, 0.1, 0.7, 0.5, 1, 1),
		Brightness = 2,
		LightEmission = 0.9,
	})
	local parts = { glyph3.part }
	local groundCFs = { SpearVFXKit.groundCF(vector, 0) }
	SpearVFXKit.run(3.3, function(p)
		local product = seg(p, 0, 0.03) * (1 - seg(p, 0.03, 0.9))
		light.Brightness = 3.5 * product + 1.2 * (1 - seg(p, 0.9, 3.2))

		local width0 = 4.5 * (1 - SpearVFXKit.inQuad(seg(p, 0.08, 0.7)))
		local width1 = width0 * 0.7
		beam.Width0 = width0
		beam.Width1 = width1
		beam2.Width0, beam2.Width1 = width0 * 0.35, width0 * 0.2

		local result = SpearVFXKit.outBack(seg(p, 0.08, 0.5))
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.2, 1, result),
			if p < 0.08 then 1 else lerp(0.05, 1, seg(p, 2.4, 3.25)),
			number + 90 * (1 - SpearVFXKit.outCubic(seg(p, 0.08, 0.7))) + p * 4
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.4, 1, SpearVFXKit.outCubic(seg(p, 0.15, 0.6))),
			if p < 0.15 then 1 else lerp(0.25, 1, seg(p, 2.2, 3.2)),
			-number - p * 8
		)

		local result2 = SpearVFXKit.outCubic(seg(p, 0.3, 1.2))
		groundCFs[1] = SpearVFXKit.groundCF(vector, lerp(1, 6.5, result2))
		Workspace:BulkMoveTo(parts, groundCFs, Enum.BulkMoveMode.FireCFrameChanged)
		SpearVFXKit.setGlyph(
			glyph3,
			lerp(0.5, 1, result2),
			if p < 0.3 then 1 else lerp(0.05, 1, seg(p, 2.3, 3.2)),
			p * 30
		)

		local product2 = seg(p, 0, 0.06) * (1 - seg(p, 0.3, 1.1))
		billboard.img.ImageTransparency = 1 - product2 * 0.8
		billboard.img.Rotation = p * 20
	end, function()
		royalLanceImpact:Destroy()
	end)
	return 3.3
end

return RoyalLanceSpear