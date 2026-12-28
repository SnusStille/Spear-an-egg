local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local SpearVFXKit = require(script.Parent:WaitForChild("SpearVFXKit"))

local Tex, Atlas, rgb = SpearVFXKit.Tex, SpearVFXKit.Atlas, SpearVFXKit.rgb

local ns, cs = SpearVFXKit.ns, SpearVFXKit.cs

local maxDistance = if SpearVFXKit.Mobile then 75 else 110
local maxDistance2 = if SpearVFXKit.Mobile then 140 else 200

local MachineTierFx = {}
function MachineTierFx.RainbowColor(a: number?, b: number?): Color3
	return Color3.fromHSV((os.clock() * 0.09 + (b or 0)) % 1, a or 0.62, 1)
end

local statesByStation = {}
local function container()
	local effects = workspace:FindFirstChild("Effects")
	if not effects then
		effects = Instance.new("Folder")
		effects.Name = "Effects"
		effects.Parent = workspace
	end
	return effects
end
local function lerp(a, b, t)
	return a + (b - a) * t
end

local function L(p, position: Vector3)
	return p.base * CFrame.new(position)
end

local function holder(p, p2: string, position: Vector3, vector3: Vector3?, cframe: CFrame?)
	local result = L(p, position)
	if cframe then result *= cframe end
	return SpearVFXKit.part(p2, vector3 or Vector3.new(0.2, 0.2, 0.2), result, p.folder)
end

local function em(p, p2, emitter, idle: number, active: number, p3)
	emitter.Rate = 0
	local emitter2 = SpearVFXKit.emitter(p2, emitter)
	table.insert(p.ems, { e = emitter2, idle = idle, active = active, mid = p3 and p3.mid })
	return emitter2
end

local function beam(p, vector3: Vector3, vector3_2: Vector3, p2, ia: number, aa: number, s1: number?)
	local att = SpearVFXKit.att(p.hub, "B0", vector3)
	local att2 = SpearVFXKit.att(p.hub, "B1", vector3_2)
	local transparency = p2.Transparency or ns(0)
	local b = SpearVFXKit.beam(att, att2, p2)
	table.insert(p.beams, {
		b = b,
		base = transparency,
		ia = ia,
		aa = aa,
		s0 = p2.TextureSpeed or 0,
		s1 = s1 or p2.TextureSpeed or 0,
		k = -1,
	})
	return b
end

local function hitEm(p, emitter, p2: number)
	emitter.Rate = 0
	local emitter2 = SpearVFXKit.emitter(p.hitHolder, emitter)
	table.insert(p.hitEms, { e = emitter2, n = p2 })
	return emitter2
end

local function partsOf(p, p2: string, fxMat: string?, flag: boolean?)
	local vparts = {}
	for _, vpart in ipairs(p.vparts) do
		local fxGroup = vpart:GetAttribute("FxGroup")
		if
			fxGroup
			and (flag and fxGroup == p2 or not flag and (fxGroup == p2 or fxGroup:sub(1, #p2 + 1) == p2 .. "_"))
			and (fxMat == nil or vpart:GetAttribute("FxMat") == fxMat)
		then
			table.insert(vparts, vpart)
		end
	end
	return vparts
end
local function partsByMat(state, p: string, fxMat: string)
	return partsOf(state, p, fxMat)
end

local function unit(p, parts, data)
	if #parts == 0 then return nil end
	local unit2 = {
		parts = parts, rel = {}, pivot = data.pivot or Vector3.zero, axis = (data.axis or Vector3.yAxis).Unit,
		w0 = data.w0 or 0, w1 = data.w1 or data.w0 or 0, kw = data.kw or 0, bob = data.bob or 0, bf = data.bf or 1.4, ph = data.ph
			or math.random() * 6.28,
		ang = data.ang0 or 0, wob = data.wob,
	}
	for i, part in ipairs(parts) do
		unit2.rel[i] = p.base:ToObjectSpace(part.CFrame)
	end
	table.insert(p.units, unit2)
	return unit2
end

local function glow(p, list, options)
	for _, item in ipairs(list) do
		table.insert(p.glows, {
			p = item, t0 = options.t0 or 0, amp = options.amp or 0.3, f = options.f or 0.6, ph = math.random() * 6.28,
			flick = options.flick, kick = options.kick or 0.4,
		})
	end
end

local function comet(data, color: Color3, p: number, lifetime: number, p2: number?)
	local part = SpearVFXKit.part("Comet", Vector3.new(0.2, 0.2, 0.2), data.base, data.folder)
	local attachment0 = SpearVFXKit.att(part, "C0", Vector3.new(0, p / 2, 0))
	local attachment1 = SpearVFXKit.att(part, "C1", Vector3.new(0, -p / 2, 0))
	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment0
	trail.Attachment1 = attachment1
	trail.Texture = Tex.BeamSoft
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Color = cs(color)
	trail.Transparency = ns(0, 0.05, 1, 1)
	trail.Lifetime = lifetime
	trail.FaceCamera = true
	trail.WidthScale = ns(0, 1, 1, 0.2)
	trail.Enabled = false
	trail.Parent = part
	local bb
	if p2 then
		bb = SpearVFXKit.billboard(Tex.GlowSoft, nil, p2, part, { Color = color, Transparency = 1, Brightness = 2.2 })
	end
	local comet2 = {
		part = part,
		trail = trail,
		bb = bb,
		path = nil,
		t = 0,
		dur = 1,
		loop = false,
		on = false,
		phase = 0,
	}
	table.insert(data.comets, comet2)
	return comet2
end
local function samplePath(path, value: number, loop: boolean)
	local len = #path
	local v = if loop then len else len - 1
	local product = math.clamp(value, 0, 0.9999) * v
	local rounded = math.floor(product)
	local item = path[rounded + 1]
	local item2 = path[(rounded + 1) % len + 1]
	if not loop then item2 = path[math.min(rounded + 2, len)] end
	return item:Lerp(item2, product - rounded)
end
local function fire(comet2, path, dur: number, flag: boolean?, phase: number?)
	comet2.path = path
	comet2.dur = dur
	comet2.loop = flag == true
	comet2.t = 0
	comet2.on = true
	comet2.phase = phase or 0
	comet2.trail.Enabled = false
	comet2.fresh = true
end

local function lemniscate(p: number, vector: Vector3, p2: number, value: number?)
	local result = {}
	for i = 0, p2 - 1 do
		local angle = 2 * math.pi * i / p2
		local v = math.sin(angle) ^ 2 + 1
		table.insert(
			result,
			vector + Vector3.new(p * math.cos(angle) / v, (value or 1) * p * math.sin(angle) * math.cos(angle) / v, 0)
		)
	end
	return result
end
local function circle(vector: Vector3, p: number, limit: number, value: number?, value2: number?)
	local result = {}
	value = value or 0
	value2 = value2 or 2 * math.pi
	for i = 0, limit do
		local angle = value + (value2 - value) * i / limit
		table.insert(result, vector + Vector3.new(math.cos(angle) * p, math.sin(angle) * p, 0))
	end
	return result
end

local spec = {}

local rgb2 = rgb(196, 160, 112)

spec.Wooden = {
	c1 = rgb(255, 205, 120),
	c2 = rgb(200, 140, 70),
	build = function(p)
		glow(p, partsOf(p, "Static", "LampGlow"), { t0 = 0, amp = 0.12, f = 3.2, flick = true })
		for _, v in ipairs({ -1, 1 }) do
			em(p, holder(p, "LanternMotes", Vector3.new(v * 4.05, 6.1, -12.3), Vector3.new(1.4, 1.2, 1.2)), {
				Texture = Tex.GlowSoft, Lifetime = NumberRange.new(2.5, 4), Speed = NumberRange.new(0.05, 0.2), Spread = 180,
				Size = ns(0, 0, 0.3, 0.12, 1, 0), Color = cs(rgb(255, 214, 140)), Transparency = ns(0, 0.2, 1, 1),
				Acceleration = Vector3.new(0, 0.15, 0),
			}, 0.6, 1)
		end

		local deckDust = holder(p, "DeckDust", Vector3.new(0, 0.5, -6.5), Vector3.new(6, 0.2, 16))
		em(p, deckDust, {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(0.2, 0.6), Spread = 60, LightEmission = 0, LightInfluence = 1,
			Size = ns(0, 0.6, 1, 1.8), Color = cs(rgb2), Transparency = ns(0, 1, 0.3, 0.88, 1, 1), RotSpeed = NumberRange.new(-20, 20),
		}, 0, 1.6)
		hitEm(p, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(6, 11), Spread = 65, Direction = Enum.NormalId.Front,
			LightEmission = 0, LightInfluence = 1,
			Size = ns(0, 0.32, 1, 0.18), Color = cs(rgb(170, 118, 66)), Acceleration = Vector3.new(0, -38, 0), RotSpeed = NumberRange.new(-400, 400),
		}, 7)
		hitEm(p, {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(1.5, 3), Spread = 70, Direction = Enum.NormalId.Front,
			LightEmission = 0, LightInfluence = 1,
			Size = ns(0, 0.8, 1, 2.4), Color = cs(rgb2), Transparency = ns(0, 0.55, 1, 1),
		}, 3)
		hitEm(p, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.2, 0.35), Speed = NumberRange.new(4, 8), Spread = 60, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.5, 1, 0), Color = cs(rgb(255, 225, 160)),
		}, 3)
		p.hayDust = em(p, holder(p, "HayDust", Vector3.new(-2.5, 1.7, -14.5), Vector3.new(2, 0.3, 1.2)), {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(0.8, 1.4),
			Speed = NumberRange.new(0.6, 1.2), Spread = 40, LightEmission = 0, LightInfluence = 1, Size = ns(0, 0.5, 1, 1.6), Color = cs(rgb(225, 196, 110)),
			Transparency = ns(0, 0.7, 1, 1),
		}, 0, 0)
	end,
	hit = function(p)
		if p.near2 then p.hayDust:Emit(2) end
	end,
}

spec.Reinforced = {
	c1 = rgb(255, 180, 90),
	c2 = rgb(255, 120, 40),
	build = function(state)
		glow(state, partsOf(state, "Static", "LampGlow"), { t0 = 0, amp = 0.12, f = 2.6, flick = true })

		state.straps = {}
		for _, z in ipairs({ -3, -9.2, -14.6 }) do
			table.insert(state.straps, beam(state, Vector3.new(-4, 0.33, z), Vector3.new(4, 0.33, z), {
				Texture = Tex.BeamSoft, Width0 = 0.5, Width1 = 0.5,
				Color = cs(rgb(255, 170, 80)), Transparency = ns(1), FaceCamera = true, Segments = 1,
			}, 1, 1))
		end
		for _, v in ipairs({ -1, 1 }) do
			em(state, holder(state, "LanternMotes", Vector3.new(v * 4.4, 6.3, -12.3), Vector3.new(1.2, 1.2, 1.2)), {
				Texture = Tex.GlowSoft, Lifetime = NumberRange.new(2.5, 4),
				Speed = NumberRange.new(0.05, 0.2), Spread = 180, Size = ns(0, 0, 0.3, 0.12, 1, 0), Color = cs(rgb(255, 200, 120)), Transparency = ns(0, 0.2, 1, 1),
			}, 0.6, 1)
		end
		em(state, holder(state, "CapSparks", Vector3.new(0, 2.6, -7.05), Vector3.new(7, 0.2, 8.7)), {
			Texture = Tex.Spark, Lifetime = NumberRange.new(0.25, 0.45),
			Speed = NumberRange.new(3, 6), Spread = 50, Size = ns(0, 0.22, 1, 0), Color = cs(0, rgb(255, 240, 190), 1, rgb(255, 140, 50)), Acceleration = Vector3.new(0, -30, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.2),
		}, 0, 3)
		hitEm(state, {
			Texture = Tex.Spark, Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(10, 18), Spread = 60, Direction = Enum.NormalId.Front,
			Drag = 2,
			Size = ns(0, 0.3, 1, 0), Color = cs(0, rgb(255, 240, 180), 1, rgb(255, 130, 40)), Acceleration = Vector3.new(0, -40, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.5),
		}, 10)
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(6, 11), Spread = 65, Direction = Enum.NormalId.Front,
			LightEmission = 0, LightInfluence = 1,
			Size = ns(0, 0.32, 1, 0.18), Color = cs(rgb(160, 110, 62)), Acceleration = Vector3.new(0, -38, 0), RotSpeed = NumberRange.new(-400, 400),
		}, 6)
		state.clampGlint = em(
			state,
			holder(state, "ClampGlints", Vector3.new(0, 3.4, -12.3), Vector3.new(4.4, 4.4, 0.1)),
			{
				Texture = Tex.Star4, Lifetime = NumberRange.new(0.25, 0.4),
				Speed = NumberRange.new(0), Size = ns(0, 0, 0.4, 0.9, 1, 0), Color = cs(rgb(255, 235, 200)),
			},
			0,
			0
		)
	end,
	hit = function(state)
		state.strapT = 0
		if state.near2 then state.clampGlint:Emit(3) end
	end,
	tick = function(state, dt)
		if state.strapT then
			state.strapT += dt
			local v = state.strapT / 0.45
			for i, strap in ipairs(state.straps) do
				local remaining = math.clamp(1 - math.abs(v * 3 - (i - 1)), 0, 1)
				strap.Transparency = ns(0, 1, 0.5, 1 - remaining * 0.75, 1, 1)
			end
			if v >= 1.4 then
				state.strapT = nil
				for _, strap in ipairs(state.straps) do
					strap.Transparency = ns(1)
				end
			end
		end
	end,
}

