local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local nameSet = {
	UpgradeSign = true,
	MachineUpgradeSign = true,
}

local byModel = {}

local function hideOne(instance, saved)
	if saved[instance] then return end
	if instance:IsA("BasePart") then
		local state = { CanCollide = instance.CanCollide, CanQuery = instance.CanQuery, CanTouch = instance.CanTouch }
		saved[instance] = state
		instance.LocalTransparencyModifier = 1
		instance.CanCollide = false
		instance.CanQuery = false
		instance.CanTouch = false

		state._c = instance:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
			if saved[instance] == state and instance.LocalTransparencyModifier ~= 1 then
				instance.LocalTransparencyModifier = 1
			end
		end)
	elseif
		instance:IsA("SurfaceGui")
		or instance:IsA("BillboardGui")
		or instance:IsA("ProximityPrompt")
		or instance:IsA("Light")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
		or instance:IsA("Fire")
		or instance:IsA("Sparkles")
		or instance:IsA("Smoke")
	then
		saved[instance] = { Enabled = instance.Enabled }
		instance.Enabled = false
	elseif instance:IsA("ClickDetector") then
		saved[instance] = { MaxActivationDistance = instance.MaxActivationDistance }
		instance.MaxActivationDistance = 0
	end
end

local function ownerScreenOn(adornee): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui or not adornee then return false end
	for _, surfaceGui in ipairs(playerGui:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") and surfaceGui.Adornee == adornee then return true end
	end
	return false
end

local function setHidden(model, hidden: boolean)
	local v = byModel[model]
	if not v then
		v = { hidden = false, saved = {} }
		byModel[model] = v
	end
	if hidden == v.hidden then return end
	v.hidden = hidden
	if hidden then
		for _, descendant in ipairs(model:GetDescendants()) do
			hideOne(descendant, v.saved)
		end
		v.conn = model.DescendantAdded:Connect(function(descendant)
			if v.hidden then hideOne(descendant, v.saved) end
		end)
	else
		if v.conn then
			v.conn:Disconnect()
			v.conn = nil
		end
		local saved = v.saved
		v.saved = {}
		for instance, v2 in pairs(saved) do
			if v2._c then
				v2._c:Disconnect()
				v2._c = nil
			end
			if instance.Parent then
				if instance:IsA("BasePart") then instance.LocalTransparencyModifier = 0 end
				for k, v3 in pairs(v2) do
					if k == "Enabled" and instance.Name == "IdleScreen" and instance:IsA("SurfaceGui") then
						v3 = not ownerScreenOn(instance.Parent)
					end
					pcall(function() instance[k] = v3 end)
				end
			end
		end
	end
end

local function apply(model)
	setHidden(model, model:GetAttribute("OwnerUserId") ~= LocalPlayer.UserId)
end

local function track(model)
	if not nameSet[model.Name] or not model:IsA("Model") or byModel[model] ~= nil then return end
	apply(model)
	model:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		apply(model)
	end)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(game) then
			local entry = byModel[model]
			if entry and entry.conn then entry.conn:Disconnect() end
			byModel[model] = nil
		end
	end)
end

local PetPlots = workspace:WaitForChild("PetPlots", 30)
if PetPlots then
	for _, descendant in ipairs(PetPlots:GetDescendants()) do
		track(descendant)
	end
	PetPlots.DescendantAdded:Connect(function(descendant)
		if nameSet[descendant.Name] then task.defer(track, descendant) end
	end)
end