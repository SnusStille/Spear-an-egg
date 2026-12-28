local TweenService = game:GetService("TweenService")

local DivineFx = {}

DivineFx.SPARK = "rbxasset://textures/particles/sparkles_main.dds"
DivineFx.SMOKE = "rbxasset://textures/particles/smoke_main.dds"

function DivineFx.clamp01(x): number
	return math.clamp(x, 0, 1)
end
function DivineFx.smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
function DivineFx.seg(p, p2, p3): number
	return math.clamp((p - p2) / (p3 - p2), 0, 1)
end
function DivineFx.lerp(a, b, t)
	return a + (b - a) * t
end

function DivineFx.part(parent, items)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for k, item in pairs(items) do
		part[k] = item
	end
	part.Parent = parent
	return part
end

function DivineFx.nseq(list): NumberSequence
	local numberSequenceKeypoints = {}
	for i = 1, #list, 2 do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(list[i], list[i + 1]))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

function DivineFx.tween(divineFlash, duration: number, goal, quad, p)
	local tween = TweenService:Create(
		divineFlash,
		TweenInfo.new(duration, quad or Enum.EasingStyle.Quad, p or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end

function DivineFx.emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Rate = 0
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end

function DivineFx.burst(parent, cframe: CFrame, size: Vector3, count: number, items, duration: number)
	local part = DivineFx.part(parent, { Name = "DivineBurst", Transparency = 1, Size = size, CFrame = cframe })
	local particleEmitter = DivineFx.emitter(part, items)
	particleEmitter:Emit(count)

	task.delay(duration, function()
		if not DivineFx.Hold then part:Destroy() end
	end)
	return particleEmitter
end

function DivineFx.flash(parent, backgroundColor: Color3, p: number, duration: number, zIndex: number?)
	local divineFlash = Instance.new("Frame")
	divineFlash.Name = "DivineFlash"
	divineFlash.BorderSizePixel = 0
	divineFlash.Size = UDim2.fromScale(1, 1)
	divineFlash.BackgroundColor3 = backgroundColor
	divineFlash.BackgroundTransparency = 1 - p
	divineFlash.ZIndex = zIndex or 40
	divineFlash.Parent = parent
	DivineFx.tween(
		divineFlash,
		duration,
		{ BackgroundTransparency = 1 },
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)
	task.delay(duration + 0.05, function() divineFlash:Destroy() end)
end

function DivineFx.hoop(parent, options)
	options = options or {}
	local host = DivineFx.part(parent, {
		Name = options.name or "DivineHoop",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
	})
	local v = { host = host, atts = {}, layers = {}, alpha = -1, r = -1, w = -1 }
	for i = 0, 3 do
		local attachment = Instance.new("Attachment")
		attachment.Parent = host
		v.atts[i] = attachment
	end
	local function layer(mul: number, color: Color3, base: number, zOffset: number)
		local layer2 = { mul = mul, base = base, beams = {} }
		for i = 0, 3 do
			local beam = Instance.new("Beam")
			beam.Attachment0 = v.atts[i]
			beam.Attachment1 = v.atts[(i + 1) % 4]
			beam.Segments = options.segments or 14
			beam.FaceCamera = options.flat ~= true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Color = ColorSequence.new(color)
			beam.Transparency = NumberSequence.new(1)
			beam.ZOffset = zOffset
			beam.Enabled = false
			beam.Parent = host
			layer2.beams[i + 1] = beam
		end
		table.insert(v.layers, layer2)
	end
	layer(options.glow or 3.4, options.color or Color3.fromRGB(255, 196, 70), options.glowBase or 0.78, 0)
	layer(1, options.core or Color3.fromRGB(255, 244, 205), options.coreBase or 0.05, 0.06)

	function v:set(cframe: CFrame?, r: number, w: number, alpha: number)
		if cframe then host.CFrame = cframe end
		if math.abs(r - self.r) > 0.01 then
			self.r = r
			local curveSize = r * 0.5523
			for i = 0, 3 do
				local angle = i * math.pi / 2
				local vector3 = Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
				local vector3_2 = Vector3.new(-math.sin(angle), 0, math.cos(angle))

				self.atts[i].CFrame = CFrame.fromMatrix(
					vector3,
					vector3_2,
					if options.flat then Vector3.new(math.cos(angle), 0, math.sin(angle)) else Vector3.yAxis
				)
			end
			for _, layer2 in ipairs(self.layers) do
				for _, beam in ipairs(layer2.beams) do
					beam.CurveSize0 = curveSize
					beam.CurveSize1 = curveSize
				end
			end
		end
		if math.abs(w - self.w) > 0.01 then
			self.w = w
			for _, layer2 in ipairs(self.layers) do
				for _, beam in ipairs(layer2.beams) do
					beam.Width0 = w * layer2.mul
					beam.Width1 = w * layer2.mul
				end
			end
		end
		alpha = math.clamp(alpha, 0, 1)
		if math.abs(alpha - self.alpha) > 0.004 then
			self.alpha = alpha
			local enabled = alpha > 0.01
			for _, layer2 in ipairs(self.layers) do
				local numberSequence = NumberSequence.new(1 - alpha * (1 - layer2.base))
				for _, beam in ipairs(layer2.beams) do
					beam.Enabled = enabled
					if enabled then beam.Transparency = numberSequence end
				end
			end
		end
	end
	function v:hide()
		if self.alpha > 0 then self:set(nil, math.max(self.r, 0.1), math.max(self.w, 0.1), 0) end
	end
	function v:destroy()
		host:Destroy()
	end
	return v
end

local class = {}
class.__index = class
function DivineFx.waves(parent, count: number, options)
	local self = setmetatable({ list = {} }, class)
	for i = 1, count do
		self.list[i] = { hoop = DivineFx.hoop(parent, options), t0 = -100, dur = 1 }
	end
	return self
end
function class:spawn(
	t0: number,
	cf: CFrame,
	r0: number,
	r1: number,
	dur: number,
	w0: number,
	w1: number?,
	value: number?
)
	local item = self.list[1]
	for _, item2 in ipairs(self.list) do
		if t0 >= item2.t0 + item2.dur then
			item = item2
			break
		end

		if item2.t0 < item.t0 then item = item2 end
	end
	item.t0 = t0
	item.dur = dur
	item.cf = cf
	item.r0 = r0
	item.r1 = r1
	item.w0 = w0
	item.w1 = w1 or 0.2
	item.a = value or 1
end
function class:step(dt: number)
	for _, item in ipairs(self.list) do
		local ratio = (dt - item.t0) / item.dur
		if ratio >= 0 and ratio < 1 and item.cf then
			local remaining = 1 - (1 - ratio) ^ 3
			item.hoop:set(
				item.cf,
				item.r0 + (item.r1 - item.r0) * remaining,
				item.w0 + (item.w1 - item.w0) * remaining,
				item.a * (1 - ratio) ^ 1.5
			)
		else
			item.hoop:hide()
		end
	end
end
function class:clear()
	for _, item in ipairs(self.list) do
		item.t0 = -100
		item.hoop:hide()
	end
end
function class:destroy()
	for _, item in ipairs(self.list) do
		item.hoop:destroy()
	end
	self.list = {}
end

function DivineFx.bolt(parent, segs: number, p: number, p2: number, color: Color3, color2: Color3)
	local v = { atts = {}, coreB = {}, glowB = {}, segs = segs, untilT = 0, nextJag = 0, on = false }
	for i = 0, segs do
		local attachment = Instance.new("Attachment")
		attachment.Parent = parent
		v.atts[i] = attachment
	end
	for i = 1, segs do
		local ratio, fraction = (i - 1) / segs, i / segs
		local function beam(p: number, color: Color3, zOffset: number)
			local beam2 = Instance.new("Beam")
			beam2.Attachment0 = v.atts[i - 1]
			beam2.Attachment1 = v.atts[i]
			beam2.FaceCamera = true
			beam2.Segments = 1
			beam2.LightEmission = 1
			beam2.LightInfluence = 0
			beam2.Width0 = p * (1 - ratio * 0.5)
			beam2.Width1 = p * (1 - fraction * 0.5)
			beam2.Color = ColorSequence.new(color)
			beam2.ZOffset = zOffset
			beam2.Enabled = false
			beam2.Parent = parent
			return beam2
		end
		v.glowB[i] = beam(p2, color2, 0)
		v.coreB[i] = beam(p, color, 0.1)
	end
	function v:set(vector3: Vector3, vector3_2: Vector3, object: Random, p: number, p3: number)
		local difference = vector3_2 - vector3
		local magnitude = difference.Magnitude
		if magnitude < 0.05 then
			self:hide()
			return
		end
		local unit = difference.Unit
		local cross = unit:Cross(Vector3.yAxis)
		if cross.Magnitude < 0.1 then cross = unit:Cross(Vector3.xAxis) end
		cross = cross.Unit
		local unit2 = unit:Cross(cross).Unit
		for i = 0, self.segs do
			local ratio = i / self.segs
			local worldPosition = vector3 + difference * ratio
			if i > 0 and i < self.segs then
				local max = p * magnitude * math.sin(math.pi * ratio)
				worldPosition += cross * object:NextNumber(-max, max) + unit2 * object:NextNumber(-max, max)
			end
			self.atts[i].WorldPosition = worldPosition
		end
		local numberSequence = NumberSequence.new(1 - p3)
		local numberSequence2 = NumberSequence.new(1 - p3 * 0.6)
		for i = 1, self.segs do
			self.coreB[i].Transparency = numberSequence
			self.coreB[i].Enabled = true
			self.glowB[i].Transparency = numberSequence2
			self.glowB[i].Enabled = true
		end
		self.on = true
	end
	function v:hide()
		if not self.on then return end
		self.on = false
		for i = 1, self.segs do
			self.coreB[i].Enabled = false
			self.glowB[i].Enabled = false
		end
	end
	return v
end

local class2 = {}
class2.__index = class2
function DivineFx.debris(floorY: number)
	return setmetatable({ list = {}, floorY = floorY, rng = Random.new() }, class2)
end
function class2:add(part, vector3: Vector3, life: number?, g: number?)
	local rng = self.rng
	table.insert(self.list, {
		part = part, v = vector3, age = 0, life = life or 2.4, g = g or 52, hit = false,
		spin = Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8)),
	})
