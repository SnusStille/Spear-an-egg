local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrainingConfig = require(Shared:WaitForChild("TrainingConfig"))
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local SpearAnimations = require(script.Parent:WaitForChild("ThrowModules"):WaitForChild("SpearAnimations"))
local success, result = pcall(function() return require(Shared:WaitForChild("MachineTierFx", 10)) end)
if not success then result = nil end

local autoTrain = TrainingConfig.AutoTrain or {}
local transparency = math.clamp(tonumber(autoTrain.Transparency) or 0.6, 0, 0.95)
local viewDistance = tonumber(autoTrain.ViewDistance) or 170
local label = tostring(autoTrain.Label or "AUTO TRAINING")

local FredokaOne = Enum.Font.FredokaOne

local AutoTrainHit = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AutoTrainHit")

local autoTrainProjections = Instance.new("Folder")
autoTrainProjections.Name = "AutoTrainProjections"
autoTrainProjections.Parent = Workspace

local nameSet = {
	HumanoidRootPart = true, Head = true, UpperTorso = true, LowerTorso = true,
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
	Torso = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
}
local classNames = {
	"LuaSourceContainer", "Sound", "ParticleEmitter", "Beam", "Trail", "Light", "Highlight", "BillboardGui",
	"ProximityPrompt", "ClickDetector", "ForceField", "Fire", "Smoke", "Sparkles", "Tool", "Explosion",
}

local v = { len = TrainingConfig.AnimLength, rel = TrainingConfig.ReleaseTime, regrab = TrainingConfig.RegrabTime }
local v2 = { len = 0.78, rel = 0.3, regrab = 0.52 }
local function clipSpeed(timing, interval: number?): number
	local clamped = math.max(0.1, tonumber(interval) or 1)
	local clamped2 = math.clamp(timing.len / clamped, 1, 3)
	if timing ~= v2 then return clamped2 end
	return clamped2 * (clamped < timing.len - 0.01 and 1.04 or 1.12)
end

local copies = {}

local function stationFor(userId: number)
	for _, model in ipairs(CollectionService:GetTagged("TrainingStation")) do
		if model:IsA("Model") and model:GetAttribute("OwnerUserId") == userId and model:IsDescendantOf(Workspace) then
			return model
		end
	end
	return nil
end

local function signature(player): string
	local character = player.Character
	return tostring(character) .. "|" .. tostring(character and character:GetAttribute("SpearId"))
end

local function setHeldVisible(p, heldVisible: boolean)
	local held = p.held
	if not held or not held.Parent then return end
	for _, descendant in ipairs(held:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.LocalTransparencyModifier = if heldVisible then 0 else 1
		end
	end
end

local function destroyCopy(userId: number)
	local copy = copies[userId]
	if not copy then return end
	copies[userId] = nil
	copy.alive = false
	pcall(function()
		if copy.track then copy.track:Stop(0) end
		if copy.stance then copy.stance:Stop(0) end
	end)
	copy.model:Destroy()
end

local function standCF(station, humanoid, humanoidRootPart): CFrame?
	local throwSpot = station:FindFirstChild("ThrowSpot")
	local targetFace = station:FindFirstChild("TargetFace")
	if not throwSpot then return nil end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { autoTrainProjections }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	local effects = Workspace:FindFirstChild("Effects")
	if effects then table.insert(filterDescendantsInstances, effects) end
	local trainZone = station:FindFirstChild("TrainZone")
	if trainZone then table.insert(filterDescendantsInstances, trainZone) end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(
		throwSpot.Position + Vector3.new(0, 6, 0),
		Vector3.new(0, -20, 0),
		raycastParams
	)
	local y = if raycastResult then raycastResult.Position.Y else throwSpot.Position.Y + throwSpot.Size.Y / 2
	local vector3 = Vector3.new(
		throwSpot.Position.X,
		y + humanoid.HipHeight + humanoidRootPart.Size.Y / 2,
		throwSpot.Position.Z
	)
	local vector3_2
	if targetFace then
		vector3_2 = Vector3.new(targetFace.Position.X - vector3.X, 0, targetFace.Position.Z - vector3.Z)
	else
		vector3_2 = Vector3.zero
	end
	return if vector3_2.Magnitude > 0.1 then CFrame.lookAt(vector3, vector3 + vector3_2.Unit) else CFrame.new(vector3)
end

local function makeTag(adornee)
	local autoTrainTag = Instance.new("BillboardGui")
	autoTrainTag.Name = "AutoTrainTag"
	autoTrainTag.Size = UDim2.fromOffset(104, 20)
	autoTrainTag.StudsOffsetWorldSpace = Vector3.new(0, adornee.Size.Y / 2 + 1.2, 0)
	autoTrainTag.MaxDistance = 75
	autoTrainTag.LightInfluence = 0
	autoTrainTag.ResetOnSpawn = false
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(18, 30, 52)
	frame.BackgroundTransparency = 0.3
	frame.BorderSizePixel = 0
	frame.Parent = autoTrainTag
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(120, 215, 255)
	uiStroke.Transparency = 0.45
	uiStroke.Thickness = 1.5
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, -12, 1, -4)
	textLabel.Position = UDim2.fromOffset(6, 2)
	textLabel.Font = FredokaOne
	textLabel.Text = label
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.fromRGB(225, 246, 255)
	textLabel.Parent = frame
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 12
	uiTextSizeConstraint.Parent = textLabel
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = Color3.fromRGB(10, 20, 40)
	uiStroke2.Thickness = 1.2
	uiStroke2.Parent = textLabel
	autoTrainTag.Adornee = adornee
	autoTrainTag.Parent = adornee
