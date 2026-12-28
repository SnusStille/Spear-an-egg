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

local rgb2 = rgb(213, 220, 230)
local color = rgb(255, 45, 69)
local rgb3 = rgb(90, 10, 20)
local rgb4 = rgb(255, 179, 107)
local rgb5 = rgb(255, 220, 224)
local Iron = SpearVFXKit.Atlas.Iron

local IronSentinelSpear = {}

local function bolt(att, att2, width0)
	return SpearVFXKit.beam(att, att2, {
		Texture = SpearVFXKit.Tex.Lightning, Color = cs(0, rgb5, 1, color), Width0 = width0, Width1 = width0 * 0.6,
		Transparency = ns(0, 0, 1, 0.2),
		Brightness = 2.6,
		Segments = 1,
	})
end
function IronSentinelSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "IronIdleCore", Vector3.new(0, 0, headZ)))
	SpearVFXKit.emitter(att, {
		Name = "CrimsonPulse",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(color), Locked = true,
		Size = ns(0, 1.1, 0.5, 1.6, 1, 1), Transparency = ns(0, 1, 0.3, 0.45, 1, 1),
		Lifetime = newNumberRange(0.45, 0.6),
		Rate = 7,
		Brightness = 2,
	})

	SpearVFXKit.emitter(att, {
		Name = "FallingSparks",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb(255, 236, 200), 1, rgb4),
		Size = ns(0, 0.14, 1, 0.03), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.5, 0.9),
		Speed = newNumberRange(0.5, 1.5),
		Spread = 180,
		Acceleration = Vector3.new(0, -14, 0),
		Rate = 6,
	})

	local light = if not SpearVFXKit.Mobile then SpearVFXKit.light(att, color, 8, 1) else nil

	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb5, 0.3, color, 1, rgb3), Width = 0.26, Radius = 1.1, Arc = 1.2,
		Z = headZ,
		Speed = -4.2,
		ZWobble = 0.45,
		ZLag = 0.2,
		Brightness = 2.6,
	})

	bag:add(function() instance:Destroy() end)

	local att2 = bag:add(SpearVFXKit.att(handle, "IronArcA", Vector3.new(0, 0, headZ)))
	local att3 = bag:add(SpearVFXKit.att(handle, "IronArcB", Vector3.new(0, 0, headZ)))
	local bolt2 = bolt(att2, att3, 0.26)
	bolt2.Enabled = false

	local glyphs = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		local glyph = SpearVFXKit.glyph(SpearVFXKit.Tex.Hex, nil, 0.7, effects, {
			Brightness = 1.3,
			Color = color,
			Transparency = 0.05,
			DoubleSided = true,
		})
		glyph.part.Name = "IronHexPlate"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2
	if groundFollower then
		glyph = SpearVFXKit.glyph(Iron, 0, 6.5, effects, { Brightness = 1.8, Transparency = 0.15 })
		glyph.part.Name = "IronSentinelSigil"
		bag:add(glyph.part)
		if not SpearVFXKit.Mobile then
			glyph2 = SpearVFXKit.glyph(Iron, 3, 8, effects, { Brightness = 1.6, Transparency = 0.45, ZOffset = 0.1 })
			glyph2.part.Name = "IronSentinelSigilRing"
			bag:add(glyph2.part)
		end
	end

	local startTime = os.clock()
	local v = startTime + 0.4
	local endTime = 0
	local parts = {}
	local list = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		local v2 = math.sin(elapsed * 5) * 0.5 + 0.5
		if light then light.Brightness = v2 * 1.3 + 0.5 end

		if v <= now then
			v = now + 0.55 + math.random() * 0.6
			endTime = now + 0.08
			local angle = math.random() * (2 * math.pi)
			att2.Position = Vector3.new(math.cos(angle) * 0.25, math.sin(angle) * 0.25, headZ - 0.6)
			att3.Position = Vector3.new(math.cos(angle + 0.8) * 1.1, math.sin(angle + 0.8) * 1.1, headZ + 0.5)
			bolt2.Enabled = true
		elseif bolt2.Enabled and now >= endTime then
			bolt2.Enabled = false
		end

		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list)
		for i, glyph3 in glyphs do
			local rz = elapsed * 1.4 + i * (2 * math.pi) / #glyphs
			table.insert(parts, glyph3.part)
			table.insert(
				list,
				cframe
					* CFrame.new(0, 0, headZ + 0.1 + math.sin(elapsed * 2 + i) * 0.3)
					* CFrame.Angles(0, 0, rz)
					* CFrame.new(1.05, 0, 0)
					* CFrame.Angles(0, 0, math.rad(-90))
					* CFrame.Angles(0, elapsed * 1.5 + i, 0)
			)
		end
		if glyph then
			local vector = groundFollower(now)
			glyph.gui.Enabled = vector ~= nil
			if glyph2 then glyph2.gui.Enabled = vector ~= nil end
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				local sum = math.floor(elapsed / 1.4) + SpearVFXKit.outCubic(seg(elapsed % 1.4, 0, 0.35))
				table.insert(parts, glyph.part)
				table.insert(list, cframe2)
				SpearVFXKit.setGlyph(glyph, 1, (1 - v2) * 0.2 + 0.1, sum * 30 % 360)
				if glyph2 then
					table.insert(parts, glyph2.part)
					table.insert(list, cframe2 + Vector3.new(0, 0.02, 0))
					SpearVFXKit.setGlyph(glyph2, 1, v2 * 0.35 + 0.35, -sum * 30 % 360)
				end
			end
		end
		if #parts > 0 then
			Workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return {
		Update = function() end,
		Destroy = function() bag:destroy() end,
	}
