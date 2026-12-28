local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local FxClock = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("FxClock"))
local Workspace = game:GetService("Workspace")

local SpearVFXKit = require(script.Parent.Parent:WaitForChild("SpearVFXKit"))
local ns, cs, seg, lerp = SpearVFXKit.ns, SpearVFXKit.cs, SpearVFXKit.seg, SpearVFXKit.lerp
local newNumberRange = NumberRange.new

local Batch3Engine = {}
Batch3Engine.AtlasA = "rbxassetid://80272149283992"
Batch3Engine.AtlasB = "rbxassetid://90021332832309"

Batch3Engine.Tex = {
	Body = "rbxassetid://87067212160768",
	Sheet = "rbxassetid://74943008447286",
	Current = "rbxassetid://117469852356118",
	Flip = "rbxassetid://85933653997986",
}

local function bell(value: number): number
	return math.sin(math.pi * math.clamp(value, 0, 1))
end
Batch3Engine.bell = bell

local function softT(alpha, value: number?, value2: number?)
	return ns(0, 1, value or 0.2, alpha, 1 - (value2 or 0.22), alpha, 1, 1)
end
Batch3Engine.softT = softT

local function geom(p)
	local spear = SpearVFXKit.spear(p)
	if not spear then return nil end
	local hw, root = 0.5, -1.05
	if spear.head then
		local localCFrame = spear.handle.CFrame:ToObjectSpace(spear.head.CFrame)
		local size = spear.head.Size
		local worldVector = localCFrame:VectorToWorldSpace(Vector3.new(size.X, 0, 0))
		local localCFrameWorldVector = localCFrame:VectorToWorldSpace(Vector3.new(0, size.Y, 0))
		local worldVector2 = localCFrame:VectorToWorldSpace(Vector3.new(0, 0, size.Z))
		local midpoint = (math.abs(worldVector.X) + math.abs(localCFrameWorldVector.X) + math.abs(worldVector2.X)) / 2
		local midpoint2 = (math.abs(worldVector.Z) + math.abs(localCFrameWorldVector.Z) + math.abs(worldVector2.Z)) / 2
		hw = midpoint
		root = localCFrame.Position.Z + midpoint2
	end
	spear.hw = math.clamp(hw, 0.35, 1.1)
	spear.root = root
	spear.zc = (root - spear.tip) / 2
	spear.len = root + spear.tip
	return spear
end
Batch3Engine.geom = geom

