local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CombatFx = {}
CombatFx.TimeScale = 1
local newVector3, newCFrame, newColor3 = Vector3.new, CFrame.new, Color3.new
local color3 = newColor3(1, 1, 1)
local cframe = newCFrame(0, -4000, 0)
local tex = {
	Glow = "rbxassetid://112127736032554",
	Star = "rbxassetid://124016390931885",
	Glint = "rbxassetid://74067789537595",
	Streak = "rbxassetid://129403021329283",
	Taper = "rbxassetid://121272436360680",
	Chips = "rbxassetid://123500490261335",
	RingFlip = "rbxassetid://80823465562548",
	Ring = "rbxassetid://99388318357358",
	Puff = "rbxassetid://86287416707281",
	Energy = "rbxassetid://79600020375033",
	Arc = "rbxassetid://134219048469312",
}

CombatFx.TEX = tex

local function toned(color: Color3, value: number?): Color3
	local v = value or 0.24
	return newColor3((color.R ^ 2.2 * v) ^ 0.4545, (color.G ^ 2.2 * v) ^ 0.4545, (color.B ^ 2.2 * v) ^ 0.4545)
end
CombatFx.Toned = toned

function CombatFx.High(): boolean
	local success, result = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	return not success or result == Enum.SavedQualitySetting.Automatic or result.Value >= 4
end

local combatFx
local function folder()
	if combatFx and combatFx.Parent then return combatFx end
	combatFx = Instance.new("Folder")
	combatFx.Name = "CombatFx"
	combatFx.Parent = Workspace:FindFirstChild("Effects") or Workspace
	return combatFx
end
local function part(name: string, size: Vector3)
	local part2 = Instance.new("Part")
	part2.Name = name
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Size = size
	part2.CFrame = cframe
	part2.TopSurface, part2.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return part2
end

local list = {}
local connection
local function step()
	local now = os.clock()
	for i = #list, 1, -1 do
		local item = list[i]
		local product = (now - item.t0) * CombatFx.TimeScale
		if item.dead or product >= item.life then
			table.remove(list, i)
			if item.done then item.done() end
		elseif product >= 0 then
			item.fn(product, product / item.life)
		end
	end
	if #list == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end
local function run(life: number, fn, done, value: number?)
	local v = { t0 = os.clock() + (value or 0) / CombatFx.TimeScale, life = life, fn = fn, done = done }
	table.insert(list, v)
	connection = connection or RunService.RenderStepped:Connect(step)
	return v
end
CombatFx.Run = run
function CombatFx.ActiveCount()
	return #list
end

local function pool(callback)
	local list = {}
	local count = 0
	return {
		get = function(x: number)
			local v = table.remove(list)
			if v then return v end
			if x <= count then return nil end
			count += 1
			return callback()
		end,
		put = function(p) table.insert(list, p) end,
	}
end
local function ns(...): NumberSequence
	local args = { ... }
	local numberSequenceKeypoints = {}
	for i = 1, #args, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(args[i], args[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local pool2 = pool(function()
	local part2 = part("Ribbon", Vector3.new(0.1, 0.1, 0.1))
	part2.Transparency = 1
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = part2
	attachment2.Parent = part2
	local v = { p = part2, a0 = attachment, a1 = attachment2, b = {} }
	for i, v2 in ipairs({ { tex.Taper, 0.7, 1.6 }, { tex.Taper, 0.15, 1.25 }, { tex.Glow, 0.1, 1 } }) do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.Texture = v2[1]
		beam.TextureMode = Enum.TextureMode.Stretch
		beam.TextureLength, beam.TextureSpeed = 1, 0
		beam.LightEmission, beam.LightInfluence = v2[2], 0
		beam.Brightness = v2[3]
		beam.Segments = 18
		beam.FaceCamera = true
		beam.ZOffset = 0.2 * i
		beam.Enabled = false
		beam.Parent = part2
		v.b[i] = beam
	end
	part2.Parent = folder()
	return v
