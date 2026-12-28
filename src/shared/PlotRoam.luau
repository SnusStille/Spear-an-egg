local PlotRoam = {}

PlotRoam.MARGIN = 0.8
PlotRoam.DEFAULT_CAPACITY = 5
PlotRoam.MIN_ROAM = 1.5

function PlotRoam.Area(instance)
	local petRoamArea = instance:FindFirstChild("PetRoamArea")
	if not petRoamArea then return nil end
	local lookVector = petRoamArea.CFrame.LookVector
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local position = petRoamArea.Position
	local contents = instance:FindFirstChild("Contents")
	local placedPets = contents and contents:FindFirstChild("PlacedPets")
	local groundY = placedPets and placedPets:GetAttribute("GroundY")
	local groundY2 = if type(groundY) == "number" then groundY else position.Y - petRoamArea.Size.Y / 2
	return {
		cf = CFrame.lookAt(position, position + unit),
		hx = petRoamArea.Size.X / 2,
		hz = petRoamArea.Size.Z / 2,
		groundY = groundY2,
	}
end

function PlotRoam.Capacity(instance)
	local capacity = instance:GetAttribute("Capacity")
	return if type(capacity) == "number" and capacity > 0 then math.floor(capacity) else PlotRoam.DEFAULT_CAPACITY
end

function PlotRoam.Radius(instance)
	local footprintRadius = instance:GetAttribute("FootprintRadius")
	if type(footprintRadius) == "number" and footprintRadius > 0 then return footprintRadius end
	local _, size = instance:GetBoundingBox()
	local max = math.max(size.X, size.Z)
	local min = math.min(size.X, size.Z)
	return (max * 0.65 + min * 0.35) * 0.5
end

function PlotRoam.Obstacles(instance, p)
	local result = {}
	local contents = instance:FindFirstChild("Contents")
	if not contents then return result end
	for _, child in ipairs(contents:GetChildren()) do
		if child:IsA("Model") or child:IsA("BasePart") then
			local cframe, size

			if child:IsA("Model") then
				cframe, size = child:GetBoundingBox()
			else
				cframe = child.CFrame
				size = child.Size
			end
			local localCFrame = p.cf:ToObjectSpace(cframe)

			local rotation = localCFrame.Rotation
			local sum = math.abs(rotation.XVector.X) * size.X
				+ math.abs(rotation.YVector.X) * size.Y
				+ math.abs(rotation.ZVector.X) * size.Z
			local sum2 = math.abs(rotation.XVector.Z) * size.X
				+ math.abs(rotation.YVector.Z) * size.Y
				+ math.abs(rotation.ZVector.Z) * size.Z
			table.insert(result, {
				cx = localCFrame.Position.X,
				cz = localCFrame.Position.Z,
				hx = sum / 2,
				hz = sum2 / 2,
			})
		end
	end
	return result
end

function PlotRoam.Free(p, p2: number)
	return p.hx - p2 - PlotRoam.MARGIN, p.hz - p2 - PlotRoam.MARGIN
end

function PlotRoam.Oversized(p, p2: number): boolean
	local free, v = PlotRoam.Free(p, p2)
	return free < 0 or v < 0
end

function PlotRoam.Inside(p, value: number, y: number, p2: number): boolean
	local free, v = PlotRoam.Free(p, p2)
	if free < 0 or v < 0 then return math.abs(value) <= 0.5 and math.abs(y) <= 0.5 end
	return math.abs(value) <= free and math.abs(y) <= v
end

function PlotRoam.HitsObstacle(list, p: number, p2: number, p3: number): boolean
	local sum = math.min(p3, 3) + PlotRoam.MARGIN
	for _, item in ipairs(list) do
		if math.abs(p - item.cx) < item.hx + sum and math.abs(p2 - item.cz) < item.hz + sum then
			return true
		end
	end
	return false
end

function PlotRoam.PathClear(p, list, p2: number, p3: number, p4: number, p5: number, p6: number): boolean
	if not PlotRoam.Inside(p, p4, p5, p6) then return false end
	local length = math.sqrt((p4 - p2) ^ 2 + (p5 - p3) ^ 2)
	local roundedLength = math.max(1, math.ceil(length))
	for i = 1, roundedLength do
		local fraction = i / roundedLength
		if PlotRoam.HitsObstacle(list, p2 + (p4 - p2) * fraction, p3 + (p5 - p3) * fraction, p6) then
			return false
		end
	end
	return true
end

function PlotRoam.IsValid(instance, p, p2: number, p3: number, p4: number)
	if PlotRoam.Oversized(p, p4) then return PlotRoam.Inside(p, p2, p3, p4) end
	return PlotRoam.Inside(p, p2, p3, p4) and not PlotRoam.HitsObstacle(PlotRoam.Obstacles(instance, p), p2, p3, p4)
end

function PlotRoam.Nearest(instance, p, value: number, value2: number, p2: number)
	if PlotRoam.Oversized(p, p2) then return 0, 0 end
	local max, max2 = PlotRoam.Free(p, p2)
	value = math.clamp(value, -max, max)
	value2 = math.clamp(value2, -max2, max2)
	local result = PlotRoam.Obstacles(instance, p)
	if not PlotRoam.HitsObstacle(result, value, value2, p2) then return value, value2 end
	for i = 1, 24 do
		local v = i * 1.5
		for j = 0, 15 do
			local angle = j / 16 * math.pi * 2
			local sum = value + math.cos(angle) * v
			local sum2 = value2 + math.sin(angle) * v
			if math.abs(sum) <= max and math.abs(sum2) <= max2 and not PlotRoam.HitsObstacle(result, sum, sum2, p2) then
				return sum, sum2
			end
		end
	end
	return nil, nil
end

return PlotRoam