end
function class2:step(dt: number)
	local count = 0
	for i = #self.list, 1, -1 do
		local item = self.list[i]
		if not item.part.Parent then
			table.remove(self.list, i)
		else
			item.age += dt
			item.v += Vector3.new(0, -item.g, 0) * dt
			local cframe = (item.part.CFrame + item.v * dt)
				* CFrame.Angles(item.spin.X * dt, item.spin.Y * dt, item.spin.Z * dt)
			local y = self.floorY + item.part.Size.Y / 2
			if y > cframe.Position.Y and item.v.Y < 0 then
				if not item.hit then
					item.hit = true
					count += 1
				end
				item.v = Vector3.new(item.v.X * 0.45, -item.v.Y * 0.22, item.v.Z * 0.45)
				item.spin *= 0.5
				cframe += Vector3.new(0, y - cframe.Position.Y, 0)
			end
			item.part.CFrame = cframe
			local transparency = (item.age - (item.life - 0.5)) / 0.5
			if transparency > 0 then item.part.Transparency = math.clamp(transparency, 0, 1) end
			if item.age >= item.life then
				item.part:Destroy()
				table.remove(self.list, i)
			end
		end
	end
	return count
end
function class2:destroy()
	for _, item in ipairs(self.list) do
		pcall(function() item.part:Destroy() end)
	end
	self.list = {}
