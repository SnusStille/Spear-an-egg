local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local MapConfig = require(script.Parent:WaitForChild("MapConfig"))

local ThrowSlotSpot = {}
ThrowSlotSpot.BACK_IN = 3.6

function ThrowSlotSpot.Zone(): Instance?
	local map = Workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	return throwLine and throwLine:FindFirstChild("ThrowZone")
end

function ThrowSlotSpot.Compute(value: number, instance): CFrame?
	local zone = ThrowSlotSpot.Zone()
	if not zone then return nil end
	local halfSize = zone.Size / 2
	local localVector = zone.CFrame:VectorToObjectSpace(MapConfig.FieldDirection)
	local z = (localVector.Z >= 0 and -1 or 1) * (halfSize.Z - ThrowSlotSpot.BACK_IN)
	local worldPoint = zone.CFrame:PointToWorldSpace(Vector3.new(math.clamp(value, -halfSize.X, halfSize.X), 0, z))
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local filterDescendantsInstances = { zone }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	for _, childName in ipairs({ "Projectiles", "Effects" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(
		worldPoint + Vector3.new(0, halfSize.Y + 4, 0),
		Vector3.new(0, -(halfSize.Y * 2 + 20), 0),
		raycastParams
	)
	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")
	local sum = (if humanoid then humanoid.HipHeight else 2)
		+ (if humanoidRootPart then humanoidRootPart.Size.Y / 2 else 1)
	local y = if raycastResult then raycastResult.Position.Y + sum + 0.05 else worldPoint.Y
	local vector3 = Vector3.new(worldPoint.X, y, worldPoint.Z)
	return CFrame.lookAt(vector3, vector3 + MapConfig.FieldDirection)
end

return ThrowSlotSpot