end

local function buildCopy(player, station)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or not humanoidRootPart then return nil end
	local archivable = character.Archivable
	character.Archivable = true
	local success, result = pcall(function() return character:Clone() end)
	character.Archivable = archivable
	if not success or not result then return nil end

	result.Name = "AutoTrain_" .. player.UserId

	for _, child in ipairs(result:GetChildren()) do
		if
			child:IsA("Model") and child.Name ~= "EquippedSpear"
			or child:IsA("BasePart") and not nameSet[child.Name]
		then
			child:Destroy()
		end
	end

	for _, descendant in ipairs(result:GetDescendants()) do
		for _, className in ipairs(classNames) do
			if descendant:IsA(className) then
				descendant:Destroy()
				break
			end
		end
	end

	local humanoid2 = result:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart2 = result:FindFirstChild("HumanoidRootPart")
	local head = result:FindFirstChild("Head")
	if not humanoid2 or not humanoidRootPart2 or not head then
		result:Destroy()
		return nil
	end
	humanoid2.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid2.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid2.BreakJointsOnDeath = false
	humanoid2.RequiresNeck = false
	pcall(function() humanoid2.EvaluateStateMachine = false end)
	if not humanoid2:FindFirstChildOfClass("Animator") then
		Instance.new("Animator").Parent = humanoid2
	end
	local remaining = 1 - transparency
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
			descendant.CastShadow = false
			descendant.Anchored = descendant == humanoidRootPart2
			descendant.Transparency = 1 - (1 - descendant.Transparency) * remaining
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Transparency = 1 - (1 - descendant.Transparency) * remaining
		end
	end

	local equippedSpear = result:FindFirstChild("EquippedSpear")
	local rightHand = result:FindFirstChild("RightHand")
	local spearGrip = rightHand and rightHand:FindFirstChild("SpearGrip")
	if spearGrip and spearGrip:IsA("Motor6D") and rightHand then
		spearGrip.Part0 = rightHand
		spearGrip.C0 = ThrowConfig.HandOffset
	end
	local cframe = standCF(station, humanoid2, humanoidRootPart2)
	if not cframe then
		result:Destroy()
		return nil
	end
	result:PivotTo(cframe)

	local projectionEdge = Instance.new("Highlight")
	projectionEdge.Name = "ProjectionEdge"
	projectionEdge.FillTransparency = 1
	projectionEdge.OutlineColor = Color3.fromRGB(140, 220, 255)
	projectionEdge.OutlineTransparency = 0.62
	projectionEdge.DepthMode = Enum.HighlightDepthMode.Occluded
	projectionEdge.Parent = result
	makeTag(head)
	result.Parent = autoTrainProjections
	local track
	local timing = v
	if SpearAnimations.IdOf("SpearTrainV2") then
		track = SpearAnimations.LoadOne(humanoid2, "SpearTrainV2", Enum.AnimationPriority.Action2, false)
		if track then timing = v2 end
	end
	track = track or SpearAnimations.LoadOne(humanoid2, "SpearTrain", Enum.AnimationPriority.Action2, false)
	local stance = SpearAnimations.LoadOne(humanoid2, "SpearReady", Enum.AnimationPriority.Action, true)
	if stance then stance:Play(0.2, 1, 1) end

	local solid = {}
	for _, childName in ipairs({ "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso", "Head" }) do
		local part = result:FindFirstChild(childName)
		if part and part:IsA("BasePart") then table.insert(solid, part) end
	end
	return {
		userId = player.UserId, model = result, hum = humanoid2, station = station, held = equippedSpear, track = track, stance = stance,
		timing = timing, sig = signature(player), alive = true, inFlight = 0, solid = solid,
	}
