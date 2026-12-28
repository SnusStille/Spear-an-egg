local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local WeaponStyle = require(Shared:WaitForChild("WeaponStyle"))
local CombatFx = require(script.Parent:WaitForChild("CombatFx"))
local Moves = require(script:WaitForChild("Moves"))

local TrainCombat = {}
TrainCombat.TimeScale = 1
local isStudio = RunService:IsStudio()
local identity = CFrame.identity

local newVector3, newCFrame = Vector3.new, CFrame.new
local rad = math.rad
local sin = math.sin
local cos = math.cos
local min = math.min
local max = math.max
local abs = math.abs
local clamp = math.clamp
local exp = math.exp
local fromEulerAnglesYXZ = CFrame.fromEulerAnglesYXZ
local white = Color3.new(1, 1, 1)

local nameSet = {
	HumanoidRootPart = true,
	LowerTorso = true,
	UpperTorso = true,
	Head = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
}

local list = {
	"Root", "Waist", "Neck", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
	"LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
}
local function readRig(char)
	local dict = {}
	for _, descendant in ipairs(char:GetDescendants()) do
		local part, part2, c0, c1
		if descendant:IsA("Motor6D") and descendant.Part0 and descendant.Part1 then
			part = descendant.Part0
			part2 = descendant.Part1
			c0 = descendant.C0
			c1 = descendant.C1
		elseif descendant:IsA("AnimationConstraint") and descendant.Attachment0 and descendant.Attachment1 then
			part = descendant.Attachment0.Parent
			part2 = descendant.Attachment1.Parent
			c0 = descendant.Attachment0.CFrame
			c1 = descendant.Attachment1.CFrame
		end
		if
			part
			and part2
			and part:IsA("BasePart")
			and part2:IsA("BasePart")
			and part.Parent == char
			and part2.Parent == char
			and nameSet[part.Name]
			and nameSet[part2.Name]
		then
			dict[part.Name] = dict[part.Name] or {}
			table.insert(dict[part.Name], {
				inst = descendant,
				name = descendant.Name,
				p1 = part2.Name,
				C0 = c0,
				C1 = c1,
			})
		end
	end
	local v = { J = {}, order = {} }
	local list2 = { "HumanoidRootPart" }
	local set = { HumanoidRootPart = true }
	while #list2 > 0 do
		local p0 = table.remove(list2, 1)
		for _, v2 in ipairs(dict[p0] or {}) do
			if not set[v2.p1] then
				set[v2.p1] = true
				local v3 = {
					inst = v2.inst,
					name = v2.name,
					p0 = p0,
					p1 = v2.p1,
					C0 = v2.C0,
					C1 = v2.C1,
					C1inv = v2.C1:Inverse(),
					C0inv = v2.C0:Inverse(),
				}
				v.J[v2.name] = v3
				table.insert(v.order, v3)
				table.insert(list2, v2.p1)
			end
		end
	end
	for _, item in ipairs(list) do
		if not v.J[item] then return nil, "rig missing joint " .. item end
	end
	local j = v.J
	for _, v2 in ipairs({ "Left", "Right" }) do
		local entry = j[v2 .. "Hip"]
		local entry2 = j[v2 .. "Knee"]
		local joint = j[v2 .. "Ankle"]
		entry.bone = entry2.C0.Position - entry.C1.Position
		entry.len = entry.bone.Magnitude
		entry2.bone = joint.C0.Position - entry2.C1.Position
		entry2.len = entry2.bone.Magnitude
		local entry3 = j[v2 .. "Shoulder"]
		local entry4 = j[v2 .. "Elbow"]
		local joint2 = j[v2 .. "Wrist"]
		entry3.bone = entry4.C0.Position - entry3.C1.Position
		entry3.len = entry3.bone.Magnitude
		entry4.bone = joint2.C0.Position - entry4.C1.Position
		entry4.len = entry4.bone.Magnitude
	end

	local result = {}
	function v.fk0()
		result.HumanoidRootPart = identity
		for _, v2 in ipairs(v.order) do
			result[v2.p1] = result[v2.p0] * v2.C0 * v2.C1inv
		end
		return result
	end
	local result2 = v.fk0()
	v.ankleY = (result2.LeftLowerLeg * j.LeftAnkle.C0).Position.Y
	v.footRel = { Left = result2.LeftFoot.Rotation, Right = result2.RightFoot.Rotation }
	v.leg = j.LeftHip.len + j.LeftKnee.len
	v.arm = j.RightShoulder.len + j.RightElbow.len
	v.shoulderY = (result2.UpperTorso * j.RightShoulder.C0).Position.Y
	v.s = clamp(v.arm / 1.52, 0.6, 1.8)
	v.ls = clamp(v.leg / 1.72, 0.6, 1.8)
	return v
end
local function fk(p, humanoidRootPart: CFrame, byName, character)
	character.HumanoidRootPart = humanoidRootPart
	for _, v in ipairs(p.order) do
		character[v.p1] = character[v.p0] * v.C0 * (byName[v.name] or identity) * v.C1inv
	end
end
local _ = { Left = { "Upper", "Lower" }, Right = {} }
local function basis(vector3: Vector3, vector: Vector3): CFrame
	local unit = vector3.Unit
	local vector_2 = vector - unit * vector:Dot(unit)
	if vector_2.Magnitude < 0.0001 then
		vector_2 = if abs(unit.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		vector_2 -= unit * vector_2:Dot(unit)
	end
	vector_2 = vector_2.Unit
	return CFrame.fromMatrix(Vector3.zero, unit, vector_2, unit:Cross(vector_2))
end
local function aim(cframe: CFrame, joint, bone: Vector3, vector: Vector3, offset: Vector3, vector3: Vector3)
	local rotation = (cframe * joint.C0).Rotation
	local product = basis(rotation:VectorToObjectSpace(offset), rotation:VectorToObjectSpace(vector3))
		* basis(bone, vector):Inverse()
	return product * joint.C1.Rotation
end

local function limbIK(x, cf, joint, joint2, vector3: Vector3, vector: Vector3): boolean
	local entry = cf[joint.p0]
	local position = (entry * joint.C0).Position
	local len, len2 = joint.len, joint2.len
	local difference = vector3 - position
	local magnitude = clamp(difference.Magnitude, 0.05, (len + len2) * 0.9985)
	local unit = if difference.Magnitude > 0.0001 then difference.Unit else -Vector3.yAxis
	local angle = math.acos(clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1))
	local difference2 = vector - unit * vector:Dot(unit)
	local unit2 = if difference2.Magnitude < 0.001 then Vector3.new(0, 0, -1) else difference2.Unit
	local position2 = position + (unit * cos(angle) + unit2 * sin(angle)) * len
	local position3 = position + unit * magnitude
	x[joint.name] = aim(entry, joint, joint.bone, Vector3.new(0, 0, -1), position2 - position, -unit2)
	cf[joint.p1] = entry * joint.C0 * x[joint.name] * joint.C1inv
	x[joint2.name] = aim(cf[joint.p1], joint2, joint2.bone, Vector3.new(0, 0, -1), position3 - position2, -unit2)
	cf[joint2.p1] = cf[joint.p1] * joint2.C0 * x[joint2.name] * joint2.C1inv
	return magnitude < difference.Magnitude - 0.02
end
local function orient(x, cf, data, cframe: CFrame)
	local rotation = (cf[data.p0] * data.C0).Rotation
	x[data.name] = rotation:Inverse() * cframe.Rotation * data.C1.Rotation
	cf[data.p1] = cf[data.p0] * data.C0 * x[data.name] * data.C1inv
end