end)
local function window(time: number, time2: number, p: number): NumberSequence
	time2 = math.clamp(time2, 0.02, 1)
	time = math.clamp(time, 0, time2 - 0.015)
	local numberSequenceKeypoints = { NumberSequenceKeypoint.new(0, 1) }
	if time > 0.004 then
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1))
	end
	local time3 = time + (time2 - time) * 0.55
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time3, 1 - p * 0.55))
	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time2 - (time2 - time) * 0.08, 1 - p))
	if time2 < 0.995 then
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time2, 1))
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1))
	else
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1 - p))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function CombatFx.Ribbon(data)
	local result = pool2.get(14)
	if not result then return end
	local difference, difference2 = data.p1 - data.p0, data.p3 - data.p2
	local magnitude, magnitude2 = difference.Magnitude, difference2.Magnitude
	local v = if magnitude > 0.001 then difference.Unit else (data.p3 - data.p0).Unit
	local v2 = if magnitude2 > 0.001 then difference2.Unit else v
	local plane = data.plane or Vector3.yAxis
	local function frame(p: Vector3, p2: Vector3): CFrame
		local difference = plane - p2 * plane:Dot(p2)
		if difference.Magnitude < 0.001 then difference = Vector3.xAxis - p2 * p2.X end
		return CFrame.fromMatrix(p, p2, difference.Unit)
	end
	result.p.CFrame = newCFrame(data.p0)
	result.a0.WorldCFrame = frame(data.p0, v)
	local a1 = result.a1
	local p3 = data.p3
	a1.WorldCFrame = frame(p3, v2)
	local width = data.width or 1
	local light = data.light or color3
	local color = data.color or color3
	local beam, beam2, beam3 = result.b[1], result.b[2], result.b[3]
	for _, beam4 in ipairs(result.b) do
		beam4.CurveSize0 = magnitude
		beam4.CurveSize1 = magnitude2
		beam4.FaceCamera = data.plane == nil
		beam4.Enabled = true
	end

	beam.Width0, beam.Width1 = 0.02 * width, 0.17 * width
	beam2.Width0, beam2.Width1 = 0.06 * width, 0.8 * width
	beam3.Width0, beam3.Width1 = 0.2 * width, 1.6 * width
	local texture = data.plane and "" or tex.Energy
	beam.Texture = ""
	beam2.Texture = texture
	beam.Color = ColorSequence.new(light, light:Lerp(color3, 0.55))
	beam2.Color = ColorSequence.new(color, light)
	beam3.Color = ColorSequence.new(color)
	local dur, ease, fade = data.dur or 0.1, data.ease or 2, data.fade or 0.15
	local alpha = data.alpha or 1
	run(dur + fade, function(x)
		local time = if x < dur then (x / dur) ^ ease else 1
		local clamped = math.clamp((x - dur) / fade, 0, 1)
		local time2 = math.max(time - 0.72, clamped ^ 0.8)
		local product = alpha * (1 - clamped ^ 1.6) * math.min(1, 0.35 + x / dur)
		beam.Transparency = window(time2, time, 0.95 * product)
		beam2.Transparency = window(time2, time, 0.85 * product)
		beam3.Transparency = window(time2, time, 0.42 * product)
		beam.Width1 = 0.17 * width * (1 - clamped * 0.7)
		beam2.Width1 = 0.8 * width * (1 - clamped * 0.35)
	end, function()
		for _, v in ipairs(result.b) do
			v.Enabled = false
		end
		result.p.CFrame = cframe
		pool2.put(result)
	end, data.delay)
end

