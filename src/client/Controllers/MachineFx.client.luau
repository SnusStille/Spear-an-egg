local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local MachineTierFx = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MachineTierFx"))

local attributeNames = { "FxSpin", "FxBob", "FxPulse", "FxRainbow", "FxFlicker" }

local statesByInst = {}

local function hasFx(inst): boolean
	for _, attributeName in ipairs(attributeNames) do
		if inst:GetAttribute(attributeName) ~= nil then return true end
	end
	return false
end

local function add(inst)
	if statesByInst[inst] or not hasFx(inst) then return end
	if not inst:IsA("Model") and not inst:IsA("BasePart") and not inst:IsA("Light") then return end
	local state = {
		inst = inst, isModel = inst:IsA("Model"), base = CFrame.identity, parts = nil, offsets = nil,
		spin = tonumber(inst:GetAttribute("FxSpin")) or 0,
		axis = inst:GetAttribute("FxAxis") or Vector3.yAxis,
		bob = tonumber(inst:GetAttribute("FxBob")) or 0,
		pulse = tonumber(inst:GetAttribute("FxPulse")) or 0,
		rainbow = tonumber(inst:GetAttribute("FxRainbow")) or 0,
		flicker = inst:GetAttribute("FxFlicker") == true, baseT = 0, baseB = 1,
		phase = math.random() * 10,
		near = false,
	}
	if state.isModel then
		state.base = inst:GetPivot()
		state.parts, state.offsets = {}, {}
		for _, part in ipairs(inst:GetDescendants()) do
			if part:IsA("BasePart") then
				table.insert(state.parts, part)
				table.insert(state.offsets, state.base:ToObjectSpace(part.CFrame))
			end
		end
	elseif inst:IsA("BasePart") then
		state.base = inst.CFrame
		state.baseT = inst.Transparency
	elseif inst:IsA("Light") then
		state.baseB = inst.Brightness
	end
	statesByInst[inst] = state
	inst.AncestryChanged:Connect(function(_, parent)
		if not parent then statesByInst[inst] = nil end
	end)
end

