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

local color = rgb(242, 227, 189)
local rgb2 = rgb(232, 162, 58)
local rgb3 = rgb(92, 242, 196)
local rgb4 = rgb(222, 255, 246)
local rgb5 = rgb(74, 53, 36)
local Bone = SpearVFXKit.Atlas.Bone

local BoneHunterSpear = {}

local function boneShard(x)
	local boneShard2 = Instance.new("WedgePart")
	boneShard2.Name = "BoneShard"
	boneShard2.Size = Vector3.new(0.07, 0.36, 0.15) * x
	boneShard2.Color = color
	boneShard2.Material = Enum.Material.SmoothPlastic
	boneShard2.Anchored = true
	boneShard2.CanCollide = false
	boneShard2.CanQuery = false
	boneShard2.CanTouch = false
	boneShard2.CastShadow = false
	return boneShard2
end

function BoneHunterSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "BoneIdleCore", Vector3.new(0, 0, headZ)))
	SpearVFXKit.emitter(att, {
		Name = "SpiritGlow",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(rgb3), Locked = true,
		Size = ns(0, 1, 0.5, 1.5, 1, 0.9), Transparency = ns(0, 1, 0.3, 0.4, 1, 1),
		Lifetime = newNumberRange(0.5, 0.7),
		Rate = 8,
		Brightness = 2,
	})

	SpearVFXKit.emitter(att, {
		Name = "SpiritWisps",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb4, 1, rgb3),
		Size = ns(0, 0.16, 0.4, 0.4, 1, 0.7), Transparency = ns(0, 1, 0.25, 0.55, 1, 1),
		Lifetime = newNumberRange(1, 1.5), Speed = newNumberRange(0.3, 0.8), Spread = 180, Drag = 1, Acceleration = Vector3.new(0, 1.8, 0), Rate = 6,
		RotSpeed = newNumberRange(-40, 40),
		LightEmission = 0.9,
	})
	SpearVFXKit.emitter(att, {
		Name = "OchreChevrons",
		Texture = SpearVFXKit.Tex.Chevron, Color = cs(rgb2),
		Size = ns(0, 0, 0.2, 0.28, 1, 0.2), Transparency = ns(0, 1, 0.2, 0.1, 0.75, 0.25, 1, 1),
		Lifetime = newNumberRange(1.1, 1.5), Speed = newNumberRange(0.6, 1.2), Spread = 180, Drag = 2, Acceleration = Vector3.new(0, 1.4, 0),
		Rate = 2.4,
		Rotation = newNumberRange(0, 0),
		LightEmission = 0.7,
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, rgb3, 7, 1.1) end

	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb4, 0.35, rgb3, 1, rgb3), Width = 0.3, Radius = 1, Arc = 1.6, Brightness = 3,
		Z = headZ + 0.15,
		Speed = 3.4,
		ZWobble = 0.35,
		ZLag = 0.35,
	})

	bag:add(function() instance:Destroy() end)

	local list = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local boneShard2 = boneShard(i * 0.1 + 0.9)
		boneShard2.Parent = effects
		list[i] = bag:add(boneShard2)
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2
	if groundFollower then
		glyph = SpearVFXKit.glyph(Bone, 0, 7, effects, { Brightness = 1.7, Transparency = 0.2 })
		glyph.part.Name = "BoneHunterSigil"
		bag:add(glyph.part)
		if not SpearVFXKit.Mobile then
			glyph2 = SpearVFXKit.glyph(Bone, 3, 7, effects, {
				Scale = 0.42,
				Brightness = 1.4,
				Transparency = 0.5,
				ZOffset = 0.1,
			})
			glyph2.part.Name = "BoneHunterSigilInner"
			bag:add(glyph2.part)
		end
	end

	local startTime = os.clock()
	local list2 = {}
	local list3 = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		local cframe = handle.CFrame
		table.clear(list2)
		table.clear(list3)
		for rz, item in list do
			local rz2 = elapsed * 1.9 + rz * math.pi * 2 / #list
			table.insert(list2, item)
			table.insert(
				list3,
				cframe
					* CFrame.new(0, 0, headZ + 0.2 + math.sin(elapsed * 2.3 + rz) * 0.35)
					* CFrame.Angles(0, 0, rz2)
					* CFrame.new(0.8, 0, 0)
					* CFrame.Angles(elapsed * 3 + rz, elapsed * 2.2, rz)
			)
		end
		if glyph then
			local vector = groundFollower(now)
			glyph.gui.Enabled = vector ~= nil
			if glyph2 then glyph2.gui.Enabled = vector ~= nil end
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				local v = math.sin(elapsed * 3.9) * 0.5 + 0.5
				table.insert(list2, glyph.part)
				table.insert(list3, cframe2)
				SpearVFXKit.setGlyph(glyph, 1, (1 - v) * 0.25 + 0.1, elapsed * 14 % 360)
				if glyph2 then
					table.insert(list2, glyph2.part)
					table.insert(list3, cframe2 + Vector3.new(0, 0.02, 0))
					SpearVFXKit.setGlyph(glyph2, v * 0.05 + 0.4, (1 - v) * 0.3 + 0.4, -elapsed * 22 % 360)
				end
			end
		end
		if #list2 > 0 then
			Workspace:BulkMoveTo(list2, list3, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return {
		Update = function() end,
		Destroy = function() bag:destroy() end,
	}
end

function BoneHunterSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.headZ + 0.55
	local z2 = spear.butt + (flag and 7 or 1)
	local curveSize = if flag then 0.85 else 0.4
	local list = {}
	for i = 1, 2 do
		local a0 = bag:add(SpearVFXKit.att(handle, "BraidFront" .. i, Vector3.new(0, 0, z)))
		local a1 = bag:add(SpearVFXKit.att(handle, "BraidBack" .. i, Vector3.new(0, 0, z2)))
		local beam = SpearVFXKit.beam(a0, a1, {
			Color = cs(0, rgb4, 0.3, rgb3, 1, rgb(40, 150, 130)), Width0 = 0.26, Width1 = 0.05,
			Transparency = ns(0, 0.1, 0.6, 0.35, 1, 1),
			Segments = 18,
			Brightness = 1.8,
		})

		beam.CurveSize0 = curveSize
		beam.CurveSize1 = curveSize
		list[i] = { a0 = a0, a1 = a1, phase = (i - 1) * math.pi }
	end

	local glyphs = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph(Bone, 2, 3.2, effects, { Brightness = 2, Transparency = 1 })
		glyph.part.Name = "BoneDrumRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end

	local att = bag:add(SpearVFXKit.att(handle, "BoneFlightHead", Vector3.new(0, 0, spear.headZ)))
	SpearVFXKit.emitter(att, {
		Name = "BoneChips",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(color), Locked = true,
		Size = ns(0, 0.22, 1, 0.08), Transparency = ns(0, 0, 0.7, 0.1, 1, 1), Lifetime = newNumberRange(0.22, 0.38),
		Speed = newNumberRange(3, 6), Direction = Enum.NormalId.Back, Spread = 35, Rate = 16,
		RotSpeed = newNumberRange(-400, 400),
		LightEmission = 0.15,
		LightInfluence = 0.6,
	})

	SpearVFXKit.emitter(att, {
		Name = "SpiritHalo",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(rgb3), Locked = true,
		Size = ns(0, 1.3, 1, 1.7), Transparency = ns(0, 0.6, 1, 1), Lifetime = newNumberRange(0.12, 0.18),
		Rate = 14,
	})
	local att2 = bag:add(SpearVFXKit.att(handle, "BoneFlightTip", Vector3.new(0, 0, -spear.tip + 0.15)))
	SpearVFXKit.emitter(att2, {
		Name = "SpiritFlare",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb4, 1, rgb3), Locked = true,
		Size = ns(0, 1.2, 1, 0.35), Transparency = ns(0, 0.1, 1, 1), Lifetime = newNumberRange(0.08, 0.14), Rate = 24,
		Rotation = newNumberRange(0, 45),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, rgb3, 12, 2) end

	local now = os.clock()
	local parts = {}
	local cframes = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for _, item in list do
			local angle = timeLeft * 9 + item.phase
			local vector3 = Vector3.new(math.cos(angle), math.sin(angle), 0)
			item.a0.CFrame = CFrame.fromMatrix(Vector3.new(0, 0, z), vector3, Vector3.zAxis)
			item.a1.CFrame = CFrame.fromMatrix(Vector3.new(0, 0, z2), vector3, Vector3.zAxis)
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(cframes)
		local sum = spear.butt + (flag and 3 or 0.4)
		for i, glyph in glyphs do
			local remainder = (timeLeft * 1.7 + i / #glyphs) % 1
			local lerped = lerp(spear.headZ - 0.2, sum, remainder)
			table.insert(parts, glyph.part)
			table.insert(cframes, cframe * CFrame.new(0, 0, lerped) * CFrame.Angles(math.rad(90), 0, 0))
			SpearVFXKit.setGlyph(
				glyph,
				lerp(0.22, 1, SpearVFXKit.outQuad(remainder)),
				lerp(0.05, 1, remainder ^ 1.3),
				(timeLeft * 90 + i * 40) % 360
			)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function BoneHunterSpear.Impact(p, vector, seed): number
	local spear = SpearVFXKit.spear(p)
	local random = Random.new(seed)
	local boneHunterImpact = Instance.new("Folder")
	boneHunterImpact.Name = "BoneHunterImpact"
	boneHunterImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(boneHunterImpact, 3.1 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0.2),
		boneHunterImpact
	)
	local att = SpearVFXKit.att(part, "Origin")
	local light = SpearVFXKit.light(att, rgb3, 20, 0)

	SpearVFXKit.emitter(att, {
		Name = "EarthDust",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb5:Lerp(color, 0.4)), Burst = 12,
		Size = ns(0, 1, 1, 3.2), Transparency = ns(0, 0.35, 1, 1), Lifetime = newNumberRange(0.6, 1),
		Speed = newNumberRange(10, 16), Spread = 82, Drag = 5, LightEmission = 0, LightInfluence = 1, RotSpeed = newNumberRange(-30, 30),
	})
	SpearVFXKit.emitter(att, {
		Name = "BoneChips",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(color), Burst = 12,
		Size = ns(0, 0.34, 1, 0.2), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.6, 0.95),
		Speed = newNumberRange(12, 20), Spread = 48, Acceleration = Vector3.new(0, -40, 0),
		RotSpeed = newNumberRange(-500, 500),
		LightEmission = 0.1,
		LightInfluence = 0.7,
	})

	SpearVFXKit.emitter(att, {
		Name = "SpiritFlash",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb4), Burst = 2,
		Size = ns(0, 6, 1, 1), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.18, 0.24),
	})
	local emitter = SpearVFXKit.emitter(att, {
		Name = "SpiritWisps",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb(190, 255, 232), 1, rgb3), Burst = 12, Rate = 10,
		Size = ns(0, 0.6, 0.5, 1.3, 1, 1.8), Transparency = ns(0, 1, 0.15, 0.45, 1, 1), Lifetime = newNumberRange(1, 1.6),
		Speed = newNumberRange(5, 11), Spread = 28, Acceleration = Vector3.new(0, 5, 0), Drag = 1.4, LightEmission = 0.9,
		RotSpeed = newNumberRange(-50, 50),
	})

	local glyph = SpearVFXKit.glyph(Bone, 1, 13, boneHunterImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2.3,
		Scale = 0.2,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Bone, 2, 14, boneHunterImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2.2,
		Scale = 0.1,
		Transparency = 1,
		ZOffset = 0.2,
	})

	local att2 = SpearVFXKit.att(part, "ColumnBottom", Vector3.new(0, -0.2, 0))
	local att3 = SpearVFXKit.att(part, "ColumnTop", Vector3.new(0, 16, 0))
	local beam = SpearVFXKit.beam(att2, att3, {
		Color = cs(0, rgb4, 0.12, rgb3, 1, rgb(30, 175, 150)), Width0 = 0, Width1 = 0, Segments = 2,
		Transparency = ns(0, 0.1, 0.5, 0.4, 1, 1),
		Brightness = 1.4,
		TextureSpeed = 1.6,
		LightEmission = 0.55,
	})

	local beam2 = SpearVFXKit.beam(att2, att3, {
		Color = cs(rgb4), Width0 = 0, Width1 = 0, Segments = 2,
		Transparency = ns(0, 0.35, 0.6, 0.8, 1, 1),
		Brightness = 1.4,
		LightEmission = 0.7,
	})

	local list = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local g = SpearVFXKit.glyph(Bone, 3, 6, boneHunterImpact, { Brightness = 2, Scale = 0.3, Transparency = 1 })
		list[i] = { g = g, y = (i - 1) * 3.3 + 2.2, delay = i * 0.07 + 0.08 }
	end

	local list2 = {}
	local head = spear and spear.head
	local count = SpearVFXKit.n(10, 6)
	for i = 1, count do
		local angle = (i - 1) / count * math.pi * 2 + random:NextNumber(-0.12, 0.12)
		local part2

		if head and head:IsA("MeshPart") then
			part2 = head:Clone()
			for _, surfaceAppearance in part2:GetChildren() do
				if not surfaceAppearance:IsA("SurfaceAppearance") then
					surfaceAppearance:Destroy()
				end
			end
			part2.Size = head.Size * random:NextNumber(1.7, 2.4)
		else
			part2 = Instance.new("WedgePart")
			part2.Name = "BoneShard"
			part2.Size = Vector3.new(0.35, 1.8000001, 0.75)
			part2.Color = color
			part2.Material = Enum.Material.SmoothPlastic
			part2.Anchored = true
			part2.CanCollide = false
			part2.CanQuery = false
			part2.CanTouch = false
			part2.CastShadow = false
		end

		part2.Name = "BoneSpike"
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
		part2.CastShadow = false
		part2.Transparency = 0
		part2.LocalTransparencyModifier = 0
		local z = part2.Size.Z
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local unit = (Vector3.yAxis + vector3 * 0.42).Unit
		local sum = vector + vector3 * random:NextNumber(3.4, 4.2)
		local position = sum + unit * (z * 0.4)
		local cframe = CFrame.lookAt(position, position + unit, vector3)
			* CFrame.Angles(0, 0, random:NextNumber(0, math.pi))
		part2.CFrame = cframe - unit * z
		part2.Parent = boneHunterImpact
		list2[i] = {
			part = part2,
			final = cframe,
			up = unit,
			len = z,
			delay = i % 2 * 0.035 + 0.03 + random:NextNumber(0, 0.04),
		}
	end

	local parts = {}
	local list3 = {}
	SpearVFXKit.run(3.1, function(p)
		local product = seg(p, 0, 0.05) * (1 - seg(p, 0.05, 1.5))
		light.Brightness = 6 * product
		if p > 1.2 then emitter.Enabled = false end

		local result = SpearVFXKit.outCubic(seg(p, 0, 0.2))
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.2, 1, result),
			lerp(1, 0.05, seg(p, 0, 0.06)) + 0.95 * seg(p, 2.2, 3),
			number + p * 5
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, 0, 0.45))),
			lerp(0, 1, seg(p, 0.1, 0.5)),
			-number
		)

		local width0 = 3.4 * SpearVFXKit.outCubic(seg(p, 0.02, 0.16)) * (1 - SpearVFXKit.inQuad(seg(p, 0.9, 1.9)))
		local width1 = width0 * 0.55
		beam.Width0 = width0
		beam.Width1 = width1
		beam2.Width0, beam2.Width1 = width0 * 0.3, width0 * 0.15

		table.clear(parts)
		table.clear(list3)
		for _, item in list do
			local seg2 = seg(p, item.delay, item.delay + 1.5)
			table.insert(parts, item.g.part)
			table.insert(list3, SpearVFXKit.groundCF(vector, item.y + 2.5 * SpearVFXKit.outQuad(seg2)))
			SpearVFXKit.setGlyph(
				item.g,
				lerp(0.3, 1, SpearVFXKit.outCubic(seg(p, item.delay, item.delay + 0.35))),
				if p < item.delay then 1 else lerp(0.05, 1, seg(p, item.delay + 0.7, item.delay + 1.5)),
				p * 60 % 360
			)
		end
		for _, item in list2 do
			local result2 = SpearVFXKit.outBack(seg(p, item.delay, item.delay + 0.2))
			local transparency = seg(p, 1.9, 2.5)
			table.insert(parts, item.part)
			table.insert(
				list3,
				item.final - item.up * (item.len * (1 - result2 + SpearVFXKit.inQuad(transparency) * 0.9))
			)
			item.part.Transparency = transparency
		end
		Workspace:BulkMoveTo(parts, list3, Enum.BulkMoveMode.FireCFrameChanged)
	end, function()
		boneHunterImpact:Destroy()
	end)
	return 3.1
end

return BoneHunterSpear