local pool3 = pool(function()
	local part2 = part("Crescent", Vector3.new(0.1, 0.1, 0.1))
	part2.Transparency = 1
	local v = { p = part2, at = {}, b = {} }
	for i = 1, 3 do
		v.at[i] = Instance.new("Attachment")
		v.at[i].Parent = part2
	end
	for i = 1, 3 do
		for j = 1, 2 do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = v.at[j], v.at[j + 1]
			beam.Texture = if i == 1 then tex.Glow else ""
			beam.TextureMode = Enum.TextureMode.Stretch
			beam.TextureLength, beam.TextureSpeed = 1, 0
			beam.LightEmission = if i == 3 then 0.7 else 0.1
			beam.LightInfluence = 0
			beam.Brightness = if i == 3 then 1.5 elseif i == 2 then 1.1 else 1
			beam.Segments = 12
			beam.FaceCamera = true
			beam.ZOffset = i * 0.25
			beam.Enabled = false
			beam.Parent = part2
			table.insert(v.b, { b = beam, layer = i, half = j })
		end
	end
	part2.Parent = folder()
	return v
end)
local function halfWindow(p: number, p2: number, p3: number, half: number): NumberSequence
	local numberSequenceKeypoints = {}
	for i = 0, 5 do
		local sum = (half - 1) * 0.5 + i / 5 * 0.5
		local value
		if sum < p - 0.001 or sum > p2 + 0.001 then
			value = 0
		else
			value = p3 * math.clamp((sum - p) / math.max(0.06, p2 - p), 0, 1) ^ 0.6
		end
		numberSequenceKeypoints[i + 1] = NumberSequenceKeypoint.new(i / 5, 1 - math.clamp(value, 0, 1))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function CombatFx.Crescent(data)
	local result = pool3.get(8)
	if not result then return end
	local radius = data.radius or 3.4
	local v = math.rad((data.span or 140) / 2)
	local unit = data.dir.Unit
	local vector = (data.side - unit * data.side:Dot(unit)).Unit
	local cross = vector:Cross(unit)
	local roll = math.rad(data.roll or 0)
	vector = vector * math.cos(roll) + cross * math.sin(roll)
	local difference = data.at - unit * radius
	local curveSize = math.tan(v / 4) * (4 / 3) * radius
	for i = 1, 3 do
		local angle = (i - 2) * v
		local position = difference + unit * (math.cos(angle) * radius) + vector * (math.sin(angle) * radius)
		local difference2 = vector * math.cos(angle) - unit * math.sin(angle)
		local vectorCross = vector:Cross(unit)
		result.at[i].WorldCFrame = CFrame.fromMatrix(position, difference2, vectorCross)
	end
	local width = data.width or 1.2
	local color = data.color
	local light = data.light or data.color
	local list = { 2.3 * width, width, 0.36 * width }
	for _, v2 in ipairs(result.b) do
		local b, b2 = v2.b, v2.b
		b.CurveSize0 = curveSize
		b2.CurveSize1 = curveSize
		v2.b.Color = ColorSequence.new(if v2.layer == 3 then light:Lerp(color3, 0.3) else color)
		v2.b.Enabled = true
	end
	local dur, fade, alpha = data.dur or 0.07, data.fade or 0.17, data.alpha or 1
	run(dur + fade, function(x)
		local v = math.clamp(x / dur, 0.05, 1) ^ 0.8
		local clamped = math.clamp((x - dur) / fade, 0, 1)
		local v2 = clamped ^ 1.3 * 0.9
		local remaining = 1 - clamped ^ 1.2 * 0.75
		for _, v3 in ipairs(result.b) do
			local product = list[v3.layer] * remaining
			local b = v3.b
			local b2 = v3.b
			local width0 = if v3.half == 1 then 0 else product
			local width1 = if v3.half == 1 then product else 0
			b.Width0 = width0
			b2.Width1 = width1
			v3.b.Transparency = halfWindow(
				v2,
				v,
				alpha * (v3.layer == 1 and 0.3 or 0.96) * (1 - clamped ^ 2.5),
				v3.half
			)
		end
	end, function()
		for _, v in ipairs(result.b) do
			v.b.Enabled = false
		end
		result.p.CFrame = cframe
		pool3.put(result)
	end, data.delay)
end

local pool4 = pool(function()
	local part2 = part("Ring", Vector3.new(1, 1, 0.05))
	part2.Transparency = 1
	local v = { p = part2, im = {} }
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Face = face
		surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surfaceGui.CanvasSize = Vector2.new(256, 256)
		surfaceGui.LightInfluence = 0
		surfaceGui.Brightness = 1.6
		surfaceGui.Enabled = false
		surfaceGui.Parent = part2
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(1, 1)
		imageLabel.Image = tex.Ring
		imageLabel.Parent = surfaceGui
		table.insert(v.im, { sg = surfaceGui, im = imageLabel })
	end
	part2.Parent = folder()
	return v
end)

function CombatFx.Ring(data)
	local result = pool4.get(12)
	if not result then return end
	result.p.CFrame = data.cf
	for _, v in ipairs(result.im) do
		v.im.ImageColor3 = data.color
		v.im.ImageTransparency = 1
		v.sg.Enabled = true
	end
	local r0, r1, alpha = data.r0 or 0.4, data.r1 or 3, data.alpha or 0.85
	run(data.life or 0.28, function(_, p)
		local remaining = 1 - (1 - p) ^ 3
		local v = 2 * (r0 + (r1 - r0) * (if data.reverse then p * p else remaining))
		result.p.Size = newVector3(v, v, 0.05)
		local imageTransparency = 1 - alpha * (if data.reverse then math.min(1, p * 3) * (1 - p ^ 4) else (1 - p) ^ 1.3)
		for _, v2 in ipairs(result.im) do
			v2.im.ImageTransparency = imageTransparency
		end
	end, function()
		for _, v in ipairs(result.im) do
			v.sg.Enabled = false
		end
		result.p.CFrame = cframe
		pool4.put(result)
	end, data.delay)
end