local function heldSpear(char, name: string, hand)
	local grip
	for _, motor6D in ipairs(hand:GetChildren()) do
		if motor6D:IsA("Motor6D") and motor6D.Part1 and motor6D.Part1.Name == "SpearHandle" then
			grip = motor6D
		end
	end
	if not grip then
		for _, motor6D in ipairs(char:GetDescendants()) do
			if
				motor6D:IsA("Motor6D")
				and motor6D.Part0 == hand
				and motor6D.Part1
				and motor6D.Part1.Name == "SpearHandle"
			then
				grip = motor6D
				break
			end
		end
	end

	if not grip then return nil end
	local part1 = grip.Part1
	local tip_Att = part1:FindFirstChild("Tip_Att")
	local butt_Att = part1:FindFirstChild("Butt_Att")
	local position = if tip_Att then tip_Att.Position else Vector3.new(0, 0, -2)
	local magnitude = position.Magnitude
	local tail = if butt_Att then max(0, (butt_Att.Position - position).Magnitude - magnitude) else 1

	local unit, total = position.Unit, magnitude + tail
	local headSocket_Att = part1:FindFirstChild("HeadSocket_Att")
	local pommelSocket_Att = part1:FindFirstChild("PommelSocket_Att")
	local head
	if headSocket_Att then
		head = clamp(magnitude - headSocket_Att.Position:Dot(unit), 0.4, total * 0.8)
	else
		head = total * 0.3
	end
	local v
	if pommelSocket_Att then
		v = clamp(magnitude - pommelSocket_Att.Position:Dot(unit), head + 0.6, total)
	else
		v = total * 0.95
	end
	local mid = max(head + 0.5, min((head + v) * 0.5, 9.2))
	return {
		handle = part1,
		grip = grip,
		tip = position,
		axis = unit,
		len = magnitude,
		tail = tail,
		total = total,
		head = head,
		mid = mid,
		model = part1:FindFirstAncestorOfClass("Model"),
		name = name,
	}
end

function TrainCombat.Weapon(char)
	local rightHand = char:FindFirstChild("RightHand")
	local leftHand = char:FindFirstChild("LeftHand")
	if not rightHand or not leftHand then return nil end
	local r = heldSpear(char, "EquippedSpear", rightHand)
	if not r then return nil end
	local equippedSpearL = heldSpear(char, "EquippedSpearL", leftHand)
	local spearId = char:GetAttribute("SpearId")
	local v = if WeaponStyle.Get then WeaponStyle.Get(spearId) else nil
	local class = equippedSpearL and "dual"
		or (type(v) == "table" and v.class == "heavy" or r.total > 10) and "heavy"
		or "standard"
	local state = {
		r = r,
		l = equippedSpearL,
		id = spearId,
		class = class,
		total = r.total,
		unit = if class == "standard" then r.total else r.mid,
	}
	state.set = if type(v) == "table" and v.moves and Moves.Sequence[v.moves] then v.moves else class
	local function cols(list)
		if type(list) == "table" and typeof(list[1]) == "Color3" then return list[1], list[2] end
		return nil, nil
	end
	state.light, state.color = cols(type(v) == "table" and v.trail or nil)
	if state.color then
		local _, saturation = state.color:ToHSV()
		if saturation < 0.2 then
			state.light, state.color = nil, nil
			for _, instance in ipairs(r.model and r.model:GetDescendants() or {}) do
				local v2
				if instance:IsA("PointLight") then
					v2 = instance.Color
				elseif instance:IsA("ParticleEmitter") or instance:IsA("Beam") or instance:IsA("Trail") then
					v2 = instance.Color.Keypoints[1].Value
				end
				if v2 then
					local hue, saturation2, value = v2:ToHSV()
					if saturation2 > 0.35 and value > 0.4 then
						state.color = Color3.fromHSV(hue, clamp(saturation2, 0.55, 0.9), 1)
						state.light = state.color:Lerp(white, 0.4)
						break
					end
				end
			end
		end
	end

	state.lightL, state.colorL = cols(type(v) == "table" and v.trailL or nil)
	return state
end

local function slideFor(p, p2: number): number
	return clamp(p2 - p.len, -0.3 * p.len, 0.5 * p.tail)
end

local N = Moves.N
local HIP, TOR = Moves.HIP, Moves.TOR
local function mix(pose, list, list2, p: number, p2: number, p3: number)
	for i = 1, 6 do
		pose[i] = list[i] + (list2[i] - list[i]) * p
	end

	for i = 7, 9 do
		pose[i] = list[i] + (list2[i] - list[i]) * p2
	end

	for i = 10, 15 do
		pose[i] = list[i] + (list2[i] - list[i]) * p3
	end

	for i = 16, 20 do
		pose[i] = list[i] + (list2[i] - list[i]) * p2
	end

	for i = 21, N do
		pose[i] = list[i] + (list2[i] - list[i]) * p3
	end
	return pose
end
local function dirOf(degrees: number, degrees2: number): Vector3
	local angle = rad(degrees)
	local angle2 = rad(degrees2)
	return (newVector3(-sin(angle) * cos(angle2), sin(angle2), cos(angle) * cos(angle2)))
end
local function smooth(value: number)
	value = clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local object = setmetatable({}, { __mode = "k" })
TrainCombat.Fighters = object

local function toWorld(location, vector: Vector3): Vector3
	return location.base:PointToWorldSpace((newVector3(vector.X, vector.Y, -vector.Z)))
end
local function dirWorld(location, vector: Vector3): Vector3
	return location.base:VectorToWorldSpace((newVector3(vector.X, vector.Y, -vector.Z)))
end

local function instance(data, data2, tipW: Vector3)
	local s = data.R.s
	local w = data.w
	local state = { a = data2, tipW = tipW }
	local localPoint = data.base:PointToObjectSpace(tipW)
	local vector3 = newVector3(localPoint.X, localPoint.Y, -localPoint.Z)
	local function scaled(list)
		local clone = table.clone(list)
		clone[1] = list[1] * s
		clone[2] = list[2] * data.R.ls
		clone[3] = list[3] * s
		for i = 10, 12 do
			clone[i] = list[i] * s
		end

		for i = 17, 19 do
			clone[i] = list[i] * s
		end

		for i = 21, 23 do
			clone[i] = list[i] * s
		end
		clone[15] = list[15] * w.unit
		return clone
	end
	state.wind = scaled(data2.wind)
	local contact = scaled(data2.contact)

	local function solve(key: number, key2, key3, p, p2, vector)
		local sum = p2.len + slideFor(p2, p)
		if data2.slash then
			local result = dirOf(contact[key2], contact[key3])
			local clamped = clamp(
				sum - (vector.Z - contact[key + 2] - contact[3]) / max(0.3, result.Z),
				0.3,
				max(0.4, min(p2.head * 0.6, 2.4))
			)
			local vector_2 = vector - result * (sum - clamped)
			contact[key], contact[key + 1], contact[key + 2] = vector_2.X, vector_2.Y, vector_2.Z
			return result
		end
		local entry = contact[key + 1]
		local degrees = math.deg(math.asin(clamp((vector.Y - entry) / sum, -0.62, 0.62)))
		local result = dirOf(contact[key2], degrees)
		local vector_2 = vector - result * sum
		local index = key + 1
		local index2 = key + 2
		local x = vector_2.X
		local y = vector_2.Y
		local z = vector_2.Z
		contact[key] = x
		contact[index] = y
		contact[index2] = z
		contact[key3] = degrees
		return result
	end
	state.hand = if w.l then data2.hand else "R"
	if state.hand ~= "L" then
		state.dir = dirWorld(data, solve(10, 13, 14, contact[15], w.r, vector3))
	end
	if w.l and state.hand ~= "R" then
		local currentVector3 = vector3
		if data2.tip2 then
			currentVector3 = vector3 + newVector3(data2.tip2[1], data2.tip2[2], 0)
		end
		local vector = solve(21, 24, 25, contact[15], w.l, currentVector3)
		if state.hand == "L" then
			state.dir = dirWorld(data, vector)
		else
			state.tip2W = toWorld(data, currentVector3)
		end
	end
	state.contact = contact
	local follow = scaled(data2.follow)
	if data2.pull then
		local product = data2.pull * s
		local vector = dirOf(contact[13], contact[14])
		follow[10], follow[11], follow[12] = contact[10] - vector.X * product + (data2.pullUp or 0) * 0, contact[11] - vector.Y * product + (data2.pullUp or 0.06) * s, contact[12] - vector.Z * product
	end
	state.follow = follow
	return state