end
local function popup(copy, power: number)
	local head = copy.model:FindFirstChild("Head")
	local currentCamera = Workspace.CurrentCamera
	if not head or not currentCamera or (currentCamera.CFrame.Position - head.Position).Magnitude > 90 then
		return
	end
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.fromOffset(110, 26)
	billboardGui.StudsOffsetWorldSpace = Vector3.new(0.9, head.Size.Y / 2 + 2.3, 0)
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = 90
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Font = FredokaOne
	textLabel.TextScaled = true
	textLabel.Text = "+" .. NumberFormat.Abbreviate(power)
	textLabel.TextColor3 = Color3.fromRGB(170, 235, 255)
	textLabel.Parent = billboardGui
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 18
	uiTextSizeConstraint.Parent = textLabel
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(10, 25, 45)
	uiStroke.Thickness = 1.4
	uiStroke.Parent = textLabel
	billboardGui.Adornee = head
	billboardGui.Parent = head
	local tweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(billboardGui, tweenInfo, {
		StudsOffsetWorldSpace = billboardGui.StudsOffsetWorldSpace + Vector3.new(0, 1.3, 0),
	}):Play()
	TweenService:Create(textLabel, tweenInfo, { TextTransparency = 1 }):Play()
	TweenService:Create(uiStroke, tweenInfo, { Transparency = 1 }):Play()
	task.delay(0.8, function() billboardGui:Destroy() end)
end

local function launch(copy, p: number, seq: number)
	local held = copy.held
	local station = copy.station
	local spearHandle = held and held:FindFirstChild("SpearHandle")
	local targetFace = station:FindFirstChild("TargetFace")
	local aimPoint = targetFace and targetFace:FindFirstChild("AimPoint")
	if not (held and spearHandle and targetFace and aimPoint and copy.alive) then return end
	if copy.inFlight >= 2 then return end
	local autoTrainSpear = held:Clone()
	for _, part in ipairs(autoTrainSpear:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.LocalTransparencyModifier = 0
		end
	end
	autoTrainSpear.Name = "AutoTrainSpear"
	autoTrainSpear.Parent = copy.model
	setHeldVisible(copy, false)
	copy.inFlight += 1
	local tipOffset = held:GetAttribute("TipOffset") or 2.06
	local cframe = spearHandle.CFrame
	local vector3 = Vector3.new(math.sin(seq * 2.3) * 0.45, math.cos(seq * 1.7) * 0.4, 0)
	local position = aimPoint.WorldPosition + targetFace.CFrame:VectorToWorldSpace(Vector3.new(0, vector3.Y, vector3.X))
	local direction = (position - cframe.Position).Unit
	local position2 = position + direction * 0.4
	local position3 = position2 - direction * tipOffset
	local ratio = TrainingConfig.FlightTime / p
	local difference = cframe - cframe.Position
	local startTime = os.clock()
	local renderSteppedConnection
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not autoTrainSpear.Parent or not copy.alive then
			renderSteppedConnection:Disconnect()
			copy.inFlight -= 1
			return
		end
		local alpha = math.clamp((os.clock() - startTime) / ratio, 0, 1)
		local position = cframe.Position:Lerp(position3, alpha) + Vector3.new(0, alpha * 4.4 * (1 - alpha), 0)
		local sum = position3 - cframe.Position + Vector3.new(0, (1 - alpha * 2) * 4.4, 0)
		autoTrainSpear:PivotTo(
			CFrame.new(position) * difference:Lerp(CFrame.lookAt(Vector3.zero, sum.Unit), math.min(1, alpha * 4))
		)
		if alpha >= 1 then
			renderSteppedConnection:Disconnect()
			copy.inFlight -= 1
			autoTrainSpear:PivotTo(CFrame.lookAt(position3, position3 + direction))
			local currentCamera = Workspace.CurrentCamera
			if result and currentCamera and (currentCamera.CFrame.Position - position2).Magnitude < 70 then
				pcall(result.Hit, station, position2, direction, 0.55)
			end
			task.delay(0.12, function()
				if not autoTrainSpear.Parent then return end
				local parts = {}
				for _, part in ipairs(autoTrainSpear:GetDescendants()) do
					if part:IsA("BasePart") then table.insert(parts, part) end
				end
				local tweenInfo = TweenInfo.new(0.18)
				for _, instance in ipairs(parts) do
					TweenService:Create(instance, tweenInfo, { LocalTransparencyModifier = 1 }):Play()
				end
				task.delay(0.2, function() autoTrainSpear:Destroy() end)
			end)
		end
	end)