spec.Iron = {
	c1 = rgb(255, 170, 70),
	c2 = rgb(255, 110, 30),
	build = function(p)
		glow(p, partsOf(p, "Static", "HotGlow"), { t0 = 0, amp = 0.25, f = 0.9, flick = true, kick = 0.5 })
		em(p, holder(p, "Smokestack", Vector3.new(3.3, 12.1, -13.4), Vector3.new(0.7, 0.2, 0.7)), {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(2.4, 3.6),
			Speed = NumberRange.new(1.2, 2), Spread = 12, LightEmission = 0, LightInfluence = 1, Size = ns(0, 0.7, 1, 3.2), Color = cs(rgb(120, 118, 122)),
			Transparency = ns(0, 0.65, 1, 1), RotSpeed = NumberRange.new(-25, 25),
			Acceleration = Vector3.new(0.3, 0.4, 0),
		}, 1.1, 3, { mid = true })
		local furnaceMouth = holder(p, "FurnaceMouth", Vector3.new(-2.3, 0.95, -13.5), Vector3.new(1, 0.5, 0.2))
		em(p, furnaceMouth, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.9, 1.5), Speed = NumberRange.new(0.4, 1), Spread = 30, Direction = Enum.NormalId.Back,
			Size = ns(0, 0.15, 1, 0), Color = cs(0, rgb(255, 210, 120), 1, rgb(255, 90, 20)),
			Acceleration = Vector3.new(0, 2.2, 0),
		}, 2.5, 5)
		em(p, holder(p, "GearMesh", Vector3.new(-1.1, 9.4, -12.5), Vector3.new(0.3, 0.3, 0.3)), {
			Texture = Tex.Spark, Lifetime = NumberRange.new(0.2, 0.4),
			Speed = NumberRange.new(4, 8), Spread = 45, Direction = Enum.NormalId.Back, Size = ns(0, 0.18, 1, 0), Color = cs(0, rgb(255, 245, 200), 1, rgb(255, 150, 40)),
			Acceleration = Vector3.new(0, -30, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.4),
		}, 0, 6)
		hitEm(p, {
			Texture = Tex.Spark, Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(12, 22), Spread = 70, Direction = Enum.NormalId.Front,
			Drag = 1.5,
			Size = ns(0, 0.38, 1, 0), Color = cs(0, rgb(255, 245, 200), 1, rgb(255, 120, 30)), Acceleration = Vector3.new(0, -48, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.8),
		}, 18)
		hitEm(p, {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(0.7, 1.1), Speed = NumberRange.new(2, 4), Spread = 70, Direction = Enum.NormalId.Front,
			LightEmission = 0, LightInfluence = 1,
			Size = ns(0, 1, 1, 3), Color = cs(rgb(95, 92, 96)), Transparency = ns(0, 0.5, 1, 1),
		}, 4)
		hitEm(p, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.12, 0.18), Speed = NumberRange.new(0), Size = ns(0, 3.2, 1, 4.2),
			Color = cs(rgb(255, 170, 70)), Transparency = ns(0, 0.35, 1, 1),
		}, 1)
	end,
}

spec.Steel = {
	c1 = rgb(70, 200, 255),
	c2 = rgb(160, 235, 255),
	build = function(state)
		local ringTint = rgb(80, 205, 255)
		local v = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 3, TextureSpeed = 0.5, FaceCamera = true, Segments = 1,
			Width0 = 0.32, Width1 = 0.32,
			Color = cs(0, ringTint, 1, rgb(190, 245, 255)), Transparency = ns(0, 1, 0.08, 0.35, 0.92, 0.35, 1, 1), Brightness = 2,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v2 * 1.38, 0.33, 1.2),
				Vector3.new(v2 * 1.38, 0.33, -13.2),
				table.clone(v),
				0.35,
				1,
				2.6
			)
			local clone = table.clone(v)
			clone.Width0, clone.Width1 = 0.22, 0.22
			beam(state, Vector3.new(v2 * 2.57, 1.2, -12.62), Vector3.new(v2 * 2.57, 8, -12.62), clone, 0.25, 1, 2.2)
		end
		glow(state, partsOf(state, "Static", "EnergyBlue"), { t0 = 0, amp = 0.18, f = 0.5, kick = 0.35 })
		unit(state, partsOf(state, "Rotor"), {
			pivot = Vector3.new(0, 3.4, -12.65),
			axis = Vector3.zAxis,
			w0 = 0.35,
			w1 = 1.6,
			kw = 6,
		})

		for _, v2 in ipairs({ -1, 1 }) do
			em(state, holder(state, "PistonVent", Vector3.new(v2 * 3.45, 8.3, -11.6), Vector3.new(1.2, 0.2, 0.3)), {
				Texture = Tex.Star4, Lifetime = NumberRange.new(0.3, 0.5),
				Speed = NumberRange.new(1, 2.5), Spread = 40, Size = ns(0, 0.22, 1, 0), Color = cs(ringTint),
			}, 0, 4)
		end
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.18, 0.3), Speed = NumberRange.new(16, 26), Spread = 75, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.55, 1, 0.1), Color = cs(0, Color3.new(1, 1, 1), 1, ringTint), Orientation = Enum.ParticleOrientation.VelocityParallel,
			Squash = NumberSequence.new(-2),
		}, 12)
		hitEm(state, {
			Texture = Tex.Lightning,
			Lifetime = NumberRange.new(0.08, 0.14),
			Speed = NumberRange.new(0),
			Size = ns(2.6),
			Color = cs(ringTint),
			Rotation = NumberRange.new(-180, 180),
		}, 2)
		state.ringTint = ringTint

		state.laneComets = { comet(state, ringTint, 0.35, 0.22, 0.9), comet(state, ringTint, 0.35, 0.22, 0.9) }
	end,
	hit = function(p)
		for i, laneComet in ipairs(p.laneComets) do
			local x = if i == 1 then -1.38 else 1.38
			fire(laneComet, { Vector3.new(x, 0.45, -13), Vector3.new(x, 0.45, 1) }, 0.38)
		end
	end,
}

spec.Gold = {
	c1 = rgb(255, 210, 90),
	c2 = rgb(255, 170, 40),
	build = function(state)
		local ringTint = rgb(255, 214, 110)
		glow(state, partsOf(state, "Static", "GoldGlow"), { t0 = 0.05, amp = 0.22, f = 0.35, kick = 0.3 })

		local v = {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(0), Size = ns(0, 0, 0.35, 0.75, 1, 0),
			Color = cs(rgb(255, 245, 210)), Rotation = NumberRange.new(-15, 15), RotSpeed = NumberRange.new(-30, 30), ZOffset = 0.5,
		}
		em(
			state,
			holder(state, "ArchGlints", Vector3.new(0, 9.8, -12.3), Vector3.new(8, 4.4, 0.3)),
			table.clone(v),
			1.6,
			3.5
		)
		em(
			state,
			holder(state, "RailGlints", Vector3.new(0, 1.6, -7), Vector3.new(7.4, 0.8, 9.4)),
			table.clone(v),
			1.2,
			3
		)
		local crownGlow = holder(state, "CrownGlow", Vector3.new(0, 12.1, -13.4))
		state.crown = SpearVFXKit.billboard(Tex.GlowSoft, nil, 6, crownGlow, {
			Color = rgb(255, 200, 90),
			Transparency = 0.7,
			Brightness = 1.6,
			CamOffset = Vector3.new(0, 0, -1),
		})
		local v2 = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.5, TextureSpeed = 0.4, FaceCamera = true, Segments = 1,
			Width0 = 0.28, Width1 = 0.28,
			Color = cs(0, ringTint, 1, rgb(255, 160, 40)), Transparency = ns(0, 1, 0.1, 0.3, 0.9, 0.3, 1, 1), Brightness = 2,
		}
		for _, v3 in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v3 * 3.45, 2.05, -2.3),
				Vector3.new(v3 * 3.45, 2.05, -11.8),
				table.clone(v2),
				0,
				1,
				2.2
			)
		end

		state.archComets = { comet(state, ringTint, 0.4, 0.3, 1.1), comet(state, ringTint, 0.4, 0.3, 1.1) }
		state.archL = circle(Vector3.new(0, 7.6, -12.3), 3.15, 12, math.pi, math.rad(90))
		state.archR = circle(Vector3.new(0, 7.6, -12.3), 3.15, 12, 0, math.rad(90))
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.35, 0.65), Speed = NumberRange.new(8, 15), Spread = 70, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 0.8, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 1, ringTint), RotSpeed = NumberRange.new(-200, 200),
		}, 12)
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(7, 13), Spread = 70, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.35, 1, 0.15), Color = cs(rgb(255, 205, 80)), Acceleration = Vector3.new(0, -30, 0), RotSpeed = NumberRange.new(-400, 400),
		}, 8)
		state.ringTint = ringTint
	end,
	hit = function(data)
		if data.blend > 0.3 then
			fire(data.archComets[1], data.archL, 0.5)
			fire(data.archComets[2], data.archR, 0.5)
		end
	end,
	tick = function(data, _, dt)
		if data.crown then
			data.crown.img.ImageTransparency = 0.72 - math.sin(dt * 1.3) * 0.12 - 0.15 * data.blend - 0.2 * data.kick
		end
	end,
}

spec.Diamond = {
	c1 = rgb(150, 240, 255),
	c2 = rgb(60, 200, 240),
	build = function(p)
		local ringTint = rgb(150, 240, 255)
		glow(p, partsOf(p, "Static", "CyanGlow"), { t0 = 0.05, amp = 0.2, f = 0.4, kick = 0.3 })
		unit(p, partsOf(p, "FloatGem"), {
			pivot = Vector3.new(0, 11.9, -13),
			axis = Vector3.yAxis,
			w0 = 0.45,
			w1 = 1.6,
			kw = 4,
			bob = 0.22,
			bf = 1.1,
		})
		local v = {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(0), Size = ns(0, 0, 0.4, 0.6, 1, 0),
			Color = cs(rgb(235, 255, 255)), RotSpeed = NumberRange.new(-60, 60), ZOffset = 0.4,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			em(
				p,
				holder(p, "SpireSparkle", Vector3.new(v2 * 3.7, 5.6, -13), Vector3.new(2.2, 9, 2)),
				table.clone(v),
				1.5,
				3.5
			)
			em(p, holder(p, "SpireWisps", Vector3.new(v2 * 3.6, 2, -13), Vector3.new(1.6, 0.4, 1.6)), {
				Texture = "rbxassetid://100586866963247", Lifetime = NumberRange.new(2.4, 3.4),
				Speed = NumberRange.new(1.2, 2), Spread = 12, Size = ns(0, 1.2, 1, 2.6), Color = cs(0, rgb(200, 250, 255), 1, ringTint), Transparency = ns(0, 1, 0.25, 0.72, 1, 1),
				Rotation = NumberRange.new(-20, 20), RotSpeed = NumberRange.new(-15, 15),
				LightEmission = 0.6,
			}, 0.5, 1.4)
		end

		em(p, holder(p, "CornerSparkle", Vector3.new(0, 1.6, -6.2), Vector3.new(8.4, 1.4, 18.6)), table.clone(v), 1, 2)
		local v2 = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 3, TextureSpeed = 0.4, FaceCamera = true, Segments = 1,
			Width0 = 0.3, Width1 = 0.3,
			Color = cs(0, ringTint, 1, Color3.new(1, 1, 1)), Transparency = ns(0, 1, 0.08, 0.3, 0.92, 0.3, 1, 1), Brightness = 2,
		}
		for _, v3 in ipairs({ -1, 1 }) do
			beam(p, Vector3.new(v3 * 2, 0.34, 2.9), Vector3.new(v3 * 2, 0.34, -15.3), table.clone(v2), 0.3, 1, 2)
		end
		hitEm(p, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(9, 16), Spread = 75, Direction = Enum.NormalId.Front,
			Drag = 3,
			Size = ns(0, 0.7, 1, 0.1), Color = cs(0, Color3.new(1, 1, 1), 1, ringTint), Acceleration = Vector3.new(0, -14, 0), RotSpeed = NumberRange.new(-300, 300),
		}, 14)
		hitEm(p, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.3, 0.55), Speed = NumberRange.new(5, 10), Spread = 80, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.9, 1, 0), Color = cs(Color3.new(1, 1, 1)),
		}, 8)
		p.ringTint = ringTint
	end,
}

spec.Obsidian = {
	c1 = rgb(190, 100, 255),
	c2 = rgb(110, 40, 220),
	build = function(state)
		local ringTint = rgb(185, 90, 255)
		glow(state, partsOf(state, "Static", "PurpleGlow"), { t0 = 0.05, amp = 0.3, f = 0.45, kick = 0.4 })
		unit(state, partsOf(state, "Core"), {
			pivot = Vector3.new(0, 11, -12.6),
			axis = Vector3.yAxis,
			w0 = 0.6,
			w1 = 2.2,
			kw = 6,
			bob = 0.15,
			bf = 1.3,
		})
		local v = {
			Texture = Tex.FlameFlip, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4, FlipMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.55, 0.8), Speed = NumberRange.new(1.4, 2.4), Spread = 10, Size = ns(0, 0.9, 0.5, 1.3, 1, 0.5),
			Color = cs(0, rgb(240, 200, 255), 0.4, ringTint, 1, rgb(80, 20, 160)), Transparency = ns(0, 0.2, 0.7, 0.4, 1, 1), Acceleration = Vector3.new(0, 2, 0),
			LightEmission = 0.9,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			em(
				state,
				holder(state, "HornFlame", Vector3.new(v2 * 5.65, 12.1, -13), Vector3.new(0.3, 0.2, 0.3)),
				table.clone(v),
				6,
				12
			)

			em(state, holder(state, "ShadowWisp", Vector3.new(v2 * 3.7, 3.5, -13), Vector3.new(2.2, 6, 2.2)), {
				Texture = "rbxassetid://100586866963247", Lifetime = NumberRange.new(2.5, 3.5),
				Speed = NumberRange.new(0.4, 0.9), Spread = 25, LightEmission = 0, LightInfluence = 0, Size = ns(0, 1.5, 1, 3.2),
				Color = cs(rgb(40, 10, 70)), Transparency = ns(0, 1, 0.3, 0.55, 1, 1), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-12, 12),
			}, 0.7, 1.6)
		end
		em(
			state,
			holder(state, "Brazier", Vector3.new(3.05, 2.75, -0.6), Vector3.new(0.5, 0.2, 0.5)),
			table.clone(v),
			4,
			7
		)

		for _, v2 in ipairs({ -1, 1 }) do
			em(state, holder(state, "Embers", Vector3.new(v2 * 2.6, 1.6, -14.7), Vector3.new(1.2, 0.3, 1.2)), {
				Texture = Tex.GlowSoft, Lifetime = NumberRange.new(1.5, 2.6),
				Speed = NumberRange.new(1, 2.2), Spread = 25, Size = ns(0, 0.16, 1, 0), Color = cs(0, rgb(255, 200, 110), 1, rgb(255, 90, 30)),
				Acceleration = Vector3.new(0.4, 0.6, 0),
			}, 2, 5)
		end
		local v2 = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.4, TextureSpeed = 0.35, FaceCamera = true, Segments = 1,
			Width0 = 0.4, Width1 = 0.25,
			Color = cs(0, rgb(230, 170, 255), 1, ringTint), Transparency = ns(0, 1, 0.1, 0.3, 0.9, 0.35, 1, 1), Brightness = 2,
		}
		for _, v3 in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v3 * 2.82, 1, -12.1),
				Vector3.new(v3 * 2.85, 7.4, -12.1),
				table.clone(v2),
				0.25,
				1,
				2.2
			)
		end
		hitEm(state, {
			Texture = Tex.FlameFlip, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4, FlipMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.45, 0.65), Speed = NumberRange.new(3, 7), Spread = 70, Direction = Enum.NormalId.Front,
			Size = ns(0, 1.4, 1, 2.4), Color = cs(0, rgb(240, 200, 255), 0.5, ringTint, 1, rgb(70, 20, 150)),
		}, 7)
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.4, 0.75), Speed = NumberRange.new(9, 15), Spread = 70, Direction = Enum.NormalId.Front,
			LightEmission = 0.3,
			Size = ns(0, 0.45, 1, 0.1), Color = cs(rgb(60, 30, 90)), Acceleration = Vector3.new(0, -30, 0), RotSpeed = NumberRange.new(-400, 400),
		}, 8)
		hitEm(state, {
			Texture = "rbxassetid://100586866963247", Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(2, 4), Spread = 80, Direction = Enum.NormalId.Front,
			LightEmission = 0,
			Size = ns(0, 1.5, 1, 3), Color = cs(rgb(35, 10, 60)), Transparency = ns(0, 0.45, 1, 1), Rotation = NumberRange.new(-180, 180),
		}, 3)
		state.ringTint = ringTint
		state.glyph = { Atlas.Meteor, 3 }
	end,
}

