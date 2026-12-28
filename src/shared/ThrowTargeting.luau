local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThrowMath = require(Shared:WaitForChild("ThrowMath"))
local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))

local ThrowTargeting = {}
ThrowTargeting.MANUAL_BAND = { 0.36, 0.64 }

ThrowTargeting.FLOOR_BAND = { 0.04, 0.12 }
ThrowTargeting.POOR_VALUE = 0
ThrowTargeting.PERFECT_VALUE = ThrowConfig.MeterMax

function ThrowTargeting.LastPlayable()
	local foundIndex = 0
	for i, zone in ipairs(ZoneConfig.Zones) do
		if not PetConfig.WorldHasRealPets(zone.Id) then
			break
		end
		foundIndex = i
	end
	return foundIndex
end

function ThrowTargeting.ReachOrder(x: number): number
	local foundIndex = 1
	for i, zone in ipairs(ZoneConfig.Zones) do
		if EconomyConfig.WorldUnlockPower(zone.Id) <= x then foundIndex = i end
	end
	return math.max(1, math.min(foundIndex, math.max(1, ThrowTargeting.LastPlayable())))
end

function ThrowTargeting.IsValidTarget(p: number, p2: number?): boolean
	local rounded = math.floor(tonumber(p2) or 0)
	return rounded >= 1 and rounded <= ThrowTargeting.ReachOrder(p)
end

function ThrowTargeting.TargetPower(p: number, order: number?)
	p = if p == p then math.max(0, p) else 0
	local rounded = math.floor(tonumber(order) or 0)
	if rounded >= 1 and ThrowTargeting.IsValidTarget(p, rounded) then
		local zone = ZoneConfig.Zones[rounded]
		return math.min(p, EconomyConfig.WorldUnlockPower(zone.Id))
	end
	return p
end

local function capOrder(_: number?)
	local foundIndex = ThrowTargeting.LastPlayable()
	return if foundIndex >= 1 then foundIndex else #ZoneConfig.Zones
end

local function orderAt(distance: number)
	local zoneAtDistance = ZoneConfig.GetZoneAtDistance(distance)
	for i, zone in ipairs(ZoneConfig.Zones) do
		if zone == zoneAtDistance or zoneAtDistance and zone.Id == zoneAtDistance.Id then
			return i
		end
	end
	return 1
end

function ThrowTargeting.Resolve(p: number, value: number, p2: number?, _: number?)
	p = if p == p then math.max(0, p) else 0
	local bonus = ThrowMath.PowerBonus(value)
	local effectivePower = p * (1 + bonus)
	local max = MapConfig.FieldEndDistance - ThrowConfig.EndMargin
	local zones = ZoneConfig.Zones
	local order = math.floor(tonumber(p2) or 0)
	if order >= 1 and ThrowTargeting.IsValidTarget(p, order) then
		local zone = zones[order]
		local clamped = math.clamp((bonus - 0.1) / 0.9, 0, 1)
		local sum = ThrowTargeting.MANUAL_BAND[1]
			+ (ThrowTargeting.MANUAL_BAND[2] - ThrowTargeting.MANUAL_BAND[1]) * clamped
		local distance = zone.StartDistance + (zone.EndDistance - zone.StartDistance) * sum

		local zone2 = zones[order + 1]
		local v = if zone2 then math.min(p, EconomyConfig.WorldPowerRequirement(zone2.Id) * 0.999) else p
		local ratio = v * (1 + bonus) / (ThrowConfig.PowerBonusNormalize or 2)
		local distanceForPower = ThrowMath.DistanceForPower(ratio)
		if distanceForPower == distanceForPower and distanceForPower >= zone.StartDistance then
			distance = math.max(
				distance,
				math.min(distanceForPower, zone.EndDistance - (zone.EndDistance - zone.StartDistance) * 0.001)
			)
		end

		distance = math.clamp(distance, ThrowConfig.MinDistance, max)

		return {
			distance = distance,
			effectivePower = ThrowTargeting.TargetPower(p, order) * (1 + bonus),
			bonus = bonus,
			mode = "world",
			order = order,
			limitedTo = nil,
			playableLimit = false,
		}
	end

	local v = effectivePower / (ThrowConfig.PowerBonusNormalize or 2)
	local capOrder2 = capOrder()
	local id
	local playableLimit = false
	local zone = zones[capOrder2 + 1]
	if zone then
		local v2 = EconomyConfig.WorldPowerRequirement(zone.Id) * 0.999
		if v > v2 then
			v = v2
			id = zones[capOrder2].Id
			playableLimit = capOrder2 == ThrowTargeting.LastPlayable()
		end
	end
	local distance = ThrowMath.DistanceForPower(v)
	local minOrder = math.min(ThrowTargeting.ReachOrder(p), capOrder2)
	if minOrder > 1 then
		local zone2 = zones[minOrder]
		local clamped = math.clamp((bonus - 0.1) / 0.9, 0, 1)
		distance = math.max(
			distance,
			zone2.StartDistance
				+ (zone2.EndDistance - zone2.StartDistance)
					* (
						ThrowTargeting.FLOOR_BAND[1]
						+ (ThrowTargeting.FLOOR_BAND[2] - ThrowTargeting.FLOOR_BAND[1]) * clamped
					)
		)
	end
	distance = math.clamp(distance, ThrowConfig.MinDistance, max)
	return {
		distance = distance,
		effectivePower = effectivePower,
		bonus = bonus,
		mode = "max",
		order = orderAt(distance),
		limitedTo = id,
		playableLimit = playableLimit,
	}
end

function ThrowTargeting.Preview(p: number, p2: number?, p3: number?)
	local rounded = math.floor(tonumber(p2) or 0)
	if rounded >= 1 and ThrowTargeting.IsValidTarget(p, rounded) then
		return { mode = "world", guaranteed = rounded, potential = rounded, target = rounded }
	end
	local resolved = ThrowTargeting.Resolve(p, ThrowTargeting.POOR_VALUE, 0, p3)
	local resolved2 = ThrowTargeting.Resolve(p, ThrowTargeting.PERFECT_VALUE, 0, p3)
	return { mode = "max", guaranteed = resolved.order, potential = resolved2.order, target = nil }
end

return ThrowTargeting