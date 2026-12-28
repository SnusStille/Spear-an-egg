local ZoneConfig = require(script.Parent:WaitForChild("ZoneConfig"))

local FlightStages = {}

FlightStages.Stages = {
	{
		Name = "White",
		FromWorld = 1,
		Core = Color3.fromRGB(255, 255, 255),
		Glow = Color3.fromRGB(214, 232, 255),
		Intensity = 0,
	},
	{
		Name = "Blue",
		FromWorld = 4,
		Core = Color3.fromRGB(215, 240, 255),
		Glow = Color3.fromRGB(45, 140, 255),
		Intensity = 0.4,
	},
	{
		Name = "Red",
		FromWorld = 8,
		Core = Color3.fromRGB(255, 220, 210),
		Glow = Color3.fromRGB(235, 35, 45),
		Intensity = 0.72,
	},
	{
		Name = "Gold",
		FromWorld = 12,
		Core = Color3.fromRGB(255, 251, 228),
		Glow = Color3.fromRGB(255, 186, 40),
		Intensity = 1,
	},
}
FlightStages.BlendWorlds = 1

local zones = {}
for _, zone in ipairs(ZoneConfig.Zones) do
	table.insert(zones, zone)
end
table.sort(zones, function(a, b) return a.Order < b.Order end)

function FlightStages.WorldPosition(x: number)
	for i, zone in ipairs(zones) do
		if x < zone.EndDistance then
			local distanceDifference = math.max(1, zone.EndDistance - zone.StartDistance)
			return i - 1 + math.clamp((x - zone.StartDistance) / distanceDifference, 0, 1)
		end
	end
	return #zones
end

function FlightStages.StageAt(x: number)
	local worldPosition = FlightStages.WorldPosition(math.max(0, x))
	local v = 0
	for i = 2, #FlightStages.Stages do
		local v2 = FlightStages.Stages[i].FromWorld - 1
		local clamped = math.clamp((worldPosition - v2) / FlightStages.BlendWorlds, 0, 1)
		if clamped <= 0 then
			break
		end
		v = i - 2 + clamped
		if clamped < 1 then
			break
		end
	end
	return v
end

function FlightStages.Sample(x: number)
	local stages = FlightStages.Stages
	local clamped = math.clamp(math.floor(x), 0, #stages - 1)
	local alpha = math.clamp(x - clamped, 0, 1)
	local stage = stages[clamped + 1]
	local stage2 = stages[math.min(clamped + 2, #stages)]
	return
		stage.Core:Lerp(stage2.Core, alpha),
		stage.Glow:Lerp(stage2.Glow, alpha),
		stage.Intensity + (stage2.Intensity - stage.Intensity) * alpha
end

return FlightStages