end

function DivineFx.segHitsBox(
	cframe: CFrame,
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	value: number?
): boolean
	local localPoint = cframe:PointToObjectSpace(vector3_2)
	local cframeLocalPoint = cframe:PointToObjectSpace(vector3_3)
	local product = vector3 * 0.5 * (value or 1)
	local difference = cframeLocalPoint - localPoint
	local maxValue, minValue = 0, 1
	for _, key in ipairs({ "X", "Y", "Z" }) do
		local entry, entry2, entry3 = localPoint[key], difference[key], product[key]
		if math.abs(entry2) < 1e-6 then
			if entry < -entry3 or entry > entry3 then return false end
		else
			local v, v2 = (-entry3 - entry) / entry2, (entry3 - entry) / entry2
			if v > v2 then v, v2 = v2, v end
			maxValue = math.max(maxValue, v)
			minValue = math.min(minValue, v2)
			if maxValue > minValue then return false end
		end
	end
	return true
end

function DivineFx.align(vector: Vector3, vector_2: Vector3, vector_3: Vector3, vector_4: Vector3)
	local function frame(vector: Vector3, vector_5: Vector3): CFrame
		vector = vector.Unit
		local vector_6 = vector_5 - vector * vector_5:Dot(vector)
		if vector_6.Magnitude < 0.001 then
			vector_6 = if math.abs(vector.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
			vector_6 -= vector * vector_6:Dot(vector)
		end
		vector_6 = vector_6.Unit
		return CFrame.fromMatrix(Vector3.zero, vector, vector_6, vector:Cross(vector_6))
	end
	return frame(vector_2, vector_4) * frame(vector, vector_3):Inverse()
end

return DivineFx