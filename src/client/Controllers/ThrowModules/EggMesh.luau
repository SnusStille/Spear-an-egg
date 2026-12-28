local AssetService = game:GetService("AssetService")

local EggMesh = {}

EggMesh.Height = 5
local Height = EggMesh.Height

EggMesh.Cream = Color3.fromRGB(255, 247, 222)
EggMesh.Green = Color3.fromRGB(140, 228, 62)
local Cream, Green = EggMesh.Cream, EggMesh.Green
local color = Color3.fromRGB(222, 208, 176)
local color2 = Color3.fromRGB(96, 170, 44)
local color3 = Color3.fromRGB(255, 250, 232)
local color4 = Color3.fromRGB(150, 232, 76)

local newVector3 = Vector3.new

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

local function thetaH(vector: Vector3): (number, number)
	return math.atan2(vector.Z, vector.X) % (2 * math.pi), vector.Y
end

local valuesByKey = {}
local list = {}
local function tri(
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	vector3_4: Vector3,
	vector3_5: Vector3,
	vector3_6: Vector3,
	color: Color3,
	vector3_7: Vector3?
)
	local v = vector3_7 or vector3_4 + vector3_5 + vector3_6
	if (vector3_2 - vector3):Cross(vector3_3 - vector3):Dot(v) < 0 then
		vector3_2, vector3_3 = vector3_3, vector3_2
		vector3_5, vector3_6 = vector3_6, vector3_5
	end
	table.insert(list, { vector3, vector3_2, vector3_3, vector3_4, vector3_5, vector3_6, color })
end
local function quad(
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	vector3_4: Vector3,
	vector3_5: Vector3,
	vector3_6: Vector3,
	vector3_7: Vector3,
	vector3_8: Vector3,
	color: Color3
)
	tri(vector3, vector3_2, vector3_3, vector3_5, vector3_6, vector3_7, color)
	tri(vector3, vector3_3, vector3_4, vector3_5, vector3_7, vector3_8, color)
end

local function shardOf(p: number, p2: number): string
	local v = (p - math.rad(-90)) % (2 * math.pi) / (2 * math.pi)
	local remainder = v * 5 % 1
	local v2 = (math.abs(remainder - 0.5) * 4 - 1) * 0.07 + 0.56
	if v2 <= p2 then
		return "Shard" .. math.floor((v * 3 + 0.17) % 3) + 1
	end
	return "Shard" .. math.floor((v * 3 + 0.67) % 3) + 4
end

local function into(key: string)
	valuesByKey[key] = valuesByKey[key] or {}
	list = valuesByKey[key]
end

local list2 = {
	{ hs = { 0, 0.015, 0.045, 0.09, 0.13, 0.17 }, scale = 1.03, color = Green, inner = color2 },
	{ hs = { 0.17, 0.25, 0.33, 0.41, 0.49, 0.57, 0.64, 0.7, 0.76 }, scale = 1, color = Cream, inner = color },
	{ hs = { 0.76, 0.82, 0.88, 0.93, 0.965, 0.99 }, scale = 1.03, color = Green, inner = color2 },
}

local function ringPoint(x: number, y: number, p: number): Vector3
	local angle = x * math.rad(30)
	local product = R(y) * p
	return newVector3(product * math.cos(angle), y, product * math.sin(angle))
end

