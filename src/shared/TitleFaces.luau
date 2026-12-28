local RunService = game:GetService("RunService")
local TitleFaces = {}
local newVector3, newCFrame = Vector3.new, CFrame.new
local sin = math.sin
local max = math.max
local min = math.min
local abs = math.abs
local clamp = math.clamp
local floor = math.floor
local newNumberSequenceKeypoint = NumberSequenceKeypoint.new
local function C(red, green, blue): Color3
	return Color3.fromRGB(red, green, blue)
end
local function sm(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

TitleFaces.T = {
	dread = {
		eyes = { 99924864251393, 125129605172506 },
		grin = { 137657319321411, 78551187776601 },
		marks = 132769370000439,
		glow = 128298613445593,
	},
	radiant = {
		eyes = { 99868220314079, 109963492176834 },
		grin = { 126079094150900, 91778204125141 },
		marks = 89153740208118,
		glow = 140103926504001,
	},

	void = {
		eyes = { 120290445698757, 105191126273936 },
		grin = { 75363914568059, 119460300152906 },
		marks = 110740378690011,
		glow = 128298613445593,
	},
	sun = {
		eyes = { 71407157037597, 82024277237662 },
		grin = { 112460996956580, 135861268990902 },
		marks = 111476673890765,
		glow = 128298613445593,
	},
	flame = {
		eyes = { 132090216997569, 122984318774115 },
		grin = { 114628228007881, 123757522576693 },
		marks = 89153740208118,
		glow = 140103926504001,
	},
	moon = {
		eyes = { 116807398955635, 135657662633857 },
		grin = { 74141782527444, 77873158414959 },
		marks = 132769370000439,
		glow = 128298613445593,
	},
	jaws = {
		eyes = { 137743279268739, 113678231236539 },
		grin = { 98527546292125, 92029006191627 },
		marks = 132769370000439,
		glow = 128298613445593,
	},
	petal = {
		eyes = { 103580693698842, 111593196285725 },
		grin = { 93708133959296, 74585945448487 },
		marks = 121507836666471,
		glow = 140103926504001,
	},
}

local byKind = {
	eyes = { 0.3, 1.05 },
	grin = { -0.235, 1.1 },
	marks = { 0.4, 1.3 },
	glow = { 0, 2 },
	veil = { -0.02, 1.62 },
}

TitleFaces.Of = {
	Overlord = { "dread", C(255, 66, 44), C(255, 8, 16), le = 0.45, smoke = C(30, 0, 4) },
	TheChosen = { "radiant", C(255, 255, 255), C(176, 208, 255), le = 0.9, veil = C(16, 22, 44) },
	VoidSovereign = { "void", C(240, 226, 255), C(116, 34, 255), le = 0.6, smoke = C(24, 6, 60) },
	BlackSun = { "sun", C(255, 240, 180), C(255, 140, 16), le = 0.6, smoke = C(26, 10, 0) },
	Eternal = { "flame", C(255, 236, 255), C(226, 90, 255), le = 0.8, veil = C(26, 8, 40) },
	EclipseLord = { "moon", C(255, 206, 150), C(255, 70, 10), le = 0.55, smoke = C(20, 4, 0) },
	Worldeater = { "jaws", C(216, 236, 255), C(70, 90, 255), le = 0.6, smoke = C(6, 8, 40) },
	BlackDahlia = { "petal", C(255, 190, 220), C(214, 10, 90), le = 0.5, smoke = C(26, 0, 14) },
}
function TitleFaces.Has(id: string?): boolean
	local v = id and TitleFaces.Of[id]
	return v ~= nil and TitleFaces.T[v[1]].glow ~= 0
end

function TitleFaces.Measure(char, head)
	local size = head.Size
	local upperTorso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	local x = if upperTorso and upperTorso:IsA("BasePart") then upperTorso.Size.X else 2
	local value = max(size.X, 0.01)
	local faceFrontAttachment = head:FindFirstChild("FaceFrontAttachment")
	local position = newVector3(0, 0, -size.Z / 2)
	if
		faceFrontAttachment
		and faceFrontAttachment:IsA("Attachment")
		and abs(faceFrontAttachment.Position.X) < size.X
		and abs(faceFrontAttachment.Position.Y) < size.Y
		and faceFrontAttachment.Position.Z < 0
	then
		position = newVector3(
			0,
			faceFrontAttachment.Position.Y * 0.5,
			-max(size.Z / 2, -faceFrontAttachment.Position.Z)
		)
	end
	if size.X < 0.55 or size.Y < 0.55 then
		value = clamp(x * 0.6, 0.9, 1.6)
		local localVector
		if upperTorso and upperTorso:IsA("BasePart") then
			localVector = head.CFrame:VectorToObjectSpace(upperTorso.CFrame.UpVector)
		else
			localVector = Vector3.yAxis
		end
		position = localVector * max(0, value * 0.5 - size.Y / 2) + newVector3(0, 0, -value / 2)
	end
	value = clamp(value, 0.8, 5)

	local filterDescendantsInstances = { head }
	local handleSet = {}
	local result = {}
	for _, accessory in ipairs(char:GetChildren()) do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			if
				handle
				and handle:IsA("BasePart")
				and handle.Transparency < 0.95
				and (handle.Position - head.Position).Magnitude < value * 3
			then
				table.insert(filterDescendantsInstances, handle)
				if accessory.AccessoryType == Enum.AccessoryType.Face then result[handle] = true end
				if
					accessory.AccessoryType ~= Enum.AccessoryType.Face
					and handle:IsA("MeshPart")
					and handle.CollisionFidelity == Enum.CollisionFidelity.Box
				then
					handleSet[handle] = true
				end
			end
		end
	end
	local filterDescendantsInstanceSet = {}
	for _, filterDescendantsInstance in ipairs(filterDescendantsInstances) do
		if filterDescendantsInstance.CanQuery == false then
			filterDescendantsInstanceSet[filterDescendantsInstance] = true
			filterDescendantsInstance.CanQuery = true
		end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local cframe = head.CFrame
	local v = value * 1.9
	local maxValue = 0
	local maxValue2 = 0
	local maxValue3 = 0
	local maxValue4 = 0
	pcall(function()
		for _, v2 in ipairs({ -0.44, -0.24, 0, 0.24, 0.44 }) do
			for _, v3 in ipairs({ 0.12, -0.08, -0.28 }) do
				local origin = cframe * (position + newVector3(v2 * value, v3 * value, -v))
				local raycastResult = workspace:Raycast(
					origin,
					cframe:VectorToWorldSpace((newVector3(0, 0, v + value * 0.45))),
					raycastParams
				)
				if raycastResult then
					local v4 = v - raycastResult.Distance
					if raycastResult.Instance ~= head and v4 > -value * 0.12 then
						maxValue3 = max(maxValue3, if handleSet[raycastResult.Instance] then 0.55 else 0.9)
					end
					if
						raycastResult.Instance ~= head
						and not handleSet[raycastResult.Instance]
						and v3 < 0
						and v4 > -value * 0.12
					then
						result[raycastResult.Instance] = true
					end
					if handleSet[raycastResult.Instance] then
						maxValue4 = max(maxValue4, v4 - value * 0.08)
						v4 = min(v4, value * 0.08)
					end
					if abs(v2) > 0.4 then
						maxValue2 = max(maxValue2, v4)
					else
						maxValue = max(maxValue, v4)
					end
				end
			end
		end
	end)
	for part in pairs(filterDescendantsInstanceSet) do
		part.CanQuery = false
	end
	return
		newCFrame(position),
		value,
		clamp(maxValue, 0, value * 1.5),
		clamp(maxValue2, -value * 0.4, value * 1.5),
		maxValue3,
		clamp(maxValue4, 0, 0.8),
		result
end

local class = {}
class.__index = class
local function tex(value)
	return "rbxassetid://" .. value
end

local set = {}
local function arrive(textures, callback)
	task.spawn(function()
		for i = 1, 6 do
			local textures2 = {}
			for _, texture in ipairs(textures) do
				if not set[texture] then table.insert(textures2, texture) end
			end
			if #textures2 == 0 then
				callback()
				return
			end
			local decals = {}
			for j, texture in ipairs(textures2) do
				local decal = Instance.new("Decal")
				decal.Texture = texture
				decals[j] = decal
			end
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(decals, function(p, assetFetchStatus)
					if assetFetchStatus == Enum.AssetFetchStatus.Success then
						set[tostring(p)] = true
					end
				end)
			end)
			for _, texture in ipairs(textures2) do
				pcall(function()
					if game:GetService("ContentProvider"):GetAssetFetchStatus(texture) == Enum.AssetFetchStatus.Success then
						set[texture] = true
					end
				end)
			end
			local flag = true
			for _, texture in ipairs(textures) do
				if not set[texture] then flag = false end
			end
			if flag then
				callback()
				return
			end
			task.wait(i * 5)
		end
	end)
