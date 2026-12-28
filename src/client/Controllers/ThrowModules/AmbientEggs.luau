local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local HuntEncounterConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HuntEncounterConfig"))

local AmbientEggs = {}
local valuesByKey = {}
local done = false

local function hash(fullName: string)
	local v = 5381
	for i = 1, #fullName do
		v = (v * 33 + string.byte(fullName, i)) % 2147483647
	end
	return v
end

local function add(model)
	if not model:IsA("Model") or valuesByKey[model] or model:GetAttribute("Role") ~= "Ambient" then
		return
	end

	local pivot = model:GetPivot()
	local parts = {}
	local rel = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			table.insert(rel, pivot:ToObjectSpace(part.CFrame))
		end
	end
	if #parts == 0 then return end
	local float = HuntEncounterConfig.Float
	local random = Random.new(hash(model:GetFullName()))
	local scale = tonumber(model:GetAttribute("Scale")) or 1
	local _, size = model:GetBoundingBox()
	valuesByKey[model] = {
		model = model, biome = tostring(model:GetAttribute("Biome") or ""), base = pivot, parts = parts, rel = rel,
		phase = random:NextNumber(0, 2 * math.pi), period = random:NextNumber(float.BobPeriod[1], float.BobPeriod[2]),
		amp = float.BobAmp * math.clamp(scale, 0.7, 1.4), sway = math.rad(float.Sway) * random:NextNumber(0.6, 1),
		spin = math.rad(float.Spin) * random:NextNumber(0.5, 1), claimed = false, moved = false,
		radius = size.Magnitude / 2,
	}
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then valuesByKey[model] = nil end
	end)
end

local function pose(data, now: number)
	local angle = 2 * math.pi / data.period * now + data.phase
	local y = data.amp * (math.sin(angle) + math.sin(2.3 * angle + 1.1) * 0.18)
	local rx = data.sway * math.sin(angle * 0.71 + 0.6)
	local rz = data.sway * 0.8 * math.sin(angle * 0.53 + 2.1)
	local ry = data.spin * math.sin(angle * 0.37 + 0.3)
	return data.base * CFrame.new(0, y, 0) * CFrame.Angles(rx, ry, rz)
end

local partsByIndex = {}
local cframes = {}
local function step()
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	local now = os.clock()
	local position = currentCamera.CFrame.Position
	local lookVector = currentCamera.CFrame.LookVector
	local showDistance = HuntEncounterConfig.Ambient.ShowDistance

	local viewportSize = currentCamera.ViewportSize
	local product = math.tan(math.rad(currentCamera.FieldOfView) / 2)
		* math.sqrt(1 + (viewportSize.X / math.max(1, viewportSize.Y)) ^ 2)
	local cos = math.cos(math.min(1.5393804002589986, math.atan(product) + 0.15))
	local index = 0
	for _, value in pairs(valuesByKey) do
		if not value.claimed then
			local offset = value.base.Position - position
			local magnitude = offset.Magnitude
			local flag = magnitude < showDistance + value.radius
				and (
					magnitude < value.radius * 2
					or offset:Dot(lookVector) / magnitude > cos - value.radius / math.max(1, magnitude)
				)
			if flag and now >= (value.nx or 0) then
				value.nx = now + (magnitude > 48 and 1 / 31 or 1 / 75)
				local pose2 = pose(value, now)
				for i, part in ipairs(value.parts) do
					index += 1
					partsByIndex[index] = part
					cframes[index] = pose2 * value.rel[i]
				end
				value.moved = true
			end
		end
	end
	if index > 0 then
		for i = #partsByIndex, index + 1, -1 do
			partsByIndex[i] = nil
			cframes[i] = nil
		end
		Workspace:BulkMoveTo(partsByIndex, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function AmbientEggs.Start()
	if done then return end
	done = true
	local zones = Workspace:WaitForChild("Zones", 30)
	if not zones then return end
	for _, model in ipairs(zones:GetDescendants()) do
		if model:IsA("Model") and model.Parent and model.Parent.Name == "DecorEggs" then
			add(model)
		end
	end

	zones.DescendantAdded:Connect(function(model)
		if model:IsA("Model") and model.Parent and model.Parent.Name == "DecorEggs" then
			task.defer(add, model)
		end
	end)
	if RunService:IsStudio() then
		local sum = 0
		local count = 0
		local maxElapsed = 0
		local lastTime = os.clock()
		local Players = game:GetService("Players")
		local localPlayer = Players.LocalPlayer
		RunService.Heartbeat:Connect(function()
			local startTime = os.clock()
			step()
			local elapsed = os.clock() - startTime
			sum += elapsed
			count += 1
			maxElapsed = math.max(maxElapsed, elapsed)
			if startTime - lastTime > 1 then
				local count2 = 0
				for _, _ in pairs(valuesByKey) do
					count2 += 1
				end
				localPlayer:SetAttribute(
					"ProfAmbient",
					string.format(
						"avg %.3f ms peak %.3f ms | eggs %d | moved last frame %d parts",
						sum / count * 1000,
						maxElapsed * 1000,
						count2,
						#partsByIndex
					)
				)
				sum = 0
				count = 0
				maxElapsed = 0
				lastTime = startTime
			end
		end)

		return
	end

	RunService.Heartbeat:Connect(step)
end

function AmbientEggs.Eggs(biome: string)
	local result = {}
	local now = os.clock()
	for model, value in pairs(valuesByKey) do
		if value.biome == biome and model.Parent then
			table.insert(result, {
				model = model,
				cframe = if value.claimed then model:GetPivot() else pose(value, now),
				base = value.base,
				parts = value.parts,
			})
		end
	end
	table.sort(result, function(a, b) return a.model.Name < b.model.Name end)
	return result
end

function AmbientEggs.Claim(key, owner)
	local value = valuesByKey[key]
	if value then
		value.claimed = true
		value.owner = owner or true
	end
end
function AmbientEggs.Release(key)
	local value = valuesByKey[key]
	if value then
		value.claimed = false
		value.owner = nil
	end
end

function AmbientEggs.Owner(key)
	local value = valuesByKey[key]
	return value and value.owner or nil
end

return AmbientEggs