local function buildShell()
	for _, item in ipairs(list2) do
		for i = 1, #item.hs - 1 do
			local y, y2 = item.hs[i], item.hs[i + 1]
			for j = 0, 11 do
				local angle = (j + 0.5) * math.rad(30)
				local unit = facetNormal(angle, math.max(y, 0.01))
				local unit2 = facetNormal(angle, math.min(y2, 0.99))
				local midpoint = (ringPoint(j, (y + y2) / 2, 1) + ringPoint(j + 1, (y + y2) / 2, 1)) / 2
				local v, y3 = thetaH(midpoint)

				into(shardOf(v, y3))
				for k = 1, 2 do
					local v2 = if k == 1 then item.scale else item.scale * 0.955
					local v3 = if k == 1 then item.color else item.inner
					local sign = if k == 1 then 1 else -1
					local ringPoint2 = ringPoint(j, y, v2)
					local ringPoint3 = ringPoint(j + 1, y, v2)
					local ringPoint4 = ringPoint(j + 1, y2, v2)
					local ringPoint5 = ringPoint(j, y2, v2)
					if y <= 0 then
						tri(
							ringPoint2,
							ringPoint4,
							ringPoint5,
							unit * sign,
							unit2 * sign,
							unit2 * sign,
							v3,
							unit2 * sign
						)
					else
						quad(
							ringPoint2,
							ringPoint3,
							ringPoint4,
							ringPoint5,
							unit * sign,
							unit * sign,
							unit2 * sign,
							unit2 * sign,
							v3
						)
					end
				end
			end
		end
	end

	for _, v in ipairs({ { h = 0.17, n = Vector3.yAxis }, { h = 0.76, n = Vector3.new(0, -1, 0) } }) do
		for i = 0, 11 do
			local v2, y = thetaH(ringPoint(i, v.h, 1.015):Lerp(ringPoint(i + 1, v.h, 1.015), 0.5))

			into(shardOf(v2, y + (v.n.Y > 0 and -0.01 or 0.01)))
			quad(
				ringPoint(i, v.h, 1),
				ringPoint(i + 1, v.h, 1),
				ringPoint(i + 1, v.h, 1.03),
				ringPoint(i, v.h, 1.03),
				v.n,
				v.n,
				v.n,
				v.n,
				Green
			)
		end
	end

	into(shardOf(0, 1))

	for i = 0, 11 do
		tri(
			Vector3.new(0, 0.99, 0),
			ringPoint(i, 0.99, 1.03),
			ringPoint(i + 1, 0.99, 1.03),
			Vector3.yAxis,
			Vector3.yAxis,
			Vector3.yAxis,
			Green
		)
	end
end

local function frameAt(angle: number, y: number, y2: number)
	local surf2 = surf(angle, y, y2)
	local vector = facetNormal(colPhi(angle), y)
	local unit = Vector3.yAxis:Cross(vector).Unit
	local unit2 = vector:Cross(unit).Unit
	return surf2, vector, unit, unit2
end