end

local function onHit(player)
	local copy = copies[tonumber(player.UserId) or 0]
	if not copy or not copy.alive then return end
	local timing = copy.timing
	local clipSpeed2 = clipSpeed(timing, player.Interval)
	if copy.stance and not copy.stance.IsPlaying then copy.stance:Play(0.2, 1, 1) end
	if copy.track then copy.track:Play(0.06, 1, clipSpeed2) end
	local seq = tonumber(player.Seq) or 0
	task.delay(timing.rel / clipSpeed2, function()
		if copy.alive then launch(copy, clipSpeed2, seq) end
	end)
	task.delay(timing.regrab / clipSpeed2, function()
		if copy.alive then setHeldVisible(copy, true) end
	end)
	if copy.userId == LocalPlayer.UserId and type(player.Power) == "number" and player.Power > 0 then
		task.delay((timing.rel + TrainingConfig.FlightTime) / clipSpeed2, function()
			if copy.alive then popup(copy, player.Power) end
		end)
	end
end
AutoTrainHit.OnClientEvent:Connect(function(state)
	if type(state) ~= "table" then return end
	local copy = copies[tonumber(state.UserId) or 0]
	local currentCamera = Workspace.CurrentCamera
	if
		not state.Second
		or not copy
		or not currentCamera
		or LocalPlayer:GetAttribute("PerformanceMode") == true
		or (copy.station:GetPivot().Position - currentCamera.CFrame.Position).Magnitude > 60
	then
		if state.Second then state.Power = (tonumber(state.Power) or 0) + state.Second end
		onHit(state)
		return
	end

	local interval = math.max(0.1, (tonumber(state.Interval) or 0.5) / 2)
	local clone = table.clone(state)
	local clone2 = table.clone(state)
	clone.Interval = interval
	clone2.Interval = interval
	clone.Half = 1
	clone2.Half = 2
	clone.Seq, clone2.Power = (tonumber(state.Seq) or 2) - 1, state.Second
	onHit(clone)
	task.delay(interval, onHit, clone2)
end)

local function wanted()
	local result = {}
	local currentCamera = Workspace.CurrentCamera
	local position = if currentCamera then currentCamera.CFrame.Position else Vector3.zero
	local performanceMode = LocalPlayer:GetAttribute("PerformanceMode") == true
	local list = {}
	for _, owner in ipairs(Players:GetPlayers()) do
		if owner:GetAttribute("AutoTrainActive") == true and (owner == LocalPlayer or not performanceMode) then
			local station = stationFor(owner.UserId)
			if station then
				local distance = (station:GetPivot().Position - position).Magnitude
				if distance <= viewDistance or owner == LocalPlayer then
					table.insert(list, {
						owner = owner,
						station = station,
						dist = if owner == LocalPlayer then -1 else distance,
					})
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	for i, item in ipairs(list) do
		if i > 6 then
			break
		end
		result[item.owner.UserId] = item
	end
	return result
end

local function refresh()
	local result = wanted()
	for userId, copy in pairs(copies) do
		local entry = result[userId]
		local player = Players:GetPlayerByUserId(userId)
		if
			not entry
			or not player
			or entry.station ~= copy.station
			or player.Character and signature(player) ~= copy.sig and copy.inFlight == 0
		then
			destroyCopy(userId)
		end
	end
	for k, v in pairs(result) do
		if not copies[k] then
			local copy = buildCopy(v.owner, v.station)
			if copy then copies[k] = copy end
		end
	end
end

local function watch(player)
	player:GetAttributeChangedSignal("AutoTrainActive"):Connect(function()
		if player:GetAttribute("AutoTrainActive") ~= true then
			destroyCopy(player.UserId)
		else
			task.defer(refresh)
		end
	end)
end
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(player)
	destroyCopy(player.UserId)
end)

RunService.Stepped:Connect(function()
	for _, copy in pairs(copies) do
		for _, part in ipairs(copy.solid) do
			if part.CanCollide then part.CanCollide = false end
		end
	end
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.5 then return end
	elapsed = 0
	refresh()
end)