spec.Titan = {
	c1 = rgb(255, 160, 50),
	c2 = rgb(255, 110, 20),
	build = function(state)
		local rgb3 = rgb(255, 160, 50)
		glow(state, partsOf(state, "Core"), { t0 = 0, amp = 0.28, f = 0.8, kick = 0.6 })
		unit(state, partsOf(state, "Core"), {
			pivot = Vector3.new(0, 12.9, -13.1),
			axis = Vector3.yAxis,
			w0 = 0.3,
			w1 = 1,
		})
		unit(state, partsByMat(state, "CoreRings", "ArmorMid"), {
			pivot = Vector3.new(0, 12.9, -13.1),
			axis = Vector3.zAxis,
			w0 = 0.5,
			w1 = 2.4,
			kw = 6,
		})
		unit(state, partsByMat(state, "CoreRings", "Gunmetal"), {
			pivot = Vector3.new(0, 12.9, -13.1),
			axis = Vector3.xAxis,
			w0 = -0.4,
			w1 = -2,
			kw = -5,
		})
		unit(state, partsByMat(state, "CoreRings", "ArmorDark"), {
			pivot = Vector3.new(0, 12.9, -13.1),
			axis = Vector3.new(0.259, 0.839, 0.479),
			w0 = 0.3,
			w1 = 1.6,
			kw = 4,
		})

		state.jets = {}
		for _, v in ipairs({ -1, 1 }) do
			for _, v2 in ipairs({ -0.6, 0.6 }) do
				local exhaust = holder(
					state,
					"Exhaust",
					Vector3.new(v * 4.45, 14, -13.4 + v2),
					Vector3.new(0.5, 0.2, 0.5)
				)
				em(state, exhaust, {
					Texture = Tex.Smoke, Lifetime = NumberRange.new(1.8, 2.6), Speed = NumberRange.new(1, 1.8), Spread = 10, LightEmission = 0,
					LightInfluence = 1,
					Size = ns(0, 0.5, 1, 2.2), Color = cs(rgb(150, 150, 155)), Transparency = ns(0, 0.7, 1, 1), RotSpeed = NumberRange.new(-20, 20),
				}, 0.5, 0.8, { mid = true })
				table.insert(state.jets, SpearVFXKit.emitter(exhaust, {
					Texture = Tex.Smoke, Rate = 0, Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(9, 14), Spread = 6, LightEmission = 0.1,
					LightInfluence = 0.8,
					Size = ns(0, 0.5, 1, 2.4), Color = cs(rgb(235, 235, 240)), Transparency = ns(0, 0.35, 1, 1),
					Drag = 2,
				}))
			end
		end
		local v = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2, TextureSpeed = 0.5, FaceCamera = true, Segments = 8,
			Width0 = 0.35, Width1 = 0.35,
			Color = cs(0, rgb(255, 220, 140), 1, rgb3), Transparency = ns(0, 1, 0.12, 0.3, 0.88, 0.3, 1, 1), Brightness = 2, Curve0 = 1.2, Curve1 = -1.2,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			beam(state, Vector3.new(v2 * 3, 10.9, -11.9), Vector3.new(v2 * 1, 12.4, -12.2), table.clone(v), 0.15, 1, 3)
		end

		glow(state, partsOf(state, "Pad", "CoreGlow"), { t0 = 0.1, amp = 0.25, f = 0.6, kick = 0.5 })
		hitEm(state, {
			Texture = Tex.Spark, Lifetime = NumberRange.new(0.3, 0.55), Speed = NumberRange.new(14, 24), Spread = 70, Direction = Enum.NormalId.Front,
			Drag = 1.5,
			Size = ns(0, 0.42, 1, 0), Color = cs(0, rgb(255, 245, 200), 1, rgb3), Acceleration = Vector3.new(0, -45, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-1.8),
		}, 18)
		hitEm(state, {
			Texture = Tex.Smoke, Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(6, 10), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4, LightEmission = 0.1, LightInfluence = 0.8,
			Size = ns(0, 1.2, 1, 3.4), Color = cs(rgb(230, 230, 235)), Transparency = ns(0, 0.45, 1, 1),
		}, 6)
		hitEm(state, {
			Texture = Tex.GlowSoft,
			Lifetime = NumberRange.new(0.14, 0.2),
			Speed = NumberRange.new(0),
			Size = ns(0, 3.5, 1, 5),
			Color = cs(rgb3),
			Transparency = ns(0, 0.3, 1, 1),
		}, 1)
		state.ringTint = rgb3
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 12.9, -12)
	end,
	hit = function(p)
		if not p.near2 then return end
		for _, jet in ipairs(p.jets) do
			jet:Emit(if SpearVFXKit.Mobile then 2 else 4)
		end
	end,
}

spec.Mythic = {
	c1 = rgb(255, 70, 60),
	c2 = rgb(255, 150, 40),
	build = function(state)
		local color = rgb(255, 60, 50)
		glow(state, partsOf(state, "Static", "FlameRed"), { t0 = 0, amp = 0.15, f = 2.4, flick = true, kick = 0.3 })
		glow(state, partsOf(state, "Static", "FlameOrange"), { t0 = 0, amp = 0.15, f = 2.8, flick = true })
		for _, instance in ipairs(partsOf(state, "Floating")) do
			local fxGroup = instance:GetAttribute("FxGroup")
			if instance:GetAttribute("FxMat") == "FlameRed" and fxGroup == "Floating_9" then
				unit(state, { instance }, {
					pivot = state.base:PointToObjectSpace(instance.Position),
					axis = Vector3.yAxis,
					w0 = 0.8,
					w1 = 2.5,
					kw = 6,
					bob = 0.25,
					bf = 1,
				})
			else
				unit(state, { instance }, { bob = 0.18, bf = 0.9 + math.random() * 0.6 })
			end
		end
		local v = {
			Texture = Tex.FlameFlip, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4, FlipMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.5, 0.75), Speed = NumberRange.new(1.4, 2.4), Spread = 10, Size = ns(0, 0.9, 0.5, 1.3, 1, 0.4),
			Color = cs(0, rgb(255, 230, 150), 0.35, rgb(255, 110, 40), 1, rgb(180, 20, 30)), Transparency = ns(0, 0.15, 0.7, 0.35, 1, 1), Acceleration = Vector3.new(0, 2, 0),
		}
		for _, v2 in ipairs({ -1, 1 }) do
			for _, z in ipairs({ 3.1, -15.5 }) do
				em(
					state,
					holder(state, "CornerFlame", Vector3.new(v2 * 4.1, 1.9, z), Vector3.new(0.4, 0.2, 0.4)),
					table.clone(v),
					4,
					8
				)
			end
			em(
				state,
				holder(state, "BrazierFlame", Vector3.new(v2 * 2.6, 2.1, -14.7), Vector3.new(0.6, 0.2, 0.6)),
				table.clone(v),
				6,
				10
			)
			em(state, holder(state, "Embers", Vector3.new(v2 * 2.6, 2.6, -14.7), Vector3.new(1, 0.3, 1)), {
				Texture = Tex.GlowSoft, Lifetime = NumberRange.new(1.6, 2.8),
				Speed = NumberRange.new(1.2, 2.4), Spread = 30, Size = ns(0, 0.16, 1, 0), Color = cs(0, rgb(255, 220, 120), 1, rgb(255, 60, 30)),
				Acceleration = Vector3.new(0.5, 0.8, 0),
			}, 2.5, 6)
		end
		state.ringPath = circle(Vector3.new(0, 3.4, -12.4), 3.35, 28)
		state.loopComets = { comet(state, color, 0.45, 0.45, 1), comet(state, color, 0.45, 0.45, 1) }
		fire(state.loopComets[1], state.ringPath, 3.2, true)
		fire(state.loopComets[2], state.ringPath, 3.2, true, 0.5)
		hitEm(state, {
			Texture = Tex.FlameFlip, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4, FlipMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.4, 0.6), Speed = NumberRange.new(4, 8), Spread = 70, Direction = Enum.NormalId.Front,
			Size = ns(0, 1.5, 1, 2.6), Color = cs(0, rgb(255, 230, 160), 0.4, rgb(255, 90, 40), 1, rgb(170, 20, 30)),
		}, 8)
		hitEm(state, {
			Texture = Tex.Crescent, Lifetime = NumberRange.new(0.3, 0.5), Speed = NumberRange.new(6, 11), Spread = 90, Direction = Enum.NormalId.Front,
			Drag = 6,
			Size = ns(0, 1.3, 1, 0.4), Color = cs(0, rgb(255, 200, 160), 1, color), RotSpeed = NumberRange.new(-260, 260),
		}, 5)
		hitEm(state, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(5, 10), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 2,
			Size = ns(0, 0.2, 1, 0), Color = cs(0, rgb(255, 210, 120), 1, color),
			Acceleration = Vector3.new(0, 4, 0),
		}, 10)
		state.ringTint = color
		state.glyph = { Atlas.Meteor, 2 }
		state.lightCol = color
		state.lightAt = Vector3.new(0, 3.4, -11.6)
	end,
	tick = function(p)
		local dur = lerp(3.2, 1.1, p.blend)
		for _, loopComet in ipairs(p.loopComets) do
			loopComet.dur = dur
		end
	end,
}

spec.Celestial = {
	c1 = rgb(255, 240, 190),
	c2 = rgb(160, 220, 255),
	build = function(state)
		local rgb3 = rgb(255, 240, 200)
		glow(state, partsOf(state, "Static", "HolyGlow"), { t0 = 0.05, amp = 0.2, f = 0.35, kick = 0.3 })
		unit(state, partsOf(state, "Halo"), {
			pivot = Vector3.new(0, 14, -13),
			axis = Vector3.new(0, 0.939, 0.343),
			w0 = 0.5,
			w1 = 1.5,
			bob = 0.12,
			bf = 0.8,
		})
		unit(state, partsByMat(state, "Rotor", "Gold"), {
			pivot = Vector3.new(0, 3.4, -12.85),
			axis = Vector3.new(0.343, 0, 0.939),
			w0 = 0.4,
			w1 = 1.8,
			kw = 5,
		})
		unit(state, partsByMat(state, "Rotor", "Ivory"), {
			pivot = Vector3.new(0, 3.4, -12.85),
			axis = Vector3.new(-0.343, 0, 0.939),
			w0 = -0.3,
			w1 = -1.5,
			kw = -4,
		})

		for _, x in ipairs({ -2.2, -0.75, 0.75, 2.2 }) do
			beam(state, Vector3.new(x * 0.25, 13.8, -12.9), Vector3.new(x, 5.8, -12.2), {
				Texture = Tex.BeamSoft, Width0 = 0.6, Width1 = 2.2, FaceCamera = true, Segments = 1,
				Color = cs(rgb3), Transparency = ns(0, 0.45, 0.5, 0.75, 1, 1), TextureSpeed = 0.15, Brightness = 1.4,
			}, 0.35, 0.9)
		end
		em(state, holder(state, "Motes", Vector3.new(0, 7.5, -10), Vector3.new(9, 9, 6)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(0.1, 0.3), Spread = 180,
			Size = ns(0, 0, 0.3, 0.2, 1, 0), Color = cs(0, rgb3, 1, rgb(200, 230, 255)),
			Acceleration = Vector3.new(0, 0.25, 0),
		}, 3, 6, { mid = true })
		for _, v in ipairs({ -1, 1 }) do
			em(state, holder(state, "WingShimmer", Vector3.new(v * 5.6, 9.3, -13.5), Vector3.new(2.6, 4.4, 0.6)), {
				Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7),
				Speed = NumberRange.new(0), Size = ns(0, 0, 0.4, 0.55, 1, 0), Color = cs(Color3.new(1, 1, 1)),
				ZOffset = 0.4,
			}, 1.2, 5)
			beam(state, Vector3.new(v * 3.6, 0.8, -12.25), Vector3.new(v * 3.6, 8.8, -12.25), {
				Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.5, TextureSpeed = 0.4, FaceCamera = true, Segments = 1,
				Width0 = 0.4, Width1 = 0.3,
				Color = cs(0, rgb3, 1, rgb(255, 215, 120)),
				Transparency = ns(0, 1, 0.1, 0.35, 0.9, 0.35, 1, 1), Brightness = 2,
			}, 0, 1, 2.2)
		end
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(6, 12), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 0.9, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 1, rgb(255, 225, 140)),
		}, 14)
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(14, 22), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.5, 1, 0.1), Color = cs(rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 10)
		state.ringTint = rgb3
		state.glyph = { Atlas.Lunar, 3 }
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 5, -11.5)
	end,
}

