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

local color0 = rgb(255, 243, 196)
local color = rgb(255, 179, 71)
local color2 = rgb(255, 74, 28)
local color1 = rgb(195, 18, 30)
local color3 = rgb(28, 22, 22)
local Meteor = SpearVFXKit.Atlas.Meteor

local Grid4x4 = Enum.ParticleFlipbookLayout.Grid4x4

local MeteorBreakerSpear = {}
local function bell(x): number
	return math.sin(math.pi * x)
end

local function flames(att, state)
	state.Name = state.Name or "Flames"
	state.Texture = SpearVFXKit.Tex.FlameFlip
	state.Flipbook = Grid4x4
	state.FlipRate = state.FlipRate or newNumberRange(22, 30)
	return SpearVFXKit.emitter(att, state)
end

function MeteorBreakerSpear.StartIdle(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ, _butt, tip = spear.handle, spear.headZ, spear.butt, spear.tip
	local parent = p.Parent
	local effects = SpearVFXKit.effects()
	local bag = SpearVFXKit.bag()

	local att = bag:add(SpearVFXKit.att(handle, "MeteorHead", Vector3.new(0, 0, headZ)))
	local att2 = bag:add(SpearVFXKit.att(handle, "MeteorRuby", Vector3.new(0, 0, -0.98)))
	local att3 = bag:add(SpearVFXKit.att(handle, "MeteorTip", Vector3.new(0, 0, -tip + 0.2)))
	local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 6.5, att, {
		Brightness = 3.2,
		Color = color2,
		Transparency = 0.05,
		CamOffset = Vector3.new(0, 0, -1.6),
	})
	billboard.gui.Size = UDim2.fromScale(5.5, 7.5)
	local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, 3.4, att, {
		Brightness = 3,
		Color = color,
		Transparency = 0.1,
		CamOffset = Vector3.new(0, 0, -1.2),
	})
	billboard2.gui.Size = UDim2.fromScale(3, 4.4)
	flames(att, {
		Name = "FlameAura", Color = cs(0, color0, 0.3, color, 0.7, color2, 1, color1), Locked = true,
		Size = ns(0, 2.6, 0.5, 4, 1, 2.2), Transparency = ns(0, 0.15, 0.7, 0.3, 1, 1), Lifetime = newNumberRange(0.45, 0.65),
		Speed = newNumberRange(1, 2.5), Spread = 40, Acceleration = Vector3.new(0, 4, 0), Rate = 20, LightEmission = 0.95, Rotation = newNumberRange(-10, 10),
	})
	SpearVFXKit.emitter(att, {
		Name = "MagmaVeins", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color1), Locked = true,
		Size = ns(0, 1.6, 1, 2.2), Transparency = ns(0, 1, 0.3, 0.45, 1, 1), Lifetime = newNumberRange(0.8, 1), Rate = 3, Brightness = 2,
	})
	SpearVFXKit.emitter(att, {
		Name = "Embers", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 0.4, color, 1, color2), Size = ns(0, 0.16, 1, 0.03),
		Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(1.4, 2.6), Speed = newNumberRange(1, 2.5),
		Spread = 180,
		Acceleration = Vector3.new(0, 3.5, 0),
		Drag = 1,
		Rate = 7,
		Brightness = 1.6,
	})

	SpearVFXKit.emitter(att, {
		Name = "Ash", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb(70, 60, 58)), Size = ns(0, 0.12, 1, 0.08),
		Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(3, 5), Speed = newNumberRange(0.5, 1.2), Spread = 180, Acceleration = Vector3.yAxis,
		Rate = 3,
		RotSpeed = newNumberRange(-120, 120), LightEmission = 0, LightInfluence = 0.8,
	})
	SpearVFXKit.emitter(att, {
		Name = "Smoke", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb(60, 40, 36), 1, color3), Size = ns(0, 1.6, 1, 4),
		Transparency = ns(0, 0.7, 1, 1), Lifetime = newNumberRange(4, 5.5), Speed = newNumberRange(0.6, 1.2), Spread = 30, Acceleration = Vector3.new(0, 1.2, 0),
		Rate = 2, LightEmission = 0, LightInfluence = 0.5,
		RotSpeed = newNumberRange(-20, 20),
	})
	SpearVFXKit.emitter(att3, {
		Name = "LavaDrips", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color, 1, color1), Size = ns(0, 0.2, 1, 0.08),
		Transparency = ns(0, 0, 1, 0.6), Lifetime = newNumberRange(0.9, 1.3), Speed = newNumberRange(0, 0.3), Spread = 60, Acceleration = Vector3.new(0, -12, 0),
		Rate = 2.5,
	})
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color2, 12, 1.5)
	local light2 = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att2, color1, 6, 1)

	local list = {}
	local cframes = { CFrame.Angles(0.5, 0.25, 0), CFrame.Angles(-0.55, -0.4, 0.3) }
	for i = 1, SpearVFXKit.n(2, 1) do
		local instance = SpearVFXKit.path(handle, 16, {
			Name = "FireRing" .. i, TextureSpeed = 2, Color0 = color0, Color1 = color1, Brightness = 2.8,
			Width = function(x) return 0.1 + 0.34 * (1 - x) end, Trans = function(x)
				return 0.9 * x ^ 1.4
			end,
		})
		list[i] = {
			p = instance,
			r = ({ 1.8, 2.15 })[i],
			speed = ({ math.rad(225), -2.855993321445266 })[i],
			tilt = cframes[i],
		}
		bag:add(function() instance:Destroy() end)
	end
	local burningMeteorites = {}
	if spear.head and spear.head:IsA("MeshPart") then
		for i = 1, SpearVFXKit.n(4, 2) do
			local burningMeteorite = SpearVFXKit.cloneMesh(spear.head, i % 2 * 0.03 + 0.14)
			burningMeteorite.Name = "BurningMeteorite"
			burningMeteorite.Parent = effects
			bag:add(burningMeteorite)
			if not SpearVFXKit.Mobile then
				flames(SpearVFXKit.att(burningMeteorite, "Fire"), {
					Color = cs(0, color0, 0.4, color, 1, color2), Size = ns(0, 0.7, 1, 0.2), Transparency = ns(0, 0.3, 1, 1),
					Lifetime = newNumberRange(0.25, 0.35), Speed = newNumberRange(0.5, 1),
					Spread = 30,
					Acceleration = Vector3.new(0, 3, 0),
					Rate = 14,
					LightEmission = 0.9,
				})
			end

			burningMeteorites[i] = burningMeteorite
		end
	end

	local groundFollower = if parent and parent:IsA("Model") then SpearVFXKit.groundFollower(parent) else nil
	local glyph, glyph2, glyph3, groundAnchor, beam
	local list2 = {}
	if groundFollower then
		glyph2 = SpearVFXKit.glyph(Meteor, 1, 10, effects, { Brightness = 2, Transparency = 0.2 })
		bag:add(glyph2.part)
		glyph = SpearVFXKit.glyph(Meteor, 0, 8.5, effects, { Brightness = 2, Transparency = 0.1, ZOffset = 0.1 })
		glyph.part.Name = "MeteorBreakerSigil"
		bag:add(glyph.part)
		glyph3 = SpearVFXKit.glyph(Meteor, 2, 11, effects, { Brightness = 2.2, Transparency = 1, ZOffset = 0.2 })
		bag:add(glyph3.part)
		groundAnchor = bag:add(SpearVFXKit.groundAnchor("MeteorGround", effects))
		local att4 = SpearVFXKit.att(groundAnchor, "DripBottom", Vector3.new(0, 0.1, 0))
		beam = SpearVFXKit.beam(att3, att4, {
			Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color, 1, color1), Width0 = 0.14, Width1 = 0.3,
			Transparency = ns(0, 0.1, 1, 0.6), Brightness = 2.4, Segments = 2, FaceCamera = true,
		})
		bag:add(beam)
		if not SpearVFXKit.Mobile then
			for i = 1, 2 do
				local instance = SpearVFXKit.path(handle, 6, {
					Name = "HeatWave" .. i, Texture = SpearVFXKit.Tex.BeamSoft, Color0 = color, Color1 = color2, Brightness = 1.2,
					Width = function(p)
						return 0.9 * bell(p) + 0.2
					end,
					Trans = function(x) return 0.82 + 0.18 * x end,
				})
				list2[i] = instance
				bag:add(function() instance:Destroy() end)
			end
		end
	end

	local startTime = os.clock()
	local list3 = {}
	local list4 = {}
	local vectors = ({})
	bag:add(FxClock.Connect(function()
		local now = os.clock()
		local elapsed = now - startTime
		local cframe = CFrame.new(0, 0, headZ)
		for _, item in list do
			item.p:Set(SpearVFXKit.ringPts(
				item.p.n,
				item.r,
				cframe * item.tilt,
				elapsed * item.speed,
				-4.523893421169302 * math.sign(item.speed)
			))
		end
		local v = math.sin(elapsed * 41) * 0.15 * math.sin(elapsed * 13) + 0.85
		billboard.img.ImageTransparency = (1 - v) * 0.15 + 0.05
		billboard2.img.ImageTransparency = (0.5 - math.sin(elapsed * (2 * math.pi) / 1.6) * 0.5) * 0.25 + 0.1
		local v2 = math.sin(elapsed * (2 * math.pi) / 1.6) * 0.5 + 0.5
		if light then light.Brightness = (v2 * 0.8 + 1.1) * v end
		if light2 then
			light2.Brightness = math.max(0, math.sin(elapsed * (2 * math.pi) / 1.2)) * 1.2 + 0.6
		end
		for i, item in list2 do
			for j = 1, 6 do
				local v3 = (j - 1) / 5
				local v4 = math.sin(v3 * 6 - elapsed * 3 + i * 2) * 0.35
				vectors[j] = Vector3.new(
					(i == 1 and -0.6 or 0.6) + v4,
					0,
					headZ - 0.5 - v3 * 3.5 - (elapsed * 0.8 + i * 0.5) % 1 * 0.6
				)
			end
			for j = 7, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		local handleCFrame = handle.CFrame
		table.clear(list3)
		table.clear(list4)
		for rz, burningMeteorite in burningMeteorites do
			local angle = elapsed * (2 * math.pi) / 3 + rz * (2 * math.pi) / #burningMeteorites
			table.insert(list3, burningMeteorite)
			table.insert(
				list4,
				handleCFrame
					* CFrame.new(math.cos(angle) * 2.3, math.sin(angle) * 2.3, headZ + math.sin(angle * 2 + rz) * 0.5)
					* CFrame.Angles(elapsed * 1.7 + rz, elapsed * 1.1, rz)
			)
		end
		if glyph then
			local vector = groundFollower(now)
			local enabled = vector ~= nil
			glyph.gui.Enabled = enabled
			glyph2.gui.Enabled = enabled
			glyph3.gui.Enabled = enabled
			beam.Enabled = enabled
			if vector then
				local cframe2 = CFrame.new(vector + Vector3.new(0, 0.06, 0))
				table.insert(list3, glyph2.part)
				table.insert(list4, cframe2)
				table.insert(list3, glyph.part)
				table.insert(list4, cframe2 + Vector3.new(0, 0.02, 0))
				table.insert(list3, glyph3.part)
				table.insert(list4, cframe2 + Vector3.new(0, 0.04, 0))
				table.insert(list3, groundAnchor)
				table.insert(list4, cframe2)
				SpearVFXKit.setGlyph(glyph2, 1, (1 - v2) * 0.35 + 0.15, elapsed * 6 % 360)
				SpearVFXKit.setGlyph(glyph, v2 * 0.03 + 0.97, (1 - v2) * 0.2 * v + 0.05, -elapsed * 10 % 360)
				local v3 = elapsed % 2 / 2
				SpearVFXKit.setGlyph(
					glyph3,
					lerp(0.3, 1.05, SpearVFXKit.outCubic(v3)),
					lerp(0.1, 1, v3 ^ 0.8),
					elapsed * 30
				)
				beam.Width0 = v * 0.08 + 0.1
			end
		end
		if #list3 > 0 then
			Workspace:BulkMoveTo(list3, list4, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end))

	return { Update = function() end, Destroy = function() bag:destroy() end }
end

function MeteorBreakerSpear.StartFlight(p, flag)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local handle, headZ = spear.handle, spear.headZ
	local bag = SpearVFXKit.bag()
	local z = spear.butt + (flag and 9 or 2)
	local v = if flag then 1 else 0.6
	local att = bag:add(SpearVFXKit.att(handle, "MeteorFlightHead", Vector3.new(0, 0, headZ)))
	local att2 = bag:add(SpearVFXKit.att(handle, "MeteorFlightTip", Vector3.new(0, 0, -spear.tip)))
	local att3 = bag:add(SpearVFXKit.att(handle, "MeteorFlightTail", Vector3.new(0, 0, z)))
	SpearVFXKit.beam(att2, att3, {
		Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(0, color0, 0.2, color, 0.6, color2, 1, color1), Width0 = v * 3
			+ 0.6,
		Width1 = 0.5,
		Transparency = ns(0, 0.1, 0.6, 0.5, 1, 1), Brightness = 2.6, Segments = 2,
	})
	flames(att, {
		Name = "CometTail", Color = cs(0, color0, 0.25, color, 0.6, color2, 1, color1), Locked = true,
		Size = ns(0, v * 2.4 + 0.6, 1, v * 4.5 + 0.8), Transparency = ns(0, 0.2, 0.6, 0.4, 1, 1), Lifetime = newNumberRange(0.25, 0.35),
		Speed = newNumberRange(7, 12), Direction = Enum.NormalId.Back, Spread = 12, Rate = 34, LightEmission = 0.95, Rotation = newNumberRange(-20, 20),
	})
	flames(att2, {
		Name = "BowShock", Color = cs(0, color0, 1, color), Locked = true, Size = ns(0, 1.8, 1, 0.8),
		Transparency = ns(0, 0.1, 1, 1), Lifetime = newNumberRange(0.12, 0.18), Speed = newNumberRange(1, 3), Direction = Enum.NormalId.Back,
		Spread = 30,
		Rate = 24,
		LightEmission = 1,
	})

	SpearVFXKit.emitter(att2, {
		Name = "CometHead", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color0), Locked = true, Size = ns(0, 3.4, 1, 2),
		Transparency = ns(0, 0.2, 1, 1), Lifetime = newNumberRange(0.08, 0.12), Rate = 22, Brightness = 2.6,
	})
	SpearVFXKit.emitter(att, {
		Name = "SmokeBillows", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb(70, 46, 40), 1, color3), Locked = true,
		Size = ns(0, 1.6, 1, v * 4.5 + 0.5), Transparency = ns(0, 0.35, 1, 1), Lifetime = newNumberRange(0.45, 0.7), Speed = newNumberRange(6, 10),
		Direction = Enum.NormalId.Back, Spread = 18, Rate = 15, LightEmission = 0, LightInfluence = 0.5, RotSpeed = newNumberRange(-60, 60),
	})
	SpearVFXKit.emitter(att, {
		Name = "MeteorChunks", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb(40, 34, 34)), Locked = true,
		Size = ns(0, 0.3, 1, 0.15), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.35, 0.55), Speed = newNumberRange(6, 11),
		Direction = Enum.NormalId.Back, Spread = 50, Rate = 10, RotSpeed = newNumberRange(-400, 400), LightEmission = 0, LightInfluence = 0.7,
	})
	SpearVFXKit.emitter(att, {
		Name = "EmberStorm", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 0.4, color, 1, color2), Locked = true,
		Size = ns(0, 0.22, 1, 0.03), Transparency = ns(0, 0, 1, 0.4), Lifetime = newNumberRange(0.3, 0.5), Speed = newNumberRange(10, 18),
		Direction = Enum.NormalId.Back, Spread = 35, Rate = 40,
	})
	local list = {}
	for i = 1, 2 do
		local instance = SpearVFXKit.path(handle, SpearVFXKit.n(14, 10), {
			Name = "MagmaRibbon" .. i, TextureSpeed = -3, Brightness = 3,
			Color0 = if i == 1 then color2 else color, Color1 = if i == 1 then color1 else color2,
			Width = function(x) return 0.32 * (1 - x) + 0.08 end, Trans = function(x)
				return 0.9 * x ^ 2
			end,
		})
		list[i] = instance
		bag:add(function() instance:Destroy() end)
	end
	local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, color2, 16, 2.6)

	local now = os.clock()
	local vectors = {}
	local class = {}
	function class:Update(now2)
		local timeLeft = now2 - now
		for i, item in list do
			local v2 = (i - 1) * math.pi
			for j = 1, item.n do
				local ratio = (j - 1) / (item.n - 1)
				local sin = math.sin(ratio * 7 - timeLeft * 14 + v2)
				local product = (0.25 + 0.75 * ratio ^ 0.7) * v
				vectors[j] = Vector3.new(
					sin * product,
					math.cos(ratio * 7 - timeLeft * 14 + v2) * product * 0.35,
					headZ + 0.6 + (z - headZ - 0.6) * ratio
				)
			end
			for j = item.n + 1, #vectors do
				vectors[j] = nil
			end
			item:Set(vectors)
		end
		if light then
			light.Brightness = math.sin(timeLeft * 40) * 0.8 * math.sin(timeLeft * 11) + 2
		end
	end
	function class:Stop()
		bag:destroy()
	end
	class:Update(now)
	return class
