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

local color = rgb(60, 255, 122)
local color2 = rgb(184, 255, 60)
local color1 = rgb(31, 154, 74)
local rgb2 = rgb(43, 29, 18)
local rgb3 = rgb(52, 74, 26)
local Venom = SpearVFXKit.Atlas.Venom

local VenomthornSpear = {}

local function bell(x): number
	return math.sin(math.pi * x)
end

function VenomthornSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ, butt = spear.handle, spear.headZ, spear.butt
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "VenomEye", Vector3.new(0, 0, -1)))
	local att2 = bag:add(SpearVFXKit.att(handle, "VenomBlade", Vector3.new(0, 0, headZ)))
	SpearVFXKit.emitter(att, {
		Name = "EyePulse", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color2), Locked = true,
		Size = ns(0, 1.1, 0.5, 1.6, 1, 1.1), Transparency = ns(0, 1, 0.3, 0.3, 1, 1), Lifetime = newNumberRange(0.5, 0.7), Rate = 8, Brightness = 2.5,
	})
	SpearVFXKit.emitter(att2, {
		Name = "BladeSheen", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color), Locked = true,
		Size = ns(0, 1.8, 1, 2.4), Transparency = ns(0, 1, 0.4, 0.72, 1, 1), Lifetime = newNumberRange(0.9, 1.1), Rate = 3,
	})
	SpearVFXKit.emitter(att2, {
		Name = "VenomDrips", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color2, 1, color),
		Size = ns(0, 0.17, 1, 0.06), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.2), Speed = newNumberRange(0, 0.3),
		Spread = 180,
		Acceleration = Vector3.new(0, -9, 0),
		Rate = 3,
	})

	SpearVFXKit.emitter(att2, {
		Name = "Spores", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color2, 1, color),
		Size = ns(0, 0, 0.2, 0.17, 1, 0), Transparency = ns(0, 0.1, 1, 0.4), Lifetime = newNumberRange(3.5, 5.5), Speed = newNumberRange(0.5, 1.1),
		Spread = 180,
		Acceleration = Vector3.new(0, 0.6, 0),
		Drag = 1.2,
		Rate = 4,
	})

	SpearVFXKit.emitter(att2, {
		Name = "ToxicRunes", Texture = SpearVFXKit.Tex.Runes4, Flipbook = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipMode = Enum.ParticleFlipbookMode.Random, Color = cs(color2), Size = ns(0, 0, 0.15, 0.34, 0.85, 0.3, 1, 0),
		Transparency = ns(0, 1, 0.15, 0.1, 0.8, 0.2, 1, 1), Lifetime = newNumberRange(3.2, 3.8), Speed = newNumberRange(0.6, 1), Spread = 180,
		Acceleration = Vector3.new(0, 0.7, 0), Drag = 1.5, Rate = 1.5,
		Rotation = newNumberRange(-15, 15), Brightness = 1.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "PoisonMist", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, color1, 1, rgb(10, 40, 20)),
		Size = ns(0, 1.2, 1, 3), Transparency = ns(0, 1, 0.3, 0.82, 1, 1), Lifetime = newNumberRange(5, 7), Speed = newNumberRange(0.2, 0.5),
		Spread = 180, Rate = 1.2, LightEmission = 0.3,
		RotSpeed = newNumberRange(-15, 15),
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color, 11, 1.4)

	local list = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(16, 12), {
			Name = "VenomStream" .. i, TextureSpeed = 1.4, Color0 = color2, Color1 = color,
			Width = function(p)
				return 0.08 + 0.32 * bell(p) ^ 0.7
			end,
			Trans = function(p)
				return 1 - bell(p) ^ 0.4
			end,
			Brightness = 2.8,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, rgb(240, 255, 200), 0.35, color2, 1, color), Width = 0.26, Radius = 1.3, Arc = 1.5,
		Z = headZ + 0.2, Speed = 2.9, ZWobble = 0.5, ZLag = 0.3, Brightness = 2.6,
	})
	bag:add(function() instance:Destroy() end)

	local spikes = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		spikes[i] = SpearVFXKit.spike(0.17, 0.62, rgb3, Enum.Material.Slate, effects)
		for _, part in spikes[i].parts do
			bag:add(part)
		end
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2, groundAnchor
	local paths = {}
	if groundFollower then
		glyph = SpearVFXKit.glyph(Venom, 0, 9, effects, { Brightness = 1.9, Transparency = 0.1 })
		glyph.part.Name = "VenomthornSigil"
		bag:add(glyph.part)
		glyph2 = SpearVFXKit.glyph(Venom, 2, 11, effects, { Brightness = 2, Transparency = 1, ZOffset = 0.1 })
		bag:add(glyph2.part)
		groundAnchor = bag:add(SpearVFXKit.groundAnchor("VenomGround", effects))
		if not SpearVFXKit.Mobile then
			for i = 1, 3 do
				local path = SpearVFXKit.path(groundAnchor, 9, {
					Name = "SpectralVine" .. i, Color0 = color, Color1 = color2, TextureSpeed = 0.6,
					Width = function(x) return 0.3 * (1 - x) + 0.06 end, Trans = function(x)
						return 0.02 + 0.55 * x
					end,
					Brightness = 2.8,
				})
				paths[i] = path
			end
		end
	end

	local startTime = os.clock()
	local list2 = {}
	local list3 = {}
	local list4 = table.create(9)
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		for i, item in list do
			item:Set(SpearVFXKit.helixPts(
				item.n,
				butt - 0.4,
				headZ + 0.7,
				function(p)
					return 0.5 + 0.5 * bell(p)
				end,
				1.7,
				elapsed * 2.4 + i * (2 * math.pi) / #list,
				0.07
			))
		end
		local v = math.sin(elapsed * (2 * math.pi) / 2.6) * 0.5 + 0.5
		if light then light.Brightness = v * 1.3 + 0.9 end
		local cframe = handle.CFrame
		table.clear(list2)
		table.clear(list3)
		for i, spike in spikes do
			local rz = elapsed * (2 * math.pi) / 3.4 + i * (2 * math.pi) / #spikes
			spike:Place(
				cframe
					* CFrame.new(0, 0, headZ + 0.5 + math.sin(elapsed * 1.7 + i) * 0.35)
					* CFrame.Angles(0, 0, rz)
					* CFrame.new(1.3, 0, 0)
					* CFrame.Angles(0, 0, math.rad(-90))
					* CFrame.Angles(0, elapsed * 2 + i, 0),
				list2,
				list3
			)
		end
		if glyph then
			local vector = groundFollower(now)
			local enabled = vector ~= nil
			glyph.gui.Enabled = enabled
			glyph2.gui.Enabled = enabled
			for _, path in paths do
				path:Enable(enabled)
			end
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(list2, glyph.part)
				table.insert(list3, cframe2)
				table.insert(list2, glyph2.part)
				table.insert(list3, cframe2 + Vector3.new(0, 0.02, 0))
				table.insert(list2, groundAnchor)
				table.insert(list3, cframe2)
				SpearVFXKit.setGlyph(glyph, v * 0.03 + 0.97, (1 - v) * 0.25 + 0.05, elapsed * 15 % 360)
				local v2 = elapsed % 2.6 / 2.6
				SpearVFXKit.setGlyph(
					glyph2,
					lerp(0.35, 1.05, SpearVFXKit.outQuad(v2)),
					lerp(0.25, 1, v2),
					-elapsed * 20
				)
				for i, path in paths do
					local v3 = (elapsed + i * 1.6) % 4.8 / 4.8
					local result = SpearVFXKit.outCubic(seg(v3, 0, 0.4))
					local angle = i * 2.1 + elapsed * 0.12
					local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
					local vector3_2 = Vector3.new(-vector3.Z, 0, vector3.X)
					for j = 1, 9 do
						local product = (j - 1) / 8 * result
						list4[j] = vector3 * (3.6 - 0.9 * product)
							+ Vector3.yAxis * (7 * product)
							+ vector3_2 * (math.sin(product * 5 + elapsed * 1.6 + i) * 0.55 * product)
					end
					path:Set(list4)
					path:Style(math.min(seg(v3, 0, 0.08), 1 - seg(v3, 0.72, 1)), 1)
				end
			end
		end
		if #list2 > 0 then
			Workspace:BulkMoveTo(list2, list3, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function VenomthornSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local v = headZ + 0.3
	local sum = spear.butt + (flag and 9 or 2)
	local v2 = if flag then 1 else 0.6
	local list = {}
	local list2 = ({})
	for i = 1, SpearVFXKit.n(3, 2) do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(14, 10), {
			Name = "VenomRibbon" .. i, TextureSpeed = -2.5, Color0 = color2, Color1 = color,
			Width = function(x) return 0.42 * (1 - x) + 0.08 end, Trans = function(x)
				return 0.9 * x ^ 2
			end,
			Brightness = 3,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	if not SpearVFXKit.Mobile then
		for i = 1, 2 do
			local instance = SpearVFXKit.path(handle, 10, {
				Name = "SpectralSnake" .. i, Color0 = rgb(220, 255, 150), Color1 = color1,
				Width = function(x) return 0.2 * (1 - x) + 0.04 end, Trans = function(x)
					return 0.8 * x
				end,
				Brightness = 2.6,
			})
			list2[i] = instance
			bag:add(function() instance:Destroy() end)
		end
	end
	local glyphs = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph(Venom, 2, 3, effects, { Brightness = 2.2, Transparency = 1 })
		glyph.part.Name = "VenomWakeRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end
	local spikes = {}
	for i = 1, 2 do
		spikes[i] = SpearVFXKit.spike(0.15, 0.5, rgb3, Enum.Material.Slate, effects)
		for _, part in spikes[i].parts do
			bag:add(part)
		end
	end

	local att = bag:add(SpearVFXKit.att(handle, "VenomFlightHead", Vector3.new(0, 0, headZ)))
	local att2 = bag:add(SpearVFXKit.att(handle, "VenomFlightTip", Vector3.new(0, 0, -spear.tip + 0.15)))
	SpearVFXKit.emitter(att2, {
		Name = "TipFlare", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color2), Locked = true,
		Size = ns(0, 2.6, 1, 1.4), Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(0.08, 0.14), Rate = 24, Brightness = 2.5,
	})
	SpearVFXKit.emitter(att2, {
		Name = "TipStar", Texture = SpearVFXKit.Tex.Star4, Color = cs(rgb(235, 255, 200)), Locked = true,
		Size = ns(0, 1.3, 1, 0.4), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.07, 0.1), Rate = 20, Rotation = newNumberRange(0, 45),
	})
	SpearVFXKit.emitter(att, {
		Name = "Leaves", Texture = SpearVFXKit.Tex.Shard, Color = cs(0, color2, 1, color1), Locked = true,
		Size = ns(0, 0.26, 1, 0.1), Transparency = ns(0, 0, 0.7, 0.1, 1, 1), Lifetime = newNumberRange(0.3, 0.45), Speed = newNumberRange(4, 8),
		Direction = Enum.NormalId.Back, Spread = 40, Rate = 14, RotSpeed = newNumberRange(-350, 350), LightEmission = 0.5,
	})
	SpearVFXKit.emitter(att, {
		Name = "SporeTrail", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color2, 1, color), Locked = true,
		Size = ns(0, 0.2, 1, 0), Transparency = ns(0, 0, 1, 0.5), Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(6, 11),
		Direction = Enum.NormalId.Back, Spread = 25, Rate = 20, Drag = 3,
	})
	if not SpearVFXKit.Mobile then SpearVFXKit.light(att, color, 14, 2.2) end

	local now = os.clock()
	local parts = {}
	local list3 = {}
	local vectors = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for i, item in list do
			for j = 1, item.n do
				local ratio = (j - 1) / (item.n - 1)
				local angle = i * (2 * math.pi) / #list + timeLeft * 9 + ratio * 5.5
				local product = (0.22 + 0.75 * ratio ^ 0.8) * v2
				vectors[j] = Vector3.new(math.cos(angle) * product, math.sin(angle) * product, v + (sum - v) * ratio)
			end
			for j = item.n + 1, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		for i, item in list2 do
			local sign = if i == 1 then 1 else -1
			for j = 1, item.n do
				local ratio = (j - 1) / (item.n - 1)
				local sin = math.sin(ratio * 9 - timeLeft * 16 + i)
				vectors[j] = Vector3.new(
					sign * (0.25 + 0.95 * ratio ^ 0.6) * v2 + sin * 0.3 * ratio,
					math.cos(ratio * 9 - timeLeft * 16 + i) * 0.25 * ratio,
					v + 0.4 + (sum - v) * ratio
				)
			end
			for j = item.n + 1, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list3)
		local sum2 = spear.butt + (flag and 3 or 0.5)
		for i, glyph in glyphs do
			local remainder = (timeLeft / 0.3 / #glyphs + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph.part)
			table.insert(list3, cframe * CFrame.new(0, 0, lerp(headZ, sum2, remainder)) * SpearVFXKit.FACE_AXIS)
			SpearVFXKit.setGlyph(
				glyph,
				lerp(0.25, 1, SpearVFXKit.outQuad(remainder)),
				lerp(0.05, 1, remainder ^ 1.2),
				(timeLeft * 200 + i * 60) % 360
			)
		end
		for i, spike in spikes do
			local rz = timeLeft * (2 * math.pi) / 1.1 * 2 + i * math.pi
			local lerped = lerp(-1.2, spear.butt - 0.5, (timeLeft * 0.9 + i * 0.5) % 1)
			spike:Place(
				cframe
					* CFrame.new(0, 0, lerped)
					* CFrame.Angles(0, 0, rz)
					* CFrame.new(0.45, 0, 0)
					* CFrame.Angles(math.rad(-90), 0, 0),
				parts,
				list3
			)
		end
		Workspace:BulkMoveTo(parts, list3, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function VenomthornSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local venomthornImpact = Instance.new("Folder")
	venomthornImpact.Name = "VenomthornImpact"
	venomthornImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(venomthornImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0),
		venomthornImpact
	)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.3, 0))
	local light = SpearVFXKit.light(att, color, 18, 0)
	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(rgb(220, 255, 160)), Burst = 2,
		Size = ns(0, 10, 1, 3), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.22, 0.3), Brightness = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "VenomExplosion", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, color2, 0.4, color, 1, color1), Burst = 14,
		Size = ns(0, 1.4, 1, 4), Transparency = ns(0, 0.25, 1, 1), Lifetime = newNumberRange(0.7, 1.2), Speed = newNumberRange(9, 16), Spread = 75,
		Drag = 4, LightEmission = 0.6,
		RotSpeed = newNumberRange(-40, 40),
	})
	SpearVFXKit.emitter(att, {
		Name = "Droplets", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color2, 1, color), Burst = 18,
		Size = ns(0, 0.32, 1, 0.1), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(14, 24),
		Spread = 45,
		Acceleration = Vector3.new(0, -38, 0),
	})

	local emitter = SpearVFXKit.emitter(att, {
		Name = "SporeCloud", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color2, 1, color),
		Size = ns(0, 0, 0.2, 0.3, 1, 0), Transparency = ns(0, 0, 1, 0.4), Lifetime = newNumberRange(1.4, 2.2), Speed = newNumberRange(3, 7),
		Spread = 80,
		Acceleration = Vector3.new(0, 2, 0),
		Drag = 1.5,
	})

	local emitter2 = SpearVFXKit.emitter(att, {
		Name = "RisingRunes", Texture = SpearVFXKit.Tex.Runes4, Flipbook = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipMode = Enum.ParticleFlipbookMode.Random, Color = cs(color2), Size = ns(0, 0, 0.15, 0.8, 0.85, 0.7, 1, 0),
		Transparency = ns(0, 1, 0.15, 0, 1, 1), Lifetime = newNumberRange(1, 1.4), Speed = newNumberRange(4, 7), Spread = 35, Drag = 2,
		Rotation = newNumberRange(-15, 15),
		Brightness = 2,
	})
	local glyph = SpearVFXKit.glyph(Venom, 3, 12, venomthornImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Venom, 0, 14, venomthornImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.07),
		Brightness = 2.1,
		Transparency = 1,
		ZOffset = 0.1,
	})
	local glyph3 = SpearVFXKit.glyph(Venom, 1, 12, venomthornImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.1),
		Brightness = 2.2,
		Transparency = 1,
		ZOffset = 0.2,
	})
	local glyphs = {}
	for i = 1, 3 do
		glyphs[i] = SpearVFXKit.glyph(Venom, 2, 17, venomthornImpact, {
			CFrame = SpearVFXKit.groundCF(vector, i * 0.01 + 0.12000000000000001),
			Brightness = 2.3,
			Transparency = 1,
			ZOffset = 0.3,
		})
	end

	local list = {}
	local count = SpearVFXKit.n(12, 6)
	for i = 1, count do
		local angle = (i - 1) / count * (2 * math.pi) + random:NextNumber(-0.12, 0.12)
		local h = random:NextNumber(2.6, 3.8)
		local spike = SpearVFXKit.spike(
			random:NextNumber(0.5, 0.7),
			h,
			if i % 3 == 0 then rgb3 else rgb2,
			Enum.Material.Wood,
			venomthornImpact
		)
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local unit = (Vector3.yAxis + vector3 * 0.38).Unit
		local sum = vector + vector3 * random:NextNumber(3.2, 4.2)
		local unit2 = unit:Cross(vector3).Unit
		list[i] = {
			s = spike,
			final = CFrame.fromMatrix(sum + unit * (h * 0.42), unit2, unit),
			up = unit,
			h = h,
			delay = 0.03 + random:NextNumber(0, 0.12),
		}
	end

	local list2 = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		local path = SpearVFXKit.path(part, 10, {
			Name = "VineLash" .. i, Color0 = color, Color1 = rgb(200, 255, 140), TextureSpeed = 1,
			Width = function(x) return 0.5 * (1 - x) + 0.1 end, Trans = function(x) return 0.3 * x end, Brightness = 3,
		})
		list2[i] = { p = path, a = (i - 0.5) / SpearVFXKit.n(4, 2) * (2 * math.pi) + random:NextNumber(-0.3, 0.3) }
	end

	local flag = false
	local flag2 = false
	local parts = {}
	local cframes = {}
	local list3 = ({})
	SpearVFXKit.run(3.2, function(p)
		light.Brightness = 5 * seg(p, 0, 0.04) * (1 - seg(p, 0.04, 0.8)) + 1.4 * (1 - seg(p, 0.8, 3))
		if not flag and p > 0.25 then
			flag = true
			emitter2:Emit(SpearVFXKit.n(4, 2))
		end
		if not flag2 and p > 0.8 then
			flag2 = true
			emitter:Emit(SpearVFXKit.n(10, 5))
		end

		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.6, 1, SpearVFXKit.outCubic(seg(p, 0, 0.15))),
			if p < 0.01 then 1 else lerp(0.05, 1, seg(p, 2.2, 3.05)),
			number
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.4, 1, SpearVFXKit.outCubic(seg(p, 0.02, 0.35))),
			if p < 0.02 then 1 else lerp(0.05, 1, seg(p, 2.3, 3.1)),
			number + p * 20
		)
		SpearVFXKit.setGlyph(
			glyph3,
			lerp(0.15, 1, SpearVFXKit.outBack(seg(p, 0.02, 0.45))),
			if p < 0.02 then 1 else lerp(0, 1, seg(p, 1.6, 2.5)),
			-number + 40 * (1 - SpearVFXKit.outCubic(seg(p, 0, 0.6)))
		)
		for i, glyph4 in glyphs do
			local v = (i - 1) * 0.12
			SpearVFXKit.setGlyph(
				glyph4,
				lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, v, v + 0.6))),
				if v > p then 1 else lerp(0, 1, seg(p, v + 0.1, v + 0.6)),
				number + i * 30
			)
		end

		table.clear(parts)
		table.clear(cframes)
		local transparency = seg(p, 1.9, 2.5)
		for _, item in list do
			local result = SpearVFXKit.outBack(seg(p, item.delay, item.delay + 0.22))
			item.s:Place(
				item.final - item.up * (item.h * (1 - result + SpearVFXKit.inQuad(transparency))),
				parts,
				cframes
			)
			item.s:SetTransparency(transparency)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

		local result = SpearVFXKit.outCubic(seg(p, 0.05, 0.5))
		local remaining = 1 - seg(p, 1.4, 2)
		for i, item in list2 do
			local vector3 = Vector3.new(math.cos(item.a), 0, math.sin(item.a))
			local vector3_2 = Vector3.new(-vector3.Z, 0, vector3.X)
			for j = 1, 10 do
				local product = (j - 1) / 9 * result
				list3[j] = vector3 * (1.2 + 2.6 * product * product)
					+ Vector3.yAxis * (6.5 * product)
					+ vector3_2 * (math.sin(product * 4 + p * 3 + i) * 0.5 * product)
			end
			item.p:Set(list3)
			item.p:Style(remaining, 1)
		end
	end, function()
		venomthornImpact:Destroy()
	end)
	return 3.2
end

return VenomthornSpear