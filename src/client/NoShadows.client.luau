local Players = game:GetService("Players")
local Map = workspace:WaitForChild("Map")
local Zones = workspace:WaitForChild("Zones")
local Zones2 = { Map, workspace:WaitForChild("PetPlots") }
table.insert(Zones2, Zones)
local SkyAscension = Map:FindFirstChild("SkyAscension")
local function keeps(part): boolean
	if SkyAscension and part:IsDescendantOf(SkyAscension) then return false end
	for _, ancestor in ipairs(Zones2) do
		if part:IsDescendantOf(ancestor) then return true end
	end
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if Players:GetPlayerFromCharacter(model) then return true end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return false
end
local function off(part)
	if part:IsA("BasePart") and part.CastShadow and not keeps(part) then part.CastShadow = false end
end

local zoneSet = {}
for _, zone in ipairs(Zones2) do
	zoneSet[zone] = true
end
local object = setmetatable({}, { __mode = "k" })
local function watch(instance)
	off(instance)
	for _, descendant in ipairs(instance:GetDescendants()) do
		off(descendant)
	end
	if object[instance] then return end
	object[instance] = true
	instance.DescendantAdded:Connect(off)
end
for _, child in ipairs(workspace:GetChildren()) do
	if not zoneSet[child] then watch(child) end
end
workspace.ChildAdded:Connect(function(child)
	if not zoneSet[child] then watch(child) end
end)
if SkyAscension then watch(SkyAscension) end