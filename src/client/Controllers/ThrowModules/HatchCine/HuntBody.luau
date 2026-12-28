local HuntBody = {}
local identity = CFrame.identity
local newVector3 = Vector3.new

local rad = math.rad
local clamp = math.clamp

function HuntBody.look(vector3: Vector3, vector3_2: Vector3?): CFrame
	local unit = vector3.Unit
	local cross = unit:Cross(vector3_2 or Vector3.yAxis)
	if cross.Magnitude < 0.001 then cross = unit:Cross(Vector3.xAxis) end
	cross = cross.Unit
	return CFrame.fromMatrix(Vector3.zero, cross, cross:Cross(unit), -unit)
end
local look = HuntBody.look

local dict = {
	root = 7,
	W = 3,
	N = 3,
	RS = 3,
	RE = 3,
	RW = 3,
	LS = 3,
	LE = 3,
	LW = 3,
	RH = 3,
	RK = 3,
	RA = 3,
	LH = 3,
	LK = 3,
	LA = 3,
	sp = 6,
	sq = 6,
	fL = 6,
	fR = 6,
}

local keys = {
	W = "Waist",
	N = "Neck",
	RS = "RightShoulder",
	RE = "RightElbow",
	RW = "RightWrist",
	LS = "LeftShoulder",
	LE = "LeftElbow",
	LW = "LeftWrist",
	RH = "RightHip",
	RK = "RightKnee",
	RA = "RightAnkle",
	LH = "LeftHip",
	LK = "LeftKnee",
	LA = "LeftAnkle",
}

local dict2 = {
	root = 0,
	W = 0.018,
	N = 0.03,
	RS = 0.022,
	LS = 0.03,
	RE = 0.036,
	LE = 0.046,
	RW = 0.05,
	LW = 0.06,
	RH = 0,
	LH = 0,
	RK = 0.012,
	LK = 0.012,
	RA = 0.028,
	LA = 0.028,
	sp = 0.022,
	sq = 0.03,
	fL = 0,
	fR = 0,
}

local dict3 = {
	stop = { 0, 0 },
	hit = { 2.6, 2.3 },
	go = { nil, 0 },
	soft = { 0.35, 0.35 },
	land = { 1.8, 2 },
	lin = { 1, 1 },
	slam = { 2.9, 0.4 },
}

