local PetShowcase = {}
PetShowcase.__index = PetShowcase

local white = Color3.new(1, 1, 1)

local function clamp01(x): number
	return math.clamp(x, 0, 1)
end
local function smooth(p)
	p = clamp01(p)
	return p * p * (3 - 2 * p)
end
local function easeOutCubic(p)
	p = clamp01(p)
	return 1 - (1 - p) ^ 3
end
local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end
local function yawOf(vector: Vector3): number
	return math.atan2(-vector.X, -vector.Z)
end
local function dirOf(angle: number): Vector3
	return Vector3.new(-math.sin(angle), 0, -math.cos(angle))
end
local function wrap(x: number): number
	return (x + math.pi) % (2 * math.pi) - math.pi
end

local function inField(vector: Vector3): boolean
	return vector.Z < 4 and math.abs(vector.X) < 60
end

local function corridorDir(unit: Vector3, vector: Vector3, p: number): Vector3
	if not inField(vector) or p < 0.001 then
		return unit
	end

	local x = math.clamp(unit.X, (vector.X - 33) / p, (vector.X + 33) / p)
	x = math.clamp(x, -0.999, 0.999)
	if math.abs(x - unit.X) < 0.0001 then return unit end
	local z = if unit.Z ~= 0 then math.sign(unit.Z) else -1
	return Vector3.new(x, 0, z * math.sqrt(1 - x * x))
end

local function corridorPos(vector: Vector3, vector_2: Vector3): Vector3
	if not inField(vector_2) or math.abs(vector.X) <= 33 then
		return vector
	end
	local vector_3 = vector - vector_2
	local magnitude = flat(vector_3).Magnitude
	local x = math.clamp(vector.X, -33, 33)
	local x2 = x - vector_2.X
	local clamped = math.max(magnitude * magnitude - x2 * x2, 0)
	local z = if vector_3.Z ~= 0 then math.sign(vector_3.Z) else 1
	return Vector3.new(x, vector.Y, vector_2.Z + z * math.sqrt(clamped))
end

function PetShowcase.New(reveal, data)
	local self = setmetatable({}, PetShowcase)
	self.reveal = reveal
	self.model = reveal.model
	local vector = reveal.unitSize * reveal.finalScale
	self.H = math.max(vector.Y, 0.5)
	self.W = math.max(vector.X, vector.Z, 0.5)
	local flat2 = flat(data.view or Vector3.new(0, 0, -1))
	self.view = if flat2.Magnitude > 0.001 then flat2.Unit else Vector3.new(0, 0, -1)
	self.right = self.view:Cross(Vector3.yAxis).Unit
	self.stand = data.stand
	self.from = data.from or data.stand + Vector3.yAxis * self.H
	self.color = data.color or white
	self.folder = data.folder or reveal.fx
	self.roamR = data.roam or math.clamp(self.W * 0.75, 1.5, 9)
	self.flight = data.flight or math.clamp(math.max(0, self.from.Y - self.stand.Y) * 0.025 + 0.6, 0.6, 1)
	self.apex = math.max(self.H * 0.55, 1.6)
	self.band = data.band or { 0.14, 0.78 }
	self.liveBand = data.band ~= nil
	self.fs = math.sqrt(reveal.preset and reveal.preset.FrameScale or 1)
	self.faceYaw = yawOf(-self.view) + math.rad(data.faceYaw or 28)
	self.yaw = self.faceYaw
	self.pos = self.stand
	self.shown = -1
	self.t = 0
	self.phase = "pop"
	self.rng = Random.new()
	self.walk = { target = nil, pause = 0.5, w = 0, speed = 0 }

	self.holdAfterLand = data.holdAfterLand == true
	self.calm = data.calm == true

	self.stationary = data.stationary == true
	if self.calm then self.roamR = math.clamp(self.W * 0.45, 1, 5) end
	if data.plate then self:_makePlate(data.plate) end
	pcall(self._measurePad, self)
	return self
end

