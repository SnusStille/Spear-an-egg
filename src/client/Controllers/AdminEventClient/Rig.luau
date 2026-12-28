local Workspace = game:GetService("Workspace")
local Rig = {}

local parent = script.Parent.Parent
local AvatarActor = require(parent:WaitForChild("ThrowModules"):WaitForChild("HatchCine"):WaitForChild("AvatarActor"))

local Euler = AvatarActor.Euler
local identity = CFrame.identity

local rad = math.rad

local function clamp01(x: number): number
	return if x < 0 then 0 elseif x > 1 then 1 else x
end
local function smooth(p: number)
	p = clamp01(p)
	return p * p * (3 - p * 2)
end
local function smoother(p: number)
	p = clamp01(p)
	return p * p * p * (p * (p * 6 - 15) + 10)
end
local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end
local function outBack(p: number, value: number?)
	p = clamp01(p) - 1
	local v = value or 1.25
	return 1 + p * p * ((v + 1) * p + v)
end
local function flat(vector: Vector3)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	return if vector3.Magnitude > 0.0001 then vector3.Unit else Vector3.new(0, 0, -1)
end

Rig.clamp01 = clamp01
Rig.smooth = smooth
Rig.smoother = smoother
Rig.lerp = lerp
Rig.outBack = outBack
Rig.flat = flat

function Rig.bump(p: number, p2: number): number
	if p <= 0 or p >= p2 then return 0 end
	return math.sin(math.pi * p / p2) ^ 2
end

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

function Rig.BuildDouble(instance, p)
	local children = {}
	for _, child in ipairs(instance:GetChildren()) do
		local isAccessory = child:IsA("Accessory")
			or child:IsA("Humanoid")
			or child:IsA("BodyColors")
			or child:IsA("Clothing")
			or child:IsA("ShirtGraphic")
			or child:IsA("CharacterMesh")
			or child:IsA("BasePart") and nameSet[child.Name] == true
		if not isAccessory and child.Archivable then
			pcall(function() child.Archivable = false end)
			table.insert(children, child)
		end
	end
	local success, result, v = pcall(AvatarActor.new, instance, p)
	for _, child in ipairs(children) do
		pcall(function() child.Archivable = true end)
	end
	if not success then return nil, tostring(result) end
	if not result then return nil, v end
	result.model.Name = "AdminEventDouble"
	Rig.Measure(result)
	return result
end

function Rig.Measure(object)
	object:SetPose(CFrame.new(0, object.standOffset, 0), {})
	local j = object.J
	local head = object.parts.Head
	object.height = object.cf.Head.Position.Y + head.Size.Y / 2
	object.headY = object.cf.Head.Position.Y
	object.legLen = j.LeftHip.len + j.LeftKnee.len
	object.armLen = j.RightShoulder.len + j.RightElbow.len + j.RightWrist.gripDrop
	local position = (object.cf.UpperTorso * j.RightShoulder.C0).Position
	local position2 = (object.cf.UpperTorso * j.LeftShoulder.C0).Position
	object.shoulderY = (position.Y + position2.Y) / 2
	object.shoulderHalf = math.abs(position.X - position2.X) / 2
	object.hipY = (object.cf.LowerTorso * j.RightHip.C0).Position.Y
	object.chestY = object.shoulderY - 0.3 * (object.shoulderY - object.hipY)
	local halfWidth = 0
	for k, part in pairs(object.parts) do
		if k ~= "HumanoidRootPart" then
			local entry = object.cf[k]
			local midpoint = (
				math.abs(entry.RightVector.X) * part.Size.X
				+ math.abs(entry.UpVector.X) * part.Size.Y
				+ math.abs(entry.LookVector.X) * part.Size.Z
			)
				/ 2
			halfWidth = math.max(halfWidth, math.abs(entry.Position.X) + midpoint)
		end
	end
	object.halfWidth = halfWidth
end

function Rig.Attention(p: number, p2: number)
	local sin = math.sin(p * 1.55 + p2)
	return {
		Waist = Euler(sin * 0.5 + 2.5, 0, 0), Neck = Euler(-2 - sin * 0.3, 0, 0),
		RightShoulder = Euler(1.5, 0, sin * 0.35 + 4), LeftShoulder = Euler(1.5, 0, -4 - sin * 0.35),
		RightElbow = Euler(7, 0, 0), LeftElbow = Euler(7, 0, 0),
	}