end
function TitleFaces.new(data, p)
	local colors = TitleFaces.Of[data.id]
	local src = data.src
	if not colors or not TitleFaces.Has(data.id) or src.preview or src.scene or not src.char then
		return nil
	end
	local head = src.char:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return nil end
	local self = setmetatable({
		p = data,
		K = p,
		o = colors,
		head = head,
		char = src.char,
		beams = {},
		atts = {},
		darks = {},
		t = 0,
		phase = 0,
		left = 0.45,
		a = 0,
		e = 0,
		g = 0,
		m = 0,
		seed = math.random() * 50,
		parts = {},
	}, class)
	local entry = TitleFaces.T[colors[1]]
	local function att(_)
		local auraFace = Instance.new("Attachment")
		auraFace.Name = "AuraFace"
		auraFace.Archivable = false
		auraFace.Parent = head
		table.insert(self.atts, auraFace)
		return auraFace
	end
	local function beam(key: string, value, color: Color3, lightEmission: number, p: number, p2: number)
		local part = self.parts[key]
		if not part then
			part = { a0 = att(), a1 = att(), list = {} }
			self.parts[key] = part
		end
		local auraFace = Instance.new("Beam")
		auraFace.Name, auraFace.Archivable = "AuraFace", false
		auraFace.Attachment0, auraFace.Attachment1, auraFace.FaceCamera, auraFace.Segments = part.a0, part.a1, false, 14
		local texture = if type(value) == "string" then value else tex(value)
		local stretch = Enum.TextureMode.Stretch
		auraFace.Texture = texture
		auraFace.TextureMode = stretch
		auraFace.TextureLength = 1
		auraFace.TextureSpeed = 0
		local colorSequence = ColorSequence.new(color)
		auraFace.LightInfluence = 0
		auraFace.LightEmission = lightEmission
		auraFace.Brightness = p
		auraFace.Color = colorSequence
		auraFace.ZOffset = p2
		auraFace.Transparency, auraFace.Enabled = NumberSequence.new(1), false
		auraFace.Parent = head
		table.insert(part.list, { b = auraFace, br = p, z = p2 })
		table.insert(self.beams, auraFace)
	end

	local veil = colors.veil or colors[3]:Lerp(Color3.new(), 0.95)
	beam("veil", p.T.glow, veil, 0, 1, -0.02)
	beam("veil", p.T.glow, veil, 0, 1, -0.02)
	self.dk = veil
	beam("glow", entry.glow, colors[3], min(1, (colors.le or 0.6) + 0.25), 2.2, 0)
	beam("marks", entry.marks, colors[2]:Lerp(colors[3], 0.45), colors.le or 0.6, 2.4, 0.02)
	for i = 1, if data.low then 1 else 2 do
		beam("eyes", entry.eyes[i], colors[2], colors.le or 0.6, 3, 0.04)
		beam("grin", entry.grin[i], colors[2], colors.le or 0.6, 2.8, 0.04)
	end
	if not data.low then
		self.fire = {}
		for i = -1, 1, 2 do
			local auraFace = att()

			local result = p.Emit(auraFace, "wisp", {
				c = colors[3],
				l = colors[2],
				s = 0.13,
				spread = Vector2.new(20, 20),
				sp = 0.3,
				life = 1.1,
				set = { LightEmission = 0.8, Brightness = 2 },
			})
			local v
			if colors.smoke then
				v = p.Emit(auraFace, "smoke", {
					c = colors.smoke,
					l = colors.smoke,
					s = 0.09,
					spread = Vector2.new(24, 24),
					sp = 0.4,
					life = 1,
				})
			end
			table.insert(self.fire, { a = auraFace, e = result, d = v, k = i })
		end
		local auraFace = Instance.new("PointLight")
		local color = colors[3]
		auraFace.Name = "AuraFace"
		auraFace.Archivable = false
		auraFace.Color = color
		auraFace.Range = 5
		auraFace.Brightness = 0
		auraFace.Shadows = false
		self.lightAt = att()
		auraFace.Parent = self.lightAt
		self.light = auraFace
	end
	local textures = {}
	for _, beam2 in ipairs(self.beams) do
		table.insert(textures, beam2.Texture)
	end
	arrive(textures, function() self.ready = true end)
	self.who = game:GetService("Players"):GetPlayerFromCharacter(src.char)
	self:fit()
	self.refit = 2.5
	self.con = src.char.ChildAdded:Connect(function(accessory)
		if accessory:IsA("Accessory") then self.refit = 0.6 end
	end)
	self.con3 = src.char.ChildRemoved:Connect(function(accessory)
		if accessory:IsA("Accessory") then self.refit = 0.2 end
	end)
	self.con2 = head:GetPropertyChangedSignal("Size"):Connect(function() self.refit = 0.2 end)
	return self
