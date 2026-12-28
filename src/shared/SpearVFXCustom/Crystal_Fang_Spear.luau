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

local rgb2 = rgb(232, 251, 255)
local color = rgb(191, 241, 255)
local rgb3 = rgb(47, 139, 255)
local rgb4 = rgb(255, 140, 230)
local Crystal = SpearVFXKit.Atlas.Crystal

local CrystalFangSpear = {}

local function backOut(seg, p)
	return 1 + (p + 1) * (seg - 1) ^ 3 + p * (seg - 1) ^ 2
end

local function iceShard(x)
	local iceShard2 = Instance.new("Part")
	iceShard2.Name = "IceShard"
	iceShard2.Size = Vector3.new(0.2, 0.2, 0.7) * x
	iceShard2.Color = color
	iceShard2.Material = Enum.Material.Glass
	iceShard2.Transparency = 0.1
	iceShard2.Anchored = true
	iceShard2.CanCollide = false
	iceShard2.CanQuery = false
	iceShard2.CanTouch = false
	iceShard2.CastShadow = false
	return iceShard2
end

local function crystal(spear, p)
	if spear and spear.head and spear.head:IsA("MeshPart") then
		local iceCrystal = SpearVFXKit.cloneMesh(spear.head, p)
		iceCrystal.Name = "IceCrystal"
		return iceCrystal
	end

	return iceShard(p * 3)
end

function CrystalFangSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "CrystalIdleCore", Vector3.new(0, 0, headZ)))
	SpearVFXKit.emitter(att, {
		Name = "FrostGlow",
		Texture = SpearVFXKit.Tex.Spark, Color = cs(color), Locked = true,
		Size = ns(0, 1.2, 0.5, 1.6, 1, 1.1), Transparency = ns(0, 1, 0.3, 0.5, 1, 1), Lifetime = newNumberRange(0.6, 0.8),
		Rate = 6,
	})
	SpearVFXKit.emitter(att, {
		Name = "Glints",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb2, 0.5, color, 1, rgb4), Locked = true,
		Size = ns(0, 0, 0.4, 0.8, 1, 0), Transparency = ns(0, 0, 1, 0.2), Lifetime = newNumberRange(0.3, 0.45),
		Speed = newNumberRange(0.6, 1.2), Spread = 180, Rate = 3.5, Rotation = newNumberRange(0, 45),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, color, 8, 1) end

	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb2, 0.4, color, 1, rgb3), Width = 0.24, Radius = 1.2, Arc = 1.4,
		Z = headZ + 0.2,
		Speed = 2.8,
		ZWobble = 0.3,
		ZLag = -0.3,
		Brightness = 2.4,
	})

	bag:add(function() instance:Destroy() end)

	local list = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local crystal2 = crystal(spear, i * 0.02 + 0.15)
		crystal2.Parent = effects
		list[i] = bag:add(crystal2)
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2, part, emitter
	local list2 = {}
	if groundFollower then
		glyph = SpearVFXKit.glyph(Crystal, 0, 7, effects, { Brightness = 1.8, Transparency = 0.15 })
		glyph.part.Name = "CrystalFangSigil"
		bag:add(glyph.part)
		if not SpearVFXKit.Mobile then
			glyph2 = SpearVFXKit.glyph(Crystal, 2, 7, effects, {
				Scale = 0.5,
				Brightness = 1.6,
				Transparency = 0.4,
				ZOffset = 0.1,
			})
			glyph2.part.Name = "CrystalFangSigilInner"
			bag:add(glyph2.part)
		end
		for i = 1, SpearVFXKit.n(6, 4) do
			local crystal2 = crystal(spear, i % 2 * 0.06 + 0.26)
			crystal2.Parent = effects
			list2[i] = bag:add(crystal2)
		end
		part = bag:add(SpearVFXKit.part("SnowCloud", Vector3.new(7, 0.2, 7), CFrame.new(), effects))
		emitter = SpearVFXKit.emitter(part, {
			Name = "Snow",
			Texture = SpearVFXKit.Tex.Spark, Color = cs(rgb2), Size = ns(0, 0.1, 1, 0.14),
			Transparency = ns(0, 1, 0.15, 0.1, 0.8, 0.2, 1, 1), Lifetime = newNumberRange(2.4, 3.2), Speed = newNumberRange(0.5, 1),
			Direction = Enum.NormalId.Bottom, Spread = 20, Acceleration = Vector3.new(0, -1.2, 0), Rate = 7,
			RotSpeed = newNumberRange(-60, 60),
			LightEmission = 0.6,
		})
		emitter.Shape = Enum.ParticleEmitterShape.Box
	end

	local startTime = os.clock()
	local list3 = {}
	local list4 = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		local cframe = handle.CFrame
		table.clear(list3)
		table.clear(list4)
		for i, item in list do
			local rz = -elapsed * 1.6 + i * (2 * math.pi) / #list
			table.insert(list3, item)
			table.insert(
				list4,
				cframe
					* CFrame.new(0, 0, headZ + 0.3 + math.sin(elapsed * 1.8 + i) * 0.4)
					* CFrame.Angles(0, 0, rz)
					* CFrame.new(1, 0, 0)
					* CFrame.Angles(elapsed * 1.3 + i, elapsed * 0.9, 0)
			)
		end
		if glyph then
			local vector = groundFollower(now)
			local enabled = vector ~= nil
			glyph.gui.Enabled = enabled
			if glyph2 then glyph2.gui.Enabled = enabled end
			emitter.Enabled = enabled
			for _, item in list2 do
				item.LocalTransparencyModifier = if enabled then 0 else 1
			end
			if vector then
				local v = math.sin(elapsed * 2.6) * 0.5 + 0.5
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(list3, glyph.part)
				table.insert(list4, cframe2)
				SpearVFXKit.setGlyph(glyph, 1, (1 - v) * 0.2 + 0.1, elapsed * 8 % 360)
				if glyph2 then
					table.insert(list3, glyph2.part)
					table.insert(list4, cframe2 + Vector3.new(0, 0.02, 0))
					SpearVFXKit.setGlyph(glyph2, 0.5, v * 0.3 + 0.35, -elapsed * 15 % 360)
				end
				table.insert(list3, part)
				table.insert(list4, CFrame.new(vector + Vector3.new(0, 7.5, 0)))
				for i, item in list2 do
					local angle = i * (2 * math.pi) / #list2 + elapsed * 0.3
					local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
					local unit = (Vector3.yAxis + vector3 * 0.3).Unit
					local position = vector
						+ vector3 * 3.1
						+ unit * (item.Size.Z * 0.35 + math.sin(elapsed * 3 + i) * 0.05)
					table.insert(list3, item)
					table.insert(list4, CFrame.lookAt(position, position + unit, vector3))
				end
			end
		end
		if #list3 > 0 then
			Workspace:BulkMoveTo(list3, list4, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return {
		Update = function() end,
		Destroy = function() bag:destroy() end,
	}
end

function CrystalFangSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.headZ + 0.8
	local z2 = spear.butt + (flag and 8 or 1.2)

	local att = bag:add(SpearVFXKit.att(handle, "CrystalRibbonFront", Vector3.new(0, 0, z)))
	local att2 = bag:add(SpearVFXKit.att(handle, "CrystalRibbonBack", Vector3.new(0, 0, z2)))
	SpearVFXKit.beam(att, att2, {
		Color = cs(0, rgb2, 0.35, color, 1, rgb3), Width0 = 0.6, Width1 = 0,
		Transparency = ns(0, 0, 0.6, 0.35, 1, 1),
		Brightness = 2,
		Segments = 2,
	})
	local att3 = bag:add(SpearVFXKit.att(handle, "CrystalFlightHead", Vector3.new(0, 0, spear.headZ)))
	SpearVFXKit.emitter(att3, {
		Name = "BreakingShards",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(0, rgb2, 1, color), Locked = true,
		Size = ns(0, 0.26, 1, 0.1), Transparency = ns(0, 0, 0.7, 0.1, 1, 1), Lifetime = newNumberRange(0.25, 0.4),
		Speed = newNumberRange(3, 7), Direction = Enum.NormalId.Back, Spread = 60, Rate = 14, RotSpeed = newNumberRange(-350, 350),
		LightEmission = 0.7,
	})
	local att4 = bag:add(SpearVFXKit.att(
		handle,
		"CrystalFlightMid",
		Vector3.new(0, 0, (spear.headZ + spear.butt) * 0.5)
	))
	SpearVFXKit.emitter(att4, {
		Name = "ShaftGlints",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb2, 1, rgb4), Locked = true,
		Size = ns(0, 0, 0.3, 0.6, 1, 0), Transparency = ns(0, 0, 1, 0.3), Lifetime = newNumberRange(0.15, 0.25),
		Speed = newNumberRange(0.5, 2), Spread = 180, Rate = 10, Rotation = newNumberRange(0, 45),
	})
	local att5 = bag:add(SpearVFXKit.att(handle, "CrystalFlightTip", Vector3.new(0, 0, -spear.tip + 0.1)))
	SpearVFXKit.emitter(att5, {
		Name = "TipFlare",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb2), Locked = true,
		Size = ns(0, 1.4, 1, 0.4), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.07, 0.11), Rate = 24,
		Rotation = newNumberRange(0, 45),
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att3, color, 12, 2) end

	local list = {}
	local sum = spear.butt + (flag and 4 or 0.6)
	for i = 1, SpearVFXKit.n(3, 2) do
		local g = SpearVFXKit.glyph(Crystal, 2, 3.2, effects, { Brightness = 2.4, Color = color, Transparency = 1 })
		g.part.Name = "FrostStamp"
		bag:add(g.part)
		list[i] = { g = g, z = lerp(spear.headZ + 0.8, sum - 1.5, (i - 1) / math.max(1, SpearVFXKit.n(3, 2) - 1)) }
	end

	local now = os.clock()
	local parts = {}
	local cframes = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(cframes)
		for i, item in list do
			local remainder = (timeLeft * 2.2 + i * 0.37) % 1
			table.insert(parts, item.g.part)
			table.insert(
				cframes,
				cframe * CFrame.new(0, 0, item.z + remainder * 1.5) * CFrame.Angles(math.rad(90), 0, 0)
			)
			SpearVFXKit.setGlyph(
				item.g,
				lerp(1, 0.55, remainder),
				lerp(0.05, 1, remainder ^ 0.8),
				(i * 20 + remainder * 60) % 360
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

function CrystalFangSpear.Impact(p, vector, seed): number
	local spear = SpearVFXKit.spear(p)
	local random = Random.new(seed)
	local crystalFangImpact = Instance.new("Folder")
	crystalFangImpact.Name = "CrystalFangImpact"
	crystalFangImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(crystalFangImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0.3),
		crystalFangImpact
	)
	local att = SpearVFXKit.att(part, "Origin")
	local light = SpearVFXKit.light(att, color, 22, 0)

	local emitter = SpearVFXKit.emitter(att, {
		Name = "WhiteFlash",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb2), Burst = 2,
		Size = ns(0, 8, 1, 2), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.18, 0.25), Rotation = newNumberRange(0, 45),
	})
	SpearVFXKit.emitter(att, {
		Name = "FrostMist",
		Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb2, 1, color), Burst = 10,
		Size = ns(0, 2, 1, 5), Transparency = ns(0, 0.45, 1, 1), Lifetime = newNumberRange(1.2, 1.8), Speed = newNumberRange(6, 10), Spread = 85,
		Drag = 3, LightEmission = 0.3, LightInfluence = 0.5,
		RotSpeed = newNumberRange(-25, 25),
	})
	local emitter2 = SpearVFXKit.emitter(att, {
		Name = "DiamondGlints",
		Texture = SpearVFXKit.Tex.Star4, Color = cs(0, rgb2, 0.5, color, 1, rgb4), Burst = 12,
		Size = ns(0, 0.8, 1, 0), Transparency = ns(0, 0, 1, 0.2), Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(4, 10), Spread = 70,
		Drag = 2,
		Rotation = newNumberRange(0, 45),
	})
	local emitter3 = SpearVFXKit.emitter(att, {
		Name = "Shatter",
		Texture = SpearVFXKit.Tex.Shard, Color = cs(0, rgb2, 1, color), Size = ns(0, 0.45, 1, 0.2),
		Transparency = ns(0, 0, 0.8, 0.1, 1, 1), Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(10, 20), Spread = 75, Acceleration = Vector3.new(0, -35, 0),
		RotSpeed = newNumberRange(-400, 400),
		LightEmission = 0.6,
	})
	local glyph = SpearVFXKit.glyph(Crystal, 3, 10, crystalFangImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 1.8,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Crystal, 0, 12, crystalFangImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2.2,
		Transparency = 1,
		ZOffset = 0.2,
	})
	local glyph3 = SpearVFXKit.glyph(Crystal, 1, 16, crystalFangImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.11),
		Brightness = 2.2,
		Transparency = 1,
		ZOffset = 0.4,
	})

	local list = {}
	local count = SpearVFXKit.n(8, 5)
	for i = 1, count do
		local angle = (i - 1) / count * (2 * math.pi) + random:NextNumber(-0.15, 0.15)
		local part2 = crystal(spear, random:NextNumber(1.3, 2))
		local z = part2.Size.Z
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local unit = (Vector3.yAxis + vector3 * random:NextNumber(0.45, 0.7)).Unit
		local position = vector + vector3 * random:NextNumber(2.4, 3.4) + unit * (z * 0.35)
		local cframe = CFrame.lookAt(position, position + unit, vector3)
			* CFrame.Angles(0, 0, random:NextNumber(0, math.pi))
		part2.CFrame = cframe - unit * z
		part2.Parent = crystalFangImpact
		list[i] = { part = part2, final = cframe, up = unit, len = z, delay = random:NextNumber(0, 0.05) }
	end

	local flag = false
	local parts = {}
	local list2 = {}
	SpearVFXKit.run(3.2, function(p)
		local product = seg(p, 0, 0.04) * (1 - seg(p, 0.04, 0.8))
		local product2 = seg(p, 1.6, 1.6400000000000001) * (1 - seg(p, 1.6400000000000001, 2.2))
		light.Brightness = math.max(product, product2 * 0.8) * 4 + 1 * (1 - seg(p, 0.8, 2.8))
		if not flag and p >= 1.6 then
			flag = true
			emitter3:Emit(math.max(1, math.floor(30 * SpearVFXKit.RateScale)))
			emitter2:Emit(math.max(1, math.floor(10 * SpearVFXKit.RateScale)))
			emitter:Emit(1)
		end

		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.6, 1, SpearVFXKit.outCubic(seg(p, 0, 0.15))),
			if p < 0.02 then 1 else lerp(0.1, 1, seg(p, 2.3, 3.1)),
			number
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.3, 1, SpearVFXKit.outBack(seg(p, 0.03, 0.35))),
			if p < 0.03 then 1 else lerp(0.05, 1, seg(p, 2.1, 3)),
			number + 60 * (1 - SpearVFXKit.outCubic(seg(p, 0.03, 0.5)))
		)
		SpearVFXKit.setGlyph(
			glyph3,
			lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, 0, 0.5))),
			lerp(0.05, 1, seg(p, 0.1, 0.55)),
			-number
		)

		table.clear(parts)
		table.clear(list2)
		local transparency = seg(p, 1.6, 1.7200000000000002)
		for _, item in list do
			local backOut2 = backOut(seg(p, item.delay, item.delay + 0.24), 3)
			table.insert(parts, item.part)
			table.insert(list2, item.final - item.up * (item.len * (1 - backOut2)) + item.up * (transparency * 0.3))
			item.part.Transparency = transparency
		end
		Workspace:BulkMoveTo(parts, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end, function()
		crystalFangImpact:Destroy()
	end)
	return 3.2
end

return CrystalFangSpear