spec.Cosmic = {
	c1 = rgb(170, 130, 255),
	c2 = rgb(255, 100, 210),
	build = function(state)
		local color = rgb(255, 100, 215)
		local ringTint = rgb(150, 110, 255)
		local color2 = rgb(130, 240, 255)
		glow(state, partsOf(state, "Static", "NebulaPink"), { t0 = 0.05, amp = 0.22, f = 0.4, kick = 0.35 })

		unit(state, partsByMat(state, "Planet", "Planet"), {
			pivot = Vector3.new(0, 12.6, -13),
			axis = Vector3.yAxis,
			w0 = 0.25,
			w1 = 0.8,
		})
		unit(state, partsByMat(state, "Planet", "PlanetBand"), {
			pivot = Vector3.new(0, 12.6, -13),
			axis = Vector3.yAxis,
			w0 = 0.25,
			w1 = 0.8,
		})
		unit(state, partsByMat(state, "Planet", "PlanetRing"), {
			pivot = Vector3.new(0, 12.6, -13),
			axis = Vector3.new(0.101, 0.395, 0.913),
			w0 = 0.35,
			w1 = 1.2,
			kw = 3,
		})

		local list = {
			{ c = Vector3.new(0, 12.6, -13), axis = Vector3.new(-0.396, 0.724, 0.565), rmin = 2.2 },
			{ c = Vector3.new(-3.8, 0, -13), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(3.8, 0, -13), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(-4.1, 0, 3.1), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(4.1, 0, 3.1), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(-4.1, 0, -15.5), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(4.1, 0, -15.5), axis = Vector3.yAxis, vertical = true },
			{ c = Vector3.new(3.05, 0, -0.6), axis = Vector3.yAxis, vertical = true },
		}
		for _, instance in ipairs(partsOf(state, "Orbit")) do
			local fxMat = instance:GetAttribute("FxMat")
			if fxMat == "StarYellow" or fxMat == "StarCyan" then
				local localPoint = state.base:PointToObjectSpace(instance.Position)
				local foundItem
				local minValue = math.huge
				for _, item in ipairs(list) do
					local v
					if item.vertical then
						v = Vector2.new(localPoint.X - item.c.X, localPoint.Z - item.c.Z).Magnitude
					elseif (localPoint - item.c).Magnitude > (item.rmin or 0) then
						v = (localPoint - item.c).Magnitude * 0.6
					else
						v = math.huge
					end

					if v < minValue then
						foundItem = item
						minValue = v
					end
				end
				if foundItem then
					local pivot
					if foundItem.vertical then
						pivot = Vector3.new(foundItem.c.X, localPoint.Y, foundItem.c.Z)
					else
						pivot = foundItem.c
					end
					unit(state, { instance }, {
						pivot = pivot,
						axis = foundItem.axis,
						w0 = 0.6 + math.random() * 0.3,
						w1 = 2,
						kw = 3,
					})
				end
			end
		end
		for _, v in ipairs(partsOf(state, "Floating")) do
			unit(state, { v }, { bob = 0.2, bf = 0.8 + math.random() * 0.5 })
		end

		em(state, holder(state, "NebulaGate", Vector3.new(0, 7.5, -13.4), Vector3.new(6, 7, 1)), {
			Texture = "rbxassetid://76894370218040", Lifetime = NumberRange.new(4, 6), Speed = NumberRange.new(0.1, 0.3), Spread = 180,
			Size = ns(0, 2.5, 1, 4.5), Color = cs(0, color, 0.5, ringTint, 1, rgb(80, 120, 255)), Transparency = ns(0, 1, 0.3, 0.8, 0.7, 0.82, 1, 1),
			Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-8, 8),
		}, 0.6, 1.2)
		em(state, holder(state, "NebulaPlanet", Vector3.new(0, 12.6, -13), Vector3.new(4.5, 4.5, 1)), {
			Texture = "rbxassetid://76894370218040", Lifetime = NumberRange.new(4, 6), Speed = NumberRange.new(0.05, 0.2), Spread = 180,
			Size = ns(0, 3, 1, 5), Color = cs(0, ringTint, 1, color), Transparency = ns(0, 1, 0.3, 0.84, 0.7, 0.86, 1, 1), Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-6, 6),
			ZOffset = -1,
		}, 0.5, 0.9)
		em(state, holder(state, "Twinkles", Vector3.new(0, 6, -9), Vector3.new(9, 10, 12)), {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(0),
			Size = ns(0, 0, 0.5, 0.4, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 1, color2),
		}, 3, 6, { mid = true })
		state.archPath = circle(Vector3.new(0, 8, -12.4), 3.4, 18, 0, math.pi)
		for i = #state.archPath - 1, 2, -1 do
			table.insert(state.archPath, state.archPath[i])
		end
		state.arcComets = { comet(state, color, 0.4, 0.35, 1), comet(state, color2, 0.35, 0.35, 0.9) }
		fire(state.arcComets[1], state.archPath, 2.6, true)
		fire(state.arcComets[2], state.archPath, 2.6, true, 0.5)
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(7, 13), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 0.8, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 0.5, color2, 1, color),
		}, 16)
		hitEm(state, {
			Texture = "rbxassetid://76894370218040", Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(2, 4), Spread = 70, Direction = Enum.NormalId.Front,
			Size = ns(0, 1.5, 1, 3.5), Color = cs(0, color, 1, ringTint), Transparency = ns(0, 0.5, 1, 1), Rotation = NumberRange.new(-180, 180),
		}, 3)
		state.ringTint = ringTint
		state.glyph = { Atlas.Abyss, 3 }
	end,
	tick = function(p)
		local dur = lerp(2.6, 1.2, p.blend)
		for _, arcComet in ipairs(p.arcComets) do
			arcComet.dur = dur
		end
	end,
}

spec.Infinity = {
	c1 = rgb(60, 240, 220),
	c2 = rgb(255, 215, 110),
	build = function(state)
		local rgb3 = rgb(60, 240, 220)
		local color = rgb(230, 255, 250)
		local rgb4 = rgb(255, 215, 110)
		glow(state, partsOf(state, "InfinityCore"), { t0 = 0, amp = 0.22, f = 0.5, kick = 0.4 })
		glow(state, partsOf(state, "Static", "TealEnergy"), { t0 = 0.05, amp = 0.2, f = 0.5, kick = 0.3 })
		unit(state, partsOf(state, "Rotor"), {
			pivot = Vector3.new(0, 3.4, -12.95),
			axis = Vector3.zAxis,
			w0 = 0.4,
			w1 = 1.4,
			kw = 4,
		})
		state.inf = lemniscate(4.6, Vector3.new(0, 12, -12.4), 64)
		state.infComets = {}
		local count = if SpearVFXKit.Mobile then 4 else 6
		for i = 1, count do
			local infComet = comet(state, if i % 3 == 0 then rgb4 elseif i % 2 == 0 then color else rgb3, 0.5, 0.55, 1)
			fire(infComet, state.inf, 4, true, (i - 1) / count)
			table.insert(state.infComets, infComet)
		end

		local v = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.5, TextureSpeed = 0.5, FaceCamera = true, Segments = 1,
			Width0 = 0.3, Width1 = 0.3,
			Color = cs(0, rgb3, 1, color), Transparency = ns(0, 1, 0.1, 0.3, 0.9, 0.3, 1, 1), Brightness = 2,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v2 * 3.38, 1.25, -12.25),
				Vector3.new(v2 * 3.38, 8.75, -12.25),
				table.clone(v),
				0.3,
				1,
				2.5
			)
			beam(
				state,
				Vector3.new(v2 * 1.5, 0.36, 2.1),
				Vector3.new(v2 * 1.5, 0.36, -15.3),
				table.clone(v),
				0.2,
				1,
				2.5
			)
		end

		state.syncComets = { comet(state, color, 0.4, 0.3, 1), comet(state, color, 0.4, 0.3, 1) }
		em(state, holder(state, "CoreMotes", Vector3.new(0, 12, -12.6), Vector3.new(9, 3, 1)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(0.1, 0.4), Spread = 180,
			Size = ns(0, 0, 0.3, 0.18, 1, 0), Color = cs(0, color, 1, rgb3),
		}, 3, 6, { mid = true })
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(16, 26), Spread = 80, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.55, 1, 0.1), Color = cs(0, color, 1, rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 14)
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(6, 12), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 0.8, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 1, rgb4),
		}, 10)
		state.ringTint = rgb3
		state.glyph = { "rbxassetid://90021332832309", 3 }
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 12, -11.8)
	end,
	hit = function(p)
		for i, syncComet in ipairs(p.syncComets) do
			local sign = if i == 1 then -1 else 1
			fire(syncComet, {
				Vector3.new(0, 3.4, -12.45) + Vector3.new(sign * 2.4, 0, 0.2),
				Vector3.new(sign * 3.38, 4, -12.2),
				Vector3.new(sign * 3.38, 8.75, -12.2),
				Vector3.new(sign * 1.6, 11.2, -12.4),
				Vector3.new(0, 12, -12.4),
			}, 0.55)
		end
	end,
	tick = function(p)
		local dur = lerp(4, 1.6, p.blend)
		for _, infComet in ipairs(p.infComets) do
			infComet.dur = dur
		end
	end,
}

spec.Singularity = {
	c1 = rgb(160, 110, 255),
	c2 = rgb(255, 180, 80),
	build = function(state)
		local rgb3 = rgb(150, 100, 255)
		local color = rgb(255, 180, 80)
		local rgb4 = rgb(255, 245, 225)

		unit(state, partsOf(state, "Accretion"), {
			pivot = Vector3.new(0, 12.6, -13.2),
			axis = Vector3.new(0.139, 0.362, 0.921),
			w0 = 0.9,
			w1 = 2.6,
			kw = 6,
		})
		unit(state, partsOf(state, "RingA"), {
			pivot = Vector3.new(0, 12.6, -13.2),
			axis = Vector3.zAxis,
			w0 = 0.3,
			w1 = 1.1,
			kw = 3,
		})
		unit(state, partsOf(state, "RingB"), {
			pivot = Vector3.new(0, 12.6, -13.2),
			axis = Vector3.new(0.292, 0.8, 0.523),
			w0 = -0.25,
			w1 = -0.9,
			kw = -2,
		})
		unit(state, partsOf(state, "RingC"), {
			pivot = Vector3.new(0, 12.6, -13.2),
			axis = Vector3.new(0.825, 0, -0.565),
			w0 = 0.2,
			w1 = 0.8,
			kw = 2,
		})
		glow(state, partsByMat(state, "Accretion", "Accretion"), { t0 = 0, amp = 0.18, f = 0.7, kick = 0.3 })
		glow(state, partsOf(state, "Static", "VioletGlow"), { t0 = 0.05, amp = 0.25, f = 0.45, kick = 0.35 })
		local holeCenter = holder(state, "HoleCenter", Vector3.new(0, 12.6, -13.2))
		state.lens = SpearVFXKit.billboard(Tex.GlowSoft, nil, 7.5, holeCenter, {
			Color = Color3.new(0, 0, 0),
			Transparency = 0.35,
			Brightness = 1,
			CamOffset = Vector3.new(0, 0, -2.5),
		})
		state.corona = SpearVFXKit.billboard(Atlas.Lunar, 1, 5.4, holeCenter, {
			Color = rgb(220, 190, 255),
			Transparency = 0.45,
			Brightness = 2,
			CamOffset = Vector3.new(0, 0, -0.5),
		})

		local unit2 = Vector3.new(0.139, 0.362, 0.921).Unit
		local unit3 = Vector3.yAxis:Cross(unit2).Unit
		local cframe = L(state, Vector3.new(0, 12.6, -13.2)) * CFrame.fromMatrix(Vector3.zero, unit3, unit2)
		state.swirl = SpearVFXKit.glyph("rbxassetid://135717934880158", nil, 7.2, state.folder, {
			CFrame = cframe,
			Color = color,
			Brightness = 1.8,
			Transparency = 0.45,
			DoubleSided = true,
		})
		state.swirlRot = 0
		local infallShell = holder(state, "InfallShell", Vector3.new(0, 12.6, -13.2), Vector3.new(7, 7, 7))
		local infall = em(state, infallShell, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.9, 1.1), Speed = NumberRange.new(3.2, 3.6), Size = ns(0, 0.25, 1, 0.08),
			Color = cs(0, rgb(200, 170, 255), 0.6, color, 1, rgb4), Transparency = ns(0, 1, 0.3, 0.2, 1, 0.6), Orientation = Enum.ParticleOrientation.VelocityParallel,
			Squash = NumberSequence.new(-1.6),
		}, 7, 18)
		infall.Shape = Enum.ParticleEmitterShape.Sphere
		infall.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		infall.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		state.infall = infall
		local emitter = em(state, infallShell, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(1.4, 1.8), Speed = NumberRange.new(1.8, 2.3), Size = ns(0, 0.3, 1, 0.05),
			Color = cs(0, rgb3, 1, color), Transparency = ns(0, 1, 0.3, 0.3, 1, 0.8),
		}, 4, 9)
		emitter.Shape = Enum.ParticleEmitterShape.Sphere
		emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface

		state.arcs = {}
		for _, vector in ipairs({
			Vector3.new(-3.95, 12.75, -13.2),
			Vector3.new(3.95, 12.75, -13.2),
			Vector3.new(0, 16.8, -13.2),
		}) do
			local b = beam(
				state,
				vector,
				Vector3.new(0, 12.6, -13.2) + (vector - Vector3.new(0, 12.6, -13.2)).Unit * 1.7,
				{
					Texture = Tex.Lightning, TextureMode = Enum.TextureMode.Stretch, Width0 = 0.9, Width1 = 0.5, FaceCamera = true, Segments = 2,
					Color = cs(0, rgb4, 1, rgb3), Transparency = ns(0.1), Brightness = 2,
				},
				1,
				1
			)
			table.insert(state.arcs, b)
		end
		glow(state, partsOf(state, "Pad", "VioletGlow"), { t0 = 0.1, amp = 0.3, f = 0.7, kick = 0.5 })
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(14, 22), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.5, 1, 0.1), Color = cs(0, rgb4, 1, rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 12)
		hitEm(state, {
			Texture = Tex.GlowSoft,
			Lifetime = NumberRange.new(0.15, 0.22),
			Speed = NumberRange.new(0),
			Size = ns(0, 4, 1, 1),
			Color = cs(rgb3),
			Transparency = ns(0, 0.3, 1, 1),
		}, 1)
		state.ringTint = rgb3
		state.glyph = { Atlas.Abyss, 1 }
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 12.6, -11.5)
	end,
	hit = function(p)
		if p.near2 then p.infall:Emit(if SpearVFXKit.Mobile then 10 else 22) end
	end,
	tick = function(state, p, dt)
		state.swirlRot += p * lerp(40, 120, state.blend)
		SpearVFXKit.setGlyph(
			state.swirl,
			math.sin(dt * 2) * 0.03 + 0.98,
			0.5 - 0.15 * state.blend - 0.2 * state.kick,
			state.swirlRot
		)
		state.corona.img.ImageTransparency = 0.5 - 0.15 * state.blend - 0.25 * state.kick + math.sin(dt * 3) * 0.05
		local flag = state.blend > 0.5
		for i, arc in ipairs(state.arcs) do
			local remainder = (dt * 3 + i * 0.37) % 1
			arc.Enabled = flag and remainder < 0.22
			if arc.Enabled then arc.Width0 = 0.6 + math.random() * 0.6 end
		end
	end,
}