function PetShowcase:_measurePad()
	local model = self.model
	local pivot = model:GetPivot()
	local scale = math.max(model:GetScale(), 0.001)
	local cframe, size = model:GetBoundingBox()
	local ratio = pivot:PointToObjectSpace(cframe.Position) / scale
	local v = size / scale / 2
	local v2, v3 = Vector3.one * math.huge, Vector3.new(-1, -1, -1) * math.huge
	local liveBones = {}
	for _, bone in ipairs(model:GetDescendants()) do
		if bone:IsA("Bone") and not bone.Name:find("^EyeGlow") then
			table.insert(liveBones, bone)
			local ratio2 = pivot:PointToObjectSpace(bone.WorldPosition) / scale
			v2 = v2:Min(ratio2)
			v3 = v3:Max(ratio2)
		end
	end
	if #liveBones < 3 then return end
	self.liveBones = liveBones
	self.padLo = (v2 - (ratio - v)):Max(Vector3.zero)
	self.padHi = (ratio + v - v3):Max(Vector3.zero)
	pcall(self._sampleSurface, self, liveBones, pivot, scale, ratio, v)
end

local units = {}
for _, v in ipairs({
	{ 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 },
	{ 1, 1, 1 }, { 1, 1, -1 }, { 1, -1, 1 }, { 1, -1, -1 }, { -1, 1, 1 }, { -1, 1, -1 }, { -1, -1, 1 }, { -1, -1, -1 },
}) do
	table.insert(units, Vector3.new(v[1], v[2], v[3]).Unit)
end
function PetShowcase:_sampleSurface(list, cframe: CFrame, y: number, vector3: Vector3, vector: Vector3)
	local model = self.model
	local filterDescendantsInstances = {}
	local canQueries = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("MeshPart") then
			table.insert(filterDescendantsInstances, part)
			canQueries[part] = part.CanQuery
			part.CanQuery = true
		end
	end
	if #filterDescendantsInstances == 0 then return end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances

	local positions = {}
	local success = pcall(function()
		for i = 1, 3 do
			for _, v in ipairs({ -1, 1 }) do
				for j = 0, 10 do
					for k = 0, 10 do
						local v2, v3 = (j + 0.5) / 11 * 2 - 1, (k + 0.5) / 11 * 2 - 1
						local vector3_2
						if i == 1 then
							vector3_2 = Vector3.new(v * (vector.X + 1), v2 * vector.Y, v3 * vector.Z)
						elseif i == 2 then
							vector3_2 = Vector3.new(v2 * vector.X, v * (vector.Y + 1), v3 * vector.Z)
						else
							vector3_2 = Vector3.new(v2 * vector.X, v3 * vector.Y, v * (vector.Z + 1))
						end
						local worldPoint = cframe:PointToWorldSpace((vector3 + vector3_2) * y)
						local vector3_3
						if i == 1 then
							vector3_3 = Vector3.new(-v, 0, 0)
						elseif i == 2 then
							vector3_3 = Vector3.new(0, -v, 0)
						else
							vector3_3 = Vector3.new(0, 0, -v)
						end
						local v4 = (if i == 1 then vector.X elseif i == 2 then vector.Y else vector.Z) * 2 + 2
						local raycastResult = workspace:Raycast(
							worldPoint,
							cframe:VectorToWorldSpace(vector3_3) * v4 * y,
							raycastParams
						)
						if raycastResult then table.insert(positions, raycastResult.Position) end
					end
				end
			end
		end
	end)
	for part, canQuery in pairs(canQueries) do
		part.CanQuery = canQuery
	end
	if not success or #positions < 24 then return end

	local valuesByKey = {}
	for _, position in ipairs(positions) do
		local foundAttachment
		local minDistance = math.huge
		for _, attachment in ipairs(list) do
			local distance = (attachment.WorldPosition - position).Magnitude
			if distance < minDistance then
				foundAttachment = attachment
				minDistance = distance
			end
		end
		if foundAttachment then
			valuesByKey[foundAttachment] = valuesByKey[foundAttachment] or {}
			table.insert(valuesByKey[foundAttachment], foundAttachment.WorldCFrame:PointToObjectSpace(position) / y)
		end
	end
	local samples = {}
	for bone, list2 in pairs(valuesByKey) do
		local offs = {}
		local foundIndexSet = {}
		for _, unit in ipairs(units) do
			local foundIndex
			local maxDot = -math.huge
			for i, vector_2 in ipairs(list2) do
				local dot = vector_2:Dot(unit)
				if dot > maxDot then
					foundIndex = i
					maxDot = dot
				end
			end
			if foundIndex and not foundIndexSet[foundIndex] then
				foundIndexSet[foundIndex] = true
				table.insert(offs, list2[foundIndex])
			end
		end
		table.insert(samples, { bone = bone, offs = offs })
	end
	self.samples = samples
