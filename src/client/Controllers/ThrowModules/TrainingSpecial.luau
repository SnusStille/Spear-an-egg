local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local TrainingSpecial = {}
TrainingSpecial.TimeScale = 1
TrainingSpecial.Beats = {
	crouch = 0.06,
	launch = 0.095,
	touch = 0.26,
	plant = 0.29,
	hit = 0.315,
	push = 0.435,
	land = 0.655,
	done = 0.86,
}
TrainingSpecial.Tex = {
	Ring = "rbxassetid://99388318357358",
	Streak = "rbxassetid://108711142565599",
	Flash = "rbxassetid://124746463349071",
}
local Beats = TrainingSpecial.Beats
TrainingSpecial.StabGap = 0.1

local list = {
	{ 0, 0 }, { 0.08, 0.06 }, { 0.36, 0.26 }, { 0.41, 0.315 }, { 0.5, 0.4 }, { 0.55, 0.435 }, { 0.86, 0.725 },
	{ 1.08, 0.86 },
}
local list2 = {}

local len = #list
local list3 = {}
for i = 1, len - 1 do
	list3[i] = (list[i + 1][2] - list[i][2]) / (list[i + 1][1] - list[i][1])
end
list2[1], list2[len] = list3[1], list3[len - 1]
for i = 2, len - 1 do
	if list3[i - 1] * list3[i] <= 0 then
		list2[i] = 0
	else
		local sum = 2 * (list[i + 1][1] - list[i][1]) + (list[i][1] - list[i - 1][1])
		local sum2 = list[i + 1][1] - list[i][1] + 2 * (list[i][1] - list[i - 1][1])
		list2[i] = (sum + sum2) / (sum / list3[i - 1] + sum2 / list3[i])
	end
end

