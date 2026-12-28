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

local color = rgb(230, 236, 255)
local color1 = rgb(199, 125, 255)
local color2 = rgb(166, 77, 255)
local rgb2 = rgb(20, 26, 74)
local Lunar = SpearVFXKit.Atlas.Lunar

local LunarEclipseCelestialSpear = {}
local function bell(x): number
	return math.sin(math.pi * x)
end

local vectors = {
	Vector3.new(-1.1, 0.2, -3.6),
	Vector3.new(-0.4, 0.5, -4.3),
	Vector3.new(0.4, 0.1, -4),
	Vector3.new(1, 0.4, -4.8),
	Vector3.new(0.3, 0.6, -5.4),
	Vector3.new(-0.6, 0.3, -5.1),
}

function LunarEclipseCelestialSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, butt, _tip = spear.handle, spear.butt, spear.tip
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "LunarMoon", Vector3.new(0, 0, -1.95)))
	local billboard = SpearVFXKit.billboard(Lunar, 1, 5.6, att, {
		Brightness = 2,
		Transparency = 0.1,
		CamOffset = Vector3.new(0, 0, -1.4),
	})
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 8, att, {
		Brightness = 1.6,
		Color = color2,
		Transparency = 0.55,
		CamOffset = Vector3.new(0, 0, -1.6),
	})
	SpearVFXKit.emitter(att, {
		Name = "MoonstonePulse", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color1), Locked = true,
		Size = ns(0, 1, 0.5, 1.5, 1, 1), Transparency = ns(0, 1, 0.3, 0.3, 1, 1), Lifetime = newNumberRange(0.6, 0.8), Rate = 6, Brightness = 2.4,
	})
	SpearVFXKit.emitter(att, {
		Name = "StarField", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, color, 1, color1), Size = ns(0, 0, 0.5, 0.3, 1, 0),
		Transparency = ns(0, 0, 1, 0.2), Lifetime = newNumberRange(1.8, 3.2), Speed = newNumberRange(1.2, 2.4), Spread = 180, Drag = 2.5, Rate = 5,
		Rotation = newNumberRange(0, 0),
	})
	SpearVFXKit.emitter(att, {
		Name = "LunarDust", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color, 1, color1), Size = ns(0, 0.12, 1, 0.05),
		Transparency = ns(0, 0.1, 1, 1), Lifetime = newNumberRange(4, 6.5), Speed = newNumberRange(0.3, 0.8), Spread = 180, Acceleration = Vector3.new(0, -0.5, 0),
		Rate = 3,
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color2, 12, 1.4)

	local list = {}
	for i = 1, SpearVFXKit.n(2, 1) do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(16, 12), {
			Name = "CosmicRibbon" .. i, TextureSpeed = 1, Brightness = 2.5,
			Color0 = if i == 1 then color1 else color, Color1 = color2,
			Width = function(p)
				return 0.08 + 0.3 * bell(p) ^ 0.6
			end,
			Trans = function(p)
				return 1 - bell(p) ^ 0.4
			end,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local comets = {
		SpearVFXKit.comet(handle, {
			Color = cs(0, rgb(255, 255, 255), 0.35, color, 1, color1),
			Width = 0.22,
			Radius = 2.1,
			Arc = 1.3,
			Z = -1.95,
			Speed = 2.41660973353061,
			ZWobble = 0.4,
			ZLag = 0.2,
			Brightness = 2.6,
		}),
		SpearVFXKit.comet(handle, {
			Color = cs(0, rgb(240, 220, 255), 0.35, color1, 1, color2),
			Width = 0.2,
			Radius = 2.5,
			Arc = 1.2,
			Z = -2.25,
			Speed = -1.8479956785822313,
			Phase = math.pi,
			ZWobble = 0.5,
			ZLag = 0.2,
			Brightness = 2.4,
		}),
	}
	bag:add(function()
		for _, comet in comets do
			comet:Destroy()
		end
	end)
	local list2 = {}
	for i = 1, SpearVFXKit.n(6, 3) do
		local att2 = bag:add(SpearVFXKit.att(handle, "Crescent" .. i))
		local bb = SpearVFXKit.billboard(Lunar, 2, 0.7, att2, {
			Brightness = 2.2,
			Color = if i % 2 == 0 then color1 else color,
			Transparency = 0.05,
		})
		list2[i] = { a = att2, bb = bb, orbit = if i <= 3 then 1 else 2, k = (i - 1) % 3 }
	end
	local instance, billboards
	if not SpearVFXKit.Mobile then
		instance = SpearVFXKit.path(handle, #vectors, {
			Name = "Constellation", Straight = true, Color0 = color, Color1 = color1, Brightness = 2.4,
			Width = function(): number return 0.05 end, Trans = function(): number return 0.1 end,
		})
		instance:Set(vectors)
		bag:add(function() instance:Destroy() end)
		billboards = {}
		for k, _ in vectors do
			billboards[k] = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 0.55, instance.atts[k], {
				Brightness = 2.6,
				Color = color,
				Transparency = 1,
			})
		end
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2, groundAnchor, beam
	if groundFollower then
		glyph = SpearVFXKit.glyph(Lunar, 0, 9.5, effects, { Brightness = 1.9, Transparency = 0.1 })
		glyph.part.Name = "LunarEclipseSigil"
		bag:add(glyph.part)
		glyph2 = SpearVFXKit.glyph(Lunar, 3, 12.5, effects, { Brightness = 1.8, Transparency = 0.45, ZOffset = 0.1 })
		bag:add(glyph2.part)
		groundAnchor = bag:add(SpearVFXKit.groundAnchor("LunarGround", effects))
		if not SpearVFXKit.Mobile then
			local att2 = SpearVFXKit.att(groundAnchor, "MoonbeamTop", Vector3.new(0, 15, 0))
			beam = SpearVFXKit.beam(att2, att, {
				Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color, 1, color1), Width0 = 2.2, Width1 = 1.2,
				Transparency = ns(0, 1, 0.25, 0.7, 1, 0.6), Brightness = 1.6, Segments = 2,
			})
			bag:add(beam)
		end
	end

	local startTime = os.clock()
	local list3 = {}
	local list4 = {}
	local cframe = CFrame.new(0, 0, -1.95) * CFrame.Angles(0.35, 0.2, 0)
	local cframe2 = CFrame.new(0, 0, -2.15) * CFrame.Angles(-0.5, -0.35, 0.2)
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		for _, comet in comets do
			comet:Update(elapsed)
		end
		for i, item in list do
			item:Set(SpearVFXKit.helixPts(
				item.n,
				butt - 0.3,
				-1.45,
				function(p)
					return 0.5 + 0.4 * bell(p)
				end,
				2,
				elapsed * 1.6 + i * math.pi,
				0.05
			))
		end
		local v = math.sin(elapsed * (2 * math.pi) / 3) * 0.5 + 0.5
		if light then light.Brightness = v * 1.2 + 0.9 end
		billboard.img.Rotation = elapsed * 18 % 360
		billboard.img.ImageTransparency = (1 - v) * 0.15 + 0.05
		billboard2.img.ImageTransparency = (1 - v) * 0.15 + 0.5
		for _, item in list2 do
			local v2 = if item.orbit == 1 then 2 else 2.6
			local v3 = if item.orbit == 1 then 3.6 else 5
			local cframe3 = if item.orbit == 1 then cframe else cframe2
			local sum = (item.orbit == 1 and 1 or -1) * elapsed * (2 * math.pi) / v3 + item.k * (2 * math.pi) / 3
			item.a.Position = cframe3 * Vector3.new(math.cos(sum) * v2, math.sin(sum) * v2, 0)
			item.bb.img.Rotation = math.deg(sum) + 90
		end
		if instance then
			local v2 = elapsed % 6 / 6
			local product = seg(v2, 0, 0.55) * (#vectors - 1)
			local remaining = 1 - seg(v2, 0.85, 1)
			for i, beam2 in instance.beams do
				local clamped = math.clamp(product - (i - 1), 0, 1)
				beam2.Transparency = NumberSequence.new(1 - 0.85 * remaining * clamped)
			end
			for i, billboard3 in billboards do
				local clamped = math.clamp(product - (i - 2), 0, 1)
				billboard3.img.ImageTransparency = 1 - remaining * clamped * (math.sin(elapsed * 6 + i) * 0.25 + 0.75)
				billboard3.img.Rotation = elapsed * 40 + i * 20
			end
		end
		table.clear(list3)
		table.clear(list4)
		if glyph then
			local vector = groundFollower(now)
			local enabled = vector ~= nil
			glyph.gui.Enabled = enabled
			glyph2.gui.Enabled = enabled
			if beam then beam.Enabled = enabled end
			if vector then
				local cframe3 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(list3, glyph.part)
				table.insert(list4, cframe3)
				table.insert(list3, glyph2.part)
				table.insert(list4, cframe3 + Vector3.new(0, 0.02, 0))
				table.insert(list3, groundAnchor)
				table.insert(list4, cframe3)
				SpearVFXKit.setGlyph(glyph, 1, (1 - v) * 0.2 + 0.05, elapsed * 9 % 360)
				SpearVFXKit.setGlyph(glyph2, 1, v * 0.25 + 0.4, -elapsed * 5 % 360)
				if beam then
					local v2 = math.sin(elapsed * (2 * math.pi) / 5) * 0.5 + 0.5
					beam.Transparency = ns(0, 1, 0.25, v2 * 0.2 + 0.62, 1, v2 * 0.2 + 0.55)
				end
			end
		end
		if #list3 > 0 then
			Workspace:BulkMoveTo(list3, list4, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function LunarEclipseCelestialSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle = spear.handle
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.butt + (flag and 9 or 2)
	local v = if flag then 1 else 0.6
	local att = bag:add(SpearVFXKit.att(handle, "LunarFlightMoon", Vector3.new(0, 0, -1.95)))
	local att2 = bag:add(SpearVFXKit.att(handle, "LunarFlightTail", Vector3.new(0, 0, z)))
	local att3 = bag:add(SpearVFXKit.att(handle, "LunarWakeA", Vector3.new(0, 0, -1.35)))
	SpearVFXKit.beam(att3, att2, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color2, 0.5, rgb(60, 50, 160), 1, rgb2), Width0 = v * 2 + 0.5, Width1 = 0.4,
		Transparency = ns(0, 0.25, 1, 1), Brightness = 1.8, Segments = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "MoonFlare", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(rgb(248, 244, 255)), Locked = true,
		Size = ns(0, 3.2, 1, 2), Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(0.1, 0.14), Rate = 22, Brightness = 2.4,
	})
	SpearVFXKit.emitter(att, {
		Name = "CrescentTrails", Texture = SpearVFXKit.Tex.Crescent, Color = cs(0, color, 1, color1), Locked = true,
		Size = ns(0, 0.5, 1, 0.2), Transparency = ns(0, 0, 0.7, 0.2, 1, 1), Lifetime = newNumberRange(0.35, 0.5), Speed = newNumberRange(5, 9),
		Direction = Enum.NormalId.Back, Spread = 35, Rate = 10, RotSpeed = newNumberRange(-240, 240),
	})
	SpearVFXKit.emitter(att, {
		Name = "Stars", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, color, 1, color1), Locked = true,
		Size = ns(0, 0.4, 1, 0), Transparency = ns(0, 0, 1, 0.3), Lifetime = newNumberRange(0.3, 0.5), Speed = newNumberRange(6, 11),
		Direction = Enum.NormalId.Back, Spread = 30, Rate = 25, Rotation = newNumberRange(0, 45),
	})
	SpearVFXKit.emitter(att, {
		Name = "Twinkles", Texture = SpearVFXKit.Tex.Spark, Color = cs(color), Locked = true,
		Size = ns(0, 0, 0.3, 0.25, 1, 0), Transparency = ns(0, 0, 1, 0.3), Lifetime = newNumberRange(0.4, 0.7), Speed = newNumberRange(3, 6),
		Direction = Enum.NormalId.Back, Spread = 60, Rate = 14,
	})
	local list = {}
	for i = 1, 2 do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(14, 10), {
			Name = "LunarRibbon" .. i, TextureSpeed = -2.5, Brightness = 2.8,
			Color0 = if i == 1 then color1 else color, Color1 = if i == 1 then color2 else color1,
			Width = function(x) return 0.3 * (1 - x) + 0.06 end, Trans = function(x)
				return 0.9 * x ^ 2
			end,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local instance = SpearVFXKit.path(handle, 6, {
		Name = "ConstellationStreak", Straight = true, Color0 = color, Color1 = color1, Brightness = 2.6,
		Width = function(): number return 0.05 end, Trans = function(x) return 0.1 + 0.8 * x end,
	})
	bag:add(function() instance:Destroy() end)
	local glyphs = {}
	for i = 1, SpearVFXKit.n(3, 2) do
		local glyph = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 3.4, effects, {
			Brightness = 2.3,
			Color = if i % 2 == 0 then color1 else color,
			Transparency = 1,
		})
		glyph.img.Size = UDim2.fromScale(0.6, 1)
		glyph.part.Name = "EclipseRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color2, 14, 2.2)

	local now = os.clock()
	local parts = {}
	local list2 = {}
	local vectors = ({})
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for i, item in list do
			local v2 = (i - 1) * math.pi
			for j = 1, item.n do
				local ratio = (j - 1) / (item.n - 1)
				local product = (0.3 + 0.7 * ratio ^ 0.7) * v
				vectors[j] = Vector3.new(
					math.sin(ratio * 6 - timeLeft * 8 + v2) * product,
					math.cos(ratio * 6 - timeLeft * 8 + v2) * product * 0.45,
					-1.45 + (z - -1.95 - 0.5) * ratio
				)
			end
			for j = item.n + 1, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		for i = 1, 6 do
			local v2 = (i - 1) / 5
			vectors[i] = Vector3.new(
				(i % 2 * 2 - 1) * 0.5 * v + math.sin(timeLeft * 3 + i) * 0.2,
				v * 0.6 + math.cos(timeLeft * 2 + i) * 0.25,
				lerp(0, math.min(z, spear.butt + 3), v2) + timeLeft * 1.5 % 1 * 0.6
			)
		end
		for i = 7, #vectors do
			vectors[i] = nil
		end
		instance:Set(vectors)
		if light then
			light.Brightness = math.max(0, math.sin(timeLeft * (2 * math.pi) / 1.4)) * 1 + 1.6
		end
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list2)
		local sum = spear.butt + (flag and 4 or 0.5)
		for i, glyph in glyphs do
			local remainder = (timeLeft / (#glyphs * 0.5) + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph.part)
			table.insert(list2, cframe * CFrame.new(0, 0, lerp(-1.95, sum, remainder)) * SpearVFXKit.FACE_AXIS)
			local yScale = lerp(0.45, 1, SpearVFXKit.outQuad(remainder)) * v + (1 - v) * 0.4
			glyph.img.Size = UDim2.fromScale(yScale * 0.6, yScale)
			glyph.img.ImageTransparency = lerp(0.05, 1, remainder ^ 1.3)
		end
		Workspace:BulkMoveTo(parts, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function LunarEclipseCelestialSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local lunarEclipseImpact = Instance.new("Folder")
	lunarEclipseImpact.Name = "LunarEclipseImpact"
	lunarEclipseImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(lunarEclipseImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0),
		lunarEclipseImpact
	)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.4, 0))
	local att2 = SpearVFXKit.att(part, "Eclipse", Vector3.new(0, 11, 0))
	local light = SpearVFXKit.light(att, color2, 20, 0)
	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(rgb(245, 238, 255)), Burst = 2, Size = ns(0, 10, 1, 3),
		Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.2, 0.28), Brightness = 2.2,
	})
	SpearVFXKit.emitter(att, {
		Name = "CrescentBurst", Texture = SpearVFXKit.Tex.Crescent, Color = cs(0, color, 1, color1), Burst = 12,
		Size = ns(0, 0.9, 1, 0.4), Transparency = ns(0, 0, 0.8, 0.1, 1, 1), Lifetime = newNumberRange(0.9, 1.3), Speed = newNumberRange(10, 16),
		Spread = 70, Drag = 2, Acceleration = Vector3.new(0, -4, 0),
		RotSpeed = newNumberRange(-300, 300),
	})
	SpearVFXKit.emitter(att, {
		Name = "SilverVioletBurst", Texture = SpearVFXKit.Tex.Star4, Color = cs(0, color, 0.5, color1, 1, color2), Burst = 14,
		Size = ns(0, 0, 0.2, 1, 1, 0), Transparency = ns(0, 0, 1, 0.2), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(6, 13), Spread = 80,
		Drag = 2,
		Rotation = newNumberRange(0, 45),
	})
	local part2 = SpearVFXKit.part(
		"StarfallSource",
		Vector3.new(16, 0.2, 16),
		SpearVFXKit.groundCF(vector, 16),
		lunarEclipseImpact
	)
	local emitter = SpearVFXKit.emitter(part2, {
		Name = "Starfall", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, color, 1, color1),
		Size = ns(0, 0.5, 1, 0.3), Transparency = ns(0, 0, 0.8, 0.1, 1, 1), Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(28, 40),
		Direction = Enum.NormalId.Bottom, Spread = 8, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = newNumberRange(0, 0),
		Squash = NumberSequence.new(2.5),
		Brightness = 2,
	})
	local glyph = SpearVFXKit.glyph(Lunar, 0, 15, lunarEclipseImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2.1,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Lunar, 3, 19, lunarEclipseImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2,
		Transparency = 1,
		ZOffset = 0.1,
	})
	local glyphs = {}
	for i = 1, 3 do
		glyphs[i] = SpearVFXKit.glyph(SpearVFXKit.Tex.Ring, nil, 18, lunarEclipseImpact, {
			CFrame = SpearVFXKit.groundCF(vector, i * 0.01 + 0.11), Brightness = 2.4,
			Color = if i == 2 then color1 else color,
			Transparency = 1,
			ZOffset = 0.2,
		})
	end

	local billboard = SpearVFXKit.billboard(Lunar, 1, 9, att2, { Brightness = 2.2, Transparency = 1 })
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 13, att2, {
		Brightness = 1.8,
		Color = color2,
		Transparency = 1,
		CamOffset = Vector3.new(0, 0, -1),
	})
	local beam = SpearVFXKit.beam(att2, att, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, rgb(255, 255, 255), 1, color1), Width0 = 0, Width1 = 0,
		Transparency = ns(0, 0.1, 1, 0.2), Brightness = 2.6, Segments = 2,
	})
	local beam2 = SpearVFXKit.beam(att2, att, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(rgb(255, 255, 255)), Width0 = 0, Width1 = 0,
		Transparency = ns(0, 0.2, 1, 0.3),
		Brightness = 3,
		Segments = 2,
	})
	SpearVFXKit.run(3.2, function(p)
		light.Brightness = 4 * seg(p, 0, 0.04) * (1 - seg(p, 0.04, 0.8)) + 1.6 * (1 - seg(p, 0.8, 3))
		emitter.Rate = if p > 0.45 and p < 1.9 then SpearVFXKit.n(22, 10) else 0
		emitter.Enabled = emitter.Rate > 0
		local seg2 = seg(p, 2.4, 3.1)
		local result = SpearVFXKit.outCubic(seg(p, 0, 0.45))
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.55, 1, result),
			if p < 0.01 then 1 else lerp(lerp(1, 0.05, result), 1, seg2),
			number + 90 * (1 - result) + p * 9
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.7, 1, SpearVFXKit.outCubic(seg(p, 0.1, 0.55))),
			if p < 0.1 then 1 else lerp(0.35, 1, seg2),
			-number - p * 6
		)
		for i, glyph3 in glyphs do
			local v = (i - 1) * 0.16
			SpearVFXKit.setGlyph(
				glyph3,
				lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, v, v + 0.7))),
				if v > p then 1 else lerp(0, 1, seg(p, v + 0.1, v + 0.7)),
				0
			)
		end
		local result2 = SpearVFXKit.outBack(seg(p, 0.1, 0.45))
		billboard.img.Size = UDim2.fromScale(result2, result2)
		billboard.img.ImageTransparency = if p < 0.1 then 1 else lerp(0.05, 1, seg(p, 2.4, 2.95))
		billboard.img.Rotation = p * 20
		billboard2.img.ImageTransparency =
			if p < 0.1 then 1 else lerp(0.45, 1, math.max(1 - seg(p, 0.1, 0.5), seg(p, 2.2, 2.95)))
		local product = 1.6 * SpearVFXKit.outCubic(seg(p, 0.35, 0.5)) * (1 - SpearVFXKit.inQuad(seg(p, 1.2, 1.7)))
		beam.Width0, beam.Width1 = product * 0.8, product * 1.3
		beam2.Width0, beam2.Width1 = product * 0.25, product * 0.4
	end, function()
		lunarEclipseImpact:Destroy()
	end)
	return 3.2
end

return LunarEclipseCelestialSpear