end

local function applyPose(state, pose, clock: number, dict, p: number)
	local r = state.R
	local j = state.R.J
	local x = state.X
	local cf = state.cf
	local w = state.w
	local cframe = state.hrp.CFrame
	local base = state.base
	local s = r.s
	local vector3 = newVector3(pose[1], pose[2], pose[3])
	for i = 1, 2 do
		x.Root = j.Root.C0inv
			* cframe:Inverse()
			* base
			* newCFrame(vector3.X, vector3.Y, -vector3.Z)
			* j.Root.C0
			* fromEulerAnglesYXZ(rad(pose[4]), rad(pose[5]), rad(pose[6]))
		x.Waist = fromEulerAnglesYXZ(rad(pose[7]), rad(pose[8]), rad(pose[9]))
		x.Neck = identity
		cf.HumanoidRootPart = cframe
		cf.LowerTorso = cframe * j.Root.C0 * x.Root * j.Root.C1inv
		cf.UpperTorso = cf.LowerTorso * j.Waist.C0 * x.Waist * j.Waist.C1inv
		if i == 2 then
			break
		end

		local function short(p, world)
			local position = (cf.UpperTorso * j[p .. "Shoulder"].C0).Position
			local difference = world - position
			local difference2 = difference.Magnitude - r.arm * 0.985
			return if difference2 > 0 then difference.Unit * min(difference2, 1.3) else Vector3.zero
		end
		local v = short("Right", toWorld(state, newVector3(pose[10], pose[11], pose[12])))
		if w.l then
			v = (v + short("Left", toWorld(state, newVector3(pose[21], pose[22], pose[23])))) * 0.6
		end
		if v.Magnitude < 0.004 then
			break
		end
		local localVector = base:VectorToObjectSpace(v)
		vector3 += newVector3(localVector.X, localVector.Y * 0.5, -localVector.Z)
	end
	local _ = base:ToObjectSpace(cf.UpperTorso)
	local rightVector = cf.UpperTorso.RightVector
	local lookVector = cf.UpperTorso.LookVector

	local function place(state2, key, key2, key3, _, kind: string)
		local dir = dirWorld(state, dirOf(pose[key2], pose[key3]))
		if p > 0 then
			dir = (dir + rightVector * sin(clock * 190) * 0.012 * p + Vector3.yAxis * cos(clock * 163) * 0.012 * p).Unit
		end
		local slide = slideFor(state2, pose[15])
		local sum = state2.len + slide
		local world = toWorld(state, newVector3(pose[key], pose[key + 1], pose[key + 2]))
		local product = basis(dir, Vector3.yAxis) * basis(state2.axis, Vector3.yAxis):Inverse()
		local cframe = newCFrame(world + dir * sum - product * state2.tip) * product
		local slideT = newCFrame(state2.axis * slide)
		local cframe2 = state2.grip.C0 * slideT * state2.grip.C1:Inverse()
		local product2 = cframe * cframe2:Inverse()
		local degrees = pose[if kind == "Right" then 26 else 27]
		if abs(degrees) > 0.5 then
			local cframe3 = CFrame.fromAxisAngle(state2.axis, rad(degrees))
			cframe *= cframe3
			slideT = slideT * state2.grip.C1:Inverse() * cframe3 * state2.grip.C1
		end
		state2.want = cframe
		state2.slideT = slideT
		state2.dir = dir
		state2.P = world
		state2.L = sum
		local vector
		if kind == "Right" then
			vector = rightVector * (0.95 - 0.1 * pose[20])
				- Vector3.yAxis * (0.65 - 0.95 * pose[20])
				- lookVector * (0.25 + 0.3 * pose[20])
		else
			vector = -rightVector * 0.95 - Vector3.new(0, 0.65, 0) - lookVector * 0.25
		end
		limbIK(x, cf, j[kind .. "Shoulder"], j[kind .. "Elbow"], (product2 * j[kind .. "Wrist"].C1).Position, vector)
		orient(x, cf, j[kind .. "Wrist"], product2)
		return product2, dir, world, sum
	end
	local v, dir, world, v2 = place(w.r, 10, 13, 14, nil, "Right")
	if w.l then
		place(w.l, 21, 24, 25, nil, "Left")
	else
		local item = pose[16]
		local position = (cf.UpperTorso * j.LeftShoulder.C0).Position
		local world2 = toWorld(state, newVector3(pose[17], pose[18], pose[19]))
		local position2 = position
			+ (base.LookVector * 0.72 + rightVector * 0.35 - Vector3.new(0, 0.4, 0)) * r.arm * 0.92
		local dot
		if w.class == "heavy" then
			dot = clamp((position2 - world):Dot(dir), 0.95 * s, max(1 * s, v2 - w.r.head - 0.2))
		else
			dot = clamp((position2 - world):Dot(dir), 0.55 * s, max(0.6 * s, v2 - 1.05))
		end
		state.along = if state.along then state.along + (dot - state.along) * 0.35 else dot
		local position3 = world + dir * state.along
		local cframe2 = newCFrame(position3) * v.Rotation
		local position4 = (cframe2 * j.LeftWrist.C1).Position
		local lerpedWorld = world2:Lerp(position4, smooth(item))
		limbIK(
			x,
			cf,
			j.LeftShoulder,
			j.LeftElbow,
			lerpedWorld,
			-Vector3.new(0, 0.7, 0) - rightVector * 0.55 - lookVector * 0.15
		)
		if item > 0.5 then
			orient(x, cf, j.LeftWrist, cframe2)
		else
			x.LeftWrist = identity
			cf.LeftHand = cf.LeftLowerArm * j.LeftWrist.C0 * j.LeftWrist.C1inv
		end
	end

	for _, v3 in ipairs({ "Left", "Right" }) do
		local entry = dict[v3]
		local world2 = toWorld(state, newVector3(entry.x * r.ls, r.ankleY + entry.y * r.ls, entry.z * r.ls))
		local v4 = if v3 == "Left" then -0.28 else 0.5
		limbIK(
			x,
			cf,
			j[v3 .. "Hip"],
			j[v3 .. "Knee"],
			world2,
			base.LookVector + base.RightVector * v4 + Vector3.new(0, 0.1, 0)
		)
		orient(
			x,
			cf,
			j[v3 .. "Ankle"],
			base.Rotation * fromEulerAnglesYXZ(rad(entry.pitch), rad(entry.yaw), 0) * r.footRel[v3]
		)
	end

	local neck = j.Neck
	local cframe2 = cf.UpperTorso * neck.C0
	local localVector = cframe2:VectorToObjectSpace(
		(state.look or state.base:PointToWorldSpace(Vector3.new(0, 1, -5))) - cframe2 * Vector3.new(0, 0.6, 0)
	)
	local clamped = clamp(
		math.atan2(localVector.Y, math.sqrt(localVector.X * localVector.X + localVector.Z * localVector.Z)),
		math.rad(-38),
		math.rad(30)
	)
	local clamped2 = clamp(math.atan2(-localVector.X, -localVector.Z), math.rad(-78), math.rad(78))
	state.hy = if state.hy then state.hy + (clamped2 - state.hy) * 0.45 else clamped2
	state.hp = if state.hp then state.hp + (clamped - state.hp) * 0.45 else clamped
	x.Neck = fromEulerAnglesYXZ(state.hp * 0.85, state.hy * 0.94, 0)
end