TrainingSpecial.FastDuration = list[#list][1]
local function fastDesign(lastHit: number)
	if lastHit <= 0 then return 0 end
	if list[#list][1] <= lastHit then return list[#list][2] end
	for i = 1, #list - 1 do
		local item, item2 = list[i], list[i + 1]
		if lastHit <= item2[1] then
			local difference = item2[1] - item[1]
			local ratio = (lastHit - item[1]) / difference
			local product, product2 = ratio * ratio, ratio * ratio * ratio
			return (2 * product2 - 3 * product + 1) * item[2]
				+ (product2 - 2 * product + ratio) * difference * list2[i]
				+ (-2 * product2 + 3 * product) * item2[2]
				+ (product2 - product) * difference * list2[i + 1]
		end
	end
	return list[#list][2]
end
function TrainingSpecial.Duration(seconds: number?)
	local clamped = math.clamp(math.floor(tonumber(seconds) or 1), 1, 8)
	if clamped == 1 then return TrainingSpecial.FastDuration end
	return Beats.done + (clamped - 1) * TrainingSpecial.StabGap
end

local identity = CFrame.identity

local rad, deg = math.rad, math.deg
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

local list4 = {
	"Root", "Waist", "Neck", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
	"LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
}

local function readRig(instance)
	local dict = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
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
			and part.Parent == instance
			and part2.Parent == instance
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
	local list = { "HumanoidRootPart" }
	local set = { HumanoidRootPart = true }
	while #list > 0 do
		local p0 = table.remove(list, 1)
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
				table.insert(list, v2.p1)
			end
		end
	end
	for _, item in ipairs(list4) do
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
	return v
end

local function fk(rig, humanoidRootPart: CFrame, byName, character)
	character.HumanoidRootPart = humanoidRootPart
	for _, v in ipairs(rig.order) do
		character[v.p1] = character[v.p0] * v.C0 * (byName[v.name] or identity) * v.C1inv
	end
end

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
	local product = basis(rotation:VectorToObjectSpace(offset), rotation:VectorToObjectSpace(vector3))
		* basis(bone, vector):Inverse()
	return product * joint.C1.Rotation
end

local function limbIK(
	rig,
	transforms,
	character,
	joint,
	joint2,
	key: string,
	vector3: Vector3,
	vector: Vector3,
	alpha: number
)
	if alpha <= 0.001 then return end
	local entry = character[key]
	local position = (entry * joint.C0).Position
	local len, len2 = joint.len, joint2.len
	local difference = vector3 - position
	local magnitude = math.clamp(difference.Magnitude, 0.05, (len + len2) * 0.999)
	local unit = if difference.Magnitude > 0.0001 then difference.Unit else -Vector3.yAxis
	local clamped = math.clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1)
	local angle = math.acos(clamped)
	local v = vector - unit * vector:Dot(unit)
	if v.Magnitude < 0.001 then v = Vector3.new(0, 0, -1) end
	v = v.Unit
	local position2 = position + (unit * math.cos(angle) + v * math.sin(angle)) * len
	local position3 = position + unit * magnitude
	local result = aim(entry, joint, joint.bone, Vector3.new(0, 0, -1), position2 - position, -v)
	local product = entry * joint.C0 * result * joint.C1inv
	local result2 = aim(product, joint2, joint2.bone, Vector3.new(0, 0, -1), position3 - position2, -v)
	transforms[joint.name] = (transforms[joint.name] or identity):Lerp(result, alpha)
	transforms[joint2.name] = (transforms[joint2.name] or identity):Lerp(result2, alpha)
	fk(rig, character.HumanoidRootPart, transforms, character)
end

local function orient(rig, transforms, character, data, cframe: CFrame, alpha: number)
	if alpha <= 0.001 then return end
	local rotation = (character[data.p0] * data.C0).Rotation
	local product = rotation:Inverse() * cframe.Rotation * data.C1.Rotation
	transforms[data.name] = (transforms[data.name] or identity):Lerp(product, alpha)
	fk(rig, character.HumanoidRootPart, transforms, character)
end

local function spline(list, p: number, callback)
	local len = #list
	if p <= list[1].t then return callback(list[1]) end
	if list[len].t <= p then return callback(list[len]) end
	local i = 1
	while list[i + 1].t < p do
		i += 1
	end
	local item, item2 = list[i], list[i + 1]
	local result = callback(item)
	local result2 = callback(item2)
	local t = item.t
	local difference = item2.t - t
	local function tangent(x: number)
		if x <= 1 or x >= len then return result * 0 end
		local item, item3 = list[x - 1], list[x + 1]
		return (callback(item3) - callback(item)) / (item3.t - item.t)
	end

	local v = tangent(i) * difference
	local v2 = tangent(i + 1) * difference
	if list[i].rest then v = result * 0 end
	if list[i + 1].rest then v2 = result * 0 end
	local ratio = (p - t) / difference
	local product, product2 = ratio * ratio, ratio * ratio * ratio
	return result * (2 * product2 - 3 * product + 1)
		+ v * (product2 - 2 * product + ratio)
		+ result2 * (-2 * product2 + 3 * product)
		+ v2 * (product2 - product)
end
local function ramp(p: number, p2: number, p3: number): number
	if p <= p2 then return 0 end
	if p >= p3 then return 1 end
	local ratio = (p - p2) / (p3 - p2)
	return ratio * ratio * (3 - ratio * 2)
end

local newVector3 = Vector3.new
local byPose = {
	gather = {
		Root = Vector3.new(-12, 0, 0),
		Waist = Vector3.new(-8, 0, 0),
		Neck = Vector3.new(10, 0, 0),
		RightShoulder = Vector3.new(-15, 0, 12),
		RightElbow = Vector3.new(75, 0, 0),
		LeftShoulder = Vector3.new(28, 0, -10),
		LeftElbow = Vector3.new(35, 0, 0),
		LeftHip = Vector3.new(32, 0, 0),
		LeftKnee = Vector3.new(-52, 0, 0),
		RightHip = Vector3.new(26, 0, 0),
		RightKnee = Vector3.new(-46, 0, 0),
	},

	takeoff = {
		Root = Vector3.new(-22, 0, 0),
		Waist = Vector3.new(-8, -4, 0),
		Neck = Vector3.new(16, 0, 0),
		RightShoulder = Vector3.new(10, 0, 20),
		RightElbow = Vector3.new(90, 0, 0),
		LeftShoulder = Vector3.new(75, 0, -8),
		LeftElbow = Vector3.new(25, 0, 0),
		LeftHip = Vector3.new(58, 0, 0),
		LeftKnee = Vector3.new(-62, 0, 0),
		RightHip = Vector3.new(-22, 0, 0),
		RightKnee = Vector3.new(-14, 0, 0),
	},

	air = {
		Root = Vector3.new(-14, 0, 0),
		Waist = Vector3.new(-6, -6, 0),
		Neck = Vector3.new(10, 0, 0),
		RightShoulder = Vector3.new(25, 0, 22),
		RightElbow = Vector3.new(85, 0, 0),
		LeftShoulder = Vector3.new(70, 0, -12),
		LeftElbow = Vector3.new(30, 0, 0),
		LeftHip = Vector3.new(62, 0, 0),
		LeftKnee = Vector3.new(-78, 0, 0),
		RightHip = Vector3.new(28, 0, 0),
		RightKnee = Vector3.new(-88, 0, 0),
	},

	reach = {
		Root = Vector3.new(-20, -6, 0),
		Waist = Vector3.new(-8, -8, 0),
		Neck = Vector3.new(18, 4, 0),
		RightShoulder = Vector3.new(20, 0, 22),
		RightElbow = Vector3.new(85, 0, 0),
		LeftShoulder = Vector3.new(45, 0, -14),
		LeftElbow = Vector3.new(30, 0, 0),
		LeftHip = Vector3.new(62, 0, 0),
		LeftKnee = Vector3.new(-40, 0, 0),
		RightHip = Vector3.new(-22, 0, 0),
		RightKnee = Vector3.new(-20, 0, 0),
	},

	strike = {
		Root = Vector3.new(-42, -14, 0),
		Waist = Vector3.new(-14, -12, 0),
		Neck = Vector3.new(38, 10, 0),
		RightShoulder = Vector3.new(40, 0, 18),
		RightElbow = Vector3.new(80, 0, 0),
		LeftShoulder = Vector3.new(40, 0, -10),
		LeftElbow = Vector3.new(20, 0, 0),
		LeftHip = Vector3.new(70, 0, 0),
		LeftKnee = Vector3.new(-90, 0, 0),
		RightHip = Vector3.new(-35, 0, 0),
		RightKnee = Vector3.new(-10, 0, 0),
	},

	push = {
		Root = Vector3.new(-24, -8, 0),
		Waist = Vector3.new(-8, -8, 0),
		Neck = Vector3.new(22, 6, 0),
		RightShoulder = Vector3.new(30, 0, 20),
		RightElbow = Vector3.new(70, 0, 0),
		LeftShoulder = Vector3.new(40, 0, -20),
		LeftElbow = Vector3.new(30, 0, 0),
		LeftHip = Vector3.new(45, 0, 0),
		LeftKnee = Vector3.new(-40, 0, 0),
		RightHip = Vector3.new(-20, 0, 0),
		RightKnee = Vector3.new(-10, 0, 0),
	},

	airBack = {
		Root = Vector3.new(6, 0, 0),
		Waist = Vector3.zero,
		Neck = Vector3.new(4, 0, 0),
		RightShoulder = Vector3.new(15, 0, 20),
		RightElbow = Vector3.new(70, 0, 0),
		LeftShoulder = Vector3.new(35, 0, -40),
		LeftElbow = Vector3.new(35, 0, 0),
		LeftHip = Vector3.new(48, 0, 0),
		LeftKnee = Vector3.new(-72, 0, 0),
		RightHip = Vector3.new(40, 0, 0),
		RightKnee = Vector3.new(-64, 0, 0),
	},

	preland = {
		Root = Vector3.new(2, 0, 0),
		Waist = Vector3.new(-2, 0, 0),
		Neck = Vector3.new(4, 0, 0),
		RightShoulder = Vector3.new(5, 0, 16),
		RightElbow = Vector3.new(60, 0, 0),
		LeftShoulder = Vector3.new(22, 0, -28),
		LeftElbow = Vector3.new(30, 0, 0),
		LeftHip = Vector3.new(26, 0, 0),
		LeftKnee = Vector3.new(-24, 0, 0),
		RightHip = Vector3.new(22, 0, 0),
		RightKnee = Vector3.new(-22, 0, 0),
	},

	absorb = {
		Root = Vector3.new(-12, 0, 0),
		Waist = Vector3.new(-6, 0, 0),
		Neck = Vector3.new(6, 0, 0),
		RightShoulder = Vector3.new(-5, 0, 12),
		RightElbow = Vector3.new(65, 0, 0),
		LeftShoulder = Vector3.new(16, 0, -14),
		LeftElbow = Vector3.new(32, 0, 0),
		LeftHip = Vector3.new(32, 0, 0),
		LeftKnee = Vector3.new(-50, 0, 0),
		RightHip = Vector3.new(28, 0, 0),
		RightKnee = Vector3.new(-45, 0, 0),
	},
}

local list5 = {
	{ t = 0, pose = "stance", rest = true },
	{ t = Beats.crouch, pose = "gather" },
	{ t = 0.1, pose = "takeoff" },
	{ t = 0.175, pose = "air" },
	{ t = 0.24, pose = "reach" },
	{ t = 0.3, pose = "strike" },
	{ t = 0.4, pose = "strike" },
	{ t = Beats.push, pose = "push" },
	{ t = 0.54, pose = "airBack" },
	{ t = 0.63, pose = "preland" },
	{ t = 0.725, pose = "absorb" },
	{ t = Beats.done, pose = "stance", rest = true },
}
local list6 = {
	"Root", "Waist", "Neck", "RightShoulder", "RightElbow", "LeftShoulder", "LeftElbow",
	"LeftHip", "LeftKnee", "RightHip", "RightKnee",
}

local function fxPart(parent, cframe: CFrame)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = cframe
	part.Parent = parent
	return part
end
local function emitter(parent, items)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Rate = 0
	particleEmitter.Enabled = false
	particleEmitter.LightInfluence = 0
	particleEmitter.ZOffset = 0.5
	for k, item in pairs(items) do
		particleEmitter[k] = item
	end
	particleEmitter.Parent = parent
	return particleEmitter
end
local function nseq(value: number, value2: number, value3: number?): NumberSequence
	if value3 then
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(0.35, value2),
			NumberSequenceKeypoint.new(1, value3),
		})
	end
	return NumberSequence.new(value, value2)