end

function PetShowcase:_livePoints()
	local model = self.model
	local pivot = model:GetPivot()
	local scale = math.max(model:GetScale(), 0.001)
	if self.samples then
		local result = {}
		local lastC = self.lastC
		for _, sample in ipairs(self.samples) do
			local bone = sample.bone
			if bone.Parent then
				local transformedWorldCFrame = bone.TransformedWorldCFrame
				table.insert(result, transformedWorldCFrame.Position)
				for _, off in ipairs(sample.offs) do
					local worldPoint = transformedWorldCFrame:PointToWorldSpace(off * scale)
					if lastC then
						local difference = worldPoint - lastC
						if difference.Magnitude > 0.001 then
							worldPoint += difference.Unit * (scale * 0.25)
						end
					end
					table.insert(result, worldPoint)
				end
			end
		end
		if #result >= 8 then return result end
	end
	local vector, vector_2 = self.padLo * scale, self.padHi * scale

	local xVector, yVector, zVector = pivot.XVector, pivot.YVector, pivot.ZVector
	local list = {}
	for _, v in ipairs({ -vector.X, vector_2.X }) do
		for _, v2 in ipairs({ -vector.Y, vector_2.Y }) do
			for _, v3 in ipairs({ -vector.Z, vector_2.Z }) do
				table.insert(list, xVector * v + yVector * v2 + zVector * v3)
			end
		end
	end

	local positions = {}
	for _, liveBone in ipairs(self.liveBones) do
		if liveBone.Parent then
			local position = liveBone.TransformedWorldCFrame.Position
			for _, item in ipairs(list) do
				table.insert(positions, position + item)
			end
		end
	end
	return positions
end

PetShowcase.FILL_Y = 0.8
PetShowcase.FILL_X = 0.74

local result
function PetShowcase:_band()
	if not self.liveBand then return self.band end
	if result == nil then
		local success, result2 = pcall(function()
			return require(script.Parent:WaitForChild("RewardCard", 2))
		end)
		result = if success and result2 and result2.LiveBand then result2 else false
	end
	if not result then return self.band end
	local success, result2 = pcall(result.LiveBand, self.band)
	return if success and type(result2) == "table" then result2 else self.band
end