local function axisAtt(p, text, vector3, vector3_2)
	local att = SpearVFXKit.att(p, text)
	local unit = if vector3_2.Magnitude > 0.0001 then vector3_2.Unit else Vector3.zAxis
	local v = if math.abs(unit.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local unit2 = unit:Cross(v).Unit:Cross(unit).Unit
	att.CFrame = CFrame.fromMatrix(vector3, unit, unit2)
	return att
end
Batch3Engine.axisAtt = axisAtt

local function curveBeam(object, p, name, vector3, vector3_2, vector3_3, vector3_4, curveSize, p2)
	local result = object:add(axisAtt(p, name .. "A", vector3, vector3_2))
	local result2 = object:add(axisAtt(p, name .. "B", vector3_3, vector3_4))
	p2.Segments = p2.Segments or 16
	local beam = SpearVFXKit.beam(result, result2, p2)
	beam.CurveSize0 = curveSize
	beam.CurveSize1 = curveSize
	beam.Name = name
	return beam, result, result2
end
Batch3Engine.curveBeam = curveBeam

local function ribbon(bag, handle, options)
	local att = bag:add(SpearVFXKit.att(handle, (options.Name or "Ribbon") .. "H"))
	local att2 = bag:add(SpearVFXKit.att(handle, (options.Name or "Ribbon") .. "T"))
	local beam = SpearVFXKit.beam(att, att2, {
		Texture = options.Texture or Batch3Engine.Tex.Current, Color = options.Color, Width0 = 0, Width1 = 0,
		Transparency = options.Transparency or ns(0, 1, 0.15, 0, 0.55, 0.15, 1, 1), Brightness = (
			options.Brightness
			or 2.4
		)
			+ 0.2,
		Segments = 16,
		TextureSpeed = options.TextureSpeed or 2, TextureMode = Enum.TextureMode.Wrap, TextureLength = 0.8, LightEmission = options.LightEmission,
	})
	local gain = options.Gain or 1.5
	local v = { beam = beam }
	local arc = options.Arc or 1.4
	local v2 = math.tan(arc / 4) * (4 / 3)
	local dir = options.Dir or 1
	function v:Update(p, value: number?)
		value = value or 1
		local value2 = (p / options.Period + (options.Phase or 0)) % 1
		local lerped = lerp(options.Z0, options.Z1, value2)
		local product = (if type(options.Radius) == "function" then options.Radius(value2, p) else options.Radius)
			* value
		local angle = dir * p * (options.Spin or 3) + (options.Phase or 0) * (2 * math.pi)
		local angle2 = angle - dir * arc
		local width0 = options.Width * gain * bell(value2) ^ 0.7 * value
		local width1 = width0 * 0.25
		beam.Width0 = width0
		beam.Width1 = width1
		att.CFrame = CFrame.fromMatrix(
			Vector3.new(math.cos(angle) * product, math.sin(angle) * product, lerped * value),
			Vector3.new(math.sin(angle), -math.cos(angle), 0) * dir,
			Vector3.zAxis
		)
		att2.CFrame = CFrame.fromMatrix(
			Vector3.new(
				math.cos(angle2) * product,
				math.sin(angle2) * product,
				(lerped + (options.Lag or 0.35)) * value
			),
			Vector3.new(math.sin(angle2), -math.cos(angle2), 0) * dir,
			Vector3.zAxis
		)
		beam.CurveSize0 = v2 * product
		beam.CurveSize1 = v2 * product
	end
	return v
end
Batch3Engine.ribbon = ribbon

local function orbiters(bag, handle, data)
	local list = {}
	for i = 1, data.N do
		local att = bag:add(SpearVFXKit.att(handle, (data.Name or "Orbit") .. i))
		local product = data.Size * (1 + (i % 3 - 1) * 0.25 * (data.Vary or 0))
		local bb = SpearVFXKit.billboard(data.Texture, data.Quad, product, att, {
			Brightness = data.Brightness or 2,
			Color = if data.Colors then data.Colors[(i - 1) % #data.Colors + 1] else data.Color, Transparency = data.Transparency
				or 0.05,
		})
		list[i] = { a = att, bb = bb, k = (i - 1) / data.N }
	end
	local cframe = CFrame.new(0, 0, data.Z) * (data.Tilt or CFrame.identity)
	local functions = {}
	function functions:Update(p, value: number?)
		value = value or 1
		for i, item in list do
			local angle = (data.Dir or 1) * p * (2 * math.pi) / data.Period + item.k * (2 * math.pi)
			local product = data.Radius * (1 + (data.Breathe or 0) * math.sin(p * 2 + i))
			local product2 = cframe
				* Vector3.new(
					math.cos(angle) * product,
					math.sin(angle) * product,
					(data.Bob or 0) * math.sin(p * 1.7 + i * 2)
				)
			item.a.Position = product2 * value
			item.bb.img.Rotation = (data.SpinDeg or 0) * p + i * 47
			if data.Twinkle then
				item.bb.img.ImageTransparency = lerp(
					data.Transparency or 0.05,
					0.85,
					(math.sin(p * data.Twinkle + i * 2.1) * 0.5 + 0.5) ^ 3
				)
			end
		end
	end
	return functions
end
Batch3Engine.orbiters = orbiters

local function far(handle): boolean
	local currentCamera = Workspace.CurrentCamera
	return currentCamera ~= nil and (currentCamera.CFrame.Position - handle.Position).Magnitude > 40
end

function Batch3Engine.cards(data, items)
	local parts = {}
	local cframes = {}
	local dict = {}
	for k, item in items do
		local g = SpearVFXKit.glyph(item.Atlas, item.Quad, item.Size, nil, {
			Brightness = item.Bright or 2,
			Color = item.Color,
			Transparency = 1,
			DoubleSided = true,
		})
		g.part.Name = "B3Card"
		g.part.Parent = data.fx
		data.bag:add(g.part)
		dict[k] = { g = g, c = item }
		parts[k] = g.part
	end
	table.insert(data.movers, function(p)
		local k = data.k or 1
		local cframe = data.handle.CFrame
		for k2, v in dict do
			local result = v.c.CF(p)
			cframes[k2] = cframe * (result + result.Position * (k - 1))
			SpearVFXKit.setGlyph(v.g, 1, if v.c.Trans then v.c.Trans(p) else 0.1, if v.c.Rot then v.c.Rot(p) else nil)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function Batch3Engine.rocks(data, data2)
	local parts = {}
	local cframes = {}
	local list = {}
	local random = Random.new(data2.Seed or 3)
	for i = 1, data2.N do
		local x = data2.Size * random:NextNumber(0.7, 1.25)
		local part = SpearVFXKit.part(
			"B3Rock",
			Vector3.new(x, x * random:NextNumber(0.6, 0.9), x * random:NextNumber(0.7, 1.1)),
			nil,
			nil
		)
		part.Transparency = data2.Transparency or 0
		part.Material = data2.Material or Enum.Material.Slate
		part.Color = if typeof(data2.Color) == "table" then data2.Color[(i - 1) % #data2.Color + 1] else data2.Color
		part.Parent = data.fx
		data.bag:add(part)
		parts[i] = part
		list[i] = {
			k = (i - 1) / data2.N + random:NextNumber(-0.04, 0.04), r = data2.Radius * random:NextNumber(0.85, 1.15), z = random:NextNumber(-0.35, 0.35),
			spin = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)) * 1.4,
		}
	end
	local cframe = CFrame.new(0, 0, data2.Z) * (data2.Tilt or CFrame.identity)
	table.insert(data.movers, function(x)
		local k = data.k or 1
		local handleCFrame = data.handle.CFrame
		for i, item in list do
			local angle = x * (2 * math.pi) / data2.Period + item.k * (2 * math.pi)
			local product = cframe
				* Vector3.new(
					math.cos(angle) * item.r,
					math.sin(angle) * item.r,
					item.z + (data2.Bob or 0.12) * math.sin(x * 2.2 + i * 1.7)
				)
			cframes[i] = handleCFrame
				* CFrame.new(product * k)
				* CFrame.Angles(item.spin.X * x, item.spin.Y * x, item.spin.Z * x)
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function Batch3Engine.peel(data, options)
	local valuesByKey = {}
	local cframes = {}
	local parts = {}
	local count = if SpearVFXKit.Mobile then math.max(2, math.floor((options.Max or 6) / 2)) else options.Max or 6
	for i = 1, count do
		local g = SpearVFXKit.glyph(options.Atlas, options.Quad, options.Size, nil, {
			Brightness = options.Bright or 2,
			Color = options.Color,
			Transparency = 1,
			DoubleSided = true,
		})
		g.part.Name = "B3Peel"
		g.part.CFrame = CFrame.new(0, -10000, 0)
		g.part.Parent = data.fx
		data.bag:add(g.part)
		valuesByKey[i] = { g = g, born = -1_000_000_000, cf = g.part.CFrame }
		parts[i] = g.part
	end
	local v = 0
	local v2 = 0
	table.insert(data.movers, function(born)
		if born >= v then
			v = born + (options.Every or 0.12)
			v2 = v2 % count + 1
			local value = valuesByKey[v2]
			value.born = born
			value.cf = data.handle.CFrame
				* CFrame.new(0, 0, (options.Z or data.g.zc) * (data.k or 1))
				* SpearVFXKit.FACE_AXIS
				* CFrame.Angles(0, born * 3 % (2 * math.pi), 0)
		end
		for k, value in valuesByKey do
			local ratio = (born - value.born) / (options.Life or 0.45)
			if ratio >= 0 and ratio <= 1 then
				SpearVFXKit.setGlyph(
					value.g,
					lerp(options.From or 0.35, 1, SpearVFXKit.outQuad(ratio)),
					lerp(options.Alpha or 0.15, 1, ratio ^ 1.4),
					(options.Spin or 90) * (born - value.born)
				)
			else
				SpearVFXKit.setGlyph(value.g, 1, 1)
			end
			cframes[k] = value.cf
		end
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function Batch3Engine.afterimages(data, options)
	local head = data.g.head
	if not head then return end
	local valuesByKey = {}
	local b3Ghosts = {}
	local cframes = {}
	local max = if SpearVFXKit.Mobile then 2 else options.Max or 5
	for i = 1, max do
		local b3Ghost = SpearVFXKit.cloneMesh(head, 1, true)
		b3Ghost.Name = "B3Ghost"
		b3Ghost.Material = options.Material or Enum.Material.ForceField
		b3Ghost.Color = options.Color
		b3Ghost.Transparency = 1
		b3Ghost.CFrame = CFrame.new(0, -10000, 0)
		b3Ghost.Parent = data.fx
		data.bag:add(b3Ghost)
		valuesByKey[i] = { part = b3Ghost, born = -1_000_000_000, cf = b3Ghost.CFrame }
		b3Ghosts[i] = b3Ghost
	end
	local localCFrame = data.handle.CFrame:ToObjectSpace(head.CFrame)
	local v = 0
	local v2 = 0
	table.insert(data.movers, function(born)
		if born >= v then
			v = born + (options.Every or 0.07)
			v2 = v2 % max + 1
			local value = valuesByKey[v2]
			value.born = born
			local k = data.k or 1
			value.cf = data.handle.CFrame * (localCFrame + localCFrame.Position * (k - 1))
			value.part.Size = head.Size * k
		end
		for k, value in valuesByKey do
			local ratio = (born - value.born) / (options.Life or 0.32)
			value.part.Transparency = if ratio >= 0 and ratio <= 1 then lerp(options.Alpha or 0.35, 1, ratio) else 1
			cframes[k] = value.cf
		end
		Workspace:BulkMoveTo(b3Ghosts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function Batch3Engine.arcs(data, options)
	local random = Random.new(5)
	local list = {}
	for i = 1, if SpearVFXKit.Mobile then 1 else options.N or 2 do
		local a0 = data.bag:add(SpearVFXKit.att(data.handle, "B3Arc" .. i .. "A"))
		local a1 = data.bag:add(SpearVFXKit.att(data.handle, "B3Arc" .. i .. "B"))
		local b = SpearVFXKit.beam(a0, a1, {
			Texture = SpearVFXKit.Tex.Lightning, Color = cs(options.Color), Width0 = options.Width or 0.35, Width1 = 0.1,
			Transparency = softT(0.05, 0.1, 0.2), Brightness = options.Bright or 3, Segments = 12, TextureSpeed = 4,
		})
		list[i] = { a0 = a0, a1 = a1, b = b, next = 0 }
	end
	table.insert(data.updates, function(p, value)
		value = value or 1
		for _, item in list do
			if item.next <= p then
				item.next = p + random:NextNumber(0.06, 0.16)
				local enabled = random:NextNumber() < (options.Duty or 0.55)
				item.b.Enabled = enabled
				local angle = random:NextNumber(0, 2 * math.pi)
				local number = random:NextNumber(0.2, 0.7)
				item.a0.Position = Vector3.new(
					math.cos(angle) * number * 0.5,
					math.sin(angle) * number * 0.5,
					data.g.zc
				)
					* value
				item.a1.Position = Vector3.new(
					math.cos(angle + 1) * number,
					math.sin(angle + 1) * number,
					random:NextNumber(0.5, 4)
				)
					* value
				item.b.CurveSize0 = random:NextNumber(-0.6, 0.6)
				item.b.CurveSize1 = random:NextNumber(-0.6, 0.6)
			end
		end
	end)
end

local function moveAll(parts, cframes)
	if #parts > 0 then Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end
end

function Batch3Engine.chunks(data, data2)
	local rng = data.rng
	local count = if SpearVFXKit.Mobile then math.ceil(data2.N * 0.6) else data2.N
	local position = SpearVFXKit.groundCF(data.ground, 0.4).Position
	local y = data.ground.Y
	local parts = {}
	local cframes = {}
	local list = {}
	for i = 1, count do
		local x = data2.Size * rng:NextNumber(0.6, 1.3)
		local part = SpearVFXKit.part(
			"Chunk",
			Vector3.new(x, x * rng:NextNumber(0.5, 0.9), x * rng:NextNumber(0.6, 1)),
			CFrame.new(0, -10000, 0),
			data.folder
		)
		part.Transparency = 1
		part.Material = data2.Material or Enum.Material.Slate
		part.Color = data2.Colors[(i - 1) % #data2.Colors + 1]
		local angle = rng:NextNumber(0, 2 * math.pi)
		local number = rng:NextNumber(data2.Speed[1], data2.Speed[2])
		list[i] = {
			part = part, v = Vector3.new(
				math.cos(angle) * number,
				rng:NextNumber(data2.Up[1], data2.Up[2]),
				math.sin(angle) * number
			),
			spin = Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8)), life = (
				data2.Life
				or 1.2
			)
				* rng:NextNumber(0.8, 1.15),
		}
		parts[i] = part
	end
	local gravity = data2.Gravity or 40
	table.insert(data.steps, function(x)
		local difference = x - (data2.Delay or 0)
		for k, item in list do
			if difference < 0 then
				cframes[k] = CFrame.new(0, -10000, 0)
			else
				local position2 = position
					+ item.v * difference
					- Vector3.new(0, gravity * difference * difference / 2, 0)
				if position2.Y < y + 0.2 then
					position2 = Vector3.new(position2.X, y + 0.2, position2.Z)
				end
				cframes[k] = CFrame.new(position2)
					* CFrame.Angles(item.spin.X * difference, item.spin.Y * difference, item.spin.Z * difference)
				item.part.Transparency = lerp(data2.Transparency or 0, 1, seg(difference, item.life * 0.65, item.life))
			end
		end
		moveAll(parts, cframes)
	end)
end

function Batch3Engine.spikes(data, data2)
	local rng = data.rng
	local count = if SpearVFXKit.Mobile then math.ceil(data2.N * 0.6) else data2.N
	local groundCF = SpearVFXKit.groundCF(data.ground, 0)
	local list = {}
	for i = 1, count do
		local h = rng:NextNumber(data2.H[1], data2.H[2])
		local product = data2.W * rng:NextNumber(0.75, 1.2)
		local spike = SpearVFXKit.spike(
			product,
			h,
			data2.Colors[(i - 1) % #data2.Colors + 1],
			data2.Material,
			data.folder
		)
		spike:SetTransparency(1)
		local angle = (i - 1) / count * (2 * math.pi) + rng:NextNumber(-0.3, 0.3) + data.spin
		local number = rng:NextNumber(data2.R[1], data2.R[2])
		local product2 = (data2.Lean or 0.35) * rng:NextNumber(0.7, 1.2)
		list[i] = {
			s = spike, h = h, cf = groundCF
				* CFrame.new(math.cos(angle) * number, 0, math.sin(angle) * number)
				* CFrame.Angles(0, -angle, 0)
				* CFrame.Angles(0, 0, -product2),
			d = (data2.Delay or 0) + i % 3 * 0.03,
		}
	end
	local parts = {}
	local cframes = {}
	table.insert(data.steps, function(p)
		table.clear(parts)
		table.clear(cframes)
		for _, item in list do
			local difference = SpearVFXKit.outBack(seg(p, item.d, item.d + (data2.Rise or 0.16)))
				- SpearVFXKit.inQuad(seg(p, data2.Hold or 1.4, data2.Sink or 2.1))
			item.s:SetTransparency(if difference <= 0.01 then 1 else data2.Transparency or 0)
			item.s:Place(item.cf * CFrame.new(0, -item.h / 2 + item.h * 0.92 * difference, 0), parts, cframes)
		end
		moveAll(parts, cframes)
	end)
end

function Batch3Engine.swirl(p, options)
	local list = {}
	local count = if SpearVFXKit.Mobile then math.max(2, options.N - 1) else options.N
	for i = 1, count do
		local a0 = SpearVFXKit.att(p.anchor, "SwA" .. i)
		local a1 = SpearVFXKit.att(p.anchor, "SwB" .. i)
		local b = SpearVFXKit.beam(a0, a1, {
			Texture = options.Texture or SpearVFXKit.Tex.RibbonEnergy, Color = options.Color, Width0 = 0, Width1 = 0,
			Transparency = ns(0, 0.1, 0.6, 0.35, 1, 1), Brightness = options.Bright or 2.4, Segments = 14, TextureSpeed = 2, LightEmission = options.LightEmission,
		})
		list[i] = {
			a0 = a0,
			a1 = a1,
			b = b,
			ph = (i - 1) / count * (2 * math.pi),
			y = (i - 1) / math.max(1, count - 1),
		}
	end
	local arc = options.Arc or 1.6
	local v = math.tan(arc / 4) * (4 / 3)
	table.insert(p.steps, function(p)
		local seg2 = seg(p, options.T0 or 0, options.T1 or 1)
		local v2 = bell(seg2) ^ 0.6
		for _, item in list do
			local product = lerp(options.R0, options.R1, (options.Ease or SpearVFXKit.outQuad)(seg2))
				* (1 + 0.15 * item.y)
			local y = lerp(options.Y0 or 0.3, options.Y1 or 4, seg2) * (0.4 + 0.6 * item.y)
			local angle = item.ph + (options.Spin or 8) * p
			local angle2 = angle - arc
			item.a0.CFrame = CFrame.fromMatrix(
				Vector3.new(math.cos(angle) * product, y, math.sin(angle) * product),
				Vector3.new(math.sin(angle), 0, -math.cos(angle)),
				Vector3.yAxis
			)
			item.a1.CFrame = CFrame.fromMatrix(
				Vector3.new(math.cos(angle2) * product, y - (options.Rise or 0.5), math.sin(angle2) * product),
				Vector3.new(math.sin(angle2), 0, -math.cos(angle2)),
				Vector3.yAxis
			)
			item.b.CurveSize0 = v * product
			item.b.CurveSize1 = v * product
			local width0 = (options.Width or 0.8) * v2
			local b, b2, width1 = item.b, item.b, width0 * 0.3
			b.Width0 = width0
			b2.Width1 = width1
		end
	end)
end

function Batch3Engine.rays(data, options)
	local list = {}
	local count = if SpearVFXKit.Mobile then math.ceil(options.N * 0.6) else options.N
	for i = 1, count do
		local angle = (i - 1) / count * (2 * math.pi) + data.spin
		local angle2 = (options.Tilt or 0.9) + data.rng:NextNumber(-0.15, 0.15)
		local vector3 = Vector3.new(
			math.cos(angle) * math.sin(angle2),
			math.cos(angle2),
			math.sin(angle) * math.sin(angle2)
		)
		local a1 = SpearVFXKit.att(data.anchor, "Ray" .. i, Vector3.new(0, 0.5, 0))
		local b = SpearVFXKit.beam(data.origin, a1, {
			Texture = SpearVFXKit.Tex.BeamSoft, Color = cs(
				0,
				Color3.new(1, 1, 1),
				1,
				options.Colors[(i - 1) % #options.Colors + 1]
			),
			Width0 = 0, Width1 = 0,
			Transparency = ns(0, 0.1, 0.7, 0.4, 1, 1), Brightness = options.Bright or 2.6, Segments = 12,
		})
		list[i] = { a1 = a1, b = b, dir = vector3, len = options.Len * data.rng:NextNumber(0.7, 1.15) }
	end
	table.insert(data.steps, function(p)
		local result = SpearVFXKit.outCubic(seg(p, options.T0 or 0.02, (options.T0 or 0.02) + 0.18))
		local remaining = 1 - seg(p, options.T1 or 0.55, (options.T1 or 0.55) + 0.45)
		for _, item in list do
			item.a1.Position = Vector3.new(0, 0.5, 0) + item.dir * item.len * result
			local width1 = (options.Width or 0.5) * remaining * result
			local b, b2 = item.b, item.b
			b.Width0 = width1 * 0.4
			b2.Width1 = width1
		end
	end)
end

function Batch3Engine.shell(data, options)
	local part = SpearVFXKit.part("Shell", Vector3.one, CFrame.new(0, -10000, 0), data.folder)
	part.Shape = Enum.PartType.Ball
	part.Material = options.Material or Enum.Material.ForceField
	part.Color = options.Color
	local cframe = SpearVFXKit.groundCF(data.ground, 0.5)
	table.insert(data.steps, function(p)
		local seg2 = seg(p, options.T0 or 0, options.T1 or 0.5)
		if p < (options.T0 or 0) or seg2 >= 1 then
			part.Transparency = 1
			return
		end
		local x = lerp(options.R0, options.R1, SpearVFXKit.outCubic(seg2)) * 2
		part.Size = Vector3.new(x, x, x)
		part.CFrame = cframe
		part.Transparency = lerp(options.Alpha or 0.2, 1, seg2 ^ 1.5)
	end)
end

function Batch3Engine.risers(data, data2)
	local list = {}
	for i = 1, data2.N do
		local g = SpearVFXKit.glyph(data2.Atlas, data2.Quad, data2.Size * (1 - (i - 1) * 0.12), data.folder, {
			CFrame = CFrame.new(0, -10000, 0), Brightness = data2.Bright or 2,
			Color = if data2.Colors then data2.Colors[(i - 1) % #data2.Colors + 1] else data2.Color, Transparency = 1, DoubleSided = true,
		})
		list[i] = { g = g, d = (data2.T0 or 0.1) + (i - 1) * (data2.Gap or 0.12) }
	end
	local groundCF = SpearVFXKit.groundCF(data.ground, 0.1)
	table.insert(data.steps, function(p)
		for i, item in list do
			local seg2 = seg(p, item.d, item.d + (data2.Life or 1.1))
			item.g.part.CFrame = groundCF * CFrame.new(0, (data2.Height or 6) * SpearVFXKit.outQuad(seg2), 0)
			SpearVFXKit.setGlyph(
				item.g,
				lerp(0.5, 1.15, SpearVFXKit.outQuad(seg2)),
				if p < item.d then 1 else lerp(0.05, 1, seg2 ^ 1.3),
				data.spin * 57 + (data2.Spin or 40) * p * (i % 2 == 0 and -1 or 1)
			)
		end
	end)
end

function Batch3Engine.slashes(data, data2)
	local list = {}
	local groundCF = SpearVFXKit.groundCF(data.ground, 0)
	for i = 1, data2.N do
		local g = SpearVFXKit.glyph(data2.Atlas or data2.Texture, data2.Quad, data2.Size, data.folder, {
			CFrame = CFrame.new(0, -10000, 0), Brightness = data2.Bright or 2.4,
			Color = data2.Colors[(i - 1) % #data2.Colors + 1], Transparency = 1, DoubleSided = true,
		})
		local ang = (i - 1) / data2.N * (2 * math.pi) + data.spin + data.rng:NextNumber(-0.2, 0.2)
		list[i] = { g = g, ang = ang, d = (data2.T0 or 0.03) + i % 2 * 0.04, roll = data.rng:NextNumber(-0.5, 0.5) }
	end
	table.insert(data.steps, function(p)
		for _, item in list do
			local seg2 = seg(p, item.d, item.d + (data2.Life or 0.5))
			local lerped = lerp(data2.R0 or 1, data2.R1 or 5, SpearVFXKit.outCubic(seg2))

			item.g.part.CFrame = groundCF
				* CFrame.Angles(0, -item.ang, 0)
				* CFrame.new(lerped, (data2.Lift or 1.2) + data2.Size * 0.3, 0)
				* CFrame.Angles(math.rad(90), item.roll, 0)
			SpearVFXKit.setGlyph(
				item.g,
				lerp(0.6, 1, SpearVFXKit.outQuad(seg2)),
				if p < item.d then 1 else lerp(0.05, 1, seg2 ^ 1.6)
			)
		end
	end)
end

function Batch3Engine.bladeLayers(object, p, data, data2, options)
	local root, v, hw = data.root, -data.tip, data.hw
	local edgeColor = options.EdgeColor or data2.main
	object:add(curveBeam(
		object,
		p,
		"Sheath",
		Vector3.new(0, 0, root + 0.15),
		-Vector3.zAxis,
		Vector3.new(0, 0, v - 0.05),
		-Vector3.zAxis,
		0,
		{
			Texture = options.SheathTex or SpearVFXKit.Tex.RibbonEnergy, Color = cs(0, data2.deep, 0.45, data2.main, 1, data2.hot), Width0 = hw
				* (options.SheathW or 1.15),
			Width1 = hw * 0.15,
			Transparency = softT(options.SheathAlpha or 0.25, 0.18, 0.14), Brightness = options.SheathBright or 2.2, TextureSpeed = -(options.Flow or 1.3),
			TextureLength = 1.6,
			TextureMode = Enum.TextureMode.Wrap, LightEmission = options.SheathLE,
		}
	))
	if options.Edges ~= false then
		for _, v2 in { 1, -1 } do
			object:add(curveBeam(
				object,
				p,
				"Edge" .. v2,
				Vector3.new(v2 * hw * 0.35, 0, root + 0.05),
				Vector3.new(v2 * 0.9, 0, -0.45),
				Vector3.new(0, 0, v - 0.02),
				Vector3.new(-v2 * 0.35, 0, -1),
				hw * (options.EdgeBend or 1.1),
				{
					Texture = options.EdgeTex or SpearVFXKit.Tex.RibbonEnergy, Color = cs(0, edgeColor, 0.5, data2.hot, 1, edgeColor), Width0 = options.EdgeW
						or 0.22,
					Width1 = 0.05,
					Transparency = softT(options.EdgeAlpha or 0.15, nil, 0.12), Brightness = options.EdgeBright or 2.6, TextureSpeed = -(options.Flow or 1.3)
						* 1.3,
				}
			))
		end
	end
	if options.Current ~= false then
		object:add(curveBeam(
			object,
			p,
			"Current",
			Vector3.new(0, 0, data.butt - 0.25),
			-Vector3.zAxis,
			Vector3.new(0, 0, root - 0.35),
			-Vector3.zAxis,
			0,
			{
				Texture = SpearVFXKit.Tex.RibbonEnergy, Color = cs(0, data2.deep, 0.6, data2.main, 1, data2.hot), Width0 = 0.16, Width1 = options.CurrentW
					or 0.42,
				Transparency = softT(options.CurrentAlpha or 0.45, 0.25, 0.3), Brightness = 1.8,
				TextureSpeed = -(options.Flow or 1.3) * 0.8, TextureLength = 2, TextureMode = Enum.TextureMode.Wrap,
			}
		))
	end
end

local function partDir(part, worldVector)
	local localVector = part.CFrame:VectorToObjectSpace(worldVector)
	local maxDot, normalId = -2, Enum.NormalId.Front
	for _, enumItem in Enum.NormalId:GetEnumItems() do
		local dot = Vector3.FromNormalId(enumItem):Dot(localVector)
		if dot > maxDot then
			maxDot = dot
			normalId = enumItem
		end
	end
	return normalId
end

local function aura(data, options, kind: string)
	local bag, handle, g, c = data.bag, data.handle, data.g, data.C
	options = options or {}
	local tex = Batch3Engine.Tex
	local white = c.white or c.hot
	local edgeColor = options.EdgeColor or c.main
	local intensity = math.clamp(options.Intensity or 1, 0.05, 1)
	local product = (options.Power or 1) * intensity
	local bK, wK = intensity * 0.45 + 0.55, intensity * 0.3 + 0.7
	local function tI(sequence)
		if intensity >= 1 or typeof(sequence) ~= "NumberSequence" then return sequence end
		local numberSequenceKeypoints = {}
		for _, keypoint in sequence.Keypoints do
			table.insert(
				numberSequenceKeypoints,
				NumberSequenceKeypoint.new(keypoint.Time, 1 - (1 - keypoint.Value) * intensity)
			)
		end
		return NumberSequence.new(numberSequenceKeypoints)
	end
	local hw = g.hw
	local v, butt, root = -g.tip, g.butt, g.root
	local coreZ = root + (v - root) * 0.36
	local function at(text, x, z, x2, z2)
		if x2 then
			return bag:add(axisAtt(handle, text, Vector3.new(x, 0, z), Vector3.new(x2, 0, z2)))
		end
		return bag:add(SpearVFXKit.att(handle, text, Vector3.new(x, 0, z)))
	end
	local function bm(p, p2, beam)
		beam.Segments = beam.Segments or 16
		beam.TextureMode = beam.TextureMode or Enum.TextureMode.Wrap
		if intensity < 1 then
			beam.Transparency = tI(beam.Transparency)
			beam.Brightness = (beam.Brightness or 1) * bK
			beam.Width0 = (beam.Width0 or 0.3) * wK
			beam.Width1 = (beam.Width1 or beam.Width0) * wK
		end
		return SpearVFXKit.beam(p, p2, beam)
	end
	local auButt = at("AuButt", 0, butt + 0.12)
	local aTip = at("AuTip", 0, v - 0.2)
	local auRoot = at("AuRoot", 0, root)
	local aCore = at("AuCore", 0, coreZ)
	local state = { aCore = aCore, aTip = aTip, wing = {}, coreZ = coreZ, IN = intensity, bK = bK, wK = wK }
	local flow = options.Flow or 1
	if kind ~= "flight" then
		state.sgW1 = 1.55 * (options.ShaftW or 1) * (if intensity < 1 then wK else 1)
		state.shaftGlow = bm(auButt, aCore, {
			Texture = SpearVFXKit.Tex.GlowSoft, TextureMode = Enum.TextureMode.Stretch, Width0 = 0.4, Width1 = state.sgW1,
			Color = cs(0, c.deep, 1, c.main), Brightness = 2.3, ZOffset = -0.2, Transparency = ns(0, 1, 0.2, 0.25, 0.72, 0.2, 1, 1),
		})
		state.shaftBody = bm(auButt, aCore, {
			Texture = tex.Body, TextureLength = 1.9, TextureSpeed = 1.05 * flow, Width0 = 0.22, Width1 = 0.9,
			Color = cs(0, c.deep, 0.5, c.main, 1, c.hot), Brightness = 2.6, ZOffset = -0.1, Transparency = ns(0, 1, 0.18, 0.02, 0.74, 0.02, 1, 1),
		})
		bm(auButt, aCore, {
			Texture = tex.Sheet, TextureLength = 2.6, TextureSpeed = 1.6 * flow, Width0 = 0.3, Width1 = 1.15,
			Color = cs(0, c.deep, 0.6, c.main, 1, c.hot), Brightness = 2.7, Transparency = ns(0, 1, 0.2, 0.05, 0.72, 0.08, 1, 1),
		})
		bm(auButt, aCore, {
			Texture = tex.Current, TextureLength = 1.7, TextureSpeed = 2.1 * flow, Width0 = 0.26, Width1 = 0.95,
			Color = cs(0, c.main, 1, c.hot), Brightness = 2.7, ZOffset = 0.06, Transparency = ns(0, 1, 0.17, 0.05, 0.76, 0.08, 1, 1),
		})
		bm(auButt, aTip, {
			Texture = tex.Current, TextureLength = 1.4, TextureSpeed = 2.6 * flow, Width0 = 0.16, Width1 = 0.3,
			Color = cs(0, c.main, 0.5, white, 1, c.main), Brightness = 3, ZOffset = 0.12, Transparency = ns(0, 1, 0.14, 0.05, 0.88, 0.1, 1, 1),
		})
		bm(auRoot, aCore, {
			Texture = tex.Body, TextureLength = 0.9, TextureSpeed = 1.6 * flow, Width0 = 0.75, Width1 = 0.95, Segments = 12,
			Color = cs(0, c.main, 1, c.hot), Brightness = 2.4, ZOffset = 0.01, Transparency = ns(0, 1, 0.3, 0.05, 0.75, 0.1, 1, 1),
		})
	end
	bm(aCore, aTip, {
		Texture = tex.Sheet, TextureLength = 1.1, TextureSpeed = 1.4 * flow, Width0 = hw * 1.05 * (options.SheathW or 1), Width1 = 0.1,
		Color = cs(0, c.main, 0.6, c.hot, 1, white), Brightness = 3, ZOffset = 0.02, Transparency = ns(0, 1, 0.22, 0.05, 0.85, 0.12, 1, 0.8),
	})
	for _, v2 in { 1, -1 } do
		local result = at("AuWO0" .. v2, 0.16 * hw * v2, root - 0.05, 0.85 * v2, -0.53)
		local result2 = at("AuWO1" .. v2, 0.12 * hw * v2, v + 0.14, -0.42 * v2, -0.9)
		local curveSize0 = hw * 1.55 * (options.WingBend or 1)
		local beam = bm(result, result2, {
			Texture = tex.Sheet, TextureLength = 1.25, TextureSpeed = 1.5 * flow, Width0 = math.min(1, hw + 0.25) * 0.7, Width1 = 0.18,
			Color = cs(0, c.deep, 0.35, edgeColor, 1, c.hot), Brightness = 3.1, Segments = 20, ZOffset = 0.03, Transparency = ns(0, 0.9, 0.08, 0.05, 0.9, 0.1, 1, 1),
		})
		local curveSize1 = curveSize0 * 0.9
		beam.CurveSize0 = curveSize0
		beam.CurveSize1 = curveSize1
		local beam2 = bm(result, result2, {
			Texture = tex.Current, TextureLength = 1, TextureSpeed = 2.4 * flow, Width0 = 0.34, Width1 = 0.1,
			Color = cs(0, c.hot, 1, edgeColor), Brightness = 3, Segments = 20, ZOffset = 0.09, Transparency = ns(0, 1, 0.1, 0, 0.9, 0.05, 1, 1),
		})
		beam2.CurveSize0, beam2.CurveSize1 = curveSize0 * 1.03, curveSize0 * 0.92
		if kind ~= "flight" then
			local result3 = at("AuWI0" .. v2, 0.12 * hw * v2, root - 0.15, 0.6 * v2, -0.8)
			local result4 = at("AuWI1" .. v2, 0.08 * hw * v2, v + 0.3, -0.3 * v2, -0.95)
			local beam3 = bm(result3, result4, {
				Texture = tex.Body, TextureLength = 0.9, TextureSpeed = 1.15 * flow, Width0 = math.min(1, hw + 0.3)
					* 0.55,
				Width1 = 0.2,
				Color = cs(0, c.main, 1, c.hot), Brightness = 2.4, Segments = 18, ZOffset = 0.04, Transparency = ns(0, 0.9, 0.1, 0.05, 0.9, 0.1, 1, 1),
			})
			beam3.CurveSize0, beam3.CurveSize1 = hw * 0.9, hw * 0.85
			table.insert(state.wing, { beam, beam3 })
		else
			table.insert(state.wing, { beam })
		end
	end
	if kind == "flight" then return state end

	if options.Halo then
		local v2 = hw * 0.68
		state.halo = {}
		for _, x in { 1, -1 } do
			local result = at("AuHaloT" .. x, 0, coreZ - v2, x, 0)
			local result2 = at("AuHaloB" .. x, 0, coreZ + v2, -x, 0)
			local beam = bm(result, result2, {
				Texture = tex.Current, TextureLength = 1.1, TextureSpeed = 1.3 * x, Width0 = 0.4, Width1 = 0.4,
				Color = cs(0, c.hot, 0.5, options.HaloColor or edgeColor, 1, c.hot), Brightness = 2.8, Segments = 20, ZOffset = 0.05, Transparency = ns(0, 0.1, 0.5, 0, 1, 0.1),
			})
			beam.CurveSize0, beam.CurveSize1 = 4 / 3 * v2, 4 / 3 * v2
			table.insert(state.halo, beam)
		end
	end

	local function bb(p, p2, p3, state)
		state.Transparency = 1 - (1 - (state.Transparency or 0)) * intensity
		state.Brightness = (state.Brightness or 1.6) * bK
		return SpearVFXKit.billboard(p, nil, p2 * (if intensity < 1 then wK else 1), p3, state)
	end
	local clamped = math.clamp(hw / 1.12, 0.55, 1)
	state.gCore = bb(SpearVFXKit.Tex.GlowSoft, clamped * 3.3 * (options.GlowSize or 1), aCore, {
		Color = c.main,
		Transparency = 0.25,
		Brightness = 2,
		CamOffset = Vector3.new(0, 0, -0.4),
	})
	state.hot = bb(SpearVFXKit.Tex.GlowSoft, clamped * 1.15, aCore, {
		Color = c.hot,
		Transparency = 0.05,
		Brightness = 3,
		CamOffset = Vector3.new(0, 0, 0.6),
	})
	state.star = bb(options.StarTex or SpearVFXKit.Tex.Star4, clamped * 1.45 * (options.StarSize or 1), aCore, {
		Color = white,
		Transparency = 0.05,
		Brightness = 3.2,
		CamOffset = Vector3.new(0, 0, 0.8),
	})
	state.ring = bb(SpearVFXKit.Tex.Ring, clamped * 2, aCore, {
		Color = c.hot,
		Transparency = 1,
		Brightness = 2.8,
		CamOffset = Vector3.new(0, 0, 0.7),
	})
	state.wl = bb(SpearVFXKit.Tex.GlowSoft, clamped * 1.4, at("AuWL", hw * 0.8, coreZ - 0.1), {
		Color = edgeColor,
		Transparency = 0.45,
		Brightness = 2.4,
		CamOffset = Vector3.new(0, 0, 0.3),
	})
	state.wr = bb(SpearVFXKit.Tex.GlowSoft, clamped * 1.4, at("AuWR", -hw * 0.8, coreZ - 0.1), {
		Color = edgeColor,
		Transparency = 0.45,
		Brightness = 2.4,
		CamOffset = Vector3.new(0, 0, 0.3),
	})
	state.tipStar = bb(SpearVFXKit.Tex.Star4, clamped * 1.1, aTip, {
		Color = white,
		Transparency = 0.05,
		Brightness = 3.2,
	})
	bb(SpearVFXKit.Tex.GlowSoft, clamped * 0.9, aTip, { Color = c.hot, Transparency = 0.2, Brightness = 2.6 })
	if SpearVFXKit.Mobile then
		state.light = nil
	else
		state.light = SpearVFXKit.light(aCore, c.main, (intensity * 0.4 + 0.6) * 9, intensity * 1.5)
	end

	local worldVector = handle.CFrame:VectorToWorldSpace(-Vector3.zAxis)
	local spear_Shaft = g.model:FindFirstChild("Spear_Shaft", true)
	local mobile = SpearVFXKit.Mobile
	local function flames(p, p2, p3, speed)
		p3 *= intensity * 0.45 + 0.55
		bag:add(SpearVFXKit.emitter(p, {
			Name = "AuFlames", Texture = tex.Flip, Flipbook = Enum.ParticleFlipbookLayout.Grid4x4,
			FlipMode = Enum.ParticleFlipbookMode.OneShot, FlipRandom = false,
			Color = cs(0, c.hot, 0.5, options.FlameColor or c.main, 1, c.deep), Size = ns(0, p3 * 0.5, 0.5, p3, 1, p3 * 0.75), Transparency = ns(0, 0.15, 1, 0.55),
			Lifetime = newNumberRange(0.4, 0.65), Speed = speed, Direction = partDir(p, worldVector), Spread = 14, Drag = 1.5,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = newNumberRange(0, 0), Locked = true,
			Rate = p2 * product,
			Brightness = 2.4,
			LightEmission = 1,
			ZOffset = 0.25,
		}))
	end
	local sparkTex = options.SparkTex or SpearVFXKit.Tex.Star4
	if spear_Shaft and spear_Shaft:IsA("BasePart") then
		flames(spear_Shaft, if mobile then 12 else 22, 0.85, newNumberRange(1.8, 3.2))
		bag:add(SpearVFXKit.emitter(spear_Shaft, {
			Name = "AuStreaks", Texture = SpearVFXKit.Tex.Streak, Color = cs(0, white, 1, c.main), Size = ns(0, 0.12, 1, 0), Squash = NumberSequence.new(-1.5),
			Lifetime = newNumberRange(0.3, 0.5), Speed = newNumberRange(5, 8), Direction = partDir(spear_Shaft, worldVector), Spread = 8, Orientation = Enum.ParticleOrientation.VelocityParallel,
			Rate = (mobile and 6 or 12) * product, Brightness = 3.2,
		}))
		bag:add(SpearVFXKit.emitter(spear_Shaft, {
			Name = "AuSparks", Texture = sparkTex, Color = cs(0, white, 1, c.hot), Size = ns(0, 0, 0.3, 0.2, 1, 0), Lifetime = newNumberRange(0.5, 0.9),
			Speed = newNumberRange(0.5, 1.3), Spread = 180, Drag = 2, RotSpeed = newNumberRange(-120, 120), Rate = (
				mobile and 6
				or 11
			)
				* product,
			Brightness = 3.2,
		}))
	end

	if g.head then
		flames(g.head, if mobile then 10 else 18, math.clamp(hw / 0.9, 0.7, 1.1) * 0.95, newNumberRange(1, 2.2))
		bag:add(SpearVFXKit.emitter(g.head, {
			Name = "AuHeadSparks", Texture = sparkTex, Color = cs(0, white, 1, c.hot), Size = ns(0, 0, 0.3, 0.28, 1, 0), Lifetime = newNumberRange(0.5, 0.9),
			Speed = newNumberRange(0.8, 2), Spread = 180, Drag = 2, RotSpeed = newNumberRange(-120, 120), Rate = (
				mobile and 8
				or 15
			)
				* product,
			Brightness = 3.2,
		}))
	end

	return state
end
Batch3Engine.aura = aura

local function animateAura(data, elapsed, beat)
	local v, bK = data.IN or 1, data.bK or 1
	local function tr(x)
		return 1 - (1 - x) * v
	end
	if data.shaftGlow then
		local sum = math.sin(elapsed * (2 * math.pi) / 3.1) * 0.1 + 1 + math.sin(elapsed * 4.7) * 0.04
		data.shaftGlow.Width0, data.shaftGlow.Width1 = 0.4 * (if v < 1 then data.wK else 1) * sum, data.sgW1 * sum
		data.shaftBody.Brightness = (math.sin(elapsed * (2 * math.pi) / 2.7 + 1) * 0.5 + 3) * bK
	end
	if data.hot then
		local ratio = elapsed % beat / beat
		local v2 = math.exp(-ratio * 4)
		data.hot.img.Size = UDim2.fromScale(v2 * 0.35 + 0.85, v2 * 0.35 + 0.85)
		data.star.img.Rotation = elapsed * 25
		data.star.img.Size = UDim2.fromScale(v2 * 0.35 + 0.85, v2 * 0.35 + 0.85)
		data.ring.img.Size = UDim2.fromScale(0.4 + 0.8 * ratio, 0.4 + 0.8 * ratio)
		data.ring.img.ImageTransparency = tr(0.2 + 0.8 * ratio)
		data.gCore.img.ImageTransparency = tr(0.32 - v2 * 0.12)
		if data.light then data.light.Brightness = (v2 * 0.8 + 1.2) * v end
		data.tipStar.img.Rotation = -elapsed * 40
	end
	if data.halo then
		local v2 = math.sin(elapsed * (2 * math.pi) / 2.3) * 0.5 + 0.5
		for _, v3 in data.halo do
			v3.Brightness = (v2 * 1.2 + 2.4) * bK
		end
	end
	local v2 = math.sin(elapsed * (2 * math.pi) / 1.9) * 0.5 + 0.5
	if data.wl then
		data.wl.img.ImageTransparency = tr(v2 * 0.35 + 0.3)
		data.wr.img.ImageTransparency = tr((1 - v2) * 0.35 + 0.3)
	end
	for k, v3 in data.wing do
		local v4 = if k == 1 then v2 else 1 - v2
		v3[1].Brightness = (v4 * 0.8 + 2.8) * bK
		if v3[2] then v3[2].Brightness = (v4 * 0.6 + 2.2) * bK end
	end
end
Batch3Engine.animateAura = animateAura

Batch3Engine.Intensity = {
	Galeweave = 0.88,
	Viperstrike = 0.9,
	JadeEmperor = 0.92,
	Aftershock = 0.94,
	Nightmare = 0.96,
}

local function addEmitters(emitters, p)
	for _, option in emitters or {} do
		if option.Mobile ~= false or not SpearVFXKit.Mobile then
			local clone = table.clone(option)
			local v = if clone.At then p[clone.At] else p.core
			clone.At, clone.Mobile = nil, nil
			SpearVFXKit.emitter(v, clone)
		end
	end
end

function Batch3Engine.Make(options)
	local functions = {}
	local colors = options.Colors

	function functions.StartIdle(p)
		local g = geom(p)
		if not g then return nil end
		local handle = g.handle
		local bag = SpearVFXKit.bag()
		local idle = options.Idle or {}
		local core = bag:add(SpearVFXKit.att(handle, "B3Core", Vector3.new(0, 0, g.zc + (idle.CoreDZ or 0))))
		local tip = bag:add(SpearVFXKit.att(handle, "B3Tip", Vector3.new(0, 0, -g.tip + 0.1)))
		local root = bag:add(SpearVFXKit.att(handle, "B3Root", Vector3.new(0, 0, g.root)))
		local data = {
			g = g,
			handle = handle,
			bag = bag,
			C = colors,
			core = core,
			tip = tip,
			root = root,
			fx = SpearVFXKit.effects(),
			updates = {},
			movers = {},
			k = 1,
		}

		local clone = table.clone(idle.Blade or {})
		local power = idle.Power
		local halo = idle.Halo
		local haloColor = idle.HaloColor
		local starTex = idle.StarTex
		local sparkTex = idle.SparkTex
		local flameColor = idle.FlameColor
		clone.Power = power
		clone.Halo = halo
		clone.HaloColor = haloColor
		clone.StarTex = starTex
		clone.SparkTex = sparkTex
		clone.FlameColor = flameColor
		clone.Intensity = idle.Intensity or Batch3Engine.Intensity[options.Name or ""] or 1
		local data2 = aura(data, clone)
		local beat = idle.Beat or 1.6
		addEmitters(idle.Emitters, { core = core, tip = tip, root = root })
		local list = {}
		for _, badge in idle.Badges or {} do
			local v = if badge.At == "tip" then tip elseif badge.At == "root" then root else core
			local bb = SpearVFXKit.billboard(badge.Atlas, badge.Quad, badge.Size, v, {
				Brightness = badge.Bright or 2,
				Color = badge.Color,
				Transparency = badge.Alpha or 0.2,
				CamOffset = Vector3.new(0, 0, badge.Back or -0.2),
			})
			table.insert(list, { bb = bb, p = badge })
		end
		local dict = {}
		for i, ribbon2 in idle.Ribbons or {} do
			if i > (idle.MobileRibbons or 1) and SpearVFXKit.Mobile then
				break
			end
			local clone2 = table.clone(ribbon2)
			clone2.Z0 = clone2.Z0 or g.butt - 0.4
			clone2.Z1 = clone2.Z1 or -g.tip + 0.3
			dict[i] = ribbon(bag, handle, clone2)
		end
		local list2 = {}
		for _, orbiter in idle.Orbiters or {} do
			local clone2 = table.clone(orbiter)
			clone2.Z = clone2.Z or g.zc
			if SpearVFXKit.Mobile then clone2.N = math.max(2, math.floor(clone2.N / 2)) end
			table.insert(list2, orbiters(bag, handle, clone2))
		end
		if idle.Extra then idle.Extra(data, Batch3Engine) end

		local startTime = os.clock()
		local count = 0
		local breathPeriod = idle.BreathPeriod or 2.6
		local function step()
			count += 1
			local elapsed = os.clock() - startTime
			for _, mover in data.movers do
				mover(elapsed)
			end
			if FxClock.Skip3(count) and far(handle) then
				return
			end
			local v = math.sin(elapsed * (2 * math.pi) / breathPeriod) * 0.5 + 0.5
			if idle.BreathSharp then v ^= idle.BreathSharp end
			animateAura(data2, elapsed, beat)
			for _, item in list do
				item.bb.img.Rotation = (item.p.Spin or 20) * elapsed
				if item.p.Pulse then
					local v2 = 1 + item.p.Pulse * math.sin(elapsed * (2 * math.pi) / (item.p.PulsePeriod or 1.8))
					item.bb.img.Size = UDim2.fromScale(v2, v2)
				end
			end
			for _, v2 in dict do
				v2:Update(elapsed)
			end

			for _, item in list2 do
				item:Update(elapsed)
			end
			for _, update in data.updates do
				update(elapsed, v)
			end
		end
		bag:add(FxClock.Connect(step))
		step()
		local functions = {}
		function functions:Update() end
		function functions:Destroy()
			bag:destroy()
		end
		return functions
	end

	function functions.StartFlight(object, full)
		local g = geom(object)
		if not g then return nil end
		local handle = g.handle
		local bag = SpearVFXKit.bag()
		local flight = options.Flight or {}
		local spread = if full then 1 else 0.55
		local scale = object:GetScale()
		local z = g.butt + (if full then flight.Length or 9 else 2.2)
		local att = bag:add(SpearVFXKit.att(handle, "B3FHead", Vector3.new(0, 0, g.zc)))
		local tail = bag:add(SpearVFXKit.att(handle, "B3FTail", Vector3.new(0, 0, z)))
		local tip = bag:add(SpearVFXKit.att(handle, "B3FTip", Vector3.new(0, 0, -g.tip + 0.1)))
		local state = {
			g = g,
			handle = handle,
			bag = bag,
			C = colors,
			head = att,
			tail = tail,
			tip = tip,
			spread = spread,
			full = full,
			fx = SpearVFXKit.effects(),
			updates = {},
			movers = {},
			k = 1,
		}
		local positions = { head = att.Position, tail = tail.Position, tip = tip.Position }

		aura(state, { EdgeColor = flight.EdgeColor, Flow = 2 }, "flight")
		local v = if full then 0 else 0.3
		local width0, width0_2 = (flight.StreamW or 2.1) * spread, (flight.BodyW or 0.95) * spread
		local beam = SpearVFXKit.beam(att, tail, {
			Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(0, colors.hot, 0.4, colors.main, 1, colors.deep), Width0 = width0, Width1 = 0.05,
			Transparency = ns(0, 1, 0.08, v + 0.1, 0.55, v + 0.4, 1, 1), Brightness = flight.StreamBright or 2.8, Segments = 14, ZOffset = -0.1,
		})
		local beam2 = SpearVFXKit.beam(tip, tail, {
			Texture = flight.BodyTex or Batch3Engine.Tex.Current, Color = flight.BodyColor
				or cs(0, colors.white or colors.hot, 0.3, colors.hot, 1, colors.main),
			Width0 = width0_2, Width1 = 0.02,
			Transparency = ns(0, 1, 0.07, v + 0.05, 0.7, v + 0.4, 1, 1), Brightness = 3, Segments = 16, TextureSpeed = -3.2, TextureLength = 2.2,
			TextureMode = Enum.TextureMode.Wrap, LightEmission = flight.BodyLE,
		})
		SpearVFXKit.beam(tip, tail, {
			Texture = Batch3Engine.Tex.Current, Color = cs(0, colors.white or colors.hot, 1, colors.hot), Width0 = 0.3
				* (flight.ThreadW or 1),
			Width1 = 0,
			Transparency = ns(0, 1, 0.08, 0, 0.8, 0.3, 1, 1), Brightness = 3.2, Segments = 12, TextureSpeed = -4.5, TextureLength = 1.4, TextureMode = Enum.TextureMode.Wrap,
			ZOffset = 0.05,
		})
		local billboard = SpearVFXKit.billboard(
			SpearVFXKit.Tex.GlowSoft,
			nil,
			math.clamp(g.hw / 1.12, 0.6, 1) * 3.8,
			att,
			{ Brightness = 2.6, Color = colors.main, Transparency = v + 0.18 }
		)
		SpearVFXKit.billboard(SpearVFXKit.Tex.GlowSoft, nil, math.clamp(g.hw / 1.12, 0.6, 1) * 1.6, att, {
			Brightness = 3,
			Color = colors.hot,
			Transparency = 0,
		})
		local billboard2 = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, 1.6, tip, {
			Brightness = 3.2,
			Color = colors.white or colors.hot,
			Transparency = 0.1,
		})
		state.flare0 = math.clamp(g.hw / 1.12, 0.6, 1) * 3.8
		local light = if SpearVFXKit.Mobile then nil else SpearVFXKit.light(att, colors.main, 12, 2)
		addEmitters(flight.Emitters, { core = att, head = att, tip = tip, tail = tail })
		local dict = {}
		for i, ribbon2 in flight.Ribbons or {} do
			if i > (flight.MobileRibbons or 1) and SpearVFXKit.Mobile then
				break
			end
			local clone = table.clone(ribbon2)
			clone.Z0 = clone.Z0 or -g.tip + 0.4
			clone.Z1 = clone.Z1 or z
			local radius = clone.Radius or 0.6
			if type(radius) == "function" then
				function clone.Radius(value, p)
					return radius(value, p) * spread
				end
			else
				clone.Radius = radius * spread
			end
			clone.Width *= full and 1 or 0.7
			dict[i] = ribbon(bag, handle, clone)
		end
		if flight.Extra then flight.Extra(state, Batch3Engine) end
		local now = os.clock()
		local class = {}
		function class:Update(now2)
			local timeLeft = (now2 or os.clock()) - now
			local ratio = object:GetScale() / scale
			state.k = ratio
			att.Position = positions.head * ratio
			tail.Position = positions.tail * ratio
			tip.Position = positions.tip * ratio
			local v = if flight.Flicker then (if math.random() < flight.Flicker then 0.35 else 1) else 1
			beam.Width0 = width0 * ratio * (math.sin(timeLeft * 12) * 0.15 + 0.85) * v
			beam2.Width0 = width0_2 * ratio * v
			billboard.gui.Size = UDim2.fromScale(state.flare0 * ratio, state.flare0 * ratio)
			billboard2.img.Rotation = timeLeft * 160
			if light then light.Brightness = (math.sin(timeLeft * 9) * 0.8 + 1.6) * v end
			for _, v2 in dict do
				v2:Update(timeLeft, ratio)
			end
			for _, mover in state.movers do
				mover(timeLeft)
			end
			for _, update in state.updates do
				update(timeLeft, ratio)
			end
		end
		function class:Stop()
			bag:destroy()
		end
		class:Update(now)
		return class
	end

	function functions.Impact(_, ground, value: number?)
		local impact = options.Impact or {}
		local duration = impact.Duration or 2.6
		local delay = impact.Delay or 0
		local random = Random.new(value or 0)
		local folder = Instance.new("Folder")
		folder.Name = (options.Name or "Batch3") .. "Impact"
		folder.Parent = SpearVFXKit.effects()
		Debris:AddItem(folder, duration / SpearVFXKit.TimeScale + 0.8)
		local anchor = SpearVFXKit.part("Anchor", Vector3.new(0.2, 0.2, 0.2), SpearVFXKit.groundCF(ground, 0), folder)
		local origin = SpearVFXKit.att(anchor, "Origin", Vector3.new(0, 0.5, 0))
		local light = SpearVFXKit.light(origin, colors.main, impact.LightRange or 12, 0)
		local spin = random:NextNumber(0, 2 * math.pi)
		local v = {
			ground = ground,
			folder = folder,
			anchor = anchor,
			origin = origin,
			rng = random,
			C = colors,
			spin = spin,
			steps = {},
		}
		local function burst(p)
			local clone = table.clone(p)
			local sum = (clone.Delay or 0) + delay
			clone.Delay = nil
			if sum > 0 then
				task.delay(sum / SpearVFXKit.TimeScale, function()
					if folder.Parent then SpearVFXKit.emitter(origin, clone) end
				end)
			else
				SpearVFXKit.emitter(origin, clone)
			end
		end
		burst({
			Name = "Flash", Texture = SpearVFXKit.Tex.GlowSoft, Color = cs(colors.hot), Burst = 2, Size = ns(0, impact.FlashSize or 7, 1, 2),
			Transparency = ns(0, 0.05, 1, 1), Lifetime = newNumberRange(0.18, 0.26), Brightness = 2,
		})
		local billboard = SpearVFXKit.billboard(SpearVFXKit.Tex.Star4, nil, impact.StarSize or 6, origin, {
			Brightness = 2.6,
			Color = colors.hot,
			Transparency = 1,
		})
		local glyphs = {}
		for i = 1, if SpearVFXKit.Mobile then math.min(2, impact.Rings or 2) else impact.Rings or 2 do
			local color
			if impact.RingColors then
				color = impact.RingColors[(i - 1) % #impact.RingColors + 1]
			elseif i % 2 == 0 then
				color = colors.hot
			else
				color = colors.main
			end
			glyphs[i] = SpearVFXKit.glyph(
				impact.RingTex or SpearVFXKit.Tex.Ring,
				nil,
				(impact.RingSize or 14) * (1 - (i - 1) * 0.14),
				folder,
				{
					CFrame = SpearVFXKit.groundCF(ground, i * 0.012 + 0.05),
					Brightness = 2.2,
					Color = color,
					Transparency = 1,
					ZOffset = i * 0.1,
				}
			)
		end
		local dict = {}
		for i, sigil in impact.Sigils or {} do
			dict[i] = {
				p = sigil,
				g = SpearVFXKit.glyph(sigil.Atlas, sigil.Quad, sigil.Size, folder, {
					CFrame = SpearVFXKit.groundCF(ground, 0.04 + i * 0.008), Brightness = sigil.Bright or 2,
					Color = sigil.Color or colors.main, Transparency = 1, ZOffset = 0.05 * i,
				}),
			}
		end
		for _, burst2 in impact.Bursts or {} do
			if burst2.Mobile ~= false or not SpearVFXKit.Mobile then
				local clone = table.clone(burst2)
				clone.Mobile = nil
				burst(clone)
			end
		end
		local beam
		if impact.Pillar then
			local att = SpearVFXKit.att(anchor, "Sky", Vector3.new(0, impact.Pillar.Height or 14, 0))
			beam = SpearVFXKit.beam(att, origin, {
				Texture = SpearVFXKit.Tex.BeamSoft,
				Color = cs(0, colors.hot, 1, impact.Pillar.Color or colors.main),
				Width0 = 0,
				Width1 = 0,
				Transparency = ns(0, 0.3, 1, 0.1),
				Brightness = impact.Pillar.Bright or 2.4,
				Segments = 12,
			})
		end
		if impact.Extra then impact.Extra(v, Batch3Engine) end
		SpearVFXKit.run(duration, function(p)
			local difference = p - delay
			if difference < 0 then
				light.Brightness = (impact.PreLight or 0) * seg(p, 0, delay)
			else
				light.Brightness = (impact.LightPeak or 4) * seg(difference, 0, 0.04) * (1 - seg(difference, 0.04, 0.7))
					+ 1.2 * (1 - seg(difference, 0.7, duration * 0.8))
			end
			local product = SpearVFXKit.outBack(seg(difference, 0, 0.18)) * (1 - seg(difference, 0.25, 0.6))
			billboard.img.Size = UDim2.fromScale(product, product)
			billboard.img.ImageTransparency = if difference < 0.01 then 1 else lerp(0.05, 1, seg(difference, 0.25, 0.6))
			billboard.img.Rotation = p * 60
			for i, glyph in glyphs do
				local product2 = (i - 1) * (impact.RingGap or 0.12)
				local ringTime = impact.RingTime or 0.75
				SpearVFXKit.setGlyph(
					glyph,
					lerp(0.08, 1, SpearVFXKit.outQuad(seg(difference, product2, product2 + ringTime))),
					if product2 > difference then 1 else lerp(
						0.05,
						1,
						seg(difference, product2 + 0.08, product2 + ringTime)
					),
					spin * 57 + difference * 30 * (i % 2 == 0 and -1 or 1)
				)
			end
			for _, v2 in dict do
				local p2 = v2.p
				local delay2 = p2.Delay or 0.02
				local result = SpearVFXKit.outCubic(seg(difference, delay2, delay2 + (p2.Draw or 0.38)))
				local seg2 = seg(difference, p2.Hold or duration * 0.55, p2.Out or duration * 0.95)
				SpearVFXKit.setGlyph(
					v2.g,
					lerp(p2.From or 0.4, p2.To or 1, result),
					if delay2 > difference then 1 else lerp(lerp(1, p2.Alpha or 0.05, result), 1, seg2),
					spin * 57 + (p2.Spin or 20) * difference
				)
			end
			if beam then
				local product2 = (impact.Pillar.Width or 1.6)
					* SpearVFXKit.outCubic(seg(difference, 0.03, 0.16))
					* (1 - SpearVFXKit.inQuad(seg(difference, 0.5, 1.1)))
				beam.Width0, beam.Width1 = product2 * 1.3, product2 * 0.5
			end
			for _, step in v.steps do
				step(p)
			end
		end, function() folder:Destroy() end)
		return duration
	end

	return functions
end

return Batch3Engine