local Workspace = game:GetService("Workspace")

local ThrowPrep = {
	DURATION = 1.5,
	GRAB_AT = 0.22,
	METER_AT = 1.3,
}

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function sineInOut(value: number): number
	return 0.5 - math.cos(math.pi * clamp01(value)) * 0.5
end
local function inOutCubic(p: number)
	p = clamp01(p)

	return if p < 0.5 then p * 4 * p * p else 1 - (p * -2 + 2) ^ 3 / 2
end
local function outCubic(p: number)
	p = clamp01(p)

	return 1 - (1 - p) ^ 3
end

function ThrowPrep.new(cframe: CFrame?, p, instance, vector: Vector3, cframe2: CFrame)
	local vector3 = Vector3.new(vector.X, 0, vector.Z)
	local unit = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, -1)
	local unit2 = unit:Cross(Vector3.yAxis).Unit

	local head = instance:FindFirstChild("Head")
	local leftFoot = instance:FindFirstChild("LeftFoot")
	local y = -0.3
	local clamped = 1
	if head and leftFoot then
		local y2 = head.Position.Y + head.Size.Y / 2
		local y3 = leftFoot.Position.Y - leftFoot.Size.Y / 2
		y = (y2 + y3) / 2 - p.Position.Y + 0.2
		clamped = math.clamp((y2 - y3) / 5.2, 0.75, 2)
	end
	local vector3_2 = Vector3.new(0, y, 0)

	local position = p.Position + vector3_2
	local offset = (cframe or cframe2).Position - position
	local dot = offset:Dot(-unit)
	local offsetDot = offset:Dot(unit2)
	local v = math.deg(math.atan2(offsetDot, dot))
	local length = math.clamp(math.sqrt(dot * dot + offsetDot * offsetDot), 4, 20)
	local y2 = offset.Y

	if v < -30 then v += 360 end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local effects = Workspace:FindFirstChild("Effects")
	local functions = {}
	function functions:Step(p2: number, cframe: CFrame, vector3: Vector3?)
		local origin = p.Position + vector3_2
		local degrees, v2, y, v3, v4

		if p2 < 0.36 then
			local result = sineInOut(p2 / 0.36)
			degrees = v + (152 - v) * result
			v2 = length + (clamped * 9 - length) * result
			y = y2 + (clamped * -1.8 - y2) * result
			v3 = result * 2
			v4 = result * 1.15
		elseif p2 < 0.84 then
			local result = sineInOut((p2 - 0.36) / 0.48)
			degrees = result * -18 + 152
			v2 = (result * -0.8000000000000007 + 9) * clamped
			y = (result * 0.6000000000000001 + -1.8) * clamped
			v3 = result * -3 + 2
			v4 = result * 0.15000000000000013 + 1.15
		else
			local v5 = (p2 - 0.84) / 0.29999999999999993
			local result = inOutCubic(v5)
			degrees = result * -34 + 134
			v2 = (result * 0.6000000000000014 + 8.2) * clamped
			y = (result * 0.3999999999999999 + -1.2) * clamped
			v3 = result * 2 + -1
			v4 = result * 0.1499999999999999 + 1.3
		end
		local target = origin + unit * 0.4 + Vector3.new(0, v4 * clamped, 0)
		if vector3 then
			if p2 >= 0.216 and p2 < 0.84 then
				local sin = math.sin(math.pi * clamp01((p2 - 0.216) / 0.624))
				target = target:Lerp(vector3, sin * 0.2)
			elseif p2 >= 0.7999999999999999 and p2 < 1.2599999999999998 then
				local sin = math.sin(math.pi * clamp01((p2 - 0.7999999999999999) / 0.45999999999999985))
				target = target:Lerp(vector3, sin * 0.6)
			end
		end
		local angle = math.rad(degrees)
		local position = origin + (-unit * math.cos(angle) + unit2 * math.sin(angle)) * v2 + Vector3.new(0, y, 0)

		local filterDescendantsInstances = { instance }
		if effects then table.insert(filterDescendantsInstances, effects) end
		for _ = 1, 4 do
			raycastParams.FilterDescendantsInstances = filterDescendantsInstances
			local raycastResult = Workspace:Raycast(origin, position - origin, raycastParams)
			if not raycastResult then
				break
			end
			local instance2 = raycastResult.Instance
			if instance2:IsA("BasePart") and instance2.Transparency >= 0.9 then
				table.insert(filterDescendantsInstances, instance2)
			else
				position = raycastResult.Position + (origin - position).Unit * 0.4
				break
			end
		end

		for _ = 1, 3 do
			raycastParams.FilterDescendantsInstances = filterDescendantsInstances
			local raycastResult = Workspace:Raycast(
				position + Vector3.new(0, 4, 0),
				Vector3.new(0, -8, 0),
				raycastParams
			)
			if not raycastResult then
				break
			end
			if raycastResult.Instance:IsA("BasePart") and raycastResult.Instance.Transparency >= 0.9 then
				table.insert(filterDescendantsInstances, raycastResult.Instance)
			else
				if not (position.Y < raycastResult.Position.Y + 0.7) then
					break
				end
				position = Vector3.new(position.X, raycastResult.Position.Y + 0.7, position.Z)
				break
			end
		end
		local cframe3 = CFrame.lookAt(position, target)

		if p2 > 1.14 then
			local v5 = (p2 - 1.14) / 0.3600000000000001
			local alpha = outCubic(v5)
			cframe3 = cframe3:Lerp(cframe, alpha)
			v3 *= 1 - alpha
		end
		return cframe3, v3
	end
	return functions
end

return ThrowPrep