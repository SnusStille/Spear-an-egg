local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local cframes = {
	RightShoulder = CFrame.Angles(0, math.rad(16), 0) * CFrame.Angles(math.rad(30), 0, 0),
	LeftShoulder = CFrame.Angles(0, math.rad(-16), 0) * CFrame.Angles(math.rad(30), 0, 0),
	RightElbow = CFrame.Angles(math.rad(60), 0, 0),
	LeftElbow = CFrame.Angles(math.rad(60), 0, 0),
	RightWrist = CFrame.Angles(math.rad(-10), 0, 0),
	LeftWrist = CFrame.Angles(math.rad(-10), 0, 0),
}
local childNames = {
	RightShoulder = "RightUpperArm",
	LeftShoulder = "LeftUpperArm",
	RightElbow = "RightLowerArm",
	LeftElbow = "LeftLowerArm",
	RightWrist = "RightHand",
	LeftWrist = "LeftHand",
}

local valuesByKey = {}

local function joints(instance)
	local childrenByChildName = {}
	local count = 0
	for childName, childName2 in pairs(childNames) do
		local child = instance:FindFirstChild(childName2)
		local child2 = child and child:FindFirstChild(childName)
		if child2 and (child2:IsA("Motor6D") or child2:IsA("AnimationConstraint")) then
			childrenByChildName[childName] = child2
			count += 1
		end
	end
	return childrenByChildName, count
end

RunService.Stepped:Connect(function(_, dt)
	local characterSet = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character and character.Parent then
			characterSet[character] = true
			if not valuesByKey[character] then
				valuesByKey[character] = { weight = 0, joints = {}, count = 0 }
			end
		end
	end
	for k in pairs(valuesByKey) do
		if not characterSet[k] then valuesByKey[k] = nil end
	end
	for instance, value in pairs(valuesByKey) do
		local hasCarriedPet = instance:GetAttribute("CarriedPetId") ~= nil
			and instance:FindFirstChild("CarriedPet") ~= nil
		local weight = if hasCarriedPet then 1 else 0
		if value.weight ~= weight then
			local v = dt / 0.18
			if weight > value.weight then
				value.weight = math.min(1, value.weight + v)
			else
				value.weight = math.max(0, value.weight - v)
			end
		end
		if value.weight > 0 then
			if value.count < 6 then value.joints, value.count = joints(instance) end
			local alpha = value.weight * value.weight * (3 - value.weight * 2)
			for k, joint in pairs(value.joints) do
				if joint.Parent then
					joint.Transform = joint.Transform:Lerp(cframes[k], alpha)
				else
					value.joints, value.count = joints(instance)
					break
				end
			end
		end
	end
end)