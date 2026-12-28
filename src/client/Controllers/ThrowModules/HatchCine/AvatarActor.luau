local Workspace = game:GetService("Workspace")

local AvatarActor = {}
AvatarActor.__index = AvatarActor

local identity = CFrame.identity

local rad = math.rad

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
	local localVector = rotation:VectorToObjectSpace(offset)
	local rotationLocalVector = rotation:VectorToObjectSpace(vector3)
	local product = basis(localVector, rotationLocalVector) * basis(bone, vector):Inverse()
	return product * joint.C1.Rotation
end

function AvatarActor.Euler(value: number?, value2: number?, value3: number?): CFrame
	return CFrame.Angles(rad(value or 0), rad(value2 or 0), rad(value3 or 0))
end

function AvatarActor.new(instance, parent)
	if not instance then return nil, "no character" end
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid or not instance:FindFirstChild("HumanoidRootPart") then
		return nil, "no humanoid"
	end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return nil, "rig is not R15" end
	local archivable = instance.Archivable
	instance.Archivable = true
	local success, result = pcall(function() return instance:Clone() end)
	instance.Archivable = archivable
	if not success or not result then return nil, "clone failed" end

	for _, descendant in ipairs(result:GetDescendants()) do
		if
			descendant.Parent
			and (
				descendant:IsA("LuaSourceContainer")
				or descendant:IsA("Sound")
				or descendant:IsA("ForceField")
				or descendant:IsA("Tool")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("SurfaceGui")
				or descendant:IsA("ProximityPrompt")
				or descendant:IsA("Animator")
				or descendant:IsA("ClickDetector")
				or descendant:IsA("Highlight")
				or descendant:IsA("Model")
					and (
						descendant.Name == "EquippedSpear"
						or descendant.Name == "EquippedSpearL"
						or descendant.Name == "CarriedPet"
					)
				or descendant:IsA("Motor6D") and (descendant.Name == "SpearGrip" or descendant.Name == "SpearGripL")
			)
		then
			pcall(function() descendant:Destroy() end)
		end
	end
	local humanoid2 = result:FindFirstChildOfClass("Humanoid")
	if humanoid2 then
		pcall(function()
			humanoid2.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			humanoid2.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			humanoid2.NameDisplayDistance = 0
			humanoid2.HealthDisplayDistance = 0
			humanoid2.BreakJointsOnDeath = false
			humanoid2.RequiresNeck = false
			humanoid2.EvaluateStateMachine = false
		end)
	end
	local self = setmetatable({}, AvatarActor)
	self.model = result
	self.parts = {}
	self.J = {}
	self.order = {}
	self.T = {}
	self.cf = {}

	local dict = {}
	for _, descendant in ipairs(result:GetDescendants()) do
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
			and nameSet[part.Name]
			and nameSet[part2.Name]
		then
			dict[part.Name] = dict[part.Name] or {}
			table.insert(dict[part.Name], { name = descendant.Name, p1 = part2.Name, C0 = c0, C1 = c1 })
		end
	end
	local list = { "HumanoidRootPart" }
	local set = { HumanoidRootPart = true }
	while #list > 0 do
		local p0 = table.remove(list, 1)
		for _, v in ipairs(dict[p0] or {}) do
			if not set[v.p1] then
				set[v.p1] = true
				local v2 = { name = v.name, p0 = p0, p1 = v.p1, C0 = v.C0, C1 = v.C1, C1inv = v.C1:Inverse() }
				self.J[v.name] = v2
				table.insert(self.order, v2)
				table.insert(list, v.p1)
			end
		end
	end
	for _, v in ipairs({
		"Root", "Waist", "Neck", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
		"LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
	}) do
		if not self.J[v] then
			result:Destroy()
			return nil, "rig missing joint " .. v
		end
	end

	self.extras = {}
	local function bodyOf(part)
		for _, descendant in ipairs(result:GetDescendants()) do
			local part2, part3
			if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
				part2 = descendant.Part0
				part3 = descendant.Part1
			elseif descendant:IsA("Constraint") and descendant.Attachment0 and descendant.Attachment1 then
				part2 = descendant.Attachment0.Parent
				part3 = descendant.Attachment1.Parent
			end
			if part2 == part and part3 and part3:IsA("BasePart") and nameSet[part3.Name] then
				return part3
			end
			if part3 == part and part2 and part2:IsA("BasePart") and nameSet[part2.Name] then
				return part2
			end
		end
		return nil
	end
	for _, part in ipairs(result:GetDescendants()) do
		if part:IsA("BasePart") and (not nameSet[part.Name] or part.Parent ~= result) then
			local v = bodyOf(part)
			if not v then
				local foundPart
				local minDistance = math.huge
				for _, part2 in ipairs(result:GetChildren()) do
					if part2:IsA("BasePart") and nameSet[part2.Name] and part2.Name ~= "HumanoidRootPart" then
						local distance = (part2.Position - part.Position).Magnitude
						if distance < minDistance then
							foundPart = part2
							minDistance = distance
						end
					end
				end
				v = foundPart
			end
			if v then
				table.insert(self.extras, { part = part, body = v.Name, off = v.CFrame:ToObjectSpace(part.CFrame) })
			end
		end
	end
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") or descendant:IsA("Constraint") then
			descendant:Destroy()
		end
	end
	for _, part in ipairs(result:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			part.LocalTransparencyModifier = 0
			part.Anchored = true
			if nameSet[part.Name] and part.Parent == result then self.parts[part.Name] = part end
		end
	end
	self.parts.HumanoidRootPart.Transparency = 1
	self.partList, self.partNames = {}, {}
	for partName, part in pairs(self.parts) do
		table.insert(self.partList, part)
		table.insert(self.partNames, partName)
	end
	for _, extra in ipairs(self.extras) do
		table.insert(self.partList, extra.part)
	end

	local j = self.J
	for _, v in ipairs({ "Left", "Right" }) do
		local entry = j[v .. "Hip"]
		local entry2 = j[v .. "Knee"]
		local joint = j[v .. "Ankle"]
		entry.bone = entry2.C0.Position - entry.C1.Position
		entry.len = entry.bone.Magnitude
		entry2.bone = joint.C0.Position - entry2.C1.Position
		entry2.len = entry2.bone.Magnitude
		local entry3 = j[v .. "Shoulder"]
		local entry4 = j[v .. "Elbow"]
		local entry5 = j[v .. "Wrist"]
		entry3.bone = entry4.C0.Position - entry3.C1.Position
		entry3.len = entry3.bone.Magnitude
		entry4.bone = entry5.C0.Position - entry4.C1.Position
		entry4.len = entry4.bone.Magnitude

		local part = self.parts[v .. "Hand"]
		local child = part and part:FindFirstChild(v .. "GripAttachment")
		local position = if child then child.Position else Vector3.new(0, -0.3, 0)
		entry5.gripDrop = (entry5.C1.Position - position).Magnitude
		entry5.gripLocal = position
	end

	self:_fk(identity)
	local minValue = math.huge
	for _, v in ipairs({ "Left", "Right" }) do
		local part = self.parts[v .. "Foot"]
		local y = self.cf[v .. "Foot"].Position.Y - part.Size.Y / 2
		minValue = math.min(minValue, y)
		local y2 = (self.cf[v .. "LowerLeg"] * j[v .. "Ankle"].C0).Position.Y
		j[v .. "Ankle"].height = y2 - y
	end
	self.standOffset = -minValue
	self.hipWidth = math.abs((j.LeftHip.C0.Position - j.RightHip.C0.Position).X) / 2
	result.Name = "HatchCineAvatar"
	result.Parent = parent
	self:Hide()
	return self
end

function AvatarActor:_fk(humanoidRootPart: CFrame)
	local cf = self.cf
	cf.HumanoidRootPart = humanoidRootPart
	for _, v in ipairs(self.order) do
		cf[v.p1] = cf[v.p0] * v.C0 * (self.T[v.name] or identity) * v.C1inv
	end
end

function AvatarActor:SetPose(root: CFrame, items)
	table.clear(self.T)
	for k, item in pairs(items) do
		self.T[k] = item
	end
	self.root = root
	self:_fk(root)
end

function AvatarActor:LegIK(p: string, vector3: Vector3, vector: Vector3, alpha: number?)
	alpha = alpha or 1
	if alpha <= 0 then return end
	local j = self.J
	local joint = j[p .. "Hip"]
	local joint2 = j[p .. "Knee"]
	local entry = j[p .. "Ankle"]
	local lowerTorso = self.cf.LowerTorso
	local position = (lowerTorso * joint.C0).Position
	local sum = vector3 + Vector3.yAxis * entry.height
	local len, len2 = joint.len, joint2.len
	local difference = sum - position
	local magnitude = math.clamp(difference.Magnitude, 0.1, (len + len2) * 0.998)
	local unit = difference.Unit
	local clamped = math.clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1)
	local angle = math.acos(clamped)
	local vector3_2 = Vector3.new(vector.X, 0, vector.Z)
	local vector3Unit = vector3_2.Unit
	local v = vector3Unit - unit * vector3Unit:Dot(unit)
	if v.Magnitude < 0.001 then v = vector3Unit end
	v = v.Unit
	local position2 = position + (unit * math.cos(angle) + v * math.sin(angle)) * len
	local position3 = position + unit * magnitude
	local result = aim(lowerTorso, joint, joint.bone, Vector3.new(0, 0, -1), position2 - position, v)
	local product = lowerTorso * joint.C0 * result * joint.C1inv
	local result2 = aim(product, joint2, joint2.bone, Vector3.new(0, 0, -1), position3 - position2, v)
	local rotation = (product * joint2.C0 * result2 * joint2.C1inv * entry.C0).Rotation
	local rotation2 = CFrame.lookAt(Vector3.zero, vector3Unit).Rotation
	local product2 = rotation:Inverse() * rotation2 * entry.C1.Rotation
	local t = self.T
	t[joint.name] = (t[joint.name] or identity):Lerp(result, alpha)
	t[joint2.name] = (t[joint2.name] or identity):Lerp(result2, alpha)
	t[entry.name] = (t[entry.name] or identity):Lerp(product2, alpha)
	self:_fk(self.root)