local function scan(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		add(descendant)
	end
end

local function watchRoot(instance)
	scan(instance)
	instance.DescendantAdded:Connect(function(descendant) task.defer(add, descendant) end)
end
for _, trainingStation in ipairs(CollectionService:GetTagged("TrainingStation")) do
	watchRoot(trainingStation)
end
CollectionService:GetInstanceAddedSignal("TrainingStation"):Connect(watchRoot)
local MachinePreview = workspace:FindFirstChild("MachinePreview")
if MachinePreview then
	watchRoot(MachinePreview)
end
local function posOf(state)
	local inst = state.inst
	if state.isModel or inst:IsA("BasePart") then return state.base.Position end
	local parent = inst.Parent
	return if parent and parent:IsA("BasePart") then parent.Position else nil
end
task.spawn(function()
	while true do
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			local position = currentCamera.CFrame.Position
			for _, state in pairs(statesByInst) do
				local cframe: CFrame = posOf(state)
				state.near = cframe ~= nil and (cframe - position).Magnitude < 140
			end
		end
		task.wait(0.5)
	end
end)

local list = {}
local list2 = {}
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	table.clear(list)
	table.clear(list2)
	for instance, state in pairs(statesByInst) do
		if state.near then
			if state.spin ~= 0 or state.bob ~= 0 then
				local base = state.base
				if state.bob ~= 0 then
					base = CFrame.new(0, math.sin(now * 1.6 + state.phase) * state.bob, 0) * base
				end
				if state.spin ~= 0 then
					base *= CFrame.fromAxisAngle(state.axis, math.rad(now * state.spin))
				end
				if state.isModel then
					local parts, offsets = state.parts, state.offsets
					for i, part in ipairs(parts) do
						table.insert(list, part)
						table.insert(list2, base * offsets[i])
					end
				else
					table.insert(list, instance)
					table.insert(list2, base)
				end
			end

			if state.pulse ~= 0 and instance:IsA("BasePart") then
				local v = math.sin(now * state.pulse * math.pi * 2 + state.phase) * 0.5 + 0.5
				instance.Transparency = state.baseT + (1 - state.baseT) * 0.6 * v
			end
			if state.rainbow ~= 0 then
				local color = MachineTierFx.RainbowColor()
				if state.isModel then
					for _, part in ipairs(state.parts) do
						part.Color = color
					end
				elseif instance:IsA("BasePart") or instance:IsA("Light") then
					instance.Color = color
				end
			end
			if state.flicker and instance:IsA("Light") then
				instance.Brightness = state.baseB * (0.8 + 0.35 * math.noise(now * 6, state.phase))
			end
		end
	end
	if #list > 0 then
		workspace:BulkMoveTo(list, list2, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

local function burst(model)
	local root = model:FindFirstChild("Root")
	if not root then return end
	local controlLamp = model:FindFirstChild("ControlLamp", true)
	local color = if controlLamp then controlLamp.Color else Color3.fromRGB(255, 230, 120)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Anchored, part.CanCollide, part.CanQuery, part.CastShadow = true, false, false, false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.2
	part.Size = Vector3.new(2, 2, 2)
	part.CFrame = root.CFrame * CFrame.new(0, 2, -5)
	part.Parent = workspace
	TweenService:Create(part, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(26, 26, 26),
		Transparency = 1,
	}):Play()
	Debris:AddItem(part, 0.8)
	local attachment = Instance.new("Attachment")
	attachment.WorldPosition = root.Position + Vector3.new(0, 2, 0)
	attachment.Parent = workspace.Terrain
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.LightEmission = 1
	particleEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0) })
	particleEmitter.Speed = NumberRange.new(12, 24)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Lifetime = NumberRange.new(0.6, 1.1)
	particleEmitter.Drag = 4
	particleEmitter.Rate = 0
	particleEmitter.Parent = attachment
	particleEmitter:Emit(70)
	Debris:AddItem(attachment, 1.5)
end

local nowsByUserId = {}
local function watchPlayer(player)
	player:GetAttributeChangedSignal("MachineLevel"):Connect(function()
		nowsByUserId[player.UserId] = os.clock()
	end)
end
for _, player in ipairs(Players:GetPlayers()) do
	watchPlayer(player)
end
Players.PlayerAdded:Connect(watchPlayer)

local function attachWhenReady(model)
	task.spawn(function()
		for _ = 1, 40 do
			if not model.Parent then return end
			if model:FindFirstChild("Root") and model:GetAttribute("Tier") then
				MachineTierFx.Attach(model)
				return
			end
			task.wait(0.5)
		end
	end)
end

local function watchStation(model)
	if not model:IsA("Model") then return end
	local lastTier = model:GetAttribute("Tier")
	attachWhenReady(model)

	model:GetAttributeChangedSignal("Tier"):Connect(function()
		local tier = model:GetAttribute("Tier")
		local ownerUserId = model:GetAttribute("OwnerUserId")
		local flag = type(ownerUserId) == "number" and os.clock() - (nowsByUserId[ownerUserId] or -99) < 3
		local v = lastTier ~= nil and tier ~= lastTier and flag
		lastTier = tier
		task.delay(0.35, function()
			if not model.Parent then return end
			MachineTierFx.Attach(model)
			if v and not pcall(MachineTierFx.Celebrate, model) then
				burst(model)
			end
		end)
	end)
end

if MachinePreview then
	for _, model in ipairs(MachinePreview:GetChildren()) do
		if model:IsA("Model") then
			attachWhenReady(model)
		end
	end

	MachinePreview.ChildAdded:Connect(function(model)
		if model:IsA("Model") then
			attachWhenReady(model)
		end
	end)
end
for _, trainingStation in ipairs(CollectionService:GetTagged("TrainingStation")) do
	watchStation(trainingStation)
end
CollectionService:GetInstanceAddedSignal("TrainingStation"):Connect(watchStation)