end

function Rig.Commander(x: number)
	local sin = math.sin(x * 1.3)
	return {
		Waist = Euler(sin * 0.4 + 4, 0, 0), Neck = Euler(1, 0, 0),
		RightShoulder = Euler(0, 0, 5), LeftShoulder = Euler(-2, 0, -6 - sin * 0.3),
		RightElbow = Euler(10, 0, 0), LeftElbow = Euler(12, 0, 0),
	}
end

function Rig.StancePose(p: number, p2: number)
	local sin = math.sin(p * 2 + p2)
	return {
		Root = Euler(0, 8, 0), Waist = Euler(sin * 0.4 + -6, -8, 0), Neck = Euler(4, 6, 0),
		LeftShoulder = Euler(0, 0, -4), LeftElbow = Euler(10, 0, 0), RightShoulder = identity, RightElbow = identity,
	}
end

function Rig.BlendPose(pose, items, alpha: number)
	if alpha <= 0 then return pose end
	if alpha >= 1 then return items end
	local result = {}
	for k, item in pairs(pose) do
		result[k] = item:Lerp(items[k] or identity, alpha)
	end
	for k, item in pairs(items) do
		if pose[k] == nil then result[k] = identity:Lerp(item, alpha) end
	end
	return result
end

function Rig.AddPose(self, key: string, euler: CFrame)
	self[key] = (self[key] or identity) * euler
end

local function easeGaze(object, options)
	local position = object.cf.Head.Position
	local now = os.clock()
	local gaze = object._gaze
	local dir
	local lookW = options.lookW or 0
	if options.look and lookW > 0.001 then
		local v = options.look - position
		if v.Magnitude > 0.001 then
			v = v.Unit
			local vector3 = Vector3.new(v.X, 0, v.Z)
			local magnitude = vector3.Magnitude
			if magnitude > 0.001 then
				local angle = math.clamp(math.atan2(v.Y, magnitude), math.rad(-32), math.rad(24))
				v = vector3 / magnitude * math.cos(angle) + Vector3.yAxis * math.sin(angle)
			end
			dir = v
		end
	end
	if not gaze or now - gaze.at > 0.5 then
		gaze = { dir = dir or object.cf.Head.LookVector, w = if dir then lookW else 0, at = now }
		object._gaze = gaze
	else
		local elapsed = math.clamp(now - gaze.at, 0, 0.1)
		gaze.at = now
		local alpha = 1 - math.exp(-elapsed * 6.5)
		if dir then
			local angle = math.acos(math.clamp(gaze.dir:Dot(dir), -1, 1))
			local min = math.min(angle * alpha, elapsed * math.rad(170))
			if angle > 0.0001 then
				local cross = gaze.dir:Cross(dir)
				if cross.Magnitude > 0.00001 then
					gaze.dir = (CFrame.fromAxisAngle(cross.Unit, min) * gaze.dir).Unit
				else
					gaze.dir = gaze.dir:Lerp(dir, alpha).Unit
				end
			end
			gaze.w += (lookW - gaze.w) * alpha
		else
			gaze.w += (0 - gaze.w) * alpha
		end
	end
	if gaze.w > 0.002 then
		object:Look(position + gaze.dir * 25, gaze.w, options.lookWaist or 0.25)
	end
end
Rig.EaseGaze = easeGaze

function Rig.Apply(object, data)
	object:SetPose(data.root, data.pose)
	if data.fL then object:LegIK("Left", data.fL, data.fwdL, 1) end
	if data.fR then object:LegIK("Right", data.fR, data.fwdR, 1) end
	easeGaze(object, data)
	if data.hR and (data.wR or 0) > 0.001 then
		object:ArmIK("Right", data.hR, data.poleR, data.wR)
	end
	if data.hL and (data.wL or 0) > 0.001 then
		object:ArmIK("Left", data.hL, data.poleL, data.wL)
	end
	object:Commit()
end

function Rig.HeadPoint(p)
	return p.cf.Head.Position
end

local function spearFrame(vector3: Vector3, p: number, vector3_2: Vector3, vector: Vector3): CFrame
	local unit = vector3_2.Unit
	local vector_2 = vector - unit * vector:Dot(unit)
	if vector_2.Magnitude < 0.001 then vector_2 = unit:Cross(Vector3.zAxis) end
	if vector_2.Magnitude < 0.001 then vector_2 = unit:Cross(Vector3.xAxis) end
	vector_2 = vector_2.Unit
	return CFrame.fromMatrix(vector3 - unit * p, vector_2, unit, vector_2:Cross(unit))