end

local function nothing(part): boolean
	return part.Size.X < 0.55
		or part.Size.Y < 0.55
		or part.Transparency > 0.6
		or part:IsA("MeshPart") and part.MeshId:find("6686307858", 1, true) ~= nil
end
function class:cover(part0, color: Color3)
	if self.darks[part0] or part0:FindFirstChildWhichIsA("WrapLayer") then return end
	local archivable = part0.Archivable
	local faceControls = part0:FindFirstChildOfClass("FaceControls")
	part0.Archivable = true
	if faceControls then faceControls.Archivable = true end
	local success, result = pcall(function() return part0:Clone() end)
	part0.Archivable = archivable
	if not success or not result then return end
	for _, child in ipairs(result:GetChildren()) do
		if not child:IsA("DataModelMesh") and not child:IsA("FaceControls") then child:Destroy() end
	end
	for _, tag in ipairs(result:GetTags()) do
		result:RemoveTag(tag)
	end
	result.Name, result.Archivable, result.Anchored, result.Massless = "AuraFace", false, false, true
	result.CanCollide, result.CanTouch, result.CanQuery, result.CastShadow = false, false, false, false
	result.Material = Enum.Material.SmoothPlastic
	result.MaterialVariant = ""
	result.Color = color
	result.Reflectance = 0
	result.Transparency = 1
	pcall(function() result.TextureID = "" end)
	local v = if part0 == self.head then 1.035 else 1.05
	local dataModelMesh = result:FindFirstChildWhichIsA("DataModelMesh")
	if dataModelMesh then
		pcall(function() dataModelMesh.TextureId = "" end)
		dataModelMesh.Scale *= v
	else
		result.Size *= v
	end
	result.CFrame = part0.CFrame
	local weld = Instance.new("Weld")
	weld.Part0 = part0
	weld.Part1 = result
	weld.Parent = result
	result.Parent = part0
	self.darks[part0] = result