local set = {
	Root = true,
	LeftHip = true,
	LeftKnee = true,
	LeftAnkle = true,
	RightHip = true,
	RightKnee = true,
	RightAnkle = true,
}
local function carry(state, p: number)
	local hrp, center = state.hrp, state.o.center
	local vector3 = newVector3(center.X - hrp.Position.X, 0, center.Z - hrp.Position.Z)
	if vector3.Magnitude < 1 then return end
	local position = hrp.Position
	local cframe = CFrame.lookAt(position, position + vector3.Unit)
	state.home = position
	state.base = cframe
	function state.at(_, value: number?)
		return cframe + Vector3.yAxis * (value or 0)
	end
	local assemblyLinearVelocity = hrp.AssemblyLinearVelocity
	assemblyLinearVelocity = newVector3(assemblyLinearVelocity.X, 0, assemblyLinearVelocity.Z)
	local clamped = min(1, p * 11)
	local flag = assemblyLinearVelocity.Magnitude > 3
	state.legs = (state.legs or 1) + ((flag and 0 or 1) - (state.legs or 1)) * clamped
	local value = 0
	if flag then
		local localVector = hrp.CFrame:VectorToObjectSpace(assemblyLinearVelocity.Unit)
		value = math.atan2(-localVector.X, -localVector.Z)
		if value > 1.7 then
			value -= math.pi
		elseif value < -1.7 then
			value += math.pi
		end
		value = clamp(value, -1.1, 1.1)
	end
	state.yaw = (state.yaw or 0) + (value - (state.yaw or 0)) * clamped
end
local function write(state, alpha: number)
	local anim, last = state.anim, state.last
	local legs = state.legs or 1
	for _, item in ipairs(list) do
		local entry = state.R.J[item]
		local transform = entry.inst.Transform
		if last[item] == nil or transform ~= last[item] then anim[item] = transform end
		local transform2

		if legs >= 0.999 then
			transform2 = if alpha >= 0.999 then state.X[item] else anim[item]:Lerp(state.X[item], alpha)
		elseif item == "Root" then
			transform2 = (CFrame.Angles(0, state.yaw or 0, 0) * anim[item]):Lerp(state.X[item], alpha * legs)
			state.lower = state.hrp.CFrame * entry.C0 * transform2 * entry.C1inv
		elseif item == "Waist" then
			local product = (state.lower * entry.C0):Inverse() * state.cf.UpperTorso * entry.C1inv:Inverse()
			transform2 = anim[item]:Lerp(state.X[item]:Lerp(product.Rotation, 1 - legs), alpha)
		else
			transform2 = anim[item]:Lerp(state.X[item], if set[item] then alpha * legs else alpha)
		end
		entry.inst.Transform = transform2
		last[item] = transform2
	end
	for _, v in ipairs({ state.w.r, state.w.l }) do
		if v and v.grip.Parent then
			local transform = v.grip.Transform
			if v.last == nil or transform ~= v.last then v.base = transform end
			v.grip.Transform = if alpha >= 0.999 then v.slideT else (v.base or identity):Lerp(v.slideT, alpha)
			v.last = v.grip.Transform
		end
	end
end
local function restore(data)
	for _, item in ipairs(list) do
		local entry = data.R.J[item]
		if entry and data.last[item] and entry.inst.Transform == data.last[item] then
			entry.inst.Transform = data.anim[item] or identity
		end
	end
	for _, v in ipairs({ data.w.r, data.w.l }) do
		if v and v.grip.Parent and v.last and v.grip.Transform == v.last then
			v.grip.Transform = v.base or identity
		end
	end
end

local dict = { Left = {}, Right = {} }
local function footPart(foot, p: number, p2: number)
	local v, v2, maxValue = 0, 0, 0
	for _, option in ipairs(foot or {}) do
		local product, product2 = option[1] * p2, option[2] * p2
		if product2 <= p then
			v = option[3]
			v2 = option[4] or 0
		elseif product < p then
			local value = (p - product) / (product2 - product)
			local smoothed = smooth(value)
			v += (option[3] - v) * smoothed
			v2 += ((option[4] or 0) - v2) * smoothed
			maxValue = max(maxValue, sin(value * math.pi) * (option[5] or 0.24))
		end
	end
	return v, v2, maxValue
end
local function feetAt(state, data, p: number?, data2, p2: number?, p3: number)
	local entry = Moves.Stance[state.w.class]
	for _, kind in ipairs({ "Left", "Right" }) do
		local entry2 = entry[kind]
		local entry3 = dict[kind]
		local v = 0
		local v2 = 0
		local v3 = 0
		local v4 = 0
		local v5 = 0
		local v6 = 0
		local yaw, v7 = entry2.yaw, 0
		if data and p then
			v, v2, v3 = footPart(data.feet and data.feet[kind], max(p, 0), p3)
			local v8 = data.pivot and data.pivot[kind]
			local v9 = exp(-max(0, p - 0.06) * 9)
			if v8 then yaw += v8 * v9 end
			if kind == "Right" then v7 = (data.heel or 0.7) * exp(-max(0, p - 0.08) * 10) end
		end
		if data2 and p2 and p2 < 0 then
			v4, v5, v6 = footPart(data2.feet and data2.feet[kind], p2, p3)
			local v8 = data2.pivot and data2.pivot[kind]
			local clamped = clamp(1 + p2 / 0.13, 0, 1)
			if v8 then yaw += v8 * clamped end
			if kind == "Right" then v7 = max(v7, (data2.heel or 0.7) * clamped) end
		end
		entry3.x, entry3.z, entry3.y = entry2.x + v2 + v5, entry2.z + v + v4, max(v3, v6)
		entry3.yaw = yaw
		entry3.pitch = 0
		if v7 > 0.01 then
			entry3.pitch = v7 * -30
			entry3.y += v7 * 0.2
			entry3.z += v7 * 0.1
		end
		if entry3.y > 0.05 and kind == "Left" then entry3.pitch = min(1, entry3.y / 0.24) * 14 end
	end
	return dict
end

local v
local function strikeFx(state, data, dur: number)
	local a, w = data.a, state.w
	local function one(key: number, key2, key3, p, color, light, delay, kind: string)
		local from = data.from
		local contact = data.contact
		local function tipAt(p2)
			local sum = p.len + slideFor(p, from[15] + (contact[15] - from[15]) * p2)
			local result = dirOf(
				from[key2] + (contact[key2] - from[key2]) * p2,
				from[key3] + (contact[key3] - from[key3]) * p2
			)
			local vector3 = newVector3(
				from[key] + (contact[key] - from[key]) * p2,
				from[key + 1] + (contact[key + 1] - from[key + 1]) * p2,
				from[key + 2] + (contact[key + 2] - from[key + 2]) * p2
			)
			return toWorld(state, vector3 + result * sum) + Vector3.yAxis * (if data.rise then data.rise(p2) else 0)
		end
		local p0 = tipAt(0)
		local p3 = tipAt(1)
		local v = (tipAt(0.04) - p0) / 0.04
		local v2 = (p3 - tipAt(0.96)) / 0.04
		local fx = a.fx or {}
		local width = (fx.width or 1) * (w.class == "heavy" and 1.75 or w.class == "dual" and 0.8 or 1)
		CombatFx.Ribbon({
			p0 = p0,
			p1 = p0 + v / 3,
			p2 = p3 - v2 / 3,
			p3 = p3,
			dur = dur,
			ease = a.ease or 2,
			light = light,
			color = color,
			width = width,
			fade = fx.fade,
			delay = delay,
		})
		for _, arc in ipairs(fx.arcs or {}) do
			if (arc.hand or "R") == kind or not w.l then
				local v3 = if w.class == "heavy" then 1.3 else 1
				CombatFx.Crescent({
					at = (if a.slash then (if kind == "L" and data.tip2W then data.tip2W else data.tipW) else p3)
						- state.base.LookVector * 0.1,
					dir = state.base.LookVector, side = state.base.RightVector * arc.side, roll = arc.roll, radius = arc.radius
						* v3,
					span = arc.span, width = arc.width * v3,
					color = color, light = light, dur = min(0.075, dur), fade = arc.fade, delay = max(0, dur - 0.045)
						+ (arc.delay or 0)
						+ (delay or 0),
					alpha = if state.o.quiet then 0.6 else 1,
				})
			end
		end

		if fx.lines and CombatFx.High() then
			local direction = (p3 - p0).Unit
			local unit = direction:Cross(Vector3.yAxis).Unit
			for i = 1, fx.lines do
				local angle = i / fx.lines * math.pi * 2 + 0.6
				local product = (unit * cos(angle) + direction:Cross(unit) * sin(angle))
					* (i % 2 * 0.25 + 0.55)
					* (w.class == "heavy" and 1.5 or 1)
				local p0_2 = p0:Lerp(p3, i % 3 * 0.12 + 0.1) + product
				local p3_2 = p0:Lerp(p3, 0.86) + product * 0.55
				CombatFx.Ribbon({
					p0 = p0_2,
					p1 = p0_2:Lerp(p3_2, 0.33),
					p2 = p0_2:Lerp(p3_2, 0.67),
					p3 = p3_2,
					dur = dur,
					ease = a.ease or 2,
					light = light,
					color = color,
					width = width * 0.3,
					alpha = 0.7,
					fade = 0.1,
					delay = delay,
				})
			end
		end
	end
	local color = state.color or w.color or state.o.color
	local light = state.light or w.light or state.o.light
	if data.hand ~= "L" then one(10, 13, 14, w.r, color, light, 0, "R") end
	if w.l and data.hand ~= "R" then
		one(21, 24, 25, w.l, state.color or w.colorL or color, state.light or w.lightL or light, a.lag2 or 0, "L")
	end

	local now = os.clock()
	if now - (state.auraT or 0) > 0.33 then
		state.auraT = now
		v = v or require(Shared:WaitForChild("TitlePresence"))
		v.Fire(state.char, a.slash and "swing" or "impact", { at = data.tipW })
	end
