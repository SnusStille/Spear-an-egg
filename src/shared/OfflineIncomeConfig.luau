local ShopBindings = require(script.Parent:WaitForChild("ShopBindings"))
local OfflineIncomeConfig = {
	Efficiency = 0.04,
	MaxSeconds = 172800,
	MinSeconds = 60,

	DoubleProductId = ShopBindings.Products.OfflineX2,
	DoublePriceRobux = 49,
}

function OfflineIncomeConfig.Reward(value: number, value2: number)
	if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
		return 0, 0
	end
	if type(value2) ~= "number" or value2 ~= value2 or value2 < OfflineIncomeConfig.MinSeconds then
		return 0, 0
	end
	local min = math.min(math.floor(value2), OfflineIncomeConfig.MaxSeconds)
	local v = value * min * OfflineIncomeConfig.Efficiency
	if v ~= v or v < 0 then return 0, 0 end
	if v == math.huge then v = 1e307 end
	return v, min
end

function OfflineIncomeConfig.ProjectedDaily(value: number)
	return (OfflineIncomeConfig.Reward(value, 86400))
end

function OfflineIncomeConfig.FormatDuration(seconds: number): string
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local days, hours, minutes = seconds // 86400, seconds % 86400 // 3600, seconds % 3600 // 60
	if days > 0 then return ("%dd %dh"):format(days, hours) end
	if hours > 0 then return ("%dh %dm"):format(hours, minutes) end
	return ("%dm"):format(math.max(1, minutes))
end

return OfflineIncomeConfig