end
Rig.SpearFrame = spearFrame

function Rig.ShaftPoint(cframe: CFrame, p: number): Vector3
	return cframe.Position + cframe.UpVector * p
end

function Rig.SpearProto(template)
	local parts = {}
	for _, part in ipairs(template:GetDescendants()) do
		if part:IsA("BasePart") then table.insert(parts, part) end
	end
	local spearHandle = template:FindFirstChild("SpearHandle", true)
	local tip_Att = spearHandle and spearHandle:FindFirstChild("Tip_Att")
	local butt_Att = spearHandle and spearHandle:FindFirstChild("Butt_Att")
	local vector, position

	if tip_Att and butt_Att and (tip_Att.WorldPosition - butt_Att.WorldPosition).Magnitude > 1 then
		vector = (tip_Att.WorldPosition - butt_Att.WorldPosition).Unit
		position = butt_Att.WorldPosition
	else
		local cframe, size = template:GetBoundingBox()
		if size.X >= size.Y and size.X >= size.Z then
			vector = cframe.RightVector
		elseif size.Y >= size.Z then
			vector = cframe.UpVector
		else
			vector = cframe.LookVector
		end
		position = cframe.Position
		local spear_Head = template:FindFirstChild("Spear_Head", true)
		if spear_Head and spear_Head:IsA("BasePart") and (spear_Head.Position - position):Dot(vector) < 0 then
			vector = -vector
		end
	end
	local minDot, maxDot = math.huge, -math.huge
	for _, part in ipairs(parts) do
		if part.Transparency < 1 then
			for _, v in ipairs({ -0.5, 0.5 }) do
				for _, v2 in ipairs({ -0.5, 0.5 }) do
					for _, v3 in ipairs({ -0.5, 0.5 }) do
						local position2 = part.CFrame * Vector3.new(part.Size.X * v, part.Size.Y * v2, part.Size.Z * v3)
						local dot = (position2 - position):Dot(vector)
						minDot = math.min(minDot, dot)
						maxDot = math.max(maxDot, dot)
					end
				end
			end
		end
	end

	local spear_Head = template:FindFirstChild("Spear_Head", true)
	local vector_2
	if spear_Head and spear_Head:IsA("BasePart") then
		vector_2 = spear_Head.CFrame.RightVector
	else
		vector_2 = vector:Cross(Vector3.zAxis)
	end
	local position2 = position + vector * minDot
	local cframe = spearFrame(position2, 0, vector, vector_2)
	local state = { template = template, len = maxDot - minDot, offs = {}, names = {} }
	for i, part in ipairs(parts) do
		state.offs[i] = cframe:ToObjectSpace(part.CFrame)
	end
	state.headD = state.len - 0.7
	if spear_Head and spear_Head:IsA("BasePart") then
		state.headD = math.clamp(cframe:PointToObjectSpace(spear_Head.Position).Y, 1, state.len)
	end
	return state
end

local class = {}
class.__index = class

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local result
local set = {}
local instances = {}
local v = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then 4 else 10

local heartbeatConnection
local function stopIdle(key)
	local instance = instances[key]
	instances[key] = nil
	if instance then pcall(function() instance:Destroy() end) end
end
local function startIdleLoop()
	if heartbeatConnection then return end
	local elapsed = 1
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		local now = os.clock()
		if elapsed >= 0.35 then
			elapsed = 0
			local currentCamera = Workspace.CurrentCamera
			local position = if currentCamera then currentCamera.CFrame.Position else Vector3.zero
			local list = {}
			for k in pairs(set) do
				local model = k.model
				if not model or not model.Parent then
					set[k] = nil
					stopIdle(k)
				elseif k.idleVfx == true and k.visible and k.cf and model:GetAttribute("AE_FxBusy") ~= true then
					local distance = (k.cf.Position - position).Magnitude
					if distance <= 140 then table.insert(list, { s = k, d = distance }) end
				end
			end
			table.sort(list, function(a, b) return a.d < b.d end)
			local sSet = {}
			for i = 1, math.min(#list, v) do
				sSet[list[i].s] = true
			end
			for k in pairs(instances) do
				if not sSet[k] then
					stopIdle(k)
				end
			end
			for k in pairs(sSet) do
				if instances[k] == nil then
					if not result then
						local success, result2 = pcall(function()
							return require(
								game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SpearVFX")
							)
						end)
						result = if success then result2 else false
					end
					local success = false
					local result2
					if result then success, result2 = pcall(result.StartIdle, k.model) end
					instances[k] = if success and result2 then result2 else false
				end
			end
			if next(set) == nil and next(instances) == nil and heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
				return
			end
		end
		for _, instance in pairs(instances) do
			if instance then pcall(function() instance:Update(now) end) end
		end
	end)
