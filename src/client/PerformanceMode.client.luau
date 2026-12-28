local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer
local GraphicsTier = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GraphicsTier"))

local setting
local count = 0
local connections = {}
local childSet = {}
local GlobalShadows

local children = {}
local function refreshRoots()
	table.clear(children)
	for _, childName in ipairs({ "Map", "Zones", "HarborLights", "TreeLights", "WinterWallPins" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(children, child) end
	end
end
local function isDecor(instance): boolean
	for _, ancestor in ipairs(children) do
		if instance:IsDescendantOf(ancestor) then return true end
	end
	return false
end

local function apply(instance)
	local currentSetting = setting
	if not currentSetting then return end
	if instance:IsA("ParticleEmitter") then
		if instance:GetAttribute("PM_Orig") ~= nil then return end
		if not currentSetting.sceneryParticles and isDecor(instance) then
			instance:SetAttribute("PM_Orig", instance.Rate)
			instance:SetAttribute("PM_Set", instance.Rate)
			if instance.Enabled then
				instance:SetAttribute("PM_En", true)
				instance.Enabled = false
			end
			return
		end
		if currentSetting.particles < 1 then
			local rate = instance.Rate
			local rate2 = rate * currentSetting.particles
			instance:SetAttribute("PM_Orig", rate)
			instance:SetAttribute("PM_Set", rate2)
			instance.Rate = rate2
		end
	elseif instance:IsA("PointLight") or instance:IsA("SpotLight") or instance:IsA("SurfaceLight") then
		if not currentSetting.decorLights and instance.Enabled and isDecor(instance) then
			instance:SetAttribute("PM_En", true)
			instance.Enabled = false
		end
	elseif
		(instance:IsA("Beam") or instance:IsA("Trail"))
		and not currentSetting.decorBeams
		and instance.Enabled
		and isDecor(instance)
	then
		instance:SetAttribute("PM_En", true)
		instance.Enabled = false
	end
end
local function undo(emitter)
	if emitter:IsA("ParticleEmitter") then
		local PM_Orig = emitter:GetAttribute("PM_Orig")
		local PM_Set = emitter:GetAttribute("PM_Set")
		if type(PM_Orig) == "number" then
			if type(PM_Set) == "number" and math.abs(emitter.Rate - PM_Set) < 0.001 then
				emitter.Rate = PM_Orig
			end
			emitter:SetAttribute("PM_Orig", nil)
			emitter:SetAttribute("PM_Set", nil)
		end
	end
	if emitter:GetAttribute("PM_En") ~= nil then
		pcall(function() emitter.Enabled = true end)
		emitter:SetAttribute("PM_En", nil)
	end
end
local function sweep(callback, count2: number)
	local descendants = Workspace:GetDescendants()
	for i, descendant in ipairs(descendants) do
		if count ~= count2 then return end
		if
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Light")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
		then
			callback(descendant)
		end
		if i % 2500 == 0 then task.wait() end
	end
end

local function post(child)
	local currentSetting = setting
	if not currentSetting then return end
	local v = child:IsA("BloomEffect") and not currentSetting.bloom
		or child:IsA("SunRaysEffect") and not currentSetting.sunRays
		or child:IsA("DepthOfFieldEffect") and not currentSetting.dof
		or child:IsA("BlurEffect") and not currentSetting.blur
	if v and child.Enabled then
		child.Enabled = false
		childSet[child] = true
	end
end

local childAddedConnection
local function hookCamera()
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then return end
	for _, child in ipairs(currentCamera:GetChildren()) do
		post(child)
	end
	childAddedConnection = currentCamera.ChildAdded:Connect(post)
end

local function clearAll()
	count += 1
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
	if GlobalShadows ~= nil and Lighting.GlobalShadows == false then
		Lighting.GlobalShadows = GlobalShadows
	end
	GlobalShadows = nil
	for k in pairs(childSet) do
		if k.Parent and k.Enabled == false then k.Enabled = true end
	end
	table.clear(childSet)
	setting = nil
end

local function enable(key: string)
	clearAll()
	local thisCount = count
	if key == "full" then
		task.spawn(sweep, undo, thisCount)
		return
	end
	setting = GraphicsTier.Settings[key]
	refreshRoots()
	if not setting.shadows then
		GlobalShadows = Lighting.GlobalShadows
		Lighting.GlobalShadows = false
	end
	for _, child in ipairs(Lighting:GetChildren()) do
		post(child)
	end
	table.insert(connections, Lighting.ChildAdded:Connect(post))
	hookCamera()
	table.insert(connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCamera))
	task.spawn(function()
		sweep(undo, thisCount)
		sweep(apply, thisCount)
	end)
	table.insert(connections, Workspace.DescendantAdded:Connect(function(descendant)
		if
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Light")
			or descendant:IsA("Beam")
			or descendant:IsA("Trail")
		then
			task.defer(apply, descendant)
		end
	end))

	if not setting.shadows then
		task.spawn(function()
			while count == thisCount do
				if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
				task.wait(2)
			end
		end)
	end
end

local function syncLamp(instance)
	if instance:IsA("PointLight") or instance:IsA("BillboardGui") then
		instance.Enabled = GraphicsTier.Tier() ~= "perf"
	end
end
CollectionService:GetInstanceAddedSignal("HarborLamp"):Connect(syncLamp)
local function sync(p: string?)
	enable(p or GraphicsTier.Tier())
	for _, harborLamp in CollectionService:GetTagged("HarborLamp") do
		syncLamp(harborLamp)
	end
end
GraphicsTier.Changed:Connect(sync)
sync()

task.spawn(function()
	local flag = false
	local function tidy(instance)
		local success, result = pcall(function() return instance:GetPlayingAnimationTracks() end)
		if not success or #result <= 24 then return end
		local counts = {}
		local foundAnimationId = ""
		local count = 0
		local byAnimationId = {}
		for _, v in result do
			local animationId = if v.Animation then v.Animation.AnimationId else "?"
			counts[animationId] = (counts[animationId] or 0) + 1
			if count < counts[animationId] then
				foundAnimationId = animationId
				count = counts[animationId]
			end
			local entry = byAnimationId[animationId]
			if not entry or v.WeightTarget + v.WeightCurrent >= entry.WeightTarget + entry.WeightCurrent then
				byAnimationId[animationId] = v
			end
		end
		if count < 4 then return end
		for _, instance2 in result do
			local animationId = if instance2.Animation then instance2.Animation.AnimationId else "?"
			if
				byAnimationId[animationId] ~= instance2
				and instance2.WeightTarget < 0.05
				and instance2.WeightCurrent < 0.05
			then
				pcall(function()
					instance2:Stop(0)
					instance2:Destroy()
				end)
			end
		end
		if not flag and #result > 40 then
			flag = true
			warn("[Tracks]", #result, "clips on", instance:GetFullName(), "mostly", foundAnimationId, count)
		end
	end
	local count = 0
	while task.wait(6) do
		count += 1
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator then tidy(animator) end
		if count % 5 == 0 then
			for i, instance in workspace:QueryDescendants("Animator") do
				if i % 12 == 0 then task.wait() end
				if instance ~= animator and instance.Parent then tidy(instance) end
			end
		end
	end
end)

task.spawn(function()
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local isStudio = RunService:IsStudio()
	while LocalPlayer:GetAttribute("DataLoaded") ~= true do
		task.wait(0.5)
	end
	local function phone()
		return isStudio and LocalPlayer:GetAttribute("PerfTestMobile") == true or GraphicsTier.IsMobileDevice()
	end
	local function decided(): boolean
		return LocalPlayer:GetAttribute("PerfSet") == true or LocalPlayer:GetAttribute("PerformanceMode") == true
	end
	local perfAuto = LocalPlayer:GetAttribute("PerfAuto")
	if not decided() and type(perfAuto) == "string" and perfAuto:find(phone() and "M" or "D", 1, true) then
		LocalPlayer:SetAttribute("PerformanceMode", true)
		return
	elseif decided() then
		return
	end
	local flag = true
	local flag2 = false
	local connections = {}
	table.insert(connections, UserInputService.WindowFocusReleased:Connect(function() flag = false end))
	table.insert(connections, UserInputService.WindowFocused:Connect(function() flag = true end))
	table.insert(
		connections,
		LocalPlayer.OnTeleport:Connect(function(teleportState)
			flag2 = teleportState ~= Enum.TeleportState.Failed
		end)
	)
	local count = 0
	table.insert(connections, RunService.RenderStepped:Connect(function() count += 1 end))
	local ContentProvider = game:GetService("ContentProvider")
	local startTime = os.clock()
	local v = startTime + (isStudio and LocalPlayer:GetAttribute("PerfTestFps") ~= nil and 4 or 25)
	table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
		v = math.max(v, os.clock() + 5)
	end))
	local function busy(): boolean
		if flag2 or not flag or not LocalPlayer.Character then return true end
		if
			LocalPlayer:GetAttribute("IsThrowing") == true
			or LocalPlayer:GetAttribute("InThrowCinematic") == true
			or LocalPlayer:GetAttribute("InRealmShow") == true
		then
			return true
		end
		local throwMode = LocalPlayer:GetAttribute("ThrowMode")
		if throwMode ~= nil and throwMode ~= "idle" then return true end
		for _, attributeName in { "InEncounter", "EncounterFirst", "CrossingArrival", "OwnerShowUp", "InSighting" } do
			local attribute = LocalPlayer:GetAttribute(attributeName)
			if attribute ~= nil and attribute ~= false then return true end
		end
		return os.clock() - startTime < 90 and ContentProvider.RequestQueueSize > 60
	end
	local list = {}

	while true do
		local startTime2 = os.clock()
		count = 0
		task.wait(1)
		if decided() then
			break
		end
		local now = os.clock()
		local v2 = count / math.max(now - startTime2, 0.001)
		if isStudio then
			local perfTestFps = LocalPlayer:GetAttribute("PerfTestFps")
			if type(perfTestFps) == "number" then v2 = perfTestFps end
		end
		if busy() then
			v = math.max(v, now + 2.5)
		elseif not (startTime2 < v) then
			table.insert(list, { f = v2, at = now })
			while #list > 12 or list[1] and now - list[1].at > 75 do
				table.remove(list, 1)
			end
			if not (#list < 12) then
				local v3 = if phone() then 27 else 29.5
				local sum, count2 = 0, 0
				for _, item in list do
					sum += item.f
					if v3 > item.f then count2 += 1 end
				end
				if not (count2 < 10 or v3 <= sum / #list) then
					LocalPlayer:SetAttribute("PerformanceMode", true)
					local remotes = ReplicatedStorage:FindFirstChild("Remotes")
					local setSetting = remotes and remotes:FindFirstChild("SetSetting")
					if setSetting and setSetting:IsA("RemoteEvent") then
						setSetting:FireServer("PerfAuto", if phone() then 0.5 else 1)
					end
					task.spawn(function()
						local success, result = pcall(function()
							return require(ReplicatedStorage.Shared.NotificationQueue)
						end)
						local endTime = os.clock() + 900
						while success and os.clock() < endTime and not result.Free({
							ignoreTutorial = true,
							allowTraining = true,
						}) do
							task.wait(0.5)
						end
						if LocalPlayer:GetAttribute("PerformanceMode") ~= true then return end
						local NoticeBanner = require(ReplicatedStorage.Shared:WaitForChild("NoticeBanner"))
						NoticeBanner.Show(
							"Low performance detected!",
							"Performance Mode has been enabled to improve your FPS.\nYou can disable it in Settings.",
							"info",
							7
						)
					end)

					break
				end
			end
		end
	end

	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
end)