end

function AvatarActor:ArmIK(p: string, vector3: Vector3, vector: Vector3, alpha: number?)
	alpha = alpha or 1
	if alpha <= 0 then return end
	local j = self.J
	local joint = j[p .. "Shoulder"]
	local joint2 = j[p .. "Elbow"]
	local entry = j[p .. "Wrist"]
	local upperTorso = self.cf.UpperTorso
	local position = (upperTorso * joint.C0).Position
	local difference = position - vector3
	local sum = vector3 + (if difference.Magnitude > 0.001 then difference.Unit else Vector3.yAxis) * entry.gripDrop
	local len, len2 = joint.len, joint2.len
	local difference2 = sum - position
	local magnitude = math.clamp(difference2.Magnitude, 0.1, (len + len2) * 0.998)
	local unit = difference2.Unit
	local clamped = math.clamp((len * len + magnitude * magnitude - len2 * len2) / (2 * len * magnitude), -1, 1)
	local angle = math.acos(clamped)
	local v = vector - unit * vector:Dot(unit)
	if v.Magnitude < 0.001 then v = -Vector3.yAxis end
	v = v.Unit
	local position2 = position + (unit * math.cos(angle) + v * math.sin(angle)) * len
	local position3 = position + unit * magnitude
	local result = aim(upperTorso, joint, joint.bone, Vector3.new(0, 0, -1), position2 - position, -v)
	local product = upperTorso * joint.C0 * result * joint.C1inv
	local result2 = aim(product, joint2, joint2.bone, Vector3.new(0, 0, -1), position3 - position2, -v)
	local t = self.T
	t[joint.name] = (t[joint.name] or identity):Lerp(result, alpha)
	t[joint2.name] = (t[joint2.name] or identity):Lerp(result2, alpha)
	self:_fk(self.root)