function PetShowcase:_liveTarget(camera, lastDt: number)
	local list = self:_livePoints()
	if #list < 3 then
		return self.cam and self.cam.pos or camera.CFrame.Position, self.cam and self.cam.look or self.pos
	end

	local v, v2 = Vector3.one * math.huge, Vector3.new(-1, -1, -1) * math.huge
	for _, item in ipairs(list) do
		v = v:Min(item)
		v2 = v2:Max(item)
	end
	local lastC = (v + v2) / 2
	self.lastC = lastC
	local viewportSize = camera.ViewportSize
	local v3 = math.tan(math.rad(camera.FieldOfView) / 2)
	local product = v3 * (viewportSize.X / math.max(viewportSize.Y, 1))
	local result = self:_band()
	local entry, entry2 = result[1], result[2]
	local product2 = 2 * (entry2 - entry) * PetShowcase.FILL_Y
	local v4 = 2 * PetShowcase.FILL_X
	local remaining = 1 - (entry + entry2)
	self.elevWant = self.elevWant or 0.22
	self.elev = self.elev or self.elevWant
	self.elev += (self.elevWant - self.elev) * (1 - math.exp(-lastDt * 2))
	local unit = flat(self.view - self.right * 0.08).Unit
	local function basis(vector: Vector3, fitD: number)
		local corridorDir2 = corridorDir(unit, vector, fitD * math.cos(math.atan(self.elev)))
		local direction = (corridorDir2 - Vector3.yAxis * self.elev).Unit
		local cross = direction:Cross(Vector3.yAxis)
		local crossUnit = cross.Unit
		return direction, crossUnit, crossUnit:Cross(direction)
	end
	local direction = basis(lastC, self.fitD or (v2 - v).Magnitude * 1.2 + 4)
	local maxDot = 0
	for _, item in ipairs(list) do
		maxDot = math.max(maxDot, math.abs((item - lastC):Dot(direction)))
	end
	local min = maxDot + 2

	local isWalk = self.phase == "walk" or self.phase == "special"
	self.minD = if isWalk then math.max(self.minD or 0, min) else min
	local fitD = math.max(self.fitD or (v2 - v).Magnitude * 1.2 + 4, min)
	local origin = lastC
	for _ = 1, 4 do
		local direction2, unit2, v5 = basis(origin, fitD)
		local difference = origin - direction2 * fitD
		local minValue, maxValue, minValue2, maxValue2 = math.huge, -math.huge, math.huge, -math.huge
		for _, item in ipairs(list) do
			local vector = item - difference
			local dot = math.max(vector:Dot(direction2), 0.3)
			local ratio = vector:Dot(unit2) / (dot * product)
			local ratio2 = vector:Dot(v5) / (dot * v3)
			if ratio2 < minValue then minValue = ratio2 end
			if ratio2 > maxValue then maxValue = ratio2 end
			if ratio < minValue2 then minValue2 = ratio end
			if ratio > maxValue2 then maxValue2 = ratio end
		end
		local max = math.max((maxValue - minValue) / product2, (maxValue2 - minValue2) / v4)
		fitD = math.clamp(fitD * max, min, 800)
		local dot = math.max((lastC - (origin - direction2 * fitD)):Dot(direction2), 0.5)
		origin += v5 * (((maxValue + minValue) / 2 - remaining) * dot * v3)
			+ unit2 * ((maxValue2 + minValue2) / 2 * dot * product)
	end

	if self.landT then
		fitD *= 1 + 0.08 * (1 - smooth((self.t - self.landT) / 3))
	end
	if not self.fitD then
		self.fitD = fitD
	elseif not (isWalk and fitD < self.fitD) then
		self.fitD += (fitD - self.fitD) * (1 - math.exp(-lastDt * (fitD > self.fitD and 4.5 or 0.9)))
	end
	local direction2 = basis(origin, self.fitD)
	local corridorPos2 = corridorPos(origin - direction2 * self.fitD, origin)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { self.model, self.folder }
	local effects = workspace:FindFirstChild("Effects")
	if effects then table.insert(filterDescendantsInstances, effects) end
	for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = workspace:Raycast(origin, corridorPos2 - origin, raycastParams)
	if
		raycastResult
		and raycastResult.Instance
		and (raycastResult.Instance:IsA("Terrain") or raycastResult.Instance.Transparency < 0.9)
	then
		self.elevWant = math.min(if inField(origin) then 0.6 else 0.95, self.elevWant + lastDt * 0.6)
	else
		self.elevWant = math.max(0.22, self.elevWant - lastDt * 0.15)
	end
	return corridorPos2, origin
end

function PetShowcase:_makePlate(plate)
	local nameplateAnchor = Instance.new("Part")
	nameplateAnchor.Name = "NameplateAnchor"
	nameplateAnchor.Anchored = true
	nameplateAnchor.CanCollide = false
	nameplateAnchor.CanQuery = false
	nameplateAnchor.CanTouch = false
	nameplateAnchor.Transparency = 1
	nameplateAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
	local petNameplate = Instance.new("BillboardGui")
	petNameplate.Name = "PetNameplate"
	petNameplate.Size = UDim2.fromOffset(200, 58)
	petNameplate.SizeOffset = Vector2.new(0, 0.5)
	petNameplate.AlwaysOnTop = true
	petNameplate.LightInfluence = 0
	petNameplate.Adornee = nameplateAnchor
	petNameplate.Enabled = false
	local labels = {}
	local function line(text, yScale, yScale2, textColor, textSize)
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.Text = text
		textLabel.TextColor3 = textColor
		textLabel.TextSize = textSize
		textLabel.Size = UDim2.fromScale(1, yScale2)
		textLabel.Position = UDim2.fromScale(0, yScale)
		textLabel.TextTransparency = 1
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 2
		uiStroke.Color = Color3.fromRGB(20, 18, 28)
		uiStroke.Transparency = 1
		uiStroke.Parent = textLabel
		textLabel.Parent = petNameplate
		table.insert(labels, { textLabel, uiStroke })
	end
	line(plate.name or "", 0, 0.55, white, 24)
	line(plate.income or "", 0.55, 0.45, Color3.fromRGB(110, 255, 90), 20)
	petNameplate.Parent = nameplateAnchor
	nameplateAnchor.Parent = self.folder
	self.plate = { anchor = nameplateAnchor, gui = petNameplate, labels = labels, a = 0 }