end

function Rig.NewSpear(proto, parent)
	local adminEventSpear = proto.template:Clone()
	local parts = {}
	for _, descendant in ipairs(adminEventSpear:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = true
			descendant.LocalTransparencyModifier = 1
			table.insert(parts, descendant)
		elseif
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
			or descendant:IsA("WeldConstraint")
			or descendant:IsA("JointInstance")
		then
			descendant:Destroy()
		elseif descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
			descendant.Enabled = false
		end
	end
	adminEventSpear.Name = "AdminEventSpear"
	adminEventSpear.Parent = parent
	local self = setmetatable(
		{ model = adminEventSpear, parts = parts, proto = proto, visible = false, cf = nil },
		class
	)
	set[self] = true
	startIdleLoop()
	return self
end

function class:SetVisible(visible: boolean)
	if self.visible == visible then return end
	self.visible = visible
	for _, part in ipairs(self.parts) do
		part.LocalTransparencyModifier = if visible then 0 else 1
	end
end

function class:Collect(list, list2)
	if not self.visible or not self.cf then return end
	local offs = self.proto.offs
	local cf = self.cf
	for i, part in ipairs(self.parts) do
		table.insert(list, part)
		table.insert(list2, cf * offs[i])
	end
end

function class:Destroy()
	stopIdle(self)
	set[self] = nil
	if self.model then self.model:Destroy() end
	self.model = nil
end

function Rig.CommitSpears(list)
	local parts = {}
	local cframes = {}
	for _, item in ipairs(list) do
		item:Collect(parts, cframes)
	end
	if #parts > 0 then
		pcall(function() Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end)
	end
end

function Rig.HoldFrame(data, cframe: CFrame, p)
	local clamped = math.clamp(data.hipY + 0.55 * (data.shoulderY - data.hipY), 1.2, p.len - 1.6)
	local product = cframe * Vector3.new(data.shoulderHalf + 0.6, 0.03, -0.3)
	local unit = (cframe.UpVector + cframe.RightVector * 0.03 + cframe.LookVector * 0.05).Unit
	return spearFrame(product + unit * clamped, clamped, unit, cframe.RightVector), clamped
end
function Rig.HoldPole(cframe: CFrame): Vector3
	return cframe.RightVector * 0.9 - cframe.LookVector * 0.6 - cframe.UpVector * 0.2
end

function Rig.CarryFrame(owner, cframe: CFrame, proto, p: number)
	local cframe2 = cframe * CFrame.new(0, -owner.standOffset, 0)
	local product = cframe2 * Vector3.new(owner.shoulderHalf + 0.45, owner.hipY + 0.05, -0.32)
	local angle = rad(p + 7)
	local unit = (cframe2.UpVector * math.cos(angle) + cframe2.LookVector * math.sin(angle)).Unit
	local clamped = math.clamp(owner.hipY + 0.05 - 0.5, 1, proto.len * 0.6)
	return spearFrame(product, clamped, unit, cframe2.RightVector), clamped
end

function Rig.ReadyFrame(data, cframe: CFrame, p, angle: number, p2: number, high: number?)
	local product = cframe
		* Vector3.new(data.shoulderHalf + 0.15, data.shoulderY - p2 + (high or 0.34) * data.armLen, 0.32)
	local unit = (cframe.LookVector * math.cos(angle) + cframe.UpVector * math.sin(angle)).Unit
	local v = p.len * 0.47
	return spearFrame(product, v, unit, cframe.RightVector), v
end

local class2 = {}
class2.__index = class2

function Rig.NewPlan(p, cframe: CFrame)
	local self = setmetatable({ a = p, feet = { Left = {}, Right = {} }, keys = {}, lands = {} }, class2)
	local hipWidth = p.hipWidth
	local lookVector = cframe.LookVector
	table.insert(self.feet.Left, {
		pos = cframe * Vector3.new(-hipWidth, 0, 0),
		fwd = lookVector,
		t0 = -math.huge,
		t1 = -math.huge,
		lift = 0,
	})
	table.insert(self.feet.Right, {
		pos = cframe * Vector3.new(hipWidth, 0, 0),
		fwd = lookVector,
		t0 = -math.huge,
		t1 = -math.huge,
		lift = 0,
	})
	table.insert(self.keys, { t = -math.huge, pos = cframe.Position, fwd = lookVector })
	self.last = { pos = cframe.Position, fwd = lookVector, t = -math.huge }
	return self
end

function class2:Plant(side: string, pos: Vector3, vector: Vector3, t0: number, t: number, lift: number)
	table.insert(self.feet[side], { pos = pos, fwd = flat(vector), t0 = t0, t1 = t, lift = lift })
	table.insert(self.lands, { t = t, side = side, pos = pos, lift = lift })
end

function class2:Key(t: number, pos: Vector3, vector: Vector3, ease: boolean?)
	table.insert(self.keys, { t = t, pos = pos, fwd = flat(vector), ease = ease })
	self.last = { pos = pos, fwd = flat(vector), t = t }
end

function class2:Foot(key: string, p: number)
	local foot = self.feet[key]
	local foundIndex = 1
	for i = 2, #foot do
		if not (foot[i].t0 <= p) then
			break
		end
		foundIndex = i
	end
	local entry = foot[foundIndex]
	if foundIndex > 1 and p < entry.t1 then
		local entry2 = foot[foundIndex - 1]
		local ratio = (p - entry.t0) / (entry.t1 - entry.t0)
		local alpha = lerp(ratio, smoother(ratio), 0.55)
		local sum = entry2.pos:Lerp(entry.pos, alpha) + Vector3.yAxis * (math.sin(math.pi * ratio) ^ 1.2 * entry.lift)
		local lerped = entry2.fwd:Lerp(entry.fwd, smooth(ratio))
		return sum, if lerped.Magnitude > 0.001 then lerped.Unit else entry.fwd, ratio
	end
	return entry.pos, entry.fwd, nil
end

function class2:Root(p: number)
	local keys = self.keys
	if p <= keys[1].t or #keys == 1 then return keys[1].pos, keys[1].fwd end
	for i = 2, #keys do
		local key = keys[i]
		if p < key.t then
			local key2 = keys[i - 1]
			if key2.t == -math.huge then return key2.pos, key2.fwd end
			local alpha = (p - key2.t) / (key.t - key2.t)
			if key.ease then
				alpha = smooth(alpha)
			end
			local lerped = key2.fwd:Lerp(key.fwd, alpha)
			return key2.pos:Lerp(key.pos, alpha), if lerped.Magnitude > 0.001 then lerped.Unit else key.fwd
		end
	end
	local key = keys[#keys]
	return key.pos, key.fwd
end

function class2:Drop(p: number, p2: number)
	local v, v2
	for _, v3 in ipairs({ "Left", "Right" }) do
		local _, _, v4 = self:Foot(v3, p)
		if v4 then
			v = v4
			v2 = v3
		end
	end
	if v then
		return lerp(p2, 0.04, math.sin(math.pi * v)), v, v2
	end
	local maxRemaining = 0
	for _, land in ipairs(self.lands) do
		local difference = p - land.t
		if difference >= 0 and difference < 0.35 then
			maxRemaining = math.max(maxRemaining, 1 - difference / 0.35)
		end
	end
	for _, key in ipairs({ "Left", "Right" }) do
		for _, v3 in ipairs(self.feet[key]) do
			local difference = v3.t0 - p
			if difference >= 0 and difference < 0.25 then
				maxRemaining = math.max(maxRemaining, 1 - difference / 0.25)
			end
		end
	end
	return lerp(0.03, p2, smooth(maxRemaining)), nil, nil
end

local function other(kind: string): string
	return kind == "Left" and "Right" or "Left"
end

function class2:Walk(pos: Vector3, t: number, p: number, value: string?, value2: number?)
	local a = self.a
	local lastPos = self.last.pos
	local vector3 = Vector3.new(pos.X - lastPos.X, 0, pos.Z - lastPos.Z)
	local magnitude = vector3.Magnitude
	if magnitude < 0.05 then return t end
	local unit = vector3.Unit
	local cross = unit:Cross(Vector3.yAxis)
	local product = a.legLen * 0.9 * (value2 or 1)
	local count = math.max(1, math.floor(magnitude / product + 0.5))
	local ratio = magnitude / count

	local v = if count == 1 then 1.8399999999999999 else count - 2 + 1.18 + 1.1 + 0.66
	local ratio2 = (p - t) / v
	local v2 = ratio2 * 0.74
	local hipWidth = a.hipWidth
	local kind = value or "Right"
	local currentT = t
	local positions = { Left = lastPos - cross * hipWidth, Right = lastPos + cross * hipWidth }
	self:Key(t, lastPos, self.last.fwd)
	for i = 1, count do
		local product2 = ratio2 * (i == 1 and 1.18 or i == count and 1.1 or 1)
		local t2 = currentT + product2
		local position = lastPos + unit * (ratio * i) + cross * (if kind == "Right" then hipWidth else -hipWidth)
		self:Plant(kind, position, unit, t2 - v2 * (product2 / ratio2), t2, 0.32 * a.legLen / 2)
		positions[kind] = position
		local midpoint = (positions.Left + positions.Right) / 2
		self:Key(t2, Vector3.new(midpoint.X, lastPos.Y, midpoint.Z), unit, i == 1)
		currentT = t2
		kind = other(kind)
	end

	local position = pos + cross * (if kind == "Right" then hipWidth else -hipWidth)
	local t0, t2 = currentT + ratio2 * 0.04, currentT + ratio2 * 0.66
	self:Plant(kind, position, unit, t0, t2, 0.14 * a.legLen / 2)
	self:Key(t2, pos, unit, true)
	return t2, ratio2
end

function class2:Turn(vector: Vector3, p: number, p2: number)
	local a = self.a
	local pos = self.last.pos
	local fwd = self.last.fwd
	vector = flat(vector)
	local hipWidth = a.hipWidth
	local cross = vector:Cross(Vector3.yAxis)
	local side = fwd:Cross(vector).Y > 0 and "Left" or "Right"

	local function at(kind: string)
		return pos + cross * (if kind == "Right" then hipWidth else -hipWidth)
	end
	self:Plant(side, at(side), vector, p, p + p2 * 0.55, 0.1 * a.legLen)
	self:Plant(other(side), at(other(side)), vector, p + p2 * 0.42, p + p2, 0.08 * a.legLen)
	self:Key(p, pos, fwd)
	self:Key(p + p2, pos, vector, true)
end

function class2:StepBack(p: number, p2: number, dt: number)
	local a = self.a
	local pos = self.last.pos
	local fwd = self.last.fwd
	local pos2 = pos - fwd * p
	local cross = fwd:Cross(Vector3.yAxis)
	local hipWidth = a.hipWidth
	self:Plant("Right", pos2 + cross * hipWidth, fwd, p2, p2 + dt * 0.55, 0.06 * a.legLen)
	self:Plant("Left", pos2 - cross * hipWidth, fwd, p2 + dt * 0.4, p2 + dt, 0.05 * a.legLen)
	self:Key(p2, pos, fwd)
	self:Key(p2 + dt, pos2, fwd, true)
end

function Rig.WalkPose(p, p2, object, p3: number, vector3: Vector3, vector3_2: Vector3, flag: boolean): number
	local foot = object:Foot("Left", p3)
	local foot2 = object:Foot("Right", p3)
	local v = p2.legLen * 0.9
	local clamped = math.clamp(((foot2 - vector3):Dot(vector3_2) - (foot - vector3):Dot(vector3_2)) / v, -1.2, 1.2)
	Rig.AddPose(p, "LeftShoulder", Euler(clamped * 19, 0, 0))
	Rig.AddPose(p, "LeftElbow", Euler(math.max(clamped, 0) * 6 + 6, 0, 0))
	if not flag then
		Rig.AddPose(p, "RightShoulder", Euler(clamped * -19, 0, 0))
		Rig.AddPose(p, "RightElbow", Euler(math.max(-clamped, 0) * 6 + 6, 0, 0))
	end
	Rig.AddPose(p, "Waist", Euler(0, clamped * 5, 0))
	Rig.AddPose(p, "Root", Euler(0, clamped * -3.5, 0))

	Rig.AddPose(p, "Neck", Euler(math.abs(clamped) * -1.5, 0, 0))
	return clamped
end

local class3 = {}
class3.__index = class3

function Rig.Handover(owner, hunter, proto, transfer: number, og: CFrame, hg: CFrame)
	local self = setmetatable({}, class3)
	self.owner = owner
	self.hunter = hunter
	self.proto = proto
	self.og = og
	self.hg = hg
	self.m = {
		Offer = transfer - 1.75, OfferEnd = transfer - 1.1, Push = transfer - 1, PushEnd = transfer - 0.75, Reach = transfer
			- 0.55,
		Transfer = transfer,
		Release = transfer + 0.36, Steady = transfer + 0.46, Draw = transfer + 0.5, DrawEnd = transfer + 1.1,
	}
	local len = proto.len
	self.len = len
	local vector = flat(hg.Position - og.Position)
	local midpoint = (og.Position + hg.Position) / 2

	local sum = Vector3.new(midpoint.X, math.max(og.Position.Y, hg.Position.Y), midpoint.Z)
		- vector * 0.08
		+ Vector3.new(0, 0.3, 0)

	self.present = spearFrame(sum, 0, Vector3.yAxis, vector)
	local unit = (Vector3.new(0, 0.9961947, 0) + vector * 0.08715574274765817).Unit
	self.push = spearFrame(sum + vector * 0.1, 0, unit, vector)
	self.k2, self.holdD = Rig.HoldFrame(hunter, hg, proto)
	self.k1 = self.push:Lerp(self.k2, 0.5) + Vector3.new(0, 0.3, 0)
	self.carry0, self.carryD = Rig.CarryFrame(owner, og * CFrame.new(0, owner.standOffset - 0.03, 0), proto, 0)

	self.oR = math.clamp(owner.hipY - 0.3 - 0.05, 0.9, len * 0.4)
	self.oL = math.clamp(math.min(owner.chestY, hunter.chestY) - 0.3 - 0.15, self.oR + 0.75, len * 0.62)
	self.hR = math.clamp(hunter.chestY + 0.3 - 0.3, self.oL + 0.6, len * 0.72)
	self.hL = self.oL
	self.center = sum + Vector3.yAxis * ((self.oL + self.hR) / 2)
	return self
end

function class3:SpearCF(p: number)
	local m = self.m
	if p < m.Offer then return nil end
	if p < m.OfferEnd then
		local alpha = smoother((p - m.Offer) / (m.OfferEnd - m.Offer))
		return self.carry0:Lerp(self.present, alpha) + Vector3.yAxis * (math.sin(math.pi * alpha) * 0.12)
	end
	if p < m.Draw then
		return self.present:Lerp(self.push, smooth((p - m.Push) / (m.PushEnd - m.Push)))
	end
	if p < m.DrawEnd then
		local ratio = (p - m.Draw) / (m.DrawEnd - m.Draw)
		if ratio < 0.5 then
			return self.push:Lerp(self.k1, smoother(ratio / 0.5))
		end
		return self.k1:Lerp(self.k2, smoother((ratio - 0.5) / 0.5))
	end
	return nil
end

function class3:OwnerHands(p: number, cframe: CFrame)
	local m = self.m
	if p < m.Offer then return nil end
	if p < m.Release then
		local t = smoother((p - m.Offer) / (m.OfferEnd - m.Offer))
		local lerped = lerp(self.carryD, self.oL, t)
		local smoothed = smooth((p - m.Offer - 0.15) / 0.55)
		return Rig.ShaftPoint(cframe, lerped), 1, Rig.ShaftPoint(cframe, self.oR), smoothed
	end
	local remaining = 1 - smoother((p - m.Release) / 0.42)
	return Rig.ShaftPoint(self.push, self.oL), remaining, Rig.ShaftPoint(self.push, self.oR), remaining
end

function class3:HunterHands(p: number, cframe: CFrame)
	local m = self.m
	if p < m.Reach then return nil end
	local clamp01_2 = clamp01((p - m.Draw) / (m.DrawEnd - m.Draw))
	local product = smoother((p - m.Reach) / (m.Transfer - m.Reach)) * (1 - smooth((clamp01_2 - 0.55) / 0.35))
	local smoother2 = smoother((p - m.Release) / (m.Steady - m.Release + 0.15))
	local lerped = lerp((self.oL + self.oR) / 2, self.holdD, smoother(clamp01_2))
	return Rig.ShaftPoint(cframe, lerped), smoother2, Rig.ShaftPoint(cframe, self.hR), product
end

Rig.STOMP = 0.26
function Rig.Armed(data, cframe: CFrame, p, p2: number, p3: number?, p4: number, angle: number, state, p5)
	local spear, clamped = Rig.HoldFrame(data, cframe, p)
	local hipWidth = data.hipWidth
	local lookVector = cframe.LookVector
	local pose = Rig.Attention(p2, p4)
	local v = if p3 then (p2 - p3) / 0.52 else -1
	state.look = cframe * Vector3.new(0, data.headY, -40)
	state.lookW = 0.5
	state.hL, state.wL = nil, 0
	if v <= 0 then
		state.root = cframe * CFrame.new(0, data.standOffset - 0.03, 0)
		state.pose = pose
		state.fL = cframe * Vector3.new(-hipWidth, 0, 0)
		state.fwdL = lookVector
		state.fR = cframe * Vector3.new(hipWidth, 0, 0)
		state.fwdR = lookVector
		local hR = Rig.ShaftPoint(spear, clamped)
		local poleR = Rig.HoldPole(cframe)
		state.hR = hR
		state.poleR = poleR
		state.wR = 1
		state.spear = spear
		return
	end

	local v2
	if v < 0.17 then
		v2 = smooth(v / 0.17) * 0.1 + 0.03
	else
		v2 = outBack((v - 0.17) / 0.33, 1.6) * 0.12 + 0.13
	end
	local readyFrame, v3 = Rig.ReadyFrame(data, cframe, p, angle, v2, p5 and p5.high)
	local stancePose = Rig.StancePose(p2, p4)
	if p5 and p5.leftDown then
		stancePose.LeftShoulder = Euler(8, 0, -14)
		stancePose.LeftElbow = Euler(24, 0, 0)
	end
	state.root = cframe * CFrame.new(0, data.standOffset - v2, 0)
	state.pose = Rig.BlendPose(pose, stancePose, smoother((v - 0.1) / 0.45))

	local clamp01_2 = clamp01((v - 0.17) / 0.33)
	local clamp01_3 = clamp01((v - 0.2) / 0.32)
	local product = cframe * Vector3.new(-hipWidth * 1.15, 0, -0.55)
	local product2 = cframe * Vector3.new(hipWidth * 1.3, 0, 0.45)
	state.fL = (cframe * Vector3.new(-hipWidth, 0, 0)):Lerp(product, smoother(clamp01_2))
		+ Vector3.yAxis * (math.sin(math.pi * clamp01_2) * 0.22)
	state.fwdL = lookVector
	state.fR = (cframe * Vector3.new(hipWidth, 0, 0)):Lerp(product2, smoother(clamp01_3))
		+ Vector3.yAxis * (math.sin(math.pi * clamp01_3) * 0.08)
	state.fwdR = lookVector:Lerp(lookVector + cframe.RightVector * 0.45, smooth(clamp01_3)).Unit

	local sum = spear + Vector3.yAxis * (smooth(v / 0.17) * 0.22)
	local spear2, v4

	if v < 0.17 then
		spear2 = sum
		v4 = clamped
	else
		local v5 = (v - 0.17) / 0.33
		local alpha = smoother(v5)
		local lerped = sum:Lerp(readyFrame, alpha)
		local clamped2 = math.max(0, outBack(v5, 1.4) - alpha)
		spear2 = lerped + lookVector * (clamped2 * 0.6)
		v4 = lerp(clamped, v3, smooth(v5))
	end
	state.spear = spear2
	state.hR, state.wR = Rig.ShaftPoint(spear2, v4), 1
	state.poleR = cframe.RightVector * 0.9
		- cframe.UpVector * (smooth((v - 0.17) / 0.33) * 0.39999999999999997 + 0.2)
		- cframe.LookVector * 0.3
	if not p5 or not p5.leftDown then
		state.hL = cframe
			* Vector3.new(-data.shoulderHalf * 0.35, data.shoulderY - v2 + 0.06 * data.armLen, -0.82 * data.armLen)
		state.poleL = -cframe.RightVector * 0.7 - cframe.UpVector * 0.7
		state.wL = smoother((v - 0.2) / 0.3)
	end
end

return Rig