spec.Quantum = {
	c1 = rgb(120, 245, 255),
	c2 = rgb(255, 90, 220),
	build = function(state)
		unit(state, partsOf(state, "TesseractOuter"), {
			pivot = Vector3.new(0, 14.6, -13),
			axis = Vector3.new(0.3, 1, 0.2),
			w0 = 0.35,
			w1 = 1.1,
			kw = 3,
		})
		unit(state, partsOf(state, "TesseractInner"), {
			pivot = Vector3.new(0, 14.6, -13),
			axis = Vector3.new(-0.4, 1, -0.3),
			w0 = -0.6,
			w1 = -1.9,
			kw = -5,
		})
		unit(state, partsOf(state, "Rotor"), {
			pivot = Vector3.new(0, 3.4, -12.85),
			axis = Vector3.zAxis,
			w0 = 0.3,
			w1 = 1.3,
			kw = 4,
		})
		for _, v in ipairs(partsOf(state, "Float")) do
			local pivot = state.base:PointToObjectSpace(v.Position)
			if not (math.abs(pivot.X) < 3 and math.abs(pivot.Z) < 3) then
				unit(state, { v }, {
					pivot = pivot, axis = Vector3.new(math.random() - 0.5, 1, math.random() - 0.5), w0 = 0.15
						+ math.random() * 0.25,
					w1 = 0.9, bob = 0.08 + math.random() * 0.1,
					bf = 0.9 + math.random() * 0.8,
					wob = true,
				})
			end
		end

		state.cycle = {}
		for i, fxMat in ipairs({ "PrismCyan", "PrismMagenta", "PrismYellow", "PrismLime" }) do
			for _, v in ipairs(partsOf(state, "Static", fxMat)) do
				table.insert(state.cycle, { p = v, off = i * 0.25 })
			end
		end

		local ff = SpearVFXKit.part(
			"Distortion",
			Vector3.new(4.2, 4.2, 4.2),
			L(state, Vector3.new(0, 14.6, -13)),
			state.folder
		)
		ff.Material = Enum.Material.ForceField
		ff.Color = rgb(180, 240, 255)
		ff.Transparency = 0.25
		state.ff = ff
		state.ffRot = 0

		local v = {
			Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2, TextureSpeed = 0.6, FaceCamera = true, Segments = 8,
			Width0 = 0.25, Width1 = 0.4,
			Color = cs(0, rgb(80, 240, 255), 0.33, rgb(255, 90, 220), 0.66, rgb(255, 230, 80), 1, rgb(140, 255, 120)),
			Transparency = ns(0, 1, 0.12, 0.35, 0.88, 0.35, 1, 1), Brightness = 2, Curve0 = 1.5, Curve1 = -1,
		}
		for _, v2 in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v2 * 4, 11.9, -12.3),
				Vector3.new(0, 14.6, -13) + Vector3.new(v2 * 1.2, -0.6, 0.6),
				table.clone(v),
				0.15,
				1,
				2.4
			)
		end
		em(state, holder(state, "Fragments", Vector3.new(0, 8, -12.6), Vector3.new(10, 12, 2)), {
			Texture = Tex.Hex, Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(0.2, 0.6), Spread = 180,
			Size = ns(0, 0, 0.5, 0.35, 1, 0), Color = cs(
				0, rgb(120, 245, 255), 0.5, rgb(255, 110, 220), 1, rgb(255, 235, 110)
			),
			RotSpeed = NumberRange.new(-90, 90),
		}, 2.5, 6, { mid = true })
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(9, 16), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 3,
			Size = ns(0, 0.6, 1, 0.1), Color = cs(
				0, rgb(90, 240, 255), 0.33, rgb(255, 90, 220), 0.66, rgb(255, 230, 80), 1, rgb(140, 255, 120)
			),
			RotSpeed = NumberRange.new(-300, 300),
		}, 16)
		hitEm(state, {
			Texture = Tex.Hex, Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(2, 5), Spread = 60, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.4, 0.5, 1.2, 1, 0), Color = cs(rgb(200, 250, 255)),
		}, 6)
		state.ringTint = rgb(150, 245, 255)
		state.glyph = { Atlas.Crystal, 0 }
	end,
	tick = function(state, p, _)
		state.hue = (state.hue or 0) + p * lerp(0.06, 0.2, state.blend)
		for _, v in ipairs(state.cycle) do
			v.p.Color = Color3.fromHSV((state.hue + v.off) % 1, 0.62, 1)
		end
		state.ffRot += p * lerp(0.3, 0.9, state.blend)
		state.ff.CFrame = L(state, Vector3.new(0, 14.6, -13)) * CFrame.Angles(state.ffRot * 0.7, state.ffRot, 0)
		state.ff.Transparency = 0.3 - 0.1 * state.blend - 0.15 * state.kick
		if state.flash > 0 then
			state.ring.img.ImageColor3 = Color3.fromHSV((state.hue + (1 - state.flash) * 0.3) % 1, 0.5, 1)
		end
	end,
}

spec.Eternity = {
	c1 = rgb(255, 235, 170),
	c2 = rgb(170, 130, 255),
	build = function(state)
		local rgb3 = rgb(255, 220, 130)
		local color = rgb(170, 130, 255)
		local color2 = rgb(255, 248, 225)

		unit(state, partsOf(state, "CoreRingA"), {
			pivot = Vector3.new(0, 11.2, -13.1),
			axis = Vector3.zAxis,
			w0 = 0.35,
			w1 = 1.2,
			kw = 3,
		})
		unit(state, partsOf(state, "CoreRingB"), {
			pivot = Vector3.new(0, 11.2, -13.1),
			axis = Vector3.new(0.134, 0.434, 0.891),
			w0 = -0.28,
			w1 = -1,
			kw = -2.5,
		})
		unit(state, partsOf(state, "CoreRingC"), {
			pivot = Vector3.new(0, 11.2, -13.1),
			axis = Vector3.new(0.878, 0, 0.479),
			w0 = 0.22,
			w1 = 0.85,
			kw = 2,
		})
		unit(state, partsOf(state, "CoreOrb"), {
			pivot = Vector3.new(0, 11.2, -13.1),
			axis = Vector3.yAxis,
			w0 = 0.2,
			w1 = 0.6,
		})
		unit(state, partsOf(state, "CoreStar"), {
			pivot = Vector3.new(0, 11.2, -11.75),
			axis = Vector3.zAxis,
			w0 = 0.25,
			w1 = 0.9,
			kw = 4,
		})
		unit(state, partsOf(state, "CoreShards"), {
			pivot = Vector3.new(0, 11.2, -13.1),
			axis = Vector3.zAxis,
			w0 = -0.15,
			w1 = -0.55,
			kw = -1.5,
		})
		unit(state, partsOf(state, "GrandRing"), {
			pivot = Vector3.new(0, 10.6, -14.6),
			axis = Vector3.zAxis,
			w0 = 0.05,
			w1 = 0.16,
		})
		for _, v in ipairs(partsOf(state, "Floating")) do
			unit(state, { v }, { bob = 0.16, bf = 0.7 + math.random() * 0.5 })
		end
		glow(state, partsOf(state, "Static", "CosmicGlow"), { t0 = 0.05, amp = 0.2, f = 0.35, kick = 0.3 })
		glow(state, partsOf(state, "CoreStar"), { t0 = 0, amp = 0.12, f = 0.9, kick = 0.2 })
		local coreAura = holder(state, "CoreAura", Vector3.new(0, 11.2, -13.1))
		state.aura = SpearVFXKit.billboard(Tex.GlowSoft, nil, 7, coreAura, {
			Color = rgb(255, 235, 190),
			Transparency = 0.75,
			Brightness = 1.6,
			CamOffset = Vector3.new(0, 0, -1.2),
		})
		state.aura2 = SpearVFXKit.billboard("rbxassetid://76894370218040", nil, 8.5, coreAura, {
			Color = color,
			Transparency = 0.78,
			Brightness = 1.4,
			CamOffset = Vector3.new(0, 0, -1.6),
		})
		em(state, holder(state, "Starlight", Vector3.new(0, 10.5, -12.6), Vector3.new(8.5, 9, 2.5)), {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0),
			Size = ns(0, 0, 0.5, 0.45, 1, 0), Color = cs(0, color2, 1, rgb3),
			ZOffset = 0.5,
		}, 3, 7, { mid = true })
		em(state, holder(state, "Motes", Vector3.new(0, 6, -8), Vector3.new(9, 9, 14)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(0.1, 0.3), Spread = 180,
			Size = ns(0, 0, 0.3, 0.2, 1, 0), Color = cs(0, rgb3, 0.5, color2, 1, color),
			Acceleration = Vector3.new(0, 0.2, 0),
		}, 3, 6, { mid = true })
		em(state, holder(state, "CoreWisps", Vector3.new(0, 11.2, -13.1), Vector3.new(3, 3, 0.5)), {
			Texture = "rbxassetid://100586866963247", Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(0.3, 0.7), Spread = 180,
			Size = ns(0, 1.2, 1, 2.6), Color = cs(0, color2, 0.5, rgb3, 1, color), Transparency = ns(0, 1, 0.3, 0.6, 1, 1), Rotation = NumberRange.new(-180, 180),
			RotSpeed = NumberRange.new(-20, 20),
			ZOffset = -0.5,
		}, 1.2, 3)
		for _, v in ipairs({ -1, 1 }) do
			em(state, holder(state, "WingShimmer", Vector3.new(v * 5.9, 10.6, -13.8), Vector3.new(2.4, 4.4, 0.6)), {
				Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7),
				Speed = NumberRange.new(0), Size = ns(0, 0, 0.4, 0.5, 1, 0), Color = cs(Color3.new(1, 1, 1)),
				ZOffset = 0.4,
			}, 1, 4)
		end
		local function flow(p, rgb)
			return {
				Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = 2.6, TextureSpeed = 0.35, FaceCamera = true,
				Segments = 1, Width0 = 0.28, Width1 = 0.28,
				Color = cs(0, p, 1, rgb), Transparency = ns(0, 1, 0.1, 0.3, 0.9, 0.3, 1, 1),
				Brightness = 2,
			}
		end

		for _, v in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v * 1.5, 0.36, 2.2),
				Vector3.new(v * 1.5, 0.36, -15),
				flow(rgb3, color2),
				0.3,
				1,
				2.2
			)
			beam(
				state,
				Vector3.new(v * 1.75, 0.37, 2.2),
				Vector3.new(v * 1.75, 0.37, -15),
				flow(color, rgb(210, 190, 255)),
				0.2,
				0.9,
				1.8
			)
			beam(
				state,
				Vector3.new(v * 3.7, 1, -11.65),
				Vector3.new(v * 3.7, 9.6, -11.65),
				flow(color2, rgb3),
				0,
				1,
				2.2
			)
		end

		beam(state, Vector3.new(0, 16.8, -13), Vector3.new(0, 12.6, -12.4), {
			Texture = Tex.BeamSoft, Width0 = 0.6, Width1 = 1.6, FaceCamera = true, Segments = 1,
			Color = cs(color2), Transparency = ns(0, 0.3, 1, 0.8), Brightness = 1.6,
		}, 0, 0.8)
		state.syncComets = { comet(state, color2, 0.45, 0.35, 1.1), comet(state, color2, 0.45, 0.35, 1.1) }
		state.violetRing = true
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.75), Speed = NumberRange.new(7, 14), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 1, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 0.5, rgb3, 1, color), RotSpeed = NumberRange.new(-150, 150),
		}, 16)
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(16, 26), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.55, 1, 0.1), Color = cs(0, color2, 1, rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 12)
		hitEm(state, {
			Texture = Tex.GlowSoft,
			Lifetime = NumberRange.new(0.16, 0.24),
			Speed = NumberRange.new(0),
			Size = ns(0, 3.8, 1, 5.2),
			Color = cs(rgb(255, 235, 180)),
			Transparency = ns(0, 0.35, 1, 1),
		}, 1)
		state.ringTint = rgb3
		state.glyph = { Atlas.Lunar, 0 }
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 11.2, -11.4)
	end,
	hit = function(p)
		for i, syncComet in ipairs(p.syncComets) do
			local sign = if i == 1 then -1 else 1
			fire(syncComet, {
				Vector3.new(0, 3.4, -12.45) + Vector3.new(sign * 2.4, 0, 0.3),
				Vector3.new(sign * 3.7, 2.5, -11.6),
				Vector3.new(sign * 3.7, 9.6, -11.6),
				Vector3.new(sign * 1.8, 11.2, -12.2),
				Vector3.new(0, 11.2, -12),
			}, 0.6)
		end
	end,
	tick = function(data, _, dt)
		data.aura.img.ImageTransparency = 0.76 - math.sin(dt * 1.1) * 0.1 - 0.12 * data.blend - 0.25 * data.kick
		data.aura2.img.ImageTransparency = 0.8 - math.sin(dt * 0.7 + 1) * 0.06 - 0.08 * data.blend
		data.aura2.img.Rotation = dt * 6 % 360
	end,
}

