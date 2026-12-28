local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local MapConfig = require(script.Parent:WaitForChild("MapConfig"))

local ThrowReturnSpot = {}

ThrowReturnSpot.BEHIND_LINE = 5
ThrowReturnSpot.EDGE_MARGIN = 4

function ThrowReturnSpot.Zone(): Instance?
	local map = Workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	return throwLine and throwLine:FindFirstChild("ThrowZone")
end

function ThrowReturnSpot.Compute(instance): CFrame?
	local zone = ThrowReturnSpot.Zone()
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not zone or not humanoidRootPart then return nil end
	local halfSize = zone.Size / 2
	local localPoint = zone.CFrame:PointToObjectSpace(humanoidRootPart.Position)

	local localVector = zone.CFrame:VectorToObjectSpace(-MapConfig.FieldDirection)
	local x = math.clamp(
		localPoint.X,
		-halfSize.X + ThrowReturnSpot.EDGE_MARGIN,
		halfSize.X - ThrowReturnSpot.EDGE_MARGIN
	)
	local z = (localVector.Z >= 0 and 1 or -1) * (halfSize.Z + ThrowReturnSpot.BEHIND_LINE)
	local worldPoint = zone.CFrame:PointToWorldSpace(Vector3.new(x, 0, z))

	local filterDescendantsInstances = { zone }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then table.insert(filterDescendantsInstances, player.Character) end
	end
	for _, childName in ipairs({ "Projectiles", "Effects" }) do
		local child = Workspace:FindFirstChild(childName)
		if child then table.insert(filterDescendantsInstances, child) end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local raycastResult = Workspace:Raycast(
		worldPoint + Vector3.new(0, halfSize.Y, 0),
		Vector3.new(0, -(halfSize.Y * 2 + 30), 0),
		raycastParams
	)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local y = (humanoid and humanoid.HipHeight or 2) + humanoidRootPart.Size.Y / 2
	local y2 = if raycastResult then raycastResult.Position.Y + y + 0.05 else humanoidRootPart.Position.Y
	local vector3 = Vector3.new(worldPoint.X, y2, worldPoint.Z)
	return CFrame.lookAt(vector3, vector3 + MapConfig.FieldDirection)
end

return ThrowReturnSpot