local function cylinder(
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	vector3_4: Vector3,
	p: number,
	p2: number,
	color: Color3,
	flag: boolean
)
	local difference = vector3 - vector3_2 * 0.008

	local v = if flag then { { 0, 1 }, { p2 * 0.72, 1 }, { p2, 0.82 } } else { { 0, 1 }, { p2, 1 } }
	local function pt(p3: number, list)
		local angle = p3 / 14 * (2 * math.pi)
		return difference
			+ vector3_2 * list[1]
			+ (vector3_3 * math.cos(angle) + vector3_4 * math.sin(angle)) * p * list[2]
	end
	local function radial(p: number, p3: number): Vector3
		local angle = p / 14 * (2 * math.pi)
		return (vector3_3 * math.cos(angle) + vector3_4 * math.sin(angle) + vector3_2 * p3).Unit
	end
	for i = 0, 13 do
		for j = 1, #v - 1 do
			local v2 = if j == 2 then 0.9 else 0
			local v3 = if j == 2 then 0.9 else 0
			quad(
				pt(i, v[j]),
				pt(i + 1, v[j]),
				pt(i + 1, v[j + 1]),
				pt(i, v[j + 1]),
				radial(i, v2),
				radial(i + 1, v2),
				radial(i + 1, v3),
				radial(i, v3),
				color
			)
		end
		local sum = difference + vector3_2 * v[#v][1]
		tri(sum, pt(i, v[#v]), pt(i + 1, v[#v]), vector3_2, vector3_2, vector3_2, color, vector3_2)
	end
end

local function stud(angle: number, y: number, p: number, color: Color3, value: number?)
	local v, vector, unit, unit2 = frameAt(angle, y, p)
	into(shardOf(angle, y))
	cylinder(v, vector, unit, unit2, value or 0.043, 0.03, color, true)
end

local function clover(angle: number, y: number, p: number)
	local v, vector, unit, unit2 = frameAt(angle, y, 1)
	into(shardOf(angle, y))

	for i = 0, 3 do
		local angle2 = p + i * math.pi / 2
		local sum = v + (unit * math.cos(angle2) + unit2 * math.sin(angle2)) * 0.039
		cylinder(sum, vector, unit, unit2, 0.04, 0.013, Green, false)
	end
	cylinder(v, vector, unit, unit2, 0.034, 0.013, Green, false)
end

local function zigzag()
	local function center(x: number): number
		local remainder = x / 16 % 1
		return (math.abs(remainder - 0.5) * 4 - 1) * 0.072 + 0.445
	end
	for i = 0, 95 do
		local angle, angle2 = math.rad(-90) + i / 96 * (2 * math.pi), math.rad(-90) + (i + 1) / 96 * (2 * math.pi)
		local center2 = center(i)
		local center3 = center(i + 1)
		local angle3 = colPhi((angle + angle2) / 2)
		into(shardOf((angle + angle2) / 2, (center2 + center3) / 2))
		local surf2 = surf(angle, center2 + 0.046, 1.024)
		local surf3 = surf(angle2, center3 + 0.046, 1.024)
		local surf4 = surf(angle, center2 - 0.046, 1.024)
		local surf5 = surf(angle2, center3 - 0.046, 1.024)
		local surf6 = surf(angle, center2 + 0.046, 0.995)
		local surf7 = surf(angle2, center3 + 0.046, 0.995)
		local surf8 = surf(angle, center2 - 0.046, 0.995)
		local surf9 = surf(angle2, center3 - 0.046, 0.995)
		local unit = facetNormal(angle3, center2 + 0.046)
		local unit2 = facetNormal(angle3, center3 + 0.046)
		local unit3 = facetNormal(angle3, center2 - 0.046)
		quad(surf4, surf5, surf3, surf2, unit3, facetNormal(angle3, center3 - 0.046), unit2, unit, Green)

		local unit4 = (surf3 - surf2):Cross(surf6 - surf2).Unit
		if unit4.Y < 0 then unit4 = -unit4 end
		quad(surf6, surf7, surf3, surf2, unit4, unit4, unit4, unit4, Green)
		local unit5 = (surf5 - surf4):Cross(surf8 - surf4).Unit
		if unit5.Y > 0 then unit5 = -unit5 end
		quad(surf8, surf9, surf5, surf4, unit5, unit5, unit5, unit5, Green)
	end
end

local function decorations()
	local rad = math.rad
	zigzag()
	clover(math.rad(-128), 0.645, math.rad(20))
	clover(-0.5585053606381853, 0.285, math.rad(10))
	clover(1.0471975511965979, 0.645, math.rad(35))
	clover(math.rad(-230), 0.29, math.rad(5))
	for _, degrees in ipairs({ 50, 100, -95, -170 }) do
		local angle = math.rad(-90) + rad(degrees)
		local surf2 = surf(angle, 0.655, 1)
		local angle2 = colPhi(angle)
		local v = (R(0.659) - R(0.651)) / 0.008000000000000007 * 0.9659258262890683
		local vector3 = newVector3(math.cos(angle2), -v, math.sin(angle2))
		local unit = vector3.Unit

		local unit2 = Vector3.yAxis:Cross(unit).Unit
		local unit3 = unit:Cross(unit2).Unit

		into(shardOf(angle, 0.655))
		cylinder(surf2, unit, unit2, unit3, 0.043, 0.03, color3, true)
	end

	for _, degrees in ipairs({ -15, -70, 125, 185 }) do
		local angle = math.rad(-90) + rad(degrees)
		local surf2 = surf(angle, 0.255, 1)
		local angle2 = colPhi(angle)
		local v = (R(0.259) - R(0.251)) / 0.008000000000000007 * 0.9659258262890683
		local vector3 = newVector3(math.cos(angle2), -v, math.sin(angle2))
		local unit = vector3.Unit

		local unit2 = Vector3.yAxis:Cross(unit).Unit
		local unit3 = unit:Cross(unit2).Unit

		into(shardOf(angle, 0.255))
		cylinder(surf2, unit, unit2, unit3, 0.043, 0.03, color3, true)
	end

	for i = 0, 5 do
		local angle = math.rad(-90) + rad(i * 60 + -30)
		local surf2 = surf(angle, 0.84, 1.03)
		local angle2 = colPhi(angle)
		local v = (R(0.844) - R(0.836)) / 0.008000000000000007 * 0.9659258262890683
		local vector3 = newVector3(math.cos(angle2), -v, math.sin(angle2))
		local unit = vector3.Unit

		local unit2 = Vector3.yAxis:Cross(unit).Unit
		local unit3 = unit:Cross(unit2).Unit

		into(shardOf(angle, 0.84))
		cylinder(surf2, unit, unit2, unit3, 0.038, 0.03, color4, true)
	end

	for i = 0, 5 do
		local angle = math.rad(-90) + rad(i * 60)
		local surf2 = surf(angle, 0.09, 1.03)
		local angle2 = colPhi(angle)
		local v = (R(0.094) - R(0.086)) / 0.008000000000000007 * 0.9659258262890683
		local vector3 = newVector3(math.cos(angle2), -v, math.sin(angle2))
		local unit = vector3.Unit

		local unit2 = Vector3.yAxis:Cross(unit).Unit
		local unit3 = unit:Cross(unit2).Unit

		into(shardOf(angle, 0.09))
		cylinder(surf2, unit, unit2, unit3, 0.038, 0.03, color4, true)
	end

	into(shardOf(0, 1))

	cylinder(Vector3.new(0, 0.99, 0), Vector3.yAxis, Vector3.xAxis, Vector3.zAxis, 0.055, 0.035, color4, true)
end

local function cracks()
	local random = Random.new(7)
	local function strip(list, p: number, p2: string)
		into(p2)
		for i = 1, #list - 1 do
			local product = p * (1 - (i - 1) / #list * 0.7)
			local product2 = p * (1 - i / #list * 0.7)
			local surf2 = surf(list[i][1], list[i][2], 1.045)
			local surf3 = surf(list[i + 1][1], list[i + 1][2], 1.045)
			local unit = facetNormal(colPhi(list[i][1]), list[i][2])
			local unit2 = facetNormal(colPhi(list[i + 1][1]), list[i + 1][2])
			local cross = (surf3 - surf2):Cross(unit)
			if cross.Magnitude < 1e-6 then
				continue
			end
			cross = cross.Unit
			quad(
				surf2 - cross * product,
				surf3 - cross * product2,
				surf3 + cross * product2,
				surf2 + cross * product,
				unit,
				unit2,
				unit2,
				unit,
				Color3.new(1, 1, 1)
			)
		end
	end
	local function walk(p: number, p2: number, angle: number, count: number, p3: number, depth: number, p4: string)
		local list = { { p, p2 } }
		for _ = 1, count do
			angle += random:NextNumber(-0.6, 0.6)
			local number = random:NextNumber(0.03, 0.045)
			p2 = math.clamp(p2 + math.sin(angle) * number, 0.05, 0.96)
			p += math.cos(angle) * number / math.max(R(p2), 0.12)
			table.insert(list, { p, p2 })
			if depth < 2 and random:NextNumber() < 0.12 then
				walk(
					p,
					p2,
					angle + (random:NextNumber() < 0.5 and 1 or -1) * random:NextNumber(0.6, 1.2),
					math.floor(count * 0.5),
					p3 * 0.7,
					depth + 1,
					p4
				)
			end
		end
		strip(list, p3, p4)
	end

	walk(-1.4207963267948966, 0.6, 0.4, 7, 0.013, 1, "Crack1")
	walk(-1.4207963267948966, 0.6, 2.5, 7, 0.013, 1, "Crack1")
	walk(-1.4207963267948966, 0.6, 4.6000000000000005, 7, 0.013, 1, "Crack1")
	for i = 0, 2 do
		walk(
			-1.4207963267948966 + random:NextNumber(-0.3, 0.3),
			0.6 + random:NextNumber(-0.12, 0.12),
			i * 2.1 + 0.8,
			9,
			0.011,
			1,
			"Crack2"
		)
	end
	for _ = 0, 3 do
		walk(
			math.rad(-90) + random:NextNumber(-0.9, 0.9),
			random:NextNumber(0.25, 0.8),
			random:NextNumber(0, 2 * math.pi),
			9,
			0.01,
			1,
			"Crack3"
		)
	end
end

local function emit(name: string, list)
	local vector3, vector3_2 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, item in ipairs(list) do
		for i = 1, 3 do
			vector3 = vector3:Min(item[i])
			vector3_2 = vector3_2:Max(item[i])
		end
	end
	local midpoint = (vector3 + vector3_2) / 2
	local editableMesh = AssetService:CreateEditableMesh()
	if not editableMesh then
		warn("[EggMesh] editable mesh budget exhausted while creating", name)
		return nil, midpoint
	end
	local dict = {}
	local function vid(vector: Vector3)
		local text = string.format("%.4f,%.4f,%.4f", vector.X, vector.Y, vector.Z)
		local v = dict[text]
		if not v then
			v = editableMesh:AddVertex((vector - midpoint) * Height)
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

	local success, result = pcall(function()
		local dataModelContentAsync, v = AssetService:CreateDataModelContentAsync(Content.fromObject(editableMesh))
		if dataModelContentAsync == Enum.CreateContentResult.Success then
			local meshPartAsync = AssetService:CreateMeshPartAsync(v)
			editableMesh:Destroy()
			return meshPartAsync
		end
		return AssetService:CreateMeshPartAsync(Content.fromObject(editableMesh))
	end)
	if not success then
		warn("[EggMesh] could not create", name, result)
		return nil, midpoint
	end
	result.Name = name
	return result, midpoint
end

local v

local function buildFallback()
	local egg = Instance.new("Model")
	egg.Name = "Egg"
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Parent = egg
	egg.PrimaryPart = root
	local function piece(name: string, size: Vector3, offset: Vector3, color: Color3)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		local specialMesh = Instance.new("SpecialMesh")
		specialMesh.MeshType = Enum.MeshType.Sphere
		specialMesh.Parent = part
		part.CFrame = CFrame.new(offset)
		part:SetAttribute("Offset", offset)
		part.Parent = egg
	end
	piece("ShellLow", Vector3.new(3.9, 3.3, 3.9), Vector3.new(0, -0.8, 0), Cream)
	piece("ShellHigh", Vector3.new(3.45, 4.3, 3.45), Vector3.new(0, 0.3, 0), Cream)
	piece("Band", Vector3.new(3.98, 0.8, 3.98), Vector3.new(0, -0.7, 0), Green)
	piece("Cap", Vector3.new(2.2, 1.3, 2.2), Vector3.new(0, 1.9, 0), Green)
	for i = 0, 3 do
		local angle = math.rad(-90) + i * math.pi / 2 + math.rad(45)
		piece(
			"Spot" .. i,
			Vector3.new(0.8, 0.8, 0.8),
			newVector3(math.cos(angle) * 1.62, 0.55, math.sin(angle) * 1.62),
			Green
		)
	end
	egg:SetAttribute("Fallback", true)
	return egg
end

local callback

function EggMesh.Build()
	if v then return v end
	local success, result = pcall(callback)
	if success and result then return result end
	warn(
		"[EggMesh] EditableMesh unavailable (enable Experience Settings > Security > 'Allow Mesh / Image APIs'); using the simple fallback egg.",
		success and "" or result
	)
	v = buildFallback()
	return v
end

callback = function(): Instance?
	table.clear(valuesByKey)
	buildShell()
	decorations()
	cracks()
	local egg = Instance.new("Model")
	egg.Name = "Egg"
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new()
	root.Parent = egg
	egg.PrimaryPart = root

	local triangles = 0
	for k, value in pairs(valuesByKey) do
		triangles += #value
		local result, midpoint = emit(k, value)
		if not result then return nil end
		result.Anchored = true
		result.CanCollide = false
		result.CanQuery = false
		result.CanTouch = false
		result.CastShadow = not k:find("Crack")
		result.Color = Color3.new(1, 1, 1)
		result.Material = Enum.Material.SmoothPlastic
		if k:find("Crack") then
			result.Material = Enum.Material.Neon
			result.Color = Color3.fromRGB(255, 176, 48)
			result.Transparency = 1
		end
		local offset = (midpoint - Vector3.new(0, 0.5, 0)) * Height
		result.CFrame = CFrame.new(offset)
		result:SetAttribute("Offset", offset)
		result.Parent = egg
	end
	egg:SetAttribute("Triangles", triangles)
	v = egg
	return egg
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local dict = {}
EggMesh.LidLift = { 0.07, 0.16, 0.27 }

local function findWorldTemplate(worldId: string)
	local worldEggs = ReplicatedStorage:FindFirstChild("WorldEggs") or ReplicatedStorage:WaitForChild("WorldEggs", 3)
	if not worldEggs then return nil end
	local model = worldEggs:FindFirstChild(worldId .. "_Egg")
	if model and model:IsA("Model") then return model end
	for _, model2 in ipairs(worldEggs:GetChildren()) do
		if model2:IsA("Model") and model2:GetAttribute("WorldId") == worldId then return model2 end
	end
	return nil
end

EggMesh.RoundXZ, EggMesh.RoundY = 1.15, 0.88
local set = {
	Shell = true,
	Studs = true,
	Bands = true,
	Armor = true,
	Masonry = true,
	Bark = true,
	Ice = true,
	Patches = true,
	Cracks = true,
	Hardware = true,
	Snow = true,
}
local set2 = {
	Foliage = true,
	Vines = true,
	Tentacles = true,
	Clouds = true,
	Coral = true,
	Flames = true,
	Grass = true,
	Scrap = true,
	GoldFittings = true,
	Moss = true,
	Fossil = true,
	Bubbles = true,
}

local function convertWorldEgg(instance, worldEgg: string): Instance?
	local vector3, vector3_2 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	local minY = math.huge
	local parts = {}
	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			if part.Name:match("_Shell$") then
				vector3 = vector3:Min(part.Position - part.Size / 2)
				vector3_2 = vector3_2:Max(part.Position + part.Size / 2)
				if part:FindFirstAncestor("Upper_Section_Pivot") then
					minY = math.min(minY, part.Position.Y - part.Size.Y / 2)
				end
			end
		end
	end
	if #parts == 0 or vector3.X == math.huge then return nil end
	local midpoint = (vector3 + vector3_2) / 2
	local vector3_3 = newVector3(EggMesh.RoundXZ, EggMesh.RoundY, EggMesh.RoundXZ)
	local ratio = Height / ((vector3_2.Y - vector3.Y) * vector3_3.Y)
	local product = math.max(vector3_2.X - vector3.X, vector3_2.Z - vector3.Z) * vector3_3.X * ratio
	local egg = Instance.new("Model")
	egg.Name = "Egg"
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = CFrame.new()
	root.Parent = egg
	egg.PrimaryPart = root
	for _, part in ipairs(parts) do
		local clone = part:Clone()
		for _, child in ipairs(clone:GetChildren()) do
			if
				child:IsA("JointInstance")
				or child:IsA("Constraint")
				or child:IsA("BaseScript")
				or child:IsA("Attachment")
			then
				child:Destroy()
			end
		end
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		local match = part.Name:match("_([%a]+)$") or ""
		local vector3_4
		if set[match] then
			vector3_4 = vector3_3
		elseif set2[match] then
			vector3_4 = newVector3(vector3_3.X * 0.98, 1, vector3_3.Z * 0.98)
		else
			vector3_4 = Vector3.one
		end

		clone.Size = part.Size * vector3_4 * ratio
		local offset = (part.Position - midpoint) * vector3_3 * ratio
		clone.CFrame = CFrame.new(offset) * part.CFrame.Rotation
		clone:SetAttribute("Offset", offset)
		clone:SetAttribute("Section", part:FindFirstAncestor("Upper_Section_Pivot") and "Upper" or "Lower")
		clone.Parent = egg
	end
	local y = if minY < math.huge then (minY - midpoint.Y) * vector3_3.Y * ratio else 0
	local crack1 = Instance.new("Part")
	crack1.Name = "Crack1"
	crack1.Size = newVector3(product * 0.96, 0.22, product * 0.96)
	crack1.Material = Enum.Material.Neon
	crack1.Color = Color3.fromRGB(255, 176, 48)
	crack1.Transparency = 1
	crack1.Anchored = true
	crack1.CanCollide = false
	crack1.CanQuery = false
	crack1.CanTouch = false
	crack1.CastShadow = false
	local specialMesh = Instance.new("SpecialMesh")
	specialMesh.MeshType = Enum.MeshType.Sphere
	specialMesh.Parent = crack1
	local offset = newVector3(0, y, 0)
	crack1.CFrame = CFrame.new(offset)
	crack1:SetAttribute("Offset", offset)
	crack1.Parent = egg
	egg:SetAttribute("WorldEgg", worldEgg)
	return egg
end

function EggMesh.BuildForWorld(value: string?)
	if type(value) ~= "string" or value == "" then return nil end
	local entry = dict[value]
	if entry then return entry end
	local worldTemplate = findWorldTemplate(value)
	if not worldTemplate then
		warn("[EggMesh] no world egg template for", value, "- using the default egg for this hatch")
		return nil
	end
	local success, result = pcall(convertWorldEgg, worldTemplate, value)
	if not success or not result then
		warn("[EggMesh] could not build world egg", value, result)
		return nil
	end
	dict[value] = result
	return result
end

return EggMesh