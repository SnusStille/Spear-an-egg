local DuelBody = {}
local newVector3, newCFrame, identity = Vector3.new, CFrame.new, CFrame.identity
local rad = math.rad
local sin = math.sin
local cos = math.cos
local clamp = math.clamp
local abs = math.abs
local exp = math.exp

local dict = {
	stop = { 0, 0 },
	hit = { 2.2, 2 },
	go = { nil, 0 },
	soft = { 0.35, 0.35 },
	lin = { 1, 1 },
	land = { 1.7, 0.6 },
	slam = { 2.8, 0.2 },
	cut = { 0, 0 },
}
DuelBody.CH = {
	x = 0, z = 0, y = 0, yw = 0, sp = 0, tl = { 0, 0 }, a = 95, r = 0, h = { 0, 0, 0 }, w = { 0, 0, 0 },
	n = { 0, 0, 0 }, g = 0, bf = 1, tw = 0,
	ls = { -12, 0, -22 }, le = { 38, 0, 0 }, rs = { 8, 0, 12 }, re = { 20, 0, 0 }, ho = 1,
	st = { -0.5, -0.12, 8, 0.5, 0.12, -8 }, ar = 0, gl = 0, lk = 1,
	al = { 20, -40, 45, -50, 0, 0 }, sq = 0, fy = 0, ev = 0, bk = 0, fr = 0, wr = { 0, 0, 0 }, jt = 0, sw = { 0, 0 }, sy = 0, dg = 0, so = 0,
}

local dict2 = {
	g = 0.32,
	jt = 0.3,
	ev = 0.4,
	bf = 0.4,
	h = 0.6,
	ls = 0.55,
	le = 0.55,
	rs = 0.55,
	re = 0.55,
	w = 0.6,
	n = 0.6,
	tl = 0.6,
	st = 0.5,
	y = 0.6,
	lk = 0.4,
	al = 0.5,
	sw = 0.5,
	gl = 0.003,
}

