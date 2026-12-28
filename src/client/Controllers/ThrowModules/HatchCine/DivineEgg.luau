local AssetService = game:GetService("AssetService")
local DivineFx = require(script.Parent:WaitForChild("DivineFx"))

local DivineEgg = {}
DivineEgg.__index = DivineEgg

local newVector3 = Vector3.new
local white = Color3.new(1, 1, 1)

DivineEgg.Ivory = Color3.fromRGB(250, 244, 226)
DivineEgg.Gold = Color3.fromRGB(234, 172, 50)
local Ivory, Gold = DivineEgg.Ivory, DivineEgg.Gold
local color = Color3.fromRGB(206, 190, 156)
local color2 = Color3.fromRGB(158, 108, 26)
local color3 = Color3.fromRGB(255, 226, 140)
local color4 = Color3.fromRGB(255, 252, 236)

local function R(value: number): number
	value = math.clamp(value, 0, 1)
	if value <= 0.42 then
		local v = (0.42 - value) / 0.42
		return math.max(0, 1 - v ^ 2.4) ^ (5 / 12) * 0.4
	end
	local v = (value - 0.42) / 0.5800000000000001
	return math.max(0, 1 - v ^ 2.1) ^ 0.5 * 0.4
end

local function colPhi(x: number): number
	local rounded = math.floor(x % (2 * math.pi) / math.rad(30))
	return (rounded + 0.5) * math.rad(30)
end

local function surf(angle: number, y: number, p: number): Vector3
	local colPhi2 = colPhi(angle)
	local angle2 = angle % (2 * math.pi) - colPhi2
	local product = R(y) * 0.9659258262890683 / math.cos(angle2) * p
	return newVector3(product * math.cos(angle), y, product * math.sin(angle))
end
local function facetNormal(angle: number, p: number): Vector3
	local v = (R(math.min(1, p + 0.004)) - R(math.max(0, p - 0.004)))
		/ (math.min(1, p + 0.004) - math.max(0, p - 0.004))
		* 0.9659258262890683
	return newVector3(math.cos(angle), -v, math.sin(angle)).Unit
end
local function ringPoint(x: number, y: number, p: number): Vector3
	local angle = x * math.rad(30)
	local product = R(y) * p
	return newVector3(product * math.cos(angle), y, product * math.sin(angle))
end

local valuesByKey = {}
local list = {}
local function into(key: string)
	valuesByKey[key] = valuesByKey[key] or {}
	list = valuesByKey[key]
end
local function tri(p, p2, p3, p4, p5, p6, p7)
	if (p2 - p):Cross(p3 - p):Dot(p4 + p5 + p6) < 0 then
		p2, p3 = p3, p2
		p5, p6 = p6, p5
	end
	table.insert(list, { p, p2, p3, p4, p5, p6, p7 })
end
local function quad(p, p2, p3, p4, p5, p6, p7, p8, p9)
	tri(p, p2, p3, p5, p6, p7, p9)
	tri(p, p3, p4, p5, p7, p8, p9)
end

local list2 = {
	0, 0.015, 0.045, 0.09, 0.13, 0.17, 0.25, 0.33, 0.41, 0.49,
	0.57, 0.64, 0.7, 0.76, 0.82, 0.88, 0.93, 0.965, 0.99, 1,
}
local function shardName(p: number, p2: number): string
	local v = (p % 2 == 0 and 0.05 or -0.03) + 0.5
	return "Shard" .. math.floor(p / 2) + (v <= p2 and 0 or 6) + 1
end

local function shell()
	for i = 0, 11 do
		local angle = (i + 0.5) * math.rad(30)
		for j = 1, #list2 - 1 do
			local y, y2 = list2[j], list2[j + 1]
			local midpointY = (y + y2) / 2
			local flag = midpointY < 0.17 or midpointY > 0.76
			local v = if flag then 1.035 else 1
			into(shardName(i, midpointY))
			local unit = facetNormal(angle, y)
			local unit2 = facetNormal(angle, y2)
			quad(
				ringPoint(i, y, v),
				ringPoint(i + 1, y, v),
				ringPoint(i + 1, y2, v),
				ringPoint(i, y2, v),
				unit,
				unit,
				unit2,
				unit2,
				if flag then Gold else Ivory
			)

			local v2 = v - 0.045
			quad(
				ringPoint(i, y, v2),
				ringPoint(i + 1, y, v2),
				ringPoint(i + 1, y2, v2),
				ringPoint(i, y2, v2),
				-unit,
				-unit,
				-unit2,
				-unit2,
				if flag then color2 else color
			)
		end

		for _, y in ipairs({ 0.17, 0.76 }) do
			into(shardName(i, y + (y < 0.5 and -0.01 or 0.01)))
			local v = if y < 0.5 then Vector3.yAxis else -Vector3.yAxis
			quad(
				ringPoint(i, y, 1.035),
				ringPoint(i + 1, y, 1.035),
				ringPoint(i + 1, y, 1),
				ringPoint(i, y, 1),
				v,
				v,
				v,
				v,
				color2
			)
		end
	end
