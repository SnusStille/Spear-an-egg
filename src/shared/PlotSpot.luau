local Workspace = game:GetService("Workspace")
local PlotSpot = {}

function PlotSpot.PlotOf(ownerUserId: number)
	local petPlots = Workspace:FindFirstChild("PetPlots")
	if not petPlots then return nil end
	for _, model in ipairs(petPlots:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("OwnerUserId") == ownerUserId then
			return model
		end
	end
	return nil
end

local function base(instance)
	local ownerSpawn = instance:FindFirstChild("OwnerSpawn")
	if not ownerSpawn then return nil, nil end
	return ownerSpawn.Position + Vector3.new(0, ownerSpawn.Size.Y / 2 + 3, 0), ownerSpawn
end

local function flatLook(position: Vector3, vector: Vector3, vector3: Vector3): CFrame
	local vector3_2 = Vector3.new(vector.X - position.X, 0, vector.Z - position.Z)
	if vector3_2.Magnitude < 0.01 then vector3_2 = vector3 end
	return CFrame.lookAt(position, position + vector3_2.Unit)
end

function PlotSpot.Spawn(instance)
	local position, ownerSpawn = base(instance)
	if not position or not ownerSpawn then return nil end

	local map = Workspace:FindFirstChild("Map")
	local field = map and map:FindFirstChild("Field")
	local throwLine = field and field:FindFirstChild("ThrowLine")
	local throwZone = throwLine and throwLine:FindFirstChild("ThrowZone")
	local vector
	if throwZone then
		vector = Vector3.new(position.X, position.Y, throwZone.Position.Z)
	else
		vector = position + ownerSpawn.CFrame.LookVector
	end
	return flatLook(position, vector, ownerSpawn.CFrame.LookVector)
end

function PlotSpot.Return(instance)
	local position, ownerSpawn = base(instance)
	if not position or not ownerSpawn then return nil end
	local petRoamArea = instance:FindFirstChild("PetRoamArea")
	return flatLook(
		position,
		if petRoamArea then petRoamArea.Position else position - ownerSpawn.CFrame.LookVector,
		-ownerSpawn.CFrame.LookVector
	)
end

return PlotSpot