function HuntBody.compile(self)
	if self._c then return self end
	local dict4 = {}
	for k, count in pairs(dict) do
		local list = {}
		for _, v in ipairs(self) do
			local entry = v[k]
			if entry ~= nil then
				local v2 = v.E and v.E[k] or v.e
				local v3 = if type(v2) == "string" then dict3[v2] elseif type(v2) == "table" then v2 else nil
				local list2 = table.create(count, 0)
				for i = 1, count do
					list2[i] = entry[i] or 0
				end
				table.insert(list, { t = v.t, v = list2, i = v3 and v3[1], o = v3 and v3[2] })
			end
		end
		if #list > 0 then
			for i, item in ipairs(list) do
				local item2, item3 = list[i - 1], list[i + 1]
				item.m0, item.m1 = table.create(count, 0), table.create(count, 0)
				for j = 1, count do
					local v = if item2 then (item.v[j] - item2.v[j]) / math.max(0.001, item.t - item2.t) else 0
					local v2 = if item3 then (item3.v[j] - item.v[j]) / math.max(0.001, item3.t - item.t) else 0
					local value = 0
					if item2 and item3 then
						value = (v * (item3.t - item.t) + v2 * (item.t - item2.t)) / (item3.t - item2.t)
						if v * v2 < 0 then
							value *= 0.4
						else
							local max = math.min(math.abs(v), math.abs(v2)) * 2.6
							value = clamp(value, -max, max)
						end
					end
					item.m0[j] = if item.i then item.i * v else value
					item.m1[j] = if item.o then item.o * v2 else value
				end
			end
			dict4[k] = list
		end
	end
	self._c = dict4
	self.len = self.len or self[#self].t
	return self
end

local function sampleKeys(list, p: number, count: number, list2)
	local len = #list
	if p <= list[1].t then
		for i = 1, count do
			list2[i] = list[1].v[i]
		end

		return list2
	end
	if list[len].t <= p then
		for i = 1, count do
			list2[i] = list[len].v[i]
		end

		return list2
	end
	local index = 1
	while list[index + 1].t < p do
		index += 1
	end
	local item, item2 = list[index], list[index + 1]
	local difference = item2.t - item.t
	local ratio = (p - item.t) / difference
	local product, product2 = ratio * ratio, ratio * ratio * ratio
	local v = 2 * product2 - 3 * product + 1
	local sum = product2 - 2 * product + ratio
	local sum2 = -2 * product2 + 3 * product
	local difference2 = product2 - product
	for i = 1, count do
		list2[i] = v * item.v[i]
			+ sum * difference * item.m1[i]
			+ sum2 * item2.v[i]
			+ difference2 * difference * item2.m0[i]
	end
	return list2
end

function HuntBody.sample(self, p: number)
	HuntBody.compile(self)
	local lag = self.lag or 1
	local keys = {}
	for k, list in pairs(self._c) do
		keys[k] = sampleKeys(list, p - dict2[k] * lag, dict[k], {})
	end
	return keys
end

function HuntBody.breathe(dict, p: number, p2: number)
	if p2 <= 0 then return dict end
	local sin = math.sin(p * 1.9)
	local sin2 = math.sin(p * 1.9 - 0.45)
	local sin3 = math.sin(p * 0.83 + 0.6)
	local function add(key, key2, p)
		if dict[key] then dict[key][key2] += p * p2 end
	end
	add("root", 2, sin * 0.034)
	add("root", 1, sin3 * 0.04)
	add("root", 6, sin3 * 0.5)
	add("W", 1, sin * 2.3)
	add("W", 2, sin3 * 0.9)
	add("N", 1, sin2 * -1.2)
	add("N", 2, sin3 * 1.5)
	add("RS", 3, sin2 * 2)
	add("LS", 3, sin2 * -2.4)
	add("LS", 1, sin2 * 1.6)
	add("LE", 1, sin2 * 2)
	return dict
end

function HuntBody.rootCF(root): CFrame
	return CFrame.new(root[1], root[2], root[3])
		* CFrame.Angles(0, rad(root[4]), 0)
		* CFrame.Angles(rad(root[5]), 0, 0)
		* CFrame.Angles(0, 0, rad(root[6]))
		* CFrame.Angles(0, rad(root[7] or 0), 0)
end
local function dirOf(degrees: number, degrees2: number): Vector3
	local cos = math.cos(rad(degrees))
	local sin = math.sin(rad(degrees))
	local cos2 = math.cos(rad(degrees2))
	local y = math.sin(rad(degrees2))
	return newVector3(-sin * cos2, y, -cos * cos2)
end
HuntBody.dirOf = dirOf

local function basis(vector3: Vector3, vector: Vector3): CFrame
	local unit = vector3.Unit
	local vector_2 = vector - unit * vector:Dot(unit)
	if vector_2.Magnitude < 0.0001 then
		vector_2 = if math.abs(unit.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		vector_2 -= unit * vector_2:Dot(unit)
	end
	vector_2 = vector_2.Unit
	return CFrame.fromMatrix(Vector3.zero, unit, vector_2, unit:Cross(vector_2))
end
local function aim(cframe: CFrame, joint, bone: Vector3, vector: Vector3, offset: Vector3, vector3: Vector3)
	local rotation = (cframe * joint.C0).Rotation
	return basis(rotation:VectorToObjectSpace(offset), rotation:VectorToObjectSpace(vector3))
		* basis(bone, vector):Inverse()
		* joint.C1.Rotation
end

function HuntBody.foot(
	self,
	p: string,
	vector3: Vector3,
	vector: Vector3,
	vector3_2: Vector3,
	p2: number,
	alpha: number
)
	if alpha <= 0.001 then return end
	local j = self.J
	local joint = j[p .. "Hip"]
	local joint2 = j[p .. "Knee"]
	local entry = j[p .. "Ankle"]
	local lowerTorso = self.cf.LowerTorso
	local position = (lowerTorso * joint.C0).Position
	local direction = (vector - vector3_2 * vector:Dot(vector3_2)).Unit
	local cframe = look(direction, vector3_2) * CFrame.Angles(rad(-p2), 0, 0)
	local sum = vector3 + direction * 0.42
	local sum2 = sum + cframe:VectorToWorldSpace(newVector3(0, entry.height, 0.42))
	local len, len2 = joint.len, joint2.len
	local difference = sum2 - position
	local magnitude = clamp(difference.Magnitude, 0.25, (len + len2) * 0.997)
	local unit = difference.Unit
	local angle = math.acos(clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1))
	local v = direction - unit * direction:Dot(unit)
	if v.Magnitude < 0.001 then v = direction end
	v = v.Unit
	local position2 = position + (unit * math.cos(angle) + v * math.sin(angle)) * len
	local position3 = position + unit * magnitude
	local result = aim(lowerTorso, joint, joint.bone, Vector3.new(0, 0, -1), position2 - position, v)
	local product = lowerTorso * joint.C0 * result * joint.C1inv
	local result2 = aim(product, joint2, joint2.bone, Vector3.new(0, 0, -1), position3 - position2, v)
	local product2 = product * joint2.C0 * result2 * joint2.C1inv
	local product3 = (product2 * entry.C0).Rotation:Inverse() * cframe * entry.C1.Rotation
	local t = self.T
	t[joint.name] = (t[joint.name] or identity):Lerp(result, alpha)
	t[joint2.name] = (t[joint2.name] or identity):Lerp(result2, alpha)
	t[entry.name] = (t[entry.name] or identity):Lerp(product3, alpha)
	self:_fk(self.root)
end

function HuntBody.shaftAt(shaftFrom: CFrame, p: number): Vector3
	return shaftFrom.Position + shaftFrom.LookVector * p
end
function HuntBody.shaftFrom(gripPoint: Vector3, worldVector: Vector3, p: number, worldVector2: Vector3?)
	return look(worldVector, worldVector2) + (gripPoint - worldVector.Unit * p)
end

function HuntBody.pose(object, cframe: CFrame, data, options)
	options = options or {}
	local cframes = {}
	for k, key in pairs(keys) do
		local entry = data[k]
		if entry then cframes[key] = CFrame.Angles(rad(entry[1]), rad(entry[2]), rad(entry[3])) end
	end
	local product = cframe * CFrame.new(0, object.standOffset, 0) * HuntBody.rootCF(data.root)
	object:SetPose(product, cframes)
	local upVector = cframe.UpVector

	for k, degrees in pairs({ Left = data.fL, Right = data.fR }) do
		if degrees and degrees[6] > 0.001 then
			local foot = HuntBody.foot
			local product2 = cframe * newVector3(degrees[1], degrees[4], degrees[2])
			local degree = degrees[3]
			local cos = math.cos(rad(degree))
			local sin = math.sin(rad(degree))
			foot(
				object,
				k,
				product2,
				cframe:VectorToWorldSpace(newVector3(-sin * 1, 0, -cos * 1)),
				upVector,
				degrees[5],
				clamp(degrees[6], 0, 1)
			)
		end
	end

	local function weapon(list, p: string, kind: string?, len: number)
		local rotation
		if options.frame == "root" then
			rotation = product.Rotation
		elseif options.frame == "chest" then
			rotation = object.cf.UpperTorso.Rotation
		else
			rotation = cframe.Rotation
		end
		local worldVector = rotation:VectorToWorldSpace(dirOf(list[1], list[2]))
		local shaftFrom = HuntBody.shaftFrom(
			object:GripPoint(p),
			worldVector,
			(list[3] - 0.5) * len,
			rotation:VectorToWorldSpace(Vector3.yAxis)
		)
		if list[6] and list[6] ~= 0 then shaftFrom *= CFrame.Angles(0, 0, rad(list[6])) end
		if kind and list[4] > 0.001 then
			local upperTorso = object.cf.UpperTorso
			object:ArmIK(
				kind,
				HuntBody.shaftAt(shaftFrom, (list[5] - 0.5) * len),
				upperTorso.RightVector * (kind == "Left" and -0.8 or 0.8) - upperTorso.UpVector * 0.6,
				clamp(list[4], 0, 1)
			)
		end
		return shaftFrom
	end
	local shaftFrom, shaftFrom2
	if data.sp and not options.free then
		shaftFrom = weapon(data.sp, "Right", if options.twin then nil else "Left", options.len or 7.14)
	end
	if data.sq and options.twin and not options.free then
		shaftFrom2 = weapon(data.sq, "Left", nil, options.len2 or options.len or 7.14)
	end
	return shaftFrom, shaftFrom2
end

return HuntBody