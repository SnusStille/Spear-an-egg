local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local valuesByKey = {}
local lastTime = -math.huge
local elapsed = 0

local function active(): boolean
	return LocalPlayer:GetAttribute("IsTraining") == true or os.clock() - lastTime < 4
end
LocalPlayer:GetAttributeChangedSignal("IsTraining"):Connect(function()
	if LocalPlayer:GetAttribute("IsTraining") ~= true then lastTime = os.clock() end
end)

local function myStation()
	for _, model in ipairs(CollectionService:GetTagged("TrainingStation")) do
		if
			model:IsA("Model")
			and model:GetAttribute("OwnerUserId") == LocalPlayer.UserId
			and model:IsDescendantOf(Workspace)
		then
			return model
		end
	end
	return nil
end

local function segHitsBox(position: Vector3, position2: Vector3, cframe: CFrame, vector3: Vector3): boolean
	local localPoint = cframe:PointToObjectSpace(position)
	local cframeLocalPoint = cframe:PointToObjectSpace(position2)
	local sum = vector3 / 2 + Vector3.new(0.6, 0.6, 0.6)
	local difference = cframeLocalPoint - localPoint
	local maxValue, minValue = 0, 1
	for _, key in ipairs({ "X", "Y", "Z" }) do
		local entry, entry2, entry3 = localPoint[key], difference[key], sum[key]
		if math.abs(entry2) < 1e-6 then
			if entry < -entry3 or entry > entry3 then return false end
		else
			local v, v2 = (-entry3 - entry) / entry2, (entry3 - entry) / entry2
			if v > v2 then v, v2 = v2, v end
			maxValue = math.max(maxValue, v)
			minValue = math.min(minValue, v2)
			if maxValue > minValue then return false end
		end
	end
	return true
end

local function isBig(model): boolean
	local v = model:GetAttribute("CS_Big2")
	if v == nil then
		local success, _, vector = pcall(model.GetBoundingBox, model)
		v = success and (vector.Y >= 10 or math.max(vector.X, vector.Z) >= 16)
		model:SetAttribute("CS_Big2", v)
	end
	return v == true
end

local valuesByKey2 = {}
local function partsBlock(instance, position: Vector3, positions): boolean
	local list = valuesByKey2[instance]
	if not list then
		list = {}
		for _, part in ipairs(instance:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 0.95 and part.Size.Magnitude > 1 then
				table.insert(list, part)
			end
		end
		valuesByKey2[instance] = list
	end
	for _, item in ipairs(list) do
		if item.Parent then
			for _, position2 in ipairs(positions) do
				if segHitsBox(position, position2, item.CFrame, item.Size * 0.6) then
					return true
				end
			end
		end
	end
	return false
end
local function candidates(flag: boolean?)
	local result = {}
	local placedPetsLocal = Workspace:FindFirstChild("PlacedPetsLocal")
	if placedPetsLocal then
		for _, model in ipairs(placedPetsLocal:GetChildren()) do
			if
				model:IsA("Model")
				and model:GetAttribute("LocalHidden") ~= true
				and model.Name ~= "PlacementPreview"
				and (not flag or isBig(model))
			then
				table.insert(result, model)
			end
		end
	end
	if flag then return result end
	local character = LocalPlayer.Character
	local carriedPet = character and character:FindFirstChild("CarriedPet")
	if carriedPet and carriedPet:IsA("Model") then table.insert(result, carriedPet) end
	return result
end

local function recFor(instance)
	local value = valuesByKey[instance]
	if value then return value end
	local parts = {}
	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then table.insert(parts, part) end
	end
	local v = { parts = parts, base = {}, set = {}, k = 0, want = 0 }
	valuesByKey[instance] = v
	return v
end

local function apply(_, data)
	for _, part in ipairs(data.parts) do
		if part.Parent then
			local entry = data.set[part]
			if entry == nil or math.abs(part.LocalTransparencyModifier - entry) > 0.001 then
				data.base[part] = part.LocalTransparencyModifier
			end

			local v = data.base[part] or 0
			local localTransparencyModifier = v + (math.max(v, 0.9) - v) * data.k
			part.LocalTransparencyModifier = localTransparencyModifier
			data.set[part] = localTransparencyModifier
		end
	end
end

local function release(key, value)
	for k, v in pairs(value.set) do
		if k.Parent and math.abs(k.LocalTransparencyModifier - v) < 0.001 then
			k.LocalTransparencyModifier = value.base[k] or 0
		end
	end
	valuesByKey[key] = nil
end

local object = setmetatable({}, { __mode = "k" })
local function scan(flag: boolean?)
	local currentCamera = Workspace.CurrentCamera
	local character = LocalPlayer.Character
	local head = character and character:FindFirstChild("Head")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not currentCamera or not humanoidRootPart then return end
	local position = currentCamera.CFrame.Position
	local positions = {
		humanoidRootPart.Position, if head then head.Position else humanoidRootPart.Position + Vector3.new(0, 1.5, 0),
		humanoidRootPart.Position - Vector3.new(0, 2.2, 0),
	}
	if LocalPlayer:GetAttribute("IsTraining") == true then
		local model = myStation()
		local targetFace = model and model:FindFirstChild("TargetFace")
		if targetFace then table.insert(positions, targetFace.Position) end
	end
	local set = {}
	for _, instance in ipairs(candidates(flag)) do
		set[instance] = true

		local result = object[instance]
		if not result or os.clock() - result.t > 2 then
			local success, boundingBox, v = pcall(instance.GetBoundingBox, instance)
			result = {
				t = os.clock() + math.random() * 0.5,
				r = if success then v.Magnitude else 0,
				ok = success,
				rel = if success then instance:GetPivot():ToObjectSpace(boundingBox) else CFrame.identity,
				size = if success then v else Vector3.zero,
			}
			object[instance] = result
		end
		local flag2 = false
		local cframe, size
		local pivot = instance:GetPivot()
		if result.ok and (pivot.Position - position).Magnitude < 90 + result.r * 1.6 then
			flag2 = true
			cframe = pivot * result.rel
			size = result.size
		end
		local result2 = false
		if flag2 and (cframe.Position - position).Magnitude < 90 + size.Magnitude then
			for _, position2 in ipairs(positions) do
				if segHitsBox(position, position2, cframe, size) then
					result2 = true
					break
				end
			end

			if result2 and flag then result2 = partsBlock(instance, position, positions) end
		end
		if result2 then
			recFor(instance).want = 1
		elseif valuesByKey[instance] then
			valuesByKey[instance].want = 0
		end
	end
	for k in pairs(valuesByKey2) do
		if not k.Parent then valuesByKey2[k] = nil end
	end
	for instance, value in pairs(valuesByKey) do
		if not instance.Parent or instance:GetAttribute("LocalHidden") == true then
			value.want = -1
		elseif not set[instance] then
			value.want = if flag then 0 else -1
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	local active2 = active()
	elapsed += dt
	if elapsed >= 0.1 then
		elapsed = 0

		scan(not active2)
	end
	for k, value in pairs(valuesByKey) do
		if value.want < 0 then
			release(k, value)
		else
			local want = value.want
			if value.k ~= want then
				value.k = if want > value.k then math.min(want, value.k + dt * 7) else math.max(want, value.k - dt * 7)
				apply(k, value)
			end
			if value.k <= 0 and want <= 0 then release(k, value) end
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	for k, value in pairs(valuesByKey) do
		release(k, value)
	end
end)