function DuelBody.compile(list)
	table.sort(list, function(a, b) return a.t < b.t end)
	local result = {}
	for k, v in pairs(DuelBody.CH) do
		local count = if type(v) == "table" then #v else 1
		local list2 = {}
		for _, item in ipairs(list) do
			local entry = item[k]
			if entry ~= nil then
				local v2 = item.E and item.E[k] or item.e
				local v3 = if type(v2) == "string" then dict[v2] elseif type(v2) == "table" then v2 else nil
				local list3 = table.create(count, 0)
				if count == 1 then
					list3[1] = entry
				else
					for i = 1, count do
						list3[i] = entry[i] or 0
					end
				end

				local item2 = list2[#list2]
				if item2 and item.t - item2.t < 0.0001 then list2[#list2] = nil end
				table.insert(list2, { t = item.t, v = list3, i = v3 and v3[1], o = v3 and v3[2] })
			end
		end

		local entry = dict2[k]
		if entry then
			local i = 2
			while list2[i] do
				local item, item2 = list2[i - 1], list2[i]
				if item2.t - item.t > (if k == "gl" then 0.01 else 1) then
					table.insert(list2, i, { t = item2.t - entry, v = table.clone(item.v), i = 0, o = 0 })
					item.o = 0
					i += 1
				end
				i += 1
			end
		end
		if #list2 > 0 then
			for i, item in ipairs(list2) do
				local item2, item3 = list2[i - 1], list2[i + 1]
				item.m0, item.m1 = table.create(count, 0), table.create(count, 0)
				for j = 1, count do
					local v2 = if item2 then (item.v[j] - item2.v[j]) / math.max(0.001, item.t - item2.t) else 0
					local v3 = if item3 then (item3.v[j] - item.v[j]) / math.max(0.001, item3.t - item.t) else 0
					local clamped = 0
					if item2 and item3 then
						local value = (v2 * (item3.t - item.t) + v3 * (item.t - item2.t)) / (item3.t - item2.t)
						if v2 * v3 <= 0 then
							clamped = 0
						else
							local max = math.min(abs(v2), abs(v3)) * 2.4
							clamped = clamp(value, -max, max)
						end
					end
					item.m0[j] = if item.i then item.i * v2 else clamped
					item.m1[j] = if item.o then item.o * v3 else clamped
				end
			end
			result[k] = { n = count, k = list2 }
		end
	end
	result._t0, result._t1 = list[1].t, list[#list].t
	return result
end
local function at(p, x, list)
	local k, n = p.k, p.n
	local len = #k
	if x <= k[1].t then
		for i = 1, n do
			list[i] = k[1].v[i]
		end

		return list
	end
	if k[len].t <= x then
		for i = 1, n do
			list[i] = k[len].v[i]
		end

		return list
	end
	local v, v2 = 1, len
	while v2 - v > 1 do
		local v3 = (v + v2) // 2
		if k[v3].t <= x then
			v = v3
		else
			v2 = v3
		end
	end
	local entry, entry2 = k[v], k[v2]
	local difference = entry2.t - entry.t
	local v3 = (x - entry.t) / difference
	if difference < 0.0045 then v3 = if v3 < 0.5 then 0 else 1 end
	local product, product2 = v3 * v3, v3 * v3 * v3
	local v4 = 2 * product2 - 3 * product + 1
	local sum = product2 - 2 * product + v3
	local sum2 = -2 * product2 + 3 * product
	local difference2 = product2 - product
	for i = 1, n do
		list[i] = v4 * entry.v[i]
			+ sum * difference * entry.m1[i]
			+ sum2 * entry2.v[i]
			+ difference2 * difference * entry2.m0[i]
	end
	return list
end
function DuelBody.val(dict, key, p)
	local entry = DuelBody.CH[key]
	local entry2 = dict[key]
	if not entry2 then return if type(entry) == "table" then table.clone(entry) else entry end
	local result = at(entry2, p, table.create(entry2.n, 0))
	return if entry2.n == 1 then result[1] else result
end

function DuelBody.sample(p, p2, value: number?)
	value = value or 1
	local vals = {}
	for k in pairs(DuelBody.CH) do
		vals[k] = DuelBody.val(p, k, p2)
	end
	vals.aH, vals.rH = DuelBody.val(p, "a", p2 + 0.055 * value), DuelBody.val(p, "r", p2 + 0.055 * value)
	vals.aC, vals.rC = DuelBody.val(p, "a", p2 + 0.028 * value), DuelBody.val(p, "r", p2 + 0.028 * value)
	return vals
end
function DuelBody.mix(dict, items, p: number)
	if p <= 0 then return dict end
	if p >= 1 then return items end
	local result = {}
	for k, item in pairs(items) do
		local entry = dict[k]
		if type(item) == "table" then
			local list = {}
			for i = 1, #item do
				list[i] = entry[i] + (item[i] - entry[i]) * p
			end
			result[k] = list
		elseif k == "r" or k == "rH" or k == "rC" or k == "yw" or k == "sp" then
			local v = (item - entry + 180) % 360 - 180
			result[k] = entry + v * p
		else
			result[k] = entry + (item - entry) * p
		end
	end
	return result
end

local function basis(p, vector): CFrame
	local unit = p.Unit
	local vector_2 = vector - unit * vector:Dot(unit)
	if vector_2.Magnitude < 0.0001 then
		vector_2 = if abs(unit.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		vector_2 -= unit * vector_2:Dot(unit)
	end
	vector_2 = vector_2.Unit
	return CFrame.fromMatrix(Vector3.zero, unit, vector_2, unit:Cross(vector_2))
end
local function aim(p, joint, bone, vector, offset, cross)
	local rotation = (p * joint.C0).Rotation
	return basis(rotation:VectorToObjectSpace(offset), rotation:VectorToObjectSpace(cross))
		* basis(bone, vector):Inverse()
		* joint.C1.Rotation
end
local function look(direction, p): CFrame
	local unit = direction.Unit
	local cross = unit:Cross(p or Vector3.yAxis)
	if cross.Magnitude < 0.001 then cross = unit:Cross(Vector3.xAxis) end
	cross = cross.Unit
	return CFrame.fromMatrix(Vector3.zero, cross, cross:Cross(unit), -unit)
end
DuelBody.look = look
local function E3(list): CFrame
	return CFrame.Angles(rad(list[1]), 0, 0) * CFrame.Angles(0, rad(list[2]), 0) * CFrame.Angles(0, 0, rad(list[3]))
end
local function smooth(value)
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
DuelBody.smooth = smooth
function DuelBody.seg(p, p2, p3): number
	return clamp((p - p2) / (p3 - p2), 0, 1)
end
function DuelBody.ease(p, p2, p3)
	return smooth((p - p2) / (p3 - p2))
end

local function closest(p, p2, p3, p4)
	local vector, vector_2, difference = p2 - p, p4 - p3, p - p3
	local dot = vector:Dot(vector)
	local vectorDot = vector_2:Dot(vector_2)
	local dot2 = vector_2:Dot(difference)
	local dot3 = vector:Dot(difference)
	local dot4 = vector:Dot(vector_2)
	local difference2 = dot * vectorDot - dot4 * dot4
	local clamped = if difference2 > 1e-6 then clamp((dot4 * dot2 - dot3 * vectorDot) / difference2, 0, 1) else 0.5
	local v = (dot4 * clamped + dot2) / vectorDot
	if v < 0 then
		v = 0
		clamped = clamp(-dot3 / dot, 0, 1)
	elseif v > 1 then
		v = 1
		clamped = clamp((dot4 - dot3) / dot, 0, 1)
	end
	return clamped, v
end
DuelBody.closest = closest

local class = {}
class.__index = class
function DuelBody.spring(w, p: number?)
	return setmetatable({ x = Vector3.zero, v = Vector3.zero, w = w or 16, d = p or 0.42 }, class)
end
function class:push(amount)
	self.v += amount
end
function class:step(dt, p)
	local count = math.max(1, math.ceil(dt * 120))
	local ratio = dt / count
	for _ = 1, count do
		self.v += ((p or Vector3.zero) - self.x) * (self.w * self.w * ratio) - self.v * (2 * self.d * self.w * ratio)
		self.x += self.v * ratio
	end
	return self.x
end

local class2 = {}
class2.__index = class2

function DuelBody.fighter(p, data)
	local self = setmetatable({ A = p, k = data.k, s = data.s or 1, name = data.name }, class2)
	self.tip, self.throat, self.pommel, self.seal = 13.2 * data.k, 3.5 * data.k, -1.37 * data.k, 2.2 * data.k
	self.left2 = data.left2 or -1.25 * data.k * 1.15
	self.lean, self.kick, self.head = DuelBody.spring(9, 0.6), DuelBody.spring(21, 0.34), DuelBody.spring(14, 0.5)
	self.dip = DuelBody.spring(15, 0.42)
	self.arm = DuelBody.spring(17, 0.62)
	self.feet = { Left = {}, Right = {} }
	self.el = {}
	self.fw = 1
	self.armR = p.J.RightShoulder.len + p.J.RightElbow.len + p.J.RightWrist.gripDrop
	self.pivotY = p.J.RightShoulder.C0.Position.Y

	local head = p.parts and p.parts.Head
	self.headR = if data.name == "P" then (if head then head.Size * 0.49 else Vector3.new(0.58, 0.58, 0.58)) else nil
	self.low = Vector3.zero
	self.events = {}
	return self
end
function class2:reset()
	self.feet = { Left = {}, Right = {} }
	self.lastG, self.lastV, self.lastYaw, self.el = nil, nil, nil, {}
	self.low = Vector3.zero
	for _, key in ipairs({ "lean", "kick", "head", "dip" }) do
		self[key].x, self[key].v = Vector3.zero, Vector3.zero
	end
end

function class2:hit(p: Vector3, p2)
	local localVector = self.F and self.F.Rotation:VectorToObjectSpace(p) or p

	local s = self.S
	local v = if s then cos(rad(s.r)) * (s.a < 0 and -1 or 1) else 0
	self.kick:push(newVector3(localVector.Z * 4.6, -v * 3.4, localVector.X * 3 + v * 1.6) * p2 * 30)
	self.dip:push((newVector3(0, -1.6 * p2 * 20, 0)))
end

local function armIK(object, p, p2, vector, alpha)
	if alpha <= 0 then return end
	local j = object.J
	local joint = j[p .. "Shoulder"]
	local joint2 = j[p .. "Elbow"]
	local entry = j[p .. "Wrist"]
	local upperTorso = object.cf.UpperTorso
	local position = (upperTorso * joint.C0).Position
	local v = p2 - position
	if v.Magnitude < 0.001 then v = -Vector3.yAxis end
	local len = joint.len
	local sum = joint2.len + entry.gripDrop
	local magnitude = clamp(v.Magnitude, 0.1, (len + sum) * 0.998)
	local unit = v.Unit
	local angle = math.acos(clamp((len * len + magnitude * magnitude - sum * sum) / (2 * len * magnitude), -1, 1))
	local v2 = vector - unit * vector:Dot(unit)
	if v2.Magnitude < 0.001 then v2 = -Vector3.yAxis - unit * -Vector3.yAxis:Dot(unit) end
	v2 = v2.Unit
	local position2 = position + (unit * cos(angle) + v2 * sin(angle)) * len
	local position3 = position + unit * magnitude
	local cross = unit:Cross(v2)
	local result = aim(
		upperTorso,
		joint,
		joint.bone,
		Vector3.new(0, 0, -1),
		position2 - position,
		(position2 - position).Unit:Cross(cross)
	)
	local product = upperTorso * joint.C0 * result * joint.C1inv
	local result2 = aim(
		product,
		joint2,
		joint2.bone,
		Vector3.new(0, 0, -1),
		position3 - position2,
		(position3 - position2).Unit:Cross(cross)
	)
	local t = object.T
	t[joint.name] = (t[joint.name] or identity):Lerp(result, alpha)
	t[joint2.name] = (t[joint2.name] or identity):Lerp(result2, alpha)
	object:_fk(object.root)
end

local function offAxis(p, p2): boolean
	local entry, entry2 = p.J[p2 .. "Elbow"], p.J[p2 .. "Wrist"]
	local vector = entry2.gripLocal and entry2.gripLocal - entry2.C1.Position
	local bone = entry.bone
	if not vector or bone.Magnitude < 0.001 then return false end
	return (vector - bone.Unit * vector:Dot(bone.Unit)).Magnitude > 0.08
end
local armIK2 = armIK
local function armIK3(p, key, p2, p3, p4: number)
	p.off = p.off or { Left = offAxis(p, "Left"), Right = offAxis(p, "Right") }
	if not p.off[key] or p4 < 0.02 then return armIK2(p, key, p2, p3, p4) end
	local text, text2 = key .. "Shoulder", key .. "Elbow"
	local entry, entry2 = p.T[text], p.T[text2]
	armIK2(p, key, p2, p3, 1)
	local v = p2
	for _ = 1, 4 do
		local difference = p2 - p:GripPoint(key)
		if difference.Magnitude < 0.02 or difference.Magnitude > 2.5 then
			break
		end
		v += difference * 0.9
		armIK2(p, key, v, p3, 1)
	end
	if p4 < 0.999 then
		local t, aT = p.T, p.T
		t[text] = entry
		aT[text2] = entry2
		armIK2(p, key, v, p3, p4)
	end
end

local function ankleUp(p, p2, degrees)
	local height = p.J[p2 .. "Ankle"].height
	return height * cos(rad(degrees)) + 0.42 * (height / 0.41) * sin(rad(degrees))
end

local function footIK(p, kind: string, p2, vector, upVector, p3, alpha)
	if alpha <= 0.001 then return end
	local j = p.J
	local joint = j[kind .. "Hip"]
	local joint2 = j[kind .. "Knee"]
	local entry = j[kind .. "Ankle"]
	local lowerTorso = p.cf.LowerTorso
	local position = (lowerTorso * joint.C0).Position
	local direction = (vector - upVector * vector:Dot(upVector)).Unit
	local z = 0.42 * (entry.height / 0.41)
	local cframe = look(direction, upVector) * CFrame.Angles(rad(-p3), 0, 0)
	local sum = p2 + direction * z
	local sum2 = sum + cframe:VectorToWorldSpace((newVector3(0, entry.height, z)))
	local len, len2 = joint.len, joint2.len
	local difference = sum2 - position
	local magnitude = clamp(difference.Magnitude, 0.25, (len + len2) * 0.997)
	local unit = difference.Unit
	local angle = math.acos(clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1))

	local vector_2 = direction:Cross(upVector) * 0.55
		+ lowerTorso.RightVector * 0.5
		+ lowerTorso.LookVector * (kind == "Left" and 0.12 or -0.12)
	vector_2 -= unit * vector_2:Dot(unit)
	if vector_2.Magnitude < 0.01 then
		vector_2 = direction:Cross(upVector) - unit * direction:Cross(upVector):Dot(unit)
	end
	local cross = vector_2.Unit:Cross(unit)
	local position2 = position + (unit * cos(angle) + cross * sin(angle)) * len
	local position3 = position + unit * magnitude
	local unitCross = unit:Cross(cross)
	local result = aim(
		lowerTorso,
		joint,
		joint.bone,
		Vector3.new(0, 0, -1),
		position2 - position,
		unitCross:Cross((position2 - position).Unit)
	)
	local product = lowerTorso * joint.C0 * result * joint.C1inv
	local result2 = aim(
		product,
		joint2,
		joint2.bone,
		Vector3.new(0, 0, -1),
		position3 - position2,
		unitCross:Cross((position3 - position2).Unit)
	)
	local product2 = product * joint2.C0 * result2 * joint2.C1inv
	local product3 = (product2 * entry.C0).Rotation:Inverse() * cframe * entry.C1.Rotation
	local t = p.T
	t[joint.name] = (t[joint.name] or identity):Lerp(result, alpha)
	t[joint2.name] = (t[joint2.name] or identity):Lerp(result2, alpha)
	t[entry.name] = (t[entry.name] or identity):Lerp(product3, alpha)
	p:_fk(p.root)
end

function class2:stamp(key, p: number, hi)
	local foot = self.feet[key]
	if foot.p and not foot.u then
		local p2 = foot.p
		local y = foot.y
		local dur = math.max(0.06, p)
		foot.u = 0
		foot.from = p2
		foot.fy = y
		foot.dur = dur
		foot.hi = hi or 0.4
	end
end

local function blade(angle, angle2)
	angle = rad(angle)
	angle2 = rad(angle2)
	local vector3 = newVector3(cos(angle2), sin(angle2), 0)
	return
		Vector3.new(0, 0, -1) * cos(angle) + vector3 * sin(angle),
		vector3 * cos(angle) - Vector3.new(0, 0, -1) * sin(angle),
		vector3
end
DuelBody.blade = blade

local function gripAuto(p: number, degrees): Vector3
	local sin2 = sin(rad(clamp(p, -150, 150)))
	local cos2 = cos(rad(clamp(p, -150, 150)))
	local cos3 = cos(rad(degrees))
	local sin3 = sin(rad(degrees))
	local product = sin2 * cos3
	local x = product * (product > 0 and 1 or 0.72) + 0.18
	local y = sin2 * sin3 * 0.95 + -0.42 + (1 - abs(sin2)) * 0.06
	local z = -(math.max(0, cos2) * 0.62 + 0.62 + (1 - abs(sin2)) * 0.16 - math.max(0, sin2 * cos3) * 0.34 - math.max(0, -cos2) * 0.1)
	return (newVector3(x, y, z))
end

local function gripOne(degrees, degrees2)
	degrees = clamp(degrees, -150, 150)
	local cos2 = math.max(0, cos(rad(degrees)))
	local product = sin(rad(degrees)) * cos(rad(degrees2))
	local clamped = math.max(0, -product)
	local angle = rad(degrees * 0.72)
	local v = cos2 * 0.3 + 1.14
	local vector3 = newVector3(cos(rad(degrees2)), sin(rad(degrees2)), 0)
	return newVector3(1 - cos2 * 0.46 - clamped * 0.42, -0.26, clamped * -0.62)
		+ (Vector3.new(0, 0, -1) * cos(angle) + vector3 * sin(angle)) * v
end

local config = { hit = { -30, -44, 48 }, right = { 60, -16, 64 }, left = { -16, -54, 34 }, high = { 46, -34, 46 } }
function class2:_free(state, dt)
	local sin2 = sin(rad(clamp(state.aC, -110, 110)))
	local value = sin2 * cos(rad(state.rC))
	local product = sin2 * sin(rad(state.rC))
	local vector3 = newVector3(config.hit[1], config.hit[2], config.hit[3])
	local function to(list, value: number)
		vector3 = vector3:Lerp(newVector3(list[1], list[2], list[3]), clamp(value, 0, 1))
	end
	if value > 0 then
		to(config.right, value)
	else
		to(config.left, -value)
	end
	to(config.high, math.max(0, product) * 0.9)
	return self.arm:step(dt, vector3)
end

function class2:_floor(grip, vector, edge)
	local s, upVector = self.S, self.stage.UpVector
	local sum = (grip - self.stage.Position):Dot(upVector) - s.fy - 0.07 + s.dg
	local value = -sum / self.tip
	if value <= vector:Dot(upVector) then return vector, edge end
	value = clamp(value, -0.98, 0.98)
	local difference = vector - upVector * vector:Dot(upVector)
	local v = if difference.Magnitude > 0.01 then difference.Unit else self.F.LookVector
	local sum2 = v * math.sqrt(1 - value * value) + upVector * value
	local cross = vector:Cross(sum2)
	if cross.Magnitude > 0.00001 then
		edge = CFrame.fromAxisAngle(cross.Unit, math.asin(clamp(cross.Magnitude, -1, 1))):VectorToWorldSpace(edge)
	end
	return sum2, edge
end

function class2:_pole(key, p, vector, dt)
	local upperTorso = self.A.cf.UpperTorso
	local position = (upperTorso * self.A.J[key .. "Shoulder"].C0).Position
	local vector_2 = p - position
	if vector_2.Magnitude < 0.001 then return vector end
	vector_2 = vector_2.Unit
	local v = vector - vector_2 * vector:Dot(vector_2)
	local vector_3 = self.el[key]
	if vector_3 then
		vector_3 = upperTorso:VectorToWorldSpace(vector_3)
		vector_3 -= vector_2 * vector_3:Dot(vector_2)
		if vector_3.Magnitude > 0.01 and v.Magnitude > 0.001 then
			vector_3 = vector_3.Unit
			local clamped = clamp(v.Magnitude / vector.Magnitude * 1.8, 0.15, 1)
			local value = math.atan2(vector_2:Dot(vector_3:Cross(v)), vector_3:Dot(v))
			local max = 14.660765716752369 * dt * clamped
			v = CFrame.fromAxisAngle(vector_2, clamp(value, -max, max)):VectorToWorldSpace(vector_3)
		end
	end
	if v.Magnitude < 0.001 then return vector end
	v = v.Unit
	self.el[key] = upperTorso:VectorToObjectSpace(v)
	return v
end

function class2:body(stage, state, dt, p)
	local a, s = self.A, self.s
	local g = state.g
	state.g0 = g
	state.g = 0
	local upVector = stage.UpVector
	local degrees = state.yw + state.sp
	local cframe = stage * newCFrame(state.x, state.fy, state.z)
	local cframe2 = cframe * CFrame.Angles(0, rad(degrees), 0)
	if state.so ~= 0 then
		local cframe3 = newCFrame(0, a.standOffset + state.y * s, 0)
		cframe2 = cframe2 * cframe3 * CFrame.Angles(rad(-state.so), 0, 0) * cframe3:Inverse()
	end
	self.F = cframe2
	self.S = state
	self.stage = stage

	local position = cframe.Position
	local vel = if self.lastG and dt > 0 then (position - self.lastG) / dt else Vector3.zero
	if vel.Magnitude > 260 then vel = Vector3.zero end
	self.lastV = self.lastV or vel
	local v = if dt > 0 then (vel - self.lastV) / dt else Vector3.zero
	self.lastV += (vel - self.lastV) * (1 - exp(-dt * 22))
	self.dG = if self.lastG then position - self.lastG else Vector3.zero
	if self.dG.Magnitude > 12 then self.dG = Vector3.zero end
	self.lastG = position
	self.vel = vel
	local localVector = cframe2.Rotation:VectorToObjectSpace(vel * 0.32 + v * 0.045)
	local vector3 = newVector3(clamp(-localVector.Z, -30, 30), 0, clamp(localVector.X, -24, 24))
	local vector = self.lean:step(dt, vector3)
	local vector_2 = self.kick:step(dt)
	if state.jt > 0 then
		self.jt = (self.jt or 0) + dt
		local angle = self.jt * 41
		vector_2 += newVector3(sin(angle) + sin(angle * 1.73 + 1), sin(angle * 1.31 + 2) * 0.8, sin(angle * 0.87))
			* state.jt
			* 0.55
	end
	local result = self.dip:step(dt)
	local remaining = 1 - state.ar

	local function twist(value: number, degrees): number
		return -sin(rad(clamp(value, -115, 115))) * cos(rad(degrees))
	end
	local degrees2 = twist(state.aH, state.rH) * (26 - 4 * g) * state.bf
	local product = twist(state.aC, state.rC) * (44 - 10 * g) * state.bf
	local product2 = sin(rad(clamp(state.aC, -115, 115))) * sin(rad(state.rC))
	local sin2 = math.max(0, sin(rad(state.aC)))
	sin2 += (abs(sin(rad(state.aC))) - sin2) * state.sy
	local product3 = (-((1 - sin2) * 8 + 4) + product2 * 20) * state.bf
	local product4 = -sin(rad(clamp(state.aC, -115, 115))) * cos(rad(state.rC)) * sin(rad(state.rC)) * 14 * state.bf
	local standOffset = a.standOffset
	local cframe3 = cframe2
		* newCFrame(
			state.sw[2] * s * remaining,
			standOffset + (state.y + result.Y * 0.045 * remaining) * s,
			-state.sw[1] * s * remaining
		)
		* CFrame.Angles(rad(-state.tl[1] - vector.X * 0.45), 0, rad(state.tl[2] - vector.Z * 0.45))
		* CFrame.Angles(0, rad(degrees2), 0)
	if self.low.Magnitude > 0.001 then cframe3 += self.low end
	local state2 = {
		Waist = CFrame.Angles(rad(product3 + state.w[1] - vector.X * 0.35 + vector_2.X), 0, 0)
			* CFrame.Angles(0, rad(product + state.w[2] + vector_2.Y), 0)
			* CFrame.Angles(0, 0, rad(product4 + state.w[3] + vector_2.Z)),
		Neck = E3(state.n), RightWrist = E3(state.wr),
		LeftShoulder = E3(state.ls), LeftElbow = E3(state.le), RightShoulder = E3(state.rs), RightElbow = E3(state.re),
	}
	local free = self:_free(state, dt)
	if g > 0.001 then
		local alpha = smooth(g)
		state2.LeftShoulder = state2.LeftShoulder:Lerp(E3({ free.X, 0, free.Y }), alpha)
		state2.LeftElbow = state2.LeftElbow:Lerp(E3({ math.max(4, free.Z), 0, 0 }), alpha)
	end
	if state.ar > 0 then
		local al = state.al
		state2.LeftHip, state2.LeftKnee = CFrame.Angles(rad(al[1]), 0, rad(al[5])), CFrame.Angles(rad(al[2]), 0, 0)
		state2.RightHip, state2.RightKnee = CFrame.Angles(rad(al[3]), 0, rad(al[6])), CFrame.Angles(rad(al[4]), 0, 0)
	end
	a:SetPose(cframe3, state2)

	self:_feet(cframe2, state, dt, upVector, degrees)

	local minValue = 0
	local stagePosition = stage.Position
	for _, key in ipairs({ "LeftFoot", "RightFoot" }) do
		local entry = a.cf[key]
		local halfSize = self.headR and a.parts and a.parts[key] and a.parts[key].Size * 0.5
		local difference = (entry.Position - stagePosition):Dot(upVector)
			- (if halfSize then abs((entry.RightVector:Dot(upVector))) * halfSize.X * 0.96 + abs((entry.UpVector:Dot(upVector))) * halfSize.Y + abs((entry.LookVector:Dot(upVector))) * halfSize.Z * 0.96 else (abs((entry.RightVector:Dot(upVector))) * 0.48 + abs((entry.UpVector:Dot(upVector))) * 0.155 + abs((entry.LookVector:Dot(upVector))) * 0.5) * s)
		minValue = math.min(minValue, difference + 0.05)
	end
	if minValue < -0.02 then a:Lift(-minValue) end

	if p and state.lk > 0.01 then
		local neck = a.J.Neck
		local cframe4 = a.cf.UpperTorso * neck.C0
		local cframeLocalVector = cframe4:VectorToObjectSpace(p - a.cf.Head.Position)
		if cframeLocalVector.Magnitude > 0.05 then
			local y = clamp(math.atan2(-cframeLocalVector.X, -cframeLocalVector.Z), math.rad(-72), math.rad(72))
			local x = clamp(
				math.atan2(
					cframeLocalVector.Y,
					math.sqrt(cframeLocalVector.X * cframeLocalVector.X + cframeLocalVector.Z * cframeLocalVector.Z)
				),
				math.rad(-42),
				math.rad(42)
			)
			local headVector = self.head:step(dt, (newVector3(x, y, 0)))
			a.T.Neck = CFrame.fromEulerAnglesYXZ(headVector.X * state.lk, headVector.Y * state.lk, 0) * E3(state.n)
			a:_fk(a.root)
		end
	end
	local vector_3, v2 = blade(state.a, state.r)
	if state.ev ~= 0 then
		local cross = vector_3:Cross(Vector3.yAxis)
		if cross.Magnitude > 0.001 then
			local cframe4 = CFrame.fromAxisAngle(cross.Unit, rad(state.ev))
			vector_3 = cframe4:VectorToWorldSpace(vector_3)
			v2 = cframe4:VectorToWorldSpace(v2)
		end
	end
	local upperTorso = a.cf.UpperTorso
	local position2 = (upperTorso * newCFrame(0, self.pivotY, 0)).Position
	local cframe4 = cframe2.Rotation * CFrame.Angles(rad(-state.tl[1] * 0.8), 0, rad(state.tl[2] * 0.8))
	self.R = cframe4
	local grip = position2
		+ cframe4:VectorToWorldSpace(
			(if g > 0.001 then gripAuto(state.a, state.r):Lerp(gripOne(state.a, state.r), smooth(g)) else gripAuto(state.a, state.r))
				+ newVector3(state.h[1], state.h[2], state.h[3])
		)
			* s
	local dir = cframe4:VectorToWorldSpace(vector_3)
	local edge = cframe4:VectorToWorldSpace(v2)

	if self.headR and state.ho > 0.5 and state.fr < 0.5 and state.bk < 0.5 then
		local head = a.cf.Head
		local headR = self.headR
		local vector_4 = head:PointToObjectSpace(grip + dir * self.throat * 0.5) / headR
		local vector_5 = head:PointToObjectSpace(grip + dir * self.tip) / headR - vector_4
		local sum = vector_4 + vector_5 * clamp(-vector_4:Dot(vector_5) / math.max(vector_5:Dot(vector_5), 1e-6), 0, 1)
		local magnitude = sum.Magnitude
		if magnitude < 1 then
			grip += head:VectorToWorldSpace(
				(if magnitude > 0.05 then sum / magnitude else Vector3.new(0, 0, -1)) * (1 - magnitude) * headR
			)
		end
	end

	if state.g > 0.5 and state.fr < 0.5 and state.bk < 0.5 then
		local j = a.J
		local position3 = (upperTorso * j.LeftShoulder.C0).Position
		local position4 = (upperTorso * j.RightShoulder.C0).Position
		local max = (j.LeftShoulder.len + j.LeftElbow.len) * 0.99 + j.LeftWrist.gripDrop
		local max2 = (j.RightShoulder.len + j.RightElbow.len) * 0.99 + j.RightWrist.gripDrop

		local min = abs(j.LeftElbow.len + j.LeftWrist.gripDrop - j.LeftShoulder.len) * 1.03
		local min2 = abs(j.RightElbow.len + j.RightWrist.gripDrop - j.RightShoulder.len) * 1.03
		local smoothed = smooth((state.g - 0.5) * 2)
		for i = 1, 6 do
			local difference = grip + dir * self.left2 - position3
			local magnitude = difference.Magnitude
			magnitude -= clamp(magnitude, min, max)
			if magnitude ~= 0 then grip -= difference.Unit * magnitude * smoothed end
			local difference2 = grip - position4
			local magnitude2 = difference2.Magnitude
			magnitude2 -= clamp(magnitude2, min2, max2)
			if i < 6 and magnitude2 ~= 0 then grip -= difference2.Unit * magnitude2 * smoothed end
			if abs(magnitude) <= 0.001 and abs(magnitude2) <= 0.001 then
				break
			end
		end
	end

	local v3
	local alpha = 0
	if state.fr > 0.001 and self.free then
		v3 = self.free
		alpha = state.fr
	elseif state.bk > 0.001 then
		v3 = self:backCF()
		alpha = state.bk
	end
	if v3 then
		local cframe5 = CFrame.fromMatrix(grip, edge, dir, edge:Cross(dir))
		local v4 = if state.fr > 0.001 and self.free then cframe5:Lerp(v3, alpha) else self:_draw(cframe5, v3, alpha)
		grip = v4.Position
		dir = v4.UpVector
		edge = v4.RightVector
	end

	local vector3_2 = Vector3.zero
	if state.ho > 0.02 and alpha > 0.5 and state.bk < 0.01 then
		local j = a.J
		local difference = grip - (upperTorso * j.RightShoulder.C0).Position
		local difference2 = difference.Magnitude
			- ((j.RightShoulder.len + j.RightElbow.len) * 0.985 + j.RightWrist.gripDrop)
		if difference2 > 0 then
			vector3_2 = self.low + difference.Unit * difference2 * smooth(state.ho)
		else
			vector3_2 = self.low
				- (if self.low.Magnitude > 0.001 then self.low.Unit * math.min(self.low.Magnitude, -difference2) else Vector3.zero)
		end
		if vector3_2.Magnitude > 1.5 then vector3_2 = vector3_2.Unit * 1.5 end
	end
	self.low += (vector3_2 - self.low) * (1 - exp(-dt * (vector3_2.Magnitude > 0 and 22 or 7)))
	self.keyed = { grip = grip }
	if state.ho > 0.001 then
		local vector_4 = upperTorso.RightVector * 0.75
			- upperTorso.UpVector * (0.75 - 1.3 * state.bk)
			- upperTorso.LookVector * 0.25
		armIK3(a, "Right", grip, self:_pole("Right", grip, vector_4, dt), state.ho)
		if state.ho > 0.99 and state.bk < 0.01 then
			grip = grip:Lerp(a:GripPoint("Right"), 1 - alpha)
		elseif alpha < 0.01 and state.ho > 0.99 then
			grip = a:GripPoint("Right")
		end
	end
	if self.headR and state.ho > 0.5 and alpha < 0.5 then
		local head = a.cf.Head
		local headR = self.headR
		local vector_4 = head:PointToObjectSpace(grip) / headR
		local ratio = head:PointToObjectSpace(grip + dir * self.tip) / headR
		local vector_5 = ratio - vector_4
		local clamped = clamp(-vector_4:Dot(vector_5) / math.max(vector_5:Dot(vector_5), 1e-6), 0, 1)
		local sum = vector_4 + vector_5 * clamped
		local magnitude = sum.Magnitude
		if magnitude < 1 and clamped > 0.04 then
			local worldVector = head:VectorToWorldSpace(
				(if magnitude > 0.05 then sum / magnitude else Vector3.new(0, 0, -1)) * (1 - magnitude) * headR
			)
			local sum2 = dir * self.tip * clamped + worldVector
			if sum2.Magnitude > 0.001 then
				local cross = dir:Cross(sum2.Unit)
				if cross.Magnitude > 0.0001 then
					local cframe5 = CFrame.fromAxisAngle(
						cross.Unit,
						math.min(math.asin(clamp(cross.Magnitude, 0, 1)), math.rad(55))
					)
					dir = cframe5:VectorToWorldSpace(dir)
					edge = cframe5:VectorToWorldSpace(edge)
				end
			end
		end
	end
	if alpha < 0.5 then dir, edge = self:_floor(grip, dir, edge) end
	if self.reach then
		for k, v4 in pairs(self.reach) do
			if v4.w > 0 then
				armIK3(
					a,
					k,
					v4.p,
					upperTorso.RightVector * (k == "Right" and 0.8 or -0.8) - upperTorso.UpVector * 0.6,
					v4.w
				)
			end
		end
	end
	self.grip = grip
	self.dir = dir
	self.edge = edge
	self.dt = dt
end

function class2:_draw(cframe, cframe2, alpha)
	if alpha >= 0.999 then return cframe2 end
	if alpha <= 0.001 then return cframe end
	local upperTorso = self.A.cf.UpperTorso
	local s = self.s
	local alpha2 = 1 - alpha
	local function turn(cframe, vector3, vector3_2)
		local localVector = upperTorso:VectorToObjectSpace(cframe.UpVector)
		local unit = vector3_2.Unit
		local cross = localVector:Cross(unit)
		local v
		if cross.Magnitude > 0.0001 then
			v = CFrame.fromAxisAngle(cross.Unit, math.acos(clamp(localVector:Dot(unit), -1, 1)))
		else
			v = identity
		end
		return upperTorso * (newCFrame(vector3 * s) * v * upperTorso:ToObjectSpace(cframe).Rotation)
	end
	local cframe3 = turn(cframe2, Vector3.new(1.75, 2.6, 1), Vector3.new(-0.22, -0.5, 0.85))
	local turn2 = turn(cframe3, Vector3.new(1.8, 2.7, 0.35), Vector3.new(0.4, 0.55, 1))
	local lerped = cframe2:Lerp(cframe3, alpha2)
	local lerped2 = cframe3:Lerp(turn2, alpha2)
	local lerped3 = turn2:Lerp(cframe, alpha2)
	return lerped:Lerp(lerped2, alpha2):Lerp(lerped2:Lerp(lerped3, alpha2), alpha2)
end

function class2:backCF()
	local upperTorso = self.A.cf.UpperTorso
	local s = self.s
	local back = self.back or { 1.35, 1.35, 0.86, 52 }
	local angle = rad(back[4])
	local unit = newVector3(-sin(angle), -cos(angle), 0.03).Unit
	local vector = newVector3(cos(angle), -sin(angle), 0)
	return upperTorso * CFrame.fromMatrix(newVector3(back[1], back[2], back[3]) * s, vector, unit, vector:Cross(unit))
end

function class2:_feet(p, data, dt, upVector, degrees)
	local a, s = self.A, self.s
	local j = a.J
	local air = data.ar > 0.5
	self.fw += ((air and 0 or 1) - self.fw) * (1 - exp(-dt * (air and 20 or 30)))
	local st = data.st
	local dict = { Left = { st[1], st[2], st[3] }, Right = { st[4], st[5], st[6] } }
	local magnitude = self.vel and newVector3(self.vel.X, 0, self.vel.Z).Magnitude or 0
	local scaledMagnitude = clamp(magnitude / 16, 0, 1)
	for k, v in pairs(dict) do
		local foot = self.feet[k]
		local product = p * newVector3(v[1] * s, 0, v[2] * s)
		local y = degrees + v[3]
		if air then
			foot.u, foot.lift, foot.hi = nil, 0, nil
			if foot.p then
				if not self.air then
					foot.loc, foot.yl = a.cf.LowerTorso:PointToObjectSpace(foot.p), foot.y - degrees
				end
				if self.fw < 0.04 or not foot.loc then
					foot.p = nil
				else
					foot.p, foot.y = a.cf.LowerTorso * foot.loc, degrees + foot.yl
				end
			end
		else
			if not foot.p or self.air then
				foot.p = product
				foot.y = y
				foot.u = nil
				table.insert(self.events, { "plant", k, product })
			end
			if data.gl > 0.5 then
				local v2 = exp(-dt * 30)
				local product2 = (foot.p - product) * v2
				if product2.Magnitude > 0.45 * s then product2 = product2.Unit * 0.45 * s end
				local sum = product + product2
				local y2 = foot.y + ((y - foot.y + 180) % 360 - 180) * (1 - v2)
				foot.p = sum
				foot.y = y2
				foot.u = nil
				foot.lift = 0
				foot.hi = nil
			elseif foot.u then
				foot.u += dt / foot.dur
				local difference = foot.from - product
				if difference.Magnitude > 2 * s then
					foot.from = product + difference.Unit * 2 * s
				end
				local product2 = math.max(0, 1 - foot.u) * foot.dur
				local sum = product + (self.vel or Vector3.zero) * (product2 + 0.35 * foot.dur)
				local alpha = smooth(foot.u)
				foot.p = foot.from:Lerp(sum, alpha)
				foot.y += ((y - foot.y + 180) % 360 - 180)
					* clamp(dt / ((1 - clamp(foot.u, 0, 1)) * foot.dur + dt), 0, 1)
				foot.lift = sin(math.pi * clamp(foot.u, 0, 1))
					* math.max(foot.hi or 0, scaledMagnitude * 0.34 + 0.16)
					* s
				local difference2 = foot.p - product
				if difference2.Magnitude > 1.7 * s then
					foot.p = product + difference2.Unit * 1.7 * s
				end
				if foot.u >= 1 then
					table.insert(self.events, { "step", k, foot.p, magnitude, foot.hi })
					foot.u, foot.lift, foot.hi = nil, 0, nil
				end
			else
				local difference = foot.p - product
				if difference.Magnitude > 1.7 * s then
					foot.p = product + difference.Unit * 1.7 * s
				end
			end
		end
	end
	self.air = air
	if not air then
		for k, v in pairs(dict) do
			local foot = self.feet[k]
			if foot.p then
				local value = (foot.y - degrees - v[3] + 180) % 360 - 180
				if abs(value) > 70 then foot.y = degrees + v[3] + clamp(value, -70, 70) end
			end
		end
	end
	if not air and data.gl <= 0.5 then
		local left = self.feet.Left
		local right = self.feet.Right
		if left.p and right.p then
			local function err(key)
				local foot, entry = self.feet[key], dict[key]
				local product = p * newVector3(entry[1] * s, 0, entry[2] * s)
				return (foot.p - product).Magnitude + abs((degrees + entry[3] - foot.y + 180) % 360 - 180) * 0.012 * s
			end

			local left2 = err("Left")
			local right2 = err("Right")
			local product = (scaledMagnitude * 0.5 + 0.42) * s
			local u = left.u or right.u
			local key = left2 > right2 and "Left" or "Right"
			local max = math.max(left2, right2)
			local foot = self.feet[key]
			if not foot.u and max > product and (not u or max > 1.7 * s) then
				foot.u, foot.from, foot.fy = 0, foot.p, foot.y
				if data.sq > 0 then
					foot.dur = data.sq
				else
					foot.dur = clamp(0.24 - scaledMagnitude * 0.12 - clamp(max / s - 0.8, 0, 1) * 0.05, 0.085, 0.24)
				end
			end
		end
	end
	if self.fw > 0.01 and self.feet.Left.p and self.feet.Right.p then
		local v = (j.LeftHip.len + j.LeftKnee.len) * 0.985
		local maxValue = 0
		local dict3 = {}
		for k in pairs(dict) do
			local foot = self.feet[k]
			local position = (a.cf.LowerTorso * j[k .. "Hip"].C0).Position

			local worldVector = self.stage:VectorToWorldSpace(CFrame.Angles(0, rad(foot.y), 0).LookVector)
			dict3[k] = clamp((-(foot.p - position):Dot(worldVector) / s - 0.55) * 34, 0, 48)
				+ (if foot.u then sin(math.pi * clamp(foot.u, 0, 1)) * 14 else 0)
			local sum = foot.p + upVector * (ankleUp(a, k, dict3[k]) + (foot.lift or 0))
			local difference = position - sum - upVector * (position - sum):Dot(upVector)
			local dot = (position - sum):Dot(upVector)
			local v2 = math.sqrt(math.max(0.05, v * v - math.min(difference.Magnitude, v * 0.9) ^ 2))
			maxValue = math.max(maxValue, dot - v2)
		end
		if maxValue > 0.001 then a:Lift(-maxValue * self.fw) end
		for k in pairs(dict) do
			local foot = self.feet[k]
			local worldVector = self.stage:VectorToWorldSpace(CFrame.Angles(0, rad(foot.y), 0).LookVector)
			footIK(a, k, foot.p + upVector * (foot.lift or 0), worldVector, upVector, dict3[k], self.fw)
		end
	end
end

function DuelBody.cross(data, data2, alpha, p: number?)
	if alpha <= 0 then return nil end
	local sum = data.grip + data.dir * data.throat
	local sum2 = data.grip + data.dir * data.tip
	local sum3 = data2.grip + data2.dir * data2.throat
	local sum4 = data2.grip + data2.dir * data2.tip
	local alpha2, alpha3 = closest(sum, sum2, sum3, sum4)
	alpha2 = clamp(alpha2, 0.12, 0.8)
	alpha3 = clamp(alpha3, 0.12, 0.8)
	if p and p > 0 then
		local v = (data.grip - data2.grip).Magnitude * 0.53
		alpha2 += (clamp((v - data.throat) / (data.tip - data.throat), 0.12, 0.7) - alpha2) * p
		alpha3 += (clamp((v - data2.throat) / (data2.tip - data2.throat), 0.12, 0.7) - alpha3) * p
	end
	local lerped = sum:Lerp(sum2, alpha2)
	local lerped2 = sum3:Lerp(sum4, alpha3)
	local midpoint = (lerped + lerped2) / 2
	for _, v in ipairs({ data, data2 }) do
		local dir = v.dir
		local direction = (midpoint - v.grip).Unit
		local lerpedDir = dir:Lerp(direction, alpha)
		local unit = lerpedDir.Unit

		local cross = dir:Cross(unit)
		if cross.Magnitude > 0.00001 then
			v.edge = CFrame.fromAxisAngle(cross.Unit, math.asin(clamp(cross.Magnitude, -1, 1))):VectorToWorldSpace(v.edge)
		end
		v.dir = unit
	end
	return midpoint, (lerped - lerped2).Magnitude
end

function class2:finish(p, value: number?)
	local a, s = self.A, self.S
	local unit = self.dir.Unit
	local difference = self.edge - unit * self.edge:Dot(unit)
	local unit2 = if difference.Magnitude > 0.0001 then difference.Unit else unit:Cross(Vector3.yAxis).Unit
	local cframe = CFrame.fromMatrix(self.grip, unit2, unit, unit2:Cross(unit))
	if s.tw ~= 0 then cframe *= CFrame.Angles(0, rad(s.tw), 0) end
	self.sword = cframe
	if s.g > 0.001 then
		local upperTorso = a.cf.UpperTorso
		local sum = self.grip + unit * self.left2
		armIK3(
			a,
			"Left",
			sum,
			self:_pole(
				"Left",
				sum,
				upperTorso.RightVector * -0.75 - upperTorso.UpVector * 0.7 - upperTorso.LookVector * 0.2,
				self.dt
			),
			clamp(s.g, 0, 1)
		)
	else
		self.el.Left = nil
	end
	if p and value and value > 0 then
		local upperTorso = a.cf.UpperTorso
		armIK3(a, "Left", p, upperTorso.RightVector * -0.75 - upperTorso.UpVector * 0.7, clamp(value, 0, 1))
	end
	return cframe
end
function class2:point(p)
	return self.sword.Position + self.sword.UpVector * (p * self.k)
end
return DuelBody