end

local function marks()
	into("Marks")

	local function strip(p: number, p2: number, p3: number, p4: number, p5: number, limit: number)
		local v, v2, foundVector
		local function at(value: number)
			value = math.clamp(value, 0, 1)
			return surf(p + (p3 - p) * value, p2 + (p4 - p2) * value, 1.012)
		end
		for i = 0, limit do
			local fraction = i / limit
			local result = at(fraction)
			local vector = facetNormal(colPhi(p + (p3 - p) * fraction), p2 + (p4 - p2) * fraction)
			local difference = at(fraction + 0.5 / limit) - at(fraction - 0.5 / limit)
			local unit = if difference.Magnitude > 1e-6 then difference.Unit else Vector3.yAxis
			local cross = vector:Cross(unit)
			local unit2 = if cross.Magnitude > 1e-6 then cross.Unit else Vector3.xAxis
			local difference2, sum = result - unit2 * (p5 / 2), result + unit2 * (p5 / 2)
			if v then
				quad(v, v2, sum, difference2, foundVector, foundVector, vector, vector, white)
			end
			v = difference2
			v2 = sum
			foundVector = vector
		end
	end
	for i = 0, 11 do
		local v, v2, v3 = i * math.rad(30), (i + 0.5) * math.rad(30), (i + 1) * math.rad(30)
		strip(v, 0.705, v3, 0.705, 0.011, 3)
		strip(v, 0.225, v3, 0.225, 0.011, 3)
		strip(v, 0.415, v2, 0.515, 0.016, 3)
		strip(v2, 0.515, v3, 0.415, 0.016, 3)
		if i % 2 == 0 then
			strip(v2 - 0.15707963267948963, 0.61, v2, 0.66, 0.011, 2)
			strip(v2, 0.66, v2 + 0.15707963267948963, 0.61, 0.011, 2)
			strip(v2 + 0.15707963267948963, 0.61, v2, 0.5599999999999999, 0.011, 2)
			strip(v2, 0.5599999999999999, v2 - 0.15707963267948963, 0.61, 0.011, 2)
			strip(v2 - 0.03141592653589793, 0.61, v2 + 0.03141592653589793, 0.61, 0.022, 1)
			strip(v2 - 0.15707963267948963, 0.36, v2, 0.285, 0.012, 2)
			strip(v2, 0.285, v2 + 0.15707963267948963, 0.36, 0.012, 2)
		else
			strip(v2, 0.565, v2, 0.655, 0.012, 2)
			strip(v2 - 0.08377580409572781, 0.61, v2 + 0.08377580409572781, 0.61, 0.011, 1)

			strip(v2 - 0.07330382858376185, 0.294, v2 + 0.07330382858376185, 0.294, 0.01, 1)
			strip(v2 + 0.07330382858376185, 0.294, v2 + 0.07330382858376185, 0.34600000000000003, 0.01, 1)
			strip(v2 + 0.07330382858376185, 0.34600000000000003, v2 - 0.07330382858376185, 0.34600000000000003, 0.01, 1)
			strip(v2 - 0.07330382858376185, 0.34600000000000003, v2 - 0.07330382858376185, 0.294, 0.01, 1)
		end
	end
end