end

function MeteorBreakerSpear.Impact(p, vector, seed): number
	local spear = SpearVFXKit.spear(p)
	local random = Random.new(seed)
	local meteorBreakerImpact = Instance.new("Folder")
	meteorBreakerImpact.Name = "MeteorBreakerImpact"
	meteorBreakerImpact.Parent = SpearVFXKit.effects()
	Debris:AddItem(meteorBreakerImpact, 3.2 / SpearVFXKit.TimeScale + 0.6)
	local _ = vector + Vector3.new(0, 0.05, 0)
	local number = random:NextNumber(0, 360)

	local part = SpearVFXKit.part(
		"Anchor",
		Vector3.new(0.2, 0.2, 0.2),
		SpearVFXKit.groundCF(vector, 0),
		meteorBreakerImpact
	)
	local att = SpearVFXKit.att(part, "Origin", Vector3.new(0, 0.4, 0))
	local att2 = SpearVFXKit.att(part, "EmberSky", Vector3.new(0, 14, 0))
	local light = SpearVFXKit.light(att, color2, 22, 0)
	flames(att, {
		Name = "Fireburst", Color = cs(0, color0, 0.3, color, 0.7, color2, 1, color1), Burst = 12,
		Size = ns(0, 3, 0.4, 6.5, 1, 4), Transparency = ns(0, 0.1, 0.7, 0.4, 1, 1), Lifetime = newNumberRange(0.5, 0.8), Speed = newNumberRange(4, 10),
		Spread = 70,
		Drag = 3,
		Acceleration = Vector3.new(0, 6, 0),
		LightEmission = 1,
	})

	SpearVFXKit.emitter(att, {
		Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(color0), Burst = 2, Size = ns(0, 13, 1, 4),
		Transparency = ns(0, 0, 1, 1), Lifetime = newNumberRange(0.2, 0.28), Brightness = 2.5,
	})
	local emitter = SpearVFXKit.emitter(att, {
		Name = "SmokeMushroom", Texture = SpearVFXKit.Tex.Smoke, Color = cs(0, rgb(80, 52, 44), 1, color3),
		Size = ns(0, 3, 1, 9), Transparency = ns(0, 0.3, 0.7, 0.5, 1, 1), Lifetime = newNumberRange(2.2, 2.8), Speed = newNumberRange(4, 7), Spread = 18,
		Acceleration = Vector3.new(0, 2, 0), Drag = 1.2, LightEmission = 0, LightInfluence = 0.6,
		RotSpeed = newNumberRange(-20, 20),
	})
	SpearVFXKit.emitter(att, {
		Name = "LavaFragments", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color0, 0.4, color, 1, color2), Burst = 18,
		Size = ns(0, 0.36, 1, 0.1), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.9, 1.4), Speed = newNumberRange(16, 28),
		Spread = 50,
		Acceleration = Vector3.new(0, -42, 0),
		Brightness = 1.6,
	})

	SpearVFXKit.emitter(att, {
		Name = "MeteorChunks", Texture = SpearVFXKit.Tex.Shard, Color = cs(rgb(40, 34, 34)), Burst = 10,
		Size = ns(0, 0.45, 1, 0.3), Transparency = ns(0, 0, 0.8, 0, 1, 1), Lifetime = newNumberRange(0.9, 1.3), Speed = newNumberRange(14, 22),
		Spread = 55, Acceleration = Vector3.new(0, -45, 0),
		RotSpeed = newNumberRange(-400, 400), LightEmission = 0, LightInfluence = 0.8,
	})
	local emitter2 = SpearVFXKit.emitter(att2, {
		Name = "EmberRain", Texture = SpearVFXKit.Tex.Spark, Color = cs(0, color, 1, color2),
		Size = ns(0, 0.26, 1, 0.08), Transparency = ns(0, 0, 1, 0.5), Lifetime = newNumberRange(1.2, 1.6), Speed = newNumberRange(2, 5),
		Direction = Enum.NormalId.Bottom,
		Spread = 70,
		Acceleration = Vector3.new(0, -14, 0),
		Brightness = 1.6,
	})

	local part2 = SpearVFXKit.part("Fireball", Vector3.one, SpearVFXKit.groundCF(vector, 0.5), meteorBreakerImpact)
	part2.Shape = Enum.PartType.Ball
	part2.Material = Enum.Material.Neon
	part2.Color = color2
	local part3 = SpearVFXKit.part(
		"CraterCore",
		Vector3.new(0.1, 5, 5),
		SpearVFXKit.groundCF(vector, 0.05) * CFrame.Angles(0, 0, math.rad(90)),
		meteorBreakerImpact
	)
	part3.Shape = Enum.PartType.Cylinder
	part3.Material = Enum.Material.Neon
	part3.Color = color
	local glyph = SpearVFXKit.glyph(Meteor, 1, 16, meteorBreakerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.11),
		Brightness = 2.3,
		Transparency = 1,
		ZOffset = 0.1,
	})
	local glyph2 = SpearVFXKit.glyph(Meteor, 0, 13, meteorBreakerImpact, {
		CFrame = SpearVFXKit.groundCF(vector, 0.13),
		Brightness = 2.2,
		Transparency = 1,
		ZOffset = 0.2,
	})
	local glyphs = {}
	for i = 1, 3 do
		glyphs[i] = SpearVFXKit.glyph(Meteor, 2, 18, meteorBreakerImpact, {
			CFrame = SpearVFXKit.groundCF(vector, i * 0.01 + 0.15000000000000002), Brightness = 2.4,
			Color = ({ Color3.new(1, 1, 1), rgb(255, 120, 120), rgb(150, 110, 100) })[i],
			Transparency = 1,
			ZOffset = 0.3,
		})
	end

	local list = {}
	local head = spear and spear.head
	local count = SpearVFXKit.n(10, 6)
	for i = 1, count do
		local angle = (i - 1) / count * (2 * math.pi) + random:NextNumber(-0.15, 0.15)
		local rockSpike

		if head and head:IsA("MeshPart") then
			rockSpike = SpearVFXKit.cloneMesh(head, random:NextNumber(1.05, 1.5))
		else
			rockSpike = SpearVFXKit.part("RockSpike", Vector3.new(0.6, 0.6, 2.4))
			rockSpike.Transparency = 0
			rockSpike.Color = color3
		end
		rockSpike.Name = "RockSpike"
		local z = rockSpike.Size.Z
		local vector3 = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local unit = (Vector3.yAxis + vector3 * 0.45).Unit
		local sum = vector + vector3 * random:NextNumber(3, 4)
		local position = sum + unit * (z * 0.38)
		local cframe = CFrame.lookAt(position, position + unit, vector3)
			* CFrame.Angles(0, 0, random:NextNumber(0, math.pi))
		rockSpike.CFrame = cframe - unit * z
		rockSpike.Parent = meteorBreakerImpact
		list[i] = { part = rockSpike, final = cframe, up = unit, len = z, delay = 0.03 + random:NextNumber(0, 0.1) }
	end

	local flag = false
	local flag2 = false
	local parts = {}
	local list2 = {}
	SpearVFXKit.run(3.2, function(p)
		light.Brightness = 4 * seg(p, 0, 0.04) * (1 - seg(p, 0.04, 0.9)) + 1.4 * (1 - seg(p, 0.9, 3.1))
		if not flag and p > 0.1 then
			flag = true
			emitter:Emit(SpearVFXKit.n(4, 2))
		end
		if not flag2 and p > 0.45 then
			flag2 = true
			emitter2:Emit(SpearVFXKit.n(12, 6))
		end
		local result = SpearVFXKit.outCubic(seg(p, 0, 0.28))
		part2.Size = Vector3.one * lerp(1, 11, result)
		part2.Transparency = lerp(0.05, 1, seg(p, 0.08, 0.75))
		part2.Color = color0:Lerp(color2, seg(p, 0, 0.4))
		local seg2 = seg(p, 0.45, 3.1)
		part3.Color = color:Lerp(color1, math.min(1, seg2 * 2)):Lerp(rgb(30, 10, 8), math.max(0, seg2 * 2 - 1))
		part3.Transparency = lerp(0.1, 1, seg(p, 2, 3.1))
		local seg3 = seg(p, 2.4, 3.15)
		SpearVFXKit.setGlyph(
			glyph,
			lerp(0.5, 1, SpearVFXKit.outCubic(seg(p, 0, 0.2))),
			if p < 0.01 then 1 else lerp(0.05, 1, seg3),
			number + p * 6
		)
		SpearVFXKit.setGlyph(
			glyph2,
			lerp(0.3, 1, SpearVFXKit.outCubic(seg(p, 0, 0.3))),
			if p < 0.01 then 1 else lerp(0.05, 1, seg3),
			-number
		)
		for i, glyph3 in glyphs do
			local v = (i - 1) * 0.1
			SpearVFXKit.setGlyph(
				glyph3,
				lerp(0.1, 1, SpearVFXKit.outQuad(seg(p, v, v + 0.7))),
				if v > p then 1 else lerp(0, 1, seg(p, v + 0.1, v + 0.7)),
				number + i * 40
			)
		end
		table.clear(parts)
		table.clear(list2)
		local transparency = seg(p, 1.9, 2.5)
		for _, item in list do
			local result2 = SpearVFXKit.outBack(seg(p, item.delay, item.delay + 0.2))
			table.insert(parts, item.part)
			table.insert(list2, item.final - item.up * (item.len * (1 - result2 + SpearVFXKit.inQuad(transparency))))
			item.part.Transparency = transparency
		end
		Workspace:BulkMoveTo(parts, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end, function()
		meteorBreakerImpact:Destroy()
	end)
	return 3.2
end

return MeteorBreakerSpear