end

local function ring(
	trainingSpecialFx,
	position: Vector3,
	vector3: Vector3,
	value: number,
	value2: number,
	p: number,
	value3: number,
	color: Color3
)
	local part = fxPart(
		trainingSpecialFx,
		CFrame.lookAt(position, position + vector3) * CFrame.Angles(math.rad(-90), 0, 0)
	)
	local attachment = Instance.new("Attachment")
	attachment.Parent = part
	local particleEmitter = emitter(attachment, {
		Texture = TrainingSpecial.Tex.Ring, Color = ColorSequence.new(color), LightEmission = 0.7, Brightness = 2.2,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Lifetime = NumberRange.new(p), SpreadAngle = Vector2.zero,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(0.4, value + (value2 - value) * 0.78),
			NumberSequenceKeypoint.new(1, value2),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value3),
			NumberSequenceKeypoint.new(0.5, value3 + (1 - value3) * 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = NumberRange.new(0, 360),
	})
	particleEmitter:Emit(1)
	Debris:AddItem(part, p + 0.1)
end

local function streaks(
	trainingSpecialFx,
	position: Vector3,
	vector3: Vector3,
	count: number,
	max: number,
	value: number,
	y: number,
	max2: number,
	color: Color3
)
	local part = fxPart(
		trainingSpecialFx,
		CFrame.lookAt(position, position + vector3) * CFrame.Angles(math.rad(-90), 0, 0)
	)
	local attachment = Instance.new("Attachment")
	attachment.Parent = part
	local particleEmitter = emitter(attachment, {
		Texture = TrainingSpecial.Tex.Streak, Color = ColorSequence.new(color), LightEmission = 0.8, Brightness = 2,
		Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(max * 0.75, max), Lifetime = NumberRange.new(max2 * 0.7, max2),
		SpreadAngle = Vector2.new(y, y), Rotation = NumberRange.new(90),
		Size = nseq(value, value * 0.8), Transparency = nseq(0.05, 1), Drag = 6,
		Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	})
	pcall(function() particleEmitter.ShapePartial = 0 end)
	particleEmitter:Emit(count)
	Debris:AddItem(part, max2 + 0.1)
end
local function flash(
	trainingSpecialFx,
	position: Vector3,
	value: number,
	p: number,
	color: Color3,
	brightness: number?,
	flag: boolean?
)
	local part = fxPart(trainingSpecialFx, CFrame.new(position))
	local attachment = Instance.new("Attachment")
	attachment.Parent = part
	local particleEmitter = emitter(attachment, {
		Texture = TrainingSpecial.Tex.Flash, Color = ColorSequence.new(color), LightEmission = 1, Brightness = brightness
			or 4,
		Speed = NumberRange.new(0), Lifetime = NumberRange.new(p), Rotation = NumberRange.new(-12, 12),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value * 0.35),
			NumberSequenceKeypoint.new(0.25, value),
			NumberSequenceKeypoint.new(1, value * 0.6),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.4, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		}),
		ZOffset = 1.5,
	})
	particleEmitter:Emit(1)
	if flag ~= false then
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = math.sqrt(value / 3) * 7
		pointLight.Brightness = 3
		pointLight.Shadows = false
		pointLight.Parent = part
		task.delay(0.05, function()
			if pointLight.Parent then pointLight.Brightness = 1 end
		end)
		task.delay(0.1, function()
			if pointLight.Parent then pointLight:Destroy() end
		end)
	end
	Debris:AddItem(part, p + 0.1)
end

local function targetInfo(instance, position: Vector3)
	local targetFace = instance:FindFirstChild("TargetFace", true)
	if not targetFace then return nil end
	local targetFacePosition = targetFace.Position
	local vector3 = Vector3.new(position.X - targetFacePosition.X, 0, position.Z - targetFacePosition.Z)
	if vector3.Magnitude < 1 then return nil end
	local unit = vector3.Unit
	local radius = math.max(targetFace.Size.Y, targetFace.Size.Z, targetFace.Size.X) / 2
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { instance }
	local function surface(vector3: Vector3)
		local raycastResult = Workspace:Raycast(vector3 + unit * 6, -unit * 9, raycastParams)
		return raycastResult and raycastResult.Position
	end
	local front = surface(targetFacePosition) or targetFacePosition + unit * 0.25
	local unit2 = unit:Cross(Vector3.yAxis).Unit
	local right = -unit2

	local difference = targetFacePosition - Vector3.yAxis * radius * 0.72 - right * radius * 0.42
	local hand = surface(difference) or difference + unit * (front - targetFacePosition):Dot(unit)
	return {
		face = targetFace,
		ctr = targetFacePosition,
		n = unit,
		right = right,
		radius = radius,
		front = front,
		hand = hand,
	}
end

local currentOwner

local state = {
	w = 0,
	v = 0,
	want = 0,
	omega = 9,
	bound = false,
	fov0 = nil,
	focus = nil,
	char = nil,
	owner = nil,
	releaseAt = nil,
	n = Vector3.zAxis,
	rt = Vector3.xAxis,
	params = nil,
	pulseAt = nil,
	pulseAmp = 0,
}

local function camRelease()
	if not state.bound then return end
	state.bound = false
	pcall(function() RunService:UnbindFromRenderStep("TrainingSpecialCam") end)
	local currentCamera = Workspace.CurrentCamera
	if currentCamera and state.fov0 then currentCamera.FieldOfView = state.fov0 end
	state.fov0 = nil
	state.focus = nil
	state.pulseAt = nil
	state.owner = nil
	state.releaseAt = nil
	state.w, state.v, state.want = 0, 0, 0
end
local function camStep(dt: number)
	local currentCamera = Workspace.CurrentCamera
	local char = state.char
	local lowerTorso = if char and char.Parent then char:FindFirstChild("LowerTorso") else nil
	if not currentCamera or not lowerTorso or not lowerTorso:IsA("BasePart") then
		camRelease()
		return
	end
	if state.owner == nil and state.releaseAt and os.clock() >= state.releaseAt then
		state.releaseAt = nil
		state.want = 0
	end
	local omega = state.omega
	state.v += (omega * omega * (state.want - state.w) - 2 * omega * state.v) * dt
	state.w = math.clamp(state.w + state.v * dt, 0, 1)
	if state.owner == nil and state.want == 0 and state.w < 0.003 and math.abs(state.v) < 0.05 then
		camRelease()
		return
	end
	state.fov0 = state.fov0 or currentCamera.FieldOfView
	local position = lowerTorso.Position + Vector3.new(0, 0.9, 0)
	state.focus = if state.focus then state.focus:Lerp(position, 1 - math.exp(-dt * 8)) else position
	local focus = state.focus
	local cframe = currentCamera.CFrame
	local vector = cframe.Position - focus
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	if vector3.Magnitude > 1 and state.w > 0.001 then
		local sign = if vector3:Dot(state.rt) >= 0 then 1 else -1

		local unit = (state.n * 0.6427876096865394 + state.rt * (sign * 0.766044443118978)).Unit

		local viewportSize = currentCamera.ViewportSize
		local v = UserInputService.TouchEnabled and math.min(viewportSize.X, viewportSize.Y) < 500
		local v2 = if v then 0.62 else 0.78
		local position2 = focus + unit * (vector3.Magnitude * v2) + Vector3.yAxis * (vector.Y * 0.8 * v2 / 0.78)
		local raycastResult = if state.params then Workspace:Raycast(focus, position2 - focus, state.params) else nil
		if raycastResult then
			position2 = focus + (position2 - focus).Unit * math.max(2.5, raycastResult.Distance - 0.6)
		end
		currentCamera.CFrame = cframe:Lerp(CFrame.lookAt(position2, focus + Vector3.yAxis * (v and 0.8 or 0)), state.w)
	end
	local v = if state.pulseAt then state.pulseAmp * math.exp(-math.max(0, os.clock() - state.pulseAt) * 9) else 0
	currentCamera.FieldOfView = state.fov0 - v * state.w