local function perfK()
	local localPlayer = game:GetService("Players").LocalPlayer
	if not localPlayer then return 1 end
	local success, result = pcall(function()
		return require(game:GetService("ReplicatedStorage").Shared.GraphicsTier)
	end)
	if success and result then return result.Get().machineK end
	return if localPlayer:GetAttribute("PerformanceMode") == true then 0.35 else 1
end
local function emitN(object, p: number)
	if object then
		pcall(function()
			object:Emit(math.max(1, math.floor(p * SpearVFXKit.RateScale * perfK() + 0.5)))
		end)
	end
end
local function clusterUnits(state, p: string, p2)
	local valuesByKey = {}
	for _, instance in ipairs(partsOf(state, p)) do
		local fxGroup = instance:GetAttribute("FxGroup")
		valuesByKey[fxGroup] = valuesByKey[fxGroup] or {}
		table.insert(valuesByKey[fxGroup], instance)
	end
	for _, parts in pairs(valuesByKey) do
		local clone = table.clone(p2)
		clone.bf = (p2.bf or 1) + math.random() * 0.5
		unit(state, parts, clone)
	end
end
local function ribbon(color, width: number, textureLength: number?)
	return {
		Texture = Tex.RibbonEnergy, TextureMode = Enum.TextureMode.Wrap, TextureLength = textureLength or 2.6, TextureSpeed = 0.35, FaceCamera = true,
		Segments = 1,
		Width0 = width, Width1 = width, Color = color, Transparency = ns(0, 1, 0.1, 0.3, 0.9, 0.3, 1, 1),
		Brightness = 2,
	}
end

local color = cs(
	0,
	rgb(255, 61, 110),
	0.17,
	rgb(255, 154, 61),
	0.33,
	rgb(255, 232, 77),
	0.5,
	rgb(77, 255, 138),
	0.67,
	rgb(61, 232, 255),
	0.83,
	rgb(90, 120, 255),
	1,
	rgb(195, 90, 255)
)

spec.Andromeda = {
	c1 = rgb(89, 166, 255),
	c2 = rgb(255, 240, 200),
	build = function(state)
		local color = rgb(89, 166, 255)
		local rgb3 = rgb(208, 123, 255)
		local rgb4 = rgb(255, 214, 120)
		local color2 = rgb(245, 248, 255)

		state.G = Vector3.new(0, 12.2, -14.6)

		state.spiral = SpearVFXKit.glyph("rbxassetid://135717934880158", nil, 11.4, state.folder, {
			CFrame = L(state, Vector3.new(0, 12.2, -14.85)) * CFrame.Angles(math.rad(90), 0, 0),
			Color = color, Brightness = 1.5, Transparency = 0.62, DoubleSided = true,
		})
		local vparts = partsOf(state, "Galaxy")
		table.insert(vparts, state.spiral.part)
		unit(state, vparts, {
			pivot = Vector3.new(0, 12.2, -14.6),
			axis = Vector3.zAxis,
			w0 = 0.12,
			w1 = 0.42,
			kw = 1.4,
		})
		unit(state, partsOf(state, "OrreryL"), {
			pivot = Vector3.new(-4.5, 14.4, -13),
			axis = Vector3.yAxis,
			w0 = 0.55,
			w1 = 1.6,
			kw = 3,
		})
		unit(state, partsOf(state, "OrreryR"), {
			pivot = Vector3.new(4.5, 14.4, -13),
			axis = Vector3.yAxis,
			w0 = -0.55,
			w1 = -1.6,
			kw = -3,
		})
		glow(state, partsOf(state, "Galaxy", "GalaxyCore"), { t0 = 0, amp = 0.12, f = 0.8, kick = 0.3 })
		glow(state, partsOf(state, "Galaxy", "NebulaBlue"), { t0 = 0, amp = 0.18, f = 0.35, kick = 0.3 })
		glow(state, partsOf(state, "Static", "Starlight"), { t0 = 0, amp = 0.4, f = 1.4, flick = true, kick = 0.2 })
		glow(state, partsOf(state, "Static", "NebulaBlue"), { t0 = 0.05, amp = 0.2, f = 0.4, kick = 0.3 })
		local galaxyCore = holder(state, "GalaxyCore", Vector3.new(0, 12.2, -14))
		state.aura = SpearVFXKit.billboard(Tex.GlowSoft, nil, 6, galaxyCore, {
			Color = rgb(255, 236, 200),
			Transparency = 0.72,
			Brightness = 1.8,
			CamOffset = Vector3.new(0, 0, -0.6),
		})
		state.aura2 = SpearVFXKit.billboard("rbxassetid://76894370218040", nil, 10.5, galaxyCore, {
			Color = color,
			Transparency = 0.8,
			Brightness = 1.4,
			CamOffset = Vector3.new(0, 0, -1.4),
		})

		em(state, holder(state, "Starfield", Vector3.new(0, 12.2, -14.6), Vector3.new(11.5, 11.5, 1)), {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(0),
			Size = ns(0, 0, 0.5, 0.42, 1, 0), Color = cs(0, color2, 0.6, color, 1, rgb3), ZOffset = 0.6, RotSpeed = NumberRange.new(-60, 60),
		}, 3, 8, { mid = true })
		em(state, holder(state, "Nebula", Vector3.new(0, 12.2, -14.6), Vector3.new(10, 10, 1.5)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(2.6, 3.8), Speed = NumberRange.new(0.1, 0.35), Spread = 180,
			Size = ns(0, 0, 0.4, 1.1, 1, 0), Color = cs(0, color, 0.5, rgb3, 1, color2), Transparency = ns(0, 1, 0.4, 0.55, 1, 1),
		}, 1.2, 3)
		for _, v in ipairs({ -1, 1 }) do
			em(state, holder(state, "OrrerySpark", Vector3.new(v * 4.5, 14.6, -13), Vector3.new(2.6, 0.6, 2.6)), {
				Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.7),
				Speed = NumberRange.new(0), Size = ns(0, 0, 0.5, 0.32, 1, 0), Color = cs(0, color2, 1, rgb4),
			}, 0.8, 2.5)
		end
		for _, v in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v * 1.55, 0.36, 2.2),
				Vector3.new(v * 1.55, 0.36, -15),
				ribbon(cs(0, color, 1, color2), 0.26),
				0.25,
				1,
				2.2
			)
			beam(
				state,
				Vector3.new(v * 4.5, 1.2, -11.95),
				Vector3.new(v * 4.5, 12, -12.32),
				ribbon(cs(0, color2, 1, color), 0.22),
				0,
				1,
				2.4
			)
		end

		state.syncComets = { comet(state, color2, 0.45, 0.35, 1.1), comet(state, color, 0.45, 0.35, 1.1) }
		state.burst = SpearVFXKit.emitter(holder(state, "CoreBurst", Vector3.new(0, 12.2, -13.900001)), {
			Rate = 0, Texture = Tex.Star4, Lifetime = NumberRange.new(0.5, 0.9),
			Speed = NumberRange.new(5, 10), Spread = 180, Drag = 3, Size = ns(0, 0.75, 1, 0), Color = cs(0, color2, 0.5, color, 1, rgb3), RotSpeed = NumberRange.new(-180, 180),
		})
		hitEm(state, {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.4, 0.75), Speed = NumberRange.new(7, 14), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 4,
			Size = ns(0, 1, 1, 0), Color = cs(0, color2, 0.5, color, 1, rgb3), RotSpeed = NumberRange.new(-150, 150),
		}, 14)
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(16, 26), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.55, 1, 0.1), Color = cs(0, color2, 1, color), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 10)
		hitEm(state, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.16, 0.24), Speed = NumberRange.new(0), Size = ns(0, 3.8, 1, 5.2), Color = cs(rgb(190, 215, 255)),
			Transparency = ns(0, 0.35, 1, 1),
		}, 1)
		state.ringTint = color
		state.violetRing = true
		state.lightCol = color
		state.lightAt = Vector3.new(0, 12.2, -13.200001)
	end,
	hit = function(state)
		for i, syncComet in ipairs(state.syncComets) do
			local sign = if i == 1 then -1 else 1
			fire(syncComet, {
				Vector3.new(0, 3.4, -12.45) + Vector3.new(sign * 2.4, 0, 0.3), Vector3.new(sign * 4.5, 2, -11.85), Vector3.new(sign * 4.5, 11.6, -12.2),
				Vector3.new(sign * 2.2, 12.6, -14),
				state.G + Vector3.new(0, 0, 0.6),
			}, 0.6)
		end
		task.delay(0.55, function()
			if not state.near2 then return end
			state.coreFlash = 1
			emitN(state.burst, if SpearVFXKit.Mobile then 8 else 14)
		end)
	end,
	tick = function(state, p, dt)
		state.coreFlash = math.max(0, (state.coreFlash or 0) - p * 2.4)
		state.aura.img.ImageTransparency = 0.74 - math.sin(dt * 1.1) * 0.08 - 0.12 * state.blend - 0.4 * state.coreFlash
		state.aura2.img.ImageTransparency = 0.82
			- math.sin(dt * 0.7 + 1) * 0.06
			- 0.1 * state.blend
			- 0.15 * state.coreFlash
		state.aura2.img.Rotation = dt * 5 % 360
		SpearVFXKit.setGlyph(
			state.spiral,
			1 + 0.05 * state.coreFlash,
			0.64 - 0.14 * state.blend - 0.22 * state.coreFlash
		)
	end,
}

spec.Omniverse = {
	c1 = rgb(255, 255, 255),
	c2 = rgb(195, 90, 255),
	build = function(state)
		local rgb3 = rgb(255, 250, 240)
		local color2 = rgb(255, 227, 163)
		local color3 = rgb(195, 90, 255)

		state.C = Vector3.new(0, 13.6, -13)
		unit(state, partsOf(state, "Crystal"), {
			pivot = Vector3.new(0, 13.6, -13),
			axis = Vector3.yAxis,
			w0 = 0.4,
			w1 = 1.3,
			kw = 4,
		})
		unit(state, partsOf(state, "CrystalCore"), {
			pivot = Vector3.new(0, 13.6, -13),
			axis = Vector3.zAxis,
			w0 = 0.7,
			w1 = 2,
			kw = 4,
		})
		unit(state, partsOf(state, "RingA"), {
			pivot = Vector3.new(0, 13.6, -13),
			axis = Vector3.yAxis,
			w0 = 0.45,
			w1 = 1.4,
			kw = 3.5,
		})
		unit(state, partsOf(state, "RingB"), {
			pivot = Vector3.new(0, 13.6, -13),
			axis = Vector3.xAxis,
			w0 = -0.35,
			w1 = -1.1,
			kw = -3,
		})
		unit(state, partsOf(state, "RingC"), {
			pivot = Vector3.new(0, 13.6, -13),
			axis = Vector3.new(0.853, 0, 0.523),
			w0 = 0.6,
			w1 = 1.9,
			kw = 4,
		})

		state.runes = SpearVFXKit.glyph(Tex.Runes4, nil, 7.4, state.folder, {
			CFrame = L(state, Vector3.new(0, 13.6, -14.48)) * CFrame.Angles(math.rad(90), 0, 0),
			Color = color2, Brightness = 1.8, Transparency = 0.5, DoubleSided = true,
		})
		local vparts = partsOf(state, "Mandala")
		table.insert(vparts, state.runes.part)
		unit(state, vparts, {
			pivot = Vector3.new(0, 13.6, -14.9),
			axis = Vector3.zAxis,
			w0 = 0.05,
			w1 = 0.2,
			kw = 0.6,
		})
		unit(state, partsOf(state, "PrismHalo"), {
			pivot = Vector3.new(0, 13.6, -14.9),
			axis = Vector3.zAxis,
			w0 = -0.1,
			w1 = -0.38,
			kw = -1.5,
		})
		unit(state, partsOf(state, "Crown"), {
			pivot = Vector3.new(0, 22.3, -14.5),
			axis = Vector3.yAxis,
			w0 = 0.3,
			w1 = 0.9,
			bob = 0.25,
			bf = 0.7,
		})
		clusterUnits(state, "Floating", { bob = 0.2, bf = 0.7 })
		glow(state, partsOf(state, "Crystal"), { t0 = 0, amp = 0.1, f = 0.9, kick = 0.3 })
		glow(state, partsOf(state, "Static", "GenesisLight"), { t0 = 0, amp = 0.15, f = 0.6, kick = 0.3 })

		state.cycle = {}
		for i, fxMat in ipairs({
			"PrismRed", "PrismOrange", "PrismYellow", "PrismGreen", "PrismCyan", "PrismBlue", "PrismViolet",
		}) do
			for _, v in ipairs({ "Static", "Pad", "PrismHalo" }) do
				for _, v2 in ipairs(partsOf(state, v, fxMat)) do
					table.insert(state.cycle, { p = v2, off = (i - 1) / 7 })
				end
			end
		end
		state.hue = 0
		local crystalAura = holder(state, "CrystalAura", Vector3.new(0, 13.6, -13))
		state.aura = SpearVFXKit.billboard(Tex.GlowSoft, nil, 7, crystalAura, {
			Color = rgb3,
			Transparency = 0.7,
			Brightness = 2,
			CamOffset = Vector3.new(0, 0, -1.4),
		})
		state.aura2 = SpearVFXKit.billboard("rbxassetid://76894370218040", nil, 11, crystalAura, {
			Color = color3,
			Transparency = 0.8,
			Brightness = 1.5,
			CamOffset = Vector3.new(0, 0, -2.2),
		})

		em(state, holder(state, "PrismSparkles", Vector3.new(0, 13.6, -14.9), Vector3.new(14, 14, 1)), {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0),
			Size = ns(0, 0, 0.5, 0.5, 1, 0), Color = color, ZOffset = 0.6, RotSpeed = NumberRange.new(-60, 60),
		}, 3.5, 9, { mid = true })
		em(state, holder(state, "Motes", Vector3.new(0, 6, -8), Vector3.new(9, 9, 14)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(0.1, 0.3), Spread = 180,
			Size = ns(0, 0, 0.3, 0.22, 1, 0), Color = color,
			Acceleration = Vector3.new(0, 0.25, 0),
		}, 2.5, 6, { mid = true })
		for _, v in ipairs({ -1, 1 }) do
			beam(
				state,
				Vector3.new(v * 1.55, 0.34, 2.2),
				Vector3.new(v * 1.55, 0.34, -15),
				ribbon(color, 0.24),
				0.25,
				1,
				2.4
			)
			local ribbon2 = ribbon(color, 0.32, 2)
			ribbon2.Segments = 8
			ribbon2.Curve0 = v * 1.6
			ribbon2.Curve1 = -v * 0.8
			ribbon2.Width1 = 0.5
			beam(
				state,
				Vector3.new(v * 3.1, 18, -13),
				Vector3.new(0, 13.6, -13) + Vector3.new(v * 1.1, 0.9, 0.3),
				ribbon2,
				0.15,
				1,
				2.6
			)
		end

		state.syncComets = { comet(state, rgb(61, 232, 255), 0.45, 0.35, 1.1), comet(state, color3, 0.45, 0.35, 1.1) }
		local crystalBurst = holder(state, "CrystalBurst", Vector3.new(0, 13.6, -12.4))
		state.shock = SpearVFXKit.emitter(crystalBurst, {
			Rate = 0, Texture = Tex.Ring, Lifetime = NumberRange.new(0.45, 0.45), Speed = NumberRange.new(0), Size = ns(0, 1, 1, 11),
			Color = cs(rgb3), Transparency = ns(0, 0.15, 1, 1), LightEmission = 1, ZOffset = 1, Orientation = Enum.ParticleOrientation.FacingCamera,
		})
		state.shards = SpearVFXKit.emitter(crystalBurst, {
			Rate = 0, Texture = Tex.Shard, Lifetime = NumberRange.new(0.5, 0.85), Speed = NumberRange.new(6, 12), Spread = 180, Drag = 3,
			Size = ns(0, 0.6, 1, 0), Color = color, RotSpeed = NumberRange.new(-300, 300),
		})
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(9, 16), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 3,
			Size = ns(0, 0.65, 1, 0.1), Color = color, RotSpeed = NumberRange.new(-300, 300),
		}, 18)
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(18, 28), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.6, 1, 0.1), Color = cs(rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 14)
		hitEm(state, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.16, 0.26), Speed = NumberRange.new(0), Size = ns(0, 4.4, 1, 6), Color = cs(rgb(255, 250, 240)),
			Transparency = ns(0, 0.3, 1, 1),
		}, 1)
		state.ringTint = rgb3
		state.violetRing = true
		state.lightCol = rgb3
		state.lightAt = Vector3.new(0, 13.6, -11.4)
	end,
	hit = function(state)
		for i, syncComet in ipairs(state.syncComets) do
			local sign = if i == 1 then -1 else 1
			fire(syncComet, {
				Vector3.new(0, 3.4, -12.45) + Vector3.new(sign * 2.4, 0, 0.3), Vector3.new(sign * 4.4, 4, -12.3), Vector3.new(sign * 4, 11, -12.3),
				Vector3.new(sign * 3.2, 17.4, -12.6),
				state.C + Vector3.new(sign * 0.6, 0.6, 0.6),
			}, 0.65)
		end
		task.delay(0.6, function()
			if not state.near2 then return end
			state.crystalFlash = 1
			emitN(state.shock, 1)
			emitN(state.shards, if SpearVFXKit.Mobile then 8 else 14)
		end)
	end,
	tick = function(state, p, dt)
		state.crystalFlash = math.max(0, (state.crystalFlash or 0) - p * 2.2)
		state.hue = (state.hue + p * (0.05 + 0.15 * state.blend + 0.3 * state.crystalFlash)) % 1
		for _, v in ipairs(state.cycle) do
			v.p.Color = Color3.fromHSV((state.hue + v.off) % 1, 0.72, 1)
		end
		state.aura.img.ImageTransparency = 0.72
			- math.sin(dt * 1.3) * 0.08
			- 0.12 * state.blend
			- 0.45 * state.crystalFlash
		state.aura2.img.ImageTransparency = 0.82
			- math.sin(dt * 0.8) * 0.06
			- 0.1 * state.blend
			- 0.2 * state.crystalFlash
		state.aura2.img.ImageColor3 = Color3.fromHSV((state.hue + 0.5) % 1, 0.55, 1)
		state.aura2.img.Rotation = dt * 6 % 360
		SpearVFXKit.setGlyph(
			state.runes,
			1 + 0.04 * state.crystalFlash,
			0.55 - 0.15 * state.blend - 0.25 * state.crystalFlash
		)
		if state.flash > 0 then
			state.ring.img.ImageColor3 = Color3.fromHSV((state.hue + (1 - state.flash) * 0.6) % 1, 0.45, 1)
		end
	end,
}