local function emit(name: string, list, p: number)
	local vector3, vector3_2 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, item in ipairs(list) do
		for i = 1, 3 do
			vector3 = vector3:Min(item[i])
			vector3_2 = vector3_2:Max(item[i])
		end
	end
	local midpoint = (vector3 + vector3_2) / 2
	local editableMesh = AssetService:CreateEditableMesh()
	if not editableMesh then return nil, midpoint end
	local dict = {}
	local function vid(vector: Vector3)
		local text = string.format("%.4f,%.4f,%.4f", vector.X, vector.Y, vector.Z)
		local v = dict[text]
		if not v then
			v = editableMesh:AddVertex((vector - midpoint) * p)
			dict[text] = v
		end
		return v
	end
	local dict2 = {}
	local dict3 = {}
	local function nid(vector: Vector3)
		local text = string.format("%.3f,%.3f,%.3f", vector.X, vector.Y, vector.Z)
		local v = dict3[text]
		if not v then
			v = editableMesh:AddNormal(vector)
			dict3[text] = v
		end
		return v
	end
	for _, item in ipairs(list) do
		local result = vid(item[1])
		local result2 = vid(item[2])
		local result3 = vid(item[3])
		if result ~= result2 and result2 ~= result3 and result ~= result3 then
			local triangle = editableMesh:AddTriangle(result, result2, result3)
			editableMesh:SetFaceNormals(triangle, { nid(item[4]), nid(item[5]), nid(item[6]) })
			local entry = item[7]
			local v = dict2[entry]
			if not v then
				v = editableMesh:AddColor(entry, 1)
				dict2[entry] = v
			end
			editableMesh:SetFaceColors(triangle, { v, v, v })
		end
	end
	local meshPartAsync
	local dataModelContentAsync, v = AssetService:CreateDataModelContentAsync(Content.fromObject(editableMesh))
	if dataModelContentAsync == Enum.CreateContentResult.Success then
		meshPartAsync = AssetService:CreateMeshPartAsync(v)
		editableMesh:Destroy()
	else
		meshPartAsync = AssetService:CreateMeshPartAsync(Content.fromObject(editableMesh))
	end
	meshPartAsync.Name = name
	return meshPartAsync, midpoint
end

local function buildTemplate(p: number): Instance?
	table.clear(valuesByKey)
	shell()
	marks()
	local divineEgg = Instance.new("Model")
	divineEgg.Name = "DivineEgg"
	local primaryPart = DivineFx.part(nil, {
		Name = "Root",
		Size = Vector3.one,
		Transparency = 1,
		CFrame = CFrame.new(),
	})
	primaryPart.Parent = divineEgg
	divineEgg.PrimaryPart = primaryPart
	for k, value in pairs(valuesByKey) do
		local meshPartAsync, midpoint = emit(k, value, p)
		if not meshPartAsync then
			divineEgg:Destroy()
			return nil
		end
		meshPartAsync.Anchored = true
		meshPartAsync.CanCollide = false
		meshPartAsync.CanQuery = false
		meshPartAsync.CanTouch = false
		meshPartAsync.Material = Enum.Material.SmoothPlastic
		meshPartAsync.Color = white
		meshPartAsync.CastShadow = k ~= "Marks"
		if k == "Marks" then meshPartAsync.Color = Gold end
		local offset = (midpoint - Vector3.new(0, 0.5, 0)) * p
		meshPartAsync.CFrame = CFrame.new(offset)
		meshPartAsync:SetAttribute("Offset", offset)
		meshPartAsync.Parent = divineEgg
	end
	table.clear(valuesByKey)
	return divineEgg
end

local function buildFallback(y: number)
	local divineEgg = Instance.new("Model")
	divineEgg.Name = "DivineEgg"
	divineEgg:SetAttribute("Fallback", true)
	local primaryPart = DivineFx.part(nil, {
		Name = "Root",
		Size = Vector3.one,
		Transparency = 1,
		CFrame = CFrame.new(),
	})
	primaryPart.Parent = divineEgg
	divineEgg.PrimaryPart = primaryPart
	local function ball(name: string, size: Vector3, y: number, color: Color3)
		local part = DivineFx.part(nil, {
			Name = name,
			Size = size,
			Color = color,
			Material = Enum.Material.SmoothPlastic,
			CFrame = CFrame.new(0, y, 0),
			CastShadow = true,
		})
		local specialMesh = Instance.new("SpecialMesh")
		specialMesh.MeshType = Enum.MeshType.Sphere
		specialMesh.Parent = part
		part.Parent = divineEgg
	end
	ball("Body", newVector3(y * 0.8, y, y * 0.8), 0, Ivory)
	ball("Band", newVector3(y * 0.83, y * 0.07, y * 0.83), -y * 0.02, Gold)
	ball("Cap", newVector3(y * 0.5, y * 0.3, y * 0.5), y * 0.37, Gold)
	return divineEgg