end
function class:skin(items)
	local head, dk = self.head, self.dk
	self.solid = false
	if not nothing(head) then
		self:cover(head, dk)
		self.solid = self.darks[head] ~= nil
	end
	for part in pairs(items) do
		if part:IsA("BasePart") and part.Transparency < 0.95 and part.Size.X < 3 and part.Size.Y < 3 then
			self:cover(part, dk)
			if
				self.darks[part]
				and (part.Position - head.Position).Magnitude < 0.35
				and part.Size.X > 0.8
				and part.Size.Y > 0.9
				and part.Size.Z > 0.8
			then
				self.solid = true
			end
		end
	end
	for k, dark in pairs(self.darks) do
		if k ~= head and not items[k] then
			dark:Destroy()
			self.darks[k] = nil
		end
	end
	self.lastDark = nil
end

function class:fit()
	local measured, w, v, v2, maxValue, v3, result = TitleFaces.Measure(self.char, self.head)
	self:skin(result)
	self.w = w
	self.mid = measured
	for _, part in pairs(self.parts) do
		for _, item in ipairs(part.list) do
			item.b.ZOffset = item.z + v3
		end
	end
	local size = w * 1.5 * (min(1, v / w) * 0.15 + 1)
	self.size = size
	self.soft = if not self.solid then 1 else max(maxValue, if v > w * 0.1 then 0.9 else 0)
	local v4 = 0.05 * w
	local sum = v + v4
	local half = size * 0.5

	local clamped = clamp((sum - v2 - v4 * 0.5) / 0.135, w * 0.25, w * 1.15)
	local z0 = sum - clamped * 0.75
	self.geo = { half = half, z0 = z0, d = clamped }
	for k, _ in pairs(self.parts) do
		self:place(k, 1, 1)
	end
	for _, v5 in ipairs(self.fire or {}) do
		v5.a.CFrame = measured * newCFrame(v5.k * size * 0.31, size * 0.17, -(z0 + clamped * 0.6 + 0.03))
	end
	if self.light then self.lightAt.CFrame = measured * newCFrame(0, 0, -(sum + w * 0.35)) end