end

function PetShowcase:_scale(shown: number)
	if math.abs(shown - self.shown) > 0.004 then
		self.shown = shown
		self.model:ScaleTo(self.reveal.finalScale * math.max(shown, 0.02))
	end
end

function PetShowcase:_burst(position: Vector3, count: number, p: number, p2: number)
	local clamped = math.clamp(self.H / 3, 0.6, 2.4)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = CFrame.new(position)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Color = ColorSequence.new(white, self.color)
	particleEmitter.LightEmission = 1
	particleEmitter.LightInfluence = 0
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, p * clamped * 0.4),
		NumberSequenceKeypoint.new(0.25, p * clamped),
		NumberSequenceKeypoint.new(1, 0),
	})
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	particleEmitter.Lifetime = NumberRange.new(0.45, 0.85)
	particleEmitter.Speed = NumberRange.new(p2 * clamped * 0.5, p2 * clamped)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.Drag = 3
	particleEmitter.Rate = 0
	particleEmitter.Parent = part
	part.Parent = self.folder
	particleEmitter:Emit(count)
	task.delay(1.6, function() part:Destroy() end)
end

function PetShowcase:Start()
	local preset = self.reveal.preset or {}
	self:Step(0)
	self.reveal:Start({ trim = preset.HatchTrim or 0, hold = true, noAutoWalk = true })
	self:_burst(self.from, 26, 0.45, 9)
end

function PetShowcase:_land()
	self.phase = "land"
	self.landT = self.t
	self.pos = self.stand
	self.yaw = self.faceYaw
	local reveal = self.reveal
	local clamped = math.max(reveal:K(), 0.05)
	pcall(reveal._fx, reveal, {
		fx = "dust",
		color = Color3.fromRGB(226, 216, 192),
		count = 14,
		radius = (self.W * 0.6 + 0.5) / clamped,
		size = 1.3,
	})
	pcall(reveal._fx, reveal, {
		fx = "ring",
		color = self.color,
		radius = (self.W * 1.1 + 1) / clamped,
		width = 0.35,
		dur = 0.55,
	})
	self:_burst(self.stand + Vector3.yAxis * (self.H * 0.25), 12, 0.3, 5)
	if not self.holdAfterLand then reveal:Resume() end

	if self.holdAfterLand and not self.unveiled then self:_idleHold(true) end
end

function PetShowcase:_idleHold(idleHeld: boolean)
	local anim = self.reveal and self.reveal.anim
	local hatch = anim and anim.tracks and anim.tracks.Hatch
	local idle = anim and anim.tracks and anim.tracks.Idle
	if not hatch or not idle then return end
	self.idleHeld = idleHeld
	if idleHeld then
		if not idle.IsPlaying then idle:Play(0.25) end
		hatch:AdjustWeight(0.001, 0.3)
	else
		hatch:AdjustWeight(1, 0.12)
	end
end

function PetShowcase:Unveil()
	if self.unveiled then return end
	self.unveiled = true
	if self.idleHeld then self:_idleHold(false) end
	self.reveal:Resume()
	if self.phase == "hold" then
		self.phase = "special"
		self.landT = self.landT or self.t
	end
end

function PetShowcase:_pickTarget()
	for _ = 1, 6 do
		local angle = self.rng:NextNumber(0, 2 * math.pi)
		local sin = math.sin(angle)

		local sum = self.right * math.cos(angle) + self.view * sin * (sin > 0 and 0.55 or 0.3)
		local vector = self.stand + sum * self.roamR * self.rng:NextNumber(0.6, 1)
		if flat(vector - self.pos).Magnitude >= self.roamR * 0.5 then
			return Vector3.new(vector.X, self.stand.Y, vector.Z)
		end
	end
	local flat2 = flat(self.stand - self.pos)
	return if flat2.Magnitude > 0.3 then self.stand else self.stand + self.right * self.roamR * 0.8
end