end

local byH = {}

function DivineEgg.Prebuild(h: number)
	local v = byH[h]
	if not v then
		local success, result = pcall(buildTemplate, h)
		if success and result then
			v = result
		else
			warn("[DivineEgg] EditableMesh egg unavailable, using the simple egg:", result)
			v = buildFallback(h)
		end
		byH[h] = v
	end
	return v
end

function DivineEgg.new(folder, h: number, options)
	options = options or {}
	local clone = DivineEgg.Prebuild(h):Clone()
	local self = setmetatable({}, DivineEgg)
	self.model = clone
	self.folder = folder
	self.h = h
	self.w = h * 0.4 * 2 * 1.035
	self.rng = Random.new()
	self.lite = options.lite == true
	self.shards, self.cracks, self.rays, self.ends = {}, {}, {}, {}
	for _, part in ipairs(clone:GetChildren()) do
		if part:IsA("BasePart") and string.match(part.Name, "^Shard") then
			table.insert(self.shards, part)
		end
	end
	self.marks = clone:FindFirstChild("Marks")
	self.core = DivineFx.part(nil, {
		Name = "Core",
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = clone.PrimaryPart.CFrame,
	})
	self.core.Parent = clone
	self.light = Instance.new("PointLight")
	self.light.Color = color3
	self.light.Range = math.min(60, h * 1.5)
	self.light.Brightness = 0
	self.light.Shadows = false
	self.light.Parent = self.core
	self.pulse = 0
	self.glow = 0
	self.markBase = 0
	self.now = 0
	self.lastMark = -1
	self.center = CFrame.new(0, -2000, 0)
	clone:PivotTo(self.center)
	self:SetVisible(false)
	clone.Parent = folder
	return self
end

function DivineEgg:SetVisible(visible: boolean)
	self.visible = visible
	if not self.model then return end
	for _, part in ipairs(self.model:GetDescendants()) do
		if part:IsA("BasePart") then part.LocalTransparencyModifier = if visible then 0 else 1 end
	end
end

function DivineEgg:Place(center: CFrame)
	self.center = center
	if self.model then self.model:PivotTo(center) end
end

function DivineEgg:SetGlow(glow: number)
	self.glow = glow
end
function DivineEgg:SetMarkGlow(markBase: number)
	self.markBase = markBase
end
function DivineEgg:Pulse(p: number)
	self.pulse = math.max(self.pulse, p)
end

function DivineEgg:SurfacePoint(angle: number, y: number, value: number?)
	return self.center * ((surf(angle, y, value or 1) - Vector3.new(0, 0.5, 0)) * self.h)
end

function DivineEgg:_crack(
	th: number,
	h: number,
	count: number,
	p: number,
	p2: number,
	p3: number,
	depth: number,
	p4: number?
)
	local rng, h2 = self.rng, self.h
	local number = rng:NextNumber(-0.5, 0.5)
	local dh = p4 or (if rng:NextNumber() < 0.5 then 1 else -1)
	local vector = surf(th, h, 1.02)
	for i = 1, count do
		th += (number + rng:NextNumber(-0.9, 0.9)) * 0.11
		local sum = h + dh * rng:NextNumber(0.02, 0.05)
		if sum < 0.08 or sum > 0.92 then
			dh = -dh
			sum = h + dh * 0.03
		end
		h = sum
		local vector_2 = surf(th, h, 1.02)
		local product, target = (vector - Vector3.new(0, 0.5, 0)) * h2, (vector_2 - Vector3.new(0, 0.5, 0)) * h2
		local distance = (target - product).Magnitude
		if distance > 0.02 then
			local unit = facetNormal(colPhi(th), h)
			local cframe = CFrame.lookAt((product + target) / 2, target, unit)
			local x = p * (1 - i * 0.6 / count)
			local part = DivineFx.part(nil, {
				Name = "DivineCrack", Material = Enum.Material.Neon, Color = color3, Transparency = 1,
				Size = newVector3(x, x * 0.5, distance + x * 0.6), CFrame = self.center * cframe,
			})
			part.Parent = self.model
			table.insert(self.cracks, {
				part = part,
				delay = p2 + i * 0.035,
				stage = self.genStage or 1,
				at = math.huge,
				shown = false,
			})
			if depth < 1 and rng:NextNumber() < p3 then
				self:_crack(th, h, math.max(2, math.floor(count * 0.55)), p * 0.7, p2 + i * 0.035, 0, depth + 1, -dh)
			end
		end
		vector = vector_2
	end
	if depth == 0 then table.insert(self.ends, { th = th, h = h, dh = dh }) end
