local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local ZoneConfig = require(ReplicatedStorage.Shared.ZoneConfig)

local ZoneUtil = {}

local function isInside(part, vector3: Vector3): boolean
	local localPoint = part.CFrame:PointToObjectSpace(vector3)
	local halfSize = part.Size / 2
	return math.abs(localPoint.X) <= halfSize.X
		and math.abs(localPoint.Y) <= halfSize.Y
		and math.abs(localPoint.Z) <= halfSize.Z
end

function ZoneUtil.GetDistance(vector3: Vector3)
	return MapConfig.ZToDistance(vector3.Z)
end

function ZoneUtil.GetZoneAtPosition(vector3: Vector3)
	for _, part in ipairs(CollectionService:GetTagged("LandingZone")) do
		if part:IsA("BasePart") and isInside(part, vector3) then
			local zoneId = part:GetAttribute("ZoneId")
			for _, zone in ipairs(ZoneConfig.Zones) do
				if zone.Id == zoneId then
					return zone, part
				end
			end
		end
	end
	return nil, nil
end

function ZoneUtil.GetZoneAtDistance(p: number)
	return ZoneConfig.GetZoneAtDistance(p)
end

return ZoneUtil