end
function class:place(kind: string, p: number, p2: number)
	local part, entry, geo = self.parts[kind], byKind[kind], self.geo
	local y = entry[1] * self.size * 0.5
	local v
	if kind == "veil" then
		v = -0.012
	elseif kind == "glow" then
		v = 0
	elseif kind == "marks" then
		v = 0.012
	else
		v = 0.024
	end
	local x = geo.half * p2
	local sum = geo.z0 + geo.d * 0.75 * (1 - p2) + v

	part.a0.CFrame = self.mid * CFrame.fromMatrix(newVector3(-x, y, -sum), Vector3.new(0, 0, -1), Vector3.yAxis)
	part.a1.CFrame = self.mid * CFrame.fromMatrix(newVector3(x, y, -sum), Vector3.zAxis, Vector3.yAxis)
	local width = entry[2] * self.size * 0.5 * p
	for _, item in ipairs(part.list) do
		local b = item.b
		local b2 = item.b
		local b3 = item.b
		local b4 = item.b
		local curveSize0 = geo.d * p2
		local curveSize1 = geo.d * p2
		b.CurveSize0 = curveSize0
		b2.CurveSize1 = curveSize1
		b3.Width0 = width
		b4.Width1 = width
	end
end

local function window(value: number, p: number): NumberSequence
	if value >= 0.995 then return NumberSequence.new(1 - p) end
	local v = clamp(value, 0.01, 0.99) * 0.5
	return NumberSequence.new({
		newNumberSequenceKeypoint(0, 1),
		newNumberSequenceKeypoint(max(0.001, 0.5 - v - 0.004), 1),
		newNumberSequenceKeypoint(0.5 - v * 0.86, 1 - p),
		newNumberSequenceKeypoint(v * 0.86 + 0.5, 1 - p),
		newNumberSequenceKeypoint(min(0.999, v + 0.5 + 0.004), 1),
		newNumberSequenceKeypoint(1, 1),
	})
end
local function put(grin, value: number, p: number)
	local key = floor(value * 60) * 100 + floor(p * 40)
	if grin.key == key then return end
	grin.key = key
	local transparency = window(value, p)
	for _, item in ipairs(grin.list) do
		item.b.Transparency = transparency
	end
end
function class:show(shown: boolean)
	if self.shown == shown then return end
	self.shown = shown
	self.boil = nil
	for _, beam in ipairs(self.beams) do
		beam.Enabled = shown
	end
	if not shown then
		for _, v in ipairs(self.fire or {}) do
			v.e.Rate = 0
			if v.d then v.d.Rate = 0 end
		end
		if self.light then self.light.Brightness = 0 end
		for _, dark in pairs(self.darks) do
			dark.Transparency = 1
		end
		self.lastDark = nil
	end
end
function class:Flare()
	self.phase, self.left = 1, 5
	self.a = 0