end

function DivineEgg:_gen(key: number, vector3: Vector3)
	self.genStage = key
	local v = if vector3.Magnitude > 0.01 then math.atan2(vector3.Z, vector3.X) else 0
	local rng = self.rng
	local clone = table.clone(self.ends)
	local count = ({ 3, 3, 4 })[key] or 3
	if self.lite then count -= 1 end
	for _ = 1, count do
		self:_crack(
			v + rng:NextNumber(-1.25, 1.25),
			rng:NextNumber(0.3, 0.72),
			({ 5, 6, 6 })[key] or 5,
			({ 0.2, 0.24, 0.28 })[key] or 0.2,
			0,
			if key >= 2 then 0.22 else 0,
			0
		)
	end
	if key >= 2 then
		for i = math.max(1, #clone - (self.lite and 2 or 4)), #clone do
			local entry = clone[i]
			self:_crack(entry.th, entry.h, 3, 0.18, 0, 0.2, 0, entry.dh)
		end

		local v2 = (key == 2 and 4 or 8) - #self.rays
		if self.lite then v2 = math.min(v2, 2) end
		local count2 = 0
		while v2 > 0 and count2 < 40 and #self.cracks > 0 do
			count2 += 1
			local crack = self.cracks[rng:NextInteger(1, #self.cracks)]
			if not crack.ray then
				local attachment = Instance.new("Attachment")
				attachment.Parent = crack.part
				local attachment2 = Instance.new("Attachment")
				attachment2.Position = newVector3(0, rng:NextNumber(3, 6.5) * self.h / 22, 0)
				attachment2.Parent = crack.part
				local beam = Instance.new("Beam")
				beam.Attachment0 = attachment
				beam.Attachment1 = attachment2
				beam.FaceCamera = true
				beam.Segments = 6
				beam.LightEmission = 1
				beam.LightInfluence = 0
				beam.Width0 = 0.5
				beam.Width1 = 2.4
				beam.Color = ColorSequence.new(color4, color3)
				beam.Transparency = DivineFx.nseq({ 0, 0.3, 0.6, 0.75, 1, 1 })
				beam.Enabled = false
				beam.Parent = crack.part
				crack.ray = beam
				crack.rayStage = key
				table.insert(self.rays, crack)
				v2 -= 1
			end
		end
	end
end

function DivineEgg:PrepareCracks(vector: Vector3)
	if self.prepared or not self.model then return end
	self.prepared = true
	for i = 1, 3 do
		self:_gen(i, Vector3.new(vector.X, 0, vector.Z))
	end
end

function DivineEgg:CrackStage(p: number, vector: Vector3)
	if not self.model or self.broken then return end
	if not self.prepared then
		self:_gen(p, self.center:VectorToObjectSpace(Vector3.new(vector.X, 0, vector.Z)))
	end
	for _, crack in ipairs(self.cracks) do
		if crack.stage == p and not crack.armed then
			crack.armed = true
			crack.at = self.now + crack.delay
		end
		if crack.rayStage == p then crack.rayAt = self.now + 0.12 end
	end
end

function DivineEgg:CrackPoint()
	local cracks = self.cracks
	for _ = 1, 6 do
		if #cracks == 0 then
			break
		end
		local crack = cracks[self.rng:NextInteger(1, #cracks)]
		if crack.shown and crack.part.Parent then return crack.part.Position end
	end
	return nil
end

function DivineEgg:Step(now: number, p: number)
	self.now = now
	if not self.model or self.broken then return end
	self.pulse *= math.exp(-p * 5)
	local lastMark = math.clamp(self.pulse + self.markBase, 0, 1)
	if self.marks and math.abs(lastMark - self.lastMark) > 0.02 then
		self.lastMark = lastMark
		self.marks.Color = Gold:Lerp(color4, lastMark)
		self.marks.Material = if lastMark > 0.04 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	self.light.Brightness = self.glow * (1 + 1.6 * self.pulse)
	for _, crack in ipairs(self.cracks) do
		if not crack.shown and crack.at <= now then
			crack.shown = true
			crack.part.Transparency = 0
		end
		if crack.ray and not crack.rayOn and crack.shown and crack.rayAt and crack.rayAt <= now then
			crack.rayOn = true
			crack.ray.Enabled = true
		end
	end
end

function DivineEgg:Break(breakT: number, vector3: Vector3?)
	if self.broken then return end

	local function clear(vector: Vector3): Vector3
		if vector3 and vector:Dot(vector3) > 0.72 then
			return CFrame.fromAxisAngle(Vector3.yAxis, (self.rng:NextNumber() < 0.5 and -1 or 1) * math.rad(58))
				* vector
		end
		return vector
	end
	self.broken = true
	self.breakT = breakT
	local center, rng, h = self.center, self.rng, self.h
	self.flying = {}
	for _, part in ipairs(self.shards) do
		local offset = part:GetAttribute("Offset")
		local vector
		if typeof(offset) == "Vector3" then
			vector = center:VectorToWorldSpace(offset)
		else
			vector = part.Position - center.Position
		end
		local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
		local unit
		if vector3_2.Magnitude > 0.05 then
			unit = vector3_2.Unit
		else
			unit = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)).Unit
		end
		local result = clear(unit)
		local flag = vector.Y > 0
		part.Parent = self.folder
		part.CastShadow = false
		table.insert(self.flying, {
			part = part, age = 0, life = 2.9,
			v = result * rng:NextNumber(20, 34)
				+ Vector3.yAxis * (if flag then rng:NextNumber(24, 40) else rng:NextNumber(7, 16)),
			spin = newVector3(rng:NextNumber(-3, 3), rng:NextNumber(-3, 3), rng:NextNumber(-3, 3)),
		})
	end
	local count = if self.lite then 8 else 18
	if #self.shards == 0 then count += 10 end
	for i = 1, count do
		local x = rng:NextNumber(0.5, 1.5) * h / 22
		local unit = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.3, 1), rng:NextNumber(-1, 1)).Unit
		local part = DivineFx.part(self.folder, {
			Name = "DivineShell", Color = if i % 3 == 0 then Gold else Ivory, Material = Enum.Material.SmoothPlastic,
			Size = newVector3(x, x * 0.35, x * 0.8), CFrame = CFrame.new(
				center.Position + unit * rng:NextNumber(0.2, 0.45) * h
			)
				* CFrame.Angles(rng:NextNumber(0, 2 * math.pi), rng:NextNumber(0, 2 * math.pi), 0),
		})
		table.insert(self.flying, {
			part = part, age = 0, life = 2.1, v = unit * rng:NextNumber(26, 50) + Vector3.yAxis * rng:NextNumber(4, 18),
			spin = newVector3(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)),
		})
	end
	self.model:Destroy()
	self.model = nil
	self.cracks, self.rays, self.shards = {}, {}, {}
