local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FxKit = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FxKit"))
local rad, newVector3 = math.rad, Vector3.new
local Leap = {}
local function smooth(value)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end

local list = {
	{
		0,
		{
			Waist = { -26, 0, 0 },
			Neck = { 18, 0, 0 },
			RightHip = { 62, 0, 0 },
			LeftHip = { 48, 0, 0 },
			RightKnee = { -88, 0, 0 },
			LeftKnee = { -78, 0, 0 },
			RightShoulder = { -46, 0, 12 },
			LeftShoulder = { -52, 0, -14 },
			RightElbow = { 24, 0, 0 },
			LeftElbow = { 30, 0, 0 },
		},
	},
	{
		0.16,
		{
			Waist = { 10, 0, 0 },
			Neck = { 14, 0, 0 },
			RightHip = { 58, 0, 0 },
			LeftHip = { -22, 0, 0 },
			RightKnee = { -74, 0, 0 },
			LeftKnee = { -14, 0, 0 },
			RightShoulder = { 150, 0, 14 },
			LeftShoulder = { 118, 0, -22 },
			RightElbow = { 26, 0, 0 },
			LeftElbow = { 18, 0, 0 },
		},
	},
	{
		0.46,
		{
			Waist = { -30, 0, 0 },
			Neck = { -14, 0, 0 },
			RightHip = { 96, 0, 0 },
			LeftHip = { 88, 0, 0 },
			RightKnee = { -112, 0, 0 },
			LeftKnee = { -104, 0, 0 },
			RightShoulder = { 64, 0, 22 },
			LeftShoulder = { 52, 0, -20 },
			RightElbow = { 62, 0, 0 },
			LeftElbow = { 78, 0, 0 },
		},
	},
	{
		0.78,
		{
			Waist = { 20, 0, 0 },
			Neck = { -20, 0, 0 },
			RightHip = { 30, 0, 0 },
			LeftHip = { -16, 0, 0 },
			RightKnee = { -66, 0, 0 },
			LeftKnee = { -46, 0, 0 },
			RightShoulder = { 172, 0, 10 },
			LeftShoulder = { 40, 0, -52 },
			RightElbow = { 30, 0, 0 },
			LeftElbow = { 22, 0, 0 },
		},
	},
	{
		1,
		{
			Waist = { -34, 0, 0 },
			Neck = { 24, 0, 0 },
			RightHip = { 74, 0, 0 },
			LeftHip = { 34, 0, 0 },
			RightKnee = { -96, 0, 0 },
			LeftKnee = { -84, 0, 0 },
			RightShoulder = { 34, 0, 16 },
			LeftShoulder = { -40, 0, -40 },
			RightElbow = { 22, 0, 0 },
			LeftElbow = { 26, 0, 0 },
		},
	},
}
local keys = {}
for key in pairs(list[1][2]) do
	table.insert(keys, key)
end

function Leap.Pose(instance, p: number, value: number?)
	local descendantsByName = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
		if
			(descendant:IsA("Motor6D") or descendant:IsA("AnimationConstraint"))
			and table.find(keys, descendant.Name)
			and not descendantsByName[descendant.Name]
		then
			descendantsByName[descendant.Name] = descendant
		end
	end
	local startTime = os.clock()
	local steppedConnection

	value = value or 0.05
	steppedConnection = RunService.Stepped:Connect(function()
		local elapsed = os.clock() - startTime
		if elapsed > p + value + 0.16 or not instance.Parent then
			steppedConnection:Disconnect()
			return
		end

		local alpha = math.min(1, elapsed / 0.06) * (1 - smooth((elapsed - p - value) / 0.16))
		local progress = math.clamp(elapsed / p, 0, 1)
		local item, item2 = list[1], list[2]
		for i = 1, #list - 1 do
			if progress >= list[i][1] then
				item = list[i]
				item2 = list[i + 1]
			end
		end
		local smoothed = smooth((progress - item[1]) / (item2[1] - item[1]))
		for k, descendant in pairs(descendantsByName) do
			local entry, entry2 = item[2][k], item2[2][k]
			local cframe = CFrame.Angles(
				rad(entry[1] + (entry2[1] - entry[1]) * smoothed),
				rad(entry[2] + (entry2[2] - entry[2]) * smoothed),
				(rad(entry[3] + (entry2[3] - entry[3]) * smoothed))
			)
			descendant.Transform = descendant.Transform:Lerp(cframe, alpha)
		end
	end)