spec.Riftbreaker = {
	c1 = rgb(255, 255, 255),
	c2 = rgb(255, 54, 96),
	build = function(state)
		local rgb3 = rgb(255, 255, 255)
		local color = rgb(255, 54, 96)
		local color2 = rgb(95, 244, 255)
		local color3 = cs(0, color, 0.5, rgb3, 1, color2)

		state.C = Vector3.new(0, 13.4, -13)
		local list = { 0.2, -0.16, 0.12, -0.09, 0.06 }
		for i = 1, 5 do
			unit(state, partsOf(state, "Frame" .. i), {
				pivot = Vector3.new(0, 13.4, -((i - 1) * 0.6 + 13.25)), axis = Vector3.zAxis,
				w0 = list[i], w1 = list[i] * 3.2, kw = list[i] * 12,
			})
		end
		unit(state, partsOf(state, "Crown"), {
			pivot = Vector3.new(0, 24.6, -14.6),
			axis = Vector3.zAxis,
			w0 = 0.25,
			w1 = 0.8,
			bob = 0.25,
			bf = 0.6,
		})
		clusterUnits(state, "Floating", { bob = 0.22, bf = 0.75 })
		glow(state, partsOf(state, "Static", "RiftCore"), { t0 = 0, amp = 0.15, f = 2.2, flick = true, kick = 0.35 })
		glow(state, partsOf(state, "Crown", "RiftCore"), { t0 = 0, amp = 0.12, f = 0.9, kick = 0.3 })
		local riftAura = holder(state, "RiftAura", Vector3.new(0, 13.4, -13))
		state.aura = SpearVFXKit.billboard(Tex.GlowSoft, nil, 7, riftAura, {
			Color = rgb3,
			Transparency = 0.7,
			Brightness = 2,
			CamOffset = Vector3.new(0, 0, -1.4),
		})
		state.aura2 = SpearVFXKit.billboard("rbxassetid://76894370218040", nil, 12, riftAura, {
			Color = color,
			Transparency = 0.8,
			Brightness = 1.5,
			CamOffset = Vector3.new(0, 0, -2.2),
		})

		state.crownAura = SpearVFXKit.billboard(
			Tex.GlowSoft,
			nil,
			5,
			holder(state, "CrownAura", Vector3.new(0, 24.6, -14.6)),
			{ Color = rgb3, Transparency = 0.75, Brightness = 1.6 }
		)

		em(state, holder(state, "RiftSparkles", Vector3.new(0, 13.4, -14.2), Vector3.new(12, 14, 1)), {
			Texture = Tex.Star4, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0),
			Size = ns(0, 0, 0.5, 0.5, 1, 0), Color = color3, ZOffset = 0.6, RotSpeed = NumberRange.new(-60, 60),
		}, 3.5, 9, { mid = true })
		em(state, holder(state, "Motes", Vector3.new(0, 6, -8), Vector3.new(9, 9, 14)), {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(0.1, 0.3), Spread = 180,
			Size = ns(0, 0, 0.3, 0.22, 1, 0), Color = color3,
			Acceleration = Vector3.new(0, 0.25, 0),
		}, 2.5, 6, { mid = true })
		for _, v in ipairs({ -1, 1 }) do
			local color4 = if v < 0 then color else color2
			beam(
				state,
				Vector3.new(v * 1.55, 0.34, 2.2),
				Vector3.new(v * 1.55, 0.34, -15),
				ribbon(cs(color4), 0.24),
				0.25,
				1,
				2.4
			)
			local ribbon2 = ribbon(cs(0, color4, 1, rgb3), 0.32, 2)
			ribbon2.Segments = 8
			ribbon2.Curve0 = v * 1.6
			ribbon2.Curve1 = -v * 0.8
			ribbon2.Width1 = 0.5
			beam(
				state,
				Vector3.new(v * 4.3, 15.4, -13),
				Vector3.new(0, 13.4, -13) + Vector3.new(v * 1, 0.8, 0.3),
				ribbon2,
				0.15,
				1,
				2.6
			)
		end

		state.syncComets = { comet(state, color, 0.45, 0.35, 1.1), comet(state, color2, 0.45, 0.35, 1.1) }
		local riftBurst = holder(state, "RiftBurst", Vector3.new(0, 13.4, -12.4))
		state.shock = SpearVFXKit.emitter(riftBurst, {
			Rate = 0, Texture = Tex.Ring, Lifetime = NumberRange.new(0.45, 0.45), Speed = NumberRange.new(0), Size = ns(0, 1, 1, 12),
			Color = cs(rgb3), Transparency = ns(0, 0.15, 1, 1), LightEmission = 1, ZOffset = 1, Orientation = Enum.ParticleOrientation.FacingCamera,
		})
		state.shards = SpearVFXKit.emitter(riftBurst, {
			Rate = 0, Texture = Tex.Shard, Lifetime = NumberRange.new(0.5, 0.85), Speed = NumberRange.new(6, 12), Spread = 180, Drag = 3,
			Size = ns(0, 0.6, 1, 0), Color = color3, RotSpeed = NumberRange.new(-300, 300),
		})
		hitEm(state, {
			Texture = Tex.Shard, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(9, 16), Spread = 80, Direction = Enum.NormalId.Front,
			Drag = 3,
			Size = ns(0, 0.65, 1, 0.1), Color = color3, RotSpeed = NumberRange.new(-300, 300),
		}, 18)
		hitEm(state, {
			Texture = Tex.Streak, Lifetime = NumberRange.new(0.2, 0.32), Speed = NumberRange.new(18, 28), Spread = 85, Direction = Enum.NormalId.Front,
			Size = ns(0, 0.6, 1, 0.1), Color = cs(rgb3), Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-2),
		}, 14)
		hitEm(state, {
			Texture = Tex.GlowSoft, Lifetime = NumberRange.new(0.16, 0.26), Speed = NumberRange.new(0), Size = ns(0, 4.4, 1, 6), Color = cs(rgb(255, 235, 240)),
			Transparency = ns(0, 0.3, 1, 1),
		}, 1)
		state.ringTint = rgb3
		state.lightCol, state.lightAt = rgb(255, 225, 235), Vector3.new(0, 13.4, -11.4)
	end,
	hit = function(state)
		for i, syncComet in ipairs(state.syncComets) do
			local sign = if i == 1 then -1 else 1
			fire(syncComet, {
				Vector3.new(0, 3.4, -12.45) + Vector3.new(sign * 2.4, 0, 0.3), Vector3.new(sign * 4.3, 4, -12.3), Vector3.new(sign * 4.3, 11, -12.4),
				Vector3.new(sign * 3.6, 15.6, -12.8),
				state.C + Vector3.new(sign * 0.6, 0.6, 0.6),
			}, 0.65)
		end
		task.delay(0.6, function()
			if not state.near2 then return end
			state.riftFlash = 1
			emitN(state.shock, 1)
			emitN(state.shards, if SpearVFXKit.Mobile then 8 else 14)
		end)
	end,
	tick = function(state, p, dt)
		state.riftFlash = math.max(0, (state.riftFlash or 0) - p * 2.2)
		state.aura.img.ImageTransparency = 0.72
			- math.sin(dt * 1.3) * 0.08
			- 0.12 * state.blend
			- 0.45 * state.riftFlash
		state.aura2.img.ImageTransparency = 0.8 - math.sin(dt * 0.8) * 0.06 - 0.1 * state.blend - 0.2 * state.riftFlash

		state.aura2.img.ImageColor3 = rgb(255, 54, 96):Lerp(rgb(95, 244, 255), math.sin(dt * 0.7) * 0.5 + 0.5)
		state.aura2.img.Rotation = dt * 6 % 360
		state.crownAura.img.ImageTransparency = 0.76 - math.sin(dt * 1.1) * 0.08 - 0.2 * state.riftFlash
	end,
}

MachineTierFx.Spec = spec

function MachineTierFx.Attach(station)
	MachineTierFx.Detach(station)
	local tier = station:GetAttribute("Tier")
	local recipe = spec[tier]
	local root = station:FindFirstChild("Root")
	local visual = station:FindFirstChild("Visual")
	if not recipe or not root then return end
	local cframe = root.CFrame
	local state = {
		station = station, recipe = recipe, base = cframe, bag = SpearVFXKit.bag(), ems = {}, beams = {}, units = {},
		glows = {}, comets = {}, hitEms = {},
		vparts = {}, near = true, near2 = true, lod = 2, active = false, blend = 0, target = 0, kick = 0, flash = 0, t = 0, demoT = 0,
	}
	if visual then
		for _, part in ipairs(visual:GetDescendants()) do
			if part:IsA("BasePart") and part:GetAttribute("FxGroup") then
				table.insert(state.vparts, part)
			end
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "TierFx_" .. tostring(station:GetAttribute("OwnerUserId") or station.Name)
	state.folder = state.bag:add(folder)
	state.hub = SpearVFXKit.part("Hub", Vector3.new(0.2, 0.2, 0.2), cframe, folder)
	state.hitHolder = SpearVFXKit.part(
		"HitFx",
		Vector3.new(0.3, 0.3, 0.3),
		cframe * CFrame.new(Vector3.new(0, 3.4, -12.45)),
		folder
	)
	local success, result = pcall(recipe.build, state)
	if not success then warn("[MachineTierFx]", tier, result) end

	local glyph = state.glyph
	state.ring = SpearVFXKit.glyph(
		if glyph then glyph[1] else Tex.Ring,
		if glyph then glyph[2] else nil,
		6.5,
		folder,
		{
			CFrame = cframe * CFrame.new(Vector3.new(0, 3.4, -12.099999)) * CFrame.Angles(math.rad(90), 0, 0),
			Color = state.ringTint or recipe.c1,
			Brightness = 2,
			DoubleSided = true,
			Transparency = 1,
		}
	)
	if state.violetRing then
		state.ring2 = SpearVFXKit.glyph(Tex.Ring, nil, 7.5, folder, {
			CFrame = cframe * CFrame.new(Vector3.new(0, 3.4, -12.05)) * CFrame.Angles(math.rad(90), 0, 0),
			Color = rgb(170, 130, 255),
			Brightness = 2,
			DoubleSided = true,
			Transparency = 1,
		})
	end

	if state.lightCol and not SpearVFXKit.Mobile then
		local part = SpearVFXKit.part("FxLight", Vector3.new(0.2, 0.2, 0.2), cframe * CFrame.new(state.lightAt), folder)
		state.light = SpearVFXKit.light(part, state.lightCol, 14, 0)
	end
	folder.Parent = container()
	state.bag:add(
		station:GetAttributeChangedSignal("Active")
			:Connect(function()
				MachineTierFx.SetActive(station, station:GetAttribute("Active") == true)
			end)
	)
	state.bag:add(station.Destroying:Connect(function() MachineTierFx.Detach(station) end))

	state.bag:add(function()
		for _, unit2 in ipairs(state.units) do
			for i, part in ipairs(unit2.parts) do
				if part.Parent then part.CFrame = state.base * unit2.rel[i] end
			end
		end
		for _, glow2 in ipairs(state.glows) do
			if glow2.p.Parent then glow2.p.Transparency = glow2.t0 end
		end
	end)
	statesByStation[station] = state
	MachineTierFx.SetActive(station, station:GetAttribute("Active") == true)
