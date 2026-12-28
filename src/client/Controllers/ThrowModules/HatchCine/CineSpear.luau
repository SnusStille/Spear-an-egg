local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CineSpear = {}
CineSpear.__index = CineSpear

function CineSpear.new(instance, vector3: Vector3, parent)
	if not instance then return nil end
	local archivable = instance.Archivable
	instance.Archivable = true
	local success, result = pcall(function() return instance:Clone() end)
	instance.Archivable = archivable
	if not success or not result then return nil end
	result.Name = "HatchCineSpear"
	result:SetAttribute("TwinsLanded", nil)
	result:SetAttribute("SpearLanded", nil)
	result:SetAttribute("IdleInFlight", nil)
	if result:GetAttribute("VfxBase") == true then
		for _, descendant in ipairs(result:GetDescendants()) do
			if
				descendant:GetAttribute("Base") ~= true
				and descendant.Parent
				and descendant.Name ~= "SpearHandle"
				and (
					descendant.ClassName == "Part"
					or not (
						descendant:IsA("BasePart")
						or descendant:IsA("Model")
						or descendant:IsA("JointInstance")
						or descendant:IsA("WeldConstraint")
					)
				)
			then
				descendant:Destroy()
			end
		end
	end
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("Trail") then
			descendant.Enabled = false
		elseif descendant:IsA("LuaSourceContainer") or descendant:IsA("Sound") then
			descendant:Destroy()
		end
	end
	local part = result:FindFirstChild("SpearHandle", true)
	if not part or not part:IsA("BasePart") then
		part = result.PrimaryPart or result:FindFirstChildWhichIsA("BasePart", true)
	end
	if not part then
		result:Destroy()
		return nil
	end
	local self = setmetatable({}, CineSpear)
	self.model = result
	self.handle = part
	self.orig = {}
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Light") then
			self.orig[descendant] = descendant.Enabled
		end
	end
	self.visible = true
	self.handleOff = part.CFrame:ToObjectSpace(result:GetPivot())

	local cframe = part.CFrame
	local vector3_2, vector3_3 = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, part2 in ipairs(result:GetDescendants()) do
		if part2:IsA("BasePart") and part2.Transparency < 1 then
			local localPoint = cframe:PointToObjectSpace(part2.Position)
			local halfMagnitude = part2.Size.Magnitude / 2
			vector3_2 = Vector3.new(
				math.min(vector3_2.X, localPoint.X - halfMagnitude),
				math.min(vector3_2.Y, localPoint.Y - halfMagnitude),
				math.min(vector3_2.Z, localPoint.Z - halfMagnitude)
			)
			vector3_3 = Vector3.new(
				math.max(vector3_3.X, localPoint.X + halfMagnitude),
				math.max(vector3_3.Y, localPoint.Y + halfMagnitude),
				math.max(vector3_3.Z, localPoint.Z + halfMagnitude)
			)
		end
	end
	local vector = vector3_3 - vector3_2
	local tipAxis
	if vector.X >= vector.Y and vector.X >= vector.Z then
		tipAxis = Vector3.xAxis
	elseif vector.Y >= vector.Z then
		tipAxis = Vector3.yAxis
	else
		tipAxis = Vector3.zAxis
	end
	local localPoint = cframe:PointToObjectSpace(vector3)
	if localPoint:Dot(tipAxis) < 0 then tipAxis = -tipAxis end
	self.tipAxis = tipAxis
	self.length = math.max(vector.X, vector.Y, vector.Z)
	self.embedded = cframe
	result.Parent = parent

	self.wantIdle = true
	self:_startIdle()
	self.autoStep = game:GetService("RunService").RenderStepped:Connect(function() self:StepVfx() end)

	return self
end

function CineSpear:HandleCF()
	return self.handle.CFrame
end

function CineSpear:SetHandle(handle: CFrame)
	self.model:PivotTo(handle * self.handleOff)
end

function CineSpear:OutAxis()
	return -(self.embedded.Rotation * self.tipAxis)
end

function CineSpear:ShaftPoint(p: number, cframe: CFrame?)
	local v = cframe or self:HandleCF()
	return v.Position + v.Rotation * self.tipAxis * p
end

function CineSpear:SetVisible(visible: boolean)
	if not self.model then return end
	self.visible = visible
	if not visible then self:_stopIdle() end
	for _, descendant in ipairs(self.model:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = if visible then 0 else 1
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Light") then
			local entry = self.orig[descendant]
			descendant.Enabled = visible and (entry == nil or entry == true)
		end
	end
	if visible and self.wantIdle then self:_startIdle() end
end

function CineSpear:StartIdleVfx()
	self.wantIdle = true
	if self.visible then self:_startIdle() end
end
function CineSpear:_startIdle()
	if self.idle or not self.model then return end
	local success, result = pcall(function()
		return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SpearVFX"))
	end)
	if not success or not result then return end
	local success2, result2 = pcall(result.StartIdle, self.model)
	if success2 and result2 then
		self.idle = result2
		self.idleNext = 0
	end
end
function CineSpear:_stopIdle()
	if self.idle then pcall(function() self.idle:Destroy() end) end
	self.idle = nil
end
function CineSpear:StepVfx()
	local idle = self.idle
	if not idle then return end
	local now = os.clock()
	if now < (self.idleNext or 0) then return end
	self.idleNext = now + 1 / 30
	local success = pcall(idle.Update, idle, now)
	if not success then
		self:_stopIdle()
		self.wantIdle = false
	end
end

function CineSpear:Destroy()
	if self.autoStep then
		self.autoStep:Disconnect()
		self.autoStep = nil
	end
	self:_stopIdle()
	self.wantIdle = false
	if self.model then self.model:Destroy() end
	self.model = nil
end

return CineSpear