local pool5 = pool(function()
	local part2 = part("Column", Vector3.new(0.1, 0.1, 0.1))
	part2.Transparency = 1
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = part2
	attachment2.Parent = part2
	local b = {}
	for i = 1, 2 do
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment
		beam.Attachment1 = attachment2
		beam.FaceCamera, beam.LightEmission, beam.LightInfluence = true, 1, 0
		beam.Texture = i == 1 and "" or tex.Taper
		beam.TextureMode = Enum.TextureMode.Stretch
		beam.Segments = 2
		beam.Enabled = false
		beam.Parent = part2
		b[i] = beam
	end
	part2.Parent = folder()
	return { p = part2, a0 = attachment, a1 = attachment2, b = b }
end)
function CombatFx.Column(data)
	local result = pool5.get(5)
	if not result then return end
	result.p.CFrame = newCFrame(data.from)
	result.a0.WorldPosition, result.a1.WorldPosition = data.from, data.to
	local width = data.width or 1
	result.b[1].Color = ColorSequence.new(data.light or color3, data.color)
	result.b[2].Color = ColorSequence.new(data.color)
	for _, v in ipairs(result.b) do
		v.Enabled = true
	end
	run(data.life or 0.32, function(_, p)
		local product = math.min(1, p / 0.12) * (1 - p) ^ 1.4
		result.b[1].Width0, result.b[1].Width1 = 0.26 * width * product, 0.08 * width * product
		result.b[2].Width0, result.b[2].Width1 = 1.9 * width * (0.6 + 0.4 * p), 1.2 * width
		result.b[1].Transparency = ns(0, 1 - product, 0.7, 1 - 0.6 * product, 1, 1)
		result.b[2].Transparency = ns(0, 1 - 0.6 * product, 0.6, 1 - 0.35 * product, 1, 1)
	end, function()
		for _, v in ipairs(result.b) do
			v.Enabled = false
		end
		pool5.put(result)
	end, data.delay)
end

local list2 = {}
local list3 = {}
local count = 0

local connection2
local list4 = {}
local cframes = {}
local function shardStep(dt: number)
	dt = math.min(dt, 0.05) * CombatFx.TimeScale
	table.clear(list4)
	table.clear(cframes)
	for i = #list3, 1, -1 do
		local item = list3[i]
		item.t += dt
		local ratio = item.t / item.life
		if ratio >= 1 then
			table.remove(list3, i)
			item.p.CFrame = cframe
			table.insert(list2, item)
		elseif item.t > 0 then
			item.v = (item.v + newVector3(0, item.g, 0) * dt) * math.max(0, 1 - item.drag * dt)
			item.pos += item.v * dt
			if item.floor and item.pos.Y < item.floor then
				item.pos = newVector3(item.pos.X, item.floor, item.pos.Z)
				item.v = newVector3(item.v.X * 0.5, -item.v.Y * 0.35, item.v.Z * 0.5)
			end
			item.rot *= CFrame.fromAxisAngle(item.axis, item.w * dt)
			local remaining = if ratio > 0.55 then 1 - (ratio - 0.55) / 0.45 else 1
			if remaining < item.k - 0.08 or remaining > item.k + 0.08 then
				item.k = remaining
				item.p.Size = item.size * math.max(0.08, remaining)
			end
			table.insert(list4, item.p)
			table.insert(cframes, newCFrame(item.pos) * item.rot)
		end
	end
	if #list4 > 0 then Workspace:BulkMoveTo(list4, cframes, Enum.BulkMoveMode.FireCFrameChanged) end
	if #list3 == 0 and connection2 then
		connection2:Disconnect()
		connection2 = nil
	end
end
local random = Random.new()