end

function MachineTierFx.Detach(station)
	local state = statesByStation[station]
	if not state then return end
	statesByStation[station] = nil
	state.bag:destroy()
end

function MachineTierFx.SetActive(station, active: boolean)
	local state = statesByStation[station]
	if not state then return end
	state.active = active
	state.target = if active then 1 else 0
end

local parts = {}
local list = {}
local elapsed = 0

local LocalPlayer = game:GetService("Players").LocalPlayer
if LocalPlayer then
	LocalPlayer:GetAttributeChangedSignal("PerformanceMode"):Connect(function()
		for _, state in pairs(statesByStation) do
			state.started = false
		end
	end)
	LocalPlayer:GetAttributeChangedSignal("GfxTierTest"):Connect(function()
		for _, state in pairs(statesByStation) do
			state.started = false
		end
	end)
end

local function applyRates(state)
	local v = if state.lod == 2 then 1 else 0.35
	for _, em2 in ipairs(state.ems) do
		local v2 = if state.lod == 2 or em2.mid then lerp(em2.idle, em2.active, state.blend) * v else 0
		local rate = v2 * (SpearVFXKit.RateScale * perfK())
		em2.e.Rate = rate
		em2.e.Enabled = rate > 0.01
	end
	for _, beam2 in ipairs(state.beams) do
		local v2 = if state.lod == 2 then lerp(beam2.ia, beam2.aa, state.blend) else 0
		if math.abs(v2 - beam2.k) > 0.03 then
			beam2.k = v2
			if v2 <= 0.01 then
				beam2.b.Enabled = false
			else
				beam2.b.Enabled = true
				local numberSequenceKeypoints = {}
				for _, keypoint in ipairs(beam2.base.Keypoints) do
					table.insert(
						numberSequenceKeypoints,
						NumberSequenceKeypoint.new(keypoint.Time, 1 - (1 - keypoint.Value) * v2)
					)
				end
				beam2.b.Transparency = NumberSequence.new(numberSequenceKeypoints)
			end
		end
		beam2.b.TextureSpeed = lerp(beam2.s0, beam2.s1, state.blend)
	end
end

RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.1)
	elapsed += dt
	local currentCamera = workspace.CurrentCamera
	local position = currentCamera and currentCamera.CFrame.Position or Vector3.zero
	local flag = elapsed > 0.5
	if flag then elapsed = 0 end
	table.clear(parts)
	table.clear(list)
	for instance, state in pairs(statesByStation) do
		local renderStepped = false
		if flag then
			local distance = (state.base.Position - position).Magnitude
			local lod = if distance < maxDistance then 2 elseif distance < maxDistance2 then 1 else 0
			if lod ~= state.lod then
				state.lod = lod
				state.near = lod > 0
				state.near2 = lod == 2
				state.folder.Parent = if lod > 0 then container() else nil
				renderStepped = true
			end
		end
		if state.near then
			state.t += dt
			local t = state.t

			local blend = state.blend
			if state.blend ~= state.target then
				local v = dt / 0.6
				if state.target > state.blend then
					state.blend = math.min(state.target, state.blend + v)
				else
					state.blend = math.max(state.target, state.blend - v)
				end
			end
			if renderStepped or state.blend ~= blend or not state.started then
				state.started = true
				applyRates(state)
			end
			state.kick = math.max(0, state.kick - dt * 3.2)

			if state.active and instance:GetAttribute("FxDemo") == true then
				state.demoT += dt
				if state.demoT >= 0.78 then
					state.demoT -= 0.78
					local product = state.base
						* (
							Vector3.new(0, 3.4, -12.45)
							+ Vector3.new((math.random() - 0.5) * 0.8, (math.random() - 0.5) * 0.8, 0.1)
						)
					local direction = (
						state.base * Vector3.new(0, 3.4, -12.45)
						- state.base * Vector3.new(0, 3.2, 0)
					).Unit
					MachineTierFx.Hit(instance, product, direction)
				end
			end

			local stateBlend, kick = state.blend, state.kick
			for _, unit2 in ipairs(state.units) do
				local sum = unit2.w0 + (unit2.w1 - unit2.w0) * stateBlend + unit2.kw * kick
				unit2.ang += sum * dt
				local cframe = CFrame.identity
				if unit2.w0 ~= 0 or unit2.w1 ~= 0 or unit2.kw ~= 0 then
					local vector = unit2.axis
					if unit2.wob then
						vector = (
							vector
							+ Vector3.new(math.sin(t * 0.7 + unit2.ph) * 0.3, 0, math.cos(t * 0.6 + unit2.ph) * 0.3)
						).Unit
					end
					cframe = CFrame.new(unit2.pivot)
						* CFrame.fromAxisAngle(vector, unit2.ang)
						* CFrame.new(-unit2.pivot)
				end
				if unit2.bob ~= 0 then
					cframe = CFrame.new(0, math.sin(t * unit2.bf + unit2.ph) * unit2.bob * (1 + 0.5 * stateBlend), 0)
						* cframe
				end
				for i, part in ipairs(unit2.parts) do
					table.insert(parts, part)
					table.insert(list, state.base * cframe * unit2.rel[i])
				end
			end

			for _, glow2 in ipairs(state.glows) do
				local v
				if glow2.flick then
					v = math.noise(t * glow2.f, glow2.ph) * 0.5 + 0.5
				else
					v = math.sin(t * glow2.f * 6.283 + glow2.ph) * 0.5 + 0.5
				end
				glow2.p.Transparency = math.clamp(
					glow2.t0 + glow2.amp * v - glow2.amp * 0.6 * stateBlend - glow2.kick * kick,
					0,
					0.9
				)
			end

			for _, comet2 in ipairs(state.comets) do
				if comet2.on then
					comet2.t += dt
					local v = comet2.t / comet2.dur + comet2.phase
					if comet2.loop then
						v %= 1
					elseif v >= 1 then
						comet2.on = false
						comet2.trail.Enabled = false
						if not comet2.bb then
							continue
						end
						comet2.bb.img.ImageTransparency = 1
						continue
					end
					local position2 = samplePath(comet2.path, v, comet2.loop)
					if comet2.fresh then
						comet2.fresh = false
						comet2.part.CFrame = state.base * CFrame.new(position2)
					else
						table.insert(parts, comet2.part)
						table.insert(list, state.base * CFrame.new(position2))
						if comet2.trail.Enabled ~= state.near2 then
							comet2.trail.Enabled = state.near2
						end
					end
					if comet2.bb then
						comet2.bb.img.ImageTransparency = if comet2.loop then 0.35 - 0.2 * stateBlend else 0.15
					end
				end
			end
			if state.flash > 0 then
				state.flash = math.max(0, state.flash - dt / 0.42)
				local remaining = 1 - state.flash
				SpearVFXKit.setGlyph(
					state.ring,
					0.2 + SpearVFXKit.outCubic(remaining) * 0.8,
					remaining ^ 1.3,
					remaining * 50
				)
				if state.ring2 then
					local clamped = math.clamp((remaining - 0.18) / 0.82, 0, 1)
					SpearVFXKit.setGlyph(
						state.ring2,
						0.15 + SpearVFXKit.outCubic(clamped) * 0.95,
						if clamped <= 0 then 1 else clamped ^ 1.2,
						-clamped * 40
					)
				end
			end
			if state.light then
				state.light.Brightness = (0.6 * stateBlend + 1.6 * kick) * (state.near2 and 1 or 0)
			end
			if state.recipe.tick then
				local success, result = pcall(state.recipe.tick, state, dt, t)
				if not success and not state.tickWarned then
					state.tickWarned = true
					warn("[MachineTierFx] tick", result)
				end
			end
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, list, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

function MachineTierFx.Hit(key, vector3: Vector3, direction: Vector3, p: number?)
	local state = statesByStation[key]
	if not state or not state.near then return end
	local clamped = math.clamp(tonumber(p) or 1, 0.5, 2)
	state.kick = math.max(state.kick, clamped)
	state.flash = 1
	if state.ring then SpearVFXKit.setGlyph(state.ring, 0.2, 0, 0) end
	if state.near2 then
		state.hitHolder.CFrame = CFrame.lookAt(vector3 - direction * 0.3, vector3 - direction * 1.3)
		for _, hitEm2 in ipairs(state.hitEms) do
			pcall(function()
				hitEm2.e:Emit(math.max(1, math.floor(hitEm2.n * clamped * SpearVFXKit.RateScale + 0.5)))
			end)
		end
	end
	if state.recipe.hit then
		local success, result = pcall(state.recipe.hit, state, vector3, direction)
		if not success and not state.hitWarned then
			state.hitWarned = true
			warn("[MachineTierFx] hit", result)
		end
	end
end

function MachineTierFx.Pulse(key)
	local state = statesByStation[key]
	if not state or not state.near2 then return end
	state.kick = 1
	local part = SpearVFXKit.part(
		"LevelPulse",
		Vector3.new(3.6, 0.2, 3.6),
		state.base * CFrame.new(Vector3.new(0, 0.85, 0)),
		container()
	)
	Debris:AddItem(part, 1.5)
	SpearVFXKit.emitter(part, {
		Texture = Tex.Star4, Burst = if SpearVFXKit.Mobile then 8 else 16, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(3, 7),
		Spread = 25,
		Size = ns(0, 0.5, 1, 0), Color = cs(0, state.recipe.c1, 1, state.recipe.c2),
	})
	if state.light then state.light.Brightness = 2.2 end
end

function MachineTierFx.Celebrate(instance)
	local root = instance:FindFirstChild("Root")
	local entry = spec[instance:GetAttribute("Tier") or "Wooden"]
	if not root or not entry then return end
	local cframe = root.CFrame
	local c1 = entry.c1
	local c2 = entry.c2 or entry.c1
	local part = SpearVFXKit.part("TierUp", Vector3.new(0.4, 0.4, 0.4), cframe * CFrame.new(0, 0.1, -5), container())
	Debris:AddItem(part, 3)
	local att = SpearVFXKit.att(part, "C0", Vector3.zero)
	local att2 = SpearVFXKit.att(part, "C1", Vector3.new(0, 48, 0))
	local beam2 = SpearVFXKit.beam(att, att2, {
		Texture = Tex.BeamSoft,
		TextureSpeed = 1.5,
		Color = cs(0, c1, 1, c2),
		Transparency = ns(0, 0.1, 1, 1),
		Width0 = 12,
		Width1 = 4,
		FaceCamera = true,
	})
	local glyph = SpearVFXKit.glyph(Atlas.Lunar, 0, 22, container(), {
		CFrame = cframe * CFrame.new(0, 0.3, -5),
		Color = c1,
		Brightness = 2.4,
	})
	SpearVFXKit.emitter(part, {
		Texture = Tex.Star4, Burst = 50, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(18, 34), Spread = 50, Drag = 3,
		Size = ns(0, 1.2, 1, 0), Color = cs(0, Color3.new(1, 1, 1), 1, c1), Acceleration = Vector3.new(0, -18, 0),
	})
	SpearVFXKit.emitter(part, {
		Texture = Tex.Shard, Burst = 40, Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(14, 26), Spread = 60, Drag = 2,
		Size = ns(0, 0.6, 1, 0.4), Color = cs(0, c1, 1, c2), Acceleration = Vector3.new(0, -30, 0), RotSpeed = NumberRange.new(-400, 400),
	})
	local visual = instance:FindFirstChild("Visual")
	local list = {}
	if visual then
		for _, part2 in ipairs(visual:GetDescendants()) do
			if part2:IsA("BasePart") then
				local localPoint = cframe:PointToObjectSpace(part2.Position)
				local y = localPoint.Y
				table.insert(list, { p = part2, d = math.clamp((y + 0.5) / 14, 0, 1) * 0.5 })
				part2.LocalTransparencyModifier = 1
			end
		end
	end
	SpearVFXKit.run(1.2, function(x)
		local v = x / 1.2
		beam2.Transparency = ns(0, math.clamp(0.1 + v * 0.9, 0, 1), 1, 1)
		beam2.Width0 = 12 * (1 - v * 0.7)
		SpearVFXKit.setGlyph(
			glyph,
			0.2 + SpearVFXKit.outCubic(math.min(1, v * 1.6)) * 0.8,
			math.clamp(v * 1.2, 0, 1),
			v * 90
		)
		for _, item in ipairs(list) do
			item.p.LocalTransparencyModifier = 1 - math.clamp((x - item.d) / 0.35, 0, 1)
		end
	end, function()
		for _, item in ipairs(list) do
			if item.p.Parent then item.p.LocalTransparencyModifier = 0 end
		end
		glyph.part:Destroy()
	end)
end

return MachineTierFx