end

function DivineEgg:StepShards(dt: number, p: number)
	if not self.flying then return 0 end
	local count = 0
	for i = #self.flying, 1, -1 do
		local entry = self.flying[i]
		if not entry.part.Parent then
			table.remove(self.flying, i)
		else
			entry.age += dt
			entry.v += Vector3.new(0, -46, 0) * dt
			local cframe = (entry.part.CFrame + entry.v * dt)
				* CFrame.Angles(entry.spin.X * dt, entry.spin.Y * dt, entry.spin.Z * dt)
			if cframe.Position.Y < p + 0.5 and entry.v.Y < 0 then
				if not entry.hit then
					entry.hit = true
					count += 1
				end
				entry.v = Vector3.new(entry.v.X * 0.35, -entry.v.Y * 0.18, entry.v.Z * 0.35)
				entry.spin *= 0.4
				cframe += Vector3.new(0, p + 0.5 - cframe.Position.Y, 0)
			end
			entry.part.CFrame = cframe
			local transparency = (entry.age - (entry.life - 0.7)) / 0.7
			if transparency > 0 then entry.part.Transparency = math.clamp(transparency, 0, 1) end
			if entry.age >= entry.life then
				entry.part:Destroy()
				table.remove(self.flying, i)
			end
		end
	end
	return count
end

function DivineEgg:Destroy()
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
	for _, v in ipairs(self.flying or {}) do
		pcall(function() v.part:Destroy() end)
	end
	self.flying = nil
end

return DivineEgg