function PetShowcase:Step(dt: number)
	if self.destroyed then return end
	self.t += dt
	local t = self.t
	local reveal = self.reveal
	local rx = 0
	if self.phase == "pop" then
		local alpha = clamp01(t / self.flight)
		local shown = 0.35 + 0.65 * easeOutCubic(alpha / 0.7)
		self:_scale(shown)
		local difference = self.from - Vector3.yAxis * (self.H * shown * 0.5)
		self.pos = difference:Lerp(self.stand, alpha) + Vector3.yAxis * (4 * self.apex * alpha * (1 - alpha))
		self.yaw = self.faceYaw + math.rad(200) * (1 - easeOutCubic(alpha))
		rx = math.sin(math.pi * alpha) * math.rad(-16)
		if alpha >= 1 and dt > 0 then self:_land() end
	elseif self.phase == "land" then
		local clamp01_2 = clamp01((t - self.landT) / 0.4)
		self:_scale(1 - math.sin(math.pi * clamp01(clamp01_2 * 3)) * 0.06)
		self.pos = self.stand + Vector3.yAxis * (math.sin(math.pi * clamp01_2) * self.H * 0.07 * (1 - clamp01_2 * 0.3))
		if clamp01_2 >= 1 then
			self:_scale(1)
			self.pos = self.stand
			self.phase = self.holdAfterLand and not self.unveiled and "hold" or "special"
		end
	elseif self.phase == "hold" then
		self.pos = self.stand
		self.yaw = self.faceYaw
	elseif self.phase == "special" then
		self.yaw = self.faceYaw + math.sin((t - self.landT) * 0.6) * math.rad(8)
		if reveal:HatchDone() then
			self.phase = "walk"
			self.walk.pause = if self.stationary then math.huge elseif self.calm then 3.2 else 0.6
		end
	elseif self.phase == "walk" then
		local walk = self.walk
		local anim = reveal.anim
		walk.speed = 0
		if walk.pause > 0 then
			walk.pause -= dt

			local v = yawOf(-self.view) + math.rad(35)
			local v2 = yawOf(-self.view) - math.rad(35)
			local v3 = if math.abs(wrap(v - self.yaw)) < math.abs(wrap(v2 - self.yaw)) then v else v2
			local value = wrap(v3 - self.yaw)
			if math.abs(value) > 0.05 and walk.pause < 1.6 then
				self.yaw += math.clamp(value, dt * -1.1, dt * 1.1)
			end
			if walk.pause <= 0 then walk.target = self:_pickTarget() end
		else
			walk.target = walk.target or self:_pickTarget()
			local vector = flat(walk.target - self.pos)
			local magnitude = vector.Magnitude
			if magnitude < 0.3 then
				walk.target = nil
				walk.pause = if self.calm then self.rng:NextNumber(3, 5) else self.rng:NextNumber(1, 2.4)
			else
				local wrapped = wrap(yawOf(vector) - self.yaw)
				self.yaw += math.clamp(wrapped, dt * -2.4, dt * 2.4)
				local cos = math.cos(wrapped)
				local gait = if anim then anim:Gait() else 3
				local speed = gait * (self.calm and 0.5 or 0.8) * math.clamp((cos - 0.25) / 0.75, 0, 1)
				if dt > 0 then speed = math.min(speed, magnitude / dt) end

				self.pos += dirOf(self.yaw) * speed * dt
				walk.speed = speed
			end
		end
		local flat2 = flat(self.pos - self.stand)
		if flat2.Magnitude > self.roamR then self.pos = self.stand + flat2.Unit * self.roamR end
		self.pos = Vector3.new(self.pos.X, self.stand.Y, self.pos.Z)
		local v = if walk.pause > 0 then 0 else 1
		walk.w += (v - walk.w) * math.min(1, dt * 5)
		if anim then anim:Locomotion(walk.w, walk.speed, true) end
	end
	self.model:PivotTo(CFrame.new(self.pos) * CFrame.Angles(0, self.yaw, 0) * CFrame.Angles(rx, 0, 0))

	local plate = self.plate
	if plate and plate.anchor.Parent then
		local v = if self.phase == "pop" then 0 else 1
		plate.a += (v - plate.a) * math.min(1, dt * 6)
		plate.gui.Enabled = plate.a > 0.02
		for _, label in ipairs(plate.labels) do
			label[1].TextTransparency = 1 - plate.a
			label[2].Transparency = 1 - plate.a
		end
		plate.anchor.CFrame = CFrame.new(
			Vector3.new(self.pos.X, self.stand.Y, self.pos.Z)
				+ Vector3.yAxis * (self.H * math.max(self.shown, 0.35) + 0.3)
		)
	end
