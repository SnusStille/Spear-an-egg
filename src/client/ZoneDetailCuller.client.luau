local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local GraphicsTier = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("GraphicsTier"))

local nameSet = {
	CliffDecor = true,
	FloorDecor = true,
	Flora = true,
}

local Zones = Workspace:WaitForChild("Zones", 60)
if not Zones then return end
if script:GetAttribute("Enabled") == nil then script:SetAttribute("Enabled", true) end

local valuesByKey = {}

local function split(inst, parent, detail: boolean, units)
	local len = #inst:GetDescendants()
	if len <= 120 or #inst:GetChildren() == 0 or inst:IsA("BasePart") or inst:IsA("Model") and len <= 480 then
		table.insert(units, { inst = inst, parent = parent, n = len + 1, detail = detail, hidden = false })
		return
	end
	for _, child in ipairs(inst:GetChildren()) do
		split(child, inst, detail, units)
	end
end

local function unitsOf(instance, value)
	if value.units then return value.units end
	local scenery = instance:FindFirstChild("Scenery")
	if not scenery then return nil end
	local units = {}
	for _, child in ipairs(scenery:GetChildren()) do
		split(child, scenery, nameSet[child.Name] == true, units)
	end
	value.units = units
	return units
end

local connections = {}
Zones.ChildRemoved:Connect(function(child)
	if connections[child] then
		connections[child]:Disconnect()
		connections[child] = nil
	end
end)

local function boxOf(model, value, at: number)
	local box = value.box
	if box and at - box.at < 60 then return box end
	if connections[model] or not model:IsA("Model") then return nil end
	if not box and not model:FindFirstChildWhichIsA("BasePart", true) then
		connections[model] = model.DescendantAdded:Connect(function(part)
			if part:IsA("BasePart") and connections[model] then
				connections[model]:Disconnect()
				connections[model] = nil
			end
		end)
		return nil
	end
	local success, result, v = pcall(function()
		local cframe, size = model:GetBoundingBox()
		return cframe, size
	end)
	if not success or v.Magnitude < 1 then
		if box then
			box.at = at
			return box
		end
		return nil
	end
	local box2 = { cf = result, half = v / 2, at = at }
	if box then
		box2.half = Vector3.new(
			math.max(box2.half.X, box.half.X),
			math.max(box2.half.Y, box.half.Y),
			math.max(box2.half.Z, box.half.Z)
		)
	end
	value.box = box2
	return box2
end

local function nearDist(actual, position: Vector3): number
	local localPoint = actual.cf:PointToObjectSpace(position)
	local half = actual.half
	local vector3 = Vector3.new(
		math.clamp(localPoint.X, -half.X, half.X),
		math.clamp(localPoint.Y, -half.Y, half.Y),
		math.clamp(localPoint.Z, -half.Z, half.Z)
	)
	return (localPoint - vector3).Magnitude
end

local flag = false
local dict = {}
local function readRoad()
	table.clear(dict)
	local huntRoad = Workspace:GetAttribute("HuntRoad")
	if type(huntRoad) == "string" then
		for i, v in ipairs(string.split(huntRoad, ",")) do
			if v ~= "" and not dict[v] then dict[v] = i end
		end
	end
end
Workspace:GetAttributeChangedSignal("HuntRoad"):Connect(readRoad)
local function decide()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local enabled = script:GetAttribute("Enabled") ~= false
	flag = currentCamera.CameraType ~= Enum.CameraType.Custom
	local position = currentCamera.CFrame.Position
	local now = os.clock()
	for _, child in ipairs(Zones:GetChildren()) do
		local value = valuesByKey[child]
		if not value then
			value = { units = nil, box = nil, state = 0, d = 0, pending = false }
			valuesByKey[child] = value
		end
		local result = boxOf(child, value, now)
		if result then
			local magnitude = nearDist(result, position)
			value.d = magnitude

			local cullK = GraphicsTier.Get().cullK

			local state
			if not enabled then
				state = 0
			elseif value.state == 2 then
				state = if magnitude > 850 * cullK then 2 elseif magnitude > 380 * cullK then 1 else 0
			elseif value.state == 1 then
				state = if magnitude > 950 * cullK then 2 elseif magnitude > 380 * cullK then 1 else 0
			elseif magnitude > 950 * cullK then
				state = 2
			elseif magnitude > 450 * cullK then
				state = 1
			else
				state = 0
			end

			if flag and state > value.state then state = value.state end
			if dict[child.Name] then state = 0 end
			if state ~= value.state then value.pending = true end
			value.state = state
		end
	end
end

local keys = {}
local function work()
	table.clear(keys)
	for key, value in pairs(valuesByKey) do
		if value.pending then table.insert(keys, key) end
	end
	if #keys == 0 then return end
	table.sort(keys, function(a, b): boolean
		local v, v2 = dict[a.Name] or 99, dict[b.Name] or 99
		if v ~= v2 then return v < v2 end
		return valuesByKey[a].d < valuesByKey[b].d
	end)
	local startTime = os.clock()
	local sum = 0
	local flag2 = not flag

	for _, key in ipairs(keys) do
		local value = valuesByKey[key]
		local units = value.units
		if units then
			local flag3 = value.d < 260
			local v = if flag3 then 260 else 90
			local duration = if flag3 then 0.0035 else 0.0014

			for _, unit in ipairs(units) do
				if sum >= v or os.clock() - startTime > duration then
					break
				end
				local v2 = value.state == 2 or value.state == 1 and unit.detail
				if unit.hidden and not v2 then
					unit.hidden = false
					pcall(function() unit.inst.Parent = unit.parent end)
					sum += unit.n
				end
			end
		end
	end
	if sum > 0 then flag2 = false end

	if flag2 then
		for i = #keys, 1, -1 do
			if sum >= 120 then
				break
			end
			local key = keys[i]
			local value = valuesByKey[key]
			if value.state > 0 then
				local list = unitsOf(key, value)
				if list then
					for _, item in ipairs(list) do
						if sum >= 120 then
							break
						end
						local v = value.state == 2 or value.state == 1 and item.detail
						if v and not item.hidden and item.inst.Parent == item.parent then
							item.hidden = true
							item.inst.Parent = nil
							sum += item.n
						end
					end
				end
			end
		end
	end

	for _, key in ipairs(keys) do
		local value = valuesByKey[key]
		local flag3 = true
		if value.units then
			for _, unit in ipairs(value.units) do
				local hidden = value.state == 2 or value.state == 1 and unit.detail
				if unit.hidden ~= hidden and (not hidden or unit.inst.Parent == unit.parent or unit.hidden) then
					flag3 = false
					break
				end
			end
		elseif value.state > 0 then
			flag3 = false
		end
		if flag3 then value.pending = false end
	end
end

local elapsed = 0.25
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed >= 0.25 then
		elapsed = 0
		local success, result = pcall(decide)
		if not success then warn("[ZoneDetailCuller] " .. tostring(result)) end
	end
	local success, result = pcall(work)
	if not success then warn("[ZoneDetailCuller] " .. tostring(result)) end
end)