end

local function endFighter(state, _: boolean?)
	if state.dead then return end
	state.dead = true
	if state.conn then state.conn:Disconnect() end

	local nextNode = state.next
	if nextNode and nextNode.confirmed and not nextNode.fired and not nextNode.extra then
		nextNode.fired = true
		if nextNode.cb then
			task.spawn(
				nextNode.cb,
				if nextNode.inst then nextNode.inst.tipW else state.look or state.hrp.Position + state.hrp.CFrame.LookVector * 4,
				if nextNode.inst then nextNode.inst.dir else state.hrp.CFrame.LookVector,
				{ k = 0.8, class = state.w.class, name = "cut" }
			)
		end
	end
	pcall(restore, state)
	if object[state.char] == state then
		object[state.char] = nil
		if state.char.Parent then state.char:SetAttribute("TrainSpecial", nil) end
	end
	local surge = state.surge
	if surge then
		state.surge = nil
		if surge.o.onDone then task.spawn(surge.o.onDone, "cancelled") end
	end
end

local function pickAttack(state)
	local entry = Moves.Sequence[state.w.set or state.w.class]
	state.seq = (state.seq or 0) % #entry + 1
	return Moves.List[entry[state.seq]]
end

local function newNext(state, tc: number, confirmed: boolean, flag: boolean?)
	local queued = state.queued or pickAttack(state)
	state.queued = nil
	local nextNode = {
		a = queued,
		tc = tc,
		confirmed = confirmed,
		wx = 0,
		deg = state.deg,
		ang = state.a0,
		tip = if state.follow then state.o.tip else state.tipAt or state.o.tip,
	}
	if state.o.side and state.o.roam ~= false and not flag then
		state.ri += 1
		nextNode.deg = state.deg + (state.ri == 1 and 0 or Moves.Roam[(state.ri - 2) % #Moves.Roam + 1])
		local side = state.o.side(nextNode.deg)
		nextNode.ang, nextNode.tip = side.ang, side.tip
	end
	return nextNode
end

local function dashFeet(state, p: number, p2: number, p3: number, flag: boolean?)
	local entry = Moves.Stance[state.w.class]
	local smoothed = smooth(min(p / 0.18, (1 - p) / 0.16))
	for _, v in ipairs({ "Left", "Right" }) do
		local entry2, entry3 = entry[v], dict[v]
		if not flag then
			local x, z = entry2.x, entry2.z
			local yaw = entry2.yaw
			entry3.x = x
			entry3.z = z
			entry3.y = 0
			entry3.yaw = yaw
			entry3.pitch = 0
		end
		local flag2 = (v == "Right") == (p2 > 0)
		local v2 = if flag2 then p2 * 0.85 else -p2 * 0.75
		local v3 = if flag2 then 0.15 else -0.35
		local v4 = if flag2 then 0.42 else 0.7
		local x = entry3.x + (v2 - entry3.x) * smoothed
		local z = entry3.z + (v3 - entry3.z) * smoothed
		local y = entry3.y + (v4 - entry3.y) * smoothed + min(p3, 1) * 0.35 * (1 - smoothed)
		entry3.x = x
		entry3.z = z
		entry3.y = y
		entry3.yaw = entry3.yaw * (1 - smoothed) - p2 * 50 * smoothed
		entry3.pitch = entry3.pitch * (1 - smoothed) + (flag2 and 10 or -48) * smoothed
	end
	return dict
end
local function surgeStart(state)
	local surge = state.surge
	surge.i += 1
	local step = surge.steps[surge.i]
	surge.t0 = state.clock
	surge.fired, surge.driving = false, false
	surge.a0 = surge.ang
	surge.a1 = step.ang
	surge.sgn = if surge.a1 >= surge.a0 then 1 else -1
	local contact = surge.contact or surge.first
	local follow = surge.follow or surge.first
	surge.prevPose = contact
	surge.prevFollow = follow
	step.dr = min(step.m.drive, step.t * 0.5)
	step.hs = if surge.i == #surge.steps then step.m.hs else min(step.m.hs, step.t * 0.12)
	surge.gp = nil
	local result = surge.at(surge.a1, 0)
	local base = state.base
	state.base = result
	step.inst = instance(state, step.m, step.tip(step.m.tv, step.m.tx))
	state.base = base
	step.fin = result
	surge.color, surge.light = step.color, step.light
	if surge.o.onDash then task.spawn(surge.o.onDash, surge.i, #surge.steps) end

	local difference = abs(surge.a1 - surge.a0)
	if difference > 0.2 and CombatFx.High() then
		local count = if difference > 2.3 then 2 else 1
		for i = 1, count do
			local sum = surge.a0 + (surge.a1 - surge.a0) * (i - 1) / count
			local sum2 = surge.a0 + (surge.a1 - surge.a0) * i / count
			local result2 = surge.at(sum, 0)
			local result3 = surge.at(sum2, 0)
			local magnitude = newVector3(result2.X - surge.center.X, 0, result2.Z - surge.center.Z).Magnitude
			local product = math.tan((sum2 - sum) / 4) * (4 / 3) * magnitude
			CombatFx.Ribbon({
				p0 = result2.Position, p1 = result2.Position + result2.RightVector * product, p2 = result3.Position
					- result3.RightVector * product,
				p3 = result3.Position, dur = max(0.02, step.t - step.dr) / count, ease = 1,
				light = step.light, color = step.color, width = 2.6, alpha = 0.55, fade = 0.2, delay = (
					step.t - step.dr
				)
					* (i - 1)
					/ count,
			})
		end
	end
end
local function surgeStep(state)
	local surge = state.surge
	local step = surge.steps[surge.i]
	local m, inst = step.m, step.inst
	if not inst then
		endFighter(state)
	else
		local clock = state.clock
		local difference = clock - surge.t0
		local difference2 = step.t - step.dr
		local pose, v = state.pose, 0
		local function height(x: number)
			return (step.hop or 0) * sin(math.pi * clamp(x / step.t, 0, 1) ^ 0.9)
		end
		state.look = inst.tipW
		if difference < difference2 then
			local value = difference / difference2
			local v2 = smooth(value) ^ 0.9
			local sum = surge.a0 + (surge.a1 - surge.a0) * v2
			local height2 = height(difference)

			state.base = surge.at(sum, height2, sin(math.pi * clamp(value, 0, 1)) * min(1, abs(surge.a1 - surge.a0)))
			local product = sin(math.pi * clamp(value, 0, 1)) * min(1, abs(surge.a1 - surge.a0))
			mix(pose, surge.prevPose, surge.prevFollow, smooth(value / 0.3), smooth(value / 0.3), smooth(value / 0.3))
			mix(
				pose,
				pose,
				inst.wind,
				smooth((value - 0.12) / 0.8),
				smooth((value - 0.12) / 0.8),
				smooth((value - 0.16) / 0.84)
			)
			pose[4] -= product * 8
			pose[5] -= product * 34 * surge.sgn
			pose[6] -= product * 20 * surge.sgn
			pose[9] -= product * 12 * surge.sgn
			pose[2] -= product * 0.22
			applyPose(state, pose, clock, dashFeet(state, value, surge.sgn, height2), 0)

			local position = state.base.Position
			if surge.gp == nil or (position - surge.gp).Magnitude > surge.gap then
				if surge.gp ~= nil and step.t > 0.11 then
					CombatFx.BodyGhost(state.char, surge.color, 0.24, 0.85, 0.03)
				end
				surge.gp = position
			end
		else
			if not surge.driving then
				surge.driving = true
				local dr = step.dr
				inst.from = table.clone(inst.wind)
				function inst.rise(x)
					return height(difference2 + dr * x)
				end
				state.base = step.fin
				local color, light = state.color, state.light
				state.color, state.light = step.color, step.light
				pcall(strikeFx, state, inst, dr)
				state.color = color
				state.light = light
				if state.onDrive then task.spawn(state.onDrive, m, state.w.class) end
			end
			local clamped = clamp((difference - difference2) / step.dr, 0, 1)
			state.base = step.fin + Vector3.yAxis * height(difference)
			if clamped < 1 or not surge.fired then
				mix(pose, inst.from, inst.contact, 1 - (1 - clamped) ^ 1.7, clamped ^ 1.25, clamped ^ (m.ease or 2))
			end
			if clamped >= 1 then
				mix(pose, inst.contact, inst.contact, 0, 0, 0)
				v = 1
				if not surge.fired then
					surge.fired = true
					surge.hitAt = clock
					local flag = surge.i == #surge.steps
					if not flag then
						CombatFx.BodyGhost(state.char, step.color, 0.42, 0.95, step.hs + 0.03)
					end
					local v2 = {
						k = m.k or 1,
						accent = flag,
						class = state.w.class,
						name = m.name,
						color = step.color,
						light = step.light,
						move = m,
						index = surge.i,
						count = #surge.steps,
						final = flag,
					}
					if surge.o.onHit then task.spawn(surge.o.onHit, inst.tipW, inst.dir, v2) end
					if state.dead or state.surge ~= surge then return end
				end
				surge.contact, surge.follow, surge.ang = inst.contact, inst.follow, surge.a1
				if surge.i == #surge.steps then
					state.base = step.fin
					state.surge = nil
					state.a0, state.deg, state.curAng, state.tipAt = surge.ang, step.deg, surge.ang, step.tip
					state.prev = { a = m, inst = inst, tc = clock }
					state.real = clock
					state.next = newNext(state, clock + max(state.T, m.hs + m.rec + 0.2), false)
					state.pf = table.clone(inst.contact)
					local cb = table.remove(state.queue, 1)
					if cb then
						local nextNode, nextNode2 = state.next, state.next
						nextNode.confirmed = true
						nextNode2.cb = cb
					end
					applyPose(state, pose, clock, feetAt(state, m, 0, nil, nil, 1), 0)
					if surge.o.onDone then task.spawn(surge.o.onDone, "done") end
					return
				elseif clock >= surge.t0 + step.t + step.hs then
					local sum = surge.t0 + step.t + step.hs
					surgeStart(state)
					surge.t0 = max(sum, clock - 0.04)
				end
			end
			applyPose(state, pose, clock, dashFeet(state, 1, surge.sgn, height(difference)), v)
		end
	end
end

local function w2(state): boolean
	return state.w.l ~= nil
end
local function loop(state, p: number)
	local char, hrp = state.char, state.hrp
	if not (char.Parent and hrp.Parent and state.hum.Health > 0 and state.w.r.grip.Parent and state.w.r.grip.Part1) then
		endFighter(state)
	else
		if state.follow and not state.surge then
			carry(state, p)
		elseif (hrp.Position - state.home).Magnitude > 2.6 then
			if state.surge or (hrp.Position - state.home).Magnitude > 6 then
				endFighter(state)
				return
			end
			state.stop = state.stop or state.clock
		end
		p *= TrainCombat.TimeScale
		state.clock += p
		local clock = state.clock
		if state.surge then
			if state.stop then
				endFighter(state)
				return
			end
			state.weight = min(1, state.weight + p * 9)
			surgeStep(state)
			if not state.dead then
				write(state, smooth(state.weight))
			end
			return
		end
		local kT = state.kT
		local prev, nextNode = state.prev, state.next
		local pose, remaining = state.pose, 0
		local v = prev and clock - prev.tc or nil

		if isStudio and Workspace:GetAttribute("CombatFreeze") ~= nil then
			local combatFreeze = Workspace:GetAttribute("CombatFreeze")
			local entry = Moves.Sequence[state.w.set or state.w.class]
			local combatFreezeMove = Workspace:GetAttribute("CombatFreezeMove") or 1
			local item = Moves.List[entry[(combatFreezeMove - 2) % #entry + 1]]
			local item2 = Moves.List[entry[combatFreezeMove]]
			local state2 = instance(state, item, state.o.tip(item.tv, item.tx))
			local state3 = instance(state, item2, state.o.tip(item2.tv, item2.tx))
			state.look = state3.tipW
			if combatFreeze < -item2.drive * kT then
				local clamped = clamp((combatFreeze + state.T) / (state.T - item2.drive * kT), 0, 1)
				mix(pose, state2.follow, state3.wind, smooth(clamped * 1.1), smooth(clamped), smooth(clamped * 0.96))
				applyPose(state, pose, clock, feetAt(state, item, combatFreeze + state.T, item2, combatFreeze, kT), 0)
			elseif combatFreeze < 0 then
				local v2 = 1 + combatFreeze / (item2.drive * kT)
				mix(pose, state3.wind, state3.contact, 1 - (1 - v2) ^ 1.7, v2 ^ 1.25, v2 ^ (item2.ease or 2))
				applyPose(state, pose, clock, feetAt(state, item, combatFreeze + state.T, item2, combatFreeze, kT), 0)
			else
				local clamped = clamp((combatFreeze - item2.hs * kT) / (item2.rec * kT), 0, 1)
				mix(pose, state3.contact, state3.follow, smooth(clamped), smooth(clamped), 1 - (1 - clamped) ^ 2)
				applyPose(state, pose, clock, feetAt(state, item2, combatFreeze, nil, nil, kT), 0)
			end
			write(state, 1)
		elseif not nextNode then
			endFighter(state)
		else
			if not nextNode.confirmed and prev and clock > state.real + state.T * 1.9 then
				state.stop = state.stop or clock
			end

			local a = nextNode.a
			if not nextNode.inst then
				local base = state.base
				state.base = state.at(nextNode.ang, 0)
				nextNode.inst = instance(state, a, nextNode.tip(a.tv, a.tx))
				state.base = base
			end
			local inst = nextNode.inst
			local product = a.drive * kT
			local v2 = prev and prev.tc + prev.a.hs * kT or -1
			local v3 = prev and v2 + prev.a.rec * kT * 0.3 or -1
			if clock >= v3 and not nextNode.driving then
				local difference = (if nextNode.confirmed then nextNode.tc elseif prev then state.real + state.T else nextNode.tc)
					- product
				local clamped = max(0.012, difference - clock)
				nextNode.wx = min(1, nextNode.wx + p * (1 - nextNode.wx) / clamped * 1.02)
			end

			local difference = nextNode.ang - state.a0
			local v4: any, v5 = 0, 0
			local sign = if difference >= 0 then 1 else -1
			if nextNode.driving or nextNode.wx >= 0.92 then
				state.curAng = nextNode.ang
			elseif clock >= v3 and nextNode.wx > 0 then
				v4 = nextNode.wx / 0.92
				state.curAng = state.a0 + difference * v4 * v4 * v4 * (v4 * (v4 * 6 - 15) + 10)
				v5 = sin(math.pi * v4) * 0.45 * min(1, abs(difference))
			else
				state.curAng = state.a0
			end
			if state.stop then
				if not state.sa0 then
					state.sa0, state.sa1 = state.curAng, math.round(state.curAng / (2 * math.pi)) * 2 * math.pi
				end
				local clamped = clamp((clock - state.stop) / 0.24, 0, 1)
				state.curAng = state.sa0 + (state.sa1 - state.sa0) * smooth(clamped)
				v5 = sin(math.pi * clamped) * 0.5 * min(1, abs(state.sa1 - state.sa0))
			end
			state.base = state.at(
				state.curAng,
				v5,
				if v4 > 0 and v4 < 1 then sin(math.pi * v4) * min(1, abs(difference)) else 0
			)
			local flag = a.spin ~= nil and v4 > 0 and v4 < 1 and not nextNode.driving
			if flag then
				local smoothed = smooth(v4)
				state.base *= CFrame.Angles(0, rad(a.spin) * (1 - smoothed), 0)
				if
					CombatFx.High()
					and state.w.r.want
					and not state.o.quiet
					and smoothed * 5 > (nextNode.sg or 0) + 1
				then
					nextNode.sg = (nextNode.sg or 0) + 1
					CombatFx.Ghost(
						state.w.r.model,
						state.w.r.handle,
						state.w.r.want,
						state.color or state.w.color or state.o.color,
						0.16,
						0.4
					)
				end
			end
			local flag2 = v4 > 0 and v4 < 1 and abs(difference) > 0.3
			if flag2 and not state.o.quiet and CombatFx.High() then
				if not nextNode.g1 then
					nextNode.g1 = true
					CombatFx.BodyGhost(state.char, state.w.color or state.o.color, 0.25, 0.8, 0.08)
				elseif not nextNode.g2 and v4 > 0.42 and abs(difference) > 1.5 then
					nextNode.g2 = true
					CombatFx.BodyGhost(state.char, state.w.color or state.o.color, 0.2, 0.6, 0.03)
				end
			end
			if nextNode.confirmed and clock >= nextNode.tc - product and clock >= v3 then
				if not nextNode.driving then
					nextNode.driving = true

					inst.from = table.clone(state.pf)
					nextNode.t0 = clock
					nextNode.tc = max(nextNode.tc, clock + product * 0.75)
					pcall(strikeFx, state, inst, nextNode.tc - clock)
					if state.onDrive then task.spawn(state.onDrive, a, state.w.class) end
				end
				local clamped = clamp((clock - nextNode.t0) / max(0.01, nextNode.tc - nextNode.t0), 0, 1)
				mix(pose, inst.from, inst.contact, 1 - (1 - clamped) ^ 1.7, clamped ^ 1.25, clamped ^ (a.ease or 2))
				for i = 1, N do
					state.pf[i] = pose[i]
				end
				state.look = inst.tipW
				applyPose(
					state,
					pose,
					clock,
					feetAt(state, prev and prev.a, v, a, min(clock - nextNode.tc, -0.0001), kT),
					0
				)

				local ghosts = a.fx and a.fx.ghosts
				if ghosts and CombatFx.High() and state.w.r.want then
					for i, ghost in ipairs(ghosts) do
						if ghost <= clamped and not nextNode[i] then
							nextNode[i] = true
							local v6 = if inst.hand == "L" then state.w.l else state.w.r
							CombatFx.Ghost(
								v6.model,
								v6.handle,
								v6.want,
								state.color
									or (if inst.hand == "L" then state.w.colorL else state.w.color)
									or state.o.color,
								0.15,
								0.34
							)
						end
					end
				end
				if clamped >= 1 then
					nextNode.fired = true
					local v6 = {
						k = (a.k or 1) * (state.power or 1),
						accent = a.accent == true,
						class = state.w.class,
						name = a.name,
						color = state.color or state.w.color,
						light = state.light or state.w.light,
						tip2 = inst.tip2W,
						move = a,
					}
					if nextNode.cb then task.spawn(nextNode.cb, inst.tipW, inst.dir, v6) end
					state.prev = { a = a, inst = inst, tc = clock }
					state.a0, state.deg, state.tipAt = nextNode.ang, nextNode.deg, nextNode.tip
					if not nextNode.extra then state.real = clock end
					if a.chain and w2(state) and not nextNode.extra then
						state.queued = Moves.List[a.chain]
						state.next = newNext(state, clock + 0.19 * kT, true, true)
						state.next.extra, state.next.cb = true, state.o.onExtra
					else
						state.next = newNext(state, clock + state.T, false)

						local cb = table.remove(state.queue, 1)
						if cb then
							local nextNode2, nextNode3, nextNode4 = state.next, state.next, state.next
							local tc = clock
								+ max(if nextNode.extra then 0.2 else state.T * 0.62, state.next.a.drive * kT + 0.12)
							nextNode2.confirmed = true
							nextNode3.cb = cb
							nextNode4.tc = tc
						end
					end
				end
			else
				if prev and v < prev.a.hs * kT then
					mix(pose, prev.inst.contact, prev.inst.follow, 0, 0, 0)
					remaining = 1 - v / (prev.a.hs * kT)
					for i = 1, N do
						state.pf[i] = pose[i]
					end
				else
					local wx = nextNode.wx
					if prev then
						local clamped = clamp((clock - v2) / (prev.a.rec * kT), 0, 1)
						mix(
							pose,
							prev.inst.contact,
							prev.inst.follow,
							smooth(clamped),
							1 - (1 - clamped) ^ 1.6,
							1 - (1 - clamped) ^ 2.2
						)
					else
						for i = 1, N do
							pose[i] = state.guard[i]
						end
					end
					mix(pose, pose, inst.wind, smooth(wx * 1.1), smooth(wx), smooth(wx))

					local remaining2 = 1 - exp(-p * 24)
					for i = 1, N do
						state.pf[i] += (pose[i] - state.pf[i]) * remaining2
						pose[i] = state.pf[i]
					end
					if wx > 0.97 then
						local sin2 = sin(clock * 3.4)
						pose[2] += sin2 * 0.018
						pose[7] += sin2 * 0.7
						pose[11] += sin2 * 0.02
					end
				end
				state.look = if flag then state.base * Vector3.new(0, 1, -6) else inst.tipW

				if prev and v < 0.5 then
					local product2 = exp(-v * 9) * (prev.a.k or 1)
					pose[7] += -1.6 * product2 * sin(v * 22)
					pose[9] += 1.1 * product2 * sin(v * 19)
				end
				local result = feetAt(
					state,
					prev and prev.a,
					v,
					a,
					if nextNode.confirmed then clock - nextNode.tc elseif prev then min(clock - (state.real + state.T), -product) else -1,
					kT
				)
				if flag2 then
					local product2 = sin(math.pi * v4) * min(1, abs(difference) / 1.2)
					pose[4] -= product2 * 7
					pose[5] -= product2 * 30 * sign
					pose[6] -= product2 * 17 * sign
					pose[9] -= product2 * 11 * sign
					pose[2] -= product2 * 0.18
					result = dashFeet(state, v4, sign, v5, true)
				end
				applyPose(state, pose, clock, result, remaining)
			end
			if not state.stop then
				state.weight = min(1, state.weight + p * 8.5)
			elseif clock - state.stop > (if state.sa1 and abs(state.sa1 - state.sa0) > 0.05 then 0.24 else 0) then
				state.weight = max(0, state.weight - p * 3.8)
			end
			if state.stop and state.weight <= 0 then
				endFighter(state)
			else
				write(state, smooth(state.weight))
			end
		end
	end
end

local function open(char, data)
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = char and char:FindFirstChild("HumanoidRootPart")
	if
		not humanoid
		or not humanoidRootPart
		or not (humanoid.Health > 0)
		or humanoid.RigType ~= Enum.HumanoidRigType.R15
	then
		return nil, "no R15 character"
	end
	local v = object[char]

	if v then
		local grip = v.w.r.grip
		local flag = not (grip.Parent and grip.Part1 == v.w.r.handle and v.w.r.handle.Parent)
			or (v.w.l ~= nil) ~= (char:FindFirstChild("EquippedSpearL") ~= nil)
		if flag or v.stop then
			endFighter(v)
			v = nil
		elseif data.follow then
			v.follow = true
		elseif v.follow then
			v.follow, v.redo, v.home = nil, true, humanoidRootPart.Position
		elseif (data.out - v.o.out).Magnitude > 0.2 or (humanoidRootPart.Position - v.home).Magnitude > 1.2 then
			endFighter(v)
			v = nil
		end
	end
	if not v then
		local r, v2 = readRig(char)
		if not r then return nil, v2 end
		local w = TrainCombat.Weapon(char)
		if not w then return nil, "no spear in hand" end
		v = {
			ri = 0,
			real = 0,
			deg = 0,
			a0 = 0,
			curAng = 0,
			char = char,
			hum = humanoid,
			hrp = humanoidRootPart,
			R = r,
			w = w,
			X = {},
			cf = {},
			anim = {},
			last = {},
			clock = 0,
			weight = 0,
			pose = table.create(N, 0),
			queue = {},
			home = humanoidRootPart.Position,
			seq = data.seq or 0,
		}
		object[char] = v
		char:SetAttribute("TrainSpecial", true)
		for _, item in ipairs(list) do
			v.anim[item] = r.J[item].inst.Transform
		end
	end
	v.o = data
	v.onDrive = data.onDrive
	v.T = clamp(data.interval or 0.6, if data.fast then 0.16 else 0.22, 1.6)
	v.kT = clamp(v.T / 0.6, if data.fast then 0.3 else 0.5, 1.35)
	local flag = not v.base
	if data.follow then v.follow = true end
	if flag or v.redo then
		local legs = if flag then v.legs else 1
		v.redo = nil
		v.legs = legs

		local unit = newVector3(-data.out.X, 0, -data.out.Z).Unit
		local tip = data.tip(0, 0)
		local dot: Vector3 = newVector3(tip.X - humanoidRootPart.Position.X, 0, tip.Z - humanoidRootPart.Position.Z):Dot(unit)
		local entry = Moves.Stance[v.w.class]
		local sum = entry.reach * v.R.s + entry.lead * v.w.unit
		local clamped = clamp(sum - dot, -0.5, entry.maxBack)
		local cross = unit:Cross(Vector3.yAxis)
		local position = humanoidRootPart.Position - unit * clamped + cross * entry.side * v.R.s
		v.base = CFrame.lookAt(position, position + unit)
		local base, center = v.base, data.center
		local dip = entry.dip or 0
		function v.at(ry: number, x: number, y: number?)
			local v
			if ry == 0 or not center then
				v = base
			else
				v = newCFrame(center) * CFrame.Angles(0, ry, 0) * newCFrame(-center) * base
			end
			if y and y > 0 and dip > 0 then v += v.LookVector * dip * y end
			return v + Vector3.yAxis * x
		end
		if not flag then return v end
		local clone = table.clone(Moves.Guard[v.w.set or v.w.class])
		clone[1] *= v.R.s
		clone[2] *= v.R.ls
		clone[3] *= v.R.s
		for _, key in ipairs({ 10, 11, 12, 17, 18, 19, 21, 22, 23 }) do
			clone[key] *= v.R.s
		end
		clone[15] *= v.w.unit
		v.guard = clone
		v.pf = table.clone(clone)
		v.next = newNext(v, 0, false)
		v.conn = RunService.Stepped:Connect(function(_, dt)
			if v.dead then return end
			local success, result = pcall(loop, v, dt)
			if success then return end
			if isStudio then warn("[TrainCombat]", result) end
			if not pcall(endFighter, v) then
				v.dead = true
				if v.conn then v.conn:Disconnect() end
				if object[char] == v then object[char] = nil end
				pcall(function() char:SetAttribute("TrainSpecial", nil) end)
			end
		end)
	end
	return v
end
function TrainCombat.Attack(char, data)
	local v, err = open(char, data)
	if not v then return false, err end
	if v.surge then
		table.insert(v.queue, data.onContact)
		return true
	end
	local nextNode = v.next
	if nextNode.confirmed then
		table.insert(v.queue, data.onContact)
		if #v.queue > 2 then
			local callback = table.remove(v.queue, 1)
			if callback then
				task.spawn(callback, nextNode.inst and nextNode.inst.tipW or data.tip(0, 0), -data.out, {
					k = 0.6,
					class = v.w.class,
					name = "extra",
				})
			end
		end
		return true
	end
	nextNode.confirmed, nextNode.cb = true, data.onContact
	local product = nextNode.a.drive * v.kT

	local product2 = (1 - nextNode.wx) * (v.prev and 0.16 or 0.2) * v.kT
	nextNode.tc = v.clock + product2 + product
	if v.prev then
		nextNode.tc = max(nextNode.tc, v.prev.tc + (v.prev.a.hs + v.prev.a.rec) * v.kT + product + 0.04)
	end
	return true
end

function TrainCombat.Surge(char, data)
	local state, err = open(char, data)
	if not state then return false, err end
	if state.surge then return false, "busy" end
	local base = state.base
	local surge = { o = data, home = base, center = data.center, i = 0, ang = 0, steps = {}, gap = 4.4, at = state.at }
	local nextNode = state.next
	surge.ang = state.curAng
	local list = data.plan(if nextNode and nextNode.wx > 0.4 then nextNode.deg else state.deg, state.w.class)
	for i, item in ipairs(list) do
		local side = data.side(item.a)
		local color, light = data.colorOf(i, #list)
		surge.steps[i] = {
			deg = item.a,
			t = item.t,
			hop = item.hop,
			m = Moves.List[item.move],
			ang = side.ang,
			tip = side.tip,
			color = color,
			light = light,
		}
	end

	local nextNode2 = state.next
	if nextNode2 and nextNode2.confirmed and not nextNode2.fired and not nextNode2.extra then
		table.insert(state.queue, 1, nextNode2.cb)
	end

	surge.first = table.clone(if state.weight > 0.02 then state.pose else state.guard)
	state.surge = surge
	surgeStart(state)
	return true
end
function TrainCombat.Surging(key): boolean
	local entry = object[key]
	return entry ~= nil and not entry.dead and entry.surge ~= nil
end
function TrainCombat.Stop(key)
	local entry = object[key]
	if entry and not entry.stop then entry.stop = entry.clock end
end
function TrainCombat.Kill(key)
	local state = object[key]
	if state then endFighter(state) end
end
function TrainCombat.Follow(key)
	local entry = object[key]
	if entry and not entry.dead and not entry.stop and not entry.surge then entry.follow = true end
end
function TrainCombat.IsFighting(key): boolean
	local entry = object[key]
	return entry ~= nil and not entry.dead
end
TrainCombat._instance = instance
TrainCombat._dirOf = dirOf
TrainCombat._slideFor = slideFor
return TrainCombat