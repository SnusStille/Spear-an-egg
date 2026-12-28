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

local color = rgb(244, 213, 138)
local color2 = rgb(227, 176, 75)
local color3 = rgb(201, 112, 58)
local color4 = rgb(111, 216, 255)
local color0 = rgb(255, 250, 235)
local Clock = SpearVFXKit.Atlas.Clock

local ClockworkPiercerSpear = {}
local function bell(x): number
	return math.sin(math.pi * x)
end

local function tick(dt, p, p2, value: number?)
	local rounded = math.floor(dt / p)
	local result = SpearVFXKit.outBack(math.clamp(dt % p / (p * (value or 0.25)), 0, 1))
	return (rounded + result) * p2
end

local function hand(parent, yScale, xScale, backgroundColor)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = 3
	local frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 1)
	frame2.Position = UDim2.fromScale(0.5, 0.5)
	frame2.Size = UDim2.fromScale(xScale, yScale)
	frame2.BackgroundColor3 = backgroundColor
	frame2.BorderSizePixel = 0
	frame2.ZIndex = 3
	frame2.Parent = frame
	frame.Parent = parent
	return frame, frame2
end

function ClockworkPiercerSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, _headZ, butt, _tip = spear.handle, spear.headZ, spear.butt, spear.tip
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "ClockCore", Vector3.new(0, 0, -0.98)))
	bag:add(SpearVFXKit.att(handle, "ClockHub", Vector3.new(0, 0, -1.7)))

	local valuesByKey = {}
	local list = {
		{ pos = Vector3.new(0, 0, -1.7), size = 4.4, color = color, dir = 1, tr = 0.1 },
		{ pos = Vector3.new(2.25, 0, -1.25), size = 2.3, color = color3, dir = -1, tr = 0.15 },
		{ pos = Vector3.new(-2.25, 0, -2.15), size = 2.3, color = color3, dir = -1, tr = 0.15 },
		{ pos = Vector3.new(1.55, 0, -3.35), size = 1.3, color = color2, dir = 1, tr = 0.2 },
	}
	for k, item in list do
		if not SpearVFXKit.Mobile or k ~= 3 and k ~= 4 then
			local att2 = bag:add(SpearVFXKit.att(handle, "GearHalo" .. k, item.pos))
			local bb = SpearVFXKit.billboard(Clock, 1, item.size, att2, {
				Brightness = 1.8,
				Color = item.color,
				Transparency = item.tr,
				CamOffset = Vector3.new(0, 0, -1.4),
			})
			valuesByKey[k] = { bb = bb, d = item }
		end
	end
	local frame = hand(valuesByKey[1].bb.gui, 0.2, 0.045, color0)
	local frame2 = hand(valuesByKey[1].bb.gui, 0.3, 0.028, color)

	SpearVFXKit.emitter(att, {
		Name = "CoreGlow", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color4), Locked = true,
		Size = ns(0, 0.9, 0.5, 1.3, 1, 0.9), Transparency = ns(0, 1, 0.3, 0.3, 1, 1), Lifetime = newNumberRange(0.4, 0.6), Rate = 8, Brightness = 2.5,
	})
	local emitter = SpearVFXKit.emitter(att, {
		Name = "BeatSparks", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 1, color2),
		Size = ns(0, 0.18, 1, 0.04), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.35, 0.6), Speed = newNumberRange(5, 9),
		Spread = 180,
		Acceleration = Vector3.new(0, -14, 0),
		Drag = 1,
	})

	local emitter2 = SpearVFXKit.emitter(att, {
		Name = "BeatRing", Texture = SpearVFXKit.Tex.Ring, Color = cs(color), Locked = true,
		Size = ns(0, 0.5, 1, 4.2), Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(0.6, 0.6), Rotation = newNumberRange(0, 0),
	})
	SpearVFXKit.emitter(att, {
		Name = "Steam", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(235, 235, 230)), Size = ns(0, 0.3, 1, 1.4),
		Transparency = ns(0, 0.6, 1, 1), Lifetime = newNumberRange(1.6, 2.2), Speed = newNumberRange(1, 2), Spread = 50, Direction = Enum.NormalId.Right,
		Acceleration = Vector3.new(0, 1.5, 0),
		Rate = 2,
		LightEmission = 0.1,
		LightInfluence = 0.6,
	})

	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color2, 12, 1.4)

	local att2 = bag:add(SpearVFXKit.att(handle, "ShaftPulse", Vector3.new(0, 0, butt)))
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 1.1, att2, {
		Brightness = 3,
		Color = color4,
	})
	local instance = SpearVFXKit.comet(handle, {
		Color = cs(0, color0, 0.35, color, 1, color2),
		Width = 0.22,
		Radius = 1.8,
		Arc = 1.4,
		Z = -1.7,
		Speed = math.pi,
		ZWobble = 0.3,
		ZLag = 0.2,
		Brightness = 2.6,
	})

	bag:add(function() instance:Destroy() end)
	local list2 = {}
	for i = 1, SpearVFXKit.n(3, 1) do
		local instance2 = SpearVFXKit.path(handle, 6, {
			Name = "Arc" .. i, Straight = true, Color0 = color0, Color1 = color4, Brightness = 3,
			Width = function(): number return 0.09 end, Trans = function(): number return 0 end,
		})
		instance2:Enable(false)
		list2[i] = { p = instance2, next = i * 0.4 }
		bag:add(function() instance2:Destroy() end)
	end

	local function metal(p, vector3, color, material)
		local part = SpearVFXKit.part(p, vector3, CFrame.new(0, -10000, 0), effects)
		part.Color = color
		part.Material = material or Enum.Material.Metal
		part.Transparency = 0
		bag:add(part)
		return part
	end
	local list3 = {}
	for i = 1, 4 do
		list3[i] = {
			rod = metal("PistonRod", Vector3.new(0.08, 0.08, 0.5), color0, Enum.Material.Neon),
			body = metal("Piston", Vector3.new(0.16, 0.16, 0.34), color2),
		}
	end
	local list4 = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		list4[i] = metal("PrecisionDiamond", Vector3.new(0.22, 0.22, 0.22), color, Enum.Material.Neon)
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph
	if groundFollower then
		glyph = SpearVFXKit.glyph(Clock, 0, 9.5, effects, { Brightness = 2, Transparency = 0.1 })
		glyph.part.Name = "ClockworkDial"
		bag:add(glyph.part)
	end

	local startTime = os.clock()
	local lastRoundedElapsed = -1
	local random = Random.new()
	local list5 = {}
	local cframes = {}
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		instance:Update(elapsed)
		local v = elapsed * 360 / 6
		for _, value in valuesByKey do
			value.bb.img.Rotation = value.d.dir * v * 4.4 / value.d.size % 360
		end
		frame2.Rotation = tick(elapsed, 1, 30, 0.2)
		frame.Rotation = tick(elapsed, 1, 2.5, 0.2)
		local roundedElapsed = math.floor(elapsed)
		if roundedElapsed ~= lastRoundedElapsed then
			lastRoundedElapsed = roundedElapsed
			emitter:Emit(SpearVFXKit.n(12, 6))
			emitter2:Emit(1)
		end
		local remainder = elapsed % 1
		if light then light.Brightness = 0.9 + 1.8 * (1 - remainder) ^ 3 end
		local v2 = elapsed % 0.6 / 0.6
		att2.Position = Vector3.new(0, 0, lerp(butt - 0.2, -0.98, v2))
		billboard.img.ImageTransparency = lerp(0.1, 0.8, v2 ^ 3)
		for _, item in list2 do
			if elapsed >= item.next then
				item.next = elapsed + 1.2
				item.off = elapsed + 0.12
				local angle = random:NextNumber(0, 2 * math.pi)
				local vector3 = Vector3.new(math.cos(angle) * 0.25, math.sin(angle) * 0.25, -0.98)
				local vector3_2 = Vector3.new(
					math.cos(angle + 1) * 1.6,
					math.sin(angle + 1) * 1.6,
					-1.7 + random:NextNumber(-0.8, 0.8)
				)
				item.p:Set(SpearVFXKit.jagPts(vector3, vector3_2, 6, 0.22, random))
				item.p:Enable(true)
			elseif item.off and elapsed >= item.off then
				item.off = nil
				item.p:Enable(false)
			end
		end
		local cframe = handle.CFrame
		table.clear(list5)
		table.clear(cframes)
		local sin = math.abs(math.sin(elapsed * math.pi * 2))
		for i, item in list3 do
			local sign = if i <= 2 then 1 else -1
			local z = if i % 2 == 0 then -1.15 else -0.8
			local v3 = if i % 2 == 0 then sin else 1 - sin
			local cframe2 = cframe * CFrame.new(sign * 0.5, 0, z) * CFrame.Angles(0, math.rad(90), 0)
			table.insert(list5, item.body)
			table.insert(cframes, cframe2 * CFrame.new(0, 0, -sign * 0.1))
			table.insert(list5, item.rod)
			table.insert(cframes, cframe2 * CFrame.new(0, 0, -sign * (v3 * 0.3 + 0.3)))
		end
		for i, item in list4 do
			local angle = elapsed * (2 * math.pi) / 4 + i * (2 * math.pi) / #list4
			table.insert(list5, item)
			table.insert(
				cframes,
				cframe
					* CFrame.new(math.cos(angle) * 2.6, math.sin(angle) * 2.6, math.sin(angle * 2) * 0.4 + -1.7)
					* CFrame.Angles(math.rad(45), elapsed * 2, math.rad(45))
			)
		end
		if glyph then
			local vector = groundFollower(now)
			glyph.gui.Enabled = vector ~= nil
			if vector then
				table.insert(list5, glyph.part)
				table.insert(cframes, CFrame.new(vector + Vector3.new(0, 0.06, 0)))
				SpearVFXKit.setGlyph(glyph, 1, 0.05 + 0.25 * remainder, tick(elapsed, 0.5, 15, 0.3))
			end
		end
		Workspace:BulkMoveTo(list5, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end))

	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function ClockworkPiercerSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, _headZ = spear.handle, spear.headZ
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()
	local z = spear.butt + (flag and 9 or 2)
	local v = if flag then 1 else 0.6
	local att = bag:add(SpearVFXKit.att(handle, "ClockTrailA", Vector3.new(0, 0, -1.4)))
	local att2 = bag:add(SpearVFXKit.att(handle, "ClockTrailB", Vector3.new(0, 0, z)))
	SpearVFXKit.beam(att, att2, {
		Texture = SpearVFXKit.Tex.Chevron, TextureMode = Enum.TextureMode.Wrap, TextureLength = 0.7, TextureSpeed = -6,
		Color = cs(0, color0, 0.3, color, 1, color2), Width0 = 0.6, Width1 = 0.25, Transparency = ns(0, 0, 0.7, 0.3, 1, 1), Brightness = 2.6,
		Segments = 2,
	})
	SpearVFXKit.beam(att, att2, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color, 1, color3), Width0 = v * 1.6 + 0.4, Width1 = 0.3,
		Transparency = ns(0, 0.45, 1, 1), Brightness = 1.6, Segments = 2,
	})
	local glyphs = {}
	for i = 1, SpearVFXKit.n(4, 2) do
		local glyph = SpearVFXKit.glyph(Clock, 1, 2.8, effects, {
			Brightness = 2.2,
			Color = if i % 2 == 0 then color3 else color,
			Transparency = 1,
		})
		glyph.part.Name = "GearRing"
		bag:add(glyph.part)
		glyphs[i] = glyph
	end
	local glyph = SpearVFXKit.glyph(Clock, 1, 1.3, effects, { Brightness = 2.2, Color = color, Transparency = 0.05 })
	bag:add(glyph.part)
	local atts = {}
	local billboards = {}
	for i = 1, SpearVFXKit.n(2, 1) do
		atts[i] = bag:add(SpearVFXKit.att(handle, "Crosshair" .. i))
		billboards[i] = SpearVFXKit.billboard(Clock, 3, 0.9, atts[i], { Brightness = 2.4, Transparency = 1 })
	end
	local instance = SpearVFXKit.path(handle, 7, {
		Name = "TrailArc", Straight = true, Color0 = color0, Color1 = color4, Brightness = 3,
		Width = function(): number return 0.08 end, Trans = function(x) return x * 0.6 end,
	})
	bag:add(function() instance:Destroy() end)

	local att3 = bag:add(SpearVFXKit.att(handle, "ClockFlightHead", Vector3.new(0, 0, -0.98)))
	local att4 = bag:add(SpearVFXKit.att(handle, "ClockFlightTip", Vector3.new(0, 0, -spear.tip + 0.1)))
	SpearVFXKit.emitter(att4, {
		Name = "TipGlint", Texture = SpearVFXKit.Tex.Star4, Color = cs(color0), Locked = true, Size = ns(0, 1.4, 1, 0.4),
		Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.07, 0.1), Rate = 20, Rotation = newNumberRange(0, 45),
	})
	SpearVFXKit.emitter(att3, {
		Name = "CopperSparks", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 0.4, color, 1, color3), Locked = true,
		Size = ns(0, 0.2, 1, 0.03), Transparency = ns(0, 0, 1, 0.4), Lifetime = newNumberRange(0.3, 0.5), Speed = newNumberRange(8, 15),
		Direction = Enum.NormalId.Back, Spread = 40, Rate = 40,
	})
	SpearVFXKit.emitter(att3, {
		Name = "SteamStreak", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(240, 236, 228)), Locked = true,
		Size = ns(0, 0.6, 1, 1.8), Transparency = ns(0, 0.55, 1, 1), Lifetime = newNumberRange(0.35, 0.5), Speed = newNumberRange(6, 10),
		Direction = Enum.NormalId.Back, Spread = 10, Rate = 10, LightEmission = 0.1, LightInfluence = 0.6,
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att3, color2, 14, 2.2)

	local now = os.clock()
	local random = Random.new()
	local v2 = 0
	local parts = {}
	local list = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		local cframe = handle.CFrame
		table.clear(parts)
		table.clear(list)
		local sum = spear.butt + (flag and 4 or 0.6)
		for i, glyph2 in glyphs do
			local remainder = (timeLeft / (#glyphs * 0.32) + (i - 1) / #glyphs) % 1
			table.insert(parts, glyph2.part)
			table.insert(list, cframe * CFrame.new(0, 0, lerp(-1.5, sum, remainder)) * SpearVFXKit.FACE_AXIS)
			SpearVFXKit.setGlyph(
				glyph2,
				lerp(0.55, 1, SpearVFXKit.outQuad(remainder)) * v + (1 - v) * 0.45,
				lerp(0.05, 1, remainder ^ 1.5),
				tick(timeLeft + i * 0.1, 0.25, 30, 0.3)
			)
		end
		table.insert(parts, glyph.part)
		table.insert(list, cframe * CFrame.new(0, 0, -0.55) * SpearVFXKit.FACE_AXIS)
		SpearVFXKit.setGlyph(glyph, 1, 0.05, timeLeft * 450 % 360)
		Workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged)
		for i, att in atts do
			local remainder = (timeLeft + i * 0.5) % 1
			local angle = math.floor(timeLeft + i * 0.5) * 2.3 + i
			att.Position = Vector3.new(
				math.cos(angle) * 0.9 * v,
				math.sin(angle) * 0.9 * v,
				lerp(-0.5, spear.butt * v, remainder)
			)
			billboards[i].img.ImageTransparency = lerp(0.05, 1, remainder)
			billboards[i].img.Rotation = remainder * 180
		end
		if timeLeft >= v2 then
			v2 = timeLeft + 0.25
			instance:Set(SpearVFXKit.jagPts(
				Vector3.new(0, 0, -1.2),
				Vector3.new(0, 0, math.min(z, spear.butt + 1.5)),
				7,
				0.28,
				random
			))
		end
		instance:Enable(timeLeft % 1 < 0.55)
		if light then light.Brightness = 1.4 + 1.4 * (1 - timeLeft % 1) ^ 3 end
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function ClockworkPiercerSpear.Impact(_, vector, seed): number
	local random = Random.new(seed)
	local clockworkPiercerImpact = Instance.new("Folder")
	clockworkPiercerImpact.Name = "ClockworkPiercerImpact"
	clockworkPiercerImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(clockworkPiercerImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local sum = vector + Vector3.new(0, 0.05, 0)
	local degrees = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0),
		clockworkPiercerImpact
	)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.3, 0))
	local light = SpearVFXKit.light(att, color4, 18, 0)
	local light2 = SpearVFXKit.light(att, color2, 16, 0)
	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(rgb(220, 245, 255)), Burst = 2,
		Size = ns(0, 9, 1, 3), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.18, 0.25), Brightness = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "SparkFountain", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 0.4, color, 1, color2), Burst = 22,
		Size = ns(0, 0.28, 1, 0.05), Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(18, 30),
		Spread = 30,
		Acceleration = Vector3.new(0, -45, 0),
		Drag = 0.5,
	})

	SpearVFXKit.emitter(att, {
		Name = "FlyingRivets", Texture = SpearVFXKit.Tex.Shard, Color = cs(0, color3, 1, color2), Burst = 10,
		Size = ns(0, 0.3, 1, 0.2), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.8, 1.3), Speed = newNumberRange(12, 20),
		Spread = 60, Acceleration = Vector3.new(0, -40, 0),
		RotSpeed = newNumberRange(-500, 500), LightEmission = 0.3, LightInfluence = 0.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "SteamBurst", Texture = SpearVFXKit.Tex.Smoke, Color = cs(rgb(240, 236, 228)), Burst = 6,
		Size = ns(0, 2, 1, 5), Transparency = ns(0, 0.4, 1, 1), Lifetime = newNumberRange(1, 1.4), Speed = newNumberRange(6, 10),
		Spread = 80,
		Drag = 3,
		Acceleration = Vector3.new(0, 2, 0),
		LightEmission = 0.1,
		LightInfluence = 0.6,
	})

	local glyph = SpearVFXKit.glyph(Clock, 0, 15, clockworkPiercerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.05),
		Brightness = 2.1,
		Transparency = 1,
	})
	local glyph2 = SpearVFXKit.glyph(Clock, 2, 8, clockworkPiercerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.08),
		Brightness = 2,
		Transparency = 1,
		ZOffset = 0.1,
	})
	local part2 = SpearVFXKit.part(
		"ClockHand",
		Vector3.new(0.25, 0.08, 3.2),
		CFrame.new(0, -10000, 0),
		clockworkPiercerImpact
	)
	part2.Material = Enum.Material.Neon
	part2.Color = color
	local dict = {}
	for i, sizes in { { 0, 9 }, { 6.6, 5.2 }, { -6.6, 5.2 } } do
		local angle = math.rad(degrees)
		local product = Vector3.new(math.cos(angle), 0, math.sin(angle)) * sizes[1]
		dict[i] = {
			g = SpearVFXKit.glyph(Clock, 1, sizes[2], clockworkPiercerImpact, {
				Brightness = 2.1,
				Color = if i == 1 then color else color3,
				Transparency = 1,
				ZOffset = 0.2,
			}),
			pos = sum + product + Vector3.new(0, 0.06 + i * 0.01, 0), dir = if i == 1 then 1 else -1, size = sizes[2], delay = (
				i - 1
			)
				* 0.06,
		}
	end
	local glyphs = {}
	for i = 1, 3 do
		glyphs[i] = SpearVFXKit.glyph(Clock, 0, 20, clockworkPiercerImpact, {
			CFrame = SpearVFXKit.groundCF(vector, i * 0.01 + 0.15000000000000002),
			Brightness = 2.2,
			Color = if i == 2 then color3 else color,
			Transparency = 1,
			ZOffset = 0.3,
		})
	end
	local dict2 = {}
	for i, sizes in { { 0, 6.2, 6 }, { -4.2, 3.6, 3.6 }, { 4.2, 3.6, 3.6 } } do
		if SpearVFXKit.Mobile and i > 1 then
			break
		end
		local att2 = SpearVFXKit.att(part, "StandingGear" .. i, Vector3.new(sizes[1], sizes[2], 0))
		dict2[i] = {
			bb = SpearVFXKit.billboard(Clock, 1, sizes[3], att2, {
				Brightness = 2,
				Color = if i == 1 then color else color3,
				Transparency = 1,
			}),
			dir = if i == 1 then 1 else -1,
			size = sizes[3],
		}
	end
	local list = {}
	for i = 1, SpearVFXKit.n(7, 4) do
		local path = SpearVFXKit.path(part, 7, {
			Name = "Bolt" .. i, Straight = true, Color0 = color0, Color1 = color4, Brightness = 3.2,
			Width = function(x) return 0.22 * (1 - x) + 0.06 end, Trans = function(x)
				return x * 0.5
			end,
		})
		local angle = (i - 1) / SpearVFXKit.n(7, 4) * (2 * math.pi) + random:NextNumber(-0.2, 0.2)
		list[i] = {
			p = path,
			dir = Vector3.new(math.cos(angle), 0, math.sin(angle)),
			len = random:NextNumber(6.5, 9),
			lift = random:NextNumber(0.2, 2.2),
		}
	end

	local v = 0
	local parts = {}
	local cframes = {}
	SpearVFXKit.run(3.2, function(p)
		light.Brightness = 6 * seg(p, 0, 0.03) * (1 - seg(p, 0.03, 0.5))
		light2.Brightness = 2 * seg(p, 0, 0.2) * (1 - seg(p, 1.2, 3))
		local seg2 = seg(p, 2.3, 3.1)
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.5, 1, SpearVFXKit.outBack(seg(p, 0, 0.3))),
			if p < 0.01 then 1 else lerp(0.05, 1, seg2),
			degrees + tick(p, 0.5, 15, 0.3)
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.6, 1, SpearVFXKit.outCubic(seg(p, 0.05, 0.3))),
			if p < 0.05 then 1 else lerp(0.1, 1, seg2),
			degrees
		)
		local v2 = SpearVFXKit.outCubic(seg(p, 0.05, 1.2)) * 3 * 360
		part2.Transparency = if p < 0.05 then 1 else lerp(0, 1, seg2)
		table.clear(parts)
		table.clear(cframes)
		table.insert(parts, part2)
		table.insert(
			cframes,
			SpearVFXKit.groundCF(vector, 0.16999999999999998)
				* CFrame.Angles(0, math.rad(degrees + v2), 0)
				* CFrame.new(0, 0, -1.6)
		)
		for _, v3 in dict do
			local result = SpearVFXKit.inQuad(seg(p, v3.delay, v3.delay + 0.22))
			table.insert(parts, v3.g.part)
			table.insert(cframes, CFrame.new(v3.pos + Vector3.new(0, 7 * (1 - result), 0)))
			local ratio = v3.dir * tick(p, 0.25, 20, 0.3) * 9 / v3.size
			SpearVFXKit.setGlyph(v3.g, 1, if p < v3.delay then 1 else lerp(0.05, 1, seg2), degrees + ratio)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		for i, glyph3 in glyphs do
			local v3 = (i - 1) * 0.16
			local seg3 = seg(p, v3, v3 + 0.8)
			local sum = math.floor(seg3 * 5) / 5 + SpearVFXKit.outCubic(seg3 * 5 % 1) / 5
			SpearVFXKit.setGlyph(glyph3, lerp(0.15, 1, sum), if v3 > p then 1 else lerp(0.1, 1, seg3), degrees + i * 20)
		end
		for _, v3 in dict2 do
			v3.bb.img.ImageTransparency =
				if p < 0.1 then 1 else lerp(0.15, 1, math.max(1 - seg(p, 0.1, 0.3), seg(p, 2.2, 3)))
			v3.bb.img.Rotation = v3.dir * tick(p, 0.5, 30, 0.3) * 6 / v3.size
		end
		local remaining = 1 - seg(p, 0.35, 0.6)
		if p >= v and remaining > 0 then
			v = p + 0.05
			for _, item in list do
				local result = SpearVFXKit.outCubic(seg(p, 0, 0.12))
				item.p:Set(SpearVFXKit.jagPts(
					Vector3.new(0, 0.3, 0),
					item.dir * item.len * result + Vector3.new(0, item.lift * result, 0),
					7,
					0.45,
					random
				))
			end
		end
		for _, item in list do
			item.p:Enable(remaining > 0)
			if remaining > 0 then item.p:Style(remaining, 1) end
		end
	end, function()
		clockworkPiercerImpact:Destroy()
	end)
	return 3.2
end

return ClockworkPiercerSpear