end

function Leap.Trail(instance, p, duration: number, color: Color3, color2: Color3)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 1.5, 0)
	attachment2.Position = Vector3.new(0, -1.7, 0)
	attachment.Parent = humanoidRootPart
	attachment2.Parent = humanoidRootPart
	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment
	trail.Attachment1 = attachment2
	trail.Lifetime = 0.34
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(color2, color)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	trail.WidthScale = NumberSequence.new(1, 0.1)
	trail.Parent = humanoidRootPart
	local instance2 = FxKit.Host(p, humanoidRootPart.CFrame)
	local result = FxKit.Emit(instance2, "spark", { c = color, l = color2, rate = 46, s = 1.2, sp = 0.4 })
	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		if humanoidRootPart.Parent then instance2.CFrame = humanoidRootPart.CFrame end
	end)
	task.delay(duration, function()
		trail.Enabled, result.Enabled = false, false
		heartbeatConnection:Disconnect()
		task.delay(0.9, function()
			trail:Destroy()
			attachment:Destroy()
			attachment2:Destroy()
			instance2:Destroy()
		end)
	end)
end
function Leap.Time(a: Vector3, b: Vector3): number
	return math.clamp(0.62 + (b - a).Magnitude / 190, 0.75, 1.35)
end

function Leap.Go(instance, cframe: CFrame, p: number)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoidRootPart or not humanoid then return false end
	local position = humanoidRootPart.Position
	local vector3 = newVector3(cframe.Position.X - position.X, 0, cframe.Position.Z - position.Z)
	local v = if vector3.Magnitude > 1 then vector3.Unit else cframe.LookVector
	local clamped = math.clamp(11 + vector3.Magnitude * 0.13, 12, 34)
	local cframe2 = CFrame.lookAt(position, position + v)

	local elapsed = 0
	local done = false
	local flag = true
	local autoRotate = humanoid.AutoRotate
	humanoid.AutoRotate = false
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	local position2 = position
	local heartbeatConnection
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if not (humanoidRootPart.Parent and humanoid.Health > 0) then
			flag, done = false, true
			heartbeatConnection:Disconnect()
			return
		end
		elapsed += dt
		local cframe3

		if elapsed < 0.13 then
			cframe3 = humanoidRootPart.CFrame.Rotation:Lerp(cframe2.Rotation, math.min(1, dt * 24))
				+ (position - Vector3.new(0, 0.55, 0) * smooth(elapsed / 0.13))
		else
			local alpha = math.min(1, (elapsed - 0.13) / p)
			local position3 = position:Lerp(cframe.Position, alpha) + Vector3.yAxis * clamped * 4 * alpha * (1 - alpha)
			local rx = -2 * math.pi * smooth((alpha - 0.2) / 0.52)
			cframe3 = CFrame.new(position3)
				* cframe2.Rotation:Lerp(cframe.Rotation, smooth((alpha - 0.7) / 0.3))
				* CFrame.Angles(rx, 0, 0)
			if alpha >= 1 then done = true end
		end
		humanoidRootPart.CFrame = cframe3
		if done then
			humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
		else
			humanoidRootPart.AssemblyLinearVelocity = (cframe3.Position - position2) / math.max(dt, 1 / 240)
		end
		humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
		position2 = cframe3.Position
		if done then heartbeatConnection:Disconnect() end
	end)
	local startTime = os.clock()
	while not done and os.clock() - startTime < 4 do
		task.wait()
	end
	heartbeatConnection:Disconnect()
	if humanoid.Parent then
		humanoid.AutoRotate = autoRotate
		humanoid:ChangeState(Enum.HumanoidStateType.Running)
	end
	return flag
end
return Leap