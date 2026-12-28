local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local byEffect = {}
local lastInThrowCinematic = false

local function aura(): Instance?
	local map = Workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	return throwLine and throwLine:FindFirstChild("DustAura")
end

local function setHidden(inThrowCinematic: boolean)
	if inThrowCinematic == lastInThrowCinematic then return end
	local instance = aura()
	if not instance then return end
	lastInThrowCinematic = inThrowCinematic
	for _, effect in ipairs(instance:GetDescendants()) do
		if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
			if inThrowCinematic then
				if byEffect[effect] == nil then byEffect[effect] = effect.Enabled end
				effect.Enabled = false
				if effect:IsA("ParticleEmitter") then effect:Clear() end
			else
				local enabled = byEffect[effect]
				if enabled ~= nil then effect.Enabled = enabled end
			end
		end
	end
	if not inThrowCinematic then table.clear(byEffect) end
end

local function update()
	setHidden(LocalPlayer:GetAttribute("InThrowCinematic") == true or LocalPlayer:GetAttribute("IsThrowing") == true)
end
LocalPlayer:GetAttributeChangedSignal("InThrowCinematic"):Connect(update)
LocalPlayer:GetAttributeChangedSignal("IsThrowing"):Connect(update)
LocalPlayer.CharacterAdded:Connect(function() task.defer(update) end)
update()