end

function AvatarActor:Look(vector3: Vector3, value: number?, value2: number?)
	value = value or 1
	if value <= 0.001 then return end
	local j = self.J
	local function turn(p, key: string, p2: number, max: number, max2: number)
		local v = self.T[p.name] or identity
		local cframe = self.cf[key] * p.C0 * v
		local localVector = cframe:VectorToObjectSpace(vector3 - self.cf.Head.Position)
		if localVector.Magnitude < 0.05 then return end
		local clamped = math.clamp(math.atan2(-localVector.X, -localVector.Z) * p2, -max, max)
		local clamped2 = math.clamp(
			math.atan2(localVector.Y, math.sqrt(localVector.X * localVector.X + localVector.Z * localVector.Z)) * p2,
			-max2,
			max2
		)
		self.T[p.name] = v * CFrame.fromEulerAnglesYXZ(clamped2 * value, clamped * value, 0)
		self:_fk(self.root)
	end
	turn(j.Waist, "LowerTorso", value2 or 0.35, math.rad(35), math.rad(22))
	turn(j.Neck, "UpperTorso", 1, math.rad(70), math.rad(50))
end

function AvatarActor:Lift(y: number)
	local vector3 = Vector3.new(0, y, 0)
	for k, v in pairs(self.cf) do
		self.cf[k] = v + vector3
	end
	if self.root then self.root += vector3 end
end

function AvatarActor:GripPoint(p: string)
	return self.cf[p .. "Hand"] * self.J[p .. "Wrist"].gripLocal
end

function AvatarActor:PartCF(key: string)
	return self.cf[key]
end

function AvatarActor:Commit()
	if self.hidden or not self.model.Parent then return end
	local cframes = table.create(#self.partList)
	for i, partName in ipairs(self.partNames) do
		cframes[i] = self.cf[partName]
	end
	local len = #self.partNames
	for i, extra in ipairs(self.extras) do
		cframes[len + i] = self.cf[extra.body] * extra.off
	end
	pcall(function()
		(self.world or Workspace):BulkMoveTo(self.partList, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function AvatarActor:Hide()
	self.hidden = true
	for _, descendant in ipairs(self.model:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = 1
		end
	end
end

function AvatarActor:Show()
	self.hidden = false
	for _, descendant in ipairs(self.model:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = 0
		end
	end
end

function AvatarActor:Destroy()
	if self.model then self.model:Destroy() end
	self.model = nil
end

return AvatarActor