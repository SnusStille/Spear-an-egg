local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local HuntQuiet = {}

function HuntQuiet.On()
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local valuesByKey = {}
	local displayDistanceTypes = {}
	local connections = {}
	local flag = false
	local function gui(instance)
		if
			valuesByKey[instance]
			or not instance:FindFirstChildWhichIsA("TextLabel", true)
				and not instance:FindFirstChildWhichIsA("TextButton", true)
		then
			return
		end
		local v = { on = instance.Enabled }
		valuesByKey[instance] = v
		instance.Enabled = false

		table.insert(connections, instance:GetPropertyChangedSignal("Enabled"):Connect(function()
			if not flag and instance.Enabled then
				v.on = true
				instance.Enabled = false
			end
		end))
	end
	local function name(descendant)
		if displayDistanceTypes[descendant] then return end
		displayDistanceTypes[descendant] = descendant.DisplayDistanceType
		descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local function scan(instance)
		if
			flag
			or instance.Name == "Effects"
			or instance.Name == "Zones"
			or instance:IsA("Terrain")
			or instance:IsA("Camera")
		then
			return
		end
		if instance:IsA("BillboardGui") then gui(instance) end
		for _, descendant in ipairs(instance:GetDescendants()) do
			if descendant:IsA("BillboardGui") then
				gui(descendant)
			elseif descendant:IsA("Humanoid") then
				name(descendant)
			end
		end
	end
	for _, billboardGui in ipairs(playerGui:GetChildren()) do
		if billboardGui:IsA("BillboardGui") then gui(billboardGui) end
	end
	local children = {}

	for _, child in ipairs(Workspace:GetChildren()) do
		if child.Name == "Map" or child.Name == "PetPlots" then
			for _, child2 in ipairs(child:GetChildren()) do
				if child2:IsA("Folder") or child2:IsA("Model") then
					for _, child3 in ipairs(child2:GetChildren()) do
						table.insert(children, child3)
					end
					if child2:IsA("BillboardGui") then gui(child2) end
				else
					table.insert(children, child2)
				end
			end
		else
			table.insert(children, child)
		end
	end
	table.sort(
		children,
		function(a, b)
			return (if a.Name == "PlotOwnerDisplays" then 0 else 1) < (if b.Name == "PlotOwnerDisplays" then 0 else 1)
		end
	)
	task.spawn(function()
		local lastTime = os.clock()
		for _, child in ipairs(children) do
			scan(child)
			if os.clock() - lastTime > 0.002 then
				task.wait()
				lastTime = os.clock()
			end
		end
	end)

	table.insert(connections, Workspace.ChildAdded:Connect(function(child)
		task.delay(0.25, function()
			if child.Parent then scan(child) end
		end)
	end))
	table.insert(connections, playerGui.ChildAdded:Connect(function(billboardGui)
		if billboardGui:IsA("BillboardGui") then
			task.delay(0.1, function()
				if billboardGui.Parent and not flag then gui(billboardGui) end
			end)
		end
	end))
	local plotOwnerDisplays = Workspace:FindFirstChild("PlotOwnerDisplays")
	if plotOwnerDisplays then
		table.insert(connections, plotOwnerDisplays.DescendantAdded:Connect(function(billboardGui)
			if billboardGui:IsA("BillboardGui") then
				task.defer(function()
					if billboardGui.Parent and not flag then gui(billboardGui) end
				end)
			end
		end))
	end
	local fn = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PromptHold")).On()
	return function()
		if flag then return end
		flag = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		for k, value in pairs(valuesByKey) do
			if value.on then k.Enabled = true end
		end
		for k, displayDistanceType in pairs(displayDistanceTypes) do
			k.DisplayDistanceType = displayDistanceType
		end
		fn()
	end
end
return HuntQuiet