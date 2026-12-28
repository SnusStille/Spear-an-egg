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

local color0 = rgb(232, 247, 255)
local color = rgb(111, 246, 255)
local color1 = rgb(31, 209, 193)
rgb(10, 58, 64)
local Abyss = SpearVFXKit.Atlas.Abyss

local AbyssalTridentSpear = {}
local function bell(x): number
	return math.sin(math.pi * x)
end

local function droplet()
	local part = SpearVFXKit.part("Droplet", Vector3.new(0.22, 0.22, 0.22))
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.15
	return part
end

function AbyssalTridentSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ, butt, tip = spear.handle, spear.headZ, spear.butt, spear.tip
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "AbyssPearl", Vector3.new(0, 0, -1.24)))
	local att2 = bag:add(SpearVFXKit.att(handle, "AbyssHead", Vector3.new(0, 0, headZ)))
	SpearVFXKit.emitter(att, {
		Name = "PearlHeartbeat", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color0), Locked = true,
		Size = ns(0, 0.9, 0.5, 1.4, 1, 0.9), Transparency = ns(0, 1, 0.3, 0.3, 1, 1), Lifetime = newNumberRange(0.5, 0.7), Rate = 7, Brightness = 2.4,
	})
	SpearVFXKit.emitter(att2, {
		Name = "Bubbles", Texture = SpearVFXKit.Tex.Bubble, Color = cs(color0), Size = ns(0, 0, 0.15, 0.2, 1, 0.26),
		Transparency = ns(0, 1, 0.15, 0.1, 0.85, 0.2, 1, 1), Lifetime = newNumberRange(3, 5), Speed = newNumberRange(0.4, 0.9), Spread = 180,
		Acceleration = Vector3.new(0, 1.1, 0), Drag = 1, Rate = 3, LightEmission = 0.4,
		Rotation = newNumberRange(0, 0),
	})
	SpearVFXKit.emitter(att2, {
		Name = "Plankton", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color, 1, color1), Size = ns(0, 0, 0.3, 0.12, 1, 0),
		Transparency = ns(0, 0.2, 1, 0.6), Lifetime = newNumberRange(5, 8), Speed = newNumberRange(0.3, 0.7), Spread = 180, Drag = 0.8, Rate = 4,
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color, 12, 1.4)

	local list = {}
	for i = 1, 2 do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(18, 12), {
			Name = "WaterSpiral" .. i, Texture = SpearVFXKit.Tex.RibbonFoam, TextureSpeed = 1.8, TextureLength = 1,
			Color0 = color0, Color1 = color1, Brightness = 2.6,
			Width = function(p)
				return 0.08 + 0.36 * bell(p) ^ 0.6
			end,
			Trans = function(p)
				return 1 - bell(p) ^ 0.35
			end,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local list2 = {}
	local cframes = { CFrame.Angles(0.55, 0, 0), CFrame.Angles(-0.45, 0.65, 0), CFrame.Angles(0.25, -0.75, 0.35) }
	for i = 1, SpearVFXKit.n(3, 2) do
		local instance = SpearVFXKit.path(handle, 14, {
			Name = "OceanCurrent" .. i, Texture = SpearVFXKit.Tex.RibbonFoam, TextureSpeed = 1.2,
			Color0 = color0, Color1 = color, Brightness = 2.3,
			Width = function(x) return 0.06 + 0.26 * (1 - x) end, Trans = function(x)
				return 0.05 + 0.9 * x ^ 1.3
			end,
		})
		list2[i] = {
			p = instance,
			r = ({ 1.9, 2.3, 1.6 })[i],
			speed = ({ 2.855993321445266, math.rad(-100), 2.1666156231653746 })[i],
			tilt = cframes[i],
		}
		bag:add(function() instance:Destroy() end)
	end
	local entries = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		entries[i] = droplet()
		entries[i].Parent = effects
		bag:add(entries[i])
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2, glyph3, groundAnchor
	local list3 = {}
	if groundFollower then
		glyph = SpearVFXKit.glyph(Abyss, 0, 9, effects, { Brightness = 1.9, Transparency = 0.1 })
		glyph.part.Name = "AbyssalTridentSigil"
		bag:add(glyph.part)
		glyph2 = SpearVFXKit.glyph(Abyss, 3, 12, effects, { Brightness = 1.7, Transparency = 0.5, ZOffset = 0.1 })
		bag:add(glyph2.part)
		glyph3 = SpearVFXKit.glyph(Abyss, 2, 10, effects, { Brightness = 2, Transparency = 1, ZOffset = 0.2 })
		bag:add(glyph3.part)
		groundAnchor = bag:add(SpearVFXKit.groundAnchor("AbyssGround", effects))
		if not SpearVFXKit.Mobile then
			for i = 1, 3 do
				local top = SpearVFXKit.att(groundAnchor, "ShaftTop" .. i)
				local bottom = SpearVFXKit.att(groundAnchor, "ShaftBottom" .. i)
				local beam = SpearVFXKit.beam(top, bottom, {
					Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color0, 1, color), Width0 = 2.2, Width1 = 3.2,
					Transparency = ns(0, 0.55, 0.6, 0.75, 1, 1), Brightness = 1.4, LightEmission = 1, Segments = 2,
				})
				list3[i] = { top = top, bottom = bottom, beam = beam }
			end
		end
	end

	local startTime = os.clock()
	local list4 = {}
	local list5 = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		for i, item in list do
			item:Set(SpearVFXKit.helixPts(
				item.n,
				butt - 0.3,
				-tip + 0.4,
				function(p)
					return 0.55 + 0.35 * bell(p)
				end,
				2.4,
				elapsed * 2.6 + i * math.pi,
				0.06
			))
		end
		local cframe = CFrame.new(0, 0, headZ + 0.6)
		for _, item in list2 do
			item.p:Set(SpearVFXKit.ringPts(
				item.p.n,
				item.r,
				cframe * item.tilt,
				elapsed * item.speed,
				math.rad(-270) * math.sign(item.speed)
			))
		end
		local v = math.max(0, math.sin(elapsed * (2 * math.pi) / 2)) ^ 8
		if light then
			light.Brightness = v * 1.6 + 1 + math.sin(elapsed * (2 * math.pi) / 4) * 0.4
		end
		local handleCFrame = handle.CFrame
		table.clear(list4)
		table.clear(list5)
		for i, entry in entries do
			local angle = elapsed * (2 * math.pi) / 2.6 + i * (2 * math.pi) / #entries
			table.insert(list4, entry)
			table.insert(
				list5,
				handleCFrame
					* CFrame.new(
						math.cos(angle) * 1.05,
						math.sin(angle) * 1.05,
						headZ - 0.4 + math.sin(elapsed * 2 + i) * 0.3
					)
			)
		end
		if glyph then
			local vector = groundFollower(now)
			local enabled = vector ~= nil
			glyph.gui.Enabled = enabled
			glyph2.gui.Enabled = enabled
			glyph3.gui.Enabled = enabled
			for _, item in list3 do
				item.beam.Enabled = enabled
			end
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(list4, glyph.part)
				table.insert(list5, cframe2)
				table.insert(list4, glyph2.part)
				table.insert(list5, cframe2 + Vector3.new(0, 0.02, 0))
				table.insert(list4, glyph3.part)
				table.insert(list5, cframe2 + Vector3.new(0, 0.04, 0))
				table.insert(list4, groundAnchor)
				table.insert(list5, cframe2)
				SpearVFXKit.setGlyph(glyph, 1, (1 - v) * 0.2 + 0.08, elapsed * 12 % 360)
				SpearVFXKit.setGlyph(
					glyph2,
					math.sin(elapsed) * 0.05 + 0.95,
					math.sin(elapsed * 1.3) * 0.2 + 0.55,
					-elapsed * 18 % 360
				)
				local v2 = elapsed % 2.4 / 2.4
				SpearVFXKit.setGlyph(glyph3, lerp(0.3, 1.1, SpearVFXKit.outQuad(v2)), lerp(0.3, 1, v2), elapsed * 8)
				for i, item in list3 do
					local angle = i * 2.1 + math.sin(elapsed * (2 * math.pi) / (5.5 + i)) * 0.4
					item.top.Position = Vector3.new(math.cos(angle) * 1.5, 13, math.sin(angle) * 1.5)
					item.bottom.Position = Vector3.new(math.cos(angle + 0.3) * 2.6, 0, math.sin(angle + 0.3) * 2.6)
					item.beam.Transparency = ns(0, math.sin(elapsed * 1.3 + i) * 0.25 + 0.55, 0.6, 0.78, 1, 1)
				end
			end
		end
		if #list4 > 0 then
			Workspace:BulkMoveTo(list4, list5, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function AbyssalTridentSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local v = headZ + 0.4
	local z = spear.butt + (flag and 9 or 2)
	local v2 = if flag then 1 else 0.6
	local list = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(14, 10), {
			Name = "WaterRibbon" .. i, Texture = SpearVFXKit.Tex.RibbonFoam, TextureSpeed = -3,
			Color0 = color0, Color1 = color1, Brightness = 2.8,
			Width = function(x) return 0.45 * (1 - x) + 0.1 end, Trans = function(x)
				return 0.9 * x ^ 2
			end,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local glyphs = {}
	for i = 1, SpearVFXKit.n(6, 3) do
		local glyph = SpearVFXKit.glyph(Abyss, 2, 3.6, effects, { Brightness = 2.4, Transparency = 1 })
		glyph.part.Name = "VortexRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end
	local glyphs2 = {}
	for i = 1, SpearVFXKit.n(2, 1) do
		local glyph = SpearVFXKit.glyph(Abyss, 3, 4.2, effects, { Brightness = 2, Transparency = 1 })
		glyph.part.Name = "TidalRing"
		bag:add(glyph.part)
		glyphs2[i] = glyph
	end
	local glyph = SpearVFXKit.glyph(Abyss, 2, 2.6, effects, { Brightness = 2.6, Transparency = 1 })
	bag:add(glyph.part)

	local att = bag:add(SpearVFXKit.att(handle, "AbyssFlightHead", Vector3.new(0, 0, headZ)))
	local att2 = bag:add(SpearVFXKit.att(handle, "AbyssFlightPearl", Vector3.new(0, 0, -1.24)))
	local att3 = bag:add(SpearVFXKit.att(handle, "AbyssWakeA", Vector3.new(0, 0, headZ + 0.5)))
	local att4 = bag:add(SpearVFXKit.att(handle, "AbyssWakeB", Vector3.new(0, 0, z)))
	SpearVFXKit.beam(att3, att4, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color, 1, color1), Width0 = v2 * 1.8 + 0.4, Width1 = 0.3,
		Transparency = ns(0, 0.35, 1, 1), Brightness = 1.8, Segments = 2,
	})
	SpearVFXKit.emitter(att2, {
		Name = "PearlFlare", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color0), Locked = true,
		Size = ns(0, 2, 1, 1.2), Transparency = ns(0, 0.25, 1, 1), Lifetime = newNumberRange(0.1, 0.15), Rate = 18, Brightness = 2.3,
	})
	SpearVFXKit.emitter(att, {
		Name = "BubbleStream", Texture = SpearVFXKit.Tex.Bubble, Color = cs(color0), Locked = true,
		Size = ns(0, 0.3, 1, 0.15), Transparency = ns(0, 0, 1, 0.6), Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(5, 9),
		Direction = Enum.NormalId.Back, Spread = 30, Rate = 18, LightEmission = 0.4, Rotation = newNumberRange(0, 0),
	})
	SpearVFXKit.emitter(att, {
		Name = "Spray", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 1, color), Locked = true,
		Size = ns(0, 0.22, 1, 0), Transparency = ns(0, 0, 1, 0.5), Lifetime = newNumberRange(0.2, 0.35), Speed = newNumberRange(8, 14),
		Direction = Enum.NormalId.Back, Spread = 35, Rate = 30,
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att2, color, 14, 2.2)

	local now = os.clock()
	local parts = {}
	local list2 = {}
	local vectors = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for i, item in list do
			for j = 1, item.n do
				local ratio = (j - 1) / (item.n - 1)
				local angle = i * (2 * math.pi) / #list + timeLeft * 8 + ratio * 6
				local product = (0.3 + 0.8 * ratio ^ 0.7) * v2
				vectors[j] = Vector3.new(math.cos(angle) * product, math.sin(angle) * product, v + (z - v) * ratio)
			end
			for j = item.n + 1, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		if light then
			light.Brightness = math.max(0, math.sin(timeLeft * (2 * math.pi))) * 1.2 + 1.6
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list2)
		local sum = spear.butt + (flag and 2.5 or 0.3)
		for i, glyph2 in glyphs do
			local remainder = (timeLeft / 0.7 + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph2.part)
			table.insert(list2, cframe * CFrame.new(0, 0, lerp(headZ - 0.3, sum, remainder)) * SpearVFXKit.FACE_AXIS)
			SpearVFXKit.setGlyph(
				glyph2,
				lerp(0.3, 1, remainder) * v2 + (1 - v2) * 0.4,
				lerp(0.1, 1, remainder ^ 1.4),
				(timeLeft * 520 + i * 50) % 360
			)
		end
		for i, glyph2 in glyphs2 do
			local remainder = (timeLeft / 1.2 + (i - 1) / #glyphs2) % 1
			table.insert(parts, glyph2.part)
			table.insert(list2, cframe * CFrame.new(0, 0, lerp(-0.5, sum + 1, remainder)) * SpearVFXKit.FACE_AXIS)
			SpearVFXKit.setGlyph(
				glyph2,
				lerp(0.5, 1, remainder) * v2 + (1 - v2) * 0.3,
				lerp(0.2, 1, remainder),
				-timeLeft * 90 % 360
			)
		end
		local v3 = timeLeft % 0.25 / 0.25
		table.insert(parts, glyph.part)
		table.insert(list2, cframe * CFrame.new(0, 0, -spear.tip - 0.1 + v3 * 0.6) * SpearVFXKit.FACE_AXIS)
		SpearVFXKit.setGlyph(glyph, lerp(0.4, 1, v3), lerp(0.15, 1, v3), timeLeft * 300)
		Workspace:BulkMoveTo(parts, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

local function column(abyssalTridentImpact)
	local outer = SpearVFXKit.part("WaterColumn", Vector3.one, CFrame.new(0, -10000, 0), abyssalTridentImpact)
	outer.Shape = Enum.PartType.Cylinder
	outer.Material = Enum.Material.Glass
	outer.Color = rgb(70, 220, 230)
	outer.Transparency = 1
	local core = SpearVFXKit.part("WaterCore", Vector3.one, CFrame.new(0, -10000, 0), abyssalTridentImpact)
	core.Shape = Enum.PartType.Cylinder
	core.Material = Enum.Material.Neon
	core.Color = rgb(180, 250, 255)
	core.Transparency = 1
	local cap = SpearVFXKit.part("WaterCap", Vector3.one, CFrame.new(0, -10000, 0), abyssalTridentImpact)
	cap.Shape = Enum.PartType.Ball
	cap.Material = Enum.Material.Glass
	cap.Color = rgb(120, 235, 240)
	cap.Transparency = 1
	return { outer = outer, core = core, cap = cap }
end

function AbyssalTridentSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local abyssalTridentImpact = Instance.new("Folder")
	abyssalTridentImpact.Name = "AbyssalTridentImpact"
	abyssalTridentImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(abyssalTridentImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0),
		abyssalTridentImpact
	)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.3, 0))
	local light = SpearVFXKit.light(att, color, 20, 0)
	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color0), Burst = 2, Size = ns(0, 10, 1, 3),
		Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.2, 0.28), Brightness = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "SplashDroplets", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 1, color), Burst = 22,
		Size = ns(0, 0.34, 1, 0.1), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(14, 26),
		Spread = 40,
		Acceleration = Vector3.new(0, -40, 0),
	})

	local emitter = SpearVFXKit.emitter(att, {
		Name = "BubbleBurst", Texture = SpearVFXKit.Tex.Bubble, Color = cs(color0), Size = ns(0, 0.2, 1, 0.5),
		Transparency = ns(0, 0, 0.8, 0.2, 1, 1), Lifetime = newNumberRange(1.2, 1.8), Speed = newNumberRange(3, 8), Spread = 70, Acceleration = Vector3.new(0, 4, 0),
		Drag = 1.5, LightEmission = 0.4,
		Rotation = newNumberRange(0, 0),
	})
	SpearVFXKit.emitter(att, {
		Name = "FoamSpray", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, color0, 1, color), Burst = 10,
		Size = ns(0, 1.5, 1, 4), Transparency = ns(0, 0.35, 1, 1), Lifetime = newNumberRange(0.6, 1), Speed = newNumberRange(8, 14),
		Spread = 80,
		Drag = 4,
		LightEmission = 0.5,
	})

	local glyph = SpearVFXKit.glyph(Abyss, 0, 13, abyssalTridentImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Abyss, 1, 9, abyssalTridentImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.07),
		Brightness = 2.2,
		Transparency = 1,
		ZOffset = 0.1,
	})
	local glyphs = {}
	for i = 1, 3 do
		glyphs[i] = SpearVFXKit.glyph(Abyss, 3, i * 3 + 10, abyssalTridentImpact, {
			CFrame = SpearVFXKit.groundCF(vector, i * 0.01 + 0.08),
			Brightness = 2,
			Transparency = 1,
			ZOffset = 0.2,
		})
	end
	local glyph3 = SpearVFXKit.glyph(Abyss, 2, 19, abyssalTridentImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.13),
		Brightness = 2.4,
		Transparency = 1,
		ZOffset = 0.3,
	})
	local glyph4 = SpearVFXKit.glyph(Abyss, 2, 12, abyssalTridentImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.14),
		Brightness = 2.4,
		Transparency = 1,
		ZOffset = 0.3,
	})

	local list = {}
	local count = SpearVFXKit.n(5, 3)
	for i = 1, count do
		local column2 = column(abyssalTridentImpact)
		local pos, h, number2

		if i == 1 then
			pos = vector
			h = random:NextNumber(10, 12)
			number2 = 2.1
		else
			local angle = (i - 2) / (count - 1) * (2 * math.pi) + random:NextNumber(-0.3, 0.3)
			pos = vector + Vector3.new(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(2.6, 3.4)
			h = random:NextNumber(5.5, 8.5)
			number2 = random:NextNumber(1.3, 1.7)
		end
		local delay = (i - 1) * 0.04 + random:NextNumber(0, 0.03)
		column2.pos = pos
		column2.h = h
		column2.d = number2
		column2.delay = delay
		list[i] = column2
	end

	local flag = false
	local list2 = {}
	local cframes = {}
	local cframe = CFrame.Angles(0, 0, math.rad(90))
	SpearVFXKit.run(3.2, function(p)
		light.Brightness = 5 * seg(p, 0, 0.04) * (1 - seg(p, 0.04, 0.8)) + 1.6 * (1 - seg(p, 0.8, 3))
		if not flag and p > 0.2 then
			flag = true
			emitter:Emit(SpearVFXKit.n(12, 6))
		end
		SpearVFXKit.setGlyph(
			glyph3,
			lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, 0, 0.85))),
			lerp(0, 1, seg(p, 0.15, 0.85)),
			number
		)
		SpearVFXKit.setGlyph(
			glyph4,
			lerp(0.15, 1, SpearVFXKit.outQuad(seg(p, 0.15, 0.8))),
			if p < 0.15 then 1 else lerp(0, 1, seg(p, 0.3, 0.8)),
			-number
		)
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.5, 1, SpearVFXKit.outCubic(seg(p, 0, 0.35))),
			if p < 0.01 then 1 else lerp(0.05, 1, seg(p, 2.3, 3.1)),
			number + p * 12
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(1, 0.3, SpearVFXKit.inQuad(seg(p, 0.05, 3))),
			if p < 0.05 then 1 else lerp(0.05, 1, seg(p, 2.2, 3.1)),
			(number - p * 540) % 360
		)
		for i, glyph5 in glyphs do
			local v = (i - 1) * 0.1
			SpearVFXKit.setGlyph(
				glyph5,
				lerp(0.3, 1, SpearVFXKit.outCubic(seg(p, v, v + 0.4))),
				if v > p then 1 else lerp(0.15, 1, seg(p, 2.2 + v, 3)),
				number + i * 25 + p * (i % 2 == 0 and -10 or 10)
			)
		end
		table.clear(list2)
		table.clear(cframes)
		for _, item in list do
			local result = SpearVFXKit.outBack(seg(p, item.delay, item.delay + 0.28))
			local result2 = SpearVFXKit.inQuad(seg(p, 0.5 + item.delay, 0.9 + item.delay))
			local x = math.max(0.05, item.h * result * (1 - result2))
			local lerped = if p < item.delay then 1 else lerp(0, 1, result2)
			item.outer.Size = Vector3.new(x, item.d, item.d)
			item.core.Size = Vector3.new(x * 0.98, item.d * 0.45, item.d * 0.45)
			item.cap.Size = Vector3.one * item.d * 1.02
			item.outer.Transparency = lerp(0.35, 1, lerped)
			item.core.Transparency = lerp(0.45, 1, lerped)
			item.cap.Transparency = lerp(0.35, 1, lerped)
			table.insert(list2, item.outer)
			table.insert(cframes, CFrame.new(item.pos + Vector3.new(0, x / 2, 0)) * cframe)
			table.insert(list2, item.core)
			table.insert(cframes, CFrame.new(item.pos + Vector3.new(0, x / 2, 0)) * cframe)
			table.insert(list2, item.cap)
			table.insert(cframes, CFrame.new(item.pos + Vector3.new(0, x, 0)))
		end
		Workspace:BulkMoveTo(list2, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end, function()
		abyssalTridentImpact:Destroy()
	end)
	return 3.2
end

return AbyssalTridentSpear