end
function class:step(dt: number)
	local p = self.p
	if not self.head.Parent then return end
	self.t += dt
	if self.refit then
		self.refit -= dt
		if self.refit <= 0 then
			self.refit = nil
			self:fit()
		end
	end

	self.left -= dt
	if self.left <= 0 then
		self.phase += 1
		self.left = if self.phase == 1 then 5 elseif self.phase % 2 == 0 then 5 else 9.5
	end
	local flag = self.phase % 2 == 1
	self.a = if flag then min(1.2, self.a + dt) else max(0, min(self.a, 0.5) - dt)
	local wasOff = self.who ~= nil and self.who:GetAttribute("TitleFace") == false
	if self.wasOff and not wasOff then self:Flare() end
	self.wasOff = wasOff
	local v = wasOff or not self.ready or not p.vis or self.head.LocalTransparencyModifier > 0.5 or (p.lod or 1) < 0.3
	if self.a <= 0 or v then
		self:show(false)
		return
	end
	self:show(true)
	local v2 = if flag then 1 else sm(self.a / 0.5)
	local a = self.a
	local v3 = if flag then sm(a / 0.16) else 1
	local value = if flag then sm((a - 0.14) / 0.34) else 1
	local v4 = if flag then sm((a - 0.3) / 0.45) else 1
	local remaining = if flag then max(0, 1 - a / 0.4) else 0
	local sum = self.t + self.seed
	local sum2 = sin(sum * 2.3) * 0.1 + 0.92 + sin(sum * 13.7) * 0.06 * sin(sum * 5.1)

	local parts = self.parts
	local veil = parts.veil
	local product = 0.97 * self.soft * min(1, a / 0.12) * v2
	local key = floor(product * 40) + 6000
	if veil.key ~= key then
		veil.key = key
		local transparency = window(1, product)
		for _, item in ipairs(veil.list) do
			item.b.Transparency = transparency
		end
	end

	local eyes = parts.eyes
	local key2 = floor(v2 * 40) + 6000
	if eyes.key ~= key2 then
		eyes.key = key2
		local transparency = window(1, v2)
		for _, item in ipairs(eyes.list) do
			item.b.Transparency = transparency
		end
	end

	put(parts.grin, value, v2)
	local marks, product2 = parts.marks, 0.85 * v4 * v2
	local key3 = floor(product2 * 40) + 6000
	if marks.key ~= key3 then
		marks.key = key3
		local transparency = window(1, product2)
		for _, item in ipairs(marks.list) do
			item.b.Transparency = transparency
		end
	end

	local glow = parts.glow
	local product3 = min(1, 0.4 * v3 + 0.6 * value) * 0.8 * v2
	local key4 = floor(product3 * 40) + 6000
	if glow.key ~= key4 then
		glow.key = key4
		local transparency = window(1, product3)
		for _, item in ipairs(glow.list) do
			item.b.Transparency = transparency
		end
	end

	local lastDark = 1 - min(1, a / 0.14) * v2
	if abs(lastDark - (self.lastDark or -1)) > 0.01 then
		self.lastDark = lastDark
		for _, dark in pairs(self.darks) do
			dark.Transparency = if lastDark < 0.03 then 0 else lastDark
		end
	end

	local lastOpen = (0.12 + 0.88 * v3) * (remaining * 0.16 + 1) * (flag and 1 or 0.35 + 0.65 * v2)
	if abs(lastOpen - (self.lastOpen or -1)) > 0.004 then
		self.lastOpen = lastOpen
		self:place("eyes", lastOpen, 1)
		self:place("grin", if flag then 1 else 0.4 + 0.6 * v2, 1)
	end

	local boil = floor(self.t * 9) % 2 + 1
	for _, key5 in ipairs({ "eyes", "grin" }) do
		local list = parts[key5].list
		if #list == 2 and self.boil ~= boil then
			list[1].b.Enabled, list[2].b.Enabled = boil == 1, boil == 2
		end
		for _, item in ipairs(list) do
			item.b.Brightness = item.br * sum2 * (remaining * 1.6 + 1)
		end
	end
	self.boil = boil
	for _, item in ipairs(parts.glow.list) do
		item.b.Brightness = item.br * (sum2 + sin(sum * 3.1) * 0.25) * (remaining * 2 + 1)
	end
	local flag2 = (p.lod or 1) > 0.5
	for _, v5 in ipairs(self.fire or {}) do
		v5.e.Rate = if flag2 then 9 * v2 * self.K.Q() else 0
		if v5.d then v5.d.Rate = if flag2 then 5 * v2 * self.K.Q() else 0 end
	end
	if self.light then self.light.Brightness = 0.45 * v2 * sum2 end
end
function class:Destroy()
	if self.con then self.con:Disconnect() end
	if self.con2 then self.con2:Disconnect() end
	if self.con3 then self.con3:Disconnect() end
	for _, beam in ipairs(self.beams) do
		beam:Destroy()
	end
	for _, att in ipairs(self.atts) do
		att:Destroy()
	end
	for _, dark in pairs(self.darks) do
		dark:Destroy()
	end
	self.darks = {}
	self.beams, self.atts = {}, {}
end
return TitleFaces