end
local function camAcquire(owner, char, p, rt: Vector3, trainingSpecialFx)
	local n = p.n
	state.owner = owner
	state.char = char
	state.n = n
	state.rt = rt
	state.omega = 9
	state.releaseAt = nil
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { char, trainingSpecialFx, (Workspace:FindFirstChild("Effects")) }
	state.params = raycastParams
	if not state.bound then
		state.bound = true
		RunService:BindToRenderStep("TrainingSpecialCam", Enum.RenderPriority.Last.Value + 5, camStep)
	end
end

function TrainingSpecial.CameraState()
	return { bound = state.bound, w = state.w, want = state.want }
end

local function heldSpear(instance, childName: string, hand)
	local grip
	for _, motor6D in ipairs(hand:GetChildren()) do
		if motor6D:IsA("Motor6D") and motor6D.Part1 and motor6D.Part1.Name == "SpearHandle" then
			grip = motor6D
		end
	end
	if not grip then
		for _, motor6D in ipairs(instance:GetDescendants()) do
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

	if not grip then
		local child = instance:FindFirstChild(childName)
		local spearHandle = child and child:FindFirstChild("SpearHandle", true)
		if spearHandle then
			for _, motor6D in ipairs(instance:GetDescendants()) do
				if motor6D:IsA("Motor6D") and motor6D.Part0 == hand and motor6D.Part1 == spearHandle then
					grip = motor6D
					break
				end
			end
		end
	end

	if not grip then return nil end
	local part1 = grip.Part1
	local model = part1
	while model.Parent and model.Parent ~= instance do
		model = model.Parent
	end

	local tip_Att = part1:FindFirstChild("Tip_Att")
	local position = if tip_Att then tip_Att.Position else Vector3.new(0, 0, -2)
	return { model = model, handle = part1, grip = grip, tipLocal = position }
end

function TrainingSpecial.IsActive(): boolean
	return currentOwner ~= nil and not currentOwner.dead
end