function CombatFx.Shards(vector3: Vector3, unit: Vector3, count2: number, options)
	local speed = options.speed or { 8, 16 }
	local life = options.life or { 0.4, 0.7 }
	for _ = 1, count2 do
		local v = table.remove(list2)
		if not v then
			if count >= 64 then return end
			count += 1
			local part2 = part("Shard", Vector3.new(0.2, 0.2, 0.2))
			part2.Parent = folder()
			v = { p = part2 }
		end
		local unitVector = random:NextUnitVector()
		local sum = unit * (1 - options.spread) + unitVector * options.spread
		local unit2 = if sum.Magnitude > 0.001 then sum.Unit else unit
		local number = random:NextNumber(0.7, 1.35)
		v.size = (options.size or Vector3.new(0.18, 0.18, 0.18)) * number
		v.v = unit2 * random:NextNumber(speed[1], speed[2])
		v.pos = vector3 + unitVector * (options.jitter or 0.15)
		v.rot = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		v.axis = random:NextUnitVector()
		v.w = random:NextNumber(0.5, 1) * (options.spin or 12)
		v.g, v.drag, v.floor = options.g or -45, options.drag or 1.2, options.floor
		v.t, v.life, v.k = -random:NextNumber(0, options.stagger or 0.02), random:NextNumber(life[1], life[2]), 1
		local p = v.p
		p.Shape = if options.ball then Enum.PartType.Ball else Enum.PartType.Block
		if random:NextNumber() < (options.neon or 0.5) then
			p.Material = Enum.Material.Neon
		else
			p.Material = Enum.Material.SmoothPlastic
		end
		local color = options.colors[random:NextInteger(1, #options.colors)]
		p.Color = if p.Material == Enum.Material.Neon then toned(color, 0.3) else color
		p.Size = v.size
		p.Transparency = options.transparency or 0
		table.insert(list3, v)
	end
	connection2 = connection2 or RunService.RenderStepped:Connect(shardStep)
end

local list5 = ({})
local v = 0

local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Enabled, particleEmitter.Rate = false, 0
	particleEmitter.LightInfluence = 0
	particleEmitter.EmissionDirection = Enum.NormalId.Front
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end
local function newHost()
	local part2 = part("ImpactHost", Vector3.new(0.2, 0.2, 0.2))
	part2.Transparency = 1
	local host = { p = part2 }
	host.glow = emitter(part2, {
		Texture = tex.Glow,
		LightEmission = 0.15,
		Lifetime = NumberRange.new(0.13, 0.17),
		Speed = NumberRange.new(0),
		ZOffset = 0.6,
		LockedToPart = true,
	})
	host.star = emitter(part2, {
		Texture = tex.Star,
		LightEmission = 1,
		Lifetime = NumberRange.new(0.08, 0.1),
		Speed = NumberRange.new(0),
		ZOffset = 0.9,
		Rotation = NumberRange.new(-25, 25),
		Brightness = 1.2,
	})
	host.flip = emitter(part2, {
		Texture = tex.RingFlip, LightEmission = 0.2, Lifetime = NumberRange.new(0.26, 0.3), Speed = NumberRange.new(0), ZOffset = 0.7, Rotation = NumberRange.new(0, 360),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	})
	host.spark = emitter(part2, {
		Texture = tex.Streak, LightEmission = 0.35, Lifetime = NumberRange.new(0.12, 0.27), Speed = NumberRange.new(17, 38), SpreadAngle = Vector2.new(34, 34),
		Drag = 6, Acceleration = Vector3.new(0, -30, 0),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Brightness = 1.6, Squash = ns(0, 1.4, 1, 0.6),
	})
	host.chip = emitter(part2, {
		Texture = tex.Chips, LightEmission = 0.55, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(9, 19), SpreadAngle = Vector2.new(48, 48),
		Drag = 2, Acceleration = Vector3.new(0, -52, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-500, 500), Size = ns(0, 0.42, 0.7, 0.34, 1, 0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random, FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
	})
	host.mote = emitter(part2, {
		Texture = tex.Glow, LightEmission = 0.3, Lifetime = NumberRange.new(0.5, 0.95), Speed = NumberRange.new(1.5, 5), SpreadAngle = Vector2.new(75, 75),
		Drag = 2.5, Acceleration = Vector3.new(0, 3.5, 0),
		Size = ns(0, 0.26, 0.5, 0.18, 1, 0), Transparency = ns(0, 0.1, 0.6, 0.35, 1, 1),
	})
	local pointLight = Instance.new("PointLight")
	pointLight.Shadows = false
	pointLight.Enabled = false
	pointLight.Parent = part2
	host.light = pointLight
	part2.Parent = folder()
	return host
end
local pool6 = pool(function()
	local part2 = part("Warp", Vector3.one)
	part2.Shape = Enum.PartType.Ball
	part2.Material = Enum.Material.Glass
	part2.Parent = folder()
	return part2
end)

function CombatFx.Impact(data)
	local k = math.clamp(data.k or 1, 0.4, 3)
	local high = CombatFx.High()
	v = v % 6 + 1
	local v2 = list5[v]
	if not v2 or not v2.p.Parent then
		v2 = newHost()
		list5[v] = v2
	end
	local pos = data.pos
	local out = data.out
	local color = data.color
	local light = data.light or color3

	local dir = data.dir or -out
	local difference = dir - 2 * dir:Dot(out) * out
	local unit = (difference * 0.6 + out * 0.8).Unit
	v2.p.CFrame = CFrame.lookAt(pos + out * 0.12, pos + out * 0.12 + unit)
	local isHeavy, isDual = data.class == "heavy", data.class == "dual"
	local v3 = math.sqrt(k)
	v2.glow.Color = ColorSequence.new(color)
	v2.glow.Size = ns(0, v3 * 1.1, 0.35, v3 * 2.5, 1, v3 * 3)
	v2.glow.Transparency = ns(0, 0.25, 0.4, 0.45, 1, 1)
	v2.glow:Emit(1)
	v2.star.Color = ColorSequence.new(light:Lerp(color3, 0.6), color)
	v2.star.Size = ns(0, v3 * 0.5, 0.3, (isDual and 1.2 or 1.5) * v3, 1, 0.1)
	v2.star.Transparency = ns(0, 0, 0.7, 0.15, 1, 1)
	v2.star:Emit(1)
	v2.spark.Color = ColorSequence.new(light:Lerp(color3, 0.25), color)
	v2.spark.Size = ns(0, v3 * 0.8, 0.4, v3 * 0.55, 1, 0)
	v2.spark.Transparency = ns(0, 0, 0.6, 0.15, 1, 1)
	v2.spark:Emit(math.floor((high and 11 or 6) * k * (isDual and 0.7 or 1) + 0.5))
	if not data.quiet then
		v2.flip.Color = ColorSequence.new(color:Lerp(light, 0.35), color)
		v2.flip.Size = ns(0, v3 * 1.5, 1, (isHeavy and 4.6 or 3.1) * v3)
		v2.flip.Transparency = ns(0, 0.35, 0.5, 0.55, 1, 1)
		v2.flip:Emit(1)
		if high then
			v2.chip.Color = ColorSequence.new(data.chip or color, color)
			v2.chip:Emit(math.floor((isHeavy and 7 or 4) * k + 0.5))
			v2.mote.Color = ColorSequence.new(light, color)
			v2.mote:Emit(math.floor(k * 3 + 0.5))
		end
	end

	CombatFx.Ring({
		cf = CFrame.lookAt(pos + out * 0.1, pos + out),
		color = light,
		r0 = 0.25,
		r1 = (isHeavy and 2.7 or isDual and 1.5 or 1.9) * v3,
		life = if isHeavy then 0.34 else 0.26,
		alpha = 0.9,
	})
	if (isHeavy or k >= 1.35) and not data.quiet then
		CombatFx.Ring({
			cf = CFrame.lookAt(pos + out * 0.16, pos + out),
			color = color,
			r0 = 0.4,
			r1 = (isHeavy and 4.2 or 3) * v3,
			life = 0.4,
			alpha = 0.6,
			delay = 0.045,
		})
		if high then
			local result = pool6.get(3)
			if result then
				result.Color = light
				local product = (isHeavy and 5.2 or 3.8) * v3
				run(0.17, function(_, p)
					local v = 0.6 + product * (1 - (1 - p) ^ 2)
					result.Size = newVector3(v, v, v)
					result.CFrame = newCFrame(pos + out * 0.3)
					result.Transparency = 0.55 + 0.45 * p
				end, function()
					result.CFrame = cframe
					pool6.put(result)
				end)
			end
		end
	end
	local light2 = v2.light
	light2.Color = color
	light2.Range = k * 3 + 7
	light2.Enabled = true
	local v4 = math.min(k, 2) * 1.1
	v2.lt = (v2.lt or 0) + 1
	local lt = v2.lt
	run(0.2, function(_, p)
		if v2.lt == lt then light2.Brightness = v4 * (1 - p) ^ 1.5 end
	end, function()
		if v2.lt == lt then light2.Enabled = false end
	end)
end

function CombatFx.Finisher(data)
	local n = if data.n >= 50 then 5 else data.n
	local high = CombatFx.High()
	local cframe = CFrame.lookAt(data.floor + Vector3.new(0, 0.12, 0), data.floor + Vector3.yAxis)
	local function hue(x: number)
		return if data.n >= 50 then Color3.fromHSV(x * 0.19 % 1, 0.8, 1) else data.color
	end
	for i = 1, if data.n >= 50 then 5 elseif data.n >= 3 then 3 else 2 do
		CombatFx.Ring({
			cf = cframe + newVector3(0, i * 0.03, 0),
			color = if i == 1 and data.n < 50 then data.light else hue(i),
			r0 = 1.5,
			r1 = 6.4 + 1.1 * n,
			life = i * 0.05 + 0.42,
			alpha = 0.95,
			delay = (i - 1) * 0.045,
		})
	end
	CombatFx.Ring({
		cf = CFrame.lookAt(data.pos - data.dir * 0.25, data.pos - data.dir),
		color = data.light,
		r0 = 0.6,
		r1 = 2.6 + 0.6 * n,
		life = 0.3,
		alpha = 0.9,
	})
	if not high then return end
	CombatFx.Column({
		from = newVector3(data.pos.X, data.floor.Y, data.pos.Z),
		to = newVector3(data.pos.X, data.floor.Y + 7 + 2 * n, data.pos.Z),
		color = data.color,
		light = data.light,
		width = 0.8 + 0.28 * n,
		life = 0.36,
	})
	local colors = if data.n >= 50 then { hue(0), hue(1), hue(2), hue(3), hue(4) } else { data.color, data.light }
	CombatFx.Shards(data.pos - data.dir * 0.4, (-data.dir + Vector3.new(0, 0.9, 0)).Unit, 6 + 4 * n, {
		colors = colors,
		size = Vector3.new(0.3, 0.3, 0.3),
		speed = { 14, 30 },
		spread = 0.42,
		life = { 0.5, 0.9 },
		neon = 0.7,
		floor = data.floor.Y + 0.1,
		spin = 14,
	})
	if data.n >= 50 then
		for i = 1, 4 do
			CombatFx.Crescent({
				at = data.pos,
				dir = data.dir,
				side = data.side * (i % 2 == 0 and 1 or -1),
				roll = i * 36 + -70,
				radius = i * 0.4 + 4.4,
				span = 160,
				width = 1.9,
				color = hue(i),
				light = hue(i):Lerp(color3, 0.5),
				dur = 0.07,
				fade = 0.26,
				delay = i * 0.03,
			})
		end
	end
end

function CombatFx.Glint(_, position: Vector3, color: Color3, p: number)
	v = v % 6 + 1
	local v2 = list5[v]
	if not v2 or not v2.p.Parent then
		v2 = newHost()
		list5[v] = v2
	end
	v2.p.CFrame = newCFrame(position)
	v2.star.Color = ColorSequence.new(color3, color)
	v2.star.Size = ns(0, 0, 0.45, p, 1, 0)
	v2.star.Transparency = ns(0, 0, 1, 0.2)
	v2.star:Emit(1)
end

local function onGone(instance, callback)
	local flag = false
	local function go()
		if not flag then
			flag = true
			callback()
		end
	end
	instance.Destroying:Connect(go)
	instance.AncestryChanged:Connect(function()
		task.delay(1, function()
			if not instance:IsDescendantOf(game) then
				go()
			end
		end)
	end)
end

local object = setmetatable({}, { __mode = "k" })
function CombatFx.Ghost(instance, p, cframe2: CFrame, color: Color3, value: number?, value2: number?)
	local v = object[instance]
	if not v then
		v = { i = 0, list = {} }
		local parts = {}
		for _, part2 in ipairs(instance:GetDescendants()) do
			if part2:IsA("BasePart") and part2.Transparency < 0.95 then
				table.insert(parts, part2)
			end
		end
		table.sort(parts, function(a, b) return a.Size.Magnitude > b.Size.Magnitude end)
		for i = 1, 3 do
			local list = {}
			for j = 1, math.min(3, #parts) do
				local spearGhost = parts[j]:Clone()
				for _, child in ipairs(spearGhost:GetChildren()) do
					child:Destroy()
				end
				spearGhost.Name = "SpearGhost"
				spearGhost.Anchored = true
				spearGhost.CanCollide = false
				spearGhost.CanQuery = false
				spearGhost.CanTouch = false
				spearGhost.CastShadow = false
				spearGhost.Massless = true
				if spearGhost:IsA("MeshPart") then spearGhost.TextureID = "" end
				spearGhost.Material = Enum.Material.Neon
				spearGhost.LocalTransparencyModifier = 0
				spearGhost.Transparency = 1
				spearGhost.Parent = folder()
				list[j] = { p = spearGhost, rel = p.CFrame:ToObjectSpace(parts[j].CFrame) }
			end
			v.list[i] = list
		end
		object[instance] = v
		onGone(instance, function()
			if object[instance] == v then object[instance] = nil end
			for _, list in ipairs(v.list) do
				for _, item in ipairs(list) do
					item.p:Destroy()
				end
			end
		end)
	end
	v.i = v.i % #v.list + 1
	local list = v.list[v.i]
	for _, item in ipairs(list) do
		item.p.CFrame = cframe2 * item.rel
		item.p.Color = toned(color)
	end
	local v2 = value2 or 0.4
	run(value or 0.14, function(_, p)
		local transparency = 1 - v2 * (1 - p) ^ 1.5
		for _, item in ipairs(list) do
			item.p.Transparency = transparency
		end
	end, function()
		for _, item in ipairs(list) do
			item.p.Transparency = 1
			item.p.CFrame = cframe
		end
	end)
end

local object2 = setmetatable({}, { __mode = "k" })
function CombatFx.BodyGhost(instance, color: Color3, value: number?, value2: number?, value3: number?, cframe2: CFrame?)
	local v = object2[instance]
	local equippedSpear = instance:FindFirstChild("EquippedSpear")
	if v and v.spear ~= equippedSpear then
		for _, list in ipairs(v.list) do
			for _, item in ipairs(list) do
				item.p:Destroy()
			end
		end
		object2[instance] = nil
		v = nil
	end
	if not v then
		v = { i = 0, list = {}, spear = equippedSpear }
		local parts = {}
		for _, part2 in ipairs(instance:GetDescendants()) do
			if
				part2:IsA("BasePart")
				and part2.Name ~= "HumanoidRootPart"
				and part2.Transparency < 0.95
				and not part2:FindFirstAncestorWhichIsA("Tool")
			then
				table.insert(parts, part2)
			end
		end
		table.sort(parts, function(a, b) return a.Size.Magnitude > b.Size.Magnitude end)
		for i = 1, 10 do
			local list = {}
			for j = 1, math.min(18, #parts) do
				local bodyGhost = parts[j]:Clone()
				for _, specialMesh in ipairs(bodyGhost:GetChildren()) do
					if not specialMesh:IsA("SpecialMesh") then specialMesh:Destroy() end
				end
				bodyGhost.Name = "BodyGhost"
				bodyGhost.Anchored = true
				bodyGhost.CanCollide = false
				bodyGhost.CanQuery = false
				bodyGhost.CanTouch = false
				bodyGhost.CastShadow = false
				bodyGhost.Massless = true
				if bodyGhost:IsA("MeshPart") then bodyGhost.TextureID = "" end
				if instance.Name == "HuntDouble" and not instance:GetAttribute("SolidGhost") then
					bodyGhost.Material = Enum.Material.ForceField
				else
					bodyGhost.Material = Enum.Material.SmoothPlastic
				end
				if bodyGhost:IsA("MeshPart") then
					for _, child in ipairs(bodyGhost:GetChildren()) do
						child:Destroy()
					end
				end
				bodyGhost.LocalTransparencyModifier = 0
				bodyGhost.Transparency = 1
				bodyGhost.CFrame = cframe
				bodyGhost.Parent = folder()

				local isDescendant = equippedSpear ~= nil and parts[j]:IsDescendantOf(equippedSpear)
				list[j] = {
					p = bodyGhost,
					src = parts[j],
					k = if isDescendant then math.clamp(1.6 / parts[j].Size.Magnitude, 0.28, 0.7) else 1,
				}
			end
			v.list[i] = list
		end
		object2[instance] = v
		onGone(instance, function()
			if object2[instance] == v then object2[instance] = nil end
			for _, list in ipairs(v.list) do
				for _, item in ipairs(list) do
					item.p:Destroy()
				end
			end
		end)
	end
	v.i = v.i % #v.list + 1
	local list = v.list[v.i]
	for _, item in ipairs(list) do
		if item.src.Parent then
			item.p.CFrame = if cframe2 then cframe2 * item.src.CFrame else item.src.CFrame
			item.p.Color = color
			item.p.Transparency = 1
		end
	end
	local v2 = value2 or 0.55
	run(value or 0.3, function(_, p)
		local remaining = 1 - v2 * (p < 0.35 and 1 or (1 - (p - 0.35) / 0.65) ^ 1.5)
		for _, item in ipairs(list) do
			item.p.Transparency = 1 - (1 - remaining) * item.k
		end
	end, function()
		for _, item in ipairs(list) do
			item.p.Transparency = 1
			item.p.CFrame = cframe
		end
	end, value3)
end

function CombatFx.Prewarm()
	for i = 1, 6 do
		if not list5[i] then list5[i] = newHost() end
	end
	local list = {
		[1] = pool2.get(14), [2] = pool2.get(14), [3] = pool2.get(14), [4] = pool2.get(14),
	}
	for _, item in ipairs(list) do
		pool2.put(item)
	end
end

return CombatFx