end

function IronSentinelSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.headZ + 0.7
	local z2 = spear.butt + (flag and 8 or 1.2)

	local att = bag:add(SpearVFXKit.att(handle, "IronStreakFront", Vector3.new(0, 0, z)))
	local att2 = bag:add(SpearVFXKit.att(handle, "IronStreakBack", Vector3.new(0, 0, z2)))
	SpearVFXKit.beam(att, att2, {
		Color = cs(0, rgb5, 0.25, color, 1, rgb3), Width0 = 0.42, Width1 = 0.06,
		Transparency = ns(0, 0, 0.7, 0.3, 1, 1),
		Brightness = 2.2,
		Segments = 2,
	})

	local beam = SpearVFXKit.beam(att, att2, {
		Texture = SpearVFXKit.Tex.Lightning, TextureMode = Enum.TextureMode.Wrap, TextureLength = 3, TextureSpeed = -6,
		Color = cs(0, rgb5, 1, color), Width0 = 0.7, Width1 = 0.25, Transparency = ns(0, 0, 0.8, 0.3, 1, 1),
		Brightness = 2.5,
		Segments = 1,
	})
	local att3 = bag:add(SpearVFXKit.att(handle, "IronFlightHead", Vector3.new(0, 0, spear.headZ)))
	SpearVFXKit.emitter(att3, {
		Name = "CrimsonChevrons",
		Texture = SpearVFXKit.Tex.Chevron, Color = cs(color), Locked = true,
		Size = ns(0, 0.45, 1, 0.25), Transparency = ns(0, 0.1, 0.7, 0.3, 1, 1), Lifetime = newNumberRange(0.25, 0.35),
		Speed = newNumberRange(9, 12), Direction = Enum.NormalId.Back, Spread = 4, Rate = 12, Brightness = 2,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = newNumberRange(180, 180),
	})
	local att4 = bag:add(SpearVFXKit.att(handle, "IronFlightTip", Vector3.new(0, 0, -spear.tip + 0.1)))
	SpearVFXKit.emitter(att4, {
		Name = "TipFlare",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb5), Locked = true,
		Size = ns(0, 0.9, 1, 0.3), Transparency = ns(0, 0.1, 1, 1), Lifetime = newNumberRange(0.07, 0.11),
		Rate = 22,
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att3, color, 12, 2) end

	local glyphs = {}
	for i = 1, SpearVFXKit.n(2, 1) do
		local glyph = SpearVFXKit.glyph(Iron, 3, 2.2, effects, { Brightness = 2.4, Transparency = 1 })
		glyph.part.Name = "IronShockCone"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end

	local list = {}
	local localCFrame
	if spear.head and spear.head:IsA("MeshPart") then
		localCFrame = handle.CFrame:ToObjectSpace(spear.head.CFrame)
		for i = 1, SpearVFXKit.n(3, 2) do
			local ironAfterimage = SpearVFXKit.cloneMesh(spear.head, 1, true)
			ironAfterimage.Name = "IronAfterimage"
			ironAfterimage.Material = Enum.Material.Neon
			ironAfterimage.Color = color
			ironAfterimage.Transparency = i * 0.15 + 0.45
			ironAfterimage.Parent = effects
			list[i] = bag:add(ironAfterimage)
		end
	end

	local now = os.clock()
	local list2 = {}
	local list3 = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		beam.Width0 = 0.45 + 0.4 * math.random()
		local cframe = handle.CFrame
		table.clear(list2)
		table.clear(list3)
		for i, item in list do
			table.insert(list2, item)
			table.insert(
				list3,
				cframe
					* CFrame.new(math.sin(timeLeft * 37 + i) * 0.07, math.cos(timeLeft * 29 + i) * 0.07, i * 1.1)
					* localCFrame
			)
		end
		for i, glyph in glyphs do
			local remainder = (timeLeft * 4 + i / #glyphs) % 1
			table.insert(list2, glyph.part)
			table.insert(
				list3,
				cframe * CFrame.new(0, 0, -spear.tip - 0.2 + remainder * 0.9) * CFrame.Angles(math.rad(90), 0, 0)
			)
			SpearVFXKit.setGlyph(
				glyph,
				lerp(0.3, 1, SpearVFXKit.outQuad(remainder)),
				lerp(0.05, 1, remainder),
				remainder * 60
			)
		end
		Workspace:BulkMoveTo(list2, list3, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function IronSentinelSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local ironSentinelImpact = Instance.new("Folder")
	ironSentinelImpact.Name = "IronSentinelImpact"
	ironSentinelImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(ironSentinelImpact, 3 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local degrees = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0.2),
		ironSentinelImpact
	)
	local att = SpearVFXKit.att(part, "Origin")
	local light = SpearVFXKit.light(att, color, 16, 0)

	local emitter = SpearVFXKit.emitter(att, {
		Name = "Sparks",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(0, rgb(255, 240, 210), 1, rgb4), Burst = 26,
		Size = ns(0, 0.28, 1, 0.05), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.5, 0.9),
		Speed = newNumberRange(20, 34),
		Spread = 70,
		Acceleration = Vector3.new(0, -45, 0),
		Drag = 1,
	})

	local emitter2 = SpearVFXKit.emitter(att, {
		Name = "HexPlates",
		Texture = SpearVFXKit.Tex.Hex, Color = cs(color), Burst = 14,
		Size = ns(0, 0.7, 1, 0.3), Transparency = ns(0, 0, 0.7, 0.1, 1, 1), Lifetime = newNumberRange(0.6, 1),
		Speed = newNumberRange(10, 18), Spread = 60, Acceleration = Vector3.new(0, -22, 0), RotSpeed = newNumberRange(-220, 220),
		LightEmission = 0.8,
		Brightness = 1.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "SteelDust",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb2:Lerp(rgb3, 0.55)), Burst = 10,
		Size = ns(0, 1, 1, 3), Transparency = ns(0, 0.35, 1, 1), Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(9, 14), Spread = 85,
		Drag = 5, LightEmission = 0, LightInfluence = 1,
		RotSpeed = newNumberRange(-30, 30),
	})

	local glyph = SpearVFXKit.glyph(Iron, 1, 12, ironSentinelImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2.4,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Iron, 3, 9, ironSentinelImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2,
		Transparency = 1,
		ZOffset = 0.2,
	})

	local list = {}

	for i = 1, 6 do
		local angle = (i - 1) / 6 * (2 * math.pi) + math.rad(degrees)
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local vector3_2 = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local g = SpearVFXKit.glyph(Iron, 2, 5, ironSentinelImpact, {
			Brightness = 2,
			Transparency = 1,
			DoubleSided = true,
		})
		g.part.Name = "ShieldFace"
		list[i] = {
			g = g,
			cf = CFrame.fromMatrix(vector + vector3 * 4.330127018922193 + Vector3.new(0, 2.5, 0), vector3_2, vector3),
		}
	end

	local list2 = {}
	for i = 1, 3 do
		local angle = random:NextNumber(0, 2 * math.pi)
		local att2 = SpearVFXKit.att(part, "BoltTop" .. i, Vector3.new(math.cos(angle) * 5, 26, math.sin(angle) * 5))
		local att3 = SpearVFXKit.att(
			part,
			"BoltBottom" .. i,
			Vector3.new(math.cos(angle) * 0.6, -0.2, math.sin(angle) * 0.6)
		)
		local beam = bolt(att2, att3, 1.5)
		beam.Enabled = false
		list2[i] = { beam = beam, from = (i - 1) * 0.12, to = (i - 1) * 0.12 + 0.09 }
	end

	local flag = false
	local flag2 = false
	local parts = {}
	local list3 = {}
	SpearVFXKit.run(3, function(p)
		local v = 0
		for _, item in list2 do
			local enabled = p >= item.from and p < item.to
			item.beam.Enabled = enabled
			if enabled then v = 1 end
		end
		light.Brightness = math.max(v * 3.5, 1.6 * (1 - seg(p, 0.3, 2.6)))

		SpearVFXKit.setGlyph(
			glyph,
			lerp(1.35, 1, SpearVFXKit.outCubic(seg(p, 0, 0.12))),
			seg(p, 2.1, 2.9) + (1 - seg(p, 0, 0.05)),
			degrees
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.5, 1, SpearVFXKit.outBack(seg(p, 0.05, 0.3))),
			if p < 0.05 then 1 else lerp(0.1, 1, seg(p, 1.9, 2.8)),
			degrees + p * 8
		)

		local result = SpearVFXKit.inQuad(seg(p, 0.06, 0.2))
		if not flag and p >= 0.2 then
			flag = true
			emitter:Emit(math.max(1, math.floor(14 * SpearVFXKit.RateScale)))
		end
		local seg2 = seg(p, 1.25, 1.42)
		if not flag2 and p >= 1.25 then
			flag2 = true
			emitter2:Emit(math.max(1, math.floor(18 * SpearVFXKit.RateScale)))
		end
		table.clear(parts)
		table.clear(list3)
		for _, item in list do
			table.insert(parts, item.g.part)
			table.insert(list3, item.cf + Vector3.new(0, 9 * (1 - result), 0))
			SpearVFXKit.setGlyph(item.g, 1 + 0.15 * seg2, if p < 0.06 then 1 else lerp(0.15, 1, seg2), 0)
		end
		Workspace:BulkMoveTo(parts, list3, Enum.BulkMoveMode.FireCFrameChanged)
	end, function()
		ironSentinelImpact:Destroy()
	end)
	return 3
end

return IronSentinelSpear