end

local function fit(camera, p: number, p2: number): number
	local viewportSize = camera.ViewportSize
	local fieldOfView = math.rad(camera.FieldOfView)
	local v = math.atan(math.tan(fieldOfView / 2) * (viewportSize.X / math.max(viewportSize.Y, 1))) * 2
	return math.max(p * 0.5 / math.tan(fieldOfView / 2), p2 * 0.5 / math.tan(v / 2))
end

function PetShowcase:Target(camera)
	local reveal = self.reveal

	local viewExtents, v, v2, v3 = reveal:ViewExtents(self.view, 0.21655030497608926, reveal.finalScale)
	local max = math.max(self.H, (reveal.boxMaxS.Y - reveal.boxMinS.Y) * reveal.finalScale)
	local max2 = math.max(self.W, v * 2)
	local fieldOfView = math.rad(camera.FieldOfView)
	local viewportSize = camera.ViewportSize
	local v4 = math.atan(math.tan(fieldOfView / 2) * (viewportSize.X / math.max(viewportSize.Y, 1))) * 2
	local product = reveal.FRAME_MARGIN * (tonumber(self.model:GetAttribute("CameraFrameScale")) or 1)
	local flat2 = flat(viewExtents - self.model:GetPivot().Position)
	local result = self:_band()
	local entry, entry2 = result[1], result[2]
	local clamped = math.max(entry2 - entry, 0.3)
	local midpoint = (entry + entry2) / 2
	local v5, v6

	if self.phase == "pop" or self.phase == "land" then
		local max3 = math.max(self.from.Y + self.apex * 0.6, self.stand.Y + max)
		local y = max3 - self.stand.Y + max * 0.3
		v5 = Vector3.new(self.stand.X, self.stand.Y + y * 0.45, self.stand.Z)
		local product2 = fit(camera, y * 1.3, max2 * 1.8) * self.fs

		local max4 = math.max(v2, y * 0.45, max - y * 0.45)
		v6 = math.max(product2, math.max(max4 / math.tan(fieldOfView / 2), v / math.tan(v4 / 2)) * product + v3)
	elseif self.liveBones and self.padLo then
		return self:_liveTarget(camera, self.lastDt or 1 / 60)
	else
		local reveal2 = self.reveal
		local remaining
		if self.phase == "special" then
			remaining = 1 - 0.05 * smooth(reveal2.faceK or 0)
		else
			remaining = 1
		end
		local v7 = fit(camera, max / clamped * 1.06 * remaining, max2 * 1.35) * self.fs
		v7 = math.max(
			v7,
			math.max(v2 * 1.06 * remaining / clamped / math.tan(fieldOfView / 2), v * 1.18 / math.tan(v4 / 2)) * product
				+ v3
		)
		local v8

		if self.phase == "walk" then
			v6 = math.clamp(fit(camera, max / clamped * 1.2, (max2 + self.roamR) * 1.2) * self.fs, v7 * 1.12, v7 * 1.6)
			v8 = self.stand:Lerp(self.pos, 0.55)
		else
			v6 = v7
			v8 = self.pos
		end
		v8 += flat2

		local product2 = 2 * v6 * math.tan(math.rad(camera.FieldOfView) / 2)
		v5 = v8 + Vector3.yAxis * (max * 0.5 + (midpoint - 0.5) * product2)
	end
	local corridorPos2 = corridorPos(v5 - self.view * v6 + Vector3.yAxis * (v6 * 0.22) + self.right * (v6 * 0.08), v5)
	return corridorPos2, v5
end

function PetShowcase:Camera(data, lastDt: number)
	self.lastDt = math.clamp(lastDt, 0, 0.1)
	local pos, look = self:Target(data)
	if self.cam then
		local alpha = 1 - math.exp(-lastDt * (self.phase == "pop" and 5 or self.phase == "walk" and 3.6 or 3))
		self.cam.pos = self.cam.pos:Lerp(pos, alpha)
		self.cam.look = self.cam.look:Lerp(look, alpha)
	else
		self.cam = { pos = pos, look = look }
	end

	return self.cam.pos, self.cam.look
end

function PetShowcase:Destroy()
	self.destroyed = true
end

return PetShowcase