function TrainingSpecial.Play(instance, instance2, options)
	options = options or {}
	if currentOwner and not currentOwner.dead then return nil, "busy" end
	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")

	local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")
	if
		not humanoid
		or not humanoidRootPart
		or not (humanoid.Health > 0)
		or humanoid.RigType ~= Enum.HumanoidRigType.R15
	then
		return nil, "no R15 character"
	end
	local rig, v = readRig(instance)
	if not rig then return nil, v end
	local j = rig.J

	local rightHand = instance:FindFirstChild("RightHand")

	local leftHand = instance:FindFirstChild("LeftHand")
	if not rightHand or not leftHand then return nil, "no hands" end
	local equippedSpear = heldSpear(instance, "EquippedSpear", rightHand)
	if not equippedSpear then return nil, "no spear in hand" end
	local equippedSpearL = heldSpear(instance, "EquippedSpearL", leftHand)
	local cframe = humanoidRootPart.CFrame
	local targetInfo2 = targetInfo(instance2, cframe.Position)
	if not targetInfo2 then return nil, "no target" end
	local intensity = math.clamp(tonumber(options.intensity) or 1, 0.5, 3)
	local stabs = math.clamp(math.floor(tonumber(options.stabs) or 1), 1, 8)
	local stabGap = TrainingSpecial.StabGap
	local product = (stabs - 1) * stabGap

	local function warp(p: number)
		if p <= Beats.hit then return p end
		if p <= Beats.hit + product then return Beats.hit end
		return p - product
	end
	local v2 = if typeof(options.tint) == "Color3" then options.tint else white
	local lerpedWhite = white:Lerp(v2, 0.25)

	local vectors = {}
	for _, item in ipairs(list6) do
		local rx, ry, rz = j[item].inst.Transform:ToEulerAnglesXYZ()
		vectors[item] = newVector3(deg(rx), deg(ry), (deg(rz)))
	end

	local position = j.Root.inst.Transform.Position

	local identity2 = identity
	local identity3 = if equippedSpearL then identity else nil
	local vector, right = -targetInfo2.n, targetInfo2.right
	local function poseT(key: string, p: number): CFrame
		local vector = spline(list5, p, function(p)
			if p.pose == "stance" then return vectors[key] end
			return byPose[p.pose][key] or vectors[key]
		end)
		local cframe = CFrame.Angles(rad(vector.X), rad(vector.Y), (rad(vector.Z)))
		if key == "Root" then return CFrame.new(position) * cframe end
		return cframe
	end

	local difference = targetInfo2.front - targetInfo2.n * 0.12
	local function handFor(p, identity: CFrame, vector3: Vector3, vector3_2: Vector3)
		local unit = p.tipLocal.Unit
		local product = basis(vector3_2, Vector3.yAxis) * basis(unit, Vector3.yAxis):Inverse()
		local cframe = CFrame.new(vector3 - product * p.tipLocal) * product
		local cframe2 = p.grip.C0 * identity * p.grip.C1:Inverse()
		return cframe * cframe2:Inverse()
	end
	local distance = (handFor(equippedSpear, identity2, difference, vector).Position - difference).Magnitude
	local scaledDistance = math.min(0.75, distance * 0.3)
	local v3 = math.min(0.55, distance * 0.22)
	local v4 = math.sqrt(math.max(0.01, distance * distance - scaledDistance * scaledDistance - v3 * v3))
	if v4 > 2.4 then
		v4 = 2.4
		v3 = math.sqrt(math.max(0.04, distance * distance - scaledDistance * scaledDistance - v4 * v4))
	end
	local v5 = -(targetInfo2.n * v4 + right * scaledDistance + Vector3.yAxis * v3).Unit
	local result = handFor(equippedSpear, identity2, difference, v5)
	local _position = (result * j.RightWrist.C1).Position
	local hand, position2
	if equippedSpearL then
		local difference2 = difference - right * 0.45 - Vector3.new(0, 0.3, 0)
		local direction = (difference2 - (difference2 + targetInfo2.n * 2 - right * 0.6)).Unit
		hand = handFor(equippedSpearL, identity3, difference2, direction)
		position2 = (hand * j.LeftWrist.C1).Position
	end

	local cframe2 = CFrame.new(targetInfo2.hand + targetInfo2.n * 0.18)
		* CFrame.fromMatrix(Vector3.zero, vector, Vector3.yAxis)
	local position3 = (cframe2 * j.LeftWrist.C1).Position

	local character = {}
	local transforms = ({})
	local function contactPose(dc: Vector3)
		table.clear(transforms)
		for _, item in ipairs(list6) do
			transforms[item] = poseT(item, Beats.hit)
		end
		transforms.Root = j.Root.C0inv * CFrame.new(cframe:VectorToObjectSpace(dc)) * j.Root.C0 * transforms.Root
		fk(rig, cframe, transforms, character)
	end
	local sum = j.RightShoulder.len + j.RightElbow.len
	local sum2 = j.LeftShoulder.len + j.LeftElbow.len

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { instance2 }
	local function floorAt(position: Vector3, p: number)
		local raycastResult = Workspace:Raycast(
			Vector3.new(position.X, cframe.Position.Y + 2, position.Z),
			Vector3.new(0, -9, 0),
			raycastParams
		)
		return if raycastResult then raycastResult.Position.Y else p
	end

	table.clear(transforms)
	for _, item in ipairs(list6) do
		transforms[item] = CFrame.Angles(rad(vectors[item].X), rad(vectors[item].Y), (rad(vectors[item].Z)))
	end
	transforms.Root = CFrame.new(position) * transforms.Root
	fk(rig, cframe, transforms, character)
	local feet = {}
	for _, v6 in ipairs({ "Left", "Right" }) do
		feet[v6] = {
			ankle = (character[v6 .. "LowerLeg"] * j[v6 .. "Ankle"].C0).Position,
			rot = character[v6 .. "Foot"].Rotation,
		}
	end

	local function soleOf(cframe: CFrame, size: Vector3): number
		return cframe.Position.Y
			- (
				math.abs(cframe.RightVector.Y) * size.X
				+ math.abs(cframe.UpVector.Y) * size.Y
				+ math.abs(cframe.LookVector.Y) * size.Z
			)
				/ 2
	end
	local sum3 = 0
	for _, v6 in ipairs({ "Left", "Right" }) do
		local part = instance:FindFirstChild(v6 .. "Foot")
		local size = if part and part:IsA("BasePart") then part.Size else Vector3.new(0.8, 0.3, 1)
		sum3 += (feet[v6].ankle.Y - soleOf(character[v6 .. "Foot"], size)) / 2
	end
	local padY = floorAt(cframe.Position, math.min(feet.Left.ankle.Y, feet.Right.ankle.Y) - sum3)

	local sum4 = j.RightHip.len + j.RightKnee.len
	local clamped = math.clamp(sum4 * 0.84, 1.2, 2.5)
	local v6 = -math.min(targetInfo2.radius * 0.45, 1.1)
	local dc = vector * ((targetInfo2.front - cframe.Position):Dot(vector) - 2.6)
	local floorY = padY
	for i = 1, 18 do
		floorY = floorAt(cframe.Position + dc, padY)
		contactPose(dc)
		dc += Vector3.yAxis * (floorY + clamped - character.LowerTorso.Position.Y)
		contactPose(dc)
		local position4 = (character.UpperTorso * j.RightShoulder.C0).Position

		local sum5 = position4 + vector * (sum * 0.5) - Vector3.new(0, 0.55, 0) + right * 0.12
		local direction = (difference - sum5).Unit
		result = handFor(equippedSpear, identity2, difference, direction)
		local vector_2 = result.Position - sum5
		dc += Vector3.new(vector_2.X, 0, vector_2.Z) * (i < 12 and 0.8 or 0.4)

		local dot = (cframe.Position + dc - targetInfo2.ctr):Dot(right)
		dc -= right * (dot - v6)
	end
	local position4 = (result * j.RightWrist.C1).Position
	contactPose(dc)
	local reachK = (position4 - (character.UpperTorso * j.RightShoulder.C0).Position).Magnitude / sum

	local flag = false
	if not equippedSpearL then
		contactPose(dc)
		local position5 = (character.UpperTorso * j.LeftShoulder.C0).Position
		local sum5 = targetInfo2.hand + targetInfo2.n * 0.18
		local dot = (position5 - sum5):Dot(targetInfo2.n)
		flag = dot > sum2 * 0.95
		local difference2 = position5 - targetInfo2.n * dot
		local maxDistance = math.sqrt(math.max(0, (sum2 * 0.92) ^ 2 - dot * dot))
		local position6 = sum5
		if (position6 - difference2).Magnitude > maxDistance then
			position6 = difference2 + (position6 - difference2).Unit * maxDistance
		end
		local difference3 = position6 - (targetInfo2.ctr + targetInfo2.n * (sum5 - targetInfo2.ctr):Dot(targetInfo2.n))
		if difference3.Magnitude > targetInfo2.radius * 0.92 then
			position6 -= difference3.Unit * (difference3.Magnitude - targetInfo2.radius * 0.92)
		end
		cframe2 = CFrame.new(position6) * cframe2.Rotation
		position3 = (cframe2 * j.LeftWrist.C1).Position
	end

	local vector3 = Vector3.new(dc.X, 0, dc.Z)
	local y = dc.Y

	local land = {}
	local position5 = cframe.Position + vector3
	contactPose(dc)
	local function lungeFoot(key: string, vector3: Vector3, p: number, p2: number)
		local position = (character.LowerTorso * j[key .. "Hip"].C0).Position
		local sum = j[key .. "Hip"].len + j[key .. "Knee"].len
		local y = position.Y - (floorAt(position, floorY) + sum3)
		local v = math.sqrt(math.max(0.05, (sum * p2) ^ 2 - y * y))
		local position6 = position + vector3 * v + right * p

		local dot = (position6 - targetInfo2.ctr):Dot(right)
		if math.abs(dot) > 0.55 then position6 -= right * (dot - math.sign(dot) * 0.55) end
		return { ankle = Vector3.new(position6.X, floorAt(position6, floorY) + sum3, position6.Z), rot = feet[key].rot }
	end
	land.Left = lungeFoot("Left", vector, -0.12, 0.74)
	land.Right = lungeFoot("Right", -vector, 0.08, 0.93)

	local list = {
		{ t = 0, f = 0, u = 0, rest = true },
		{ t = Beats.crouch, f = -0.02, u = -0.45 },
		{ t = 0.1, f = 0.07, u = -0.08 },
		{ t = 0.175, f = 0.55, u = math.max(y, 0) + 1.55 },
		{ t = 0.24, f = 0.95, u = y + 0.5 },
		{ t = Beats.touch, f = 1, u = y + 0.22 },
		{ t = Beats.hit, f = 1.01, u = y - 0.06 },
		{ t = 0.39, f = 1.005, u = y - 0.02 },
		{ t = Beats.push, f = 0.985, u = y + 0.3 },
		{ t = 0.535, f = 0.55, u = math.max(y, 0) + 1.45 },
		{ t = 0.615, f = 0.12, u = 0.55 },
		{ t = Beats.land, f = 0, u = 0.05 },
		{ t = 0.725, f = 0, u = -0.4 },
		{ t = Beats.done, f = 0, u = 0, rest = true },
	}
	local function pathAt(t: number)
		local spline2 = spline(list, t, function(p) return p.f end)
		local spline3 = spline(list, t, function(p) return p.u end)
		return vector3 * spline2 + Vector3.yAxis * spline3
	end

	local trainingSpecialFx = Instance.new("Folder")
	trainingSpecialFx.Name = "TrainingSpecialFx"
	trainingSpecialFx.Parent = Workspace:FindFirstChild("Effects") or Workspace

	local parts = {}
	for _, childName in ipairs({ "UpperTorso", "LowerTorso", "Head" }) do
		local part = instance:FindFirstChild(childName)
		if part and part:IsA("BasePart") and part.CanCollide then
			table.insert(parts, part)
			part.CanCollide = false
		end
	end

	local owner = {
		dead = false,
		status = nil,
		hit = false,
		stabs = 0,
		lastHit = nil,
		metrics = {},
		Dc = dc,
		reachK = reachK,
		land = land,
		feet = feet,
		padY = padY,
		floorY = floorY,
	}
	currentOwner = owner
	instance:SetAttribute("TrainSpecial", true)
	local lastHit = 0
	local v7 = 0
	local previousHit
	local set = {}
	local steppedConnection
	local clone
	local transforms2 = {}
	local transformsByName = {}

	local parts2 = {}
	for _, v8 in ipairs({ equippedSpear, equippedSpearL }) do
		if v8 then
			for _, part in ipairs(v8.model:GetDescendants()) do
				if part:IsA("BasePart") then table.insert(parts2, part) end
			end
		end
	end
	local sizes = {}
	for _, v8 in ipairs({ "Left", "Right" }) do
		local part = instance:FindFirstChild(v8 .. "Foot")
		sizes[v8] = if part and part:IsA("BasePart") then part.Size else Vector3.new(0.8, 0.3, 1)
	end

	local reducedMotionEnabled = false
	pcall(function() reducedMotionEnabled = game:GetService("GuiService").ReducedMotionEnabled end)
	if RunService:IsStudio() and game:GetService("Players").LocalPlayer:GetAttribute("DebugReducedMotion") == true then
		reducedMotionEnabled = true
	end
	local flag2 = options.camera == true and not reducedMotionEnabled

	local function finish(status: string)
		if owner.dead then return end
		owner.dead = true
		owner.status = status
		if steppedConnection then steppedConnection:Disconnect() end

		if flag2 and state.owner == owner then
			state.owner = nil
			state.releaseAt = os.clock() + 0.15
		end
		for _, part in ipairs(parts) do
			if part.Parent then part.CanCollide = true end
		end
		if instance.Parent then instance:SetAttribute("TrainSpecial", nil) end
		task.delay(0.6, function() trainingSpecialFx:Destroy() end)
		if currentOwner == owner then currentOwner = nil end
		if options.onDone then task.spawn(options.onDone, status) end
	end
	function owner:Cancel()
		if owner.dead or previousHit then return end
		previousHit = lastHit
		clone = table.clone(transforms2)
		if flag2 and state.owner == owner then
			state.want = 0
			state.omega = 18
		end
		for _, emitter2 in ipairs(trainingSpecialFx:GetDescendants()) do
			if emitter2:IsA("ParticleEmitter") then emitter2.Enabled = false end
		end
	end

	local result2 = 0
	local function beat(key: string, p: number, callback)
		if not set[key] and p <= result2 then
			set[key] = true
			local success, result = pcall(callback)
			if not success then warn("[TrainingSpecial]", key, result) end
		end
	end

	if flag2 then camAcquire(owner, instance, targetInfo2, right, trainingSpecialFx) end

	local emitter2
	steppedConnection = RunService.Stepped:Connect(function(_, dt)
		if owner.dead then return end
		if not (instance.Parent and humanoidRootPart.Parent and humanoid.Health > 0) then
			finish("cancelled")
			return
		end
		lastHit += dt * TrainingSpecial.TimeScale
		v7 = if stabs == 1 then fastDesign(lastHit) else lastHit
		if
			not (
				previousHit
				or equippedSpear.handle:IsDescendantOf(instance) and equippedSpear.grip:IsDescendantOf(instance)
			)
		then
			owner:Cancel()
		end
		for _, part in ipairs(parts2) do
			part.LocalTransparencyModifier = 0
		end
		result2 = warp(math.min(v7, Beats.done + product))
		local t = result2
		if flag2 and not previousHit and state.owner == owner then
			state.want = if result2 >= 0.03 then 1 else 0
		end

		local remaining, v, v8 = 1, 0, 0
		if product > 0 and v7 > Beats.hit and v7 < Beats.hit + product then
			local ratio = (v7 - Beats.hit) / stabGap
			local rounded = math.floor(ratio)
			local v9 = if rounded + 2 >= stabs then 0.85 else 0.6
			v = v9 * math.sin(math.pi * (ratio - rounded)) ^ 1.15
			remaining = 1 - v
		end
		if v7 >= Beats.hit + product then
			v8 = math.exp(-(v7 - (Beats.hit + product)) * 11)
				* (1 - ramp(v7, Beats.hit + product + 0.18, Beats.hit + product + 0.3))
		end
		local humanoidRootPartCFrame = humanoidRootPart.CFrame

		if previousHit then
			local alpha = 1 - ramp(lastHit - previousHit, 0, 0.12)
			if alpha <= 0 or not clone then
				finish("cancelled")
				return
			end
			for k, v9 in pairs(clone) do
				local entry = j[k]
				if entry then entry.inst.Transform = entry.inst.Transform:Lerp(v9, alpha) end
			end
			return
		end

		table.clear(transforms)
		for _, v9 in ipairs(rig.order) do
			transformsByName[v9.name] = v9.inst.Transform
			transforms[v9.name] = transformsByName[v9.name]
		end
		for _, item in ipairs(list6) do
			transforms[item] = poseT(item, t)
		end
		if v > 0 or v8 > 0 then
			transforms.Waist *= CFrame.fromEulerAnglesXYZ(rad(v * 6 - v8 * 5), rad(v * -13 + v8 * 9), 0)
			transforms.Root *= CFrame.fromEulerAnglesXYZ(rad(v * 4 - v8 * 7), rad(v * -4 + v8 * 3), 0)
		end
		local sum = pathAt(t) - vector * (v * 0.08) + vector * (v8 * 0.12)
		transforms.Root = j.Root.C0inv
			* CFrame.new(humanoidRootPartCFrame:VectorToObjectSpace(sum))
			* j.Root.C0
			* transforms.Root
		fk(rig, humanoidRootPartCFrame, transforms, character)

		local product2 = ramp(t, Beats.crouch, Beats.launch + 0.05) * (1 - ramp(t, Beats.push + 0.06, 0.6))
		if product2 > 0.01 then
			local neck = j.Neck
			local cframe3 = character.UpperTorso * neck.C0 * (transforms.Neck or identity)
			local localVector = cframe3:VectorToObjectSpace(targetInfo2.ctr - character.Head.Position)
			local clamped = math.clamp(
				math.atan2(localVector.Y, math.sqrt(localVector.X * localVector.X + localVector.Z * localVector.Z)),
				math.rad(-45),
				math.rad(55)
			)
			local clamped2 = math.clamp(math.atan2(-localVector.X, -localVector.Z), math.rad(-50), math.rad(50))
			transforms.Neck = (transforms.Neck or identity)
				* CFrame.fromEulerAnglesYXZ(clamped * product2 * 0.7, clamped2 * product2 * 0.7, 0)
			fk(rig, humanoidRootPartCFrame, transforms, character)
		end

		local alpha = math.max(
			1 - ramp(t, Beats.launch - 0.012, Beats.launch + 0.015),
			ramp(t, Beats.land - 0.03, Beats.land)
		)
		for _, v9 in ipairs({ "Left", "Right" }) do
			local v10 = if v9 == "Left" then 0 else 0.012
			local alpha2 = ramp(t, Beats.touch - 0.03 + v10, Beats.touch + v10)
				* (1 - ramp(t, Beats.push - 0.005 - v10, Beats.push + 0.02 - v10))
			local joint = j[v9 .. "Hip"]
			local joint2 = j[v9 .. "Knee"]
			local data = j[v9 .. "Ankle"]
			if alpha > 0.001 then
				limbIK(
					rig,
					transforms,
					character,
					joint,
					joint2,
					"LowerTorso",
					feet[v9].ankle,
					vector + Vector3.new(0, 0.2, 0),
					alpha
				)
				orient(rig, transforms, character, data, feet[v9].rot, alpha)
			end
			if alpha2 > 0.001 then
				limbIK(
					rig,
					transforms,
					character,
					joint,
					joint2,
					"LowerTorso",
					land[v9].ankle,
					vector + Vector3.new(0, 0.2, 0),
					alpha2
				)
				orient(rig, transforms, character, data, land[v9].rot, alpha2)
			end
		end

		local alpha2 = ramp(t, Beats.launch, 0.17) * (1 - ramp(t, 0.5, 0.6))
		local v9 = if stabs == 1 then ramp(t, 0.13, 0.235) * (1 - ramp(t, Beats.touch, Beats.hit)) else 0
		if v9 > 0.001 then
			transforms.Waist = (transforms.Waist or identity) * CFrame.fromEulerAnglesXYZ(rad(v9 * 4), rad(v9 * -16), 0)
			fk(rig, humanoidRootPartCFrame, transforms, character)
		end
		if alpha2 > 0.001 then
			local position = (character.UpperTorso * j.RightShoulder.C0).Position
			local v10 = position - vector * 0.45 + Vector3.new(0, 0.1, 0) + right * 0.2
			local direction = (difference - v10).Unit

			v10 -= direction * (v9 * 0.85) + Vector3.yAxis * (v9 * 0.12)
			local hand2 = handFor(equippedSpear, identity2, v10 + direction * distance, direction)

			local clamped = math.clamp((t - Beats.touch) / (Beats.hit - Beats.touch), 0, 1)
			local alpha3 = clamped * clamped * (2 - clamped) * (1 - ramp(t, Beats.push, 0.5)) * remaining
			local lerped = hand2:Lerp(result, alpha3)
			limbIK(
				rig,
				transforms,
				character,
				j.RightShoulder,
				j.RightElbow,
				"UpperTorso",
				(lerped * j.RightWrist.C1).Position,
				-Vector3.yAxis + right * 0.6,
				alpha2
			)
			orient(rig, transforms, character, j.RightWrist, lerped, alpha2)
		end

		local alpha3 = ramp(t, 0.22, Beats.plant) * (1 - ramp(t, Beats.push - 0.01, 0.48))
		if alpha3 > 0.001 then
			if equippedSpearL and position2 and hand then
				limbIK(
					rig,
					transforms,
					character,
					j.LeftShoulder,
					j.LeftElbow,
					"UpperTorso",
					position2,
					-Vector3.yAxis - right * 0.6,
					alpha3
				)
				orient(rig, transforms, character, j.LeftWrist, hand, alpha3)
			elseif flag then
				local position = (character.UpperTorso * j.LeftShoulder.C0).Position
				local direction = (-vector * 0.8 - Vector3.new(0, 0.5, 0) - right * 0.3).Unit
				local unit = (-right + direction * right:Dot(direction)).Unit
				local cframe3 = CFrame.fromMatrix(position + direction * sum2 * 0.93, unit, -direction)
				limbIK(
					rig,
					transforms,
					character,
					j.LeftShoulder,
					j.LeftElbow,
					"UpperTorso",
					(cframe3 * j.LeftWrist.C1).Position,
					Vector3.new(0, 0.3, 0) - vector,
					alpha3
				)
				orient(rig, transforms, character, j.LeftWrist, cframe3, alpha3)
				owner.sweepTarget = cframe3.Position
			else
				limbIK(
					rig,
					transforms,
					character,
					j.LeftShoulder,
					j.LeftElbow,
					"UpperTorso",
					position3,
					-Vector3.yAxis - right * 0.8,
					alpha3
				)
				orient(rig, transforms, character, j.LeftWrist, cframe2, alpha3)
			end
		end

		local alpha4 = ramp(t, 0, 0.05) * (1 - ramp(t, Beats.done - 0.06, Beats.done))
		for k, transform in pairs(transforms) do
			local transform2 = transformsByName[k]
			if transform2 then transforms[k] = transform2:Lerp(transform, alpha4) end
		end
		fk(rig, humanoidRootPartCFrame, transforms, character)

		for _, v10 in ipairs({ "Left", "Right" }) do
			local v11
			for _ = 1, 2 do
				local entry, size = character[v10 .. "Foot"], sizes[v10]
				local difference2 = entry.Position.Y
					- (
						math.abs(entry.RightVector.Y) * size.X
						+ math.abs(entry.UpVector.Y) * size.Y
						+ math.abs(entry.LookVector.Y) * size.Z
					)
						/ 2
				v11 = v11 or floorAt(entry.Position, padY)
				if difference2 >= v11 - 0.01 then
					break
				end
				local position = (character[v10 .. "LowerLeg"] * j[v10 .. "Ankle"].C0).Position
				limbIK(
					rig,
					transforms,
					character,
					j[v10 .. "Hip"],
					j[v10 .. "Knee"],
					"LowerTorso",
					position + Vector3.yAxis * (v11 - difference2),
					vector + Vector3.new(0, 0.2, 0),
					1
				)
				orient(rig, transforms, character, j[v10 .. "Ankle"], feet[v10].rot, 0.6)
			end
		end

		for k, transform in pairs(transforms) do
			local entry = j[k]
			if entry then
				entry.inst.Transform = transform
				transforms2[k] = transform
			end
		end
		equippedSpear.grip.Transform = equippedSpear.grip.Transform:Lerp(identity2, alpha4)
		if equippedSpearL and identity3 then
			equippedSpearL.grip.Transform = equippedSpearL.grip.Transform:Lerp(identity3, alpha4)
		end

		if options.metrics then
			local product3 = character.RightHand * equippedSpear.grip.C0 * identity2 * equippedSpear.grip.C1:Inverse()
			local product4 = product3 * equippedSpear.tipLocal
			table.insert(owner.metrics, {
				t = t, tipErr = (product4 - difference).Magnitude, handErr = (
					character.LeftHand.Position
					- (if flag then owner.sweepTarget or character.LeftHand.Position else cframe2.Position)
				).Magnitude,
				body = (character.LowerTorso.Position - humanoidRootPartCFrame.Position):Dot(vector), rootDrift = (
					humanoidRootPartCFrame.Position - cframe.Position
				).Magnitude,
				lAnk = (character.LeftLowerLeg * j.LeftAnkle.C0).Position, rAnk = (
					character.RightLowerLeg * j.RightAnkle.C0
				).Position,
			})
		end

		beat("launch", Beats.launch, function()
			local vector3 = Vector3.new(cframe.Position.X, padY, cframe.Position.Z)
			ring(
				trainingSpecialFx,
				vector3 + Vector3.new(0, 0.12, 0),
				Vector3.yAxis,
				1.2,
				intensity * 7.5,
				0.3,
				0.05,
				lerpedWhite
			)
			ring(
				trainingSpecialFx,
				vector3 + Vector3.new(0, 0.9, 0) - vector * 0.2,
				vector,
				0.8,
				intensity * 3.2,
				0.18,
				0.55,
				lerpedWhite
			)
			streaks(
				trainingSpecialFx,
				vector3 + Vector3.new(0, 0.4, 0),
				-vector + Vector3.new(0, 0.15, 0),
				math.floor(intensity * 7),
				34,
				intensity * 1.6,
				35,
				0.16,
				lerpedWhite
			)

			local lowerTorso = instance:FindFirstChild("LowerTorso")
			if lowerTorso then
				local trainSpecialTrail = Instance.new("Attachment")
				trainSpecialTrail.Name = "TrainSpecialTrail"
				trainSpecialTrail.Parent = lowerTorso
				emitter2 = emitter(trainSpecialTrail, {
					Texture = TrainingSpecial.Tex.Streak, Color = ColorSequence.new(lerpedWhite), LightEmission = 0.8, Brightness = 1.8,
					Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
					Speed = NumberRange.new(26, 34), Lifetime = NumberRange.new(0.07, 0.11), SpreadAngle = Vector2.new(10, 10),
					Size = nseq(intensity * 1.8, intensity * 1.4), Transparency = nseq(0.25, 1), Rate = intensity * 60, LockedToPart = false,
					Shape = Enum.ParticleEmitterShape.Box, EmissionDirection = Enum.NormalId.Back,
				})
				emitter2.Enabled = true
				Debris:AddItem(trainSpecialTrail, 1.2)
			end
			if options.onLaunch then task.spawn(options.onLaunch) end
		end)
		beat("touch", Beats.touch, function()
			ring(
				trainingSpecialFx,
				Vector3.new(position5.X, floorY + 0.1, position5.Z),
				Vector3.yAxis,
				0.8,
				intensity * 3.4,
				0.18,
				0.4,
				lerpedWhite
			)
		end)
		if emitter2 and set.launch and not set.trailOff and result2 >= Beats.touch - 0.01 then
			set.trailOff = true
			emitter2.Enabled = false
		end

		while owner.stabs < stabs and v7 >= Beats.hit + owner.stabs * stabGap do
			owner.stabs += 1
			local stabs2 = owner.stabs
			local flag3 = stabs2 == stabs
			owner.hit = true
			owner.lastHit = lastHit
			local success, result3 = pcall(function()
				local v = if stabs == 1 then 1 else (stabs - 2) * 0.18 + 1
				if flag3 then
					flash(
						trainingSpecialFx,
						difference + targetInfo2.n * 0.3,
						intensity * 2.3 * v,
						0.12,
						lerpedWhite,
						3,
						true
					)
					if stabs == 1 then
						ring(
							trainingSpecialFx,
							difference + targetInfo2.n * 0.9,
							targetInfo2.n,
							0.2,
							intensity * 2.2,
							0.1,
							0.25,
							lerpedWhite
						)
					end

					ring(
						trainingSpecialFx,
						targetInfo2.front + targetInfo2.n * 0.08,
						targetInfo2.n,
						0.5,
						intensity * 3.6 * v,
						0.16,
						0.12,
						lerpedWhite
					)
					streaks(
						trainingSpecialFx,
						difference + targetInfo2.n * 0.2,
						targetInfo2.n,
						math.floor(intensity * 8 * v),
						30,
						intensity * 0.85,
						70,
						0.12,
						lerpedWhite
					)
				else
					flash(
						trainingSpecialFx,
						difference + targetInfo2.n * 0.3,
						intensity * 1.25,
						0.06,
						lerpedWhite,
						2.2,
						false
					)
					ring(
						trainingSpecialFx,
						targetInfo2.front + targetInfo2.n * 0.08,
						targetInfo2.n,
						0.4,
						intensity * 1.9,
						0.09,
						0.45,
						lerpedWhite
					)
					streaks(
						trainingSpecialFx,
						difference + targetInfo2.n * 0.2,
						targetInfo2.n,
						3,
						26,
						intensity * 0.6,
						55,
						0.08,
						lerpedWhite
					)
				end
			end)
			if not success then warn("[TrainingSpecial] stab", result3) end
			if flag2 and flag3 then
				state.pulseAt = os.clock()
				state.pulseAmp = (stabs - 2) * 0.4 + 2
			end
			if options.onImpact then
				task.spawn(options.onImpact, difference, vector, stabs2, stabs)
			end
		end
		beat("push", Beats.push, function()
			ring(
				trainingSpecialFx,
				Vector3.new(position5.X, floorY + 0.12, position5.Z),
				Vector3.yAxis,
				1,
				intensity * 5,
				0.24,
				0.12,
				lerpedWhite
			)
			streaks(
				trainingSpecialFx,
				Vector3.new(position5.X, floorY + 0.4, position5.Z),
				targetInfo2.n + Vector3.new(0, 0.12, 0),
				math.floor(intensity * 5),
				30,
				intensity * 1.3,
				30,
				0.14,
				lerpedWhite
			)
			if emitter2 then
				emitter2.Rate = intensity * 40
				emitter2.EmissionDirection = Enum.NormalId.Front
				emitter2.Enabled = true
			end
			if options.onPush then task.spawn(options.onPush) end
		end)
		if emitter2 and set.push and not set.trail2Off and result2 >= Beats.land - 0.02 then
			set.trail2Off = true
			emitter2.Enabled = false
		end
		beat("land", Beats.land, function()
			ring(
				trainingSpecialFx,
				Vector3.new(cframe.Position.X, padY + 0.12, cframe.Position.Z),
				Vector3.yAxis,
				1,
				intensity * 3.2,
				0.2,
				0.45,
				lerpedWhite
			)
			if options.onLand then task.spawn(options.onLand) end
		end)
		if v7 >= Beats.done + product then finish("done") end
	end)
	return owner
end

function TrainingSpecial.CancelAll()
	if currentOwner and not currentOwner.dead then currentOwner:Cancel() end
end

return TrainingSpecial